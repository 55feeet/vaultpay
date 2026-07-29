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

        clean_data = [
            [json.dumps(val) if isinstance(val, dict) else val for val in row]
            for row in data
        ]
        clean_data = [
            [str(val) if isinstance(val, uuid.UUID) else val for val in row]
            for row in clean_data
        ]
        client.insert(
            table=source["clickhouse_table"],
            data=clean_data,
            column_names=columns,
        )
