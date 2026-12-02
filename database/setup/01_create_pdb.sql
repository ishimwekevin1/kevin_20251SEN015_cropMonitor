-- ============================================================
-- Project: Rwanda Crop Production and Post-Harvest Loss Monitoring System (CropMonitor)
-- Student: ISHIMWE Kevin | Student ID: 20251SEN015 | Group: B
-- Course: INSY 8311 — Database Development with PL/SQL
-- ============================================================
-- Phase III Task 1 — Run only in an authorized CDB as SYSDBA.
-- Group B / Student ID / first name / shortened project / DB suffix.
-- Name length: 27 characters (Oracle limit: 30).
-- Oracle Managed Files (OMF) must be enabled for this syntax. Otherwise,
-- the DBA must add valid FILE_NAME_CONVERT paths for the target host.

SET DEFINE ON
ACCEPT admin_password CHAR PROMPT 'Enter the lab-only first-name password: ' HIDE

CREATE PLUGGABLE DATABASE gb_20251sen015_kevin_crop_db
  ADMIN USER kevin_admin IDENTIFIED BY "&&admin_password";

ALTER PLUGGABLE DATABASE gb_20251sen015_kevin_crop_db OPEN;
ALTER PLUGGABLE DATABASE gb_20251sen015_kevin_crop_db SAVE STATE;

UNDEFINE admin_password

-- Verify from CDB$ROOT:
-- SELECT name, open_mode FROM v$pdbs
-- WHERE name='GB_20251SEN015_KEVIN_CROP_DB';
