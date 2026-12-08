
import math

from models.scan_model import (
    create_scan,
    get_scans_by_user,
    get_scan_by_id,
    get_scan_count_by_user
)


def validate_user_id(user_id):

    try:
        user_id = int(user_id)
    except (TypeError, ValueError):
        return None

    if user_id <= 0:
        return None

    return user_id


def save_scan(user_id, image_path, disease_name=None, confidence=None):

    user_id = validate_user_id(user_id)

    if user_id is None:
        return {
            "success": False,
            "message": "Invalid user ID"
        }

    if not isinstance(image_path, str):
        return {
            "success": False,
            "message": "Invalid image path"
        }

    image_path = image_path.strip()

    if not image_path or len(image_path) > 255:
        return {
            "success": False,
            "message": "Invalid image path"
        }

    if disease_name is not None:

        if not isinstance(disease_name, str):
            return {
                "success": False,
                "message": "Invalid disease name"
            }

        disease_name = disease_name.strip()

        if len(disease_name) > 100:
            return {
                "success": False,
                "message": "Disease name is too long"
            }

        if not disease_name:
            disease_name = None

    if confidence is not None:

        try:
            confidence = float(confidence)
        except (TypeError, ValueError):
            return {
                "success": False,
                "message": "Invalid confidence value"
            }

        if not math.isfinite(confidence) or not 0 <= confidence <= 100:
            return {
                "success": False,
                "message": "Confidence must be between 0 and 100"
            }

    scan_id = create_scan(
        user_id,
        image_path,
        disease_name,
        confidence
    )

    return {
        "success": True,
        "message": "Scan saved successfully",
        "scan_id": scan_id
    }


def get_scan_history(user_id, limit=50):

    user_id = validate_user_id(user_id)

    if user_id is None:
        return {
            "success": False,
            "message": "Invalid user ID"
        }

    scans = get_scans_by_user(user_id, limit)

    # Get total number of scans
    total_count = get_scan_count_by_user(user_id)

    for scan in scans:

        if scan["confidence"] is not None:
            scan["confidence"] = float(scan["confidence"])

        if scan["scan_date"] is not None:
            scan["scan_date"] = scan["scan_date"].isoformat()

    return {
        "success": True,
        "scans": scans,
        "total_count": total_count
    }
def get_scan_details(scan_id, user_id):

    user_id = validate_user_id(user_id)

    if user_id is None:
        return {
            "success": False,
            "message": "Invalid user ID"
        }

    try:
        scan_id = int(scan_id)
    except (TypeError, ValueError):
        return {
            "success": False,
            "message": "Invalid scan ID"
        }

    if scan_id <= 0:
        return {
            "success": False,
            "message": "Invalid scan ID"
        }


    scan = get_scan_by_id(scan_id, user_id)

    if not scan:
        return {
            "success": False,
            "message": "Scan not found"
        }

    if scan["confidence"] is not None:
        scan["confidence"] = float(scan["confidence"])

    if scan["scan_date"] is not None:
        scan["scan_date"] = scan["scan_date"].isoformat()

    return {
        "success": True,
        "scan": scan
    }