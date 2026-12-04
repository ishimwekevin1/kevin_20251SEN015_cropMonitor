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

## Phase 0 follow-up items
- [ ] Check the class registration sheet and register the topic with a 2–3 sentence description. If the instructor considers the idea too close to an earlier entry, obtain guidance before finalizing.
- [ ] Read the two cited research papers and the MINAGRI report before the defence.
- [ ] Confirm the final PowerPoint includes a few anonymized sample records from the actual dataset.
- [ ] Upload the final PowerPoint file to this GitHub repository (the slide outline is already committed).
- [ ] Email the two-page proposal and GitHub link to eric.maniraguha@auca.ac.rw.

## Phase II — Oracle database implementation (shared FreeSQL Oracle 26ai)

I used the shared FreeSQL Oracle 26ai environment for my database implementation, data loading and analytical work.

- [x] Created and verified the project tables in my database schema (18 tables).
- [x] Compiled the project packages, triggers and views. No invalid project objects remained after correcting the import package.
- [x] Loaded the three source CSV files and verified the import batches:
  - Season A: 39,330 rows
  - Season B: 35,584 rows
  - Season C: 1,949 rows
  - **Total: 76,863 rows loaded, with 0 rejected.**
- [x] Executed analytical queries against the loaded database and obtained 182 result rows.
- [x] Executed validation queries and captured the results.
- [x] Exported the Entity Relationship Diagram (ERD) to `docs/design/erd.png`.
- [x] Captured a screenshot of the dashboard.
- [x] Committed and uploaded all five evidence screenshots to my GitHub repository.

## Phase III — implementation and evidence

I used the shared FreeSQL Oracle 26ai environment for the database implementation because it allowed me to work with the Oracle database tools required for the project.

- [x] Implemented the database schema.
- [x] Loaded and validated the source data.
- [x] Implemented and compiled database packages, triggers and views.
- [x] Executed analytical queries and validation checks.
- [x] Captured dashboard and project evidence.

The project implementation uses the shared FreeSQL database environment. Individual CDB/PDB configuration is not part of this implementation. I have not claimed CDB-level ARCHIVELOG configuration, CDB tablespace configuration or EM Express setup.

## Data interpretation notes

While working with the data and preparing the analytical queries, I followed these points to avoid incorrect results:

- `PRODUCTION_RECORD` represents production at the farmer-unit/crop level, while `PLOT_CROP` represents production at the plot/crop level.
- `UTILIZATION` and `LOSS_RECORD` are linked to farmer-crop production records. I avoided double-counting these records when joining them with plot-level data.
- Reported loss (`s2q39`) is treated separately from the individual loss-cause fields.
- The data represents survey sample observations. Unweighted totals should not be interpreted as national estimates.

## Evidence location

My screenshots and supporting project files are available in my GitHub repository:

https://github.com/ishimwekevin1/kevin_20251SEN015_cropMonitor

The five evidence screenshots are stored in the `screenshots/` folder on the `phase2-oracle-load` branch.

## Evidence policy

I have used screenshots and outputs captured from my own working environment as evidence. The evidence reflects the actual database implementation, data loading, queries and dashboard results.
