from mysql.connector import IntegrityError

from models.user_model import (
    create_user,
    get_user_by_email
)

from utils.security import (
    hash_password,
    verify_password
)

def register_user(full_name, email, password):

    full_name = full_name.strip()
    email = email.strip().lower()

    if not full_name or not email or not password:

        return {
            "success": False,
            "message": "All fields are required"
        }

    if len(full_name) > 100 or len(email) > 255:

        return {
            "success": False,
            "message": "Name or email is too long"
        }

    if len(password) < 15 or len(password) > 128:

        return {
            "success": False,
            "message": "Password must contain 15 to 128 characters"
        }

    existing_user = get_user_by_email(email)

    if existing_user:

        return {
            "success": False,
            "message": "Email already registered"
        }

    password_hash = hash_password(password)

    try:

        user_id = create_user(
            full_name,
            email,
            password_hash
        )

    except IntegrityError:

        return {
            "success": False,
            "message": "Unable to register user"
        }

    return {
        "success": True,
        "message": "Registration successful",
        "user_id": user_id
    }
    
def login_user(email, password, session_secret=None):

    email = email.strip().lower()

    user = get_user_by_email(email)

    if not user:

        return {
            "success": False,
            "message": "Invalid email or password"
        }

    if not verify_password(
        user["password_hash"],
        password
    ):

        return {
            "success": False,
            "message": "Invalid email or password"
        }

    result = {
        "success": True,
        "message": "Login successful",
        "user": {
            "user_id": user["user_id"],
            "full_name": user["full_name"],
            "email": user["email"]
        }
    }

    if session_secret is not None:

        from utils.security import (
            make_password_session_stamp
        )

        result["_session_stamp"] = (
            make_password_session_stamp(
                user["user_id"],
                user["password_hash"],
                session_secret
            )
        )

    return result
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

    result = login_user(email, password)

    if result["success"]:

        session.clear()

        session["user_id"] = result["user"]["user_id"]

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

    user_id = session.get("user_id")

    if user_id is None:

        return jsonify({
            "success": False,
            "message": "Please login first"
        }), 401

    user = get_user_by_id(user_id)

    if not user:

        session.clear()

        return jsonify({
            "success": False,
            "message": "User not found"
        }), 404

    return jsonify({
        "success": True,
        "user": user
    }), 200


def update_profile_name(user_id, full_name):

    import unicodedata

    from models.user_model import update_user_name

    if type(user_id) is not int or user_id <= 0:

        raise ValueError("Invalid user ID.")

    if not isinstance(full_name, str):

        raise ValueError("Full name must be text.")

    full_name = full_name.strip()

    if not full_name or len(full_name) > 100:

        raise ValueError(
            "Full name must contain 1 to 100 characters."
        )

    if any(
        unicodedata.category(char) == "Cc"
        for char in full_name
    ):

        raise ValueError(
            "Full name contains invalid characters."
        )

    user = update_user_name(
        user_id,
        full_name
    )

    if user is None:

        return None

    return {
        "user_id": user["user_id"],
        "full_name": user["full_name"],
        "email": user["email"],
        "created_at": (
            user["created_at"].isoformat()
            if user["created_at"] is not None
            else None
        )
    }



def change_user_password(
    user_id,
    current_password,
    new_password
):

    from models.user_model import (
        get_password_hash_by_id,
        replace_user_password_hash
    )

    if type(user_id) is not int or user_id <= 0:

        raise ValueError("Invalid user ID.")

    if not isinstance(current_password, str):

        raise ValueError("Invalid current password.")

    if not 1 <= len(current_password) <= 128:

        raise ValueError("Invalid current password.")

    if not isinstance(new_password, str):

        raise ValueError("Invalid new password.")

    if not 15 <= len(new_password) <= 128:

        raise ValueError(
            "New password must contain 15 to 128 characters."
        )

    if current_password == new_password:

        raise ValueError(
            "Choose a password different from your current password."
        )

    existing_hash = get_password_hash_by_id(user_id)

    if existing_hash is None:

        return "not_found"

    if not verify_password(
        existing_hash,
        current_password
    ):

        return "invalid_current"

    new_hash = hash_password(new_password)

    updated = replace_user_password_hash(
        user_id,
        existing_hash,
        new_hash
    )

    return "success" if updated else "conflict"
