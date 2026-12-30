import hashlib
import json
import math
import os
import sys
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "backend"))

from services import rice_inference_service as rice


class RiceInferenceTests(unittest.TestCase):
    def test_default_disabled_and_production_disallowed(self):
        with patch.dict(os.environ, {"AGROCARE_ENV": "development"}):
            os.environ.pop("AGROCARE_RICE_ENABLED", None)
            self.assertFalse(rice.is_rice_enabled())
            os.environ["AGROCARE_RICE_ENABLED"] = "1"
            self.assertTrue(rice.is_rice_enabled())
            os.environ["AGROCARE_ENV"] = "demo"
            self.assertTrue(rice.is_rice_enabled())
            os.environ["AGROCARE_ENV"] = "production"
            self.assertFalse(rice.is_rice_enabled())

    def test_invalid_storage_path(self):
        with patch.dict(os.environ, {
            "AGROCARE_RICE_MODEL_ROOT": "relative/path",
        }):
            with self.assertRaises(RuntimeError):
                rice.resolve_rice_model_root()
        with patch.dict(os.environ, {
            "AGROCARE_RICE_MODEL_ROOT": str(ROOT / "models"),
        }):
            with self.assertRaises(RuntimeError):
                rice.resolve_rice_model_root()

    def test_high_confidence_is_not_confirmed_diagnosis(self):
        result = rice.summarize_rice_prediction([0.99] + [0.01 / 7] * 7)
        self.assertEqual(result["status"], "possible_match")
        self.assertEqual(result["disease"], rice.CLASS_NAMES[0])
        self.assertTrue(result["review_required"])
        self.assertTrue(result["experimental"])
        self.assertFalse(result["saved"])
        self.assertFalse(result["field_validated"])
        self.assertIsNone(result["recommendation"])

    def test_low_confidence_abstains(self):
        result = rice.summarize_rice_prediction([0.125] * 8)
        self.assertEqual(result["status"], "uncertain")
        self.assertIsNone(result["disease"])
        self.assertIsNone(result["class_index"])
        self.assertIsNone(result["recommendation"])
        self.assertFalse(result["saved"])

    def test_calibration_is_normalized_and_preserves_class(self):
        raw = [0.8] + [0.2 / 7] * 7
        scaled = rice.calibrate_probabilities(raw)
        self.assertAlmostEqual(sum(scaled), 1.0, places=10)
        self.assertEqual(max(range(8), key=scaled.__getitem__), 0)
        self.assertLess(scaled[0], raw[0])

    def test_invalid_probabilities_fail_closed(self):
        for candidate in (
            [math.nan] * 8, [0.8] * 8, [-0.1] * 8, [1.0], [None] * 8
        ):
            with self.subTest(candidate=candidate):
                with self.assertRaises(rice.InferenceUnavailableError):
                    rice.calibrate_probabilities(candidate)

    def make_fixture(self, root, *, bad_mapping=False, bad_threshold=False):
        root = Path(root)
        files = {
            rice.MODEL_FILE: b"synthetic model bytes",
            "training_metadata.json": b"{}",
            "validation_report.json": b"{}",
            "class_mapping.json": json.dumps({
                name: {"index": 7 - i if bad_mapping else i}
                for i, name in enumerate(rice.CLASS_NAMES)
            }).encode(),
            "inference_config.json": json.dumps({
                "model_id": rice.MODEL_ID,
                "input_size": [260, 260, 3],
                "output_classes": 8,
                "temperature": rice.TEMPERATURE,
                "confidence_threshold": 0.5 if bad_threshold else rice.CONFIDENCE_THRESHOLD,
                "field_validation_completed": False,
                "unknown_crop_detection": False,
                "preprocessing": {
                    "exif_transpose": True,
                    "color_mode": "RGB",
                    "resize_method": "LANCZOS",
                    "padding": [0, 0, 0],
                    "pixel_range": [0, 255],
                    "embedded_preprocessing": True,
                },
            }).encode(),
        }
        for name, data in files.items():
            (root / name).write_bytes(data)
        raw = json.dumps({
            name: hashlib.sha256(data).hexdigest()
            for name, data in files.items()
        }).encode()
        (root / "sha256_manifest.json").write_bytes(raw)
        return hashlib.sha256(raw).hexdigest()

    def test_pinned_manifest_rejects_untrusted_artifacts(self):
        with tempfile.TemporaryDirectory() as directory:
            self.make_fixture(directory)
            with self.assertRaises(RuntimeError):
                rice.verify_rice_artifacts(directory)

    def test_verified_manifest_and_modified_model(self):
        with tempfile.TemporaryDirectory() as directory:
            digest = self.make_fixture(directory)
            with patch.object(rice, "MANIFEST_SHA256", digest):
                self.assertEqual(rice.verify_rice_artifacts(directory), rice.CLASS_NAMES)
                (Path(directory) / rice.MODEL_FILE).write_bytes(b"changed")
                with self.assertRaises(RuntimeError):
                    rice.verify_rice_artifacts(directory)

    def test_wrong_class_order_and_threshold_rejected(self):
        for case in ({"bad_mapping": True}, {"bad_threshold": True}):
            with tempfile.TemporaryDirectory() as directory:
                digest = self.make_fixture(directory, **case)
                with patch.object(rice, "MANIFEST_SHA256", digest):
                    with self.assertRaises(RuntimeError):
                        rice.verify_rice_artifacts(directory)

    def test_disabled_inference_never_loads_model(self):
        with patch.object(rice, "is_rice_enabled", return_value=False):
            with patch.object(rice, "load_rice_engine") as loader:
                with self.assertRaises(rice.InferenceUnavailableError):
                    rice.predict_rice_image_bytes(b"synthetic")
                loader.assert_not_called()


if __name__ == "__main__":
    unittest.main(verbosity=2)
