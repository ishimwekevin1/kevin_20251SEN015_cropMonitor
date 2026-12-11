
-- ==============================================================
-- File    : database/tests/09_cascade_tests.sql
-- Name    : ISHIMWE Kevin
-- Student : 20251SEN015
-- Group   : B
-- Project : CropMonitor: Rwanda Crop Production and Post-Harvest Loss Monitoring System
-- Course  : INSY 8311 - Database Development with PL/SQL (Final Exam, Phase IV)
-- Purpose : Demonstrate ON DELETE CASCADE, ON DELETE SET NULL
--           and NO ACTION using safe test records.
-- Database: Oracle FreeSQL 26ai Shared Database
-- ==============================================================

-- Confirm database connection
SELECT
    SYS_CONTEXT('USERENV','SERVICE_NAME') AS service_name,
    SYS_CONTEXT('USERENV','CON_NAME') AS con_name,
    USER AS schema_name
FROM dual;


-- ==============================================================
-- A. ON DELETE CASCADE
-- FK: FK_IMPORT_REJECT_IMPORT_BATCH
-- Deleting a test batch should delete its reject rows.
-- ==============================================================

INSERT INTO import_batch (
    batch_id,
    source_filename
)
VALUES (
    910001,
    'cascade-test.csv'
);

INSERT INTO import_reject (
    reject_id,
    batch_id,
    reject_reason
)
VALUES (
    910001,
    910001,
    'test reject 1'
);

INSERT INTO import_reject (
    reject_id,
    batch_id,
    reject_reason
)
VALUES (
    910002,
    910001,
    'test reject 2'
);

SELECT
    'A BEFORE DELETE' AS test_step,
    COUNT(*) AS child_rows
FROM import_reject
WHERE batch_id = 910001;

DELETE FROM import_batch
WHERE batch_id = 910001;

SELECT
    'A AFTER DELETE' AS test_step,
    COUNT(*) AS child_rows
FROM import_reject
WHERE batch_id = 910001;

ROLLBACK;


-- ==============================================================
-- B. ON DELETE SET NULL
-- FK: FK_CROP_CROP_CATEGORY
-- Deleting the test category should preserve the test crop
-- and set CATEGORY_ID to NULL.
-- ==============================================================

INSERT INTO crop_category (
    category_id,
    category_name
)
VALUES (
    910002,
    'SETNULL-TEST'
);

INSERT INTO crop (
    crop_id,
    crop_name,
    category_id
)
VALUES (
    910002,
    'SETNULL-CROP',
    910002
);

SELECT
    'B BEFORE DELETE' AS test_step,
    crop_id,
    category_id
FROM crop
WHERE crop_id = 910002;

DELETE FROM crop_category
WHERE category_id = 910002;

SELECT
    'B AFTER DELETE' AS test_step,
    crop_id,
    category_id
FROM crop
WHERE crop_id = 910002;

ROLLBACK;


-- ==============================================================
-- C. ON DELETE NO ACTION
-- FK: FARM_UNIT -> SEASON
-- Deleting a season referenced by farm units should be rejected.
-- Expected error: ORA-02292
-- ==============================================================

DELETE FROM season
WHERE season_id = (
    SELECT MIN(season_id)
    FROM farm_unit
);

ROLLBACK;


-- ==============================================================
-- C2. ON DELETE NO ACTION
-- FK: PRODUCTION_RECORD -> CROP
-- Deleting a crop referenced by production records should fail.
-- Expected error: ORA-02292
-- ==============================================================

DELETE FROM crop
WHERE crop_id = (
    SELECT MIN(crop_id)
    FROM production_record
);

ROLLBACK;

-- ==============================================================
-- END OF PHASE IV REFERENTIAL INTEGRITY TESTS
-- No existing production records are intentionally deleted.
-- ==============================================================
