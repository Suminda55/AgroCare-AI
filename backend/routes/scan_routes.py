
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



@scan_bp.route(
    "/api/scans/statistics",
    methods=["GET"]
)
def scan_statistics():

    from flask import current_app

    from services.scan_service import (
        get_scan_statistics
    )

    user_id = session.get("user_id")

    if user_id is None:

        return jsonify({
            "success": False,
            "message": "Please login first"
        }), 401

    try:

        result = get_scan_statistics(user_id)

        response = jsonify(result)

        response.headers["Cache-Control"] = "no-store"

        return response, (
            200 if result["success"] else 401
        )

    except Exception:

        current_app.logger.exception(
            "Scan statistics unavailable"
        )

        return jsonify({
            "success": False,
            "message": "Unable to load scan statistics"
        }), 500



@scan_bp.route("/api/scans/search", methods=["GET"])
def search_scan_records():

    from flask import current_app

    from services.scan_service import (
        search_scan_history,
        validate_user_id
    )

    user_id = validate_user_id(
        session.get("user_id")
    )

    if user_id is None:

        return jsonify({
            "success": False,
            "message": "Please login first"
        }), 401

    try:

        search = request.args.get("q", "")
        status = request.args.get("status", "all")

        page = int(
            request.args.get("page", "1")
        )

        page_size = int(
            request.args.get("page_size", "20")
        )

        result = search_scan_history(
            user_id,
            search,
            status,
            page,
            page_size
        )

        response = jsonify(result)

        response.headers["Cache-Control"] = "no-store"

        return response, 200

    except ValueError as exc:

        return jsonify({
            "success": False,
            "message": str(exc)
        }), 400

    except Exception:

        current_app.logger.exception(
            "Scan history search failed"
        )

        return jsonify({
            "success": False,
            "message": "Unable to search scan history"
        }), 500



@scan_bp.route(
    "/api/scans/<int:scan_id>/report",
    methods=["GET"]
)
def scan_report(scan_id):

    from flask import current_app

    from services.scan_service import (
        get_scan_report,
        validate_user_id
    )

    user_id = validate_user_id(
        session.get("user_id")
    )

    if user_id is None:

        return jsonify({
            "success": False,
            "message": "Please login first"
        }), 401

    try:

        result = get_scan_report(
            scan_id,
            user_id
        )

        response = jsonify(result)

        response.headers["Cache-Control"] = "no-store"

        return response, (
            200 if result["success"] else 404
        )

    except Exception:

        current_app.logger.exception(
            "Scan report unavailable"
        )

        return jsonify({
            "success": False,
            "message": "Unable to load scan report"
        }), 500
