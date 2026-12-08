
from database.connection import get_connection


def create_scan(user_id, image_path, disease_name=None, confidence=None):

    connection = None
    cursor = None

    try:

        connection = get_connection()
        cursor = connection.cursor()

        query = """
            INSERT INTO scans
            (user_id, image_path, disease_name, confidence)
            VALUES (%s, %s, %s, %s)
        """

        cursor.execute(
            query,
            (user_id, image_path, disease_name, confidence)
        )

        connection.commit()

        return cursor.lastrowid

    finally:

        if cursor:
            cursor.close()

        if connection:
            connection.close()


def get_scans_by_user(user_id, limit=50):

    connection = None
    cursor = None

    try:

        limit = int(limit)
        limit = max(1, min(limit, 100))

        connection = get_connection()
        cursor = connection.cursor(dictionary=True)

        query = """
            SELECT
                scan_id,
                user_id,
                image_path,
                disease_name,
                confidence,
                scan_date
            FROM scans
            WHERE user_id = %s
            ORDER BY scan_date DESC
            LIMIT %s
        """

        cursor.execute(query, (user_id, limit))

        scans = cursor.fetchall()

        return scans

    finally:

        if cursor:
            cursor.close()

        if connection:
            connection.close()


def get_scan_by_id(scan_id, user_id):

    connection = None
    cursor = None

    try:

        connection = get_connection()
        cursor = connection.cursor(dictionary=True)

        query = """
            SELECT
                scan_id,
                user_id,
                image_path,
                disease_name,
                confidence,
                scan_date
            FROM scans
            WHERE scan_id = %s AND user_id = %s
        """

        cursor.execute(query, (scan_id, user_id))

        scan = cursor.fetchone()

        return scan

    finally:

        if cursor:
            cursor.close()

        if connection:
            connection.close()


def get_scan_count_by_user(user_id):

    connection = None
    cursor = None

    try:

        connection = get_connection()
        cursor = connection.cursor()

        query = """
            SELECT COUNT(*)
            FROM scans
            WHERE user_id = %s
        """

        cursor.execute(query, (user_id,))

        result = cursor.fetchone()

        return result[0] if result else 0

    finally:
        if cursor:
            cursor.close()

        if connection:
            connection.close()