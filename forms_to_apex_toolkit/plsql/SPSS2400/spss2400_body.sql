-- =============================================================================
-- Package body: SPSS2400   (matches spss2400_spec.sql - f345 standard)
-- Source form : SPSS2400.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 003
-- Author      : Claude Code     Created: 2026-12-01
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK (the page commits),
--        parameters named after their binds without I_ / IO_ / O_; page items P<page>_X -> P_X;
--        inside SQL every parameter is qualified with its member name; identifiers <= 30 bytes; no BOOLEAN in SQL.
-- Layout: CONSTANTS -> PRIVATE HELPERS -> f345 HELPERS -> FORM -> BLOCK VSSL_BLS -> BLOCK SEA_BL_ACTN_RPTS
--         -> FUNCTIONS -> VERSION -> UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only).
-- Status: NOT COMPILED.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS2400
AS
    -- ACTIVITY.ADD_ACTIVITY(18, <subject>, <type>, <key>): system object 18 (sea manifests); subject 4 = BL, 6 = report
    c_activity_object  CONSTANT NUMBER := 18;
    c_subject_bl       CONSTANT NUMBER := 4;
    c_subject_report   CONSTANT NUMBER := 6;
    -- the Forms PKEY dates use the session format of FORM.PRE-FORM (NLS_DATE_FORMAT 'YYYY/MM/DD HH24:MI:SS')
    c_key_date_format  CONSTANT VARCHAR2(30) := 'YYYY/MM/DD HH24:MI:SS';
    c_dry_port_cd      CONSTANT NUMBER := 30;        -- VSSL_BLS.WHEN-NEW-RECORD-INSTANCE: P_PORT_TYPE = 2 -> port 30

    -- Forms texts (verbatim)
    c_msg_mfst_invalid  CONSTANT VARCHAR2(200) := 'رقم المانفيست غير صحيح';
    c_msg_no_agent      CONSTANT VARCHAR2(200) := 'لا يوجد وكيل شحن مسجل بهذا الرقم';
    c_msg_no_owner      CONSTANT VARCHAR2(200) := 'لا يوجد مالك بوليصة بهذا الرقم ضمن المانفيست الحالي';
    c_msg_no_receipt    CONSTANT VARCHAR2(200) := 'لم يصدر ايصال بهذا الرقم  من هذا البنك';
    c_msg_unknown_fun   CONSTANT VARCHAR2(200) := 'خطأ داخلي في أكواد الوظائف - إتصل بالمساندة الفنية';   -- EXECUTE_FUNCTION
    c_msg_module_unknown CONSTANT VARCHAR2(200) := 'الشاشة المطلوبة غير معرفة داخل نظام الأمن او انها غير فعالة';
    c_msg_insert_right  CONSTANT VARCHAR2(200) := 'ليس لديك صلاحية الادخال ';   -- ON-ERROR FRM-40508 / Insert Allowed
    c_msg_update_right  CONSTANT VARCHAR2(200) := 'ليس لديك صلاحية التعديل';    -- ON-ERROR FRM-40509 / Update Allowed
    c_msg_delete_right  CONSTANT VARCHAR2(200) := 'ليس لديك صلاحية الحذف';      -- ON-ERROR FRM-40510 / Delete Allowed
    -- APEX-only texts (Forms: a disabled function, FRM messages or the commit message) - review at UAT
    c_msg_no_bl         CONSTANT VARCHAR2(200) := 'لا توجد بوليصة مفتوحة، اختر البوليصة أولاً';
    c_msg_no_penalty    CONSTANT VARCHAR2(200) := 'البوليصة عادية - لا يمكن تسجيل محضر عليها';         -- PRE-BLOCK
    c_msg_no_update     CONSTANT VARCHAR2(200) := 'لا توجد تعديلات للحفظ';                               -- FRM-40401
    c_msg_fun_disabled  CONSTANT VARCHAR2(200) := 'هذه الوظيفة غير متاحة للسجل الحالي';                  -- ADJ_FUNS
    c_msg_not_converted CONSTANT VARCHAR2(200) := ' غير محولة إلى APEX بعد';
    c_msg_ard_setting   CONSTANT VARCHAR2(200) := 'إعداد التقارير غير معرف: ';
    c_msg_saved         CONSTANT VARCHAR2(200) := 'تم الحفظ بنجاح';
    c_msg_enter_payment CONSTANT VARCHAR2(200) := 'أدخل بيانات السداد ثم اضغط حفظ';                      -- CD15_PAYMT

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================

    -- ACTIVITY.ADD_ACTIVITY(18, p_subject, p_type, p_key) of CIC_LIB.pld -> ACTIVITY_DB with the f345 items
    -- (as SPSS2110 add_activity). Failure: RAISE FORM_TRIGGER_FAILURE (APEX rolls back).
    PROCEDURE add_activity (p_subject      IN NUMBER,
                            p_type         IN NUMBER,
                            p_key          IN VARCHAR2,
                            p_curr_port_cd IN NUMBER,
                            p_user_id      IN VARCHAR2,
                            p_ws_id        IN VARCHAR2)
    IS
        v_msg VARCHAR2(2000);
    BEGIN
        IF activity_db.add_activity(c_activity_object, p_subject, p_type, p_key,
                                    p_curr_port_cd, p_user_id, p_ws_id, v_msg) = 0 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(v_msg);
        END IF;
    END add_activity;

    -- the open BL (P0_PAGE_PK); NULL row when none
    FUNCTION bl_row (p_page_pk IN VARCHAR2) RETURN vssl_bls%ROWTYPE
    IS
        v_row vssl_bls%ROWTYPE;
    BEGIN
        IF p_page_pk IS NOT NULL THEN
            SELECT vb.* INTO v_row FROM vssl_bls vb WHERE vb.ROWID = CHARTOROWID(FORMS_APX.ROWID_FROM_URL(p_page_pk));
        END IF;
        RETURN v_row;
    EXCEPTION
        WHEN NO_DATA_FOUND OR VALUE_ERROR OR SYS_INVALID_ROWID THEN
            RETURN v_row;
    END bl_row;

    -- the open report (P2400_RPT_ROW_ID); NULL row when none
    FUNCTION report_row (p_rpt_row_id IN VARCHAR2) RETURN sea_bl_actn_rpts%ROWTYPE
    IS
        v_row sea_bl_actn_rpts%ROWTYPE;
    BEGIN
        IF p_rpt_row_id IS NOT NULL THEN
            SELECT r.* INTO v_row FROM sea_bl_actn_rpts r WHERE r.ROWID = CHARTOROWID(p_rpt_row_id);
        END IF;
        RETURN v_row;
    EXCEPTION
        WHEN NO_DATA_FOUND OR VALUE_ERROR OR SYS_INVALID_ROWID THEN
            RETURN v_row;
    END report_row;

    -- PKEY of the BL: PORT_CD2!MFST_TYPE!MFST_NBR!MFST_DT!BL_SEQ
    FUNCTION bl_key (p_bl IN vssl_bls%ROWTYPE) RETURN VARCHAR2
    IS
    BEGIN
        RETURN p_bl.port_cd || '!' || p_bl.mfst_type || '!' || p_bl.mfst_nbr || '!'
               || TO_CHAR(p_bl.mfst_dt, c_key_date_format) || '!' || p_bl.bl_seq;
    END bl_key;

    -- PKEY of the report: PORT_CD!RPT_NBR!RPT_DT!RPT_TYPE_CD
    FUNCTION report_key (p_port_cd IN NUMBER, p_rpt_nbr IN NUMBER, p_rpt_dt IN DATE, p_rpt_type_cd IN NUMBER)
       RETURN VARCHAR2
    IS
    BEGIN
        RETURN p_port_cd || '!' || p_rpt_nbr || '!' || TO_CHAR(p_rpt_dt, c_key_date_format) || '!' || p_rpt_type_cd;
    END report_key;

    -- number of the actions 10 / 11 (excess / shortage report) of the BL (VSSL_BLS.WHEN-NEW-RECORD-INSTANCE, ADJ_FUNS)
    FUNCTION report_actions (p_bl IN vssl_bls%ROWTYPE) RETURN NUMBER
    IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_count FROM sea_bl_actns sba
         WHERE sba.mfst_port_cd = p_bl.port_cd AND sba.mfst_nbr = p_bl.mfst_nbr AND sba.mfst_dt = p_bl.mfst_dt
           AND sba.mfst_type = p_bl.mfst_type AND sba.bl_seq = p_bl.bl_seq AND sba.actn_cd IN (10, 11);
        RETURN v_count;
    END report_actions;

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

    -- PU UPDT_CNTNR_STA_CD: the containers of the BL items become CNTNR_STA_CD 2 (APPLY_FULL_SHORT)
    PROCEDURE updt_cntnr_sta_cd (p_bl IN vssl_bls%ROWTYPE)
    IS
    BEGIN
        UPDATE vssl_cntnrs vc SET vc.cntnr_sta_cd = 2
         WHERE vc.port_cd = p_bl.port_cd AND vc.mfst_type = p_bl.mfst_type AND vc.mfst_nbr = p_bl.mfst_nbr
           AND vc.mfst_dt = p_bl.mfst_dt
           AND vc.cntnr_seq IN (SELECT DISTINCT vbi.cntnr_seq FROM vssl_bl_items vbi
                                 WHERE vbi.port_cd = p_bl.port_cd AND vbi.mfst_type = p_bl.mfst_type
                                   AND vbi.mfst_nbr = p_bl.mfst_nbr AND vbi.mfst_dt = p_bl.mfst_dt
                                   AND vbi.bl_seq = p_bl.bl_seq);
    END updt_cntnr_sta_cd;

    -- EXEC_FUNS: MFST_FRAMES counters of the BL's agent (only in the BL's own port: P_CURR_PORT_CD = PORT_CD2)
    PROCEDURE update_frames (p_bl IN vssl_bls%ROWTYPE, p_excess IN NUMBER, p_shortage IN NUMBER, p_total IN NUMBER)
    IS
    BEGIN
        UPDATE mfst_frames mf
           SET mf.excess_bls = mf.excess_bls + p_excess, mf.shortage_bls = mf.shortage_bls + p_shortage,
               mf.agnt_tot_bls = mf.agnt_tot_bls + p_total
         WHERE mf.port_cd = p_bl.port_cd AND mf.mfst_type = p_bl.mfst_type AND mf.mfst_nbr = p_bl.mfst_nbr
           AND mf.mfst_dt = p_bl.mfst_dt AND mf.shpg_agnt_nbr = p_bl.shpg_agnt_nbr;
    END update_frames;

    -- TMPLT EXECUTE_FUNCTION: the module of the function (SC_SYSTEM_OBJECTS.FUN_MODULE, SYS_TYPE 5 form / 6 report)
    -- (as SPSS2210.called_module)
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

    -- APEX_PAGE.GET_URL of a page with the page items P<page>_<name> that exist on that page (as SPSS2210.page_url)
    -- SUGGESTION: page_url / called_module / ard_link are the same in SPSS2110 / 2120 / 2210: a FORMS_APX member would serve all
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

    -- REP.Run_Product of TMPLT EXECUTE_FUNCTION -> ardpdf link of <REPORT>_ARD.ARD_<REPORT> (as SPSS2210.ard_link)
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

    -- PU ADJ_FUNS (TMPLT.ENABLE_FUN / DISABLE_FUN) -> comma list of the enabled function codes
    FUNCTION allowed_functions (p_bl IN vssl_bls%ROWTYPE, p_report IN sea_bl_actn_rpts%ROWTYPE, p_job_id IN NUMBER)
       RETURN VARCHAR2
    IS
        v_list VARCHAR2(1000);
        PROCEDURE enable (p_code IN VARCHAR2) IS
        BEGIN
            v_list := v_list || CASE WHEN v_list IS NOT NULL THEN ',' END || p_code;
        END enable;
    BEGIN
        IF p_bl.bl_seq IS NULL THEN                            -- GET_RECORD_PROPERTY(1, 'VSSL_BLS', STATUS) <> 'QUERY'
            RETURN NULL;
        END IF;
        IF NVL(p_bl.pnlty_sta, 0) = 0 THEN
            IF p_bl.bl_sta_cd NOT IN (5, 25) THEN
                enable('APPLY_EXCESS');
            END IF;
            IF p_bl.bl_sta_cd IN (0, 1, 21) THEN
                enable('APPLY_PART_SHORT');
                enable('APPLY_FULL_SHORT');
            END IF;
        ELSE
            IF report_actions(p_bl) = 0 THEN
                enable('CANCEL_PNLTY');
            END IF;
            enable('OPEN_ITEMS_FRM');
        END IF;
        IF p_report.rpt_nbr IS NOT NULL THEN
            enable('PRNT_RPT');
            IF NVL(p_report.pnlty_fees, 0) > 0 THEN
                enable('PRNT_PNLTY_RPT');
            END IF;
            IF p_report.rpt_sta = 1 THEN
                enable('CD5_ACCEPT_RPT');
            ELSIF p_report.rpt_sta = 2 THEN
                IF p_job_id IN (1, 2) THEN
                    enable('CD10_CANCEL_ACCEPT');
                END IF;
                IF NVL(p_report.pnlty_fees, 0) > 0 THEN
                    enable('CD15_PAYMT');
                END IF;
            ELSIF p_report.rpt_sta = 3 THEN
                IF p_job_id = 1 THEN
                    enable('CD20_CANCEL_PAYMT');
                END IF;
            END IF;
        END IF;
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
        P_PAGE_PK := FORMS_APX.ROWID_FROM_URL(P_PAGE_PK);   -- URL-safe ROWID of page 240001 -> ROWID
        SELECT COUNT(*) INTO v_cnt FROM vssl_bls vb WHERE vb.ROWID = CHARTOROWID(P0_PAGE_PK_CHECK.P_PAGE_PK);
        IF v_cnt = 0 THEN
            P_PAGE_PK := NULL;
        END IF;
    EXCEPTION
        WHEN OTHERS THEN   -- not a ROWID (ORA-01410)
            P_PAGE_PK := NULL;
    END P0_PAGE_PK_CHECK;

    -- =========================================================================
    -- FORM
    -- =========================================================================
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_MFST_PORT_CD IN OUT NUMBER,
                                      P_MFST_TYPE    IN OUT NUMBER,
                                      P_MFST_NBR     IN OUT NUMBER,
                                      P_MFST_DT      IN OUT VARCHAR2,
                                      P_BL_SEQ       IN OUT NUMBER,
                                      P_PAGE_PK      IN OUT VARCHAR2)
    IS
    BEGIN
        -- Forms: all five parameters given -> :GLOBAL key + EXECUTE_QUERY(NO_VALIDATE)
        IF P_MFST_PORT_CD IS NOT NULL AND P_MFST_TYPE IS NOT NULL AND P_MFST_NBR IS NOT NULL
           AND P_MFST_DT IS NOT NULL AND P_BL_SEQ IS NOT NULL THEN
            BEGIN
                SELECT ROWIDTOCHAR(vb.ROWID) INTO WHEN_NEW_FORM_INSTANCE.P_PAGE_PK FROM vssl_bls vb
                 WHERE vb.port_cd = WHEN_NEW_FORM_INSTANCE.P_MFST_PORT_CD
                   AND vb.mfst_type = WHEN_NEW_FORM_INSTANCE.P_MFST_TYPE
                   AND vb.mfst_nbr = WHEN_NEW_FORM_INSTANCE.P_MFST_NBR
                   AND vb.mfst_dt = FORMS_APX.HIJRI_TEXT_TO_DATE(WHEN_NEW_FORM_INSTANCE.P_MFST_DT)
                   AND vb.bl_seq = WHEN_NEW_FORM_INSTANCE.P_BL_SEQ;
            EXCEPTION
                WHEN NO_DATA_FOUND THEN
                    P_PAGE_PK := NULL;                           -- FRM-40301 query caused no records
            END;
        END IF;
        -- the caller parameters are read once (Forms: parameters of this call only)
        P_MFST_PORT_CD := NULL;
        P_MFST_TYPE := NULL;
        P_MFST_NBR := NULL;
        P_MFST_DT := NULL;
        P_BL_SEQ := NULL;
    END WHEN_NEW_FORM_INSTANCE;

    -- =========================================================================
    -- BLOCK VSSL_BLS  (BL header, query only)
    -- =========================================================================
    PROCEDURE WHEN_CREATE_RECORD (P_PORT_TYPE    IN     NUMBER,
                                  P_CURR_PORT_CD IN     NUMBER,
                                  P_PORT_CD2        OUT NUMBER,
                                  P_PORT_NAME       OUT VARCHAR2)
    IS
    BEGIN
        -- SUGGESTION: SPSS2220 replaced its literal 30 by P_CURR_PORT_CD (user decision 2026-12-01); kept here (D3)
        P_PORT_CD2 := CASE WHEN P_PORT_TYPE = 2 THEN c_dry_port_cd ELSE P_CURR_PORT_CD END;
        P_PORT_NAME := port_name(P_PORT_CD2);
    END WHEN_CREATE_RECORD;

    PROCEDURE POST_QUERY (P_PORT_CD2       IN     NUMBER,
                          P_MFST_TYPE      IN     NUMBER,
                          P_MFST_NBR       IN     NUMBER,
                          P_MFST_DT        IN     VARCHAR2,
                          P_SHPG_AGNT_NBR2 IN     NUMBER,
                          P_OWNER_NBR2     IN     NUMBER,
                          P_PORT_NAME         OUT VARCHAR2,
                          P_AGNT_ARBC_NAME    OUT VARCHAR2,
                          P_OWNER_NAME        OUT VARCHAR2)
    IS
        v_mfst_dt DATE := FORMS_APX.HIJRI_TEXT_TO_DATE(P_MFST_DT);
    BEGIN
        -- CGFK$QRY_VSSL_BLS_VB_VM_FK (NO_DATA_FOUND -> Des$Form_errors.PUSH 'E': message, the row stays)
        SELECT MAX(sdp.port_name) INTO POST_QUERY.P_PORT_NAME FROM vssl_mfsts l_vm, sd_ports sdp
         WHERE l_vm.mfst_dt = v_mfst_dt AND l_vm.port_cd = POST_QUERY.P_PORT_CD2
           AND l_vm.mfst_type = POST_QUERY.P_MFST_TYPE AND l_vm.mfst_nbr = POST_QUERY.P_MFST_NBR
           AND sdp.port_cd = l_vm.port_cd;
        P_PORT_NAME := NVL(P_PORT_NAME, c_msg_mfst_invalid);
        -- CGFK$QRY_VSSL_BLS_VB_SHAG_FK
        IF P_SHPG_AGNT_NBR2 IS NOT NULL THEN
            SELECT MAX(shag.agnt_arbc_name) INTO POST_QUERY.P_AGNT_ARBC_NAME FROM shpg_agnts shag
             WHERE shag.shpg_agnt_nbr = POST_QUERY.P_SHPG_AGNT_NBR2;
            P_AGNT_ARBC_NAME := NVL(P_AGNT_ARBC_NAME, c_msg_no_agent);
        END IF;
        -- CGFK$QRY_VSSL_BLS_VB_BO_FK
        IF P_OWNER_NBR2 IS NOT NULL THEN
            SELECT MAX(bo.owner_name) INTO POST_QUERY.P_OWNER_NAME FROM bl_owners bo
             WHERE bo.port_cd = POST_QUERY.P_PORT_CD2 AND bo.mfst_nbr = POST_QUERY.P_MFST_NBR
               AND bo.mfst_dt = v_mfst_dt AND bo.mfst_type = POST_QUERY.P_MFST_TYPE
               AND bo.owner_nbr = POST_QUERY.P_OWNER_NBR2;
            P_OWNER_NAME := NVL(P_OWNER_NAME, c_msg_no_owner);
        END IF;
    END POST_QUERY;

    FUNCTION PORT_CD2_VALIDATION (P_PORT_CD2 IN NUMBER)
       RETURN VARCHAR2
    IS
        v_count NUMBER;
    BEGIN
        IF P_PORT_CD2 IS NULL THEN                              -- Required: checked by the validation REQUIRED
            RETURN NULL;
        END IF;
        SELECT COUNT(sdp.port_cd) INTO v_count FROM sd_ports sdp
         WHERE sdp.port_cd = PORT_CD2_VALIDATION.P_PORT_CD2 AND sdp.port_status = 1;
        IF v_count = 0 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 200);           -- STR.DISPARBMSG(18, 200, 'ERROR') + FTF
        END IF;
        RETURN NULL;
    END PORT_CD2_VALIDATION;

    PROCEDURE PORT_CD2_WHEN_VALIDATE_ITEM (P_PORT_CD2  IN     NUMBER,
                                           P_PORT_NAME    OUT VARCHAR2)
    IS
    BEGIN
        FORMS_APX.CHECK_ERROR(PORT_CD2_VALIDATION(P_PORT_CD2));
        P_PORT_NAME := port_name(P_PORT_CD2);
    END PORT_CD2_WHEN_VALIDATE_ITEM;

    FUNCTION MFST_NBR_VALIDATION (P_PORT_CD2 IN NUMBER,
                                  P_MFST_NBR IN NUMBER)
       RETURN VARCHAR2
    IS
        v_count NUMBER;
    BEGIN
        IF P_MFST_NBR IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(vm.mfst_nbr) INTO v_count FROM vssl_mfsts vm
         WHERE vm.port_cd = MFST_NBR_VALIDATION.P_PORT_CD2 AND vm.mfst_type = 1
           AND vm.mfst_nbr = MFST_NBR_VALIDATION.P_MFST_NBR;
        IF v_count = 0 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 205);           -- STR.DISPARBMSG(18, 205, 'ERROR') + FTF
        END IF;
        RETURN NULL;
    END MFST_NBR_VALIDATION;

    PROCEDURE MFST_NBR_WHEN_VALIDATE_ITEM (P_PORT_CD2    IN     NUMBER,
                                           P_MFST_NBR    IN     NUMBER,
                                           P_MFST_DT        OUT VARCHAR2,
                                           P_MFST_EXISTS    OUT VARCHAR2)
    IS
        v_count NUMBER;
        v_date  DATE;
    BEGIN
        P_MFST_EXISTS := 'N';
        FORMS_APX.CHECK_ERROR(MFST_NBR_VALIDATION(P_PORT_CD2, P_MFST_NBR));
        SELECT COUNT(vm.mfst_nbr), MAX(vm.mfst_dt) INTO v_count, v_date FROM vssl_mfsts vm
         WHERE vm.port_cd = MFST_NBR_WHEN_VALIDATE_ITEM.P_PORT_CD2 AND vm.mfst_type = 1
           AND vm.mfst_nbr = MFST_NBR_WHEN_VALIDATE_ITEM.P_MFST_NBR;
        IF v_count = 1 THEN
            P_MFST_DT := FORMS_APX.HIJRI_TEXT(v_date);          -- SELECT MFST_DT INTO :VSSL_BLS.MFST_DT
            P_MFST_EXISTS := 'Y';
        ELSE
            P_MFST_DT := NULL;                                  -- > 1: CALL_MFST_LOV -> search page 240001 (D1)
            P_MFST_EXISTS := 'M';
        END IF;
    END MFST_NBR_WHEN_VALIDATE_ITEM;

    FUNCTION BL_SEQ_VALIDATION (P_PORT_CD2  IN NUMBER,
                                P_MFST_TYPE IN NUMBER,
                                P_MFST_NBR  IN NUMBER,
                                P_MFST_DT   IN VARCHAR2,
                                P_BL_SEQ    IN NUMBER)
       RETURN VARCHAR2
    IS
        v_count NUMBER;
    BEGIN
        IF P_BL_SEQ IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(vb.bl_seq) INTO v_count FROM vssl_bls vb
         WHERE vb.port_cd = BL_SEQ_VALIDATION.P_PORT_CD2 AND vb.mfst_type = BL_SEQ_VALIDATION.P_MFST_TYPE
           AND vb.mfst_nbr = BL_SEQ_VALIDATION.P_MFST_NBR
           AND vb.mfst_dt = FORMS_APX.HIJRI_TEXT_TO_DATE(BL_SEQ_VALIDATION.P_MFST_DT)
           AND vb.bl_seq = BL_SEQ_VALIDATION.P_BL_SEQ;
        IF v_count = 0 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 210);           -- STR.DISPARBMSG(18, 210, 'ERROR') + FTF
        END IF;
        RETURN NULL;
    END BL_SEQ_VALIDATION;

    PROCEDURE BL_SEQ_WHEN_VALIDATE_ITEM (P_PORT_CD2  IN     NUMBER,
                                         P_MFST_TYPE IN     NUMBER,
                                         P_MFST_NBR  IN     NUMBER,
                                         P_MFST_DT   IN     VARCHAR2,
                                         P_BL_SEQ    IN     NUMBER,
                                         P_BL_EXISTS    OUT VARCHAR2)
    IS
    BEGIN
        P_BL_EXISTS := 'N';
        FORMS_APX.CHECK_ERROR(BL_SEQ_VALIDATION(P_PORT_CD2, P_MFST_TYPE, P_MFST_NBR, P_MFST_DT, P_BL_SEQ));
        P_BL_EXISTS := 'Y';                                     -- :GLOBAL.EXEC_QUERY_NOW := 1 -> EXECUTE_QUERY
    END BL_SEQ_WHEN_VALIDATE_ITEM;

    FUNCTION PRE_QUERY (P_PORT_CD2  IN NUMBER,
                        P_MFST_TYPE IN NUMBER,
                        P_MFST_NBR  IN NUMBER,
                        P_MFST_DT   IN VARCHAR2,
                        P_BL_SEQ    IN NUMBER)
       RETURN VARCHAR2
    IS
        v_rowid VARCHAR2(30);
    BEGIN
        SELECT ROWIDTOCHAR(vb.ROWID) INTO v_rowid FROM vssl_bls vb
         WHERE vb.port_cd = PRE_QUERY.P_PORT_CD2 AND vb.mfst_type = PRE_QUERY.P_MFST_TYPE
           AND vb.mfst_nbr = PRE_QUERY.P_MFST_NBR AND vb.mfst_dt = FORMS_APX.HIJRI_TEXT_TO_DATE(PRE_QUERY.P_MFST_DT)
           AND vb.bl_seq = PRE_QUERY.P_BL_SEQ;
        RETURN v_rowid;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 210);            -- Forms: FRM-40301 (query caused no records)
            RETURN NULL;
    END PRE_QUERY;

    -- =========================================================================
    -- BLOCK SEA_BL_ACTN_RPTS  (action report of the BL)
    -- =========================================================================
    FUNCTION SEA_BL_ACTN_RPTS_PRE_QUERY (P_PAGE_PK IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_bl    vssl_bls%ROWTYPE := bl_row(P_PAGE_PK);
        v_rowid VARCHAR2(30);
    BEGIN
        -- VSSL_BLS.WHEN-NEW-RECORD-INSTANCE: the report block is queried only for a penalty BL with an action 10 / 11
        IF v_bl.bl_seq IS NULL OR NVL(v_bl.pnlty_sta, 0) = 0 THEN
            RETURN NULL;
        END IF;
        -- PRE-QUERY: SELECT ... INTO the report key from SEA_BL_ACTNS (Forms fails with TOO_MANY_ROWS for two
        -- actions; APEX takes the first report - D2)
        SELECT MIN(ROWIDTOCHAR(r.ROWID)) INTO v_rowid
          FROM sea_bl_actns sba, sea_bl_actn_rpts r
         WHERE sba.mfst_port_cd = v_bl.port_cd AND sba.mfst_nbr = v_bl.mfst_nbr AND sba.mfst_dt = v_bl.mfst_dt
           AND sba.mfst_type = v_bl.mfst_type AND sba.bl_seq = v_bl.bl_seq AND sba.actn_cd IN (10, 11)
           AND r.rpt_nbr = sba.rpt_nbr AND r.rpt_dt = sba.rpt_dt AND r.port_cd = sba.port_cd
           AND r.rpt_type_cd = sba.rpt_type_cd;
        RETURN v_rowid;
    END SEA_BL_ACTN_RPTS_PRE_QUERY;

    PROCEDURE SEA_BL_ACTN_RPTS_POST_QUERY (P_BANK_CD               IN     NUMBER,
                                           P_BANK_BRNCH_CD         IN     NUMBER,
                                           P_RPT_TYPE_CD           IN     NUMBER,
                                           P_BANK_NAME                OUT VARCHAR2,
                                           P_L_BBC_BANK_BRNCH_NAME    OUT VARCHAR2,
                                           P_L_SRT_RPT_TYPE_DESC      OUT VARCHAR2)
    IS
    BEGIN
        -- POST-QUERY: BANKS / BANK_BRNCHS names (the CGFK$QRY_SEA_BL_ACTN_RPTS_SBAR branch name is replaced by them)
        IF P_BANK_CD IS NOT NULL THEN
            SELECT MAX(b.bank_name) INTO SEA_BL_ACTN_RPTS_POST_QUERY.P_BANK_NAME FROM banks b WHERE b.bank_cd = SEA_BL_ACTN_RPTS_POST_QUERY.P_BANK_CD;
            IF P_BANK_BRNCH_CD IS NOT NULL THEN
                SELECT MAX(bbc.bank_brnch_name) INTO SEA_BL_ACTN_RPTS_POST_QUERY.P_L_BBC_BANK_BRNCH_NAME FROM bank_brnchs bbc
                 WHERE bbc.bank_cd = SEA_BL_ACTN_RPTS_POST_QUERY.P_BANK_CD
                   AND bbc.bank_brnch_cd = SEA_BL_ACTN_RPTS_POST_QUERY.P_BANK_BRNCH_CD;
            END IF;
        END IF;
        -- WHEN-NEW-RECORD-INSTANCE: SEA_RPT_TYPES.RPT_TYPE_DESC
        SELECT MAX(srt.rpt_type_desc) INTO SEA_BL_ACTN_RPTS_POST_QUERY.P_L_SRT_RPT_TYPE_DESC FROM sea_rpt_types srt
         WHERE srt.rpt_type_cd = SEA_BL_ACTN_RPTS_POST_QUERY.P_RPT_TYPE_CD;
    END SEA_BL_ACTN_RPTS_POST_QUERY;

    PROCEDURE SEA_BL_ACTN_RPTS_NEW_RECORD (P_PAGE_PK             IN     VARCHAR2,
                                           P_CURR_PORT_CD        IN     NUMBER,
                                           P_RPT_STA                OUT NUMBER,
                                           P_RPT_DT                 OUT VARCHAR2,
                                           P_RPT_TYPE_CD            OUT NUMBER,
                                           P_PORT_CD                OUT NUMBER,
                                           P_RESPONS_COMMTE_CD      OUT NUMBER,
                                           P_L_SRT_RPT_TYPE_DESC    OUT VARCHAR2)
    IS
        v_bl vssl_bls%ROWTYPE := bl_row(P_PAGE_PK);
    BEGIN
        P_RPT_TYPE_CD := CASE WHEN v_bl.pnlty_sta = 1 THEN 5 WHEN v_bl.pnlty_sta IN (2, 3) THEN 6 END;
        P_RPT_STA := 1;
        P_RPT_DT := FORMS_APX.HIJRI_TEXT(FORMS_APX.CUR_HIJ_DATE);
        P_PORT_CD := P_CURR_PORT_CD;
        P_RESPONS_COMMTE_CD := 4;
        SELECT MAX(srt.rpt_type_desc) INTO SEA_BL_ACTN_RPTS_NEW_RECORD.P_L_SRT_RPT_TYPE_DESC FROM sea_rpt_types srt
         WHERE srt.rpt_type_cd = SEA_BL_ACTN_RPTS_NEW_RECORD.P_RPT_TYPE_CD;
    END SEA_BL_ACTN_RPTS_NEW_RECORD;

    FUNCTION SEA_BL_ACTN_RPTS_IS_READ_ONLY (P_RPT_ROW_ID     IN VARCHAR2,
                                            P_PAYMENT_UPDATE IN VARCHAR2)
       RETURN BOOLEAN
    IS
        v_report sea_bl_actn_rpts%ROWTYPE := report_row(P_RPT_ROW_ID);
    BEGIN
        IF P_RPT_ROW_ID IS NULL OR NVL(P_PAYMENT_UPDATE, 'N') = 'Y' THEN
            RETURN FALSE;                                       -- new record / CD15_PAYMT (FULL_OPERATION F, T, T)
        END IF;
        RETURN NVL(v_report.rpt_sta, 0) <> 1;                   -- POST-QUERY: MAKE_BLOCK_QUERY_ONLY when RPT_STA <> 1
    END SEA_BL_ACTN_RPTS_IS_READ_ONLY;

    FUNCTION RPT_DT_VALIDATION (P_RPT_DT IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_msg VARCHAR2(2000) := FORMS_APX.HIJRI_DATE_ERROR(P_RPT_DT);   -- HIJDATE.VALID_HIJ_DATE
    BEGIN
        IF v_msg IS NOT NULL OR P_RPT_DT IS NULL THEN
            RETURN v_msg;
        END IF;
        IF FORMS_APX.HIJRI_TEXT_TO_DATE(P_RPT_DT) > FORMS_APX.CUR_HIJ_DATE THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 175);           -- تاريخ المحضر لا يجب أن يكون مستقبلا
        END IF;
        RETURN NULL;
    END RPT_DT_VALIDATION;

    FUNCTION PNLTY_FEES_VALIDATION (P_PNLTY_FEES IN NUMBER)
       RETURN VARCHAR2
    IS
    BEGIN
        IF NVL(P_PNLTY_FEES, 0) < 0 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 1);             -- ينبغي أن تكون قيمة الغرامة أكبر من الصفر
        END IF;
        RETURN NULL;
    END PNLTY_FEES_VALIDATION;

    FUNCTION REV_DT_VALIDATION (P_RPT_DT IN VARCHAR2,
                                P_REV_DT IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_msg VARCHAR2(2000) := FORMS_APX.HIJRI_DATE_ERROR(P_REV_DT);
    BEGIN
        IF v_msg IS NOT NULL OR P_REV_DT IS NULL THEN
            RETURN v_msg;
        END IF;
        IF FORMS_APX.HIJRI_TEXT_TO_DATE(P_REV_DT) > FORMS_APX.CUR_HIJ_DATE THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 180);           -- تاريخ الإيصال لا يجب أن يكون مستقبلا
        END IF;
        -- HIJDATE.COMPARE_HIJ_DATES(RPT_DT, REV_DT) > 0: both are Hijri dates of the same calendar -> date order
        IF P_RPT_DT IS NOT NULL AND FORMS_APX.HIJRI_TEXT_TO_DATE(P_RPT_DT) > FORMS_APX.HIJRI_TEXT_TO_DATE(P_REV_DT) THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 185);           -- تاريخ السداد ينبغى أن يكون لاحقا لتاريخ المحضر
        END IF;
        RETURN NULL;
    END REV_DT_VALIDATION;

    PROCEDURE NEW_BANK_LOV_BUT_PRESSED (P_NEW_BANK_LOV_BUT     IN     VARCHAR2,
                                        P_BANK_CD                 OUT VARCHAR2,
                                        P_BANK_BRNCH_CD           OUT VARCHAR2,
                                        P_BANK_NAME               OUT VARCHAR2,
                                        P_L_BBC_BANK_BRNCH_NAME   OUT VARCHAR2)
    IS
    BEGIN
        IF P_NEW_BANK_LOV_BUT IS NULL THEN                      -- :GLOBAL.BANK_CD IS NULL: nothing chosen
            RETURN;
        END IF;
        -- LOV_COLL_DURTNS return value '<BANK_CD>-<BANK_BRNCH_CD>' (LOV_APX.LOV_COLL_DURTNS)
        P_BANK_CD := TRIM(SUBSTR(P_NEW_BANK_LOV_BUT, 1, INSTR(P_NEW_BANK_LOV_BUT, '-') - 1));   -- LOV value stays text
        P_BANK_BRNCH_CD := TRIM(SUBSTR(P_NEW_BANK_LOV_BUT, INSTR(P_NEW_BANK_LOV_BUT, '-') + 1));
        SELECT MAX(b.bank_name) INTO NEW_BANK_LOV_BUT_PRESSED.P_BANK_NAME FROM banks b WHERE b.bank_cd = NEW_BANK_LOV_BUT_PRESSED.P_BANK_CD;
        SELECT MAX(bbc.bank_brnch_name) INTO NEW_BANK_LOV_BUT_PRESSED.P_L_BBC_BANK_BRNCH_NAME FROM bank_brnchs bbc
         WHERE bbc.bank_cd = NEW_BANK_LOV_BUT_PRESSED.P_BANK_CD
           AND bbc.bank_brnch_cd = NEW_BANK_LOV_BUT_PRESSED.P_BANK_BRNCH_CD;
    END NEW_BANK_LOV_BUT_PRESSED;

    PROCEDURE SEA_BL_ACTN_RPTS_PRE_INSERT (P_PAGE_PK          IN     VARCHAR2,
                                           P_RPT_ROW_ID       IN     VARCHAR2,
                                           P_RPT_DT           IN     VARCHAR2,
                                           P_RPT_TYPE_CD      IN     NUMBER,
                                           P_PORT_CD          IN     NUMBER,
                                           P_CURR_PORT_CD     IN     NUMBER,
                                           SSO_APP_USER       IN     VARCHAR2,
                                           P_GLOBAL_V_WS_ID   IN     VARCHAR2,
                                           P_RPT_NBR             OUT NUMBER)
    IS
        v_bl   vssl_bls%ROWTYPE := bl_row(P_PAGE_PK);
        v_type NUMBER;
    BEGIN
        IF v_bl.bl_seq IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_bl);
        END IF;
        IF NVL(v_bl.pnlty_sta, 0) = 0 THEN                      -- PRE-BLOCK: RAISE FORM_TRIGGER_FAILURE
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_penalty);
        END IF;
        IF P_RPT_ROW_ID IS NOT NULL OR report_actions(v_bl) > 0 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_insert_right); -- MAKE_BLOCK_FULL_OPERATION(FALSE, ...): one report
        END IF;
        SELECT GNRL.GET_SEQUENCE_VALUE(SEA_BL_ACTN_RPTS_PRE_INSERT.P_CURR_PORT_CD, 'SEA_BL_RPT_SEQ')
          INTO SEA_BL_ACTN_RPTS_PRE_INSERT.P_RPT_NBR FROM dual;
        v_type := CASE P_RPT_TYPE_CD WHEN 5 THEN 15 WHEN 6 THEN 13 END;
        add_activity(c_subject_bl, v_type, bl_key(v_bl), P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
        add_activity(c_subject_report, 1,
                     report_key(P_PORT_CD, P_RPT_NBR, FORMS_APX.HIJRI_TEXT_TO_DATE(P_RPT_DT), P_RPT_TYPE_CD),
                     P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
    END SEA_BL_ACTN_RPTS_PRE_INSERT;

    PROCEDURE SEA_BL_ACTN_RPTS_POST_INSERT (P_PAGE_PK      IN VARCHAR2,
                                            P_RPT_NBR      IN NUMBER,
                                            P_RPT_DT       IN VARCHAR2,
                                            P_RPT_TYPE_CD  IN NUMBER,
                                            P_CURR_PORT_CD IN NUMBER)
    IS
        v_bl   vssl_bls%ROWTYPE := bl_row(P_PAGE_PK);
        v_actn NUMBER := CASE WHEN v_bl.pnlty_sta = 1 THEN 10 WHEN v_bl.pnlty_sta IN (2, 3) THEN 11 END;
    BEGIN
        INSERT INTO sea_bl_actns (port_cd, mfst_type, mfst_nbr, mfst_dt, bl_seq, actn_cd, actn_dt,
                                  rpt_nbr, rpt_dt, actn_note, actn_rsn, curr_bl_loc, rpt_type_cd, mfst_port_cd)
        VALUES (SEA_BL_ACTN_RPTS_POST_INSERT.P_CURR_PORT_CD, v_bl.mfst_type, v_bl.mfst_nbr, v_bl.mfst_dt, v_bl.bl_seq,
                v_actn, FORMS_APX.CUR_HIJ_DATE, SEA_BL_ACTN_RPTS_POST_INSERT.P_RPT_NBR,
                FORMS_APX.HIJRI_TEXT_TO_DATE(SEA_BL_ACTN_RPTS_POST_INSERT.P_RPT_DT), NULL, NULL, NULL,
                SEA_BL_ACTN_RPTS_POST_INSERT.P_RPT_TYPE_CD, v_bl.port_cd);
    END SEA_BL_ACTN_RPTS_POST_INSERT;

    PROCEDURE SEA_BL_ACTN_RPTS_PRE_UPDATE (P_RPT_ROW_ID       IN     VARCHAR2,
                                           P_RCPT_NBR         IN     NUMBER,
                                           P_REV_DT           IN     VARCHAR2,
                                           P_BANK_CD          IN     NUMBER,
                                           P_BANK_BRNCH_CD    IN     NUMBER,
                                           P_CURR_PORT_CD     IN     NUMBER,
                                           SSO_APP_USER       IN     VARCHAR2,
                                           P_GLOBAL_V_WS_ID   IN     VARCHAR2,
                                           P_PAYMENT_UPDATE   IN OUT VARCHAR2,
                                           P_RPT_STA          IN OUT NUMBER)
    IS
        v_report sea_bl_actn_rpts%ROWTYPE := report_row(P_RPT_ROW_ID);
        v_count  NUMBER;
    BEGIN
        IF v_report.rpt_nbr IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_update);    -- no report: FRM-40401 no changes to save
        END IF;
        IF SEA_BL_ACTN_RPTS_IS_READ_ONLY(P_RPT_ROW_ID, P_PAYMENT_UPDATE) THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_update_right); -- MAKE_BLOCK_QUERY_ONLY (RPT_STA <> 1)
        END IF;
        IF NVL(P_PAYMENT_UPDATE, 'N') = 'Y' THEN                -- :GLOBAL.PAYMENT_UPDATE = 1
            IF P_RCPT_NBR IS NULL THEN
                FORMS_APX.DISPLAY_ARABIC_ERROR(18, 155);        -- أدخل رقم الإيصال
            END IF;
            IF P_REV_DT IS NULL THEN
                FORMS_APX.DISPLAY_ARABIC_ERROR(18, 160);        -- أدخل تاريخ السداد
            END IF;
            IF P_BANK_CD IS NULL THEN
                FORMS_APX.DISPLAY_ARABIC_ERROR(18, 165);        -- أدخل رمز البنك
            END IF;
            IF P_BANK_BRNCH_CD IS NULL THEN
                FORMS_APX.DISPLAY_ARABIC_ERROR(18, 170);        -- أدخل رمز الفرع
            END IF;
            SELECT COUNT(1) INTO v_count FROM dual
             WHERE EXISTS (SELECT br.port_cd FROM bank_rcpts br
                            WHERE br.port_cd = v_report.port_cd AND br.bank_cd = SEA_BL_ACTN_RPTS_PRE_UPDATE.P_BANK_CD
                              AND br.bank_brnch_cd = SEA_BL_ACTN_RPTS_PRE_UPDATE.P_BANK_BRNCH_CD
                              AND br.rev_dt = FORMS_APX.HIJRI_TEXT_TO_DATE(SEA_BL_ACTN_RPTS_PRE_UPDATE.P_REV_DT)
                              AND br.rcpt_nbr = SEA_BL_ACTN_RPTS_PRE_UPDATE.P_RCPT_NBR);
            IF v_count = 0 THEN
                FORMS_APX.DISPLAY_ARABIC_ERROR(18, 3);          -- لم يصدر ايصال بهذا الرقم من هذا البنك
            END IF;
            add_activity(c_subject_report, 5,
                         report_key(v_report.port_cd, v_report.rpt_nbr, v_report.rpt_dt, v_report.rpt_type_cd),
                         P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
            P_RPT_STA := 3;
            P_PAYMENT_UPDATE := 'N';
        END IF;
    END SEA_BL_ACTN_RPTS_PRE_UPDATE;

    PROCEDURE SEA_BL_ACTN_RPTS_PRE_DELETE (P_PAGE_PK          IN VARCHAR2,
                                           P_RPT_ROW_ID       IN VARCHAR2,
                                           P_CURR_PORT_CD     IN NUMBER,
                                           SSO_APP_USER       IN VARCHAR2,
                                           P_GLOBAL_V_WS_ID   IN VARCHAR2)
    IS
        v_bl     vssl_bls%ROWTYPE := bl_row(P_PAGE_PK);
        v_report sea_bl_actn_rpts%ROWTYPE := report_row(P_RPT_ROW_ID);
        v_type   NUMBER;
    BEGIN
        -- KEY-DELREC: GET_BLOCK_PROPERTY(DELETE_ALLOWED) = 'FALSE' (query only when RPT_STA <> 1) -> no delete
        IF v_report.rpt_nbr IS NULL OR NVL(v_report.rpt_sta, 0) <> 1 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_delete_right);
        END IF;
        DELETE FROM sea_bl_actns sba
         WHERE sba.port_cd = v_report.port_cd AND sba.rpt_nbr = v_report.rpt_nbr AND sba.rpt_dt = v_report.rpt_dt
           AND sba.rpt_type_cd = v_report.rpt_type_cd;
        v_type := CASE v_report.rpt_type_cd WHEN 5 THEN 16 WHEN 6 THEN 14 END;
        add_activity(c_subject_bl, v_type, bl_key(v_bl), P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
        add_activity(c_subject_report, 2,
                     report_key(v_report.port_cd, v_report.rpt_nbr, v_report.rpt_dt, v_report.rpt_type_cd),
                     P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
    END SEA_BL_ACTN_RPTS_PRE_DELETE;

    -- =========================================================================
    -- FUNCTIONS (side menu)
    -- =========================================================================
    FUNCTION ADJ_FUNS (P_PAGE_PK    IN VARCHAR2,
                       P_RPT_ROW_ID IN VARCHAR2,
                       V_JOB_ID     IN NUMBER)          -- 003: named as the f345 application item V_JOB_ID
       RETURN VARCHAR2
    IS
    BEGIN
        RETURN allowed_functions(bl_row(P_PAGE_PK), report_row(P_RPT_ROW_ID), V_JOB_ID);
    END ADJ_FUNS;

    PROCEDURE CHECK_FUNCTION (FUNCTION_CODE  IN     VARCHAR2,
                              P_PAGE_PK      IN     VARCHAR2,
                              P_RPT_ROW_ID   IN     VARCHAR2,
                              P_JOB_ID       IN     NUMBER,
                              P_CONFIRM_TEXT    OUT VARCHAR2)
    IS
        v_code VARCHAR2(50) := UPPER(TRIM(FUNCTION_CODE));
        v_nbr  NUMBER;
    BEGIN
        IF NOT in_list(ADJ_FUNS(P_PAGE_PK, P_RPT_ROW_ID, P_JOB_ID), v_code) THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_fun_disabled);
        END IF;
        -- STR.DISPARBMSG(18, n, 'CONFIRM') of PU EXEC_FUNS (ALERT_BUTTON2 -> RETURN)
        v_nbr := CASE v_code WHEN 'CD5_ACCEPT_RPT' THEN 104 WHEN 'CD10_CANCEL_ACCEPT' THEN 106 WHEN 'CD15_PAYMT' THEN 107
                             WHEN 'CD20_CANCEL_PAYMT' THEN 108 WHEN 'APPLY_EXCESS' THEN 234 WHEN 'APPLY_FULL_SHORT' THEN 236
                             WHEN 'APPLY_PART_SHORT' THEN 237 WHEN 'CANCEL_PNLTY' THEN 238 END;
        IF v_nbr IS NOT NULL THEN
            P_CONFIRM_TEXT := FORMS_APX.ARABIC_MESSAGE(18, v_nbr);
        END IF;
    END CHECK_FUNCTION;

    PROCEDURE CALL_FUNCTION (FUNCTION_CODE  IN     VARCHAR2,
                             P_PAGE_PK      IN     VARCHAR2,
                             P_RPT_ROW_ID   IN     VARCHAR2,
                             P_JOB_ID       IN     NUMBER,
                             P_MODULE_ID    IN     NUMBER,
                             P_CURR_PORT_CD IN     NUMBER,
                             APP_ID         IN     NUMBER,
                             P_CALL_URL        OUT VARCHAR2,
                             P_CALL_TARGET     OUT VARCHAR2)
    IS
        v_code    VARCHAR2(50) := UPPER(TRIM(FUNCTION_CODE));
        v_bl      vssl_bls%ROWTYPE := bl_row(P_PAGE_PK);
        v_confirm VARCHAR2(4000);
        v_obj     NUMBER;
        v_file    VARCHAR2(200);
        v_name    sc_system_objects.sys_aname%TYPE;
        v_seq     NUMBER;
        v_type    NUMBER;
        v_page    NUMBER;
    BEGIN
        CHECK_FUNCTION(v_code, P_PAGE_PK, P_RPT_ROW_ID, P_JOB_ID, v_confirm);
        P_CALL_TARGET := 'NONE';
        IF v_code IN ('CD5_ACCEPT_RPT', 'CD10_CANCEL_ACCEPT', 'CD15_PAYMT', 'CD20_CANCEL_PAYMT', 'APPLY_EXCESS',
                      'APPLY_FULL_SHORT', 'APPLY_PART_SHORT', 'CANCEL_PNLTY') THEN
            P_CALL_TARGET := 'SUBMIT';                          -- EXEC_FUNS on submit (request EXECUTE_FUNCTION)
        ELSIF v_code = 'PRNT_RPT' THEN
            NULL;                                               -- EXEC_FUNS PRNT_RPT: NULL
        ELSIF v_code IN ('OPEN_ITEMS_FRM', 'PRNT_PNLTY_RPT') THEN
            -- TMPLT EXECUTE_FUNCTION: the module of the function; EXEC_FUNS adds P_MFST_PORT_CD ... P_BL_SEQ
            called_module(v_code, P_MODULE_ID, v_obj, v_file, v_name, v_seq, v_type);
            IF v_type = 6 THEN
                -- TODO: MISSING SOURCE the report of PRNT_PNLTY_RPT is not converted yet: <REPORT>_ARD expected
                -- (EXEC_FUNS passes P_MFST_DT as TO_CHAR(MFST_DT, 'MI-MM-RRRR'))
                P_CALL_URL := ard_link(v_file, apex_t_varchar2(TO_CHAR(v_bl.port_cd), TO_CHAR(v_bl.mfst_nbr),
                                                               TO_CHAR(v_bl.mfst_dt, 'MI-MM-RRRR'), TO_CHAR(v_bl.mfst_type),
                                                               TO_CHAR(v_bl.bl_seq), TO_CHAR(P_CURR_PORT_CD), v_name,
                                                               '0-' || v_seq));
                P_CALL_TARGET := '_blank';
            ELSE
                SELECT MIN(ap.page_id) INTO v_page FROM apex_application_pages ap
                 WHERE ap.application_id = CALL_FUNCTION.APP_ID AND ap.page_name = v_file;
                IF v_page IS NULL THEN
                    FORMS_APX.FORM_TRIGGER_FAILURE('الشاشة «' || v_name || '»' || c_msg_not_converted);
                END IF;
                P_CALL_URL := page_url(APP_ID, v_page,
                                       apex_t_varchar2('MODULE_ID', 'P_MFST_PORT_CD', 'P_MFST_NBR', 'P_MFST_DT',
                                                       'P_MFST_TYPE', 'P_BL_SEQ'),
                                       apex_t_varchar2(TO_CHAR(v_obj), TO_CHAR(v_bl.port_cd), TO_CHAR(v_bl.mfst_nbr),
                                                       FORMS_APX.HIJRI_TEXT(v_bl.mfst_dt), TO_CHAR(v_bl.mfst_type),
                                                       TO_CHAR(v_bl.bl_seq)));
                P_CALL_TARGET := 'REDIRECT';
            END IF;
        ELSE
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_unknown_fun);  -- TMPLT EXECUTE_FUNCTION: code not found
        END IF;
    END CALL_FUNCTION;

    PROCEDURE EXEC_FUNS (FUNCTION_CODE    IN     VARCHAR2,
                         P_PAGE_PK        IN     VARCHAR2,
                         P_RPT_ROW_ID     IN     VARCHAR2,
                         P_JOB_ID         IN     NUMBER,
                         P_CURR_PORT_CD   IN     NUMBER,
                         SSO_APP_USER     IN     VARCHAR2,
                         P_GLOBAL_V_WS_ID IN     VARCHAR2,
                         P_PAYMENT_UPDATE    OUT VARCHAR2,
                         P_MESSAGE           OUT VARCHAR2)
    IS
        v_code    VARCHAR2(50) := UPPER(TRIM(FUNCTION_CODE));
        v_bl      vssl_bls%ROWTYPE := bl_row(P_PAGE_PK);
        v_report  sea_bl_actn_rpts%ROWTYPE := report_row(P_RPT_ROW_ID);
        v_rkey    VARCHAR2(200) := report_key(v_report.port_cd, v_report.rpt_nbr, v_report.rpt_dt, v_report.rpt_type_cd);
        v_confirm VARCHAR2(4000);
        v_same    NUMBER := CASE WHEN P_CURR_PORT_CD = v_bl.port_cd THEN 1 ELSE 0 END;
        PROCEDURE set_report_status (p_status IN NUMBER) IS
        BEGIN
            UPDATE sea_bl_actn_rpts r SET r.rpt_sta = p_status WHERE r.ROWID = CHARTOROWID(EXEC_FUNS.P_RPT_ROW_ID);
        END set_report_status;
        PROCEDURE set_bl (p_pnlty_sta IN NUMBER, p_bl_sta_cd IN NUMBER) IS
        BEGIN
            -- SET_BLOCK_PROPERTY('VSSL_BLS', UPDATE_ALLOWED, TRUE) + :VSSL_BLS.PNLTY_STA / BL_STA_CD + COMMIT
            UPDATE vssl_bls vb SET vb.pnlty_sta = p_pnlty_sta, vb.bl_sta_cd = NVL(p_bl_sta_cd, vb.bl_sta_cd)
             WHERE vb.ROWID = CHARTOROWID(FORMS_APX.ROWID_FROM_URL(EXEC_FUNS.P_PAGE_PK));
        END set_bl;
    BEGIN
        CHECK_FUNCTION(v_code, P_PAGE_PK, P_RPT_ROW_ID, P_JOB_ID, v_confirm);   -- the confirm was answered on the page
        P_PAYMENT_UPDATE := 'N';
        P_MESSAGE := c_msg_saved;
        IF v_code = 'CD5_ACCEPT_RPT' THEN
            add_activity(c_subject_report, 3, v_rkey, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
            set_report_status(2);
        ELSIF v_code = 'CD10_CANCEL_ACCEPT' THEN
            add_activity(c_subject_report, 4, v_rkey, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
            set_report_status(1);
        ELSIF v_code = 'CD15_PAYMT' THEN
            P_PAYMENT_UPDATE := 'Y';                            -- :GLOBAL.PAYMENT_UPDATE := 1, payment fields entrable
            P_MESSAGE := c_msg_enter_payment;
        ELSIF v_code = 'CD20_CANCEL_PAYMT' THEN
            add_activity(c_subject_report, 6, v_rkey, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
            UPDATE sea_bl_actn_rpts r
               SET r.rcpt_nbr = NULL, r.rev_dt = NULL, r.bank_cd = NULL, r.bank_brnch_cd = NULL, r.rpt_sta = 2
             WHERE r.ROWID = CHARTOROWID(EXEC_FUNS.P_RPT_ROW_ID);
        ELSIF v_code = 'APPLY_EXCESS' THEN
            add_activity(c_subject_bl, 37, bl_key(v_bl), P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
            IF v_same = 1 THEN
                update_frames(v_bl, 1, 0, -1);
            END IF;
            set_bl(1, NULL);
        ELSIF v_code = 'APPLY_FULL_SHORT' THEN
            add_activity(c_subject_bl, 38, bl_key(v_bl), P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
            IF v_same = 1 THEN
                update_frames(v_bl, 0, 1, -1);
                set_bl(2, 11);
                updt_cntnr_sta_cd(v_bl);
            ELSE
                set_bl(2, 26);
            END IF;
        ELSIF v_code = 'APPLY_PART_SHORT' THEN
            add_activity(c_subject_bl, 39, bl_key(v_bl), P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
            set_bl(3, NULL);
        ELSIF v_code = 'CANCEL_PNLTY' THEN
            add_activity(c_subject_bl, 40, bl_key(v_bl), P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
            IF v_bl.pnlty_sta = 1 AND v_same = 1 THEN
                update_frames(v_bl, -1, 0, 1);
                set_bl(0, NULL);
            ELSIF v_bl.pnlty_sta = 2 THEN
                IF v_same = 1 THEN
                    update_frames(v_bl, 0, -1, 1);
                    set_bl(0, 1);
                ELSE
                    set_bl(0, 21);
                END IF;
            ELSE
                set_bl(0, NULL);
            END IF;
            -- CLR_BLK('SEA_BL_ACTN_RPTS') + QUERY_STATUS: the (unsaved) report record is only cleared, nothing deleted
        ELSE
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_unknown_fun);
        END IF;
    END EXEC_FUNS;

    -- =========================================================================
    -- PACKAGE VERSION   (SELECT SPSS2400.PKG_VERSION FROM dual;)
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
    -- -- APEX-DA: VSSL_BLS.MFST_NBR.WHEN-VALIDATE-ITEM -> DA "MFST_NBR WHEN-VALIDATE-ITEM": FOS MFST_NBR_WHEN_VALIDATE_ITEM
    --    (P2400_MFST_DT, P2400_MFST_EXISTS); M -> the search dialog 240001 (CALL_MFST_LOV: manifests with that number).
    -- -- APEX-DA: VSSL_BLS.BL_SEQ.WHEN-VALIDATE-ITEM -> DA "BL_SEQ WHEN-VALIDATE-ITEM": FOS BL_SEQ_WHEN_VALIDATE_ITEM, then
    --    Submit EXECUTE_QUERY (P2400_BL_EXISTS = Y). BL_SEQ.KEY-LISTVAL / BL_LOV_BUT / MFST_LOV_BUT / MFST_NBR.KEY-LISTVAL
    --    (CALL_BLS_LOV / CALL_MFST_LOV) = page 0 SEARCH (page 240001).
    -- -- APEX-DA: MFST_NBR / BL_SEQ WHEN-NEW-ITEM-INSTANCE (Make_Field_Entrable BL_SHPMT_GNRL_DESC FALSE / EXECUTE_QUERY)
    --    - BL_SHPMT_GNRL_DESC is never entrable (query-only block); the query runs by the BL_SEQ DA.
    -- -- APEX-DA: ENABLE_PAYMENT_FIELDS / ENABLE_NON_PAYMENT_FIELDS -> Read Only conditions of RCPT_NBR, REV_DT,
    --    NEW_BANK_LOV_BUT (payment open) and RPT_NOTE, PNLTY_FEES (not in payment, report editable).
    -- -- APEX-DA: RPT_DT / REV_DT KEY-LISTVAL / KEY-F4 (INTRFACE.DISP_CALENDAR / DISP_DATE_CON) - Hijri text items with the
    --    placeholder of FORMS_APX.HIJRI_DATE_FORMAT (no calendar, as the other SPSS pages).
END SPSS2400;
/
SHOW ERRORS
