-- ==============================================================
-- File    : database/tests/10_validation.sql
-- Name    : ISHIMWE Kevin
-- Student : 20251SEN015
-- Group   : B
-- Project : CropMonitor: Rwanda Crop Production and Post-Harvest Loss Monitoring System
-- Course  : INSY 8311 - Database Development with PL/SQL (Final Exam, Phase IV)
-- Purpose : Validate the loaded data: row counts, orphans, constraint status, and join/GROUP BY/subquery tests.
-- Database: Oracle FreeSQL 26ai (shared), service 26ai_un3c1, tablespace USERS
-- ==============================================================

SELECT SYS_CONTEXT('USERENV','SERVICE_NAME') AS service_name, SYS_CONTEXT('USERENV','CON_NAME') AS con_name, USER AS schema_name FROM dual;

-- 1. Row counts: staging vs batch log vs target tables
SELECT 'STG_CROP_PRODUCTION (staged rows)' AS item, COUNT(*) AS row_count FROM stg_crop_production
UNION ALL SELECT 'IMPORT_BATCH.rows_loaded (sum)', SUM(rows_loaded) FROM import_batch
UNION ALL SELECT 'IMPORT_BATCH.rows_rejected (sum)', SUM(rows_rejected) FROM import_batch
UNION ALL SELECT 'IMPORT_REJECT rows', COUNT(*) FROM import_reject;
SELECT season_code, COUNT(*) AS staged_rows FROM stg_crop_production GROUP BY season_code ORDER BY season_code;
SELECT table_name, row_count FROM (
  SELECT 'CROP_CATEGORY' AS table_name, COUNT(*) AS row_count FROM crop_category
UNION ALL
  SELECT 'CROP' AS table_name, COUNT(*) AS row_count FROM crop
UNION ALL
  SELECT 'FARM_TYPE' AS table_name, COUNT(*) AS row_count FROM farm_type
UNION ALL
  SELECT 'STRATUM' AS table_name, COUNT(*) AS row_count FROM stratum
UNION ALL
  SELECT 'GEOGRAPHIC_AREA' AS table_name, COUNT(*) AS row_count FROM geographic_area
UNION ALL
  SELECT 'SEASON' AS table_name, COUNT(*) AS row_count FROM season
UNION ALL
  SELECT 'FARM_UNIT' AS table_name, COUNT(*) AS row_count FROM farm_unit
UNION ALL
  SELECT 'PLOT' AS table_name, COUNT(*) AS row_count FROM plot
UNION ALL
  SELECT 'PLOT_CROP' AS table_name, COUNT(*) AS row_count FROM plot_crop
UNION ALL
  SELECT 'PRODUCTION_RECORD' AS table_name, COUNT(*) AS row_count FROM production_record
UNION ALL
  SELECT 'USE_TYPE' AS table_name, COUNT(*) AS row_count FROM use_type
UNION ALL
  SELECT 'UTILIZATION' AS table_name, COUNT(*) AS row_count FROM utilization
UNION ALL
  SELECT 'LOSS_TYPE' AS table_name, COUNT(*) AS row_count FROM loss_type
UNION ALL
  SELECT 'LOSS_RECORD' AS table_name, COUNT(*) AS row_count FROM loss_record
UNION ALL
  SELECT 'LOSS_RECORD_AUDIT' AS table_name, COUNT(*) AS row_count FROM loss_record_audit
UNION ALL
  SELECT 'IMPORT_BATCH' AS table_name, COUNT(*) AS row_count FROM import_batch
UNION ALL
  SELECT 'IMPORT_REJECT' AS table_name, COUNT(*) AS row_count FROM import_reject
UNION ALL
  SELECT 'STG_CROP_PRODUCTION' AS table_name, COUNT(*) AS row_count FROM stg_crop_production
) ORDER BY table_name;

