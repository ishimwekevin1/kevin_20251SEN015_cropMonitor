
-- ==============================================================
-- File    : database/dml/07_load_tables.sql
-- Project : CropMonitor
-- Phase   : IV - Controlled Production Load
-- Student : ISHIMWE Kevin
-- ID      : 20251SEN015
-- Group   : B
--
-- Purpose:
-- Assess staged records before loading production tables.
--
-- SAFETY:
-- Existing Phase II/III production data must be preserved.
-- Do not insert records until source-to-target mappings and
-- duplicate checks have been established.
-- ==============================================================

-- 1. Count staged records available for processing.
SELECT
    COUNT(*) AS AVAILABLE_STAGING_ROWS
FROM STG_CROP_PRODUCTION;

-- 2. Review staging batches and their statuses.
SELECT
    b.BATCH_ID,
    b.SEASON_CODE,
    b.SOURCE_FILENAME,
    b.BATCH_STATUS,
    COUNT(s.STAGING_ID) AS STAGED_ROWS
FROM IMPORT_BATCH b
LEFT JOIN STG_CROP_PRODUCTION s
    ON s.BATCH_ID = b.BATCH_ID
GROUP BY
    b.BATCH_ID,
    b.SEASON_CODE,
    b.SOURCE_FILENAME,
    b.BATCH_STATUS
ORDER BY b.SEASON_CODE;

-- 3. Review existing production records.
SELECT
    COUNT(*) AS EXISTING_PRODUCTION_RECORDS
FROM PRODUCTION_RECORD;

-- 4. Explicitly report the production-load decision.
SELECT
    CASE
        WHEN EXISTS (
            SELECT 1
            FROM STG_CROP_PRODUCTION
        )
        THEN 'LOAD DEFERRED - SOURCE MAPPING AND DUPLICATE RECONCILIATION REQUIRED'
        ELSE 'NO STAGING RECORDS AVAILABLE'
    END AS LOAD_DECISION
FROM DUAL;

-- No INSERT, UPDATE, or DELETE is performed by this script.
-- Existing production records and audit history are preserved.
