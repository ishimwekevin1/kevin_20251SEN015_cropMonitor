-- Student: ISHIMWE Kevin
-- ID: 20251SEN015 | Group B
-- Project: CropMonitor | Phase VI

CREATE OR REPLACE FUNCTION FN_PHASE6_EFFECTIVE_DATE
RETURN DATE
IS
    v_date DATE;
BEGIN
    SELECT NVL(TEST_DATE, TRUNC(SYSDATE))
    INTO v_date
    FROM PHASE6_RULE_CONFIG
    WHERE CONFIG_ID = 1;

    RETURN TRUNC(v_date);
END;
/

CREATE OR REPLACE FUNCTION FN_PHASE6_IS_RESTRICTED_DAY (
    p_date IN DATE
)
RETURN NUMBER
IS
    v_day VARCHAR2(3);
    v_holiday_count NUMBER;
BEGIN
    -- Monday to Friday are restricted.
    v_day := TO_CHAR(TRUNC(p_date), 'DY', 'NLS_DATE_LANGUAGE=ENGLISH');

    IF v_day NOT IN ('SAT', 'SUN') THEN
        RETURN 1;
    END IF;

    -- Any date recorded in HOLIDAYS is also restricted.
    SELECT COUNT(*)
    INTO v_holiday_count
    FROM HOLIDAYS
    WHERE HOLIDAY_DATE >= TRUNC(p_date)
      AND HOLIDAY_DATE < TRUNC(p_date) + 1;

    IF v_holiday_count > 0 THEN
        RETURN 1;
    END IF;

    RETURN 0;
END;
/

SHOW ERRORS FUNCTION FN_PHASE6_EFFECTIVE_DATE;
SHOW ERRORS FUNCTION FN_PHASE6_IS_RESTRICTED_DAY;