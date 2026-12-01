-- =============================================================================
-- Package body: SPSS3140   (matches spss3140_spec.sql - f345 standard)
-- Source form : SPSS3140.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-12-02
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK (APEX commits the page),
--        parameters named after their binds without I_ / IO_ / O_; page items P<page>_X -> P_X;
--        inside SQL every parameter is qualified with its member name; identifiers <= 30 bytes; no BOOLEAN in SQL.
-- Layout: CONSTANTS -> PRIVATE HELPERS -> PROGRAM UNITS (CHECK_BEFORE_INSERT, DO_INSERT_IN_BL_IT_ENTRY, DEL_BL_IT_ENTRY,
--         SADR_INI) -> f345 HELPERS -> FORM LEVEL -> BLOCK SEARCH_BLK -> BLOCK VC -> BLOCK BL_ITEM_ENT -> FUNCTIONS
--         -> VERSION -> UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only).
-- Not converted: BL_ITEM_ENT.PRE-INSERT / POST-INSERT / POST-UPDATE - BL_ITEM_ENT is a non-database control block, so
--         Forms never fires them (dead code, inventory section 15).
-- Status: NOT COMPILED.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS3140
AS
    -- the Forms PKEY dates use the session format of FORM.PRE-FORM (NLS_DATE_FORMAT 'YYYY/MM/DD HH24:MI:SS')
    c_key_date_format   CONSTANT VARCHAR2(30) := 'YYYY/MM/DD HH24:MI:SS';
    c_yard_format       CONSTANT VARCHAR2(30) := 'DD-MM-RRRR HH24:MI:SS';   -- OPERATION_YARD_IN / OUT format mask
    c_exit_location     CONSTANT NUMBER := 4;          -- ENTRY_LOC_CD 4 = منطقة الايداع (exit request items)
    c_entry_seq         CONSTANT NUMBER := 1;          -- DO_INSERT_IN_BL_IT_ENTRY: V_ENTRY_SEQ := 1

    -- Forms texts (verbatim)
    c_msg_already_out   CONSTANT VARCHAR2(200) := 'هذه الحاوية تم تسجيل خروجها من البوابة من قبل';
    c_msg_yard_time     CONSTANT VARCHAR2(200) := ' خطأ بتسجيل وقت دخول الحاوية ووقت تحميل الحاوية ';
    c_msg_no_cntnr_type CONSTANT VARCHAR2(200) := 'لا يوجد نوع حاوية بهذا الرمز';
    c_msg_used_before   CONSTANT VARCHAR2(200) := 'لا يمكن إستخدام هذه الوظيفة حيث تم خروج الحاوية من قبل';
    c_msg_not_entered   CONSTANT VARCHAR2(200) := 'لا يمكن إستخدام الوظيفة .. حيث لم يتم إدخال الحاوية بعد!';
    c_msg_xray          CONSTANT VARCHAR2(200) := ' يجب إدخال الحاوية للاشعة ';
    c_msg_done          CONSTANT VARCHAR2(200) := 'تمت العملية بنجاح';
    c_msg_insert_error  CONSTANT VARCHAR2(200) := 'حدث خطأ أثناء عملية التسجيل , راجع الحاسب الآلي';
    c_msg_deleted       CONSTANT VARCHAR2(200) := 'تم حذف دخول الحاوية';
    c_msg_released      CONSTANT VARCHAR2(200) := 'لا يمكن حذف دخول الحاوية حيث تم ربطها ببيان مفسوح';
    c_msg_receive_dcltn CONSTANT VARCHAR2(200) := 'يجب إنهاء استقبال البيان';
    c_msg_entry_dt      CONSTANT VARCHAR2(200) := 'يجب إدخال تاريخ الإدخال ';
    c_msg_entry_loc     CONSTANT VARCHAR2(200) := 'يجب إدخال جهة الإدخال ';
    c_msg_exit_nbr      CONSTANT VARCHAR2(200) := ' يجب ادخال رقم طلب الأخراج  ';
    c_msg_exit_dt       CONSTANT VARCHAR2(200) := 'يجب أدخال تاريخ طلب الأخراج ';
    c_msg_out_item      CONSTANT VARCHAR2(200) := 'يجب ادخال مسلسل الصنف ';
    c_msg_entered       CONSTANT VARCHAR2(200) := 'هذه الحاوية تم إدخالها من قبل , لا يمكن إدخالها مرة آخرى ';
    c_msg_do_not_free   CONSTANT VARCHAR2(200) := 'الحاوية مربوطة على اذن تسليم بالجمرك وغير مربوطة على بيان مفسوح, لا يمكن إكمال الطلب';
    c_msg_do_no_dcltn   CONSTANT VARCHAR2(200) := 'الحاوية مربوطة على اذن تسليم بالجمرك وغير مربوطة على بيان , لا يمكن إكمال الطلب';
    c_msg_exit_linked   CONSTANT VARCHAR2(200) := 'طلب الإخراج تم ربطه على إذن تسليم آخر برقم ';
    c_msg_unknown_fun   CONSTANT VARCHAR2(200) := 'خطأ داخلي في أكواد الوظائف - إتصل بالمساندة الفنية';  -- EXECUTE_FUNCTION
    -- APEX-only texts (Forms: FRM messages or an empty block) - review at UAT
    c_msg_no_container  CONSTANT VARCHAR2(200) := 'لا توجد حاوية معروضة، أدخل رقم الحاوية أولاً';
    c_msg_no_records    CONSTANT VARCHAR2(200) := 'لا توجد حاوية صادر مفتوحة بهذا الرقم';                 -- FRM-40350
    c_msg_choose_item   CONSTANT VARCHAR2(200) := 'لا توجد أصناف بوالص على هذه الحاوية';                  -- :VBI.BL_SEQ2 NULL
    c_msg_no_delete     CONSTANT VARCHAR2(200) := 'لا يمكن حذف هذا السجل';                                -- FRM-41049
    c_msg_no_exit_req   CONSTANT VARCHAR2(200) := 'لا يوجد طلب إخراج معتمد بهذا الرقم';                   -- LOV_BA_OUT_REQS

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================

    -- ACTIVITY.ADD_ACTIVITY(p_object, p_subject, p_type, p_key) of CIC_LIB.pld -> ACTIVITY_DB with the f345 items
    -- (as SPSS3120 add_activity). Failure: RAISE FORM_TRIGGER_FAILURE (APEX rolls back).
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
        IF activity_db.add_activity(p_object, p_subject, p_type, p_key,
                                    p_curr_port_cd, p_user_id, p_ws_id, v_msg) = 0 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(v_msg);
        END IF;
    END add_activity;

    -- the open container (P0_PAGE_PK = ROWID of VSSL_CNTNRS, URL-safe or not)
    FUNCTION container (p_page_pk IN VARCHAR2) RETURN vssl_cntnrs%ROWTYPE
    IS
        v_row vssl_cntnrs%ROWTYPE;
    BEGIN
        SELECT * INTO v_row FROM vssl_cntnrs vc WHERE vc.ROWID = CHARTOROWID(FORMS_APX.ROWID_FROM_URL(p_page_pk));
        RETURN v_row;
    EXCEPTION
        WHEN NO_DATA_FOUND OR VALUE_ERROR OR SYS_INVALID_ROWID THEN    -- ORA-01410 of CHARTOROWID
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_container);
            RETURN v_row;
    END container;

    -- the current VBI record: the BL item p_bl_seq / p_item_seq of the container (block VBI: VBI.* = VC.* of the
    -- Designer join PORT_CD2 / MFST_TYPE2 / MFST_NBR2 / MFST_DT2 / CNTNR_SEQ)
    FUNCTION bl_item (p_cntnr IN vssl_cntnrs%ROWTYPE, p_bl_seq IN NUMBER, p_item_seq IN NUMBER)
       RETURN vssl_bl_items%ROWTYPE
    IS
        v_row vssl_bl_items%ROWTYPE;
    BEGIN
        SELECT * INTO v_row FROM vssl_bl_items vbi
         WHERE vbi.port_cd = p_cntnr.port_cd AND vbi.mfst_type = p_cntnr.mfst_type AND vbi.mfst_nbr = p_cntnr.mfst_nbr
           AND vbi.mfst_dt = p_cntnr.mfst_dt AND vbi.cntnr_seq = p_cntnr.cntnr_seq
           AND vbi.bl_seq = p_bl_seq AND vbi.item_seq = p_item_seq;
        RETURN v_row;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_choose_item);
            RETURN v_row;
    END bl_item;

    -- the BL of an item (CGFK$QRY_VBI_VBI_VB_FK: L_VB_*); NULL row when none
    FUNCTION bl_of_item (p_item IN vssl_bl_items%ROWTYPE) RETURN vssl_bls%ROWTYPE
    IS
        v_row vssl_bls%ROWTYPE;
    BEGIN
        SELECT * INTO v_row FROM vssl_bls vb
         WHERE vb.port_cd = p_item.port_cd AND vb.mfst_type = p_item.mfst_type AND vb.mfst_nbr = p_item.mfst_nbr
           AND vb.mfst_dt = p_item.mfst_dt AND vb.bl_seq = p_item.bl_seq;
        RETURN v_row;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN v_row;
    END bl_of_item;

    -- number of BL_ITEM_ENTRIES of an item (EXEC_FUNS: VC.MFST_NBR3 / MFST_DT3 / MFST_TYPE3 + VBI.PORT_CD2 / BL_SEQ2 /
    -- ITEM_SEQ2)
    FUNCTION item_entries (p_item IN vssl_bl_items%ROWTYPE) RETURN NUMBER
    IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_count FROM bl_item_entries bie
         WHERE bie.mfst_nbr = p_item.mfst_nbr AND bie.mfst_dt = p_item.mfst_dt AND bie.mfst_type = p_item.mfst_type
           AND bie.port_cd = p_item.port_cd AND bie.bl_seq = p_item.bl_seq AND bie.item_seq = p_item.item_seq;
        RETURN v_count;
    END item_entries;

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================

    -- PU SADR_INI (as SPSS3120 sadr_ini): a received declaration of the BL whose DECINI message has not been sent for
    -- the BL's port contractor -> Tabadul DECINI (EDI_TRG.DATABASE_XML_CREATE) + activity 21-1-166 when LINK_PC_IMPORT is
    -- set and the BL parts are applied. FORMS_DDL('COMMIT') dropped (APEX commits). Forms uses the VBI record of the
    -- cursor (the last record after DO_INSERT_IN_BL_IT_ENTRY).
    PROCEDURE sadr_ini (p_item IN vssl_bl_items%ROWTYPE, p_dcltn_isn IN NUMBER, p_curr_port_cd IN NUMBER,
                        p_user_id IN VARCHAR2, p_ws_id IN VARCHAR2)
    IS
        v_recp_flag        NUMBER;
        v_port_cntrctr_cd  NUMBER;
        v_send_ini         NUMBER;
    BEGIN
        IF p_dcltn_isn IS NULL THEN
            RETURN;     -- SUGGESTION: Forms fails with NO_DATA_FOUND after the entries are committed (statistical
                        -- declaration only); APEX would roll the entries back, so the step is skipped (spec D8)
        END IF;
        SELECT d.recp_flag INTO v_recp_flag FROM declarations d
         WHERE d.port_cd = p_item.port_cd AND d.dcltn_isn = p_dcltn_isn;
        IF v_recp_flag = 1 THEN
            SELECT DISTINCT vb.port_cntrctr_cd INTO v_port_cntrctr_cd FROM vssl_bls vb
             WHERE vb.port_cd = p_item.port_cd AND vb.dcltn_isn = p_dcltn_isn;
            SELECT COUNT(*) INTO v_send_ini FROM msg_hdrs mh
             WHERE mh.msg_type = 'DECINI' AND mh.port_cd = p_item.port_cd AND mh.dcltn_isn = p_dcltn_isn
               AND mh.port_cntrctr_cd = v_port_cntrctr_cd;
            IF v_send_ini = 0
               AND NVL(gnrl.get_customs_setting('LINK_PC_IMPORT', 21), 0) <> 0
               AND lib_usr.prtl_nebras_services.bl_parts_applied(p_item.port_cd, p_dcltn_isn) <> 0 THEN
                edi_trg.database_xml_create(2, 'IDEC_MSG.DecIni', 'DatabaseDecInspectIni', 'DEC', 'DECLARATIONS',
                                            p_dcltn_isn, 'JAVA_P_user_id');
                add_activity(21, 1, 166, p_item.port_cd || '!' || p_dcltn_isn, p_curr_port_cd, p_user_id, p_ws_id);
            END IF;
        END IF;
    END sadr_ini;

    -- the release of a delivery order linked to the newest export container with the same mark (CHECK_BEFORE_INSERT,
    -- WALID ELKATAN 18/04/2018): a released import declaration (status 9) or statistical declaration -> the container
    -- status 1; else the request is refused. FORMS_DDL('COMMIT') dropped (spec D6).
    PROCEDURE check_delivery_order (p_cntnr_mrk IN VARCHAR2)
    IS
        v_port_cd         NUMBER;
        v_mfst_type       NUMBER;
        v_mfst_nbr        NUMBER;
        v_mfst_dt         DATE;
        v_cntnr_seq       NUMBER;
        v_cntnr_sta_cd    NUMBER;
        v_bl_seq          NUMBER;
        v_item_seq        NUMBER;
        v_do_nbr          NUMBER;
        v_do_iss_dt       DATE;
        v_dcltn_isn       NUMBER;
        v_stats_dcltn_isn NUMBER;
        v_dcltn_sta_cd    NUMBER;
    BEGIN
        SELECT vc.port_cd, vc.mfst_type, vc.mfst_nbr, vc.mfst_dt, vc.cntnr_seq, vc.cntnr_sta_cd
          INTO v_port_cd, v_mfst_type, v_mfst_nbr, v_mfst_dt, v_cntnr_seq, v_cntnr_sta_cd
          FROM vssl_cntnrs vc
         WHERE vc.cntnr_mrk = check_delivery_order.p_cntnr_mrk AND vc.mfst_type = 2
           AND vc.mfst_dt = (SELECT MAX(vc2.mfst_dt) FROM vssl_cntnrs vc2
                              WHERE vc2.cntnr_mrk = check_delivery_order.p_cntnr_mrk AND vc2.mfst_type = 2);
        IF v_mfst_nbr IS NULL OR NVL(v_cntnr_sta_cd, 0) <> 0 THEN
            RETURN;
        END IF;
        SELECT vbi.bl_seq, vbi.item_seq INTO v_bl_seq, v_item_seq FROM vssl_bl_items vbi
         WHERE vbi.port_cd = v_port_cd AND vbi.mfst_type = v_mfst_type AND vbi.mfst_nbr = v_mfst_nbr
           AND vbi.mfst_dt = v_mfst_dt AND vbi.cntnr_seq = v_cntnr_seq AND ROWNUM = 1;
        BEGIN
            SELECT sdi.do_nbr, sdi.do_iss_dt INTO v_do_nbr, v_do_iss_dt FROM sea_dlvy_items sdi
             WHERE sdi.port_cd = v_port_cd AND sdi.mfst_type = v_mfst_type AND sdi.mfst_nbr = v_mfst_nbr
               AND sdi.mfst_dt = v_mfst_dt AND sdi.bl_seq = v_bl_seq AND sdi.item_seq = v_item_seq;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                RETURN;                                -- no delivery order: nothing to check
        END;
        BEGIN
            SELECT sdo.dcltn_isn, sdo.stats_dcltn_isn INTO v_dcltn_isn, v_stats_dcltn_isn FROM sea_dlvy_orders sdo
             WHERE sdo.port_cd = v_port_cd AND sdo.do_nbr = v_do_nbr AND sdo.do_iss_dt = v_do_iss_dt;
            IF v_dcltn_isn IS NOT NULL THEN
                SELECT d.dcltn_sta_cd INTO v_dcltn_sta_cd FROM declarations d
                 WHERE d.dcltn_isn = v_dcltn_isn AND d.port_cd = v_port_cd;
                IF v_dcltn_sta_cd = 9 THEN
                    UPDATE vssl_cntnrs vc SET vc.cntnr_sta_cd = 1
                     WHERE vc.port_cd = v_port_cd AND vc.mfst_type = v_mfst_type AND vc.mfst_nbr = v_mfst_nbr
                       AND vc.mfst_dt = v_mfst_dt AND vc.cntnr_mrk = check_delivery_order.p_cntnr_mrk;
                ELSE
                    FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_do_not_free);
                END IF;
            ELSIF v_stats_dcltn_isn IS NOT NULL THEN
                SELECT sd.stats_status INTO v_dcltn_sta_cd FROM stats_dcltns sd
                 WHERE sd.port_cd = v_port_cd AND sd.stats_isn = v_stats_dcltn_isn;
                -- SUGGESTION: Forms compares the ISN, not the status (IF V_STATS_DCLTN_ISN = 7) - kept as in Forms
                IF v_stats_dcltn_isn = 7 THEN
                    UPDATE vssl_cntnrs vc SET vc.cntnr_sta_cd = 1
                     WHERE vc.port_cd = v_port_cd AND vc.mfst_type = v_mfst_type AND vc.mfst_nbr = v_mfst_nbr
                       AND vc.mfst_dt = v_mfst_dt AND vc.cntnr_mrk = check_delivery_order.p_cntnr_mrk;
                ELSE
                    FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_do_not_free);
                END IF;
            END IF;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_do_no_dcltn);
        END;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN                        -- no export container / no item of it: V_MFST_NBR := NULL
            NULL;
    END check_delivery_order;

    -- PU CHECK_BEFORE_INSERT (checks of the current VBI record and the entry items; TERMINATE_FUN = failure)
    PROCEDURE check_before_insert (p_cntnr          IN vssl_cntnrs%ROWTYPE,
                                   p_item           IN vssl_bl_items%ROWTYPE,
                                   p_join_dcltn_nbr IN VARCHAR2,
                                   p_entry_dt       IN DATE,
                                   p_entry_loc_cd   IN NUMBER,
                                   p_exit_req_nbr   IN NUMBER,
                                   p_exit_req_dt    IN DATE,
                                   p_out_item_seq   IN NUMBER)
    IS
        v_bl           vssl_bls%ROWTYPE := bl_of_item(p_item);
        v_24hoursexp   NUMBER := NVL(gnrl.get_customs_setting('24HOURSEXP', 21), 0);
        v_recp_count   NUMBER;
        v_count        NUMBER;
        v_dcltn_nbr    VARCHAR2(30);
        v_dcltn_sta_cd NUMBER;
        v_print_cnt    NUMBER;
    BEGIN
        -- CGFK$QRY_VBI_VBI_VB_FK: DCLTN_DCLTN_NBR / DCLTN_DCLTN_STA_CD / DCLTN_PRINT_CNT of the BL declaration
        BEGIN
            SELECT TO_CHAR(d.dcltn_nbr), d.dcltn_sta_cd, d.print_cnt INTO v_dcltn_nbr, v_dcltn_sta_cd, v_print_cnt
              FROM declarations d WHERE d.port_cd = v_bl.port_cd AND d.dcltn_isn = v_bl.dcltn_isn;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                NULL;
        END;
        -- SEARCH_CNTNR.KEY-NEXT-ITEM (JOIN_EXP_DEC_DATA): the statistical declaration number replaces DCLTN_DCLTN_NBR
        IF p_join_dcltn_nbr IS NOT NULL THEN
            v_dcltn_nbr := p_join_dcltn_nbr;
        END IF;
        IF v_24hoursexp = 1 AND v_bl.dcltn_isn IS NOT NULL THEN
            SELECT COUNT(*) INTO v_recp_count FROM declarations d
             WHERE d.recp_flag = 1 AND d.dcltn_isn = v_bl.dcltn_isn;
            IF v_recp_count = 0 THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_receive_dcltn);
            END IF;
        END IF;
        IF p_item.bl_seq IS NULL THEN
            RETURN;
        END IF;
        IF v_bl.bl_stg_cd < 4 THEN                              -- BL NOT IN REVIEW STATUS
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 218);
        ELSIF v_dcltn_nbr IS NULL THEN                          -- BL NOT ATTACHED TO dcltn
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 995);
        -- SUGGESTION: the second part (status 17 AND status 2) is never true - kept as in Forms
        ELSIF v_dcltn_sta_cd NOT IN (2, 6) OR (v_dcltn_sta_cd = 17 AND v_dcltn_sta_cd = 2) THEN
            IF p_cntnr.mfst_type <> 6 THEN
                FORMS_APX.DISPLAY_ARABIC_ERROR(18, 996);
            END IF;
        ELSIF v_print_cnt < 1 THEN                              -- DCLTN NOT IN PRINTED
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 997);
        END IF;
        IF p_entry_dt IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_entry_dt);
        ELSIF p_entry_loc_cd IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_entry_loc);
        END IF;
        IF p_entry_loc_cd = c_exit_location THEN
            IF p_exit_req_nbr IS NULL THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_exit_nbr);
            END IF;
            IF p_exit_req_dt IS NULL THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_exit_dt);
            END IF;
            IF p_out_item_seq IS NULL THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_out_item);
            END IF;
        END IF;
        SELECT COUNT(*) INTO v_count FROM bl_item_entries bie
         WHERE bie.port_cd = p_item.port_cd AND bie.mfst_type = p_item.mfst_type AND bie.mfst_nbr = p_item.mfst_nbr
           AND bie.mfst_dt = p_item.mfst_dt AND bie.bl_seq = p_item.bl_seq AND bie.item_seq = p_item.item_seq;
        IF v_count > 0 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_entered);
        END IF;
        check_delivery_order(p_cntnr.cntnr_mrk);
    END check_before_insert;

    -- PU DO_INSERT_IN_BL_IT_ENTRY (ALAA FAWZY 28-10-1430): CHECK_BEFORE_INSERT, then one BL_ITEM_ENTRIES row per VBI
    -- record (every item of the container: GO_BLOCK VBI, FIRST_RECORD .. LAST_RECORD), the container movement
    -- (CNTNR_MOVMENT_DM364) and the activities 18-5-40 (container) / 18-24-1 (entry). Returns the last item (the VBI
    -- record of the cursor after the loop). Any other error -> the Forms text 'حدث خطأ أثناء عملية التسجيل'.
    PROCEDURE do_insert_in_bl_it_entry (p_cntnr          IN     vssl_cntnrs%ROWTYPE,
                                        p_item           IN     vssl_bl_items%ROWTYPE,
                                        p_join_dcltn_nbr IN     VARCHAR2,
                                        p_entry_dt       IN     DATE,
                                        p_entry_type_cd  IN     NUMBER,
                                        p_entry_loc_cd   IN     NUMBER,
                                        p_entry_rmrks    IN     VARCHAR2,
                                        p_exit_req_nbr   IN     NUMBER,
                                        p_exit_req_dt    IN     DATE,
                                        p_out_item_seq   IN     NUMBER,
                                        p_curr_port_cd   IN     NUMBER,
                                        p_user_id        IN     VARCHAR2,
                                        p_ws_id          IN     VARCHAR2,
                                        p_last_item         OUT vssl_bl_items%ROWTYPE)
    IS
        v_exit_req_nbr NUMBER;
        v_exit_req_dt  DATE;
        v_out_item_seq NUMBER;
        v_message_code NUMBER;
        v_message_desc VARCHAR2(200);
        v_movement     NUMBER := NVL(gnrl.get_customs_setting('CNTNR_MOVMENT_DM364', 18), 0);
    BEGIN
        check_before_insert(p_cntnr, p_item, p_join_dcltn_nbr, p_entry_dt, p_entry_loc_cd,
                            p_exit_req_nbr, p_exit_req_dt, p_out_item_seq);
        IF p_entry_loc_cd = c_exit_location THEN
            v_exit_req_nbr := p_exit_req_nbr;
            v_exit_req_dt := p_exit_req_dt;
            v_out_item_seq := p_out_item_seq;
        END IF;
        FOR r IN (SELECT vbi.* FROM vssl_bl_items vbi
                   WHERE vbi.port_cd = p_cntnr.port_cd AND vbi.mfst_type = p_cntnr.mfst_type
                     AND vbi.mfst_nbr = p_cntnr.mfst_nbr AND vbi.mfst_dt = p_cntnr.mfst_dt
                     AND vbi.cntnr_seq = p_cntnr.cntnr_seq) LOOP
            INSERT INTO bl_item_entries (port_cd, mfst_type, mfst_nbr, mfst_dt, bl_seq, item_seq, entry_dt, entry_seq,
                                         entry_type_cd, entrd_qty, entrd_wt, entry_loc_cd, entry_rmrks,
                                         exit_req_nbr, exit_req_dt, out_item_seq)
            VALUES (r.port_cd, p_cntnr.mfst_type, p_cntnr.mfst_nbr, p_cntnr.mfst_dt, r.bl_seq, r.item_seq, p_entry_dt,
                    c_entry_seq, p_entry_type_cd, r.actl_qty, r.actl_wgt, p_entry_loc_cd, p_entry_rmrks,
                    v_exit_req_nbr, v_exit_req_dt, v_out_item_seq);
            -- DM-364B Mohamed Shehata 15-12-2018: a CNTNRS_MOVMENTS row for the containers of the entry
            IF v_movement = 1 THEN
                FOR c IN (SELECT DISTINCT vc.cntnr_mrk, vc.cntnr_type_cd
                            FROM vssl_cntnrs vc, vssl_bl_items bi, bl_item_entries e
                           WHERE e.port_cd = r.port_cd AND e.mfst_type = p_cntnr.mfst_type AND e.mfst_nbr = p_cntnr.mfst_nbr
                             AND e.mfst_dt = p_cntnr.mfst_dt AND e.bl_seq = r.bl_seq AND e.item_seq = r.item_seq
                             AND e.entry_dt = do_insert_in_bl_it_entry.p_entry_dt AND e.entry_seq = c_entry_seq
                             AND vc.port_cd = bi.port_cd AND vc.mfst_type = bi.mfst_type AND vc.mfst_nbr = bi.mfst_nbr
                             AND vc.mfst_dt = bi.mfst_dt AND vc.cntnr_seq = bi.cntnr_seq
                             AND bi.port_cd = e.port_cd AND bi.mfst_type = e.mfst_type AND bi.mfst_nbr = e.mfst_nbr
                             AND bi.mfst_dt = e.mfst_dt AND bi.bl_seq = e.bl_seq AND bi.item_seq = e.item_seq) LOOP
                    sea_shpmt.cntnr_movment(r.port_cd, c.cntnr_mrk, c.cntnr_type_cd, 2, 12, v_message_code, v_message_desc);
                END LOOP;
            END IF;
            -- PKEY1 (amjad 10-09-2019): container; PKEY: entry
            add_activity(18, 5, 40, r.port_cd || '!' || p_cntnr.mfst_type || '!' || p_cntnr.mfst_nbr || '!'
                                    || TO_CHAR(p_cntnr.mfst_dt, c_key_date_format) || '!' || p_cntnr.cntnr_seq,
                         p_curr_port_cd, p_user_id, p_ws_id);
            add_activity(18, 24, 1, r.port_cd || '!' || p_cntnr.mfst_type || '!' || p_cntnr.mfst_nbr || '!'
                                    || TO_CHAR(p_cntnr.mfst_dt, c_key_date_format) || '!' || r.bl_seq || '!' || r.item_seq
                                    || '!' || TO_CHAR(p_entry_dt, c_key_date_format) || '!' || c_entry_seq,
                         p_curr_port_cd, p_user_id, p_ws_id);
            p_last_item := r;
        END LOOP;
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE BETWEEN -20999 AND -20000 THEN          -- a check (STR.DISPALERT / DISPARBMSG + TERMINATE_FUN)
                RAISE;
            END IF;
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_insert_error);
    END do_insert_in_bl_it_entry;

    -- PU DEL_BL_IT_ENTRY: no released declaration on the BL of the current item (import status 5 / statistical status 7)
    -- -> the entries are deleted (Forms: FIRST_RECORD .. the cursor record; APEX: every item of the container, spec D5);
    -- else the Forms alert. STANDARD.COMMIT dropped (APEX commits).
    PROCEDURE del_bl_it_entry (p_cntnr IN vssl_cntnrs%ROWTYPE, p_item IN vssl_bl_items%ROWTYPE, p_message OUT VARCHAR2)
    IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_count FROM vssl_bls vb
         WHERE vb.mfst_nbr = p_cntnr.mfst_nbr AND vb.mfst_dt = p_cntnr.mfst_dt AND vb.mfst_type = p_cntnr.mfst_type
           AND vb.port_cd = p_item.port_cd AND vb.bl_seq = p_item.bl_seq
           AND (vb.dcltn_isn IN (SELECT d.dcltn_isn FROM declarations d WHERE d.dcltn_sta_cd = 5)
                OR vb.stats_dcltn_isn IN (SELECT sd.stats_isn FROM stats_dcltns sd WHERE sd.stats_status = 7));
        IF v_count <> 0 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_released);
        END IF;
        DELETE FROM bl_item_entries bie
         WHERE bie.mfst_nbr = p_cntnr.mfst_nbr AND bie.mfst_dt = p_cntnr.mfst_dt AND bie.mfst_type = p_cntnr.mfst_type
           AND (bie.port_cd, bie.bl_seq, bie.item_seq) IN
               (SELECT vbi.port_cd, vbi.bl_seq, vbi.item_seq FROM vssl_bl_items vbi
                 WHERE vbi.port_cd = p_cntnr.port_cd AND vbi.mfst_type = p_cntnr.mfst_type
                   AND vbi.mfst_nbr = p_cntnr.mfst_nbr AND vbi.mfst_dt = p_cntnr.mfst_dt
                   AND vbi.cntnr_seq = p_cntnr.cntnr_seq);
        p_message := c_msg_deleted;
    END del_bl_it_entry;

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
        P_PAGE_PK := FORMS_APX.ROWID_FROM_URL(P_PAGE_PK);   -- URL-safe ROWID of page 314001 -> ROWID
        SELECT COUNT(*) INTO v_cnt FROM vssl_cntnrs vc
         WHERE vc.ROWID = CHARTOROWID(P0_PAGE_PK_CHECK.P_PAGE_PK) AND vc.mfst_type IN (2, 6);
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
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_ENTRY_DT      IN OUT VARCHAR2,
                                      P_ENTRY_TYPE_CD IN OUT NUMBER)
    IS
    BEGIN
        -- :BL_ITEM_ENT.ENTRY_DT := HIJDATE.CUR_HIJ_DATE; :BL_ITEM_ENT.ENTRY_TYPE_CD := 1;
        P_ENTRY_DT := NVL(P_ENTRY_DT, FORMS_APX.HIJRI_TEXT(FORMS_APX.CUR_HIJ_DATE));
        P_ENTRY_TYPE_CD := NVL(P_ENTRY_TYPE_CD, 1);
        -- SET_ITEM_PROPERTY(BTN_LOV / EXIT_REQ_NBR / EXIT_REQ_DT / OUT_ITEM_SEQ, VISIBLE, FALSE): APEX-DA (see below)
    END WHEN_NEW_FORM_INSTANCE;

    -- =========================================================================
    -- BLOCK SEARCH_BLK
    -- =========================================================================
    FUNCTION PRE_QUERY (P_SEARCH_CNTNR IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_rowid VARCHAR2(30);
    BEGIN
        -- block VC WHERE (CNTNR_MRK LIKE :SEARCH_CNTNR, MFST_TYPE IN (2, 6), NVL(CNTNR_STA_CD, 0) IN (0, NULL) = 0)
        -- ORDER BY MFST_DT DESC: the first record of the query
        SELECT x.rid INTO v_rowid
          FROM (SELECT ROWIDTOCHAR(vc.ROWID) rid FROM vssl_cntnrs vc
                 WHERE vc.cntnr_mrk LIKE PRE_QUERY.P_SEARCH_CNTNR AND vc.mfst_type IN (2, 6)
                   AND NVL(vc.cntnr_sta_cd, 0) = 0
                 ORDER BY vc.mfst_dt DESC) x
         WHERE ROWNUM = 1;
        RETURN v_rowid;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_records);   -- Forms FRM-40350 (query caused no records)
            RETURN NULL;
    END PRE_QUERY;

    PROCEDURE SEARCH_CNTNR_KEY_NEXT_ITEM (P_PAGE_PK          IN     VARCHAR2,
                                          P_JOIN_DCLTN_NBR      OUT VARCHAR2,
                                          P_JOIN_DCLTN_DT       OUT VARCHAR2,
                                          P_JOIN_IMPR_NAME      OUT VARCHAR2)
    IS
        v_cntnr           vssl_cntnrs%ROWTYPE;
        v_port_cd         NUMBER;
        v_mfst_type       NUMBER;
        v_mfst_nbr        NUMBER;
        v_mfst_dt         DATE;
        v_cntnr_seq       NUMBER;
        v_bl_seq          NUMBER;
        v_item_seq        NUMBER;
        v_stats_dcltn_isn NUMBER;
        v_impr_expr_nbr   NUMBER;
        v_stats_nbr       NUMBER;
        v_stats_dt        DATE;
    BEGIN
        IF P_PAGE_PK IS NULL OR NVL(gnrl.get_customs_setting('JOIN_EXP_DEC_DATA', 27), 0) <> 1 THEN
            RETURN;
        END IF;
        v_cntnr := container(P_PAGE_PK);   -- :CNTNR_MRK = VC.CNTNR_MRK of the first queried container
        -- the newest open container of the mark (types 3, 5, 2, 6) with a BL on a statistical declaration
        SELECT a.port_cd, a.mfst_type, a.mfst_nbr, a.mfst_dt, a.cntnr_seq
          INTO v_port_cd, v_mfst_type, v_mfst_nbr, v_mfst_dt, v_cntnr_seq
          FROM vssl_cntnrs a, vssl_bls b, vssl_bl_items c
         WHERE a.port_cd = c.port_cd AND a.mfst_type = c.mfst_type AND a.mfst_nbr = c.mfst_nbr AND a.mfst_dt = c.mfst_dt
           AND a.cntnr_seq = c.cntnr_seq AND b.port_cd = c.port_cd AND b.mfst_type = c.mfst_type
           AND b.mfst_nbr = c.mfst_nbr AND b.mfst_dt = c.mfst_dt AND b.bl_seq = c.bl_seq
           AND a.cntnr_mrk = v_cntnr.cntnr_mrk AND b.stats_dcltn_isn IS NOT NULL
           AND a.mfst_type IN (3, 5, 2, 6) AND NVL(a.cntnr_sta_cd, 0) = 0
           AND a.mfst_dt = (SELECT MAX(a2.mfst_dt)
                              FROM vssl_cntnrs a2, vssl_bls b2, vssl_bl_items c2
                             WHERE a2.port_cd = c2.port_cd AND a2.mfst_type = c2.mfst_type AND a2.mfst_nbr = c2.mfst_nbr
                               AND a2.mfst_dt = c2.mfst_dt AND a2.cntnr_seq = c2.cntnr_seq AND b2.port_cd = c2.port_cd
                               AND b2.mfst_type = c2.mfst_type AND b2.mfst_nbr = c2.mfst_nbr AND b2.mfst_dt = c2.mfst_dt
                               AND b2.bl_seq = c2.bl_seq AND a2.cntnr_mrk = v_cntnr.cntnr_mrk
                               AND a2.mfst_type IN (3, 5, 2, 6) AND NVL(a2.cntnr_sta_cd, 0) = 0
                               AND b2.stats_dcltn_isn IS NOT NULL);
        SELECT vbi.bl_seq, vbi.item_seq INTO v_bl_seq, v_item_seq FROM vssl_bl_items vbi
         WHERE vbi.port_cd = v_port_cd AND vbi.mfst_type = v_mfst_type AND vbi.mfst_nbr = v_mfst_nbr
           AND vbi.mfst_dt = v_mfst_dt AND vbi.cntnr_seq = v_cntnr_seq AND ROWNUM = 1;
        SELECT vb.stats_dcltn_isn INTO v_stats_dcltn_isn FROM vssl_bls vb
         WHERE vb.port_cd = v_port_cd AND vb.mfst_type = v_mfst_type AND vb.mfst_nbr = v_mfst_nbr
           AND vb.mfst_dt = v_mfst_dt AND vb.bl_seq = v_bl_seq AND ROWNUM = 1;
        IF v_stats_dcltn_isn IS NOT NULL THEN
            SELECT sd.stats_nbr, sd.stats_dt, sd.impr_expr_nbr INTO v_stats_nbr, v_stats_dt, v_impr_expr_nbr
              FROM stats_dcltns sd WHERE sd.port_cd = v_port_cd AND sd.stats_isn = v_stats_dcltn_isn;
            P_JOIN_DCLTN_NBR := TO_CHAR(v_stats_nbr);
            P_JOIN_DCLTN_DT := FORMS_APX.HIJRI_TEXT(v_stats_dt);
            SELECT imp.arbc_impr_name INTO SEARCH_CNTNR_KEY_NEXT_ITEM.P_JOIN_IMPR_NAME FROM importers imp
             WHERE imp.port_cd = v_port_cd AND imp.impr_nbr = v_impr_expr_nbr;
        END IF;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN                    -- Forms: NULL (the values set before the failing SELECT stay)
            NULL;
    END SEARCH_CNTNR_KEY_NEXT_ITEM;

    -- =========================================================================
    -- BLOCK VC  (query only)
    -- =========================================================================
    PROCEDURE POST_QUERY (P_SEARCH_CNTNR        IN     VARCHAR2,
                          P_PAGE_PK             IN     VARCHAR2,
                          P_MEAN_MFST_TYPE3        OUT VARCHAR2,
                          P_L_CNTT_CNTNR_TYPE      OUT VARCHAR2,
                          P_OPERATION_YARD_IN      OUT VARCHAR2,
                          P_OPERATION_YARD_OUT     OUT VARCHAR2,
                          P_POST_QUERY_MESSAGE     OUT VARCHAR2)
    IS
        v_cntnr    vssl_cntnrs%ROWTYPE := container(P_PAGE_PK);
        v_search   VARCHAR2(100) := NVL(P_SEARCH_CNTNR, v_cntnr.cntnr_mrk);
        v_port_cd  NUMBER;
        v_type     NUMBER;
        v_nbr      NUMBER;
        v_dt       DATE;
        v_seq      NUMBER;
        v_sta      NUMBER;
        v_bl_seq   NUMBER;
        v_item_seq NUMBER;
        v_count    NUMBER;
        v_yard_in  DATE;
        v_yard_out DATE;
        PROCEDURE add_message (p_text IN VARCHAR2) IS
        BEGIN
            P_POST_QUERY_MESSAGE := P_POST_QUERY_MESSAGE || CASE WHEN P_POST_QUERY_MESSAGE IS NOT NULL THEN ' - ' END
                                    || TRIM(p_text);
        END add_message;
    BEGIN
        -- VC.MFST_TYPE3.POST-CHANGE (CGDV$REF_CODES.SOFT_VAL MFST_TYPES) then the POST-QUERY texts of the types 1 .. 5
        BEGIN
            SELECT SUBSTR(rc.rv_meaning, 1, 26) INTO POST_QUERY.P_MEAN_MFST_TYPE3 FROM cg_ref_codes rc
             WHERE rc.rv_domain = 'MFST_TYPES' AND rc.rv_low_value = TO_CHAR(v_cntnr.mfst_type) AND ROWNUM = 1;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                P_MEAN_MFST_TYPE3 := NULL;
        END;
        P_MEAN_MFST_TYPE3 := CASE v_cntnr.mfst_type WHEN 1 THEN 'مانفست وارد' WHEN 2 THEN 'مانفست صادر'
                                                    WHEN 3 THEN 'صادر بترول' WHEN 4 THEN 'مسافنة وارد'
                                                    WHEN 5 THEN 'مسافنة صادر' ELSE P_MEAN_MFST_TYPE3 END;
        -- BASSAM MANSOUR 12/12/2018: the container of the search text already has an entry -> alert (no failure).
        -- SUGGESTION: Forms takes ROWNUM = 1 before the ORDER BY and fails silently (WHEN OTHERS) for a container with
        -- several items - kept as in Forms.
        BEGIN
            SELECT vc.port_cd, vc.mfst_type, vc.mfst_nbr, vc.mfst_dt, vc.cntnr_seq, vc.cntnr_sta_cd
              INTO v_port_cd, v_type, v_nbr, v_dt, v_seq, v_sta
              FROM vssl_cntnrs vc
             WHERE vc.cntnr_mrk LIKE v_search AND vc.mfst_type IN (2, 6) AND NVL(vc.cntnr_sta_cd, 0) = 0 AND ROWNUM = 1;
            SELECT vbi.bl_seq, vbi.item_seq INTO v_bl_seq, v_item_seq FROM vssl_bl_items vbi
             WHERE vbi.port_cd = v_port_cd AND vbi.mfst_type = v_type AND vbi.mfst_nbr = v_nbr
               AND vbi.mfst_dt = v_dt AND vbi.cntnr_seq = v_seq;
            SELECT COUNT(*) INTO v_count FROM bl_item_entries bie
             WHERE bie.port_cd = v_port_cd AND bie.mfst_type = v_type AND bie.mfst_nbr = v_nbr AND bie.mfst_dt = v_dt
               AND bie.bl_seq = v_bl_seq AND bie.item_seq = v_item_seq;
            IF v_count > 0 THEN
                add_message(c_msg_already_out);
            END IF;
        EXCEPTION
            WHEN OTHERS THEN
                NULL;
        END;
        -- MOSTAFA SOLIMAN 14/02/2021 DM-196: setting CNTNR_TIME -> yard times of the container
        IF NVL(gnrl.get_customs_setting('CNTNR_TIME', 18), 0) = 1 THEN
            BEGIN
                SELECT vc.operation_yard_in, vc.operation_yard_out INTO v_yard_in, v_yard_out FROM vssl_cntnrs vc
                 WHERE vc.port_cd = v_cntnr.port_cd AND vc.mfst_type = v_cntnr.mfst_type AND vc.mfst_nbr = v_cntnr.mfst_nbr
                   AND vc.mfst_dt = v_cntnr.mfst_dt AND vc.cntnr_seq = v_cntnr.cntnr_seq;
                P_OPERATION_YARD_IN := TO_CHAR(v_yard_in, c_yard_format);
                P_OPERATION_YARD_OUT := TO_CHAR(v_yard_out, c_yard_format);
            EXCEPTION
                WHEN OTHERS THEN
                    P_OPERATION_YARD_IN := NULL;
                    P_OPERATION_YARD_OUT := NULL;
                    add_message(c_msg_yard_time);
            END;
        END IF;
        -- CGFK$QRY_VC_VC_CT_FK (Des$Form_errors.PUSH when not found)
        IF v_cntnr.cntnr_type_cd IS NOT NULL THEN
            BEGIN
                SELECT l_cntt.cntnr_type INTO POST_QUERY.P_L_CNTT_CNTNR_TYPE FROM cntnr_types l_cntt
                 WHERE l_cntt.cntnr_type_cd = v_cntnr.cntnr_type_cd;
            EXCEPTION
                WHEN NO_DATA_FOUND THEN
                    add_message(c_msg_no_cntnr_type);
            END;
        END IF;
    END POST_QUERY;

    PROCEDURE PRE_DELETE
    IS
    BEGIN
        FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_delete);       -- FRM-41049 (blocks VC / VBI Delete Allowed = false)
    END PRE_DELETE;

    -- =========================================================================
    -- BLOCK BL_ITEM_ENT  (control block)
    -- =========================================================================
    FUNCTION ENTRY_DT_VALIDATION (P_ENTRY_DT IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        -- HDATE := TO_DATE(:System.Cursor_Value); IF NOT HIJDATE.VALID_HIJ_DATE(HDATE) THEN RAISE FORM_TRIGGER_FAILURE
        RETURN FORMS_APX.HIJRI_DATE_ERROR(P_ENTRY_DT);
    END ENTRY_DT_VALIDATION;

    PROCEDURE EXIT_REQ_NBR_VALIDATE_ITEM (P_PAGE_PK            IN     VARCHAR2,
                                          P_DCLTN_AGENT_NBR    IN     NUMBER,
                                          P_EXIT_REQ_NBR       IN OUT NUMBER,
                                          P_EXIT_REQ_DT           OUT VARCHAR2,
                                          P_OUT_ITEM_SEQ          OUT NUMBER,
                                          P_EXIT_REQ_MESSAGE      OUT VARCHAR2)
    IS
        v_cntnr  vssl_cntnrs%ROWTYPE;
        v_dt     DATE;
        v_do_nbr NUMBER;
    BEGIN
        IF P_EXIT_REQ_NBR IS NULL THEN
            RETURN;
        END IF;
        v_cntnr := container(P_PAGE_PK);
        -- LOV form LOV_BA_OUT_REQS (P_IMPR_NBR = :VBI.DCLTN_AGENT_NBR, P_REQ_STA_CD 4): the newest date of the number (D3)
        SELECT MAX(r.otrq_out_req_dt) INTO v_dt FROM ba_out_reqs_vw r
         WHERE r.otrq_port_cd = v_cntnr.port_cd AND r.otrq_out_req_nbr = EXIT_REQ_NBR_VALIDATE_ITEM.P_EXIT_REQ_NBR
           AND r.otrq_req_sta_cd = 4
           AND (EXIT_REQ_NBR_VALIDATE_ITEM.P_DCLTN_AGENT_NBR IS NULL
                OR r.otrq_impr_nbr = EXIT_REQ_NBR_VALIDATE_ITEM.P_DCLTN_AGENT_NBR);
        IF v_dt IS NULL THEN
            P_EXIT_REQ_MESSAGE := c_msg_no_exit_req;
            P_EXIT_REQ_NBR := NULL;
            RETURN;
        END IF;
        -- CALL_OUT_REQ_NBR_LOV: a request already given to a delivery order -> alert (the items are not filled)
        BEGIN
            SELECT sdi.do_nbr INTO v_do_nbr FROM sea_dlvy_items sdi
             WHERE sdi.mfst_port_cd = v_cntnr.port_cd AND sdi.exit_req_nbr = EXIT_REQ_NBR_VALIDATE_ITEM.P_EXIT_REQ_NBR
               AND sdi.exit_req_dt = v_dt AND ROWNUM = 1;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                v_do_nbr := NULL;
        END;
        IF v_do_nbr IS NOT NULL THEN
            P_EXIT_REQ_MESSAGE := c_msg_exit_linked || v_do_nbr;
            P_EXIT_REQ_NBR := NULL;
            RETURN;
        END IF;
        -- SELECT OUT_REQ_NBR, OUT_REQ_DT INTO :BL_ITEM_ENT.EXIT_REQ_NBR, :BL_ITEM_ENT.EXIT_REQ_DT FROM BA_OUT_REQS
        SELECT bor.out_req_dt INTO v_dt FROM ba_out_reqs bor
         WHERE bor.out_req_nbr = EXIT_REQ_NBR_VALIDATE_ITEM.P_EXIT_REQ_NBR AND bor.out_req_dt = v_dt
           AND bor.port_cd = v_cntnr.port_cd;
        P_EXIT_REQ_DT := FORMS_APX.HIJRI_TEXT(v_dt);
        P_OUT_ITEM_SEQ := NULL;      -- CALL_OUT_ITEMS_LOV: the item of the request = Popup LOV LOV_BA_OUT_ITEMS (D4)
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            P_EXIT_REQ_MESSAGE := c_msg_no_exit_req;
            P_EXIT_REQ_NBR := NULL;
    END EXIT_REQ_NBR_VALIDATE_ITEM;

    -- =========================================================================
    -- FUNCTIONS (side menu)
    -- =========================================================================
    FUNCTION ADJ_FUNS (P_PAGE_PK IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        -- PU ADJ_FUNS: NULL (nothing disabled); the functions check the container themselves (EXEC_FUNS)
        RETURN 'ALLOW_CNTNR_ENTRY,DELET_CONTNR_ENTRY';
    END ADJ_FUNS;

    PROCEDURE EXEC_FUNS (FUNCTION_CODE    IN     VARCHAR2,
                         P_PAGE_PK        IN     VARCHAR2,
                         P_BL_SEQ2        IN     NUMBER,
                         P_ITEM_SEQ2      IN     NUMBER,
                         P_JOIN_DCLTN_NBR IN     VARCHAR2,
                         P_ENTRY_DT       IN     VARCHAR2,
                         P_ENTRY_TYPE_CD  IN     NUMBER,
                         P_ENTRY_LOC_CD   IN     NUMBER,
                         P_ENTRY_RMRKS    IN     VARCHAR2,
                         P_EXIT_REQ_NBR   IN     NUMBER,
                         P_EXIT_REQ_DT    IN     VARCHAR2,
                         P_OUT_ITEM_SEQ   IN     NUMBER,
                         P_CURR_PORT_CD   IN     NUMBER,
                         SSO_APP_USER     IN     VARCHAR2,
                         P_GLOBAL_V_WS_ID IN     VARCHAR2,
                         P_MESSAGE           OUT VARCHAR2)
    IS
        v_code      VARCHAR2(50) := UPPER(TRIM(FUNCTION_CODE));
        v_cntnr     vssl_cntnrs%ROWTYPE;
        v_item      vssl_bl_items%ROWTYPE;
        v_last_item vssl_bl_items%ROWTYPE;
        v_count     NUMBER;
    BEGIN
        IF v_code NOT IN ('ALLOW_CNTNR_ENTRY', 'DELET_CONTNR_ENTRY') THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_unknown_fun);  -- TMPLT EXECUTE_FUNCTION: code not found
        END IF;
        v_cntnr := container(P_PAGE_PK);
        -- IF :VBI.BL_SEQ2 IS NOT NULL (Forms: nothing happens without an item; APEX tells why)
        IF P_BL_SEQ2 IS NULL OR P_ITEM_SEQ2 IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_choose_item);
        END IF;
        v_item := bl_item(v_cntnr, P_BL_SEQ2, P_ITEM_SEQ2);
        IF v_code = 'ALLOW_CNTNR_ENTRY' THEN
            IF item_entries(v_item) > 0 THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_used_before);
            END IF;
            do_insert_in_bl_it_entry(v_cntnr, v_item, P_JOIN_DCLTN_NBR, FORMS_APX.HIJRI_TEXT_TO_DATE(P_ENTRY_DT),
                                     P_ENTRY_TYPE_CD, P_ENTRY_LOC_CD, P_ENTRY_RMRKS, P_EXIT_REQ_NBR,
                                     FORMS_APX.HIJRI_TEXT_TO_DATE(P_EXIT_REQ_DT), P_OUT_ITEM_SEQ,
                                     P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID, v_last_item);
            P_MESSAGE := c_msg_done;                            -- STR.DISPALERT('تمت العملية بنجاح', 'INFORMATION')
            sadr_ini(v_last_item, bl_of_item(v_last_item).dcltn_isn, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
            -- the container must go to the X-ray (inspection action 5 with result 9)
            SELECT COUNT(*) INTO v_count FROM vssl_cntnr_inspcts vci
             WHERE vci.port_cd = v_last_item.port_cd AND vci.mfst_type = v_last_item.mfst_type
               AND vci.mfst_nbr = v_last_item.mfst_nbr AND vci.mfst_dt = v_last_item.mfst_dt
               AND vci.cntnr_seq = v_last_item.cntnr_seq AND vci.inspct_actn_cd = 5 AND vci.inspct_result_cd = 9;
            IF v_count > 0 THEN
                P_MESSAGE := P_MESSAGE || ' - ' || TRIM(c_msg_xray) || ' ' || v_cntnr.cntnr_mrk;
            END IF;
        ELSE
            IF item_entries(v_item) = 0 THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_not_entered);
            END IF;
            del_bl_it_entry(v_cntnr, v_item, P_MESSAGE);
        END IF;
    END EXEC_FUNS;

    -- =========================================================================
    -- PACKAGE VERSION   (SELECT SPSS3140.PKG_VERSION FROM dual;)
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
    -- -- APEX-DA: SEARCH_BLK.SEARCH_CNTNR.KEY-NEXT-ITEM -> DA "SEARCH_CNTNR KEY-NEXT-ITEM" (Change): Submit EXECUTE_QUERY
    --    (process EXECUTE-QUERY = PRE_QUERY). The other containers of the query (Forms: next record) = page 0 SEARCH
    --    (page 314001).
    -- -- APEX-DA: the current VBI record = the row selected in the grid VBI (DA "VBI SELECTION CHANGE" sets
    --    P3140_BL_SEQ / P3140_ITEM_SEQ / P3140_DCLTN_AGENT_NBR); the grid selects its first row on load (Forms: the
    --    first record after EXECUTE_QUERY).
    -- -- APEX-DA: BL_ITEM_ENT.ENTRY_LOC_CD.WHEN-LIST-CHANGED (= 4: show EXIT_REQ_NBR / EXIT_REQ_DT / OUT_ITEM_SEQ; else
    --    hide and clear them) -> DA "ENTRY_LOC_CD WHEN-LIST-CHANGED" (also on page load = WHEN-NEW-FORM-INSTANCE
    --    SET_ITEM_PROPERTY VISIBLE FALSE). MAKE_FIELD_ENTRABLE(EXIT_REQ_DT / OUT_ITEM_SEQ, FALSE): EXIT_REQ_DT is a
    --    readonly Text Field; OUT_ITEM_SEQ is the Popup LOV of the request items (D4).
    -- -- APEX-DA: BL_ITEM_ENT.BTN_LOV.WHEN-BUTTON-PRESSED (GO_ITEM EXIT_REQ_NBR; LIST_VALUES) = the button of the Popup LOV.
    -- -- APEX-DA: OPERATION_YARD_IN / OUT KEY-LISTVAL / KEY-F4 (Gregorian calendar) and the Hijri calendars of
    --    MFST_DT3 / DCLTN_DCLTN_DT / EXIT_REQ_DT belong to items that are not entered here - none.
END SPSS3140;
/
SHOW ERRORS
