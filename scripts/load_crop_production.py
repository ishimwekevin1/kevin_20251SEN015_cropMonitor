#!/usr/bin/env python3
"""
Student : ISHIMWE Kevin | ID: 20251SEN015 | Group: B | INSY 8311
Project : Rwanda Crop Production and Post-Harvest Loss Monitoring System (CropMonitor)
Script  : scripts/load_crop_production.py

Loads NISR SAS 2024 Crop_Production CSVs (Seasons A, B, C) into the normalized
CropMonitor schema (SEASON ... LOSS_RECORD), logging a batch per season and
data conflicts / rejected rows in IMPORT_REJECT.

SAFETY
  * Credentials are NEVER stored. Username/password come from environment
    variables or a hidden prompt.
  * Raw CSVs are read from a local folder and must NOT be committed to GitHub.
  * FreeSQL schema accounts have a ~10 MB tablespace quota, so by default a
    reproducible sample of WHOLE farm units (~5,000 source rows, stratified by
    season and district) is loaded. Use --full only on an Oracle instance with
    enough space.
  * Everything is ONE transaction: any error rolls the whole load back.

USAGE (from the repository root)
  python scripts/load_crop_production.py --data-dir "<path>/Rwanda_Seasonal_Agricultural_Survey_2024/datasets" --dry-run
  python scripts/load_crop_production.py --data-dir "<path>/..../datasets"
"""
import argparse
import getpass
import json
import os
import random
import sys
from collections import defaultdict

import pandas as pd

AGR_YEAR = "2023/2024"
SEASON_FILES = {
    "A": ("Season_A__Crop_Production", "sas_2024_seasonA_production.csv"),
    "B": ("Season_B__Crop_Production", "sas_2024_seasonB_production.csv"),
    "C": ("Season_C__Crop_Production", "sas_2024_seasonC_production.csv"),
}

# (USE_CODE, USE_LABEL, SOURCE_QUESTION)
USE_TYPES = [
    ("TRANSFORMED", "Transformed (food, drink or other)", "s2q25"),
    ("SOLD", "Sold or to be sold", "s2q26"),
    ("HOUSEHOLD", "Household consumption", "s2q29"),
    ("WAGE", "Wage for hired labour", "s2q30"),
    ("RENT", "Farm rent", "s2q31"),
    ("GIFT", "Offered as a gift", "s2q32"),
    ("EXCHANGE", "Exchanged for other things", "s2q33"),
    ("SEED", "Used as seed", "s2q34"),
    ("FODDER", "Used as fodder", "s2q35"),
    ("STORED", "Stored or to be stored", "s2q36"),
    ("OTHER", "Other use not mentioned", "s2q40"),
]
# (LOSS_CODE, LOSS_LABEL, SOURCE_QUESTION, LOSS_STAGE) - stage per questionnaire
# header: 2.41-2.44 pre-harvest losses, 2.45-2.50 post-harvest losses.
LOSS_TYPES = [
    ("THEFT", "Stolen at farm level", "s2q41", "PRE"),
    ("PEST", "Damaged by insects or pests at farm level", "s2q42", "PRE"),
    ("ANIMAL", "Lost to birds or other animals", "s2q43", "PRE"),
    ("FALLEN", "Stalks fallen to the ground", "s2q44", "PRE"),
    ("HARVEST", "Lost during harvesting procedures", "s2q45", "POST"),
    ("TRANSPORT", "Lost in transport of produce", "s2q46", "POST"),
    ("STORAGE", "Lost during storage procedures", "s2q47", "POST"),
    ("PROCESSING", "Lost during harvest processing", "s2q48", "POST"),
    ("PACKAGING", "Lost during packaging", "s2q49", "POST"),
    ("SALES", "Lost at sales", "s2q50", "POST"),
]
USE_COLS = [u[2] for u in USE_TYPES]
LOSS_COLS = [l[2] for l in LOSS_TYPES]
NUMERIC_COLS = ["s2q2", "plot_weight", "s2q21", "s2q22", "s2q39"] + USE_COLS + LOSS_COLS
READ_COLS = (["id", "Segment_ID", "s1q1", "s1q2", "s1q3", "s1q6", "s1q7", "s1q8", "s1q9",
              "s2q1", "s2q4", "CropCategory"] + NUMERIC_COLS)
TRIGGER = "TRG_LOSS_RECORD_AUDIT"
EST_BYTES_PER_ROW = 450      # rough, incl. indexes
EST_OVERHEAD_BYTES = 3_000_000


