-- =============================================================================
-- Package body: SPSS6050   (matches spss6050_spec.sql - f345 standard)
-- Source form : SPSS6050.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-12-16
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK (the page commits),
--        parameters named after their binds without I_ / IO_ / O_; identifiers <= 30 bytes; no BOOLEAN in SQL.
-- Status: NOT COMPILED.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS6050
AS
    c_collection       CONSTANT VARCHAR2(30) := 'SPSS6050_SELECTED_BLS';   -- :GLOBAL.BL_SEQ_ARRAY
    c_collection_6100  CONSTANT VARCHAR2(30) := 'SPSS6100_SELECTED_BLS';   -- ticked BLs read by page 6100
    c_page_bls_review  CONSTANT NUMBER := 6100;                            -- SPSS6100 (CALL_FORM of CD10_BLS_REV)
    c_function         CONSTANT VARCHAR2(30) := 'CD10_BLS_REV';

    -- APEX-only texts - review at UAT
    c_msg_unknown_fun  CONSTANT VARCHAR2(200) := 'خطأ داخلي في أكواد الوظائف - إتصل بالمساندة الفنية';
    c_msg_no_bl        CONSTANT VARCHAR2(200) := 'اختر بوليصة واحدة على الأقل';

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================
    PROCEDURE collection_reset (p_name IN VARCHAR2)
    IS
    BEGIN
        IF APEX_COLLECTION.COLLECTION_EXISTS(p_name) THEN
            APEX_COLLECTION.TRUNCATE_COLLECTION(p_name);
        ELSE
            APEX_COLLECTION.CREATE_COLLECTION(p_name);
        END IF;
    END collection_reset;

    -- =========================================================================
    -- BLOCK SD_PORTS
    -- =========================================================================
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_CURR_PORT_CD IN     NUMBER,
                                      P_PORT_CD         OUT NUMBER,
                                      P_PORT_NAME       OUT VARCHAR2)
    IS
    BEGIN
        collection_reset(c_collection);                       -- :GLOBAL.BL_SEQ_ARRAY := '('; MFST_NBR / DT := NULL
        SELECT MIN(sdp.port_cd), MIN(sdp.port_name)
          INTO WHEN_NEW_FORM_INSTANCE.P_PORT_CD, WHEN_NEW_FORM_INSTANCE.P_PORT_NAME
          FROM sd_ports sdp
         WHERE sdp.port_cd = WHEN_NEW_FORM_INSTANCE.P_CURR_PORT_CD;
    END WHEN_NEW_FORM_INSTANCE;

    -- =========================================================================
    -- BLOCK VSSL_BLS
    -- =========================================================================
    PROCEDURE VSSL_BLS_SAVE_ROW (APEX$ROW_STATUS IN VARCHAR2,
                                 ROW_ID          IN VARCHAR2,
                                 CHECK_BL        IN VARCHAR2)
    IS
        v_bl    vssl_bls%ROWTYPE;
        v_seq   NUMBER;
        v_other NUMBER;
    BEGIN
        IF APEX$ROW_STATUS <> 'U' THEN
            RETURN;                                             -- the block is query only; CHECK_BL is the one item
        END IF;
        IF NOT APEX_COLLECTION.COLLECTION_EXISTS(c_collection) THEN
            APEX_COLLECTION.CREATE_COLLECTION(c_collection);
        END IF;
        SELECT MIN(ac.seq_id) INTO v_seq FROM apex_collections ac
         WHERE ac.collection_name = c_collection AND ac.c001 = VSSL_BLS_SAVE_ROW.ROW_ID;
        IF TRIM(CHECK_BL) = '1' AND v_seq IS NULL THEN
            BEGIN
                SELECT vb.* INTO v_bl FROM vssl_bls vb WHERE vb.ROWID = CHARTOROWID(VSSL_BLS_SAVE_ROW.ROW_ID);
            EXCEPTION
                WHEN NO_DATA_FOUND OR VALUE_ERROR OR SYS_INVALID_ROWID THEN
                    RETURN;
            END;
            -- :GLOBAL.MFST_NBR / MFST_DT = the first ticked BL; a BL of another manifest is not added (Forms)
            SELECT COUNT(*) INTO v_other FROM apex_collections ac
             WHERE ac.collection_name = c_collection
               AND (ac.c003 <> TO_CHAR(v_bl.mfst_nbr) OR ac.c004 <> TO_CHAR(v_bl.mfst_dt, 'YYYYMMDD'));
            IF v_other = 0 THEN
                APEX_COLLECTION.ADD_MEMBER(p_collection_name => c_collection, p_c001 => ROW_ID,
                                           p_c002 => TO_CHAR(v_bl.port_cd), p_c003 => TO_CHAR(v_bl.mfst_nbr),
                                           p_c004 => TO_CHAR(v_bl.mfst_dt, 'YYYYMMDD'), p_c005 => TO_CHAR(v_bl.bl_seq));
            END IF;
        ELSIF NVL(TRIM(CHECK_BL), '0') <> '1' AND v_seq IS NOT NULL THEN
            APEX_COLLECTION.DELETE_MEMBER(p_collection_name => c_collection, p_seq => v_seq);   -- spec D4
        END IF;
    END VSSL_BLS_SAVE_ROW;

    -- =========================================================================
    -- FUNCTIONS (side menu)
    -- =========================================================================
    FUNCTION ADJ_FUNS (P_CLASS_CD IN NUMBER)
       RETURN VARCHAR2
    IS
    BEGIN
        RETURN c_function;                                      -- PU ADJ_FUNS = NULL
    END ADJ_FUNS;

    PROCEDURE CHECK_FUNCTION (FUNCTION_CODE  IN     VARCHAR2,
                              P_CLASS_CD     IN     NUMBER,
                              P_CONFIRM_TEXT    OUT VARCHAR2)
    IS
    BEGIN
        IF UPPER(TRIM(FUNCTION_CODE)) IS NULL OR UPPER(TRIM(FUNCTION_CODE)) <> c_function THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_unknown_fun);
        END IF;
        P_CONFIRM_TEXT := NULL;
    END CHECK_FUNCTION;

    PROCEDURE CALL_FUNCTION (FUNCTION_CODE IN     VARCHAR2,
                             P_CLASS_CD    IN     NUMBER,
                             P_CALL_TARGET    OUT VARCHAR2)
    IS
        v_confirm VARCHAR2(4000);
    BEGIN
        CHECK_FUNCTION(FUNCTION_CODE, P_CLASS_CD, v_confirm);
        P_CALL_TARGET := 'SUBMIT';                              -- IG save of the ticks, then EXEC_FUNS
    END CALL_FUNCTION;

    PROCEDURE EXEC_FUNS (FUNCTION_CODE IN     VARCHAR2,
                         P_CLASS_CD    IN     NUMBER,
                         APP_ID        IN     NUMBER,
                         P_CALL_URL       OUT VARCHAR2)
    IS
        v_confirm  VARCHAR2(4000);
        v_port     VARCHAR2(30);
        v_mfst_nbr VARCHAR2(30);
        v_mfst_dt  VARCHAR2(30);
    BEGIN
        CHECK_FUNCTION(FUNCTION_CODE, P_CLASS_CD, v_confirm);
        SELECT MIN(ac.c002), MIN(ac.c003), MIN(ac.c004) INTO v_port, v_mfst_nbr, v_mfst_dt
          FROM apex_collections ac WHERE ac.collection_name = c_collection;
        IF v_mfst_nbr IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_bl);       -- Forms: CALL_FORM with BL_SEQ IN () (spec D3)
        END IF;
        -- ADD_PARAMETER P_BL_SEQ_ARRAY -> the ticked BLs of page 6100 (spec D1)
        collection_reset(c_collection_6100);
        FOR r IN (SELECT ac.c001 FROM apex_collections ac WHERE ac.collection_name = c_collection) LOOP
            APEX_COLLECTION.ADD_MEMBER(p_collection_name => c_collection_6100, p_c001 => r.c001);
        END LOOP;
        -- ADD_PARAMETER P_MFST_PORT_CD / P_MFST_NBR / P_MFST_DT -> application items read by SPSS6100
        APEX_UTIL.SET_SESSION_STATE('P_MFST_PORT_CD', v_port);
        APEX_UTIL.SET_SESSION_STATE('P_MFST_NBR', v_mfst_nbr);
        APEX_UTIL.SET_SESSION_STATE('P_MFST_DT', FORMS_APX.HIJRI_TEXT(TO_DATE(v_mfst_dt, 'YYYYMMDD')));
        P_CALL_URL := APEX_PAGE.GET_URL(p_application => EXEC_FUNS.APP_ID, p_page => c_page_bls_review,
                                        p_request => 'CALLER_PARAMETERS', p_clear_cache => TO_CHAR(c_page_bls_review));
    END EXEC_FUNS;

    -- =========================================================================
    -- PACKAGE VERSION   (SELECT SPSS6050.PKG_VERSION FROM dual;)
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
    -- -- APEX-DA: SD_PORTS.CHOICE.KEY-NEXT-ITEM (EXECUTE_QUERY) -> DA "CHOICE change" refreshes the grid VSSL_BLS.
    -- -- APEX-DA: VSSL_BLS.PRE-QUERY (DEFAULT_WHERE by CHOICE) / POST-QUERY (DO_NBR, OWNER_NAME) -> grid SQL.
    -- -- APEX-DA: MFST_NBR2 / MFST_NBR LOV CGFK$VSSL_BLS_MFST_NBR (enter-query only) -> grid search (spec D5).
END SPSS6050;
/
SHOW ERRORS
