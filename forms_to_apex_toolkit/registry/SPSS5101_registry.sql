-- =============================================================================
-- SPSS5101 - migration registry rows (scripts/create_migration_registry.sql)
-- Form    : SPSS5101.fmb (فصل البيان عن أذونات التسليم - module SPSS5101_PROD)
-- Author  : Claude Code
-- Date    : 2026-12-16
-- Version : 1.0 (package SPSS5101 version 001, LOV_APX 060 unchanged)
-- app_id 203530 = the SPSS application built from f345. Re-runnable: deletes the form's rows first.
-- NOT executed (CLAUDE.md 6.10).
-- =============================================================================
SET DEFINE OFF

DELETE FROM mig_object_map    WHERE form_name = 'SPSS5101';
DELETE FROM mig_form_registry WHERE form_name = 'SPSS5101';

INSERT INTO mig_form_registry
    (form_name, forms_app, subsystem, app_id, page_from, page_to, page_alias,
     package_name, complexity, status, owner, business_owner, notes)
VALUES
    ('SPSS5101', 'SPSS', 'SPSS', 203530, 5101, 5101, 'SPSS5101',
     'SPSS5101', 'MEDIUM', 'DESIGN', NULL, NULL,
     'فصل البيان عن أذونات التسليم (DECLARATIONS key + SEA_DLVY_ORDERS / SEA_DLVY_ITEMS read only, DETACH + DELETE_DO_NBR) - page 5101; package SPSS5101 001 not compiled');

DECLARE
    PROCEDURE m (p_type    VARCHAR2, p_name   VARCHAR2, p_comp  VARCHAR2, p_comp_name VARCHAR2,
                 p_page    NUMBER,   p_member VARCHAR2, p_status VARCHAR2, p_notes   VARCHAR2)
    IS
    BEGIN
        INSERT INTO mig_object_map
            (form_name, forms_object_type, forms_object_name, apex_comp_type,
             apex_comp_name, page_id, plsql_member, status, notes)
        VALUES ('SPSS5101', p_type, p_name, p_comp, p_comp_name, p_page, p_member, p_status, p_notes);
    END m;
BEGIN
    m('BLOCK', 'DECLARATIONS', 'REGION', 'DECLARATIONS', 5101, 'SPSS5101.P0_PAGE_PK_CHECK', 'MAPPED', 'query-only Form region, ROWID key = P0_PAGE_PK');
    m('ITEM', 'DECLARATIONS.DCLTN_NBR', 'ITEM', 'P5101_DCLTN_NBR', 5101, 'SPSS5101.DCLTN_NBR_VALIDATION', 'MAPPED', 'Popup LOV SPSS5101_DECLARATIONS (LOV_APX.LOV_DIRECTION_DECLARATIONS) - D2');
    m('ITEM', 'DECLARATIONS.DCLTN_DT', 'ITEM', 'P5101_DCLTN_DT', 5101, 'SPSS5101.DCLTN_DT_VALIDATION', 'MAPPED', 'locked Hijri text, Additional Output');
    m('ITEM', 'DECLARATIONS.DCLTN_BUT', 'LOV', 'SPSS5101_DECLARATIONS', 5101, NULL, 'MAPPED', 'Popup LOV button');
    m('PROGRAM_UNIT', 'LOV_DCLTN (CALL_FORM LOV_DCLTN)', 'LOV', 'SPSS5101_DECLARATIONS', 5101, 'LOV_APX.LOV_DIRECTION_DECLARATIONS', 'MAPPED', 'DCLTN_DT Additional Output');
    m('TRIGGER', 'DCLTN_NBR.KEY-NEXT-ITEM / FORM.WHEN-TIMER-EXPIRED', 'PROCESS', 'DECLARATIONS EXECUTE-QUERY', 5101, 'SPSS5101.DCLTN_EXECUTE_QUERY', 'MAPPED', 'button EXECUTE_QUERY / Enter');
    m('BLOCK', 'SEA_DLVY_ORDERS', 'REGION', 'SEA_DLVY_ORDERS', 5101, 'SPSS5101.ORDER_PK_CHECK', 'MAPPED', 'read-only IG in RDS, link column = P5101_ORDER_PK');
    m('BLOCK', 'SEA_DLVY_ITEMS', 'REGION', 'SEA_DLVY_ITEMS', 5101, NULL, 'MAPPED', 'read-only IG in RDS, items of the current order');
    m('ITEM', 'SEA_DLVY_ORDERS.DELETE_DO_NBR', 'PROCESS', 'DELETE_DO_NBR', 5101, 'SPSS5101.DELETE_DELIVERY_ORDER', 'MAPPED', 'button + confirm DA - D4 / D6');
    m('TRIGGER', 'FORM.PRE-INSERT / PRE-UPDATE / PU UPDATE_BTN / FORM.ON-COMMIT', 'PROCESS', 'DETACH', 5101, 'SPSS5101.DETACH_DECLARATION', 'MAPPED', 'button فصل + one confirm - D3 / D5 / D7 / D8');
    m('ITEM', 'DECLARATIONS.U_T', 'NONE', NULL, NULL, 'SPSS5101.DETACH_DECLARATION', 'MAPPED', 'not on a canvas; same code as DETACH');
    m('PROGRAM_UNIT', 'EXEC_FUNS / ADJ_FUNS', 'NONE', NULL, NULL, NULL, 'MAPPED', 'NULL in the form: no functions');
END;
/
