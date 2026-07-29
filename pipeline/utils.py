from datetime import datetime
from zoneinfo import ZoneInfo


def parse_pg1_amount(amount: str) -> int:
    """
    Convert '33.900.000' -> 33900000
    """
    return int(amount.replace(".", ""))


def parse_wib_datetime(dt: str):
    """
    Convert '20/06/2026 21:53:13' (WIB) -> UTC datetime
    """
    local = datetime.strptime(dt, "%d/%m/%Y %H:%M:%S")
    local = local.replace(tzinfo=ZoneInfo("Asia/Jakarta"))
    return local.astimezone(ZoneInfo("UTC"))


def parse_unix_ms(timestamp: int):
    """
    Convert Unix milliseconds to UTC datetime
    """
    return datetime.fromtimestamp(timestamp / 1000, tz=ZoneInfo("UTC"))


def parse_iso_datetime(dt: str):
    """
    Parse ISO8601 datetime into timezone-aware datetime.
    """
    return datetime.fromisoformat(dt.replace("Z", "+00:00"))
