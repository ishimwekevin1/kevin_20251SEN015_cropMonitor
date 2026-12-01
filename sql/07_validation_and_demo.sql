-- CropMonitor verification and demonstration queries
-- Student: ISHIMWE Kevin | ID: 20251SEN015 | Group: B
-- Run after scripts 01, 02, 03, 05 and 06.

-- Core and staging objects.
SELECT table_name
FROM user_tables
WHERE table_name IN (
  'SEASON','GEOGRAPHIC_AREA','STRATUM','FARM_TYPE','CROP_CATEGORY','CROP',
  'FARM_UNIT','PLOT','PRODUCTION_RECORD','PLOT_CROP','USE_TYPE',
  'UTILIZATION','LOSS_TYPE','LOSS_RECORD','IMPORT_BATCH','IMPORT_REJECT',
  'STG_CROP_PRODUCTION','LOSS_RECORD_AUDIT'
)
ORDER BY table_name;

-- Check stored PL/SQL objects.
SELECT object_name, object_type, status
FROM user_objects
WHERE object_name IN (
  'IMPORT_PKG','CROPMON_IMPORT_PKG','CROPMON_REPORT_PKG',
  'TRG_LOSS_RECORD_AUDIT'
)
ORDER BY object_type, object_name;

-- If any object is INVALID, inspect compiler diagnostics.
SELECT name, type, line, position, text
FROM user_errors
ORDER BY name, sequence;

-- Batch status and staging outcomes.
SELECT batch_id, source_filename, season_code, rows_read,
       rows_loaded, rows_rejected, batch_status
FROM import_batch
ORDER BY batch_id;

SELECT batch_id, processing_status, COUNT(*) AS row_count
FROM stg_crop_production
GROUP BY batch_id, processing_status
ORDER BY batch_id, processing_status;

-- Descriptive reporting function. Empty result is expected before data load.
SELECT production_id,
       cropmon_report_pkg.reported_loss_percent(production_id) AS reported_loss_percent
FROM production_record
ORDER BY production_id
FETCH FIRST 10 ROWS ONLY;

-- Explicit-cursor procedure. It prints a message even if no production rows exist.
SET SERVEROUTPUT ON;
BEGIN
  cropmon_report_pkg.print_district_production('A');
END;
/

-- Audit table receives rows when LOSS_RECORD is inserted, updated or deleted.
SELECT audit_id, production_id, loss_code, action_type,
       old_quantity_kg, new_quantity_kg, changed_at, changed_by
FROM loss_record_audit
ORDER BY audit_id;
