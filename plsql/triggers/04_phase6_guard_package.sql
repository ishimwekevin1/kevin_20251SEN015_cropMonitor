-- Student: ISHIMWE Kevin
-- ID: 20251SEN015 | Group B
-- Project: CropMonitor | Phase VI

CREATE OR REPLACE PACKAGE PKG_PHASE6_GUARD AS
    PROCEDURE CHECK_OPERATION(
        p_table_name IN VARCHAR2,
        p_operation  IN VARCHAR2
    );
END PKG_PHASE6_GUARD;
/

CREATE OR REPLACE PACKAGE BODY PKG_PHASE6_GUARD AS

    PROCEDURE CHECK_OPERATION(
        p_table_name IN VARCHAR2,
        p_operation  IN VARCHAR2
    )
    IS
        v_date DATE;
        v_restricted NUMBER;
        v_message VARCHAR2(1000);
    BEGIN
        v_date := FN_PHASE6_EFFECTIVE_DATE();
        v_restricted := FN_PHASE6_IS_RESTRICTED_DAY(v_date);

        IF v_restricted = 1 THEN
            v_message := 'DENIED: ' || UPPER(p_operation) ||
                         ' on ' || UPPER(p_table_name) ||
                         ' is not permitted on weekdays or public holidays.';

            PR_PHASE6_WRITE_AUDIT(
                p_table_name,
                p_operation,
                'DENIED',
                v_message
            );

            RAISE_APPLICATION_ERROR(-20060, v_message);
        ELSE
            PR_PHASE6_WRITE_AUDIT(
                p_table_name,
                p_operation,
                'ALLOWED',
                'Operation permitted on ' || TO_CHAR(v_date, 'YYYY-MM-DD')
            );
        END IF;
    END CHECK_OPERATION;

END PKG_PHASE6_GUARD;
/

SHOW ERRORS PACKAGE PKG_PHASE6_GUARD;
SHOW ERRORS PACKAGE BODY PKG_PHASE6_GUARD;