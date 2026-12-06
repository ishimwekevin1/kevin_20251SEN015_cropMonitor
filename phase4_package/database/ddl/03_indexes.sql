-- ==============================================================
-- File    : database/ddl/03_indexes.sql
-- Name    : ISHIMWE Kevin
-- Student : 20251SEN015
-- Group   : B
-- Project : CropMonitor: Rwanda Crop Production and Post-Harvest Loss Monitoring System
-- Course  : INSY 8311 - Database Development with PL/SQL (Final Exam, Phase IV)
-- Purpose : Indexes on every foreign key and frequently searched columns, stored in USERS, with an execution-plan comparison.
-- Database: Oracle FreeSQL 26ai (shared), service 26ai_un3c1, tablespace USERS
-- ==============================================================

-- Step 1: gather optimizer statistics (the row counts were empty) so the plans are meaningful.
BEGIN
  FOR t IN (SELECT table_name FROM user_tables WHERE table_name IN ('CROP_CATEGORY','CROP','FARM_TYPE','STRATUM','GEOGRAPHIC_AREA','SEASON','FARM_UNIT','PLOT','PLOT_CROP','PRODUCTION_RECORD','USE_TYPE','UTILIZATION','LOSS_TYPE','LOSS_RECORD','LOSS_RECORD_AUDIT','IMPORT_BATCH','IMPORT_REJECT','STG_CROP_PRODUCTION')) LOOP
    DBMS_STATS.GATHER_TABLE_STATS(USER, t.table_name, cascade => TRUE);
  END LOOP;
END;
/

-- Step 2: execution plan BEFORE idx_plot_crop_crop_id exists (the FK column crop_id is not indexed yet).
EXPLAIN PLAN SET STATEMENT_ID = 'before_idx' FOR
SELECT pc.plot_crop_id, pc.plot_harvest_kg
FROM plot_crop pc JOIN crop c ON c.crop_id = pc.crop_id
WHERE c.crop_name = 'MAIZE';
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY(NULL, 'before_idx', 'BASIC +COST'));

-- Step 3: rename the existing ix_ indexes to the idx_<table>_<column> convention.
BEGIN
  BEGIN EXECUTE IMMEDIATE 'ALTER INDEX IX_FARM_UNIT_AREA RENAME TO idx_farm_unit_area_id'; EXCEPTION WHEN OTHERS THEN IF SQLCODE <> -1418 THEN RAISE; END IF; END;
  BEGIN EXECUTE IMMEDIATE 'ALTER INDEX IX_FARM_UNIT_SEASON RENAME TO idx_farm_unit_season_id'; EXCEPTION WHEN OTHERS THEN IF SQLCODE <> -1418 THEN RAISE; END IF; END;
  BEGIN EXECUTE IMMEDIATE 'ALTER INDEX IX_PLOT_FARM_UNIT RENAME TO idx_plot_farm_unit_id'; EXCEPTION WHEN OTHERS THEN IF SQLCODE <> -1418 THEN RAISE; END IF; END;
  BEGIN EXECUTE IMMEDIATE 'ALTER INDEX IX_PRODUCTION_CROP RENAME TO idx_production_record_crop_id'; EXCEPTION WHEN OTHERS THEN IF SQLCODE <> -1418 THEN RAISE; END IF; END;
  BEGIN EXECUTE IMMEDIATE 'ALTER INDEX IX_LOSS_RECORD_CODE RENAME TO idx_loss_record_loss_code'; EXCEPTION WHEN OTHERS THEN IF SQLCODE <> -1418 THEN RAISE; END IF; END;
END;
/

-- Step 4: create the new indexes (all in tablespace USERS). Justification on each line.
-- FK index: joins crop to category and makes deleting a category (SET NULL) fast.
CREATE INDEX idx_crop_category_id ON crop (category_id) TABLESPACE USERS;
-- FK index: stratum joins and SET NULL on stratum delete.
CREATE INDEX idx_farm_unit_stratum_id ON farm_unit (stratum_id) TABLESPACE USERS;
-- FK index: farm-type joins and SET NULL on delete.
CREATE INDEX idx_farm_unit_farm_type_id ON farm_unit (farm_type_id) TABLESPACE USERS;
-- FK index: avoids scanning all rejects when a batch is deleted (CASCADE).
CREATE INDEX idx_import_reject_batch_id ON import_reject (batch_id) TABLESPACE USERS;
-- FK index: harvest-by-crop queries and parent-delete checks on CROP; used for the execution-plan comparison.
CREATE INDEX idx_plot_crop_crop_id ON plot_crop (crop_id) TABLESPACE USERS;
-- FK index: utilization-by-use-type grouping and checks on USE_TYPE delete.
CREATE INDEX idx_utilization_use_code ON utilization (use_code) TABLESPACE USERS;
-- Composite: crop filters with harvest totals can be answered from the index alone.
CREATE INDEX idx_production_record_crop_harvest ON production_record (crop_id, total_crop_harvest_kg) TABLESPACE USERS;
-- Function-based: case-insensitive crop search without a full scan.
CREATE INDEX idx_crop_upper_crop_name ON crop (UPPER(crop_name)) TABLESPACE USERS;

BEGIN
  DBMS_STATS.GATHER_TABLE_STATS(USER, 'PLOT_CROP', cascade => TRUE);
  DBMS_STATS.GATHER_TABLE_STATS(USER, 'CROP', cascade => TRUE);
END;
/

-- Step 5: execution plan AFTER.
EXPLAIN PLAN SET STATEMENT_ID = 'after_idx' FOR
SELECT pc.plot_crop_id, pc.plot_harvest_kg
FROM plot_crop pc JOIN crop c ON c.crop_id = pc.crop_id
WHERE c.crop_name = 'MAIZE';
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY(NULL, 'after_idx', 'BASIC +COST'));

-- Step 6: list of my indexes with tablespace (evidence).
SELECT i.index_name, i.table_name, i.uniqueness, i.tablespace_name,
       (SELECT LISTAGG(ic.column_name, ', ') WITHIN GROUP (ORDER BY ic.column_position) FROM user_ind_columns ic WHERE ic.index_name = i.index_name) AS columns_indexed
FROM user_indexes i WHERE i.table_name IN ('CROP_CATEGORY','CROP','FARM_TYPE','STRATUM','GEOGRAPHIC_AREA','SEASON','FARM_UNIT','PLOT','PLOT_CROP','PRODUCTION_RECORD','USE_TYPE','UTILIZATION','LOSS_TYPE','LOSS_RECORD','LOSS_RECORD_AUDIT','IMPORT_BATCH','IMPORT_REJECT','STG_CROP_PRODUCTION') ORDER BY i.table_name, i.index_name;
