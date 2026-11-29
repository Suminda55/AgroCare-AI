from pathlib import Path


class Config:

    BASE_DIR = Path(__file__).resolve().parent

    UPLOAD_FOLDER = BASE_DIR / "uploads"

    MAX_CONTENT_LENGTH = 10 * 1024 * 1024

    ALLOWED_EXTENSIONS = {
        "png", "jpg", "jpeg", "webp", "avif"
    }