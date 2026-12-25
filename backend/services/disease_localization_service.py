import hashlib
import json
from functools import lru_cache
from pathlib import Path

DATA_DIR = Path(__file__).resolve().parents[1] / "data"
SOURCE_SHA = "de7bcf2d103aa17e5066ab657145dfbf45f71dee68de84f42b88c4f5e9b37c2b"
CATALOG_SHA = "60c7bf9057d3b8dc75d8e7037be39c024e810ec008d402e780b5b70e69dca8b8"


@lru_cache(maxsize=1)
def load_translation_catalog():
    source = (DATA_DIR / "disease_knowledge_v1.json").read_bytes()
    payload = (DATA_DIR / "disease_knowledge_translations_v1.json").read_bytes()
    if hashlib.sha256(source).hexdigest() != SOURCE_SHA:
        raise RuntimeError("English knowledge base integrity failed")
    if hashlib.sha256(payload).hexdigest() != CATALOG_SHA:
        raise RuntimeError("Translation catalog integrity failed")

    original = json.loads(source)
    catalog = json.loads(payload)
    if (
        catalog["schema_version"] != 1
        or catalog["source_sha256"] != SOURCE_SHA
        or catalog["knowledge_base_id"] != original["knowledge_base_id"]
        or len(catalog["classes"]) != 38
        or set(catalog["classes"]) != set(original["classes"])
    ):
        raise RuntimeError("Translation class mapping mismatch")

    return payload


def matching_class_names(search):
    """Return canonical classes matching a Sinhala/Tamil crop or disease query."""
    import unicodedata

    def normalize(value):
        return unicodedata.normalize("NFKC", value).casefold().replace("_", " ")

    tokens = normalize(search).split()
    if not tokens or len(tokens) > 8:
        return []
    catalog = json.loads(load_translation_catalog())
    matches = []
    for class_name, entry in catalog["classes"].items():
        labels = [class_name]
        for language in ("si", "ta"):
            labels.extend([entry[language]["crop"], entry[language]["display_name"]])
        text = normalize(" ".join(labels))
        if all(token in text for token in tokens):
            matches.append(class_name)
    return sorted(matches)
