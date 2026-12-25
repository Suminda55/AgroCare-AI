import hashlib
import json
from pathlib import Path
import sys
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "backend"))
from flask import Flask
from routes.home_routes import home_bp
from services import disease_localization_service as service


class DiseaseLocalizationTests(unittest.TestCase):
    def setUp(self):
        service.load_translation_catalog.cache_clear()
        app = Flask(__name__)
        app.register_blueprint(home_bp)
        self.client = app.test_client()

    def tearDown(self):
        service.load_translation_catalog.cache_clear()

    def test_catalog_endpoint(self):
        response = self.client.get("/api/localization/diseases")
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.mimetype, "application/json")
        self.assertEqual(hashlib.sha256(response.data).hexdigest(), service.CATALOG_SHA)

    def test_all_classes_and_guidance(self):
        source = json.loads((service.DATA_DIR / "disease_knowledge_v1.json").read_bytes())
        catalog = json.loads(service.load_translation_catalog())
        self.assertEqual(set(source["classes"]), set(catalog["classes"]))
        self.assertEqual(len(catalog["classes"]), 38)
        for key, original in source["classes"].items():
            for locale, regex in (("si", r"[\u0d80-\u0dff]"), ("ta", r"[\u0b80-\u0bff]")):
                entry = catalog["classes"][key][locale]
                for field in ("crop", "display_name"):
                    self.assertRegex(entry[field], regex)
                for field in ("symptoms", "management", "prevention"):
                    self.assertEqual(len(entry[field]), len(original[field]))
                    for text in entry[field]:
                        self.assertRegex(text, regex)
                for field in ("disclaimer", "chemical_guidance", "local_guidance", "review_notice"):
                    self.assertRegex(catalog["common"][locale][field], regex)

    def test_modified_catalog_rejected(self):
        with patch.object(service, "CATALOG_SHA", "0" * 64):
            response = self.client.get("/api/localization/diseases")
            self.assertEqual(response.status_code, 503)
            self.assertFalse(response.get_json()["success"])

    def test_modified_source_rejected(self):
        with patch.object(service, "SOURCE_SHA", "0" * 64):
            response = self.client.get("/api/localization/diseases")
            self.assertEqual(response.status_code, 503)
            self.assertFalse(response.get_json()["success"])


if __name__ == "__main__":
    unittest.main(verbosity=2)
