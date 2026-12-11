
-- ============================================================
-- File: 00_phase6_environment.sql
-- Name: ISHIMWE Kevin
-- Student ID: 20251SEN015
-- Group: B
-- Project: CropMonitor
-- Phase VI: Environment and Privilege Check
-- ============================================================

-- 1. Confirm database connection and schema.
SELECT
    USER AS SCHEMA_USER,
    SYS_CONTEXT('USERENV', 'DB_NAME') AS DATABASE_NAME,
    SYS_CONTEXT('USERENV', 'SERVICE_NAME') AS SERVICE_NAME,
    SYS_CONTEXT('USERENV', 'CON_NAME') AS CONTAINER_NAME
FROM DUAL;

-- 2. Check available privileges.
SELECT PRIVILEGE
FROM SESSION_PRIVS
WHERE PRIVILEGE IN (
    'CREATE TABLE',
    'CREATE TRIGGER',
    'CREATE PROCEDURE',
    'CREATE SEQUENCE',
    'ALTER SESSION',
    'SELECT ANY DICTIONARY'
)
ORDER BY PRIVILEGE;

-- 3. List existing project tables.
SELECT TABLE_NAME
FROM USER_TABLES
ORDER BY TABLE_NAME;

-- 4. Check existing triggers and PL/SQL objects.
SELECT OBJECT_NAME, OBJECT_TYPE, STATUS
FROM USER_OBJECTS
WHERE OBJECT_TYPE IN (
    'TRIGGER',
    'PROCEDURE',
    'FUNCTION',
    'PACKAGE'
)
ORDER BY OBJECT_TYPE, OBJECT_NAME;
