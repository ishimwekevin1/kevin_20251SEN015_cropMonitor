-- ============================================================
-- Project: CropMonitor — Rwanda Crop Production & Post-Harvest Loss Monitoring System
-- Student: ISHIMWE Kevin | Student ID: 20251SEN015 | Group: B
-- INSY 8311 — Database Development with PL/SQL
-- NOTE: Run only in the indicated container/privilege context.
-- ============================================================
-- Phase III Task 4: Archive log mode
-- Run checks in CDB$ROOT as an account with access to V$DATABASE.
SELECT log_mode FROM v$database;

-- ARCHIVELOG is a CDB-level mode, not a per-PDB setting. All PDBs in a CDB
-- share the redo/archiving configuration of the container database. Enabling
-- ARCHIVELOG requires SYSDBA privileges and a CDB restart. Do not change the
-- shared FreeSQL server's archive mode. On a personal/local Oracle installation,
-- follow the Oracle documented shutdown, mount, ALTER DATABASE ARCHIVELOG, and
-- open sequence only if permitted and backed up.
