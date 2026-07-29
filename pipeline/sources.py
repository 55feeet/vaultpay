SOURCES = [
    {
        "name": "pg1_transactions",
        "postgres_table": "pg1_transactions",
        "clickhouse_table": "raw.pg1_transactions",
        "timestamp_column": "transaction_time",
        "id_column": "ref_id",
    },
    {
        "name": "pg2_transactions",
        "postgres_table": "pg2_transactions",
        "clickhouse_table": "raw.pg2_transactions",
        "timestamp_column": "created_at",
        "id_column": "transaction_id",
    },
    {
        "name": "qris_payments",
        "postgres_table": "qris_payments",
        "clickhouse_table": "raw.qris_payments",
        "timestamp_column": "initiated_at",
        "id_column": "payment_id",
    },
    {
        "name": "swap_events",
        "postgres_table": "swap_events",
        "clickhouse_table": "raw.swap_events",
        "timestamp_column": "initiated_at",
        "id_column": "swap_id",
    },
    {
        "name": "custody_transactions",
        "postgres_table": "custody_transactions",
        "clickhouse_table": "raw.custody_transactions",
        "timestamp_column": "event_time",
        "id_column": "custody_transaction_id",
    }
]