# ----------------------------------------------------------------------------
# helpers
# ----------------------------------------------------------------------------
def clean(v):
    """NaN -> None; strip strings."""
    if v is None:
        return None
    if isinstance(v, float) and v != v:
        return None
    if isinstance(v, str):
        v = v.strip()
        return v or None
    return v


def num(v, nd=3):
    v = clean(v)
    return None if v is None else round(float(v), nd)


def sid(v):
    v = clean(v)
    return None if v is None else str(int(v))


def load_season(data_dir, season):
    folder, fname = SEASON_FILES[season]
    path = os.path.join(data_dir, folder, "dataset", fname)
    if not os.path.isfile(path):
        sys.exit(f"ERROR: file not found: {path}")
    df = pd.read_csv(path, usecols=READ_COLS, low_memory=False)
    df["season"] = season
    return df, fname


def row_rejects(df):
    """Vectorised row-level validation (rows that cannot be loaded). Returns Series of reason or ''."""
    reason = pd.Series("", index=df.index)
    for col in ["Segment_ID", "s1q6", "s2q1", "s2q4", "s1q1", "s1q2"]:
        reason = reason.where(~df[col].isna() | (reason != ""), f"missing required field {col}")
    return reason


def sanitize(df):
    """Negative quantities / impossible ages are NOT recoded: the single value is set to NULL
    (the row is kept) and logged with its original value. Returns (df, issues)."""
    issues = []
    checks = [(c, df[c] < 0, "negative value") for c in NUMERIC_COLS]
    checks.append(("s1q9", (df["s1q9"] < 0) | (df["s1q9"] > 120), "age outside 0-120"))
    for col, mask, label in checks:
        for r in df[mask].itertuples():
            val = getattr(r, col)
            issues.append((int(r.id), f"DATA_QUALITY: {label} in {col} ({val}); value not loaded (set to NULL), row kept",
                           json.dumps({"id": int(r.id), "column": col, "original_value": float(val)})))
        df.loc[mask, col] = float("nan")
    return df, issues


def sample_farm_units(df, target_rows, seed):
    """Reproducible sample of WHOLE farm units, stratified by season+district."""
    total = len(df)
    if target_rows is None or target_rows >= total:
        return df
    rng = random.Random(seed)
    keep = []
    for (season, district), g in df.groupby(["season", "s1q2"]):
        quota = max(1, round(target_rows * len(g) / total))
        units = list(g.groupby(["Segment_ID", "s1q6"]).groups.items())
        units.sort(key=lambda kv: kv[0])
        rng.shuffle(units)
        got = 0
        for _, idx in units:
            keep.extend(idx)
            got += len(idx)
            if got >= quota:
                break
    return df.loc[sorted(keep)]


