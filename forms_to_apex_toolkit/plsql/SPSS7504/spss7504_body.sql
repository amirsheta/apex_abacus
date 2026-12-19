-- =============================================================================
-- Package body: SPSS7504   (matches spss7504_spec.sql - f345 standard)
-- Source form : SPSS7504.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 002
-- Author      : Claude Code     Created: 2026-12-09
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK (the page commits; Forms COMMIT points are the
--        page requests SAVE / EXECUTE_FUNCTION), parameters named after their binds without I_ / IO_ / O_;
--        inside SQL every parameter is qualified with its member name; identifiers <= 30 bytes; no BOOLEAN in SQL.
-- Import / export: Forms has one copy of every unit per block (SEA_DLVY_ITEMS = import, E_VSLL_BL_ITEMS / *_EXP =
--        export) that differ only in the block whose container key they read. Here one member works on the container
--        (ROWID of VSSL_CNTNRS); p_export = DCLTN_TYPE_CD 3 / 4 picks the Forms variant where they differ.
-- Pending X-ray choice: Forms inserts / deletes the X-ray selection rows without COMMIT while the user ticks
--        CNTNR_SELECT_CHK (and POST-QUERY ticks every selectable container); SAVE / a function commits them, a new
--        declaration rolls them back. APEX cannot keep a transaction between requests: the ticks live in the
--        collection COLLECTION_XRAY_SELECTION and SELECTION_APPLY writes them (spec D1).
-- Layout: CONSTANTS -> PRIVATE HELPERS -> f345 HELPERS -> FORM LEVEL -> BLOCK DCLTN -> SELECTION -> CONTAINER
--         -> FUNCTIONS -> VERSION -> UI LOGIC (comments only).
-- Status: NOT COMPILED.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS7504
AS
    c_activity_object  CONSTANT NUMBER := 18;      -- ACTIVITY.ADD_ACTIVITY(18, 5, <type>, <container key>)
    c_subject_cntnr    CONSTANT NUMBER := 5;
    c_key_date_format  CONSTANT VARCHAR2(30) := 'YYYY/MM/DD HH24:MI:SS';   -- FORM.PRE-FORM NLS_DATE_FORMAT
    c_collection       CONSTANT VARCHAR2(30) := 'COLLECTION_XRAY_SELECTION';

    -- Forms texts (verbatim)
    c_msg_port_required CONSTANT VARCHAR2(200) := 'رمز الجمرك يجب إدخاله';     -- MSGGETTEXT 78 (CIC_AMSG)
    c_msg_status_fk     CONSTANT VARCHAR2(200) := 'هذا Type Name غير موجود';   -- MSGGETTEXT 13 (CIC_AMSG)
    c_msg_agent_error   CONSTANT VARCHAR2(200) := 'خطأ في بيانات الشركة الوسيطة - إستخدم القائمة للإختيار';
    c_msg_import_only   CONSTANT VARCHAR2(200) := 'عفواً لا يمكن التعامل مع بيان صادر';
    c_msg_export_only   CONSTANT VARCHAR2(200) := 'عفواً لا يمكن التعامل مع بيان وارد';
    c_msg_group         CONSTANT VARCHAR2(200) := 'ليس لديك صلاحية التعامل مع حاويات هذا البيان لوجود إختلاف في المجموعة';
    c_msg_released      CONSTANT VARCHAR2(200) := 'لا يمكن اختيار حاوية سبق فسحها';
    c_msg_contractor    CONSTANT VARCHAR2(200) := 'رقم شركة المناولة غير صحيح';
    c_msg_contractor_ok CONSTANT VARCHAR2(200) := 'تم تغيير شركة المناولة';
    c_msg_error         CONSTANT VARCHAR2(200) := 'يوجد خطأ';
    c_msg_print_docs    CONSTANT VARCHAR2(200) := 'لا يمكن الطباعة قبل استلام وثائق البيان';
    c_msg_print_user    CONSTANT VARCHAR2(200) := 'ليس لديك صلاحيات للتعامل مع هذا البيان واستلامه';
    c_msg_activity      CONSTANT VARCHAR2(200) := 'خطأ عند دخول النشاط';
    c_msg_cancel_stop   CONSTANT VARCHAR2(400) := 'تم ايقاف هذا الاختيار ويوجد شاشة بديلة للالغاء<br>'
                                                  || 'نأمل استخدام شاشة إلغاء إختيار حاوية من الفحص-مشرف';
    c_confirm_manual    CONSTANT VARCHAR2(400) := 'لن يسمح بفسح أي من حاويات البيان قبل اختبارها بالأشعة السينية ، هل توافق ؟';
    c_confirm_door      CONSTANT VARCHAR2(400) := 'لن يسمح بفسح أي من حاويات البيان قبل فتح الباب ثم اختبارها بالأشعة السينية ، هل توافق ؟';
    c_confirm_contr     CONSTANT VARCHAR2(400) := 'سيتم تغيير شركة المناولة - هل ترغب في إستكمال ؟';
    c_confirm_cancel    CONSTANT VARCHAR2(400) := 'سيتم االغاء اختيار الوسائل او اليدوي؟';
    -- APEX-only texts (Forms: FRM-40301, LOV_DCLTN.fmx, a disabled menu entry, a form not converted) - review at UAT
    c_msg_no_record     CONSTANT VARCHAR2(200) := 'لا يوجد بيان بهذه البيانات';
    c_msg_many_dcltns   CONSTANT VARCHAR2(200) := 'يوجد أكثر من بيان بهذا الرقم، أدخل تاريخ البيان أو الرقم المبدئي';
    c_msg_key_required  CONSTANT VARCHAR2(200) := 'يجب إدخال الرقم المبدئي أو نوع ورقم البيان';
    c_msg_no_cntnr      CONSTANT VARCHAR2(200) := 'اختر الحاوية أولاً من أصناف البيان';
    c_msg_not_allowed   CONSTANT VARCHAR2(200) := 'لا يمكن تغيير اختيار هذه الحاوية';
    c_msg_fun_disabled  CONSTANT VARCHAR2(200) := 'هذه الوظيفة غير متاحة للبيان أو الحاوية الحالية';
    c_msg_not_converted CONSTANT VARCHAR2(200) := 'هذه الوظيفة تفتح شاشة لم تحول بعد إلى APEX';
    c_msg_no_reasons    CONSTANT VARCHAR2(300) := 'يجب إدخال أسباب الفحص اليدوي للحاوية أولاً (شاشة SPSS7507 لم تحول بعد إلى APEX)';
    c_msg_unknown_fun   CONSTANT VARCHAR2(200) := 'خطأ داخلي في أكواد الوظائف - إتصل بالمساندة الفنية';
    c_msg_done          CONSTANT VARCHAR2(200) := 'تم تنفيذ الوظيفة';

    -- the containers of the declaration (import: delivery items, export: BL items), one row each
    CURSOR cur_containers (p_port_cd IN NUMBER, p_dcltn_isn IN NUMBER, p_export IN NUMBER) IS
        SELECT DISTINCT vc.ROWID AS row_id
          FROM sea_dlvy_orders sdo, sea_dlvy_items sdi, vssl_bl_items vbi, vssl_cntnrs vc
         WHERE p_export = 0 AND sdo.port_cd = p_port_cd AND sdo.dcltn_isn = p_dcltn_isn
           AND sdi.port_cd = sdo.port_cd AND sdi.shpg_agnt_nbr = sdo.shpg_agnt_nbr AND sdi.do_nbr = sdo.do_nbr
           AND sdi.do_iss_dt = sdo.do_iss_dt
           AND vbi.port_cd = sdi.mfst_port_cd AND vbi.mfst_type = sdi.mfst_type AND vbi.mfst_nbr = sdi.mfst_nbr
           AND vbi.mfst_dt = sdi.mfst_dt AND vbi.bl_seq = sdi.bl_seq AND vbi.item_seq = sdi.item_seq
           AND vc.port_cd = vbi.port_cd AND vc.mfst_type = vbi.mfst_type AND vc.mfst_nbr = vbi.mfst_nbr
           AND vc.mfst_dt = vbi.mfst_dt AND vc.cntnr_seq = vbi.cntnr_seq
        UNION
        SELECT DISTINCT vc.ROWID AS row_id
          FROM vssl_bls vb, vssl_bl_items vbi, vssl_cntnrs vc
         WHERE p_export = 1 AND vb.port_cd = p_port_cd AND vb.dcltn_isn = p_dcltn_isn
           AND vbi.port_cd = vb.port_cd AND vbi.mfst_type = vb.mfst_type AND vbi.mfst_nbr = vb.mfst_nbr
           AND vbi.mfst_dt = vb.mfst_dt AND vbi.bl_seq = vb.bl_seq
           AND vc.port_cd = vbi.port_cd AND vc.mfst_type = vbi.mfst_type AND vc.mfst_nbr = vbi.mfst_nbr
           AND vc.mfst_dt = vbi.mfst_dt AND vc.cntnr_seq = vbi.cntnr_seq;

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================

    -- ACTIVITY.ADD_ACTIVITY of CIC_LIB.pld -> ACTIVITY_DB with the f345 items (as SPSS7502)
    PROCEDURE add_activity (p_object       IN NUMBER,
                            p_subject      IN NUMBER,
                            p_type         IN NUMBER,
                            p_key          IN VARCHAR2,
                            p_curr_port_cd IN NUMBER,
                            p_user_id      IN VARCHAR2,
                            p_ws_id        IN VARCHAR2)
    IS
        v_msg VARCHAR2(2000);
    BEGIN
        IF activity_db.add_activity(p_object, p_subject, p_type, p_key, p_curr_port_cd, p_user_id, p_ws_id, v_msg) = 0 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(NVL(v_msg, c_msg_activity));
        END IF;
    END add_activity;

    PROCEDURE add_message (p_message IN OUT VARCHAR2, p_text IN VARCHAR2)
    IS
    BEGIN
        IF p_text IS NOT NULL THEN
            p_message := SUBSTR(CASE WHEN p_message IS NOT NULL THEN p_message || '<br>' END
                                || APEX_ESCAPE.HTML(p_text), 1, 4000);
        END IF;
    END add_message;

    FUNCTION dcltn_row (p_page_pk IN VARCHAR2) RETURN declarations%ROWTYPE
    IS
        v_row declarations%ROWTYPE;
    BEGIN
        IF p_page_pk IS NOT NULL THEN
            SELECT d.* INTO v_row FROM declarations d WHERE d.ROWID = CHARTOROWID(FORMS_APX.ROWID_FROM_URL(p_page_pk));
        END IF;
        RETURN v_row;
    EXCEPTION
        WHEN NO_DATA_FOUND OR VALUE_ERROR OR SYS_INVALID_ROWID THEN
            RETURN v_row;
    END dcltn_row;

    FUNCTION cntnr_row (p_cntnr_pk IN VARCHAR2) RETURN vssl_cntnrs%ROWTYPE
    IS
        v_row vssl_cntnrs%ROWTYPE;
    BEGIN
        IF p_cntnr_pk IS NOT NULL THEN
            SELECT vc.* INTO v_row FROM vssl_cntnrs vc WHERE vc.ROWID = CHARTOROWID(FORMS_APX.ROWID_FROM_URL(p_cntnr_pk));
        END IF;
        RETURN v_row;
    EXCEPTION
        WHEN NO_DATA_FOUND OR VALUE_ERROR OR SYS_INVALID_ROWID THEN
            RETURN v_row;
    END cntnr_row;

    FUNCTION cntnr_key (p_vc IN vssl_cntnrs%ROWTYPE) RETURN VARCHAR2
    IS
    BEGIN
        RETURN p_vc.port_cd || '!' || p_vc.mfst_type || '!' || p_vc.mfst_nbr || '!'
               || TO_CHAR(p_vc.mfst_dt, c_key_date_format) || '!' || p_vc.cntnr_seq;
    END cntnr_key;

    -- DECLARATIONS.DCLTN_TYPE_CD 3 / 4 = export (the *_EXP / E_* units of the form)
    FUNCTION is_export (p_d IN declarations%ROWTYPE) RETURN BOOLEAN
    IS
    BEGIN
        RETURN p_d.dcltn_type_cd IN (3, 4);
    END is_export;

    -- MFST_TYPE written by the import units (SELECT_CNTNR / SELECT_MANUAL_CNTNR: 1) and the export ones (the item)
    FUNCTION insert_mfst_type (p_vc IN vssl_cntnrs%ROWTYPE, p_export IN BOOLEAN) RETURN NUMBER
    IS
    BEGIN
        RETURN CASE WHEN p_export THEN p_vc.mfst_type ELSE 1 END;
    END insert_mfst_type;

    -- FORM WHEN-NEW-FORM-INSTANCE :PARAMETER.P_LCL_NSP_BY_DCLN_DT (customs setting, mask as Forms 'YYYY-MM-MI')
    FUNCTION local_inspection_date RETURN DATE
    IS
    BEGIN
        RETURN TO_DATE(NVL(gnrl.get_customs_setting('LCL_NSP_BY_DCLN_DT', 18), '1450-01-01'), 'YYYY-MM-MI');
    EXCEPTION
        WHEN OTHERS THEN
            RETURN TO_DATE('1450-01-01', 'YYYY-MM-MI');
    END local_inspection_date;

    -- the inspection rows of the container are read for this declaration only (DCLTN_DT >= P_LCL_NSP_BY_DCLN_DT)
    FUNCTION by_declaration (p_d IN declarations%ROWTYPE) RETURN NUMBER
    IS
    BEGIN
        RETURN CASE WHEN p_d.dcltn_dt >= local_inspection_date THEN 1 ELSE 0 END;
    END by_declaration;

    FUNCTION next_action_seq (p_vc IN vssl_cntnrs%ROWTYPE, p_mfst_type IN NUMBER) RETURN NUMBER
    IS
        v_seq NUMBER;
    BEGIN
        SELECT NVL(MAX(ci.inspct_actn_seq) + 1, 1) INTO v_seq FROM vssl_cntnr_inspcts ci
         WHERE ci.port_cd = p_vc.port_cd AND ci.mfst_type = p_mfst_type AND ci.mfst_nbr = p_vc.mfst_nbr
           AND ci.mfst_dt = p_vc.mfst_dt AND ci.cntnr_seq = p_vc.cntnr_seq;
        RETURN v_seq;
    END next_action_seq;

    -- count of the inspection rows of the container that match an action / result / status (NULL = any)
    FUNCTION inspection_count (p_vc     IN vssl_cntnrs%ROWTYPE,
                               p_actn   IN NUMBER,
                               p_result IN NUMBER,
                               p_status IN NUMBER DEFAULT NULL) RETURN NUMBER
    IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_count FROM vssl_cntnr_inspcts ci
         WHERE ci.port_cd = p_vc.port_cd AND ci.mfst_type = p_vc.mfst_type AND ci.mfst_nbr = p_vc.mfst_nbr
           AND ci.mfst_dt = p_vc.mfst_dt AND ci.cntnr_seq = p_vc.cntnr_seq
           AND (p_actn IS NULL OR ci.inspct_actn_cd = p_actn)
           AND (p_result IS NULL OR ci.inspct_result_cd = p_result)
           AND (p_status IS NULL OR ci.inspct_sta_cd = p_status);
        RETURN v_count;
    END inspection_count;

    -- the last inspection row of the container (Check_manual_* / CANCEL_MANUAL_ISD); p_dcltn_only = 1 adds DCLTN_ISN
    PROCEDURE last_inspection (p_vc          IN  vssl_cntnrs%ROWTYPE,
                               p_dcltn_isn   IN  NUMBER,
                               p_dcltn_only  IN  NUMBER,
                               p_actn        OUT NUMBER,
                               p_result      OUT NUMBER,
                               p_auto_select OUT NUMBER,
                               p_seq         OUT NUMBER)
    IS
    BEGIN
        SELECT ci.inspct_actn_cd, ci.inspct_result_cd, ci.auto_select_flag, ci.inspct_actn_seq
          INTO p_actn, p_result, p_auto_select, p_seq
          FROM vssl_cntnr_inspcts ci
         WHERE ci.port_cd = p_vc.port_cd AND ci.mfst_type = p_vc.mfst_type AND ci.mfst_nbr = p_vc.mfst_nbr
           AND ci.mfst_dt = p_vc.mfst_dt AND ci.cntnr_seq = p_vc.cntnr_seq
           AND (p_dcltn_only = 0 OR ci.dcltn_isn = p_dcltn_isn)
           AND ci.inspct_actn_seq = (SELECT MAX(c2.inspct_actn_seq) FROM vssl_cntnr_inspcts c2
                                      WHERE c2.port_cd = p_vc.port_cd AND c2.mfst_type = p_vc.mfst_type
                                        AND c2.mfst_nbr = p_vc.mfst_nbr AND c2.mfst_dt = p_vc.mfst_dt
                                        AND c2.cntnr_seq = p_vc.cntnr_seq);
    EXCEPTION
        WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
            p_actn := NULL; p_result := NULL; p_auto_select := NULL; p_seq := NULL;
    END last_inspection;

    -- PU ALLOWED_SPRT_USER
    FUNCTION allowed_support_user (p_user_id IN VARCHAR2) RETURN BOOLEAN
    IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_count FROM sc_port_setting sps
         WHERE sps.sysobj_id = 18 AND sps.var_name = 'XRAY_SUPPORT_USERS' AND sps.var_value LIKE '%' || p_user_id || '%';
        RETURN v_count > 0;
    END allowed_support_user;

    -- PU GET_USER_GROUP / GET_DCLTN_GROUP: TRUE when the user is not in the group of the declaration
    FUNCTION other_group (p_port_cd IN NUMBER, p_user_id IN VARCHAR2, p_dcltn_isn IN NUMBER) RETURN BOOLEAN
    IS
        v_user_grp  NUMBER;
        v_dcltn_grp NUMBER;
    BEGIN
        BEGIN
            SELECT ig.grp_id INTO v_user_grp FROM insptr_grps ig
             WHERE ig.port_cd = p_port_cd AND ig.user_id = p_user_id AND ig.rec_status = 1;
        EXCEPTION
            WHEN OTHERS THEN v_user_grp := NULL;
        END;
        BEGIN
            SELECT d.group_id INTO v_dcltn_grp FROM declarations d WHERE d.port_cd = p_port_cd AND d.dcltn_isn = p_dcltn_isn;
        EXCEPTION
            WHEN OTHERS THEN v_dcltn_grp := NULL;
        END;
        RETURN v_user_grp IS NULL OR v_dcltn_grp IS NULL OR v_user_grp <> v_dcltn_grp;
    END other_group;

    -- PU CAN_SELECT_CNTNR / CAN_SELECT_CNTNR_EXP (1 = the container may be chosen)
    FUNCTION can_select_container (p_vc IN vssl_cntnrs%ROWTYPE, p_new_sta_cd IN NUMBER) RETURN NUMBER
    IS
        v_count NUMBER;
    BEGIN
        IF p_new_sta_cd = 9 THEN
            RETURN 0;
        END IF;
        IF p_new_sta_cd = 5 THEN
            SELECT COUNT(*) INTO v_count FROM dcltn_gate_trans dgt, sea_dlvy_items sdi, vssl_bl_items vbi
             WHERE sdi.port_cd = dgt.port_cd AND sdi.shpg_agnt_nbr = dgt.sea_shpg_agnt_nbr AND sdi.do_nbr = dgt.sea_dlvy_nbr
               AND sdi.do_iss_dt = dgt.sea_dlvy_dt AND sdi.prcsd_item_seq = dgt.sea_item_seq
               AND vbi.port_cd = sdi.mfst_port_cd AND vbi.mfst_type = sdi.mfst_type AND vbi.mfst_nbr = sdi.mfst_nbr
               AND vbi.mfst_dt = sdi.mfst_dt AND vbi.bl_seq = sdi.bl_seq AND vbi.item_seq = sdi.item_seq
               AND vbi.port_cd = p_vc.port_cd AND vbi.mfst_type = p_vc.mfst_type AND vbi.mfst_nbr = p_vc.mfst_nbr
               AND vbi.mfst_dt = p_vc.mfst_dt AND vbi.cntnr_seq = p_vc.cntnr_seq;
            IF v_count > 0 THEN
                RETURN 0;
            END IF;
            SELECT COUNT(*) INTO v_count FROM dcltn_gate_trans dgt, sea_dlvy_orders sdo, sea_dlvy_items sdi, vssl_bl_items vbi
             WHERE sdo.port_cd = dgt.port_cd AND sdo.shpg_agnt_nbr = dgt.sea_shpg_agnt_nbr AND sdo.do_nbr = dgt.sea_dlvy_nbr
               AND sdo.do_iss_dt = dgt.sea_dlvy_dt AND dgt.dgt_type = 2
               AND sdo.port_cd = sdi.port_cd AND sdo.shpg_agnt_nbr = sdi.shpg_agnt_nbr AND sdo.do_nbr = sdi.do_nbr
               AND sdo.do_iss_dt = sdi.do_iss_dt
               AND vbi.port_cd = sdi.mfst_port_cd AND vbi.mfst_type = sdi.mfst_type AND vbi.mfst_nbr = sdi.mfst_nbr
               AND vbi.mfst_dt = sdi.mfst_dt AND vbi.bl_seq = sdi.bl_seq AND vbi.item_seq = sdi.item_seq
               AND vbi.port_cd = p_vc.port_cd AND vbi.mfst_type = p_vc.mfst_type AND vbi.mfst_nbr = p_vc.mfst_nbr
               AND vbi.mfst_dt = p_vc.mfst_dt AND vbi.cntnr_seq = p_vc.cntnr_seq;
            IF v_count > 0 THEN
                RETURN 0;
            END IF;
        END IF;
        RETURN 1;
    END can_select_container;

    -- SEA_DLVY_ITEMS / E_VSLL_BL_ITEMS POST-QUERY: the X-ray selection of the container exists in the database
    FUNCTION xray_selected (p_vc IN vssl_cntnrs%ROWTYPE, p_export IN BOOLEAN) RETURN BOOLEAN
    IS
        v_count NUMBER;
    BEGIN
        IF p_export THEN
            SELECT COUNT(*) INTO v_count FROM vssl_cntnr_inspcts ci
             WHERE ci.port_cd = p_vc.port_cd AND ci.mfst_type = p_vc.mfst_type AND ci.mfst_nbr = p_vc.mfst_nbr
               AND ci.mfst_dt = p_vc.mfst_dt AND ci.cntnr_seq = p_vc.cntnr_seq AND ci.inspct_sta_cd = 1
               AND ci.inspct_actn_cd = 5
               AND (ci.inspct_result_cd NOT IN (8, 7) OR (ci.inspct_result_cd = 8 AND ci.auto_select_flag IS NOT NULL));
        ELSE
            SELECT COUNT(*) INTO v_count FROM vssl_cntnr_inspcts ci
             WHERE ci.port_cd = p_vc.port_cd AND ci.mfst_type = p_vc.mfst_type AND ci.mfst_nbr = p_vc.mfst_nbr
               AND ci.mfst_dt = p_vc.mfst_dt AND ci.cntnr_seq = p_vc.cntnr_seq AND ci.inspct_sta_cd = 1
               AND ((ci.inspct_actn_cd = 5 AND ci.inspct_result_cd = 9)
                    OR (ci.inspct_actn_cd = 5 AND ci.inspct_result_cd = 8 AND ci.auto_select_flag IS NOT NULL
                        AND ci.dcltn_isn IS NULL));
        END IF;
        RETURN v_count > 0;
    END xray_selected;

    -- SEA_DLVY_ITEMS / E_VSLL_BL_ITEMS POST-QUERY: SET_ITEM_INSTANCE_PROPERTY(CNTNR_SELECT_CHK, UPDATE_ALLOWED)
    FUNCTION selection_allowed (p_d          IN declarations%ROWTYPE,
                                p_vc         IN vssl_cntnrs%ROWTYPE,
                                p_export     IN BOOLEAN,
                                p_selected   IN BOOLEAN,
                                p_new_sta_cd IN NUMBER,
                                p_oprtn_mode IN NUMBER,
                                p_user_id    IN VARCHAR2) RETURN BOOLEAN
    IS
        v_dcltn_only NUMBER := by_declaration(p_d);
        v_count      NUMBER;
        v_user_id    VARCHAR2(200);
        v_clrnc_nbr  NUMBER;
        v_clrnc_dt   DATE;
        v_export     NUMBER := CASE WHEN p_export THEN 1 ELSE 0 END;
    BEGIN
        IF p_vc.cntnr_seq IS NULL THEN
            RETURN FALSE;
        END IF;
        -- storage location 1: CAN_SELECT_DEPOSIT_CNTNR always returns 1 in the form (no check)
        SELECT COUNT(*) INTO v_count FROM vssl_cntnr_inspcts ci
         WHERE ci.port_cd = p_vc.port_cd AND ci.mfst_type = p_vc.mfst_type AND ci.mfst_nbr = p_vc.mfst_nbr
           AND ci.mfst_dt = p_vc.mfst_dt AND ci.cntnr_seq = p_vc.cntnr_seq AND ci.inspct_sta_cd = 1
           AND ci.inspct_actn_cd = 5 AND ci.inspct_result_cd IN (8, 7)
           AND (v_export = 1 OR v_dcltn_only = 0 OR ci.dcltn_isn = p_d.dcltn_isn);
        IF v_count > 0 THEN
            RETURN FALSE;
        END IF;
        SELECT COUNT(*) INTO v_count FROM vssl_cntnr_inspcts ci
         WHERE ci.port_cd = p_vc.port_cd AND ci.mfst_type = p_vc.mfst_type AND ci.mfst_nbr = p_vc.mfst_nbr
           AND ci.mfst_dt = p_vc.mfst_dt AND ci.cntnr_seq = p_vc.cntnr_seq AND ci.inspct_sta_cd = 1
           AND ci.inspct_actn_cd <> 5;
        IF v_count > 0 THEN
            RETURN FALSE;
        END IF;
        IF p_selected THEN
            IF p_new_sta_cd IN (4, 5, 9) AND NOT allowed_support_user(p_user_id) THEN
                RETURN FALSE;
            END IF;
        ELSIF can_select_container(p_vc, p_new_sta_cd) = 0 AND NOT allowed_support_user(p_user_id) THEN
            RETURN FALSE;
        END IF;
        IF p_oprtn_mode = 2 THEN                                -- supervisor of a group (module 5932)
            SELECT MAX(ci.user_id), COUNT(*) INTO v_user_id, v_count FROM vssl_cntnr_inspcts ci
             WHERE ci.port_cd = p_vc.port_cd AND ci.mfst_type = p_vc.mfst_type AND ci.mfst_nbr = p_vc.mfst_nbr
               AND ci.mfst_dt = p_vc.mfst_dt AND ci.cntnr_seq = p_vc.cntnr_seq AND ci.inspct_sta_cd = 1
               AND ci.inspct_actn_cd = 5;
            IF v_count > 0 AND v_user_id <> p_user_id THEN
                RETURN FALSE;
            END IF;
            IF other_group(p_d.port_cd, p_user_id, p_d.dcltn_isn) THEN
                RETURN FALSE;
            END IF;
        END IF;
        v_clrnc_nbr := p_d.clrnc_nbr;
        v_clrnc_dt := p_d.clrnc_dt;
        IF p_selected THEN
            IF v_clrnc_nbr IS NOT NULL AND v_clrnc_dt IS NOT NULL AND NOT allowed_support_user(p_user_id) THEN
                RETURN FALSE;
            END IF;
        ELSIF can_select_container(p_vc, p_new_sta_cd) = 0 AND NOT allowed_support_user(p_user_id) THEN
            RETURN FALSE;
        END IF;
        RETURN NVL(p_vc.shpmt_type_cd, 0) <> 2;                -- shipment type 2: not chosen (POST-QUERY)
    END selection_allowed;

    -- the collection row of a container (0 = none)
    FUNCTION selection_seq (p_cntnr_pk IN VARCHAR2) RETURN NUMBER
    IS
        v_seq NUMBER;
    BEGIN
        SELECT MAX(ac.seq_id) INTO v_seq FROM apex_collections ac
         WHERE ac.collection_name = c_collection AND ac.c001 = FORMS_APX.ROWID_FROM_URL(p_cntnr_pk);
        RETURN NVL(v_seq, 0);
    END selection_seq;

    -- PU SEND_DECINI_SINGLE_CNTNR (LINK_PC_IMPORT, not for the statuses 4 / 5 / 9)
    PROCEDURE send_decini_single_cntnr (p_d            IN declarations%ROWTYPE,
                                        p_curr_port_cd IN NUMBER,
                                        p_user_id      IN VARCHAR2,
                                        p_ws_id        IN VARCHAR2)
    IS
    BEGIN
        IF NVL(gnrl.get_customs_setting('LINK_PC_IMPORT', 21), 0) = 0 OR p_d.dcltn_sta_cd IN (4, 5, 9) THEN
            RETURN;
        END IF;
        edi_trg.database_xml_create(1, 'IDEC_MSG.DecIni', 'DatabaseDecInspect', 'DEC', 'DECLARATIONS', p_d.dcltn_isn);
        add_activity(21, 1, 166, p_d.port_cd || '!' || p_d.dcltn_isn, p_curr_port_cd, p_user_id, p_ws_id);
    END send_decini_single_cntnr;

    -- PU CHK_NEED_SEND_CNTNR_INI + SEND_CNTNR_UPDATE_INI
    PROCEDURE send_cntnr_update_ini (p_d                IN declarations%ROWTYPE,
                                     p_vc               IN vssl_cntnrs%ROWTYPE,
                                     p_port_cntrctr_cd  IN NUMBER,
                                     p_user_id          IN VARCHAR2,
                                     p_new_inspect_type IN NUMBER)
    IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_count FROM msg_hdrs mh
         WHERE mh.port_cd = p_d.port_cd AND mh.dcltn_isn = p_d.dcltn_isn AND mh.msg_type = 'DECINI'
           AND mh.port_cntrctr_cd = p_port_cntrctr_cd;
        IF v_count = 0 OR NVL(gnrl.get_customs_setting('LINK_PC_IMPORT', 21), 0) = 0 OR p_d.dcltn_sta_cd IN (4, 5, 9) THEN
            RETURN;
        END IF;
        edi_trg.database_xml_create(8, 'IDEC_MSG.DecIni', 'DatabaseDecInspectCntnrIni', 'DEC', 'DECLARATIONS',
                                    p_d.dcltn_isn, p_user_id, p_vc.port_cd, 1, p_vc.mfst_nbr,
                                    TO_CHAR(p_vc.mfst_dt, 'YYYY-MM-DD HH24:MI:SS'), p_vc.cntnr_seq, p_new_inspect_type);
    END send_cntnr_update_ini;

    -- =========================================================================
    -- f345 HELPERS
    -- =========================================================================
    PROCEDURE P0_PAGE_PK_CHECK (P_PAGE_PK IN OUT VARCHAR2)
    IS
    BEGIN
        IF dcltn_row(P0_PAGE_PK_CHECK.P_PAGE_PK).dcltn_isn IS NULL THEN
            P_PAGE_PK := NULL;
        ELSE
            P_PAGE_PK := FORMS_APX.ROWID_FROM_URL(P0_PAGE_PK_CHECK.P_PAGE_PK);
        END IF;
    END P0_PAGE_PK_CHECK;

    PROCEDURE CNTNR_PK_CHECK (P_PAGE_PK  IN     VARCHAR2,
                              P_CNTNR_PK IN OUT VARCHAR2)
    IS
    BEGIN
        IF dcltn_row(CNTNR_PK_CHECK.P_PAGE_PK).dcltn_isn IS NULL OR selection_seq(CNTNR_PK_CHECK.P_CNTNR_PK) = 0 THEN
            P_CNTNR_PK := NULL;                                -- not a container of the declaration shown
        ELSE
            P_CNTNR_PK := FORMS_APX.ROWID_FROM_URL(CNTNR_PK_CHECK.P_CNTNR_PK);
        END IF;
    END CNTNR_PK_CHECK;

    -- =========================================================================
    -- FORM LEVEL
    -- =========================================================================
    PROCEDURE PARAMETERS_ENTRY (P_DCLTN_ISN     IN     NUMBER,
                                P_CURR_PORT_CD  IN     NUMBER,
                                P_PAGE_PK          OUT VARCHAR2,
                                P_CNTNR_PK         OUT VARCHAR2)
    IS
    BEGIN
        P_CNTNR_PK := NULL;
        SELECT TRANSLATE(ROWIDTOCHAR(d.ROWID), '+/', '-_') INTO PARAMETERS_ENTRY.P_PAGE_PK
          FROM declarations d
         WHERE d.port_cd = PARAMETERS_ENTRY.P_CURR_PORT_CD AND d.dcltn_isn = PARAMETERS_ENTRY.P_DCLTN_ISN;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            P_PAGE_PK := NULL;
    END PARAMETERS_ENTRY;

    FUNCTION LOCAL_INSPECTION_DATE_TEXT
       RETURN VARCHAR2
    IS
    BEGIN
        RETURN TO_CHAR(local_inspection_date, 'YYYY-MM-DD HH24:MI:SS');
    END LOCAL_INSPECTION_DATE_TEXT;

    -- =========================================================================
    -- BLOCK DCLTN
    -- =========================================================================
    FUNCTION PORT_CD4_VALIDATION (P_PORT_CD4 IN NUMBER)
       RETURN VARCHAR2
    IS
        v_count NUMBER;
    BEGIN
        IF P_PORT_CD4 IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(sp.port_cd) INTO v_count FROM sd_ports sp
         WHERE sp.port_cd = PORT_CD4_VALIDATION.P_PORT_CD4 AND sp.port_status = 1;
        IF v_count = 0 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 200);
        END IF;
        RETURN NULL;
    END PORT_CD4_VALIDATION;

    FUNCTION DCLTN_DT_VALIDATION (P_DCLTN_DT IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        RETURN FORMS_APX.HIJRI_DATE_ERROR(P_DCLTN_DT);
    END DCLTN_DT_VALIDATION;

    PROCEDURE DCLTN_EXECUTE_QUERY (P_PORT_CD4      IN     NUMBER,
                                   P_DCLTN_ISN2    IN     NUMBER,
                                   P_DCLTN_TYPE_CD IN     NUMBER,
                                   P_DCLTN_NBR     IN     NUMBER,
                                   P_DCLTN_DT      IN     VARCHAR2,
                                   P_DCLTN_MODE    IN     NUMBER,
                                   P_PAGE_PK          OUT VARCHAR2,
                                   P_CNTNR_PK         OUT VARCHAR2)
    IS
        v_dt      DATE := FORMS_APX.HIJRI_TEXT_TO_DATE(P_DCLTN_DT);
        v_count   NUMBER;
        v_type_cd NUMBER;
    BEGIN
        P_PAGE_PK := NULL;
        P_CNTNR_PK := NULL;
        IF P_PORT_CD4 IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_port_required);
        END IF;
        FORMS_APX.CHECK_ERROR(PORT_CD4_VALIDATION(P_PORT_CD4));
        IF P_DCLTN_ISN2 IS NULL AND (P_DCLTN_TYPE_CD IS NULL OR P_DCLTN_NBR IS NULL) THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_key_required);
        END IF;
        SELECT COUNT(*), MAX(d.dcltn_type_cd) INTO v_count, v_type_cd FROM declarations d
         WHERE d.port_cd = DCLTN_EXECUTE_QUERY.P_PORT_CD4
           AND (DCLTN_EXECUTE_QUERY.P_DCLTN_ISN2 IS NOT NULL AND d.dcltn_isn = DCLTN_EXECUTE_QUERY.P_DCLTN_ISN2
                OR DCLTN_EXECUTE_QUERY.P_DCLTN_ISN2 IS NULL AND d.dcltn_type_cd = DCLTN_EXECUTE_QUERY.P_DCLTN_TYPE_CD
                   AND d.dcltn_nbr = DCLTN_EXECUTE_QUERY.P_DCLTN_NBR)
           AND (v_dt IS NULL OR TRUNC(d.dcltn_dt) = TRUNC(v_dt));
        IF v_count = 0 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_record);
        ELSIF v_count > 1 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_many_dcltns);     -- Forms: PU DECLTN_LOV (LOV_DCLTN.fmx), spec D2
        END IF;
        -- DCLTN.POST-QUERY: an export declaration in import mode (and the reverse) is cleared with a message
        IF NVL(P_DCLTN_MODE, 1) = 2 AND v_type_cd IN (1, 2) THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_export_only);
        ELSIF NVL(P_DCLTN_MODE, 1) <> 2 AND v_type_cd IN (3, 4) THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_import_only);
        END IF;
        SELECT TRANSLATE(ROWIDTOCHAR(d.ROWID), '+/', '-_') INTO DCLTN_EXECUTE_QUERY.P_PAGE_PK FROM declarations d
         WHERE d.port_cd = DCLTN_EXECUTE_QUERY.P_PORT_CD4
           AND (DCLTN_EXECUTE_QUERY.P_DCLTN_ISN2 IS NOT NULL AND d.dcltn_isn = DCLTN_EXECUTE_QUERY.P_DCLTN_ISN2
                OR DCLTN_EXECUTE_QUERY.P_DCLTN_ISN2 IS NULL AND d.dcltn_type_cd = DCLTN_EXECUTE_QUERY.P_DCLTN_TYPE_CD
                   AND d.dcltn_nbr = DCLTN_EXECUTE_QUERY.P_DCLTN_NBR)
           AND (v_dt IS NULL OR TRUNC(d.dcltn_dt) = TRUNC(v_dt));
    END DCLTN_EXECUTE_QUERY;

    FUNCTION GET_ORG_DCLTN_STATUS (P_PORT_CD   IN NUMBER,
                                   P_DCLTN_ISN IN NUMBER)
       RETURN NUMBER
    IS
        v_sta_cd     NUMBER;
        v_type_cd    NUMBER;
        v_sta_cd_org NUMBER;
    BEGIN
        BEGIN
            SELECT d.dcltn_sta_cd, d.dcltn_type_cd INTO v_sta_cd, v_type_cd FROM declarations d
             WHERE d.port_cd = GET_ORG_DCLTN_STATUS.P_PORT_CD AND d.dcltn_isn = GET_ORG_DCLTN_STATUS.P_DCLTN_ISN;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                RETURN NULL;
        END;
        IF NOT (v_type_cd IN (1, 2) AND v_sta_cd = 6) AND NOT (v_type_cd IN (3, 4, 5, 6) AND v_sta_cd = 8) THEN
            v_sta_cd_org := v_sta_cd;
        ELSE
            BEGIN   -- Forms: ROWNUM = 1 before ORDER BY (kept)
                SELECT ds.dcltn_sta_cd INTO v_sta_cd_org FROM dcltn_suspns ds
                 WHERE ds.port_cd = GET_ORG_DCLTN_STATUS.P_PORT_CD AND ds.dcltn_isn = GET_ORG_DCLTN_STATUS.P_DCLTN_ISN
                   AND ROWNUM = 1;
            EXCEPTION
                WHEN NO_DATA_FOUND THEN NULL;
            END;
        END IF;
        RETURN v_sta_cd_org;
    END GET_ORG_DCLTN_STATUS;

    PROCEDURE DCLTN_POST_QUERY (P_PAGE_PK              IN     VARCHAR2,
                                P_USER_TYPE            IN     NUMBER,
                                P_L_SDP_PORT_NAME         OUT VARCHAR2,
                                P_NEW_DCLTN_STA_CD        OUT NUMBER,
                                P_NEW_DCLTN_STA_DESC      OUT VARCHAR2,
                                P_L_DCLTNT_TYPE_NAME      OUT VARCHAR2,
                                P_L_IMP_ARBC_IMPR_NAME    OUT VARCHAR2,
                                P_PORT_CNTRCTR_CD         OUT NUMBER,
                                P_PORT_CNTRCTR_ANAME      OUT VARCHAR2,
                                P_DSCHRG_AREA_CD          OUT NUMBER,
                                P_MESSAGE              IN OUT VARCHAR2)
    IS
        v_d           declarations%ROWTYPE := dcltn_row(P_PAGE_PK);
        v_return_code NUMBER;
        v_return_msg  VARCHAR2(32000);
        v_color       NUMBER;
    BEGIN
        IF v_d.dcltn_isn IS NULL THEN
            RETURN;
        END IF;
        BEGIN
            SELECT sp.port_name INTO DCLTN_POST_QUERY.P_L_SDP_PORT_NAME FROM sd_ports sp WHERE sp.port_cd = v_d.port_cd;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN NULL;
        END;
        P_NEW_DCLTN_STA_CD := GET_ORG_DCLTN_STATUS(v_d.port_cd, v_d.dcltn_isn);
        BEGIN   -- PU GET_DCLTN_STATUS_DESC
            SELECT ds.dcltn_sta_desc INTO DCLTN_POST_QUERY.P_NEW_DCLTN_STA_DESC FROM dcltn_status ds
             WHERE ds.dcltn_type_cd = v_d.dcltn_type_cd AND ds.dcltn_sta_cd = DCLTN_POST_QUERY.P_NEW_DCLTN_STA_CD;
        EXCEPTION
            WHEN OTHERS THEN NULL;
        END;
        BEGIN   -- CGFK$QRY_DCLTN_DCLTN_STATUS_FK (type name)
            SELECT dt.type_name INTO DCLTN_POST_QUERY.P_L_DCLTNT_TYPE_NAME FROM dcltn_types dt
             WHERE dt.type_id = v_d.dcltn_type_cd;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                add_message(P_MESSAGE, c_msg_status_fk);
        END;
        BEGIN   -- CGFK$QRY_DCLTN_DCLTN_AGNT_IMPR
            SELECT imp.arbc_impr_name INTO DCLTN_POST_QUERY.P_L_IMP_ARBC_IMPR_NAME FROM importers imp
             WHERE imp.port_cd = v_d.port_cd AND imp.impr_nbr = v_d.agent_nbr;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                IF v_d.agent_nbr IS NOT NULL THEN
                    add_message(P_MESSAGE, c_msg_agent_error);
                END IF;
        END;
        BEGIN   -- the handling company of the delivery order
            SELECT sdo.port_cntrctr_cd, sdo.dschrg_area_cd INTO DCLTN_POST_QUERY.P_PORT_CNTRCTR_CD,
                   DCLTN_POST_QUERY.P_DSCHRG_AREA_CD
              FROM sea_dlvy_orders sdo WHERE sdo.port_cd = v_d.port_cd AND sdo.dcltn_isn = v_d.dcltn_isn;
            IF P_PORT_CNTRCTR_CD IS NOT NULL THEN
                SELECT pc.port_cntrctr_aname INTO DCLTN_POST_QUERY.P_PORT_CNTRCTR_ANAME FROM port_contractors pc
                 WHERE pc.port_cntrctr_cd = DCLTN_POST_QUERY.P_PORT_CNTRCTR_CD;
            END IF;
        EXCEPTION
            WHEN OTHERS THEN NULL;
        END;
        IF NVL(P_USER_TYPE, 0) <> 3 THEN   -- SAS risk engine alerts (INTRFACE.FLASH_ALERT -> page message)
            BEGIN
                sas_utl.get_sas_messages(v_d.port_cd, NULL, NULL, v_d.dcltn_isn, 1, 20, v_return_code, v_return_msg, v_color);
                IF v_return_code = 1 THEN
                    add_message(P_MESSAGE, 'تنبيهات محرك المخاطر: الرقم المبدئي :' || v_d.dcltn_isn || ' رقم البيان: '
                                           || v_d.dcltn_nbr || ' ' || SUBSTR(v_return_msg, 1, 3000));
                END IF;
            EXCEPTION
                WHEN OTHERS THEN NULL;
            END;
        END IF;
    END DCLTN_POST_QUERY;

    FUNCTION PORT_CNTRCTR_CD_VALIDATION (P_PORT_CNTRCTR_CD IN NUMBER)
       RETURN VARCHAR2
    IS
        v_count NUMBER;
    BEGIN
        IF P_PORT_CNTRCTR_CD IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(*) INTO v_count FROM port_contractors pc
         WHERE pc.port_cntrctr_cd = PORT_CNTRCTR_CD_VALIDATION.P_PORT_CNTRCTR_CD;
        IF v_count = 0 THEN
            RETURN c_msg_contractor;
        END IF;
        RETURN NULL;
    END PORT_CNTRCTR_CD_VALIDATION;

    -- PU SHOW_DCLTN_CNTNRS_COUNT / E_SHOW_DCLTN_CNTNRS_COUNT: counts of the collection (pending X-ray choice)
    PROCEDURE SHOW_DCLTN_CNTNRS_COUNT (P_PAGE_PK          IN     VARCHAR2,
                                       P_CNTNR_COUNT         OUT NUMBER,
                                       P_CNTNR_COUNT2        OUT NUMBER,
                                       P_TOT_CNTNR_COUNT     OUT NUMBER,
                                       P_CNTNR_COUNT2_LABEL  OUT VARCHAR2)
    IS
        v_d      declarations%ROWTYPE := dcltn_row(P_PAGE_PK);
        v_door   NUMBER := 0;
        v_manual NUMBER := 0;
        v_vc     vssl_cntnrs%ROWTYPE;
    BEGIN
        SELECT COUNT(*), NVL(SUM(CASE WHEN ac.c002 = 'Y' THEN 1 ELSE 0 END), 0)
          INTO SHOW_DCLTN_CNTNRS_COUNT.P_TOT_CNTNR_COUNT, SHOW_DCLTN_CNTNRS_COUNT.P_CNTNR_COUNT
          FROM apex_collections ac WHERE ac.collection_name = c_collection;
        P_CNTNR_COUNT2 := P_TOT_CNTNR_COUNT - P_CNTNR_COUNT;
        IF v_d.dcltn_isn IS NOT NULL THEN
            FOR r IN (SELECT ac.c001 FROM apex_collections ac WHERE ac.collection_name = c_collection) LOOP
                v_vc := cntnr_row(r.c001);
                v_door := v_door + inspection_count(v_vc, 5, 7);
                v_manual := v_manual + inspection_count(v_vc, 5, 8);
            END LOOP;
        END IF;
        P_CNTNR_COUNT2_LABEL := CASE WHEN v_door > 0 THEN 'باب - أشعة' WHEN v_manual > 0 THEN 'تفريغ - أشعة'
                                     ELSE 'تفريغ فقط' END;
    END SHOW_DCLTN_CNTNRS_COUNT;

    -- =========================================================================
    -- SELECTION (CNTNR_SELECT_CHK / EXP_CNTNR_SELECT_CHK)
    -- =========================================================================
    -- DCLTN.WHEN-NEW-RECORD-INSTANCE (:GLOBAL.DC_ISN <> DCLTN_ISN2 -> ROLLBACK + AUTO_SELECT_ALL_CNTNR) and the
    -- POST-QUERY of the item block (UPDATE_ALLOWED, ticks every selectable container): the collection of the declaration
    PROCEDURE SELECTION_INITIALIZE (P_PAGE_PK    IN VARCHAR2,
                                    P_OPRTN_MODE IN NUMBER,
                                    SSO_APP_USER    IN VARCHAR2)
    IS
        v_d          declarations%ROWTYPE := dcltn_row(P_PAGE_PK);
        v_export     BOOLEAN;
        v_vc         vssl_cntnrs%ROWTYPE;
        v_selected   BOOLEAN;
        v_allowed    BOOLEAN;
        v_new_sta_cd NUMBER;
        v_owner      VARCHAR2(4000);
    BEGIN
        IF APEX_COLLECTION.COLLECTION_EXISTS(c_collection) THEN
            SELECT MAX(ac.c010) INTO v_owner FROM apex_collections ac WHERE ac.collection_name = c_collection;
            IF v_owner = FORMS_APX.ROWID_FROM_URL(P_PAGE_PK) THEN
                RETURN;                                        -- the same declaration: keep the pending ticks
            END IF;
        END IF;
        APEX_COLLECTION.CREATE_OR_TRUNCATE_COLLECTION(c_collection);
        IF v_d.dcltn_isn IS NULL THEN
            RETURN;
        END IF;
        v_export := is_export(v_d);
        v_new_sta_cd := GET_ORG_DCLTN_STATUS(v_d.port_cd, v_d.dcltn_isn);
        FOR r IN cur_containers(v_d.port_cd, v_d.dcltn_isn, CASE WHEN is_export(v_d) THEN 1 ELSE 0 END) LOOP
            SELECT vc.* INTO v_vc FROM vssl_cntnrs vc WHERE vc.ROWID = r.row_id;
            v_selected := xray_selected(v_vc, v_export);
            v_allowed := selection_allowed(v_d, v_vc, v_export, v_selected, v_new_sta_cd, P_OPRTN_MODE, SSO_APP_USER);
            APEX_COLLECTION.ADD_MEMBER(
                p_collection_name => c_collection,
                p_c001 => ROWIDTOCHAR(r.row_id),
                p_c002 => CASE WHEN v_selected OR v_allowed THEN 'Y' ELSE 'N' END,   -- POST-QUERY ticks every allowed one
                p_c003 => CASE WHEN v_allowed THEN 'Y' ELSE 'N' END,
                p_c004 => CASE WHEN v_selected THEN 'Y' ELSE 'N' END,
                p_c010 => FORMS_APX.ROWID_FROM_URL(P_PAGE_PK));
        END LOOP;
    END SELECTION_INITIALIZE;

    -- CNTNR_SELECT_CHK.WHEN-MOUSE-CLICK (checks) + WHEN-CHECKBOX-CHANGED (SELECT_CNTNR, here: the pending tick)
    PROCEDURE CNTNR_SELECT_CHK_CHANGED (P_PAGE_PK    IN VARCHAR2,
                                        P_CNTNR_PK   IN VARCHAR2,
                                        P_OPRTN_MODE IN NUMBER,
                                        SSO_APP_USER    IN VARCHAR2)
    IS
        v_d   declarations%ROWTYPE := dcltn_row(P_PAGE_PK);
        v_vc  vssl_cntnrs%ROWTYPE := cntnr_row(P_CNTNR_PK);
        v_seq NUMBER := selection_seq(P_CNTNR_PK);
        v_now VARCHAR2(1);
        v_ok  VARCHAR2(1);
    BEGIN
        IF v_d.dcltn_isn IS NULL OR v_seq = 0 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_cntnr);
        END IF;
        IF P_OPRTN_MODE = 2 AND other_group(v_d.port_cd, SSO_APP_USER, v_d.dcltn_isn) THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_group);
        END IF;
        IF can_select_container(v_vc, GET_ORG_DCLTN_STATUS(v_d.port_cd, v_d.dcltn_isn)) = 0 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_released);
        END IF;
        SELECT ac.c002, ac.c003 INTO v_now, v_ok FROM apex_collections ac
         WHERE ac.collection_name = c_collection AND ac.seq_id = v_seq;
        IF v_ok <> 'Y' THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_not_allowed);      -- Forms: the check box is not updateable
        END IF;
        APEX_COLLECTION.UPDATE_MEMBER_ATTRIBUTE(p_collection_name => c_collection, p_seq => v_seq, p_attr_number => 2,
                                                p_attr_value => CASE WHEN v_now = 'Y' THEN 'N' ELSE 'Y' END);
    END CNTNR_SELECT_CHK_CHANGED;

    -- PU SELECT_ALL_CNTNRS / SELECT_ALL_CNTNRS_EXP (TRUE / FALSE) on the pending ticks of the allowed containers
    PROCEDURE select_all (p_selected IN VARCHAR2)
    IS
    BEGIN
        FOR r IN (SELECT ac.seq_id FROM apex_collections ac
                   WHERE ac.collection_name = c_collection AND ac.c003 = 'Y') LOOP
            APEX_COLLECTION.UPDATE_MEMBER_ATTRIBUTE(p_collection_name => c_collection, p_seq => r.seq_id,
                                                    p_attr_number => 2, p_attr_value => p_selected);
        END LOOP;
    END select_all;

    -- PU SELECT_CNTNR / SELECT_CNTNR_EXP for every changed tick (the Forms COMMIT of the pending rows)
    PROCEDURE SELECTION_APPLY (P_PAGE_PK      IN VARCHAR2,
                               P_CURR_PORT_CD IN NUMBER,
                               SSO_APP_USER      IN VARCHAR2,
                               P_GLOBAL_V_WS_ID        IN VARCHAR2)
    IS
        v_seq  NUMBER;
        v_d         declarations%ROWTYPE := dcltn_row(P_PAGE_PK);
        v_export    BOOLEAN;
        v_vc        vssl_cntnrs%ROWTYPE;
        v_type      NUMBER;
        v_date      DATE := FORMS_APX.CUR_HIJ_DATE;
        v_user_port NUMBER;
    BEGIN
        IF v_d.dcltn_isn IS NULL OR NOT APEX_COLLECTION.COLLECTION_EXISTS(c_collection) THEN
            RETURN;
        END IF;
        v_export := is_export(v_d);
        FOR r IN (SELECT ac.seq_id, ac.c001, ac.c002 FROM apex_collections ac
                   WHERE ac.collection_name = c_collection AND ac.c002 <> ac.c004) LOOP
            v_vc := cntnr_row(r.c001);
            v_type := insert_mfst_type(v_vc, v_export);
            v_user_port := v_d.port_cd;                        -- USER_PORT_CD = SEA_DLVY_ITEMS.PORT_CD (registration port)
            IF r.c002 = 'Y' THEN
                IF inspection_count(v_vc, 5, 9, 1) = 0 THEN
                    v_seq := next_action_seq(v_vc, v_type);
                    INSERT INTO vssl_cntnr_inspcts (port_cd, mfst_type, mfst_nbr, mfst_dt, cntnr_seq, inspct_actn_seq,
                                                    inspct_actn_cd, inspct_result_cd, inspct_sta_cd, inspct_actn_date,
                                                    inspct_actn_time, user_port_cd, user_id)
                    VALUES (v_vc.port_cd, v_type, v_vc.mfst_nbr, v_vc.mfst_dt, v_vc.cntnr_seq, v_seq,
                            5, 9, 1, v_date, SYSDATE, v_user_port, SELECTION_APPLY.SSO_APP_USER);
                    IF NVL(gnrl.get_customs_setting('XRAY_MAKECASE_FLAG', 18), 'Y') = 'N' THEN
                        v_seq := next_action_seq(v_vc, v_type);
                        INSERT INTO vssl_cntnr_inspcts (port_cd, mfst_type, mfst_nbr, mfst_dt, cntnr_seq, inspct_actn_seq,
                                                        inspct_actn_cd, inspct_result_cd, inspct_sta_cd, inspct_actn_date,
                                                        inspct_actn_time, user_port_cd, user_id)
                        VALUES (v_vc.port_cd, v_type, v_vc.mfst_nbr, v_vc.mfst_dt, v_vc.cntnr_seq,
                                v_seq, 0, 0, 1, v_date, SYSDATE, v_user_port, SELECTION_APPLY.SSO_APP_USER);
                    END IF;
                    add_activity(c_activity_object, c_subject_cntnr, 16, cntnr_key(v_vc), P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
                END IF;
            ELSE
                IF inspection_count(v_vc, NULL, NULL) > 0 THEN
                    -- Forms SELECT_CNTNR (unticked): every inspection row of the container is deleted (kept, spec D4)
                    DELETE FROM vssl_cntnr_inspcts ci
                     WHERE ci.port_cd = v_vc.port_cd AND ci.mfst_type = v_vc.mfst_type AND ci.mfst_nbr = v_vc.mfst_nbr
                       AND ci.mfst_dt = v_vc.mfst_dt AND ci.cntnr_seq = v_vc.cntnr_seq;
                    add_activity(c_activity_object, c_subject_cntnr, 17, cntnr_key(v_vc), P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
                END IF;
            END IF;
            APEX_COLLECTION.UPDATE_MEMBER_ATTRIBUTE(p_collection_name => c_collection, p_seq => r.seq_id,
                                                    p_attr_number => 4, p_attr_value => r.c002);
        END LOOP;
    END SELECTION_APPLY;

    -- the collection is read again after a function changed the inspection rows (Forms re-queries the block)
    PROCEDURE selection_reload (p_page_pk IN VARCHAR2, p_oprtn_mode IN NUMBER, p_user_id IN VARCHAR2)
    IS
    BEGIN
        APEX_COLLECTION.CREATE_OR_TRUNCATE_COLLECTION(c_collection);
        SELECTION_INITIALIZE(p_page_pk, p_oprtn_mode, p_user_id);
    END selection_reload;

    -- =========================================================================
    -- CONTAINER (current record of SEA_DLVY_ITEMS / E_VSLL_BL_ITEMS)
    -- =========================================================================
    PROCEDURE CONTAINER_POST_QUERY (P_PAGE_PK           IN     VARCHAR2,
                                    P_CNTNR_PK          IN     VARCHAR2,
                                    P_CNTNR_MRK            OUT VARCHAR2,
                                    P_CNTNR_SEQ            OUT NUMBER,
                                    P_L_CNTT_CNTNR_TYPE    OUT VARCHAR2,
                                    P_CNTNR_SELECT_CHK     OUT VARCHAR2,
                                    P_SELECT_ALLOWED       OUT VARCHAR2,
                                    P_HAND                 OUT VARCHAR2,
                                    P_ISD                  OUT VARCHAR2)
    IS
        v_d          declarations%ROWTYPE := dcltn_row(P_PAGE_PK);
        v_vc         vssl_cntnrs%ROWTYPE := cntnr_row(P_CNTNR_PK);
        v_dcltn_only NUMBER := by_declaration(v_d);
        v_export     NUMBER := CASE WHEN is_export(v_d) THEN 1 ELSE 0 END;
        v_isd        NUMBER;
        v_hand       NUMBER;
    BEGIN
        IF v_vc.cntnr_seq IS NULL THEN
            RETURN;
        END IF;
        P_CNTNR_MRK := v_vc.cntnr_mrk;
        P_CNTNR_SEQ := v_vc.cntnr_seq;
        BEGIN
            SELECT ct.cntnr_type INTO CONTAINER_POST_QUERY.P_L_CNTT_CNTNR_TYPE FROM cntnr_types ct
             WHERE ct.cntnr_type_cd = v_vc.cntnr_type_cd;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN NULL;
        END;
        SELECT MAX(ac.c002), MAX(ac.c003) INTO CONTAINER_POST_QUERY.P_CNTNR_SELECT_CHK, CONTAINER_POST_QUERY.P_SELECT_ALLOWED FROM apex_collections ac
         WHERE ac.collection_name = c_collection AND ac.c001 = FORMS_APX.ROWID_FROM_URL(CONTAINER_POST_QUERY.P_CNTNR_PK);
        -- POST-QUERY ISD / HAND (import: of this declaration when DCLTN_DT >= P_LCL_NSP_BY_DCLN_DT)
        SELECT NVL(SUM(CASE WHEN ci.isd_flag = 1 THEN 1 ELSE 0 END), 0), NVL(SUM(CASE WHEN ci.isd_flag IS NULL THEN 1 ELSE 0 END), 0)
          INTO v_isd, v_hand
          FROM vssl_cntnr_inspcts ci
         WHERE ci.port_cd = v_vc.port_cd AND ci.mfst_type = v_vc.mfst_type AND ci.mfst_nbr = v_vc.mfst_nbr
           AND ci.mfst_dt = v_vc.mfst_dt AND ci.cntnr_seq = v_vc.cntnr_seq
           AND ((ci.inspct_actn_cd = 1 AND ci.inspct_result_cd = 2) OR (ci.inspct_actn_cd = 5 AND ci.inspct_result_cd = 8))
           AND (v_export = 1 OR v_dcltn_only = 0 OR ci.dcltn_isn = v_d.dcltn_isn OR ci.dcltn_isn IS NULL);
        P_ISD := CASE WHEN v_isd > 0 THEN 'Y' ELSE 'N' END;
        -- import: ISD ticks HAND too; export: HAND only without ISD (spec D5)
        P_HAND := CASE WHEN v_isd > 0 AND v_export = 0 THEN 'Y' WHEN v_isd = 0 AND v_hand > 0 THEN 'Y' ELSE 'N' END;
    END CONTAINER_POST_QUERY;

    -- VC_INSPCTS.INSPCT_RMRKS.WHEN-VALIDATE-ITEM: the remarks of every inspection row of the container
    PROCEDURE INSPCT_RMRKS_WHEN_VALIDATE (P_PAGE_PK     IN VARCHAR2,
                                          P_CNTNR_PK    IN VARCHAR2,
                                          P_INSPCT_RMRKS IN VARCHAR2)
    IS
        v_d  declarations%ROWTYPE := dcltn_row(P_PAGE_PK);
        v_vc vssl_cntnrs%ROWTYPE := cntnr_row(P_CNTNR_PK);
        v_mfst_type NUMBER;
    BEGIN
        v_mfst_type := CASE WHEN is_export(v_d) THEN 2 ELSE 1 END;
        IF v_vc.cntnr_seq IS NULL OR P_INSPCT_RMRKS IS NULL THEN
            RETURN;
        END IF;
        UPDATE vssl_cntnr_inspcts ci SET ci.inspct_rmrks = INSPCT_RMRKS_WHEN_VALIDATE.P_INSPCT_RMRKS
         WHERE ci.port_cd = v_vc.port_cd AND ci.mfst_type = v_mfst_type
           AND ci.mfst_nbr = v_vc.mfst_nbr AND ci.mfst_dt = v_vc.mfst_dt AND ci.cntnr_seq = v_vc.cntnr_seq;
    END INSPCT_RMRKS_WHEN_VALIDATE;

    -- =========================================================================
    -- PROGRAM UNITS OF THE FUNCTIONS
    -- =========================================================================
    -- Check_manual_or_isd / _EXP (CANCEL_MANUAL_ISD allowed)
    FUNCTION check_manual_or_isd (p_d IN declarations%ROWTYPE, p_vc IN vssl_cntnrs%ROWTYPE) RETURN NUMBER
    IS
        v_dcltn_only NUMBER := by_declaration(p_d);
        v_count      NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_count FROM vssl_cntnr_inspcts ci
         WHERE ci.port_cd = p_vc.port_cd AND ci.mfst_type = p_vc.mfst_type AND ci.mfst_nbr = p_vc.mfst_nbr
           AND ci.mfst_dt = p_vc.mfst_dt AND ci.cntnr_seq = p_vc.cntnr_seq
           AND (v_dcltn_only = 0 OR ci.dcltn_isn = p_d.dcltn_isn)
           AND ((ci.inspct_actn_cd = 1 AND ci.inspct_result_cd = 2 AND ci.auto_select_flag = 2)
                OR (ci.inspct_actn_cd = 5 AND ci.inspct_result_cd = 8))
           AND NOT EXISTS (SELECT 1 FROM vssl_cntnr_inspcts c2
                            WHERE c2.port_cd = p_vc.port_cd AND c2.mfst_type = p_vc.mfst_type AND c2.mfst_nbr = p_vc.mfst_nbr
                              AND c2.mfst_dt = p_vc.mfst_dt AND c2.cntnr_seq = p_vc.cntnr_seq AND c2.inspct_actn_cd = 2
                              AND (v_dcltn_only = 0 OR c2.dcltn_isn = p_d.dcltn_isn));
        RETURN CASE WHEN v_count > 0 THEN 1 ELSE 0 END;
    END check_manual_or_isd;

    -- Check_manual_before_dxray / _EXP (CHANGE_2_XRAY_MANUAL / ISD allowed)
    FUNCTION check_manual_before_dxray (p_d IN declarations%ROWTYPE, p_vc IN vssl_cntnrs%ROWTYPE) RETURN NUMBER
    IS
        v_actn NUMBER; v_result NUMBER; v_auto NUMBER; v_seq NUMBER;
    BEGIN
        last_inspection(p_vc, p_d.dcltn_isn, 0, v_actn, v_result, v_auto, v_seq);
        IF (v_actn = 5 AND v_result = 9) OR (v_actn = 0 AND v_result = 0) OR (v_actn = 1 AND v_result IN (1, 4)) THEN
            RETURN 1;
        END IF;
        RETURN 0;
    END check_manual_before_dxray;

    -- Check_manual_after_dxray / _EXP (MANUAL_AFTER_DXRAY / ISD_AFTER_DXRAY allowed)
    FUNCTION check_manual_after_dxray (p_d IN declarations%ROWTYPE, p_vc IN vssl_cntnrs%ROWTYPE) RETURN NUMBER
    IS
        v_actn NUMBER; v_result NUMBER; v_auto NUMBER; v_seq NUMBER;
    BEGIN
        last_inspection(p_vc, p_d.dcltn_isn, by_declaration(p_d), v_actn, v_result, v_auto, v_seq);
        RETURN CASE WHEN v_actn = 1 AND v_result = 1 THEN 1 ELSE 0 END;
    END check_manual_after_dxray;

    -- GET_CNTNR_MANUAL_REASONS / _EXP
    FUNCTION manual_reasons (p_vc IN vssl_cntnrs%ROWTYPE) RETURN NUMBER
    IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_count FROM cntnr_inspect_rsns cir
         WHERE cir.port_cd = p_vc.port_cd AND cir.mfst_type = p_vc.mfst_type AND cir.mfst_nbr = p_vc.mfst_nbr
           AND cir.mfst_dt = p_vc.mfst_dt AND cir.cntnr_seq = p_vc.cntnr_seq;
        RETURN v_count;
    EXCEPTION
        WHEN OTHERS THEN
            RETURN 0;
    END manual_reasons;

    -- insert_manual_after_dxray / _EXP (p_isd_flag 0 = manual, 1 = live means)
    PROCEDURE insert_manual_after_dxray (p_d IN declarations%ROWTYPE, p_vc IN vssl_cntnrs%ROWTYPE, p_isd_flag IN NUMBER,
                                         p_port_cntrctr_cd IN NUMBER, p_curr_port_cd IN NUMBER, p_user_id IN VARCHAR2,
                                         p_ws_id IN VARCHAR2)
    IS
        v_seq  NUMBER;
        v_type NUMBER := CASE WHEN is_export(p_d) THEN 2 ELSE 1 END;
    BEGIN
        v_seq := next_action_seq(p_vc, p_vc.mfst_type);
        INSERT INTO vssl_cntnr_inspcts (port_cd, mfst_type, mfst_nbr, mfst_dt, cntnr_seq, inspct_actn_seq, inspct_actn_cd,
                                        inspct_result_cd, inspct_sta_cd, inspct_actn_date, inspct_actn_time, user_port_cd,
                                        user_id, auto_select_flag, isd_flag)
        VALUES (p_vc.port_cd, v_type, p_vc.mfst_nbr, p_vc.mfst_dt, p_vc.cntnr_seq, v_seq, 1, 2,
                1, FORMS_APX.CUR_HIJ_DATE, SYSDATE, p_d.port_cd, p_user_id, 2, CASE WHEN p_isd_flag = 1 THEN 1 END);
        add_activity(c_activity_object, c_subject_cntnr, CASE WHEN p_isd_flag = 1 THEN 33 ELSE 32 END, cntnr_key(p_vc),
                     p_curr_port_cd, p_user_id, p_ws_id);
        IF p_isd_flag = 1 THEN
            UPDATE dcltn_items di SET di.isd_chk = 1 WHERE di.port_cd = p_d.port_cd AND di.dcltn_isn = p_d.dcltn_isn;
        END IF;
        send_cntnr_update_ini(p_d, p_vc, p_port_cntrctr_cd, p_user_id, CASE WHEN p_isd_flag = 1 THEN 2 ELSE 0 END);
    END insert_manual_after_dxray;

    -- change_xray_2_manual_or_isd / _X
    PROCEDURE change_xray_to_manual (p_d IN declarations%ROWTYPE, p_vc IN vssl_cntnrs%ROWTYPE, p_isd_flag IN NUMBER,
                                     p_port_cntrctr_cd IN NUMBER, p_curr_port_cd IN NUMBER, p_user_id IN VARCHAR2,
                                     p_ws_id IN VARCHAR2)
    IS
        v_type NUMBER := insert_mfst_type(p_vc, is_export(p_d));
        v_seq  NUMBER;
        v_isd NUMBER := CASE WHEN p_isd_flag = 1 THEN 1 END;
    BEGIN
        IF by_declaration(p_d) = 1 THEN
            v_seq := next_action_seq(p_vc, p_vc.mfst_type);
            INSERT INTO vssl_cntnr_inspcts (port_cd, mfst_type, mfst_nbr, mfst_dt, cntnr_seq, inspct_actn_seq, inspct_actn_cd,
                                            inspct_result_cd, inspct_sta_cd, inspct_actn_date, inspct_actn_time,
                                            user_port_cd, user_id, auto_select_flag, isd_flag, dcltn_isn)
            VALUES (p_vc.port_cd, v_type, p_vc.mfst_nbr, p_vc.mfst_dt, p_vc.cntnr_seq,
                    v_seq, 5, 8, 1, FORMS_APX.CUR_HIJ_DATE, SYSDATE, p_d.port_cd, p_user_id,
                    2, v_isd, p_d.dcltn_isn);
        ELSE
            UPDATE vssl_cntnr_inspcts ci
               SET ci.inspct_result_cd = 8, ci.isd_flag = v_isd, ci.auto_select_flag = 2,
                   ci.inspct_actn_date = FORMS_APX.CUR_HIJ_DATE, ci.inspct_actn_time = SYSDATE, ci.user_port_cd = p_d.port_cd,
                   ci.user_id = p_user_id
             WHERE ci.port_cd = p_vc.port_cd AND ci.mfst_type = p_vc.mfst_type AND ci.mfst_nbr = p_vc.mfst_nbr
               AND ci.mfst_dt = p_vc.mfst_dt AND ci.cntnr_seq = p_vc.cntnr_seq AND ci.inspct_actn_cd = 5
               AND ci.inspct_result_cd = 9;
        END IF;
        add_activity(c_activity_object, c_subject_cntnr, CASE WHEN p_isd_flag = 1 THEN 35 ELSE 34 END, cntnr_key(p_vc),
                     p_curr_port_cd, p_user_id, p_ws_id);
        IF p_isd_flag = 1 THEN
            UPDATE dcltn_items di SET di.isd_chk = 1 WHERE di.port_cd = p_d.port_cd AND di.dcltn_isn = p_d.dcltn_isn;
        END IF;
        send_cntnr_update_ini(p_d, p_vc, p_port_cntrctr_cd, p_user_id, CASE WHEN p_isd_flag = 1 THEN 2 ELSE 0 END);
    END change_xray_to_manual;

    -- CANCEL_MANUAL_ISD / _EXP + DELETE_MANUAL_INSP_REASONS / _EXP
    PROCEDURE cancel_manual_isd (p_d IN declarations%ROWTYPE, p_vc IN vssl_cntnrs%ROWTYPE, p_port_cntrctr_cd IN NUMBER,
                                 p_curr_port_cd IN NUMBER, p_user_id IN VARCHAR2, p_ws_id IN VARCHAR2)
    IS
        v_dcltn_only NUMBER := by_declaration(p_d);
        v_actn NUMBER; v_result NUMBER; v_auto NUMBER; v_seq NUMBER;
        v_ok   NUMBER := 0;
    BEGIN
        last_inspection(p_vc, p_d.dcltn_isn, v_dcltn_only, v_actn, v_result, v_auto, v_seq);
        IF v_actn = 1 AND v_result = 2 AND v_auto = 2 THEN
            v_ok := 1;
            DELETE FROM vssl_cntnr_inspcts ci
             WHERE ci.port_cd = p_vc.port_cd AND ci.mfst_type = p_vc.mfst_type AND ci.mfst_nbr = p_vc.mfst_nbr
               AND ci.mfst_dt = p_vc.mfst_dt AND ci.cntnr_seq = p_vc.cntnr_seq AND ci.inspct_actn_seq = v_seq;
        ELSIF v_actn = 5 AND v_result = 8 THEN
            v_ok := 1;
            IF v_dcltn_only = 1 THEN
                DELETE FROM vssl_cntnr_inspcts ci
                 WHERE ci.port_cd = p_vc.port_cd AND ci.mfst_type = p_vc.mfst_type AND ci.mfst_nbr = p_vc.mfst_nbr
                   AND ci.mfst_dt = p_vc.mfst_dt AND ci.cntnr_seq = p_vc.cntnr_seq AND ci.inspct_actn_seq = v_seq;
            ELSE
                UPDATE vssl_cntnr_inspcts ci SET ci.inspct_result_cd = 9, ci.isd_flag = NULL
                 WHERE ci.port_cd = p_vc.port_cd AND ci.mfst_type = p_vc.mfst_type AND ci.mfst_nbr = p_vc.mfst_nbr
                   AND ci.mfst_dt = p_vc.mfst_dt AND ci.cntnr_seq = p_vc.cntnr_seq AND ci.inspct_actn_seq = v_seq;
            END IF;
        ELSE
            FORMS_APX.FORM_TRIGGER_FAILURE('خطا');
        END IF;
        IF v_ok = 1 THEN
            add_activity(c_activity_object, c_subject_cntnr, 38, cntnr_key(p_vc), p_curr_port_cd, p_user_id, p_ws_id);
            send_cntnr_update_ini(p_d, p_vc, p_port_cntrctr_cd, p_user_id, 0);
            DELETE FROM cntnr_inspect_rsns cir
             WHERE cir.port_cd = p_vc.port_cd AND cir.mfst_type = p_vc.mfst_type AND cir.mfst_nbr = p_vc.mfst_nbr
               AND cir.mfst_dt = p_vc.mfst_dt AND cir.cntnr_seq = p_vc.cntnr_seq;
        END IF;
    END cancel_manual_isd;

    -- SELECT_MANUAL_CNTNR (one container of SELECT_ALL_DOOR_CNTNRS / _EXP)
    PROCEDURE select_manual_container (p_d IN declarations%ROWTYPE, p_vc IN vssl_cntnrs%ROWTYPE, p_select IN BOOLEAN,
                                       p_result_cd IN NUMBER, p_new_sta_cd IN NUMBER, p_curr_port_cd IN NUMBER,
                                       p_user_id IN VARCHAR2, p_ws_id IN VARCHAR2)
    IS
        v_seq  NUMBER;
        v_type   NUMBER := insert_mfst_type(p_vc, is_export(p_d));
        v_change BOOLEAN := FALSE;
    BEGIN
        IF can_select_container(p_vc, p_new_sta_cd) = 0 THEN
            RETURN;
        END IF;
        IF p_select THEN
            IF inspection_count(p_vc, 5, p_result_cd, 1) = 0 AND NVL(p_vc.shpmt_type_cd, 0) <> 2 THEN
                v_seq := next_action_seq(p_vc, v_type);
                INSERT INTO vssl_cntnr_inspcts (port_cd, mfst_type, mfst_nbr, mfst_dt, cntnr_seq, inspct_actn_seq,
                                                inspct_actn_cd, inspct_result_cd, inspct_sta_cd, inspct_actn_date,
                                                inspct_actn_time, user_port_cd, user_id)
                VALUES (p_vc.port_cd, v_type, p_vc.mfst_nbr, p_vc.mfst_dt, p_vc.cntnr_seq, v_seq, 5,
                        p_result_cd, 1, FORMS_APX.CUR_HIJ_DATE, SYSDATE, p_d.port_cd, p_user_id);
                IF NVL(gnrl.get_customs_setting('XRAY_MAKECASE_FLAG', 18), 'Y') = 'N' AND p_result_cd <> 7 THEN
                    v_seq := next_action_seq(p_vc, v_type);
                    INSERT INTO vssl_cntnr_inspcts (port_cd, mfst_type, mfst_nbr, mfst_dt, cntnr_seq, inspct_actn_seq,
                                                    inspct_actn_cd, inspct_result_cd, inspct_sta_cd, inspct_actn_date,
                                                    inspct_actn_time, user_port_cd, user_id)
                    VALUES (p_vc.port_cd, v_type, p_vc.mfst_nbr, p_vc.mfst_dt, p_vc.cntnr_seq, v_seq,
                            0, 0, 1, FORMS_APX.CUR_HIJ_DATE, SYSDATE, p_d.port_cd, p_user_id);
                END IF;
                v_change := TRUE;
            END IF;
        ELSIF p_new_sta_cd NOT IN (4, 5, 9) OR (p_new_sta_cd IN (4, 5) AND allowed_support_user(p_user_id)) THEN
            IF inspection_count(p_vc, 5, p_result_cd) > 0 THEN
                DELETE FROM vssl_cntnr_inspcts ci
                 WHERE ci.port_cd = p_vc.port_cd AND ci.mfst_type = p_vc.mfst_type AND ci.mfst_nbr = p_vc.mfst_nbr
                   AND ci.mfst_dt = p_vc.mfst_dt AND ci.cntnr_seq = p_vc.cntnr_seq;
                v_change := TRUE;
            END IF;
        END IF;
        IF v_change THEN
            add_activity(c_activity_object, c_subject_cntnr,
                         CASE WHEN p_select AND p_result_cd = 8 THEN 19 WHEN p_select THEN 22
                              WHEN p_result_cd = 8 THEN 20 ELSE 23 END,
                         cntnr_key(p_vc), p_curr_port_cd, p_user_id, p_ws_id);
        END IF;
    END select_manual_container;

    -- SELECT_ALL_DOOR_CNTNRS / _EXP
    PROCEDURE select_all_door (p_d IN declarations%ROWTYPE, p_select IN BOOLEAN, p_result_cd IN NUMBER,
                               p_curr_port_cd IN NUMBER, p_user_id IN VARCHAR2, p_ws_id IN VARCHAR2)
    IS
        v_vc         vssl_cntnrs%ROWTYPE;
        v_new_sta_cd NUMBER := GET_ORG_DCLTN_STATUS(p_d.port_cd, p_d.dcltn_isn);
        v_count      NUMBER;
    BEGIN
        FOR r IN (SELECT ac.c001, ac.c003 FROM apex_collections ac WHERE ac.collection_name = c_collection) LOOP
            v_vc := cntnr_row(r.c001);
            SELECT COUNT(*) INTO v_count FROM vssl_cntnr_inspcts ci
             WHERE ci.port_cd = v_vc.port_cd AND ci.mfst_type = v_vc.mfst_type AND ci.mfst_nbr = v_vc.mfst_nbr
               AND ci.mfst_dt = v_vc.mfst_dt AND ci.cntnr_seq = v_vc.cntnr_seq AND ci.inspct_sta_cd = 1
               AND ci.inspct_actn_cd = 5 AND ci.inspct_result_cd <> p_result_cd;
            IF r.c003 <> 'Y' AND v_count = 0 THEN
                SELECT COUNT(*) INTO v_count FROM vssl_cntnr_inspcts ci
                 WHERE ci.port_cd = v_vc.port_cd AND ci.mfst_type = v_vc.mfst_type AND ci.mfst_nbr = v_vc.mfst_nbr
                   AND ci.mfst_dt = v_vc.mfst_dt AND ci.cntnr_seq = v_vc.cntnr_seq AND ci.inspct_sta_cd = 1
                   AND ci.inspct_actn_cd <> 5;
            END IF;
            IF v_count = 0 AND can_select_container(v_vc, v_new_sta_cd) = 1 THEN
                select_manual_container(p_d, v_vc, p_select, p_result_cd, v_new_sta_cd, p_curr_port_cd, p_user_id, p_ws_id);
            END IF;
        END LOOP;
    END select_all_door;

    -- the counts of PU ADJ_FUNS (VCI.INSPCT_ACTN_CD = 5 of the containers of the declaration)
    PROCEDURE xray_counts (p_total OUT NUMBER, p_manual OUT NUMBER, p_door OUT NUMBER)
    IS
        v_vc vssl_cntnrs%ROWTYPE;
    BEGIN
        p_total := 0; p_manual := 0; p_door := 0;
        FOR r IN (SELECT ac.c001, ac.c002 FROM apex_collections ac WHERE ac.collection_name = c_collection) LOOP
            v_vc := cntnr_row(r.c001);
            p_total := p_total + CASE WHEN r.c002 = 'Y' OR inspection_count(v_vc, 5, NULL) > 0 THEN 1 ELSE 0 END;
            p_manual := p_manual + inspection_count(v_vc, 5, 8);
            p_door := p_door + inspection_count(v_vc, 5, 7);
        END LOOP;
    END xray_counts;

    -- PU ADJ_FUNS: 'Y' when the function is enabled for the declaration / the current container
    FUNCTION function_enabled (p_code        IN VARCHAR2,
                               p_d           IN declarations%ROWTYPE,
                               p_vc          IN vssl_cntnrs%ROWTYPE,
                               p_oprtn_mode  IN NUMBER,
                               p_dcltn_mode  IN NUMBER,
                               p_contractor  IN NUMBER) RETURN BOOLEAN
    IS
        v_total   NUMBER;
        v_manual  NUMBER;
        v_door    NUMBER;
        v_all     NUMBER;
        v_new_sta NUMBER := GET_ORG_DCLTN_STATUS(p_d.port_cd, p_d.dcltn_isn);
        v_open    BOOLEAN;
        v_hand_isd NUMBER := 0;                                -- :HAND = 1 OR :ISD = 1 of the current record
    BEGIN
        IF p_d.dcltn_isn IS NULL THEN
            RETURN FALSE;
        END IF;
        IF p_vc.cntnr_seq IS NOT NULL THEN
            v_hand_isd := inspection_count(p_vc, 1, 2) + inspection_count(p_vc, 5, 8);
        END IF;
        xray_counts(v_total, v_manual, v_door);
        SELECT COUNT(*) INTO v_all FROM apex_collections ac WHERE ac.collection_name = c_collection;
        v_open := v_new_sta NOT IN (4, 5, 9) AND NVL(p_d.recp_flag, 0) = 0;
        CASE p_code
            WHEN 'DISPLAY_BL_ROUTES' THEN RETURN TRUE;
            WHEN 'SELECT_ALL_CNTNRS' THEN RETURN v_total < v_all;
            WHEN 'CANCEL_ALL_CNTNRS' THEN RETURN v_total >= v_all;
            WHEN 'PRINT_DEC_CNTNRS' THEN RETURN p_dcltn_mode IS NULL OR v_total > 0;
            WHEN 'CANCEL_XRAY_AFTER_DOOR' THEN RETURN v_door > 0;
            WHEN 'CANCEL_XRAY_AFTER_MANUAL' THEN RETURN v_manual > 0;
            WHEN 'XRAY_AFTER_MANUAL' THEN RETURN v_total < v_all AND v_door = 0;
            WHEN 'XRAY_AFTER_DOOR' THEN RETURN FALSE;           -- ADJ_FUNS disables it at the end in every case
            WHEN 'TRNFR_DCLTN_TO_BANK1' THEN
                RETURN p_dcltn_mode IS NULL AND p_oprtn_mode = 1 AND v_new_sta = 3 AND NOT (v_total < v_all AND v_new_sta <> 9);
            WHEN 'TRNFR_DCLTN_TO_BANK2' THEN
                RETURN p_dcltn_mode IS NULL AND NVL(p_oprtn_mode, 0) <> 1 AND v_new_sta = 3
                       AND NOT (v_total < v_all AND v_new_sta <> 9);
            WHEN 'UPDT_PORT_CONTR' THEN RETURN p_contractor IS NOT NULL;
            WHEN 'CHANGE_2_XRAY_MANUAL' THEN RETURN v_open AND p_vc.cntnr_seq IS NOT NULL AND check_manual_before_dxray(p_d, p_vc) = 1;
            WHEN 'CHANGE_2_XRAY_ISD' THEN RETURN v_open AND p_vc.cntnr_seq IS NOT NULL AND check_manual_before_dxray(p_d, p_vc) = 1;
            WHEN 'MANUAL_AFTER_DXRAY' THEN
                RETURN v_open AND p_vc.cntnr_seq IS NOT NULL AND check_manual_before_dxray(p_d, p_vc) = 0
                       AND check_manual_after_dxray(p_d, p_vc) = 1;
            WHEN 'ISD_AFTER_DXRAY' THEN
                RETURN v_open AND p_vc.cntnr_seq IS NOT NULL AND check_manual_before_dxray(p_d, p_vc) = 0
                       AND check_manual_after_dxray(p_d, p_vc) = 1;
            WHEN 'CANCEL_MANUAL_ISD' THEN RETURN v_open AND p_vc.cntnr_seq IS NOT NULL AND check_manual_or_isd(p_d, p_vc) = 1;
            WHEN 'DISP_MANUAL_RESONS' THEN
                RETURN p_vc.cntnr_seq IS NOT NULL AND v_hand_isd > 0 AND manual_reasons(p_vc) > 0;
            WHEN 'CHNG_MANUAL_RESONS' THEN RETURN p_vc.cntnr_seq IS NOT NULL AND v_hand_isd > 0;
            ELSE RETURN NULL;
        END CASE;
    END function_enabled;

    -- =========================================================================
    -- FUNCTIONS (side menu)
    -- =========================================================================
    FUNCTION ADJ_FUNS (P_PAGE_PK         IN VARCHAR2,
                       P_CNTNR_PK        IN VARCHAR2,
                       P_OPRTN_MODE      IN NUMBER,
                       P_DCLTN_MODE      IN NUMBER,
                       P_PORT_CNTRCTR_CD IN NUMBER)
       RETURN VARCHAR2
    IS
        TYPE t_codes IS TABLE OF VARCHAR2(30);
        v_codes t_codes := t_codes(
                                 'DISPLAY_BL_ROUTES',
                                 'SELECT_ALL_CNTNRS',
                                 'CANCEL_ALL_CNTNRS',
                                 'PRINT_DEC_CNTNRS',
                                 'CANCEL_XRAY_AFTER_DOOR',
                                 'CANCEL_XRAY_AFTER_MANUAL',
                                 'XRAY_AFTER_MANUAL',
                                 'XRAY_AFTER_DOOR',
                                 'TRNFR_DCLTN_TO_BANK1',
                                 'TRNFR_DCLTN_TO_BANK2',
                                 'UPDT_PORT_CONTR',
                                 'CHANGE_2_XRAY_MANUAL',
                                 'CHANGE_2_XRAY_ISD',
                                 'MANUAL_AFTER_DXRAY',
                                 'ISD_AFTER_DXRAY',
                                 'CANCEL_MANUAL_ISD',
                                 'DISP_MANUAL_RESONS',
                                 'CHNG_MANUAL_RESONS');
        v_d     declarations%ROWTYPE := dcltn_row(P_PAGE_PK);
        v_vc    vssl_cntnrs%ROWTYPE := cntnr_row(P_CNTNR_PK);
        v_list  VARCHAR2(1000);
    BEGIN
        -- f345 Page Functions list: apex_string.split(P7504_ADJ_FUNS, ',') - the same rules as CHECK_FUNCTION
        IF v_d.dcltn_isn IS NULL THEN
            RETURN NULL;
        END IF;
        FOR i IN 1 .. v_codes.COUNT LOOP
            IF function_enabled(v_codes(i), v_d, v_vc, P_OPRTN_MODE, P_DCLTN_MODE, P_PORT_CNTRCTR_CD) THEN
                v_list := v_list || ',' || v_codes(i);
            END IF;
        END LOOP;
        RETURN LTRIM(v_list, ',');
    END ADJ_FUNS;

    PROCEDURE CHECK_FUNCTION (FUNCTION_CODE    IN     VARCHAR2,
                              P_PAGE_PK        IN     VARCHAR2,
                              P_CNTNR_PK       IN     VARCHAR2,
                              P_OPRTN_MODE     IN     NUMBER,
                              P_DCLTN_MODE     IN     NUMBER,
                              P_PORT_CNTRCTR_CD IN    NUMBER,
                              P_CONFIRM_TEXT      OUT VARCHAR2)
    IS
        v_code    VARCHAR2(100) := UPPER(TRIM(FUNCTION_CODE));
        v_d       declarations%ROWTYPE := dcltn_row(P_PAGE_PK);
        v_vc      vssl_cntnrs%ROWTYPE := cntnr_row(P_CNTNR_PK);
        v_enabled BOOLEAN;
    BEGIN
        P_CONFIRM_TEXT := NULL;
        IF v_d.dcltn_isn IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_key_required);
        END IF;
        v_enabled := function_enabled(v_code, v_d, v_vc, P_OPRTN_MODE, P_DCLTN_MODE, P_PORT_CNTRCTR_CD);
        IF v_enabled IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_unknown_fun);
        ELSIF NOT v_enabled THEN
            IF v_code IN ('CHANGE_2_XRAY_MANUAL', 'CHANGE_2_XRAY_ISD', 'MANUAL_AFTER_DXRAY', 'ISD_AFTER_DXRAY',
                          'CANCEL_MANUAL_ISD', 'DISP_MANUAL_RESONS', 'CHNG_MANUAL_RESONS') AND v_vc.cntnr_seq IS NULL THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_cntnr);
            END IF;
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_fun_disabled);
        END IF;
        IF v_code IN ('DISPLAY_BL_ROUTES', 'TRNFR_DCLTN_TO_BANK1', 'TRNFR_DCLTN_TO_BANK2', 'DISP_MANUAL_RESONS',
                      'CHNG_MANUAL_RESONS') THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_not_converted);    -- LOV_MFST_ROUTES / TMPLT_MOD_CALL / SPSS7507 (D7)
        ELSIF v_code = 'CANCEL_XRAY_AFTER_MANUAL' THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_cancel_stop);      -- Forms: two alerts + TERMINATE_FUN
        ELSIF v_code IN ('MANUAL_AFTER_DXRAY', 'ISD_AFTER_DXRAY', 'CHANGE_2_XRAY_MANUAL', 'CHANGE_2_XRAY_ISD')
              AND manual_reasons(v_vc) = 0 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_reasons);       -- Forms: OPEN_MANUAL_INSP_REASONS(1) first (D6)
        END IF;
        P_CONFIRM_TEXT := CASE v_code
                              WHEN 'XRAY_AFTER_MANUAL' THEN c_confirm_manual
                              WHEN 'XRAY_AFTER_DOOR' THEN c_confirm_door
                              WHEN 'UPDT_PORT_CONTR' THEN c_confirm_contr
                              WHEN 'CANCEL_MANUAL_ISD' THEN v_vc.cntnr_mrk || ' ' || c_confirm_cancel
                          END;
    END CHECK_FUNCTION;

    PROCEDURE EXEC_FUNS (FUNCTION_CODE     IN     VARCHAR2,
                         P_PAGE_PK         IN     VARCHAR2,
                         P_CNTNR_PK        IN     VARCHAR2,
                         P_OPRTN_MODE      IN     NUMBER,
                         P_PORT_CNTRCTR_CD IN     NUMBER,
                         P_DSCHRG_AREA_CD  IN     NUMBER,
                         P_CURR_PORT_CD    IN     NUMBER,
                         SSO_APP_USER         IN     VARCHAR2,
                         P_GLOBAL_V_WS_ID           IN     VARCHAR2,
                         P_FUNCTION_MESSAGE   OUT VARCHAR2)
    IS
        v_code     VARCHAR2(100) := UPPER(TRIM(FUNCTION_CODE));
        v_d        declarations%ROWTYPE := dcltn_row(P_PAGE_PK);
        v_vc       vssl_cntnrs%ROWTYPE := cntnr_row(P_CNTNR_PK);
        v_24hours  NUMBER := NVL(gnrl.get_customs_setting('24HOURS', 21), 0);
        v_sent     NUMBER;
        v_count    NUMBER;
        v_receiver VARCHAR2(30);
        v_cntrctr  NUMBER;
        v_area     NUMBER;
    BEGIN
        P_FUNCTION_MESSAGE := c_msg_done;
        IF v_d.dcltn_isn IS NULL THEN
            RETURN;
        END IF;
        -- the pending X-ray ticks are part of the Forms transaction that every function commits
        SELECTION_APPLY(P_PAGE_PK, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
        CASE v_code
            WHEN 'PRINT_DEC_CNTNRS' THEN
                IF NOT is_export(v_d) THEN
                    IF v_24hours = 1 THEN
                        SELECT COUNT(*) INTO v_count FROM dcltn_received dr
                         WHERE dr.port_cd = v_d.port_cd AND dr.dcltn_isn = v_d.dcltn_isn AND dr.recieve_flag = 1;
                        IF v_count = 0 THEN
                            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_print_docs);
                        END IF;
                        BEGIN
                            SELECT dpd.user_id_receiver INTO v_receiver FROM dcltn_prtl_docs dpd
                             WHERE dpd.port_cd = v_d.port_cd AND dpd.dcltn_stats_isn = v_d.dcltn_isn;
                        EXCEPTION
                            WHEN NO_DATA_FOUND THEN NULL;
                        END;
                        IF NVL(v_d.recp_flag, 1) <> 1 AND v_receiver IS NOT NULL AND v_receiver <> SSO_APP_USER THEN
                            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_print_user);
                        END IF;
                    END IF;
                    SELECT COUNT(*) INTO v_sent FROM activity_transactions at
                     WHERE at.actvy_sub_id = v_d.port_cd || '!' || v_d.dcltn_isn AND at.sysobj_id = 21 AND at.subj_code = 1
                       AND at.actvy_type = 166;
                    IF v_sent = 0 AND v_24hours = 0 THEN
                        send_decini_single_cntnr(v_d, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
                    END IF;
                END IF;
                P_FUNCTION_MESSAGE := c_msg_done || ' - ' || c_msg_not_converted;   -- the report is not converted (D8)
            WHEN 'SELECT_ALL_CNTNRS' THEN
                select_all('Y');
                SELECTION_APPLY(P_PAGE_PK, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
            WHEN 'CANCEL_ALL_CNTNRS' THEN
                select_all('N');
                SELECTION_APPLY(P_PAGE_PK, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
            WHEN 'XRAY_AFTER_MANUAL' THEN
                select_all_door(v_d, TRUE, 8, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
            WHEN 'XRAY_AFTER_DOOR' THEN
                select_all_door(v_d, TRUE, 7, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
            WHEN 'CANCEL_XRAY_AFTER_DOOR' THEN
                select_all_door(v_d, FALSE, 7, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
            WHEN 'UPDT_PORT_CONTR' THEN
                BEGIN
                    SELECT sdo.port_cntrctr_cd, sdo.dschrg_area_cd INTO v_cntrctr, v_area FROM sea_dlvy_orders sdo
                     WHERE sdo.port_cd = v_d.port_cd AND sdo.dcltn_isn = v_d.dcltn_isn;
                EXCEPTION
                    WHEN OTHERS THEN v_cntrctr := 0;
                END;
                IF v_cntrctr <> P_PORT_CNTRCTR_CD OR v_area <> P_DSCHRG_AREA_CD THEN
                    BEGIN
                        UPDATE sea_dlvy_orders sdo
                           SET sdo.port_cntrctr_cd = EXEC_FUNS.P_PORT_CNTRCTR_CD, sdo.dschrg_area_cd = EXEC_FUNS.P_DSCHRG_AREA_CD
                         WHERE sdo.port_cd = v_d.port_cd AND sdo.dcltn_isn = v_d.dcltn_isn;
                    EXCEPTION
                        WHEN OTHERS THEN
                            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_error);
                    END;
                    IF v_24hours = 0 THEN
                        send_decini_single_cntnr(v_d, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
                    END IF;
                    P_FUNCTION_MESSAGE := c_msg_contractor_ok;
                END IF;
            WHEN 'MANUAL_AFTER_DXRAY' THEN
                insert_manual_after_dxray(v_d, v_vc, 0, P_PORT_CNTRCTR_CD, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
            WHEN 'ISD_AFTER_DXRAY' THEN
                insert_manual_after_dxray(v_d, v_vc, 1, P_PORT_CNTRCTR_CD, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
            WHEN 'CHANGE_2_XRAY_MANUAL' THEN
                change_xray_to_manual(v_d, v_vc, 0, P_PORT_CNTRCTR_CD, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
            WHEN 'CHANGE_2_XRAY_ISD' THEN
                change_xray_to_manual(v_d, v_vc, 1, P_PORT_CNTRCTR_CD, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
            WHEN 'CANCEL_MANUAL_ISD' THEN
                cancel_manual_isd(v_d, v_vc, P_PORT_CNTRCTR_CD, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
            ELSE
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_unknown_fun);
        END CASE;
        selection_reload(P_PAGE_PK, P_OPRTN_MODE, SSO_APP_USER);
    END EXEC_FUNS;

    -- TOOLBAR.SAVE: the pending ticks + the remarks (FORM.POST-DATABASE-COMMIT message 1-170)
    PROCEDURE SAVE_SELECTION (P_PAGE_PK          IN     VARCHAR2,
                              P_CNTNR_PK         IN     VARCHAR2,
                              P_INSPCT_RMRKS     IN     VARCHAR2,
                              P_OPRTN_MODE       IN     NUMBER,
                              P_CURR_PORT_CD     IN     NUMBER,
                              SSO_APP_USER          IN     VARCHAR2,
                              P_GLOBAL_V_WS_ID            IN     VARCHAR2,
                              P_FUNCTION_MESSAGE    OUT VARCHAR2)
    IS
    BEGIN
        SELECTION_APPLY(P_PAGE_PK, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
        INSPCT_RMRKS_WHEN_VALIDATE(P_PAGE_PK, P_CNTNR_PK, P_INSPCT_RMRKS);
        selection_reload(P_PAGE_PK, P_OPRTN_MODE, SSO_APP_USER);
        P_FUNCTION_MESSAGE := FORMS_APX.ARABIC_MESSAGE(1, 170);
    END SAVE_SELECTION;

    -- =========================================================================
    -- PACKAGE VERSION   (SELECT SPSS7504.PKG_VERSION FROM dual;)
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
    -- -- APEX-DA: PRE-FORM SET_TAB_PAGE_PROPERTY CG$M_TAB_1_PAGE_1 / 2 -> server-side conditions on P7504_P_DCLTN_MODE.
    -- -- APEX-DA: WHEN-NEW-FORM-INSTANCE DCLTN_TYPE_CD := 1 / 3 -> default of P7504_DCLTN_TYPE_CD by the mode.
    -- -- APEX-DA: SET_PROMPT_TEXT of CNTNR_COUNT2 -> P7504_CNTNR_COUNT2_LABEL shown next to the count.
    -- -- APEX-DA: VC_INSPCTS.POST-QUERY VSSL_CNTNRS_RISK_MSGS flash alert -> column RISK_MSG of the container region.
END SPSS7504;
/
SHOW ERRORS
