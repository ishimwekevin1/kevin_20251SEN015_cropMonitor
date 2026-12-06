# Data Dictionary — CropMonitor (Phase IV)

**Student:** ISHIMWE Kevin (20251SEN015) · **Group:** B · **Course:** INSY 8311

I use the shared Oracle FreeSQL 26ai database (service `26ai_un3c1`). My 18 project tables are stored in the only tablespace my user can see, `USERS`; I did not create my own PDB or tablespaces, so I do not claim any. (The tables `DEPARTMENTS`, `EMPLOYEES` and `KE_ASSIGNMENT_TEST` in the same schema belong to earlier class exercises and are not part of CropMonitor.)

## Data interpretation rules I keep in all work

1. `PRODUCTION_RECORD` is at farmer-unit/crop grain; `PLOT_CROP` is at plot/crop grain.
2. `UTILIZATION` and `LOSS_RECORD` attach to farmer-crop production records, so I never sum them after a one-to-many plot join.
3. The reported loss (`utilization_reported_loss_kg`, s2q39) is not interchangeable with the loss-cause quantities in `LOSS_RECORD`.
4. The data are survey sample observations; unweighted sums are sample values, not national estimates.

## Many-to-many relationships and their junction tables

| Many-to-many | Junction table |
|---|---|
| PLOT ↔ CROP | PLOT_CROP |
| FARM_UNIT ↔ CROP | PRODUCTION_RECORD |
| PRODUCTION_RECORD ↔ USE_TYPE | UTILIZATION |
| PRODUCTION_RECORD ↔ LOSS_TYPE | LOSS_RECORD |

## Tables

### 1. CROP_CATEGORY

**Purpose:** Stores the crop groups used to classify crops.

**Normalization:** 3NF. category_name depends only on category_id. Keeping it in its own table, instead of repeating the name on every CROP row, removes a transitive dependency.

**Keys:** Surrogate numeric key category_id (small, stable FK target). category_name is UNIQUE because it is the natural identifier.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| category_id | NUMBER | No | PK | Surrogate key identifying one crop category. |
| category_name | VARCHAR2(100) | No | UQ CROP_CATEGORY_CATEGORY_NAME; NOT NULL | Category label; mandatory and unique so a group is stored once. |

### 2. CROP

**Purpose:** Master list of crops grown by the surveyed farmers.

**Normalization:** 3NF. crop_name and category_id depend only on crop_id; category details stay in CROP_CATEGORY.

**Keys:** Surrogate crop_id. crop_name is UNIQUE so one crop cannot exist twice under different ids.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| crop_id | NUMBER | No | PK | Surrogate key identifying one crop. |
| crop_name | VARCHAR2(150) | No | UQ CROP_CROP_NAME; NOT NULL | Crop name as in the survey; mandatory and unique. |
| category_id | NUMBER | Yes | FK → CROP_CATEGORY (SET NULL) | Optional link to the crop category; nullable so a crop can be kept if its category is retired (SET NULL). |

### 3. FARM_TYPE

**Purpose:** Lookup of the farm-type values found in the survey.

**Normalization:** 3NF. Separate table so each type text is stored once instead of repeated on every farm unit (repeating values removed).

**Keys:** Surrogate farm_type_id. source_value is UNIQUE because it is the natural identifier from the source.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| farm_type_id | NUMBER | No | PK | Surrogate key identifying one farm type. |
| source_value | VARCHAR2(100) | No | UQ FARM_TYPE_SOURCE_VALUE; NOT NULL | Farm-type text exactly as it appears in the source; unique. |

### 4. STRATUM

**Purpose:** Lookup of the sampling strata used by the survey.

**Normalization:** 3NF. Stratum name stored once and referenced by FARM_UNIT.

**Keys:** Surrogate stratum_id. stratum_name is UNIQUE (natural identifier).

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| stratum_id | NUMBER | No | PK | Surrogate key identifying one stratum. |
| stratum_name | VARCHAR2(150) | No | UQ STRATUM_STRATUM_NAME; NOT NULL | Stratum name from the survey; unique. |

### 5. GEOGRAPHIC_AREA

**Purpose:** Province and district where a farm unit is located.

**Normalization:** 3NF with one deliberate trade-off: in reality a district implies its province, but the survey supplies them together, so I keep one row per (province, district) pair as the area identity instead of adding a PROVINCE table.

