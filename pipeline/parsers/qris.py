from utils import parse_iso_datetime


def parse(record: dict) -> dict:
    return {
        "payment_id": record["payment_id"],
        "user_id": record["user_id"],
        "merchant_id": record["merchant_id"],
        "merchant_name": record["merchant_name"],
        "merchant_category": record["merchant_category"],
        "idr_amount": record["idr_amount"],
        "platform_fee_idr": record["platform_fee_idr"],
        "net_amount_idr": record["net_amount_idr"],
        "status": record["status"],
        "failure_reason": record["failure_reason"],
        "qris_reference": record["qris_reference"],
        "initiated_at": parse_iso_datetime(record["initiated_at"]),
        "completed_at": (
            parse_iso_datetime(record["completed_at"])
            if record["completed_at"]
            else None
        ),
        "raw_payload": record,
    }