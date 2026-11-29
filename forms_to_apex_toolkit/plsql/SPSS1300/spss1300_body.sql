-- =============================================================================
-- Package body: SPSS1300   (matches spss1300_spec.sql - f345 standard)
-- Source form : SPSS1300.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 002
-- Author      : Claude Code     Created: 2026-11-29   (see the spec history)
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK (APEX commits the page),
--        parameters named after their binds without I_ / IO_ / O_; page items P<page>_X -> P_X;
--        inside SQL every parameter is qualified with its member name; identifiers <= 30 bytes.
-- Common helpers: FORMS_APX (version 004), called as FORMS_APX.<NAME>.
-- Layout (docs/f345_reference_standard.md §10): PRIVATE HELPERS -> f345 HELPERS -> BLOCK CNTNR_TYPES
-- -> VERSION -> UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only).
-- Status: NOT COMPILED.
-- Change      : 29-11-2026 Claude Code 002 - Des$Form_errors.MSGGETTEXT texts = library CIC_AMSG (Des$Message.mess_list, Arabic),
--               not the English Designer default; previous version: rollback/SPSS1300/messages_v001/
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS1300
AS
    -- PU CGRI$CHK_CNTNR_TYPES: Des$Form_errors.MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists', ...)
    c_msg_containers_exist  CONSTANT VARCHAR2(200) :=
        'لا يمكن حذف  أنواع الحاويات طالما أن التابع حاوية شحن موجود';      -- VSSL_CNTNRS (VC_CT_FK)
    c_msg_storage_exist   CONSTANT VARCHAR2(200) :=
        'لا يمكن حذف  CNTNR_TYPES طالما أن التابع BA_STRG_CNTNRS موجود';   -- BA_STRG_CNTNRS (BSC_CT_FK)

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================

    -- CGRI$CHK_CNTNR_TYPES, first cursor: a container (VSSL_CNTNRS) of the container type exists
    FUNCTION containers_exist (p_cntnr_type_cd IN NUMBER) RETURN BOOLEAN
    IS
        v_cnt NUMBER;
    BEGIN
        SELECT COUNT(1)
          INTO v_cnt
          FROM dual
         WHERE EXISTS (SELECT 1
                         FROM vssl_cntnrs vc
                        WHERE vc.cntnr_type_cd = p_cntnr_type_cd);
        RETURN v_cnt > 0;
    END containers_exist;

    -- CGRI$CHK_CNTNR_TYPES, second cursor: a storage container (BA_STRG_CNTNRS) of the container type exists
    FUNCTION storage_containers_exist (p_cntnr_type_cd IN NUMBER) RETURN BOOLEAN
    IS
        v_cnt NUMBER;
    BEGIN
        SELECT COUNT(1)
          INTO v_cnt
          FROM dual
         WHERE EXISTS (SELECT 1
                         FROM ba_strg_cntnrs bsc
                        WHERE bsc.cntnr_type_cd = p_cntnr_type_cd);
        RETURN v_cnt > 0;
    END storage_containers_exist;

    -- =========================================================================
    -- f345 HELPERS
    -- =========================================================================
    PROCEDURE P0_PAGE_PK_CHECK (P_PAGE_PK IN OUT VARCHAR2)
    IS
        v_cnt NUMBER;
    BEGIN
        IF P_PAGE_PK IS NULL THEN
            RETURN;
        END IF;
        P_PAGE_PK := FORMS_APX.ROWID_FROM_URL(P_PAGE_PK);   -- URL-safe ROWID of page 130001 -> ROWID
        SELECT COUNT(*)
          INTO v_cnt
          FROM cntnr_types ct
         WHERE ct.ROWID = CHARTOROWID(P0_PAGE_PK_CHECK.P_PAGE_PK);   -- block CNTNR_TYPES has no WHERE clause
        IF v_cnt = 0 THEN
            P_PAGE_PK := NULL;
        END IF;
    EXCEPTION
        WHEN OTHERS THEN               -- ORA-01410 invalid ROWID ...: not a key of this page
            P_PAGE_PK := NULL;
    END P0_PAGE_PK_CHECK;

    -- =========================================================================
    -- BLOCK CNTNR_TYPES
    -- =========================================================================

    -- ------------------------------------------------------------------ DML
    -- Source: CNTNR_TYPES.KEY-DELREC + PU CGRI$CHK_CNTNR_TYPES
    -- Original Forms code:
    --   KEY-DELREC: CGRI$CHK_CNTNR_TYPES(TRUE, :CNTNR_TYPES.CNTNR_TYPE_CD);  delete_record;
    --   CGRI$CHK_CNTNR_TYPES:
    --     CURSOR C IS SELECT '1' FROM VSSL_CNTNRS VC WHERE VC.CNTNR_TYPE_CD = P_CNTNR_TYPE_CD;
    --     IF C%FOUND THEN Des$Form_errors.PUSH(MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists',
    --                       'أنواع الحاويات','حاوية شحن'), 'E', 'OFG', 5); RAISE_FAILURE; END IF;
    --     CURSOR C IS SELECT '1' FROM BA_STRG_CNTNRS BSC WHERE BSC.CNTNR_TYPE_CD = P_CNTNR_TYPE_CD;
    --     IF C%FOUND THEN ... MSGGETTEXT(5, ..., 'CNTNR_TYPES','BA_STRG_CNTNRS') ... RAISE_FAILURE; END IF;
    -- The block KEY-DELREC replaces the form KEY-DELREC (confirmation "هل أنت متأكد من عملية الحذف"), so Forms
    -- deletes without a question and commits on SAVE; APEX: page 0 DELETE asks (f345) and commits the page.
    PROCEDURE PRE_DELETE (P_CNTNR_TYPE_CD IN NUMBER)
    IS
    BEGIN
        IF containers_exist(P_CNTNR_TYPE_CD) THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_containers_exist);
        END IF;
        IF storage_containers_exist(P_CNTNR_TYPE_CD) THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_storage_exist);
        END IF;
    END PRE_DELETE;

    -- =========================================================================
    -- VERSION
    -- =========================================================================
    FUNCTION PKG_VERSION
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN V_INFO;
    END PKG_VERSION;

    -- =========================================================================
    -- UI LOGIC FOR APEX DYNAMIC ACTIONS  (comments only, no executable code)
    -- =========================================================================
    -- APEX-DA: [Source: CNTNR_TYPES.CNTNR_TYPE_CD Update Allowed = false] -> Read Only condition
    --             :P0_PAGE_PK IS NOT NULL on P1300_CNTNR_TYPE_CD (no DA).
    -- APEX-DA: [Source: CGDV$POPULATE_DYNAMIC_LISTS] -> Select List on LOV_REC_STATUS (no DA).
    -- APEX-DA: [Source: MIN_TARE_WGT -999999.9999 .. 999999.9999] -> Number Field Minimum / Maximum Value (no DA).
    -- APEX-DA: [Source: FORM.KEY-DELREC STR.DispAlert confirm] -> page 0 DELETE Confirm action (f345).
    -- The form has no item trigger with business code: page 1300 has no dynamic action.

END SPSS1300;
/
SHOW ERRORS
