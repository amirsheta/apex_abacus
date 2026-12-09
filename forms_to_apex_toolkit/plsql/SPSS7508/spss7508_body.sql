-- =============================================================================
-- Package body: SPSS7508   (matches spss7508_spec.sql - f345 standard)
-- Source form : SPSS7508.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-12-09
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK (the page commits),
--        parameters named after their binds without I_ / IO_ / O_; inside SQL qualified with the member name;
--        identifiers <= 30 bytes; no BOOLEAN in SQL.
-- Layout: f345 HELPERS -> BLOCK MANUAL_INSPCT_RESONS -> VERSION -> UI LOGIC.
-- Status: NOT COMPILED.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS7508
AS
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
        P_PAGE_PK := FORMS_APX.ROWID_FROM_URL(P_PAGE_PK);   -- URL-safe ROWID of page 750801 -> ROWID
        SELECT COUNT(*)
          INTO v_cnt
          FROM manual_inspct_resons mir
         WHERE mir.ROWID = CHARTOROWID(P0_PAGE_PK_CHECK.P_PAGE_PK);   -- the block has no WHERE clause
        IF v_cnt = 0 THEN
            P_PAGE_PK := NULL;
        END IF;
    EXCEPTION
        WHEN OTHERS THEN               -- ORA-01410 invalid ROWID ...: not a key of this page
            P_PAGE_PK := NULL;
    END P0_PAGE_PK_CHECK;

    FUNCTION REASON_PAGE_PK (P_RESON_CD IN NUMBER)
       RETURN VARCHAR2
    IS
        v_rowid VARCHAR2(30);
    BEGIN
        SELECT ROWIDTOCHAR(mir.ROWID)
          INTO v_rowid
          FROM manual_inspct_resons mir
         WHERE mir.reson_cd = REASON_PAGE_PK.P_RESON_CD;
        RETURN v_rowid;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN NULL;
    END REASON_PAGE_PK;

    -- =========================================================================
    -- BLOCK MANUAL_INSPCT_RESONS
    -- =========================================================================
    -- Source: MANUAL_INSPCT_RESONS.PRE-INSERT
    --   SELECT NVL(MAX(RESON_CD),0)+1 INTO :RESON_CD FROM MANUAL_INSPCT_RESONS;
    --   EXCEPTION WHEN NO_DATA_FOUND THEN :RESON_CD := 1;
    -- Two users saving at the same moment get the same number; MIR_PK then refuses the second (as in Forms, spec D4).
    FUNCTION NEXT_REASON_CODE
       RETURN NUMBER
    IS
        v_code NUMBER;
    BEGIN
        SELECT NVL(MAX(mir.reson_cd), 0) + 1
          INTO v_code
          FROM manual_inspct_resons mir;
        RETURN v_code;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN 1;
    END NEXT_REASON_CODE;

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
    -- UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only)
    -- =========================================================================
    -- -- APEX-DA: block Update Allowed = false -> every item Read Only :P0_PAGE_PK IS NOT NULL (no DA).
    -- -- APEX-DA: RESON_CD display-only (CGSO$CHAR_ARB_DO) -> readonly Text Field, set by process PRE-INSERT.
END SPSS7508;
/
SHOW ERRORS
