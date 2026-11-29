-- =============================================================================
-- Package body: SPSS1400   (matches spss1400_spec.sql - f345 standard)
-- Source form : SPSS1400.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-11-29   (see the spec history)
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK (APEX commits the page),
--        parameters named after their binds without I_ / IO_ / O_; page items P<page>_X -> P_X;
--        inside SQL every parameter is qualified with its member name; identifiers <= 30 bytes.
-- Common helpers: FORMS_APX (version 004), called as FORMS_APX.<NAME>.
-- Layout (docs/f345_reference_standard.md §10): PRIVATE HELPERS -> f345 HELPERS -> BLOCK SEA_BL_ACTN_TYPES
-- -> VERSION -> UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only).
-- Status: NOT COMPILED.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS1400
AS
    -- PU CGRI$CHK_SEA_BL_ACTN_TYPES: Des$Form_errors.MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists',
    -- 'SEA_BL_ACTN_TYPES', 'SEA_BL_ACTNS') as CIC_AMSG shows it (mess_list 5, two spaces after حذف as in the library)
    c_msg_actions_exist  CONSTANT VARCHAR2(200) :=
        'لا يمكن حذف  SEA_BL_ACTN_TYPES طالما أن التابع SEA_BL_ACTNS موجود';   -- SEA_BL_ACTNS (SBA_SBACT_FK)

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================

    -- CGRI$CHK_SEA_BL_ACTN_TYPES cursor: a bill of lading action (SEA_BL_ACTNS) with the action code exists
    FUNCTION bill_actions_exist (p_actn_cd IN NUMBER) RETURN BOOLEAN
    IS
        v_cnt NUMBER;
    BEGIN
        SELECT COUNT(1)
          INTO v_cnt
          FROM dual
         WHERE EXISTS (SELECT 1
                         FROM sea_bl_actns sba
                        WHERE sba.actn_cd = p_actn_cd);
        RETURN v_cnt > 0;
    END bill_actions_exist;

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
        P_PAGE_PK := FORMS_APX.ROWID_FROM_URL(P_PAGE_PK);   -- URL-safe ROWID of page 140001 -> ROWID
        SELECT COUNT(*)
          INTO v_cnt
          FROM sea_bl_actn_types sbact
         WHERE sbact.ROWID = CHARTOROWID(P0_PAGE_PK_CHECK.P_PAGE_PK);   -- block SEA_BL_ACTN_TYPES has no WHERE clause
        IF v_cnt = 0 THEN
            P_PAGE_PK := NULL;
        END IF;
    EXCEPTION
        WHEN OTHERS THEN               -- ORA-01410 invalid ROWID ...: not a key of this page
            P_PAGE_PK := NULL;
    END P0_PAGE_PK_CHECK;

    -- =========================================================================
    -- BLOCK SEA_BL_ACTN_TYPES
    -- =========================================================================

    -- ------------------------------------------------------------------ DML
    -- Source: SEA_BL_ACTN_TYPES.KEY-DELREC + PU CGRI$CHK_SEA_BL_ACTN_TYPES
    -- Original Forms code:
    --   KEY-DELREC: CGRI$CHK_SEA_BL_ACTN_TYPES(TRUE, :SEA_BL_ACTN_TYPES.ACTN_CD);  delete_record;
    --   CGRI$CHK_SEA_BL_ACTN_TYPES:
    --     CURSOR C IS SELECT '1' FROM SEA_BL_ACTNS SBA WHERE SBA.ACTN_CD = P_ACTN_CD;
    --     IF C%FOUND THEN Des$Form_errors.PUSH(MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists',
    --                       'SEA_BL_ACTN_TYPES','SEA_BL_ACTNS'), 'E', 'OFG', 5); RAISE_FAILURE; END IF;
    -- The block KEY-DELREC replaces the form KEY-DELREC (confirmation "هل أنت متأكد من عملية الحذف"), so Forms
    -- deletes without a question and commits on SAVE; APEX: page 0 DELETE asks (f345) and commits the page.
    PROCEDURE PRE_DELETE (P_ACTN_CD IN NUMBER)
    IS
    BEGIN
        IF bill_actions_exist(P_ACTN_CD) THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_actions_exist);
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
    -- APEX-DA: [Source: SEA_BL_ACTN_TYPES.ACTN_CD Update Allowed = false] -> Read Only condition
    --             :P0_PAGE_PK IS NOT NULL on P1400_ACTN_CD (no DA).
    -- APEX-DA: [Source: CGDV$POPULATE_DYNAMIC_LISTS] -> Select List RECORD_STA on LOV_REC_STATUS, default 1 (no DA).
    -- APEX-DA: [Source: FORM.KEY-DELREC STR.DispAlert confirm] -> page 0 DELETE Confirm action (f345).
    -- The form has no item trigger with business code: page 1400 has no dynamic action.

END SPSS1400;
/
SHOW ERRORS
