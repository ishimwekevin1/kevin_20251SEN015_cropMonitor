#!/usr/bin/env python3
"""Stage NISR SAS 2024 Crop Production CSV rows as lossless JSON payloads.

Student: ISHIMWE Kevin | ID: 20251SEN015 | Group: B
Project: Rwanda Crop Production and Post-Harvest Loss Monitoring System
This stages source rows only. It does NOT map them into normalized fact tables.
"""
from __future__ import annotations
import argparse
import csv
import json
import os
import sys
from pathlib import Path

try:
    import oracledb
except ImportError:
    raise SystemExit("Install dependencies: python -m pip install -r scripts/requirements.txt")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--file", required=True, type=Path)
    parser.add_argument("--season", required=True, choices=("A", "B", "C"))
    parser.add_argument("--dsn", default=os.getenv("CROPMON_DSN"))
    parser.add_argument("--batch-size", type=int, default=500)
    args = parser.parse_args()

    user, password = os.getenv("CROPMON_USER"), os.getenv("CROPMON_PASSWORD")
    if not user or not password or not args.dsn:
        raise SystemExit("Set CROPMON_USER, CROPMON_PASSWORD and CROPMON_DSN; never hard-code credentials.")
    if args.batch_size < 1 or not args.file.is_file():
        raise SystemExit("Use a positive --batch-size and an existing --file.")

    kwargs = {"user": user, "password": password, "dsn": args.dsn}
    wallet = os.getenv("TNS_ADMIN")
    if wallet:
        kwargs.update(config_dir=wallet, wallet_location=wallet)
        if os.getenv("ORACLE_WALLET_PASSWORD"):
            kwargs["wallet_password"] = os.environ["ORACLE_WALLET_PASSWORD"]

    connection = oracledb.connect(**kwargs)
    cursor = connection.cursor()
    batch_var = cursor.var(oracledb.DB_TYPE_NUMBER)
    inserted = 0
    try:
        cursor.execute(
            """INSERT INTO import_batch
                 (source_filename, season_code, started_at, rows_read,
                  rows_loaded, rows_rejected, batch_status)
               VALUES (:filename, :season, SYSTIMESTAMP, 0, 0, 0, 'STAGING')
               RETURNING batch_id INTO :batch_id""",
            filename=args.file.name, season=args.season, batch_id=batch_var)
        batch_id = int(batch_var.getvalue()[0])
        insert_sql = """INSERT INTO stg_crop_production
          (batch_id, season_code, source_row_number, raw_payload, processing_status)
          VALUES (:batch_id, :season_code, :source_row_number, :raw_payload, 'PENDING')"""
        pending = []
        with args.file.open("r", encoding="utf-8-sig", newline="") as source:
            reader = csv.DictReader(source)
            if not reader.fieldnames:
                raise ValueError("CSV has no header row.")
            for ordinal, record in enumerate(reader, start=1):
                pending.append({
                    "batch_id": batch_id,
                    "season_code": args.season,
                    "source_row_number": ordinal,
                    "raw_payload": json.dumps(record, ensure_ascii=False, separators=(",", ":")),
                })
                if len(pending) >= args.batch_size:
                    cursor.executemany(insert_sql, pending)
                    inserted += len(pending)
                    pending.clear()
        if pending:
            cursor.executemany(insert_sql, pending)
            inserted += len(pending)
        # rows_read is maintained by CROPMON_IMPORT_PKG during validation.
        # Do not pre-fill it here or the validator would count these rows twice.
        cursor.execute(
            "UPDATE import_batch SET batch_status='STAGED' WHERE batch_id=:b",
            b=batch_id)
        connection.commit()
        print(f"Batch ID: {batch_id}\nSource: {args.file.name} (Season {args.season})")
        print(f"Rows staged: {inserted}\nStatus: STAGED")
        print("Raw JSON staging only; normalized-table loading is a separate step.")
        return 0
    except Exception:
        connection.rollback()
        raise
    finally:
        cursor.close()
        connection.close()


if __name__ == "__main__":
    sys.exit(main())
