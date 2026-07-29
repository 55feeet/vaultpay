---------------------------------------------------------------
-- Custody
---------------------------------------------------------------

CREATE INDEX idx_custody_status
ON custody_transactions(status);

CREATE INDEX idx_custody_customer
ON custody_transactions(customer_ref_id);

CREATE INDEX idx_custody_created_at
ON custody_transactions(created_at);

CREATE INDEX idx_custody_updated_at
ON custody_transactions(updated_at);

CREATE INDEX idx_custody_external_tx
ON custody_transactions(external_tx_id);


---------------------------------------------------------------
-- PG1
---------------------------------------------------------------

CREATE INDEX idx_pg1_transaction_time
ON pg1_transactions(transaction_time);

CREATE INDEX idx_pg1_status
ON pg1_transactions(status);

CREATE INDEX idx_pg1_client
ON pg1_transactions(client_code);

CREATE INDEX idx_pg1_external_id
ON pg1_transactions(external_id);


---------------------------------------------------------------
-- PG2
---------------------------------------------------------------

CREATE INDEX idx_pg2_created_at
ON pg2_transactions(created_at);

CREATE INDEX idx_pg2_status
ON pg2_transactions(transaction_status);

CREATE INDEX idx_pg2_customer
ON pg2_transactions(customer_id);


---------------------------------------------------------------
-- Swap
---------------------------------------------------------------

CREATE INDEX idx_swap_initiated_at
ON swap_events(initiated_at);

CREATE INDEX idx_swap_status
ON swap_events(status);

CREATE INDEX idx_swap_client
ON swap_events(client_id);


---------------------------------------------------------------
-- QRIS
---------------------------------------------------------------

CREATE INDEX idx_qris_initiated_at
ON qris_payments(initiated_at);

CREATE INDEX idx_qris_status
ON qris_payments(status);

CREATE INDEX idx_qris_user
ON qris_payments(user_id);

CREATE INDEX idx_qris_merchant
ON qris_payments(merchant_id);