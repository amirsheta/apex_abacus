-- =============================================================================
-- Package body: SPSS2110   (matches spss2110_spec.sql - f345 standard)
-- Source form : SPSS2110.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 003 (phases 1 and 2)
-- Author      : Claude Code     Created: 2026-11-29   (see the spec history)
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK (APEX commits the page),
--        parameters named after their binds without I_ / IO_ / O_; page items P<page>_X -> P_X;
--        inside SQL every parameter is qualified with its member name; identifiers <= 30 bytes.
-- Layout: PRIVATE HELPERS -> f345 HELPERS -> FORM LEVEL -> BLOCK VSSL_MFSTS -> DETAIL BLOCKS -> FUNCTIONS
--         -> VERSION -> UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only).
-- Status: NOT COMPILED.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS2110
AS
    -- ACTIVITY.ADD_ACTIVITY(18, <subject>, <type>, <key>): system object 18 (sea manifests)
    c_activity_object  CONSTANT NUMBER := 18;
    c_subject_header   CONSTANT NUMBER := 1;      -- VSSL_MFSTS
    c_subject_frame    CONSTANT NUMBER := 2;      -- MFST_FRAMES
    c_subject_route    CONSTANT NUMBER := 3;      -- MFST_ROUTES
    c_subject_psngr    CONSTANT NUMBER := 26;     -- VSSL_PSNGR_STATS
    -- The Forms key text ':VSSL_MFSTS.PORT_CD || '!' || ... || :VSSL_MFSTS.MFST_DT' converts the DATE with the
    -- session format of PRE-FORM (NLS_DATE_FORMAT = 'YYYY/MM/DD HH24:MI:SS'); the same format keeps the activity
    -- keys equal to the Forms ones (POST-QUERY / ADJ_FUNS look them up in ACTIVITY_TRANSACTIONS).
    c_key_date_format  CONSTANT VARCHAR2(30) := 'YYYY/MM/DD HH24:MI:SS';
    c_gregorian_format CONSTANT VARCHAR2(30) := 'DD-MM-YYYY';   -- MFST_G_DT / AGNT_MFST_DT (date picker)

    -- Forms texts (verbatim)
    c_msg_port_invalid      CONSTANT VARCHAR2(200) := 'رمز الجمرك غير صحيح';
    c_msg_agent_invalid     CONSTANT VARCHAR2(200) := 'رمز وكيل الشحن غير صحيح ..استخدم القائمة للاستعلام';
    c_msg_agent_error       CONSTANT VARCHAR2(200) := 'خطأ في رمز وكيل الشحن';
    c_msg_agent_edi         CONSTANT VARCHAR2(300) :=
        'هذا الوكيل مشترك في نظام التبادل الإلكتروني. ولا يحق له إدخال بيانات باستخدام نظام الجمارك';
    c_msg_frame_agent       CONSTANT VARCHAR2(200) := 'رمز وكيل شحن غير صحيح';
    c_msg_frame_duplicate   CONSTANT VARCHAR2(200) := 'لا يمكن ادراج اكثر من سجل لنفس وكيل الشحن';
    c_msg_no_imo            CONSTANT VARCHAR2(200) := 'خطأ , لا يجد رقم IMO لهذه السفينه ';
    c_msg_trnfr_port        CONSTANT VARCHAR2(200) := 'رمز جمرك التحويل غير صحيح';
    c_msg_contractor_dup    CONSTANT VARCHAR2(200) := 'خطأ في بيانات شركة التفريغ';
    c_msg_contractors       CONSTANT VARCHAR2(200) := 'يجب إدخال بيانات متعهدوا التفريغ';
    c_msg_frame_total       CONSTANT VARCHAR2(200) := 'يجب أن يكون مجموع البوالص أكبر من الصفر';
    c_msg_edi_only          CONSTANT VARCHAR2(300) := 'غير مسموح بانشاء مانفيست الا من خلال نظام التبادل الالكترونى';
    c_msg_susp_warning      CONSTANT VARCHAR2(200) := 'تنبيه : الباخرة مشبوهه ';
    -- phase 2 (version 002): texts of EXEC_FUNS / SEA_SHPMT_SCREEN / DISP_PENALTY_MSG_DTLS / EXECUTE_FUNCTION (verbatim)
    c_msg_penalty_bl        CONSTANT VARCHAR2(200) := 'توجد مشكله بتحديد البوليصه الخاصه لوكيل الشحن';
    c_msg_bls_normal        CONSTANT VARCHAR2(200) := ' تم تحويل البوالص الى عادية';
    c_msg_bls_accepted      CONSTANT VARCHAR2(200) := 'تم قبول البوالص';
    c_msg_trnsfr_accepted   CONSTANT VARCHAR2(200) := 'تم قبول جميع البوالص المنقولة لجمرك آخر';
    c_msg_trnsfr_invalid    CONSTANT VARCHAR2(200) := 'لم يتم قبول البوالص التالية لكون بياناتها غير صحيحة ';
    c_msg_module_unknown    CONSTANT VARCHAR2(200) := 'الشاشة المطلوبة غير معرفة داخل نظام الأمن او انها غير فعالة';
    -- APEX-only texts (no Forms equivalent; f345 Page Functions uses the same wording) - review at UAT
    c_msg_not_converted     CONSTANT VARCHAR2(200) := ' لم يتم تحويلها إلى APEX بعد';
    c_msg_select_agent      CONSTANT VARCHAR2(200) := 'اختر وكيل الشحن من محتويات المانفيست أولاً';
    c_msg_ard_setting       CONSTANT VARCHAR2(200) := 'إعداد خادم التقارير غير موجود في SC_PORT_SETTING (SYSOBJ_ID 999، PORT_CD 99): ';
    -- display-list dialogs (the LOV forms called by CALL_FORM; pages of this export)
    c_page_cntnrs           CONSTANT NUMBER := 9002;   -- LOV_VSSL_CNTNRS      (CALL_CNTNRS_LOV)
    c_page_bls              CONSTANT NUMBER := 9003;   -- LOV_VSSL_BLS         (CALL_BLS_LOV)
    c_page_errors           CONSTANT NUMBER := 9004;   -- LOV_SEA_MFST_LOG     (CALL_MFST_ERRS_LOV)
    c_page_permits          CONSTANT NUMBER := 9005;   -- LOV_SEA_LOAD_PERMITS (CALL_LOAD_PERMITS_LOV)
    -- FRM-41049 (block VSSL_MFSTS: Delete Allowed = false, PRE-DELETE raises)
    c_msg_no_delete         CONSTANT VARCHAR2(200) := 'لا يمكن حذف هذا السجل';
    -- MSGGETTEXT(78, '<p1> must be entered', ...) = CIC_AMSG 78 '%s يجب إدخاله' (scripts/cic_amsg.py); the Forms
    -- RAISE FORM_TRIGGER_FAILURE without a text of TRNFR_SRCE_PORT_CD / ARRVL_DT / UNLD_DT / CTRY_CD uses the same text.
    c_msg_agent_required    CONSTANT VARCHAR2(200) := 'الوكيل يجب إدخاله';
    c_msg_contractor_req    CONSTANT VARCHAR2(200) := 'رمز  المتعهد يجب إدخاله';

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================

    -- ACTIVITY.ADD_ACTIVITY(18, p_subject, p_type, p_key) of CIC_LIB.pld -> ACTIVITY_DB with the f345 items
    -- (as SPSS1100 / SPSS1600 add_activity). Failure: RAISE FORM_TRIGGER_FAILURE (+ ISSUE_ROLLBACK: APEX rolls back).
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

    -- Hijri date text of the page (FORMS_APX.HIJRI_DATE_FORMAT) -> DATE
    FUNCTION hdate (p_text IN VARCHAR2) RETURN DATE
    IS
    BEGIN
        RETURN FORMS_APX.HIJRI_TEXT_TO_DATE(p_text);
    END hdate;

    -- the Forms PKEY: PORT_CD!MFST_TYPE!MFST_NBR!MFST_DT (session date format of PRE-FORM)
    FUNCTION manifest_key (p_port_cd   IN NUMBER,
                           p_mfst_type IN NUMBER,
                           p_mfst_nbr  IN NUMBER,
                           p_mfst_dt   IN DATE) RETURN VARCHAR2
    IS
    BEGIN
        RETURN p_port_cd || '!' || p_mfst_type || '!' || p_mfst_nbr || '!' || TO_CHAR(p_mfst_dt, c_key_date_format);
    END manifest_key;

    -- "IF :VSSL_MFSTS.EDI_ACCOUNT_ID IS NOT NULL AND :VSSL_MFSTS.EDI_STA_CD <> 9 THEN SEA_SHPMT.ENABLE_MAFAME"
    PROCEDURE enable_mafame (p_edi_account_id IN VARCHAR2,
                             p_edi_sta_cd     IN NUMBER)
    IS
    BEGIN
        IF p_edi_account_id IS NOT NULL AND p_edi_sta_cd <> 9 THEN
            sea_shpmt.enable_mafame;
        END IF;
    END enable_mafame;

    -- SC_PORT_SETTING value (NULL when there is none)
    FUNCTION port_setting (p_var_name  IN VARCHAR2,
                           p_sysobj_id IN NUMBER DEFAULT 18) RETURN VARCHAR2
    IS
        v_value sc_port_setting.var_value%TYPE;
    BEGIN
        SELECT sps.var_value
          INTO v_value
          FROM sc_port_setting sps
         WHERE sps.var_name = p_var_name
           AND (p_sysobj_id IS NULL OR sps.sysobj_id = p_sysobj_id)
           AND ROWNUM = 1;
        RETURN v_value;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN NULL;
    END port_setting;

    -- CGFK$QRY_VSSL_MFSTS_VM_SDP_FK / SDP_FK2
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

    -- CGFK$QRY_VSSL_MFSTS_VM_SHAG_FK / CGFK$QRY_MFST_FRAMES_MF_SHAG_F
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

    -- VSSL_PSNGR_STATS / MFST_ROUTES CTRY_CD.WHEN-VALIDATE-ITEM: active country (CTRY_STATUS = 1)
    FUNCTION country_name (p_ctry_cd IN NUMBER) RETURN VARCHAR2
    IS
        v_name countries.crty_arbc_name%TYPE;
    BEGIN
        SELECT ctry.crty_arbc_name INTO v_name FROM countries ctry
         WHERE ctry.ctry_cd = p_ctry_cd AND ctry.ctry_status = 1;
        RETURN v_name;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN NULL;
    END country_name;

    -- a row of the manifest exists in a table (CHK_FRAME_EXIST, load permits of WNRI / ADJ_FUNS, MFST_PCS)
    FUNCTION manifest_rows (p_table     IN VARCHAR2,
                            p_port_cd   IN NUMBER,
                            p_mfst_type IN NUMBER,
                            p_mfst_nbr  IN NUMBER,
                            p_mfst_dt   IN DATE) RETURN NUMBER
    IS
        v_cnt NUMBER;
    BEGIN
        IF p_table = 'MFST_FRAMES' THEN
            SELECT COUNT(*) INTO v_cnt FROM mfst_frames mf
             WHERE mf.port_cd = p_port_cd AND mf.mfst_type = p_mfst_type
               AND mf.mfst_nbr = p_mfst_nbr AND mf.mfst_dt = p_mfst_dt;
        ELSIF p_table = 'LOAD_PERMITS' THEN
            SELECT COUNT(*) INTO v_cnt FROM load_permits lp
             WHERE lp.port_cd = p_port_cd AND lp.mfst_type = p_mfst_type
               AND lp.mfst_nbr = p_mfst_nbr AND lp.mfst_dt = p_mfst_dt;
        ELSIF p_table = 'MFST_PCS' THEN
            SELECT COUNT(*) INTO v_cnt FROM mfst_pcs mpc
             WHERE mpc.port_cd = p_port_cd AND mpc.mfst_type = p_mfst_type
               AND mpc.mfst_nbr = p_mfst_nbr AND mpc.mfst_dt = p_mfst_dt;
        ELSE
            RAISE_APPLICATION_ERROR(-20001, 'manifest_rows: ' || p_table);
        END IF;
        RETURN v_cnt;
    END manifest_rows;

    -- PU CHNG_MFST_STG: SEA_SHPMT.CHNG_MFST_STG; > 0 -> 18-40 (information) + COMMIT (page), else 18-45 (error)
    PROCEDURE change_stage (p_port_cd   IN NUMBER,
                            p_mfst_nbr  IN NUMBER,
                            p_mfst_dt   IN DATE,
                            p_mfst_type IN NUMBER,
                            p_new_stage IN NUMBER)
    IS
    BEGIN
        IF sea_shpmt.chng_mfst_stg(p_port_cd, p_mfst_nbr, p_mfst_dt, p_mfst_type, p_new_stage) > 0 THEN
            FORMS_APX.DISPLAY_ARABIC_INFO(18, 40);
        ELSE
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 45);
        END IF;
    END change_stage;

    -- user decision 2026-11-29 (inventory 15 #3): the MFST_PCS check of VSSL_MFSTS.PRE-INSERT runs before the
    -- stage functions. SUGGESTION: keep it there - the header is stored before its grids in APEX.
    PROCEDURE check_contractors (p_port_cd   IN NUMBER,
                                 p_mfst_type IN NUMBER,
                                 p_mfst_nbr  IN NUMBER,
                                 p_mfst_dt   IN DATE)
    IS
    BEGIN
        IF manifest_rows('MFST_PCS', p_port_cd, p_mfst_type, p_mfst_nbr, p_mfst_dt) = 0 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_contractors);
        END IF;
    END check_contractors;

    -- "IF :VSSL_MFSTS.EDI_STA_CD = 4 THEN STR.DISPARBMSG(18,371,'ERROR'); RAISE FORM_TRIGGER_FAILURE"
    PROCEDURE check_not_edi_accepted (p_edi_sta_cd IN NUMBER)
    IS
    BEGIN
        IF p_edi_sta_cd = 4 THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 371);
        END IF;
    END check_not_edi_accepted;

    -- PU UPDATE_BLS: BL_UNLD_DT of the BLs without storage paid / delivered (unloading date changed, import)
    PROCEDURE update_bls (p_port_cd   IN NUMBER,
                          p_mfst_type IN NUMBER,
                          p_mfst_nbr  IN NUMBER,
                          p_mfst_dt   IN DATE,
                          p_unld_dt   IN DATE)
    IS
    BEGIN
        UPDATE vssl_bls vb
           SET vb.bl_unld_dt = p_unld_dt
         WHERE vb.port_cd = p_port_cd AND vb.mfst_type = p_mfst_type
           AND vb.mfst_nbr = p_mfst_nbr AND vb.mfst_dt = p_mfst_dt
           AND vb.dest_port_cd IS NULL
           AND NOT EXISTS
               (SELECT 1
                  FROM (SELECT sdi.port_cd, sdi.mfst_type, sdi.mfst_nbr, sdi.mfst_dt, sdi.bl_seq
                          FROM sea_dlvy_items sdi, sea_dlvy_orders sdo, declarations dc, dcltn_dlvy_strgs dds,
                               dcltn_strgs ds
                         WHERE sdi.mfst_port_cd = p_port_cd AND sdi.mfst_type = p_mfst_type
                           AND sdi.mfst_nbr = p_mfst_nbr AND sdi.mfst_dt = p_mfst_dt
                           AND sdo.port_cd = sdi.port_cd AND sdo.shpg_agnt_nbr = sdi.shpg_agnt_nbr
                           AND sdo.do_nbr = sdi.do_nbr AND sdo.do_iss_dt = sdi.do_iss_dt
                           AND dds.port_cd = sdo.port_cd AND dds.sea_shpg_agnt_nbr = sdo.shpg_agnt_nbr
                           AND dds.sea_dlvy_nbr = sdo.do_nbr AND dds.sea_dlvy_dt = sdo.do_iss_dt
                           AND ds.port_cd = dds.port_cd AND ds.dcltn_isn = dds.dcltn_isn AND ds.strg_seq = dds.strg_seq
                           AND ds.pmnt_type = 1
                           AND dc.port_cd = sdo.port_cd AND dc.dcltn_isn = sdo.dcltn_isn AND dc.dcltn_sta_cd IN (5, 9)
                        UNION
                        SELECT bsf.port_cd, bsf.mfst_type, bsf.mfst_nbr, bsf.mfst_dt, bsf.bl_seq
                          FROM bl_strg_fees bsf, load_permits lp
                         WHERE bsf.port_cd = p_port_cd AND bsf.mfst_type = p_mfst_type
                           AND bsf.mfst_nbr = p_mfst_nbr AND bsf.mfst_dt = p_mfst_dt
                           AND bsf.strg_fees > 0
                           AND bsf.port_cd = lp.port_cd AND bsf.permit_nbr = lp.permit_nbr
                           AND bsf.permit_dt = lp.permit_dt AND lp.pymt_sta_cd IN (3, 4)) t
                 WHERE t.port_cd = vb.port_cd AND t.mfst_type = vb.mfst_type AND t.mfst_nbr = vb.mfst_nbr
                   AND t.mfst_dt = vb.mfst_dt AND t.bl_seq = vb.bl_seq);
    END update_bls;

    -- PU UPDATE_MNFST_SADAD_BILLS: resend the SADAD bills of the open collection orders of the manifest
    PROCEDURE update_sadad_bills (p_port_cd   IN NUMBER,
                                  p_mfst_type IN NUMBER,
                                  p_mfst_nbr  IN NUMBER,
                                  p_mfst_dt   IN DATE)
    IS
        v_upload NUMBER;
    BEGIN
        FOR r1 IN (SELECT DISTINCT sdo.port_cd, sdo.dcltn_isn
                     FROM sea_dlvy_orders sdo
                    WHERE sdo.mfst_port_cd = p_port_cd AND sdo.mfst_type = p_mfst_type
                      AND sdo.mfst_nbr = p_mfst_nbr AND sdo.mfst_dt = p_mfst_dt) LOOP
            FOR r2 IN (SELECT c.ivr_nbr
                         FROM declarations d, coll_orders c
                        WHERE d.port_cd = c.port_cd AND d.dcltn_isn = c.dcltn_isn
                          AND d.dcltn_type_cd IN (1, 2) AND d.dcltn_sta_cd = 4
                          AND c.coll_ordr_sta NOT IN (2, 9, 4) AND c.coll_dt IS NULL
                          AND d.port_cd = r1.port_cd AND d.dcltn_isn = r1.dcltn_isn
                          AND d.dcltn_dt >= TO_DATE(gnrl.get_customs_setting('AUTO_CALC_STRG_DT', 21), 'YYYY-MM-MI'))
            LOOP
                v_upload := sadad4port.send_bill(r2.ivr_nbr);
            END LOOP;
        END LOOP;
    END update_sadad_bills;

    -- CHNG_ALL_MFST_DATA (PRE-UPDATE): declarations of the manifest must be printed again (NEED_PRINT = 1)
    PROCEDURE mark_declarations (p_port_cd   IN NUMBER,
                                 p_mfst_type IN NUMBER,
                                 p_mfst_nbr  IN NUMBER,
                                 p_mfst_dt   IN DATE)
    IS
    BEGIN
        IF p_mfst_type = 1 THEN
            UPDATE declarations d SET d.need_print = 1
             WHERE (d.port_cd, d.dcltn_isn) IN
                   (SELECT sdo.port_cd, sdo.dcltn_isn FROM sea_dlvy_orders sdo
                     WHERE sdo.mfst_port_cd = p_port_cd AND sdo.mfst_type = p_mfst_type
                       AND sdo.mfst_nbr = p_mfst_nbr AND sdo.mfst_dt = p_mfst_dt AND sdo.dcltn_isn IS NOT NULL);
            UPDATE stats_dcltns s SET s.need_print = 1
             WHERE (s.port_cd, s.stats_isn) IN
                   (SELECT sdo.port_cd, sdo.stats_dcltn_isn FROM sea_dlvy_orders sdo
                     WHERE sdo.mfst_port_cd = p_port_cd AND sdo.mfst_type = p_mfst_type
                       AND sdo.mfst_nbr = p_mfst_nbr AND sdo.mfst_dt = p_mfst_dt AND sdo.stats_dcltn_isn IS NOT NULL);
        ELSIF p_mfst_type IN (2, 3) THEN
            UPDATE declarations d SET d.need_print = 1
             WHERE (d.port_cd, d.dcltn_isn) IN
                   (SELECT vb.port_cd, vb.dcltn_isn FROM vssl_bls vb
                     WHERE vb.port_cd = p_port_cd AND vb.mfst_type = p_mfst_type
                       AND vb.mfst_nbr = p_mfst_nbr AND vb.mfst_dt = p_mfst_dt AND vb.dcltn_isn IS NOT NULL);
            UPDATE stats_dcltns s SET s.need_print = 1
             WHERE (s.port_cd, s.stats_isn) IN
                   (SELECT vb.port_cd, vb.stats_dcltn_isn FROM vssl_bls vb
                     WHERE vb.port_cd = p_port_cd AND vb.mfst_type = p_mfst_type
                       AND vb.mfst_nbr = p_mfst_nbr AND vb.mfst_dt = p_mfst_dt AND vb.stats_dcltn_isn IS NOT NULL);
        END IF;
    END mark_declarations;

    -- ----------------------------------------------------------------- phase 2 (version 002)
    -- PU SEA_SHPMT_SCREEN.ADD_SEA_BILL_PENALTY_AGNT: penalty 500 (type 10) on the shipping agent for its excess BLs
    -- (BL_STG_CD = 4). The Forms code ends with COMMIT (the page commits) and returns the error in ERROR_MSG.
    PROCEDURE add_sea_bill_penalty_agnt (p_port_cd       IN     NUMBER,
                                         p_mfst_nbr      IN     NUMBER,
                                         p_mfst_dt       IN     DATE,
                                         p_mfst_type     IN     NUMBER,
                                         p_shpg_agnt_nbr IN     NUMBER,
                                         p_penalty_nbr      OUT NUMBER,
                                         p_penalty_date     OUT DATE,
                                         p_curr_port_cd  IN     NUMBER,
                                         p_user_id       IN     VARCHAR2,
                                         p_ws_id         IN     VARCHAR2)
    IS
        v_fsc_dt       DATE;
        v_error        VARCHAR2(4000);
        v_bl_seq       NUMBER;
        v_dtls_seq     NUMBER;
        v_msg          VARCHAR2(2000);
    BEGIN
        p_penalty_date := HIJDATE_DB.CUR_HIJ_DATE;
        v_fsc_dt := revenue.get_fiscal_year_start(HIJDATE_DB.CUR_HIJ_DATE, v_error);   -- TODO: MISSING SOURCE REVENUE
        IF v_fsc_dt IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE('خطأ في احتساب بداية السنة المالية');
        END IF;
        SELECT NVL(MAX(pn.penalty_nbr), 0) + 1 INTO p_penalty_nbr FROM penalties pn
         WHERE pn.port_cd = p_port_cd
           AND TO_CHAR(pn.penalty_date, 'YYYYMMMI') >= TO_CHAR(v_fsc_dt, 'YYYYMMMI');
        SELECT NVL(MIN(vb.bl_seq), 0) INTO v_bl_seq FROM vssl_bls vb
         WHERE vb.port_cd = p_port_cd AND vb.mfst_type = p_mfst_type AND vb.mfst_nbr = p_mfst_nbr
           AND vb.mfst_dt = p_mfst_dt AND vb.shpg_agnt_nbr = p_shpg_agnt_nbr AND vb.bl_stg_cd = 4;
        IF v_bl_seq = 0 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_penalty_bl);
        END IF;
        INSERT INTO penalties (port_cd, penalty_nbr, penalty_date, penalty_type, status, amt, suspend,
                               prsn_type, shpg_agnt_nbr, note)
        VALUES (p_port_cd, p_penalty_nbr, p_penalty_date, 10, 10, 500, 1, 3, p_shpg_agnt_nbr, 'قبول بوالص زياده');
        -- ACTIVITY.ADD_ACTIVITY(34, 1, 1, PORT_CD!PENALTY_NBR!PENALTY_DATE 'YYYY-MM-MI') - system object 34 (penalties)
        IF activity_db.add_activity(34, 1, 1, p_port_cd || '!' || p_penalty_nbr || '!' || TO_CHAR(p_penalty_date, 'YYYY-MM-MI'),
                                    p_curr_port_cd, p_user_id, p_ws_id, v_msg) = 0 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE('خطأ في تسحيل نشاط الغرامات لقبول بوالص زياده');
        END IF;
        SELECT NVL(MAX(pd.seq), 0) + 1 INTO v_dtls_seq FROM penalty_dtls pd
         WHERE pd.port_cd = p_port_cd AND pd.penalty_nbr = p_penalty_nbr AND pd.penalty_date = p_penalty_date;
        INSERT INTO penalty_dtls (port_cd, penalty_nbr, penalty_date, seq, sea_mfst_port_cd, sea_mfst_type,
                                  sea_mfst_nbr, sea_mfst_dt, sea_bl_seq, penalty_item_type, reason)
        VALUES (p_port_cd, p_penalty_nbr, p_penalty_date, v_dtls_seq, p_port_cd, p_mfst_type,
                p_mfst_nbr, p_mfst_dt, v_bl_seq, 4, 'قبول البوالص الزياده');
    END add_sea_bill_penalty_agnt;

    -- PU DISP_PENALTY_MSG_DTLS: the penalty lines (INTRFACE.FLASH_ALERT INFORMATION) as text of the page message
    FUNCTION penalty_message (p_port_cd      IN NUMBER,
                              p_mfst_nbr     IN NUMBER,
                              p_mfst_dt      IN DATE,
                              p_mfst_type    IN NUMBER,
                              p_penalty_nbr  IN NUMBER,
                              p_penalty_date IN DATE) RETURN VARCHAR2
    IS
        v_ret        VARCHAR2(4000) := 'بيانات الغرامات  :' || CHR(10) || '....................' || CHR(10);
        v_agnt_nbr   NUMBER;
        v_amt        NUMBER;
        v_bl_seq     NUMBER;
        v_agnt_name  shpg_agnts.agnt_arbc_name%TYPE;
    BEGIN
        FOR i IN (SELECT pd.seq FROM penalty_dtls pd
                   WHERE pd.port_cd = p_port_cd AND pd.penalty_nbr = p_penalty_nbr AND pd.penalty_date = p_penalty_date)
        LOOP
            SELECT pn.shpg_agnt_nbr, pn.amt INTO v_agnt_nbr, v_amt FROM penalties pn
             WHERE pn.port_cd = p_port_cd AND pn.penalty_nbr = p_penalty_nbr AND pn.penalty_date = p_penalty_date;
            SELECT NVL(MIN(vb.bl_seq), 0) INTO v_bl_seq FROM vssl_bls vb
             WHERE vb.port_cd = p_port_cd AND vb.mfst_type = p_mfst_type AND vb.mfst_nbr = p_mfst_nbr
               AND vb.mfst_dt = p_mfst_dt AND vb.shpg_agnt_nbr = v_agnt_nbr AND vb.bl_stg_cd = 5;
            SELECT sa.agnt_arbc_name INTO v_agnt_name FROM shpg_agnts sa WHERE sa.shpg_agnt_nbr = v_agnt_nbr;
            IF v_bl_seq = 0 THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_penalty_bl);
            END IF;
            v_ret := v_ret || CHR(10) || i.seq || ' - ' || ' غرامه رقم ' || p_penalty_nbr || ' بتاريخ : '
                     || TO_CHAR(p_penalty_date, 'MI-MM-YYYY') || ' قيمة الغرامه ' || v_amt || ' لوكيل الشحن '
                     || v_agnt_name || ' رقم بوليصه ' || v_bl_seq || '.' || CHR(10);
        END LOOP;
        RETURN v_ret;
    END penalty_message;

    -- ARD server setting (SC_PORT_SETTING SYSOBJ_ID 999, PORT_CD 99 - user decision 2026-11-25, as IMPR2110)
    FUNCTION ard_setting (p_name IN VARCHAR2) RETURN VARCHAR2
    IS
        v_value sc_port_setting.var_value%TYPE;
    BEGIN
        SELECT MAX(s.var_value) INTO v_value FROM sc_port_setting s
         WHERE s.port_cd = 99 AND s.sysobj_id = 999 AND s.var_name = p_name;
        IF v_value IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_ard_setting || p_name);
        END IF;
        RETURN v_value;
    END ard_setting;

    -- REP.Run_Product of TMPLT EXECUTE_FUNCTION -> ardpdf link of <REPORT>_ARD.ARD_<REPORT> (standard 13-b / 13-c)
    FUNCTION ard_link (p_report IN VARCHAR2, p_values IN apex_t_varchar2) RETURN VARCHAR2
    IS
        v_url VARCHAR2(4000) := ard_setting('ARD_URL');
    BEGIN
        v_url := v_url || CASE WHEN INSTR(v_url, '?') > 0 THEN CHR(38) ELSE '?' END
                 || 'func_name=LIB_APX_USR.' || p_report || '_ARD.ARD_' || p_report;
        FOR i IN 1 .. p_values.COUNT LOOP
            v_url := v_url || CHR(38) || 'P_PARAMETER' || i || '=' || UTL_URL.ESCAPE(p_values(i), TRUE, 'UTF-8');
        END LOOP;
        RETURN v_url || CHR(38) || 'DsName=' || UTL_URL.ESCAPE(ard_setting('ARD_DSNAME'), TRUE, 'UTF-8');
    END ard_link;

    -- URL of an APEX page with the page items that exist on it (P<page>_<name> = value); dialogs open on the
    -- page document (as SUPPORT_ENTRY.OPEN_DIALOG), so the caller uses apex.navigation.redirect for both
    FUNCTION page_url (p_app_id IN NUMBER,
                       p_page   IN NUMBER,
                       p_names  IN apex_t_varchar2,
                       p_values IN apex_t_varchar2) RETURN VARCHAR2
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
        RETURN APEX_PAGE.GET_URL(p_page => p_page, p_clear_cache => TO_CHAR(p_page), p_items => v_items,
                                 p_values => v_values, p_triggering_element => 'apex.jQuery(document)');
    END page_url;

    -- =========================================================================
    -- f345 HELPERS
    -- =========================================================================
    PROCEDURE P0_PAGE_PK_CHECK (P_PAGE_PK       IN OUT VARCHAR2,
                                APP_P_MFST_TYPE IN     NUMBER)
    IS
        v_cnt NUMBER;
    BEGIN
        IF P_PAGE_PK IS NULL THEN
            RETURN;
        END IF;
        P_PAGE_PK := FORMS_APX.ROWID_FROM_URL(P_PAGE_PK);   -- URL-safe ROWID of page 211001 -> ROWID
        SELECT COUNT(*)
          INTO v_cnt
          FROM vssl_mfsts vm
         WHERE vm.ROWID = CHARTOROWID(P0_PAGE_PK_CHECK.P_PAGE_PK)
           AND vm.mfst_type = NVL(P0_PAGE_PK_CHECK.APP_P_MFST_TYPE, vm.mfst_type);
        IF v_cnt = 0 THEN
            P_PAGE_PK := NULL;
        END IF;
    EXCEPTION
        WHEN OTHERS THEN   -- not a ROWID (ORA-01410)
            P_PAGE_PK := NULL;
    END P0_PAGE_PK_CHECK;

    -- =========================================================================
    -- FORM LEVEL
    -- =========================================================================
    PROCEDURE WHEN_NEW_FORM_INSTANCE (APP_P_MFST_TYPE      IN     NUMBER,
                                      P_TRNFRD_MFST        IN     VARCHAR2,
                                      V_USR_TYPE           IN     NUMBER,
                                      APP_P_SHPG_AGNT_NBR  IN     NUMBER,
                                      P_ALLOW_PSNGRS          OUT VARCHAR2,
                                      P_MFST_DT_CHK_DAYS      OUT NUMBER,
                                      P_EDI_START_DATE        OUT VARCHAR2,
                                      P_CNTNR_TIME            OUT VARCHAR2,
                                      P_SHIP_TYPE             OUT NUMBER)
    IS
    BEGIN
        -- an agent user (type 3) without agent number may not use the form: 18-70, EXIT_FORM
        IF V_USR_TYPE = 3 AND APP_P_SHPG_AGNT_NBR IS NULL THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 70);
        END IF;
        P_ALLOW_PSNGRS := NVL(port_setting('ALLOW_PSNGRS', NULL), 'N');
        BEGIN
            P_MFST_DT_CHK_DAYS := TO_NUMBER(port_setting('MFST_DT_CHK_DAYS'));
        EXCEPTION
            WHEN OTHERS THEN
                P_MFST_DT_CHK_DAYS := NULL;
        END;
        P_MFST_DT_CHK_DAYS := NVL(P_MFST_DT_CHK_DAYS, 15);
        P_EDI_START_DATE := port_setting('EDI_START_DATE', 999);    -- :GLOBAL.VAR_EDI_START_DATE
        P_CNTNR_TIME := TO_CHAR(NVL(gnrl.get_customs_setting('CNTNR_TIME', 18), 0));
        -- PU CALL_SHIPS_LOV: oil export -> oil ships (2); transferred land manifest -> type 5
        P_SHIP_TYPE := CASE
                           WHEN APP_P_MFST_TYPE = 3 THEN 2
                           WHEN APP_P_MFST_TYPE IN (1, 2) AND P_TRNFRD_MFST IS NOT NULL THEN 5
                       END;
    END WHEN_NEW_FORM_INSTANCE;

    -- =========================================================================
    -- BLOCK VSSL_MFSTS  -  query
    -- =========================================================================
    FUNCTION PRE_QUERY (P_PORT_CD   IN NUMBER,
                        P_MFST_TYPE IN NUMBER,
                        P_MFST_NBR  IN NUMBER)
       RETURN VARCHAR2
    IS
        v_rowid VARCHAR2(30);
    BEGIN
        -- block WHERE + ORDER BY MFST_DT DESC, MFST_NBR DESC; MFST_NBR.KEY-NEXT-ITEM queries only when COUNT = 1
        SELECT ROWIDTOCHAR(vm.ROWID)
          INTO v_rowid
          FROM vssl_mfsts vm
         WHERE vm.port_cd = PRE_QUERY.P_PORT_CD
           AND vm.mfst_type = PRE_QUERY.P_MFST_TYPE
           AND vm.mfst_nbr = PRE_QUERY.P_MFST_NBR;
        RETURN v_rowid;
    EXCEPTION
        WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
            RETURN NULL;
    END PRE_QUERY;

    PROCEDURE MFST_NBR_WHEN_VALIDATE_ITEM (P_PORT_CD     IN     NUMBER,
                                           P_MFST_TYPE   IN     NUMBER,
                                           P_MFST_NBR    IN     NUMBER,
                                           P_MFST_EXISTS    OUT VARCHAR2)
    IS
        v_count NUMBER;
    BEGIN
        P_MFST_EXISTS := 'N';
        SELECT COUNT(vm.mfst_nbr)
          INTO v_count
          FROM vssl_mfsts vm
         WHERE vm.port_cd = MFST_NBR_WHEN_VALIDATE_ITEM.P_PORT_CD
           AND vm.mfst_nbr = MFST_NBR_WHEN_VALIDATE_ITEM.P_MFST_NBR
           AND vm.mfst_type = MFST_NBR_WHEN_VALIDATE_ITEM.P_MFST_TYPE;
        IF v_count = 0 THEN
            FORMS_APX.DISPLAY_ARABIC_INFO(18, 80);
        ELSIF v_count = 1 THEN
            P_MFST_EXISTS := 'Y';
        ELSE
            -- Forms: CALL_MFSTS_LOV (LOV form LOV_VSSL_MFSTS) to choose the date. APEX (version 002): 'M' opens the
            -- search page 211001 (f345 P0_SEARCH_URL), which lists the manifests to choose from.
            P_MFST_EXISTS := 'M';
        END IF;
    END MFST_NBR_WHEN_VALIDATE_ITEM;

    PROCEDURE POST_QUERY (P_PORT_CD                    IN     NUMBER,
                          P_MFST_TYPE                  IN     NUMBER,
                          P_MFST_NBR                   IN     NUMBER,
                          P_MFST_DT                    IN     VARCHAR2,
                          P_SHIP_CD                    IN     NUMBER,
                          P_SHPG_AGNT_NBR              IN     NUMBER,
                          P_TRNFR_SRCE_PORT_CD         IN     NUMBER,
                          P_PORT_NAME                     OUT VARCHAR2,
                          P_MFST_G_DT                     OUT VARCHAR2,
                          P_AGNT_ARBC_NAME                OUT VARCHAR2,
                          P_VSSL_ARBC_NAME2               OUT VARCHAR2,
                          P_SHP_VSSL_ENG_NAME             OUT VARCHAR2,
                          P_SHP_NTLY_CTRY_CD              OUT NUMBER,
                          P_CRTY_ARBC_NAME                OUT VARCHAR2,
                          P_TANKER_OWNER_ARBC_NAME    OUT VARCHAR2,
                          P_TANKER_OWNER_ENG_NAME     OUT VARCHAR2,
                          P_TRNFR_PORT_NAME               OUT VARCHAR2,
                          P_TRANSMISSION_LOC              OUT VARCHAR2,
                          P_EDI_STA_CD                    OUT NUMBER)
    IS
        v_mfst_dt  DATE := hdate(P_MFST_DT);
        v_activity NUMBER;
        v_vssl     VARCHAR2(200);
        v_key      VARCHAR2(200);
    BEGIN
        v_key := manifest_key(P_PORT_CD, P_MFST_TYPE, P_MFST_NBR, v_mfst_dt);
        P_PORT_NAME := port_name(P_PORT_CD);
        P_MFST_G_DT := TO_CHAR(hijdate_db.to_greg(v_mfst_dt), c_gregorian_format);
        P_AGNT_ARBC_NAME := agent_name(P_SHPG_AGNT_NBR);
        P_TRNFR_PORT_NAME := port_name(P_TRNFR_SRCE_PORT_CD);
        SHIP_CD_WHEN_VALIDATE_ITEM(P_PORT_CD, P_SHIP_CD, P_VSSL_ARBC_NAME2, v_vssl, P_SHP_VSSL_ENG_NAME,
                                   P_SHP_NTLY_CTRY_CD, P_CRTY_ARBC_NAME, P_TANKER_OWNER_ARBC_NAME,
                                   P_TANKER_OWNER_ENG_NAME);
        BEGIN
            SELECT vm.edi_sta_cd
              INTO POST_QUERY.P_EDI_STA_CD
              FROM vssl_mfsts vm
             WHERE vm.port_cd = POST_QUERY.P_PORT_CD AND vm.mfst_type = POST_QUERY.P_MFST_TYPE
               AND vm.mfst_nbr = POST_QUERY.P_MFST_NBR AND vm.mfst_dt = v_mfst_dt;
        EXCEPTION
            WHEN OTHERS THEN
                P_EDI_STA_CD := NULL;
        END;
        SELECT COUNT(1)
          INTO v_activity
          FROM dual
         WHERE EXISTS (SELECT 1 FROM activity_transactions at
                        WHERE at.sysobj_id = 18 AND at.subj_code = 1 AND at.actvy_type = 1
                          AND at.actvy_sub_id = v_key);
        P_TRANSMISSION_LOC := CASE WHEN v_activity > 0 THEN 'تم إدخال المانفيست بالجمرك'
                                   ELSE 'مرسل عن طريق التبادل الإلكتروني' END;
    END POST_QUERY;

    -- =========================================================================
    -- BLOCK VSSL_MFSTS  -  record
    -- =========================================================================
    PROCEDURE WHEN_CREATE_RECORD (P_CURR_PORT_CD      IN     NUMBER,
                                  APP_P_MFST_TYPE     IN     NUMBER,
                                  APP_P_SHPG_AGNT_NBR IN     NUMBER,
                                  P_PORT_CD              OUT NUMBER,
                                  P_PORT_NAME            OUT VARCHAR2,
                                  P_MFST_TYPE            OUT NUMBER,
                                  P_SHPG_AGNT_NBR        OUT NUMBER,
                                  P_AGNT_ARBC_NAME       OUT VARCHAR2,
                                  P_MFST_DT              OUT VARCHAR2,
                                  P_MFST_G_DT            OUT VARCHAR2,
                                  P_MFST_YEAR            OUT NUMBER,
                                  P_MFST_STG_CD          OUT NUMBER)
    IS
        v_today DATE := hijdate_db.cur_hij_date;
    BEGIN
        -- PU SET_DFLTS
        IF P_CURR_PORT_CD <> 34 THEN
            P_PORT_CD := P_CURR_PORT_CD;
            P_PORT_NAME := port_name(P_PORT_CD);
        END IF;
        P_MFST_TYPE := APP_P_MFST_TYPE;
        IF APP_P_SHPG_AGNT_NBR IS NOT NULL THEN
            P_SHPG_AGNT_NBR := APP_P_SHPG_AGNT_NBR;
            P_AGNT_ARBC_NAME := agent_name(APP_P_SHPG_AGNT_NBR);
        END IF;
        P_MFST_DT := FORMS_APX.HIJRI_TEXT(v_today);
        P_MFST_G_DT := TO_CHAR(SYSDATE, c_gregorian_format);
        P_MFST_YEAR := CASE WHEN APP_P_MFST_TYPE IN (2, 3, 5) THEN TO_NUMBER(TO_CHAR(SYSDATE, 'YYYY'))
                            ELSE TO_NUMBER(TO_CHAR(v_today, 'YYYY')) END;
        -- item default 1; VSSL_MFSTS.WHEN-NEW-RECORD-INSTANCE: export manifests start with the agent (2)
        P_MFST_STG_CD := CASE WHEN APP_P_MFST_TYPE IN (2, 3, 5) THEN 2 ELSE 1 END;
    END WHEN_CREATE_RECORD;

    FUNCTION HEADER_IS_LOCKED (P_PORT_CD           IN NUMBER,
                               P_MFST_TYPE         IN NUMBER,
                               P_MFST_NBR          IN NUMBER,
                               P_MFST_DT           IN VARCHAR2,
                               P_MFST_STG_CD       IN NUMBER,
                               P_EDI_STA_CD        IN NUMBER,
                               P_SHPG_AGNT_NBR     IN NUMBER,
                               P_DPTR_DT           IN VARCHAR2,
                               P_CHANGE_ACTIVITY   IN VARCHAR2,
                               P_CURR_PORT_CD      IN NUMBER,
                               V_USR_TYPE          IN NUMBER,
                               APP_P_SHPG_AGNT_NBR IN NUMBER)
       RETURN VARCHAR2
    IS
        v_mfst_dt DATE := hdate(P_MFST_DT);
    BEGIN
        IF P_MFST_NBR IS NULL THEN
            RETURN 'N';                                     -- new manifest (PORT_CD IS NULL -> full operation)
        END IF;
        -- CHK_USER_ALWD_OPRTNS (POST-QUERY): agents may only create import-type manifests, not change them
        IF V_USR_TYPE = 3 AND P_MFST_TYPE NOT IN (2, 3, 5) THEN
            RETURN 'Y';
        END IF;
        IF P_MFST_STG_CD IN (5, 6) AND P_CHANGE_ACTIVITY IS NULL THEN
            RETURN 'Y';
        ELSIF P_EDI_STA_CD = 4 THEN
            RETURN 'Y';
        ELSIF P_MFST_STG_CD NOT IN (5, 6) AND P_CHANGE_ACTIVITY IS NULL
              AND sea_shpmt.chk_mfst_has_bl_dcltn_atch(P_PORT_CD, P_MFST_NBR, v_mfst_dt, P_MFST_TYPE) > 0 THEN
            RETURN 'Y';
        END IF;
        IF P_PORT_CD <> P_CURR_PORT_CD THEN
            RETURN 'Y';
        END IF;
        IF V_USR_TYPE = 3 AND APP_P_SHPG_AGNT_NBR <> P_SHPG_AGNT_NBR THEN
            RETURN 'Y';
        END IF;
        IF manifest_rows('LOAD_PERMITS', P_PORT_CD, P_MFST_TYPE, P_MFST_NBR, v_mfst_dt) > 0
           AND NVL(P_CHANGE_ACTIVITY, '-') <> 'DPTR' THEN
            RETURN 'Y';
        END IF;
        -- agents: an accepted export manifest more than a day after the departure
        IF P_MFST_STG_CD IN (5, 6) AND P_MFST_TYPE IN (2, 3, 5) AND V_USR_TYPE = 3
           AND hijdate_db.hij_date_diff_in_days(hdate(P_DPTR_DT), hijdate_db.cur_hij_date) > 1 THEN
            RETURN 'Y';
        END IF;
        RETURN 'N';
    END HEADER_IS_LOCKED;

    FUNCTION DETAIL_IS_LOCKED (P_BLOCK             IN VARCHAR2,
                               P_HEADER_LOCKED     IN VARCHAR2,
                               P_PORT_CD           IN NUMBER,
                               P_MFST_TYPE         IN NUMBER,
                               P_MFST_NBR          IN NUMBER,
                               P_MFST_DT           IN VARCHAR2,
                               P_MFST_STG_CD       IN NUMBER,
                               P_EDI_STA_CD        IN NUMBER,
                               P_SHPG_AGNT_NBR     IN NUMBER,
                               P_CURR_PORT_CD      IN NUMBER,
                               V_USR_TYPE          IN NUMBER,
                               APP_P_SHPG_AGNT_NBR IN NUMBER)
       RETURN VARCHAR2
    IS
    BEGIN
        IF P_MFST_NBR IS NULL THEN
            RETURN 'Y';            -- Prevent Masterless Operations: the header is stored first
        END IF;
        IF P_BLOCK = 'MFST_FRAMES' THEN
            IF (P_MFST_STG_CD = 5 AND P_MFST_TYPE IN (1, 4)) OR P_EDI_STA_CD = 4 THEN
                RETURN 'Y';
            END IF;
        ELSIF P_BLOCK IN ('VSSL_PSNGR_STATS', 'MFST_ROUTES') THEN
            IF P_MFST_STG_CD = 5 OR P_EDI_STA_CD = 4 OR (P_BLOCK = 'VSSL_PSNGR_STATS' AND V_USR_TYPE = 3) THEN
                RETURN 'Y';
            END IF;
        ELSIF P_BLOCK = 'MFST_PCS' THEN
            IF P_MFST_STG_CD = 5 OR P_EDI_STA_CD = 4 THEN
                RETURN 'Y';
            END IF;
            RETURN 'N';            -- VSSL_MFSTS.WHEN-NEW-RECORD-INSTANCE never touches MFST_PCS
        ELSE
            RAISE_APPLICATION_ERROR(-20001, 'DETAIL_IS_LOCKED: ' || P_BLOCK);
        END IF;
        IF P_BLOCK IN ('MFST_FRAMES', 'MFST_ROUTES') THEN
            -- VSSL_MFSTS.WHEN-NEW-RECORD-INSTANCE: another port / another agent / load permits / agent import types
            IF P_PORT_CD <> P_CURR_PORT_CD
               OR (V_USR_TYPE = 3 AND APP_P_SHPG_AGNT_NBR <> P_SHPG_AGNT_NBR)
               OR (V_USR_TYPE = 3 AND P_MFST_TYPE NOT IN (2, 3, 5))
               OR manifest_rows('LOAD_PERMITS', P_PORT_CD, P_MFST_TYPE, P_MFST_NBR, hdate(P_MFST_DT)) > 0 THEN
                RETURN 'Y';
            END IF;
        END IF;
        RETURN 'N';
    END DETAIL_IS_LOCKED;

    FUNCTION FRAMES_COUNT_IS_READ_ONLY (P_COLUMN      IN VARCHAR2,
                                        P_MFST_TYPE   IN NUMBER,
                                        P_MFST_STG_CD IN NUMBER,
                                        P_HDR_EDI_STA IN NUMBER,
                                        EDI_STA_CD    IN NUMBER,
                                        P_ARRVL_DT    IN VARCHAR2,
                                        P_DPTR_DT     IN VARCHAR2,
                                        P_JOB_ID      IN NUMBER)
       RETURN BOOLEAN
    IS
    BEGIN
        IF P_MFST_TYPE = 3 THEN
            RETURN FALSE;                                   -- "FOR PETROL OPEN ALWAYS"
        END IF;
        IF (P_MFST_STG_CD = 5 AND P_MFST_TYPE IN (1, 4)) OR EDI_STA_CD = 4 THEN
            RETURN TRUE;
        END IF;
        IF P_MFST_STG_CD = 6 OR (P_MFST_STG_CD = 5 AND P_MFST_TYPE IN (2, 5)) THEN
            IF (P_MFST_TYPE IN (1, 4)
                AND hijdate_db.hij_date_diff_in_days(hdate(P_ARRVL_DT), hijdate_db.cur_hij_date) > 2)
               OR (P_MFST_TYPE IN (2, 5)
                   AND hijdate_db.hij_date_diff_in_days(hdate(P_DPTR_DT), hijdate_db.cur_hij_date) > 1) THEN
                RETURN P_COLUMN = 'AGNT_TOT_BLS' OR NVL(P_JOB_ID, 0) <> 1;
            END IF;
        END IF;
        RETURN FALSE;
    END FRAMES_COUNT_IS_READ_ONLY;

    FUNCTION ITEM_IS_READ_ONLY (P_ITEM_NAME       IN VARCHAR2,
                                P_PAGE_PK         IN VARCHAR2,
                                P_HEADER_LOCKED   IN VARCHAR2,
                                P_CHOSEN_FUN      IN VARCHAR2,
                                P_CHANGE_ACTIVITY IN VARCHAR2,
                                P_MFST_TYPE       IN NUMBER,
                                P_EDI_ACCOUNT_ID  IN VARCHAR2,
                                P_CURR_PORT_CD    IN NUMBER,
                                V_USR_TYPE        IN NUMBER)
       RETURN BOOLEAN
    IS
        v_item VARCHAR2(30) := UPPER(P_ITEM_NAME);
    BEGIN
        -- a support function opens only its own item(s) (WHEN-NEW-RECORD-INSTANCE CHOSEN_FUN branch)
        IF P_CHOSEN_FUN IS NOT NULL THEN
            RETURN NOT (   (P_CHOSEN_FUN = 'SUP_CHNG_SHIP_CD'  AND v_item = 'SHIP_CD')
                        OR (P_CHOSEN_FUN = 'SUP_CHNG_VYG_NBR'  AND v_item = 'VYG_NBR')
                        OR (P_CHOSEN_FUN = 'SUP_CHNG_ARRVL_DT' AND v_item = 'ARRVL_DT')
                        OR (P_CHOSEN_FUN = 'SUP_CHNG_UNLD_DT'  AND v_item = 'UNLD_DT')
                        OR (P_CHOSEN_FUN = 'SUP_CHNG_DPTR_DT'  AND v_item = 'DPTR_DT')
                        OR (P_CHOSEN_FUN = 'CHNG_ALL_MFST_DATA'
                            AND (v_item IN ('SHIP_CD', 'ARRVL_DT', 'UNLD_DT', 'DPTR_DT', 'VYG_NBR', 'TOT_PSNGRS',
                                            'MFST_RMRKS')
                                 OR (v_item = 'SHPG_AGNT_NBR' AND NVL(V_USR_TYPE, 0) <> 3))));
        END IF;
        -- CD25_CRCT_UNLD_DT / UPDT_DPTR_DT: only the arrival and the unloading / departure date
        IF P_CHANGE_ACTIVITY = 'UNLD' THEN
            RETURN v_item NOT IN ('UNLD_DT', 'ARRVL_DT');
        ELSIF P_CHANGE_ACTIVITY = 'DPTR' THEN
            RETURN v_item NOT IN ('DPTR_DT', 'ARRVL_DT');
        END IF;
        IF P_HEADER_LOCKED = 'Y' THEN
            RETURN TRUE;
        END IF;
        IF v_item = 'PORT_CD' THEN
            -- WHEN-NEW-FORM-INSTANCE: PORT_CD enterable only in ports 99 / 34; Update Allowed = false
            RETURN P_PAGE_PK IS NOT NULL OR P_CURR_PORT_CD NOT IN (99, 34);
        ELSIF v_item IN ('MFST_DT') THEN
            RETURN P_PAGE_PK IS NOT NULL;                  -- Update Allowed = false
        ELSIF v_item = 'SHPG_AGNT_NBR' THEN
            -- SET_DFLTS (agent user: not entrable), EDI manifests: not updatable, CHK_USER_ALWD_OPRTNS
            RETURN V_USR_TYPE = 3 OR (P_PAGE_PK IS NOT NULL AND P_EDI_ACCOUNT_ID IS NOT NULL);
        ELSIF V_USR_TYPE = 3 AND P_MFST_TYPE NOT IN (2, 3, 5)
              AND v_item IN ('AGNT_MFST_NBR', 'AGNT_MFST_DT', 'CAPTAIN_ARBC_NAME', 'CAPTAIN_ENG_NAME',
                             'TANKER_GROSS_WT', 'TANKER_NET_WT', 'SHIP_CD', 'VYG_NBR', 'ARRVL_DT', 'MFST_RMRKS',
                             'UNLD_DT') THEN
            RETURN TRUE;                                   -- CHK_USER_ALWD_OPRTNS (agent, import types)
        END IF;
        RETURN FALSE;
    END ITEM_IS_READ_ONLY;

    -- =========================================================================
    -- BLOCK VSSL_MFSTS  -  items (navigation order)
    -- =========================================================================
    FUNCTION PORT_CD_VALIDATION (P_PORT_CD IN NUMBER) RETURN VARCHAR2
    IS
    BEGIN
        IF P_PORT_CD IS NOT NULL AND port_name(P_PORT_CD) IS NULL THEN
            RETURN c_msg_port_invalid;
        END IF;
        RETURN NULL;
    END PORT_CD_VALIDATION;

    PROCEDURE PORT_CD_WHEN_VALIDATE_ITEM (P_PORT_CD   IN     NUMBER,
                                          P_PORT_NAME    OUT VARCHAR2)
    IS
    BEGIN
        P_PORT_NAME := port_name(P_PORT_CD);
    END PORT_CD_WHEN_VALIDATE_ITEM;

    FUNCTION MFST_DT_VALIDATION (P_MFST_DT IN VARCHAR2) RETURN VARCHAR2
    IS
        v_error VARCHAR2(4000) := FORMS_APX.HIJRI_DATE_ERROR(P_MFST_DT);   -- HIJDATE.VALID_HIJ_DATE
    BEGIN
        IF v_error IS NOT NULL THEN
            RETURN v_error;
        END IF;
        IF hdate(P_MFST_DT) > hijdate_db.cur_hij_date THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 90);
        END IF;
        RETURN NULL;
    END MFST_DT_VALIDATION;

    PROCEDURE MFST_DT_WHEN_VALIDATE_ITEM (P_MFST_DT   IN     VARCHAR2,
                                          P_MFST_TYPE IN     NUMBER,
                                          P_MFST_G_DT    OUT VARCHAR2,
                                          P_MFST_YEAR    OUT NUMBER)
    IS
        v_greg DATE;
    BEGIN
        IF FORMS_APX.HIJRI_DATE_ERROR(P_MFST_DT) IS NOT NULL THEN
            RETURN;
        END IF;
        v_greg := hijdate_db.to_greg(hdate(P_MFST_DT));             -- MFST_DT.POST-CHANGE (HIJDATE.TO_GREG)
        P_MFST_G_DT := TO_CHAR(v_greg, c_gregorian_format);
        P_MFST_YEAR := CASE WHEN P_MFST_TYPE IN (2, 3, 5) THEN TO_NUMBER(TO_CHAR(v_greg, 'YYYY'))
                            ELSE TO_NUMBER(TO_CHAR(hdate(P_MFST_DT), 'YYYY')) END;
    END MFST_DT_WHEN_VALIDATE_ITEM;

    FUNCTION SHPG_AGNT_NBR_VALIDATION (P_SHPG_AGNT_NBR  IN NUMBER,
                                       P_MFST_TYPE      IN NUMBER,
                                       P_EDI_START_DATE IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_error    VARCHAR2(1000);
        v_edi_cd   VARCHAR2(100);
        v_edi_agnt shpg_agnts.filler1%TYPE;
    BEGIN
        IF P_SHPG_AGNT_NBR IS NULL THEN
            RETURN NULL;                                    -- Required: native Value Required
        END IF;
        IF sea_shpmt.chk_agnt_is_actv(P_SHPG_AGNT_NBR, v_error, v_edi_cd) <= 0 THEN
            RETURN v_error;
        END IF;
        IF agent_name(P_SHPG_AGNT_NBR) IS NULL THEN
            RETURN c_msg_agent_invalid;                     -- CGFK$CHK_VSSL_MFSTS_VM_SHAG_FK
        END IF;
        IF NVL(P_EDI_START_DATE, 'NULL') <> 'NULL' AND P_MFST_TYPE = 1 THEN
            BEGIN
                SELECT shag.filler1 INTO v_edi_agnt FROM shpg_agnts shag
                 WHERE shag.shpg_agnt_nbr = SHPG_AGNT_NBR_VALIDATION.P_SHPG_AGNT_NBR;
            EXCEPTION
                WHEN NO_DATA_FOUND THEN
                    RETURN c_msg_agent_error;
            END;
            IF v_edi_agnt = 'EDI' THEN
                RETURN c_msg_agent_edi;
            END IF;
        END IF;
        RETURN NULL;
    END SHPG_AGNT_NBR_VALIDATION;

    PROCEDURE SHPG_AGNT_NBR_VALIDATE_ITEM (P_SHPG_AGNT_NBR  IN     NUMBER,
                                           P_AGNT_ARBC_NAME    OUT VARCHAR2)
    IS
    BEGIN
        P_AGNT_ARBC_NAME := agent_name(P_SHPG_AGNT_NBR);
    END SHPG_AGNT_NBR_VALIDATE_ITEM;

    FUNCTION SHIP_CD_VALIDATION (P_PORT_CD     IN NUMBER,
                                 P_SHIP_CD     IN NUMBER,
                                 P_MFST_TYPE   IN NUMBER,
                                 P_MFST_NBR    IN NUMBER,
                                 P_MFST_STG_CD IN NUMBER,
                                 P_CHOSEN_FUN  IN VARCHAR2,
                                 P_TRNFRD_MFST IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_ship_type ships.ship_type_cd%TYPE;
        v_status    ships.ship_status%TYPE;
        v_imo       NUMBER;
    BEGIN
        IF P_SHIP_CD IS NULL THEN
            RETURN NULL;
        END IF;
        BEGIN
            SELECT shp.ship_type_cd, shp.ship_status, COUNT(shp.imo_cd) OVER ()
              INTO v_ship_type, v_status, v_imo
              FROM ships shp
             WHERE shp.port_cd = SHIP_CD_VALIDATION.P_PORT_CD
               AND shp.ship_cd = SHIP_CD_VALIDATION.P_SHIP_CD;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                -- Forms: SELECT ... INTO raises (unhandled -> FRM-40735); CGFK$CHK_... warns "رمز باخرة غير موجود"
                RETURN 'رمز باخرة غير موجود..تأكد من الرمز الصحيح';
        END;
        IF v_ship_type <> 5 AND v_imo = 0 THEN
            RETURN c_msg_no_imo;
        END IF;
        -- PU DSP_SHIP_DATA: an inactive ship on a new / structure-stage manifest or in SUP_CHNG_SHIP_CD
        IF v_status = 0 AND ((P_MFST_NBR IS NULL OR P_MFST_STG_CD < 2) OR P_CHOSEN_FUN = 'SUP_CHNG_SHIP_CD') THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 998);
            -- SUGGESTION: Forms raises FORM_TRIGGER_FAILURE without a text here; 18-998 is the suspended-ship text.
        END IF;
        IF P_MFST_TYPE IN (1, 2) AND P_TRNFRD_MFST IS NOT NULL AND v_ship_type <> 5 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 100);
        ELSIF P_MFST_TYPE = 3 AND v_ship_type <> 2 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 105);
        END IF;
        RETURN NULL;
    END SHIP_CD_VALIDATION;

    PROCEDURE SHIP_CD_WHEN_VALIDATE_ITEM (P_PORT_CD                    IN     NUMBER,
                                          P_SHIP_CD                    IN     NUMBER,
                                          P_VSSL_ARBC_NAME2               OUT VARCHAR2,
                                          P_VSSL_ARBC_NAME                OUT VARCHAR2,
                                          P_SHP_VSSL_ENG_NAME             OUT VARCHAR2,
                                          P_SHP_NTLY_CTRY_CD              OUT NUMBER,
                                          P_CRTY_ARBC_NAME                OUT VARCHAR2,
                                          P_TANKER_OWNER_ARBC_NAME    OUT VARCHAR2,
                                          P_TANKER_OWNER_ENG_NAME     OUT VARCHAR2)
    IS
    BEGIN
        IF P_SHIP_CD IS NULL THEN
            RETURN;
        END IF;
        SELECT shp.vssl_arbc_name, shp.vssl_arbc_name, shp.vssl_eng_name, shp.ntly_ctry_cd, l_ctry.crty_arbc_name,
               shp.tanker_owner_arbc_name, shp.tanker_owner_eng_name
          INTO SHIP_CD_WHEN_VALIDATE_ITEM.P_VSSL_ARBC_NAME2, SHIP_CD_WHEN_VALIDATE_ITEM.P_VSSL_ARBC_NAME,
               SHIP_CD_WHEN_VALIDATE_ITEM.P_SHP_VSSL_ENG_NAME, SHIP_CD_WHEN_VALIDATE_ITEM.P_SHP_NTLY_CTRY_CD,
               SHIP_CD_WHEN_VALIDATE_ITEM.P_CRTY_ARBC_NAME, SHIP_CD_WHEN_VALIDATE_ITEM.P_TANKER_OWNER_ARBC_NAME,
               SHIP_CD_WHEN_VALIDATE_ITEM.P_TANKER_OWNER_ENG_NAME
          FROM ships shp, countries l_ctry
         WHERE shp.ship_cd = SHIP_CD_WHEN_VALIDATE_ITEM.P_SHIP_CD
           AND shp.port_cd = SHIP_CD_WHEN_VALIDATE_ITEM.P_PORT_CD
           AND l_ctry.ctry_cd = shp.ntly_ctry_cd;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            NULL;                                           -- DSP_SHIP_DATA: WHEN NO_DATA_FOUND THEN NULL
    END SHIP_CD_WHEN_VALIDATE_ITEM;

    FUNCTION TRNFR_SRCE_PORT_CD_VALIDATION (P_TRNFR_SRCE_PORT_CD IN NUMBER,
                                            P_MFST_TYPE          IN NUMBER,
                                            P_TRNFRD_MFST        IN VARCHAR2,
                                            P_CURR_PORT_CD       IN NUMBER)
       RETURN VARCHAR2
    IS
    BEGIN
        IF P_MFST_TYPE IN (1, 2) AND P_TRNFRD_MFST IS NOT NULL THEN
            IF P_TRNFR_SRCE_PORT_CD IS NULL THEN
                RETURN 'وارد من جمرك يجب إدخاله';   -- RAISE without text in Forms
            ELSIF P_TRNFR_SRCE_PORT_CD = P_CURR_PORT_CD THEN
                RETURN FORMS_APX.ARABIC_MESSAGE(18, 110);
            END IF;
        END IF;
        IF P_TRNFR_SRCE_PORT_CD IS NOT NULL AND port_name(P_TRNFR_SRCE_PORT_CD) IS NULL THEN
            RETURN c_msg_trnfr_port;
        END IF;
        RETURN NULL;
    END TRNFR_SRCE_PORT_CD_VALIDATION;

    PROCEDURE TRNFR_PORT_WHEN_VALIDATE_ITEM (P_TRNFR_SRCE_PORT_CD IN     NUMBER,
                                             P_TRNFR_PORT_NAME       OUT VARCHAR2)
    IS
    BEGIN
        P_TRNFR_PORT_NAME := port_name(P_TRNFR_SRCE_PORT_CD);   -- NULL code: CGSF$CLRLU_VSSL_MFSTS_VM_SDP_F
    END TRNFR_PORT_WHEN_VALIDATE_ITEM;

    -- "lies more than MFST_DT_CHK_DAYS from the manifest date" (ARRVL / UNLD / DPTR)
    FUNCTION days_message (p_date_label IN VARCHAR2, p_days IN NUMBER) RETURN VARCHAR2
    IS
    BEGIN
        RETURN 'لا يمكن أن يكون ' || p_date_label || ' أكبر من أو أقل من تاريخ المانفيست بأكثر من ' || p_days || ' يوم';
    END days_message;

    FUNCTION ARRVL_DT_VALIDATION (P_ARRVL_DT         IN VARCHAR2,
                                  P_UNLD_DT          IN VARCHAR2,
                                  P_DPTR_DT          IN VARCHAR2,
                                  P_MFST_DT          IN VARCHAR2,
                                  P_MFST_TYPE        IN NUMBER,
                                  P_CHOSEN_FUN       IN VARCHAR2,
                                  P_MFST_DT_CHK_DAYS IN NUMBER)
       RETURN VARCHAR2
    IS
        v_error VARCHAR2(4000) := FORMS_APX.HIJRI_DATE_ERROR(P_ARRVL_DT);
    BEGIN
        IF v_error IS NOT NULL THEN
            RETURN v_error;
        END IF;
        IF P_ARRVL_DT IS NULL THEN
            IF P_MFST_TYPE IN (1, 3) THEN
                RETURN 'تاريخ الوصول يجب إدخاله';   -- RAISE without text
            END IF;
            RETURN NULL;
        END IF;
        IF NVL(P_CHOSEN_FUN, 'NULL') <> 'SUP_CHNG_ARRVL_DT' AND P_MFST_DT_CHK_DAYS > 0
           AND ABS(hijdate_db.hij_date_diff_in_days(hdate(P_ARRVL_DT), hdate(P_MFST_DT))) > P_MFST_DT_CHK_DAYS THEN
            RETURN days_message('تاريخ الوصول', P_MFST_DT_CHK_DAYS);
        END IF;
        IF P_MFST_TYPE IN (1, 3) AND P_UNLD_DT IS NOT NULL
           AND TO_CHAR(hdate(P_ARRVL_DT), 'YYYY-MM-MI') > TO_CHAR(hdate(P_UNLD_DT), 'YYYY-MM-MI') THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 115);
        END IF;
        IF P_MFST_TYPE IN (2, 3, 5) AND P_DPTR_DT IS NOT NULL
           AND TO_CHAR(hdate(P_ARRVL_DT), 'YYYY-MM-MI') > TO_CHAR(hdate(P_DPTR_DT), 'YYYY-MM-MI') THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 130);
        END IF;
        RETURN NULL;
    END ARRVL_DT_VALIDATION;

    FUNCTION UNLD_DT_VALIDATION (P_UNLD_DT          IN VARCHAR2,
                                 P_ARRVL_DT         IN VARCHAR2,
                                 P_MFST_DT          IN VARCHAR2,
                                 P_MFST_TYPE        IN NUMBER,
                                 P_CHOSEN_FUN       IN VARCHAR2,
                                 P_MFST_DT_CHK_DAYS IN NUMBER)
       RETURN VARCHAR2
    IS
        v_error VARCHAR2(4000) := FORMS_APX.HIJRI_DATE_ERROR(P_UNLD_DT);
    BEGIN
        IF v_error IS NOT NULL THEN
            RETURN v_error;
        END IF;
        IF P_MFST_TYPE IN (1, 4) AND P_ARRVL_DT IS NOT NULL AND P_UNLD_DT IS NOT NULL
           AND TO_CHAR(hdate(P_ARRVL_DT), 'YYYY-MM-MI') > TO_CHAR(hdate(P_UNLD_DT), 'YYYY-MM-MI') THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 120);
        END IF;
        IF P_UNLD_DT IS NULL THEN
            IF P_MFST_TYPE IN (1, 4) THEN
                RETURN 'تاريخ التفريغ يجب إدخاله';   -- RAISE without text
            END IF;
            RETURN NULL;
        END IF;
        IF NVL(P_CHOSEN_FUN, 'NULL') <> 'SUP_CHNG_UNLD_DT' AND P_MFST_DT_CHK_DAYS > 0
           AND ABS(hijdate_db.hij_date_diff_in_days(hdate(P_UNLD_DT), hdate(P_MFST_DT))) > P_MFST_DT_CHK_DAYS THEN
            RETURN days_message('تاريخ التفريغ', P_MFST_DT_CHK_DAYS);
        END IF;
        RETURN NULL;
    END UNLD_DT_VALIDATION;

    FUNCTION DPTR_DT_VALIDATION (P_DPTR_DT          IN VARCHAR2,
                                 P_ARRVL_DT         IN VARCHAR2,
                                 P_PORT_CD          IN NUMBER,
                                 P_MFST_TYPE        IN NUMBER,
                                 P_MFST_NBR         IN NUMBER,
                                 P_MFST_DT          IN VARCHAR2,
                                 P_CHOSEN_FUN       IN VARCHAR2,
                                 P_MFST_DT_CHK_DAYS IN NUMBER)
       RETURN VARCHAR2
    IS
        v_error   VARCHAR2(4000) := FORMS_APX.HIJRI_DATE_ERROR(P_DPTR_DT);
        v_cnt     NUMBER;
        v_mfst_dt DATE;
        v_dptr_dt DATE;
    BEGIN
        IF v_error IS NOT NULL THEN
            RETURN v_error;
        END IF;
        IF P_MFST_TYPE NOT IN (2, 3, 5) THEN
            RETURN NULL;
        END IF;
        IF P_DPTR_DT IS NULL THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 125);
        END IF;
        IF NVL(P_CHOSEN_FUN, 'NULL') <> 'SUP_CHNG_DPTR_DT' AND P_MFST_DT_CHK_DAYS > 0
           AND ABS(hijdate_db.hij_date_diff_in_days(hdate(P_DPTR_DT), hdate(P_MFST_DT))) > P_MFST_DT_CHK_DAYS THEN
            RETURN days_message('تاريخ الإبحار', P_MFST_DT_CHK_DAYS);
        END IF;
        IF P_ARRVL_DT IS NOT NULL
           AND TO_CHAR(hdate(P_ARRVL_DT), 'YYYY-MM-MI') > TO_CHAR(hdate(P_DPTR_DT), 'YYYY-MM-MI') THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 130);
        END IF;
        IF P_MFST_TYPE = 5 THEN
            v_mfst_dt := hdate(P_MFST_DT);
            v_dptr_dt := hdate(P_DPTR_DT);
            SELECT COUNT(1)
              INTO v_cnt
              FROM dual
             WHERE EXISTS (SELECT 1
                             FROM load_permits lp, transhp_items tri, vssl_bls vb
                            WHERE lp.port_cd = DPTR_DT_VALIDATION.P_PORT_CD
                              AND lp.mfst_type = DPTR_DT_VALIDATION.P_MFST_TYPE
                              AND lp.mfst_nbr = DPTR_DT_VALIDATION.P_MFST_NBR
                              AND lp.mfst_dt = v_mfst_dt
                              AND lp.port_cd = tri.port_cd AND lp.permit_nbr = tri.permit_nbr
                              AND lp.permit_dt = tri.permit_dt AND tri.port_cd = vb.port_cd
                              AND tri.mfst_type = vb.mfst_type AND tri.mfst_nbr = vb.mfst_nbr
                              AND tri.mfst_dt = vb.mfst_dt AND tri.bl_seq = vb.bl_seq
                              AND TO_CHAR(vb.bl_unld_dt, 'RRRR-MM-MI')
                                  > TO_CHAR(v_dptr_dt, 'RRRR-MM-MI'));
            IF v_cnt > 0 THEN
                RETURN FORMS_APX.ARABIC_MESSAGE(18, 336);
            END IF;
        END IF;
        RETURN NULL;
    END DPTR_DT_VALIDATION;

    FUNCTION TANKER_GROSS_WT_VALIDATION (P_MFST_TYPE       IN NUMBER,
                                         P_TANKER_GROSS_WT IN NUMBER)
       RETURN VARCHAR2
    IS
    BEGIN
        IF P_MFST_TYPE = 3 AND P_TANKER_GROSS_WT IS NULL THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 135);
        END IF;
        RETURN NULL;
    END TANKER_GROSS_WT_VALIDATION;

    FUNCTION TANKER_NET_WT_VALIDATION (P_MFST_TYPE       IN NUMBER,
                                       P_TANKER_GROSS_WT IN NUMBER,
                                       P_TANKER_NET_WT   IN NUMBER)
       RETURN VARCHAR2
    IS
    BEGIN
        IF P_MFST_TYPE = 3 AND P_TANKER_NET_WT IS NULL THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 140);
        END IF;
        IF P_MFST_TYPE = 3 AND P_TANKER_NET_WT > P_TANKER_GROSS_WT THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 145);
        END IF;
        RETURN NULL;
    END TANKER_NET_WT_VALIDATION;

    -- =========================================================================
    -- BLOCK VSSL_MFSTS  -  DML
    -- =========================================================================
    PROCEDURE PRE_INSERT (P_PORT_CD        IN     NUMBER,
                          P_MFST_TYPE      IN     NUMBER,
                          P_MFST_NBR       IN OUT NUMBER,
                          P_MFST_DT        IN     VARCHAR2,
                          P_SHPG_AGNT_NBR  IN     NUMBER,
                          P_ARRVL_DT       IN     VARCHAR2,
                          P_UNLD_DT        IN     VARCHAR2,
                          P_PORT_TYPE      IN     NUMBER,
                          V_USR_TYPE       IN     NUMBER,
                          P_CURR_PORT_CD   IN     NUMBER,
                          SSO_APP_USER     IN     VARCHAR2,
                          P_GLOBAL_V_WS_ID IN     VARCHAR2)
    IS
        v_today      DATE := hijdate_db.cur_hij_date;
        v_tmp_dt     DATE;
        v_start      sc_port_setting.var_value%TYPE;
        v_lp_nbr     NUMBER;
        v_lp_dt      DATE;
        v_mfst_nbr   NUMBER;
        v_mfst_dt    DATE;
        v_error      VARCHAR2(1000);
        v_edi_err    VARCHAR2(100);
        v_disable_dt sc_port_setting.var_value%TYPE;
    BEGIN
        -- MFST_NBR.WHEN-VALIDATE-ITEM (new manifest of an agent user): creation only through EDI after the date
        IF P_MFST_TYPE IN (1, 2, 3, 4, 5) AND V_USR_TYPE = 3 THEN
            v_disable_dt := NVL(port_setting('AGNT_EXPRT_DISBLE_DT'), 'NULL');
            IF v_disable_dt <> 'NULL' AND TO_CHAR(v_today, 'RRRR-MM-MI') >= v_disable_dt THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_edi_only);
            END IF;
        END IF;
        IF P_MFST_TYPE = 5 THEN
            -- an unapproved load permit of the same agent on an older transshipment manifest
            v_tmp_dt := hijdate_db.add_hij_days(v_today, -TO_NUMBER(port_setting('DAYS_AFTER_TRNSHP_DP')));
            v_start := port_setting('ORACLE_PROD_START_DT', NULL);
            BEGIN
                SELECT lp.permit_nbr, lp.permit_dt, vm.mfst_nbr, vm.mfst_dt
                  INTO v_lp_nbr, v_lp_dt, v_mfst_nbr, v_mfst_dt
                  FROM load_permits lp, vssl_mfsts vm
                 WHERE lp.port_cd = vm.port_cd AND lp.mfst_type = vm.mfst_type
                   AND lp.mfst_nbr = vm.mfst_nbr AND lp.mfst_dt = vm.mfst_dt
                   AND lp.shpg_agnt_nbr = PRE_INSERT.P_SHPG_AGNT_NBR AND lp.pymt_sta_cd < 2
                   AND v_tmp_dt > vm.dptr_dt AND TO_CHAR(lp.permit_dt, 'RRRR-MM-MI') > v_start
                   AND ROWNUM = 1;
                FORMS_APX.FORM_TRIGGER_FAILURE('يوجد تصريح تحميل برقم ' || v_lp_nbr || ' وتاريخ '
                    || TO_CHAR(v_lp_dt, 'MI-MM-RRRR') || ' على مانفيست ' || v_mfst_nbr || ' بتاريخ '
                    || TO_CHAR(v_mfst_dt, 'MI-MM-RRRR') || 'لنفس وكيل الشحن لم يتم اعتماده');
            EXCEPTION
                WHEN NO_DATA_FOUND THEN
                    NULL;
            END;
            -- unpaid storage fees on a load permit of the same agent
            v_tmp_dt := hijdate_db.add_hij_days(v_today, -TO_NUMBER(port_setting('DAYS_B4_STP_4_STRG')));
            BEGIN
                SELECT lp.permit_nbr, lp.permit_dt, vm.mfst_nbr, vm.mfst_dt
                  INTO v_lp_nbr, v_lp_dt, v_mfst_nbr, v_mfst_dt
                  FROM load_permits lp, vssl_mfsts vm
                 WHERE lp.port_cd = vm.port_cd AND lp.mfst_type = vm.mfst_type
                   AND lp.mfst_nbr = vm.mfst_nbr AND lp.mfst_dt = vm.mfst_dt
                   AND lp.shpg_agnt_nbr = PRE_INSERT.P_SHPG_AGNT_NBR AND lp.pymt_sta_cd NOT IN (3, 4)
                   AND EXISTS (SELECT 1 FROM bl_strg_fees bs
                                WHERE bs.port_cd = lp.port_cd AND bs.permit_nbr = lp.permit_nbr
                                  AND bs.permit_dt = lp.permit_dt AND NVL(bs.strg_fees, 0) > 0)
                   AND v_tmp_dt > vm.dptr_dt AND TO_CHAR(lp.permit_dt, 'RRRR-MM-MI') > v_start
                   AND ROWNUM = 1;
                FORMS_APX.FORM_TRIGGER_FAILURE('يوجد تصريح تحميل برقم ' || v_lp_nbr || ' وتاريخ '
                    || TO_CHAR(v_lp_dt, 'MI-MM-RRRR') || ' على مانفيست ' || v_mfst_nbr || ' بتاريخ '
                    || TO_CHAR(v_mfst_dt, 'MI-MM-RRRR') || 'لنفس وكيل الشحن لم يتم تسديد الأرضيات المستحقة عليه');
            EXCEPTION
                WHEN NO_DATA_FOUND THEN
                    NULL;
            END;
            -- an unaccepted direct transshipment export manifest of the same agent
            BEGIN
                SELECT vm.mfst_nbr, vm.mfst_dt
                  INTO v_lp_nbr, v_lp_dt
                  FROM vssl_mfsts vm
                 WHERE vm.mfst_type = 5 AND vm.shpg_agnt_nbr = PRE_INSERT.P_SHPG_AGNT_NBR
                   AND vm.mfst_stg_cd < 5 AND v_tmp_dt >= vm.dptr_dt
                   AND TO_CHAR(vm.mfst_dt, 'RRRR-MM-MI') > v_start AND ROWNUM = 1;
                FORMS_APX.FORM_TRIGGER_FAILURE('يوجد مانفيست مسافنة صادر مباشر برقم ' || v_lp_nbr || ' وتاريخ '
                    || TO_CHAR(v_lp_dt, 'MI-MM-RRRR') || 'لنفس وكيل الشحن لم يتم قبوله');
            EXCEPTION
                WHEN NO_DATA_FOUND THEN
                    NULL;
            END;
        END IF;
        IF P_MFST_TYPE IN (1, 4, 6) AND (P_ARRVL_DT IS NULL OR P_UNLD_DT IS NULL) THEN
            FORMS_APX.FORM_TRIGGER_FAILURE;                -- import / transshipment: both dates (validations say which)
        END IF;
        P_MFST_NBR := sea_shpmt.get_next_mfst_nbr(P_CURR_PORT_CD, P_MFST_TYPE, v_error, v_edi_err);
        IF v_error IS NOT NULL THEN
            P_MFST_NBR := NULL;
            FORMS_APX.FORM_TRIGGER_FAILURE(v_error);
        END IF;
        IF P_PORT_TYPE = 2 AND P_PORT_CD <> 34 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE('PORT_TYPE2');   -- MESSAGE('PORT_TYPE2') as in Forms
        END IF;
        add_activity(c_subject_header, 1, manifest_key(P_PORT_CD, P_MFST_TYPE, P_MFST_NBR, hdate(P_MFST_DT)),
                     P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
    END PRE_INSERT;

    PROCEDURE PRE_UPDATE (P_PORT_CD         IN     NUMBER,
                          P_MFST_TYPE       IN     NUMBER,
                          P_MFST_NBR        IN     NUMBER,
                          P_MFST_DT         IN     VARCHAR2,
                          P_UNLD_DT         IN OUT VARCHAR2,
                          P_DPTR_DT         IN OUT VARCHAR2,
                          P_EDI_ACCOUNT_ID  IN     VARCHAR2,
                          P_EDI_STA_CD      IN     NUMBER,
                          P_CHOSEN_FUN      IN     VARCHAR2,
                          P_CHANGE_ACTIVITY IN     VARCHAR2,
                          P_PORT_TYPE       IN     NUMBER,
                          G_PORT_CD         IN     VARCHAR2,
                          G_SUPP_TITLE_CD   IN     VARCHAR2,
                          G_LETTER_NBR      IN     VARCHAR2,
                          G_LETTER_DT       IN     VARCHAR2,
                          P_CURR_PORT_CD    IN     NUMBER,
                          SSO_APP_USER      IN     VARCHAR2,
                          P_GLOBAL_V_WS_ID  IN     VARCHAR2)
    IS
        v_mfst_dt DATE := hdate(P_MFST_DT);
        v_db_unld DATE;
        v_db_dptr DATE;
        v_key     VARCHAR2(200) := manifest_key(P_PORT_CD, P_MFST_TYPE, P_MFST_NBR, v_mfst_dt);
        v_type    NUMBER;
    BEGIN
        SELECT vm.unld_dt, vm.dptr_dt INTO v_db_unld, v_db_dptr FROM vssl_mfsts vm
         WHERE vm.port_cd = PRE_UPDATE.P_PORT_CD AND vm.mfst_type = PRE_UPDATE.P_MFST_TYPE
           AND vm.mfst_nbr = PRE_UPDATE.P_MFST_NBR AND vm.mfst_dt = v_mfst_dt;
        -- UPDT_UNLD_DT / SUP_CHNG_UNLD_DT: DPTR_DT := the unloading date before the change;
        -- UPDT_DPTR_DT / SUP_CHNG_DPTR_DT: UNLD_DT := the departure date before the change (WNRI / EXEC_FUNS)
        IF P_CHANGE_ACTIVITY = 'UNLD' OR P_CHOSEN_FUN = 'SUP_CHNG_UNLD_DT' THEN
            P_DPTR_DT := FORMS_APX.HIJRI_TEXT(v_db_unld);
        ELSIF P_CHANGE_ACTIVITY = 'DPTR' OR P_CHOSEN_FUN = 'SUP_CHNG_DPTR_DT' THEN
            P_UNLD_DT := FORMS_APX.HIJRI_TEXT(v_db_dptr);
        END IF;
        enable_mafame(P_EDI_ACCOUNT_ID, P_EDI_STA_CD);
        IF P_PORT_TYPE = 2 THEN
            sea_shpmt.disable_mafame;
            FORMS_APX.FORM_TRIGGER_FAILURE;
        END IF;
        IF P_MFST_TYPE = 1 AND TO_CHAR(v_db_unld, 'MI-MM-RRRR') <> TO_CHAR(hdate(P_UNLD_DT), 'MI-MM-RRRR') THEN
            update_bls(P_PORT_CD, P_MFST_TYPE, P_MFST_NBR, v_mfst_dt, hdate(P_UNLD_DT));
        END IF;
        IF P_MFST_TYPE = 1 AND P_DPTR_DT IS NOT NULL
           AND TO_CHAR(hdate(P_DPTR_DT), 'MI-MM-YYYY') != TO_CHAR(hdate(P_UNLD_DT), 'MI-MM-YYYY')
           AND P_CHANGE_ACTIVITY = 'UNLD' THEN
            update_sadad_bills(P_PORT_CD, P_MFST_TYPE, P_MFST_NBR, v_mfst_dt);
            add_activity(c_subject_header, 6, v_key, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
        END IF;
        IF P_CHANGE_ACTIVITY = 'DPTR' THEN
            add_activity(c_subject_header, 7, v_key, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
            IF P_MFST_TYPE <> 1
               AND TO_CHAR(hdate(P_DPTR_DT), 'RRRR-MM-MI') > TO_CHAR(hdate(P_UNLD_DT), 'RRRR-MM-MI') THEN
                UPDATE load_permits lp SET lp.pymt_sta_cd = 2
                 WHERE lp.port_cd = PRE_UPDATE.P_PORT_CD AND lp.mfst_type = PRE_UPDATE.P_MFST_TYPE
                   AND lp.mfst_nbr = PRE_UPDATE.P_MFST_NBR AND lp.mfst_dt = v_mfst_dt AND lp.pymt_sta_cd = 4;
            END IF;
        END IF;
        -- support functions: activity 8 ship / 9 voyage / 10 arrival / 11 unloading / 12 departure / 20 all data
        v_type := CASE P_CHOSEN_FUN WHEN 'SUP_CHNG_SHIP_CD' THEN 8 WHEN 'SUP_CHNG_VYG_NBR' THEN 9
                                    WHEN 'SUP_CHNG_ARRVL_DT' THEN 10 WHEN 'SUP_CHNG_UNLD_DT' THEN 11
                                    WHEN 'SUP_CHNG_DPTR_DT' THEN 12 WHEN 'CHNG_ALL_MFST_DATA' THEN 20 END;
        IF v_type IS NOT NULL THEN
            IF P_CHOSEN_FUN IN ('SUP_CHNG_UNLD_DT', 'SUP_CHNG_DPTR_DT') THEN
                db_journal.journaling_on(TO_NUMBER(G_PORT_CD), TO_NUMBER(G_SUPP_TITLE_CD), G_LETTER_NBR,
                                         FORMS_APX.HIJRI_TEXT_TO_DATE(G_LETTER_DT));
            END IF;
            add_activity(c_subject_header, v_type, v_key, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
            IF P_CHOSEN_FUN = 'SUP_CHNG_DPTR_DT'
               AND TO_CHAR(hdate(P_DPTR_DT), 'RRRR-MM-MI') > TO_CHAR(hdate(P_UNLD_DT), 'RRRR-MM-MI') THEN
                UPDATE load_permits lp SET lp.pymt_sta_cd = 2
                 WHERE lp.port_cd = PRE_UPDATE.P_PORT_CD AND lp.mfst_type = PRE_UPDATE.P_MFST_TYPE
                   AND lp.mfst_nbr = PRE_UPDATE.P_MFST_NBR AND lp.mfst_dt = v_mfst_dt
                   AND lp.pymt_sta_cd IN (3, 4);
            ELSIF P_CHOSEN_FUN = 'CHNG_ALL_MFST_DATA' THEN
                mark_declarations(P_PORT_CD, P_MFST_TYPE, P_MFST_NBR, v_mfst_dt);
            END IF;
        END IF;
    END PRE_UPDATE;

    PROCEDURE POST_UPDATE
    IS
    BEGIN
        BEGIN
            IF db_journal.is_journaling_on THEN
                db_journal.journaling_off;
            END IF;
            sea_shpmt.disable_mafame;
        EXCEPTION
            WHEN OTHERS THEN
                NULL;                                       -- as in Forms
        END;
    END POST_UPDATE;

    PROCEDURE PRE_DELETE
    IS
    BEGIN
        FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_delete);
    END PRE_DELETE;

    -- =========================================================================
    -- BLOCK MFST_FRAMES
    -- =========================================================================
    FUNCTION FRAMES_AGNT_NBR_VALIDATION (SHPG_AGNT_NBR     IN NUMBER,
                                         APEX$ROW_STATUS   IN VARCHAR2,
                                         P_PORT_CD         IN NUMBER,
                                         P_MFST_TYPE       IN NUMBER,
                                         P_MFST_NBR        IN NUMBER,
                                         P_MFST_DT         IN VARCHAR2,
                                         P_SHPG_AGNT_NBR   IN NUMBER,
                                         P_EDI_START_DATE  IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_error    VARCHAR2(1000);
        v_edi_cd   VARCHAR2(100);
        v_edi_agnt shpg_agnts.filler1%TYPE;
        v_cnt      NUMBER;
        v_mfst_dt  DATE := hdate(P_MFST_DT);
    BEGIN
        IF SHPG_AGNT_NBR IS NULL THEN
            RETURN c_msg_agent_required;                    -- MSGGETTEXT 78 'الوكيل'
        END IF;
        -- the EDI check reads the header agent (:VSSL_MFSTS.SHPG_AGNT_NBR) as in Forms
        IF NVL(P_EDI_START_DATE, 'NULL') <> 'NULL' AND P_MFST_TYPE = 1 THEN
            BEGIN
                SELECT shag.filler1 INTO v_edi_agnt FROM shpg_agnts shag
                 WHERE shag.shpg_agnt_nbr = FRAMES_AGNT_NBR_VALIDATION.P_SHPG_AGNT_NBR;
            EXCEPTION
                WHEN NO_DATA_FOUND THEN
                    RETURN c_msg_agent_error;
            END;
            IF v_edi_agnt = 'EDI' THEN
                RETURN c_msg_agent_edi;
            END IF;
        END IF;
        IF agent_name(SHPG_AGNT_NBR) IS NULL THEN
            RETURN c_msg_frame_agent;                       -- CGFK$CHK_MFST_FRAMES_MF_SHAG_F
        END IF;
        IF sea_shpmt.chk_agnt_is_actv(SHPG_AGNT_NBR, v_error, v_edi_cd) <= 0 THEN
            RETURN v_error;                                 -- KEY-NEXT-ITEM
        END IF;
        IF APEX$ROW_STATUS = 'C' THEN                       -- CGUV$CHK_MF_PK (Update Allowed = false)
            SELECT COUNT(*) INTO v_cnt FROM mfst_frames mf
             WHERE mf.shpg_agnt_nbr = FRAMES_AGNT_NBR_VALIDATION.SHPG_AGNT_NBR
               AND mf.mfst_type = FRAMES_AGNT_NBR_VALIDATION.P_MFST_TYPE
               AND mf.port_cd = FRAMES_AGNT_NBR_VALIDATION.P_PORT_CD
               AND mf.mfst_nbr = FRAMES_AGNT_NBR_VALIDATION.P_MFST_NBR
               AND mf.mfst_dt = v_mfst_dt;
            IF v_cnt > 0 THEN
                RETURN c_msg_frame_duplicate;
            END IF;
        END IF;
        RETURN NULL;
    END FRAMES_AGNT_NBR_VALIDATION;

    PROCEDURE FRAMES_AGNT_NBR_VALIDATE_ITEM (SHPG_AGNT_NBR      IN     NUMBER,
                                             P_PORT_CD          IN     NUMBER,
                                             P_MFST_TYPE        IN     NUMBER,
                                             P_MFST_NBR         IN     NUMBER,
                                             P_MFST_DT          IN     VARCHAR2,
                                             AGNT_ARBC_NAME        OUT VARCHAR2,
                                             ACTL_RGSTRD_BLS       OUT NUMBER,
                                             ACTL_RGSTRD_CNTNRS    OUT NUMBER)
    IS
        v_mfst_dt DATE := hdate(P_MFST_DT);
    BEGIN
        AGNT_ARBC_NAME := agent_name(SHPG_AGNT_NBR);
        -- PU DSP_RGSTRD_BLS_CNTS
        SELECT COUNT(vb.bl_seq) INTO FRAMES_AGNT_NBR_VALIDATE_ITEM.ACTL_RGSTRD_BLS FROM vssl_bls vb
         WHERE vb.mfst_nbr = FRAMES_AGNT_NBR_VALIDATE_ITEM.P_MFST_NBR
           AND vb.mfst_type = FRAMES_AGNT_NBR_VALIDATE_ITEM.P_MFST_TYPE
           AND vb.mfst_dt = v_mfst_dt AND vb.port_cd = FRAMES_AGNT_NBR_VALIDATE_ITEM.P_PORT_CD
           AND vb.shpg_agnt_nbr = FRAMES_AGNT_NBR_VALIDATE_ITEM.SHPG_AGNT_NBR;
        SELECT COUNT(vc.cntnr_seq) INTO FRAMES_AGNT_NBR_VALIDATE_ITEM.ACTL_RGSTRD_CNTNRS FROM vssl_cntnrs vc
         WHERE vc.mfst_nbr = FRAMES_AGNT_NBR_VALIDATE_ITEM.P_MFST_NBR
           AND vc.mfst_type = FRAMES_AGNT_NBR_VALIDATE_ITEM.P_MFST_TYPE
           AND vc.mfst_dt = v_mfst_dt AND vc.port_cd = FRAMES_AGNT_NBR_VALIDATE_ITEM.P_PORT_CD
           AND vc.shpg_agnt_nbr = FRAMES_AGNT_NBR_VALIDATE_ITEM.SHPG_AGNT_NBR;
    END FRAMES_AGNT_NBR_VALIDATE_ITEM;

    FUNCTION MFST_FRAMES_RECORD_VALIDATION (SHPG_AGNT_NBR      IN NUMBER,
                                            AGNT_TOT_BLS       IN NUMBER,
                                            EXCESS_BLS         IN NUMBER,
                                            SHORTAGE_BLS       IN NUMBER,
                                            AGNT_TOT_CNTNRS    IN NUMBER,
                                            AGNT_TOT_LDPRMTS   IN NUMBER,
                                            ACTL_RGSTRD_BLS    IN NUMBER,
                                            ACTL_RGSTRD_CNTNRS IN NUMBER,
                                            P_MFST_TYPE        IN NUMBER)
       RETURN VARCHAR2
    IS
        v_total NUMBER := NVL(AGNT_TOT_BLS, 0) + NVL(EXCESS_BLS, 0) + NVL(SHORTAGE_BLS, 0);
    BEGIN
        -- PU CHK_FRAME_BLS
        IF SHPG_AGNT_NBR IS NOT NULL AND v_total = 0
           AND (P_MFST_TYPE != 5 AND NOT (P_MFST_TYPE = 2 AND NVL(AGNT_TOT_LDPRMTS, 0) > 0)) THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 25);
        ELSIF v_total >= 0 AND v_total < NVL(ACTL_RGSTRD_BLS, 0) THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 30);
        END IF;
        -- PU CHK_FRAME_CNTNRS
        IF AGNT_TOT_CNTNRS >= 0 AND AGNT_TOT_CNTNRS < NVL(ACTL_RGSTRD_CNTNRS, 0) THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 35);
        END IF;
        RETURN NULL;
        -- AGNT_TOT_LDPRMTS.WHEN-VALIDATE-ITEM only warns ('W', c_msg_frame_total): CHK_FRAME_BLS covers the error case.
    END MFST_FRAMES_RECORD_VALIDATION;

    PROCEDURE MFST_FRAMES_SAVE_ROW (APEX$ROW_STATUS  IN     VARCHAR2,
                                    ROW_ID           IN OUT VARCHAR2,
                                    PORT_CD          IN     NUMBER,
                                    MFST_TYPE        IN     NUMBER,
                                    MFST_NBR         IN     NUMBER,
                                    MFST_DT          IN     VARCHAR2,
                                    SHPG_AGNT_NBR    IN     NUMBER,
                                    AGNT_TOT_BLS     IN     NUMBER,
                                    EXCESS_BLS       IN     NUMBER,
                                    SHORTAGE_BLS     IN     NUMBER,
                                    AGNT_TOT_CNTNRS  IN     NUMBER,
                                    AGNT_TOT_LDPRMTS IN     NUMBER,
                                    ACTL_RGSTRD_BLS  IN     NUMBER,
                                    P_EDI_ACCOUNT_ID IN     VARCHAR2,
                                    P_EDI_STA_CD     IN     NUMBER,
                                    P_PORT_TYPE      IN     NUMBER,
                                    P_CURR_PORT_CD   IN     NUMBER,
                                    SSO_APP_USER     IN     VARCHAR2,
                                    P_GLOBAL_V_WS_ID IN     VARCHAR2)
    IS
        v_rowid   ROWID;
        v_mfst_dt DATE := hdate(MFST_DT);
        v_key     VARCHAR2(200) := manifest_key(PORT_CD, MFST_TYPE, MFST_NBR, v_mfst_dt) || '!' || SHPG_AGNT_NBR;
    BEGIN
        IF APEX$ROW_STATUS = 'D' THEN
            check_not_edi_accepted(P_EDI_STA_CD);           -- PRE-DELETE
        END IF;
        enable_mafame(P_EDI_ACCOUNT_ID, P_EDI_STA_CD);
        IF P_PORT_TYPE = 2 AND (APEX$ROW_STATUS <> 'C' OR PORT_CD <> 34) THEN
            sea_shpmt.disable_mafame;
            FORMS_APX.FORM_TRIGGER_FAILURE;
        END IF;
        IF APEX$ROW_STATUS = 'C' THEN
            add_activity(c_subject_frame, 1, v_key, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
            INSERT INTO mfst_frames (port_cd, mfst_type, mfst_nbr, mfst_dt, shpg_agnt_nbr, agnt_tot_bls, excess_bls,
                                     shortage_bls, agnt_tot_cntnrs, agnt_tot_ldprmts)
            VALUES (MFST_FRAMES_SAVE_ROW.PORT_CD, MFST_FRAMES_SAVE_ROW.MFST_TYPE, MFST_FRAMES_SAVE_ROW.MFST_NBR,
                    v_mfst_dt, MFST_FRAMES_SAVE_ROW.SHPG_AGNT_NBR, MFST_FRAMES_SAVE_ROW.AGNT_TOT_BLS,
                    MFST_FRAMES_SAVE_ROW.EXCESS_BLS, MFST_FRAMES_SAVE_ROW.SHORTAGE_BLS,
                    MFST_FRAMES_SAVE_ROW.AGNT_TOT_CNTNRS, MFST_FRAMES_SAVE_ROW.AGNT_TOT_LDPRMTS)
            RETURNING ROWID INTO v_rowid;
            ROW_ID := ROWIDTOCHAR(v_rowid);
        ELSIF APEX$ROW_STATUS = 'U' THEN
            add_activity(c_subject_frame, 2, v_key, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
            UPDATE mfst_frames mf
               SET mf.agnt_tot_bls     = MFST_FRAMES_SAVE_ROW.AGNT_TOT_BLS,
                   mf.excess_bls       = MFST_FRAMES_SAVE_ROW.EXCESS_BLS,
                   mf.shortage_bls     = MFST_FRAMES_SAVE_ROW.SHORTAGE_BLS,
                   mf.agnt_tot_cntnrs  = MFST_FRAMES_SAVE_ROW.AGNT_TOT_CNTNRS,
                   mf.agnt_tot_ldprmts = MFST_FRAMES_SAVE_ROW.AGNT_TOT_LDPRMTS
             WHERE mf.ROWID = CHARTOROWID(MFST_FRAMES_SAVE_ROW.ROW_ID);
        ELSIF APEX$ROW_STATUS = 'D' THEN
            add_activity(c_subject_frame, 3, v_key, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
            IF NVL(ACTL_RGSTRD_BLS, 0) > 0 THEN             -- the agent has registered BLs
                sea_shpmt.disable_mafame;
                FORMS_APX.FORM_TRIGGER_FAILURE;
            END IF;
            DELETE FROM mfst_frames mf WHERE mf.ROWID = CHARTOROWID(MFST_FRAMES_SAVE_ROW.ROW_ID);
        END IF;
        sea_shpmt.disable_mafame;                           -- POST-INSERT / POST-UPDATE / POST-DELETE
    END MFST_FRAMES_SAVE_ROW;

    -- =========================================================================
    -- BLOCKS VSSL_PSNGR_STATS / MFST_ROUTES
    -- =========================================================================
    FUNCTION PSNGR_CTRY_CD_VALIDATION (CTRY_CD IN NUMBER) RETURN VARCHAR2
    IS
    BEGIN
        IF CTRY_CD IS NOT NULL AND country_name(CTRY_CD) IS NULL THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(1, 80);
        END IF;
        RETURN NULL;
    END PSNGR_CTRY_CD_VALIDATION;

    PROCEDURE CTRY_CD_WHEN_VALIDATE_ITEM (CTRY_CD        IN     NUMBER,
                                          CRTY_ARBC_NAME    OUT VARCHAR2)
    IS
    BEGIN
        CRTY_ARBC_NAME := country_name(CTRY_CD);
    END CTRY_CD_WHEN_VALIDATE_ITEM;

    PROCEDURE VSSL_PSNGR_STATS_SAVE_ROW (APEX$ROW_STATUS  IN     VARCHAR2,
                                         ROW_ID           IN OUT VARCHAR2,
                                         PORT_CD          IN     NUMBER,
                                         MFST_TYPE        IN     NUMBER,
                                         MFST_NBR         IN     NUMBER,
                                         MFST_DT          IN     VARCHAR2,
                                         STAT_SEQ         IN OUT NUMBER,
                                         CTRY_CD          IN     NUMBER,
                                         VISA_TYPE_CD     IN     NUMBER,
                                         PSNGRS_COUNT     IN     NUMBER,
                                         P_PORT_TYPE      IN     NUMBER,
                                         P_CURR_PORT_CD   IN     NUMBER,
                                         SSO_APP_USER     IN     VARCHAR2,
                                         P_GLOBAL_V_WS_ID IN     VARCHAR2)
    IS
        v_rowid   ROWID;
        v_mfst_dt DATE := hdate(MFST_DT);
    BEGIN
        IF P_PORT_TYPE = 2 AND (APEX$ROW_STATUS <> 'C' OR PORT_CD <> 34) THEN
            FORMS_APX.FORM_TRIGGER_FAILURE;
        END IF;
        IF APEX$ROW_STATUS = 'C' THEN
            SELECT NVL(MAX(vps.stat_seq), 0) + 1 INTO VSSL_PSNGR_STATS_SAVE_ROW.STAT_SEQ FROM vssl_psngr_stats vps
             WHERE vps.port_cd = VSSL_PSNGR_STATS_SAVE_ROW.PORT_CD AND vps.mfst_type = VSSL_PSNGR_STATS_SAVE_ROW.MFST_TYPE
               AND vps.mfst_nbr = VSSL_PSNGR_STATS_SAVE_ROW.MFST_NBR AND vps.mfst_dt = v_mfst_dt;
        END IF;
        add_activity(c_subject_psngr, CASE APEX$ROW_STATUS WHEN 'C' THEN 1 WHEN 'U' THEN 2 ELSE 3 END,
                     manifest_key(PORT_CD, MFST_TYPE, MFST_NBR, v_mfst_dt) || '!' || STAT_SEQ,
                     P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
        IF APEX$ROW_STATUS = 'C' THEN
            INSERT INTO vssl_psngr_stats (port_cd, mfst_type, mfst_nbr, mfst_dt, stat_seq, ctry_cd, visa_type_cd,
                                          psngrs_count)
            VALUES (VSSL_PSNGR_STATS_SAVE_ROW.PORT_CD, VSSL_PSNGR_STATS_SAVE_ROW.MFST_TYPE,
                    VSSL_PSNGR_STATS_SAVE_ROW.MFST_NBR, v_mfst_dt, VSSL_PSNGR_STATS_SAVE_ROW.STAT_SEQ,
                    VSSL_PSNGR_STATS_SAVE_ROW.CTRY_CD, VSSL_PSNGR_STATS_SAVE_ROW.VISA_TYPE_CD,
                    VSSL_PSNGR_STATS_SAVE_ROW.PSNGRS_COUNT)
            RETURNING ROWID INTO v_rowid;
            ROW_ID := ROWIDTOCHAR(v_rowid);
        ELSIF APEX$ROW_STATUS = 'U' THEN
            UPDATE vssl_psngr_stats vps
               SET vps.ctry_cd      = VSSL_PSNGR_STATS_SAVE_ROW.CTRY_CD,
                   vps.visa_type_cd = VSSL_PSNGR_STATS_SAVE_ROW.VISA_TYPE_CD,
                   vps.psngrs_count = VSSL_PSNGR_STATS_SAVE_ROW.PSNGRS_COUNT
             WHERE vps.ROWID = CHARTOROWID(VSSL_PSNGR_STATS_SAVE_ROW.ROW_ID);
        ELSIF APEX$ROW_STATUS = 'D' THEN
            DELETE FROM vssl_psngr_stats vps WHERE vps.ROWID = CHARTOROWID(VSSL_PSNGR_STATS_SAVE_ROW.ROW_ID);
        END IF;
    END VSSL_PSNGR_STATS_SAVE_ROW;

    FUNCTION ROUTES_CTRY_CD_VALIDATION (CTRY_CD      IN NUMBER,
                                        FRGN_PORT_CD IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        IF (CTRY_CD IS NULL AND FRGN_PORT_CD IS NOT NULL)
           OR (CTRY_CD IS NOT NULL AND country_name(CTRY_CD) IS NULL) THEN
            RETURN 'الدولة يجب إدخاله';   -- RAISE without text in Forms
        END IF;
        RETURN NULL;
    END ROUTES_CTRY_CD_VALIDATION;

    FUNCTION ROUTES_FRGN_PORT_VALIDATION (CTRY_CD      IN NUMBER,
                                          FRGN_PORT_CD IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_name foriegn_ports.port_eng_name%TYPE;
    BEGIN
        IF CTRY_CD IS NULL AND FRGN_PORT_CD IS NULL THEN
            RETURN NULL;
        END IF;
        FRGN_PORT_WHEN_VALIDATE_ITEM(CTRY_CD, FRGN_PORT_CD, v_name);
        IF v_name IS NULL THEN
            RETURN 'رمز الجمرك غير صحيح..استخدم القائمة للاستعلام';   -- CGFK$CHK_MFST_ROUTES_MR_FP_FK
        END IF;
        RETURN NULL;
    END ROUTES_FRGN_PORT_VALIDATION;

    PROCEDURE FRGN_PORT_WHEN_VALIDATE_ITEM (CTRY_CD          IN     NUMBER,
                                            FRGN_PORT_CD     IN     VARCHAR2,
                                            FP_PORT_ENG_NAME    OUT VARCHAR2)
    IS
    BEGIN
        SELECT fp.port_eng_name INTO FRGN_PORT_WHEN_VALIDATE_ITEM.FP_PORT_ENG_NAME FROM foriegn_ports fp
         WHERE fp.ctry_cd = FRGN_PORT_WHEN_VALIDATE_ITEM.CTRY_CD
           AND fp.port_cd = FRGN_PORT_WHEN_VALIDATE_ITEM.FRGN_PORT_CD
           AND fp.port_type_cd = 1 AND fp.port_status = 1;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            FP_PORT_ENG_NAME := NULL;
    END FRGN_PORT_WHEN_VALIDATE_ITEM;

    PROCEDURE MFST_ROUTES_SAVE_ROW (APEX$ROW_STATUS  IN     VARCHAR2,
                                    ROW_ID           IN OUT VARCHAR2,
                                    PORT_CD          IN     NUMBER,
                                    MFST_TYPE        IN     NUMBER,
                                    MFST_NBR         IN     NUMBER,
                                    MFST_DT          IN     VARCHAR2,
                                    ORDER_SEQ        IN OUT NUMBER,
                                    CTRY_CD          IN     NUMBER,
                                    FRGN_PORT_CD     IN     VARCHAR2,
                                    FRGN_PORT_RMRKS  IN     VARCHAR2,
                                    ROUTE_ISN        IN OUT NUMBER,
                                    P_EDI_ACCOUNT_ID IN     VARCHAR2,
                                    P_EDI_STA_CD     IN     NUMBER,
                                    P_PORT_TYPE      IN     NUMBER,
                                    P_CURR_PORT_CD   IN     NUMBER,
                                    SSO_APP_USER     IN     VARCHAR2,
                                    P_GLOBAL_V_WS_ID IN     VARCHAR2)
    IS
        v_rowid   ROWID;
        v_mfst_dt DATE := hdate(MFST_DT);
        v_key     VARCHAR2(300) := manifest_key(PORT_CD, MFST_TYPE, MFST_NBR, v_mfst_dt) || '!' || CTRY_CD || '!1!'
                                   || FRGN_PORT_CD;     -- PORT_TYPE_CD is always 1 (WHEN-CREATE-RECORD / PRE-INSERT)
    BEGIN
        enable_mafame(P_EDI_ACCOUNT_ID, P_EDI_STA_CD);
        IF P_PORT_TYPE = 2 AND (APEX$ROW_STATUS <> 'C' OR PORT_CD <> 34) THEN
            sea_shpmt.disable_mafame;
            FORMS_APX.FORM_TRIGGER_FAILURE;
        END IF;
        IF APEX$ROW_STATUS = 'C' THEN
            add_activity(c_subject_route, 1, v_key, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
            IF ORDER_SEQ IS NULL THEN
                SELECT NVL(MAX(mr.order_seq), 0) + 1 INTO MFST_ROUTES_SAVE_ROW.ORDER_SEQ FROM mfst_routes mr
                 WHERE mr.port_cd = MFST_ROUTES_SAVE_ROW.PORT_CD AND mr.mfst_type = MFST_ROUTES_SAVE_ROW.MFST_TYPE
                   AND mr.mfst_nbr = MFST_ROUTES_SAVE_ROW.MFST_NBR AND mr.mfst_dt = v_mfst_dt;
            END IF;
            IF ROUTE_ISN IS NULL THEN                        -- CGUI$GET_NEXT_SEA_ROUTE_ISN_SE
                ROUTE_ISN := gnrl.get_sequence_value(P_CURR_PORT_CD, 'SEA_ROUTE_ISN_SEQ');
            END IF;
            INSERT INTO mfst_routes (port_cd, mfst_type, mfst_nbr, mfst_dt, order_seq, ctry_cd, frgn_port_cd,
                                     port_type_cd, frgn_port_rmrks, route_isn)
            VALUES (MFST_ROUTES_SAVE_ROW.PORT_CD, MFST_ROUTES_SAVE_ROW.MFST_TYPE, MFST_ROUTES_SAVE_ROW.MFST_NBR,
                    v_mfst_dt, MFST_ROUTES_SAVE_ROW.ORDER_SEQ, MFST_ROUTES_SAVE_ROW.CTRY_CD,
                    MFST_ROUTES_SAVE_ROW.FRGN_PORT_CD, 1, MFST_ROUTES_SAVE_ROW.FRGN_PORT_RMRKS,
                    MFST_ROUTES_SAVE_ROW.ROUTE_ISN)
            RETURNING ROWID INTO v_rowid;
            ROW_ID := ROWIDTOCHAR(v_rowid);
        ELSIF APEX$ROW_STATUS = 'U' THEN
            UPDATE mfst_routes mr
               SET mr.order_seq       = MFST_ROUTES_SAVE_ROW.ORDER_SEQ,
                   mr.frgn_port_rmrks = MFST_ROUTES_SAVE_ROW.FRGN_PORT_RMRKS
             WHERE mr.ROWID = CHARTOROWID(MFST_ROUTES_SAVE_ROW.ROW_ID);
        ELSIF APEX$ROW_STATUS = 'D' THEN
            add_activity(c_subject_route, 2, v_key, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
            DELETE FROM mfst_routes mr WHERE mr.ROWID = CHARTOROWID(MFST_ROUTES_SAVE_ROW.ROW_ID);
        END IF;
        sea_shpmt.disable_mafame;
    END MFST_ROUTES_SAVE_ROW;

    -- =========================================================================
    -- BLOCK MFST_PCS
    -- =========================================================================
    FUNCTION PORT_CNTRCTR_CD_VALIDATION (PORT_CNTRCTR_CD IN VARCHAR2,
                                         APEX$ROW_STATUS IN VARCHAR2,
                                         P_PORT_CD       IN NUMBER,
                                         P_MFST_TYPE     IN NUMBER,
                                         P_MFST_NBR      IN NUMBER,
                                         P_MFST_DT       IN VARCHAR2,
                                         P_CURR_PORT_CD  IN NUMBER)
       RETURN VARCHAR2
    IS
        v_cnt     NUMBER;
        v_mfst_dt DATE := hdate(P_MFST_DT);
    BEGIN
        IF PORT_CNTRCTR_CD IS NULL THEN
            RETURN c_msg_contractor_req;
        END IF;
        SELECT COUNT(*) INTO v_cnt FROM port_contractors pc
         WHERE pc.port_cntrctr_cd = PORT_CNTRCTR_CD_VALIDATION.PORT_CNTRCTR_CD
           AND pc.port_cntrctr_status = 1
           AND EXISTS (SELECT 1 FROM port_cntrctr_dschrg_areas pcda
                        WHERE pcda.port_cntrctr_cd = PORT_CNTRCTR_CD_VALIDATION.PORT_CNTRCTR_CD
                          AND pcda.port_cd = PORT_CNTRCTR_CD_VALIDATION.P_CURR_PORT_CD);
        IF v_cnt = 0 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(1, 120);
        END IF;
        IF APEX$ROW_STATUS = 'C' THEN                       -- CGUV$CHK_MPC_PK
            SELECT COUNT(*) INTO v_cnt FROM mfst_pcs mpc
             WHERE mpc.port_cntrctr_cd = PORT_CNTRCTR_CD_VALIDATION.PORT_CNTRCTR_CD
               AND mpc.port_cd = PORT_CNTRCTR_CD_VALIDATION.P_PORT_CD
               AND mpc.mfst_nbr = PORT_CNTRCTR_CD_VALIDATION.P_MFST_NBR
               AND mpc.mfst_dt = v_mfst_dt
               AND mpc.mfst_type = PORT_CNTRCTR_CD_VALIDATION.P_MFST_TYPE;
            IF v_cnt > 0 THEN
                RETURN c_msg_contractor_dup;
            END IF;
        END IF;
        RETURN NULL;
    END PORT_CNTRCTR_CD_VALIDATION;

    PROCEDURE CNTRCTR_WHEN_VALIDATE_ITEM (PORT_CNTRCTR_CD         IN     VARCHAR2,
                                          L_PC_PORT_CNTRCTR_ANAME    OUT VARCHAR2)
    IS
    BEGIN
        SELECT l_pc.port_cntrctr_aname INTO CNTRCTR_WHEN_VALIDATE_ITEM.L_PC_PORT_CNTRCTR_ANAME FROM port_contractors l_pc
         WHERE l_pc.port_cntrctr_cd = CNTRCTR_WHEN_VALIDATE_ITEM.PORT_CNTRCTR_CD;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            L_PC_PORT_CNTRCTR_ANAME := NULL;
    END CNTRCTR_WHEN_VALIDATE_ITEM;

    PROCEDURE MFST_PCS_SAVE_ROW (APEX$ROW_STATUS IN     VARCHAR2,
                                 ROW_ID          IN OUT VARCHAR2,
                                 PORT_CD         IN     NUMBER,
                                 MFST_TYPE       IN     NUMBER,
                                 MFST_NBR        IN     NUMBER,
                                 MFST_DT         IN     VARCHAR2,
                                 PORT_CNTRCTR_CD IN     VARCHAR2,
                                 PC_RMRKS        IN     VARCHAR2)
    IS
        v_rowid   ROWID;
        v_mfst_dt DATE := hdate(MFST_DT);
    BEGIN
        IF APEX$ROW_STATUS = 'C' THEN
            INSERT INTO mfst_pcs (port_cd, mfst_type, mfst_nbr, mfst_dt, port_cntrctr_cd, pc_rmrks)
            VALUES (MFST_PCS_SAVE_ROW.PORT_CD, MFST_PCS_SAVE_ROW.MFST_TYPE, MFST_PCS_SAVE_ROW.MFST_NBR,
                    v_mfst_dt, MFST_PCS_SAVE_ROW.PORT_CNTRCTR_CD, MFST_PCS_SAVE_ROW.PC_RMRKS)
            RETURNING ROWID INTO v_rowid;
            ROW_ID := ROWIDTOCHAR(v_rowid);
        ELSIF APEX$ROW_STATUS = 'U' THEN
            UPDATE mfst_pcs mpc SET mpc.pc_rmrks = MFST_PCS_SAVE_ROW.PC_RMRKS
             WHERE mpc.ROWID = CHARTOROWID(MFST_PCS_SAVE_ROW.ROW_ID);
        ELSIF APEX$ROW_STATUS = 'D' THEN
            DELETE FROM mfst_pcs mpc WHERE mpc.ROWID = CHARTOROWID(MFST_PCS_SAVE_ROW.ROW_ID);
        END IF;
    END MFST_PCS_SAVE_ROW;

    -- =========================================================================
    -- FUNCTIONS
    -- =========================================================================
    FUNCTION ADJ_FUNS (P_PORT_CD           IN NUMBER,
                       P_MFST_TYPE         IN NUMBER,
                       P_MFST_NBR          IN NUMBER,
                       P_MFST_DT           IN VARCHAR2,
                       P_MFST_STG_CD       IN NUMBER,
                       P_SHPG_AGNT_NBR     IN NUMBER,
                       P_EDI_ACCOUNT_ID    IN VARCHAR2,
                       P_CHOSEN_FUN        IN VARCHAR2,
                       P_HEADER_LOCKED     IN VARCHAR2,
                       P_PORT_TYPE         IN NUMBER,
                       V_USR_TYPE          IN NUMBER,
                       APP_P_SHPG_AGNT_NBR IN NUMBER,
                       P_CURR_PORT_CD      IN NUMBER)
       RETURN VARCHAR2
    IS
        v_list      VARCHAR2(4000);
        v_mfst_dt   DATE := hdate(P_MFST_DT);
        v_frame_bls NUMBER;
        v_rgst_bls  NUMBER;
        v_cnt       NUMBER;
        v_own_agent BOOLEAN := P_SHPG_AGNT_NBR = APP_P_SHPG_AGNT_NBR OR APP_P_SHPG_AGNT_NBR IS NULL;
        -- a BL of the manifest with the condition exists (ADJ_FUNS: ACCPT_TRNSFR_BLS, APPROVE_EXCESS_BLS, ACCPT_EXCESS_BLS)
        FUNCTION bls_exist (p_condition IN VARCHAR2) RETURN BOOLEAN IS
        BEGIN
            SELECT COUNT(*) INTO v_cnt FROM dual
             WHERE EXISTS (SELECT 1 FROM vssl_bls vb
                            WHERE vb.port_cd = ADJ_FUNS.P_PORT_CD AND vb.mfst_type = ADJ_FUNS.P_MFST_TYPE
                              AND vb.mfst_nbr = ADJ_FUNS.P_MFST_NBR AND vb.mfst_dt = v_mfst_dt
                              AND (   (p_condition = 'TRANSFER' AND vb.bl_sta_cd = 1 AND vb.bl_stg_cd <> 5
                                       AND vb.dlvry_port_cd <> ADJ_FUNS.P_CURR_PORT_CD AND NVL(vb.edi_sta_cd, 0) <> 4)
                                   OR (p_condition = 'EXCESS' AND vb.bl_stg_cd = 4)
                                   OR (p_condition = 'PENALTY' AND vb.pnlty_sta = 1)));
            RETURN v_cnt > 0;
        END bls_exist;
        PROCEDURE enable (p_code IN VARCHAR2) IS
        BEGIN
            v_list := v_list || CASE WHEN v_list IS NOT NULL THEN ',' END || p_code;
        END enable;
    BEGIN
        IF P_MFST_NBR IS NULL THEN
            RETURN NULL;                                    -- no stored manifest: nothing to run
        END IF;
        IF P_MFST_STG_CD IN (5, 6) THEN
            SELECT SUM(mf.agnt_tot_bls + mf.excess_bls + mf.shortage_bls) INTO v_frame_bls FROM mfst_frames mf
             WHERE mf.port_cd = ADJ_FUNS.P_PORT_CD AND mf.mfst_type = ADJ_FUNS.P_MFST_TYPE
               AND mf.mfst_nbr = ADJ_FUNS.P_MFST_NBR AND mf.mfst_dt = v_mfst_dt;
            SELECT COUNT(vb.bl_seq) INTO v_rgst_bls FROM vssl_bls vb
             WHERE vb.port_cd = ADJ_FUNS.P_PORT_CD AND vb.mfst_type = ADJ_FUNS.P_MFST_TYPE
               AND vb.mfst_nbr = ADJ_FUNS.P_MFST_NBR AND vb.mfst_dt = v_mfst_dt;
        END IF;
        -- stage rules (phase-1 codes; TMPLT.ENABLE_ALL_FUNS then DISABLE_FUN)
        IF P_MFST_STG_CD = 1 THEN
            enable('CD5_TRNFR2AGNT');
        ELSIF P_MFST_STG_CD IN (2, 3) THEN
            IF v_own_agent THEN
                enable('CD10_TRNFR2REVIEW');
            END IF;
            IF P_MFST_STG_CD = 2 AND V_USR_TYPE <> 3 THEN
                enable('CD25_CRCT_UNLD_DT');
            END IF;
        ELSIF P_MFST_STG_CD = 4 THEN
            enable('CD15_BACK2AGNT');
            enable('CD50_ACPT_MFST');
        ELSIF P_MFST_STG_CD = 5 THEN
            enable('CD25_CRCT_UNLD_DT');
            IF v_rgst_bls < v_frame_bls THEN
                enable('CD5_TRNFR2AGNT');
            END IF;
            enable('UPDT_MFST_HDR');
        ELSIF P_MFST_STG_CD = 6 THEN
            enable('CD50_ACPT_MFST');
            IF v_rgst_bls < v_frame_bls THEN
                enable('CD5_TRNFR2AGNT');
            END IF;
            enable('CD25_CRCT_UNLD_DT');
        END IF;
        IF P_HEADER_LOCKED = 'Y' THEN                       -- "block update not allowed"
            enable('UPDT_DPTR_DT');
        END IF;
        -- support functions: queried header, no function running (CURR_BLOCK = VSSL_MFSTS)
        IF P_CHOSEN_FUN IS NULL AND (P_MFST_TYPE <> 1 OR P_MFST_STG_CD = 6) THEN
            enable('SUP_CHNG_SHIP_CD');
            enable('SUP_CHNG_VYG_NBR');
            enable('SUP_CHNG_ARRVL_DT');
            enable('SUP_CHNG_UNLD_DT');
            enable('SUP_CHNG_DPTR_DT');
            IF P_MFST_TYPE <> 1 OR P_EDI_ACCOUNT_ID IS NULL THEN
                enable('SUP_RETURN_TO_MNFST');
            END IF;
            enable('CHNG_ALL_MFST_DATA');
        END IF;
        -- phase 2 (version 002). TMPLT.ENABLE_ALL_FUNS keeps the display / module functions on for every stage
        -- (a manifest without stage: only CD40, CD45, CD20 - never true here, MFST_STG_CD is set on insert).
        enable('CD20_OPEN_DTLS_FRM');
        enable('CD35_OPEN_PRMTS_FRM');
        enable('CD40_DSP_MFST_CNTNRS');
        enable('CD45_DSP_MFST_BLS');
        enable('DSP_MFST_STAT');
        enable('DSP_BLS_DTLS');
        enable('DSP_MFST_ERRS');
        enable('DISP_LPS');
        IF P_MFST_STG_CD = 5 THEN
            enable('PRINT_UNLOAD_PERMIT');
            enable('PRINT_TRAVEL_PERMIT');
        END IF;
        IF P_MFST_STG_CD >= 4 THEN                          -- load permits with transshipped items
            SELECT COUNT(*) INTO v_cnt FROM dual
             WHERE EXISTS (SELECT tri.permit_nbr FROM load_permits lp, transhp_items tri
                            WHERE lp.port_cd = ADJ_FUNS.P_PORT_CD AND lp.mfst_type = ADJ_FUNS.P_MFST_TYPE
                              AND lp.mfst_nbr = ADJ_FUNS.P_MFST_NBR
                              AND TO_CHAR(lp.mfst_dt, 'RRRR-MM-MI') = TO_CHAR(v_mfst_dt, 'RRRR-MM-MI')
                              AND tri.port_cd = lp.port_cd AND tri.permit_nbr = lp.permit_nbr
                              AND tri.permit_dt = lp.permit_dt);
            IF v_cnt > 0 THEN
                enable('PRINT_MNFST_DTLS');
            END IF;
        END IF;
        IF bls_exist('TRANSFER') THEN
            enable('ACCPT_TRNSFR_BLS');
        END IF;
        -- APPROVE_EXCESS_BLS / ACCPT_EXCESS_BLS: Forms tests the agent of the current MFST_FRAMES record when the cursor
        -- is in that block. The drawer is built with the page, before a grid row is chosen: here the manifest-level test;
        -- EXEC_FUNS works on the agent row selected in the contents grid (P_FRAME_AGNT_NBR).
        IF bls_exist('EXCESS') THEN
            enable('APPROVE_EXCESS_BLS');
        END IF;
        IF bls_exist('PENALTY') THEN
            enable('ACCPT_EXCESS_BLS');
        END IF;
        RETURN v_list;
        -- P_PORT_TYPE = 2 only disables CD30_OPEN_SHIPS_FRM (commented out in EXEC_FUNS). RESUB_EDI_MFST stays off: its
        -- EXEC_FUNS code is commented out in the form (only the confirmation would run).
    END ADJ_FUNS;

    PROCEDURE EXEC_FUNS (FUNCTION_CODE      IN     VARCHAR2,
                         P_PORT_CD          IN     NUMBER,
                         P_MFST_TYPE        IN     NUMBER,
                         P_MFST_NBR         IN     NUMBER,
                         P_MFST_DT          IN     VARCHAR2,
                         P_SHPG_AGNT_NBR    IN     NUMBER,
                         P_SHIP_CD          IN     NUMBER,
                         P_VSSL_ARBC_NAME2  IN     VARCHAR2,
                         P_SHP_VSSL_ENG_NAME IN    VARCHAR2,
                         P_UNLD_DT          IN     VARCHAR2,
                         P_DPTR_DT          IN     VARCHAR2,
                         P_EDI_ACCOUNT_ID   IN     VARCHAR2,
                         P_EDI_STA_CD       IN     NUMBER,
                         P_CHOSEN_FUN       IN OUT VARCHAR2,
                         P_CHANGE_ACTIVITY  IN OUT VARCHAR2,
                         P_FRAME_AGNT_NBR   IN     NUMBER,
                         G_LETTER_NBR       IN     VARCHAR2,
                         V_USR_TYPE         IN     NUMBER,
                         P_CLASS_CD         IN     NUMBER,
                         P_JOB_ID           IN     NUMBER,
                         P_CURR_PORT_CD     IN     NUMBER,
                         SSO_APP_USER       IN     VARCHAR2,
                         P_GLOBAL_V_WS_ID   IN     VARCHAR2)
    IS
        v_mfst_dt DATE := hdate(P_MFST_DT);
        v_key     VARCHAR2(200) := manifest_key(P_PORT_CD, P_MFST_TYPE, P_MFST_NBR, v_mfst_dt);
        v_error   VARCHAR2(1000);
        v_cnt     NUMBER;
        v_lp_nbr  NUMBER;
        v_lp_dt   DATE;
        v_penalty_nbr  NUMBER;                              -- V_PENALTY_NBR / V_PENALTY_DATE of APPROVE_EXCESS_BLS
        v_penalty_date DATE;
        v_invalid_bls  VARCHAR2(10000);                     -- INVALID_BLS of ACCPT_TRNSFR_BLS

        PROCEDURE activity (p_type IN NUMBER) IS
        BEGIN
            add_activity(c_subject_header, p_type, v_key, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
        END activity;

        -- PU CHK_LOAD_PERMITS (transshipment export: permits with transshipped items)
        PROCEDURE check_load_permits IS
        BEGIN
            IF manifest_rows('LOAD_PERMITS', P_PORT_CD, P_MFST_TYPE, P_MFST_NBR, v_mfst_dt) = 0 THEN
                FORMS_APX.DISPLAY_ARABIC_ERROR(18, 322);
            END IF;
            BEGIN
                SELECT lp.permit_nbr, lp.permit_dt INTO v_lp_nbr, v_lp_dt FROM load_permits lp
                 WHERE lp.port_cd = EXEC_FUNS.P_PORT_CD AND lp.mfst_type = EXEC_FUNS.P_MFST_TYPE
                   AND lp.mfst_nbr = EXEC_FUNS.P_MFST_NBR AND lp.mfst_dt = v_mfst_dt
                   AND NOT EXISTS (SELECT tri.prcsd_item_seq FROM transhp_items tri
                                    WHERE tri.port_cd = lp.port_cd AND tri.permit_nbr = lp.permit_nbr
                                      AND tri.permit_dt = lp.permit_dt)
                   AND ROWNUM = 1;
                FORMS_APX.FORM_TRIGGER_FAILURE('يوجد تصريح تحميل برقم ' || v_lp_nbr || ' وتاريخ '
                    || TO_CHAR(v_lp_dt, 'MI-MM-RRRR') || 'على المانفيست ولا يوجد أصناف مسافنة عليه');
            EXCEPTION
                WHEN NO_DATA_FOUND THEN
                    NULL;
            END;
        END check_load_permits;

        -- PU CHECH_SUSP_SHIPS (suspended ship by IMO / names; customs job 8 / 39 of class 1 only get a warning)
        PROCEDURE check_suspended_ship IS
            v_std_name ships.vssl_std_name%TYPE;
            v_imo_cd   VARCHAR2(100);
        BEGIN
            SELECT shp.vssl_std_name, NVL(TO_CHAR(shp.imo_cd), '-1') INTO v_std_name, v_imo_cd FROM ships shp
             WHERE shp.port_cd = EXEC_FUNS.P_PORT_CD AND shp.ship_cd = EXEC_FUNS.P_SHIP_CD;
            SELECT COUNT(*) INTO v_cnt FROM susp_ships ss
             WHERE (   ss.imo_cd = v_imo_cd OR ss.vssl_std_name = v_std_name
                    OR ss.vssl_arabic_name = EXEC_FUNS.P_VSSL_ARBC_NAME2 OR ss.vssl_eng_name = EXEC_FUNS.P_SHP_VSSL_ENG_NAME
                    OR ss.old_std_name = v_std_name OR ss.old_arabic_name = EXEC_FUNS.P_VSSL_ARBC_NAME2
                    OR ss.old_eng_name = EXEC_FUNS.P_SHP_VSSL_ENG_NAME)
               AND ss.susp_status = 1;
            IF v_cnt > 0 THEN
                IF V_USR_TYPE = 2 AND P_CLASS_CD = 1 AND P_JOB_ID IN (8, 39) THEN
                    FORMS_APX.message(c_msg_susp_warning);
                ELSE
                    FORMS_APX.DISPLAY_ARABIC_ERROR(18, 998);
                END IF;
            END IF;
            -- the Forms test "IF USER <> 'APPDEV44'" (developer bypass) is not converted.
        END check_suspended_ship;

        -- PU APPROVE_EXCESS_BLS_AGNT / APPROVE_EXCESS_BLS (p_agent NULL = whole manifest): excess BLs (stage 4) accepted
        PROCEDURE approve_excess_bls (p_agent IN NUMBER) IS
        BEGIN
            enable_mafame(P_EDI_ACCOUNT_ID, P_EDI_STA_CD);
            UPDATE vssl_bls vb SET vb.bl_stg_cd = 5, vb.edi_sta_cd = DECODE(vb.edi_sta_cd, 11, 11, 1)
             WHERE vb.port_cd = EXEC_FUNS.P_PORT_CD AND vb.mfst_type = EXEC_FUNS.P_MFST_TYPE
               AND vb.mfst_nbr = EXEC_FUNS.P_MFST_NBR AND vb.mfst_dt = v_mfst_dt
               AND (p_agent IS NULL OR vb.shpg_agnt_nbr = p_agent)
               AND vb.bl_stg_cd = 4;
            sea_shpmt.disable_mafame;
        END approve_excess_bls;

        -- the penalty of one agent (SEA_SHPMT_SCREEN.ADD_SEA_BILL_PENALTY_AGNT)
        PROCEDURE agent_penalty (p_agent IN NUMBER) IS
        BEGIN
            add_sea_bill_penalty_agnt(P_PORT_CD, P_MFST_NBR, v_mfst_dt, P_MFST_TYPE, p_agent, v_penalty_nbr, v_penalty_date,
                                      P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
        END agent_penalty;

        -- INVALID_BLS of ACCPT_TRNSFR_BLS
        PROCEDURE add_invalid_bl (p_bl_seq IN NUMBER) IS
        BEGIN
            IF v_invalid_bls IS NULL THEN
                v_invalid_bls := c_msg_trnsfr_invalid || p_bl_seq;
            ELSE
                v_invalid_bls := v_invalid_bls || ',' || p_bl_seq;
            END IF;
        END add_invalid_bl;

        -- EXEC_FUNS ACCPT_TRNSFR_BLS: BLs of another customs office (DLVRY_PORT_CD) accepted one by one
        PROCEDURE accept_transferred_bls IS
            v_valid_bl BOOLEAN := TRUE;
            v_edi_err  VARCHAR2(100);
        BEGIN
            -- SUGGESTION: Forms sets VALID_BL := TRUE once, before the loop: after the first invalid BL the later BLs are
            -- neither accepted nor listed. Kept as in the form (preserve behaviour first); reset it per BL to accept them.
            FOR i IN (SELECT vb.port_cd, vb.mfst_type, vb.mfst_nbr, vb.mfst_dt, vb.bl_seq, vb.bl_cntnrs_qty
                        FROM vssl_bls vb
                       WHERE vb.port_cd = EXEC_FUNS.P_PORT_CD AND vb.mfst_type = EXEC_FUNS.P_MFST_TYPE
                         AND vb.mfst_nbr = EXEC_FUNS.P_MFST_NBR AND vb.mfst_dt = v_mfst_dt
                         AND vb.bl_sta_cd = 1 AND vb.bl_stg_cd <> 5 AND vb.dlvry_port_cd <> EXEC_FUNS.P_CURR_PORT_CD
                         AND NVL(vb.edi_sta_cd, 0) <> 4 AND NVL(vb.edi_sta_cd, 0) <> 11)
            LOOP
                IF NVL(i.bl_cntnrs_qty, 0) > 0 THEN
                    FOR j IN (SELECT DISTINCT vbi.cntnr_seq FROM vssl_bl_items vbi
                               WHERE vbi.port_cd = i.port_cd AND vbi.mfst_type = i.mfst_type AND vbi.mfst_nbr = i.mfst_nbr
                                 AND vbi.mfst_dt = i.mfst_dt AND vbi.bl_seq = i.bl_seq)
                    LOOP
                        IF j.cntnr_seq IS NOT NULL
                           AND sea_shpmt.chk_cntnr_contents(i.port_cd, i.mfst_nbr, i.mfst_dt, i.mfst_type, j.cntnr_seq,
                                                            v_error, v_edi_err, 1) = 0 THEN
                            add_invalid_bl(i.bl_seq);
                            v_valid_bl := FALSE;
                        END IF;
                    END LOOP;
                END IF;
                IF v_valid_bl THEN
                    enable_mafame(P_EDI_ACCOUNT_ID, P_EDI_STA_CD);
                    UPDATE vssl_bls vb SET vb.edi_sta_cd = 1
                     WHERE vb.port_cd = i.port_cd AND vb.mfst_type = i.mfst_type AND vb.mfst_nbr = i.mfst_nbr
                       AND vb.mfst_dt = i.mfst_dt AND vb.bl_seq = i.bl_seq;
                    sea_shpmt.disable_mafame;
                    IF sea_shpmt.accept_special_bl(i.port_cd, i.mfst_nbr, i.mfst_dt, i.mfst_type, i.bl_seq, v_error) > 0 THEN
                        add_activity(4, 4, manifest_key(i.port_cd, i.mfst_type, i.mfst_nbr, i.mfst_dt) || '!' || i.bl_seq,
                                     P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
                    ELSE
                        add_invalid_bl(i.bl_seq);
                        v_valid_bl := FALSE;
                    END IF;
                END IF;
                -- Forms: COMMIT after every accepted BL; the page commits once at the end (an error rolls all back)
            END LOOP;
            -- Forms shows the invalid list as an ERROR alert after committing the valid BLs; an APEX error would roll
            -- them back, so it is the page message here.
            FORMS_APX.message(NVL(v_invalid_bls, c_msg_trnsfr_accepted));
        END accept_transferred_bls;
    BEGIN
        IF FUNCTION_CODE = 'CD5_TRNFR2AGNT' THEN
            check_not_edi_accepted(P_EDI_STA_CD);
            IF manifest_rows('MFST_FRAMES', P_PORT_CD, P_MFST_TYPE, P_MFST_NBR, v_mfst_dt) > 0 OR P_MFST_TYPE = 5 THEN
                check_contractors(P_PORT_CD, P_MFST_TYPE, P_MFST_NBR, v_mfst_dt);
                activity(2);
                change_stage(P_PORT_CD, P_MFST_NBR, v_mfst_dt, P_MFST_TYPE, 2);
            ELSE
                FORMS_APX.DISPLAY_ARABIC_ERROR(18, 55);
            END IF;
        ELSIF FUNCTION_CODE = 'CD10_TRNFR2REVIEW' THEN
            check_not_edi_accepted(P_EDI_STA_CD);
            IF sea_shpmt.review_mfst_data(P_PORT_CD, P_MFST_NBR, v_mfst_dt, P_MFST_TYPE, v_error) = 1
               OR P_MFST_TYPE = 5 THEN
                check_contractors(P_PORT_CD, P_MFST_TYPE, P_MFST_NBR, v_mfst_dt);
                IF P_MFST_TYPE = 5 THEN
                    check_load_permits;
                    UPDATE load_permits lp SET lp.pymt_sta_cd = 1
                     WHERE lp.port_cd = EXEC_FUNS.P_PORT_CD AND lp.mfst_type = EXEC_FUNS.P_MFST_TYPE
                       AND lp.mfst_nbr = EXEC_FUNS.P_MFST_NBR AND lp.mfst_dt = v_mfst_dt AND lp.pymt_sta_cd = 0;
                END IF;
                activity(4);
                change_stage(P_PORT_CD, P_MFST_NBR, v_mfst_dt, P_MFST_TYPE, 4);
            ELSE
                FORMS_APX.DISPLAY_ARABIC_ERROR(18, 60);     -- + CALL_MFST_ERRS_LOV (phase 2: DSP_MFST_ERRS)
            END IF;
        ELSIF FUNCTION_CODE = 'CD15_BACK2AGNT' THEN
            check_not_edi_accepted(P_EDI_STA_CD);
            activity(3);
            change_stage(P_PORT_CD, P_MFST_NBR, v_mfst_dt, P_MFST_TYPE, 3);
        ELSIF FUNCTION_CODE = 'CD25_CRCT_UNLD_DT' THEN
            check_not_edi_accepted(P_EDI_STA_CD);
            IF P_DPTR_DT IS NULL THEN                       -- PU UPDT_UNLD_DT (nothing when DPTR_DT is set)
                P_CHANGE_ACTIVITY := 'UNLD';
            END IF;
        ELSIF FUNCTION_CODE = 'UPDT_DPTR_DT' THEN
            check_not_edi_accepted(P_EDI_STA_CD);
            IF P_UNLD_DT IS NOT NULL THEN                   -- PU UPDT_DPTR_DT
                FORMS_APX.DISPLAY_ARABIC_ERROR(18, 323);
            END IF;
            P_CHANGE_ACTIVITY := 'DPTR';
        ELSIF FUNCTION_CODE = 'CD50_ACPT_MFST' THEN
            check_not_edi_accepted(P_EDI_STA_CD);
            IF sea_shpmt.review_mfst_data(P_PORT_CD, P_MFST_NBR, v_mfst_dt, P_MFST_TYPE, v_error) = 1
               OR P_MFST_TYPE = 5 THEN
                check_contractors(P_PORT_CD, P_MFST_TYPE, P_MFST_NBR, v_mfst_dt);
                IF P_MFST_TYPE = 5 THEN
                    BEGIN
                        SELECT lp.permit_nbr, lp.permit_dt INTO v_lp_nbr, v_lp_dt FROM load_permits lp
                         WHERE lp.port_cd = EXEC_FUNS.P_PORT_CD AND lp.mfst_type = EXEC_FUNS.P_MFST_TYPE
                           AND lp.mfst_nbr = EXEC_FUNS.P_MFST_NBR AND lp.mfst_dt = v_mfst_dt
                           AND lp.shpg_agnt_nbr = EXEC_FUNS.P_SHPG_AGNT_NBR
                           AND ((lp.pymt_sta_cd NOT IN (3, 4)
                                 AND EXISTS (SELECT 1 FROM bl_strg_fees bs
                                              WHERE bs.port_cd = lp.port_cd AND bs.permit_nbr = lp.permit_nbr
                                                AND bs.permit_dt = lp.permit_dt AND NVL(bs.strg_fees, 0) > 0))
                                OR lp.pymt_sta_cd = 1)
                           AND ROWNUM = 1;
                        -- Forms shows this text, then 18-327
                        FORMS_APX.FORM_TRIGGER_FAILURE('يوجد تصريح تحميل برقم  ' || v_lp_nbr || ' وتاريخ '
                            || TO_CHAR(v_lp_dt, 'MI-MM-RRRR') || 'على المانفيست وغير مسدد'
                            || CHR(10) || FORMS_APX.ARABIC_MESSAGE(18, 327));
                    EXCEPTION
                        WHEN NO_DATA_FOUND THEN
                            NULL;
                    END;
                END IF;
                check_suspended_ship;
                activity(5);
                change_stage(P_PORT_CD, P_MFST_NBR, v_mfst_dt, P_MFST_TYPE, 5);
                DELETE FROM bl_owners bo                      -- PU DEL_UNUSED_OWNRS
                 WHERE bo.port_cd = EXEC_FUNS.P_PORT_CD AND bo.mfst_type = EXEC_FUNS.P_MFST_TYPE
                   AND bo.mfst_nbr = EXEC_FUNS.P_MFST_NBR AND bo.mfst_dt = v_mfst_dt
                   AND NOT EXISTS (SELECT vb.owner_nbr FROM vssl_bls vb
                                    WHERE vb.port_cd = EXEC_FUNS.P_PORT_CD AND vb.mfst_type = EXEC_FUNS.P_MFST_TYPE
                                      AND vb.mfst_nbr = EXEC_FUNS.P_MFST_NBR AND vb.mfst_dt = v_mfst_dt
                                      AND vb.owner_nbr = bo.owner_nbr);
                SELECT COUNT(*) INTO v_cnt FROM dual
                 WHERE EXISTS (SELECT 1 FROM vssl_bls vb
                                WHERE vb.port_cd = EXEC_FUNS.P_PORT_CD AND vb.mfst_type = EXEC_FUNS.P_MFST_TYPE
                                  AND vb.mfst_nbr = EXEC_FUNS.P_MFST_NBR AND vb.mfst_dt = v_mfst_dt
                                  AND vb.bl_sta_cd = 33);
                IF v_cnt > 0 THEN
                    FORMS_APX.DISPLAY_ARABIC_INFO(18, 328);
                END IF;
            ELSE
                FORMS_APX.DISPLAY_ARABIC_ERROR(18, 65);     -- + CALL_MFST_ERRS_LOV (phase 2)
            END IF;
        ELSIF FUNCTION_CODE IN ('SUP_CHNG_SHIP_CD', 'SUP_CHNG_VYG_NBR', 'SUP_CHNG_ARRVL_DT', 'CHNG_ALL_MFST_DATA') THEN
            check_not_edi_accepted(P_EDI_STA_CD);           -- CHNG_ALL_MFST_DATA: confirm 18-372 on the page
            P_CHOSEN_FUN := FUNCTION_CODE;
        ELSIF FUNCTION_CODE IN ('SUP_CHNG_UNLD_DT', 'SUP_CHNG_DPTR_DT') THEN
            check_not_edi_accepted(P_EDI_STA_CD);
            IF G_LETTER_NBR IS NOT NULL THEN                -- SUPPORT_ENTRY (page 9001) returned a letter
                P_CHOSEN_FUN := FUNCTION_CODE;
            END IF;
        ELSIF FUNCTION_CODE = 'SUP_RETURN_TO_MNFST' THEN
            IF P_EDI_ACCOUNT_ID IS NOT NULL THEN
                FORMS_APX.DISPLAY_ARABIC_ERROR(18, 369);
            END IF;
            IF G_LETTER_NBR IS NOT NULL THEN
                enable_mafame(P_EDI_ACCOUNT_ID, P_EDI_STA_CD);
                UPDATE vssl_mfsts vm SET vm.mfst_stg_cd = 4
                 WHERE vm.port_cd = EXEC_FUNS.P_PORT_CD AND vm.mfst_type = EXEC_FUNS.P_MFST_TYPE
                   AND vm.mfst_nbr = EXEC_FUNS.P_MFST_NBR AND vm.mfst_dt = v_mfst_dt;
                sea_shpmt.disable_mafame;
                activity(13);
            END IF;
        ELSIF FUNCTION_CODE = 'UPDT_MFST_HDR' THEN
            check_not_edi_accepted(P_EDI_STA_CD);           -- confirm 18-372 on the page
            enable_mafame(P_EDI_ACCOUNT_ID, P_EDI_STA_CD);
            UPDATE vssl_mfsts vm SET vm.mfst_stg_cd = 6
             WHERE vm.port_cd = EXEC_FUNS.P_PORT_CD AND vm.mfst_type = EXEC_FUNS.P_MFST_TYPE
               AND vm.mfst_nbr = EXEC_FUNS.P_MFST_NBR AND vm.mfst_dt = v_mfst_dt;
            sea_shpmt.disable_mafame;
            activity(14);
        -- ------------------------------------------------------------- phase 2 (version 002)
        ELSIF FUNCTION_CODE = 'ACCPT_EXCESS_BLS' THEN
            -- Forms: only in block MFST_FRAMES (agent of the current record); confirmation on the page
            IF P_FRAME_AGNT_NBR IS NULL THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_select_agent);
            END IF;
            enable_mafame(P_EDI_ACCOUNT_ID, P_EDI_STA_CD);      -- PU ACCPT_EXCESS_BLS_AGNT
            UPDATE vssl_bls vb SET vb.bl_stg_cd = 5, vb.edi_sta_cd = DECODE(vb.edi_sta_cd, 11, 11, 1), vb.pnlty_sta = 0
             WHERE vb.port_cd = EXEC_FUNS.P_PORT_CD AND vb.mfst_type = EXEC_FUNS.P_MFST_TYPE
               AND vb.mfst_nbr = EXEC_FUNS.P_MFST_NBR AND vb.mfst_dt = v_mfst_dt
               AND vb.shpg_agnt_nbr = EXEC_FUNS.P_FRAME_AGNT_NBR AND vb.pnlty_sta = 1;
            UPDATE mfst_frames mf SET mf.agnt_tot_bls = mf.agnt_tot_bls + mf.excess_bls, mf.excess_bls = 0
             WHERE mf.port_cd = EXEC_FUNS.P_PORT_CD AND mf.mfst_type = EXEC_FUNS.P_MFST_TYPE
               AND mf.mfst_nbr = EXEC_FUNS.P_MFST_NBR AND mf.mfst_dt = v_mfst_dt
               AND mf.shpg_agnt_nbr = EXEC_FUNS.P_FRAME_AGNT_NBR;
            sea_shpmt.disable_mafame;
            add_activity(c_subject_frame, 8, v_key || '!' || P_FRAME_AGNT_NBR, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
            FORMS_APX.message(c_msg_bls_normal);
        ELSIF FUNCTION_CODE = 'APPROVE_EXCESS_BLS' THEN
            -- BL_STG_CD = 4; SC_PORT_SETTING EXC_BLS_AUTO_PENALTY (object 18) = Y adds the penalties first.
            -- Forms: agent of the current MFST_FRAMES record when the cursor is in that block, else the whole manifest
            -- (APEX: the agent row selected in the contents grid). Confirmation on the page.
            IF P_FRAME_AGNT_NBR IS NOT NULL THEN
                IF NVL(port_setting('EXC_BLS_AUTO_PENALTY', 18), 'N') = 'Y' THEN
                    agent_penalty(P_FRAME_AGNT_NBR);
                END IF;
                approve_excess_bls(P_FRAME_AGNT_NBR);
                add_activity(c_subject_frame, 7, v_key || '!' || P_FRAME_AGNT_NBR, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
            ELSE
                IF NVL(port_setting('EXC_BLS_AUTO_PENALTY', 18), 'N') = 'Y' THEN
                    -- SEA_SHPMT_SCREEN.ADD_SEA_BILL_PENALTY: every frame agent with excess BLs
                    FOR i IN (SELECT mf.shpg_agnt_nbr FROM mfst_frames mf
                               WHERE mf.port_cd = EXEC_FUNS.P_PORT_CD AND mf.mfst_type = EXEC_FUNS.P_MFST_TYPE
                                 AND mf.mfst_nbr = EXEC_FUNS.P_MFST_NBR AND mf.mfst_dt = v_mfst_dt
                                 AND EXISTS (SELECT 1 FROM vssl_bls vb
                                              WHERE vb.port_cd = mf.port_cd AND vb.mfst_type = mf.mfst_type
                                                AND vb.mfst_nbr = mf.mfst_nbr AND vb.mfst_dt = mf.mfst_dt
                                                AND vb.shpg_agnt_nbr = mf.shpg_agnt_nbr AND vb.bl_stg_cd = 4))
                    LOOP
                        agent_penalty(i.shpg_agnt_nbr);
                    END LOOP;
                END IF;
                approve_excess_bls(NULL);
                activity(19);
            END IF;
            -- DISP_PENALTY_MSG_DTLS (flash alert, last penalty) + 'تم قبول البوالص' as one page message
            FORMS_APX.message(penalty_message(P_PORT_CD, P_MFST_NBR, v_mfst_dt, P_MFST_TYPE, v_penalty_nbr, v_penalty_date)
                              || CHR(10) || c_msg_bls_accepted);
        ELSIF FUNCTION_CODE = 'ACCPT_TRNSFR_BLS' THEN
            accept_transferred_bls;                         -- confirmation on the page
        ELSE
            -- the display lists, module calls and reports run through CALL_FUNCTION (no submit); RESUB_EDI_MFST has no
            -- code in the form (commented out) and is never enabled by ADJ_FUNS.
            RAISE_APPLICATION_ERROR(-20001, 'SPSS2110.EXEC_FUNS: function ' || FUNCTION_CODE || ' is not converted');
        END IF;
    END EXEC_FUNS;

    PROCEDURE CALL_FUNCTION (FUNCTION_CODE    IN     VARCHAR2,
                             P_PORT_CD        IN     NUMBER,
                             P_MFST_TYPE      IN     NUMBER,
                             P_MFST_NBR       IN     NUMBER,
                             P_MFST_DT        IN     VARCHAR2,
                             P_MFST_STG_CD    IN     NUMBER,
                             P_FRAME_AGNT_NBR IN     NUMBER,
                             P_MODULE_ID      IN     NUMBER,
                             P_CURR_PORT_CD   IN     NUMBER,
                             APP_ID           IN     NUMBER,
                             P_CALL_URL          OUT VARCHAR2,
                             P_CALL_TARGET       OUT VARCHAR2)
    IS
        v_mfst_dt   DATE := hdate(P_MFST_DT);
        v_error     VARCHAR2(1000);
        v_cnt       NUMBER;
        v_sysobj_id sc_system_objects.sysobj_id%TYPE;
        v_file      VARCHAR2(200);
        v_mod_name  sc_system_objects.sys_aname%TYPE;
        v_seq_no    sc_system_objects.seq_no%TYPE;
        v_page      NUMBER;

        -- the LOV form of CALL_CNTNRS_LOV / CALL_BLS_LOV / CALL_MFST_ERRS_LOV / CALL_LOAD_PERMITS_LOV (Add_Parameter
        -- P_PORT_CD, P_MFST_TYPE, P_MFST_NBR, P_MFST_DT; P_SHPG_AGNT_NBR when the cursor is on an MFST_FRAMES agent)
        PROCEDURE open_list (p_page IN NUMBER, p_with_agent IN BOOLEAN) IS
        BEGIN
            P_CALL_URL := page_url(CALL_FUNCTION.APP_ID, p_page,
                                   apex_t_varchar2('P_PORT_CD', 'P_MFST_TYPE', 'P_MFST_NBR', 'P_MFST_DT', 'P_SHPG_AGNT_NBR'),
                                   apex_t_varchar2(TO_CHAR(P_PORT_CD), TO_CHAR(P_MFST_TYPE), TO_CHAR(P_MFST_NBR), P_MFST_DT,
                                                   CASE WHEN p_with_agent THEN TO_CHAR(P_FRAME_AGNT_NBR) END));
            P_CALL_TARGET := 'REDIRECT';
        END open_list;

        -- TMPLT EXECUTE_FUNCTION: the module of the function (SC_SYSTEM_OBJECTS.FUN_MODULE = TMPLT.FUN_ITEMS.MID)
        PROCEDURE called_module IS
        BEGIN
            SELECT t.sysobj_id, UPPER(REGEXP_REPLACE(TRIM(t.sys_os_file_name), '\..*$', '')), t.sys_aname, t.seq_no
              INTO v_sysobj_id, v_file, v_mod_name, v_seq_no
              FROM sc_system_objects f, sc_system_objects t
             WHERE UPPER(TRIM(f.sys_os_file_name)) = UPPER(CALL_FUNCTION.FUNCTION_CODE)
               AND f.mainsysobj_id = CALL_FUNCTION.P_MODULE_ID
               AND f.sys_status = 1
               AND t.sysobj_id = f.fun_module
               AND t.sys_type IN (5, 6)
               AND t.sys_status = 1
               AND ROWNUM = 1;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_module_unknown);
        END called_module;

        -- CALL_FORM(<module>) with the parameters of OPEN_MFST_DTLS_FRM / OPEN_STATUS_FRM / OPEN_PERMITS_FRM
        -- (P_MFST_PORT_CD, P_MFST_NBR, P_MFST_DT, P_MFST_TYPE, P_MFST_STAT) and P_MODULE_ID; the page of the module has
        -- the module name (f345 Page Functions rule) and its items P<page>_P_<parameter> (CLAUDE.md 4a).
        PROCEDURE open_module IS
        BEGIN
            called_module;
            SELECT MIN(ap.page_id) INTO v_page FROM apex_application_pages ap
             WHERE ap.application_id = CALL_FUNCTION.APP_ID AND ap.page_name = v_file;
            IF v_page IS NULL THEN
                FORMS_APX.FORM_TRIGGER_FAILURE('الشاشة «' || v_mod_name || '»' || c_msg_not_converted);
            END IF;
            IF v_file = 'SPSS2120' AND P_MFST_STG_CD <= 1 THEN
                -- SPSS2120 WHEN-NEW-FORM-INSTANCE: P_MFST_STAT <= 1 -> 18-810 and EXIT_FORM (back to this form). Shown here,
                -- so page 2120 is not opened with application items it would refuse (an error there keeps them set)
                FORMS_APX.DISPLAY_ARABIC_ERROR(18, 810);
            END IF;
            IF v_file = 'SPSS2120' THEN
                -- OPEN_MFST_DTLS_FRM -> SPSS2120: the f345 SCREEN ENTRY RESET clears the page items of the URL, so page 2120
                -- reads its caller parameters from the application items P_MFST_* (process PARAMETERS ENTRY, used once).
                -- Only for SPSS2120: an application item set for another module would open a stale manifest in 2120 later.
                APEX_UTIL.SET_SESSION_STATE('P_MFST_PORT_CD', TO_CHAR(P_PORT_CD));
                APEX_UTIL.SET_SESSION_STATE('P_MFST_NBR', TO_CHAR(P_MFST_NBR));
                APEX_UTIL.SET_SESSION_STATE('P_MFST_DT', P_MFST_DT);                -- Hijri text (FORMS_APX format)
                APEX_UTIL.SET_SESSION_STATE('P_MFST_STAT', TO_CHAR(P_MFST_STG_CD));
            END IF;
            P_CALL_URL := page_url(CALL_FUNCTION.APP_ID, v_page,
                                   apex_t_varchar2('MODULE_ID', 'P_MFST_PORT_CD', 'P_MFST_NBR', 'P_MFST_DT', 'P_MFST_TYPE',
                                                   'P_MFST_STAT'),
                                   apex_t_varchar2(TO_CHAR(v_sysobj_id), TO_CHAR(P_PORT_CD), TO_CHAR(P_MFST_NBR), P_MFST_DT,
                                                   TO_CHAR(P_MFST_TYPE), TO_CHAR(P_MFST_STG_CD)));
            P_CALL_TARGET := 'REDIRECT';
        END open_module;

        -- REP.Run_Product of the report module: ARD report <REPORT>_ARD (P_PORT_CD, P_MFST_TYPE, P_MFST_NBR,
        -- P_MFST_DT 'YYYY-MM-MI', P_CURR_PORT_CD, P_MODULE_NAME, P_REPORT_NO = :GLOBAL.SYSTEM_OBJ || '-' || SEQ_NO)
        PROCEDURE print_report IS
        BEGIN
            called_module;
            P_CALL_URL := ard_link(v_file,
                                   apex_t_varchar2(TO_CHAR(P_PORT_CD), TO_CHAR(P_MFST_TYPE), TO_CHAR(P_MFST_NBR),
                                                   TO_CHAR(v_mfst_dt, 'YYYY-MM-MI'), TO_CHAR(P_CURR_PORT_CD), v_mod_name,
                                                   NVL(FORMS_APX.GET_GLOBAL('SYSTEM_OBJ'), '0') || '-' || v_seq_no));
            P_CALL_TARGET := '_blank';
        END print_report;
    BEGIN
        IF FUNCTION_CODE = 'CD40_DSP_MFST_CNTNRS' THEN          -- CALL_CNTNRS_LOV
            open_list(c_page_cntnrs, TRUE);
        ELSIF FUNCTION_CODE = 'CD45_DSP_MFST_BLS' THEN          -- CALL_BLS_LOV
            open_list(c_page_bls, TRUE);
        ELSIF FUNCTION_CODE = 'DSP_MFST_ERRS' THEN
            IF sea_shpmt.review_mfst_data(P_PORT_CD, P_MFST_NBR, v_mfst_dt, P_MFST_TYPE, v_error) = 0 THEN
                open_list(c_page_errors, FALSE);                -- CALL_MFST_ERRS_LOV
            ELSE
                FORMS_APX.DISPLAY_ARABIC_ERROR(18, 333);        -- Forms: INFORMATION (FOS shows it as a message box)
            END IF;
        ELSIF FUNCTION_CODE = 'DISP_LPS' THEN
            IF manifest_rows('LOAD_PERMITS', P_PORT_CD, P_MFST_TYPE, P_MFST_NBR, v_mfst_dt) > 0 THEN
                open_list(c_page_permits, FALSE);               -- CALL_LOAD_PERMITS_LOV
            ELSE
                FORMS_APX.DISPLAY_ARABIC_ERROR(18, 322);        -- Forms: INFORMATION
            END IF;
        ELSIF FUNCTION_CODE = 'CD20_OPEN_DTLS_FRM' THEN
            SELECT NVL(SUM(mf.agnt_tot_cntnrs), 0) INTO v_cnt FROM mfst_frames mf
             WHERE mf.port_cd = CALL_FUNCTION.P_PORT_CD AND mf.mfst_type = CALL_FUNCTION.P_MFST_TYPE
               AND mf.mfst_nbr = CALL_FUNCTION.P_MFST_NBR AND mf.mfst_dt = v_mfst_dt;
            IF v_cnt > 0 OR P_MFST_TYPE <> 5 THEN
                open_module;                                    -- OPEN_MFST_DTLS_FRM (SPSS2120); MOD_CALL_BACK = reload
            ELSE
                FORMS_APX.DISPLAY_ARABIC_ERROR(18, 326);
            END IF;
        ELSIF FUNCTION_CODE IN ('CD35_OPEN_PRMTS_FRM', 'DSP_MFST_STAT', 'DSP_BLS_DTLS') THEN
            open_module;                                        -- OPEN_PERMITS_FRM / OPEN_STATUS_FRM
        ELSIF FUNCTION_CODE IN ('PRINT_MNFST_DTLS', 'PRINT_TRAVEL_PERMIT', 'PRINT_UNLOAD_PERMIT') THEN
            print_report;
        ELSE
            RAISE_APPLICATION_ERROR(-20001, 'SPSS2110.CALL_FUNCTION: function ' || FUNCTION_CODE || ' is not a call');
        END IF;
    END CALL_FUNCTION;

    -- =========================================================================
    -- PACKAGE VERSION   (SELECT SPSS2110.PKG_VERSION FROM dual;)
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
    -- APEX-DA: SHIP_CD / TRNFR_SRCE_PORT_CD / DPTR_DT labels for a transferred manifest (P_TRNFRD_MFST): label
    --          substitutions computed Before Header (WHEN-NEW-FORM-INSTANCE SET_ITEM_PROPERTY PROMPT_TEXT).
    -- APEX-DA: tab pages CG$TAB_PAGE_2 (oil), CG$TAB_PAGE_3 (EDI), CG$M_TAB_1_PAGE_2 (passengers, import only):
    --          server-side conditions on the regions.
    -- APEX-DA: GO_ITEM / NEXT_NAVIGATION_ITEM / KEY-NEXT-ITEM: dropped (browser tab order).
END SPSS2110;
/
SHOW ERRORS
