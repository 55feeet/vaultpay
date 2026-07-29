from utils import parse_iso_datetime


def parse(record: dict) -> dict:
    return {
        "transaction_id": record["transaction_id"],
        "merchant_ref": record["merchant_ref"],
        "direction": record["direction"],
        "customer_id": record["customer_id"],
        "gross_amount": record["gross_amount"],
        "fee_amount": record["fee_amount"],
        "net_amount": record["net_amount"],
        "currency": record["currency"],
        "transaction_status": record["transaction_status"],
        "created_at": parse_iso_datetime(record["created_at_utc"]),
        "bank": record["bank"],
        "pg2_ref": record["pg2_ref"],
        "client_type": record["client_type"],
        "raw_payload": record,
    }