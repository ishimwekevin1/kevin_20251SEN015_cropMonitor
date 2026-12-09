# CropMonitor — Phase V: PL/SQL Development

**Student:** ISHIMWE Kevin  
**Student ID:** 20251SEN015  
**Group:** B  
**Course:** INSY 8311 — Database Development with PL/SQL  
**Project:** CropMonitor: Rwanda Crop Production and Post-Harvest Loss Monitoring System  
**Phase:** V — PL/SQL Development

## 1. Implementation Overview

Phase V implements reusable database-side business logic using Oracle PL/SQL. The implementation is organized in the `PKG_CROPMONITOR` package.

The package contains three public procedures, three public functions, and a private helper function.

### Procedures

| Procedure | Purpose | Parameters |
|---|---|---|
| `PR_RECORD_LOSS` | Records or updates a crop loss record. | IN production ID, loss code and quantity; OUT message |
| `PR_REFRESH_BATCH_STATS` | Refreshes import batch statistics using staging records. | IN batch ID; OUT message |
| `PR_REVIEW_PENDING_STAGING` | Reviews pending staging records using an explicit cursor and bulk collection. | IN batch ID; OUT reviewed count and message |

### Functions

| Function | Purpose |
|---|---|
| `FN_TOTAL_HARVEST` | Calculates total harvest for a farm unit. |
| `FN_LOSS_PERCENTAGE` | Calculates reported loss as a percentage of total crop harvest. |
| `FN_BATCH_COMPLETION_PCT` | Calculates the import batch completion percentage. |

A private helper function, `FN_VALID_LOSS_CODE`, validates loss codes within the package body.

## 2. Design Questions

### 2.1 Business problems and database-side logic

- `PR_RECORD_LOSS` provides a consistent way to record crop losses and validate the related production record and loss code.
- `PR_REFRESH_BATCH_STATS` keeps import batch statistics aligned with staging processing results.
- `PR_REVIEW_PENDING_STAGING` reviews pending staging rows efficiently.
- `FN_TOTAL_HARVEST` supports farm-level production analysis.
- `FN_LOSS_PERCENTAGE` supports post-harvest loss monitoring.
- `FN_BATCH_COMPLETION_PCT` supports import monitoring.

These operations are implemented in the database to keep validation close to the data, promote reuse, reduce duplicated application logic, and maintain consistent business rules.

### 2.2 Handling datatype and column-size changes

The package uses `%TYPE` declarations based on table columns. This allows PL/SQL variables and parameters to inherit the associated database column datatypes. It reduces datatype duplication and makes the code easier to maintain when relevant column definitions change.

### 2.3 Handling values that may change

Business values such as crop names, loss codes, seasons, and batch identifiers are obtained from database tables or supplied through parameters. They are not unnecessarily hardcoded in the business routines.

### 2.4 Exception handling

The package uses user-defined application errors with `RAISE_APPLICATION_ERROR`, predefined Oracle exceptions where applicable, and `WHEN OTHERS` handlers for unexpected errors.

Examples of application errors demonstrated during testing:

- `ORA-20001`: Loss quantity must be greater than zero.
- `ORA-20002`: Production record does not exist.
- `ORA-20007`: Farm unit does not exist.
- `ORA-20009`: Import batch does not exist.

The routines return understandable messages to help identify invalid inputs and failed operations.

### 2.5 Transaction management

The package does not issue automatic commits inside its business procedures. Transaction control remains with the calling application or script.

This allows a caller to use `COMMIT`, `ROLLBACK`, and `SAVEPOINT` according to the wider business transaction. The test script uses a savepoint and rolls back its test changes to preserve existing project data.

### 2.6 Window-function analytics and business decisions

The analytics script contains five window-function queries:

1. `RANK` — ranks districts by total crop harvest, helping identify high- and low-production districts.
2. `DENSE_RANK` — ranks crops within districts, helping compare crop performance.
3. `LAG` — compares a district's harvest with the preceding district in the ordered result.
4. Running `SUM` — calculates cumulative harvest, supporting cumulative production analysis.
5. `LEAD` — compares a crop with the next crop in its district.

