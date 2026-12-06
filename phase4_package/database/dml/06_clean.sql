
-- ==============================================================
-- File    : database/dml/06_clean.sql
-- Project : CropMonitor
-- Phase   : IV - Staging Data Cleaning
-- Student : ISHIMWE Kevin
-- ID      : 20251SEN015
-- Group   : B
-- ==============================================================

-- Normalize staging processing status.
UPDATE STG_CROP_PRODUCTION
SET PROCESSING_STATUS = UPPER(TRIM(PROCESSING_STATUS))
WHERE PROCESSING_STATUS IS NOT NULL
  AND PROCESSING_STATUS <> UPPER(TRIM(PROCESSING_STATUS));

-- Remove leading and trailing spaces from processing messages.
UPDATE STG_CROP_PRODUCTION
SET PROCESSING_MESSAGE = TRIM(PROCESSING_MESSAGE)
WHERE PROCESSING_MESSAGE IS NOT NULL
  AND PROCESSING_MESSAGE <> TRIM(PROCESSING_MESSAGE);

COMMIT;
