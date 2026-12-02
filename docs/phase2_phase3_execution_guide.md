# Phase II & III — execution guide and verified handoff

**Student:** ISHIMWE Kevin | **Student ID:** 20251SEN015 | **Group:** B  
**Project:** Rwanda Crop Production and Post-Harvest Loss Monitoring System  
**Course:** INSY 8311

## Verified in the student's FreeSQL schema (2 December 2026)

The student executed the core schema and confirmed 16 tables. The remaining-object installer created the staging table, loss audit table and trigger, PL/SQL packages and two views. The student repaired `IMPORT_PKG` to use the actual `IMPORT_REJECT.REJECT_REASON` column. A query against `USER_OBJECTS` with `STATUS='INVALID'` returned no rows. This verifies compilation status only; it does not verify imported survey records or successful normalized loading.

## Phase II deliverables and status

- Dataset card and source-to-target dictionary are in `data/` and `docs/design/`.
- Logical ERD source is `docs/design/erd.md`; the assignment requires `docs/design/erd.png`.
- The public repository currently contains a raw-data README, not the source CSVs. Keep immutable originals in restricted local `data/raw/` storage pending privacy/licence review.
- Earlier inspection recorded 39,330 Season A, 35,584 Season B and 1,949 Season C rows (76,863 total); schemas differ by season. Reconfirm against the exact source copies used for submission.
- Missing values are common due to questionnaire skip logic; do not replace them with zero. Do not recode 9999 or remove negative values without questionnaire evidence.

## Data staging — scope boundary

`scripts/stage_crop_production.py` reads an original CSV using Python's CSV parser and stores each row as JSON in `STG_CROP_PRODUCTION`, preserving season-specific columns and source row order. It creates an `IMPORT_BATCH` record and marks the batch `STAGED`.

The current PL/SQL `CROPMON_IMPORT_PKG.VALIDATE_STAGED_BATCH` checks that each payload is present and marks it `VALIDATED` or `REJECTED`. It is a preliminary payload check, **not** field-level validation and **not** a loader into the 3NF fact tables. Do not report `rows_loaded` as populated until a separate, field-mapped normalized loader has been implemented and executed.

### Loader prerequisites

1. Install Python dependencies: `python -m pip install -r scripts/requirements.txt`.
2. Set `CROPMON_USER`, `CROPMON_PASSWORD`, and `CROPMON_DSN` as environment variables. If FreeSQL requires an Oracle wallet, set `TNS_ADMIN` to its wallet directory and `ORACLE_WALLET_PASSWORD` if applicable. Never commit credentials or wallet files.
3. Run one source file per batch, e.g. `python scripts/stage_crop_production.py --file data/raw/SeasonA_Crop_Production.csv --season A`.
4. Verify counts with `sql/08_import_verification.sql`.
5. Run `sql/09_validate_staged_batch.sql` only after staging verification. The final normalized-table load remains a separate task.

The loader uses CSV record ordinal (first data record = 1) for traceability; it does not assume CSV `id` is a business key.

## Phase III privilege limitation

The assignment requires a PDB, PDB-local `kevin_admin` user with DBA role, data/index/temp tablespaces, archive-mode evidence and EM Express/DBA-panel evidence. FreeSQL is a shared hosted database. The student's prior privilege check did not establish SYSDBA/CDB privileges. Do not alter the shared server's archive mode or claim a PDB was created there. Run `database/setup/01`–`05` only on an authorized personal/lab CDB with DBA/SYSDBA access. Tablespace datafile paths must be valid on that Oracle host.

Required tablespaces: data 100M, AUTOEXTEND NEXT 10M MAXSIZE 1G; index 50M, NEXT 10M MAXSIZE 500M; temporary 50M, NEXT 10M MAXSIZE 500M. EM Express port for student ID suffix 15 is 5515 if supported; otherwise use the instructor-approved SQL Developer DBA panel.

## Live dashboard prepared

A Streamlit dashboard is available at `dashboard/app.py`. It queries the two Oracle analytical views directly, uses environment variables/optional wallet configuration, and shows empty states until normalized data is loaded. Install dependencies with `python -m pip install -r scripts/requirements.txt` from the repository root, then launch with `streamlit run dashboard/app.py`. No mock data or credentials are committed.

## Evidence still requiring the student's environment

- Genuine FreeSQL screenshots/outputs for object status, staged row counts and analytical queries.
- Authorized CDB/PDB screenshots and query outputs for Phase III; these cannot be fabricated from a shared schema.
- Lecturer confirmation if a shared FreeSQL account is accepted as an alternative to the PDB/CDB task.

## Grain and interpretation safeguards

- `PRODUCTION_RECORD` is farmer-unit/crop grain; `PLOT_CROP` is plot/crop grain.
- `UTILIZATION` and `LOSS_RECORD` attach to farmer-crop production records. Avoid summing these after a one-to-many plot join.
- Reported loss (`s2q39`) is not interchangeable with separate loss-cause fields.
- These are survey sample observations; unweighted sums are not national estimates.
