import hashlib
import importlib.util
import json
import os
import tempfile
import unittest

from pathlib import Path
from unittest.mock import patch


ROOT = Path(__file__).resolve().parents[1]


class ModelDeploymentTests(unittest.TestCase):

    def setUp(self):

        directory = tempfile.TemporaryDirectory()

        self.addCleanup(directory.cleanup)

        self.storage = Path(directory.name).resolve()

        with patch.dict(
            os.environ,
            {"AGROCARE_ENV": "development"},
            clear=True
        ):

            spec = importlib.util.spec_from_file_location(
                "agrocare_test_inference",
                ROOT / "backend/services/inference_service.py"
            )

            self.module = importlib.util.module_from_spec(spec)

            spec.loader.exec_module(self.module)

        self.module.MODEL_ROOT = self.storage

        self.b0 = self.storage / "efficientnetv2b0_stage2_best.keras"

        self.b2 = self.storage / "efficientnetv2b2_best.keras"

        self.selection = (
            self.storage /
            "agrocare_final_inference_selection_v1.json"
        )

        self.manifest = (
            self.storage /
            "deployment_manifest_v1.json"
        )

        self.classes = [
            f"synthetic_class_{i}"
            for i in range(38)
        ]

        self.b0.write_bytes(b"synthetic-b0")
        self.b2.write_bytes(b"synthetic-b2")

        self.write_selection(self.classes)

        self.write_manifest()

    @staticmethod
    def digest(path):

        return hashlib.sha256(
            path.read_bytes()
        ).hexdigest()

    def write_selection(self, classes):

        self.selection.write_text(
            json.dumps({"class_names": classes}),
            encoding="utf-8"
        )

    def write_manifest(
        self,
        deployment_id=None,
        files=None
    ):

        if files is None:

            files = [
                {
                    "filename": path.name,
                    "size_bytes": path.stat().st_size,
                    "sha256": self.digest(path)
                }
                for path in [
                    self.b0,
                    self.b2,
                    self.selection
                ]
            ]

        self.manifest.write_text(
            json.dumps({
                "deployment_id": (
                    deployment_id or self.module.MODEL_ID
                ),
                "files": files
            }),
            encoding="utf-8"
        )

        # Fixture digest only; production source remains unchanged.
        self.module.MANIFEST_SHA256 = self.digest(
            self.manifest
        )

    def resolve(self, **environment):

        with patch.dict(
            os.environ,
            environment,
            clear=True
        ):

            return self.module.resolve_model_root()

    def test_development_default_model_path(self):

        result = self.resolve(
            AGROCARE_ENV="development"
        )

        self.assertEqual(
            result,
            ROOT / "ai-model/models/deployment_v1"
        )

    def test_production_external_model_path(self):

        result = self.resolve(
            AGROCARE_ENV="production",
            AGROCARE_MODEL_ROOT=str(self.storage)
        )

        self.assertEqual(
            result,
            self.storage
        )

    def test_production_requires_model_directory(self):

        with self.assertRaises(RuntimeError):

            self.resolve(
                AGROCARE_ENV="production"
            )

    def test_relative_model_directory_rejected(self):

        for environment in [
            "development",
            "production"
        ]:

            with self.subTest(environment=environment):

                with self.assertRaises(RuntimeError):

                    self.resolve(
                        AGROCARE_ENV=environment,
                        AGROCARE_MODEL_ROOT="models"
                    )

    def test_repository_model_directory_rejected_in_production(self):

        with self.assertRaises(RuntimeError):

            self.resolve(
                AGROCARE_ENV="production",
                AGROCARE_MODEL_ROOT=str(
                    ROOT / "ai-model/models"
                )
            )

    def test_invalid_environment_rejected(self):

        with self.assertRaises(RuntimeError):

            self.resolve(
                AGROCARE_ENV="invalid"
            )

    def test_valid_manifest_and_artifacts(self):

        result = self.module.verify_deployment_artifacts()

        self.assertEqual(
            result,
            tuple(self.classes)
        )

    def test_modified_manifest_rejected(self):

        self.manifest.write_bytes(
            self.manifest.read_bytes() + b" "
        )

        with self.assertRaisesRegex(
            RuntimeError,
            "manifest integrity failed"
        ):

            self.module.verify_deployment_artifacts()

    def test_invalid_deployment_id_rejected(self):

        self.write_manifest(
            deployment_id="invalid-deployment"
        )

        with self.assertRaisesRegex(
            RuntimeError,
            "Invalid deployment ID"
        ):

            self.module.verify_deployment_artifacts()

    def test_invalid_file_inventory_rejected(self):

        self.write_manifest(files=[])

        with self.assertRaisesRegex(
            RuntimeError,
            "Invalid deployment file inventory"
        ):

            self.module.verify_deployment_artifacts()

    def test_missing_artifact_rejected(self):

        self.b0.unlink()

        with self.assertRaisesRegex(
            RuntimeError,
            "Deployment file integrity failed"
        ):

            self.module.verify_deployment_artifacts()

    def test_modified_artifact_with_same_size_rejected(self):

        size = self.b0.stat().st_size

        self.b0.write_bytes(b"x" * size)

        with self.assertRaisesRegex(
            RuntimeError,
            "Deployment file integrity failed"
        ):

            self.module.verify_deployment_artifacts()

    def test_artifact_size_mismatch_rejected(self):

        self.b2.write_bytes(b"wrong-size")

        with self.assertRaisesRegex(
            RuntimeError,
            "Deployment file integrity failed"
        ):

            self.module.verify_deployment_artifacts()

    def test_invalid_class_mapping_rejected(self):

        for classes in [
            self.classes[:-1],
            ["duplicate"] * 38
        ]:

            with self.subTest(class_count=len(classes)):

                self.write_selection(classes)

                self.write_manifest()

                with self.assertRaisesRegex(
                    RuntimeError,
                    "Invalid class mapping"
                ):

                    self.module.verify_deployment_artifacts()


if __name__ == "__main__":
    unittest.main(verbosity=2)
