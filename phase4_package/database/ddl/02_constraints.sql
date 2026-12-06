
-- ==============================================================
-- SECTION C: APPLY THE EIGHT PLANNED FOREIGN KEY DELETE RULES
-- Safe to rerun. Does not recreate tables or reload data.
-- Existing FKs are identified by child column and parent table.
-- If the rule is already correct, the FK is not dropped/re-added.
-- ==============================================================

DECLARE
    PROCEDURE ensure_fk (
        p_child_table  IN VARCHAR2,
        p_child_column IN VARCHAR2,
        p_parent_table IN VARCHAR2,
        p_parent_column IN VARCHAR2,
        p_fk_name      IN VARCHAR2,
        p_delete_rule  IN VARCHAR2
    ) IS
        v_constraint_name USER_CONSTRAINTS.CONSTRAINT_NAME%TYPE;
        v_delete_rule     USER_CONSTRAINTS.DELETE_RULE%TYPE;
        v_count           PLS_INTEGER := 0;
    BEGIN
        -- Find the existing single-column FK using its relationship.
        FOR r IN (
            SELECT c.CONSTRAINT_NAME, c.DELETE_RULE
            FROM USER_CONSTRAINTS c
            JOIN USER_CONS_COLUMNS cc
              ON cc.CONSTRAINT_NAME = c.CONSTRAINT_NAME
             AND cc.TABLE_NAME = c.TABLE_NAME
            JOIN USER_CONSTRAINTS p
              ON p.CONSTRAINT_NAME = c.R_CONSTRAINT_NAME
            WHERE c.CONSTRAINT_TYPE = 'R'
              AND c.TABLE_NAME = UPPER(p_child_table)
              AND cc.COLUMN_NAME = UPPER(p_child_column)
              AND p.TABLE_NAME = UPPER(p_parent_table)
              AND (
                  SELECT COUNT(*)
                  FROM USER_CONS_COLUMNS x
                  WHERE x.CONSTRAINT_NAME = c.CONSTRAINT_NAME
                    AND x.TABLE_NAME = c.TABLE_NAME
              ) = 1
        ) LOOP
            v_count := v_count + 1;
            v_constraint_name := r.CONSTRAINT_NAME;
            v_delete_rule := r.DELETE_RULE;
        END LOOP;

        IF v_count > 1 THEN
            RAISE_APPLICATION_ERROR(
                -20051,
                'Multiple matching FKs found for '
                || p_child_table || '.' || p_child_column
            );
        END IF;

        IF v_count = 1 AND v_delete_rule = UPPER(p_delete_rule) THEN

            -- Rule is already correct: do not drop or recreate it.
            -- Rename only when necessary to apply the planned name.
            IF v_constraint_name <> UPPER(p_fk_name) THEN
                EXECUTE IMMEDIATE
                    'ALTER TABLE '
                    || DBMS_ASSERT.SIMPLE_SQL_NAME(UPPER(p_child_table))
                    || ' RENAME CONSTRAINT '
                    || DBMS_ASSERT.SIMPLE_SQL_NAME(v_constraint_name)
                    || ' TO '
                    || DBMS_ASSERT.SIMPLE_SQL_NAME(UPPER(p_fk_name));

                DBMS_OUTPUT.PUT_LINE(
                    'RENAMED (rule already correct): ' || p_fk_name
                );
            ELSE
                DBMS_OUTPUT.PUT_LINE('ALREADY CORRECT: ' || p_fk_name);
            END IF;

        ELSE
            -- Drop only the matching FK that needs a different rule.
            IF v_count = 1 THEN
                EXECUTE IMMEDIATE
                    'ALTER TABLE '
                    || DBMS_ASSERT.SIMPLE_SQL_NAME(UPPER(p_child_table))
                    || ' DROP CONSTRAINT '
                    || DBMS_ASSERT.SIMPLE_SQL_NAME(v_constraint_name);

                DBMS_OUTPUT.PUT_LINE(
                    'DROPPED incorrect rule: ' || v_constraint_name
                );
            END IF;

            -- Add the required FK.
            EXECUTE IMMEDIATE
                'ALTER TABLE '
                || DBMS_ASSERT.SIMPLE_SQL_NAME(UPPER(p_child_table))
                || ' ADD CONSTRAINT '
                || DBMS_ASSERT.SIMPLE_SQL_NAME(UPPER(p_fk_name))
                || ' FOREIGN KEY ('
                || DBMS_ASSERT.SIMPLE_SQL_NAME(UPPER(p_child_column))
                || ') REFERENCES '
                || DBMS_ASSERT.SIMPLE_SQL_NAME(UPPER(p_parent_table))
                || ' ('
                || DBMS_ASSERT.SIMPLE_SQL_NAME(UPPER(p_parent_column))
                || ') ON DELETE '
                || CASE UPPER(p_delete_rule)
                     WHEN 'CASCADE' THEN 'CASCADE'
                     WHEN 'SET NULL' THEN 'SET NULL'
                     ELSE
                         RAISE_APPLICATION_ERROR(
                             -20052, 'Unsupported delete rule'
                         )
                   END;

            DBMS_OUTPUT.PUT_LINE(
                'CREATED: ' || p_fk_name
                || ' ON DELETE ' || UPPER(p_delete_rule)
            );
        END IF;
    END ensure_fk;

BEGIN
    ensure_fk(
        'PLOT', 'FARM_UNIT_ID',
        'FARM_UNIT', 'FARM_UNIT_ID',
        'FK_PLOT_FARM_UNIT', 'CASCADE'
    );

    ensure_fk(
        'PLOT_CROP', 'PLOT_ID',
        'PLOT', 'PLOT_ID',
        'FK_PLOT_CROP_PLOT', 'CASCADE'
    );

    ensure_fk(
        'UTILIZATION', 'PRODUCTION_ID',
        'PRODUCTION_RECORD', 'PRODUCTION_ID',
        'FK_UTILIZATION_PRODUCTION_RECORD', 'CASCADE'
    );

    ensure_fk(
        'LOSS_RECORD', 'PRODUCTION_ID',
        'PRODUCTION_RECORD', 'PRODUCTION_ID',
        'FK_LOSS_RECORD_PRODUCTION_RECORD', 'CASCADE'
    );

    ensure_fk(
        'IMPORT_REJECT', 'BATCH_ID',
        'IMPORT_BATCH', 'BATCH_ID',
        'FK_IMPORT_REJECT_IMPORT_BATCH', 'CASCADE'
    );

    ensure_fk(
        'CROP', 'CATEGORY_ID',
        'CROP_CATEGORY', 'CATEGORY_ID',
        'FK_CROP_CROP_CATEGORY', 'SET NULL'
    );

    ensure_fk(
        'FARM_UNIT', 'STRATUM_ID',
        'STRATUM', 'STRATUM_ID',
        'FK_FARM_UNIT_STRATUM', 'SET NULL'
    );

    ensure_fk(
        'FARM_UNIT', 'FARM_TYPE_ID',
        'FARM_TYPE', 'FARM_TYPE_ID',
        'FK_FARM_UNIT_FARM_TYPE', 'SET NULL'
    );
END;
/
