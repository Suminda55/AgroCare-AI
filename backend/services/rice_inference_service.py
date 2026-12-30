"""Feature-gated experimental rice inference; never saves scans."""
import io
import json
import math
import os
import threading
from pathlib import Path

from services.inference_service import (
    InvalidImageError,
    InferenceUnavailableError,
    file_sha256,
    validate_image_bytes,
)

PROJECT_ROOT = Path(__file__).resolve().parents[2]
MODEL_ID = "rice_efficientnetv2b2_v1"
MANIFEST_SHA256 = "a290e8e783d128eec1bad08f1c60479b8af4320b2fddef62042e811378ff63bc"
MODEL_FILE = "rice_efficientnetv2b2.keras"
EXPECTED_FILES = frozenset({
    MODEL_FILE,
    "class_mapping.json",
    "inference_config.json",
    "training_metadata.json",
    "validation_report.json",
})
CLASS_NAMES = (
    "Bacterial Leaf Blight",
    "Brown Spot",
    "Healthy Rice Leaf",
    "Leaf Blast",
    "Leaf scald",
    "Narrow Brown Leaf Spot",
    "Rice Hispa",
    "Sheath Blight",
)
INPUT_SIZE = 260
TEMPERATURE = 1.024648847700058
CONFIDENCE_THRESHOLD = 0.80
_engine = None
_load_lock = threading.Lock()
_predict_lock = threading.Lock()


def is_rice_enabled():
    """Production cannot opt in to an unfield-validated candidate."""
    return (
        os.getenv("AGROCARE_RICE_ENABLED", "").strip() == "1"
        and os.getenv("AGROCARE_ENV", "development").strip().lower()
        in {"development", "demo"}
    )


def resolve_rice_model_root():
    setting = os.getenv("AGROCARE_RICE_MODEL_ROOT", "").strip()
    path = Path(setting).expanduser()
    if not setting or not path.is_absolute():
        raise RuntimeError("An absolute rice model storage path is required")
    path = path.resolve()
    if path.is_relative_to(PROJECT_ROOT):
        raise RuntimeError("Rice model storage must be outside the repository")
    return path


def verify_rice_artifacts(root):
    """Verify the exact evaluated candidate, not a replaceable manifest."""
    root = Path(root).resolve()
    manifest_path = root / "sha256_manifest.json"
    if file_sha256(manifest_path) != MANIFEST_SHA256:
        raise RuntimeError("Rice candidate manifest integrity failed")
    manifest = json.loads(manifest_path.read_bytes())
    if not isinstance(manifest, dict) or set(manifest) != EXPECTED_FILES:
        raise RuntimeError("Unexpected rice artifact inventory")
    for filename, digest in manifest.items():
        path = root / filename
        if not path.is_file() or file_sha256(path) != digest:
            raise RuntimeError("Rice candidate artifact integrity failed")

    config = json.loads((root / "inference_config.json").read_bytes())
    if (
        config.get("model_id") != MODEL_ID
        or config.get("input_size") != [260, 260, 3]
        or config.get("output_classes") != 8
        or config.get("temperature") != TEMPERATURE
        or config.get("confidence_threshold") != CONFIDENCE_THRESHOLD
        or config.get("field_validation_completed") is not False
        or config.get("unknown_crop_detection") is not False
        or config.get("preprocessing") != {
            "exif_transpose": True,
            "color_mode": "RGB",
            "resize_method": "LANCZOS",
            "padding": [0, 0, 0],
            "pixel_range": [0, 255],
            "embedded_preprocessing": True,
        }
    ):
        raise RuntimeError("Rice configuration does not match the tested policy")

    mapping = json.loads((root / "class_mapping.json").read_bytes())
    if set(mapping) != set(CLASS_NAMES) or any(
        mapping[name].get("index") != index
        for index, name in enumerate(CLASS_NAMES)
    ):
        raise RuntimeError("Rice class mapping does not match the evaluated model")
    return CLASS_NAMES


