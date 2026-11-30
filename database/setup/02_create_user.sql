-- ============================================================
-- Project: CropMonitor — Rwanda Crop Production & Post-Harvest Loss Monitoring System
-- Student: ISHIMWE Kevin | Student ID: 20251SEN015 | Group: B
-- INSY 8311 — Database Development with PL/SQL
-- NOTE: Run only in the indicated container/privilege context.
-- ============================================================
-- Phase III Task 2: Admin grants (run connected to the new PDB as SYSDBA)
-- The kevin_admin account is created by CREATE PLUGGABLE DATABASE in 01_create_pdb.sql.

ALTER SESSION SET CONTAINER = groupb_20251sen015_cropmon_db;
GRANT DBA TO kevin_admin;

-- Verify in PDB:
-- SELECT username, account_status, default_tablespace, temporary_tablespace
-- FROM dba_users WHERE username='KEVIN_ADMIN';
