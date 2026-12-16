-- =============================================================================
-- SPSS8720 - migration registry rows (scripts/create_migration_registry.sql)
-- Purpose : MIG_FORM_REGISTRY row for the form + one MIG_OBJECT_MAP row per converted Forms object
--           (traceability; design in scripts/gen_apex_spss8720.py)
-- Form    : SPSS8720.fmb (container inquiry for the reverse inspection, query only + 2 side-menu functions)
-- Author  : Claude Code
-- Date    : 2026-12-16
-- Version : 1.0 (package SPSS8720 version 001)
-- Template/OLB objects (TITLE, TOOLBAR, LSIDE, EDI_MSG, alerts) are DROPPED as in every SPSS form.
-- app_id 203530 = the SPSS application built from f345. Re-runnable. NOT executed.
-- Open decisions: D1 functions registered in SC_SYSTEM_OBJECTS; D2 ORDER BY MFST_DT DESC dropped (grid sorting);
--   D3 DCLTN_ITEMS of the export BL only for manifest type 2 (Forms :GLOBAL.DO_DCLTN_ISN stayed set); D4 DCLTN_ITEMS
--   without port filter (as Forms); D5 ADD_DCLTN_INST uses the current port, not the declaration port (as Forms);
--   D6 VC block row count (Forms 1 record) -> grid; D7 date / LOV buttons of the query blocks dropped.
-- =============================================================================
SET DEFINE OFF

DELETE FROM mig_object_map    WHERE form_name = 'SPSS8720';
DELETE FROM mig_form_registry WHERE form_name = 'SPSS8720';

INSERT INTO mig_form_registry
    (form_name, forms_app, subsystem, app_id, page_from, page_to, page_alias,
     package_name, complexity, status, owner, business_owner, notes)
VALUES
    ('SPSS8720', 'SPSS', 'SPSS', 203530, 8720, 8720, 'SPSS8720',
     'SPSS8720', 'MEDIUM', 'DESIGN', NULL, NULL,
     'شاشة استعلام عن حاوية: بحث برقم الحاوية + 4 جداول متسلسلة للقراءة فقط + وظيفتا إضافة تعليمات؛ package SPSS8720 001 not compiled');

DECLARE
    PROCEDURE m (p_type    VARCHAR2, p_name   VARCHAR2, p_comp  VARCHAR2, p_comp_name VARCHAR2,
                 p_page    NUMBER,   p_member VARCHAR2, p_status VARCHAR2, p_notes   VARCHAR2)
    IS
    BEGIN
        INSERT INTO mig_object_map
            (form_name, forms_object_type, forms_object_name, apex_comp_type,
             apex_comp_name, page_id, plsql_member, status, notes)
        VALUES ('SPSS8720', p_type, p_name, p_comp, p_comp_name, p_page, p_member, p_status, p_notes);
    END m;
BEGIN
    m('BLOCK', 'SEARCH_BLK', 'REGION', 'SEARCH_BLK (Static)', 8720, 'SPSS8720.SEARCH_CHECK', 'MAPPED', 'container mark + button SEARCH');
    m('ITEM', 'SEARCH_BLK.SEARCH_CNTNR', 'ITEM', 'P8720_SEARCH_CNTNR', 8720, NULL, 'MAPPED', 'Required, Upper, LIKE');
    m('BLOCK', 'VC', 'REGION', 'VC (IG read only)', 8720, NULL, 'MAPPED', 'VSSL_CNTNRS CNTNR_MRK LIKE; D2, D6');
    m('BLOCK', 'VBI', 'REGION', 'VBI (IG read only, RDS)', 8720, NULL, 'MAPPED', 'relation CGFK$VBI_VC_FK via P8720_VC_ROW_ID');
    m('BLOCK', 'SEA_DLVY_ITEMS', 'REGION', 'SEA_DLVY_ITEMS (IG read only, RDS)', 8720, NULL, 'MAPPED', 'relation CGFK$SDI_VBI_FK via P8720_VBI_ROW_ID');
    m('BLOCK', 'DCLTN_ITEMS', 'REGION', 'DCLTN_ITEMS (IG read only, RDS)', 8720, NULL, 'MAPPED', 'SDO_DCLTN_ISN / export BL DCLTN_ISN; D3, D4');
    m('TRIGGER', 'VC.POST-QUERY (transfer voyage, MEAN_MFST_TYPE3, CGFK$QRY_VC_VC_CT_FK)', 'REGION', 'grid VC SQL', 8720, NULL, 'MAPPED', 'scalar subqueries');
    m('TRIGGER', 'POST-QUERY CGFK$QRY_* (VBI, SEA_DLVY_ITEMS, DCLTN_ITEMS)', 'REGION', 'grid SQL joins', 8720, NULL, 'MAPPED', 'names in the query');
    m('TRIGGER', 'VC / VBI / SEA_DLVY_ITEMS.WHEN-NEW-RECORD-INSTANCE', 'DYNAMIC_ACTION', '<block> SELECTION CHANGE', 8720, NULL, 'MAPPED', 'set ROWID item + refresh details');
    m('TRIGGER', 'SEARCH_BLK.SEARCH_CNTNR.KEY-NEXT-ITEM / FORM.KEY-EXEQRY', 'DYNAMIC_ACTION', 'SEARCH / SEARCH_CNTNR KEY-NEXT-ITEM', 8720, 'SPSS8720.SEARCH_CHECK', 'MAPPED', NULL);
    m('PROGRAM_UNIT', 'EXEC_FUNS (CONFIRM)', 'DYNAMIC_ACTION', 'ADD_CNTNR_INST / ADD_DCLTN_INST EXECUTE-FUNCTION', 8720, 'SPSS8720.CHECK_FUNCTION', 'MAPPED', 'custom events of the functions drawer; D1');
    m('PROGRAM_UNIT', 'ADD_INSTRUCTION', 'DYNAMIC_ACTION', 'FUNCTION CONFIRMED', 8720, 'SPSS8720.EXEC_FUNS', 'MAPPED', 'CSTMS_INSTS, DCLTN_SUSPNS, DECLARATIONS; D5');
    m('PROGRAM_UNIT', 'ADJ_FUNS', NULL, NULL, 8720, NULL, 'DROPPED', 'NULL body in Forms');
    m('TRIGGER', 'date KEY-LISTVAL / KEY-F4 / WHEN-VALIDATE-ITEM of query-only items', NULL, NULL, 8720, NULL, 'DROPPED', 'read-only grids; D7');
    m('TRIGGER', 'ON-ERROR / PRE-QUERY (Designer)', NULL, NULL, 8720, NULL, 'DROPPED', 'no DML / no enter-query in the grids');
END;
/
