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
- [x] Stage and load 5,109 source records through three import batches into the normalized Oracle model; the completed Phase II load recorded zero rejected rows and passed the recorded validation checks (PR #10, merged 2 December 2026).
- [x] Implement and execute field-level mapping from staged JSON into normalized 3NF fact tables; the Oracle load implementation is on `main`.
- [ ] Capture fresh, clearly labelled screenshots/query output from the student's FreeSQL session showing the 5,109-row load, three batches and zero rejects.
- [ ] Export and commit `docs/design/erd.png`.
- [ ] Execute the analytical query set against the populated normalized tables and save actual result evidence. The query script is committed; screenshots/result exports still need to be collected.

## Phase III — PDB creation and database configuration
- [x] Numbered PDB/admin/tablespace/archive-log/verification scripts prepared.
- [x] PDB naming and lab password handling aligned with the assignment; no plaintext password is committed.
- [ ] PDB creation, PDB admin grants, tablespaces, archive-mode verification and EM Express/DBA panel remain unexecuted: the student has confirmed no access to a university/lab CDB, and FreeSQL does not provide the required CDB/SYSDBA privileges.
- [ ] Ask the lecturer for an approved alternative: temporary access to an authorized CDB, a supervised lab session, or permission to submit the prepared scripts plus documented FreeSQL privilege limitation.
- [ ] If access is granted, execute the scripts on that authorized CDB and capture genuine PDB, user, tablespace, archive-mode and EM/DBA evidence. Do not run CDB-level commands against shared FreeSQL.

## Live application
- [x] Streamlit dashboard source added; it queries Oracle analytical views and uses no mock data.
- [ ] Configure the student's Oracle connection locally and launch the dashboard.
- [x] Normalized tables populated by the verified 5,109-row Phase II load.
- [ ] Configure the student's Oracle connection locally, launch the dashboard and capture screenshots of live charts.

**Evidence policy:** the 5,109-row/three-batch/zero-reject Phase II load is recorded as completed in the merged PR #10 work. Retain fresh database output/screenshots for submission. A prepared Phase III script is not proof of execution; do not mark PDB/tablespace/archive/EM tasks complete until an authorized CDB produces the result.
