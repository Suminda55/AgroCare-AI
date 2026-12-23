from flask import Blueprint, request, jsonify, session

from services.auth_service import (
    register_user,
    login_user
)

from models.user_model import get_user_by_id


auth_bp = Blueprint("auth", __name__)

@auth_bp.route("/api/register", methods=["POST"])
def register():

    data = request.get_json(silent=True)

    if not isinstance(data, dict):

        return jsonify({
            "success": False,
            "message": "Invalid request"
        }), 400

    full_name = data.get("full_name", "")
    email = data.get("email", "")
    password = data.get("password", "")

    if not all(isinstance(value, str) for value in
               (full_name, email, password)):

        return jsonify({
            "success": False,
            "message": "Invalid input"
        }), 400

    if "@" not in email:

        return jsonify({
            "success": False,
            "message": "Invalid email address"
        }), 400

    result = register_user(
        full_name,
        email,
        password
    )

    if result["success"]:

        return jsonify(result), 201

    return jsonify(result), 400

@auth_bp.route("/api/login", methods=["POST"])
def login():

    data = request.get_json(silent=True)

    if not isinstance(data, dict):

        return jsonify({
            "success": False,
            "message": "Invalid request"
        }), 400

    email = data.get("email", "")
    password = data.get("password", "")

    if not isinstance(email, str) or \
       not isinstance(password, str):

        return jsonify({
            "success": False,
            "message": "Invalid input"
        }), 400

    from flask import current_app

    result = login_user(
        email,
        password,
        current_app.secret_key
    )

    if result["success"]:

        session.clear()

        session["user_id"] = result["user"]["user_id"]

        session["auth_stamp"] = result.pop(
            "_session_stamp"
        )

        return jsonify(result), 200

    return jsonify(result), 401

@auth_bp.route("/api/logout", methods=["POST"])
def logout():

    session.clear()

    return jsonify({
        "success": True,
        "message": "Logout successful"
    }), 200
    
@auth_bp.route("/api/profile", methods=["GET"])
def profile():

    import secrets

    from flask import current_app

    def respond(data, status):

        response = jsonify(data)

        response.headers["Cache-Control"] = "no-store"

        return response, status

    user_id = session.get("user_id")

    if type(user_id) is not int or user_id <= 0:

        session.clear()

        return respond({
            "success": False,
            "message": "Please login first"
        }, 401)

    try:

        user = get_user_by_id(user_id)

        if not user:

            session.clear()

            return respond({
                "success": False,
                "message": "User not found"
            }, 404)

        public_profile = {
            "user_id": user["user_id"],
            "full_name": user["full_name"],
            "email": user["email"],
            "created_at": (
                user["created_at"].isoformat()
                if user["created_at"] is not None
                else None
            )
        }

        csrf_token = session.get("profile_csrf_token")

        if (
            not isinstance(csrf_token, str)
            or len(csrf_token) != 43
        ):

            csrf_token = secrets.token_urlsafe(32)

            session["profile_csrf_token"] = csrf_token

        return respond({
            "success": True,
            "user": public_profile,
            "csrf_token": csrf_token
        }, 200)

    except Exception:

        current_app.logger.exception(
            "Profile retrieval failed"
        )

        return respond({
            "success": False,
            "message": "Unable to load profile"
        }, 500)



def _profile_csrf_valid():

    import secrets

    expected = session.get("profile_csrf_token")

    provided = request.headers.get(
        "X-CSRF-Token",
        ""
    )

    if (
        not isinstance(expected, str)
        or len(expected) != 43
        or len(provided) != 43
        or not expected.isascii()
        or not provided.isascii()
    ):

        return False

    return secrets.compare_digest(
        expected,
        provided
    )


def _profile_json(data, status):

    response = jsonify(data)

    response.headers["Cache-Control"] = "no-store"

    return response, status


