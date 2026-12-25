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


def get_scan_statistics(user_id):

    from models.scan_model import (
        get_scan_statistics_by_user
    )

    from services.recommendation_service import (
        get_supported_classes
    )

    user_id = validate_user_id(user_id)

    if user_id is None:

        return {
            "success": False,
            "message": "Invalid user ID"
        }

    supported = set(get_supported_classes())

    data = get_scan_statistics_by_user(user_id)

    total = 0
    healthy = 0
    disease = 0
    unclassified = 0

    confidence_sum = 0.0
    confidence_count = 0

    for row in data["groups"]:

        count = int(row["scan_count"])

        total += count

        label = row["class_key"]

        if isinstance(label, (bytes, bytearray)):

            label = label.decode(
                "utf-8",
                errors="replace"
            )

        if label not in supported:

            unclassified += count
            continue

        if label.endswith("___healthy"):

            healthy += count

        else:

            disease += count

        confidence_sum += float(
            row["confidence_sum"] or 0
        )

        confidence_count += int(
            row["confidence_count"]
        )

    average = (
        round(confidence_sum / confidence_count, 2)
        if confidence_count
        else None
    )

    return {
        "success": True,
        "statistics": {
            "total_scans": total,
            "healthy_predictions": healthy,
            "disease_predictions": disease,
            "unclassified_scans": unclassified,
            "average_confidence": average,
            "confidence_sample_count": confidence_count,
            "daily_activity": data["activity"]
        }
    }



def search_scan_history(
    user_id,
    search="",
    status="all",
    page=1,
    page_size=20
):

    from models.scan_model import search_scans_by_user

    from services.recommendation_service import (
        get_supported_classes,
        get_recommendation
    )

    user_id = validate_user_id(user_id)

    if user_id is None:
        raise ValueError("Invalid user ID.")

    if status not in {
        "all", "healthy", "disease", "unclassified"
    }:
        raise ValueError("Invalid status filter.")

    if not isinstance(search, str):
        raise ValueError("Invalid search value.")

    search = search.strip()

    if (
        len(search) > 80
        or len(search.replace("_", " ").split()) > 8
    ):
        raise ValueError("Search query is too long.")

    if not 1 <= page <= 10000:
        raise ValueError("Invalid page number.")

    if not 1 <= page_size <= 50:
        raise ValueError("Invalid page size.")

    supported = set(get_supported_classes())

    healthy_labels = sorted(
        label for label in supported
        if label.endswith("___healthy")
    )

    disease_labels = sorted(
        supported - set(healthy_labels)
    )

    search_options = {}
    if any(
        "\u0d80" <= char <= "\u0dff" or "\u0b80" <= char <= "\u0bff"
        for char in search
    ):
        from services.disease_localization_service import matching_class_names

        search_options["localized_labels"] = matching_class_names(search)

    scans, total = search_scans_by_user(
        user_id,
        search,
        status,
        page,
        page_size,
        healthy_labels,
        disease_labels,
        **search_options
    )

    for scan in scans:

        label = scan["disease_name"]

        if label in supported:

            recommendation = get_recommendation(label)

            scan["display_name"] = (
                recommendation["crop"] + " - "
                + recommendation["display_name"]
            )

            scan["prediction_status"] = (
                "healthy"
                if label.endswith("___healthy")
                else "disease"
            )

            confidence = scan["confidence"]

            if confidence is not None:

                confidence = float(confidence)

                if (
                    not math.isfinite(confidence)
                    or not 0 <= confidence <= 100
                ):
                    confidence = None

            scan["confidence"] = confidence

        else:

            scan["prediction_status"] = "unclassified"

            scan["display_name"] = (
                label or "Not analyzed yet"
            )

            scan["confidence"] = None

        if scan["scan_date"] is not None:

            scan["scan_date"] = (
                scan["scan_date"].isoformat()
            )

    return {
        "success": True,
        "scans": scans,
        "pagination": {
            "page": page,
            "page_size": page_size,
            "total_count": total,
            "total_pages": (
                (total + page_size - 1) // page_size
            )
        }
    }



def get_scan_report(scan_id, user_id):

    from services.recommendation_service import (
        get_recommendation,
        get_supported_classes
    )

    result = get_scan_details(scan_id, user_id)

    if not result["success"]:

        return {
            "success": False,
            "message": "Scan not found"
        }

    scan = result["scan"]

    label = scan["disease_name"]

    supported = set(get_supported_classes())

    recommendation = None

    confidence = None

    status = "unclassified"

    display_name = label or "Not analyzed yet"

    if label in supported:

        recommendation = get_recommendation(label)

        status = (
            "healthy"
            if label.endswith("___healthy")
            else "disease"
        )

        display_name = (
            recommendation["crop"]
            + " - "
            + recommendation["display_name"]
        )

        value = scan["confidence"]

        if (
            value is not None
            and math.isfinite(value)
            and 0 <= value <= 100
        ):

            confidence = value

    return {
        "success": True,
        "report": {
            "scan_id": scan["scan_id"],
            "scan_date": scan["scan_date"],
            "class_name": label,
            "display_name": display_name,
            "prediction_status": status,
            "confidence": confidence,
            "image_url": (
                f'/api/scans/{scan["scan_id"]}/image'
            ),
            "recommendation": recommendation,
            "guidance_type": "current_knowledge_base",
            "inference_repeated": False
        }
    }
