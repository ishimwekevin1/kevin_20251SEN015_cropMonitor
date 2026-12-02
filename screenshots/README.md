# Submission evidence checklist

**Student:** ISHIMWE Kevin | **ID:** 20251SEN015 | **Group:** B  
**Project:** CropMonitor | **Course:** INSY 8311

Store only genuine screenshots or spooled output from the student's own authorized environment here. Do not create illustrative screenshots and present them as execution evidence.

## Phase II / FreeSQL
- [ ] 16 core tables visible in USER_TABLES.
- [ ] All project packages, triggers and views valid (USER_OBJECTS).
- [ ] Import batch and staging row counts for each source CSV.
- [ ] Validation output with accepted/rejected counts and sample rejection reasons.
- [ ] Analytical query outputs using loaded normalized data (not merely staged JSON).
- [ ] ERD PNG exported to docs/design/erd.png.

## Phase III / authorized CDB-PDB environment
- [ ] PDB name and OPEN_MODE from V$PDBS.
- [ ] KEVIN_ADMIN connected to the named PDB.
- [ ] Data, index and temporary tablespace sizes and autoextend settings.
- [ ] KEVIN_ADMIN default and temporary tablespaces and quotas.
- [ ] ARCHIVELOG mode from V$DATABASE, with CDB-level explanation.
- [ ] EM Express HTTPS port 5515 or approved SQL Developer DBA panel.
- [ ] Screenshots show PDB, username and date/time where possible.

Phase III screenshots cannot be produced from the shared FreeSQL schema unless an instructor-authorized CDB/PDB environment is provided.
