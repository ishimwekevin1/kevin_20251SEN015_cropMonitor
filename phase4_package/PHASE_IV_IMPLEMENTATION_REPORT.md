# CROPMonitor — PHASE IV IMPLEMENTATION REPORT

**Student:** ISHIMWE Kevin  
**Student ID:** 20251SEN015  
**Group:** B  
**Course:** INSY 8311 — Database Development with PL/SQL  
**Project:** CropMonitor: Rwanda Crop Production and Post-Harvest Loss Monitoring System  
**Environment:** Oracle FreeSQL 26ai Shared Database

## 1. Phase IV Overview

Phase IV covers database tables, constraints, staging, data cleaning, loading controls, and validation.

The work was performed using the shared Oracle FreeSQL 26ai environment.

## 2. Database Constraints

The live database schema was reviewed, and constraint names were standardized.

The completed constraint-renaming procedure reported successful execution.

The schema includes primary keys, unique constraints, foreign keys, and check constraints across the project tables.

## 3. Staging and Data Cleaning

Three import batches are registered:

| Season | Source file | Batch status | Staging rows |
|---|---|---|---:|
| A | sas_2024_seasonA_production.csv | PARTIAL | 700 |
| B | sas_2024_seasonB_production.csv | COMPLETED | 0 |
| C | sas_2024_seasonC_production.csv | COMPLETED | 0 |

A Python uploader was used to insert Season A source records into `STG_CROP_PRODUCTION`.

A total of 700 Season A records were successfully committed.

The cleaning script executed successfully. No status or processing-message normalization was necessary.

## 4. Staging Validation Results

| Validation | Result |
|---|---:|
| Total staged records | 700 |
| Empty payload records | 0 |
| Records with PENDING status | 700 |
| Season A records staged | 700 |
| Season B records staged | 0 |
| Season C records staged | 0 |

## 5. Controlled Production Loading

The production-load review returned:

- Existing `PRODUCTION_RECORD` rows: 4,791.
- Available staging records: 700.
- Production inserts performed by the Phase IV load script: 0.

Production loading was deferred because source-to-target mapping and duplicate reconciliation must be completed before inserting the staged records.

This protects the existing production data from accidental duplication or incorrect mapping.

## 6. Storage Limitation

The shared FreeSQL `USERS` tablespace has a 10 MB quota.

At the time of the storage check:

- Quota: 10 MB
- Used: 9.19 MB
- Remaining: 0.81 MB

The uploader encountered `ORA-01536: space quota exceeded for tablespace 'USERS'` while attempting to continue staging.

Consequently, only the 700 successfully committed Season A records are reported as Phase IV staged records. Seasons B and C were not staged by the Phase IV uploader.

## 7. Existing Production Data Protection

The Phase IV load-review script performed SELECT queries only.

Existing production records and audit history were not deleted or overwritten.

No claim is made that the 700 staged records were loaded into the production tables.

## 8. Phase IV Scripts

The Phase IV package includes:

- `database/ddl/01_create_tables.sql`
- `database/ddl/02_constraints.sql`
- `database/dml/05_staging_load.sql`
- `database/dml/06_clean.sql`
- `database/dml/07_load_tables.sql`
- `database/tests/09_cascade_tests.sql`
- `database/tests/10_staging_validation.sql`

## 9. Conclusion

The Phase IV staging demonstration, cleaning execution, constraint-name standardization, and validation queries were completed in the shared Oracle environment.

The full staging and production-loading process remains limited by the shared database storage quota and the need for verified source-to-target mapping.

All reported figures reflect the observed database results and do not represent a claim that the complete survey dataset was staged during Phase IV.