**Keys:** Surrogate area_id. The pair (province, district) is UNIQUE so an area is never duplicated.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| area_id | NUMBER | No | PK | Surrogate key identifying one province/district area. |
| province | VARCHAR2(100) | No | UQ with district; NOT NULL | Province name; mandatory because every farm unit is located. |
| district | VARCHAR2(100) | No | UQ with province; NOT NULL | District name; with province forms the unique area identity. |

### 6. SEASON

**Purpose:** One agricultural season (A, B or C) of an agricultural year, tied to one source file.

**Normalization:** 3NF. Season facts are stored once and referenced by FARM_UNIT instead of repeated on each farm row.

**Keys:** Surrogate season_id. (season_code, agricultural_year) is UNIQUE because one season occurs once per year.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| season_id | NUMBER | No | PK | Surrogate key identifying one season. |
| season_code | CHAR(1) | No | UQ with agricultural_year; CK: IN A,B,C; NOT NULL | Season letter A, B or C as in the survey files; restricted by a CHECK. |
| agricultural_year | VARCHAR2(20) | No | UQ with season_code; NOT NULL | Agricultural year label the season belongs to. |
| source_filename | VARCHAR2(255) | Yes | — | Source file the season came from, for traceability; optional. |

### 7. FARM_UNIT

**Purpose:** One surveyed farmer unit in one season: where it is, its stratum and farm type, and the farmer gender and age.

**Normalization:** 3NF. Attributes depend only on farm_unit_id; season, area, stratum and farm type were moved to their own tables to remove transitive dependencies and repeated text.

**Keys:** Surrogate farm_unit_id. Natural key (season_id, segment_id, farmer_source_id) is UNIQUE because the same farmer can appear in different seasons and the source has no single id.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| farm_unit_id | NUMBER | No | PK | Surrogate key identifying one farmer unit in one season. |
| season_id | NUMBER | No | FK → SEASON (NO ACTION); UQ with segment_id, farmer_source_id; NOT NULL | Season of the observation; mandatory. |
| segment_id | VARCHAR2(100) | No | UQ with season_id, farmer_source_id; NOT NULL | Survey segment identifier from the source; part of the natural key. |
| farmer_source_id | VARCHAR2(100) | No | UQ with season_id, segment_id; NOT NULL | Farmer identifier from the source; part of the natural key. |
| area_id | NUMBER | No | FK → GEOGRAPHIC_AREA (NO ACTION); NOT NULL | Province/district where the unit is located; mandatory. |
| stratum_id | NUMBER | Yes | FK → STRATUM (SET NULL) | Sampling stratum; optional because it may be missing in the source. |
| farm_type_id | NUMBER | Yes | FK → FARM_TYPE (SET NULL) | Farm type; optional because it may be missing in the source. |
| gender | VARCHAR2(30) | Yes | — | Farmer gender as recorded; optional. |
| age_years | NUMBER(3,0) | Yes | CK: age 0-120 | Farmer age; CHECK keeps it between 0 and 120. |

### 8. PLOT

**Purpose:** A plot of land belonging to a farm unit.

**Normalization:** 3NF. Plot attributes depend only on plot_id; farm-unit data is not repeated.

**Keys:** Surrogate plot_id. (farm_unit_id, plot_number) is UNIQUE so a plot number occurs once per farm unit.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| plot_id | NUMBER | No | PK | Surrogate key identifying one plot. |
| farm_unit_id | NUMBER | No | FK → FARM_UNIT (CASCADE); UQ with plot_number; NOT NULL | Owning farm unit; mandatory because a plot cannot exist without it (CASCADE). |
| plot_number | VARCHAR2(50) | No | UQ with farm_unit_id; NOT NULL | Plot number within the farm unit. |
| plot_area_m2 | NUMBER(18,3) | Yes | CK: non-negative | Plot area in square metres; cannot be negative. |
| plot_weight | NUMBER(18,8) | Yes | CK: non-negative | Plot weight value taken from the survey data; cannot be negative. |

### 9. PLOT_CROP

**Purpose:** Junction table resolving the many-to-many between PLOT and CROP; stores harvest per plot and crop (plot/crop grain).

**Normalization:** 3NF. plot_harvest_kg depends on the whole (plot, crop) pair, so it belongs in neither PLOT nor CROP.