-- 2. Orphan check: child rows without a parent (every line must show 0)
SELECT 'fk_crop_crop_category' AS fk_name, COUNT(*) AS orphan_rows FROM crop c WHERE c.category_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM crop_category p WHERE p.category_id = c.category_id)
UNION ALL
SELECT 'fk_farm_unit_season' AS fk_name, COUNT(*) AS orphan_rows FROM farm_unit c WHERE c.season_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM season p WHERE p.season_id = c.season_id)
UNION ALL
SELECT 'fk_farm_unit_geographic_area' AS fk_name, COUNT(*) AS orphan_rows FROM farm_unit c WHERE c.area_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM geographic_area p WHERE p.area_id = c.area_id)
UNION ALL
SELECT 'fk_farm_unit_stratum' AS fk_name, COUNT(*) AS orphan_rows FROM farm_unit c WHERE c.stratum_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM stratum p WHERE p.stratum_id = c.stratum_id)
UNION ALL
SELECT 'fk_farm_unit_farm_type' AS fk_name, COUNT(*) AS orphan_rows FROM farm_unit c WHERE c.farm_type_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM farm_type p WHERE p.farm_type_id = c.farm_type_id)
UNION ALL
SELECT 'fk_plot_farm_unit' AS fk_name, COUNT(*) AS orphan_rows FROM plot c WHERE c.farm_unit_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM farm_unit p WHERE p.farm_unit_id = c.farm_unit_id)
UNION ALL
SELECT 'fk_plot_crop_plot' AS fk_name, COUNT(*) AS orphan_rows FROM plot_crop c WHERE c.plot_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM plot p WHERE p.plot_id = c.plot_id)
UNION ALL
SELECT 'fk_plot_crop_crop' AS fk_name, COUNT(*) AS orphan_rows FROM plot_crop c WHERE c.crop_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM crop p WHERE p.crop_id = c.crop_id)
UNION ALL
SELECT 'fk_production_record_farm_unit' AS fk_name, COUNT(*) AS orphan_rows FROM production_record c WHERE c.farm_unit_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM farm_unit p WHERE p.farm_unit_id = c.farm_unit_id)
UNION ALL
SELECT 'fk_production_record_crop' AS fk_name, COUNT(*) AS orphan_rows FROM production_record c WHERE c.crop_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM crop p WHERE p.crop_id = c.crop_id)
UNION ALL
SELECT 'fk_utilization_production_record' AS fk_name, COUNT(*) AS orphan_rows FROM utilization c WHERE c.production_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM production_record p WHERE p.production_id = c.production_id)
UNION ALL
SELECT 'fk_utilization_use_type' AS fk_name, COUNT(*) AS orphan_rows FROM utilization c WHERE c.use_code IS NOT NULL AND NOT EXISTS (SELECT 1 FROM use_type p WHERE p.use_code = c.use_code)
UNION ALL
SELECT 'fk_loss_record_production_record' AS fk_name, COUNT(*) AS orphan_rows FROM loss_record c WHERE c.production_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM production_record p WHERE p.production_id = c.production_id)
UNION ALL
SELECT 'fk_loss_record_loss_type' AS fk_name, COUNT(*) AS orphan_rows FROM loss_record c WHERE c.loss_code IS NOT NULL AND NOT EXISTS (SELECT 1 FROM loss_type p WHERE p.loss_code = c.loss_code)
UNION ALL
SELECT 'fk_import_reject_import_batch' AS fk_name, COUNT(*) AS orphan_rows FROM import_reject c WHERE c.batch_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM import_batch p WHERE p.batch_id = c.batch_id)
UNION ALL
SELECT 'fk_stg_crop_production_import_batch' AS fk_name, COUNT(*) AS orphan_rows FROM stg_crop_production c WHERE c.batch_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM import_batch p WHERE p.batch_id = c.batch_id);

-- 3. Constraint health: both numbers must be 0
SELECT SUM(CASE WHEN status <> 'ENABLED' THEN 1 ELSE 0 END) AS not_enabled,
       SUM(CASE WHEN validated <> 'VALIDATED' THEN 1 ELSE 0 END) AS not_validated
FROM user_constraints WHERE table_name IN ('CROP_CATEGORY','CROP','FARM_TYPE','STRATUM','GEOGRAPHIC_AREA','SEASON','FARM_UNIT','PLOT','PLOT_CROP','PRODUCTION_RECORD','USE_TYPE','UTILIZATION','LOSS_TYPE','LOSS_RECORD','LOSS_RECORD_AUDIT','IMPORT_BATCH','IMPORT_REJECT','STG_CROP_PRODUCTION');

-- 4. Join, GROUP BY and subquery tests: see queries/11_joins.sql, 12_group_by.sql, 13_subqueries.sql, 14_views.sql
--    Quick versions:
SELECT c.crop_name, COUNT(*) AS records FROM production_record pr JOIN crop c ON c.crop_id = pr.crop_id GROUP BY c.crop_name ORDER BY records DESC FETCH FIRST 5 ROWS ONLY;
SELECT crop_name FROM crop c WHERE EXISTS (SELECT 1 FROM production_record pr WHERE pr.crop_id = c.crop_id) ORDER BY crop_name FETCH FIRST 5 ROWS ONLY;
