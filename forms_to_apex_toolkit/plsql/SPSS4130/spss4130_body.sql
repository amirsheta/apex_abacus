-- =============================================================================
-- Package body: SPSS4130   (matches spss4130_spec.sql - f345 standard)
-- Source form : SPSS4130.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-12-02
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK (APEX commits the page),
--        parameters named after their binds without I_ / IO_ / O_; page items P<page>_X -> P_X;
--        inside SQL every parameter is qualified with its member name; identifiers <= 30 bytes; no BOOLEAN in SQL.
-- Layout: CONSTANTS -> PRIVATE HELPERS -> FORM LEVEL -> BLOCK BA_STRG_REQS -> BLOCK BA_STRG_CNTNRS
--         -> BLOCK BA_STRG_REQ_ITEMS -> VERSION -> UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only).
-- Status: NOT COMPILED.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS4130
AS
    c_activity_object  CONSTANT NUMBER := 18;      -- activity.ADD_ACTIVITY(18, 9, ...) of BA_STRG_REQ_ITEMS
    c_subject_items    CONSTANT NUMBER := 9;
    c_key_date_format  CONSTANT VARCHAR2(30) := 'YYYY/MM/DD HH24:MI:SS';   -- PRE-FORM NLS_DATE_FORMAT (PKEY text)
    c_status_accepted  CONSTANT NUMBER := 4;       -- WHEN-NEW-RECORD-INSTANCE: Make_Block_Query_Only
    c_status_permit    CONSTANT NUMBER := 6;
    c_mark_unit_pkg    CONSTANT NUMBER := 2;       -- GDS_TYPE_CD MARK_REQ = 1: PKG_TYPE_CD := 2 ('وحدة'), ACTL_QTY := 1
    c_mark_unit_desc   CONSTANT VARCHAR2(20) := 'وحدة';
    c_lowest           CONSTANT NUMBER := -999999999999.9999;   -- CGSO$NUMBER_MD range of the weights / quantities
    c_highest          CONSTANT NUMBER := 999999999999.9999;

    -- Forms texts
    c_msg_mark_invalid CONSTANT VARCHAR2(200) := 'رقم الحاوية غير صحيح';         -- STRD_CNTNR_MRK.WHEN-VALIDATE-ITEM
    c_msg_code_invalid CONSTANT VARCHAR2(200) := 'رمز غير صحيح';                 -- CGFK$CHK_BA_STRG_CNTNRS_BSC_CT
    c_msg_min_tare     CONSTANT VARCHAR2(200) := 'يجب ان تكون القيمة أكبر من أو يساوى ';   -- STRD_CNTNR_TARE_WGT
    c_msg_gds_type     CONSTANT VARCHAR2(200) := 'هذا نوع البضاعة غير موجود';    -- MSGGETTEXT(13) CIC_AMSG
    c_msg_pkg_type     CONSTANT VARCHAR2(200) := 'هذا نـــــــوع الطـــرد غير موجود';   -- MSGGETTEXT(13) CIC_AMSG
    c_msg_no_insert    CONSTANT VARCHAR2(200) := 'ليس لديك صلاحية الادخال ';     -- ON-ERROR FRM-40508 (query only)
    c_msg_no_update    CONSTANT VARCHAR2(200) := 'ليس لديك صلاحية التعديل';      -- ON-ERROR FRM-40509
    c_msg_no_delete    CONSTANT VARCHAR2(200) := 'ليس لديك صلاحية الحذف';        -- ON-ERROR FRM-40510
    c_mark_label       CONSTANT VARCHAR2(100) := 'عـلامـة / شـاسيه';             -- STRD_ITEM_MARK prompt
    -- APEX-only texts (Forms: FRM messages) - review at UAT
    c_msg_no_request   CONSTANT VARCHAR2(200) := 'لا يوجد طلب تخزين مفتوح، افتح الشاشة من طلبات التخزين';
    c_msg_req_insert   CONSTANT VARCHAR2(200) := 'لا يمكن إضافة طلب تخزين في هذه الشاشة';   -- header Insert Allowed = false
    c_msg_req_delete   CONSTANT VARCHAR2(200) := 'لا يمكن حذف طلب التخزين في هذه الشاشة';  -- FRM-41049
    c_msg_range        CONSTANT VARCHAR2(200) := 'يجب أن تكون القيمة بين -999999999999.9999 و 999999999999.9999';  -- FRM-40209
    c_msg_code_range   CONSTANT VARCHAR2(200) := 'القيمة خارج المدى المسموح به';                -- FRM-40209 (codes)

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

    -- WHEN-NEW-RECORD-INSTANCE of both detail blocks: query only for REQ_STA_CD 4 / 6
    FUNCTION request_is_closed (p_req_sta_cd IN NUMBER) RETURN BOOLEAN
    IS
    BEGIN
        RETURN p_req_sta_cd IN (c_status_accepted, c_status_permit);
    END request_is_closed;

    -- the refusal of a query-only block (ON-ERROR texts of FRM-40508 / 40509 / 40510)
    PROCEDURE refuse_when_closed (p_req IN ba_strg_reqs%ROWTYPE, p_row_status IN VARCHAR2)
    IS
    BEGIN
        IF request_is_closed(p_req.req_sta_cd) THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(CASE p_row_status WHEN 'C' THEN c_msg_no_insert
                                                             WHEN 'U' THEN c_msg_no_update
                                                             ELSE c_msg_no_delete END);
        END IF;
    END refuse_when_closed;

    -- activity.ADD_ACTIVITY(18, 9, p_type, PKEY) of BA_STRG_REQ_ITEMS PRE-INSERT / PRE-UPDATE / PRE-DELETE
    PROCEDURE add_activity (p_type         IN NUMBER,
                            p_key          IN VARCHAR2,
                            p_curr_port_cd IN NUMBER,
                            p_user_id      IN VARCHAR2,
                            p_ws_id        IN VARCHAR2)
    IS
        v_msg VARCHAR2(2000);
    BEGIN
        IF activity_db.add_activity(c_activity_object, c_subject_items, p_type, p_key,
                                    p_curr_port_cd, p_user_id, p_ws_id, v_msg) = 0 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(v_msg);
        END IF;
    END add_activity;

    -- PKEY := PORT_CD || '!' || STRG_REQ_NBR || '!' || STRG_REQ_DT || '!' || STRD_ITEM_SEQ
    FUNCTION item_key (p_req IN ba_strg_reqs%ROWTYPE, p_strd_item_seq IN NUMBER) RETURN VARCHAR2
    IS
    BEGIN
        RETURN p_req.port_cd || '!' || p_req.strg_req_nbr || '!' || TO_CHAR(p_req.strg_req_dt, c_key_date_format)
               || '!' || p_strd_item_seq;
    END item_key;

    -- item range of CGSO$NUMBER_MD (LowestAllowedValue / HighestAllowedValue); NULL is left to REQUIRED
    FUNCTION range_error (p_value IN VARCHAR2, p_lowest IN NUMBER, p_highest IN NUMBER, p_message IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_number NUMBER;
    BEGIN
        IF p_value IS NULL THEN
            RETURN NULL;
        END IF;
        v_number := TO_NUMBER(p_value);
        IF v_number < p_lowest OR v_number > p_highest OR v_number <> ROUND(v_number, 4) THEN
            RETURN p_message;
        END IF;
        RETURN NULL;
    EXCEPTION
        WHEN VALUE_ERROR THEN                                    -- ORA-06502 of TO_NUMBER (FRM-40212 in Forms)
            RETURN p_message;
    END range_error;

    -- SEA_GOODS_TYPES.MARK_REQ of a goods type (0 when unknown)
    FUNCTION mark_required (p_gds_type_cd IN NUMBER) RETURN NUMBER
    IS
        v_req NUMBER;
    BEGIN
        SELECT NVL(sgt.mark_req, 0) INTO v_req FROM sea_goods_types sgt WHERE sgt.gds_type_cd = p_gds_type_cd;
        RETURN v_req;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN 0;
    END mark_required;

    -- =========================================================================
    -- FORM LEVEL
    -- =========================================================================
    FUNCTION PARAMETERS_ENTRY (P_PORT_CD IN NUMBER,
                               P_REQ_NBR IN NUMBER,
                               P_REQ_DT  IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_dt    DATE;
        v_rows  NUMBER;
        v_rowid VARCHAR2(30);
    BEGIN
        -- Source: FORM.WHEN-NEW-FORM-INSTANCE EXECUTE_QUERY + BA_STRG_REQS.PRE-QUERY (the caller parameters)
        IF P_PORT_CD IS NULL OR P_REQ_NBR IS NULL OR P_REQ_DT IS NULL
           OR FORMS_APX.HIJRI_DATE_ERROR(P_REQ_DT) IS NOT NULL THEN
            RETURN NULL;                                         -- Forms: no / wrong parameter -> the query finds nothing
        END IF;
        v_dt := FORMS_APX.HIJRI_TEXT_TO_DATE(P_REQ_DT);
        SELECT COUNT(*), MIN(ROWIDTOCHAR(bsr.ROWID)) INTO v_rows, v_rowid FROM ba_strg_reqs bsr
         WHERE bsr.port_cd = PARAMETERS_ENTRY.P_PORT_CD
           AND bsr.strg_req_nbr = PARAMETERS_ENTRY.P_REQ_NBR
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
        FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_req_insert);        -- every header item Insert Allowed = false
    END PRE_INSERT;

    PROCEDURE PRE_DELETE
    IS
    BEGIN
        FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_req_delete);        -- BA_STRG_REQS Delete Allowed = false
    END PRE_DELETE;

    FUNCTION BA_STRG_CNTNRS_IS_READ_ONLY (P_REQ_STA_CD IN NUMBER)
       RETURN BOOLEAN
    IS
    BEGIN
        RETURN request_is_closed(P_REQ_STA_CD);                  -- BA_STRG_CNTNRS.WHEN-NEW-RECORD-INSTANCE
    END BA_STRG_CNTNRS_IS_READ_ONLY;

    FUNCTION BA_STRG_REQ_ITEMS_IS_READ_ONLY (P_REQ_STA_CD IN NUMBER)
       RETURN BOOLEAN
    IS
    BEGIN
        RETURN request_is_closed(P_REQ_STA_CD);                  -- BA_STRG_REQ_ITEMS.WHEN-NEW-RECORD-INSTANCE
    END BA_STRG_REQ_ITEMS_IS_READ_ONLY;

    -- =========================================================================
    -- BLOCK BA_STRG_CNTNRS  (tab page 1, insert / delete)
    -- =========================================================================
    FUNCTION STRD_CNTNR_MRK_VALIDATION (STRD_CNTNR_MRK IN VARCHAR2)
       RETURN VARCHAR2
    IS
        c_chars   CONSTANT VARCHAR2(50) := 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
        c_numbers CONSTANT VARCHAR2(50) := '0123456789';
        v_error   NUMBER := 0;
    BEGIN
        -- Source: BA_STRG_CNTNRS.STRD_CNTNR_MRK.WHEN-VALIDATE-ITEM (only when a value is entered)
        IF STRD_CNTNR_MRK IS NULL THEN
            RETURN NULL;
        END IF;
        FOR i IN 1 .. 4 LOOP                                     -- the first 4 characters are capital letters
            IF NVL(INSTR(c_chars, SUBSTR(STRD_CNTNR_MRK, i, 1)), 0) = 0 THEN
                v_error := 1;
            END IF;
        END LOOP;
        IF NVL(SUBSTR(STRD_CNTNR_MRK, 5, 1), 'x') <> ' ' THEN    -- the fifth character is a space
            v_error := 1;
        END IF;
        IF NVL(LENGTH(SUBSTR(STRD_CNTNR_MRK, 6)), 0) >= 4 THEN   -- then at least 4 digits
            FOR i IN 6 .. LENGTH(STRD_CNTNR_MRK) LOOP
                IF INSTR(c_numbers, SUBSTR(STRD_CNTNR_MRK, i, 1)) = 0 THEN
                    v_error := 1;
                END IF;
            END LOOP;
        ELSE
            v_error := 1;
        END IF;
        RETURN CASE WHEN v_error = 1 THEN c_msg_mark_invalid END;   -- STR.DISPALERT(..., 'CFG_ERROR')
    END STRD_CNTNR_MRK_VALIDATION;

    FUNCTION STRD_CNTNR_TYPE_CD_VALIDATION (STRD_CNTNR_TYPE_CD IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_status cntnr_types.type_status%TYPE;
        v_error  VARCHAR2(200) := range_error(STRD_CNTNR_TYPE_CD, -99, 99, c_msg_code_range);
    BEGIN
        IF v_error IS NOT NULL OR STRD_CNTNR_TYPE_CD IS NULL THEN
            RETURN v_error;
        END IF;
        SELECT ct.type_status INTO v_status FROM cntnr_types ct
         WHERE ct.cntnr_type_cd = TO_NUMBER(STRD_CNTNR_TYPE_CD_VALIDATION.STRD_CNTNR_TYPE_CD);
        IF NVL(v_status, 0) <> 1 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 64);             -- STR.DISPARBMSG(18, 64, 'ERROR') inactive type
        END IF;
        RETURN NULL;
    EXCEPTION
        WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN                 -- RAISE FORM_TRIGGER_FAILURE + CGFK 'رمز غير صحيح'
            RETURN c_msg_code_invalid;
    END STRD_CNTNR_TYPE_CD_VALIDATION;

    PROCEDURE CNTNR_TYPE_CD_VALIDATE_ITEM (STRD_CNTNR_TYPE_CD  IN     NUMBER,
                                           STRD_CNTNR_TYPE        OUT VARCHAR2,
                                           STRD_CNTNR_TARE_WGT IN OUT NUMBER)
    IS
        v_wgt cntnr_types.min_tare_wgt%TYPE;
    BEGIN
        -- Source: BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD.WHEN-VALIDATE-ITEM (side effects of an active type)
        FORMS_APX.CHECK_ERROR(STRD_CNTNR_TYPE_CD_VALIDATION(TO_CHAR(STRD_CNTNR_TYPE_CD)));
        IF STRD_CNTNR_TYPE_CD IS NULL THEN
            STRD_CNTNR_TYPE := NULL;
            RETURN;
        END IF;
        SELECT ct.cntnr_type, ct.min_tare_wgt INTO CNTNR_TYPE_CD_VALIDATE_ITEM.STRD_CNTNR_TYPE, v_wgt FROM cntnr_types ct
         WHERE ct.cntnr_type_cd = CNTNR_TYPE_CD_VALIDATE_ITEM.STRD_CNTNR_TYPE_CD;
        STRD_CNTNR_TARE_WGT := v_wgt;                            -- also :GLOBAL.MIN_TARE_WGT (read by TARE_WGT validation)
    END CNTNR_TYPE_CD_VALIDATE_ITEM;

    FUNCTION STRD_CNTNR_TARE_WGT_VALIDATION (STRD_CNTNR_TYPE_CD  IN NUMBER,
                                             STRD_CNTNR_TARE_WGT IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_min   cntnr_types.min_tare_wgt%TYPE;
        v_error VARCHAR2(200) := range_error(STRD_CNTNR_TARE_WGT, c_lowest, c_highest, c_msg_range);
    BEGIN
        IF v_error IS NOT NULL OR STRD_CNTNR_TARE_WGT IS NULL OR STRD_CNTNR_TYPE_CD IS NULL THEN
            RETURN v_error;
        END IF;
        -- :GLOBAL.MIN_TARE_WGT = MIN_TARE_WGT of the validated container type of the row
        SELECT ct.min_tare_wgt INTO v_min FROM cntnr_types ct
         WHERE ct.cntnr_type_cd = STRD_CNTNR_TARE_WGT_VALIDATION.STRD_CNTNR_TYPE_CD;
        IF TO_NUMBER(STRD_CNTNR_TARE_WGT) < v_min THEN
            RETURN c_msg_min_tare || v_min;                      -- STR.DISPALERT(..., 'CFG_ERROR')
        END IF;
        RETURN NULL;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN                                  -- the type check reports the code
            RETURN NULL;
    END STRD_CNTNR_TARE_WGT_VALIDATION;

    FUNCTION STRD_CNTNR_GDS_WGT_VALIDATION (P_PAGE_PK          IN VARCHAR2,
                                            STRD_CNTNR_SEQ     IN NUMBER,
                                            STRD_CNTNR_GDS_WGT IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_req    ba_strg_reqs%ROWTYPE;
        v_tot_wt NUMBER := 0;
        v_error  VARCHAR2(200) := range_error(STRD_CNTNR_GDS_WGT, c_lowest, c_highest, c_msg_range);
    BEGIN
        IF v_error IS NOT NULL OR STRD_CNTNR_GDS_WGT IS NULL THEN
            RETURN v_error;
        END IF;
        IF TO_NUMBER(STRD_CNTNR_GDS_WGT) <= 0 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 62);             -- STR.DISPARBMSG(18, 62): weight > 0
        END IF;
        v_req := request_row(P_PAGE_PK);
        SELECT NVL(SUM(sri.actl_wgt), 0) INTO v_tot_wt FROM ba_strg_req_items sri
         WHERE sri.port_cd = v_req.port_cd AND sri.strg_req_nbr = v_req.strg_req_nbr AND sri.strg_req_dt = v_req.strg_req_dt
           AND sri.strd_cntnr_seq = STRD_CNTNR_GDS_WGT_VALIDATION.STRD_CNTNR_SEQ;
        IF TO_NUMBER(STRD_CNTNR_GDS_WGT) < v_tot_wt THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 63);             -- STR.DISPARBMSG(18, 63): >= the weights of the items
        END IF;
        RETURN NULL;
    END STRD_CNTNR_GDS_WGT_VALIDATION;

    PROCEDURE BA_STRG_CNTNRS_SAVE_ROW (APEX$ROW_STATUS     IN VARCHAR2,
                                       ROW_ID              IN VARCHAR2,
                                       P_PAGE_PK           IN VARCHAR2,
                                       STRD_CNTNR_MRK      IN VARCHAR2,
                                       STRD_CNTNR_TYPE_CD  IN NUMBER,
                                       STRD_CNTNR_TARE_WGT IN NUMBER,
                                       STRD_CNTNR_GDS_WGT  IN NUMBER,
                                       STRD_SEAL_NBR       IN VARCHAR2,
                                       STRD_CNTNR_RMRKS    IN VARCHAR2)
    IS
        v_req ba_strg_reqs%ROWTYPE := request_row(P_PAGE_PK);
        v_seq NUMBER;
    BEGIN
        refuse_when_closed(v_req, APEX$ROW_STATUS);              -- WHEN-NEW-RECORD-INSTANCE (REQ_STA_CD 4 / 6)
        IF APEX$ROW_STATUS = 'C' THEN
            -- PRE-INSERT: STRD_CNTNR_SEQ := NVL(MAX(STRD_CNTNR_SEQ) + 1, 1) of the request; PORT_CD / STRG_REQ_NBR /
            -- STRG_REQ_DT copied from BA_STRG_REQS (CopyValueFromItem)
            SELECT NVL(MAX(bsc.strd_cntnr_seq) + 1, 1) INTO v_seq FROM ba_strg_cntnrs bsc
             WHERE bsc.port_cd = v_req.port_cd AND bsc.strg_req_nbr = v_req.strg_req_nbr AND bsc.strg_req_dt = v_req.strg_req_dt;
            INSERT INTO ba_strg_cntnrs (port_cd, strg_req_nbr, strg_req_dt, strd_cntnr_seq, cntnr_mrk, cntnr_type_cd,
                                        actl_tare_wgt, gds_wgt, seal_nbr, cntnr_rmrks)
            VALUES (v_req.port_cd, v_req.strg_req_nbr, v_req.strg_req_dt, v_seq, BA_STRG_CNTNRS_SAVE_ROW.STRD_CNTNR_MRK,
                    BA_STRG_CNTNRS_SAVE_ROW.STRD_CNTNR_TYPE_CD, BA_STRG_CNTNRS_SAVE_ROW.STRD_CNTNR_TARE_WGT,
                    BA_STRG_CNTNRS_SAVE_ROW.STRD_CNTNR_GDS_WGT, BA_STRG_CNTNRS_SAVE_ROW.STRD_SEAL_NBR,
                    BA_STRG_CNTNRS_SAVE_ROW.STRD_CNTNR_RMRKS);
        ELSIF APEX$ROW_STATUS = 'U' THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_update);     -- every item Update Allowed = false
        ELSIF APEX$ROW_STATUS = 'D' THEN
            -- KEY-DELREC TMPLT.KEY_DELETE_RECORD; the FK SRI_BSC_FK refuses a container with items (Text Message SRI_BSC_FK)
            DELETE FROM ba_strg_cntnrs bsc
             WHERE bsc.ROWID = CHARTOROWID(BA_STRG_CNTNRS_SAVE_ROW.ROW_ID)
               AND bsc.port_cd = v_req.port_cd AND bsc.strg_req_nbr = v_req.strg_req_nbr AND bsc.strg_req_dt = v_req.strg_req_dt;
        END IF;
    END BA_STRG_CNTNRS_SAVE_ROW;

    -- =========================================================================
    -- BLOCK BA_STRG_REQ_ITEMS  (tab page 2, insert / update / delete)
    -- =========================================================================
    FUNCTION GDS_TYPE_CD_VALIDATION (GDS_TYPE_CD IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_status sea_goods_types.gds_type_stat%TYPE;
        v_error  VARCHAR2(200) := range_error(GDS_TYPE_CD, -99, 99, c_msg_code_range);
    BEGIN
        IF v_error IS NOT NULL OR GDS_TYPE_CD IS NULL THEN
            RETURN v_error;
        END IF;
        SELECT sgt.gds_type_stat INTO v_status FROM sea_goods_types sgt
         WHERE sgt.gds_type_cd = TO_NUMBER(GDS_TYPE_CD_VALIDATION.GDS_TYPE_CD);
        IF NVL(v_status, 0) <> 1 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 202);            -- STR.DISPARBMSG(18, 202, 'ERROR') inactive type
        END IF;
        RETURN NULL;
    EXCEPTION
        WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN                 -- CGFK$CHK_BA_STRG_REQ_ITEMS_SRI MSGGETTEXT(13)
            RETURN c_msg_gds_type;
    END GDS_TYPE_CD_VALIDATION;

    PROCEDURE GDS_TYPE_CD_WHEN_VALIDATE_ITEM (GDS_TYPE_CD        IN     NUMBER,
                                              STRG_GDS_TYPE_DESC    OUT VARCHAR2,
                                              L_SGT_MARK_REQ        OUT NUMBER,
                                              PKG_TYPE_CD        IN OUT NUMBER,
                                              STRG_PKG_TYPE_DESC IN OUT VARCHAR2,
                                              ACTL_QTY           IN OUT NUMBER)
    IS
    BEGIN
        -- Source: BA_STRG_REQ_ITEMS.GDS_TYPE_CD.WHEN-VALIDATE-ITEM
        FORMS_APX.CHECK_ERROR(GDS_TYPE_CD_VALIDATION(TO_CHAR(GDS_TYPE_CD)));
        IF GDS_TYPE_CD IS NULL THEN
            STRG_GDS_TYPE_DESC := NULL;
            L_SGT_MARK_REQ := 0;
            RETURN;
        END IF;
        SELECT sgt.gds_type_desc, NVL(sgt.mark_req, 0) INTO GDS_TYPE_CD_WHEN_VALIDATE_ITEM.STRG_GDS_TYPE_DESC,
                                                              GDS_TYPE_CD_WHEN_VALIDATE_ITEM.L_SGT_MARK_REQ FROM sea_goods_types sgt
         WHERE sgt.gds_type_cd = GDS_TYPE_CD_WHEN_VALIDATE_ITEM.GDS_TYPE_CD;
        IF L_SGT_MARK_REQ <> 0 THEN                              -- V_REQ <> 0: one unit with a chassis / mark number
            PKG_TYPE_CD := c_mark_unit_pkg;
            STRG_PKG_TYPE_DESC := c_mark_unit_desc;
            ACTL_QTY := 1;
        END IF;
        -- APEX-DA: MAKE_FIELD_ENTRABLE(PKG_TYPE_CD / ACTL_QTY, MARK_REQ = 0) and SET_ITEM_PROPERTY(STRD_ITEM_MARK, REQUIRED):
        --          enforced at SAVE (BA_STRG_REQ_ITEMS_SAVE_ROW keeps 2 / 1; STRD_ITEM_MARK_VALIDATION).
    END GDS_TYPE_CD_WHEN_VALIDATE_ITEM;

    FUNCTION STRD_ITEM_MARK_VALIDATION (GDS_TYPE_CD    IN NUMBER,
                                        STRD_ITEM_MARK IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        IF GDS_TYPE_CD IS NULL OR mark_required(GDS_TYPE_CD) = 0 THEN
            RETURN NULL;                                         -- REQUIRED property_false
        END IF;
        RETURN FORMS_APX.REQUIRED_VALIDATION(ITEM_VALUE => STRD_ITEM_MARK, ITEM_LABEL => c_mark_label);
    END STRD_ITEM_MARK_VALIDATION;

    FUNCTION PKG_TYPE_CD_VALIDATION (PKG_TYPE_CD IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_status pkg_types.pkg_type_status%TYPE;
        v_error  VARCHAR2(200) := range_error(PKG_TYPE_CD, -999, 999, c_msg_code_range);
    BEGIN
        IF v_error IS NOT NULL OR PKG_TYPE_CD IS NULL THEN
            RETURN v_error;
        END IF;
        SELECT pt.pkg_type_status INTO v_status FROM pkg_types pt WHERE pt.pkg_type_cd = TO_NUMBER(PKG_TYPE_CD_VALIDATION.PKG_TYPE_CD);
        IF NVL(v_status, 0) <> 1 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 201);            -- STR.DISPARBMSG(18, 201, 'ERROR') inactive type
        END IF;
        RETURN NULL;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN                                  -- RAISE FORM_TRIGGER_FAILURE + CGFK MSGGETTEXT(13)
            RETURN c_msg_pkg_type;
    END PKG_TYPE_CD_VALIDATION;

    PROCEDURE PKG_TYPE_CD_WHEN_VALIDATE_ITEM (PKG_TYPE_CD        IN     NUMBER,
                                              STRG_PKG_TYPE_DESC    OUT VARCHAR2)
    IS
    BEGIN
        -- Source: BA_STRG_REQ_ITEMS.PKG_TYPE_CD.WHEN-VALIDATE-ITEM (CGFK$CHK_BA_STRG_REQ_ITEMS_3)
        FORMS_APX.CHECK_ERROR(PKG_TYPE_CD_VALIDATION(TO_CHAR(PKG_TYPE_CD)));
        IF PKG_TYPE_CD IS NULL THEN
            STRG_PKG_TYPE_DESC := NULL;
            RETURN;
        END IF;
        SELECT pt.pkg_type_desc INTO PKG_TYPE_CD_WHEN_VALIDATE_ITEM.STRG_PKG_TYPE_DESC FROM pkg_types pt
         WHERE pt.pkg_type_cd = PKG_TYPE_CD_WHEN_VALIDATE_ITEM.PKG_TYPE_CD;
    END PKG_TYPE_CD_WHEN_VALIDATE_ITEM;

    PROCEDURE STRD_CNTNR_SEQ_VALIDATE_ITEM (P_PAGE_PK       IN     VARCHAR2,
                                            STRD_CNTNR_SEQ  IN     NUMBER,
                                            L_BSC_CNTNR_MRK    OUT VARCHAR2)
    IS
        v_req ba_strg_reqs%ROWTYPE;
    BEGIN
        -- Source: BA_STRG_REQ_ITEMS.STRD_CNTNR_SEQ.WHEN-VALIDATE-ITEM (CGFK$CHK_BA_STRG_REQ_ITEMS_4)
        L_BSC_CNTNR_MRK := NULL;
        IF STRD_CNTNR_SEQ IS NULL THEN
            RETURN;
        END IF;
        v_req := request_row(P_PAGE_PK);
        SELECT l_bsc.cntnr_mrk INTO STRD_CNTNR_SEQ_VALIDATE_ITEM.L_BSC_CNTNR_MRK FROM ba_strg_cntnrs l_bsc
         WHERE l_bsc.strd_cntnr_seq = STRD_CNTNR_SEQ_VALIDATE_ITEM.STRD_CNTNR_SEQ
           AND l_bsc.strg_req_nbr = v_req.strg_req_nbr AND l_bsc.port_cd = v_req.port_cd
           AND l_bsc.strg_req_dt = v_req.strg_req_dt;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN                                  -- 'مسلسل حاوية غير موجود' pushed as 'W': no failure
            L_BSC_CNTNR_MRK := NULL;
    END STRD_CNTNR_SEQ_VALIDATE_ITEM;

    FUNCTION ACTL_QTY_VALIDATION (ACTL_QTY IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        RETURN range_error(ACTL_QTY, c_lowest, c_highest, c_msg_range);
    END ACTL_QTY_VALIDATION;

    FUNCTION ACTL_WGT_VALIDATION (ACTL_WGT IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        RETURN range_error(ACTL_WGT, c_lowest, c_highest, c_msg_range);
    END ACTL_WGT_VALIDATION;

    PROCEDURE BA_STRG_REQ_ITEMS_SAVE_ROW (APEX$ROW_STATUS  IN VARCHAR2,
                                          ROW_ID           IN VARCHAR2,
                                          P_PAGE_PK        IN VARCHAR2,
                                          GDS_TYPE_CD      IN NUMBER,
                                          GDS_DESC         IN VARCHAR2,
                                          STRD_ITEM_MARK   IN VARCHAR2,
                                          PKG_TYPE_CD      IN NUMBER,
                                          ACTL_QTY         IN NUMBER,
                                          ACTL_WGT         IN NUMBER,
                                          STRD_CNTNR_SEQ   IN NUMBER,
                                          STRD_ITEM_RMRKS  IN VARCHAR2,
                                          P_CURR_PORT_CD   IN NUMBER,
                                          SSO_APP_USER     IN VARCHAR2,
                                          P_GLOBAL_V_WS_ID IN VARCHAR2)
    IS
        v_req     ba_strg_reqs%ROWTYPE := request_row(P_PAGE_PK);
        v_pkg     NUMBER := PKG_TYPE_CD;
        v_qty     NUMBER := ACTL_QTY;
        v_seq     NUMBER;
        v_qty_bal NUMBER;
        v_wgt_bal NUMBER;
    BEGIN
        refuse_when_closed(v_req, APEX$ROW_STATUS);              -- WHEN-NEW-RECORD-INSTANCE (REQ_STA_CD 4 / 6)
        IF APEX$ROW_STATUS IN ('C', 'U') AND mark_required(GDS_TYPE_CD) <> 0 THEN
            v_pkg := c_mark_unit_pkg;                            -- GDS_TYPE_CD MARK_REQ = 1: PKG_TYPE_CD / ACTL_QTY not entrable
            v_qty := 1;
        END IF;
        IF APEX$ROW_STATUS = 'C' THEN
            -- PRE-INSERT: GOODS_ORIGIN_CD 2 / 3 -> balances = actual quantity / weight, STRD_ITEM_SEQ := NVL(MAX + 1, 1)
            -- SUGGESTION: Forms leaves STRD_ITEM_SEQ and the balances NULL for GOODS_ORIGIN_CD 1 (SPSS4120 opens this
            --             page for origins 2 / 3 only - OPEN_IN_ITEMS); the insert then fails on the key, as in Forms.
            IF v_req.goods_origin_cd IN (2, 3) THEN
                v_qty_bal := v_qty;
                v_wgt_bal := ACTL_WGT;
                SELECT NVL(MAX(sri.strd_item_seq) + 1, 1) INTO v_seq FROM ba_strg_req_items sri
                 WHERE sri.port_cd = v_req.port_cd AND sri.strg_req_nbr = v_req.strg_req_nbr AND sri.strg_req_dt = v_req.strg_req_dt;
            END IF;
            add_activity(1, item_key(v_req, v_seq), P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
            INSERT INTO ba_strg_req_items (port_cd, strg_req_nbr, strg_req_dt, strd_item_seq, gds_type_cd, gds_desc, item_mark,
                                           pkg_type_cd, actl_qty, actl_wgt, strd_cntnr_seq, item_rmrks, pkgs_qty_balc,
                                           pkgs_wgt_balc)
            VALUES (v_req.port_cd, v_req.strg_req_nbr, v_req.strg_req_dt, v_seq, BA_STRG_REQ_ITEMS_SAVE_ROW.GDS_TYPE_CD,
                    BA_STRG_REQ_ITEMS_SAVE_ROW.GDS_DESC, BA_STRG_REQ_ITEMS_SAVE_ROW.STRD_ITEM_MARK, v_pkg, v_qty,
                    BA_STRG_REQ_ITEMS_SAVE_ROW.ACTL_WGT, BA_STRG_REQ_ITEMS_SAVE_ROW.STRD_CNTNR_SEQ,
                    BA_STRG_REQ_ITEMS_SAVE_ROW.STRD_ITEM_RMRKS, v_qty_bal, v_wgt_bal);
            RETURN;
        END IF;
        SELECT sri.strd_item_seq INTO v_seq FROM ba_strg_req_items sri
         WHERE sri.ROWID = CHARTOROWID(BA_STRG_REQ_ITEMS_SAVE_ROW.ROW_ID)
           AND sri.port_cd = v_req.port_cd AND sri.strg_req_nbr = v_req.strg_req_nbr AND sri.strg_req_dt = v_req.strg_req_dt;
        IF APEX$ROW_STATUS = 'U' THEN
            add_activity(2, item_key(v_req, v_seq), P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);   -- PRE-UPDATE
            -- the Designer UPD columns of the table usage that are on the canvas
            UPDATE ba_strg_req_items sri
               SET sri.gds_type_cd    = BA_STRG_REQ_ITEMS_SAVE_ROW.GDS_TYPE_CD,
                   sri.gds_desc       = BA_STRG_REQ_ITEMS_SAVE_ROW.GDS_DESC,
                   sri.item_mark      = BA_STRG_REQ_ITEMS_SAVE_ROW.STRD_ITEM_MARK,
                   sri.pkg_type_cd    = v_pkg,
                   sri.actl_qty       = v_qty,
                   sri.actl_wgt       = BA_STRG_REQ_ITEMS_SAVE_ROW.ACTL_WGT,
                   sri.strd_cntnr_seq = BA_STRG_REQ_ITEMS_SAVE_ROW.STRD_CNTNR_SEQ,
                   sri.item_rmrks     = BA_STRG_REQ_ITEMS_SAVE_ROW.STRD_ITEM_RMRKS
             WHERE sri.ROWID = CHARTOROWID(BA_STRG_REQ_ITEMS_SAVE_ROW.ROW_ID);
        ELSIF APEX$ROW_STATUS = 'D' THEN
            add_activity(3, item_key(v_req, v_seq), P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);   -- PRE-DELETE
            -- the FKs RRI_SRI_FK / OTI_SRI_FK refuse an item that was repackaged / taken out (Text Messages)
            DELETE FROM ba_strg_req_items sri WHERE sri.ROWID = CHARTOROWID(BA_STRG_REQ_ITEMS_SAVE_ROW.ROW_ID);
        END IF;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN                                  -- the row is not an item of the open request
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_request);
    END BA_STRG_REQ_ITEMS_SAVE_ROW;

    -- =========================================================================
    -- PACKAGE VERSION   (SELECT SPSS4130.PKG_VERSION FROM dual;)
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
    -- -- APEX-DA: BA_STRG_REQS.STRG_REQ_NBR.KEY-NEXT-ITEM / KEY-LISTVAL (LOV form LOV_BA_STRG_REQS), REQ_NBR_LOV_BUT,
    --    STRG_REQ_DT KEY-NEXT-ITEM / WHEN-VALIDATE-ITEM - not converted: the page is opened by SPSS4120 OPEN_IN_ITEMS on
    --    the open request; the header is query only (spec D2).
    -- -- APEX-DA: BA_STRG_REQS.GOODS_ORIGIN_CD.WHEN-VALIDATE-ITEM shows tab pages CG$TAB_PAGE_1..4 that do not exist in this
    --    form (copied from SPSS4120) and never runs (the item is not entrable) - dropped (spec D3).
    -- -- APEX-DA: BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ.KEY-LISTVAL (LOV form LOV_BA_STRG_ITEMS) / KEY-NEXT-ITEM - re-query of
    --    one item: the grid shows every item of the request (toolbar search instead, spec D4).
    -- -- APEX-DA: KEY-NEXT-ITEM navigation (STRD_SEAL_NBR, STRD_ITEM_MARK) - grid tab order.
    -- -- APEX-DA: PU EXEC_FUNS / ADJ_FUNS are NULL - no function of its own; the page 0 drawer lists the module functions.
END SPSS4130;
/
SHOW ERRORS
