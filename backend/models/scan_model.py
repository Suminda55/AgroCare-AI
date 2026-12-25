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


def get_scan_statistics_by_user(user_id):

    from datetime import timedelta

    connection = None
    cursor = None

    try:

        connection = get_connection()
        cursor = connection.cursor(dictionary=True)

        cursor.execute(
            '''
            SELECT
                CAST(disease_name AS BINARY) AS class_key,
                COUNT(*) AS scan_count,
                SUM(
                    CASE
                        WHEN confidence BETWEEN 0 AND 100
                        THEN confidence
                        ELSE 0
                    END
                ) AS confidence_sum,
                COUNT(
                    CASE
                        WHEN confidence BETWEEN 0 AND 100
                        THEN 1
                    END
                ) AS confidence_count
            FROM scans
            WHERE user_id = %s
            GROUP BY class_key
            ''',
            (user_id,)
        )

        groups = cursor.fetchall()

        cursor.execute(
            "SELECT CURRENT_DATE() AS today"
        )

        today = cursor.fetchone()["today"]

        first_day = today - timedelta(days=6)
        next_day = today + timedelta(days=1)

        cursor.execute(
            '''
            SELECT
                DATE(scan_date) AS day,
                COUNT(*) AS scan_count
            FROM scans
            WHERE user_id = %s
                AND scan_date >= %s
                AND scan_date < %s
            GROUP BY DATE(scan_date)
            ORDER BY day
            ''',
            (user_id, first_day, next_day)
        )

        daily_rows = cursor.fetchall()

        daily_counts = {
            row["day"]: int(row["scan_count"])
            for row in daily_rows
        }

        activity = []

        for offset in range(7):

            day = first_day + timedelta(days=offset)

            activity.append({
                "date": day.isoformat(),
                "count": daily_counts.get(day, 0)
            })

        return {
            "groups": groups,
            "activity": activity
        }

    finally:

        if cursor:
            cursor.close()

        if connection:
            connection.close()



def search_scans_by_user(
    user_id,
    search,
    status,
    page,
    page_size,
    healthy_labels,
    disease_labels,
    localized_labels=None
):

    connection = None
    cursor = None

    try:

        conditions = ["user_id = %s"]
        params = [user_id]

        labels = []

        if status == "healthy":

            labels = healthy_labels

        elif status == "disease":

            labels = disease_labels

        elif status == "unclassified":

            labels = healthy_labels + disease_labels

        if labels:

            placeholders = ", ".join(
                ["%s"] * len(labels)
            )

            expression = "CAST(disease_name AS BINARY)"

            if status == "unclassified":

                conditions.append(
                    f"(disease_name IS NULL OR "
                    f"{expression} NOT IN ({placeholders}))"
                )

            else:

                conditions.append(
                    f"{expression} IN ({placeholders})"
                )

            params.extend(
                label.encode("utf-8")
                for label in labels
            )

        if search:
            search_conditions = []
            search_params = []

            for token in search.replace("_", " ").split():
                token = token.lower()
                search_conditions.append(
                    "(LOCATE(%s, LOWER(REPLACE("
                    "COALESCE(disease_name, ''), '_', ' '))) > 0 "
                    "OR CAST(scan_id AS CHAR) = %s)"
                )
                search_params.extend([token, token.lstrip("#")])

            if localized_labels:
                # Labels are generated from the verified catalog, not SQL inputs.
                known = set(healthy_labels) | set(disease_labels)
                matched = sorted(set(localized_labels) & known)
                if matched:
                    placeholders = ", ".join(["%s"] * len(matched))
                    conventional = " AND ".join(search_conditions)
                    conditions.append(
                        f"(({conventional}) OR "
                        f"CAST(disease_name AS BINARY) IN ({placeholders}))"
                    )
                    params.extend(search_params)
                    params.extend(label.encode("utf-8") for label in matched)
                else:
                    conditions.extend(search_conditions)
                    params.extend(search_params)
            else:
                conditions.extend(search_conditions)
                params.extend(search_params)

        where_sql = " AND ".join(conditions)

        connection = get_connection()

        cursor = connection.cursor(dictionary=True)

        cursor.execute(
            "SELECT COUNT(*) AS total "
            "FROM scans WHERE " + where_sql,
            tuple(params)
        )

        total = int(cursor.fetchone()["total"])

        offset = (page - 1) * page_size

        cursor.execute(
            '''
            SELECT
                scan_id,
                disease_name,
                confidence,
                scan_date
            FROM scans
            WHERE
            ''' + where_sql + '''
            ORDER BY scan_date DESC, scan_id DESC
            LIMIT %s OFFSET %s
            ''',
            tuple(params + [page_size, offset])
        )

        return cursor.fetchall(), total

    finally:

        if cursor:
            cursor.close()

        if connection:
            connection.close()
