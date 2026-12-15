-- =============================================================================
-- Package body: SPSS6100   (matches spss6100_spec.sql - f345 standard)
-- Source form : SPSS6100.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 002
-- Author      : Claude Code     Created: 2026-12-08
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK (the page commits),
--        parameters named after their binds without I_ / IO_ / O_; page items P<page>_X -> P_X;
--        inside SQL every parameter is qualified with its member name; identifiers <= 30 bytes; no BOOLEAN in SQL.
-- Layout: CONSTANTS -> PRIVATE HELPERS -> f345 HELPERS -> BLOCK VSSL_MFSTS -> BLOCK VSSL_BLS
--         -> BLOCKS SEA_BL_ACTNS / SEA_BL_ACTN_RPTS -> FUNCTIONS -> VERSION -> UI LOGIC (comments only).
-- Status: NOT COMPILED.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS6100
AS
    -- ACTIVITY.ADD_ACTIVITY(18, <subject>, <type>, <key>): subject 4 = BL, 6 = BL report
    c_activity_object  CONSTANT NUMBER := 18;
    c_subject_bl       CONSTANT NUMBER := 4;
    c_subject_report   CONSTANT NUMBER := 6;
    c_key_date_format  CONSTANT VARCHAR2(30) := 'YYYY/MM/DD HH24:MI:SS';   -- FORM.PRE-FORM NLS_DATE_FORMAT
    c_inward           CONSTANT NUMBER := 1;          -- VSSL_MFSTS.MFST_TYPE of this form
    c_collection       CONSTANT VARCHAR2(30) := 'SPSS6100_SELECTED_BLS';   -- the ticked BLs (INCLUDE_FLAG)
    c_page_bl_cntnrs   CONSTANT NUMBER := 9007;       -- LOV_BL_CNTNRS (SPSS2120 export)
    c_page_bl_items    CONSTANT NUMBER := 9009;       -- LOV_VSSL_BL_ITEMS (SPSS2130 export)
    c_page_bl_dlvry    CONSTANT NUMBER := 9010;       -- LOV_BL_DLVRY (SPSS2130 export)

    -- Forms texts (verbatim)
    c_msg_card          CONSTANT VARCHAR2(200) := ' رقـم البطاقة غير مسجل فى حركة السيارات';
    c_msg_hawkma        CONSTANT VARCHAR2(200) := 'لا يمكن إتمام الخدمة ' || 'البوليصة تحت الإجراء الجمركي';
    c_msg_days_1        CONSTANT VARCHAR2(200) := ' لا يمكن تحويل البوليصة من مفتحة إلى متروكة قبل مرور';
    c_msg_days_2        CONSTANT VARCHAR2(200) := 'يوما على انتهاء تفريغها ';
    c_msg_not_transit   CONSTANT VARCHAR2(200) := ' ليست ترانزيت';
    c_msg_not_cattle    CONSTANT VARCHAR2(200) := 'ليست مواشي';
    c_msg_only_open     CONSTANT VARCHAR2(200) := 'لا يمكن تنفيذ هذا الاجراء إلا للبوالص المفتحة';
    c_msg_not_approved  CONSTANT VARCHAR2(200) := ' هذه البوالص لم يتم اعتمادها من رئيس قسم المانفيست';
    c_msg_unknown_fun   CONSTANT VARCHAR2(200) := 'خطأ داخلي في أكواد الوظائف - إتصل بالمساندة الفنية';
    -- APEX-only texts (Forms: a disabled function, a silent FORM_TRIGGER_FAILURE) - review at UAT
    c_msg_no_record     CONSTANT VARCHAR2(200) := 'لا يوجد مانفيست مفتوح، اختر المانفيست أولاً';
    c_msg_fun_disabled  CONSTANT VARCHAR2(200) := 'هذه الوظيفة غير متاحة في الحالة الحالية';
    c_msg_choose_bl     CONSTANT VARCHAR2(200) := 'اختر البوليصة من قائمة البوالص أولاً';
    c_msg_no_container  CONSTANT VARCHAR2(200) := 'لا توجد حاويات لأصناف هذه البوليصة';
    c_msg_not_converted CONSTANT VARCHAR2(200) := 'قائمة إجراءات البوليصة معروضة في جدول الإجراءات بأسفل الصفحة';
    c_msg_skipped       CONSTANT VARCHAR2(200) := ' - بوالص لم يتم تنفيذ الإجراء عليها: ';

    TYPE t_bl_list IS TABLE OF vssl_bls%ROWTYPE INDEX BY PLS_INTEGER;

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================

    -- ACTIVITY.ADD_ACTIVITY of CIC_LIB.pld -> ACTIVITY_DB with the f345 items (as SPSS4300)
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

    -- the open manifest (P0_PAGE_PK); NULL row when none
    FUNCTION manifest_row (p_page_pk IN VARCHAR2) RETURN vssl_mfsts%ROWTYPE
    IS
        v_row vssl_mfsts%ROWTYPE;
    BEGIN
        IF p_page_pk IS NOT NULL THEN
            SELECT vm.* INTO v_row FROM vssl_mfsts vm WHERE vm.ROWID = CHARTOROWID(FORMS_APX.ROWID_FROM_URL(p_page_pk));
        END IF;
        RETURN v_row;
    EXCEPTION
        WHEN NO_DATA_FOUND OR VALUE_ERROR OR SYS_INVALID_ROWID THEN
            RETURN v_row;
    END manifest_row;

    FUNCTION open_manifest (p_page_pk IN VARCHAR2) RETURN vssl_mfsts%ROWTYPE
    IS
        v_row vssl_mfsts%ROWTYPE := manifest_row(p_page_pk);
    BEGIN
        IF v_row.mfst_nbr IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_record);
        END IF;
        RETURN v_row;
    END open_manifest;

    -- a BL of the open manifest (grid row ROWID); NULL row when none
    FUNCTION bl_row (p_mfst IN vssl_mfsts%ROWTYPE, p_row_id IN VARCHAR2) RETURN vssl_bls%ROWTYPE
    IS
        v_row vssl_bls%ROWTYPE;
    BEGIN
        IF p_row_id IS NOT NULL THEN
            SELECT vb.* INTO v_row FROM vssl_bls vb
             WHERE vb.ROWID = CHARTOROWID(p_row_id)
               AND vb.port_cd = p_mfst.port_cd AND vb.mfst_type = p_mfst.mfst_type
               AND vb.mfst_nbr = p_mfst.mfst_nbr AND vb.mfst_dt = p_mfst.mfst_dt;
        END IF;
        RETURN v_row;
    EXCEPTION
        WHEN NO_DATA_FOUND OR VALUE_ERROR OR SYS_INVALID_ROWID THEN
            RETURN v_row;
    END bl_row;

    FUNCTION bl_key (p_bl IN vssl_bls%ROWTYPE) RETURN VARCHAR2
    IS
    BEGIN
        RETURN p_bl.port_cd || '!' || p_bl.mfst_type || '!' || p_bl.mfst_nbr || '!'
               || TO_CHAR(p_bl.mfst_dt, c_key_date_format) || '!' || p_bl.bl_seq;
    END bl_key;

    FUNCTION in_list (p_list IN VARCHAR2, p_code IN VARCHAR2) RETURN BOOLEAN
    IS
    BEGIN
        RETURN INSTR(',' || p_list || ',', ',' || p_code || ',') > 0;
    END in_list;

    -- PU SET_REQ_BLS_QRY: the BL status of the domain (NULL = every BL); the grid SQL repeats the same rule
    FUNCTION domain_matches (p_domain IN NUMBER, p_bl IN vssl_bls%ROWTYPE) RETURN BOOLEAN
    IS
    BEGIN
        IF p_domain = 9 OR p_domain IS NULL THEN
            RETURN TRUE;
        END IF;
        IF NVL(p_bl.edi_sta_cd, 1) = 4 THEN
            RETURN FALSE;
        END IF;
        RETURN CASE p_domain WHEN 1 THEN p_bl.bl_sta_cd IN (0, 1, 4) WHEN 2 THEN p_bl.bl_sta_cd = 4
                             WHEN 3 THEN p_bl.bl_sta_cd = 2 WHEN 4 THEN p_bl.bl_sta_cd = 3
                             WHEN 5 THEN p_bl.bl_sta_cd = 9 WHEN 6 THEN p_bl.bl_sta_cd = 5
                             WHEN 10 THEN p_bl.bl_sta_cd = 36 WHEN 11 THEN p_bl.bl_sta_cd = 37 ELSE FALSE END;
    END domain_matches;

    -- the BLs ticked on the page (collection, Forms INCLUDE_FLAG > 0) that are still BLs of the manifest / domain
    FUNCTION selected_bls (p_mfst IN vssl_mfsts%ROWTYPE, p_domain IN NUMBER) RETURN t_bl_list
    IS
        v_list t_bl_list;
        v_bl   vssl_bls%ROWTYPE;
    BEGIN
        IF NOT APEX_COLLECTION.COLLECTION_EXISTS(c_collection) THEN
            RETURN v_list;
        END IF;
        FOR r IN (SELECT ac.c001 FROM apex_collections ac WHERE ac.collection_name = c_collection ORDER BY ac.n001) LOOP
            v_bl := bl_row(p_mfst, r.c001);
            IF v_bl.bl_seq IS NOT NULL AND domain_matches(p_domain, v_bl) THEN
                v_list(v_list.COUNT + 1) := v_bl;
            END IF;
        END LOOP;
        RETURN v_list;
    END selected_bls;

    PROCEDURE clear_selection
    IS
    BEGIN
        IF APEX_COLLECTION.COLLECTION_EXISTS(c_collection) THEN
            APEX_COLLECTION.DELETE_COLLECTION(c_collection);
        END IF;
    END clear_selection;

    -- PU SAVE_ALL_SELECTED_BLS: the new BL status of an action
    FUNCTION new_bl_status (p_actn_cd IN NUMBER) RETURN NUMBER
    IS
    BEGIN
        RETURN CASE WHEN p_actn_cd = 1 THEN 2 WHEN p_actn_cd = 2 THEN 1 WHEN p_actn_cd IN (4, 5, 6) THEN 3
                    WHEN p_actn_cd = 7 THEN 9 WHEN p_actn_cd = 8 THEN 5 WHEN p_actn_cd = 9 THEN 2
                    WHEN p_actn_cd = 12 THEN 3 WHEN p_actn_cd = 13 THEN 36 WHEN p_actn_cd = 14 THEN 37 END;
    END new_bl_status;

    -- PU SAVE_ALL_SELECTED_BLS: the activity type of an action
    FUNCTION action_activity (p_actn_cd IN NUMBER) RETURN NUMBER
    IS
    BEGIN
        RETURN CASE p_actn_cd WHEN 1 THEN 21 WHEN 2 THEN 22 WHEN 3 THEN 23 WHEN 4 THEN 24 WHEN 5 THEN 25
                              WHEN 6 THEN 26 WHEN 7 THEN 27 WHEN 9 THEN 29 WHEN 12 THEN 30 WHEN 13 THEN 61
                              WHEN 14 THEN 61 END;
    END action_activity;

    -- PU GET_SELECTED_BLS: the checks of one ticked BL (NULL = valid, else the Forms alert text)
    FUNCTION bl_refusal (p_bl IN vssl_bls%ROWTYPE, p_actn_cd IN NUMBER, p_new_status IN NUMBER) RETURN VARCHAR2
    IS
        v_days NUMBER;
    BEGIN
        IF p_new_status = 2 AND p_bl.bl_sta_cd IN (0, 1, 4) THEN
            SELECT TO_NUMBER(sps.var_value) INTO v_days FROM sc_port_setting sps
             WHERE sps.var_name = 'DAYS_BEFORE_BL_LEFT' AND ROWNUM = 1;   -- :GLOBAL.DAYS_BEFORE_BL_LEFT
            IF hijdate_db.hij_date_diff_in_days(p_bl.bl_unld_dt, FORMS_APX.CUR_HIJ_DATE) < v_days THEN
                RETURN c_msg_days_1 || v_days || c_msg_days_2;
            END IF;
        END IF;
        IF p_actn_cd = 12 AND p_bl.strg_loc_cd <> 4 THEN
            RETURN 'البوليصة ' || p_bl.bl_seq || c_msg_not_transit;
        END IF;
        IF p_actn_cd = 13 AND p_bl.shpmt_type_cd <> 10 THEN
            RETURN 'ارسالية البوليصة تسلسل' || ' ' || p_bl.bl_seq || ' ' || c_msg_not_cattle;
        END IF;
        IF p_actn_cd IN (13, 14) AND p_bl.bl_sta_cd NOT IN (1, 21, 4, 24) THEN
            RETURN c_msg_only_open;
        END IF;
        RETURN NULL;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN   -- no DAYS_BEFORE_BL_LEFT row: Forms fails in WHEN-NEW-FORM-INSTANCE
            RETURN NULL;
    END bl_refusal;

    -- PU VALIDATE_RPT, the HAWKMA part (action 1 on an open / left / seized BL; setting HAWKMA_BLS of port 21)
    PROCEDURE check_hawkma (p_bl IN vssl_bls%ROWTYPE, p_actn_cd IN NUMBER)
    IS
        v_insts NUMBER;
    BEGIN
        IF NOT (NVL(gnrl.get_customs_setting('HAWKMA_BLS', 21), 0) = 1 AND p_actn_cd = 1
                AND p_bl.bl_sta_cd IN (1, 2, 9) AND p_bl.mfst_type = c_inward) THEN
            RETURN;
        END IF;
        SELECT COUNT(*) INTO v_insts FROM cstms_insts ci
         WHERE ci.port_cd = p_bl.port_cd AND ci.inst_type = 7 AND ci.inst_status = 1
           AND UPPER(TRIM(REPLACE(ci.sea_bl_nbr, ' ', ''))) = UPPER(TRIM(REPLACE(p_bl.bl_nbr, ' ', '')));
        FOR rec IN (SELECT vbi.port_cd, vbi.mfst_nbr, vbi.mfst_type, vbi.mfst_dt, vbi.bl_seq, vbi.cntnr_seq, vc.cntnr_mrk
                      FROM vssl_bl_items vbi, vssl_cntnrs vc
                     WHERE vbi.port_cd = p_bl.port_cd AND vbi.mfst_type = p_bl.mfst_type AND vbi.mfst_nbr = p_bl.mfst_nbr
                       AND vbi.mfst_dt = p_bl.mfst_dt AND vbi.bl_seq = p_bl.bl_seq
                       AND vc.port_cd = vbi.port_cd AND vc.mfst_type = vbi.mfst_type AND vc.mfst_nbr = vbi.mfst_nbr
                       AND vc.mfst_dt = vbi.mfst_dt AND vc.cntnr_seq = vbi.cntnr_seq) LOOP
            IF v_insts = 0 THEN
                SELECT COUNT(*) INTO v_insts FROM cstms_insts ci
                 WHERE ci.port_cd = rec.port_cd AND ci.inst_type = 8 AND ci.inst_status = 1
                   AND UPPER(TRIM(REPLACE(ci.sea_cntnr_mrk, ' ', ''))) = UPPER(TRIM(REPLACE(rec.cntnr_mrk, ' ', '')));
                IF v_insts > 0 THEN
                    hawkma.add_cntnr_to_hawkma(rec.port_cd, rec.mfst_nbr, rec.mfst_type, rec.mfst_dt, rec.bl_seq,
                                               rec.cntnr_seq);
                END IF;
                v_insts := 0;
            ELSE
                hawkma.add_cntnr_to_hawkma(rec.port_cd, rec.mfst_nbr, rec.mfst_type, rec.mfst_dt, rec.bl_seq, rec.cntnr_seq);
            END IF;
            IF hawkma.is_hawkama_cntnr_complt(rec.port_cd, rec.mfst_nbr, rec.mfst_type, rec.mfst_dt, rec.cntnr_seq,
                                              rec.bl_seq) = 1 THEN
                -- Forms commits the HAWKMA rows before the failure; here the page rolls them back (spec D8)
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_hawkma);
            END IF;
        END LOOP;
    END check_hawkma;

    -- PU GET_SELECTED_BLS (p_new_status 1: a BL with a delivery order becomes 4, delivered)
    PROCEDURE set_bl_status (p_bl IN vssl_bls%ROWTYPE, p_new_status IN NUMBER)
    IS
        v_dlvy   NUMBER;
        v_status NUMBER := p_new_status;
    BEGIN
        IF p_new_status IS NULL THEN
            RETURN;
        END IF;
        IF p_new_status = 1 THEN
            SELECT COUNT(1) INTO v_dlvy FROM dual
             WHERE EXISTS (SELECT 1 FROM sea_dlvy_items sdi
                            WHERE sdi.mfst_port_cd = p_bl.port_cd AND sdi.mfst_type = p_bl.mfst_type
                              AND sdi.mfst_nbr = p_bl.mfst_nbr AND sdi.mfst_dt = p_bl.mfst_dt AND sdi.bl_seq = p_bl.bl_seq);
            IF v_dlvy > 0 THEN
                v_status := 4;
            END IF;
        END IF;
        UPDATE vssl_bls vb SET vb.bl_sta_cd = v_status
         WHERE vb.port_cd = p_bl.port_cd AND vb.mfst_type = p_bl.mfst_type AND vb.mfst_nbr = p_bl.mfst_nbr
           AND vb.mfst_dt = p_bl.mfst_dt AND vb.bl_seq = p_bl.bl_seq;
    END set_bl_status;

    -- PU INSERT_LFT_BLS: the left bill + its items of a confirmed BL
    PROCEDURE insert_left_bill (p_bl IN vssl_bls%ROWTYPE)
    IS
        v_bill NUMBER;
        v_now  DATE := hijdate_db.cur_hij_date;
    BEGIN
        SELECT NVL(MAX(rr.ret_bill_nbr), 0) + 1 INTO v_bill FROM ret_reps rr WHERE rr.port_cd = p_bl.port_cd;
        INSERT INTO lft_bills (port_cd, lft_bill_nbr, lft_date, lft_type, s_mfst_port_cd, s_mfst_type, s_mfst_nbr,
                               s_mfst_dt, s_bl_seq, s_bl_sta_cd, special_bill_nbr, bill_qty, bill_wt, bill_desc,
                               bill_ctgry, evlu_bill_qty, evlu_bill_wt, stage_cd, blnc_qty, blnc_wt)
        VALUES (p_bl.port_cd, v_bill, v_now, 3, p_bl.port_cd, p_bl.mfst_type, p_bl.mfst_nbr, p_bl.mfst_dt, p_bl.bl_seq,
                p_bl.bl_sta_cd, p_bl.bl_nbr, p_bl.bl_tot_items, p_bl.bl_tot_kg_wgt, p_bl.bl_shpmt_gnrl_desc, 1,
                p_bl.bl_tot_items, p_bl.bl_tot_kg_wgt, 7, p_bl.bl_tot_items, p_bl.bl_tot_kg_wgt);
        INSERT INTO lft_items (port_cd, lft_bill_nbr, lft_item_nbr, item_qty, item_wt, item_desc, item_mark, cntnr_seq,
                               item_ctry_cd, sale_proces, blnc_qty, blnc_wt, stage_cd)
        SELECT p_bl.port_cd, v_bill, vbi.item_seq, p_bl.bl_tot_items, p_bl.bl_tot_kg_wgt, vbi.item_gds_desc,
               vbi.item_mark, vbi.cntnr_seq, p_bl.ctry_cd, 1, p_bl.bl_tot_items, p_bl.bl_tot_kg_wgt, 7
          FROM vssl_bl_items vbi
         WHERE vbi.port_cd = p_bl.port_cd AND vbi.mfst_type = p_bl.mfst_type AND vbi.mfst_nbr = p_bl.mfst_nbr
           AND vbi.mfst_dt = p_bl.mfst_dt AND vbi.bl_seq = p_bl.bl_seq;
    END insert_left_bill;

    -- the actions of PU SAVE_ALL_SELECTED_BLS (p_pending: TRNFR_ALL_SELECTED_BLS, ACTN_STA_CD 2 until confirmed)
    PROCEDURE act_on_selected_bls (p_mfst         IN     vssl_mfsts%ROWTYPE,
                                   p_domain       IN     NUMBER,
                                   p_actn_cd      IN     NUMBER,
                                   p_actn_rsn     IN     VARCHAR2,
                                   p_actn_note    IN     VARCHAR2,
                                   p_rpt          IN     sea_bl_actn_rpts%ROWTYPE,
                                   p_pending      IN     BOOLEAN,
                                   p_curr_port_cd IN     NUMBER,
                                   p_user_id      IN     VARCHAR2,
                                   p_ws_id        IN     VARCHAR2,
                                   p_message         OUT VARCHAR2)
    IS
        v_list     t_bl_list := selected_bls(p_mfst, p_domain);
        v_status   NUMBER;
        v_refusal  VARCHAR2(4000);
        v_skipped  VARCHAR2(4000);
        v_done     NUMBER := 0;
        v_sta_flag NUMBER := CASE WHEN p_pending THEN 2 END;   -- NUMBER local: no BOOLEAN inside SQL
    BEGIN
        IF p_actn_cd IS NULL THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 161);           -- TRNFR_ALL_SELECTED_BLS: no action
        END IF;
        v_status := new_bl_status(p_actn_cd);
        IF p_pending AND p_actn_cd IN (12, 13, 14) THEN
            v_status := NULL;                                  -- GET_TRNFR_BLS knows the codes 1 - 9 only
        END IF;
        FOR i IN 1 .. v_list.COUNT LOOP
            v_refusal := bl_refusal(v_list(i), p_actn_cd, v_status);
            IF p_pending AND v_refusal IS NOT NULL AND v_status = 2 THEN
                -- GET_TRNFR_BLS: the BL keeps its status but the action is still recorded (no alert)
                v_refusal := NULL;
                set_bl_status(v_list(i), NULL);
            ELSIF v_refusal IS NULL THEN
                check_hawkma(v_list(i), p_actn_cd);
                set_bl_status(v_list(i), v_status);
            END IF;
            IF v_refusal IS NOT NULL THEN
                v_skipped := v_skipped || CASE WHEN v_skipped IS NOT NULL THEN ' ، ' END || v_list(i).bl_seq
                             || ' (' || TRIM(v_refusal) || ')';
            ELSE
                INSERT INTO sea_bl_actns (port_cd, mfst_type, mfst_nbr, mfst_dt, bl_seq, actn_cd, actn_dt, actn_rsn,
                                          actn_note, rpt_nbr, rpt_dt, rpt_type_cd, actn_sta_cd, mfst_port_cd)
                VALUES (v_list(i).port_cd, v_list(i).mfst_type, v_list(i).mfst_nbr, v_list(i).mfst_dt, v_list(i).bl_seq,
                        p_actn_cd, SYSDATE, p_actn_rsn, p_actn_note, p_rpt.rpt_nbr, p_rpt.rpt_dt, p_rpt.rpt_type_cd,
                        v_sta_flag, v_list(i).port_cd);
                add_activity(c_subject_bl, CASE WHEN p_pending THEN 17 ELSE action_activity(p_actn_cd) END,
                             bl_key(v_list(i)), p_curr_port_cd, p_user_id, p_ws_id);
                v_done := v_done + 1;
            END IF;
        END LOOP;
        IF v_done = 0 THEN
            -- 18-585: no BL chosen (Forms also deletes the report it has just committed: here nothing is committed)
            FORMS_APX.FORM_TRIGGER_FAILURE(FORMS_APX.ARABIC_MESSAGE(18, 585)
                                           || CASE WHEN v_skipped IS NOT NULL THEN c_msg_skipped || v_skipped END);
        END IF;
        p_message := FORMS_APX.ARABIC_MESSAGE(18, 159)
                     || CASE WHEN v_skipped IS NOT NULL THEN c_msg_skipped || v_skipped END;
        clear_selection;
    END act_on_selected_bls;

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

    -- PU ADJ_FUNS
    FUNCTION allowed_functions (p_mfst   IN vssl_mfsts%ROWTYPE,
                                p_bl     IN vssl_bls%ROWTYPE,
                                p_domain IN NUMBER,
                                p_job_id IN NUMBER,
                                p_class  IN NUMBER) RETURN VARCHAR2
    IS
        v_list VARCHAR2(400);
        v_cnt  NUMBER;
    BEGIN
        IF p_mfst.mfst_nbr IS NULL THEN
            RETURN NULL;
        END IF;
        IF p_domain NOT IN (6, 9) THEN
            v_list := 'CD30_BL_CHK_ALL';                       -- CHK_ALL_BLS returns at once for 6 / 9
        END IF;
        IF p_domain IN (1, 2) AND p_job_id = 1 THEN
            IF p_class = 29 THEN
                v_list := v_list || ',TRNFR_TO_LEFT';
            ELSIF p_class = 34 THEN
                v_list := v_list || ',CONFIRM_TRNFR_TO_LEFT';
            END IF;
        END IF;
        IF p_bl.bl_seq IS NULL THEN
            -- the side menu (Before Header): the current BL is chosen later in the grid, CHECK_FUNCTION tests it
            v_list := v_list || ',CD5_BL_CNTNRS,CD10_BL_ITEMS,CD15_BL_ACTNS,CD20_BL_DLVRY';
        ELSE
            v_list := v_list || ',CD10_BL_ITEMS,CD15_BL_ACTNS,CD20_BL_DLVRY';
            SELECT COUNT(1) INTO v_cnt FROM dual
             WHERE EXISTS (SELECT 1 FROM vssl_bl_items vbi
                            WHERE vbi.port_cd = p_mfst.port_cd AND vbi.mfst_type = p_mfst.mfst_type
                              AND vbi.mfst_nbr = p_mfst.mfst_nbr AND vbi.mfst_dt = p_mfst.mfst_dt
                              AND vbi.bl_seq = p_bl.bl_seq AND vbi.cntnr_seq IS NOT NULL);
            IF v_cnt > 0 THEN
                v_list := v_list || ',CD5_BL_CNTNRS';
            END IF;
        END IF;
        RETURN LTRIM(v_list, ',');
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
        P_PAGE_PK := FORMS_APX.ROWID_FROM_URL(P_PAGE_PK);
        SELECT COUNT(*) INTO v_cnt FROM vssl_mfsts vm
         WHERE vm.ROWID = CHARTOROWID(P0_PAGE_PK_CHECK.P_PAGE_PK) AND vm.mfst_type = c_inward;
        IF v_cnt = 0 THEN
            P_PAGE_PK := NULL;
        END IF;
    EXCEPTION
        WHEN OTHERS THEN   -- not a ROWID (ORA-01410)
            P_PAGE_PK := NULL;
    END P0_PAGE_PK_CHECK;

    -- =========================================================================
    -- BLOCK VSSL_MFSTS
    -- =========================================================================
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_MFST_PORT_CD IN     NUMBER,
                                      P_MFST_NBR      IN     NUMBER,
                                      P_MFST_DT       IN     VARCHAR2,
                                      P_PAGE_PK       IN OUT VARCHAR2)
    IS
    BEGIN
        IF P_PAGE_PK IS NULL AND P_MFST_PORT_CD IS NOT NULL AND P_MFST_NBR IS NOT NULL AND P_MFST_DT IS NOT NULL THEN
            P_PAGE_PK := PRE_QUERY(P_MFST_PORT_CD, P_MFST_NBR, P_MFST_DT);
        END IF;
    END WHEN_NEW_FORM_INSTANCE;

    PROCEDURE WHEN_CREATE_RECORD (P_CURR_PORT_CD IN     NUMBER,
                                  P_PORT_CD      IN OUT NUMBER,
                                  P_PORT_NAME       OUT VARCHAR2)
    IS
    BEGIN
        IF P_PORT_CD IS NULL AND P_CURR_PORT_CD IS NOT NULL AND P_CURR_PORT_CD <> 99 THEN
            P_PORT_CD := P_CURR_PORT_CD;
        END IF;
        IF P_PORT_CD IS NOT NULL THEN
            SELECT MIN(sdp.port_name) INTO WHEN_CREATE_RECORD.P_PORT_NAME FROM sd_ports sdp WHERE sdp.port_cd = WHEN_CREATE_RECORD.P_PORT_CD;
        END IF;
    END WHEN_CREATE_RECORD;

    PROCEDURE POST_QUERY (P_PAGE_PK          IN     VARCHAR2,
                          P_PORT_NAME           OUT VARCHAR2,
                          P_VSSL_ARBC_NAME2     OUT VARCHAR2,
                          P_AGNT_ARBC_NAME      OUT VARCHAR2)
    IS
        v_mfst vssl_mfsts%ROWTYPE := manifest_row(P_PAGE_PK);
    BEGIN
        SELECT MIN(sdp.port_name) INTO POST_QUERY.P_PORT_NAME FROM sd_ports sdp WHERE sdp.port_cd = v_mfst.port_cd;
        SELECT MIN(shp.vssl_arbc_name) INTO POST_QUERY.P_VSSL_ARBC_NAME2 FROM ships shp
         WHERE shp.port_cd = v_mfst.port_cd AND shp.ship_cd = v_mfst.ship_cd;
        SELECT MIN(shag.agnt_arbc_name) INTO POST_QUERY.P_AGNT_ARBC_NAME FROM shpg_agnts shag
         WHERE shag.shpg_agnt_nbr = v_mfst.shpg_agnt_nbr;
    END POST_QUERY;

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

    FUNCTION MFST_NBR_VALIDATION (P_PORT_CD  IN NUMBER,
                                  P_MFST_NBR IN NUMBER,
                                  P_MFST_DT  IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        IF P_MFST_NBR IS NULL THEN
            RETURN NULL;
        END IF;
        IF PRE_QUERY(P_PORT_CD, P_MFST_NBR, P_MFST_DT) IS NULL THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 570);
        END IF;
        RETURN NULL;
    END MFST_NBR_VALIDATION;

    FUNCTION PRE_QUERY (P_PORT_CD  IN NUMBER,
                        P_MFST_NBR IN NUMBER,
                        P_MFST_DT  IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_rowid VARCHAR2(30);
    BEGIN
        -- KEY-NEXT-ITEM: one manifest of the number = its date; more = CALL_MFSTS_LOV (the Popup LOV gives the date)
        SELECT MIN(ROWIDTOCHAR(vm.ROWID)) INTO v_rowid FROM vssl_mfsts vm
         WHERE vm.port_cd = PRE_QUERY.P_PORT_CD AND vm.mfst_type = c_inward AND vm.mfst_nbr = PRE_QUERY.P_MFST_NBR
           AND (PRE_QUERY.P_MFST_DT IS NULL OR vm.mfst_dt = FORMS_APX.HIJRI_TEXT_TO_DATE(PRE_QUERY.P_MFST_DT))
           AND (PRE_QUERY.P_MFST_DT IS NOT NULL
                OR 1 = (SELECT COUNT(*) FROM vssl_mfsts vm2
                         WHERE vm2.port_cd = PRE_QUERY.P_PORT_CD AND vm2.mfst_type = c_inward
                           AND vm2.mfst_nbr = PRE_QUERY.P_MFST_NBR));
        RETURN v_rowid;
    END PRE_QUERY;

    FUNCTION ACTIONS_ALLOWED (P_BLS_DOMAIN IN NUMBER)
       RETURN BOOLEAN
    IS
    BEGIN
        RETURN P_BLS_DOMAIN IN (1, 2, 3, 4, 5);   -- 6, 9 query only; 10, 11 no insert (CALL_ACTN_TYPES_LOV: 1 - 5)
    END ACTIONS_ALLOWED;

    -- =========================================================================
    -- BLOCK VSSL_BLS
    -- =========================================================================
    PROCEDURE VSSL_BLS_SAVE_ROW (APEX$ROW_STATUS IN VARCHAR2,
                                 ROW_ID          IN VARCHAR2,
                                 INCLUDE_FLAG    IN NUMBER)
    IS
        v_seq NUMBER;
    BEGIN
        IF APEX$ROW_STATUS <> 'U' THEN
            RETURN;                                            -- the block is update only
        END IF;
        IF NOT APEX_COLLECTION.COLLECTION_EXISTS(c_collection) THEN
            APEX_COLLECTION.CREATE_COLLECTION(c_collection);
        END IF;
        SELECT MIN(ac.seq_id) INTO v_seq FROM apex_collections ac
         WHERE ac.collection_name = c_collection AND ac.c001 = VSSL_BLS_SAVE_ROW.ROW_ID;
        IF INCLUDE_FLAG = 1 AND v_seq IS NULL THEN
            APEX_COLLECTION.ADD_MEMBER(p_collection_name => c_collection, p_c001 => ROW_ID);
        ELSIF NVL(INCLUDE_FLAG, 0) <> 1 AND v_seq IS NOT NULL THEN
            APEX_COLLECTION.DELETE_MEMBER(p_collection_name => c_collection, p_seq => v_seq);
        END IF;
    END VSSL_BLS_SAVE_ROW;

    PROCEDURE SELECTED_BLS_RESET (P_PAGE_PK    IN VARCHAR2,
                                  P_BLS_DOMAIN IN NUMBER)
    IS
        v_mfst vssl_mfsts%ROWTYPE := manifest_row(P_PAGE_PK);
        v_bl   vssl_bls%ROWTYPE;
    BEGIN
        IF NOT APEX_COLLECTION.COLLECTION_EXISTS(c_collection) THEN
            RETURN;
        END IF;
        FOR r IN (SELECT ac.seq_id, ac.c001 FROM apex_collections ac WHERE ac.collection_name = c_collection) LOOP
            v_bl := bl_row(v_mfst, r.c001);
            IF v_bl.bl_seq IS NULL OR NOT domain_matches(P_BLS_DOMAIN, v_bl) THEN
                APEX_COLLECTION.DELETE_MEMBER(p_collection_name => c_collection, p_seq => r.seq_id);
            END IF;
        END LOOP;
    END SELECTED_BLS_RESET;

    -- =========================================================================
    -- BLOCKS SEA_BL_ACTNS / SEA_BL_ACTN_RPTS
    -- =========================================================================
    FUNCTION ACTN_CD_VALIDATION (P_BLS_DOMAIN IN NUMBER,
                                 P_ACTN_CD    IN NUMBER)
       RETURN VARCHAR2
    IS
        v_cnt NUMBER;
    BEGIN
        IF P_ACTN_CD IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(*) INTO v_cnt FROM sea_bl_actn_types sbact
         WHERE sbact.actn_cd = ACTN_CD_VALIDATION.P_ACTN_CD AND sbact.record_sta = 1;
        IF v_cnt = 0 THEN
            RETURN 'لا يوجد اجراء بهذا الرمز';                -- CGFK$CHK_SEA_BL_ACTNS_SBA_SBAC
        END IF;
        IF NOT ((P_BLS_DOMAIN = 1 AND P_ACTN_CD IN (1, 3, 12, 13, 14)) OR (P_BLS_DOMAIN = 2 AND P_ACTN_CD IN (1, 3, 12))
                OR (P_BLS_DOMAIN = 3 AND P_ACTN_CD IN (2, 4, 5, 6, 7, 12)) OR (P_BLS_DOMAIN IN (4, 5) AND P_ACTN_CD = 9)) THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 600);
        END IF;
        RETURN NULL;
    END ACTN_CD_VALIDATION;

    PROCEDURE ACTN_CD_VALIDATE_ITEM (P_ACTN_CD           IN     NUMBER,
                                     P_RPT_TYPE_CD       IN OUT NUMBER,
                                     P_RPT_TYPE_DESC        OUT VARCHAR2,
                                     P_RESPONS_COMMTE_CD IN OUT NUMBER,
                                     P_RPT_DT            IN OUT VARCHAR2)
    IS
    BEGIN
        -- the report type / issuing committee of the action (REF_NBR prompt and REQUIRED: spec D6)
        IF P_ACTN_CD IN (1, 4, 5, 6, 7, 12, 13, 14) THEN
            P_RPT_TYPE_CD := CASE P_ACTN_CD WHEN 1 THEN 9 WHEN 4 THEN 1 WHEN 5 THEN 3 WHEN 6 THEN 2 WHEN 7 THEN 8
                                            WHEN 12 THEN 11 WHEN 13 THEN 12 WHEN 14 THEN 13 END;
            P_RESPONS_COMMTE_CD := CASE P_ACTN_CD WHEN 1 THEN 7 WHEN 4 THEN 2 WHEN 5 THEN 5 WHEN 6 THEN 3 WHEN 7 THEN 6
                                                  WHEN 12 THEN 9 WHEN 13 THEN 4 WHEN 14 THEN 10 END;
        ELSE
            P_RPT_TYPE_CD := NULL;                             -- MAKE_BLOCK_QUERY_ONLY('SEA_BL_ACTN_RPTS')
        END IF;
        IF P_RPT_TYPE_CD IS NOT NULL THEN
            SELECT MIN(srt.rpt_type_desc) INTO ACTN_CD_VALIDATE_ITEM.P_RPT_TYPE_DESC FROM sea_rpt_types srt
             WHERE srt.rpt_type_cd = ACTN_CD_VALIDATE_ITEM.P_RPT_TYPE_CD;
            IF P_RPT_DT IS NULL THEN
                P_RPT_DT := FORMS_APX.HIJRI_TEXT(FORMS_APX.CUR_HIJ_DATE);
            END IF;
        END IF;
    END ACTN_CD_VALIDATE_ITEM;

    FUNCTION RPT_TYPE_CD_VALIDATION (P_BLS_DOMAIN  IN NUMBER,
                                     P_ACTN_CD     IN NUMBER,
                                     P_RPT_TYPE_CD IN NUMBER)
       RETURN VARCHAR2
    IS
        v_cnt NUMBER;
    BEGIN
        IF P_RPT_TYPE_CD IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(*) INTO v_cnt FROM sea_rpt_types srt
         WHERE srt.rpt_type_cd = RPT_TYPE_CD_VALIDATION.P_RPT_TYPE_CD AND srt.rpt_status = 1;
        IF v_cnt = 0 THEN
            RETURN 'لا يوجد تقرير أو محضر بهذا الرمز';        -- CGFK$CHK_SEA_BL_ACTN_RPTS_SBAR
        END IF;
        IF NOT ((P_BLS_DOMAIN = 1 AND P_RPT_TYPE_CD IN (4, 7, 9, 10, 11, 13, 14))
                OR (P_BLS_DOMAIN = 2 AND P_RPT_TYPE_CD IN (4, 7, 9, 10, 11))
                OR (P_BLS_DOMAIN = 3 AND P_RPT_TYPE_CD IN (1, 2, 3, 8, 11))) THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 11);
        END IF;
        IF (P_ACTN_CD = 1 AND P_RPT_TYPE_CD NOT IN (7, 9)) OR (P_ACTN_CD = 4 AND P_RPT_TYPE_CD <> 1)
           OR (P_ACTN_CD = 5 AND P_RPT_TYPE_CD <> 3) OR (P_ACTN_CD = 6 AND P_RPT_TYPE_CD <> 2)
           OR (P_ACTN_CD = 7 AND P_RPT_TYPE_CD <> 8) OR (P_ACTN_CD = 12 AND P_RPT_TYPE_CD <> 11)
           OR (P_ACTN_CD = 13 AND P_RPT_TYPE_CD <> 12) OR (P_ACTN_CD = 14 AND P_RPT_TYPE_CD <> 13) THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 605);
        END IF;
        RETURN NULL;
    END RPT_TYPE_CD_VALIDATION;

    PROCEDURE RPT_TYPE_CD_VALIDATE_ITEM (P_ACTN_CD           IN     NUMBER,
                                         P_RPT_TYPE_CD       IN     NUMBER,
                                         P_RESPONS_COMMTE_CD IN OUT NUMBER,
                                         P_RPT_DT            IN OUT VARCHAR2)
    IS
    BEGIN
        IF P_ACTN_CD = 1 THEN
            P_RESPONS_COMMTE_CD := CASE P_RPT_TYPE_CD WHEN 7 THEN 1 WHEN 9 THEN 7 ELSE P_RESPONS_COMMTE_CD END;
        ELSIF P_ACTN_CD IN (4, 5, 6, 7, 12, 14) THEN
            P_RESPONS_COMMTE_CD := CASE P_ACTN_CD WHEN 4 THEN 2 WHEN 5 THEN 5 WHEN 6 THEN 3 WHEN 7 THEN 6 WHEN 12 THEN 9
                                                  WHEN 14 THEN 10 END;
        END IF;
        IF P_RPT_DT IS NULL THEN
            P_RPT_DT := FORMS_APX.HIJRI_TEXT(FORMS_APX.CUR_HIJ_DATE);
        END IF;
    END RPT_TYPE_CD_VALIDATE_ITEM;

    FUNCTION VALIDATE_RPT (P_ACTN_CD     IN NUMBER,
                           P_RPT_TYPE_CD IN NUMBER,
                           P_REF_NBR     IN VARCHAR2,
                           P_REF_DT      IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_cnt NUMBER;
    BEGIN
        IF P_ACTN_CD IN (1, 4, 5, 6, 7, 13, 14) AND P_RPT_TYPE_CD IS NULL THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 595);
        END IF;
        IF P_REF_NBR IS NOT NULL AND P_REF_DT IS NULL THEN   -- REF_NBR.WHEN-VALIDATE-ITEM: REF_DT required
            RETURN FORMS_APX.REQUIRED_VALIDATION(ITEM_VALUE => P_REF_DT, ITEM_LABEL => 'تــــــــــــــاريخه');
        END IF;
        IF P_ACTN_CD = 14 AND P_RPT_TYPE_CD = 13 THEN
            SELECT COUNT(*) INTO v_cnt FROM vhcl_transactions v
             WHERE TO_CHAR(v.tran_seq) = VALIDATE_RPT.P_REF_NBR
               AND v.trans_date_h = FORMS_APX.HIJRI_TEXT_TO_DATE(VALIDATE_RPT.P_REF_DT);
            IF v_cnt = 0 THEN
                RETURN c_msg_card;
            END IF;
        END IF;
        RETURN NULL;
    END VALIDATE_RPT;

    PROCEDURE SAVE_ACTION (P_PAGE_PK           IN     VARCHAR2,
                           P_BLS_DOMAIN        IN     NUMBER,
                           P_ACTN_CD           IN     NUMBER,
                           P_ACTN_RSN          IN     VARCHAR2,
                           P_ACTN_NOTE         IN     VARCHAR2,
                           P_RPT_TYPE_CD       IN     NUMBER,
                           P_RPT_DT            IN     VARCHAR2,
                           P_REF_NBR           IN     VARCHAR2,
                           P_REF_DT            IN     VARCHAR2,
                           P_RESPONS_COMMTE_CD IN     NUMBER,
                           P_RPT_NOTE          IN     VARCHAR2,
                           P_CURR_PORT_CD      IN     NUMBER,
                           SSO_APP_USER        IN     VARCHAR2,
                           P_GLOBAL_V_WS_ID    IN     VARCHAR2,
                           P_MESSAGE              OUT VARCHAR2)
    IS
        v_mfst vssl_mfsts%ROWTYPE := open_manifest(P_PAGE_PK);
        v_rpt  sea_bl_actn_rpts%ROWTYPE;
    BEGIN
        IF NOT ACTIONS_ALLOWED(P_BLS_DOMAIN) THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_fun_disabled);
        END IF;
        FORMS_APX.CHECK_ERROR(ACTN_CD_VALIDATION(P_BLS_DOMAIN, P_ACTN_CD));
        FORMS_APX.CHECK_ERROR(RPT_TYPE_CD_VALIDATION(P_BLS_DOMAIN, P_ACTN_CD, P_RPT_TYPE_CD));
        FORMS_APX.CHECK_ERROR(VALIDATE_RPT(P_ACTN_CD, P_RPT_TYPE_CD, P_REF_NBR, P_REF_DT));
        IF P_RPT_TYPE_CD IS NOT NULL THEN
            -- SEA_BL_ACTN_RPTS.PRE-INSERT: date today, number of the user's port, port of the manifest, ACTIVITY 18-6-1
            v_rpt.port_cd           := v_mfst.port_cd;
            v_rpt.rpt_type_cd       := P_RPT_TYPE_CD;
            v_rpt.rpt_dt            := NVL(FORMS_APX.HIJRI_TEXT_TO_DATE(P_RPT_DT), FORMS_APX.CUR_HIJ_DATE);
            v_rpt.ref_nbr           := P_REF_NBR;
            v_rpt.ref_dt            := FORMS_APX.HIJRI_TEXT_TO_DATE(P_REF_DT);
            v_rpt.respons_commte_cd := P_RESPONS_COMMTE_CD;
            v_rpt.rpt_note          := P_RPT_NOTE;
            v_rpt.rpt_sta           := 1;                      -- RPT_STA InitializeValue 1
            SELECT gnrl.get_sequence_value(SAVE_ACTION.P_CURR_PORT_CD, 'SEA_BL_RPT_SEQ') INTO v_rpt.rpt_nbr FROM dual;
            INSERT INTO sea_bl_actn_rpts (port_cd, rpt_type_cd, rpt_nbr, rpt_dt, ref_nbr, ref_dt, respons_commte_cd,
                                          rpt_note, rpt_sta)
            VALUES (v_rpt.port_cd, v_rpt.rpt_type_cd, v_rpt.rpt_nbr, v_rpt.rpt_dt, v_rpt.ref_nbr, v_rpt.ref_dt,
                    v_rpt.respons_commte_cd, v_rpt.rpt_note, v_rpt.rpt_sta);
            add_activity(c_subject_report, 1, v_rpt.port_cd || '!' || v_rpt.rpt_nbr || '!'
                                              || TO_CHAR(v_rpt.rpt_dt, c_key_date_format) || '!' || v_rpt.rpt_type_cd,
                         P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
        END IF;
        act_on_selected_bls(v_mfst, P_BLS_DOMAIN, P_ACTN_CD, P_ACTN_RSN, P_ACTN_NOTE, v_rpt, FALSE,
                            P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID, P_MESSAGE);
    END SAVE_ACTION;

    -- =========================================================================
    -- FUNCTIONS (side menu)
    -- =========================================================================
    FUNCTION ADJ_FUNS (P_PAGE_PK    IN VARCHAR2,
                       P_BL_ROW_ID  IN VARCHAR2,
                       P_BLS_DOMAIN IN NUMBER,
                       P_JOB_ID     IN NUMBER,
                       P_CLASS_CD   IN NUMBER)
       RETURN VARCHAR2
    IS
        v_mfst vssl_mfsts%ROWTYPE := manifest_row(P_PAGE_PK);
    BEGIN
        RETURN allowed_functions(v_mfst, bl_row(v_mfst, P_BL_ROW_ID), P_BLS_DOMAIN, P_JOB_ID, P_CLASS_CD);
    END ADJ_FUNS;

    PROCEDURE CHECK_FUNCTION (FUNCTION_CODE  IN     VARCHAR2,
                              P_PAGE_PK      IN     VARCHAR2,
                              P_BL_ROW_ID    IN     VARCHAR2,
                              P_BLS_DOMAIN   IN     NUMBER,
                              P_JOB_ID       IN     NUMBER,
                              P_CLASS_CD     IN     NUMBER,
                              P_CONFIRM_TEXT    OUT VARCHAR2)
    IS
        v_code VARCHAR2(50) := UPPER(TRIM(FUNCTION_CODE));
    BEGIN
        IF v_code LIKE 'CD%' AND v_code <> 'CD30_BL_CHK_ALL' AND P_BL_ROW_ID IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_choose_bl);
        END IF;
        IF NOT in_list(ADJ_FUNS(P_PAGE_PK, P_BL_ROW_ID, P_BLS_DOMAIN, P_JOB_ID, P_CLASS_CD), v_code) THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(CASE WHEN v_code = 'CD5_BL_CNTNRS' THEN c_msg_no_container
                                                ELSE c_msg_fun_disabled END);
        END IF;
        P_CONFIRM_TEXT := NULL;   -- PU EXEC_FUNS has no CONFIRM (CHK_ALL_BLS asks 18-580 only for unsaved actions)
    END CHECK_FUNCTION;

    PROCEDURE CALL_FUNCTION (FUNCTION_CODE  IN     VARCHAR2,
                             P_PAGE_PK      IN     VARCHAR2,
                             P_BL_ROW_ID    IN     VARCHAR2,
                             P_BLS_DOMAIN   IN     NUMBER,
                             P_JOB_ID       IN     NUMBER,
                             P_CLASS_CD     IN     NUMBER,
                             APP_ID         IN     NUMBER,
                             P_CALL_URL        OUT VARCHAR2,
                             P_CALL_TARGET     OUT VARCHAR2)
    IS
        v_code    VARCHAR2(50) := UPPER(TRIM(FUNCTION_CODE));
        v_confirm VARCHAR2(4000);
        v_mfst    vssl_mfsts%ROWTYPE;
        v_bl      vssl_bls%ROWTYPE;
        v_page    NUMBER;
        v_port    VARCHAR2(30) := 'P_PORT_CD';
    BEGIN
        CHECK_FUNCTION(v_code, P_PAGE_PK, P_BL_ROW_ID, P_BLS_DOMAIN, P_JOB_ID, P_CLASS_CD, v_confirm);
        P_CALL_TARGET := 'NONE';
        IF v_code IN ('CD30_BL_CHK_ALL', 'TRNFR_TO_LEFT', 'CONFIRM_TRNFR_TO_LEFT') THEN
            P_CALL_TARGET := 'SUBMIT';                          -- EXEC_FUNS on submit (request EXECUTE_FUNCTION)
            RETURN;
        END IF;
        IF v_code = 'CD15_BL_ACTNS' THEN
            -- LOV form LOV_SEA_BL_ACTNS: not converted, the actions grid of the page lists them (spec D9)
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_not_converted);
        END IF;
        v_page := CASE v_code WHEN 'CD5_BL_CNTNRS' THEN c_page_bl_cntnrs WHEN 'CD10_BL_ITEMS' THEN c_page_bl_items
                              WHEN 'CD20_BL_DLVRY' THEN c_page_bl_dlvry END;
        IF v_page IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_unknown_fun);  -- TMPLT EXECUTE_FUNCTION: code not found
        END IF;
        v_mfst := open_manifest(P_PAGE_PK);
        v_bl := bl_row(v_mfst, P_BL_ROW_ID);
        IF v_page = c_page_bl_dlvry THEN
            v_port := 'P_MFST_PORT_CD';                         -- CALL_BL_DLVRY_LOV: Add_Parameter('P_MFST_PORT_CD')
        END IF;
        P_CALL_URL := page_url(APP_ID, v_page,
                               apex_t_varchar2(v_port, 'P_MFST_TYPE', 'P_MFST_NBR', 'P_MFST_DT', 'P_BL_SEQ'),
                               apex_t_varchar2(TO_CHAR(v_mfst.port_cd), TO_CHAR(v_mfst.mfst_type), TO_CHAR(v_mfst.mfst_nbr),
                                               FORMS_APX.HIJRI_TEXT(v_mfst.mfst_dt), TO_CHAR(v_bl.bl_seq)));
        P_CALL_TARGET := 'DIALOG';
    END CALL_FUNCTION;

    PROCEDURE EXEC_FUNS (FUNCTION_CODE    IN     VARCHAR2,
                         P_PAGE_PK        IN     VARCHAR2,
                         P_BLS_DOMAIN     IN     NUMBER,
                         P_JOB_ID         IN     NUMBER,
                         P_CLASS_CD       IN     NUMBER,
                         P_ACTN_CD        IN     NUMBER,
                         P_ACTN_RSN       IN     VARCHAR2,
                         P_ACTN_NOTE      IN     VARCHAR2,
                         P_CURR_PORT_CD   IN     NUMBER,
                         SSO_APP_USER     IN     VARCHAR2,
                         P_GLOBAL_V_WS_ID IN     VARCHAR2,
                         P_MESSAGE           OUT VARCHAR2)
    IS
        v_code     VARCHAR2(50) := UPPER(TRIM(FUNCTION_CODE));
        v_confirm  VARCHAR2(4000);
        v_mfst     vssl_mfsts%ROWTYPE := open_manifest(P_PAGE_PK);
        v_list     t_bl_list;
        v_none     sea_bl_actn_rpts%ROWTYPE;
        v_count    NUMBER;
        v_rejected VARCHAR2(4000);
    BEGIN
        CHECK_FUNCTION(v_code, P_PAGE_PK, NULL, P_BLS_DOMAIN, P_JOB_ID, P_CLASS_CD, v_confirm);
        IF v_code = 'CD30_BL_CHK_ALL' THEN
            -- PU CHK_ALL_BLS: INCLUDE_FLAG := 1 on every BL of the block (the unsaved action is kept on the page)
            clear_selection;
            APEX_COLLECTION.CREATE_COLLECTION(c_collection);
            FOR r IN (SELECT vb.ROWID rid, vb.* FROM vssl_bls vb
                       WHERE vb.port_cd = v_mfst.port_cd AND vb.mfst_type = v_mfst.mfst_type
                         AND vb.mfst_nbr = v_mfst.mfst_nbr AND vb.mfst_dt = v_mfst.mfst_dt ORDER BY vb.bl_seq) LOOP
                IF domain_matches(P_BLS_DOMAIN, bl_row(v_mfst, ROWIDTOCHAR(r.rid))) THEN
                    APEX_COLLECTION.ADD_MEMBER(p_collection_name => c_collection, p_c001 => ROWIDTOCHAR(r.rid),
                                               p_n001 => r.bl_seq);
                END IF;
            END LOOP;
        ELSIF v_code = 'TRNFR_TO_LEFT' THEN
            -- COMMIT_FORM + PU TRNFR_ALL_SELECTED_BLS: actions ACTN_STA_CD 2 waiting for the head of section (no report
            -- here, spec D7)
            act_on_selected_bls(v_mfst, P_BLS_DOMAIN, P_ACTN_CD, P_ACTN_RSN, P_ACTN_NOTE, v_none, TRUE,
                                P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID, P_MESSAGE);
        ELSIF v_code = 'CONFIRM_TRNFR_TO_LEFT' THEN
            -- PU CONFIRM_TRNFR_TO_LEFT: a BL with a pending action becomes left (2) + left bill; others are listed
            v_list := selected_bls(v_mfst, P_BLS_DOMAIN);
            IF v_list.COUNT = 0 THEN
                FORMS_APX.DISPLAY_ARABIC_ERROR(18, 585);
            END IF;
            FOR i IN 1 .. v_list.COUNT LOOP
                SELECT COUNT(*) INTO v_count FROM sea_bl_actns sba
                 WHERE sba.mfst_port_cd = v_list(i).port_cd AND sba.mfst_type = v_list(i).mfst_type
                   AND sba.mfst_nbr = v_list(i).mfst_nbr AND sba.mfst_dt = v_list(i).mfst_dt
                   AND sba.bl_seq = v_list(i).bl_seq AND sba.actn_sta_cd = 2;
                IF v_count = 0 THEN
                    v_rejected := v_rejected || CASE WHEN v_rejected IS NOT NULL THEN ' , ' END || v_list(i).bl_seq;
                ELSE
                    UPDATE vssl_bls vb SET vb.bl_sta_cd = 2
                     WHERE vb.port_cd = v_list(i).port_cd AND vb.mfst_type = v_list(i).mfst_type
                       AND vb.mfst_nbr = v_list(i).mfst_nbr AND vb.mfst_dt = v_list(i).mfst_dt
                       AND vb.bl_seq = v_list(i).bl_seq;
                    insert_left_bill(v_list(i));
                    add_activity(c_subject_bl, 18, bl_key(v_list(i)), P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
                    UPDATE sea_bl_actns sba SET sba.actn_sta_cd = 3
                     WHERE sba.mfst_port_cd = v_list(i).port_cd AND sba.mfst_type = v_list(i).mfst_type
                       AND sba.mfst_nbr = v_list(i).mfst_nbr AND sba.mfst_dt = v_list(i).mfst_dt
                       AND sba.bl_seq = v_list(i).bl_seq AND sba.actn_sta_cd = 2;
                END IF;
            END LOOP;
            clear_selection;
            P_MESSAGE := FORMS_APX.ARABIC_MESSAGE(18, 159)
                         || CASE WHEN v_rejected IS NOT NULL THEN ' - ' || c_msg_not_approved || v_rejected END;
        ELSE
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_unknown_fun);
        END IF;
    END EXEC_FUNS;

    -- =========================================================================
    -- PACKAGE VERSION   (SELECT SPSS6100.PKG_VERSION FROM dual;)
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
    -- -- APEX-DA: VSSL_MFSTS.MFST_NBR.KEY-LISTVAL / VSSL_BLS_LOV_BUT (LOV form LOV_VSSL_MFSTS) -> Popup LOV
    --    SPSS6100_MANIFEST_NUMBERS (output MFST_DT); KEY-NEXT-ITEM -> DA "MFST_NBR WHEN-VALIDATE-ITEM" (check, Submit
    --    EXECUTE_QUERY).
    -- -- APEX-DA: BLS_DOMAIN.WHEN-VALIDATE-ITEM (SET_REQ_BLS_QRY + QUERY_BLS_TIMER) -> DA Submit BLS_DOMAIN; the grid
    --    SQL filters on P6100_BLS_DOMAIN, ACTIONS_ALLOWED is the display / read-only condition.
    -- -- APEX-DA: SEA_BL_ACTNS.ACTN_CD.KEY-LISTVAL / ACTN_CD2 (LOV form LOV_SEA_ACTN_TYPES) -> Popup LOV
    --    SPSS6100_ACTION_TYPES (output ACTN_DESC); WHEN-VALIDATE-ITEM -> DA "ACTN_CD WHEN-VALIDATE-ITEM".
    -- -- APEX-DA: SEA_BL_ACTN_RPTS.RPT_TYPE_CD.KEY-LISTVAL / RPT_TYPE_CD2 (LOV form LOV_SEA_RPT_TYPES) -> Popup LOV
    --    SPSS6100_REPORT_TYPES (output RPT_TYPE_DESC); WHEN-VALIDATE-ITEM -> DA "RPT_TYPE_CD WHEN-VALIDATE-ITEM".
    -- -- APEX-DA: timers SAVE_TIMER / DSP_TIMER / QUERY_BLS_TIMER / RPT_TIMER -> one page submit (SAVE / BLS_DOMAIN).
END SPSS6100;
/
SHOW ERRORS
