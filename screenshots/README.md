# Submission evidence checklist

**Student:** ISHIMWE Kevin | **ID:** 20251SEN015 | **Group:** B  
**Project:** CropMonitor | **Course:** INSY 8311

Store only genuine screenshots or spooled output from the student's own authorized environment. Do not create illustrative screenshots and present them as execution evidence.

## Phase II / shared FreeSQL Oracle 26ai

- [x] Project tables visible in the student's schema (18 tables were reported).
- [x] Project packages, triggers and views compiled; no INVALID project objects were reported after the import-package correction.
- [x] Import batch results for all three source CSVs: A 39,330; B 35,584; C 1,949; 76,863 total; 0 rejected.
- [x] Analytical query executed against the loaded database (182 result rows reported).
- [x] Validation query executed and local evidence screenshot captured.
- [x] ERD PNG exported to `docs/design/erd.png`.
- [x] Dashboard screenshot captured.
- [ ] Confirm all local screenshots are included in the Git commit and visible in the remote repository.

## Phase III / lecturer-accepted shared FreeSQL alternative

The student reports that the lecturer accepted the shared FreeSQL Oracle 26ai account as an alternative to the individual CDB/PDB requirement. The implementation and evidence in this submission therefore relate to the shared FreeSQL schema.

- [x] Shared FreeSQL Oracle 26ai used for schema implementation, normalized loading and analytical queries.
- [x] Individual CDB/PDB setup is excluded from this shared-hosted-environment submission; no PDB, CDB-level ARCHIVELOG, CDB tablespace or EM Express configuration is claimed.
- [ ] Include the lecturer's acceptance message if it is available or required by the submission instructions.

## Data interpretation safeguards

- `PRODUCTION_RECORD` is farmer-unit/crop grain; `PLOT_CROP` is plot/crop grain.
- `UTILIZATION` and `LOSS_RECORD` attach to farmer-crop production records. Avoid summing these after a one-to-many plot join.
- Reported loss (`s2q39`) is separate from loss-cause fields.
- Survey sample observations and unweighted sums are not national estimates.
