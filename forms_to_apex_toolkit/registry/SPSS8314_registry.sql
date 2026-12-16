-- =============================================================================
-- SPSS8314 - migration registry rows (scripts/create_migration_registry.sql)
-- Purpose : MIG_FORM_REGISTRY row for the form + one MIG_OBJECT_MAP row per converted Forms object
--           (traceability, analysis/SPSS8314/SPSS8314_apex_page_spec.md)
-- Form    : SPSS8314.fmb (copy of SPSS8312 - report parameters of SPSS8312.REP, export declarations from the storage area)
-- Author  : Claude Code
-- Date    : 2026-12-16
-- Version : 1.0 (package SPSS8314 version 001, report SPSS8312_ARD reused)
-- Template/OLB objects (TITLE, TOOLBAR, LSIDE, ZATCA_LOGOS, alerts) are DROPPED as in every SPSS form
-- (f345 page template / page 0); they are not listed one by one here.
-- app_id 203530 = the SPSS application built from f345. Re-runnable: deletes the form's rows first.
-- NOT executed.
-- =============================================================================
SET DEFINE OFF

DELETE FROM mig_object_map    WHERE form_name = 'SPSS8314';
DELETE FROM mig_form_registry WHERE form_name = 'SPSS8314';

INSERT INTO mig_form_registry
    (form_name, forms_app, subsystem, app_id, page_from, page_to, page_alias,
     package_name, complexity, status, owner, business_owner, notes)
VALUES
    ('SPSS8314', 'SPSS', 'SPSS', 203530, 8314, 8314, 'SPSS8314',
     'SPSS8314', 'LOW', 'DESIGN', NULL, NULL,
     'نسخة من SPSS8312 تشغل SPSS8312.REP - صفحة تقرير 8314 تستدعي SPSS8312_ARD؛ package SPSS8314 001 not compiled');

DECLARE
    PROCEDURE m (p_type    VARCHAR2, p_name   VARCHAR2, p_comp  VARCHAR2, p_comp_name VARCHAR2,
                 p_page    NUMBER,   p_member VARCHAR2, p_status VARCHAR2, p_notes   VARCHAR2)
    IS
    BEGIN
        INSERT INTO mig_object_map
            (form_name, forms_object_type, forms_object_name, apex_comp_type,
             apex_comp_name, page_id, plsql_member, status, notes)
        VALUES ('SPSS8314', p_type, p_name, p_comp, p_comp_name, p_page, p_member, p_status, p_notes);
    END m;
BEGIN
    m('BLOCK', 'CALLING_PARAMETERS', 'REGION', 'CALLING_PARAMETERS (Static)', 8314, NULL, 'MAPPED', 'report parameters');
    m('ITEM', 'CALLING_PARAMETERS.START_DT', 'ITEM', 'P8314_START_DT', 8314, NULL, 'MAPPED', 'Hijri text');
    m('ITEM', 'CALLING_PARAMETERS.END_DT', 'ITEM', 'P8314_END_DT', 8314, NULL, 'MAPPED', 'Hijri text');
    m('ITEM', 'CALLING_PARAMETERS.P_IMPR_NBR', 'ITEM', 'P8314_P_IMPR_NBR', 8314, 'SPSS8314.IMPR_NBR_VALIDATION', 'MAPPED', 'Popup LOV LOV_IMPR');
    m('ITEM', 'CALLING_PARAMETERS.IMPR_NBR_B', 'ITEM', 'P8314_P_IMPR_NBR', 8314, NULL, 'MAPPED', 'LOV button -> Popup LOV');
    m('ITEM', 'CALLING_PARAMETERS.P_IMPR_NAME', 'ITEM', 'P8314_P_IMPR_NAME', 8314, NULL, 'MAPPED', 'Additional Output');
    m('ITEM', 'CALLING_PARAMETERS.CHPT_CODE', 'ITEM', 'P8314_CHPT_CODE', 8314, 'SPSS8314.CHPT_CODE_VALIDATION', 'MAPPED', 'Popup LOV LOV_TARIFF_CHAPTERS');
    m('ITEM', 'CALLING_PARAMETERS.CHPT_CODE2', 'ITEM', 'P8314_CHPT_CODE', 8314, NULL, 'MAPPED', 'LOV button -> Popup LOV');
    m('ITEM', 'CALLING_PARAMETERS.CHPT_ARBC_DESC', 'ITEM', 'P8314_CHPT_ARBC_DESC', 8314, NULL, 'MAPPED', 'Additional Output');
    m('ITEM', 'CALLING_PARAMETERS.HRMNZD_CODE', 'ITEM', 'P8314_HRMNZD_CODE', 8314, 'SPSS8314.HRMNZD_CODE_VALIDATION', 'MAPPED', 'Popup LOV SPSS8314_HARMONIZED_TARIFF');
    m('ITEM', 'CALLING_PARAMETERS.SECT_LOV', 'ITEM', 'P8314_HRMNZD_CODE', 8314, NULL, 'MAPPED', 'LOV button -> Popup LOV');
    m('ITEM', 'CALLING_PARAMETERS.ITEM_ARBC_DESC', 'ITEM', 'P8314_ITEM_ARBC_DESC', 8314, NULL, 'MAPPED', 'Additional Output');
    m('ITEM', 'CALLING_PARAMETERS.P_PORT_CD / P_LOV_PORT / P_PORT_NAME / P_CTRY_CD / P_CTRY_DESC / ITEM298', NULL, NULL, 8314, NULL, 'DROPPED', 'no canvas (spec D3)');
    m('PROGRAM_UNIT', 'PORTS', NULL, NULL, 8314, NULL, 'DROPPED', 'never called (spec D3)');
    m('PROGRAM_UNIT', 'CHECK_VAL', 'DYNAMIC_ACTION', 'REPORT_PRINT', 8314, 'SPSS8314.PRINT_CHECK_VAL', 'MAPPED', 'ardpdf link of SPSS8312_ARD (spec D13)');
    m('PROGRAM_UNIT', 'PRINT_CHECK_VAL', NULL, NULL, 8314, NULL, 'DROPPED', 'unused in Forms (spec D1)');
    m('PROGRAM_UNIT', 'CALL_CHPT_LOV', 'ITEM', 'P8314_CHPT_CODE', 8314, NULL, 'MAPPED', 'Popup LOV');
    m('TRIGGER', 'FORM.WHEN-NEW-FORM-INSTANCE', 'PROCESS', 'WHEN-NEW-FORM-INSTANCE', 8314, 'SPSS8314.WHEN_NEW_FORM_INSTANCE', 'MAPPED', NULL);
    m('TRIGGER', 'FORM.KEY-PRINT / KEY-F4 / KEY-F5', 'DYNAMIC_ACTION', 'REPORT_PRINT', 8314, 'SPSS8314.PRINT_CHECK_VAL', 'MAPPED', 'page 0 PRINT');
    m('PARAMETER', 'P_MODULE_ID', 'ITEM', 'P8314_MODULE_ID', 8314, NULL, 'MAPPED', 'f345 session state');
END;
/

COMMIT;