# ----------------------------------------------------------------------------
# pure transformation (testable without a database)
# ----------------------------------------------------------------------------
def build_plan(df):
    """df: valid rows of ONE or more seasons. Returns dict of row lists."""
    df = df.sort_values(["season", "id"]).copy()
    plan = {"farm_unit": [], "plot": [], "plot_crop": [], "production": [],
            "utilization": [], "loss": [], "conflicts": []}

    def conflicts(g, cols, level, keyfn):
        n = g[cols].nunique(dropna=True)
        bad = n[(n > 1).any(axis=1)]
        for k, row in bad.iterrows():
            fields = [c for c in cols if row[c] > 1]
            first_id = int(g.get_group(k)["id"].iloc[0])
            plan["conflicts"].append({"season": k[0], "source_row": first_id,
                                      "reason": f"DATA_CONFLICT [{level}] {keyfn(k)}: differing values in "
                                                f"{','.join(fields)}; kept first non-null value"})

    # --- farm units: (season, segment, farmer)
    gk = ["season", "Segment_ID", "s1q6"]
    g = df.groupby(gk, sort=False)
    fu = g.agg(province=("s1q1", "first"), district=("s1q2", "first"), stratum=("s1q3", "first"),
               ftype=("s1q7", "first"), gender=("s1q8", "first"), age=("s1q9", "first"),
               first_id=("id", "first")).reset_index()
    conflicts(g, ["s1q1", "s1q2", "s1q3", "s1q7", "s1q8", "s1q9"], "FARM_UNIT",
              lambda k: f"season {k[0]} segment {int(k[1])} farmer {int(k[2])}")
    for r in fu.itertuples(index=False):
        age = clean(r.age)
        plan["farm_unit"].append({
            "season": r.season, "segment": sid(r.Segment_ID), "farmer": sid(r.s1q6),
            "province": clean(r.province), "district": clean(r.district),
            "stratum": clean(r.stratum), "ftype": clean(r.ftype), "gender": clean(r.gender),
            "age": None if age is None else int(round(age)), "first_id": int(r.first_id)})

    # --- plots: (season, segment, farmer, plot)
    pk = gk + ["s2q1"]
    g = df.groupby(pk, sort=False)
    pl = g.agg(area=("s2q2", "first"), weight=("plot_weight", "first"), first_id=("id", "first")).reset_index()
    conflicts(g, ["s2q2", "plot_weight"], "PLOT",
              lambda k: f"season {k[0]} segment {int(k[1])} farmer {int(k[2])} plot {int(k[3])}")
    for r in pl.itertuples(index=False):
        plan["plot"].append({"season": r.season, "segment": sid(r.Segment_ID), "farmer": sid(r.s1q6),
                             "plot": sid(r.s2q1), "area": num(r.area), "weight": num(r.weight, 8)})

    # --- plot_crop: one source row each (key verified unique)
    for r in df.itertuples(index=False):
        plan["plot_crop"].append({"season": r.season, "segment": sid(r.Segment_ID), "farmer": sid(r.s1q6),
                                  "plot": sid(r.s2q1), "crop": clean(r.s2q4), "crop_category": clean(r.CropCategory),
                                  "harvest": num(r.s2q21)})

    # --- production records + utilization + loss: (season, segment, farmer, crop)
    ck = gk + ["s2q4"]
    vcols = ["s2q22", "s2q39"] + USE_COLS + LOSS_COLS
    g = df.groupby(ck, sort=False)
    pr = g[vcols + ["id"]].first().reset_index()
    sizes = g.size().rename("n").reset_index()
    pr = pr.merge(sizes, on=ck)
    conflicts(g, vcols, "PRODUCTION_RECORD",
              lambda k: f"season {k[0]} segment {int(k[1])} farmer {int(k[2])} crop {k[3]}")
    for r in pr.to_dict("records"):
        key = {"season": r["season"], "segment": sid(r["Segment_ID"]), "farmer": sid(r["s1q6"]),
               "crop": clean(r["s2q4"])}
        src = f"{r['season']}:{int(r['id'])}" + (f"+{int(r['n']) - 1}" if r["n"] > 1 else "")
        plan["production"].append({**key, "total": num(r["s2q22"]), "reported_loss": num(r["s2q39"]), "src": src})
        for code, _, q in USE_TYPES:
            v = num(r[q])
            if v is not None and v > 0:
                plan["utilization"].append({**key, "code": code, "qty": v})
        for code, _, q, _ in LOSS_TYPES:
            v = num(r[q])
            if v is not None and v > 0:
                plan["loss"].append({**key, "code": code, "qty": v})
    # integrity self-checks against the Oracle unique constraints
    assert len({(r["season"], r["segment"], r["farmer"]) for r in plan["farm_unit"]}) == len(plan["farm_unit"]), "dup farm unit"
    assert len({(r["season"], r["segment"], r["farmer"], r["plot"]) for r in plan["plot"]}) == len(plan["plot"]), "dup plot"
    assert len({(r["season"], r["segment"], r["farmer"], r["plot"], r["crop"]) for r in plan["plot_crop"]}) == len(plan["plot_crop"]), "dup plot_crop"
    assert len({(r["season"], r["segment"], r["farmer"], r["crop"]) for r in plan["production"]}) == len(plan["production"]), "dup production"
    return plan


def summarize(plan, rows_read, rejects):
    return {
        "source_rows_read": rows_read, "rows_rejected": rejects,
        "farm_unit": len(plan["farm_unit"]), "plot": len(plan["plot"]),
        "plot_crop": len(plan["plot_crop"]), "production_record": len(plan["production"]),
        "utilization_positive_rows": len(plan["utilization"]), "loss_record_positive_rows": len(plan["loss"]),
        "data_conflicts_logged": len(plan["conflicts"]),
        "data_quality_values_nulled": len(plan.get("quality", [])),
        "estimated_bytes_data_only": EST_BYTES_PER_ROW * rows_read,
    }


