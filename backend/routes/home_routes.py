from flask import Blueprint, jsonify


home_bp = Blueprint("home", __name__)


@home_bp.route("/", methods=["GET"])
def home():

    return jsonify({
        "project": "AgroCare AI",
        "version": "2.0",
        "status": "Backend server is running"
    })