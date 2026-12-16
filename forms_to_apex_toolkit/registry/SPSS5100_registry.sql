-- =============================================================================
-- SPSS5100 - migration registry rows (scripts/create_migration_registry.sql)
-- Form    : SPSS5100.fmb (أذونات التسليم - Sea Dlvy Orders)
-- Author  : Claude Code
-- Date    : 2026-12-16
-- Version : 1.0 (package SPSS5100 version 001, LOV_APX 060)
-- app_id 203530 = the SPSS application built from f345. Re-runnable: deletes the form's rows first.
-- NOT executed (CLAUDE.md 6.10).
-- =============================================================================
SET DEFINE OFF

DELETE FROM mig_object_map    WHERE form_name = 'SPSS5100';
DELETE FROM mig_form_registry WHERE form_name = 'SPSS5100';

INSERT INTO mig_form_registry
    (form_name, forms_app, subsystem, app_id, page_from, page_to, page_alias,
     package_name, complexity, status, owner, business_owner, notes)
VALUES
    ('SPSS5100', 'SPSS', 'SPSS', 203530, 5100, 510001, 'SPSS5100',
     'SPSS5100', 'HIGH', 'DESIGN', NULL, NULL,
     'أذونات التسليم (SEA_DLVY_ORDERS + SEA_DLVY_ITEMS, 8 functions, P_DO_ISS_LOC 1/2/3/0) - pages 5100 / 510001; package SPSS5100 001 not compiled');

DECLARE
    PROCEDURE m (p_type    VARCHAR2, p_name   VARCHAR2, p_comp  VARCHAR2, p_comp_name VARCHAR2,
                 p_page    NUMBER,   p_member VARCHAR2, p_status VARCHAR2, p_notes   VARCHAR2)
    IS
    BEGIN
        INSERT INTO mig_object_map
            (form_name, forms_object_type, forms_object_name, apex_comp_type,
             apex_comp_name, page_id, plsql_member, status, notes)
        VALUES ('SPSS5100', p_type, p_name, p_comp, p_comp_name, p_page, p_member, p_status, p_notes);
    END m;
