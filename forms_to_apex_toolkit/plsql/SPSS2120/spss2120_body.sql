-- =============================================================================
-- Package body: SPSS2120   (matches spss2120_spec.sql - f345 standard)
-- Source form : SPSS2120.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 008 (P0_PAGE_PK_CHECK by row 2026-12-23; 007 Forms v19; phase 2; 003: no BOOLEAN in SQL - ORA-00920; 004: SYS_INVALID_ROWID; 005: review 2026-12-10)
-- Author      : Claude Code     Created: 2026-11-30   (see the spec history)
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK (APEX commits the page),
--        parameters named after their binds without I_ / IO_ / O_; page items P<page>_X -> P_X;
--        inside SQL every parameter is qualified with its member name; identifiers <= 30 bytes.
-- Layout: PRIVATE HELPERS -> f345 HELPERS -> FORM LEVEL -> BLOCK VSSL_MFSTS -> BLOCK VSSL_BLS -> BLOCK VSSL_CNTNRS
--         -> BLOCK VSSL_BL_ITEMS -> BLOCK BL_OWNER -> FUNCTIONS -> VERSION -> UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only).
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
    c_subject_item     CONSTANT NUMBER := 25;     -- VSSL_BL_ITEMS (support functions of the items)
    -- the Forms key text uses the explicit mask of SPSS2120: TO_CHAR(:VSSL_MFSTS.MFST_DT, 'YYYY-MM-MI')
    c_key_date_format  CONSTANT VARCHAR2(30) := 'YYYY-MM-MI';
    c_datetime_format CONSTANT VARCHAR2(30) := FORMS_APX.GREGORIAN_DATETIME_FORMAT;   -- common format of the application (FORMS_APX 008, user 2026-12-10)   -- OPERATION_YARD_IN / _OUT (display)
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

    -- -------------------------------------------------------------------------
    -- functions of the side menu (phase 2, version 002)
    -- -------------------------------------------------------------------------
    -- The Forms functions work on the current record of the current block (:VSSL_BLS.*, :VSSL_CNTNRS.*,
    -- :VSSL_BL_ITEMS.*, :BL_OWNER.*). In APEX they run from the functions drawer of page 2120 (user decision
    -- 2026-11-30) on the rows selected in the four grids: P2120_BL_SEQ, P2120_CNTNR_SEQ, P2120_ITEM_BL_SEQ /
    -- P2120_ITEM_SEQ, P2120_OWNER_NBR; the current block (topmost tab of CG$M_TAB_1) = the grid clicked last
    -- (P2120_CURRENT_BLOCK). function_context reads those rows from the database.
    c_msg_not_allowed  CONSTANT VARCHAR2(200) := 'هذه الوظيفة غير متاحة للسجل المختار';          -- APEX only (ADJ_FUNS)
    c_msg_choose_item  CONSTANT VARCHAR2(200) := 'اختر الصنف من قائمة الأصناف أولاً';            -- APEX only
    c_msg_not_converted CONSTANT VARCHAR2(200) := ' لم يتم تحويلها إلى APEX بعد';                 -- APEX only
    c_msg_module_unknown CONSTANT VARCHAR2(200) := 'الشاشة المطلوبة غير معرفة داخل نظام الأمن او انها غير فعالة';
    c_msg_ard_setting  CONSTANT VARCHAR2(200) := 'إعداد خادم التقارير غير معرف: ';               -- APEX only
    c_msg_hawkma       CONSTANT VARCHAR2(300) := 'لا يمكن إتمام الخدمة ' || 'البوليصة تحت الإجراء الجمركي';  -- Forms v19
    c_msg_cleared      CONSTANT VARCHAR2(200) := 'لا يمكن التعديل البيان مفسوح';
    c_page_bls         CONSTANT NUMBER := 212002;
    c_page_cntnrs      CONSTANT NUMBER := 212003;
    c_page_items       CONSTANT NUMBER := 212004;
    c_page_owner_bls   CONSTANT NUMBER := 9003;   -- LOV_VSSL_BLS (SPSS2110 export; P_OWNER_NBR added by SPSS2120)
    c_page_cntnr_bls   CONSTANT NUMBER := 9006;   -- LOV_CNTNR_BLS
    c_page_bl_cntnrs   CONSTANT NUMBER := 9007;   -- LOV_BL_CNTNRS
    c_page_bl_insts    CONSTANT NUMBER := 9008;   -- LOV_BL_INSTS

    TYPE t_function IS RECORD (
        code       VARCHAR2(50),
        mfst       vssl_mfsts%ROWTYPE,
        bl         vssl_bls%ROWTYPE,          -- :VSSL_BLS (selected BL; for an item: the BL of the item)
        cntnr      vssl_cntnrs%ROWTYPE,       -- :VSSL_CNTNRS
        item       vssl_bl_items%ROWTYPE,     -- :VSSL_BL_ITEMS
        owner_nbr  NUMBER,                    -- :BL_OWNER.OWNER_NBR
        block      VARCHAR2(30),              -- current block
        usr_type   NUMBER,
        agent      NUMBER,                    -- :PARAMETER.P_SHPG_AGNT_NBR
        port_type  NUMBER,
        mosafaneh  NUMBER,
        curr_port  NUMBER,
        user_id    VARCHAR2(100),
        ws_id      VARCHAR2(100),
        module_id  NUMBER);

    c_msg_no_items_chosen CONSTANT VARCHAR2(200) := 'لم يتم اختيار أصناف للبوليصة';             -- APEX only
    c_msg_split_done   CONSTANT VARCHAR2(200) := 'تم فرز البوليصة';                                  -- APEX only
    c_msg_force_not_needed CONSTANT VARCHAR2(200) := 'الحاوية يمكن تخزينها بالطريقة العادية ولا تحتاج لاستخدام هذه الوظيفة';
    c_msg_items_added  CONSTANT VARCHAR2(200) := ' صنف تمت إضافتها للبوليصة';                        -- APEX only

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

    -- ACTIVITY.ADD_ACTIVITY of another system object (DEL_INDORSEMENT logs on object 74)
    PROCEDURE add_activity_object (p_object       IN NUMBER,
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
            sea_shpmt.disable_mafame;
            FORMS_APX.FORM_TRIGGER_FAILURE(v_msg);
        END IF;
    END add_activity_object;

    -- DB_JOURNAL.JOURNALING_ON(:GLOBAL.PORT_CD, :GLOBAL.SUPP_TITLE_CD, :GLOBAL.LETTER_NBR, :GLOBAL.LETTER_DT) of the
    -- support functions: the letter written by dialog 9001 SUPPORT_ENTRY (application items G_*, Hijri date text)
    PROCEDURE journaling_on (p_port_cd       IN VARCHAR2,
                             p_supp_title_cd IN VARCHAR2,
                             p_letter_nbr    IN VARCHAR2,
                             p_letter_dt     IN VARCHAR2)
    IS
    BEGIN
        db_journal.journaling_on(TO_NUMBER(p_port_cd), TO_NUMBER(p_supp_title_cd), p_letter_nbr,
                                 FORMS_APX.HIJRI_TEXT_TO_DATE(p_letter_dt));
    END journaling_on;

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
        WHEN NO_DATA_FOUND OR VALUE_ERROR OR SYS_INVALID_ROWID THEN    -- ORA-01410 of CHARTOROWID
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
        v_row  vssl_mfsts%ROWTYPE;
        v_yard NUMBER := 1;
    BEGIN
        IF P_PAGE_PK IS NULL THEN
            RETURN;
        END IF;
        P_PAGE_PK := FORMS_APX.ROWID_FROM_URL(P_PAGE_PK);   -- URL-safe ROWID of page 212001 -> ROWID
        SELECT * INTO v_row FROM vssl_mfsts vm WHERE vm.ROWID = CHARTOROWID(P0_PAGE_PK_CHECK.P_PAGE_PK);
        -- the rules of PRE_QUERY on the chosen row itself (2026-12-23): PRE_QUERY looks the manifest up by port, type and
        -- number without the date, so a number used on several dates - the case that opens the search page 212001 -
        -- gave TOO_MANY_ROWS and an empty page 2120 after the choice
        IF NVL(P_MOSAFANEH, 0) = 1 THEN                    -- block WHERE P_MOSAFANEH (as written; EXISTS only in SQL - PLS-00204)
            SELECT COUNT(*) INTO v_yard FROM vssl_bls vb WHERE vb.strg_loc_cd = 3 AND ROWNUM = 1;
        END IF;
        IF v_row.mfst_type <> NVL(APP_P_MFST_TYPE, v_row.mfst_type)
           OR v_row.mfst_stg_cd = 1                                                   -- block WHERE MFST_STG_CD <> 1
           OR v_yard = 0
           OR (V_USR_TYPE = 3 AND v_row.mfst_stg_cd IN (4, 6)) THEN                  -- SHOW_MFST_LOV VALIDE_REC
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
        P_CALL_URL := APEX_PAGE.GET_URL(p_application => OPEN_DIALOG.APP_ID, p_page => v_page, p_request => 'CALLER_PARAMETERS',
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

    -- Forms v19 (PU VALIDATE_HAWKMA removed): HAWKMA.IS_HAWKAMA_CNTNR_COMPLT of the containers of the BL's items, cursor
    -- GET_BLS_CNTNR_DATA / GET_BLS_CNTNRE_DATA (import manifests only: VSSL_BLS.MFST_TYPE = 1).
    -- p_last_row = 1 (POST-QUERY, cursor joined to VSSL_CNTNRS): the value of the last row (the loop overwrites the flag),
    --                NULL without a row;
    -- p_last_row = 0 (PRE-INSERT / PRE-UPDATE / EXEC_FUNS): 1 at the first container returning 1 (RAISE), else 0.
    FUNCTION bl_containers_hawkma (p_mfst IN vssl_mfsts%ROWTYPE, p_bl_seq IN NUMBER, p_last_row IN NUMBER) RETURN NUMBER
    IS
        v_ret NUMBER;
    BEGIN
        FOR rec IN (SELECT vbi.port_cd, vbi.mfst_type, vbi.mfst_nbr, vbi.mfst_dt, vbi.bl_seq, vbi.cntnr_seq
                      FROM vssl_bls vb, vssl_bl_items vbi
                     WHERE vb.port_cd = vbi.port_cd AND vb.mfst_type = vbi.mfst_type AND vb.mfst_nbr = vbi.mfst_nbr
                       AND vb.mfst_dt = vbi.mfst_dt AND vb.bl_seq = vbi.bl_seq AND vb.mfst_type = 1
                       AND vb.port_cd = p_mfst.port_cd AND vb.mfst_type = p_mfst.mfst_type
                       AND vb.mfst_nbr = p_mfst.mfst_nbr AND vb.mfst_dt = p_mfst.mfst_dt
                       AND vb.bl_seq = bl_containers_hawkma.p_bl_seq
                       AND (bl_containers_hawkma.p_last_row = 0
                            OR EXISTS (SELECT 1 FROM vssl_cntnrs vc
                                        WHERE vc.port_cd = vbi.port_cd AND vc.mfst_type = vbi.mfst_type
                                          AND vc.mfst_nbr = vbi.mfst_nbr AND vc.mfst_dt = vbi.mfst_dt
                                          AND vc.cntnr_seq = vbi.cntnr_seq)))
        LOOP
            v_ret := hawkma.is_hawkama_cntnr_complt(rec.port_cd, rec.mfst_nbr, rec.mfst_type, rec.mfst_dt, rec.cntnr_seq,
                                                    rec.bl_seq);
            IF p_last_row = 0 AND v_ret = 1 THEN
                RETURN 1;
            END IF;
        END LOOP;
        RETURN CASE WHEN p_last_row = 1 THEN v_ret ELSE 0 END;
    END bl_containers_hawkma;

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
        v_stats_flag NUMBER := CASE WHEN p_stats THEN 1 ELSE 0 END;   -- BOOLEAN is not allowed in SQL (ORA-00920)
    BEGIN
        SELECT sdi.shpg_agnt_nbr, sdi.do_nbr, sdi.do_iss_dt INTO v_agent, v_do, v_do_dt FROM sea_dlvy_items sdi
         WHERE sdi.port_cd = p_curr_port_cd AND sdi.mfst_type = p_mfst.mfst_type AND sdi.mfst_nbr = p_mfst.mfst_nbr
           AND sdi.mfst_dt = p_mfst.mfst_dt AND sdi.bl_seq = p_bl_seq AND ROWNUM = 1;
        SELECT CASE WHEN v_stats_flag = 1 THEN sdo.stats_dcltn_isn ELSE sdo.dcltn_isn END INTO v_isn FROM sea_dlvy_orders sdo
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

    -- VSSL_BLS.PRE-UPDATE, CHOSEN_FUN = SUP_CHNG_OWNR_NM: the owner with the standard name of the typed name, else
    -- the owner of this BL renamed (it has no other BL), else a new owner (below 800 / from 801 for another port)
    -- and the delivery orders of the BL moved to it (SEA_SHPMT.UPDATE_BL_DLVY_OWNER)
    PROCEDURE change_bl_owner (p_mfst         IN     vssl_mfsts%ROWTYPE,
                               p_bl_seq       IN     NUMBER,
                               p_ownr_nm      IN     VARCHAR2,
                               p_owner_nbr    IN OUT NUMBER,
                               p_curr_port_cd IN     NUMBER)
    IS
        v_std   VARCHAR2(200) := str_db.strformat(p_ownr_nm, 0);
        v_count NUMBER;
    BEGIN
        SELECT bo.owner_nbr INTO p_owner_nbr FROM bl_owners bo
         WHERE bo.port_cd = p_mfst.port_cd AND bo.mfst_type = p_mfst.mfst_type AND bo.mfst_nbr = p_mfst.mfst_nbr
           AND bo.mfst_dt = p_mfst.mfst_dt AND bo.owner_std_name = v_std;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            SELECT COUNT(*) INTO v_count FROM vssl_bls vb
             WHERE vb.port_cd = p_mfst.port_cd AND vb.mfst_type = p_mfst.mfst_type AND vb.mfst_nbr = p_mfst.mfst_nbr
               AND vb.mfst_dt = p_mfst.mfst_dt AND vb.owner_nbr = p_owner_nbr;
            IF v_count = 1 THEN
                UPDATE bl_owners bo SET bo.owner_name = p_ownr_nm, bo.owner_std_name = v_std
                 WHERE bo.port_cd = p_mfst.port_cd AND bo.mfst_type = p_mfst.mfst_type AND bo.mfst_nbr = p_mfst.mfst_nbr
                   AND bo.mfst_dt = p_mfst.mfst_dt AND bo.owner_nbr = p_owner_nbr;
            ELSE
                SELECT CASE WHEN p_mfst.port_cd = p_curr_port_cd
                            THEN NVL(MAX(CASE WHEN bo.owner_nbr < 800 THEN bo.owner_nbr END) + 1, 1)
                            ELSE NVL(MAX(CASE WHEN bo.owner_nbr > 800 THEN bo.owner_nbr END) + 1, 801) END
                  INTO p_owner_nbr FROM bl_owners bo
                 WHERE bo.port_cd = p_mfst.port_cd AND bo.mfst_type = p_mfst.mfst_type AND bo.mfst_nbr = p_mfst.mfst_nbr
                   AND bo.mfst_dt = p_mfst.mfst_dt;
                INSERT INTO bl_owners (port_cd, mfst_type, mfst_nbr, mfst_dt, owner_nbr, owner_name, owner_std_name,
                                       owner_eng_name)
                VALUES (p_mfst.port_cd, p_mfst.mfst_type, p_mfst.mfst_nbr, p_mfst.mfst_dt, p_owner_nbr, p_ownr_nm, v_std,
                        p_ownr_nm);
                sea_shpmt.update_bl_dlvy_owner(p_mfst.port_cd, p_mfst.mfst_nbr, p_mfst.mfst_dt, p_mfst.mfst_type,
                                               p_bl_seq, p_owner_nbr);
            END IF;
    END change_bl_owner;

    -- VSSL_BLS.PRE-UPDATE, activity part: :GLOBAL.BL_UNLD_DT = 1 (function CD40_CRCT_BL_UNLD_DT) 18-4-6,
    -- :GLOBAL.BL_CRRCT = 1 (CRRCT_BL) 18-4-5, the support functions (CHOSEN_FUN: journal of the letter, their
    -- activity 34 / 35 / 48 / 49 / 50 / 63 / 65 / 66), else 18-4-2
    PROCEDURE bl_function_save (p_mfst          IN     vssl_mfsts%ROWTYPE,
                                p_bl_seq        IN     NUMBER,
                                p_chosen_fun    IN     VARCHAR2,
                                p_gnrl_desc     IN     VARCHAR2,
                                p_update_items  IN     VARCHAR2,
                                p_ownr_nm       IN     VARCHAR2,
                                p_owner_nbr     IN OUT NUMBER,
                                p_curr_port_cd  IN     NUMBER,
                                p_user_id       IN     VARCHAR2,
                                p_ws_id         IN     VARCHAR2,
                                p_port_cd       IN     VARCHAR2,
                                p_supp_title_cd IN     VARCHAR2,
                                p_letter_nbr    IN     VARCHAR2,
                                p_letter_dt     IN     VARCHAR2)
    IS
        v_type NUMBER;
    BEGIN
        IF p_chosen_fun IN ('CRCT_BL_WT', 'CRCT_BL_NBR', 'CRCT_UNLD_PORT', 'CRCT_BL_PNLTY_STAT', 'CRCT_SHPMT_TYPE',
                            'SUP_CHNG_BL_SHPMT_GNRL_DESC', 'SUP_CHNG_BL_UNLD_DT', 'SUP_CHNG_OWNR_NM') THEN
            journaling_on(p_port_cd, p_supp_title_cd, p_letter_nbr, p_letter_dt);
        END IF;
        IF p_chosen_fun = 'SUP_CHNG_BL_SHPMT_GNRL_DESC' AND p_update_items = 'Y' THEN   -- STR.DISPARBMSG(18,279,CONFIRM)
            UPDATE vssl_bl_items vbi SET vbi.item_gds_desc = p_gnrl_desc
             WHERE vbi.port_cd = p_mfst.port_cd AND vbi.mfst_type = p_mfst.mfst_type AND vbi.mfst_nbr = p_mfst.mfst_nbr
               AND vbi.mfst_dt = p_mfst.mfst_dt AND vbi.bl_seq = p_bl_seq;
        ELSIF p_chosen_fun = 'SUP_CHNG_OWNR_NM' THEN
            change_bl_owner(p_mfst, p_bl_seq, p_ownr_nm, p_owner_nbr, p_curr_port_cd);
        END IF;
        v_type := CASE p_chosen_fun WHEN 'CD40_CRCT_BL_UNLD_DT' THEN 6 WHEN 'CRRCT_BL' THEN 5
                                    WHEN 'CRCT_BL_WT' THEN 34 WHEN 'CRCT_BL_NBR' THEN 35 WHEN 'CRCT_UNLD_PORT' THEN 65
                                    WHEN 'CRCT_BL_PNLTY_STAT' THEN 63 WHEN 'CRCT_SHPMT_TYPE' THEN 66
                                    WHEN 'SUP_CHNG_BL_SHPMT_GNRL_DESC' THEN 48 WHEN 'SUP_CHNG_OWNR_NM' THEN 49
                                    WHEN 'SUP_CHNG_BL_UNLD_DT' THEN 50 ELSE 2 END;
        add_activity(c_subject_bl, v_type, manifest_key(p_mfst) || '!' || p_bl_seq, p_curr_port_cd, p_user_id, p_ws_id);
    END bl_function_save;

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
            IF bl_containers_hawkma(v_mfst, P_BL_SEQ, 1) = 1 THEN      -- Forms v19: 3 / 5 = مسافنة, else مناطق ايداع
                P_SUSP_GOV_FLAG := 1;
                P_BILL_TYPE := CASE WHEN P_STRG_LOC_CD IN (3, 5) THEN c_msg_bill_transship ELSE c_msg_bill_deposit END;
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
                                          P_OWNER_NBR IN OUT NUMBER,
                                          P_CHOSEN_FUN IN     VARCHAR2 DEFAULT NULL)
    IS
        v_mfst vssl_mfsts%ROWTYPE;
        v_std  VARCHAR2(200);
    BEGIN
        -- SUP_CHNG_OWNR_NM: the owner number is found / created by VSSL_BLS_PRE_UPDATE (Forms: RETURN)
        IF P_CHOSEN_FUN = 'SUP_CHNG_OWNR_NM' OR P_OWNER_NBR IS NOT NULL OR P_OWNR_NM IS NULL THEN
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
                                    P_BL_UNLD_DT IN VARCHAR2,
                                    P_CHOSEN_FUN IN VARCHAR2 DEFAULT NULL)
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
        -- BL_UNLD_DT.WHEN-VALIDATE-ITEM: no days check for the support function SUP_CHNG_BL_UNLD_DT
        IF NVL(P_CHOSEN_FUN, 'NULL') <> 'SUP_CHNG_BL_UNLD_DT' AND v_days > 0 AND ABS(hijdate_db.hij_date_diff_in_days(v_dt, v_mfst.unld_dt)) > v_days THEN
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
        -- WAKEEL CR_7481 (Forms v19): a container of the BL under the customs procedure (HAWKMA) stops the save
        IF customs_setting('HAWKMA_BLS', 21) = 1 AND P_STRG_LOC_CD IN (1, 2, 3, 5)
           AND bl_containers_hawkma(v_mfst, P_BL_SEQ, 0) = 1 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_hawkma);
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
                                   P_STRG_LOC_CD      IN     NUMBER,
                                   P_OWNR_NM          IN     VARCHAR2,
                                   P_IMPR_NBR         IN     NUMBER,
                                   P_OWNER_NBR        IN OUT NUMBER,
                                   P_BL_STA_CD        IN OUT NUMBER,
                                   P_MESSAGE             OUT VARCHAR2,
                                   P_CURR_PORT_CD     IN     NUMBER,
                                   SSO_APP_USER       IN     VARCHAR2,
                                   P_GLOBAL_V_WS_ID   IN     VARCHAR2,
                                   P_BL_SHPMT_GNRL_DESC IN     VARCHAR2 DEFAULT NULL,
                                   P_CHOSEN_FUN       IN     VARCHAR2 DEFAULT NULL,
                                   P_UPDATE_ITEMS     IN     VARCHAR2 DEFAULT NULL,
                                   G_PORT_CD          IN     VARCHAR2 DEFAULT NULL,
                                   G_SUPP_TITLE_CD    IN     VARCHAR2 DEFAULT NULL,
                                   G_LETTER_NBR       IN     VARCHAR2 DEFAULT NULL,
                                   G_LETTER_DT        IN     VARCHAR2 DEFAULT NULL)
    IS
        v_mfst  vssl_mfsts%ROWTYPE := manifest(P_PAGE_PK);
        v_frame mfst_frames%ROWTYPE;
        v_old   NUMBER;
    BEGIN
        IF P_PORT_CNTRCTR_CD IS NULL THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 406);
        END IF;
        -- WAKEEL CR_7481 (Forms v19): a container of the BL under the customs procedure (HAWKMA) stops the save
        IF customs_setting('HAWKMA_BLS', 21) = 1 AND P_STRG_LOC_CD IN (1, 2, 3, 5)
           AND bl_containers_hawkma(v_mfst, P_BL_SEQ, 0) = 1 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_hawkma);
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
        IF P_OWNER_NBR IS NULL AND v_mfst.mfst_type <> 3 AND P_CHOSEN_FUN IS NULL THEN
            new_bl_owner(v_mfst, P_OWNR_NM, P_IMPR_NBR, P_OWNER_NBR);
        END IF;
        -- activity of the save: :GLOBAL.BL_UNLD_DT = 1 (function CD40_CRCT_BL_UNLD_DT) 18-4-6, :GLOBAL.BL_CRRCT = 1
        -- (CRRCT_BL) 18-4-5, the support functions (CHOSEN_FUN, journal of the letter), else 18-4-2
        bl_function_save(v_mfst, P_BL_SEQ, P_CHOSEN_FUN, P_BL_SHPMT_GNRL_DESC, P_UPDATE_ITEMS, P_OWNR_NM, P_OWNER_NBR,
                         P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID, G_PORT_CD, G_SUPP_TITLE_CD, G_LETTER_NBR,
                         G_LETTER_DT);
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
                      || FORMS_APX.HIJRI_TEXT(r.penalty_date) || CHR(10) || CHR(13);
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
                                      P_GLOBAL_V_WS_ID IN     VARCHAR2,
                                      P_CHOSEN_FUN     IN     VARCHAR2 DEFAULT NULL)
    IS
        v_mfst  vssl_mfsts%ROWTYPE := manifest(P_PAGE_PK);
        v_error VARCHAR2(200);
        v_edi   VARCHAR2(200);
    BEGIN
        -- :PARAMETER.DUP_CNTNR_MRK_ALLOW = 0: the mark may not be in another manifest of the same arrival
        -- (SEA_SHPMT.CHK_CNTNR_MRK_ENTRY); the function FORCE_SAVE_CNTNR sets it to 1 for its save
        IF P_CHOSEN_FUN = 'FORCE_SAVE_CNTNR'                  -- EXEC_FUNS FORCE_SAVE_CNTNR: only for a refused mark
           AND sea_shpmt.chk_cntnr_mrk_entry(P_CNTNR_MRK, v_mfst.arrvl_dt, v_error, v_edi) = 1 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_force_not_needed);
        END IF;
        IF NVL(P_CHOSEN_FUN, 'NULL') <> 'FORCE_SAVE_CNTNR'
           AND sea_shpmt.chk_cntnr_mrk_entry(P_CNTNR_MRK, v_mfst.arrvl_dt, v_error, v_edi) = 0 THEN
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
        IF P_CHOSEN_FUN = 'FORCE_SAVE_CNTNR' THEN                -- EXEC_FUNS FORCE_SAVE_CNTNR: 18-5-21 after the save
            add_activity(c_subject_cntnr, 21, manifest_key(v_mfst) || '!' || P_CNTNR_SEQ, P_CURR_PORT_CD, SSO_APP_USER,
                         P_GLOBAL_V_WS_ID);
        END IF;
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
                                      P_GLOBAL_V_WS_ID IN VARCHAR2,
                                      P_CNTNR_TYPE_CD  IN NUMBER   DEFAULT NULL,
                                      P_GOODS_WT       IN NUMBER   DEFAULT NULL,
                                      P_CHOSEN_FUN     IN VARCHAR2 DEFAULT NULL,
                                      G_PORT_CD        IN VARCHAR2 DEFAULT NULL,
                                      G_SUPP_TITLE_CD  IN VARCHAR2 DEFAULT NULL,
                                      G_LETTER_NBR     IN VARCHAR2 DEFAULT NULL,
                                      G_LETTER_DT      IN VARCHAR2 DEFAULT NULL)
    IS
        v_mfst  vssl_mfsts%ROWTYPE := manifest(P_PAGE_PK);
        v_old   vssl_cntnrs.cntnr_mrk%TYPE;
        v_error VARCHAR2(200);
        v_edi   VARCHAR2(200);
    BEGIN
        SELECT vc.cntnr_mrk INTO v_old FROM vssl_cntnrs vc WHERE vc.ROWID = CHARTOROWID(VSSL_CNTNRS_PRE_UPDATE.P_ROW_ID);
        IF P_CHOSEN_FUN = 'FORCE_SAVE_CNTNR'                  -- EXEC_FUNS FORCE_SAVE_CNTNR: only for a refused mark
           AND sea_shpmt.chk_cntnr_mrk_entry(P_CNTNR_MRK, v_mfst.arrvl_dt, v_error, v_edi) = 1 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_force_not_needed);
        END IF;
        IF NVL(P_CHOSEN_FUN, 'NULL') <> 'FORCE_SAVE_CNTNR'         -- :PARAMETER.DUP_CNTNR_MRK_ALLOW = 0
           AND v_old <> P_CNTNR_MRK AND sea_shpmt.chk_cntnr_mrk_entry(P_CNTNR_MRK, v_mfst.arrvl_dt, v_error, v_edi) = 0 THEN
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
        -- the support / correction functions (CHOSEN_FUN) and their activity; :GLOBAL.CNTNR_MARK_CHANGE is never set
        -- to 1 in the form (EDIT_CNTNR_MRK commented out in CD20_CRCT_CNTNR_MRK)
        IF P_CHOSEN_FUN IN ('CRCT_CNTNR_WT', 'CD20_CRCT_CNTNR_MRK', 'SUP_CHNG_CNTNR_TYPE') THEN
            journaling_on(G_PORT_CD, G_SUPP_TITLE_CD, G_LETTER_NBR, G_LETTER_DT);
        END IF;
        IF P_CHOSEN_FUN IN ('CRCT_CNTNR_WT', 'LCL_CRCT_CNTNR_WT') THEN
            UPDATE ba_strg_cntnrs bsc SET bsc.gds_wgt = VSSL_CNTNRS_PRE_UPDATE.P_GOODS_WT
             WHERE bsc.port_cd = v_mfst.port_cd AND bsc.mfst_type = v_mfst.mfst_type AND bsc.mfst_nbr = v_mfst.mfst_nbr
               AND bsc.mfst_dt = v_mfst.mfst_dt AND bsc.origl_vssl_cntnr_seq = VSSL_CNTNRS_PRE_UPDATE.P_CNTNR_SEQ;
        ELSIF P_CHOSEN_FUN = 'CD20_CRCT_CNTNR_MRK' THEN
            UPDATE ba_strg_cntnrs bsc SET bsc.cntnr_mrk = VSSL_CNTNRS_PRE_UPDATE.P_CNTNR_MRK
             WHERE bsc.port_cd = v_mfst.port_cd AND bsc.mfst_type = v_mfst.mfst_type AND bsc.mfst_nbr = v_mfst.mfst_nbr
               AND bsc.mfst_dt = v_mfst.mfst_dt AND bsc.origl_vssl_cntnr_seq = VSSL_CNTNRS_PRE_UPDATE.P_CNTNR_SEQ;
        ELSIF P_CHOSEN_FUN = 'SUP_CHNG_CNTNR_TYPE' THEN
            UPDATE ba_strg_cntnrs bsc
               SET bsc.cntnr_type_cd = VSSL_CNTNRS_PRE_UPDATE.P_CNTNR_TYPE_CD,
                   bsc.actl_tare_wgt = VSSL_CNTNRS_PRE_UPDATE.P_ACTL_TARE_WT
             WHERE bsc.port_cd = v_mfst.port_cd AND bsc.mfst_type = v_mfst.mfst_type AND bsc.mfst_nbr = v_mfst.mfst_nbr
               AND bsc.mfst_dt = v_mfst.mfst_dt AND bsc.origl_vssl_cntnr_seq = VSSL_CNTNRS_PRE_UPDATE.P_CNTNR_SEQ;
        END IF;
        add_activity(c_subject_cntnr, CASE P_CHOSEN_FUN WHEN 'CRCT_CNTNR_WT' THEN 5 WHEN 'CD20_CRCT_CNTNR_MRK' THEN 4
                                                         WHEN 'SUP_CHNG_CNTNR_TYPE' THEN 6 ELSE 2 END,
                     manifest_key(v_mfst) || '!' || P_CNTNR_SEQ, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
        IF P_CHOSEN_FUN = 'FORCE_SAVE_CNTNR' THEN                -- EXEC_FUNS FORCE_SAVE_CNTNR: 18-5-21 after the save
            add_activity(c_subject_cntnr, 21, manifest_key(v_mfst) || '!' || P_CNTNR_SEQ, P_CURR_PORT_CD, SSO_APP_USER,
                         P_GLOBAL_V_WS_ID);
        END IF;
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
                                           P_REGSTRD_QTY   IN OUT NUMBER,
                                           P_CHOSEN_FUN    IN     VARCHAR2 DEFAULT NULL)
    IS
        v_req sea_goods_types.mark_req%TYPE;
        v_bl  vssl_bls%ROWTYPE := bl_row(manifest(P_PAGE_PK), P_BL_SEQ);
    BEGIN
        P_MARK_REQUIRED := 'N';
        SELECT sgt.gds_type_desc, sgt.mark_req INTO GDS_TYPE_WHEN_VALIDATE_ITEM.P_GDS_TYPE_DESC, v_req FROM sea_goods_types sgt
         WHERE sgt.gds_type_cd = GDS_TYPE_WHEN_VALIDATE_ITEM.P_GDS_TYPE_CD;
        IF P_CHOSEN_FUN = 'SUP_CHNG_GDS_TYPE_CD' THEN            -- support function: the type only (Forms: RETURN)
            RETURN;
        END IF;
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
                                        P_CURR_PORT_CD IN NUMBER,
                                        SSO_APP_USER     IN VARCHAR2 DEFAULT NULL,
                                        P_GLOBAL_V_WS_ID IN VARCHAR2 DEFAULT NULL,
                                        P_CHOSEN_FUN     IN VARCHAR2 DEFAULT NULL,
                                        G_PORT_CD        IN VARCHAR2 DEFAULT NULL,
                                        G_SUPP_TITLE_CD  IN VARCHAR2 DEFAULT NULL,
                                        G_LETTER_NBR     IN VARCHAR2 DEFAULT NULL,
                                        G_LETTER_DT      IN VARCHAR2 DEFAULT NULL)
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
        -- the support / correction functions (CHOSEN_FUN): journal of the letter and their activity (no activity
        -- for a plain update - Forms has none); CRCT_ITEM_QTY / CRCT_ITEM_WT log on the BL (18-4-36), the others on
        -- the item (subject 25)
        IF P_CHOSEN_FUN IN ('CRCT_ITEM_QTY', 'CRCT_ITEM_WT', 'CHNG_ITEM_CNTNR', 'CRCT_CHASIH', 'SUP_CHNG_ITEM_GDS_DESC',
                            'SUP_CHNG_GDS_TYPE_CD', 'SUP_CHNG_PKG_TYPE_CD') THEN
            journaling_on(G_PORT_CD, G_SUPP_TITLE_CD, G_LETTER_NBR, G_LETTER_DT);
            IF P_CHOSEN_FUN IN ('CRCT_ITEM_QTY', 'CRCT_ITEM_WT') THEN
                add_activity(c_subject_bl, 36, manifest_key(v_mfst) || '!' || P_BL_SEQ, P_CURR_PORT_CD, SSO_APP_USER,
                             P_GLOBAL_V_WS_ID);
            ELSE
                add_activity(c_subject_item, CASE P_CHOSEN_FUN WHEN 'CHNG_ITEM_CNTNR' THEN 3 WHEN 'CRCT_CHASIH' THEN 1
                                                                WHEN 'SUP_CHNG_ITEM_GDS_DESC' THEN 2
                                                                WHEN 'SUP_CHNG_GDS_TYPE_CD' THEN 4 ELSE 5 END,
                             manifest_key(v_mfst) || '!' || P_BL_SEQ || '!' || P_ITEM_SEQ, P_CURR_PORT_CD, SSO_APP_USER,
                             P_GLOBAL_V_WS_ID);
            END IF;
        END IF;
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
    -- FUNCTIONS  -  private helpers (PU ADJ_FUNS / EXEC_FUNS, TMPLT EXECUTE_FUNCTION)   - phase 2 (002)
    -- =========================================================================
    FUNCTION cntnr_row (p_mfst IN vssl_mfsts%ROWTYPE, p_cntnr_seq IN NUMBER) RETURN vssl_cntnrs%ROWTYPE
    IS
        v_row vssl_cntnrs%ROWTYPE;
    BEGIN
        IF p_cntnr_seq IS NOT NULL THEN
            SELECT * INTO v_row FROM vssl_cntnrs vc
             WHERE vc.port_cd = p_mfst.port_cd AND vc.mfst_type = p_mfst.mfst_type AND vc.mfst_nbr = p_mfst.mfst_nbr
               AND vc.mfst_dt = p_mfst.mfst_dt AND vc.cntnr_seq = p_cntnr_seq;
        END IF;
        RETURN v_row;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN v_row;
    END cntnr_row;

    FUNCTION item_row (p_mfst IN vssl_mfsts%ROWTYPE, p_bl_seq IN NUMBER, p_item_seq IN NUMBER)
       RETURN vssl_bl_items%ROWTYPE
    IS
        v_row vssl_bl_items%ROWTYPE;
    BEGIN
        IF p_item_seq IS NOT NULL THEN
            SELECT * INTO v_row FROM vssl_bl_items vbi
             WHERE vbi.port_cd = p_mfst.port_cd AND vbi.mfst_type = p_mfst.mfst_type AND vbi.mfst_nbr = p_mfst.mfst_nbr
               AND vbi.mfst_dt = p_mfst.mfst_dt AND vbi.bl_seq = p_bl_seq AND vbi.item_seq = p_item_seq;
        END IF;
        RETURN v_row;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN v_row;
    END item_row;

    -- the rows of the function: an item function works on the BL of the item (VSSL_BL_ITEMS is the detail of VSSL_BLS)
    FUNCTION function_context (p_code         IN VARCHAR2,
                               p_page_pk      IN VARCHAR2,
                               p_bl_seq       IN NUMBER,
                               p_cntnr_seq    IN NUMBER,
                               p_item_bl_seq  IN NUMBER,
                               p_item_seq     IN NUMBER,
                               p_owner_nbr    IN NUMBER,
                               p_block        IN VARCHAR2,
                               p_usr_type     IN NUMBER,
                               p_agent        IN NUMBER,
                               p_port_type    IN NUMBER,
                               p_mosafaneh    IN NUMBER,
                               p_curr_port_cd IN NUMBER,
                               p_user_id      IN VARCHAR2,
                               p_ws_id        IN VARCHAR2,
                               p_module_id    IN NUMBER) RETURN t_function
    IS
        c t_function;
    BEGIN
        c.code := UPPER(TRIM(p_code));
        c.mfst := manifest(p_page_pk);
        IF c.mfst.port_cd IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_manifest);
        END IF;
        c.item := item_row(c.mfst, p_item_bl_seq, p_item_seq);
        c.bl := bl_row(c.mfst, CASE WHEN p_block = 'VSSL_BL_ITEMS' AND p_item_seq IS NOT NULL THEN p_item_bl_seq
                                    ELSE p_bl_seq END);
        c.cntnr := cntnr_row(c.mfst, p_cntnr_seq);
        c.owner_nbr := p_owner_nbr;
        c.block := NVL(p_block, 'VSSL_BLS');
        c.usr_type := p_usr_type;
        c.agent := p_agent;
        c.port_type := p_port_type;
        c.mosafaneh := p_mosafaneh;
        c.curr_port := p_curr_port_cd;
        c.user_id := p_user_id;
        c.ws_id := p_ws_id;
        c.module_id := p_module_id;
        RETURN c;
    END function_context;

    -- the block whose record a function needs (the ADJ_FUNS branch that enables it)
    FUNCTION function_block (p_code IN VARCHAR2) RETURN VARCHAR2
    IS
    BEGIN
        RETURN CASE
                   WHEN p_code IN ('CD25_OPEN_MSTR_FRM') THEN 'VSSL_MFSTS'
                   WHEN p_code IN ('CRRCT_CNTNR', 'CD10_DSP_CNTNR_BLS', 'CD20_CRCT_CNTNR_MRK', 'CRCT_CNTNR_WT',
                                   'SUP_CHNG_CNTNR_TYPE', 'FORCE_SAVE_CNTNR', 'UPD_CNTNR_STATUS', 'CANCEL_OLD_CNTN')
                        THEN 'VSSL_CNTNRS'
                   WHEN p_code IN ('CD50_INSRT_CNTNRS_GRP', 'CD55_INSRT_CHASIH_GRP', 'CRCT_ITEM_QTY', 'CRCT_ITEM_WT',
                                   'CHNG_ITEM_CNTNR', 'SUP_CHNG_ITEM_GDS_DESC', 'SUP_CHNG_GDS_TYPE_CD',
                                   'SUP_CHNG_PKG_TYPE_CD', 'CRCT_CHASIH')
                        THEN 'VSSL_BL_ITEMS'
                   WHEN p_code IN ('CD60_DSP_OWNR_BLS', 'CD60_DSP_OWNR_CNTNRS') THEN 'BL_OWNER'
                   WHEN p_code IN ('CD_04453', 'CD_04451') THEN NULL          -- BLs or containers (topmost tab)
                   ELSE 'VSSL_BLS'
               END;
    END function_block;

    -- how a function runs in APEX: RUN = data change on page submit (EXEC_FUNS), LIST = read-only list dialog,
    -- MODULE / REPORT = TMPLT module call (page / ARD report), LETTER = SUPPORT_ENTRY first, then the record dialog
    -- with only the field of the function open (CHOSEN_FUN), DIALOG = the record dialog in the function's mode
    FUNCTION function_kind (p_code IN VARCHAR2) RETURN VARCHAR2
    IS
    BEGIN
        RETURN CASE
                   WHEN p_code IN ('CD10_DSP_CNTNR_BLS', 'CD30_DSP_BL_CNTNRS', 'CD60_DSP_OWNR_BLS', 'CD60_DSP_OWNR_CNTNRS',
                                   'SHOW_BL_INSTS') THEN 'LIST'
                   WHEN p_code IN ('CD45_OPEN_JRNLS_FRM', 'OPEN_BL_ACTNS_FRM') THEN 'MODULE'
                   WHEN p_code IN ('ISSUE_SHORT_CERTFY', 'PRINT_SHORT_CERTFY') THEN 'REPORT'
                   WHEN p_code IN ('CD20_CRCT_CNTNR_MRK', 'CRCT_CNTNR_WT', 'CRCT_BL_WT', 'CRCT_BL_NBR',
                                   'SUP_CHNG_BL_SHPMT_GNRL_DESC', 'SUP_CHNG_OWNR_NM', 'SUP_CHNG_BL_UNLD_DT', 'CRCT_ITEM_QTY',
                                   'CRCT_ITEM_WT', 'CHNG_ITEM_CNTNR', 'SUP_CHNG_ITEM_GDS_DESC', 'SUP_CHNG_GDS_TYPE_CD',
                                   'SUP_CHNG_PKG_TYPE_CD', 'CRCT_CHASIH', 'SUP_CHNG_CNTNR_TYPE', 'CRCT_UNLD_PORT',
                                   'CRCT_BL_PNLTY_STAT', 'CRCT_SHPMT_TYPE') THEN 'LETTER'
                   WHEN p_code IN ('CRRCT_CNTNR', 'CD40_CRCT_BL_UNLD_DT', 'BL_DECOMP', 'CD_04453',
                                   'TRNFR_BL_TO_ANTHR_MFST', 'RE_EXPORT_PAYMENT', 'FORCE_SAVE_CNTNR',
                                   'CD50_INSRT_CNTNRS_GRP', 'CD55_INSRT_CHASIH_GRP') THEN 'DIALOG'
                   ELSE 'RUN'
               END;
    END function_kind;

    -- the delivery order of the BL waits for EDI (VSSL_BLS.DLVY_EDI_PENDING, import manifests only)
    FUNCTION bl_dlvy_edi_pending (p_mfst IN vssl_mfsts%ROWTYPE, p_bl_seq IN NUMBER) RETURN NUMBER
    IS
        v_count NUMBER := 0;
    BEGIN
        IF p_mfst.mfst_type = 1 AND p_bl_seq IS NOT NULL THEN
            SELECT COUNT(1) INTO v_count FROM dual
             WHERE EXISTS (SELECT 1 FROM sea_dlvy_items sdi, sea_dlvy_orders sdo
                            WHERE sdi.mfst_port_cd = p_mfst.port_cd AND sdi.mfst_type = p_mfst.mfst_type
                              AND sdi.mfst_nbr = p_mfst.mfst_nbr AND sdi.mfst_dt = p_mfst.mfst_dt
                              AND sdi.bl_seq = p_bl_seq AND sdo.port_cd = sdi.port_cd
                              AND sdo.shpg_agnt_nbr = sdi.shpg_agnt_nbr AND sdo.do_nbr = sdi.do_nbr
                              AND sdo.do_iss_dt = sdi.do_iss_dt AND sdo.edi_sta_cd = 4);
        END IF;
        RETURN v_count;
    END bl_dlvy_edi_pending;

    -- VSSL_CNTNRS.BL_EDI_PENDING / DLVY_EDI_PENDING (as CNTNRS_NEW_RECORD_INSTANCE, import manifests only)
    FUNCTION cntnr_edi_pending (p_mfst IN vssl_mfsts%ROWTYPE, p_cntnr_seq IN NUMBER) RETURN NUMBER
    IS
        v_bl   NUMBER := 0;
        v_dlvy NUMBER := 0;
    BEGIN
        IF p_mfst.mfst_type = 1 AND p_cntnr_seq IS NOT NULL THEN
            SELECT COUNT(1) INTO v_bl FROM dual
             WHERE EXISTS (SELECT 1 FROM vssl_bl_items vbi, vssl_bls vb
                            WHERE vbi.port_cd = p_mfst.port_cd AND vbi.mfst_type = p_mfst.mfst_type
                              AND vbi.mfst_nbr = p_mfst.mfst_nbr AND vbi.mfst_dt = p_mfst.mfst_dt
                              AND vbi.cntnr_seq = p_cntnr_seq AND vb.port_cd = vbi.port_cd
                              AND vb.mfst_type = vbi.mfst_type AND vb.mfst_nbr = vbi.mfst_nbr
                              AND vb.mfst_dt = vbi.mfst_dt AND vb.bl_seq = vbi.bl_seq AND vb.edi_sta_cd = 4);
            SELECT COUNT(1) INTO v_dlvy FROM dual
             WHERE EXISTS (SELECT 1 FROM sea_dlvy_items sdi, sea_dlvy_orders sdo, vssl_bl_items vbi
                            WHERE vbi.port_cd = p_mfst.port_cd AND vbi.mfst_type = p_mfst.mfst_type
                              AND vbi.mfst_nbr = p_mfst.mfst_nbr AND vbi.mfst_dt = p_mfst.mfst_dt
                              AND vbi.cntnr_seq = p_cntnr_seq AND sdi.mfst_port_cd = vbi.port_cd
                              AND sdi.mfst_type = vbi.mfst_type AND sdi.mfst_nbr = vbi.mfst_nbr
                              AND sdi.mfst_dt = vbi.mfst_dt AND sdi.bl_seq = vbi.bl_seq AND sdi.item_seq = vbi.item_seq
                              AND sdo.port_cd = sdi.port_cd AND sdo.shpg_agnt_nbr = sdi.shpg_agnt_nbr
                              AND sdo.do_nbr = sdi.do_nbr AND sdo.do_iss_dt = sdi.do_iss_dt AND sdo.edi_sta_cd = 4);
        END IF;
        RETURN CASE WHEN v_bl > 0 THEN 393 WHEN v_dlvy > 0 THEN 392 END;   -- 18-393 BL / 18-392 delivery order
    END cntnr_edi_pending;

    -- the common checks of EXEC_FUNS: "BL waits for EDI" 18-389, "its delivery order waits" 18-391
    PROCEDURE check_bl_pending (c IN t_function)
    IS
    BEGIN
        IF c.bl.edi_sta_cd = 4 THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 389);
        END IF;
        IF bl_dlvy_edi_pending(c.mfst, c.bl.bl_seq) > 0 THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 391);
        END IF;
    END check_bl_pending;

    -- "EDI manifest of an agent user with activity 18-1-15": the function is refused with message 18-p_msg
    PROCEDURE check_edi_agent (c IN t_function, p_msg IN NUMBER)
    IS
    BEGIN
        IF edi_query_only(c.mfst, c.usr_type) THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, p_msg);
        END IF;
    END check_edi_agent;

    -- an agent user may work only on the BLs of his agent (18-249) - when the manifest is not his own
    PROCEDURE check_bl_agent (c IN t_function)
    IS
    BEGIN
        IF c.usr_type = 3 AND c.agent <> c.mfst.shpg_agnt_nbr AND c.agent <> c.bl.shpg_agnt_nbr THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 249);
        END IF;
    END check_bl_agent;

    -- PU CHECK_DCLTN: the declaration of the BL (DCLTN_ISN, as declaration or statistical declaration) is cleared
    PROCEDURE check_declaration (c IN t_function)
    IS
        v_dcltn NUMBER;
        v_stats NUMBER;
    BEGIN
        IF c.mfst.port_cd <> 42 OR c.mfst.mfst_type NOT IN (2, 3, 5) THEN
            SELECT MAX(d.dcltn_sta_cd) INTO v_dcltn FROM declarations d
             WHERE d.port_cd = c.bl.port_cd AND d.dcltn_isn = c.bl.dcltn_isn;
            SELECT MAX(sd.stats_status) INTO v_stats FROM stats_dcltns sd
             WHERE sd.port_cd = c.bl.port_cd AND sd.stats_isn = c.bl.dcltn_isn;
            IF v_dcltn = 9 OR v_stats = 7 THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_cleared);
            END IF;
        END IF;
    END check_declaration;

    -- the function needs the selected row of its block (Forms: 18-795 no BL, 18-680 no container, 18-266 no owner)
    PROCEDURE require_record (c IN t_function, p_block IN VARCHAR2)
    IS
    BEGIN
        IF p_block = 'VSSL_BLS' AND c.bl.bl_seq IS NULL THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 795);
        ELSIF p_block = 'VSSL_CNTNRS' AND c.cntnr.cntnr_seq IS NULL THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 680);
        ELSIF p_block = 'BL_OWNER' AND c.owner_nbr IS NULL THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 266);
        ELSIF p_block = 'VSSL_BL_ITEMS' AND c.bl.bl_seq IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_choose_bl);
        END IF;
    END require_record;

    -- VSSL_BL_SHORTAGES row of the BL (ADJ_FUNS: ISSUE_SHORT_CERTFY when none, PRINT_SHORT_CERTFY when one)
    FUNCTION bl_shortage_count (c IN t_function) RETURN NUMBER
    IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_count FROM vssl_bl_shortages s
         WHERE s.port_cd = c.bl.port_cd AND s.mfst_nbr = c.mfst.mfst_nbr AND s.mfst_type = c.mfst.mfst_type
           AND s.mfst_dt = c.mfst.mfst_dt AND s.bl_seq = c.bl.bl_seq;
        RETURN v_count;
    END bl_shortage_count;

    -- PU CHECK_BL_FEES: storage fees of the BL already paid (delivery orders with a paid declaration storage, a paid
    -- collection order, or load permits with paid BL storage fees)
    FUNCTION bl_fees_paid (c IN t_function) RETURN BOOLEAN
    IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(1) INTO v_count FROM dual
         WHERE EXISTS (SELECT 1 FROM sea_dlvy_items sdi, sea_dlvy_orders sdo, declarations dc, dcltn_dlvy_strgs dds,
                                     dcltn_strgs ds
                        WHERE sdi.mfst_port_cd = c.bl.port_cd AND sdi.mfst_type = c.bl.mfst_type
                          AND sdi.mfst_nbr = c.bl.mfst_nbr AND sdi.mfst_dt = c.bl.mfst_dt AND sdi.bl_seq = c.bl.bl_seq
                          AND sdo.port_cd = sdi.port_cd AND sdo.shpg_agnt_nbr = sdi.shpg_agnt_nbr
                          AND sdo.do_nbr = sdi.do_nbr AND sdo.do_iss_dt = sdi.do_iss_dt
                          AND dds.port_cd = sdo.port_cd AND dds.sea_shpg_agnt_nbr = sdo.shpg_agnt_nbr
                          AND dds.sea_dlvy_nbr = sdo.do_nbr AND dds.sea_dlvy_dt = sdo.do_iss_dt
                          AND ds.port_cd = dds.port_cd AND ds.dcltn_isn = dds.dcltn_isn AND ds.strg_seq = dds.strg_seq
                          AND ds.pmnt_type = 1 AND dc.port_cd = sdo.port_cd AND dc.dcltn_isn = sdo.dcltn_isn
                          AND dc.dcltn_sta_cd IN (5, 9))
            OR EXISTS (SELECT 1 FROM sea_dlvy_items sdi, sea_dlvy_orders sdo, coll_orders co, dcltn_dlvy_strgs dds,
                                     dcltn_strgs ds
                        WHERE sdi.mfst_port_cd = c.bl.port_cd AND sdi.mfst_type = c.bl.mfst_type
                          AND sdi.mfst_nbr = c.bl.mfst_nbr AND sdi.mfst_dt = c.bl.mfst_dt AND sdi.bl_seq = c.bl.bl_seq
                          AND sdo.port_cd = sdi.port_cd AND sdo.shpg_agnt_nbr = sdi.shpg_agnt_nbr
                          AND sdo.do_nbr = sdi.do_nbr AND sdo.do_iss_dt = sdi.do_iss_dt
                          AND dds.port_cd = sdo.port_cd AND dds.sea_shpg_agnt_nbr = sdo.shpg_agnt_nbr
                          AND dds.sea_dlvy_nbr = sdo.do_nbr AND dds.sea_dlvy_dt = sdo.do_iss_dt
                          AND ds.port_cd = dds.port_cd AND ds.dcltn_isn = dds.dcltn_isn AND ds.strg_seq = dds.strg_seq
                          AND ds.pmnt_type <> 1 AND co.port_cd = sdo.port_cd AND co.dcltn_isn = sdo.dcltn_isn
                          AND co.coll_ordr_ctgry = 9 AND co.coll_ordr_type = 2 AND co.coll_ordr_sta IN (2, 3))
            OR EXISTS (SELECT 1 FROM bl_strg_fees bsf, load_permits lp
                        WHERE bsf.port_cd = c.bl.port_cd AND bsf.mfst_type = c.bl.mfst_type
                          AND bsf.mfst_nbr = c.bl.mfst_nbr AND bsf.mfst_dt = c.bl.mfst_dt AND bsf.bl_seq = c.bl.bl_seq
                          AND bsf.strg_fees > 0 AND bsf.port_cd = lp.port_cd AND bsf.permit_nbr = lp.permit_nbr
                          AND bsf.permit_dt = lp.permit_dt AND lp.pymt_sta_cd IN (3, 4));
        RETURN v_count > 0;
    END bl_fees_paid;

    -- PU CHK_CRCT_ITEM_QTY / CHK_CRCT_ITEM_WT: the item is on a delivery order with a declaration, or its storage
    -- request balance is used (BL status 7); 18-272 for a train voyage (EDI states are checked before)
    PROCEDURE check_item_correction (c IN t_function, p_weight IN BOOLEAN)
    IS
        v_dcltn NUMBER;
        v_stats NUMBER;
        v_count NUMBER;
        v_balc  NUMBER;
        v_weight_flag NUMBER := CASE WHEN p_weight THEN 1 ELSE 0 END; -- BOOLEAN is not allowed in SQL (ORA-00920)
    BEGIN
        IF c.bl.bl_sta_cd = 8 THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 272);
        END IF;
        BEGIN
            SELECT sdo.dcltn_isn, sdo.stats_dcltn_isn INTO v_dcltn, v_stats
              FROM sea_dlvy_items sdi, sea_dlvy_orders sdo
             WHERE sdi.port_cd = c.curr_port AND sdi.mfst_type = c.item.mfst_type AND sdi.mfst_nbr = c.item.mfst_nbr
               AND sdi.mfst_dt = c.item.mfst_dt AND sdi.bl_seq = c.item.bl_seq AND sdi.item_seq = c.item.item_seq
               AND sdo.port_cd = c.curr_port AND sdo.shpg_agnt_nbr = sdi.shpg_agnt_nbr AND sdo.do_nbr = sdi.do_nbr
               AND sdo.do_iss_dt = sdi.do_iss_dt;
            IF v_dcltn IS NOT NULL OR v_stats IS NOT NULL THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(CASE WHEN p_weight THEN 'لا يمكن تعديل وزن الصنف. الصنف مربوط على بيان'
                                                    ELSE 'لا يمكن تعديل كمية الصنف. الصنف مربوط على بيان' END);
            END IF;
        EXCEPTION
            WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
                NULL;                                          -- SUGGESTION: Forms fails on several delivery items
        END;
        IF c.bl.bl_sta_cd = 7 THEN
            SELECT COUNT(*), MAX(CASE WHEN v_weight_flag = 1 THEN b.pkgs_wgt_balc ELSE b.pkgs_qty_balc END)
              INTO v_count, v_balc FROM ba_strg_req_items b
             WHERE b.port_cd = c.curr_port AND b.mfst_type = c.item.mfst_type AND b.mfst_nbr = c.item.mfst_nbr
               AND b.mfst_dt = c.item.mfst_dt AND b.bl_seq = c.item.bl_seq AND b.bl_item_seq = c.item.item_seq;
            IF v_count > 0 AND v_balc = 0 THEN
                FORMS_APX.FORM_TRIGGER_FAILURE('رصيد الصنف فى منطقة الايداع لايسمح بالتعديل');
            END IF;
        END IF;
    END check_item_correction;

    -- PU EXEC_FUNS: the record the function needs and the checks on its data
    PROCEDURE check_function_record (c IN t_function)
    IS
        v_n   NUMBER;
        v_key VARCHAR2(200);
    BEGIN
        IF c.code IN ('CD10_DSP_CNTNR_BLS', 'CRRCT_CNTNR', 'CD20_CRCT_CNTNR_MRK', 'CRCT_CNTNR_WT', 'SUP_CHNG_CNTNR_TYPE',
                      'UPD_CNTNR_STATUS', 'CANCEL_OLD_CNTN') THEN
            require_record(c, 'VSSL_CNTNRS');
        ELSIF c.code IN ('CD60_DSP_OWNR_BLS', 'CD60_DSP_OWNR_CNTNRS') THEN
            require_record(c, 'BL_OWNER');
        ELSIF c.code IN ('CRCT_ITEM_QTY', 'CRCT_ITEM_WT', 'CHNG_ITEM_CNTNR', 'SUP_CHNG_ITEM_GDS_DESC',
                         'SUP_CHNG_GDS_TYPE_CD', 'SUP_CHNG_PKG_TYPE_CD', 'CRCT_CHASIH') THEN
            IF c.item.item_seq IS NULL THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_choose_item);
            END IF;
        ELSIF c.code IN ('CD50_INSRT_CNTNRS_GRP', 'CD55_INSRT_CHASIH_GRP') THEN
            require_record(c, 'VSSL_BL_ITEMS');
        ELSIF c.code = 'CANCEL_BL' THEN
            IF c.bl.bl_seq IS NULL THEN
                FORMS_APX.FORM_TRIGGER_FAILURE('يجب إختيار البوليصة أولاً');
            END IF;
        ELSIF c.code IN ('ISSUE_SHORT_CERTFY', 'PRINT_SHORT_CERTFY') THEN
            IF c.bl.bl_seq IS NULL THEN
                FORMS_APX.FORM_TRIGGER_FAILURE('يجب عرض بيانات البوليصة أولا');
            END IF;
        ELSIF c.code NOT IN ('CD25_OPEN_MSTR_FRM', 'CD_04451', 'CD_04453', 'FORCE_SAVE_CNTNR') THEN
            require_record(c, 'VSSL_BLS');
        END IF;
        IF c.code = 'CD30_DSP_BL_CNTNRS' AND NVL(c.bl.bl_cntnrs_qty, 0) <= 0 THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 259);
        ELSIF c.code = 'CD35_ACPT_SPCL_BL' THEN
            SELECT COUNT(mr.route_isn) INTO v_n FROM mfst_routes mr
             WHERE mr.port_cd = c.bl.port_cd AND mr.mfst_type = c.bl.mfst_type AND mr.mfst_nbr = c.bl.mfst_nbr
               AND mr.mfst_dt = c.bl.mfst_dt AND mr.bl_seq = c.bl.bl_seq;
            IF v_n < 2 THEN
                FORMS_APX.FORM_TRIGGER_FAILURE('لا يمكن قبول البوليصة لعدم وجود مسارين على الأقل لها');
            END IF;
        ELSIF c.code = 'CD40_CRCT_BL_UNLD_DT' THEN
            SELECT COUNT(1) INTO v_n FROM dual
             WHERE EXISTS (SELECT 1 FROM sea_dlvy_items sdi, dcltn_gate_trans dgt
                            WHERE sdi.mfst_port_cd = c.bl.port_cd AND sdi.mfst_type = c.bl.mfst_type
                              AND sdi.mfst_nbr = c.bl.mfst_nbr AND sdi.mfst_dt = c.bl.mfst_dt
                              AND sdi.bl_seq = c.bl.bl_seq AND dgt.port_cd = sdi.port_cd
                              AND dgt.sea_shpg_agnt_nbr = sdi.shpg_agnt_nbr AND dgt.sea_dlvy_nbr = sdi.do_nbr
                              AND dgt.sea_dlvy_dt = sdi.do_iss_dt AND dgt.sea_item_seq = sdi.prcsd_item_seq);
            IF v_n > 0 AND c.bl.shpmt_type_cd <> 9 THEN
                FORMS_APX.DISPLAY_ARABIC_ERROR(18, 263);
            END IF;
            v_key := manifest_key(c.mfst) || '!' || c.bl.bl_seq;
            SELECT COUNT(*) INTO v_n FROM activity_transactions act       -- PU CHK_UNLD_DT_UPDT
             WHERE act.sysobj_id = 18 AND act.subj_code = 4 AND act.actvy_type = 6 AND act.actvy_sub_id = v_key;
            IF v_n > 0 THEN
                FORMS_APX.DISPLAY_ARABIC_ERROR(18, 50);
            END IF;
        ELSIF c.code = 'SUP_CHNG_OWNR_NM'
              AND sea_shpmt.can_update_bl_owner(c.bl.port_cd, c.bl.mfst_nbr, c.bl.mfst_dt, c.bl.mfst_type, c.bl.bl_seq) = 0 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE('لا يمكن تعديل مالك البوليصة لكون البوليصة مربوطة على إذن تسليم مربوط عليه بوالص أخرى');
        ELSIF c.code = 'SUP_CHNG_BL_UNLD_DT' AND bl_fees_paid(c) THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 344);
        ELSIF c.code = 'UPDT_ALL_ITEMS_DESC' THEN
            SELECT COUNT(*) INTO v_n FROM vssl_bl_items vbi
             WHERE vbi.port_cd = c.bl.port_cd AND vbi.mfst_type = c.bl.mfst_type AND vbi.mfst_nbr = c.bl.mfst_nbr
               AND vbi.mfst_dt = c.bl.mfst_dt AND vbi.bl_seq = c.bl.bl_seq;
            IF v_n = 0 THEN
                FORMS_APX.DISPLAY_ARABIC_ERROR(18, 278);
            END IF;
        ELSIF c.code = 'CRCT_ITEM_WT' THEN
            SELECT COUNT(1) INTO v_n FROM dual
             WHERE EXISTS (SELECT 1 FROM sea_dlvy_items sdi, dcltn_dlvy_strgs dds
                            WHERE sdi.mfst_port_cd = c.item.port_cd AND sdi.mfst_type = c.item.mfst_type
                              AND sdi.mfst_nbr = c.item.mfst_nbr AND sdi.mfst_dt = c.item.mfst_dt
                              AND sdi.bl_seq = c.item.bl_seq AND sdi.item_seq = c.item.item_seq
                              AND dds.port_cd = sdi.port_cd AND dds.sea_shpg_agnt_nbr = sdi.shpg_agnt_nbr
                              AND dds.sea_dlvy_nbr = sdi.do_nbr AND dds.sea_dlvy_dt = sdi.do_iss_dt
                              AND dds.strg_fees > 0);
            IF v_n > 0 THEN
                FORMS_APX.DISPLAY_ARABIC_ERROR(18, 277);
            END IF;
            check_item_correction(c, TRUE);
        ELSIF c.code = 'CRCT_ITEM_QTY' THEN
            check_item_correction(c, FALSE);
        ELSIF c.code = 'CD_04451' THEN                         -- EXEC_FUN_CD_04451: an X-ray result already exists
            SELECT COUNT(*) INTO v_n FROM vssl_cntnr_inspcts s
             WHERE s.port_cd = c.mfst.port_cd AND s.mfst_type = c.mfst.mfst_type AND s.mfst_nbr = c.mfst.mfst_nbr
               AND s.mfst_dt = c.mfst.mfst_dt AND s.inspct_actn_cd = 1 AND s.inspct_result_cd IN (1, 2)
               AND s.inspct_actn_seq = (SELECT MAX(x.inspct_actn_seq) FROM vssl_cntnr_inspcts x
                                         WHERE x.port_cd = s.port_cd AND x.mfst_type = s.mfst_type
                                           AND x.mfst_nbr = s.mfst_nbr AND x.mfst_dt = s.mfst_dt
                                           AND x.cntnr_seq = s.cntnr_seq);
            IF v_n > 0 THEN
                FORMS_APX.FORM_TRIGGER_FAILURE('لا يمكن إلغاء التحويل للأشعة');
            END IF;
        END IF;
    END check_function_record;

    -- ADJ_FUNS (end): the delivery of the BL has a shortage gate transaction (DCLTN_GATE_TRANS type 5)
    FUNCTION bl_shortage_gate (c IN t_function) RETURN BOOLEAN
    IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(1) INTO v_count FROM dual
         WHERE EXISTS (SELECT 1 FROM sea_dlvy_items sdi, dcltn_gate_trans dgt
                        WHERE sdi.port_cd = dgt.port_cd AND sdi.shpg_agnt_nbr = dgt.sea_shpg_agnt_nbr
                          AND sdi.do_nbr = dgt.sea_dlvy_nbr AND sdi.do_iss_dt = dgt.sea_dlvy_dt
                          AND sdi.prcsd_item_seq = dgt.sea_item_seq AND sdi.bl_seq = c.bl.bl_seq
                          AND sdi.mfst_nbr = c.bl.mfst_nbr AND sdi.mfst_dt = c.bl.mfst_dt
                          AND sdi.mfst_type = c.bl.mfst_type AND sdi.mfst_port_cd = c.bl.port_cd
                          AND dgt.dgt_type = 5);
        RETURN v_count > 0;
    END bl_shortage_gate;

    -- ADJ_FUNS (ALAA FAWZY): customs instructions on a container of the BL or on its BL number (SHOW_BL_INSTS)
    FUNCTION bl_instructions (c IN t_function) RETURN NUMBER
    IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_count FROM cstms_insts ci
         WHERE ci.sea_bl_nbr = c.bl.bl_nbr
            OR EXISTS (SELECT 1 FROM vssl_bl_items vbi, vssl_cntnrs vc
                        WHERE vbi.port_cd = vc.port_cd AND vbi.mfst_type = vc.mfst_type AND vbi.mfst_nbr = vc.mfst_nbr
                          AND vbi.mfst_dt = vc.mfst_dt AND vbi.cntnr_seq = vc.cntnr_seq
                          AND vbi.port_cd = c.mfst.port_cd AND vbi.mfst_type = c.mfst.mfst_type
                          AND vbi.mfst_nbr = c.mfst.mfst_nbr AND vbi.mfst_dt = c.mfst.mfst_dt
                          AND vbi.bl_seq = c.bl.bl_seq AND vc.cntnr_mrk = ci.sea_cntnr_mrk);
        RETURN v_count;
    END bl_instructions;

    -- ADJ_FUNS (SD-355 / CR-5258): the X-ray transfer functions CD_04453 / CD_04451 of the BL / container tabs
    FUNCTION xray_function_allowed (c IN t_function) RETURN BOOLEAN
    IS
        v_count NUMBER;
    BEGIN
        IF NOT ((c.mosafaneh = 1 AND c.cntnr.strg_loc_cd = 3) OR c.mfst.mfst_type = 2)
           OR c.block NOT IN ('VSSL_BLS', 'VSSL_CNTNRS') THEN
            RETURN FALSE;
        END IF;
        IF c.code = 'CD_04451' THEN
            SELECT COUNT(*) INTO v_count FROM vssl_cntnr_inspcts ci
             WHERE ci.port_cd = c.mfst.port_cd AND ci.mfst_type = c.mfst.mfst_type AND ci.mfst_nbr = c.mfst.mfst_nbr
               AND ci.mfst_dt = c.mfst.mfst_dt;
            RETURN v_count >= 1;
        END IF;
        SELECT COUNT(*) INTO v_count FROM vssl_bls vb, vssl_cntnrs vc
         WHERE vb.port_cd = vc.port_cd AND vb.mfst_type = vc.mfst_type AND vb.mfst_nbr = vc.mfst_nbr
           AND vb.mfst_dt = vc.mfst_dt AND vb.port_cd = c.mfst.port_cd AND vb.mfst_type = c.mfst.mfst_type
           AND vb.mfst_nbr = c.mfst.mfst_nbr AND vb.mfst_dt = c.mfst.mfst_dt AND vb.bl_seq = c.bl.bl_seq
           AND vc.inspct_reasons_cd IS NULL AND (vb.strg_loc_cd = 3 OR c.bl.mfst_type = 2);
        RETURN v_count >= 1 AND (c.block = 'VSSL_BLS' OR c.cntnr.inspct_reasons_cd IS NULL);
    END xray_function_allowed;

    -- PU ADJ_FUNS, record part: the function is enabled for the selected record of its block (else APEX message)
    PROCEDURE check_function_rules (c IN t_function)
    IS
        b    vssl_bls%ROWTYPE := c.bl;
        ok   BOOLEAN := TRUE;
        v_n  NUMBER;
    BEGIN
        CASE c.code
            WHEN 'UPDT_ALL_ITEMS_DESC' THEN
                ok := b.bl_sta_cd IN (0, 1, 21) AND ((c.usr_type = 3 AND b.bl_stg_cd IN (1, 2, 3))
                                                    OR (NVL(c.usr_type, 0) <> 3 AND b.bl_stg_cd IN (1, 2, 3, 4, 6)));
            WHEN 'BL_BACK2AGNT' THEN ok := b.bl_stg_cd IN (4, 6);
            WHEN 'CD35_ACPT_SPCL_BL' THEN ok := b.bl_stg_cd IN (2, 4) AND b.bl_sta_cd IN (0, 1, 21);
            WHEN 'APPROVE_BL_CRCT' THEN ok := b.bl_stg_cd IN (6, 8) AND b.bl_sta_cd IN (0, 1, 21, 11);
            WHEN 'SUBMIT_BL' THEN ok := b.bl_stg_cd IN (2, 3) AND b.bl_sta_cd IN (0, 1, 21);
            WHEN 'CD40_CRCT_BL_UNLD_DT' THEN
                ok := (b.bl_stg_cd = 6 AND b.bl_sta_cd IN (0, 1, 21))
                      OR (b.shpmt_type_cd IN (4, 9) AND NVL(b.bl_sta_cd, 0) NOT IN (5, 25));
            WHEN 'CD45_OPEN_JRNLS_FRM' THEN ok := NVL(b.pnlty_sta, 0) <> 0;
            WHEN 'OPEN_BL_ACTNS_FRM' THEN ok := b.bl_sta_cd = 1;
            WHEN 'CRRCT_BL' THEN
                ok := b.bl_stg_cd = 5 AND b.bl_sta_cd IN (0, 1, 21) AND b.dcltn_isn IS NULL AND b.stats_dcltn_isn IS NULL;
            WHEN 'DEL_ALL_ITEMS' THEN ok := b.bl_stg_cd <> 5 AND b.bl_sta_cd IN (0, 1, 21);
            WHEN 'BL_DECOMP' THEN                              -- DECOMP_BLS > 1 is checked by the split dialog
                ok := b.bl_stg_cd = 6 AND b.bl_sta_cd IN (0, 1, 21) AND b.bl_tot_items > 1
                      AND NVL(b.bl_rmrks, ' ') <> c_split_remark;
            WHEN 'DEL_INDORSEMENT' THEN
                ok := NVL(b.endorsement, 0) = 1 AND customs_setting('ALLOW_BILL_TRANSFORM', 21) <> 1;
            WHEN 'SUP_CHNG_OWNR_NM' THEN ok := customs_setting('ALLOW_BILL_TRANSFORM', 21) <> 1;
            WHEN 'CANCL_BL_INSTS' THEN ok := b.bl_sta_cd = 33;
            WHEN 'RE_EXPORT_PAYMENT' THEN ok := b.bl_sta_cd IN (0, 1, 21) AND b.bl_stg_cd = 5;
            WHEN 'TRNFR_BL_TO_ANTHR_MFST' THEN
                ok := b.bl_sta_cd IN (0, 1, 21) AND b.bl_stg_cd IN (4, 5) AND b.dcltn_isn IS NULL
                      AND b.stats_dcltn_isn IS NULL;
            WHEN 'MODIFY_WITH_DCLTN_ATCHD' THEN
                ok := FALSE;
                IF b.dcltn_isn IS NOT NULL AND b.bl_stg_cd <> 8 THEN
                    SELECT MAX(d.dcltn_sta_cd) INTO v_n FROM declarations d
                     WHERE d.port_cd = b.port_cd AND d.dcltn_isn = b.dcltn_isn;
                    ok := v_n IN (3, 6);
                END IF;
            WHEN 'ISSUE_SHORT_CERTFY' THEN ok := bl_shortage_gate(c) AND bl_shortage_count(c) = 0;
            WHEN 'PRINT_SHORT_CERTFY' THEN ok := bl_shortage_gate(c) AND bl_shortage_count(c) > 0;
            WHEN 'SHOW_BL_INSTS' THEN ok := bl_instructions(c) > 0;
            WHEN 'UPD_CNTNR_STATUS' THEN
                SELECT COUNT(1) INTO v_n FROM dual
                 WHERE EXISTS (SELECT 1 FROM szd_reports sr
                                WHERE sr.mfst_port_cd = c.mfst.port_cd AND sr.mfst_type = c.mfst.mfst_type
                                  AND sr.mfst_nbr = c.mfst.mfst_nbr AND sr.mfst_dt = c.mfst.mfst_dt
                                  AND sr.bl_seq = b.bl_seq AND sr.cntnr_seq = c.cntnr.cntnr_seq);
                ok := v_n > 0 AND NVL(c.cntnr.cntnr_sta_cd, 0) = 0;
            WHEN 'CANCEL_OLD_CNTN' THEN ok := NVL(c.cntnr.cntnr_sta_cd, 0) = 0;
            WHEN 'CHNG_ITEM_CNTNR' THEN
                SELECT COUNT(1) INTO v_n FROM dual
                 WHERE EXISTS (SELECT 1 FROM vssl_cntnrs vc
                                WHERE vc.port_cd = c.mfst.port_cd AND vc.mfst_type = c.mfst.mfst_type
                                  AND vc.mfst_nbr = c.mfst.mfst_nbr AND vc.mfst_dt = c.mfst.mfst_dt);
                ok := v_n > 0;
            WHEN 'CD_04453' THEN ok := xray_function_allowed(c);
            WHEN 'CD_04451' THEN ok := xray_function_allowed(c);
            WHEN 'CD5_TRNFR2REVIEW' THEN ok := FALSE;           -- disabled in every block (its EXEC_FUNS body is NULL)
            ELSE ok := TRUE;
            -- SUGGESTION: ADJ_FUNS first enables CRCT_BL_PNLTY_STAT only for PNLTY_STA = 2 and CRCT_SHPMT_TYPE only for
            -- an FCL BL with one container, then enables both again for every BL (support part); the second wins.
        END CASE;
        IF NOT ok THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_not_allowed);
        END IF;
    END check_function_rules;

    -- PU EXEC_FUNS: the checks of a function before it does anything (messages of the Forms code)
    PROCEDURE check_function_data (c IN t_function)
    IS
        v_n NUMBER;
    BEGIN
        -- WAKEEL CR_7481 (Forms v19): a container of the BL under the customs procedure (HAWKMA)
        IF c.bl.bl_seq IS NOT NULL AND customs_setting('HAWKMA_BLS', 21) = 1 AND c.bl.strg_loc_cd IN (1, 2, 3, 5)
           AND c.port_type IN (1, 2) AND bl_containers_hawkma(c.mfst, c.bl.bl_seq, 0) = 1 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_hawkma);
        END IF;
        IF c.code IN ('CRCT_BL_WT', 'CRCT_BL_NBR', 'SUP_CHNG_BL_SHPMT_GNRL_DESC', 'SUP_CHNG_OWNR_NM', 'SUP_CHNG_BL_UNLD_DT',
                      'CRCT_UNLD_PORT', 'CRCT_BL_PNLTY_STAT', 'CRCT_SHPMT_TYPE', 'DEL_INDORSEMENT') THEN
            check_declaration(c);
        END IF;
        IF c.code IN ('CRRCT_CNTNR', 'CD20_CRCT_CNTNR_MRK', 'CRCT_CNTNR_WT', 'SUP_CHNG_CNTNR_TYPE') THEN
            IF c.code <> 'CRRCT_CNTNR' AND c.cntnr.dest_port_cd IS NOT NULL
               AND c.curr_port <> TO_NUMBER(c.cntnr.dest_port_cd) THEN
                FORMS_APX.DISPLAY_ARABIC_ERROR(18, 992);              -- moved on a train voyage
            END IF;
            IF c.code = 'CRRCT_CNTNR' THEN
                check_edi_agent(c, 381);
            END IF;
            v_n := cntnr_edi_pending(c.mfst, c.cntnr.cntnr_seq);
            IF v_n IS NOT NULL THEN
                FORMS_APX.DISPLAY_ARABIC_ERROR(18, v_n);
            END IF;
            IF c.code = 'CRRCT_CNTNR' AND c.usr_type = 3 AND c.agent <> c.mfst.shpg_agnt_nbr
               AND c.agent <> c.cntnr.shpg_agnt_nbr THEN
                FORMS_APX.DISPLAY_ARABIC_ERROR(18, 254);
            END IF;
        END IF;
        CASE
            WHEN c.code IN ('SUBMIT_BL') THEN check_edi_agent(c, 382);
            WHEN c.code IN ('CD40_CRCT_BL_UNLD_DT') THEN check_edi_agent(c, 383);
            WHEN c.code IN ('DEL_ALL_ITEMS') THEN check_edi_agent(c, 384);
            WHEN c.code IN ('CRRCT_BL', 'MODIFY_WITH_DCLTN_ATCHD') THEN check_edi_agent(c, 386);
            WHEN c.code IN ('BL_DECOMP') THEN check_edi_agent(c, 387);
            WHEN c.code IN ('CD45_OPEN_JRNLS_FRM', 'CD50_INSRT_CNTNRS_GRP', 'CD55_INSRT_CHASIH_GRP', 'UPDT_ALL_ITEMS_DESC')
                 THEN check_edi_agent(c, 388);
            ELSE NULL;
        END CASE;
        -- a train voyage (BL_STA_CD 8) stops the correction of the BL
        IF c.bl.bl_sta_cd = 8 THEN
            IF c.code = 'CRCT_BL_WT' THEN
                FORMS_APX.DISPLAY_ARABIC_ERROR(18, 267);
            ELSIF c.code IN ('CRCT_BL_NBR', 'CRCT_UNLD_PORT', 'CRCT_BL_PNLTY_STAT', 'CRCT_SHPMT_TYPE') THEN
                FORMS_APX.DISPLAY_ARABIC_ERROR(18, 269);
            ELSIF c.code IN ('SUP_CHNG_BL_SHPMT_GNRL_DESC', 'SUP_CHNG_OWNR_NM', 'SUP_CHNG_BL_UNLD_DT', 'CHNG_ITEM_CNTNR',
                             'SUP_CHNG_ITEM_GDS_DESC', 'SUP_CHNG_GDS_TYPE_CD', 'SUP_CHNG_PKG_TYPE_CD', 'CRCT_CHASIH') THEN
                FORMS_APX.DISPLAY_ARABIC_ERROR(18, 991);
            END IF;
        END IF;
        IF c.code = 'CHNG_ITEM_CNTNR' AND c.bl.bl_sta_cd = 7 THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 993);
        END IF;
        IF c.code IN ('APPROVE_BL_CRCT', 'CD35_ACPT_SPCL_BL', 'BL_BACK2AGNT', 'SUBMIT_BL', 'CD40_CRCT_BL_UNLD_DT',
                      'CD45_OPEN_JRNLS_FRM', 'DEL_ALL_ITEMS', 'CRRCT_BL', 'BL_DECOMP', 'CD50_INSRT_CNTNRS_GRP',
                      'CD55_INSRT_CHASIH_GRP', 'CRCT_BL_WT', 'CRCT_BL_NBR', 'SUP_CHNG_BL_SHPMT_GNRL_DESC', 'SUP_CHNG_OWNR_NM',
                      'SUP_CHNG_BL_UNLD_DT', 'CHNG_ITEM_CNTNR', 'SUP_CHNG_ITEM_GDS_DESC', 'SUP_CHNG_GDS_TYPE_CD',
                      'SUP_CHNG_PKG_TYPE_CD', 'CRCT_CHASIH', 'UPDT_ALL_ITEMS_DESC', 'CANCL_BL_INSTS',
                      'MODIFY_WITH_DCLTN_ATCHD', 'CRCT_UNLD_PORT', 'CRCT_BL_PNLTY_STAT', 'CRCT_SHPMT_TYPE',
                      'CRCT_ITEM_QTY', 'CRCT_ITEM_WT') THEN
            check_bl_pending(c);
        END IF;
        IF c.code IN ('SUBMIT_BL', 'CRRCT_BL', 'UPDT_ALL_ITEMS_DESC', 'MODIFY_WITH_DCLTN_ATCHD', 'APPROVE_BL_CRCT',
                      'CD35_ACPT_SPCL_BL') THEN
            check_bl_agent(c);
        END IF;
        check_function_record(c);
    END check_function_data;

    -- the save of the record by the Forms COMMIT of a function that changed an item of the BL / container
    -- (PRE-UPDATE: contractor 18-406, MAFAME, activity 18-4-2 / 18-5-2); the caller writes the changed column
    PROCEDURE bl_function_commit (c IN t_function)
    IS
    BEGIN
        IF c.bl.port_cntrctr_cd IS NULL THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 406);
        END IF;
        enable_mafame(c.mfst);
        add_activity(c_subject_bl, 2, manifest_key(c.mfst) || '!' || c.bl.bl_seq, c.curr_port, c.user_id, c.ws_id);
    END bl_function_commit;

    PROCEDURE cntnr_function_commit (c IN t_function)
    IS
    BEGIN
        enable_mafame(c.mfst);
        add_activity(c_subject_cntnr, 2, manifest_key(c.mfst) || '!' || c.cntnr.cntnr_seq, c.curr_port, c.user_id,
                     c.ws_id);
    END cntnr_function_commit;

    -- PU CHK_BL_CNTNRS: SEA_SHPMT.CHK_CNTNR_CONTENTS of every container of the BL; the error text, NULL when right
    FUNCTION bl_containers_error (p_port_cd IN NUMBER, p_mfst_nbr IN NUMBER, p_mfst_dt IN DATE, p_mfst_type IN NUMBER,
                                  p_bl_seq  IN NUMBER) RETURN VARCHAR2
    IS
        v_error VARCHAR2(1000);
        v_edi   VARCHAR2(100);
    BEGIN
        FOR r IN (SELECT DISTINCT vbi.cntnr_seq FROM vssl_bl_items vbi
                   WHERE vbi.port_cd = p_port_cd AND vbi.mfst_type = p_mfst_type AND vbi.mfst_nbr = p_mfst_nbr
                     AND vbi.mfst_dt = p_mfst_dt AND vbi.bl_seq = p_bl_seq AND vbi.cntnr_seq IS NOT NULL) LOOP
            IF sea_shpmt.chk_cntnr_contents(p_port_cd, p_mfst_nbr, p_mfst_dt, p_mfst_type, r.cntnr_seq, v_error, v_edi,
                                            1) = 0 THEN
                RETURN NVL(v_error, ' ');
            END IF;
        END LOOP;
        RETURN NULL;
    END bl_containers_error;

    -- PU ACCEPT_BL(actv_type): accept a BL (stage 5) through SEA_SHPMT.ACCEPT_SPECIAL_BL
    PROCEDURE accept_bl (c IN t_function, p_actv_type IN NUMBER, p_message OUT VARCHAR2)
    IS
        v_error VARCHAR2(1000);
    BEGIN
        check_bl_agent(c);
        IF NVL(c.bl.bl_cntnrs_qty, 0) > 0 THEN
            v_error := bl_containers_error(c.mfst.port_cd, c.mfst.mfst_nbr, c.mfst.mfst_dt, c.mfst.mfst_type, c.bl.bl_seq);
            IF v_error IS NOT NULL THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(TRIM(v_error || CHR(10) || msg(251)));
            END IF;
        END IF;
        enable_mafame(c.mfst);
        UPDATE vssl_bls vb SET vb.edi_sta_cd = CASE WHEN c.bl.bl_sta_cd IN (21, 24) THEN 10 ELSE 1 END
         WHERE vb.port_cd = c.bl.port_cd AND vb.mfst_type = c.bl.mfst_type AND vb.mfst_nbr = c.bl.mfst_nbr
           AND vb.mfst_dt = c.bl.mfst_dt AND vb.bl_seq = c.bl.bl_seq AND vb.edi_sta_cd NOT IN (11, 12);
        IF sea_shpmt.accept_special_bl(c.mfst.port_cd, c.mfst.mfst_nbr, c.mfst.mfst_dt, c.mfst.mfst_type, c.bl.bl_seq,
                                       v_error) > 0 THEN
            p_message := msg(252);
            -- SUGGESTION: the Forms key repeats MFST_DT in place of MFST_NBR (kept, the activity rows are read so)
            add_activity(c_subject_bl, p_actv_type, c.mfst.port_cd || '!' || c.mfst.mfst_type || '!'
                         || TO_CHAR(c.mfst.mfst_dt, 'YYYY-MM-MI') || '!' || TO_CHAR(c.mfst.mfst_dt, 'YYYY-MM-MI') || '!'
                         || c.bl.bl_seq, c.curr_port, c.user_id, c.ws_id);
            bl_function_commit(c);                             -- :VSSL_BLS.BL_STG_CD := 5 + COMMIT
            UPDATE vssl_bls vb SET vb.bl_stg_cd = 5
             WHERE vb.port_cd = c.bl.port_cd AND vb.mfst_type = c.bl.mfst_type AND vb.mfst_nbr = c.bl.mfst_nbr
               AND vb.mfst_dt = c.bl.mfst_dt AND vb.bl_seq = c.bl.bl_seq;
        ELSE                                                   -- FORMS_DDL('ROLLBACK')
            FORMS_APX.FORM_TRIGGER_FAILURE(TRIM(v_error || CHR(10) || 'لم يمكن تأكيد قبول البوليصه'));
        END IF;
    END accept_bl;

    -- EXEC_FUNS SUBMIT_BL + PU SUBMIT_BL: review of the BL data, stage 4, manifest stage readjusted
    PROCEDURE submit_bl (c IN t_function, p_message OUT VARCHAR2)
    IS
        v_ret   NUMBER;
        v_error VARCHAR2(1000);
    BEGIN
        v_ret := sea_shpmt.review_bl_data(c.mfst.port_cd, c.mfst.mfst_nbr, c.mfst.mfst_dt, c.mfst.mfst_type, c.bl.bl_seq,
                                          v_error);
        IF v_ret > 0 THEN
            v_ret := sea_shpmt.chng_bl_stg(c.mfst.port_cd, c.mfst.mfst_nbr, c.mfst.mfst_dt, c.mfst.mfst_type, c.bl.bl_seq, 4);
            IF v_ret > 0 THEN
                sea_shpmt.readjust_mfst_stage(c.mfst.port_cd, c.mfst.mfst_nbr, c.mfst.mfst_dt, c.mfst.mfst_type);
            END IF;
        END IF;
        IF v_ret > 0 THEN
            p_message := msg(261);
            add_activity(c_subject_bl, 41, manifest_key(c.mfst) || '!' || c.bl.bl_seq, c.curr_port, c.user_id, c.ws_id);
            bl_function_commit(c);                             -- :BL_STG_CD := 4 (:SHPMT_TYPE_CD := 9 for type 2)
            UPDATE vssl_bls vb
               SET vb.bl_stg_cd = 4,
                   vb.shpmt_type_cd = CASE WHEN c.mfst.mfst_type = 2 THEN 9 ELSE vb.shpmt_type_cd END
             WHERE vb.port_cd = c.bl.port_cd AND vb.mfst_type = c.bl.mfst_type AND vb.mfst_nbr = c.bl.mfst_nbr
               AND vb.mfst_dt = c.bl.mfst_dt AND vb.bl_seq = c.bl.bl_seq;
        ELSE
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 262);
        END IF;
    END submit_bl;

    -- EXEC_FUNS CANCL_BL_INSTS: the status of the BL without its customs instructions (from its documents)
    PROCEDURE cancel_bl_instructions (c IN t_function)
    IS
        v_status NUMBER;
    BEGIN
        SELECT CASE
                   WHEN EXISTS (SELECT 1 FROM transhp_items t
                                 WHERE t.port_cd = c.bl.port_cd AND t.mfst_type = c.bl.mfst_type
                                   AND t.mfst_nbr = c.bl.mfst_nbr AND t.mfst_dt = c.bl.mfst_dt AND t.bl_seq = c.bl.bl_seq)
                        THEN 6
                   WHEN EXISTS (SELECT 1 FROM shpmts_trnfr_items s
                                 WHERE s.srce_port_cd = c.bl.port_cd AND s.mfst_type = c.bl.mfst_type
                                   AND s.vssl_mfst_nbr = c.bl.mfst_nbr AND s.vssl_mfst_dt = c.bl.mfst_dt
                                   AND s.bl_seq = c.bl.bl_seq)
                        THEN CASE WHEN c.port_type = 2 THEN 21 ELSE 8 END
                   WHEN EXISTS (SELECT 1 FROM ba_strg_req_items b
                                 WHERE b.port_cd = c.bl.port_cd AND b.mfst_type = c.bl.mfst_type
                                   AND b.mfst_nbr = c.bl.mfst_nbr AND b.mfst_dt = c.bl.mfst_dt AND b.bl_seq = c.bl.bl_seq)
                        THEN 7
                   WHEN EXISTS (SELECT 1 FROM trnst_shpmnts ts
                                 WHERE ts.sdp_port_cd = c.bl.port_cd AND ts.vssl_mfst_type = c.bl.mfst_type
                                   AND ts.vssl_mfst_nbr = c.bl.mfst_nbr AND ts.vssl_mfst_dt = c.bl.mfst_dt
                                   AND ts.vssl_bl_seq = c.bl.bl_seq)
                        THEN 12
                   ELSE 1
               END
          INTO v_status FROM dual;
        add_activity(c_subject_bl, 47, manifest_key(c.mfst) || '!' || c.bl.bl_seq, c.curr_port, c.user_id, c.ws_id);
        bl_function_commit(c);                                 -- :VSSL_BLS.BL_STA_CD := NEW_BL_STAT + COMMIT
        UPDATE vssl_bls vb SET vb.bl_sta_cd = v_status
         WHERE vb.port_cd = c.bl.port_cd AND vb.mfst_type = c.bl.mfst_type AND vb.mfst_nbr = c.bl.mfst_nbr
           AND vb.mfst_dt = c.bl.mfst_dt AND vb.bl_seq = c.bl.bl_seq;
    END cancel_bl_instructions;

    -- PU CALL_CANCEL_BL: the BL cancelled (status 38) and its containers (status 2), with the activities
    PROCEDURE cancel_bl (c IN t_function, p_message OUT VARCHAR2)
    IS
    BEGIN
        UPDATE vssl_bls vb SET vb.bl_sta_cd = 38
         WHERE vb.port_cd = c.bl.port_cd AND vb.mfst_type = c.bl.mfst_type AND vb.mfst_nbr = c.bl.mfst_nbr
           AND vb.mfst_dt = c.bl.mfst_dt AND vb.bl_seq = c.bl.bl_seq;
        add_activity(c_subject_bl, 70, manifest_key(c.mfst) || '!' || c.bl.bl_seq, c.curr_port, c.user_id, c.ws_id);
        FOR r IN (SELECT vbi.cntnr_seq FROM vssl_bl_items vbi
                   WHERE vbi.port_cd = c.bl.port_cd AND vbi.mfst_type = c.bl.mfst_type AND vbi.mfst_nbr = c.bl.mfst_nbr
                     AND vbi.mfst_dt = c.bl.mfst_dt AND vbi.bl_seq = c.bl.bl_seq) LOOP
            UPDATE vssl_cntnrs vc SET vc.cntnr_sta_cd = 2
             WHERE vc.port_cd = c.bl.port_cd AND vc.mfst_type = c.bl.mfst_type AND vc.mfst_nbr = c.bl.mfst_nbr
               AND vc.mfst_dt = c.bl.mfst_dt AND vc.cntnr_seq = r.cntnr_seq;
            add_activity(c_subject_cntnr, 25, manifest_key(c.mfst) || '!' || r.cntnr_seq, c.curr_port, c.user_id,
                         c.ws_id);
        END LOOP;
        p_message := 'تم إلغاء البوليصة';
    END cancel_bl;

    -- EXEC_FUN_CD_04451 -> PU CANCEL_CNTNR_XRAY + CHECK_CAN_CANCEL_XRAY: cancel the X-ray transfer of the BL
    PROCEDURE cancel_xray (c IN t_function, p_message OUT VARCHAR2)
    IS
        v_flag      NUMBER := 0;
        v_delete    NUMBER := 0;
        v_result    NUMBER := 0;
        v_manual    NUMBER := 0;
        v_manual_rs NUMBER := 0;
        v_type      NUMBER;
        -- SUGGESTION: the Forms key uses :VSSL_CNTNRS.MFST_DT without a mask (session date format); kept
        v_key       VARCHAR2(200) := c.mfst.port_cd || '!' || c.mfst.mfst_type || '!' || c.mfst.mfst_nbr || '!'
                                     || TO_CHAR(c.mfst.mfst_dt) || '!' || c.cntnr.cntnr_seq;
    BEGIN
        FOR r IN (SELECT ci.inspct_actn_cd a, ci.inspct_result_cd s FROM vssl_cntnr_inspcts ci
                   WHERE ci.port_cd = c.mfst.port_cd AND ci.mfst_type = c.mfst.mfst_type
                     AND ci.mfst_nbr = c.mfst.mfst_nbr AND ci.mfst_dt = c.mfst.mfst_dt) LOOP
            v_flag := 1;
            IF NOT ((r.a = 5 AND r.s = 9) OR (r.a = 0 AND r.s = 0) OR (r.a = 1 AND r.s = 4)) THEN
                v_delete := 1;
            END IF;
            IF r.a = 1 AND r.s <> 4 THEN v_delete := 1; v_result := 1; END IF;
            IF r.a = 5 AND r.s = 8 THEN v_delete := 1; v_manual := 1; END IF;
            IF r.a = 2 THEN v_delete := 1; v_manual_rs := 1; END IF;
        END LOOP;
        IF v_flag <> 1 THEN
            RETURN;
        ELSIF v_result = 1 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE('يوجد نتائج  لفحص الحاوية   لا يمكن حذفها');
        ELSIF v_manual_rs = 1 OR v_manual = 1 THEN
            v_type := CASE WHEN v_manual_rs = 1 THEN 20 ELSE 17 END;
            p_message := CASE WHEN v_manual_rs = 1 THEN 'يوجد نتيجة فحص  يدوي  سيتم الغاء فحص الاشعة فقط'
                              ELSE 'يوجد اختيار فحص  يدوي واشعة  سيتم الغاء فحص الاشعة فقط' END;
            DELETE FROM vssl_cntnr_inspcts ci
             WHERE ci.port_cd = c.mfst.port_cd AND ci.mfst_type = c.mfst.mfst_type AND ci.mfst_nbr = c.mfst.mfst_nbr
               AND ci.mfst_dt = c.mfst.mfst_dt AND ci.inspct_actn_cd = 5 AND ci.inspct_result_cd IN (8, 9);
            UPDATE vssl_cntnrs xx SET xx.inspct_reasons_cd = NULL, xx.inspct_reasons = NULL
             WHERE EXISTS (SELECT 1 FROM vssl_bl_items b
                            WHERE b.port_cd = xx.port_cd AND b.mfst_type = xx.mfst_type AND b.mfst_nbr = xx.mfst_nbr
                              AND b.mfst_dt = xx.mfst_dt AND b.cntnr_seq = xx.cntnr_seq AND b.port_cd = c.bl.port_cd
                              AND b.mfst_type = c.bl.mfst_type AND b.mfst_nbr = c.bl.mfst_nbr
                              AND b.mfst_dt = c.bl.mfst_dt AND b.bl_seq = c.bl.bl_seq);
            add_activity(c_subject_cntnr, v_type, v_key, c.curr_port, c.user_id, c.ws_id);
            p_message := p_message || CHR(10) || 'تم الغاء الاختيار للاشعة بنجاح';
        ELSIF v_delete = 0 THEN
            -- SUGGESTION: Forms removes every inspection and transfer reason of the manifest, not only of the BL
            DELETE FROM vssl_cntnr_inspcts ci
             WHERE ci.port_cd = c.mfst.port_cd AND ci.mfst_type = c.mfst.mfst_type AND ci.mfst_nbr = c.mfst.mfst_nbr
               AND ci.mfst_dt = c.mfst.mfst_dt;
            UPDATE vssl_cntnrs xx SET xx.inspct_reasons_cd = NULL, xx.inspct_reasons = NULL
             WHERE xx.port_cd = c.mfst.port_cd AND xx.mfst_type = c.mfst.mfst_type AND xx.mfst_nbr = c.mfst.mfst_nbr
               AND xx.mfst_dt = c.mfst.mfst_dt;
            add_activity(c_subject_cntnr, 8, v_key, c.curr_port, c.user_id, c.ws_id);
            p_message := 'تم الالغاء بنجاح';
        END IF;
    END cancel_xray;

    -- EXEC_FUN_CD_04453: X-ray transfer (VSSL_CNTNR_INSPCTS action 5 / result 9) of one container
    PROCEDURE xray_transfer_container (p_mfst      IN vssl_mfsts%ROWTYPE,
                                       p_cntnr_seq IN NUMBER,
                                       p_reason_cd IN NUMBER,
                                       p_reasons   IN VARCHAR2,
                                       p_user_id   IN VARCHAR2)
    IS
        v_seq    NUMBER;
        v_exists NUMBER;
    BEGIN
        SELECT NVL(MAX(ci.inspct_actn_seq), 0) + 1,
               COUNT(CASE WHEN ci.inspct_actn_cd = 5 AND ci.inspct_result_cd = 9 THEN 1 END)
          INTO v_seq, v_exists FROM vssl_cntnr_inspcts ci
         WHERE ci.port_cd = p_mfst.port_cd AND ci.mfst_type = p_mfst.mfst_type AND ci.mfst_nbr = p_mfst.mfst_nbr
           AND ci.mfst_dt = p_mfst.mfst_dt AND ci.cntnr_seq = p_cntnr_seq;
        IF v_exists > 0 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE('هذه الحاوية سبق اختيارها للفحص بالاشعة من قبل ، ولا يمكن إدخالها مرة اخرى ');
        END IF;
        INSERT INTO vssl_cntnr_inspcts (port_cd, mfst_type, mfst_nbr, mfst_dt, cntnr_seq, inspct_actn_seq, inspct_actn_cd,
                                        inspct_result_cd, inspct_sta_cd, inspct_actn_date, inspct_actn_time, user_id,
                                        user_port_cd, auto_select_flag)
        VALUES (p_mfst.port_cd, p_mfst.mfst_type, p_mfst.mfst_nbr, p_mfst.mfst_dt, p_cntnr_seq, v_seq, 5, 9, 1,
                hijdate_db.cur_hij_date, SYSDATE, p_user_id, p_mfst.port_cd, 2);
        UPDATE vssl_cntnrs vc SET vc.inspct_reasons_cd = p_reason_cd, vc.inspct_reasons = p_reasons
         WHERE vc.port_cd = p_mfst.port_cd AND vc.mfst_type = p_mfst.mfst_type AND vc.mfst_nbr = p_mfst.mfst_nbr
           AND vc.mfst_dt = p_mfst.mfst_dt AND vc.cntnr_seq = p_cntnr_seq;
    END xray_transfer_container;

    -- EXEC_FUN_CD_04453: the reason of the transfer (5 = other needs its text, else none)
    FUNCTION xray_reason_error (p_reason_cd IN NUMBER, p_reasons IN VARCHAR2) RETURN VARCHAR2
    IS
    BEGIN
        IF p_reason_cd IS NULL THEN
            RETURN 'يجب إدخال حقل سبب التحويل للأشعة';
        ELSIF p_reason_cd = 5 AND p_reasons IS NULL THEN
            RETURN 'يجب إدخال السبب طالما كان حقل سبب التحويل يساوى أخرى';
        ELSIF p_reason_cd <> 5 AND p_reasons IS NOT NULL THEN
            RETURN 'يجب عدم إدخال السبب طالما كان حقل سبب التحويل لا يساوى أخرى';
        END IF;
        RETURN NULL;
    END xray_reason_error;

    -- the manifest chosen by CALL_VSSL_MNFST_LOV (LOV_OPEN_MANIFESTS returns its ROWID)
    FUNCTION target_manifest (p_rowid IN VARCHAR2) RETURN vssl_mfsts%ROWTYPE
    IS
        v_row vssl_mfsts%ROWTYPE;
    BEGIN
        SELECT * INTO v_row FROM vssl_mfsts vm WHERE vm.ROWID = CHARTOROWID(FORMS_APX.ROWID_FROM_URL(p_rowid));
        RETURN v_row;
    END target_manifest;

    -- the frame of an agent in the target manifest: one BL / container more, or a new frame (activity 18-2-2 / 18-2-1)
    PROCEDURE copy_frame_count (c IN t_function, p_target IN vssl_mfsts%ROWTYPE, p_agent IN NUMBER, p_bls IN NUMBER,
                                p_cntnrs IN NUMBER, p_export IN BOOLEAN)
    IS
        v_key VARCHAR2(200) := manifest_key(p_target) || '!' || p_agent;
        v_export_flag NUMBER := CASE WHEN p_export THEN 1 ELSE 0 END; -- BOOLEAN is not allowed in SQL (ORA-00920)
    BEGIN
        UPDATE mfst_frames mf
           SET mf.agnt_tot_bls = mf.agnt_tot_bls + p_bls, mf.agnt_tot_cntnrs = mf.agnt_tot_cntnrs + p_cntnrs
         WHERE mf.port_cd = p_target.port_cd AND mf.mfst_type = p_target.mfst_type AND mf.mfst_nbr = p_target.mfst_nbr
           AND mf.mfst_dt = p_target.mfst_dt AND mf.shpg_agnt_nbr = p_agent;
        IF SQL%ROWCOUNT > 0 THEN
            add_activity(2, 2, v_key, c.curr_port, c.user_id, c.ws_id);
        ELSE
            INSERT INTO mfst_frames (port_cd, mfst_type, mfst_nbr, mfst_dt, excess_bls, shpg_agnt_nbr, agnt_tot_bls,
                                     agnt_tot_cntnrs, shortage_bls, dest_port_cd, srce_site, edi_sta_cd)
            VALUES (p_target.port_cd, p_target.mfst_type, p_target.mfst_nbr, p_target.mfst_dt, 0, p_agent, p_bls, p_cntnrs,
                    0, CASE WHEN v_export_flag = 0 THEN c.bl.dest_port_cd END, CASE WHEN v_export_flag = 0 THEN c.bl.srce_site END,
                    CASE WHEN v_export_flag = 0 THEN 1 END);
            add_activity(2, 1, v_key, c.curr_port, c.user_id, c.ws_id);
        END IF;
    END copy_frame_count;

    -- PU TRNFR_BL_TO_ANTHR_MFST (p_export FALSE) / RE_EXPORT_BILL (p_export TRUE, export manifest of the user's port):
    -- the owner, the BL, the frames, the containers and the items written in the target manifest; the stage of the
    -- new BL is 4 when its data are right, else 3 (returned to the agent)
    PROCEDURE copy_bl (c IN t_function, p_target IN vssl_mfsts%ROWTYPE, p_export IN BOOLEAN, p_new_stage OUT NUMBER)
    IS
        v_std       bl_owners.owner_std_name%TYPE;
        v_owner     NUMBER;
        v_bl_seq    NUMBER;
        v_cntnr_seq NUMBER;
        v_cntnr     vssl_cntnrs%ROWTYPE;
        v_error     VARCHAR2(1000);
        v_tkey      VARCHAR2(200) := manifest_key(p_target);
        v_export_flag NUMBER := CASE WHEN p_export THEN 1 ELSE 0 END; -- BOOLEAN is not allowed in SQL (ORA-00920)
    BEGIN
        SELECT bo.owner_std_name INTO v_std FROM bl_owners bo
         WHERE bo.port_cd = c.bl.port_cd AND bo.mfst_type = c.bl.mfst_type AND bo.mfst_nbr = c.bl.mfst_nbr
           AND bo.mfst_dt = c.bl.mfst_dt AND bo.owner_nbr = c.bl.owner_nbr;
        BEGIN
            SELECT bo.owner_nbr INTO v_owner FROM bl_owners bo
             WHERE bo.port_cd = p_target.port_cd AND bo.mfst_type = p_target.mfst_type AND bo.mfst_nbr = p_target.mfst_nbr
               AND bo.mfst_dt = p_target.mfst_dt AND bo.owner_std_name = v_std;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                SELECT NVL(MAX(bo.owner_nbr), 0) + 1 INTO v_owner FROM bl_owners bo
                 WHERE bo.port_cd = p_target.port_cd AND bo.mfst_type = p_target.mfst_type
                   AND bo.mfst_nbr = p_target.mfst_nbr AND bo.mfst_dt = p_target.mfst_dt;
                INSERT INTO bl_owners (port_cd, mfst_type, mfst_nbr, mfst_dt, owner_nbr, owner_name, owner_std_name,
                                       fp_port_type_cd, fp_ctry_cd, fp_port_cd, impr_nbr, owner_adrs, tel_nbr, fax_nbr,
                                       pstl_nbr, pob_nbr, ctry_cd, city_cd, dest_port_cd, srce_site, owner_eng_name)
                SELECT p_target.port_cd, p_target.mfst_type, p_target.mfst_nbr, p_target.mfst_dt, v_owner, bo.owner_name,
                       bo.owner_std_name, bo.fp_port_type_cd, bo.fp_ctry_cd, bo.fp_port_cd, bo.impr_nbr, bo.owner_adrs,
                       bo.tel_nbr, bo.fax_nbr, bo.pstl_nbr, bo.pob_nbr, bo.ctry_cd, bo.city_cd,
                       CASE WHEN v_export_flag = 0 THEN bo.dest_port_cd END, CASE WHEN v_export_flag = 0 THEN bo.srce_site END,
                       bo.owner_eng_name
                  FROM bl_owners bo
                 WHERE bo.port_cd = c.bl.port_cd AND bo.mfst_type = c.bl.mfst_type AND bo.mfst_nbr = c.bl.mfst_nbr
                   AND bo.mfst_dt = c.bl.mfst_dt AND bo.owner_nbr = c.bl.owner_nbr;
                add_activity(c_subject_owner, 1, v_tkey || '!' || v_owner, c.curr_port, c.user_id, c.ws_id);
        END;
        SELECT NVL(MAX(vb.bl_seq), 0) + 1 INTO v_bl_seq FROM vssl_bls vb
         WHERE vb.port_cd = p_target.port_cd AND vb.mfst_type = p_target.mfst_type AND vb.mfst_nbr = p_target.mfst_nbr
           AND vb.mfst_dt = p_target.mfst_dt;
        INSERT INTO vssl_bls (port_cd, mfst_type, mfst_nbr, mfst_dt, bl_seq, dlvry_port_cd, bl_stg_cd, owner_nbr, ctry_cd,
                              frgn_port_cd, frgn_port_type_cd, shpg_agnt_nbr, dcltn_isn, buyer_nbr, bl_nbr, bl_sta_cd,
                              vb_type, bl_shpmt_gnrl_desc, bl_tot_items, bl_tot_kg_wgt, shpmt_type_cd, bl_rmrks,
                              bl_shpr_name, strg_loc_cd, bl_unld_dt, bl_cntnrs_qty, pnlty_sta, cons_arbc_name,
                              cons_eng_name, tons_qty, barrels_qty, cncntrtn_lvl, oil_unld_port_sta, dest_port_cd,
                              srce_site, stats_dcltn_isn, edi_sta_cd, port_cntrctr_cd)
        SELECT p_target.port_cd, p_target.mfst_type, p_target.mfst_nbr, p_target.mfst_dt, v_bl_seq, p_target.port_cd, 4,
               v_owner, vb.ctry_cd, vb.frgn_port_cd, vb.frgn_port_type_cd, vb.shpg_agnt_nbr, vb.dcltn_isn, vb.buyer_nbr,
               vb.bl_nbr, vb.bl_sta_cd, CASE WHEN v_export_flag = 1 THEN 2 ELSE vb.vb_type END, vb.bl_shpmt_gnrl_desc,
               vb.bl_tot_items, vb.bl_tot_kg_wgt, CASE WHEN v_export_flag = 1 THEN 9 ELSE vb.shpmt_type_cd END, vb.bl_rmrks,
               CASE WHEN v_export_flag = 0 THEN vb.bl_shpr_name END, CASE WHEN v_export_flag = 1 THEN 0 ELSE vb.strg_loc_cd END,
               vb.bl_unld_dt, vb.bl_cntnrs_qty, 0, vb.cons_arbc_name, vb.cons_eng_name, vb.tons_qty, vb.barrels_qty,
               vb.cncntrtn_lvl, vb.oil_unld_port_sta, CASE WHEN v_export_flag = 0 THEN vb.dest_port_cd END,
               CASE WHEN v_export_flag = 0 THEN vb.srce_site END, vb.stats_dcltn_isn,
               CASE WHEN v_export_flag = 0 THEN vb.edi_sta_cd END, vb.port_cntrctr_cd
          FROM vssl_bls vb
         WHERE vb.port_cd = c.bl.port_cd AND vb.mfst_type = c.bl.mfst_type AND vb.mfst_nbr = c.bl.mfst_nbr
           AND vb.mfst_dt = c.bl.mfst_dt AND vb.bl_seq = c.bl.bl_seq;
        add_activity(c_subject_bl, 1, v_tkey || '!' || v_bl_seq, c.curr_port, c.user_id, c.ws_id);
        copy_frame_count(c, p_target, c.bl.shpg_agnt_nbr, 1, 0, p_export);
        FOR i IN (SELECT * FROM vssl_bl_items vbi
                   WHERE vbi.port_cd = c.bl.port_cd AND vbi.mfst_type = c.bl.mfst_type AND vbi.mfst_nbr = c.bl.mfst_nbr
                     AND vbi.mfst_dt = c.bl.mfst_dt AND vbi.bl_seq = c.bl.bl_seq) LOOP
            v_cntnr_seq := NULL;
            IF i.cntnr_seq IS NOT NULL THEN
                v_cntnr := cntnr_row(c.mfst, i.cntnr_seq);
                BEGIN
                    SELECT vc.cntnr_seq INTO v_cntnr_seq FROM vssl_cntnrs vc
                     WHERE vc.port_cd = p_target.port_cd AND vc.mfst_type = p_target.mfst_type
                       AND vc.mfst_nbr = p_target.mfst_nbr AND vc.mfst_dt = p_target.mfst_dt
                       AND vc.cntnr_mrk = v_cntnr.cntnr_mrk;
                EXCEPTION
                    WHEN NO_DATA_FOUND THEN
                        SELECT NVL(MAX(vc.cntnr_seq), 0) + 1 INTO v_cntnr_seq FROM vssl_cntnrs vc
                         WHERE vc.port_cd = p_target.port_cd AND vc.mfst_type = p_target.mfst_type
                           AND vc.mfst_nbr = p_target.mfst_nbr AND vc.mfst_dt = p_target.mfst_dt;
                        INSERT INTO vssl_cntnrs (port_cd, mfst_type, mfst_nbr, mfst_dt, cntnr_seq, cntnr_type_cd,
                                                 shpg_agnt_nbr, cntnr_mrk, actl_tare_wt, goods_wt, cntnr_rmrks,
                                                 shpmt_type_cd, strg_loc_cd, cntnr_in_out_cd, ownership_type_cd,
                                                 dest_port_cd, srce_site)
                        VALUES (p_target.port_cd, p_target.mfst_type, p_target.mfst_nbr, p_target.mfst_dt, v_cntnr_seq,
                                v_cntnr.cntnr_type_cd, v_cntnr.shpg_agnt_nbr, v_cntnr.cntnr_mrk, v_cntnr.actl_tare_wt,
                                v_cntnr.goods_wt, v_cntnr.cntnr_rmrks,
                                CASE WHEN v_export_flag = 1 THEN 5 ELSE v_cntnr.shpmt_type_cd END,
                                CASE WHEN v_export_flag = 1 THEN 0 ELSE v_cntnr.strg_loc_cd END, v_cntnr.cntnr_in_out_cd,
                                v_cntnr.ownership_type_cd, CASE WHEN v_export_flag = 0 THEN v_cntnr.dest_port_cd END,
                                CASE WHEN v_export_flag = 0 THEN v_cntnr.srce_site END);
                        add_activity(c_subject_cntnr, 1, v_tkey || '!' || v_cntnr_seq, c.curr_port, c.user_id, c.ws_id);
                        copy_frame_count(c, p_target, v_cntnr.shpg_agnt_nbr, 0, 1, p_export);
                END;
            END IF;
            INSERT INTO vssl_bl_items (port_cd, mfst_type, mfst_nbr, mfst_dt, bl_seq, item_seq, gds_type_cd, pkg_type_cd,
                                       cntnr_seq, item_gds_desc, regstrd_qty, actl_qty, actl_wgt, qty_balc, regstrd_wt,
                                       wt_balc, item_mark, danger_sta_cd, item_sta_cd, strg_loc_cd, dest_port_cd,
                                       srce_site, variance_qty, variance_wt, variance_sta_cd)
            VALUES (p_target.port_cd, p_target.mfst_type, p_target.mfst_nbr, p_target.mfst_dt, v_bl_seq, i.item_seq,
                    i.gds_type_cd, i.pkg_type_cd, v_cntnr_seq, i.item_gds_desc, i.regstrd_qty, i.actl_qty, i.actl_wgt,
                    i.qty_balc, i.regstrd_wt, i.wt_balc, i.item_mark, i.danger_sta_cd, i.item_sta_cd,
                    CASE WHEN v_export_flag = 1 THEN 0 ELSE i.strg_loc_cd END, CASE WHEN v_export_flag = 0 THEN i.dest_port_cd END,
                    CASE WHEN v_export_flag = 0 THEN i.srce_site END, i.variance_qty, i.variance_wt, i.variance_sta_cd);
        END LOOP;
        IF NOT p_export THEN                                   -- only the transfer copies the item entries
            INSERT INTO bl_item_entries (port_cd, mfst_type, mfst_nbr, mfst_dt, bl_seq, item_seq, entry_dt, entry_seq,
                                         entry_type_cd, entrd_qty, entrd_wt, entry_loc_cd, entry_rmrks)
            SELECT p_target.port_cd, p_target.mfst_type, p_target.mfst_nbr, p_target.mfst_dt, v_bl_seq, bie.item_seq,
                   bie.entry_dt, bie.entry_seq, bie.entry_type_cd, bie.entrd_qty, bie.entrd_wt, bie.entry_loc_cd,
                   bie.entry_rmrks
              FROM bl_item_entries bie
             WHERE bie.port_cd = c.bl.port_cd AND bie.mfst_type = c.bl.mfst_type AND bie.mfst_nbr = c.bl.mfst_nbr
               AND bie.mfst_dt = c.bl.mfst_dt AND bie.bl_seq = c.bl.bl_seq;
        END IF;
        p_new_stage := 4;
        IF NVL(c.bl.bl_cntnrs_qty, 0) > 0
           AND bl_containers_error(p_target.port_cd, p_target.mfst_nbr, p_target.mfst_dt, p_target.mfst_type,
                                   v_bl_seq) IS NOT NULL THEN
            p_new_stage := 3;
        END IF;
        IF p_new_stage = 4 AND sea_shpmt.accept_special_bl(p_target.port_cd, p_target.mfst_nbr, p_target.mfst_dt,
                                                           p_target.mfst_type, v_bl_seq, v_error) = 0 THEN
            p_new_stage := 3;
        END IF;
        UPDATE vssl_bls vb SET vb.bl_stg_cd = p_new_stage
         WHERE vb.port_cd = p_target.port_cd AND vb.mfst_type = p_target.mfst_type AND vb.mfst_nbr = p_target.mfst_nbr
           AND vb.mfst_dt = p_target.mfst_dt AND vb.bl_seq = v_bl_seq;
    END copy_bl;

    -- PU BL_PARTATIONS(BL_COUNT): the split of the BL into the new BLs <BL_SEQ> + 0.01 * i with the items of round i
    -- (collection COLLECTION_BL_DECOMP: n001 = round, n002 = ITEM_SEQ); the old BL gets status 10 and loses its items
    PROCEDURE bl_partitions (c IN t_function, p_count IN NUMBER)
    IS
        v_bl_seq NUMBER := c.bl.bl_seq;
        v_items  NUMBER;
        v_wgt    NUMBER;
        v_cntnrs NUMBER;
        v_type   NUMBER;
    BEGIN
        enable_mafame(c.mfst);
        UPDATE mfst_frames mf SET mf.agnt_tot_bls = mf.agnt_tot_bls + p_count
         WHERE mf.port_cd = c.bl.port_cd AND mf.mfst_type = c.bl.mfst_type AND mf.mfst_nbr = c.bl.mfst_nbr
           AND mf.mfst_dt = c.bl.mfst_dt AND mf.shpg_agnt_nbr = c.bl.shpg_agnt_nbr;
        FOR i IN 1 .. p_count LOOP
            v_bl_seq := v_bl_seq + 0.01;
            INSERT INTO vssl_bls (bl_seq, port_cd, mfst_type, mfst_nbr, mfst_dt, dlvry_port_cd, bl_stg_cd, owner_nbr,
                                  ctry_cd, frgn_port_cd, frgn_port_type_cd, shpg_agnt_nbr, dcltn_isn, buyer_nbr, bl_nbr,
                                  bl_sta_cd, vb_type, bl_shpmt_gnrl_desc, bl_tot_items, bl_tot_kg_wgt, shpmt_type_cd,
                                  bl_rmrks, bl_shpr_name, strg_loc_cd, bl_unld_dt, bl_cntnrs_qty, pnlty_sta,
                                  cons_arbc_name, cons_eng_name, tons_qty, barrels_qty, cncntrtn_lvl)
            VALUES (v_bl_seq, c.bl.port_cd, c.bl.mfst_type, c.bl.mfst_nbr, c.bl.mfst_dt, c.bl.dlvry_port_cd, c.bl.bl_stg_cd,
                    c.bl.owner_nbr, c.bl.ctry_cd, c.bl.frgn_port_cd, c.bl.frgn_port_type_cd, c.bl.shpg_agnt_nbr,
                    c.bl.dcltn_isn, c.bl.buyer_nbr, c.bl.bl_nbr || '-' || TO_CHAR(i),
                    CASE WHEN c.curr_port = c.mfst.port_cd THEN 1 ELSE 21 END, c.bl.vb_type, c.bl.bl_shpmt_gnrl_desc,
                    c.bl.bl_tot_items, c.bl.bl_tot_kg_wgt, 2, c_split_remark, c.bl.bl_shpr_name, c.bl.strg_loc_cd,
                    c.bl.bl_unld_dt, c.bl.bl_cntnrs_qty, c.bl.pnlty_sta, c.bl.cons_arbc_name, c.bl.cons_eng_name,
                    c.bl.tons_qty, c.bl.barrels_qty, c.bl.cncntrtn_lvl);
            FOR r IN (SELECT col.n002 item_seq FROM apex_collections col
                       WHERE col.collection_name = 'COLLECTION_BL_DECOMP' AND col.n001 = i) LOOP
                INSERT INTO vssl_bl_items (port_cd, mfst_type, mfst_nbr, mfst_dt, bl_seq, item_seq, gds_type_cd,
                                           pkg_type_cd, cntnr_seq, item_gds_desc, regstrd_qty, actl_qty, actl_wgt,
                                           qty_balc, regstrd_wt, wt_balc, item_mark, danger_sta_cd, item_sta_cd,
                                           strg_loc_cd)
                SELECT vbi.port_cd, vbi.mfst_type, vbi.mfst_nbr, vbi.mfst_dt, v_bl_seq, vbi.item_seq, vbi.gds_type_cd,
                       vbi.pkg_type_cd, vbi.cntnr_seq, vbi.item_gds_desc, vbi.regstrd_qty, vbi.actl_qty, vbi.actl_wgt,
                       vbi.qty_balc, vbi.regstrd_wt, vbi.wt_balc, vbi.item_mark, vbi.danger_sta_cd, vbi.item_sta_cd,
                       vbi.strg_loc_cd
                  FROM vssl_bl_items vbi
                 WHERE vbi.port_cd = c.bl.port_cd AND vbi.mfst_type = c.bl.mfst_type AND vbi.mfst_nbr = c.bl.mfst_nbr
                   AND vbi.mfst_dt = c.bl.mfst_dt AND vbi.bl_seq = c.bl.bl_seq AND vbi.item_seq = r.item_seq;
                UPDATE vssl_cntnrs vc SET vc.shpmt_type_cd = 2
                 WHERE vc.port_cd = c.bl.port_cd AND vc.mfst_type = c.bl.mfst_type AND vc.mfst_nbr = c.bl.mfst_nbr
                   AND vc.mfst_dt = c.bl.mfst_dt
                   AND vc.cntnr_seq = (SELECT vbi.cntnr_seq FROM vssl_bl_items vbi
                                        WHERE vbi.port_cd = c.bl.port_cd AND vbi.mfst_type = c.bl.mfst_type
                                          AND vbi.mfst_nbr = c.bl.mfst_nbr AND vbi.mfst_dt = c.bl.mfst_dt
                                          AND vbi.bl_seq = c.bl.bl_seq AND vbi.item_seq = r.item_seq);
                DELETE FROM vssl_bl_items vbi
                 WHERE vbi.port_cd = c.bl.port_cd AND vbi.mfst_type = c.bl.mfst_type AND vbi.mfst_nbr = c.bl.mfst_nbr
                   AND vbi.mfst_dt = c.bl.mfst_dt AND vbi.bl_seq = c.bl.bl_seq AND vbi.item_seq = r.item_seq;
            END LOOP;
            SELECT COUNT(*), SUM(vbi.actl_wgt), COUNT(DISTINCT vbi.cntnr_seq) INTO v_items, v_wgt, v_cntnrs
              FROM vssl_bl_items vbi
             WHERE vbi.port_cd = c.bl.port_cd AND vbi.mfst_type = c.bl.mfst_type AND vbi.mfst_nbr = c.bl.mfst_nbr
               AND vbi.mfst_dt = c.bl.mfst_dt AND vbi.bl_seq = v_bl_seq;
            v_type := CASE WHEN v_cntnrs = 0 THEN 4 WHEN v_cntnrs = 1 THEN 2 ELSE 1 END;
            UPDATE vssl_bls vb
               SET vb.bl_tot_items = v_items, vb.bl_tot_kg_wgt = v_wgt, vb.bl_cntnrs_qty = v_cntnrs,
                   vb.shpmt_type_cd = v_type
             WHERE vb.port_cd = c.bl.port_cd AND vb.mfst_type = c.bl.mfst_type AND vb.mfst_nbr = c.bl.mfst_nbr
               AND vb.mfst_dt = c.bl.mfst_dt AND vb.bl_seq = v_bl_seq;
            UPDATE vssl_cntnrs vc SET vc.shpmt_type_cd = v_type
             WHERE vc.port_cd = c.bl.port_cd AND vc.mfst_type = c.bl.mfst_type AND vc.mfst_nbr = c.bl.mfst_nbr
               AND vc.mfst_dt = c.bl.mfst_dt
               AND vc.cntnr_seq IN (SELECT vbi.cntnr_seq FROM vssl_bl_items vbi
                                     WHERE vbi.port_cd = c.bl.port_cd AND vbi.mfst_type = c.bl.mfst_type
                                       AND vbi.mfst_nbr = c.bl.mfst_nbr AND vbi.mfst_dt = c.bl.mfst_dt
                                       AND vbi.bl_seq = v_bl_seq AND vbi.cntnr_seq IS NOT NULL);
        END LOOP;
        UPDATE vssl_bls vb SET vb.bl_sta_cd = 10
         WHERE vb.port_cd = c.bl.port_cd AND vb.mfst_type = c.bl.mfst_type AND vb.mfst_nbr = c.bl.mfst_nbr
           AND vb.mfst_dt = c.bl.mfst_dt AND vb.bl_seq = c.bl.bl_seq;
        DELETE FROM vssl_bl_items vbi                          -- SUGGESTION: items given to no new BL are lost (Forms)
         WHERE vbi.port_cd = c.bl.port_cd AND vbi.mfst_type = c.bl.mfst_type AND vbi.mfst_nbr = c.bl.mfst_nbr
           AND vbi.mfst_dt = c.bl.mfst_dt AND vbi.bl_seq = c.bl.bl_seq;
        add_activity(c_subject_bl, 31, manifest_key(c.mfst) || '!' || c.bl.bl_seq, c.curr_port, c.user_id, c.ws_id);
        sea_shpmt.disable_mafame;
    END bl_partitions;

    -- PU CHECK_ITEMS_SHACIH + CHECK_OP: the chassis pattern of ITEM_MARK, parts #<first>+<step># / #<first>-<step>#
    FUNCTION chassis_pattern_valid (p_mark IN VARCHAR2) RETURN BOOLEAN
    IS
        v_rest  VARCHAR2(1000) := p_mark;
        v_check VARCHAR2(1000);
        v_start NUMBER;
        v_end   NUMBER;
    BEGIN
        IF p_mark IS NULL OR INSTR(p_mark, '#') <= 0 OR INSTR(p_mark, '#', 1, 2) <= 0 THEN
            RETURN FALSE;
        END IF;
        WHILE v_rest IS NOT NULL LOOP
            v_start := INSTR(v_rest, '#');
            v_end := INSTR(v_rest, '#', 1, 2);
            IF v_start > 0 AND v_end > 0 THEN
                v_check := SUBSTR(v_rest, v_start + 1, v_end - v_start - 1);
                v_rest := SUBSTR(v_rest, v_end + 1);
                IF LENGTH(v_check) < 3 OR (INSTR(v_check, '+') = 0 AND INSTR(v_check, '-') = 0) THEN
                    RETURN FALSE;
                END IF;
            ELSIF v_start = 0 AND v_end = 0 THEN
                RETURN TRUE;
            ELSE
                RETURN FALSE;
            END IF;
        END LOOP;
        RETURN TRUE;
    EXCEPTION
        WHEN OTHERS THEN
            RETURN FALSE;
    END chassis_pattern_valid;

    -- PU INSERT_CHASIH_GROUP: the mark of item i of the group (each #<first>+<step># part = first + step * (i - 1))
    FUNCTION chassis_mark (p_mark IN VARCHAR2, p_index IN NUMBER) RETURN VARCHAR2
    IS
        v_rest  VARCHAR2(1000) := p_mark;
        v_mark  VARCHAR2(1000);
        v_check VARCHAR2(1000);
        v_start NUMBER;
        v_end   NUMBER;
        v_op    VARCHAR2(1);
    BEGIN
        WHILE v_rest IS NOT NULL LOOP
            v_start := INSTR(v_rest, '#');
            v_end := INSTR(v_rest, '#', 1, 2);
            IF v_start > 0 AND v_end > 0 THEN
                v_mark := v_mark || SUBSTR(v_rest, 1, v_start - 1);
                v_check := SUBSTR(v_rest, v_start + 1, v_end - v_start - 1);
                v_rest := SUBSTR(v_rest, v_end + 1);
                v_op := CASE WHEN INSTR(v_check, '+') > 0 THEN '+' WHEN INSTR(v_check, '-') > 0 THEN '-' END;
                IF v_op = '+' THEN
                    v_mark := v_mark || (TO_NUMBER(SUBSTR(v_check, 1, INSTR(v_check, '+') - 1))
                                         + TO_NUMBER(SUBSTR(v_check, INSTR(v_check, '+') + 1)) * (p_index - 1));
                ELSIF v_op = '-' THEN
                    v_mark := v_mark || (TO_NUMBER(SUBSTR(v_check, 1, INSTR(v_check, '-') - 1))
                                         - TO_NUMBER(SUBSTR(v_check, INSTR(v_check, '-') + 1)) * (p_index - 1));
                END IF;
            ELSE
                v_mark := v_mark || v_rest;
                v_rest := NULL;
            END IF;
        END LOOP;
        RETURN v_mark;
    END chassis_mark;

    -- URL of an APEX page with the page items that exist on it (P<page>_<name> = value), as SPSS2110.page_url
    -- SUGGESTION: page_url / called_module / ard_link are the same in SPSS2110: a FORMS_APX member would serve both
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

    -- TMPLT EXECUTE_FUNCTION: the module of the function (SC_SYSTEM_OBJECTS.FUN_MODULE, SYS_TYPE 5 form / 6 report)
    PROCEDURE called_module (c IN t_function, p_file OUT VARCHAR2, p_name OUT VARCHAR2, p_seq_no OUT NUMBER)
    IS
    BEGIN
        SELECT UPPER(REGEXP_REPLACE(TRIM(t.sys_os_file_name), '\..*$', '')), t.sys_aname, t.seq_no
          INTO p_file, p_name, p_seq_no
          FROM sc_system_objects f, sc_system_objects t
         WHERE UPPER(TRIM(f.sys_os_file_name)) = c.code AND f.mainsysobj_id = c.module_id AND f.sys_status = 1
           AND t.sysobj_id = f.fun_module AND t.sys_type IN (5, 6) AND t.sys_status = 1 AND ROWNUM = 1;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_module_unknown);
    END called_module;

    -- REP.Run_Product of TMPLT EXECUTE_FUNCTION -> ardpdf link of <REPORT>_ARD.ARD_<REPORT> (standard 13-b / 13-c)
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

    -- the Form dialog of a record in the mode of a function (P2120nn_CHOSEN_FUN), the ROWID URL-safe
    FUNCTION dialog_url (p_app_id IN NUMBER, p_page IN NUMBER, p_rowid IN ROWID, p_chosen_fun IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        RETURN APEX_PAGE.GET_URL(p_application => p_app_id, p_page => p_page, p_request => 'CALLER_PARAMETERS', p_clear_cache => TO_CHAR(p_page),
                                 p_items => 'P' || p_page || '_ROW_ID,P' || p_page || '_CHOSEN_FUN',
                                 p_values => TRANSLATE(ROWIDTOCHAR(p_rowid), '+/', '-_') || ',' || p_chosen_fun,
                                 p_triggering_element => 'apex.jQuery(document)');
    END dialog_url;

    FUNCTION record_rowid (c IN t_function, p_page IN NUMBER) RETURN ROWID
    IS
        v_rowid ROWID;
    BEGIN
        IF p_page = c_page_bls AND c.bl.bl_seq IS NOT NULL THEN
            SELECT vb.ROWID INTO v_rowid FROM vssl_bls vb
             WHERE vb.port_cd = c.bl.port_cd AND vb.mfst_type = c.bl.mfst_type AND vb.mfst_nbr = c.bl.mfst_nbr
               AND vb.mfst_dt = c.bl.mfst_dt AND vb.bl_seq = c.bl.bl_seq;
        ELSIF p_page = c_page_cntnrs AND c.cntnr.cntnr_seq IS NOT NULL THEN
            SELECT vc.ROWID INTO v_rowid FROM vssl_cntnrs vc
             WHERE vc.port_cd = c.cntnr.port_cd AND vc.mfst_type = c.cntnr.mfst_type AND vc.mfst_nbr = c.cntnr.mfst_nbr
               AND vc.mfst_dt = c.cntnr.mfst_dt AND vc.cntnr_seq = c.cntnr.cntnr_seq;
        ELSIF p_page = c_page_items AND c.item.item_seq IS NOT NULL THEN
            SELECT vbi.ROWID INTO v_rowid FROM vssl_bl_items vbi
             WHERE vbi.port_cd = c.item.port_cd AND vbi.mfst_type = c.item.mfst_type AND vbi.mfst_nbr = c.item.mfst_nbr
               AND vbi.mfst_dt = c.item.mfst_dt AND vbi.bl_seq = c.item.bl_seq AND vbi.item_seq = c.item.item_seq;
        END IF;
        RETURN v_rowid;
    END record_rowid;

    -- PU CHECK_CNTNR_BL_STAGE: 2 = no BL item in the container, 0 = a BL of it is not open, 1 = a BL in correction
    FUNCTION container_bl_stage (c IN t_function) RETURN NUMBER
    IS
        v_all    NUMBER;
        v_closed NUMBER;
        v_crct   NUMBER;
    BEGIN
        SELECT COUNT(*), COUNT(CASE WHEN vb.bl_sta_cd NOT IN (0, 1, 21) THEN 1 END),
               COUNT(CASE WHEN (vb.bl_stg_cd IN (2, 3, 4, 6) AND vb.dcltn_isn IS NULL AND vb.stats_dcltn_isn IS NULL)
                               OR vb.bl_stg_cd = 8 THEN 1 END)
          INTO v_all, v_closed, v_crct
          FROM vssl_bl_items vbi, vssl_bls vb
         WHERE vbi.port_cd = vb.port_cd AND vbi.mfst_type = vb.mfst_type AND vbi.mfst_nbr = vb.mfst_nbr
           AND vbi.mfst_dt = vb.mfst_dt AND vbi.bl_seq = vb.bl_seq AND vbi.port_cd = c.mfst.port_cd
           AND vbi.mfst_type = c.mfst.mfst_type AND vbi.mfst_nbr = c.mfst.mfst_nbr AND vbi.mfst_dt = c.mfst.mfst_dt
           AND vbi.cntnr_seq = c.cntnr.cntnr_seq;
        RETURN CASE WHEN v_all = 0 THEN 2 WHEN v_closed > 0 THEN 0 WHEN v_crct > 0 THEN 1 ELSE 0 END;
    END container_bl_stage;

    -- EXEC_FUNS PRINT_SHORT_CERTFY / ISSUE_SHORT_CERTFY: the shortage certificate of the BL (VSSL_BL_SHORTAGES, number
    -- in the fiscal year) or one print more (the confirmation of the reprint is asked by the page); STANDARD.COMMIT
    PROCEDURE shortage_certificate (c IN t_function)
    IS
        v_year  DATE;
        v_error VARCHAR2(1000);
        v_nbr   NUMBER;
    BEGIN
        v_year := revenue.get_fiscal_year_start(hijdate_db.cur_hij_date, v_error);
        IF v_year IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(NVL(v_error, 'خطأ في احتساب بداية السنة المالية'));
        END IF;
        IF bl_shortage_count(c) = 0 THEN
            SELECT NVL(MAX(s.shortage_nbr), 0) + 1 INTO v_nbr FROM vssl_bl_shortages s
             WHERE TO_CHAR(s.shortage_dt, 'YYYY-MM-MI') >= TO_CHAR(v_year, 'YYYY-MM-MI');
            -- TODO: USR_ISSUE = :PARAMETER.P_USER_NAME in Forms; the user id is written here
            INSERT INTO vssl_bl_shortages (port_cd, shortage_nbr, shortage_dt, mfst_type, mfst_nbr, mfst_dt, bl_seq,
                                           print_count, usr_issue)
            VALUES (c.bl.port_cd, v_nbr, hijdate_db.cur_hij_date, c.bl.mfst_type, c.bl.mfst_nbr, c.mfst.mfst_dt,
                    c.bl.bl_seq, 1, c.user_id);
        ELSE
            UPDATE vssl_bl_shortages s SET s.print_count = s.print_count + 1
             WHERE s.port_cd = c.bl.port_cd AND s.mfst_nbr = c.mfst.mfst_nbr AND s.mfst_type = c.mfst.mfst_type
               AND s.mfst_dt = c.mfst.mfst_dt AND s.bl_seq = c.bl.bl_seq;
        END IF;
    END shortage_certificate;

    -- =========================================================================
    -- FUNCTIONS  -  public members (page 2120 functions drawer, dialogs 212002 - 212004)
    -- =========================================================================
    FUNCTION ADJ_FUNS (P_PAGE_PK      IN VARCHAR2,
                       P_FRAME_CNTNRS IN NUMBER,
                       P_MOSAFANEH    IN NUMBER)
       RETURN VARCHAR2
    IS
        v_mfst   vssl_mfsts%ROWTYPE := manifest(P_PAGE_PK);
        v_list   VARCHAR2(4000);
        v_insp   NUMBER;
        v_cntnrs NUMBER;
        v_bls    BOOLEAN;
        v_cont   BOOLEAN;
        v_items  BOOLEAN;
        PROCEDURE add (p_code IN VARCHAR2, p_ok IN BOOLEAN DEFAULT TRUE) IS
        BEGIN
            IF p_ok THEN
                v_list := v_list || CASE WHEN v_list IS NOT NULL THEN ',' END || p_code;
            END IF;
        END add;
    BEGIN
        IF v_mfst.port_cd IS NULL THEN
            RETURN NULL;
        END IF;
        -- the tab pages of CG$M_TAB_1 shown for the manifest type (SETUP_MNSFT_TYPE / CHECK_MFST_CNTNRS): a function of
        -- a hidden block cannot be chosen in Forms (its block never gets the cursor)
        v_bls := v_mfst.mfst_type <> 5;
        v_cont := v_mfst.mfst_type <> 3 AND (NVL(P_FRAME_CNTNRS, 0) > 0 OR v_mfst.mfst_type = 5);
        v_items := v_mfst.mfst_type NOT IN (3, 5);
        SELECT COUNT(*) INTO v_insp FROM vssl_cntnr_inspcts ci
         WHERE ci.port_cd = v_mfst.port_cd AND ci.mfst_type = v_mfst.mfst_type AND ci.mfst_nbr = v_mfst.mfst_nbr
           AND ci.mfst_dt = v_mfst.mfst_dt;
        SELECT COUNT(*) INTO v_cntnrs FROM vssl_cntnrs vc
         WHERE vc.port_cd = v_mfst.port_cd AND vc.mfst_type = v_mfst.mfst_type AND vc.mfst_nbr = v_mfst.mfst_nbr
           AND vc.mfst_dt = v_mfst.mfst_dt;
        add('CD25_OPEN_MSTR_FRM');
        FOR r IN (SELECT COLUMN_VALUE code FROM TABLE(apex_t_varchar2(
                      'ISSUE_SHORT_CERTFY', 'PRINT_SHORT_CERTFY', 'CD30_DSP_BL_CNTNRS', 'APPROVE_BL_CRCT', 'CD35_ACPT_SPCL_BL',
                      'BL_BACK2AGNT', 'BL_REVIW_DATA', 'SUBMIT_BL', 'CD40_CRCT_BL_UNLD_DT', 'CD45_OPEN_JRNLS_FRM',
                      'DEL_ALL_ITEMS', 'CRRCT_BL', 'BL_DECOMP', 'CRCT_BL_WT', 'CRCT_BL_NBR', 'SUP_CHNG_BL_SHPMT_GNRL_DESC',
                      'SUP_CHNG_BL_UNLD_DT', 'UPDT_ALL_ITEMS_DESC', 'CANCL_BL_INSTS', 'RE_EXPORT_PAYMENT',
                      'MODIFY_WITH_DCLTN_ATCHD', 'TRNFR_BL_TO_ANTHR_MFST', 'OPEN_BL_ACTNS_FRM', 'CRCT_UNLD_PORT',
                      'CRCT_BL_PNLTY_STAT', 'CRCT_SHPMT_TYPE', 'SHOW_BL_INSTS', 'CANCEL_BL'))) LOOP
            add(r.code, v_bls);
        END LOOP;
        add('SUP_CHNG_OWNR_NM', v_bls AND customs_setting('ALLOW_BILL_TRANSFORM', 21) <> 1);
        add('DEL_INDORSEMENT', v_bls AND customs_setting('ALLOW_BILL_TRANSFORM', 21) <> 1);
        FOR r IN (SELECT COLUMN_VALUE code FROM TABLE(apex_t_varchar2(
                      'CD10_DSP_CNTNR_BLS', 'CRRCT_CNTNR', 'CD20_CRCT_CNTNR_MRK', 'CRCT_CNTNR_WT', 'SUP_CHNG_CNTNR_TYPE',
                      'FORCE_SAVE_CNTNR', 'UPD_CNTNR_STATUS', 'CANCEL_OLD_CNTN'))) LOOP
            add(r.code, v_cont);
        END LOOP;
        FOR r IN (SELECT COLUMN_VALUE code FROM TABLE(apex_t_varchar2(
                      'CD50_INSRT_CNTNRS_GRP', 'CD55_INSRT_CHASIH_GRP', 'CRCT_ITEM_QTY', 'CRCT_ITEM_WT',
                      'SUP_CHNG_ITEM_GDS_DESC', 'SUP_CHNG_GDS_TYPE_CD', 'SUP_CHNG_PKG_TYPE_CD', 'CRCT_CHASIH',
                      'CD60_DSP_OWNR_BLS', 'CD60_DSP_OWNR_CNTNRS'))) LOOP
            add(r.code, v_items);
        END LOOP;
        add('CHNG_ITEM_CNTNR', v_items AND v_cntnrs > 0);
        add('CD_04453', (P_MOSAFANEH = 1 OR v_mfst.mfst_type = 2) AND (v_bls OR v_cont));
        add('CD_04451', (P_MOSAFANEH = 1 OR v_mfst.mfst_type = 2) AND (v_bls OR v_cont) AND v_insp >= 1);
        RETURN v_list;                                         -- CD5_TRNFR2REVIEW: disabled in every block
    END ADJ_FUNS;

    PROCEDURE CHECK_FUNCTION (FUNCTION_CODE       IN     VARCHAR2,
                              P_PAGE_PK           IN     VARCHAR2,
                              P_BL_SEQ            IN     NUMBER,
                              P_CNTNR_SEQ         IN     NUMBER,
                              P_ITEM_BL_SEQ       IN     NUMBER,
                              P_ITEM_SEQ          IN     NUMBER,
                              P_OWNER_NBR         IN     NUMBER,
                              P_CURRENT_BLOCK     IN     VARCHAR2,
                              P_MODULE_ID         IN     NUMBER,
                              V_USR_TYPE          IN     NUMBER,
                              APP_P_SHPG_AGNT_NBR IN     NUMBER,
                              P_PORT_TYPE         IN     NUMBER,
                              P_MOSAFANEH         IN     NUMBER,
                              P_CURR_PORT_CD      IN     NUMBER,
                              SSO_APP_USER        IN     VARCHAR2,
                              P_GLOBAL_V_WS_ID    IN     VARCHAR2,
                              P_CONFIRM_TEXT         OUT VARCHAR2)
    IS
        c       t_function := function_context(FUNCTION_CODE, P_PAGE_PK, P_BL_SEQ, P_CNTNR_SEQ, P_ITEM_BL_SEQ, P_ITEM_SEQ,
                                               P_OWNER_NBR, P_CURRENT_BLOCK, V_USR_TYPE, APP_P_SHPG_AGNT_NBR, P_PORT_TYPE,
                                               P_MOSAFANEH, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID, P_MODULE_ID);
        v_count NUMBER;
    BEGIN
        check_function_rules(c);
        check_function_data(c);
        IF c.code = 'UPDT_ALL_ITEMS_DESC' THEN
            P_CONFIRM_TEXT := msg(279);                        -- STR.DISPARBMSG(18,279,'CONFIRM')
        ELSIF c.code = 'CANCL_BL_INSTS' THEN
            P_CONFIRM_TEXT := msg(314);
        ELSIF c.code = 'MODIFY_WITH_DCLTN_ATCHD' THEN
            P_CONFIRM_TEXT := 'هل أنت متأكد من رغبتك في تصحيح بيانات البوليصة؟';
        ELSIF c.code = 'CANCEL_BL' THEN                        -- CALL_CANCEL_BL: two INFORMATION alerts, then CONFIRM
            P_CONFIRM_TEXT := CASE WHEN c.bl.bl_sta_cd NOT IN (1, 21) THEN 'البوليصة غير مفتحة' || CHR(10) END
                              || CASE WHEN c.bl.dcltn_isn IS NOT NULL OR c.bl.stats_dcltn_isn IS NOT NULL
                                      THEN 'البوليصة مرتبطة ببيان' || CHR(10) END
                              || 'سوف يتم إلغاء البوليصة. هل أنت متأكد؟';
        ELSIF c.code IN ('ISSUE_SHORT_CERTFY', 'PRINT_SHORT_CERTFY') THEN
            SELECT MAX(s.print_count), COUNT(*) INTO CHECK_FUNCTION.P_CONFIRM_TEXT, v_count FROM vssl_bl_shortages s
             WHERE s.port_cd = c.bl.port_cd AND s.mfst_nbr = c.mfst.mfst_nbr AND s.mfst_type = c.mfst.mfst_type
               AND s.mfst_dt = c.mfst.mfst_dt AND s.bl_seq = c.bl.bl_seq;
            P_CONFIRM_TEXT := CASE WHEN v_count > 0 THEN 'تم طباعة هذه الشهادة من قبل عدد مرات الطباعة(' || P_CONFIRM_TEXT
                                                         || ') هل تريد الاستمرار في الطباعة' END;
        ELSIF c.code = 'CD_04451' THEN                         -- STR.DISPALERT(..., 'USR_WARNING_C') before the cancel
            P_CONFIRM_TEXT := 'سيتم إلغاء التحويل للأشعة لكامل البوليصة';
        END IF;
    END CHECK_FUNCTION;

    PROCEDURE CALL_FUNCTION (FUNCTION_CODE       IN     VARCHAR2,
                             P_PAGE_PK           IN     VARCHAR2,
                             P_BL_SEQ            IN     NUMBER,
                             P_CNTNR_SEQ         IN     NUMBER,
                             P_ITEM_BL_SEQ       IN     NUMBER,
                             P_ITEM_SEQ          IN     NUMBER,
                             P_OWNER_NBR         IN     NUMBER,
                             P_CURRENT_BLOCK     IN     VARCHAR2,
                             P_MODULE_ID         IN     NUMBER,
                             V_USR_TYPE          IN     NUMBER,
                             APP_P_SHPG_AGNT_NBR IN     NUMBER,
                             P_PORT_TYPE         IN     NUMBER,
                             P_MOSAFANEH         IN     NUMBER,
                             P_CURR_PORT_CD      IN     NUMBER,
                             SSO_APP_USER        IN     VARCHAR2,
                             P_GLOBAL_V_WS_ID    IN     VARCHAR2,
                             APP_ID              IN     NUMBER,
                             P_CALL_URL             OUT VARCHAR2,
                             P_CALL_TARGET          OUT VARCHAR2,
                             P_FUNCTION_PENDING     OUT VARCHAR2)
    IS
        c       t_function := function_context(FUNCTION_CODE, P_PAGE_PK, P_BL_SEQ, P_CNTNR_SEQ, P_ITEM_BL_SEQ, P_ITEM_SEQ,
                                               P_OWNER_NBR, P_CURRENT_BLOCK, V_USR_TYPE, APP_P_SHPG_AGNT_NBR, P_PORT_TYPE,
                                               P_MOSAFANEH, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID, P_MODULE_ID);
        v_kind  VARCHAR2(10) := function_kind(UPPER(TRIM(FUNCTION_CODE)));
        v_keys  apex_t_varchar2 := apex_t_varchar2('P_PORT_CD', 'P_MFST_TYPE', 'P_MFST_NBR', 'P_MFST_DT');
        v_vals  apex_t_varchar2;
        v_file  VARCHAR2(200);
        v_name  sc_system_objects.sys_aname%TYPE;
        v_seq   NUMBER;
        v_page  NUMBER;
        v_state NUMBER;
        v_code  VARCHAR2(50);
    BEGIN
        check_function_rules(c);
        check_function_data(c);
        v_vals := apex_t_varchar2(TO_CHAR(c.mfst.port_cd), TO_CHAR(c.mfst.mfst_type), TO_CHAR(c.mfst.mfst_nbr),
                                  FORMS_APX.HIJRI_TEXT(c.mfst.mfst_dt));
        P_CALL_TARGET := 'REDIRECT';
        IF v_kind = 'RUN' THEN
            P_CALL_TARGET := 'SUBMIT';                         -- EXEC_FUNS on submit (request EXECUTE_FUNCTION)
        ELSIF v_kind = 'LIST' THEN                             -- DSP_CNTNR_BLS / DSP_BL_CNTNRS / DSP_OWNER_* / CALL_BL_INSTS
            v_page := CASE c.code WHEN 'CD10_DSP_CNTNR_BLS' THEN c_page_cntnr_bls WHEN 'CD30_DSP_BL_CNTNRS' THEN c_page_bl_cntnrs
                                  WHEN 'SHOW_BL_INSTS' THEN c_page_bl_insts ELSE c_page_owner_bls END;
            v_keys.EXTEND(3);
            v_vals.EXTEND(3);
            v_keys(5) := 'P_CNTNR_SEQ'; v_vals(5) := TO_CHAR(c.cntnr.cntnr_seq);
            v_keys(6) := CASE WHEN v_page = c_page_owner_bls THEN 'P_OWNER_NBR' ELSE 'P_BL_SEQ' END;
            v_vals(6) := CASE WHEN v_page = c_page_owner_bls THEN TO_CHAR(c.owner_nbr) ELSE TO_CHAR(c.bl.bl_seq) END;
            v_keys(7) := 'P_BL_NBR'; v_vals(7) := c.bl.bl_nbr;
            P_CALL_URL := page_url(APP_ID, v_page, v_keys, v_vals);
        ELSIF v_kind = 'MODULE' THEN                           -- CD45_OPEN_JRNLS_FRM / OPEN_BL_ACTNS_FRM (TMPLT CALL_FORM)
            called_module(c, v_file, v_name, v_seq);
            SELECT MIN(ap.page_id) INTO v_page FROM apex_application_pages ap
             WHERE ap.application_id = CALL_FUNCTION.APP_ID AND ap.page_name = v_file;
            IF v_page IS NULL THEN
                FORMS_APX.FORM_TRIGGER_FAILURE('الشاشة «' || v_name || '»' || c_msg_not_converted);
            END IF;
            P_CALL_URL := page_url(APP_ID, v_page,
                                   apex_t_varchar2('MODULE_ID', 'P_MFST_PORT_CD', 'P_MFST_NBR', 'P_MFST_DT', 'P_MFST_TYPE',
                                                   'P_BL_SEQ'),
                                   apex_t_varchar2(TO_CHAR(c.module_id), TO_CHAR(c.mfst.port_cd), TO_CHAR(c.mfst.mfst_nbr),
                                                   FORMS_APX.HIJRI_TEXT(c.mfst.mfst_dt), TO_CHAR(c.mfst.mfst_type),
                                                   CASE WHEN c.code = 'CD45_OPEN_JRNLS_FRM' THEN TO_CHAR(c.bl.bl_seq) END));
        ELSIF v_kind = 'REPORT' THEN
            shortage_certificate(c);
            called_module(c, v_file, v_name, v_seq);
            -- TODO: MISSING SOURCE the report of the function (FUN_MODULE) is not converted: <REPORT>_ARD expected
            P_CALL_URL := ard_link(v_file, apex_t_varchar2(TO_CHAR(c.bl.bl_seq), TO_CHAR(c.bl.mfst_nbr),
                                                           TO_CHAR(c.bl.mfst_dt, 'MI-MM-RRRR'), TO_CHAR(c.bl.mfst_type),
                                                           TO_CHAR(c.bl.port_cd), TO_CHAR(c.curr_port), v_name,
                                                           NVL(FORMS_APX.GET_GLOBAL('SYSTEM_OBJ'), '0') || '-' || v_seq));
            P_CALL_TARGET := '_blank';
        ELSIF v_kind = 'LETTER' THEN                           -- CALL_FORM('SUPPORT_ENTRY') first
            SUPPORT_ENTRY.OPEN_DIALOG(P_MODE => 0, P_CURR_PORT_CD => c.mfst.port_cd, P_SUPPORT_URL => P_CALL_URL);
            P_CALL_TARGET := 'SUPPORT';
            P_FUNCTION_PENDING := c.code;
        ELSE                                                   -- DIALOG: the record dialog in the function's mode
            v_code := c.code;
            IF c.code = 'CRRCT_CNTNR' THEN                     -- :GLOBAL.CRRCT_CNTNR / CHOSEN_FUN LCL_CRCT_CNTNR_WT
                v_state := container_bl_stage(c);
                IF v_state IN (1, 2) THEN
                    v_code := CASE WHEN c.cntnr.shpmt_type_cd = 8 OR v_state = 2 THEN 'CRRCT_CNTNR2' ELSE 'CRRCT_CNTNR1' END;
                ELSIF c.cntnr.shpmt_type_cd = 2
                      AND NOT (c.cntnr.dest_port_cd IS NOT NULL AND c.curr_port <> TO_NUMBER(c.cntnr.dest_port_cd)) THEN
                    v_code := 'LCL_CRCT_CNTNR_WT';
                ELSE
                    FORMS_APX.DISPLAY_ARABIC_ERROR(18, 256);
                END IF;
            ELSIF c.code = 'CD50_INSRT_CNTNRS_GRP' AND NOT (c.bl.bl_cntnrs_qty >= 2 AND c.bl.bl_tot_items >= 2) THEN
                P_CALL_TARGET := 'NONE';                       -- Forms: ELSE NULL (nothing happens)
                RETURN;
            END IF;
            v_page := CASE WHEN c.code IN ('CRRCT_CNTNR', 'FORCE_SAVE_CNTNR') THEN c_page_cntnrs
                           WHEN c.code = 'CD_04453' AND c.block = 'VSSL_CNTNRS' THEN c_page_cntnrs
                           WHEN c.code IN ('CD50_INSRT_CNTNRS_GRP', 'CD55_INSRT_CHASIH_GRP') THEN c_page_items
                           ELSE c_page_bls END;
            IF v_page = c_page_cntnrs AND c.code <> 'FORCE_SAVE_CNTNR' THEN
                require_record(c, 'VSSL_CNTNRS');
            ELSIF v_page = c_page_bls THEN
                require_record(c, 'VSSL_BLS');
            END IF;
            P_CALL_URL := dialog_url(APP_ID, v_page,
                                     CASE WHEN v_page <> c_page_items THEN record_rowid(c, v_page) END, v_code);
        END IF;
    END CALL_FUNCTION;

    PROCEDURE EXEC_FUNS (FUNCTION_CODE       IN     VARCHAR2,
                         P_PAGE_PK           IN     VARCHAR2,
                         P_BL_SEQ            IN     NUMBER,
                         P_CNTNR_SEQ         IN     NUMBER,
                         P_ITEM_BL_SEQ       IN     NUMBER,
                         P_ITEM_SEQ          IN     NUMBER,
                         P_OWNER_NBR         IN     NUMBER,
                         P_CURRENT_BLOCK     IN     VARCHAR2,
                         P_MODULE_ID         IN     NUMBER,
                         V_USR_TYPE          IN     NUMBER,
                         APP_P_SHPG_AGNT_NBR IN     NUMBER,
                         P_PORT_TYPE         IN     NUMBER,
                         P_MOSAFANEH         IN     NUMBER,
                         P_CURR_PORT_CD      IN     NUMBER,
                         SSO_APP_USER        IN     VARCHAR2,
                         P_GLOBAL_V_WS_ID    IN     VARCHAR2,
                         P_MESSAGE              OUT VARCHAR2)
    IS
        c       t_function := function_context(FUNCTION_CODE, P_PAGE_PK, P_BL_SEQ, P_CNTNR_SEQ, P_ITEM_BL_SEQ, P_ITEM_SEQ,
                                               P_OWNER_NBR, P_CURRENT_BLOCK, V_USR_TYPE, APP_P_SHPG_AGNT_NBR, P_PORT_TYPE,
                                               P_MOSAFANEH, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID, P_MODULE_ID);
        v_error VARCHAR2(1000);
        v_key   VARCHAR2(200);
    BEGIN
        check_function_rules(c);
        check_function_data(c);
        v_key := manifest_key(c.mfst) || '!' || c.bl.bl_seq;
        CASE c.code
            WHEN 'CD25_OPEN_MSTR_FRM' THEN                     -- SEA_SHPMT.REVIEW_MFST_DATA
                IF sea_shpmt.review_mfst_data(c.mfst.port_cd, c.mfst.mfst_nbr, c.mfst.mfst_dt, c.mfst.mfst_type,
                                              v_error) > 0 THEN
                    P_MESSAGE := msg(257);
                ELSE
                    FORMS_APX.DISPLAY_ARABIC_ERROR(18, 258);
                END IF;
            WHEN 'BL_REVIW_DATA' THEN
                IF sea_shpmt.review_bl_data(c.mfst.port_cd, c.mfst.mfst_nbr, c.mfst.mfst_dt, c.mfst.mfst_type,
                                            c.bl.bl_seq, v_error) > 0 THEN
                    P_MESSAGE := msg(257);
                ELSE
                    FORMS_APX.DISPLAY_ARABIC_ERROR(18, 258);
                END IF;
            WHEN 'APPROVE_BL_CRCT' THEN accept_bl(c, 42, P_MESSAGE);
            WHEN 'CD35_ACPT_SPCL_BL' THEN accept_bl(c, 4, P_MESSAGE);
            WHEN 'SUBMIT_BL' THEN submit_bl(c, P_MESSAGE);
            WHEN 'BL_BACK2AGNT' THEN
                bl_function_commit(c);
                UPDATE vssl_bls vb SET vb.bl_stg_cd = 3
                 WHERE vb.port_cd = c.mfst.port_cd AND vb.mfst_type = c.mfst.mfst_type AND vb.mfst_nbr = c.mfst.mfst_nbr
                   AND vb.mfst_dt = c.mfst.mfst_dt AND vb.bl_seq = c.bl.bl_seq;
            WHEN 'DEL_ALL_ITEMS' THEN                          -- PU BL_DEL_ALL_ITEMS
                enable_mafame(c.mfst);
                DELETE FROM vssl_bl_items vbi
                 WHERE vbi.port_cd = c.mfst.port_cd AND vbi.mfst_type = c.mfst.mfst_type
                   AND vbi.mfst_nbr = c.mfst.mfst_nbr AND vbi.mfst_dt = c.mfst.mfst_dt AND vbi.bl_seq = c.bl.bl_seq;
                add_activity(c_subject_bl, 20, v_key, c.curr_port, c.user_id, c.ws_id);
            WHEN 'CRRCT_BL' THEN                               -- :GLOBAL.BL_CRRCT := 1; :BL_STG_CD := 6; COMMIT (18-4-5)
                IF c.bl.port_cntrctr_cd IS NULL THEN
                    FORMS_APX.DISPLAY_ARABIC_ERROR(18, 406);
                END IF;
                enable_mafame(c.mfst);
                add_activity(c_subject_bl, 5, v_key, c.curr_port, c.user_id, c.ws_id);
                UPDATE vssl_bls vb SET vb.bl_stg_cd = 6
                 WHERE vb.port_cd = c.mfst.port_cd AND vb.mfst_type = c.mfst.mfst_type AND vb.mfst_nbr = c.mfst.mfst_nbr
                   AND vb.mfst_dt = c.mfst.mfst_dt AND vb.bl_seq = c.bl.bl_seq;
            WHEN 'UPDT_ALL_ITEMS_DESC' THEN                    -- after the 18-279 confirmation
                enable_mafame(c.mfst);
                UPDATE vssl_bl_items vbi SET vbi.item_gds_desc = c.bl.bl_shpmt_gnrl_desc
                 WHERE vbi.port_cd = c.bl.port_cd AND vbi.mfst_type = c.bl.mfst_type AND vbi.mfst_nbr = c.bl.mfst_nbr
                   AND vbi.mfst_dt = c.bl.mfst_dt AND vbi.bl_seq = c.bl.bl_seq;
                add_activity(c_subject_bl, 46, v_key, c.curr_port, c.user_id, c.ws_id);
            WHEN 'CANCL_BL_INSTS' THEN cancel_bl_instructions(c);
            WHEN 'MODIFY_WITH_DCLTN_ATCHD' THEN
                add_activity(c_subject_bl, 56, v_key, c.curr_port, c.user_id, c.ws_id);
                bl_function_commit(c);                         -- :BL_STG_CD := 8 + COMMIT
                UPDATE vssl_bls vb SET vb.bl_stg_cd = 8
                 WHERE vb.port_cd = c.mfst.port_cd AND vb.mfst_type = c.mfst.mfst_type AND vb.mfst_nbr = c.mfst.mfst_nbr
                   AND vb.mfst_dt = c.mfst.mfst_dt AND vb.bl_seq = c.bl.bl_seq;
            WHEN 'UPD_CNTNR_STATUS' THEN                       -- PU CLEAR_CNTNR_WITH_CASE (:CNTNR_STA_CD := 3)
                cntnr_function_commit(c);
                UPDATE vssl_cntnrs vc SET vc.cntnr_sta_cd = 3
                 WHERE vc.port_cd = c.mfst.port_cd AND vc.mfst_type = c.mfst.mfst_type AND vc.mfst_nbr = c.mfst.mfst_nbr
                   AND vc.mfst_dt = c.mfst.mfst_dt AND vc.cntnr_seq = c.cntnr.cntnr_seq;
                add_activity(c_subject_cntnr, 30, manifest_key(c.mfst) || '!' || c.cntnr.cntnr_seq, c.curr_port,
                             c.user_id, c.ws_id);
            WHEN 'CANCEL_OLD_CNTN' THEN                        -- :CNTNR_STA_CD := 2
                cntnr_function_commit(c);
                UPDATE vssl_cntnrs vc SET vc.cntnr_sta_cd = 2
                 WHERE vc.port_cd = c.mfst.port_cd AND vc.mfst_type = c.mfst.mfst_type AND vc.mfst_nbr = c.mfst.mfst_nbr
                   AND vc.mfst_dt = c.mfst.mfst_dt AND vc.cntnr_seq = c.cntnr.cntnr_seq;
                -- SUGGESTION: the Forms key of this container activity ends with :VSSL_BLS.BL_SEQ (kept)
                add_activity(c_subject_cntnr, 25, v_key, c.curr_port, c.user_id, c.ws_id);
            WHEN 'DEL_INDORSEMENT' THEN
                UPDATE vssl_bls vb SET vb.endorsement = 0
                 WHERE vb.port_cd = c.mfst.port_cd AND vb.mfst_type = c.mfst.mfst_type AND vb.mfst_nbr = c.mfst.mfst_nbr
                   AND vb.mfst_dt = c.mfst.mfst_dt AND vb.bl_seq = c.bl.bl_seq;
                add_activity_object(74, c_subject_bl, 18, v_key, c.curr_port, c.user_id, c.ws_id);
                P_MESSAGE := 'تم إالغاء تجير البوليصة';
            WHEN 'CANCEL_BL' THEN cancel_bl(c, P_MESSAGE);
            WHEN 'CD_04451' THEN cancel_xray(c, P_MESSAGE);
            ELSE
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_not_allowed);
        END CASE;
        sea_shpmt.disable_mafame;                              -- POST-UPDATE / POST-DATABASE-COMMIT
    END EXEC_FUNS;

    PROCEDURE CHOSEN_DIALOG (FUNCTION_CODE       IN     VARCHAR2,
                             P_PAGE_PK           IN     VARCHAR2,
                             P_BL_SEQ            IN     NUMBER,
                             P_CNTNR_SEQ         IN     NUMBER,
                             P_ITEM_BL_SEQ       IN     NUMBER,
                             P_ITEM_SEQ          IN     NUMBER,
                             P_CURRENT_BLOCK     IN     VARCHAR2,
                             P_CURR_PORT_CD      IN     NUMBER,
                             G_LETTER_NBR        IN     VARCHAR2,
                             APP_ID              IN     NUMBER,
                             P_CALL_URL             OUT VARCHAR2)
    IS
        c      t_function := function_context(FUNCTION_CODE, P_PAGE_PK, P_BL_SEQ, P_CNTNR_SEQ, P_ITEM_BL_SEQ, P_ITEM_SEQ,
                                              NULL, P_CURRENT_BLOCK, NULL, NULL, NULL, NULL, P_CURR_PORT_CD, NULL, NULL, NULL);
        v_page NUMBER;
    BEGIN
        IF G_LETTER_NBR IS NULL OR function_kind(c.code) <> 'LETTER' THEN
            RETURN;                                            -- SUPPORT_ENTRY closed without a letter
        END IF;
        IF c.code = 'CRCT_BL_PNLTY_STAT' THEN                  -- Forms: UPDATE ... PNLTY_STA = 0; COMMIT
            UPDATE vssl_bls vb SET vb.pnlty_sta = 0
             WHERE vb.port_cd = c.mfst.port_cd AND vb.mfst_type = c.mfst.mfst_type AND vb.mfst_nbr = c.mfst.mfst_nbr
               AND vb.mfst_dt = c.mfst.mfst_dt AND vb.bl_seq = c.bl.bl_seq;
        ELSIF c.code = 'CRCT_SHPMT_TYPE' THEN                  -- FCL to LCL: SHPMT_TYPE_CD := 2 of the BL and container
            UPDATE vssl_bls vb SET vb.shpmt_type_cd = 2
             WHERE vb.port_cd = c.mfst.port_cd AND vb.mfst_type = c.mfst.mfst_type AND vb.mfst_nbr = c.mfst.mfst_nbr
               AND vb.mfst_dt = c.mfst.mfst_dt AND vb.bl_seq = c.bl.bl_seq;
            -- SUGGESTION: Forms changes the current container record of the containers block, any container
            UPDATE vssl_cntnrs vc SET vc.shpmt_type_cd = 2
             WHERE vc.port_cd = c.bl.port_cd AND vc.mfst_type = c.bl.mfst_type AND vc.mfst_nbr = c.bl.mfst_nbr
               AND vc.mfst_dt = c.bl.mfst_dt AND vc.cntnr_seq = c.cntnr.cntnr_seq;
        END IF;
        v_page := CASE function_block(c.code) WHEN 'VSSL_CNTNRS' THEN c_page_cntnrs WHEN 'VSSL_BL_ITEMS' THEN c_page_items
                                              ELSE c_page_bls END;
        P_CALL_URL := dialog_url(APP_ID, v_page, record_rowid(c, v_page), c.code);
    END CHOSEN_DIALOG;

    PROCEDURE FUNCTION_MODE (P_BLOCK          IN     VARCHAR2,
                             P_CHOSEN_FUN     IN     VARCHAR2,
                             P_INSERT_ALLOWED IN OUT VARCHAR2,
                             P_UPDATE_ALLOWED IN OUT VARCHAR2,
                             P_DELETE_ALLOWED IN OUT VARCHAR2,
                             P_FUNCTION_ITEMS    OUT VARCHAR2,
                             P_FUNCTION_ONLY     OUT VARCHAR2)
    IS
    BEGIN
        P_FUNCTION_ONLY := 'N';
        IF P_CHOSEN_FUN IS NULL THEN
            RETURN;
        END IF;
        -- the field(s) a support function opens (CHANGE_BLOCK_ITEMS_PROPS(block, UPDATE_ALLOWED, FALSE) + the item)
        P_FUNCTION_ITEMS := CASE P_CHOSEN_FUN
                                WHEN 'CRCT_BL_WT' THEN 'BL_TOT_KG_WGT'
                                WHEN 'CRCT_BL_NBR' THEN 'BL_NBR'
                                WHEN 'SUP_CHNG_BL_SHPMT_GNRL_DESC' THEN 'BL_SHPMT_GNRL_DESC'
                                WHEN 'SUP_CHNG_OWNR_NM' THEN 'OWNR_NM,ENDORSEMENT'
                                WHEN 'SUP_CHNG_BL_UNLD_DT' THEN 'BL_UNLD_DT'
                                WHEN 'CRCT_UNLD_PORT' THEN 'CTRY_CD,FRGN_PORT_CD'
                                WHEN 'CRCT_BL_PNLTY_STAT' THEN 'PNLTY_STA'
                                WHEN 'CRCT_SHPMT_TYPE' THEN 'SHPMT_TYPE_CD'
                                WHEN 'CRCT_CNTNR_WT' THEN 'GOODS_WT'
                                WHEN 'LCL_CRCT_CNTNR_WT' THEN 'GOODS_WT'
                                WHEN 'CD20_CRCT_CNTNR_MRK' THEN 'CNTNR_MRK'
                                WHEN 'SUP_CHNG_CNTNR_TYPE' THEN 'CNTNR_TYPE_CD'
                                WHEN 'CRCT_ITEM_QTY' THEN 'REGSTRD_QTY,ACTL_QTY'
                                WHEN 'CRCT_ITEM_WT' THEN 'REGSTRD_WT,ACTL_WGT'
                                WHEN 'CHNG_ITEM_CNTNR' THEN 'CNTNR_SEQ'
                                WHEN 'CRCT_CHASIH' THEN 'ITEM_MARK'
                                WHEN 'SUP_CHNG_ITEM_GDS_DESC' THEN 'ITEM_GDS_DESC'
                                WHEN 'SUP_CHNG_GDS_TYPE_CD' THEN 'GDS_TYPE_CD'
                                WHEN 'SUP_CHNG_PKG_TYPE_CD' THEN 'PKG_TYPE_CD'
                                WHEN 'CD40_CRCT_BL_UNLD_DT' THEN 'BL_UNLD_DT'
                                WHEN 'CRRCT_CNTNR1' THEN '*'           -- SET_BLOCK_ITEMS(VSSL_CNTNRS, UPDATE_ALLOWED, TRUE)
                                WHEN 'CRRCT_CNTNR2' THEN '*'
                                WHEN 'BL_DECOMP' THEN 'DECOMP_BLS,DECOMP_ITEMS'
                                WHEN 'CD_04453' THEN CASE WHEN P_BLOCK = 'VSSL_CNTNRS' THEN 'INSPCT_REASONS_CD,INSPCT_REASONS'
                                                          ELSE 'XRAY_PLC_TRANSFER,DSP_INSPCT_REASONS,BILL_INSPCT_REASONS' END
                                WHEN 'TRNFR_BL_TO_ANTHR_MFST' THEN 'TARGET_MFST'
                                WHEN 'RE_EXPORT_PAYMENT' THEN 'TARGET_MFST'
                                WHEN 'CD50_INSRT_CNTNRS_GRP' THEN 'SELECTED_CNTNRS'
                                WHEN 'CD55_INSRT_CHASIH_GRP' THEN 'SH_COUNT'
                            END;
        IF function_kind(P_CHOSEN_FUN) = 'LETTER' OR P_CHOSEN_FUN IN ('LCL_CRCT_CNTNR_WT', 'BL_DECOMP', 'CD_04453',
                                                                     'TRNFR_BL_TO_ANTHR_MFST', 'RE_EXPORT_PAYMENT') THEN
            P_FUNCTION_ONLY := 'Y';                            -- the other fields stay closed
        END IF;
        IF function_kind(P_CHOSEN_FUN) = 'LETTER' OR P_CHOSEN_FUN IN ('LCL_CRCT_CNTNR_WT', 'CD40_CRCT_BL_UNLD_DT',
                                                                     'CRRCT_CNTNR1') THEN
            P_INSERT_ALLOWED := 'N';                           -- SET_BLOCK_PROPERTY(UPDATE_ALLOWED, TRUE) / FULL_OPERATION
            P_UPDATE_ALLOWED := 'Y';
            P_DELETE_ALLOWED := 'N';
        ELSIF P_CHOSEN_FUN = 'CRRCT_CNTNR2' THEN
            P_INSERT_ALLOWED := 'N';
            P_UPDATE_ALLOWED := 'Y';
            P_DELETE_ALLOWED := 'Y';
        ELSIF P_CHOSEN_FUN IN ('BL_DECOMP', 'CD_04453', 'TRNFR_BL_TO_ANTHR_MFST', 'RE_EXPORT_PAYMENT') THEN
            P_INSERT_ALLOWED := 'N';                           -- the function button of the dialog, no SAVE
            P_UPDATE_ALLOWED := 'N';
            P_DELETE_ALLOWED := 'N';
        END IF;
    END FUNCTION_MODE;

    PROCEDURE BLS_FUNCTION (FUNCTION_CODE         IN     VARCHAR2,
                            P_PAGE_PK             IN     VARCHAR2,
                            P_BL_SEQ              IN     NUMBER,
                            P_XRAY_PLC_TRANSFER   IN     NUMBER,
                            P_DSP_INSPCT_REASONS  IN     NUMBER,
                            P_BILL_INSPCT_REASONS IN     VARCHAR2,
                            P_TARGET_MFST         IN     VARCHAR2,
                            P_MOSAFANEH           IN     NUMBER,
                            V_USR_TYPE            IN     NUMBER,
                            APP_P_SHPG_AGNT_NBR   IN     NUMBER,
                            P_PORT_TYPE           IN     NUMBER,
                            P_CURR_PORT_CD        IN     NUMBER,
                            SSO_APP_USER          IN     VARCHAR2,
                            P_GLOBAL_V_WS_ID      IN     VARCHAR2,
                            P_MESSAGE                OUT VARCHAR2)
    IS
        c       t_function := function_context(FUNCTION_CODE, P_PAGE_PK, P_BL_SEQ, NULL, NULL, NULL, NULL, 'VSSL_BLS',
                                               V_USR_TYPE, APP_P_SHPG_AGNT_NBR, P_PORT_TYPE, P_MOSAFANEH, P_CURR_PORT_CD,
                                               SSO_APP_USER, P_GLOBAL_V_WS_ID, NULL);
        v_error  VARCHAR2(1000);
        v_count  NUMBER;
        v_target vssl_mfsts%ROWTYPE;
        v_stage  NUMBER := 4;
    BEGIN
        IF c.code <> 'CD_04453' THEN                           -- the X-ray gate was checked when the function was chosen
            check_function_rules(c);                           -- (it reads the container of page 2120)
        END IF;
        check_function_data(c);
        IF c.code = 'CD_04453' THEN                            -- EXEC_FUN_CD_04453, tab البوالص
            IF P_XRAY_PLC_TRANSFER = 2 THEN
                FORMS_APX.FORM_TRIGGER_FAILURE('لا يمكن عمل التحويل للأشعة حيث أن حقل تحويل للأشعة لا');
            ELSIF P_XRAY_PLC_TRANSFER IS NULL THEN
                FORMS_APX.FORM_TRIGGER_FAILURE('يجب إدخال حقل تحويل البوليصة للأشعة');
            END IF;
            v_error := xray_reason_error(P_DSP_INSPCT_REASONS, P_BILL_INSPCT_REASONS);
            IF v_error IS NOT NULL THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(v_error);
            END IF;
            -- SUGGESTION: Forms tests the transshipped items of the current item record only; here any item of the BL
            SELECT COUNT(1) INTO v_count FROM transhp_items t
             WHERE t.port_cd = c.bl.port_cd AND t.mfst_type = c.bl.mfst_type AND t.mfst_nbr = c.bl.mfst_nbr
               AND t.mfst_dt = c.bl.mfst_dt AND t.bl_seq = c.bl.bl_seq;
            IF v_count > 0 THEN
                FORMS_APX.FORM_TRIGGER_FAILURE('لا يمكن التحويل لوجود مانفيست صادر');
            END IF;
            FOR r IN (SELECT DISTINCT vc.cntnr_seq FROM vssl_bls vb, vssl_cntnrs vc
                       WHERE vb.port_cd = vc.port_cd AND vb.mfst_type = vc.mfst_type AND vb.mfst_nbr = vc.mfst_nbr
                         AND vb.mfst_dt = vc.mfst_dt AND vb.port_cd = c.mfst.port_cd AND vb.mfst_type = c.mfst.mfst_type
                         AND vb.mfst_nbr = c.mfst.mfst_nbr AND vb.mfst_dt = c.mfst.mfst_dt AND vb.bl_seq = c.bl.bl_seq
                         AND vc.inspct_reasons_cd IS NULL AND vb.strg_loc_cd = 3) LOOP
                -- SUGGESTION: the cursor of the form joins every container of the manifest (no item join), kept
                xray_transfer_container(c.mfst, r.cntnr_seq, P_DSP_INSPCT_REASONS, P_BILL_INSPCT_REASONS, c.user_id);
            END LOOP;
        ELSIF c.code IN ('TRNFR_BL_TO_ANTHR_MFST', 'RE_EXPORT_PAYMENT') THEN
            IF c.code = 'TRNFR_BL_TO_ANTHR_MFST' AND P_TARGET_MFST IS NULL THEN
                RETURN;                                        -- CALL_VSSL_MNFST_LOV without a choice
            END IF;
            IF c.code = 'RE_EXPORT_PAYMENT' THEN
                enable_mafame(c.mfst);                         -- EXEC_FUNS RE_EXPORT_PAYMENT (alaa fawzy 18-07-2010)
            END IF;
            BEGIN
                IF P_TARGET_MFST IS NOT NULL THEN              -- RE_EXPORT_PAYMENT: no manifest = "للتسديد فقط"
                    v_target := target_manifest(P_TARGET_MFST);
                    copy_bl(c, v_target, c.code = 'RE_EXPORT_PAYMENT', v_stage);
                END IF;
                IF c.code = 'RE_EXPORT_PAYMENT' THEN
                    add_activity(c_subject_bl, 25, manifest_key(c.mfst) || '!' || c.bl.bl_seq, c.curr_port, c.user_id,
                                 c.ws_id);
                ELSE
                    add_activity(c_subject_bl, 57, manifest_key(c.mfst) || '!' || c.bl.bl_seq, c.curr_port, c.user_id,
                                 c.ws_id);
                END IF;
                bl_function_commit(c);                         -- :VSSL_BLS.BL_STA_CD := 34 / 32 + COMMIT
                UPDATE vssl_bls vb SET vb.bl_sta_cd = CASE WHEN c.code = 'RE_EXPORT_PAYMENT' THEN 34 ELSE 32 END
                 WHERE vb.port_cd = c.mfst.port_cd AND vb.mfst_type = c.mfst.mfst_type AND vb.mfst_nbr = c.mfst.mfst_nbr
                   AND vb.mfst_dt = c.mfst.mfst_dt AND vb.bl_seq = c.bl.bl_seq;
            EXCEPTION
                WHEN OTHERS THEN
                    FORMS_APX.FORM_TRIGGER_FAILURE(CASE WHEN c.code = 'RE_EXPORT_PAYMENT'
                        THEN 'لا يمكن إنشاء السجلات المطلوبة للبوليصة في المانفيست الصادر. راجع بيانات المانفيست الصادر'
                        ELSE 'لا يمكن إنشاء السجلات المطلوبة للبوليصة في المانفيست الجديد. راجع بيانات المانفيست الجديد' END);
            END;
            P_MESSAGE := CASE WHEN c.code = 'RE_EXPORT_PAYMENT' THEN 'تم إعادة تصدير البوليصة'
                              ELSE 'تم إلغاء البوليصة ونقلها إلى مانفيست آخر' END;
            IF v_stage <> 4 THEN
                P_MESSAGE := P_MESSAGE || CHR(10) || CASE WHEN c.code = 'RE_EXPORT_PAYMENT'
                    THEN 'بعض بيانات البوليصة المنشأة في المانفيست الصادر غير سليمة. تم تعديل مرحلة البوليصة إلى مرفوضة ومعادة لوكيل الشحن للتصحيح'
                    ELSE 'بعض بيانات البوليصة المنشأة في المانفيست الجديد غير سليمة. تم تعديل مرحلة البوليصة إلى مرفوضة ومعادة لوكيل الشحن للتصحيح' END;
            END IF;
        END IF;
        sea_shpmt.disable_mafame;
    END BLS_FUNCTION;

    PROCEDURE CNTNRS_FUNCTION (FUNCTION_CODE       IN     VARCHAR2,
                               P_PAGE_PK           IN     VARCHAR2,
                               P_CNTNR_SEQ         IN     NUMBER,
                               P_CURRENT_BL_SEQ    IN     NUMBER,
                               P_INSPCT_REASONS_CD IN     NUMBER,
                               P_INSPCT_REASONS    IN     VARCHAR2,
                               P_MOSAFANEH         IN     NUMBER,
                               P_CURR_PORT_CD      IN     NUMBER,
                               SSO_APP_USER        IN     VARCHAR2,
                               P_GLOBAL_V_WS_ID    IN     VARCHAR2,
                               P_MESSAGE              OUT VARCHAR2)
    IS
        c       t_function := function_context(FUNCTION_CODE, P_PAGE_PK, P_CURRENT_BL_SEQ, P_CNTNR_SEQ, NULL, NULL, NULL,
                                               'VSSL_CNTNRS', NULL, NULL, NULL, P_MOSAFANEH, P_CURR_PORT_CD, SSO_APP_USER,
                                               P_GLOBAL_V_WS_ID, NULL);
        v_error VARCHAR2(1000);
    BEGIN
        check_function_rules(c);
        IF c.code = 'CD_04453' THEN                            -- EXEC_FUN_CD_04453, tab الحاويات
            v_error := xray_reason_error(P_INSPCT_REASONS_CD, P_INSPCT_REASONS);
            IF v_error IS NOT NULL THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(v_error);
            END IF;
            xray_transfer_container(c.mfst, c.cntnr.cntnr_seq, P_INSPCT_REASONS_CD, P_INSPCT_REASONS, c.user_id);
        END IF;
    END CNTNRS_FUNCTION;

    -- BL_DECOMP: the collection of the split (one row per item given to a new BL) starts empty
    PROCEDURE DECOMP_START (P_DECOMP_STEP OUT NUMBER)
    IS
    BEGIN
        APEX_COLLECTION.CREATE_OR_TRUNCATE_COLLECTION(p_collection_name => 'COLLECTION_BL_DECOMP');
        P_DECOMP_STEP := 1;
    END DECOMP_START;

    -- PU BL_PARTATIONS, one round of the loop: the items chosen for the new BL i (CALL_MULTI_BL_ITEMS_LOV); after the
    -- last round the split is done (P_DONE = Y)
    PROCEDURE DECOMP_NEXT (P_PAGE_PK          IN     VARCHAR2,
                           P_BL_SEQ           IN     NUMBER,
                           P_DECOMP_BLS       IN     NUMBER,
                           P_APP_NBR          IN     NUMBER,
                           P_DECOMP_ITEMS     IN     VARCHAR2,
                           P_DECOMP_STEP      IN OUT NUMBER,
                           P_CURR_PORT_CD     IN     NUMBER,
                           SSO_APP_USER       IN     VARCHAR2,
                           P_GLOBAL_V_WS_ID   IN     VARCHAR2,
                           P_DONE                OUT VARCHAR2,
                           P_MESSAGE             OUT VARCHAR2)
    IS
        c       t_function := function_context('BL_DECOMP', P_PAGE_PK, P_BL_SEQ, NULL, NULL, NULL, NULL, 'VSSL_BLS', NULL,
                                               NULL, NULL, NULL, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID, NULL);
        v_items apex_t_varchar2 := apex_string.split(P_DECOMP_ITEMS, ':');
    BEGIN
        P_DONE := 'N';
        IF P_APP_NBR IS NOT NULL THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 419);           -- the BL must be separated first
        END IF;
        IF NVL(P_DECOMP_BLS, 0) <= 1 THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 264);           -- no number of BLs of the split
        END IF;
        IF P_DECOMP_ITEMS IS NULL THEN                         -- :GLOBAL.SELECTED_ITEMS IS NULL -> ROLLBACK
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_items_chosen);
        END IF;
        FOR i IN 1 .. v_items.COUNT LOOP
            APEX_COLLECTION.ADD_MEMBER(p_collection_name => 'COLLECTION_BL_DECOMP', p_n001 => P_DECOMP_STEP,
                                       p_n002 => TO_NUMBER(v_items(i)));
        END LOOP;
        IF P_DECOMP_STEP < P_DECOMP_BLS THEN
            P_DECOMP_STEP := P_DECOMP_STEP + 1;
            RETURN;
        END IF;
        bl_partitions(c, P_DECOMP_BLS);
        P_DONE := 'Y';
        P_MESSAGE := c_msg_split_done;
    END DECOMP_NEXT;

    -- CD50_INSRT_CNTNRS_GRP (PU ADD_CNTNS_GRP_ITEMS) / CD55_INSRT_CHASIH_GRP (PU INSERT_CHASIH_GROUP): the item being
    -- entered is the pattern of the group; one item per chosen container / per chassis, each saved as VSSL_BL_ITEMS
    -- PRE-INSERT does (Forms creates the records, the user saves them)
    PROCEDURE BL_ITEMS_GROUP_INSERT (FUNCTION_CODE     IN     VARCHAR2,
                                     P_PAGE_PK         IN     VARCHAR2,
                                     P_CURRENT_BL_SEQ  IN     NUMBER,
                                     P_GDS_TYPE_CD     IN     NUMBER,
                                     P_PKG_TYPE_CD     IN     NUMBER,
                                     P_ITEM_GDS_DESC   IN     VARCHAR2,
                                     P_ITEM_MARK       IN     VARCHAR2,
                                     P_REGSTRD_QTY     IN     NUMBER,
                                     P_ACTL_QTY        IN     NUMBER,
                                     P_REGSTRD_WT      IN     NUMBER,
                                     P_ACTL_WGT        IN     NUMBER,
                                     P_STRG_LOC_CD     IN     NUMBER,
                                     P_DANGER_STA_CD   IN     NUMBER,
                                     P_ITEM_STA_CD     IN     NUMBER,
                                     P_CNTNR_SEQ       IN     NUMBER,
                                     P_SELECTED_CNTNRS IN     VARCHAR2,
                                     P_SH_COUNT        IN     NUMBER,
                                     P_CURR_PORT_CD    IN     NUMBER,
                                     P_MESSAGE            OUT VARCHAR2)
    IS
        c        t_function := function_context(FUNCTION_CODE, P_PAGE_PK, P_CURRENT_BL_SEQ, NULL, NULL, NULL, NULL,
                                                'VSSL_BL_ITEMS', NULL, NULL, NULL, NULL, P_CURR_PORT_CD, NULL, NULL, NULL);
        v_cntnrs apex_t_varchar2 := apex_string.split(P_SELECTED_CNTNRS, ':');
        v_count  NUMBER;
        v_rows   NUMBER;
        v_wt     NUMBER;
        v_prev   NUMBER;
        v_seq    NUMBER;
        v_dest   VARCHAR2(10);
        v_cwt    NUMBER;
        v_mark   vssl_bl_items.item_mark%TYPE;
    BEGIN
        IF P_GDS_TYPE_CD IS NULL OR P_ITEM_GDS_DESC IS NULL OR P_PKG_TYPE_CD IS NULL OR P_REGSTRD_QTY IS NULL
           OR P_ACTL_QTY IS NULL OR P_REGSTRD_WT IS NULL OR P_ACTL_WGT IS NULL OR c.bl.bl_seq IS NULL
           OR (c.code = 'CD55_INSRT_CHASIH_GRP' AND (NVL(P_SH_COUNT, 0) <= 1 OR NOT chassis_pattern_valid(P_ITEM_MARK))) THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 700);           -- PU CHECK_ITEMS_DATA / CHECK_ITEMS_SHACIH
        END IF;
        IF c.code = 'CD50_INSRT_CNTNRS_GRP' AND P_SELECTED_CNTNRS IS NULL THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 760);
        END IF;
        -- PU INSERT_GROUP_CHECK: items / weight / containers of the BL
        v_count := CASE WHEN c.code = 'CD50_INSRT_CNTNRS_GRP' THEN v_cntnrs.COUNT ELSE P_SH_COUNT END;
        SELECT COUNT(*), SUM(vbi.actl_wgt), COUNT(vbi.cntnr_seq) INTO v_rows, v_wt, v_prev FROM vssl_bl_items vbi
         WHERE vbi.port_cd = c.mfst.port_cd AND vbi.mfst_type = c.mfst.mfst_type AND vbi.mfst_nbr = c.mfst.mfst_nbr
           AND vbi.mfst_dt = c.mfst.mfst_dt AND vbi.bl_seq = c.bl.bl_seq;
        IF v_count + v_rows > c.bl.bl_tot_items THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 780);
        ELSIF v_count * P_ACTL_WGT + v_wt > c.bl.bl_tot_kg_wgt THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 785);
        ELSIF c.code = 'CD50_INSRT_CNTNRS_GRP' AND v_count + v_rows + v_prev > c.bl.bl_cntnrs_qty THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 790);           -- SUGGESTION: Forms counts the BL items twice here
        END IF;
        FOR i IN 1 .. v_count LOOP
            v_seq := NULL;
            v_dest := NULL;
            v_cwt := P_ACTL_WGT;
            IF c.code = 'CD50_INSRT_CNTNRS_GRP' THEN           -- the weights of the item = GOODS_WT of its container
                SELECT MAX(vc.goods_wt) INTO v_cwt FROM vssl_cntnrs vc
                 WHERE vc.port_cd = c.mfst.port_cd AND vc.mfst_type = c.mfst.mfst_type AND vc.mfst_nbr = c.mfst.mfst_nbr
                   AND vc.mfst_dt = c.mfst.mfst_dt AND vc.cntnr_seq = TO_NUMBER(v_cntnrs(i));
            END IF;
            v_mark := CASE WHEN c.code = 'CD55_INSRT_CHASIH_GRP' THEN chassis_mark(P_ITEM_MARK, i) ELSE P_ITEM_MARK END;
            VSSL_BL_ITEMS_PRE_INSERT(P_PAGE_PK, c.bl.bl_seq, P_GDS_TYPE_CD, v_mark, P_STRG_LOC_CD, v_seq, v_dest,
                                     P_CURR_PORT_CD);
            INSERT INTO vssl_bl_items (port_cd, mfst_type, mfst_nbr, mfst_dt, bl_seq, item_seq, gds_type_cd, pkg_type_cd,
                                       cntnr_seq, item_gds_desc, regstrd_qty, actl_qty, qty_balc, regstrd_wt, actl_wgt,
                                       wt_balc, item_mark, danger_sta_cd, item_sta_cd, strg_loc_cd, dest_port_cd)
            VALUES (c.mfst.port_cd, c.mfst.mfst_type, c.mfst.mfst_nbr, c.mfst.mfst_dt, c.bl.bl_seq, v_seq, BL_ITEMS_GROUP_INSERT.P_GDS_TYPE_CD,
                    BL_ITEMS_GROUP_INSERT.P_PKG_TYPE_CD,
                    CASE WHEN c.code = 'CD50_INSRT_CNTNRS_GRP' THEN TO_NUMBER(v_cntnrs(i)) ELSE BL_ITEMS_GROUP_INSERT.P_CNTNR_SEQ END,
                    BL_ITEMS_GROUP_INSERT.P_ITEM_GDS_DESC, BL_ITEMS_GROUP_INSERT.P_REGSTRD_QTY,
                    CASE WHEN c.code = 'CD55_INSRT_CHASIH_GRP' THEN 1 ELSE BL_ITEMS_GROUP_INSERT.P_ACTL_QTY END,
                    CASE WHEN c.code = 'CD55_INSRT_CHASIH_GRP' THEN 1 ELSE BL_ITEMS_GROUP_INSERT.P_ACTL_QTY END,
                    CASE WHEN c.code = 'CD50_INSRT_CNTNRS_GRP' THEN v_cwt ELSE BL_ITEMS_GROUP_INSERT.P_REGSTRD_WT END, v_cwt, v_cwt,
                    v_mark, BL_ITEMS_GROUP_INSERT.P_DANGER_STA_CD, BL_ITEMS_GROUP_INSERT.P_ITEM_STA_CD, BL_ITEMS_GROUP_INSERT.P_STRG_LOC_CD, v_dest);
        END LOOP;
        sea_shpmt.disable_mafame;                              -- VSSL_BL_ITEMS.POST-INSERT
        P_MESSAGE := v_count || c_msg_items_added;
    END BL_ITEMS_GROUP_INSERT;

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
