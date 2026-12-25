import argparse
import os
import sys

from pathlib import Path
from importlib.metadata import version


PROJECT_ROOT = Path(__file__).resolve().parent.parent

sys.path.insert(0, str(PROJECT_ROOT))


def preflight():

    from config import Config

    from database.connection import (
        validate_database_configuration
    )

    from services.inference_service import (
        verify_deployment_artifacts,
        MODEL_ID
    )

    from services.recommendation_service import (
        get_supported_classes
    )

    Config.validate()

    validate_database_configuration()

    if version("waitress") != "3.0.2":

        raise RuntimeError(
            "Unsupported Waitress version."
        )

    if Config.IS_PRODUCTION:

        if not Config.UPLOAD_FOLDER.is_dir():

            raise RuntimeError(
                "Production upload directory does not exist."
            )

        if not os.access(
            Config.UPLOAD_FOLDER,
            os.W_OK | os.X_OK
        ):

            raise RuntimeError(
                "Production upload directory is not writable."
            )

    classes = verify_deployment_artifacts()

    if set(classes) != set(get_supported_classes()):

        raise RuntimeError(
            "Model and recommendation class mapping mismatch."
        )

    print("=" * 65)
    print("AGROCARE AI - WSGI PREFLIGHT")
    print("=" * 65)
    print(f"Environment: {Config.ENVIRONMENT}")
    print("Application configuration: PASS")
    print("Database configuration: PASS")
    print("Model artifact integrity: PASS")
    print("Knowledge base compatibility: PASS")
    print(f"Model ID: {MODEL_ID}")
    print("Waitress version: VERIFIED")
    print("Database connections during preflight: 0")
    print("=" * 65)

    return Config


def main():

    parser = argparse.ArgumentParser(
        description="AgroCare AI WSGI server"
    )

    parser.add_argument(
        "--check-only",
        action="store_true"
    )

    parser.add_argument(
        "--port",
        type=int,
        default=8000
    )

    args = parser.parse_args()

    if not 1 <= args.port <= 65535:

        parser.error("Invalid server port.")

    config = preflight()

    if args.check_only:

        print("Preflight: PASSED")
        return

    from services.inference_service import (
        load_inference_engine
    )

    from app import app

    from waitress import serve

    load_inference_engine()

    print("Inference engine: READY")
    print(f"WSGI server: 127.0.0.1:{args.port}")

    serve(
        app,
        host="127.0.0.1",
        port=args.port,
        threads=4,
        connection_limit=64,
        channel_timeout=180,
        max_request_header_size=32768,
        max_request_body_size=config.MAX_CONTENT_LENGTH,
        expose_tracebacks=False,
        clear_untrusted_proxy_headers=True,
        url_scheme=(
            "https" if config.IS_PRODUCTION else "http"
        )
    )


if __name__ == "__main__":
    main()
