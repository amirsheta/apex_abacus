-- =============================================================================
-- SPSS8721 - migration registry rows (scripts/create_migration_registry.sql)
-- Purpose : MIG_FORM_REGISTRY row for the form + one MIG_OBJECT_MAP row per converted Forms object
--           (traceability; design in scripts/gen_apex_spss8721.py)
-- Form    : SPSS8721.fmb (X-ray suspected containers of a declaration period not yet sent to the means of
--           inspection, query only + 2 side-menu functions)
-- Author  : Claude Code
-- Date    : 2026-12-16
-- Version : 1.0 (package SPSS8721 version 001)
-- Template/OLB objects (TITLE, TOOLBAR, LSIDE, EDI_MSG, alerts) are DROPPED as in every SPSS form.
-- app_id 203530 = the SPSS application built from f345. Re-runnable. NOT executed.
-- Open decisions: D1 functions SPSS2140 / SPSS2142 registered in SC_SYSTEM_OBJECTS and their target pages (2140 page
--   = container seals expects a manifest key, not P_DCLTN_ISN; 2142 not converted); D2 port = GNRL setting PORT_CD 999
--   (not the user's port, as Forms); D3 POST-QUERY "any row" -> lowest declaration ISN of the period + MIN suspicion
--   date / remarks; D4 ORDER BY MFST_DT dropped (grid sorting); D5 PU FILL_DATA (never called) dropped;
--   D6 DML / ON-ERROR / CGRI$ / CGUV$ / CGFK$ checks of the block dropped (query-only screen in practice);
--   D7 MFST_TYPE (list item without canvas) and CNTNR_SEQ hidden grid columns.
-- =============================================================================
SET DEFINE OFF

DELETE FROM mig_object_map    WHERE form_name = 'SPSS8721';
DELETE FROM mig_form_registry WHERE form_name = 'SPSS8721';

INSERT INTO mig_form_registry
    (form_name, forms_app, subsystem, app_id, page_from, page_to, page_alias,
     package_name, complexity, status, owner, business_owner, notes)
VALUES
    ('SPSS8721', 'SPSS', 'SPSS', 203530, 8721, 8721, 'SPSS8721',
     'SPSS8721', 'LOW', 'DESIGN', NULL, NULL,
     'الحاويات المشتبه بها بالأشعة ولم تحول للوسائل: بحث بفترة + جدول قراءة فقط + وظيفتان لفتح شاشات أخرى؛ package SPSS8721 001 not compiled');

DECLARE
    PROCEDURE m (p_type    VARCHAR2, p_name   VARCHAR2, p_comp  VARCHAR2, p_comp_name VARCHAR2,
                 p_page    NUMBER,   p_member VARCHAR2, p_status VARCHAR2, p_notes   VARCHAR2)
    IS
    BEGIN
        INSERT INTO mig_object_map
            (form_name, forms_object_type, forms_object_name, apex_comp_type,
             apex_comp_name, page_id, plsql_member, status, notes)
        VALUES ('SPSS8721', p_type, p_name, p_comp, p_comp_name, p_page, p_member, p_status, p_notes);
    END m;
BEGIN
    m('BLOCK', 'SRCH_BLK', 'REGION', 'SRCH_BLK (Static)', 8721, 'SPSS8721.SEARCH_CHECK', 'MAPPED', 'period + button SEARCH');
    m('ITEM', 'SRCH_BLK.FROM_DT', 'ITEM', 'P8721_FROM_DT', 8721, NULL, 'MAPPED', 'Gregorian Date Picker, Required');
    m('ITEM', 'SRCH_BLK.TO_DT', 'ITEM', 'P8721_TO_DT', 8721, 'SPSS8721.TO_DT_VALIDATION', 'MAPPED', 'Gregorian Date Picker, Required');
    m('ITEM', 'SRCH_BLK.SRCH_BTN', 'BUTTON', 'SEARCH', 8721, 'SPSS8721.SEARCH_CHECK', 'MAPPED', 'DA SEARCH');
    m('BLOCK', 'VSSL_CNTNRS', 'REGION', 'VSSL_CNTNRS (IG read only)', 8721, 'SPSS8721.HIJRI_DATE', 'MAPPED', 'Forms WHERE EXISTS in the grid SQL; D3, D4, D6, D7');
    m('TRIGGER', 'VSSL_CNTNRS.POST-QUERY', 'REGION', 'grid VSSL_CNTNRS SQL', 8721, NULL, 'MAPPED', 'declaration / suspicion columns; D3');
    m('TRIGGER', 'VSSL_CNTNRS.WHEN-NEW-RECORD-INSTANCE', 'DYNAMIC_ACTION', 'VSSL_CNTNRS SELECTION CHANGE', 8721, NULL, 'MAPPED', 'P8721_VC_ROW_ID + P8721_DCLTN_TYPE');
    m('BLOCK', 'PORTS_NAME', 'REGION', 'PORTS_NAME (Static, display only)', 8721, 'SPSS8721.SEARCH_CHECK', 'MAPPED', 'DCLTN_TYPE from the grid row, PORT_NAME by FOS');
    m('TRIGGER', 'SRCH_BLK.SRCH_BTN.WHEN-BUTTON-PRESSED', 'DYNAMIC_ACTION', 'SEARCH', 8721, 'SPSS8721.SEARCH_CHECK', 'MAPPED', 'Hijri dates, port setting; D2');
    m('TRIGGER', 'SRCH_BLK.TO_DT.WHEN-VALIDATE-ITEM', 'DYNAMIC_ACTION', 'TO_DT WHEN-VALIDATE-ITEM', 8721, 'SPSS8721.TO_DT_VALIDATION', 'MAPPED', NULL);
    m('PROGRAM_UNIT', 'EXEC_FUNS / EXEC_SPSS2140 / EXEC_SPSS2142', 'DYNAMIC_ACTION', 'SPSS2140 / SPSS2142 EXECUTE-FUNCTION', 8721, 'SPSS8721.CALL_FUNCTION', 'MAPPED', 'redirect with TMPLT_MOD_CALL parameters; D1');
    m('PROGRAM_UNIT', 'FILL_DATA', NULL, NULL, 8721, NULL, 'DROPPED', 'never called; D5');
    m('PROGRAM_UNIT', 'ADJ_FUNS', NULL, NULL, 8721, NULL, 'DROPPED', 'NULL body in Forms');
    m('TRIGGER', 'ON-ERROR / PRE-DELETE / KEY-DELREC / CGRI$ / CGUV$ / CGFK$ (Designer)', NULL, NULL, 8721, NULL, 'DROPPED', 'read-only grid; D6');
    m('TRIGGER', 'date KEY-LISTVAL / KEY-F4 / WHEN-VALIDATE-ITEM of query-only items', NULL, NULL, 8721, NULL, 'DROPPED', 'Date Picker / read-only grid');
END;
/
