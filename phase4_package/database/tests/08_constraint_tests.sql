-- ==============================================================
-- File    : database/tests/08_constraint_tests.sql
-- Name    : ISHIMWE Kevin
-- Student : 20251SEN015
-- Group   : B
-- Project : CropMonitor: Rwanda Crop Production and Post-Harvest Loss Monitoring System
-- Course  : INSY 8311 - Database Development with PL/SQL (Final Exam, Phase IV)
-- Purpose : Prove every constraint type rejects bad data (each statement below is expected to fail, except the DEFAULT demo) and list constraint status.
-- Database: Oracle FreeSQL 26ai (shared), service 26ai_un3c1, tablespace USERS
-- ==============================================================

-- Run as a script. Take one screenshot of the output. Every failing statement shows its Oracle error message.
SELECT SYS_CONTEXT('USERENV','SERVICE_NAME') AS service_name, SYS_CONTEXT('USERENV','CON_NAME') AS con_name, USER AS schema_name FROM dual;

-- T1 PRIMARY KEY: duplicate season_id -> expected ORA-00001 (PK_SEASON)
INSERT INTO season (season_id, season_code, agricultural_year)
SELECT season_id, 'A', 'PK-TEST' FROM season WHERE ROWNUM = 1;

-- T2 FOREIGN KEY: crop with a category that does not exist -> expected ORA-02291 (FK_CROP_CROP_CATEGORY)
INSERT INTO crop (crop_id, crop_name, category_id) VALUES (900001, 'FK-TEST', 900001);

-- T3 NOT NULL: crop without a name -> expected ORA-01400
INSERT INTO crop (crop_id, crop_name) VALUES (900002, NULL);

-- T4 UNIQUE: duplicate category name -> expected ORA-00001 (UQ_CROP_CATEGORY_CATEGORY_NAME)
INSERT INTO crop_category (category_id, category_name)
SELECT 900003, category_name FROM crop_category WHERE ROWNUM = 1;

-- T5 CHECK (insert): season_code outside A/B/C -> expected ORA-02290 (CK_SEASON_SEASON_CODE)
INSERT INTO season (season_id, season_code, agricultural_year) VALUES (900004, 'Z', 'CK-TEST');

-- T6 CHECK (update): negative harvest -> expected ORA-02290 (CK_PRODUCTION_RECORD_TOTAL_CROP_HARVEST_KG)
UPDATE production_record SET total_crop_harvest_kg = -1 WHERE ROWNUM = 1;

-- T7 CHECK on dates: batch that ends before it starts -> expected ORA-02290 (CK_IMPORT_BATCH_DATES)
INSERT INTO import_batch (batch_id, source_filename, started_at, completed_at)
VALUES (900006, 'date-test.csv', SYSTIMESTAMP, SYSTIMESTAMP - INTERVAL '1' DAY);

-- T8 DEFAULT (this one succeeds): columns I leave out receive their default values
INSERT INTO import_batch (batch_id, source_filename) VALUES (900005, 'default-test.csv');
SELECT batch_id, rows_read, rows_loaded, rows_rejected, batch_status, started_at FROM import_batch WHERE batch_id = 900005;
ROLLBACK;

-- T9 READ ONLY view -> expected ORA-42399
UPDATE vw_production_detail SET total_crop_harvest_kg = 1 WHERE ROWNUM = 1;

-- T10 WITH CHECK OPTION view: quantity 0 is not allowed through the entry view -> expected ORA-01402
INSERT INTO vw_loss_entry (production_id, loss_code, quantity_kg)
SELECT pr.production_id, lt.loss_code, 0
FROM production_record pr CROSS JOIN loss_type lt
WHERE NOT EXISTS (SELECT 1 FROM loss_record lr WHERE lr.production_id = pr.production_id AND lr.loss_code = lt.loss_code)
FETCH FIRST 1 ROW ONLY;
ROLLBACK;

-- Constraint status of all my project tables (name, type, table, status, validated)
SELECT c.constraint_name,
       CASE c.constraint_type WHEN 'P' THEN 'PRIMARY KEY' WHEN 'R' THEN 'FOREIGN KEY' WHEN 'U' THEN 'UNIQUE'
            WHEN 'C' THEN CASE WHEN c.search_condition_vc LIKE '%IS NOT NULL' THEN 'NOT NULL' ELSE 'CHECK' END END AS constraint_type,
       c.table_name, c.status, c.validated
FROM user_constraints c
WHERE c.table_name IN ('CROP_CATEGORY','CROP','FARM_TYPE','STRATUM','GEOGRAPHIC_AREA','SEASON','FARM_UNIT','PLOT','PLOT_CROP','PRODUCTION_RECORD','USE_TYPE','UTILIZATION','LOSS_TYPE','LOSS_RECORD','LOSS_RECORD_AUDIT','IMPORT_BATCH','IMPORT_REJECT','STG_CROP_PRODUCTION') AND c.constraint_type IN ('P','R','U','C')
ORDER BY c.table_name, c.constraint_type, c.constraint_name;

-- Summary: how many constraints per status (every row must be ENABLED / VALIDATED, and 0 may be system-named)
SELECT status, validated, COUNT(*) AS constraints, SUM(CASE WHEN constraint_name LIKE 'SYS\_%' ESCAPE '\' THEN 1 ELSE 0 END) AS system_named
FROM user_constraints WHERE table_name IN ('CROP_CATEGORY','CROP','FARM_TYPE','STRATUM','GEOGRAPHIC_AREA','SEASON','FARM_UNIT','PLOT','PLOT_CROP','PRODUCTION_RECORD','USE_TYPE','UTILIZATION','LOSS_TYPE','LOSS_RECORD','LOSS_RECORD_AUDIT','IMPORT_BATCH','IMPORT_REJECT','STG_CROP_PRODUCTION') GROUP BY status, validated;