# ----------------------------------------------------------------------------
# database part
# ----------------------------------------------------------------------------
def connect():
    import oracledb
    user = os.environ.get("ORACLE_USER") or input("Oracle username: ").strip()
    pw = os.environ.get("ORACLE_PASSWORD") or getpass.getpass("Oracle password (hidden): ")
    dsn = os.environ.get("ORACLE_DSN", "tcps://db.freesql.com:2484/26ai_un3c1")
    return oracledb.connect(user=user, password=pw, dsn=dsn)


def ins(cur, table, cols, rows):
    if not rows:
        return
    binds = ",".join(f":{i + 1}" for i in range(len(cols)))
    cur.executemany(f"INSERT INTO {table} ({','.join(cols)}) VALUES ({binds})", [[r[c] for c in cols] for r in rows])


def ensure(cur, table, keys, rows, extra=()):
    """Insert rows whose key tuple is not present yet (identity IDs are generated by Oracle)."""
    cur.execute(f"SELECT {','.join(keys)} FROM {table}")
    have = {tuple(r) for r in cur.fetchall()}
    seen, new = set(), []
    for r in rows:
        k = tuple(r[c] for c in keys)
        if k not in have and k not in seen:
            seen.add(k)
            new.append(r)
    ins(cur, table, list(keys) + list(extra), new)
    return len(new)


def idmap(cur, sql, binds=None):
    cur.execute(sql, binds or [])
    return {tuple(r[1:]): r[0] for r in cur.fetchall()}


