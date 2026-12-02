-- ============================================================
-- CropMonitor — ONE-RUN DATABASE STATUS CHECK
-- Student: ISHIMWE Kevin | ID: 20251SEN015 | Group: B
-- Course: INSY 8311
-- Run the ENTIRE file using Run Script (not just Run Statement).
-- READ-ONLY: this script does not create, alter, insert or delete.
-- ============================================================

SET PAGESIZE 100
SET LINESIZE 220
SET FEEDBACK ON
SET VERIFY OFF
SET SERVEROUTPUT ON

PROMPT
PROMPT ===== 1. CURRENT CONNECTION =====
SELECT USER AS connected_user,
       SYS_CONTEXT('USERENV','DB_NAME') AS database_name,
       SYS_CONTEXT('USERENV','CON_NAME') AS container_name
FROM dual;

PROMPT
PROMPT ===== 2. CORE AND SUPPORT TABLES =====
SELECT table_name
FROM user_tables
WHERE table_name IN (
 'SEASON','GEOGRAPHIC_AREA','STRATUM','FARM_TYPE','CROP_CATEGORY','CROP',
 'FARM_UNIT','PLOT','PRODUCTION_RECORD','PLOT_CROP','USE_TYPE','UTILIZATION',
 'LOSS_TYPE','LOSS_RECORD','IMPORT_BATCH','IMPORT_REJECT',
 'STG_CROP_PRODUCTION','LOSS_RECORD_AUDIT'
)
ORDER BY table_name;

PROMPT
PROMPT ===== 3. INVALID DATABASE OBJECTS (EXPECT NO ROWS) =====
SELECT object_name, object_type, status
FROM user_objects
WHERE status = 'INVALID'
ORDER BY object_type, object_name;

PROMPT
PROMPT ===== 4. PROJECT PACKAGES, TRIGGER AND VIEWS =====
SELECT object_name, object_type, status
FROM user_objects
WHERE object_name IN (
 'IMPORT_PKG','CROPMON_IMPORT_PKG','CROPMON_REPORT_PKG',
 'TRG_LOSS_RECORD_AUDIT','VW_CROP_PRODUCTION_SUMMARY',
 'VW_LOSS_STAGE_SUMMARY'
)
ORDER BY object_type, object_name;

PROMPT
PROMPT ===== 5. IMPORT BATCHES =====
SELECT batch_id, source_filename, season_code, batch_status,
       rows_read, rows_loaded, rows_rejected, started_at, completed_at
FROM import_batch
ORDER BY batch_id DESC;

PROMPT
PROMPT ===== 6. STAGING ROW COUNTS =====
SELECT batch_id, season_code, processing_status, COUNT(*) AS staged_rows
FROM stg_crop_production
GROUP BY batch_id, season_code, processing_status
ORDER BY batch_id, season_code, processing_status;

PROMPT
PROMPT ===== 7. REJECTED ROWS =====
SELECT batch_id, COUNT(*) AS rejected_rows
FROM import_reject
GROUP BY batch_id
ORDER BY batch_id DESC;

PROMPT
PROMPT ===== 8. ANALYTICAL VIEW ROW COUNTS =====
SELECT 'VW_CROP_PRODUCTION_SUMMARY' AS view_name, COUNT(*) AS row_count
FROM vw_crop_production_summary
UNION ALL
SELECT 'VW_LOSS_STAGE_SUMMARY', COUNT(*)
FROM vw_loss_stage_summary;

PROMPT
PROMPT ===== END OF ONE-RUN CHECK =====
