-- ============================================================
-- Project: Rwanda Crop Production and Post-Harvest Loss Monitoring System (CropMonitor)
-- Student: ISHIMWE Kevin | Student ID: 20251SEN015 | Group: B
-- Course: INSY 8311 — Database Development with PL/SQL
-- ============================================================
-- Phase III Task 2 — Run from CDB$ROOT as SYSDBA after creating the PDB.
-- The PDB creation statement creates KEVIN_ADMIN. This script grants DBA
-- inside the student's own PDB; do not run against a shared hosted service.

ALTER SESSION SET CONTAINER = gb_20251sen015_kevin_crop_db;
GRANT DBA TO kevin_admin;

-- Connect separately as KEVIN_ADMIN to the PDB service and verify:
-- SHOW USER
-- SELECT SYS_CONTEXT('USERENV','CON_NAME') AS connected_pdb FROM dual;
-- SELECT username, account_status, default_tablespace, temporary_tablespace
-- FROM user_users;
