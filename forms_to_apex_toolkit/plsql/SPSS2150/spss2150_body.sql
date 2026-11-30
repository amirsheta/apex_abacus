-- =============================================================================
-- Package body: SPSS2150   (matches spss2150_spec.sql - f345 standard)
-- Source form : SPSS2150.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-11-30
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK (APEX commits the page),
--        parameters named after their binds without I_ / IO_ / O_; page items P<page>_X -> P_X;
--        inside SQL every parameter is qualified with its member name; identifiers <= 30 bytes; no BOOLEAN in SQL.
-- Layout: PRIVATE HELPERS -> f345 HELPERS -> BLOCK CNTNR_CLOSING -> BLOCK CNTNR_CLOSING_DOC -> VERSION
--         -> UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only).
-- Status: NOT COMPILED.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS2150
AS
    c_status_submitted CONSTANT VARCHAR2(1) := '1';   -- معروض على الجمرك
    c_status_accepted  CONSTANT VARCHAR2(1) := '2';   -- مقبول ومنهي
    c_status_rejected  CONSTANT VARCHAR2(1) := '3';   -- مرفوض

    -- Forms texts (verbatim)
    c_msg_reject_reason CONSTANT VARCHAR2(200) := 'يجب إدخال سبب الرفض';                -- UPD_VSSL_CNTNRS
    c_msg_tabadul_ok    CONSTANT VARCHAR2(200) := 'تم الارسال إلى تبادل بنجاح';          -- SEND_TO_TABADUL
    c_msg_tabadul_error CONSTANT VARCHAR2(200) := 'حدث خطأ أثناء الارسال لتبادل';        -- SEND_TO_TABADUL
    -- APEX-only texts (Forms: FRM messages) - review at UAT
    c_msg_no_request    CONSTANT VARCHAR2(200) := 'لا يوجد طلب إغلاق بهذا الرقم';        -- FRM-40301
    c_msg_no_open       CONSTANT VARCHAR2(200) := 'لا يوجد طلب مفتوح، اختر الطلب أولاً';
    c_msg_no_insert     CONSTANT VARCHAR2(200) := 'لا يمكن إضافة طلب إغلاق في هذه الشاشة'; -- FRM-41050 (Insert Allowed = false)
    c_msg_no_delete     CONSTANT VARCHAR2(200) := 'لا يمكن حذف طلب الإغلاق';              -- FRM-41049 (Delete Allowed = false)

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================
    -- the open request (P0_PAGE_PK = ROWID of CNTNR_CLOSING, URL-safe or not)
    FUNCTION request (p_page_pk IN VARCHAR2) RETURN cntnr_closing%ROWTYPE
    IS
        v_row   cntnr_closing%ROWTYPE;
        v_rowid VARCHAR2(30) := FORMS_APX.ROWID_FROM_URL(p_page_pk);
    BEGIN
        SELECT * INTO v_row FROM cntnr_closing cc WHERE cc.ROWID = CHARTOROWID(v_rowid);
        RETURN v_row;
    EXCEPTION
        WHEN NO_DATA_FOUND OR VALUE_ERROR OR SYS_INVALID_ROWID THEN    -- ORA-01410 of CHARTOROWID
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_open);
            RETURN v_row;
    END request;

    -- status of the stored request; NULL when no request is open
    FUNCTION stored_status (p_page_pk IN VARCHAR2) RETURN VARCHAR2
    IS
    BEGIN
        IF p_page_pk IS NULL THEN
            RETURN NULL;
        END IF;
        RETURN TO_CHAR(request(p_page_pk).closing_req_stat);
    END stored_status;

    -- PORT_CD.WHEN-VALIDATE-ITEM / POST-QUERY look-up (WHEN OTHERS NULL in Forms -> NULL)
    FUNCTION port_name (p_port_cd IN NUMBER) RETURN VARCHAR2
    IS
        v_name sd_ports.port_name%TYPE;
    BEGIN
        SELECT sdp.port_name INTO v_name FROM sd_ports sdp WHERE sdp.port_cd = p_port_cd;
        RETURN v_name;
    EXCEPTION
        WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
            RETURN NULL;
    END port_name;

    -- POST-QUERY cursor c_mfst: the last open manifest of the container (first row of MFST_DT DESC)
    PROCEDURE last_manifest (p_port_cd   IN     NUMBER,
                             p_cntnr_mrk IN     VARCHAR2,
                             p_mfst_nbr     OUT NUMBER,
                             p_mfst_dt      OUT DATE,
                             p_mfst_type    OUT NUMBER)
    IS
    BEGIN
        FOR i IN (SELECT vsc.mfst_nbr, vsc.mfst_dt, vsc.mfst_type
                    FROM vssl_cntnrs vsc
                   WHERE NVL(vsc.cntnr_sta_cd, 0) = 0
                     AND vsc.port_cd = p_port_cd
                     AND vsc.cntnr_mrk = p_cntnr_mrk
                   ORDER BY vsc.mfst_dt DESC) LOOP
            p_mfst_nbr  := i.mfst_nbr;
            p_mfst_dt   := i.mfst_dt;
            p_mfst_type := i.mfst_type;
            EXIT;
        END LOOP;
    END last_manifest;

    -- Source: PU UPD_VSSL_CNTNRS, status 2 (مقبول): close the container and add its movements (DM-364B).
    -- The MFST_* items of Forms were filled by POST-QUERY before the update: the manifest is read before the UPDATE.
    PROCEDURE upd_vssl_cntnrs (p_port_cd IN NUMBER, p_cntnr_mrk IN VARCHAR2)
    IS
        v_mfst_nbr     NUMBER;
        v_mfst_dt      DATE;
        v_mfst_type    NUMBER;
        v_message_code NUMBER;
        v_message_desc VARCHAR2(200);
    BEGIN
        last_manifest(p_port_cd, p_cntnr_mrk, v_mfst_nbr, v_mfst_dt, v_mfst_type);
        UPDATE vssl_cntnrs vsc
           SET vsc.cntnr_sta_cd = 2
         WHERE vsc.port_cd = p_port_cd
           AND vsc.cntnr_mrk = p_cntnr_mrk
           AND NVL(vsc.cntnr_sta_cd, 0) = 0;
        -- DM-364B Mohamed Shehata 15-12-2018: after the status change add record(s) in CNTNRS_MOVMENTS
        IF NVL(gnrl.get_customs_setting('CNTNR_MOVMENT_DM364', 18), 0) = 1 THEN
            FOR i IN (SELECT DISTINCT vsc.cntnr_type_cd
                        FROM vssl_cntnrs vsc
                       WHERE vsc.port_cd = p_port_cd
                         AND vsc.cntnr_mrk = p_cntnr_mrk
                         AND (v_mfst_type IS NULL OR v_mfst_nbr IS NULL OR v_mfst_dt IS NULL
                              OR (vsc.mfst_type = v_mfst_type AND vsc.mfst_nbr = v_mfst_nbr
                                  AND vsc.mfst_dt = v_mfst_dt))) LOOP
                sea_shpmt.cntnr_movment(p_port_cd, p_cntnr_mrk, i.cntnr_type_cd, 4, 5, v_message_code, v_message_desc);
                -- Forms: FORMS_DDL('commit') after each movement - not converted (APEX commits the page once).
                -- SUGGESTION: check v_message_code (Forms ignored it).
            END LOOP;
        END IF;
    END upd_vssl_cntnrs;

    -- =========================================================================
    -- f345 HELPERS
    -- =========================================================================
    PROCEDURE P0_PAGE_PK_CHECK (P_PAGE_PK IN OUT VARCHAR2)
    IS
        v_count NUMBER;
    BEGIN
        IF P_PAGE_PK IS NULL THEN
            RETURN;
        END IF;
        P_PAGE_PK := FORMS_APX.ROWID_FROM_URL(P_PAGE_PK);   -- URL-safe ROWID of page 215001 -> ROWID
        SELECT COUNT(*) INTO v_count FROM cntnr_closing cc WHERE cc.ROWID = CHARTOROWID(P0_PAGE_PK_CHECK.P_PAGE_PK);
        IF v_count = 0 THEN
            P_PAGE_PK := NULL;
        END IF;
    EXCEPTION
        WHEN OTHERS THEN   -- not a ROWID (ORA-01410)
            P_PAGE_PK := NULL;
    END P0_PAGE_PK_CHECK;

    -- =========================================================================
    -- BLOCK CNTNR_CLOSING
    -- =========================================================================
    PROCEDURE PORT_CD_WHEN_VALIDATE_ITEM (P_PORT_CD   IN     NUMBER,
                                          P_PORT_NAME    OUT VARCHAR2)
    IS
    BEGIN
        P_PORT_NAME := port_name(P_PORT_CD);
    END PORT_CD_WHEN_VALIDATE_ITEM;

    PROCEDURE CLOSING_ISN_VALIDATE_ITEM (P_PORT_CD           IN     NUMBER,
                                         P_CNTNR_CLOSING_ISN IN     NUMBER,
                                         P_REQUEST_EXISTS       OUT VARCHAR2)
    IS
        v_count NUMBER;
    BEGIN
        P_REQUEST_EXISTS := 'N';
        IF P_CNTNR_CLOSING_ISN IS NULL THEN                     -- KEY-NEXT-ITEM: empty -> LOV (page 0 SEARCH)
            RETURN;
        END IF;
        SELECT COUNT(*) INTO v_count FROM cntnr_closing cc
         WHERE cc.cntnr_closing_isn = CLOSING_ISN_VALIDATE_ITEM.P_CNTNR_CLOSING_ISN
           AND (CLOSING_ISN_VALIDATE_ITEM.P_PORT_CD IS NULL OR cc.port_cd = CLOSING_ISN_VALIDATE_ITEM.P_PORT_CD);
        IF v_count = 0 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_request);
        ELSIF v_count = 1 THEN
            P_REQUEST_EXISTS := 'Y';                            -- EXECUTE_QUERY
        ELSE
            P_REQUEST_EXISTS := 'M';                            -- CALL_ISN_LOV -> search page 215001
        END IF;
    END CLOSING_ISN_VALIDATE_ITEM;

    FUNCTION PRE_QUERY (P_PORT_CD           IN NUMBER,
                        P_CNTNR_CLOSING_ISN IN NUMBER)
       RETURN VARCHAR2
    IS
    BEGIN
        -- block ORDER BY port_cd, cntnr_closing_isn: the first queried record
        FOR i IN (SELECT ROWIDTOCHAR(cc.ROWID) AS row_id
                    FROM cntnr_closing cc
                   WHERE cc.cntnr_closing_isn = PRE_QUERY.P_CNTNR_CLOSING_ISN
                     AND (PRE_QUERY.P_PORT_CD IS NULL OR cc.port_cd = PRE_QUERY.P_PORT_CD)
                   ORDER BY cc.port_cd, cc.cntnr_closing_isn) LOOP
            RETURN i.row_id;
        END LOOP;
        FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_request);       -- FRM-40301 (query caused no records)
        RETURN NULL;
    END PRE_QUERY;

    PROCEDURE POST_QUERY (P_PORT_CD     IN     NUMBER,
                          P_REP_NBR     IN     NUMBER,
                          P_CNTNR_MRK   IN     VARCHAR2,
                          P_PORT_NAME      OUT VARCHAR2,
                          P_REP_NAME       OUT VARCHAR2,
                          P_MFST_NBR       OUT NUMBER,
                          P_MFST_DT        OUT VARCHAR2,
                          P_MFST_TYPE      OUT NUMBER)
    IS
        v_mfst_dt DATE;
    BEGIN
        P_PORT_NAME := port_name(P_PORT_CD);
        BEGIN
            SELECT r.rep_name INTO POST_QUERY.P_REP_NAME FROM reps r
             WHERE r.port_cd = POST_QUERY.P_PORT_CD AND r.rep_nbr = POST_QUERY.P_REP_NBR;
        EXCEPTION
            WHEN OTHERS THEN                                    -- Forms: WHEN OTHERS THEN NULL
                P_REP_NAME := NULL;
        END;
        last_manifest(P_PORT_CD, P_CNTNR_MRK, P_MFST_NBR, v_mfst_dt, P_MFST_TYPE);
        P_MFST_DT := FORMS_APX.HIJRI_TEXT(v_mfst_dt);
    END POST_QUERY;

    FUNCTION CLOSING_REQ_STAT_IS_READ_ONLY (P_PAGE_PK IN VARCHAR2)
       RETURN BOOLEAN
    IS
    BEGIN
        -- DO_RECORD_UN_UPDATABLE: status 1 -> updatable; accepted / rejected -> not; no request -> Insert Allowed = false
        RETURN NVL(stored_status(P_PAGE_PK), 'X') <> c_status_submitted;
    END CLOSING_REQ_STAT_IS_READ_ONLY;

    FUNCTION REQ_REASON_IS_READ_ONLY (P_PAGE_PK IN VARCHAR2)
       RETURN BOOLEAN
    IS
    BEGIN
        RETURN CLOSING_REQ_STAT_IS_READ_ONLY(P_PAGE_PK);        -- same rule in DO_RECORD_UN_UPDATABLE
    END REQ_REASON_IS_READ_ONLY;

    FUNCTION REQ_REJECT_REASON_IS_READ_ONLY (P_PAGE_PK IN VARCHAR2)
       RETURN BOOLEAN
    IS
    BEGIN
        -- DO_RECORD_UN_UPDATABLE: accepted / rejected -> disabled (UPD_REASON_FLAG = 0; the flag is set only by a
        -- failed save of the same record, which APEX shows again unchanged - not converted). For a request with
        -- status 1 DIS_ENA_REJECT_REASON decides on the client (DA CLOSING_REQ_STAT WHEN-LIST-CHANGED).
        RETURN CLOSING_REQ_STAT_IS_READ_ONLY(P_PAGE_PK);
    END REQ_REJECT_REASON_IS_READ_ONLY;

    FUNCTION CNTNR_CLOSING_DT_VALIDATION (P_CNTNR_CLOSING_DT IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        RETURN FORMS_APX.HIJRI_DATE_ERROR(P_CNTNR_CLOSING_DT);  -- HIJDATE.VALID_HIJ_DATE
    END CNTNR_CLOSING_DT_VALIDATION;

    FUNCTION REQ_REJECT_REASON_VALIDATION (P_CLOSING_REQ_STAT  IN VARCHAR2,
                                           P_REQ_REJECT_REASON IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        IF P_CLOSING_REQ_STAT = c_status_rejected AND P_REQ_REJECT_REASON IS NULL THEN
            RETURN c_msg_reject_reason;
        END IF;
        RETURN NULL;
    END REQ_REJECT_REASON_VALIDATION;

    PROCEDURE PRE_INSERT
    IS
    BEGIN
        FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_insert);
    END PRE_INSERT;

    PROCEDURE PRE_UPDATE (P_PAGE_PK           IN     VARCHAR2,
                          P_CNTNR_CLOSING_DT  IN     VARCHAR2,
                          P_CLOSING_REQ_STAT  IN     VARCHAR2,
                          P_REQ_REASON        IN     VARCHAR2,
                          P_REQ_REJECT_REASON IN OUT VARCHAR2,
                          P_RECORD_CHANGED       OUT VARCHAR2)
    IS
        v_row cntnr_closing%ROWTYPE := request(P_PAGE_PK);
        v_dt  DATE := FORMS_APX.HIJRI_TEXT_TO_DATE(P_CNTNR_CLOSING_DT);
    BEGIN
        -- Forms fires PRE-UPDATE only for a changed record (record status CHANGED)
        IF  (v_row.cntnr_closing_dt = v_dt OR (v_row.cntnr_closing_dt IS NULL AND v_dt IS NULL))
        AND NVL(TO_CHAR(v_row.closing_req_stat), CHR(0)) = NVL(P_CLOSING_REQ_STAT, CHR(0))
        AND NVL(v_row.req_reason, CHR(0)) = NVL(P_REQ_REASON, CHR(0))
        AND NVL(v_row.req_reject_reason, CHR(0)) = NVL(P_REQ_REJECT_REASON, CHR(0)) THEN
            P_RECORD_CHANGED := 'N';
            RETURN;
        END IF;
        P_RECORD_CHANGED := 'Y';
        -- Source: PU UPD_VSSL_CNTNRS
        IF P_CLOSING_REQ_STAT = c_status_rejected THEN          -- تم رفض الطلب
            FORMS_APX.CHECK_ERROR(REQ_REJECT_REASON_VALIDATION(P_CLOSING_REQ_STAT, P_REQ_REJECT_REASON));
        ELSE                                                    -- لم يتم الرفض بعد
            P_REQ_REJECT_REASON := NULL;
        END IF;
        IF P_CLOSING_REQ_STAT = c_status_accepted THEN          -- مقبول
            upd_vssl_cntnrs(v_row.port_cd, v_row.cntnr_mrk);
        END IF;
    END PRE_UPDATE;

    PROCEDURE SEND_TO_TABADUL (P_PAGE_PK IN VARCHAR2)
    IS
        v_row         cntnr_closing%ROWTYPE := request(P_PAGE_PK);
        v_req_stat    VARCHAR2(20);
        v_status_code NUMBER;
        v_error_msg   VARCHAR2(2000);
    BEGIN
        IF v_row.closing_req_stat = 2 THEN
            v_req_stat := 'ACCEPTED';
        ELSIF v_row.closing_req_stat = 3 THEN
            v_req_stat := 'REJECTED';
        END IF;
        SEA_SHPMT.CNTNR_CLOSE_RESPONSE(v_row.cntnr_closing_isn, v_row.cntnr_mrk, v_req_stat, v_row.req_reject_reason,
                                       v_status_code, v_error_msg);
        -- STR.DISPALERT (INFORMATION / ERROR) without FORM_TRIGGER_FAILURE: the save goes on
        IF v_status_code = 0 THEN
            FORMS_APX.MESSAGE(c_msg_tabadul_ok);
        ELSE
            FORMS_APX.MESSAGE(c_msg_tabadul_error);
        END IF;
    END SEND_TO_TABADUL;

    PROCEDURE PRE_DELETE
    IS
    BEGIN
        FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_delete);
    END PRE_DELETE;

    -- =========================================================================
    -- BLOCK CNTNR_CLOSING_DOC
    -- =========================================================================
    FUNCTION DOCUMENT_URL (P_CURR_PORT_CD IN NUMBER,
                           DOC_PATH       IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_domain_path VARCHAR2(240);
        v_doc_path    VARCHAR2(1000);
    BEGIN
        BEGIN
            SELECT crc.rv_meaning INTO v_domain_path FROM cg_ref_codes crc
             WHERE crc.rv_low_value = TO_CHAR(DOCUMENT_URL.P_CURR_PORT_CD)
               AND UPPER(crc.rv_domain) = 'CNTNR_CLOSE_PATH';
        EXCEPTION
            WHEN OTHERS THEN                                    -- Forms: WHEN OTHERS THEN NULL
                v_domain_path := NULL;
        END;
        IF v_domain_path IS NULL OR DOC_PATH IS NULL THEN
            RETURN NULL;
        END IF;
        v_doc_path := REPLACE(v_domain_path || DOC_PATH, '\', '/');
        -- HOST('cmd /c if exist <path> start <path>'): a UNC path \\server\share -> file://server/share, a drive path
        -- e:\x -> file:///e:/x. SUGGESTION: serve the file from the server (open question O1).
        RETURN CASE WHEN v_doc_path LIKE '//%' THEN 'file:' ELSE 'file:///' END || v_doc_path;
    END DOCUMENT_URL;

    -- =========================================================================
    -- PACKAGE VERSION   (SELECT SPSS2150.PKG_VERSION FROM dual;)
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
    -- -- APEX-DA: CNTNR_CLOSING.CLOSING_REQ_STAT.WHEN-LIST-CHANGED + PRE-RECORD -> PU DIS_ENA_REJECT_REASON: DA
    --    "CLOSING_REQ_STAT WHEN-LIST-CHANGED" (change + page load): status 3 unlocks REQ_REJECT_REASON (Required:
    --    validation REQ_REJECT_REASON VALIDATION), any other status locks it (lock_items, never Disable).
    -- -- APEX-DA: CNTNR_CLOSING_ISN.KEY-NEXT-ITEM / ISN_LOV_BTN / KEY-LISTVAL (CALL_ISN_LOV) = page 0 SEARCH (215001)
    --    or DA "CNTNR_CLOSING_ISN WHEN-VALIDATE-ITEM" (typed number).
    -- -- APEX-DA: PORT_CD.KEY-LISTVAL / PORT_LOV_BTN (CALL_PORTS_LOV: only P_CURR_PORT_CD) and REP_NBR.KEY-LISTVAL /
    --    REP_LOV_BTN (CALL_REP_LOV): the items are not updatable - the LOVs work only in ENTER-QUERY; the typed port
    --    filters the search page.
    -- -- APEX-DA: CNTNR_CLOSING_DT.KEY-LISTVAL / KEY-F4 (INTRFACE Hijri calendar / date converter) - text item in the
    --    Hijri format (placeholder).
END SPSS2150;
/
SHOW ERRORS
