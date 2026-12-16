-- =============================================================================
-- SPSS2160 - migration registry rows (scripts/create_migration_registry.sql)
-- Form    : SPSS2160.fmb (طلبات تجيير البوالص)
-- Author  : Claude Code
-- Date    : 2026-12-16
-- Version : 1.0 (package SPSS2160 version 001)
-- app_id 203530 = the SPSS application built from f345. Re-runnable: deletes the form's rows first.
-- NOT executed (CLAUDE.md 6.10).
-- =============================================================================
SET DEFINE OFF

DELETE FROM mig_object_map    WHERE form_name = 'SPSS2160';
DELETE FROM mig_form_registry WHERE form_name = 'SPSS2160';

INSERT INTO mig_form_registry
    (form_name, forms_app, subsystem, app_id, page_from, page_to, page_alias,
     package_name, complexity, status, owner, business_owner, notes)
VALUES
    ('SPSS2160', 'SPSS', 'SPSS', 203530, 2160, 216001, 'SPSS2160',
     'SPSS2160', 'MEDIUM', 'DESIGN', NULL, NULL,
     'طلبات تجيير البوالص (BILL_TRANSFORM_RQSTS update only, 4 decision stages) - pages 2160 / 216001; package SPSS2160 001 not compiled');

DECLARE
    PROCEDURE m (p_type    VARCHAR2, p_name   VARCHAR2, p_comp  VARCHAR2, p_comp_name VARCHAR2,
                 p_page    NUMBER,   p_member VARCHAR2, p_status VARCHAR2, p_notes   VARCHAR2)
    IS
    BEGIN
        INSERT INTO mig_object_map
            (form_name, forms_object_type, forms_object_name, apex_comp_type,
             apex_comp_name, page_id, plsql_member, status, notes)
        VALUES ('SPSS2160', p_type, p_name, p_comp, p_comp_name, p_page, p_member, p_status, p_notes);
    END m;
