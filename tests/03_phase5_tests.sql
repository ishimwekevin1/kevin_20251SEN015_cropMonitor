
-- ==============================================================
-- File    : tests/03_phase5_tests.sql
-- Name    : ISHIMWE Kevin
-- Student : 20251SEN015
-- Group   : B
-- Project : CropMonitor
-- Phase   : V - PL/SQL Development
-- Purpose : Test package procedures, functions and rollback.
-- ==============================================================

SET SERVEROUTPUT ON;

SAVEPOINT PHASE5_TEST_START;

DECLARE
    v_production_id  PRODUCTION_RECORD.PRODUCTION_ID%TYPE;
    v_farm_unit_id   FARM_UNIT.FARM_UNIT_ID%TYPE;
    v_loss_code      LOSS_TYPE.LOSS_CODE%TYPE;
    v_batch_id       STG_CROP_PRODUCTION.BATCH_ID%TYPE;

    v_message        VARCHAR2(4000);
    v_rows_reviewed  NUMBER;
    v_result         NUMBER;

BEGIN
    -- Get valid IDs from existing project data.
    SELECT MIN(PRODUCTION_ID), MIN(FARM_UNIT_ID)
    INTO v_production_id, v_farm_unit_id
    FROM PRODUCTION_RECORD;

    SELECT MIN(LOSS_CODE)
    INTO v_loss_code
    FROM LOSS_TYPE;

    SELECT MIN(BATCH_ID)
    INTO v_batch_id
    FROM STG_CROP_PRODUCTION;

    DBMS_OUTPUT.PUT_LINE('====================================');
    DBMS_OUTPUT.PUT_LINE('PHASE V - PACKAGE TEST RESULTS');
    DBMS_OUTPUT.PUT_LINE('====================================');

    -- TEST 1: PR_RECORD_LOSS - valid input.
    BEGIN
        PKG_CROPMONITOR.PR_RECORD_LOSS(
            v_production_id,
            v_loss_code,
            1,
            v_message
        );
        DBMS_OUTPUT.PUT_LINE('TEST 1 - Record loss: PASS');
        DBMS_OUTPUT.PUT_LINE('Actual: ' || v_message);
        DBMS_OUTPUT.PUT_LINE('Expected: Valid loss accepted.');
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('TEST 1 - Record loss: FAIL');
            DBMS_OUTPUT.PUT_LINE('Actual: ' || SQLERRM);
    END;

    -- TEST 2: PR_RECORD_LOSS - invalid quantity.
    BEGIN
        PKG_CROPMONITOR.PR_RECORD_LOSS(
            v_production_id,
            v_loss_code,
            0,
            v_message
        );
        DBMS_OUTPUT.PUT_LINE('TEST 2 - Zero quantity: FAIL');
        DBMS_OUTPUT.PUT_LINE('Expected: Invalid quantity rejected.');
        DBMS_OUTPUT.PUT_LINE('Actual: ' || v_message);
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('TEST 2 - Zero quantity: PASS');
            DBMS_OUTPUT.PUT_LINE('Expected: Invalid quantity rejected.');
            DBMS_OUTPUT.PUT_LINE('Actual: ' || SQLERRM);
    END;

    -- TEST 3: PR_RECORD_LOSS - nonexistent production ID.
    BEGIN
        PKG_CROPMONITOR.PR_RECORD_LOSS(
            -999999999,
            v_loss_code,
            1,
            v_message
        );
        DBMS_OUTPUT.PUT_LINE('TEST 3 - Invalid production ID: FAIL');
        DBMS_OUTPUT.PUT_LINE('Actual: ' || v_message);
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('TEST 3 - Invalid production ID: PASS');
            DBMS_OUTPUT.PUT_LINE('Expected: Unknown production rejected.');
            DBMS_OUTPUT.PUT_LINE('Actual: ' || SQLERRM);
    END;

    -- TEST 4: FN_TOTAL_HARVEST - valid farm unit.
    BEGIN
        v_result := PKG_CROPMONITOR.FN_TOTAL_HARVEST(v_farm_unit_id);
        DBMS_OUTPUT.PUT_LINE('TEST 4 - Total harvest: PASS');
        DBMS_OUTPUT.PUT_LINE('Actual harvest: ' || NVL(TO_CHAR(v_result), 'NULL'));
        DBMS_OUTPUT.PUT_LINE('Expected: Numeric harvest result.');
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('TEST 4 - Total harvest: FAIL - ' || SQLERRM);
    END;

    -- TEST 5: FN_LOSS_PERCENTAGE - valid production record.
    BEGIN
        v_result := PKG_CROPMONITOR.FN_LOSS_PERCENTAGE(v_production_id);
        DBMS_OUTPUT.PUT_LINE('TEST 5 - Loss percentage: PASS');
        DBMS_OUTPUT.PUT_LINE('Actual percentage: ' || NVL(TO_CHAR(v_result), 'NULL'));
        DBMS_OUTPUT.PUT_LINE('Expected: Numeric percentage or NULL.');
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('TEST 5 - Loss percentage: FAIL - ' || SQLERRM);
    END;

    -- TEST 6: FN_BATCH_COMPLETION_PCT - valid batch.
    BEGIN
        v_result := PKG_CROPMONITOR.FN_BATCH_COMPLETION_PCT(v_batch_id);
        DBMS_OUTPUT.PUT_LINE('TEST 6 - Batch completion: PASS');
        DBMS_OUTPUT.PUT_LINE('Actual percentage: ' || NVL(TO_CHAR(v_result), 'NULL'));
        DBMS_OUTPUT.PUT_LINE('Expected: Numeric completion percentage.');
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('TEST 6 - Batch completion: FAIL - ' || SQLERRM);
    END;

    -- TEST 7: PR_REFRESH_BATCH_STATS - valid batch.
    BEGIN
        PKG_CROPMONITOR.PR_REFRESH_BATCH_STATS(
            v_batch_id,
            v_message
        );
        DBMS_OUTPUT.PUT_LINE('TEST 7 - Refresh batch statistics: PASS');
        DBMS_OUTPUT.PUT_LINE('Actual: ' || v_message);
        DBMS_OUTPUT.PUT_LINE('Expected: Batch statistics refreshed.');
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('TEST 7 - Refresh batch statistics: FAIL');
            DBMS_OUTPUT.PUT_LINE('Actual: ' || SQLERRM);
    END;

    -- TEST 8: PR_REVIEW_PENDING_STAGING - explicit cursor/bulk review.
    BEGIN
        PKG_CROPMONITOR.PR_REVIEW_PENDING_STAGING(
            v_batch_id,
            v_rows_reviewed,
            v_message
        );
        DBMS_OUTPUT.PUT_LINE('TEST 8 - Review pending staging: PASS');
        DBMS_OUTPUT.PUT_LINE('Rows reviewed: ' || v_rows_reviewed);
        DBMS_OUTPUT.PUT_LINE('Actual: ' || v_message);
        DBMS_OUTPUT.PUT_LINE('Expected: Pending rows reviewed.');
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('TEST 8 - Review pending staging: FAIL');
            DBMS_OUTPUT.PUT_LINE('Actual: ' || SQLERRM);
    END;

    -- TEST 9: FN_TOTAL_HARVEST - invalid farm unit.
    BEGIN
        v_result := PKG_CROPMONITOR.FN_TOTAL_HARVEST(-999999999);
        DBMS_OUTPUT.PUT_LINE('TEST 9 - Invalid farm unit: FAIL');
        DBMS_OUTPUT.PUT_LINE('Expected: Invalid ID rejected.');
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('TEST 9 - Invalid farm unit: PASS');
            DBMS_OUTPUT.PUT_LINE('Actual: ' || SQLERRM);
    END;

    -- TEST 10: FN_BATCH_COMPLETION_PCT - invalid batch.
    BEGIN
        v_result := PKG_CROPMONITOR.FN_BATCH_COMPLETION_PCT(-999999999);
        DBMS_OUTPUT.PUT_LINE('TEST 10 - Invalid batch: FAIL');
        DBMS_OUTPUT.PUT_LINE('Expected: Invalid ID rejected.');
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('TEST 10 - Invalid batch: PASS');
            DBMS_OUTPUT.PUT_LINE('Actual: ' || SQLERRM);
    END;

    DBMS_OUTPUT.PUT_LINE('====================================');
    DBMS_OUTPUT.PUT_LINE('ROLLBACK TEST CHANGES');
    DBMS_OUTPUT.PUT_LINE('====================================');

    ROLLBACK TO PHASE5_TEST_START;

    DBMS_OUTPUT.PUT_LINE('Rollback executed. Test DML changes were undone.');

EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK TO PHASE5_TEST_START;
        DBMS_OUTPUT.PUT_LINE('TEST SCRIPT ERROR: ' || SQLERRM);
        DBMS_OUTPUT.PUT_LINE('Test changes rolled back.');
END;
/