These results can support production comparisons, prioritization of agricultural support, and further investigation of crop performance.

The reported-loss percentage uses `UTILIZATION_REPORTED_LOSS_KG`; it should not be confused with loss-cause records in `LOSS_RECORD`.

### 2.7 Compilation evidence

The package specification and package body compiled successfully in the Oracle FreeSQL 26ai environment.

The execution output reported:

- Package `PKG_CROPMONITOR` compiled — no errors.
- Package Body `PKG_CROPMONITOR` compiled — no errors.

### 2.8 Naming conventions

The following naming conventions are used:

| Object | Convention | Example |
|---|---|---|
| Procedures | `PR_` prefix | `PR_RECORD_LOSS` |
| Functions | `FN_` prefix | `FN_TOTAL_HARVEST` |
| Packages | `PKG_` prefix | `PKG_CROPMONITOR` |
| Cursors | Descriptive cursor names | Pending staging cursor |
| Exceptions | Descriptive names ending in `_EX` where declared | Application-specific exception |
| Parameters | `P_` prefix | `P_BATCH_ID` |
| Local variables | `V_` prefix | `V_BATCH_ID` |

The conventions improve readability, consistency, and maintainability.

## 3. Cursor and Bulk Processing

`PR_REVIEW_PENDING_STAGING` uses an explicit cursor to process pending staging records. It uses `BULK COLLECT` with a limit of 100 records per fetch.

Bulk collection reduces repeated PL/SQL-to-SQL context switching compared with fetching each row individually. This is useful when processing larger staging datasets.

The routine reviews staging records and reports the number reviewed; it does not insert them into production tables.

## 4. Testing and Results

The test script is located at:

`tests/03_phase5_tests.sql`

The tests were executed against the Oracle FreeSQL 26ai shared environment.

| Test | Expected result | Actual result | Status |
|---|---|---|---|
| Record valid crop loss | Valid loss accepted | Crop loss recorded successfully | PASS |
| Record zero quantity | Reject invalid quantity | ORA-20001 returned | PASS |
| Record loss for invalid production ID | Reject unknown production | ORA-20002 returned | PASS |
| Calculate farm-unit harvest | Numeric harvest result | 46,543 | PASS |
| Calculate reported loss percentage | Numeric percentage or NULL | 0 | PASS |
| Calculate batch completion | Numeric percentage | 0 | PASS |
| Refresh batch statistics | Refresh successfully | Refreshed successfully | PASS |
| Review pending staging | Review pending records | 700 rows reviewed | PASS |
| Invalid farm-unit lookup | Reject invalid ID | ORA-20007 returned | PASS |
| Invalid batch lookup | Reject invalid ID | ORA-20009 returned | PASS |

**Overall test result: 10 of 10 tests passed.**

The test output confirmed:

`Rollback executed. Test DML changes were undone.`

The test script completed successfully.

## 5. Edge Cases and Transaction Safety

The tests include invalid quantities, nonexistent production records, nonexistent farm units, and nonexistent import batches.

The valid loss-record test and batch-statistics refresh test were performed within a savepoint-controlled test transaction. The script rolled back its test changes at the end.

No commit was issued by the test script.

## 6. Database Environment

Phase V was implemented using Oracle FreeSQL 26ai shared online database.

- Host: `db.freesql.com`
- Port: `2484` (TCPS)
- Service: `26ai_un3c1`
- Tablespace: `USERS`

This is a shared database environment. A personal CDB/PDB name is not exposed to the project schema, so the evidence identifies the actual shared service and schema environment rather than claiming a personal PDB.

## 7. Phase V Deliverables

- `plsql/packages/01_cropmonitor_pkg.sql`
- `plsql/analytics/02_window_analytics.sql`
- `tests/03_phase5_tests.sql`
- `plsql/README.md`

Evidence screenshots are stored in the `screenshots/` directory.

## 8. Conclusion

Phase V implements reusable PL/SQL procedures and functions, package-level organization, private validation logic, explicit cursor processing with bulk collection, and analytical SQL window functions.

The package compiled successfully, the five analytics queries executed, and all ten recorded package tests passed. Transaction rollback was demonstrated to protect existing data during testing.
