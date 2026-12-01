# Phase II & III Work Log

**Student:** ISHIMWE Kevin (20251SEN015)  
**Group:** B  
**Project:** CropMonitor — Rwanda Crop Production & Post-Harvest Loss Monitoring System

## Phase II: Dataset, normalization and logical design
- Inspected Season A/B/C Crop Production CSV files from the SAS 2024 archive.
- Verified record counts: Season A 39,330; B 35,584; C 1,949 (76,863 total).
- Verified exact duplicate rows: zero in the three inspected files.
- Missing-cell counts: A 1,007,574; B 866,751; C 38,662. These are raw cell counts; conditional/skip-logic fields are expected to be missing, so missingness requires interpretation.
- Added dataset card, normalization narrative, logical ERD source and an expanded grouped source-to-target crosswalk covering the NISR questionnaire fields, seasonal schema differences and staging-only fields.
- The official NISR catalog lists 95/97/96 questionnaire variables for Seasons A/B/C; the inspected CSVs had 96/98/97 columns because of an additional CSV row identifier. The crosswalk documents this discrepancy.
- Raw CSV upload remains pending; original files should be preserved and privacy/licence conditions checked before repository upload.
- The crosswalk now maps every metadata field group either to a normalized target column or to the preserved raw staging payload. Detailed code labels and special-value interpretation still require the questionnaire/codebook.

## Phase III: PDB scripts prepared
PDB name (lowercase, under 30 chars): `groupb_20251sen015_cropmon_db` (29 chars).  
Admin user: `kevin_admin` (lab PDF convention specifies password equal to first name; script uses `kevin`).  
Tablespaces: `cropmon_data` 100M max 1G; `cropmon_idx` 50M max 500M; `cropmon_temp` 50M max 500M; autoextend increments 10M.

Five scripts are provided in `database/setup/`. Scripts are not executed or verified against the Oracle server. Additional schema-level scripts in `sql/05_plsql_features.sql`, `sql/06_analytical_views.sql` and `sql/07_validation_and_demo.sql` implement staging validation, reporting, audit logging, reusable views and verification queries; these new scripts are prepared but not yet executed in FreeSQL. PDB creation needs CDB-level permissions and Oracle Managed Files or valid host file paths. Tablespace file paths are placeholders and must be adjusted for a local/authorized Oracle server. Do not change archive logging on a shared server.

## Remaining user/server-dependent evidence
- Execute scripts and capture actual screenshots/query outputs.
- Confirm Oracle server permits PDB creation and privileged configuration.
- Set EM Express port 5515 if supported and authorized; otherwise use SQL Developer DBA panel per instructions.
- Raw dataset upload, ERD image export, full source field mapping, and review of data privacy/licensing remain to be completed.
