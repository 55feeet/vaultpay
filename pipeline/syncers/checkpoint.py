from datetime import datetime, timezone
import json
from clickhouse import client
class CheckpointRepository:

    def get(self, source_name):
        with open("pipeline/checkpoints/watermarks.json", encoding="utf-8") as f:
            records = json.load(f)

        checkpoint = records.get(source_name)
        print(f"Checkpoint for {source_name}: {checkpoint}")
        return checkpoint

    def update(
        self,
        source_name,
        watermark_timestamp,
        watermark_key,
        rows_synced,
    ):

        with open("pipeline/checkpoints/watermarks.json", encoding="utf-8") as f:
            records = json.load(f)

        records[source_name] = {
            "timestamp": watermark_timestamp,
            "key": watermark_key
        }

        with open("pipeline/checkpoints/watermarks.json", "w", encoding="utf-8") as f:
            json.dump(records, f, indent=4, default=str)

        print(
            f"Updated checkpoint for {source_name}: "
            f"watermark_timestamp={watermark_timestamp}, "
            f"watermark_key={watermark_key}, "
            f"rows_synced={rows_synced}"
        )