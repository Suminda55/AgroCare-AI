from flask import (
    Blueprint,
    request,
    jsonify,
    session,
    current_app
)

from werkzeug.exceptions import RequestEntityTooLarge

from config import Config

from utils.validators import allowed_file

from services.image_service import save_image
from services.scan_service import save_scan
from services.recommendation_service import get_recommendation

from services.inference_service import (
    predict_image_bytes,
    InvalidImageError,
    InferenceUnavailableError,
    MAX_IMAGE_BYTES
)


disease_bp = Blueprint("disease", __name__)


@disease_bp.route("/api/detect", methods=["POST"])
def detect_disease():

    # Existing authentication protection

    user_id = session.get("user_id")

    if user_id is None:

        return jsonify({
            "success": False,
            "message": "Please login first"
        }), 401

    filename = None

    try:

        # Limit multipart upload size

        upload_limit = MAX_IMAGE_BYTES + 1024 * 1024

        existing_limit = request.max_content_length

        request.max_content_length = (
            min(existing_limit, upload_limit)
            if existing_limit is not None
            else upload_limit
        )

        # Check image upload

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

        if not allowed_file(image.filename):

            return jsonify({
                "success": False,
                "message": "Invalid image format"
            }), 400

        # Read bounded image bytes

        payload = image.stream.read(
            MAX_IMAGE_BYTES + 1
        )

        if len(payload) > MAX_IMAGE_BYTES:

            return jsonify({
                "success": False,
                "message": "Image exceeds 10 MB limit"
            }), 413

        # Optional explicit rice preview mode; legacy clients use V1.
        modes = request.form.getlist("crop_mode")

        if len(modes) > 1 or (modes and modes[0] not in {"v1", "rice"}):
            return jsonify({
                "success": False,
                "message": "Unsupported crop mode"
            }), 400

        if modes == ["rice"]:
            # Lazy import preserves the unchanged V1 startup contract.
            from services.rice_inference_service import (
                is_rice_enabled,
                predict_rice_image_bytes
            )

            if not is_rice_enabled():
                return jsonify({
                    "success": False,
                    "message": "Experimental rice detection is disabled"
                }), 503

            # Neither possible matches nor uncertain rice results are saved.
            # No V1 recommendation lookup or chemical guidance is performed.
            return jsonify(predict_rice_image_bytes(payload)), 200

        # Verified AI inference before saving

        prediction = predict_image_bytes(
            payload
        )

        # Resolve recommendations before persisting the scan

        try:
            recommendation = get_recommendation(
                prediction["class_name"]
            )

        except Exception:

            current_app.logger.exception(
                "Disease recommendation service unavailable"
            )

            return jsonify({
                "success": False,
                "message": "Disease guidance is temporarily unavailable"
            }), 503

        # Restore the upload stream position

        image.stream.seek(0)

        # Save validated original image

        filename = save_image(image)

        # Save scan with real model prediction

        result = save_scan(

            user_id=user_id,

            image_path=filename,

            disease_name=prediction["class_name"],

            confidence=prediction["confidence"]
        )

        if not result["success"]:

            image_path = (
                Config.UPLOAD_FOLDER / filename
            )

            if image_path.exists():

                image_path.unlink()

            return jsonify(result), 400

        # Preserve existing response structure
        # while adding real inference results

        return jsonify({

            "success": True,

            "scan_id": result["scan_id"],

            "filename": filename,

            "message": (
                "Image analyzed and scan saved successfully"
            ),

            "prediction": (
                f'{prediction["crop"]} - '
                f'{prediction["disease"]}'
            ),

            "model_id": prediction["model_id"],

            "disease_name": prediction["class_name"],

            "crop": prediction["crop"],

            "disease": prediction["disease"],

            "confidence": round(
                prediction["confidence"],
                4
            ),

            "top_predictions":
                prediction["top_predictions"],

            "recommendation": recommendation

        }), 201

    except RequestEntityTooLarge:

        return jsonify({
            "success": False,
            "message": "Upload exceeds the allowed size"
        }), 413

    except InvalidImageError as exc:

        return jsonify({
            "success": False,
            "message": str(exc)
        }), 400

    except InferenceUnavailableError:

        current_app.logger.exception(
            "AI inference service unavailable"
        )

        return jsonify({
            "success": False,
            "message": "AI detection is temporarily unavailable"
        }), 503

    except Exception:

        current_app.logger.exception(
            "Image analysis or scan saving failed"
        )

        if filename:

            image_path = (
                Config.UPLOAD_FOLDER / filename
            )

            if image_path.exists():

                image_path.unlink()

        return jsonify({
            "success": False,
            "message": "Unable to process image"
        }), 500