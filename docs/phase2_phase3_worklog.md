# Phase II & III Work Log

**Student:** ISHIMWE Kevin (20251SEN015)  
**Group:** B  
**Project:** CropMonitor — Rwanda Crop Production & Post-Harvest Loss Monitoring System

## Phase II: Dataset, normalization and logical design

- Inspected Season A/B/C Crop Production CSV files from the SAS 2024 archive.
- Verified source record counts: Season A 39,330; Season B 35,584; Season C 1,949 (76,863 total).
- Verified exact duplicate rows: zero in the three inspected files.
- Documented missingness and questionnaire skip-logic considerations; missing values must not be silently replaced with zero.
- Added the dataset card, normalization narrative, logical ERD, exported ERD image and source-to-target crosswalk.
- Documented seasonal schema differences and the discrepancy between official questionnaire variable counts and inspected CSV column counts.
- Raw microdata is not committed to the public repository; preserve source files in restricted local storage pending privacy/licence review.

## Phase III / Oracle implementation using shared FreeSQL

The project was implemented and exercised in the shared FreeSQL Oracle 26ai environment. The student reports that the lecturer accepted shared FreeSQL as the alternative to the individual CDB/PDB requirement.

### Database and normalized data load

- Core schema and project PL/SQL/reporting objects were installed in FreeSQL.
- The student verified 18 project tables and checked project object validity; no INVALID project objects were reported after the import-package column correction.
- The normalized crop-production importer completed all three source batches:
  - Season A: 39,330 read, 39,330 loaded, 0 rejected.
  - Season B: 35,584 read, 35,584 loaded, 0 rejected.
  - Season C: 1,949 read, 1,949 loaded, 0 rejected.
  - Total: 76,863 loaded, 0 rejected.
- An analytical query against the loaded database returned 182 rows.
- The student captured local screenshots of SQL validation, import batches, analytical query results, validation results and dashboard output.

### Phase III CDB/PDB scope note

No individual CDB/PDB was created or configured in the shared FreeSQL service. CDB-level tasks such as PDB creation, ARCHIVELOG configuration, CDB tablespaces and EM Express administration require authorized SYSDBA access. They are not claimed as completed. The shared FreeSQL alternative is documented based on the student's report of lecturer acceptance.

## Grain and interpretation safeguards

- `PRODUCTION_RECORD` is farmer-unit/crop grain; `PLOT_CROP` is plot/crop grain.
- `UTILIZATION` and `LOSS_RECORD` attach to farmer-crop production records; avoid summing them after a one-to-many plot join.
- Reported loss (`s2q39`) is not interchangeable with separate loss-cause fields.
- The data are survey sample observations; unweighted sums are not national estimates.
- Missing values, special codes and negative values require questionnaire/codebook interpretation.

## Submission handoff

- Keep genuine screenshots in `screenshots/` and include them in the Git commit.
- Keep `docs/design/erd.png` with the design documentation.
- Update and submit the repository branch `phase2-oracle-load`.
- Raw survey microdata and database credentials/wallet files must not be committed.
