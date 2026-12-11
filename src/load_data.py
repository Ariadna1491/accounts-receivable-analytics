import pyodbc
import pandas as pd
from pathlib import Path
from decimal import Decimal

# Database configuration
SERVER = r".\SQLEXPRESS"
DATABASE = "NovaTech_AR"
DRIVER = "ODBC Driver 18 for SQL Server"

# Project directories
BASE_DIR = Path(__file__).resolve().parent.parent
DATA_DIR = BASE_DIR / "data"

TABLES = [
    "customers",
    "invoices",
    "payments",
    "credit_memos",
    "collections"
]


def get_connection():

    connection_string = (
        f"DRIVER={{{DRIVER}}};"
        f"SERVER={SERVER};"
        f"DATABASE={DATABASE};"
        "Trusted_Connection=yes;"
        "Encrypt=yes;"
        "TrustServerCertificate=yes;"
    )

    return pyodbc.connect(
        connection_string,
        timeout=10
    )

def prepare_dataframe(table_name):

    df = pd.read_csv(DATA_DIR / f"{table_name}.csv")

    # Identify date columns
    date_columns = {
        "customer_since",
        "invoice_date",
        "due_date",
        "payment_date",
        "credit_memo_date",
        "contact_date",
        "promised_payment_date",
        "next_follow_up_date"
    }

    # Identify monetary columns
    monetary_columns = {
        "credit_limit",
        "invoice_amount",
        "payment_amount",
        "credit_memo_amount",
        "promised_amount"
    }

    for column in df.columns:

        if column in date_columns:
            df[column] = pd.to_datetime(df[column]).dt.date

        elif column in monetary_columns:
            df[column] = df[column].map(
                lambda value: Decimal(str(value)).quantize(
                    Decimal("0.01")
                )
                if pd.notna(value)
                else None
            )

    # Replace missing values with SQL-compatible NULLs
    df = df.astype(object).where(pd.notna(df), None)

    return df

def insert_dataframe(cursor, table_name, df):

    if table_name not in TABLES:
        raise ValueError("Invalid table name")

    columns = ", ".join(
        f"[{column}]" for column in df.columns
    )

    placeholders = ", ".join(
        ["?"] * len(df.columns)
    )

    query = f"""
        INSERT INTO dbo.[{table_name}] ({columns})
        VALUES ({placeholders})
    """

    records = list(
        df.itertuples(index=False, name=None)
    )

    cursor.executemany(query, records)

    print(f"{table_name}: {len(records)} records inserted")

    return len(records)

if __name__ == "__main__":

    connection = None

    try:

        connection = get_connection()
        cursor = connection.cursor()

        print("Connection successfully established!")

        # Prevent accidental duplicate loads
        for table in TABLES:

            cursor.execute(
                f"SELECT COUNT(*) FROM dbo.[{table}]"
            )

            existing_records = cursor.fetchone()[0]

            if existing_records > 0:
                raise ValueError(
                    f"Table {table} is not empty. "
                    "Data loading cancelled."
                )

        total_records = 0

        print("\nSTARTING DATA LOAD")
        print("-" * 40)

        for table in TABLES:

            df = prepare_dataframe(table)

            inserted = insert_dataframe(
                cursor,
                table,
                df
            )

            total_records += inserted

        connection.commit()

        print("\nDATA LOAD COMPLETED")
        print(f"Total records loaded: {total_records}")

    except Exception as error:

        if connection is not None:
            connection.rollback()

        print(f"\nError: {error}")
        print("Transaction cancelled.")

        raise

    finally:

        if connection is not None:
            connection.close()

            print("\nConnection closed.")



