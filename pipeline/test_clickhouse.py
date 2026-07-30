from elt.checkpoint import CheckpointRepository
from elt.clickhouse import ClickHouseRepository
from datetime import datetime, timedelta
ch = ClickHouseRepository()

watermark_time_dt = datetime.fromisoformat("2023-01-01T00:00:00Z".replace('Z', '+00:00'))
query_time = str(watermark_time_dt - timedelta(minutes=5))
ch.read_query("pg1_transformer.sql", params={"watermark_timestamp": query_time})
