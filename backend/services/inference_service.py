import hashlib
import os
import io
import json
import threading
import warnings
from pathlib import Path


PROJECT_ROOT = Path(__file__).resolve().parents[2]


def resolve_model_root():

    environment = os.getenv(
        "AGROCARE_ENV",
        "development"
    ).strip().lower()

    if environment not in {
        "development",
        "production",
        "demo"
    }:

        raise RuntimeError("Invalid inference environment.")

    setting = os.getenv(
        "AGROCARE_MODEL_ROOT",
        ""
    ).strip()

    if not setting:

        if environment in {"production", "demo"}:

            raise RuntimeError(
                "Production model storage must be configured."
            )

        return (
            PROJECT_ROOT
            / "ai-model"
            / "models"
            / "deployment_v1"
        )

    path = Path(setting).expanduser()

    if not path.is_absolute():

        raise RuntimeError(
            "Model storage path must be absolute."
        )

    path = path.resolve()

    if (
        environment in {"production", "demo"}
        and path.is_relative_to(PROJECT_ROOT)
    ):

        raise RuntimeError(
            "Production model storage must be outside the source repository."
        )

    return path


MODEL_ROOT = resolve_model_root()

MODEL_ID = "b0_b2_tta_ensemble_v1"

MANIFEST_SHA256 = (
    "24fc56c664bc96e566b13e27620c1b084"
    "72aeef19156fd7cf692f4ac0c97ec33"
)

MAX_IMAGE_BYTES = 10 * 1024 * 1024
MAX_IMAGE_DIMENSION = 4096
MAX_IMAGE_PIXELS = 16_000_000

SUPPORTED_FORMATS = {"JPEG", "PNG"}

_engine = None
_load_lock = threading.Lock()
_predict_lock = threading.Lock()


class InvalidImageError(ValueError):
    pass


class InferenceUnavailableError(RuntimeError):
    pass


def file_sha256(path):

    digest = hashlib.sha256()

    with path.open("rb") as file:

        for chunk in iter(
            lambda: file.read(1024 * 1024),
            b""
        ):
            digest.update(chunk)

    return digest.hexdigest()


def validate_image_bytes(payload):

    from PIL import Image, UnidentifiedImageError

    if not isinstance(payload, bytes) or not payload:
        raise InvalidImageError("No valid image provided")

    if len(payload) > MAX_IMAGE_BYTES:
        raise InvalidImageError("Image exceeds 10 MB limit")

    try:

        with warnings.catch_warnings():

            warnings.simplefilter(
                "error",
                Image.DecompressionBombWarning
            )

            with Image.open(io.BytesIO(payload)) as image:

                if image.format not in SUPPORTED_FORMATS:
                    raise InvalidImageError(
                        "Only JPEG and PNG images are supported"
                    )

                width, height = image.size

                if (
                    width <= 0
                    or height <= 0
                    or width > MAX_IMAGE_DIMENSION
                    or height > MAX_IMAGE_DIMENSION
                    or width * height > MAX_IMAGE_PIXELS
                ):
                    raise InvalidImageError(
                        "Unsupported image dimensions"
                    )

                if getattr(image, "n_frames", 1) != 1:
                    raise InvalidImageError(
                        "Animated images are not supported"
                    )

                image.verify()

    except InvalidImageError:
        raise

    except (
        UnidentifiedImageError,
        OSError,
        ValueError,
        SyntaxError,
        Image.DecompressionBombError,
        Image.DecompressionBombWarning
    ) as exc:

        raise InvalidImageError(
            "Invalid or corrupted image"
        ) from exc


def verify_deployment_artifacts():

    manifest_path = (
        MODEL_ROOT / "deployment_manifest_v1.json"
    )

    if file_sha256(manifest_path) != MANIFEST_SHA256:
        raise RuntimeError(
            "Deployment manifest integrity failed"
        )

    manifest = json.loads(
        manifest_path.read_bytes()
    )

    if manifest["deployment_id"] != MODEL_ID:
        raise RuntimeError("Invalid deployment ID")

    expected_files = {

        "efficientnetv2b0_stage2_best.keras",

        "efficientnetv2b2_best.keras",

        "agrocare_final_inference_selection_v1.json"
    }

    records = manifest["files"]

    if (
        len(records) != 3
        or {
            record["filename"]
            for record in records
        } != expected_files
    ):
        raise RuntimeError(
            "Invalid deployment file inventory"
        )

    for record in records:

        path = MODEL_ROOT / record["filename"]

        if (
            not path.is_file()
            or path.stat().st_size != record["size_bytes"]
            or file_sha256(path) != record["sha256"]
        ):
            raise RuntimeError(
                "Deployment file integrity failed"
            )

    selection = json.loads(
        (
            MODEL_ROOT /
            "agrocare_final_inference_selection_v1.json"
        ).read_bytes()
    )

    class_names = tuple(
        selection["class_names"]
    )

    if (
        len(class_names) != 38
        or len(set(class_names)) != 38
    ):
        raise RuntimeError("Invalid class mapping")

    return class_names


