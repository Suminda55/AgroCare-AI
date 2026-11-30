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

    if len(password) < 8 or len(password) > 128:

        return {
            "success": False,
            "message": "Password must contain 8 to 128 characters"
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
    
def login_user(email, password):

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

    return {
        "success": True,
        "message": "Login successful",
        "user": {
            "user_id": user["user_id"],
            "full_name": user["full_name"],
            "email": user["email"]
        }
    }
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