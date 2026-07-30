from elt.postgres import PostgresRepository
from elt.clickhouse import ClickHouseRepository
from elt.checkpoint import CheckpointRepository
from clickhouse import client
from transform_config import CONFIG
from datetime import datetime, timedelta
import pandas as pd


pg = PostgresRepository()
ch = ClickHouseRepository()
cp = CheckpointRepository()


def transform_source(source):

    print(f"transforming {source['name']}")

    checkpoint = cp.get_transform_checkpoint(source["name"])

    if not checkpoint:
        checkpoint = {
            "timestamp": "2000-01-01T00:00:00Z",
            "key": ""
        }
    watermark_time_dt = datetime.fromisoformat(checkpoint["timestamp"]
                                               .replace('Z', '')
                                               .replace('+00:00', ''))
    query_time = str(watermark_time_dt - timedelta(minutes=5))
    df = ch.read_query(
        sql_file_name=source["sql_file_name"],
        params={
            "watermark_timestamp": query_time,
        }
    )
    if not df.empty:
        new_watermark = df['created_at'].max()
    else:
        new_watermark = checkpoint["timestamp"]

    client.insert_df(
        source["clickhouse_table"],
        df,
        column_names=list(df.columns)
    )
    return new_watermark, df


def main():

    for source in CONFIG:
        new_watermark, df = transform_source(source)
        cp.update_transform_checkpoint(
            source_name=source["name"],
            watermark_timestamp=str(new_watermark),
            watermark_key="",
            rows_transformed=len(df)
        )
        


if __name__ == "__main__":
    main()
