from pathlib import Path

from flask import (
    Blueprint,
    request,
    jsonify,
    session,
    current_app
)

from config import Config

from utils.validators import allowed_file
from services.image_service import save_image
from services.scan_service import save_scan


disease_bp = Blueprint("disease", __name__)


@disease_bp.route("/api/detect", methods=["POST"])
def detect_disease():

    # Check login
    user_id = session.get("user_id")

    if user_id is None:

        return jsonify({
            "success": False,
            "message": "Please login first"
        }), 401

    # Check image
    if "image" not in request.files:

        return jsonify({
            "success": False,
            "message": "No image uploaded"
        }), 400

    image = request.files["image"]

    if image.filename == "":

        return jsonify({
            "success": False,
            "message": "No image selected"
        }), 400

    # Validate image
    if not allowed_file(image.filename):

        return jsonify({
            "success": False,
            "message": "Invalid image format"
        }), 400

    filename = None

    try:

        # Save image
        filename = save_image(image)

        # Save scan in database
        result = save_scan(
            user_id=user_id,
            image_path=filename
        )

        if not result["success"]:

            image_path = Config.UPLOAD_FOLDER / filename

            if image_path.exists():
                image_path.unlink()

            return jsonify(result), 400

        return jsonify({

            "success": True,

            "scan_id": result["scan_id"],

            "filename": filename,

            "message": "Image uploaded and scan saved successfully",

            "prediction": "AI model not connected yet"

        }), 201

    except Exception:

        current_app.logger.exception(
            "Image upload or scan saving failed"
        )

        # Remove uploaded image if database saving fails
        if filename:

            image_path = Config.UPLOAD_FOLDER / filename

            if image_path.exists():
                image_path.unlink()

        return jsonify({

            "success": False,

            "message": "Unable to process image"

        }), 500