def load_rice_engine():
    global _engine
    if not is_rice_enabled():
        raise InferenceUnavailableError("Experimental rice detection is disabled")
    with _load_lock:
        try:
            root = resolve_rice_model_root()
            if _engine is not None and _engine["root"] == root:
                return _engine

            import tensorflow as tf
            import keras
            import numpy as np

            if (
                tf.__version__ != "2.21.0"
                or keras.__version__ != "3.15.1"
                or np.__version__ != "2.1.3"
            ):
                raise RuntimeError("Unsupported inference environment")

            verify_rice_artifacts(root)
            model = keras.models.load_model(
                root / MODEL_FILE, compile=False, safe_mode=True
            )
            if (
                tuple(model.input_shape[1:]) != (260, 260, 3)
                or model.output_shape[-1] != 8
                or model.count_params() != 8780646
            ):
                raise RuntimeError("Unexpected rice model architecture")
            _engine = {"model": model, "np": np, "root": root}
            return _engine
        except Exception as exc:
            raise InferenceUnavailableError(
                "Experimental rice inference is unavailable"
            ) from exc


def calibrate_probabilities(raw):
    """Same temperature scaling as the locked local holdout evaluation."""
    try:
        raw = tuple(float(x) for x in raw)
    except (TypeError, ValueError, OverflowError) as exc:
        raise InferenceUnavailableError("Invalid rice model output") from exc
    if (
        len(raw) != 8
        or any(not math.isfinite(p) or p < 0.0 or p > 1.0 for p in raw)
        or not math.isclose(math.fsum(raw), 1.0, abs_tol=1e-5, rel_tol=1e-5)
    ):
        raise InferenceUnavailableError("Invalid rice model output")

    scaled = [math.log(max(p, 1e-12)) / TEMPERATURE for p in raw]
    maximum = max(scaled)
    exponentials = [math.exp(x - maximum) for x in scaled]
    total = math.fsum(exponentials)
    return tuple(x / total for x in exponentials)


def summarize_rice_prediction(raw):
    probabilities = calibrate_probabilities(raw)
    index = max(range(8), key=probabilities.__getitem__)
    confidence = probabilities[index]
    accepted = confidence >= CONFIDENCE_THRESHOLD
    # Do not expose a guessed disease when abstaining. High confidence
    # does not establish rice identity, disease correctness or treatment.
    return {
        "success": True,
        "crop_mode": "rice",
        "model_id": MODEL_ID,
        "crop": "Rice",
        "experimental": True,
        "field_validated": False,
        "review_required": True,
        "saved": False,
        "status": "possible_match" if accepted else "uncertain",
        "class_index": index if accepted else None,
        "disease": CLASS_NAMES[index] if accepted else None,
        "confidence": round(confidence * 100, 4),
        "confidence_threshold": CONFIDENCE_THRESHOLD * 100,
        "recommendation": None,
        "message": (
            "Possible rice condition; expert confirmation is required."
            if accepted else
            "Unable to confidently identify this rice condition."
        ),
        "disclaimer": (
            "Experimental rice-only model. It does not verify crop identity "
            "or detect every condition. Do not select treatment from this result."
        ),
    }


def predict_rice_image_bytes(payload):
    if not is_rice_enabled():
        raise InferenceUnavailableError("Experimental rice detection is disabled")
    validate_image_bytes(payload)

    from PIL import Image, ImageOps

    # Unlike V1 TTA, rice uses the exact training/holdout preprocessing.
    try:
        with Image.open(io.BytesIO(payload)) as image:
            image = ImageOps.exif_transpose(image).convert("RGB")
            image = ImageOps.pad(
                image,
                (INPUT_SIZE, INPUT_SIZE),
                method=Image.Resampling.LANCZOS,
                color=(0, 0, 0),
            )
    except (OSError, ValueError, SyntaxError) as exc:
        raise InvalidImageError("Unable to decode image") from exc

    engine = load_rice_engine()
    data = engine["np"].asarray(image, dtype=engine["np"].uint8)
    with _predict_lock:
        try:
            output = engine["model"](data[None, ...], training=False).numpy()
            if output.shape != (1, 8):
                raise InferenceUnavailableError("Invalid rice model output")
            return summarize_rice_prediction(output[0])
        except InferenceUnavailableError:
            raise
        except Exception as exc:
            raise InferenceUnavailableError(
                "Experimental rice inference is unavailable"
            ) from exc
