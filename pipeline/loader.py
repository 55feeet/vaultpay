import json

from db import get_connection, insert_record
from parsers import pg1, pg2, qris, swap, custody

SOURCES = [
    {
        "file": "data/pg1_transactions.json",
        "table": "pg1_transactions",
        "parser": pg1.parse,
        "conflict_columns": ["ref_id"],
    },
    {
        "file": "data/pg2_transactions.json",
        "table": "pg2_transactions",
        "parser": pg2.parse,
        "conflict_columns": ["transaction_id"],
    },
    {
        "file": "data/qris_payments.json",
        "table": "qris_payments",
        "parser": qris.parse,
        "conflict_columns": ["payment_id"],
    },
    {
        "file": "data/swap_events.json",
        "table": "swap_events",
        "parser": swap.parse,
        "conflict_columns": ["swap_id"],
    },
    {
        "file": "data/custody1_webhooks.json",
        "table": "custody_transactions",
        "parser": custody.parse,
        "conflict_columns": ["custody_transaction_id", "event_time"],
    }
]


def load_source(
    conn,
    file_path,
    parser,
    table_name,
    conflict_columns,
):
    with open(file_path, encoding="utf-8") as f:
        records = json.load(f)

    inserted = 0

    for record in records:
        parsed = parser(record)

        inserted += insert_record(
            conn,
            table_name,
            parsed,
            conflict_columns,
        )

    conn.commit()

    print(f"{table_name}\n"
          f"Processed: {len(records)}\n"
          f"Inserted: {inserted}\n"
          f"Skipped: {len(records) - inserted}\n"
          "------------------------------------------------------")

def main():

    conn = get_connection()
    for source in SOURCES:
        load_source(
            conn,
            source["file"],
            source["parser"],
            source["table"],
            source["conflict_columns"],
        )

    conn.close()


if __name__ == "__main__":
    main()