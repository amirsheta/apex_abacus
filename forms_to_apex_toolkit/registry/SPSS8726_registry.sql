-- =============================================================================
-- SPSS8726 - migration registry rows (scripts/create_migration_registry.sql)
-- Purpose : MIG_FORM_REGISTRY row for the form + one MIG_OBJECT_MAP row per converted Forms object
--           (traceability; design in scripts/gen_apex_spss8726.py)
-- Form    : SPSS8726.fmb (report parameter form of SPSS8726.rdf - cleared transactions of import manifests)
-- Author  : Claude Code
-- Date    : 2026-12-16
-- Version : 1.0 (package SPSS8726 version 001, report SPSS8726_ARD)
-- Template/OLB objects (TITLE, TOOLBAR, LSIDE, alerts, ZATCA_LOGOS) are DROPPED as in every SPSS form.
-- app_id 203530 = the SPSS application built from f345. Re-runnable. NOT executed.
-- Open decisions: D1 the Forms count (VSSL_CNTNRS x VSSL_BL_ITEMS) is wider than the report query (+ VSSL_BLS +
--   declaration status 5): an empty report is possible; D2 no port filter (all ports), the user port only names the
--   header; D3 G1 formulas read PORT_CD / MFST_TYPE of the first BL row; D4 CF_DPTR_DT handler without RETURN -> NULL;
--   D5 TOO_MANY_ROWS -> NULL; D6 SCREEN / PRINTER one PRINT button.
-- =============================================================================
SET DEFINE OFF

DELETE FROM mig_object_map    WHERE form_name = 'SPSS8726';
DELETE FROM mig_form_registry WHERE form_name = 'SPSS8726';

INSERT INTO mig_form_registry
    (form_name, forms_app, subsystem, app_id, page_from, page_to, page_alias,
     package_name, complexity, status, owner, business_owner, notes)
VALUES
    ('SPSS8726', 'SPSS', 'SPSS', 203530, 8726, 8726, 'SPSS8726',
     'SPSS8726', 'LOW', 'DESIGN', NULL, NULL,
     'شاشة تقرير: إحصائية بالمعاملات المفسوحة (من / حتى تاريخ هجري)؛ package SPSS8726 001 + SPSS8726_ARD not compiled');

DECLARE
    PROCEDURE m (p_type    VARCHAR2, p_name   VARCHAR2, p_comp  VARCHAR2, p_comp_name VARCHAR2,
                 p_page    NUMBER,   p_member VARCHAR2, p_status VARCHAR2, p_notes   VARCHAR2)
    IS
    BEGIN
        INSERT INTO mig_object_map
            (form_name, forms_object_type, forms_object_name, apex_comp_type,
             apex_comp_name, page_id, plsql_member, status, notes)
        VALUES ('SPSS8726', p_type, p_name, p_comp, p_comp_name, p_page, p_member, p_status, p_notes);
    END m;
BEGIN
    m('BLOCK', 'CALLING_PARAMETERS', 'REGION', 'CALLING_PARAMETERS (Static)', 8726, NULL, 'MAPPED', 'report parameters');
    m('ITEM', 'CALLING_PARAMETERS.START_DT', 'ITEM', 'P8726_START_DT', 8726, NULL, 'MAPPED', 'Hijri, required at print');
    m('ITEM', 'CALLING_PARAMETERS.END_DT', 'ITEM', 'P8726_END_DT', 8726, NULL, 'MAPPED', 'Hijri, required at print');
    m('TRIGGER', 'START_DT / END_DT WHEN-VALIDATE-ITEM', 'DYNAMIC_ACTION', 'START_DT / END_DT WHEN-VALIDATE-ITEM', 8726, NULL, 'MAPPED', 'FORMS_APX.HIJRI_DATE_ERROR');
    m('TRIGGER', 'WHEN-NEW-FORM-INSTANCE', 'PROCESS', 'WHEN-NEW-FORM-INSTANCE', 8726, 'SPSS8726.WHEN_NEW_FORM_INSTANCE', 'MAPPED', 'report number, user port name');
    m('PROGRAM_UNIT', 'CHECK_VAL / PRINT_CHECK_VAL', 'DYNAMIC_ACTION', 'REPORT_PRINT', 8726, 'SPSS8726.PRINT_CHECK_VAL', 'MAPPED', 'count then ardpdf link; D1, D6');
    m('REPORT', 'SPSS8726.rdf', 'PACKAGE', 'SPSS8726_ARD.ARD_SPSS8726', 8726, 'SPSS8726.PRINT_SPSS8726_ARD', 'MAPPED', 'D2-D5');
    m('PROGRAM_UNIT', 'PORTS', NULL, NULL, 8726, NULL, 'DROPPED', 'NULL body in Forms');
    m('BLOCK', 'ZATCA_LOGOS', NULL, NULL, 8726, NULL, 'DROPPED', 'f345 shell');
END;
/
