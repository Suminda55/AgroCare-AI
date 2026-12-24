import importlib
import secrets
import sys
import types
import unittest

from datetime import datetime
from pathlib import Path
from unittest.mock import Mock, patch

from flask import Flask
import mysql.connector


ROOT = Path(__file__).resolve().parents[1]

sys.path.insert(0, str(ROOT))
sys.path.insert(0, str(ROOT / "backend"))


class AuthIntegrationTests(unittest.TestCase):

    OLD = "synthetic old passphrase"
    NEW = "synthetic new passphrase"
    EMAIL = "farmer@example.test"

    @classmethod
    def setUpClass(cls):

        cls.db_guard = Mock(
            side_effect=AssertionError(
                "Real database access is forbidden"
            )
        )

        cls.db_module = types.ModuleType("database.connection")
        cls.db_module.get_connection = cls.db_guard

        module_patch = patch.dict(
            sys.modules,
            {"database.connection": cls.db_module}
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

        cls.model = importlib.import_module("models.user_model")
        cls.service = importlib.import_module("services.auth_service")
        cls.routes = importlib.import_module("routes.auth_routes")
        cls.security = importlib.import_module("utils.security")

        cls.initial_hash = cls.security.hash_password(cls.OLD)

    def setUp(self):

        self.db_guard.reset_mock()

        self.users = {
            1: {
                "user_id": 1,
                "full_name": "Test Farmer",
                "email": self.EMAIL,
                "password_hash": self.initial_hash,
                "created_at": datetime(2026, 12, 24, 10, 0)
            }
        }

        self.create_mock = Mock(side_effect=self.create_user)
        self.name_mock = Mock(side_effect=self.update_name)
        self.password_mock = Mock(side_effect=self.replace_hash)

        patches = [
            patch.object(self.model, "get_connection", self.db_guard),
            patch.object(self.service, "get_user_by_email", self.by_email),
            patch.object(self.service, "create_user", self.create_mock),
            patch.object(self.routes, "get_user_by_id", self.by_id),
            patch.object(self.model, "get_password_hash_by_id", self.get_hash),
            patch.object(self.model, "update_user_name", self.name_mock),
            patch.object(
                self.model,
                "replace_user_password_hash",
                self.password_mock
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

        self.app.register_blueprint(self.routes.auth_bp)

        self.client = self.app.test_client()

    def tearDown(self):
        self.db_guard.assert_not_called()

    def by_id(self, user_id):
        user = self.users.get(user_id)
        return dict(user) if user else None

    def by_email(self, email):
        for user in self.users.values():
            if user["email"] == email:
                return dict(user)
        return None

    def create_user(self, full_name, email, password_hash):

        user_id = max(self.users, default=0) + 1

        self.users[user_id] = {
            "user_id": user_id,
            "full_name": full_name,
            "email": email,
            "password_hash": password_hash,
            "created_at": datetime(2026, 12, 24)
        }

        return user_id

    def get_hash(self, user_id):

        user = self.users.get(user_id)

        return user["password_hash"] if user else None

    def update_name(self, user_id, full_name):

        if user_id not in self.users:
            return None

        self.users[user_id]["full_name"] = full_name
        return dict(self.users[user_id])

    def replace_hash(self, user_id, expected_hash, new_hash):

        if self.get_hash(user_id) != expected_hash:
            return False

        self.users[user_id]["password_hash"] = new_hash
        return True

    def login(self, client=None, password=None):

        if client is None:
            client = self.client

        return client.post(
            "/api/login",
            json={
                "email": self.EMAIL,
                "password": self.OLD if password is None else password
            }
        )

    def csrf(self, client=None):

        if client is None:
            client = self.client

        response = client.get("/api/profile")

        self.assertEqual(response.status_code, 200)

        token = response.get_json()["csrf_token"]
        self.assertEqual(len(token), 43)

        return {"X-CSRF-Token": token}

    def change_password(self, headers, current=None, new=None):

        return self.client.post(
            "/api/profile/password",
            headers=headers,
            json={
                "current_password": self.OLD if current is None else current,
                "new_password": self.NEW if new is None else new
            }
        )

    def test_registration_normalization_and_password_hash(self):

        response = self.client.post(
            "/api/register",
            json={
                "full_name": "  New Farmer  ",
                "email": "NEW@EXAMPLE.TEST",
                "password": self.NEW
            }
        )

        self.assertEqual(response.status_code, 201)

        user = self.users[2]

        self.assertEqual(user["full_name"], "New Farmer")
        self.assertEqual(user["email"], "new@example.test")
        self.assertNotEqual(user["password_hash"], self.NEW)

        self.assertTrue(
            self.security.verify_password(
                user["password_hash"],
                self.NEW
            )
        )

    def test_invalid_and_duplicate_registration(self):

        for email, password in [
            ("new@example.test", "short"),
            ("new@example.test", "x" * 129),
            (self.EMAIL, self.NEW)
        ]:

            with self.subTest(email=email, length=len(password)):

                response = self.client.post(
                    "/api/register",
                    json={
                        "full_name": "Test",
                        "email": email,
                        "password": password
                    }
                )

                self.assertEqual(response.status_code, 400)

        self.create_mock.assert_not_called()

    def test_login_public_response_and_session_stamp(self):

        response = self.login()

        self.assertEqual(response.status_code, 200)

        body = response.get_json()

        self.assertEqual(
            set(body["user"]),
            {"user_id", "full_name", "email"}
        )

        self.assertNotIn("_session_stamp", body)
        self.assertNotIn("password_hash", response.get_data(as_text=True))

        with self.client.session_transaction() as state:
            self.assertEqual(state["user_id"], 1)
            self.assertEqual(len(state["auth_stamp"]), 64)

    def test_invalid_password_rejected(self):

        self.assertEqual(
            self.login(password="incorrect password").status_code,
            401
        )

        self.assertEqual(
            self.client.get("/api/profile").status_code,
            401
        )

    def test_anonymous_and_legacy_session_rejected(self):

        self.assertEqual(
            self.client.get("/api/profile").status_code,
            401
        )

        with self.client.session_transaction() as state:
            state["user_id"] = 1

        self.assertEqual(
            self.client.get("/api/profile").status_code,
            401
        )

        with self.client.session_transaction() as state:
            self.assertNotIn("user_id", state)

    def test_profile_public_fields_and_no_store(self):

        self.login()

        response = self.client.get("/api/profile")

        self.assertEqual(response.status_code, 200)
        self.assertIn("no-store", response.headers["Cache-Control"])

        self.assertEqual(
            set(response.get_json()["user"]),
            {"user_id", "full_name", "email", "created_at"}
        )

    def test_missing_invalid_and_cross_session_csrf(self):

        self.login()

        other = self.app.test_client()
        self.login(other)

        wrong_session_headers = self.csrf(other)
        self.csrf()

        for headers in [
            {},
            {"X-CSRF-Token": "x" * 43},
            wrong_session_headers
        ]:

            response = self.client.patch(
                "/api/profile",
                headers=headers,
                json={"full_name": "Unauthorized change"}
            )

            self.assertEqual(response.status_code, 403)

        self.name_mock.assert_not_called()

    def test_profile_name_update(self):

        self.login()
        headers = self.csrf()

        response = self.client.patch(
            "/api/profile",
            headers=headers,
            json={"full_name": "  Updated Farmer  "}
        )

        self.assertEqual(response.status_code, 200)
        self.assertEqual(self.users[1]["full_name"], "Updated Farmer")
        self.assertEqual(self.users[1]["email"], self.EMAIL)

        self.name_mock.assert_called_once_with(1, "Updated Farmer")

    def test_profile_invalid_fields_rejected(self):

        self.login()
        headers = self.csrf()

        for payload in [
            {"full_name": ""},
            {"full_name": "x" * 101},
            {"full_name": "a\nb"},
            {"full_name": 123},
            {"full_name": "Test", "email": "other@example.test"},
            {"full_name": "Test", "user_id": 2}
        ]:

            with self.subTest(payload=payload):

                response = self.client.patch(
                    "/api/profile",
                    headers=headers,
                    json=payload
                )

                self.assertEqual(response.status_code, 400)

        self.name_mock.assert_not_called()

    def test_password_csrf_required(self):

        self.login()
        self.csrf()

        response = self.change_password({})

        self.assertEqual(response.status_code, 403)
        self.password_mock.assert_not_called()

    def test_invalid_password_changes_rejected(self):

        self.login()
        headers = self.csrf()

        self.assertEqual(
            self.change_password(
                headers,
                current="wrong current password"
            ).status_code,
            403
        )

        for new_password in ["short", "x" * 129, self.OLD]:

            self.assertEqual(
                self.change_password(
                    headers,
                    new=new_password
                ).status_code,
                400
            )

        self.password_mock.assert_not_called()

    def test_password_change_revokes_both_sessions(self):

        self.assertEqual(self.login().status_code, 200)

        other = self.app.test_client()

        self.assertEqual(self.login(other).status_code, 200)
        self.assertEqual(other.get("/api/profile").status_code, 200)

        response = self.change_password(self.csrf())

        self.assertEqual(response.status_code, 200)

        self.assertTrue(
            response.get_json()["reauthentication_required"]
        )

        self.assertNotEqual(self.get_hash(1), self.initial_hash)

        self.assertEqual(
            self.client.get("/api/profile").status_code, 401
        )

        self.assertEqual(
            other.get("/api/profile").status_code, 401
        )

        self.assertEqual(self.login().status_code, 401)

        self.assertEqual(
            self.login(password=self.NEW).status_code, 200
        )

        self.assertEqual(
            self.client.get("/api/profile").status_code, 200
        )

    def test_concurrent_password_update_conflict(self):

        self.login()
        headers = self.csrf()

        self.password_mock.side_effect = None
        self.password_mock.return_value = False

        response = self.change_password(headers)

        self.assertEqual(response.status_code, 409)

        self.assertEqual(
            self.client.get("/api/profile").status_code,
            401
        )

    def test_logout(self):

        self.login()

        self.assertEqual(
            self.client.post("/api/logout").status_code, 200
        )

        self.assertEqual(
            self.client.get("/api/profile").status_code, 401
        )

    def test_deleted_account_session_rejected(self):

        self.login()

        del self.users[1]

        self.assertEqual(
            self.client.get("/api/profile").status_code, 401
        )


if __name__ == "__main__":
    unittest.main(verbosity=2)