def load_inference_engine():

    global _engine

    if _engine is not None:
        return _engine

    with _load_lock:

        if _engine is not None:
            return _engine

        try:

            import tensorflow as tf
            import keras
            import numpy as np

            if (
                tf.__version__ != "2.21.0"
                or keras.__version__ != "3.15.1"
                or np.__version__ != "2.1.3"
            ):
                raise RuntimeError(
                    "Unsupported inference environment"
                )

            class_names = verify_deployment_artifacts()

            b0 = keras.models.load_model(

                MODEL_ROOT /
                "efficientnetv2b0_stage2_best.keras",

                compile=False,
                safe_mode=True
            )

            b2 = keras.models.load_model(

                MODEL_ROOT /
                "efficientnetv2b2_best.keras",

                compile=False,
                safe_mode=True
            )

            if (
                tuple(b0.input_shape[1:]) != (224, 224, 3)
                or tuple(b2.input_shape[1:]) != (256, 256, 3)
                or b0.output_shape[-1] != 38
                or b2.output_shape[-1] != 38
                or b0.count_params() != 5967990
                or b2.count_params() != 8822916
            ):
                raise RuntimeError(
                    "Unexpected model architecture"
                )

            _engine = {
                "tf": tf,
                "np": np,
                "b0": b0,
                "b2": b2,
                "class_names": class_names
            }

            return _engine

        except Exception as exc:

            raise InferenceUnavailableError(
                "AI inference engine is unavailable"
            ) from exc


def predict_tta(model, decoded, resolution, tf, np):

    image = tf.image.resize(
        decoded,
        [resolution, resolution],
        method="bilinear"
    )

    image = tf.cast(image, tf.float32)

    image = tf.expand_dims(image, axis=0)

    views = [
        image,
        tf.image.flip_left_right(image),
        tf.image.flip_up_down(image),
        tf.reverse(image, axis=[1, 2])
    ]

    outputs = []

    for view in views:

        probabilities = model(
            view,
            training=False
        ).numpy()

        if (
            probabilities.shape != (1, 38)
            or not np.all(np.isfinite(probabilities))
            or np.any(probabilities < 0)
            or np.any(probabilities > 1)
            or not np.allclose(
                probabilities.sum(axis=1),
                1.0,
                atol=1e-5
            )
        ):
            raise InferenceUnavailableError(
                "Invalid model output"
            )

        outputs.append(probabilities)

    return np.mean(
        np.stack(outputs),
        axis=0
    )[0]


def predict_image_bytes(payload):

    validate_image_bytes(payload)

    engine = load_inference_engine()

    tf = engine["tf"]
    np = engine["np"]

    try:

        decoded = tf.io.decode_image(
            payload,
            channels=3,
            expand_animations=False
        )

        decoded.set_shape([None, None, 3])

    except (tf.errors.OpError, ValueError) as exc:

        raise InvalidImageError(
            "Unable to decode image"
        ) from exc

    with _predict_lock:

        b0_probabilities = predict_tta(
            engine["b0"],
            decoded,
            224,
            tf,
            np
        )

        b2_probabilities = predict_tta(
            engine["b2"],
            decoded,
            256,
            tf,
            np
        )

    ensemble = (
        0.5 * b0_probabilities
        + 0.5 * b2_probabilities
    )

    ranked = np.argsort(
        -ensemble,
        kind="stable"
    )[:3]

    top_predictions = []

    for index in ranked:

        index = int(index)

        class_name = engine["class_names"][index]

        crop, _, disease = class_name.partition("___")

        top_predictions.append({

            "class_index": index,

            "class_name": class_name,

            "crop": crop.replace("_", " "),

            "disease": disease.replace("_", " "),

            "confidence": float(
                ensemble[index] * 100
            )
        })

    best = top_predictions[0]

    return {

        "model_id": MODEL_ID,

        "class_index": best["class_index"],

        "class_name": best["class_name"],

        "crop": best["crop"],

        "disease": best["disease"],

        "confidence": best["confidence"],

        "top_predictions": top_predictions
    }