@auth_bp.route("/api/profile", methods=["PATCH"])
def edit_profile():

    from flask import current_app

    from services.auth_service import (
        update_profile_name
    )

    user_id = session.get("user_id")

    if type(user_id) is not int or user_id <= 0:

        session.clear()

        return _profile_json({
            "success": False,
            "message": "Please login first"
        }, 401)

    if not _profile_csrf_valid():

        return _profile_json({
            "success": False,
            "message": "Invalid security token. Reload the profile."
        }, 403)

    request.max_content_length = 8192

    data = request.get_json(silent=True)

    if (
        not isinstance(data, dict)
        or set(data) != {"full_name"}
    ):

        return _profile_json({
            "success": False,
            "message": "Only full name updates are supported."
        }, 400)

    try:

        user = update_profile_name(
            user_id,
            data["full_name"]
        )

        if user is None:

            session.clear()

            return _profile_json({
                "success": False,
                "message": "User not found"
            }, 404)

        return _profile_json({
            "success": True,
            "message": "Profile updated successfully",
            "user": user
        }, 200)

    except ValueError as exc:

        return _profile_json({
            "success": False,
            "message": str(exc)
        }, 400)

    except Exception:

        current_app.logger.exception(
            "Profile update failed"
        )

        return _profile_json({
            "success": False,
            "message": "Unable to update profile"
        }, 500)



@auth_bp.route(
    "/api/profile/password",
    methods=["POST"]
)
def change_password():

    from flask import current_app

    from services.auth_service import (
        change_user_password
    )

    user_id = session.get("user_id")

    if type(user_id) is not int or user_id <= 0:

        session.clear()

        return _profile_json({
            "success": False,
            "message": "Please login first"
        }, 401)

    if not _profile_csrf_valid():

        return _profile_json({
            "success": False,
            "message": "Invalid security token. Reload the profile."
        }, 403)

    request.max_content_length = 8192

    data = request.get_json(silent=True)

    if (
        not isinstance(data, dict)
        or set(data) != {
            "current_password",
            "new_password"
        }
    ):

        return _profile_json({
            "success": False,
            "message": "Invalid password change request."
        }, 400)

    try:

        result = change_user_password(
            user_id,
            data["current_password"],
            data["new_password"]
        )

        if result == "not_found":

            session.clear()

            return _profile_json({
                "success": False,
                "message": "User not found"
            }, 404)

        if result == "invalid_current":

            return _profile_json({
                "success": False,
                "message": "Current password is incorrect."
            }, 403)

        if result == "conflict":

            session.clear()

            return _profile_json({
                "success": False,
                "message": "Account changed. Please log in again."
            }, 409)

        if result != "success":

            raise RuntimeError(
                "Unexpected password change result."
            )

        session.clear()

        return _profile_json({
            "success": True,
            "message": "Password changed. Please log in again.",
            "reauthentication_required": True
        }, 200)

    except ValueError as exc:

        return _profile_json({
            "success": False,
            "message": str(exc)
        }, 400)

    except Exception:

        current_app.logger.exception(
            "Password change failed"
        )

        return _profile_json({
            "success": False,
            "message": "Unable to change password"
        }, 500)



@auth_bp.before_app_request
def verify_authenticated_session():

    import secrets

    from flask import current_app

    from models.user_model import (
        get_password_hash_by_id
    )

    from utils.security import (
        make_password_session_stamp
    )

    if not request.path.startswith("/api/"):

        return None

    if request.endpoint in {
        "auth.login",
        "auth.register",
        "auth.logout"
    }:

        return None

    user_id = session.get("user_id")

    if user_id is None:

        return None

    stamp = session.get("auth_stamp")

    if (
        type(user_id) is not int
        or user_id <= 0
        or not isinstance(stamp, str)
        or len(stamp) != 64
        or not stamp.isascii()
    ):

        session.clear()

        return _profile_json({
            "success": False,
            "message": "Session expired. Please log in again."
        }, 401)

    try:

        password_hash = get_password_hash_by_id(
            user_id
        )

        if password_hash is not None:

            expected = make_password_session_stamp(
                user_id,
                password_hash,
                current_app.secret_key
            )

            if secrets.compare_digest(
                stamp,
                expected
            ):

                return None

        session.clear()

        return _profile_json({
            "success": False,
            "message": "Session expired. Please log in again."
        }, 401)

    except Exception:

        current_app.logger.exception(
            "Session verification failed"
        )

        return _profile_json({
            "success": False,
            "message": "Authentication temporarily unavailable."
        }, 503)
