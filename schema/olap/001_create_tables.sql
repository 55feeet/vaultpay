CREATE DATABASE IF NOT EXISTS raw;

CREATE DATABASE IF NOT EXISTS base;

CREATE DATABASE IF NOT EXISTS metadata;

CREATE TABLE IF NOT EXISTS raw.pg1_transactions
(
    ref_id String,
    external_id String,
    type String,
    client_code String,
    client_name Nullable(String),
    amount Decimal(20, 8),
    fee Decimal(20, 8),
    currency String,
    status String,
    bank_code String,
    account_number String,
    transaction_time DateTime64(3, 'UTC'),
    notes Nullable(String),
    pg1_internal_ref String,
    client_type String,
    raw_payload String,
    ingested_at DateTime64(3, 'UTC')
)
ENGINE = MergeTree
ORDER BY (transaction_time, ref_id);

CREATE TABLE IF NOT EXISTS raw.pg2_transactions
(
    transaction_id String,
    merchant_ref String,
    direction String,
    customer_id String,
    gross_amount Decimal(20, 8),
    fee_amount Decimal(20, 8),
    net_amount Decimal(20, 8),
    currency String,
    transaction_status String,
    created_at DateTime64(3, 'UTC'),
    bank String,
    pg2_ref String,
    client_type String,

    raw_payload String,
    ingested_at DateTime64(3, 'UTC')
)
ENGINE = MergeTree
ORDER BY (created_at, transaction_id);

CREATE TABLE IF NOT EXISTS raw.swap_events
(
    swap_id String,
    client_id String,
    client_name Nullable(String),
    direction String,
    from_currency String,
    from_network Nullable(String),
    to_currency String,
    to_network Nullable(String),
    from_amount Decimal(20, 8),
    to_amount Nullable(Decimal(20, 8)),
    exchange_rate Decimal(20, 8),
    platform_fee Decimal(20, 8),
    platform_fee_currency String,
    status String,
    failure_reason Nullable(String),
    initiated_at DateTime64(3, 'UTC'),
    executed_at Nullable(DateTime64(3, 'UTC')),
    custody1_tx_id Nullable(String),
    pg1_ref Nullable(String),
    client_type String,

    raw_payload String,
    ingested_at DateTime64(3, 'UTC')
)
ENGINE = MergeTree
ORDER BY (initiated_at, swap_id);

CREATE TABLE IF NOT EXISTS raw.qris_payments
(
    payment_id String,
    user_id String,
    merchant_id String,
    merchant_name String,
    merchant_category String,
    idr_amount Decimal(20, 8),
    platform_fee_idr Decimal(20, 8),
    net_amount_idr Decimal(20, 8),
    status String,
    failure_reason Nullable(String),
    qris_reference Nullable(String),
    initiated_at DateTime64(3, 'UTC'),
    completed_at Nullable(DateTime64(3, 'UTC')),

    raw_payload String,
    ingested_at DateTime64(3, 'UTC')
)
ENGINE = MergeTree
ORDER BY (initiated_at, payment_id);

CREATE TABLE IF NOT EXISTS raw.custody_transactions
(
    custody_transaction_id String,
    event_time DateTime64(3, 'UTC'),
    event_type String,
    tenant_id String,
    external_tx_id String,
    status String,
    sub_status Nullable(String),
    tx_hash Nullable(String),
    operation String,
    note Nullable(String),
    asset_id String,
    asset_type String,
    source_type String,
    source_id Nullable(String),
    source_name String,
    source_address Nullable(String),
    destination_type String,
    destination_id Nullable(String),
    destination_name String,
    destination_address Nullable(String),
    amount Decimal(20, 8),
    requested_amount Decimal(20, 8),
    net_amount Decimal(20, 8),
    amount_usd Decimal(20, 8),
    network_fee Decimal(20, 8),
    service_fee Decimal(20, 8),
    gas_price Nullable(Decimal(20, 8)),
    fee_currency String,
    created_at DateTime64(3, 'UTC'),
    updated_at DateTime64(3, 'UTC'),
    confirmations Int32,
    customer_ref_id Nullable(String),
    client_type String,
    source Nullable(String),
    destination Nullable(String),
    block Nullable(String),
    raw_payload String,
    ingested_at DateTime64(3, 'UTC')
)
ENGINE = MergeTree
ORDER BY (created_at, custody_transaction_id);

