
-- ============================================================
-- Name       : ISHIMWE Kevin
-- Student ID : 20251SEN015
-- Group      : B
-- Project    : CropMonitor
-- Course     : INSY 8311 - Database Development with PL/SQL
-- Phase      : V - PL/SQL Development
-- File       : 01_cropmonitor_pkg.sql
-- Purpose    : CropMonitor business logic package
-- ============================================================

-- 1. PACKAGE SPECIFICATION
CREATE OR REPLACE PACKAGE PKG_CROPMONITOR AS

    PROCEDURE PR_RECORD_LOSS (
        P_PRODUCTION_ID IN LOSS_RECORD.PRODUCTION_ID%TYPE,
        P_LOSS_CODE     IN LOSS_RECORD.LOSS_CODE%TYPE,
        P_QUANTITY_KG   IN LOSS_RECORD.QUANTITY_KG%TYPE,
        P_MESSAGE       OUT VARCHAR2
    );

    PROCEDURE PR_REFRESH_BATCH_STATS (
        P_BATCH_ID IN IMPORT_BATCH.BATCH_ID%TYPE,
        P_MESSAGE  OUT VARCHAR2
    );

    PROCEDURE PR_REVIEW_PENDING_STAGING (
        P_BATCH_ID      IN STG_CROP_PRODUCTION.BATCH_ID%TYPE,
        P_ROWS_REVIEWED OUT NUMBER,
        P_MESSAGE       OUT VARCHAR2
    );

    FUNCTION FN_TOTAL_HARVEST (
        P_FARM_UNIT_ID IN FARM_UNIT.FARM_UNIT_ID%TYPE
    ) RETURN NUMBER;

    FUNCTION FN_LOSS_PERCENTAGE (
        P_PRODUCTION_ID IN PRODUCTION_RECORD.PRODUCTION_ID%TYPE
    ) RETURN NUMBER;

    FUNCTION FN_BATCH_COMPLETION_PCT (
        P_BATCH_ID IN IMPORT_BATCH.BATCH_ID%TYPE
    ) RETURN NUMBER;

END PKG_CROPMONITOR;
/

SHOW ERRORS PACKAGE PKG_CROPMONITOR;


