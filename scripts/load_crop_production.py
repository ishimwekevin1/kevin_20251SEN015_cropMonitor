
#!/usr/bin/env python3
"""Load NISR 2024 Crop Production data into CropMonitor Oracle."""

import csv
import json
import os
from decimal import Decimal, InvalidOperation
from pathlib import Path

import oracledb

BASE = Path.home() / "Downloads/Rwanda_Seasonal_Agricultural_Survey_2024/datasets"

FILES = {
    "A": BASE / "Season_A__Crop_Production/dataset/sas_2024_seasonA_production.csv",
    "B": BASE / "Season_B__Crop_Production/dataset/sas_2024_seasonB_production.csv",
    "C": BASE / "Season_C__Crop_Production/dataset/sas_2024_seasonC_production.csv",
}

YEAR = "2023/2024"
COMMIT_EVERY = 250

USE_FIELDS = {
    "s2q25_1": ("TRANSFORM_FOOD", "Transformed for food"),
    "s2q25_2": ("TRANSFORM_DRINK", "Transformed for drink"),
    "s2q25_3": ("TRANSFORM_OTHER", "Transformed for other use"),
    "s2q26": ("SOLD", "Sold"),
    "s2q29": ("HOUSEHOLD", "Household consumption"),
    "s2q30": ("LABOUR", "Wage for hired labour"),
    "s2q31": ("FARM_RENT", "Farm rent"),
    "s2q32": ("GIFT", "Gift"),
    "s2q33": ("EXCHANGE", "Exchange"),
    "s2q34": ("SEED", "Seed"),
    "s2q35": ("FODDER", "Fodder"),
    "s2q36": ("STORED", "Stored"),
    "s2q38": ("PUBLIC_STORAGE", "Public storage"),
    "s2q40": ("OTHER_USE", "Other use"),
}

LOSS_FIELDS = {
    "s2q41": ("THEFT", "Stolen at farm", "PRE"),
    "s2q42": ("PESTS", "Insects and pests", "PRE"),
    "s2q43": ("ANIMALS", "Birds and other animals", "PRE"),
    "s2q44": ("FALLEN", "Stalks fallen to ground", "PRE"),
    "s2q45": ("HARVESTING", "Harvesting procedures", "POST"),
    "s2q46": ("TRANSPORT", "Transport", "POST"),
    "s2q47": ("STORAGE", "Storage", "POST"),
    "s2q48": ("PROCESSING", "Harvest processing", "POST"),
    "s2q49": ("PACKAGING", "Packaging", "POST"),
    "s2q50": ("SALES", "Sales", "POST"),
}


def number(value):
    value = (value or "").strip()
    if not value:
        return None
    try:
        result = Decimal(value)
    except InvalidOperation as exc:
        raise ValueError(f"Invalid numeric value: {value}") from exc
    if not result.is_finite():
        raise ValueError(f"Non-finite numeric value: {value}")
    return result


def nonnegative(value, field, notes):
    result = number(value)
    if result is not None and result < 0:
        notes.append(f"Skipped negative {field}={result}")
        return None
    return result


def lookup_id(cursor, table, id_column, key_column, value):
    cursor.execute(
        f"SELECT {id_column} FROM {table} WHERE {key_column}=:v",
        v=value,
    )
    result = cursor.fetchone()
    return result[0] if result else None


def merge_lookup(cursor, table, key_column, value):
    cursor.execute(
        f"""
        MERGE INTO {table} t
        USING (SELECT :v val FROM dual) s
        ON (t.{key_column}=s.val)
        WHEN NOT MATCHED THEN
          INSERT ({key_column}) VALUES (s.val)
        """,
        v=value,
    )


