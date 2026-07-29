import json
import psycopg
from psycopg.rows import dict_row

from config import *
from config import DB_CONFIG


def get_connection():
    return psycopg.connect(
        **DB_CONFIG,
        row_factory=dict_row,
    )


def insert_record(conn, table_name: str, record: dict, conflict_columns: list[str]):
    columns = list(record.keys())

    placeholders = ", ".join(["%s"] * len(columns))
    column_names = ", ".join(columns)
    conflict = ", ".join(conflict_columns)

    sql = f"""
        INSERT INTO {table_name}
        ({column_names})
        VALUES ({placeholders})
        ON CONFLICT ({conflict}) DO NOTHING
    """

    values = [
        json.dumps(v) if isinstance(v, dict) else v
        for v in record.values()
    ]

    with conn.cursor() as cur:
        cur.execute(sql, values)
        return cur.rowcount