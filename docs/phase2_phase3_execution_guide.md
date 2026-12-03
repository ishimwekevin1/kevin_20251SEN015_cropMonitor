# Phase II & III — execution guide and verified handoff

**Student:** ISHIMWE Kevin | **Student ID:** 20251SEN015 | **Group:** B  
**Project:** Rwanda Crop Production and Post-Harvest Loss Monitoring System  
**Course:** INSY 8311

## Verified in the student's FreeSQL schema (2 December 2026)

The student executed the core schema and confirmed 16 tables. The remaining-object installer created the staging table, loss audit table and trigger, PL/SQL packages and two views. The student repaired `IMPORT_PKG` to use the actual `IMPORT_REJECT.REJECT_REASON` column. A query against `USER_OBJECTS` with `STATUS='INVALID'` returned no rows.

**Normalized load completed:** PR #10 was merged into `main` on 2 December 2026. The merged Phase II implementation records 5,109 source records loaded through three batches, zero rejected rows and passing validation checks. This supersedes the earlier status below that described the validator as payload-only and the normalized loader as still outstanding. Keep the SQL output/screenshots from the actual FreeSQL run as submission evidence.

## Phase II deliverables and status

- Dataset card and source-to-target dictionary are in `data/` and `docs/design/`.
- Logical ERD source is `docs/design/erd.md`; the assignment requires `docs/design/erd.png`.
- The public repository currently contains a raw-data README, not the source CSVs. Keep immutable originals in restricted local `data/raw/` storage pending privacy/licence review.
- Earlier inspection recorded 39,330 Season A, 35,584 Season B and 1,949 Season C rows (76,863 total); schemas differ by season. Reconfirm against the exact source copies used for submission.
- Missing values are common due to questionnaire skip logic; do not replace them with zero. Do not recode 9999 or remove negative values without questionnaire evidence.

## Data staging and normalized loading

`scripts/stage_crop_production.py` reads each original CSV using Python's CSV parser and stores rows as JSON in `STG_CROP_PRODUCTION`, preserving season-specific columns and source row order. The Phase II loader and validation work merged in PR #10 maps staged source fields into the normalized 3NF model.

The recorded execution result is **5,109 rows loaded in three batches, zero rejected rows, validation PASS**. This is the current verified project status. Do not confuse the 5,109 imported sample records with the full NISR source archive row count (76,863 across the three Crop_Production files recorded during Phase 0). The import was a selected working load, not proof that the entire archive was loaded.

### Loader prerequisites

1. Install Python dependencies: `python -m pip install -r scripts/requirements.txt`.
2. Set `CROPMON_USER`, `CROPMON_PASSWORD`, and `CROPMON_DSN` as environment variables. If FreeSQL requires an Oracle wallet, set `TNS_ADMIN` to its wallet directory and `ORACLE_WALLET_PASSWORD` if applicable. Never commit credentials or wallet files.
3. Run one source file per batch, e.g. `python scripts/stage_crop_production.py --file data/raw/SeasonA_Crop_Production.csv --season A`.
4. Verify counts with `sql/08_import_verification.sql`.
5. Run the normalized import/verification workflow documented in the current SQL scripts. Preserve batch IDs and query outputs as evidence. Do not rerun destructive setup or load scripts without checking whether the target rows already exist.

The loader uses CSV record ordinal (first data record = 1) for traceability; it does not assume CSV `id` is a business key.

## Phase III privilege limitation and current blocker

The assignment requires a PDB, PDB-local `kevin_admin` user with DBA role, data/index/temp tablespaces, archive-mode evidence and EM Express/DBA-panel evidence. FreeSQL is a shared hosted database. The student's privilege checks returned ORA-00942 for CDB/DBA dictionary views such as `V_$DATABASE`, `V_$PDBS` and `DBA_TABLESPACES`; the account also lacks the required CDB/SYSDBA and tablespace-administration privileges. The student has confirmed they cannot access a university/lab CDB.

**Therefore Phase III cannot be executed in the current FreeSQL account.** Do not keep retrying PDB/tablespace/archive commands there, alter shared-server settings, or claim these objects were created. The student must ask the lecturer for one of: (1) temporary access to an authorized CDB, (2) a supervised lab session, or (3) written approval to submit the prepared scripts and a documented environment limitation instead. If access is granted, run `database/setup/01`–`05` only on that authorized CDB. Tablespace datafile paths must be valid on that Oracle host.

Required tablespaces: data 100M, AUTOEXTEND NEXT 10M MAXSIZE 1G; index 50M, NEXT 10M MAXSIZE 500M; temporary 50M, NEXT 10M MAXSIZE 500M. EM Express port for student ID suffix 15 is 5515 if supported; otherwise use the instructor-approved SQL Developer DBA panel.

## Live dashboard prepared

A Streamlit dashboard is available at `dashboard/app.py`. It queries the two Oracle analytical views directly, uses environment variables/optional wallet configuration, and shows empty states until normalized data is loaded. Install dependencies with `python -m pip install -r scripts/requirements.txt` from the repository root, then launch with `streamlit run dashboard/app.py`. No mock data or credentials are committed.

## Evidence still requiring the student's environment

- Fresh FreeSQL screenshots/outputs showing the 5,109-row load, three batch records, zero rejects, validation status and analytical query results.
- Dashboard screenshots after connecting it to the populated Oracle schema.
- Authorized CDB/PDB screenshots and query outputs for Phase III, only if the lecturer provides access.
- Written lecturer decision on the approved alternative if CDB access cannot be provided.

## Grain and interpretation safeguards

- `PRODUCTION_RECORD` is farmer-unit/crop grain; `PLOT_CROP` is plot/crop grain.
- `UTILIZATION` and `LOSS_RECORD` attach to farmer-crop production records. Avoid summing these after a one-to-many plot join.
- Reported loss (`s2q39`) is not interchangeable with separate loss-cause fields.
- These are survey sample observations; unweighted sums are not national estimates.
