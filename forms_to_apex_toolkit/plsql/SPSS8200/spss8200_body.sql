-- =============================================================================
-- Package body: SPSS8200   (matches spss8200_spec.sql - f345 standard)
-- Source form : SPSS8200.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-12-09
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK,
--        parameters named after their binds without I_ / IO_ / O_; page items P<page>_X -> P_X; grid columns keep
--        their names; inside SQL every parameter is qualified with its member name; identifiers <= 30 bytes;
--        no BOOLEAN in SQL.
-- Layout: PRIVATE HELPERS -> f345 HELPERS -> BLOCK SHPMTS_TRNFR_LETRS -> BLOCK SHPMTS_TRNFR_MFSTS -> VERSION -> UI LOGIC.
-- Status: NOT COMPILED.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8200
AS
    -- MSGGETTEXT(36) = CIC_AMSG Arabic text (scripts/cic_amsg.py), ON-ERROR 41106
    c_msg_insert_context CONSTANT VARCHAR2(400) :=
        'إضافة سجل للملف الفرعى  مانفيست رحلة نقل بضائع يجب أن يكون بعد إضافة أو إختيار سجل للملف الرئيسى رحلة نقل بضائع';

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
    -- BLOCK SHPMTS_TRNFR_LETRS (query only)
    -- =========================================================================
    PROCEDURE POST_QUERY (P_PAGE_PK        IN     VARCHAR2,
                          P_VYG_PORT_NAME     OUT VARCHAR2,
                          P_DEST_PORT_NAME    OUT VARCHAR2)
    IS
        v_letter shpmts_trnfr_letrs%ROWTYPE := letter_row(P_PAGE_PK);
    BEGIN
        P_VYG_PORT_NAME := port_name(v_letter.srce_port_cd);
        P_DEST_PORT_NAME := port_name(v_letter.dest_port_cd);
    END POST_QUERY;

    FUNCTION VYG_NBR_VALIDATION (P_SRCE_PORT_CD IN NUMBER,
                                 P_VYG_NBR      IN NUMBER)
       RETURN VARCHAR2
    IS
        v_cnt NUMBER;
    BEGIN
        IF P_VYG_NBR IS NULL THEN
            RETURN NULL;                     -- Forms: NEXT_ITEM
        END IF;
        SELECT COUNT(stl.vyg_nbr) INTO v_cnt FROM shpmts_trnfr_letrs stl
         WHERE stl.srce_port_cd = VYG_NBR_VALIDATION.P_SRCE_PORT_CD
           AND stl.vyg_nbr = VYG_NBR_VALIDATION.P_VYG_NBR;
        IF v_cnt = 0 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 44);
        END IF;
        -- V_COUNT > 1: Forms opens CALL_TRNFR_VYGS_LOV; here the Popup LOV row gives VYG_DT (PRE_QUERY needs it)
        RETURN NULL;
    END VYG_NBR_VALIDATION;

    FUNCTION PRE_QUERY (P_SRCE_PORT_CD IN NUMBER,
                        P_VYG_NBR      IN NUMBER,
                        P_VYG_DT       IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_rowid VARCHAR2(30);
    BEGIN
        -- V_COUNT = 1: the only letter of the number; more: the letter of the chosen date (key srce / nbr / date)
        SELECT MIN(ROWIDTOCHAR(stl.ROWID)) INTO v_rowid FROM shpmts_trnfr_letrs stl
         WHERE stl.srce_port_cd = PRE_QUERY.P_SRCE_PORT_CD AND stl.vyg_nbr = PRE_QUERY.P_VYG_NBR
           AND (PRE_QUERY.P_VYG_DT IS NULL OR stl.vyg_dt = FORMS_APX.HIJRI_TEXT_TO_DATE(PRE_QUERY.P_VYG_DT))
           AND (PRE_QUERY.P_VYG_DT IS NOT NULL
                OR 1 = (SELECT COUNT(*) FROM shpmts_trnfr_letrs stl2
                         WHERE stl2.srce_port_cd = PRE_QUERY.P_SRCE_PORT_CD
                           AND stl2.vyg_nbr = PRE_QUERY.P_VYG_NBR));
        RETURN v_rowid;
    END PRE_QUERY;

    -- =========================================================================
    -- BLOCK SHPMTS_TRNFR_MFSTS
    -- =========================================================================
    FUNCTION VYG_MFST_NBR_VALIDATION (VYG_MFST_NBR IN NUMBER)
       RETURN VARCHAR2
    IS
    BEGIN
        IF VYG_MFST_NBR IS NULL THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 555);
        END IF;
        RETURN NULL;
    END VYG_MFST_NBR_VALIDATION;

    FUNCTION VYG_MFST_DT_VALIDATION (VYG_MFST_DT IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        IF VYG_MFST_DT IS NULL THEN
            RETURN NULL;                     -- Required: validation "SHPMTS_TRNFR_MFSTS VYG_MFST_DT REQUIRED"
        END IF;
        RETURN FORMS_APX.HIJRI_DATE_ERROR(VYG_MFST_DT);
    END VYG_MFST_DT_VALIDATION;

    FUNCTION VSSL_MFST_NBR_VALIDATION (P_SRCE_PORT_CD IN NUMBER,
                                       VSSL_MFST_NBR  IN NUMBER,
                                       VSSL_MFST_DT   IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_cnt NUMBER;
    BEGIN
        IF VSSL_MFST_NBR IS NULL THEN
            RETURN NULL;                     -- Required: validation "SHPMTS_TRNFR_MFSTS VSSL_MFST_NBR REQUIRED"
        END IF;
        -- KEY-NEXT-ITEM: MFST_TYPE = VSSL_MFST_TYPE (always 1, WHEN-CREATE-RECORD); the date comes from the Popup LOV row
        SELECT COUNT(*) INTO v_cnt FROM vssl_mfsts vm
         WHERE vm.port_cd = VSSL_MFST_NBR_VALIDATION.P_SRCE_PORT_CD AND vm.mfst_type = 1
           AND vm.mfst_nbr = VSSL_MFST_NBR_VALIDATION.VSSL_MFST_NBR
           AND (VSSL_MFST_NBR_VALIDATION.VSSL_MFST_DT IS NULL
                OR vm.mfst_dt = FORMS_APX.HIJRI_TEXT_TO_DATE(VSSL_MFST_NBR_VALIDATION.VSSL_MFST_DT));
        IF v_cnt = 0 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 51);
        END IF;
        RETURN NULL;
    END VSSL_MFST_NBR_VALIDATION;

    PROCEDURE MFSTS_SAVE_ROW (APEX$ROW_STATUS IN VARCHAR2,
                              ROW_ID          IN VARCHAR2,
                              P_PAGE_PK       IN VARCHAR2,
                              VYG_MFST_NBR    IN NUMBER,
                              VYG_MFST_DT     IN VARCHAR2,
                              VSSL_MFST_NBR   IN NUMBER,
                              VSSL_MFST_DT    IN VARCHAR2)
    IS
        v_letter shpmts_trnfr_letrs%ROWTYPE := letter_row(P_PAGE_PK);
    BEGIN
        IF APEX$ROW_STATUS = 'C' THEN
            -- Forms ON-ERROR 41106: insert of a transfer manifest only in the context of a voyage
            IF v_letter.vyg_nbr IS NULL THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_insert_context);
            END IF;
            INSERT INTO shpmts_trnfr_mfsts (srce_port_cd, vyg_mfst_nbr, vyg_mfst_dt, vssl_mfst_nbr, vssl_mfst_dt,
                                            vssl_mfst_type, vyg_nbr, vyg_dt)
            VALUES (v_letter.srce_port_cd, MFSTS_SAVE_ROW.VYG_MFST_NBR,
                    FORMS_APX.HIJRI_TEXT_TO_DATE(MFSTS_SAVE_ROW.VYG_MFST_DT), MFSTS_SAVE_ROW.VSSL_MFST_NBR,
                    FORMS_APX.HIJRI_TEXT_TO_DATE(MFSTS_SAVE_ROW.VSSL_MFST_DT), 1, v_letter.vyg_nbr, v_letter.vyg_dt);
        ELSIF APEX$ROW_STATUS = 'U' THEN
            -- VYG_MFST_NBR / VYG_MFST_DT: Update Allowed = false (read-only columns of a saved row)
            UPDATE shpmts_trnfr_mfsts stm
               SET stm.vssl_mfst_nbr = MFSTS_SAVE_ROW.VSSL_MFST_NBR,
                   stm.vssl_mfst_dt = FORMS_APX.HIJRI_TEXT_TO_DATE(MFSTS_SAVE_ROW.VSSL_MFST_DT)
             WHERE stm.ROWID = CHARTOROWID(MFSTS_SAVE_ROW.ROW_ID);
        ELSIF APEX$ROW_STATUS = 'D' THEN
            DELETE FROM shpmts_trnfr_mfsts stm WHERE stm.ROWID = CHARTOROWID(MFSTS_SAVE_ROW.ROW_ID);
        END IF;
    END MFSTS_SAVE_ROW;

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
    -- APEX-DA: VYG_NBR WHEN-VALIDATE-ITEM = FOS CHECK_ERROR of VYG_NBR_VALIDATION, then submit EXECUTE_QUERY
    --          (KEY-LISTVAL / VYG_DT.WHEN-NEW-ITEM-INSTANCE EXECUTE_QUERY).
    -- APEX-DA: VSSL_MFST_NBR KEY-LISTVAL / DISP_MFST_DATA = Popup LOV LOV_TRANSFER_VSSL_MFSTS + Additional Outputs.
    -- APEX-DA: KEY-CLRBLK = page 0 CLEAR (P0_PAGE_PK and the page cache cleared).
END SPSS8200;
/
SHOW ERRORS
