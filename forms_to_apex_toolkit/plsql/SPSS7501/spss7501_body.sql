-- =============================================================================
-- Package body: SPSS7501   (matches spss7501_spec.sql - f345 standard)
-- Source form : SPSS7501.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 012
-- Author      : Claude Code     Created: 2026-12-09
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK (the page commits),
--        parameters named after their binds without I_ / IO_ / O_; page items P<page>_X -> P_X;
--        inside SQL every parameter is qualified with its member name; identifiers <= 30 bytes; no BOOLEAN in SQL.
-- Layout: CONSTANTS -> PRIVATE HELPERS -> f345 HELPERS -> FORM LEVEL -> BLOCK SEARCH_BLK -> BLOCK VC
--         -> DETAIL BLOCKS -> BLOCK VC_INSPCTS -> FUNCTIONS -> VERSION -> UI LOGIC (comments only).
-- Status: NOT COMPILED.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS7501
AS
    -- ACTIVITY.ADD_ACTIVITY(18, 5, <type>, <container key>)
    c_activity_object  CONSTANT NUMBER := 18;
    c_subject_cntnr    CONSTANT NUMBER := 5;
    c_key_date_format  CONSTANT VARCHAR2(30) := 'YYYY/MM/DD HH24:MI:SS';   -- FORM.PRE-FORM NLS_DATE_FORMAT

    -- Forms texts (verbatim)
    c_msg_pending_0     CONSTANT VARCHAR2(200) := 'يرجي استخدام الوظيفة تسجيل النتيجة المبدئية للحاوية';
    c_msg_pending_1     CONSTANT VARCHAR2(200) := 'النتيجة المبدئية قيد المراجعة';
    c_msg_pending_2     CONSTANT VARCHAR2(200) := 'تم تسجيل النتيجة من قبل محلل المستوي الثاني';
    c_msg_pending_3     CONSTANT VARCHAR2(200) := 'ادخال يدوي خاطئ';
    c_msg_pending_open  CONSTANT VARCHAR2(200) := 'توجد نتيجة معلقة عند محلل المستوي الثاني لابد من تسجيل النتيجة ';
    c_msg_governance    CONSTANT VARCHAR2(200) := 'لا يمكن تعديل النتيجة للحاوية داخل الحوكمة';
    c_msg_cleared       CONSTANT VARCHAR2(200) := 'تم فسح محتويات الحاوية سابقا';
    c_msg_pay_first     CONSTANT VARCHAR2(200) := 'يجب دفع البيان اولا قبل إدخال الحاوية أو تسجيل نتيجة';
    c_msg_reinspect     CONSTANT VARCHAR2(200) := 'خطأ يجب ادخال سبب اعادة الفحص';
    c_msg_deleted_xray  CONSTANT VARCHAR2(200) := 'تم إلغاء فحص هذه الحاوية على جهاز الأشعة المجاور - سوف يتم مسح البيانات الحالية';
    c_msg_duplicate_seq CONSTANT VARCHAR2(200) := 'يوجد أكثر من سجل بنفس التسلسل لنفس الإجراء ، تأكد من تسجيل سجل واحد فقط';
    c_msg_dcltn_screen  CONSTANT VARCHAR2(200) := 'لا يمكن تسجيل النتيجة الا من خلال شاشة البيان ';
    c_msg_xray_send     CONSTANT VARCHAR2(200) := 'خطأ أثناء ارسال البيانات الى نظام الفحص بالأشعة..برجاء الاتصال بالمساندة الفنية';
    c_msg_no_manual     CONSTANT VARCHAR2(200) := 'لم يتم تأكيد الفحص اليدوى للحاوية';
    c_msg_case_deleted  CONSTANT VARCHAR2(200) := 'سبق حذف هذه الحاوية من نظام الإشعة , سوف يتم الحذف من نظام الجمارك ';
    c_msg_xray_tech     CONSTANT VARCHAR2(200) := 'يوجد خطأ فني لا يمكن لنظام الفحص قبول حاوية جديدة .... راجع المساندة الفنية ';
    c_msg_no_host       CONSTANT VARCHAR2(200) := 'لا يمكن التعرف على مبنى الفحص بالأشعة لهذا الجهاز..رجاء مراجعة المساندة الفنية';
    c_msg_aeo           CONSTANT VARCHAR2(200) := 'هذا البيان يخص المشغل الاقتصادي المعتمد AEO';
    c_msg_not_selected  CONSTANT VARCHAR2(200) := '..... هذه الحاوية لم يتم اختيارها للأشعة ';   -- 013 (Forms 77)
    c_msg_no_data       CONSTANT VARCHAR2(200) := 'لا يوجد بيانات لعرضها';
    c_msg_bzms_service  CONSTANT VARCHAR2(200) := 'يوجد مشكلة بخدمة الاستعراض..سوف يتم حلها في اقرب وقت';
    c_msg_wrong_stage   CONSTANT VARCHAR2(200) := 'لا يمكن التعامل مع هذه الحاوية في المرحلة الحالية ، تأكد من صحة البيانات';
    c_msg_xray_result   CONSTANT VARCHAR2(200) := 'تسجيل نتيجة الاشعة للحاوية';
    c_msg_door_first    CONSTANT VARCHAR2(200) := 'لا يمكن إدخال الحاوية للإشعة قبل تسجيل نتيجة الفحص من الباب لحاويات البيان المحددة للفحص من الباب';
    c_msg_not_in_dcltn  CONSTANT VARCHAR2(200) := 'هذه الحاوية ليست ضمن حاويات البيان التى تم اختيارها للفحص بالاشعة ';
    c_msg_door_result   CONSTANT VARCHAR2(200) := 'لا يمكن إدخال الحاوية للإشعة قبل تسجيل نتيجة الفحص من الباب';
    c_msg_selected_once CONSTANT VARCHAR2(200) := 'هذه الحاوية سبق اختيارها للفحص بالاشعة من قبل ، ولا يمكن إدخالها مرة اخرى ';
    c_msg_no_entry      CONSTANT VARCHAR2(200) := 'البيانات لا تسمح بادخال الحاوية للفحص';
    c_msg_collect_first CONSTANT VARCHAR2(200) := 'يجب تحصيل البيان اولا';
    c_msg_not_confirmed CONSTANT VARCHAR2(200) := 'لم يتم تأكيد نتيجة الفحص ';
    c_msg_no_cancel     CONSTANT VARCHAR2(200) := 'البيانات لا تسمح بالغاء الاختيار';
    c_msg_result_error  CONSTANT VARCHAR2(200) := 'خطأ في بيانات نتيجة الفحص..رجاء مراجعة النتيجة';
    c_msg_different     CONSTANT VARCHAR2(200) := 'يوجد اختلاف بين نتيجة المشغل والمؤكد ، يجب العرض على على مشرف المجموعة، هل تريد الاستمرار ؟';
    c_msg_new_xray_cnfm CONSTANT VARCHAR2(200) := 'يوجد صورة أشعة تتطلب تأكيد نتيجة الفحص ،سيتم عرض بيانات الحاوية المعروض صورتها';
    c_msg_many_images   CONSTANT VARCHAR2(200) := 'يوجد أكثر من صورة لنفس الجهاز في إنتظار نتيجة الفحص ، سيتم التحول إلى التشغيل اليدوي';
    c_msg_has_xresult   CONSTANT VARCHAR2(200) := 'يوجد نتائج لفحص الحاوية لا يمكن حذفها';
    c_msg_manual_result CONSTANT VARCHAR2(200) := 'يوجد نتيجة فحص يدوي سيتم الغاء فحص الاشعة فقط';
    c_msg_manual_select CONSTANT VARCHAR2(200) := 'يوجد اختيار فحص يدوي واشعة سيتم الغاء فحص الاشعة فقط';
    c_msg_cancel_done   CONSTANT VARCHAR2(200) := 'تم الغاء الاختيار للاشعة بنجاح';
    c_msg_deleted       CONSTANT VARCHAR2(200) := 'تم الحذف';
    c_msg_not_linked    CONSTANT VARCHAR2(200) := 'الحاوية غير مربوطة على بيان جمركي';
    -- APEX-only texts (Forms: a silent FORM_TRIGGER_FAILURE, a called form, a disabled function) - review at UAT
    c_msg_no_record     CONSTANT VARCHAR2(200) := 'لا توجد حاوية معروضة، أدخل رقم الحاوية أولاً';
    c_msg_search_req    CONSTANT VARCHAR2(200) := 'يجب إدخال رقم الحاوية';
    c_msg_not_shown     CONSTANT VARCHAR2(200) := 'لا يمكن عرض بيانات هذه الحاوية في المرحلة الحالية';
    c_msg_fun_disabled  CONSTANT VARCHAR2(200) := 'هذه الوظيفة غير متاحة في الحالة الحالية';
    c_msg_unknown_fun   CONSTANT VARCHAR2(200) := 'خطأ داخلي في أكواد الوظائف - إتصل بالمساندة الفنية';
    c_msg_not_converted CONSTANT VARCHAR2(200) := 'هذه الوظيفة تفتح شاشة لم تحول بعد إلى APEX';
    c_msg_auto_mode     CONSTANT VARCHAR2(200) := 'تم التحويل إلى التشغيل الآلي';
    c_msg_manual_mode   CONSTANT VARCHAR2(200) := 'تم التحويل إلى التشغيل اليدوي';
    c_msg_saved         CONSTANT VARCHAR2(200) := 'تم حفظ إجراء الفحص';
    c_msg_ard_setting   CONSTANT VARCHAR2(200) := 'إعداد خادم التقارير غير معرف (SC_PORT_SETTING 999): ';
    c_print_after_save  CONSTANT VARCHAR2(200) := 'طباعة نتيجة فحص الحاوية';          -- POST-DATABASE-COMMIT P_MODULE_NAME
    c_print_function    CONSTANT VARCHAR2(200) := 'تقرير نتيجة فحص الحاوية بالأشعة';  -- SC_SYSTEM_OBJECTS 5903 (SPSS8956)
    -- LOV_PENDING_RSLTS texts (verbatim, version 010)
    c_label_send_approval  CONSTANT VARCHAR2(200) := 'إرسال النتيجة المبدئية للموافقة';   -- BTN_SND label
    c_label_send           CONSTANT VARCHAR2(200) := 'ارسال النتيجة';
    c_msg_cntnr_deleted    CONSTANT VARCHAR2(200) := 'تم إلغاء فحص هذه الحاوية على جهاز الأشعة المجاور - سوف يتم مسح البيانات الحالية';
    c_msg_result_saved     CONSTANT VARCHAR2(200) := 'تم تسجيل النتيجة';
    c_msg_sent_second_level CONSTANT VARCHAR2(200) := 'تم ارسال النتيجة الي موظف المستوي الثاني';
    c_msg_under_review     CONSTANT VARCHAR2(200) := 'نتيجة الاشعة المبدئية قيد المراجعة';
    c_msg_remarks_required CONSTANT VARCHAR2(200) := 'يلزم تسجيل الملاحظات والملاحظات الداخلية';
    c_remark_first_level   CONSTANT VARCHAR2(200) := 'ملاحظة المستوي الاول';
    c_remark_supervisor    CONSTANT VARCHAR2(200) := 'ملاحظة مشرف المستوي الاول';
    c_msg_result_required  CONSTANT VARCHAR2(200) := 'يجب اختيار النتيجة';   -- APEX-only (Forms: the list is never empty)

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================

    -- add_message / add_activity / setting_number moved to FORMS_APX 009 (ADD_MESSAGE, ADD_ACTIVITY,
    -- CUSTOMS_SETTING_NUMBER); the helpers below read this form's tables.

    -- (declared before the first subprogram: a package body allows no declaration after one - PLS-00103)
    -- the parameters PU CALL_PENDING_RSLTS_LOV passes, read again from the container (P_PAGE_PK)
    TYPE t_pending_parameters IS RECORD (
        vc            vssl_cntnrs%ROWTYPE,
        inspct_seq    NUMBER,          -- P_INSPCT_ACTN_SEQ: MAX(INSPCT_ACTN_SEQ) of the container
        xray_scan_id  VARCHAR2(500),   -- P_XRAY_SCAN_ID of that action
        dcltn_nbr     NUMBER,          -- P_DCLTN_ISN = SEA_DLVY_ITEMS.DCLTN_NBR (a declaration number, as Forms)
        dcltn_dt      DATE,            -- P_DCLTN_DT
        mfst_port_cd  NUMBER,          -- P_MFST_PORT_CD
        req_cnt       NUMBER);         -- P_REQ_CNT: BOUND_STRG_REQ rows of the BL (CR-7154)

    -- the container shown (P0_PAGE_PK = ROWID of VSSL_CNTNRS); NULL row when none
    FUNCTION cntnr_row (p_page_pk IN VARCHAR2) RETURN vssl_cntnrs%ROWTYPE
    IS
        v_row vssl_cntnrs%ROWTYPE;
    BEGIN
        IF p_page_pk IS NOT NULL THEN
            SELECT vc.* INTO v_row FROM vssl_cntnrs vc WHERE vc.ROWID = CHARTOROWID(FORMS_APX.ROWID_FROM_URL(p_page_pk));
        END IF;
        RETURN v_row;
    EXCEPTION
        WHEN NO_DATA_FOUND OR VALUE_ERROR OR SYS_INVALID_ROWID THEN
            RETURN v_row;
    END cntnr_row;

    -- the container, or the message of a missing one
    FUNCTION open_cntnr (p_page_pk IN VARCHAR2) RETURN vssl_cntnrs%ROWTYPE
    IS
        v_row vssl_cntnrs%ROWTYPE := cntnr_row(p_page_pk);
    BEGIN
        IF v_row.cntnr_seq IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_record);
        END IF;
        RETURN v_row;
    END open_cntnr;

    -- the ACTIVITY key PORT!TYPE!NBR!DT!SEQ of PRE-INSERT / CANCEL_CNTNR_XRAY
    FUNCTION cntnr_key (p_vc IN vssl_cntnrs%ROWTYPE) RETURN VARCHAR2
    IS
    BEGIN
        RETURN p_vc.port_cd || '!' || p_vc.mfst_type || '!' || p_vc.mfst_nbr || '!'
               || TO_CHAR(p_vc.mfst_dt, c_key_date_format) || '!' || p_vc.cntnr_seq;
    END cntnr_key;

    -- the X-ray flags of PU GET_XRAY_VAR (:GLOBAL.XRAY_*)
    FUNCTION xray_flag (p_name IN VARCHAR2, p_default IN VARCHAR2) RETURN VARCHAR2
    IS
    BEGIN
        RETURN NVL(gnrl.get_customs_setting(p_name, 18), p_default);
    END xray_flag;

    FUNCTION confirm_user_exists RETURN VARCHAR2
    IS
    BEGIN
        RETURN xray_flag('XRAY_CNFRM_USR_EXIST', 'N');
    END confirm_user_exists;

    -- REP.Run_Product SPSS8956 -> ardpdf link of SPSS8956_ARD.ARD_SPSS8956 (as SPSS6510.ard_link); the parameters in
    -- the order of the RDF user parameters (plsql/SPSS7501/SPSS8956_ARD_spec.sql)
    FUNCTION inspection_result_link (p_vc            IN vssl_cntnrs%ROWTYPE,
                                     p_dcltn_isn     IN VARCHAR2,
                                     p_curr_port_cd  IN NUMBER,
                                     p_dcltn_mode    IN NUMBER,
                                     p_module_name   IN VARCHAR2) RETURN VARCHAR2
    IS
        v_url    VARCHAR2(4000);
        v_values apex_t_varchar2;
        FUNCTION setting (p_name IN VARCHAR2) RETURN VARCHAR2 IS
            v_value sc_port_setting.var_value%TYPE;
        BEGIN
            SELECT MAX(s.var_value) INTO v_value FROM sc_port_setting s
             WHERE s.port_cd = 99 AND s.sysobj_id = 999 AND s.var_name = setting.p_name;
            IF v_value IS NULL THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_ard_setting || p_name);
            END IF;
            RETURN v_value;
        END setting;
    BEGIN
        v_values := apex_t_varchar2(TO_CHAR(p_curr_port_cd), p_dcltn_isn, p_vc.cntnr_mrk, TO_CHAR(p_vc.mfst_type),
                                    TO_CHAR(p_vc.mfst_nbr), TO_CHAR(p_vc.mfst_dt, 'YYYY-MM-MI'), TO_CHAR(p_vc.cntnr_seq),
                                    TO_CHAR(p_vc.port_cd), TO_CHAR(p_dcltn_mode), p_module_name, NULL);
        v_url := setting('ARD_URL');
        v_url := v_url || CASE WHEN INSTR(v_url, '?') > 0 THEN CHR(38) ELSE '?' END
                 || 'func_name=LIB_APX_USR.SPSS8956_ARD.ARD_SPSS8956';
        FOR i IN 1 .. v_values.COUNT LOOP
            v_url := v_url || CHR(38) || 'P_PARAMETER' || i || '=' || UTL_URL.ESCAPE(v_values(i), TRUE, 'UTF-8');
        END LOOP;
        RETURN v_url || CHR(38) || 'DsName=' || UTL_URL.ESCAPE(setting('ARD_DSNAME'), TRUE, 'UTF-8');
    END inspection_result_link;

    -- :PARAMETER.P_WS_ID2 of GET_XRAY_VAR: the confirming station works on the images of its X-ray station
    FUNCTION work_station (p_ws_id IN VARCHAR2, p_oprtn_mode IN NUMBER) RETURN VARCHAR2
    IS
        v_ws_id VARCHAR2(100) := p_ws_id;
    BEGIN
        IF confirm_user_exists = 'Y' AND p_oprtn_mode = 7 THEN
            SELECT xcs.cstms_ws_id INTO v_ws_id FROM xray_customs_stations xcs WHERE xcs.cstms_ws_id2 = p_ws_id;
        END IF;
        RETURN v_ws_id;
    END work_station;

    -- PU GET_WS_HOST
    FUNCTION ws_host (p_ws_id2 IN VARCHAR2) RETURN VARCHAR2
    IS
        v_host VARCHAR2(100);
    BEGIN
        SELECT xcs.xray_building_host INTO v_host FROM xray_customs_stations xcs WHERE xcs.cstms_ws_id = p_ws_id2;
        RETURN v_host;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_host);
            RETURN NULL;
    END ws_host;

    -- PU GET_WS_URL (the method is not used by Forms either)
    FUNCTION ws_url (p_ws_id IN VARCHAR2) RETURN VARCHAR2
    IS
        v_url VARCHAR2(1000);
    BEGIN
        SELECT st.ws_url INTO v_url
          FROM (SELECT x1.cstms_ws_id, x1.ws_url FROM xray_cstms_stations x1
                UNION
                SELECT x2.cstms_ws_id, x2.ws_url FROM xray_customs_stations x2) st
         WHERE st.cstms_ws_id = p_ws_id;
        RETURN v_url;
    END ws_url;

    -- PU GET_PORT_CD (SC_PORT_SETTING PORT_CD)
    -- SUGGESTION: Forms reads the one PORT_CD row of the client's local SC_PORT_SETTING; the central table has one
    --             row per port, so the first row is taken here - confirm at UAT (spec D10).
    FUNCTION setting_port_cd RETURN NUMBER
    IS
        v_port_cd NUMBER;
    BEGIN
        SELECT TO_NUMBER(sps.var_value) INTO v_port_cd FROM sc_port_setting sps
         WHERE sps.var_name = 'PORT_CD' AND ROWNUM = 1;
        RETURN v_port_cd;
    END setting_port_cd;

    -- :PARAMETER.P_LCL_NSP_BY_DCLN_DT of WHEN-NEW-FORM-INSTANCE (format 'YYYY-MM-MI' kept from Forms)
    FUNCTION local_inspection_date RETURN DATE
    IS
    BEGIN
        RETURN TO_DATE(NVL(gnrl.get_customs_setting('LCL_NSP_BY_DCLN_DT', 18), '1450-01-01'), 'YYYY-MM-MI');
    END local_inspection_date;

    -- the date of the caller's declaration (NULL when none)
    FUNCTION declaration_date (p_port_cd IN NUMBER, p_dcltn_isn IN NUMBER) RETURN DATE
    IS
        v_dt DATE;
    BEGIN
        IF p_dcltn_isn IS NOT NULL THEN
            SELECT d.dcltn_dt INTO v_dt FROM declarations d WHERE d.port_cd = p_port_cd AND d.dcltn_isn = p_dcltn_isn;
        END IF;
        RETURN v_dt;
    END declaration_date;

    -- PU GET_ORG_DCLTN_STATUS: the status before a suspension
    FUNCTION org_dcltn_status (p_port_cd IN NUMBER, p_dcltn_isn IN NUMBER) RETURN NUMBER
    IS
        v_sta_cd  NUMBER;
        v_type_cd NUMBER;
        v_org     NUMBER;
    BEGIN
        BEGIN
            SELECT d.dcltn_sta_cd, d.dcltn_type_cd INTO v_sta_cd, v_type_cd
              FROM declarations d WHERE d.port_cd = p_port_cd AND d.dcltn_isn = p_dcltn_isn;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                RETURN NULL;
        END;
        IF NOT (v_type_cd IN (1, 2) AND v_sta_cd = 6) AND NOT (v_type_cd IN (3, 4, 5, 6) AND v_sta_cd = 8) THEN
            v_org := v_sta_cd;
        ELSE
            BEGIN
                SELECT ds.dcltn_sta_cd INTO v_org
                  FROM (SELECT s.dcltn_sta_cd FROM dcltn_suspns s
                         WHERE s.port_cd = p_port_cd AND s.dcltn_isn = p_dcltn_isn
                         ORDER BY s.suspn_seq DESC) ds
                 WHERE ROWNUM = 1;
            EXCEPTION
                WHEN NO_DATA_FOUND THEN
                    NULL;
            END;
        END IF;
        RETURN v_org;
    END org_dcltn_status;

    -- PU ALL_ITEM_NOT_ENTER (1 = TRUE: no item but destroy / re-export / seizure)
    FUNCTION all_item_not_enter (p_port_cd IN NUMBER, p_dcltn_isn IN NUMBER) RETURN NUMBER
    IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_count FROM dcltn_items di
         WHERE di.port_cd = p_port_cd AND di.dcltn_isn = p_dcltn_isn
           AND di.duty_type NOT IN (consts.get_const_val('DCLTN.DT_DESTROY'), consts.get_const_val('DCLTN.DT_RE_EXPORT'),
                                    consts.get_const_val('DCLTN.DT_SEIZER'));
        RETURN CASE WHEN v_count > 0 THEN 0 ELSE 1 END;
    END all_item_not_enter;

    -- PU GET_DCLTN_FROM_CNTNR_MARK (the declaration of the delivery order of the container)
    PROCEDURE dcltn_from_cntnr_mark (p_port_cd   IN  NUMBER,
                                     p_mark      IN  VARCHAR2,
                                     p_dcltn_isn OUT NUMBER)
    IS
        v_port_cd   NUMBER;
        v_mfst_type NUMBER;
        v_mfst_nbr  NUMBER;
        v_mfst_dt   DATE;
        v_cntnr_seq NUMBER;
        v_err_msg   VARCHAR2(500);
    BEGIN
        p_dcltn_isn := NULL;
        agt.get_cntnr_from_mark(p_mark, v_port_cd, v_mfst_type, v_mfst_nbr, v_mfst_dt, v_cntnr_seq, v_err_msg);
        SELECT DISTINCT sdo.dcltn_isn INTO p_dcltn_isn
          FROM sea_dlvy_orders sdo, sea_dlvy_items sdi, vssl_bl_items vbi
         WHERE vbi.port_cd = v_port_cd AND vbi.mfst_type = v_mfst_type AND vbi.mfst_nbr = v_mfst_nbr
           AND vbi.mfst_dt = v_mfst_dt AND vbi.cntnr_seq = v_cntnr_seq
           AND sdi.mfst_port_cd = vbi.port_cd AND sdi.mfst_type = vbi.mfst_type AND sdi.mfst_nbr = vbi.mfst_nbr
           AND sdi.mfst_dt = vbi.mfst_dt AND sdi.bl_seq = vbi.bl_seq AND sdi.item_seq = vbi.item_seq
           AND sdo.port_cd = sdi.port_cd AND sdo.shpg_agnt_nbr = sdi.shpg_agnt_nbr AND sdo.do_nbr = sdi.do_nbr
           AND sdo.do_iss_dt = sdi.do_iss_dt AND sdo.port_cd = p_port_cd;
    EXCEPTION
        WHEN OTHERS THEN
            p_dcltn_isn := NULL;        -- Forms: V_ERR_MSG only (not shown by the callers)
    END dcltn_from_cntnr_mark;

    -- the payment rule of KEY-NEXT-ITEM / PRE-INSERT: 1 = the declaration must be paid first
    FUNCTION must_pay_first (p_mark IN VARCHAR2, p_dcltn_isn IN NUMBER, p_curr_port_cd IN NUMBER) RETURN NUMBER
    IS
    BEGIN
        IF p_dcltn_isn IS NOT NULL
           AND org_dcltn_status(p_curr_port_cd, p_dcltn_isn) < 5
           AND all_item_not_enter(p_curr_port_cd, p_dcltn_isn) = 0
           AND xray_sea.is_xray_auto_selected(p_curr_port_cd, p_mark) = 0
           AND xray_flag('XR_ALOW_INSP_BEF_COL', 'N') <> 'Y' THEN
            RETURN 1;
        END IF;
        RETURN 0;
    END must_pay_first;

    -- PU CHK_PENDING_RSLT (0 none / reopened, 1 under review, 2 analysed, 3 wrong manual entry); 013: PU
    -- CHK_PENDING_RSLT_EXP (export, Forms 77) has the same body and is this function
    FUNCTION chk_pending_rslt (p_vc IN vssl_cntnrs%ROWTYPE) RETURN NUMBER
    IS
        v_seq    NUMBER;
        v_count  NUMBER;
        v_status NUMBER;
        v_result NUMBER;
    BEGIN
        SELECT MAX(ci.inspct_actn_seq) INTO v_seq FROM vssl_cntnr_inspcts ci
         WHERE ci.port_cd = p_vc.port_cd AND ci.mfst_type = p_vc.mfst_type AND ci.mfst_nbr = p_vc.mfst_nbr
           AND ci.mfst_dt = p_vc.mfst_dt AND ci.cntnr_seq = p_vc.cntnr_seq;
        SELECT COUNT(*) INTO v_count FROM xray_pending_results xp
         WHERE xp.request_type IN (1, 2) AND xp.port_cd = p_vc.port_cd AND xp.mfst_type = p_vc.mfst_type
           AND xp.mfst_nbr = p_vc.mfst_nbr AND xp.mfst_dt = p_vc.mfst_dt AND xp.cntnr_seq = p_vc.cntnr_seq
           AND xp.cntnr_inspct_actn_seq = v_seq;
        IF v_count > 0 THEN
            -- SUGGESTION: Forms SELECT INTO fails on two requests of one action; the first is taken here
            SELECT xp.action_status INTO v_status FROM xray_pending_results xp
             WHERE xp.request_type IN (1, 2) AND xp.port_cd = p_vc.port_cd AND xp.mfst_type = p_vc.mfst_type
               AND xp.mfst_nbr = p_vc.mfst_nbr AND xp.mfst_dt = p_vc.mfst_dt AND xp.cntnr_seq = p_vc.cntnr_seq
               AND xp.cntnr_inspct_actn_seq = v_seq AND ROWNUM = 1;
            IF v_status IS NULL THEN
                v_result := 1;
            ELSIF v_status IN (1, 2) THEN
                v_result := 2;
            ELSIF v_status = 5 THEN
                v_result := 3;
            ELSIF v_status = 6 AND FORMS_APX.CUSTOMS_SETTING_NUMBER('WRONG_ENTRY', 21) = 1 THEN
                v_result := 0;
            END IF;
        ELSE
            v_result := 0;
        END IF;
        RETURN v_result;
    END chk_pending_rslt;

    -- PU CHK_PENDING_RSLT_SPRVSR (1 = open request, else 0)
    FUNCTION chk_pending_rslt_sprvsr (p_vc IN vssl_cntnrs%ROWTYPE) RETURN NUMBER
    IS
        v_seq   NUMBER;
        v_count NUMBER;
    BEGIN
        SELECT MAX(ci.inspct_actn_seq) INTO v_seq FROM vssl_cntnr_inspcts ci
         WHERE ci.port_cd = p_vc.port_cd AND ci.mfst_type = p_vc.mfst_type AND ci.mfst_nbr = p_vc.mfst_nbr
           AND ci.mfst_dt = p_vc.mfst_dt AND ci.cntnr_seq = p_vc.cntnr_seq;
        SELECT COUNT(*) INTO v_count FROM xray_pending_results xp
         WHERE xp.request_type IN (1, 2) AND xp.port_cd = p_vc.port_cd AND xp.mfst_type = p_vc.mfst_type
           AND xp.mfst_nbr = p_vc.mfst_nbr AND xp.mfst_dt = p_vc.mfst_dt AND xp.cntnr_seq = p_vc.cntnr_seq
           AND xp.cntnr_inspct_actn_seq = v_seq AND xp.action_status IS NULL;
        RETURN CASE WHEN v_count > 0 THEN 1 ELSE 0 END;
    EXCEPTION
        WHEN OTHERS THEN
            RETURN 0;
    END chk_pending_rslt_sprvsr;

    -- the text of a pending result code
    FUNCTION pending_text (p_code IN NUMBER) RETURN VARCHAR2
    IS
    BEGIN
        RETURN CASE p_code WHEN 0 THEN c_msg_pending_0 WHEN 1 THEN c_msg_pending_1
                           WHEN 2 THEN c_msg_pending_2 WHEN 3 THEN c_msg_pending_3 END;
    END pending_text;

    -- the pending result message of modes 3 / 4 (WHEN-LIST-CHANGED / WHEN-VALIDATE-ITEM / PRE-INSERT); mode 4 reads
    -- the supervisor check for 0 and the operator check for 1 / 2 / 3, as Forms does
    FUNCTION pending_code (p_vc IN vssl_cntnrs%ROWTYPE, p_oprtn_mode IN NUMBER) RETURN NUMBER
    IS
    BEGIN
        IF p_oprtn_mode = 3 AND FORMS_APX.CUSTOMS_SETTING_NUMBER('PENDING_RSLT_SETTING', 21) = 1 AND p_vc.mfst_type = 1 THEN
            RETURN chk_pending_rslt(p_vc);
        ELSIF p_oprtn_mode = 3 AND FORMS_APX.CUSTOMS_SETTING_NUMBER('PENDING_RSLT_EXP', 21) = 1 AND p_vc.mfst_type = 2 THEN
            RETURN chk_pending_rslt(p_vc);                 -- 013: CHK_PENDING_RSLT_EXP (Forms 77)
        ELSIF p_oprtn_mode = 4 AND FORMS_APX.CUSTOMS_SETTING_NUMBER('PENDING_RSLT_SPRVISR', 21) = 1 AND p_vc.mfst_type = 1 THEN
            IF chk_pending_rslt_sprvsr(p_vc) = 0 THEN
                RETURN 0;
            END IF;
            RETURN chk_pending_rslt(p_vc);
        END IF;
        RETURN NULL;
    END pending_code;

    -- PU CHECK_XRAY_WITHOUT_ENTRY
    FUNCTION check_xray_without_entry (p_vc IN vssl_cntnrs%ROWTYPE) RETURN NUMBER
    IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_count FROM vssl_cntnr_inspcts vi1
         WHERE vi1.port_cd = p_vc.port_cd AND vi1.mfst_type = p_vc.mfst_type AND vi1.mfst_nbr = p_vc.mfst_nbr
           AND vi1.mfst_dt = p_vc.mfst_dt AND vi1.cntnr_seq = p_vc.cntnr_seq AND vi1.inspct_actn_cd = 5
           AND vi1.inspct_sta_cd <> 2
           AND NOT EXISTS (SELECT 1 FROM vssl_cntnr_inspcts vi2
                            WHERE vi2.port_cd = p_vc.port_cd AND vi2.mfst_type = p_vc.mfst_type
                              AND vi2.mfst_nbr = p_vc.mfst_nbr AND vi2.mfst_dt = p_vc.mfst_dt
                              AND vi2.cntnr_seq = p_vc.cntnr_seq AND vi2.inspct_actn_cd = 0 AND vi2.inspct_sta_cd <> 2);
        RETURN v_count;
    END check_xray_without_entry;

    -- PU CHECK_XRAY_ENTRY_BEFOR
    FUNCTION check_xray_entry_befor (p_vc IN vssl_cntnrs%ROWTYPE) RETURN NUMBER
    IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_count FROM vssl_cntnr_inspcts vi1
         WHERE vi1.port_cd = p_vc.port_cd AND vi1.mfst_type = p_vc.mfst_type AND vi1.mfst_nbr = p_vc.mfst_nbr
           AND vi1.mfst_dt = p_vc.mfst_dt AND vi1.cntnr_seq = p_vc.cntnr_seq AND vi1.inspct_actn_cd = 0
           AND vi1.inspct_sta_cd <> 2
           AND NOT EXISTS (SELECT 1 FROM vssl_cntnr_inspcts vi2
                            WHERE vi2.port_cd = p_vc.port_cd AND vi2.mfst_type = p_vc.mfst_type
                              AND vi2.mfst_nbr = p_vc.mfst_nbr AND vi2.mfst_dt = p_vc.mfst_dt
                              AND vi2.cntnr_seq = p_vc.cntnr_seq AND vi2.inspct_actn_cd = 1 AND vi2.inspct_sta_cd <> 2
                              AND vi2.inspct_actn_seq > vi1.inspct_actn_seq);
        RETURN v_count;
    END check_xray_entry_befor;

    -- PU CHECK_INSEPRCT_MANUAL
    FUNCTION check_inseprct_manual (p_vc IN vssl_cntnrs%ROWTYPE, p_dcltn_isn IN NUMBER) RETURN NUMBER
    IS
        v_any   NUMBER := CASE WHEN NVL(gnrl.get_customs_setting('CHECK_INSPECT_MANUAL', 21), '0') = '0' THEN 0 ELSE 1 END;
        v_count NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_count FROM vssl_cntnr_inspcts vi1
         WHERE vi1.port_cd = p_vc.port_cd AND vi1.mfst_type = p_vc.mfst_type AND vi1.mfst_nbr = p_vc.mfst_nbr
           AND vi1.mfst_dt = p_vc.mfst_dt AND vi1.cntnr_seq = p_vc.cntnr_seq
           AND ((vi1.inspct_actn_cd = 5 AND vi1.inspct_result_cd = 8
                 AND (vi1.dcltn_isn = p_dcltn_isn OR vi1.dcltn_isn IS NULL OR (v_any = 1 AND p_dcltn_isn IS NULL)))
                OR (vi1.inspct_actn_cd = 1 AND vi1.inspct_result_cd = 2 AND vi1.inspct_sta_cd <> 2))
           AND NOT EXISTS (SELECT 1 FROM vssl_cntnr_inspcts vi2
                            WHERE vi2.port_cd = p_vc.port_cd AND vi2.mfst_type = p_vc.mfst_type
                              AND vi2.mfst_nbr = p_vc.mfst_nbr AND vi2.mfst_dt = p_vc.mfst_dt
                              AND vi2.cntnr_seq = p_vc.cntnr_seq AND vi2.inspct_actn_cd = 2 AND vi2.inspct_sta_cd <> 2
                              AND (vi2.dcltn_isn = p_dcltn_isn OR vi2.dcltn_isn IS NULL));
        RETURN v_count;
    END check_inseprct_manual;

    -- PU CHK_CONFRM_RSLT (1 = the X-ray result is confirmed)
    FUNCTION chk_confrm_rslt (p_vc IN vssl_cntnrs%ROWTYPE) RETURN NUMBER
    IS
        v_result1 NUMBER;
        v_count   NUMBER := 0;
        v_ret     NUMBER := 0;
    BEGIN
        IF confirm_user_exists = 'Y' AND p_vc.mfst_type = 1 THEN
            FOR r IN (SELECT ci.inspct_result_cd FROM vssl_cntnr_inspcts ci
                       WHERE ci.port_cd = p_vc.port_cd AND ci.mfst_type = p_vc.mfst_type AND ci.mfst_nbr = p_vc.mfst_nbr
                         AND ci.mfst_dt = p_vc.mfst_dt AND ci.cntnr_seq = p_vc.cntnr_seq AND ci.inspct_actn_cd = 1) LOOP
                v_result1 := r.inspct_result_cd;
            END LOOP;
            FOR r IN (SELECT ci.inspct_result_cd FROM vssl_cntnr_inspcts ci
                       WHERE ci.port_cd = p_vc.port_cd AND ci.mfst_type = p_vc.mfst_type AND ci.mfst_nbr = p_vc.mfst_nbr
                         AND ci.mfst_dt = p_vc.mfst_dt AND ci.cntnr_seq = p_vc.cntnr_seq AND ci.inspct_actn_cd = 3
                       ORDER BY ci.inspct_actn_seq) LOOP
                v_count := v_count + 1;
                IF v_result1 = r.inspct_result_cd AND v_count = 1 THEN
                    v_ret := 1;
                    EXIT;
                END IF;
            END LOOP;
            IF v_ret = 0 AND v_count > 1 THEN
                v_ret := 1;
            END IF;
        ELSE
            v_ret := 1;
        END IF;
        RETURN v_ret;
    END chk_confrm_rslt;

    -- PU CHK_DOOR_INSPCT_RSLT_EXIST (0 = a container of the declaration chosen for the door inspection has no result)
    FUNCTION chk_door_inspct_rslt_exist (p_dcltn_isn    IN NUMBER,
                                         p_dcltn_mode   IN NUMBER,
                                         p_curr_port_cd IN NUMBER) RETURN NUMBER
    IS
        v_count NUMBER;
    BEGIN
        IF p_dcltn_mode = 2 THEN
            SELECT COUNT(*) INTO v_count
              FROM vssl_bls vbs, vssl_bl_items vss, vssl_cntnr_inspcts vci
             WHERE vss.port_cd = vbs.port_cd AND vss.mfst_type = vbs.mfst_type AND vss.mfst_nbr = vbs.mfst_nbr
               AND vss.mfst_dt = vbs.mfst_dt AND vss.bl_seq = vbs.bl_seq
               AND vci.port_cd = vss.port_cd AND vci.mfst_type = vss.mfst_type AND vci.mfst_nbr = vss.mfst_nbr
               AND vci.mfst_dt = vss.mfst_dt AND vci.cntnr_seq = vss.cntnr_seq
               AND vbs.port_cd = p_curr_port_cd AND vbs.dcltn_isn = p_dcltn_isn
               AND vci.inspct_actn_cd = 5 AND vci.inspct_result_cd = 7
               AND NOT EXISTS (SELECT 1 FROM vssl_bls b2, vssl_bl_items i2, vssl_cntnr_inspcts c2
                                WHERE i2.port_cd = b2.port_cd AND i2.mfst_type = b2.mfst_type AND i2.mfst_nbr = b2.mfst_nbr
                                  AND i2.mfst_dt = b2.mfst_dt AND i2.bl_seq = b2.bl_seq
                                  AND c2.port_cd = i2.port_cd AND c2.mfst_type = i2.mfst_type AND c2.mfst_nbr = i2.mfst_nbr
                                  AND c2.mfst_dt = i2.mfst_dt AND c2.cntnr_seq = i2.cntnr_seq
                                  AND b2.port_cd = p_curr_port_cd AND b2.dcltn_isn = p_dcltn_isn
                                  AND c2.inspct_actn_cd = 6 AND c2.inspct_result_cd = 6
                                  AND c2.port_cd = vci.port_cd AND c2.mfst_type = vci.mfst_type
                                  AND c2.mfst_nbr = vci.mfst_nbr AND c2.mfst_dt = vci.mfst_dt
                                  AND c2.cntnr_seq = vci.cntnr_seq);
        ELSE
            SELECT COUNT(*) INTO v_count
              FROM sea_dlvy_orders ad, sea_dlvy_items sdi, vssl_bl_items vss, vssl_cntnr_inspcts vci
             WHERE ad.port_cd = sdi.port_cd AND ad.shpg_agnt_nbr = sdi.shpg_agnt_nbr AND ad.do_nbr = sdi.do_nbr
               AND ad.do_iss_dt = sdi.do_iss_dt AND vss.port_cd = sdi.mfst_port_cd AND vss.mfst_type = sdi.mfst_type
               AND vss.mfst_nbr = sdi.mfst_nbr AND vss.mfst_dt = sdi.mfst_dt AND vss.bl_seq = sdi.bl_seq
               AND vss.item_seq = sdi.item_seq
               AND vci.port_cd = vss.port_cd AND vci.mfst_type = vss.mfst_type AND vci.mfst_nbr = vss.mfst_nbr
               AND vci.mfst_dt = vss.mfst_dt AND vci.cntnr_seq = vss.cntnr_seq
               AND ad.port_cd = p_curr_port_cd AND ad.dcltn_isn = p_dcltn_isn
               AND vci.inspct_actn_cd = 5 AND vci.inspct_result_cd = 7
               AND NOT EXISTS (SELECT 1 FROM sea_dlvy_orders a2, sea_dlvy_items s2, vssl_bl_items i2, vssl_cntnr_inspcts c2
                                WHERE a2.port_cd = s2.port_cd AND a2.shpg_agnt_nbr = s2.shpg_agnt_nbr
                                  AND a2.do_nbr = s2.do_nbr AND a2.do_iss_dt = s2.do_iss_dt
                                  AND i2.port_cd = s2.mfst_port_cd AND i2.mfst_type = s2.mfst_type
                                  AND i2.mfst_nbr = s2.mfst_nbr AND i2.mfst_dt = s2.mfst_dt AND i2.bl_seq = s2.bl_seq
                                  AND i2.item_seq = s2.item_seq
                                  AND c2.port_cd = i2.port_cd AND c2.mfst_type = i2.mfst_type AND c2.mfst_nbr = i2.mfst_nbr
                                  AND c2.mfst_dt = i2.mfst_dt AND c2.cntnr_seq = i2.cntnr_seq
                                  AND a2.port_cd = p_curr_port_cd AND a2.dcltn_isn = p_dcltn_isn
                                  AND c2.inspct_actn_cd = 6 AND c2.inspct_result_cd = 6
                                  AND c2.port_cd = vci.port_cd AND c2.mfst_type = vci.mfst_type
                                  AND c2.mfst_nbr = vci.mfst_nbr AND c2.mfst_dt = vci.mfst_dt
                                  AND c2.cntnr_seq = vci.cntnr_seq);
        END IF;
        RETURN CASE WHEN v_count > 0 THEN 0 ELSE 1 END;
    END chk_door_inspct_rslt_exist;

    -- PU CHECK_MANUAL (1 = no manual inspection waits for its confirmation)
    FUNCTION check_manual (p_vc IN vssl_cntnrs%ROWTYPE) RETURN NUMBER
    IS
        v_count NUMBER;
    BEGIN
        IF xray_flag('MNUL_CNFRM_USR_EXIST', 'N') <> 'Y' THEN
            RETURN 1;
        END IF;
        -- Forms reads the first manual inspection (action 2) only: confirmed when action 4 follows it
        FOR r IN (SELECT ci.inspct_actn_seq FROM vssl_cntnr_inspcts ci
                   WHERE ci.port_cd = p_vc.port_cd AND ci.mfst_type = p_vc.mfst_type AND ci.mfst_nbr = p_vc.mfst_nbr
                     AND ci.mfst_dt = p_vc.mfst_dt AND ci.cntnr_seq = p_vc.cntnr_seq AND ci.inspct_actn_cd = 2) LOOP
            SELECT COUNT(*) INTO v_count FROM vssl_cntnr_inspcts c4
             WHERE c4.port_cd = p_vc.port_cd AND c4.mfst_type = p_vc.mfst_type AND c4.mfst_nbr = p_vc.mfst_nbr
               AND c4.mfst_dt = p_vc.mfst_dt AND c4.cntnr_seq = p_vc.cntnr_seq
               AND c4.inspct_actn_seq = r.inspct_actn_seq + 1 AND c4.inspct_actn_cd = 4;
            RETURN CASE WHEN v_count > 0 THEN 1 ELSE 0 END;
        END LOOP;
        RETURN 1;
    EXCEPTION
        WHEN OTHERS THEN
            RETURN 1;
    END check_manual;

    -- PU CHECK_DELETED_CNTNR (1 = the X-ray station cancelled the case)
    FUNCTION check_deleted_cntnr (p_xray_scan_id IN VARCHAR2, p_ws_id2 IN VARCHAR2) RETURN NUMBER
    IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_count FROM xray_cntnr_inspcts xc
         WHERE xc.cstms_ws_id = p_ws_id2 AND xc.xray_scan_id = p_xray_scan_id AND xc.rec_status_cd = 9;
        RETURN CASE WHEN v_count > 0 THEN 1 ELSE 0 END;
    END check_deleted_cntnr;

    -- the newest selected container with this mark (SEARCH_CNTNR.KEY-NEXT-ITEM / WHEN-VALIDATE-ITEM); NULL = none
    FUNCTION find_container (p_mark       IN VARCHAR2,
                             p_port_cd    IN NUMBER,
                             p_dcltn_isn  IN NUMBER,
                             p_dcltn_mode IN NUMBER) RETURN ROWID
    IS
        v_type_cd NUMBER;
        v_scrn    NUMBER := CASE WHEN p_dcltn_mode = 2 THEN 2 ELSE 1 END;
        v_has_dc  NUMBER := CASE WHEN p_dcltn_isn IS NOT NULL THEN 1 ELSE 0 END;
        v_rowid   ROWID;
    BEGIN
        IF p_dcltn_isn IS NOT NULL THEN
            SELECT d.dcltn_type_cd INTO v_type_cd FROM declarations d
             WHERE d.port_cd = p_port_cd AND d.dcltn_isn = p_dcltn_isn;
            IF v_type_cd NOT IN (1, 2) THEN
                -- the container of the BL declaration chosen for a manual inspection (newest manifest)
                SELECT DISTINCT vcs.ROWID INTO v_rowid
                  FROM vssl_bl_items vbi, vssl_bls vb, vssl_cntnrs vcs, vssl_cntnr_inspcts vci
                 WHERE vcs.cntnr_mrk = p_mark AND vb.port_cd = p_port_cd AND vb.dcltn_isn = p_dcltn_isn
                   AND vbi.port_cd = vb.port_cd AND vbi.mfst_nbr = vb.mfst_nbr AND vbi.mfst_type = vb.mfst_type
                   AND vbi.mfst_dt = vb.mfst_dt AND vbi.bl_seq = vb.bl_seq AND vbi.cntnr_seq IS NOT NULL
                   AND vbi.port_cd = vcs.port_cd AND vbi.mfst_type = vcs.mfst_type AND vbi.mfst_nbr = vcs.mfst_nbr
                   AND vbi.mfst_dt = vcs.mfst_dt AND vbi.cntnr_seq = vcs.cntnr_seq
                   AND vcs.port_cd = vci.port_cd AND vcs.mfst_type = vci.mfst_type AND vcs.mfst_nbr = vci.mfst_nbr
                   AND vcs.mfst_dt = vci.mfst_dt AND vcs.cntnr_seq = vci.cntnr_seq
                   AND ((vci.inspct_actn_cd = 1 AND vci.inspct_result_cd = 2) OR (vci.inspct_actn_cd = 5 AND vci.inspct_result_cd = 8))
                   AND vcs.mfst_dt = (SELECT MAX(c2.mfst_dt)
                                        FROM vssl_bl_items i2, vssl_bls b2, vssl_cntnrs c2, vssl_cntnr_inspcts n2
                                       WHERE c2.cntnr_mrk = p_mark AND b2.port_cd = p_port_cd AND b2.dcltn_isn = p_dcltn_isn
                                         AND i2.port_cd = b2.port_cd AND i2.mfst_nbr = b2.mfst_nbr
                                         AND i2.mfst_type = b2.mfst_type AND i2.mfst_dt = b2.mfst_dt
                                         AND i2.bl_seq = b2.bl_seq AND i2.cntnr_seq IS NOT NULL
                                         AND i2.port_cd = c2.port_cd AND i2.mfst_type = c2.mfst_type
                                         AND i2.mfst_nbr = c2.mfst_nbr AND i2.mfst_dt = c2.mfst_dt
                                         AND i2.cntnr_seq = c2.cntnr_seq
                                         AND c2.port_cd = n2.port_cd AND c2.mfst_type = n2.mfst_type
                                         AND c2.mfst_nbr = n2.mfst_nbr AND c2.mfst_dt = n2.mfst_dt
                                         AND c2.cntnr_seq = n2.cntnr_seq
                                         AND ((n2.inspct_actn_cd = 1 AND n2.inspct_result_cd = 2)
                                              OR (n2.inspct_actn_cd = 5 AND n2.inspct_result_cd = 8)));
            ELSE
                -- the container of a delivery order of the import declaration
                SELECT DISTINCT vcs.ROWID INTO v_rowid
                  FROM vssl_cntnrs vcs, vssl_bl_items vbi, sea_dlvy_items sdi, sea_dlvy_orders sdo
                 WHERE vcs.cntnr_mrk = p_mark
                   AND vcs.port_cd = vbi.port_cd AND vcs.mfst_type = vbi.mfst_type AND vcs.mfst_nbr = vbi.mfst_nbr
                   AND vcs.mfst_dt = vbi.mfst_dt AND vcs.cntnr_seq = vbi.cntnr_seq
                   AND vbi.port_cd = sdi.mfst_port_cd AND vbi.mfst_type = sdi.mfst_type AND vbi.mfst_nbr = sdi.mfst_nbr
                   AND vbi.mfst_dt = sdi.mfst_dt AND vbi.bl_seq = sdi.bl_seq AND vbi.item_seq = sdi.item_seq
                   AND sdi.port_cd = sdo.port_cd AND sdi.shpg_agnt_nbr = sdo.shpg_agnt_nbr AND sdi.do_nbr = sdo.do_nbr
                   AND sdi.do_iss_dt = sdo.do_iss_dt AND sdo.dcltn_isn = p_dcltn_isn;
            END IF;
        ELSE
            -- the newest manifest of the mark (export 2 / 6 or import 1) whose last selection (action 5) is the newest
            SELECT vcs.ROWID INTO v_rowid
              FROM vssl_cntnrs vcs, vssl_cntnr_inspcts vci
             WHERE vcs.cntnr_mrk = p_mark
               AND ((v_has_dc = 1 AND vcs.mfst_type = 1) OR v_has_dc = 0)
               AND vcs.port_cd = vci.port_cd AND vcs.mfst_type = vci.mfst_type AND vcs.mfst_dt = vci.mfst_dt
               AND vcs.mfst_nbr = vci.mfst_nbr AND vcs.cntnr_seq = vci.cntnr_seq
               AND ((vcs.mfst_type IN (2, 6) AND p_dcltn_mode = 2) OR (vcs.mfst_type = 1 AND p_dcltn_mode <> 2) OR v_scrn = 0)
               AND NVL(vcs.cntnr_sta_cd, 0) <> 2
               AND vcs.mfst_dt = (SELECT MAX(v3.mfst_dt) FROM vssl_cntnrs v3
                                   WHERE v3.cntnr_mrk = p_mark AND NVL(v3.cntnr_sta_cd, 0) <> 2
                                     AND ((v_has_dc = 1 AND v3.mfst_type = 1)
                                          OR (v_has_dc = 0 AND ((v3.mfst_type IN (2, 6) AND p_dcltn_mode = 2)
                                                                OR (v3.mfst_type = 1 AND p_dcltn_mode <> 2) OR v_scrn = 0))))
               AND vci.inspct_actn_seq =
                   (SELECT MAX(i2.inspct_actn_seq)
                      FROM vssl_cntnr_inspcts i2, vssl_cntnrs c2
                     WHERE c2.cntnr_mrk = p_mark AND c2.port_cd = i2.port_cd AND c2.mfst_type = i2.mfst_type
                       AND c2.mfst_dt = i2.mfst_dt AND c2.mfst_nbr = i2.mfst_nbr AND c2.cntnr_seq = i2.cntnr_seq
                       AND i2.inspct_actn_cd = 5 AND i2.inspct_result_cd IN (9, 8)   -- 013 (Forms 77)
                       AND NVL(c2.cntnr_sta_cd, 0) <> 2
                       AND ((v_has_dc = 1 AND c2.mfst_type = 1) OR v_has_dc = 0)
                       AND ((c2.mfst_type IN (2, 6) AND p_dcltn_mode = 2) OR (c2.mfst_type = 1 AND p_dcltn_mode <> 2))
                       AND i2.mfst_dt = (SELECT MAX(v3.mfst_dt) FROM vssl_cntnrs v3
                                          WHERE v3.cntnr_mrk = p_mark AND NVL(v3.cntnr_sta_cd, 0) <> 2
                                            AND ((v_has_dc = 1 AND v3.mfst_type = 1)
                                                 OR (v_has_dc = 0 AND ((v3.mfst_type IN (2, 6) AND p_dcltn_mode = 2)
                                                                       OR (v3.mfst_type = 1 AND p_dcltn_mode <> 2)
                                                                       OR v_scrn = 0)))))
               AND ROWNUM = 1;
        END IF;
        RETURN v_rowid;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN NULL;
    END find_container;

    -- the declaration-status rule of KEY-NEXT-ITEM / VC.POST-QUERY: 1 = a declaration of the container is in a
    -- workable status (export 2 / 4 / 8, import 3 - 7 / 15 - 17)
    FUNCTION declaration_ready (p_vc IN vssl_cntnrs%ROWTYPE, p_dcltn_mode IN NUMBER) RETURN NUMBER
    IS
        v_count NUMBER;
    BEGIN
        IF p_dcltn_mode = 2 THEN
            SELECT COUNT(*) INTO v_count FROM vssl_bl_items vbi, vssl_bls vbs, declarations dc
             WHERE vbi.port_cd = p_vc.port_cd AND vbi.mfst_type = p_vc.mfst_type AND vbi.mfst_nbr = p_vc.mfst_nbr
               AND vbi.mfst_dt = p_vc.mfst_dt AND vbi.cntnr_seq = p_vc.cntnr_seq
               AND vbs.port_cd = vbi.port_cd AND vbs.mfst_dt = vbi.mfst_dt AND vbs.mfst_nbr = vbi.mfst_nbr
               AND vbs.mfst_type = vbi.mfst_type AND vbs.bl_seq = vbi.bl_seq AND vbs.dcltn_isn IS NOT NULL
               AND dc.port_cd = vbs.port_cd AND dc.dcltn_isn = vbs.dcltn_isn AND dc.dcltn_sta_cd IN (2, 4, 8);
        ELSE
            SELECT COUNT(*) INTO v_count FROM vssl_bl_items vbi, sea_dlvy_items sdi, sea_dlvy_orders sdo, declarations dc
             WHERE vbi.port_cd = p_vc.port_cd AND vbi.mfst_type = p_vc.mfst_type AND vbi.mfst_nbr = p_vc.mfst_nbr
               AND vbi.mfst_dt = p_vc.mfst_dt AND vbi.cntnr_seq = p_vc.cntnr_seq
               AND vbi.port_cd = sdi.mfst_port_cd AND vbi.mfst_nbr = sdi.mfst_nbr AND vbi.mfst_type = sdi.mfst_type
               AND vbi.mfst_dt = sdi.mfst_dt AND vbi.bl_seq = sdi.bl_seq AND vbi.item_seq = sdi.item_seq
               AND sdo.port_cd = sdi.port_cd AND sdo.shpg_agnt_nbr = sdi.shpg_agnt_nbr AND sdo.do_nbr = sdi.do_nbr
               AND sdo.do_iss_dt = sdi.do_iss_dt AND sdo.dcltn_isn IS NOT NULL
               AND dc.port_cd = sdo.port_cd AND dc.dcltn_isn = sdo.dcltn_isn
               AND dc.dcltn_sta_cd IN (3, 4, 5, 6, 17, 15, 7, 16);
        END IF;
        RETURN CASE WHEN v_count > 0 THEN 1 ELSE 0 END;
    END declaration_ready;

    -- the statistical export declaration of the container (JOIN_EXP_DEC_DATA): STATS_DCLTN_ISN of the first BL of the
    -- newest manifest of the mark (WHEN-CREATE-RECORD / E_VSSL_BL_ITEMS.POST-QUERY)
    FUNCTION stats_declaration (p_mark IN VARCHAR2) RETURN NUMBER
    IS
        v_isn NUMBER;
    BEGIN
        SELECT vb.stats_dcltn_isn INTO v_isn
          FROM (SELECT b.stats_dcltn_isn
                  FROM vssl_cntnrs a, vssl_bls b, vssl_bl_items c
                 WHERE a.port_cd = c.port_cd AND a.mfst_type = c.mfst_type AND a.mfst_nbr = c.mfst_nbr
                   AND a.mfst_dt = c.mfst_dt AND a.cntnr_seq = c.cntnr_seq AND b.port_cd = c.port_cd
                   AND b.mfst_type = c.mfst_type AND b.mfst_nbr = c.mfst_nbr AND b.mfst_dt = c.mfst_dt
                   AND b.bl_seq = c.bl_seq AND a.cntnr_mrk = p_mark AND b.stats_dcltn_isn IS NOT NULL
                 ORDER BY a.mfst_dt DESC) vb
         WHERE ROWNUM = 1;
        RETURN v_isn;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN NULL;
    END stats_declaration;

    -- the delivery-order declaration of the first import item of the container (SEA_DLVY_ITEMS.SDO_DCLTN_ISN)
    PROCEDURE import_declaration (p_vc        IN  vssl_cntnrs%ROWTYPE,
                                  p_dcltn_isn OUT NUMBER,
                                  p_sta_cd    OUT NUMBER,
                                  p_type_cd   OUT NUMBER)
    IS
    BEGIN
        SELECT x.dcltn_isn, x.dcltn_sta_cd, x.dcltn_type_cd INTO p_dcltn_isn, p_sta_cd, p_type_cd
          FROM (SELECT sdo.dcltn_isn, d.dcltn_sta_cd, d.dcltn_type_cd
                  FROM vssl_bl_items vbi, sea_dlvy_items sdi, sea_dlvy_orders sdo, declarations d
                 WHERE vbi.port_cd = p_vc.port_cd AND vbi.mfst_type = p_vc.mfst_type AND vbi.mfst_nbr = p_vc.mfst_nbr
                   AND vbi.mfst_dt = p_vc.mfst_dt AND vbi.cntnr_seq = p_vc.cntnr_seq
                   AND sdi.mfst_port_cd = vbi.port_cd AND sdi.mfst_type = vbi.mfst_type AND sdi.mfst_nbr = vbi.mfst_nbr
                   AND sdi.mfst_dt = vbi.mfst_dt AND sdi.bl_seq = vbi.bl_seq AND sdi.item_seq = vbi.item_seq
                   AND sdo.port_cd = sdi.port_cd AND sdo.shpg_agnt_nbr = sdi.shpg_agnt_nbr AND sdo.do_nbr = sdi.do_nbr
                   AND sdo.do_iss_dt = sdi.do_iss_dt
                   AND d.port_cd (+) = sdo.port_cd AND d.dcltn_isn (+) = sdo.dcltn_isn
                 ORDER BY vbi.bl_seq, vbi.item_seq, sdi.prcsd_item_seq) x
         WHERE ROWNUM = 1;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            p_dcltn_isn := NULL;
            p_sta_cd := NULL;
            p_type_cd := NULL;
    END import_declaration;

    -- PU SHOW_DCLTN_CNTNRS_COUNT (containers / selected) + SHOW_CLEARED_CNTRS (selected / cleared at the gate)
    PROCEDURE declaration_counts (p_dcltn_isn      IN  NUMBER,
                                  p_dcltn_mode     IN  NUMBER,
                                  p_curr_port_cd   IN  NUMBER,
                                  p_cntnr_count    OUT VARCHAR2,
                                  p_cleared_cntnrs OUT VARCHAR2)
    IS
        v_selected NUMBER;
        v_all      NUMBER;
        v_cleared  NUMBER;
    BEGIN
        IF p_dcltn_mode = 2 THEN
            -- Forms: DCLTN_ISN when the BLs carry it, else STATS_DCLTN_ISN
            SELECT COUNT(*) INTO v_all FROM vssl_bls vb WHERE vb.dcltn_isn = p_dcltn_isn;
            IF v_all > 0 THEN
                SELECT COUNT(DISTINCT CASE WHEN vci.cntnr_seq IS NOT NULL THEN vci.port_cd || '!' || vci.mfst_type || '!' || vci.mfst_nbr || '!'
                             || TO_CHAR(vci.mfst_dt, c_key_date_format) || '!' || vci.cntnr_seq || '!' || vci.inspct_actn_seq END),
                       COUNT(DISTINCT vss.port_cd || '!' || vss.mfst_type || '!' || vss.mfst_nbr || '!'
                             || TO_CHAR(vss.mfst_dt, c_key_date_format) || '!' || vss.cntnr_seq)
                  INTO v_selected, v_all
                  FROM vssl_bls vbs, vssl_bl_items vss, vssl_cntnr_inspcts vci
                 WHERE vbs.port_cd = vss.port_cd AND vbs.mfst_type = vss.mfst_type AND vbs.mfst_nbr = vss.mfst_nbr
                   AND vbs.mfst_dt = vss.mfst_dt AND vbs.bl_seq = vss.bl_seq AND vss.cntnr_seq IS NOT NULL
                   AND vci.port_cd (+) = vss.port_cd AND vci.mfst_type (+) = vss.mfst_type AND vci.mfst_nbr (+) = vss.mfst_nbr
                   AND vci.mfst_dt (+) = vss.mfst_dt AND vci.cntnr_seq (+) = vss.cntnr_seq AND vci.inspct_actn_cd (+) = 5
                   AND vbs.port_cd = p_curr_port_cd AND vbs.dcltn_isn = p_dcltn_isn;
            ELSE
                SELECT COUNT(DISTINCT CASE WHEN vci.cntnr_seq IS NOT NULL THEN vci.port_cd || '!' || vci.mfst_type || '!' || vci.mfst_nbr || '!'
                             || TO_CHAR(vci.mfst_dt, c_key_date_format) || '!' || vci.cntnr_seq || '!' || vci.inspct_actn_seq END),
                       COUNT(DISTINCT vss.port_cd || '!' || vss.mfst_type || '!' || vss.mfst_nbr || '!'
                             || TO_CHAR(vss.mfst_dt, c_key_date_format) || '!' || vss.cntnr_seq)
                  INTO v_selected, v_all
                  FROM vssl_bls vbs, vssl_bl_items vss, vssl_cntnr_inspcts vci
                 WHERE vbs.port_cd = vss.port_cd AND vbs.mfst_type = vss.mfst_type AND vbs.mfst_nbr = vss.mfst_nbr
                   AND vbs.mfst_dt = vss.mfst_dt AND vbs.bl_seq = vss.bl_seq AND vss.cntnr_seq IS NOT NULL
                   AND vci.port_cd (+) = vss.port_cd AND vci.mfst_type (+) = vss.mfst_type AND vci.mfst_nbr (+) = vss.mfst_nbr
                   AND vci.mfst_dt (+) = vss.mfst_dt AND vci.cntnr_seq (+) = vss.cntnr_seq AND vci.inspct_actn_cd (+) = 5
                   AND vbs.port_cd = p_curr_port_cd AND vbs.stats_dcltn_isn = p_dcltn_isn;
            END IF;
            p_cntnr_count := v_all || '/' || v_selected;
            p_cleared_cntnrs := v_selected || '/';             -- Forms: :GLOBAL.XRAY_CNTNRS || '/' || NULL
        ELSE
            SELECT COUNT(DISTINCT CASE WHEN vci.cntnr_seq IS NOT NULL THEN vci.port_cd || '!' || vci.mfst_type || '!' || vci.mfst_nbr || '!'
                         || TO_CHAR(vci.mfst_dt, c_key_date_format) || '!' || vci.cntnr_seq || '!' || vci.inspct_actn_seq END),
                   COUNT(DISTINCT vss.port_cd || '!' || vss.mfst_type || '!' || vss.mfst_nbr || '!'
                         || TO_CHAR(vss.mfst_dt, c_key_date_format) || '!' || vss.cntnr_seq)
              INTO v_selected, v_all
              FROM sea_dlvy_orders ad, sea_dlvy_items sdi, vssl_bl_items vss, vssl_cntnr_inspcts vci
             WHERE ad.port_cd = sdi.port_cd AND ad.shpg_agnt_nbr = sdi.shpg_agnt_nbr AND ad.do_nbr = sdi.do_nbr
               AND ad.do_iss_dt = sdi.do_iss_dt AND vss.port_cd = sdi.mfst_port_cd AND vss.mfst_type = sdi.mfst_type
               AND vss.mfst_nbr = sdi.mfst_nbr AND vss.mfst_dt = sdi.mfst_dt AND vss.bl_seq = sdi.bl_seq
               AND vss.item_seq = sdi.item_seq AND vss.cntnr_seq IS NOT NULL
               AND vci.port_cd (+) = vss.port_cd AND vci.mfst_type (+) = vss.mfst_type AND vci.mfst_nbr (+) = vss.mfst_nbr
               AND vci.mfst_dt (+) = vss.mfst_dt AND vci.cntnr_seq (+) = vss.cntnr_seq AND vci.inspct_actn_cd (+) = 5
               AND ad.port_cd = p_curr_port_cd AND ad.dcltn_isn = p_dcltn_isn;
            SELECT COUNT(*) INTO v_cleared
              FROM dcltn_gate_trans dgt, sea_dlvy_items sdi, vssl_bl_items vbi, vssl_cntnr_inspcts vci
             WHERE sdi.port_cd = dgt.port_cd AND sdi.shpg_agnt_nbr = dgt.sea_shpg_agnt_nbr AND sdi.do_nbr = dgt.sea_dlvy_nbr
               AND sdi.do_iss_dt = dgt.sea_dlvy_dt AND sdi.prcsd_item_seq = dgt.sea_item_seq
               AND vbi.port_cd = sdi.mfst_port_cd AND vbi.mfst_type = sdi.mfst_type AND vbi.mfst_nbr = sdi.mfst_nbr
               AND vbi.mfst_dt = sdi.mfst_dt AND vbi.bl_seq = sdi.bl_seq AND vbi.item_seq = sdi.item_seq
               AND vci.port_cd = vbi.port_cd AND vci.mfst_type = vbi.mfst_type AND vci.mfst_nbr = vbi.mfst_nbr
               AND vci.mfst_dt = vbi.mfst_dt AND vci.cntnr_seq = vbi.cntnr_seq
               AND dgt.port_cd = p_curr_port_cd AND dgt.dcltn_isn = p_dcltn_isn AND vci.inspct_actn_cd = 5;
            p_cntnr_count := v_all || '/' || v_selected;
            p_cleared_cntnrs := v_selected || '/' || v_cleared;
        END IF;
    END declaration_counts;

    -- the last action of the container (WHEN-NEW-RECORD-INSTANCE): by the caller's declaration when it is newer than
    -- LCL_NSP_BY_DCLN_DT; actions 2 / 4 (manual) are skipped for the last sequence
    PROCEDURE last_action (p_vc          IN  vssl_cntnrs%ROWTYPE,
                           p_port_cd     IN  NUMBER,
                           p_dcltn_isn   IN  NUMBER,
                           p_count       OUT NUMBER,
                           p_actn_cd     OUT NUMBER,
                           p_result_cd   OUT NUMBER,
                           p_sta_cd      OUT NUMBER,
                           p_scan_id     OUT VARCHAR2)
    IS
        v_isn NUMBER := p_dcltn_isn;
    BEGIN
        p_count := 0;
        p_actn_cd := -1;
        p_result_cd := -1;
        p_sta_cd := -1;
        SELECT COUNT(ci.inspct_actn_seq) INTO p_count FROM vssl_cntnr_inspcts ci
         WHERE ci.port_cd = p_vc.port_cd AND ci.mfst_type = p_vc.mfst_type AND ci.mfst_nbr = p_vc.mfst_nbr
           AND ci.mfst_dt = p_vc.mfst_dt AND ci.cntnr_seq = p_vc.cntnr_seq
           AND (ci.dcltn_isn = v_isn OR ci.dcltn_isn IS NULL);
        IF p_count > 0 THEN
            SELECT ci.inspct_actn_cd, ci.inspct_result_cd, ci.inspct_sta_cd, ci.xray_scan_id
              INTO p_actn_cd, p_result_cd, p_sta_cd, p_scan_id
              FROM vssl_cntnr_inspcts ci
             WHERE ci.port_cd = p_vc.port_cd AND ci.mfst_type = p_vc.mfst_type AND ci.mfst_nbr = p_vc.mfst_nbr
               AND ci.mfst_dt = p_vc.mfst_dt AND ci.cntnr_seq = p_vc.cntnr_seq
               AND (ci.dcltn_isn = v_isn OR ci.dcltn_isn IS NULL)
               AND ci.inspct_actn_seq = (SELECT MAX(c2.inspct_actn_seq) FROM vssl_cntnr_inspcts c2
                                          WHERE c2.port_cd = p_vc.port_cd AND c2.mfst_type = p_vc.mfst_type
                                            AND c2.mfst_nbr = p_vc.mfst_nbr AND c2.mfst_dt = p_vc.mfst_dt
                                            AND c2.cntnr_seq = p_vc.cntnr_seq AND c2.inspct_actn_cd NOT IN (2, 4)
                                            AND (c2.dcltn_isn = v_isn OR c2.dcltn_isn IS NULL));
        END IF;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            p_actn_cd := -1;
            p_result_cd := -1;
            p_sta_cd := -1;
    END last_action;

    -- the X-ray web services of VC_INSPCTS.PRE-INSERT (MakeCase / DeleteCase / SetAWSResult) and the state of
    -- XRAY_CNTNR_INSPCTS; SetEWSResult of mode 5 is switched off by Forms itself (XRAY_SETEWRSULT_FLAG := 'N')
    PROCEDURE xray_services (p_vc            IN     vssl_cntnrs%ROWTYPE,
                             p_mark          IN     VARCHAR2,
                             p_oprtn_mode    IN     NUMBER,
                             p_result_cd     IN     VARCHAR2,   -- LOV value: kept as text
                             p_remarks       IN     VARCHAR2,
                             p_ws_id         IN     VARCHAR2,
                             p_xray_scan_id  IN OUT VARCHAR2,
                             p_message       IN OUT VARCHAR2)
    IS
        v_show_other BOOLEAN := TRUE;
        v_host       VARCHAR2(100);
        v_ws_id2     VARCHAR2(100) := work_station(p_ws_id, p_oprtn_mode);
        v_return     VARCHAR2(500);
        v_isclear    VARCHAR2(20);
        v_awsid      VARCHAR2(200);
        v_count      NUMBER;
    BEGIN
        IF xray_flag('XRAY_MAKECASE_FLAG', 'Y') = 'Y' AND p_oprtn_mode NOT IN (5, 6, 8) THEN
            v_host := ws_host(v_ws_id2);
        END IF;
        IF p_oprtn_mode = 1 THEN
            IF check_manual(p_vc) = 1 THEN
                IF xray_flag('XRAY_MAKECASE_FLAG', 'Y') = 'Y' THEN
                    v_return := xrayhost.makecasecall(p_mark, v_host, setting_port_cd, ws_url(p_ws_id));
                    IF v_return IS NOT NULL THEN
                        IF v_return = 'XCASEAREAOVERFLOW' THEN
                            v_show_other := FALSE;
                            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 351);
                        END IF;
                        IF v_return LIKE 'RMIEXCEPTION%' OR v_return LIKE 'XRAYEXCEPTION%' THEN
                            v_show_other := FALSE;
                            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_xray_send);
                        END IF;
                        p_xray_scan_id := v_return;
                    END IF;
                END IF;
            ELSE
                v_show_other := FALSE;
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_manual);
            END IF;
        ELSIF p_oprtn_mode = 2 THEN
            IF xray_flag('XRAY_DELETECASE_FLAG', 'Y') = 'Y' THEN
                v_return := xrayhost.deletecasecall(p_xray_scan_id, v_host, setting_port_cd, ws_url(p_ws_id));
                IF v_return = 'NOSUCHCASEEXCEPTION' THEN
                    FORMS_APX.ADD_MESSAGE(p_message, c_msg_case_deleted);
                ELSIF v_return = 'XCASEAREAOVERFLOWEXCEPTION' THEN
                    v_show_other := FALSE;
                    FORMS_APX.DISPLAY_ARABIC_ERROR(18, 353);
                ELSIF v_return LIKE 'RMIEXCEPTION%' OR v_return LIKE 'XRAYEXCEPTION%' THEN
                    v_show_other := FALSE;
                    FORMS_APX.ADD_MESSAGE(p_message, c_msg_xray_send);
                END IF;
            END IF;
            SELECT COUNT(*) INTO v_count FROM xray_cntnr_inspcts x
             WHERE x.xray_scan_id = p_xray_scan_id AND x.rec_status_cd = 2;
            IF v_count > 0 THEN
                UPDATE xray_cntnr_inspcts xc SET xc.rec_status_cd = 9 WHERE xc.xray_scan_id = p_xray_scan_id;
            END IF;
        ELSIF p_oprtn_mode IN (3, 7) THEN
            IF xray_flag('XRAY_SETAWRSULT_FLAG', 'Y') = 'Y'
               AND (p_oprtn_mode = 7 OR confirm_user_exists = 'N') THEN
                FORMS_APX.ADD_MESSAGE(p_message, FORMS_APX.ARABIC_MESSAGE(18, 356));
                v_isclear := CASE WHEN TRIM(p_result_cd) IN ('1', '3') THEN 'TRUE' ELSE 'FALSE' END;
                SELECT xcs.xray_ws_id INTO v_awsid FROM xray_customs_stations xcs WHERE xcs.cstms_ws_id = p_ws_id;
                v_return := xrayhost.setawsresultcall(p_xray_scan_id, v_isclear, v_awsid, p_remarks, v_host,
                                                      setting_port_cd, ws_url(p_ws_id));
                IF v_return = 'NOSUCHCASEEXCEPTION' THEN
                    v_show_other := FALSE;
                    FORMS_APX.DISPLAY_ARABIC_ERROR(18, 357);
                END IF;
                IF v_return LIKE 'RMIEXCEPTION%' OR v_return LIKE 'XRAYEXCEPTION%' THEN
                    v_show_other := FALSE;
                    FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_xray_send);
                END IF;
                UPDATE xray_cntnr_inspcts xc SET xc.rec_status_cd = 3 WHERE xc.xray_scan_id = p_xray_scan_id;
            ELSIF p_oprtn_mode = 3 AND xray_flag('XRAY_SETAWRSULT_FLAG', 'Y') = 'Y' THEN
                -- a confirming user exists: the result waits for the confirmation (mode 7)
                UPDATE xray_cntnr_inspcts xc SET xc.rec_status_cd = 4 WHERE xc.xray_scan_id = p_xray_scan_id;
            END IF;
        END IF;
    EXCEPTION
        WHEN OTHERS THEN
            IF v_show_other THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_xray_tech || SQLERRM);
            END IF;
            RAISE;
    END xray_services;

    -- PU CHECK_CAN_CANCEL_XRAY (flag 1 = the container has actions; delete flag 0 = they can all be deleted)
    PROCEDURE check_can_cancel_xray (p_vc              IN  vssl_cntnrs%ROWTYPE,
                                     p_flag            OUT NUMBER,
                                     p_delete_flag     OUT NUMBER,
                                     p_has_xrslt       OUT NUMBER,
                                     p_has_mnul_slct   OUT NUMBER,
                                     p_has_mnul_rslt   OUT NUMBER)
    IS
    BEGIN
        p_flag := 0;
        p_delete_flag := 0;
        p_has_xrslt := 0;
        p_has_mnul_slct := 0;
        p_has_mnul_rslt := 0;
        FOR r IN (SELECT ci.inspct_actn_cd, ci.inspct_result_cd FROM vssl_cntnr_inspcts ci
                   WHERE ci.port_cd = p_vc.port_cd AND ci.mfst_type = p_vc.mfst_type AND ci.mfst_nbr = p_vc.mfst_nbr
                     AND ci.mfst_dt = p_vc.mfst_dt AND ci.cntnr_seq = p_vc.cntnr_seq) LOOP
            p_flag := 1;
            IF NOT ((r.inspct_actn_cd = 5 AND r.inspct_result_cd = 9) OR (r.inspct_actn_cd = 0 AND r.inspct_result_cd = 0)
                    OR (r.inspct_actn_cd = 1 AND r.inspct_result_cd = 4)) THEN
                p_delete_flag := 1;
            END IF;
            IF r.inspct_actn_cd = 1 AND r.inspct_result_cd <> 4 THEN
                p_delete_flag := 1;
                p_has_xrslt := 1;
            END IF;
            IF r.inspct_actn_cd = 5 AND r.inspct_result_cd = 8 THEN
                p_has_mnul_slct := 1;
                p_delete_flag := 1;
            END IF;
            IF r.inspct_actn_cd = 2 THEN
                p_has_mnul_rslt := 1;
                p_delete_flag := 1;
            END IF;
        END LOOP;
    END check_can_cancel_xray;

    -- 013 EXEC_FUNS INBOUND_SEA (CR-8838 BZMS, Forms 77): the newest ENTRY_TICKET_REF of the BL in BZMS_VSSL_BLS, then
    -- APEX_WS_BZMS.GET_ENTRY_TICKET_DETAILS; STR.DISPALERT + TERMINATE_FUN = failure. :VBI = the first BL of the container.
    PROCEDURE inbound_sea_check (p_vc IN vssl_cntnrs%ROWTYPE)
    IS
        v_ticket  VARCHAR2(100);
        v_status  NUMBER;
        v_message VARCHAR2(3000);
    BEGIN
        BEGIN
            SELECT a.entry_ticket_ref INTO v_ticket
              FROM bzms_vssl_bls a,
                   (SELECT vbi.port_cd, vbi.mfst_type, vbi.mfst_nbr, vbi.mfst_dt, vbi.bl_seq
                      FROM vssl_bl_items vbi
                     WHERE vbi.port_cd = p_vc.port_cd AND vbi.mfst_type = p_vc.mfst_type AND vbi.mfst_nbr = p_vc.mfst_nbr
                       AND vbi.mfst_dt = p_vc.mfst_dt AND vbi.cntnr_seq = p_vc.cntnr_seq AND ROWNUM = 1) bl
             WHERE a.port_cd = bl.port_cd AND a.mfst_type = bl.mfst_type AND a.mfst_nbr = bl.mfst_nbr
               AND a.mfst_dt = bl.mfst_dt AND a.bl_seq = bl.bl_seq
               AND a.insert_date = (SELECT MAX(b.insert_date) FROM bzms_vssl_bls b
                                     WHERE b.port_cd = a.port_cd AND b.mfst_type = a.mfst_type AND b.mfst_nbr = a.mfst_nbr
                                       AND b.mfst_dt = a.mfst_dt AND b.bl_seq = a.bl_seq);
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_data);
        END;
        apex_ws_bzms.get_entry_ticket_details(p_vc.port_cd, v_ticket, v_status, v_message);
        IF NVL(v_status, 0) <> 0 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_bzms_service);
        END IF;
    END inbound_sea_check;

    -- the functions that may run now (PU ADJ_FUNS)
    FUNCTION allowed_functions (p_vc               IN vssl_cntnrs%ROWTYPE,
                                p_module_id        IN NUMBER,
                                p_result_enterable IN VARCHAR2) RETURN VARCHAR2
    IS
        v_list     VARCHAR2(1000) := ':SWITCH_AUTO:SWITCH_MANUAL:INBOUND_REQ:DSP_DEC_CNTNRS_LOV:PRINT_INSPCT_RESULT:'
                                     || 'DSP_CNTNR_XRAY_IMG:MOD_CALL_BACK:CANCEL_ENTRY:CD01_DEL_CNTNR_IMG:'
                                     || 'INBOUND_SEA:DSP_CNTNR_DATA_CMPLT_BZMS:';   -- 013 (Forms 77, CR-8838 BZMS)
        -- 012 (user 2026-12-15): the menu codes of SC_SYSTEM_OBJECTS - DSP_DEC_CNTNRS_LOV (Forms EXEC_FUNS tested
        -- DSP_DEC_CNTNR_LOV, never matched) and CANCEL_ENTRY (= the Forms branch CANCEL_CNTNR_XRAY, which had no menu row)
        v_has_cntnr BOOLEAN := p_vc.cntnr_seq IS NOT NULL;
    BEGIN
        IF NVL(p_module_id, -1) NOT IN (5533, 6645) THEN
            v_list := v_list || 'DSP_CNTNR_DATA_CMPLT:DSP_CNTNR_DATA_CMPLT_TRNST:';
        END IF;
        IF v_has_cntnr AND FORMS_APX.CUSTOMS_SETTING_NUMBER('PENDING_RSLT_SETTING', 21) <> 0 AND p_result_enterable = 'Y' THEN
            v_list := v_list || 'ADD_INTL_RSLT:';
        END IF;
        IF v_has_cntnr AND FORMS_APX.CUSTOMS_SETTING_NUMBER('PENDING_RSLT_SPRVISR', 21) <> 0 AND p_result_enterable = 'Y' THEN
            v_list := v_list || 'ADD_INTL_RSLT_S:';
        END IF;
        IF v_has_cntnr AND FORMS_APX.CUSTOMS_SETTING_NUMBER('PENDING_RSLT_EXP', 21) <> 0 AND p_result_enterable = 'Y' THEN
            v_list := v_list || 'ADD_INTL_RSLT_EXP:';     -- 013 (Forms 77)
        END IF;
        IF FORMS_APX.CUSTOMS_SETTING_NUMBER('NEW_OCR_IMG', 14) = 1 THEN
            v_list := v_list || 'SHOW_OCR:';
        END IF;
        RETURN v_list;
    END allowed_functions;

    -- =========================================================================
    -- f345 HELPERS
    -- =========================================================================
    PROCEDURE P0_PAGE_PK_CHECK (P_PAGE_PK IN OUT VARCHAR2)
    IS
        v_count NUMBER;
    BEGIN
        IF P_PAGE_PK IS NOT NULL THEN
            SELECT COUNT(*) INTO v_count FROM vssl_cntnrs vc
             WHERE vc.ROWID = CHARTOROWID(FORMS_APX.ROWID_FROM_URL(P0_PAGE_PK_CHECK.P_PAGE_PK));
            IF v_count = 0 THEN
                P_PAGE_PK := NULL;
            ELSE
                P_PAGE_PK := FORMS_APX.ROWID_FROM_URL(P0_PAGE_PK_CHECK.P_PAGE_PK);   -- the ROWID read by CHARTOROWID
            END IF;
        END IF;
    EXCEPTION
        WHEN VALUE_ERROR OR SYS_INVALID_ROWID THEN
            P_PAGE_PK := NULL;
    END P0_PAGE_PK_CHECK;

    -- =========================================================================
    -- FORM LEVEL
    -- =========================================================================
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_PORT_CD           IN     NUMBER,
                                      P_DCLTN_ISN         IN     NUMBER,
                                      P_OPRTN_MODE        IN OUT NUMBER,
                                      P_SEARCH_CNTNR      IN OUT VARCHAR2,
                                      P_INSP_LOV_VISIBLE     OUT VARCHAR2,
                                      SSO_APP_USER        IN     VARCHAR2,
                                      P_MESSAGE              OUT VARCHAR2)
    IS
        v_count   NUMBER;
        v_type_cd NUMBER;
        v_mark    VARCHAR2(50);
    BEGIN
        P_MESSAGE := NULL;
        P_INSP_LOV_VISIBLE := 'N';
        IF FORMS_APX.CUSTOMS_SETTING_NUMBER('WRONG_ENTRY', 21) = 1 THEN
            SELECT COUNT(*) INTO v_count FROM xray_pending_results a, vssl_cntnrs b
             WHERE a.port_cd = b.port_cd AND a.cntnr_seq = b.cntnr_seq AND a.mfst_dt = b.mfst_dt
               AND a.mfst_nbr = b.mfst_nbr AND a.mfst_type = b.mfst_type AND a.action_status = 5
               AND a.create_by_user = WHEN_NEW_FORM_INSTANCE.SSO_APP_USER;
            IF v_count > 0 THEN
                FORMS_APX.ADD_MESSAGE(P_MESSAGE, 'يوجد عدد (' || v_count || ')' || ' ادخال خاطئ ');
            END IF;
        END IF;
        IF P_DCLTN_ISN IS NULL THEN
            RETURN;
        END IF;
        SELECT d.dcltn_type_cd INTO v_type_cd FROM declarations d
         WHERE d.port_cd = WHEN_NEW_FORM_INSTANCE.P_PORT_CD AND d.dcltn_isn = WHEN_NEW_FORM_INSTANCE.P_DCLTN_ISN;
        -- the containers of the declaration chosen for a manual inspection (X-ray suspect 1-2 or selection 5-8)
        FOR r IN (SELECT vc.cntnr_mrk
                    FROM vssl_bl_items vbi, vssl_bls vb, vssl_cntnrs vc, vssl_cntnr_inspcts vci
                   WHERE v_type_cd NOT IN (1, 2)
                     AND vb.port_cd = WHEN_NEW_FORM_INSTANCE.P_PORT_CD AND vb.dcltn_isn = WHEN_NEW_FORM_INSTANCE.P_DCLTN_ISN
                     AND vbi.port_cd = vb.port_cd AND vbi.mfst_nbr = vb.mfst_nbr AND vbi.mfst_type = vb.mfst_type
                     AND vbi.mfst_dt = vb.mfst_dt AND vbi.bl_seq = vb.bl_seq AND vbi.cntnr_seq IS NOT NULL
                     AND vbi.port_cd = vc.port_cd AND vbi.mfst_type = vc.mfst_type AND vbi.mfst_nbr = vc.mfst_nbr
                     AND vbi.mfst_dt = vc.mfst_dt AND vbi.cntnr_seq = vc.cntnr_seq
                     AND vc.port_cd = vci.port_cd AND vc.mfst_type = vci.mfst_type AND vc.mfst_nbr = vci.mfst_nbr
                     AND vc.mfst_dt = vci.mfst_dt AND vc.cntnr_seq = vci.cntnr_seq
                     AND ((vci.inspct_actn_cd = 1 AND vci.inspct_result_cd = 2) OR (vci.inspct_actn_cd = 5 AND vci.inspct_result_cd = 8))
                  UNION ALL
                  SELECT vc.cntnr_mrk
                    FROM sea_dlvy_orders sdo, sea_dlvy_items sdi, vssl_bl_items vbi, vssl_cntnrs vc, vssl_cntnr_inspcts vci
                   WHERE v_type_cd IN (1, 2)
                     AND sdo.port_cd = WHEN_NEW_FORM_INSTANCE.P_PORT_CD AND sdo.dcltn_isn = WHEN_NEW_FORM_INSTANCE.P_DCLTN_ISN
                     AND sdo.port_cd = sdi.port_cd AND sdo.shpg_agnt_nbr = sdi.shpg_agnt_nbr AND sdo.do_nbr = sdi.do_nbr
                     AND sdo.do_iss_dt = sdi.do_iss_dt AND sdi.mfst_port_cd = vbi.port_cd AND sdi.mfst_type = vbi.mfst_type
                     AND sdi.mfst_nbr = vbi.mfst_nbr AND sdi.mfst_dt = vbi.mfst_dt AND sdi.bl_seq = vbi.bl_seq
                     AND sdi.item_seq = vbi.item_seq AND vbi.port_cd = vc.port_cd AND vbi.mfst_type = vc.mfst_type
                     AND vbi.mfst_nbr = vc.mfst_nbr AND vbi.mfst_dt = vc.mfst_dt AND vbi.cntnr_seq = vc.cntnr_seq
                     AND vc.port_cd = vci.port_cd AND vc.mfst_type = vci.mfst_type AND vc.mfst_nbr = vci.mfst_nbr
                     AND vc.mfst_dt = vci.mfst_dt AND vc.cntnr_seq = vci.cntnr_seq
                     AND ((vci.inspct_actn_cd = 1 AND vci.inspct_result_cd = 2) OR (vci.inspct_actn_cd = 5 AND vci.inspct_result_cd = 8))) LOOP
            v_count := NVL(v_count, 0) + 1;
            v_mark := r.cntnr_mrk;
        END LOOP;
        IF v_type_cd NOT IN (1, 2) THEN
            P_OPRTN_MODE := 5;
        END IF;
        v_count := NVL(v_count, 0);
        IF v_count = 1 THEN
            P_SEARCH_CNTNR := v_mark;                   -- :SEARCH_CNTNR := :PARAMETER.P_CNTNR_MRK; do_key('next_item')
        ELSIF v_count > 1 THEN
            P_INSP_LOV_VISIBLE := 'Y';                  -- the list LOV_CNTNRS_INSP (button INSP_LOV, spec D4)
        END IF;
    END WHEN_NEW_FORM_INSTANCE;

    PROCEDURE CHECK_NEW_CNTNR (P_WORK_MODE        IN     NUMBER,
                               P_OPRTN_MODE       IN     NUMBER,
                               P_GLOBAL_V_WS_ID   IN     VARCHAR2,
                               P_SEARCH_CNTNR     IN OUT VARCHAR2,
                               P_MESSAGE          IN OUT VARCHAR2)
    IS
        v_status NUMBER := CASE WHEN confirm_user_exists = 'Y' AND P_OPRTN_MODE = 7 THEN 4 ELSE 2 END;
        v_ws_id2 VARCHAR2(100);
        v_mark   VARCHAR2(50);
    BEGIN
        IF NVL(P_WORK_MODE, 2) <> 1 OR xray_flag('XRAY_MAKECASE_FLAG', 'Y') = 'N' THEN
            RETURN;                                     -- PRE-FORM: SWITCH_WORK_MODE(2) when MakeCase is off
        END IF;
        v_ws_id2 := work_station(P_GLOBAL_V_WS_ID, P_OPRTN_MODE);
        SELECT vc.cntnr_mrk INTO v_mark
          FROM vssl_cntnrs vc, xray_cntnr_inspcts xc
         WHERE vc.port_cd = xc.port_cd AND vc.mfst_type = xc.mfst_type AND vc.mfst_nbr = xc.mfst_nbr
           AND vc.mfst_dt = xc.mfst_dt AND vc.cntnr_seq = xc.cntnr_seq
           AND xc.cstms_ws_id = v_ws_id2 AND xc.rec_status_cd = v_status;
        P_SEARCH_CNTNR := v_mark;
        FORMS_APX.ADD_MESSAGE(P_MESSAGE, CASE WHEN P_OPRTN_MODE = 7 THEN c_msg_new_xray_cnfm ELSE FORMS_APX.ARABIC_MESSAGE(18, 354) END);
    EXCEPTION
        WHEN TOO_MANY_ROWS THEN
            FORMS_APX.ADD_MESSAGE(P_MESSAGE, c_msg_many_images);  -- Forms then opens LOV_XRAY_CNTNRS (spec D4)
        WHEN NO_DATA_FOUND THEN
            NULL;
    END CHECK_NEW_CNTNR;

    FUNCTION XRAY_TIMER_INTERVAL RETURN NUMBER
    IS
        v_interval NUMBER;
    BEGIN
        v_interval := TO_NUMBER(gnrl.get_customs_setting('XRAY_TIMER', 180));
        RETURN NVL(v_interval, 15000);
    EXCEPTION
        WHEN VALUE_ERROR THEN
            RETURN 15000;
    END XRAY_TIMER_INTERVAL;

    FUNCTION NEW_XRAY_CONTAINER (P_WORK_MODE      IN NUMBER,
                                 P_OPRTN_MODE     IN NUMBER,
                                 P_GLOBAL_V_WS_ID IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_status NUMBER := CASE WHEN confirm_user_exists = 'Y' AND P_OPRTN_MODE = 7 THEN 4 ELSE 2 END;
        v_ws_id2 VARCHAR2(100);
        v_mark   VARCHAR2(50);
    BEGIN
        IF NVL(P_WORK_MODE, 2) <> 1 OR xray_flag('XRAY_MAKECASE_FLAG', 'Y') = 'N' THEN
            RETURN NULL;
        END IF;
        v_ws_id2 := work_station(P_GLOBAL_V_WS_ID, P_OPRTN_MODE);
        SELECT vc.cntnr_mrk INTO v_mark
          FROM vssl_cntnrs vc, xray_cntnr_inspcts xc
         WHERE vc.port_cd = xc.port_cd AND vc.mfst_type = xc.mfst_type AND vc.mfst_nbr = xc.mfst_nbr
           AND vc.mfst_dt = xc.mfst_dt AND vc.cntnr_seq = xc.cntnr_seq
           AND xc.cstms_ws_id = v_ws_id2 AND xc.rec_status_cd = v_status;
        RETURN v_mark;
    EXCEPTION
        WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
            RETURN NULL;
    END NEW_XRAY_CONTAINER;

    FUNCTION XRAY_WORK_STATION (P_GLOBAL_V_WS_ID IN VARCHAR2,
                                P_OPRTN_MODE     IN NUMBER)
       RETURN VARCHAR2
    IS
    BEGIN
        RETURN work_station(P_GLOBAL_V_WS_ID, P_OPRTN_MODE);
    END XRAY_WORK_STATION;

    FUNCTION XRAY_REC_STATUS (P_OPRTN_MODE IN NUMBER)
       RETURN NUMBER
    IS
    BEGIN
        RETURN CASE WHEN confirm_user_exists = 'Y' AND P_OPRTN_MODE = 7 THEN 4 ELSE 2 END;
    END XRAY_REC_STATUS;

    FUNCTION INSPECTION_PERIOD_START RETURN VARCHAR2
    IS
    BEGIN
        RETURN FORMS_APX.HIJRI_TEXT(hijdate_db.add_hij_days(FORMS_APX.CUR_HIJ_DATE, -30));
    END INSPECTION_PERIOD_START;

    PROCEDURE HANG_XRAY_IMAGES (P_ROW_IDS        IN     VARCHAR2,
                                SSO_APP_USER     IN     VARCHAR2,
                                P_GLOBAL_V_WS_ID IN     VARCHAR2,
                                P_MESSAGE           OUT VARCHAR2)
    IS
        v_ids   apex_t_varchar2 := apex_string.split(HANG_XRAY_IMAGES.P_ROW_IDS, ':');
        v_count PLS_INTEGER := 0;
    BEGIN
        FOR i IN 1 .. v_ids.COUNT LOOP
            IF v_ids(i) IS NOT NULL THEN
                FOR r IN (SELECT x.ROWID AS rid, x.port_cd, x.mfst_type, x.mfst_nbr, x.mfst_dt, x.cntnr_seq
                            FROM xray_cntnr_inspcts x
                           WHERE x.ROWID = CHARTOROWID(v_ids(i)) AND x.rec_status_cd = 2) LOOP
                    UPDATE xray_cntnr_inspcts SET rec_status_cd = 9 WHERE ROWID = r.rid;
                    -- :PARAMETER.P_CURR_PORT_CD := :PORT_CD of the row (LOV form), MI-MM-YYYY key date
                    FORMS_APX.ADD_ACTIVITY(c_activity_object, c_subject_cntnr, 29, r.port_cd || '!' || r.mfst_type || '!' || r.mfst_nbr || '!'
                                     || TO_CHAR(r.mfst_dt, 'MI-MM-YYYY') || '!' || r.cntnr_seq,
                                 r.port_cd, HANG_XRAY_IMAGES.SSO_APP_USER, HANG_XRAY_IMAGES.P_GLOBAL_V_WS_ID);
                    v_count := v_count + 1;
                END LOOP;
            END IF;
        END LOOP;
        P_MESSAGE := CASE WHEN v_count = 0 THEN 'لم يتم اختيار أي صورة' ELSE 'تم حذف ' || v_count || ' صورة' END;
    EXCEPTION
        WHEN SYS_INVALID_ROWID THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_record);
    END HANG_XRAY_IMAGES;

    -- =========================================================================
    -- BLOCK SEARCH_BLK
    -- =========================================================================
    PROCEDURE SEARCH_CNTNR_KEY_NEXT_ITEM (P_SEARCH_CNTNR  IN     VARCHAR2,
                                          P_PORT_CD       IN     NUMBER,
                                          P_DCLTN_ISN     IN     NUMBER,
                                          P_DCLTN_MODE    IN OUT NUMBER,
                                          P_CURR_PORT_CD  IN     NUMBER,
                                          P_PAGE_PK          OUT VARCHAR2,
                                          P_MESSAGE          OUT VARCHAR2)
    IS
        v_aeo      NUMBER;
        v_rowid    ROWID;
        v_vc       vssl_cntnrs%ROWTYPE;
        v_dc_isn   NUMBER;
        v_auto     NUMBER;
    BEGIN
        P_PAGE_PK := NULL;
        P_MESSAGE := NULL;
        IF P_SEARCH_CNTNR IS NULL THEN
            RETURN;
        END IF;
        -- the AEO declaration of the newest manifest of the mark
        SELECT COUNT(*) INTO v_aeo
          FROM sea_dlvy_orders sdo, sea_dlvy_items sdi, vssl_bl_items vbi, vssl_cntnrs vc, declarations d
         WHERE sdo.port_cd = d.port_cd AND sdo.dcltn_isn = d.dcltn_isn AND sdo.port_cd = sdi.port_cd
           AND sdo.shpg_agnt_nbr = sdi.shpg_agnt_nbr AND sdo.do_nbr = sdi.do_nbr AND sdo.do_iss_dt = sdi.do_iss_dt
           AND sdi.mfst_port_cd = vbi.port_cd AND sdi.mfst_type = vbi.mfst_type AND sdi.mfst_nbr = vbi.mfst_nbr
           AND sdi.mfst_dt = vbi.mfst_dt AND sdi.bl_seq = vbi.bl_seq AND sdi.item_seq = vbi.item_seq
           AND vbi.port_cd = vc.port_cd AND vbi.mfst_type = vc.mfst_type AND vbi.mfst_nbr = vc.mfst_nbr
           AND vbi.mfst_dt = vc.mfst_dt AND vbi.cntnr_seq = vc.cntnr_seq
           AND vc.cntnr_mrk = SEARCH_CNTNR_KEY_NEXT_ITEM.P_SEARCH_CNTNR AND d.aeo_rsn_isn IS NOT NULL
           AND vc.mfst_dt = (SELECT MAX(v3.mfst_dt) FROM vssl_cntnrs v3
                              WHERE v3.cntnr_mrk = SEARCH_CNTNR_KEY_NEXT_ITEM.P_SEARCH_CNTNR
                                AND NVL(v3.cntnr_sta_cd, 0) <> 2);
        IF v_aeo > 0 THEN
            FORMS_APX.ADD_MESSAGE(P_MESSAGE, c_msg_aeo);
        END IF;
        v_rowid := find_container(P_SEARCH_CNTNR, P_PORT_CD, P_DCLTN_ISN, P_DCLTN_MODE);
        IF v_rowid IS NULL THEN
            -- Forms FORM_TRIGGER_FAILURE: the page opens and shows the text in its PAGE_MESSAGE region (009, user
            -- 2026-12-15: apex_error.add_error in Before Header showed garbled characters)
            FORMS_APX.ADD_MESSAGE(P_MESSAGE, c_msg_not_selected);
            RETURN;
        END IF;
        SELECT vc.* INTO v_vc FROM vssl_cntnrs vc WHERE vc.ROWID = v_rowid;
        IF v_vc.mfst_type = 2 THEN
            P_DCLTN_MODE := 2;                          -- tab EXPORT shown, CLEARED_CNTNRS hidden
        ELSE
            IF agt.cntnr_has_remain(v_vc.port_cd, v_vc.mfst_type, v_vc.mfst_nbr, v_vc.mfst_dt, v_vc.cntnr_seq) = 0 THEN
                FORMS_APX.ADD_MESSAGE(P_MESSAGE, c_msg_cleared);
            END IF;
            -- SUGGESTION: Forms passes an unset local V_PORT_CD here, so the payment check never finds the declaration
            --             (kept as in Forms; PRE-INSERT runs it with the container port)
            dcltn_from_cntnr_mark(NULL, P_SEARCH_CNTNR, v_dc_isn);
            IF must_pay_first(P_SEARCH_CNTNR, v_dc_isn, P_CURR_PORT_CD) = 1 THEN
                FORMS_APX.ADD_MESSAGE(P_MESSAGE, c_msg_pay_first);
            END IF;
        END IF;
        v_auto := xray_sea.is_xray_auto_selected(P_CURR_PORT_CD, P_SEARCH_CNTNR);
        IF v_auto <> 1 AND declaration_ready(v_vc, P_DCLTN_MODE) = 0 THEN
            -- Forms FORM_TRIGGER_FAILURE: the page opens and shows the text in its PAGE_MESSAGE region (009, user
            -- 2026-12-15: apex_error.add_error in Before Header showed garbled characters)
            FORMS_APX.ADD_MESSAGE(P_MESSAGE, c_msg_wrong_stage);
            RETURN;
        END IF;
        P_PAGE_PK := TRANSLATE(ROWIDTOCHAR(v_rowid), '+/', '-_');
    END SEARCH_CNTNR_KEY_NEXT_ITEM;

    FUNCTION SEARCH_CNTNR_VALIDATION (P_SEARCH_CNTNR IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        RETURN CASE WHEN P_SEARCH_CNTNR IS NULL THEN c_msg_search_req END;
    END SEARCH_CNTNR_VALIDATION;

    -- =========================================================================
    -- BLOCK VC
    -- =========================================================================
    PROCEDURE VC_POST_QUERY (P_PAGE_PK            IN OUT VARCHAR2,
                             P_SEARCH_CNTNR       IN     VARCHAR2,
                             P_OPRTN_MODE         IN     NUMBER,
                             P_DCLTN_MODE         IN     NUMBER,
                             P_CURR_PORT_CD       IN     NUMBER,
                             P_MEAN_SHPMT_TYPE_CD    OUT VARCHAR2,
                             P_L_CNTT_CNTNR_TYPE     OUT VARCHAR2,
                             P_ACTL_QTY              OUT NUMBER,
                             P_ACTL_WGT              OUT NUMBER,
                             P_MESSAGE            IN OUT VARCHAR2)
    IS
        v_vc      vssl_cntnrs%ROWTYPE := cntnr_row(P_PAGE_PK);
        v_pending NUMBER;
    BEGIN
        IF v_vc.cntnr_seq IS NULL THEN
            RETURN;
        END IF;
        -- the risk message (Forms FLASH_ALERT, spec D6)
        FOR r IN (SELECT vs.risk_msg FROM vssl_cntnrs_risk_msgs vs
                   WHERE vs.port_cd = v_vc.port_cd AND vs.mfst_type = v_vc.mfst_type AND vs.mfst_nbr = v_vc.mfst_nbr
                     AND vs.mfst_dt = v_vc.mfst_dt AND vs.cntnr_seq = v_vc.cntnr_seq) LOOP
            FORMS_APX.ADD_MESSAGE(P_MESSAGE, r.risk_msg);
        END LOOP;
        IF P_OPRTN_MODE NOT IN (1, 3) THEN
            FORMS_APX.ADD_MESSAGE(P_MESSAGE, c_msg_xray_result);
        ELSIF P_OPRTN_MODE = 3 AND FORMS_APX.CUSTOMS_SETTING_NUMBER('PENDING_RSLT_SETTING', 21) = 1 AND v_vc.mfst_type = 1 THEN
            v_pending := chk_pending_rslt(v_vc);
            IF v_pending IN (0, 1, 2) OR (v_pending = 3 AND FORMS_APX.CUSTOMS_SETTING_NUMBER('WRONG_ENTRY', 21) = 0) THEN
                FORMS_APX.ADD_MESSAGE(P_MESSAGE, pending_text(v_pending));
            END IF;
        ELSIF P_OPRTN_MODE = 3 AND FORMS_APX.CUSTOMS_SETTING_NUMBER('PENDING_RSLT_EXP', 21) = 1 AND v_vc.mfst_type = 2 THEN
            v_pending := chk_pending_rslt(v_vc);           -- 013: CHK_PENDING_RSLT_EXP (Forms 77)
            IF v_pending IN (0, 1, 2) OR (v_pending = 3 AND FORMS_APX.CUSTOMS_SETTING_NUMBER('WRONG_ENTRY', 21) = 0) THEN
                FORMS_APX.ADD_MESSAGE(P_MESSAGE, pending_text(v_pending));
            END IF;
        END IF;
        -- SUGGESTION: the Forms branch of mode 4 sits inside "ELSIF mode = 3" and never runs (kept as in Forms)
        IF xray_sea.is_xray_auto_selected(P_CURR_PORT_CD, P_SEARCH_CNTNR) <> 1 THEN
            IF declaration_ready(v_vc, P_DCLTN_MODE) = 0 THEN
                P_PAGE_PK := NULL;                      -- FORM_TRIGGER_FAILURE in POST-QUERY: the record is not shown
                FORMS_APX.ADD_MESSAGE(P_MESSAGE, c_msg_not_shown);
                RETURN;
            END IF;
            SELECT SUM(vbi.actl_qty), SUM(vbi.actl_wgt) INTO VC_POST_QUERY.P_ACTL_QTY, VC_POST_QUERY.P_ACTL_WGT   -- PU SHOW_CNTNR_QTY
              FROM vssl_bl_items vbi
             WHERE vbi.port_cd = v_vc.port_cd AND vbi.mfst_type = v_vc.mfst_type AND vbi.mfst_nbr = v_vc.mfst_nbr
               AND vbi.mfst_dt = v_vc.mfst_dt AND vbi.cntnr_seq = v_vc.cntnr_seq;
        END IF;
        BEGIN
            SELECT ct.cntnr_type INTO VC_POST_QUERY.P_L_CNTT_CNTNR_TYPE FROM cntnr_types ct WHERE ct.cntnr_type_cd = v_vc.cntnr_type_cd;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                FORMS_APX.ADD_MESSAGE(P_MESSAGE, 'لا يوجد نوع حاوية بهذا الرمز');
        END;
        BEGIN
            SELECT SUBSTR(rc.rv_meaning, 1, 39) INTO VC_POST_QUERY.P_MEAN_SHPMT_TYPE_CD FROM cg_ref_codes rc
             WHERE rc.rv_domain = 'CNTNR_SHPMT_TYPE' AND rc.rv_low_value = TO_CHAR(v_vc.shpmt_type_cd);
        EXCEPTION
            WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
                P_MEAN_SHPMT_TYPE_CD := NULL;
        END;
    END VC_POST_QUERY;

    -- =========================================================================
    -- DETAIL BLOCKS
    -- =========================================================================
    PROCEDURE DECLARATION_POST_QUERY (P_PAGE_PK            IN     VARCHAR2,
                                      P_DCLTN_MODE         IN     NUMBER,
                                      P_CURR_PORT_CD       IN     NUMBER,
                                      P_SDO_DCLTN_ISN         OUT NUMBER,
                                      P_DCLTN_STA_CD          OUT NUMBER,
                                      P_DCLTN_TYPE_CD         OUT NUMBER,
                                      P_EXPORT_IMPR_NAME      OUT VARCHAR2,
                                      P_CNTNR_COUNT           OUT VARCHAR2,
                                      P_CLEARED_CNTNRS        OUT VARCHAR2,
                                      P_MESSAGE            IN OUT VARCHAR2)
    IS
        v_vc       vssl_cntnrs%ROWTYPE := cntnr_row(P_PAGE_PK);
        v_stats    NUMBER;
        v_impr_nbr NUMBER;
        v_code     NUMBER;
        v_msg      VARCHAR2(32000);
        v_color    NUMBER;
    BEGIN
        IF v_vc.cntnr_seq IS NULL THEN
            RETURN;
        END IF;
        IF P_DCLTN_MODE = 2 THEN
            -- E_VSSL_BL_ITEMS.L_VB_DCLTN_ISN of the first BL + GET_IMPR_NAME_EXPORT (the agent of the declaration)
            BEGIN
                SELECT x.dcltn_isn, x.dcltn_type_cd, x.arbc_impr_name
                  INTO DECLARATION_POST_QUERY.P_SDO_DCLTN_ISN, DECLARATION_POST_QUERY.P_DCLTN_TYPE_CD,
                       DECLARATION_POST_QUERY.P_EXPORT_IMPR_NAME
                  FROM (SELECT vb.dcltn_isn, d.dcltn_type_cd, imp.arbc_impr_name
                          FROM vssl_bl_items vbi, vssl_bls vb, declarations d, importers imp
                         WHERE vbi.port_cd = v_vc.port_cd AND vbi.mfst_type = v_vc.mfst_type
                           AND vbi.mfst_nbr = v_vc.mfst_nbr AND vbi.mfst_dt = v_vc.mfst_dt
                           AND vbi.cntnr_seq = v_vc.cntnr_seq
                           AND vb.port_cd = vbi.port_cd AND vb.mfst_type = vbi.mfst_type AND vb.mfst_nbr = vbi.mfst_nbr
                           AND vb.mfst_dt = vbi.mfst_dt AND vb.bl_seq = vbi.bl_seq
                           AND d.port_cd (+) = vb.port_cd AND d.dcltn_isn (+) = vb.dcltn_isn
                           AND imp.port_cd (+) = d.port_cd AND imp.impr_nbr (+) = d.agent_nbr
                         ORDER BY vbi.bl_seq, vbi.item_seq) x
                 WHERE ROWNUM = 1;
            EXCEPTION
                WHEN NO_DATA_FOUND THEN
                    NULL;
            END;
            IF FORMS_APX.CUSTOMS_SETTING_NUMBER('JOIN_EXP_DEC_DATA', 27) = 1 THEN
                v_stats := stats_declaration(v_vc.cntnr_mrk);
                IF v_stats IS NOT NULL THEN
                    P_SDO_DCLTN_ISN := v_stats;
                    BEGIN
                        SELECT sd.impr_expr_nbr INTO v_impr_nbr FROM stats_dcltns sd
                         WHERE sd.port_cd = v_vc.port_cd AND sd.stats_isn = v_stats;
                        SELECT imp.arbc_impr_name INTO DECLARATION_POST_QUERY.P_EXPORT_IMPR_NAME FROM importers imp
                         WHERE imp.port_cd = v_vc.port_cd AND imp.impr_nbr = v_impr_nbr;
                    EXCEPTION
                        WHEN NO_DATA_FOUND THEN
                            NULL;
                    END;
                END IF;
            END IF;
            -- SUGGESTION: the export checks of Forms read SEA_DLVY_ITEMS.DCLTN_STA_CD, which is empty in export mode
            P_DCLTN_STA_CD := NULL;
        ELSE
            import_declaration(v_vc, P_SDO_DCLTN_ISN, P_DCLTN_STA_CD, P_DCLTN_TYPE_CD);
        END IF;
        IF P_SDO_DCLTN_ISN IS NOT NULL THEN
            declaration_counts(P_SDO_DCLTN_ISN, P_DCLTN_MODE, P_CURR_PORT_CD, P_CNTNR_COUNT, P_CLEARED_CNTNRS);
            -- DCLTN_ITEMS.POST-QUERY: the risk engine messages (Forms FLASH_ALERT, spec D6)
            sas_utl.get_sas_messages(P_CURR_PORT_CD, NULL, NULL, P_SDO_DCLTN_ISN, 1, 20, v_code, v_msg, v_color);
            IF v_code = 1 THEN
                FORMS_APX.ADD_MESSAGE(P_MESSAGE, 'الرقم المبدئي :' || P_SDO_DCLTN_ISN || CHR(10) || v_msg);
            END IF;
        END IF;
    END DECLARATION_POST_QUERY;

    PROCEDURE VBI_POST_QUERY (P_PAGE_PK         IN     VARCHAR2,
                              P_TRNST_NBR          OUT NUMBER,
                              P_TRNST_DT           OUT VARCHAR2,
                              P_TRNST_STATUS       OUT VARCHAR2,
                              P_GOODS_DES          OUT VARCHAR2)
    IS
        v_vc      vssl_cntnrs%ROWTYPE := cntnr_row(P_PAGE_PK);
        v_bl_seq  NUMBER;
        v_dt      DATE;
        v_sta_cd  NUMBER;
    BEGIN
        IF v_vc.cntnr_seq IS NULL THEN
            RETURN;
        END IF;
        SELECT MIN(vbi.bl_seq) INTO v_bl_seq FROM vssl_bl_items vbi
         WHERE vbi.port_cd = v_vc.port_cd AND vbi.mfst_type = v_vc.mfst_type AND vbi.mfst_nbr = v_vc.mfst_nbr
           AND vbi.mfst_dt = v_vc.mfst_dt AND vbi.cntnr_seq = v_vc.cntnr_seq;
        BEGIN
            SELECT t.trnst_nbr, t.trnst_dt, t.trnst_status_cd INTO VBI_POST_QUERY.P_TRNST_NBR, v_dt, v_sta_cd
              FROM trnst_shpmnts tsh, transits t
             WHERE tsh.sdp_port_cd = t.sdp_port_cd AND tsh.shp_trnst_type = t.trnst_type
               AND tsh.shp_trnst_nbr = t.trnst_nbr AND tsh.shp_trnst_dt = t.trnst_dt
               AND tsh.sdp_port_cd = v_vc.port_cd AND tsh.vssl_mfst_type = v_vc.mfst_type
               AND tsh.vssl_mfst_nbr = v_vc.mfst_nbr AND tsh.vssl_mfst_dt = v_vc.mfst_dt
               AND tsh.vssl_bl_seq = v_bl_seq AND ROWNUM = 1;
            FOR r IN (SELECT tsh.goods_des FROM trnst_shpmnts tsh
                       WHERE tsh.sdp_port_cd = v_vc.port_cd AND tsh.vssl_mfst_type = v_vc.mfst_type
                         AND tsh.vssl_mfst_nbr = v_vc.mfst_nbr AND tsh.vssl_mfst_dt = v_vc.mfst_dt
                         AND tsh.vssl_bl_seq = v_bl_seq) LOOP
                P_GOODS_DES := SUBSTR(P_GOODS_DES || '-' || r.goods_des, 1, 500);
            END LOOP;
            P_TRNST_DT := FORMS_APX.HIJRI_TEXT(v_dt);
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                NULL;
        END;
        BEGIN
            SELECT ts.trnst_status_name INTO VBI_POST_QUERY.P_TRNST_STATUS FROM trnst_status ts WHERE ts.trnst_status_cd = v_sta_cd;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                NULL;
        END;
    END VBI_POST_QUERY;

    FUNCTION DECLARATION_STATUS_DESC (P_PORT_CD   IN NUMBER,
                                      P_DCLTN_ISN IN NUMBER)
       RETURN VARCHAR2
    IS
        v_type_cd NUMBER;
        v_desc    VARCHAR2(200);
        v_sta_cd  NUMBER;
    BEGIN
        v_sta_cd := org_dcltn_status(P_PORT_CD, P_DCLTN_ISN);   -- private function: not inside SQL
        SELECT d.dcltn_type_cd INTO v_type_cd FROM declarations d
         WHERE d.port_cd = DECLARATION_STATUS_DESC.P_PORT_CD AND d.dcltn_isn = DECLARATION_STATUS_DESC.P_DCLTN_ISN;
        SELECT ds.dcltn_sta_desc INTO v_desc FROM dcltn_status ds
         WHERE ds.dcltn_type_cd = v_type_cd AND ds.dcltn_sta_cd = v_sta_cd;
        RETURN v_desc;
    EXCEPTION
        WHEN OTHERS THEN
            RETURN NULL;
    END DECLARATION_STATUS_DESC;

    -- =========================================================================
    -- BLOCK VC_INSPCTS
    -- =========================================================================
    PROCEDURE VC_INSPCTS_WHEN_CREATE_RECORD (P_PAGE_PK              IN     VARCHAR2,
                                             P_SEARCH_CNTNR         IN     VARCHAR2,
                                             P_OPRTN_MODE           IN     NUMBER,
                                             P_DCLTN_MODE           IN     NUMBER,
                                             P_PORT_CD              IN     NUMBER,
                                             P_DCLTN_ISN            IN     NUMBER,
                                             P_SDO_DCLTN_ISN        IN     NUMBER,
                                             P_DCLTN_STA_CD         IN     NUMBER,
                                             P_CURR_PORT_CD         IN     NUMBER,
                                             SSO_APP_USER           IN     VARCHAR2,
                                             P_EXCEPTION_RESULT_4   IN     VARCHAR2,
                                             P_INSPCT_ACTN_SEQ         OUT NUMBER,
                                             P_INSPCT_ACTN_CD          OUT VARCHAR2,
                                             P_INSPCT_RESULT_CD        OUT VARCHAR2,
                                             P_INSPCT_STA_CD           OUT NUMBER,
                                             P_MEAN_INSPCT_STA_CD      OUT VARCHAR2,
                                             P_INSPCT_USER_ID          OUT VARCHAR2,
                                             P_XRAY_SCAN_ID            OUT VARCHAR2,
                                             P_INSPECTION_ALLOWED      OUT VARCHAR2,
                                             P_RESULT_ENTERABLE        OUT VARCHAR2,
                                             P_MESSAGE              IN OUT VARCHAR2)
    IS
        v_vc       vssl_cntnrs%ROWTYPE := cntnr_row(P_PAGE_PK);
        v_cnfrm    VARCHAR2(10) := confirm_user_exists;
        v_auto     NUMBER;
        v_dt       DATE;
        v_isn      NUMBER;
        v_count    NUMBER;
        v_last     NUMBER;
        v_result   NUMBER;
        v_status   NUMBER;
        v_before   NUMBER;
        v_without  NUMBER;
        v_stats    NUMBER;
        v_sta      NUMBER;
        v_error    VARCHAR2(4000);
        v_ok       VARCHAR2(1) := 'N';
    BEGIN
        P_INSPECTION_ALLOWED := 'N';
        P_RESULT_ENTERABLE := 'N';
        IF v_vc.cntnr_seq IS NULL OR P_SEARCH_CNTNR IS NULL THEN
            RETURN;
        END IF;
        -- WHEN-CREATE-RECORD + INITIALIZE_LIST_VALUES: the defaults of the mode
        SELECT NVL(MAX(ci.inspct_actn_seq) + 1, 1) INTO VC_INSPCTS_WHEN_CREATE_RECORD.P_INSPCT_ACTN_SEQ FROM vssl_cntnr_inspcts ci
         WHERE ci.port_cd = v_vc.port_cd AND ci.mfst_type = v_vc.mfst_type AND ci.mfst_nbr = v_vc.mfst_nbr
           AND ci.mfst_dt = v_vc.mfst_dt AND ci.cntnr_seq = v_vc.cntnr_seq;
        P_INSPCT_USER_ID := SSO_APP_USER;
        P_INSPCT_STA_CD := CASE WHEN P_OPRTN_MODE = 2 THEN 2 ELSE 1 END;
        -- static LOV values (LOV_INSPECTION_ACTIONS / LOV_INSPECTION_RESULTS): text, never a NUMBER
        P_INSPCT_ACTN_CD := CASE WHEN P_OPRTN_MODE IN (1, 2) THEN '0'
                                 WHEN P_OPRTN_MODE = 3 THEN '1'
                                 WHEN P_OPRTN_MODE = 4 THEN CASE WHEN v_cnfrm = 'N' THEN '1' ELSE '3' END
                                 WHEN P_OPRTN_MODE = 7 THEN '3'
                                 WHEN P_OPRTN_MODE = 5 THEN '2'
                                 WHEN P_OPRTN_MODE = 6 THEN '4'
                                 WHEN P_OPRTN_MODE = 8 THEN '6' END;
        P_INSPCT_RESULT_CD := CASE WHEN P_OPRTN_MODE IN (1, 2) THEN '0'
                                   WHEN P_OPRTN_MODE IN (3, 4, 5, 7) THEN '1'
                                   WHEN P_OPRTN_MODE = 6 THEN '2'
                                   WHEN P_OPRTN_MODE = 8 THEN '6' END;
        BEGIN
            SELECT SUBSTR(rc.rv_meaning, 1, 4) INTO VC_INSPCTS_WHEN_CREATE_RECORD.P_MEAN_INSPCT_STA_CD FROM cg_ref_codes rc
             WHERE rc.rv_domain = 'INSPCT_XRAY_STATUS' AND rc.rv_low_value = TO_CHAR(VC_INSPCTS_WHEN_CREATE_RECORD.P_INSPCT_STA_CD);
        EXCEPTION
            WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
                P_MEAN_INSPCT_STA_CD := NULL;
        END;
        v_auto := xray_sea.is_xray_auto_selected(P_CURR_PORT_CD, P_SEARCH_CNTNR);
        -- WHEN-CREATE-RECORD: the declaration of the container must be in a workable status
        IF v_auto <> 1 THEN
            IF P_SDO_DCLTN_ISN IS NULL THEN
                v_error := FORMS_APX.ARABIC_MESSAGE(18, 349);
            ELSIF P_DCLTN_MODE = 2 AND P_DCLTN_STA_CD NOT IN (2, 4, 8) THEN
                v_error := FORMS_APX.ARABIC_MESSAGE(18, 348);
            ELSIF NVL(P_DCLTN_MODE, 0) <> 2 AND P_DCLTN_STA_CD NOT IN (3, 4, 5, 6, 17, 15, 7, 16) THEN
                v_error := FORMS_APX.ARABIC_MESSAGE(18, 348);
            END IF;
        END IF;
        -- WHEN-NEW-RECORD-INSTANCE: a cancelled / closed statistical export declaration (7 / 8)
        IF v_error IS NULL AND P_DCLTN_MODE = 2 AND FORMS_APX.CUSTOMS_SETTING_NUMBER('JOIN_EXP_DEC_DATA', 27) = 1 THEN
            v_stats := stats_declaration(v_vc.cntnr_mrk);
            IF v_stats IS NOT NULL THEN
                BEGIN
                    SELECT sd.stats_status INTO v_sta FROM stats_dcltns sd WHERE sd.stats_isn = v_stats;
                EXCEPTION
                    WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
                        v_sta := NULL;
                END;
                IF v_sta IN (7, 8) THEN
                    -- Forms: FORM_TRIGGER_FAILURE without a message (no new action)
                    RETURN;
                END IF;
            END IF;
        END IF;
        IF v_error IS NOT NULL THEN
            FORMS_APX.ADD_MESSAGE(P_MESSAGE, v_error);
            RETURN;
        END IF;
        -- WHEN-NEW-RECORD-INSTANCE: the rules of the last action per mode
        v_dt := declaration_date(P_PORT_CD, P_DCLTN_ISN);
        v_isn := CASE WHEN v_dt IS NOT NULL AND v_dt >= local_inspection_date THEN P_DCLTN_ISN END;
        last_action(v_vc, P_PORT_CD, v_isn, v_count, v_last, v_result, v_status, P_XRAY_SCAN_ID);
        IF v_isn IS NULL AND P_DCLTN_ISN IS NOT NULL THEN
            -- SUGGESTION: Forms filters "DCLTN_ISN = :PARAMETER.P_DCLTN_ISN OR NULL" also for an older declaration
            last_action(v_vc, P_PORT_CD, P_DCLTN_ISN, v_count, v_last, v_result, v_status, P_XRAY_SCAN_ID);
        END IF;
        v_before := CASE WHEN v_last <> 0 THEN check_xray_entry_befor(v_vc) ELSE 1 END;
        IF P_OPRTN_MODE = 1 THEN
            v_without := check_xray_without_entry(v_vc);
            IF v_auto <> 1 THEN
                IF (v_last = 5 AND v_result <> 7) OR (v_last = 0 AND v_status = 2) OR (v_last = 6 AND v_result = 6)
                   OR (v_last > 0 AND v_status = 1 AND v_result = 4) OR v_without > 0 THEN
                    IF chk_door_inspct_rslt_exist(P_SDO_DCLTN_ISN, P_DCLTN_MODE, P_CURR_PORT_CD) = 0 THEN
                        v_error := c_msg_door_first;
                    END IF;
                ELSIF v_last = -1 THEN
                    v_error := c_msg_not_in_dcltn;
                ELSIF v_last = 5 AND v_result = 7 THEN
                    v_error := c_msg_door_result;
                ELSE
                    v_error := c_msg_selected_once;
                END IF;
            END IF;
            IF v_error IS NULL THEN
                IF v_count = 0 OR (v_last = 0 AND v_status = 2) OR (v_last > 0 AND v_status = 1 AND v_result = 4)
                   OR v_last = 5 OR (v_last = 6 AND v_result = 6) OR v_without > 0 THEN
                    v_ok := 'Y';
                ELSE
                    v_error := c_msg_no_entry;
                END IF;
            END IF;
        ELSIF P_OPRTN_MODE = 2 THEN
            IF v_count > 0 AND v_last = 0 AND v_status = 1 THEN
                v_ok := 'Y';
            ELSE
                v_error := FORMS_APX.ARABIC_MESSAGE(18, 95);
            END IF;
        ELSIF P_OPRTN_MODE = 3 THEN
            -- :GLOBAL.EXCEPTION_RESULT_4 = 1: the container was chosen from LOV_CNTNR_TRNST_DATA (P7501_EXCEPTION_RESULT_4)
            IF (v_count > 0 AND v_last IN (0, 5) AND v_status = 1) OR v_before > 0
               OR NVL(TRIM(VC_INSPCTS_WHEN_CREATE_RECORD.P_EXCEPTION_RESULT_4), '0') = '1' THEN
                v_ok := 'Y';
            ELSE
                v_error := FORMS_APX.ARABIC_MESSAGE(18, 75);
            END IF;
        ELSIF P_OPRTN_MODE = 7 THEN
            IF v_cnfrm = 'Y' AND v_count > 0 AND v_last = 1 AND v_status = 1 THEN
                v_ok := 'Y';
            ELSE
                v_error := FORMS_APX.ARABIC_MESSAGE(18, 75);
            END IF;
        ELSIF P_OPRTN_MODE = 8 THEN
            IF v_last = 5 AND v_result = 7 THEN
                IF P_DCLTN_MODE = 2 THEN
                    NULL;                               -- Forms: neither allowed nor refused (block stays query only)
                ELSIF P_DCLTN_STA_CD = 5 THEN
                    v_ok := 'Y';
                ELSE
                    v_error := c_msg_collect_first;
                END IF;
            ELSE
                v_error := FORMS_APX.ARABIC_MESSAGE(18, 75);
            END IF;
        ELSIF P_OPRTN_MODE = 4 THEN
            IF (v_cnfrm = 'N' AND ((v_count > 0 AND v_last IN (0, 1) AND v_status = 1) OR v_before > 0))
               OR (v_cnfrm <> 'N' AND v_count > 0 AND v_last = 3 AND v_status = 1) THEN
                v_ok := 'Y';
            ELSE
                v_error := FORMS_APX.ARABIC_MESSAGE(18, 85);
            END IF;
        ELSIF P_OPRTN_MODE = 5 THEN
            IF v_cnfrm = 'N' THEN
                IF (v_count > 0 AND v_last = 1 AND v_result IN (2, 3)) OR check_inseprct_manual(v_vc, P_DCLTN_ISN) > 0 THEN
                    v_ok := 'Y';
                ELSE
                    v_error := FORMS_APX.ARABIC_MESSAGE(18, 295);
                END IF;
            ELSIF chk_confrm_rslt(v_vc) = 0 THEN
                v_error := c_msg_not_confirmed;
            ELSIF (v_count > 0 AND v_last = 3 AND v_result IN (2, 3) AND v_status = 1)
                  OR check_inseprct_manual(v_vc, P_DCLTN_ISN) > 0 THEN
                v_ok := 'Y';
            ELSE
                v_error := FORMS_APX.ARABIC_MESSAGE(18, 295);
            END IF;
        ELSIF P_OPRTN_MODE = 6 THEN
            IF v_count > 0 AND v_last = 2 AND v_status = 1 THEN
                v_ok := 'Y';
            ELSE
                v_error := FORMS_APX.ARABIC_MESSAGE(18, 346);
            END IF;
        ELSIF P_OPRTN_MODE = 9 THEN
            -- cancel the choice: the block is query only; the function CANCEL_CNTNR_XRAY does the work
            IF NOT ((v_count > 0 AND v_last IN (0, 5) AND v_status = 1) OR v_before > 0) THEN
                v_error := c_msg_no_cancel;
            END IF;
        ELSE
            v_error := FORMS_APX.ARABIC_MESSAGE(18, 347);
        END IF;
        FORMS_APX.ADD_MESSAGE(P_MESSAGE, v_error);
        P_INSPECTION_ALLOWED := v_ok;
        P_RESULT_ENTERABLE := CASE WHEN v_ok = 'Y' AND P_OPRTN_MODE IN (3, 4, 5, 6, 7) THEN 'Y' ELSE 'N' END;
        IF FORMS_APX.CUSTOMS_SETTING_NUMBER('PENDING_RSLT_SETTING', 21) = 1 AND P_OPRTN_MODE = 3 AND v_vc.mfst_type = 1 THEN
            P_INSPCT_RESULT_CD := NULL;
        END IF;
    END VC_INSPCTS_WHEN_CREATE_RECORD;

    FUNCTION INSPCT_RESULT_CD_VALIDATION (P_OPRTN_MODE       IN NUMBER,
                                          P_INSPCT_RESULT_CD IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        -- P_INSPCT_RESULT_CD is the LOV value (text): compared as text
        IF (P_OPRTN_MODE IN (1, 2) AND TRIM(P_INSPCT_RESULT_CD) <> '0')
           OR (P_OPRTN_MODE IN (3, 4, 7) AND TRIM(P_INSPCT_RESULT_CD) NOT IN ('1', '2', '3', '4'))
           OR (P_OPRTN_MODE IN (5, 6) AND TRIM(P_INSPCT_RESULT_CD) NOT IN ('1', '3', '4', '5'))
           OR (P_OPRTN_MODE = 8 AND TRIM(P_INSPCT_RESULT_CD) <> '6') THEN
            RETURN c_msg_result_error;
        END IF;
        RETURN NULL;
    END INSPCT_RESULT_CD_VALIDATION;

    FUNCTION PENDING_RESULT_MESSAGE (P_PAGE_PK    IN VARCHAR2,
                                     P_OPRTN_MODE IN NUMBER)
       RETURN VARCHAR2
    IS
        v_vc vssl_cntnrs%ROWTYPE := cntnr_row(P_PAGE_PK);
    BEGIN
        IF v_vc.cntnr_seq IS NULL THEN
            RETURN NULL;
        END IF;
        RETURN pending_text(pending_code(v_vc, P_OPRTN_MODE));
    END PENDING_RESULT_MESSAGE;

    FUNCTION CONFIRM_DIFFERENT_TEXT (P_PAGE_PK          IN VARCHAR2,
                                     P_OPRTN_MODE       IN NUMBER,
                                     P_INSPCT_RESULT_CD IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_vc     vssl_cntnrs%ROWTYPE := cntnr_row(P_PAGE_PK);
        v_result NUMBER;
    BEGIN
        IF P_OPRTN_MODE = 7 AND confirm_user_exists = 'Y' AND v_vc.cntnr_seq IS NOT NULL THEN
            BEGIN
                SELECT ci.inspct_result_cd INTO v_result FROM vssl_cntnr_inspcts ci
                 WHERE ci.port_cd = v_vc.port_cd AND ci.mfst_type = v_vc.mfst_type AND ci.mfst_nbr = v_vc.mfst_nbr
                   AND ci.mfst_dt = v_vc.mfst_dt AND ci.cntnr_seq = v_vc.cntnr_seq AND ci.inspct_actn_cd = 1;
            EXCEPTION
                WHEN OTHERS THEN
                    v_result := -1;
            END;
            IF TO_CHAR(v_result) <> TRIM(P_INSPCT_RESULT_CD) THEN
                RETURN c_msg_different;
            END IF;
        END IF;
        RETURN NULL;
    END CONFIRM_DIFFERENT_TEXT;

    PROCEDURE VC_INSPCTS_PRE_INSERT (P_PAGE_PK            IN     VARCHAR2,
                                     P_SEARCH_CNTNR       IN     VARCHAR2,
                                     P_OPRTN_MODE         IN     NUMBER,
                                     P_WORK_MODE          IN     NUMBER,
                                     P_DCLTN_MODE         IN     NUMBER,
                                     P_PORT_CD            IN     NUMBER,
                                     P_DCLTN_ISN          IN     NUMBER,
                                     P_SDO_DCLTN_ISN      IN     NUMBER,
                                     P_INSPCT_ACTN_SEQ    IN OUT NUMBER,
                                     P_INSPCT_ACTN_CD     IN     VARCHAR2,
                                     P_INSPCT_RESULT_CD   IN     VARCHAR2,
                                     P_REINSPCT_RSNS      IN OUT VARCHAR2,
                                     P_INSPCT_RMRKS       IN     VARCHAR2,
                                     P_CONFIRM_DIFFERENT  IN     VARCHAR2,
                                     P_XRAY_SCAN_ID       IN OUT VARCHAR2,
                                     P_AUTO_SELECT_FLAG      OUT VARCHAR2,
                                     P_INSPCT_DCLTN_ISN      OUT NUMBER,
                                     P_CURR_PORT_CD       IN     NUMBER,
                                     SSO_APP_USER         IN     VARCHAR2,
                                     P_GLOBAL_V_WS_ID     IN     VARCHAR2,
                                     P_MESSAGE               OUT VARCHAR2)
    IS
        v_vc      vssl_cntnrs%ROWTYPE := open_cntnr(P_PAGE_PK);
        v_pending NUMBER := pending_code(v_vc, P_OPRTN_MODE);
        v_count   NUMBER;
        v_isn     NUMBER;
        v_port    NUMBER;
        v_dt      DATE;
    BEGIN
        P_MESSAGE := NULL;
        P_AUTO_SELECT_FLAG := NULL;
        P_INSPCT_DCLTN_ISN := NULL;
        -- the pending results of the second-level analyst (modes 3 / 4)
        IF v_pending IN (0, 1, 2) OR (v_pending = 3 AND P_OPRTN_MODE = 3) THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(pending_text(v_pending));
        END IF;
        -- governance (XRAY_PENDING_PKG.XRAY_SUSP) of modes 4 / 5; Forms ignores every error of this check
        IF P_OPRTN_MODE IN (4, 5) AND v_vc.mfst_type = 1 THEN
            BEGIN
                v_count := xray_pending_pkg.xray_susp(v_vc.port_cd, P_SDO_DCLTN_ISN, P_SEARCH_CNTNR);
            EXCEPTION
                WHEN OTHERS THEN
                    v_count := 0;
            END;
            IF v_count > 0 THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_governance);
            END IF;
        END IF;
        IF (P_OPRTN_MODE = 1 AND FORMS_APX.CUSTOMS_SETTING_NUMBER('PENDING_RSLT_SETTING', 21) = 1 AND v_vc.mfst_type = 1)
           OR (P_OPRTN_MODE = 4 AND FORMS_APX.CUSTOMS_SETTING_NUMBER('PENDING_RSLT_SPRVISR', 21) = 1 AND v_vc.mfst_type = 1) THEN
            SELECT COUNT(*) INTO v_count FROM xray_pending_results xp
             WHERE xp.port_cd = v_vc.port_cd AND xp.mfst_type = v_vc.mfst_type AND xp.mfst_nbr = v_vc.mfst_nbr
               AND xp.mfst_dt = v_vc.mfst_dt AND xp.cntnr_seq = v_vc.cntnr_seq AND xp.request_type IN (1, 2)
               AND xp.action_status IS NULL;
            IF v_count >= 1 THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_pending_open);
            END IF;
        END IF;
        IF v_vc.mfst_type = 1 THEN
            -- an X-ray entry of a container without a declaration is an automatic selection (outside port 34)
            BEGIN
                SELECT x.dlvry_port_cd INTO v_port
                  FROM (SELECT vb.dlvry_port_cd FROM vssl_bl_items vbi, vssl_bls vb
                         WHERE vbi.port_cd = v_vc.port_cd AND vbi.mfst_type = v_vc.mfst_type
                           AND vbi.mfst_nbr = v_vc.mfst_nbr AND vbi.mfst_dt = v_vc.mfst_dt
                           AND vbi.cntnr_seq = v_vc.cntnr_seq AND vb.port_cd = vbi.port_cd
                           AND vb.mfst_type = vbi.mfst_type AND vb.mfst_nbr = vbi.mfst_nbr
                           AND vb.mfst_dt = vbi.mfst_dt AND vb.bl_seq = vbi.bl_seq
                         ORDER BY vbi.bl_seq, vbi.item_seq) x
                 WHERE ROWNUM = 1;
            EXCEPTION
                WHEN NO_DATA_FOUND THEN
                    v_port := NULL;
            END;
            IF v_port <> 34 AND P_SDO_DCLTN_ISN IS NULL AND TRIM(P_INSPCT_ACTN_CD) = '1' AND TRIM(P_INSPCT_RESULT_CD) IN ('1', '2') THEN
                P_AUTO_SELECT_FLAG := '4';
            END IF;
            IF agt.cntnr_has_remain(v_vc.port_cd, v_vc.mfst_type, v_vc.mfst_nbr, v_vc.mfst_dt, v_vc.cntnr_seq) = 0 THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_cleared);
            END IF;
            dcltn_from_cntnr_mark(v_vc.port_cd, P_SEARCH_CNTNR, v_isn);
            IF must_pay_first(P_SEARCH_CNTNR, v_isn, P_CURR_PORT_CD) = 1 THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_pay_first);
            END IF;
        END IF;
        -- PU CHK_CONFRM_B4_INSRT: the second confirm of the button
        IF CONFIRM_DIFFERENT_TEXT(P_PAGE_PK, P_OPRTN_MODE, P_INSPCT_RESULT_CD) IS NOT NULL
           AND NVL(P_CONFIRM_DIFFERENT, 'N') <> 'Y' THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_different);
        END IF;
        FORMS_APX.ADD_ACTIVITY(c_activity_object, c_subject_cntnr, CASE P_OPRTN_MODE WHEN 1 THEN 7 WHEN 2 THEN 8 WHEN 3 THEN 9 WHEN 4 THEN 10 WHEN 5 THEN 11
                                       WHEN 6 THEN 12 WHEN 7 THEN 12 WHEN 8 THEN 24 END,
                     cntnr_key(v_vc), P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
        IF TRIM(P_INSPCT_RESULT_CD) = '4' AND NVL(TRIM(P_REINSPCT_RSNS), '0') = '0' THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_reinspect);
        ELSIF TRIM(P_INSPCT_RESULT_CD) <> '4' AND NVL(TRIM(P_REINSPCT_RSNS), '0') <> '0' THEN
            P_REINSPCT_RSNS := NULL;
        END IF;
        -- the confirm 18-363 is the confirm dialog of the button SAVE_INSPECTION
        IF P_WORK_MODE = 1 AND P_OPRTN_MODE IN (3, 7)
           AND check_deleted_cntnr(P_XRAY_SCAN_ID, work_station(P_GLOBAL_V_WS_ID, P_OPRTN_MODE)) = 1 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_deleted_xray);
        END IF;
        -- INSPCT_ACTN_SEQ is not entered (CGSO$CHAR_ARB_DO): the next sequence of the container, as WHEN-CREATE-RECORD
        -- (review 13-12-2026: a typed value is ignored)
        SELECT NVL(MAX(ci.inspct_actn_seq) + 1, 1) INTO VC_INSPCTS_PRE_INSERT.P_INSPCT_ACTN_SEQ FROM vssl_cntnr_inspcts ci
         WHERE ci.port_cd = v_vc.port_cd AND ci.mfst_type = v_vc.mfst_type AND ci.mfst_nbr = v_vc.mfst_nbr
           AND ci.mfst_dt = v_vc.mfst_dt AND ci.cntnr_seq = v_vc.cntnr_seq;
        SELECT COUNT(*) INTO v_count FROM vssl_cntnr_inspcts ci
         WHERE ci.port_cd = v_vc.port_cd AND ci.mfst_type = v_vc.mfst_type AND ci.mfst_nbr = v_vc.mfst_nbr
           AND ci.mfst_dt = v_vc.mfst_dt AND ci.cntnr_seq = v_vc.cntnr_seq
           AND ci.inspct_actn_seq = VC_INSPCTS_PRE_INSERT.P_INSPCT_ACTN_SEQ;
        IF v_count > 0 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_duplicate_seq);
        END IF;
        -- the declaration of a manual inspection (modes 5 / 6, action 2)
        IF P_OPRTN_MODE IN (5, 6) AND TRIM(P_INSPCT_ACTN_CD) = '2' AND v_vc.mfst_type = 1 THEN
            IF P_DCLTN_ISN IS NULL THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_dcltn_screen);
            END IF;
            v_dt := declaration_date(P_PORT_CD, P_DCLTN_ISN);
            IF v_dt >= local_inspection_date THEN
                P_INSPCT_DCLTN_ISN := P_DCLTN_ISN;
            END IF;
        END IF;
        xray_services(v_vc, P_SEARCH_CNTNR, P_OPRTN_MODE, P_INSPCT_RESULT_CD, P_INSPCT_RMRKS, P_GLOBAL_V_WS_ID,
                      P_XRAY_SCAN_ID, P_MESSAGE);
    END VC_INSPCTS_PRE_INSERT;

    PROCEDURE VC_INSPCTS_INSERT (P_PAGE_PK            IN     VARCHAR2,
                                 P_INSPCT_ACTN_SEQ    IN     NUMBER,
                                 P_INSPCT_ACTN_CD     IN     VARCHAR2,
                                 P_INSPCT_RESULT_CD   IN     VARCHAR2,
                                 P_REINSPCT_RSNS      IN     VARCHAR2,
                                 P_INSPCT_RMRKS       IN     VARCHAR2,
                                 P_INSPCT_STA_CD      IN     NUMBER,
                                 P_XRAY_SCAN_ID       IN     VARCHAR2,
                                 P_AUTO_SELECT_FLAG   IN     VARCHAR2,
                                 P_INSPCT_DCLTN_ISN   IN     NUMBER,
                                 P_CURR_PORT_CD       IN     NUMBER,
                                 SSO_APP_USER         IN     VARCHAR2,
                                 P_OPRTN_MODE         IN     NUMBER,
                                 P_DCLTN_MODE         IN     NUMBER,
                                 P_SDO_DCLTN_ISN      IN     VARCHAR2,
                                 P_PRINT_URL             OUT VARCHAR2,
                                 P_MESSAGE            IN OUT VARCHAR2)
    IS
        v_vc      vssl_cntnrs%ROWTYPE := open_cntnr(P_PAGE_PK);
        v_print   BOOLEAN := FALSE;
        v_result1 NUMBER;
        v_result3 NUMBER;
    BEGIN
        INSERT INTO vssl_cntnr_inspcts (port_cd, mfst_type, mfst_nbr, mfst_dt, cntnr_seq, inspct_actn_seq,
                                        inspct_actn_date, inspct_actn_time, inspct_actn_cd, inspct_result_cd,
                                        reinspct_rsns, intrnl_inspct_remarks, inspct_sta_cd, user_id, xray_scan_id,
                                        user_port_cd, auto_select_flag, dcltn_isn)
        VALUES (v_vc.port_cd, v_vc.mfst_type, v_vc.mfst_nbr, v_vc.mfst_dt, v_vc.cntnr_seq,
                VC_INSPCTS_INSERT.P_INSPCT_ACTN_SEQ, FORMS_APX.CUR_HIJ_DATE, SYSDATE,
                VC_INSPCTS_INSERT.P_INSPCT_ACTN_CD, VC_INSPCTS_INSERT.P_INSPCT_RESULT_CD,
                VC_INSPCTS_INSERT.P_REINSPCT_RSNS, VC_INSPCTS_INSERT.P_INSPCT_RMRKS,
                VC_INSPCTS_INSERT.P_INSPCT_STA_CD, VC_INSPCTS_INSERT.SSO_APP_USER, VC_INSPCTS_INSERT.P_XRAY_SCAN_ID,
                VC_INSPCTS_INSERT.P_CURR_PORT_CD, VC_INSPCTS_INSERT.P_AUTO_SELECT_FLAG,
                VC_INSPCTS_INSERT.P_INSPCT_DCLTN_ISN);
        FORMS_APX.ADD_MESSAGE(P_MESSAGE, c_msg_saved);
        -- FORM.POST-DATABASE-COMMIT: report SPSS8956 (F_PRINT) -> P_PRINT_URL, opened by the page after the redirect.
        -- PREPARATION_PRINT_DCLTN (declaration print, PRN_DC_AFTR_XRAY) is not converted (spec D5).
        P_PRINT_URL := NULL;
        IF P_CURR_PORT_CD <> 75 THEN
            IF P_OPRTN_MODE = 3 AND confirm_user_exists = 'N' THEN
                v_print := TRUE;
            ELSIF P_OPRTN_MODE = 7 AND confirm_user_exists = 'Y' THEN
                BEGIN
                    SELECT vi.inspct_result_cd INTO v_result1 FROM vssl_cntnr_inspcts vi
                     WHERE vi.port_cd = v_vc.port_cd AND vi.mfst_type = v_vc.mfst_type AND vi.mfst_nbr = v_vc.mfst_nbr
                       AND vi.mfst_dt = v_vc.mfst_dt AND vi.cntnr_seq = v_vc.cntnr_seq AND vi.inspct_actn_cd = 1;
                EXCEPTION WHEN OTHERS THEN v_result1 := -1;
                END;
                BEGIN
                    SELECT vi.inspct_result_cd INTO v_result3 FROM vssl_cntnr_inspcts vi
                     WHERE vi.port_cd = v_vc.port_cd AND vi.mfst_type = v_vc.mfst_type AND vi.mfst_nbr = v_vc.mfst_nbr
                       AND vi.mfst_dt = v_vc.mfst_dt AND vi.cntnr_seq = v_vc.cntnr_seq AND vi.inspct_actn_cd = 3;
                EXCEPTION WHEN OTHERS THEN v_result3 := -2;
                END;
                v_print := (v_result1 = v_result3);
            END IF;
            IF v_print AND (NVL(xray_flag('XRAY_PRINT_SUSP_ONLY', 'N'), 'N') <> 'Y'
                            OR VC_INSPCTS_INSERT.P_INSPCT_RESULT_CD NOT IN ('0', '1')) THEN
                P_PRINT_URL := inspection_result_link(v_vc, VC_INSPCTS_INSERT.P_SDO_DCLTN_ISN, P_CURR_PORT_CD,
                                                      P_DCLTN_MODE, c_print_after_save);
            END IF;
        END IF;
    END VC_INSPCTS_INSERT;

    -- =========================================================================
    -- FUNCTIONS
    -- =========================================================================
    FUNCTION ADJ_FUNS (P_PAGE_PK          IN VARCHAR2,
                       P_MODULE_ID        IN NUMBER,
                       P_RESULT_ENTERABLE IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        -- f345 Page Functions list: apex_string.split(P7501_ADJ_FUNS, ',') - allowed_functions keeps ':A:B:'
        RETURN TRIM(BOTH ',' FROM REPLACE(allowed_functions(cntnr_row(P_PAGE_PK), P_MODULE_ID, P_RESULT_ENTERABLE),
                                          ':', ','));
    END ADJ_FUNS;

    PROCEDURE CHECK_FUNCTION (FUNCTION_CODE      IN     VARCHAR2,
                              P_PAGE_PK          IN     VARCHAR2,
                              P_MODULE_ID        IN     NUMBER,
                              P_RESULT_ENTERABLE IN     VARCHAR2,
                              P_CONFIRM_TEXT        OUT VARCHAR2)
    IS
        v_code VARCHAR2(50) := UPPER(TRIM(FUNCTION_CODE));
        v_vc   vssl_cntnrs%ROWTYPE := cntnr_row(P_PAGE_PK);
    BEGIN
        IF INSTR(allowed_functions(v_vc, P_MODULE_ID, P_RESULT_ENTERABLE), ':' || v_code || ':') = 0 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_fun_disabled);
        END IF;
        IF v_code IN ('CANCEL_ENTRY', 'ADD_INTL_RSLT', 'ADD_INTL_RSLT_S', 'ADD_INTL_RSLT_EXP', 'INBOUND_REQ', 'INBOUND_SEA', 'PRINT_INSPCT_RESULT',
                      'DSP_CNTNR_XRAY_IMG', 'CD01_DEL_CNTNR_IMG', 'DSP_DEC_CNTNRS_LOV')
           AND v_vc.cntnr_seq IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_record);
        END IF;
        P_CONFIRM_TEXT := NULL;                         -- Forms EXEC_FUNS asks no confirmation
    END CHECK_FUNCTION;

    PROCEDURE CALL_FUNCTION (FUNCTION_CODE      IN     VARCHAR2,
                             P_PAGE_PK          IN     VARCHAR2,
                             P_MODULE_ID        IN     NUMBER,
                             P_RESULT_ENTERABLE IN     VARCHAR2,
                             P_SDO_DCLTN_ISN    IN     VARCHAR2,
                             P_CALL_URL            OUT VARCHAR2,
                             P_CALL_TARGET         OUT VARCHAR2,
                             P_OPRTN_MODE       IN     NUMBER DEFAULT NULL,
                             P_DCLTN_MODE       IN     NUMBER DEFAULT NULL,
                             P_CURR_PORT_CD     IN     NUMBER DEFAULT NULL,
                             P_WORK_MODE        IN     NUMBER DEFAULT NULL,
                             P_SEARCH_CNTNR     IN     VARCHAR2 DEFAULT NULL)
    IS
        v_code    VARCHAR2(50) := UPPER(TRIM(FUNCTION_CODE));
        v_confirm VARCHAR2(4000);
    BEGIN
        CHECK_FUNCTION(v_code, P_PAGE_PK, P_MODULE_ID, P_RESULT_ENTERABLE, v_confirm);
        P_CALL_URL := NULL;
        IF v_code = 'DSP_CNTNR_DATA_CMPLT' THEN          -- PU DISP_COMPLETE_CNTNRS_SCREEN: LOV form LOV_CNTNR_DATA_CMPLT
            P_CALL_TARGET := 'SHOW:CNTNR_LISTS:P7501_SEARCH_CMPLT_CNTNR';
            RETURN;
        ELSIF v_code = 'DSP_CNTNR_DATA_CMPLT_TRNST' THEN -- PU DISP_CMPLT_CNTNRS_TRNST: LOV form LOV_CNTNR_TRNST_DATA
            P_CALL_TARGET := 'SHOW:CNTNR_LISTS:P7501_SEARCH_TRNST_CNTNR';
            RETURN;
        ELSIF v_code = 'DSP_CNTNR_DATA_CMPLT_BZMS' THEN  -- 013 PU DISP_CMPLT_CNTNRS_BZMS: LOV form LOV_CNTNR_BZMS_DATA
            P_CALL_TARGET := 'SHOW:CNTNR_LISTS:P7501_SEARCH_BZMS_CNTNR';
            RETURN;
        ELSIF v_code = 'CD01_DEL_CNTNR_IMG' THEN         -- PU SHOW_LOV_XRAY_CNTNR_IMG_HANG: dialog 750102
            P_CALL_URL := APEX_PAGE.GET_URL(p_page => 750102, p_clear_cache => '750102',
                                            p_triggering_element => 'apex.jQuery(document)');
            P_CALL_TARGET := 'URL';
            RETURN;
        END IF;
        IF v_code = 'DSP_DEC_CNTNRS_LOV' THEN          -- PU CALL_LOV_INSPCT_DEC_CNT: dialog 750103 (P_DCLTN_ISN of DCLTN_ITEMS)
            P_CALL_URL := APEX_PAGE.GET_URL(p_page => 750103, p_clear_cache => '750103',
                                            p_items => 'P750103_P_DCLTN_ISN', p_values => CALL_FUNCTION.P_SDO_DCLTN_ISN,
                                            p_triggering_element => 'apex.jQuery(document)');
            P_CALL_TARGET := 'URL';
            RETURN;
        END IF;
        IF v_code IN ('ADD_INTL_RSLT', 'ADD_INTL_RSLT_S', 'ADD_INTL_RSLT_EXP') THEN
            -- EXEC_FUNS: :GLOBAL.CAN_ADD_RSLT_JOB + CHK_PENDING_RSLT(_SPRVSR); 0 = PU CALL_PENDING_RSLTS_LOV -> dialog 750104
            DECLARE
                v_vc  vssl_cntnrs%ROWTYPE := open_cntnr(P_PAGE_PK);
                v_ret NUMBER;
            BEGIN
                IF P_RESULT_ENTERABLE <> 'Y' THEN
                    FORMS_APX.DISPLAY_ARABIC_ERROR(18, 75);
                END IF;
                v_ret := CASE WHEN v_code = 'ADD_INTL_RSLT_S' THEN chk_pending_rslt_sprvsr(v_vc) ELSE chk_pending_rslt(v_vc) END;
                IF v_ret IN (1, 2) OR (v_ret = 3 AND v_code IN ('ADD_INTL_RSLT', 'ADD_INTL_RSLT_EXP')) THEN
                    FORMS_APX.FORM_TRIGGER_FAILURE(pending_text(v_ret));
                END IF;
                P_CALL_URL := APEX_PAGE.GET_URL(p_page => 750104, p_clear_cache => '750104',
                                                p_items => 'P750104_P_PAGE_PK,P750104_P_OPRTN_MODE,P750104_P_WORK_MODE',
                                                p_values => P_PAGE_PK || ',' || CALL_FUNCTION.P_OPRTN_MODE || ','
                                                            || CALL_FUNCTION.P_WORK_MODE,
                                                p_triggering_element => 'apex.jQuery(document)');
                P_CALL_TARGET := 'URL';
                RETURN;
            END;
        END IF;
        IF v_code = 'PRINT_INSPCT_RESULT' THEN        -- EXEC_FUNS: TMPLT_MOD_CALL report SPSS8956 (modes 3 / 4 / 7)
            IF NVL(CALL_FUNCTION.P_OPRTN_MODE, 0) NOT IN (3, 4, 7) THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_fun_disabled);
            END IF;
            P_CALL_URL := inspection_result_link(open_cntnr(P_PAGE_PK), CALL_FUNCTION.P_SDO_DCLTN_ISN,
                                                 CALL_FUNCTION.P_CURR_PORT_CD, CALL_FUNCTION.P_DCLTN_MODE, c_print_function);
            P_CALL_TARGET := '_blank';
            RETURN;
        END IF;
        IF v_code = 'DSP_CNTNR_XRAY_IMG' THEN       -- EXEC_FUNS: TMPLT_MOD_CALL SPSS7505 (module 5855) with the VC keys
            DECLARE
                v_vc vssl_cntnrs%ROWTYPE := cntnr_row(P_PAGE_PK);
            BEGIN
                P_CALL_URL := APEX_PAGE.GET_URL(
                    p_page => 7505, p_request => 'CALLER_PARAMETERS', p_clear_cache => '7505',
                    p_items => 'P7505_MODULE_ID,P7505_P_MFST_PORT_CD,P7505_P_MFST_TYPE,P7505_P_MFST_NBR,'
                               || 'P7505_P_MFST_DT,P7505_P_CNTNR_SEQ',   -- P_CNTNR_MRK: no item on page 7505
                    p_values => '5855,' || v_vc.port_cd || ',' || v_vc.mfst_type || ',' || v_vc.mfst_nbr || ','
                                || FORMS_APX.HIJRI_TEXT(v_vc.mfst_dt) || ',' || v_vc.cntnr_seq);
                P_CALL_TARGET := 'URL';
                RETURN;
            END;
        END IF;
        IF v_code = 'SHOW_OCR' THEN                 -- PU UPDATE_CNTNR_MRK: called form ocr_SPSS01 -> dialog 750105
            IF NVL(FORMS_APX.CUSTOMS_SETTING_NUMBER('NEW_OCR_IMG', 14), 0) = 1 AND TRIM(CALL_FUNCTION.P_SEARCH_CNTNR) IS NOT NULL THEN
                DECLARE
                    v_image_isn ocr_cntnr_images.ocr_cntnr_image_isn%TYPE;
                BEGIN
                    SELECT oci.ocr_cntnr_image_isn
                      INTO v_image_isn
                      FROM ocr_cntnr_images oci
                     WHERE oci.xray_scan_id IS NULL
                       AND (oci.cntnr_mrk = CALL_FUNCTION.P_SEARCH_CNTNR OR oci.manual_cntnr_mrk = CALL_FUNCTION.P_SEARCH_CNTNR)
                       AND TRUNC(oci.entry_date_time) = TRUNC(SYSDATE)
                       AND ROWNUM = 1;
                    P_CALL_URL := TO_CHAR(v_image_isn);
                EXCEPTION
                    WHEN NO_DATA_FOUND THEN
                        P_CALL_URL := NULL;
                END;
                P_CALL_URL := APEX_PAGE.GET_URL(p_page => 750105, p_clear_cache => '750105',
                                                p_items => 'P750105_P_MANUAL_CNTNR_MRK,P750105_P_OCR_CNTNR_IMAGE_ISN',
                                                p_values => TRIM(CALL_FUNCTION.P_SEARCH_CNTNR) || ',' || P_CALL_URL,
                                                p_triggering_element => 'apex.jQuery(document)');
                P_CALL_TARGET := 'URL';
            ELSE
                P_CALL_TARGET := 'NONE';             -- Forms: nothing happens
            END IF;
            RETURN;
        END IF;
        IF v_code = 'INBOUND_SEA' THEN              -- 013 EXEC_FUNS CR-8838 BZMS: the entry ticket of the BL first
            inbound_sea_check(open_cntnr(P_PAGE_PK));
        END IF;
        IF v_code IN ('INBOUND_REQ', 'INBOUND_SEA', 'MOD_CALL_BACK') THEN
            -- the called forms / reports of TMPLT_MOD_CALL (spec D4)
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_not_converted);
        END IF;
        P_CALL_TARGET := 'SUBMIT';
    END CALL_FUNCTION;

    PROCEDURE EXEC_FUNS (FUNCTION_CODE      IN     VARCHAR2,
                         P_PAGE_PK          IN     VARCHAR2,
                         P_MODULE_ID        IN     NUMBER,
                         P_RESULT_ENTERABLE IN     VARCHAR2,
                         P_WORK_MODE        IN OUT NUMBER,
                         P_CLEAR_CONTAINER     OUT VARCHAR2,
                         P_CURR_PORT_CD     IN     NUMBER,
                         SSO_APP_USER       IN     VARCHAR2,
                         P_GLOBAL_V_WS_ID   IN     VARCHAR2,
                         P_MESSAGE             OUT VARCHAR2)
    IS
        v_code          VARCHAR2(50) := UPPER(TRIM(FUNCTION_CODE));
        v_confirm       VARCHAR2(4000);
        v_vc            vssl_cntnrs%ROWTYPE := cntnr_row(P_PAGE_PK);
        v_ret           NUMBER;
        v_flag          NUMBER;
        v_delete_flag   NUMBER;
        v_has_xrslt     NUMBER;
        v_has_mnul_slct NUMBER;
        v_has_mnul_rslt NUMBER;
        v_type          NUMBER;
    BEGIN
        CHECK_FUNCTION(v_code, P_PAGE_PK, P_MODULE_ID, P_RESULT_ENTERABLE, v_confirm);
        P_CLEAR_CONTAINER := 'N';
        P_MESSAGE := NULL;
        IF v_code = 'SWITCH_AUTO' THEN
            P_WORK_MODE := 1;                           -- SWITCH_WORK_MODE: SEARCH_CNTNR locked
            P_MESSAGE := c_msg_auto_mode;
        ELSIF v_code = 'SWITCH_MANUAL' THEN
            P_WORK_MODE := 2;
            P_MESSAGE := c_msg_manual_mode;
        ELSIF v_code = 'CANCEL_ENTRY' THEN             -- Forms branch CANCEL_CNTNR_XRAY (menu code CANCEL_ENTRY, 012)
            check_can_cancel_xray(v_vc, v_flag, v_delete_flag, v_has_xrslt, v_has_mnul_slct, v_has_mnul_rslt);
            IF v_flag = 1 THEN
                IF v_has_xrslt = 1 THEN
                    FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_has_xresult);          -- TERMINATE_FUN
                ELSIF v_has_mnul_rslt = 1 OR v_has_mnul_slct = 1 THEN
                    IF v_has_mnul_rslt = 1 THEN
                        v_type := 20;
                        FORMS_APX.ADD_MESSAGE(P_MESSAGE, c_msg_manual_result);
                    ELSE
                        v_type := 17;
                        FORMS_APX.ADD_MESSAGE(P_MESSAGE, c_msg_manual_select);
                    END IF;
                    UPDATE vssl_cntnr_inspcts ci SET ci.inspct_sta_cd = 2
                     WHERE ci.port_cd = v_vc.port_cd AND ci.mfst_type = v_vc.mfst_type AND ci.mfst_nbr = v_vc.mfst_nbr
                       AND ci.mfst_dt = v_vc.mfst_dt AND ci.cntnr_seq = v_vc.cntnr_seq AND ci.inspct_actn_cd = 5;
                    FORMS_APX.ADD_ACTIVITY(c_activity_object, c_subject_cntnr, v_type, cntnr_key(v_vc), P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
                    FORMS_APX.ADD_MESSAGE(P_MESSAGE, c_msg_cancel_done);
                ELSIF v_delete_flag = 0 THEN
                    DELETE vssl_cntnr_inspcts ci
                     WHERE ci.port_cd = v_vc.port_cd AND ci.mfst_type = v_vc.mfst_type AND ci.mfst_nbr = v_vc.mfst_nbr
                       AND ci.mfst_dt = v_vc.mfst_dt AND ci.cntnr_seq = v_vc.cntnr_seq;
                    FORMS_APX.ADD_ACTIVITY(c_activity_object, c_subject_cntnr, 8, cntnr_key(v_vc), P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
                    FORMS_APX.ADD_MESSAGE(P_MESSAGE, c_msg_deleted);
                    P_CLEAR_CONTAINER := 'Y';           -- clear_form; GO_ITEM SEARCH_CNTNR
                END IF;
            END IF;
        ELSIF v_code IN ('ADD_INTL_RSLT', 'ADD_INTL_RSLT_S', 'ADD_INTL_RSLT_EXP') THEN
            -- :GLOBAL.CAN_ADD_RSLT_JOB = the result is enterable (WHEN-NEW-RECORD-INSTANCE)
            IF P_RESULT_ENTERABLE <> 'Y' THEN
                FORMS_APX.DISPLAY_ARABIC_ERROR(18, 75);
            END IF;
            v_ret := CASE WHEN v_code = 'ADD_INTL_RSLT_S' THEN chk_pending_rslt_sprvsr(v_vc) ELSE chk_pending_rslt(v_vc) END;
            IF v_ret IN (1, 2) OR (v_ret = 3 AND v_code IN ('ADD_INTL_RSLT', 'ADD_INTL_RSLT_EXP')) THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(pending_text(v_ret));
            END IF;                                     -- 0: CALL_FUNCTION opened dialog 750104 (LOV_PENDING_RSLTS)
        ELSE
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_unknown_fun);
        END IF;
    END EXEC_FUNS;


    -- =========================================================================
    -- LOV FORM LOV_PENDING_RSLTS (dialog 750104; version 010)
    -- Opened by CALL_FUNCTION ADD_INTL_RSLT / ADD_INTL_RSLT_S (PU CALL_PENDING_RSLTS_LOV, P_PORT_TYPE = 1): only the
    -- sea branches (P_PORT_TYPE = 1) of the called form are converted; land (3) / air (4) are never reached (spec D18).
    -- =========================================================================

    FUNCTION pending_parameters (p_page_pk IN VARCHAR2) RETURN t_pending_parameters
    IS
        v_par t_pending_parameters;
    BEGIN
        v_par.vc := open_cntnr(p_page_pk);
        SELECT MAX(ci.inspct_actn_seq) INTO v_par.inspct_seq FROM vssl_cntnr_inspcts ci
         WHERE ci.port_cd = v_par.vc.port_cd AND ci.mfst_type = v_par.vc.mfst_type AND ci.mfst_nbr = v_par.vc.mfst_nbr
           AND ci.mfst_dt = v_par.vc.mfst_dt AND ci.cntnr_seq = v_par.vc.cntnr_seq;
        SELECT MAX(ci.xray_scan_id) INTO v_par.xray_scan_id FROM vssl_cntnr_inspcts ci
         WHERE ci.port_cd = v_par.vc.port_cd AND ci.mfst_type = v_par.vc.mfst_type AND ci.mfst_nbr = v_par.vc.mfst_nbr
           AND ci.mfst_dt = v_par.vc.mfst_dt AND ci.cntnr_seq = v_par.vc.cntnr_seq
           AND ci.inspct_actn_seq = v_par.inspct_seq;
        -- SUGGESTION: Forms takes the current record of SEA_DLVY_ITEMS / VBI; the first record (block order) is taken
        --             here, as the page opens on it (spec D19)
        BEGIN
            SELECT x.dcltn_nbr, x.dcltn_dt, x.mfst_port_cd INTO v_par.dcltn_nbr, v_par.dcltn_dt, v_par.mfst_port_cd
              FROM (SELECT d.dcltn_nbr, d.dcltn_dt, sdi.mfst_port_cd
                      FROM vssl_bl_items vbi, sea_dlvy_items sdi, sea_dlvy_orders sdo, declarations d
                     WHERE vbi.port_cd = v_par.vc.port_cd AND vbi.mfst_type = v_par.vc.mfst_type
                       AND vbi.mfst_nbr = v_par.vc.mfst_nbr AND vbi.mfst_dt = v_par.vc.mfst_dt
                       AND vbi.cntnr_seq = v_par.vc.cntnr_seq
                       AND sdi.mfst_port_cd = vbi.port_cd AND sdi.mfst_type = vbi.mfst_type AND sdi.mfst_nbr = vbi.mfst_nbr
                       AND sdi.mfst_dt = vbi.mfst_dt AND sdi.bl_seq = vbi.bl_seq AND sdi.item_seq = vbi.item_seq
                       AND sdo.port_cd = sdi.port_cd AND sdo.shpg_agnt_nbr = sdi.shpg_agnt_nbr AND sdo.do_nbr = sdi.do_nbr
                       AND sdo.do_iss_dt = sdi.do_iss_dt
                       AND d.port_cd (+) = sdo.port_cd AND d.dcltn_isn (+) = sdo.dcltn_isn
                     ORDER BY sdi.prcsd_item_seq) x
             WHERE ROWNUM = 1;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                NULL;
        END;
        IF v_par.vc.mfst_type = 2 THEN
            -- 013 (Forms 77): export = E_VSSL_BL_ITEMS.L_DCLTN_DCLTN_NBR / _DT (STATS_DCLTNS of the first BL, POST-QUERY)
            v_par.dcltn_nbr := NULL;
            v_par.dcltn_dt := NULL;
            BEGIN
                SELECT sd.stats_nbr, sd.stats_dt INTO v_par.dcltn_nbr, v_par.dcltn_dt
                  FROM (SELECT vbi.port_cd, vbi.mfst_type, vbi.mfst_nbr, vbi.mfst_dt, vbi.bl_seq
                          FROM vssl_bl_items vbi
                         WHERE vbi.port_cd = v_par.vc.port_cd AND vbi.mfst_type = v_par.vc.mfst_type
                           AND vbi.mfst_nbr = v_par.vc.mfst_nbr AND vbi.mfst_dt = v_par.vc.mfst_dt
                           AND vbi.cntnr_seq = v_par.vc.cntnr_seq AND ROWNUM = 1) bl,
                       vssl_bls vb, stats_dcltns sd
                 WHERE vb.port_cd = bl.port_cd AND vb.mfst_type = bl.mfst_type AND vb.mfst_nbr = bl.mfst_nbr
                   AND vb.mfst_dt = bl.mfst_dt AND vb.bl_seq = bl.bl_seq
                   AND sd.port_cd = bl.port_cd AND sd.stats_isn = vb.stats_dcltn_isn AND ROWNUM = 1;
            EXCEPTION
                WHEN NO_DATA_FOUND THEN
                    NULL;
            END;
        END IF;
        SELECT COUNT(*) INTO v_par.req_cnt
          FROM bound_strg_req b,
               (SELECT y.port_cd, y.mfst_type, y.mfst_nbr, y.mfst_dt, y.bl_seq
                  FROM (SELECT vbi.port_cd, vbi.mfst_type, vbi.mfst_nbr, vbi.mfst_dt, vbi.bl_seq
                          FROM vssl_bl_items vbi
                         WHERE vbi.port_cd = v_par.vc.port_cd AND vbi.mfst_type = v_par.vc.mfst_type
                           AND vbi.mfst_nbr = v_par.vc.mfst_nbr AND vbi.mfst_dt = v_par.vc.mfst_dt
                           AND vbi.cntnr_seq = v_par.vc.cntnr_seq
                         ORDER BY vbi.bl_seq, vbi.item_seq) y
                 WHERE ROWNUM = 1) bl
         WHERE b.port_cd = bl.port_cd AND b.mfst_nbr = bl.mfst_nbr AND b.mfst_dt = bl.mfst_dt
           AND b.mfst_type = bl.mfst_type AND b.bl_seq = bl.bl_seq
           AND FORMS_APX.CUSTOMS_SETTING_NUMBER('BOUND_CR_7154', 73) = 1;
        RETURN v_par;
    END pending_parameters;

    -- the declaration ISN of P_DCLTN_ISN (a number) + P_DCLTN_DT (SEND_RESULT_APPROVAL: errors ignored)
    FUNCTION pending_declaration_isn (p_par IN t_pending_parameters) RETURN NUMBER
    IS
        v_isn NUMBER;
    BEGIN
        SELECT d.dcltn_isn INTO v_isn FROM declarations d
         WHERE d.port_cd = p_par.vc.port_cd AND d.dcltn_nbr = p_par.dcltn_nbr AND d.dcltn_dt = p_par.dcltn_dt;
        RETURN v_isn;
    EXCEPTION
        WHEN OTHERS THEN
            RETURN NULL;
    END pending_declaration_isn;

    -- LOV_PENDING_RSLTS PU CHK_PENDING_RSLT(1): WRONG_ENTRY 0 = number of requests of the action, 1 = their status
    FUNCTION pending_result_state (p_par IN t_pending_parameters) RETURN NUMBER
    IS
        v_result NUMBER;
    BEGIN
        IF FORMS_APX.CUSTOMS_SETTING_NUMBER('WRONG_ENTRY', 21) = 0 THEN
            SELECT COUNT(*) INTO v_result FROM xray_pending_results xp
             WHERE xp.request_type IN (1, 2) AND xp.port_cd = p_par.vc.port_cd AND xp.mfst_type = p_par.vc.mfst_type
               AND xp.mfst_nbr = p_par.vc.mfst_nbr AND xp.mfst_dt = p_par.vc.mfst_dt
               AND xp.cntnr_seq = p_par.vc.cntnr_seq AND xp.cntnr_inspct_actn_seq = p_par.inspct_seq;
        ELSE
            BEGIN
                SELECT xp.action_status INTO v_result FROM xray_pending_results xp
                 WHERE xp.request_type IN (1, 2) AND xp.port_cd = p_par.vc.port_cd AND xp.mfst_type = p_par.vc.mfst_type
                   AND xp.mfst_nbr = p_par.vc.mfst_nbr AND xp.mfst_dt = p_par.vc.mfst_dt
                   AND xp.cntnr_seq = p_par.vc.cntnr_seq AND xp.cntnr_inspct_actn_seq = p_par.inspct_seq;
            EXCEPTION
                WHEN NO_DATA_FOUND THEN
                    v_result := 0;
            END;
        END IF;
        RETURN v_result;
    END pending_result_state;

    -- PU CHECK_DELETED_CNTNR_SEA: the image was cancelled on the neighbouring X-ray station
    FUNCTION deleted_on_station (p_ws_id2 IN VARCHAR2, p_xray_scan_id IN VARCHAR2) RETURN NUMBER
    IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_count FROM xray_cntnr_inspcts xc
         WHERE xc.cstms_ws_id = p_ws_id2 AND xc.xray_scan_id = p_xray_scan_id AND xc.rec_status_cd = 9;
        RETURN v_count;
    END deleted_on_station;

    -- PU CHK_B4_SENDING_SEA (the confirmation 18-363 is asked by the page before the submit, spec D20)
    PROCEDURE check_before_sending_sea (p_par           IN     t_pending_parameters,
                                        p_oprtn_mode    IN     NUMBER,
                                        p_work_mode     IN     NUMBER,
                                        p_result_cd     IN     VARCHAR2,
                                        p_reinspct_rsns IN OUT VARCHAR2,
                                        p_remarks       IN     VARCHAR2,
                                        p_search_cntnr  IN     VARCHAR2,
                                        p_curr_port_cd  IN     NUMBER,
                                        p_ws_id         IN     VARCHAR2,
                                        p_message       IN OUT VARCHAR2)
    IS
        v_dcltn_isn NUMBER;
        v_ws_id2    VARCHAR2(100) := work_station(p_ws_id, p_oprtn_mode);
        v_host      VARCHAR2(100);
        v_isclear   VARCHAR2(20);
        v_awsid     VARCHAR2(200);
        v_return    VARCHAR2(500);
    BEGIN
        IF p_par.vc.mfst_type = 1 THEN
            IF agt.cntnr_has_remain(p_par.vc.port_cd, p_par.vc.mfst_type, p_par.vc.mfst_nbr, p_par.vc.mfst_dt,
                                    p_par.vc.cntnr_seq) = 0 THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_cleared);
            END IF;
            dcltn_from_cntnr_mark(p_par.vc.port_cd, p_search_cntnr, v_dcltn_isn);
            IF must_pay_first(p_search_cntnr, v_dcltn_isn, p_curr_port_cd) = 1 THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_pay_first);
            END IF;
        END IF;
        IF TRIM(p_result_cd) = '4' AND NVL(TRIM(p_reinspct_rsns), '0') = '0' THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_reinspect);
        ELSIF TRIM(p_result_cd) <> '4' AND NVL(TRIM(p_reinspct_rsns), '0') <> '0' THEN
            p_reinspct_rsns := NULL;
        END IF;
        IF p_work_mode = 1 AND p_oprtn_mode IN (3, 7) AND deleted_on_station(v_ws_id2, p_par.xray_scan_id) > 0 THEN
            -- Forms also sets :GLOBAL.IS_CNTNR_DELETED := 1 (not read by SPSS7501)
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_cntnr_deleted);
        END IF;
        IF xray_flag('XRAY_MAKECASE_FLAG', 'Y') = 'Y' AND p_oprtn_mode = 3 THEN
            v_host := ws_host(v_ws_id2);
        END IF;
        IF xray_flag('XRAY_SETAWRSULT_FLAG', 'Y') = 'Y' AND confirm_user_exists = 'N' THEN
            FORMS_APX.ADD_MESSAGE(p_message, FORMS_APX.ARABIC_MESSAGE(18, 356));
            v_isclear := CASE WHEN TRIM(p_result_cd) IN ('1', '3') THEN 'TRUE' ELSE 'FALSE' END;
            SELECT xcs.xray_ws_id INTO v_awsid FROM xray_customs_stations xcs WHERE xcs.cstms_ws_id = p_ws_id;
            v_return := xrayhost.setawsresultcall(p_par.xray_scan_id, v_isclear, v_awsid, p_remarks, v_host,
                                                  setting_port_cd, ws_url(p_ws_id));
            IF v_return = 'NOSUCHCASEEXCEPTION' THEN
                FORMS_APX.DISPLAY_ARABIC_ERROR(18, 357);
            ELSIF v_return LIKE 'RMIEXCEPTION%' OR v_return LIKE 'XRAYEXCEPTION%' THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_xray_send);
            END IF;
            UPDATE xray_cntnr_inspcts xc SET xc.rec_status_cd = 3 WHERE xc.xray_scan_id = p_par.xray_scan_id;
        ELSIF xray_flag('XRAY_SETAWRSULT_FLAG', 'Y') = 'Y' AND confirm_user_exists = 'Y' THEN
            UPDATE xray_cntnr_inspcts xc SET xc.rec_status_cd = 4 WHERE xc.xray_scan_id = p_par.xray_scan_id;
        END IF;
    END check_before_sending_sea;

    -- PU CHK_B4_SENDING_SEA_SPRVISR
    PROCEDURE check_before_send_supervisor (p_par            IN t_pending_parameters,
                                               p_oprtn_mode     IN NUMBER,
                                               p_curr_port_cd   IN NUMBER,
                                               p_user           IN VARCHAR2,
                                               p_global_v_ws_id IN VARCHAR2)
    IS
    BEGIN
        IF p_oprtn_mode = 4 THEN
            UPDATE xray_cntnr_inspcts xc SET xc.rec_status_cd = 3 WHERE xc.xray_scan_id = p_par.xray_scan_id;
            FORMS_APX.ADD_ACTIVITY(c_activity_object, c_subject_cntnr, 10, cntnr_key(p_par.vc), p_curr_port_cd, p_user,
                                   p_global_v_ws_id);
            IF p_par.vc.mfst_type = 1
               AND agt.cntnr_has_remain(p_par.vc.port_cd, p_par.vc.mfst_type, p_par.vc.mfst_nbr, p_par.vc.mfst_dt,
                                        p_par.vc.cntnr_seq) = 0 THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_cleared);
            END IF;
        END IF;
    END check_before_send_supervisor;

    -- PU INSERT_AUTO_INSPCT / INSERT_AUTO_INSPCT_SPRVISR (P_PORT_TYPE 1): result 4 = an automatic X-ray action
    -- "تعاد للأشعة" when the last action is not one already
    PROCEDURE insert_auto_inspection (p_par            IN     t_pending_parameters,
                                      p_supervisor     IN     NUMBER,      -- 1 = INSERT_AUTO_INSPCT_SPRVISR
                                      p_oprtn_mode     IN     NUMBER,
                                      p_work_mode      IN     NUMBER,
                                      p_result_cd      IN     VARCHAR2,
                                      p_reinspct_rsns  IN OUT VARCHAR2,
                                      p_remarks        IN     VARCHAR2,
                                      p_intrnl_remarks IN     VARCHAR2,
                                      p_search_cntnr   IN     VARCHAR2,
                                      p_curr_port_cd   IN     NUMBER,
                                      p_user           IN     VARCHAR2,
                                      p_global_v_ws_id IN     VARCHAR2,
                                      p_message        IN OUT VARCHAR2)
    IS
        v_count        NUMBER;
        v_port_type    NUMBER := FORMS_APX.CUSTOMS_SETTING_NUMBER('PORT_TYPE', 999);
        v_user_port_cd NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_count FROM vssl_cntnr_inspcts vc
         WHERE vc.port_cd = p_par.vc.port_cd AND vc.mfst_type = p_par.vc.mfst_type AND vc.mfst_nbr = p_par.vc.mfst_nbr
           AND vc.mfst_dt = p_par.vc.mfst_dt AND vc.cntnr_seq = p_par.vc.cntnr_seq
           AND vc.inspct_actn_cd = 1 AND vc.inspct_result_cd = 4
           AND vc.inspct_actn_seq = (SELECT MAX(vc1.inspct_actn_seq) FROM vssl_cntnr_inspcts vc1
                                      WHERE vc1.port_cd = vc.port_cd AND vc1.mfst_type = vc.mfst_type
                                        AND vc1.mfst_nbr = vc.mfst_nbr AND vc1.mfst_dt = vc.mfst_dt
                                        AND vc1.cntnr_seq = vc.cntnr_seq);
        IF v_count > 0 THEN
            RETURN;
        END IF;
        IF v_port_type = 2 THEN
            v_user_port_cd := 34;
        ELSIF v_port_type = 1 THEN
            v_user_port_cd := p_par.vc.port_cd;
        END IF;
        IF p_supervisor = 1 THEN
            check_before_send_supervisor(p_par, p_oprtn_mode, p_curr_port_cd, p_user, p_global_v_ws_id);
        ELSE
            check_before_sending_sea(p_par, p_oprtn_mode, p_work_mode, p_result_cd, p_reinspct_rsns, p_remarks,
                                     p_search_cntnr, p_curr_port_cd, p_global_v_ws_id, p_message);
        END IF;
        INSERT INTO customs.vssl_cntnr_inspcts (port_cd, mfst_type, mfst_nbr, mfst_dt, cntnr_seq, inspct_actn_seq,
                                                inspct_actn_cd, inspct_result_cd, inspct_sta_cd, inspct_actn_date,
                                                inspct_actn_time, user_id, user_port_cd, inspct_rmrks, reinspct_rsns,
                                                intrnl_inspct_remarks, auto_select_flag)
        VALUES (p_par.vc.port_cd, p_par.vc.mfst_type, p_par.vc.mfst_nbr, p_par.vc.mfst_dt, p_par.vc.cntnr_seq,
                p_par.inspct_seq + 1, 1, 4, 1, FORMS_APX.CUR_HIJ_DATE, SYSDATE, p_user, v_user_port_cd, p_remarks,
                p_reinspct_rsns, p_intrnl_remarks, 4);
        FORMS_APX.ADD_MESSAGE(p_message, c_msg_result_saved);
    END insert_auto_inspection;

    -- XRAY_PENDING_RESULTS_LOG row of a sent result
    PROCEDURE pending_result_log (p_port_cd IN NUMBER, p_isn IN NUMBER, p_stage IN NUMBER, p_user_type IN NUMBER,
                                  p_user IN VARCHAR2)
    IS
    BEGIN
        INSERT INTO customs.xray_pending_results_log (port_cd, xry_pending_log_isn, xry_pndng_rslt_isn, insert_date,
                                                      stage_type, act_usr_type, action_by_user)
        VALUES (p_port_cd, xry_pending_log_seq.NEXTVAL, p_isn, SYSDATE, p_stage, p_user_type, p_user);
    END pending_result_log;

    PROCEDURE PENDING_RESULTS_PARAMETERS (P_PAGE_PK           IN     VARCHAR2,
                                          P_OPRTN_MODE        IN     NUMBER,
                                          P_RESULT_LIST          OUT VARCHAR2,
                                          P_SEND_LABEL           OUT VARCHAR2,
                                          P_REINSPECT_LOCKED     OUT VARCHAR2)
    IS
        v_par t_pending_parameters := pending_parameters(P_PAGE_PK);
    BEGIN
        P_SEND_LABEL := c_label_send_approval;
        IF v_par.dcltn_nbr IS NULL AND NVL(P_OPRTN_MODE, 0) <> 4 AND NVL(v_par.vc.strg_loc_cd, 0) = 0
           AND v_par.vc.mfst_type = 1 AND FORMS_APX.CUSTOMS_SETTING_NUMBER('RETRN_XRY_NO_DECLAR', 14) = 1
           AND NVL(v_par.req_cnt, 0) = 0 THEN
            P_SEND_LABEL := c_label_send;              -- no declaration: only "return to X-ray"
            P_RESULT_LIST := '4';
            P_REINSPECT_LOCKED := 'Y';
        ELSIF P_OPRTN_MODE = 3 THEN
            P_RESULT_LIST := '1,2,4,8';
            P_REINSPECT_LOCKED := 'N';
        ELSIF P_OPRTN_MODE = 4 THEN
            P_RESULT_LIST := '1,2,4';
            P_REINSPECT_LOCKED := 'Y';
        ELSE
            P_RESULT_LIST := '1,2,4';
            P_REINSPECT_LOCKED := 'N';
        END IF;
    END PENDING_RESULTS_PARAMETERS;

    PROCEDURE SEND_PENDING_RESULT (P_PAGE_PK               IN     VARCHAR2,
                                   P_OPRTN_MODE            IN     NUMBER,
                                   P_WORK_MODE             IN     NUMBER,
                                   P_RESULT_CD             IN     VARCHAR2,
                                   P_REINSPCT_RSNS         IN OUT VARCHAR2,
                                   P_REMARKS               IN     VARCHAR2,
                                   P_INTRNL_INSPCT_REMARKS IN     VARCHAR2,
                                   P_SEARCH_CNTNR          IN     VARCHAR2,
                                   P_CURR_PORT_CD          IN     NUMBER,
                                   SSO_APP_USER            IN     VARCHAR2,
                                   P_GLOBAL_V_WS_ID        IN     VARCHAR2,
                                   P_MESSAGE                  OUT VARCHAR2)
    IS
        v_par          t_pending_parameters := pending_parameters(P_PAGE_PK);
        v_result       VARCHAR2(10) := TRIM(P_RESULT_CD);
        v_request_type NUMBER;
        v_isn          NUMBER;
        v_dcltn_isn    NUMBER;
        v_count        NUMBER;
        v_state        NUMBER;
    BEGIN
        P_MESSAGE := NULL;
        IF v_result IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_result_required);
        END IF;
        IF v_result = '1' THEN
            v_request_type := 1;
        ELSIF v_result <> '4' THEN
            v_request_type := 2;
        END IF;
        IF P_OPRTN_MODE = 3 THEN                           -- PU SEND_RESULT_APPROVAL
            IF v_result = '4' THEN
                insert_auto_inspection(v_par, 0, P_OPRTN_MODE, P_WORK_MODE, v_result, P_REINSPCT_RSNS, P_REMARKS,
                                       P_INTRNL_INSPCT_REMARKS, P_SEARCH_CNTNR, P_CURR_PORT_CD, SSO_APP_USER,
                                       P_GLOBAL_V_WS_ID, P_MESSAGE);
                RETURN;
            END IF;
            v_state := pending_result_state(v_par);
            IF v_state = 0 THEN
                check_before_sending_sea(v_par, P_OPRTN_MODE, P_WORK_MODE, v_result, P_REINSPCT_RSNS, P_REMARKS,
                                         P_SEARCH_CNTNR, P_CURR_PORT_CD, P_GLOBAL_V_WS_ID, P_MESSAGE);
                v_dcltn_isn := pending_declaration_isn(v_par);
                BEGIN                                      -- the SAS request of the container (SAS_FLAG 1)
                    SELECT xp.xry_pndng_rslt_isn INTO v_isn FROM xray_pending_results xp
                     WHERE xp.port_cd = v_par.vc.port_cd AND xp.mfst_type = v_par.vc.mfst_type
                       AND xp.mfst_nbr = v_par.vc.mfst_nbr AND xp.mfst_dt = v_par.vc.mfst_dt
                       AND xp.cntnr_seq = v_par.vc.cntnr_seq AND xp.request_type IS NULL AND xp.sas_flag = 1;
                    UPDATE xray_pending_results xp
                       SET xp.request_type = v_request_type, xp.create_by_user = SEND_PENDING_RESULT.SSO_APP_USER,
                           xp.created_date = SYSDATE
                     WHERE xp.port_cd = v_par.vc.port_cd AND xp.xry_pndng_rslt_isn = v_isn;
                EXCEPTION
                    WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN   -- Forms: WHEN OTHERS
                        SELECT xry_pndng_rslt_seq.NEXTVAL INTO v_isn FROM dual;
                        INSERT INTO xray_pending_results (port_cd, mfst_port_cd, xry_pndng_rslt_isn, mfst_type, mfst_nbr,
                                                          mfst_dt, cntnr_seq, create_by_user, created_date,
                                                          cntnr_inspct_actn_seq, request_type, action_usr_type,
                                                          inspct_rmrks, reinspct_rsns, work_mode,
                                                          intrnl_inspct_remarks, dcltn_isn)
                        VALUES (v_par.vc.port_cd, v_par.mfst_port_cd, v_isn, v_par.vc.mfst_type, v_par.vc.mfst_nbr,
                                v_par.vc.mfst_dt, v_par.vc.cntnr_seq, SEND_PENDING_RESULT.SSO_APP_USER, SYSDATE,
                                v_par.inspct_seq, v_request_type, 1, SEND_PENDING_RESULT.P_REMARKS, SEND_PENDING_RESULT.P_REINSPCT_RSNS, SEND_PENDING_RESULT.P_WORK_MODE,
                                c_remark_first_level || ' (' || SEND_PENDING_RESULT.P_INTRNL_INSPCT_REMARKS || ')', v_dcltn_isn);
                END;
                pending_result_log(v_par.vc.port_cd, v_isn, v_request_type, 1, SSO_APP_USER);
                FORMS_APX.ADD_MESSAGE(P_MESSAGE, c_msg_sent_second_level);
            ELSIF v_state = 6 AND FORMS_APX.CUSTOMS_SETTING_NUMBER('WRONG_ENTRY', 21) = 1 THEN
                SELECT xp.xry_pndng_rslt_isn INTO v_isn FROM xray_pending_results xp
                 WHERE xp.request_type IN (1, 2) AND xp.port_cd = v_par.vc.port_cd AND xp.mfst_type = v_par.vc.mfst_type
                   AND xp.mfst_nbr = v_par.vc.mfst_nbr AND xp.mfst_dt = v_par.vc.mfst_dt
                   AND xp.cntnr_seq = v_par.vc.cntnr_seq AND xp.cntnr_inspct_actn_seq = v_par.inspct_seq;
                UPDATE xray_pending_results xp SET xp.action_status = NULL, xp.action_by_user = NULL
                 WHERE xp.port_cd = v_par.vc.port_cd AND xp.xry_pndng_rslt_isn = v_isn;
                pending_result_log(v_par.vc.port_cd, v_isn, v_request_type, 1, SSO_APP_USER);
                FORMS_APX.ADD_MESSAGE(P_MESSAGE, c_msg_sent_second_level);
            ELSE
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_under_review);
            END IF;
        ELSIF P_OPRTN_MODE = 4 THEN                        -- PU SEND_RESULT_APPR_SPRVISR
            IF v_result = '4' THEN
                insert_auto_inspection(v_par, 1, P_OPRTN_MODE, P_WORK_MODE, v_result, P_REINSPCT_RSNS, P_REMARKS,
                                       P_INTRNL_INSPCT_REMARKS, P_SEARCH_CNTNR, P_CURR_PORT_CD, SSO_APP_USER,
                                       P_GLOBAL_V_WS_ID, P_MESSAGE);
                -- SUGGESTION: Forms goes on with the supervisor request after the automatic action (EXIT_FORM of
                --             CHK_AFTER_SENDING_SEA runs at the end of the trigger); kept as Forms (spec D21)
            END IF;
            IF P_INTRNL_INSPCT_REMARKS IS NULL OR P_REMARKS IS NULL THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_remarks_required);
            END IF;
            SELECT COUNT(*) INTO v_count FROM xray_pending_results xp
             WHERE xp.port_cd = v_par.vc.port_cd AND xp.mfst_type = v_par.vc.mfst_type AND xp.mfst_nbr = v_par.vc.mfst_nbr
               AND xp.mfst_dt = v_par.vc.mfst_dt AND xp.cntnr_seq = v_par.vc.cntnr_seq AND xp.request_type IN (1, 2)
               AND xp.pending_stage_cd = 8 AND xp.action_status IS NULL;
            IF v_count > 0 THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_under_review);
            END IF;
            v_dcltn_isn := pending_declaration_isn(v_par);
            check_before_send_supervisor(v_par, P_OPRTN_MODE, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
            SELECT xry_pndng_rslt_seq.NEXTVAL INTO v_isn FROM dual;
            INSERT INTO xray_pending_results (port_cd, mfst_port_cd, xry_pndng_rslt_isn, mfst_type, mfst_nbr, mfst_dt,
                                              cntnr_seq, create_by_user, created_date, cntnr_inspct_actn_seq,
                                              request_type, action_usr_type, inspct_rmrks, reinspct_rsns, work_mode,
                                              intrnl_inspct_remarks, dcltn_isn, pending_stage_cd)
            VALUES (v_par.vc.port_cd, v_par.mfst_port_cd, v_isn, v_par.vc.mfst_type, v_par.vc.mfst_nbr, v_par.vc.mfst_dt,
                    v_par.vc.cntnr_seq, SEND_PENDING_RESULT.SSO_APP_USER, SYSDATE, v_par.inspct_seq, v_request_type, 1, SEND_PENDING_RESULT.P_REMARKS,
                    SEND_PENDING_RESULT.P_REINSPCT_RSNS, SEND_PENDING_RESULT.P_WORK_MODE, c_remark_supervisor || ' (' || SEND_PENDING_RESULT.P_INTRNL_INSPCT_REMARKS || ')',
                    v_dcltn_isn, 8);
            pending_result_log(v_par.vc.port_cd, v_isn, 18, 8, SSO_APP_USER);
            FORMS_APX.ADD_MESSAGE(P_MESSAGE, c_msg_sent_second_level);
        ELSE
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_fun_disabled);  -- BTN_SND does nothing outside the modes 3 / 4
        END IF;
    END SEND_PENDING_RESULT;

    -- =========================================================================
    -- CALLED FORM ocr_SPSS01 (dialog 750105; version 011)
    -- =========================================================================
    -- Source: ocr_SPSS01 OCR_CNTNR_IMAGES.USED_FLAG.WHEN-CHECKBOX-CHANGED
    PROCEDURE USED_FLAG_CHECKBOX_CHANGED (USED_FLAG          IN     VARCHAR2,
                                          P_MANUAL_CNTNR_MRK IN     VARCHAR2,
                                          MANUAL_CNTNR_MRK      OUT VARCHAR2)
    IS
    BEGIN
        IF TRIM(USED_FLAG_CHECKBOX_CHANGED.USED_FLAG) = '1' THEN
            USED_FLAG_CHECKBOX_CHANGED.MANUAL_CNTNR_MRK := USED_FLAG_CHECKBOX_CHANGED.P_MANUAL_CNTNR_MRK;
        ELSE
            USED_FLAG_CHECKBOX_CHANGED.MANUAL_CNTNR_MRK := NULL;
        END IF;
    END USED_FLAG_CHECKBOX_CHANGED;

    -- Source: ocr_SPSS01 OCR_CNTNR_IMAGES.PRE-UPDATE. The USED_FLAG_COUNT check (more than one row ticked) reads an item
    --         nothing sets in Forms, so it never fires: not converted (spec D3).
    PROCEDURE OCR_CNTNR_IMAGES_SAVE_ROW (APEX$ROW_STATUS    IN VARCHAR2,
                                         ROW_ID             IN VARCHAR2,
                                         USED_FLAG          IN VARCHAR2,
                                         NOTES              IN VARCHAR2,
                                         P_MANUAL_CNTNR_MRK IN VARCHAR2,
                                         SSO_APP_USER       IN VARCHAR2)
    IS
        v_flag   VARCHAR2(10) := NVL(TRIM(OCR_CNTNR_IMAGES_SAVE_ROW.USED_FLAG), '2');
        v_manual VARCHAR2(25);
    BEGIN
        IF OCR_CNTNR_IMAGES_SAVE_ROW.APEX$ROW_STATUS <> 'U' THEN
            RETURN;                                 -- block: Insert / Delete Allowed = No
        END IF;
        IF REPLACE(OCR_CNTNR_IMAGES_SAVE_ROW.NOTES, ' ', '') IS NULL AND v_flag = '1' THEN
            FORMS_APX.FORM_TRIGGER_FAILURE('يجب ادخال الملاحظات');
        END IF;
        USED_FLAG_CHECKBOX_CHANGED(USED_FLAG => v_flag, P_MANUAL_CNTNR_MRK => OCR_CNTNR_IMAGES_SAVE_ROW.P_MANUAL_CNTNR_MRK,
                                   MANUAL_CNTNR_MRK => v_manual);
        UPDATE ocr_cntnr_images oci
           SET oci.used_flag         = TO_NUMBER(v_flag),
               oci.notes             = OCR_CNTNR_IMAGES_SAVE_ROW.NOTES,
               oci.manual_cntnr_mrk  = v_manual,
               oci.manual_cntnr_user = OCR_CNTNR_IMAGES_SAVE_ROW.SSO_APP_USER   -- Forms :PARAMETER.P_USER_ID
         WHERE oci.ROWID = CHARTOROWID(OCR_CNTNR_IMAGES_SAVE_ROW.ROW_ID);
    END OCR_CNTNR_IMAGES_SAVE_ROW;

    -- =========================================================================
    -- PACKAGE VERSION   (SELECT SPSS7501.PKG_VERSION FROM dual;)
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
    -- -- APEX-DA: FORM.WHEN-TIMER-EXPIRED CHECK_NEW_CNTNR / GET_TU_CNTNR_MRKTXT (OCR text file) -> no timers; the page
    --    process CHECK_NEW_CNTNR runs on every page load in work mode 1 (spec D1).
    -- -- APEX-DA: SET_TAB_PAGE_PROPERTY CG$M_TAB_1_PAGE_1 / 2 / 3 -> server-side conditions on P7501_P_DCLTN_MODE and
    --    P7501_TRNST_NBR.
    -- -- APEX-DA: INSPCT_RESULT_CD.WHEN-LIST-CHANGED -> REINSPCT_RSNS shown for result 4 + PENDING_RESULT_MESSAGE.
    -- -- APEX-DA: SET_COLOR (RESULT_COLOR) -> CSS class of the result column of the VC_INSPCTS grid (spec D7).
    -- -- APEX-DA: MAKE_BLOCK_QUERY_ONLY / MAKE_BLOCK_FULL_OPERATION -> region of the new action shown when
    --    P7501_INSPECTION_ALLOWED = 'Y'; INSPCT_RESULT_CD locked unless P7501_RESULT_ENTERABLE = 'Y'.
END SPSS7501;
/
SHOW ERRORS
