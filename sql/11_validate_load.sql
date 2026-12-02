-- =====================================================================
-- Student : ISHIMWE Kevin | ID: 20251SEN015 | Group: B | INSY 8311
-- Project : Rwanda Crop Production and Post-Harvest Loss Monitoring System (CropMonitor)
-- Script  : sql/11_validate_load.sql  (READ-ONLY, ONE statement, ONE grid)
-- Run with: Run Statement (Cmd+Enter) AFTER scripts/load_crop_production.py
-- =====================================================================
SELECT ord, check_name, actual, expected, CASE WHEN status IS NULL THEN 'INFO' ELSE status END status FROM (
  SELECT 1 ord, 'ROWS season'            check_name, (SELECT COUNT(*) FROM season) actual, NULL expected, NULL status FROM dual UNION ALL
  SELECT 2, 'ROWS geographic_area',       (SELECT COUNT(*) FROM geographic_area), NULL, NULL FROM dual UNION ALL
  SELECT 3, 'ROWS stratum',               (SELECT COUNT(*) FROM stratum), NULL, NULL FROM dual UNION ALL
  SELECT 4, 'ROWS farm_type',             (SELECT COUNT(*) FROM farm_type), NULL, NULL FROM dual UNION ALL
  SELECT 5, 'ROWS crop_category',         (SELECT COUNT(*) FROM crop_category), NULL, NULL FROM dual UNION ALL
  SELECT 6, 'ROWS crop',                  (SELECT COUNT(*) FROM crop), NULL, NULL FROM dual UNION ALL
  SELECT 7, 'ROWS use_type',              (SELECT COUNT(*) FROM use_type), 11, CASE WHEN (SELECT COUNT(*) FROM use_type)=11 THEN 'PASS' ELSE 'FAIL' END FROM dual UNION ALL
  SELECT 8, 'ROWS loss_type',             (SELECT COUNT(*) FROM loss_type), 10, CASE WHEN (SELECT COUNT(*) FROM loss_type)=10 THEN 'PASS' ELSE 'FAIL' END FROM dual UNION ALL
  SELECT 9, 'ROWS farm_unit',             (SELECT COUNT(*) FROM farm_unit), NULL, NULL FROM dual UNION ALL
  SELECT 10,'ROWS plot',                  (SELECT COUNT(*) FROM plot), NULL, NULL FROM dual UNION ALL
  SELECT 11,'ROWS plot_crop',             (SELECT COUNT(*) FROM plot_crop), NULL, NULL FROM dual UNION ALL
  SELECT 12,'ROWS production_record',     (SELECT COUNT(*) FROM production_record), NULL, NULL FROM dual UNION ALL
  SELECT 13,'ROWS utilization',           (SELECT COUNT(*) FROM utilization), NULL, NULL FROM dual UNION ALL
  SELECT 14,'ROWS loss_record',           (SELECT COUNT(*) FROM loss_record), NULL, NULL FROM dual UNION ALL
  SELECT 15,'ROWS import_batch',          (SELECT COUNT(*) FROM import_batch), 3,
         CASE WHEN (SELECT COUNT(*) FROM import_batch WHERE batch_status='COMPLETED')=3 THEN 'PASS' ELSE 'FAIL' END FROM dual UNION ALL
  SELECT 16,'RECONCILE plot_crop = SUM(batch rows_loaded)', (SELECT COUNT(*) FROM plot_crop),
         (SELECT SUM(rows_loaded) FROM import_batch),
         CASE WHEN (SELECT COUNT(*) FROM plot_crop)=(SELECT SUM(rows_loaded) FROM import_batch) THEN 'PASS' ELSE 'FAIL' END FROM dual UNION ALL
  SELECT 17,'RECONCILE batch rows_read = rows_loaded + rows_rejected',
         (SELECT SUM(rows_read) FROM import_batch), (SELECT SUM(rows_loaded+rows_rejected) FROM import_batch),
         CASE WHEN (SELECT SUM(rows_read) FROM import_batch)=(SELECT SUM(rows_loaded+rows_rejected) FROM import_batch) THEN 'PASS' ELSE 'FAIL' END FROM dual UNION ALL
  SELECT 18,'ORPHAN production_record without plot_crop',
         (SELECT COUNT(*) FROM production_record pr WHERE NOT EXISTS (
            SELECT 1 FROM plot_crop pc JOIN plot p ON p.plot_id=pc.plot_id
            WHERE p.farm_unit_id=pr.farm_unit_id AND pc.crop_id=pr.crop_id)), 0,
         CASE WHEN (SELECT COUNT(*) FROM production_record pr WHERE NOT EXISTS (
            SELECT 1 FROM plot_crop pc JOIN plot p ON p.plot_id=pc.plot_id
            WHERE p.farm_unit_id=pr.farm_unit_id AND pc.crop_id=pr.crop_id))=0 THEN 'PASS' ELSE 'FAIL' END FROM dual UNION ALL
  SELECT 19,'ORPHAN plot_crop without production_record',
         (SELECT COUNT(*) FROM plot_crop pc JOIN plot p ON p.plot_id=pc.plot_id WHERE NOT EXISTS (
            SELECT 1 FROM production_record pr WHERE pr.farm_unit_id=p.farm_unit_id AND pr.crop_id=pc.crop_id)), 0,
         CASE WHEN (SELECT COUNT(*) FROM plot_crop pc JOIN plot p ON p.plot_id=pc.plot_id WHERE NOT EXISTS (
            SELECT 1 FROM production_record pr WHERE pr.farm_unit_id=p.farm_unit_id AND pr.crop_id=pc.crop_id))=0 THEN 'PASS' ELSE 'FAIL' END FROM dual UNION ALL
  SELECT 20,'ORPHAN farm_unit without plot',
         (SELECT COUNT(*) FROM farm_unit f WHERE NOT EXISTS (SELECT 1 FROM plot p WHERE p.farm_unit_id=f.farm_unit_id)), 0,
         CASE WHEN (SELECT COUNT(*) FROM farm_unit f WHERE NOT EXISTS (SELECT 1 FROM plot p WHERE p.farm_unit_id=f.farm_unit_id))=0 THEN 'PASS' ELSE 'FAIL' END FROM dual UNION ALL
  SELECT 21,'RULE utilization/loss quantities > 0 (only positives stored)',
         (SELECT COUNT(*) FROM utilization WHERE quantity_kg <= 0) + (SELECT COUNT(*) FROM loss_record WHERE quantity_kg <= 0), 0,
         CASE WHEN (SELECT COUNT(*) FROM utilization WHERE quantity_kg <= 0) + (SELECT COUNT(*) FROM loss_record WHERE quantity_kg <= 0)=0 THEN 'PASS' ELSE 'FAIL' END FROM dual UNION ALL
  SELECT 22,'LOSS_TYPE stages (4 PRE + 6 POST)',
         (SELECT COUNT(*) FROM loss_type WHERE loss_stage='PRE'), 4,
         CASE WHEN (SELECT COUNT(*) FROM loss_type WHERE loss_stage='PRE')=4 AND (SELECT COUNT(*) FROM loss_type WHERE loss_stage='POST')=6 THEN 'PASS' ELSE 'FAIL' END FROM dual UNION ALL
  SELECT 23,'LOG DATA_CONFLICT entries in import_reject',
         (SELECT COUNT(*) FROM import_reject WHERE reject_reason LIKE 'DATA_CONFLICT%'), NULL, NULL FROM dual UNION ALL
  SELECT 24,'LOG DATA_QUALITY entries in import_reject',
         (SELECT COUNT(*) FROM import_reject WHERE reject_reason LIKE 'DATA_QUALITY%'), NULL, NULL FROM dual UNION ALL
  SELECT 25,'NULL harvest rows kept as NULL (not zero): plot_crop',
         (SELECT COUNT(*) FROM plot_crop WHERE plot_harvest_kg IS NULL), NULL, NULL FROM dual UNION ALL
  SELECT 26,'INVALID database objects',
         (SELECT COUNT(*) FROM user_objects WHERE status<>'VALID'), 0,
         CASE WHEN (SELECT COUNT(*) FROM user_objects WHERE status<>'VALID')=0 THEN 'PASS' ELSE 'FAIL' END FROM dual UNION ALL
  SELECT 27,'AUDIT trigger re-enabled',
         (SELECT COUNT(*) FROM user_triggers WHERE trigger_name='TRG_LOSS_RECORD_AUDIT' AND status='ENABLED'), 1,
         CASE WHEN (SELECT COUNT(*) FROM user_triggers WHERE trigger_name='TRG_LOSS_RECORD_AUDIT' AND status='ENABLED')=1 THEN 'PASS' ELSE 'FAIL' END FROM dual UNION ALL
  SELECT 28,'VIEW vw_crop_production_summary rows', (SELECT COUNT(*) FROM vw_crop_production_summary), NULL,
         CASE WHEN (SELECT COUNT(*) FROM vw_crop_production_summary)>0 THEN 'PASS' ELSE 'FAIL' END FROM dual UNION ALL
  SELECT 29,'VIEW vw_loss_stage_summary rows', (SELECT COUNT(*) FROM vw_loss_stage_summary), NULL,
         CASE WHEN (SELECT COUNT(*) FROM vw_loss_stage_summary)>0 THEN 'PASS' ELSE 'FAIL' END FROM dual UNION ALL
  SELECT 30,'SPACE used / max bytes in USERS',
         (SELECT NVL(SUM(bytes),0) FROM user_ts_quotas), (SELECT NVL(MAX(max_bytes),0) FROM user_ts_quotas), NULL FROM dual
)
ORDER BY ord;
