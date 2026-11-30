from database.connection import get_connection


def test_connection():

    try:

        connection = get_connection()

        print("Database connected successfully!")

        cursor = connection.cursor()

        cursor.execute("SELECT DATABASE()")

        result = cursor.fetchone()

        print("Database Name:", result[0])

        cursor.close()

        connection.close()

    except Exception as error:

        print("Database connection failed!")

        print(error)


if __name__ == "__main__":

    test_connection()