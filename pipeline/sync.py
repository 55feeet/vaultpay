from elt.postgres import PostgresRepository
from elt.clickhouse import ClickHouseRepository
from elt.checkpoint import CheckpointRepository
from sources import SOURCES


pg = PostgresRepository()
ch = ClickHouseRepository()
cp = CheckpointRepository()


def sync_source(source):

    print(f"Syncing {source['name']}")

    checkpoint = cp.get_sync_checkpoint(source["name"])

    if not checkpoint:
        checkpoint = {
            "timestamp": "1970-01-01T00:00:00Z",
            "key": ""
        }
    rows = pg.fetch_incremental(
        source=source,
        checkpoint=checkpoint,
    )

    print(f"Fetched {len(rows)} rows")
    return rows

def main():

    for source in SOURCES:
        rows = sync_source(source)
        ch.insert_rows(
            source=source,
            rows=rows,
        )
        if rows:
            cp.update_sync_checkpoint(
                source_name=source["name"],
                watermark_timestamp=rows[-1][source["timestamp_column"]],
                watermark_key=rows[-1][source["id_column"]],
                rows_synced=len(rows),
            )



if __name__ == "__main__":
    main()
