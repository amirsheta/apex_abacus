-- =============================================================================
-- SPSS8700 - migration registry rows (scripts/create_migration_registry.sql)
-- Purpose : MIG_FORM_REGISTRY row for the form + one MIG_OBJECT_MAP row per converted Forms object
--           (traceability, analysis/SPSS8700/SPSS8700_apex_page_spec.md)
-- Form    : SPSS8700.fmb (manifest / BL / container / item inquiry, query only)
-- Author  : Claude Code
-- Date    : 2026-12-16
-- Version : 1.0 (package SPSS8700 version 001)
-- Template/OLB objects (TITLE, TOOLBAR, LSIDE, EDI_MSG, alerts) are DROPPED as in every SPSS form.
-- app_id 203530 = the SPSS application built from f345. Re-runnable. NOT executed.
-- =============================================================================
SET DEFINE OFF

DELETE FROM mig_object_map    WHERE form_name = 'SPSS8700';
DELETE FROM mig_form_registry WHERE form_name = 'SPSS8700';

INSERT INTO mig_form_registry
    (form_name, forms_app, subsystem, app_id, page_from, page_to, page_alias,
     package_name, complexity, status, owner, business_owner, notes)
VALUES
    ('SPSS8700', 'SPSS', 'SPSS', 203530, 8700, 8700, 'SPSS8700',
     'SPSS8700', 'MEDIUM', 'DESIGN', NULL, NULL,
     'شاشة استعلام: معايير بحث + 5 جداول للقراءة فقط + تفاصيل البوليصة؛ package SPSS8700 001 not compiled');

DECLARE
    PROCEDURE m (p_type    VARCHAR2, p_name   VARCHAR2, p_comp  VARCHAR2, p_comp_name VARCHAR2,
                 p_page    NUMBER,   p_member VARCHAR2, p_status VARCHAR2, p_notes   VARCHAR2)
    IS
    BEGIN
        INSERT INTO mig_object_map
            (form_name, forms_object_type, forms_object_name, apex_comp_type,
             apex_comp_name, page_id, plsql_member, status, notes)
        VALUES ('SPSS8700', p_type, p_name, p_comp, p_comp_name, p_page, p_member, p_status, p_notes);
    END m;
BEGIN
    m('BLOCK', 'SEARCH_PERIOD', 'REGION', 'SEARCH_PERIOD (Static)', 8700, 'SPSS8700.SEARCH_CHECK', 'MAPPED', 'query criteria + button SEARCH');
    m('ITEM', 'SEARCH_PERIOD.PORT_CD / PORT_CD_LOV_BUT', 'ITEM', 'P8700_PORT_CD', 8700, NULL, 'MAPPED', 'Popup LOV LOV_SD_PORTS (PORTS_LOV form)');
    m('ITEM', 'SEARCH_PERIOD.PORT_NAME', 'ITEM', 'P8700_PORT_NAME', 8700, NULL, 'MAPPED', 'Additional Output');
    m('ITEM', 'SEARCH_PERIOD.MFST_TYPE', 'ITEM', 'P8700_MFST_TYPE', 8700, NULL, 'MAPPED', 'Select List LOV_MFST_TYPES');
    m('ITEM', 'SEARCH_PERIOD.PERIOD_STRT / PERIOD_END', 'ITEM', 'P8700_PERIOD_STRT / P8700_PERIOD_END', 8700, NULL, 'MAPPED', 'Hijri text');
    m('ITEM', 'SEARCH_PERIOD.BL_NBR / CNTNR_MARK / ITEM_MARK', 'ITEM', 'P8700_BL_NBR / P8700_CNTNR_MARK / P8700_ITEM_MARK', 8700, NULL, 'MAPPED', 'LIKE filters');
    m('BLOCK', 'VSSL_MFSTS', 'REGION', 'VSSL_MFSTS (IG read only)', 8700, NULL, 'MAPPED', 'tab CG_M_TAB_1');
    m('BLOCK', 'VSSL_CNTNRS', 'REGION', 'VSSL_CNTNRS (IG read only)', 8700, NULL, 'MAPPED', 'tab CG_M_TAB_1');
    m('BLOCK', 'VSSL_BLS', 'REGION', 'VSSL_BLS (IG read only)', 8700, NULL, 'MAPPED', 'tab CG_M_TAB_1');
    m('BLOCK', 'VSSL_BL_ITEMS', 'REGION', 'VSSL_BL_ITEMS (IG read only)', 8700, NULL, 'MAPPED', 'tab CG_M_TAB_1');
    m('BLOCK', 'BL_OWNER', 'REGION', 'BL_OWNER (IG read only)', 8700, NULL, 'MAPPED', 'tab CG_M_TAB_1');
    m('CANVAS', 'CG$TAB_1', 'REGION', 'CG_TAB_1 (Tabs Container, 5 static tab pages)', 8700, 'SPSS8700.BL_DETAILS', 'MAPPED', 'BL details');
    m('TRIGGER', 'VSSL_BLS.POST-QUERY (FILL_STRG_REQ/FILL_VYG/FILL_LOAD_PERMIT/FILL_DLVY_ORDER/FILL_DCLTN)', 'DYNAMIC_ACTION', 'VSSL_BLS SELECTION', 8700, 'SPSS8700.BL_DETAILS', 'MAPPED', NULL);
    m('TRIGGER', 'POST-QUERY CGFK$QRY_* (all blocks)', 'REGION', 'grid SQL joins', 8700, NULL, 'MAPPED', 'names in the query');
    m('TRIGGER', 'SEARCH_PERIOD.WHEN-NEW-RECORD-INSTANCE', 'PROCESS', 'WHEN-NEW-RECORD-INSTANCE', 8700, 'SPSS8700.WHEN_NEW_RECORD_INSTANCE', 'MAPPED', 'port 34 -> 30, tabs 4/5 hidden');
    m('TRIGGER', 'SEARCH_PERIOD.ITEM_MARK.KEY-NEXT-ITEM / FORM.KEY-EXEQRY', 'DYNAMIC_ACTION', 'SEARCH / ITEM_MARK KEY-NEXT-ITEM', 8700, 'SPSS8700.SEARCH_CHECK', 'MAPPED', NULL);
    m('TRIGGER', 'SEARCH_PERIOD.PERIOD_STRT / PERIOD_END.WHEN-VALIDATE-ITEM', 'DYNAMIC_ACTION', 'PERIOD_* WHEN-VALIDATE-ITEM', 8700, NULL, 'MAPPED', 'FORMS_APX.HIJRI_DATE_ERROR');
    m('TRIGGER', 'VSSL_BLS.WHEN-NEW-RECORD-INSTANCE', NULL, NULL, 8700, NULL, 'DROPPED', 'display status for brokers - spec D4');
    m('PROGRAM_UNIT', 'EXEC_FUNS / ADJ_FUNS / DSP_BL_CNTNRS / DSP_CNTNR_BLS', NULL, NULL, 8700, NULL, 'DROPPED', 'functions not converted - spec D3');
    m('ITEM', '*_LOV_BUT of the query blocks (enter-query lists)', NULL, NULL, 8700, NULL, 'DROPPED', 'grid column filters - spec D5');
    m('PARAMETER', 'P_MFST_TYPE', NULL, NULL, 8700, NULL, 'DROPPED', 'spec D6');
END;
/
