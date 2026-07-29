from utils import parse_unix_ms


def parse(record: dict) -> dict:
    data = record["data"]

    amount_info = data.get("amountInfo", {})
    fee_info = data.get("feeInfo", {})

    return {
        "custody_transaction_id": data["id"],
        "event_time": parse_unix_ms(record["timestamp"]),
        "event_type": record["type"],
        "tenant_id": record["tenantId"],
        "external_tx_id": data["externalTxId"],
        "status": data["status"],
        "sub_status": data["subStatus"],
        "tx_hash": data["txHash"],
        "operation": data["operation"],
        "note": data["note"],
        "asset_id": data["assetId"],
        "asset_type": data["assetType"],
        "amount": amount_info.get("amount"),
        "requested_amount": amount_info.get("requestedAmount"),
        "net_amount": amount_info.get("netAmount"),
        "amount_usd": amount_info.get("amountUSD"),
        "network_fee": fee_info.get("networkFee"),
        "service_fee": fee_info.get("serviceFee"),
        "gas_price": fee_info.get("gasPrice"),
        "fee_currency": data["feeCurrency"],
        "created_at": parse_unix_ms(data["createdAt"]),
        "updated_at": parse_unix_ms(data["lastUpdated"]),
        "confirmations": data["numOfConfirmations"],
        "customer_ref_id": data["customerRefId"],
        "client_type": data["client_type"],
        "source": data["source"],
        "destination": data["destination"],
        "block": data["blockInfo"],
        "raw_payload": record,
    }