**Keys:** Surrogate plot_crop_id for simple references; (plot_id, crop_id) is UNIQUE to stop duplicate pairs.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| plot_crop_id | NUMBER | No | PK | Surrogate key identifying one plot/crop row. |
| plot_id | NUMBER | No | FK → PLOT (CASCADE); UQ with crop_id; NOT NULL | Plot where the crop was grown; mandatory. |
| crop_id | NUMBER | No | FK → CROP (NO ACTION); UQ with plot_id; NOT NULL | Crop grown on the plot; mandatory. |
| plot_harvest_kg | NUMBER(20,3) | Yes | CK: non-negative | Harvest in kg for this plot and crop; cannot be negative. |

### 10. PRODUCTION_RECORD

**Purpose:** Junction between FARM_UNIT and CROP: total harvest and reported loss for a farmer-unit/crop (farmer-crop grain).

**Normalization:** 3NF. Both measures depend on the whole (farm_unit, crop) pair.

**Keys:** Surrogate production_id because UTILIZATION and LOSS_RECORD reference it. (farm_unit_id, crop_id) is UNIQUE.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| production_id | NUMBER | No | PK | Surrogate key identifying one farmer-unit/crop production record. |
| farm_unit_id | NUMBER | No | FK → FARM_UNIT (NO ACTION); UQ with crop_id; NOT NULL | Farm unit that produced the crop; mandatory. |
| crop_id | NUMBER | No | FK → CROP (NO ACTION); UQ with farm_unit_id; NOT NULL | Crop produced; mandatory. |
| total_crop_harvest_kg | NUMBER(20,3) | Yes | CK: non-negative | Total harvest in kg for the farmer-unit/crop; cannot be negative. |
| utilization_reported_loss_kg | NUMBER(20,3) | Yes | — | Reported loss (s2q39) in kg. It is not the same as the loss-cause quantities in LOSS_RECORD. |
| source_row_key | VARCHAR2(200) | Yes | — | Key of the source row, for traceability back to the staging data. |

### 11. USE_TYPE

**Purpose:** Lookup of the ways harvested crop is used (utilization categories).

**Normalization:** 3NF. Label stored once per code.

**Keys:** Natural primary key use_code: a short stable code from the survey, so no extra surrogate is needed.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| use_code | VARCHAR2(30) | No | PK | Natural key code of the utilization type. |
| use_label | VARCHAR2(120) | No | NOT NULL | Readable label of the use; mandatory. |
| source_question | VARCHAR2(30) | Yes | — | Survey question the use comes from; optional. |

### 12. UTILIZATION

**Purpose:** Junction between PRODUCTION_RECORD and USE_TYPE: kg of a farmer-crop harvest used for each purpose.

**Normalization:** 3NF. Removes the repeating group of one column per use; quantity depends on the whole (production, use) pair.

**Keys:** Composite natural PK (production_id, use_code): one quantity per record per use.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| production_id | NUMBER | No | PK (composite); FK → PRODUCTION_RECORD (CASCADE) | Production record the quantity belongs to (CASCADE). |
| use_code | VARCHAR2(30) | No | PK (composite); FK → USE_TYPE (NO ACTION) | Type of use. |
| quantity_kg | NUMBER(20,3) | Yes | CK: non-negative | Quantity in kg; cannot be negative. |

### 13. LOSS_TYPE

**Purpose:** Lookup of loss causes and the stage (before or after harvest) they belong to.

**Normalization:** 3NF. Label, question and stage depend only on loss_code.

**Keys:** Natural primary key loss_code (short stable code from the survey).

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| loss_code | VARCHAR2(30) | No | PK | Natural key code of the loss cause. |
| loss_label | VARCHAR2(120) | No | NOT NULL | Readable label of the loss cause. |
| source_question | VARCHAR2(30) | No | NOT NULL | Survey question the cause comes from; mandatory for traceability. |
| loss_stage | VARCHAR2(12) | No | CK: PRE or POST; NOT NULL | PRE or POST harvest; restricted by a CHECK. |

### 14. LOSS_RECORD

**Purpose:** Junction between PRODUCTION_RECORD and LOSS_TYPE: kg lost per cause for a farmer-crop record.

**Normalization:** 3NF. Removes the repeating group of one column per cause; quantity depends on the whole (production, cause) pair.

