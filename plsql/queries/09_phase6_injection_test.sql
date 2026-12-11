-- Student: ISHIMWE Kevin
-- ID: 20251SEN015 | Group B
-- Project: CropMonitor | Phase VI

SET SERVEROUTPUT ON;

DECLARE
    v_input VARCHAR2(100) := ''' OR 1=1 --';
    v_count NUMBER;
BEGIN
    SELECT COUNT(*)
    INTO v_count
    FROM LOSS_TYPE
    WHERE LOSS_CODE = v_input;

    DBMS_OUTPUT.PUT_LINE('Malicious input treated as data.');
    DBMS_OUTPUT.PUT_LINE('Matching records: ' || v_count);
END;
/

-- Show available privileges for the access-control report.
SELECT PRIVILEGE
FROM SESSION_PRIVS
ORDER BY PRIVILEGE;