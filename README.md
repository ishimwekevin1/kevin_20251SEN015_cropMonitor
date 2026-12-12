# CropMonitor — Rwanda Crop Production and Post-Harvest Loss Monitoring System

**Student:** ISHIMWE Kevin · **ID:** 20251SEN015 · **Group:** B  
**Course:** INSY 8311 — Database Development with PL/SQL  
**Instructor:** Eric Maniraguha

CropMonitor is an Oracle-based database and live dashboard for exploring Rwanda Seasonal Agricultural Survey (SAS) 2024 crop production, utilization and reported post-harvest loss data.

## Project status

<badge>Phases 0–VII completed</badge>

The complete submission is on the `main` branch. The development branch `phase2-oracle-load` contains the same final project history. Older development snapshots are preserved under `archive/*` branches.

| Phase | Work delivered | Main repository locations |
|---|---|---|
| 0 — Proposal and research | Problem definition, scope, research, dataset review and submission planning | `docs/proposal/`, `docs/research/`, `SUBMISSION_CHECKLIST.md` |
| I — Business process modelling | Survey import, validation, storage and reporting process model | `docs/business_process/` |
| II — Database development | Relational schema, staging, import logic, analytical SQL and validation | `sql/`, `scripts/`, `docs/design/` |
| III — Oracle environment and implementation | Oracle setup/reference scripts, database implementation and documented environment constraints | `database/setup/`, `docs/phase2_phase3_execution_guide.md` |
| IV — Constraints and data integrity | Constraints, indexes, views, staging/load review, join/grouping/subquery exercises and evidence | `phase4_package/` |
| V — PL/SQL programming | CropMonitor package, window analytics and package tests | `plsql/packages/`, `plsql/analytics/`, `tests/03_phase5_tests.sql` |
| VI — Advanced PL/SQL, auditing and security | Date/business-rule triggers, audit logger, guard package, restriction and injection tests, audit report | `plsql/triggers/`, `plsql/queries/`, `plsql/trace/`, `docs/phase6_report.pdf` |
| VII — Innovation and presentation | Live Streamlit dashboard, innovation documentation, pipeline diagram and final presentation | `dashboard/`, `innovation/`, `docs/pipeline/`, `docs/presentation/` |

## Dataset

Source: National Institute of Statistics of Rwanda (NISR), *Rwanda Seasonal Agricultural Survey 2024*.

