-- =============================================================================
-- SPSS8722 - migration registry rows (scripts/create_migration_registry.sql)
-- Purpose : MIG_FORM_REGISTRY row for the form + one MIG_OBJECT_MAP row per converted Forms object
--           (traceability; design in scripts/gen_apex_spss8722.py)
-- Form    : SPSS8722.fmb (X-ray suspected containers of a declaration period sent to the means of inspection
--           (action 7) without action 8, query only + 2 side-menu functions)
-- Author  : Claude Code
-- Date    : 2026-12-16
-- Version : 1.0 (package SPSS8722 version 001)
-- Template/OLB objects (TITLE, TOOLBAR, LSIDE, EDI_MSG, alerts) are DROPPED as in every SPSS form.
-- app_id 203530 = the SPSS application built from f345. Re-runnable. NOT executed.
-- Open decisions: D1 functions SPSS2141 / SPSS2143 registered in SC_SYSTEM_OBJECTS and their target pages (neither
--   converted yet: CALL_FUNCTION reports "not converted"); D2 port = GNRL setting PORT_CD 999 (not the user's port, as
--   Forms); D3 POST-QUERY "any row" (ROWNUM = 1) -> lowest declaration ISN of the period + MIN suspicion date / remarks
--   + MIN INSPCT_RESULTS meaning of action 7 (INST_RSLT) / action 2 (MANUAL_RSLT); D4 no ORDER BY (none in Forms);
--   D5 PU FILL_DATA (never called) dropped; D6 DML / ON-ERROR / CGRI$ / CGUV$ / CGFK$ checks dropped (query-only
--   screen in practice); D7 MFST_TYPE / CNTNR_SEQ / SUSP_RMRKS / DCLTN_TYPE hidden grid columns (SUSP_RMRKS shown in
--   region PORTS_NAME from the selected row); D8 page title (no SC_SYSTEM_OBJECTS name in the repo) - the hero shows
--   P0_MODULE_NAME at run time.
-- =============================================================================
SET DEFINE OFF

DELETE FROM mig_object_map    WHERE form_name = 'SPSS8722';
DELETE FROM mig_form_registry WHERE form_name = 'SPSS8722';

INSERT INTO mig_form_registry
    (form_name, forms_app, subsystem, app_id, page_from, page_to, page_alias,
     package_name, complexity, status, owner, business_owner, notes)
VALUES
    ('SPSS8722', 'SPSS', 'SPSS', 203530, 8722, 8722, 'SPSS8722',
     'SPSS8722', 'LOW', 'DESIGN', NULL, NULL,
     'الحاويات المشتبه بها بالأشعة المحولة للوسائل (إجراء 7 دون 8): بحث بفترة + جدول قراءة فقط + وظيفتان لفتح شاشات أخرى؛ package SPSS8722 001 not compiled');

DECLARE
    PROCEDURE m (p_type    VARCHAR2, p_name   VARCHAR2, p_comp  VARCHAR2, p_comp_name VARCHAR2,
                 p_page    NUMBER,   p_member VARCHAR2, p_status VARCHAR2, p_notes   VARCHAR2)
    IS
    BEGIN
        INSERT INTO mig_object_map
            (form_name, forms_object_type, forms_object_name, apex_comp_type,
             apex_comp_name, page_id, plsql_member, status, notes)
        VALUES ('SPSS8722', p_type, p_name, p_comp, p_comp_name, p_page, p_member, p_status, p_notes);
    END m;
BEGIN
    m('BLOCK', 'SRCH_BLK', 'REGION', 'SRCH_BLK (Static)', 8722, 'SPSS8722.SEARCH_CHECK', 'MAPPED', 'period + button SEARCH');
    m('ITEM', 'SRCH_BLK.FROM_DT', 'ITEM', 'P8722_FROM_DT', 8722, NULL, 'MAPPED', 'Gregorian Date Picker, Required');
    m('ITEM', 'SRCH_BLK.TO_DT', 'ITEM', 'P8722_TO_DT', 8722, 'SPSS8722.TO_DT_VALIDATION', 'MAPPED', 'Gregorian Date Picker, Required');
    m('ITEM', 'SRCH_BLK.SRCH_BTN', 'BUTTON', 'SEARCH', 8722, 'SPSS8722.SEARCH_CHECK', 'MAPPED', 'DA SEARCH');
    m('BLOCK', 'VSSL_CNTNRS', 'REGION', 'VSSL_CNTNRS (IG read only)', 8722, 'SPSS8722.HIJRI_DATE', 'MAPPED', 'Forms WHERE (EXISTS 7, NOT EXISTS 8) in the grid SQL; D3, D4, D6, D7');
    m('TRIGGER', 'VSSL_CNTNRS.POST-QUERY', 'REGION', 'grid VSSL_CNTNRS SQL', 8722, NULL, 'MAPPED', 'declaration / suspicion / INST_RSLT / MANUAL_RSLT columns; D3');
    m('TRIGGER', 'VSSL_CNTNRS.WHEN-NEW-RECORD-INSTANCE', 'DYNAMIC_ACTION', 'VSSL_CNTNRS SELECTION CHANGE', 8722, NULL, 'MAPPED', 'P8722_VC_ROW_ID + P8722_DCLTN_TYPE + P8722_SUSP_RMRKS');
    m('BLOCK', 'PORTS_NAME', 'REGION', 'PORTS_NAME (Static, display only)', 8722, 'SPSS8722.SEARCH_CHECK', 'MAPPED', 'SUSP_RMRKS + DCLTN_TYPE from the grid row, PORT_NAME by FOS');
    m('TRIGGER', 'SRCH_BLK.SRCH_BTN.WHEN-BUTTON-PRESSED', 'DYNAMIC_ACTION', 'SEARCH', 8722, 'SPSS8722.SEARCH_CHECK', 'MAPPED', 'Hijri dates, port setting; D2');
    m('TRIGGER', 'SRCH_BLK.TO_DT.WHEN-VALIDATE-ITEM', 'DYNAMIC_ACTION', 'TO_DT WHEN-VALIDATE-ITEM', 8722, 'SPSS8722.TO_DT_VALIDATION', 'MAPPED', NULL);
    m('PROGRAM_UNIT', 'EXEC_FUNS / EXEC_SPSS2141 / EXEC_SPSS2143', 'DYNAMIC_ACTION', 'SPSS2141 / SPSS2143 EXECUTE-FUNCTION', 8722, 'SPSS8722.CALL_FUNCTION', 'MAPPED', 'redirect with TMPLT_MOD_CALL parameters; D1');
    m('PROGRAM_UNIT', 'FILL_DATA', NULL, NULL, 8722, NULL, 'DROPPED', 'never called; D5');
    m('PROGRAM_UNIT', 'ADJ_FUNS', NULL, NULL, 8722, NULL, 'DROPPED', 'NULL body in Forms');
    m('TRIGGER', 'ON-ERROR / PRE-DELETE / KEY-DELREC / CGRI$ / CGUV$ / CGFK$ (Designer)', NULL, NULL, 8722, NULL, 'DROPPED', 'read-only grid; D6');
    m('TRIGGER', 'date KEY-LISTVAL / KEY-F4 / WHEN-VALIDATE-ITEM of query-only items', NULL, NULL, 8722, NULL, 'DROPPED', 'Date Picker / read-only grid');
END;
/