BEGIN
    m('BLOCK', 'SEA_DLVY_ORDERS', 'REGION', 'SEA_DLVY_ORDERS', 5100, NULL, 'MAPPED', 'Form region i:u:d, ROWID key; tab items in Tabs Container CG_TAB_1');
    m('CANVAS', 'CG$TAB_1', 'REGION', 'CG_TAB_1', 5100, 'SPSS5100.TAB_VISIBLE', 'MAPPED', 'Tabs Container, 8 static tabs (tabs 4-7 conditional)');
    m('BLOCK', 'SEA_DLVY_ITEMS', 'REGION', 'SEA_DLVY_ITEMS', 5100, 'SPSS5100.ITEMS_SAVE_ROW', 'MAPPED', 'IG delete only + add region (ADD_BL_SEQ / ADD_EXIT_REQ_NBR) - CG$TAB_9 pages as grid columns');
    m('TRIGGER', 'FORM.WHEN-NEW-FORM-INSTANCE', 'PROCESS', 'WHEN-NEW-FORM-INSTANCE / ISSUE LOCATION', 5100, 'SPSS5100.WHEN_NEW_FORM_INSTANCE', 'MAPPED', 'caller P_DO_* + P_DO_ISS_LOC (0 = of the order)');
    m('TRIGGER', 'SEA_DLVY_ORDERS.WHEN-CREATE-RECORD', 'PROCESS', 'WHEN-CREATE-RECORD', 5100, 'SPSS5100.WHEN_CREATE_RECORD', 'MAPPED', 'D5 status 2');
    m('TRIGGER', 'SEA_DLVY_ORDERS.POST-QUERY', 'PROCESS', 'POST-QUERY', 5100, 'SPSS5100.POST_QUERY', 'MAPPED', 'CGFK names + declaration / stats');
    m('PROGRAM_UNIT', 'SET_ALWD_DLVY_OPRTNS', 'PROCESS', 'RECORD STATE', 5100, 'SPSS5100.RECORD_STATE', 'MAPPED', 'query-only header / items');
    m('TRIGGER', 'SEA_DLVY_ORDERS.PRE-INSERT', 'PROCESS', 'PRE-INSERT', 5100, 'SPSS5100.PRE_INSERT', 'MAPPED', 'EDI 18-399, 18-406/407, activity 7-1');
    m('TRIGGER', 'SEA_DLVY_ORDERS.PRE-UPDATE', 'PROCESS', 'PRE-UPDATE', 5100, 'SPSS5100.PRE_UPDATE', 'MAPPED', 'activity 7-2');
    m('TRIGGER', 'SEA_DLVY_ORDERS.PRE-DELETE / KEY-DELREC', 'PROCESS', 'PRE-DELETE', 5100, 'SPSS5100.PRE_DELETE', 'MAPPED', '18-184, activity 7-3');
    m('TRIGGER', 'SEA_DLVY_ORDERS.ON-ERROR / SEA_DLVY_ITEMS.ON-ERROR', 'TEXT_MESSAGE', 'SDO_* / SDI_* / *_SDO_FK', 5100, NULL, 'MAPPED', '22 Text Messages (2291 / 2292)');
    m('TRIGGER', 'SEA_DLVY_ORDERS.DO_NBR / DO_ISS_DT.WHEN-VALIDATE-ITEM / KEY-NEXT-ITEM', 'DA', 'DO_NBR / DO_ISS_DT WHEN-VALIDATE-ITEM', 5100, 'SPSS5100.DO_KEY_WHEN_VALIDATE_ITEM', 'MAPPED', 'existing order = EXECUTE_QUERY');
    m('TRIGGER', 'SEA_DLVY_ORDERS.<item>.WHEN-VALIDATE-ITEM', 'DA+VALIDATION', '<ITEM> WHEN-VALIDATE-ITEM / VALIDATION', 5100, 'SPSS5100.<ITEM>_VALIDATION', 'MAPPED', 'PORT_CD, SHPG_AGNT_NBR, MFST_PORT_CD, UB_VYG_NBR, VYG_MFST_NBR, MFST_NBR, OWNER_NBR, IMPR_NBR, PORT_CNTRCTR_CD, DSCHRG_AREA_CD');
    m('TRIGGER', 'SEA_DLVY_ITEMS.PRE-INSERT / ON-INSERT', 'PROCESS', 'SEA_DLVY_ITEMS ON-INSERT', 5100, 'SPSS5100.ITEMS_ON_INSERT', 'MAPPED', 'ATTCH_BL_ITEMS / ATTACH_BA_OUT_ITEMS + UPDT_BL_STATUS');
    m('TRIGGER', 'SEA_DLVY_ITEMS.PRE-DELETE / ON-DELETE', 'PROCESS', 'SEA_DLVY_ITEMS - Save Interactive Grid Data', 5100, 'SPSS5100.ITEMS_SAVE_ROW', 'MAPPED', 'DETACH_BL_ITEMS / DETACH_BA_OUT_ITEMS');
    m('TRIGGER', 'SEA_DLVY_ITEMS.BL_SEQ2.WHEN-VALIDATE-ITEM', 'DA', 'ADD_BL_SEQ WHEN-VALIDATE-ITEM', 5100, 'SPSS5100.BL_SEQ_VALIDATION', 'MAPPED', NULL);
    m('TRIGGER', 'SEA_DLVY_ITEMS.EXIT_REQ_NBR.WHEN-VALIDATE-ITEM', 'DA', 'ADD_EXIT_REQ_NBR WHEN-VALIDATE-ITEM', 5100, 'SPSS5100.EXIT_REQ_NBR_VALIDATION', 'MAPPED', NULL);
    m('PROGRAM_UNIT', 'EXEC_FUNS', 'PROCESS', 'EXECUTE-FUNCTION', 5100, 'SPSS5100.EXEC_FUNS', 'MAPPED', 'CD5/CD10/CD15/CD20, (dis)connect declaration; PRINT_DO not converted (D6)');
    m('PROGRAM_UNIT', 'ADJ_FUNS', 'PROCESS', 'ADJ_FUNS', 5100, 'SPSS5100.ADJ_FUNS', 'MAPPED', 'comma list');
    m('PROGRAM_UNIT', 'CHNG_DO_STATUS', 'PACKAGE', 'SPSS5100.EXEC_FUNS', 5100, 'SPSS5100.EXEC_FUNS', 'MAPPED', 'private change_status');
    m('PROGRAM_UNIT', 'CHECK_OTHERS_BLL_IN_CNTNR / CHECK_VAR_VALUE', 'PACKAGE', 'SPSS5100.CHECK_FUNCTION', 5100, 'SPSS5100.EXEC_FUNS', 'MAPPED', 'confirm + attach (D7)');
    m('PROGRAM_UNIT', 'CALL_DO_LOV', 'PAGE', 'SPSS5100_SEARCH', 510001, NULL, 'MAPPED', 'LOV form LOV_SEA_DLVY_ORDERS -> search page');
    m('LOV', 'LOV forms (LOV_VSSL_MFSTS, LOV_BL_OWNERS, LOV_VSSL_BLS, LOV_SEA_TRNFR_VYGS, LOV_SEA_TRNFR_MFSTS, LOV_BA_OUT_REQS, LOV_IMPR, LOV_PRT_CNT_DSC_AREA)', 'LOV', 'SPSS5100_* / LOV_CONTRACTOR_DISCHARGE_AREAS', NULL, 'LOV_APX', 'MAPPED', 'Popup LOVs with Additional Outputs');
    m('PROGRAM_UNIT', 'PRINT_DO (CALL_REP)', 'NONE', NULL, NULL, NULL, 'OPEN', 'report not converted (D6)');
    m('ITEM', 'SEA_DLVY_ORDERS.<items>', 'ITEM', 'P5100_<ITEM>', 5100, NULL, 'MAPPED', 'same name');
    m('ITEM', 'SEA_DLVY_ITEMS.<items>', 'IG_COLUMN', '<ITEM>', 5100, NULL, 'MAPPED', 'same name; BL_SEQ2 / EXIT_REQ_NBR entry as P5100_ADD_BL_SEQ / P5100_ADD_EXIT_REQ_NBR');
END;
/