**Keys:** Composite natural PK (production_id, loss_code): one quantity per record per cause.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| production_id | NUMBER | No | PK (composite); FK → PRODUCTION_RECORD (CASCADE) | Production record the loss belongs to (CASCADE). |
| loss_code | VARCHAR2(30) | No | PK (composite); FK → LOSS_TYPE (NO ACTION) | Cause of the loss. |
| quantity_kg | NUMBER(20,3) | Yes | CK: non-negative | Loss quantity in kg for this cause; cannot be negative. |

### 15. LOSS_RECORD_AUDIT

**Purpose:** Audit trail of changes made to LOSS_RECORD (written by a trigger).

**Normalization:** 3NF. One row per change event; it stores copies of values on purpose.

**Keys:** Surrogate audit_id. No foreign keys on purpose: audit rows must survive deletion of the rows they describe.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| audit_id | NUMBER | No | PK | Surrogate key of the audit event. |
| production_id | NUMBER | Yes | — | Production id of the changed loss row (copy, not FK). |
| loss_code | VARCHAR2(30) | Yes | — | Loss code of the changed row (copy, not FK). |
| action_type | VARCHAR2(10) | No | NOT NULL | Kind of change (insert, update, delete). |
| old_quantity_kg | NUMBER(20,3) | Yes | — | Quantity before the change; empty for inserts. |
| new_quantity_kg | NUMBER(20,3) | Yes | — | Quantity after the change; empty for deletes. |
| changed_at | TIMESTAMP(6) | No | DEFAULT SYSTIMESTAMP; NOT NULL | When the change happened; defaults to the current time. |
| changed_by | VARCHAR2(128) | No | DEFAULT USER; NOT NULL | Database user who made the change; defaults to the current user. |

### 16. IMPORT_BATCH

**Purpose:** One import run of one source file, with its row counts and status.

**Normalization:** 3NF. Batch facts depend only on batch_id.

**Keys:** Surrogate batch_id; one row per run, so no natural unique key is needed.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| batch_id | NUMBER | No | PK | Surrogate key of the import run. |
| source_filename | VARCHAR2(255) | No | NOT NULL | File that was imported. |
| season_code | CHAR(1) | Yes | CK: IN A,B,C | Season of the file (A, B or C); restricted by a CHECK. |
| started_at | TIMESTAMP(6) | No | CK: end after start; DEFAULT SYSTIMESTAMP; NOT NULL | Start time of the run; defaults to the current time. |
| completed_at | TIMESTAMP(6) | Yes | CK: end after start | End time; empty while running; CHECK keeps it after started_at. |
| rows_read | NUMBER | No | CK: counts non-negative; DEFAULT 0; NOT NULL | Rows read from the file; defaults to 0, cannot be negative. |
| rows_loaded | NUMBER | No | CK: counts non-negative; DEFAULT 0; NOT NULL | Rows loaded into the tables; defaults to 0, cannot be negative. |
| rows_rejected | NUMBER | No | CK: counts non-negative; DEFAULT 0; NOT NULL | Rows rejected; defaults to 0, cannot be negative. |
| batch_status | VARCHAR2(20) | Yes | DEFAULT 'STARTED' | Status of the run; defaults to STARTED. |

### 17. IMPORT_REJECT

**Purpose:** Rows rejected during an import, with the reason.

**Normalization:** 3NF. Each reject depends only on reject_id.

**Keys:** Surrogate reject_id.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| reject_id | NUMBER | No | PK | Surrogate key of the rejected row. |
| batch_id | NUMBER | No | FK → IMPORT_BATCH (CASCADE); NOT NULL | Import run the rejection belongs to (CASCADE). |
| source_row_number | NUMBER | Yes | — | Row number in the source file; optional. |
| reject_reason | VARCHAR2(1000) | No | NOT NULL | Why the row was rejected; mandatory. |
| raw_payload | CLOB | Yes | — | The raw rejected row, kept as text. |
| rejected_at | TIMESTAMP(6) | No | DEFAULT SYSTIMESTAMP; NOT NULL | When it was rejected; defaults to the current time. |

### 18. STG_CROP_PRODUCTION

**Purpose:** Staging table: every raw source CSV row is stored as text in RAW_PAYLOAD before cleaning and loading.

**Normalization:** Staging is intentionally not normalised: it keeps the data exactly as received, so no row can be rejected. 3NF applies to the target tables.

