from collections import deque
from threading import BoundedSemaphore, Lock
from time import monotonic

from flask import g, jsonify, request


def install_demo_limits(app):
    lock = Lock()
    inference_slot = BoundedSemaphore(1)

    windows = {
        "api": deque(),
        "mutation": deque(),
        "detect": deque(),
    }

    detection_attempts = 0

    @app.before_request
    def limit_demo_requests():
        nonlocal detection_attempts

        path = request.path.rstrip("/")

        if not path.startswith("/api/"):
            return None

        detecting = (
            path == "/api/detect"
            and request.method == "POST"
        )

        rules = [("api", 180, 60)]

        if detecting:
            rules.append(("detect", 5, 60))

        elif request.method in {"POST", "PATCH", "PUT", "DELETE"}:
            rules.append(("mutation", 15, 60))

        now = monotonic()

        with lock:
            for key, limit, seconds in rules:
                entries = windows[key]

                while entries and now - entries[0] >= seconds:
                    entries.popleft()

                if len(entries) >= limit:
                    return jsonify({
                        "success": False,
                        "message": "Demo request limit reached. Try again later."
                    }), 429, {"Retry-After": str(seconds)}

            if detecting:
                if detection_attempts >= 50:
                    return jsonify({
                        "success": False,
                        "message": "Demo scan limit reached."
                    }), 503

                if not inference_slot.acquire(blocking=False):
                    return jsonify({
                        "success": False,
                        "message": "Another leaf image is being analyzed."
                    }), 429, {"Retry-After": "5"}

                g.demo_inference_slot = True
                detection_attempts += 1

            for key, _, _ in rules:
                windows[key].append(now)

        return None

    @app.teardown_request
    def release_demo_inference(error):
        if g.pop("demo_inference_slot", False):
            inference_slot.release()
