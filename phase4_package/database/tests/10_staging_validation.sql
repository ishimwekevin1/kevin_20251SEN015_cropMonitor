
-- ==============================================================
-- File    : database/tests/10_staging_validation.sql
-- Project : CropMonitor
-- Phase   : IV - Staging Validation
-- Student : ISHIMWE Kevin
-- ID      : 20251SEN015
-- Group   : B
-- ==============================================================

-- 1. Staging totals by season and batch.
SELECT
    b.SEASON_CODE,
    b.SOURCE_FILENAME,
    b.BATCH_STATUS,
    b.ROWS_READ,
    b.ROWS_LOADED,
    b.ROWS_REJECTED,
    COUNT(s.STAGING_ID) AS STAGED_ROWS
FROM IMPORT_BATCH b
LEFT JOIN STG_CROP_PRODUCTION s
    ON s.BATCH_ID = b.BATCH_ID
GROUP BY
    b.SEASON_CODE,
    b.SOURCE_FILENAME,
    b.BATCH_STATUS,
    b.ROWS_READ,
    b.ROWS_LOADED,
    b.ROWS_REJECTED
ORDER BY b.SEASON_CODE;

-- 2. Total staging records.
SELECT COUNT(*) AS TOTAL_STAGED_ROWS
FROM STG_CROP_PRODUCTION;

-- 3. Records with empty JSON payloads.
SELECT COUNT(*) AS EMPTY_PAYLOAD_ROWS
FROM STG_CROP_PRODUCTION
WHERE DBMS_LOB.GETLENGTH(RAW_PAYLOAD) = 0;

-- 4. Staging processing status summary.
SELECT
    PROCESSING_STATUS,
    COUNT(*) AS ROW_COUNT
FROM STG_CROP_PRODUCTION
GROUP BY PROCESSING_STATUS
ORDER BY PROCESSING_STATUS;
