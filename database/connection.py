import os
import mysql.connector

from pathlib import Path
from dotenv import load_dotenv


BASE_DIR = Path(__file__).resolve().parent.parent

load_dotenv(
    BASE_DIR / "backend" / ".env",
    override=False
)


def _connection_options():

    environment = os.getenv(
        "AGROCARE_ENV",
        "development"
    ).strip().lower()

    if environment not in {
        "development",
        "production",
        "demo"
    }:

        raise RuntimeError(
            "Invalid database environment."
        )

    try:

        port = int(
            os.getenv("DB_PORT", "3306")
        )

    except ValueError:

        raise RuntimeError(
            "Invalid database port."
        ) from None

    if not 1 <= port <= 65535:

        raise RuntimeError(
            "Database port is out of range."
        )

    options = {
        "host": os.getenv("DB_HOST"),
        "port": port,
        "user": os.getenv("DB_USER"),
        "password": os.getenv("DB_PASSWORD"),
        "database": os.getenv("DB_NAME"),
        "connection_timeout": 10
    }

    demo = environment == "demo"

    production = environment in {"production", "demo"}

    if demo:
        if (
            options["host"] != "127.0.0.1"
            or options["port"] != 3306
            or options["database"] != "agrocare_demo_db"
            or options["user"] != "agrocare_demo"
        ):
            raise RuntimeError(
                "Demo mode requires the isolated loopback database."
            )

    if production:

        for field in [
            "host",
            "user",
            "password",
            "database"
        ]:

            value = options[field]

            if not value or not value.strip():

                raise RuntimeError(
                    f"Missing production database setting: {field}"
                )

    ca_setting = os.getenv(
        "DB_SSL_CA",
        ""
    ).strip()

    if production and not ca_setting:

        raise RuntimeError(
            "Production database CA certificate is required."
        )

    if ca_setting:

        ca_path = Path(ca_setting).expanduser()

        if not ca_path.is_absolute():

            raise RuntimeError(
                "Database CA certificate path must be absolute."
            )

        if not ca_path.is_file():

            raise RuntimeError(
                "Database CA certificate file is unavailable."
            )

        options.update(
            ssl_ca=str(ca_path.resolve()),
            ssl_disabled=False,
            ssl_verify_cert=True,
            ssl_verify_identity=not demo,
            tls_versions=["TLSv1.2", "TLSv1.3"]
        )

    return options


def validate_database_configuration():

    # Configuration validation only.
    # Never opens a database connection.
    _connection_options()


def get_connection():

    return mysql.connector.connect(
        **_connection_options()
    )
