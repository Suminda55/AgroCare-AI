import runpy
import secrets
import sys
import types
import unittest

from pathlib import Path
from unittest.mock import patch

from flask import Blueprint, Response, request


ROOT = Path(__file__).resolve().parents[1]


class HttpSecurityTests(unittest.TestCase):

    def make_application(self, production=False):

        self.account_requests = []

        config_module = types.ModuleType("config")

        class TestConfig:

            SECRET_KEY = secrets.token_hex(32)
            IS_PRODUCTION = production
            DEBUG = False
            MAX_CONTENT_LENGTH = 11 * 1024 * 1024

            @staticmethod
            def validate():
                pass

        config_module.Config = TestConfig

        modules = {
            "config": config_module
        }

        home = Blueprint("home", __name__)
        auth = Blueprint("auth", __name__)
        scan = Blueprint("scan", __name__)
        disease = Blueprint("disease", __name__)

        @home.route("/api/test")
        def api_test():
            return {"success": True}

        def account_view():

            self.account_requests.append(
                request.endpoint
            )

            return {
                "size": len(request.get_data())
            }

        for endpoint, url, method in [
            ("login", "/api/login", "POST"),
            ("register", "/api/register", "POST"),
            ("logout", "/api/logout", "POST"),
            ("edit_profile", "/api/profile", "PATCH"),
            ("change_password", "/api/profile/password", "POST")
        ]:

            auth.add_url_rule(
                url,
                endpoint=endpoint,
                view_func=account_view,
                methods=[method]
            )

        @scan.route("/api/scans/17/image")
        def scan_image():

            return Response(
                b"synthetic-image",
                mimetype="image/jpeg"
            )

        @disease.route("/api/detect", methods=["POST"])
        def detection():

            return {
                "size": len(request.get_data())
            }

        for name, blueprint in [
            ("home", home),
            ("auth", auth),
            ("scan", scan),
            ("disease", disease)
        ]:

            module_name = f"routes.{name}_routes"

            module = types.ModuleType(module_name)

            setattr(
                module,
                f"{name}_bp",
                blueprint
            )

            modules[module_name] = module

        with patch.dict(sys.modules, modules):

            with patch.object(sys, "path", list(sys.path)):

                namespace = runpy.run_path(
                    str(ROOT / "backend" / "app.py"),
                    run_name="agrocare_http_test_app"
                )

        return namespace["app"]

    def setUp(self):

        self.app = self.make_application()

        self.client = self.app.test_client()

    def test_browser_security_headers(self):

        response = self.client.get("/api/test")

        self.assertEqual(
            response.headers["X-Content-Type-Options"],
            "nosniff"
        )

        self.assertEqual(
            response.headers["X-Frame-Options"],
            "DENY"
        )

        self.assertEqual(
            response.headers["Referrer-Policy"],
            "no-referrer"
        )

        self.assertIn(
            "microphone=()",
            response.headers["Permissions-Policy"]
        )

    def test_content_security_policy(self):

        response = self.client.get("/api/test")

        csp = response.headers["Content-Security-Policy"]

        for directive in [
            "default-src 'none'",
            "script-src 'self'",
            "style-src 'self'",
            "img-src 'self' blob:",
            "connect-src 'self'",
            "object-src 'none'",
            "base-uri 'none'",
            "form-action 'self'",
            "frame-ancestors 'none'"
        ]:

            self.assertIn(directive, csp)

        self.assertNotIn("'unsafe-inline'", csp)
        self.assertNotIn("'unsafe-eval'", csp)

    def test_api_response_not_cached(self):

        response = self.client.get("/api/test")

        self.assertEqual(
            response.headers["Cache-Control"],
            "no-store"
        )

    def test_api_error_not_cached(self):

        response = self.client.get("/api/unknown")

        self.assertEqual(response.status_code, 404)

        self.assertEqual(
            response.headers["Cache-Control"],
            "no-store"
        )

    def test_private_scan_image_not_cached(self):

        response = self.client.get("/api/scans/17/image")

        self.assertEqual(response.status_code, 200)

        self.assertEqual(response.mimetype, "image/jpeg")

        self.assertEqual(
            response.headers["Cache-Control"],
            "no-store"
        )

    def test_web_html_not_cached(self):

        response = self.client.get("/web/login.html")

        try:

            self.assertEqual(response.status_code, 200)

            self.assertEqual(
                response.headers["Cache-Control"],
                "no-store"
            )

        finally:
            response.close()

    def test_static_css_remains_accessible(self):

        response = self.client.get("/web/css/main.css")

        try:

            self.assertEqual(response.status_code, 200)

            self.assertEqual(response.mimetype, "text/css")

            self.assertNotIn(
                "no-store",
                response.headers.get("Cache-Control", "")
            )

        finally:
            response.close()

    def test_development_hsts_disabled(self):

        response = self.client.get("/api/test")

        self.assertNotIn(
            "Strict-Transport-Security",
            response.headers
        )

    def test_production_hsts_enabled(self):

        app = self.make_application(
            production=True
        )

        response = app.test_client().get(
            "/api/test",
            base_url="https://example.test"
        )

        self.assertEqual(
            response.headers["Strict-Transport-Security"],
            "max-age=86400"
        )

    def test_oversized_account_requests_rejected(self):

        for url, method in [
            ("/api/login", "POST"),
            ("/api/register", "POST"),
            ("/api/logout", "POST"),
            ("/api/profile", "PATCH"),
            ("/api/profile/password", "POST")
        ]:

            with self.subTest(url=url):

                response = self.client.open(
                    url,
                    method=method,
                    data=b"x" * 8193,
                    content_type="application/json"
                )

                self.assertEqual(
                    response.status_code,
                    413
                )

                self.assertFalse(
                    response.get_json()["success"]
                )

        self.assertEqual(
            self.account_requests,
            []
        )

    def test_account_request_limit_boundary(self):

        response = self.client.post(
            "/api/login",
            data=b"x" * 8192
        )

        self.assertEqual(response.status_code, 200)

        self.assertEqual(
            response.get_json()["size"],
            8192
        )

    def test_detection_not_subject_to_account_limit(self):

        response = self.client.post(
            "/api/detect",
            data=b"x" * 8193
        )

        self.assertEqual(
            response.status_code,
            200
        )

        self.assertEqual(
            response.get_json()["size"],
            8193
        )

    def test_global_request_limit_and_error_headers(self):

        response = self.client.post(
            "/api/detect",
            data=b"x" * (11 * 1024 * 1024 + 1)
        )

        self.assertEqual(response.status_code, 413)

        self.assertFalse(
            response.get_json()["success"]
        )

        self.assertEqual(
            response.headers["Cache-Control"],
            "no-store"
        )

        self.assertIn(
            "Content-Security-Policy",
            response.headers
        )

    def test_account_limit_preserves_stricter_global_limit(self):

        self.app.config["MAX_CONTENT_LENGTH"] = 1024

        response = self.client.post(
            "/api/login",
            data=b"x" * 1025
        )

        self.assertEqual(response.status_code, 413)

        self.assertEqual(self.account_requests, [])


if __name__ == "__main__":
    unittest.main(verbosity=2)
