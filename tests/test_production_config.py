import importlib.util
import os
import runpy
import secrets
import sys
import tempfile
import types
import unittest

from pathlib import Path
from unittest.mock import patch

from flask import Blueprint, Flask, session


ROOT = Path(__file__).resolve().parents[1]
BACKEND = ROOT / "backend"


class ProductionConfigTests(unittest.TestCase):

    def setUp(self):

        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)

        self.storage = Path(directory.name).resolve()

        self.secret = secrets.token_hex(32)

    def load_config(self, **settings):

        environment = {
            "SECRET_KEY": self.secret
        }

        environment.update(settings)

        with patch.dict(os.environ, environment, clear=True):

            with patch(
                "dotenv.load_dotenv",
                return_value=False
            ) as loader:

                spec = importlib.util.spec_from_file_location(
                    "agrocare_test_config",
                    BACKEND / "config.py"
                )

                module = importlib.util.module_from_spec(spec)

                spec.loader.exec_module(module)

        self.dotenv_loader = loader

        return module

    def production(self, **overrides):

        settings = {
            "AGROCARE_ENV": "production",
            "AGROCARE_UPLOAD_FOLDER": str(self.storage)
        }

        settings.update(overrides)

        return self.load_config(**settings)

    def run_application(self, config_module, run_name):

        modules = {
            "config": config_module
        }

        for name in ["home", "auth", "scan", "disease"]:

            module_name = f"routes.{name}_routes"

            module = types.ModuleType(module_name)

            blueprint = Blueprint(name, __name__)

            if name == "home":

                @blueprint.route("/test-session")
                def test_session():
                    session["synthetic"] = True
                    return {"success": True}

            setattr(
                module,
                f"{name}_bp",
                blueprint
            )

            modules[module_name] = module

        with patch.dict(sys.modules, modules):

            with patch.object(sys, "path", list(sys.path)):

                return runpy.run_path(
                    str(BACKEND / "app.py"),
                    run_name=run_name
                )

    def test_development_default_configuration(self):

        config = self.load_config().Config

        config.validate()

        self.assertEqual(
            config.ENVIRONMENT,
            "development"
        )

        self.assertFalse(config.IS_PRODUCTION)
        self.assertFalse(config.SESSION_COOKIE_SECURE)
        self.assertFalse(config.DEBUG)

        self.assertTrue(config.SESSION_COOKIE_HTTPONLY)
        self.assertEqual(config.SESSION_COOKIE_SAMESITE, "Lax")

        self.assertEqual(
            config.UPLOAD_FOLDER,
            BACKEND / "uploads"
        )

        self.assertEqual(
            config.MAX_CONTENT_LENGTH,
            11 * 1024 * 1024
        )

    def test_development_custom_upload_storage(self):

        config = self.load_config(
            AGROCARE_UPLOAD_FOLDER=str(self.storage)
        ).Config

        config.validate()

        self.assertEqual(
            config.UPLOAD_FOLDER,
            self.storage
        )

    def test_production_secure_configuration(self):

        config = self.production().Config

        config.validate()

        self.assertTrue(config.IS_PRODUCTION)
        self.assertTrue(config.SESSION_COOKIE_SECURE)
        self.assertTrue(config.SESSION_COOKIE_HTTPONLY)

        self.assertEqual(
            config.SESSION_COOKIE_SAMESITE,
            "Lax"
        )

        self.assertFalse(config.DEBUG)

        self.assertEqual(
            config.UPLOAD_FOLDER,
            self.storage
        )

    def test_invalid_environment_rejected(self):

        config = self.load_config(
            AGROCARE_ENV="invalid"
        ).Config

        with self.assertRaises(RuntimeError):
            config.validate()

    def test_missing_or_blank_secret_rejected(self):

        for key in ["", "   "]:

            config = self.load_config(
                SECRET_KEY=key
            ).Config

            with self.assertRaises(RuntimeError):
                config.validate()

    def test_short_production_secret_rejected(self):

        config = self.production(
            SECRET_KEY="short-test-key"
        ).Config

        with self.assertRaises(RuntimeError):
            config.validate()

    def test_missing_production_storage_rejected(self):

        config = self.production(
            AGROCARE_UPLOAD_FOLDER=""
        ).Config

        with self.assertRaises(RuntimeError):
            config.validate()

    def test_relative_production_storage_rejected(self):

        config = self.production(
            AGROCARE_UPLOAD_FOLDER="uploads"
        ).Config

        with self.assertRaises(RuntimeError):
            config.validate()

    def test_repository_production_storage_rejected(self):

        for path in [
            ROOT,
            BACKEND / "uploads",
            ROOT / "frontend" / "uploads"
        ]:

            config = self.production(
                AGROCARE_UPLOAD_FOLDER=str(path)
            ).Config

            with self.assertRaises(RuntimeError):
                config.validate()

    def test_dotenv_does_not_override_environment(self):

        self.load_config()

        self.dotenv_loader.assert_called_once_with(
            BACKEND / ".env",
            override=False
        )

    def test_actual_application_cookie_modes(self):

        for module, production in [
            (self.load_config(), False),
            (self.production(), True)
        ]:

            with self.subTest(production=production):

                namespace = self.run_application(
                    module,
                    "agrocare_test_app"
                )

                app = namespace["app"]

                self.assertFalse(app.debug)

                client = app.test_client()

                response = client.get(
                    "/test-session",
                    base_url="https://example.test"
                    if production
                    else "http://example.test"
                )

                self.assertEqual(response.status_code, 200)

                cookie = response.headers["Set-Cookie"]

                self.assertIn("HttpOnly", cookie)
                self.assertIn("SameSite=Lax", cookie)

                if production:
                    self.assertIn("; Secure", cookie)
                else:
                    self.assertNotIn("; Secure", cookie)

    def test_application_rejects_missing_secret(self):

        module = self.load_config(SECRET_KEY="")

        with self.assertRaisesRegex(
            RuntimeError,
            "SECRET_KEY is missing"
        ):

            self.run_application(
                module,
                "agrocare_test_app"
            )

    def test_production_direct_development_server_blocked(self):

        module = self.production()

        with patch.object(Flask, "run") as server:

            with self.assertRaisesRegex(
                RuntimeError,
                "WSGI server"
            ):

                self.run_application(
                    module,
                    "__main__"
                )

            server.assert_not_called()

    def test_development_direct_server_without_debug(self):

        module = self.load_config()

        with patch.object(Flask, "run") as server:

            self.run_application(
                module,
                "__main__"
            )

            server.assert_called_once_with(
                host="127.0.0.1",
                port=5000,
                debug=False
            )


if __name__ == "__main__":
    unittest.main(verbosity=2)
