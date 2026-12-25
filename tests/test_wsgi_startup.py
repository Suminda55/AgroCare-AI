import importlib.util
import io
import sys
import tempfile
import types
import unittest

from contextlib import redirect_stdout, redirect_stderr
from pathlib import Path
from unittest.mock import Mock, patch, sentinel


ROOT = Path(__file__).resolve().parents[1]


class WsgiStartupTests(unittest.TestCase):

    def setUp(self):

        directory = tempfile.TemporaryDirectory()

        self.addCleanup(directory.cleanup)

        self.storage = Path(directory.name)

        self.classes = tuple(
            f"synthetic_class_{i}"
            for i in range(38)
        )

        self.config = types.SimpleNamespace(
            ENVIRONMENT="development",
            IS_PRODUCTION=False,
            UPLOAD_FOLDER=self.storage,
            MAX_CONTENT_LENGTH=11 * 1024 * 1024,
            validate=Mock()
        )

        self.db_validate = Mock()

        self.verify_models = Mock(
            return_value=self.classes
        )

        self.knowledge_classes = Mock(
            return_value=self.classes
        )

        self.load_engine = Mock()

        self.serve = Mock()

        modules = {}

        def stub(name, **attributes):

            module = types.ModuleType(name)

            for key, value in attributes.items():
                setattr(module, key, value)

            modules[name] = module

        stub("config", Config=self.config)

        stub(
            "database.connection",
            validate_database_configuration=self.db_validate
        )

        stub(
            "services.inference_service",
            MODEL_ID="synthetic-model",
            verify_deployment_artifacts=self.verify_models,
            load_inference_engine=self.load_engine
        )

        stub(
            "services.recommendation_service",
            get_supported_classes=self.knowledge_classes
        )

        stub("app", app=sentinel.application)

        stub("waitress", serve=self.serve)

        module_patch = patch.dict(
            sys.modules,
            modules
        )

        module_patch.start()
        self.addCleanup(module_patch.stop)

        with patch.object(sys, "path", list(sys.path)):

            spec = importlib.util.spec_from_file_location(
                "agrocare_wsgi_test",
                ROOT / "backend/serve_wsgi.py"
            )

            self.runner = importlib.util.module_from_spec(spec)

            spec.loader.exec_module(self.runner)

        version_patch = patch.object(
            self.runner,
            "version",
            return_value="3.0.2"
        )

        self.version = version_patch.start()

        self.addCleanup(version_patch.stop)

    def preflight(self):

        with redirect_stdout(io.StringIO()):

            return self.runner.preflight()

    def run_main(self, *args):

        with patch.object(
            sys,
            "argv",
            ["serve_wsgi.py", *args]
        ):

            with redirect_stdout(io.StringIO()):

                with redirect_stderr(io.StringIO()):

                    self.runner.main()

    def production(self):

        self.config.ENVIRONMENT = "production"

        self.config.IS_PRODUCTION = True

    def test_preflight_validates_required_components(self):

        self.assertIs(
            self.preflight(),
            self.config
        )

        self.config.validate.assert_called_once()
        self.db_validate.assert_called_once()
        self.verify_models.assert_called_once()
        self.knowledge_classes.assert_called_once()

        self.load_engine.assert_not_called()
        self.serve.assert_not_called()

    def test_invalid_application_configuration_stops_startup(self):

        self.config.validate.side_effect = RuntimeError(
            "Synthetic configuration failure"
        )

        with self.assertRaises(RuntimeError):

            self.preflight()

        self.serve.assert_not_called()
        self.load_engine.assert_not_called()

    def test_invalid_database_configuration_stops_startup(self):

        self.db_validate.side_effect = RuntimeError(
            "Synthetic database configuration failure"
        )

        with self.assertRaises(RuntimeError):

            self.preflight()

        self.verify_models.assert_not_called()

    def test_unsupported_waitress_version_rejected(self):

        self.version.return_value = "0.0.0"

        with self.assertRaisesRegex(
            RuntimeError,
            "Unsupported Waitress version"
        ):

            self.preflight()

        self.serve.assert_not_called()

    def test_missing_production_storage_rejected(self):

        self.production()

        self.config.UPLOAD_FOLDER = (
            self.storage / "missing"
        )

        with self.assertRaises(RuntimeError):

            self.preflight()

    def test_non_writable_production_storage_rejected(self):

        self.production()

        with patch.object(
            self.runner.os,
            "access",
            return_value=False
        ):

            with self.assertRaises(RuntimeError):

                self.preflight()

    def test_model_integrity_failure_stops_startup(self):

        self.verify_models.side_effect = RuntimeError(
            "Synthetic integrity failure"
        )

        with self.assertRaises(RuntimeError):

            self.preflight()

        self.load_engine.assert_not_called()

    def test_model_knowledge_mapping_mismatch_rejected(self):

        self.knowledge_classes.return_value = (
            "different_class",
        )

        with self.assertRaisesRegex(
            RuntimeError,
            "class mapping mismatch"
        ):

            self.preflight()

    def test_check_only_does_not_load_model_or_start_server(self):

        self.run_main("--check-only")

        self.verify_models.assert_called_once()

        self.load_engine.assert_not_called()
        self.serve.assert_not_called()

    def test_invalid_server_ports_rejected(self):

        for value in ["0", "-1", "65536"]:

            with self.subTest(port=value):

                with self.assertRaises(SystemExit):

                    self.run_main("--port", value)

        self.config.validate.assert_not_called()
        self.serve.assert_not_called()

    def test_development_wsgi_binding_and_limits(self):

        self.run_main("--port", "8000")

        self.load_engine.assert_called_once()

        self.serve.assert_called_once()

        options = self.serve.call_args.kwargs

        self.assertEqual(options["host"], "127.0.0.1")
        self.assertEqual(options["port"], 8000)
        self.assertEqual(options["threads"], 4)
        self.assertEqual(options["connection_limit"], 64)

        self.assertEqual(
            options["max_request_body_size"],
            11 * 1024 * 1024
        )

        self.assertFalse(options["expose_tracebacks"])

        self.assertTrue(
            options["clear_untrusted_proxy_headers"]
        )

        self.assertEqual(options["url_scheme"], "http")

    def test_production_wsgi_https_scheme(self):

        self.production()

        with patch.object(
            self.runner.os,
            "access",
            return_value=True
        ):

            self.run_main()

        options = self.serve.call_args.kwargs

        self.assertEqual(options["url_scheme"], "https")

        self.assertEqual(options["host"], "127.0.0.1")

    def test_model_loading_failure_prevents_server_start(self):

        self.load_engine.side_effect = RuntimeError(
            "Synthetic model loading failure"
        )

        with self.assertRaises(RuntimeError):

            self.run_main()

        self.serve.assert_not_called()


if __name__ == "__main__":
    unittest.main(verbosity=2)
