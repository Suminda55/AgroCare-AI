from flask import Blueprint, jsonify


home_bp = Blueprint("home", __name__)


@home_bp.route("/", methods=["GET"])
def home():

    return jsonify({
        "project": "AgroCare AI",
        "version": "2.0",
        "status": "Backend server is running"
    })

@home_bp.route("/api/localization/diseases", methods=["GET"])
def disease_translation_catalog():
    from flask import Response, current_app
    from services.disease_localization_service import load_translation_catalog

    try:
        payload = load_translation_catalog()
    except (OSError, ValueError, RuntimeError):
        current_app.logger.exception("Disease translation catalog unavailable")
        return jsonify({"success": False, "message": "Translation unavailable"}), 503

    return Response(payload, mimetype="application/json")
