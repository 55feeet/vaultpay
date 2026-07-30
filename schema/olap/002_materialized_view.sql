CREATE MATERIALIZED VIEW IF NOT EXISTS base.mv_qris_payments
TO base.qris_payments
AS
SELECT
    payment_id,
    user_id,
    merchant_id,
    merchant_name,
    merchant_category,

    idr_amount AS amount_idr,
    platform_fee_idr,
    net_amount_idr,

    status,
    failure_reason,
    qris_reference,

    initiated_at,
    completed_at,

    ingested_at
FROM raw.qris_payments;

CREATE MATERIALIZED VIEW IF NOT EXISTS base.custody_transactions_mv
TO base.custody_transactions AS
SELECT
    custody_transaction_id,
    event_time,
    event_type,
    tenant_id,
    external_tx_id,
    status,
    sub_status,
    tx_hash,
    operation,
    note,
    asset_id,
    asset_type,
    amount,
    requested_amount,
    net_amount,
    amount_usd,
    network_fee,
    service_fee,
    gas_price,
    fee_currency,
    created_at,
    updated_at,
    confirmations,
    customer_ref_id AS client_id,
    client_type,
    source,
    destination,
    block,
    ingested_at
FROM raw.custody_transactions;

CREATE MATERIALIZED VIEW IF NOT EXISTS base.swap_events_mv
TO base.swap_events AS
SELECT
    swap_id,
    custody1_tx_id AS custody_transaction_id,
    pg1_ref AS fiat_transaction_id,
    client_id,
    client_name,
    client_type,
    direction,
    from_currency,
    from_network,
    to_currency,
    to_network,
    platform_fee_currency,
    from_amount,
    to_amount,
    exchange_rate,
    platform_fee,
    UPPER(status) AS status,
    failure_reason,
    initiated_at,
    executed_at,
    "SWAP_ENGINE" AS source_system,
    ingested_at
FROM raw.swap_events;