def get_season_id(cursor, season):
    cursor.execute(
        """
        MERGE INTO season t
        USING (
            SELECT :s season_code, :y agricultural_year,
                   :f source_filename
            FROM dual
        ) x
        ON (t.season_code=x.season_code
            AND t.agricultural_year=x.agricultural_year)
        WHEN NOT MATCHED THEN
          INSERT (season_code, agricultural_year, source_filename)
          VALUES (x.season_code, x.agricultural_year, x.source_filename)
        """,
        s=season,
        y=YEAR,
        f=FILES[season].name,
    )

    cursor.execute(
        """
        SELECT season_id FROM season
        WHERE season_code=:s AND agricultural_year=:y
        """,
        s=season,
        y=YEAR,
    )
    return cursor.fetchone()[0]


def create_batch(cursor, season):
    batch_var = cursor.var(oracledb.DB_TYPE_NUMBER)
    cursor.execute(
        """
        INSERT INTO import_batch
            (source_filename, season_code, rows_read,
             rows_loaded, rows_rejected, batch_status)
        VALUES (:f, :s, 0, 0, 0, 'LOADING')
        RETURNING batch_id INTO :b
        """,
        f=FILES[season].name,
        s=season,
        b=batch_var,
    )
    return int(batch_var.getvalue()[0])


