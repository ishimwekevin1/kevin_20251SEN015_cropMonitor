-- ============================================================
-- Project: Rwanda Crop Production and Post-Harvest Loss Monitoring System (CropMonitor)
-- Student: ISHIMWE Kevin | Student ID: 20251SEN015 | Group: B
-- Course: INSY 8311 — Database Development with PL/SQL
-- ============================================================
-- Phase III Task 6 — Run each query in its correct container/privilege context.
-- Capture genuine output screenshots; do not fabricate or substitute screenshots.

-- CDB$ROOT: confirm PDB exists and is open.
SELECT name, open_mode
FROM v$pdbs
WHERE name = 'GB_20251SEN015_KEVIN_CROP_DB';

-- Inside the PDB as an account allowed to inspect DBA_USERS:
SELECT username, account_status, default_tablespace, temporary_tablespace
FROM dba_users
WHERE username = 'KEVIN_ADMIN';

-- Inside the PDB: tablespaces.
SELECT tablespace_name, contents, status
FROM dba_tablespaces
WHERE tablespace_name IN ('CROPMON_DATA','CROPMON_IDX','CROPMON_TEMP');

-- Inside the PDB: permanent datafiles and autoextend settings.
SELECT tablespace_name, file_name, bytes/1024/1024 AS size_mb,
       autoextensible, maxbytes/1024/1024 AS max_mb
FROM dba_data_files
WHERE tablespace_name IN ('CROPMON_DATA','CROPMON_IDX');

-- Inside the PDB: temporary file and autoextend settings.
SELECT tablespace_name, file_name, bytes/1024/1024 AS size_mb,
       autoextensible, maxbytes/1024/1024 AS max_mb
FROM dba_temp_files
WHERE tablespace_name = 'CROPMON_TEMP';

-- CDB$ROOT: archive log mode (CDB-wide).
SELECT log_mode FROM v$database;

-- EM Express port for student ID suffix 15 is 5515, if supported.
-- Run the following separately in the authorized PDB as an appropriately
-- privileged account; do not treat a successful command as a screenshot:
-- EXEC DBMS_XDB_CONFIG.SETHTTPSPORT(5515);
-- SELECT DBMS_XDB_CONFIG.GETHTTPSPORT() AS https_port FROM dual;
-- Alternative if EM Express is unavailable: instructor-approved SQL Developer DBA panel.
