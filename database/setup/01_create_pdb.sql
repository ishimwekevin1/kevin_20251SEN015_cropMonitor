-- ============================================================
-- Project: CropMonitor — Rwanda Crop Production & Post-Harvest Loss Monitoring System
-- Student: ISHIMWE Kevin | Student ID: 20251SEN015 | Group: B
-- INSY 8311 — Database Development with PL/SQL
-- NOTE: Run only in the indicated container/privilege context.
-- ============================================================
-- Phase III Task 1: Create PDB (requires CDB-level SYSDBA privileges)
-- PDB name is 29 chars: groupb_20251sen015_cropmon_db
-- Oracle Managed Files must be enabled on the CDB for this syntax.
-- If OMF is not enabled, DBA must supply valid FILE_NAME_CONVERT paths.

CREATE PLUGGABLE DATABASE groupb_20251sen015_cropmon_db
  ADMIN USER kevin_admin IDENTIFIED BY kevin;

ALTER PLUGGABLE DATABASE groupb_20251sen015_cropmon_db OPEN;
ALTER PLUGGABLE DATABASE groupb_20251sen015_cropmon_db SAVE STATE;

-- Verify from CDB root:
-- SELECT name, open_mode FROM v$pdbs WHERE name='GROUPB_20251SEN015_CROPMON_DB';
