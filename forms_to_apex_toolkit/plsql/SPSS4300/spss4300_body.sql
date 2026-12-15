-- =============================================================================
-- Package body: SPSS4300   (matches spss4300_spec.sql - f345 standard)
-- Source form : SPSS4300.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 002
-- Author      : Claude Code     Created: 2026-12-05
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK (the page commits),
--        parameters named after their binds without I_ / IO_ / O_; page items P<page>_X -> P_X;
--        inside SQL every parameter is qualified with its member name; identifiers <= 30 bytes; no BOOLEAN in SQL.
-- Layout: CONSTANTS -> PRIVATE HELPERS -> f345 HELPERS -> BLOCK BA_OUT_REQS -> BLOCK BA_STRG_REQ_ITEMS
--         -> BLOCK BA_OUT_ITEMS -> FUNCTIONS -> VERSION -> UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only).
-- Status: NOT COMPILED.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS4300
AS
    -- ACTIVITY.ADD_ACTIVITY(18, 11, <type>, <key>): system object 18, subject 11 = out request
    -- types: 1 insert, 2 update, 3 delete, 4 to review, 5 reject, 7 accept, 8 correct
    c_activity_object  CONSTANT NUMBER := 18;
    c_subject_request  CONSTANT NUMBER := 11;
    -- the Forms PKEY dates use the session format of FORM.PRE-FORM (NLS_DATE_FORMAT 'YYYY/MM/DD HH24:MI:SS')
    c_key_date_format  CONSTANT VARCHAR2(30) := 'YYYY/MM/DD HH24:MI:SS';
    c_storage_accepted CONSTANT NUMBER := 4;       -- BA_STRG_REQS.REQ_STA_CD of an accepted storage request
    c_export           CONSTANT NUMBER := 3;       -- OUT_DIRECTION_CD 3: export (manifest / BL of the request)
    c_transhipment     CONSTANT NUMBER := 4;       -- OUT_DIRECTION_CD / STRG_DIRECTION_CD 4: transhipment
    c_transit          CONSTANT NUMBER := 6;       -- OUT_DIRECTION_CD 6: transit

    -- Forms texts (verbatim)
    c_msg_fiscal_year   CONSTANT VARCHAR2(200) := 'خطأ في احتساب بداية السنة المالية';
    c_msg_direction_4   CONSTANT VARCHAR2(300) :=
        'يجب أن يكون سبب الإخراج مسافنة لوجود طلبات تخزين مربوطة بطلب الإخراج والغرض من التخزين لها مسافنة';
    c_msg_bl_seq        CONSTANT VARCHAR2(200) := 'برجاء التأكد من رقم مسلسل البوليصه .. استخدم القائمه';
    -- PU CALL_STRG_REQ_NBR_LOV (the LOV form = the Popup LOV of STRG_REQ_NBR)
    c_msg_must_tranship CONSTANT VARCHAR2(200) := 'سبب الخروج يجب أن يكون مسافنة';
    c_msg_origin_export CONSTANT VARCHAR2(300) :=
        'سبب الخروج لا يجب أن يكون التصدير بينما جهة ورود البضاعة فى طلب التخزين من داخل المملكة';
    c_msg_origin_import CONSTANT VARCHAR2(300) :=
        'سبب الخروج لا يجب أن يكون ترسيم الاستيراد بينما جهة ورود البضاعة فى طلب التخزين من داخل المملكة';
    c_msg_origin_tranship CONSTANT VARCHAR2(300) :=
        'سبب الخروج لا يجب أن يكون المسافنة بينما جهة ورود البضاعة فى طلب التخزين من داخل المملكة';
    c_msg_origin_temp   CONSTANT VARCHAR2(300) :=
        'سبب الخروج لا يجب أن يكون دخول مؤقت بينما جهة ورود البضاعة فى طلب التخزين من داخل المملكة';
    c_msg_other_request CONSTANT VARCHAR2(200) := 'هذا الصنف تم إخراجه في طلب إخراج آخر برقم ';
    c_msg_vssl_item     CONSTANT VARCHAR2(200) := 'يجب أدخال صنف البوليصه , برجاء الأختيار من القائمه';
    c_msg_bl_item       CONSTANT VARCHAR2(200) := 'برجاء التأكد من مسلسل صنف البوليصه';
    c_msg_qty_balance   CONSTANT VARCHAR2(200) := 'يجب أن تكون الكمية المخرجة مساوية لرصيد الكمية في صنف التخزين';
    c_msg_qty_bl_item   CONSTANT VARCHAR2(200) := 'يجب أن تكون الكمية المخرجة مساوية لكمية صنف البوليصه';
    c_msg_wgt_balance   CONSTANT VARCHAR2(200) := 'يجب أن يكون الوزن المخرج مساويا لرصيد الوزن في صنف التخزين';
    c_msg_wgt_bl_item   CONSTANT VARCHAR2(200) := 'يجب أن يكون الوزن المخرج مساوي لوزن صنف البوليصه';
    c_msg_qty_required  CONSTANT VARCHAR2(200) := 'يجب إدخال الكمية المخرجة';
    c_msg_wgt_required  CONSTANT VARCHAR2(200) := 'يجب إدخال الوزن المخرج';
    c_msg_result_invalid CONSTANT VARCHAR2(200) := 'مسلسل صنف اعادة التغليف غير صحيح';   -- ON-ERROR OTI_RRI_FK
    c_msg_unknown_fun   CONSTANT VARCHAR2(200) := 'خطأ داخلي في أكواد الوظائف - إتصل بالمساندة الفنية';   -- EXECUTE_FUNCTION
    c_msg_module_unknown CONSTANT VARCHAR2(200) := 'الشاشة المطلوبة غير معرفة داخل نظام الأمن او انها غير فعالة';
    c_msg_delete_right  CONSTANT VARCHAR2(200) := 'ليس لديك صلاحية الحذف';      -- ON-ERROR 1031 / Delete Allowed
    c_msg_update_right  CONSTANT VARCHAR2(200) := 'ليس لديك صلاحية التعديل';    -- ON-ERROR 1031 / Update Allowed
    c_msg_insert_right  CONSTANT VARCHAR2(200) := 'ليس لديك صلاحية الادخال ';  -- ON-ERROR 1031 / Insert Allowed
    -- APEX-only texts (Forms: a silent FORM_TRIGGER_FAILURE, a disabled function or the commit message) - review at UAT
    c_msg_no_record     CONSTANT VARCHAR2(200) := 'لا يوجد طلب إخراج مفتوح، اختر الطلب أولاً';
    c_msg_record_open   CONSTANT VARCHAR2(200) := 'الطلب محفوظ بالفعل - استخدم مسح لإدخال طلب جديد';
    c_msg_no_item       CONSTANT VARCHAR2(200) := 'اختر صنف التخزين أولاً';
    c_msg_no_result     CONSTANT VARCHAR2(200) := 'اختر الصنف الناتج عن إعادة التغليف';
    c_msg_fun_disabled  CONSTANT VARCHAR2(200) := 'هذه الوظيفة غير متاحة للسجل الحالي';                      -- ADJ_FUNS
    c_msg_not_converted CONSTANT VARCHAR2(200) := ' غير محولة إلى APEX بعد';
    c_msg_ard_setting   CONSTANT VARCHAR2(200) := 'إعداد التقارير غير معرف: ';
    c_msg_saved         CONSTANT VARCHAR2(200) := 'تم الحفظ بنجاح';

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================

    -- ACTIVITY.ADD_ACTIVITY(18, 11, p_type, p_key) of CIC_LIB.pld -> ACTIVITY_DB with the f345 items (as SPSS4200)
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
    FUNCTION request_row (p_page_pk IN VARCHAR2) RETURN ba_out_reqs%ROWTYPE
    IS
        v_row ba_out_reqs%ROWTYPE;
    BEGIN
        IF p_page_pk IS NOT NULL THEN
            SELECT otrq.* INTO v_row FROM ba_out_reqs otrq
             WHERE otrq.ROWID = CHARTOROWID(FORMS_APX.ROWID_FROM_URL(p_page_pk));
        END IF;
        RETURN v_row;
    EXCEPTION
        WHEN NO_DATA_FOUND OR VALUE_ERROR OR SYS_INVALID_ROWID THEN
            RETURN v_row;
    END request_row;

    -- the open request, refused when none (functions, DML)
    FUNCTION open_request (p_page_pk IN VARCHAR2) RETURN ba_out_reqs%ROWTYPE
    IS
        v_row ba_out_reqs%ROWTYPE := request_row(p_page_pk);
    BEGIN
        IF v_row.out_req_nbr IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_record);
        END IF;
        RETURN v_row;
    END open_request;

    -- the storage item of the page (P4300_ITEM_ROW_ID); NULL row when none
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

    -- an out item (grid ROW_ID); NULL row for a new row or a row already deleted
    FUNCTION out_item_row (p_row_id IN VARCHAR2) RETURN ba_out_items%ROWTYPE
    IS
        v_row ba_out_items%ROWTYPE;
    BEGIN
        IF p_row_id IS NOT NULL THEN
            SELECT oti.* INTO v_row FROM ba_out_items oti WHERE oti.ROWID = CHARTOROWID(p_row_id);
        END IF;
        RETURN v_row;
    EXCEPTION
        WHEN NO_DATA_FOUND OR VALUE_ERROR OR SYS_INVALID_ROWID THEN
            RETURN v_row;
    END out_item_row;

    -- PKEY of the request: PORT_CD!OUT_REQ_NBR!OUT_REQ_DT
    FUNCTION request_key (p_req IN ba_out_reqs%ROWTYPE) RETURN VARCHAR2
    IS
    BEGIN
        RETURN p_req.port_cd || '!' || p_req.out_req_nbr || '!' || TO_CHAR(p_req.out_req_dt, c_key_date_format);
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

    -- PU SET_OUT_ORDER_STATUS: the queried request editable (direction, owner, remarks, storage item, out items)
    FUNCTION request_editable (p_req IN ba_out_reqs%ROWTYPE, p_job_id IN NUMBER, p_user_type IN NUMBER) RETURN BOOLEAN
    IS
    BEGIN
        IF p_req.out_req_nbr IS NULL THEN
            RETURN TRUE;                                     -- new record
        END IF;
        RETURN (p_req.req_sta_cd IN (1, 3) AND (p_user_type = 3 OR p_job_id IN (1, 2)))
            OR (p_req.req_sta_cd = 2 AND p_job_id IN (1, 2));
    END request_editable;

    -- BA_OUT_REQS.WHEN-NEW-RECORD-INSTANCE: a delivery order (SEA_DLVY_ITEMS) of the request
    FUNCTION request_delivered (p_req IN ba_out_reqs%ROWTYPE) RETURN BOOLEAN
    IS
        v_cnt NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_cnt FROM sea_dlvy_items sdi
         WHERE sdi.port_cd = p_req.port_cd AND sdi.exit_req_nbr = p_req.out_req_nbr
           AND sdi.exit_req_dt = p_req.out_req_dt AND ROWNUM = 1;
        RETURN v_cnt > 0;
    END request_delivered;

    -- BA_OUT_ITEMS of the request (p_item NULL row: any; else of that storage item)
    FUNCTION request_out_items (p_req IN ba_out_reqs%ROWTYPE, p_item IN ba_strg_req_items%ROWTYPE) RETURN NUMBER
    IS
        v_cnt NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_cnt FROM ba_out_items oti
         WHERE oti.port_cd = p_req.port_cd AND oti.out_req_nbr = p_req.out_req_nbr AND oti.out_req_dt = p_req.out_req_dt
           AND (p_item.strd_item_seq IS NULL
                OR (oti.strg_req_nbr = p_item.strg_req_nbr AND oti.strg_req_dt = p_item.strg_req_dt
                    AND oti.strd_item_seq = p_item.strd_item_seq))
           AND ROWNUM = 1;
        RETURN v_cnt;
    END request_out_items;

    -- PRE-BLOCK / WHEN-VALIDATE-RECORD: REQ_STA_CD of the repackaging request of the storage item (-1: not attached;
    -- NULL: attached to a request without status)
    FUNCTION repackaging_status (p_item IN ba_strg_req_items%ROWTYPE) RETURN NUMBER
    IS
        v_sta NUMBER;
    BEGIN
        IF p_item.repkg_req_nbr IS NULL THEN
            RETURN -1;
        END IF;
        SELECT reprq.req_sta_cd INTO v_sta FROM ba_repkg_reqs reprq
         WHERE reprq.port_cd = p_item.port_cd AND reprq.repkg_req_nbr = p_item.repkg_req_nbr
           AND reprq.repkg_req_dt = p_item.repkg_req_dt;
        RETURN v_sta;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN -1;
    END repackaging_status;

    -- PRE-BLOCK :GLOBAL.QTY_ITEM / WGT_ITEM: the balance an out item takes from (a result of a repackaged item, else the
    -- storage item itself); NULL when the result does not exist
    PROCEDURE available_balance (p_item      IN  ba_strg_req_items%ROWTYPE,
                                 p_rsltd_seq IN  NUMBER,
                                 p_qty       OUT NUMBER,
                                 p_wgt       OUT NUMBER)
    IS
    BEGIN
        IF repackaging_status(p_item) = -1 THEN
            p_qty := p_item.pkgs_qty_balc;
            p_wgt := p_item.pkgs_wgt_balc;
        ELSE
            SELECT MAX(rri.rsltd_qty_balc), MAX(rri.rsltd_wgt_balc) INTO p_qty, p_wgt FROM ba_rpkg_rsltd_items rri
             WHERE rri.port_cd = p_item.port_cd AND rri.strg_req_nbr = p_item.strg_req_nbr
               AND rri.strg_req_dt = p_item.strg_req_dt AND rri.strd_item_seq = p_item.strd_item_seq
               AND rri.rsltd_item_seq = p_rsltd_seq;
        END IF;
    END available_balance;

    -- WHEN-VALIDATE-RECORD / WHEN-REMOVE-RECORD (COPY into :GLOBAL.QTY_ITEM / WGT_ITEM): the balance moves by -p_qty / -p_wgt
    PROCEDURE take_balance (p_item      IN ba_strg_req_items%ROWTYPE,
                            p_rsltd_seq IN NUMBER,
                            p_qty       IN NUMBER,
                            p_wgt       IN NUMBER)
    IS
    BEGIN
        IF NVL(p_qty, 0) = 0 AND NVL(p_wgt, 0) = 0 THEN
            RETURN;
        END IF;
        IF p_rsltd_seq IS NULL THEN
            UPDATE ba_strg_req_items sri
               SET sri.pkgs_qty_balc = sri.pkgs_qty_balc - NVL(p_qty, 0), sri.pkgs_wgt_balc = sri.pkgs_wgt_balc - NVL(p_wgt, 0)
             WHERE sri.port_cd = p_item.port_cd AND sri.strg_req_nbr = p_item.strg_req_nbr
               AND sri.strg_req_dt = p_item.strg_req_dt AND sri.strd_item_seq = p_item.strd_item_seq;
        ELSE
            UPDATE ba_rpkg_rsltd_items rri
               SET rri.rsltd_qty_balc = rri.rsltd_qty_balc - NVL(p_qty, 0),
                   rri.rsltd_wgt_balc = rri.rsltd_wgt_balc - NVL(p_wgt, 0)
             WHERE rri.port_cd = p_item.port_cd AND rri.strg_req_nbr = p_item.strg_req_nbr
               AND rri.strg_req_dt = p_item.strg_req_dt AND rri.strd_item_seq = p_item.strd_item_seq
               AND rri.rsltd_item_seq = p_rsltd_seq;
        END IF;
    END take_balance;

    -- VSSL_BL_ITEMS ACTL_QTY / ACTL_WGT of the BL item of an export request (found = FALSE when none)
    PROCEDURE bl_item_actuals (p_req      IN  ba_out_reqs%ROWTYPE,
                               p_item_seq IN  NUMBER,
                               p_qty      OUT NUMBER,
                               p_wgt      OUT NUMBER,
                               p_found    OUT BOOLEAN)
    IS
    BEGIN
        SELECT vbi.actl_qty, vbi.actl_wgt INTO p_qty, p_wgt FROM vssl_bl_items vbi
         WHERE vbi.port_cd = p_req.port_cd AND vbi.mfst_type = p_req.mfst_type AND vbi.mfst_nbr = p_req.mfst_nbr
           AND vbi.mfst_dt = p_req.mfst_dt AND vbi.bl_seq = p_req.bl_seq AND vbi.item_seq = p_item_seq;
        p_found := TRUE;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            p_found := FALSE;
    END bl_item_actuals;

    -- the item of the page for an out item save (refused when none / not of the port of the request)
    FUNCTION page_item (p_req IN ba_out_reqs%ROWTYPE, p_item_row_id IN VARCHAR2) RETURN ba_strg_req_items%ROWTYPE
    IS
        v_item ba_strg_req_items%ROWTYPE := item_row(p_item_row_id);
    BEGIN
        IF v_item.strd_item_seq IS NULL OR v_item.port_cd <> p_req.port_cd THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_item);
        END IF;
        RETURN v_item;
    END page_item;

    -- BA_OUT_ITEMS.WHEN-NEW-RECORD-INSTANCE: a delivery (SEA_DLVY_ITEMS), transhipment (TRANSHP_ITEMS, direction 4) or
    -- transit (TRNST_SHPMNTS, direction 6) of the out item -> no update / delete
    FUNCTION out_item_moved (p_req IN ba_out_reqs%ROWTYPE, p_item IN ba_strg_req_items%ROWTYPE,
                             p_oti IN ba_out_items%ROWTYPE) RETURN BOOLEAN
    IS
        v_cnt NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_cnt FROM sea_dlvy_items sdi
         WHERE sdi.port_cd = p_oti.port_cd AND sdi.exit_req_nbr = p_oti.out_req_nbr
           AND sdi.exit_req_dt = p_oti.out_req_dt AND sdi.out_item_seq = p_oti.out_item_seq;
        IF v_cnt > 0 THEN
            RETURN TRUE;
        END IF;
        IF p_req.out_direction_cd = c_transhipment THEN
            SELECT COUNT(*) INTO v_cnt FROM transhp_items tri, vssl_bl_items vbi
             WHERE vbi.port_cd = p_item.port_cd AND vbi.mfst_type = p_item.mfst_type AND vbi.mfst_nbr = p_item.mfst_nbr
               AND vbi.mfst_dt = p_item.mfst_dt AND vbi.bl_seq = p_item.bl_seq AND vbi.item_seq = p_item.bl_item_seq
               AND tri.port_cd = vbi.port_cd AND tri.mfst_type = vbi.mfst_type AND tri.mfst_nbr = vbi.mfst_nbr
               AND tri.mfst_dt = vbi.mfst_dt AND tri.bl_seq = vbi.bl_seq AND tri.item_seq = vbi.item_seq;
        ELSIF p_req.out_direction_cd = c_transit THEN
            SELECT COUNT(*) INTO v_cnt FROM trnst_shpmnts trs, vssl_bl_items vbi
             WHERE vbi.port_cd = p_item.port_cd AND vbi.mfst_type = p_item.mfst_type AND vbi.mfst_nbr = p_item.mfst_nbr
               AND vbi.mfst_dt = p_item.mfst_dt AND vbi.bl_seq = p_item.bl_seq AND vbi.item_seq = p_item.bl_item_seq
               AND trs.sdp_port_cd = vbi.port_cd AND trs.vssl_mfst_type = vbi.mfst_type AND trs.vssl_mfst_nbr = vbi.mfst_nbr
               AND trs.vssl_mfst_dt = vbi.mfst_dt AND trs.vssl_bl_seq = vbi.bl_seq AND trs.vssl_item_seq = vbi.item_seq;
        END IF;
        RETURN v_cnt > 0;
    END out_item_moved;

    -- TMPLT EXECUTE_FUNCTION: the module of the function (SC_SYSTEM_OBJECTS.FUN_MODULE, SYS_TYPE 5 form / 6 report)
    -- (as SPSS4200.called_module)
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

    -- APEX_PAGE.GET_URL of a page with the page items P<page>_<name> that exist on that page (as SPSS4200.page_url)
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

    -- REP.Run_Product of TMPLT EXECUTE_FUNCTION -> ardpdf link of <REPORT>_ARD.ARD_<REPORT> (as SPSS4200.ard_link)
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

    -- PU ADJ_FUNS (TMPLT.DISABLE_ALL_FUNS, then ENABLE_FUN by status, goods origin of the storage request of the item
    -- shown, export declaration and delivery) -> comma list
    FUNCTION allowed_functions (p_req IN ba_out_reqs%ROWTYPE, p_item IN ba_strg_req_items%ROWTYPE) RETURN VARCHAR2
    IS
        v_list   VARCHAR2(1000);
        v_origin NUMBER := 1;                       -- GOODS_ORIGIN NUMBER := 1 (no storage item: OPEN_OUT_ITEMS)
        PROCEDURE enable (p_code IN VARCHAR2) IS
        BEGIN
            v_list := v_list || CASE WHEN v_list IS NOT NULL THEN ',' END || p_code;
        END enable;
    BEGIN
        IF p_req.out_req_nbr IS NULL THEN           -- GET_RECORD_PROPERTY not CHANGED / QUERY
            RETURN NULL;
        END IF;
        IF p_item.strg_req_nbr IS NOT NULL THEN
            SELECT NVL(MAX(bsr.goods_origin_cd), 1) INTO v_origin FROM ba_strg_reqs bsr
             WHERE bsr.port_cd = p_req.port_cd AND bsr.strg_req_nbr = p_item.strg_req_nbr
               AND bsr.strg_req_dt = p_item.strg_req_dt;
        END IF;
        IF v_origin = 1 THEN
            enable('OPEN_OUT_ITEMS');
        ELSE
            enable('OPEN_IN_ITEMS');
        END IF;
        IF p_req.req_sta_cd IN (1, 3) THEN
            enable('TRNFR2REVIEW');
            enable('DEL_ALL');
            IF p_item.strg_req_nbr IS NOT NULL THEN
                enable('OUT_ALL');
                enable('OUT_SELECTED_ITEMS');
            END IF;
        ELSIF p_req.req_sta_cd = 2 THEN
            enable('REJECT_REQ');
            enable('ACCEPT_REQ');
        ELSIF p_req.req_sta_cd = 4 THEN
            -- RELEAS_EXP_DCLT (direction 3, declaration DCLTN_STA_CD 2 / DCLTN_STOP 1) not converted - spec D9
            enable('PRINT_REQ');
            IF NOT request_delivered(p_req) AND NVL(p_req.out_direction_cd, 0) <> c_export THEN
                enable('CRRCT_REQ');
            END IF;
        END IF;
        RETURN v_list;
    END allowed_functions;

    -- PU CHK_AGNT_INV (PRE-INSERT): the shipping agent of the bonded area may not have an unpaid invoice older than the
    -- free period (GNRL customs settings ACTIVE_FEES_OLD_BND, SHPG_NBR_JIS / SHPG_NBR_KAS, BOUND_INV_FREE_PRIOD)
    PROCEDURE check_agent_invoices (p_port_cd       IN  NUMBER,
                                    p_shpg_agnt_nbr OUT NUMBER,
                                    p_coll_ordr_sta OUT NUMBER)
    IS
        v_days    NUMBER;
        v_recs    NUMBER;
        v_ivr_nbr NUMBER;
        v_nbr     NUMBER;
        v_dt      DATE;
        v_ctgry   NUMBER;
        v_amt     NUMBER;
    BEGIN
        IF NVL(gnrl.get_customs_setting('ACTIVE_FEES_OLD_BND', 18), 0) <> 1 THEN
            RETURN;
        END IF;
        IF gnrl.get_customs_setting('PORT_CD', 999) = 10 THEN
            p_shpg_agnt_nbr := gnrl.get_customs_setting('SHPG_NBR_JIS', 18);
        ELSIF gnrl.get_customs_setting('PORT_CD', 999) = 30 THEN
            p_shpg_agnt_nbr := gnrl.get_customs_setting('SHPG_NBR_KAS', 18);
        END IF;
        p_coll_ordr_sta := 1;
        IF p_shpg_agnt_nbr IS NULL THEN
            RETURN;
        END IF;
        v_days := NVL(gnrl.get_customs_setting('BOUND_INV_FREE_PRIOD', 999), 5);
        SELECT COUNT(*) INTO v_recs FROM ba_out_reqs s, coll_orders o
         WHERE s.shpg_agnt_nbr = p_shpg_agnt_nbr AND s.ivr_nbr IS NOT NULL AND NVL(o.coll_ordr_sta, 1) = 1
           AND o.ivr_nbr = s.ivr_nbr AND o.port_cd = s.port_cd
           AND hijdate_db.hij_date_diff_in_days(o.coll_ordr_dt, hijdate_db.cur_hij_date) >= v_days;
        IF v_recs = 0 THEN
            RETURN;
        END IF;
        SELECT x.ivr_nbr, x.coll_ordr_nbr, x.coll_ordr_dt, x.coll_ordr_ctgry INTO v_ivr_nbr, v_nbr, v_dt, v_ctgry
          FROM (SELECT o.ivr_nbr, o.coll_ordr_nbr, o.coll_ordr_dt, o.coll_ordr_ctgry FROM ba_out_reqs s, coll_orders o
                 WHERE s.shpg_agnt_nbr = p_shpg_agnt_nbr AND s.ivr_nbr IS NOT NULL AND NVL(o.coll_ordr_sta, 1) = 1
                   AND hijdate_db.hij_date_diff_in_days(o.coll_ordr_dt, hijdate_db.cur_hij_date) >= v_days
                   AND s.ivr_nbr = o.ivr_nbr AND s.port_cd = o.port_cd) x
         WHERE ROWNUM = 1;
        BEGIN
            SELECT SUM(d.amt) INTO v_amt FROM coll_order_dtls d
             WHERE d.port_cd = p_port_cd AND d.coll_ordr_nbr = v_nbr AND d.coll_ordr_dt = v_dt AND d.coll_ordr_ctgry = v_ctgry;
        EXCEPTION
            WHEN OTHERS THEN
                v_amt := NULL;
        END;
        FORMS_APX.FORM_TRIGGER_FAILURE('لا يمكن إنشاء المذكرة لوجود' || ' ' || 'فاتورة مستحقة برقم' || ' ' || v_ivr_nbr || ' '
                                       || 'بقيمة' || ' ' || v_amt || ' ' || 'ريال' || ' '
                                       || 'نأمل منكم المبادرة بالسداد لاستكمال رفع المذكرة');
    END check_agent_invoices;

    -- 18-191 / 18-192 of PRE-INSERT / PRE-UPDATE (the owner of the request)
    PROCEDURE check_owner (p_direction IN NUMBER, p_impr_nbr IN NUMBER, p_owner IN VARCHAR2, p_insert IN BOOLEAN)
    IS
    BEGIN
        IF p_direction = 1 AND p_impr_nbr IS NULL THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 191);
        END IF;
        -- PRE-INSERT: not for export (the owner becomes '-'); PRE-UPDATE: every direction
        IF (NOT p_insert OR NVL(p_direction, 0) <> c_export) AND p_impr_nbr IS NULL AND p_owner IS NULL THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 192);
        END IF;
    END check_owner;

    -- PU CHECK_MOVING_BL (ACCEPT_REQ, direction 4 / 6): the BL items of the out items leave the bonded area
    -- (ITEM_STA_CD 4 -> 1, STRG_LOC_CD 3 transhipment / 4 transit; BL_STA_CD 7 -> 35 / 7 when no item stays with 4).
    -- Forms ends with WHEN OTHERS THEN NULL: kept (spec D10).
    PROCEDURE check_moving_bl (p_req IN ba_out_reqs%ROWTYPE, p_item IN ba_strg_req_items%ROWTYPE)
    IS
        v_loc NUMBER;
        v_sta NUMBER;
    BEGIN
        IF p_item.bl_seq IS NULL THEN
            RETURN;
        END IF;
        IF p_req.out_direction_cd = c_transhipment THEN
            v_loc := 3;
            v_sta := 35;
        ELSIF p_req.out_direction_cd = c_transit THEN
            v_loc := 4;
            v_sta := 7;
        ELSE
            RETURN;                                          -- 18-189: never reached, ACCEPT_REQ calls it for 4 / 6 only
        END IF;
        FOR i IN (SELECT sri.port_cd, sri.mfst_type, sri.mfst_nbr, sri.mfst_dt, sri.bl_seq, sri.bl_item_seq
                    FROM ba_strg_req_items sri, ba_out_items oti
                   WHERE oti.port_cd = p_req.port_cd AND oti.out_req_nbr = p_req.out_req_nbr
                     AND oti.out_req_dt = p_req.out_req_dt AND oti.strg_req_nbr = sri.strg_req_nbr
                     AND oti.strg_req_dt = sri.strg_req_dt AND oti.strd_item_seq = sri.strd_item_seq
                     AND sri.port_cd = oti.port_cd) LOOP
            UPDATE vssl_bl_items vbi SET vbi.item_sta_cd = 1, vbi.strg_loc_cd = v_loc
             WHERE vbi.port_cd = i.port_cd AND vbi.mfst_type = i.mfst_type AND vbi.mfst_nbr = i.mfst_nbr
               AND vbi.mfst_dt = i.mfst_dt AND vbi.bl_seq = i.bl_seq AND vbi.item_seq = i.bl_item_seq AND vbi.item_sta_cd = 4;
            UPDATE vssl_bls vb SET vb.bl_sta_cd = v_sta, vb.strg_loc_cd = v_loc
             WHERE vb.port_cd = i.port_cd AND vb.mfst_type = i.mfst_type AND vb.mfst_nbr = i.mfst_nbr
               AND vb.mfst_dt = i.mfst_dt AND vb.bl_seq = i.bl_seq AND vb.bl_sta_cd = 7
               AND NOT EXISTS (SELECT 1 FROM vssl_bl_items vbi
                                WHERE vbi.port_cd = vb.port_cd AND vbi.mfst_type = vb.mfst_type AND vbi.mfst_nbr = vb.mfst_nbr
                                  AND vbi.mfst_dt = vb.mfst_dt AND vbi.bl_seq = vb.bl_seq AND vbi.item_sta_cd = 4);
        END LOOP;
    EXCEPTION
        WHEN OTHERS THEN
            NULL;   -- SUGGESTION: Forms hides every error of the BL update; log it at least
    END check_moving_bl;

    -- PU UNCHECK_MOVING_BL (CRRCT_REQ, direction 4 / 6): the BL items back (ITEM_STA_CD 1 -> 4; BL_STA_CD 35 / 1 -> 7 for
    -- transhipment, 1 for transit when an item has 4 again). WHEN OTHERS THEN NULL as Forms.
    PROCEDURE uncheck_moving_bl (p_req IN ba_out_reqs%ROWTYPE)
    IS
        v_sta NUMBER := CASE p_req.out_direction_cd WHEN c_transhipment THEN 7 WHEN c_transit THEN 1 END;
    BEGIN
        FOR i IN (SELECT sri.port_cd, sri.mfst_type, sri.mfst_nbr, sri.mfst_dt, sri.bl_seq, sri.bl_item_seq
                    FROM ba_strg_req_items sri, ba_out_items oti
                   WHERE oti.port_cd = p_req.port_cd AND oti.out_req_nbr = p_req.out_req_nbr
                     AND oti.out_req_dt = p_req.out_req_dt AND oti.strg_req_nbr = sri.strg_req_nbr
                     AND oti.strg_req_dt = sri.strg_req_dt AND oti.strd_item_seq = sri.strd_item_seq
                     AND sri.port_cd = oti.port_cd) LOOP
            UPDATE vssl_bl_items vbi SET vbi.item_sta_cd = 4
             WHERE vbi.port_cd = i.port_cd AND vbi.mfst_type = i.mfst_type AND vbi.mfst_nbr = i.mfst_nbr
               AND vbi.mfst_dt = i.mfst_dt AND vbi.bl_seq = i.bl_seq AND vbi.item_seq = i.bl_item_seq AND vbi.item_sta_cd = 1;
            UPDATE vssl_bls vb SET vb.bl_sta_cd = v_sta
             WHERE vb.port_cd = i.port_cd AND vb.mfst_type = i.mfst_type AND vb.mfst_nbr = i.mfst_nbr
               AND vb.mfst_dt = i.mfst_dt AND vb.bl_seq = i.bl_seq AND vb.bl_sta_cd IN (35, 1)
               AND EXISTS (SELECT 1 FROM vssl_bl_items vbi
                            WHERE vbi.port_cd = vb.port_cd AND vbi.mfst_type = vb.mfst_type AND vbi.mfst_nbr = vb.mfst_nbr
                              AND vbi.mfst_dt = vb.mfst_dt AND vbi.bl_seq = vb.bl_seq AND vbi.item_sta_cd = 4);
        END LOOP;
    EXCEPTION
        WHEN OTHERS THEN
            NULL;   -- SUGGESTION: as check_moving_bl
    END uncheck_moving_bl;

    -- next OUT_ITEM_SEQ of the request (BA_OUT_ITEMS.PRE-INSERT / OUT_ALL_ITEMS_PROC: 1 for the first, else MAX + 1)
    FUNCTION next_out_item_seq (p_req IN ba_out_reqs%ROWTYPE) RETURN NUMBER
    IS
        v_seq NUMBER;
    BEGIN
        SELECT NVL(MAX(oti.out_item_seq), 0) + 1 INTO v_seq FROM ba_out_items oti
         WHERE oti.port_cd = p_req.port_cd AND oti.out_req_nbr = p_req.out_req_nbr AND oti.out_req_dt = p_req.out_req_dt;
        RETURN v_seq;
    END next_out_item_seq;

    -- PU OUT_ALL_ITEMS_PROC (p_item_seq NULL) / OUT_SELECTED_ITEMS_PROC (p_item_seq = the item shown, spec D4): an out
    -- item for each item of the storage request with a balance (not repackaged) and for each result of an accepted
    -- repackaging with a balance; the balances become 0
    PROCEDURE out_items_of_request (p_req IN ba_out_reqs%ROWTYPE, p_item IN ba_strg_req_items%ROWTYPE,
                                    p_item_seq IN NUMBER)
    IS
        v_seq NUMBER;                                       -- private function not called inside SQL
    BEGIN
        FOR r IN (SELECT sri.ROWID rid, sri.* FROM ba_strg_req_items sri
                   WHERE sri.port_cd = p_req.port_cd AND sri.strg_req_nbr = p_item.strg_req_nbr
                     AND sri.strg_req_dt = p_item.strg_req_dt AND sri.repkg_req_nbr IS NULL AND sri.repkg_req_dt IS NULL
                     AND (p_item_seq IS NULL OR sri.strd_item_seq = p_item_seq)
                     AND (sri.pkgs_qty_balc <> 0 OR sri.pkgs_wgt_balc <> 0)) LOOP
            v_seq := next_out_item_seq(p_req);
            INSERT INTO ba_out_items (port_cd, out_req_nbr, out_req_dt, out_item_seq, strg_req_nbr, strg_req_dt,
                                      strd_item_seq, rsltd_item_seq, out_pkgs_qty, out_item_rmrks, out_pkgs_wgt)
            VALUES (p_req.port_cd, p_req.out_req_nbr, p_req.out_req_dt, v_seq, r.strg_req_nbr,
                    r.strg_req_dt, r.strd_item_seq, NULL, r.pkgs_qty_balc, NULL, r.pkgs_wgt_balc);
            UPDATE ba_strg_req_items sri SET sri.pkgs_qty_balc = 0, sri.pkgs_wgt_balc = 0 WHERE sri.ROWID = r.rid;
        END LOOP;
        FOR r IN (SELECT rri.ROWID rid, rri.strg_req_nbr, rri.strg_req_dt, rri.strd_item_seq, rri.rsltd_item_seq,
                         rri.rsltd_qty_balc, rri.rsltd_wgt_balc
                    FROM ba_rpkg_rsltd_items rri, ba_strg_req_items sri, ba_repkg_reqs reprq
                   WHERE rri.port_cd = sri.port_cd AND rri.strg_req_nbr = sri.strg_req_nbr
                     AND rri.strg_req_dt = sri.strg_req_dt AND rri.strd_item_seq = sri.strd_item_seq
                     AND sri.port_cd = reprq.port_cd AND sri.repkg_req_nbr = reprq.repkg_req_nbr
                     AND sri.repkg_req_dt = reprq.repkg_req_dt AND reprq.req_sta_cd = 4
                     AND sri.port_cd = p_req.port_cd AND sri.strg_req_nbr = p_item.strg_req_nbr
                     AND sri.strg_req_dt = p_item.strg_req_dt
                     AND (p_item_seq IS NULL OR sri.strd_item_seq = p_item_seq)
                     AND (rri.rsltd_qty_balc <> 0 OR rri.rsltd_wgt_balc <> 0)) LOOP
            v_seq := next_out_item_seq(p_req);
            INSERT INTO ba_out_items (port_cd, out_req_nbr, out_req_dt, out_item_seq, strg_req_nbr, strg_req_dt,
                                      strd_item_seq, rsltd_item_seq, out_pkgs_qty, out_item_rmrks, out_pkgs_wgt)
            VALUES (p_req.port_cd, p_req.out_req_nbr, p_req.out_req_dt, v_seq, r.strg_req_nbr,
                    r.strg_req_dt, r.strd_item_seq, r.rsltd_item_seq, r.rsltd_qty_balc, NULL, r.rsltd_wgt_balc);
            UPDATE ba_rpkg_rsltd_items rri SET rri.rsltd_qty_balc = 0, rri.rsltd_wgt_balc = 0 WHERE rri.ROWID = r.rid;
        END LOOP;
    END out_items_of_request;

    -- PU DEL_ALL_ITEMS_PROC: the out items of the request without a delivery are deleted, their quantity / weight back
    PROCEDURE delete_out_items (p_req IN ba_out_reqs%ROWTYPE)
    IS
    BEGIN
        FOR r IN (SELECT oti.ROWID rid, oti.* FROM ba_out_items oti
                   WHERE oti.port_cd = p_req.port_cd AND oti.out_req_nbr = p_req.out_req_nbr
                     AND oti.out_req_dt = p_req.out_req_dt
                     AND NOT EXISTS (SELECT 1 FROM sea_dlvy_items sdi
                                      WHERE sdi.port_cd = oti.port_cd AND sdi.exit_req_nbr = oti.out_req_nbr
                                        AND sdi.exit_req_dt = oti.out_req_dt AND sdi.out_item_seq = oti.out_item_seq)) LOOP
            IF r.rsltd_item_seq IS NULL THEN
                UPDATE ba_strg_req_items sri
                   SET sri.pkgs_qty_balc = sri.pkgs_qty_balc + NVL(r.out_pkgs_qty, 0),
                       sri.pkgs_wgt_balc = sri.pkgs_wgt_balc + NVL(r.out_pkgs_wgt, 0)
                 WHERE sri.port_cd = r.port_cd AND sri.strg_req_nbr = r.strg_req_nbr AND sri.strg_req_dt = r.strg_req_dt
                   AND sri.strd_item_seq = r.strd_item_seq;
            ELSE
                UPDATE ba_rpkg_rsltd_items rri
                   SET rri.rsltd_qty_balc = rri.rsltd_qty_balc + NVL(r.out_pkgs_qty, 0),
                       rri.rsltd_wgt_balc = rri.rsltd_wgt_balc + NVL(r.out_pkgs_wgt, 0)
                 WHERE rri.port_cd = r.port_cd AND rri.strg_req_nbr = r.strg_req_nbr AND rri.strg_req_dt = r.strg_req_dt
                   AND rri.strd_item_seq = r.strd_item_seq AND rri.rsltd_item_seq = r.rsltd_item_seq;
            END IF;
            DELETE FROM ba_out_items oti WHERE oti.ROWID = r.rid;
        END LOOP;
    END delete_out_items;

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
        P_PAGE_PK := FORMS_APX.ROWID_FROM_URL(P_PAGE_PK);   -- URL-safe ROWID of page 430001 -> ROWID
        SELECT COUNT(*) INTO v_cnt FROM ba_out_reqs otrq WHERE otrq.ROWID = CHARTOROWID(P0_PAGE_PK_CHECK.P_PAGE_PK);
        IF v_cnt = 0 THEN
            P_PAGE_PK := NULL;
        END IF;
    EXCEPTION
        WHEN OTHERS THEN   -- not a ROWID (ORA-01410)
            P_PAGE_PK := NULL;
    END P0_PAGE_PK_CHECK;

    -- =========================================================================
    -- BLOCK BA_OUT_REQS
    -- =========================================================================

    PROCEDURE WHEN_CREATE_RECORD (P_CURR_PORT_CD    IN     NUMBER,
                                  P_PORT_CD            OUT NUMBER,
                                  P_OUT_REQ_DT         OUT VARCHAR2,
                                  P_L_SDP_PORT_NAME    OUT VARCHAR2)
    IS
    BEGIN
        -- WHEN-NEW-RECORD-INSTANCE: port NULL / 99 -> PORT_CD entrable (Read Only condition of the page item)
        IF P_CURR_PORT_CD IS NOT NULL AND P_CURR_PORT_CD <> 99 THEN
            P_PORT_CD := P_CURR_PORT_CD;
            P_L_SDP_PORT_NAME := port_name(P_CURR_PORT_CD);
        END IF;
        P_OUT_REQ_DT := FORMS_APX.HIJRI_TEXT(FORMS_APX.CUR_HIJ_DATE);   -- OUT_REQ_DT today
    END WHEN_CREATE_RECORD;

    PROCEDURE POST_QUERY (P_PORT_CD           IN     NUMBER,
                          P_L_SDP_PORT_NAME      OUT VARCHAR2)
    IS
    BEGIN
        P_L_SDP_PORT_NAME := port_name(P_PORT_CD);
    END POST_QUERY;

    FUNCTION BA_OUT_REQS_IS_READ_ONLY (P_PAGE_PK   IN VARCHAR2,
                                       P_JOB_ID    IN NUMBER,
                                       P_USER_TYPE IN NUMBER)
       RETURN BOOLEAN
    IS
    BEGIN
        RETURN NOT request_editable(request_row(P_PAGE_PK), P_JOB_ID, P_USER_TYPE);
    END BA_OUT_REQS_IS_READ_ONLY;

    FUNCTION OWNER_IS_READ_ONLY (P_PAGE_PK   IN VARCHAR2,
                                 P_JOB_ID    IN NUMBER,
                                 P_USER_TYPE IN NUMBER)
       RETURN BOOLEAN
    IS
        v_req ba_out_reqs%ROWTYPE := request_row(P_PAGE_PK);
    BEGIN
        IF v_req.out_req_nbr IS NULL THEN
            RETURN FALSE;                                     -- new record: entrable
        END IF;
        IF NOT request_editable(v_req, P_JOB_ID, P_USER_TYPE) OR request_delivered(v_req) THEN
            RETURN TRUE;
        END IF;
        -- OUT_DIRECTION_CD.WHEN-VALIDATE-ITEM: export -> owner / importer not entrable (the direction itself stays)
        RETURN FALSE;
    END OWNER_IS_READ_ONLY;

    FUNCTION MANIFEST_IS_READ_ONLY (P_PAGE_PK   IN VARCHAR2,
                                    P_JOB_ID    IN NUMBER,
                                    P_USER_TYPE IN NUMBER)
       RETURN BOOLEAN
    IS
        v_req ba_out_reqs%ROWTYPE := request_row(P_PAGE_PK);
    BEGIN
        IF v_req.out_req_nbr IS NULL THEN
            RETURN FALSE;                                     -- new record: the direction decides (spec D6)
        END IF;
        RETURN NOT (v_req.out_direction_cd = c_export AND v_req.req_sta_cd = 1
                    AND request_editable(v_req, P_JOB_ID, P_USER_TYPE));
    END MANIFEST_IS_READ_ONLY;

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

    FUNCTION OUT_REQ_NBR_VALIDATION (P_PORT_CD     IN NUMBER,
                                     P_OUT_REQ_NBR IN NUMBER)
       RETURN VARCHAR2
    IS
        v_cnt NUMBER;
    BEGIN
        IF P_OUT_REQ_NBR IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(*) INTO v_cnt FROM ba_out_reqs otrq
         WHERE otrq.port_cd = OUT_REQ_NBR_VALIDATION.P_PORT_CD AND otrq.out_req_nbr = OUT_REQ_NBR_VALIDATION.P_OUT_REQ_NBR;
        IF v_cnt = 0 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 405);            -- STR.DISPARBMSG(18, 405, 'INFORMATION') + failure
        END IF;
        RETURN NULL;
    END OUT_REQ_NBR_VALIDATION;

    PROCEDURE OUT_REQ_NBR_VALIDATE_ITEM (P_PORT_CD        IN     NUMBER,
                                         P_OUT_REQ_NBR    IN     NUMBER,
                                         P_OUT_REQ_EXISTS    OUT VARCHAR2)
    IS
        v_cnt NUMBER;
    BEGIN
        FORMS_APX.CHECK_ERROR(OUT_REQ_NBR_VALIDATION(P_PORT_CD, P_OUT_REQ_NBR));
        SELECT COUNT(*) INTO v_cnt FROM ba_out_reqs otrq
         WHERE otrq.port_cd = OUT_REQ_NBR_VALIDATE_ITEM.P_PORT_CD
           AND otrq.out_req_nbr = OUT_REQ_NBR_VALIDATE_ITEM.P_OUT_REQ_NBR;
        -- 1 -> EXECUTE_QUERY (DA Submit EXECUTE_QUERY); > 1 -> CALL_OUT_REQ_NBR_LOV = search dialog 430001
        P_OUT_REQ_EXISTS := CASE WHEN v_cnt = 1 THEN 'Y' WHEN v_cnt > 1 THEN 'M' ELSE 'N' END;
    END OUT_REQ_NBR_VALIDATE_ITEM;

    FUNCTION PRE_QUERY (P_PORT_CD     IN NUMBER,
                        P_OUT_REQ_NBR IN NUMBER)
       RETURN VARCHAR2
    IS
        v_rowid VARCHAR2(30);
    BEGIN
        SELECT MAX(ROWIDTOCHAR(x.rid)) KEEP (DENSE_RANK FIRST ORDER BY x.out_req_dt DESC)
          INTO v_rowid
          FROM (SELECT otrq.ROWID rid, otrq.out_req_dt FROM ba_out_reqs otrq
                 WHERE otrq.port_cd = PRE_QUERY.P_PORT_CD AND otrq.out_req_nbr = PRE_QUERY.P_OUT_REQ_NBR) x;
        RETURN v_rowid;
    END PRE_QUERY;

    FUNCTION OUT_REQ_DT_VALIDATION (P_OUT_REQ_DT  IN VARCHAR2,
                                    P_STRG_REQ_DT IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_error VARCHAR2(4000) := FORMS_APX.HIJRI_DATE_ERROR(P_OUT_REQ_DT);
    BEGIN
        IF v_error IS NOT NULL OR P_OUT_REQ_DT IS NULL THEN
            RETURN v_error;
        END IF;
        IF FORMS_APX.HIJRI_TEXT_TO_DATE(P_OUT_REQ_DT) > FORMS_APX.CUR_HIJ_DATE THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 290);
        END IF;
        IF P_STRG_REQ_DT IS NOT NULL
           AND FORMS_APX.HIJRI_TEXT_TO_DATE(P_STRG_REQ_DT) > FORMS_APX.HIJRI_TEXT_TO_DATE(P_OUT_REQ_DT) THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 380);
        END IF;
        RETURN NULL;
    END OUT_REQ_DT_VALIDATION;

    FUNCTION OUT_DIRECTION_CD_VALIDATION (P_PAGE_PK          IN VARCHAR2,
                                          P_OUT_DIRECTION_CD IN NUMBER)
       RETURN VARCHAR2
    IS
        v_req ba_out_reqs%ROWTYPE := request_row(P_PAGE_PK);
        v_cnt NUMBER;
    BEGIN
        IF v_req.out_req_nbr IS NULL OR P_OUT_DIRECTION_CD = c_transhipment THEN
            RETURN NULL;
        END IF;
        -- out items of a storage request whose purpose is transhipment
        SELECT COUNT(*) INTO v_cnt FROM ba_out_items oti, ba_strg_reqs bsr
         WHERE oti.port_cd = v_req.port_cd AND oti.out_req_nbr = v_req.out_req_nbr AND oti.out_req_dt = v_req.out_req_dt
           AND bsr.port_cd = oti.port_cd AND bsr.strg_req_nbr = oti.strg_req_nbr AND bsr.strg_req_dt = oti.strg_req_dt
           AND bsr.strg_direction_cd = c_transhipment AND ROWNUM = 1;
        IF v_cnt > 0 THEN
            RETURN c_msg_direction_4;
        END IF;
        RETURN NULL;
    END OUT_DIRECTION_CD_VALIDATION;

    PROCEDURE OUT_DIRECTION_CD_VALIDATE_ITEM (P_PAGE_PK          IN     VARCHAR2,
                                              P_OUT_DIRECTION_CD IN     NUMBER,
                                              P_OUT_OWNR_NM      IN OUT VARCHAR2,
                                              P_IMPR_NBR         IN OUT NUMBER,
                                              P_MFST_TYPE        IN OUT NUMBER,
                                              P_MFST_NBR         IN OUT NUMBER,
                                              P_MFST_DT          IN OUT VARCHAR2,
                                              P_BL_SEQ           IN OUT NUMBER)
    IS
    BEGIN
        FORMS_APX.CHECK_ERROR(OUT_DIRECTION_CD_VALIDATION(P_PAGE_PK, P_OUT_DIRECTION_CD));
        IF P_OUT_DIRECTION_CD = c_export THEN
            P_OUT_OWNR_NM := NULL;                            -- owner / importer not entrable (Read Only after save)
            P_IMPR_NBR := NULL;
            P_MFST_TYPE := 2;                                 -- export manifest of goods
        ELSE
            P_MFST_NBR := NULL;                               -- manifest / BL not entrable
            P_MFST_TYPE := NULL;
            P_MFST_DT := NULL;
            P_BL_SEQ := NULL;
        END IF;
    END OUT_DIRECTION_CD_VALIDATE_ITEM;

    FUNCTION IMPR_NBR_VALIDATION (P_PORT_CD          IN NUMBER,
                                  P_IMPR_NBR         IN NUMBER,
                                  P_OUT_DIRECTION_CD IN NUMBER)
       RETURN VARCHAR2
    IS
        v_cnt NUMBER;
    BEGIN
        IF P_IMPR_NBR IS NULL THEN
            IF P_OUT_DIRECTION_CD = 1 THEN
                RETURN FORMS_APX.ARABIC_MESSAGE(18, 191);
            END IF;
            RETURN NULL;
        END IF;
        SELECT COUNT(*) INTO v_cnt FROM importers imp
         WHERE imp.port_cd = IMPR_NBR_VALIDATION.P_PORT_CD AND imp.impr_nbr = IMPR_NBR_VALIDATION.P_IMPR_NBR;
        IF v_cnt = 0 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 220);
        END IF;
        RETURN NULL;
    END IMPR_NBR_VALIDATION;

    FUNCTION BL_SEQ_VALIDATION (P_PORT_CD          IN NUMBER,
                                P_MFST_TYPE        IN NUMBER,
                                P_MFST_NBR         IN NUMBER,
                                P_MFST_DT          IN VARCHAR2,
                                P_BL_SEQ           IN NUMBER,
                                P_OUT_DIRECTION_CD IN NUMBER)
       RETURN VARCHAR2
    IS
        v_dt  DATE := FORMS_APX.HIJRI_TEXT_TO_DATE(P_MFST_DT);
        v_cnt NUMBER;
    BEGIN
        IF P_BL_SEQ IS NULL OR NVL(P_OUT_DIRECTION_CD, 0) <> c_export THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(*) INTO v_cnt FROM vssl_bls vb
         WHERE vb.port_cd = BL_SEQ_VALIDATION.P_PORT_CD AND vb.mfst_type = BL_SEQ_VALIDATION.P_MFST_TYPE
           AND vb.mfst_nbr = BL_SEQ_VALIDATION.P_MFST_NBR AND vb.mfst_dt = v_dt
           AND vb.bl_seq = BL_SEQ_VALIDATION.P_BL_SEQ;
        IF v_cnt = 0 THEN
            RETURN c_msg_bl_seq;
        END IF;
        RETURN NULL;
    END BL_SEQ_VALIDATION;

    PROCEDURE PRE_INSERT (P_PAGE_PK          IN     VARCHAR2,
                          P_PORT_CD          IN     NUMBER,
                          P_OUT_REQ_DT       IN     VARCHAR2,
                          P_OUT_DIRECTION_CD IN     NUMBER,
                          P_IMPR_NBR         IN     NUMBER,
                          P_CURR_PORT_CD     IN     NUMBER,
                          SSO_APP_USER       IN     VARCHAR2,
                          P_GLOBAL_V_WS_ID   IN     VARCHAR2,
                          P_OUT_OWNR_NM      IN OUT VARCHAR2,
                          P_SHPG_AGNT_NBR       OUT NUMBER,
                          P_COLL_ORDR_STA       OUT NUMBER,
                          P_OUT_REQ_NBR         OUT NUMBER)
    IS
        v_year_dt DATE;
        v_error   VARCHAR2(1000);
        v_req     ba_out_reqs%ROWTYPE;
    BEGIN
        IF P_PAGE_PK IS NOT NULL THEN                       -- page 0 CREATE is shown only without an open record
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_record_open);
        END IF;
        check_agent_invoices(P_PORT_CD, P_SHPG_AGNT_NBR, P_COLL_ORDR_STA);   -- PU CHK_AGNT_INV
        check_owner(P_OUT_DIRECTION_CD, P_IMPR_NBR, P_OUT_OWNR_NM, TRUE);
        IF P_OUT_DIRECTION_CD = c_export THEN
            P_OUT_OWNR_NM := '-';
        END IF;
        IF P_IMPR_NBR IS NOT NULL THEN
            -- SUGGESTION: Forms jumps to its NO_DATA_FOUND handler (number 1, no activity) for an unknown importer;
            -- IMPR_NBR VALIDATION refuses it before, the name stays as typed here
            SELECT NVL(MAX(SUBSTR(imp.arbc_impr_name, 1, 100)), PRE_INSERT.P_OUT_OWNR_NM)
              INTO PRE_INSERT.P_OUT_OWNR_NM FROM importers imp
             WHERE imp.port_cd = PRE_INSERT.P_PORT_CD AND imp.impr_nbr = PRE_INSERT.P_IMPR_NBR;
        END IF;
        v_year_dt := revenue.get_fiscal_year_start(FORMS_APX.CUR_HIJ_DATE, v_error);   -- TODO: MISSING SOURCE REVENUE (DB package)
        IF v_year_dt IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(NVL(v_error, c_msg_fiscal_year));
        END IF;
        -- the number of the user's port (:PARAMETER.P_CURR_PORT_CD) in the fiscal year (Hijri 'YYYY-MM-MI' as Forms)
        SELECT NVL(MAX(otrq.out_req_nbr), 0) + 1 INTO PRE_INSERT.P_OUT_REQ_NBR FROM ba_out_reqs otrq
         WHERE otrq.port_cd = PRE_INSERT.P_CURR_PORT_CD
           AND TO_CHAR(otrq.out_req_dt, 'YYYY-MM-MI') >= TO_CHAR(v_year_dt, 'YYYY-MM-MI');
        -- direction 3: STRG_REQ_NBR / DT of the storage item are copied by the out item save (spec D5)
        v_req.port_cd := P_PORT_CD;
        v_req.out_req_nbr := P_OUT_REQ_NBR;
        v_req.out_req_dt := FORMS_APX.HIJRI_TEXT_TO_DATE(P_OUT_REQ_DT);
        add_activity(1, request_key(v_req), P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
    END PRE_INSERT;

    PROCEDURE PRE_UPDATE (P_PAGE_PK          IN VARCHAR2,
                          P_OUT_DIRECTION_CD IN NUMBER,
                          P_IMPR_NBR         IN NUMBER,
                          P_OUT_OWNR_NM      IN VARCHAR2,
                          P_CURR_PORT_CD     IN NUMBER,
                          SSO_APP_USER       IN VARCHAR2,
                          P_GLOBAL_V_WS_ID   IN VARCHAR2)
    IS
        v_req ba_out_reqs%ROWTYPE := open_request(P_PAGE_PK);
    BEGIN
        check_owner(P_OUT_DIRECTION_CD, P_IMPR_NBR, P_OUT_OWNR_NM, FALSE);
        add_activity(2, request_key(v_req), P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
    END PRE_UPDATE;

    PROCEDURE PRE_DELETE (P_PAGE_PK          IN VARCHAR2,
                          P_CURR_PORT_CD     IN NUMBER,
                          SSO_APP_USER       IN VARCHAR2,
                          P_GLOBAL_V_WS_ID   IN VARCHAR2)
    IS
        v_req  ba_out_reqs%ROWTYPE := open_request(P_PAGE_PK);
        v_none ba_strg_req_items%ROWTYPE;
    BEGIN
        -- KEY-DELREC: CGRI$CHK_BA_OUT_REQS (OTI_OTRQ_FK)
        refuse_if_children(request_out_items(v_req, v_none), 'BA_OUT_REQS', 'BA_OUT_ITEMS');
        add_activity(3, request_key(v_req), P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
    END PRE_DELETE;

    FUNCTION REQUEST_PAGE_PK (P_PORT_CD     IN NUMBER,
                              P_OUT_REQ_NBR IN NUMBER,
                              P_OUT_REQ_DT  IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_rowid VARCHAR2(30);
        v_dt    DATE := FORMS_APX.HIJRI_TEXT_TO_DATE(P_OUT_REQ_DT);
    BEGIN
        SELECT MAX(ROWIDTOCHAR(otrq.ROWID)) INTO v_rowid FROM ba_out_reqs otrq
         WHERE otrq.port_cd = REQUEST_PAGE_PK.P_PORT_CD AND otrq.out_req_nbr = REQUEST_PAGE_PK.P_OUT_REQ_NBR
           AND otrq.out_req_dt = v_dt;
        RETURN v_rowid;
    END REQUEST_PAGE_PK;

    -- =========================================================================
    -- BLOCK BA_STRG_REQ_ITEMS
    -- =========================================================================

    FUNCTION BA_STRG_REQ_ITEMS_PRE_QUERY (P_PAGE_PK       IN VARCHAR2,
                                          P_STRG_REQ_NBR  IN NUMBER,
                                          P_STRG_REQ_DT   IN VARCHAR2,
                                          P_STRD_ITEM_SEQ IN NUMBER)
       RETURN VARCHAR2
    IS
        v_req   ba_out_reqs%ROWTYPE := request_row(P_PAGE_PK);
        v_dt    DATE := FORMS_APX.HIJRI_TEXT_TO_DATE(P_STRG_REQ_DT);
        v_rowid VARCHAR2(30);
    BEGIN
        IF v_req.out_req_nbr IS NULL THEN
            RETURN NULL;
        END IF;
        IF P_STRG_REQ_NBR IS NOT NULL AND P_STRD_ITEM_SEQ IS NOT NULL THEN
            -- :GLOBAL.EXEC_QUERY_NOW = 1: the item chosen in STRD_ITEM_SEQ
            SELECT MAX(ROWIDTOCHAR(sri.ROWID)) INTO v_rowid FROM ba_strg_req_items sri
             WHERE sri.port_cd = v_req.port_cd AND sri.strg_req_nbr = BA_STRG_REQ_ITEMS_PRE_QUERY.P_STRG_REQ_NBR
               AND sri.strg_req_dt = v_dt AND sri.strd_item_seq = BA_STRG_REQ_ITEMS_PRE_QUERY.P_STRD_ITEM_SEQ;
            IF v_rowid IS NOT NULL THEN
                RETURN v_rowid;
            END IF;
        END IF;
        -- DEFAULT_WHERE: the storage items with out items of the request (the first one is shown)
        SELECT MAX(ROWIDTOCHAR(x.rid)) KEEP (DENSE_RANK FIRST ORDER BY x.strg_req_dt, x.strg_req_nbr, x.strd_item_seq)
          INTO v_rowid
          FROM (SELECT sri.ROWID rid, sri.strg_req_dt, sri.strg_req_nbr, sri.strd_item_seq FROM ba_strg_req_items sri
                 WHERE EXISTS (SELECT 1 FROM ba_out_items oti
                                WHERE oti.port_cd = v_req.port_cd AND oti.out_req_nbr = v_req.out_req_nbr
                                  AND oti.out_req_dt = v_req.out_req_dt AND oti.port_cd = sri.port_cd
                                  AND oti.strg_req_nbr = sri.strg_req_nbr AND oti.strg_req_dt = sri.strg_req_dt
                                  AND oti.strd_item_seq = sri.strd_item_seq)) x;
        RETURN v_rowid;
    END BA_STRG_REQ_ITEMS_PRE_QUERY;

    PROCEDURE BA_STRG_REQ_ITEMS_POST_QUERY (P_ITEM_ROW_ID           IN     VARCHAR2,
                                            P_STRD_PT_PKG_TYPE_DESC    OUT VARCHAR2,
                                            P_L_BSC_CNTNR_MRK          OUT VARCHAR2)
    IS
        v_item ba_strg_req_items%ROWTYPE := item_row(P_ITEM_ROW_ID);
    BEGIN
        SELECT MAX(pt.pkg_type_desc) INTO BA_STRG_REQ_ITEMS_POST_QUERY.P_STRD_PT_PKG_TYPE_DESC FROM pkg_types pt
         WHERE pt.pkg_type_cd = v_item.pkg_type_cd;
        SELECT MAX(bsc.cntnr_mrk) INTO BA_STRG_REQ_ITEMS_POST_QUERY.P_L_BSC_CNTNR_MRK FROM ba_strg_cntnrs bsc
         WHERE bsc.port_cd = v_item.port_cd AND bsc.strg_req_nbr = v_item.strg_req_nbr
           AND bsc.strg_req_dt = v_item.strg_req_dt AND bsc.strd_cntnr_seq = v_item.strd_cntnr_seq;
    END BA_STRG_REQ_ITEMS_POST_QUERY;

    FUNCTION STRG_REQ_NBR_VALIDATION (P_PAGE_PK      IN VARCHAR2,
                                      P_STRG_REQ_NBR IN NUMBER,
                                      P_STRG_REQ_DT  IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_req ba_out_reqs%ROWTYPE := request_row(P_PAGE_PK);
        v_dt  DATE := FORMS_APX.HIJRI_TEXT_TO_DATE(P_STRG_REQ_DT);
        v_bsr ba_strg_reqs%ROWTYPE;
    BEGIN
        IF P_STRG_REQ_NBR IS NULL OR v_req.out_req_nbr IS NULL THEN
            RETURN NULL;
        END IF;
        -- the date is the Additional Output of the Popup LOV: without it the newest accepted request of the number
        FOR r IN (SELECT bsr.* FROM ba_strg_reqs bsr
                   WHERE bsr.port_cd = v_req.port_cd AND bsr.strg_req_nbr = STRG_REQ_NBR_VALIDATION.P_STRG_REQ_NBR
                     AND bsr.strg_req_dt = NVL(v_dt, bsr.strg_req_dt) AND bsr.req_sta_cd = c_storage_accepted
                   ORDER BY bsr.strg_req_dt DESC) LOOP
            v_bsr := r;
            EXIT;
        END LOOP;
        IF v_bsr.strg_req_nbr IS NULL THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 305);
        END IF;
        IF v_bsr.strg_req_dt > v_req.out_req_dt THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 380);
        END IF;
        IF v_bsr.strg_direction_cd = c_transhipment AND NVL(v_req.out_direction_cd, 0) <> c_transhipment THEN
            RETURN c_msg_must_tranship;
        END IF;
        IF v_bsr.goods_origin_cd = 1 AND v_req.out_direction_cd = c_export THEN
            RETURN c_msg_origin_export;
        ELSIF v_bsr.goods_origin_cd = 2 AND v_req.out_direction_cd = 1 THEN
            RETURN c_msg_origin_import;
        ELSIF v_bsr.goods_origin_cd = 2 AND v_req.out_direction_cd = c_transhipment THEN
            RETURN c_msg_origin_tranship;
        ELSIF v_bsr.goods_origin_cd = 2 AND v_req.out_direction_cd = 5 THEN
            RETURN c_msg_origin_temp;
        END IF;
        RETURN NULL;
    END STRG_REQ_NBR_VALIDATION;

    FUNCTION STRD_ITEM_SEQ_VALIDATION (P_PAGE_PK       IN VARCHAR2,
                                       P_STRG_REQ_NBR  IN NUMBER,
                                       P_STRG_REQ_DT   IN VARCHAR2,
                                       P_STRD_ITEM_SEQ IN NUMBER)
       RETURN VARCHAR2
    IS
        v_req  ba_out_reqs%ROWTYPE := request_row(P_PAGE_PK);
        v_dt   DATE := FORMS_APX.HIJRI_TEXT_TO_DATE(P_STRG_REQ_DT);
        v_item ba_strg_req_items%ROWTYPE;
        v_cnt  NUMBER;
        v_nbr  NUMBER;
        v_odt  DATE;
    BEGIN
        IF P_STRD_ITEM_SEQ IS NULL OR P_STRG_REQ_NBR IS NULL OR v_dt IS NULL OR v_req.out_req_nbr IS NULL THEN
            RETURN NULL;                                      -- Forms: a silent FORM_TRIGGER_FAILURE
        END IF;
        BEGIN
            SELECT sri.* INTO v_item FROM ba_strg_req_items sri
             WHERE sri.port_cd = v_req.port_cd AND sri.strg_req_nbr = STRD_ITEM_SEQ_VALIDATION.P_STRG_REQ_NBR
               AND sri.strg_req_dt = v_dt AND sri.strd_item_seq = STRD_ITEM_SEQ_VALIDATION.P_STRD_ITEM_SEQ;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                RETURN FORMS_APX.ARABIC_MESSAGE(18, 193);
        END;
        IF v_item.repkg_req_nbr IS NULL THEN
            -- not repackaged: no balance and no out item in this request -> taken by another out request
            IF v_item.pkgs_qty_balc = 0 AND request_out_items(v_req, v_item) = 0 THEN
                SELECT MAX(oti.out_req_nbr) KEEP (DENSE_RANK FIRST ORDER BY oti.out_req_dt),
                       MAX(oti.out_req_dt) KEEP (DENSE_RANK FIRST ORDER BY oti.out_req_dt)
                  INTO v_nbr, v_odt FROM ba_out_items oti
                 WHERE oti.port_cd = v_item.port_cd AND oti.strg_req_nbr = v_item.strg_req_nbr
                   AND oti.strg_req_dt = v_item.strg_req_dt AND oti.strd_item_seq = v_item.strd_item_seq;
                RETURN c_msg_other_request || v_nbr || ' بتاريخ ' || TO_CHAR(v_odt, 'MI-MM-RRRR');
            END IF;
        ELSE
            -- repackaged: no result with a balance -> taken by another out request (when there is one)
            SELECT COUNT(*) INTO v_cnt FROM ba_rpkg_rsltd_items rri
             WHERE rri.port_cd = v_item.port_cd AND rri.strg_req_nbr = v_item.strg_req_nbr
               AND rri.strg_req_dt = v_item.strg_req_dt AND rri.strd_item_seq = v_item.strd_item_seq
               AND rri.rsltd_qty_balc > 0 AND ROWNUM = 1;
            IF v_cnt = 0 THEN
                SELECT MAX(oti.out_req_nbr) KEEP (DENSE_RANK FIRST ORDER BY oti.out_req_dt),
                       MAX(oti.out_req_dt) KEEP (DENSE_RANK FIRST ORDER BY oti.out_req_dt)
                  INTO v_nbr, v_odt FROM ba_out_items oti
                 WHERE oti.port_cd = v_item.port_cd AND oti.strg_req_nbr = v_item.strg_req_nbr
                   AND oti.strg_req_dt = v_item.strg_req_dt AND oti.strd_item_seq = v_item.strd_item_seq
                   AND (oti.out_req_nbr <> v_req.out_req_nbr OR oti.out_req_dt <> v_req.out_req_dt);
                IF v_nbr IS NOT NULL THEN
                    RETURN c_msg_other_request || v_nbr || ' بتاريخ ' || TO_CHAR(v_odt, 'MI-MM-RRRR');
                END IF;
            END IF;
        END IF;
        RETURN NULL;
    END STRD_ITEM_SEQ_VALIDATION;

    PROCEDURE OUT_ITEM_DEFAULTS (P_PAGE_PK         IN     VARCHAR2,
                                 P_ITEM_ROW_ID     IN     VARCHAR2,
                                 P_OUT_QTY_DEFAULT    OUT NUMBER,
                                 P_OUT_WGT_DEFAULT    OUT NUMBER)
    IS
        v_req  ba_out_reqs%ROWTYPE := request_row(P_PAGE_PK);
        v_item ba_strg_req_items%ROWTYPE := item_row(P_ITEM_ROW_ID);
    BEGIN
        IF v_req.out_req_nbr IS NULL OR v_item.strd_item_seq IS NULL THEN
            RETURN;
        END IF;
        IF request_out_items(v_req, v_item) = 0 THEN
            P_OUT_QTY_DEFAULT := v_item.pkgs_qty_balc;
            P_OUT_WGT_DEFAULT := v_item.pkgs_wgt_balc;
        END IF;
    END OUT_ITEM_DEFAULTS;

    -- =========================================================================
    -- BLOCK BA_OUT_ITEMS
    -- =========================================================================

    FUNCTION BA_OUT_ITEMS_READ_ONLY (P_PAGE_PK     IN VARCHAR2,
                                     P_ITEM_ROW_ID IN VARCHAR2,
                                     P_JOB_ID      IN NUMBER,
                                     P_USER_TYPE   IN NUMBER,
                                     ROW_ID        IN VARCHAR2)
       RETURN BOOLEAN
    IS
        v_req  ba_out_reqs%ROWTYPE := request_row(P_PAGE_PK);
        v_item ba_strg_req_items%ROWTYPE := item_row(P_ITEM_ROW_ID);
        v_edi  NUMBER;
        v_oti  ba_out_items%ROWTYPE;
    BEGIN
        IF v_req.out_req_nbr IS NULL OR v_item.strd_item_seq IS NULL
           OR NOT request_editable(v_req, P_JOB_ID, P_USER_TYPE) THEN
            RETURN TRUE;                                      -- :GLOBAL.OUT_ITEMS_QUERY_ONLY = 'Y'
        END IF;
        SELECT MAX(NVL(vb.edi_sta_cd, 1)) INTO v_edi FROM vssl_bls vb
         WHERE vb.port_cd = v_item.port_cd AND vb.mfst_type = v_item.mfst_type AND vb.mfst_nbr = v_item.mfst_nbr
           AND vb.mfst_dt = v_item.mfst_dt AND vb.bl_seq = v_item.bl_seq;
        IF v_edi = 4 THEN
            RETURN TRUE;                                      -- BL of EDI_STA_CD 4: MAKE_BLOCK_QUERY_ONLY
        END IF;
        IF ROW_ID IS NOT NULL THEN
            v_oti := out_item_row(ROW_ID);
            IF v_oti.out_item_seq IS NOT NULL AND out_item_moved(v_req, v_item, v_oti) THEN
                RETURN TRUE;                                  -- delivered / transhipped / transit: no update / delete
            END IF;
        END IF;
        RETURN FALSE;
    END BA_OUT_ITEMS_READ_ONLY;

    FUNCTION RSLTD_ITEM_SEQ_VALIDATION (P_ITEM_ROW_ID  IN VARCHAR2,
                                        RSLTD_ITEM_SEQ IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_item ba_strg_req_items%ROWTYPE := item_row(P_ITEM_ROW_ID);
        v_sta  NUMBER := repackaging_status(v_item);
        v_seq  NUMBER;
        v_cnt  NUMBER;
    BEGIN
        IF v_item.strd_item_seq IS NULL THEN
            RETURN NULL;
        END IF;
        v_seq := TO_NUMBER(RSLTD_ITEM_SEQ_VALIDATION.RSLTD_ITEM_SEQ);
        IF v_sta = -1 THEN
            IF v_seq IS NOT NULL THEN
                RETURN c_msg_result_invalid;                  -- not repackaged: the item itself goes out
            END IF;
            RETURN NULL;
        END IF;
        IF v_sta IS NOT NULL AND v_sta <> 4 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 355);         -- WHEN-VALIDATE-RECORD: repackaging not accepted
        END IF;
        IF v_seq IS NULL THEN
            RETURN c_msg_no_result;
        END IF;
        SELECT COUNT(*) INTO v_cnt FROM ba_rpkg_rsltd_items rri
         WHERE rri.port_cd = v_item.port_cd AND rri.strg_req_nbr = v_item.strg_req_nbr
           AND rri.strg_req_dt = v_item.strg_req_dt AND rri.strd_item_seq = v_item.strd_item_seq
           AND rri.rsltd_item_seq = v_seq;
        IF v_cnt = 0 THEN
            RETURN c_msg_result_invalid;
        END IF;
        RETURN NULL;
    EXCEPTION
        WHEN VALUE_ERROR OR INVALID_NUMBER THEN
            RETURN c_msg_result_invalid;
    END RSLTD_ITEM_SEQ_VALIDATION;

    FUNCTION VSSL_ITEM_SEQ_VALIDATION (P_PAGE_PK     IN VARCHAR2,
                                       VSSL_ITEM_SEQ IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_req ba_out_reqs%ROWTYPE := request_row(P_PAGE_PK);
    BEGIN
        -- Forms swallows its own FORM_TRIGGER_FAILURE (WHEN OTHERS THEN NULL): blocking here, spec D7
        IF v_req.out_direction_cd = c_export AND VSSL_ITEM_SEQ_VALIDATION.VSSL_ITEM_SEQ IS NULL THEN
            RETURN c_msg_vssl_item;
        END IF;
        RETURN NULL;
    END VSSL_ITEM_SEQ_VALIDATION;

    FUNCTION OUT_PKGS_QTY_VALIDATION (P_PAGE_PK      IN VARCHAR2,
                                      P_ITEM_ROW_ID  IN VARCHAR2,
                                      ROW_ID         IN VARCHAR2,
                                      RSLTD_ITEM_SEQ IN VARCHAR2,
                                      VSSL_ITEM_SEQ  IN VARCHAR2,
                                      OUT_PKGS_QTY   IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_req   ba_out_reqs%ROWTYPE := request_row(P_PAGE_PK);
        v_item  ba_strg_req_items%ROWTYPE := item_row(P_ITEM_ROW_ID);
        v_qty   NUMBER;
        v_old   NUMBER := NVL(out_item_row(ROW_ID).out_pkgs_qty, 0);   -- OUT_PKGS_QTY2
        v_bqty  NUMBER;
        v_bwgt  NUMBER;
        v_aqty  NUMBER;
        v_awgt  NUMBER;
        v_found BOOLEAN;
    BEGIN
        v_qty := TO_NUMBER(OUT_PKGS_QTY_VALIDATION.OUT_PKGS_QTY);
        IF v_qty IS NULL OR v_item.strd_item_seq IS NULL THEN
            RETURN NULL;
        END IF;
        IF v_qty <= 0 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 360);
        END IF;
        available_balance(v_item, TO_NUMBER(OUT_PKGS_QTY_VALIDATION.RSLTD_ITEM_SEQ), v_bqty, v_bwgt);
        IF v_qty - v_old > NVL(v_bqty, 0) THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 365);
        END IF;
        -- transhipment / transit: the whole storage balance (Forms: the live balance field; + the row's old quantity
        -- for an updated row, spec D13)
        IF v_req.out_direction_cd IN (c_transhipment, c_transit) AND v_qty <> NVL(v_item.pkgs_qty_balc, 0) + v_old THEN
            RETURN c_msg_qty_balance;
        END IF;
        IF v_req.out_direction_cd = c_export THEN
            bl_item_actuals(v_req, TO_NUMBER(OUT_PKGS_QTY_VALIDATION.VSSL_ITEM_SEQ), v_aqty, v_awgt, v_found);
            IF NOT v_found THEN
                RETURN c_msg_bl_item;
            END IF;
            IF v_aqty <> v_qty THEN
                RETURN c_msg_qty_bl_item;
            END IF;
        END IF;
        RETURN NULL;
    EXCEPTION
        WHEN VALUE_ERROR OR INVALID_NUMBER THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 360);
    END OUT_PKGS_QTY_VALIDATION;

    PROCEDURE OUT_PKGS_QTY_VALIDATE_ITEM (P_PAGE_PK      IN     VARCHAR2,
                                          P_ITEM_ROW_ID  IN     VARCHAR2,
                                          ROW_ID         IN     VARCHAR2,
                                          RSLTD_ITEM_SEQ IN     NUMBER,
                                          VSSL_ITEM_SEQ  IN     NUMBER,
                                          OUT_PKGS_QTY   IN     NUMBER,
                                          OUT_PKGS_WGT   IN OUT NUMBER)
    IS
        v_item ba_strg_req_items%ROWTYPE := item_row(P_ITEM_ROW_ID);
        v_oti  ba_out_items%ROWTYPE := out_item_row(ROW_ID);
        v_bqty NUMBER;
        v_bwgt NUMBER;
    BEGIN
        FORMS_APX.CHECK_ERROR(OUT_PKGS_QTY_VALIDATION(P_PAGE_PK, P_ITEM_ROW_ID, ROW_ID, TO_CHAR(RSLTD_ITEM_SEQ),
                                                      TO_CHAR(VSSL_ITEM_SEQ), TO_CHAR(OUT_PKGS_QTY)));
        available_balance(v_item, RSLTD_ITEM_SEQ, v_bqty, v_bwgt);
        IF OUT_PKGS_QTY - NVL(v_oti.out_pkgs_qty, 0) = v_bqty THEN
            OUT_PKGS_WGT := NVL(v_oti.out_pkgs_wgt, 0) + NVL(v_bwgt, 0);   -- the whole balance: its whole weight
        END IF;
    END OUT_PKGS_QTY_VALIDATE_ITEM;

    FUNCTION OUT_PKGS_WGT_VALIDATION (P_PAGE_PK      IN VARCHAR2,
                                      P_ITEM_ROW_ID  IN VARCHAR2,
                                      ROW_ID         IN VARCHAR2,
                                      RSLTD_ITEM_SEQ IN VARCHAR2,
                                      VSSL_ITEM_SEQ  IN VARCHAR2,
                                      OUT_PKGS_QTY   IN VARCHAR2,
                                      OUT_PKGS_WGT   IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_req   ba_out_reqs%ROWTYPE := request_row(P_PAGE_PK);
        v_item  ba_strg_req_items%ROWTYPE := item_row(P_ITEM_ROW_ID);
        v_oti   ba_out_items%ROWTYPE := out_item_row(ROW_ID);
        v_qty   NUMBER;
        v_wgt   NUMBER;
        v_bqty  NUMBER;
        v_bwgt  NUMBER;
        v_aqty  NUMBER;
        v_awgt  NUMBER;
        v_found BOOLEAN;
    BEGIN
        v_qty := TO_NUMBER(OUT_PKGS_WGT_VALIDATION.OUT_PKGS_QTY);
        v_wgt := TO_NUMBER(OUT_PKGS_WGT_VALIDATION.OUT_PKGS_WGT);
        IF v_wgt IS NULL OR v_item.strd_item_seq IS NULL THEN
            RETURN NULL;
        END IF;
        IF v_wgt <= 0 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 370);
        END IF;
        available_balance(v_item, TO_NUMBER(OUT_PKGS_WGT_VALIDATION.RSLTD_ITEM_SEQ), v_bqty, v_bwgt);
        IF v_wgt - NVL(v_oti.out_pkgs_wgt, 0) > NVL(v_bwgt, 0) THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 375);
        END IF;
        IF v_qty - NVL(v_oti.out_pkgs_qty, 0) = v_bqty AND v_wgt - NVL(v_oti.out_pkgs_wgt, 0) <> v_bwgt THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 8);           -- the whole quantity needs the whole weight
        END IF;
        IF v_req.out_direction_cd IN (c_transhipment, c_transit)
           AND v_wgt <> NVL(v_item.pkgs_wgt_balc, 0) + NVL(v_oti.out_pkgs_wgt, 0) THEN
            RETURN c_msg_wgt_balance;
        END IF;
        IF v_req.out_direction_cd = c_export THEN
            bl_item_actuals(v_req, TO_NUMBER(OUT_PKGS_WGT_VALIDATION.VSSL_ITEM_SEQ), v_aqty, v_awgt, v_found);
            IF NOT v_found THEN
                RETURN c_msg_bl_item;
            END IF;
            IF v_awgt <> v_wgt THEN
                RETURN c_msg_wgt_bl_item;
            END IF;
        END IF;
        RETURN NULL;
    EXCEPTION
        WHEN VALUE_ERROR OR INVALID_NUMBER THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 370);
    END OUT_PKGS_WGT_VALIDATION;

    PROCEDURE BA_OUT_ITEMS_SAVE_ROW (APEX$ROW_STATUS IN VARCHAR2,
                                     ROW_ID          IN VARCHAR2,
                                     P_PAGE_PK       IN VARCHAR2,
                                     P_ITEM_ROW_ID   IN VARCHAR2,
                                     P_JOB_ID        IN NUMBER,
                                     P_USER_TYPE     IN NUMBER,
                                     RSLTD_ITEM_SEQ  IN NUMBER,
                                     VSSL_ITEM_SEQ   IN NUMBER,
                                     OUT_PKGS_QTY    IN NUMBER,
                                     OUT_PKGS_WGT    IN NUMBER,
                                     OUT_ITEM_RMRKS  IN VARCHAR2)
    IS
        v_req   ba_out_reqs%ROWTYPE := open_request(P_PAGE_PK);
        v_item  ba_strg_req_items%ROWTYPE := page_item(v_req, P_ITEM_ROW_ID);
        v_oti   ba_out_items%ROWTYPE := out_item_row(ROW_ID);
        v_row   VARCHAR2(30) := ROW_ID;
        v_rslt  NUMBER := RSLTD_ITEM_SEQ;
        v_vssl  NUMBER := VSSL_ITEM_SEQ;
        v_qty   NUMBER := OUT_PKGS_QTY;
        v_wgt   NUMBER := OUT_PKGS_WGT;
        v_rmrks VARCHAR2(4000) := OUT_ITEM_RMRKS;
        v_old   VARCHAR2(30);
        v_cnt   NUMBER;
        v_seq   NUMBER;
    BEGIN
        IF APEX$ROW_STATUS IN ('U', 'D') AND v_oti.out_item_seq IS NULL THEN
            RETURN;                                           -- deleted by an earlier row of the same save
        END IF;
        IF BA_OUT_ITEMS_READ_ONLY(P_PAGE_PK, P_ITEM_ROW_ID, P_JOB_ID, P_USER_TYPE,
                                  CASE WHEN APEX$ROW_STATUS = 'C' THEN NULL ELSE v_row END) THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(CASE APEX$ROW_STATUS WHEN 'C' THEN c_msg_insert_right
                                                                 WHEN 'U' THEN c_msg_update_right
                                                                 ELSE c_msg_delete_right END);
        END IF;
        v_old := CASE WHEN APEX$ROW_STATUS = 'U' THEN v_row END;
        IF APEX$ROW_STATUS IN ('C', 'U') THEN
            -- PRE-INSERT alerts, then the item checks again: the rows saved before this one moved the balances
            IF NVL(v_qty, 0) = 0 THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_qty_required);
            END IF;
            IF NVL(v_wgt, 0) = 0 THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_wgt_required);
            END IF;
            FORMS_APX.CHECK_ERROR(RSLTD_ITEM_SEQ_VALIDATION(P_ITEM_ROW_ID, TO_CHAR(v_rslt)));
            FORMS_APX.CHECK_ERROR(VSSL_ITEM_SEQ_VALIDATION(P_PAGE_PK, TO_CHAR(v_vssl)));
            FORMS_APX.CHECK_ERROR(OUT_PKGS_QTY_VALIDATION(P_PAGE_PK, P_ITEM_ROW_ID, v_old, TO_CHAR(v_rslt),
                                                          TO_CHAR(v_vssl), TO_CHAR(v_qty)));
            FORMS_APX.CHECK_ERROR(OUT_PKGS_WGT_VALIDATION(P_PAGE_PK, P_ITEM_ROW_ID, v_old, TO_CHAR(v_rslt),
                                                          TO_CHAR(v_vssl), TO_CHAR(v_qty), TO_CHAR(v_wgt)));
        END IF;
        IF APEX$ROW_STATUS = 'C' THEN
            -- PRE-INSERT: OUT_ITEM_SEQ MAX + 1 of the request; keys copied from the request / storage item / result
            v_seq := next_out_item_seq(v_req);
            INSERT INTO ba_out_items (port_cd, out_req_nbr, out_req_dt, out_item_seq, strg_req_nbr, strg_req_dt,
                                      strd_item_seq, rsltd_item_seq, vssl_item_seq, out_pkgs_qty, out_pkgs_wgt,
                                      out_item_rmrks)
            VALUES (v_req.port_cd, v_req.out_req_nbr, v_req.out_req_dt, v_seq, v_item.strg_req_nbr,
                    v_item.strg_req_dt, v_item.strd_item_seq, v_rslt, v_vssl, v_qty, v_wgt, v_rmrks);
            take_balance(v_item, v_rslt, v_qty, v_wgt);
            -- BA_OUT_REQS.PRE-INSERT, direction 3: the storage request of the request (spec D5)
            UPDATE ba_out_reqs otrq SET otrq.strg_req_nbr = v_item.strg_req_nbr, otrq.strg_req_dt = v_item.strg_req_dt
             WHERE otrq.ROWID = CHARTOROWID(FORMS_APX.ROWID_FROM_URL(BA_OUT_ITEMS_SAVE_ROW.P_PAGE_PK))
               AND otrq.out_direction_cd = c_export AND otrq.strg_req_nbr IS NULL;
        ELSIF APEX$ROW_STATUS = 'U' THEN
            UPDATE ba_out_items oti
               SET oti.rsltd_item_seq = v_rslt, oti.vssl_item_seq = v_vssl, oti.out_pkgs_qty = v_qty,
                   oti.out_pkgs_wgt = v_wgt, oti.out_item_rmrks = v_rmrks
             WHERE oti.ROWID = CHARTOROWID(v_row);
            -- WHEN-VALIDATE-RECORD: the old values back to their balance, the new ones taken
            take_balance(v_item, v_oti.rsltd_item_seq, -NVL(v_oti.out_pkgs_qty, 0), -NVL(v_oti.out_pkgs_wgt, 0));
            take_balance(v_item, v_rslt, v_qty, v_wgt);
        ELSIF APEX$ROW_STATUS = 'D' THEN
            -- CGRI$CHK_BA_OUT_ITEMS (BINTRIES_OTI_FK, SDI_OTI_FK)
            SELECT COUNT(*) INTO v_cnt FROM bl_item_entries bie
             WHERE bie.port_cd = v_oti.port_cd AND bie.exit_req_nbr = v_oti.out_req_nbr
               AND bie.exit_req_dt = v_oti.out_req_dt AND bie.out_item_seq = v_oti.out_item_seq AND ROWNUM = 1;
            refuse_if_children(v_cnt, 'BA_OUT_ITEMS', 'BL_ITEM_ENTRIES');
            SELECT COUNT(*) INTO v_cnt FROM sea_dlvy_items sdi
             WHERE sdi.port_cd = v_oti.port_cd AND sdi.exit_req_nbr = v_oti.out_req_nbr
               AND sdi.exit_req_dt = v_oti.out_req_dt AND sdi.out_item_seq = v_oti.out_item_seq AND ROWNUM = 1;
            refuse_if_children(v_cnt, 'BA_OUT_ITEMS', 'SEA_DLVY_ITEMS');
            DELETE FROM ba_out_items oti WHERE oti.ROWID = CHARTOROWID(v_row);
            -- WHEN-REMOVE-RECORD: the balance back
            take_balance(v_item, v_oti.rsltd_item_seq, -NVL(v_oti.out_pkgs_qty, 0), -NVL(v_oti.out_pkgs_wgt, 0));
        END IF;
    END BA_OUT_ITEMS_SAVE_ROW;

    PROCEDURE ADJUST_ITEM_QTY_WGT (P_ITEM_ROW_ID IN VARCHAR2)
    IS
        v_item ba_strg_req_items%ROWTYPE := item_row(P_ITEM_ROW_ID);
    BEGIN
        IF v_item.strd_item_seq IS NULL THEN
            RETURN;
        END IF;
        IF repackaging_status(v_item) = -1 THEN
            -- the storage item: ACTL_QTY / ACTL_WGT minus every out item of the item
            UPDATE ba_strg_req_items sri
               SET (sri.pkgs_qty_balc, sri.pkgs_wgt_balc) =
                   (SELECT sri.actl_qty - NVL(SUM(oti.out_pkgs_qty), 0), sri.actl_wgt - NVL(SUM(oti.out_pkgs_wgt), 0)
                      FROM ba_out_items oti
                     WHERE oti.port_cd = sri.port_cd AND oti.strg_req_nbr = sri.strg_req_nbr
                       AND oti.strg_req_dt = sri.strg_req_dt AND oti.strd_item_seq = sri.strd_item_seq)
             WHERE sri.ROWID = CHARTOROWID(ADJUST_ITEM_QTY_WGT.P_ITEM_ROW_ID);
        ELSE
            -- each result: RSLTD_QTY / RSLTD_WGT minus its out items (Forms: the current result minus every out item of
            -- the storage item - SUGGESTION, spec D2)
            UPDATE ba_rpkg_rsltd_items rri
               SET (rri.rsltd_qty_balc, rri.rsltd_wgt_balc) =
                   (SELECT rri.rsltd_qty - NVL(SUM(oti.out_pkgs_qty), 0), rri.rsltd_wgt - NVL(SUM(oti.out_pkgs_wgt), 0)
                      FROM ba_out_items oti
                     WHERE oti.port_cd = rri.port_cd AND oti.strg_req_nbr = rri.strg_req_nbr
                       AND oti.strg_req_dt = rri.strg_req_dt AND oti.strd_item_seq = rri.strd_item_seq
                       AND oti.rsltd_item_seq = rri.rsltd_item_seq)
             WHERE rri.port_cd = v_item.port_cd AND rri.strg_req_nbr = v_item.strg_req_nbr
               AND rri.strg_req_dt = v_item.strg_req_dt AND rri.strd_item_seq = v_item.strd_item_seq;
        END IF;
    END ADJUST_ITEM_QTY_WGT;

    -- =========================================================================
    -- FUNCTIONS (side menu)
    -- =========================================================================

    FUNCTION ADJ_FUNS (P_PAGE_PK     IN VARCHAR2,
                       P_ITEM_ROW_ID IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        RETURN allowed_functions(request_row(P_PAGE_PK), item_row(P_ITEM_ROW_ID));
    END ADJ_FUNS;

    PROCEDURE CHECK_FUNCTION (FUNCTION_CODE   IN     VARCHAR2,
                              P_PAGE_PK       IN     VARCHAR2,
                              P_ITEM_ROW_ID   IN     VARCHAR2,
                              P_CONFIRM_TEXT     OUT VARCHAR2)
    IS
        v_code VARCHAR2(50) := UPPER(TRIM(FUNCTION_CODE));
        v_req  ba_out_reqs%ROWTYPE := request_row(P_PAGE_PK);
        v_item ba_strg_req_items%ROWTYPE := item_row(P_ITEM_ROW_ID);
        v_none ba_strg_req_items%ROWTYPE;
        v_nbr  NUMBER;
    BEGIN
        IF NOT in_list(allowed_functions(v_req, v_item), v_code) THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_fun_disabled);
        END IF;
        IF v_code IN ('TRNFR2REVIEW', 'ACCEPT_REQ') AND request_out_items(v_req, v_none) = 0 THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 350);           -- no out item in the request
        END IF;
        -- STR.DISPARBMSG(18, n, 'CONFIRM') of PU EXEC_FUNS / OUT_ALL_ITEMS_PROC / DEL_ALL_ITEMS_PROC (ALERT_BUTTON2 ->
        -- nothing); OUT_SELECTED_ITEMS has the LOV form instead of a confirm (spec D4)
        v_nbr := CASE v_code WHEN 'OUT_ALL' THEN 385 WHEN 'OUT_SELECTED_ITEMS' THEN 385 WHEN 'DEL_ALL' THEN 395
                             WHEN 'TRNFR2REVIEW' THEN 101 WHEN 'REJECT_REQ' THEN 102 WHEN 'ACCEPT_REQ' THEN 103
                             WHEN 'CRRCT_REQ' THEN 215 END;
        IF v_nbr IS NOT NULL THEN
            P_CONFIRM_TEXT := FORMS_APX.ARABIC_MESSAGE(18, v_nbr);
        END IF;
        IF v_code = 'ACCEPT_REQ' AND v_item.bl_seq IS NOT NULL AND v_req.out_direction_cd IN (c_transhipment, c_transit) THEN
            -- PU CHECK_MOVING_BL: the second confirm 18-187 / 18-188 - one dialog in APEX (spec D10)
            P_CONFIRM_TEXT := P_CONFIRM_TEXT || CHR(10)
                              || FORMS_APX.ARABIC_MESSAGE(18, CASE v_req.out_direction_cd WHEN c_transhipment THEN 187
                                                                                       ELSE 188 END);
        END IF;
    END CHECK_FUNCTION;

    PROCEDURE CALL_FUNCTION (FUNCTION_CODE   IN     VARCHAR2,
                             P_PAGE_PK       IN     VARCHAR2,
                             P_ITEM_ROW_ID   IN     VARCHAR2,
                             P_MODULE_ID     IN     NUMBER,
                             P_CURR_PORT_CD  IN     NUMBER,
                             APP_ID          IN     NUMBER,
                             P_CALL_URL         OUT VARCHAR2,
                             P_CALL_TARGET      OUT VARCHAR2)
    IS
        v_code    VARCHAR2(50) := UPPER(TRIM(FUNCTION_CODE));
        v_req     ba_out_reqs%ROWTYPE := request_row(P_PAGE_PK);
        v_item    ba_strg_req_items%ROWTYPE := item_row(P_ITEM_ROW_ID);
        v_confirm VARCHAR2(4000);
        v_obj     NUMBER;
        v_file    VARCHAR2(200);
        v_name    sc_system_objects.sys_aname%TYPE;
        v_seq     NUMBER;
        v_type    NUMBER;
        v_page    NUMBER;
    BEGIN
        CHECK_FUNCTION(v_code, P_PAGE_PK, P_ITEM_ROW_ID, v_confirm);
        P_CALL_TARGET := 'NONE';
        IF v_code IN ('OUT_ALL', 'OUT_SELECTED_ITEMS', 'DEL_ALL', 'TRNFR2REVIEW', 'REJECT_REQ', 'ACCEPT_REQ',
                      'CRRCT_REQ') THEN
            P_CALL_TARGET := 'SUBMIT';                          -- EXEC_FUNS on submit (request EXECUTE_FUNCTION)
        ELSIF v_code IN ('OPEN_IN_ITEMS', 'OPEN_OUT_ITEMS', 'PRINT_REQ') THEN
            called_module(v_code, P_MODULE_ID, v_obj, v_file, v_name, v_seq, v_type);
            IF v_type = 6 THEN
                -- TODO: MISSING SOURCE the report of PRINT_REQ is not converted yet: <REPORT>_ARD expected (spec D12)
                P_CALL_URL := ard_link(v_file, apex_t_varchar2(TO_CHAR(v_req.port_cd), TO_CHAR(v_req.out_req_nbr),
                                                               TO_CHAR(v_req.out_req_dt, 'MI-MM-RRRR'),
                                                               TO_CHAR(P_CURR_PORT_CD), v_name, '0-' || v_seq));
                P_CALL_TARGET := '_blank';
            ELSE
                SELECT MIN(ap.page_id) INTO v_page FROM apex_application_pages ap
                 WHERE ap.application_id = CALL_FUNCTION.APP_ID AND ap.page_name = v_file;
                IF v_page IS NULL THEN
                    FORMS_APX.FORM_TRIGGER_FAILURE('الشاشة «' || v_name || '»' || c_msg_not_converted);
                END IF;
                -- EXEC_FUNS: P_PORT_CD, P_REQ_NBR / P_REQ_DT of the storage request of the item shown
                P_CALL_URL := page_url(APP_ID, v_page,
                                       apex_t_varchar2('MODULE_ID', 'P_PORT_CD', 'P_REQ_NBR', 'P_REQ_DT'),
                                       apex_t_varchar2(TO_CHAR(v_obj), TO_CHAR(v_req.port_cd),
                                                       TO_CHAR(v_item.strg_req_nbr), FORMS_APX.HIJRI_TEXT(v_item.strg_req_dt)));
                P_CALL_TARGET := 'REDIRECT';
            END IF;
        ELSE
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_unknown_fun);  -- TMPLT EXECUTE_FUNCTION: code not found
        END IF;
    END CALL_FUNCTION;

    PROCEDURE EXEC_FUNS (FUNCTION_CODE    IN     VARCHAR2,
                         P_PAGE_PK        IN     VARCHAR2,
                         P_ITEM_ROW_ID    IN     VARCHAR2,
                         P_CURR_PORT_CD   IN     NUMBER,
                         SSO_APP_USER     IN     VARCHAR2,
                         P_GLOBAL_V_WS_ID IN     VARCHAR2,
                         P_MESSAGE           OUT VARCHAR2)
    IS
        v_code    VARCHAR2(50) := UPPER(TRIM(FUNCTION_CODE));
        v_req     ba_out_reqs%ROWTYPE := open_request(P_PAGE_PK);
        v_item    ba_strg_req_items%ROWTYPE := item_row(P_ITEM_ROW_ID);
        v_confirm VARCHAR2(4000);
        PROCEDURE set_status (p_status IN NUMBER, p_activity IN NUMBER) IS
        BEGIN
            -- :BA_OUT_REQS.REQ_STA_CD := p_status + ACTIVITY 18-11-p_activity + DO_KEY('COMMIT_FORM')
            -- (PRE-UPDATE adds no activity: :GLOBAL.FROM_EXEC_FUNS = 1)
            add_activity(p_activity, request_key(v_req), P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
            UPDATE ba_out_reqs otrq SET otrq.req_sta_cd = p_status
             WHERE otrq.ROWID = CHARTOROWID(FORMS_APX.ROWID_FROM_URL(EXEC_FUNS.P_PAGE_PK));
        END set_status;
    BEGIN
        CHECK_FUNCTION(v_code, P_PAGE_PK, P_ITEM_ROW_ID, v_confirm);   -- the confirm was answered on the page
        P_MESSAGE := c_msg_saved;
        IF v_code = 'OUT_ALL' THEN
            out_items_of_request(v_req, v_item, NULL);
        ELSIF v_code = 'OUT_SELECTED_ITEMS' THEN
            out_items_of_request(v_req, v_item, v_item.strd_item_seq);
        ELSIF v_code = 'DEL_ALL' THEN
            delete_out_items(v_req);
        ELSIF v_code = 'TRNFR2REVIEW' THEN
            set_status(2, 4);
        ELSIF v_code = 'REJECT_REQ' THEN
            set_status(3, 5);
        ELSIF v_code = 'ACCEPT_REQ' THEN
            IF v_req.out_direction_cd IN (c_transhipment, c_transit) THEN
                check_moving_bl(v_req, v_item);
            END IF;
            set_status(4, 7);
        ELSIF v_code = 'CRRCT_REQ' THEN
            IF v_req.out_direction_cd IN (c_transhipment, c_transit) THEN
                uncheck_moving_bl(v_req);
            END IF;
            set_status(2, 8);
        ELSE
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_unknown_fun);
        END IF;
    END EXEC_FUNS;

    -- =========================================================================
    -- PACKAGE VERSION   (SELECT SPSS4300.PKG_VERSION FROM dual;)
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
    -- -- APEX-DA: BA_OUT_REQS.OUT_REQ_NBR.WHEN-VALIDATE-ITEM + OUT_REQ_DT.WHEN-NEW-ITEM-INSTANCE -> DA
    --    "OUT_REQ_NBR WHEN-VALIDATE-ITEM" (new record only): FOS OUT_REQ_NBR_VALIDATE_ITEM; Y -> Submit EXECUTE_QUERY,
    --    M -> search dialog 430001. OUT_REQ_NBR.KEY-LISTVAL / OUT_LOV_BUT (LOV form LOV_BA_OUT_REQS) = page 0 SEARCH.
    -- -- APEX-DA: IMPR_NBR.KEY-LISTVAL / IMPR_NBR_LOV_BUT (LOV form LOV_IMPR, :GLOBAL.IMPR_NAME) -> Popup LOV LOV_IMPR
    --    with the Additional Output ARBC_IMPR_NAME -> P4300_OUT_OWNR_NM; KEY-NEXT-ITEM -> DA "IMPR_NBR WHEN-VALIDATE-ITEM".
    -- -- APEX-DA: MNFST_LOV_BUT (LOV form LOV_VSSL_MFSTS, P_MFST_TYPE 2) / BL_SEQ_BUT (LOV_VSSL_BLS) -> Popup LOVs
    --    SPSS4300_MANIFEST_NUMBERS (output MFST_DT) / SPSS4300_MANIFEST_BLS, cascading on the port / type / manifest.
    -- -- APEX-DA: OUT_DIRECTION_CD.WHEN-VALIDATE-ITEM (Make_Field_Entrable of owner / importer / manifest) -> FOS clears
    --    the values; the entrable state is the Read Only condition after save (no client lock, spec D6).
    -- -- APEX-DA: BA_STRG_REQ_ITEMS.STRG_REQ_NBR.KEY-LISTVAL / STRG_REQ_LOV (LOV form LOV_BA_STRG_REQS, P_REQ_STA_CD 4)
    --    -> Popup LOV SPSS4300_STORAGE_REQUESTS (output STRG_REQ_DT); STRD_ITEM_SEQ.KEY-LISTVAL / STRG_ITEM_LOV (LOV form
    --    LOV_BA_STRG_ITEMS) -> Popup LOV SPSS4300_STORAGE_ITEMS; WHEN-VALIDATE-ITEM + EXECUTE_QUERY of the item -> DA
    --    "STRD_ITEM_SEQ WHEN-VALIDATE-ITEM" (FOS check, then Submit ITEM_QUERY).
    -- -- APEX-DA: BA_OUT_ITEMS.VSSL_ITEM_SEQ.KEY-LISTVAL / VBI_BUT (LOV form LOV_VSSL_BL_ITEMS) -> grid Popup LOV
    --    SPSS4300_BL_ITEMS; OUT_PKGS_QTY.WHEN-NEW-ITEM-INSTANCE (defaults = the item balance) -> column defaults from
    --    P4300_OUT_QTY_DEFAULT / P4300_OUT_WGT_DEFAULT.
    -- -- APEX-DA: hidden buttons OUT_ALL_ITEMS / CANCEL_ALL_OUT_ITEMS / PRESENT_TO_CUSTOMS / REJECT / ACCEPT / CORRECT /
    --    REVIEW_STRG_REQ (not on a canvas) -> not generated: the side-menu functions do the same.
END SPSS4300;
/
SHOW ERRORS
