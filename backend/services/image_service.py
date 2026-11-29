from uuid import uuid4
from werkzeug.utils import secure_filename
from config import Config


def save_image(image):

    Config.UPLOAD_FOLDER.mkdir(
        parents=True,
        exist_ok=True
    )

    original_name = secure_filename(image.filename)

    filename = f"{uuid4().hex}_{original_name}"

    filepath = Config.UPLOAD_FOLDER / filename

    image.save(filepath)

    return filename