**Keys:** Surrogate staging_id. (batch_id, source_row_number) is UNIQUE so a source row is staged once per batch.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| staging_id | NUMBER | No | PK | Surrogate key of the staged row. |
| batch_id | NUMBER | No | FK → IMPORT_BATCH (NO ACTION); UQ with source_row_number; NOT NULL | Import run that staged the row. |
| season_code | CHAR(1) | No | CK: IN A,B,C; NOT NULL | Season of the file (A, B or C); restricted by a CHECK. |
| source_row_number | NUMBER | No | UQ with batch_id; CK: positive; NOT NULL | Position of the row in the file; must be positive. |
| raw_payload | CLOB | No | NOT NULL | The complete raw CSV row, kept as text and not parsed. |
| staged_at | TIMESTAMP(6) | No | DEFAULT SYSTIMESTAMP; NOT NULL | When the row was staged; defaults to the current time. |
| processing_status | VARCHAR2(20) | Yes | DEFAULT 'PENDING' | Cleaning/loading status of the row; defaults to PENDING. |
| processing_message | VARCHAR2(1000) | Yes | — | Message about processing, for example an error reason. |

## Referential actions (delete and update rules)

| Rule | Oracle support | What happens when the parent changes | When and why I would apply it |
|---|---|---|---|
| ON DELETE CASCADE | Supported | The child rows are deleted automatically together with the parent row. | When the child has no meaning without the parent, such as reject rows of an import batch. It saves manual cleanup, but it can remove many rows, so I use it only for dependent detail data. |
| ON DELETE SET NULL | Supported (FK column must be nullable) | The child row stays and its FK column becomes NULL. | When the child is still valid without the parent, such as a crop whose category is removed. |
| NO ACTION / RESTRICT | NO ACTION is Oracle's default (no clause written). RESTRICT is not supported in Oracle. | The delete of the parent is rejected with ORA-02292 while child rows exist. | When the child data is important history that must not be lost, such as production records. |
| ON UPDATE CASCADE | Not supported in Oracle | Not available: Oracle does not copy a changed parent key into the children. | Not applicable; see how I handle key updates below. |

### Foreign-key decision table

| Foreign key name | Child table | Parent table | Rule chosen | Why this rule |
|---|---|---|---|---|
| fk_crop_crop_category | CROP | CROP_CATEGORY | ON DELETE SET NULL | A crop stays on record if its category is removed. |
| fk_farm_unit_season | FARM_UNIT | SEASON | NO ACTION (default) | Survey observations must never be lost by deleting a season. |
| fk_farm_unit_geographic_area | FARM_UNIT | GEOGRAPHIC_AREA | NO ACTION (default) | Farm units must keep their location; deletion of an area is blocked. |
| fk_farm_unit_stratum | FARM_UNIT | STRATUM | ON DELETE SET NULL | Farm unit stays valid if a stratum label is retired. |
| fk_farm_unit_farm_type | FARM_UNIT | FARM_TYPE | ON DELETE SET NULL | Farm unit stays valid if a farm type is retired. |
| fk_plot_farm_unit | PLOT | FARM_UNIT | ON DELETE CASCADE | A plot cannot exist without its farm unit. |
| fk_plot_crop_plot | PLOT_CROP | PLOT | ON DELETE CASCADE | A plot/crop row is meaningless without its plot. |
| fk_plot_crop_crop | PLOT_CROP | CROP | NO ACTION (default) | A crop with recorded harvests must not be deleted. |
| fk_production_record_farm_unit | PRODUCTION_RECORD | FARM_UNIT | NO ACTION (default) | Measured production is the core evidence; it must never disappear silently. |
| fk_production_record_crop | PRODUCTION_RECORD | CROP | NO ACTION (default) | A crop with production records must not be deleted. |
| fk_utilization_production_record | UTILIZATION | PRODUCTION_RECORD | ON DELETE CASCADE | Utilization detail cannot exist without its production record. |
| fk_utilization_use_type | UTILIZATION | USE_TYPE | NO ACTION (default) | A use type that is in use must not be deleted. |
| fk_loss_record_production_record | LOSS_RECORD | PRODUCTION_RECORD | ON DELETE CASCADE | Loss detail cannot exist without its production record. |
| fk_loss_record_loss_type | LOSS_RECORD | LOSS_TYPE | NO ACTION (default) | A loss cause that is in use must not be deleted. |
| fk_import_reject_import_batch | IMPORT_REJECT | IMPORT_BATCH | ON DELETE CASCADE | Reject rows are a log of one batch and go with it. |
| fk_stg_crop_production_import_batch | STG_CROP_PRODUCTION | IMPORT_BATCH | NO ACTION (default) | Staged rows are the audit trail of loaded data; the batch cannot be deleted while they exist. |

