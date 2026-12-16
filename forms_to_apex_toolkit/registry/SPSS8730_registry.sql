-- =============================================================================
-- SPSS8730 - migration registry rows (scripts/create_migration_registry.sql)
-- Purpose : MIG_FORM_REGISTRY row for the form + one MIG_OBJECT_MAP row per converted Forms object
--           (traceability; design in scripts/gen_apex_spss8730.py)
-- Form    : SPSS8730.fmb (declaration inquiry: delivery orders and items of a declaration, query only, no functions)
-- Author  : Claude Code
-- Date    : 2026-12-16
-- Version : 1.0 (package SPSS8730 version 001)
-- Template/OLB objects (TITLE, TOOLBAR, LSIDE, EDI_MSG, alerts) are DROPPED as in every SPSS form.
-- app_id 203530 = the SPSS application built from f345. Re-runnable. NOT executed.
-- Open decisions: D1 DCLTN_ITEMS has no relation in the form (would query every row) -> filtered by the selected
--   declaration (PORT_CD + DCLTN_ISN); D2 Forms opens in enter-query mode -> grid DCLTN empty until SEARCH (hidden flag
--   P8730_QUERIED), port required, other criteria optional (query by example, equality); D3 DCLTN_TYPE_CD LOV on
--   DCLTN_TYPES -> reused Select List LOV_DCLTN_TYPE (CG_REF_CODES DCLTN_TYPE, assumed same codes); D4 name beside
--   DCLTN_IMPR_NBR is IMPORTERS by AGENT_NBR (as Forms POST-QUERY, label importer) - kept; D5 insert-related checks
--   (CGFK$CHK importer / agent, ON-ERROR constraint texts, WHEN-CREATE-RECORD insert) dropped, no DML; D6 Forms ORDER BY
--   DCLTN_DT DESC / PRCSD_ITEM_SEQ -> no ORDER BY (IG rule); D7 POST-QUERY lookups use MAX() / outer joins instead of
--   raising NO_DATA_FOUND messages; D8 hidden key columns (PORT_CD, ITEM_ISN, DO_NBR2, MFST_TYPE ...) not shown;
--   forms_parity: query-only key items DCLTN_ISN2 / DCLTN_TYPE_CD / DCLTN_NBR / DCLTN_DT are search criteria (typeable on
--   purpose); buttons PORT_CD42 -> Popup LOV, DCLTN_TYPE_CD2 -> Select List.
-- =============================================================================
SET DEFINE OFF

DELETE FROM mig_object_map    WHERE form_name = 'SPSS8730';
DELETE FROM mig_form_registry WHERE form_name = 'SPSS8730';

INSERT INTO mig_form_registry
    (form_name, forms_app, subsystem, app_id, page_from, page_to, page_alias,
     package_name, complexity, status, owner, business_owner, notes)
VALUES
    ('SPSS8730', 'SPSS', 'SPSS', 203530, 8730, 8730, 'SPSS8730',
     'SPSS8730', 'LOW', 'DESIGN', NULL, NULL,
     'شاشة استعلام عن أذونات تسليم البيان: بحث بمفاتيح البيان + جدول البيانات + تبويبات للقراءة فقط (أصناف البيان / أذونات التسليم / أصنافها)؛ package SPSS8730 001 not compiled');

DECLARE
    PROCEDURE m (p_type    VARCHAR2, p_name   VARCHAR2, p_comp  VARCHAR2, p_comp_name VARCHAR2,
                 p_page    NUMBER,   p_member VARCHAR2, p_status VARCHAR2, p_notes   VARCHAR2)
    IS
    BEGIN
        INSERT INTO mig_object_map
            (form_name, forms_object_type, forms_object_name, apex_comp_type,
             apex_comp_name, page_id, plsql_member, status, notes)
        VALUES ('SPSS8730', p_type, p_name, p_comp, p_comp_name, p_page, p_member, p_status, p_notes);
    END m;
