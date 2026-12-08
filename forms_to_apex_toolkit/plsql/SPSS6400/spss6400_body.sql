-- =============================================================================
-- Package body: SPSS6400   (matches spss6400_spec.sql - f345 standard)
-- Source form : SPSS6400.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-12-08
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK,
--        parameters named after their binds without I_ / IO_ / O_; page items P<page>_X -> P_X;
--        inside SQL every parameter is qualified with its member name; identifiers <= 30 bytes; no BOOLEAN in SQL.
-- Layout: CONSTANTS -> PRIVATE HELPERS -> f345 HELPERS -> BLOCK SHPMTS_TRNFR_LETRS -> VERSION -> UI LOGIC (comments).
-- Status: NOT COMPILED.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS6400
AS
    -- Forms texts (verbatim, ON-ERROR / CGFK)
    c_msg_bad_source CONSTANT VARCHAR2(200) := 'رمز جمرك الاصدار غير صحيح';
    c_msg_bad_dest   CONSTANT VARCHAR2(200) := 'رمز جمرك الوصول غير صحيح';

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================
    FUNCTION letter_row (p_page_pk IN VARCHAR2) RETURN shpmts_trnfr_letrs%ROWTYPE
    IS
        v_row shpmts_trnfr_letrs%ROWTYPE;
    BEGIN
        IF p_page_pk IS NOT NULL THEN
            SELECT stl.* INTO v_row FROM shpmts_trnfr_letrs stl
             WHERE stl.ROWID = CHARTOROWID(FORMS_APX.ROWID_FROM_URL(p_page_pk));
        END IF;
        RETURN v_row;
    EXCEPTION
        WHEN NO_DATA_FOUND OR VALUE_ERROR OR SYS_INVALID_ROWID THEN
            RETURN v_row;
    END letter_row;

    FUNCTION port_name (p_port_cd IN NUMBER) RETURN VARCHAR2
    IS
        v_name sd_ports.port_name%TYPE;
    BEGIN
        SELECT MIN(sdp.port_name) INTO v_name FROM sd_ports sdp WHERE sdp.port_cd = port_name.p_port_cd;
        RETURN v_name;
    END port_name;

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
        P_PAGE_PK := FORMS_APX.ROWID_FROM_URL(P_PAGE_PK);
        SELECT COUNT(*) INTO v_cnt FROM shpmts_trnfr_letrs stl WHERE stl.ROWID = CHARTOROWID(P0_PAGE_PK_CHECK.P_PAGE_PK);
        IF v_cnt = 0 THEN
            P_PAGE_PK := NULL;
        END IF;
    EXCEPTION
        WHEN OTHERS THEN   -- not a ROWID (ORA-01410)
            P_PAGE_PK := NULL;
    END P0_PAGE_PK_CHECK;

    -- =========================================================================
    -- BLOCK SHPMTS_TRNFR_LETRS
    -- =========================================================================
    PROCEDURE WHEN_CREATE_RECORD (P_CURR_PORT_CD     IN     NUMBER,
                                  P_DEST_PORT_CD     IN OUT NUMBER,
                                  P_L_SDP_PORT_NAME2    OUT VARCHAR2)
    IS
    BEGIN
        -- NULL / 99: DEST_PORT_CD entrable and empty; else the port of the user (read-only, page item condition)
        IF P_CURR_PORT_CD IS NOT NULL AND P_CURR_PORT_CD <> 99 AND P_DEST_PORT_CD IS NULL THEN
            P_DEST_PORT_CD := P_CURR_PORT_CD;
        END IF;
        IF P_DEST_PORT_CD IS NOT NULL THEN
            P_L_SDP_PORT_NAME2 := port_name(P_DEST_PORT_CD);
        END IF;
    END WHEN_CREATE_RECORD;

    PROCEDURE POST_QUERY (P_PAGE_PK          IN     VARCHAR2,
                          P_L_SDP_PORT_NAME     OUT VARCHAR2,
                          P_L_SDP_PORT_NAME2    OUT VARCHAR2)
    IS
        v_letter shpmts_trnfr_letrs%ROWTYPE := letter_row(P_PAGE_PK);
    BEGIN
        P_L_SDP_PORT_NAME := port_name(v_letter.srce_port_cd);
        P_L_SDP_PORT_NAME2 := port_name(v_letter.dest_port_cd);
    END POST_QUERY;

    FUNCTION SRCE_PORT_CD_VALIDATION (P_SRCE_PORT_CD IN NUMBER)
       RETURN VARCHAR2
    IS
        v_cnt NUMBER;
    BEGIN
        IF P_SRCE_PORT_CD IS NULL THEN
            RETURN NULL;
        END IF;
        -- Forms: PORT_STATUS <> 1 = FORM_TRIGGER_FAILURE without a message; here the CGFK text (spec D5)
        SELECT COUNT(*) INTO v_cnt FROM sd_ports sdp
         WHERE sdp.port_cd = SRCE_PORT_CD_VALIDATION.P_SRCE_PORT_CD AND sdp.port_status = 1;
        IF v_cnt = 0 THEN
            RETURN c_msg_bad_source;
        END IF;
        RETURN NULL;
    END SRCE_PORT_CD_VALIDATION;

    FUNCTION DEST_PORT_CD_VALIDATION (P_DEST_PORT_CD IN NUMBER)
       RETURN VARCHAR2
    IS
    BEGIN
        IF P_DEST_PORT_CD IS NOT NULL AND port_name(P_DEST_PORT_CD) IS NULL THEN
            RETURN c_msg_bad_dest;
        END IF;
        RETURN NULL;
    END DEST_PORT_CD_VALIDATION;

    FUNCTION VYG_NBR_VALIDATION (P_SRCE_PORT_CD IN NUMBER,
                                 P_VYG_NBR      IN NUMBER,
                                 P_DEST_PORT_CD IN NUMBER)
       RETURN VARCHAR2
    IS
        v_cnt NUMBER;
    BEGIN
        IF P_VYG_NBR IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(stl.vyg_nbr) INTO v_cnt FROM shpmts_trnfr_letrs stl
         WHERE stl.srce_port_cd = VYG_NBR_VALIDATION.P_SRCE_PORT_CD
           AND stl.vyg_nbr = VYG_NBR_VALIDATION.P_VYG_NBR
           AND stl.dest_port_cd = NVL(VYG_NBR_VALIDATION.P_DEST_PORT_CD, stl.dest_port_cd);
        IF v_cnt = 0 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 158);
        END IF;
        -- V_COUNT > 1: Forms opens CALL_TRNFR_VYGS_LOV; here the Popup LOV row gives VYG_DT (PRE_QUERY needs it)
        RETURN NULL;
    END VYG_NBR_VALIDATION;

    FUNCTION PRE_QUERY (P_SRCE_PORT_CD IN NUMBER,
                        P_VYG_NBR      IN NUMBER,
                        P_VYG_DT       IN VARCHAR2,
                        P_DEST_PORT_CD IN NUMBER)
       RETURN VARCHAR2
    IS
        v_rowid VARCHAR2(30);
    BEGIN
        -- V_COUNT = 1: the date of the only letter; more: the date of the chosen row (key STV_PK srce / nbr / date)
        SELECT MIN(ROWIDTOCHAR(stl.ROWID)) INTO v_rowid FROM shpmts_trnfr_letrs stl
         WHERE stl.srce_port_cd = PRE_QUERY.P_SRCE_PORT_CD AND stl.vyg_nbr = PRE_QUERY.P_VYG_NBR
           AND stl.dest_port_cd = NVL(PRE_QUERY.P_DEST_PORT_CD, stl.dest_port_cd)
           AND (PRE_QUERY.P_VYG_DT IS NULL OR stl.vyg_dt = FORMS_APX.HIJRI_TEXT_TO_DATE(PRE_QUERY.P_VYG_DT))
           AND (PRE_QUERY.P_VYG_DT IS NOT NULL
                OR 1 = (SELECT COUNT(*) FROM shpmts_trnfr_letrs stl2
                         WHERE stl2.srce_port_cd = PRE_QUERY.P_SRCE_PORT_CD
                           AND stl2.vyg_nbr = PRE_QUERY.P_VYG_NBR
                           AND stl2.dest_port_cd = NVL(PRE_QUERY.P_DEST_PORT_CD, stl2.dest_port_cd)));
        RETURN v_rowid;
    END PRE_QUERY;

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
    -- UI LOGIC (comments only)
    -- =========================================================================
    -- APEX-DA: SRCE_PORT_CD / DEST_PORT_CD / VYG_NBR WHEN-VALIDATE-ITEM = FOS CHECK_ERROR of the *_VALIDATION functions.
    -- APEX-DA: VYG_NBR change (Popup LOV) = submit EXECUTE_QUERY (VYG_DT.WHEN-NEW-ITEM-INSTANCE EXECUTE_QUERY).
    -- APEX-DA: KEY-CLRBLK = page 0 CLEAR (P0_PAGE_PK and the page cache cleared; MFST_BLS has no rows then).
END SPSS6400;
/
SHOW ERRORS
