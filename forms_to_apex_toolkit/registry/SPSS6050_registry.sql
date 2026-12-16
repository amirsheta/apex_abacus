-- =============================================================================
-- SPSS6050 - migration registry rows (scripts/create_migration_registry.sql)
-- Purpose : MIG_FORM_REGISTRY row for the form + one MIG_OBJECT_MAP row per converted Forms object
--           (traceability, analysis/SPSS6050/SPSS6050_apex_page_spec.md)
-- Form    : SPSS6050.fmb (بيانات بوالص المفتحات والمتروكات بالميناء البحري)
-- Author  : Claude Code
-- Date    : 2026-12-16
-- Version : 1.0 (package SPSS6050 version 001)
-- Template/OLB objects (TITLE, TOOLBAR, LSIDE, EDI_MSG, NIB / CGBS / CGTE units, alerts) are DROPPED as in every
-- SPSS form (f345 page template / page 0); they are not listed one by one here.
-- app_id 203530 = the SPSS application built from f345. Re-runnable: deletes the form's rows first.
-- NOT executed.
-- =============================================================================
SET DEFINE OFF

DELETE FROM mig_object_map    WHERE form_name = 'SPSS6050';
DELETE FROM mig_form_registry WHERE form_name = 'SPSS6050';

INSERT INTO mig_form_registry
    (form_name, forms_app, subsystem, app_id, page_from, page_to, page_alias,
     package_name, complexity, status, owner, business_owner, notes)
VALUES
    ('SPSS6050', 'SPSS', 'SPSS', 203530, 6050, 6050, 'SPSS6050',
     'SPSS6050', 'LOW', 'DESIGN', NULL, NULL,
     'بوالص مفتحة / مسلمة مضى على تفريغها أكثر من 60 يوماً (SD_PORTS + VSSL_BLS query only + CHECK_BL + CD10_BLS_REV -> SPSS6100) - page 6050; package SPSS6050 001 not compiled');

DECLARE
    PROCEDURE m (p_type    VARCHAR2, p_name   VARCHAR2, p_comp  VARCHAR2, p_comp_name VARCHAR2,
                 p_page    NUMBER,   p_member VARCHAR2, p_status VARCHAR2, p_notes   VARCHAR2)
    IS
    BEGIN
        INSERT INTO mig_object_map
            (form_name, forms_object_type, forms_object_name, apex_comp_type,
             apex_comp_name, page_id, plsql_member, status, notes)
        VALUES ('SPSS6050', p_type, p_name, p_comp, p_comp_name, p_page, p_member, p_status, p_notes);
    END m;
