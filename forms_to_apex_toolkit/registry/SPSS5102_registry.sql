-- =============================================================================
-- SPSS5102 - migration registry rows (scripts/create_migration_registry.sql)
-- Form    : SPSS5102.fmb (ربط البيان بأذونات التسليم)
-- Author  : Claude Code
-- Date    : 2026-12-16
-- Version : 1.0 (package SPSS5102 version 001, LOV_APX 060 unchanged)
-- app_id 203530 = the SPSS application built from f345. Re-runnable: deletes the form's rows first.
-- NOT executed (CLAUDE.md 6.10).
-- =============================================================================
SET DEFINE OFF

DELETE FROM mig_object_map    WHERE form_name = 'SPSS5102';
DELETE FROM mig_form_registry WHERE form_name = 'SPSS5102';

INSERT INTO mig_form_registry
    (form_name, forms_app, subsystem, app_id, page_from, page_to, page_alias,
     package_name, complexity, status, owner, business_owner, notes)
VALUES
    ('SPSS5102', 'SPSS', 'SPSS', 203530, 5102, 5102, 'SPSS5102',
     'SPSS5102', 'MEDIUM', 'DESIGN', NULL, NULL,
     'ربط البيان بأذونات التسليم (DECLARATIONS key + DO_NBR search + SEA_DLVY_ORDERS / SEA_DLVY_ITEMS read only, ATTACH + Mawani) - page 5102; package SPSS5102 001 not compiled');

DECLARE
    PROCEDURE m (p_type    VARCHAR2, p_name   VARCHAR2, p_comp  VARCHAR2, p_comp_name VARCHAR2,
                 p_page    NUMBER,   p_member VARCHAR2, p_status VARCHAR2, p_notes   VARCHAR2)
    IS
    BEGIN
        INSERT INTO mig_object_map
            (form_name, forms_object_type, forms_object_name, apex_comp_type,
             apex_comp_name, page_id, plsql_member, status, notes)
        VALUES ('SPSS5102', p_type, p_name, p_comp, p_comp_name, p_page, p_member, p_status, p_notes);
    END m;
BEGIN
    m('BLOCK', 'DECLARATIONS', 'REGION', 'DECLARATIONS', 5102, 'SPSS5102.P0_PAGE_PK_CHECK', 'MAPPED', 'query-only Form region, ROWID key = P0_PAGE_PK');
    m('ITEM', 'DECLARATIONS.DCLTN_NBR', 'ITEM', 'P5102_DCLTN_NBR', 5102, 'SPSS5102.DCLTN_NBR_VALIDATION', 'MAPPED', 'Popup LOV SPSS5102_DECLARATIONS (LOV_APX.LOV_DIRECTION_DECLARATIONS) - D2 / D3');
    m('ITEM', 'DECLARATIONS.DCLTN_DT', 'ITEM', 'P5102_DCLTN_DT', 5102, 'SPSS5102.DCLTN_DT_VALIDATION', 'MAPPED', 'locked Hijri text, Additional Output');
    m('ITEM', 'DECLARATIONS.DCLTN_BUT', 'LOV', 'SPSS5102_DECLARATIONS', 5102, NULL, 'MAPPED', 'Popup LOV button');
    m('PROGRAM_UNIT', 'LOV_DCLTN (CALL_FORM LOV_DCLTN)', 'LOV', 'SPSS5102_DECLARATIONS', 5102, 'LOV_APX.LOV_DIRECTION_DECLARATIONS', 'MAPPED', 'DCLTN_DT Additional Output');
    m('TRIGGER', 'DCLTN_NBR.KEY-NEXT-ITEM / DECLARATIONS.POST-BLOCK', 'PROCESS', 'DECLARATIONS EXECUTE-QUERY', 5102, 'SPSS5102.DCLTN_EXECUTE_QUERY', 'MAPPED', 'button EXECUTE_QUERY / Enter');
    m('TRIGGER', 'SEA_DLVY_ORDERS.PRE-QUERY', 'PROCESS', 'SEA_DLVY_ORDERS EXECUTE-QUERY', 5102, 'SPSS5102.ORDERS_EXECUTE_QUERY', 'MAPPED', 'region ORDER_SEARCH DO_NBR / DO_ISS_DT, validation DO_NBR_VALIDATION - D4 / D8');
    m('BLOCK', 'SEA_DLVY_ORDERS', 'REGION', 'SEA_DLVY_ORDERS', 5102, 'SPSS5102.ORDER_PK_CHECK', 'MAPPED', 'read-only IG in RDS, link column = P5102_ORDER_PK, U_DO as text');
    m('ITEM', 'SEA_DLVY_ORDERS.U_DO', 'PROCESS', 'ATTACH', 5102, 'SPSS5102.ATTACH_DECLARATION', 'MAPPED', 'button ربط + confirm - D1 / D5 / D6');
    m('TRIGGER', 'FORM.POST-DATABASE-COMMIT', 'PROCESS', 'ATTACH', 5102, 'SPSS5102.ATTACH_DECLARATION', 'MAPPED', 'Mawani after SAVEPOINT - D7');
    m('BLOCK', 'SEA_DLVY_ITEMS', 'REGION', 'SEA_DLVY_ITEMS', 5102, NULL, 'MAPPED', 'read-only IG in RDS, items of the current order');
    m('ITEM', 'DECLARATIONS.U_T / DCLTN_NBR_OLD / DCLTN_DT_OLD', 'NONE', NULL, NULL, NULL, 'MAPPED', 'not on a canvas');
    m('PROGRAM_UNIT', 'EXEC_FUNS / ADJ_FUNS', 'NONE', NULL, NULL, NULL, 'MAPPED', 'NULL in the form: no functions');
END;
/
