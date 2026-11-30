-- ============================================================
-- Project: CropMonitor — Rwanda Crop Production & Post-Harvest Loss Monitoring System
-- Student: ISHIMWE Kevin | Student ID: 20251SEN015 | Group: B
-- INSY 8311 — Database Development with PL/SQL
-- NOTE: Run only in the indicated container/privilege context.
-- ============================================================
-- Phase III Task 3: Tablespaces (run inside the PDB as SYSDBA)
-- Replace directory paths with valid paths on the Oracle host before running.
-- Use Oracle Managed Files syntax (omit DATAFILE names) only if OMF is enabled.

CREATE TABLESPACE cropmon_data
  DATAFILE '/path/to/oracle/data/cropmon_data01.dbf' SIZE 100M
  AUTOEXTEND ON NEXT 10M MAXSIZE 1G;

CREATE TABLESPACE cropmon_idx
  DATAFILE '/path/to/oracle/data/cropmon_idx01.dbf' SIZE 50M
  AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

CREATE TEMPORARY TABLESPACE cropmon_temp
  TEMPFILE '/path/to/oracle/data/cropmon_temp01.dbf' SIZE 50M
  AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

ALTER USER kevin_admin DEFAULT TABLESPACE cropmon_data;
ALTER USER kevin_admin TEMPORARY TABLESPACE cropmon_temp;
ALTER USER kevin_admin QUOTA UNLIMITED ON cropmon_data;
ALTER USER kevin_admin QUOTA UNLIMITED ON cropmon_idx;

-- Oracle admin/DBA may need to adjust paths and permissions for the host.