-- metadata
CREATE TABLE IF NOT EXISTS metadata.pipeline_checkpoints
(
    source_name String,
    watermark_timestamp DateTime64(3, 'UTC'),
    watermark_key String,
    last_sync_at DateTime64(3, 'UTC'),
    rows_synced UInt64
)
ENGINE = ReplacingMergeTree(last_sync_at)
ORDER BY source_name;

-- initial checkpoint
INSERT INTO metadata.pipeline_checkpoints
(
    source_name,
    watermark_timestamp,
    watermark_key,
    last_sync_at,
    rows_synced
)
VALUES
('pg1_transactions', '1970-01-01 00:00:00', '', now64(3), 0),
('pg2_transactions', '1970-01-01 00:00:00', '', now64(3), 0),
('swap_events', '1970-01-01 00:00:00', '', now64(3), 0),
('qris_payments', '1970-01-01 00:00:00', '', now64(3), 0),
('custody_transactions', '1970-01-01 00:00:00', '', now64(3), 0);

-- base
CREATE TABLE IF NOT EXISTS base.transactions
(
    source_system String,
    transaction_id String,
    external_reference String,
    transaction_type String,
    client_id String,
    client_name Nullable(String),
    amount Decimal(18,2),
    fee Decimal(18,2),
    net_amount Decimal(18,2),
    currency String,
    status String,
    bank String,
    client_type String,
    transaction_time DateTime64(3, 'UTC'),
    notes Nullable(String),
    ingested_at DateTime64(3, 'UTC')
)
ENGINE = ReplacingMergeTree( ingested_at )
ORDER BY
(
    source_system,
    transaction_id
);

CREATE TABLE IF NOT EXISTS base.swaps
(
    swap_id String,
    source_system String,
    client_id String,
    client_name Nullable(String),
    client_type String,
    direction String,
    from_currency String,
    from_network Nullable(String),
    to_currency String,
    to_network Nullable(String),
    from_amount Decimal(18,8),
    to_amount Nullable(Decimal(18,2)),
    exchange_rate Decimal(18,6),
    platform_fee Decimal(18,8),
    platform_fee_currency String,
    status String,
    failure_reason Nullable(String),
    custody_transaction_id Nullable(String),
    fiat_transaction_id Nullable(String),
    initiated_at DateTime64(3,'UTC'),
    executed_at Nullable(DateTime64(3,'UTC')),
    ingested_at DateTime64(3,'UTC')
)
ENGINE = ReplacingMergeTree(ingested_at)
ORDER BY swap_id;

CREATE TABLE IF NOT EXISTS base.qris_payments
(
    payment_id String,
    user_id String,
    merchant_id String,
    merchant_name String,
    merchant_category String,
    amount_idr Decimal(18,2),
    platform_fee_idr Decimal(18,2),
    net_amount_idr Decimal(18,2),
    status String,
    failure_reason Nullable(String),
    qris_reference String,
    initiated_at DateTime64(3,'UTC'),
    completed_at Nullable(DateTime64(3,'UTC')),
    ingested_at DateTime64(3,'UTC')
)
ENGINE = ReplacingMergeTree(ingested_at)
ORDER BY payment_id;

CREATE TABLE IF NOT EXISTS base.custody_transactions
(
    transaction_id String,
    external_transaction_id String,
    client_id Nullable(String),
    client_type String,
    status String,
    operation String,
    asset_id String,
    asset_type String,
    amount Decimal(18,8),
    amount_usd Decimal(18,2),
    network_fee Decimal(18,8),
    fee_currency String,
    source_address Nullable(String),
    destination_address Nullable(String),
    tx_hash Nullable(String),
    created_at DateTime64(3,'UTC'),
    updated_at DateTime64(3,'UTC'),
    ingested_at DateTime64(3,'UTC')
)
ENGINE = ReplacingMergeTree(ingested_at)
ORDER BY transaction_id;
