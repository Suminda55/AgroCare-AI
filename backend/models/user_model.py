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