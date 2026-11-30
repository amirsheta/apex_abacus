-- =============================================================================
-- Package body: SPSS2120   (matches spss2120_spec.sql - f345 standard)
-- Source form : SPSS2120.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001 (phase 1)
-- Author      : Claude Code     Created: 2026-11-30   (see the spec history)
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK (APEX commits the page),
--        parameters named after their binds without I_ / IO_ / O_; page items P<page>_X -> P_X;
--        inside SQL every parameter is qualified with its member name; identifiers <= 30 bytes.
-- Layout: PRIVATE HELPERS -> f345 HELPERS -> FORM LEVEL -> BLOCK VSSL_MFSTS -> BLOCK VSSL_BLS -> BLOCK VSSL_CNTNRS
--         -> BLOCK VSSL_BL_ITEMS -> BLOCK BL_OWNER -> VERSION -> UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only).
-- Status: NOT COMPILED.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS2120
AS
    -- ACTIVITY.ADD_ACTIVITY(18, <subject>, <type>, <key>): system object 18 (sea manifests)
    c_activity_object  CONSTANT NUMBER := 18;
    c_subject_bl       CONSTANT NUMBER := 4;      -- VSSL_BLS
    c_subject_cntnr    CONSTANT NUMBER := 5;      -- VSSL_CNTNRS
    c_subject_owner    CONSTANT NUMBER := 23;     -- BL_OWNERS
    -- the Forms key text uses the explicit mask of SPSS2120: TO_CHAR(:VSSL_MFSTS.MFST_DT, 'YYYY-MM-MI')
    c_key_date_format  CONSTANT VARCHAR2(30) := 'YYYY-MM-MI';
    c_datetime_format  CONSTANT VARCHAR2(30) := 'DD-MM-YYYY HH24:MI:SS';   -- OPERATION_YARD_IN / _OUT (display)
    c_split_remark     CONSTANT VARCHAR2(100) := 'بوليصه ناتجه عن الفرز';   -- BL_RMRKS of a BL made by DECOMP_BLS

    -- Forms texts (verbatim)
    c_msg_port_invalid      CONSTANT VARCHAR2(200) := 'رمز الجمرك غير صحيح';
    c_msg_ship_invalid      CONSTANT VARCHAR2(200) := 'رمز باخرة غير موجود..تأكد من الرمز الصحيح';
    c_msg_agent_invalid     CONSTANT VARCHAR2(200) := 'رمز وكيل الشحن غير صحيح ..استخدم القائمة للاستعلام';
    c_msg_bl_agent_unknown  CONSTANT VARCHAR2(200) := 'لا يوجد وكيل شحن مسجل بهذا الرقم';
    c_msg_cntnr_agent_unk   CONSTANT VARCHAR2(200) := 'لا يوجد وكيل شحن بهذا الرقم';
    c_msg_bl_nbr_duplicate  CONSTANT VARCHAR2(200) := 'لا يمكن تكرار الرقم الأصلي للبوليصة على نفس المانفيست';
    c_msg_frgn_port_unknown CONSTANT VARCHAR2(200) := 'لا يوجد ميناء شحن خارجي بهذا الرمز';
    c_msg_dlvry_port_unk    CONSTANT VARCHAR2(200) := 'لا يوجد جمرك بهذا الرمز';
    c_msg_owner_unknown     CONSTANT VARCHAR2(200) := 'لا يوجد مالك بوليصة بهذا الرقم ضمن المانفيست الحالي';
    c_msg_buyer_unknown     CONSTANT VARCHAR2(200) := 'لم يمكن الوصول الى المشتري مسجل بهذا الرقم';
    c_msg_store_dlvry       CONSTANT VARCHAR2(300) := 'لا يكون تاريخ تخزين البوليصة أو جمرك التسليم بدون قيمة،راجع المساندة';
    c_msg_normal_bls        CONSTANT VARCHAR2(300) := 'عدد البوالص العادية المسجلة لا يمكن أن يزيد على العدد في بيانات الهيكل';
    c_msg_excess_bls        CONSTANT VARCHAR2(300) := 'عدد البوالص الزيادة المسجلة لا يمكن أن يزيد على العدد في بيانات الهيكل';
    c_msg_shortage_bls      CONSTANT VARCHAR2(300) := 'عدد البوالص النقص المسجلة لا يمكن أن يزيد على العدد في بيانات الهيكل';
    c_msg_pnlty_to_normal   CONSTANT VARCHAR2(300) := 'لا يمكن تحويل بوليصة تم تسجيلها زيادة أو نقص إلى بوليصة عادية';
    c_msg_frame_excess      CONSTANT VARCHAR2(300) := 'سوف يتم تعديل عدد البوالص الزيادة المسجلة بالهيكل';
    c_msg_frame_shortage    CONSTANT VARCHAR2(300) := 'سوف يتم تعديل عدد البوالص النقص المسجلة بالهيكل';
    c_msg_hawkma_1          CONSTANT VARCHAR2(200) := 'تم احالة البوليصة رقم ';
    c_msg_hawkma_2          CONSTANT VARCHAR2(200) := 'لحوكمة فك لااشتباه لورود تعليمة عليها';
    c_msg_unld_days         CONSTANT VARCHAR2(300) :=
        'لا يمكن أن يكون تاريخ تفريغ البوليصة أكبر من أو أقل من تاريخ تفريغ المانفيست بأكثر من ';
    c_msg_penalties         CONSTANT VARCHAR2(300) := 'توجد الغرامات التالية على تلك البوليصة , ولا يمكن خذفها';
    c_msg_cntnr_mrk_invalid CONSTANT VARCHAR2(200) := 'رقم الحاوية غير صحيح';
    c_msg_cntnr_mrk_dup     CONSTANT VARCHAR2(200) := 'عفوا..سبق تسجيل نفس العلامة المميزة للحاوية على نفس المانفيست';
    c_msg_cntnr_type_unk    CONSTANT VARCHAR2(200) := 'لا يوجد نوع حاوية بهذا الرمز';
    c_msg_tare_min          CONSTANT VARCHAR2(200) := 'يجب ان تكون القيمة أكبر من أو يساوى ';
    c_msg_inspected_many    CONSTANT VARCHAR2(300) := 'سبق ادخال هذه الحاوية للفحص بالأشعة لا يمكن حذف السجل..راجع المساندة الفنية';
    c_msg_xray_pending      CONSTANT VARCHAR2(200) := 'لم يتم انهاء فحص الأشعة';
    c_msg_xray_clean        CONSTANT VARCHAR2(200) := 'سليمة';
    c_msg_xray_suspect      CONSTANT VARCHAR2(200) := 'مشتبه فيها';
    c_msg_goods_unknown     CONSTANT VARCHAR2(200) := 'لا يوجد نوع بضاعة بهذا الرمز';
    c_msg_pkg_unknown       CONSTANT VARCHAR2(200) := 'لا يوجد وحدة تعبئة بهذا الرمز';
    c_msg_unit              CONSTANT VARCHAR2(50)  := 'وحدة';
    c_msg_qty_zero          CONSTANT VARCHAR2(200) := 'لايمكن ادخال كمية قيمتها صفر او اقل من الصفر ';
    c_msg_wt_zero           CONSTANT VARCHAR2(200) := 'لايمكن ادخال وزن قيمتها صفر او اقل من الصفر ';
    c_msg_items_weight      CONSTANT VARCHAR2(300) := 'وزن الأصناف للبوليصة لا يمكن أن يزيد عن القيمة فى بيانات البوليصة';
    c_msg_weight_left       CONSTANT VARCHAR2(100) := ' الوزن المتبقى   ';
    c_msg_transit_items     CONSTANT VARCHAR2(200) := 'موقع التخزين للاصناف يجب أن يكون ترانزيت';
    c_msg_transship_items   CONSTANT VARCHAR2(200) := 'موقع التخزين للاصناف يجب أن يكون مسافنة أو الساحة الجمركية';
    c_msg_no_qty_change     CONSTANT VARCHAR2(200) := 'لم يحدث اى تغير فى الكمية';
    c_msg_no_wt_change      CONSTANT VARCHAR2(200) := 'لم يحدث اى تغير فى الوزن';
    c_msg_suggested_wt      CONSTANT VARCHAR2(200) := 'الوزن المقترح لكل صنف(حاوية)';
    c_msg_last_item         CONSTANT VARCHAR2(200) := ' عدا الصنف الأخير = ';
    c_msg_oil               CONSTANT VARCHAR2(50)  := 'بترول';
    c_msg_bill_transship    CONSTANT VARCHAR2(50)  := 'مسافنة';
    c_msg_bill_deposit      CONSTANT VARCHAR2(50)  := 'مناطق ايداع';
    c_msg_exit_port         CONSTANT VARCHAR2(50)  := 'جمرك الخروج';
    c_msg_dlvry_port        CONSTANT VARCHAR2(50)  := 'جمرك التسليم';
    c_msg_transship_port    CONSTANT VARCHAR2(50)  := 'جمرك المسافنة';
    -- MSGGETTEXT texts (CIC_AMSG mess_list, scripts/cic_amsg.py): 78 '<p1> يجب إدخاله', 13 'لا يوجد <p1>'
    c_msg_bl_nbr_required   CONSTANT VARCHAR2(200) := 'الرقـم الأصلي يجب إدخاله';
    c_msg_ctry_port_req     CONSTANT VARCHAR2(200) := 'بــــلد الشـحن,مينـاء الشحن يجب إدخاله';
    c_msg_contractor_unk    CONSTANT VARCHAR2(200) := 'هذا متعهد التفريغ غير موجود';
    -- APEX-only texts (no Forms text: the Forms trigger raised FORM_TRIGGER_FAILURE without a message, cleared the
    -- block or hid a tab page) - review at UAT
    c_msg_value_invalid     CONSTANT VARCHAR2(200) := ' : القيمة المدخلة غير صحيحة';
    c_msg_no_manifest       CONSTANT VARCHAR2(200) := 'لا يوجد مانفيست مفتوح، اختر المانفيست أولاً';
    c_msg_stage_not_allowed CONSTANT VARCHAR2(200) := 'لا يمكن عرض المانفيست في مرحلته الحالية';
    c_msg_choose_bl         CONSTANT VARCHAR2(200) := 'اختر البوليصة من قائمة البوالص أولاً';
    c_msg_no_items_tab      CONSTANT VARCHAR2(200) := 'لا تسجل أصناف لهذه البوليصة';
    c_msg_no_delete         CONSTANT VARCHAR2(200) := 'لا يمكن حذف هذا السجل';

    TYPE t_flags IS RECORD (ins BOOLEAN, upd BOOLEAN, del BOOLEAN);

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================

    -- 'Y' / 'N' of a flag item
    FUNCTION yn (p_value IN BOOLEAN) RETURN VARCHAR2
    IS
    BEGIN
        RETURN CASE WHEN p_value THEN 'Y' ELSE 'N' END;
    END yn;

    -- INTRFACE.MAKE_BLOCK_FULL_OPERATION(block, insert, update, delete) / MAKE_BLOCK_QUERY_ONLY
    PROCEDURE set_flags (p_flags IN OUT t_flags, p_ins IN BOOLEAN, p_upd IN BOOLEAN, p_del IN BOOLEAN)
    IS
    BEGIN
        p_flags.ins := p_ins;
        p_flags.upd := p_upd;
        p_flags.del := p_del;
    END set_flags;

    -- STR.DISPARBMSG(18, n) text / error
    FUNCTION msg (p_nbr IN NUMBER) RETURN VARCHAR2
    IS
    BEGIN
        RETURN FORMS_APX.ARABIC_MESSAGE(c_activity_object, p_nbr);
    END msg;

    -- RAISE FORM_TRIGGER_FAILURE without a Forms text: the label of the item and an APEX text
    FUNCTION invalid (p_label IN VARCHAR2) RETURN VARCHAR2
    IS
    BEGIN
        RETURN p_label || c_msg_value_invalid;
    END invalid;

    -- ACTIVITY.ADD_ACTIVITY(18, p_subject, p_type, p_key) of CIC_LIB.pld -> ACTIVITY_DB with the f345 items
    -- (as SPSS2110 add_activity). Failure: SEA_SHPMT.DISABLE_MAFAME + RAISE FORM_TRIGGER_FAILURE.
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

    -- Hijri date text of the page (FORMS_APX.HIJRI_DATE_FORMAT) <-> DATE
    FUNCTION hdate (p_text IN VARCHAR2) RETURN DATE
    IS
    BEGIN
        RETURN FORMS_APX.HIJRI_TEXT_TO_DATE(p_text);
    END hdate;

    -- the header row of the open manifest (P0_PAGE_PK = ROWID of VSSL_MFSTS, URL-safe or not)
    FUNCTION manifest (p_page_pk IN VARCHAR2) RETURN vssl_mfsts%ROWTYPE
    IS
        v_row   vssl_mfsts%ROWTYPE;
        v_rowid VARCHAR2(30) := FORMS_APX.ROWID_FROM_URL(p_page_pk);
    BEGIN
        SELECT * INTO v_row FROM vssl_mfsts vm WHERE vm.ROWID = CHARTOROWID(v_rowid);
        RETURN v_row;
    EXCEPTION
        WHEN NO_DATA_FOUND OR VALUE_ERROR OR INVALID_ROWID THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_manifest);
            RETURN v_row;
    END manifest;

    -- the Forms PKEY: PORT_CD!MFST_TYPE!MFST_NBR!TO_CHAR(MFST_DT, 'YYYY-MM-MI')
    FUNCTION manifest_key (p_mfst IN vssl_mfsts%ROWTYPE) RETURN VARCHAR2
    IS
    BEGIN
        RETURN p_mfst.port_cd || '!' || p_mfst.mfst_type || '!' || p_mfst.mfst_nbr || '!'
               || TO_CHAR(p_mfst.mfst_dt, c_key_date_format);
    END manifest_key;

    -- "IF :VSSL_MFSTS.EDI_ACCOUNT_ID IS NOT NULL AND :VSSL_MFSTS.EDI_STA_CD <> 9 THEN SEA_SHPMT.ENABLE_MAFAME"
    PROCEDURE enable_mafame (p_mfst IN vssl_mfsts%ROWTYPE)
    IS
    BEGIN
        IF p_mfst.edi_account_id IS NOT NULL AND p_mfst.edi_sta_cd <> 9 THEN
            sea_shpmt.enable_mafame;
        END IF;
    END enable_mafame;

    -- SC_PORT_SETTING value (NULL when there is none)
    FUNCTION port_setting (p_var_name  IN VARCHAR2,
                           p_sysobj_id IN NUMBER DEFAULT 18) RETURN VARCHAR2
    IS
        v_value sc_port_setting.var_value%TYPE;
    BEGIN
        SELECT sps.var_value INTO v_value FROM sc_port_setting sps
         WHERE sps.var_name = p_var_name AND sps.sysobj_id = p_sysobj_id AND ROWNUM = 1;
        RETURN v_value;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN NULL;
    END port_setting;

    -- "IF :GLOBAL.VAR_EDI_START_DATE <> 'NULL' THEN SEA_SHPMT.ENABLE_MAFAME" (BL_OWNER, VSSL_MFSTS)
    PROCEDURE enable_mafame_edi_start
    IS
    BEGIN
        IF port_setting('EDI_START_DATE', 999) <> 'NULL' THEN
            sea_shpmt.enable_mafame;
        END IF;
    END enable_mafame_edi_start;

    -- GNRL.GET_CUSTOMS_SETTING(name, system) as a number (NULL -> 0)
    FUNCTION customs_setting (p_name IN VARCHAR2, p_sysobj_id IN NUMBER) RETURN NUMBER
    IS
    BEGIN
        RETURN NVL(TO_NUMBER(gnrl.get_customs_setting(p_name, p_sysobj_id)), 0);
    EXCEPTION
        WHEN VALUE_ERROR THEN
            RETURN 0;
    END customs_setting;

    -- :PARAMETER.MFST_DT_CHK_DAYS (WHEN-NEW-FORM-INSTANCE: SC_PORT_SETTING 18 MFST_DT_CHK_DAYS, default 15)
    FUNCTION mfst_dt_chk_days RETURN NUMBER
    IS
    BEGIN
        RETURN NVL(TO_NUMBER(port_setting('MFST_DT_CHK_DAYS')), 15);
    EXCEPTION
        WHEN OTHERS THEN
            RETURN 15;
    END mfst_dt_chk_days;

    -- CGFK$QRY_* look-ups (NULL when not found)
    FUNCTION port_name (p_port_cd IN NUMBER) RETURN VARCHAR2
    IS
        v_name sd_ports.port_name%TYPE;
    BEGIN
        SELECT l_sdp.port_name INTO v_name FROM sd_ports l_sdp WHERE l_sdp.port_cd = p_port_cd;
        RETURN v_name;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN NULL;
    END port_name;

    FUNCTION agent_name (p_shpg_agnt_nbr IN NUMBER) RETURN VARCHAR2
    IS
        v_name shpg_agnts.agnt_arbc_name%TYPE;
    BEGIN
        SELECT shag.agnt_arbc_name INTO v_name FROM shpg_agnts shag WHERE shag.shpg_agnt_nbr = p_shpg_agnt_nbr;
        RETURN v_name;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN NULL;
    END agent_name;

    FUNCTION country_name (p_ctry_cd IN NUMBER, p_active_only IN BOOLEAN DEFAULT FALSE) RETURN VARCHAR2
    IS
        v_name countries.crty_arbc_name%TYPE;
        v_sta  countries.ctry_status%TYPE;
    BEGIN
        SELECT ctry.crty_arbc_name, ctry.ctry_status INTO v_name, v_sta FROM countries ctry WHERE ctry.ctry_cd = p_ctry_cd;
        IF p_active_only AND v_sta <> 1 THEN
            RETURN NULL;
        END IF;
        RETURN v_name;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN NULL;
    END country_name;

    -- FORIEGN_PORTS of a country (p_type NULL = sea port with status 1, as the WHEN-VALIDATE-ITEMs; else the stored type)
    FUNCTION foreign_port_name (p_ctry_cd IN NUMBER, p_port_cd IN VARCHAR2, p_type IN VARCHAR2 DEFAULT NULL)
       RETURN VARCHAR2
    IS
        v_name foriegn_ports.port_eng_name%TYPE;
    BEGIN
        SELECT fp.port_eng_name INTO v_name FROM foriegn_ports fp
         WHERE fp.ctry_cd = p_ctry_cd AND fp.port_cd = p_port_cd
           AND ((p_type IS NULL AND fp.port_type_cd = 1 AND fp.port_status = 1) OR fp.port_type_cd = p_type);
        RETURN v_name;
    EXCEPTION
        WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
            RETURN NULL;
    END foreign_port_name;

    FUNCTION contractor_name (p_port_cntrctr_cd IN VARCHAR2) RETURN VARCHAR2
    IS
        v_name port_contractors.port_cntrctr_aname%TYPE;
    BEGIN
        SELECT pc.port_cntrctr_aname INTO v_name FROM port_contractors pc
         WHERE pc.port_cntrctr_cd = p_port_cntrctr_cd AND pc.port_cntrctr_status = 1;
        RETURN v_name;
    EXCEPTION
        WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
            RETURN NULL;
    END contractor_name;

    -- the BL row of the manifest (all NULL when there is none)
    FUNCTION bl_row (p_mfst IN vssl_mfsts%ROWTYPE, p_bl_seq IN NUMBER) RETURN vssl_bls%ROWTYPE
    IS
        v_row vssl_bls%ROWTYPE;
    BEGIN
        IF p_bl_seq IS NULL THEN
            RETURN v_row;
        END IF;
        SELECT * INTO v_row FROM vssl_bls vb
         WHERE vb.port_cd = p_mfst.port_cd AND vb.mfst_type = p_mfst.mfst_type
           AND vb.mfst_nbr = p_mfst.mfst_nbr AND vb.mfst_dt = p_mfst.mfst_dt AND vb.bl_seq = p_bl_seq;
        RETURN v_row;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN v_row;
    END bl_row;

    -- the MFST_FRAMES row of an agent (p_found FALSE when there is none)
    FUNCTION frame_row (p_mfst IN vssl_mfsts%ROWTYPE, p_agent IN NUMBER, p_found OUT BOOLEAN) RETURN mfst_frames%ROWTYPE
    IS
        v_row mfst_frames%ROWTYPE;
    BEGIN
        SELECT * INTO v_row FROM mfst_frames mf
         WHERE mf.port_cd = p_mfst.port_cd AND mf.mfst_type = p_mfst.mfst_type
           AND mf.mfst_nbr = p_mfst.mfst_nbr AND mf.mfst_dt = p_mfst.mfst_dt AND mf.shpg_agnt_nbr = p_agent;
        p_found := TRUE;
        RETURN v_row;
    EXCEPTION
        WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
            p_found := FALSE;
            RETURN v_row;
    END frame_row;

    -- the agent of a manifest with one frame only (WHEN-CREATE-RECORD of VSSL_BLS / VSSL_CNTNRS), else NULL
    FUNCTION single_frame_agent (p_mfst IN vssl_mfsts%ROWTYPE) RETURN NUMBER
    IS
        v_count NUMBER;
        v_agent NUMBER;
    BEGIN
        SELECT COUNT(mf.shpg_agnt_nbr), MIN(mf.shpg_agnt_nbr) INTO v_count, v_agent FROM mfst_frames mf
         WHERE mf.port_cd = p_mfst.port_cd AND mf.mfst_type = p_mfst.mfst_type
           AND mf.mfst_nbr = p_mfst.mfst_nbr AND mf.mfst_dt = p_mfst.mfst_dt;
        RETURN CASE WHEN v_count = 1 THEN v_agent END;
    END single_frame_agent;

    -- "EDI manifest of an agent user with activity 18-1-15": MAKE_BLOCK_QUERY_ONLY of every detail block
    FUNCTION edi_query_only (p_mfst IN vssl_mfsts%ROWTYPE, p_usr_type IN NUMBER) RETURN BOOLEAN
    IS
        v_count NUMBER;
        v_key   VARCHAR2(200) := manifest_key(p_mfst);
    BEGIN
        IF p_mfst.edi_account_id IS NULL OR NVL(p_usr_type, 0) <> 3 THEN
            RETURN FALSE;
        END IF;
        SELECT COUNT(1) INTO v_count FROM dual
         WHERE EXISTS (SELECT 1 FROM activity_transactions act
                        WHERE act.sysobj_id = 18 AND act.subj_code = 1 AND act.actvy_type = 15
                          AND act.actvy_sub_id = v_key);
        RETURN v_count > 0;
    END edi_query_only;

    -- PU GET_EXCEED_BL (EXCESS_BLS + SHORTAGE_BLS of the agent frame)
    FUNCTION exceed_bls (p_mfst IN vssl_mfsts%ROWTYPE, p_agent IN NUMBER) RETURN NUMBER
    IS
        v_found BOOLEAN;
        v_frame mfst_frames%ROWTYPE := frame_row(p_mfst, p_agent, v_found);
    BEGIN
        RETURN CASE WHEN v_found THEN v_frame.excess_bls + v_frame.shortage_bls ELSE 0 END;
    END exceed_bls;

    -- the frame of the agent was sent by EDI and waits for data (CGFK activity 18-2-4 latest of 1 / 4, EDI_STA_CD 3)
    FUNCTION frame_edi_activity (p_mfst IN vssl_mfsts%ROWTYPE, p_agent IN NUMBER) RETURN BOOLEAN
    IS
        v_key   VARCHAR2(200) := p_mfst.port_cd || '!1!' || p_mfst.mfst_nbr || '!'
                                 || TO_CHAR(p_mfst.mfst_dt, c_key_date_format) || '!' || p_agent;
        v_count NUMBER;
    BEGIN
        SELECT COUNT(1) INTO v_count FROM dual
         WHERE EXISTS (SELECT 1 FROM activity_transactions act
                        WHERE act.sysobj_id = 18 AND act.subj_code = 2 AND act.actvy_type = 4 AND act.actvy_sub_id = v_key
                          AND act.actvy_date = (SELECT MAX(act2.actvy_date) FROM activity_transactions act2
                                                 WHERE act2.sysobj_id = 18 AND act2.subj_code = 2
                                                   AND act2.actvy_type IN (1, 4) AND act2.actvy_sub_id = v_key));
        RETURN v_count > 0;
    END frame_edi_activity;

    -- PU CHECK_BL_AGNT / CHECK_CNTNR_AGNT: may the agent user add one more BL / container to its frame (1) or not (0)
    FUNCTION agent_frame_has_room (p_mfst IN vssl_mfsts%ROWTYPE, p_agent IN NUMBER, p_containers IN BOOLEAN)
       RETURN NUMBER
    IS
        v_error  VARCHAR2(1000);
        v_edi    VARCHAR2(100);
        v_found  BOOLEAN;
        v_frame  mfst_frames%ROWTYPE;
        v_count  NUMBER;
    BEGIN
        IF sea_shpmt.chk_agnt_is_actv(p_agent, v_error, v_edi) = 0 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(v_error);            -- Forms: STR.DISPALERT(ERROR_MSG) + RETURN 0
        END IF;
        v_frame := frame_row(p_mfst, p_agent, v_found);
        IF NOT v_found THEN
            RETURN 0;
        END IF;
        IF p_containers THEN
            SELECT COUNT(vc.shpg_agnt_nbr) INTO v_count FROM vssl_cntnrs vc
             WHERE vc.port_cd = p_mfst.port_cd AND vc.mfst_type = p_mfst.mfst_type AND vc.mfst_nbr = p_mfst.mfst_nbr
               AND vc.mfst_dt = p_mfst.mfst_dt AND vc.shpg_agnt_nbr = p_agent;
            RETURN CASE WHEN NVL(v_frame.agnt_tot_cntnrs, 0) <= v_count THEN 0 ELSE 1 END;
        END IF;
        SELECT COUNT(vb.shpg_agnt_nbr) INTO v_count FROM vssl_bls vb
         WHERE vb.port_cd = p_mfst.port_cd AND vb.mfst_type = p_mfst.mfst_type AND vb.mfst_nbr = p_mfst.mfst_nbr
           AND vb.mfst_dt = p_mfst.mfst_dt AND vb.shpg_agnt_nbr = p_agent;
        RETURN CASE WHEN NVL(v_frame.agnt_tot_bls, 0) + NVL(v_frame.excess_bls, 0) + NVL(v_frame.shortage_bls, 0) <= v_count
                    THEN 0 ELSE 1 END;
    END agent_frame_has_room;

    -- PU CHECK_CNTNR_BL_STATE: 1 = every BL of the container's items is open (status 0, 1, 21), 0 = one is not,
    -- 9 = the container has no item; always 1 for a manifest type <> 1
    FUNCTION container_bl_state (p_mfst IN vssl_mfsts%ROWTYPE, p_cntnr_seq IN NUMBER) RETURN NUMBER
    IS
        v_items  NUMBER;
        v_closed NUMBER;
    BEGIN
        IF p_mfst.mfst_type <> 1 THEN
            RETURN 1;
        END IF;
        SELECT COUNT(*), COUNT(CASE WHEN bl.bl_sta_cd NOT IN (0, 1, 21) THEN 1 END)
          INTO v_items, v_closed
          FROM vssl_bl_items itm, vssl_bls bl
         WHERE itm.port_cd = bl.port_cd AND itm.mfst_type = bl.mfst_type AND itm.mfst_nbr = bl.mfst_nbr
           AND itm.mfst_dt = bl.mfst_dt AND itm.bl_seq = bl.bl_seq
           AND itm.port_cd = p_mfst.port_cd AND itm.mfst_type = p_mfst.mfst_type AND itm.mfst_nbr = p_mfst.mfst_nbr
           AND itm.mfst_dt = p_mfst.mfst_dt AND itm.cntnr_seq = p_cntnr_seq;
        RETURN CASE WHEN v_items = 0 THEN 9 WHEN v_closed > 0 THEN 0 ELSE 1 END;
    END container_bl_state;

    -- PU CHECK_OWNER_BL_STATE: 1 = the owner has no BL or every BL of the owner is open (0, 1, 21), else 0
    FUNCTION owner_bl_state (p_mfst IN vssl_mfsts%ROWTYPE, p_owner_nbr IN NUMBER) RETURN NUMBER
    IS
        v_closed NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_closed FROM vssl_bls vb
         WHERE vb.port_cd = p_mfst.port_cd AND vb.mfst_type = p_mfst.mfst_type AND vb.mfst_nbr = p_mfst.mfst_nbr
           AND vb.mfst_dt = p_mfst.mfst_dt AND vb.owner_nbr = p_owner_nbr AND vb.bl_sta_cd NOT IN (0, 1, 21);
        RETURN CASE WHEN v_closed > 0 THEN 0 ELSE 1 END;
    END owner_bl_state;

    -- PU BLS_IN_CRRCT: BLs of the manifest in stage 6 (correction)
    FUNCTION bls_in_correction (p_mfst IN vssl_mfsts%ROWTYPE) RETURN NUMBER
    IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_count FROM vssl_bls vb
         WHERE vb.port_cd = p_mfst.port_cd AND vb.mfst_type = p_mfst.mfst_type AND vb.mfst_nbr = p_mfst.mfst_nbr
           AND vb.mfst_dt = p_mfst.mfst_dt AND vb.bl_stg_cd = 6;
        RETURN v_count;
    END bls_in_correction;

    -- VSSL_BL_ITEMS of the manifest: count of the items of a container and of those of an open BL
    -- (WHEN-NEW-RECORD-INSTANCE BL_OPEN_EXIST; p_stages = '2,3' for agent users, '2,3,4,6' for the others)
    PROCEDURE container_items (p_mfst      IN     vssl_mfsts%ROWTYPE,
                               p_cntnr_seq IN     NUMBER,
                               p_agent     IN     BOOLEAN,
                               p_items        OUT NUMBER,
                               p_open         OUT NUMBER)
    IS
        v_agent NUMBER := CASE WHEN p_agent THEN 1 ELSE 0 END;   -- no BOOLEAN inside SQL (DB 12.1)
    BEGIN
        SELECT COUNT(*),
               COUNT(CASE WHEN ((v_agent = 1 AND vb.bl_stg_cd IN (2, 3)) OR (v_agent = 0 AND vb.bl_stg_cd IN (2, 3, 4, 6)))
                           AND vb.dcltn_isn IS NULL AND vb.stats_dcltn_isn IS NULL THEN 1 END)
          INTO p_items, p_open
          FROM vssl_bl_items vbi, vssl_bls vb
         WHERE vbi.port_cd = p_mfst.port_cd AND vbi.mfst_type = p_mfst.mfst_type AND vbi.mfst_nbr = p_mfst.mfst_nbr
           AND vbi.mfst_dt = p_mfst.mfst_dt AND vbi.cntnr_seq = p_cntnr_seq
           AND vb.port_cd (+) = vbi.port_cd AND vb.mfst_type (+) = vbi.mfst_type AND vb.mfst_nbr (+) = vbi.mfst_nbr
           AND vb.mfst_dt (+) = vbi.mfst_dt AND vb.bl_seq (+) = vbi.bl_seq;
    END container_items;

    -- the goods type needs a mark (SEA_GOODS_TYPES.MARK_REQ = 1) and the mark exists on another item of the manifest
    FUNCTION item_mark_duplicate (p_mfst        IN vssl_mfsts%ROWTYPE,
                                  p_bl_seq      IN NUMBER,
                                  p_item_seq    IN NUMBER,
                                  p_gds_type_cd IN NUMBER,
                                  p_item_mark   IN VARCHAR2) RETURN BOOLEAN
    IS
        v_req   sea_goods_types.mark_req%TYPE;
        v_count NUMBER;
    BEGIN
        IF p_item_mark IS NULL THEN
            RETURN FALSE;
        END IF;
        SELECT sgt.mark_req INTO v_req FROM sea_goods_types sgt WHERE sgt.gds_type_cd = p_gds_type_cd;
        IF v_req <> 1 THEN
            RETURN FALSE;
        END IF;
        SELECT COUNT(1) INTO v_count FROM dual
         WHERE EXISTS (SELECT 1 FROM vssl_bl_items vbi
                        WHERE vbi.port_cd = p_mfst.port_cd AND vbi.mfst_type = p_mfst.mfst_type
                          AND vbi.mfst_nbr = p_mfst.mfst_nbr AND vbi.mfst_dt = p_mfst.mfst_dt
                          AND vbi.item_mark = p_item_mark
                          AND (vbi.bl_seq != p_bl_seq OR vbi.item_seq != NVL(p_item_seq, -1)));
        RETURN v_count > 0;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN FALSE;
    END item_mark_duplicate;

    -- delete checks of the Designer CGRI$CHK_* units: a dependent row exists -> MSGGETTEXT(5, 'Cannot delete <p1> while
    -- dependent <p2> exists', parent, child) = CIC_AMSG 5 'لا يمكن حذف %s طالما أن التابع %s موجود'
    PROCEDURE refuse_if_children (p_count IN NUMBER, p_parent IN VARCHAR2, p_child IN VARCHAR2)
    IS
    BEGIN
        IF p_count > 0 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE('لا يمكن حذف ' || p_parent || ' طالما أن التابع ' || p_child || ' موجود');
        END IF;
    END refuse_if_children;

    -- =========================================================================
    -- f345 HELPERS
    -- =========================================================================
    PROCEDURE P0_PAGE_PK_CHECK (P_PAGE_PK       IN OUT VARCHAR2,
                                APP_P_MFST_TYPE IN     NUMBER,
                                P_MOSAFANEH     IN     NUMBER,
                                V_USR_TYPE      IN     NUMBER)
    IS
        v_row vssl_mfsts%ROWTYPE;
    BEGIN
        IF P_PAGE_PK IS NULL THEN
            RETURN;
        END IF;
        P_PAGE_PK := FORMS_APX.ROWID_FROM_URL(P_PAGE_PK);   -- URL-safe ROWID of page 212001 -> ROWID
        SELECT * INTO v_row FROM vssl_mfsts vm WHERE vm.ROWID = CHARTOROWID(P0_PAGE_PK_CHECK.P_PAGE_PK);
        IF PRE_QUERY(v_row.port_cd, NVL(APP_P_MFST_TYPE, v_row.mfst_type), v_row.mfst_nbr, P_MOSAFANEH, V_USR_TYPE) IS NULL
           OR v_row.mfst_type <> NVL(APP_P_MFST_TYPE, v_row.mfst_type) THEN
            P_PAGE_PK := NULL;
        END IF;
    EXCEPTION
        WHEN OTHERS THEN   -- not a ROWID (ORA-01410), no row, stage not allowed
            P_PAGE_PK := NULL;
    END P0_PAGE_PK_CHECK;

    PROCEDURE OPEN_DIALOG (P_BLOCK     IN     VARCHAR2,
                           P_PAGE_PK   IN     VARCHAR2,
                           P_BL_SEQ    IN     NUMBER,
                           APP_ID      IN     NUMBER,
                           P_CALL_URL     OUT VARCHAR2)
    IS
        v_mfst vssl_mfsts%ROWTYPE := manifest(P_PAGE_PK);
        v_bl   vssl_bls%ROWTYPE;
        v_page NUMBER;
    BEGIN
        v_page := CASE P_BLOCK WHEN 'VSSL_BLS' THEN 212002 WHEN 'VSSL_CNTNRS' THEN 212003
                               WHEN 'VSSL_BL_ITEMS' THEN 212004 WHEN 'BL_OWNER' THEN 212005 END;
        IF v_page IS NULL THEN
            RAISE_APPLICATION_ERROR(-20001, 'SPSS2120.OPEN_DIALOG: unknown block ' || P_BLOCK);
        END IF;
        IF P_BLOCK = 'VSSL_BL_ITEMS' THEN
            -- VSSL_BL_ITEMS.WHEN-NEW-RECORD-INSTANCE: no current BL -> GO_BLOCK('VSSL_BLS') + FTF; tab page
            -- CG$M_TAB_1_PAGE_3 hidden for a BL of shipment type 8 (VSSL_BLS.WHEN-NEW-RECORD-INSTANCE)
            v_bl := bl_row(v_mfst, P_BL_SEQ);
            IF v_bl.bl_seq IS NULL THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_choose_bl);
            ELSIF v_bl.shpmt_type_cd = 8 OR v_mfst.mfst_type = 3 THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_items_tab);
            END IF;
        END IF;
        P_CALL_URL := APEX_PAGE.GET_URL(p_application => OPEN_DIALOG.APP_ID, p_page => v_page,
                                        p_clear_cache => TO_CHAR(v_page),
                                        p_triggering_element => 'apex.jQuery(document)');
    END OPEN_DIALOG;

    PROCEDURE MANIFEST_CONTEXT (P_PAGE_PK   IN     VARCHAR2,
                                P_PORT_CD      OUT NUMBER,
                                P_MFST_TYPE    OUT NUMBER,
                                P_MFST_NBR     OUT NUMBER,
                                P_MFST_DT      OUT VARCHAR2)
    IS
        v_mfst vssl_mfsts%ROWTYPE := manifest(P_PAGE_PK);
    BEGIN
        P_PORT_CD   := v_mfst.port_cd;
        P_MFST_TYPE := v_mfst.mfst_type;
        P_MFST_NBR  := v_mfst.mfst_nbr;
        P_MFST_DT   := FORMS_APX.HIJRI_TEXT(v_mfst.mfst_dt);
    END MANIFEST_CONTEXT;

    PROCEDURE DISABLE_MAFAME
    IS
    BEGIN
        sea_shpmt.disable_mafame;
    END DISABLE_MAFAME;

    -- =========================================================================
    -- FORM LEVEL
    -- =========================================================================
    PROCEDURE WHEN_NEW_FORM_INSTANCE (V_USR_TYPE      IN NUMBER,
                                      P_SHPG_AGNT_NBR IN NUMBER)
    IS
    BEGIN
        -- an agent user (type 3) without agent number may not use the form: 18-70, EXIT_FORM
        IF V_USR_TYPE = 3 AND P_SHPG_AGNT_NBR IS NULL THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 70);
        END IF;
        -- INIT_FORM: :GLOBAL.OWNER_NBR / BL_SEQ / CNTNR_SEQ / ITEM_SEQ ... := NULL - the APEX grids need no globals.
        -- -- APEX-DA: the MFST_TYPE item is never entrable (INTRFACE.MAKE_FIELD_ENTRABLE('VSSL_MFSTS.MFST_TYPE', FALSE)).
        NULL;
    END WHEN_NEW_FORM_INSTANCE;

    PROCEDURE PARAMETERS_ENTRY (P_MFST_PORT_CD  IN OUT NUMBER,
                                P_MFST_NBR      IN OUT NUMBER,
                                P_MFST_DT       IN OUT VARCHAR2,
                                P_MFST_STAT     IN OUT NUMBER,
                                APP_P_MFST_TYPE IN     NUMBER,
                                P_MOSAFANEH     IN     NUMBER,
                                V_USR_TYPE      IN     NUMBER,
                                P_PAGE_PK       IN OUT VARCHAR2)
    IS
        v_stat NUMBER := P_MFST_STAT;
        v_dt   DATE;
        v_rows NUMBER;
    BEGIN
        IF P_MFST_PORT_CD IS NULL OR P_MFST_NBR IS NULL OR P_MFST_DT IS NULL THEN
            RETURN;
        END IF;
        v_dt := hdate(P_MFST_DT);
        -- the parameters are used once (Forms: EXECUTE_QUERY on entry)
        P_MFST_STAT := NULL;
        IF v_stat IS NOT NULL AND v_stat <= 1 THEN
            P_MFST_PORT_CD := NULL;
            P_MFST_NBR := NULL;
            P_MFST_DT := NULL;
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 810);         -- EXIT_FORM
        END IF;
        SELECT COUNT(*), MIN(ROWIDTOCHAR(vm.ROWID)) INTO v_rows, PARAMETERS_ENTRY.P_PAGE_PK FROM vssl_mfsts vm
         WHERE vm.port_cd = PARAMETERS_ENTRY.P_MFST_PORT_CD AND vm.mfst_nbr = PARAMETERS_ENTRY.P_MFST_NBR
           AND vm.mfst_dt = v_dt AND vm.mfst_type = NVL(PARAMETERS_ENTRY.APP_P_MFST_TYPE, vm.mfst_type)
           AND vm.mfst_stg_cd <> 1;
        P_MFST_PORT_CD := NULL;
        P_MFST_NBR := NULL;
        P_MFST_DT := NULL;
        IF v_rows <> 1 THEN
            P_PAGE_PK := NULL;
        ELSE
            P0_PAGE_PK_CHECK(P_PAGE_PK, APP_P_MFST_TYPE, P_MOSAFANEH, V_USR_TYPE);
        END IF;
    END PARAMETERS_ENTRY;

    -- =========================================================================
    -- BLOCK VSSL_MFSTS  -  query
    -- =========================================================================
    PROCEDURE MFST_NBR_WHEN_VALIDATE_ITEM (P_PORT_CD     IN     NUMBER,
                                           P_MFST_TYPE   IN     NUMBER,
                                           P_MFST_NBR    IN     NUMBER,
                                           P_MFST_EXISTS    OUT VARCHAR2)
    IS
        v_count NUMBER;
    BEGIN
        P_MFST_EXISTS := 'N';
        IF P_MFST_NBR IS NULL THEN
            RETURN;
        END IF;
        SELECT COUNT(*) INTO v_count FROM vssl_mfsts vm
         WHERE vm.port_cd = NVL(MFST_NBR_WHEN_VALIDATE_ITEM.P_PORT_CD, vm.port_cd)
           AND vm.mfst_type = MFST_NBR_WHEN_VALIDATE_ITEM.P_MFST_TYPE
           AND vm.mfst_nbr = MFST_NBR_WHEN_VALIDATE_ITEM.P_MFST_NBR;
        IF v_count = 0 THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 710);           -- لا يوجد مانفست بهذا الرقم
        ELSIF v_count = 1 THEN
            P_MFST_EXISTS := 'Y';
        ELSE
            P_MFST_EXISTS := 'M';                              -- SHOW_MFST_LOV -> search page 212001
        END IF;
    END MFST_NBR_WHEN_VALIDATE_ITEM;

    FUNCTION PRE_QUERY (P_PORT_CD   IN NUMBER,
                        P_MFST_TYPE IN NUMBER,
                        P_MFST_NBR  IN NUMBER,
                        P_MOSAFANEH IN NUMBER,
                        V_USR_TYPE  IN NUMBER)
       RETURN VARCHAR2
    IS
        v_rowid VARCHAR2(30);
        v_stage NUMBER;
    BEGIN
        -- block WHERE: MFST_STG_CD <> 1 and, for P_MOSAFANEH = 1, a BL in the transshipment yard (STRG_LOC_CD 3).
        -- SUGGESTION: the Forms subquery compares VSSL_MFSTS with itself (VSSL_MFSTS.PORT_CD = VSSL_MFSTS.PORT_CD ...),
        -- so it means "a BL with STRG_LOC_CD 3 exists anywhere"; kept as written - correlate it with the manifest?
        SELECT ROWIDTOCHAR(vm.ROWID), vm.mfst_stg_cd
          INTO v_rowid, v_stage
          FROM vssl_mfsts vm
         WHERE vm.port_cd = NVL(PRE_QUERY.P_PORT_CD, vm.port_cd)
           AND vm.mfst_type = PRE_QUERY.P_MFST_TYPE
           AND vm.mfst_nbr = PRE_QUERY.P_MFST_NBR
           AND vm.mfst_stg_cd <> 1
           AND (NVL(PRE_QUERY.P_MOSAFANEH, 0) = 0
                OR (NVL(PRE_QUERY.P_MOSAFANEH, 0) = 1
                    AND EXISTS (SELECT 1 FROM vssl_bls vb WHERE vb.strg_loc_cd = 3)));
        -- MFST_DT.KEY-NEXT-ITEM / SHOW_MFST_LOV VALIDE_REC: customs user (2) not in stage 1, agent (3) not in 1, 4, 6
        IF (V_USR_TYPE = 2 AND v_stage = 1) OR (V_USR_TYPE = 3 AND v_stage IN (1, 4, 6)) THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_stage_not_allowed);
        END IF;
        RETURN v_rowid;
    EXCEPTION
        WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
            RETURN NULL;
    END PRE_QUERY;

    PROCEDURE POST_QUERY (P_PORT_CD              IN     NUMBER,
                          P_MFST_TYPE            IN     NUMBER,
                          P_MFST_NBR             IN     NUMBER,
                          P_MFST_DT              IN     VARCHAR2,
                          P_SHIP_CD              IN     NUMBER,
                          P_SHPG_AGNT_NBR        IN     NUMBER,
                          P_PORT_NAME               OUT VARCHAR2,
                          P_AGNT_ARBC_NAME          OUT VARCHAR2,
                          P_L_SHP_VSSL_ARBC_NAME    OUT VARCHAR2,
                          P_L_SHP_NTLY_CTRY_CD      OUT NUMBER,
                          P_FRAME_CNTNRS            OUT NUMBER)
    IS
        v_dt DATE := hdate(P_MFST_DT);
    BEGIN
        -- CGFK$QRY_VSSL_MFSTS_VM_SHP_FK
        BEGIN
            SELECT shp.vssl_arbc_name, shp.ntly_ctry_cd INTO POST_QUERY.P_L_SHP_VSSL_ARBC_NAME, POST_QUERY.P_L_SHP_NTLY_CTRY_CD FROM ships shp
             WHERE shp.port_cd = POST_QUERY.P_PORT_CD AND shp.ship_cd = POST_QUERY.P_SHIP_CD;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                P_L_SHP_VSSL_ARBC_NAME := c_msg_ship_invalid;   -- Forms: Des$Form_errors.PUSH (message, no failure)
        END;
        P_AGNT_ARBC_NAME := agent_name(P_SHPG_AGNT_NBR);
        P_PORT_NAME := port_name(P_PORT_CD);
        -- PRE-RECORD CHECK_MFST_CNTNRS: containers tab page CG$M_TAB_1_PAGE_2 / BL_CNTNRS_QTY visible when > 0
        SELECT NVL(SUM(mf.agnt_tot_cntnrs), 0) INTO POST_QUERY.P_FRAME_CNTNRS FROM mfst_frames mf
         WHERE mf.port_cd = POST_QUERY.P_PORT_CD AND mf.mfst_type = POST_QUERY.P_MFST_TYPE
           AND mf.mfst_nbr = POST_QUERY.P_MFST_NBR AND mf.mfst_dt = v_dt;
    END POST_QUERY;

    PROCEDURE WHEN_CREATE_RECORD (P_CURR_PORT_CD   IN     NUMBER,
                                  APP_P_MFST_TYPE  IN     NUMBER,
                                  P_PORT_CD           OUT NUMBER,
                                  P_PORT_NAME         OUT VARCHAR2,
                                  P_MFST_TYPE         OUT NUMBER)
    IS
    BEGIN
        P_MFST_TYPE := APP_P_MFST_TYPE;
        -- port 34 queries the manifests of port 30 (PORT_CD entrable there: Read Only condition of P2120_PORT_CD)
        P_PORT_CD := CASE WHEN P_CURR_PORT_CD = 34 THEN 30 ELSE P_CURR_PORT_CD END;
        P_PORT_NAME := port_name(P_PORT_CD);
        -- :GLOBAL.OWNER_NBR / BL_SEQ / CNTNR_SEQ / ITEM_SEQ := NULL and SETUP_MNSFT_TYPE: no globals in APEX (spec 0)
    END WHEN_CREATE_RECORD;

    FUNCTION DETAILS_INSERT_ALLOWED (P_PAGE_PK   IN VARCHAR2,
                                     P_PORT_TYPE IN NUMBER,
                                     V_USR_TYPE  IN NUMBER)
       RETURN VARCHAR2
    IS
    BEGIN
        IF P_PAGE_PK IS NULL OR NVL(P_PORT_TYPE, 0) = 2 THEN
            RETURN 'N';
        END IF;
        RETURN yn(NOT edi_query_only(manifest(P_PAGE_PK), V_USR_TYPE));
    END DETAILS_INSERT_ALLOWED;

    PROCEDURE PRE_DELETE
    IS
    BEGIN
        FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_delete);       -- FRM-41049 (the header is query-only here)
    END PRE_DELETE;

    -- =========================================================================
    -- BLOCK VSSL_BLS  -  private helpers
    -- =========================================================================

    -- PU VALIDATE_HAWKMA: the BL waits for a governance (HAWKMA) X-ray result of SAS_BLS without an opposite result
    FUNCTION validate_hawkma (p_mfst IN vssl_mfsts%ROWTYPE, p_bl_seq IN NUMBER) RETURN NUMBER
    IS
        v_cnt  NUMBER;
        v_rslt NUMBER;
    BEGIN
        SELECT COUNT(*), COUNT(CASE WHEN NVL(xpr.opposite_result, 0) <> 1 THEN 1 END)
          INTO v_cnt, v_rslt
          FROM xray_pending_results xpr
         WHERE xpr.port_cd = p_mfst.port_cd AND xpr.mfst_type = p_mfst.mfst_type AND xpr.mfst_nbr = p_mfst.mfst_nbr
           AND xpr.mfst_dt = p_mfst.mfst_dt AND xpr.bl_seq = p_bl_seq AND xpr.inst_flag = 1
           AND NVL(xpr.is_hawkma, 0) = 1 AND xpr.create_by_user = 'SAS_BLS';
        RETURN CASE WHEN v_cnt > 0 AND v_rslt > 0 THEN 1 ELSE 0 END;
    END validate_hawkma;

    -- PU GET_BL_DCLTN / GET_BL_DCLTN_STATS: the (statistical) declaration of the BL's delivery order, 0 when none
    FUNCTION delivery_declaration (p_mfst         IN vssl_mfsts%ROWTYPE,
                                   p_curr_port_cd IN NUMBER,
                                   p_bl_seq       IN NUMBER,
                                   p_stats        IN BOOLEAN) RETURN NUMBER
    IS
        v_agent NUMBER;
        v_do    sea_dlvy_items.do_nbr%TYPE;
        v_do_dt DATE;
        v_isn   NUMBER;
    BEGIN
        SELECT sdi.shpg_agnt_nbr, sdi.do_nbr, sdi.do_iss_dt INTO v_agent, v_do, v_do_dt FROM sea_dlvy_items sdi
         WHERE sdi.port_cd = p_curr_port_cd AND sdi.mfst_type = p_mfst.mfst_type AND sdi.mfst_nbr = p_mfst.mfst_nbr
           AND sdi.mfst_dt = p_mfst.mfst_dt AND sdi.bl_seq = p_bl_seq AND ROWNUM = 1;
        SELECT CASE WHEN p_stats THEN sdo.stats_dcltn_isn ELSE sdo.dcltn_isn END INTO v_isn FROM sea_dlvy_orders sdo
         WHERE sdo.port_cd = p_curr_port_cd AND sdo.shpg_agnt_nbr = v_agent AND sdo.do_nbr = v_do
           AND sdo.do_iss_dt = v_do_dt AND ROWNUM = 1;
        RETURN NVL(v_isn, 0);
    EXCEPTION
        WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
            RETURN 0;
    END delivery_declaration;

    -- the declaration (DECLARATIONS) or statistical declaration (STATS_DCLTNS + CG_REF_CODES) of the current port
    PROCEDURE declaration_info (p_curr_port_cd IN     NUMBER,
                                p_isn          IN     NUMBER,
                                p_stats        IN     BOOLEAN,
                                p_nbr             OUT NUMBER,
                                p_dt              OUT DATE,
                                p_type_name       OUT VARCHAR2,
                                p_status_name     OUT VARCHAR2)
    IS
        v_type NUMBER;
        v_sta  NUMBER;
    BEGIN
        IF p_stats THEN
            SELECT sd.stats_type_cd, sd.stats_nbr, sd.stats_dt, sd.stats_status INTO v_type, p_nbr, p_dt, v_sta
              FROM stats_dcltns sd WHERE sd.port_cd = p_curr_port_cd AND sd.stats_isn = p_isn;
            SELECT SUBSTR(crc.rv_meaning, 1, 20) INTO p_type_name FROM cg_ref_codes crc
             WHERE crc.rv_domain = 'STATS_TYPE' AND crc.rv_low_value = TO_CHAR(v_type);
            SELECT crc.rv_meaning INTO p_status_name FROM cg_ref_codes crc
             WHERE crc.rv_domain = 'STATS_STATUS' AND crc.rv_low_value = TO_CHAR(v_sta);
        ELSE
            SELECT d.dcltn_type_cd, d.dcltn_nbr, d.dcltn_dt, d.dcltn_sta_cd INTO v_type, p_nbr, p_dt, v_sta
              FROM declarations d WHERE d.port_cd = p_curr_port_cd AND d.dcltn_isn = p_isn;
            SELECT dt.type_name INTO p_type_name FROM dcltn_types dt WHERE dt.type_id = v_type;
            SELECT ds.dcltn_sta_desc INTO p_status_name FROM dcltn_status ds
             WHERE ds.dcltn_type_cd = v_type AND ds.dcltn_sta_cd = v_sta;
        END IF;
    EXCEPTION
        WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
            NULL;                                              -- Forms: WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN NULL
    END declaration_info;

    -- the frame of the BL's agent must exist (VSSL_BLS.PRE-INSERT / PRE-UPDATE SELECT * INTO FRAME_REC)
    FUNCTION bl_frame (p_mfst IN vssl_mfsts%ROWTYPE, p_agent IN NUMBER) RETURN mfst_frames%ROWTYPE
    IS
        v_found BOOLEAN;
        v_frame mfst_frames%ROWTYPE := frame_row(p_mfst, p_agent, v_found);
    BEGIN
        IF NOT v_found THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(msg(985));          -- Forms: WHEN OTHERS -> FTF without a text
        END IF;
        RETURN v_frame;
    END bl_frame;

    -- VSSL_BLS.PRE-INSERT / PRE-UPDATE: a new BL_OWNERS row for the owner name typed on the BL (no owner number)
    PROCEDURE new_bl_owner (p_mfst      IN     vssl_mfsts%ROWTYPE,
                            p_ownr_nm   IN     VARCHAR2,
                            p_impr_nbr  IN     NUMBER,
                            p_owner_nbr IN OUT NUMBER)
    IS
    BEGIN
        SELECT NVL(MAX(bo.owner_nbr) + 1, 1) INTO p_owner_nbr FROM bl_owners bo
         WHERE bo.port_cd = p_mfst.port_cd AND bo.mfst_type = p_mfst.mfst_type
           AND bo.mfst_nbr = p_mfst.mfst_nbr AND bo.mfst_dt = p_mfst.mfst_dt;
        INSERT INTO bl_owners (port_cd, mfst_type, mfst_nbr, mfst_dt, owner_nbr, owner_name, owner_std_name, impr_nbr,
                               owner_eng_name)
        VALUES (p_mfst.port_cd, p_mfst.mfst_type, p_mfst.mfst_nbr, p_mfst.mfst_dt, p_owner_nbr, p_ownr_nm,
                str_db.strformat(p_ownr_nm, 0), p_impr_nbr, p_ownr_nm);
    END new_bl_owner;

    -- =========================================================================
    -- BLOCK VSSL_BLS  -  query, record
    -- =========================================================================
    PROCEDURE VSSL_BLS_POST_QUERY (P_PAGE_PK                  IN     VARCHAR2,
                                   P_CURR_PORT_CD             IN     NUMBER,
                                   P_BL_SEQ                   IN     NUMBER,
                                   P_OWNER_NBR                IN     NUMBER,
                                   P_STRG_LOC_CD              IN     NUMBER,
                                   P_ENDORSEMENT              IN     NUMBER,
                                   P_PORT_CNTRCTR_CD          IN     VARCHAR2,
                                   P_BL_STA_CD                IN     NUMBER,
                                   P_SHPG_AGNT_NBR            IN     NUMBER,
                                   P_DLVRY_PORT_CD            IN     NUMBER,
                                   P_BUYER_NBR                IN     NUMBER,
                                   P_CTRY_CD                  IN     NUMBER,
                                   P_FRGN_PORT_CD             IN     VARCHAR2,
                                   P_DCLTN_ISN                IN OUT NUMBER,
                                   P_STATS_DCLTN_ISN          IN     NUMBER,
                                   P_OWNR_NM                     OUT VARCHAR2,
                                   P_IMPR_NBR                    OUT NUMBER,
                                   P_SUSP_GOV_FLAG               OUT NUMBER,
                                   P_BILL_TYPE                   OUT VARCHAR2,
                                   P_DCLTN_STAT_TYPE             OUT VARCHAR2,
                                   P_DCLTN_STA_DESC              OUT VARCHAR2,
                                   P_DCLTN_NBR                   OUT NUMBER,
                                   P_DCLTN_DT                    OUT VARCHAR2,
                                   P_DO_NO                       OUT VARCHAR2,
                                   P_DO_DATE                     OUT VARCHAR2,
                                   P_DLVRY_PORT_LABEL            OUT VARCHAR2,
                                   P_ENDORSEMENT_LOCKED          OUT VARCHAR2,
                                   P_PC_PORT_CNTRCTR_ANAME       OUT VARCHAR2,
                                   P_APP_NBR                     OUT NUMBER,
                                   P_APP_DT                      OUT VARCHAR2,
                                   P_APP_NBR_LABEL               OUT VARCHAR2,
                                   P_APP_DT_LABEL                OUT VARCHAR2,
                                   P_AGNT_ARBC_NAME              OUT VARCHAR2,
                                   P_PORT_NAME                   OUT VARCHAR2,
                                   P_BUYER_ARBC_NAME             OUT VARCHAR2,
                                   P_BUYER_ENG_NAME              OUT VARCHAR2,
                                   P_CRTY_ARBC_NAME              OUT VARCHAR2,
                                   P_PORT_ENG_NAME               OUT VARCHAR2)
    IS
        v_mfst  vssl_mfsts%ROWTYPE := manifest(P_PAGE_PK);
        v_isn   NUMBER;
        v_dt    DATE;
        v_do_dt DATE;
    BEGIN
        -- owner name / importer of the BL owner
        IF P_OWNER_NBR IS NOT NULL THEN
            BEGIN
                SELECT NVL(bo.owner_name, bo.owner_eng_name), bo.impr_nbr INTO VSSL_BLS_POST_QUERY.P_OWNR_NM, VSSL_BLS_POST_QUERY.P_IMPR_NBR FROM bl_owners bo
                 WHERE bo.port_cd = v_mfst.port_cd AND bo.mfst_type = v_mfst.mfst_type AND bo.mfst_nbr = v_mfst.mfst_nbr
                   AND bo.mfst_dt = v_mfst.mfst_dt AND bo.owner_nbr = VSSL_BLS_POST_QUERY.P_OWNER_NBR;
            EXCEPTION
                WHEN NO_DATA_FOUND THEN
                    NULL;
            END;
        END IF;
        -- WAKEEL CR_7481: governance (HAWKMA) BLs of the deposit / transshipment yards
        P_SUSP_GOV_FLAG := 2;
        IF customs_setting('HAWKMA_BLS', 21) = 1 AND P_STRG_LOC_CD IN (1, 2, 3, 5) THEN
            IF validate_hawkma(v_mfst, P_BL_SEQ) = 1 THEN
                P_SUSP_GOV_FLAG := 1;
                P_BILL_TYPE := CASE WHEN P_STRG_LOC_CD IN (1, 2) THEN c_msg_bill_transship ELSE c_msg_bill_deposit END;
            END IF;
        END IF;
        IF v_mfst.mfst_type = 1 THEN
            -- PU SHOW_DCLTN: delivery order and its (statistical) declaration
            BEGIN
                SELECT sdi.do_nbr, sdi.do_iss_dt INTO VSSL_BLS_POST_QUERY.P_DO_NO, v_do_dt FROM sea_dlvy_items sdi
                 WHERE sdi.port_cd = VSSL_BLS_POST_QUERY.P_CURR_PORT_CD AND sdi.mfst_type = v_mfst.mfst_type
                   AND sdi.mfst_nbr = v_mfst.mfst_nbr AND sdi.mfst_dt = v_mfst.mfst_dt
                   AND sdi.bl_seq = VSSL_BLS_POST_QUERY.P_BL_SEQ AND ROWNUM = 1;
                P_DO_DATE := FORMS_APX.HIJRI_TEXT(v_do_dt);
                v_isn := delivery_declaration(v_mfst, P_CURR_PORT_CD, P_BL_SEQ, FALSE);
                IF v_isn > 0 THEN
                    P_DCLTN_ISN := v_isn;
                    declaration_info(P_CURR_PORT_CD, v_isn, FALSE, P_DCLTN_NBR, v_dt, P_DCLTN_STAT_TYPE,
                                     P_DCLTN_STA_DESC);
                ELSE
                    v_isn := delivery_declaration(v_mfst, P_CURR_PORT_CD, P_BL_SEQ, TRUE);
                    IF v_isn > 0 THEN
                        P_DCLTN_ISN := v_isn;                  -- Forms: SELECT STATS_ISN ... INTO :VSSL_BLS.DCLTN_ISN
                        declaration_info(P_CURR_PORT_CD, v_isn, TRUE, P_DCLTN_NBR, v_dt, P_DCLTN_STAT_TYPE,
                                         P_DCLTN_STA_DESC);
                    END IF;
                END IF;
                P_DCLTN_DT := FORMS_APX.HIJRI_TEXT(v_dt);
            EXCEPTION
                WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
                    P_DO_NO := NULL;
                    P_DO_DATE := NULL;
            END;
            P_DLVRY_PORT_LABEL := CASE WHEN P_STRG_LOC_CD = 4 THEN c_msg_exit_port ELSE c_msg_dlvry_port END;
        ELSIF v_mfst.mfst_type IN (2, 3) THEN
            -- 06/03/2011 AHMED A-MONIM: export declaration (DCLTN_ISN) or statistical declaration (STATS_DCLTN_ISN)
            IF P_DCLTN_ISN IS NOT NULL THEN
                declaration_info(P_CURR_PORT_CD, P_DCLTN_ISN, FALSE, P_DCLTN_NBR, v_dt, P_DCLTN_STAT_TYPE,
                                 P_DCLTN_STA_DESC);
            ELSIF P_STATS_DCLTN_ISN IS NOT NULL THEN
                declaration_info(P_CURR_PORT_CD, P_STATS_DCLTN_ISN, TRUE, P_DCLTN_NBR, v_dt, P_DCLTN_STAT_TYPE,
                                 P_DCLTN_STA_DESC);
            END IF;
            P_DCLTN_DT := FORMS_APX.HIJRI_TEXT(v_dt);
        END IF;
        IF P_DLVRY_PORT_LABEL IS NULL THEN
            P_DLVRY_PORT_LABEL := CASE WHEN v_mfst.mfst_type = 4 THEN c_msg_transship_port ELSE c_msg_dlvry_port END;
        END IF;
        -- AHMED WAKEEL DM_3568: an endorsed BL cannot be changed back
        P_ENDORSEMENT_LOCKED := yn(customs_setting('ALLOW_BILL_TRANSFORM', 21) = 1 AND P_ENDORSEMENT = 1);
        P_PC_PORT_CNTRCTR_ANAME := contractor_name(P_PORT_CNTRCTR_CD);
        -- FILL_LOAD_PERMIT (6) / FILL_STRG_REQ (7) / FILL_VYG (8, 21 - 26): APP_NBR / APP_DT with their prompts
        BEGIN
            IF P_BL_STA_CD = 6 THEN
                P_APP_NBR_LABEL := 'التصريح';
                P_APP_DT_LABEL := 'التاريخ';
                SELECT tri.permit_nbr, tri.permit_dt INTO VSSL_BLS_POST_QUERY.P_APP_NBR, v_dt FROM transhp_items tri
                 WHERE tri.port_cd = v_mfst.port_cd AND tri.mfst_type = v_mfst.mfst_type AND tri.mfst_nbr = v_mfst.mfst_nbr
                   AND tri.mfst_dt = v_mfst.mfst_dt AND tri.bl_seq = VSSL_BLS_POST_QUERY.P_BL_SEQ AND ROWNUM < 2;
            ELSIF P_BL_STA_CD = 7 THEN
                P_APP_NBR_LABEL := ' التخزين';
                P_APP_DT_LABEL := 'تاريخه';
                SELECT bsr.strg_req_nbr, bsr.strg_req_dt INTO VSSL_BLS_POST_QUERY.P_APP_NBR, v_dt FROM ba_strg_req_items bsr
                 WHERE bsr.port_cd = v_mfst.port_cd AND bsr.mfst_type = v_mfst.mfst_type AND bsr.mfst_nbr = v_mfst.mfst_nbr
                   AND bsr.mfst_dt = v_mfst.mfst_dt AND bsr.bl_seq = VSSL_BLS_POST_QUERY.P_BL_SEQ AND ROWNUM < 2;
            ELSIF P_BL_STA_CD = 8 OR P_BL_STA_CD BETWEEN 21 AND 26 THEN
                P_APP_NBR_LABEL := 'الرحلة';
                P_APP_DT_LABEL := 'التاريخ';
                SELECT stm.vyg_nbr, stm.vyg_dt INTO VSSL_BLS_POST_QUERY.P_APP_NBR, v_dt FROM shpmts_trnfr_mfsts stm
                 WHERE EXISTS (SELECT 1 FROM shpmts_trnfr_items sti
                                WHERE stm.srce_port_cd = sti.srce_port_cd AND stm.vyg_mfst_nbr = sti.vyg_mfst_nbr
                                  AND stm.vyg_mfst_dt = sti.vyg_mfst_dt AND sti.srce_port_cd = v_mfst.port_cd
                                  AND sti.mfst_type = v_mfst.mfst_type AND sti.vssl_mfst_nbr = v_mfst.mfst_nbr
                                  AND sti.vssl_mfst_dt = v_mfst.mfst_dt AND sti.bl_seq = VSSL_BLS_POST_QUERY.P_BL_SEQ
                                  AND ROWNUM < 2);
            END IF;
            P_APP_DT := FORMS_APX.HIJRI_TEXT(v_dt);
        EXCEPTION
            WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
                P_APP_NBR := NULL;
                P_APP_DT := NULL;
        END;
        -- CGFK$QRY_VSSL_BLS_VB_SHAG_FK / VB_SDP_FK / VB_OBYR_FK / VB_FP_FK (a missing name stays empty; Forms showed
        -- 18-289 / 18-167 / 18-291 / 18-292 as a message and went on)
        P_AGNT_ARBC_NAME := agent_name(P_SHPG_AGNT_NBR);
        P_PORT_NAME := port_name(P_DLVRY_PORT_CD);
        IF P_BUYER_NBR IS NOT NULL THEN
            BEGIN
                SELECT ob.buyer_arbc_name, ob.buyer_eng_name INTO VSSL_BLS_POST_QUERY.P_BUYER_ARBC_NAME, VSSL_BLS_POST_QUERY.P_BUYER_ENG_NAME FROM oil_buyers ob
                 WHERE ob.port_cd = v_mfst.port_cd AND ob.buyer_nbr = VSSL_BLS_POST_QUERY.P_BUYER_NBR;
            EXCEPTION
                WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
                    NULL;
            END;
        END IF;
        P_CRTY_ARBC_NAME := country_name(P_CTRY_CD);
        P_PORT_ENG_NAME := foreign_port_name(P_CTRY_CD, P_FRGN_PORT_CD, '1');
    END VSSL_BLS_POST_QUERY;

    PROCEDURE VSSL_BLS_WHEN_CREATE_RECORD (P_PAGE_PK            IN     VARCHAR2,
                                           P_CURR_PORT_CD       IN     NUMBER,
                                           V_USR_TYPE           IN     NUMBER,
                                           APP_P_SHPG_AGNT_NBR  IN     NUMBER,
                                           P_SHPG_AGNT_NBR         OUT NUMBER,
                                           P_AGNT_ARBC_NAME        OUT VARCHAR2,
                                           P_BL_UNLD_DT            OUT VARCHAR2,
                                           P_DLVRY_PORT_CD         OUT NUMBER,
                                           P_PORT_NAME             OUT VARCHAR2,
                                           P_BL_SHPMT_GNRL_DESC    OUT VARCHAR2,
                                           P_VB_TYPE               OUT NUMBER,
                                           P_STRG_LOC_CD        IN OUT NUMBER,
                                           P_SHPMT_TYPE_CD      IN OUT NUMBER)
    IS
        v_mfst vssl_mfsts%ROWTYPE := manifest(P_PAGE_PK);
    BEGIN
        -- the agent of an agent user, else the agent when the manifest has one frame only
        P_SHPG_AGNT_NBR := CASE WHEN V_USR_TYPE = 3 THEN APP_P_SHPG_AGNT_NBR ELSE single_frame_agent(v_mfst) END;
        P_AGNT_ARBC_NAME := agent_name(P_SHPG_AGNT_NBR);
        P_BL_UNLD_DT := FORMS_APX.HIJRI_TEXT(v_mfst.unld_dt);
        P_DLVRY_PORT_CD := P_CURR_PORT_CD;
        IF v_mfst.mfst_type = 3 THEN
            P_BL_SHPMT_GNRL_DESC := c_msg_oil;
        END IF;
        P_VB_TYPE := CASE WHEN v_mfst.mfst_type <> 5 THEN v_mfst.mfst_type ELSE 1 END;   -- 1 = item default
        IF v_mfst.mfst_type = 4 THEN
            P_STRG_LOC_CD := 3;
            P_DLVRY_PORT_CD := v_mfst.port_cd;
        END IF;
        P_PORT_NAME := port_name(P_DLVRY_PORT_CD);
        -- WHEN-NEW-RECORD-INSTANCE: export manifest -> shipment type 9 (PRE-INSERT sets 9 for types 2 and 3)
        IF v_mfst.mfst_type = 2 THEN
            P_SHPMT_TYPE_CD := 9;
        END IF;
    END VSSL_BLS_WHEN_CREATE_RECORD;

    PROCEDURE VSSL_BLS_NEW_RECORD_INSTANCE (P_PAGE_PK             IN     VARCHAR2,
                                            P_BL_SEQ              IN     NUMBER,
                                            P_BL_STG_CD           IN     NUMBER,
                                            P_BL_STA_CD           IN OUT NUMBER,
                                            P_SHPG_AGNT_NBR       IN     NUMBER,
                                            P_SHPMT_TYPE_CD       IN     NUMBER,
                                            P_BL_TOT_ITEMS        IN     NUMBER,
                                            P_DCLTN_ISN           IN     NUMBER,
                                            P_STATS_DCLTN_ISN     IN     NUMBER,
                                            P_BL_RMRKS            IN     VARCHAR2,
                                            P_STRG_LOC_CD         IN     NUMBER,
                                            P_MOSAFANEH           IN     NUMBER,
                                            V_USR_TYPE            IN     NUMBER,
                                            APP_P_SHPG_AGNT_NBR   IN     NUMBER,
                                            P_PORT_TYPE           IN     NUMBER,
                                            P_JOB_ID              IN     NUMBER,
                                            P_INSERT_ALLOWED         OUT VARCHAR2,
                                            P_UPDATE_ALLOWED         OUT VARCHAR2,
                                            P_DELETE_ALLOWED         OUT VARCHAR2,
                                            P_AGENT_LOCKED           OUT VARCHAR2,
                                            P_SHPMT_TYPE_LOCKED      OUT VARCHAR2,
                                            P_PNLTY_STA_LOCKED       OUT VARCHAR2,
                                            P_DECOMP_VISIBLE         OUT VARCHAR2,
                                            P_RMRKS_LOCKED           OUT VARCHAR2,
                                            P_DCLTN_STA_VISIBLE      OUT VARCHAR2,
                                            P_XRAY_VISIBLE           OUT VARCHAR2,
                                            P_XRAY_LOCKED            OUT VARCHAR2,
                                            P_EDI_STA_CD             OUT NUMBER,
                                            P_DLVY_EDI_PENDING       OUT NUMBER,
                                            P_SRCE_SITE              OUT VARCHAR2,
                                            P_OLD_STRG_LOC_CD        OUT NUMBER)
    IS
        v_mfst  vssl_mfsts%ROWTYPE := manifest(P_PAGE_PK);
        v_bl    vssl_bls%ROWTYPE;
        f       t_flags;
        v_count NUMBER;
        v_open  BOOLEAN := P_BL_STG_CD IN (2, 3, 6) AND P_BL_STA_CD IN (0, 1, 21);
        v_insp  NUMBER;
        v_free  NUMBER;
    BEGIN
        set_flags(f, TRUE, TRUE, TRUE);
        P_DLVY_EDI_PENDING := 0;
        P_AGENT_LOCKED := 'N';
        IF P_BL_SEQ IS NOT NULL THEN
            v_bl := bl_row(v_mfst, P_BL_SEQ);
            P_SRCE_SITE := v_bl.srce_site;
            IF v_mfst.mfst_type = 1 THEN
                P_EDI_STA_CD := v_bl.edi_sta_cd;
                SELECT COUNT(1) INTO VSSL_BLS_NEW_RECORD_INSTANCE.P_DLVY_EDI_PENDING FROM dual
                 WHERE EXISTS (SELECT 1 FROM sea_dlvy_items sdi, sea_dlvy_orders sdo
                                WHERE sdi.mfst_port_cd = v_mfst.port_cd AND sdi.mfst_type = v_mfst.mfst_type
                                  AND sdi.mfst_nbr = v_mfst.mfst_nbr AND sdi.mfst_dt = v_mfst.mfst_dt
                                  AND sdi.bl_seq = VSSL_BLS_NEW_RECORD_INSTANCE.P_BL_SEQ
                                  AND sdo.port_cd = sdi.port_cd AND sdo.shpg_agnt_nbr = sdi.shpg_agnt_nbr
                                  AND sdo.do_nbr = sdi.do_nbr AND sdo.do_iss_dt = sdi.do_iss_dt AND sdo.edi_sta_cd = 4);
            END IF;
        END IF;
        P_OLD_STRG_LOC_CD := P_STRG_LOC_CD;                    -- :GLOBAL.BL_STRG_LOC_CD (POST-UPDATE)
        -- type 1: the shipment type is fixed once the BL has items
        v_count := 0;
        IF v_mfst.mfst_type = 1 AND P_BL_SEQ IS NOT NULL THEN
            SELECT COUNT(*) INTO v_count FROM vssl_bl_items vbi
             WHERE vbi.port_cd = v_mfst.port_cd AND vbi.mfst_type = v_mfst.mfst_type AND vbi.mfst_nbr = v_mfst.mfst_nbr
               AND vbi.mfst_dt = v_mfst.mfst_dt AND vbi.bl_seq = VSSL_BLS_NEW_RECORD_INSTANCE.P_BL_SEQ;
        END IF;
        P_SHPMT_TYPE_LOCKED := yn(v_count > 0);
        -- block operations by user type, stage and status
        IF V_USR_TYPE = 3 THEN                                 -- جهة خارية . وكيل شحن
            IF APP_P_SHPG_AGNT_NBR <> v_mfst.shpg_agnt_nbr THEN
                IF v_open THEN
                    P_AGENT_LOCKED := 'Y';
                    IF APP_P_SHPG_AGNT_NBR = P_SHPG_AGNT_NBR THEN
                        set_flags(f, TRUE, TRUE, P_BL_STG_CD <> 6);
                    ELSE
                        set_flags(f, TRUE, FALSE, FALSE);
                    END IF;
                ELSE
                    set_flags(f, TRUE, FALSE, FALSE);
                END IF;
            ELSIF NOT v_open THEN
                set_flags(f, TRUE, FALSE, FALSE);
            ELSE
                set_flags(f, TRUE, TRUE, P_BL_STG_CD <> 6);
            END IF;
            P_DCLTN_STA_VISIBLE := 'N';
        ELSE
            P_DCLTN_STA_VISIBLE := yn(P_JOB_ID = 1);
            IF P_BL_STG_CD = 5 OR P_BL_STA_CD NOT IN (0, 1, 21) THEN
                set_flags(f, TRUE, FALSE, FALSE);
            END IF;
        END IF;
        -- PNLTY_STA entrable only for an agent with excess / shortage BLs in its frame (not for port type 2)
        P_PNLTY_STA_LOCKED := yn(NOT (P_BL_STG_CD <> 5 AND exceed_bls(v_mfst, P_SHPG_AGNT_NBR) > 0
                                      AND NVL(P_PORT_TYPE, 0) <> 2));
        -- DECOMP_BLS (split) only for a type 1 BL in correction (stage 6) with several items and no declaration
        P_DECOMP_VISIBLE := yn(P_BL_STG_CD = 6 AND v_mfst.mfst_type = 1 AND P_BL_TOT_ITEMS > 1 AND P_DCLTN_ISN IS NULL
                               AND NVL(P_BL_RMRKS, ' ') <> c_split_remark);
        P_RMRKS_LOCKED := yn(NVL(P_BL_RMRKS, ' ') = c_split_remark);
        -- BL_STA_CD 33 of an agent user: the real status from the documents of the BL
        IF P_BL_STA_CD = 33 AND V_USR_TYPE = 3 THEN
            SELECT CASE
                       WHEN EXISTS (SELECT 1 FROM transhp_items t
                                     WHERE t.port_cd = v_mfst.port_cd AND t.mfst_type = v_mfst.mfst_type
                                       AND t.mfst_nbr = v_mfst.mfst_nbr AND t.mfst_dt = v_mfst.mfst_dt
                                       AND t.bl_seq = VSSL_BLS_NEW_RECORD_INSTANCE.P_BL_SEQ) THEN 6
                       WHEN EXISTS (SELECT 1 FROM shpmts_trnfr_items s
                                     WHERE s.srce_port_cd = v_mfst.port_cd AND s.mfst_type = v_mfst.mfst_type
                                       AND s.vssl_mfst_nbr = v_mfst.mfst_nbr AND s.vssl_mfst_dt = v_mfst.mfst_dt
                                       AND s.bl_seq = VSSL_BLS_NEW_RECORD_INSTANCE.P_BL_SEQ)
                            THEN CASE WHEN VSSL_BLS_NEW_RECORD_INSTANCE.P_PORT_TYPE = 2 THEN 21 ELSE 8 END
                       WHEN EXISTS (SELECT 1 FROM ba_strg_req_items b
                                     WHERE b.port_cd = v_mfst.port_cd AND b.mfst_type = v_mfst.mfst_type
                                       AND b.mfst_nbr = v_mfst.mfst_nbr AND b.mfst_dt = v_mfst.mfst_dt
                                       AND b.bl_seq = VSSL_BLS_NEW_RECORD_INSTANCE.P_BL_SEQ) THEN 7
                       WHEN EXISTS (SELECT 1 FROM trnst_shpmnts ts
                                     WHERE ts.sdp_port_cd = v_mfst.port_cd AND ts.vssl_mfst_type = v_mfst.mfst_type
                                       AND ts.vssl_mfst_nbr = v_mfst.mfst_nbr AND ts.vssl_mfst_dt = v_mfst.mfst_dt
                                       AND ts.vssl_bl_seq = VSSL_BLS_NEW_RECORD_INSTANCE.P_BL_SEQ) THEN 12
                       ELSE 1
                   END
              INTO VSSL_BLS_NEW_RECORD_INSTANCE.P_BL_STA_CD
              FROM dual;
        END IF;
        -- query only: EDI manifest of an agent user (18-1-15), BL waiting for EDI / delivery order EDI, declaration
        IF edi_query_only(v_mfst, V_USR_TYPE) THEN
            set_flags(f, FALSE, FALSE, FALSE);
        END IF;
        IF P_EDI_STA_CD = 4 OR P_DLVY_EDI_PENDING > 0 THEN
            set_flags(f, FALSE, FALSE, FALSE);
        END IF;
        IF P_DCLTN_ISN IS NOT NULL OR P_STATS_DCLTN_ISN IS NOT NULL THEN
            IF P_BL_STG_CD = 8 THEN
                set_flags(f, TRUE, TRUE, FALSE);
            ELSE
                set_flags(f, FALSE, FALSE, FALSE);
            END IF;
        END IF;
        -- DO_SET_2_COLS (SD-355 / CR-5258): X-ray transfer items of a transshipment-yard BL
        P_XRAY_VISIBLE := yn((P_MOSAFANEH = 1 OR v_mfst.mfst_type = 2) AND P_STRG_LOC_CD = 3);
        P_XRAY_LOCKED := 'N';
        IF P_XRAY_VISIBLE = 'Y' AND P_BL_SEQ IS NOT NULL THEN
            SELECT COUNT(1) INTO v_insp FROM vssl_bl_items b, vssl_cntnr_inspcts c
             WHERE b.port_cd = c.port_cd AND b.mfst_type = c.mfst_type AND b.mfst_nbr = c.mfst_nbr
               AND b.mfst_dt = c.mfst_dt AND b.cntnr_seq = c.cntnr_seq
               AND b.port_cd = v_mfst.port_cd AND b.mfst_type = v_mfst.mfst_type AND b.mfst_nbr = v_mfst.mfst_nbr
               AND b.mfst_dt = v_mfst.mfst_dt AND b.bl_seq = VSSL_BLS_NEW_RECORD_INSTANCE.P_BL_SEQ;
            SELECT COUNT(*) INTO v_free FROM vssl_cntnrs c
             WHERE c.port_cd = v_mfst.port_cd AND c.mfst_type = v_mfst.mfst_type AND c.mfst_nbr = v_mfst.mfst_nbr
               AND c.mfst_dt = v_mfst.mfst_dt AND c.inspct_reasons_cd IS NULL;
            P_XRAY_LOCKED := yn(v_insp > 0 AND v_free = 0);    -- لا توجد حاويات لم يتم تحويلها للأشعة
        END IF;
        -- PRE-INSERT / KEY-DELREC: port type 2 may not insert or delete
        IF NVL(P_PORT_TYPE, 0) = 2 THEN
            f.ins := FALSE;
            f.del := FALSE;
        END IF;
        P_INSERT_ALLOWED := yn(f.ins);
        P_UPDATE_ALLOWED := yn(f.upd);
        P_DELETE_ALLOWED := yn(f.del);
    END VSSL_BLS_NEW_RECORD_INSTANCE;

    FUNCTION VSSL_BLS_RECORD_VALIDATION (P_MFST_TYPE     IN NUMBER,
                                         P_SHPMT_TYPE_CD IN NUMBER,
                                         P_BL_CNTNRS_QTY IN NUMBER,
                                         P_BL_TOT_ITEMS  IN NUMBER,
                                         P_BL_UNLD_DT    IN VARCHAR2,
                                         P_DLVRY_PORT_CD IN NUMBER)
       RETURN VARCHAR2
    IS
        v_cntnrs NUMBER := NVL(P_BL_CNTNRS_QTY, 0);
        v_items  NUMBER := NVL(P_BL_TOT_ITEMS, 0);
    BEGIN
        IF P_MFST_TYPE = 1 THEN
            IF P_SHPMT_TYPE_CD IN (1, 5, 8) THEN
                IF v_cntnrs < 1 THEN
                    RETURN msg(820);
                ELSIF v_items < 1 THEN
                    RETURN msg(825);
                ELSIF P_SHPMT_TYPE_CD IN (1, 5) AND P_BL_TOT_ITEMS < P_BL_CNTNRS_QTY THEN
                    RETURN msg(830);
                ELSIF P_SHPMT_TYPE_CD = 8 AND P_BL_TOT_ITEMS <> P_BL_CNTNRS_QTY THEN
                    RETURN msg(850);
                END IF;
            ELSIF P_SHPMT_TYPE_CD IN (2, 3) AND v_cntnrs <> 1 THEN
                RETURN msg(835);
            ELSIF P_SHPMT_TYPE_CD IN (4, 6, 9) AND v_cntnrs <> 0 THEN
                RETURN msg(840);
            END IF;
        END IF;
        -- CGCC$CHK_CONS_ON_VF of DLVRY_PORT_CD (check constraint of VSSL_BLS)
        IF P_MFST_TYPE IN (1, 4) AND (P_BL_UNLD_DT IS NULL OR P_DLVRY_PORT_CD IS NULL) THEN
            RETURN c_msg_store_dlvry;
        END IF;
        RETURN NULL;
    END VSSL_BLS_RECORD_VALIDATION;

    -- =========================================================================
    -- BLOCK VSSL_BLS  -  items (navigation order)
    -- =========================================================================
    FUNCTION BL_SEQ_VALIDATION (P_PAGE_PK     IN VARCHAR2,
                                V_USR_TYPE    IN NUMBER,
                                P_SHPG_AGNT_NBR IN NUMBER)
       RETURN VARCHAR2
    IS
        v_mfst vssl_mfsts%ROWTYPE := manifest(P_PAGE_PK);
    BEGIN
        IF V_USR_TYPE = 3 AND P_SHPG_AGNT_NBR <> v_mfst.shpg_agnt_nbr
           AND agent_frame_has_room(v_mfst, P_SHPG_AGNT_NBR, FALSE) < 1 THEN
            RETURN msg(860);
        END IF;
        RETURN NULL;
    END BL_SEQ_VALIDATION;

    FUNCTION BL_NBR_VALIDATION (P_PAGE_PK IN VARCHAR2,
                                P_ROW_ID  IN VARCHAR2,
                                P_BL_NBR  IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_mfst  vssl_mfsts%ROWTYPE;
        v_count NUMBER;
    BEGIN
        IF P_BL_NBR IS NULL THEN
            RETURN c_msg_bl_nbr_required;                      -- MSGGETTEXT(78, '<p1> must be entered', 'الرقـم الأصلي')
        END IF;
        IF TRANSLATE(P_BL_NBR, 'x*+.,?؟:{}[]><~@#$%^&()_=', 'x') <> P_BL_NBR THEN
            RETURN invalid('الرقـم الأصلي');                  -- Forms: special characters -> FTF without a text
        END IF;
        -- CGUV$CHK_VB_BL_NBR_UK. SUGGESTION: for an existing record the Designer cursor compares every key column with
        -- "!=" and never finds a row, so Forms checks the uniqueness of a new BL only; kept so.
        IF P_ROW_ID IS NULL THEN
            v_mfst := manifest(P_PAGE_PK);
            SELECT COUNT(*) INTO v_count FROM vssl_bls vb
             WHERE vb.port_cd = v_mfst.port_cd AND vb.mfst_type = v_mfst.mfst_type AND vb.mfst_nbr = v_mfst.mfst_nbr
               AND vb.mfst_dt = v_mfst.mfst_dt AND vb.bl_nbr = BL_NBR_VALIDATION.P_BL_NBR;
            IF v_count > 0 THEN
                RETURN c_msg_bl_nbr_duplicate;
            END IF;
        END IF;
        RETURN NULL;
    END BL_NBR_VALIDATION;

    FUNCTION BLS_SHPG_AGNT_NBR_VALIDATION (P_PAGE_PK       IN VARCHAR2,
                                           P_ROW_ID        IN VARCHAR2,
                                           P_SHPG_AGNT_NBR IN NUMBER,
                                           P_CURR_PORT_CD  IN NUMBER)
       RETURN VARCHAR2
    IS
        v_mfst   vssl_mfsts%ROWTYPE;
        v_frame  mfst_frames%ROWTYPE;
        v_found  BOOLEAN;
        v_old    NUMBER;
        v_count  NUMBER;
        v_error  VARCHAR2(1000);
        v_edi    VARCHAR2(100);
    BEGIN
        IF P_SHPG_AGNT_NBR IS NULL THEN
            RETURN NULL;
        END IF;
        -- WHEN-VALIDATE-ITEM fires when the item changes: an unchanged agent of a stored BL is not checked again
        IF P_ROW_ID IS NOT NULL THEN
            SELECT vb.shpg_agnt_nbr INTO v_old FROM vssl_bls vb WHERE vb.ROWID = CHARTOROWID(BLS_SHPG_AGNT_NBR_VALIDATION.P_ROW_ID);
            IF v_old = P_SHPG_AGNT_NBR THEN
                RETURN NULL;
            END IF;
        END IF;
        IF sea_shpmt.chk_agnt_is_actv(P_SHPG_AGNT_NBR, v_error, v_edi) = 0 THEN
            RETURN v_error;
        END IF;
        v_mfst := manifest(P_PAGE_PK);
        IF v_mfst.port_cd = P_CURR_PORT_CD THEN
            v_frame := frame_row(v_mfst, P_SHPG_AGNT_NBR, v_found);
            IF NOT v_found THEN
                RETURN msg(985);
            END IF;
            IF v_frame.edi_sta_cd = 4 THEN
                RETURN msg(374);
            END IF;
            SELECT COUNT(vb.shpg_agnt_nbr) INTO v_count FROM vssl_bls vb
             WHERE vb.port_cd = v_mfst.port_cd AND vb.mfst_type = v_mfst.mfst_type AND vb.mfst_nbr = v_mfst.mfst_nbr
               AND vb.mfst_dt = v_mfst.mfst_dt AND vb.shpg_agnt_nbr = BLS_SHPG_AGNT_NBR_VALIDATION.P_SHPG_AGNT_NBR;
            IF NVL(v_frame.agnt_tot_bls, 0) + NVL(v_frame.excess_bls, 0) + NVL(v_frame.shortage_bls, 0) <= v_count THEN
                RETURN msg(870);
            END IF;
            IF frame_edi_activity(v_mfst, P_SHPG_AGNT_NBR) AND v_frame.edi_sta_cd = 3 THEN
                RETURN msg(373);
            END IF;
        END IF;
        IF agent_name(P_SHPG_AGNT_NBR) IS NULL THEN
            RETURN c_msg_bl_agent_unknown;                     -- CGFK$CHK_VSSL_BLS_VB_SHAG_FK
        END IF;
        RETURN NULL;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN NULL;
    END BLS_SHPG_AGNT_NBR_VALIDATION;

    PROCEDURE BLS_AGNT_WHEN_VALIDATE_ITEM (P_PAGE_PK          IN     VARCHAR2,
                                           P_SHPG_AGNT_NBR    IN     NUMBER,
                                           P_BL_STG_CD        IN     NUMBER,
                                           P_PORT_TYPE        IN     NUMBER,
                                           P_AGNT_ARBC_NAME      OUT VARCHAR2,
                                           P_PNLTY_STA_LOCKED    OUT VARCHAR2)
    IS
    BEGIN
        P_AGNT_ARBC_NAME := agent_name(P_SHPG_AGNT_NBR);
        P_PNLTY_STA_LOCKED := yn(NOT (NVL(P_BL_STG_CD, 0) <> 5 AND exceed_bls(manifest(P_PAGE_PK), P_SHPG_AGNT_NBR) > 0
                                      AND NVL(P_PORT_TYPE, 0) <> 2));
    END BLS_AGNT_WHEN_VALIDATE_ITEM;

    FUNCTION BLS_SHPMT_TYPE_CD_VALIDATION (P_PAGE_PK       IN VARCHAR2,
                                           P_SHPMT_TYPE_CD IN NUMBER,
                                           P_SHPG_AGNT_NBR IN NUMBER)
       RETURN VARCHAR2
    IS
        v_mfst   vssl_mfsts%ROWTYPE := manifest(P_PAGE_PK);
        v_cntnrs NUMBER;
    BEGIN
        IF v_mfst.mfst_type <> 1 THEN
            RETURN NULL;
        END IF;
        IF P_SHPMT_TYPE_CD IS NULL THEN
            RETURN invalid('نوع الارسالية');
        END IF;
        SELECT NVL(SUM(mf.agnt_tot_cntnrs), 0) INTO v_cntnrs FROM mfst_frames mf
         WHERE mf.port_cd = v_mfst.port_cd AND mf.mfst_type = v_mfst.mfst_type AND mf.mfst_nbr = v_mfst.mfst_nbr
           AND mf.mfst_dt = v_mfst.mfst_dt AND mf.shpg_agnt_nbr = BLS_SHPMT_TYPE_CD_VALIDATION.P_SHPG_AGNT_NBR;
        IF v_cntnrs = 0 AND P_SHPMT_TYPE_CD NOT IN (4, 6, 9) THEN
            RETURN msg(396);
        END IF;
        RETURN NULL;
    END BLS_SHPMT_TYPE_CD_VALIDATION;

    PROCEDURE SHPMT_TYPE_WHEN_VALIDATE_ITEM (P_MFST_TYPE          IN     NUMBER,
                                             P_SHPMT_TYPE_CD      IN     NUMBER,
                                             P_BL_CNTNRS_QTY      IN OUT NUMBER,
                                             P_CNTNRS_QTY_LOCKED     OUT VARCHAR2)
    IS
    BEGIN
        P_CNTNRS_QTY_LOCKED := 'N';
        IF P_MFST_TYPE <> 1 THEN
            RETURN;
        END IF;
        IF P_SHPMT_TYPE_CD IN (2, 3) THEN
            P_BL_CNTNRS_QTY := 1;                              -- Forms: 18-835 message + BL_CNTNRS_QTY := 1
            P_CNTNRS_QTY_LOCKED := 'Y';
        ELSIF P_SHPMT_TYPE_CD IN (4, 6, 9) THEN
            P_BL_CNTNRS_QTY := 0;                              -- -- APEX-DA: VSSL_BL_ITEMS.CNTNR_SEQ not entrable
            P_CNTNRS_QTY_LOCKED := 'Y';
        ELSIF P_SHPMT_TYPE_CD = 8 THEN
            P_CNTNRS_QTY_LOCKED := 'Y';                        -- items tab hidden for type 8 (dialog 212004 refused)
        END IF;
    END SHPMT_TYPE_WHEN_VALIDATE_ITEM;

    FUNCTION OWNER_NBR_VALIDATION (P_PAGE_PK   IN VARCHAR2,
                                   P_OWNER_NBR IN NUMBER)
       RETURN VARCHAR2
    IS
        v_mfst  vssl_mfsts%ROWTYPE;
        v_count NUMBER;
    BEGIN
        IF P_OWNER_NBR IS NULL THEN
            RETURN NULL;
        END IF;
        v_mfst := manifest(P_PAGE_PK);
        IF v_mfst.mfst_type = 3 THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(*) INTO v_count FROM bl_owners bo
         WHERE bo.port_cd = v_mfst.port_cd AND bo.mfst_type = v_mfst.mfst_type AND bo.mfst_nbr = v_mfst.mfst_nbr
           AND bo.mfst_dt = v_mfst.mfst_dt AND bo.owner_nbr = OWNER_NBR_VALIDATION.P_OWNER_NBR;
        RETURN CASE WHEN v_count <> 1 THEN c_msg_owner_unknown END;
    END OWNER_NBR_VALIDATION;

    PROCEDURE OWNER_NBR_WHEN_VALIDATE_ITEM (P_PAGE_PK   IN     VARCHAR2,
                                            P_OWNER_NBR IN     NUMBER,
                                            P_OWNR_NM      OUT VARCHAR2,
                                            P_IMPR_NBR     OUT NUMBER)
    IS
        v_mfst vssl_mfsts%ROWTYPE := manifest(P_PAGE_PK);
    BEGIN
        SELECT bo.owner_name, bo.impr_nbr INTO OWNER_NBR_WHEN_VALIDATE_ITEM.P_OWNR_NM, OWNER_NBR_WHEN_VALIDATE_ITEM.P_IMPR_NBR FROM bl_owners bo
         WHERE bo.port_cd = v_mfst.port_cd AND bo.mfst_type = v_mfst.mfst_type AND bo.mfst_nbr = v_mfst.mfst_nbr
           AND bo.mfst_dt = v_mfst.mfst_dt AND bo.owner_nbr = OWNER_NBR_WHEN_VALIDATE_ITEM.P_OWNER_NBR;
    EXCEPTION
        WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
            NULL;
    END OWNER_NBR_WHEN_VALIDATE_ITEM;

    PROCEDURE OWNR_NM_WHEN_VALIDATE_ITEM (P_PAGE_PK   IN     VARCHAR2,
                                          P_OWNR_NM   IN     VARCHAR2,
                                          P_OWNER_NBR IN OUT NUMBER)
    IS
        v_mfst vssl_mfsts%ROWTYPE;
        v_std  VARCHAR2(200);
    BEGIN
        IF P_OWNER_NBR IS NOT NULL OR P_OWNR_NM IS NULL THEN
            RETURN;
        END IF;
        v_mfst := manifest(P_PAGE_PK);
        v_std := str_db.strformat(P_OWNR_NM, 0);
        -- one owner with the same standard name: its number (Forms also shows 18-855 as information)
        SELECT bo.owner_nbr INTO OWNR_NM_WHEN_VALIDATE_ITEM.P_OWNER_NBR FROM bl_owners bo
         WHERE bo.port_cd = v_mfst.port_cd AND bo.mfst_type = v_mfst.mfst_type AND bo.mfst_nbr = v_mfst.mfst_nbr
           AND bo.mfst_dt = v_mfst.mfst_dt AND bo.owner_std_name = v_std;
    EXCEPTION
        WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
            NULL;                                              -- a new owner is added by PRE-INSERT
    END OWNR_NM_WHEN_VALIDATE_ITEM;

    FUNCTION BLS_IMPR_NBR_VALIDATION (P_PAGE_PK  IN VARCHAR2,
                                      P_IMPR_NBR IN NUMBER)
       RETURN VARCHAR2
    IS
        v_mfst  vssl_mfsts%ROWTYPE;
        v_count NUMBER;
    BEGIN
        IF P_IMPR_NBR IS NULL THEN
            RETURN NULL;
        END IF;
        v_mfst := manifest(P_PAGE_PK);
        IF v_mfst.mfst_type = 3 THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(*) INTO v_count FROM importers imp
         WHERE imp.port_cd = v_mfst.port_cd AND imp.impr_nbr = BLS_IMPR_NBR_VALIDATION.P_IMPR_NBR;
        RETURN CASE WHEN v_count <> 1 THEN msg(220) END;
    END BLS_IMPR_NBR_VALIDATION;

    PROCEDURE IMPR_NBR_WHEN_VALIDATE_ITEM (P_PAGE_PK  IN     VARCHAR2,
                                           P_IMPR_NBR IN     NUMBER,
                                           P_OWNR_NM  IN OUT VARCHAR2)
    IS
        v_mfst vssl_mfsts%ROWTYPE := manifest(P_PAGE_PK);
    BEGIN
        IF v_mfst.mfst_type <> 3 AND P_IMPR_NBR IS NOT NULL THEN
            SELECT SUBSTR(imp.arbc_impr_name, 1, 59) INTO IMPR_NBR_WHEN_VALIDATE_ITEM.P_OWNR_NM FROM importers imp
             WHERE imp.port_cd = v_mfst.port_cd AND imp.impr_nbr = IMPR_NBR_WHEN_VALIDATE_ITEM.P_IMPR_NBR;
        END IF;
    EXCEPTION
        WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
            NULL;
    END IMPR_NBR_WHEN_VALIDATE_ITEM;

    FUNCTION FRGN_PORT_CD_VALIDATION (P_CTRY_CD      IN NUMBER,
                                      P_FRGN_PORT_CD IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        IF P_FRGN_PORT_CD IS NOT NULL AND foreign_port_name(P_CTRY_CD, P_FRGN_PORT_CD) IS NULL THEN
            RETURN c_msg_frgn_port_unknown;
        END IF;
        RETURN NULL;
    END FRGN_PORT_CD_VALIDATION;

    PROCEDURE FRGN_PORT_WHEN_VALIDATE_ITEM (P_CTRY_CD       IN     NUMBER,
                                            P_FRGN_PORT_CD  IN     VARCHAR2,
                                            P_PORT_ENG_NAME    OUT VARCHAR2)
    IS
    BEGIN
        P_PORT_ENG_NAME := foreign_port_name(P_CTRY_CD, P_FRGN_PORT_CD);
    END FRGN_PORT_WHEN_VALIDATE_ITEM;

    FUNCTION BL_TOT_KG_WGT_VALIDATION (P_PAGE_PK       IN VARCHAR2,
                                       P_BL_SEQ        IN NUMBER,
                                       P_BL_TOT_KG_WGT IN NUMBER)
       RETURN VARCHAR2
    IS
        v_mfst vssl_mfsts%ROWTYPE := manifest(P_PAGE_PK);
        v_wt   NUMBER;
    BEGIN
        IF v_mfst.mfst_type = 3 THEN
            RETURN NULL;
        END IF;
        IF NVL(P_BL_TOT_KG_WGT, 0) <= 0 THEN
            RETURN msg(875);
        END IF;
        SELECT NVL(SUM(vbi.actl_wgt), 0) INTO v_wt FROM vssl_bl_items vbi
         WHERE vbi.port_cd = v_mfst.port_cd AND vbi.mfst_type = v_mfst.mfst_type AND vbi.mfst_nbr = v_mfst.mfst_nbr
           AND vbi.mfst_dt = v_mfst.mfst_dt AND vbi.bl_seq = BL_TOT_KG_WGT_VALIDATION.P_BL_SEQ;
        RETURN CASE WHEN P_BL_TOT_KG_WGT < v_wt THEN msg(880) END;
    END BL_TOT_KG_WGT_VALIDATION;

    FUNCTION BL_TOT_ITEMS_VALIDATION (P_PAGE_PK      IN VARCHAR2,
                                      P_BL_SEQ       IN NUMBER,
                                      P_BL_TOT_ITEMS IN NUMBER)
       RETURN VARCHAR2
    IS
        v_mfst  vssl_mfsts%ROWTYPE := manifest(P_PAGE_PK);
        v_items NUMBER;
    BEGIN
        IF v_mfst.mfst_type = 3 THEN
            RETURN NULL;
        END IF;
        IF P_BL_TOT_ITEMS IS NULL OR P_BL_TOT_ITEMS <= 0 THEN
            RETURN msg(890);
        END IF;
        SELECT COUNT(*) INTO v_items FROM vssl_bl_items vbi
         WHERE vbi.port_cd = v_mfst.port_cd AND vbi.mfst_type = v_mfst.mfst_type AND vbi.mfst_nbr = v_mfst.mfst_nbr
           AND vbi.mfst_dt = v_mfst.mfst_dt AND vbi.bl_seq = BL_TOT_ITEMS_VALIDATION.P_BL_SEQ;
        RETURN CASE WHEN P_BL_TOT_ITEMS < v_items THEN msg(287) END;
    END BL_TOT_ITEMS_VALIDATION;

    PROCEDURE BL_TOT_ITEMS_VALIDATE_ITEM (P_MFST_TYPE     IN     NUMBER,
                                          P_SHPMT_TYPE_CD IN     NUMBER,
                                          P_BL_TOT_ITEMS  IN     NUMBER,
                                          P_BL_TOT_KG_WGT IN     NUMBER,
                                          P_BL_RMRKS      IN OUT VARCHAR2,
                                          P_BL_CNTNRS_QTY IN OUT NUMBER)
    IS
        v_item_wt NUMBER;
    BEGIN
        IF P_MFST_TYPE = 3 THEN
            RETURN;
        END IF;
        IF P_SHPMT_TYPE_CD = 1 AND P_BL_TOT_ITEMS > 2 THEN
            v_item_wt := P_BL_TOT_KG_WGT / P_BL_TOT_ITEMS;
            IF FLOOR(v_item_wt) < v_item_wt THEN
                P_BL_RMRKS := c_msg_suggested_wt || ' = ' || FLOOR(v_item_wt) || c_msg_last_item
                              || (P_BL_TOT_KG_WGT - FLOOR(v_item_wt) * (P_BL_TOT_ITEMS - 1));
            ELSE
                P_BL_RMRKS := c_msg_suggested_wt || ' = ' || FLOOR(v_item_wt);
            END IF;
        ELSIF P_SHPMT_TYPE_CD = 8 THEN
            P_BL_CNTNRS_QTY := P_BL_TOT_ITEMS;
        END IF;
    END BL_TOT_ITEMS_VALIDATE_ITEM;

    FUNCTION BL_CNTNRS_QTY_VALIDATION (P_PAGE_PK       IN VARCHAR2,
                                       P_BL_SEQ        IN NUMBER,
                                       P_BL_CNTNRS_QTY IN NUMBER)
       RETURN VARCHAR2
    IS
        v_mfst   vssl_mfsts%ROWTYPE := manifest(P_PAGE_PK);
        v_cntnrs NUMBER;
    BEGIN
        IF v_mfst.mfst_type = 3 THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(DISTINCT vbi.cntnr_seq) INTO v_cntnrs FROM vssl_bl_items vbi
         WHERE vbi.port_cd = v_mfst.port_cd AND vbi.mfst_type = v_mfst.mfst_type AND vbi.mfst_nbr = v_mfst.mfst_nbr
           AND vbi.mfst_dt = v_mfst.mfst_dt AND vbi.bl_seq = BL_CNTNRS_QTY_VALIDATION.P_BL_SEQ
           AND vbi.cntnr_seq IS NOT NULL;
        -- -- APEX-DA: CG$M_TAB_1_PAGE_2 shown when BL_CNTNRS_QTY >= 1 (page 2120 shows the containers by the frames)
        RETURN CASE WHEN NVL(P_BL_CNTNRS_QTY, 0) < v_cntnrs THEN msg(288) END;
    END BL_CNTNRS_QTY_VALIDATION;

    FUNCTION BL_UNLD_DT_VALIDATION (P_PAGE_PK    IN VARCHAR2,
                                    P_BL_UNLD_DT IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_mfst vssl_mfsts%ROWTYPE;
        v_dt   DATE;
        v_days NUMBER := mfst_dt_chk_days;
    BEGIN
        IF P_BL_UNLD_DT IS NULL THEN
            RETURN NULL;
        END IF;
        IF FORMS_APX.HIJRI_DATE_ERROR(P_BL_UNLD_DT) IS NOT NULL THEN
            RETURN FORMS_APX.HIJRI_DATE_ERROR(P_BL_UNLD_DT);   -- HIJDATE.VALID_HIJ_DATE
        END IF;
        v_mfst := manifest(P_PAGE_PK);
        v_dt := hdate(P_BL_UNLD_DT);
        IF v_mfst.unld_dt > v_dt THEN
            RETURN msg(284);
        END IF;
        -- (SUP_CHNG_BL_UNLD_DT skips the days check - phase 2)
        IF v_days > 0 AND ABS(hijdate_db.hij_date_diff_in_days(v_dt, v_mfst.unld_dt)) > v_days THEN
            RETURN c_msg_unld_days || v_days || ' يوم';
        END IF;
        RETURN NULL;
    END BL_UNLD_DT_VALIDATION;

    FUNCTION BLS_STRG_LOC_CD_VALIDATION (P_PAGE_PK     IN VARCHAR2,
                                         P_STRG_LOC_CD IN NUMBER)
       RETURN VARCHAR2
    IS
    BEGIN
        IF P_STRG_LOC_CD = 4 AND manifest(P_PAGE_PK).trnfr_srce_port_cd IS NOT NULL THEN
            RETURN msg(286);
        END IF;
        RETURN NULL;
    END BLS_STRG_LOC_CD_VALIDATION;

    FUNCTION BLS_CTRY_CD_VALIDATION (P_CTRY_CD IN NUMBER)
       RETURN VARCHAR2
    IS
    BEGIN
        -- ALLOW_SHPNG_FROM_SA (SC_PORT_SETTING 18, default N): a BL is not shipped from Saudi Arabia (100)
        IF NVL(port_setting('ALLOW_SHPNG_FROM_SA'), 'N') = 'N' AND P_CTRY_CD IS NOT NULL
           AND (P_CTRY_CD = 100 OR country_name(P_CTRY_CD, TRUE) IS NULL) THEN
            RETURN invalid('بــــلد الشـحن');
        END IF;
        RETURN NULL;
    END BLS_CTRY_CD_VALIDATION;

    PROCEDURE BLS_CTRY_WHEN_VALIDATE_ITEM (P_CTRY_CD        IN     NUMBER,
                                           P_CRTY_ARBC_NAME    OUT VARCHAR2,
                                           P_FRGN_PORT_CD      OUT VARCHAR2,
                                           P_PORT_ENG_NAME     OUT VARCHAR2)
    IS
    BEGIN
        P_CRTY_ARBC_NAME := country_name(P_CTRY_CD, TRUE);
        P_FRGN_PORT_CD := NULL;
        P_PORT_ENG_NAME := NULL;
    END BLS_CTRY_WHEN_VALIDATE_ITEM;

    FUNCTION DLVRY_PORT_CD_VALIDATION (P_DLVRY_PORT_CD IN NUMBER)
       RETURN VARCHAR2
    IS
        v_count NUMBER;
    BEGIN
        IF P_DLVRY_PORT_CD IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(*) INTO v_count FROM sd_ports sdp
         WHERE sdp.port_cd = DLVRY_PORT_CD_VALIDATION.P_DLVRY_PORT_CD AND sdp.port_status = 1;
        RETURN CASE WHEN v_count = 0 THEN c_msg_dlvry_port_unk END;
    END DLVRY_PORT_CD_VALIDATION;

    PROCEDURE DLVRY_PORT_WHEN_VALIDATE_ITEM (P_DLVRY_PORT_CD IN     NUMBER,
                                             P_PORT_NAME        OUT VARCHAR2)
    IS
    BEGIN
        P_PORT_NAME := port_name(P_DLVRY_PORT_CD);
    END DLVRY_PORT_WHEN_VALIDATE_ITEM;

    FUNCTION PORT_CNTRCTR_CD_VALIDATION (P_PORT_CNTRCTR_CD IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        IF P_PORT_CNTRCTR_CD IS NULL OR contractor_name(P_PORT_CNTRCTR_CD) IS NULL THEN
            RETURN msg(406);                                   -- يجب إدخال رمز متعهد التفريغ
        END IF;
        RETURN NULL;
    END PORT_CNTRCTR_CD_VALIDATION;

    PROCEDURE CNTRCTR_WHEN_VALIDATE_ITEM (P_PORT_CNTRCTR_CD       IN     VARCHAR2,
                                          P_PC_PORT_CNTRCTR_ANAME    OUT VARCHAR2)
    IS
    BEGIN
        P_PC_PORT_CNTRCTR_ANAME := contractor_name(P_PORT_CNTRCTR_CD);
    END CNTRCTR_WHEN_VALIDATE_ITEM;

    FUNCTION BUYER_NBR_VALIDATION (P_PAGE_PK   IN VARCHAR2,
                                   P_BUYER_NBR IN NUMBER)
       RETURN VARCHAR2
    IS
        v_mfst  vssl_mfsts%ROWTYPE := manifest(P_PAGE_PK);
        v_count NUMBER;
    BEGIN
        IF v_mfst.mfst_type <> 3 THEN
            RETURN NULL;
        END IF;
        IF P_BUYER_NBR IS NULL THEN
            RETURN invalid('المشتري');
        END IF;
        SELECT COUNT(*) INTO v_count FROM oil_buyers ob
         WHERE ob.port_cd = v_mfst.port_cd AND ob.buyer_nbr = BUYER_NBR_VALIDATION.P_BUYER_NBR AND ob.rec_sta = 1;
        RETURN CASE WHEN v_count <> 1 THEN c_msg_buyer_unknown END;
    END BUYER_NBR_VALIDATION;

    PROCEDURE BUYER_NBR_WHEN_VALIDATE_ITEM (P_PAGE_PK         IN     VARCHAR2,
                                            P_BUYER_NBR       IN     NUMBER,
                                            P_BUYER_ARBC_NAME    OUT VARCHAR2,
                                            P_BUYER_ENG_NAME     OUT VARCHAR2)
    IS
        v_mfst vssl_mfsts%ROWTYPE := manifest(P_PAGE_PK);
    BEGIN
        SELECT ob.buyer_arbc_name, ob.buyer_eng_name INTO BUYER_NBR_WHEN_VALIDATE_ITEM.P_BUYER_ARBC_NAME, BUYER_NBR_WHEN_VALIDATE_ITEM.P_BUYER_ENG_NAME FROM oil_buyers ob
         WHERE ob.port_cd = v_mfst.port_cd AND ob.buyer_nbr = BUYER_NBR_WHEN_VALIDATE_ITEM.P_BUYER_NBR AND ob.rec_sta = 1;
    EXCEPTION
        WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
            NULL;
    END BUYER_NBR_WHEN_VALIDATE_ITEM;

    FUNCTION TONS_QTY_VALIDATION (P_MFST_TYPE IN NUMBER,
                                  P_TONS_QTY  IN NUMBER)
       RETURN VARCHAR2
    IS
    BEGIN
        IF P_MFST_TYPE = 3 AND (P_TONS_QTY IS NULL OR P_TONS_QTY <= 0) THEN
            RETURN invalid('الكمية بالطـــن');
        END IF;
        RETURN NULL;
    END TONS_QTY_VALIDATION;

    -- =========================================================================
    -- BLOCK VSSL_BLS  -  DML
    -- =========================================================================
    PROCEDURE VSSL_BLS_PRE_INSERT (P_PAGE_PK          IN     VARCHAR2,
                                   P_SHPG_AGNT_NBR    IN     NUMBER,
                                   P_PNLTY_STA        IN     NUMBER,
                                   P_PORT_CNTRCTR_CD  IN     VARCHAR2,
                                   P_OWNR_NM          IN     VARCHAR2,
                                   P_IMPR_NBR         IN     NUMBER,
                                   P_STRG_LOC_CD      IN     NUMBER,
                                   P_BL_NBR           IN     VARCHAR2,
                                   P_BL_SEQ           IN OUT NUMBER,
                                   P_OWNER_NBR        IN OUT NUMBER,
                                   P_DEST_PORT_CD     IN OUT VARCHAR2,
                                   P_FRGN_PORT_TYPE_CD   OUT VARCHAR2,
                                   P_SHPMT_TYPE_CD    IN OUT NUMBER,
                                   P_BL_STA_CD        IN OUT NUMBER,
                                   P_MESSAGE             OUT VARCHAR2,
                                   P_PORT_TYPE        IN     NUMBER,
                                   P_CURR_PORT_CD     IN     NUMBER,
                                   SSO_APP_USER       IN     VARCHAR2,
                                   P_GLOBAL_V_WS_ID   IN     VARCHAR2)
    IS
        v_mfst  vssl_mfsts%ROWTYPE := manifest(P_PAGE_PK);
        v_frame mfst_frames%ROWTYPE;
        v_count NUMBER;
        v_ret   NUMBER;
    BEGIN
        IF P_PORT_TYPE = 2 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE('ليس لديك صلاحية الادخال ');   -- ON-ERROR FRM-40508 text
        END IF;
        IF v_mfst.port_cd <> P_CURR_PORT_CD THEN
            P_DEST_PORT_CD := TO_CHAR(P_CURR_PORT_CD);
        END IF;
        -- the BLs of the agent by kind may not pass the counts of its frame
        v_frame := bl_frame(v_mfst, P_SHPG_AGNT_NBR);
        SELECT COUNT(*) INTO v_count FROM vssl_bls vb
         WHERE vb.port_cd = v_mfst.port_cd AND vb.mfst_type = v_mfst.mfst_type AND vb.mfst_nbr = v_mfst.mfst_nbr
           AND vb.mfst_dt = v_mfst.mfst_dt AND vb.shpg_agnt_nbr = VSSL_BLS_PRE_INSERT.P_SHPG_AGNT_NBR
           AND ((VSSL_BLS_PRE_INSERT.P_PNLTY_STA IN (2, 3) AND vb.pnlty_sta IN (2, 3))
                OR vb.pnlty_sta = VSSL_BLS_PRE_INSERT.P_PNLTY_STA);
        IF P_PNLTY_STA = 0 AND v_count >= v_frame.agnt_tot_bls THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_normal_bls);
        ELSIF P_PNLTY_STA = 1 AND v_count >= v_frame.excess_bls THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_excess_bls);
        ELSIF P_PNLTY_STA IN (2, 3) AND v_count >= v_frame.shortage_bls THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_shortage_bls);
        END IF;
        IF P_PORT_CNTRCTR_CD IS NULL THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 406);
        END IF;
        P_FRGN_PORT_TYPE_CD := '1';
        IF P_OWNER_NBR IS NULL AND v_mfst.mfst_type <> 3 THEN
            new_bl_owner(v_mfst, P_OWNR_NM, P_IMPR_NBR, P_OWNER_NBR);
        END IF;
        IF P_BL_SEQ IS NULL THEN
            SELECT NVL(MAX(vb.bl_seq) + 1, 1) INTO VSSL_BLS_PRE_INSERT.P_BL_SEQ FROM vssl_bls vb
             WHERE vb.port_cd = v_mfst.port_cd AND vb.mfst_type = v_mfst.mfst_type
               AND vb.mfst_nbr = v_mfst.mfst_nbr AND vb.mfst_dt = v_mfst.mfst_dt;
        END IF;
        IF v_mfst.mfst_type IN (2, 3) THEN
            P_SHPMT_TYPE_CD := 9;
        END IF;
        -- PNLTY_STA.WHEN-VALIDATE-ITEM (fires when the user picks a value; the default 0 keeps BL_STA_CD 1)
        P_BL_STA_CD := CASE WHEN P_PNLTY_STA = 2 THEN 11 ELSE 1 END;
        -- WAKEEL CR_7481: governance (HAWKMA) of the BL
        IF customs_setting('HAWKMA_BLS', 21) = 1 AND P_STRG_LOC_CD IN (1, 2, 3, 5) THEN
            v_ret := hawkma.add_hawkma_bls_cntnrs(v_mfst.port_cd, 1, v_mfst.mfst_nbr, v_mfst.mfst_type, v_mfst.mfst_dt,
                                                  NULL, NULL, P_BL_SEQ, P_BL_NBR);
            IF v_ret = 1 THEN
                P_MESSAGE := c_msg_hawkma_1 || ')' || P_BL_SEQ || '(' || c_msg_hawkma_2;   -- INFORMATION
            END IF;
        END IF;
        add_activity(c_subject_bl, 1, manifest_key(v_mfst) || '!' || P_BL_SEQ, P_CURR_PORT_CD, SSO_APP_USER,
                     P_GLOBAL_V_WS_ID);
        enable_mafame(v_mfst);
    END VSSL_BLS_PRE_INSERT;

    PROCEDURE VSSL_BLS_PRE_UPDATE (P_PAGE_PK          IN     VARCHAR2,
                                   P_ROW_ID           IN     VARCHAR2,
                                   P_BL_SEQ           IN     NUMBER,
                                   P_SHPG_AGNT_NBR    IN     NUMBER,
                                   P_PNLTY_STA        IN     NUMBER,
                                   P_PORT_CNTRCTR_CD  IN     VARCHAR2,
                                   P_OWNR_NM          IN     VARCHAR2,
                                   P_IMPR_NBR         IN     NUMBER,
                                   P_OWNER_NBR        IN OUT NUMBER,
                                   P_BL_STA_CD        IN OUT NUMBER,
                                   P_MESSAGE             OUT VARCHAR2,
                                   P_CURR_PORT_CD     IN     NUMBER,
                                   SSO_APP_USER       IN     VARCHAR2,
                                   P_GLOBAL_V_WS_ID   IN     VARCHAR2)
    IS
        v_mfst  vssl_mfsts%ROWTYPE := manifest(P_PAGE_PK);
        v_frame mfst_frames%ROWTYPE;
        v_old   NUMBER;
    BEGIN
        IF P_PORT_CNTRCTR_CD IS NULL THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 406);
        END IF;
        enable_mafame(v_mfst);
        -- GET_ITEM_PROPERTY('VSSL_BLS.PNLTY_STA', DATABASE_VALUE)
        SELECT vb.pnlty_sta INTO v_old FROM vssl_bls vb WHERE vb.ROWID = CHARTOROWID(VSSL_BLS_PRE_UPDATE.P_ROW_ID);
        IF v_old IN (1, 2, 3) AND P_PNLTY_STA = 0 THEN
            sea_shpmt.disable_mafame;
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_pnlty_to_normal);
        END IF;
        IF v_old = 0 AND P_PNLTY_STA IN (1, 2, 3) THEN
            v_frame := bl_frame(v_mfst, P_SHPG_AGNT_NBR);
            P_MESSAGE := CASE WHEN P_PNLTY_STA = 1 THEN c_msg_frame_excess ELSE c_msg_frame_shortage END;
            UPDATE mfst_frames mf
               SET mf.agnt_tot_bls = v_frame.agnt_tot_bls - 1,
                   mf.excess_bls   = v_frame.excess_bls + CASE WHEN VSSL_BLS_PRE_UPDATE.P_PNLTY_STA = 1 THEN 1 ELSE 0 END,
                   mf.shortage_bls = v_frame.shortage_bls + CASE WHEN VSSL_BLS_PRE_UPDATE.P_PNLTY_STA = 1 THEN 0 ELSE 1 END
             WHERE mf.port_cd = v_mfst.port_cd AND mf.mfst_type = v_mfst.mfst_type AND mf.mfst_nbr = v_mfst.mfst_nbr
               AND mf.mfst_dt = v_mfst.mfst_dt AND mf.shpg_agnt_nbr = VSSL_BLS_PRE_UPDATE.P_SHPG_AGNT_NBR;
        END IF;
        IF NVL(v_old, -1) <> NVL(P_PNLTY_STA, -1) THEN         -- PNLTY_STA.WHEN-VALIDATE-ITEM of a changed value
            P_BL_STA_CD := CASE WHEN P_PNLTY_STA = 2 THEN 11 ELSE 1 END;
        END IF;
        IF P_OWNER_NBR IS NULL AND v_mfst.mfst_type <> 3 THEN   -- (and CHOSEN_FUN IS NULL: functions = phase 2)
            new_bl_owner(v_mfst, P_OWNR_NM, P_IMPR_NBR, P_OWNER_NBR);
        END IF;
        -- :GLOBAL.BL_UNLD_DT = 1 (18-4-6), :GLOBAL.BL_CRRCT = 1 (18-4-5) and the CHOSEN_FUN branches belong to the
        -- functions of phase 2; a plain update logs 18-4-2
        add_activity(c_subject_bl, 2, manifest_key(v_mfst) || '!' || P_BL_SEQ, P_CURR_PORT_CD, SSO_APP_USER,
                     P_GLOBAL_V_WS_ID);
    END VSSL_BLS_PRE_UPDATE;

    PROCEDURE VSSL_BLS_POST_UPDATE (P_PAGE_PK         IN VARCHAR2,
                                    P_BL_SEQ          IN NUMBER,
                                    P_STRG_LOC_CD     IN NUMBER,
                                    P_SHPMT_TYPE_CD   IN NUMBER,
                                    P_OLD_STRG_LOC_CD IN NUMBER)
    IS
        v_mfst vssl_mfsts%ROWTYPE := manifest(P_PAGE_PK);
    BEGIN
        IF P_OLD_STRG_LOC_CD <> P_STRG_LOC_CD AND P_STRG_LOC_CD NOT IN (2, 4) THEN
            UPDATE vssl_bl_items vbi SET vbi.strg_loc_cd = VSSL_BLS_POST_UPDATE.P_STRG_LOC_CD
             WHERE vbi.port_cd = v_mfst.port_cd AND vbi.mfst_type = v_mfst.mfst_type AND vbi.mfst_nbr = v_mfst.mfst_nbr
               AND vbi.mfst_dt = v_mfst.mfst_dt AND vbi.bl_seq = VSSL_BLS_POST_UPDATE.P_BL_SEQ;
            IF P_SHPMT_TYPE_CD NOT IN (2, 3, 5) THEN
                UPDATE vssl_cntnrs vc SET vc.strg_loc_cd = VSSL_BLS_POST_UPDATE.P_STRG_LOC_CD
                 WHERE vc.port_cd = v_mfst.port_cd AND vc.mfst_type = v_mfst.mfst_type AND vc.mfst_nbr = v_mfst.mfst_nbr
                   AND vc.mfst_dt = v_mfst.mfst_dt
                   AND vc.cntnr_seq IN (SELECT vbi.cntnr_seq FROM vssl_bl_items vbi
                                         WHERE vbi.port_cd = v_mfst.port_cd AND vbi.mfst_type = v_mfst.mfst_type
                                           AND vbi.mfst_nbr = v_mfst.mfst_nbr AND vbi.mfst_dt = v_mfst.mfst_dt
                                           AND vbi.bl_seq = VSSL_BLS_POST_UPDATE.P_BL_SEQ);
            END IF;
        END IF;
        BEGIN
            IF db_journal.is_journaling_on THEN
                db_journal.journaling_off;
            END IF;
        EXCEPTION
            WHEN OTHERS THEN
                NULL;
        END;
        sea_shpmt.disable_mafame;
    END VSSL_BLS_POST_UPDATE;

    PROCEDURE VSSL_BLS_PRE_DELETE (P_PAGE_PK        IN VARCHAR2,
                                   P_BL_SEQ         IN NUMBER,
                                   P_SHPG_AGNT_NBR  IN NUMBER,
                                   P_PORT_TYPE      IN NUMBER,
                                   P_CURR_PORT_CD   IN NUMBER,
                                   SSO_APP_USER     IN VARCHAR2,
                                   P_GLOBAL_V_WS_ID IN VARCHAR2)
    IS
        v_mfst  vssl_mfsts%ROWTYPE := manifest(P_PAGE_PK);
        v_frame mfst_frames%ROWTYPE;
        v_found BOOLEAN;
        v_list  VARCHAR2(4000);
        v_count NUMBER;
    BEGIN
        IF P_PORT_TYPE = 2 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE('ليس لديك صلاحية الحذف');      -- ON-ERROR FRM-40510 text
        END IF;
        v_frame := frame_row(v_mfst, P_SHPG_AGNT_NBR, v_found);
        IF v_frame.edi_sta_cd = 4 THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 376);
        END IF;
        add_activity(c_subject_bl, 3, manifest_key(v_mfst) || '!' || P_BL_SEQ, P_CURR_PORT_CD, SSO_APP_USER,
                     P_GLOBAL_V_WS_ID);
        enable_mafame(v_mfst);
        -- alaa fawzy 04/05/1431: CHECK_PENALITIES_VSS_BILLS - a BL with penalties cannot be deleted
        FOR r IN (SELECT pn.penalty_nbr, pn.penalty_date FROM penalties pn, penalty_dtls pd
                   WHERE pn.port_cd = pd.port_cd AND pn.penalty_nbr = pd.penalty_nbr AND pn.penalty_date = pd.penalty_date
                     AND pd.sea_mfst_port_cd = v_mfst.port_cd AND pd.sea_mfst_type = v_mfst.mfst_type
                     AND pd.sea_mfst_nbr = v_mfst.mfst_nbr AND pd.sea_mfst_dt = v_mfst.mfst_dt
                     AND pd.sea_bl_seq = VSSL_BLS_PRE_DELETE.P_BL_SEQ) LOOP
            v_list := v_list || 'رقم الغرامة : ' || r.penalty_nbr || '    تاربخها : '
                      || TO_CHAR(r.penalty_date, 'MI-MM-YYYY') || CHR(10) || CHR(13);
        END LOOP;
        IF v_list IS NOT NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_penalties || CHR(10) || CHR(13) || v_list);   -- + TERMINATE_FUN
        END IF;
        -- CGRI$CHK_VSSL_BLS (Designer delete checks)
        SELECT COUNT(*) INTO v_count FROM vssl_bl_items x
         WHERE x.mfst_type = v_mfst.mfst_type AND x.mfst_nbr = v_mfst.mfst_nbr AND x.mfst_dt = v_mfst.mfst_dt
           AND x.bl_seq = VSSL_BLS_PRE_DELETE.P_BL_SEQ AND x.port_cd = v_mfst.port_cd AND ROWNUM = 1;
        refuse_if_children(v_count, 'بوليصة الشحن البحري', 'أصناف بوليصة شحن');
        SELECT COUNT(*) INTO v_count FROM sea_bl_actns x
         WHERE x.mfst_type = v_mfst.mfst_type AND x.mfst_dt = v_mfst.mfst_dt AND x.bl_seq = VSSL_BLS_PRE_DELETE.P_BL_SEQ
           AND x.mfst_nbr = v_mfst.mfst_nbr AND x.mfst_port_cd = v_mfst.port_cd AND ROWNUM = 1;
        refuse_if_children(v_count, 'VSSL_BLS', 'SEA_BL_ACTNS');
        SELECT COUNT(*) INTO v_count FROM delay_sea_dlvy_items x
         WHERE x.mfst_type = v_mfst.mfst_type AND x.bl_seq = VSSL_BLS_PRE_DELETE.P_BL_SEQ
           AND x.mfst_port_cd = v_mfst.port_cd AND x.mfst_nbr = v_mfst.mfst_nbr AND x.mfst_dt = v_mfst.mfst_dt
           AND ROWNUM = 1;
        refuse_if_children(v_count, 'VSSL_BLS', 'DELAY_SEA_DLVY_ITEMS');
        SELECT COUNT(*) INTO v_count FROM dcltn_rej_items_vssl x
         WHERE x.port_cd = v_mfst.port_cd AND x.mfst_type = v_mfst.mfst_type AND x.mfst_nbr = v_mfst.mfst_nbr
           AND x.mfst_dt = v_mfst.mfst_dt AND x.bl_seq = VSSL_BLS_PRE_DELETE.P_BL_SEQ AND ROWNUM = 1;
        refuse_if_children(v_count, 'VSSL_BLS', 'DCLTN_REJ_ITEMS_VSSL');
        SELECT COUNT(*) INTO v_count FROM bl_owner_hist x
         WHERE x.mfst_dt = v_mfst.mfst_dt AND x.bl_seq = VSSL_BLS_PRE_DELETE.P_BL_SEQ AND x.port_cd = v_mfst.port_cd
           AND x.mfst_type = v_mfst.mfst_type AND x.mfst_nbr = v_mfst.mfst_nbr AND ROWNUM = 1;
        refuse_if_children(v_count, 'بوليصة الشحن البحري', 'Bl Owner Hist');
        SELECT COUNT(*) INTO v_count FROM bl_fees_calc x
         WHERE x.mfst_type = v_mfst.mfst_type AND x.bl_seq = VSSL_BLS_PRE_DELETE.P_BL_SEQ AND x.port_cd = v_mfst.port_cd
           AND x.mfst_nbr = v_mfst.mfst_nbr AND x.mfst_dt = v_mfst.mfst_dt AND ROWNUM = 1;
        refuse_if_children(v_count, 'VSSL_BLS', 'BL_FEES_CALC');
        SELECT COUNT(*) INTO v_count FROM mfst_routes x
         WHERE x.mfst_dt = v_mfst.mfst_dt AND x.bl_seq = VSSL_BLS_PRE_DELETE.P_BL_SEQ AND x.port_cd = v_mfst.port_cd
           AND x.mfst_type = v_mfst.mfst_type AND x.mfst_nbr = v_mfst.mfst_nbr AND ROWNUM = 1;
        refuse_if_children(v_count, 'VSSL_BLS', 'MFST_ROUTES');
        SELECT COUNT(*) INTO v_count FROM bl_strg_fees x
         WHERE x.mfst_nbr = v_mfst.mfst_nbr AND x.mfst_dt = v_mfst.mfst_dt AND x.mfst_type = v_mfst.mfst_type
           AND x.bl_seq = VSSL_BLS_PRE_DELETE.P_BL_SEQ AND x.port_cd = v_mfst.port_cd AND ROWNUM = 1;
        refuse_if_children(v_count, 'VSSL_BLS', 'BL_STRG_FEES');
        SELECT COUNT(*) INTO v_count FROM penalty_dtls x
         WHERE x.sea_mfst_type = v_mfst.mfst_type AND x.sea_bl_seq = VSSL_BLS_PRE_DELETE.P_BL_SEQ
           AND x.sea_mfst_port_cd = v_mfst.port_cd AND x.sea_mfst_nbr = v_mfst.mfst_nbr
           AND x.sea_mfst_dt = v_mfst.mfst_dt AND ROWNUM = 1;
        refuse_if_children(v_count, 'بوليصة الشحن البحري', 'Penalty Dtls');
    END VSSL_BLS_PRE_DELETE;

    -- =========================================================================
    -- BLOCK VSSL_CNTNRS  -  private helpers
    -- =========================================================================

    -- CNTNR_TYPES row: MIN_TARE_WGT and TYPE_STATUS (p_found FALSE when the type does not exist)
    PROCEDURE container_type (p_cntnr_type_cd IN     NUMBER,
                              p_name             OUT VARCHAR2,
                              p_min_tare         OUT NUMBER,
                              p_status           OUT NUMBER,
                              p_found            OUT BOOLEAN)
    IS
    BEGIN
        SELECT ct.cntnr_type, ct.min_tare_wgt, ct.type_status INTO p_name, p_min_tare, p_status FROM cntnr_types ct
         WHERE ct.cntnr_type_cd = p_cntnr_type_cd;
        p_found := TRUE;
    EXCEPTION
        WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
            p_found := FALSE;
    END container_type;

    -- VSSL_CNTNRS.POST-INSERT / PRE-UPDATE: the item of an empty container (shipment type 8) on its BL
    PROCEDURE empty_container_item (p_mfst         IN vssl_mfsts%ROWTYPE,
                                    p_bl_seq       IN NUMBER,
                                    p_bl_sta_cd    IN NUMBER,
                                    p_cntnr_seq    IN NUMBER,
                                    p_cntnr_type   IN VARCHAR2,
                                    p_actl_tare_wt IN NUMBER,
                                    p_strg_loc_cd  IN NUMBER)
    IS
        v_item_seq NUMBER;
    BEGIN
        SELECT NVL(MAX(vbi.item_seq) + 1, 1) INTO v_item_seq FROM vssl_bl_items vbi
         WHERE vbi.port_cd = p_mfst.port_cd AND vbi.mfst_type = p_mfst.mfst_type AND vbi.mfst_nbr = p_mfst.mfst_nbr
           AND vbi.mfst_dt = p_mfst.mfst_dt AND vbi.bl_seq = p_bl_seq;
        INSERT INTO vssl_bl_items (port_cd, mfst_type, mfst_nbr, mfst_dt, bl_seq, item_seq, gds_type_cd, item_gds_desc,
                                   pkg_type_cd, cntnr_seq, regstrd_qty, actl_qty, qty_balc, regstrd_wt, actl_wgt, wt_balc,
                                   danger_sta_cd, item_sta_cd, strg_loc_cd)
        VALUES (p_mfst.port_cd, p_mfst.mfst_type, p_mfst.mfst_nbr, p_mfst.mfst_dt, p_bl_seq, v_item_seq, 11, p_cntnr_type,
                2, p_cntnr_seq, 1, 1, 1, p_actl_tare_wt, p_actl_tare_wt, p_actl_tare_wt, 1, p_bl_sta_cd, p_strg_loc_cd);
    END empty_container_item;

    -- =========================================================================
    -- BLOCK VSSL_CNTNRS  -  query, record
    -- =========================================================================
    PROCEDURE VSSL_CNTNRS_POST_QUERY (P_PAGE_PK          IN     VARCHAR2,
                                      P_CURRENT_BL_SEQ   IN     NUMBER,
                                      P_CNTNR_SEQ        IN     NUMBER,
                                      P_SHPG_AGNT_NBR    IN     NUMBER,
                                      P_CNTNR_TYPE_CD    IN     NUMBER,
                                      P_STRG_LOC_CD      IN     NUMBER,
                                      P_AGNT_ARBC_NAME      OUT VARCHAR2,
                                      P_CNTNR_TYPE          OUT VARCHAR2,
                                      P_XRAY_RESULT         OUT VARCHAR2,
                                      P_EMPTY_BL_SEQ        OUT NUMBER,
                                      P_EMPTY_BL_NBR        OUT VARCHAR2,
                                      P_INSPECTION_COUNT    OUT NUMBER)
    IS
        v_mfst  vssl_mfsts%ROWTYPE := manifest(P_PAGE_PK);
        v_bl    vssl_bls%ROWTYPE := bl_row(v_mfst, P_CURRENT_BL_SEQ);
        v_min   NUMBER;
        v_sta   NUMBER;
        v_found BOOLEAN;
        v_ista  NUMBER;
        v_actn  NUMBER;
        v_rslt  NUMBER;
    BEGIN
        P_AGNT_ARBC_NAME := agent_name(P_SHPG_AGNT_NBR);       -- CGFK$QRY_VSSL_CNTNRS_VC_SHAG_F
        container_type(P_CNTNR_TYPE_CD, P_CNTNR_TYPE, v_min, v_sta, v_found);   -- CGFK$QRY_VSSL_CNTNRS_VC_CT_FK
        -- WHEN-NEW-RECORD-INSTANCE: the last X-ray inspection of a container in the transshipment yard
        IF P_STRG_LOC_CD = 3 THEN
            BEGIN
                SELECT vci.inspct_sta_cd, vci.inspct_actn_cd, vci.inspct_result_cd INTO v_ista, v_actn, v_rslt
                  FROM vssl_cntnr_inspcts vci
                 WHERE vci.port_cd = v_mfst.port_cd AND vci.mfst_type = v_mfst.mfst_type AND vci.mfst_nbr = v_mfst.mfst_nbr
                   AND vci.mfst_dt = v_mfst.mfst_dt AND vci.cntnr_seq = VSSL_CNTNRS_POST_QUERY.P_CNTNR_SEQ
                   AND vci.inspct_actn_seq = (SELECT MAX(v2.inspct_actn_seq) FROM vssl_cntnr_inspcts v2
                                               WHERE v2.port_cd = vci.port_cd AND v2.mfst_type = vci.mfst_type
                                                 AND v2.mfst_nbr = vci.mfst_nbr AND v2.mfst_dt = vci.mfst_dt
                                                 AND v2.cntnr_seq = vci.cntnr_seq);
                IF v_ista = 1 THEN                             -- XRAY_RESULT visible only for INSPCT_STA_CD 1
                    P_XRAY_RESULT := CASE
                                         WHEN (v_actn = 5 AND v_rslt = 9) OR (v_actn = 0 AND v_rslt = 0) THEN c_msg_xray_pending
                                         WHEN v_actn = 1 AND v_rslt = 1 THEN c_msg_xray_clean
                                         WHEN v_actn = 1 AND v_rslt = 2 THEN c_msg_xray_suspect
                                     END;
                END IF;
            EXCEPTION
                WHEN OTHERS THEN
                    P_XRAY_RESULT := NULL;
            END;
        END IF;
        -- type 1, current BL of shipment type 8: the BL of the empty container
        IF v_mfst.mfst_type = 1 AND NVL(v_bl.shpmt_type_cd, 0) = 8 AND P_CNTNR_SEQ IS NOT NULL THEN
            BEGIN
                SELECT vbi.bl_seq, vb.bl_nbr INTO VSSL_CNTNRS_POST_QUERY.P_EMPTY_BL_SEQ, VSSL_CNTNRS_POST_QUERY.P_EMPTY_BL_NBR FROM vssl_bl_items vbi, vssl_bls vb
                 WHERE vbi.port_cd = v_mfst.port_cd AND vbi.mfst_type = v_mfst.mfst_type AND vbi.mfst_nbr = v_mfst.mfst_nbr
                   AND vbi.mfst_dt = v_mfst.mfst_dt AND vbi.cntnr_seq = VSSL_CNTNRS_POST_QUERY.P_CNTNR_SEQ
                   AND vb.port_cd = vbi.port_cd AND vb.mfst_type = vbi.mfst_type AND vb.mfst_nbr = vbi.mfst_nbr
                   AND vb.mfst_dt = vbi.mfst_dt AND vb.bl_seq = vbi.bl_seq AND ROWNUM = 1;
            EXCEPTION
                WHEN NO_DATA_FOUND THEN
                    NULL;
            END;
        END IF;
        -- PRE-DELETE: inspections of the container (1 = confirmation before the delete, > 1 = refused)
        SELECT COUNT(*) INTO VSSL_CNTNRS_POST_QUERY.P_INSPECTION_COUNT FROM vssl_cntnr_inspcts vci
         WHERE vci.port_cd = v_mfst.port_cd AND vci.mfst_type = v_mfst.mfst_type AND vci.mfst_nbr = v_mfst.mfst_nbr
           AND vci.mfst_dt = v_mfst.mfst_dt AND vci.cntnr_seq = VSSL_CNTNRS_POST_QUERY.P_CNTNR_SEQ;
    END VSSL_CNTNRS_POST_QUERY;

    PROCEDURE VSSL_CNTNRS_WHEN_CREATE_RECORD (P_PAGE_PK            IN     VARCHAR2,
                                              P_CURRENT_BL_SEQ     IN     NUMBER,
                                              V_USR_TYPE           IN     NUMBER,
                                              APP_P_SHPG_AGNT_NBR  IN     NUMBER,
                                              P_SHPG_AGNT_NBR         OUT NUMBER,
                                              P_AGNT_ARBC_NAME        OUT VARCHAR2,
                                              P_STRG_LOC_CD        IN OUT NUMBER,
                                              P_SHPMT_TYPE_CD      IN OUT NUMBER,
                                              P_EMPTY_BL_SEQ          OUT NUMBER,
                                              P_EMPTY_BL_NBR          OUT VARCHAR2)
    IS
        v_mfst vssl_mfsts%ROWTYPE := manifest(P_PAGE_PK);
        v_bl   vssl_bls%ROWTYPE := bl_row(v_mfst, P_CURRENT_BL_SEQ);
    BEGIN
        P_SHPG_AGNT_NBR := CASE WHEN V_USR_TYPE = 3 THEN APP_P_SHPG_AGNT_NBR ELSE single_frame_agent(v_mfst) END;
        -- storage location and shipment type of the last container of the manifest
        BEGIN
            SELECT vc.strg_loc_cd, vc.shpmt_type_cd INTO VSSL_CNTNRS_WHEN_CREATE_RECORD.P_STRG_LOC_CD, VSSL_CNTNRS_WHEN_CREATE_RECORD.P_SHPMT_TYPE_CD FROM vssl_cntnrs vc
             WHERE vc.port_cd = v_mfst.port_cd AND vc.mfst_type = v_mfst.mfst_type AND vc.mfst_nbr = v_mfst.mfst_nbr
               AND vc.mfst_dt = v_mfst.mfst_dt
               AND vc.cntnr_seq = (SELECT MAX(v2.cntnr_seq) FROM vssl_cntnrs v2
                                    WHERE v2.port_cd = vc.port_cd AND v2.mfst_type = vc.mfst_type
                                      AND v2.mfst_nbr = vc.mfst_nbr AND v2.mfst_dt = vc.mfst_dt);
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                NULL;                                          -- first container: the item defaults stay
        END;
        IF v_mfst.mfst_type = 4 THEN
            P_STRG_LOC_CD := 3;
        END IF;
        -- an empty container of the current BL (type 1, shipment type 8)
        IF NVL(v_bl.shpmt_type_cd, 0) = 8 AND v_mfst.mfst_type = 1 THEN
            P_EMPTY_BL_SEQ := v_bl.bl_seq;
            P_EMPTY_BL_NBR := v_bl.bl_nbr;
            P_SHPMT_TYPE_CD := v_bl.shpmt_type_cd;
            P_STRG_LOC_CD := v_bl.strg_loc_cd;
            P_SHPG_AGNT_NBR := v_bl.shpg_agnt_nbr;
        END IF;
        P_AGNT_ARBC_NAME := agent_name(P_SHPG_AGNT_NBR);
        -- WHEN-NEW-RECORD-INSTANCE: export manifest -> shipment type 5
        IF v_mfst.mfst_type = 2 THEN
            P_SHPMT_TYPE_CD := 5;
        END IF;
    END VSSL_CNTNRS_WHEN_CREATE_RECORD;

    PROCEDURE CNTNRS_NEW_RECORD_INSTANCE (P_PAGE_PK            IN     VARCHAR2,
                                          P_CURRENT_BL_SEQ     IN     NUMBER,
                                          P_CNTNR_SEQ          IN     NUMBER,
                                          P_SHPG_AGNT_NBR      IN     NUMBER,
                                          P_CNTNR_TYPE_CD      IN     NUMBER,
                                          P_MOSAFANEH          IN     NUMBER,
                                          V_USR_TYPE           IN     NUMBER,
                                          APP_P_SHPG_AGNT_NBR  IN     NUMBER,
                                          P_INSERT_ALLOWED        OUT VARCHAR2,
                                          P_UPDATE_ALLOWED        OUT VARCHAR2,
                                          P_DELETE_ALLOWED        OUT VARCHAR2,
                                          P_AGENT_LOCKED          OUT VARCHAR2,
                                          P_SHPMT_TYPE_LOCKED     OUT VARCHAR2,
                                          P_STRG_LOC_LOCKED       OUT VARCHAR2,
                                          P_GOODS_WT_LOCKED       OUT VARCHAR2,
                                          P_EMPTY_BL_VISIBLE      OUT VARCHAR2,
                                          P_INSPCT_VISIBLE        OUT VARCHAR2,
                                          P_INSPCT_LOCKED         OUT VARCHAR2,
                                          P_MIN_TARE_WGT          OUT NUMBER)
    IS
        v_mfst     vssl_mfsts%ROWTYPE := manifest(P_PAGE_PK);
        v_bl       vssl_bls%ROWTYPE := bl_row(v_mfst, P_CURRENT_BL_SEQ);
        f          t_flags;
        v_state    NUMBER;
        v_items    NUMBER := 0;
        v_open     NUMBER := 0;
        v_name     VARCHAR2(100);
        v_sta      NUMBER;
        v_found    BOOLEAN;
        v_bl_edi   NUMBER := 0;
        v_dlvy_edi NUMBER := 0;
        v_reason   NUMBER;
    BEGIN
        set_flags(f, TRUE, TRUE, TRUE);
        P_AGENT_LOCKED := 'N';
        P_SHPMT_TYPE_LOCKED := 'N';
        P_STRG_LOC_LOCKED := 'N';
        P_GOODS_WT_LOCKED := 'N';
        IF P_CNTNR_SEQ IS NOT NULL AND v_mfst.mfst_type = 1 THEN
            -- BL_EDI_PENDING: an item of the container on a BL waiting for EDI; DLVY_EDI_PENDING: its delivery order
            SELECT COUNT(1) INTO v_bl_edi FROM dual
             WHERE EXISTS (SELECT 1 FROM vssl_bl_items vbi, vssl_bls vb
                            WHERE vbi.port_cd = v_mfst.port_cd AND vbi.mfst_type = v_mfst.mfst_type
                              AND vbi.mfst_nbr = v_mfst.mfst_nbr AND vbi.mfst_dt = v_mfst.mfst_dt
                              AND vbi.cntnr_seq = CNTNRS_NEW_RECORD_INSTANCE.P_CNTNR_SEQ
                              AND vb.port_cd = vbi.port_cd AND vb.mfst_type = vbi.mfst_type AND vb.mfst_nbr = vbi.mfst_nbr
                              AND vb.mfst_dt = vbi.mfst_dt AND vb.bl_seq = vbi.bl_seq AND vb.edi_sta_cd = 4);
            SELECT COUNT(1) INTO v_dlvy_edi FROM dual
             WHERE EXISTS (SELECT 1 FROM sea_dlvy_items sdi, sea_dlvy_orders sdo, vssl_bl_items vbi
                            WHERE vbi.port_cd = v_mfst.port_cd AND vbi.mfst_type = v_mfst.mfst_type
                              AND vbi.mfst_nbr = v_mfst.mfst_nbr AND vbi.mfst_dt = v_mfst.mfst_dt
                              AND vbi.cntnr_seq = CNTNRS_NEW_RECORD_INSTANCE.P_CNTNR_SEQ
                              AND sdi.mfst_port_cd = vbi.port_cd AND sdi.mfst_type = vbi.mfst_type
                              AND sdi.mfst_nbr = vbi.mfst_nbr AND sdi.mfst_dt = vbi.mfst_dt AND sdi.bl_seq = vbi.bl_seq
                              AND sdi.item_seq = vbi.item_seq AND sdo.port_cd = sdi.port_cd
                              AND sdo.shpg_agnt_nbr = sdi.shpg_agnt_nbr AND sdo.do_nbr = sdi.do_nbr
                              AND sdo.do_iss_dt = sdi.do_iss_dt AND sdo.edi_sta_cd = 4);
        END IF;
        v_state := container_bl_state(v_mfst, P_CNTNR_SEQ);
        IF V_USR_TYPE = 3 THEN                                 -- جهة خارية . وكيل شحن
            IF P_CNTNR_SEQ IS NOT NULL THEN
                IF APP_P_SHPG_AGNT_NBR <> v_mfst.shpg_agnt_nbr THEN
                    IF (v_mfst.mfst_stg_cd IN (2, 3, 6) OR v_mfst.mfst_type <> 1) AND v_state > 0 THEN
                        IF APP_P_SHPG_AGNT_NBR = P_SHPG_AGNT_NBR THEN
                            set_flags(f, TRUE, TRUE, v_mfst.mfst_stg_cd <> 6);
                            P_AGENT_LOCKED := 'Y';
                        ELSE
                            set_flags(f, TRUE, FALSE, FALSE);
                        END IF;
                    ELSE
                        set_flags(f, TRUE, FALSE, FALSE);
                    END IF;
                ELSIF (v_mfst.mfst_type = 1 AND v_mfst.mfst_stg_cd NOT IN (2, 3, 6))
                      OR (v_state = 0 AND v_mfst.mfst_type = 1) THEN
                    set_flags(f, TRUE, FALSE, FALSE);
                ELSE
                    set_flags(f, TRUE, TRUE, v_mfst.mfst_stg_cd <> 6);
                    IF v_mfst.mfst_type = 2 THEN               -- chk_export_cntnr_open: an item with a declaration
                        SELECT COUNT(*) INTO v_items FROM vssl_bl_items itm, vssl_bls bl
                         WHERE itm.port_cd = bl.port_cd AND itm.mfst_type = bl.mfst_type AND itm.mfst_nbr = bl.mfst_nbr
                           AND itm.mfst_dt = bl.mfst_dt AND itm.bl_seq = bl.bl_seq AND itm.port_cd = v_mfst.port_cd
                           AND itm.mfst_type = v_mfst.mfst_type AND itm.mfst_nbr = v_mfst.mfst_nbr
                           AND itm.mfst_dt = v_mfst.mfst_dt AND itm.cntnr_seq = CNTNRS_NEW_RECORD_INSTANCE.P_CNTNR_SEQ
                           AND bl.dcltn_isn IS NOT NULL;
                        IF v_items = 0 THEN                    -- Forms: chk_export_cntnr_open returns TRUE
                            set_flags(f, TRUE, FALSE, FALSE);
                        END IF;
                    END IF;
                END IF;
            END IF;
        ELSIF v_mfst.mfst_stg_cd = 5 OR v_state = 0 THEN
            set_flags(f, TRUE, FALSE, FALSE);
        END IF;
        -- type 1: an empty container of a BL of shipment type 8
        P_EMPTY_BL_VISIBLE := 'N';
        IF v_mfst.mfst_type = 1 AND NVL(v_bl.shpmt_type_cd, 0) = 8 THEN
            P_GOODS_WT_LOCKED := 'Y';
            P_SHPMT_TYPE_LOCKED := 'Y';
            P_AGENT_LOCKED := 'Y';
            P_STRG_LOC_LOCKED := yn(v_bl.strg_loc_cd <> 3);
            P_EMPTY_BL_VISIBLE := 'Y';
        END IF;
        -- type 2, stored container: no delete when it has items; query only when none of its BLs is still open
        IF v_mfst.mfst_type = 2 AND P_CNTNR_SEQ IS NOT NULL THEN
            set_flags(f, TRUE, TRUE, TRUE);
            IF V_USR_TYPE = 3 AND APP_P_SHPG_AGNT_NBR <> v_mfst.shpg_agnt_nbr
               AND NOT (APP_P_SHPG_AGNT_NBR = P_SHPG_AGNT_NBR) THEN
                set_flags(f, FALSE, FALSE, FALSE);
            ELSE
                IF V_USR_TYPE = 3 AND APP_P_SHPG_AGNT_NBR <> v_mfst.shpg_agnt_nbr THEN
                    P_AGENT_LOCKED := 'Y';
                END IF;
                container_items(v_mfst, P_CNTNR_SEQ, V_USR_TYPE = 3, v_items, v_open);
                IF v_items > 0 THEN
                    f.del := FALSE;
                    IF v_open = 0 THEN
                        set_flags(f, FALSE, FALSE, FALSE);
                    END IF;
                END IF;
            END IF;
        END IF;
        -- type 1, stored container with items: shipment type and storage location fixed
        IF v_mfst.mfst_type = 1 AND P_CNTNR_SEQ IS NOT NULL THEN
            SELECT COUNT(vbi.cntnr_seq) INTO v_items FROM vssl_bl_items vbi
             WHERE vbi.port_cd = v_mfst.port_cd AND vbi.mfst_type = v_mfst.mfst_type AND vbi.mfst_nbr = v_mfst.mfst_nbr
               AND vbi.mfst_dt = v_mfst.mfst_dt AND vbi.cntnr_seq = CNTNRS_NEW_RECORD_INSTANCE.P_CNTNR_SEQ;
            IF v_items > 0 THEN
                P_SHPMT_TYPE_LOCKED := 'Y';
                P_STRG_LOC_LOCKED := 'Y';
            END IF;
        END IF;
        IF edi_query_only(v_mfst, V_USR_TYPE) OR v_bl_edi > 0 OR v_dlvy_edi > 0 THEN
            set_flags(f, FALSE, FALSE, FALSE);
        END IF;
        -- PRE-RECORD ADJ_1_COL (SD-355 / CR-5258): X-ray transfer reason of the container
        P_INSPCT_VISIBLE := 'N';
        P_INSPCT_LOCKED := 'Y';
        IF (P_MOSAFANEH = 1 OR v_mfst.mfst_type = 2) AND P_CNTNR_SEQ IS NOT NULL THEN
            SELECT MAX(vc.inspct_reasons_cd) INTO v_reason FROM vssl_cntnrs vc
             WHERE vc.port_cd = v_mfst.port_cd AND vc.mfst_type = v_mfst.mfst_type AND vc.mfst_nbr = v_mfst.mfst_nbr
               AND vc.mfst_dt = v_mfst.mfst_dt AND vc.cntnr_seq = CNTNRS_NEW_RECORD_INSTANCE.P_CNTNR_SEQ;
            P_INSPCT_VISIBLE := yn(v_bl.strg_loc_cd = 3 OR v_mfst.mfst_type = 2);
            P_INSPCT_LOCKED := yn(v_reason IS NOT NULL OR P_INSPCT_VISIBLE = 'N');
        END IF;
        container_type(P_CNTNR_TYPE_CD, v_name, P_MIN_TARE_WGT, v_sta, v_found);   -- :GLOBAL.MIN_TARE_WGT
        P_INSERT_ALLOWED := yn(f.ins);
        P_UPDATE_ALLOWED := yn(f.upd);
        P_DELETE_ALLOWED := yn(f.del);
    END CNTNRS_NEW_RECORD_INSTANCE;

    FUNCTION CNTNRS_RECORD_VALIDATION (P_SHPMT_TYPE_CD IN NUMBER,
                                       P_STRG_LOC_CD   IN NUMBER)
       RETURN VARCHAR2
    IS
    BEGIN
        IF P_SHPMT_TYPE_CD NOT IN (2, 3, 5) AND P_STRG_LOC_CD IN (2, 5) THEN
            RETURN msg(308);
        END IF;
        RETURN NULL;
    END CNTNRS_RECORD_VALIDATION;

    -- =========================================================================
    -- BLOCK VSSL_CNTNRS  -  items (navigation order)
    -- =========================================================================
    FUNCTION CNTNR_SEQ_VALIDATION (P_PAGE_PK       IN VARCHAR2,
                                   V_USR_TYPE      IN NUMBER,
                                   P_SHPG_AGNT_NBR IN NUMBER)
       RETURN VARCHAR2
    IS
        v_mfst vssl_mfsts%ROWTYPE := manifest(P_PAGE_PK);
    BEGIN
        IF V_USR_TYPE = 3 AND P_SHPG_AGNT_NBR <> v_mfst.shpg_agnt_nbr
           AND agent_frame_has_room(v_mfst, P_SHPG_AGNT_NBR, TRUE) < 1 THEN
            RETURN msg(980);
        END IF;
        RETURN NULL;
    END CNTNR_SEQ_VALIDATION;

    FUNCTION CNTNRS_AGNT_NBR_VALIDATION (P_PAGE_PK       IN VARCHAR2,
                                         P_ROW_ID        IN VARCHAR2,
                                         P_SHPG_AGNT_NBR IN NUMBER)
       RETURN VARCHAR2
    IS
        v_mfst  vssl_mfsts%ROWTYPE;
        v_frame mfst_frames%ROWTYPE;
        v_found BOOLEAN;
        v_old   NUMBER;
        v_count NUMBER;
        v_error VARCHAR2(1000);
        v_edi   VARCHAR2(100);
    BEGIN
        IF P_SHPG_AGNT_NBR IS NULL THEN
            RETURN NULL;
        END IF;
        -- "IF :SYSTEM.RECORD_STATUS <> 'QUERY'": a stored container with the same agent is not checked again
        IF P_ROW_ID IS NOT NULL THEN
            SELECT vc.shpg_agnt_nbr INTO v_old FROM vssl_cntnrs vc
             WHERE vc.ROWID = CHARTOROWID(CNTNRS_AGNT_NBR_VALIDATION.P_ROW_ID);
        END IF;
        IF P_ROW_ID IS NULL OR v_old <> P_SHPG_AGNT_NBR THEN
            IF sea_shpmt.chk_agnt_is_actv(P_SHPG_AGNT_NBR, v_error, v_edi) = 0 THEN
                RETURN v_error;
            END IF;
            v_mfst := manifest(P_PAGE_PK);
            v_frame := frame_row(v_mfst, P_SHPG_AGNT_NBR, v_found);
            IF NOT v_found THEN
                RETURN msg(985);
            END IF;
            IF v_frame.edi_sta_cd = 4 THEN
                RETURN msg(378);
            END IF;
            IF frame_edi_activity(v_mfst, P_SHPG_AGNT_NBR) AND v_frame.edi_sta_cd = 3 THEN
                RETURN msg(377);
            END IF;
            SELECT COUNT(vc.shpg_agnt_nbr) INTO v_count FROM vssl_cntnrs vc
             WHERE vc.port_cd = v_mfst.port_cd AND vc.mfst_type = v_mfst.mfst_type AND vc.mfst_nbr = v_mfst.mfst_nbr
               AND vc.mfst_dt = v_mfst.mfst_dt AND vc.shpg_agnt_nbr = CNTNRS_AGNT_NBR_VALIDATION.P_SHPG_AGNT_NBR;
            IF NVL(v_frame.agnt_tot_cntnrs, 0) <= v_count THEN
                RETURN msg(990);
            END IF;
        END IF;
        IF agent_name(P_SHPG_AGNT_NBR) IS NULL THEN
            RETURN c_msg_cntnr_agent_unk;                      -- CGFK$CHK_VSSL_CNTNRS_VC_SHAG_F
        END IF;
        RETURN NULL;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN NULL;
    END CNTNRS_AGNT_NBR_VALIDATION;

    PROCEDURE CNTNRS_AGNT_VALIDATE_ITEM (P_SHPG_AGNT_NBR  IN     NUMBER,
                                         P_AGNT_ARBC_NAME    OUT VARCHAR2)
    IS
    BEGIN
        P_AGNT_ARBC_NAME := agent_name(P_SHPG_AGNT_NBR);
    END CNTNRS_AGNT_VALIDATE_ITEM;

    FUNCTION CNTNR_MRK_VALIDATION (P_PAGE_PK   IN VARCHAR2,
                                   P_ROW_ID    IN VARCHAR2,
                                   P_CNTNR_MRK IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_mfst  vssl_mfsts%ROWTYPE;
        v_count NUMBER;
    BEGIN
        IF P_CNTNR_MRK IS NULL THEN
            RETURN NULL;                                       -- Required: native Value Required
        END IF;
        -- four capital letters, a space, then at least four digits (AAAA 1234567)
        IF NOT REGEXP_LIKE(P_CNTNR_MRK, '^[A-Z]{4} [0-9]{4,}$') THEN
            RETURN c_msg_cntnr_mrk_invalid;
        END IF;
        -- CGUV$CHK_SVCNTNR_UK (checked for a new container, as the Designer cursor of an existing one finds no row)
        IF P_ROW_ID IS NULL THEN
            v_mfst := manifest(P_PAGE_PK);
            SELECT COUNT(*) INTO v_count FROM vssl_cntnrs vc
             WHERE vc.port_cd = v_mfst.port_cd AND vc.mfst_type = v_mfst.mfst_type AND vc.mfst_nbr = v_mfst.mfst_nbr
               AND vc.mfst_dt = v_mfst.mfst_dt AND vc.cntnr_mrk = CNTNR_MRK_VALIDATION.P_CNTNR_MRK;
            IF v_count > 0 THEN
                RETURN c_msg_cntnr_mrk_dup;
            END IF;
        END IF;
        RETURN NULL;
    END CNTNR_MRK_VALIDATION;

    FUNCTION CNTNR_TYPE_CD_VALIDATION (P_CNTNR_TYPE_CD IN NUMBER)
       RETURN VARCHAR2
    IS
        v_name  VARCHAR2(100);
        v_min   NUMBER;
        v_sta   NUMBER;
        v_found BOOLEAN;
    BEGIN
        IF P_CNTNR_TYPE_CD IS NULL THEN
            RETURN NULL;
        END IF;
        container_type(P_CNTNR_TYPE_CD, v_name, v_min, v_sta, v_found);
        IF NOT v_found THEN
            RETURN c_msg_cntnr_type_unk;
        ELSIF v_sta <> 1 THEN
            RETURN msg(307);
        END IF;
        RETURN NULL;
    END CNTNR_TYPE_CD_VALIDATION;

    PROCEDURE CNTNR_TYPE_WHEN_VALIDATE_ITEM (P_CNTNR_TYPE_CD IN     NUMBER,
                                             P_CNTNR_TYPE       OUT VARCHAR2,
                                             P_ACTL_TARE_WT  IN OUT NUMBER,
                                             P_MIN_TARE_WGT     OUT NUMBER)
    IS
        v_sta   NUMBER;
        v_found BOOLEAN;
    BEGIN
        container_type(P_CNTNR_TYPE_CD, P_CNTNR_TYPE, P_MIN_TARE_WGT, v_sta, v_found);
        IF v_found AND v_sta = 1 AND (P_ACTL_TARE_WT IS NULL OR P_ACTL_TARE_WT < P_MIN_TARE_WGT) THEN
            P_ACTL_TARE_WT := P_MIN_TARE_WGT;
        END IF;
    END CNTNR_TYPE_WHEN_VALIDATE_ITEM;

    FUNCTION ACTL_TARE_WT_VALIDATION (P_CNTNR_TYPE_CD IN NUMBER,
                                      P_ACTL_TARE_WT  IN NUMBER)
       RETURN VARCHAR2
    IS
        v_name  VARCHAR2(100);
        v_min   NUMBER;
        v_sta   NUMBER;
        v_found BOOLEAN;
    BEGIN
        container_type(P_CNTNR_TYPE_CD, v_name, v_min, v_sta, v_found);
        IF v_found AND P_ACTL_TARE_WT < v_min THEN
            RETURN c_msg_tare_min || v_min;
        END IF;
        RETURN NULL;
    END ACTL_TARE_WT_VALIDATION;

    PROCEDURE ACTL_TARE_WT_VALIDATE_ITEM (P_SHPMT_TYPE_CD IN     NUMBER,
                                          P_ACTL_TARE_WT  IN     NUMBER,
                                          P_GOODS_WT      IN OUT NUMBER)
    IS
    BEGIN
        IF P_SHPMT_TYPE_CD = 8 THEN
            P_GOODS_WT := P_ACTL_TARE_WT;
        END IF;
    END ACTL_TARE_WT_VALIDATE_ITEM;

    FUNCTION GOODS_WT_VALIDATION (P_PAGE_PK       IN VARCHAR2,
                                  P_CNTNR_SEQ     IN NUMBER,
                                  P_SHPMT_TYPE_CD IN NUMBER,
                                  P_GOODS_WT      IN NUMBER)
       RETURN VARCHAR2
    IS
        v_mfst vssl_mfsts%ROWTYPE;
        v_wt   NUMBER;
    BEGIN
        IF P_GOODS_WT IS NULL THEN
            RETURN NULL;
        END IF;
        IF P_GOODS_WT <= 0 THEN
            RETURN msg(309);
        END IF;
        v_mfst := manifest(P_PAGE_PK);
        SELECT NVL(SUM(vbi.actl_wgt), 0) INTO v_wt FROM vssl_bl_items vbi
         WHERE vbi.port_cd = v_mfst.port_cd AND vbi.mfst_type = v_mfst.mfst_type AND vbi.mfst_nbr = v_mfst.mfst_nbr
           AND vbi.mfst_dt = v_mfst.mfst_dt AND vbi.cntnr_seq = GOODS_WT_VALIDATION.P_CNTNR_SEQ;
        IF P_GOODS_WT < v_wt AND NVL(P_SHPMT_TYPE_CD, 0) <> 8 THEN
            RETURN msg(311);
        END IF;
        RETURN NULL;
    END GOODS_WT_VALIDATION;

    -- =========================================================================
    -- BLOCK VSSL_CNTNRS  -  DML
    -- =========================================================================
    PROCEDURE VSSL_CNTNRS_PRE_INSERT (P_PAGE_PK        IN     VARCHAR2,
                                      P_CNTNR_MRK      IN     VARCHAR2,
                                      P_CNTNR_SEQ      IN OUT NUMBER,
                                      P_DEST_PORT_CD   IN OUT VARCHAR2,
                                      P_CURR_PORT_CD   IN     NUMBER,
                                      SSO_APP_USER     IN     VARCHAR2,
                                      P_GLOBAL_V_WS_ID IN     VARCHAR2)
    IS
        v_mfst  vssl_mfsts%ROWTYPE := manifest(P_PAGE_PK);
        v_error VARCHAR2(200);
        v_edi   VARCHAR2(200);
    BEGIN
        -- :PARAMETER.DUP_CNTNR_MRK_ALLOW = 0 (module parameter, never changed): the mark may not be in another
        -- manifest of the same arrival (SEA_SHPMT.CHK_CNTNR_MRK_ENTRY)
        IF sea_shpmt.chk_cntnr_mrk_entry(P_CNTNR_MRK, v_mfst.arrvl_dt, v_error, v_edi) = 0 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(v_error);
        END IF;
        enable_mafame(v_mfst);
        IF v_mfst.port_cd <> P_CURR_PORT_CD THEN
            P_DEST_PORT_CD := TO_CHAR(P_CURR_PORT_CD);
        END IF;
        -- own port: sequence below 5000; another port: from 5001
        SELECT CASE WHEN v_mfst.port_cd = VSSL_CNTNRS_PRE_INSERT.P_CURR_PORT_CD
                    THEN NVL(MAX(CASE WHEN vc.cntnr_seq < 5000 THEN vc.cntnr_seq END) + 1, 1)
                    ELSE NVL(MAX(CASE WHEN vc.cntnr_seq > 5000 THEN vc.cntnr_seq END) + 1, 5001) END
          INTO VSSL_CNTNRS_PRE_INSERT.P_CNTNR_SEQ
          FROM vssl_cntnrs vc
         WHERE vc.port_cd = v_mfst.port_cd AND vc.mfst_type = v_mfst.mfst_type AND vc.mfst_nbr = v_mfst.mfst_nbr
           AND vc.mfst_dt = v_mfst.mfst_dt;
        add_activity(c_subject_cntnr, 1, manifest_key(v_mfst) || '!' || P_CNTNR_SEQ, P_CURR_PORT_CD, SSO_APP_USER,
                     P_GLOBAL_V_WS_ID);
    END VSSL_CNTNRS_PRE_INSERT;

    PROCEDURE VSSL_CNTNRS_POST_INSERT (P_PAGE_PK        IN VARCHAR2,
                                       P_CURRENT_BL_SEQ IN NUMBER,
                                       P_CNTNR_SEQ      IN NUMBER,
                                       P_SHPMT_TYPE_CD  IN NUMBER,
                                       P_CNTNR_TYPE     IN VARCHAR2,
                                       P_ACTL_TARE_WT   IN NUMBER,
                                       P_STRG_LOC_CD    IN NUMBER)
    IS
        v_mfst vssl_mfsts%ROWTYPE;
        v_bl   vssl_bls%ROWTYPE;
    BEGIN
        IF P_SHPMT_TYPE_CD = 8 THEN
            v_mfst := manifest(P_PAGE_PK);
            v_bl := bl_row(v_mfst, P_CURRENT_BL_SEQ);
            empty_container_item(v_mfst, P_CURRENT_BL_SEQ, v_bl.bl_sta_cd, P_CNTNR_SEQ, P_CNTNR_TYPE, P_ACTL_TARE_WT,
                                 P_STRG_LOC_CD);
        END IF;
        sea_shpmt.disable_mafame;
    END VSSL_CNTNRS_POST_INSERT;

    PROCEDURE VSSL_CNTNRS_PRE_UPDATE (P_PAGE_PK        IN VARCHAR2,
                                      P_ROW_ID         IN VARCHAR2,
                                      P_CURRENT_BL_SEQ IN NUMBER,
                                      P_CNTNR_SEQ      IN NUMBER,
                                      P_CNTNR_MRK      IN VARCHAR2,
                                      P_SHPMT_TYPE_CD  IN NUMBER,
                                      P_EMPTY_BL_SEQ   IN NUMBER,
                                      P_CNTNR_TYPE     IN VARCHAR2,
                                      P_ACTL_TARE_WT   IN NUMBER,
                                      P_STRG_LOC_CD    IN NUMBER,
                                      P_CURR_PORT_CD   IN NUMBER,
                                      SSO_APP_USER     IN VARCHAR2,
                                      P_GLOBAL_V_WS_ID IN VARCHAR2)
    IS
        v_mfst  vssl_mfsts%ROWTYPE := manifest(P_PAGE_PK);
        v_old   vssl_cntnrs.cntnr_mrk%TYPE;
        v_error VARCHAR2(200);
        v_edi   VARCHAR2(200);
    BEGIN
        SELECT vc.cntnr_mrk INTO v_old FROM vssl_cntnrs vc WHERE vc.ROWID = CHARTOROWID(VSSL_CNTNRS_PRE_UPDATE.P_ROW_ID);
        IF v_old <> P_CNTNR_MRK AND sea_shpmt.chk_cntnr_mrk_entry(P_CNTNR_MRK, v_mfst.arrvl_dt, v_error, v_edi) = 0 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(v_error);
        END IF;
        enable_mafame(v_mfst);
        -- shipment type 8: the item of the empty container is written again (Forms: WHEN OTHERS THEN NULL)
        IF P_SHPMT_TYPE_CD = 8 THEN
            BEGIN
                DELETE FROM vssl_bl_items vbi
                 WHERE vbi.port_cd = v_mfst.port_cd AND vbi.mfst_type = v_mfst.mfst_type AND vbi.mfst_nbr = v_mfst.mfst_nbr
                   AND vbi.mfst_dt = v_mfst.mfst_dt AND vbi.cntnr_seq = VSSL_CNTNRS_PRE_UPDATE.P_CNTNR_SEQ;
                empty_container_item(v_mfst, P_EMPTY_BL_SEQ, bl_row(v_mfst, P_CURRENT_BL_SEQ).bl_sta_cd, P_CNTNR_SEQ,
                                     P_CNTNR_TYPE, P_ACTL_TARE_WT, P_STRG_LOC_CD);
            EXCEPTION
                WHEN OTHERS THEN
                    NULL;
            END;
        END IF;
        -- :GLOBAL.CNTNR_MARK_CHANGE (18-5-4) and the CHOSEN_FUN branches are functions of phase 2
        add_activity(c_subject_cntnr, 2, manifest_key(v_mfst) || '!' || P_CNTNR_SEQ, P_CURR_PORT_CD, SSO_APP_USER,
                     P_GLOBAL_V_WS_ID);
    END VSSL_CNTNRS_PRE_UPDATE;

    PROCEDURE VSSL_CNTNRS_POST_UPDATE
    IS
    BEGIN
        BEGIN
            IF db_journal.is_journaling_on THEN
                db_journal.journaling_off;
            END IF;
        EXCEPTION
            WHEN OTHERS THEN
                NULL;
        END;
        sea_shpmt.disable_mafame;
    END VSSL_CNTNRS_POST_UPDATE;

    PROCEDURE VSSL_CNTNRS_PRE_DELETE (P_PAGE_PK        IN VARCHAR2,
                                      P_CURRENT_BL_SEQ IN NUMBER,
                                      P_CNTNR_SEQ      IN NUMBER,
                                      P_SHPMT_TYPE_CD  IN NUMBER,
                                      P_SHPG_AGNT_NBR  IN NUMBER,
                                      P_CURR_PORT_CD   IN NUMBER,
                                      SSO_APP_USER     IN VARCHAR2,
                                      P_GLOBAL_V_WS_ID IN VARCHAR2)
    IS
        v_mfst  vssl_mfsts%ROWTYPE := manifest(P_PAGE_PK);
        v_bl    vssl_bls%ROWTYPE := bl_row(v_mfst, P_CURRENT_BL_SEQ);
        v_frame mfst_frames%ROWTYPE;
        v_found BOOLEAN;
        v_count NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_count FROM vssl_cntnr_inspcts vci
         WHERE vci.port_cd = v_mfst.port_cd AND vci.mfst_type = v_mfst.mfst_type AND vci.mfst_nbr = v_mfst.mfst_nbr
           AND vci.mfst_dt = v_mfst.mfst_dt AND vci.cntnr_seq = VSSL_CNTNRS_PRE_DELETE.P_CNTNR_SEQ;
        IF v_count > 1 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_inspected_many);
        ELSIF v_count = 1 THEN
            -- the user confirmed 'سبق اختيار هذه الحاوية للفحص بالأشعة. هل تريد الغاء سجل الاحالة للفحص؟' (DELETE button)
            DELETE FROM vssl_cntnr_inspcts vci
             WHERE vci.port_cd = v_mfst.port_cd AND vci.mfst_type = v_mfst.mfst_type AND vci.mfst_nbr = v_mfst.mfst_nbr
               AND vci.mfst_dt = v_mfst.mfst_dt AND vci.cntnr_seq = VSSL_CNTNRS_PRE_DELETE.P_CNTNR_SEQ;
        END IF;
        enable_mafame(v_mfst);
        IF P_SHPMT_TYPE_CD = 8 THEN
            DELETE FROM vssl_bl_items vbi
             WHERE vbi.port_cd = v_mfst.port_cd AND vbi.mfst_type = v_mfst.mfst_type AND vbi.mfst_nbr = v_mfst.mfst_nbr
               AND vbi.mfst_dt = v_mfst.mfst_dt AND vbi.cntnr_seq = VSSL_CNTNRS_PRE_DELETE.P_CNTNR_SEQ;
        END IF;
        -- SUGGESTION: Forms reads the frame of :VSSL_BLS.SHPG_AGNT_NBR (the current BL); without a current BL that SELECT
        -- fails. The container's own agent is used when no BL is selected.
        v_frame := frame_row(v_mfst, NVL(v_bl.shpg_agnt_nbr, P_SHPG_AGNT_NBR), v_found);
        IF v_frame.edi_sta_cd = 4 THEN
            sea_shpmt.disable_mafame;
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 379);
        END IF;
        add_activity(c_subject_cntnr, 3, manifest_key(v_mfst) || '!' || P_CNTNR_SEQ, P_CURR_PORT_CD, SSO_APP_USER,
                     P_GLOBAL_V_WS_ID);
        -- CGRI$CHK_VSSL_CNTNRS (Designer delete checks)
        SELECT COUNT(*) INTO v_count FROM xray_suspct_pre_gate x
         WHERE x.mfst_port_cd = v_mfst.port_cd AND x.mfst_type = v_mfst.mfst_type AND x.mfst_nbr = v_mfst.mfst_nbr
           AND x.mfst_dt = v_mfst.mfst_dt AND x.cntnr_seq = VSSL_CNTNRS_PRE_DELETE.P_CNTNR_SEQ AND ROWNUM = 1;
        refuse_if_children(v_count, 'حاوية شحن', 'Xray Suspct Pre Gate');
        SELECT COUNT(*) INTO v_count FROM cntnr_inspect_rsns x
         WHERE x.mfst_type = v_mfst.mfst_type AND x.mfst_nbr = v_mfst.mfst_nbr AND x.mfst_dt = v_mfst.mfst_dt
           AND x.cntnr_seq = VSSL_CNTNRS_PRE_DELETE.P_CNTNR_SEQ AND x.port_cd = v_mfst.port_cd AND ROWNUM = 1;
        refuse_if_children(v_count, 'VSSL_CNTNRS', 'CNTNR_INSPECT_RSNS');
        SELECT COUNT(*) INTO v_count FROM vssl_bl_items x
         WHERE x.port_cd = v_mfst.port_cd AND x.mfst_nbr = v_mfst.mfst_nbr AND x.mfst_type = v_mfst.mfst_type
           AND x.mfst_dt = v_mfst.mfst_dt AND x.cntnr_seq = VSSL_CNTNRS_PRE_DELETE.P_CNTNR_SEQ AND ROWNUM = 1;
        refuse_if_children(v_count, 'حاوية شحن', 'أصناف بوليصة شحن');
        SELECT COUNT(*) INTO v_count FROM transhp_items x
         WHERE x.out_mfst_type = v_mfst.mfst_type AND x.out_mfst_nbr = v_mfst.mfst_nbr AND x.out_mfst_dt = v_mfst.mfst_dt
           AND x.out_cntnr_seq = VSSL_CNTNRS_PRE_DELETE.P_CNTNR_SEQ AND x.port_cd = v_mfst.port_cd AND ROWNUM = 1;
        refuse_if_children(v_count, 'حاوية شحن', 'أصناف تصريح تحميل مسافنة');
        SELECT COUNT(*) INTO v_count FROM dcltn_rej_items_vssl x
         WHERE x.mfst_type = v_mfst.mfst_type AND x.mfst_nbr = v_mfst.mfst_nbr AND x.mfst_dt = v_mfst.mfst_dt
           AND x.cntnr_seq = VSSL_CNTNRS_PRE_DELETE.P_CNTNR_SEQ AND x.port_cd = v_mfst.port_cd AND ROWNUM = 1;
        refuse_if_children(v_count, 'حاوية شحن', 'اصناف البيان مرفوضة بحري');
        SELECT COUNT(*) INTO v_count FROM cntnr_seals x
         WHERE x.port_cd = v_mfst.port_cd AND x.mfst_nbr = v_mfst.mfst_nbr AND x.mfst_dt = v_mfst.mfst_dt
           AND x.mfst_type = v_mfst.mfst_type AND x.cntnr_seq = VSSL_CNTNRS_PRE_DELETE.P_CNTNR_SEQ AND ROWNUM = 1;
        refuse_if_children(v_count, 'حاوية شحن', 'رصاص الحاوية');
        SELECT COUNT(*) INTO v_count FROM dec_sea_crgo_dtl_lnk x
         WHERE x.mfst_port_cd = v_mfst.port_cd AND x.mfst_type = v_mfst.mfst_type AND x.mfst_nbr = v_mfst.mfst_nbr
           AND x.mfst_dt = v_mfst.mfst_dt AND x.cntnr_seq = VSSL_CNTNRS_PRE_DELETE.P_CNTNR_SEQ AND ROWNUM = 1;
        refuse_if_children(v_count, 'VSSL_CNTNRS', 'DEC_SEA_CRGO_DTL_LNK');
        SELECT COUNT(*) INTO v_count FROM ba_strg_cntnrs x
         WHERE x.mfst_nbr = v_mfst.mfst_nbr AND x.mfst_dt = v_mfst.mfst_dt
           AND x.origl_vssl_cntnr_seq = VSSL_CNTNRS_PRE_DELETE.P_CNTNR_SEQ AND x.mfst_type = v_mfst.mfst_type
           AND x.port_cd = v_mfst.port_cd AND ROWNUM = 1;
        refuse_if_children(v_count, 'VSSL_CNTNRS', 'BA_STRG_CNTNRS');
        SELECT COUNT(*) INTO v_count FROM vssl_cntnr_inspcts x
         WHERE x.cntnr_seq = VSSL_CNTNRS_PRE_DELETE.P_CNTNR_SEQ AND x.port_cd = v_mfst.port_cd
           AND x.mfst_nbr = v_mfst.mfst_nbr AND x.mfst_dt = v_mfst.mfst_dt AND x.mfst_type = v_mfst.mfst_type
           AND ROWNUM = 1;
        refuse_if_children(v_count, 'حاوية شحن', 'Vssl Cntnr Inspcts');
        SELECT COUNT(*) INTO v_count FROM xray_cntnr_inspcts x
         WHERE x.mfst_nbr = v_mfst.mfst_nbr AND x.mfst_dt = v_mfst.mfst_dt AND x.mfst_type = v_mfst.mfst_type
           AND x.cntnr_seq = VSSL_CNTNRS_PRE_DELETE.P_CNTNR_SEQ AND x.port_cd = v_mfst.port_cd AND ROWNUM = 1;
        refuse_if_children(v_count, 'حاوية شحن', 'Xray Cntnr Inspcts');
    END VSSL_CNTNRS_PRE_DELETE;

    -- =========================================================================
    -- BLOCK VSSL_BL_ITEMS  -  private helpers
    -- =========================================================================

    -- the BL of an item must exist (VSSL_BL_ITEMS.WHEN-NEW-RECORD-INSTANCE: no current BL -> GO_BLOCK('VSSL_BLS'))
    FUNCTION item_bl (p_mfst IN vssl_mfsts%ROWTYPE, p_bl_seq IN NUMBER) RETURN vssl_bls%ROWTYPE
    IS
        v_bl vssl_bls%ROWTYPE := bl_row(p_mfst, p_bl_seq);
    BEGIN
        IF v_bl.bl_seq IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_choose_bl);
        END IF;
        RETURN v_bl;
    END item_bl;

    -- PU GET_ENTRD_QTY / GET_ENTRD_WT: quantity / weight already entered from the item (BL_ITEM_ENTRIES)
    PROCEDURE item_entries (p_mfst     IN     vssl_mfsts%ROWTYPE,
                            p_bl_seq   IN     NUMBER,
                            p_item_seq IN     NUMBER,
                            p_qty         OUT NUMBER,
                            p_wt          OUT NUMBER)
    IS
    BEGIN
        SELECT NVL(SUM(bie.entrd_qty), 0), NVL(SUM(bie.entrd_wt), 0) INTO p_qty, p_wt FROM bl_item_entries bie
         WHERE bie.port_cd = p_mfst.port_cd AND bie.mfst_type = p_mfst.mfst_type AND bie.mfst_nbr = p_mfst.mfst_nbr
           AND bie.mfst_dt = p_mfst.mfst_dt AND bie.bl_seq = p_bl_seq AND bie.item_seq = p_item_seq;
    END item_entries;

    -- PU ACTION_CRCT_ITEM_QTY: the registered quantity changed by p_value - delivery order items and storage
    -- requests follow (FORMS_DDL('COMMIT') = the page commit)
    PROCEDURE correct_item_qty (p_mfst         IN vssl_mfsts%ROWTYPE,
                                p_bl_seq       IN NUMBER,
                                p_item_seq     IN NUMBER,
                                p_value        IN NUMBER,
                                p_curr_port_cd IN NUMBER)
    IS
    BEGIN
        UPDATE sea_dlvy_items sdi SET sdi.dlvrd_qty = sdi.dlvrd_qty + p_value
         WHERE sdi.mfst_port_cd = p_mfst.port_cd AND sdi.mfst_type = p_mfst.mfst_type AND sdi.mfst_nbr = p_mfst.mfst_nbr
           AND sdi.mfst_dt = p_mfst.mfst_dt AND sdi.bl_seq = p_bl_seq AND sdi.item_seq = p_item_seq
           AND EXISTS (SELECT 1 FROM sea_dlvy_items s2
                        WHERE s2.port_cd = p_curr_port_cd AND s2.mfst_type = p_mfst.mfst_type
                          AND s2.mfst_nbr = p_mfst.mfst_nbr AND s2.mfst_dt = p_mfst.mfst_dt
                          AND s2.bl_seq = p_bl_seq AND s2.item_seq = p_item_seq);
        UPDATE ba_strg_req_items bsr
           SET bsr.pkgs_qty_balc = bsr.pkgs_qty_balc + p_value, bsr.actl_qty = bsr.actl_qty + p_value
         WHERE bsr.port_cd = p_mfst.port_cd AND bsr.mfst_type = p_mfst.mfst_type AND bsr.mfst_nbr = p_mfst.mfst_nbr
           AND bsr.mfst_dt = p_mfst.mfst_dt AND bsr.bl_seq = p_bl_seq AND bsr.bl_item_seq = p_item_seq
           AND EXISTS (SELECT 1 FROM ba_strg_req_items b2
                        WHERE b2.port_cd = p_curr_port_cd AND b2.mfst_type = p_mfst.mfst_type
                          AND b2.mfst_nbr = p_mfst.mfst_nbr AND b2.mfst_dt = p_mfst.mfst_dt
                          AND b2.bl_seq = p_bl_seq AND b2.bl_item_seq = p_item_seq);
    END correct_item_qty;

    -- PU ACTION_CRCT_ITEM_WT: the registered weight changed by p_value - container, BL, delivery order items and
    -- storage requests follow
    PROCEDURE correct_item_wt (p_mfst         IN vssl_mfsts%ROWTYPE,
                               p_bl_seq       IN NUMBER,
                               p_item_seq     IN NUMBER,
                               p_cntnr_seq    IN NUMBER,
                               p_value        IN NUMBER,
                               p_curr_port_cd IN NUMBER)
    IS
    BEGIN
        UPDATE vssl_cntnrs vc SET vc.goods_wt = vc.goods_wt + p_value
         WHERE vc.port_cd = p_curr_port_cd AND vc.mfst_type = p_mfst.mfst_type AND vc.mfst_nbr = p_mfst.mfst_nbr
           AND vc.mfst_dt = p_mfst.mfst_dt AND vc.cntnr_seq = p_cntnr_seq;
        UPDATE vssl_bls vb SET vb.bl_tot_kg_wgt = vb.bl_tot_kg_wgt + p_value
         WHERE vb.port_cd = p_mfst.port_cd AND vb.mfst_type = p_mfst.mfst_type AND vb.mfst_nbr = p_mfst.mfst_nbr
           AND vb.mfst_dt = p_mfst.mfst_dt AND vb.bl_seq = p_bl_seq;
        UPDATE sea_dlvy_items sdi SET sdi.dlvrd_wt = sdi.dlvrd_wt + p_value
         WHERE sdi.mfst_port_cd = p_mfst.port_cd AND sdi.mfst_type = p_mfst.mfst_type AND sdi.mfst_nbr = p_mfst.mfst_nbr
           AND sdi.mfst_dt = p_mfst.mfst_dt AND sdi.bl_seq = p_bl_seq AND sdi.item_seq = p_item_seq
           AND EXISTS (SELECT 1 FROM sea_dlvy_items s2
                        WHERE s2.port_cd = p_curr_port_cd AND s2.mfst_type = p_mfst.mfst_type
                          AND s2.mfst_nbr = p_mfst.mfst_nbr AND s2.mfst_dt = p_mfst.mfst_dt
                          AND s2.bl_seq = p_bl_seq AND s2.item_seq = p_item_seq);
        UPDATE ba_strg_req_items bsr
           SET bsr.pkgs_wgt_balc = bsr.pkgs_wgt_balc + p_value, bsr.actl_wgt = bsr.actl_wgt + p_value
         WHERE bsr.port_cd = p_mfst.port_cd AND bsr.mfst_type = p_mfst.mfst_type AND bsr.mfst_nbr = p_mfst.mfst_nbr
           AND bsr.mfst_dt = p_mfst.mfst_dt AND bsr.bl_seq = p_bl_seq AND bsr.bl_item_seq = p_item_seq
           AND EXISTS (SELECT 1 FROM ba_strg_req_items b2
                        WHERE b2.port_cd = p_curr_port_cd AND b2.mfst_type = p_mfst.mfst_type
                          AND b2.mfst_nbr = p_mfst.mfst_nbr AND b2.mfst_dt = p_mfst.mfst_dt
                          AND b2.bl_seq = p_bl_seq AND b2.bl_item_seq = p_item_seq);
    END correct_item_wt;

    -- =========================================================================
    -- BLOCK VSSL_BL_ITEMS  -  query, record
    -- =========================================================================
    PROCEDURE VSSL_BL_ITEMS_POST_QUERY (P_PAGE_PK             IN     VARCHAR2,
                                        P_BL_SEQ              IN     NUMBER,
                                        P_CNTNR_SEQ           IN     NUMBER,
                                        P_GDS_TYPE_CD         IN     NUMBER,
                                        P_PKG_TYPE_CD         IN     NUMBER,
                                        P_ITEM_BL_SEQ            OUT NUMBER,
                                        P_ITEM_BL_NO             OUT VARCHAR2,
                                        P_L_VC_CNTNR_MRK         OUT VARCHAR2,
                                        P_L_VC_CNTNR_TYPE_CD     OUT NUMBER,
                                        P_L_CNTT_CNTNR_TYPE      OUT VARCHAR2,
                                        P_L_VC_SHPG_AGNT_NBR     OUT NUMBER,
                                        P_GDS_TYPE_DESC          OUT VARCHAR2,
                                        P_PKG_TYPE_DESC          OUT VARCHAR2)
    IS
        v_mfst vssl_mfsts%ROWTYPE := manifest(P_PAGE_PK);
    BEGIN
        P_ITEM_BL_SEQ := P_BL_SEQ;
        P_ITEM_BL_NO := bl_row(v_mfst, P_BL_SEQ).bl_nbr;
        IF P_CNTNR_SEQ IS NOT NULL THEN                        -- CGFK$QRY_VSSL_BL_ITEMS_VBI_VC_
            BEGIN
                SELECT l_vc.cntnr_mrk, l_vc.cntnr_type_cd, l_cntt.cntnr_type, l_vc.shpg_agnt_nbr
                  INTO VSSL_BL_ITEMS_POST_QUERY.P_L_VC_CNTNR_MRK, VSSL_BL_ITEMS_POST_QUERY.P_L_VC_CNTNR_TYPE_CD, VSSL_BL_ITEMS_POST_QUERY.P_L_CNTT_CNTNR_TYPE, VSSL_BL_ITEMS_POST_QUERY.P_L_VC_SHPG_AGNT_NBR
                  FROM vssl_cntnrs l_vc, cntnr_types l_cntt
                 WHERE l_vc.port_cd = v_mfst.port_cd AND l_vc.mfst_nbr = v_mfst.mfst_nbr
                   AND l_vc.mfst_type = v_mfst.mfst_type AND l_vc.mfst_dt = v_mfst.mfst_dt
                   AND l_vc.cntnr_seq = VSSL_BL_ITEMS_POST_QUERY.P_CNTNR_SEQ
                   AND l_cntt.cntnr_type_cd (+) = l_vc.cntnr_type_cd;
            EXCEPTION
                WHEN NO_DATA_FOUND THEN
                    NULL;                                      -- Forms: 'لا يوجد حاوية بهذا المسلسل' (message)
            END;
        END IF;
        BEGIN
            SELECT sgt.gds_type_desc INTO VSSL_BL_ITEMS_POST_QUERY.P_GDS_TYPE_DESC FROM sea_goods_types sgt
             WHERE sgt.gds_type_cd = VSSL_BL_ITEMS_POST_QUERY.P_GDS_TYPE_CD;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                NULL;
        END;
        BEGIN
            SELECT pt.pkg_type_desc INTO VSSL_BL_ITEMS_POST_QUERY.P_PKG_TYPE_DESC FROM pkg_types pt
             WHERE pt.pkg_type_cd = VSSL_BL_ITEMS_POST_QUERY.P_PKG_TYPE_CD;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                NULL;
        END;
    END VSSL_BL_ITEMS_POST_QUERY;

    PROCEDURE VSSL_BL_ITEMS_CREATE_RECORD (P_PAGE_PK          IN     VARCHAR2,
                                           P_CURRENT_BL_SEQ   IN     NUMBER,
                                           P_BL_SEQ              OUT NUMBER,
                                           P_ITEM_BL_SEQ         OUT NUMBER,
                                           P_ITEM_BL_NO          OUT VARCHAR2,
                                           P_ITEM_GDS_DESC       OUT VARCHAR2,
                                           P_GDS_TYPE_CD      IN OUT NUMBER,
                                           P_PKG_TYPE_CD         OUT NUMBER,
                                           P_ITEM_MARK           OUT VARCHAR2,
                                           P_REGSTRD_QTY         OUT NUMBER,
                                           P_ACTL_QTY            OUT NUMBER,
                                           P_REGSTRD_WT          OUT NUMBER,
                                           P_ACTL_WGT            OUT NUMBER,
                                           P_STRG_LOC_CD      IN OUT NUMBER,
                                           P_DANGER_STA_CD    IN OUT NUMBER,
                                           P_STRG_LOC_LOCKED     OUT VARCHAR2)
    IS
        v_mfst vssl_mfsts%ROWTYPE := manifest(P_PAGE_PK);
        v_bl   vssl_bls%ROWTYPE := item_bl(v_mfst, P_CURRENT_BL_SEQ);
    BEGIN
        P_BL_SEQ := v_bl.bl_seq;
        P_ITEM_BL_SEQ := v_bl.bl_seq;
        P_ITEM_BL_NO := v_bl.bl_nbr;
        P_ITEM_GDS_DESC := v_bl.bl_shpmt_gnrl_desc;
        P_STRG_LOC_LOCKED := yn(v_mfst.mfst_type = 4);         -- SETUP_MNSFT_TYPE: type 4 not entrable
        IF v_mfst.mfst_type = 1 AND v_bl.strg_loc_cd IN (0, 1, 3, 4) THEN
            P_STRG_LOC_CD := v_bl.strg_loc_cd;
        END IF;
        -- the values of the BL's last item
        BEGIN
            SELECT vbi.gds_type_cd, vbi.item_gds_desc, vbi.pkg_type_cd, vbi.item_mark, vbi.regstrd_qty, vbi.actl_qty,
                   vbi.regstrd_wt, vbi.actl_wgt, vbi.strg_loc_cd, vbi.danger_sta_cd
              INTO VSSL_BL_ITEMS_CREATE_RECORD.P_GDS_TYPE_CD, VSSL_BL_ITEMS_CREATE_RECORD.P_ITEM_GDS_DESC, VSSL_BL_ITEMS_CREATE_RECORD.P_PKG_TYPE_CD, VSSL_BL_ITEMS_CREATE_RECORD.P_ITEM_MARK, VSSL_BL_ITEMS_CREATE_RECORD.P_REGSTRD_QTY, VSSL_BL_ITEMS_CREATE_RECORD.P_ACTL_QTY,
                   VSSL_BL_ITEMS_CREATE_RECORD.P_REGSTRD_WT, VSSL_BL_ITEMS_CREATE_RECORD.P_ACTL_WGT, VSSL_BL_ITEMS_CREATE_RECORD.P_STRG_LOC_CD, VSSL_BL_ITEMS_CREATE_RECORD.P_DANGER_STA_CD
              FROM vssl_bl_items vbi
             WHERE vbi.port_cd = v_mfst.port_cd AND vbi.mfst_type = v_mfst.mfst_type AND vbi.mfst_nbr = v_mfst.mfst_nbr
               AND vbi.mfst_dt = v_mfst.mfst_dt AND vbi.bl_seq = v_bl.bl_seq
               AND vbi.item_seq = (SELECT MAX(v2.item_seq) FROM vssl_bl_items v2
                                    WHERE v2.port_cd = vbi.port_cd AND v2.mfst_type = vbi.mfst_type
                                      AND v2.mfst_nbr = vbi.mfst_nbr AND v2.mfst_dt = vbi.mfst_dt
                                      AND v2.bl_seq = vbi.bl_seq);
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                NULL;                                          -- first item of the BL
        END;
        IF v_mfst.mfst_type = 4 THEN
            P_STRG_LOC_CD := 3;
        END IF;
    END VSSL_BL_ITEMS_CREATE_RECORD;

    PROCEDURE BL_ITEMS_NEW_RECORD_INSTANCE (P_PAGE_PK            IN     VARCHAR2,
                                            P_BL_SEQ             IN     NUMBER,
                                            P_ITEM_SEQ           IN     NUMBER,
                                            P_ACTL_WGT           IN     NUMBER,
                                            P_VARIANCE_QTY       IN     NUMBER,
                                            P_VARIANCE_WT        IN     NUMBER,
                                            P_VARIANCE_STA_CD    IN     NUMBER,
                                            V_USR_TYPE           IN     NUMBER,
                                            P_SHPG_AGNT_NBR      IN     NUMBER,
                                            P_INSERT_ALLOWED        OUT VARCHAR2,
                                            P_UPDATE_ALLOWED        OUT VARCHAR2,
                                            P_DELETE_ALLOWED        OUT VARCHAR2,
                                            P_CNTNR_SEQ_LOCKED      OUT VARCHAR2,
                                            P_ITEM_WT               OUT NUMBER)
    IS
        v_mfst vssl_mfsts%ROWTYPE := manifest(P_PAGE_PK);
        v_bl   vssl_bls%ROWTYPE := item_bl(v_mfst, P_BL_SEQ);
        f      t_flags;
        v_open BOOLEAN := v_bl.bl_stg_cd IN (2, 3, 6) AND v_bl.bl_sta_cd IN (0, 1, 21);
        v_dlvy NUMBER := 0;
    BEGIN
        set_flags(f, TRUE, TRUE, TRUE);
        P_ITEM_WT := CASE WHEN P_ITEM_SEQ IS NULL THEN 0 ELSE NVL(P_ACTL_WGT, 0) END;   -- :GLOBAL.ITEM_WT
        P_CNTNR_SEQ_LOCKED := yn(NVL(v_bl.bl_cntnrs_qty, 0) <= 0);
        IF V_USR_TYPE = 3 THEN                                 -- جهة خارية . وكيل شحن
            IF P_SHPG_AGNT_NBR <> v_mfst.shpg_agnt_nbr THEN
                IF v_open AND P_SHPG_AGNT_NBR = v_bl.shpg_agnt_nbr THEN
                    set_flags(f, TRUE, TRUE, v_bl.bl_stg_cd <> 6);
                ELSE
                    set_flags(f, TRUE, FALSE, FALSE);
                END IF;
            ELSIF NOT v_open THEN
                set_flags(f, TRUE, FALSE, FALSE);
            END IF;
        ELSIF v_bl.bl_stg_cd = 5 OR v_bl.bl_sta_cd NOT IN (0, 1, 21) THEN
            set_flags(f, TRUE, FALSE, FALSE);
        END IF;
        IF v_bl.dcltn_isn IS NOT NULL OR v_bl.stats_dcltn_isn IS NOT NULL THEN
            IF v_bl.bl_stg_cd = 8 THEN
                set_flags(f, TRUE, TRUE, TRUE);
            ELSE
                set_flags(f, FALSE, FALSE, FALSE);
            END IF;
        END IF;
        IF P_VARIANCE_QTY IS NOT NULL OR P_VARIANCE_WT IS NOT NULL OR P_VARIANCE_STA_CD IS NOT NULL THEN
            f.upd := FALSE;
            f.del := FALSE;
        END IF;
        IF v_mfst.mfst_type = 1 THEN                           -- VSSL_BLS.DLVY_EDI_PENDING of the BL
            SELECT COUNT(1) INTO v_dlvy FROM dual
             WHERE EXISTS (SELECT 1 FROM sea_dlvy_items sdi, sea_dlvy_orders sdo
                            WHERE sdi.mfst_port_cd = v_mfst.port_cd AND sdi.mfst_type = v_mfst.mfst_type
                              AND sdi.mfst_nbr = v_mfst.mfst_nbr AND sdi.mfst_dt = v_mfst.mfst_dt
                              AND sdi.bl_seq = BL_ITEMS_NEW_RECORD_INSTANCE.P_BL_SEQ
                              AND sdo.port_cd = sdi.port_cd AND sdo.shpg_agnt_nbr = sdi.shpg_agnt_nbr
                              AND sdo.do_nbr = sdi.do_nbr AND sdo.do_iss_dt = sdi.do_iss_dt AND sdo.edi_sta_cd = 4);
        END IF;
        IF edi_query_only(v_mfst, V_USR_TYPE) OR (v_mfst.mfst_type = 1 AND v_bl.edi_sta_cd = 4) OR v_dlvy > 0 THEN
            set_flags(f, FALSE, FALSE, FALSE);
        END IF;
        P_INSERT_ALLOWED := yn(f.ins);
        P_UPDATE_ALLOWED := yn(f.upd);
        P_DELETE_ALLOWED := yn(f.del);
    END BL_ITEMS_NEW_RECORD_INSTANCE;

    -- =========================================================================
    -- BLOCK VSSL_BL_ITEMS  -  items (navigation order)
    -- =========================================================================
    FUNCTION ITEM_SEQ_VALIDATION (P_PAGE_PK IN VARCHAR2,
                                  P_BL_SEQ  IN NUMBER)
       RETURN VARCHAR2
    IS
        v_mfst  vssl_mfsts%ROWTYPE := manifest(P_PAGE_PK);
        v_bl    vssl_bls%ROWTYPE := bl_row(v_mfst, P_BL_SEQ);
        v_items NUMBER;
    BEGIN
        -- Forms: the record number of the new item > BL_TOT_ITEMS; APEX: the BL's items + this one
        SELECT COUNT(*) + 1 INTO v_items FROM vssl_bl_items vbi
         WHERE vbi.port_cd = v_mfst.port_cd AND vbi.mfst_type = v_mfst.mfst_type AND vbi.mfst_nbr = v_mfst.mfst_nbr
           AND vbi.mfst_dt = v_mfst.mfst_dt AND vbi.bl_seq = ITEM_SEQ_VALIDATION.P_BL_SEQ;
        RETURN CASE WHEN v_items > v_bl.bl_tot_items THEN msg(900) END;
    END ITEM_SEQ_VALIDATION;

    FUNCTION GDS_TYPE_CD_VALIDATION (P_PAGE_PK     IN VARCHAR2,
                                     P_BL_SEQ      IN NUMBER,
                                     P_ITEM_SEQ    IN NUMBER,
                                     P_GDS_TYPE_CD IN NUMBER,
                                     P_ITEM_MARK   IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_stat sea_goods_types.gds_type_stat%TYPE;
    BEGIN
        IF P_GDS_TYPE_CD IS NULL THEN
            RETURN NULL;
        END IF;
        BEGIN
            SELECT sgt.gds_type_stat INTO v_stat FROM sea_goods_types sgt
             WHERE sgt.gds_type_cd = GDS_TYPE_CD_VALIDATION.P_GDS_TYPE_CD;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                RETURN c_msg_goods_unknown;
        END;
        IF v_stat <> 1 THEN
            RETURN msg(296);
        END IF;
        IF item_mark_duplicate(manifest(P_PAGE_PK), P_BL_SEQ, P_ITEM_SEQ, P_GDS_TYPE_CD, P_ITEM_MARK) THEN
            RETURN msg(891);
        END IF;
        RETURN NULL;
    END GDS_TYPE_CD_VALIDATION;

    PROCEDURE GDS_TYPE_WHEN_VALIDATE_ITEM (P_PAGE_PK       IN     VARCHAR2,
                                           P_BL_SEQ        IN     NUMBER,
                                           P_GDS_TYPE_CD   IN     NUMBER,
                                           P_GDS_TYPE_DESC    OUT VARCHAR2,
                                           P_MARK_REQUIRED    OUT VARCHAR2,
                                           P_PKG_TYPE_CD   IN OUT NUMBER,
                                           P_PKG_TYPE_DESC IN OUT VARCHAR2,
                                           P_ACTL_QTY      IN OUT NUMBER,
                                           P_REGSTRD_QTY   IN OUT NUMBER)
    IS
        v_req sea_goods_types.mark_req%TYPE;
        v_bl  vssl_bls%ROWTYPE := bl_row(manifest(P_PAGE_PK), P_BL_SEQ);
    BEGIN
        P_MARK_REQUIRED := 'N';
        SELECT sgt.gds_type_desc, sgt.mark_req INTO GDS_TYPE_WHEN_VALIDATE_ITEM.P_GDS_TYPE_DESC, v_req FROM sea_goods_types sgt
         WHERE sgt.gds_type_cd = GDS_TYPE_WHEN_VALIDATE_ITEM.P_GDS_TYPE_CD;
        -- a goods type with a chassis / mark outside the transshipment yards: one unit per item
        IF v_req = 1 AND v_bl.strg_loc_cd NOT IN (3, 5) THEN
            P_PKG_TYPE_CD := 2;
            P_PKG_TYPE_DESC := c_msg_unit;
            P_ACTL_QTY := 1;
            P_REGSTRD_QTY := 1;
            P_MARK_REQUIRED := 'Y';                            -- ITEM_MARK required; PKG / QTY locked; SH_COUNT shown
        END IF;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            NULL;
    END GDS_TYPE_WHEN_VALIDATE_ITEM;

    FUNCTION PKG_TYPE_CD_VALIDATION (P_PKG_TYPE_CD IN NUMBER)
       RETURN VARCHAR2
    IS
        v_status pkg_types.pkg_type_status%TYPE;
    BEGIN
        IF P_PKG_TYPE_CD IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT pt.pkg_type_status INTO v_status FROM pkg_types pt WHERE pt.pkg_type_cd = PKG_TYPE_CD_VALIDATION.P_PKG_TYPE_CD;
        RETURN CASE WHEN v_status <> 1 THEN msg(297) END;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN c_msg_pkg_unknown;
    END PKG_TYPE_CD_VALIDATION;

    PROCEDURE PKG_TYPE_WHEN_VALIDATE_ITEM (P_PKG_TYPE_CD   IN     NUMBER,
                                           P_PKG_TYPE_DESC    OUT VARCHAR2)
    IS
    BEGIN
        SELECT pt.pkg_type_desc INTO PKG_TYPE_WHEN_VALIDATE_ITEM.P_PKG_TYPE_DESC FROM pkg_types pt
         WHERE pt.pkg_type_cd = PKG_TYPE_WHEN_VALIDATE_ITEM.P_PKG_TYPE_CD;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            NULL;
    END PKG_TYPE_WHEN_VALIDATE_ITEM;

    FUNCTION ITEMS_CNTNR_SEQ_VALIDATION (P_PAGE_PK   IN VARCHAR2,
                                         P_BL_SEQ    IN NUMBER,
                                         P_ITEM_SEQ  IN NUMBER,
                                         P_CNTNR_SEQ IN NUMBER)
       RETURN VARCHAR2
    IS
        v_mfst  vssl_mfsts%ROWTYPE := manifest(P_PAGE_PK);
        v_bl    vssl_bls%ROWTYPE := bl_row(v_mfst, P_BL_SEQ);
        v_count NUMBER;
        v_owner NUMBER;
        v_shpmt NUMBER;
        v_loc   NUMBER;
        v_tot   NUMBER;
        v_cnt   NUMBER;
    BEGIN
        IF v_mfst.mfst_type = 1 THEN
            IF v_bl.shpmt_type_cd IN (1, 2, 3, 8) AND NVL(P_CNTNR_SEQ, 0) < 1 THEN
                RETURN msg(905);
            END IF;
            IF v_bl.shpmt_type_cd = 2 THEN                     -- one container per BL (LCL)
                SELECT COUNT(vbi.cntnr_seq) INTO v_count FROM vssl_bl_items vbi
                 WHERE vbi.port_cd = v_mfst.port_cd AND vbi.mfst_type = v_mfst.mfst_type AND vbi.mfst_nbr = v_mfst.mfst_nbr
                   AND vbi.mfst_dt = v_mfst.mfst_dt AND vbi.bl_seq = ITEMS_CNTNR_SEQ_VALIDATION.P_BL_SEQ
                   AND vbi.item_seq <> ITEMS_CNTNR_SEQ_VALIDATION.P_ITEM_SEQ
                   AND vbi.cntnr_seq <> ITEMS_CNTNR_SEQ_VALIDATION.P_CNTNR_SEQ;
                IF v_count > 0 THEN
                    RETURN msg(910);
                END IF;
            ELSIF v_bl.shpmt_type_cd = 3 THEN                  -- PCL: one container, one owner
                SELECT COUNT(vbi.cntnr_seq) INTO v_count FROM vssl_bl_items vbi
                 WHERE vbi.port_cd = v_mfst.port_cd AND vbi.mfst_type = v_mfst.mfst_type AND vbi.mfst_nbr = v_mfst.mfst_nbr
                   AND vbi.mfst_dt = v_mfst.mfst_dt AND vbi.bl_seq = ITEMS_CNTNR_SEQ_VALIDATION.P_BL_SEQ
                   AND vbi.cntnr_seq <> ITEMS_CNTNR_SEQ_VALIDATION.P_CNTNR_SEQ;
                IF v_count > 0 THEN
                    RETURN msg(910);
                END IF;
                SELECT NVL(MAX(bl.owner_nbr), 0) INTO v_owner FROM vssl_bls bl, vssl_bl_items item
                 WHERE bl.port_cd = item.port_cd AND bl.mfst_type = item.mfst_type AND bl.mfst_nbr = item.mfst_nbr
                   AND bl.mfst_dt = item.mfst_dt AND bl.bl_seq = item.bl_seq AND bl.port_cd = v_mfst.port_cd
                   AND bl.mfst_type = v_mfst.mfst_type AND bl.mfst_nbr = v_mfst.mfst_nbr AND bl.mfst_dt = v_mfst.mfst_dt
                   AND item.cntnr_seq = ITEMS_CNTNR_SEQ_VALIDATION.P_CNTNR_SEQ AND ROWNUM = 1;
                IF v_owner <> 0 AND v_bl.owner_nbr <> v_owner THEN
                    RETURN msg(915);
                END IF;
            ELSIF v_bl.shpmt_type_cd = 8 THEN                  -- empty containers: each container once in the BL
                SELECT COUNT(vbi.cntnr_seq) INTO v_count FROM vssl_bl_items vbi
                 WHERE vbi.port_cd = v_mfst.port_cd AND vbi.mfst_type = v_mfst.mfst_type AND vbi.mfst_nbr = v_mfst.mfst_nbr
                   AND vbi.mfst_dt = v_mfst.mfst_dt AND vbi.bl_seq = ITEMS_CNTNR_SEQ_VALIDATION.P_BL_SEQ
                   AND vbi.cntnr_seq = ITEMS_CNTNR_SEQ_VALIDATION.P_CNTNR_SEQ;
                IF v_count > 0 THEN
                    RETURN msg(920);
                END IF;
            ELSIF v_bl.shpmt_type_cd IN (4, 6, 9) AND P_CNTNR_SEQ IS NOT NULL THEN
                RETURN msg(925);
            END IF;
            IF P_CNTNR_SEQ IS NOT NULL THEN
                SELECT vc.shpmt_type_cd, vc.strg_loc_cd INTO v_shpmt, v_loc FROM vssl_cntnrs vc
                 WHERE vc.port_cd = v_mfst.port_cd AND vc.mfst_type = v_mfst.mfst_type AND vc.mfst_nbr = v_mfst.mfst_nbr
                   AND vc.mfst_dt = v_mfst.mfst_dt AND vc.cntnr_seq = ITEMS_CNTNR_SEQ_VALIDATION.P_CNTNR_SEQ;
                IF v_bl.shpmt_type_cd <> v_shpmt THEN
                    RETURN msg(930);
                END IF;
                IF v_bl.strg_loc_cd IN (0, 1, 3, 4) AND v_loc IN (0, 1, 3, 4) THEN
                    IF v_bl.strg_loc_cd <> v_loc THEN
                        RETURN msg(298);
                    END IF;
                ELSIF (v_bl.strg_loc_cd = 2 AND v_loc NOT IN (0, 1, 2)) OR (v_bl.strg_loc_cd = 5 AND v_loc NOT IN (0, 3, 5))
                      OR (v_loc = 2 AND v_bl.strg_loc_cd NOT IN (0, 1, 2)) OR (v_loc = 5 AND v_bl.strg_loc_cd NOT IN (0, 3, 5)) THEN
                    RETURN msg(299);
                END IF;
            END IF;
        END IF;
        IF P_CNTNR_SEQ IS NOT NULL THEN
            SELECT SUM(vbi.actl_wgt) INTO v_tot FROM vssl_bl_items vbi
             WHERE vbi.port_cd = v_mfst.port_cd AND vbi.mfst_type = v_mfst.mfst_type AND vbi.mfst_nbr = v_mfst.mfst_nbr
               AND vbi.mfst_dt = v_mfst.mfst_dt AND vbi.cntnr_seq = ITEMS_CNTNR_SEQ_VALIDATION.P_CNTNR_SEQ;
            SELECT SUM(vc.goods_wt) INTO v_cnt FROM vssl_cntnrs vc
             WHERE vc.port_cd = v_mfst.port_cd AND vc.mfst_type = v_mfst.mfst_type AND vc.mfst_nbr = v_mfst.mfst_nbr
               AND vc.mfst_dt = v_mfst.mfst_dt AND vc.cntnr_seq = ITEMS_CNTNR_SEQ_VALIDATION.P_CNTNR_SEQ;
            IF v_cnt IS NULL THEN
                RETURN msg(945);                               -- no container with this sequence
            ELSIF v_cnt <= 0 THEN
                RETURN msg(935);
            ELSIF v_tot >= v_cnt THEN
                RETURN msg(940);
            END IF;
        END IF;
        RETURN NULL;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN msg(945);
    END ITEMS_CNTNR_SEQ_VALIDATION;

    PROCEDURE ITEMS_CNTNR_VALIDATE_ITEM (P_PAGE_PK            IN     VARCHAR2,
                                         P_BL_SEQ             IN     NUMBER,
                                         P_CNTNR_SEQ          IN     NUMBER,
                                         P_L_VC_CNTNR_MRK        OUT VARCHAR2,
                                         P_L_VC_CNTNR_TYPE_CD    OUT NUMBER,
                                         P_L_CNTT_CNTNR_TYPE     OUT VARCHAR2,
                                         P_L_VC_SHPG_AGNT_NBR    OUT NUMBER,
                                         P_STRG_LOC_CD        IN OUT NUMBER,
                                         P_STRG_LOC_LOCKED       OUT VARCHAR2)
    IS
        v_mfst vssl_mfsts%ROWTYPE := manifest(P_PAGE_PK);
        v_bl   vssl_bls%ROWTYPE := bl_row(v_mfst, P_BL_SEQ);
        v_loc  NUMBER;
    BEGIN
        P_STRG_LOC_LOCKED := 'N';
        SELECT l_vc.cntnr_mrk, l_vc.cntnr_type_cd, l_cntt.cntnr_type, l_vc.shpg_agnt_nbr, l_vc.strg_loc_cd
          INTO ITEMS_CNTNR_VALIDATE_ITEM.P_L_VC_CNTNR_MRK, ITEMS_CNTNR_VALIDATE_ITEM.P_L_VC_CNTNR_TYPE_CD, ITEMS_CNTNR_VALIDATE_ITEM.P_L_CNTT_CNTNR_TYPE, ITEMS_CNTNR_VALIDATE_ITEM.P_L_VC_SHPG_AGNT_NBR, v_loc
          FROM vssl_cntnrs l_vc, cntnr_types l_cntt
         WHERE l_vc.port_cd = v_mfst.port_cd AND l_vc.mfst_nbr = v_mfst.mfst_nbr AND l_vc.mfst_type = v_mfst.mfst_type
           AND l_vc.mfst_dt = v_mfst.mfst_dt AND l_vc.cntnr_seq = ITEMS_CNTNR_VALIDATE_ITEM.P_CNTNR_SEQ
           AND l_cntt.cntnr_type_cd (+) = l_vc.cntnr_type_cd;
        -- partial storage (2 / 5) of the BL or the container: the item takes the container's storage location
        IF v_mfst.mfst_type = 1 AND NOT (v_bl.strg_loc_cd IN (0, 1, 3, 4) AND v_loc IN (0, 1, 3, 4))
           AND (v_bl.strg_loc_cd IN (2, 5) OR v_loc IN (2, 5)) THEN
            P_STRG_LOC_CD := v_loc;
            P_STRG_LOC_LOCKED := 'Y';
        END IF;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            NULL;                                              -- ITEMS_CNTNR_SEQ_VALIDATION reports 18-945
    END ITEMS_CNTNR_VALIDATE_ITEM;

    PROCEDURE CNTNR_MRK_WHEN_VALIDATE_ITEM (P_PAGE_PK            IN     VARCHAR2,
                                            P_L_VC_CNTNR_MRK     IN     VARCHAR2,
                                            P_CNTNR_SEQ          IN OUT NUMBER,
                                            P_L_VC_CNTNR_TYPE_CD    OUT NUMBER,
                                            P_L_CNTT_CNTNR_TYPE     OUT VARCHAR2)
    IS
        v_mfst vssl_mfsts%ROWTYPE;
    BEGIN
        IF P_L_VC_CNTNR_MRK IS NULL THEN
            RETURN;
        END IF;
        v_mfst := manifest(P_PAGE_PK);
        SELECT vc.cntnr_seq, vc.cntnr_type_cd, ct.cntnr_type INTO CNTNR_MRK_WHEN_VALIDATE_ITEM.P_CNTNR_SEQ, CNTNR_MRK_WHEN_VALIDATE_ITEM.P_L_VC_CNTNR_TYPE_CD, CNTNR_MRK_WHEN_VALIDATE_ITEM.P_L_CNTT_CNTNR_TYPE
          FROM vssl_cntnrs vc, cntnr_types ct
         WHERE vc.cntnr_type_cd = ct.cntnr_type_cd AND vc.port_cd = v_mfst.port_cd AND vc.mfst_type = v_mfst.mfst_type
           AND vc.mfst_nbr = v_mfst.mfst_nbr AND vc.mfst_dt = v_mfst.mfst_dt
           AND vc.cntnr_mrk = CNTNR_MRK_WHEN_VALIDATE_ITEM.P_L_VC_CNTNR_MRK;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 975);
    END CNTNR_MRK_WHEN_VALIDATE_ITEM;

    FUNCTION REGSTRD_QTY_VALIDATION (P_REGSTRD_QTY IN NUMBER)
       RETURN VARCHAR2
    IS
    BEGIN
        IF P_REGSTRD_QTY <= 0 THEN
            RETURN c_msg_qty_zero;
        ELSIF P_REGSTRD_QTY <> TRUNC(P_REGSTRD_QTY) THEN
            RETURN invalid('كميـــة مسجلــــة');               -- Forms: decimals -> FTF
        END IF;
        RETURN NULL;
    END REGSTRD_QTY_VALIDATION;

    PROCEDURE REGSTRD_QTY_VALIDATE_ITEM (P_REGSTRD_QTY IN     NUMBER,
                                         P_ACTL_QTY       OUT NUMBER,
                                         P_QTY_BALC       OUT NUMBER)
    IS
    BEGIN
        P_ACTL_QTY := P_REGSTRD_QTY;
        P_QTY_BALC := P_REGSTRD_QTY;
    END REGSTRD_QTY_VALIDATE_ITEM;

    FUNCTION ACTL_QTY_VALIDATION (P_PAGE_PK  IN VARCHAR2,
                                  P_BL_SEQ   IN NUMBER,
                                  P_ITEM_SEQ IN NUMBER,
                                  P_ACTL_QTY IN NUMBER)
       RETURN VARCHAR2
    IS
        v_mfst vssl_mfsts%ROWTYPE;
        v_qty  NUMBER;
        v_wt   NUMBER;
    BEGIN
        IF P_ACTL_QTY <= 0 OR P_ACTL_QTY <> TRUNC(P_ACTL_QTY) THEN
            RETURN invalid('كميـة فعليــة');
        END IF;
        v_mfst := manifest(P_PAGE_PK);
        IF v_mfst.mfst_type = 2 THEN
            item_entries(v_mfst, P_BL_SEQ, P_ITEM_SEQ, v_qty, v_wt);
            IF P_ACTL_QTY < v_qty THEN
                RETURN msg(301);
            END IF;
        END IF;
        RETURN NULL;
    END ACTL_QTY_VALIDATION;

    FUNCTION REGSTRD_WT_VALIDATION (P_REGSTRD_WT IN NUMBER)
       RETURN VARCHAR2
    IS
    BEGIN
        RETURN CASE WHEN P_REGSTRD_WT <= 0 THEN c_msg_wt_zero END;
    END REGSTRD_WT_VALIDATION;

    PROCEDURE REGSTRD_WT_VALIDATE_ITEM (P_REGSTRD_WT IN     NUMBER,
                                        P_ACTL_WGT      OUT NUMBER,
                                        P_WT_BALC       OUT NUMBER)
    IS
    BEGIN
        P_ACTL_WGT := P_REGSTRD_WT;
        P_WT_BALC := P_REGSTRD_WT;
    END REGSTRD_WT_VALIDATE_ITEM;

    FUNCTION ACTL_WGT_VALIDATION (P_PAGE_PK   IN VARCHAR2,
                                  P_BL_SEQ    IN NUMBER,
                                  P_ITEM_SEQ  IN NUMBER,
                                  P_CNTNR_SEQ IN NUMBER,
                                  P_ACTL_WGT  IN NUMBER,
                                  P_ITEM_WT   IN NUMBER)
       RETURN VARCHAR2
    IS
        v_mfst vssl_mfsts%ROWTYPE;
        v_bl   vssl_bls%ROWTYPE;
        v_tot  NUMBER;
        v_cnt  NUMBER;
        v_qty  NUMBER;
        v_wt   NUMBER;
    BEGIN
        IF P_ACTL_WGT IS NULL THEN
            RETURN NULL;
        END IF;
        IF P_ACTL_WGT <= 0 THEN
            RETURN invalid('الوزن الفعلي');
        END IF;
        v_mfst := manifest(P_PAGE_PK);
        v_bl := bl_row(v_mfst, P_BL_SEQ);
        SELECT NVL(SUM(vbi.actl_wgt), 0) INTO v_tot FROM vssl_bl_items vbi
         WHERE vbi.port_cd = v_mfst.port_cd AND vbi.mfst_type = v_mfst.mfst_type AND vbi.mfst_nbr = v_mfst.mfst_nbr
           AND vbi.mfst_dt = v_mfst.mfst_dt AND vbi.bl_seq = ACTL_WGT_VALIDATION.P_BL_SEQ
           AND (ACTL_WGT_VALIDATION.P_ITEM_SEQ IS NULL OR vbi.item_seq <> ACTL_WGT_VALIDATION.P_ITEM_SEQ);
        -- SUGGESTION: Forms leaves the current item out of the sum and subtracts :GLOBAL.ITEM_WT (its stored weight)
        -- once more; kept as written.
        IF v_tot - NVL(P_ITEM_WT, 0) + P_ACTL_WGT > v_bl.bl_tot_kg_wgt THEN
            RETURN c_msg_items_weight || c_msg_weight_left || NVL(v_bl.bl_tot_kg_wgt - v_tot + NVL(P_ITEM_WT, 0), 0);
        END IF;
        IF P_CNTNR_SEQ IS NOT NULL THEN
            SELECT NVL(SUM(vc.goods_wt), 0) INTO v_cnt FROM vssl_cntnrs vc
             WHERE vc.port_cd = v_mfst.port_cd AND vc.mfst_type = v_mfst.mfst_type AND vc.mfst_nbr = v_mfst.mfst_nbr
               AND vc.mfst_dt = v_mfst.mfst_dt AND vc.cntnr_seq = ACTL_WGT_VALIDATION.P_CNTNR_SEQ;
            IF v_cnt <= 0 THEN
                RETURN msg(935);
            END IF;
        END IF;
        IF v_mfst.mfst_type = 2 THEN
            item_entries(v_mfst, P_BL_SEQ, P_ITEM_SEQ, v_qty, v_wt);
            IF P_ACTL_WGT < v_wt THEN
                RETURN msg(302);
            END IF;
        END IF;
        RETURN NULL;
    END ACTL_WGT_VALIDATION;

    FUNCTION ITEMS_STRG_LOC_CD_VALIDATION (P_PAGE_PK     IN VARCHAR2,
                                           P_BL_SEQ      IN NUMBER,
                                           P_STRG_LOC_CD IN NUMBER)
       RETURN VARCHAR2
    IS
        v_mfst vssl_mfsts%ROWTYPE := manifest(P_PAGE_PK);
        v_bl   vssl_bls%ROWTYPE;
    BEGIN
        IF v_mfst.mfst_type <> 1 THEN
            RETURN NULL;
        END IF;
        v_bl := bl_row(v_mfst, P_BL_SEQ);
        RETURN CASE
                   WHEN v_bl.strg_loc_cd = 0 AND P_STRG_LOC_CD <> 0 THEN msg(955)
                   WHEN v_bl.strg_loc_cd = 1 AND P_STRG_LOC_CD <> 1 THEN msg(960)
                   WHEN v_bl.strg_loc_cd = 3 AND P_STRG_LOC_CD <> 3 THEN msg(965)
                   WHEN v_bl.strg_loc_cd = 4 AND P_STRG_LOC_CD <> 4 THEN c_msg_transit_items
                   WHEN v_bl.strg_loc_cd = 2 AND P_STRG_LOC_CD NOT IN (0, 1) THEN msg(970)
                   WHEN v_bl.strg_loc_cd = 5 AND P_STRG_LOC_CD NOT IN (0, 3) THEN c_msg_transship_items
               END;
    END ITEMS_STRG_LOC_CD_VALIDATION;

    -- =========================================================================
    -- BLOCK VSSL_BL_ITEMS  -  DML
    -- =========================================================================
    PROCEDURE VSSL_BL_ITEMS_PRE_INSERT (P_PAGE_PK      IN     VARCHAR2,
                                        P_BL_SEQ       IN     NUMBER,
                                        P_GDS_TYPE_CD  IN     NUMBER,
                                        P_ITEM_MARK    IN     VARCHAR2,
                                        P_STRG_LOC_CD  IN     NUMBER,
                                        P_ITEM_SEQ     IN OUT NUMBER,
                                        P_DEST_PORT_CD IN OUT VARCHAR2,
                                        P_CURR_PORT_CD IN     NUMBER)
    IS
        v_mfst vssl_mfsts%ROWTYPE := manifest(P_PAGE_PK);
    BEGIN
        IF item_mark_duplicate(v_mfst, P_BL_SEQ, P_ITEM_SEQ, P_GDS_TYPE_CD, P_ITEM_MARK) THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 891);
        END IF;
        FORMS_APX.CHECK_ERROR(ITEMS_STRG_LOC_CD_VALIDATION(P_PAGE_PK, P_BL_SEQ, P_STRG_LOC_CD));   -- PU CHK_BL_STRG
        IF v_mfst.port_cd <> P_CURR_PORT_CD THEN
            P_DEST_PORT_CD := TO_CHAR(P_CURR_PORT_CD);
        END IF;
        SELECT NVL(MAX(vbi.item_seq) + 1, 1) INTO VSSL_BL_ITEMS_PRE_INSERT.P_ITEM_SEQ FROM vssl_bl_items vbi
         WHERE vbi.port_cd = v_mfst.port_cd AND vbi.mfst_type = v_mfst.mfst_type AND vbi.mfst_nbr = v_mfst.mfst_nbr
           AND vbi.mfst_dt = v_mfst.mfst_dt AND vbi.bl_seq = VSSL_BL_ITEMS_PRE_INSERT.P_BL_SEQ;
        enable_mafame(v_mfst);
    END VSSL_BL_ITEMS_PRE_INSERT;

    PROCEDURE VSSL_BL_ITEMS_PRE_UPDATE (P_PAGE_PK      IN VARCHAR2,
                                        P_ROW_ID       IN VARCHAR2,
                                        P_BL_SEQ       IN NUMBER,
                                        P_ITEM_SEQ     IN NUMBER,
                                        P_CNTNR_SEQ    IN NUMBER,
                                        P_GDS_TYPE_CD  IN NUMBER,
                                        P_ITEM_MARK    IN VARCHAR2,
                                        P_REGSTRD_QTY  IN NUMBER,
                                        P_REGSTRD_WT   IN NUMBER,
                                        P_CURR_PORT_CD IN NUMBER)
    IS
        v_mfst    vssl_mfsts%ROWTYPE := manifest(P_PAGE_PK);
        v_old_qty NUMBER;
        v_old_wt  NUMBER;
    BEGIN
        -- GET_ITEM_PROPERTY('REGSTRD_QTY' / 'REGSTRD_WT', DATABASE_VALUE)
        SELECT vbi.regstrd_qty, vbi.regstrd_wt INTO v_old_qty, v_old_wt FROM vssl_bl_items vbi
         WHERE vbi.ROWID = CHARTOROWID(VSSL_BL_ITEMS_PRE_UPDATE.P_ROW_ID);
        IF v_old_qty <> P_REGSTRD_QTY THEN
            correct_item_qty(v_mfst, P_BL_SEQ, P_ITEM_SEQ, P_REGSTRD_QTY - v_old_qty, P_CURR_PORT_CD);
        END IF;
        IF v_old_wt <> P_REGSTRD_WT THEN
            correct_item_wt(v_mfst, P_BL_SEQ, P_ITEM_SEQ, P_CNTNR_SEQ, P_REGSTRD_WT - v_old_wt, P_CURR_PORT_CD);
        END IF;
        IF item_mark_duplicate(v_mfst, P_BL_SEQ, P_ITEM_SEQ, P_GDS_TYPE_CD, P_ITEM_MARK) THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 891);
        END IF;
        enable_mafame(v_mfst);
        -- the CHOSEN_FUN branches (CRCT_ITEM_QTY, CRCT_ITEM_WT, CHNG_ITEM_CNTNR, CRCT_CHASIH, SUP_CHNG_*) = phase 2
    END VSSL_BL_ITEMS_PRE_UPDATE;

    PROCEDURE VSSL_BL_ITEMS_POST_UPDATE
    IS
    BEGIN
        sea_shpmt.disable_mafame;
        IF db_journal.is_journaling_on THEN
            db_journal.journaling_off;
        END IF;
    EXCEPTION
        WHEN OTHERS THEN
            NULL;
    END VSSL_BL_ITEMS_POST_UPDATE;

    PROCEDURE VSSL_BL_ITEMS_PRE_DELETE (P_PAGE_PK  IN VARCHAR2,
                                        P_BL_SEQ   IN NUMBER,
                                        P_ITEM_SEQ IN NUMBER)
    IS
        v_mfst  vssl_mfsts%ROWTYPE := manifest(P_PAGE_PK);
        v_count NUMBER;
    BEGIN
        SELECT COUNT(1) INTO v_count FROM dual
         WHERE EXISTS (SELECT 1 FROM bl_item_entries bie
                        WHERE bie.port_cd = v_mfst.port_cd AND bie.mfst_type = v_mfst.mfst_type
                          AND bie.mfst_nbr = v_mfst.mfst_nbr AND bie.mfst_dt = v_mfst.mfst_dt
                          AND bie.bl_seq = VSSL_BL_ITEMS_PRE_DELETE.P_BL_SEQ
                          AND bie.item_seq = VSSL_BL_ITEMS_PRE_DELETE.P_ITEM_SEQ);
        IF v_count > 0 THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 397);
        END IF;
        enable_mafame(v_mfst);
    END VSSL_BL_ITEMS_PRE_DELETE;

    -- =========================================================================
    -- BLOCK BL_OWNER  -  query, record
    -- =========================================================================
    PROCEDURE BL_OWNER_POST_QUERY (P_PAGE_PK          IN     VARCHAR2,
                                   P_OWNER_NBR        IN     NUMBER,
                                   P_IMPR_NBR         IN     NUMBER,
                                   P_FP_CTRY_CD       IN     NUMBER,
                                   P_FP_PORT_CD       IN     VARCHAR2,
                                   P_FP_PORT_TYPE_CD  IN     VARCHAR2,
                                   P_CTRY_CD          IN     NUMBER,
                                   P_CITY_CD          IN     NUMBER,
                                   P_ARBC_IMPR_NAME      OUT VARCHAR2,
                                   P_CRTY_ARBC_NAME      OUT VARCHAR2,
                                   P_FP_PORT_ENG_NAME    OUT VARCHAR2,
                                   P_CITY_ARB_NAME       OUT VARCHAR2,
                                   P_BLS_COUNT           OUT NUMBER)
    IS
        v_mfst vssl_mfsts%ROWTYPE := manifest(P_PAGE_PK);
    BEGIN
        OWNER_IMPR_WHEN_VALIDATE_ITEM(P_PAGE_PK, P_IMPR_NBR, P_ARBC_IMPR_NAME);        -- CGFK$QRY_BL_OWNER_BO_IMP_FK
        P_CRTY_ARBC_NAME := country_name(P_FP_CTRY_CD);
        IF P_FP_PORT_CD IS NOT NULL THEN
            P_FP_PORT_ENG_NAME := foreign_port_name(P_FP_CTRY_CD, P_FP_PORT_CD, P_FP_PORT_TYPE_CD);
        END IF;
        IF P_CITY_CD IS NOT NULL THEN                          -- CGFK$QRY_BL_OWNER_BO_CT_FK (18-282 when missing)
            BEGIN
                SELECT l_ct2.city_arb_name INTO BL_OWNER_POST_QUERY.P_CITY_ARB_NAME FROM cities l_ct2
                 WHERE l_ct2.city_cd = BL_OWNER_POST_QUERY.P_CITY_CD AND l_ct2.ctry_cd = BL_OWNER_POST_QUERY.P_CTRY_CD;
            EXCEPTION
                WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
                    NULL;
            END;
        END IF;
        -- PRE-UPDATE: the owner has BLs -> confirmation 18-283 before saving
        SELECT COUNT(*) INTO BL_OWNER_POST_QUERY.P_BLS_COUNT FROM vssl_bls vb
         WHERE vb.port_cd = v_mfst.port_cd AND vb.mfst_type = v_mfst.mfst_type AND vb.mfst_nbr = v_mfst.mfst_nbr
           AND vb.mfst_dt = v_mfst.mfst_dt AND vb.owner_nbr = BL_OWNER_POST_QUERY.P_OWNER_NBR;
    END BL_OWNER_POST_QUERY;

    PROCEDURE BL_OWNER_NEW_RECORD_INSTANCE (P_PAGE_PK          IN     VARCHAR2,
                                            P_CURRENT_BL_SEQ   IN     NUMBER,
                                            P_OWNER_NBR        IN     NUMBER,
                                            V_USR_TYPE         IN     NUMBER,
                                            P_INSERT_ALLOWED      OUT VARCHAR2,
                                            P_UPDATE_ALLOWED      OUT VARCHAR2,
                                            P_DELETE_ALLOWED      OUT VARCHAR2)
    IS
        v_mfst  vssl_mfsts%ROWTYPE := manifest(P_PAGE_PK);
        v_bl    vssl_bls%ROWTYPE := bl_row(v_mfst, P_CURRENT_BL_SEQ);
        f       t_flags;
        v_edi   NUMBER := 0;
    BEGIN
        set_flags(f, TRUE, TRUE, TRUE);
        IF V_USR_TYPE = 3 THEN
            IF v_mfst.mfst_stg_cd NOT IN (2, 3, 6) OR owner_bl_state(v_mfst, P_OWNER_NBR) = 0 THEN
                set_flags(f, TRUE, FALSE, FALSE);
            ELSE
                set_flags(f, TRUE, TRUE, v_mfst.mfst_stg_cd <> 6);
            END IF;
        -- SUGGESTION: Forms tests the owner of the current BL (:VSSL_BLS.OWNER_NBR); this owner is used when no BL is
        -- selected
        ELSIF owner_bl_state(v_mfst, NVL(v_bl.owner_nbr, P_OWNER_NBR)) = 0
              OR (v_mfst.mfst_stg_cd = 5 AND bls_in_correction(v_mfst) = 0) THEN
            set_flags(f, TRUE, FALSE, FALSE);
        END IF;
        IF P_OWNER_NBR IS NOT NULL AND v_mfst.mfst_type = 1 THEN   -- BL_EDI_PENDING: a BL of the owner waits for EDI
            SELECT COUNT(1) INTO v_edi FROM dual
             WHERE EXISTS (SELECT 1 FROM vssl_bls vb
                            WHERE vb.port_cd = v_mfst.port_cd AND vb.mfst_type = v_mfst.mfst_type
                              AND vb.mfst_nbr = v_mfst.mfst_nbr AND vb.mfst_dt = v_mfst.mfst_dt
                              AND vb.owner_nbr = BL_OWNER_NEW_RECORD_INSTANCE.P_OWNER_NBR AND vb.edi_sta_cd = 4);
        END IF;
        IF edi_query_only(v_mfst, V_USR_TYPE) OR v_edi > 0 THEN
            set_flags(f, FALSE, FALSE, FALSE);
        END IF;
        P_INSERT_ALLOWED := yn(f.ins);
        P_UPDATE_ALLOWED := yn(f.upd);
        P_DELETE_ALLOWED := yn(f.del);
    END BL_OWNER_NEW_RECORD_INSTANCE;

    -- =========================================================================
    -- BLOCK BL_OWNER  -  items (navigation order)
    -- =========================================================================
    PROCEDURE OWNER_IMPR_WHEN_VALIDATE_ITEM (P_PAGE_PK        IN     VARCHAR2,
                                             P_IMPR_NBR       IN     NUMBER,
                                             P_ARBC_IMPR_NAME    OUT VARCHAR2)
    IS
        v_mfst vssl_mfsts%ROWTYPE;
    BEGIN
        IF P_IMPR_NBR IS NULL THEN
            RETURN;
        END IF;
        v_mfst := manifest(P_PAGE_PK);
        SELECT l_imp.arbc_impr_name INTO OWNER_IMPR_WHEN_VALIDATE_ITEM.P_ARBC_IMPR_NAME FROM importers l_imp
         WHERE l_imp.port_cd = v_mfst.port_cd AND l_imp.impr_nbr = OWNER_IMPR_WHEN_VALIDATE_ITEM.P_IMPR_NBR;
    EXCEPTION
        WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
            NULL;                                              -- Forms: warning 'هذا المستــــــورد غير موجود' ('W')
    END OWNER_IMPR_WHEN_VALIDATE_ITEM;

    FUNCTION FP_CTRY_CD_VALIDATION (P_FP_CTRY_CD IN NUMBER)
       RETURN VARCHAR2
    IS
    BEGIN
        IF P_FP_CTRY_CD IS NOT NULL AND country_name(P_FP_CTRY_CD, TRUE) IS NULL THEN
            RETURN invalid('بلــد التسليـم');
        END IF;
        RETURN NULL;
    END FP_CTRY_CD_VALIDATION;

    PROCEDURE FP_CTRY_WHEN_VALIDATE_ITEM (P_FP_CTRY_CD     IN     NUMBER,
                                          P_CRTY_ARBC_NAME    OUT VARCHAR2)
    IS
    BEGIN
        P_CRTY_ARBC_NAME := country_name(P_FP_CTRY_CD, TRUE);
    END FP_CTRY_WHEN_VALIDATE_ITEM;

    FUNCTION FP_PORT_CD_VALIDATION (P_FP_CTRY_CD IN NUMBER,
                                    P_FP_PORT_CD IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        IF P_FP_CTRY_CD IS NULL AND P_FP_PORT_CD IS NOT NULL THEN
            RETURN msg(281);
        END IF;
        IF P_FP_PORT_CD IS NOT NULL AND foreign_port_name(P_FP_CTRY_CD, P_FP_PORT_CD) IS NULL THEN
            RETURN invalid('ميناء التسليم');
        END IF;
        RETURN NULL;
    END FP_PORT_CD_VALIDATION;

    PROCEDURE FP_PORT_WHEN_VALIDATE_ITEM (P_FP_CTRY_CD       IN     NUMBER,
                                          P_FP_PORT_CD       IN     VARCHAR2,
                                          P_FP_PORT_ENG_NAME    OUT VARCHAR2)
    IS
    BEGIN
        P_FP_PORT_ENG_NAME := foreign_port_name(P_FP_CTRY_CD, P_FP_PORT_CD);
    END FP_PORT_WHEN_VALIDATE_ITEM;

    FUNCTION CITY_CD_VALIDATION (P_FP_CTRY_CD IN NUMBER,
                                 P_CITY_CD    IN NUMBER)
       RETURN VARCHAR2
    IS
        v_count NUMBER;
    BEGIN
        IF P_FP_CTRY_CD IS NULL AND P_CITY_CD IS NOT NULL THEN
            RETURN msg(281);
        END IF;
        IF P_CITY_CD IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(*) INTO v_count FROM cities ct
         WHERE ct.ctry_cd = CITY_CD_VALIDATION.P_FP_CTRY_CD AND ct.city_cd = CITY_CD_VALIDATION.P_CITY_CD
           AND ct.city_status = 1;
        RETURN CASE WHEN v_count = 0 THEN invalid('مدينة العنوان') END;
    END CITY_CD_VALIDATION;

    PROCEDURE CITY_CD_WHEN_VALIDATE_ITEM (P_FP_CTRY_CD    IN     NUMBER,
                                          P_CITY_CD       IN     NUMBER,
                                          P_CITY_ARB_NAME    OUT VARCHAR2)
    IS
    BEGIN
        SELECT ct.city_arb_name INTO CITY_CD_WHEN_VALIDATE_ITEM.P_CITY_ARB_NAME FROM cities ct
         WHERE ct.ctry_cd = CITY_CD_WHEN_VALIDATE_ITEM.P_FP_CTRY_CD AND ct.city_cd = CITY_CD_WHEN_VALIDATE_ITEM.P_CITY_CD
           AND ct.city_status = 1;
    EXCEPTION
        WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
            NULL;
    END CITY_CD_WHEN_VALIDATE_ITEM;

    -- =========================================================================
    -- BLOCK BL_OWNER  -  DML
    -- =========================================================================
    PROCEDURE BL_OWNER_PRE_INSERT (P_PAGE_PK          IN     VARCHAR2,
                                   P_FP_CTRY_CD       IN     NUMBER,
                                   P_FP_PORT_CD       IN     VARCHAR2,
                                   P_CITY_CD          IN     NUMBER,
                                   P_OWNER_NAME       IN     VARCHAR2,
                                   P_OWNER_NBR        IN OUT NUMBER,
                                   P_DEST_PORT_CD     IN OUT VARCHAR2,
                                   P_FP_PORT_TYPE_CD     OUT VARCHAR2,
                                   P_CTRY_CD             OUT NUMBER,
                                   P_OWNER_STD_NAME      OUT VARCHAR2,
                                   P_OWNER_ENG_NAME   IN OUT VARCHAR2,
                                   P_CURR_PORT_CD     IN     NUMBER,
                                   SSO_APP_USER       IN     VARCHAR2,
                                   P_GLOBAL_V_WS_ID   IN     VARCHAR2)
    IS
        v_mfst vssl_mfsts%ROWTYPE := manifest(P_PAGE_PK);
    BEGIN
        enable_mafame_edi_start;
        IF v_mfst.port_cd <> P_CURR_PORT_CD THEN
            P_DEST_PORT_CD := TO_CHAR(P_CURR_PORT_CD);
        END IF;
        -- own port: owner numbers below 800; another port: from 801
        SELECT CASE WHEN v_mfst.port_cd = BL_OWNER_PRE_INSERT.P_CURR_PORT_CD
                    THEN NVL(MAX(CASE WHEN bo.owner_nbr < 800 THEN bo.owner_nbr END) + 1, 1)
                    ELSE NVL(MAX(CASE WHEN bo.owner_nbr > 800 THEN bo.owner_nbr END) + 1, 801) END
          INTO BL_OWNER_PRE_INSERT.P_OWNER_NBR
          FROM bl_owners bo
         WHERE bo.port_cd = v_mfst.port_cd AND bo.mfst_type = v_mfst.mfst_type AND bo.mfst_nbr = v_mfst.mfst_nbr
           AND bo.mfst_dt = v_mfst.mfst_dt;
        P_FP_PORT_TYPE_CD := CASE WHEN P_FP_CTRY_CD IS NOT NULL AND P_FP_PORT_CD IS NOT NULL THEN '1' END;
        P_CTRY_CD := CASE WHEN P_CITY_CD IS NOT NULL THEN P_FP_CTRY_CD END;
        P_OWNER_STD_NAME := str_db.strformat(P_OWNER_NAME, 0);
        P_OWNER_ENG_NAME := NVL(P_OWNER_ENG_NAME, P_OWNER_NAME);
        add_activity(c_subject_owner, 1, manifest_key(v_mfst) || '!' || P_OWNER_NBR, P_CURR_PORT_CD, SSO_APP_USER,
                     P_GLOBAL_V_WS_ID);
    END BL_OWNER_PRE_INSERT;

    PROCEDURE BL_OWNER_PRE_UPDATE (P_PAGE_PK          IN     VARCHAR2,
                                   P_OWNER_NBR        IN     NUMBER,
                                   P_FP_CTRY_CD       IN     NUMBER,
                                   P_FP_PORT_CD       IN     VARCHAR2,
                                   P_CITY_CD          IN     NUMBER,
                                   P_OWNER_NAME       IN     VARCHAR2,
                                   P_FP_PORT_TYPE_CD     OUT VARCHAR2,
                                   P_CTRY_CD             OUT NUMBER,
                                   P_OWNER_STD_NAME      OUT VARCHAR2,
                                   P_OWNER_ENG_NAME   IN OUT VARCHAR2,
                                   P_CURR_PORT_CD     IN     NUMBER,
                                   SSO_APP_USER       IN     VARCHAR2,
                                   P_GLOBAL_V_WS_ID   IN     VARCHAR2)
    IS
        v_mfst vssl_mfsts%ROWTYPE := manifest(P_PAGE_PK);
    BEGIN
        add_activity(c_subject_owner, 2, manifest_key(v_mfst) || '!' || P_OWNER_NBR, P_CURR_PORT_CD, SSO_APP_USER,
                     P_GLOBAL_V_WS_ID);
        enable_mafame_edi_start;
        -- STR.DISPARBMSG(18, 283, 'CONFIRM') for an owner with BLs = the native Confirm of the SAVE button
        P_FP_PORT_TYPE_CD := CASE WHEN P_FP_CTRY_CD IS NOT NULL AND P_FP_PORT_CD IS NOT NULL THEN '1' END;
        P_CTRY_CD := CASE WHEN P_CITY_CD IS NOT NULL THEN P_FP_CTRY_CD END;
        P_OWNER_STD_NAME := str_db.strformat(P_OWNER_NAME, 0);    -- OWNER_NAME.WHEN-VALIDATE-ITEM
        P_OWNER_ENG_NAME := NVL(P_OWNER_ENG_NAME, P_OWNER_NAME);
        enable_mafame(v_mfst);
    END BL_OWNER_PRE_UPDATE;

    PROCEDURE BL_OWNER_PRE_DELETE (P_PAGE_PK        IN VARCHAR2,
                                   P_OWNER_NBR      IN NUMBER,
                                   P_CURR_PORT_CD   IN NUMBER,
                                   SSO_APP_USER     IN VARCHAR2,
                                   P_GLOBAL_V_WS_ID IN VARCHAR2)
    IS
        v_mfst vssl_mfsts%ROWTYPE := manifest(P_PAGE_PK);
    BEGIN
        add_activity(c_subject_owner, 3, manifest_key(v_mfst) || '!' || P_OWNER_NBR, P_CURR_PORT_CD, SSO_APP_USER,
                     P_GLOBAL_V_WS_ID);
        enable_mafame_edi_start;
    END BL_OWNER_PRE_DELETE;

    -- =========================================================================
    -- PACKAGE VERSION   (SELECT SPSS2120.PKG_VERSION FROM dual;)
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
    -- -- APEX-DA: SETUP_MNSFT_TYPE (by MFST_TYPE): tabs / items shown or hidden by server-side conditions on the
    --    manifest type of the page (P2120_MFST_TYPE, P2120nn_MFST_TYPE): oil (3) without containers / items / owner tabs
    --    and without the owner items of the BL; export (2, 3, 5) without delivery port, shipper, shipment type, unload
    --    date, storage, penalty status and importer; type 1 with DO_NO / DO_DATE; type 4 with storage 3 locked and the
    --    buyer tab hidden; type 5 with the containers tab only.
    -- -- APEX-DA: PRE-RECORD CHECK_MFST_CNTNRS: containers tab and BL_CNTNRS_QTY shown when the frames have containers
    --    (P2120_FRAME_CNTNRS > 0).
    -- -- APEX-DA: WHEN-NEW-FORM-INSTANCE CNTNR_TIME = 1: OPERATION_YARD_IN / _OUT prompts by MFST_TYPE (label items).
    -- -- APEX-DA: the WHEN-NEW-RECORD-INSTANCE flags (P2120nn_INSERT_ALLOWED, _UPDATE_ALLOWED, _DELETE_ALLOWED and the
    --    *_LOCKED / *_VISIBLE items) are Read Only / Server-side conditions of the dialog items and buttons; the FOS
    --    item triggers return *_LOCKED flags that a one-line lock / unlock action applies (scripts/lock_items.py).
    -- -- APEX-DA: KEY-NEXT-ITEM / GO_ITEM navigation of the Forms items is not converted (tab order of the dialog).
    -- -- APEX-DA: X-ray transfer items (XRAY_PLC_TRANSFER, DSP_INSPCT_REASONS, BILL_INSPCT_REASONS, INSPCT_REASONS_CD,
    --    INSPCT_REASONS) only toggle the block's UPDATE_ALLOWED in their mouse triggers; their function is phase 2.
END SPSS2120;
/
SHOW ERRORS
