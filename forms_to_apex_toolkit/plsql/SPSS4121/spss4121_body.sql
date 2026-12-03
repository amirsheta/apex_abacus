-- =============================================================================
-- Package body: SPSS4121   (matches spss4121_spec.sql - f345 standard)
-- Source form : SPSS4121.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-12-02
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK (APEX commits the page),
--        parameters named after their binds without I_ / IO_ / O_; page items P<page>_X -> P_X;
--        inside SQL every parameter is qualified with its member name; identifiers <= 30 bytes; no BOOLEAN in SQL.
-- Layout: PRIVATE HELPERS -> FORM LEVEL -> BLOCK BA_STRG_REQS -> BLOCK BA_STRG_REQ_ITEMS -> VERSION
--         -> UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only).
-- Status: NOT COMPILED.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS4121
AS
    c_lowest           CONSTANT NUMBER := -999999999999.9999;   -- LowestAllowedValue of the four grid columns
    c_highest          CONSTANT NUMBER := 999999999999.9999;    -- HighestAllowedValue

    -- APEX-only texts (Forms: FRM messages) - review at UAT
    c_msg_no_request   CONSTANT VARCHAR2(200) := 'لا يوجد طلب تخزين مفتوح، افتح الشاشة من طلبات التخزين';
    c_msg_no_insert    CONSTANT VARCHAR2(200) := 'لا يمكن إضافة سجلات في هذه الشاشة';            -- FRM-41050
    c_msg_no_delete    CONSTANT VARCHAR2(200) := 'لا يمكن حذف سجلات في هذه الشاشة';              -- FRM-41049
    c_msg_range        CONSTANT VARCHAR2(200) := 'يجب أن تكون القيمة بين -999999999999.9999 و 999999999999.9999';  -- FRM-40209

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================
    -- the open request (P0_PAGE_PK = ROWID of BA_STRG_REQS)
    FUNCTION request_row (p_page_pk IN VARCHAR2) RETURN ba_strg_reqs%ROWTYPE
    IS
        v_row ba_strg_reqs%ROWTYPE;
    BEGIN
        SELECT * INTO v_row FROM ba_strg_reqs bsr WHERE bsr.ROWID = CHARTOROWID(FORMS_APX.ROWID_FROM_URL(p_page_pk));
        RETURN v_row;
    EXCEPTION
        WHEN NO_DATA_FOUND OR VALUE_ERROR OR SYS_INVALID_ROWID THEN    -- ORA-01410 of CHARTOROWID
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_request);
            RETURN v_row;
    END request_row;

    -- item range of CGSO$NUMBER_MR_MD (LowestAllowedValue / HighestAllowedValue); NULL is left to REQUIRED
    FUNCTION range_error (p_value IN VARCHAR2) RETURN VARCHAR2
    IS
        v_number NUMBER;
    BEGIN
        IF p_value IS NULL THEN
            RETURN NULL;
        END IF;
        v_number := TO_NUMBER(p_value);
        IF v_number < c_lowest OR v_number > c_highest OR v_number <> ROUND(v_number, 4) THEN
            RETURN c_msg_range;
        END IF;
        RETURN NULL;
    EXCEPTION
        WHEN VALUE_ERROR THEN                                    -- ORA-06502 of TO_NUMBER (FRM-40212 in Forms)
            RETURN c_msg_range;
    END range_error;

    -- =========================================================================
    -- FORM LEVEL
    -- =========================================================================
    FUNCTION PARAMETERS_ENTRY (P_PORT_CD      IN NUMBER,
                               P_STRG_REQ_NBR IN NUMBER,
                               P_STRG_REQ_DT  IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_dt    DATE;
        v_rows  NUMBER;
        v_rowid VARCHAR2(30);
    BEGIN
        -- Source: FORM.WHEN-NEW-FORM-INSTANCE EXECUTE_QUERY with the block WHERE of BA_STRG_REQS (the parameters)
        IF P_PORT_CD IS NULL OR P_STRG_REQ_NBR IS NULL OR P_STRG_REQ_DT IS NULL
           OR FORMS_APX.HIJRI_DATE_ERROR(P_STRG_REQ_DT) IS NOT NULL THEN
            RETURN NULL;                                         -- Forms: no / wrong parameter -> the query finds nothing
        END IF;
        v_dt := FORMS_APX.HIJRI_TEXT_TO_DATE(P_STRG_REQ_DT);
        SELECT COUNT(*), MIN(ROWIDTOCHAR(bsr.ROWID)) INTO v_rows, v_rowid FROM ba_strg_reqs bsr
         WHERE bsr.port_cd = PARAMETERS_ENTRY.P_PORT_CD
           AND bsr.strg_req_nbr = PARAMETERS_ENTRY.P_STRG_REQ_NBR
           AND bsr.strg_req_dt = v_dt;
        RETURN CASE WHEN v_rows = 1 THEN v_rowid END;
    END PARAMETERS_ENTRY;

    -- =========================================================================
    -- BLOCK BA_STRG_REQS  (header, query only)
    -- =========================================================================
    PROCEDURE POST_QUERY (P_PORT_CD         IN     NUMBER,
                          P_L_SDP_PORT_NAME    OUT VARCHAR2)
    IS
    BEGIN
        -- CGFK$QRY_BA_STRG_REQS_BASR_SDP; NO_DATA_FOUND -> Des$Form_errors.PUSH('رمز الجمرك غير صحيح', 'E') without
        -- failure: the name stays empty
        SELECT l_sdp.port_name INTO POST_QUERY.P_L_SDP_PORT_NAME FROM sd_ports l_sdp WHERE l_sdp.port_cd = POST_QUERY.P_PORT_CD;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            P_L_SDP_PORT_NAME := NULL;
    END POST_QUERY;

    PROCEDURE PRE_INSERT
    IS
    BEGIN
        FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_insert);         -- FRM-41050 (Insert Allowed = false on both blocks)
    END PRE_INSERT;

    PROCEDURE PRE_DELETE
    IS
    BEGIN
        FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_delete);         -- FRM-41049 (Delete Allowed = false on both blocks)
    END PRE_DELETE;

    -- =========================================================================
    -- BLOCK BA_STRG_REQ_ITEMS  (multi record, update only)
    -- =========================================================================
    FUNCTION ACTL_QTY_VALIDATION (ACTL_QTY IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        RETURN range_error(ACTL_QTY);
    END ACTL_QTY_VALIDATION;

    FUNCTION PKGS_QTY_BALC_VALIDATION (PKGS_QTY_BALC IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        RETURN range_error(PKGS_QTY_BALC);
    END PKGS_QTY_BALC_VALIDATION;

    FUNCTION ACTL_WGT_VALIDATION (ACTL_WGT IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        RETURN range_error(ACTL_WGT);
    END ACTL_WGT_VALIDATION;

    FUNCTION PKGS_WGT_BALC_VALIDATION (PKGS_WGT_BALC IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        RETURN range_error(PKGS_WGT_BALC);
    END PKGS_WGT_BALC_VALIDATION;

    PROCEDURE BA_STRG_REQ_ITEMS_SAVE_ROW (APEX$ROW_STATUS IN VARCHAR2,
                                          ROW_ID          IN VARCHAR2,
                                          P_PAGE_PK       IN VARCHAR2,
                                          ACTL_QTY        IN NUMBER,
                                          PKGS_QTY_BALC   IN NUMBER,
                                          ACTL_WGT        IN NUMBER,
                                          PKGS_WGT_BALC   IN NUMBER)
    IS
        v_req ba_strg_reqs%ROWTYPE;
    BEGIN
        IF APEX$ROW_STATUS = 'C' THEN                            -- Insert Allowed = false (grid is u only)
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_insert);
        ELSIF APEX$ROW_STATUS = 'D' THEN                         -- Delete Allowed = false
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_delete);
        ELSIF APEX$ROW_STATUS = 'U' THEN
            v_req := request_row(P_PAGE_PK);
            -- an item of the open request (Forms: the detail rows of the master record, join PORT_CD / STRG_REQ_NBR /
            -- STRG_REQ_DT); only the Designer UPD columns are written
            UPDATE ba_strg_req_items sri
               SET sri.actl_qty      = BA_STRG_REQ_ITEMS_SAVE_ROW.ACTL_QTY,
                   sri.pkgs_qty_balc = BA_STRG_REQ_ITEMS_SAVE_ROW.PKGS_QTY_BALC,
                   sri.actl_wgt      = BA_STRG_REQ_ITEMS_SAVE_ROW.ACTL_WGT,
                   sri.pkgs_wgt_balc = BA_STRG_REQ_ITEMS_SAVE_ROW.PKGS_WGT_BALC
             WHERE sri.ROWID = CHARTOROWID(BA_STRG_REQ_ITEMS_SAVE_ROW.ROW_ID)
               AND sri.port_cd = v_req.port_cd
               AND sri.strg_req_nbr = v_req.strg_req_nbr
               AND sri.strg_req_dt = v_req.strg_req_dt;
            IF SQL%ROWCOUNT = 0 THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_request);
            END IF;
        END IF;
    END BA_STRG_REQ_ITEMS_SAVE_ROW;

    -- =========================================================================
    -- PACKAGE VERSION   (SELECT SPSS4121.PKG_VERSION FROM dual;)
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
    -- -- APEX-DA: FORM.WHEN-NEW-FORM-INSTANCE GO_BLOCK('BA_STRG_REQ_ITEMS') - the grid is the only editable region; no
    --    focus action (the page opens on the header, the grid is below it).
    -- -- APEX-DA: BA_STRG_REQS.STRG_REQ_NBR.KEY-NEXT-ITEM / KEY-LISTVAL (LOV form LOV_BA_STRG_REQS), STRG_REQ_DT
    --    KEY-NEXT-ITEM / WHEN-VALIDATE-ITEM, L_SDP_PORT_NAME2 - not converted: the block is query only and its WHERE is
    --    fixed to the caller's request, so another request could never be queried (spec D2).
    -- -- APEX-DA: GOODS_ORIGIN_CD.POST-CHANGE - body commented out in Forms (NULL).
    -- -- APEX-DA: PU EXEC_FUNS / ADJ_FUNS are NULL - no function of its own; the page 0 drawer lists the module functions.
END SPSS4121;
/
SHOW ERRORS
