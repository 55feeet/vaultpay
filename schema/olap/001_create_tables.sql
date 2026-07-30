CREATE DATABASE IF NOT EXISTS raw;

CREATE DATABASE IF NOT EXISTS base;

CREATE DATABASE IF NOT EXISTS metadata;

CREATE TABLE IF NOT EXISTS raw.pg1_transactions
(
    ref_id           String,
    external_id      Nullable(String),
    type             LowCardinality(Nullable(String)),
    client_code      LowCardinality(Nullable(String)),
    client_name      Nullable(String),
    client_type      LowCardinality(Nullable(String)),
    amount           Nullable(Decimal(20, 8)),
    fee              Nullable(Decimal(20, 8)),
    currency         LowCardinality(Nullable(String)),
    status           LowCardinality(Nullable(String)),
    bank_code        LowCardinality(Nullable(String)),
    account_number   Nullable(String),
    transaction_time Nullable(DateTime64(3, 'UTC')),
    notes            Nullable(String),
    pg1_internal_ref Nullable(String),
    raw_payload      String,
    ingested_at      DateTime64(3, 'UTC') DEFAULT now64(3)
)
ENGINE = MergeTree
PRIMARY KEY (ref_id)
ORDER BY (ref_id);

CREATE TABLE IF NOT EXISTS raw.pg2_transactions
(
    transaction_id     UUID,
    merchant_ref       Nullable(String),
    pg2_ref            Nullable(String),
    direction          LowCardinality(Nullable(String)),
    client_type        LowCardinality(Nullable(String)),
    customer_id        Nullable(String),
    gross_amount       Nullable(Decimal(20, 8)),
    fee_amount         Nullable(Decimal(20, 8)),
    net_amount         Nullable(Decimal(20, 8)),
    currency           LowCardinality(Nullable(String)),
    transaction_status LowCardinality(Nullable(String)),
    bank               LowCardinality(Nullable(String)),
    created_at         Nullable(DateTime64(3, 'UTC')),
    raw_payload        String,
    ingested_at        DateTime64(3, 'UTC') DEFAULT now64(3)
)
ENGINE = MergeTree
PRIMARY KEY transaction_id
ORDER BY transaction_id;

CREATE TABLE IF NOT EXISTS raw.swap_events
(
    swap_id               UUID,
    custody1_tx_id        Nullable(UUID),
    pg1_ref               Nullable(String),
    client_id             Nullable(String),
    client_name           Nullable(String),
    client_type           LowCardinality(Nullable(String)),
    direction             LowCardinality(Nullable(String)),
    from_currency         LowCardinality(Nullable(String)),
    from_network          LowCardinality(Nullable(String)),
    to_currency           LowCardinality(Nullable(String)),
    to_network            LowCardinality(Nullable(String)),
    platform_fee_currency LowCardinality(Nullable(String)),
    from_amount           Nullable(Decimal(20, 8)),
    to_amount             Nullable(Decimal(20, 8)),
    exchange_rate         Nullable(Decimal(20, 8)),
    platform_fee          Nullable(Decimal(20, 8)),
    status                LowCardinality(Nullable(String)),
    failure_reason        Nullable(String),
    initiated_at          Nullable(DateTime64(3, 'UTC')),
    executed_at           Nullable(DateTime64(3, 'UTC')),
    raw_payload           String,
    ingested_at           DateTime64(3, 'UTC') DEFAULT now64(3)
)
ENGINE = MergeTree
PRIMARY KEY swap_id
ORDER BY swap_id;

CREATE TABLE IF NOT EXISTS raw.qris_payments
(
    payment_id        UUID,
    user_id           Nullable(String),
    merchant_id       Nullable(String),
    merchant_name     Nullable(String),
    merchant_category LowCardinality(Nullable(String)),
    idr_amount        Nullable(Decimal(20, 8)),
    platform_fee_idr  Nullable(Decimal(20, 8)),
    net_amount_idr    Nullable(Decimal(20, 8)),
    status            LowCardinality(Nullable(String)),
    failure_reason    Nullable(String),
    qris_reference    Nullable(String),
    initiated_at      Nullable(DateTime64(3, 'UTC')),
    completed_at      Nullable(DateTime64(3, 'UTC')),
    raw_payload       String,
    ingested_at       DateTime64(3, 'UTC') DEFAULT now64(3)
)
ENGINE = MergeTree
PRIMARY KEY payment_id
ORDER BY payment_id;

CREATE TABLE IF NOT EXISTS raw.custody_transactions
(
    custody_transaction_id UUID,
    event_time             DateTime64(3, 'UTC'),
    event_type             String,
    tenant_id              Nullable(String),
    external_tx_id         Nullable(String),
    status                 LowCardinality(Nullable(String)),
    sub_status             LowCardinality(Nullable(String)),
    tx_hash                Nullable(String),
    operation              LowCardinality(Nullable(String)),
    note                   Nullable(String),
    asset_id               LowCardinality(Nullable(String)),
    asset_type             LowCardinality(Nullable(String)),
    amount                 Nullable(Decimal(20, 8)),
    requested_amount       Nullable(Decimal(20, 8)),
    net_amount             Nullable(Decimal(20, 8)),
    amount_usd             Nullable(Decimal(20, 8)),
    network_fee            Nullable(Decimal(20, 8)),
    service_fee            Nullable(Decimal(20, 8)),
    gas_price              Nullable(Decimal(20, 8)),
    fee_currency           LowCardinality(Nullable(String)),
    created_at             Nullable(DateTime64(3, 'UTC')),
    updated_at             Nullable(DateTime64(3, 'UTC')),
    confirmations          Nullable(Int32),
    customer_ref_id        Nullable(String),
    client_type            LowCardinality(Nullable(String)),
    source                 Nullable(String),
    destination            Nullable(String),
    block                  Nullable(String),
    raw_payload            String,
    ingested_at            DateTime64(3, 'UTC') DEFAULT now64(3)
)
ENGINE = MergeTree
PRIMARY KEY (custody_transaction_id, event_time)
ORDER BY (custody_transaction_id, event_time);

