---------------------------------------------------------------
-- Custody1 Webhook Events
---------------------------------------------------------------

CREATE TABLE custody_transactions (
    custody_transaction_id UUID NOT NULL,
    event_time TIMESTAMPTZ NOT NULL,
    event_type TEXT NOT NULL,
    tenant_id TEXT,
    external_tx_id TEXT,
    status TEXT,
    sub_status TEXT,
    tx_hash TEXT,
    operation TEXT,
    note TEXT,
    asset_id TEXT,
    asset_type TEXT,
    amount NUMERIC,
    requested_amount NUMERIC,
    net_amount NUMERIC,
    amount_usd NUMERIC,
    network_fee NUMERIC,
    service_fee NUMERIC,
    gas_price NUMERIC,
    fee_currency TEXT,
    created_at TIMESTAMPTZ,
    updated_at TIMESTAMPTZ,
    confirmations INTEGER,
    customer_ref_id TEXT,
    client_type TEXT,
    source JSONB,
    destination JSONB,
    block JSONB,

    raw_payload JSONB NOT NULL,

    PRIMARY KEY (
        custody_transaction_id,
        event_time
    )
);


---------------------------------------------------------------
-- PG1 Transactions
---------------------------------------------------------------

CREATE TABLE pg1_transactions (
    ref_id TEXT PRIMARY KEY,
    external_id TEXT,
    type TEXT,
    client_code TEXT,
    client_name TEXT,
    amount BIGINT,
    fee BIGINT,
    currency TEXT,
    status TEXT,
    bank_code TEXT,
    account_number TEXT,
    transaction_time TIMESTAMPTZ,
    notes TEXT,
    pg1_internal_ref TEXT,
    client_type TEXT,

    raw_payload JSONB NOT NULL
);


---------------------------------------------------------------
-- PG2 Transactions
---------------------------------------------------------------

CREATE TABLE pg2_transactions (
    transaction_id UUID PRIMARY KEY,
    merchant_ref TEXT,
    direction TEXT,
    customer_id TEXT,
    gross_amount BIGINT,
    fee_amount BIGINT,
    net_amount BIGINT,
    currency TEXT,
    transaction_status TEXT,
    created_at TIMESTAMPTZ,
    bank TEXT,
    pg2_ref TEXT,
    client_type TEXT,

    raw_payload JSONB NOT NULL
);


---------------------------------------------------------------
-- Swap Events
---------------------------------------------------------------

CREATE TABLE swap_events (
    swap_id UUID PRIMARY KEY,
    client_id TEXT,
    client_name TEXT,
    direction TEXT,
    from_currency TEXT,
    from_network TEXT,
    to_currency TEXT,
    to_network TEXT,
    from_amount NUMERIC,
    to_amount NUMERIC,
    exchange_rate NUMERIC,
    platform_fee NUMERIC,
    platform_fee_currency TEXT,
    status TEXT,
    failure_reason TEXT,
    initiated_at TIMESTAMPTZ,
    executed_at TIMESTAMPTZ,
    custody1_tx_id UUID,
    pg1_ref TEXT,
    client_type TEXT,

    raw_payload JSONB NOT NULL
);


---------------------------------------------------------------
-- QRIS Payments
---------------------------------------------------------------

CREATE TABLE qris_payments (
    payment_id UUID PRIMARY KEY,
    user_id TEXT,
    merchant_id TEXT,
    merchant_name TEXT,
    merchant_category TEXT,
    idr_amount BIGINT,
    platform_fee_idr BIGINT,
    net_amount_idr BIGINT,
    status TEXT,
    failure_reason TEXT,
    qris_reference TEXT,
    initiated_at TIMESTAMPTZ,
    completed_at TIMESTAMPTZ,

    raw_payload JSONB NOT NULL
);