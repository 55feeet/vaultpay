CONFIG = [
    {
        "name": "pg1_transactions",
        "sql_file_name": "pg1_transformer.sql",
        "postgres_table": "pg1_transactions",
        "clickhouse_table": "base.fiat_transactions",
        "timestamp_column": "created_at",
        "id_column": "transaction_id",
    },
    {
        "name": "pg2_transactions",
        "sql_file_name": "pg2_transformer.sql",
        "postgres_table": "pg2_transactions",
        "clickhouse_table": "base.fiat_transactions",
        "timestamp_column": "created_at",
        "id_column": "transaction_id",
    }
]
