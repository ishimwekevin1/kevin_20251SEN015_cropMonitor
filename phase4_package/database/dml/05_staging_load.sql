
-- CropMonitor Phase IV
-- ISHIMWE Kevin | 20251SEN015 | Group B

MERGE INTO IMPORT_BATCH tgt
USING (
    SELECT 'sas_2024_seasonA_production.csv' AS source_filename,
           'A' AS season_code FROM DUAL
    UNION ALL
    SELECT 'sas_2024_seasonB_production.csv', 'B' FROM DUAL
    UNION ALL
    SELECT 'sas_2024_seasonC_production.csv', 'C' FROM DUAL
) src
ON (
    tgt.source_filename = src.source_filename
    AND tgt.season_code = src.season_code
)
WHEN NOT MATCHED THEN
    INSERT (
        source_filename,
        season_code,
        started_at,
        rows_read,
        rows_loaded,
        rows_rejected,
        batch_status
    )
    VALUES (
        src.source_filename,
        src.season_code,
        SYSTIMESTAMP,
        0,
        0,
        0,
        'STARTED'
    );

COMMIT;