BEGIN
    m('BLOCK', 'SD_PORTS', 'REGION', 'SD_PORTS (Static)', 6050, 'SPSS6050.WHEN_NEW_FORM_INSTANCE', 'MAPPED', 'control block of P_CURR_PORT_CD');
    m('ITEM', 'SD_PORTS.PORT_CD', 'ITEM', 'P6050_PORT_CD', 6050, NULL, 'MAPPED', 'readonly');
    m('ITEM', 'SD_PORTS.PORT_NAME', 'ITEM', 'P6050_PORT_NAME', 6050, NULL, 'MAPPED', 'readonly');
    m('ITEM', 'SD_PORTS.CHOICE', 'ITEM', 'P6050_CHOICE', 6050, NULL, 'MAPPED', 'Select List STATIC2, default 1');
    m('TRIGGER', 'SD_PORTS.CHOICE.KEY-NEXT-ITEM', 'DYNAMIC_ACTION', 'CHOICE KEY-NEXT-ITEM', 6050, NULL, 'MAPPED', 'refresh grid');
    m('BLOCK', 'VSSL_BLS', 'REGION', 'VSSL_BLS (Interactive Grid, u)', 6050, 'SPSS6050.VSSL_BLS_SAVE_ROW', 'MAPPED', 'query only + CHECK_BL');
    m('TRIGGER', 'VSSL_BLS.PRE-QUERY', 'REGION', 'VSSL_BLS SQL', 6050, NULL, 'MAPPED', 'DEFAULT_WHERE by CHOICE in the SQL');
    m('TRIGGER', 'VSSL_BLS.POST-QUERY', 'REGION', 'VSSL_BLS SQL', 6050, NULL, 'MAPPED', 'DO_NBR / OWNER_NAME scalar subqueries');
    m('ITEM', 'VSSL_BLS.MFST_NBR', 'IG_COLUMN', 'MFST_NBR', 6050, NULL, 'MAPPED', NULL);
    m('ITEM', 'VSSL_BLS.MFST_NBR2', NULL, NULL, 6050, NULL, 'DROPPED', 'enter-query LOV button -> grid search (spec D5)');
    m('LOV', 'CGFK$VSSL_BLS_MFST_NBR', NULL, NULL, 6050, NULL, 'DROPPED', 'enter-query LOV -> grid search (spec D5)');
    m('ITEM', 'VSSL_BLS.MFST_DT', 'IG_COLUMN', 'MFST_DT', 6050, NULL, 'MAPPED', 'Hijri text');
    m('ITEM', 'VSSL_BLS.BL_SEQ', 'IG_COLUMN', 'BL_SEQ', 6050, NULL, 'MAPPED', NULL);
    m('ITEM', 'VSSL_BLS.OWNER_NAME', 'IG_COLUMN', 'OWNER_NAME', 6050, NULL, 'MAPPED', NULL);
    m('ITEM', 'VSSL_BLS.BL_SHPMT_GNRL_DESC', 'IG_COLUMN', 'BL_SHPMT_GNRL_DESC', 6050, NULL, 'MAPPED', NULL);
    m('ITEM', 'VSSL_BLS.BL_TOT_ITEMS', 'IG_COLUMN', 'BL_TOT_ITEMS', 6050, NULL, 'MAPPED', NULL);
    m('ITEM', 'VSSL_BLS.DO_NBR', 'IG_COLUMN', 'DO_NBR', 6050, NULL, 'MAPPED', NULL);
    m('ITEM', 'VSSL_BLS.CHECK_BL', 'IG_COLUMN', 'CHECK_BL', 6050, 'SPSS6050.VSSL_BLS_SAVE_ROW', 'MAPPED', 'LOV_YES_NO 1/2 (spec D4)');
    m('TRIGGER', 'VSSL_BLS.CHECK_BL.WHEN-VALIDATE-ITEM', 'PROCESS', 'VSSL_BLS - Save Interactive Grid Data', 6050, 'SPSS6050.VSSL_BLS_SAVE_ROW', 'MAPPED', 'collection SPSS6050_SELECTED_BLS');
    m('ITEM', 'VSSL_BLS.PORT_CD / MFST_TYPE / BL_STA_CD / BL_UNLD_DT / OWNER_NBR / DLVRY_PORT_CD', NULL, NULL, 6050, NULL, 'DROPPED', 'no canvas; used in the SQL only');
    m('TRIGGER', 'FORM.WHEN-NEW-FORM-INSTANCE', 'PROCESS', 'WHEN-NEW-FORM-INSTANCE', 6050, 'SPSS6050.WHEN_NEW_FORM_INSTANCE', 'MAPPED', NULL);
    m('TRIGGER', 'FORM.WHEN-WINDOW-ACTIVATED', 'PROCESS', 'WHEN-NEW-FORM-INSTANCE', 6050, 'SPSS6050.WHEN_NEW_FORM_INSTANCE', 'MAPPED', 'every page load');
    m('PROGRAM_UNIT', 'EXEC_FUNS', 'PROCESS', 'EXECUTE-FUNCTION', 6050, 'SPSS6050.EXEC_FUNS', 'MAPPED', 'CD10_BLS_REV -> page 6100 (spec D1)');
    m('PROGRAM_UNIT', 'ADJ_FUNS', 'PROCESS', 'ADJ_FUNS', 6050, 'SPSS6050.ADJ_FUNS', 'MAPPED', NULL);
    m('PROGRAM_UNIT', 'CGDV$POPULATE_DYNAMIC_LISTS', NULL, NULL, 6050, NULL, 'DROPPED', 'lists of items without canvas');
    m('PARAMETER', 'P_CURR_PORT_CD', 'APPLICATION_ITEM', 'P_CURR_PORT_CD', NULL, NULL, 'MAPPED', 'f345 session state');
    m('PARAMETER', 'P_CLASS_CD', 'APPLICATION_ITEM', 'P_CLASS_CD', NULL, NULL, 'MAPPED', 'f345 session state');
    m('PARAMETER', 'P_MODULE_ID', 'ITEM', 'P6050_MODULE_ID', 6050, NULL, 'MAPPED', 'f345 session state');
END;
/

COMMIT;
