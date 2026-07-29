from db import get_connection
from datetime import timedelta, datetime


class PostgresRepository:
    def __init__(self):
        self.LOOKBACK_MINUTES = 5

    def fetch_incremental(
        self,
        source,
        checkpoint
    ):
        watermark_time, watermark_key = checkpoint["timestamp"], checkpoint["key"]
        watermark_time_dt = datetime.fromisoformat(watermark_time.replace('Z', '+00:00'))
        query_time = str(watermark_time_dt - timedelta(minutes=self.LOOKBACK_MINUTES))
        conn = get_connection()


        with conn.cursor() as cur:

            cur.execute(
                f"""
                SELECT *
                FROM {source["postgres_table"]}
                WHERE
                    (
                        {source["timestamp_column"]} > %s
                    )
                    OR
                    (
                        {source["timestamp_column"]} = %s
                        
                    )
                ORDER BY
                    {source["timestamp_column"]} ASC,
                    {source["id_column"]} ASC
                """,
                (
                    query_time,
                    query_time,
                    # watermark_key, AND {source["id_column"]} > %s -- make sure id is not null
                ),
            )


            rows = cur.fetchall()

        conn.close()

        return rows
