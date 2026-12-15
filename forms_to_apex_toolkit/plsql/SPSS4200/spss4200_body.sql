-- =============================================================================
-- Package body: SPSS4200   (matches spss4200_spec.sql - f345 standard)
-- Source form : SPSS4200.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 002
-- Author      : Claude Code     Created: 2026-12-05
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK (the page commits),
--        parameters named after their binds without I_ / IO_ / O_; page items P<page>_X -> P_X;
--        inside SQL every parameter is qualified with its member name; identifiers <= 30 bytes; no BOOLEAN in SQL.
-- Layout: CONSTANTS -> PRIVATE HELPERS -> f345 HELPERS -> BLOCK BA_REPKG_REQS -> BLOCK BA_STRG_REQ_ITEM2
--         -> BLOCK BA_RPKG_RSLTD_ITEMS -> FUNCTIONS -> VERSION -> UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only).
-- Status: NOT COMPILED.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS4200
AS
    -- ACTIVITY.ADD_ACTIVITY(18, 10, <type>, <key>): system object 18, subject 10 = repackaging request
    -- types: 1 insert, 2 update, 3 delete, 4 to review, 5 reject, 7 accept, 8 correct
    c_activity_object  CONSTANT NUMBER := 18;
    c_subject_request  CONSTANT NUMBER := 10;
    -- the Forms PKEY dates use the session format of FORM.PRE-FORM (NLS_DATE_FORMAT 'YYYY/MM/DD HH24:MI:SS')
    c_key_date_format  CONSTANT VARCHAR2(30) := 'YYYY/MM/DD HH24:MI:SS';
    c_storage_accepted CONSTANT NUMBER := 4;       -- BA_STRG_REQS.REQ_STA_CD of an accepted storage request
    c_transhipment     CONSTANT NUMBER := 4;       -- STRG_DIRECTION_CD 4: transhipment purpose

    -- Forms texts (verbatim)
    c_msg_fiscal_year   CONSTANT VARCHAR2(200) := 'خطأ في احتساب بداية السنة المالية';
    c_msg_port_invalid  CONSTANT VARCHAR2(200) := 'رمز الجمرك غير صحيح';
    c_msg_code_invalid  CONSTANT VARCHAR2(200) := 'رمز غير صحيح';
    c_msg_transhipment  CONSTANT VARCHAR2(200) := 'لا يمكن عمل طلب إعادة تغليف على طلب تخزين الغرض منه المسافنة';
    c_msg_bl_tranship   CONSTANT VARCHAR2(200) := 'لا يمكن عمل إعادة تغليف لصنف تخزين على بوليصة موقع تخزينها مسافنة';
    c_msg_unknown_fun   CONSTANT VARCHAR2(200) := 'خطأ داخلي في أكواد الوظائف - إتصل بالمساندة الفنية';   -- EXECUTE_FUNCTION
    c_msg_module_unknown CONSTANT VARCHAR2(200) := 'الشاشة المطلوبة غير معرفة داخل نظام الأمن او انها غير فعالة';
    c_msg_delete_right  CONSTANT VARCHAR2(200) := 'ليس لديك صلاحية الحذف';      -- ON-ERROR 1031 / Delete Allowed
    c_msg_update_right  CONSTANT VARCHAR2(200) := 'ليس لديك صلاحية التعديل';    -- ON-ERROR 1031 / Update Allowed
    c_msg_insert_right  CONSTANT VARCHAR2(200) := 'ليس لديك صلاحية الادخال ';  -- ON-ERROR 1031 / Insert Allowed
    -- APEX-only texts (Forms: a silent FORM_TRIGGER_FAILURE, a disabled function or the commit message) - review at UAT
    c_msg_no_record     CONSTANT VARCHAR2(200) := 'لا يوجد طلب إعادة تغليف مفتوح، اختر الطلب أولاً';
    c_msg_record_open   CONSTANT VARCHAR2(200) := 'الطلب محفوظ بالفعل - استخدم مسح لإدخال طلب جديد';
    c_msg_no_item       CONSTANT VARCHAR2(200) := 'اختر صنف التخزين أولاً';
    c_msg_fun_disabled  CONSTANT VARCHAR2(200) := 'هذه الوظيفة غير متاحة للسجل الحالي';                      -- ADJ_FUNS
    c_msg_not_converted CONSTANT VARCHAR2(200) := ' غير محولة إلى APEX بعد';
    c_msg_ard_setting   CONSTANT VARCHAR2(200) := 'إعداد التقارير غير معرف: ';
    c_msg_saved         CONSTANT VARCHAR2(200) := 'تم الحفظ بنجاح';

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================

    -- ACTIVITY.ADD_ACTIVITY(18, 10, p_type, p_key) of CIC_LIB.pld -> ACTIVITY_DB with the f345 items (as SPSS4120)
    PROCEDURE add_activity (p_type         IN NUMBER,
                            p_key          IN VARCHAR2,
                            p_curr_port_cd IN NUMBER,
                            p_user_id      IN VARCHAR2,
                            p_ws_id        IN VARCHAR2)
    IS
        v_msg VARCHAR2(2000);
    BEGIN
        IF activity_db.add_activity(c_activity_object, c_subject_request, p_type, p_key,
                                    p_curr_port_cd, p_user_id, p_ws_id, v_msg) = 0 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(v_msg);
        END IF;
    END add_activity;

    -- Des$Form_errors.MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists') of the CGRI$ checks
    PROCEDURE refuse_if_children (p_count IN NUMBER, p_parent IN VARCHAR2, p_child IN VARCHAR2)
    IS
    BEGIN
        IF p_count > 0 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE('لا يمكن حذف ' || p_parent || ' طالما أن التابع ' || p_child || ' موجود');
        END IF;
    END refuse_if_children;

    -- the open request (P0_PAGE_PK); NULL row when none
    FUNCTION request_row (p_page_pk IN VARCHAR2) RETURN ba_repkg_reqs%ROWTYPE
    IS
        v_row ba_repkg_reqs%ROWTYPE;
    BEGIN
        IF p_page_pk IS NOT NULL THEN
            SELECT reprq.* INTO v_row FROM ba_repkg_reqs reprq
             WHERE reprq.ROWID = CHARTOROWID(FORMS_APX.ROWID_FROM_URL(p_page_pk));
        END IF;
        RETURN v_row;
    EXCEPTION
        WHEN NO_DATA_FOUND OR VALUE_ERROR OR SYS_INVALID_ROWID THEN
            RETURN v_row;
    END request_row;

    -- the open request, refused when none (functions, DML)
    FUNCTION open_request (p_page_pk IN VARCHAR2) RETURN ba_repkg_reqs%ROWTYPE
    IS
        v_row ba_repkg_reqs%ROWTYPE := request_row(p_page_pk);
    BEGIN
        IF v_row.repkg_req_nbr IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_record);
        END IF;
        RETURN v_row;
    END open_request;

    -- the storage item of the page (P4200_ITEM_ROW_ID); NULL row when none
    FUNCTION item_row (p_item_row_id IN VARCHAR2) RETURN ba_strg_req_items%ROWTYPE
    IS
        v_row ba_strg_req_items%ROWTYPE;
    BEGIN
        IF p_item_row_id IS NOT NULL THEN
            SELECT sri.* INTO v_row FROM ba_strg_req_items sri WHERE sri.ROWID = CHARTOROWID(p_item_row_id);
        END IF;
        RETURN v_row;
    EXCEPTION
        WHEN NO_DATA_FOUND OR VALUE_ERROR OR SYS_INVALID_ROWID THEN
            RETURN v_row;
    END item_row;

    -- a result row (grid ROW_ID); NULL row for a new row
    FUNCTION result_row (p_row_id IN VARCHAR2) RETURN ba_rpkg_rsltd_items%ROWTYPE
    IS
        v_row ba_rpkg_rsltd_items%ROWTYPE;
    BEGIN
        IF p_row_id IS NOT NULL THEN
            SELECT rri.* INTO v_row FROM ba_rpkg_rsltd_items rri WHERE rri.ROWID = CHARTOROWID(p_row_id);
        END IF;
        RETURN v_row;
    EXCEPTION
        WHEN NO_DATA_FOUND OR VALUE_ERROR OR SYS_INVALID_ROWID THEN
            RETURN v_row;
    END result_row;

    -- PKEY of the request: PORT_CD!REPKG_REQ_NBR!REPKG_REQ_DT
    FUNCTION request_key (p_req IN ba_repkg_reqs%ROWTYPE) RETURN VARCHAR2
    IS
    BEGIN
        RETURN p_req.port_cd || '!' || p_req.repkg_req_nbr || '!' || TO_CHAR(p_req.repkg_req_dt, c_key_date_format);
    END request_key;

    -- SD_PORTS.PORT_NAME (NULL when not found)
    FUNCTION port_name (p_port_cd IN NUMBER) RETURN VARCHAR2
    IS
        v_name sd_ports.port_name%TYPE;
    BEGIN
        SELECT sdp.port_name INTO v_name FROM sd_ports sdp WHERE sdp.port_cd = p_port_cd;
        RETURN v_name;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN NULL;
    END port_name;

    -- comma list membership (ADJ_FUNS allow-list)
    FUNCTION in_list (p_list IN VARCHAR2, p_code IN VARCHAR2) RETURN BOOLEAN
    IS
    BEGIN
        RETURN INSTR(',' || p_list || ',', ',' || p_code || ',') > 0;
    END in_list;

    -- the storage item p_seq of the storage request of the repackaging request (NULL row when none)
    FUNCTION storage_item (p_req IN ba_repkg_reqs%ROWTYPE, p_seq IN NUMBER) RETURN ba_strg_req_items%ROWTYPE
    IS
        v_row ba_strg_req_items%ROWTYPE;
    BEGIN
        SELECT sri.* INTO v_row FROM ba_strg_req_items sri
         WHERE sri.port_cd = p_req.port_cd AND sri.strg_req_nbr = p_req.strg_req_nbr
           AND sri.strg_req_dt = p_req.strg_req_dt AND sri.strd_item_seq = p_seq;
        RETURN v_row;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN v_row;
    END storage_item;

    -- number of the results of a storage item
    FUNCTION item_results (p_item IN ba_strg_req_items%ROWTYPE) RETURN NUMBER
    IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_count FROM ba_rpkg_rsltd_items rri
         WHERE rri.port_cd = p_item.port_cd AND rri.strg_req_nbr = p_item.strg_req_nbr
           AND rri.strg_req_dt = p_item.strg_req_dt AND rri.strd_item_seq = p_item.strd_item_seq;
        RETURN v_count;
    END item_results;

    -- BA_OUT_ITEMS of a storage item (p_rsltd_seq NULL: any; -1: any with a result; else of that result)
    FUNCTION out_items (p_item IN ba_strg_req_items%ROWTYPE, p_rsltd_seq IN NUMBER) RETURN NUMBER
    IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_count FROM ba_out_items oti
         WHERE oti.port_cd = p_item.port_cd AND oti.strg_req_nbr = p_item.strg_req_nbr
           AND oti.strg_req_dt = p_item.strg_req_dt AND oti.strd_item_seq = p_item.strd_item_seq
           AND (p_rsltd_seq IS NULL
                OR (p_rsltd_seq = -1 AND oti.rsltd_item_seq IS NOT NULL)
                OR oti.rsltd_item_seq = p_rsltd_seq)
           AND ROWNUM = 1;
        RETURN v_count;
    END out_items;

    -- VSSL_BLS STRG_LOC_CD / EDI_STA_CD of the BL of a storage item (WHEN-NEW-BLOCK / WHEN-NEW-RECORD-INSTANCE)
    PROCEDURE bl_status (p_item IN ba_strg_req_items%ROWTYPE, p_strg_loc_cd OUT NUMBER, p_edi_sta_cd OUT NUMBER)
    IS
    BEGIN
        SELECT vb.strg_loc_cd, NVL(vb.edi_sta_cd, 1) INTO p_strg_loc_cd, p_edi_sta_cd FROM vssl_bls vb
         WHERE vb.port_cd = p_item.port_cd AND vb.mfst_type = p_item.mfst_type AND vb.mfst_nbr = p_item.mfst_nbr
           AND vb.mfst_dt = p_item.mfst_dt AND vb.bl_seq = p_item.bl_seq;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            p_strg_loc_cd := NULL;
            p_edi_sta_cd := NULL;
    END bl_status;

    -- PU SET_REPKG_ORDER_STATUS: the queried request editable (REPKG_RMRKS, results) for the status / user
    FUNCTION request_editable (p_req IN ba_repkg_reqs%ROWTYPE, p_job_id IN NUMBER, p_user_type IN NUMBER) RETURN BOOLEAN
    IS
    BEGIN
        IF p_req.repkg_req_nbr IS NULL THEN
            RETURN TRUE;                                     -- new record
        END IF;
        RETURN (p_req.req_sta_cd IN (1, 3) AND (p_user_type = 3 OR p_job_id IN (1, 2)))
            OR (p_req.req_sta_cd = 2 AND p_job_id IN (1, 2));
    END request_editable;

    -- TMPLT EXECUTE_FUNCTION: the module of the function (SC_SYSTEM_OBJECTS.FUN_MODULE, SYS_TYPE 5 form / 6 report)
    -- (as SPSS4120.called_module)
    PROCEDURE called_module (p_code IN VARCHAR2, p_module_id IN NUMBER, p_sysobj_id OUT NUMBER, p_file OUT VARCHAR2,
                             p_name OUT VARCHAR2, p_seq_no OUT NUMBER, p_sys_type OUT NUMBER)
    IS
    BEGIN
        SELECT t.sysobj_id, UPPER(REGEXP_REPLACE(TRIM(t.sys_os_file_name), '\..*$', '')), t.sys_aname, t.seq_no, t.sys_type
          INTO p_sysobj_id, p_file, p_name, p_seq_no, p_sys_type
          FROM sc_system_objects f, sc_system_objects t
         WHERE UPPER(TRIM(f.sys_os_file_name)) = p_code AND f.mainsysobj_id = p_module_id AND f.sys_status = 1
           AND t.sysobj_id = f.fun_module AND t.sys_type IN (5, 6) AND t.sys_status = 1 AND ROWNUM = 1;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_module_unknown);
    END called_module;

    -- APEX_PAGE.GET_URL of a page with the page items P<page>_<name> that exist on that page (as SPSS4120.page_url)
    FUNCTION page_url (p_app_id IN NUMBER, p_page IN NUMBER, p_names IN apex_t_varchar2, p_values IN apex_t_varchar2)
       RETURN VARCHAR2
    IS
        v_items  VARCHAR2(4000);
        v_values VARCHAR2(4000);
        v_cnt    NUMBER;
    BEGIN
        FOR i IN 1 .. p_names.COUNT LOOP
            SELECT COUNT(*) INTO v_cnt FROM apex_application_page_items api
             WHERE api.application_id = p_app_id AND api.page_id = p_page
               AND api.item_name = 'P' || p_page || '_' || p_names(i);
            IF v_cnt > 0 AND p_values(i) IS NOT NULL THEN
                v_items  := v_items || CASE WHEN v_items IS NOT NULL THEN ',' END || 'P' || p_page || '_' || p_names(i);
                v_values := v_values || CASE WHEN v_values IS NOT NULL THEN ',' END || REPLACE(p_values(i), ',', '');
            END IF;
        END LOOP;
        RETURN APEX_PAGE.GET_URL(p_application => p_app_id, p_page => p_page, p_request => 'CALLER_PARAMETERS', p_clear_cache => TO_CHAR(p_page),
                                 p_items => v_items, p_values => v_values, p_triggering_element => 'apex.jQuery(document)');
    END page_url;

    -- REP.Run_Product of TMPLT EXECUTE_FUNCTION -> ardpdf link of <REPORT>_ARD.ARD_<REPORT> (as SPSS4120.ard_link)
    FUNCTION ard_link (p_report IN VARCHAR2, p_values IN apex_t_varchar2) RETURN VARCHAR2
    IS
        v_url VARCHAR2(4000);
        FUNCTION setting (p_name IN VARCHAR2) RETURN VARCHAR2 IS
            v_value sc_port_setting.var_value%TYPE;
        BEGIN
            SELECT MAX(s.var_value) INTO v_value FROM sc_port_setting s
             WHERE s.port_cd = 99 AND s.sysobj_id = 999 AND s.var_name = p_name;
            IF v_value IS NULL THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_ard_setting || p_name);
            END IF;
            RETURN v_value;
        END setting;
    BEGIN
        v_url := setting('ARD_URL');
        v_url := v_url || CASE WHEN INSTR(v_url, '?') > 0 THEN CHR(38) ELSE '?' END
                 || 'func_name=LIB_APX_USR.' || p_report || '_ARD.ARD_' || p_report;
        FOR i IN 1 .. p_values.COUNT LOOP
            v_url := v_url || CHR(38) || 'P_PARAMETER' || i || '=' || UTL_URL.ESCAPE(p_values(i), TRUE, 'UTF-8');
        END LOOP;
        RETURN v_url || CHR(38) || 'DsName=' || UTL_URL.ESCAPE(setting('ARD_DSNAME'), TRUE, 'UTF-8');
    END ard_link;

    -- PU ADJ_FUNS (TMPLT.DISABLE_FUN of the seven functions, then ENABLE_FUN by status) -> comma list
    FUNCTION allowed_functions (p_req IN ba_repkg_reqs%ROWTYPE) RETURN VARCHAR2
    IS
        v_list   VARCHAR2(1000);
        v_origin NUMBER;
        PROCEDURE enable (p_code IN VARCHAR2) IS
        BEGIN
            v_list := v_list || CASE WHEN v_list IS NOT NULL THEN ',' END || p_code;
        END enable;
    BEGIN
        IF p_req.repkg_req_nbr IS NULL THEN       -- GET_RECORD_PROPERTY not CHANGED / QUERY
            RETURN NULL;
        END IF;
        BEGIN
            SELECT bsr.goods_origin_cd INTO v_origin FROM ba_strg_reqs bsr
             WHERE bsr.port_cd = p_req.port_cd AND bsr.strg_req_nbr = p_req.strg_req_nbr
               AND bsr.strg_req_dt = p_req.strg_req_dt;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                v_origin := NULL;
        END;
        IF v_origin = 1 THEN
            enable('OPEN_OUT_ITEMS');
        ELSE
            enable('OPEN_IN_ITEMS');
        END IF;
        -- the JOB_ID / P_USER_TYPE conditions of ADJ_FUNS are commented out in Forms
        IF p_req.req_sta_cd IN (1, 3) THEN
            enable('TRNFR2REVIEW');
            enable('DEL_ALL');
        ELSIF p_req.req_sta_cd = 2 THEN
            enable('REJECT_REQ');
            enable('ACCEPT_REQ');
        ELSIF p_req.req_sta_cd = 4 THEN
            enable('CRRCT_REQ');
        END IF;
        enable('PRINT_REQ');                     -- not adjusted by ADJ_FUNS: stays enabled (ENABLE_ALL_FUNS)
        RETURN v_list;
    END allowed_functions;

    -- items of the request that still keep a balance after repackaging (PU ACCEPT_REQ cursor C)
    FUNCTION balance_items (p_req IN ba_repkg_reqs%ROWTYPE) RETURN NUMBER
    IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_count FROM ba_strg_req_items sri
         WHERE sri.port_cd = p_req.port_cd AND sri.repkg_req_nbr = p_req.repkg_req_nbr
           AND sri.repkg_req_dt = p_req.repkg_req_dt
           AND (sri.pkgs_qty_balc > 0 OR sri.pkgs_wgt_balc > 0)
           AND EXISTS (SELECT 1 FROM ba_rpkg_rsltd_items rri
                        WHERE rri.port_cd = sri.port_cd AND rri.strg_req_nbr = sri.strg_req_nbr
                          AND rri.strg_req_dt = sri.strg_req_dt AND rri.strd_item_seq = sri.strd_item_seq);
        RETURN v_count;
    END balance_items;

    -- the item of the page for a result save (refused when none / not of the request)
    FUNCTION page_item (p_req IN ba_repkg_reqs%ROWTYPE, p_item_row_id IN VARCHAR2) RETURN ba_strg_req_items%ROWTYPE
    IS
        v_item ba_strg_req_items%ROWTYPE := item_row(p_item_row_id);
    BEGIN
        IF v_item.strd_item_seq IS NULL OR v_item.port_cd <> p_req.port_cd OR v_item.strg_req_nbr <> p_req.strg_req_nbr
           OR v_item.strg_req_dt <> p_req.strg_req_dt THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_item);
        END IF;
        RETURN v_item;
    END page_item;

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
        P_PAGE_PK := FORMS_APX.ROWID_FROM_URL(P_PAGE_PK);   -- URL-safe ROWID of page 420001 -> ROWID
        SELECT COUNT(*) INTO v_cnt FROM ba_repkg_reqs reprq WHERE reprq.ROWID = CHARTOROWID(P0_PAGE_PK_CHECK.P_PAGE_PK);
        IF v_cnt = 0 THEN
            P_PAGE_PK := NULL;
        END IF;
    EXCEPTION
        WHEN OTHERS THEN   -- not a ROWID (ORA-01410)
            P_PAGE_PK := NULL;
    END P0_PAGE_PK_CHECK;

    -- =========================================================================
    -- BLOCK BA_REPKG_REQS
    -- =========================================================================
    PROCEDURE WHEN_CREATE_RECORD (P_CURR_PORT_CD    IN     NUMBER,
                                  P_PORT_CD            OUT NUMBER,
                                  P_REPKG_REQ_DT       OUT VARCHAR2,
                                  P_L_SDP_PORT_NAME    OUT VARCHAR2)
    IS
    BEGIN
        -- WHEN-NEW-RECORD-INSTANCE: port NULL / 99 -> PORT_CD entrable (Read Only condition of the page item)
        IF P_CURR_PORT_CD IS NOT NULL AND P_CURR_PORT_CD <> 99 THEN
            P_PORT_CD := P_CURR_PORT_CD;
            P_L_SDP_PORT_NAME := port_name(P_CURR_PORT_CD);
        END IF;
        P_REPKG_REQ_DT := FORMS_APX.HIJRI_TEXT(FORMS_APX.CUR_HIJ_DATE);   -- REPKG_REQ_DT.WHEN-NEW-ITEM-INSTANCE
    END WHEN_CREATE_RECORD;

    PROCEDURE POST_QUERY (P_PORT_CD           IN     NUMBER,
                          P_STRG_REQ_NBR      IN     NUMBER,
                          P_STRG_REQ_DT       IN     VARCHAR2,
                          P_L_SDP_PORT_NAME      OUT VARCHAR2,
                          P_OWNER_NAME           OUT VARCHAR2,
                          P_GOODS_ORIGIN         OUT VARCHAR2,
                          P_STRG_DIRECTION       OUT VARCHAR2)
    IS
        v_dt DATE := FORMS_APX.HIJRI_TEXT_TO_DATE(P_STRG_REQ_DT);
    BEGIN
        P_L_SDP_PORT_NAME := port_name(P_PORT_CD);
        SELECT MAX(bsr.owner_name), MAX(gdo.rv_meaning), MAX(dir.rv_meaning)
          INTO POST_QUERY.P_OWNER_NAME, POST_QUERY.P_GOODS_ORIGIN, POST_QUERY.P_STRG_DIRECTION
          FROM ba_strg_reqs bsr, cg_ref_codes gdo, cg_ref_codes dir
         WHERE bsr.port_cd = POST_QUERY.P_PORT_CD AND bsr.strg_req_nbr = POST_QUERY.P_STRG_REQ_NBR
           AND bsr.strg_req_dt = v_dt
           AND gdo.rv_domain (+) = 'BA_GDS_ORIGINS' AND gdo.rv_low_value (+) = TO_CHAR(bsr.goods_origin_cd)
           AND dir.rv_domain (+) = 'BA_DIRECTION_TYPES' AND dir.rv_low_value (+) = TO_CHAR(bsr.strg_direction_cd);
    END POST_QUERY;

    FUNCTION BA_REPKG_REQS_IS_READ_ONLY (P_PAGE_PK   IN VARCHAR2,
                                         P_JOB_ID    IN NUMBER,
                                         P_USER_TYPE IN NUMBER)
       RETURN BOOLEAN
    IS
    BEGIN
        RETURN NOT request_editable(request_row(P_PAGE_PK), P_JOB_ID, P_USER_TYPE);
    END BA_REPKG_REQS_IS_READ_ONLY;

    FUNCTION PORT_CD_VALIDATION (P_PORT_CD IN NUMBER)
       RETURN VARCHAR2
    IS
        v_cnt NUMBER;
    BEGIN
        IF P_PORT_CD IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(*) INTO v_cnt FROM sd_ports sdp WHERE sdp.port_cd = PORT_CD_VALIDATION.P_PORT_CD AND sdp.port_status = 1;
        IF v_cnt = 0 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 200);
        END IF;
        RETURN NULL;
    END PORT_CD_VALIDATION;

    FUNCTION REPKG_REQ_NBR_VALIDATION (P_PORT_CD       IN NUMBER,
                                       P_REPKG_REQ_NBR IN NUMBER)
       RETURN VARCHAR2
    IS
        v_cnt NUMBER;
    BEGIN
        IF P_REPKG_REQ_NBR IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(*) INTO v_cnt FROM ba_repkg_reqs reprq
         WHERE reprq.port_cd = REPKG_REQ_NBR_VALIDATION.P_PORT_CD
           AND reprq.repkg_req_nbr = REPKG_REQ_NBR_VALIDATION.P_REPKG_REQ_NBR;
        IF v_cnt = 0 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 285);           -- STR.DISPARBMSG(18, 285, 'INFORMATION') + failure
        END IF;
        RETURN NULL;
    END REPKG_REQ_NBR_VALIDATION;

    PROCEDURE REPKG_REQ_NBR_VALIDATE_ITEM (P_PORT_CD          IN     NUMBER,
                                           P_REPKG_REQ_NBR    IN     NUMBER,
                                           P_REPKG_REQ_EXISTS    OUT VARCHAR2)
    IS
        v_cnt NUMBER;
    BEGIN
        FORMS_APX.CHECK_ERROR(REPKG_REQ_NBR_VALIDATION(P_PORT_CD, P_REPKG_REQ_NBR));
        SELECT COUNT(*) INTO v_cnt FROM ba_repkg_reqs reprq
         WHERE reprq.port_cd = REPKG_REQ_NBR_VALIDATE_ITEM.P_PORT_CD
           AND reprq.repkg_req_nbr = REPKG_REQ_NBR_VALIDATE_ITEM.P_REPKG_REQ_NBR;
        -- 1 -> EXECUTE_QUERY (DA Submit EXECUTE_QUERY); > 1 -> CALL_REPKG_REQ_NBR_LOV = search dialog 420001
        P_REPKG_REQ_EXISTS := CASE WHEN v_cnt = 1 THEN 'Y' WHEN v_cnt > 1 THEN 'M' ELSE 'N' END;
    END REPKG_REQ_NBR_VALIDATE_ITEM;

    FUNCTION PRE_QUERY (P_PORT_CD       IN NUMBER,
                        P_REPKG_REQ_NBR IN NUMBER)
       RETURN VARCHAR2
    IS
        v_rowid VARCHAR2(30);
    BEGIN
        SELECT MAX(ROWIDTOCHAR(x.rid)) KEEP (DENSE_RANK FIRST ORDER BY x.repkg_req_dt DESC)
          INTO v_rowid
          FROM (SELECT reprq.ROWID rid, reprq.repkg_req_dt FROM ba_repkg_reqs reprq
                 WHERE reprq.port_cd = PRE_QUERY.P_PORT_CD AND reprq.repkg_req_nbr = PRE_QUERY.P_REPKG_REQ_NBR) x;
        RETURN v_rowid;
    END PRE_QUERY;

    FUNCTION REPKG_REQ_DT_VALIDATION (P_REPKG_REQ_DT IN VARCHAR2,
                                      P_STRG_REQ_DT  IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_error VARCHAR2(4000) := FORMS_APX.HIJRI_DATE_ERROR(P_REPKG_REQ_DT);
    BEGIN
        IF v_error IS NOT NULL OR P_REPKG_REQ_DT IS NULL THEN
            RETURN v_error;
        END IF;
        IF FORMS_APX.HIJRI_TEXT_TO_DATE(P_REPKG_REQ_DT) > FORMS_APX.CUR_HIJ_DATE THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 290);
        END IF;
        IF P_STRG_REQ_DT IS NOT NULL
           AND FORMS_APX.HIJRI_TEXT_TO_DATE(P_STRG_REQ_DT) > FORMS_APX.HIJRI_TEXT_TO_DATE(P_REPKG_REQ_DT) THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 300);
        END IF;
        RETURN NULL;
    END REPKG_REQ_DT_VALIDATION;

    FUNCTION STRG_REQ_NBR_VALIDATION (P_PORT_CD       IN NUMBER,
                                      P_STRG_REQ_NBR  IN NUMBER,
                                      P_STRG_REQ_DT   IN VARCHAR2,
                                      P_REPKG_REQ_DT  IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_dt  DATE := FORMS_APX.HIJRI_TEXT_TO_DATE(P_STRG_REQ_DT);
        v_req ba_strg_reqs%ROWTYPE;
    BEGIN
        IF P_STRG_REQ_NBR IS NULL THEN
            RETURN NULL;
        END IF;
        -- the date is the Additional Output of the Popup LOV, set after the change event: without it the accepted
        -- (then the newest) request of the number is checked
        FOR r IN (SELECT bsr.* FROM ba_strg_reqs bsr
                   WHERE bsr.port_cd = STRG_REQ_NBR_VALIDATION.P_PORT_CD
                     AND bsr.strg_req_nbr = STRG_REQ_NBR_VALIDATION.P_STRG_REQ_NBR
                     AND bsr.strg_req_dt = NVL(v_dt, bsr.strg_req_dt)
                   ORDER BY DECODE(bsr.req_sta_cd, 4, 0, 1), bsr.strg_req_dt DESC) LOOP
            v_req := r;
            EXIT;
        END LOOP;
        IF v_req.strg_req_nbr IS NULL THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 305);            -- no storage request (of status 4)
        END IF;
        IF NVL(v_req.req_sta_cd, 0) <> c_storage_accepted THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 310);
        END IF;
        IF P_REPKG_REQ_DT IS NOT NULL AND v_req.strg_req_dt > FORMS_APX.HIJRI_TEXT_TO_DATE(P_REPKG_REQ_DT) THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 300);
        END IF;
        IF v_req.strg_direction_cd = c_transhipment THEN
            RETURN c_msg_transhipment;
        END IF;
        RETURN NULL;
    END STRG_REQ_NBR_VALIDATION;

    PROCEDURE PRE_INSERT (P_PAGE_PK          IN     VARCHAR2,
                          P_PORT_CD          IN     NUMBER,
                          P_REPKG_REQ_DT     IN     VARCHAR2,
                          P_CURR_PORT_CD     IN     NUMBER,
                          SSO_APP_USER       IN     VARCHAR2,
                          P_GLOBAL_V_WS_ID   IN     VARCHAR2,
                          P_REPKG_REQ_NBR       OUT NUMBER)
    IS
        v_year_dt DATE;
        v_error   VARCHAR2(1000);
        v_req     ba_repkg_reqs%ROWTYPE;
    BEGIN
        IF P_PAGE_PK IS NOT NULL THEN                       -- page 0 CREATE is shown only without an open record
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_record_open);
        END IF;
        v_year_dt := revenue.get_fiscal_year_start(FORMS_APX.CUR_HIJ_DATE, v_error);   -- TODO: MISSING SOURCE REVENUE (DB package)
        IF v_year_dt IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(NVL(v_error, c_msg_fiscal_year));
        END IF;
        -- the number of the user's port (:PARAMETER.P_CURR_PORT_CD) in the fiscal year (SEA_BA_REPKG_REQ commented out)
        SELECT NVL(MAX(reprq.repkg_req_nbr), 0) + 1 INTO PRE_INSERT.P_REPKG_REQ_NBR FROM ba_repkg_reqs reprq
         WHERE reprq.port_cd = PRE_INSERT.P_CURR_PORT_CD
           AND TO_CHAR(reprq.repkg_req_dt, 'YYYY-MM-MI') >= TO_CHAR(v_year_dt, 'YYYY-MM-MI');
        v_req.port_cd := P_PORT_CD;
        v_req.repkg_req_nbr := P_REPKG_REQ_NBR;
        v_req.repkg_req_dt := FORMS_APX.HIJRI_TEXT_TO_DATE(P_REPKG_REQ_DT);
        add_activity(1, request_key(v_req), P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
    END PRE_INSERT;

    PROCEDURE PRE_UPDATE (P_PAGE_PK          IN VARCHAR2,
                          P_CURR_PORT_CD     IN NUMBER,
                          SSO_APP_USER       IN VARCHAR2,
                          P_GLOBAL_V_WS_ID   IN VARCHAR2)
    IS
        v_req ba_repkg_reqs%ROWTYPE := open_request(P_PAGE_PK);
    BEGIN
        add_activity(2, request_key(v_req), P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
    END PRE_UPDATE;

    PROCEDURE PRE_DELETE (P_PAGE_PK          IN VARCHAR2,
                          P_CURR_PORT_CD     IN NUMBER,
                          SSO_APP_USER       IN VARCHAR2,
                          P_GLOBAL_V_WS_ID   IN VARCHAR2)
    IS
        v_req ba_repkg_reqs%ROWTYPE := open_request(P_PAGE_PK);
        v_cnt NUMBER;
    BEGIN
        -- WHEN-NEW-RECORD-INSTANCE: BA_OUT_ITEMS of the items of the request -> MAKE_BLOCK_FULL_OPERATION (no delete)
        SELECT COUNT(*) INTO v_cnt FROM ba_out_items oti, ba_strg_req_items sri
         WHERE oti.port_cd = sri.port_cd AND oti.strg_req_nbr = sri.strg_req_nbr AND oti.strg_req_dt = sri.strg_req_dt
           AND oti.strd_item_seq = sri.strd_item_seq
           AND sri.port_cd = v_req.port_cd AND sri.repkg_req_nbr = v_req.repkg_req_nbr
           AND sri.repkg_req_dt = v_req.repkg_req_dt AND ROWNUM = 1;
        IF v_cnt > 0 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_delete_right);
        END IF;
        -- CGRI$CHK_BA_REPKG_REQS (SRI_REPRQ_FK)
        SELECT COUNT(*) INTO v_cnt FROM ba_strg_req_items sri
         WHERE sri.port_cd = v_req.port_cd AND sri.repkg_req_nbr = v_req.repkg_req_nbr
           AND sri.repkg_req_dt = v_req.repkg_req_dt AND ROWNUM = 1;
        refuse_if_children(v_cnt, 'BA_REPKG_REQS', 'BA_STRG_REQ_ITEMS');
        add_activity(3, request_key(v_req), P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
    END PRE_DELETE;

    FUNCTION REQUEST_PAGE_PK (P_PORT_CD       IN NUMBER,
                              P_REPKG_REQ_NBR IN NUMBER,
                              P_REPKG_REQ_DT  IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_rowid VARCHAR2(30);
        v_dt    DATE := FORMS_APX.HIJRI_TEXT_TO_DATE(P_REPKG_REQ_DT);
    BEGIN
        SELECT MAX(ROWIDTOCHAR(reprq.ROWID)) INTO v_rowid FROM ba_repkg_reqs reprq
         WHERE reprq.port_cd = REQUEST_PAGE_PK.P_PORT_CD AND reprq.repkg_req_nbr = REQUEST_PAGE_PK.P_REPKG_REQ_NBR
           AND reprq.repkg_req_dt = v_dt;
        RETURN v_rowid;
    END REQUEST_PAGE_PK;

    -- =========================================================================
    -- BLOCK BA_STRG_REQ_ITEM2
    -- =========================================================================
    FUNCTION BA_STRG_REQ_ITEM2_PRE_QUERY (P_PAGE_PK       IN VARCHAR2,
                                          P_STRD_ITEM_SEQ IN NUMBER)
       RETURN VARCHAR2
    IS
        v_req   ba_repkg_reqs%ROWTYPE := request_row(P_PAGE_PK);
        v_rowid VARCHAR2(30);
    BEGIN
        IF v_req.repkg_req_nbr IS NULL THEN
            RETURN NULL;
        END IF;
        IF P_STRD_ITEM_SEQ IS NOT NULL THEN
            -- the item chosen in STRD_ITEM_SEQ (PRE-QUERY with :GLOBAL.STRD_ITEM_SEQ): free or of this request
            SELECT MAX(ROWIDTOCHAR(sri.ROWID)) INTO v_rowid FROM ba_strg_req_items sri
             WHERE sri.port_cd = v_req.port_cd AND sri.strg_req_nbr = v_req.strg_req_nbr
               AND sri.strg_req_dt = v_req.strg_req_dt AND sri.strd_item_seq = BA_STRG_REQ_ITEM2_PRE_QUERY.P_STRD_ITEM_SEQ
               AND (sri.repkg_req_nbr IS NULL
                    OR (sri.repkg_req_nbr = v_req.repkg_req_nbr AND sri.repkg_req_dt = v_req.repkg_req_dt));
            IF v_rowid IS NOT NULL THEN
                RETURN v_rowid;
            END IF;
        END IF;
        -- relation of the block: the first item attached to the request
        SELECT MAX(ROWIDTOCHAR(x.rid)) KEEP (DENSE_RANK FIRST ORDER BY x.strd_item_seq)
          INTO v_rowid
          FROM (SELECT sri.ROWID rid, sri.strd_item_seq FROM ba_strg_req_items sri
                 WHERE sri.port_cd = v_req.port_cd AND sri.repkg_req_nbr = v_req.repkg_req_nbr
                   AND sri.repkg_req_dt = v_req.repkg_req_dt) x;
        RETURN v_rowid;
    END BA_STRG_REQ_ITEM2_PRE_QUERY;

    PROCEDURE BA_STRG_REQ_ITEM2_POST_QUERY (P_PKG_TYPE_CD      IN     NUMBER,
                                            P_PT_PKG_TYPE_DESC    OUT VARCHAR2)
    IS
    BEGIN
        SELECT MAX(pt.pkg_type_desc) INTO BA_STRG_REQ_ITEM2_POST_QUERY.P_PT_PKG_TYPE_DESC FROM pkg_types pt
         WHERE pt.pkg_type_cd = BA_STRG_REQ_ITEM2_POST_QUERY.P_PKG_TYPE_CD;
    END BA_STRG_REQ_ITEM2_POST_QUERY;

    FUNCTION STRD_ITEM_SEQ_VALIDATION (P_PAGE_PK       IN VARCHAR2,
                                       P_STRD_ITEM_SEQ IN NUMBER)
       RETURN VARCHAR2
    IS
        v_req  ba_repkg_reqs%ROWTYPE := request_row(P_PAGE_PK);
        v_item ba_strg_req_items%ROWTYPE;
    BEGIN
        IF P_STRD_ITEM_SEQ IS NULL OR v_req.repkg_req_nbr IS NULL THEN
            RETURN NULL;
        END IF;
        v_item := storage_item(v_req, P_STRD_ITEM_SEQ);
        IF v_item.strd_item_seq IS NULL THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 345);
        END IF;
        IF v_item.repkg_req_nbr IS NOT NULL
           AND (v_item.repkg_req_nbr <> v_req.repkg_req_nbr OR v_item.repkg_req_dt <> v_req.repkg_req_dt) THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 340);         -- POST-QUERY: item of another repackaging request
        END IF;
        RETURN NULL;
    END STRD_ITEM_SEQ_VALIDATION;

    PROCEDURE BA_STRG_REQ_ITEM2_SAVE_ROW (P_PAGE_PK     IN VARCHAR2,
                                          P_ITEM_ROW_ID IN VARCHAR2)
    IS
        v_req  ba_repkg_reqs%ROWTYPE := request_row(P_PAGE_PK);
        v_item ba_strg_req_items%ROWTYPE := item_row(P_ITEM_ROW_ID);
    BEGIN
        IF v_req.repkg_req_nbr IS NULL OR v_item.strd_item_seq IS NULL THEN
            RETURN;
        END IF;
        IF v_item.repkg_req_nbr IS NOT NULL
           AND (v_item.repkg_req_nbr <> v_req.repkg_req_nbr OR v_item.repkg_req_dt <> v_req.repkg_req_dt) THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 340);
        END IF;
        IF item_results(v_item) > 0 THEN
            -- POST-QUERY / master POST-INSERT: REPKG_REQ_NBR / DT := the request's
            UPDATE ba_strg_req_items sri
               SET sri.repkg_req_nbr = v_req.repkg_req_nbr, sri.repkg_req_dt = v_req.repkg_req_dt
             WHERE sri.ROWID = CHARTOROWID(BA_STRG_REQ_ITEM2_SAVE_ROW.P_ITEM_ROW_ID)
               AND (sri.repkg_req_nbr IS NULL OR sri.repkg_req_nbr <> v_req.repkg_req_nbr
                    OR sri.repkg_req_dt <> v_req.repkg_req_dt);
        ELSE
            -- PRE-UPDATE (RPKG_QTY NULL) / results KEY-DELREC: an item without results is detached
            UPDATE ba_strg_req_items sri SET sri.repkg_req_nbr = NULL, sri.repkg_req_dt = NULL
             WHERE sri.ROWID = CHARTOROWID(BA_STRG_REQ_ITEM2_SAVE_ROW.P_ITEM_ROW_ID) AND sri.repkg_req_nbr IS NOT NULL;
        END IF;
    END BA_STRG_REQ_ITEM2_SAVE_ROW;

    -- =========================================================================
    -- BLOCK BA_RPKG_RSLTD_ITEMS
    -- =========================================================================
    FUNCTION BA_RPKG_RSLTD_ITEMS_READ_ONLY (P_PAGE_PK     IN VARCHAR2,
                                            P_ITEM_ROW_ID IN VARCHAR2,
                                            P_JOB_ID      IN NUMBER,
                                            P_USER_TYPE   IN NUMBER,
                                            ROW_ID        IN VARCHAR2)
       RETURN BOOLEAN
    IS
        v_req  ba_repkg_reqs%ROWTYPE := request_row(P_PAGE_PK);
        v_item ba_strg_req_items%ROWTYPE := item_row(P_ITEM_ROW_ID);
        v_rri  ba_rpkg_rsltd_items%ROWTYPE;
        v_loc  NUMBER;
        v_edi  NUMBER;
    BEGIN
        IF v_req.repkg_req_nbr IS NULL OR v_item.strd_item_seq IS NULL
           OR NOT request_editable(v_req, P_JOB_ID, P_USER_TYPE) THEN
            RETURN TRUE;                                      -- :GLOBAL.RSLTD_QUERY_ONLY = 'Y'
        END IF;
        IF out_items(v_item, NULL) > 0 THEN
            RETURN TRUE;                                      -- WHEN-NEW-BLOCK-INSTANCE 18-7
        END IF;
        bl_status(v_item, v_loc, v_edi);
        IF v_loc IN (3, 5) OR v_edi = 4 THEN
            RETURN TRUE;                                      -- transhipment BL / EDI_STA_CD 4 query only
        END IF;
        IF ROW_ID IS NOT NULL THEN
            v_rri := result_row(ROW_ID);
            IF out_items(v_item, v_rri.rsltd_item_seq) > 0 THEN
                RETURN TRUE;                                  -- result with exit items: no update / delete
            END IF;
        END IF;
        RETURN FALSE;
    END BA_RPKG_RSLTD_ITEMS_READ_ONLY;

    FUNCTION RPKG_QTY_VALIDATION (P_ITEM_ROW_ID IN VARCHAR2,
                                  ROW_ID        IN VARCHAR2,
                                  RPKG_QTY      IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_item ba_strg_req_items%ROWTYPE := item_row(P_ITEM_ROW_ID);
        v_old  NUMBER := NVL(result_row(ROW_ID).rpkg_qty, 0);
        v_qty  NUMBER := TO_NUMBER(RPKG_QTY);
    BEGIN
        IF v_qty IS NULL THEN
            RETURN NULL;
        END IF;
        IF v_qty <= 0 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 315);
        END IF;
        IF v_qty - v_old > NVL(v_item.pkgs_qty_balc, 0) THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 320);
        END IF;
        RETURN NULL;
    EXCEPTION
        WHEN VALUE_ERROR THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 315);
    END RPKG_QTY_VALIDATION;

    PROCEDURE RPKG_QTY_WHEN_VALIDATE_ITEM (P_ITEM_ROW_ID IN     VARCHAR2,
                                           ROW_ID        IN     VARCHAR2,
                                           RPKG_QTY      IN     NUMBER,
                                           RPKG_WGT      IN OUT NUMBER)
    IS
        v_item ba_strg_req_items%ROWTYPE := item_row(P_ITEM_ROW_ID);
        v_rri  ba_rpkg_rsltd_items%ROWTYPE := result_row(ROW_ID);
    BEGIN
        FORMS_APX.CHECK_ERROR(RPKG_QTY_VALIDATION(P_ITEM_ROW_ID, ROW_ID, TO_CHAR(RPKG_QTY)));
        IF RPKG_QTY - NVL(v_rri.rpkg_qty, 0) = v_item.pkgs_qty_balc THEN
            RPKG_WGT := NVL(v_rri.rpkg_wgt, 0) + v_item.pkgs_wgt_balc;   -- the whole balance: its whole weight
        END IF;
    END RPKG_QTY_WHEN_VALIDATE_ITEM;

    FUNCTION PKG_TYPE_CD_VALIDATION (PKG_TYPE_CD IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_cnt NUMBER;
    BEGIN
        IF PKG_TYPE_CD IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(*) INTO v_cnt FROM pkg_types pt
         WHERE pt.pkg_type_cd = TO_NUMBER(PKG_TYPE_CD_VALIDATION.PKG_TYPE_CD) AND pt.pkg_type_status = 1;
        IF v_cnt < 1 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 325);
        END IF;
        RETURN NULL;
    EXCEPTION
        WHEN VALUE_ERROR OR INVALID_NUMBER THEN
            RETURN c_msg_code_invalid;
    END PKG_TYPE_CD_VALIDATION;

    FUNCTION RPKG_WGT_VALIDATION (P_ITEM_ROW_ID IN VARCHAR2,
                                  ROW_ID        IN VARCHAR2,
                                  RPKG_QTY      IN VARCHAR2,
                                  RPKG_WGT      IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_item ba_strg_req_items%ROWTYPE := item_row(P_ITEM_ROW_ID);
        v_rri  ba_rpkg_rsltd_items%ROWTYPE := result_row(ROW_ID);
        v_qty  NUMBER := TO_NUMBER(RPKG_QTY);
        v_wgt  NUMBER := TO_NUMBER(RPKG_WGT);
    BEGIN
        IF v_wgt IS NULL THEN
            RETURN NULL;
        END IF;
        IF v_wgt <= 0 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 330);
        END IF;
        IF v_wgt - NVL(v_rri.rpkg_wgt, 0) > NVL(v_item.pkgs_wgt_balc, 0) THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 335);
        END IF;
        IF v_qty - NVL(v_rri.rpkg_qty, 0) = v_item.pkgs_qty_balc
           AND v_wgt - NVL(v_rri.rpkg_wgt, 0) <> v_item.pkgs_wgt_balc THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 6);
        END IF;
        RETURN NULL;
    EXCEPTION
        WHEN VALUE_ERROR THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 330);
    END RPKG_WGT_VALIDATION;

    PROCEDURE BA_RPKG_RSLTD_ITEMS_SAVE_ROW (APEX$ROW_STATUS IN VARCHAR2,
                                            ROW_ID          IN VARCHAR2,
                                            P_PAGE_PK       IN VARCHAR2,
                                            P_ITEM_ROW_ID   IN VARCHAR2,
                                            P_JOB_ID        IN NUMBER,
                                            P_USER_TYPE     IN NUMBER,
                                            RSLTD_ITEM_DESC IN VARCHAR2,
                                            RPKG_QTY        IN NUMBER,
                                            RSLTD_QTY       IN NUMBER,
                                            PKG_TYPE_CD     IN NUMBER,
                                            RPKG_WGT        IN NUMBER,
                                            RSLTD_WGT       IN NUMBER)
    IS
        v_req   ba_repkg_reqs%ROWTYPE := open_request(P_PAGE_PK);
        v_item  ba_strg_req_items%ROWTYPE := page_item(v_req, P_ITEM_ROW_ID);
        v_rri   ba_rpkg_rsltd_items%ROWTYPE := result_row(ROW_ID);
        v_row   VARCHAR2(30) := ROW_ID;
        v_desc  VARCHAR2(4000) := RSLTD_ITEM_DESC;
        v_qty   NUMBER := RPKG_QTY;
        v_rqty  NUMBER := RSLTD_QTY;
        v_type  NUMBER := PKG_TYPE_CD;
        v_wgt   NUMBER := RPKG_WGT;
        v_rwgt  NUMBER := RSLTD_WGT;
        v_seq   NUMBER;
        v_dqty  NUMBER;
        v_dwgt  NUMBER;
    BEGIN
        IF BA_RPKG_RSLTD_ITEMS_READ_ONLY(P_PAGE_PK, P_ITEM_ROW_ID, P_JOB_ID, P_USER_TYPE,
                                         CASE WHEN APEX$ROW_STATUS = 'C' THEN NULL ELSE v_row END) THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(CASE APEX$ROW_STATUS WHEN 'C' THEN c_msg_insert_right
                                                                 WHEN 'U' THEN c_msg_update_right
                                                                 ELSE c_msg_delete_right END);
        END IF;
        -- balance checks again at save time: the rows saved before this one moved the balances
        IF APEX$ROW_STATUS IN ('C', 'U') THEN
            FORMS_APX.CHECK_ERROR(RPKG_QTY_VALIDATION(P_ITEM_ROW_ID, CASE WHEN APEX$ROW_STATUS = 'U' THEN v_row END,
                                                      TO_CHAR(v_qty)));
            FORMS_APX.CHECK_ERROR(RPKG_WGT_VALIDATION(P_ITEM_ROW_ID, CASE WHEN APEX$ROW_STATUS = 'U' THEN v_row END,
                                                      TO_CHAR(v_qty), TO_CHAR(v_wgt)));
        END IF;
        IF APEX$ROW_STATUS = 'C' THEN
            -- PRE-INSERT: RSLTD_ITEM_SEQ := MAX + 1 (1 for the first), balances of the result := its quantity / weight
            SELECT NVL(MAX(rri.rsltd_item_seq), 0) + 1 INTO v_seq FROM ba_rpkg_rsltd_items rri
             WHERE rri.port_cd = v_item.port_cd AND rri.strg_req_nbr = v_item.strg_req_nbr
               AND rri.strg_req_dt = v_item.strg_req_dt AND rri.strd_item_seq = v_item.strd_item_seq;
            INSERT INTO ba_rpkg_rsltd_items (port_cd, strg_req_nbr, strg_req_dt, strd_item_seq, rsltd_item_seq,
                                             rsltd_item_desc, rpkg_qty, rsltd_qty, pkg_type_cd, rpkg_wgt, rsltd_wgt,
                                             rsltd_qty_balc, rsltd_wgt_balc)
            VALUES (v_item.port_cd, v_item.strg_req_nbr, v_item.strg_req_dt, v_item.strd_item_seq, v_seq,
                    v_desc, v_qty, v_rqty, v_type, v_wgt, v_rwgt, v_rqty, v_rwgt);
            v_dqty := v_qty;
            v_dwgt := v_wgt;
        ELSIF APEX$ROW_STATUS = 'U' THEN
            UPDATE ba_rpkg_rsltd_items rri
               SET rri.rsltd_item_desc = v_desc, rri.rpkg_qty = v_qty, rri.rsltd_qty = v_rqty, rri.pkg_type_cd = v_type,
                   rri.rpkg_wgt = v_wgt, rri.rsltd_wgt = v_rwgt
             WHERE rri.ROWID = CHARTOROWID(v_row);
            -- SUGGESTION: Forms leaves RSLTD_QTY_BALC / RSLTD_WGT_BALC unchanged on update (set only by PRE-INSERT)
            v_dqty := v_qty - NVL(v_rri.rpkg_qty, 0);
            v_dwgt := v_wgt - NVL(v_rri.rpkg_wgt, 0);
        ELSIF APEX$ROW_STATUS = 'D' THEN
            -- CGRI$CHK_BA_RPKG_RSLTD_ITEMS (OTI_RRI_FK)
            refuse_if_children(out_items(v_item, v_rri.rsltd_item_seq), 'BA_RPKG_RSLTD_ITEMS', 'BA_OUT_ITEMS');
            DELETE FROM ba_rpkg_rsltd_items rri WHERE rri.ROWID = CHARTOROWID(v_row);
            v_dqty := -NVL(v_rri.rpkg_qty, 0);               -- WHEN-REMOVE-RECORD: the balances back
            v_dwgt := -NVL(v_rri.rpkg_wgt, 0);
        END IF;
        -- WHEN-VALIDATE-RECORD / WHEN-REMOVE-RECORD: the storage item balances move with the repackaged values
        UPDATE ba_strg_req_items sri
           SET sri.pkgs_qty_balc = sri.pkgs_qty_balc - NVL(v_dqty, 0),
               sri.pkgs_wgt_balc = sri.pkgs_wgt_balc - NVL(v_dwgt, 0)
         WHERE sri.ROWID = CHARTOROWID(BA_RPKG_RSLTD_ITEMS_SAVE_ROW.P_ITEM_ROW_ID);
    END BA_RPKG_RSLTD_ITEMS_SAVE_ROW;

    -- =========================================================================
    -- FUNCTIONS (side menu)
    -- =========================================================================
    FUNCTION ADJ_FUNS (P_PAGE_PK IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        RETURN allowed_functions(request_row(P_PAGE_PK));
    END ADJ_FUNS;

    PROCEDURE CHECK_FUNCTION (FUNCTION_CODE   IN     VARCHAR2,
                              P_PAGE_PK       IN     VARCHAR2,
                              P_STRD_ITEM_SEQ IN     NUMBER,
                              P_CONFIRM_TEXT     OUT VARCHAR2)
    IS
        v_code VARCHAR2(50) := UPPER(TRIM(FUNCTION_CODE));
        v_req  ba_repkg_reqs%ROWTYPE := request_row(P_PAGE_PK);
        v_nbr  NUMBER;
    BEGIN
        IF NOT in_list(allowed_functions(v_req), v_code) THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_fun_disabled);
        END IF;
        IF v_code IN ('DEL_ALL', 'TRNFR2REVIEW') AND P_STRD_ITEM_SEQ IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_item);      -- :BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ of the current item
        END IF;
        -- STR.DISPARBMSG(18, n, 'CONFIRM') of PU EXEC_FUNS (ALERT_BUTTON2 -> nothing)
        v_nbr := CASE v_code WHEN 'TRNFR2REVIEW' THEN 101 WHEN 'REJECT_REQ' THEN 102 WHEN 'ACCEPT_REQ' THEN 103
                             WHEN 'CRRCT_REQ' THEN 215 END;
        IF v_nbr IS NOT NULL THEN
            P_CONFIRM_TEXT := FORMS_APX.ARABIC_MESSAGE(18, v_nbr);
        END IF;
        IF v_code = 'ACCEPT_REQ' AND balance_items(v_req) > 0 THEN
            -- PU ACCEPT_REQ: the second confirm 18-270 (the left balances become results) - one dialog in APEX
            P_CONFIRM_TEXT := P_CONFIRM_TEXT || CHR(10) || FORMS_APX.ARABIC_MESSAGE(18, 270);
        END IF;
    END CHECK_FUNCTION;

    PROCEDURE CALL_FUNCTION (FUNCTION_CODE   IN     VARCHAR2,
                             P_PAGE_PK       IN     VARCHAR2,
                             P_STRD_ITEM_SEQ IN     NUMBER,
                             P_MODULE_ID     IN     NUMBER,
                             P_CURR_PORT_CD  IN     NUMBER,
                             APP_ID          IN     NUMBER,
                             P_CALL_URL         OUT VARCHAR2,
                             P_CALL_TARGET      OUT VARCHAR2)
    IS
        v_code    VARCHAR2(50) := UPPER(TRIM(FUNCTION_CODE));
        v_req     ba_repkg_reqs%ROWTYPE := request_row(P_PAGE_PK);
        v_confirm VARCHAR2(4000);
        v_obj     NUMBER;
        v_file    VARCHAR2(200);
        v_name    sc_system_objects.sys_aname%TYPE;
        v_seq     NUMBER;
        v_type    NUMBER;
        v_page    NUMBER;
    BEGIN
        CHECK_FUNCTION(v_code, P_PAGE_PK, P_STRD_ITEM_SEQ, v_confirm);
        P_CALL_TARGET := 'NONE';
        IF v_code IN ('TRNFR2REVIEW', 'REJECT_REQ', 'ACCEPT_REQ', 'CRRCT_REQ', 'DEL_ALL') THEN
            P_CALL_TARGET := 'SUBMIT';                          -- EXEC_FUNS on submit (request EXECUTE_FUNCTION)
        ELSIF v_code IN ('OPEN_IN_ITEMS', 'OPEN_OUT_ITEMS', 'PRINT_REQ') THEN
            called_module(v_code, P_MODULE_ID, v_obj, v_file, v_name, v_seq, v_type);
            IF v_type = 6 THEN
                -- TODO: MISSING SOURCE the report of PRINT_REQ is not converted yet: <REPORT>_ARD expected
                P_CALL_URL := ard_link(v_file, apex_t_varchar2(TO_CHAR(v_req.port_cd), TO_CHAR(v_req.repkg_req_nbr),
                                                               TO_CHAR(v_req.repkg_req_dt, 'MI-MM-RRRR'),
                                                               TO_CHAR(P_CURR_PORT_CD), v_name, '0-' || v_seq));
                P_CALL_TARGET := '_blank';
            ELSE
                SELECT MIN(ap.page_id) INTO v_page FROM apex_application_pages ap
                 WHERE ap.application_id = CALL_FUNCTION.APP_ID AND ap.page_name = v_file;
                IF v_page IS NULL THEN
                    FORMS_APX.FORM_TRIGGER_FAILURE('الشاشة «' || v_name || '»' || c_msg_not_converted);
                END IF;
                -- EXEC_FUNS: P_PORT_CD, P_REQ_NBR = STRG_REQ_NBR, P_REQ_DT = STRG_REQ_DT of the storage request
                P_CALL_URL := page_url(APP_ID, v_page,
                                       apex_t_varchar2('MODULE_ID', 'P_PORT_CD', 'P_REQ_NBR', 'P_REQ_DT'),
                                       apex_t_varchar2(TO_CHAR(v_obj), TO_CHAR(v_req.port_cd),
                                                       TO_CHAR(v_req.strg_req_nbr), FORMS_APX.HIJRI_TEXT(v_req.strg_req_dt)));
                P_CALL_TARGET := 'REDIRECT';
            END IF;
        ELSE
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_unknown_fun);  -- TMPLT EXECUTE_FUNCTION: code not found
        END IF;
    END CALL_FUNCTION;

    PROCEDURE EXEC_FUNS (FUNCTION_CODE    IN     VARCHAR2,
                         P_PAGE_PK        IN     VARCHAR2,
                         P_STRD_ITEM_SEQ  IN     NUMBER,
                         P_CURR_PORT_CD   IN     NUMBER,
                         SSO_APP_USER     IN     VARCHAR2,
                         P_GLOBAL_V_WS_ID IN     VARCHAR2,
                         P_MESSAGE           OUT VARCHAR2)
    IS
        v_code    VARCHAR2(50) := UPPER(TRIM(FUNCTION_CODE));
        v_req     ba_repkg_reqs%ROWTYPE := open_request(P_PAGE_PK);
        v_item    ba_strg_req_items%ROWTYPE;
        v_confirm VARCHAR2(4000);
        v_qty     NUMBER;
        v_wgt     NUMBER;
        v_seq     NUMBER;
        PROCEDURE set_status (p_status IN NUMBER, p_activity IN NUMBER) IS
        BEGIN
            -- :BA_REPKG_REQS.REQ_STA_CD := p_status + ACTIVITY 18-10-p_activity + DO_KEY('COMMIT_FORM')
            -- (PRE-UPDATE adds no activity: :GLOBAL.FROM_EXEC_FUNS = 1)
            add_activity(p_activity, request_key(v_req), P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
            UPDATE ba_repkg_reqs reprq SET reprq.req_sta_cd = p_status
             WHERE reprq.ROWID = CHARTOROWID(FORMS_APX.ROWID_FROM_URL(EXEC_FUNS.P_PAGE_PK));
        END set_status;
    BEGIN
        CHECK_FUNCTION(v_code, P_PAGE_PK, P_STRD_ITEM_SEQ, v_confirm);   -- the confirm was answered on the page
        P_MESSAGE := c_msg_saved;
        IF P_STRD_ITEM_SEQ IS NOT NULL THEN
            v_item := storage_item(v_req, P_STRD_ITEM_SEQ);
        END IF;
        IF v_code = 'DEL_ALL' THEN
            -- PU DEL_ALL_ITEMS_PROC: no result with exit items (18-280); results deleted, their quantity / weight back
            -- to the item, the item detached
            IF out_items(v_item, -1) > 0 THEN
                FORMS_APX.DISPLAY_ARABIC_ERROR(18, 280);
            END IF;
            SELECT SUM(rri.rpkg_qty), SUM(rri.rpkg_wgt) INTO v_qty, v_wgt FROM ba_rpkg_rsltd_items rri
             WHERE rri.port_cd = v_item.port_cd AND rri.strg_req_nbr = v_item.strg_req_nbr
               AND rri.strg_req_dt = v_item.strg_req_dt AND rri.strd_item_seq = v_item.strd_item_seq;
            DELETE FROM ba_rpkg_rsltd_items rri
             WHERE rri.port_cd = v_item.port_cd AND rri.strg_req_nbr = v_item.strg_req_nbr
               AND rri.strg_req_dt = v_item.strg_req_dt AND rri.strd_item_seq = v_item.strd_item_seq;
            -- SUGGESTION: Forms adds SUM() without NVL: an item without results gets NULL balances (kept as NVL 0 here)
            UPDATE ba_strg_req_items sri
               SET sri.pkgs_qty_balc = sri.pkgs_qty_balc + NVL(v_qty, 0), sri.pkgs_wgt_balc = sri.pkgs_wgt_balc + NVL(v_wgt, 0),
                   sri.repkg_req_nbr = NULL, sri.repkg_req_dt = NULL
             WHERE sri.port_cd = v_item.port_cd AND sri.strg_req_nbr = v_item.strg_req_nbr
               AND sri.strg_req_dt = v_item.strg_req_dt AND sri.strd_item_seq = v_item.strd_item_seq;
        ELSIF v_code = 'TRNFR2REVIEW' THEN
            IF item_results(v_item) = 0 THEN
                FORMS_APX.DISPLAY_ARABIC_ERROR(18, 265);          -- no result of the current item
            END IF;
            set_status(2, 4);
        ELSIF v_code = 'REJECT_REQ' THEN
            set_status(3, 5);
        ELSIF v_code = 'ACCEPT_REQ' THEN
            -- PU ACCEPT_REQ: every attached item with results that keeps a balance gets one more result = the balance
            FOR r IN (SELECT DISTINCT sri.ROWID rid, sri.port_cd, sri.strg_req_nbr, sri.strg_req_dt, sri.strd_item_seq,
                             sri.pkg_type_cd, sri.gds_desc, sri.pkgs_qty_balc, sri.pkgs_wgt_balc
                        FROM ba_strg_req_items sri, ba_rpkg_rsltd_items rri
                       WHERE sri.port_cd = rri.port_cd AND sri.strg_req_nbr = rri.strg_req_nbr
                         AND sri.strg_req_dt = rri.strg_req_dt AND sri.strd_item_seq = rri.strd_item_seq
                         AND sri.port_cd = v_req.port_cd AND sri.repkg_req_nbr = v_req.repkg_req_nbr
                         AND sri.repkg_req_dt = v_req.repkg_req_dt
                         AND (sri.pkgs_qty_balc > 0 OR sri.pkgs_wgt_balc > 0)) LOOP
                SELECT MAX(rri.rsltd_item_seq) + 1 INTO v_seq FROM ba_rpkg_rsltd_items rri
                 WHERE rri.port_cd = r.port_cd AND rri.strd_item_seq = r.strd_item_seq
                   AND rri.strg_req_nbr = r.strg_req_nbr AND rri.strg_req_dt = r.strg_req_dt;
                INSERT INTO ba_rpkg_rsltd_items (port_cd, strg_req_nbr, strg_req_dt, strd_item_seq, rsltd_item_seq,
                                                 pkg_type_cd, rsltd_item_desc, rsltd_qty, rsltd_qty_balc, rsltd_wgt,
                                                 rsltd_wgt_balc, rpkg_rmrks, rpkg_qty, rpkg_wgt)
                VALUES (r.port_cd, r.strg_req_nbr, r.strg_req_dt, r.strd_item_seq, v_seq, r.pkg_type_cd, r.gds_desc,
                        r.pkgs_qty_balc, r.pkgs_qty_balc, r.pkgs_wgt_balc, r.pkgs_wgt_balc, NULL,
                        r.pkgs_qty_balc, r.pkgs_wgt_balc);
                UPDATE ba_strg_req_items sri SET sri.pkgs_qty_balc = 0, sri.pkgs_wgt_balc = 0 WHERE sri.ROWID = r.rid;
            END LOOP;
            set_status(4, 7);
        ELSIF v_code = 'CRRCT_REQ' THEN
            set_status(2, 8);
        ELSE
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_unknown_fun);
        END IF;
    END EXEC_FUNS;

    -- =========================================================================
    -- PACKAGE VERSION   (SELECT SPSS4200.PKG_VERSION FROM dual;)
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
    -- -- APEX-DA: BA_REPKG_REQS.REPKG_REQ_NBR.WHEN-VALIDATE-ITEM + REPKG_REQ_DT.WHEN-NEW-ITEM-INSTANCE -> DA
    --    "REPKG_REQ_NBR WHEN-VALIDATE-ITEM" (new record only): FOS REPKG_REQ_NBR_VALIDATE_ITEM; Y -> Submit EXECUTE_QUERY,
    --    M -> search dialog 420001. REPKG_REQ_NBR.KEY-LISTVAL / REPKG_LOV_BUT (LOV form LOV_BA_REPKG_REQS) = page 0 SEARCH.
    -- -- APEX-DA: STRG_REQ_NBR.KEY-LISTVAL / STRG_LOV_BUT (LOV form LOV_BA_STRG_REQS, P_REQ_STA_CD 4) -> Popup LOV
    --    SPSS4200_STORAGE_REQUESTS with Additional Outputs STRG_REQ_DT / OWNER_NAME / GOODS_ORIGIN / STRG_DIRECTION.
    -- -- APEX-DA: STRD_ITEM_SEQ.KEY-LISTVAL / STRD_ITEM_LOV (LOV form LOV_BA_STRG_ITEMS) -> Popup LOV
    --    SPSS4200_STORAGE_ITEMS; WHEN-VALIDATE-ITEM + GDS_DESC.WHEN-NEW-ITEM-INSTANCE (EXECUTE_QUERY of the item) ->
    --    DA "STRD_ITEM_SEQ WHEN-VALIDATE-ITEM" (FOS check, then Submit ITEM_QUERY).
    -- -- APEX-DA: PU ENABLE_STRG_REQ / ENABLE_REPKG_REQ / MAKE_ITEMS_REQUIRED / POST-INSERT (keys not entrable on a
    --    queried record) -> Read Only conditions; SET_REPKG_ORDER_STATUS -> Read Only of REPKG_RMRKS and the grid.
    -- -- APEX-DA: BA_RPKG_RSLTD_ITEMS.WHEN-NEW-RECORD-INSTANCE (new row RSLTD_ITEM_DESC := GDS_DESC) -> column default
    --    from P4200_GDS_DESC. KEY-CLRBLK / KEY-CLRREC (balances re-read) -> grid Reset / page reload.
    -- -- APEX-DA: hidden buttons PRESENT_TO_CUSTOMS / REJECT / ACCEPT / CORRECT / CANCEL_ALL_RSLTD_ITEMS (Visible =
    --    false; PU SHOW_BUTTONS not called) -> not generated: the side-menu functions do the same.
END SPSS4200;
/
SHOW ERRORS