def load_row(cursor, season_id, batch_id, row_number, row, season):
    notes = []
    raw = json.dumps(row, ensure_ascii=False, separators=(",", ":"))

    cursor.execute(
        """
        INSERT INTO stg_crop_production
            (batch_id, season_code, source_row_number,
             raw_payload, processing_status)
        VALUES (:b, :s, :n, :p, 'PENDING')
        """,
        b=batch_id,
        s=season,
        n=row_number,
        p=raw,
    )

    province = (row.get("s1q1") or "").strip()
    district = (row.get("s1q2") or "").strip()
    segment = (row.get("s1q4") or "").strip()
    farmer = (row.get("s1q6") or "").strip()
    plot_number = (row.get("s2q1") or "").strip()

    crop_main = (row.get("s2q4") or "").strip()
    crop_other = (row.get("s2q4_o") or "").strip()
    if crop_main.lower() in ("other", "other crop", "other crops") and crop_other:
        crop_name = crop_other
    else:
        crop_name = crop_main or crop_other

    category = (row.get("CropCategory") or "").strip()

    if not all((province, district, segment, farmer, plot_number, crop_name)):
        raise ValueError("Missing required farm, plot or crop identifier")

    age = number(row.get("s1q9"))
    if age is not None:
        if age != age.to_integral_value() or age < 0 or age > 120:
            raise ValueError(f"Invalid farmer age: {age}")

    area = nonnegative(row.get("s2q2"), "s2q2 plot area", notes)
    weight = nonnegative(row.get("plot_weight"), "plot_weight", notes)

    # Geographic area
    cursor.execute(
        """
        MERGE INTO geographic_area t
        USING (SELECT :p province, :d district FROM dual) s
        ON (t.province=s.province AND t.district=s.district)
        WHEN NOT MATCHED THEN
          INSERT (province, district) VALUES (s.province, s.district)
        """,
        p=province,
        d=district,
    )
    cursor.execute(
        """
        SELECT area_id FROM geographic_area
        WHERE province=:p AND district=:d
        """,
        p=province,
        d=district,
    )
    area_id = cursor.fetchone()[0]

    # Stratum
    stratum = (row.get("s1q3") or "").strip()
    stratum_id = None
    if stratum:
        merge_lookup(cursor, "stratum", "stratum_name", stratum)
        stratum_id = lookup_id(
            cursor, "stratum", "stratum_id", "stratum_name", stratum
        )

    # Farm type
    farm_type = (row.get("s1q7") or "").strip()
    farm_type_id = None
    if farm_type:
        merge_lookup(cursor, "farm_type", "source_value", farm_type)
        farm_type_id = lookup_id(
            cursor, "farm_type", "farm_type_id", "source_value", farm_type
        )

    # Farm unit
    cursor.execute(
        """
        MERGE INTO farm_unit t
        USING (
            SELECT :sid sid, :seg seg, :farmer farmer FROM dual
        ) s
        ON (t.season_id=s.sid AND t.segment_id=s.seg
            AND t.farmer_source_id=s.farmer)
        WHEN MATCHED THEN UPDATE SET
            t.area_id=NVL(t.area_id,:area),
            t.stratum_id=NVL(t.stratum_id,:stratum),
            t.farm_type_id=NVL(t.farm_type_id,:farmtype),
            t.gender=NVL(t.gender,:gender),
            t.age_years=NVL(t.age_years,:age)
        WHEN NOT MATCHED THEN INSERT
            (season_id, segment_id, farmer_source_id, area_id,
             stratum_id, farm_type_id, gender, age_years)
        VALUES
            (s.sid, s.seg, s.farmer, :area, :stratum,
             :farmtype, :gender, :age)
        """,
        sid=season_id,
        seg=segment,
        farmer=farmer,
        area=area_id,
        stratum=stratum_id,
        farmtype=farm_type_id,
        gender=(row.get("s1q8") or "").strip() or None,
        age=age,
    )

    cursor.execute(
        """
        SELECT farm_unit_id FROM farm_unit
        WHERE season_id=:s AND segment_id=:g AND farmer_source_id=:f
        """,
        s=season_id,
        g=segment,
        f=farmer,
    )
    farm_id = cursor.fetchone()[0]

    # Crop category and crop
    category_id = None
    if category:
        merge_lookup(cursor, "crop_category", "category_name", category)
        category_id = lookup_id(
            cursor, "crop_category", "category_id", "category_name", category
        )

    cursor.execute(
        """
        MERGE INTO crop t
        USING (SELECT :name crop_name FROM dual) s
        ON (t.crop_name=s.crop_name)
        WHEN MATCHED THEN UPDATE SET
            t.category_id=NVL(t.category_id,:cat)
        WHEN NOT MATCHED THEN
          INSERT (crop_name, category_id)
          VALUES (s.crop_name, :cat)
        """,
        name=crop_name,
        cat=category_id,
    )
    crop_id = lookup_id(
        cursor, "crop", "crop_id", "crop_name", crop_name
    )

    # Plot
    cursor.execute(
        """
        MERGE INTO plot t
        USING (SELECT :f farm_id, :n plot_no FROM dual) s
        ON (t.farm_unit_id=s.farm_id AND t.plot_number=s.plot_no)
        WHEN MATCHED THEN UPDATE SET
            t.plot_area_m2=NVL(t.plot_area_m2,:area),
            t.plot_weight=NVL(t.plot_weight,:weight)
        WHEN NOT MATCHED THEN
          INSERT (farm_unit_id, plot_number, plot_area_m2, plot_weight)
          VALUES (s.farm_id, s.plot_no, :area, :weight)
        """,
        f=farm_id,
        n=plot_number,
        area=area,
        weight=weight,
    )
    cursor.execute(
        """
        SELECT plot_id FROM plot
        WHERE farm_unit_id=:f AND plot_number=:n
        """,
        f=farm_id,
        n=plot_number,
    )
    plot_id = cursor.fetchone()[0]

    # Plot-level crop harvest
    plot_harvest = nonnegative(row.get("s2q21"), "s2q21", notes)
    cursor.execute(
        """
        MERGE INTO plot_crop t
        USING (SELECT :p plot_id, :c crop_id FROM dual) s
        ON (t.plot_id=s.plot_id AND t.crop_id=s.crop_id)
        WHEN MATCHED THEN UPDATE SET
            t.plot_harvest_kg=NVL(t.plot_harvest_kg,:q)
        WHEN NOT MATCHED THEN
          INSERT (plot_id, crop_id, plot_harvest_kg)
          VALUES (s.plot_id, s.crop_id, :q)
        """,
        p=plot_id,
        c=crop_id,
        q=plot_harvest,
    )

    # Farmer-crop harvest and reported loss are stored once per pair.
    harvest = nonnegative(row.get("s2q22"), "s2q22", notes)
    reported_loss = nonnegative(row.get("s2q39"), "s2q39", notes)
    source_key = (row.get("id") or "").strip()[:200] or None

    cursor.execute(
        """
        MERGE INTO production_record t
        USING (SELECT :f farm_id, :c crop_id FROM dual) s
        ON (t.farm_unit_id=s.farm_id AND t.crop_id=s.crop_id)
        WHEN MATCHED THEN UPDATE SET
            t.total_crop_harvest_kg=NVL(t.total_crop_harvest_kg,:harvest),
            t.utilization_reported_loss_kg=
                NVL(t.utilization_reported_loss_kg,:loss),
            t.source_row_key=NVL(t.source_row_key,:sourcekey)
        WHEN NOT MATCHED THEN
          INSERT (farm_unit_id, crop_id, total_crop_harvest_kg,
                  utilization_reported_loss_kg, source_row_key)
          VALUES (s.farm_id, s.crop_id, :harvest, :loss, :sourcekey)
        """,
        f=farm_id,
        c=crop_id,
        harvest=harvest,
        loss=reported_loss,
        sourcekey=source_key,
    )

    cursor.execute(
        """
        SELECT production_id FROM production_record
        WHERE farm_unit_id=:f AND crop_id=:c
        """,
        f=farm_id,
        c=crop_id,
    )
    production_id = cursor.fetchone()[0]

    # Utilization
    for field, (code, label) in USE_FIELDS.items():
        quantity = nonnegative(row.get(field), field, notes)
        if quantity is None:
            continue

        cursor.execute(
            """
            MERGE INTO use_type t
            USING (SELECT :c code FROM dual) s
            ON (t.use_code=s.code)
            WHEN NOT MATCHED THEN
              INSERT (use_code, use_label, source_question)
              VALUES (s.code, :label, :field)
            """,
            c=code,
            label=label,
            field=field,
        )
        cursor.execute(
            """
            MERGE INTO utilization t
            USING (SELECT :p pid, :c code FROM dual) s
            ON (t.production_id=s.pid AND t.use_code=s.code)
            WHEN MATCHED THEN UPDATE SET
                t.quantity_kg=NVL(t.quantity_kg,:q)
            WHEN NOT MATCHED THEN
              INSERT (production_id, use_code, quantity_kg)
              VALUES (s.pid, s.code, :q)
            """,
            p=production_id,
            c=code,
            q=quantity,
        )

    # Loss records
    for field, (code, label, stage) in LOSS_FIELDS.items():
        quantity = nonnegative(row.get(field), field, notes)
        if quantity is None:
            continue

        cursor.execute(
            """
            MERGE INTO loss_type t
            USING (SELECT :c code FROM dual) s
            ON (t.loss_code=s.code)
            WHEN NOT MATCHED THEN
              INSERT (loss_code, loss_label, source_question, loss_stage)
              VALUES (s.code, :label, :field, :stage)
            """,
            c=code,
            label=label,
            field=field,
            stage=stage,
        )
        cursor.execute(
            """
            MERGE INTO loss_record t
            USING (SELECT :p pid, :c code FROM dual) s
            ON (t.production_id=s.pid AND t.loss_code=s.code)
            WHEN MATCHED THEN UPDATE SET
                t.quantity_kg=NVL(t.quantity_kg,:q)
            WHEN NOT MATCHED THEN
              INSERT (production_id, loss_code, quantity_kg)
              VALUES (s.pid, s.code, :q)
            """,
            p=production_id,
            c=code,
            q=quantity,
        )

    message = "; ".join(notes)[:1000] if notes else "Normalized successfully"
    cursor.execute(
        """
        UPDATE stg_crop_production
        SET processing_status='LOADED', processing_message=:m
        WHERE batch_id=:b AND source_row_number=:n
        """,
        m=message,
        b=batch_id,
        n=row_number,
    )