BEGIN
    m('BLOCK', 'DCLTN (key items)', 'REGION', 'DCLTN_SEARCH (Static)', 8730, 'SPSS8730.SEARCH_CHECK', 'MAPPED', 'query by example + button SEARCH; D2');
    m('ITEM', 'DCLTN.PORT_CD4', 'ITEM', 'P8730_PORT_CD4 (Popup LOV LOV_SD_PORTS)', 8730, 'SPSS8730.PORT_CD4_VALIDATION', 'MAPPED', 'Required, default user port');
    m('ITEM', 'DCLTN.PORT_CD42 (LOV button)', 'ITEM', 'P8730_PORT_CD4 Popup LOV', 8730, NULL, 'MAPPED', 'PORTS_LOV form');
    m('ITEM', 'DCLTN.L_SDP_PORT_NAME', 'ITEM', 'P8730_L_SDP_PORT_NAME', 8730, NULL, 'MAPPED', 'Additional Output');
    m('ITEM', 'DCLTN.DCLTN_ISN2', 'ITEM', 'P8730_DCLTN_ISN2', 8730, NULL, 'MAPPED', 'criterion');
    m('ITEM', 'DCLTN.DCLTN_TYPE_CD', 'ITEM', 'P8730_DCLTN_TYPE_CD (Select List LOV_DCLTN_TYPE)', 8730, NULL, 'MAPPED', 'D3');
    m('ITEM', 'DCLTN.DCLTN_TYPE_CD2 (LOV button)', 'ITEM', 'P8730_DCLTN_TYPE_CD Select List', 8730, NULL, 'MAPPED', 'D3');
    m('ITEM', 'DCLTN.DCLTN_NBR', 'ITEM', 'P8730_DCLTN_NBR', 8730, NULL, 'MAPPED', 'criterion');
    m('ITEM', 'DCLTN.DCLTN_DT', 'ITEM', 'P8730_DCLTN_DT (Hijri)', 8730, 'FORMS_APX.HIJRI_DATE_ERROR', 'MAPPED', 'criterion');
    m('BLOCK', 'DCLTN', 'REGION', 'DCLTN (IG read only)', 8730, NULL, 'MAPPED', 'D2, D4, D6');
    m('BLOCK', 'DCLTN_ITEMS', 'REGION', 'DCLTN_ITEMS (IG read only, RDS)', 8730, NULL, 'MAPPED', 'D1');
    m('BLOCK', 'SDO', 'REGION', 'SDO (IG read only, RDS)', 8730, NULL, 'MAPPED', 'relation CGFK$SDO_DCLTN_FK via P8730_DCLTN_ROW_ID');
    m('BLOCK', 'SEA_DLVY_ITEMS', 'REGION', 'SEA_DLVY_ITEMS (IG read only, RDS)', 8730, NULL, 'MAPPED', 'relation CGFK$SDI_SDO_FK via P8730_SDO_ROW_ID');
    m('TRIGGER', 'DCLTN.WHEN-CREATE-RECORD', 'PROCESS', 'WHEN-CREATE-RECORD (Before Header)', 8730, 'SPSS8730.WHEN_CREATE_RECORD', 'MAPPED', 'default port + name');
    m('TRIGGER', 'DCLTN.PORT_CD4.WHEN-VALIDATE-ITEM', 'DYNAMIC_ACTION', 'PORT_CD4 WHEN-VALIDATE-ITEM', 8730, 'SPSS8730.PORT_CD4_VALIDATION', 'MAPPED', 'D5');
    m('TRIGGER', 'DCLTN.DCLTN_DT.WHEN-VALIDATE-ITEM', 'DYNAMIC_ACTION', 'DCLTN_DT WHEN-VALIDATE-ITEM', 8730, 'FORMS_APX.HIJRI_DATE_ERROR', 'MAPPED', NULL);
    m('TRIGGER', 'DCLTN / SDO / SEA_DLVY_ITEMS POST-QUERY', 'REGION', 'grid SQL', 8730, NULL, 'MAPPED', 'lookups as joins; D7');
    m('RELATION', 'CGFK$SDO_DCLTN_FK', 'DYNAMIC_ACTION', 'DCLTN SELECTION CHANGE', 8730, NULL, 'MAPPED', 'set ROWID item + refresh details');
    m('RELATION', 'CGFK$SDI_SDO_FK', 'DYNAMIC_ACTION', 'SDO SELECTION CHANGE', 8730, NULL, 'MAPPED', 'set ROWID item + refresh SEA_DLVY_ITEMS');
    m('TRIGGER', 'ON-ERROR / CGFK$CHK_* / CGTE$CHECK_CONSTRAINT_VIO', NULL, NULL, 8730, NULL, 'DROPPED', 'no DML; D5');
    m('PROGRAM_UNIT', 'EXEC_FUNS / ADJ_FUNS', NULL, NULL, 8730, NULL, 'DROPPED', 'NULL bodies in Forms');
    m('PROGRAM_UNIT', 'CGDV$POPULATE_DYNAMIC_LISTS (SDO.MFST_TYPE)', NULL, NULL, 8730, NULL, 'DROPPED', 'hidden column; D8');
END;
/
