-- ============================================================
-- Project: CropMonitor — Rwanda Crop Production and Post-Harvest Loss Monitoring System
-- Student: ISHIMWE Kevin | Student ID: 20251SEN015 | Group: B
-- Course: INSY 8311 — Database Development with PL/SQL
-- ============================================================
-- Run only after a CSV has been staged and its batch_id verified.
-- This performs the current preliminary payload-presence check only.
-- It does NOT parse questionnaire fields or insert into 3NF fact tables.

SET SERVEROUTPUT ON;

-- Replace 123 with the batch_id returned by stage_crop_production.py.
BEGIN
  cropmon_import_pkg.validate_staged_batch(123);
END;
/

-- Inspect the batch and outcomes after execution.
SELECT batch_id, source_filename, season_code, batch_status,
       rows_read, rows_loaded, rows_rejected
FROM import_batch
WHERE batch_id = 123;

SELECT processing_status, COUNT(*) AS row_count
FROM stg_crop_production
WHERE batch_id = 123
GROUP BY processing_status
ORDER BY processing_status;

SELECT source_row_number, reject_reason, rejected_at
FROM import_reject
WHERE batch_id = 123
ORDER BY source_row_number;