BEGIN
    m('BLOCK', 'BILL_TRANSFORM_RQSTS', 'REGION', 'BILL_TRANSFORM_RQSTS', 2160, NULL, 'MAPPED', 'Form region (fetch only, ROWID key); saved by process PRE-UPDATE');
    m('TRIGGER', 'FORM.WHEN-NEW-FORM-INSTANCE', 'PROCESS', 'WHEN-NEW-FORM-INSTANCE', 2160, 'SPSS2160.WHEN_NEW_FORM_INSTANCE', 'MAPPED', 'port name + allowed users (D1)');
    m('TRIGGER', 'FORM.PRE-FORM', 'NONE', NULL, NULL, NULL, 'DROPPED', 'date format compatibility: FORMS_APX date formats');
    m('TRIGGER', 'BILL_TRANSFORM_RQSTS.POST-QUERY', 'PROCESS', 'POST-QUERY', 2160, 'SPSS2160.POST_QUERY', 'MAPPED', 'names, reject reasons, waiting message');
    m('TRIGGER', 'BILL_TRANSFORM_RQSTS.PRE-UPDATE', 'PROCESS', 'PRE-UPDATE', 2160, 'SPSS2160.PRE_UPDATE', 'MAPPED', 'checks + DECISION_STAGING + update (D3)');
    m('TRIGGER', 'BILL_TRANSFORM_RQSTS.POST-UPDATE', 'NONE', NULL, NULL, NULL, 'DROPPED', 'DISABLE_FULL_BLOCK(1): page reload recomputes STAGE_IS_READ_ONLY');
    m('TRIGGER', 'BILL_TRANSFORM_RQSTS.PRE-INSERT', 'PROCESS', 'PRE-INSERT / PRE-DELETE', 2160, 'SPSS2160.REFUSE_INSERT_DELETE', 'MAPPED', 'insert never allowed (DISABLE_FULL_BLOCK)');
    m('TRIGGER', 'BILL_TRANSFORM_RQSTS.ON-ERROR', 'TEXT_MESSAGE', 'TBILR_*', 2160, NULL, 'MAPPED', 'Text Messages TBILR_PK / _VB_FK / _SHAG_FK / _REP_FK / _IMP_FK / _IMP_FK2');
    m('TRIGGER', 'BILL_TRANSFORM_RQSTS.KEY-DUPREC', 'NONE', NULL, NULL, NULL, 'DROPPED', 'no insert');
    m('TRIGGER', 'BILL_TRANSFORM_RQSTS.REP_BTN.WHEN-BUTTON-PRESSED', 'PAGE', 'SPSS2160_SEARCH', 216001, NULL, 'MAPPED', 'page 0 SEARCH opens 216001 (LOV form LOV_TRANSFORM_NBRS)');
    m('TRIGGER', 'BILL_TRANSFORM_RQSTS.SECURITY_DECISION_EMP.WHEN-LIST-CHANGED', 'DA', 'SECURITY_DECISION_EMP WHEN-LIST-CHANGED', 2160, 'SPSS2160.PRE_UPDATE', 'MAPPED', 'lock/unlock reject reason; date in PRE_UPDATE');
    m('TRIGGER', 'BILL_TRANSFORM_RQSTS.SECURITY_DECISION_MNGR.WHEN-LIST-CHANGED', 'DA', 'SECURITY_DECISION_MNGR WHEN-LIST-CHANGED', 2160, 'SPSS2160.PRE_UPDATE', 'MAPPED', 'lock/unlock reject reason; date in PRE_UPDATE');
    m('TRIGGER', 'BILL_TRANSFORM_RQSTS.FINANCIAL_DECISION_EMP.WHEN-LIST-CHANGED', 'DA', 'FINANCIAL_DECISION_EMP WHEN-LIST-CHANGED', 2160, 'SPSS2160.PRE_UPDATE', 'MAPPED', 'lock/unlock reject reason; date in PRE_UPDATE');
    m('TRIGGER', 'BILL_TRANSFORM_RQSTS.FINANCIAL_DECISION_MNGR.WHEN-LIST-CHANGED', 'DA', 'FINANCIAL_DECISION_MNGR WHEN-LIST-CHANGED', 2160, 'SPSS2160.PRE_UPDATE', 'MAPPED', 'lock/unlock reject reason; date in PRE_UPDATE');
    m('TRIGGER', 'BILL_TRANSFORM_RQSTS.MFST_DT.WHEN-VALIDATE-ITEM', 'NONE', NULL, NULL, NULL, 'DROPPED', 'item not enterable');
    m('PROGRAM_UNIT', 'DECISION_STAGING', 'PACKAGE', 'SPSS2160.PRE_UPDATE', 2160, 'SPSS2160.PRE_UPDATE', 'MAPPED', 'inline (D5 kept verbatim)');
    m('PROGRAM_UNIT', 'DISABLE_FULL_BLOCK', 'CONDITION', 'STAGE_IS_READ_ONLY', 2160, 'SPSS2160.STAGE_IS_READ_ONLY', 'MAPPED', 'read-only conditions');
    m('PROGRAM_UNIT', 'DISABLE_SECURITY_EMP_REGION', 'CONDITION', 'STAGE_IS_READ_ONLY', 2160, 'SPSS2160.STAGE_IS_READ_ONLY', 'MAPPED', NULL);
    m('PROGRAM_UNIT', 'DISABLE_SECURITY_MNGR_REGION', 'CONDITION', 'STAGE_IS_READ_ONLY', 2160, 'SPSS2160.STAGE_IS_READ_ONLY', 'MAPPED', NULL);
    m('PROGRAM_UNIT', 'DISABLE_FINANCE_EMP_REGION', 'CONDITION', 'STAGE_IS_READ_ONLY', 2160, 'SPSS2160.STAGE_IS_READ_ONLY', 'MAPPED', NULL);
    m('PROGRAM_UNIT', 'DISABLE_FINANCE_MGR_REGION', 'CONDITION', 'STAGE_IS_READ_ONLY', 2160, 'SPSS2160.STAGE_IS_READ_ONLY', 'MAPPED', NULL);
    m('PROGRAM_UNIT', 'CALL_LOV_TRANSFORM_NBRS', 'PAGE', 'SPSS2160_SEARCH', 216001, 'SPSS2160.USER_ROLE', 'MAPPED', 'LOV form -> search page');
    m('PROGRAM_UNIT', 'CGUI$GET_NEXT_BILL_TRNSFRM_REQ', 'NONE', NULL, NULL, NULL, 'DROPPED', 'no insert');
    m('PROGRAM_UNIT', 'CGDV$POPULATE_DYNAMIC_LISTS', 'LOV', 'LOV_TRANSFORM_REQ_STAT', NULL, 'LOV_APX.REFERENCE_CODES', 'MAPPED', NULL);
    m('PROGRAM_UNIT', 'EXEC_FUNS', 'NONE', NULL, NULL, NULL, 'DROPPED', 'NULL - no functions');
    m('PROGRAM_UNIT', 'ADJ_FUNS', 'NONE', NULL, NULL, NULL, 'DROPPED', 'NULL - no functions');
    m('LOV', 'CGFK$BILL_TRANSFORM_RQSTS_*', 'NONE', NULL, NULL, NULL, 'DROPPED', 'items not enterable (query only) - no Popup LOV (D4)');
    m('ITEM', 'BILL_TRANSFORM_RQSTS.REJECT_DESCRIPTION_SECURITY', 'ITEM', 'P2160_REJECT_REASON_SECURITY', 2160, NULL, 'MAPPED', 'renamed: > 30 bytes');
    m('ITEM', 'BILL_TRANSFORM_RQSTS.REJECT_DESCRIPTION_FINANCE', 'ITEM', 'P2160_REJECT_REASON_FINANCE', 2160, NULL, 'MAPPED', 'renamed: > 30 bytes');
    m('ITEM', 'BILL_TRANSFORM_RQSTS.SECURITY_DECISION_MGR_DATE', 'ITEM', 'P2160_SECURITY_DECISION_DATE', 2160, NULL, 'MAPPED', 'renamed: > 30 bytes');
    m('ITEM', 'BILL_TRANSFORM_RQSTS.FINANCIAL_DECISION_MGR_DATE', 'ITEM', 'P2160_FINANCIAL_DECISION_DATE', 2160, NULL, 'MAPPED', 'renamed: > 30 bytes');
    m('ITEM', 'BILL_TRANSFORM_RQSTS.LABEL1 / LABEL2', 'NONE', NULL, NULL, NULL, 'DROPPED', 'width 0, never shown');
    m('ITEM', 'BILL_TRANSFORM_RQSTS.TRNSFORM_REQ_STATUS_D', 'NONE', NULL, NULL, NULL, 'DROPPED', 'no canvas, never set');
    m('ITEM', 'BILL_TRANSFORM_RQSTS.<other items>', 'ITEM', 'P2160_<ITEM>', 2160, NULL, 'MAPPED', 'same name');
END;
/