-- base
CREATE TABLE IF NOT EXISTS base.fiat_transactions
(
    source_system       String, -- PG1 or PG2
    transaction_id      String, -- ref_id (PG1) or transaction_id (PG2)
    external_tx_id      Nullable(String), -- external_id (PG1) or merchant_ref (PG2)
    pg_internal_ref     Nullable(String), -- pg1_internal_ref (PG1) or pg2_ref (PG2)
    client_id           Nullable(String), -- client_code (PG1) or customer_id (PG2)
    client_name         Nullable(String), -- client_name (PG1) or none (PG2)
    client_type         LowCardinality(Nullable(String)),

    amount              Nullable(Decimal(20, 8)), -- amount (PG1) or gross_amount (PG2)
    fee_amount          Nullable(Decimal(20, 8)), -- fee (PG1) or fee_amount (PG2)
    net_amount          Nullable(Decimal(20, 8)), -- net_amount (PG2) or calculated (amount - fee)
    currency            LowCardinality(Nullable(String)),

    direction           LowCardinality(Nullable(String)), -- e.g. type (PG1) or direction (PG2)
    status              LowCardinality(Nullable(String)), -- status (PG1) or transaction_status (PG2)
    bank                LowCardinality(Nullable(String)), -- bank_code (PG1) or bank (PG2)
    account_number      Nullable(String), -- account_number (PG1) or none (PG2)
    notes               Nullable(String),

    created_at          DateTime64(3, 'UTC'), -- transaction_time (PG1) or created_at (PG2)
    ingested_at         DateTime64(3, 'UTC')
)
ENGINE = ReplacingMergeTree( ingested_at )
ORDER BY
(
    source_system,
    transaction_id
);

CREATE TABLE IF NOT EXISTS base.swap_events
(
    swap_id                 UUID,
    custody_transaction_id  Nullable(UUID),
    fiat_transaction_id     Nullable(String),
    client_id               Nullable(String),
    client_name             Nullable(String),
    client_type             LowCardinality(Nullable(String)),
    direction               LowCardinality(Nullable(String)),
    from_currency           LowCardinality(Nullable(String)),
    from_network            LowCardinality(Nullable(String)),
    to_currency             LowCardinality(Nullable(String)),
    to_network              LowCardinality(Nullable(String)),
    platform_fee_currency   LowCardinality(Nullable(String)),
    from_amount             Nullable(Decimal(20, 8)),
    to_amount               Nullable(Decimal(20, 8)),
    exchange_rate           Nullable(Decimal(20, 8)),
    platform_fee            Nullable(Decimal(20, 8)),
    status                  LowCardinality(Nullable(String)),
    failure_reason          Nullable(String),
    initiated_at            Nullable(DateTime64(3, 'UTC')),
    executed_at             Nullable(DateTime64(3, 'UTC')),
    source_system           String,
    ingested_at             DateTime64(3, 'UTC')
)
ENGINE = ReplacingMergeTree(ingested_at)
PRIMARY KEY swap_id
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
    qris_reference Nullable(String),
    initiated_at DateTime64(3,'UTC'),
    completed_at Nullable(DateTime64(3,'UTC')),
    ingested_at DateTime64(3,'UTC')
)
ENGINE = ReplacingMergeTree(ingested_at)
ORDER BY payment_id;

CREATE TABLE IF NOT EXISTS base.custody_transactions
(
    custody_transaction_id UUID,
    event_time             DateTime64(3, 'UTC'),
    event_type             String,
    tenant_id              Nullable(String),
    external_tx_id         Nullable(String),
    status                 LowCardinality(Nullable(String)),
    sub_status             LowCardinality(Nullable(String)),
    tx_hash                Nullable(String),
    operation              LowCardinality(Nullable(String)),
    note                   Nullable(String),
    asset_id               LowCardinality(Nullable(String)),
    asset_type             LowCardinality(Nullable(String)),
    amount                 Nullable(Decimal(20, 8)),
    requested_amount       Nullable(Decimal(20, 8)),
    net_amount             Nullable(Decimal(20, 8)),
    amount_usd             Nullable(Decimal(20, 8)),
    network_fee            Nullable(Decimal(20, 8)),
    service_fee            Nullable(Decimal(20, 8)),
    gas_price              Nullable(Decimal(20, 8)),
    fee_currency           LowCardinality(Nullable(String)),
    created_at             Nullable(DateTime64(3, 'UTC')),
    updated_at             Nullable(DateTime64(3, 'UTC')),
    confirmations          Nullable(Int32),
    client_id              Nullable(String),
    client_type            LowCardinality(Nullable(String)),
    source                 Nullable(String),
    destination            Nullable(String),
    block                  Nullable(String),
    ingested_at            DateTime64(3, 'UTC')
)
ENGINE = ReplacingMergeTree(ingested_at)
PRIMARY KEY (custody_transaction_id, event_time)
ORDER BY (custody_transaction_id, event_time);
