"""Load the CSV files into DuckDB and run every query in queries.sql.

Run with:  python run_queries.py
It works from any folder, because paths are built from this file's location.
"""
import re
from pathlib import Path

import duckdb

BASE = Path(__file__).resolve().parent
generation_csv = (BASE / "data" / "electricity_data.csv").as_posix()
regions_csv = (BASE / "data" / "regions.csv").as_posix()

con = duckdb.connect()
con.execute(f"CREATE TABLE generation AS SELECT * FROM read_csv_auto('{generation_csv}')")
con.execute(f"CREATE TABLE regions AS SELECT * FROM read_csv_auto('{regions_csv}')")

sql_text = (BASE / "queries.sql").read_text(encoding="utf-8")
blocks = re.split(r"(?m)^-- (Q\d+): ", sql_text)[1:]          # ['Q1', 'text...', 'Q2', 'text...']

for label, body in zip(blocks[0::2], blocks[1::2]):
    title, _, query = body.partition("\n")
    print(f"\n=== {label}: {title.strip()} ===")
    print(con.execute(query).df().to_string(index=False))
