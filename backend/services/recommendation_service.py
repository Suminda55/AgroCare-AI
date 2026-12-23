import hashlib
import json

from pathlib import Path
from functools import lru_cache


KNOWLEDGE_PATH = (
    Path(__file__).resolve().parent.parent
    / "data"
    / "disease_knowledge_v1.json"
)

EXPECTED_SHA256 = (
    "de7bcf2d103aa17e5066ab657145dfbf"
    "45f71dee68de84f42b88c4f5e9b37c2b"
)


@lru_cache(maxsize=1)
def _load_knowledge():

    raw = KNOWLEDGE_PATH.read_bytes()

    actual = hashlib.sha256(raw).hexdigest()

    if actual != EXPECTED_SHA256:
        raise RuntimeError(
            "Disease knowledge base integrity verification failed."
        )

    data = json.loads(raw.decode("utf-8"))

    if data.get("schema_version") != 1:
        raise RuntimeError("Unsupported knowledge schema.")

    if len(data.get("classes", {})) != 38:
        raise RuntimeError("Incomplete disease knowledge base.")

    for entry in data["classes"].values():

        for source_id in entry["source_ids"]:

            if source_id not in data["sources"]:
                raise RuntimeError("Invalid source reference.")

    return data


def get_recommendation(class_name):

    knowledge = _load_knowledge()

    if class_name not in knowledge["classes"]:
        raise ValueError("Unsupported disease class.")

    entry = knowledge["classes"][class_name]

    return {
        "class_name": class_name,
        "crop": entry["crop"],
        "display_name": entry["display_name"],
        "status": entry["status"],
        "category": entry["category"],
        "priority": entry["priority"],
        "symptoms": list(entry["symptoms"]),
        "management": list(entry["management"]),
        "prevention": list(entry["prevention"]),
        "sources": [
            dict(knowledge["sources"][source_id])
            for source_id in entry["source_ids"]
        ],
        "management_heading": knowledge["management_heading"],
        "disclaimer": knowledge["disclaimer"],
        "chemical_guidance": knowledge["chemical_guidance"],
        "local_guidance": dict(knowledge["local_guidance"]),
        "review_status": knowledge["review_status"],
        "knowledge_base_id": knowledge["knowledge_base_id"]
    }


def get_supported_classes():

    return tuple(_load_knowledge()["classes"].keys())