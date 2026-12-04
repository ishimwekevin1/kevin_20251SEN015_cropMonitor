# Rwanda Crop Production and Post-Harvest Loss Monitoring System

**Student:** ISHIMWE Kevin — **Student ID:** 20251SEN015  
**Course:** INSY 8311 — Database Development with PL/SQL  
**Instructor:** Eric Maniraguha

## Problem statement
Agricultural planning depends on reliable information about crop production, utilization and losses. Rwanda's Seasonal Agricultural Survey (SAS) provides detailed records across crops, seasons and districts, but the data must be modelled carefully. Farmer-crop utilization and reported loss values can repeat across plot rows; aggregating them at the wrong grain can double-count quantities.

## Objectives
1. Build a normalized Oracle database for seasonal crop production, plot harvest, utilization and reported loss records.
2. Validate and load the public NISR SAS 2024 data while preserving source traceability and rejected-row evidence.
3. Compare descriptive production, utilization and pre-/post-harvest loss indicators by crop, season and district.
4. Implement PL/SQL packages, procedures, functions, explicit cursors, triggers and exception handling.
5. Deliver an interactive dashboard connected to the live Oracle database.

## Data source
National Institute of Statistics of Rwanda (NISR), *Rwanda Seasonal Agricultural Survey 2024* (agricultural year 2023/2024). The Data Sharing Platform collection contains 12 public CSV datasets: Crop Production, Household Screening, Agricultural Practices, and Fertilizer and Pesticide Use for Seasons A, B and C. The inspected archive's Crop_Production tables contain 39,330 Season A rows, 35,584 Season B rows and 1,949 Season C rows (76,863 total). The inspection also reported 83 crop names, 21 categories, five provinces and 30 districts.

- Collection: https://data.gov.rw/collections/360cab66-ac0e-4aa0-9c5e-43c052d0bf0a
- Dataset page: https://data.gov.rw/datasets/f1fe0aa2-fbb5-4945-a4d7-796cd3703d00
- NISR terms of use: https://www.statistics.gov.rw/terms-use (CC BY 4.0 unless a dataset states otherwise; acknowledge NISR and preserve data integrity).

## Database design
The schema separates reference entities and facts: SEASON, GEOGRAPHIC_AREA, STRATUM, FARM_TYPE, CROP_CATEGORY, CROP, FARM_UNIT, PLOT, PRODUCTION_RECORD, PLOT_CROP, USE_TYPE, UTILIZATION, LOSS_TYPE, LOSS_RECORD, IMPORT_BATCH and IMPORT_REJECT.

**Grain rule:** FARM_UNIT is unique within season by sampling segment and farmer ID. PLOT_CROP stores plot-crop harvest. PRODUCTION_RECORD stores farmer-crop values. UTILIZATION and LOSS_RECORD reference PRODUCTION_RECORD so farmer-crop values are not multiplied by the number of plots. The s2q39 reported-loss measure remains separate from the s2q41–s2q50 cause breakdown.

## Planned PL/SQL features
- IMPORT_PKG: validate staged records and log rejected source rows.
- LOSS_PKG: calculate explicitly defined descriptive loss indicators with zero-denominator handling.
- REPORT_PKG: produce crop, district and seasonal summaries.
- Explicit cursors: process staged batches in a controlled manner.
- Triggers: audit selected data changes and enforce business restrictions.
- Exceptions: handle invalid references, duplicate records and invalid quantities.

## Innovation
A Streamlit dashboard connected to the live Oracle database using python-oracledb. It will provide crop, season and district filters, descriptive KPIs and separate pre-/post-harvest loss charts. Business rules remain in PL/SQL; static mock-ups do not satisfy the project requirement.

## Limitations and data-quality rules
This is a survey sample, not a census. Season C has fewer observations. Do not present unweighted sample sums as national estimates. Confirm questionnaire codes before recoding values such as 9999 or removing negative observations. Do not join plot weights to farmer-crop utilization/loss totals without confirming NISR's estimation methodology. Source records and transformations must remain traceable.

## Repository structure
- `docs/proposal/` — proposal
- `docs/research/` — research log and source notes
- `docs/database/` — database design and ERD
- `docs/presentation/` — presentation outline
- `sql/` — Oracle DDL, staging, PL/SQL starter and analytical queries
- `scripts/stage_crop_production.py` — CSV-to-JSON staging loader (staging only; normalized fact loading is separate)
- `dashboard/app.py` — live Streamlit dashboard backed by Oracle analytical views
- `SUBMISSION_CHECKLIST.md` — Phase 0 submission actions

