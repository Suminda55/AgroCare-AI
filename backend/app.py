import sys

from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parent.parent

sys.path.insert(0, str(PROJECT_ROOT))

from flask import Flask, jsonify, send_from_directory

from config import Config

from routes.home_routes import home_bp
from routes.disease_routes import disease_bp
from routes.auth_routes import auth_bp

from routes.scan_routes import scan_bp

app = Flask(__name__)

app.config.from_object(Config)

if not app.config["SECRET_KEY"]:
    raise RuntimeError("SECRET_KEY is missing")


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
        "message": "Image is too large"
    }), 413


if __name__ == "__main__":

    app.run(
        host="127.0.0.1",
        port=5000,
        debug=True
    )