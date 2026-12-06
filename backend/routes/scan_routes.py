
from flask import (
    Blueprint,
    request,
    jsonify,
    session,
    send_from_directory
)

from config import Config

from services.scan_service import (
    get_scan_history,
    get_scan_details
)


scan_bp = Blueprint("scan", __name__)


# Get logged-in user's scan history
@scan_bp.route("/api/scans", methods=["GET"])
def scan_history():

    user_id = session.get("user_id")

    if user_id is None:
        return jsonify({
            "success": False,
            "message": "Please login first"
        }), 401

    limit = request.args.get("limit", "50")

    try:
        limit = int(limit)
    except (TypeError, ValueError):
        return jsonify({
            "success": False,
            "message": "Invalid limit"
        }), 400

    if limit < 1 or limit > 100:
        return jsonify({
            "success": False,
            "message": "Limit must be between 1 and 100"
        }), 400

    result = get_scan_history(user_id, limit)

    return jsonify(result), 200


# Get one scan's details
@scan_bp.route("/api/scans/<int:scan_id>", methods=["GET"])
def scan_details(scan_id):

    user_id = session.get("user_id")

    if user_id is None:
        return jsonify({
            "success": False,
            "message": "Please login first"
        }), 401

    result = get_scan_details(scan_id, user_id)

    if not result["success"]:
        return jsonify(result), 404

    return jsonify(result), 200


# Display uploaded scan image securely
@scan_bp.route(
    "/api/scans/<int:scan_id>/image",
    methods=["GET"]
)
def scan_image(scan_id):

    user_id = session.get("user_id")

    if user_id is None:
        return jsonify({
            "success": False,
            "message": "Please login first"
        }), 401

    result = get_scan_details(scan_id, user_id)

    if not result["success"]:
        return jsonify({
            "success": False,
            "message": "Scan not found"
        }), 404

    filename = result["scan"]["image_path"]

    return send_from_directory(
        Config.UPLOAD_FOLDER,
        filename
    )
