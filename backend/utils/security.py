from werkzeug.security import generate_password_hash
from werkzeug.security import check_password_hash


def hash_password(password):

    return generate_password_hash(password)


def verify_password(password_hash, password):

    return check_password_hash(password_hash, password)


def make_password_session_stamp(
    user_id,
    password_hash,
    secret_key
):

    import hmac
    import hashlib

    if isinstance(secret_key, str):

        secret_key = secret_key.encode("utf-8")

    if not isinstance(secret_key, bytes) or not secret_key:

        raise RuntimeError("Application secret is unavailable.")

    message = (
        b"AgroCare-AI:session:v1:"
        + str(user_id).encode("ascii")
        + bytes([0])
        + password_hash.encode("utf-8")
    )

    return hmac.new(
        secret_key,
        message,
        hashlib.sha256
    ).hexdigest()
