-- =============================================================================
-- Package body: SPSS7506   (matches spss7506_spec.sql - f345 standard)
-- Source form : SPSS7506.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-12-09
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK, parameters named after their binds without
--        I_ / IO_ / O_; inside SQL every parameter is qualified with its member name; identifiers <= 30 bytes;
--        no BOOLEAN in SQL.
-- Layout: CONSTANTS -> FORM LEVEL -> BLOCK XRAY_IMG_BLK -> VERSION -> UI LOGIC (comments only).
-- Status: NOT COMPILED.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS7506
AS
    -- Forms texts (verbatim)
    c_msg_no_image  CONSTANT VARCHAR2(200) := 'ملف الصورة غير موجود ';   -- PU SHOW_IMAGE (|| V_XRAY_IMAGE_PATH)
    c_setting_path  CONSTANT VARCHAR2(30)  := 'XRAY_IMAGE_PATH';          -- GNRL.GET_CUSTOMS_SETTING('XRAY_IMAGE_PATH', 18)
    c_setting_group CONSTANT NUMBER        := 18;

    -- =========================================================================
    -- FORM LEVEL
    -- =========================================================================
    FUNCTION PARAMETERS_ENTRY (P_XRAY_ROW_ID IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_row_id VARCHAR2(30);
        v_count  NUMBER;
    BEGIN
        IF P_XRAY_ROW_ID IS NULL THEN
            RETURN NULL;                         -- Forms: no EXECUTE_QUERY without the caller parameters
        END IF;
        v_row_id := FORMS_APX.ROWID_FROM_URL(PARAMETERS_ENTRY.P_XRAY_ROW_ID);
        SELECT COUNT(*) INTO v_count FROM xray_cntnr_inspcts x WHERE x.ROWID = CHARTOROWID(v_row_id);
        IF v_count = 0 THEN
            RETURN NULL;
        END IF;
        RETURN v_row_id;
    EXCEPTION
        WHEN VALUE_ERROR OR SYS_INVALID_ROWID THEN
            RETURN NULL;
    END PARAMETERS_ENTRY;

    -- =========================================================================
    -- BLOCK XRAY_IMG_BLK
    -- =========================================================================
    PROCEDURE POST_QUERY (P_ROW_ID          IN     VARCHAR2,
                          P_XRAY_IMAGE_PATH IN     VARCHAR2,
                          P_IMAGE_MESSAGE      OUT VARCHAR2)
    IS
        v_setting_path VARCHAR2(500);
        v_length       NUMBER;
    BEGIN
        P_IMAGE_MESSAGE := NULL;
        v_setting_path := GNRL.GET_CUSTOMS_SETTING(c_setting_path, c_setting_group);
        -- Forms: IF V_XRAY_IMAGE_PATH IS NOT NULL AND :XRAY_IMAGE_PATH IS NOT NULL THEN READ_IMAGE_FILE ...
        IF v_setting_path IS NULL OR P_XRAY_IMAGE_PATH IS NULL THEN
            P_IMAGE_MESSAGE := c_msg_no_image || v_setting_path;   -- APEX: Forms shows an empty image item here
            RETURN;
        END IF;
        SELECT DBMS_LOB.GETLENGTH(x.xray_image) INTO v_length
          FROM xray_cntnr_inspcts x
         WHERE x.ROWID = CHARTOROWID(POST_QUERY.P_ROW_ID);
        IF NVL(v_length, 0) = 0 THEN                               -- Forms: IF NOT FORM_SUCCESS (file not read)
            P_IMAGE_MESSAGE := c_msg_no_image || v_setting_path;
        END IF;
    EXCEPTION
        WHEN NO_DATA_FOUND OR VALUE_ERROR OR SYS_INVALID_ROWID THEN
            P_IMAGE_MESSAGE := c_msg_no_image || v_setting_path;
    END POST_QUERY;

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
    -- -- APEX-DA: none. KEY-LISTVAL guards (PORT_CD / MFST_NBR / CNTNR_SEQ / XRAY_SCAN_ID / XRAY_IMAGE_FILE_NAME) have
    --    no LOV; FORM.KEY-F9 side menu has no function (EXEC_FUNS / ADJ_FUNS NULL).
    -- -- APEX-DA: the image is the Display Image item P7506_XRAY_IMAGE (BLOB XRAY_IMAGE, spec D1); READ_IMAGE_FILE of
    --    a file path is not possible in APEX.
END SPSS7506;
/
SHOW ERRORS
