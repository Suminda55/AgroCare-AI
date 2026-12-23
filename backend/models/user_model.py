from database.connection import get_connection


def create_user(full_name, email, password_hash):

    connection = get_connection()
    cursor = connection.cursor()

    try:

        query = """
            INSERT INTO users
            (full_name, email, password_hash)
            VALUES (%s, %s, %s)
        """

        values = (full_name, email, password_hash)

        cursor.execute(query, values)

        connection.commit()

        return cursor.lastrowid

    finally:

        cursor.close()
        connection.close()
        
def get_user_by_email(email):

    connection = get_connection()
    cursor = connection.cursor(dictionary=True)

    try:

        query = """
            SELECT * FROM users
            WHERE email = %s
        """

        cursor.execute(query, (email,))

        return cursor.fetchone()

    finally:

        cursor.close()
        connection.close()
        
def get_user_by_id(user_id):

    connection = get_connection()
    cursor = connection.cursor(dictionary=True)

    try:

        query = """
            SELECT user_id, full_name, email, created_at
            FROM users
            WHERE user_id = %s
        """

        cursor.execute(query, (user_id,))

        return cursor.fetchone()

    finally:

        cursor.close()
        connection.close()


def update_user_name(user_id, full_name):

    connection = None
    cursor = None

    try:

        connection = get_connection()

        cursor = connection.cursor(dictionary=True)

        cursor.execute(
            '''
            UPDATE users
            SET full_name = %s
            WHERE user_id = %s
            ''',
            (full_name, user_id)
        )

        cursor.execute(
            '''
            SELECT
                user_id,
                full_name,
                email,
                created_at
            FROM users
            WHERE user_id = %s
            ''',
            (user_id,)
        )

        user = cursor.fetchone()

        if user is None:

            connection.rollback()

            return None

        connection.commit()

        return user

    except Exception:

        if connection:
            connection.rollback()

        raise

    finally:

        if cursor:
            cursor.close()

        if connection:
            connection.close()



def get_password_hash_by_id(user_id):

    connection = None
    cursor = None

    try:

        connection = get_connection()

        cursor = connection.cursor(dictionary=True)

        cursor.execute(
            '''
            SELECT password_hash
            FROM users
            WHERE user_id = %s
            ''',
            (user_id,)
        )

        result = cursor.fetchone()

        return (
            result["password_hash"]
            if result
            else None
        )

    finally:

        if cursor:
            cursor.close()

        if connection:
            connection.close()


def replace_user_password_hash(
    user_id,
    expected_hash,
    new_hash
):

    connection = None
    cursor = None

    try:

        connection = get_connection()
        cursor = connection.cursor()

        cursor.execute(
            '''
            UPDATE users
            SET password_hash = %s
            WHERE user_id = %s
                AND CAST(password_hash AS BINARY) = %s
            ''',
            (
                new_hash,
                user_id,
                expected_hash.encode("utf-8")
            )
        )

        if cursor.rowcount != 1:

            connection.rollback()

            return False

        connection.commit()

        return True

    except Exception:

        if connection:
            connection.rollback()

        raise

    finally:

        if cursor:
            cursor.close()

        if connection:
            connection.close()