-- 2. PACKAGE BODY
CREATE OR REPLACE PACKAGE BODY PKG_CROPMONITOR AS

    -- PRIVATE HELPER FUNCTION
    -- Checks whether a loss code exists in LOSS_TYPE.
    FUNCTION FN_VALID_LOSS_CODE (
        P_LOSS_CODE IN LOSS_TYPE.LOSS_CODE%TYPE
    ) RETURN BOOLEAN IS
        V_COUNT NUMBER;
    BEGIN
        SELECT COUNT(*)
        INTO V_COUNT
        FROM LOSS_TYPE
        WHERE LOSS_CODE = P_LOSS_CODE;

        RETURN V_COUNT = 1;

    EXCEPTION
        WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR(
                -20090,
                'Loss-code validation failed: ' || SQLERRM
            );
    END FN_VALID_LOSS_CODE;


    -- PROCEDURE 1: RECORD OR UPDATE A CROP LOSS
    PROCEDURE PR_RECORD_LOSS (
        P_PRODUCTION_ID IN LOSS_RECORD.PRODUCTION_ID%TYPE,
        P_LOSS_CODE     IN LOSS_RECORD.LOSS_CODE%TYPE,
        P_QUANTITY_KG   IN LOSS_RECORD.QUANTITY_KG%TYPE,
        P_MESSAGE       OUT VARCHAR2
    ) IS
        V_COUNT NUMBER;
    BEGIN
        IF P_QUANTITY_KG IS NULL OR P_QUANTITY_KG <= 0 THEN
            RAISE_APPLICATION_ERROR(
                -20001,
                'Loss quantity must be greater than zero.'
            );
        END IF;

        SELECT COUNT(*)
        INTO V_COUNT
        FROM PRODUCTION_RECORD
        WHERE PRODUCTION_ID = P_PRODUCTION_ID;

        IF V_COUNT = 0 THEN
            RAISE_APPLICATION_ERROR(
                -20002,
                'Production record does not exist.'
            );
        END IF;

        IF NOT FN_VALID_LOSS_CODE(P_LOSS_CODE) THEN
            RAISE_APPLICATION_ERROR(
                -20003,
                'Invalid loss code.'
            );
        END IF;

        UPDATE LOSS_RECORD
        SET QUANTITY_KG = P_QUANTITY_KG
        WHERE PRODUCTION_ID = P_PRODUCTION_ID
          AND LOSS_CODE = P_LOSS_CODE;

        IF SQL%ROWCOUNT = 0 THEN
            INSERT INTO LOSS_RECORD (
                PRODUCTION_ID,
                LOSS_CODE,
                QUANTITY_KG
            )
            VALUES (
                P_PRODUCTION_ID,
                P_LOSS_CODE,
                P_QUANTITY_KG
            );
        END IF;

        P_MESSAGE := 'Crop loss recorded successfully.';

    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE BETWEEN -20999 AND -20000 THEN
                RAISE;
            ELSE
                RAISE_APPLICATION_ERROR(
                    -20091,
                    'Unable to record crop loss: ' || SQLERRM
                );
            END IF;
    END PR_RECORD_LOSS;


    -- PROCEDURE 2: REFRESH IMPORT BATCH STATISTICS
    PROCEDURE PR_REFRESH_BATCH_STATS (
        P_BATCH_ID IN IMPORT_BATCH.BATCH_ID%TYPE,
        P_MESSAGE  OUT VARCHAR2
    ) IS
        V_COUNT    NUMBER;
        V_READ     NUMBER;
        V_LOADED   NUMBER;
        V_REJECTED NUMBER;
    BEGIN
        SELECT COUNT(*)
        INTO V_COUNT
        FROM IMPORT_BATCH
        WHERE BATCH_ID = P_BATCH_ID;

        IF V_COUNT = 0 THEN
            RAISE_APPLICATION_ERROR(
                -20005,
                'Import batch does not exist.'
            );
        END IF;

        SELECT COUNT(*)
        INTO V_COUNT
        FROM STG_CROP_PRODUCTION
        WHERE BATCH_ID = P_BATCH_ID;

        IF V_COUNT = 0 THEN
            RAISE_APPLICATION_ERROR(
                -20004,
                'No staging records exist for this batch.'
            );
        END IF;

        SELECT
            COUNT(*),
            NVL(SUM(
                CASE
                    WHEN UPPER(PROCESSING_STATUS) = 'LOADED'
                    THEN 1 ELSE 0
                END
            ), 0),
            NVL(SUM(
                CASE
                    WHEN UPPER(PROCESSING_STATUS) = 'REJECTED'
                    THEN 1 ELSE 0
                END
            ), 0)
        INTO V_READ, V_LOADED, V_REJECTED
        FROM STG_CROP_PRODUCTION
        WHERE BATCH_ID = P_BATCH_ID;

        UPDATE IMPORT_BATCH
        SET ROWS_READ = V_READ,
            ROWS_LOADED = V_LOADED,
            ROWS_REJECTED = V_REJECTED
        WHERE BATCH_ID = P_BATCH_ID;

        P_MESSAGE := 'Import batch statistics refreshed successfully.';

    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE BETWEEN -20999 AND -20000 THEN
                RAISE;
            ELSE
                RAISE_APPLICATION_ERROR(
                    -20092,
                    'Unable to refresh batch statistics: ' || SQLERRM
                );
            END IF;
    END PR_REFRESH_BATCH_STATS;


    -- PROCEDURE 3: REVIEW PENDING STAGING RECORDS
    -- BULK COLLECT processes rows in batches of 100.
    PROCEDURE PR_REVIEW_PENDING_STAGING (
        P_BATCH_ID      IN STG_CROP_PRODUCTION.BATCH_ID%TYPE,
        P_ROWS_REVIEWED OUT NUMBER,
        P_MESSAGE       OUT VARCHAR2
    ) IS
        V_COUNT NUMBER;

        CURSOR C_PENDING IS
            SELECT STAGING_ID
            FROM STG_CROP_PRODUCTION
            WHERE BATCH_ID = P_BATCH_ID
              AND UPPER(NVL(PROCESSING_STATUS, 'PENDING')) = 'PENDING'
            ORDER BY STAGING_ID;

        TYPE T_STAGING_IDS IS TABLE OF
            STG_CROP_PRODUCTION.STAGING_ID%TYPE;

        V_IDS T_STAGING_IDS;

    BEGIN
        P_ROWS_REVIEWED := 0;

        SELECT COUNT(*)
        INTO V_COUNT
        FROM IMPORT_BATCH
        WHERE BATCH_ID = P_BATCH_ID;

        IF V_COUNT = 0 THEN
            RAISE_APPLICATION_ERROR(
                -20006,
                'Import batch does not exist.'
            );
        END IF;

        OPEN C_PENDING;

        LOOP
            FETCH C_PENDING
            BULK COLLECT INTO V_IDS
            LIMIT 100;

            EXIT WHEN V_IDS.COUNT = 0;

            P_ROWS_REVIEWED := P_ROWS_REVIEWED + V_IDS.COUNT;
        END LOOP;

        CLOSE C_PENDING;

        P_MESSAGE := 'Pending staging records reviewed successfully.';

    EXCEPTION
        WHEN OTHERS THEN
            IF C_PENDING%ISOPEN THEN
                CLOSE C_PENDING;
            END IF;

            IF SQLCODE BETWEEN -20999 AND -20000 THEN
                RAISE;
            ELSE
                RAISE_APPLICATION_ERROR(
                    -20093,
                    'Unable to review staging records: ' || SQLERRM
                );
            END IF;
    END PR_REVIEW_PENDING_STAGING;


    -- FUNCTION 1: TOTAL HARVEST FOR A FARM UNIT
    FUNCTION FN_TOTAL_HARVEST (
        P_FARM_UNIT_ID IN FARM_UNIT.FARM_UNIT_ID%TYPE
    ) RETURN NUMBER IS
        V_TOTAL NUMBER;
        V_COUNT NUMBER;
    BEGIN
        SELECT COUNT(*)
        INTO V_COUNT
        FROM FARM_UNIT
        WHERE FARM_UNIT_ID = P_FARM_UNIT_ID;

        IF V_COUNT = 0 THEN
            RAISE_APPLICATION_ERROR(
                -20007,
                'Farm unit does not exist.'
            );
        END IF;

        SELECT NVL(SUM(TOTAL_CROP_HARVEST_KG), 0)
        INTO V_TOTAL
        FROM PRODUCTION_RECORD
        WHERE FARM_UNIT_ID = P_FARM_UNIT_ID;

        RETURN V_TOTAL;

    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE BETWEEN -20999 AND -20000 THEN
                RAISE;
            ELSE
                RAISE_APPLICATION_ERROR(
                    -20094,
                    'Unable to calculate total harvest: ' || SQLERRM
                );
            END IF;
    END FN_TOTAL_HARVEST;


    -- FUNCTION 2: REPORTED LOSS PERCENTAGE
    FUNCTION FN_LOSS_PERCENTAGE (
        P_PRODUCTION_ID IN PRODUCTION_RECORD.PRODUCTION_ID%TYPE
    ) RETURN NUMBER IS
        V_HARVEST NUMBER;
        V_LOSS    NUMBER;
    BEGIN
        SELECT
            NVL(TOTAL_CROP_HARVEST_KG, 0),
            NVL(UTILIZATION_REPORTED_LOSS_KG, 0)
        INTO V_HARVEST, V_LOSS
        FROM PRODUCTION_RECORD
        WHERE PRODUCTION_ID = P_PRODUCTION_ID;

        IF V_HARVEST <= 0 THEN
            RETURN 0;
        END IF;

        RETURN ROUND((V_LOSS / V_HARVEST) * 100, 2);

    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(
                -20008,
                'Production record does not exist.'
            );
        WHEN OTHERS THEN
            IF SQLCODE BETWEEN -20999 AND -20000 THEN
                RAISE;
            ELSE
                RAISE_APPLICATION_ERROR(
                    -20095,
                    'Unable to calculate loss percentage: ' || SQLERRM
                );
            END IF;
    END FN_LOSS_PERCENTAGE;


    -- FUNCTION 3: IMPORT BATCH COMPLETION PERCENTAGE
    FUNCTION FN_BATCH_COMPLETION_PCT (
        P_BATCH_ID IN IMPORT_BATCH.BATCH_ID%TYPE
    ) RETURN NUMBER IS
        V_READ   NUMBER;
        V_LOADED NUMBER;
    BEGIN
        SELECT ROWS_READ, ROWS_LOADED
        INTO V_READ, V_LOADED
        FROM IMPORT_BATCH
        WHERE BATCH_ID = P_BATCH_ID;

        IF V_READ <= 0 THEN
            RETURN 0;
        END IF;

        RETURN ROUND((V_LOADED / V_READ) * 100, 2);

    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(
                -20009,
                'Import batch does not exist.'
            );
        WHEN OTHERS THEN
            IF SQLCODE BETWEEN -20999 AND -20000 THEN
                RAISE;
            ELSE
                RAISE_APPLICATION_ERROR(
                    -20096,
                    'Unable to calculate batch completion: ' || SQLERRM
                );
            END IF;
    END FN_BATCH_COMPLETION_PCT;

END PKG_CROPMONITOR;
/

SHOW ERRORS PACKAGE BODY PKG_CROPMONITOR;
