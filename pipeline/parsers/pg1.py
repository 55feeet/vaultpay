from utils import parse_pg1_amount, parse_wib_datetime


def parse(record: dict) -> dict:
    return {
        "ref_id": record["ref_id"],
        "external_id": record["external_id"],
        "type": record["type"],
        "client_code": record["client_code"],
        "client_name": record["client_name"],
        "amount": parse_pg1_amount(record["amount"]),
        "fee": parse_pg1_amount(record["fee"]),
        "currency": record["currency"],
        "status": record["status"],
        "bank_code": record["bank_code"],
        "account_number": record["account_number"],
        "transaction_time": parse_wib_datetime(record["timestamp_wib"]),
        "notes": record["notes"],
        "pg1_internal_ref": record["pg1_internal_ref"],
        "client_type": record["client_type"],
        "raw_payload": record,
    }
