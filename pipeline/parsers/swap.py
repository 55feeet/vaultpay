from utils import parse_iso_datetime


def parse(record: dict) -> dict:
    return {
        "swap_id": record["swap_id"],
        "client_id": record["client_id"],
        "client_name": record["client_name"],
        "direction": record["direction"],
        "from_currency": record["from_currency"],
        "from_network": record["from_network"],
        "to_currency": record["to_currency"],
        "to_network": record["to_network"],
        "from_amount": record["from_amount"],
        "to_amount": record["to_amount"],
        "exchange_rate": record["exchange_rate"],
        "platform_fee": record["platform_fee"],
        "platform_fee_currency": record["platform_fee_currency"],
        "status": record["status"],
        "failure_reason": record["failure_reason"],
        "initiated_at": parse_iso_datetime(record["initiated_at"]),
        "executed_at": (
            parse_iso_datetime(record["executed_at"])
            if record["executed_at"]
            else None
        ),
        "custody1_tx_id": record["custody1_tx_id"],
        "pg1_ref": record["pg1_ref"],
        "client_type": record["client_type"],
        "raw_payload": record,
    }