
import csv
import json
import getpass
from pathlib import Path

import oracledb

USERNAME = "ISHIMWEKEVIN11223_SCHEMA_JR8HI"
DSN = "tcps://db.freesql.com:2484/26ai_un3c1"

DATA_DIR = (
    Path.home()
    / "Downloads"
    / "Rwanda_Seasonal_Agricultural_Survey_2024"
)

FILES = [
    ("A", "sas_2024_seasonA_production.csv",
     DATA_DIR / "datasets/Season_A__Crop_Production/dataset/sas_2024_seasonA_production.csv"),
    ("B", "sas_2024_seasonB_production.csv",
     DATA_DIR / "datasets/Season_B__Crop_Production/dataset/sas_2024_seasonB_production.csv"),
    ("C", "sas_2024_seasonC_production.csv",
     DATA_DIR / "datasets/Season_C__Crop_Production/dataset/sas_2024_seasonC_production.csv"),
]

INSERT_SQL = """
    INSERT INTO STG_CROP_PRODUCTION
        (BATCH_ID, SEASON_CODE, SOURCE_ROW_NUMBER, RAW_PAYLOAD)
    VALUES (:1, :2, :3, TO_CLOB(:4))
"""

BATCH_SIZE = 100


def main():
    for season, filename, path in FILES:
        if not path.is_file():
            raise FileNotFoundError(f"CSV not found: {path}")

    password = getpass.getpass("FreeSQL password: ")

    connection = oracledb.connect(
        user=USERNAME,
        password=password,
        dsn=DSN,
        tcp_connect_timeout=30,
    )

    total_staged = 0

    try:
        with connection.cursor() as query_cursor, \
             connection.cursor() as insert_cursor:

            insert_cursor.setinputsizes(
                None, None, None, 32767
            )

            for season, filename, path in FILES:

                print(f"\nStarting Season {season}...", flush=True)

                query_cursor.execute("""
                    SELECT BATCH_ID
                    FROM IMPORT_BATCH
                    WHERE SOURCE_FILENAME = :filename
                      AND SEASON_CODE = :season
                """, filename=filename, season=season)

                result = query_cursor.fetchone()

                if result is None:
                    raise RuntimeError(
                        f"Import batch missing for Season {season}"
                    )

                batch_id = result[0]

                query_cursor.execute("""
                    SELECT SOURCE_ROW_NUMBER
                    FROM STG_CROP_PRODUCTION
                    WHERE BATCH_ID = :batch_id
                """, batch_id=batch_id)

                existing = {
                    row[0] for row in query_cursor.fetchall()
                }

                pending = []
                file_rows = 0
                staged = 0

                with path.open(
                    "r", encoding="utf-8-sig", newline=""
                ) as csvfile:

                    reader = csv.DictReader(csvfile)

                    if not reader.fieldnames:
                        raise RuntimeError(
                            f"Missing CSV headers: {filename}"
                        )

                    for row_number, row in enumerate(reader, start=1):
                        file_rows += 1

                        if row_number in existing:
                            continue

                        payload = json.dumps(
                            row,
                            ensure_ascii=False,
                            separators=(",", ":")
                        )

                        if len(payload) > 32767:
                            raise ValueError(
                                f"JSON row {row_number} in Season "
                                f"{season} exceeds 32767 characters."
                            )

                        pending.append((
                            batch_id,
                            season,
                            row_number,
                            payload
                        ))

                        if len(pending) >= BATCH_SIZE:
                            insert_cursor.executemany(
                                INSERT_SQL, pending
                            )
                            staged += len(pending)
                            connection.commit()
                            pending.clear()

                            print(
                                f"Season {season}: "
                                f"{staged} rows uploaded",
                                flush=True
                            )

                if pending:
                    insert_cursor.executemany(
                        INSERT_SQL, pending
                    )
                    staged += len(pending)
                    connection.commit()

                total_staged += staged

                print(
                    f"Season {season} complete: "
                    f"{file_rows} CSV rows, "
                    f"{staged} newly staged, "
                    f"{len(existing)} previously staged",
                    flush=True
                )

        print(
            f"\nUPLOAD COMPLETE: {total_staged} new rows staged.",
            flush=True
        )

    finally:
        connection.close()


if __name__ == "__main__":
    main()
