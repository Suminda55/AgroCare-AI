from flask import Flask, jsonify
from flask_cors import CORS

from config import Config
from routes.home_routes import home_bp
from routes.disease_routes import disease_bp


app = Flask(__name__)

app.config.from_object(Config)

CORS(app)

app.register_blueprint(home_bp)

app.register_blueprint(disease_bp)


@app.errorhandler(413)
def file_too_large(error):

    return jsonify({
        "message": "Image is too large"
    }), 413


if __name__ == "__main__":

    app.run(
        host="127.0.0.1",
        port=5000,
        debug=True
    )