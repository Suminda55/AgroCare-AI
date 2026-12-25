import importlib.util
import os
import tempfile
import unittest

from pathlib import Path
from unittest.mock import patch, sentinel

import mysql.connector


ROOT = Path(__file__).resolve().parents[1]


class DatabaseConfigTests(unittest.TestCase):

    def setUp(self):

        directory = tempfile.TemporaryDirectory()

        self.addCleanup(directory.cleanup)

        self.ca = Path(directory.name).resolve() / "test-ca.pem"

        self.ca.write_text(
            "synthetic certificate fixture",
            encoding="utf-8"
        )

        environment = {
            "AGROCARE_ENV": "development",
            "DB_HOST": "database.example.test",
            "DB_USER": "synthetic-user",
            "DB_PASSWORD": "synthetic-password",
            "DB_NAME": "synthetic-database"
        }

        env_patch = patch.dict(
            os.environ,
            environment,
            clear=True
        )

        env_patch.start()
        self.addCleanup(env_patch.stop)

        connector_patch = patch.object(
            mysql.connector,
            "connect",
            return_value=sentinel.connection
        )

        self.connector = connector_patch.start()
        self.addCleanup(connector_patch.stop)

        with patch(
            "dotenv.load_dotenv",
            return_value=False
        ) as loader:

            spec = importlib.util.spec_from_file_location(
                "agrocare_database_test",
                ROOT / "database" / "connection.py"
            )

            self.module = importlib.util.module_from_spec(spec)

            spec.loader.exec_module(self.module)

        self.dotenv_loader = loader

    def production(self):

        os.environ["AGROCARE_ENV"] = "production"

        os.environ["DB_SSL_CA"] = str(self.ca)

    def options(self):

        result = self.module.get_connection()

        self.assertIs(result, sentinel.connection)

        return self.connector.call_args.kwargs

    def test_development_connection_options(self):

        options = self.options()

        self.assertEqual(
            options["host"],
            "database.example.test"
        )

        self.assertEqual(options["port"], 3306)
        self.assertEqual(options["connection_timeout"], 10)

        self.assertNotIn("ssl_ca", options)
        self.assertNotIn("ssl_verify_identity", options)

    def test_custom_database_port(self):

        os.environ["DB_PORT"] = "3307"

        self.assertEqual(self.options()["port"], 3307)

    def test_invalid_database_ports_rejected(self):

        for port in ["invalid", "0", "-1", "65536"]:

            with self.subTest(port=port):

                os.environ["DB_PORT"] = port

                with self.assertRaises(RuntimeError):

                    self.module.get_connection()

        self.connector.assert_not_called()

    def test_invalid_environment_rejected(self):

        os.environ["AGROCARE_ENV"] = "unknown"

        with self.assertRaises(RuntimeError):

            self.module.get_connection()

        self.connector.assert_not_called()

    def test_production_required_settings(self):

        self.production()

        for name in [
            "DB_HOST",
            "DB_USER",
            "DB_PASSWORD",
            "DB_NAME"
        ]:

            with self.subTest(name=name):

                with patch.dict(os.environ, {name: ""}):

                    with self.assertRaises(RuntimeError):

                        self.module.get_connection()

        self.connector.assert_not_called()

    def test_production_requires_ca(self):

        self.production()

        del os.environ["DB_SSL_CA"]

        with self.assertRaisesRegex(
            RuntimeError,
            "CA certificate is required"
        ):

            self.module.get_connection()

        self.connector.assert_not_called()

    def test_relative_ca_path_rejected(self):

        self.production()

        os.environ["DB_SSL_CA"] = "relative.pem"

        with self.assertRaisesRegex(
            RuntimeError,
            "must be absolute"
        ):

            self.module.get_connection()

        self.connector.assert_not_called()

    def test_missing_ca_file_rejected(self):

        self.production()

        os.environ["DB_SSL_CA"] = str(
            self.ca.parent / "missing.pem"
        )

        with self.assertRaisesRegex(
            RuntimeError,
            "file is unavailable"
        ):

            self.module.get_connection()

        self.connector.assert_not_called()

    def test_production_tls_connection_options(self):

        self.production()

        options = self.options()

        self.assertEqual(
            options["ssl_ca"],
            str(self.ca)
        )

        self.assertFalse(options["ssl_disabled"])

        self.assertTrue(options["ssl_verify_cert"])

        self.assertTrue(options["ssl_verify_identity"])

        self.assertEqual(
            options["tls_versions"],
            ["TLSv1.2", "TLSv1.3"]
        )

        self.connector.assert_called_once()

    def test_development_optional_tls(self):

        os.environ["DB_SSL_CA"] = str(self.ca)

        options = self.options()

        self.assertTrue(options["ssl_verify_cert"])
        self.assertTrue(options["ssl_verify_identity"])

    def test_validation_does_not_connect(self):

        self.production()

        self.module.validate_database_configuration()

        self.connector.assert_not_called()

    def test_password_preserved_without_trimming(self):

        os.environ["DB_PASSWORD"] = " synthetic password "

        self.assertEqual(
            self.options()["password"],
            " synthetic password "
        )

    def test_connection_failure_is_not_retried(self):

        self.connector.side_effect = RuntimeError(
            "Synthetic connection failure"
        )

        with self.assertRaises(RuntimeError):

            self.module.get_connection()

        self.connector.assert_called_once()

    def test_dotenv_preserves_environment_precedence(self):

        self.dotenv_loader.assert_called_once_with(
            ROOT / "backend" / ".env",
            override=False
        )


if __name__ == "__main__":
    unittest.main(verbosity=2)
