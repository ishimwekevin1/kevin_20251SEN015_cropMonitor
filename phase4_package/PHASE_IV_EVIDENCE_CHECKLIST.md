# PHASE IV — SUBMISSION EVIDENCE CHECKLIST

**Student:** ISHIMWE Kevin  
**Student ID:** 20251SEN015  
**Group:** B  
**Project:** CropMonitor

## A. Database Design and Structure
- [ ] Final crow's-foot ERD showing PK, FK, UQ, CK and relationship optionality
- [ ] Final table and constraint structure evidence
- [ ] Constraint-renaming procedure execution evidence

## B. Data Staging and Cleaning
- [ ] Python staging uploader source file
- [ ] Evidence of 700 successfully staged Season A records
- [ ] Evidence of FreeSQL storage quota limitation
- [ ] `06_clean.sql` execution output

## C. Data Loading and Validation
- [ ] `07_load_tables.sql` execution output
- [ ] Evidence showing 4,791 existing production records
- [ ] Evidence showing 700 staged records
- [ ] Evidence showing zero empty payload records
- [ ] Evidence showing 700 PENDING staging records
- [ ] `10_staging_validation.sql` execution output

## D. Database Testing
- [ ] `09_cascade_tests.sql`
- [ ] Cascade and referential-integrity test execution evidence

## E. Documentation and Source Files
- [ ] `PHASE_IV_IMPLEMENTATION_REPORT.md`
- [ ] `PHASE_IV_EVIDENCE_CHECKLIST.md`
- [ ] Phase IV DDL, DML and test scripts

## F. Environment Limitation
- [x] Documented 10 MB FreeSQL USERS quota
- [x] Documented 700 committed staging records
- [x] Documented that production loading was deferred
- [x] Preserved existing production records

**Important:** Only mark evidence items complete when the corresponding genuine screenshot or file is available.