## Selected references
- Austin, K. G., et al. (2020). Impacts of climate change on the potential productivity of eleven staple crops in Rwanda. *Sustainability, 12*(10), 4116. https://doi.org/10.3390/su12104116
- Ntabakirabose, G., et al. (2021). Analysis of the factors influencing maize postharvest losses and effect of agricultural inputs supply on productivity in Rwanda: A case of Gatsibo and Nyagatare. *American Journal of Management Science and Engineering, 6*(6), 203–212. https://doi.org/10.11648/j.ajmse.20210606.14
- Ministry of Agriculture and Animal Resources. (2025). *Annual report 2023–2024*. https://www.minagri.gov.rw/fileadmin/user_upload/Minagri/Publications/Annual_Reports/MINAGRI_Annual_Report_for_2023-24_FY__FINAL.pdf
- National Institute of Statistics of Rwanda. (2024). *Rwanda Seasonal Agricultural Survey 2024* [Dataset]. https://data.gov.rw/collections/360cab66-ac0e-4aa0-9c5e-43c052d0bf0a
- Oracle. (2021). *Oracle Database 21c: Coding PL/SQL subprograms and packages*. https://docs.oracle.com/en/database/oracle/oracle-database/21/adfns/coding-subprograms-and-packages.html


## Phase I – Business Process Modeling

Selected process: Agricultural Survey Data Import, Validation, Storage and Analytical Reporting.