def load_file(cursor, connection, season, path):
    print(f"\nStarting Season {season}: {path.name}")

    season_id = get_season_id(cursor, season)
    batch_id = create_batch(cursor, season)
    connection.commit()

    rows_read = 0
    rows_loaded = 0
    rows_rejected = 0

    try:
        with path.open("r", encoding="utf-8-sig", newline="") as source:
            reader = csv.DictReader(source)
            if not reader.fieldnames:
                raise ValueError("CSV file has no header row.")

            for row_number, row in enumerate(reader, start=1):
                rows_read += 1
                cursor.execute("SAVEPOINT row_start")

                try:
                    load_row(
                        cursor, season_id, batch_id, row_number, row, season
                    )
                    rows_loaded += 1

                except Exception as error:
                    cursor.execute("ROLLBACK TO row_start")
                    raw = json.dumps(row, ensure_ascii=False)
                    cursor.execute(
                        """
                        INSERT INTO stg_crop_production
                            (batch_id, season_code, source_row_number,
                             raw_payload, processing_status, processing_message)
                        VALUES (:b, :s, :n, :p, 'REJECTED', :m)
                        """,
                        b=batch_id,
                        s=season,
                        n=row_number,
                        p=raw,
                        m=str(error)[:1000],
                    )
                    cursor.execute(
                        """
                        INSERT INTO import_reject
                            (batch_id, source_row_number,
                             reject_reason, raw_payload)
                        VALUES (:b, :n, :r, :p)
                        """,
                        b=batch_id,
                        n=row_number,
                        r=str(error)[:1000],
                        p=raw,
                    )
                    rows_rejected += 1

                if rows_read % COMMIT_EVERY == 0:
                    connection.commit()
                    print(f"Season {season}: processed {rows_read} rows...")

        cursor.execute(
            """
            UPDATE import_batch
            SET completed_at=SYSTIMESTAMP,
                rows_read=:read,
                rows_loaded=:loaded,
                rows_rejected=:rejected,
                batch_status='COMPLETED'
            WHERE batch_id=:b
            """,
            read=rows_read,
            loaded=rows_loaded,
            rejected=rows_rejected,
            b=batch_id,
        )
        connection.commit()

        print(
            f"Season {season} complete: read={rows_read}, "
            f"loaded={rows_loaded}, rejected={rows_rejected}, batch={batch_id}"
        )

    except Exception:
        connection.rollback()
        cursor.execute(
            """
            UPDATE import_batch
            SET batch_status='FAILED', completed_at=SYSTIMESTAMP
            WHERE batch_id=:b
            """,
            b=batch_id,
        )
        connection.commit()
        raise


def main():
    user = os.getenv("CROPMON_USER")
    password = os.getenv("CROPMON_PASSWORD")
    dsn = os.getenv("CROPMON_DSN")

    if not all((user, password, dsn)):
        raise SystemExit(
            "Set CROPMON_USER, CROPMON_PASSWORD and CROPMON_DSN first."
        )

    for season, path in FILES.items():
        if not path.is_file():
            raise SystemExit(f"CSV file not found: {path}")

    connect_args = {"user": user, "password": password, "dsn": dsn}
    wallet = os.getenv("TNS_ADMIN")
    if wallet:
        connect_args.update(config_dir=wallet, wallet_location=wallet)
        wallet_password = os.getenv("ORACLE_WALLET_PASSWORD")
        if wallet_password:
            connect_args["wallet_password"] = wallet_password

    connection = oracledb.connect(**connect_args)
    cursor = connection.cursor()

    try:
        for season, path in FILES.items():
            load_file(cursor, connection, season, path)
        print("\nAll three seasons processed.")
    finally:
        cursor.close()
        connection.close()


if __name__ == "__main__":
    main()
