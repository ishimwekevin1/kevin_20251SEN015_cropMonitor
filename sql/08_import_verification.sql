-- ============================================================
-- Project: CropMonitor — Rwanda Crop Production & Post-Harvest Loss Monitoring System
-- Student: ISHIMWE Kevin | Student ID: 20251SEN015 | Group: B
-- INSY 8311 — Database Development with PL/SQL
-- ============================================================
-- Run after scripts/stage_crop_production.py has staged a CSV.
-- These queries verify staging only, not normalized fact-table loading.

SELECT batch_id, source_filename, season_code, batch_status,
       rows_read, rows_loaded, rows_rejected, started_at, completed_at
FROM import_batch
ORDER BY batch_id DESC;

SELECT batch_id, season_code, processing_status, COUNT(*) AS staged_rows
FROM stg_crop_production
GROUP BY batch_id, season_code, processing_status
ORDER BY batch_id, season_code, processing_status;

SELECT b.batch_id, b.source_filename, b.rows_read AS batch_rows_read,
       COUNT(s.staging_id) AS actual_staging_rows,
       b.rows_loaded, b.rows_rejected, b.batch_status
FROM import_batch b
LEFT JOIN stg_crop_production s ON s.batch_id = b.batch_id
GROUP BY b.batch_id, b.source_filename, b.rows_read,
         b.rows_loaded, b.rows_rejected, b.batch_status
ORDER BY b.batch_id DESC;

SELECT object_name, object_type, status
FROM user_objects
WHERE status = 'INVALID'
ORDER BY object_type, object_name;