### How I handle key updates without ON UPDATE CASCADE

Oracle has no ON UPDATE CASCADE, so I avoid changing primary keys: every parent key is a surrogate number or a fixed code that is never edited. If a key ever had to change, I would insert the new parent row, UPDATE the child rows to point to it, and then delete the old parent row, all in one transaction. Another option Oracle supports is a DEFERRABLE foreign key, which lets me update parent and child in one transaction and checks the constraint at COMMIT. Changing the key in place would be rejected as long as children exist.

## Indexes (all in tablespace USERS)

| Index | Table | Column(s) | Type | Why |
|---|---|---|---|---|
| idx_farm_unit_area_id | FARM_UNIT | area_id | FK (existing, renamed) | FK index (renamed to the naming convention): location joins and grouping by area. |
| idx_farm_unit_season_id | FARM_UNIT | season_id | FK (existing, renamed) | FK index (renamed): season filters and joins. |
| idx_plot_farm_unit_id | PLOT | farm_unit_id | FK (existing, renamed) | FK index (renamed): plot lookups per farm unit and CASCADE deletes. |
| idx_production_record_crop_id | PRODUCTION_RECORD | crop_id | FK (existing, renamed) | FK index (renamed): production by crop. |
| idx_loss_record_loss_code | LOSS_RECORD | loss_code | FK (existing, renamed) | FK index (renamed): loss grouping by cause. |
| idx_crop_category_id | CROP | category_id | FK | FK index: joins crop to category and makes deleting a category (SET NULL) fast. |
| idx_farm_unit_stratum_id | FARM_UNIT | stratum_id | FK | FK index: stratum joins and SET NULL on stratum delete. |
| idx_farm_unit_farm_type_id | FARM_UNIT | farm_type_id | FK | FK index: farm-type joins and SET NULL on delete. |
| idx_import_reject_batch_id | IMPORT_REJECT | batch_id | FK | FK index: avoids scanning all rejects when a batch is deleted (CASCADE). |
| idx_plot_crop_crop_id | PLOT_CROP | crop_id | FK | FK index: harvest-by-crop queries and parent-delete checks on CROP; used for the execution-plan comparison. |
| idx_utilization_use_code | UTILIZATION | use_code | FK | FK index: utilization-by-use-type grouping and checks on USE_TYPE delete. |
| idx_production_record_crop_harvest | PRODUCTION_RECORD | crop_id, total_crop_harvest_kg | Composite | Composite: crop filters with harvest totals can be answered from the index alone. |
| idx_crop_upper_crop_name | CROP | UPPER(crop_name) | Function-based | Function-based: case-insensitive crop search without a full scan. |

FK columns already covered by the leading column of a primary or unique constraint index: `fk_plot_crop_plot` (uq_plot_crop_plot_crop), `fk_production_record_farm_unit` (uq_production_record_farm_unit_crop), `fk_utilization_production_record` (pk_utilization), `fk_loss_record_production_record` (pk_loss_record), `fk_stg_crop_production_import_batch` (uq_stg_crop_production_row). The FK on `farm_unit.season_id` also has its own single-column index.
The execution plan before and after `idx_plot_crop_crop_id` is in `database/ddl/03_indexes.sql` and the screenshots folder.

## Views

| View | Purpose | Protection |
|---|---|---|
| vw_production_detail | Reporting view joining six tables into one readable farmer-crop production result. | WITH READ ONLY: reporting only. |
| vw_district_season_summary | GROUP BY summary of sample records, harvest and reported loss per year, season and district. | WITH READ ONLY. |
| vw_loss_entry | Data-entry view on LOSS_RECORD that only accepts quantities greater than 0. | WITH CHECK OPTION: a row changed through the view must still satisfy the view's WHERE clause. |
| vw_crop_production_summary, vw_loss_stage_summary | Summary views from Phase II/III. | Unchanged. |
