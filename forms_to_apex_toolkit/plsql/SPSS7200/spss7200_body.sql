-- =============================================================================
-- Package body: SPSS7200   (matches spss7200_spec.sql - f345 standard)
-- Source form : SPSS7200.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-12-08
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK (the page commits),
--        parameters named after their binds without I_ / IO_ / O_; page items P<page>_X -> P_X;
--        inside SQL every parameter is qualified with its member name; identifiers <= 30 bytes; no BOOLEAN in SQL.
-- Layout: CONSTANTS -> PRIVATE HELPERS -> f345 HELPERS -> BLOCK LOAD_PERMITS -> BLOCK TRANSHP_ITEMS
--         -> BLOCK BL_STRG_FEES -> BLOCK TRNSHP_STRG_WVRS -> FUNCTIONS -> VERSION -> UI LOGIC (comments only).
-- Status: NOT COMPILED.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS7200
AS
    -- ACTIVITY.ADD_ACTIVITY(18, <subject>, <type>, <key>): subject 14 = load permit, 4 = BL
    c_activity_object  CONSTANT NUMBER := 18;
    c_subject_permit   CONSTANT NUMBER := 14;
    c_subject_bl       CONSTANT NUMBER := 4;
    c_key_date_format  CONSTANT VARCHAR2(30) := 'YYYY/MM/DD HH24:MI:SS';   -- FORM.PRE-FORM NLS_DATE_FORMAT
    c_agent_user       CONSTANT NUMBER := 3;          -- :PARAMETER.P_USER_TYPE of a shipping agent

    -- Forms texts (verbatim)
    c_msg_fiscal_year   CONSTANT VARCHAR2(200) := 'خطأ في احتساب بداية السنة المالية';
    c_msg_open_permit   CONSTANT VARCHAR2(200) := 'لنفس وكيل الشحن لم يتم اعتماده';
    c_msg_unpaid_permit CONSTANT VARCHAR2(200) := 'لنفس وكيل الشحن لم يتم تسديد الأرضيات المستحقة عليه';
    c_msg_hawkma        CONSTANT VARCHAR2(200) := 'لا يمكن إتمام الخدمة ' || 'البوليصة تحت الإجراء الجمركي';
    c_msg_instructions  CONSTANT VARCHAR2(200) := 'يوجد تعليمات على بوليصة أو أكثر بالتصريح';
    c_msg_not_approved  CONSTANT VARCHAR2(200) := 'لم يتم الاعتماد';
    c_msg_amount_less   CONSTANT VARCHAR2(200) := 'المبلغ المدفوع فى الفاتورة أقل من المبلغ المطلوب كأرضيات للتصريح بمقدار ';
    c_msg_manifest_none CONSTANT VARCHAR2(200) := 'لا يوجد مانفيست بهذا الرقم';
    c_msg_agent_none    CONSTANT VARCHAR2(200) := 'لا يوجد وكيل شحن بهذا الرقم';
    c_msg_no_insert     CONSTANT VARCHAR2(200) := 'ليس لديك صلاحية الادخال ';
    c_msg_no_update     CONSTANT VARCHAR2(200) := 'ليس لديك صلاحية التعديل';
    c_msg_no_delete     CONSTANT VARCHAR2(200) := 'ليس لديك صلاحية الحذف';
    -- APEX-only texts (Forms: a disabled function, a silent FORM_TRIGGER_FAILURE, a report) - review at UAT
    c_msg_no_record     CONSTANT VARCHAR2(200) := 'لا يوجد تصريح مفتوح، احفظ التصريح أو اختره أولاً';
    c_msg_fun_disabled  CONSTANT VARCHAR2(200) := 'هذه الوظيفة غير متاحة في الحالة الحالية';
    c_msg_unknown_fun   CONSTANT VARCHAR2(200) := 'خطأ داخلي في أكواد الوظائف - إتصل بالمساندة الفنية';
    c_msg_choose_item   CONSTANT VARCHAR2(200) := 'اختر الصنف من جدول أصناف المسافنة أولاً';
    c_msg_choose_fee    CONSTANT VARCHAR2(200) := 'اختر البوليصة من جدول الأرضيات أولاً';
    c_msg_choose_mfst   CONSTANT VARCHAR2(200) := 'اختر مانفيست الوارد في إضافة بوليصة أولاً';
    c_msg_in_grid       CONSTANT VARCHAR2(200) := 'أصناف وبوالص التصريح معروضة في جدول أصناف المسافنة';
    c_msg_change_grid   CONSTANT VARCHAR2(200) := 'اختر الحاوية البديلة في عمود الحاوية البديلة بجدول الأصناف ثم احفظ';
    c_msg_report        CONSTANT VARCHAR2(200) := 'تم تسجيل الطباعة - التقرير لم يحول بعد إلى APEX';
    c_msg_exemption     CONSTANT VARCHAR2(200) := 'عدل أيام الإعفاء وسببه في جدول الأرضيات ثم احفظ';
    c_msg_update_header CONSTANT VARCHAR2(200) := 'يمكنك الآن تعديل بيانات التصريح ثم الحفظ';
    c_msg_query_only    CONSTANT VARCHAR2(200) := 'لا يمكن تعديل هذا التصريح في حالته الحالية';
    c_msg_done          CONSTANT VARCHAR2(200) := 'تم التنفيذ بنجاح';

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================

    -- ACTIVITY.ADD_ACTIVITY of CIC_LIB.pld -> ACTIVITY_DB with the f345 items (as SPSS6100)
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
            sea_shpmt.disable_mafame;
            FORMS_APX.FORM_TRIGGER_FAILURE(v_msg);
        END IF;
    END add_activity;

    -- the open permit (P0_PAGE_PK); NULL row when none
    FUNCTION permit_row (p_page_pk IN VARCHAR2) RETURN load_permits%ROWTYPE
    IS
        v_row load_permits%ROWTYPE;
    BEGIN
        IF p_page_pk IS NOT NULL THEN
            SELECT lp.* INTO v_row FROM load_permits lp WHERE lp.ROWID = CHARTOROWID(FORMS_APX.ROWID_FROM_URL(p_page_pk));
        END IF;
        RETURN v_row;
    EXCEPTION
        WHEN NO_DATA_FOUND OR VALUE_ERROR OR SYS_INVALID_ROWID THEN
            RETURN v_row;
    END permit_row;

    FUNCTION open_permit (p_page_pk IN VARCHAR2) RETURN load_permits%ROWTYPE
    IS
        v_row load_permits%ROWTYPE := permit_row(p_page_pk);
    BEGIN
        IF v_row.permit_nbr IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_record);
        END IF;
        RETURN v_row;
    END open_permit;

    -- PKEY := PORT_CD || '!' || PERMIT_NBR || '!' || PERMIT_DT
    FUNCTION permit_key (p_lp IN load_permits%ROWTYPE) RETURN VARCHAR2
    IS
    BEGIN
        RETURN p_lp.port_cd || '!' || p_lp.permit_nbr || '!' || TO_CHAR(p_lp.permit_dt, c_key_date_format);
    END permit_key;

    FUNCTION bl_key (p_port_cd IN NUMBER, p_mfst_type IN NUMBER, p_mfst_nbr IN NUMBER, p_mfst_dt IN DATE,
                     p_bl_seq IN NUMBER) RETURN VARCHAR2
    IS
    BEGIN
        RETURN p_port_cd || '!' || p_mfst_type || '!' || p_mfst_nbr || '!' || TO_CHAR(p_mfst_dt, c_key_date_format)
               || '!' || p_bl_seq;
    END bl_key;

    FUNCTION in_list (p_list IN VARCHAR2, p_code IN VARCHAR2) RETURN BOOLEAN
    IS
    BEGIN
        RETURN INSTR(',' || p_list || ',', ',' || p_code || ',') > 0;
    END in_list;

    -- "IF :LOAD_PERMITS.EDI_ACCOUNT_ID IS NOT NULL AND :LOAD_PERMITS.EDI_STA_CD <> 9 THEN SEA_SHPMT.ENABLE_MAFAME"
    PROCEDURE enable_mafame (p_lp IN load_permits%ROWTYPE)
    IS
    BEGIN
        IF p_lp.edi_account_id IS NOT NULL AND p_lp.edi_sta_cd <> 9 THEN
            sea_shpmt.enable_mafame;
        END IF;
    END enable_mafame;

    -- SC_PORT_SETTING value of the system 18 (NULL when there is none)
    FUNCTION port_setting (p_var_name IN VARCHAR2, p_sysobj_id IN NUMBER DEFAULT 18) RETURN VARCHAR2
    IS
        v_value sc_port_setting.var_value%TYPE;
    BEGIN
        SELECT MIN(sps.var_value) INTO v_value FROM sc_port_setting sps
         WHERE (p_sysobj_id IS NULL OR sps.sysobj_id = p_sysobj_id) AND sps.var_name = p_var_name;
        RETURN v_value;
    END port_setting;

    -- MFST_STG_CD of the export manifest of the permit
    FUNCTION manifest_stage (p_lp IN load_permits%ROWTYPE) RETURN NUMBER
    IS
        v_stage NUMBER;
    BEGIN
        SELECT MIN(vm.mfst_stg_cd) INTO v_stage FROM vssl_mfsts vm
         WHERE vm.port_cd = p_lp.port_cd AND vm.mfst_type = p_lp.mfst_type
           AND vm.mfst_nbr = p_lp.mfst_nbr AND vm.mfst_dt = p_lp.mfst_dt;
        RETURN v_stage;
    END manifest_stage;

    FUNCTION departure_date (p_lp IN load_permits%ROWTYPE) RETURN DATE
    IS
        v_dt DATE;
    BEGIN
        SELECT MIN(vm.dptr_dt) INTO v_dt FROM vssl_mfsts vm
         WHERE vm.port_cd = p_lp.port_cd AND vm.mfst_type = p_lp.mfst_type
           AND vm.mfst_nbr = p_lp.mfst_nbr AND vm.mfst_dt = p_lp.mfst_dt;
        RETURN v_dt;
    END departure_date;

    -- :PARAMETER.P_COLL_ORD_EXIST (WHEN-NEW-RECORD-INSTANCE of every block): an open collection order of the permit
    FUNCTION collection_orders (p_lp IN load_permits%ROWTYPE) RETURN NUMBER
    IS
        v_cnt NUMBER := 0;
    BEGIN
        IF p_lp.pymt_sta_cd <> 4 THEN
            SELECT COUNT(*) INTO v_cnt FROM coll_orders co
             WHERE co.port_cd = p_lp.port_cd AND co.coll_ordr_type = 3 AND co.permit_nbr = p_lp.permit_nbr
               AND co.permit_dt = p_lp.permit_dt AND co.coll_ordr_sta <> 4;
        END IF;
        RETURN v_cnt;
    END collection_orders;

    -- MAKE_BLOCK_QUERY_ONLY of LOAD_PERMITS (and of the detail blocks for the last two rules)
    FUNCTION is_query_only (p_lp IN load_permits%ROWTYPE, p_agent IN NUMBER, p_usr_type IN NUMBER) RETURN BOOLEAN
    IS
    BEGIN
        IF p_lp.permit_nbr IS NULL THEN
            RETURN FALSE;
        END IF;
        IF p_agent IS NOT NULL AND p_lp.pymt_sta_cd <> 0 THEN
            RETURN TRUE;
        END IF;
        IF p_agent IS NULL AND p_lp.pymt_sta_cd NOT IN (0, 1) THEN
            RETURN TRUE;
        END IF;
        IF collection_orders(p_lp) > 0 THEN
            RETURN TRUE;
        END IF;
        RETURN p_usr_type = c_agent_user AND p_agent <> p_lp.shpg_agnt_nbr;
    END is_query_only;

    -- the detail blocks: query only for a collection order / another agent; TRANSHP_ITEMS insert / delete by status
    -- (TRANSHP_ITEMS.WHEN-NEW-RECORD-INSTANCE: agent PYMT_STA_CD 0, else 0 / 1)
    FUNCTION items_editable (p_lp IN load_permits%ROWTYPE, p_agent IN NUMBER, p_usr_type IN NUMBER) RETURN BOOLEAN
    IS
    BEGIN
        IF collection_orders(p_lp) > 0 OR (p_usr_type = c_agent_user AND p_agent <> p_lp.shpg_agnt_nbr) THEN
            RETURN FALSE;
        END IF;
        RETURN (p_agent IS NOT NULL AND p_lp.pymt_sta_cd = 0) OR (p_agent IS NULL AND p_lp.pymt_sta_cd IN (0, 1));
    END items_editable;

    FUNCTION permit_items (p_lp IN load_permits%ROWTYPE) RETURN NUMBER
    IS
        v_cnt NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_cnt FROM transhp_items tri
         WHERE tri.port_cd = p_lp.port_cd AND tri.permit_nbr = p_lp.permit_nbr AND tri.permit_dt = p_lp.permit_dt;
        RETURN v_cnt;
    END permit_items;

    FUNCTION storage_fees (p_lp IN load_permits%ROWTYPE) RETURN NUMBER
    IS
        v_fees NUMBER;
    BEGIN
        SELECT NVL(SUM(bsf.strg_fees), 0) INTO v_fees FROM bl_strg_fees bsf
         WHERE bsf.port_cd = p_lp.port_cd AND bsf.permit_nbr = p_lp.permit_nbr AND bsf.permit_dt = p_lp.permit_dt;
        RETURN v_fees;
    END storage_fees;

    -- PU CALC_ITEMS_STRG (the storage fees of the permit items; the tabs 2 / 3 follow LP_STRG_FEES)
    PROCEDURE calc_items_storage (p_lp IN load_permits%ROWTYPE)
    IS
        v_cnt NUMBER;
    BEGIN
        IF p_lp.pymt_sta_cd IN (3, 4) THEN
            RETURN;
        END IF;
        v_cnt := sea_shpmt.db_clc_itms_strg(p_lp.port_cd, p_lp.permit_nbr, p_lp.permit_dt, departure_date(p_lp));
        IF v_cnt = -1 THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 113);
        ELSIF v_cnt = -2 THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 114);
        ELSIF v_cnt = -3 THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 116);
        END IF;
    END calc_items_storage;

    -- PU SET_BL_STATUS: every item of the BL in the transhipment area attached (5) -> BL status 6, ACTIVITY 18-4-9
    PROCEDURE set_bl_status (p_port_cd IN NUMBER, p_mfst_type IN NUMBER, p_mfst_nbr IN NUMBER, p_mfst_dt IN DATE,
                             p_bl_seq IN NUMBER, p_curr_port_cd IN NUMBER, p_user_id IN VARCHAR2, p_ws_id IN VARCHAR2)
    IS
        v_min NUMBER;
    BEGIN
        SELECT MIN(vbi.item_sta_cd) INTO v_min FROM vssl_bl_items vbi
         WHERE vbi.port_cd = p_port_cd AND vbi.mfst_type = p_mfst_type AND vbi.mfst_nbr = p_mfst_nbr
           AND vbi.mfst_dt = p_mfst_dt AND vbi.bl_seq = p_bl_seq AND vbi.strg_loc_cd IN (3, 5);
        IF NVL(v_min, 1) = 5 THEN
            UPDATE vssl_bls vb SET vb.bl_sta_cd = 6
             WHERE vb.port_cd = p_port_cd AND vb.mfst_type = p_mfst_type AND vb.mfst_nbr = p_mfst_nbr
               AND vb.mfst_dt = p_mfst_dt AND vb.bl_seq = p_bl_seq;
            add_activity(c_subject_bl, 9, bl_key(p_port_cd, p_mfst_type, p_mfst_nbr, p_mfst_dt, p_bl_seq),
                         p_curr_port_cd, p_user_id, p_ws_id);
        END IF;
    END set_bl_status;

    -- the BL stage rules of KEY-DELREC / ON-INSERT / PRE-UPDATE / CHNG_CNTNR: an agent works on manifests in stage
    -- 2 / 3, the customs on 4 / 6
    PROCEDURE check_manifest_stage (p_lp IN load_permits%ROWTYPE, p_agent IN NUMBER, p_agent_msg IN NUMBER,
                                    p_customs_msg IN NUMBER)
    IS
        v_stage NUMBER := manifest_stage(p_lp);
    BEGIN
        IF p_agent IS NOT NULL AND v_stage NOT IN (2, 3) THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, p_agent_msg);
        ELSIF p_agent IS NULL AND v_stage NOT IN (4, 6) THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, p_customs_msg);
        END IF;
    END check_manifest_stage;

    -- the BL rows taken off the permit: items free again (1), BL status 35 / 1, fees deleted (KEY-DELREC, ACPTD_LP_DISCNCT_BL)
    PROCEDURE release_bl (p_lp IN load_permits%ROWTYPE, p_mfst_type IN NUMBER, p_mfst_nbr IN NUMBER, p_mfst_dt IN DATE,
                          p_bl_seq IN NUMBER, p_bl_status IN NUMBER)
    IS
    BEGIN
        UPDATE vssl_bl_items vbi SET vbi.item_sta_cd = 1
         WHERE vbi.port_cd = p_lp.port_cd AND vbi.mfst_type = p_mfst_type AND vbi.mfst_nbr = p_mfst_nbr
           AND vbi.mfst_dt = p_mfst_dt AND vbi.bl_seq = p_bl_seq
           AND NOT EXISTS (SELECT 1 FROM transhp_items ti
                            WHERE ti.port_cd = vbi.port_cd AND ti.mfst_type = vbi.mfst_type AND ti.mfst_nbr = vbi.mfst_nbr
                              AND ti.mfst_dt = vbi.mfst_dt AND ti.bl_seq = vbi.bl_seq AND ti.item_seq = vbi.item_seq
                              AND ti.last_paid_dt IS NULL);
        UPDATE vssl_bls vb SET vb.bl_sta_cd = p_bl_status
         WHERE vb.port_cd = p_lp.port_cd AND vb.mfst_type = p_mfst_type AND vb.mfst_nbr = p_mfst_nbr
           AND vb.mfst_dt = p_mfst_dt AND vb.bl_seq = p_bl_seq
           AND EXISTS (SELECT 1 FROM vssl_bl_items vbi
                        WHERE vbi.port_cd = vb.port_cd AND vbi.mfst_type = vb.mfst_type AND vbi.mfst_nbr = vb.mfst_nbr
                          AND vbi.mfst_dt = vb.mfst_dt AND vbi.bl_seq = vb.bl_seq AND vbi.item_sta_cd = 1);
        DELETE FROM bl_strg_fees bsf
         WHERE bsf.port_cd = p_lp.port_cd AND bsf.permit_nbr = p_lp.permit_nbr AND bsf.permit_dt = p_lp.permit_dt
           AND bsf.mfst_type = p_mfst_type AND bsf.mfst_nbr = p_mfst_nbr AND bsf.mfst_dt = p_mfst_dt
           AND bsf.bl_seq = p_bl_seq;
        DELETE FROM bl_fees_calc bfc
         WHERE bfc.port_cd = p_lp.port_cd AND bfc.permit_nbr = p_lp.permit_nbr AND bfc.permit_dt = p_lp.permit_dt
           AND bfc.mfst_type = p_mfst_type AND bfc.mfst_nbr = p_mfst_nbr AND bfc.mfst_dt = p_mfst_dt
           AND bfc.bl_seq = p_bl_seq;
    END release_bl;

    -- the BL status after a delete: 35 when the BL is in a storage request, else 1 (KEY-DELREC)
    FUNCTION released_bl_status (p_port_cd IN NUMBER, p_mfst_type IN NUMBER, p_mfst_nbr IN NUMBER, p_mfst_dt IN DATE,
                                 p_bl_seq IN NUMBER) RETURN NUMBER
    IS
        v_cnt NUMBER;
    BEGIN
        SELECT COUNT(1) INTO v_cnt FROM dual
         WHERE EXISTS (SELECT 1 FROM ba_strg_req_items bsri
                        WHERE bsri.port_cd = p_port_cd AND bsri.mfst_type = p_mfst_type AND bsri.mfst_nbr = p_mfst_nbr
                          AND bsri.mfst_dt = p_mfst_dt AND bsri.bl_seq = p_bl_seq);
        RETURN CASE WHEN v_cnt > 0 THEN 35 ELSE 1 END;
    END released_bl_status;

    -- PU NO_INSTS: BLs of the permit with customs instructions get status 33 (ACTIVITY 18-4-75); 1 = no instructions
    FUNCTION no_instructions (p_lp IN load_permits%ROWTYPE, p_curr_port_cd IN NUMBER, p_user_id IN VARCHAR2,
                              p_ws_id IN VARCHAR2) RETURN NUMBER
    IS
        v_found NUMBER := 0;
        v_hit   NUMBER;
    BEGIN
        FOR r IN (SELECT DISTINCT vb.port_cd, vb.mfst_type, vb.mfst_nbr, vb.mfst_dt, vb.bl_seq, vb.bl_nbr
                    FROM transhp_items tri, vssl_bls vb
                   WHERE tri.port_cd = p_lp.port_cd AND tri.permit_nbr = p_lp.permit_nbr AND tri.permit_dt = p_lp.permit_dt
                     AND vb.port_cd = tri.port_cd AND vb.mfst_type = tri.mfst_type AND vb.mfst_nbr = tri.mfst_nbr
                     AND vb.mfst_dt = tri.mfst_dt AND vb.bl_seq = tri.bl_seq AND vb.bl_sta_cd <> 33) LOOP
            v_hit := CASE WHEN sea_shpmt.chk_bl_insts(r.bl_nbr, 3) = 0 THEN 1 ELSE 0 END;
            IF v_hit = 0 THEN
                FOR n IN (SELECT DISTINCT vc.cntnr_mrk FROM vssl_bl_items vbi, vssl_cntnrs vc
                           WHERE vbi.port_cd = r.port_cd AND vbi.mfst_type = r.mfst_type AND vbi.mfst_nbr = r.mfst_nbr
                             AND vbi.mfst_dt = r.mfst_dt AND vbi.bl_seq = r.bl_seq AND vc.port_cd = vbi.port_cd
                             AND vc.mfst_type = vbi.mfst_type AND vc.mfst_nbr = vbi.mfst_nbr AND vc.mfst_dt = vbi.mfst_dt
                             AND vc.cntnr_seq = vbi.cntnr_seq) LOOP
                    IF sea_shpmt.chk_cntnr_insts(n.cntnr_mrk, 3) = 0 THEN
                        v_hit := 1;
                        EXIT;
                    END IF;
                END LOOP;
            END IF;
            IF v_hit = 1 THEN
                UPDATE vssl_bls vb SET vb.bl_sta_cd = 33
                 WHERE vb.port_cd = r.port_cd AND vb.mfst_type = r.mfst_type AND vb.mfst_nbr = r.mfst_nbr
                   AND vb.mfst_dt = r.mfst_dt AND vb.bl_seq = r.bl_seq;
                add_activity(c_subject_bl, 75, bl_key(r.port_cd, r.mfst_type, r.mfst_nbr, r.mfst_dt, r.bl_seq),
                             p_curr_port_cd, p_user_id, p_ws_id);
                v_found := v_found + 1;
            END IF;
        END LOOP;
        IF v_found = 0 THEN
            SELECT COUNT(*) INTO v_found FROM transhp_items tri, vssl_bls vb
             WHERE tri.port_cd = p_lp.port_cd AND tri.permit_nbr = p_lp.permit_nbr AND tri.permit_dt = p_lp.permit_dt
               AND vb.port_cd = tri.port_cd AND vb.mfst_type = tri.mfst_type AND vb.mfst_nbr = tri.mfst_nbr
               AND vb.mfst_dt = tri.mfst_dt AND vb.bl_seq = tri.bl_seq AND vb.bl_sta_cd = 33;
        END IF;
        RETURN CASE WHEN v_found > 0 THEN 0 ELSE 1 END;
    END no_instructions;

    -- PU CHK_DSP_BANK_RCPT: a paid collection order (status 2) of the permit -> PYMT_STA_CD 4, waiver 2, fees 4
    FUNCTION bank_receipt (p_lp IN load_permits%ROWTYPE, p_show_message IN BOOLEAN) RETURN BOOLEAN
    IS
        v_amount NUMBER;
        v_fees   NUMBER := storage_fees(p_lp);
        v_order  NUMBER;
    BEGIN
        IF p_lp.pymt_sta_cd = 4 THEN
            RETURN FALSE;
        END IF;
        SELECT SUM(NVL(cod.amt, 0) + NVL(cod.srce_port_amt, 0)) INTO v_amount
          FROM coll_orders co, coll_order_dtls cod
         WHERE co.port_cd = p_lp.port_cd AND co.coll_ordr_type = 3 AND co.permit_nbr = p_lp.permit_nbr
           AND co.permit_dt = p_lp.permit_dt AND co.coll_ordr_sta = 2 AND cod.port_cd = co.port_cd
           AND cod.coll_ordr_nbr = co.coll_ordr_nbr AND cod.coll_ordr_dt = co.coll_ordr_dt
           AND cod.coll_ordr_ctgry = co.coll_ordr_ctgry;
        IF v_amount < v_fees THEN
            IF p_show_message THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_amount_less || (v_fees - v_amount));
            END IF;
            RETURN FALSE;
        END IF;
        SELECT COUNT(*) INTO v_order FROM coll_orders co, bank_brnchs bb
         WHERE co.port_cd = p_lp.port_cd AND co.coll_ordr_type = 3 AND co.permit_nbr = p_lp.permit_nbr
           AND co.permit_dt = p_lp.permit_dt AND co.coll_ordr_sta = 2 AND bb.bank_cd = co.bank_cd
           AND bb.bank_brnch_cd = co.bank_brnch_cd;
        IF v_order = 0 THEN
            IF p_show_message THEN
                FORMS_APX.DISPLAY_ARABIC_ERROR(18, 117);
            END IF;
            RETURN FALSE;   -- SUGGESTION: Forms returns TRUE here without a message (STOP_CALC_STRG 1) - kept FALSE
        END IF;
        UPDATE load_permits lp SET lp.pymt_sta_cd = 4
         WHERE lp.port_cd = p_lp.port_cd AND lp.permit_nbr = p_lp.permit_nbr AND lp.permit_dt = p_lp.permit_dt;
        UPDATE trnshp_strg_wvrs tsw SET tsw.wvr_sta_cd = 2
         WHERE tsw.port_cd = p_lp.port_cd AND tsw.permit_nbr = p_lp.permit_nbr AND tsw.permit_dt = p_lp.permit_dt
           AND tsw.wvr_sta_cd = 1;
        -- Forms: WHERE PERMIT_NBR / PERMIT_DT only (every port) - the port is added here (spec D11)
        UPDATE bl_strg_fees bsf SET bsf.pymt_stat = 4
         WHERE bsf.port_cd = p_lp.port_cd AND bsf.permit_nbr = p_lp.permit_nbr AND bsf.permit_dt = p_lp.permit_dt;
        RETURN TRUE;
    END bank_receipt;

    -- PU ADJ_FUNS
    FUNCTION allowed_functions (p_lp IN load_permits%ROWTYPE, p_item_row_id IN VARCHAR2, p_fee_row_id IN VARCHAR2,
                                p_in_mfst_nbr IN NUMBER, p_agent IN NUMBER) RETURN VARCHAR2
    IS
        v_list  VARCHAR2(1000) := 'DISP_LP_BLS,DSP_LP_BLS,DSP_LP_BLS_INSTS';
        v_stage NUMBER;
        v_fees  NUMBER;
        v_items NUMBER;
        v_cnt   NUMBER;
        v_out   NUMBER;
        v_doc   NUMBER;
        v_order NUMBER;
        v_tri   transhp_items%ROWTYPE;
    BEGIN
        IF p_lp.permit_nbr IS NULL THEN
            RETURN NULL;
        END IF;
        v_stage := manifest_stage(p_lp);
        v_fees  := storage_fees(p_lp);
        v_items := permit_items(p_lp);
        IF p_item_row_id IS NOT NULL THEN
            BEGIN
                SELECT tri.* INTO v_tri FROM transhp_items tri WHERE tri.ROWID = CHARTOROWID(p_item_row_id);
            EXCEPTION
                WHEN NO_DATA_FOUND OR VALUE_ERROR OR SYS_INVALID_ROWID THEN
                    NULL;
            END;
        END IF;
        SELECT COUNT(*) INTO v_doc FROM doc_inses di
         WHERE di.coll_port_cd = p_lp.port_cd AND di.coll_permit_nbr = p_lp.permit_nbr AND di.coll_permit_dt = p_lp.permit_dt;
        SELECT COUNT(*) INTO v_order FROM coll_orders co
         WHERE co.port_cd = p_lp.port_cd AND co.coll_ordr_type = 3 AND co.permit_nbr = p_lp.permit_nbr
           AND co.permit_dt = p_lp.permit_dt AND co.coll_ordr_sta IN (1, 2);
        -- the inward manifest chosen in TRANSHP_ITEMS (here: the add-BL items) -> LOAD_ALL_BLS / DISCNCT_ALL_BLS
        IF p_in_mfst_nbr IS NOT NULL THEN
            IF (p_agent IS NOT NULL AND p_lp.pymt_sta_cd = 0 AND v_stage IN (2, 3))
               OR (p_agent IS NULL AND p_lp.pymt_sta_cd IN (0, 1) AND v_stage IN (4, 6)) THEN
                v_list := v_list || ',LOAD_ALL_BLS,DISCNCT_ALL_BLS';
            END IF;
        END IF;
        IF p_lp.pymt_sta_cd IN (2, 3) AND v_order = 0 THEN
            v_list := v_list || ',DISAPRV_LP';
        END IF;
        IF p_lp.pymt_sta_cd = 0 AND v_items > 0 THEN
            v_list := v_list || CASE WHEN p_agent IS NOT NULL THEN ',TRNFR_TO_RVIW' ELSE ',APPRV_LP' END;
        END IF;
        IF p_lp.pymt_sta_cd = 1 THEN
            v_list := v_list || ',APPRV_LP,BACK_FOR_CRRCT';
        END IF;
        IF p_lp.pymt_sta_cd = 2 AND v_fees > 0 THEN
            v_list := v_list || ',WVR_PYMT,PRINT_STRG';
        END IF;
        IF p_lp.pymt_sta_cd IN (0, 1, 2) AND v_items > 0 THEN
            -- the current item decides between CHNG_CNTNR / CNCL_CNTNR_CHNG (CHECK_FUNCTION); both on the menu
            IF v_tri.item_seq IS NULL OR v_tri.out_cntnr_seq IS NULL THEN
                v_list := v_list || ',CHNG_CNTNR';
            END IF;
            IF v_tri.item_seq IS NULL OR v_tri.out_cntnr_seq IS NOT NULL THEN
                v_list := v_list || ',CNCL_CNTNR_CHNG';
            END IF;
        END IF;
        IF (p_lp.pymt_sta_cd IN (2, 3) AND v_fees > 0) OR v_doc > 0 THEN
            v_list := v_list || ',RCPT_PYMT';
        END IF;
        IF p_lp.pymt_sta_cd NOT IN (3, 4) AND (v_fees > 0) THEN
            v_list := v_list || ',STRG_EXMT';
        END IF;
        IF p_lp.pymt_sta_cd >= 1 THEN
            v_list := v_list || ',PRINT_LP,PRINT_LP_DETAILS';
        END IF;
        IF p_lp.pymt_sta_cd = 4 THEN
            v_list := v_list || ',DISCNCT_BL';     -- CURR_BLOCK = BL_STRG_FEES: the current fees row (CHECK_FUNCTION)
            IF v_tri.item_seq IS NULL THEN
                v_list := v_list || ',ACPTD_LP_DEL_BL';
            ELSE
                SELECT COUNT(1) INTO v_cnt FROM bl_strg_fees bsf
                 WHERE bsf.port_cd = v_tri.port_cd AND bsf.mfst_type = v_tri.mfst_type AND bsf.mfst_nbr = v_tri.mfst_nbr
                   AND bsf.mfst_dt = v_tri.mfst_dt AND bsf.bl_seq = v_tri.bl_seq AND bsf.permit_nbr = v_tri.permit_nbr
                   AND bsf.permit_dt = v_tri.permit_dt;
                IF v_cnt = 0 THEN
                    v_list := v_list || ',ACPTD_LP_DEL_BL';
                END IF;
            END IF;
        END IF;
        IF v_items > 0 AND ((p_agent IS NOT NULL AND p_lp.pymt_sta_cd = 0 AND v_stage IN (2, 3))
                            OR (p_agent IS NULL AND p_lp.pymt_sta_cd IN (0, 1) AND v_stage IN (4, 6))) THEN
            v_list := v_list || ',UPDT_PERMIT_HDR';
        END IF;
        IF collection_orders(p_lp) > 0 THEN
            v_list := 'DISP_LP_BLS,DSP_LP_BLS,DSP_LP_BLS_INSTS,PRINT_STRG';
        END IF;
        v_out := 0;   -- (no further rule)
        RETURN v_list;
    END allowed_functions;

    -- the TRANSHP_ITEMS row of the grid (ROWID), of the open permit
    FUNCTION item_row (p_lp IN load_permits%ROWTYPE, p_row_id IN VARCHAR2) RETURN transhp_items%ROWTYPE
    IS
        v_row transhp_items%ROWTYPE;
    BEGIN
        IF p_row_id IS NOT NULL THEN
            SELECT tri.* INTO v_row FROM transhp_items tri
             WHERE tri.ROWID = CHARTOROWID(p_row_id) AND tri.port_cd = p_lp.port_cd
               AND tri.permit_nbr = p_lp.permit_nbr AND tri.permit_dt = p_lp.permit_dt;
        END IF;
        RETURN v_row;
    EXCEPTION
        WHEN NO_DATA_FOUND OR VALUE_ERROR OR SYS_INVALID_ROWID THEN
            RETURN v_row;
    END item_row;

    FUNCTION fee_row (p_lp IN load_permits%ROWTYPE, p_row_id IN VARCHAR2) RETURN bl_strg_fees%ROWTYPE
    IS
        v_row bl_strg_fees%ROWTYPE;
    BEGIN
        IF p_row_id IS NOT NULL THEN
            SELECT bsf.* INTO v_row FROM bl_strg_fees bsf
             WHERE bsf.ROWID = CHARTOROWID(p_row_id) AND bsf.port_cd = p_lp.port_cd
               AND bsf.permit_nbr = p_lp.permit_nbr AND bsf.permit_dt = p_lp.permit_dt;
        END IF;
        RETURN v_row;
    EXCEPTION
        WHEN NO_DATA_FOUND OR VALUE_ERROR OR SYS_INVALID_ROWID THEN
            RETURN v_row;
    END fee_row;

    -- PU ISSUE_WAIVER: open waivers of the agent (18-123), maximum fees (18-124), WVR_NBR of the fiscal year
    PROCEDURE issue_waiver (p_lp IN load_permits%ROWTYPE, p_curr_port_cd IN NUMBER)
    IS
        v_days     NUMBER := TO_NUMBER(port_setting('MSFN_WVR_ALWD_DAYS'));
        v_max_fees NUMBER := TO_NUMBER(port_setting('WVR_MAX_TRNSHP_STRG'));
        v_open_dt  DATE;
        v_open_cnt NUMBER;
        v_year_dt  DATE;
        v_error    VARCHAR2(1000);
        v_nbr      NUMBER;
    BEGIN
        SELECT MIN(tsw.wvr_dt), COUNT(*) INTO v_open_dt, v_open_cnt FROM trnshp_strg_wvrs tsw
         WHERE tsw.shpg_agnt_nbr = p_lp.shpg_agnt_nbr AND tsw.wvr_sta_cd = 1;
        IF v_open_dt IS NOT NULL THEN
            IF hijdate_db.hij_date_diff_in_days(v_open_dt, FORMS_APX.CUR_HIJ_DATE) >= v_days THEN
                FORMS_APX.DISPLAY_ARABIC_ERROR(18, 123);
            END IF;
            v_open_cnt := 0;
        END IF;
        IF v_open_cnt > 0 THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 123);
        END IF;
        IF storage_fees(p_lp) > v_max_fees THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 124);
        END IF;
        v_year_dt := revenue.get_fiscal_year_start(FORMS_APX.CUR_HIJ_DATE, v_error);   -- TODO: MISSING SOURCE REVENUE (DB package, as SPSS2110)
        IF v_year_dt IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(NVL(v_error, c_msg_fiscal_year));
        END IF;
        SELECT NVL(MAX(tsw.wvr_nbr), 0) + 1 INTO v_nbr FROM trnshp_strg_wvrs tsw
         WHERE tsw.port_cd = p_curr_port_cd AND TO_CHAR(tsw.wvr_dt, 'YYYY-MM-MI') >= TO_CHAR(v_year_dt, 'YYYY-MM-MI');
        INSERT INTO trnshp_strg_wvrs (port_cd, permit_nbr, permit_dt, shpg_agnt_nbr, wvr_nbr, wvr_dt, wvr_sta_cd)
        VALUES (p_lp.port_cd, p_lp.permit_nbr, p_lp.permit_dt, p_lp.shpg_agnt_nbr, v_nbr, FORMS_APX.CUR_HIJ_DATE, 1);
        UPDATE load_permits lp SET lp.pymt_sta_cd = 3
         WHERE lp.port_cd = p_lp.port_cd AND lp.permit_nbr = p_lp.permit_nbr AND lp.permit_dt = p_lp.permit_dt;
    END issue_waiver;

    -- PU LOAD_ALL_BLS: every BL of the inward manifest in the transhipment area (agent rule of MSFN_NOT_CHK_AGNT_DT)
    FUNCTION load_all_bls (p_lp IN load_permits%ROWTYPE, p_mfst_type IN NUMBER, p_mfst_nbr IN NUMBER, p_mfst_dt IN DATE,
                           p_curr_port_cd IN NUMBER, p_user_id IN VARCHAR2, p_ws_id IN VARCHAR2) RETURN NUMBER
    IS
        v_agent_dt  VARCHAR2(100) := NVL(port_setting('MSFN_NOT_CHK_AGNT_DT'), '01-01-1300');
        v_mfst_agnt NUMBER;
        v_wrong     NUMBER;
        v_free      NUMBER;
        v_bls       NUMBER := 0;
        v_seq       NUMBER;
        v_dptr      DATE := departure_date(p_lp);
    BEGIN
        SELECT MIN(vm.shpg_agnt_nbr) INTO v_mfst_agnt FROM vssl_mfsts vm
         WHERE vm.port_cd = p_lp.port_cd AND vm.mfst_type = p_mfst_type AND vm.mfst_nbr = p_mfst_nbr AND vm.mfst_dt = p_mfst_dt;
        FOR r IN (SELECT vb.bl_seq, vb.bl_sta_cd, vb.shpg_agnt_nbr FROM vssl_bls vb
                   WHERE vb.port_cd = p_lp.port_cd AND vb.mfst_type = p_mfst_type AND vb.mfst_nbr = p_mfst_nbr
                     AND vb.mfst_dt = p_mfst_dt AND vb.strg_loc_cd IN (3, 5) AND vb.bl_stg_cd IN (4, 5)
                     AND vb.bl_sta_cd <> 33
                     AND TO_CHAR(vb.bl_unld_dt, 'RRRR-MM-MI') <= TO_CHAR(v_dptr, 'RRRR-MM-MI')) LOOP
            v_wrong := 0;
            IF r.bl_sta_cd NOT IN (0, 1) THEN
                SELECT COUNT(1) INTO v_free FROM vssl_bl_items vbi
                 WHERE vbi.port_cd = p_lp.port_cd AND vbi.mfst_type = p_mfst_type AND vbi.mfst_nbr = p_mfst_nbr
                   AND vbi.mfst_dt = p_mfst_dt AND vbi.bl_seq = r.bl_seq AND vbi.strg_loc_cd IN (3, 5)
                   AND vbi.item_sta_cd IN (0, 1)
                   AND NOT EXISTS (SELECT 1 FROM transhp_items tri
                                    WHERE tri.port_cd = vbi.port_cd AND tri.mfst_type = vbi.mfst_type
                                      AND tri.mfst_nbr = vbi.mfst_nbr AND tri.mfst_dt = vbi.mfst_dt
                                      AND tri.bl_seq = vbi.bl_seq AND tri.item_seq = vbi.item_seq
                                      AND tri.last_paid_dt IS NULL);
                v_wrong := CASE WHEN v_free = 0 THEN 1 ELSE 0 END;
            END IF;
            IF v_wrong = 0 AND TO_CHAR(p_mfst_dt, 'RRRR-MM-MI') >= v_agent_dt
               AND p_lp.shpg_agnt_nbr <> r.shpg_agnt_nbr AND p_lp.shpg_agnt_nbr <> v_mfst_agnt THEN
                v_wrong := 1;
            END IF;
            IF v_wrong = 0 THEN
                FOR i IN (SELECT vbi.item_seq FROM vssl_bl_items vbi
                           WHERE vbi.port_cd = p_lp.port_cd AND vbi.mfst_type = p_mfst_type AND vbi.mfst_nbr = p_mfst_nbr
                             AND vbi.mfst_dt = p_mfst_dt AND vbi.bl_seq = r.bl_seq AND vbi.strg_loc_cd = 3
                             AND NVL(vbi.item_sta_cd, 1) = 1
                           ORDER BY vbi.item_seq) LOOP
                    SELECT NVL(MAX(tri.prcsd_item_seq), 0) + 1 INTO v_seq FROM transhp_items tri
                     WHERE tri.port_cd = p_lp.port_cd AND tri.permit_nbr = p_lp.permit_nbr AND tri.permit_dt = p_lp.permit_dt;
                    BEGIN
                        INSERT INTO transhp_items (port_cd, permit_nbr, permit_dt, prcsd_item_seq, mfst_type, mfst_nbr,
                                                   mfst_dt, bl_seq, item_seq)
                        VALUES (p_lp.port_cd, p_lp.permit_nbr, p_lp.permit_dt, v_seq, p_mfst_type, p_mfst_nbr,
                                p_mfst_dt, r.bl_seq, i.item_seq);
                        UPDATE vssl_bl_items vbi SET vbi.item_sta_cd = 5
                         WHERE vbi.port_cd = p_lp.port_cd AND vbi.mfst_type = p_mfst_type AND vbi.mfst_nbr = p_mfst_nbr
                           AND vbi.mfst_dt = p_mfst_dt AND vbi.bl_seq = r.bl_seq AND vbi.item_seq = i.item_seq;
                    EXCEPTION
                        WHEN DUP_VAL_ON_INDEX THEN
                            NULL;
                    END;
                END LOOP;
                v_bls := v_bls + 1;
                set_bl_status(p_lp.port_cd, p_mfst_type, p_mfst_nbr, p_mfst_dt, r.bl_seq, p_curr_port_cd, p_user_id, p_ws_id);
            END IF;
        END LOOP;
        RETURN v_bls;
    END load_all_bls;

    -- PU DISCNCT_ALL_BLS: every item of the inward manifest taken off the permit (BLs with instructions 33 stay)
    FUNCTION disconnect_all_bls (p_lp IN load_permits%ROWTYPE, p_mfst_type IN NUMBER, p_mfst_nbr IN NUMBER,
                                 p_mfst_dt IN DATE) RETURN NUMBER
    IS
        TYPE t_keys IS TABLE OF transhp_items%ROWTYPE INDEX BY PLS_INTEGER;
        v_items t_keys;
        v_cnt   NUMBER := 0;
    BEGIN
        SELECT tri.* BULK COLLECT INTO v_items FROM transhp_items tri, vssl_bls vb
         WHERE tri.port_cd = p_lp.port_cd AND tri.permit_nbr = p_lp.permit_nbr AND tri.permit_dt = p_lp.permit_dt
           AND tri.mfst_type = p_mfst_type AND tri.mfst_nbr = p_mfst_nbr AND tri.mfst_dt = p_mfst_dt
           AND vb.port_cd = tri.port_cd AND vb.mfst_type = tri.mfst_type AND vb.mfst_nbr = tri.mfst_nbr
           AND vb.mfst_dt = tri.mfst_dt AND vb.bl_seq = tri.bl_seq AND vb.bl_sta_cd <> 33;
        DELETE FROM transhp_items tri
         WHERE tri.port_cd = p_lp.port_cd AND tri.permit_nbr = p_lp.permit_nbr AND tri.permit_dt = p_lp.permit_dt
           AND tri.mfst_type = p_mfst_type AND tri.mfst_nbr = p_mfst_nbr AND tri.mfst_dt = p_mfst_dt
           AND NOT EXISTS (SELECT 1 FROM vssl_bls vb
                            WHERE vb.port_cd = tri.port_cd AND vb.mfst_type = tri.mfst_type AND vb.mfst_nbr = tri.mfst_nbr
                              AND vb.mfst_dt = tri.mfst_dt AND vb.bl_seq = tri.bl_seq AND vb.bl_sta_cd = 33);
        FOR i IN 1 .. v_items.COUNT LOOP
            v_cnt := v_cnt + 1;
            -- release_bl per BL (items 1, BL status 1, fees): once for each BL of the list
            IF i = 1 OR v_items(i).bl_seq <> v_items(i - 1).bl_seq THEN
                release_bl(p_lp, p_mfst_type, p_mfst_nbr, p_mfst_dt, v_items(i).bl_seq, 1);
            END IF;
        END LOOP;
        IF v_cnt = 0 THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 119);
        END IF;
        RETURN v_cnt;
    END disconnect_all_bls;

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
        P_PAGE_PK := FORMS_APX.ROWID_FROM_URL(P_PAGE_PK);
        SELECT COUNT(*) INTO v_cnt FROM load_permits lp WHERE lp.ROWID = CHARTOROWID(P0_PAGE_PK_CHECK.P_PAGE_PK);
        IF v_cnt = 0 THEN
            P_PAGE_PK := NULL;
        END IF;
    EXCEPTION
        WHEN OTHERS THEN   -- not a ROWID (ORA-01410)
            P_PAGE_PK := NULL;
    END P0_PAGE_PK_CHECK;

    -- =========================================================================
    -- BLOCK LOAD_PERMITS
    -- =========================================================================
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_MFST_PORT_CD IN     NUMBER,
                                      P_MFST_TYPE     IN     NUMBER,
                                      P_MFST_NBR      IN     NUMBER,
                                      P_MFST_DT       IN     VARCHAR2,
                                      P_PAGE_PK       IN OUT VARCHAR2)
    IS
        v_dt DATE := FORMS_APX.HIJRI_TEXT_TO_DATE(P_MFST_DT);
    BEGIN
        IF P_PAGE_PK IS NOT NULL OR P_MFST_PORT_CD IS NULL OR P_MFST_NBR IS NULL OR v_dt IS NULL OR P_MFST_TYPE IS NULL THEN
            RETURN;
        END IF;
        SELECT MIN(rid) KEEP (DENSE_RANK FIRST ORDER BY permit_dt DESC) INTO WHEN_NEW_FORM_INSTANCE.P_PAGE_PK
          FROM (SELECT ROWIDTOCHAR(lp.ROWID) rid, lp.permit_dt FROM load_permits lp
                 WHERE lp.port_cd = WHEN_NEW_FORM_INSTANCE.P_MFST_PORT_CD AND lp.mfst_type = WHEN_NEW_FORM_INSTANCE.P_MFST_TYPE
                   AND lp.mfst_nbr = WHEN_NEW_FORM_INSTANCE.P_MFST_NBR AND lp.mfst_dt = v_dt);
    END WHEN_NEW_FORM_INSTANCE;

    PROCEDURE WHEN_CREATE_RECORD (P_CURR_PORT_CD          IN     NUMBER,
                                  V_USR_TYPE              IN     NUMBER,
                                  APP_P_SHPG_AGNT_NBR     IN     NUMBER,
                                  P_MFST_PORT_CD          IN     NUMBER,
                                  APP_P_MFST_TYPE         IN     NUMBER,
                                  APP_P_MFST_NBR          IN     NUMBER,
                                  APP_P_MFST_DT           IN     VARCHAR2,
                                  P_PORT_CD               IN OUT NUMBER,
                                  P_SDP_PORT_NAME            OUT VARCHAR2,
                                  P_SHPG_AGNT_NBR         IN OUT NUMBER,
                                  P_AGNT_ARBC_NAME           OUT VARCHAR2,
                                  P_MFST_TYPE             IN OUT NUMBER,
                                  P_MFST_NBR              IN OUT NUMBER,
                                  P_MFST_DT               IN OUT VARCHAR2,
                                  P_SHIP_CD                  OUT NUMBER,
                                  P_L_SHP_VSSL_ARBC_NAME     OUT VARCHAR2,
                                  P_VM_ARRVL_DT              OUT VARCHAR2,
                                  P_VM_DPTR_DT               OUT VARCHAR2,
                                  P_PERMIT_DT             IN OUT VARCHAR2)
    IS
        v_dt DATE := FORMS_APX.HIJRI_TEXT_TO_DATE(APP_P_MFST_DT);
    BEGIN
        -- the manifest of the caller (:PARAMETER.P_MFST_*), checked with 18-570
        IF P_MFST_PORT_CD IS NOT NULL AND APP_P_MFST_NBR IS NOT NULL AND v_dt IS NOT NULL AND APP_P_MFST_TYPE IS NOT NULL
           AND P_MFST_NBR IS NULL THEN
            BEGIN
                SELECT vm.ship_cd, shp.vssl_arbc_name, FORMS_APX.HIJRI_TEXT(vm.arrvl_dt), FORMS_APX.HIJRI_TEXT(vm.dptr_dt)
                  INTO WHEN_CREATE_RECORD.P_SHIP_CD, WHEN_CREATE_RECORD.P_L_SHP_VSSL_ARBC_NAME, WHEN_CREATE_RECORD.P_VM_ARRVL_DT, WHEN_CREATE_RECORD.P_VM_DPTR_DT
                  FROM vssl_mfsts vm, ships shp
                 WHERE vm.port_cd = WHEN_CREATE_RECORD.P_MFST_PORT_CD AND vm.mfst_type = WHEN_CREATE_RECORD.APP_P_MFST_TYPE
                   AND vm.mfst_nbr = WHEN_CREATE_RECORD.APP_P_MFST_NBR AND vm.mfst_dt = v_dt
                   AND shp.port_cd = vm.port_cd AND shp.ship_cd = vm.ship_cd;
            EXCEPTION
                WHEN NO_DATA_FOUND THEN
                    FORMS_APX.DISPLAY_ARABIC_ERROR(18, 570);
            END;
            P_PORT_CD   := P_MFST_PORT_CD;
            P_MFST_TYPE := APP_P_MFST_TYPE;
            P_MFST_NBR  := APP_P_MFST_NBR;
            P_MFST_DT   := FORMS_APX.HIJRI_TEXT(v_dt);
        END IF;
        IF P_PORT_CD IS NULL AND P_CURR_PORT_CD IS NOT NULL AND P_CURR_PORT_CD <> 99 THEN
            P_PORT_CD := P_CURR_PORT_CD;
        END IF;
        IF P_PORT_CD IS NOT NULL THEN
            SELECT MIN(sdp.port_name) INTO WHEN_CREATE_RECORD.P_SDP_PORT_NAME FROM sd_ports sdp WHERE sdp.port_cd = WHEN_CREATE_RECORD.P_PORT_CD;
        END IF;
        IF V_USR_TYPE = c_agent_user THEN
            P_SHPG_AGNT_NBR := APP_P_SHPG_AGNT_NBR;
        END IF;
        IF P_SHPG_AGNT_NBR IS NOT NULL THEN
            SELECT MIN(shag.agnt_arbc_name) INTO WHEN_CREATE_RECORD.P_AGNT_ARBC_NAME FROM shpg_agnts shag
             WHERE shag.shpg_agnt_nbr = WHEN_CREATE_RECORD.P_SHPG_AGNT_NBR;
        END IF;
        P_MFST_TYPE := NVL(P_MFST_TYPE, 5);              -- MFST_TYPE initial value 5
        P_PERMIT_DT := NVL(P_PERMIT_DT, FORMS_APX.HIJRI_TEXT(FORMS_APX.CUR_HIJ_DATE));
    END WHEN_CREATE_RECORD;

    PROCEDURE POST_QUERY (P_PAGE_PK              IN     VARCHAR2,
                          P_SDP_PORT_NAME           OUT VARCHAR2,
                          P_AGNT_ARBC_NAME          OUT VARCHAR2,
                          P_SHIP_CD                 OUT NUMBER,
                          P_L_SHP_VSSL_ARBC_NAME    OUT VARCHAR2,
                          P_VM_ARRVL_DT             OUT VARCHAR2,
                          P_VM_DPTR_DT              OUT VARCHAR2,
                          P_CRTY_ARBC_NAME          OUT VARCHAR2,
                          P_PORT_ENG_NAME           OUT VARCHAR2,
                          P_LP_TOT_BLS              OUT NUMBER,
                          P_LP_TOT_CNTNRS           OUT NUMBER,
                          P_LP_TOT_CARS             OUT NUMBER,
                          P_LP_STRG_FEES            OUT NUMBER,
                          P_DOC_INS_NBR             OUT VARCHAR2,
                          P_DOC_INS_DT              OUT VARCHAR2,
                          P_MANIFEST_ROW_ID         OUT VARCHAR2)
    IS
        v_lp load_permits%ROWTYPE := permit_row(P_PAGE_PK);
    BEGIN
        IF v_lp.permit_nbr IS NULL THEN
            RETURN;
        END IF;
        SELECT MIN(ROWIDTOCHAR(vm.ROWID)), MIN(vm.ship_cd), MIN(shp.vssl_arbc_name),
               MIN(FORMS_APX.HIJRI_TEXT(vm.arrvl_dt)), MIN(FORMS_APX.HIJRI_TEXT(vm.dptr_dt))
          INTO POST_QUERY.P_MANIFEST_ROW_ID, POST_QUERY.P_SHIP_CD, POST_QUERY.P_L_SHP_VSSL_ARBC_NAME, POST_QUERY.P_VM_ARRVL_DT, POST_QUERY.P_VM_DPTR_DT
          FROM vssl_mfsts vm, ships shp
         WHERE vm.port_cd = v_lp.port_cd AND vm.mfst_type = v_lp.mfst_type AND vm.mfst_nbr = v_lp.mfst_nbr
           AND vm.mfst_dt = v_lp.mfst_dt AND shp.port_cd (+) = vm.port_cd AND shp.ship_cd (+) = vm.ship_cd;
        SELECT MIN(sdp.port_name) INTO POST_QUERY.P_SDP_PORT_NAME FROM sd_ports sdp WHERE sdp.port_cd = v_lp.port_cd;
        SELECT MIN(shag.agnt_arbc_name) INTO POST_QUERY.P_AGNT_ARBC_NAME FROM shpg_agnts shag
         WHERE shag.shpg_agnt_nbr = v_lp.shpg_agnt_nbr;
        SELECT MIN(ctry.crty_arbc_name) INTO POST_QUERY.P_CRTY_ARBC_NAME FROM countries ctry WHERE ctry.ctry_cd = v_lp.ctry_cd;
        SELECT MIN(fp.port_eng_name) INTO POST_QUERY.P_PORT_ENG_NAME FROM foriegn_ports fp
         WHERE fp.ctry_cd = v_lp.ctry_cd AND fp.port_cd = v_lp.frgn_port_cd AND fp.port_type_cd = v_lp.port_type_cd;
        -- PU DSP_TOT_CNTNRS_VHCLS
        SELECT COUNT(DISTINCT tri.bl_seq || '!' || tri.mfst_nbr || '!' || tri.mfst_type || '!' || tri.mfst_dt)
          INTO POST_QUERY.P_LP_TOT_BLS FROM transhp_items tri
         WHERE tri.port_cd = v_lp.port_cd AND tri.permit_nbr = v_lp.permit_nbr AND tri.permit_dt = v_lp.permit_dt;
        SELECT COUNT(*) INTO POST_QUERY.P_LP_TOT_CNTNRS
          FROM (SELECT DISTINCT vbi.port_cd, vbi.mfst_type, vbi.mfst_nbr, vbi.mfst_dt, vbi.cntnr_seq
                  FROM transhp_items ti, vssl_bl_items vbi
                 WHERE ti.port_cd = v_lp.port_cd AND ti.permit_nbr = v_lp.permit_nbr AND ti.permit_dt = v_lp.permit_dt
                   AND vbi.port_cd = ti.port_cd AND vbi.mfst_type = ti.mfst_type AND vbi.mfst_nbr = ti.mfst_nbr
                   AND vbi.mfst_dt = ti.mfst_dt AND vbi.bl_seq = ti.bl_seq AND vbi.item_seq = ti.item_seq
                   AND vbi.cntnr_seq IS NOT NULL);
        SELECT NVL(SUM(vbi.actl_qty), 0) INTO POST_QUERY.P_LP_TOT_CARS
          FROM vssl_bl_items vbi, sea_goods_types sgt, transhp_items ti
         WHERE ti.port_cd = v_lp.port_cd AND ti.permit_nbr = v_lp.permit_nbr AND ti.permit_dt = v_lp.permit_dt
           AND vbi.port_cd = ti.port_cd AND vbi.mfst_type = ti.mfst_type AND vbi.mfst_nbr = ti.mfst_nbr
           AND vbi.mfst_dt = ti.mfst_dt AND vbi.bl_seq = ti.bl_seq AND vbi.item_seq = ti.item_seq
           AND sgt.gds_type_cd = vbi.gds_type_cd AND sgt.mark_req = 1;
        P_LP_STRG_FEES := storage_fees(v_lp);
        SELECT MIN(di.doc_ins_nbr), MIN(FORMS_APX.HIJRI_TEXT(di.doc_ins_dt)) INTO POST_QUERY.P_DOC_INS_NBR, POST_QUERY.P_DOC_INS_DT
          FROM doc_inses di
         WHERE di.coll_port_cd = v_lp.port_cd AND di.coll_permit_nbr = v_lp.permit_nbr AND di.coll_permit_dt = v_lp.permit_dt;
    END POST_QUERY;

    PROCEDURE RECORD_STATE (P_PAGE_PK           IN     VARCHAR2,
                            APP_P_SHPG_AGNT_NBR IN     NUMBER,
                            V_USR_TYPE          IN     NUMBER,
                            P_UPDATE_HEADER     IN     VARCHAR2,
                            P_QUERY_ONLY           OUT VARCHAR2,
                            P_HEADER_LOCKED        OUT VARCHAR2)
    IS
        v_lp load_permits%ROWTYPE := permit_row(P_PAGE_PK);
    BEGIN
        P_QUERY_ONLY    := CASE WHEN is_query_only(v_lp, APP_P_SHPG_AGNT_NBR, V_USR_TYPE) THEN 'Y' ELSE 'N' END;
        P_HEADER_LOCKED := CASE WHEN v_lp.permit_nbr IS NOT NULL AND permit_items(v_lp) > 0
                                     AND NVL(P_UPDATE_HEADER, 'N') <> 'Y' THEN 'Y' ELSE 'N' END;
    END RECORD_STATE;

    PROCEDURE CHECK_BANK_RECEIPT (P_PAGE_PK IN VARCHAR2)
    IS
        v_lp load_permits%ROWTYPE := permit_row(P_PAGE_PK);
        v_ok BOOLEAN;
    BEGIN
        IF v_lp.permit_nbr IS NOT NULL THEN
            v_ok := bank_receipt(v_lp, FALSE);
        END IF;
    END CHECK_BANK_RECEIPT;

    FUNCTION STORAGE_TABS_VISIBLE (P_PAGE_PK IN VARCHAR2)
       RETURN BOOLEAN
    IS
        v_lp load_permits%ROWTYPE := permit_row(P_PAGE_PK);
    BEGIN
        RETURN v_lp.permit_nbr IS NOT NULL AND (v_lp.pymt_sta_cd IN (3, 4) OR storage_fees(v_lp) > 0);
    END STORAGE_TABS_VISIBLE;

    FUNCTION PORT_CD_VALIDATION (P_PORT_CD IN NUMBER)
       RETURN VARCHAR2
    IS
        v_cnt NUMBER;
    BEGIN
        IF P_PORT_CD IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(*) INTO v_cnt FROM sd_ports sdp WHERE sdp.port_cd = PORT_CD_VALIDATION.P_PORT_CD AND sdp.port_status = 1;
        RETURN CASE WHEN v_cnt = 0 THEN FORMS_APX.ARABIC_MESSAGE(18, 200) END;
    END PORT_CD_VALIDATION;

    FUNCTION SHPG_AGNT_NBR_VALIDATION (P_SHPG_AGNT_NBR IN NUMBER)
       RETURN VARCHAR2
    IS
        v_error VARCHAR2(1000);
        v_edi   VARCHAR2(100);
        v_cnt   NUMBER;
    BEGIN
        IF P_SHPG_AGNT_NBR IS NULL THEN
            RETURN NULL;
        END IF;
        IF sea_shpmt.chk_agnt_is_actv(P_SHPG_AGNT_NBR, v_error, v_edi) = 0 THEN
            RETURN v_error;
        END IF;
        SELECT COUNT(*) INTO v_cnt FROM shpg_agnts shag WHERE shag.shpg_agnt_nbr = SHPG_AGNT_NBR_VALIDATION.P_SHPG_AGNT_NBR;
        RETURN CASE WHEN v_cnt = 0 THEN c_msg_agent_none END;
    END SHPG_AGNT_NBR_VALIDATION;

    FUNCTION MFST_NBR_VALIDATION (P_PORT_CD   IN NUMBER,
                                  P_MFST_TYPE IN NUMBER,
                                  P_MFST_NBR  IN NUMBER,
                                  P_MFST_DT   IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_cnt NUMBER;
    BEGIN
        IF P_MFST_NBR IS NULL THEN
            RETURN NULL;
        END IF;
        IF P_MFST_TYPE NOT IN (2, 5) THEN
            RETURN c_msg_manifest_none;                     -- MFST_TYPE.WHEN-VALIDATE-ITEM: only 2 / 5
        END IF;
        SELECT COUNT(*) INTO v_cnt FROM vssl_mfsts vm, ships shp
         WHERE vm.port_cd = MFST_NBR_VALIDATION.P_PORT_CD AND vm.mfst_type = MFST_NBR_VALIDATION.P_MFST_TYPE
           AND vm.mfst_nbr = MFST_NBR_VALIDATION.P_MFST_NBR
           AND (MFST_NBR_VALIDATION.P_MFST_DT IS NULL OR vm.mfst_dt = FORMS_APX.HIJRI_TEXT_TO_DATE(MFST_NBR_VALIDATION.P_MFST_DT))
           AND shp.port_cd = vm.port_cd AND shp.ship_cd = vm.ship_cd;
        RETURN CASE WHEN v_cnt = 0 THEN FORMS_APX.ARABIC_MESSAGE(18, 570) END;
    END MFST_NBR_VALIDATION;

    PROCEDURE MFST_NBR_WHEN_VALIDATE_ITEM (P_PORT_CD   IN     NUMBER,
                                           P_MFST_TYPE IN     NUMBER,
                                           P_MFST_NBR  IN     NUMBER,
                                           P_MFST_DT   IN     VARCHAR2,
                                           P_SHIP_CD      OUT NUMBER)
    IS
    BEGIN
        SELECT MIN(vm.ship_cd) INTO MFST_NBR_WHEN_VALIDATE_ITEM.P_SHIP_CD FROM vssl_mfsts vm
         WHERE vm.port_cd = MFST_NBR_WHEN_VALIDATE_ITEM.P_PORT_CD AND vm.mfst_type = MFST_NBR_WHEN_VALIDATE_ITEM.P_MFST_TYPE
           AND vm.mfst_nbr = MFST_NBR_WHEN_VALIDATE_ITEM.P_MFST_NBR
           AND vm.mfst_dt = FORMS_APX.HIJRI_TEXT_TO_DATE(MFST_NBR_WHEN_VALIDATE_ITEM.P_MFST_DT);
    END MFST_NBR_WHEN_VALIDATE_ITEM;

    FUNCTION CTRY_CD_VALIDATION (P_CTRY_CD IN NUMBER)
       RETURN VARCHAR2
    IS
        v_cnt NUMBER;
    BEGIN
        IF P_CTRY_CD IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(*) INTO v_cnt FROM countries ctry WHERE ctry.ctry_cd = CTRY_CD_VALIDATION.P_CTRY_CD AND ctry.ctry_status = 1;
        RETURN CASE WHEN v_cnt = 0 THEN FORMS_APX.ARABIC_MESSAGE(18, 720) END;
    END CTRY_CD_VALIDATION;

    FUNCTION FRGN_PORT_CD_VALIDATION (P_CTRY_CD      IN NUMBER,
                                      P_FRGN_PORT_CD IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_cnt NUMBER;
    BEGIN
        IF P_CTRY_CD IS NULL OR P_FRGN_PORT_CD IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(*) INTO v_cnt FROM foriegn_ports fp
         WHERE fp.ctry_cd = FRGN_PORT_CD_VALIDATION.P_CTRY_CD AND fp.port_cd = FRGN_PORT_CD_VALIDATION.P_FRGN_PORT_CD
           AND fp.port_type_cd = 1 AND fp.port_status = 1;
        RETURN CASE WHEN v_cnt = 0 THEN FORMS_APX.ARABIC_MESSAGE(18, 725) END;
    END FRGN_PORT_CD_VALIDATION;

    PROCEDURE PRE_INSERT (P_PORT_CD          IN     NUMBER,
                          P_SHPG_AGNT_NBR    IN     NUMBER,
                          P_PERMIT_DT        IN OUT VARCHAR2,
                          P_PERMIT_NBR          OUT NUMBER,
                          P_PORT_TYPE_CD     IN OUT NUMBER,
                          P_PYMT_STA_CD      IN OUT NUMBER,
                          P_CURR_PORT_CD     IN     NUMBER,
                          SSO_APP_USER       IN     VARCHAR2,
                          P_GLOBAL_V_WS_ID   IN     VARCHAR2)
    IS
        v_today    DATE := FORMS_APX.CUR_HIJ_DATE;
        v_prod_dt  VARCHAR2(20) := port_setting('ORACLE_PROD_START_DT', NULL);
        v_tmp_dt   DATE;
        v_year_dt  DATE;
        v_error    VARCHAR2(1000);
        v_lp       load_permits%ROWTYPE;
        v_text     VARCHAR2(1000);
    BEGIN
        -- an open (not approved) permit of the agent on a manifest departed DAYS_AFTER_TRNSHP_DP days ago
        v_tmp_dt := hijdate_db.add_hij_days(v_today, -TO_NUMBER(port_setting('DAYS_AFTER_TRNSHP_DP')));
        FOR r IN (SELECT lp.permit_nbr, lp.permit_dt, vm.mfst_nbr, vm.mfst_dt FROM load_permits lp, vssl_mfsts vm
                   WHERE lp.port_cd = vm.port_cd AND lp.mfst_type = vm.mfst_type AND lp.mfst_nbr = vm.mfst_nbr
                     AND lp.mfst_dt = vm.mfst_dt AND lp.shpg_agnt_nbr = PRE_INSERT.P_SHPG_AGNT_NBR AND lp.pymt_sta_cd < 2
                     AND v_tmp_dt > vm.dptr_dt AND TO_CHAR(lp.permit_dt, 'RRRR-MM-MI') > v_prod_dt AND ROWNUM = 1) LOOP
            v_text := 'يوجد تصريح تحميل برقم ' || r.permit_nbr || ' وتاريخ ' || TO_CHAR(r.permit_dt, 'MI-MM-RRRR')
                      || ' على مانفيست ' || r.mfst_nbr || ' بتاريخ ' || TO_CHAR(r.mfst_dt, 'MI-MM-RRRR') || c_msg_open_permit;
            FORMS_APX.FORM_TRIGGER_FAILURE(v_text);
        END LOOP;
        -- unpaid storage fees of a permit of the agent on a manifest departed DAYS_B4_STP_4_STRG days ago
        v_tmp_dt := hijdate_db.add_hij_days(v_today, -TO_NUMBER(port_setting('DAYS_B4_STP_4_STRG')));
        FOR r IN (SELECT lp.permit_nbr, lp.permit_dt, vm.mfst_nbr, vm.mfst_dt FROM load_permits lp, vssl_mfsts vm
                   WHERE lp.port_cd = vm.port_cd AND lp.mfst_type = vm.mfst_type AND lp.mfst_nbr = vm.mfst_nbr
                     AND lp.mfst_dt = vm.mfst_dt AND lp.shpg_agnt_nbr = PRE_INSERT.P_SHPG_AGNT_NBR
                     AND lp.pymt_sta_cd NOT IN (3, 4)
                     AND EXISTS (SELECT 1 FROM bl_strg_fees bs
                                  WHERE bs.port_cd = lp.port_cd AND bs.permit_nbr = lp.permit_nbr
                                    AND bs.permit_dt = lp.permit_dt AND NVL(bs.strg_fees, 0) > 0)
                     AND v_tmp_dt > vm.dptr_dt AND TO_CHAR(lp.permit_dt, 'RRRR-MM-MI') > v_prod_dt AND ROWNUM = 1) LOOP
            v_text := 'يوجد تصريح تحميل برقم ' || r.permit_nbr || ' وتاريخ ' || TO_CHAR(r.permit_dt, 'MI-MM-RRRR')
                      || ' على مانفيست ' || r.mfst_nbr || ' بتاريخ ' || TO_CHAR(r.mfst_dt, 'MI-MM-RRRR') || c_msg_unpaid_permit;
            FORMS_APX.FORM_TRIGGER_FAILURE(v_text);
        END LOOP;
        v_year_dt := revenue.get_fiscal_year_start(v_today, v_error);   -- TODO: MISSING SOURCE REVENUE (DB package, as SPSS2110)
        IF v_year_dt IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(NVL(v_error, c_msg_fiscal_year));
        END IF;
        SELECT NVL(MAX(lp.permit_nbr), 0) + 1 INTO PRE_INSERT.P_PERMIT_NBR FROM load_permits lp
         WHERE lp.port_cd = PRE_INSERT.P_CURR_PORT_CD
           AND TO_CHAR(lp.permit_dt, 'YYYY-MM-MI') >= TO_CHAR(v_year_dt, 'YYYY-MM-MI');
        P_PERMIT_DT    := NVL(P_PERMIT_DT, FORMS_APX.HIJRI_TEXT(v_today));
        P_PORT_TYPE_CD := NVL(P_PORT_TYPE_CD, 1);
        P_PYMT_STA_CD  := NVL(P_PYMT_STA_CD, 0);
        v_lp.port_cd    := P_PORT_CD;
        v_lp.permit_nbr := P_PERMIT_NBR;
        v_lp.permit_dt  := FORMS_APX.HIJRI_TEXT_TO_DATE(P_PERMIT_DT);
        add_activity(c_subject_permit, 1, permit_key(v_lp), P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
    END PRE_INSERT;

    PROCEDURE PRE_UPDATE (P_PAGE_PK           IN     VARCHAR2,
                          APP_P_SHPG_AGNT_NBR IN     NUMBER,
                          V_USR_TYPE          IN     NUMBER,
                          P_UPDATE_HEADER     IN OUT VARCHAR2,
                          P_CURR_PORT_CD      IN     NUMBER,
                          SSO_APP_USER        IN     VARCHAR2,
                          P_GLOBAL_V_WS_ID    IN     VARCHAR2)
    IS
        v_lp load_permits%ROWTYPE := open_permit(P_PAGE_PK);
    BEGIN
        IF is_query_only(v_lp, APP_P_SHPG_AGNT_NBR, V_USR_TYPE) THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_update);
        END IF;
        enable_mafame(v_lp);
        add_activity(c_subject_permit, 2, permit_key(v_lp), P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
        IF P_UPDATE_HEADER = 'Y' THEN
            add_activity(c_subject_permit, 14, permit_key(v_lp), P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
            P_UPDATE_HEADER := 'N';                          -- :GLOBAL.CHOSEN_FUN := 'NONE'
        END IF;
    END PRE_UPDATE;

    PROCEDURE PRE_DELETE (P_PAGE_PK           IN VARCHAR2,
                          APP_P_SHPG_AGNT_NBR IN NUMBER,
                          V_USR_TYPE          IN NUMBER,
                          P_CURR_PORT_CD      IN NUMBER,
                          SSO_APP_USER        IN VARCHAR2,
                          P_GLOBAL_V_WS_ID    IN VARCHAR2)
    IS
        v_lp load_permits%ROWTYPE := open_permit(P_PAGE_PK);
    BEGIN
        IF is_query_only(v_lp, APP_P_SHPG_AGNT_NBR, V_USR_TYPE) THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_delete);
        END IF;
        enable_mafame(v_lp);
        add_activity(c_subject_permit, 3, permit_key(v_lp), P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
    END PRE_DELETE;

    PROCEDURE POST_DML
    IS
    BEGIN
        sea_shpmt.disable_mafame;
    END POST_DML;

    FUNCTION PERMIT_ROW_ID (P_PORT_CD    IN NUMBER,
                            P_PERMIT_NBR IN NUMBER,
                            P_PERMIT_DT  IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_rid VARCHAR2(30);
    BEGIN
        SELECT MIN(ROWIDTOCHAR(lp.ROWID)) INTO v_rid FROM load_permits lp
         WHERE lp.port_cd = PERMIT_ROW_ID.P_PORT_CD AND lp.permit_nbr = PERMIT_ROW_ID.P_PERMIT_NBR
           AND lp.permit_dt = FORMS_APX.HIJRI_TEXT_TO_DATE(PERMIT_ROW_ID.P_PERMIT_DT);
        RETURN v_rid;
    END PERMIT_ROW_ID;

    -- =========================================================================
    -- BLOCK TRANSHP_ITEMS
    -- =========================================================================
    FUNCTION IN_MFST_NBR_VALIDATION (P_PORT_CD      IN NUMBER,
                                     P_IN_MFST_TYPE IN NUMBER,
                                     P_IN_MFST_NBR  IN NUMBER,
                                     P_IN_MFST_DT   IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_cnt NUMBER;
    BEGIN
        IF P_IN_MFST_NBR IS NULL THEN
            RETURN NULL;
        END IF;
        IF P_IN_MFST_TYPE NOT IN (1, 4) THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 570);       -- MFST_TYPE.WHEN-VALIDATE-ITEM: only 1 / 4
        END IF;
        SELECT COUNT(*) INTO v_cnt FROM vssl_mfsts vm, ships shp
         WHERE vm.port_cd = IN_MFST_NBR_VALIDATION.P_PORT_CD AND vm.mfst_type = IN_MFST_NBR_VALIDATION.P_IN_MFST_TYPE
           AND vm.mfst_nbr = IN_MFST_NBR_VALIDATION.P_IN_MFST_NBR
           AND (IN_MFST_NBR_VALIDATION.P_IN_MFST_DT IS NULL
                OR vm.mfst_dt = FORMS_APX.HIJRI_TEXT_TO_DATE(IN_MFST_NBR_VALIDATION.P_IN_MFST_DT))
           AND shp.port_cd = vm.port_cd AND shp.ship_cd = vm.ship_cd;
        RETURN CASE WHEN v_cnt = 0 THEN FORMS_APX.ARABIC_MESSAGE(18, 570) END;
    END IN_MFST_NBR_VALIDATION;

    FUNCTION IN_BL_SEQ_VALIDATION (P_PAGE_PK      IN VARCHAR2,
                                   P_IN_MFST_TYPE IN NUMBER,
                                   P_IN_MFST_NBR  IN NUMBER,
                                   P_IN_MFST_DT   IN VARCHAR2,
                                   P_IN_BL_SEQ    IN NUMBER)
       RETURN VARCHAR2
    IS
        v_lp       load_permits%ROWTYPE := permit_row(P_PAGE_PK);
        v_dt       DATE := FORMS_APX.HIJRI_TEXT_TO_DATE(P_IN_MFST_DT);
        v_bl       vssl_bls%ROWTYPE;
        v_free     NUMBER;
        v_agent_dt VARCHAR2(100) := NVL(port_setting('MSFN_NOT_CHK_AGNT_DT'), '01-01-1300');
        v_agent    NUMBER;
        v_items    NUMBER;
    BEGIN
        IF P_IN_BL_SEQ IS NULL OR v_lp.permit_nbr IS NULL THEN
            RETURN NULL;
        END IF;
        IF NVL(gnrl.get_customs_setting('HAWKMA_BLS', 21), 0) = 1 THEN
            FOR r IN (SELECT vbi.port_cd, vbi.mfst_nbr, vbi.mfst_type, vbi.mfst_dt, vbi.cntnr_seq, vbi.bl_seq
                        FROM vssl_bl_items vbi
                       WHERE vbi.port_cd = v_lp.port_cd AND vbi.mfst_type = IN_BL_SEQ_VALIDATION.P_IN_MFST_TYPE
                         AND vbi.mfst_type = 1 AND vbi.mfst_nbr = IN_BL_SEQ_VALIDATION.P_IN_MFST_NBR
                         AND vbi.mfst_dt = v_dt AND vbi.bl_seq = IN_BL_SEQ_VALIDATION.P_IN_BL_SEQ) LOOP
                IF hawkma.is_hawkama_cntnr_complt(r.port_cd, r.mfst_nbr, r.mfst_type, r.mfst_dt, r.cntnr_seq, r.bl_seq) = 1 THEN
                    RETURN c_msg_hawkma;
                END IF;
            END LOOP;
        END IF;
        BEGIN
            SELECT vb.* INTO v_bl FROM vssl_bls vb, shpg_agnts shag, foriegn_ports fp
             WHERE vb.port_cd = v_lp.port_cd AND vb.mfst_type = IN_BL_SEQ_VALIDATION.P_IN_MFST_TYPE
               AND vb.mfst_nbr = IN_BL_SEQ_VALIDATION.P_IN_MFST_NBR AND vb.mfst_dt = v_dt
               AND vb.bl_seq = IN_BL_SEQ_VALIDATION.P_IN_BL_SEQ AND vb.strg_loc_cd IN (3, 5) AND vb.bl_stg_cd IN (4, 5)
               AND vb.bl_sta_cd <> 33 AND shag.shpg_agnt_nbr = vb.shpg_agnt_nbr AND fp.ctry_cd = vb.ctry_cd
               AND fp.port_cd = vb.frgn_port_cd AND fp.port_type_cd = vb.frgn_port_type_cd;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                RETURN FORMS_APX.ARABIC_MESSAGE(18, 143);
        END;
        IF TO_CHAR(v_bl.bl_unld_dt, 'RRRR-MM-MI') > TO_CHAR(departure_date(v_lp), 'RRRR-MM-MI') THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 151);
        END IF;
        IF v_bl.edi_sta_cd = 4 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 413);
        END IF;
        IF v_bl.bl_sta_cd NOT IN (0, 1) THEN
            SELECT COUNT(1) INTO v_free FROM vssl_bl_items vbi
             WHERE vbi.port_cd = v_bl.port_cd AND vbi.mfst_type = v_bl.mfst_type AND vbi.mfst_nbr = v_bl.mfst_nbr
               AND vbi.mfst_dt = v_bl.mfst_dt AND vbi.bl_seq = v_bl.bl_seq AND vbi.strg_loc_cd IN (3, 5)
               AND vbi.item_sta_cd IN (0, 1)
               AND NOT EXISTS (SELECT 1 FROM transhp_items tri
                                WHERE tri.port_cd = vbi.port_cd AND tri.mfst_type = vbi.mfst_type
                                  AND tri.mfst_nbr = vbi.mfst_nbr AND tri.mfst_dt = vbi.mfst_dt
                                  AND tri.bl_seq = vbi.bl_seq AND tri.item_seq = vbi.item_seq AND tri.last_paid_dt IS NULL);
            IF v_free = 0 THEN
                RETURN FORMS_APX.ARABIC_MESSAGE(18, 152);
            END IF;
        END IF;
        IF v_lp.shpg_agnt_nbr <> v_bl.shpg_agnt_nbr AND TO_CHAR(v_dt, 'RRRR-MM-MI') >= v_agent_dt THEN
            SELECT MIN(vm.shpg_agnt_nbr) INTO v_agent FROM vssl_mfsts vm
             WHERE vm.port_cd = v_bl.port_cd AND vm.mfst_type = v_bl.mfst_type AND vm.mfst_nbr = v_bl.mfst_nbr
               AND vm.mfst_dt = v_bl.mfst_dt;
            IF v_agent IS NULL THEN
                RETURN FORMS_APX.ARABIC_MESSAGE(18, 153);
            ELSIF v_lp.shpg_agnt_nbr <> v_agent THEN
                RETURN FORMS_APX.ARABIC_MESSAGE(18, 735);
            END IF;
        END IF;
        SELECT COUNT(*) INTO v_items FROM vssl_bl_items vbi
         WHERE vbi.port_cd = v_bl.port_cd AND vbi.mfst_type = v_bl.mfst_type AND vbi.mfst_nbr = v_bl.mfst_nbr
           AND vbi.mfst_dt = v_bl.mfst_dt AND vbi.bl_seq = v_bl.bl_seq AND vbi.strg_loc_cd IN (3, 5);
        RETURN CASE WHEN v_items = 0 THEN FORMS_APX.ARABIC_MESSAGE(18, 154) END;
    END IN_BL_SEQ_VALIDATION;

    PROCEDURE TRANSHP_ITEMS_ON_INSERT (P_PAGE_PK           IN     VARCHAR2,
                                       P_IN_MFST_TYPE      IN     NUMBER,
                                       P_IN_MFST_NBR       IN     NUMBER,
                                       P_IN_MFST_DT        IN     VARCHAR2,
                                       P_IN_BL_SEQ         IN     NUMBER,
                                       APP_P_SHPG_AGNT_NBR IN     NUMBER,
                                       V_USR_TYPE          IN     NUMBER,
                                       P_CURR_PORT_CD      IN     NUMBER,
                                       SSO_APP_USER        IN     VARCHAR2,
                                       P_GLOBAL_V_WS_ID    IN     VARCHAR2,
                                       P_MESSAGE              OUT VARCHAR2)
    IS
        v_lp    load_permits%ROWTYPE := open_permit(P_PAGE_PK);
        v_dt    DATE := FORMS_APX.HIJRI_TEXT_TO_DATE(P_IN_MFST_DT);
        v_error VARCHAR2(4000) := IN_BL_SEQ_VALIDATION(P_PAGE_PK, P_IN_MFST_TYPE, P_IN_MFST_NBR, P_IN_MFST_DT, P_IN_BL_SEQ);
        v_cnt   NUMBER := 0;
        v_seq   NUMBER;
        v_nbr   NUMBER;
        v_pdt   DATE;
    BEGIN
        IF v_error IS NOT NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(v_error);
        END IF;
        IF NOT items_editable(v_lp, APP_P_SHPG_AGNT_NBR, V_USR_TYPE) THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_insert);
        END IF;
        IF APP_P_SHPG_AGNT_NBR IS NOT NULL AND manifest_stage(v_lp) NOT IN (2, 3) THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 147);
        END IF;
        enable_mafame(v_lp);
        -- 18-149 button 1 (default): every free item of the BL in the transhipment area (spec D3: no item choice)
        FOR r IN (SELECT vbi.item_seq FROM vssl_bl_items vbi
                   WHERE vbi.port_cd = v_lp.port_cd AND vbi.mfst_type = TRANSHP_ITEMS_ON_INSERT.P_IN_MFST_TYPE
                     AND vbi.mfst_nbr = TRANSHP_ITEMS_ON_INSERT.P_IN_MFST_NBR AND vbi.mfst_dt = v_dt
                     AND vbi.bl_seq = TRANSHP_ITEMS_ON_INSERT.P_IN_BL_SEQ AND vbi.strg_loc_cd = 3
                     AND NVL(vbi.item_sta_cd, 1) = 1
                   ORDER BY vbi.item_seq) LOOP
            SELECT NVL(MAX(tri.prcsd_item_seq), 0) + 1 INTO v_seq FROM transhp_items tri
             WHERE tri.port_cd = v_lp.port_cd AND tri.permit_nbr = v_lp.permit_nbr AND tri.permit_dt = v_lp.permit_dt;
            BEGIN
                INSERT INTO transhp_items (port_cd, permit_nbr, permit_dt, prcsd_item_seq, mfst_type, mfst_nbr, mfst_dt,
                                           bl_seq, item_seq)
                VALUES (v_lp.port_cd, v_lp.permit_nbr, v_lp.permit_dt, v_seq, TRANSHP_ITEMS_ON_INSERT.P_IN_MFST_TYPE, TRANSHP_ITEMS_ON_INSERT.P_IN_MFST_NBR, v_dt,
                        TRANSHP_ITEMS_ON_INSERT.P_IN_BL_SEQ, r.item_seq);
                UPDATE vssl_bl_items vbi SET vbi.item_sta_cd = 5
                 WHERE vbi.port_cd = v_lp.port_cd AND vbi.mfst_type = TRANSHP_ITEMS_ON_INSERT.P_IN_MFST_TYPE
                   AND vbi.mfst_nbr = TRANSHP_ITEMS_ON_INSERT.P_IN_MFST_NBR AND vbi.mfst_dt = v_dt
                   AND vbi.bl_seq = TRANSHP_ITEMS_ON_INSERT.P_IN_BL_SEQ AND vbi.item_seq = r.item_seq;
            EXCEPTION
                WHEN DUP_VAL_ON_INDEX THEN
                    SELECT MIN(tri.permit_nbr), MIN(tri.permit_dt) INTO v_nbr, v_pdt FROM transhp_items tri
                     WHERE tri.port_cd = v_lp.port_cd AND tri.mfst_type = TRANSHP_ITEMS_ON_INSERT.P_IN_MFST_TYPE
                       AND tri.mfst_nbr = TRANSHP_ITEMS_ON_INSERT.P_IN_MFST_NBR AND tri.mfst_dt = v_dt
                       AND tri.bl_seq = TRANSHP_ITEMS_ON_INSERT.P_IN_BL_SEQ AND tri.item_seq = r.item_seq;
                    FORMS_APX.FORM_TRIGGER_FAILURE('الصنف سبق ربطه على تصريح رقم ' || v_nbr || ' بتاريخ '
                                                   || TO_CHAR(v_pdt, 'YYYY-MM-MI'));
            END;
            v_cnt := v_cnt + 1;
        END LOOP;
        IF v_cnt = 0 THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 730);
        END IF;
        set_bl_status(v_lp.port_cd, P_IN_MFST_TYPE, P_IN_MFST_NBR, v_dt, P_IN_BL_SEQ, P_CURR_PORT_CD, SSO_APP_USER,
                      P_GLOBAL_V_WS_ID);
        sea_shpmt.disable_mafame;
        P_MESSAGE := c_msg_done;
    END TRANSHP_ITEMS_ON_INSERT;

    PROCEDURE TRANSHP_ITEMS_SAVE_ROW (APEX$ROW_STATUS     IN VARCHAR2,
                                      ROW_ID              IN VARCHAR2,
                                      OUT_CNTNR_SEQ       IN NUMBER,
                                      P_PAGE_PK           IN VARCHAR2,
                                      APP_P_SHPG_AGNT_NBR IN NUMBER,
                                      V_USR_TYPE          IN NUMBER,
                                      P_CURR_PORT_CD      IN NUMBER,
                                      SSO_APP_USER        IN VARCHAR2,
                                      P_GLOBAL_V_WS_ID    IN VARCHAR2)
    IS
        v_lp     load_permits%ROWTYPE := open_permit(P_PAGE_PK);
        v_tri    transhp_items%ROWTYPE := item_row(v_lp, ROW_ID);
        v_bl_sta NUMBER;
        v_goods  NUMBER;
        v_org    NUMBER;
        v_new    NUMBER;
        v_cnt    NUMBER;
    BEGIN
        IF v_tri.item_seq IS NULL THEN
            RETURN;                                          -- deleted with an earlier row of this save
        END IF;
        IF collection_orders(v_lp) > 0 OR (V_USR_TYPE = c_agent_user AND APP_P_SHPG_AGNT_NBR <> v_lp.shpg_agnt_nbr) THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_query_only);
        END IF;
        IF APEX$ROW_STATUS = 'D' THEN
            -- TRANSHP_ITEMS.KEY-DELREC (18-112 button 2: one item)
            IF NOT items_editable(v_lp, APP_P_SHPG_AGNT_NBR, V_USR_TYPE) THEN
                FORMS_APX.DISPLAY_ARABIC_ERROR(18, 146);
            END IF;
            enable_mafame(v_lp);
            SELECT MIN(vb.bl_sta_cd) INTO v_bl_sta FROM vssl_bls vb
             WHERE vb.port_cd = v_tri.port_cd AND vb.mfst_type = v_tri.mfst_type AND vb.mfst_nbr = v_tri.mfst_nbr
               AND vb.mfst_dt = v_tri.mfst_dt AND vb.bl_seq = v_tri.bl_seq;
            IF v_bl_sta = 33 THEN
                sea_shpmt.disable_mafame;
                FORMS_APX.DISPLAY_ARABIC_ERROR(18, 157);
            END IF;
            check_manifest_stage(v_lp, APP_P_SHPG_AGNT_NBR, 141, 144);
            IF v_lp.pymt_sta_cd > 1 OR (V_USR_TYPE = c_agent_user AND v_lp.pymt_sta_cd > 0) THEN
                FORMS_APX.DISPLAY_ARABIC_ERROR(18, 146);
            END IF;
            DELETE FROM transhp_items tri WHERE tri.ROWID = CHARTOROWID(TRANSHP_ITEMS_SAVE_ROW.ROW_ID);
            release_bl(v_lp, v_tri.mfst_type, v_tri.mfst_nbr, v_tri.mfst_dt, v_tri.bl_seq,
                       released_bl_status(v_tri.port_cd, v_tri.mfst_type, v_tri.mfst_nbr, v_tri.mfst_dt, v_tri.bl_seq));
            add_activity(c_subject_bl, 10, bl_key(v_tri.port_cd, v_tri.mfst_type, v_tri.mfst_nbr, v_tri.mfst_dt, v_tri.bl_seq),
                         P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
            sea_shpmt.disable_mafame;
        ELSIF APEX$ROW_STATUS = 'U' AND NVL(OUT_CNTNR_SEQ, -1) <> NVL(v_tri.out_cntnr_seq, -1) THEN
            IF v_lp.pymt_sta_cd NOT IN (0, 1, 2) THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_fun_disabled);
            END IF;
            SELECT MIN(vb.edi_sta_cd) INTO v_cnt FROM vssl_bls vb
             WHERE vb.port_cd = v_tri.port_cd AND vb.mfst_type = v_tri.mfst_type AND vb.mfst_nbr = v_tri.mfst_nbr
               AND vb.mfst_dt = v_tri.mfst_dt AND vb.bl_seq = v_tri.bl_seq;
            IF v_cnt = 4 THEN
                FORMS_APX.DISPLAY_ARABIC_ERROR(18, 414);
            END IF;
            check_manifest_stage(v_lp, APP_P_SHPG_AGNT_NBR, 129, 131);
            enable_mafame(v_lp);
            IF OUT_CNTNR_SEQ IS NULL THEN
                -- function CNCL_CNTNR_CHNG (the item only, spec D4)
                UPDATE transhp_items tri SET tri.out_cntnr_seq = NULL, tri.out_mfst_type = NULL, tri.out_mfst_nbr = NULL,
                                             tri.out_mfst_dt = NULL
                 WHERE tri.ROWID = CHARTOROWID(TRANSHP_ITEMS_SAVE_ROW.ROW_ID);
            ELSE
                -- OUT_CNTNR_SEQ.WHEN-VALIDATE-ITEM (18-745 button 1: this item; 18-740, 18-750)
                SELECT MIN(vc.goods_wt), COUNT(*) INTO v_goods, v_cnt FROM vssl_cntnrs vc
                 WHERE vc.port_cd = v_lp.port_cd AND vc.mfst_type = v_lp.mfst_type AND vc.mfst_nbr = v_lp.mfst_nbr
                   AND vc.mfst_dt = v_lp.mfst_dt AND vc.cntnr_seq = TRANSHP_ITEMS_SAVE_ROW.OUT_CNTNR_SEQ;
                IF v_cnt = 0 THEN
                    FORMS_APX.DISPLAY_ARABIC_ERROR(18, 740);
                END IF;
                SELECT NVL(SUM(vbi.actl_wgt), 0) INTO v_org FROM vssl_bl_items vbi, vssl_bl_items cur
                 WHERE cur.port_cd = v_tri.port_cd AND cur.mfst_type = v_tri.mfst_type AND cur.mfst_nbr = v_tri.mfst_nbr
                   AND cur.mfst_dt = v_tri.mfst_dt AND cur.bl_seq = v_tri.bl_seq AND cur.item_seq = v_tri.item_seq
                   AND vbi.port_cd = cur.port_cd AND vbi.mfst_type = cur.mfst_type AND vbi.mfst_nbr = cur.mfst_nbr
                   AND vbi.mfst_dt = cur.mfst_dt AND vbi.bl_seq = cur.bl_seq AND vbi.item_seq = cur.item_seq
                   AND vbi.cntnr_seq = cur.cntnr_seq AND vbi.strg_loc_cd IN (3, 5);
                SELECT NVL(SUM(vbi.actl_wgt), 0) INTO v_new FROM vssl_bl_items vbi
                 WHERE vbi.port_cd = v_lp.port_cd AND vbi.mfst_type = v_lp.mfst_type AND vbi.mfst_nbr = v_lp.mfst_nbr
                   AND vbi.mfst_dt = v_lp.mfst_dt AND vbi.cntnr_seq = TRANSHP_ITEMS_SAVE_ROW.OUT_CNTNR_SEQ;
                IF v_new + v_org > v_goods THEN
                    FORMS_APX.DISPLAY_ARABIC_ERROR(18, 750);
                END IF;
                UPDATE transhp_items tri SET tri.out_cntnr_seq = TRANSHP_ITEMS_SAVE_ROW.OUT_CNTNR_SEQ,
                                             tri.out_mfst_type = v_lp.mfst_type, tri.out_mfst_nbr = v_lp.mfst_nbr,
                                             tri.out_mfst_dt = v_lp.mfst_dt
                 WHERE tri.ROWID = CHARTOROWID(TRANSHP_ITEMS_SAVE_ROW.ROW_ID);
                add_activity(c_subject_permit, 13, permit_key(v_lp), P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
            END IF;
            sea_shpmt.disable_mafame;
        END IF;
    END TRANSHP_ITEMS_SAVE_ROW;

    -- =========================================================================
    -- BLOCK BL_STRG_FEES
    -- =========================================================================
    PROCEDURE BL_STRG_FEES_SAVE_ROW (APEX$ROW_STATUS     IN VARCHAR2,
                                     ROW_ID              IN VARCHAR2,
                                     EXMTN_DAYS          IN NUMBER,
                                     EXMTN_REASON        IN VARCHAR2,
                                     P_PAGE_PK           IN VARCHAR2,
                                     P_STORAGE_EXEMPTION IN VARCHAR2)
    IS
        v_lp      load_permits%ROWTYPE := open_permit(P_PAGE_PK);
        v_fee     bl_strg_fees%ROWTYPE := fee_row(v_lp, ROW_ID);
        v_stop    NUMBER := TO_NUMBER(NVL(gnrl.get_customs_setting('STOP_CLC_SEA_STRG', 21), 0));
        v_stop_dt DATE := TO_DATE(NVL(gnrl.get_customs_setting('STOP_CLC_SEA_STRG_DT', 21), '1450-01-01'), 'YYYY-MM-MI');
        v_max     NUMBER;
    BEGIN
        IF APEX$ROW_STATUS <> 'U' OR v_fee.bl_seq IS NULL THEN
            RETURN;
        END IF;
        IF NVL(P_STORAGE_EXEMPTION, 'N') <> 'Y' OR collection_orders(v_lp) > 0 OR v_lp.pymt_sta_cd IN (3, 4) THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_update);   -- EXMTN_DAYS / EXMTN_REASON update allowed by STRG_EXMT only
        END IF;
        v_max := hijdate_db.hij_date_diff_in_days(v_fee.strg_strt_dt, v_fee.strg_end_dt) + 1;
        IF EXMTN_DAYS > v_max AND (v_stop = 0 OR (v_stop = 1 AND v_lp.permit_dt < v_stop_dt)) THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 139);
        END IF;
        UPDATE bl_strg_fees bsf SET bsf.exmtn_days = BL_STRG_FEES_SAVE_ROW.EXMTN_DAYS,
                                    bsf.exmtn_reason = BL_STRG_FEES_SAVE_ROW.EXMTN_REASON
         WHERE bsf.ROWID = CHARTOROWID(BL_STRG_FEES_SAVE_ROW.ROW_ID);
        calc_items_storage(v_lp);                            -- POST-UPDATE
    END BL_STRG_FEES_SAVE_ROW;

    -- =========================================================================
    -- BLOCK TRNSHP_STRG_WVRS
    -- =========================================================================
    PROCEDURE WAIVERS_POST_QUERY (P_PAGE_PK          IN     VARCHAR2,
                                  P_LP_COLL_ORD         OUT NUMBER,
                                  P_LP_CO_DT            OUT VARCHAR2,
                                  P_LP_RCPT_NBR         OUT NUMBER,
                                  P_LP_RCPT_DT          OUT VARCHAR2,
                                  P_LP_BNK_BRNCH        OUT NUMBER,
                                  P_LP_BNK_BRNCH_NM     OUT VARCHAR2,
                                  P_WVR_NBR             OUT NUMBER,
                                  P_WVR_DT              OUT VARCHAR2,
                                  P_WVR_STA_CD          OUT NUMBER)
    IS
        v_lp load_permits%ROWTYPE := permit_row(P_PAGE_PK);
    BEGIN
        IF v_lp.permit_nbr IS NULL THEN
            RETURN;
        END IF;
        FOR r IN (SELECT co.coll_ordr_nbr, co.coll_ordr_dt, co.rcpt_nbr, co.coll_dt, co.bank_brnch_cd, bb.bank_brnch_name
                    FROM coll_orders co, bank_brnchs bb
                   WHERE co.port_cd = v_lp.port_cd AND co.coll_ordr_type = 3 AND co.permit_nbr = v_lp.permit_nbr
                     AND co.permit_dt = v_lp.permit_dt AND co.coll_ordr_sta IN (1, 2)
                     AND bb.bank_cd (+) = co.bank_cd AND bb.bank_brnch_cd (+) = co.bank_brnch_cd AND ROWNUM = 1) LOOP
            P_LP_COLL_ORD     := r.coll_ordr_nbr;
            P_LP_CO_DT        := FORMS_APX.HIJRI_TEXT(r.coll_ordr_dt);
            P_LP_RCPT_NBR     := r.rcpt_nbr;
            P_LP_RCPT_DT      := FORMS_APX.HIJRI_TEXT(r.coll_dt);
            P_LP_BNK_BRNCH    := r.bank_brnch_cd;
            P_LP_BNK_BRNCH_NM := r.bank_brnch_name;
        END LOOP;
        FOR r IN (SELECT tsw.wvr_nbr, tsw.wvr_dt, tsw.wvr_sta_cd FROM trnshp_strg_wvrs tsw
                   WHERE tsw.port_cd = v_lp.port_cd AND tsw.permit_nbr = v_lp.permit_nbr AND tsw.permit_dt = v_lp.permit_dt
                     AND ROWNUM = 1) LOOP
            P_WVR_NBR    := r.wvr_nbr;
            P_WVR_DT     := FORMS_APX.HIJRI_TEXT(r.wvr_dt);
            P_WVR_STA_CD := r.wvr_sta_cd;
        END LOOP;
        P_WVR_STA_CD := NVL(P_WVR_STA_CD, 0);                -- WVR_STA_CD initial value 0 (no waiver)
    END WAIVERS_POST_QUERY;

    -- =========================================================================
    -- FUNCTIONS (side menu)
    -- =========================================================================
    FUNCTION ADJ_FUNS (P_PAGE_PK           IN VARCHAR2,
                       P_ITEM_ROW_ID       IN VARCHAR2,
                       P_FEE_ROW_ID        IN VARCHAR2,
                       P_IN_MFST_NBR       IN NUMBER,
                       APP_P_SHPG_AGNT_NBR IN NUMBER)
       RETURN VARCHAR2
    IS
    BEGIN
        RETURN allowed_functions(permit_row(P_PAGE_PK), P_ITEM_ROW_ID, P_FEE_ROW_ID, P_IN_MFST_NBR, APP_P_SHPG_AGNT_NBR);
    END ADJ_FUNS;

    PROCEDURE CHECK_FUNCTION (FUNCTION_CODE       IN     VARCHAR2,
                              P_PAGE_PK           IN     VARCHAR2,
                              P_ITEM_ROW_ID       IN     VARCHAR2,
                              P_FEE_ROW_ID        IN     VARCHAR2,
                              P_IN_MFST_NBR       IN     NUMBER,
                              APP_P_SHPG_AGNT_NBR IN     NUMBER,
                              P_CONFIRM_TEXT         OUT VARCHAR2)
    IS
        v_code VARCHAR2(50) := UPPER(TRIM(FUNCTION_CODE));
        v_lp   load_permits%ROWTYPE := open_permit(P_PAGE_PK);
    BEGIN
        IF v_code IN ('CHNG_CNTNR', 'CNCL_CNTNR_CHNG', 'ACPTD_LP_DEL_BL') AND P_ITEM_ROW_ID IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_choose_item);
        END IF;
        IF v_code = 'DISCNCT_BL' AND P_FEE_ROW_ID IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_choose_fee);
        END IF;
        IF v_code IN ('LOAD_ALL_BLS', 'DISCNCT_ALL_BLS') AND P_IN_MFST_NBR IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_choose_mfst);
        END IF;
        IF NOT in_list(allowed_functions(v_lp, P_ITEM_ROW_ID, P_FEE_ROW_ID, P_IN_MFST_NBR, APP_P_SHPG_AGNT_NBR), v_code) THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_fun_disabled);
        END IF;
        P_CONFIRM_TEXT := CASE v_code
                              WHEN 'DISAPRV_LP'      THEN FORMS_APX.ARABIC_MESSAGE(18, 625)
                              WHEN 'TRNFR_TO_RVIW'   THEN FORMS_APX.ARABIC_MESSAGE(18, 630)
                              WHEN 'WVR_PYMT'        THEN FORMS_APX.ARABIC_MESSAGE(18, 635)
                              WHEN 'CNCL_CNTNR_CHNG' THEN FORMS_APX.ARABIC_MESSAGE(18, 640)
                              WHEN 'RCPT_PYMT'       THEN FORMS_APX.ARABIC_MESSAGE(18, 650)
                              WHEN 'STRG_EXMT'       THEN FORMS_APX.ARABIC_MESSAGE(18, 655)
                              WHEN 'APPRV_LP'        THEN FORMS_APX.ARABIC_MESSAGE(18, 660)
                              WHEN 'DISCNCT_BL'      THEN FORMS_APX.ARABIC_MESSAGE(18, 665)
                              WHEN 'BACK_FOR_CRRCT'  THEN FORMS_APX.ARABIC_MESSAGE(18, 670)
                              WHEN 'LOAD_ALL_BLS'    THEN FORMS_APX.ARABIC_MESSAGE(18, 134)
                              WHEN 'DISCNCT_ALL_BLS' THEN FORMS_APX.ARABIC_MESSAGE(18, 136)
                              WHEN 'ACPTD_LP_DEL_BL' THEN FORMS_APX.ARABIC_MESSAGE(18, 137)
                              WHEN 'UPDT_PERMIT_HDR' THEN FORMS_APX.ARABIC_MESSAGE(18, 138)
                          END;
    END CHECK_FUNCTION;

    PROCEDURE CALL_FUNCTION (FUNCTION_CODE       IN     VARCHAR2,
                             P_PAGE_PK           IN     VARCHAR2,
                             P_ITEM_ROW_ID       IN     VARCHAR2,
                             P_FEE_ROW_ID        IN     VARCHAR2,
                             P_IN_MFST_NBR       IN     NUMBER,
                             APP_P_SHPG_AGNT_NBR IN     NUMBER,
                             P_CALL_URL             OUT VARCHAR2,
                             P_CALL_TARGET          OUT VARCHAR2)
    IS
        v_code    VARCHAR2(50) := UPPER(TRIM(FUNCTION_CODE));
        v_confirm VARCHAR2(4000);
    BEGIN
        CHECK_FUNCTION(v_code, P_PAGE_PK, P_ITEM_ROW_ID, P_FEE_ROW_ID, P_IN_MFST_NBR, APP_P_SHPG_AGNT_NBR, v_confirm);
        P_CALL_URL := NULL;
        IF v_code IN ('DISP_LP_BLS', 'DSP_LP_BLS', 'DSP_LP_BLS_INSTS') THEN
            -- LOV forms LOV_TRNSHPMT_ITEMS / LOV_TRNSHPMT_BLS: the items grid of tab 1 lists them (spec D6)
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_in_grid);
        END IF;
        IF v_code = 'CHNG_CNTNR' THEN
            -- the replacement container is the column OUT_CNTNR_SEQ of the items grid (spec D4)
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_change_grid);
        END IF;
        P_CALL_TARGET := 'SUBMIT';
    END CALL_FUNCTION;

    PROCEDURE EXEC_FUNS (FUNCTION_CODE       IN     VARCHAR2,
                         P_PAGE_PK           IN     VARCHAR2,
                         P_ITEM_ROW_ID       IN     VARCHAR2,
                         P_FEE_ROW_ID        IN     VARCHAR2,
                         P_IN_MFST_TYPE      IN     NUMBER,
                         P_IN_MFST_NBR       IN     NUMBER,
                         P_IN_MFST_DT        IN     VARCHAR2,
                         APP_P_SHPG_AGNT_NBR IN     NUMBER,
                         P_STORAGE_EXEMPTION IN OUT VARCHAR2,
                         P_UPDATE_HEADER     IN OUT VARCHAR2,
                         P_CURR_PORT_CD      IN     NUMBER,
                         SSO_APP_USER        IN     VARCHAR2,
                         P_GLOBAL_V_WS_ID    IN     VARCHAR2,
                         P_MESSAGE              OUT VARCHAR2)
    IS
        v_code    VARCHAR2(50) := UPPER(TRIM(FUNCTION_CODE));
        v_confirm VARCHAR2(4000);
        v_lp      load_permits%ROWTYPE := open_permit(P_PAGE_PK);
        v_key     VARCHAR2(200) := permit_key(v_lp);
        v_tri     transhp_items%ROWTYPE;
        v_fee     bl_strg_fees%ROWTYPE;
        v_count   NUMBER;
        v_dt      DATE := FORMS_APX.HIJRI_TEXT_TO_DATE(P_IN_MFST_DT);
        v_dptr_dt DATE;

        PROCEDURE set_status (p_status IN NUMBER) IS
        BEGIN
            UPDATE load_permits lp SET lp.pymt_sta_cd = p_status
             WHERE lp.port_cd = v_lp.port_cd AND lp.permit_nbr = v_lp.permit_nbr AND lp.permit_dt = v_lp.permit_dt;
        END set_status;

        PROCEDURE log_activity (p_type IN NUMBER) IS
        BEGIN
            add_activity(c_subject_permit, p_type, v_key, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
        END log_activity;
    BEGIN
        CHECK_FUNCTION(v_code, P_PAGE_PK, P_ITEM_ROW_ID, P_FEE_ROW_ID, P_IN_MFST_NBR, APP_P_SHPG_AGNT_NBR, v_confirm);
        P_MESSAGE := c_msg_done;
        IF v_code = 'DISAPRV_LP' THEN
            DELETE FROM trnshp_strg_wvrs tsw
             WHERE tsw.port_cd = v_lp.port_cd AND tsw.permit_nbr = v_lp.permit_nbr AND tsw.permit_dt = v_lp.permit_dt;
            log_activity(7);
            set_status(1);
        ELSIF v_code = 'TRNFR_TO_RVIW' THEN
            log_activity(4);
            set_status(1);
        ELSIF v_code = 'WVR_PYMT' THEN
            IF revenue.all_banks_off(v_lp.port_cd, FORMS_APX.CUR_HIJ_DATE) = 0 THEN   -- TODO: MISSING SOURCE REVENUE
                FORMS_APX.DISPLAY_ARABIC_ERROR(18, 128);
            END IF;
            issue_waiver(v_lp, P_CURR_PORT_CD);
            log_activity(11);
        ELSIF v_code = 'CNCL_CNTNR_CHNG' THEN
            v_tri := item_row(v_lp, P_ITEM_ROW_ID);
            -- Forms: every item of the BL of the current record
            UPDATE transhp_items tri SET tri.out_cntnr_seq = NULL, tri.out_mfst_type = NULL, tri.out_mfst_nbr = NULL,
                                         tri.out_mfst_dt = NULL
             WHERE tri.port_cd = v_lp.port_cd AND tri.permit_nbr = v_lp.permit_nbr AND tri.permit_dt = v_lp.permit_dt
               AND tri.mfst_type = v_tri.mfst_type AND tri.mfst_nbr = v_tri.mfst_nbr AND tri.mfst_dt = v_tri.mfst_dt
               AND tri.bl_seq = v_tri.bl_seq;
        ELSIF v_code = 'RCPT_PYMT' THEN
            SELECT COUNT(*) INTO v_count FROM doc_inses di
             WHERE di.coll_port_cd = v_lp.port_cd AND di.coll_permit_nbr = v_lp.permit_nbr
               AND di.coll_permit_dt = v_lp.permit_dt;
            IF v_count > 0 THEN
                -- a documentary bond (DOC_INS_NBR): paid without a receipt
                set_status(4);
                UPDATE trnshp_strg_wvrs tsw SET tsw.wvr_sta_cd = 2
                 WHERE tsw.port_cd = v_lp.port_cd AND tsw.permit_nbr = v_lp.permit_nbr
                   AND tsw.permit_dt = v_lp.permit_dt AND tsw.wvr_sta_cd = 1;
                UPDATE bl_strg_fees bsf SET bsf.pymt_stat = 4
                 WHERE bsf.port_cd = v_lp.port_cd AND bsf.permit_nbr = v_lp.permit_nbr AND bsf.permit_dt = v_lp.permit_dt;
                log_activity(10);
            ELSIF bank_receipt(v_lp, TRUE) THEN
                log_activity(10);
            END IF;
        ELSIF v_code = 'STRG_EXMT' THEN
            -- the exemption columns of BL_STRG_FEES become editable (BTN_BLS of STOP_CLC_SEA_STRG not converted, D7)
            P_STORAGE_EXEMPTION := 'Y';
            P_MESSAGE := c_msg_exemption;
        ELSIF v_code IN ('PRINT_LP', 'PRINT_LP_DETAILS', 'PRINT_STRG') THEN
            IF v_code = 'PRINT_LP' AND no_instructions(v_lp, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID) = 0 THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_instructions);
            END IF;
            IF v_code = 'PRINT_LP' THEN
                log_activity(8);
            ELSIF v_code = 'PRINT_STRG' THEN
                log_activity(9);
            END IF;
            P_MESSAGE := c_msg_report;                       -- TMPLT_MOD_CALL report: not converted (spec D8)
        ELSIF v_code = 'APPRV_LP' THEN
            calc_items_storage(v_lp);
            log_activity(6);
            IF no_instructions(v_lp, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID) = 0 THEN
                -- Forms: 18-156 + 'لم يتم الاعتماد'; the status 33 of the BLs and the activity are kept (COMMIT)
                P_MESSAGE := FORMS_APX.ARABIC_MESSAGE(18, 156) || ' - ' || c_msg_not_approved;
            ELSE
                set_status(2);
            END IF;
        ELSIF v_code = 'DISCNCT_BL' THEN
            v_fee := fee_row(v_lp, P_FEE_ROW_ID);
            SELECT MIN(vb.bl_sta_cd) INTO v_count FROM vssl_bls vb
             WHERE vb.port_cd = v_fee.port_cd AND vb.mfst_type = v_fee.mfst_type AND vb.mfst_nbr = v_fee.mfst_nbr
               AND vb.mfst_dt = v_fee.mfst_dt AND vb.bl_seq = v_fee.bl_seq;
            IF v_count = 33 THEN
                FORMS_APX.DISPLAY_ARABIC_ERROR(18, 157);
            END IF;
            v_dptr_dt := departure_date(v_lp);
            enable_mafame(v_lp);
            -- PU DIS_CNCT_PAYED_ITEMS, 18-122 button 1: every item of the BL (spec D5)
            UPDATE transhp_items tri SET tri.last_paid_dt = v_dptr_dt
             WHERE tri.port_cd = v_lp.port_cd AND tri.permit_nbr = v_lp.permit_nbr AND tri.permit_dt = v_lp.permit_dt
               AND tri.mfst_type = v_fee.mfst_type AND tri.mfst_nbr = v_fee.mfst_nbr AND tri.mfst_dt = v_fee.mfst_dt
               AND tri.bl_seq = v_fee.bl_seq;
            UPDATE vssl_bl_items vbi SET vbi.item_sta_cd = 1
             WHERE vbi.port_cd = v_fee.port_cd AND vbi.mfst_type = v_fee.mfst_type AND vbi.mfst_nbr = v_fee.mfst_nbr
               AND vbi.mfst_dt = v_fee.mfst_dt AND vbi.bl_seq = v_fee.bl_seq;
            UPDATE bl_strg_fees bsf SET bsf.load_stat = 2 WHERE bsf.ROWID = CHARTOROWID(EXEC_FUNS.P_FEE_ROW_ID);
            add_activity(c_subject_bl, 43, bl_key(v_fee.port_cd, v_fee.mfst_type, v_fee.mfst_nbr, v_fee.mfst_dt, v_fee.bl_seq),
                         P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
            log_activity(12);
            sea_shpmt.disable_mafame;
        ELSIF v_code = 'BACK_FOR_CRRCT' THEN
            log_activity(5);
            set_status(0);
        ELSIF v_code = 'LOAD_ALL_BLS' THEN
            enable_mafame(v_lp);
            IF load_all_bls(v_lp, P_IN_MFST_TYPE, P_IN_MFST_NBR, v_dt, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID) > 0 THEN
                P_MESSAGE := FORMS_APX.ARABIC_MESSAGE(18, 127);
            ELSE
                FORMS_APX.DISPLAY_ARABIC_ERROR(18, 126);
            END IF;
            sea_shpmt.disable_mafame;
        ELSIF v_code = 'DISCNCT_ALL_BLS' THEN
            enable_mafame(v_lp);
            v_count := disconnect_all_bls(v_lp, P_IN_MFST_TYPE, P_IN_MFST_NBR, v_dt);
            P_MESSAGE := FORMS_APX.ARABIC_MESSAGE(18, 121);
            sea_shpmt.disable_mafame;
        ELSIF v_code = 'ACPTD_LP_DEL_BL' THEN
            -- PU ACPTD_LP_DISCNCT_BL, 18-112 button 1: the whole BL of the current item (spec D5)
            v_tri := item_row(v_lp, P_ITEM_ROW_ID);
            enable_mafame(v_lp);
            DELETE FROM transhp_items tri
             WHERE tri.port_cd = v_lp.port_cd AND tri.permit_nbr = v_lp.permit_nbr AND tri.permit_dt = v_lp.permit_dt
               AND tri.mfst_type = v_tri.mfst_type AND tri.mfst_nbr = v_tri.mfst_nbr AND tri.mfst_dt = v_tri.mfst_dt
               AND tri.bl_seq = v_tri.bl_seq;
            UPDATE vssl_bl_items vbi SET vbi.item_sta_cd = 1
             WHERE vbi.port_cd = v_tri.port_cd AND vbi.mfst_type = v_tri.mfst_type AND vbi.mfst_nbr = v_tri.mfst_nbr
               AND vbi.mfst_dt = v_tri.mfst_dt AND vbi.bl_seq = v_tri.bl_seq;
            release_bl(v_lp, v_tri.mfst_type, v_tri.mfst_nbr, v_tri.mfst_dt, v_tri.bl_seq, 1);
            UPDATE vssl_bls vb SET vb.bl_sta_cd = 1
             WHERE vb.port_cd = v_tri.port_cd AND vb.mfst_type = v_tri.mfst_type AND vb.mfst_nbr = v_tri.mfst_nbr
               AND vb.mfst_dt = v_tri.mfst_dt AND vb.bl_seq = v_tri.bl_seq;
            add_activity(c_subject_bl, 43, bl_key(v_tri.port_cd, v_tri.mfst_type, v_tri.mfst_nbr, v_tri.mfst_dt, v_tri.bl_seq),
                         P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
            P_MESSAGE := FORMS_APX.ARABIC_MESSAGE(18, 109);
            sea_shpmt.disable_mafame;
        ELSIF v_code = 'UPDT_PERMIT_HDR' THEN
            P_UPDATE_HEADER := 'Y';                          -- :GLOBAL.CHOSEN_FUN := 'UPDT_PERMIT_HDR'
            P_MESSAGE := c_msg_update_header;
        ELSE
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_unknown_fun);
        END IF;
    END EXEC_FUNS;

    -- =========================================================================
    -- PACKAGE VERSION   (SELECT SPSS7200.PKG_VERSION FROM dual;)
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
    -- -- APEX-DA: LOAD_PERMITS.PORT_CD / SHPG_AGNT_NBR / CTRY_CD / FRGN_PORT_CD KEY-LISTVAL (LOV forms PORTS_LOV,
    --    LOV_SHPG_AGNTS, LOV_COUNTRIES, LOV_SEA_FRGN_PORTS) -> Popup LOVs with the name as Additional Output.
    -- -- APEX-DA: LOAD_PERMITS.MFST_NBR.KEY-LISTVAL (LOV_VSSL_MFSTS) -> Popup LOV SPSS7200_MANIFEST_NUMBERS (outputs
    --    MFST_DT, ship name, arrival / departure); WHEN-VALIDATE-ITEM -> DA (check + SHIP_CD).
    -- -- APEX-DA: LOAD_PERMITS.PERMIT_NBR.KEY-LISTVAL (LOV_SEA_LOAD_PERMITS) -> search page 720001 (page 0 SEARCH).
    -- -- APEX-DA: TRANSHP_ITEMS.MFST_NBR / BL_SEQ KEY-LISTVAL -> Popup LOVs of the add-BL items; ON-INSERT -> ADD_BL.
    -- -- APEX-DA: TRANSHP_ITEMS.OUT_CNTNR_SEQ.KEY-LISTVAL (LOV_VSSL_CNTNRS) -> Popup LOV column of the items grid.
    -- -- APEX-DA: SET_ITEM_PROPERTY VISIBLE of EDI_* / DOC_INS_* / OUT_CNTNR_* -> server-side display conditions.
END SPSS7200;
/
SHOW ERRORS
