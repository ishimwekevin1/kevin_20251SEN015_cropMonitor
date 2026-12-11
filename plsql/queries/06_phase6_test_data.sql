-- Student: ISHIMWE Kevin
-- ID: 20251SEN015 | Group B
-- Project: CropMonitor | Phase VI

-- Set test date to Saturday (weekend).
UPDATE PHASE6_RULE_CONFIG
SET TEST_DATE = DATE '2026-12-12'
WHERE CONFIG_ID = 1;

COMMIT;

-- Existing loss records for safe update/delete testing.
SELECT *
FROM LOSS_RECORD
WHERE ROWNUM <= 5;

-- Existing utilization records.
SELECT *
FROM UTILIZATION
WHERE ROWNUM <= 5;

-- Available loss codes.
SELECT * FROM LOSS_TYPE;

-- Available utilization codes.
SELECT * FROM USE_TYPE;