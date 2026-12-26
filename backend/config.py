import os

from pathlib import Path
from dotenv import load_dotenv


BASE_DIR = Path(__file__).resolve().parent

load_dotenv(BASE_DIR / ".env", override=False)


class Config:

    BASE_DIR = BASE_DIR

    ENVIRONMENT = os.getenv(
        "AGROCARE_ENV",
        "development"
    ).strip().lower()

    IS_DEMO = ENVIRONMENT == "demo"

    # Existing production-hardening flag also covers
    # the isolated public demo deployment.
    IS_PRODUCTION = ENVIRONMENT in {"production", "demo"}

    DEBUG = False

    UPLOAD_FOLDER_SETTING = os.getenv(
        "AGROCARE_UPLOAD_FOLDER",
        ""
    ).strip()

    UPLOAD_FOLDER = (
        Path(UPLOAD_FOLDER_SETTING).expanduser().resolve()
        if UPLOAD_FOLDER_SETTING
        else BASE_DIR / "uploads"
    )

    # Multipart request limit.
    # The detection route separately enforces the 10 MiB image limit.
    MAX_CONTENT_LENGTH = 11 * 1024 * 1024

    ALLOWED_EXTENSIONS = {
        "png", "jpg", "jpeg", "webp", "avif"
    }

    SECRET_KEY = os.getenv("SECRET_KEY")

    SESSION_COOKIE_HTTPONLY = True

    SESSION_COOKIE_SAMESITE = "Lax"

    SESSION_COOKIE_SECURE = IS_PRODUCTION

    @classmethod
    def validate(cls):

        if cls.ENVIRONMENT not in {
            "development",
            "production",
            "demo"
        }:

            raise RuntimeError(
                "Invalid AGROCARE_ENV configuration."
            )

        if not cls.SECRET_KEY or not cls.SECRET_KEY.strip():

            raise RuntimeError(
                "SECRET_KEY is missing."
            )

        if cls.IS_PRODUCTION:

            if len(cls.SECRET_KEY) < 32:

                raise RuntimeError(
                    "Production SECRET_KEY must contain at least 32 characters."
                )

            if not cls.UPLOAD_FOLDER_SETTING:

                raise RuntimeError(
                    "Production upload storage must be configured."
                )

            if not Path(
                cls.UPLOAD_FOLDER_SETTING
            ).expanduser().is_absolute():

                raise RuntimeError(
                    "Production upload storage path must be absolute."
                )

            if cls.UPLOAD_FOLDER.is_relative_to(
                cls.BASE_DIR.parent.resolve()
            ):

                raise RuntimeError(
                    "Production upload storage must be outside the source repository."
                )
