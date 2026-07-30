SELECT
    'PG2' AS source_system,
    toString(transaction_id) AS transaction_id,
    merchant_ref AS external_tx_id,
    pg2_ref AS pg_internal_id,
    customer_id AS client_id,
    client_type,
    gross_amount AS amount,
    fee_amount,
    net_amount,
    currency,
    UPPER(direction) AS direction,
    CASE
        WHEN transaction_status = 'COMPLETED' THEN 'SUCCESS'
        WHEN transaction_status = 'PROCESSING' THEN 'PENDING'
        WHEN transaction_status = 'FAILED' THEN 'FAILED'
        ELSE transaction_status
    END AS status,
    UPPER(bank) AS bank,
    created_at,
    ingested_at
FROM raw.pg2_transactions
WHERE
    created_at > '{watermark_timestamp}'::DateTime64(3, 'UTC')
