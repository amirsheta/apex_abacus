-- =============================================================================
-- Package body: SPSS3120   (matches spss3120_spec.sql - f345 standard)
-- Source form : SPSS3120.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 004 (2026-12-02, comments)
-- Author      : Claude Code     Created: 2026-12-01
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK (the page commits),
--        parameters named after their binds without I_ / IO_ / O_; page items P<page>_X -> P_X;
--        inside SQL every parameter is qualified with its member name; identifiers <= 30 bytes; no BOOLEAN in SQL.
-- Layout: CONSTANTS -> PRIVATE HELPERS -> f345 HELPERS -> FORM -> BLOCK VSSL_BL_ITEMS (query, record, items, DML)
--         -> BLOCK BL_ITEM_ENTRIES (items, record, DML) -> FUNCTIONS -> VERSION -> UI LOGIC FOR APEX DYNAMIC ACTIONS.
-- Status: NOT COMPILED.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS3120
AS
    -- ACTIVITY.ADD_ACTIVITY(18, 24, <type>, <key>): system object 18 (sea manifests), subject 24 = BL item entries
    c_activity_object  CONSTANT NUMBER := 18;
    c_subject_entries  CONSTANT NUMBER := 24;
    -- the Forms PKEY dates use the session format of FORM.PRE-FORM (NLS_DATE_FORMAT 'YYYY/MM/DD HH24:MI:SS')
    c_key_date_format  CONSTANT VARCHAR2(30) := 'YYYY/MM/DD HH24:MI:SS';
    c_class_security   CONSTANT NUMBER := 19;        -- :PARAMETER.P_CLASS_CD 19 = customs security section
    c_class_export     CONSTANT NUMBER := 22;        -- :PARAMETER.P_CLASS_CD 22 = export section
    c_mfst_deposit     CONSTANT NUMBER := 6;         -- MFST_TYPE 6 صادر ايداع (no declaration state check)
    c_page_entries     CONSTANT NUMBER := 9014;      -- list dialog LOV_BL_ENTRD_ITEMS

    -- Forms texts (verbatim)
    c_msg_no_container  CONSTANT VARCHAR2(200) := 'لا يوجد حاوية بهذا المسلسل';                   -- POST-QUERY
    c_msg_no_bl         CONSTANT VARCHAR2(200) := 'لا يوجد بوليصة بهذا الرقم';
    c_msg_no_goods_type CONSTANT VARCHAR2(200) := 'لا يوجد نوع بضاعة بهذا الرمز';
    c_msg_no_pkg_type   CONSTANT VARCHAR2(200) := 'لا يوجد وحدة تعبئة بهذا الرمز';
    c_msg_not_received  CONSTANT VARCHAR2(200) := 'يجب إنهاء استقبال البيان';                     -- 24HOURSEXP
    c_msg_qty_error     CONSTANT VARCHAR2(200) := 'خطأ في بيانات الكمية اذا كان الكمية المدخله لجميع الوزن المتبقي';
    c_msg_wt_error      CONSTANT VARCHAR2(200) := 'خطأ في بيانات الوزن اذا كان الوزن المدخل لجميع الكمية المتبقية';
    c_msg_xray          CONSTANT VARCHAR2(200) := ' يجب إدخال الحاوية للاشعة ';                    -- POST-INSERT
    c_msg_auto_remark   CONSTANT VARCHAR2(200) := 'ادخال آلى لجميع طرود البوليصة';                -- ENTR_ALL_BL_ITEMS
    c_msg_unknown_fun   CONSTANT VARCHAR2(200) := 'خطأ داخلي في أكواد الوظائف - إتصل بالمساندة الفنية';   -- EXECUTE_FUNCTION
    -- APEX-only texts (Forms: a block property, the list of a list item or the commit message) - review at UAT
    c_msg_no_record     CONSTANT VARCHAR2(200) := 'لا يوجد صنف مفتوح، اختر الصنف أولاً';
    c_msg_no_delete     CONSTANT VARCHAR2(200) := 'لا يمكن حذف صنف البوليصة من هذه الشاشة؛ لحذف إدخال احذفه من الجدول ثم اضغط حفظ';
    c_msg_location      CONSTANT VARCHAR2(200) := 'جهة الادخال غير مسموحة لهذا المستخدم';           -- D3
    c_msg_saved         CONSTANT VARCHAR2(200) := 'تم الحفظ بنجاح';

    -- BL / declaration data of DISP_BL_DATA and VSSL_BL_ITEMS.POST-QUERY
    TYPE t_bl_state IS RECORD (bl_stg_cd       vssl_bls.bl_stg_cd%TYPE,
                               bl_nbr          vssl_bls.bl_nbr%TYPE,
                               dcltn_isn       vssl_bls.dcltn_isn%TYPE,
                               stats_isn       vssl_bls.stats_dcltn_isn%TYPE,
                               dcltn_nbr       NUMBER,
                               dcltn_dt        DATE,
                               dcltn_sta_cd    NUMBER,
                               dcltn_sta_desc  VARCHAR2(200),
                               print_cnt       NUMBER,
                               edi_sta_cd      NUMBER);

    -- the open item that inserted a BL_ITEM_ENTRIES row in this request (BL_ITEM_ENTRIES_SAVE_ROW -> POST_INSERT)
    g_inserted_page_pk VARCHAR2(30);

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================

    -- ACTIVITY.ADD_ACTIVITY(p_object, p_subject, p_type, p_key) of CIC_LIB.pld -> ACTIVITY_DB with the f345 items
    -- (as SPSS2400 add_activity). Failure: RAISE FORM_TRIGGER_FAILURE (APEX rolls back).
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

    -- the open item (P0_PAGE_PK = ROWID of VSSL_BL_ITEMS); NULL row when none
    FUNCTION item_row (p_page_pk IN VARCHAR2) RETURN vssl_bl_items%ROWTYPE
    IS
        v_row vssl_bl_items%ROWTYPE;
    BEGIN
        IF p_page_pk IS NOT NULL THEN
            SELECT vbi.* INTO v_row FROM vssl_bl_items vbi
             WHERE vbi.ROWID = CHARTOROWID(FORMS_APX.ROWID_FROM_URL(p_page_pk));
        END IF;
        RETURN v_row;
    EXCEPTION
        WHEN NO_DATA_FOUND OR VALUE_ERROR OR SYS_INVALID_ROWID THEN
            RETURN v_row;
    END item_row;

    -- the open item, or FORM_TRIGGER_FAILURE when none (functions, grid save)
    FUNCTION open_item (p_page_pk IN VARCHAR2) RETURN vssl_bl_items%ROWTYPE
    IS
        v_row vssl_bl_items%ROWTYPE := item_row(p_page_pk);
    BEGIN
        IF v_row.item_seq IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_record);
        END IF;
        RETURN v_row;
    END open_item;

    -- PKEY of an entry: PORT_CD!MFST_TYPE!MFST_NBR!MFST_DT!BL_SEQ!ITEM_SEQ!ENTRY_DT!ENTRY_SEQ
    FUNCTION entry_key (p_item IN vssl_bl_items%ROWTYPE, p_entry_dt IN DATE, p_entry_seq IN NUMBER) RETURN VARCHAR2
    IS
    BEGIN
        RETURN p_item.port_cd || '!' || p_item.mfst_type || '!' || p_item.mfst_nbr || '!'
               || TO_CHAR(p_item.mfst_dt, c_key_date_format) || '!' || p_item.bl_seq || '!' || p_item.item_seq || '!'
               || TO_CHAR(p_entry_dt, c_key_date_format) || '!' || p_entry_seq;
    END entry_key;

    -- DISP_BL_DATA / POST-QUERY: the BL and its declaration (DECLARATIONS) or statistical declaration (STATS_DCLTNS)
    FUNCTION bl_state (p_port_cd IN NUMBER, p_mfst_type IN NUMBER, p_mfst_nbr IN NUMBER, p_mfst_dt IN DATE,
                       p_bl_seq IN NUMBER) RETURN t_bl_state
    IS
        v_state t_bl_state;
    BEGIN
        SELECT vb.bl_stg_cd, vb.bl_nbr, vb.dcltn_isn, vb.stats_dcltn_isn
          INTO v_state.bl_stg_cd, v_state.bl_nbr, v_state.dcltn_isn, v_state.stats_isn
          FROM vssl_bls vb
         WHERE vb.port_cd = p_port_cd AND vb.mfst_type = p_mfst_type AND vb.mfst_nbr = p_mfst_nbr
           AND vb.mfst_dt = p_mfst_dt AND vb.bl_seq = p_bl_seq;
        IF v_state.dcltn_isn IS NOT NULL THEN
            SELECT d.dcltn_nbr, d.dcltn_dt, d.dcltn_sta_cd, ds.dcltn_sta_desc, d.print_cnt, d.edi_sta_cd
              INTO v_state.dcltn_nbr, v_state.dcltn_dt, v_state.dcltn_sta_cd, v_state.dcltn_sta_desc,
                   v_state.print_cnt, v_state.edi_sta_cd
              FROM declarations d, dcltn_status ds
             WHERE ds.dcltn_sta_cd (+) = d.dcltn_sta_cd AND ds.dcltn_type_cd (+) = d.dcltn_type_cd
               AND d.port_cd = p_port_cd AND d.dcltn_isn = v_state.dcltn_isn;
        END IF;
        IF v_state.stats_isn IS NOT NULL THEN
            SELECT s.stats_nbr, s.stats_dt, s.stats_status, rc.rv_meaning, s.prnt_cnt, s.edi_sta_cd
              INTO v_state.dcltn_nbr, v_state.dcltn_dt, v_state.dcltn_sta_cd, v_state.dcltn_sta_desc,
                   v_state.print_cnt, v_state.edi_sta_cd
              FROM stats_dcltns s, cg_ref_codes rc
             WHERE rc.rv_low_value (+) = TO_CHAR(s.stats_status) AND rc.rv_domain (+) = 'STATS_STATUS'
               AND s.port_cd = p_port_cd AND s.stats_isn = v_state.stats_isn;
        END IF;
        RETURN v_state;
    END bl_state;

    -- the checks of ITEM_SEQ.WHEN-VALIDATE-ITEM / VSSL_BL_ITEMS.WHEN-NEW-RECORD-INSTANCE (p_detail 0) and of
    -- BL_ITEM_ENTRIES.WHEN-NEW-RECORD-INSTANCE (p_detail 1: declaration receipt, status 17 with EDI 2); first failing
    -- check -> its alert text (MAKE_BLOCK_QUERY_ONLY('BL_ITEM_ENTRIES') + RAISE FORM_TRIGGER_FAILURE), else NULL
    FUNCTION lock_message (p_state IN t_bl_state, p_mfst_type IN NUMBER, p_detail IN NUMBER) RETURN VARCHAR2
    IS
        v_24hoursexp NUMBER;
        v_received   NUMBER;
    BEGIN
        IF p_detail = 1 AND p_state.dcltn_isn IS NOT NULL THEN
            v_24hoursexp := NVL(gnrl.get_customs_setting('24HOURSEXP', 21), 0);
            IF v_24hoursexp = 1 THEN
                SELECT COUNT(*) INTO v_received FROM declarations d
                 WHERE d.recp_flag = 1 AND d.dcltn_isn = p_state.dcltn_isn;
                IF v_received = 0 THEN
                    RETURN c_msg_not_received;                  -- str.dispalert + TERMINATE_FUN
                END IF;
            END IF;
        END IF;
        IF p_state.bl_stg_cd < 4 THEN                          -- BL NOT IN REVIEW STATUS
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 218);
        ELSIF p_state.dcltn_nbr IS NULL THEN                   -- BL NOT ATTACHED TO dcltn
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 995);
        ELSIF (p_state.dcltn_sta_cd NOT IN (2, 6) AND p_state.dcltn_isn IS NOT NULL AND p_mfst_type <> c_mfst_deposit)
           OR (p_state.dcltn_sta_cd NOT IN (2, 3, 4) AND p_state.stats_isn IS NOT NULL AND p_mfst_type <> c_mfst_deposit)
           OR (p_detail = 1 AND p_state.dcltn_sta_cd = 17 AND p_state.edi_sta_cd = 2 AND p_mfst_type <> c_mfst_deposit) THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 996);
        ELSIF p_state.print_cnt < 1 THEN                       -- DCLTN NOT PRINTED (VSSL_BL_ITEMS triggers)
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 997);
        END IF;
        RETURN NULL;
    END lock_message;

    -- DSP_QTYS: entered quantity / weight of the item
    PROCEDURE entered_totals (p_item IN vssl_bl_items%ROWTYPE, p_qty OUT NUMBER, p_wt OUT NUMBER)
    IS
    BEGIN
        SELECT NVL(SUM(bin.entrd_qty), 0), NVL(SUM(bin.entrd_wt), 0) INTO p_qty, p_wt
          FROM bl_item_entries bin
         WHERE bin.port_cd = p_item.port_cd AND bin.mfst_type = p_item.mfst_type AND bin.mfst_nbr = p_item.mfst_nbr
           AND bin.mfst_dt = p_item.mfst_dt AND bin.bl_seq = p_item.bl_seq AND bin.item_seq = p_item.item_seq;
    END entered_totals;

    -- :GLOBAL.LAST_QTY / LAST_WT of ENTRD_QTY / ENTRD_WT.WHEN-NEW-ITEM-INSTANCE: the stored values of the row (0 for a
    -- new row)
    PROCEDURE stored_entry (p_row_id IN VARCHAR2, p_qty OUT NUMBER, p_wt OUT NUMBER)
    IS
    BEGIN
        p_qty := 0;
        p_wt := 0;
        IF p_row_id IS NOT NULL THEN
            SELECT NVL(bin.entrd_qty, 0), NVL(bin.entrd_wt, 0) INTO p_qty, p_wt
              FROM bl_item_entries bin WHERE bin.ROWID = CHARTOROWID(p_row_id);
        END IF;
    EXCEPTION
        WHEN NO_DATA_FOUND OR VALUE_ERROR OR SYS_INVALID_ROWID THEN
            NULL;
    END stored_entry;

    -- REST_QTY / REST_WT of DSP_QTYS (ACTL - entered) and the stored values of the row (LAST_QTY / LAST_WT)
    PROCEDURE balance (p_page_pk IN VARCHAR2, p_row_id IN VARCHAR2, p_item OUT vssl_bl_items%ROWTYPE,
                       p_rest_qty OUT NUMBER, p_rest_wt OUT NUMBER, p_last_qty OUT NUMBER, p_last_wt OUT NUMBER)
    IS
        v_qty NUMBER;
        v_wt  NUMBER;
    BEGIN
        p_item := open_item(p_page_pk);
        entered_totals(p_item, v_qty, v_wt);
        p_rest_qty := p_item.actl_qty - v_qty;
        p_rest_wt := p_item.actl_wgt - v_wt;
        stored_entry(p_row_id, p_last_qty, p_last_wt);
    END balance;

    -- APEX_PAGE.GET_URL of a page with the page items P<page>_<name> that exist on that page (as SPSS2400.page_url)
    -- SUGGESTION: page_url is the same in SPSS2110 / 2120 / 2210 / 2400: a FORMS_APX member would serve all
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

    -- PU SADR_INI: a received declaration of the BL whose DECINI message has not been sent for the BL's port
    -- contractor -> Tabadul DECINI (EDI_TRG.DATABASE_XML_CREATE) + activity 21-1-166 when LINK_PC_IMPORT is set and
    -- the BL parts are applied. FORMS_DDL('COMMIT') dropped (APEX commits). The declaration is required (D5).
    PROCEDURE sadr_ini (p_item IN vssl_bl_items%ROWTYPE, p_dcltn_isn IN NUMBER, p_curr_port_cd IN NUMBER,
                        p_user_id IN VARCHAR2, p_ws_id IN VARCHAR2)
    IS
        v_recp_flag        NUMBER;
        v_port_cntrctr_cd  NUMBER;
        v_send_ini         NUMBER;
    BEGIN
        IF p_dcltn_isn IS NULL THEN
            RETURN;                    -- SUGGESTION: Forms fails with NO_DATA_FOUND (statistical declaration only) - D5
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
        P_PAGE_PK := FORMS_APX.ROWID_FROM_URL(P_PAGE_PK);   -- URL-safe ROWID of page 312001 -> ROWID
        SELECT COUNT(*) INTO v_cnt FROM vssl_bl_items vbi WHERE vbi.ROWID = CHARTOROWID(P0_PAGE_PK_CHECK.P_PAGE_PK);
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
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_CLASS_CD          IN     NUMBER,
                                      P_ENTRY_LOC_DEFAULT    OUT NUMBER)
    IS
    BEGIN
        -- ENTRY_LOC_CD: Initial Value 1; export section (22): :BL_ITEM_ENTRIES.ENTRY_LOC_CD := 3
        P_ENTRY_LOC_DEFAULT := CASE WHEN P_CLASS_CD = c_class_export THEN 3 ELSE 1 END;
        -- the CGDV list of MFST_TYPE is replaced by the types 2 / 6 (LOV LOV_EXPORT_MFST_TYPES); the ENTRY_LOC_CD list of
        -- the class is the validation ENTRY_LOC_CD_VALIDATION; ENTRY_DT := HIJDATE.Cur_Hij_Date is set by the save
    END WHEN_NEW_FORM_INSTANCE;

    -- =========================================================================
    -- BLOCK VSSL_BL_ITEMS - query
    -- =========================================================================
    FUNCTION PRE_QUERY (P_PORT_CD   IN NUMBER,
                        P_MFST_TYPE IN NUMBER,
                        P_MFST_NBR  IN NUMBER,
                        P_MFST_DT   IN VARCHAR2,
                        P_BL_SEQ    IN NUMBER,
                        P_ITEM_SEQ  IN NUMBER)
       RETURN VARCHAR2
    IS
        v_mfst_dt DATE := FORMS_APX.HIJRI_TEXT_TO_DATE(P_MFST_DT);
        v_rowid   VARCHAR2(30);
    BEGIN
        SELECT MIN(ROWIDTOCHAR(vbi.ROWID)) INTO v_rowid FROM vssl_bl_items vbi
         WHERE vbi.port_cd = PRE_QUERY.P_PORT_CD AND vbi.mfst_type = PRE_QUERY.P_MFST_TYPE
           AND vbi.mfst_nbr = PRE_QUERY.P_MFST_NBR AND vbi.mfst_dt = v_mfst_dt
           AND vbi.bl_seq = PRE_QUERY.P_BL_SEQ AND vbi.item_seq = PRE_QUERY.P_ITEM_SEQ;
        RETURN v_rowid;                                   -- NULL: FRM-40301 query caused no records
    END PRE_QUERY;

    PROCEDURE POST_QUERY (P_PORT_CD                   IN     NUMBER,
                          P_MFST_TYPE                 IN     NUMBER,
                          P_MFST_NBR                  IN     NUMBER,
                          P_MFST_DT                   IN     VARCHAR2,
                          P_BL_SEQ                    IN     NUMBER,
                          P_CNTNR_SEQ                 IN     NUMBER,
                          P_GDS_TYPE_CD               IN     NUMBER,
                          P_PKG_TYPE_CD               IN     NUMBER,
                          P_L_CNTT_CNTNR_TYPE            OUT VARCHAR2,
                          P_L_VC_CNTNR_TYPE_CD           OUT NUMBER,
                          P_L_VC_CNTNR_MRK               OUT VARCHAR2,
                          P_L_SHP_VSSL_ARBC_NAME         OUT VARCHAR2,
                          P_L_SDP_PORT_NAME              OUT VARCHAR2,
                          P_L_VM_SHIP_CD                 OUT NUMBER,
                          P_L_VB_DCLTN_ISN               OUT NUMBER,
                          P_L_VB_STATS_DCLTN_ISN         OUT NUMBER,
                          P_L_VB_BL_NBR                  OUT VARCHAR2,
                          P_L_VB_BL_STG_CD               OUT NUMBER,
                          P_L_SGT_GDS_TYPE_DESC          OUT VARCHAR2,
                          P_L_SGT_MARK_REQ               OUT NUMBER,
                          P_L_PT_PKG_TYPE_DESC           OUT VARCHAR2,
                          P_L_DCLTN_DCLTN_NBR            OUT NUMBER,
                          P_L_DCLTN_DCLTN_DT             OUT VARCHAR2,
                          P_L_DCLTN_DCLTN_STA_CD         OUT NUMBER,
                          P_L_DCLTN_ST_STA_DESC    OUT VARCHAR2,
                          P_PRINT_CNT                    OUT NUMBER,
                          P_L_DCLTN_EDI_STA_CD           OUT NUMBER)
    IS
        v_mfst_dt DATE := FORMS_APX.HIJRI_TEXT_TO_DATE(P_MFST_DT);
        v_state   t_bl_state;
    BEGIN
        -- Forms: each look-up runs when its keys are not null; NO_DATA_FOUND -> Des$Form_errors.PUSH 'E' without a
        -- failure (the record stays). Here the message text is shown in the name item (as SPSS2400 / SPSS2410).
        -- CGFK$QRY_VSSL_BL_ITEMS_VBI_VC_ (container mark / type)
        IF P_CNTNR_SEQ IS NOT NULL THEN
            BEGIN
                SELECT l_vc.cntnr_mrk, l_vc.cntnr_type_cd, l_cntt.cntnr_type
                  INTO POST_QUERY.P_L_VC_CNTNR_MRK, POST_QUERY.P_L_VC_CNTNR_TYPE_CD, POST_QUERY.P_L_CNTT_CNTNR_TYPE
                  FROM vssl_cntnrs l_vc, cntnr_types l_cntt
                 WHERE l_vc.port_cd = POST_QUERY.P_PORT_CD AND l_vc.mfst_nbr = POST_QUERY.P_MFST_NBR
                   AND l_vc.mfst_type = POST_QUERY.P_MFST_TYPE AND l_vc.mfst_dt = v_mfst_dt
                   AND l_vc.cntnr_seq = POST_QUERY.P_CNTNR_SEQ
                   AND l_cntt.cntnr_type_cd (+) = l_vc.cntnr_type_cd
                   AND ROWNUM = 1;
            EXCEPTION
                WHEN NO_DATA_FOUND THEN
                    P_L_VC_CNTNR_MRK := c_msg_no_container;
            END;
        END IF;
        -- CGFK$QRY_VSSL_BL_ITEMS_VBI_VB_ (BL, manifest, port, vessel)
        BEGIN
            SELECT l_vm.ship_cd, l_sdp.port_name, l_shp.vssl_arbc_name
              INTO POST_QUERY.P_L_VM_SHIP_CD, POST_QUERY.P_L_SDP_PORT_NAME, POST_QUERY.P_L_SHP_VSSL_ARBC_NAME
              FROM vssl_bls l_vb, vssl_mfsts l_vm, sd_ports l_sdp, ships l_shp
             WHERE l_vb.mfst_type = POST_QUERY.P_MFST_TYPE AND l_vb.mfst_nbr = POST_QUERY.P_MFST_NBR
               AND l_vb.mfst_dt = v_mfst_dt AND l_vb.bl_seq = POST_QUERY.P_BL_SEQ
               AND l_vb.port_cd = POST_QUERY.P_PORT_CD
               AND l_vm.mfst_dt = l_vb.mfst_dt AND l_vm.port_cd = l_vb.port_cd
               AND l_vm.mfst_type = l_vb.mfst_type AND l_vm.mfst_nbr = l_vb.mfst_nbr
               AND l_sdp.port_cd = l_vm.port_cd
               AND l_shp.port_cd = l_vm.port_cd AND l_shp.ship_cd = l_vm.ship_cd
               AND ROWNUM = 1;
            -- the declaration part of POST-QUERY (DECLARATIONS / STATS_DCLTNS of the BL)
            v_state := bl_state(P_PORT_CD, P_MFST_TYPE, P_MFST_NBR, v_mfst_dt, P_BL_SEQ);
            P_L_VB_BL_NBR := v_state.bl_nbr;
            P_L_VB_BL_STG_CD := v_state.bl_stg_cd;
            P_L_VB_DCLTN_ISN := v_state.dcltn_isn;
            P_L_VB_STATS_DCLTN_ISN := v_state.stats_isn;
            P_L_DCLTN_DCLTN_NBR := v_state.dcltn_nbr;
            P_L_DCLTN_DCLTN_DT := FORMS_APX.HIJRI_TEXT(v_state.dcltn_dt);
            P_L_DCLTN_DCLTN_STA_CD := v_state.dcltn_sta_cd;
            P_L_DCLTN_ST_STA_DESC := v_state.dcltn_sta_desc;
            P_PRINT_CNT := v_state.print_cnt;
            P_L_DCLTN_EDI_STA_CD := v_state.edi_sta_cd;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                P_L_VB_BL_NBR := c_msg_no_bl;
        END;
        -- CGFK$QRY_VSSL_BL_ITEMS_VBI_SGT (goods type)
        IF P_GDS_TYPE_CD IS NOT NULL THEN
            SELECT MAX(l_sgt.mark_req), NVL(MAX(l_sgt.gds_type_desc), c_msg_no_goods_type)
              INTO POST_QUERY.P_L_SGT_MARK_REQ, POST_QUERY.P_L_SGT_GDS_TYPE_DESC
              FROM sea_goods_types l_sgt
             WHERE l_sgt.gds_type_cd = POST_QUERY.P_GDS_TYPE_CD;
        END IF;
        -- CGFK$QRY_VSSL_BL_ITEMS_VBI_PT_ (package type)
        IF P_PKG_TYPE_CD IS NOT NULL THEN
            SELECT NVL(MAX(l_pt.pkg_type_desc), c_msg_no_pkg_type) INTO POST_QUERY.P_L_PT_PKG_TYPE_DESC
              FROM pkg_types l_pt
             WHERE l_pt.pkg_type_cd = POST_QUERY.P_PKG_TYPE_CD;
        END IF;
    END POST_QUERY;

    -- =========================================================================
    -- BLOCK VSSL_BL_ITEMS - record
    -- =========================================================================
    PROCEDURE WHEN_CREATE_RECORD (P_CURR_PORT_CD    IN     NUMBER,
                                  P_PORT_CD            OUT NUMBER,
                                  P_L_SDP_PORT_NAME    OUT VARCHAR2)
    IS
    BEGIN
        P_PORT_CD := P_CURR_PORT_CD;                         -- :VSSL_BL_ITEMS.PORT_CD := :PARAMETER.P_CURR_PORT_CD
        SELECT MAX(sdp.port_name) INTO WHEN_CREATE_RECORD.P_L_SDP_PORT_NAME
          FROM sd_ports sdp WHERE sdp.port_cd = WHEN_CREATE_RECORD.P_CURR_PORT_CD;
        -- INTRFACE.MAKE_FIELD_ENTRABLE('VSSL_BL_ITEMS.PORT_CD', FALSE): PORT_CD is a readonly item
    END WHEN_CREATE_RECORD;

    PROCEDURE WHEN_NEW_RECORD_INSTANCE (P_PAGE_PK        IN     VARCHAR2,
                                        P_TOT_ENTRD_QTY     OUT NUMBER,
                                        P_REST_QTY          OUT NUMBER,
                                        P_TOT_ENTRD_WT      OUT NUMBER,
                                        P_REST_WT           OUT NUMBER,
                                        P_ENTRIES_LOCKED    OUT VARCHAR2)
    IS
        v_item vssl_bl_items%ROWTYPE := item_row(P_PAGE_PK);
    BEGIN
        IF v_item.item_seq IS NULL THEN
            RETURN;
        END IF;
        -- DSP_QTYS
        entered_totals(v_item, P_TOT_ENTRD_QTY, P_TOT_ENTRD_WT);
        P_REST_QTY := v_item.actl_qty - P_TOT_ENTRD_QTY;
        P_REST_WT := v_item.actl_wgt - P_TOT_ENTRD_WT;
        -- the checks of both WHEN-NEW-RECORD-INSTANCE triggers (union; first failing check)
        P_ENTRIES_LOCKED := lock_message(bl_state(v_item.port_cd, v_item.mfst_type, v_item.mfst_nbr, v_item.mfst_dt,
                                                  v_item.bl_seq), v_item.mfst_type, 1);
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            P_ENTRIES_LOCKED := c_msg_no_bl;                   -- the BL of the item is missing
    END WHEN_NEW_RECORD_INSTANCE;

    -- =========================================================================
    -- BLOCK VSSL_BL_ITEMS - items (navigation order)
    -- =========================================================================
    FUNCTION MFST_NBR_VALIDATION (P_PORT_CD   IN NUMBER,
                                  P_MFST_TYPE IN NUMBER,
                                  P_MFST_NBR  IN NUMBER)
       RETURN VARCHAR2
    IS
        v_count NUMBER;
    BEGIN
        IF P_MFST_NBR IS NULL THEN                            -- Required: checked by the validation REQUIRED
            RETURN NULL;
        END IF;
        SELECT COUNT(vm.mfst_nbr) INTO v_count FROM vssl_mfsts vm
         WHERE vm.port_cd = MFST_NBR_VALIDATION.P_PORT_CD AND vm.mfst_type = MFST_NBR_VALIDATION.P_MFST_TYPE
           AND vm.mfst_nbr = MFST_NBR_VALIDATION.P_MFST_NBR;
        IF v_count = 0 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 570);         -- STR.DISPARBMSG(18, 570, 'ERROR') + FTF
        END IF;
        RETURN NULL;
    END MFST_NBR_VALIDATION;

    PROCEDURE MFST_NBR_WHEN_VALIDATE_ITEM (P_PORT_CD              IN     NUMBER,
                                           P_MFST_TYPE            IN     NUMBER,
                                           P_MFST_NBR             IN     NUMBER,
                                           P_MFST_DT              IN OUT VARCHAR2,
                                           P_L_SHP_VSSL_ARBC_NAME    OUT VARCHAR2,
                                           P_MFST_EXISTS             OUT VARCHAR2)
    IS
        v_count NUMBER;
        v_date  DATE;
    BEGIN
        P_MFST_EXISTS := 'N';
        FORMS_APX.CHECK_ERROR(MFST_NBR_VALIDATION(P_PORT_CD, P_MFST_TYPE, P_MFST_NBR));
        SELECT COUNT(vm.mfst_nbr), MAX(vm.mfst_dt) INTO v_count, v_date FROM vssl_mfsts vm
         WHERE vm.port_cd = MFST_NBR_WHEN_VALIDATE_ITEM.P_PORT_CD
           AND vm.mfst_type = MFST_NBR_WHEN_VALIDATE_ITEM.P_MFST_TYPE
           AND vm.mfst_nbr = MFST_NBR_WHEN_VALIDATE_ITEM.P_MFST_NBR;
        IF v_count > 1 AND P_MFST_DT IS NULL THEN
            P_MFST_EXISTS := 'M';                               -- CALL_MFSTS_LOV (not called since 003)
            RETURN;
        ELSIF v_count = 1 THEN
            P_MFST_DT := FORMS_APX.HIJRI_TEXT(v_date);          -- SELECT MFST_DT INTO :VSSL_BL_ITEMS.MFST_DT
        END IF;
        -- vessel of the manifest (SHIPS.VSSL_ARBC_NAME); WHEN OTHERS -> RAISE FORM_TRIGGER_FAILURE in Forms
        SELECT MAX(shp.vssl_arbc_name) INTO MFST_NBR_WHEN_VALIDATE_ITEM.P_L_SHP_VSSL_ARBC_NAME
          FROM vssl_mfsts vm, ships shp
         WHERE vm.port_cd = MFST_NBR_WHEN_VALIDATE_ITEM.P_PORT_CD
           AND vm.mfst_type = MFST_NBR_WHEN_VALIDATE_ITEM.P_MFST_TYPE
           AND vm.mfst_nbr = MFST_NBR_WHEN_VALIDATE_ITEM.P_MFST_NBR
           AND vm.mfst_dt = FORMS_APX.HIJRI_TEXT_TO_DATE(MFST_NBR_WHEN_VALIDATE_ITEM.P_MFST_DT)
           AND shp.port_cd = vm.port_cd AND shp.ship_cd = vm.ship_cd;
        P_MFST_EXISTS := 'Y';
    END MFST_NBR_WHEN_VALIDATE_ITEM;

    FUNCTION BL_SEQ_VALIDATION (P_PORT_CD   IN NUMBER,
                                P_MFST_TYPE IN NUMBER,
                                P_MFST_NBR  IN NUMBER,
                                P_MFST_DT   IN VARCHAR2,
                                P_BL_SEQ    IN NUMBER)
       RETURN VARCHAR2
    IS
        v_count NUMBER;
    BEGIN
        IF P_BL_SEQ IS NULL THEN                              -- Required: checked by the validation REQUIRED
            RETURN NULL;
        END IF;
        -- DISP_BL_DATA: the BL (SELECT ... INTO) and its first item (ROWNUM = 1); NO_DATA_FOUND -> 18-440
        SELECT COUNT(*) INTO v_count FROM vssl_bls vb
         WHERE vb.port_cd = BL_SEQ_VALIDATION.P_PORT_CD AND vb.mfst_type = BL_SEQ_VALIDATION.P_MFST_TYPE
           AND vb.mfst_nbr = BL_SEQ_VALIDATION.P_MFST_NBR
           AND vb.mfst_dt = FORMS_APX.HIJRI_TEXT_TO_DATE(BL_SEQ_VALIDATION.P_MFST_DT)
           AND vb.bl_seq = BL_SEQ_VALIDATION.P_BL_SEQ
           AND EXISTS (SELECT 1 FROM vssl_bl_items vbi
                        WHERE vbi.port_cd = vb.port_cd AND vbi.mfst_type = vb.mfst_type AND vbi.mfst_nbr = vb.mfst_nbr
                          AND vbi.mfst_dt = vb.mfst_dt AND vbi.bl_seq = vb.bl_seq);
        IF v_count = 0 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 440);         -- STR.DISPARBMSG(18, 440, 'ERROR') + FTF
        END IF;
        RETURN NULL;
    END BL_SEQ_VALIDATION;

    PROCEDURE BL_SEQ_WHEN_VALIDATE_ITEM (P_PORT_CD   IN     NUMBER,
                                         P_MFST_TYPE IN     NUMBER,
                                         P_MFST_NBR  IN     NUMBER,
                                         P_MFST_DT   IN     VARCHAR2,
                                         P_BL_SEQ    IN     NUMBER,
                                         P_ITEM_SEQ     OUT NUMBER,
                                         P_BL_EXISTS    OUT VARCHAR2)
    IS
    BEGIN
        P_BL_EXISTS := 'N';
        FORMS_APX.CHECK_ERROR(BL_SEQ_VALIDATION(P_PORT_CD, P_MFST_TYPE, P_MFST_NBR, P_MFST_DT, P_BL_SEQ));
        -- SELECT item_seq INTO :VSSL_BL_ITEMS.ITEM_SEQ ... AND ROWNUM = 1 (any item; here the first sequence)
        SELECT MIN(vbi.item_seq) INTO BL_SEQ_WHEN_VALIDATE_ITEM.P_ITEM_SEQ FROM vssl_bl_items vbi
         WHERE vbi.port_cd = BL_SEQ_WHEN_VALIDATE_ITEM.P_PORT_CD AND vbi.mfst_type = BL_SEQ_WHEN_VALIDATE_ITEM.P_MFST_TYPE
           AND vbi.mfst_nbr = BL_SEQ_WHEN_VALIDATE_ITEM.P_MFST_NBR
           AND vbi.mfst_dt = FORMS_APX.HIJRI_TEXT_TO_DATE(BL_SEQ_WHEN_VALIDATE_ITEM.P_MFST_DT)
           AND vbi.bl_seq = BL_SEQ_WHEN_VALIDATE_ITEM.P_BL_SEQ;
        P_BL_EXISTS := 'Y';                                     -- the item is opened by EXECUTE_QUERY
    END BL_SEQ_WHEN_VALIDATE_ITEM;

    FUNCTION ITEM_SEQ_VALIDATION (P_PORT_CD   IN NUMBER,
                                  P_MFST_TYPE IN NUMBER,
                                  P_MFST_NBR  IN NUMBER,
                                  P_MFST_DT   IN VARCHAR2,
                                  P_BL_SEQ    IN NUMBER,
                                  P_ITEM_SEQ  IN NUMBER)
       RETURN VARCHAR2
    IS
        v_mfst_dt DATE := FORMS_APX.HIJRI_TEXT_TO_DATE(P_MFST_DT);
        v_message VARCHAR2(4000);
        v_count   NUMBER;
    BEGIN
        IF P_ITEM_SEQ IS NULL OR P_BL_SEQ IS NULL THEN
            RETURN NULL;
        END IF;
        BEGIN
            v_message := lock_message(bl_state(P_PORT_CD, P_MFST_TYPE, P_MFST_NBR, v_mfst_dt, P_BL_SEQ), P_MFST_TYPE, 0);
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                RETURN FORMS_APX.ARABIC_MESSAGE(18, 440);
        END;
        IF v_message IS NOT NULL THEN
            RETURN v_message;                                   -- MAKE_BLOCK_QUERY_ONLY + RAISE FORM_TRIGGER_FAILURE
        END IF;
        -- DISP_ITEM_DATA (VSSL_BL_ITEMS joined with SEA_GOODS_TYPES and PKG_TYPES); NO_DATA_FOUND -> 18-440
        SELECT COUNT(*) INTO v_count FROM vssl_bl_items vbi, sea_goods_types gt, pkg_types pt
         WHERE vbi.port_cd = ITEM_SEQ_VALIDATION.P_PORT_CD AND vbi.mfst_type = ITEM_SEQ_VALIDATION.P_MFST_TYPE
           AND vbi.mfst_nbr = ITEM_SEQ_VALIDATION.P_MFST_NBR AND vbi.mfst_dt = v_mfst_dt
           AND vbi.bl_seq = ITEM_SEQ_VALIDATION.P_BL_SEQ AND vbi.item_seq = ITEM_SEQ_VALIDATION.P_ITEM_SEQ
           AND gt.gds_type_cd = vbi.gds_type_cd AND pt.pkg_type_cd = vbi.pkg_type_cd;
        IF v_count = 0 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 440);
        END IF;
        RETURN NULL;
    END ITEM_SEQ_VALIDATION;

    PROCEDURE ITEM_SEQ_WHEN_VALIDATE_ITEM (P_PORT_CD     IN     NUMBER,
                                           P_MFST_TYPE   IN     NUMBER,
                                           P_MFST_NBR    IN     NUMBER,
                                           P_MFST_DT     IN     VARCHAR2,
                                           P_BL_SEQ      IN     NUMBER,
                                           P_ITEM_SEQ    IN     NUMBER,
                                           P_ITEM_EXISTS    OUT VARCHAR2)
    IS
    BEGIN
        P_ITEM_EXISTS := 'N';
        FORMS_APX.CHECK_ERROR(ITEM_SEQ_VALIDATION(P_PORT_CD, P_MFST_TYPE, P_MFST_NBR, P_MFST_DT, P_BL_SEQ, P_ITEM_SEQ));
        IF P_ITEM_SEQ IS NOT NULL AND P_BL_SEQ IS NOT NULL THEN
            P_ITEM_EXISTS := 'Y';                              -- disp_item_data -> EXECUTE_QUERY
        END IF;
    END ITEM_SEQ_WHEN_VALIDATE_ITEM;

    -- =========================================================================
    -- BLOCK VSSL_BL_ITEMS - DML
    -- =========================================================================
    PROCEDURE KEY_DELREC
    IS
    BEGIN
        FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_delete);       -- Delete Allowed = false on VSSL_BL_ITEMS
    END KEY_DELREC;

    -- =========================================================================
    -- BLOCK BL_ITEM_ENTRIES - items (grid columns)
    -- =========================================================================
    FUNCTION ENTRY_LOC_CD_VALIDATION (P_CLASS_CD   IN NUMBER,
                                      ENTRY_LOC_CD IN NUMBER)
       RETURN VARCHAR2
    IS
    BEGIN
        -- WHEN-NEW-FORM-INSTANCE populate_list_with_query: class 19 -> RV_LOW_VALUE IN ('1'), class 22 -> ('2', '3')
        IF (P_CLASS_CD = c_class_security AND ENTRY_LOC_CD <> 1)
           OR (P_CLASS_CD = c_class_export AND ENTRY_LOC_CD NOT IN (2, 3)) THEN
            RETURN c_msg_location;
        END IF;
        RETURN NULL;
    END ENTRY_LOC_CD_VALIDATION;

    PROCEDURE ENTRY_TYPE_CD_VALIDATE_ITEM (P_PAGE_PK     IN     VARCHAR2,
                                           ENTRY_TYPE_CD IN     NUMBER,
                                           ENTRD_QTY     IN OUT NUMBER,
                                           ENTRD_WT      IN OUT NUMBER)
    IS
        v_item     vssl_bl_items%ROWTYPE;
        v_rest_qty NUMBER;
        v_rest_wt  NUMBER;
        v_last_qty NUMBER;
        v_last_wt  NUMBER;
    BEGIN
        IF ENTRY_TYPE_CD = 1 THEN                              -- full container: the remaining quantity / weight
            balance(P_PAGE_PK, NULL, v_item, v_rest_qty, v_rest_wt, v_last_qty, v_last_wt);
            ENTRD_QTY := v_rest_qty;                           -- :ENTRD_QTY := :REST_QTY
            ENTRD_WT := v_rest_wt;                             -- :ENTRD_WT := :REST_WT
        END IF;
        -- APEX-DA: MAKE_FIELD_ENTRABLE ENTRD_QTY / ENTRD_WT FALSE (type 1) / TRUE - not converted (grid cell); the
        -- values are checked by the row validations
    END ENTRY_TYPE_CD_VALIDATE_ITEM;

    FUNCTION ENTRD_QTY_VALIDATION (P_PAGE_PK IN VARCHAR2,
                                   ROW_ID    IN VARCHAR2,
                                   ENTRD_QTY IN NUMBER)
       RETURN VARCHAR2
    IS
        v_item     vssl_bl_items%ROWTYPE;
        v_rest_qty NUMBER;
        v_rest_wt  NUMBER;
        v_last_qty NUMBER;
        v_last_wt  NUMBER;
    BEGIN
        IF ENTRD_QTY IS NULL THEN
            RETURN NULL;
        END IF;
        balance(P_PAGE_PK, ROW_ID, v_item, v_rest_qty, v_rest_wt, v_last_qty, v_last_wt);
        IF ENTRD_QTY > v_rest_qty + v_last_qty THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 211);         -- more than the item's remaining quantity
        ELSIF ENTRD_QTY <= 0 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 212);
        END IF;
        RETURN NULL;
    END ENTRD_QTY_VALIDATION;

    PROCEDURE ENTRD_QTY_WHEN_VALIDATE_ITEM (P_PAGE_PK     IN     VARCHAR2,
                                            ROW_ID        IN     VARCHAR2,
                                            ENTRD_QTY     IN     NUMBER,
                                            ENTRD_WT      IN OUT NUMBER,
                                            ENTRY_TYPE_CD IN OUT NUMBER)
    IS
        v_item     vssl_bl_items%ROWTYPE;
        v_rest_qty NUMBER;
        v_rest_wt  NUMBER;
        v_last_qty NUMBER;
        v_last_wt  NUMBER;
    BEGIN
        IF ENTRD_QTY IS NULL THEN
            RETURN;
        END IF;
        FORMS_APX.CHECK_ERROR(ENTRD_QTY_VALIDATION(P_PAGE_PK, ROW_ID, ENTRD_QTY));
        balance(P_PAGE_PK, ROW_ID, v_item, v_rest_qty, v_rest_wt, v_last_qty, v_last_wt);
        IF ENTRD_QTY = v_rest_qty THEN                          -- Forms compares with REST_QTY (without LAST_QTY)
            ENTRD_WT := v_rest_wt;                              -- + MAKE_FIELD_ENTRABLE('ENTRD_WT', FALSE)
        END IF;
        IF ENTRD_QTY < v_item.actl_qty THEN
            ENTRY_TYPE_CD := 2;                                 -- part of the item: طرود
        END IF;
    END ENTRD_QTY_WHEN_VALIDATE_ITEM;

    FUNCTION ENTRD_WT_VALIDATION (P_PAGE_PK  IN VARCHAR2,
                                  ROW_ID     IN VARCHAR2,
                                  ENTRD_WT   IN NUMBER,
                                  P_CLASS_CD IN NUMBER)
       RETURN VARCHAR2
    IS
        v_item     vssl_bl_items%ROWTYPE;
        v_rest_qty NUMBER;
        v_rest_wt  NUMBER;
        v_last_qty NUMBER;
        v_last_wt  NUMBER;
    BEGIN
        IF ENTRD_WT IS NULL THEN
            RETURN NULL;
        END IF;
        balance(P_PAGE_PK, ROW_ID, v_item, v_rest_qty, v_rest_wt, v_last_qty, v_last_wt);
        IF ENTRD_WT > v_rest_wt + v_last_wt THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 213);         -- more than the item's remaining weight
        ELSIF ENTRD_WT <= 0 AND NVL(P_CLASS_CD, 0) <> c_class_security THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 214);
        END IF;
        RETURN NULL;
    END ENTRD_WT_VALIDATION;

    PROCEDURE ENTRD_WT_WHEN_VALIDATE_ITEM (P_PAGE_PK  IN     VARCHAR2,
                                           ROW_ID     IN     VARCHAR2,
                                           ENTRD_WT   IN     NUMBER,
                                           P_CLASS_CD IN     NUMBER,
                                           ENTRD_QTY  IN OUT NUMBER)
    IS
        v_item     vssl_bl_items%ROWTYPE;
        v_rest_qty NUMBER;
        v_rest_wt  NUMBER;
        v_last_qty NUMBER;
        v_last_wt  NUMBER;
    BEGIN
        IF ENTRD_WT IS NULL THEN
            RETURN;
        END IF;
        FORMS_APX.CHECK_ERROR(ENTRD_WT_VALIDATION(P_PAGE_PK, ROW_ID, ENTRD_WT, P_CLASS_CD));
        balance(P_PAGE_PK, ROW_ID, v_item, v_rest_qty, v_rest_wt, v_last_qty, v_last_wt);
        IF ENTRD_WT = v_rest_wt THEN                            -- Forms compares with REST_WT (without LAST_WT)
            ENTRD_QTY := v_rest_qty;                            -- + MAKE_FIELD_ENTRABLE('ENTRD_QTY', FALSE)
        END IF;
    END ENTRD_WT_WHEN_VALIDATE_ITEM;

    -- =========================================================================
    -- BLOCK BL_ITEM_ENTRIES - record
    -- =========================================================================
    FUNCTION BL_ENTRIES_VALIDATE_RECORD (P_PAGE_PK IN VARCHAR2,
                                         ROW_ID    IN VARCHAR2,
                                         ENTRD_QTY IN NUMBER,
                                         ENTRD_WT  IN NUMBER)
       RETURN VARCHAR2
    IS
        v_item     vssl_bl_items%ROWTYPE;
        v_rest_qty NUMBER;
        v_rest_wt  NUMBER;
        v_last_qty NUMBER;
        v_last_wt  NUMBER;
    BEGIN
        balance(P_PAGE_PK, ROW_ID, v_item, v_rest_qty, v_rest_wt, v_last_qty, v_last_wt);
        IF ENTRD_WT = v_rest_wt + v_last_wt AND ENTRD_QTY != v_rest_qty + v_last_qty THEN
            RETURN c_msg_qty_error;                             -- STR.DISPALERT(..., 'ERROR') + FTF
        ELSIF ENTRD_WT != v_rest_wt + v_last_wt AND ENTRD_QTY = v_rest_qty + v_last_qty THEN
            RETURN c_msg_wt_error;
        END IF;
        RETURN NULL;
    END BL_ENTRIES_VALIDATE_RECORD;

    -- =========================================================================
    -- BLOCK BL_ITEM_ENTRIES - DML
    -- =========================================================================
    PROCEDURE BL_ITEM_ENTRIES_SAVE_ROW (APEX$ROW_STATUS  IN VARCHAR2,
                                        ROW_ID           IN VARCHAR2,
                                        P_PAGE_PK        IN VARCHAR2,
                                        ENTRY_LOC_CD     IN NUMBER,
                                        ENTRY_TYPE_CD    IN NUMBER,
                                        ENTRD_QTY        IN NUMBER,
                                        ENTRD_WT         IN NUMBER,
                                        ENTRY_RMRKS      IN VARCHAR2,
                                        P_CURR_PORT_CD   IN NUMBER,
                                        SSO_APP_USER     IN VARCHAR2,
                                        P_GLOBAL_V_WS_ID IN VARCHAR2)
    IS
        v_item  vssl_bl_items%ROWTYPE := open_item(P_PAGE_PK);
        v_entry bl_item_entries%ROWTYPE;
    BEGIN
        IF APEX$ROW_STATUS = 'C' THEN
            -- PRE-INSERT: ENTRY_DT := HIJDATE.Cur_Hij_Date; ENTRY_SEQ := MAX + 1 of the item and the day; activity 1
            v_entry.entry_dt := FORMS_APX.CUR_HIJ_DATE;
            SELECT NVL(MAX(bin.entry_seq) + 1, 1) INTO v_entry.entry_seq FROM bl_item_entries bin
             WHERE bin.port_cd = v_item.port_cd AND bin.mfst_type = v_item.mfst_type AND bin.mfst_nbr = v_item.mfst_nbr
               AND bin.mfst_dt = v_item.mfst_dt AND bin.bl_seq = v_item.bl_seq AND bin.item_seq = v_item.item_seq
               AND bin.entry_dt = v_entry.entry_dt;
            add_activity(c_activity_object, c_subject_entries, 1, entry_key(v_item, v_entry.entry_dt, v_entry.entry_seq),
                         P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
            INSERT INTO bl_item_entries (port_cd, mfst_type, mfst_nbr, mfst_dt, bl_seq, item_seq, entry_dt, entry_seq,
                                         entry_loc_cd, entry_type_cd, entrd_qty, entrd_wt, entry_rmrks)
            VALUES (v_item.port_cd, v_item.mfst_type, v_item.mfst_nbr, v_item.mfst_dt, v_item.bl_seq, v_item.item_seq,
                    v_entry.entry_dt, v_entry.entry_seq, BL_ITEM_ENTRIES_SAVE_ROW.ENTRY_LOC_CD,
                    BL_ITEM_ENTRIES_SAVE_ROW.ENTRY_TYPE_CD, BL_ITEM_ENTRIES_SAVE_ROW.ENTRD_QTY,
                    BL_ITEM_ENTRIES_SAVE_ROW.ENTRD_WT, BL_ITEM_ENTRIES_SAVE_ROW.ENTRY_RMRKS);
            g_inserted_page_pk := P_PAGE_PK;                    -- POST-INSERT runs after the grid save
            RETURN;
        END IF;
        SELECT bin.* INTO v_entry FROM bl_item_entries bin WHERE bin.ROWID = CHARTOROWID(BL_ITEM_ENTRIES_SAVE_ROW.ROW_ID);
        IF APEX$ROW_STATUS = 'U' THEN
            -- PRE-UPDATE: activity 2 (CHK_DCLTN_ATTCH is commented out in Forms); UPD columns of the table usage
            add_activity(c_activity_object, c_subject_entries, 2, entry_key(v_item, v_entry.entry_dt, v_entry.entry_seq),
                         P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
            UPDATE bl_item_entries bin
               SET bin.entry_loc_cd = BL_ITEM_ENTRIES_SAVE_ROW.ENTRY_LOC_CD,
                   bin.entry_type_cd = BL_ITEM_ENTRIES_SAVE_ROW.ENTRY_TYPE_CD,
                   bin.entrd_qty = BL_ITEM_ENTRIES_SAVE_ROW.ENTRD_QTY, bin.entrd_wt = BL_ITEM_ENTRIES_SAVE_ROW.ENTRD_WT,
                   bin.entry_rmrks = BL_ITEM_ENTRIES_SAVE_ROW.ENTRY_RMRKS
             WHERE bin.ROWID = CHARTOROWID(BL_ITEM_ENTRIES_SAVE_ROW.ROW_ID);
        ELSIF APEX$ROW_STATUS = 'D' THEN
            -- PRE-DELETE: activity 3 (CHK_DCLTN_ATTCH is commented out in Forms)
            add_activity(c_activity_object, c_subject_entries, 3, entry_key(v_item, v_entry.entry_dt, v_entry.entry_seq),
                         P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
            DELETE FROM bl_item_entries bin WHERE bin.ROWID = CHARTOROWID(BL_ITEM_ENTRIES_SAVE_ROW.ROW_ID);
        END IF;
        -- POST-UPDATE / POST-DELETE: DSP_QTYS (the page shows the totals again after the branch)
    END BL_ITEM_ENTRIES_SAVE_ROW;

    PROCEDURE BL_ITEM_ENTRIES_POST_INSERT (P_PAGE_PK        IN     VARCHAR2,
                                           P_CURR_PORT_CD   IN     NUMBER,
                                           SSO_APP_USER     IN     VARCHAR2,
                                           P_GLOBAL_V_WS_ID IN     VARCHAR2,
                                           P_MESSAGE           OUT VARCHAR2)
    IS
        v_item       vssl_bl_items%ROWTYPE;
        v_dcltn_isn  NUMBER;
        v_count      NUMBER;
        v_cntnr_mrk  vssl_cntnrs.cntnr_mrk%TYPE;
    BEGIN
        P_MESSAGE := c_msg_saved;
        IF g_inserted_page_pk IS NULL OR g_inserted_page_pk <> P_PAGE_PK THEN
            g_inserted_page_pk := NULL;
            RETURN;                                             -- the save inserted no row
        END IF;
        g_inserted_page_pk := NULL;
        v_item := open_item(P_PAGE_PK);
        SELECT vb.dcltn_isn INTO v_dcltn_isn FROM vssl_bls vb
         WHERE vb.port_cd = v_item.port_cd AND vb.mfst_type = v_item.mfst_type AND vb.mfst_nbr = v_item.mfst_nbr
           AND vb.mfst_dt = v_item.mfst_dt AND vb.bl_seq = v_item.bl_seq;
        sadr_ini(v_item, v_dcltn_isn, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
        -- X-ray: the container of the item has inspection action 5 with result 9
        SELECT COUNT(*) INTO v_count FROM vssl_cntnr_inspcts vci
         WHERE vci.port_cd = v_item.port_cd AND vci.mfst_type = v_item.mfst_type AND vci.mfst_nbr = v_item.mfst_nbr
           AND vci.mfst_dt = v_item.mfst_dt AND vci.cntnr_seq = v_item.cntnr_seq
           AND vci.inspct_actn_cd = 5 AND vci.inspct_result_cd = 9;
        IF v_count > 0 THEN
            SELECT vc.cntnr_mrk INTO v_cntnr_mrk FROM vssl_cntnrs vc
             WHERE vc.port_cd = v_item.port_cd AND vc.mfst_type = v_item.mfst_type AND vc.mfst_nbr = v_item.mfst_nbr
               AND vc.mfst_dt = v_item.mfst_dt AND vc.cntnr_seq = v_item.cntnr_seq;
            P_MESSAGE := c_msg_saved || ' - ' || c_msg_xray || v_cntnr_mrk;   -- Str.DispAlert(..., 'INFORMATION')
        END IF;
    END BL_ITEM_ENTRIES_POST_INSERT;

    -- =========================================================================
    -- FUNCTIONS (side menu)
    -- =========================================================================
    PROCEDURE CHECK_FUNCTION (FUNCTION_CODE  IN     VARCHAR2,
                              P_PAGE_PK      IN     VARCHAR2,
                              P_CONFIRM_TEXT    OUT VARCHAR2)
    IS
        v_code VARCHAR2(50) := UPPER(TRIM(FUNCTION_CODE));
        v_item vssl_bl_items%ROWTYPE;
    BEGIN
        IF v_code NOT IN ('DSP_ITEM_ENTRS', 'DSP_DT_ENTRS', 'DSP_BL_ENTRS', 'ENTR_ALL_BL_ITEMS') THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_unknown_fun);  -- TMPLT EXECUTE_FUNCTION: code not found
        END IF;
        v_item := open_item(P_PAGE_PK);                         -- CALL_ENTRD_ITEMS_LOV: BL_SEQ IS NULL -> FTF
        IF v_code = 'ENTR_ALL_BL_ITEMS' THEN
            P_CONFIRM_TEXT := FORMS_APX.ARABIC_MESSAGE(18, 209); -- STR.DISPARBMSG(18, 209, 'CONFIRM')
        END IF;
    END CHECK_FUNCTION;

    PROCEDURE CALL_FUNCTION (FUNCTION_CODE   IN     VARCHAR2,
                             P_PAGE_PK       IN     VARCHAR2,
                             P_ENTRY_ROW_ID  IN     VARCHAR2,
                             APP_ID          IN     NUMBER,
                             P_CALL_URL         OUT VARCHAR2,
                             P_CALL_TARGET      OUT VARCHAR2)
    IS
        v_code    VARCHAR2(50) := UPPER(TRIM(FUNCTION_CODE));
        v_confirm VARCHAR2(4000);
        v_item    vssl_bl_items%ROWTYPE;
        v_seq     VARCHAR2(30);
        v_date    VARCHAR2(30);
    BEGIN
        CHECK_FUNCTION(v_code, P_PAGE_PK, v_confirm);
        P_CALL_TARGET := 'NONE';
        IF v_code = 'ENTR_ALL_BL_ITEMS' THEN
            P_CALL_TARGET := 'SUBMIT';                          -- EXEC_FUNS on submit (request EXECUTE_FUNCTION)
            RETURN;
        END IF;
        v_item := open_item(P_PAGE_PK);
        -- EXEC_FUNS: DSP_ITEM_ENTRS (item), DSP_DT_ENTRS (item + :BL_ITEM_ENTRIES.ENTRY_DT of the current entry =
        -- the selected grid row), DSP_BL_ENTRS (the whole BL)
        IF v_code IN ('DSP_ITEM_ENTRS', 'DSP_DT_ENTRS') THEN
            v_seq := TO_CHAR(v_item.item_seq);
        END IF;
        IF v_code = 'DSP_DT_ENTRS' AND P_ENTRY_ROW_ID IS NOT NULL THEN
            BEGIN
                SELECT FORMS_APX.HIJRI_TEXT(bin.entry_dt) INTO v_date FROM bl_item_entries bin
                 WHERE bin.ROWID = CHARTOROWID(CALL_FUNCTION.P_ENTRY_ROW_ID);
            EXCEPTION
                WHEN NO_DATA_FOUND OR VALUE_ERROR OR SYS_INVALID_ROWID THEN
                    v_date := NULL;                             -- a new (unsaved) entry has no stored date
            END;
        END IF;
        P_CALL_URL := page_url(APP_ID, c_page_entries,
                               apex_t_varchar2('P_PORT_CD', 'P_MFST_TYPE', 'P_MFST_NBR', 'P_MFST_DT', 'P_BL_SEQ',
                                               'P_ITEM_SEQ', 'P_ENTRY_DT'),
                               apex_t_varchar2(TO_CHAR(v_item.port_cd), TO_CHAR(v_item.mfst_type), TO_CHAR(v_item.mfst_nbr),
                                               FORMS_APX.HIJRI_TEXT(v_item.mfst_dt), TO_CHAR(v_item.bl_seq), v_seq, v_date));
        P_CALL_TARGET := 'DIALOG';
    END CALL_FUNCTION;

    PROCEDURE EXEC_FUNS (FUNCTION_CODE    IN     VARCHAR2,
                         P_PAGE_PK        IN     VARCHAR2,
                         P_CURR_PORT_CD   IN     NUMBER,
                         SSO_APP_USER     IN     VARCHAR2,
                         P_GLOBAL_V_WS_ID IN     VARCHAR2,
                         P_MESSAGE           OUT VARCHAR2)
    IS
        v_code    VARCHAR2(50) := UPPER(TRIM(FUNCTION_CODE));
        v_confirm VARCHAR2(4000);
        v_item    vssl_bl_items%ROWTYPE;
        v_today   DATE := FORMS_APX.CUR_HIJ_DATE;
    BEGIN
        CHECK_FUNCTION(v_code, P_PAGE_PK, v_confirm);           -- the confirm was answered on the page
        IF v_code <> 'ENTR_ALL_BL_ITEMS' THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_unknown_fun);  -- the DSP_* functions open the dialog 9014
        END IF;
        v_item := open_item(P_PAGE_PK);
        -- DO_KEY('COMMIT_FORM') of the pending changes: the function does not save the grid (D4); then one entry per
        -- item of the BL that has none
        FOR r IN (SELECT vbi.* FROM vssl_bl_items vbi
                   WHERE vbi.port_cd = v_item.port_cd AND vbi.mfst_type = v_item.mfst_type
                     AND vbi.mfst_nbr = v_item.mfst_nbr AND vbi.mfst_dt = v_item.mfst_dt AND vbi.bl_seq = v_item.bl_seq
                     AND NOT EXISTS (SELECT 1 FROM bl_item_entries bin
                                      WHERE vbi.port_cd = bin.port_cd AND vbi.mfst_type = bin.mfst_type
                                        AND vbi.mfst_nbr = bin.mfst_nbr AND vbi.mfst_dt = bin.mfst_dt
                                        AND vbi.bl_seq = bin.bl_seq AND vbi.item_seq = bin.item_seq)) LOOP
            INSERT INTO bl_item_entries (port_cd, mfst_type, mfst_nbr, mfst_dt, bl_seq, item_seq, entry_dt, entry_seq,
                                         entry_type_cd, entrd_qty, entrd_wt, entry_loc_cd, entry_rmrks)
            VALUES (r.port_cd, r.mfst_type, r.mfst_nbr, r.mfst_dt, r.bl_seq, r.item_seq, v_today, 1, 2,
                    r.actl_qty, r.actl_wgt, 3, c_msg_auto_remark);
            -- SUGGESTION: Forms logs the key of the current item / current entry for every row; here the inserted entry (D6)
            add_activity(c_activity_object, c_subject_entries, 1,
                         r.port_cd || '!' || r.mfst_type || '!' || r.mfst_nbr || '!' || TO_CHAR(r.mfst_dt, c_key_date_format)
                         || '!' || r.bl_seq || '!' || r.item_seq || '!' || TO_CHAR(v_today, c_key_date_format) || '!1',
                         P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
        END LOOP;
        P_MESSAGE := c_msg_saved;                               -- COMMIT; GO_BLOCK + EXECUTE_QUERY = the page again
    END EXEC_FUNS;

    -- =========================================================================
    -- PACKAGE VERSION   (SELECT SPSS3120.PKG_VERSION FROM dual;)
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
    -- -- APEX-DA: VSSL_BL_ITEMS.MFST_NBR.WHEN-VALIDATE-ITEM / KEY-LISTVAL (CALL_MFSTS_LOV) -> no DA: the Popup LOV
    --    P3120_MFST_NBR has no manual entry (a typed number opens the list searched by it); the chosen row fills
    --    MFST_DT / L_SHP_VSSL_ARBC_NAME by Additional Outputs (:GLOBAL.MFST_DT / vessel), no second lookup. Cascading
    --    LOVs: MFST_TYPE -> MFST_NBR -> BL_SEQ (MFST_NBR, MFST_DT) -> ITEM_SEQ (BL_SEQ) - a changed parent clears the child.
    -- -- APEX-DA: BL_SEQ / ITEM_SEQ WHEN-VALIDATE-ITEM -> FOS, then Submit EXECUTE_QUERY (P3120_BL_EXISTS / ITEM_EXISTS = Y).
    --    MF_LOV_BUT / BL_LOV_BUT / BLI_LOV_BUT and the KEY-LISTVAL triggers (CALL_MFSTS_LOV / CALL_MFST_BLS_LOV /
    --    CALL_BL_ITEMS_LOV) = Popup LOVs MFST_NBR / BL_SEQ / ITEM_SEQ (LOV_APX.LOV_MANIFEST_NUMBERS / _BLS / _BL_ITEMS,
    --    manual entry for BL_SEQ / ITEM_SEQ); Additional Outputs = the :GLOBAL values (BL number; item description / mark / container). Page 0 SEARCH = page 312001.
    -- -- APEX-DA: BL_ITEM_ENTRIES ENTRY_TYPE_CD / ENTRD_QTY / ENTRD_WT WHEN-VALIDATE-ITEM -> native Execute Server-side
    --    Code on the grid column (ENTRY_TYPE_CD_VALIDATE_ITEM, ENTRD_QTY_WHEN_VALIDATE_ITEM, ENTRD_WT_WHEN_VALIDATE_ITEM).
    -- -- APEX-DA: MAKE_BLOCK_QUERY_ONLY('BL_ITEM_ENTRIES') -> P3120_ENTRIES_LOCKED: Read Only condition of the grid
    --    columns + row validation "BL_ITEM_ENTRIES LOCKED" + page-load alert with the text.
    -- -- APEX-DA: ENTRY_LOC_CD not entrable for P_CLASS_CD 19, ENTRY_TYPE_CD := 2 and not entrable without a container
    --    (BL_ITEM_ENTRIES.WHEN-CREATE-RECORD) -> column Read Only conditions + defaults.
END SPSS3120;
/
SHOW ERRORS
