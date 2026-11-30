-- ============================================================
-- Project: CropMonitor — Rwanda Crop Production & Post-Harvest Loss Monitoring System
-- Student: ISHIMWE Kevin | Student ID: 20251SEN015 | Group: B
-- INSY 8311 — Database Development with PL/SQL
-- NOTE: Run only in the indicated container/privilege context.
-- ============================================================
-- Phase III Task 6: Verification
-- Run each query in the correct container; screenshot actual output for submission.

-- CDB$ROOT: PDB exists/open
SELECT name, open_mode FROM v$pdbs WHERE name='GROUPB_20251SEN015_CROPMON_DB';

-- Inside the PDB: admin user and tablespace defaults
SELECT username, account_status, default_tablespace, temporary_tablespace
FROM dba_users WHERE username='KEVIN_ADMIN';

-- Inside the PDB: tablespaces
SELECT tablespace_name, contents, status FROM dba_tablespaces
WHERE tablespace_name IN ('CROPMON_DATA','CROPMON_IDX','CROPMON_TEMP');

-- Inside the PDB: datafile/tempfile sizes and autoextend
SELECT tablespace_name, file_name, bytes/1024/1024 AS size_mb,
       autoextensible, maxbytes/1024/1024 AS max_mb, increment_by
FROM dba_data_files WHERE tablespace_name IN ('CROPMON_DATA','CROPMON_IDX');

SELECT tablespace_name, file_name, bytes/1024/1024 AS size_mb,
       autoextensible, maxbytes/1024/1024 AS max_mb, increment_by
FROM dba_temp_files WHERE tablespace_name='CROPMON_TEMP';

-- CDB$ROOT: archive mode
SELECT log_mode FROM v$database;

-- EM Express port: student ID suffix is 15; target port is 5515 if supported.
-- Configure only on your own/local CDB or an authorized lab instance.
