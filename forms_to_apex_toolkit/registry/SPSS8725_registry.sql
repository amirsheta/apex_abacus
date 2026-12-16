-- =============================================================================
-- SPSS8725 - migration registry rows (scripts/create_migration_registry.sql)
-- Purpose : MIG_FORM_REGISTRY row for the form + one MIG_OBJECT_MAP row per converted Forms object
--           (traceability; design in scripts/gen_apex_spss8725.py)
-- Form    : SPSS8725.fmb (export container inquiry, query only, no functions)
-- Author  : Claude Code
-- Date    : 2026-12-16
-- Version : 1.0 (package SPSS8725 version 001)
-- Template/OLB objects (TITLE, TOOLBAR, LSIDE, EDI_MSG, alerts) are DROPPED as in every SPSS form.
-- app_id 203530 = the SPSS application built from f345. Re-runnable. NOT executed.
-- Open decisions: D1 VSSL_CNTNRS block (Forms 1 record) -> read-only grid (several containers of the same mark on the
--   latest date are all listed); D2 MAX(MFST_DT) subquery over every manifest type, then MFST_TYPE = 2 (as Forms: no row
--   when the latest manifest of the mark is not export); D3 KEY-NEXT-ITEM ":SEARCH_CNTNR := NULL" dropped (the mark
--   stays in the field); D4 hidden key items of the blocks (PORT_CD, MFST_TYPE, BL_SEQ ...) and the LOV button
--   MFST_TYPE2 not shown; D5 POST-QUERY lookups use MAX() instead of raising TOO_MANY_ROWS.
-- =============================================================================
SET DEFINE OFF

DELETE FROM mig_object_map    WHERE form_name = 'SPSS8725';
DELETE FROM mig_form_registry WHERE form_name = 'SPSS8725';

INSERT INTO mig_form_registry
    (form_name, forms_app, subsystem, app_id, page_from, page_to, page_alias,
     package_name, complexity, status, owner, business_owner, notes)
VALUES
    ('SPSS8725', 'SPSS', 'SPSS', 203530, 8725, 8725, 'SPSS8725',
     'SPSS8725', 'LOW', 'DESIGN', NULL, NULL,
     'شاشة استعلام عن حاوية صادر: بحث برقم الحاوية + جدولان للقراءة فقط (الحاوية / أصناف البوالص)؛ package SPSS8725 001 not compiled');

DECLARE
    PROCEDURE m (p_type    VARCHAR2, p_name   VARCHAR2, p_comp  VARCHAR2, p_comp_name VARCHAR2,
                 p_page    NUMBER,   p_member VARCHAR2, p_status VARCHAR2, p_notes   VARCHAR2)
    IS
    BEGIN
        INSERT INTO mig_object_map
            (form_name, forms_object_type, forms_object_name, apex_comp_type,
             apex_comp_name, page_id, plsql_member, status, notes)
        VALUES ('SPSS8725', p_type, p_name, p_comp, p_comp_name, p_page, p_member, p_status, p_notes);
    END m;
BEGIN
    m('BLOCK', 'SEARCH_BLK', 'REGION', 'SEARCH_BLK (Static)', 8725, 'SPSS8725.SEARCH_CHECK', 'MAPPED', 'container mark + button SEARCH');
    m('ITEM', 'SEARCH_BLK.SEARCH_CNTNR', 'ITEM', 'P8725_SEARCH_CNTNR', 8725, NULL, 'MAPPED', 'Required, Upper, equality');
    m('BLOCK', 'VSSL_CNTNRS', 'REGION', 'VSSL_CNTNRS (IG read only)', 8725, NULL, 'MAPPED', 'latest MFST_DT, MFST_TYPE 2; D1, D2');
    m('BLOCK', 'VSSL_BL_ITEMS', 'REGION', 'VSSL_BL_ITEMS (IG read only)', 8725, NULL, 'MAPPED', 'relation CGFK$VBI_VC_FK via P8725_VC_ROW_ID');
    m('TRIGGER', 'VSSL_CNTNRS.PRE-QUERY', 'REGION', 'grid VSSL_CNTNRS SQL', 8725, NULL, 'MAPPED', 'CNTNR_MRK = :P8725_SEARCH_CNTNR');
    m('TRIGGER', 'VSSL_CNTNRS.POST-QUERY', 'REGION', 'grid VSSL_CNTNRS SQL', 8725, NULL, 'MAPPED', 'ship, departure, agent, type; D5');
    m('TRIGGER', 'VSSL_BL_ITEMS.POST-QUERY', 'REGION', 'grid VSSL_BL_ITEMS SQL', 8725, NULL, 'MAPPED', 'BL, declaration, status, broker; D5');
    m('TRIGGER', 'SEARCH_BLK.SEARCH_CNTNR.KEY-NEXT-ITEM', 'DYNAMIC_ACTION', 'SEARCH / SEARCH_CNTNR KEY-NEXT-ITEM', 8725, 'SPSS8725.SEARCH_CHECK', 'MAPPED', 'D3');
    m('RELATION', 'CGFK$VBI_VC_FK', 'DYNAMIC_ACTION', 'VSSL_CNTNRS SELECTION CHANGE', 8725, NULL, 'MAPPED', 'set ROWID item + refresh detail');
    m('ITEM', 'VSSL_BL_ITEMS.MFST_TYPE2 (LOV button)', NULL, NULL, 8725, NULL, 'DROPPED', 'not displayed; D4');
    m('PROGRAM_UNIT', 'EXEC_FUNS / ADJ_FUNS', NULL, NULL, 8725, NULL, 'DROPPED', 'NULL bodies in Forms');
    m('TRIGGER', 'ON-ERROR (Designer)', NULL, NULL, 8725, NULL, 'DROPPED', 'no DML in the grids');
END;
/
