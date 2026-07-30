from os import read
import uuid

from clickhouse import client
from datetime import datetime, timezone
import json

class ClickHouseRepository:

    def insert_rows(
        self,
        source,
        rows
    ):

        if not rows:
            return

        now = datetime.now(timezone.utc)

        columns = list(rows[0].keys())
        columns.append("ingested_at")

        data = []

        for row in rows:

            values = list(row.values())
            values.append(now)

            data.append(values)

        # safe conversion of dicts to JSON strings for ClickHouse insertion
        clean_data = [
            [json.dumps(val) if isinstance(val, dict) else val for val in row]
            for row in data
        ]

        client.insert(
            table=source["clickhouse_table"],
            data=clean_data,
            column_names=columns,
        )

    def read_query(
        self,
        sql_file_name,
        params=None,
    ):
        with open(f"pipeline/sql/{sql_file_name}", "r") as f:
            sql = f.read()

        if params:
            sql = sql.format(**params)

        return client.query_df(sql)
