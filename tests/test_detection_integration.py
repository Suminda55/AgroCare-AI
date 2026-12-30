import importlib
import secrets
import sys
import tempfile
import types
import unittest

from pathlib import Path
from unittest.mock import MagicMock, Mock, patch

from flask import Flask
import mysql.connector


ROOT = Path(__file__).resolve().parents[1]

sys.path.insert(0, str(ROOT))
sys.path.insert(0, str(ROOT / "backend"))


class InvalidImageError(Exception):
    pass


class InferenceUnavailableError(Exception):
    pass


class DetectionIntegrationTests(unittest.TestCase):

    MAX_BYTES = 10 * 1024 * 1024

    USER_ID = 1
    LABEL = "Tomato___Late_blight"
    PASSWORD_HASH = "synthetic-test-hash"

    IMAGE = b"\xff\xd8synthetic-test-image\xff\xd9"

    @classmethod
    def setUpClass(cls):

        cls.db_guard = Mock(
            side_effect=AssertionError(
                "Real database connections are forbidden"
            )
        )

        db_module = types.ModuleType("database.connection")
        db_module.get_connection = cls.db_guard

        config_module = types.ModuleType("config")

        class TestConfig:
            UPLOAD_FOLDER = None
            ALLOWED_EXTENSIONS = {"jpg", "jpeg", "png"}

        config_module.Config = TestConfig
        cls.config = TestConfig

        inference_module = types.ModuleType(
            "services.inference_service"
        )

        inference_module.InvalidImageError = InvalidImageError

        inference_module.InferenceUnavailableError = (
            InferenceUnavailableError
        )

        inference_module.MAX_IMAGE_BYTES = cls.MAX_BYTES

        inference_module.predict_image_bytes = Mock(
            side_effect=AssertionError(
                "Real inference is forbidden"
            )
        )

        module_patch = patch.dict(
            sys.modules,
            {
                "database.connection": db_module,
                "config": config_module,
                "services.inference_service": inference_module
            }
        )

        module_patch.start()
        cls.addClassCleanup(module_patch.stop)

        connector_patch = patch.object(
            mysql.connector,
            "connect",
            cls.db_guard
        )

        connector_patch.start()
        cls.addClassCleanup(connector_patch.stop)

        cls.user_model = importlib.import_module("models.user_model")
        cls.scan_model = importlib.import_module("models.scan_model")
        cls.auth_routes = importlib.import_module("routes.auth_routes")
        cls.disease_routes = importlib.import_module("routes.disease_routes")
        cls.security = importlib.import_module("utils.security")

    def setUp(self):

        self.db_guard.reset_mock()

        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)

        self.uploads = Path(directory.name) / "uploads"
        self.uploads.mkdir()

        self.config.UPLOAD_FOLDER = self.uploads

        self.cursor = MagicMock()
        self.cursor.lastrowid = 99

        self.connection = MagicMock()
        self.connection.cursor.return_value = self.cursor

        self.mock_connect = Mock(
            return_value=self.connection
        )

        self.prediction = {
            "class_name": self.LABEL,
            "crop": "Tomato",
            "disease": "Late blight",
            "confidence": 75.74,
            "model_id": "synthetic-test-model",
            "top_predictions": [
                {
                    "class_name": self.LABEL,
                    "confidence": 75.74
                }
            ]
        }

        self.predict = Mock(
            return_value=self.prediction
        )

        patches = [
            patch.object(
                self.scan_model,
                "get_connection",
                self.mock_connect
            ),
            patch.object(
                self.user_model,
                "get_connection",
                self.db_guard
            ),
            patch.object(
                self.user_model,
                "get_password_hash_by_id",
                return_value=self.PASSWORD_HASH
            ),
            patch.object(
                self.disease_routes,
                "predict_image_bytes",
                self.predict
            )
        ]

        for item in patches:
            item.start()
            self.addCleanup(item.stop)

        self.app = Flask(__name__)

        self.app.config.update(
            TESTING=True,
            SECRET_KEY=secrets.token_hex(32)
        )

        self.app.register_blueprint(
            self.auth_routes.auth_bp
        )

        self.app.register_blueprint(
            self.disease_routes.disease_bp
        )

        log_patch = patch.object(
            self.app.logger,
            "exception"
        )

        log_patch.start()
        self.addCleanup(log_patch.stop)

        self.client = self.app.test_client()

    def tearDown(self):
        self.db_guard.assert_not_called()

    def login(self):

        stamp = self.security.make_password_session_stamp(
            self.USER_ID,
            self.PASSWORD_HASH,
            self.app.secret_key
        )

        with self.client.session_transaction() as state:
            state["user_id"] = self.USER_ID
            state["auth_stamp"] = stamp

    def upload(self, filename="leaf.jpg", payload=None):

        if payload is None:
            payload = self.IMAGE

        boundary = "agrocare-test-" + secrets.token_hex(16)

        header = (
            f"--{boundary}\r\n"
            f'Content-Disposition: form-data; name="image"; '
            f'filename="{filename}"\r\n'
            "Content-Type: application/octet-stream\r\n"
            "\r\n"
        ).encode("utf-8")

        footer = (
            f"\r\n--{boundary}--\r\n"
        ).encode("ascii")

        return self.client.post(
            "/api/detect",
            data=header + payload + footer,
            content_type=(
                "multipart/form-data; boundary=" + boundary
            )
        )

    def assert_no_files(self):
        self.assertEqual(list(self.uploads.iterdir()), [])

    def assert_no_writes(self):

        self.assert_no_files()
        self.mock_connect.assert_not_called()
        self.connection.commit.assert_not_called()

    def assert_successful_save(self, response):

        self.assertEqual(response.status_code, 201)

        body = response.get_json()

        self.assertTrue(body["success"])
        self.assertEqual(body["scan_id"], 99)

        filename = body["filename"]

        self.assertEqual(Path(filename).name, filename)

        saved = self.uploads / filename

        self.assertTrue(saved.is_file())
        self.assertEqual(saved.read_bytes(), self.IMAGE)

        self.assertEqual(len(list(self.uploads.iterdir())), 1)

        self.predict.assert_called_once_with(self.IMAGE)

        args = self.cursor.execute.call_args.args

        sql = " ".join(args[0].lower().split())

        self.assertIn("insert into scans", sql)

        self.assertEqual(
            args[1],
            (
                self.USER_ID,
                filename,
                self.prediction["class_name"],
                self.prediction["confidence"]
            )
        )

        self.connection.commit.assert_called_once()
        self.cursor.close.assert_called_once()
        self.connection.close.assert_called_once()

        return body

    def test_anonymous_upload_rejected(self):

        response = self.upload()

        self.assertEqual(response.status_code, 401)

        self.predict.assert_not_called()
        self.assert_no_writes()

    def test_invalid_session_upload_rejected(self):

        with self.client.session_transaction() as state:
            state["user_id"] = 1
            state["auth_stamp"] = "0" * 64

        response = self.upload()

        self.assertEqual(response.status_code, 401)

        self.predict.assert_not_called()
        self.assert_no_writes()

    def test_missing_image_rejected(self):

        self.login()

        response = self.client.post(
            "/api/detect",
            data={},
            content_type="multipart/form-data"
        )

        self.assertEqual(response.status_code, 400)

        self.predict.assert_not_called()
        self.assert_no_writes()

    def test_empty_filename_rejected(self):

        self.login()

        response = self.upload(filename="")

        self.assertEqual(response.status_code, 400)

        self.predict.assert_not_called()
        self.assert_no_writes()

    def test_unsupported_file_extension_rejected(self):

        self.login()

        response = self.upload(filename="leaf.exe")

        self.assertEqual(response.status_code, 400)

        self.predict.assert_not_called()
        self.assert_no_writes()

    def test_oversized_image_rejected(self):

        self.login()

        response = self.upload(
            payload=b"x" * (self.MAX_BYTES + 1)
        )

        self.assertEqual(response.status_code, 413)

        self.predict.assert_not_called()
        self.assert_no_writes()

    def test_invalid_image_inference_error(self):

        self.login()

        self.predict.side_effect = InvalidImageError(
            "Invalid test image"
        )

        response = self.upload()

        self.assertEqual(response.status_code, 400)

        self.assert_no_writes()

    def test_inference_unavailable(self):

        self.login()

        self.predict.side_effect = InferenceUnavailableError(
            "Synthetic service failure"
        )

        response = self.upload()

        self.assertEqual(response.status_code, 503)

        self.assert_no_writes()

    def test_recommendation_failure_prevents_persistence(self):

        self.login()

        with patch.object(
            self.disease_routes,
            "get_recommendation",
            side_effect=RuntimeError("Synthetic knowledge failure")
        ):

            response = self.upload()

        self.assertEqual(response.status_code, 503)

        self.predict.assert_called_once()
        self.assert_no_writes()

    def test_successful_disease_detection(self):

        self.login()

        response = self.upload()

        body = self.assert_successful_save(response)

        self.assertEqual(body["disease_name"], self.LABEL)
        self.assertEqual(body["confidence"], 75.74)

        self.assertEqual(
            body["recommendation"]["class_name"],
            self.LABEL
        )

        self.assertEqual(
            body["top_predictions"],
            self.prediction["top_predictions"]
        )

    def test_successful_healthy_detection(self):

        self.login()

        self.prediction.update(
            class_name="Tomato___healthy",
            disease="Healthy",
            confidence=99.25,
            top_predictions=[
                {
                    "class_name": "Tomato___healthy",
                    "confidence": 99.25
                }
            ]
        )

        response = self.upload()

        body = self.assert_successful_save(response)

        self.assertEqual(
            body["recommendation"]["status"],
            "healthy"
        )

    def test_upload_filename_is_sanitized(self):

        self.login()

        response = self.upload(
            filename="../../unsafe leaf.jpg"
        )

        body = self.assert_successful_save(response)

        self.assertNotIn("/", body["filename"])
        self.assertNotIn("\\", body["filename"])

        self.assertFalse(
            (self.uploads.parent / "unsafe leaf.jpg").exists()
        )

    def test_failed_scan_validation_removes_image(self):

        self.login()

        self.prediction["confidence"] = 101

        response = self.upload()

        self.assertEqual(response.status_code, 400)

        self.assert_no_writes()

    def test_database_failure_removes_uploaded_image(self):

        self.login()

        self.cursor.execute.side_effect = RuntimeError(
            "Synthetic database failure"
        )

        response = self.upload()

        self.assertEqual(response.status_code, 500)

        self.predict.assert_called_once()
        self.mock_connect.assert_called_once()

        self.connection.commit.assert_not_called()
        self.cursor.close.assert_called_once()
        self.connection.close.assert_called_once()

        self.assert_no_files()

    def test_unexpected_inference_failure_is_sanitized(self):

        self.login()

        self.predict.side_effect = RuntimeError(
            "synthetic internal diagnostic"
        )

        response = self.upload()

        self.assertEqual(response.status_code, 500)

        self.assertNotIn(
            "synthetic internal diagnostic",
            response.get_data(as_text=True)
        )

        self.assert_no_writes()


    def upload_crop_mode(self, mode):
        from io import BytesIO

        return self.client.post(
            "/api/detect",
            data={
                "image": (BytesIO(self.IMAGE), "leaf.jpg"),
                "crop_mode": mode,
            },
            content_type="multipart/form-data",
        )

    def mock_rice_service(self, enabled=True, result=None):
        module = types.ModuleType("services.rice_inference_service")
        module.is_rice_enabled = Mock(return_value=enabled)
        module.predict_rice_image_bytes = Mock(return_value=result)
        return module

    def test_unknown_crop_mode_rejected(self):
        self.login()
        response = self.upload_crop_mode("other")
        self.assertEqual(response.status_code, 400)
        self.predict.assert_not_called()
        self.assert_no_writes()

    def test_anonymous_rice_upload_rejected(self):
        mock_service = self.mock_rice_service()
        with patch.dict(sys.modules, {"services.rice_inference_service": mock_service}):
            response = self.upload_crop_mode("rice")
        self.assertEqual(response.status_code, 401)
        mock_service.predict_rice_image_bytes.assert_not_called()
        self.predict.assert_not_called()
        self.assert_no_writes()

    def test_disabled_rice_rejected_without_inference(self):
        self.login()
        mock_service = self.mock_rice_service(enabled=False)
        with patch.dict(sys.modules, {"services.rice_inference_service": mock_service}):
            response = self.upload_crop_mode("rice")
        self.assertEqual(response.status_code, 503)
        mock_service.predict_rice_image_bytes.assert_not_called()
        self.predict.assert_not_called()
        self.assert_no_writes()

    def test_rice_preview_never_persists_or_uses_v1_guidance(self):
        for status, label in (("possible_match", "Leaf Blast"), ("uncertain", None)):
            with self.subTest(status=status):
                self.login()
                body = {
                    "success": True,
                    "crop_mode": "rice",
                    "status": status,
                    "disease": label,
                    "experimental": True,
                    "review_required": True,
                    "saved": False,
                    "recommendation": None,
                }
                mock_service = self.mock_rice_service(result=body)
                with patch.dict(sys.modules, {"services.rice_inference_service": mock_service}):
                    with patch.object(self.disease_routes, "get_recommendation") as guidance:
                        response = self.upload_crop_mode("rice")
                        guidance.assert_not_called()
                self.assertEqual(response.status_code, 200)
                self.assertEqual(response.get_json(), body)
                mock_service.predict_rice_image_bytes.assert_called_once_with(self.IMAGE)
                self.predict.assert_not_called()
                self.assert_no_writes()

    def test_rice_inference_failure_has_no_persistence(self):
        self.login()
        mock_service = self.mock_rice_service()
        mock_service.predict_rice_image_bytes.side_effect = InferenceUnavailableError(
            "synthetic rice failure"
        )
        with patch.dict(sys.modules, {"services.rice_inference_service": mock_service}):
            response = self.upload_crop_mode("rice")
        self.assertEqual(response.status_code, 503)
        self.predict.assert_not_called()
        self.assert_no_writes()

if __name__ == "__main__":
    unittest.main(verbosity=2)
