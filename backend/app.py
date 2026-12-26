import sys

from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parent.parent

sys.path.insert(0, str(PROJECT_ROOT))

from flask import Flask, jsonify, request, send_from_directory

from config import Config

from routes.home_routes import home_bp
from routes.disease_routes import disease_bp
from routes.auth_routes import auth_bp

from routes.scan_routes import scan_bp

app = Flask(__name__)

app.config.from_object(Config)

Config.validate()

if getattr(Config, "IS_DEMO", False):
    from services.demo_policy import install_demo_limits

    install_demo_limits(app)

@app.before_request
def limit_account_request_body():

    if request.endpoint not in {
        "auth.login",
        "auth.register",
        "auth.logout",
        "auth.edit_profile",
        "auth.change_password"
    }:

        return None

    limit = 8192

    current_limit = request.max_content_length

    request.max_content_length = (
        min(current_limit, limit)
        if current_limit is not None
        else limit
    )

    if (
        request.content_length is not None
        and request.content_length > request.max_content_length
    ):

        return jsonify({
            "success": False,
            "message": "Request exceeds the allowed size."
        }), 413

    return None


@app.after_request
def apply_security_headers(response):

    response.headers["X-Content-Type-Options"] = "nosniff"

    response.headers["X-Frame-Options"] = "DENY"

    response.headers["Referrer-Policy"] = "no-referrer"

    response.headers["Permissions-Policy"] = (
        "camera=(self), microphone=(), geolocation=()"
    )

    response.headers["Content-Security-Policy"] = (
        "default-src 'none'; "
        "script-src 'self'; "
        "style-src 'self'; "
        "img-src 'self' blob:; "
        "font-src 'self'; "
        "connect-src 'self'; "
        "object-src 'none'; "
        "base-uri 'none'; "
        "form-action 'self'; "
        "frame-ancestors 'none'"
    )

    # Prevent caching of private API responses, including scan images.
    if (
        request.path.startswith("/api/")
        or response.mimetype == "text/html"
    ):

        response.headers["Cache-Control"] = "no-store"

    # Initial conservative HSTS duration.
    # Only enabled for production deployments.
    if Config.IS_PRODUCTION:

        response.headers["Strict-Transport-Security"] = (
            "max-age=86400"
        )

    return response




app.register_blueprint(home_bp)
app.register_blueprint(disease_bp)
app.register_blueprint(auth_bp)
app.register_blueprint(scan_bp)

@app.route("/web/<path:filename>")
def frontend(filename):

    return send_from_directory(
        PROJECT_ROOT / "frontend",
        filename
    )


@app.errorhandler(413)
def file_too_large(error):

    return jsonify({
        "success": False,
        "message": "Request exceeds the allowed size."
    }), 413


if __name__ == "__main__":

    if Config.IS_PRODUCTION:
        raise RuntimeError(
            "Use a production WSGI server in production mode."
        )

    app.run(
        host="127.0.0.1",
        port=5000,
        debug=False
    )