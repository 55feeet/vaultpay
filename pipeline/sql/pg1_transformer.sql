SELECT
    'PG1' AS source_system,
    ref_id AS transaction_id,
    external_id AS external_tx_id,
    pg1_internal_ref AS pg_internal_id,
    client_code AS client_id,
    client_name AS client_name,
    client_type,
    amount,
    fee AS fee_amount,
    amount - fee AS net_amount,
    currency,
    CASE
        WHEN type = 'credit' THEN 'DEPOSIT'
        WHEN type = 'debit' THEN 'WITHDRAWAL'
        ELSE type
    END AS direction,
    status,
    UPPER(bank_code) AS bank,
    account_number,
    notes,
    transaction_time AS created_at,
    ingested_at
FROM raw.pg1_transactions
WHERE
    transaction_time > '{watermark_timestamp}'::DateTime64(3, 'UTC')
