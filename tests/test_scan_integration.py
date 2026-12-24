import importlib
import secrets
import sys
import tempfile
import types
import unittest

from datetime import date, datetime
from pathlib import Path
from unittest.mock import MagicMock, Mock, patch

from flask import Flask
import mysql.connector


ROOT = Path(__file__).resolve().parents[1]

sys.path.insert(0, str(ROOT))
sys.path.insert(0, str(ROOT / "backend"))


class ScanIntegrationTests(unittest.TestCase):

    USER_ID = 1
    SCAN_ID = 17
    LABEL = "Tomato___Late_blight"
    PASSWORD_HASH = "synthetic-test-hash"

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

        module_patch = patch.dict(
            sys.modules,
            {
                "database.connection": db_module,
                "config": config_module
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
        cls.scan_routes = importlib.import_module("routes.scan_routes")
        cls.security = importlib.import_module("utils.security")

    def setUp(self):

        self.db_guard.reset_mock()

        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)

        self.temp = Path(directory.name)
        self.uploads = self.temp / "uploads"
        self.uploads.mkdir()

        self.config.UPLOAD_FOLDER = self.uploads

        self.cursor = MagicMock()
        self.connection = MagicMock()

        self.connection.cursor.return_value = self.cursor

        self.mock_connect = Mock(
            return_value=self.connection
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
            self.scan_routes.scan_bp
        )

        self.client = self.app.test_client()

    def tearDown(self):
        self.db_guard.assert_not_called()

    def login(self, client=None, user_id=1):

        if client is None:
            client = self.client

        stamp = self.security.make_password_session_stamp(
            user_id,
            self.PASSWORD_HASH,
            self.app.secret_key
        )

        with client.session_transaction() as state:
            state["user_id"] = user_id
            state["auth_stamp"] = stamp

    def scan(self, **overrides):

        result = {
            "scan_id": self.SCAN_ID,
            "user_id": self.USER_ID,
            "image_path": "test-leaf.jpg",
            "disease_name": self.LABEL,
            "confidence": 75.74,
            "scan_date": datetime(2026, 12, 24, 10, 0)
        }

        result.update(overrides)

        return result

    def query(self, index=0):

        args = self.cursor.execute.call_args_list[index].args

        sql = " ".join(args[0].lower().split())

        params = args[1] if len(args) > 1 else ()

        return sql, params

    def assert_scan_owner_query(self, scan_id=17, user_id=1):

        sql, params = self.query(-1)

        self.assertIn(
            "where scan_id = %s and user_id = %s",
            sql
        )

        self.assertEqual(params, (scan_id, user_id))

    def test_anonymous_scan_endpoints_rejected(self):

        for endpoint in [
            "/api/scans",
            "/api/scans/search",
            "/api/scans/statistics",
            "/api/scans/17",
            "/api/scans/17/report",
            "/api/scans/17/image"
        ]:

            with self.subTest(endpoint=endpoint):

                response = self.client.get(endpoint)
                self.assertEqual(response.status_code, 401)

        self.mock_connect.assert_not_called()

    def test_invalid_session_stamp_rejected(self):

        with self.client.session_transaction() as state:
            state["user_id"] = 1
            state["auth_stamp"] = "0" * 64

        response = self.client.get("/api/scans/17/report")

        self.assertEqual(response.status_code, 401)
        self.mock_connect.assert_not_called()

    def test_scan_history_and_count_are_user_scoped(self):

        self.login()

        self.cursor.fetchall.return_value = [
            self.scan()
        ]

        self.cursor.fetchone.return_value = (1,)

        response = self.client.get("/api/scans?limit=10")

        self.assertEqual(response.status_code, 200)

        body = response.get_json()

        self.assertEqual(body["total_count"], 1)
        self.assertEqual(body["scans"][0]["scan_id"], 17)

        history_sql, history_params = self.query(0)
        count_sql, count_params = self.query(1)

        self.assertIn("where user_id = %s", history_sql)
        self.assertIn("where user_id = %s", count_sql)

        self.assertEqual(history_params, (1, 10))
        self.assertEqual(count_params, (1,))

        self.assertEqual(self.connection.close.call_count, 2)
        self.assertEqual(self.cursor.close.call_count, 2)

    def test_invalid_history_limits_rejected(self):

        self.login()

        for limit in ["0", "101", "-1", "invalid"]:

            response = self.client.get(
                "/api/scans",
                query_string={"limit": limit}
            )

            self.assertEqual(response.status_code, 400)

        self.mock_connect.assert_not_called()

    def test_owned_scan_details(self):

        self.login()

        self.cursor.fetchone.return_value = self.scan()

        response = self.client.get("/api/scans/17")

        self.assertEqual(response.status_code, 200)

        scan = response.get_json()["scan"]

        self.assertEqual(scan["scan_id"], 17)
        self.assertEqual(scan["confidence"], 75.74)

        self.assert_scan_owner_query()

    def test_other_users_scan_is_not_accessible(self):

        self.login(user_id=2)

        self.cursor.fetchone.return_value = None

        for endpoint in [
            "/api/scans/17",
            "/api/scans/17/report",
            "/api/scans/17/image"
        ]:

            with self.subTest(endpoint=endpoint):

                response = self.client.get(endpoint)

                self.assertEqual(response.status_code, 404)

                self.assert_scan_owner_query(
                    scan_id=17,
                    user_id=2
                )

    def test_owned_report_uses_knowledge_base(self):

        self.login()

        self.cursor.fetchone.return_value = self.scan()

        response = self.client.get("/api/scans/17/report")

        self.assertEqual(response.status_code, 200)
        self.assertIn("no-store", response.headers["Cache-Control"])

        report = response.get_json()["report"]

        self.assertEqual(report["class_name"], self.LABEL)
        self.assertEqual(report["prediction_status"], "disease")
        self.assertEqual(report["confidence"], 75.74)
        self.assertEqual(report["image_url"], "/api/scans/17/image")

        self.assertFalse(report["inference_repeated"])

        self.assertEqual(
            report["recommendation"]["class_name"],
            self.LABEL
        )

        self.assert_scan_owner_query()

    def test_legacy_report_hides_unknown_confidence(self):

        self.login()

        self.cursor.fetchone.return_value = self.scan(
            disease_name="unsupported_legacy_label",
            confidence=99.9
        )

        response = self.client.get("/api/scans/17/report")

        self.assertEqual(response.status_code, 200)

        report = response.get_json()["report"]

        self.assertEqual(report["prediction_status"], "unclassified")
        self.assertIsNone(report["confidence"])
        self.assertIsNone(report["recommendation"])

        self.assert_scan_owner_query()

    def test_owned_image_retrieval(self):

        self.login()

        payload = b"\xff\xd8synthetic-image-test\xff\xd9"

        (self.uploads / "test-leaf.jpg").write_bytes(payload)

        self.cursor.fetchone.return_value = self.scan()

        response = self.client.get("/api/scans/17/image")

        try:
            self.assertEqual(response.status_code, 200)
            self.assertEqual(response.data, payload)
            self.assertTrue(response.content_type.startswith("image/"))
            self.assert_scan_owner_query()

        finally:
            response.close()

    def test_missing_scan_image_returns_404(self):

        self.login()

        self.cursor.fetchone.return_value = self.scan(
            image_path="missing.jpg"
        )

        response = self.client.get("/api/scans/17/image")

        self.assertEqual(response.status_code, 404)
        self.assert_scan_owner_query()

    def test_image_path_traversal_is_blocked(self):

        self.login()

        (self.temp / "outside.jpg").write_bytes(
            b"synthetic-private-content"
        )

        self.cursor.fetchone.return_value = self.scan(
            image_path="../outside.jpg"
        )

        response = self.client.get("/api/scans/17/image")

        self.assertEqual(response.status_code, 404)

        self.assertNotIn(
            b"synthetic-private-content",
            response.data
        )

        self.assert_scan_owner_query()

    def test_search_parameter_binding_and_ownership(self):

        self.login()

        self.cursor.fetchone.return_value = {"total": 4}

        self.cursor.fetchall.return_value = [
            self.scan()
        ]

        response = self.client.get(
            "/api/scans/search",
            query_string={
                "q": "Tomato' OR 1=1 --",
                "status": "disease",
                "page": 2,
                "page_size": 2
            }
        )

        self.assertEqual(response.status_code, 200)

        result = response.get_json()

        self.assertEqual(result["pagination"]["page"], 2)
        self.assertEqual(result["pagination"]["total_pages"], 2)

        count_sql, count_params = self.query(0)
        search_sql, search_params = self.query(1)

        for sql in [count_sql, search_sql]:

            self.assertIn("user_id = %s", sql)
            self.assertIn("locate(%s", sql)
            self.assertNotIn("tomato' or 1=1 --", sql)

        self.assertEqual(count_params[0], 1)
        self.assertIn("tomato'", count_params)
        self.assertIn("1=1", count_params)

        self.assertEqual(
            search_params,
            count_params + (2, 2)
        )

    def test_invalid_search_filters_rejected(self):

        self.login()

        for params in [
            {"status": "invalid"},
            {"page": 0},
            {"page": 10001},
            {"page_size": 51},
            {"q": "x" * 81}
        ]:

            with self.subTest(params=params):

                response = self.client.get(
                    "/api/scans/search",
                    query_string=params
                )

                self.assertEqual(response.status_code, 400)

        self.mock_connect.assert_not_called()

    def test_statistics_ownership_and_legacy_classification(self):

        self.login()

        today = date(2026, 12, 24)

        self.cursor.fetchone.return_value = {
            "today": today
        }

        self.cursor.fetchall.side_effect = [
            [
                {
                    "class_key": self.LABEL.encode("utf-8"),
                    "scan_count": 2,
                    "confidence_sum": 160,
                    "confidence_count": 2
                },
                {
                    "class_key": b"Tomato___healthy",
                    "scan_count": 1,
                    "confidence_sum": 100,
                    "confidence_count": 1
                },
                {
                    "class_key": b"legacy_label",
                    "scan_count": 1,
                    "confidence_sum": 99,
                    "confidence_count": 1
                }
            ],
            [
                {"day": today, "scan_count": 4}
            ]
        ]

        response = self.client.get("/api/scans/statistics")

        self.assertEqual(response.status_code, 200)
        self.assertIn("no-store", response.headers["Cache-Control"])

        stats = response.get_json()["statistics"]

        self.assertEqual(stats["total_scans"], 4)
        self.assertEqual(stats["healthy_predictions"], 1)
        self.assertEqual(stats["disease_predictions"], 2)
        self.assertEqual(stats["unclassified_scans"], 1)
        self.assertEqual(stats["confidence_sample_count"], 3)
        self.assertEqual(stats["average_confidence"], 86.67)

        self.assertEqual(len(stats["daily_activity"]), 7)
        self.assertEqual(stats["daily_activity"][-1]["count"], 4)

        group_sql, group_params = self.query(0)
        activity_sql, activity_params = self.query(2)

        self.assertIn("where user_id = %s", group_sql)
        self.assertIn("where user_id = %s", activity_sql)

        self.assertEqual(group_params, (1,))

        self.assertEqual(
            activity_params,
            (
                1,
                date(2026, 12, 18),
                date(2026, 12, 25)
            )
        )


if __name__ == "__main__":
    unittest.main(verbosity=2)
