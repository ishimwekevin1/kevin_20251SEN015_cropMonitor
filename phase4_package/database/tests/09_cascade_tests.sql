
-- ==============================================================
-- File    : database/tests/09_cascade_tests.sql
-- Name    : ISHIMWE Kevin
-- Student : 20251SEN015
-- Group   : B
-- Project : CropMonitor: Rwanda Crop Production and Post-Harvest Loss Monitoring System
-- Course  : INSY 8311 - Database Development with PL/SQL (Final Exam, Phase IV)
-- Purpose : Demonstrate ON DELETE CASCADE, ON DELETE SET NULL and NO ACTION. All test data is rolled back.
-- Database: Oracle FreeSQL 26ai (shared), service 26ai_un3c1, tablespace USERS
-- ==============================================================

-- Confirm database connection
SELECT
    SYS_CONTEXT('USERENV','SERVICE_NAME') AS service_name,
    SYS_CONTEXT('USERENV','CON_NAME') AS con_name,
    USER AS schema_name
FROM dual;


-- ==============================================================
-- A. ON DELETE CASCADE
-- FK: fk_import_reject_import_batch
-- Deleting a batch should delete its reject rows.
-- ==============================================================

INSERT INTO import_batch (batch_id, source_filename)
VALUES (910001, 'cascade-test.csv');

INSERT INTO import_reject (reject_id, batch_id, reject_reason)
VALUES (910001, 910001, 'test reject 1');

INSERT INTO import_reject (reject_id, batch_id, reject_reason)
VALUES (910002, 910001, 'test reject 2');

SELECT
    'A before delete' AS step,
    COUNT(*) AS child_rows
FROM import_reject
WHERE batch_id = 910001;

DELETE FROM import_batch
WHERE batch_id = 910001;

SELECT
    'A after delete' AS step,
    COUNT(*) AS child_rows
FROM import_reject
WHERE batch_id = 910001;

ROLLBACK;


-- ==============================================================
-- A2. ON DELETE CASCADE ON REAL DATA
-- FK: fk_utilization_production_record
-- The same production_id is checked before and after deletion.
-- ==============================================================

DECLARE
    v_production_id production_record.production_id%TYPE;
    v_before NUMBER;
    v_after NUMBER;
BEGIN
    SELECT MIN(production_id)
    INTO v_production_id
    FROM utilization;

    SELECT COUNT(*)
    INTO v_before
    FROM utilization
    WHERE production_id = v_production_id;

    DBMS_OUTPUT.PUT_LINE('A2 before delete: ' || v_before);

    DELETE FROM production_record
    WHERE production_id = v_production_id;

    SELECT COUNT(*)
    INTO v_after
    FROM utilization
    WHERE production_id = v_production_id;

    DBMS_OUTPUT.PUT_LINE('A2 after delete: ' || v_after);

    ROLLBACK;
END;
/


-- ==============================================================
-- B. ON DELETE SET NULL
-- FK: fk_crop_crop_category
-- Deleting the category should keep the crop and set category_id
-- to NULL.
-- ==============================================================

INSERT INTO crop_category (category_id, category_name)
VALUES (910002, 'SETNULL-TEST');

INSERT INTO crop (crop_id, crop_name, category_id)
VALUES (910002, 'SETNULL-CROP', 910002);

SELECT
    'B before delete' AS step,
    crop_id,
    category_id
FROM crop
WHERE crop_id = 910002;

DELETE FROM crop_category
WHERE category_id = 910002;

SELECT
    'B after delete' AS step,
    crop_id,
    category_id
FROM crop
WHERE crop_id = 910002;

ROLLBACK;


-- ==============================================================
-- C. ON DELETE NO ACTION
-- FK: fk_farm_unit_season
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
-- FK: fk_production_record_crop
-- Deleting a crop referenced by production records should be
-- rejected.
-- Expected error: ORA-02292
-- ==============================================================

DELETE FROM crop
WHERE crop_id = (
    SELECT MIN(crop_id)
    FROM production_record
);

ROLLBACK;
