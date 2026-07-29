import json

from db import get_connection, insert_record
from parsers.pg1 import parse

with open("data/pg1_transactions.json", encoding="utf-8") as f:
    records = json.load(f)

conn = get_connection()

parsed = parse(records[0])

insert_record(
    conn,
    "pg1_transactions",
    parsed,
    ["ref_id"],
)

print("Inserted successfully!")