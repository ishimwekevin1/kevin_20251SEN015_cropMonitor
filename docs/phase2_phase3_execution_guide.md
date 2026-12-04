# Phase II & III — execution guide and verified handoff

**Student:** ISHIMWE Kevin | **Student ID:** 20251SEN015 | **Group:** B  
**Project:** Rwanda Crop Production and Post-Harvest Loss Monitoring System  
**Course:** INSY 8311

## Current verified status (4 December 2026)

The student is using the shared FreeSQL Oracle 26ai environment. The student reports that the lecturer accepted this environment as the alternative to the individual CDB/PDB requirement. Accordingly, this submission documents the shared FreeSQL implementation and does not claim that an individual CDB/PDB was created or configured.

### Database implementation and loading

- The core schema and remaining-object installer were executed in FreeSQL.
- The student previously confirmed 18 project tables in the schema.
- The student verified that the project objects compiled without INVALID objects after correcting the import package to use `IMPORT_REJECT.REJECT_REASON`.
- The normalized crop-production importer was executed for all three source CSVs. The student's `IMPORT_BATCH` query returned:
  - Season A: 39,330 rows read and loaded; 0 rejected; COMPLETED.
  - Season B: 35,584 rows read and loaded; 0 rejected; COMPLETED.
  - Season C: 1,949 rows read and loaded; 0 rejected; COMPLETED.
  - Total: 76,863 rows loaded; 0 rejected.
- The student ran an analytical query against the loaded database and obtained 182 result rows.
- The student reports capturing local screenshots for SQL validation, analytical query results, import-batch results, validation results and the dashboard. The ERD export exists at `docs/design/erd.png`.

These results are student-reported from the live FreeSQL session. Keep only genuine screenshots or spooled output from that environment as execution evidence.

## Data model, grain and interpretation safeguards

- `PRODUCTION_RECORD` is at farmer-unit/crop grain; `PLOT_CROP` is at plot/crop grain.
- `UTILIZATION` and `LOSS_RECORD` attach to farmer-crop production records. Do not sum them after a one-to-many plot join.
- Reported loss (`s2q39`) is distinct from the separate loss-cause fields.
- The SAS records are survey sample observations. Unweighted sums are not national estimates.
- Preserve missing values created by questionnaire skip logic; do not silently replace them with zero.
- Do not recode special values or remove negative values without questionnaire/codebook evidence.

## Shared FreeSQL environment and Phase III scope

The lecturer has reportedly accepted shared FreeSQL Oracle 26ai as the alternative to the individual CDB/PDB task. This project therefore records the shared hosted database as its execution environment. It does not claim to have created a PDB, configured CDB-level ARCHIVELOG mode, created CDB-level tablespaces, or enabled EM Express on the shared server. Those operations require authorized CDB/SYSDBA access and must not be attempted on a shared hosted database.

The repository retains the individual CDB/PDB setup scripts as reference implementation material. They are not evidence that those scripts were executed.

## Evidence and submission

The local `screenshots/` folder is intended to contain genuine FreeSQL screenshots for:
- SQL validation/object checks;
- analytical query output from loaded normalized data;
- import-batch row counts and statuses;
- validation output and rejection details;
- dashboard output.

The ERD image is `docs/design/erd.png`. The student should include the lecturer's acceptance in the submission explanation if available, but no CDB/PDB screenshots should be fabricated.

## Remaining submission actions

1. Ensure the local screenshots are included in the Git commit (not just present on the Mac).
2. Review the final checklist and push the documentation/evidence changes to `phase2-oracle-load`.
3. Submit the repository link and any required separate submission form/package according to the lecturer's instructions.
