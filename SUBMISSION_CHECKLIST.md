# Phase 0 submission checklist — INSY 8311

## Completed / prepared
- [x] Project topic, problem statement and objectives drafted.
- [x] Public GitHub repository created.
- [x] README includes problem, objectives, dataset, innovation, planned tables, PL/SQL features and references.
- [x] Research log contains eight source entries covering two research papers, an academic dissertation, an existing official statistical system, the primary dataset, a government report, a supplementary dataset and technical documentation.
- [x] NISR SAS 2024 archive inspected: 12 CSVs across Seasons A, B and C.
- [x] Crop_Production row counts recorded: Season A 39,330; Season B 35,584; Season C 1,949; total 76,863.
- [x] Database design and ERD added.
- [x] Oracle DDL, staging design, PL/SQL starter and analytical queries added.
- [x] Two-page proposal DOCX prepared; page count checked as 2.
- [x] Twelve-slide PowerPoint prepared.

## Still required before Phase 0 submission
- [ ] Check the class registration sheet and register the topic with a 2–3 sentence description. If the instructor considers the idea too close to an earlier entry, obtain guidance before finalizing.
- [ ] Student reads the two cited research papers and the MINAGRI report before the defence.
- [ ] Confirm the final PowerPoint includes a few anonymized sample records from the actual dataset.
- [ ] Upload the final PowerPoint file to this GitHub repository (the slide outline is already committed).
- [ ] Email the two-page proposal and GitHub link to eric.maniraguha@auca.ac.rw.
- [ ] Confirm the lecturer's preferred upload/registration procedure and AI-use policy.

## Technical cautions for later project phases
- SQL scripts are starter implementation and have not been tested in Oracle.
- Keep raw CSVs and SAS2024_Data_Dictionary.xlsx as source evidence; check privacy and any item-specific licence before publishing raw records.
- Do not silently map 9999 to NULL or remove negative loss values; confirm questionnaire codes first.
- Utilization and loss records are farmer-crop grain; do not sum repeated values across plot rows.
- Do not claim national weighted estimates until NISR's weighting methodology is confirmed.
- The innovation must connect to the live Oracle database; static mock-ups do not satisfy the final 8-mark innovation criterion.

## Links
- Repository: https://github.com/ishimwekevin1/kevin_20251SEN015_cropMonitor
- Topic registration: https://docs.google.com/spreadsheets/d/1_1qbX-viAAwHAzxWR6G_f31yzB6ks7sV1-HgwAgbdVA/edit?usp=sharing
- NISR collection: https://data.gov.rw/collections/360cab66-ac0e-4aa0-9c5e-43c052d0bf0a
- Lecturer: eric.maniraguha@auca.ac.rw

**Phase 0 deadline shown on the assignment sheet:** 13 November 2026, 2:00 PM.


---

# Phase II–III and live application status (2 December 2026)

## Phase II — sourcing, normalization and logical design
- [x] Dataset card updated with NISR source, period, record meaning, quality counts and privacy cautions.
- [x] Normalization narrative expanded with inspected Season C rows and UNF → 1NF → 2NF → 3NF dependencies.
- [x] Source-to-target data dictionary and grain rules documented.
- [x] Logical ERD source committed.
- [x] Core 16-table schema created in the student's FreeSQL schema.
- [x] Staging, audit, PL/SQL packages and analytical views created; student confirmed no INVALID objects after correcting IMPORT_PKG.
- [x] CSV-to-JSON staging loader and staging verification SQL prepared.
- [ ] Original CSV files retained in restricted `data/raw/` working storage and privacy/anonymisation review completed. Raw CSV bytes are not in the public repository.
- [ ] Stage at least 500 source records and capture genuine batch/count evidence.
- [ ] Implement and execute field-level mapping from staged JSON into normalized 3NF fact tables. The current validator checks payload presence only.
- [ ] Export and commit `docs/design/erd.png`.
- [ ] Execute analytical queries against populated normalized tables and capture actual results.

## Phase III — PDB creation and database configuration
- [x] Numbered PDB/admin/tablespace/archive-log/verification scripts prepared.
- [x] PDB naming and lab password handling aligned with the assignment; no plaintext password is committed.
- [ ] Execute PDB creation, admin grants, tablespaces and EM Express/DBA panel on an authorized personal/lab CDB.
- [ ] Capture genuine PDB, user, tablespace, archive-mode and EM/DBA evidence.
- [ ] Confirm with the lecturer whether the shared FreeSQL environment can be accepted as an alternative. Do not attempt CDB-level changes on the shared server.

## Live application
- [x] Streamlit dashboard source added; it queries Oracle analytical views and uses no mock data.
- [ ] Configure the student's Oracle connection locally and launch the dashboard.
- [ ] Populate normalized tables before expecting production/loss charts to contain observations.

**Evidence policy:** a script or prepared artifact is not proof of execution. Only mark an execution/evidence item complete after the student's actual Oracle environment produces the result.
