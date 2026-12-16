-- =============================================================================
-- SPSS5400 - migration registry rows (scripts/create_migration_registry.sql)
-- Form    : SPSS5400.fmb (تصحيح بيانات أذونات التسليم - Sea Dlvy Orders)
-- Author  : Claude Code
-- Date    : 2026-12-16
-- Version : 1.0 (package SPSS5400 version 001, LOV_APX 060 unchanged)
-- app_id 203530 = the SPSS application built from f345. Re-runnable: deletes the form's rows first.
-- NOT executed (CLAUDE.md 6.10).
-- =============================================================================
SET DEFINE OFF

DELETE FROM mig_object_map    WHERE form_name = 'SPSS5400';
DELETE FROM mig_form_registry WHERE form_name = 'SPSS5400';

INSERT INTO mig_form_registry
    (form_name, forms_app, subsystem, app_id, page_from, page_to, page_alias,
     package_name, complexity, status, owner, business_owner, notes)
VALUES
    ('SPSS5400', 'SPSS', 'SPSS', 203530, 5400, 540001, 'SPSS5400',
     'SPSS5400', 'MEDIUM', 'DESIGN', NULL, NULL,
     'تصحيح رقم / تاريخ إذن التسليم (SEA_DLVY_ORDERS query only + CRRCT_DATA, function CRRCT_DATA with SUPPORT_ENTRY) - pages 5400 / 540001; package SPSS5400 001 not compiled');

DECLARE
    PROCEDURE m (p_type    VARCHAR2, p_name   VARCHAR2, p_comp  VARCHAR2, p_comp_name VARCHAR2,
                 p_page    NUMBER,   p_member VARCHAR2, p_status VARCHAR2, p_notes   VARCHAR2)
    IS
    BEGIN
        INSERT INTO mig_object_map
            (form_name, forms_object_type, forms_object_name, apex_comp_type,
             apex_comp_name, page_id, plsql_member, status, notes)
        VALUES ('SPSS5400', p_type, p_name, p_comp, p_comp_name, p_page, p_member, p_status, p_notes);
    END m;
BEGIN
    m('BLOCK', 'SEA_DLVY_ORDERS', 'REGION', 'SEA_DLVY_ORDERS', 5400, NULL, 'MAPPED', 'Form region fetch only (no DML process), ROWID key, WHERE manifest type 1 (D1)');
    m('CANVAS', 'CG$TAB_1', 'REGION', 'CG_TAB_1', 5400, NULL, 'MAPPED', 'Tabs Container, 3 static tabs (tab 1 only for P_DO_ISS_LOC 3)');
    m('BLOCK', 'CRRCT_DATA', 'REGION', 'CRRCT_DATA', 5400, NULL, 'MAPPED', 'static region, CRRCT_DO_NBR / CRRCT_DO_DT');
    m('TRIGGER', 'FORM.WHEN-NEW-FORM-INSTANCE', 'PROCESS', 'WHEN-NEW-FORM-INSTANCE', 5400, 'SPSS5400.WHEN_NEW_FORM_INSTANCE', 'MAPPED', 'FILL_PORT_FLDS, agent of the agent user, 18-70');
    m('TRIGGER', 'SEA_DLVY_ORDERS.POST-QUERY', 'PROCESS', 'POST-QUERY', 5400, 'SPSS5400.POST_QUERY', 'MAPPED', 'CGFK names, transfer voyage, declaration');
    m('TRIGGER', 'SEA_DLVY_ORDERS.PORT_CD.WHEN-VALIDATE-ITEM', 'DA', 'PORT_CD WHEN-VALIDATE-ITEM', 5400, 'SPSS5400.PORT_CD_VALIDATION', 'MAPPED', NULL);
    m('TRIGGER', 'SEA_DLVY_ORDERS.SHPG_AGNT_NBR.WHEN-VALIDATE-ITEM / KEY-NEXT-ITEM', 'DA', 'SHPG_AGNT_NBR WHEN-VALIDATE-ITEM', 5400, 'SPSS5400.SHPG_AGNT_NBR_VALIDATION', 'MAPPED', 'CHK_AGNT_IS_ACTV');
    m('TRIGGER', 'SEA_DLVY_ORDERS.DO_NBR.KEY-NEXT-ITEM', 'DA', 'DO_NBR WHEN-VALIDATE-ITEM', 5400, 'SPSS5400.DO_KEY_WHEN_VALIDATE_ITEM', 'MAPPED', '18-171; 1 = EXECUTE_QUERY, >1 = search page');
    m('TRIGGER', 'CRRCT_DATA.CRRCT_DO_DT.WHEN-VALIDATE-ITEM', 'DA', 'CRRCT_DO_DT WHEN-VALIDATE-ITEM', 5400, 'SPSS5400.CRRCT_DO_DT_VALIDATION', 'MAPPED', NULL);
    m('PROGRAM_UNIT', 'EXEC_FUNS', 'PROCESS', 'EXECUTE-FUNCTION', 5400, 'SPSS5400.EXEC_FUNS', 'MAPPED', 'CRRCT_DATA: DA CRRCT_DATA EXECUTE-FUNCTION (CHECK_FUNCTION) + SUPPORT_ENTRY dialog 9001 + LETTER_CONFIRM_TEXT');
    m('PROGRAM_UNIT', 'CALL_DO_LOV', 'PAGE', 'SPSS5400_SEARCH', 540001, NULL, 'MAPPED', 'LOV form LOV_SEA_DLVY_ORDERS -> search page (as 510001)');
    m('PROGRAM_UNIT', 'CALL_AGNTS_LOV', 'LOV', 'LOV_SHPG_AGNTS', 5400, 'LOV_APX', 'MAPPED', 'Popup LOV (reused)');
    m('PROGRAM_UNIT', 'ADJ_FUNS', 'NONE', NULL, NULL, NULL, 'MAPPED', 'Forms body NULL: no P5400_ADJ_FUNS item = every function of the module');
    m('ITEM', 'SEA_DLVY_ORDERS.<items>', 'ITEM', 'P5400_<ITEM>', 5400, NULL, 'MAPPED', 'same name');
    m('ITEM', 'CRRCT_DATA.<items>', 'ITEM', 'P5400_<ITEM>', 5400, NULL, 'MAPPED', 'same name');
END;
/
