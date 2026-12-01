# Phase II & III execution notes and realistic completion status

**Student:** ISHIMWE Kevin — 20251SEN015  
**Group:** B  
**Project:** CropMonitor  
**Course:** INSY 8311

## What is already in the repository

- The logical Oracle schema contains 16 core tables.
- The project DDL was executed in the student's FreeSQL Oracle 26ai schema; the student confirmed all 16 tables are visible in USER_TABLES.
- The initial five indexes were created by the same DDL run.
- Phase II dataset card, normalization narrative, logical ERD source and working data dictionary are present.
- Phase III scripts for PDB, user grants, tablespaces, archive-log checks and verification are prepared, but have not been run on a privileged CDB.

## Important environment distinction

FreeSQL is a shared hosted database service. The student's current account previously showed ordinary schema privileges such as CREATE SESSION, CREATE TABLE, CREATE VIEW, CREATE PROCEDURE, CREATE SEQUENCE, CREATE TRIGGER and CREATE TYPE. There is no evidence that it has SYSDBA/CDB privileges. Therefore:

- Creating a PDB, granting DBA, creating host datafiles/tablespaces, changing ARCHIVELOG mode and configuring EM Express cannot be assumed possible from this account.
- Do not try privileged commands on a shared service, and do not claim those tasks are complete without actual server evidence.
- If the lecturer requires these exact tasks, they must be run on an authorized local/lab CDB or demonstrated by an instructor-provided environment. If no such environment is available, submit the prepared scripts plus an honest limitation note and ask the lecturer whether an approved alternative is acceptable.

## SQL execution order

Run each script once, connected to the CropMonitor schema:

1. sql/01_create_tables.sql — already executed and verified (16 core tables).
2. sql/02_create_staging_tables.sql — creates STG_CROP_PRODUCTION and its index; execute once.
3. sql/03_import_package.sql — starter reject/batch package; execute after staging table exists.
4. sql/05_plsql_features.sql — adds audit logging, staging validation, reporting function and explicit-cursor report.
5. sql/06_analytical_views.sql — creates reusable analytical views.

Use Run Script rather than repeatedly executing a selection. These are DDL scripts and generally should be run once; a second run can return ORA-00955 because the object already exists. Do not drop existing project objects just to remove that message.

## Phase II remaining evidence

1. Preserve the original NISR CSVs and season-specific metadata. Do not edit the source files.
2. Upload at least 500 rows of the relevant source data into the staging table, retaining source filename, season and source row number. The staging design stores each original row as JSON text so different A/B/C column sets can be preserved.
3. The validation package currently checks that each staged raw payload is present and records rejects. It does not yet parse every season-specific question into the normalized tables.
4. The grouped source-to-target crosswalk is now documented in docs/design/data_dictionary.md. Code-label decoding, special-value handling and full automated CSV-to-table mapping still require the NISR questionnaire/codebook and actual source files; do not guess at codes, units or skip logic.
5. Export docs/design/erd.md to docs/design/erd.png using diagrams.net or Mermaid-compatible tooling.
6. Capture genuine screenshots of staging counts, object compilation and query output if required by the lecturer.

## Phase III evidence checklist

- PDB name/open mode query from CDB root.
- Admin account status and role from inside the PDB.
- Data/index/temp tablespace sizes, autoextend and max sizes.
- Archive-log mode query from CDB root; explain that it is CDB-wide.
- EM Express port 5515 if supported; otherwise use the lecturer-approved SQL Developer DBA alternative.
- Screenshots must show actual output from the authorized Oracle environment.

## Data interpretation safeguards

- The three inspected Crop Production files contain 76,863 rows in total: Season A 39,330, Season B 35,584, Season C 1,949.
- Their schemas differ (96, 98 and 97 columns); preserve season-specific raw records.
- Missing values are often caused by questionnaire skip logic. Do not fill all missing cells with zero.
- Do not silently recode 9999 or remove negative values without checking the questionnaire.
- Farmer-crop loss/utilization and plot-crop harvest have different grains. Do not multiply farmer-crop totals by plot rows.
- These are survey sample observations. Do not label unweighted sums as national estimates.