- **Modeling tool:** diagrams.net (draw.io). Editable source: [business_process_diagram.drawio](docs/business_process/business_process_diagram.drawio).
- **Published diagram link:** [View the published business process diagram](https://viewer.diagrams.net/?tags=%7B%7D&lightbox=1&highlight=0000ff&edit=_blank&layers=1&nav=1&title=business_process_diagram.drawio&dark=auto#R%3Cmxfile%3E%3Cdiagram%20id%3D%22phase1%22%20name%3D%22Business%20Process%22%3E3ZrRcqM2FIafxjPtRWcM2Ni5TGxn25nsNLvubq%2BFdADFgKgQcZynryQEGIx3MxQYT28cdCQZ%2BM7PfyTimbOJ3z5xlIafGYFoZs%2FJ28zZzmzbWi0c%2BUdFTiYyX8%2BLSMApMbE6sKfvUA400ZwSyBoDBWORoGkziFmSABaNGOKcHZvDfBY1z5qiAC4Ce4yiy%2BjflIjQRN35vO74HWgQlqe2y54YlaNNIAsRYcezkLObORvOmCiO4rcNRApfCaaY93ilt7oyDon4yIQIJdAxyYQycSrvOTvSWA2eOQ8h4%2FSdJQJFsmsuA5lAXJg0OSrg0yjasIhxPdchCNY%2B1gM5O8BZj4vX4PmypzjfK4pyc74tEkhG7klMEyrnISHnFIOAC3g7u05zZ5%2BAxSD4SQ4Jz%2BHPF4b1sc6VUybkrWwXzVOziYxQguqra5TywNC8TtYenewS1mTRRXZte47rdpH9kyMsz62E8Sg%2Fn59%2B2395kgffUUQJEpQlus9Fcaqnz%2FcSvXoiBqO%2FcFv0R8LvjI0fLJmAVRf%2BO3floE789wmKTpmo%2BG9RFnoMcTKguhdNvqu7cfguxubr%2B76NO42DuJ677OT7LE%2BWAK%2F5AqZZIerP6ABDmojTxGxZI%2Bg4%2BwhjOUXWPoX4GFIB%2BxRh1XOU9VdhF7ECbv3APi4o7lVmeqFaXoKyWm5btQ2nuwE4oY9w4ixPCBAD4yesLo3TE4gqHaW5F1GsnPF%2BLz83%2B%2B%2Fq4hOiTsZyjpW5EobzWF6KMdQeINeXIKtlQ%2FlgNzlaqwFAeuOD%2FAqBLOn6Ga14FQ%2BrhwQO1ToJBCJ6BeBKmVrKGmbLh83X3f1fu2rYcjsR10EEisfnus%2B9mIozjL5aM6kR54X9UZ8SBTQJJuK3sAbgRwbnd63YXHA1KyMlUw7%2F5JSDetR9ChGR9rzROw21IdGHkrlc5ZsGyVPpFHJqVjmE3JSo5SxNRNazFHXwXzf5L%2BwRjAE%2BlICQxV6e9YAP7g%2FgV5p2HntBu%2BsoSi3NLltFybEHYOaPLto1hm5uTyzQen2RO2CtV73vLVXIAWVSiFf8tZilDzDjJCv2Ad%2Bet0W3dA8hc9zTfzty4VjNXDhtAxnCgIMpCtsrhaOMAeeMZ5XdSoi8AFrVO%2B3MMUrTvjbcgfEnNrwcwgXCsRV9fU36xBCpy1mhaaPPbhn7CIs6CRx8kBeNoS3nsloaWetOlBNZSXsqvMui228cqppokuMuB0gOHV%2FiX3LQ91uszsqahiKcR0WFlIUQc5oK%2BqpaNCGq%2FumH4TxHMkXbKjMoCDgEavqAwO3WJni9bC3qhgD%2BMj7wRxoVS%2BXSuI3FkPq9QQUWc5ZWVIl6bUZx%2FaYh055fNX3EY507AQEztz0F%2BMUQhfUwPvg%2FEsk95VDUwZRx7SXFkjpVLxm0c1fsf2kKn9SvHbI8VbN%2FHY7wsknYstr1cgjE7x9BPPybh52WeXM7iFmcRqAtvwdC95Jge%2FFn2S2RukMQBBKA%2BRp12GDYhbVYG%2BhQdklafsPeNKWaQhawBEW7OvpQy13psR7zxKQrFFl4ASFO5oUbygVr5ggScq%2F%2BPSKbXsTwoUqPQDwAc7GoGzgH6f9K%2Bud39F%2FhWf3goZuF500Iz%2B4Hz7tZeHhCeE4%2FePhm4ZEJ4S36wSM3Cw8mhLfsBw9uFl44ITz3%2FwbPnxDeqh88%2F2bhBRPCW%2FeDF9wsvCmr7V0%2FeOHNwqMTwrN6bjHozdJ7mZJezz3Gy83SO0xJr%2Bcm43Cz9N7HoSeb9Y%2F6dN%2FZjyOd3b8%3D%3C%2Fdiagram%3E%3C%2Fmxfile%3E).
- **Supporting explanation:** [business process explanation](docs/business_process/business_process_explanation.md).
- **Submission artifacts:** `docs/business_process/`.



## Current Phase II/III implementation files

- `sql/02_install_remaining_objects.sql` — one-run installer for staging, import PL/SQL, reporting, audit trigger and analytical views.
- `sql/05_plsql_features.sql` — staged-row validation, PL/SQL reporting function, explicit-cursor report, exception handling and loss-record audit trigger.
- `sql/06_analytical_views.sql` — reusable production and loss-stage analytical views.
- `sql/07_validation_and_demo.sql` — schema/object checks and demonstration queries.
- `docs/design/data_dictionary.md` — expanded NISR source-to-target crosswalk, including season-specific fields and staging-only fields.
- `docs/phase2_phase3_execution_guide.md` — run order, evidence requirements and FreeSQL CDB privilege limitations.

**Implementation status (2 December 2026):** the student has executed the 16-table core schema and the remaining-object installer in FreeSQL Oracle 26ai. After correcting the `IMPORT_PKG` column name to match `IMPORT_REJECT.REJECT_REASON`, the student verified that `USER_OBJECTS` contains no `INVALID` objects. This confirms compilation, not data import or normalized fact loading. A Python CSV-to-JSON staging loader and staging-verification SQL are included under `scripts/` and `sql/`; they require the student's FreeSQL credentials and have not yet been run. The public repository does not contain raw microdata; preserve original files in restricted storage pending privacy review. Phase III PDB/CDB tasks require an authorized SYSDBA environment and have not been executed on FreeSQL. Genuine screenshots and `docs/design/erd.png` remain evidence items.


## Phase II / III implementation status (4 December 2026)

The project schema and PL/SQL/reporting objects were executed in shared FreeSQL Oracle 26ai. The student reports 18 project tables and no INVALID project objects after correcting the import package to use `IMPORT_REJECT.REJECT_REASON`.

The normalized crop-production importer completed three source batches: Season A 39,330 rows, Season B 35,584 rows, and Season C 1,949 rows. The reported total is 76,863 rows loaded with zero rejected. An analytical query against the loaded database returned 182 rows. Genuine execution screenshots were captured locally for SQL validation, import-batch results, analytical query results, validation results and dashboard output; see `screenshots/README.md` for the evidence checklist. The ERD export is `docs/design/erd.png`.

**Phase III environment note:** the student reports that the lecturer accepted the shared FreeSQL Oracle 26ai account as an alternative to the individual CDB/PDB task. This repository does not claim that a personal PDB was created or that CDB-level ARCHIVELOG, tablespace or EM Express administration was performed. The individual setup scripts remain reference scripts only.

**Data interpretation:** `PRODUCTION_RECORD` is farmer-unit/crop grain and `PLOT_CROP` is plot/crop grain. `UTILIZATION` and `LOSS_RECORD` attach to farmer-crop production records and must not be summed after a one-to-many plot join. Reported loss (`s2q39`) is distinct from loss-cause fields. The data are survey sample observations; unweighted sums are not national estimates.