def db_load(plan_by_season, files, valid_counts, reject_rows, rows_read_by_season, args):
    cur_conn = connect()
    cur = cur_conn.cursor()
    try:
        print(f"Connected as {cur_conn.username}")
        cur.execute("SELECT COUNT(*) FROM farm_unit")
        if cur.fetchone()[0] > 0:
            sys.exit("ABORT: FARM_UNIT already contains data. Run sql/12_reset_load.sql first (no rerun on top of data).")
        cur.execute("SELECT NVL(SUM(bytes),0), NVL(MAX(max_bytes),0) FROM user_ts_quotas")
        used, mx = cur.fetchone()
        est = EST_OVERHEAD_BYTES + EST_BYTES_PER_ROW * sum(rows_read_by_season.values())
        print(f"Tablespace quota: used={used:,} max={mx:,} (-1 = unlimited); rough estimate for this load={est:,} bytes")
        if mx > 0 and used + est > mx and not args.force:
            sys.exit("ABORT: estimated size exceeds your tablespace quota. Lower --target-rows or use --force to try anyway.")

        print("Disabling audit trigger for the bulk load ...")
        cur.execute(f"ALTER TRIGGER {TRIGGER} DISABLE")

        allplan = defaultdict(list)
        for p in plan_by_season.values():
            for k, v in p.items():
                allplan[k].extend(v)

        # ---- reference tables
        for s in plan_by_season:
            ensure(cur, "season", ["season_code", "agricultural_year"],
                   [{"season_code": s, "agricultural_year": AGR_YEAR, "source_filename": files[s]}],
                   extra=["source_filename"])
        ensure(cur, "geographic_area", ["province", "district"], allplan["farm_unit"])
        ensure(cur, "stratum", ["stratum_name"], [{"stratum_name": r["stratum"]} for r in allplan["farm_unit"] if r["stratum"]])
        ensure(cur, "farm_type", ["source_value"], [{"source_value": r["ftype"]} for r in allplan["farm_unit"] if r["ftype"]])
        ensure(cur, "crop_category", ["category_name"], [{"category_name": r["crop_category"]} for r in allplan["plot_crop"]])
        cat = idmap(cur, "SELECT category_id, category_name FROM crop_category")
        crops = {}
        for r in allplan["plot_crop"]:
            crops[r["crop"]] = r["crop_category"]
        ensure(cur, "crop", ["crop_name"], [{"crop_name": c} for c in crops])
        cur.execute("SELECT crop_name FROM crop WHERE category_id IS NULL")
        for (cn,) in cur.fetchall():
            cur.execute("UPDATE crop SET category_id=:1 WHERE crop_name=:2", [cat[(crops[cn],)], cn])
        ensure(cur, "use_type", ["use_code", "use_label", "source_question"],
               [{"use_code": a, "use_label": b, "source_question": c} for a, b, c in USE_TYPES])
        ensure(cur, "loss_type", ["loss_code", "loss_label", "source_question", "loss_stage"],
               [{"loss_code": a, "loss_label": b, "source_question": c, "loss_stage": d} for a, b, c, d in LOSS_TYPES])
        season_id = {k[0]: v for k, v in idmap(cur, "SELECT season_id, season_code FROM season WHERE agricultural_year=:1", [AGR_YEAR]).items()}
        area_id = idmap(cur, "SELECT area_id, province, district FROM geographic_area")
        strat_id = {k[0]: v for k, v in idmap(cur, "SELECT stratum_id, stratum_name FROM stratum").items()}
        ftype_id = {k[0]: v for k, v in idmap(cur, "SELECT farm_type_id, source_value FROM farm_type").items()}
        crop_id = {k[0]: v for k, v in idmap(cur, "SELECT crop_id, crop_name FROM crop").items()}

        counts = {}
        for s, plan in plan_by_season.items():
            print(f"--- Season {s}: loading {rows_read_by_season[s]:,} source rows")
            bid = cur.var(int)
            cur.execute("INSERT INTO import_batch (source_filename, season_code) VALUES (:1,:2) RETURNING batch_id INTO :3",
                        [files[s], s, bid])
            batch_id = bid.getvalue()[0]
            sid_ = season_id[s]

            # farm units
            rows = [{"season_id": sid_, "segment_id": r["segment"], "farmer_source_id": r["farmer"],
                     "area_id": area_id[(r["province"], r["district"])],
                     "stratum_id": strat_id.get(r["stratum"]), "farm_type_id": ftype_id.get(r["ftype"]),
                     "gender": r["gender"], "age_years": r["age"]} for r in plan["farm_unit"]]
            ins(cur, "farm_unit", list(rows[0].keys()), rows)
            fu = {k: v for k, v in idmap(cur, "SELECT farm_unit_id, segment_id, farmer_source_id FROM farm_unit WHERE season_id=:1", [sid_]).items()}

            # plots
            rows = [{"farm_unit_id": fu[(r["segment"], r["farmer"])], "plot_number": r["plot"],
                     "plot_area_m2": r["area"], "plot_weight": r["weight"]} for r in plan["plot"]]
            ins(cur, "plot", list(rows[0].keys()), rows)
            pl = idmap(cur, "SELECT p.plot_id, f.segment_id, f.farmer_source_id, p.plot_number FROM plot p "
                            "JOIN farm_unit f ON f.farm_unit_id=p.farm_unit_id WHERE f.season_id=:1", [sid_])

            # plot_crop
            rows = [{"plot_id": pl[(r["segment"], r["farmer"], r["plot"])], "crop_id": crop_id[r["crop"]],
                     "plot_harvest_kg": r["harvest"]} for r in plan["plot_crop"]]
            ins(cur, "plot_crop", list(rows[0].keys()), rows)

            # production records
            rows = [{"farm_unit_id": fu[(r["segment"], r["farmer"])], "crop_id": crop_id[r["crop"]],
                     "total_crop_harvest_kg": r["total"], "utilization_reported_loss_kg": r["reported_loss"],
                     "source_row_key": r["src"]} for r in plan["production"]]
            ins(cur, "production_record", list(rows[0].keys()), rows)
            pr = idmap(cur, "SELECT pr.production_id, f.segment_id, f.farmer_source_id, c.crop_name FROM production_record pr "
                            "JOIN farm_unit f ON f.farm_unit_id=pr.farm_unit_id JOIN crop c ON c.crop_id=pr.crop_id "
                            "WHERE f.season_id=:1", [sid_])
            ins(cur, "utilization", ["production_id", "use_code", "quantity_kg"],
                [{"production_id": pr[(r["segment"], r["farmer"], r["crop"])], "use_code": r["code"], "quantity_kg": r["qty"]}
                 for r in plan["utilization"]])
            ins(cur, "loss_record", ["production_id", "loss_code", "quantity_kg"],
                [{"production_id": pr[(r["segment"], r["farmer"], r["crop"])], "loss_code": r["code"], "quantity_kg": r["qty"]}
                 for r in plan["loss"]])

            # rejects + conflicts (direct insert; no dependency on package transaction behaviour)
            rej = reject_rows.get(s, [])
            for sr, reason, payload in rej:
                cur.execute("INSERT INTO import_reject (batch_id, source_row_number, reject_reason, raw_payload) VALUES (:1,:2,:3,:4)",
                            [batch_id, sr, reason[:1000], payload])
            for c in plan["conflicts"]:
                cur.execute("INSERT INTO import_reject (batch_id, source_row_number, reject_reason, raw_payload) VALUES (:1,:2,:3,:4)",
                            [batch_id, c["source_row"], c["reason"][:1000], None])
            for sr, reason, payload in plan.get("quality", []):
                cur.execute("INSERT INTO import_reject (batch_id, source_row_number, reject_reason, raw_payload) VALUES (:1,:2,:3,:4)",
                            [batch_id, sr, reason[:1000], payload])
            loaded = len(plan["plot_crop"])
            read = rows_read_by_season[s]
            cur.execute("UPDATE import_batch SET completed_at=SYSTIMESTAMP, rows_read=:1, rows_loaded=:2, rows_rejected=:3, "
                        "batch_status='COMPLETED' WHERE batch_id=:4", [read, loaded, len(rej), batch_id])
            counts[s] = {"batch_id": batch_id, "rows_read": read, "rows_loaded": loaded, "rows_rejected": len(rej),
                         "conflicts": len(plan["conflicts"]), "quality_notes": len(plan.get("quality", []))}

        cur.execute(f"ALTER TRIGGER {TRIGGER} ENABLE")
        cur_conn.commit()
        print("COMMITTED. Audit trigger re-enabled.")
        return counts
    except BaseException:
        cur_conn.rollback()
        try:
            cur.execute(f"ALTER TRIGGER {TRIGGER} ENABLE")
        except Exception:
            pass
        print("ERROR: load rolled back. Trigger re-enabled.", file=sys.stderr)
        raise
    finally:
        cur_conn.close()


