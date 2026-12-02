-- =====================================================================
-- Student : ISHIMWE Kevin | ID: 20251SEN015 | Group: B | INSY 8311
-- Project : Rwanda Crop Production and Post-Harvest Loss Monitoring System (CropMonitor)
-- Script  : sql/12_reset_load.sql
-- Purpose : Remove ONLY CropMonitor DATA (tables, packages, views stay) so the loader
--           can be rerun after a failed or unwanted load.
--           DEPARTMENTS, EMPLOYEES and KE_ASSIGNMENT_TEST are NOT touched.
-- Run with: Run Script (F5). Only needed if a load must be repeated.
-- =====================================================================
ALTER TRIGGER trg_loss_record_audit DISABLE;

DELETE FROM loss_record;
DELETE FROM utilization;
DELETE FROM plot_crop;
DELETE FROM production_record;
DELETE FROM plot;
DELETE FROM farm_unit;
DELETE FROM stg_crop_production;
DELETE FROM import_reject;
DELETE FROM import_batch;
DELETE FROM crop;
DELETE FROM crop_category;
DELETE FROM farm_type;
DELETE FROM stratum;
DELETE FROM geographic_area;
DELETE FROM season;
DELETE FROM use_type;
DELETE FROM loss_type;
DELETE FROM loss_record_audit;

COMMIT;

ALTER TRIGGER trg_loss_record_audit ENABLE;
