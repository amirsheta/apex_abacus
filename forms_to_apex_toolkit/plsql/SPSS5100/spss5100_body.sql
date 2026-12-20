-- =============================================================================
-- Package body: SPSS5100   (matches spss5100_spec.sql - f345 standard)
-- Source form : SPSS5100.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 002 (2026-12-20)
-- Author      : Claude Code     Created: 2026-12-16
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK (the page commits),
--        parameters named after their binds without I_ / IO_ / O_; page items P<page>_X -> P_X;
--        inside SQL every parameter is qualified with its member name; identifiers <= 30 bytes; no BOOLEAN in SQL.
--        Values of a Popup LOV (port, agent, manifest, owner, BL, request ...) arrive as VARCHAR2 (never TO_NUMBER).
-- Layout: CONSTANTS -> PRIVATE HELPERS -> f345 HELPERS -> BLOCK SEA_DLVY_ORDERS -> BLOCK SEA_DLVY_ITEMS
--         -> FUNCTIONS -> VERSION -> UI LOGIC (comments only).
-- Status: NOT COMPILED.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS5100
AS
    -- ACTIVITY.ADD_ACTIVITY(18, <subject>, <type>, <key>): subject 7 = delivery order, 4 = BL, 1 = manifest
    c_activity_object  CONSTANT NUMBER := 18;
    c_subject_order    CONSTANT NUMBER := 7;
    c_subject_bl       CONSTANT NUMBER := 4;
    c_key_date_format  CONSTANT VARCHAR2(30) := 'YYYY/MM/DD HH24:MI:SS';   -- FORM.PRE-FORM NLS_DATE_FORMAT
    c_agent_user       CONSTANT NUMBER := 3;          -- :PARAMETER.P_USER_TYPE of a shipping agent
    c_storage_area     CONSTANT NUMBER := 2;          -- :PARAMETER.P_DO_ISS_LOC 2 = bonded (storage) area
    c_transfer_voyage  CONSTANT NUMBER := 3;          -- :PARAMETER.P_DO_ISS_LOC 3 = goods of a transfer voyage

    -- Forms texts (verbatim)
    c_msg_no_port       CONSTANT VARCHAR2(200) := 'رمز جمرك غير موجود';
    c_msg_agent_none    CONSTANT VARCHAR2(200) := 'لا يوجد وكيل شحن بهذا الرقم';
    c_msg_transfer_mfst CONSTANT VARCHAR2(200) := 'مانفيست النقل غير موجود';
    c_msg_owner_wrong   CONSTANT VARCHAR2(200) := 'رمز المالك غير صحيح';
    c_msg_bl_attached   CONSTANT VARCHAR2(200) := 'تم ربط البوليصة من قبل على اذن تسليم رقم ';
    c_msg_bl_partial    CONSTANT VARCHAR2(200) := 'هذه البوليصة لم تصل كليا ولا يمكن ربطها على إذن التسليم';
    c_msg_bl_waiting    CONSTANT VARCHAR2(200) := 'هذه البوليصة فى حالة انتظار اجراءات ولا يمكن ربطها على إذن التسليم';
    c_msg_out_attached  CONSTANT VARCHAR2(200) := 'طلب الإخراج تم ربطه على إذن تسليم آخر برقم ';
    c_msg_other_bls     CONSTANT VARCHAR2(300) := ' يوجد بالحاويات بوالص لنفس المالك يجب ربطها بالأذن - هل تريد ربط هذه البوالص اَلياً...؟ رقم البوليصة ';
    c_msg_no_insert     CONSTANT VARCHAR2(200) := 'ليس لديك صلاحية الادخال ';
    c_msg_no_update     CONSTANT VARCHAR2(200) := 'ليس لديك صلاحية التعديل';
    c_msg_no_delete     CONSTANT VARCHAR2(200) := 'ليس لديك صلاحية الحذف';
    -- APEX-only texts (Forms: a disabled function, a silent FORM_TRIGGER_FAILURE, a report) - review at UAT
    c_msg_no_record     CONSTANT VARCHAR2(200) := 'لا يوجد إذن تسليم مفتوح، احفظ الإذن أو اختره أولاً';
    c_msg_fun_disabled  CONSTANT VARCHAR2(200) := 'هذه الوظيفة غير متاحة في الحالة الحالية';
    c_msg_report        CONSTANT VARCHAR2(200) := 'تقرير إذن التسليم لم يحول بعد إلى APEX';
    c_msg_query_only    CONSTANT VARCHAR2(200) := 'لا يمكن تعديل هذا الإذن في حالته الحالية';
    c_msg_done          CONSTANT VARCHAR2(200) := 'تم التنفيذ بنجاح';
    c_msg_out_req_dt    CONSTANT VARCHAR2(200) := 'اختر طلب الإخراج من القائمة ليظهر تاريخه';

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================

    -- ACTIVITY.ADD_ACTIVITY of CIC_LIB.pld -> ACTIVITY_DB with the f345 items (as SPSS7200)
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

    -- the open delivery order (P0_PAGE_PK); NULL row when none
    FUNCTION order_row (p_page_pk IN VARCHAR2) RETURN sea_dlvy_orders%ROWTYPE
    IS
        v_row sea_dlvy_orders%ROWTYPE;
    BEGIN
        IF p_page_pk IS NOT NULL THEN
            SELECT sdo.* INTO v_row FROM sea_dlvy_orders sdo
             WHERE sdo.ROWID = CHARTOROWID(FORMS_APX.ROWID_FROM_URL(p_page_pk));
        END IF;
        RETURN v_row;
    EXCEPTION
        WHEN NO_DATA_FOUND OR VALUE_ERROR OR SYS_INVALID_ROWID THEN
            RETURN v_row;
    END order_row;

    FUNCTION open_order (p_page_pk IN VARCHAR2) RETURN sea_dlvy_orders%ROWTYPE
    IS
        v_row sea_dlvy_orders%ROWTYPE := order_row(p_page_pk);
    BEGIN
        IF v_row.do_nbr IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_record);
        END IF;
        RETURN v_row;
    END open_order;

    -- PKEY := PORT_CD || '!' || SHPG_AGNT_NBR || '!' || DO_NBR || '!' || DO_ISS_DT
    FUNCTION order_key (p_port_cd IN NUMBER, p_agent IN NUMBER, p_do_nbr IN NUMBER, p_do_dt IN DATE) RETURN VARCHAR2
    IS
    BEGIN
        RETURN p_port_cd || '!' || p_agent || '!' || p_do_nbr || '!' || TO_CHAR(p_do_dt, c_key_date_format);
    END order_key;

    FUNCTION in_list (p_list IN VARCHAR2, p_code IN VARCHAR2) RETURN BOOLEAN
    IS
    BEGIN
        RETURN INSTR(',' || p_list || ',', ',' || p_code || ',') > 0;
    END in_list;

    -- SC_PORT_SETTING value (NULL when there is none)
    FUNCTION port_setting (p_var_name IN VARCHAR2, p_sysobj_id IN NUMBER) RETURN VARCHAR2
    IS
        v_value sc_port_setting.var_value%TYPE;
    BEGIN
        SELECT MIN(sps.var_value) INTO v_value FROM sc_port_setting sps
         WHERE sps.sysobj_id = p_sysobj_id AND sps.var_name = p_var_name;
        RETURN v_value;
    END port_setting;

    -- "VAR_EDI_START_DATE <> 'NULL' AND TO_CHAR(HIJDATE.CUR_HIJ_DATE,'RRRR-MM-MI') > VAR_EDI_START_DATE"
    FUNCTION edi_started RETURN BOOLEAN
    IS
        v_start VARCHAR2(200) := port_setting('EDI_START_DATE', 999);
    BEGIN
        RETURN v_start IS NOT NULL AND TO_CHAR(FORMS_APX.CUR_HIJ_DATE, 'RRRR-MM-MI') > v_start;
    END edi_started;

    -- PU CHK_DLVY_ITEMS_EXIST
    FUNCTION items_exist (p_sdo IN sea_dlvy_orders%ROWTYPE) RETURN BOOLEAN
    IS
        v_cnt NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_cnt FROM sea_dlvy_items sdi
         WHERE sdi.port_cd = p_sdo.port_cd AND sdi.shpg_agnt_nbr = p_sdo.shpg_agnt_nbr
           AND sdi.do_nbr = p_sdo.do_nbr AND sdi.do_iss_dt = p_sdo.do_iss_dt;
        RETURN v_cnt > 0;
    END items_exist;

    -- DLVY_EDI_ACTIVITY of SET_ALWD_DLVY_OPRTNS / ADJ_FUNS / KEY-DELREC: the last insert activity is the EDI one (12)
    FUNCTION edi_activity (p_sdo IN sea_dlvy_orders%ROWTYPE) RETURN BOOLEAN
    IS
        v_key VARCHAR2(200) := order_key(p_sdo.port_cd, p_sdo.shpg_agnt_nbr, p_sdo.do_nbr, p_sdo.do_iss_dt);
        v_cnt NUMBER;
    BEGIN
        SELECT COUNT(1) INTO v_cnt FROM dual
         WHERE EXISTS (SELECT 1 FROM activity_transactions act
                        WHERE act.sysobj_id = 18 AND act.subj_code = 7 AND act.actvy_type = 12 AND act.actvy_sub_id = v_key
                          AND act.actvy_date = (SELECT MAX(act2.actvy_date) FROM activity_transactions act2
                                                 WHERE act2.sysobj_id = 18 AND act2.subj_code = 7
                                                   AND act2.actvy_type IN (1, 12) AND act2.actvy_sub_id = v_key));
        RETURN v_cnt > 0;
    END edi_activity;

    -- the port of the vessel manifest: PORT_CD, MFST_PORT_CD for the transfer voyage (P_DO_ISS_LOC 3)
    FUNCTION vessel_port (p_sdo IN sea_dlvy_orders%ROWTYPE, p_do_iss_loc IN NUMBER) RETURN NUMBER
    IS
    BEGIN
        RETURN CASE WHEN p_do_iss_loc = c_transfer_voyage THEN p_sdo.mfst_port_cd ELSE p_sdo.port_cd END;
    END vessel_port;

    -- SET_ALWD_DLVY_OPRTNS: the header is query only
    FUNCTION header_query_only (p_sdo IN sea_dlvy_orders%ROWTYPE, p_usr_type IN NUMBER) RETURN BOOLEAN
    IS
    BEGIN
        IF p_sdo.do_nbr IS NULL THEN
            RETURN FALSE;
        END IF;
        RETURN items_exist(p_sdo) OR p_sdo.do_sta_cd = 5 OR p_sdo.edi_sta_cd = 4
               OR (p_usr_type = c_agent_user AND edi_activity(p_sdo));
    END header_query_only;

    -- SET_ALWD_DLVY_OPRTNS: SEA_DLVY_ITEMS query only
    FUNCTION items_query_only (p_sdo IN sea_dlvy_orders%ROWTYPE, p_usr_type IN NUMBER) RETURN BOOLEAN
    IS
    BEGIN
        RETURN (p_sdo.do_sta_cd = 4 AND items_exist(p_sdo)) OR p_sdo.do_sta_cd = 5 OR p_sdo.edi_sta_cd = 4
               OR (p_usr_type = c_agent_user AND edi_activity(p_sdo));
    END items_query_only;

    -- PU UPDT_BL_STATUS (ATTCH_FLAG TRUE = attach: BL 4 / 24, items 2; FALSE = detach: BL 1 / 21, items 1)
    PROCEDURE update_bl_status (p_sdo          IN sea_dlvy_orders%ROWTYPE,
                                p_bl_seq       IN NUMBER,
                                p_attach       IN BOOLEAN,
                                p_do_iss_loc   IN NUMBER,
                                p_curr_port_cd IN NUMBER,
                                p_user_id      IN VARCHAR2,
                                p_ws_id        IN VARCHAR2)
    IS
        v_bl_sta   NUMBER;
        v_item_sta NUMBER;
        v_key      VARCHAR2(200) := p_sdo.mfst_port_cd || '!' || p_sdo.mfst_type || '!' || p_sdo.mfst_nbr || '!'
                                    || TO_CHAR(p_sdo.mfst_dt, c_key_date_format) || '!' || p_bl_seq;
    BEGIN
        IF p_attach THEN
            v_bl_sta := CASE WHEN p_do_iss_loc = c_transfer_voyage THEN 24 ELSE 4 END;
            v_item_sta := 2;
            add_activity(c_subject_bl, 7, v_key, p_curr_port_cd, p_user_id, p_ws_id);
        ELSE
            v_bl_sta := CASE WHEN p_do_iss_loc = c_transfer_voyage THEN 21 ELSE 1 END;
            v_item_sta := 1;
            add_activity(c_subject_bl, 8, v_key, p_curr_port_cd, p_user_id, p_ws_id);
        END IF;
        UPDATE vssl_bls vb SET vb.bl_sta_cd = v_bl_sta
         WHERE vb.port_cd = p_sdo.mfst_port_cd AND vb.mfst_type = p_sdo.mfst_type AND vb.mfst_nbr = p_sdo.mfst_nbr
           AND vb.mfst_dt = p_sdo.mfst_dt AND vb.bl_seq = p_bl_seq;
        UPDATE vssl_bl_items vbi SET vbi.qty_balc = 0, vbi.wt_balc = 0, vbi.item_sta_cd = v_item_sta
         WHERE vbi.port_cd = p_sdo.mfst_port_cd AND vbi.mfst_type = p_sdo.mfst_type AND vbi.mfst_nbr = p_sdo.mfst_nbr
           AND vbi.mfst_dt = p_sdo.mfst_dt AND vbi.bl_seq = p_bl_seq;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 176);
    END update_bl_status;

    -- PU GET_NEXT_DI_SEQ
    FUNCTION next_item_seq (p_sdo IN sea_dlvy_orders%ROWTYPE) RETURN NUMBER
    IS
        v_seq NUMBER;
    BEGIN
        SELECT NVL(MAX(sdi.prcsd_item_seq), 0) + 1 INTO v_seq FROM sea_dlvy_items sdi
         WHERE sdi.port_cd = p_sdo.port_cd AND sdi.shpg_agnt_nbr = p_sdo.shpg_agnt_nbr
           AND sdi.do_nbr = p_sdo.do_nbr AND sdi.do_iss_dt = p_sdo.do_iss_dt;
        RETURN v_seq;
    END next_item_seq;

    -- PU ATTCH_BL_ITEMS: every item of the BL becomes a delivery item (quantity / weight = actual), then UPDT_BL_STATUS
    PROCEDURE attach_bl_items (p_sdo          IN sea_dlvy_orders%ROWTYPE,
                               p_port_cd      IN NUMBER,
                               p_mfst_type    IN NUMBER,
                               p_mfst_nbr     IN NUMBER,
                               p_mfst_dt      IN DATE,
                               p_bl_seq       IN NUMBER,
                               p_do_iss_loc   IN NUMBER,
                               p_curr_port_cd IN NUMBER,
                               p_user_id      IN VARCHAR2,
                               p_ws_id        IN VARCHAR2)
    IS
        v_found BOOLEAN := FALSE;
        v_seq   NUMBER;
    BEGIN
        FOR r IN (SELECT vbi.* FROM vssl_bl_items vbi
                   WHERE vbi.port_cd = p_port_cd AND vbi.mfst_type = p_mfst_type AND vbi.mfst_nbr = p_mfst_nbr
                     AND vbi.mfst_dt = p_mfst_dt AND vbi.bl_seq = p_bl_seq) LOOP
            v_found := TRUE;
            v_seq := next_item_seq(p_sdo);
            INSERT INTO sea_dlvy_items (port_cd, shpg_agnt_nbr, do_nbr, do_iss_dt, prcsd_item_seq, mfst_port_cd, mfst_type,
                                        mfst_nbr, mfst_dt, bl_seq, item_seq, dlvrd_qty, dlvrd_wt, exit_req_nbr, exit_req_dt,
                                        out_item_seq)
            VALUES (p_sdo.port_cd, p_sdo.shpg_agnt_nbr, p_sdo.do_nbr, p_sdo.do_iss_dt, v_seq, r.port_cd, r.mfst_type,
                    r.mfst_nbr, r.mfst_dt, r.bl_seq, r.item_seq, r.actl_qty, r.actl_wgt, NULL, NULL, NULL);
        END LOOP;
        IF v_found THEN
            update_bl_status(p_sdo, p_bl_seq, TRUE, p_do_iss_loc, p_curr_port_cd, p_user_id, p_ws_id);
        ELSE
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 172);
        END IF;
    END attach_bl_items;

    -- PU ATTACH_BA_OUT_ITEMS: every item of the out request (BA_OUT_ITEMS -> its stored item) becomes a delivery item
    PROCEDURE attach_out_items (p_sdo IN sea_dlvy_orders%ROWTYPE, p_out_req_nbr IN NUMBER, p_out_req_dt IN DATE)
    IS
        v_sri ba_strg_req_items%ROWTYPE;
        v_seq NUMBER;
    BEGIN
        DELETE sea_dlvy_items sdi                                         -- PU DETACH_BA_OUT_ITEMS
         WHERE sdi.port_cd = p_sdo.port_cd AND sdi.shpg_agnt_nbr = p_sdo.shpg_agnt_nbr AND sdi.do_nbr = p_sdo.do_nbr
           AND sdi.do_iss_dt = p_sdo.do_iss_dt AND sdi.exit_req_nbr = p_out_req_nbr AND sdi.exit_req_dt = p_out_req_dt;
        FOR r IN (SELECT oi.* FROM ba_out_items oi
                   WHERE oi.port_cd = p_sdo.port_cd AND oi.out_req_nbr = p_out_req_nbr AND oi.out_req_dt = p_out_req_dt) LOOP
            SELECT sri.* INTO v_sri FROM ba_strg_req_items sri
             WHERE sri.port_cd = r.port_cd AND sri.strg_req_nbr = r.strg_req_nbr AND sri.strg_req_dt = r.strg_req_dt
               AND sri.strd_item_seq = r.strd_item_seq;
            v_seq := next_item_seq(p_sdo);
            INSERT INTO sea_dlvy_items (port_cd, shpg_agnt_nbr, do_nbr, do_iss_dt, prcsd_item_seq, mfst_port_cd, mfst_type,
                                        mfst_nbr, mfst_dt, bl_seq, item_seq, dlvrd_qty, dlvrd_wt, exit_req_nbr, exit_req_dt,
                                        out_item_seq)
            VALUES (p_sdo.port_cd, p_sdo.shpg_agnt_nbr, p_sdo.do_nbr, p_sdo.do_iss_dt, v_seq, v_sri.port_cd, v_sri.mfst_type,
                    v_sri.mfst_nbr, v_sri.mfst_dt, v_sri.bl_seq, v_sri.bl_item_seq, r.out_pkgs_qty, r.out_pkgs_wgt,
                    r.out_req_nbr, r.out_req_dt, r.out_item_seq);
        END LOOP;
    END attach_out_items;

    -- PU CHECK_VAR_VALUE + CHECK_OTHERS_BLL_IN_CNTNR: open BLs (status 1) of the same owner / agent in the containers
    -- of the order's items; returns their BL_SEQ list (',' separated), attaches them when p_attach is TRUE
    FUNCTION other_bls_in_containers (p_sdo          IN sea_dlvy_orders%ROWTYPE,
                                      p_attach       IN BOOLEAN,
                                      p_do_iss_loc   IN NUMBER,
                                      p_curr_port_cd IN NUMBER,
                                      p_user_id      IN VARCHAR2,
                                      p_ws_id        IN VARCHAR2) RETURN VARCHAR2
    IS
        v_all_shipments VARCHAR2(10) := NVL(port_setting('DO_LCL_CHK_OTHR_BL', 18), 'Y');
        v_list          VARCHAR2(4000);
    BEGIN
        FOR c IN (SELECT DISTINCT sdi.port_cd, sdi.shpg_agnt_nbr, vbi.cntnr_seq, sdo.owner_nbr, vbi.mfst_type, vbi.mfst_nbr,
                                  vbi.mfst_dt
                    FROM sea_dlvy_items sdi, sea_dlvy_orders sdo, vssl_bl_items vbi, vssl_cntnrs vcs
                   WHERE sdo.port_cd = p_sdo.port_cd AND sdo.shpg_agnt_nbr = p_sdo.shpg_agnt_nbr AND sdo.do_nbr = p_sdo.do_nbr
                     AND sdo.do_iss_dt = p_sdo.do_iss_dt AND sdi.port_cd = sdo.port_cd
                     AND sdi.shpg_agnt_nbr = sdo.shpg_agnt_nbr AND sdi.do_nbr = sdo.do_nbr AND sdi.do_iss_dt = sdo.do_iss_dt
                     AND vbi.port_cd = sdi.mfst_port_cd AND vbi.mfst_type = sdi.mfst_type AND vbi.mfst_nbr = sdi.mfst_nbr
                     AND vbi.mfst_dt = sdi.mfst_dt AND vbi.bl_seq = sdi.bl_seq AND vbi.item_seq = sdi.item_seq
                     AND vbi.cntnr_seq IS NOT NULL
                     AND vcs.port_cd = vbi.port_cd AND vcs.mfst_type = vbi.mfst_type AND vcs.mfst_nbr = vbi.mfst_nbr
                     AND vcs.mfst_dt = vbi.mfst_dt AND vcs.cntnr_seq = vbi.cntnr_seq
                     AND ((vcs.shpmt_type_cd <> 2 AND v_all_shipments = 'N') OR v_all_shipments = 'Y')) LOOP
            FOR b IN (SELECT DISTINCT vb.bl_seq FROM vssl_bl_items vbi, vssl_bls vb
                       WHERE vb.port_cd = c.port_cd AND vb.mfst_type = c.mfst_type AND vb.mfst_nbr = c.mfst_nbr
                         AND vb.mfst_dt = c.mfst_dt AND vb.owner_nbr = c.owner_nbr AND vb.shpg_agnt_nbr = c.shpg_agnt_nbr
                         AND vb.bl_sta_cd = 1 AND vbi.cntnr_seq = c.cntnr_seq AND vbi.port_cd = vb.port_cd
                         AND vbi.mfst_type = vb.mfst_type AND vbi.mfst_nbr = vb.mfst_nbr AND vbi.mfst_dt = vb.mfst_dt
                         AND vbi.bl_seq = vb.bl_seq) LOOP
                v_list := v_list || CASE WHEN v_list IS NOT NULL THEN ',' END || b.bl_seq;
                IF p_attach THEN
                    attach_bl_items(p_sdo, c.port_cd, c.mfst_type, c.mfst_nbr, c.mfst_dt, b.bl_seq, p_do_iss_loc,
                                    p_curr_port_cd, p_user_id, p_ws_id);
                END IF;
            END LOOP;
        END LOOP;
        RETURN v_list;
    END other_bls_in_containers;

    -- PU DEL_NON_PAID_DCLTN_STRGS
    PROCEDURE delete_unpaid_storages (p_port_cd IN NUMBER, p_dcltn_isn IN NUMBER)
    IS
        v_date DATE;
    BEGIN
        FOR i IN (SELECT ds.* FROM dcltn_strgs ds WHERE ds.port_cd = p_port_cd AND ds.dcltn_isn = p_dcltn_isn) LOOP
            IF strg.chk_strg_pay_stat(p_port_cd, p_dcltn_isn, i.strg_seq, i.pmnt_type, v_date) = 0 THEN
                DELETE dcltn_dlvy_strgs dds
                 WHERE dds.port_cd = p_port_cd AND dds.dcltn_isn = p_dcltn_isn AND dds.strg_seq = i.strg_seq;
                DELETE dcltn_strgs ds
                 WHERE ds.port_cd = p_port_cd AND ds.dcltn_isn = p_dcltn_isn AND ds.strg_seq = i.strg_seq;
            END IF;
        END LOOP;
    END delete_unpaid_storages;

    -- PU CHNG_DO_STATUS (Forms commits with :GLOBAL.NO_UPDATE = 1: PRE-UPDATE skips its own activity)
    PROCEDURE change_status (p_sdo           IN sea_dlvy_orders%ROWTYPE,
                             p_new_status    IN NUMBER,
                             p_cancel_accept IN BOOLEAN,
                             p_curr_port_cd  IN NUMBER,
                             p_user_id       IN VARCHAR2,
                             p_ws_id         IN VARCHAR2)
    IS
        v_type NUMBER;
    BEGIN
        IF NOT items_exist(p_sdo) THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 425);
        END IF;
        v_type := CASE p_new_status WHEN 2 THEN CASE WHEN p_cancel_accept THEN 7 ELSE 4 END
                                    WHEN 3 THEN 5 WHEN 4 THEN 6 END;
        add_activity(c_subject_order, v_type, order_key(p_sdo.port_cd, p_sdo.shpg_agnt_nbr, p_sdo.do_nbr, p_sdo.do_iss_dt),
                     p_curr_port_cd, p_user_id, p_ws_id);
        IF p_sdo.edi_account_id IS NOT NULL THEN
            sea_shpmt.enable_deoame;                                     -- PRE-UPDATE
        END IF;
        UPDATE sea_dlvy_orders sdo SET sdo.do_sta_cd = p_new_status
         WHERE sdo.port_cd = p_sdo.port_cd AND sdo.shpg_agnt_nbr = p_sdo.shpg_agnt_nbr AND sdo.do_nbr = p_sdo.do_nbr
           AND sdo.do_iss_dt = p_sdo.do_iss_dt;
    END change_status;

    -- SEA_DLVY_ORDERS.PRE-UPDATE (:GLOBAL.NO_UPDATE <> 1): EDI start check 18-406 / 407, ENABLE_DEOAME of an EDI order,
    -- ACTIVITY 18-7-2. Called by PRE_UPDATE (page SAVE) and by the declaration functions, whose Forms COMMIT fires it
    -- (review 2026-12-20: the functions updated the order without it)
    PROCEDURE order_pre_update (p_sdo             IN sea_dlvy_orders%ROWTYPE,
                                p_port_cntrctr_cd IN VARCHAR2,
                                p_dschrg_area_cd  IN VARCHAR2,
                                p_curr_port_cd    IN NUMBER,
                                p_user_id         IN VARCHAR2,
                                p_ws_id           IN VARCHAR2)
    IS
    BEGIN
        IF edi_started THEN
            IF p_port_cntrctr_cd IS NULL THEN
                FORMS_APX.DISPLAY_ARABIC_ERROR(18, 406);
            END IF;
            IF p_dschrg_area_cd IS NULL THEN
                FORMS_APX.DISPLAY_ARABIC_ERROR(18, 407);
            END IF;
        END IF;
        IF p_sdo.edi_account_id IS NOT NULL THEN
            sea_shpmt.enable_deoame;
        END IF;
        add_activity(c_subject_order, 2, order_key(p_sdo.port_cd, p_sdo.shpg_agnt_nbr, p_sdo.do_nbr, p_sdo.do_iss_dt),
                     p_curr_port_cd, p_user_id, p_ws_id);
    END order_pre_update;

    -- PU ADJ_FUNS: allowed side-menu functions (',' separated, f345 Page Functions)
    FUNCTION allowed_functions (p_sdo IN sea_dlvy_orders%ROWTYPE, p_usr_type IN NUMBER) RETURN VARCHAR2
    IS
        v_on      VARCHAR2(400) := ',CD5_TRNFR2REVIEW,CD10_REJECT_DO,CD15_ACCEPT_DO,CD20_CANCEL_ACCEPT,PRINT_DO,'
                                   || 'DISCNCT_LAST_DCLTN,';
        v_dcl_sta NUMBER;
        PROCEDURE fun (p_code IN VARCHAR2, p_enable IN BOOLEAN)
        IS
        BEGIN
            v_on := REPLACE(v_on, ',' || p_code || ',', ',');
            IF p_enable THEN
                v_on := v_on || p_code || ',';
            END IF;
        END fun;
    BEGIN
        IF p_sdo.do_nbr IS NULL THEN
            RETURN NULL;
        END IF;
        IF p_usr_type = c_agent_user AND edi_activity(p_sdo) THEN
            RETURN 'PRINT_DO,DISCNCT_LAST_DCLTN';     -- TMPLT.ENABLE_ALL_FUNS minus the six functions, RETURN (spec D8)
        END IF;
        IF p_sdo.do_sta_cd = 1 THEN
            fun('CD5_TRNFR2REVIEW', FALSE); fun('CD10_REJECT_DO', FALSE); fun('CD20_CANCEL_ACCEPT', FALSE);
        ELSIF p_sdo.do_sta_cd = 2 THEN
            fun('CD5_TRNFR2REVIEW', FALSE); fun('CD20_CANCEL_ACCEPT', FALSE);
        ELSIF p_sdo.do_sta_cd = 3 THEN
            fun('CD10_REJECT_DO', FALSE); fun('CD15_ACCEPT_DO', FALSE); fun('CD20_CANCEL_ACCEPT', FALSE);
        ELSIF p_sdo.do_sta_cd = 4 THEN
            fun('CD5_TRNFR2REVIEW', FALSE); fun('CD10_REJECT_DO', FALSE); fun('CD15_ACCEPT_DO', FALSE);
            fun('CD20_CANCEL_ACCEPT', FALSE);
            IF p_sdo.dcltn_isn IS NULL AND p_sdo.last_dcltn_isn IS NULL THEN
                fun('CD20_CANCEL_ACCEPT', TRUE);
            ELSIF p_sdo.dcltn_isn IS NOT NULL AND NVL(p_usr_type, 0) <> c_agent_user THEN
                SELECT MIN(d.dcltn_sta_cd) INTO v_dcl_sta FROM declarations d
                 WHERE d.port_cd = p_sdo.port_cd AND d.dcltn_isn = p_sdo.dcltn_isn;
                fun('DISCNCT_DO_DCLTN', v_dcl_sta = 7);
            ELSIF p_sdo.dcltn_isn IS NULL AND p_sdo.last_dcltn_isn IS NOT NULL THEN
                fun('CD20_CANCEL_ACCEPT', TRUE);
                SELECT MIN(d.dcltn_sta_cd) INTO v_dcl_sta FROM declarations d WHERE d.dcltn_isn = p_sdo.last_dcltn_isn;
                fun('RECNCT_DO_DCLTN', v_dcl_sta = 7);
            END IF;
        END IF;
        fun('DISCNCT_LAST_DCLTN', p_sdo.last_dcltn_isn IS NOT NULL);
        IF p_sdo.do_sta_cd = 5 OR p_sdo.edi_sta_cd = 4 THEN
            RETURN NULL;                                                 -- TMPLT.DISABLE_ALL_FUNS
        END IF;
        RETURN TRIM(BOTH ',' FROM v_on);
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
        SELECT COUNT(*) INTO v_cnt FROM sea_dlvy_orders sdo WHERE sdo.ROWID = CHARTOROWID(P0_PAGE_PK_CHECK.P_PAGE_PK);
        IF v_cnt = 0 THEN
            P_PAGE_PK := NULL;
        END IF;
    EXCEPTION
        WHEN OTHERS THEN   -- not a ROWID (ORA-01410)
            P_PAGE_PK := NULL;
    END P0_PAGE_PK_CHECK;

    -- =========================================================================
    -- BLOCK SEA_DLVY_ORDERS
    -- =========================================================================
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_DO_PORT_CD    IN     VARCHAR2,
                                      P_DO_SHPG_AGNT  IN     VARCHAR2,
                                      P_DO_NBR        IN     VARCHAR2,
                                      P_DO_DT         IN     VARCHAR2,
                                      P_PAGE_PK       IN OUT VARCHAR2)
    IS
        v_dt DATE := FORMS_APX.HIJRI_TEXT_TO_DATE(P_DO_DT);
    BEGIN
        IF P_PAGE_PK IS NOT NULL OR P_DO_SHPG_AGNT IS NULL OR P_DO_NBR IS NULL OR v_dt IS NULL THEN
            RETURN;
        END IF;
        SELECT MIN(ROWIDTOCHAR(sdo.ROWID)) INTO WHEN_NEW_FORM_INSTANCE.P_PAGE_PK FROM sea_dlvy_orders sdo
         WHERE sdo.port_cd = WHEN_NEW_FORM_INSTANCE.P_DO_PORT_CD AND sdo.shpg_agnt_nbr = WHEN_NEW_FORM_INSTANCE.P_DO_SHPG_AGNT
           AND sdo.do_nbr = WHEN_NEW_FORM_INSTANCE.P_DO_NBR AND sdo.do_iss_dt = v_dt;
    END WHEN_NEW_FORM_INSTANCE;

    FUNCTION ISSUE_LOCATION (P_PAGE_PK IN VARCHAR2, P_DO_ISS_LOC IN VARCHAR2)
       RETURN NUMBER
    IS
        v_sdo sea_dlvy_orders%ROWTYPE;
    BEGIN
        IF NVL(TRIM(P_DO_ISS_LOC), '0') <> '0' THEN
            RETURN TRIM(P_DO_ISS_LOC);
        END IF;
        v_sdo := order_row(P_PAGE_PK);                -- P_DO_ISS_LOC 0: the location of the caller's order
        RETURN NVL(v_sdo.do_iss_loc_cd, 1);
    END ISSUE_LOCATION;

    PROCEDURE WHEN_CREATE_RECORD (P_CURR_PORT_CD      IN     NUMBER,
                                  V_USR_TYPE          IN     NUMBER,
                                  APP_P_SHPG_AGNT_NBR IN     NUMBER,
                                  P_ISSUE_LOCATION    IN     NUMBER,
                                  P_PORT_CD              OUT VARCHAR2,
                                  P_PORT_NAME            OUT VARCHAR2,
                                  P_DO_ISS_LOC_CD        OUT NUMBER,
                                  P_MFST_PORT_CD         OUT VARCHAR2,
                                  P_VSSL_PORT_NAME       OUT VARCHAR2,
                                  P_SHPG_AGNT_NBR        OUT VARCHAR2,
                                  P_AGNT_ARBC_NAME       OUT VARCHAR2,
                                  P_DO_STA_CD            OUT NUMBER)
    IS
    BEGIN
        P_DO_ISS_LOC_CD := P_ISSUE_LOCATION;
        IF NVL(P_CURR_PORT_CD, 99) <> 99 THEN                  -- FILL_PORT_FLDS
            P_PORT_CD := P_CURR_PORT_CD;
            SELECT MIN(sdp.port_name) INTO WHEN_CREATE_RECORD.P_PORT_NAME FROM sd_ports sdp WHERE sdp.port_cd = WHEN_CREATE_RECORD.P_CURR_PORT_CD;
        END IF;
        IF NVL(P_ISSUE_LOCATION, 1) <> c_transfer_voyage THEN   -- MFST_PORT_CD := P_CURR_PORT_CD
            P_MFST_PORT_CD := P_CURR_PORT_CD;
            P_VSSL_PORT_NAME := P_PORT_NAME;
        END IF;
        IF V_USR_TYPE = c_agent_user AND APP_P_SHPG_AGNT_NBR IS NOT NULL THEN
            P_SHPG_AGNT_NBR := APP_P_SHPG_AGNT_NBR;
            SELECT MIN(shag.agnt_arbc_name) INTO WHEN_CREATE_RECORD.P_AGNT_ARBC_NAME FROM shpg_agnts shag
             WHERE shag.shpg_agnt_nbr = WHEN_CREATE_RECORD.APP_P_SHPG_AGNT_NBR;
        END IF;
        P_DO_STA_CD := 2;                                        -- SET_ALWD_DLVY_OPRTNS ELSE branch (spec D5)
    END WHEN_CREATE_RECORD;

    PROCEDURE POST_QUERY (P_PAGE_PK                 IN     VARCHAR2,
                          P_PORT_NAME                  OUT VARCHAR2,
                          P_AGNT_ARBC_NAME             OUT VARCHAR2,
                          P_VSSL_PORT_NAME             OUT VARCHAR2,
                          P_UB_VYG_NBR                 OUT VARCHAR2,
                          P_UB_VYG_DT                  OUT VARCHAR2,
                          P_VYG_ARVL_DT                OUT VARCHAR2,
                          P_VYG_UNLD_DT                OUT VARCHAR2,
                          P_VM_SHIP_CD                 OUT NUMBER,
                          P_VSSL_ARBC_NAME             OUT VARCHAR2,
                          P_VM_VYG_NBR                 OUT VARCHAR2,
                          P_VM_ARRVL_DT                OUT VARCHAR2,
                          P_VM_UNLD_DT                 OUT VARCHAR2,
                          P_VM_SHPG_AGNT_NBR           OUT NUMBER,
                          P_OWNER_NAME                 OUT VARCHAR2,
                          P_DCLTN_NBR                  OUT NUMBER,
                          P_DCLTN_DT                   OUT VARCHAR2,
                          P_DCLTN_STA_CD               OUT NUMBER,
                          P_DCLTN_STA_DESC             OUT VARCHAR2,
                          P_LIC_NBR                    OUT NUMBER,
                          P_BRKR_NAME                  OUT VARCHAR2,
                          P_L_SD_STATS_NBR             OUT NUMBER,
                          P_L_SD_STATS_DT              OUT VARCHAR2,
                          P_L_SD_STATS_STATUS          OUT NUMBER,
                          P_L_SD_LIC_NBR               OUT NUMBER,
                          P_L_BKM_SD_BRKR_NAME         OUT VARCHAR2,
                          P_L_PC_PORT_CNTRCTR_ANAME    OUT VARCHAR2,
                          P_L_DA_DSCHRG_AREA_ANAME     OUT VARCHAR2)
    IS
        v_sdo sea_dlvy_orders%ROWTYPE := order_row(P_PAGE_PK);
    BEGIN
        IF v_sdo.do_nbr IS NULL THEN
            RETURN;
        END IF;
        SELECT MIN(sdp.port_name) INTO POST_QUERY.P_PORT_NAME FROM sd_ports sdp WHERE sdp.port_cd = v_sdo.port_cd;          -- SD3
        SELECT MIN(shag.agnt_arbc_name) INTO POST_QUERY.P_AGNT_ARBC_NAME FROM shpg_agnts shag
         WHERE shag.shpg_agnt_nbr = v_sdo.shpg_agnt_nbr;                                                          -- SDO_S
        SELECT MIN(sdp.port_name) INTO POST_QUERY.P_VSSL_PORT_NAME FROM sd_ports sdp WHERE sdp.port_cd = v_sdo.mfst_port_cd;
        IF v_sdo.vyg_mfst_nbr IS NOT NULL THEN                    -- POST-QUERY of P_DO_ISS_LOC 3 + CGFK SDO_T
            FOR t IN (SELECT tvm.vyg_nbr, tvm.vyg_dt, stl.vyg_arvl_dt, stl.vyg_unld_dt
                        FROM shpmts_trnfr_mfsts tvm, shpmts_trnfr_letrs stl
                       WHERE tvm.srce_port_cd = v_sdo.mfst_port_cd AND tvm.vyg_mfst_nbr = v_sdo.vyg_mfst_nbr
                         AND tvm.vyg_mfst_dt = v_sdo.vyg_mfst_dt AND stl.srce_port_cd (+) = tvm.srce_port_cd
                         AND stl.vyg_nbr (+) = tvm.vyg_nbr AND stl.vyg_dt (+) = tvm.vyg_dt) LOOP
                P_UB_VYG_NBR := t.vyg_nbr;
                P_UB_VYG_DT := FORMS_APX.HIJRI_TEXT(t.vyg_dt);
                P_VYG_ARVL_DT := FORMS_APX.HIJRI_TEXT(t.vyg_arvl_dt);
                P_VYG_UNLD_DT := FORMS_APX.HIJRI_TEXT(t.vyg_unld_dt);
            END LOOP;
        END IF;
        FOR m IN (SELECT vm.ship_cd, vm.vyg_nbr, vm.arrvl_dt, vm.unld_dt, vm.shpg_agnt_nbr, shp.vssl_arbc_name      -- SDO_V
                    FROM vssl_mfsts vm, ships shp
                   WHERE vm.port_cd = v_sdo.mfst_port_cd AND vm.mfst_type = v_sdo.mfst_type AND vm.mfst_nbr = v_sdo.mfst_nbr
                     AND vm.mfst_dt = v_sdo.mfst_dt AND shp.port_cd (+) = vm.port_cd AND shp.ship_cd (+) = vm.ship_cd) LOOP
            P_VM_SHIP_CD := m.ship_cd;
            P_VM_VYG_NBR := m.vyg_nbr;
            P_VM_ARRVL_DT := FORMS_APX.HIJRI_TEXT(m.arrvl_dt);
            P_VM_UNLD_DT := FORMS_APX.HIJRI_TEXT(m.unld_dt);
            P_VM_SHPG_AGNT_NBR := m.shpg_agnt_nbr;
            P_VSSL_ARBC_NAME := m.vssl_arbc_name;
        END LOOP;
        SELECT MIN(bo.owner_name) INTO POST_QUERY.P_OWNER_NAME FROM bl_owners bo                                           -- SDO_B
         WHERE bo.port_cd = v_sdo.mfst_port_cd AND bo.mfst_type = v_sdo.mfst_type AND bo.mfst_nbr = v_sdo.mfst_nbr
           AND bo.mfst_dt = v_sdo.mfst_dt AND bo.owner_nbr = v_sdo.owner_nbr;
        IF v_sdo.dcltn_isn IS NOT NULL THEN                                                                      -- SDO_D
            FOR d IN (SELECT dc.dcltn_nbr, dc.dcltn_dt, dc.dcltn_sta_cd, dc.lic_nbr, st.dcltn_sta_desc, bkm.brkr_name
                        FROM declarations dc, dcltn_status st, brkr_mstr bkm
                       WHERE dc.port_cd = v_sdo.port_cd AND dc.dcltn_isn = v_sdo.dcltn_isn
                         AND st.dcltn_sta_cd (+) = dc.dcltn_sta_cd AND st.dcltn_type_cd (+) = dc.dcltn_type_cd
                         AND bkm.port_cd (+) = dc.brkr_port_cd AND bkm.lic_nbr (+) = dc.lic_nbr
                         AND bkm.lic_type (+) = dc.lic_type) LOOP
                P_DCLTN_NBR := d.dcltn_nbr;
                P_DCLTN_DT := FORMS_APX.HIJRI_TEXT(d.dcltn_dt);
                P_DCLTN_STA_CD := d.dcltn_sta_cd;
                P_DCLTN_STA_DESC := d.dcltn_sta_desc;
                P_LIC_NBR := d.lic_nbr;
                P_BRKR_NAME := d.brkr_name;
            END LOOP;
        END IF;
        IF NVL(v_sdo.stats_dcltn_isn, 0) <> 0 THEN                                                               -- SD2
            FOR s IN (SELECT sd.stats_nbr, sd.stats_dt, sd.stats_status, sd.lic_nbr, bkm.brkr_name
                        FROM stats_dcltns sd, brkr_mstr bkm
                       WHERE sd.stats_isn = v_sdo.stats_dcltn_isn AND sd.port_cd = v_sdo.port_cd
                         AND bkm.lic_nbr (+) = sd.lic_nbr AND bkm.port_cd (+) = sd.brkr_port_cd
                         AND bkm.lic_type (+) = sd.lic_type) LOOP
                P_L_SD_STATS_NBR := s.stats_nbr;
                P_L_SD_STATS_DT := FORMS_APX.HIJRI_TEXT(s.stats_dt);
                P_L_SD_STATS_STATUS := s.stats_status;
                P_L_SD_LIC_NBR := s.lic_nbr;
                P_L_BKM_SD_BRKR_NAME := s.brkr_name;
            END LOOP;
        END IF;
        IF v_sdo.port_cntrctr_cd IS NOT NULL THEN                -- WHEN-NEW-RECORD-INSTANCE (active contractor)
            SELECT MIN(pc.port_cntrctr_aname) INTO POST_QUERY.P_L_PC_PORT_CNTRCTR_ANAME FROM port_contractors pc
             WHERE pc.port_cntrctr_cd = v_sdo.port_cntrctr_cd AND pc.port_cntrctr_status = 1;
        END IF;
        IF v_sdo.dschrg_area_cd IS NOT NULL THEN
            SELECT MIN(da.dschrg_area_aname) INTO POST_QUERY.P_L_DA_DSCHRG_AREA_ANAME FROM discharge_areas da
             WHERE da.port_cd = v_sdo.port_cd AND da.dschrg_area_cd = v_sdo.dschrg_area_cd AND da.dschrg_area_status = 1;
        END IF;
    END POST_QUERY;

    PROCEDURE RECORD_STATE (P_PAGE_PK       IN     VARCHAR2,
                            V_USR_TYPE      IN     NUMBER,
                            P_QUERY_ONLY       OUT VARCHAR2,
                            P_ITEMS_LOCKED     OUT VARCHAR2)
    IS
        v_sdo sea_dlvy_orders%ROWTYPE := order_row(P_PAGE_PK);
    BEGIN
        P_QUERY_ONLY := CASE WHEN header_query_only(v_sdo, V_USR_TYPE) THEN 'Y' ELSE 'N' END;
        P_ITEMS_LOCKED := CASE WHEN v_sdo.do_nbr IS NOT NULL AND items_query_only(v_sdo, V_USR_TYPE) THEN 'Y' ELSE 'N' END;
    END RECORD_STATE;

    FUNCTION TAB_VISIBLE (P_TAB        IN VARCHAR2,
                          P_PAGE_PK    IN VARCHAR2,
                          P_ISSUE_LOCATION IN NUMBER)
       RETURN BOOLEAN
    IS
        v_sdo sea_dlvy_orders%ROWTYPE := order_row(P_PAGE_PK);
    BEGIN
        RETURN CASE P_TAB
                   WHEN 'CG$TAB_PAGE_1' THEN P_ISSUE_LOCATION = c_transfer_voyage
                   WHEN 'CG$TAB_PAGE_4' THEN NVL(v_sdo.stats_dcltn_isn, 0) = 0
                   WHEN 'CG$TAB_PAGE_5' THEN NVL(v_sdo.stats_dcltn_isn, 0) <> 0
                   WHEN 'CG$TAB_PAGE_6' THEN v_sdo.new_do_nbr IS NOT NULL OR v_sdo.new_do_iss_dt IS NOT NULL
                   WHEN 'CG$TAB_PAGE_7' THEN v_sdo.edi_account_id IS NOT NULL
                   ELSE TRUE
               END;
    END TAB_VISIBLE;

    FUNCTION PORT_CD_VALIDATION (P_PORT_CD IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_cnt NUMBER;
    BEGIN
        IF P_PORT_CD IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(*) INTO v_cnt FROM sd_ports sdp WHERE sdp.port_cd = TRIM(PORT_CD_VALIDATION.P_PORT_CD);
        RETURN CASE WHEN v_cnt = 0 THEN c_msg_no_port END;
    END PORT_CD_VALIDATION;

    FUNCTION SHPG_AGNT_NBR_VALIDATION (P_SHPG_AGNT_NBR IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_error VARCHAR2(1000);
        v_edi   VARCHAR2(100);
        v_cnt   NUMBER;
    BEGIN
        IF P_SHPG_AGNT_NBR IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(*) INTO v_cnt FROM shpg_agnts shag WHERE shag.shpg_agnt_nbr = TRIM(SHPG_AGNT_NBR_VALIDATION.P_SHPG_AGNT_NBR);
        IF v_cnt = 0 THEN
            RETURN c_msg_agent_none;
        END IF;
        IF sea_shpmt.chk_agnt_is_actv(TRIM(P_SHPG_AGNT_NBR), v_error, v_edi) = 0 THEN
            RETURN v_error || ' - ' || FORMS_APX.ARABIC_MESSAGE(18, 510);
        END IF;
        RETURN NULL;
    END SHPG_AGNT_NBR_VALIDATION;

    FUNCTION DO_NBR_VALIDATION (P_DO_NBR IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        RETURN CASE WHEN TRIM(P_DO_NBR) = '0' THEN FORMS_APX.ARABIC_MESSAGE(18, 560) END;
    END DO_NBR_VALIDATION;

    PROCEDURE DO_KEY_WHEN_VALIDATE_ITEM (P_PORT_CD       IN     VARCHAR2,
                                         P_SHPG_AGNT_NBR IN     VARCHAR2,
                                         P_DO_NBR        IN     VARCHAR2,
                                         P_DO_ISS_DT     IN OUT VARCHAR2,
                                         P_DO_EXISTS        OUT VARCHAR2,
                                         P_FOUND_ROW_ID     OUT VARCHAR2)
    IS
        v_cnt NUMBER;
        v_dt  DATE;
    BEGIN
        P_DO_EXISTS := 'N';
        IF P_PORT_CD IS NULL OR P_SHPG_AGNT_NBR IS NULL OR P_DO_NBR IS NULL THEN
            RETURN;
        END IF;
        IF P_DO_ISS_DT IS NULL THEN                                  -- DO_NBR.KEY-NEXT-ITEM: one order = its date
            SELECT COUNT(*), MIN(sdo.do_iss_dt) INTO v_cnt, v_dt FROM sea_dlvy_orders sdo
             WHERE sdo.port_cd = TRIM(DO_KEY_WHEN_VALIDATE_ITEM.P_PORT_CD) AND sdo.do_nbr = TRIM(DO_KEY_WHEN_VALIDATE_ITEM.P_DO_NBR)
               AND sdo.shpg_agnt_nbr = TRIM(DO_KEY_WHEN_VALIDATE_ITEM.P_SHPG_AGNT_NBR);
            IF v_cnt = 1 THEN
                P_DO_ISS_DT := FORMS_APX.HIJRI_TEXT(v_dt);
            END IF;
        END IF;
        v_dt := FORMS_APX.HIJRI_TEXT_TO_DATE(P_DO_ISS_DT);
        IF v_dt IS NULL THEN
            RETURN;
        END IF;
        SELECT MIN(ROWIDTOCHAR(sdo.ROWID)) INTO DO_KEY_WHEN_VALIDATE_ITEM.P_FOUND_ROW_ID FROM sea_dlvy_orders sdo   -- DO_ISS_DT V_COUNT = 1: EXECUTE_QUERY
         WHERE sdo.port_cd = TRIM(DO_KEY_WHEN_VALIDATE_ITEM.P_PORT_CD)
           AND sdo.shpg_agnt_nbr = TRIM(DO_KEY_WHEN_VALIDATE_ITEM.P_SHPG_AGNT_NBR)
           AND sdo.do_nbr = TRIM(DO_KEY_WHEN_VALIDATE_ITEM.P_DO_NBR) AND sdo.do_iss_dt = v_dt;
        P_DO_EXISTS := CASE WHEN P_FOUND_ROW_ID IS NOT NULL THEN 'Y' ELSE 'N' END;
    END DO_KEY_WHEN_VALIDATE_ITEM;

    FUNCTION DO_ISS_DT_VALIDATION (P_DO_ISS_DT IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_error VARCHAR2(4000) := FORMS_APX.HIJRI_DATE_ERROR(P_DO_ISS_DT);
    BEGIN
        IF P_DO_ISS_DT IS NULL OR v_error IS NOT NULL THEN
            RETURN v_error;
        END IF;
        IF FORMS_APX.HIJRI_TEXT_TO_DATE(P_DO_ISS_DT) > FORMS_APX.CUR_HIJ_DATE THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 565);
        END IF;
        RETURN NULL;
    END DO_ISS_DT_VALIDATION;

    FUNCTION MFST_PORT_CD_VALIDATION (P_MFST_PORT_CD IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_cnt NUMBER;
    BEGIN
        IF P_MFST_PORT_CD IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(*) INTO v_cnt FROM sd_ports sdp
         WHERE sdp.port_cd = TRIM(MFST_PORT_CD_VALIDATION.P_MFST_PORT_CD) AND sdp.port_status = 1;
        RETURN CASE WHEN v_cnt = 0 THEN c_msg_no_port END;
    END MFST_PORT_CD_VALIDATION;

    FUNCTION UB_VYG_NBR_VALIDATION (P_MFST_PORT_CD   IN VARCHAR2,
                                    P_UB_VYG_NBR     IN VARCHAR2,
                                    P_ISSUE_LOCATION IN NUMBER)
       RETURN VARCHAR2
    IS
        v_cnt NUMBER;
    BEGIN
        IF NVL(P_ISSUE_LOCATION, 0) <> c_transfer_voyage OR P_UB_VYG_NBR IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(*) INTO v_cnt FROM shpmts_trnfr_letrs stl
         WHERE stl.srce_port_cd = TRIM(UB_VYG_NBR_VALIDATION.P_MFST_PORT_CD) AND stl.vyg_nbr = TRIM(UB_VYG_NBR_VALIDATION.P_UB_VYG_NBR);
        RETURN CASE WHEN v_cnt = 0 THEN FORMS_APX.ARABIC_MESSAGE(18, 550) END;
    END UB_VYG_NBR_VALIDATION;

    FUNCTION VYG_MFST_NBR_VALIDATION (P_MFST_PORT_CD   IN VARCHAR2,
                                      P_UB_VYG_NBR     IN VARCHAR2,
                                      P_UB_VYG_DT      IN VARCHAR2,
                                      P_VYG_MFST_NBR   IN VARCHAR2,
                                      P_ISSUE_LOCATION IN NUMBER)
       RETURN VARCHAR2
    IS
        v_cnt NUMBER;
    BEGIN
        IF NVL(P_ISSUE_LOCATION, 0) <> c_transfer_voyage THEN
            RETURN NULL;
        END IF;
        IF P_VYG_MFST_NBR IS NULL THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 555);
        END IF;
        SELECT COUNT(*) INTO v_cnt FROM shpmts_trnfr_mfsts stm
         WHERE stm.srce_port_cd = TRIM(VYG_MFST_NBR_VALIDATION.P_MFST_PORT_CD)
           AND stm.vyg_nbr = TRIM(VYG_MFST_NBR_VALIDATION.P_UB_VYG_NBR)
           AND stm.vyg_dt = FORMS_APX.HIJRI_TEXT_TO_DATE(VYG_MFST_NBR_VALIDATION.P_UB_VYG_DT)
           AND stm.vyg_mfst_nbr = TRIM(VYG_MFST_NBR_VALIDATION.P_VYG_MFST_NBR);
        RETURN CASE WHEN v_cnt = 0 THEN c_msg_transfer_mfst END;
    END VYG_MFST_NBR_VALIDATION;

    FUNCTION MFST_NBR_VALIDATION (P_MFST_PORT_CD IN VARCHAR2,
                                  P_MFST_NBR     IN VARCHAR2,
                                  P_MFST_DT      IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_cnt   NUMBER;
        v_stage NUMBER;
    BEGIN
        IF P_MFST_NBR IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(*), MIN(vm.mfst_stg_cd) KEEP (DENSE_RANK FIRST ORDER BY vm.mfst_dt DESC) INTO v_cnt, v_stage
          FROM vssl_mfsts vm
         WHERE vm.port_cd = TRIM(MFST_NBR_VALIDATION.P_MFST_PORT_CD) AND vm.mfst_nbr = TRIM(MFST_NBR_VALIDATION.P_MFST_NBR)
           AND vm.mfst_type = 1
           AND (MFST_NBR_VALIDATION.P_MFST_DT IS NULL OR vm.mfst_dt = FORMS_APX.HIJRI_TEXT_TO_DATE(MFST_NBR_VALIDATION.P_MFST_DT));
        IF v_cnt = 0 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 570);
        END IF;
        RETURN CASE WHEN NVL(v_stage, 0) <> 5 THEN FORMS_APX.ARABIC_MESSAGE(18, 999) END;
    END MFST_NBR_VALIDATION;

    FUNCTION OWNER_NBR_VALIDATION (P_MFST_PORT_CD IN VARCHAR2,
                                   P_MFST_TYPE    IN VARCHAR2,
                                   P_MFST_NBR     IN VARCHAR2,
                                   P_MFST_DT      IN VARCHAR2,
                                   P_OWNER_NBR    IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_cnt NUMBER;
    BEGIN
        IF P_OWNER_NBR IS NULL OR P_MFST_NBR IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(*) INTO v_cnt FROM bl_owners bo
         WHERE bo.port_cd = TRIM(OWNER_NBR_VALIDATION.P_MFST_PORT_CD) AND bo.mfst_type = NVL(TRIM(OWNER_NBR_VALIDATION.P_MFST_TYPE), '1')
           AND bo.mfst_nbr = TRIM(OWNER_NBR_VALIDATION.P_MFST_NBR)
           AND bo.mfst_dt = FORMS_APX.HIJRI_TEXT_TO_DATE(OWNER_NBR_VALIDATION.P_MFST_DT)
           AND bo.owner_nbr = TRIM(OWNER_NBR_VALIDATION.P_OWNER_NBR);
        RETURN CASE WHEN v_cnt = 0 THEN c_msg_owner_wrong END;
    END OWNER_NBR_VALIDATION;

    FUNCTION IMPR_NBR_VALIDATION (P_PORT_CD           IN VARCHAR2,
                                  P_IMPR_NBR          IN VARCHAR2,
                                  APP_P_SHPG_AGNT_NBR IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_cnt NUMBER;
    BEGIN
        IF P_IMPR_NBR IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(*) INTO v_cnt FROM importers imp
         WHERE imp.impr_nbr = TRIM(IMPR_NBR_VALIDATION.P_IMPR_NBR) AND imp.port_cd = TRIM(IMPR_NBR_VALIDATION.P_PORT_CD);
        RETURN CASE WHEN v_cnt = 0 AND APP_P_SHPG_AGNT_NBR IS NOT NULL THEN FORMS_APX.ARABIC_MESSAGE(18, 220) END;
    END IMPR_NBR_VALIDATION;

    FUNCTION PORT_CNTRCTR_CD_VALIDATION (P_PORT_CD         IN VARCHAR2,
                                         P_PORT_CNTRCTR_CD IN VARCHAR2,
                                         P_DSCHRG_AREA_CD  IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_cnt NUMBER;
    BEGIN
        IF P_PORT_CNTRCTR_CD IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(*) INTO v_cnt FROM port_contractors pc
         WHERE pc.port_cntrctr_cd = PORT_CNTRCTR_CD_VALIDATION.P_PORT_CNTRCTR_CD AND pc.port_cntrctr_status = 1
           AND EXISTS (SELECT 1 FROM port_cntrctr_dschrg_areas pcda
                        WHERE pcda.port_cd = TRIM(PORT_CNTRCTR_CD_VALIDATION.P_PORT_CD)
                          AND pcda.dschrg_area_cd = NVL(TRIM(PORT_CNTRCTR_CD_VALIDATION.P_DSCHRG_AREA_CD), pcda.dschrg_area_cd)
                          AND pcda.port_cntrctr_cd = pc.port_cntrctr_cd);
        IF v_cnt = 0 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, CASE WHEN P_DSCHRG_AREA_CD IS NULL THEN 403 ELSE 404 END);
        END IF;
        RETURN NULL;
    END PORT_CNTRCTR_CD_VALIDATION;

    FUNCTION DSCHRG_AREA_CD_VALIDATION (P_PORT_CD         IN VARCHAR2,
                                        P_PORT_CNTRCTR_CD IN VARCHAR2,
                                        P_DSCHRG_AREA_CD  IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_cnt NUMBER;
    BEGIN
        IF P_DSCHRG_AREA_CD IS NULL THEN
            RETURN NULL;
        END IF;
        IF P_PORT_CNTRCTR_CD IS NULL THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 406);
        END IF;
        SELECT COUNT(*) INTO v_cnt FROM discharge_areas da, port_cntrctr_dschrg_areas pcda
         WHERE pcda.port_cntrctr_cd = DSCHRG_AREA_CD_VALIDATION.P_PORT_CNTRCTR_CD
           AND pcda.port_cd = TRIM(DSCHRG_AREA_CD_VALIDATION.P_PORT_CD)
           AND pcda.dschrg_area_cd = TRIM(DSCHRG_AREA_CD_VALIDATION.P_DSCHRG_AREA_CD)
           AND da.port_cd = pcda.port_cd AND da.dschrg_area_cd = pcda.dschrg_area_cd;
        RETURN CASE WHEN v_cnt = 0 THEN FORMS_APX.ARABIC_MESSAGE(18, 404) END;
    END DSCHRG_AREA_CD_VALIDATION;

    PROCEDURE PRE_INSERT (P_PORT_CD          IN VARCHAR2,
                          P_SHPG_AGNT_NBR    IN VARCHAR2,
                          P_DO_NBR           IN VARCHAR2,
                          P_DO_ISS_DT        IN VARCHAR2,
                          P_MFST_PORT_CD     IN VARCHAR2,
                          P_MFST_NBR         IN VARCHAR2,
                          P_MFST_DT          IN VARCHAR2,
                          P_PORT_CNTRCTR_CD  IN VARCHAR2,
                          P_DSCHRG_AREA_CD   IN VARCHAR2,
                          P_ISSUE_LOCATION   IN NUMBER,
                          V_USR_TYPE         IN NUMBER,
                          P_CURR_PORT_CD     IN NUMBER,
                          SSO_APP_USER       IN VARCHAR2,
                          P_GLOBAL_V_WS_ID   IN VARCHAR2)
    IS
        v_vessel_port VARCHAR2(10) := CASE WHEN P_ISSUE_LOCATION = c_transfer_voyage THEN P_MFST_PORT_CD ELSE P_PORT_CD END;
        v_mfst_dt     DATE := FORMS_APX.HIJRI_TEXT_TO_DATE(P_MFST_DT);
        v_cnt         NUMBER;
    BEGIN
        IF P_MFST_NBR IS NOT NULL AND v_mfst_dt IS NOT NULL THEN
            SELECT COUNT(1) INTO v_cnt FROM dual
             WHERE EXISTS (SELECT 1 FROM activity_transactions act
                            WHERE act.sysobj_id = 18 AND act.subj_code = 1 AND act.actvy_type = 15
                              AND act.actvy_sub_id = TRIM(v_vessel_port) || '!1!' || TRIM(PRE_INSERT.P_MFST_NBR) || '!'
                                                     || TO_CHAR(v_mfst_dt, c_key_date_format));
            IF v_cnt > 0 AND NVL(P_ISSUE_LOCATION, 0) <> c_storage_area AND TRIM(P_PORT_CD) <> '34' THEN
                FORMS_APX.DISPLAY_ARABIC_ERROR(18, 399);
            END IF;
        END IF;
        IF edi_started THEN
            IF P_PORT_CNTRCTR_CD IS NULL THEN
                FORMS_APX.DISPLAY_ARABIC_ERROR(18, 406);
            END IF;
            IF P_DSCHRG_AREA_CD IS NULL THEN
                FORMS_APX.DISPLAY_ARABIC_ERROR(18, 407);
            END IF;
        END IF;
        add_activity(c_subject_order, 1, TRIM(P_PORT_CD) || '!' || TRIM(P_SHPG_AGNT_NBR) || '!' || TRIM(P_DO_NBR) || '!'
                                         || TO_CHAR(FORMS_APX.HIJRI_TEXT_TO_DATE(P_DO_ISS_DT), c_key_date_format),
                     P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
    END PRE_INSERT;

    PROCEDURE PRE_UPDATE (P_PAGE_PK          IN VARCHAR2,
                          P_PORT_CNTRCTR_CD  IN VARCHAR2,
                          P_DSCHRG_AREA_CD   IN VARCHAR2,
                          V_USR_TYPE         IN NUMBER,
                          P_CURR_PORT_CD     IN NUMBER,
                          SSO_APP_USER       IN VARCHAR2,
                          P_GLOBAL_V_WS_ID   IN VARCHAR2)
    IS
        v_sdo sea_dlvy_orders%ROWTYPE := open_order(P_PAGE_PK);
    BEGIN
        IF header_query_only(v_sdo, V_USR_TYPE) THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_update);
        END IF;
        order_pre_update(v_sdo, P_PORT_CNTRCTR_CD, P_DSCHRG_AREA_CD, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
    END PRE_UPDATE;

    PROCEDURE PRE_DELETE (P_PAGE_PK          IN VARCHAR2,
                          V_USR_TYPE         IN NUMBER,
                          P_CURR_PORT_CD     IN NUMBER,
                          SSO_APP_USER       IN VARCHAR2,
                          P_GLOBAL_V_WS_ID   IN VARCHAR2)
    IS
        v_sdo sea_dlvy_orders%ROWTYPE := open_order(P_PAGE_PK);
    BEGIN
        IF V_USR_TYPE = c_agent_user AND edi_activity(v_sdo) THEN       -- KEY-DELREC (silent in Forms)
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_delete);
        END IF;
        IF v_sdo.edi_account_id IS NOT NULL THEN
            sea_shpmt.enable_deoame;
        END IF;
        IF v_sdo.last_dcltn_isn IS NOT NULL THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 184);
        END IF;
        add_activity(c_subject_order, 3, order_key(v_sdo.port_cd, v_sdo.shpg_agnt_nbr, v_sdo.do_nbr, v_sdo.do_iss_dt),
                     P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
    END PRE_DELETE;

    FUNCTION ORDER_ROW_ID (P_PORT_CD       IN VARCHAR2,
                           P_SHPG_AGNT_NBR IN VARCHAR2,
                           P_DO_NBR        IN VARCHAR2,
                           P_DO_ISS_DT     IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_rid VARCHAR2(30);
    BEGIN
        SELECT MIN(ROWIDTOCHAR(sdo.ROWID)) INTO v_rid FROM sea_dlvy_orders sdo
         WHERE sdo.port_cd = TRIM(ORDER_ROW_ID.P_PORT_CD) AND sdo.shpg_agnt_nbr = TRIM(ORDER_ROW_ID.P_SHPG_AGNT_NBR)
           AND sdo.do_nbr = TRIM(ORDER_ROW_ID.P_DO_NBR) AND sdo.do_iss_dt = FORMS_APX.HIJRI_TEXT_TO_DATE(ORDER_ROW_ID.P_DO_ISS_DT);
        RETURN v_rid;
    END ORDER_ROW_ID;

    -- =========================================================================
    -- BLOCK SEA_DLVY_ITEMS
    -- =========================================================================
    FUNCTION BL_SEQ_VALIDATION (P_PAGE_PK        IN VARCHAR2,
                                P_ADD_BL_SEQ     IN VARCHAR2,
                                P_ISSUE_LOCATION IN NUMBER,
                                P_CURR_PORT_CD   IN NUMBER)
       RETURN VARCHAR2
    IS
        v_sdo     sea_dlvy_orders%ROWTYPE := order_row(P_PAGE_PK);
        v_bl      vssl_bls%ROWTYPE;
        v_vm_agnt NUMBER;
        v_cnt     NUMBER;
        v_port    NUMBER;
    BEGIN
        v_port := vessel_port(v_sdo, P_ISSUE_LOCATION);
        IF P_ADD_BL_SEQ IS NULL OR v_sdo.do_nbr IS NULL
           OR NVL(v_sdo.do_iss_loc_cd, NVL(P_ISSUE_LOCATION, 0)) = c_storage_area THEN   -- :DO_ISS_LOC_CD of the order
            RETURN NULL;
        END IF;
        BEGIN
            SELECT vb.* INTO v_bl FROM vssl_bls vb
             WHERE vb.port_cd = v_port AND vb.mfst_type = v_sdo.mfst_type
               AND vb.mfst_nbr = v_sdo.mfst_nbr AND vb.mfst_dt = v_sdo.mfst_dt AND vb.bl_seq = TRIM(BL_SEQ_VALIDATION.P_ADD_BL_SEQ);
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                RETURN FORMS_APX.ARABIC_MESSAGE(18, 545);
        END;
        SELECT MIN(vm.shpg_agnt_nbr) INTO v_vm_agnt FROM vssl_mfsts vm
         WHERE vm.port_cd = v_sdo.mfst_port_cd AND vm.mfst_type = v_sdo.mfst_type AND vm.mfst_nbr = v_sdo.mfst_nbr
           AND vm.mfst_dt = v_sdo.mfst_dt;
        IF v_bl.shpg_agnt_nbr <> v_sdo.shpg_agnt_nbr AND v_vm_agnt <> v_sdo.shpg_agnt_nbr THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 515);
        ELSIF v_bl.owner_nbr <> v_sdo.owner_nbr THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 520);
        ELSIF v_bl.dlvry_port_cd <> P_CURR_PORT_CD THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 525);
        ELSIF v_bl.strg_loc_cd <> 0 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 321);
        ELSIF v_bl.dlvry_port_cd = P_CURR_PORT_CD AND v_bl.bl_sta_cd = 8 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 530);
        ELSIF v_bl.bl_stg_cd <> 5 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 535);
        ELSIF v_bl.pnlty_sta = 2 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 540);
        ELSIF v_bl.edi_sta_cd = 4 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 401);
        ELSIF v_bl.edi_sta_cd = 11 THEN
            RETURN c_msg_bl_partial || ' - ' || FORMS_APX.ARABIC_MESSAGE(18, 401);
        ELSIF v_bl.edi_sta_cd = 3 THEN
            RETURN c_msg_bl_waiting || ' - ' || FORMS_APX.ARABIC_MESSAGE(18, 401);
        ELSIF v_bl.bl_sta_cd NOT IN (0, 1, 8, 21) AND v_bl.dlvry_port_cd = P_CURR_PORT_CD AND v_bl.bl_sta_cd NOT IN (4, 24) THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 530);       -- + PU DISP_BL_STATUS (status text, spec D9)
        END IF;
        IF v_sdo.vyg_mfst_dt IS NOT NULL THEN
            SELECT COUNT(1) INTO v_cnt FROM dual
             WHERE EXISTS (SELECT 1 FROM shpmts_trnfr_items sti
                            WHERE sti.srce_port_cd = v_sdo.mfst_port_cd AND sti.vyg_mfst_nbr = v_sdo.vyg_mfst_nbr
                              AND sti.vyg_mfst_dt = v_sdo.vyg_mfst_dt AND sti.mfst_type = v_sdo.mfst_type
                              AND sti.vssl_mfst_nbr = v_sdo.mfst_nbr AND sti.vssl_mfst_dt = v_sdo.mfst_dt
                              AND sti.bl_seq = TRIM(BL_SEQ_VALIDATION.P_ADD_BL_SEQ));
            IF v_cnt = 0 THEN
                RETURN FORMS_APX.ARABIC_MESSAGE(18, 178);
            END IF;
        END IF;
        RETURN NULL;
    END BL_SEQ_VALIDATION;

    FUNCTION EXIT_REQ_NBR_VALIDATION (P_PAGE_PK          IN VARCHAR2,
                                      P_ADD_EXIT_REQ_NBR IN VARCHAR2,
                                      P_ADD_EXIT_REQ_DT  IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_sdo    sea_dlvy_orders%ROWTYPE := order_row(P_PAGE_PK);
        v_cnt    NUMBER;
        v_do_nbr NUMBER;
    BEGIN
        IF P_ADD_EXIT_REQ_NBR IS NULL OR v_sdo.do_nbr IS NULL THEN
            RETURN NULL;
        END IF;
        IF FORMS_APX.HIJRI_TEXT_TO_DATE(P_ADD_EXIT_REQ_DT) IS NULL THEN
            RETURN c_msg_out_req_dt;   -- Forms: the date comes with the request from LOV_BA_OUT_REQS (review 2026-12-20)
        END IF;
        SELECT COUNT(*) INTO v_cnt FROM ba_out_reqs r
         WHERE r.port_cd = v_sdo.port_cd AND r.out_req_nbr = TRIM(EXIT_REQ_NBR_VALIDATION.P_ADD_EXIT_REQ_NBR)
           AND r.out_req_dt = FORMS_APX.HIJRI_TEXT_TO_DATE(EXIT_REQ_NBR_VALIDATION.P_ADD_EXIT_REQ_DT)
           AND r.req_sta_cd = 4 AND r.out_direction_cd = 1 AND r.impr_nbr = v_sdo.impr_nbr;
        IF v_cnt = 0 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 179);
        END IF;
        SELECT MIN(sdi.do_nbr) INTO v_do_nbr FROM sea_dlvy_items sdi
         WHERE sdi.mfst_port_cd = v_sdo.port_cd AND sdi.exit_req_nbr = TRIM(EXIT_REQ_NBR_VALIDATION.P_ADD_EXIT_REQ_NBR)
           AND sdi.exit_req_dt = FORMS_APX.HIJRI_TEXT_TO_DATE(EXIT_REQ_NBR_VALIDATION.P_ADD_EXIT_REQ_DT);
        RETURN CASE WHEN v_do_nbr IS NOT NULL THEN c_msg_out_attached || v_do_nbr END;
    END EXIT_REQ_NBR_VALIDATION;

    PROCEDURE ITEMS_ON_INSERT (P_PAGE_PK          IN     VARCHAR2,
                               P_ADD_BL_SEQ       IN     VARCHAR2,
                               P_ADD_EXIT_REQ_NBR IN     VARCHAR2,
                               P_ADD_EXIT_REQ_DT  IN     VARCHAR2,
                               P_ISSUE_LOCATION   IN     NUMBER,
                               V_USR_TYPE         IN     NUMBER,
                               P_CURR_PORT_CD     IN     NUMBER,
                               SSO_APP_USER       IN     VARCHAR2,
                               P_GLOBAL_V_WS_ID   IN     VARCHAR2,
                               P_MESSAGE             OUT VARCHAR2)
    IS
        v_sdo   sea_dlvy_orders%ROWTYPE := open_order(P_PAGE_PK);
        v_error VARCHAR2(4000);
        v_bl    vssl_bls%ROWTYPE;
        v_nbr   NUMBER;
        v_dt    DATE;
    BEGIN
        IF items_query_only(v_sdo, V_USR_TYPE) THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_insert);
        END IF;
        IF v_sdo.edi_account_id IS NOT NULL THEN
            sea_shpmt.enable_deoame;
        END IF;
        IF NVL(v_sdo.do_iss_loc_cd, NVL(P_ISSUE_LOCATION, 0)) = c_storage_area THEN   -- ON-INSERT: :DO_ISS_LOC_CD = 2
            v_error := EXIT_REQ_NBR_VALIDATION(P_PAGE_PK, P_ADD_EXIT_REQ_NBR, P_ADD_EXIT_REQ_DT);
            IF v_error IS NOT NULL THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(v_error);
            END IF;
            attach_out_items(v_sdo, TRIM(P_ADD_EXIT_REQ_NBR), FORMS_APX.HIJRI_TEXT_TO_DATE(P_ADD_EXIT_REQ_DT));
        ELSE                                                             -- ON-INSERT: ATTCH_BL_ITEMS
            v_error := BL_SEQ_VALIDATION(P_PAGE_PK, P_ADD_BL_SEQ, P_ISSUE_LOCATION, P_CURR_PORT_CD);
            IF v_error IS NOT NULL THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(v_error);
            END IF;
            SELECT MIN(sdi.do_nbr), MIN(sdi.do_iss_dt) INTO v_nbr, v_dt FROM sea_dlvy_items sdi   -- PRE-INSERT
             WHERE sdi.mfst_port_cd = v_sdo.mfst_port_cd AND sdi.mfst_type = v_sdo.mfst_type
               AND sdi.mfst_nbr = v_sdo.mfst_nbr AND sdi.mfst_dt = v_sdo.mfst_dt AND sdi.bl_seq = TRIM(ITEMS_ON_INSERT.P_ADD_BL_SEQ);
            IF v_nbr IS NOT NULL THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_bl_attached || v_nbr || 'بتاريـخ' || FORMS_APX.HIJRI_TEXT(v_dt));
            END IF;
            SELECT vb.* INTO v_bl FROM vssl_bls vb
             WHERE vb.port_cd = v_sdo.mfst_port_cd AND vb.mfst_type = v_sdo.mfst_type AND vb.mfst_nbr = v_sdo.mfst_nbr
               AND vb.mfst_dt = v_sdo.mfst_dt AND vb.bl_seq = TRIM(ITEMS_ON_INSERT.P_ADD_BL_SEQ);
            attach_bl_items(v_sdo, v_sdo.mfst_port_cd, v_sdo.mfst_type, v_sdo.mfst_nbr, v_sdo.mfst_dt, v_bl.bl_seq,
                            P_ISSUE_LOCATION, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
        END IF;
        P_MESSAGE := c_msg_done;
    END ITEMS_ON_INSERT;

    PROCEDURE ITEMS_SAVE_ROW (APEX$ROW_STATUS  IN VARCHAR2,
                              ROW_ID           IN VARCHAR2,
                              P_PAGE_PK        IN VARCHAR2,
                              P_ISSUE_LOCATION IN NUMBER,
                              V_USR_TYPE       IN NUMBER,
                              P_CURR_PORT_CD   IN NUMBER,
                              SSO_APP_USER     IN VARCHAR2,
                              P_GLOBAL_V_WS_ID IN VARCHAR2)
    IS
        v_sdo sea_dlvy_orders%ROWTYPE := open_order(P_PAGE_PK);
        v_sdi sea_dlvy_items%ROWTYPE;
        v_edi NUMBER;
    BEGIN
        IF APEX$ROW_STATUS <> 'D' THEN
            RETURN;                                                      -- block SEA_DLVY_ITEMS: no update
        END IF;
        BEGIN
            SELECT sdi.* INTO v_sdi FROM sea_dlvy_items sdi WHERE sdi.ROWID = CHARTOROWID(ITEMS_SAVE_ROW.ROW_ID);
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                RETURN;                                                  -- deleted with an earlier row of this save
        END;
        IF items_query_only(v_sdo, V_USR_TYPE) THEN                      -- KEY-DELREC / MAKE_BLOCK_QUERY_ONLY
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_delete);
        END IF;
        SELECT MIN(vb.edi_sta_cd) INTO v_edi FROM vssl_bls vb                                   -- PRE-DELETE
         WHERE vb.port_cd = v_sdi.mfst_port_cd AND vb.mfst_type = v_sdi.mfst_type AND vb.mfst_nbr = v_sdi.mfst_nbr
           AND vb.mfst_dt = v_sdi.mfst_dt AND vb.bl_seq = v_sdi.bl_seq;
        IF v_edi = 4 THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 402);
        END IF;
        IF v_sdo.edi_account_id IS NOT NULL THEN
            sea_shpmt.enable_deoame;
        END IF;
        IF NVL(v_sdo.do_iss_loc_cd, 0) <> c_storage_area THEN            -- ON-DELETE: DETACH_BL_ITEMS (the whole BL)
            DELETE sea_dlvy_items sdi
             WHERE sdi.port_cd = v_sdo.port_cd AND sdi.shpg_agnt_nbr = v_sdo.shpg_agnt_nbr AND sdi.do_nbr = v_sdo.do_nbr
               AND sdi.do_iss_dt = v_sdo.do_iss_dt AND sdi.mfst_port_cd = v_sdo.mfst_port_cd
               AND sdi.mfst_type = v_sdo.mfst_type AND sdi.mfst_nbr = v_sdo.mfst_nbr AND sdi.mfst_dt = v_sdo.mfst_dt
               AND sdi.bl_seq = v_sdi.bl_seq;
            update_bl_status(v_sdo, v_sdi.bl_seq, FALSE, P_ISSUE_LOCATION, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
        ELSE                                                             -- ON-DELETE: DETACH_BA_OUT_ITEMS (the request)
            DELETE sea_dlvy_items sdi
             WHERE sdi.port_cd = v_sdo.port_cd AND sdi.shpg_agnt_nbr = v_sdo.shpg_agnt_nbr AND sdi.do_nbr = v_sdo.do_nbr
               AND sdi.do_iss_dt = v_sdo.do_iss_dt AND sdi.exit_req_nbr = v_sdi.exit_req_nbr
               AND sdi.exit_req_dt = v_sdi.exit_req_dt;
        END IF;
    END ITEMS_SAVE_ROW;

    -- =========================================================================
    -- FUNCTIONS (PU ADJ_FUNS / EXEC_FUNS)
    -- =========================================================================
    FUNCTION ADJ_FUNS (P_PAGE_PK IN VARCHAR2, V_USR_TYPE IN NUMBER)
       RETURN VARCHAR2
    IS
    BEGIN
        RETURN allowed_functions(order_row(P_PAGE_PK), V_USR_TYPE);
    END ADJ_FUNS;

    PROCEDURE CHECK_FUNCTION (FUNCTION_CODE    IN     VARCHAR2,
                              P_PAGE_PK        IN     VARCHAR2,
                              P_ISSUE_LOCATION IN     NUMBER,
                              V_USR_TYPE       IN     NUMBER,
                              P_CONFIRM_TEXT      OUT VARCHAR2)
    IS
        v_code VARCHAR2(50) := UPPER(TRIM(FUNCTION_CODE));
        v_sdo  sea_dlvy_orders%ROWTYPE := open_order(P_PAGE_PK);
        v_bls  VARCHAR2(4000);
    BEGIN
        IF NOT in_list(allowed_functions(v_sdo, V_USR_TYPE), v_code) THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_fun_disabled);
        END IF;
        IF v_code = 'CD15_ACCEPT_DO' AND NVL(P_ISSUE_LOCATION, 0) <> c_storage_area THEN
            v_bls := other_bls_in_containers(v_sdo, FALSE, P_ISSUE_LOCATION, NULL, NULL, NULL);
            IF v_bls IS NOT NULL THEN
                P_CONFIRM_TEXT := c_msg_other_bls || v_bls;      -- CHECK_OTHERS_BLL_IN_CNTNR CONFIRM (spec D7)
            END IF;
        END IF;
        P_CONFIRM_TEXT := CASE v_code
                              WHEN 'DISCNCT_DO_DCLTN'   THEN FORMS_APX.ARABIC_MESSAGE(18, 173)
                              WHEN 'RECNCT_DO_DCLTN'    THEN FORMS_APX.ARABIC_MESSAGE(18, 174)
                              WHEN 'DISCNCT_LAST_DCLTN' THEN FORMS_APX.ARABIC_MESSAGE(18, 991)
                              ELSE P_CONFIRM_TEXT
                          END;
    END CHECK_FUNCTION;

    PROCEDURE CALL_FUNCTION (FUNCTION_CODE    IN     VARCHAR2,
                             P_PAGE_PK        IN     VARCHAR2,
                             P_ISSUE_LOCATION IN     NUMBER,
                             V_USR_TYPE       IN     NUMBER,
                             P_CALL_URL          OUT VARCHAR2,
                             P_CALL_TARGET       OUT VARCHAR2)
    IS
        v_code    VARCHAR2(50) := UPPER(TRIM(FUNCTION_CODE));
        v_confirm VARCHAR2(4000);
    BEGIN
        CHECK_FUNCTION(v_code, P_PAGE_PK, P_ISSUE_LOCATION, V_USR_TYPE, v_confirm);
        IF v_code = 'PRINT_DO' THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_report);   -- PU CALL_REP: report of TMPLT_MOD_CALL (spec D6)
        END IF;
        P_CALL_URL := NULL;
        P_CALL_TARGET := 'SUBMIT';
    END CALL_FUNCTION;

    PROCEDURE EXEC_FUNS (FUNCTION_CODE    IN     VARCHAR2,
                         P_PAGE_PK        IN     VARCHAR2,
                         P_ISSUE_LOCATION IN     NUMBER,
                         V_USR_TYPE       IN     NUMBER,
                         P_CURR_PORT_CD   IN     NUMBER,
                         SSO_APP_USER     IN     VARCHAR2,
                         P_GLOBAL_V_WS_ID IN     VARCHAR2,
                         P_MESSAGE           OUT VARCHAR2)
    IS
        v_code    VARCHAR2(50) := UPPER(TRIM(FUNCTION_CODE));
        v_sdo     sea_dlvy_orders%ROWTYPE := open_order(P_PAGE_PK);
        v_key     VARCHAR2(200) := order_key(v_sdo.port_cd, v_sdo.shpg_agnt_nbr, v_sdo.do_nbr, v_sdo.do_iss_dt);
        v_confirm VARCHAR2(4000);
        v_cnt     NUMBER;
        v_bls     VARCHAR2(4000);
    BEGIN
        CHECK_FUNCTION(v_code, P_PAGE_PK, P_ISSUE_LOCATION, V_USR_TYPE, v_confirm);
        IF v_code = 'CD5_TRNFR2REVIEW' THEN
            change_status(v_sdo, 2, FALSE, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
            P_MESSAGE := FORMS_APX.ARABIC_MESSAGE(18, 435);
        ELSIF v_code = 'CD10_REJECT_DO' THEN
            change_status(v_sdo, 3, FALSE, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
            P_MESSAGE := FORMS_APX.ARABIC_MESSAGE(18, 435);
        ELSIF v_code = 'CD15_ACCEPT_DO' THEN
            IF v_sdo.mfst_nbr IS NOT NULL AND v_sdo.mfst_dt IS NOT NULL AND edi_started THEN
                SELECT COUNT(1) INTO v_cnt FROM dual
                 WHERE EXISTS (SELECT 1 FROM activity_transactions act
                                WHERE act.sysobj_id = 18 AND act.subj_code = 1 AND act.actvy_type = 15
                                  AND act.actvy_sub_id = v_sdo.mfst_port_cd || '!1!' || v_sdo.mfst_nbr || '!'
                                                         || TO_CHAR(v_sdo.mfst_dt, c_key_date_format));
                IF v_cnt > 0 AND NVL(P_ISSUE_LOCATION, 0) <> c_storage_area AND V_USR_TYPE = c_agent_user THEN
                    FORMS_APX.DISPLAY_ARABIC_ERROR(18, 399);
                END IF;
            END IF;
            IF NVL(P_ISSUE_LOCATION, 0) <> c_storage_area THEN     -- CHECK_OTHERS_BLL_IN_CNTNR: confirmed = attach
                v_bls := other_bls_in_containers(v_sdo, TRUE, P_ISSUE_LOCATION, P_CURR_PORT_CD, SSO_APP_USER,
                                                 P_GLOBAL_V_WS_ID);
            END IF;
            change_status(v_sdo, 4, FALSE, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
            P_MESSAGE := FORMS_APX.ARABIC_MESSAGE(18, 435);
        ELSIF v_code = 'CD20_CANCEL_ACCEPT' THEN
            change_status(v_sdo, 2, TRUE, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
            P_MESSAGE := FORMS_APX.ARABIC_MESSAGE(18, 435);
        ELSIF v_code = 'DISCNCT_DO_DCLTN' THEN
            add_activity(c_subject_order, 9, v_key, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
            delete_unpaid_storages(v_sdo.port_cd, v_sdo.dcltn_isn);
            order_pre_update(v_sdo, v_sdo.port_cntrctr_cd, v_sdo.dschrg_area_cd, P_CURR_PORT_CD, SSO_APP_USER,
                             P_GLOBAL_V_WS_ID);                          -- COMMIT: SEA_DLVY_ORDERS.PRE-UPDATE
            UPDATE sea_dlvy_orders sdo SET sdo.last_dcltn_isn = sdo.dcltn_isn, sdo.dcltn_isn = NULL
             WHERE sdo.ROWID = CHARTOROWID(FORMS_APX.ROWID_FROM_URL(EXEC_FUNS.P_PAGE_PK));
            P_MESSAGE := c_msg_done;
        ELSIF v_code = 'RECNCT_DO_DCLTN' THEN
            add_activity(c_subject_order, 10, v_key, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
            order_pre_update(v_sdo, v_sdo.port_cntrctr_cd, v_sdo.dschrg_area_cd, P_CURR_PORT_CD, SSO_APP_USER,
                             P_GLOBAL_V_WS_ID);                          -- COMMIT: SEA_DLVY_ORDERS.PRE-UPDATE
            UPDATE sea_dlvy_orders sdo SET sdo.dcltn_isn = sdo.last_dcltn_isn, sdo.last_dcltn_isn = NULL
             WHERE sdo.ROWID = CHARTOROWID(FORMS_APX.ROWID_FROM_URL(EXEC_FUNS.P_PAGE_PK));
            BEGIN                                                         -- MWANI_SEND_DATA (errors ignored as Forms)
                SELECT COUNT(*) INTO v_cnt FROM mwani_send_data msd
                 WHERE msd.port_cd = v_sdo.port_cd AND msd.dcltn_trans_isn = v_sdo.last_dcltn_isn;
                IF NVL(gnrl.get_customs_setting('MWANI_SEND_DATA', 21), 0) = 1 AND v_cnt > 0 THEN
                    lib_usr.mwani.insert_mwani_dcltn_trans(p_port_cd => v_sdo.port_cd, p_send_data_type => 1,
                                                           p_dcltn_trans => 1, p_dcltn_trans_isn => v_sdo.last_dcltn_isn);
                END IF;
            EXCEPTION
                WHEN OTHERS THEN
                    NULL;
            END;
            P_MESSAGE := c_msg_done;
        ELSIF v_code = 'DISCNCT_LAST_DCLTN' THEN
            add_activity(c_subject_order, 11, v_key, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
            order_pre_update(v_sdo, v_sdo.port_cntrctr_cd, v_sdo.dschrg_area_cd, P_CURR_PORT_CD, SSO_APP_USER,
                             P_GLOBAL_V_WS_ID);                          -- COMMIT: SEA_DLVY_ORDERS.PRE-UPDATE
            UPDATE sea_dlvy_orders sdo SET sdo.last_dcltn_isn = NULL
             WHERE sdo.ROWID = CHARTOROWID(FORMS_APX.ROWID_FROM_URL(EXEC_FUNS.P_PAGE_PK));
            P_MESSAGE := c_msg_done;
        END IF;
    END EXEC_FUNS;

    -- =========================================================================
    -- PACKAGE VERSION   (SELECT SPSS5100.PKG_VERSION FROM dual;)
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
    -- -- APEX-DA: PORT_CD / SHPG_AGNT_NBR / MFST_PORT_CD KEY-LISTVAL (PORTS_LOV, LOV_SHPG_AGNTS) -> Popup LOVs + names
    --    as Additional Outputs; DO_NBR.KEY-LISTVAL (LOV_SEA_DLVY_ORDERS) -> search page 510001.
    -- -- APEX-DA: DO_NBR / DO_ISS_DT KEY-NEXT-ITEM / WHEN-VALIDATE-ITEM -> DA DO_KEY (date of the only order, Submit
    --    EXECUTE_QUERY when the order exists).
    -- -- APEX-DA: UB_VYG_NBR / VYG_MFST_NBR / MFST_NBR / OWNER_NBR / IMPR_NBR / PORT_CNTRCTR_CD / DSCHRG_AREA_CD
    --    KEY-LISTVAL (LOV forms) -> Popup LOVs with Additional Outputs.
    -- -- APEX-DA: SET_TAB_PAGE_PROPERTY VISIBLE -> server-side conditions SPSS5100.TAB_VISIBLE.
    -- -- APEX-DA: SEA_DLVY_ITEMS.BL_SEQ2 / EXIT_REQ_NBR KEY-LISTVAL -> Popup LOVs of the add items; ON-INSERT -> ADD_ITEMS.
    -- -- APEX-DA: SEA_DLVY_ITEMS.PRCSD_ITEM_SEQ.KEY-LISTVAL (LOV_BL_DLVY_ITEMS) -> the items grid lists them (spec D10).
END SPSS5100;
/
SHOW ERRORS
