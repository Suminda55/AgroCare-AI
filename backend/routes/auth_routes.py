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