from flask import Blueprint, request, jsonify

from utils.validators import allowed_file
from services.image_service import save_image


disease_bp = Blueprint("disease", __name__)


@disease_bp.route("/api/detect", methods=["POST"])
def detect_disease():

    if "image" not in request.files:

        return jsonify({
            "message": "No image uploaded"
        }), 400

    image = request.files["image"]

    if image.filename == "":

        return jsonify({
            "message": "No image selected"
        }), 400

    if not allowed_file(image.filename):

        return jsonify({
            "message": "Invalid image format"
        }), 400

    filename = save_image(image)

    return jsonify({

        "success": True,

        "filename": filename,

        "message": "Image uploaded successfully",

        "prediction": "AI model not connected yet"

    }), 200