# ----------------------------------------------------------------------------
def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--data-dir", required=True, help="folder that contains Season_A__Crop_Production etc.")
    ap.add_argument("--target-rows", type=int, default=5000, help="sample size in source rows (default 5000)")
    ap.add_argument("--full", action="store_true", help="load ALL rows (needs large quota)")
    ap.add_argument("--seed", type=int, default=2024)
    ap.add_argument("--dry-run", action="store_true", help="transform + count only; no database connection")
    ap.add_argument("--force", action="store_true", help="ignore the quota estimate")
    args = ap.parse_args()

    frames, files, rejected, quality = [], {}, {}, {}
    for s in "ABC":
        df, fname = load_season(args.data_dir, s)
        files[s] = fname
        df, issues = sanitize(df)
        quality[s] = {i[0]: [] for i in issues}
        for i in issues:
            quality[s][i[0]].append(i)
        reasons = row_rejects(df)
        bad = df[reasons != ""]
        rejected[s] = [(int(r.id), reasons[r.Index], json.dumps({c: clean(getattr(r, c)) for c in ["id", "Segment_ID", "s1q6", "s2q1", "s2q4"]}, default=str))
                       for r in bad.itertuples()]
        frames.append(df[reasons == ""])
    all_valid = pd.concat(frames, ignore_index=True)
    sample = sample_farm_units(all_valid, None if args.full else args.target_rows, args.seed)

    plan_by_season, rows_read = {}, {}
    for s in "ABC":
        part = sample[sample["season"] == s]
        if part.empty:
            continue
        plan_by_season[s] = build_plan(part)
        rows_read[s] = len(part)
        rejected[s] = rejected[s] if args.full else []   # sampled run only reports rejects among loaded rows
        loaded_ids = set(part["id"].astype(int))
        plan_by_season[s]["quality"] = [i for k, lst in quality[s].items() if k in loaded_ids for i in lst]
    report = {}
    for s, p in plan_by_season.items():
        report[s] = summarize(p, rows_read[s], len(rejected.get(s, [])))
    tot = defaultdict(int)
    for v in report.values():
        for k, x in v.items():
            tot[k] += x
    report["TOTAL"] = dict(tot)
    report["TOTAL"]["estimated_bytes_incl_overhead"] = EST_OVERHEAD_BYTES + report["TOTAL"]["estimated_bytes_data_only"]
    print(json.dumps(report, indent=2))
    with open("expected_counts.json", "w") as f:
        json.dump(report, f, indent=2)
    print("Wrote expected_counts.json (plan from the transformation; compare with the DB after loading).")
    if args.dry_run:
        print("DRY RUN: no database connection made.")
        return
    counts = db_load(plan_by_season, files, None, rejected, rows_read, args)
    with open("load_report.json", "w") as f:
        json.dump(counts, f, indent=2)
    print(json.dumps(counts, indent=2))
    print("Next: run sql/11_validate_load.sql and send me the grid.")


if __name__ == "__main__":
    main()