- [NISR dataset collection](https://data.gov.rw/collections/360cab66-ac0e-4aa0-9c5e-43c052d0bf0a)
- [Crop Production dataset](https://data.gov.rw/datasets/f1fe0aa2-fbb5-4945-a4d7-796cd3703d00)
- [NISR terms of use](https://www.statistics.gov.rw/terms-use)

The inspected Crop Production source files contain 39,330 Season A, 35,584 Season B and 1,949 Season C rows (76,863 total). These are survey sample records, not census observations; unweighted sample sums must not be represented as national estimates. The public repository does not include raw microdata.

## Database design and interpretation

The schema separates reference entities from farmer-crop and plot-crop facts. `PRODUCTION_RECORD` represents farmer-unit/crop grain, while `PLOT_CROP` represents plot/crop grain. `UTILIZATION` and `LOSS_RECORD` attach to farmer-crop production records; joining them directly to multiple plots can multiply values. The reported-loss measure `s2q39` is distinct from loss-cause fields.

- [Data dictionary](docs/design/data_dictionary.md)
- [ERD image](docs/design/erd.png)
- [Data pipeline diagram](docs/pipeline/data_pipeline.png)

## Run and review order

Use the project scripts in this order when setting up a fresh, authorized Oracle environment:

1. Review the schema and source-to-target mapping in `docs/design/data_dictionary.md`.
2. Configure Oracle connection details privately using environment variables; never commit passwords or credentials.
3. Review and execute the base schema scripts under `sql/` in the documented order.
4. Run the staging/import scripts and verify the batch results before analytical reporting.
5. Execute the Phase IV scripts under `phase4_package/database/` for constraints, indexes, views and integrity tests as appropriate to the target schema.
6. Compile and test Phase V PL/SQL from `plsql/packages/`, `plsql/analytics/` and `tests/`.
7. Review Phase VI trigger, audit, security and test scripts under `plsql/triggers/`, `plsql/queries/` and `plsql/trace/`.
8. Configure the dashboard environment and run the Streamlit app as described in [dashboard README](dashboard/README.md).

Do not blindly rerun create/load scripts against a populated schema. Review each script and its comments first. Some environment-administration scripts require privileges that are not available in a shared student database.

## Live dashboard and innovation

The Streamlit application in `dashboard/app.py` connects to Oracle and reads the analytical views `VW_CROP_PRODUCTION_SUMMARY` and `VW_LOSS_STAGE_SUMMARY`; it is not a hard-coded or mock-data dashboard. Setup instructions and required environment variables are in [dashboard/README.md](dashboard/README.md). The innovation evidence is in [innovation/README.md](innovation/README.md).

## Evidence and presentation

- Phase IV evidence and implementation notes: `phase4_package/PHASE_IV_EVIDENCE_CHECKLIST.md` and `phase4_package/PHASE_IV_IMPLEMENTATION_REPORT.md`
- Phase V test evidence: `screenshots/10_phase5_package_compilation.png`, `screenshots/11_phase5_test_results.png`
- Phase VI evidence: `screenshots/12_phase6_tables_created.png` through `screenshots/23_phase6_final_audit_summary.png`
- Phase VII dashboard evidence: `innovation/screenshots/`
- [Final presentation](docs/presentation/GroupB_20251SEN015_Kevin_CropMonitor_presentation.pptx)
- [Screenshot index](screenshots/README.md)

## Known limitations and integrity notes

The shared FreeSQL Oracle environment has storage and privilege limits. Phase IV's additional Season A staging work was constrained by the shared tablespace quota; the repository documents the resulting review/deferred-load decision rather than claiming an unverified full reload. Phase VI SQL Trace/TKPROF and certain administrative tasks were unavailable under the granted privileges; see the report and screenshots. These limitations are disclosed in the project evidence. Survey sample values are descriptive and are not national estimates.

## Repository map

```text
database/       Oracle environment/setup reference scripts
docs/           proposal, research, design, process, reports, pipeline, presentation
dashboard/      live Streamlit dashboard and setup instructions
innovation/     Phase VII innovation documentation and screenshots
phase4_package/ Phase IV database package, queries and evidence
plsql/          Phase V and VI PL/SQL packages, triggers, analytics and tests
scripts/        Python data staging/import utilities
screenshots/    Phase II–VI execution evidence
sql/            core schema, import, validation and analytical SQL
tests/          PL/SQL tests
```

## Selected references

- Austin, K. G., et al. (2020). Impacts of climate change on the potential productivity of eleven staple crops in Rwanda. *Sustainability, 12*(10), 4116. https://doi.org/10.3390/su12104116
- Ntabakirabose, G., et al. (2021). Analysis of the factors influencing maize postharvest losses and effect of agricultural inputs supply on productivity in Rwanda: A case of Gatsibo and Nyagatare. *American Journal of Management Science and Engineering, 6*(6), 203–212. https://doi.org/10.11648/j.ajmse.20210606.14
- Ministry of Agriculture and Animal Resources. (2025). *Annual report 2023–2024*. https://www.minagri.gov.rw/fileadmin/user_upload/Minagri/Publications/Annual_Reports/MINAGRI_Annual_Report_for_2023-24_FY__FINAL.pdf
- National Institute of Statistics of Rwanda. (2024). *Rwanda Seasonal Agricultural Survey 2024* [Dataset]. https://data.gov.rw/collections/360cab66-ac0e-4aa0-9c5e-43c052d0bf0a
- Oracle. (2021). *Oracle Database 21c: Coding PL/SQL subprograms and packages*. https://docs.oracle.com/en/database/oracle/oracle-database/21/adfns/coding-subprograms-and-packages.html
