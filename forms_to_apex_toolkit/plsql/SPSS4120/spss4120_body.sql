-- =============================================================================
-- Package body: SPSS4120   (matches spss4120_spec.sql - f345 standard)
-- Source form : SPSS4120.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 002
-- Author      : Claude Code     Created: 2026-12-02
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK (the page commits),
--        parameters named after their binds without I_ / IO_ / O_; page items P<page>_X -> P_X;
--        inside SQL every parameter is qualified with its member name; identifiers <= 30 bytes; no BOOLEAN in SQL.
-- Layout: CONSTANTS -> PRIVATE HELPERS -> f345 HELPERS -> BLOCK BA_STRG_REQS -> BLOCK BA_OWNERSHIPS
--         -> BLOCK EXT_TRNFR_SHPMTS -> FUNCTIONS -> VERSION -> UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only).
-- Status: NOT COMPILED.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS4120
AS
    -- ACTIVITY.ADD_ACTIVITY(18, 8, <type>, <key>): system object 18, subject 8 = storage request
    -- types: 1 insert, 2 update, 3 delete, 4 change of owner, 5 to review, 6 reject, 7 accept, 8 correct
    c_activity_object  CONSTANT NUMBER := 18;
    c_subject_request  CONSTANT NUMBER := 8;
    -- the Forms PKEY dates use the session format of FORM.PRE-FORM (NLS_DATE_FORMAT 'YYYY/MM/DD HH24:MI:SS')
    c_key_date_format  CONSTANT VARCHAR2(30) := 'YYYY/MM/DD HH24:MI:SS';
    c_saudi_ctry_cd    CONSTANT NUMBER := 100;     -- INIT_OWNER_REC / NTLY_CTRY_CD.WHEN-VALIDATE-ITEM
    c_origin_transfer  CONSTANT NUMBER := 3;       -- GOODS_ORIGIN_CD 3: from another customs (tab page 2)

    -- Forms texts (verbatim)
    c_msg_fiscal_year   CONSTANT VARCHAR2(200) := 'خطأ في احتساب بداية السنة المالية';
    c_msg_port_invalid  CONSTANT VARCHAR2(200) := 'رمز الجمرك غير صحيح';
    c_msg_bit_invalid   CONSTANT VARCHAR2(200) := 'رمز غير صحيح';
    c_msg_whse_invalid  CONSTANT VARCHAR2(200) := 'رمز مستودع غير صحيح';
    c_msg_srce_invalid  CONSTANT VARCHAR2(200) := 'رمز جمرك المصدر غير صحيح';
    c_msg_origin1_dir3  CONSTANT VARCHAR2(200) := 'غرض التخزين لا يجب أن يكون التصدير بينما جهة ورود البضاعة الساحة الجمركية';
    c_msg_origin2_dir1  CONSTANT VARCHAR2(200) := 'غرض التخزين لا يجب أن يكون ترسيم الاستيراد بينما جهة ورود البضاعة من داخل المملكة';
    c_msg_origin2_dir4  CONSTANT VARCHAR2(200) := 'غرض التخزين لا يجب أن يكون المسافنة بينما جهة ورود البضاعة من داخل المملكة';
    c_msg_origin2_dir5  CONSTANT VARCHAR2(200) := 'غرض التخزين لا يجب أن يكون دخول مؤقت بينما جهة ورود البضاعة من داخل المملكة';
    c_msg_transhipment  CONSTANT VARCHAR2(200) := 'يجب أن يكون الغرض من التخزين مسافنة لاشتمال طلب التخزين على بوالص مسافنة';
    c_msg_unknown_fun   CONSTANT VARCHAR2(200) := 'خطأ داخلي في أكواد الوظائف - إتصل بالمساندة الفنية';   -- EXECUTE_FUNCTION
    c_msg_module_unknown CONSTANT VARCHAR2(200) := 'الشاشة المطلوبة غير معرفة داخل نظام الأمن او انها غير فعالة';
    c_msg_delete_right  CONSTANT VARCHAR2(200) := 'ليس لديك صلاحية الحذف';      -- ON-ERROR FRM-40510 / Delete Allowed
    -- APEX-only texts (Forms: a silent FORM_TRIGGER_FAILURE, an unhandled ORA-01403, a disabled function, FRM messages
    -- or the commit message) - review at UAT
    c_msg_no_record     CONSTANT VARCHAR2(200) := 'لا يوجد طلب تخزين مفتوح، اختر الطلب أولاً';
    c_msg_record_open   CONSTANT VARCHAR2(200) := 'الطلب محفوظ بالفعل - استخدم مسح لإدخال طلب جديد';
    c_msg_owner_needed  CONSTANT VARCHAR2(200) := 'يجب إدخال اسم المالك والغرض من الإيداع في ملكية الطلب';   -- PRE-INSERT
    c_msg_bldg_invalid  CONSTANT VARCHAR2(200) := 'رمز المبنى غير صحيح';                                     -- ORA-01403
    c_msg_fun_disabled  CONSTANT VARCHAR2(200) := 'هذه الوظيفة غير متاحة للسجل الحالي';                      -- ADJ_FUNS
    c_msg_not_converted CONSTANT VARCHAR2(200) := ' غير محولة إلى APEX بعد';
    c_msg_ard_setting   CONSTANT VARCHAR2(200) := 'إعداد التقارير غير معرف: ';
    c_msg_saved         CONSTANT VARCHAR2(200) := 'تم الحفظ بنجاح';
    c_msg_enter_owner   CONSTANT VARCHAR2(200) := 'أدخل بيانات المالك الجديد في ملكية الطلب ثم اضغط حفظ';     -- CHANGE_OWNER

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================

    -- ACTIVITY.ADD_ACTIVITY(18, 8, p_type, p_key) of CIC_LIB.pld -> ACTIVITY_DB with the f345 items
    -- (as SPSS2400 add_activity). Failure: RAISE FORM_TRIGGER_FAILURE (APEX rolls back).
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
    FUNCTION request_row (p_page_pk IN VARCHAR2) RETURN ba_strg_reqs%ROWTYPE
    IS
        v_row ba_strg_reqs%ROWTYPE;
    BEGIN
        IF p_page_pk IS NOT NULL THEN
            SELECT bsr.* INTO v_row FROM ba_strg_reqs bsr WHERE bsr.ROWID = CHARTOROWID(FORMS_APX.ROWID_FROM_URL(p_page_pk));
        END IF;
        RETURN v_row;
    EXCEPTION
        WHEN NO_DATA_FOUND OR VALUE_ERROR OR SYS_INVALID_ROWID THEN
            RETURN v_row;
    END request_row;

    -- the open request, refused when none (functions, DML)
    FUNCTION open_request (p_page_pk IN VARCHAR2) RETURN ba_strg_reqs%ROWTYPE
    IS
        v_row ba_strg_reqs%ROWTYPE := request_row(p_page_pk);
    BEGIN
        IF v_row.strg_req_nbr IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_record);
        END IF;
        RETURN v_row;
    END open_request;

    -- PKEY of the request: PORT_CD!STRG_REQ_NBR!STRG_REQ_DT
    FUNCTION request_key (p_port_cd IN NUMBER, p_strg_req_nbr IN NUMBER, p_strg_req_dt IN DATE) RETURN VARCHAR2
    IS
    BEGIN
        RETURN p_port_cd || '!' || p_strg_req_nbr || '!' || TO_CHAR(p_strg_req_dt, c_key_date_format);
    END request_key;

    -- number of the items of the request (BA_STRG_REQ_ITEMS: ADJ_FUNS, INIT_OWNER_REC)
    FUNCTION request_items (p_req IN ba_strg_reqs%ROWTYPE) RETURN NUMBER
    IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_count FROM ba_strg_req_items sri
         WHERE sri.port_cd = p_req.port_cd AND sri.strg_req_nbr = p_req.strg_req_nbr AND sri.strg_req_dt = p_req.strg_req_dt;
        RETURN v_count;
    END request_items;

    -- SD_PORTS.PORT_NAME (NULL when not found; p_active_only = 1: PORT_STATUS 1)
    FUNCTION port_name (p_port_cd IN NUMBER, p_active_only IN NUMBER DEFAULT 0) RETURN VARCHAR2
    IS
        v_name sd_ports.port_name%TYPE;
    BEGIN
        SELECT sdp.port_name INTO v_name FROM sd_ports sdp
         WHERE sdp.port_cd = p_port_cd AND (p_active_only = 0 OR sdp.port_status = 1);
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

    -- TMPLT EXECUTE_FUNCTION: the module of the function (SC_SYSTEM_OBJECTS.FUN_MODULE, SYS_TYPE 5 form / 6 report)
    -- (as SPSS2400.called_module)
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

    -- APEX_PAGE.GET_URL of a page with the page items P<page>_<name> that exist on that page (as SPSS2400.page_url)
    -- SUGGESTION: page_url / called_module / ard_link are the same in SPSS2110 / 2120 / 2210 / 2400: a FORMS_APX member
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

    -- REP.Run_Product of TMPLT EXECUTE_FUNCTION -> ardpdf link of <REPORT>_ARD.ARD_<REPORT> (as SPSS2400.ard_link)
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

    -- PU ADJ_FUNS (TMPLT.ENABLE_ALL_FUNS, then ENABLE_FUN / DISABLE_FUN) -> comma list of the enabled function codes
    FUNCTION allowed_functions (p_req IN ba_strg_reqs%ROWTYPE) RETURN VARCHAR2
    IS
        v_list  VARCHAR2(1000);
        v_items NUMBER;
        PROCEDURE enable (p_code IN VARCHAR2) IS
        BEGIN
            v_list := v_list || CASE WHEN v_list IS NOT NULL THEN ',' END || p_code;
        END enable;
    BEGIN
        IF p_req.strg_req_nbr IS NULL THEN       -- no request open (D5: Forms leaves CRRCT_REQ / UPT_ITEMS_Q_WT enabled)
            RETURN NULL;
        END IF;
        v_items := request_items(p_req);
        IF p_req.req_sta_cd IN (1, 3, 5) AND v_items > 0 THEN
            enable('TRNFR2REVIEW');
        END IF;
        IF p_req.req_sta_cd = 2 THEN
            enable('REJECT_REQ');
            IF v_items > 0 THEN
                enable('ACCEPT_REQ');
            END IF;
        END IF;
        enable('CRRCT_REQ');                     -- its REQ_STA_CD 4 / quantity condition is commented out in Forms
        IF p_req.goods_origin_cd = 1 THEN
            enable('OPEN_OUT_ITEMS');
        ELSE
            enable('OPEN_IN_ITEMS');
        END IF;
        enable('CHANGE_OWNER');                  -- STRG_REQ_NBR IS NOT NULL
        enable('PRINT_REQ');
        enable('UPT_ITEMS_Q_WT');                -- not adjusted by ADJ_FUNS: stays enabled (ENABLE_ALL_FUNS)
        RETURN v_list;
    END allowed_functions;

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
        P_PAGE_PK := FORMS_APX.ROWID_FROM_URL(P_PAGE_PK);   -- URL-safe ROWID of page 412001 -> ROWID
        SELECT COUNT(*) INTO v_cnt FROM ba_strg_reqs bsr WHERE bsr.ROWID = CHARTOROWID(P0_PAGE_PK_CHECK.P_PAGE_PK);
        IF v_cnt = 0 THEN
            P_PAGE_PK := NULL;
        END IF;
    EXCEPTION
        WHEN OTHERS THEN   -- not a ROWID (ORA-01410)
            P_PAGE_PK := NULL;
    END P0_PAGE_PK_CHECK;

    -- =========================================================================
    -- BLOCK BA_STRG_REQS
    -- =========================================================================
    PROCEDURE WHEN_CREATE_RECORD (P_CURR_PORT_CD    IN     NUMBER,
                                  P_PORT_CD            OUT NUMBER,
                                  P_STRG_REQ_DT        OUT VARCHAR2,
                                  P_L_SDP_PORT_NAME    OUT VARCHAR2)
    IS
    BEGIN
        -- PU INIT_REQ_REC (STRG_REQ_NBR IS NULL): PORT_CD / L_SDP_PORT_NAME never entrable (Read Only)
        P_PORT_CD := P_CURR_PORT_CD;
        P_STRG_REQ_DT := FORMS_APX.HIJRI_TEXT(FORMS_APX.CUR_HIJ_DATE);
        P_L_SDP_PORT_NAME := port_name(P_CURR_PORT_CD);
    END WHEN_CREATE_RECORD;

    PROCEDURE POST_QUERY (P_PORT_CD         IN     NUMBER,
                          P_L_SDP_PORT_NAME    OUT VARCHAR2)
    IS
    BEGIN
        -- CGFK$QRY_BA_STRG_REQS_BASR_SDP; NO_DATA_FOUND -> Des$Form_errors.PUSH('رمز الجمرك غير صحيح', 'E') without
        -- failure: the name stays empty
        P_L_SDP_PORT_NAME := port_name(P_PORT_CD);
    END POST_QUERY;

    FUNCTION BA_STRG_REQS_IS_READ_ONLY (P_PAGE_PK   IN VARCHAR2,
                                        P_OWNERSHIP IN VARCHAR2)
       RETURN BOOLEAN
    IS
        v_req ba_strg_reqs%ROWTYPE := request_row(P_PAGE_PK);
    BEGIN
        RETURN v_req.req_sta_cd IN (4, 6) AND NVL(P_OWNERSHIP, 'N') <> 'Y';
    END BA_STRG_REQS_IS_READ_ONLY;

    FUNCTION STRG_REQ_NBR_VALIDATION (P_PORT_CD      IN NUMBER,
                                      P_STRG_REQ_NBR IN NUMBER)
       RETURN VARCHAR2
    IS
        v_cnt NUMBER;
    BEGIN
        IF P_STRG_REQ_NBR IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(*) INTO v_cnt FROM ba_strg_reqs bsr
         WHERE bsr.port_cd = STRG_REQ_NBR_VALIDATION.P_PORT_CD AND bsr.strg_req_nbr = STRG_REQ_NBR_VALIDATION.P_STRG_REQ_NBR;
        IF v_cnt = 0 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 225);           -- STR.DISPARBMSG(18, 225, 'ERROR')
        END IF;
        RETURN NULL;
    END STRG_REQ_NBR_VALIDATION;

    PROCEDURE STRG_REQ_NBR_VALIDATE_ITEM (P_PORT_CD          IN     NUMBER,
                                          P_STRG_REQ_NBR     IN     NUMBER,
                                          P_STRG_REQ_EXISTS     OUT VARCHAR2)
    IS
        v_cnt NUMBER;
    BEGIN
        FORMS_APX.CHECK_ERROR(STRG_REQ_NBR_VALIDATION(P_PORT_CD, P_STRG_REQ_NBR));
        SELECT COUNT(*) INTO v_cnt FROM ba_strg_reqs bsr
         WHERE bsr.port_cd = STRG_REQ_NBR_VALIDATE_ITEM.P_PORT_CD
           AND bsr.strg_req_nbr = STRG_REQ_NBR_VALIDATE_ITEM.P_STRG_REQ_NBR;
        -- 1 -> EXECUTE_QUERY (DA Submit EXECUTE_QUERY); > 1 -> DO_KEY('LIST_VALUES') = search dialog 412001
        P_STRG_REQ_EXISTS := CASE WHEN v_cnt = 1 THEN 'Y' WHEN v_cnt > 1 THEN 'M' ELSE 'N' END;
    END STRG_REQ_NBR_VALIDATE_ITEM;

    FUNCTION PRE_QUERY (P_PORT_CD      IN NUMBER,
                        P_STRG_REQ_NBR IN NUMBER)
       RETURN VARCHAR2
    IS
        v_rowid VARCHAR2(30);
    BEGIN
        SELECT MAX(ROWIDTOCHAR(x.rid)) KEEP (DENSE_RANK FIRST ORDER BY x.strg_req_dt DESC)
          INTO v_rowid
          FROM (SELECT bsr.ROWID rid, bsr.strg_req_dt FROM ba_strg_reqs bsr
                 WHERE bsr.port_cd = PRE_QUERY.P_PORT_CD AND bsr.strg_req_nbr = PRE_QUERY.P_STRG_REQ_NBR) x;
        RETURN v_rowid;
    END PRE_QUERY;

    PROCEDURE PRE_INSERT (P_PAGE_PK                IN     VARCHAR2,
                          P_PORT_CD                IN     NUMBER,
                          P_STRG_REQ_DT            IN     VARCHAR2,
                          P_OWNERSHIPS_OWNER_NAME  IN     VARCHAR2,
                          P_DIRECTION_CD           IN     NUMBER,
                          P_CURR_PORT_CD           IN     NUMBER,
                          SSO_APP_USER             IN     VARCHAR2,
                          P_GLOBAL_V_WS_ID         IN     VARCHAR2,
                          P_STRG_REQ_NBR              OUT NUMBER,
                          P_OWNER_NAME                OUT VARCHAR2,
                          P_STRG_DIRECTION_CD         OUT NUMBER)
    IS
        v_year_dt DATE;
        v_error   VARCHAR2(1000);
    BEGIN
        IF P_PAGE_PK IS NOT NULL THEN                       -- page 0 CREATE is shown only without an open record
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_record_open);
        END IF;
        IF P_OWNERSHIPS_OWNER_NAME IS NULL OR P_DIRECTION_CD IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_owner_needed);   -- Forms: RAISE FORM_TRIGGER_FAILURE without text
        END IF;
        P_OWNER_NAME := P_OWNERSHIPS_OWNER_NAME;
        P_STRG_DIRECTION_CD := P_DIRECTION_CD;
        v_year_dt := revenue.get_fiscal_year_start(FORMS_APX.CUR_HIJ_DATE, v_error);   -- TODO: MISSING SOURCE REVENUE (DB package, as SPSS2110)
        IF v_year_dt IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(NVL(v_error, c_msg_fiscal_year));
        END IF;
        -- the number of the user's port (:PARAMETER.P_CURR_PORT_CD) in the fiscal year (SEA_BA_STRG_REQ commented out)
        SELECT NVL(MAX(bsr.strg_req_nbr), 0) + 1 INTO PRE_INSERT.P_STRG_REQ_NBR FROM ba_strg_reqs bsr
         WHERE bsr.port_cd = PRE_INSERT.P_CURR_PORT_CD
           AND TO_CHAR(bsr.strg_req_dt, 'YYYY-MM-MI') >= TO_CHAR(v_year_dt, 'YYYY-MM-MI');
        add_activity(1, request_key(P_PORT_CD, P_STRG_REQ_NBR, FORMS_APX.HIJRI_TEXT_TO_DATE(P_STRG_REQ_DT)),
                     P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
    END PRE_INSERT;

    PROCEDURE PRE_UPDATE (P_PAGE_PK                IN     VARCHAR2,
                          P_OWNERSHIPS_OWNER_NAME  IN     VARCHAR2,
                          P_DIRECTION_CD           IN     NUMBER,
                          P_CURR_PORT_CD           IN     NUMBER,
                          SSO_APP_USER             IN     VARCHAR2,
                          P_GLOBAL_V_WS_ID         IN     VARCHAR2,
                          P_OWNER_NAME             IN OUT VARCHAR2,
                          P_STRG_DIRECTION_CD      IN OUT NUMBER)
    IS
        v_req ba_strg_reqs%ROWTYPE := open_request(P_PAGE_PK);
    BEGIN
        -- BA_OWNERSHIPS.PRE-UPDATE / PRE-INSERT: :BA_STRG_REQS.OWNER_NAME / STRG_DIRECTION_CD := the ownership's
        IF P_OWNERSHIPS_OWNER_NAME IS NOT NULL THEN
            P_OWNER_NAME := P_OWNERSHIPS_OWNER_NAME;
        END IF;
        IF P_DIRECTION_CD IS NOT NULL THEN
            P_STRG_DIRECTION_CD := P_DIRECTION_CD;
        END IF;
        add_activity(2, request_key(v_req.port_cd, v_req.strg_req_nbr, v_req.strg_req_dt),
                     P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
    END PRE_UPDATE;

    PROCEDURE PRE_DELETE (P_PAGE_PK          IN VARCHAR2,
                          P_CURR_PORT_CD     IN NUMBER,
                          SSO_APP_USER       IN VARCHAR2,
                          P_GLOBAL_V_WS_ID   IN VARCHAR2)
    IS
        v_req ba_strg_reqs%ROWTYPE := open_request(P_PAGE_PK);
        v_cnt NUMBER;
    BEGIN
        IF v_req.req_sta_cd IN (4, 6) THEN                  -- Make_Block_Full_Operation(..., Deletable FALSE)
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_delete_right);
        END IF;
        -- CGRI$CHK_BA_STRG_REQS (BA_OWNERSHIPS is deleted with the request below, D3)
        SELECT COUNT(*) INTO v_cnt FROM ba_repkg_reqs reprq
         WHERE reprq.strg_req_nbr = v_req.strg_req_nbr AND reprq.strg_req_dt = v_req.strg_req_dt
           AND reprq.port_cd = v_req.port_cd AND ROWNUM = 1;
        refuse_if_children(v_cnt, 'BA_STRG_REQS', 'BA_REPKG_REQS');
        SELECT COUNT(*) INTO v_cnt FROM ba_out_reqs otrq
         WHERE otrq.strg_req_nbr = v_req.strg_req_nbr AND otrq.strg_req_dt = v_req.strg_req_dt
           AND otrq.port_cd = v_req.port_cd AND ROWNUM = 1;
        refuse_if_children(v_cnt, 'BA_STRG_REQS', 'BA_OUT_REQS');
        refuse_if_children(request_items(v_req), 'BA_STRG_REQS', 'BA_STRG_REQ_ITEMS');
        SELECT COUNT(*) INTO v_cnt FROM ba_strg_cntnrs bsc
         WHERE bsc.strg_req_dt = v_req.strg_req_dt AND bsc.port_cd = v_req.port_cd
           AND bsc.strg_req_nbr = v_req.strg_req_nbr AND ROWNUM = 1;
        refuse_if_children(v_cnt, 'BA_STRG_REQS', 'BA_STRG_CNTNRS');
        -- EXT_TRNFR_SHPMTS.KEY-DELREC: CGRI$CHK_EXT_TRNFR_SHPMTS (containers of the transfer), then delete_record
        FOR r IN (SELECT ts.ROWID rid, ts.shpmt_seq, ts.srce_saudi_port_cd FROM ext_trnfr_shpmts ts
                   WHERE ts.ba_port_cd = v_req.port_cd AND ts.ba_strg_req_nbr = v_req.strg_req_nbr
                     AND ts.ba_strg_req_dt = v_req.strg_req_dt) LOOP
            SELECT COUNT(*) INTO v_cnt FROM ba_strg_cntnrs bsc
             WHERE bsc.trnfrd_shpmt_seq = r.shpmt_seq AND bsc.trnfr_srce_saudi_port_cd = r.srce_saudi_port_cd AND ROWNUM = 1;
            refuse_if_children(v_cnt, 'EXT_TRNFR_SHPMTS', 'BA_STRG_CNTNRS');
            DELETE FROM ext_trnfr_shpmts ts WHERE ts.ROWID = r.rid;
        END LOOP;
        -- BA_OWNERSHIPS.KEY-DELREC (TMPLT.KEY_DELETE_RECORD; no delete once the request has items - checked above)
        DELETE FROM ba_ownerships bow
         WHERE bow.port_cd = v_req.port_cd AND bow.strg_req_nbr = v_req.strg_req_nbr AND bow.strg_req_dt = v_req.strg_req_dt;
        add_activity(3, request_key(v_req.port_cd, v_req.strg_req_nbr, v_req.strg_req_dt),
                     P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
    END PRE_DELETE;

    FUNCTION REQUEST_PAGE_PK (P_PORT_CD      IN NUMBER,
                              P_STRG_REQ_NBR IN NUMBER,
                              P_STRG_REQ_DT  IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_rowid VARCHAR2(30);
        v_dt    DATE := FORMS_APX.HIJRI_TEXT_TO_DATE(P_STRG_REQ_DT);
    BEGIN
        SELECT MAX(ROWIDTOCHAR(bsr.ROWID)) INTO v_rowid FROM ba_strg_reqs bsr
         WHERE bsr.port_cd = REQUEST_PAGE_PK.P_PORT_CD AND bsr.strg_req_nbr = REQUEST_PAGE_PK.P_STRG_REQ_NBR
           AND bsr.strg_req_dt = v_dt;
        RETURN v_rowid;
    END REQUEST_PAGE_PK;

    -- =========================================================================
    -- BLOCK BA_OWNERSHIPS
    -- =========================================================================
    FUNCTION BA_OWNERSHIPS_PRE_QUERY (P_PAGE_PK   IN VARCHAR2,
                                      P_OWNERSHIP IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_req   ba_strg_reqs%ROWTYPE := request_row(P_PAGE_PK);
        v_rowid VARCHAR2(30);
    BEGIN
        IF v_req.strg_req_nbr IS NULL OR NVL(P_OWNERSHIP, 'N') = 'Y' THEN
            RETURN NULL;                                     -- no request / CHANGE_OWNER: CREATE_RECORD
        END IF;
        SELECT MAX(ROWIDTOCHAR(x.rid)) KEEP (DENSE_RANK FIRST ORDER BY x.own_seq DESC NULLS LAST, x.own_dt DESC)
          INTO v_rowid
          FROM (SELECT bow.ROWID rid, bow.own_seq, bow.own_dt FROM ba_ownerships bow
                 WHERE bow.port_cd = v_req.port_cd AND bow.strg_req_nbr = v_req.strg_req_nbr
                   AND bow.strg_req_dt = v_req.strg_req_dt) x;
        RETURN v_rowid;
    END BA_OWNERSHIPS_PRE_QUERY;

    PROCEDURE BA_OWNERSHIPS_POST_QUERY (P_PORT_CD                IN     NUMBER,
                                        P_NTLY_CTRY_CD           IN     NUMBER,
                                        P_BUS_ID_TYPE_CD         IN     NUMBER,
                                        P_WHSE_CD2               IN     VARCHAR2,
                                        P_L_CTRY_CRTY_ARBC_NAME     OUT VARCHAR2,
                                        P_L_BIT_BUS_ID_TYPE_NAME    OUT VARCHAR2,
                                        P_BLDG_NAME                 OUT VARCHAR2,
                                        P_WHSE_NAME                 OUT VARCHAR2)
    IS
    BEGIN
        -- CGFK$QRY_* look-ups; NO_DATA_FOUND -> STR.DISPARBMSG(18, 15 / 206 / 207) without failure: names stay empty
        BEGIN
            SELECT l_ctry.crty_arbc_name INTO BA_OWNERSHIPS_POST_QUERY.P_L_CTRY_CRTY_ARBC_NAME FROM countries l_ctry
             WHERE l_ctry.ctry_cd = BA_OWNERSHIPS_POST_QUERY.P_NTLY_CTRY_CD;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN NULL;
        END;
        BEGIN
            SELECT l_bit.bus_id_type_name INTO BA_OWNERSHIPS_POST_QUERY.P_L_BIT_BUS_ID_TYPE_NAME FROM bus_id_types l_bit
             WHERE l_bit.bus_id_type_cd = BA_OWNERSHIPS_POST_QUERY.P_BUS_ID_TYPE_CD;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN NULL;
        END;
        BEGIN
            SELECT bb.bldg_name, bw.whse_name
              INTO BA_OWNERSHIPS_POST_QUERY.P_BLDG_NAME, BA_OWNERSHIPS_POST_QUERY.P_WHSE_NAME
              FROM ba_warehouses bw, ba_buildings bb
             WHERE bb.bldg_cd = bw.bldg_cd AND bb.port_cd = bw.port_cd
               AND bw.port_cd = BA_OWNERSHIPS_POST_QUERY.P_PORT_CD AND bw.whse_cd = BA_OWNERSHIPS_POST_QUERY.P_WHSE_CD2;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN NULL;
        END;
    END BA_OWNERSHIPS_POST_QUERY;

    PROCEDURE BA_OWNERSHIPS_CREATE_RECORD (P_OWN_DT                  OUT VARCHAR2,
                                           P_NTLY_CTRY_CD            OUT NUMBER,
                                           P_L_CTRY_CRTY_ARBC_NAME   OUT VARCHAR2)
    IS
    BEGIN
        P_OWN_DT := FORMS_APX.HIJRI_TEXT(FORMS_APX.CUR_HIJ_DATE);
        P_NTLY_CTRY_CD := c_saudi_ctry_cd;
        NTLY_CTRY_CD_VALIDATE_ITEM(c_saudi_ctry_cd, P_L_CTRY_CRTY_ARBC_NAME);
    END BA_OWNERSHIPS_CREATE_RECORD;

    FUNCTION BA_OWNERSHIPS_IS_READ_ONLY (P_PAGE_PK    IN VARCHAR2,
                                         P_OWN_ROW_ID IN VARCHAR2,
                                         P_OWNERSHIP  IN VARCHAR2)
       RETURN BOOLEAN
    IS
        v_req ba_strg_reqs%ROWTYPE := request_row(P_PAGE_PK);
    BEGIN
        IF v_req.strg_req_nbr IS NULL THEN
            RETURN FALSE;                                    -- new request: ownership entered with it
        END IF;
        IF NVL(P_OWNERSHIP, 'N') = 'Y' AND P_OWN_ROW_ID IS NULL THEN
            RETURN FALSE;                                    -- CHANGE_OWNER: insert allowed
        END IF;
        -- INIT_OWNER_REC: request items -> no insert / update / delete; WHEN-NEW-RECORD-INSTANCE: REQ_STA_CD 4 / 6 (D4)
        RETURN request_items(v_req) > 0 OR v_req.req_sta_cd IN (4, 6);
    END BA_OWNERSHIPS_IS_READ_ONLY;

    FUNCTION DIRECTION_CD_VALIDATION (P_PAGE_PK         IN VARCHAR2,
                                      P_GOODS_ORIGIN_CD IN NUMBER,
                                      P_DIRECTION_CD    IN NUMBER)
       RETURN VARCHAR2
    IS
        v_req ba_strg_reqs%ROWTYPE := request_row(P_PAGE_PK);
        v_cnt NUMBER;
    BEGIN
        IF P_GOODS_ORIGIN_CD = 1 AND P_DIRECTION_CD = 3 THEN
            RETURN c_msg_origin1_dir3;
        ELSIF P_GOODS_ORIGIN_CD = 2 AND P_DIRECTION_CD = 1 THEN
            RETURN c_msg_origin2_dir1;
        ELSIF P_GOODS_ORIGIN_CD = 2 AND P_DIRECTION_CD = 4 THEN
            RETURN c_msg_origin2_dir4;
        ELSIF P_GOODS_ORIGIN_CD = 2 AND P_DIRECTION_CD = 5 THEN
            RETURN c_msg_origin2_dir5;
        END IF;
        IF v_req.strg_req_nbr IS NOT NULL THEN
            SELECT COUNT(1) INTO v_cnt FROM dual WHERE EXISTS
                (SELECT 1 FROM ba_strg_req_items bsr, vssl_bls vb
                  WHERE bsr.port_cd = v_req.port_cd AND bsr.strg_req_nbr = v_req.strg_req_nbr
                    AND bsr.strg_req_dt = v_req.strg_req_dt AND bsr.port_cd = vb.port_cd AND bsr.mfst_type = vb.mfst_type
                    AND bsr.mfst_nbr = vb.mfst_nbr AND bsr.mfst_dt = vb.mfst_dt AND bsr.bl_seq = vb.bl_seq
                    AND vb.strg_loc_cd IN (3, 5));
            IF v_cnt > 0 AND P_DIRECTION_CD <> 4 THEN
                RETURN c_msg_transhipment;
            END IF;
        END IF;
        RETURN NULL;
    END DIRECTION_CD_VALIDATION;

    FUNCTION NTLY_CTRY_CD_VALIDATION (P_NTLY_CTRY_CD IN NUMBER)
       RETURN VARCHAR2
    IS
        v_cnt NUMBER;
    BEGIN
        IF P_NTLY_CTRY_CD IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(*) INTO v_cnt FROM countries c
         WHERE c.ctry_cd = NTLY_CTRY_CD_VALIDATION.P_NTLY_CTRY_CD AND c.ctry_status = 1;
        IF v_cnt = 0 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 204);           -- STR.DISPARBMSG(18, 204, 'ERROR')
        END IF;
        RETURN NULL;
    END NTLY_CTRY_CD_VALIDATION;

    PROCEDURE NTLY_CTRY_CD_VALIDATE_ITEM (P_NTLY_CTRY_CD          IN     NUMBER,
                                          P_L_CTRY_CRTY_ARBC_NAME    OUT VARCHAR2)
    IS
    BEGIN
        IF P_NTLY_CTRY_CD IS NULL THEN
            RETURN;                                          -- CGSF$CLRLU_BA_OWNERSHIPS_BOW_C: name cleared
        END IF;
        FORMS_APX.CHECK_ERROR(NTLY_CTRY_CD_VALIDATION(P_NTLY_CTRY_CD));
        SELECT c.crty_arbc_name INTO NTLY_CTRY_CD_VALIDATE_ITEM.P_L_CTRY_CRTY_ARBC_NAME FROM countries c
         WHERE c.ctry_cd = NTLY_CTRY_CD_VALIDATE_ITEM.P_NTLY_CTRY_CD AND c.ctry_status = 1;
        -- APEX-DA: 100 -> IMPR_NBR entrable (Make_Field_Entrable / IMPR_NBR2 ENABLED) = DA "NTLY_CTRY_CD LOCK"
    END NTLY_CTRY_CD_VALIDATE_ITEM;

    FUNCTION IMPR_NBR_VALIDATION (P_PORT_CD  IN NUMBER,
                                  P_IMPR_NBR IN NUMBER)
       RETURN VARCHAR2
    IS
        v_cnt NUMBER;
    BEGIN
        IF P_IMPR_NBR IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(*) INTO v_cnt FROM importers imp
         WHERE imp.port_cd = IMPR_NBR_VALIDATION.P_PORT_CD AND imp.impr_nbr = IMPR_NBR_VALIDATION.P_IMPR_NBR;
        IF v_cnt <> 1 THEN                                   -- NO_DATA_FOUND OR TOO_MANY_ROWS
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 220);
        END IF;
        RETURN NULL;
    END IMPR_NBR_VALIDATION;

    PROCEDURE IMPR_NBR_WHEN_VALIDATE_ITEM (P_PORT_CD                IN     NUMBER,
                                           P_IMPR_NBR               IN     NUMBER,
                                           P_OWNERSHIPS_OWNER_NAME     OUT VARCHAR2,
                                           P_BUS_ID_TYPE_CD            OUT NUMBER,
                                           P_ID_NBR                    OUT VARCHAR2,
                                           P_ID_SUB                    OUT VARCHAR2,
                                           P_OWNER_TEL                 OUT VARCHAR2,
                                           P_L_BIT_BUS_ID_TYPE_NAME    OUT VARCHAR2)
    IS
    BEGIN
        FORMS_APX.CHECK_ERROR(IMPR_NBR_VALIDATION(P_PORT_CD, P_IMPR_NBR));
        SELECT SUBSTR(imp.arbc_impr_name, 1, 100), imp.bus_id_type_cd, imp.bus_id, imp.bus_id_brnch, imp.impr_tel_nbr
          INTO IMPR_NBR_WHEN_VALIDATE_ITEM.P_OWNERSHIPS_OWNER_NAME, IMPR_NBR_WHEN_VALIDATE_ITEM.P_BUS_ID_TYPE_CD,
               IMPR_NBR_WHEN_VALIDATE_ITEM.P_ID_NBR, IMPR_NBR_WHEN_VALIDATE_ITEM.P_ID_SUB,
               IMPR_NBR_WHEN_VALIDATE_ITEM.P_OWNER_TEL
          FROM importers imp
         WHERE imp.port_cd = IMPR_NBR_WHEN_VALIDATE_ITEM.P_PORT_CD AND imp.impr_nbr = IMPR_NBR_WHEN_VALIDATE_ITEM.P_IMPR_NBR;
        -- the BUS_ID_TYPE_CD set here is validated with the record (BUS_ID_TYPE_CD.WHEN-VALIDATE-ITEM: its name)
        BEGIN
            SELECT bit.bus_id_type_name INTO IMPR_NBR_WHEN_VALIDATE_ITEM.P_L_BIT_BUS_ID_TYPE_NAME FROM bus_id_types bit
             WHERE bit.bus_id_type_cd = IMPR_NBR_WHEN_VALIDATE_ITEM.P_BUS_ID_TYPE_CD;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN NULL;
        END;
        -- APEX-DA: OWNER_NAME entrable only without importer (Make_Field_Entrable + REQUIRED) = DA "IMPR_NBR LOCK"
    END IMPR_NBR_WHEN_VALIDATE_ITEM;

    FUNCTION BUS_ID_TYPE_CD_VALIDATION (P_BUS_ID_TYPE_CD IN NUMBER)
       RETURN VARCHAR2
    IS
        v_cnt NUMBER;
    BEGIN
        IF P_BUS_ID_TYPE_CD IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(*) INTO v_cnt FROM bus_id_types bit
         WHERE bit.bus_id_type_cd = BUS_ID_TYPE_CD_VALIDATION.P_BUS_ID_TYPE_CD AND bit.bus_id_type_status = 1;
        IF v_cnt = 0 THEN
            RETURN c_msg_bit_invalid;                        -- FORM_TRIGGER_FAILURE + CGFK text 'رمز غير صحيح'
        END IF;
        RETURN NULL;
    END BUS_ID_TYPE_CD_VALIDATION;

    PROCEDURE BUS_ID_TYPE_CD_VALIDATE_ITEM (P_BUS_ID_TYPE_CD          IN     NUMBER,
                                            P_L_BIT_BUS_ID_TYPE_NAME     OUT VARCHAR2)
    IS
    BEGIN
        IF P_BUS_ID_TYPE_CD IS NULL THEN
            RETURN;                                          -- CGSF$CLRLU_BA_OWNERSHIPS_BOW_B: name cleared
        END IF;
        FORMS_APX.CHECK_ERROR(BUS_ID_TYPE_CD_VALIDATION(P_BUS_ID_TYPE_CD));
        SELECT bit.bus_id_type_name INTO BUS_ID_TYPE_CD_VALIDATE_ITEM.P_L_BIT_BUS_ID_TYPE_NAME FROM bus_id_types bit
         WHERE bit.bus_id_type_cd = BUS_ID_TYPE_CD_VALIDATE_ITEM.P_BUS_ID_TYPE_CD AND bit.bus_id_type_status = 1;
    END BUS_ID_TYPE_CD_VALIDATE_ITEM;

    FUNCTION BLUID_CD_VALIDATION (P_PORT_CD  IN NUMBER,
                                  P_BLUID_CD IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_cnt NUMBER;
    BEGIN
        IF P_BLUID_CD IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(*) INTO v_cnt FROM ba_buildings bb
         WHERE bb.port_cd = BLUID_CD_VALIDATION.P_PORT_CD AND bb.bldg_cd = BLUID_CD_VALIDATION.P_BLUID_CD;
        IF v_cnt = 0 THEN
            RETURN c_msg_bldg_invalid;                       -- Forms: unhandled ORA-01403 (D7)
        END IF;
        RETURN NULL;
    END BLUID_CD_VALIDATION;

    PROCEDURE BLUID_CD_WHEN_VALIDATE_ITEM (P_PORT_CD   IN     NUMBER,
                                           P_BLUID_CD  IN     VARCHAR2,
                                           P_BLDG_NAME    OUT VARCHAR2)
    IS
    BEGIN
        IF P_BLUID_CD IS NULL THEN
            RETURN;
        END IF;
        FORMS_APX.CHECK_ERROR(BLUID_CD_VALIDATION(P_PORT_CD, P_BLUID_CD));
        SELECT bb.bldg_name INTO BLUID_CD_WHEN_VALIDATE_ITEM.P_BLDG_NAME FROM ba_buildings bb
         WHERE bb.port_cd = BLUID_CD_WHEN_VALIDATE_ITEM.P_PORT_CD AND bb.bldg_cd = BLUID_CD_WHEN_VALIDATE_ITEM.P_BLUID_CD;
    END BLUID_CD_WHEN_VALIDATE_ITEM;

    FUNCTION WHSE_CD2_VALIDATION (P_PORT_CD  IN NUMBER,
                                  P_WHSE_CD2 IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_cnt NUMBER;
    BEGIN
        IF P_WHSE_CD2 IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(*) INTO v_cnt FROM ba_warehouses bw
         WHERE bw.port_cd = WHSE_CD2_VALIDATION.P_PORT_CD AND bw.whse_cd = WHSE_CD2_VALIDATION.P_WHSE_CD2;
        IF v_cnt = 0 THEN
            RETURN c_msg_whse_invalid;                       -- FORM_TRIGGER_FAILURE + CGFK text
        END IF;
        RETURN NULL;
    END WHSE_CD2_VALIDATION;

    PROCEDURE WHSE_CD2_WHEN_VALIDATE_ITEM (P_PORT_CD   IN     NUMBER,
                                           P_WHSE_CD2  IN     VARCHAR2,
                                           P_WHSE_NAME    OUT VARCHAR2)
    IS
    BEGIN
        IF P_WHSE_CD2 IS NULL THEN
            RETURN;
        END IF;
        FORMS_APX.CHECK_ERROR(WHSE_CD2_VALIDATION(P_PORT_CD, P_WHSE_CD2));
        SELECT bw.whse_name INTO WHSE_CD2_WHEN_VALIDATE_ITEM.P_WHSE_NAME FROM ba_warehouses bw
         WHERE bw.port_cd = WHSE_CD2_WHEN_VALIDATE_ITEM.P_PORT_CD AND bw.whse_cd = WHSE_CD2_WHEN_VALIDATE_ITEM.P_WHSE_CD2;
    END WHSE_CD2_WHEN_VALIDATE_ITEM;

    PROCEDURE BA_OWNERSHIPS_SAVE_ROW (P_PAGE_PK               IN     VARCHAR2,
                                      P_OWN_ROW_ID            IN OUT VARCHAR2,
                                      P_OWNERSHIP             IN OUT VARCHAR2,
                                      P_DIRECTION_CD          IN     NUMBER,
                                      P_OWN_DT                IN     VARCHAR2,
                                      P_NTLY_CTRY_CD          IN     NUMBER,
                                      P_IMPR_NBR              IN     NUMBER,
                                      P_OWNERSHIPS_OWNER_NAME IN     VARCHAR2,
                                      P_BUS_ID_TYPE_CD        IN     NUMBER,
                                      P_ID_NBR                IN     VARCHAR2,
                                      P_ID_SUB                IN     VARCHAR2,
                                      P_OWNER_ADDRESS         IN     VARCHAR2,
                                      P_OWNER_TEL             IN     VARCHAR2,
                                      P_WHSE_CD2              IN     VARCHAR2,
                                      P_OWN_TRNFR_REF_NBR     IN     VARCHAR2,
                                      P_OWN_TRNFR_REF_DT      IN     VARCHAR2,
                                      P_OWN_TRNFR_RMRKS       IN     VARCHAR2,
                                      P_CURR_PORT_CD          IN     NUMBER,
                                      SSO_APP_USER            IN     VARCHAR2,
                                      P_GLOBAL_V_WS_ID        IN     VARCHAR2)
    IS
        v_req     ba_strg_reqs%ROWTYPE := open_request(P_PAGE_PK);
        v_own_seq NUMBER;
        v_rowid   ROWID;
    BEGIN
        IF BA_OWNERSHIPS_IS_READ_ONLY(P_PAGE_PK, P_OWN_ROW_ID, P_OWNERSHIP) THEN
            RETURN;                                          -- query only: nothing posted
        END IF;
        IF P_OWN_ROW_ID IS NULL THEN
            -- BA_OWNERSHIPS.PRE-INSERT
            SELECT NVL(MAX(bow.own_seq) + 1, 1) INTO v_own_seq FROM ba_ownerships bow
             WHERE bow.port_cd = v_req.port_cd AND bow.strg_req_nbr = v_req.strg_req_nbr
               AND bow.strg_req_dt = v_req.strg_req_dt;
            IF NVL(P_OWNERSHIP, 'N') = 'Y' THEN
                add_activity(4, request_key(v_req.port_cd, v_req.strg_req_nbr, v_req.strg_req_dt),
                             P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
                P_OWNERSHIP := 'N';                          -- :GLOBAL.OWNERSHIP := 0
            END IF;
            INSERT INTO ba_ownerships (own_seq, direction_cd, own_dt, ntly_ctry_cd, impr_nbr, owner_name, bus_id_type_cd,
                                       id_nbr, id_sub, owner_address, owner_tel, whse_cd, own_trnfr_ref_nbr,
                                       own_trnfr_ref_dt, own_trnfr_rmrks, owner_std_name, port_cd, strg_req_nbr, strg_req_dt)
            VALUES (v_own_seq, BA_OWNERSHIPS_SAVE_ROW.P_DIRECTION_CD, FORMS_APX.HIJRI_TEXT_TO_DATE(BA_OWNERSHIPS_SAVE_ROW.P_OWN_DT),
                    BA_OWNERSHIPS_SAVE_ROW.P_NTLY_CTRY_CD, BA_OWNERSHIPS_SAVE_ROW.P_IMPR_NBR,
                    BA_OWNERSHIPS_SAVE_ROW.P_OWNERSHIPS_OWNER_NAME, BA_OWNERSHIPS_SAVE_ROW.P_BUS_ID_TYPE_CD,
                    BA_OWNERSHIPS_SAVE_ROW.P_ID_NBR, BA_OWNERSHIPS_SAVE_ROW.P_ID_SUB, BA_OWNERSHIPS_SAVE_ROW.P_OWNER_ADDRESS,
                    BA_OWNERSHIPS_SAVE_ROW.P_OWNER_TEL, BA_OWNERSHIPS_SAVE_ROW.P_WHSE_CD2,
                    BA_OWNERSHIPS_SAVE_ROW.P_OWN_TRNFR_REF_NBR,
                    FORMS_APX.HIJRI_TEXT_TO_DATE(BA_OWNERSHIPS_SAVE_ROW.P_OWN_TRNFR_REF_DT),
                    BA_OWNERSHIPS_SAVE_ROW.P_OWN_TRNFR_RMRKS,
                    str_db.strformat(BA_OWNERSHIPS_SAVE_ROW.P_OWNERSHIPS_OWNER_NAME, 0),   -- STR.StrFormat (CIC_LIB)
                    v_req.port_cd, v_req.strg_req_nbr, v_req.strg_req_dt)
            RETURNING ROWID INTO v_rowid;
            P_OWN_ROW_ID := ROWIDTOCHAR(v_rowid);
            -- the request OWNER_NAME / STRG_DIRECTION_CD of a change of owner (CHANGE_OWNER with the request query only)
            UPDATE ba_strg_reqs bsr
               SET bsr.owner_name = BA_OWNERSHIPS_SAVE_ROW.P_OWNERSHIPS_OWNER_NAME,
                   bsr.strg_direction_cd = BA_OWNERSHIPS_SAVE_ROW.P_DIRECTION_CD
             WHERE bsr.ROWID = CHARTOROWID(FORMS_APX.ROWID_FROM_URL(BA_OWNERSHIPS_SAVE_ROW.P_PAGE_PK))
               AND (DECODE(bsr.owner_name, BA_OWNERSHIPS_SAVE_ROW.P_OWNERSHIPS_OWNER_NAME, 0, 1) = 1
                    OR DECODE(bsr.strg_direction_cd, BA_OWNERSHIPS_SAVE_ROW.P_DIRECTION_CD, 0, 1) = 1);
        ELSE
            -- default UPDATE of the Designer UPD columns (OWNER_NAME is insert only); PRE-UPDATE copies are done by
            -- the request's PRE_UPDATE
            UPDATE ba_ownerships bow
               SET bow.direction_cd = BA_OWNERSHIPS_SAVE_ROW.P_DIRECTION_CD,
                   bow.own_dt = FORMS_APX.HIJRI_TEXT_TO_DATE(BA_OWNERSHIPS_SAVE_ROW.P_OWN_DT),
                   bow.ntly_ctry_cd = BA_OWNERSHIPS_SAVE_ROW.P_NTLY_CTRY_CD,
                   bow.impr_nbr = BA_OWNERSHIPS_SAVE_ROW.P_IMPR_NBR,
                   bow.bus_id_type_cd = BA_OWNERSHIPS_SAVE_ROW.P_BUS_ID_TYPE_CD,
                   bow.id_nbr = BA_OWNERSHIPS_SAVE_ROW.P_ID_NBR,
                   bow.id_sub = BA_OWNERSHIPS_SAVE_ROW.P_ID_SUB,
                   bow.owner_address = BA_OWNERSHIPS_SAVE_ROW.P_OWNER_ADDRESS,
                   bow.owner_tel = BA_OWNERSHIPS_SAVE_ROW.P_OWNER_TEL,
                   bow.whse_cd = BA_OWNERSHIPS_SAVE_ROW.P_WHSE_CD2,
                   bow.own_trnfr_ref_nbr = BA_OWNERSHIPS_SAVE_ROW.P_OWN_TRNFR_REF_NBR,
                   bow.own_trnfr_ref_dt = FORMS_APX.HIJRI_TEXT_TO_DATE(BA_OWNERSHIPS_SAVE_ROW.P_OWN_TRNFR_REF_DT),
                   bow.own_trnfr_rmrks = BA_OWNERSHIPS_SAVE_ROW.P_OWN_TRNFR_RMRKS
             WHERE bow.ROWID = CHARTOROWID(BA_OWNERSHIPS_SAVE_ROW.P_OWN_ROW_ID);
        END IF;
    END BA_OWNERSHIPS_SAVE_ROW;

    -- =========================================================================
    -- BLOCK EXT_TRNFR_SHPMTS
    -- =========================================================================
    FUNCTION EXT_TRNFR_SHPMTS_PRE_QUERY (P_PAGE_PK IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_req   ba_strg_reqs%ROWTYPE := request_row(P_PAGE_PK);
        v_rowid VARCHAR2(30);
    BEGIN
        IF v_req.strg_req_nbr IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT MIN(ROWIDTOCHAR(ts.ROWID)) INTO v_rowid FROM ext_trnfr_shpmts ts   -- single-record block: first row
         WHERE ts.ba_port_cd = v_req.port_cd AND ts.ba_strg_req_nbr = v_req.strg_req_nbr
           AND ts.ba_strg_req_dt = v_req.strg_req_dt;
        RETURN v_rowid;
    END EXT_TRNFR_SHPMTS_PRE_QUERY;

    PROCEDURE EXT_TRNFR_SHPMTS_POST_QUERY (P_SRCE_SAUDI_PORT_CD IN     NUMBER,
                                           P_SDP_PORT_NAME2        OUT VARCHAR2)
    IS
    BEGIN
        P_SDP_PORT_NAME2 := port_name(P_SRCE_SAUDI_PORT_CD);
    END EXT_TRNFR_SHPMTS_POST_QUERY;

    FUNCTION SRCE_SAUDI_PORT_CD_VALIDATION (P_SRCE_SAUDI_PORT_CD IN NUMBER)
       RETURN VARCHAR2
    IS
        v_cnt NUMBER;
    BEGIN
        IF P_SRCE_SAUDI_PORT_CD IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(*) INTO v_cnt FROM sd_ports sdp WHERE sdp.port_cd = SRCE_SAUDI_PORT_CD_VALIDATION.P_SRCE_SAUDI_PORT_CD;
        IF v_cnt = 0 THEN
            RETURN c_msg_srce_invalid;                       -- CGFK$CHK_EXT_TRNFR_SHPMTS_TS_S
        END IF;
        RETURN NULL;
    END SRCE_SAUDI_PORT_CD_VALIDATION;

    PROCEDURE SRCE_SAUDI_PORT_VALIDATE_ITEM (P_SRCE_SAUDI_PORT_CD IN     NUMBER,
                                             P_SDP_PORT_NAME2        OUT VARCHAR2)
    IS
    BEGIN
        FORMS_APX.CHECK_ERROR(SRCE_SAUDI_PORT_CD_VALIDATION(P_SRCE_SAUDI_PORT_CD));
        P_SDP_PORT_NAME2 := NVL(port_name(P_SRCE_SAUDI_PORT_CD, 1), port_name(P_SRCE_SAUDI_PORT_CD));   -- status 1, then CGFK
    END SRCE_SAUDI_PORT_VALIDATE_ITEM;

    PROCEDURE EXT_TRNFR_SHPMTS_SAVE_ROW (P_PAGE_PK                 IN     VARCHAR2,
                                         P_GOODS_ORIGIN_CD         IN     NUMBER,
                                         P_SHPMT_ROW_ID            IN OUT VARCHAR2,
                                         P_SRCE_SAUDI_PORT_CD      IN     NUMBER,
                                         P_TRNFR_REASON_CD         IN     NUMBER,
                                         P_ORGINAL_MFST_NBR        IN     NUMBER,
                                         P_ORIGINAL_MFST_DT        IN     VARCHAR2,
                                         P_ORGINAL_BL_NBR          IN     VARCHAR2,
                                         P_TRNFR_SHPMTS_OWNER_NAME IN     VARCHAR2,
                                         P_SHPMT_GNRL_DESCRPTN     IN     VARCHAR2,
                                         P_REMARKS                 IN     VARCHAR2,
                                         P_CURR_PORT_CD            IN     NUMBER)
    IS
        v_req   ba_strg_reqs%ROWTYPE := open_request(P_PAGE_PK);
        v_seq   NUMBER;
        v_rowid ROWID;
    BEGIN
        IF NVL(P_GOODS_ORIGIN_CD, 0) <> c_origin_transfer THEN
            RETURN;                                          -- tab page 2 hidden (GOODS_ORIGIN_CD.POST-CHANGE)
        END IF;
        IF P_SHPMT_ROW_ID IS NULL THEN
            IF COALESCE(TO_CHAR(P_SRCE_SAUDI_PORT_CD), TO_CHAR(P_ORGINAL_MFST_NBR), P_ORIGINAL_MFST_DT, P_ORGINAL_BL_NBR,
                        P_TRNFR_SHPMTS_OWNER_NAME, P_SHPMT_GNRL_DESCRPTN, P_REMARKS) IS NULL THEN
                RETURN;                                      -- nothing entered: no record (Forms posts no empty record)
            END IF;
            -- EXT_TRNFR_SHPMTS.PRE-INSERT: GNRL.GET_SEQUENCE_VALUE first (kept: it moves the port sequence), then
            -- CGSP$DERIVE_EXT_TRNFR_SHPMTS_S overwrites SHPMT_SEQ with MAX + 1 of the source port
            v_seq := gnrl.get_sequence_value(P_CURR_PORT_CD, 'SEA_EXTRNL_PORT_SHPMT');
            SELECT NVL(MAX(ts.shpmt_seq), 0) + 1 INTO v_seq FROM ext_trnfr_shpmts ts
             WHERE NVL(ts.srce_saudi_port_cd, 1) = NVL(EXT_TRNFR_SHPMTS_SAVE_ROW.P_SRCE_SAUDI_PORT_CD, 1);
            INSERT INTO ext_trnfr_shpmts (shpmt_sta_cd, shpmt_seq, srce_saudi_port_cd, dest_saudi_port_cd, ba_port_cd,
                                          ba_strg_req_dt, ba_strg_req_nbr, trnfr_reason_cd, orginal_mfst_nbr,
                                          original_mfst_dt, orginal_bl_nbr, owner_name, shpmt_gnrl_descrptn, remarks)
            VALUES (1, v_seq, EXT_TRNFR_SHPMTS_SAVE_ROW.P_SRCE_SAUDI_PORT_CD, EXT_TRNFR_SHPMTS_SAVE_ROW.P_CURR_PORT_CD,
                    v_req.port_cd, v_req.strg_req_dt, v_req.strg_req_nbr, EXT_TRNFR_SHPMTS_SAVE_ROW.P_TRNFR_REASON_CD,
                    EXT_TRNFR_SHPMTS_SAVE_ROW.P_ORGINAL_MFST_NBR,
                    FORMS_APX.HIJRI_TEXT_TO_DATE(EXT_TRNFR_SHPMTS_SAVE_ROW.P_ORIGINAL_MFST_DT),
                    EXT_TRNFR_SHPMTS_SAVE_ROW.P_ORGINAL_BL_NBR, EXT_TRNFR_SHPMTS_SAVE_ROW.P_TRNFR_SHPMTS_OWNER_NAME,
                    EXT_TRNFR_SHPMTS_SAVE_ROW.P_SHPMT_GNRL_DESCRPTN, EXT_TRNFR_SHPMTS_SAVE_ROW.P_REMARKS)
            RETURNING ROWID INTO v_rowid;
            -- SUGGESTION: MTHD_SEQ / TRNFR_VYG_NBR / TRNFR_VYG_DT (Designer SEL INS, no NUL) are never set by the form (D6)
            P_SHPMT_ROW_ID := ROWIDTOCHAR(v_rowid);
        ELSE
            -- default UPDATE of the Designer UPD columns (SRCE_SAUDI_PORT_CD insert only)
            UPDATE ext_trnfr_shpmts ts
               SET ts.trnfr_reason_cd = EXT_TRNFR_SHPMTS_SAVE_ROW.P_TRNFR_REASON_CD,
                   ts.orginal_mfst_nbr = EXT_TRNFR_SHPMTS_SAVE_ROW.P_ORGINAL_MFST_NBR,
                   ts.original_mfst_dt = FORMS_APX.HIJRI_TEXT_TO_DATE(EXT_TRNFR_SHPMTS_SAVE_ROW.P_ORIGINAL_MFST_DT),
                   ts.orginal_bl_nbr = EXT_TRNFR_SHPMTS_SAVE_ROW.P_ORGINAL_BL_NBR,
                   ts.owner_name = EXT_TRNFR_SHPMTS_SAVE_ROW.P_TRNFR_SHPMTS_OWNER_NAME,
                   ts.shpmt_gnrl_descrptn = EXT_TRNFR_SHPMTS_SAVE_ROW.P_SHPMT_GNRL_DESCRPTN,
                   ts.remarks = EXT_TRNFR_SHPMTS_SAVE_ROW.P_REMARKS
             WHERE ts.ROWID = CHARTOROWID(EXT_TRNFR_SHPMTS_SAVE_ROW.P_SHPMT_ROW_ID);
        END IF;
    END EXT_TRNFR_SHPMTS_SAVE_ROW;

    -- =========================================================================
    -- FUNCTIONS (side menu)
    -- =========================================================================
    FUNCTION ADJ_FUNS (P_PAGE_PK IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        RETURN allowed_functions(request_row(P_PAGE_PK));
    END ADJ_FUNS;

    PROCEDURE CHECK_FUNCTION (FUNCTION_CODE  IN     VARCHAR2,
                              P_PAGE_PK      IN     VARCHAR2,
                              P_CONFIRM_TEXT    OUT VARCHAR2)
    IS
        v_code VARCHAR2(50) := UPPER(TRIM(FUNCTION_CODE));
        v_req  ba_strg_reqs%ROWTYPE := request_row(P_PAGE_PK);
        v_nbr  NUMBER;
    BEGIN
        IF NOT in_list(allowed_functions(v_req), v_code) THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_fun_disabled);
        END IF;
        IF v_code = 'CHANGE_OWNER' AND NVL(v_req.req_sta_cd, 0) <> 4 THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 9);           -- 'لابد أن يكون الطلب منتهى'
        END IF;
        -- STR.DISPARBMSG(18, n, 'CONFIRM') of PU EXEC_FUNS (ALERT_BUTTON2 -> nothing)
        v_nbr := CASE v_code WHEN 'TRNFR2REVIEW' THEN 101 WHEN 'REJECT_REQ' THEN 102 WHEN 'ACCEPT_REQ' THEN 103
                             WHEN 'CRRCT_REQ' THEN 215 WHEN 'CHANGE_OWNER' THEN 203 END;
        IF v_nbr IS NOT NULL THEN
            P_CONFIRM_TEXT := FORMS_APX.ARABIC_MESSAGE(18, v_nbr);
        END IF;
    END CHECK_FUNCTION;

    PROCEDURE CALL_FUNCTION (FUNCTION_CODE  IN     VARCHAR2,
                             P_PAGE_PK      IN     VARCHAR2,
                             P_MODULE_ID    IN     NUMBER,
                             P_CURR_PORT_CD IN     NUMBER,
                             APP_ID         IN     NUMBER,
                             P_CALL_URL        OUT VARCHAR2,
                             P_CALL_TARGET     OUT VARCHAR2)
    IS
        v_code    VARCHAR2(50) := UPPER(TRIM(FUNCTION_CODE));
        v_req     ba_strg_reqs%ROWTYPE := request_row(P_PAGE_PK);
        v_confirm VARCHAR2(4000);
        v_obj     NUMBER;
        v_file    VARCHAR2(200);
        v_name    sc_system_objects.sys_aname%TYPE;
        v_seq     NUMBER;
        v_type    NUMBER;
        v_page    NUMBER;
    BEGIN
        CHECK_FUNCTION(v_code, P_PAGE_PK, v_confirm);
        P_CALL_TARGET := 'NONE';
        IF v_code IN ('TRNFR2REVIEW', 'REJECT_REQ', 'ACCEPT_REQ', 'CRRCT_REQ', 'CHANGE_OWNER') THEN
            P_CALL_TARGET := 'SUBMIT';                          -- EXEC_FUNS on submit (request EXECUTE_FUNCTION)
        ELSIF v_code IN ('OPEN_IN_ITEMS', 'OPEN_OUT_ITEMS', 'PRINT_REQ', 'UPT_ITEMS_Q_WT') THEN
            -- TMPLT EXECUTE_FUNCTION: the module of the function; EXEC_FUNS adds the request parameters (the Forms
            -- TO_CHAR(STRG_REQ_DT, 'mi-mm-yyyy') of a module call is the Hijri text of the APEX pages)
            called_module(v_code, P_MODULE_ID, v_obj, v_file, v_name, v_seq, v_type);
            IF v_type = 6 THEN
                -- TODO: MISSING SOURCE the report of PRINT_REQ is not converted yet: <REPORT>_ARD expected
                P_CALL_URL := ard_link(v_file, apex_t_varchar2(TO_CHAR(v_req.port_cd), TO_CHAR(v_req.strg_req_nbr),
                                                               TO_CHAR(v_req.strg_req_dt, 'MI-MM-RRRR'),
                                                               TO_CHAR(P_CURR_PORT_CD), v_name, '0-' || v_seq));
                P_CALL_TARGET := '_blank';
            ELSE
                SELECT MIN(ap.page_id) INTO v_page FROM apex_application_pages ap
                 WHERE ap.application_id = CALL_FUNCTION.APP_ID AND ap.page_name = v_file;
                IF v_page IS NULL THEN
                    FORMS_APX.FORM_TRIGGER_FAILURE('الشاشة «' || v_name || '»' || c_msg_not_converted);
                END IF;
                IF v_code = 'UPT_ITEMS_Q_WT' THEN
                    P_CALL_URL := page_url(APP_ID, v_page,
                                           apex_t_varchar2('MODULE_ID', 'P_PORT_CD', 'P_PORT_NAME', 'P_REQ_STA_CD',
                                                           'P_STRG_REQ_NBR', 'P_STRG_REQ_DT', 'P_GOODS_ORIGIN_CD',
                                                           'P_STRG_REQ_RMRKS'),
                                           apex_t_varchar2(TO_CHAR(v_obj), TO_CHAR(v_req.port_cd), port_name(v_req.port_cd),
                                                           TO_CHAR(v_req.req_sta_cd), TO_CHAR(v_req.strg_req_nbr),
                                                           FORMS_APX.HIJRI_TEXT(v_req.strg_req_dt),
                                                           TO_CHAR(v_req.goods_origin_cd), v_req.strg_req_rmrks));
                ELSE
                    P_CALL_URL := page_url(APP_ID, v_page,
                                           apex_t_varchar2('MODULE_ID', 'P_PORT_CD', 'P_REQ_NBR', 'P_REQ_DT'),
                                           apex_t_varchar2(TO_CHAR(v_obj), TO_CHAR(v_req.port_cd),
                                                           TO_CHAR(v_req.strg_req_nbr), FORMS_APX.HIJRI_TEXT(v_req.strg_req_dt)));
                END IF;
                P_CALL_TARGET := 'REDIRECT';
            END IF;
        ELSE
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_unknown_fun);  -- TMPLT EXECUTE_FUNCTION: code not found
        END IF;
    END CALL_FUNCTION;

    PROCEDURE EXEC_FUNS (FUNCTION_CODE    IN     VARCHAR2,
                         P_PAGE_PK        IN     VARCHAR2,
                         P_CURR_PORT_CD   IN     NUMBER,
                         SSO_APP_USER     IN     VARCHAR2,
                         P_GLOBAL_V_WS_ID IN     VARCHAR2,
                         P_OWNERSHIP         OUT VARCHAR2,
                         P_MESSAGE           OUT VARCHAR2)
    IS
        v_code    VARCHAR2(50) := UPPER(TRIM(FUNCTION_CODE));
        v_req     ba_strg_reqs%ROWTYPE := open_request(P_PAGE_PK);
        v_key     VARCHAR2(200) := request_key(v_req.port_cd, v_req.strg_req_nbr, v_req.strg_req_dt);
        v_confirm VARCHAR2(4000);
        PROCEDURE set_status (p_status IN NUMBER, p_activity IN NUMBER) IS
        BEGIN
            -- :BA_STRG_REQS.REQ_STA_CD := p_status + ACTIVITY 18-8-p_activity + DO_KEY('COMMIT_FORM')
            add_activity(p_activity, v_key, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
            UPDATE ba_strg_reqs bsr SET bsr.req_sta_cd = p_status
             WHERE bsr.ROWID = CHARTOROWID(FORMS_APX.ROWID_FROM_URL(EXEC_FUNS.P_PAGE_PK));
        END set_status;
    BEGIN
        CHECK_FUNCTION(v_code, P_PAGE_PK, v_confirm);          -- the confirm was answered on the page
        P_OWNERSHIP := 'N';
        P_MESSAGE := c_msg_saved;
        IF v_code = 'TRNFR2REVIEW' THEN
            set_status(2, 5);
        ELSIF v_code = 'REJECT_REQ' THEN
            set_status(3, 6);
        ELSIF v_code = 'ACCEPT_REQ' THEN
            set_status(4, 7);                                  -- the BL instruction checks are commented out in Forms
        ELSIF v_code = 'CRRCT_REQ' THEN
            set_status(5, 8);                                  -- Make_Block_Full_Operation('BA_STRG_REQS', F, T, F)
        ELSIF v_code = 'CHANGE_OWNER' THEN
            -- Make_Block_Full_Operation BA_STRG_REQS (update) / BA_OWNERSHIPS (insert), :GLOBAL.OWNERSHIP := 1,
            -- GO_BLOCK + CREATE_RECORD: the page shows a new ownership record; SAVE inserts it (BA_OWNERSHIPS_SAVE_ROW)
            P_OWNERSHIP := 'Y';
            P_MESSAGE := c_msg_enter_owner;
        ELSE
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_unknown_fun);
        END IF;
    END EXEC_FUNS;

    -- =========================================================================
    -- PACKAGE VERSION   (SELECT SPSS4120.PKG_VERSION FROM dual;)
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
    -- -- APEX-DA: BA_STRG_REQS.STRG_REQ_NBR.KEY-NEXT-ITEM -> DA "STRG_REQ_NBR WHEN-VALIDATE-ITEM" (new record only): FOS
    --    STRG_REQ_NBR_VALIDATE_ITEM; Y -> Submit EXECUTE_QUERY, M -> search dialog 412001 (LIST_VALUES).
    --    STRG_REQ_NBR.KEY-LISTVAL / REQ_NBR_LOV_BUT / PU SHOW_STG_REQ_LOV (LOV form LOV_BA_STRG_REQS) = page 0 SEARCH.
    -- -- APEX-DA: GOODS_ORIGIN_CD.POST-CHANGE / BA_STRG_REQS.WHEN-NEW-RECORD-INSTANCE (SET_TAB_PAGE_PROPERTY
    --    CG$M_TAB_1_PAGE_2 VISIBLE for 3) -> DA "GOODS_ORIGIN_CD POST-CHANGE" (one-line JavaScript, also on page load).
    -- -- APEX-DA: NTLY_CTRY_CD.WHEN-VALIDATE-ITEM (100 -> IMPR_NBR / IMPR_NBR2 entrable) -> DA "NTLY_CTRY_CD LOCK".
    -- -- APEX-DA: IMPR_NBR.WHEN-VALIDATE-ITEM (importer -> OWNER_NAME not entrable, else entrable + required) ->
    --    DA "IMPR_NBR LOCK" + validation "OWNERSHIPS_OWNER_NAME REQUIRED".
    -- -- APEX-DA: PU INIT_FORM / ENABLE_REQ_NBR / ENABLE_BUTTONS (navigable / enabled LOV buttons, REQ_STA_CD never
    --    entrable) -> Read Only conditions; the *2 LOV buttons -> Popup LOV items.
    -- -- APEX-DA: STRG_REQ_DT / OWN_DT / OWN_TRNFR_REF_DT / ORIGINAL_MFST_DT KEY-LISTVAL / KEY-F4 (INTRFACE.DISP_CALENDAR
    --    / DISP_DATE_CON) - Hijri text items with the placeholder of FORMS_APX.HIJRI_DATE_FORMAT (no calendar).
END SPSS4120;
/
SHOW ERRORS
