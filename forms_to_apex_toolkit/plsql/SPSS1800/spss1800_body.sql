-- =============================================================================
-- Package body: SPSS1800   (matches spss1800_spec.sql - f345 standard)
-- Source form : SPSS1800.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-11-29   (see the spec history)
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK (APEX commits the page),
--        parameters named after their binds without I_ / IO_ / O_; page items P<page>_X -> P_X;
--        inside SQL every parameter is qualified with its member name; identifiers <= 30 bytes.
-- Common helpers: FORMS_APX (version 004), called as FORMS_APX.<NAME>.
-- Layout (docs/f345_reference_standard.md §10): PRIVATE HELPERS -> f345 HELPERS -> BLOCK SEA_RPT_TYPES
-- -> VERSION -> UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only).
-- Status: NOT COMPILED.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS1800
AS
    -- RPT_TYPE_CD.WHEN-VALIDATE-ITEM: Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'رمز النوع')
    -- as CIC_AMSG shows it (mess_list 6)
    c_msg_type_exists    CONSTANT VARCHAR2(200) :=
        'يوجد سجل بنفس القيمه رمز النوع';                                          -- primary key SRT_PK
    -- PU CGRI$CHK_SEA_RPT_TYPES: Des$Form_errors.MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists',
    -- 'أنواع المحاضر', 'محاضر على بوليصة') as CIC_AMSG shows it (mess_list 5, two spaces after حذف as in the library)
    c_msg_reports_exist  CONSTANT VARCHAR2(200) :=
        'لا يمكن حذف  أنواع المحاضر طالما أن التابع محاضر على بوليصة موجود';   -- SEA_BL_ACTN_RPTS (SBAR_SRT_FK)

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================

    -- CGRI$CHK_SEA_RPT_TYPES cursor: a journal / report of a bill of lading (SEA_BL_ACTN_RPTS) with the type exists
    FUNCTION bill_reports_exist (p_rpt_type_cd IN NUMBER) RETURN BOOLEAN
    IS
        v_cnt NUMBER;
    BEGIN
        SELECT COUNT(1)
          INTO v_cnt
          FROM dual
         WHERE EXISTS (SELECT 1
                         FROM sea_bl_actn_rpts sbar
                        WHERE sbar.rpt_type_cd = p_rpt_type_cd);
        RETURN v_cnt > 0;
    END bill_reports_exist;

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
        P_PAGE_PK := FORMS_APX.ROWID_FROM_URL(P_PAGE_PK);   -- URL-safe ROWID of page 180001 -> ROWID
        SELECT COUNT(*)
          INTO v_cnt
          FROM sea_rpt_types srt
         WHERE srt.ROWID = CHARTOROWID(P0_PAGE_PK_CHECK.P_PAGE_PK);   -- block SEA_RPT_TYPES has no WHERE clause
        IF v_cnt = 0 THEN
            P_PAGE_PK := NULL;
        END IF;
    EXCEPTION
        WHEN OTHERS THEN               -- ORA-01410 invalid ROWID ...: not a key of this page
            P_PAGE_PK := NULL;
    END P0_PAGE_PK_CHECK;

    -- =========================================================================
    -- BLOCK SEA_RPT_TYPES
    -- =========================================================================

    -- ------------------------------------------------------------------ items
    -- Source: SEA_RPT_TYPES.RPT_TYPE_CD.WHEN-VALIDATE-ITEM + PU CGUV$CHK_SRT_PK
    -- Original Forms code:
    --   IF (name_in('SEA_RPT_TYPES.RPT_TYPE_CD') IS NOT NULL) THEN
    --     CGUV$CHK_SRT_PK(:SEA_RPT_TYPES.RPT_TYPE_CD);      -- NO_DATA_FOUND when no row has the code
    --     Des$Form_errors.PUSH(MSGGETTEXT(6, 'Row exists already with same <p1>', 'رمز النوع'), 'E', 'OFG', 6);
    --     Des$Form_errors.RAISE_FAILURE;
    --   END IF;
    --   EXCEPTION WHEN NO_DATA_FOUND THEN NULL;
    --   CGUV$CHK_SRT_PK: SELECT '1' FROM SEA_RPT_TYPES WHERE RPT_TYPE_CD = P_RPT_TYPE_CD;
    -- RPT_TYPE_CD has Update Allowed = false, so the trigger only runs for a new record (APEX: request CREATE).
    FUNCTION RPT_TYPE_CD_VALIDATION (P_RPT_TYPE_CD IN NUMBER) RETURN VARCHAR2
    IS
        v_cnt NUMBER;
    BEGIN
        IF P_RPT_TYPE_CD IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(1)
          INTO v_cnt
          FROM dual
         WHERE EXISTS (SELECT 1
                         FROM sea_rpt_types srt
                        WHERE srt.rpt_type_cd = RPT_TYPE_CD_VALIDATION.P_RPT_TYPE_CD);
        IF v_cnt > 0 THEN
            RETURN c_msg_type_exists;
        END IF;
        RETURN NULL;
    END RPT_TYPE_CD_VALIDATION;

    -- ------------------------------------------------------------------ DML
    -- Source: SEA_RPT_TYPES.KEY-DELREC + PU CGRI$CHK_SEA_RPT_TYPES
    -- Original Forms code:
    --   KEY-DELREC: CGRI$CHK_SEA_RPT_TYPES(TRUE, :SEA_RPT_TYPES.RPT_TYPE_CD);  delete_record;
    --   CGRI$CHK_SEA_RPT_TYPES:
    --     CURSOR C IS SELECT '1' FROM SEA_BL_ACTN_RPTS SBAR WHERE SBAR.RPT_TYPE_CD = P_RPT_TYPE_CD;
    --     IF C%FOUND THEN Des$Form_errors.PUSH(MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists',
    --                       'أنواع المحاضر','محاضر على بوليصة'), 'E', 'OFG', 5); RAISE_FAILURE; END IF;
    -- The block KEY-DELREC replaces the form KEY-DELREC (confirmation "هل أنت متأكد من عملية الحذف"), so Forms
    -- deletes without a question and commits on SAVE; APEX: page 0 DELETE asks (f345) and commits the page.
    PROCEDURE PRE_DELETE (P_RPT_TYPE_CD IN NUMBER)
    IS
    BEGIN
        IF bill_reports_exist(P_RPT_TYPE_CD) THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_reports_exist);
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
    -- APEX-DA: [Source: SEA_RPT_TYPES.RPT_TYPE_CD.WHEN-VALIDATE-ITEM] -> DA "RPT_TYPE_CD WHEN-VALIDATE-ITEM" (Change,
    --             only when entered): FOS FORMS_APX.CHECK_ERROR(SPSS1800.RPT_TYPE_CD_VALIDATION(...)); the same check
    --             is the validation "RPT_TYPE_CD VALIDATION" on CREATE.
    -- APEX-DA: [Source: SEA_RPT_TYPES.RPT_TYPE_CD Update Allowed = false] -> Read Only condition
    --             :P0_PAGE_PK IS NOT NULL on P1800_RPT_TYPE_CD (no DA).
    -- APEX-DA: [Source: CGDV$POPULATE_DYNAMIC_LISTS] -> Select List RPT_STATUS on LOV_REC_STATUS, required, default 1.
    -- APEX-DA: [Source: FORM.KEY-DELREC STR.DispAlert confirm] -> page 0 DELETE Confirm action (f345).

END SPSS1800;
/
SHOW ERRORS
