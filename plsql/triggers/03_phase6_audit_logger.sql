-- Student: ISHIMWE Kevin
-- ID: 20251SEN015 | Group B
-- Project: CropMonitor | Phase VI

CREATE OR REPLACE PROCEDURE PR_PHASE6_WRITE_AUDIT (
    p_table_name IN VARCHAR2,
    p_operation  IN VARCHAR2,
    p_result     IN VARCHAR2,
    p_details    IN VARCHAR2 DEFAULT NULL
)
IS
    PRAGMA AUTONOMOUS_TRANSACTION;
BEGIN
    INSERT INTO PHASE6_AUDIT_LOG (
        DB_USERNAME,
        ACTION_DATE,
        TABLE_NAME,
        OPERATION,
        RESULT,
        DETAILS
    )
    VALUES (
        SYS_CONTEXT('USERENV', 'SESSION_USER'),
        SYSTIMESTAMP,
        UPPER(p_table_name),
        UPPER(p_operation),
        UPPER(p_result),
        p_details
    );

    COMMIT;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END;
/

SHOW ERRORS PROCEDURE PR_PHASE6_WRITE_AUDIT;