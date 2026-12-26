import os
import runpy
import unittest
import tempfile

from pathlib import Path
from unittest.mock import patch

from flask import Flask

ROOT = Path(__file__).resolve().parents[1]


def evaluate(filename, settings, function=None):
    with patch.dict(os.environ, settings, clear=True):
        with patch("dotenv.load_dotenv"):
            module = runpy.run_path(str(ROOT / filename))

            if function is not None:
                return module[function]()

            return module


class DemoConfigTests(unittest.TestCase):

    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)

        self.directory = Path(self.temp.name)

        self.ca = self.directory / "test-ca.pem"
        self.ca.write_text("synthetic test CA")

        self.settings = {
            "AGROCARE_ENV": "demo",
            "SECRET_KEY": "a" * 64,
            "AGROCARE_UPLOAD_FOLDER": str(self.directory),
            "AGROCARE_MODEL_ROOT": str(self.directory),
            "DB_HOST": "127.0.0.1",
            "DB_PORT": "3306",
            "DB_USER": "agrocare_demo",
            "DB_NAME": "agrocare_demo_db",
            "DB_PASSWORD": "synthetic-test-password",
            "DB_SSL_CA": str(self.ca),
        }

    def test_demo_secure_cookies(self):
        config = evaluate(
            "backend/config.py",
            self.settings
        )["Config"]

        config.validate()

        self.assertTrue(config.IS_DEMO)
        self.assertTrue(config.SESSION_COOKIE_SECURE)
        self.assertTrue(config.SESSION_COOKIE_HTTPONLY)
        self.assertFalse(config.DEBUG)

    def test_demo_requires_external_uploads(self):
        settings = dict(self.settings)
        settings["AGROCARE_UPLOAD_FOLDER"] = str(ROOT)

        config = evaluate(
            "backend/config.py", settings
        )["Config"]

        with self.assertRaises(RuntimeError):
            config.validate()

    def test_demo_database_tls(self):
        with patch("mysql.connector.connect") as connect:
            options = evaluate(
                "database/connection.py",
                self.settings,
                "_connection_options"
            )

            connect.assert_not_called()

        self.assertTrue(options["ssl_verify_cert"])
        self.assertFalse(options["ssl_verify_identity"])
        self.assertFalse(options["ssl_disabled"])

    def test_production_tls_unchanged(self):
        settings = dict(self.settings)
        settings["AGROCARE_ENV"] = "production"

        options = evaluate(
            "database/connection.py",
            settings,
            "_connection_options"
        )

        self.assertTrue(options["ssl_verify_cert"])
        self.assertTrue(options["ssl_verify_identity"])

    def test_other_database_connections_rejected(self):
        for key, value in (
            ("DB_HOST", "example.com"),
            ("DB_HOST", "localhost"),
            ("DB_PORT", "3307"),
            ("DB_NAME", "agrocare_db"),
            ("DB_USER", "root"),
        ):
            with self.subTest(key=key, value=value):
                settings = dict(self.settings)
                settings[key] = value

                with self.assertRaises(RuntimeError):
                    evaluate(
                        "database/connection.py",
                        settings,
                        "_connection_options"
                    )

    def test_demo_ca_required(self):
        settings = dict(self.settings)
        settings["DB_SSL_CA"] = ""

        with self.assertRaises(RuntimeError):
            evaluate(
                "database/connection.py",
                settings,
                "_connection_options"
            )

    def test_demo_external_model_directory(self):
        module = evaluate(
            "backend/services/inference_service.py",
            self.settings
        )

        self.assertEqual(
            module["MODEL_ROOT"],
            self.directory.resolve()
        )

    def test_demo_repository_model_directory_rejected(self):
        settings = dict(self.settings)
        settings["AGROCARE_MODEL_ROOT"] = str(ROOT)

        with self.assertRaises(RuntimeError):
            evaluate(
                "backend/services/inference_service.py",
                settings
            )


class DemoPolicyTests(unittest.TestCase):

    def setUp(self):
        module = runpy.run_path(
            str(ROOT / "backend/services/demo_policy.py")
        )

        self.app = Flask(__name__)
        self.app.testing = True

        module["install_demo_limits"](self.app)

        self.app.add_url_rule(
            "/api/detect",
            "detect",
            lambda: ("ok", 200),
            methods=["POST"]
        )

        self.app.add_url_rule(
            "/api/login",
            "login",
            lambda: ("ok", 200),
            methods=["POST"]
        )

        self.app.add_url_rule(
            "/api/profile",
            "profile",
            lambda: ("ok", 200),
            methods=["GET"]
        )

        self.client = self.app.test_client()

    def test_detection_rate_limit(self):
        for _ in range(5):
            self.assertEqual(
                self.client.post("/api/detect").status_code,
                200
            )

        result = self.client.post("/api/detect")

        self.assertEqual(result.status_code, 429)
        self.assertIn("Retry-After", result.headers)

    def test_account_mutation_limit(self):
        for _ in range(15):
            self.assertEqual(
                self.client.post("/api/login").status_code,
                200
            )

        self.assertEqual(
            self.client.post("/api/login").status_code,
            429
        )

    def test_general_api_limit(self):
        for _ in range(180):
            self.assertEqual(
                self.client.get("/api/profile").status_code,
                200
            )

        self.assertEqual(
            self.client.get("/api/profile").status_code,
            429
        )


if __name__ == "__main__":
    unittest.main(verbosity=2)
