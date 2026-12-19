-- =============================================================================
-- Package body: SPSS4140   (matches spss4140_spec.sql - f345 standard)
-- Source form : SPSS4140.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 003
-- Author      : Claude Code     Created: 2026-12-05
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK (APEX commits the page),
--        parameters named after their binds without I_ / IO_ / O_; page items P<page>_X -> P_X;
--        inside SQL every parameter is qualified with its member name (here: copied to locals first);
--        identifiers <= 30 bytes; no BOOLEAN in SQL.
-- Layout: CONSTANTS -> PRIVATE HELPERS -> FORM LEVEL -> BLOCK BA_STRG_REQS -> BLOCK BA_STRG_REQ_ITEMS
--         -> BLOCK BA_STRG_CNTNRS -> FUNCTIONS -> VERSION -> UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only).
-- Status: NOT COMPILED.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS4140
AS
    c_activity_object  CONSTANT NUMBER := 18;      -- activity.ADD_ACTIVITY(18, 4, 11 / 12, PKEY) of ATTCH / DETACH_BL_ITEMS
    c_subject_bls      CONSTANT NUMBER := 4;
    c_activity_attach  CONSTANT NUMBER := 11;
    c_activity_detach  CONSTANT NUMBER := 12;
    c_key_date_format  CONSTANT VARCHAR2(30) := 'YYYY/MM/DD HH24:MI:SS';   -- PRE-FORM NLS_DATE_FORMAT (PKEY text)
    c_status_accepted  CONSTANT NUMBER := 4;       -- WHEN-NEW-RECORD-INSTANCE: Make_Block_Query_Only
    c_status_permit    CONSTANT NUMBER := 6;
    c_origin_inside    CONSTANT NUMBER := 2;       -- GOODS_ORIGIN_CD 2 داخل المملكة: one BL item per row, manifest type 6
    c_direction_tship  CONSTANT NUMBER := 4;       -- STRG_DIRECTION_CD 4 المسافنة
    c_cntnr_kept       CONSTANT NUMBER := 1;       -- STRD_CNTNR_STA 1 نفس حالة التخزين بدون تغيير
    c_cntnr_unpacked   CONSTANT NUMBER := 2;       -- 2 تم تفريغها و تحويلها الى صنف بطلب التخزين
    c_cntnr_alternate  CONSTANT NUMBER := 3;       -- 3 حاوية بديلة مضافة لطلب التخزين
    c_item_unpacked    CONSTANT NUMBER := 2;       -- STRD_ITEM_STA 2 مفرغ من الحاوية بالايداع
    c_item_moved       CONSTANT NUMBER := 3;       -- 3 منقول الى حاوية بديلة بالايداع
    c_bl_instructions  CONSTANT NUMBER := 33;      -- BL_STA_CD 33: instructions on the BL (ON-DELETE 18-317)
    c_empty_gds_type   CONSTANT NUMBER := 11;      -- CNTNR_UNPACK: the empty container becomes an item (goods type 11,
    c_empty_pkg_type   CONSTANT NUMBER := 2;       --   package type 2, 'حاوية فارغة')
    c_empty_desc       CONSTANT VARCHAR2(50) := 'حاوية فارغة';

    -- Forms texts
    c_msg_mark_invalid CONSTANT VARCHAR2(200) := 'رقم الحاوية غير صحيح';         -- STRD_CNTNR_MRK.WHEN-VALIDATE-ITEM
    c_msg_code_invalid CONSTANT VARCHAR2(200) := 'رمز غير صحيح';                 -- CGFK$CHK_BA_STRG_CNTNRS_BSC_CT
    c_msg_type_inside  CONSTANT VARCHAR2(200) := 'جهة ورود البضاعه من داخل المملكه , نوع المنافست يجب ان يكون ايداع';
    c_msg_check_mfst   CONSTANT VARCHAR2(200) := 'برجاء التاكد من رقم المنافست';  -- MFST_NBR2.WHEN-VALIDATE-ITEM (origin 2)
    c_msg_no_storable  CONSTANT VARCHAR2(200) := 'لا يوجد أصناف للبوليصة تصلح للتخزين في منطقة الإيداع';   -- IS_BL_VALID
    c_msg_tship_purpose CONSTANT VARCHAR2(200) := 'يجب أن يكون الغرض من التخزين مسافنة';                   -- IS_BL_VALID
    c_msg_item_stored  CONSTANT VARCHAR2(200) := 'تم ادخال صنف البوليصة الى منطقة الايداع من قبل';        -- BL_ITEM_SEQ
    c_msg_item_not_ok  CONSTANT VARCHAR2(200) := 'هذا الصنف لا يصلح للتخزين بمنطقة الأيداع';
    c_msg_item_xray    CONSTANT VARCHAR2(200) := 'هذا الصنف بالأشعه وحالته لا يصلح للتخزين بمنطقة الأيداع';
    c_msg_item_gate    CONSTANT VARCHAR2(200) := 'هذا الصنف غير موجود على بوابة منطقة الأيداع';
    c_msg_no_insert    CONSTANT VARCHAR2(200) := 'ليس لديك صلاحية الادخال ';     -- ON-ERROR FRM-40508 (query only)
    c_msg_no_update    CONSTANT VARCHAR2(200) := 'ليس لديك صلاحية التعديل';      -- ON-ERROR FRM-40509
    c_msg_no_delete    CONSTANT VARCHAR2(200) := 'ليس لديك صلاحية الحذف';        -- ON-ERROR FRM-40510
    -- APEX-only texts (Forms: FRM messages / disabled menu entries) - review at UAT
    c_msg_no_request   CONSTANT VARCHAR2(200) := 'لا يوجد طلب تخزين مفتوح، افتح الشاشة من طلبات التخزين';
    c_msg_req_insert   CONSTANT VARCHAR2(200) := 'لا يمكن إضافة طلب تخزين في هذه الشاشة';
    c_msg_req_delete   CONSTANT VARCHAR2(200) := 'لا يمكن حذف طلب التخزين في هذه الشاشة';
    c_msg_fun_disabled CONSTANT VARCHAR2(200) := 'هذه الوظيفة غير متاحة لهذا السجل';          -- TMPLT.DISABLE_FUN
    c_msg_pick_cntnr   CONSTANT VARCHAR2(200) := 'اختر الحاوية من قائمة الحاويات بالطلب';     -- current record of BA_STRG_CNTNRS
    c_msg_pick_item    CONSTANT VARCHAR2(200) := 'اختر الصنف من قائمة أصناف الطلب';           -- current record of BA_STRG_REQ_ITEMS
    c_msg_pick_new     CONSTANT VARCHAR2(200) := 'اختر الحاوية البديلة';                      -- LOV form LOV_BA_STRG_CNTNRS
    c_msg_saved        CONSTANT VARCHAR2(200) := 'تم الحفظ بنجاح';
    c_msg_type_yard    CONSTANT VARCHAR2(200) := 'نوع المانفيست يجب أن يكون مانفيست وارد أو مسافنة وارد';   -- MFST_TYPE

    -- the keys of a BL row of the grid (MFST_DT2 = Hijri text)
    TYPE t_bl IS RECORD (port_cd     NUMBER,
                         mfst_type   NUMBER,
                         mfst_nbr    NUMBER,
                         mfst_dt     DATE,
                         bl_seq      NUMBER,
                         bl_item_seq NUMBER);
    -- the values of a VSSL_BL_ITEMS row shown in the row (DISP_BL_DATA / BL_ITEM_SEQ.WHEN-VALIDATE-ITEM)
    TYPE t_vbi IS RECORD (item_seq      NUMBER,
                          item_gds_desc VARCHAR2(4000),
                          cntnr_seq     NUMBER,
                          gds_type_cd   NUMBER,
                          item_mark     VARCHAR2(4000),
                          actl_qty      NUMBER,
                          actl_wgt      NUMBER,
                          pkg_type_cd   NUMBER,
                          gds_type_desc VARCHAR2(4000),
                          pkg_type_desc VARCHAR2(4000));

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================
    -- the open request (P0_PAGE_PK = ROWID of BA_STRG_REQS)
    FUNCTION request_row (p_page_pk IN VARCHAR2) RETURN ba_strg_reqs%ROWTYPE
    IS
        v_row ba_strg_reqs%ROWTYPE;
    BEGIN
        SELECT * INTO v_row FROM ba_strg_reqs bsr WHERE bsr.ROWID = CHARTOROWID(FORMS_APX.ROWID_FROM_URL(p_page_pk));
        RETURN v_row;
    EXCEPTION
        WHEN NO_DATA_FOUND OR VALUE_ERROR OR SYS_INVALID_ROWID THEN    -- ORA-01410 of CHARTOROWID
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_request);
            RETURN v_row;
    END request_row;

    -- WHEN-NEW-RECORD-INSTANCE of both detail blocks: query only for REQ_STA_CD 4 / 6
    FUNCTION request_is_closed (p_req_sta_cd IN NUMBER) RETURN BOOLEAN
    IS
    BEGIN
        RETURN NVL(p_req_sta_cd, 0) IN (c_status_accepted, c_status_permit);
    END request_is_closed;

    -- the refusal of a query-only block (ON-ERROR texts of FRM-40508 / 40509 / 40510)
    PROCEDURE refuse_when_closed (p_req IN ba_strg_reqs%ROWTYPE, p_row_status IN VARCHAR2)
    IS
    BEGIN
        IF request_is_closed(p_req.req_sta_cd) THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(CASE p_row_status WHEN 'C' THEN c_msg_no_insert
                                                             WHEN 'U' THEN c_msg_no_update
                                                             ELSE c_msg_no_delete END);
        END IF;
    END refuse_when_closed;

    -- the Hijri text of a date item as a date (an invalid text raises the FORMS_APX message)
    FUNCTION hijri_date (p_text IN VARCHAR2) RETURN DATE
    IS
    BEGIN
        IF p_text IS NULL THEN
            RETURN NULL;
        END IF;
        FORMS_APX.CHECK_ERROR(FORMS_APX.HIJRI_DATE_ERROR(p_text));
        RETURN FORMS_APX.HIJRI_TEXT_TO_DATE(p_text);
    END hijri_date;

    -- the BL keys of a grid row (port of the request)
    FUNCTION bl_keys (p_req IN ba_strg_reqs%ROWTYPE, p_mfst_type IN NUMBER, p_mfst_nbr IN NUMBER, p_mfst_dt IN VARCHAR2,
                      p_bl_seq IN NUMBER, p_bl_item_seq IN NUMBER DEFAULT NULL) RETURN t_bl
    IS
        v_bl t_bl;
    BEGIN
        v_bl.port_cd := p_req.port_cd;
        v_bl.mfst_type := p_mfst_type;
        v_bl.mfst_nbr := p_mfst_nbr;
        v_bl.mfst_dt := hijri_date(p_mfst_dt);
        v_bl.bl_seq := p_bl_seq;
        v_bl.bl_item_seq := p_bl_item_seq;
        RETURN v_bl;
    END bl_keys;

    -- activity.ADD_ACTIVITY(18, 4, p_type, PKEY); FALSE -> RAISE FORM_TRIGGER_FAILURE
    PROCEDURE add_activity (p_type         IN NUMBER,
                            p_bl           IN t_bl,
                            p_curr_port_cd IN NUMBER,
                            p_user_id      IN VARCHAR2,
                            p_ws_id        IN VARCHAR2)
    IS
        v_msg VARCHAR2(2000);
        -- PKEY := PORT_CD || '!' || 1 || '!' || MFST_NBR2 || '!' || MFST_DT2 || '!' || :GLOBAL.BL_SEQ
        v_key VARCHAR2(200) := p_bl.port_cd || '!' || 1 || '!' || p_bl.mfst_nbr || '!'
                               || TO_CHAR(p_bl.mfst_dt, c_key_date_format) || '!' || p_bl.bl_seq;
    BEGIN
        IF activity_db.add_activity(c_activity_object, c_subject_bls, p_type, v_key,
                                    p_curr_port_cd, p_user_id, p_ws_id, v_msg) = 0 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(v_msg);
        END IF;
    END add_activity;

    -- PU GET_NEXT_ITEM_SEQ / GET_NEXT_CNTNR_SEQ
    FUNCTION next_item_seq (p_req IN ba_strg_reqs%ROWTYPE) RETURN NUMBER
    IS
        v_seq NUMBER;
    BEGIN
        SELECT NVL(MAX(sri.strd_item_seq), 0) + 1 INTO v_seq FROM ba_strg_req_items sri
         WHERE sri.port_cd = p_req.port_cd AND sri.strg_req_nbr = p_req.strg_req_nbr AND sri.strg_req_dt = p_req.strg_req_dt;
        RETURN v_seq;
    END next_item_seq;

    FUNCTION next_cntnr_seq (p_req IN ba_strg_reqs%ROWTYPE) RETURN NUMBER
    IS
        v_seq NUMBER;
    BEGIN
        SELECT NVL(MAX(bsc.strd_cntnr_seq), 0) + 1 INTO v_seq FROM ba_strg_cntnrs bsc
         WHERE bsc.port_cd = p_req.port_cd AND bsc.strg_req_nbr = p_req.strg_req_nbr AND bsc.strg_req_dt = p_req.strg_req_dt;
        RETURN v_seq;
    END next_cntnr_seq;

    -- a container / an item of the open request (NULL row when not found)
    FUNCTION cntnr_row (p_req IN ba_strg_reqs%ROWTYPE, p_seq IN NUMBER) RETURN ba_strg_cntnrs%ROWTYPE
    IS
        v_row ba_strg_cntnrs%ROWTYPE;
    BEGIN
        SELECT * INTO v_row FROM ba_strg_cntnrs bsc
         WHERE bsc.port_cd = p_req.port_cd AND bsc.strg_req_nbr = p_req.strg_req_nbr AND bsc.strg_req_dt = p_req.strg_req_dt
           AND bsc.strd_cntnr_seq = p_seq;
        RETURN v_row;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN v_row;
    END cntnr_row;

    FUNCTION item_row (p_req IN ba_strg_reqs%ROWTYPE, p_seq IN NUMBER) RETURN ba_strg_req_items%ROWTYPE
    IS
        v_row ba_strg_req_items%ROWTYPE;
    BEGIN
        SELECT * INTO v_row FROM ba_strg_req_items sri
         WHERE sri.port_cd = p_req.port_cd AND sri.strg_req_nbr = p_req.strg_req_nbr AND sri.strg_req_dt = p_req.strg_req_dt
           AND sri.strd_item_seq = p_seq;
        RETURN v_row;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN v_row;
    END item_row;

    -- the values of a VSSL_BL_ITEMS row (DISP_BL_DATA: the first item of the BL when p_bl.bl_item_seq is NULL)
    FUNCTION vbi_values (p_bl IN t_bl) RETURN t_vbi
    IS
        v t_vbi;
    BEGIN
        SELECT vbi.item_seq, vbi.item_gds_desc, vbi.cntnr_seq, vbi.gds_type_cd, vbi.item_mark, vbi.actl_qty, vbi.actl_wgt,
               vbi.pkg_type_cd
          INTO v.item_seq, v.item_gds_desc, v.cntnr_seq, v.gds_type_cd, v.item_mark, v.actl_qty, v.actl_wgt, v.pkg_type_cd
          FROM vssl_bl_items vbi
         WHERE vbi.port_cd = p_bl.port_cd AND vbi.mfst_type = p_bl.mfst_type AND vbi.mfst_nbr = p_bl.mfst_nbr
           AND vbi.mfst_dt = p_bl.mfst_dt AND vbi.bl_seq = p_bl.bl_seq
           AND vbi.item_seq = NVL(p_bl.bl_item_seq, vbi.item_seq)
           AND ROWNUM = 1;
        IF v.gds_type_cd IS NOT NULL THEN
            SELECT sgt.gds_type_desc INTO v.gds_type_desc FROM sea_goods_types sgt WHERE sgt.gds_type_cd = v.gds_type_cd;
        END IF;
        IF v.pkg_type_cd IS NOT NULL THEN
            SELECT pt.pkg_type_desc INTO v.pkg_type_desc FROM pkg_types pt WHERE pt.pkg_type_cd = v.pkg_type_cd;
        END IF;
        RETURN v;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 240);              -- STR.DISPARBMSG(18, 240): BL data cannot be shown
            RETURN v;
    END vbi_values;

    -- PU IS_BL_VALID: NULL = valid, else the error text
    FUNCTION bl_error (p_req IN ba_strg_reqs%ROWTYPE, p_bl IN t_bl) RETURN VARCHAR2
    IS
        v_count       NUMBER;
        v_strg_loc_cd NUMBER;
        v_bl_sta_cd   NUMBER;
        v_pnlty_sta   NUMBER;
        v_bl_stg_cd   NUMBER;
        v_owner_nbr   NUMBER;
        v_edi_sta_cd  NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_count FROM ba_strg_req_items sri
         WHERE sri.port_cd = p_bl.port_cd AND sri.mfst_type = p_bl.mfst_type AND sri.mfst_nbr = p_bl.mfst_nbr
           AND sri.mfst_dt = p_bl.mfst_dt AND sri.bl_seq = p_bl.bl_seq;
        IF v_count > 0 AND NVL(p_req.goods_origin_cd, 0) <> c_origin_inside THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 245);            -- the BL is already in the bonded area
        END IF;
        SELECT MIN(vb.strg_loc_cd), MIN(vb.bl_sta_cd), MIN(vb.pnlty_sta), MIN(vb.bl_stg_cd), MIN(vb.owner_nbr),
               MIN(vb.edi_sta_cd), COUNT(*)
          INTO v_strg_loc_cd, v_bl_sta_cd, v_pnlty_sta, v_bl_stg_cd, v_owner_nbr, v_edi_sta_cd, v_count
          FROM vssl_bls vb
         WHERE vb.port_cd = p_bl.port_cd AND vb.mfst_type = p_bl.mfst_type AND vb.mfst_nbr = p_bl.mfst_nbr
           AND vb.mfst_dt = p_bl.mfst_dt AND vb.bl_seq = p_bl.bl_seq;
        IF v_count = 0 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 255);            -- no BL with this number on the manifest
        END IF;
        SELECT COUNT(1) INTO v_count FROM vssl_bl_items vbi
         WHERE vbi.port_cd = p_bl.port_cd AND vbi.mfst_type = p_bl.mfst_type AND vbi.mfst_nbr = p_bl.mfst_nbr
           AND vbi.mfst_dt = p_bl.mfst_dt AND vbi.bl_seq = p_bl.bl_seq AND vbi.strg_loc_cd IN (1, 3);
        IF v_count = 0 THEN
            RETURN c_msg_no_storable;
        END IF;
        SELECT COUNT(*) INTO v_count FROM ba_strg_req_items ba, vssl_bls bl
         WHERE ba.port_cd = bl.port_cd AND ba.mfst_type = bl.mfst_type AND ba.mfst_nbr = bl.mfst_nbr
           AND ba.mfst_dt = bl.mfst_dt AND ba.bl_seq = bl.bl_seq
           AND ba.port_cd = p_bl.port_cd AND ba.strg_req_nbr = p_req.strg_req_nbr AND ba.strg_req_dt = p_req.strg_req_dt
           AND ba.mfst_type = p_bl.mfst_type AND ba.mfst_nbr = p_bl.mfst_nbr AND ba.mfst_dt = p_bl.mfst_dt
           AND bl.owner_nbr <> v_owner_nbr;
        IF v_count > 0 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 520);            -- the BLs must have the same owner
        END IF;
        IF v_pnlty_sta = 2 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 67);             -- short-landed BL
        END IF;
        IF v_bl_sta_cd NOT IN (0, 1, 7) THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 68);             -- BL status does not allow the bonded area
        END IF;
        IF v_bl_stg_cd != 5 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 69);             -- BL not approved
        END IF;
        IF v_edi_sta_cd = 4 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 412);            -- BL waiting for procedures
        END IF;
        IF v_strg_loc_cd IN (1, 2) THEN
            RETURN NULL;
        ELSIF v_strg_loc_cd IN (3, 5) THEN
            -- STR.DISPALERT('هذه البوليصة مسافنة. هل ترغب في إضافتها على طلب التخزين؟', 'CONFIRM'): the user chose the BL
            -- from the list (LOV_STORAGE_REQUEST_BLS shows transhipment BLs for purpose 4 only) - spec D6
            IF NVL(p_req.strg_direction_cd, 0) <> c_direction_tship THEN
                RETURN c_msg_tship_purpose;
            END IF;
            RETURN NULL;
        END IF;
        RETURN FORMS_APX.ARABIC_MESSAGE(18, 250);                -- storage location is not the bonded area
    END bl_error;

    -- BL_ITEM_SEQ.WHEN-VALIDATE-ITEM: NULL = valid, else the error text
    FUNCTION bl_item_error (p_req IN ba_strg_reqs%ROWTYPE, p_bl IN t_bl) RETURN VARCHAR2
    IS
        v_count     NUMBER;
        v_cntnr_seq NUMBER;
    BEGIN
        IF NVL(p_req.goods_origin_cd, 0) = c_origin_inside THEN
            SELECT COUNT(*) INTO v_count FROM ba_strg_req_items sri
             WHERE sri.port_cd = p_bl.port_cd AND sri.mfst_type = p_bl.mfst_type AND sri.mfst_nbr = p_bl.mfst_nbr
               AND sri.mfst_dt = p_bl.mfst_dt AND sri.bl_seq = p_bl.bl_seq AND sri.bl_item_seq = p_bl.bl_item_seq;
            IF v_count > 0 THEN
                RETURN c_msg_item_stored;
            END IF;
            SELECT COUNT(1) INTO v_count FROM vssl_bl_items vbi
             WHERE vbi.port_cd = p_bl.port_cd AND vbi.mfst_type = p_bl.mfst_type AND vbi.mfst_nbr = p_bl.mfst_nbr
               AND vbi.mfst_dt = p_bl.mfst_dt AND vbi.bl_seq = p_bl.bl_seq AND vbi.item_seq = p_bl.bl_item_seq
               AND vbi.strg_loc_cd IN (1, 3);
            IF v_count = 0 THEN
                RETURN c_msg_item_not_ok;
            END IF;
        END IF;
        -- the container of the item (VBI_CNTNR_SEQ)
        SELECT MIN(vbi.cntnr_seq) INTO v_cntnr_seq FROM vssl_bl_items vbi
         WHERE vbi.port_cd = p_bl.port_cd AND vbi.mfst_type = p_bl.mfst_type AND vbi.mfst_nbr = p_bl.mfst_nbr
           AND vbi.mfst_dt = p_bl.mfst_dt AND vbi.bl_seq = p_bl.bl_seq AND vbi.item_seq = p_bl.bl_item_seq;
        -- X-ray inspections of the container of the item (VSSL_CNTNR_INSPCTS of VSSL_BLS / VSSL_BL_ITEMS / VSSL_CNTNRS)
        SELECT COUNT(*) INTO v_count FROM vssl_bl_items vss, vssl_cntnrs vss_cnt, vssl_cntnr_inspcts vci
         WHERE vss_cnt.port_cd = vss.port_cd AND vss_cnt.mfst_type = vss.mfst_type AND vss_cnt.mfst_nbr = vss.mfst_nbr
           AND vss_cnt.mfst_dt = vss.mfst_dt AND vss_cnt.cntnr_seq = vss.cntnr_seq
           AND vci.port_cd = vss_cnt.port_cd AND vci.mfst_type = vss_cnt.mfst_type AND vci.mfst_nbr = vss_cnt.mfst_nbr
           AND vci.mfst_dt = vss_cnt.mfst_dt AND vci.cntnr_seq = vss_cnt.cntnr_seq
           AND vss.port_cd = p_bl.port_cd AND vss.mfst_type = p_bl.mfst_type AND vss.mfst_nbr = p_bl.mfst_nbr
           AND vss.mfst_dt = p_bl.mfst_dt AND vss.bl_seq = p_bl.bl_seq AND vss.item_seq = p_bl.bl_item_seq
           AND vss.cntnr_seq = v_cntnr_seq;
        IF v_count > 0 THEN
            SELECT COUNT(*) INTO v_count FROM vssl_bl_items vss, vssl_cntnrs vss_cnt, vssl_cntnr_inspcts vci
             WHERE vss_cnt.port_cd = vss.port_cd AND vss_cnt.mfst_type = vss.mfst_type AND vss_cnt.mfst_nbr = vss.mfst_nbr
               AND vss_cnt.mfst_dt = vss.mfst_dt AND vss_cnt.cntnr_seq = vss.cntnr_seq
               AND vci.port_cd = vss_cnt.port_cd AND vci.mfst_type = vss_cnt.mfst_type AND vci.mfst_nbr = vss_cnt.mfst_nbr
               AND vci.mfst_dt = vss_cnt.mfst_dt AND vci.cntnr_seq = vss_cnt.cntnr_seq
               AND vss.port_cd = p_bl.port_cd AND vss.mfst_type = p_bl.mfst_type AND vss.mfst_nbr = p_bl.mfst_nbr
               AND vss.mfst_dt = p_bl.mfst_dt AND vss.bl_seq = p_bl.bl_seq AND vss.item_seq = p_bl.bl_item_seq
               AND vss.cntnr_seq = v_cntnr_seq
               AND vci.inspct_actn_cd IN (1, 4) AND vci.inspct_result_cd = 1;
            IF v_count = 0 THEN
                RETURN c_msg_item_xray;
            END IF;
        ELSE
            SELECT COUNT(1) INTO v_count FROM bl_item_entries bie
             WHERE bie.port_cd = p_bl.port_cd AND bie.mfst_type = p_bl.mfst_type AND bie.mfst_nbr = p_bl.mfst_nbr
               AND bie.mfst_dt = p_bl.mfst_dt AND bie.bl_seq = p_bl.bl_seq AND bie.item_seq = p_bl.bl_item_seq;
            IF v_count = 0 THEN
                RETURN c_msg_item_gate;
            END IF;
        END IF;
        RETURN NULL;
    END bl_item_error;

    -- PU UPDT_BL_STATUS(ATTCH_FLAG): BL status 7 (every storable item attached) / 1, items 4 / 1 with zero balances
    PROCEDURE updt_bl_status (p_req IN ba_strg_reqs%ROWTYPE, p_bl IN t_bl, p_attach IN BOOLEAN)
    IS
        v_vbi_count NUMBER;
        v_sri_count NUMBER;
        v_bl_sta    NUMBER := 1;
        v_item_sta  NUMBER := 1;
    BEGIN
        SELECT COUNT(1) INTO v_vbi_count FROM vssl_bl_items vbi
         WHERE vbi.port_cd = p_bl.port_cd AND vbi.mfst_type = p_bl.mfst_type AND vbi.mfst_nbr = p_bl.mfst_nbr
           AND vbi.mfst_dt = p_bl.mfst_dt AND vbi.bl_seq = p_bl.bl_seq AND vbi.strg_loc_cd IN (1, 3);
        SELECT COUNT(1) INTO v_sri_count FROM ba_strg_req_items sri
         WHERE sri.port_cd = p_req.port_cd AND sri.strg_req_nbr = p_req.strg_req_nbr AND sri.strg_req_dt = p_req.strg_req_dt
           AND sri.mfst_nbr = p_bl.mfst_nbr AND sri.mfst_dt = p_bl.mfst_dt AND sri.bl_seq = p_bl.bl_seq;
        IF p_attach THEN
            v_bl_sta := CASE WHEN v_vbi_count = v_sri_count THEN 7 ELSE 1 END;
            v_item_sta := 4;
        END IF;
        UPDATE vssl_bls vb SET vb.bl_sta_cd = v_bl_sta
         WHERE vb.port_cd = p_req.port_cd AND vb.mfst_type = p_bl.mfst_type AND vb.mfst_nbr = p_bl.mfst_nbr
           AND vb.mfst_dt = p_bl.mfst_dt AND vb.bl_seq = p_bl.bl_seq;
        IF NVL(p_req.goods_origin_cd, 0) = c_origin_inside THEN
            UPDATE vssl_bl_items vbi SET vbi.qty_balc = 0, vbi.wt_balc = 0, vbi.item_sta_cd = v_item_sta
             WHERE vbi.port_cd = p_req.port_cd AND vbi.mfst_type = p_bl.mfst_type AND vbi.mfst_nbr = p_bl.mfst_nbr
               AND vbi.mfst_dt = p_bl.mfst_dt AND vbi.bl_seq = p_bl.bl_seq AND vbi.item_seq = p_bl.bl_item_seq;
        ELSE
            UPDATE vssl_bl_items vbi SET vbi.qty_balc = 0, vbi.wt_balc = 0, vbi.item_sta_cd = v_item_sta
             WHERE vbi.port_cd = p_req.port_cd AND vbi.mfst_type = p_bl.mfst_type AND vbi.mfst_nbr = p_bl.mfst_nbr
               AND vbi.mfst_dt = p_bl.mfst_dt AND vbi.bl_seq = p_bl.bl_seq;
        END IF;
    END updt_bl_status;

    -- PU DETACH_BL_ITEMS(V_BL_ITEM_SEQ): the request items of the BL (/ of the item) and the request containers of the
    -- manifest left without an item of another BL; UPDT_BL_STATUS(FALSE); activity 18-4-12
    PROCEDURE detach_bl_items (p_req IN ba_strg_reqs%ROWTYPE, p_bl IN t_bl, p_item_seq IN NUMBER,
                               p_curr_port_cd IN NUMBER, p_user_id IN VARCHAR2, p_ws_id IN VARCHAR2)
    IS
        TYPE t_seqs IS TABLE OF NUMBER;
        v_cntnrs t_seqs;
        v_count  NUMBER;
    BEGIN
        -- cursor C_CNTNR is opened before the DELETE: the containers of the items being detached
        SELECT bsc.strd_cntnr_seq BULK COLLECT INTO v_cntnrs FROM ba_strg_cntnrs bsc
         WHERE bsc.port_cd = p_req.port_cd AND bsc.strg_req_nbr = p_req.strg_req_nbr AND bsc.strg_req_dt = p_req.strg_req_dt
           AND bsc.mfst_type = p_bl.mfst_type AND bsc.mfst_nbr = p_bl.mfst_nbr AND bsc.mfst_dt = p_bl.mfst_dt
           AND bsc.strd_cntnr_seq IN (SELECT sri.strd_cntnr_seq FROM ba_strg_req_items sri
                                       WHERE sri.port_cd = p_req.port_cd AND sri.strg_req_nbr = p_req.strg_req_nbr
                                         AND sri.strg_req_dt = p_req.strg_req_dt AND sri.mfst_nbr = p_bl.mfst_nbr
                                         AND sri.mfst_dt = p_bl.mfst_dt AND sri.bl_seq = p_bl.bl_seq
                                         AND sri.bl_item_seq = NVL(p_item_seq, sri.bl_item_seq));
        DELETE FROM ba_strg_req_items sri
         WHERE sri.port_cd = p_req.port_cd AND sri.strg_req_nbr = p_req.strg_req_nbr AND sri.strg_req_dt = p_req.strg_req_dt
           AND sri.mfst_type = p_bl.mfst_type AND sri.mfst_nbr = p_bl.mfst_nbr AND sri.mfst_dt = p_bl.mfst_dt
           AND sri.bl_seq = p_bl.bl_seq AND sri.bl_item_seq = NVL(p_item_seq, sri.bl_item_seq);
        FOR i IN 1 .. v_cntnrs.COUNT LOOP
            SELECT COUNT(sri.strd_cntnr_seq) INTO v_count FROM ba_strg_req_items sri
             WHERE sri.port_cd = p_req.port_cd AND sri.strg_req_nbr = p_req.strg_req_nbr AND sri.strg_req_dt = p_req.strg_req_dt
               AND sri.mfst_nbr = p_bl.mfst_nbr AND sri.mfst_dt = p_bl.mfst_dt AND sri.bl_seq <> p_bl.bl_seq
               AND sri.strd_cntnr_seq = v_cntnrs(i);
            IF v_count < 1 THEN
                DELETE FROM ba_strg_cntnrs bsc
                 WHERE bsc.port_cd = p_req.port_cd AND bsc.strg_req_nbr = p_req.strg_req_nbr
                   AND bsc.strg_req_dt = p_req.strg_req_dt AND bsc.mfst_type = p_bl.mfst_type
                   AND bsc.mfst_nbr = p_bl.mfst_nbr AND bsc.mfst_dt = p_bl.mfst_dt AND bsc.strd_cntnr_seq = v_cntnrs(i);
            END IF;
        END LOOP;
        updt_bl_status(p_req, p_bl, FALSE);
        add_activity(c_activity_detach, p_bl, p_curr_port_cd, p_user_id, p_ws_id);
    END detach_bl_items;

    -- PU ATTCH_BL_ITEMS(V_BL_ITEM_SEQ): every storable item (STRG_LOC_CD 1 / 3) of the BL (/ the one item) becomes a
    -- request item, its vessel container a request container (once per ORIGL_VSSL_CNTNR_SEQ); UPDT_BL_STATUS(TRUE);
    -- activity 18-4-11
    PROCEDURE attach_bl_items (p_req IN ba_strg_reqs%ROWTYPE, p_bl IN t_bl, p_item_seq IN NUMBER,
                               p_curr_port_cd IN NUMBER, p_user_id IN VARCHAR2, p_ws_id IN VARCHAR2)
    IS
        v_cntnr_count NUMBER;
        v_cntnr_seq   NUMBER;
        v_cntnr       vssl_cntnrs%ROWTYPE;
        v_item_seq    NUMBER;
    BEGIN
        detach_bl_items(p_req, p_bl, p_item_seq, p_curr_port_cd, p_user_id, p_ws_id);
        FOR r IN (SELECT vbi.* FROM vssl_bl_items vbi
                   WHERE vbi.port_cd = p_req.port_cd AND vbi.mfst_type = p_bl.mfst_type AND vbi.mfst_nbr = p_bl.mfst_nbr
                     AND vbi.mfst_dt = p_bl.mfst_dt AND vbi.bl_seq = p_bl.bl_seq
                     AND vbi.item_seq = NVL(p_item_seq, vbi.item_seq)) LOOP
            IF r.strg_loc_cd IN (1, 3) THEN
                v_cntnr_seq := NULL;
                IF r.cntnr_seq IS NOT NULL THEN
                    SELECT COUNT(*), MIN(bsc.strd_cntnr_seq) INTO v_cntnr_count, v_cntnr_seq FROM ba_strg_cntnrs bsc
                     WHERE bsc.port_cd = p_req.port_cd AND bsc.strg_req_nbr = p_req.strg_req_nbr
                       AND bsc.strg_req_dt = p_req.strg_req_dt AND bsc.mfst_type = p_bl.mfst_type
                       AND bsc.mfst_nbr = p_bl.mfst_nbr AND bsc.mfst_dt = p_bl.mfst_dt
                       AND bsc.origl_vssl_cntnr_seq = r.cntnr_seq;
                    IF v_cntnr_count < 1 THEN
                        SELECT * INTO v_cntnr FROM vssl_cntnrs vc
                         WHERE vc.port_cd = p_req.port_cd AND vc.mfst_type = p_bl.mfst_type AND vc.mfst_nbr = p_bl.mfst_nbr
                           AND vc.mfst_dt = p_bl.mfst_dt AND vc.cntnr_seq = r.cntnr_seq;
                        v_cntnr_seq := next_cntnr_seq(p_req);
                        INSERT INTO ba_strg_cntnrs (port_cd, strg_req_nbr, strg_req_dt, mfst_type, mfst_nbr, mfst_dt,
                                                    strd_cntnr_seq, cntnr_type_cd, cntnr_mrk, origl_vssl_cntnr_seq, gds_wgt,
                                                    actl_tare_wgt)
                        VALUES (p_req.port_cd, p_req.strg_req_nbr, p_req.strg_req_dt, p_bl.mfst_type, p_bl.mfst_nbr,
                                p_bl.mfst_dt, v_cntnr_seq, v_cntnr.cntnr_type_cd, v_cntnr.cntnr_mrk, r.cntnr_seq,
                                v_cntnr.goods_wt, v_cntnr.actl_tare_wt);
                    END IF;
                END IF;
                v_item_seq := next_item_seq(p_req);           -- PU GET_NEXT_ITEM_SEQ (private: not called inside SQL)
                INSERT INTO ba_strg_req_items (port_cd, strg_req_nbr, strg_req_dt, mfst_type, mfst_nbr, mfst_dt, bl_seq,
                                               strd_item_seq, strd_cntnr_seq, gds_type_cd, pkg_type_cd, gds_desc, actl_qty,
                                               pkgs_qty_balc, actl_wgt, pkgs_wgt_balc, item_mark, bl_item_seq)
                VALUES (p_req.port_cd, p_req.strg_req_nbr, p_req.strg_req_dt, p_bl.mfst_type, p_bl.mfst_nbr, p_bl.mfst_dt,
                        p_bl.bl_seq, v_item_seq, v_cntnr_seq, r.gds_type_cd, r.pkg_type_cd, r.item_gds_desc,
                        r.actl_qty, r.actl_qty, r.actl_wgt, r.actl_wgt, r.item_mark, r.item_seq);
            END IF;
        END LOOP;
        updt_bl_status(p_req, p_bl, TRUE);
        add_activity(c_activity_attach, p_bl, p_curr_port_cd, p_user_id, p_ws_id);
    END attach_bl_items;

    -- PU ADJ_FUNS rule of ADD_NEW_CNTNR: items without a container or unpacked, request not closed
    FUNCTION new_cntnr_allowed (p_req IN ba_strg_reqs%ROWTYPE) RETURN BOOLEAN
    IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_count FROM ba_strg_req_items sri
         WHERE sri.port_cd = p_req.port_cd AND sri.strg_req_nbr = p_req.strg_req_nbr AND sri.strg_req_dt = p_req.strg_req_dt
           AND (sri.strd_cntnr_seq IS NULL OR sri.strd_item_sta = c_item_unpacked);
        RETURN v_count > 0 AND NOT request_is_closed(p_req.req_sta_cd);
    END new_cntnr_allowed;

    -- the checks of a function (PU ADJ_FUNS + the error branches of PU EXEC_FUNS); returns the confirm message number
    FUNCTION function_confirm (p_code IN VARCHAR2, p_req IN ba_strg_reqs%ROWTYPE, p_cntnr_seq IN NUMBER,
                               p_item_seq IN NUMBER, p_new_cntnr_seq IN NUMBER) RETURN NUMBER
    IS
        v_cntnr ba_strg_cntnrs%ROWTYPE;
        v_item  ba_strg_req_items%ROWTYPE;
        v_count NUMBER;
    BEGIN
        IF p_code = 'CNTNR_UNPACK' THEN
            IF p_cntnr_seq IS NULL THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_pick_cntnr);
            END IF;
            v_cntnr := cntnr_row(p_req, p_cntnr_seq);
            IF NVL(v_cntnr.strd_cntnr_sta, 0) <> c_cntnr_kept OR request_is_closed(p_req.req_sta_cd) THEN
                FORMS_APX.DISPLAY_ARABIC_ERROR(18, 73);              -- container status / request accepted
            END IF;
            SELECT COUNT(1) INTO v_count FROM dual WHERE EXISTS (
                SELECT 1 FROM ba_strg_req_items sri
                 WHERE sri.port_cd = p_req.port_cd AND sri.strg_req_nbr = p_req.strg_req_nbr
                   AND sri.strg_req_dt = p_req.strg_req_dt AND sri.strd_cntnr_seq = p_cntnr_seq
                   AND sri.pkgs_wgt_balc < sri.actl_wgt);
            IF v_count > 0 THEN
                FORMS_APX.DISPLAY_ARABIC_ERROR(18, 197);             -- items partly taken out / repackaged
            END IF;
            RETURN 72;                                               -- STR.DISPARBMSG(18, 72, 'CONFIRM')
        ELSIF p_code = 'ADD_NEW_CNTNR' THEN
            IF NOT new_cntnr_allowed(p_req) THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_fun_disabled);  -- TMPLT.DISABLE_FUN('ADD_NEW_CNTNR')
            END IF;
            RETURN NULL;
        ELSIF p_code = 'MV_ALL_ITEMS_TO_NEW_CNTNR' THEN
            IF p_cntnr_seq IS NULL THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_pick_cntnr);
            END IF;
            v_cntnr := cntnr_row(p_req, p_cntnr_seq);
            SELECT COUNT(*) INTO v_count FROM ba_strg_req_items sri
             WHERE sri.port_cd = p_req.port_cd AND sri.strg_req_nbr = p_req.strg_req_nbr AND sri.strg_req_dt = p_req.strg_req_dt
               AND sri.strd_cntnr_seq = p_cntnr_seq AND sri.new_strd_cntnr_seq IS NULL;
            IF v_count = 0 OR NVL(v_cntnr.strd_cntnr_sta, 0) <> c_cntnr_unpacked OR request_is_closed(p_req.req_sta_cd) THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_fun_disabled);  -- TMPLT.DISABLE_FUN('MV_ALL_ITEMS_TO_NEW_CNTNR')
            END IF;
        ELSIF p_code = 'MV_ITEM_TO_NEW_CNTNR' THEN
            IF p_item_seq IS NULL THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_pick_item);
            END IF;
            v_item := item_row(p_req, p_item_seq);
            IF NOT ((v_item.strd_cntnr_seq IS NULL OR v_item.strd_item_sta = c_item_unpacked)
                    AND NOT request_is_closed(p_req.req_sta_cd) AND v_item.pkgs_wgt_balc = v_item.actl_wgt) THEN
                FORMS_APX.DISPLAY_ARABIC_ERROR(18, 76);              -- item status / request accepted
            END IF;
        ELSE
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_fun_disabled);
        END IF;
        -- MV_*: the alternate container of the LOV form LOV_BA_STRG_CNTNRS (P_CNTNR_STA 3)
        IF p_new_cntnr_seq IS NULL OR NVL(cntnr_row(p_req, p_new_cntnr_seq).strd_cntnr_sta, 0) <> c_cntnr_alternate THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_pick_new);
        END IF;
        RETURN CASE WHEN p_code = 'MV_ITEM_TO_NEW_CNTNR' THEN 74 END;   -- STR.DISPARBMSG(18, 74, 'CONFIRM')
    END function_confirm;

    -- =========================================================================
    -- FORM LEVEL
    -- =========================================================================
    FUNCTION PARAMETERS_ENTRY (P_PORT_CD IN NUMBER,
                               P_REQ_NBR IN NUMBER,
                               P_REQ_DT  IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_port  NUMBER := P_PORT_CD;
        v_nbr   NUMBER := P_REQ_NBR;
        v_dt    DATE;
        v_rows  NUMBER;
        v_rowid VARCHAR2(30);
    BEGIN
        -- Source: FORM.WHEN-NEW-FORM-INSTANCE (IF :PARAMETER.P_REQ_NBR IS NOT NULL THEN EXECUTE_QUERY) + PRE-QUERY
        IF v_port IS NULL OR v_nbr IS NULL OR P_REQ_DT IS NULL OR FORMS_APX.HIJRI_DATE_ERROR(P_REQ_DT) IS NOT NULL THEN
            RETURN NULL;                                         -- Forms: no / wrong parameter -> no query
        END IF;
        v_dt := FORMS_APX.HIJRI_TEXT_TO_DATE(P_REQ_DT);
        SELECT COUNT(*), MIN(ROWIDTOCHAR(bsr.ROWID)) INTO v_rows, v_rowid FROM ba_strg_reqs bsr
         WHERE bsr.port_cd = v_port AND bsr.strg_req_nbr = v_nbr AND bsr.strg_req_dt = v_dt;
        RETURN CASE WHEN v_rows = 1 THEN v_rowid END;
    END PARAMETERS_ENTRY;

    -- =========================================================================
    -- BLOCK BA_STRG_REQS  (header, query only)
    -- =========================================================================
    PROCEDURE POST_QUERY (P_PORT_CD         IN     NUMBER,
                          P_L_SDP_PORT_NAME    OUT VARCHAR2)
    IS
        v_port NUMBER := P_PORT_CD;
    BEGIN
        -- CGFK$QRY_BA_STRG_REQS_BASR_SDP; NO_DATA_FOUND -> 'رمز الجمرك غير صحيح' pushed without failure
        SELECT l_sdp.port_name INTO POST_QUERY.P_L_SDP_PORT_NAME FROM sd_ports l_sdp WHERE l_sdp.port_cd = v_port;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            P_L_SDP_PORT_NAME := NULL;
    END POST_QUERY;

    PROCEDURE PRE_INSERT
    IS
    BEGIN
        FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_req_insert);        -- every header item Insert Allowed = false
    END PRE_INSERT;

    PROCEDURE PRE_DELETE
    IS
    BEGIN
        FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_req_delete);        -- BA_STRG_REQS Delete Allowed = false
    END PRE_DELETE;

    FUNCTION BA_STRG_REQ_ITEMS_IS_READ_ONLY (P_REQ_STA_CD IN NUMBER)
       RETURN BOOLEAN
    IS
    BEGIN
        RETURN request_is_closed(P_REQ_STA_CD);                  -- BA_STRG_REQ_ITEMS.WHEN-NEW-RECORD-INSTANCE
    END BA_STRG_REQ_ITEMS_IS_READ_ONLY;

    FUNCTION BL_ITEM_SEQ_IS_READ_ONLY (P_REQ_STA_CD      IN NUMBER,
                                       P_GOODS_ORIGIN_CD IN NUMBER)
       RETURN BOOLEAN
    IS
    BEGIN
        RETURN request_is_closed(P_REQ_STA_CD) OR NVL(P_GOODS_ORIGIN_CD, 0) <> c_origin_inside;
    END BL_ITEM_SEQ_IS_READ_ONLY;

    FUNCTION BA_STRG_CNTNRS_IS_READ_ONLY (P_REQ_STA_CD    IN NUMBER,
                                          STRD_CNTNR_STA IN NUMBER)
       RETURN BOOLEAN
    IS
    BEGIN
        -- a new row has no status yet (WHEN-NEW-RECORD-INSTANCE sets 3 for ADD_NEW_CNTNR)
        RETURN request_is_closed(P_REQ_STA_CD) OR NVL(STRD_CNTNR_STA, c_cntnr_alternate) <> c_cntnr_alternate;
    END BA_STRG_CNTNRS_IS_READ_ONLY;

    -- =========================================================================
    -- BLOCK BA_STRG_REQ_ITEMS  (tab page 1)
    -- =========================================================================
    FUNCTION MFST_TYPE_VALIDATION (P_PAGE_PK IN VARCHAR2,
                                   MFST_TYPE IN NUMBER)
       RETURN VARCHAR2
    IS
        v_req ba_strg_reqs%ROWTYPE := request_row(P_PAGE_PK);
    BEGIN
        IF MFST_TYPE IS NULL THEN
            RETURN NULL;                                         -- the REQUIRED validation reports it
        END IF;
        IF NVL(v_req.goods_origin_cd, 0) = c_origin_inside THEN
            RETURN CASE WHEN MFST_TYPE <> 6 THEN c_msg_type_inside END;
        END IF;
        -- MFST_TYPE NOT IN (1, 4) -> RAISE FORM_TRIGGER_FAILURE without a message (APEX text, spec D10)
        RETURN CASE WHEN MFST_TYPE NOT IN (1, 4) THEN c_msg_type_yard END;
    END MFST_TYPE_VALIDATION;

    FUNCTION MFST_NBR2_VALIDATION (P_PAGE_PK IN VARCHAR2,
                                   MFST_TYPE IN NUMBER,
                                   MFST_NBR2 IN NUMBER,
                                   MFST_DT2  IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_req   ba_strg_reqs%ROWTYPE := request_row(P_PAGE_PK);
        v_bl    t_bl;
        v_count NUMBER;
        v_other NUMBER;
    BEGIN
        IF MFST_NBR2 IS NULL OR MFST_TYPE IS NULL THEN
            RETURN NULL;
        END IF;
        v_bl := bl_keys(v_req, MFST_TYPE, MFST_NBR2, MFST_DT2, NULL);
        IF NVL(v_req.goods_origin_cd, 0) = c_origin_inside THEN
            SELECT COUNT(*) INTO v_count FROM vssl_bls vb
             WHERE vb.port_cd = v_bl.port_cd AND vb.mfst_type = v_bl.mfst_type AND vb.mfst_nbr = v_bl.mfst_nbr
               AND vb.dcltn_isn = v_req.dcltn_stats_isn;
            IF v_count = 0 THEN
                RETURN c_msg_check_mfst;
            END IF;
        END IF;
        SELECT COUNT(vm.mfst_nbr) INTO v_count FROM vssl_mfsts vm
         WHERE vm.port_cd = v_bl.port_cd AND vm.mfst_type = v_bl.mfst_type AND vm.mfst_nbr = v_bl.mfst_nbr
           AND vm.mfst_dt = NVL(v_bl.mfst_dt, vm.mfst_dt);
        IF v_count = 0 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 570);            -- no manifest with this number
        END IF;
        -- PU REQ_MFST_NUM: another manifest of the same type already on the request
        SELECT COUNT(*) INTO v_other FROM ba_strg_req_items sri
         WHERE sri.port_cd = v_req.port_cd AND sri.mfst_type = v_bl.mfst_type AND sri.strg_req_nbr = v_req.strg_req_nbr
           AND sri.strg_req_dt = v_req.strg_req_dt AND sri.mfst_nbr <> v_bl.mfst_nbr;
        IF v_other > 0 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 260);            -- one manifest per storage request
        END IF;
        RETURN NULL;
    END MFST_NBR2_VALIDATION;

    FUNCTION BL_SEQ2_VALIDATION (P_PAGE_PK IN VARCHAR2,
                                 MFST_TYPE IN NUMBER,
                                 MFST_NBR2 IN NUMBER,
                                 MFST_DT2  IN VARCHAR2,
                                 BL_SEQ2   IN NUMBER)
       RETURN VARCHAR2
    IS
        v_req ba_strg_reqs%ROWTYPE := request_row(P_PAGE_PK);
    BEGIN
        IF BL_SEQ2 IS NULL OR MFST_NBR2 IS NULL OR MFST_DT2 IS NULL THEN
            RETURN NULL;
        END IF;
        RETURN bl_error(v_req, bl_keys(v_req, MFST_TYPE, MFST_NBR2, MFST_DT2, BL_SEQ2));
    END BL_SEQ2_VALIDATION;

    PROCEDURE BL_SEQ2_WHEN_VALIDATE_ITEM (P_PAGE_PK          IN     VARCHAR2,
                                          MFST_TYPE          IN     NUMBER,
                                          MFST_NBR2          IN     NUMBER,
                                          MFST_DT2           IN     VARCHAR2,
                                          BL_SEQ2            IN     NUMBER,
                                          BL_NBR                OUT VARCHAR2,
                                          BL_TOT_ITEMS          OUT NUMBER,
                                          BL_TOT_KG_WGT         OUT NUMBER,
                                          BL_ITEM_SEQ           OUT NUMBER,
                                          ITEM_GDS_DESC         OUT VARCHAR2,
                                          VBI_CNTNR_SEQ         OUT NUMBER,
                                          VBI_GDS_TYPE_CD       OUT NUMBER,
                                          ITEM_MARK             OUT VARCHAR2,
                                          VBI_ACTL_QTY          OUT NUMBER,
                                          VBI_ACTL_WGT          OUT NUMBER,
                                          VBI_PKG_TYPE_CD       OUT NUMBER,
                                          VSSL_GDS_TYPE_DESC    OUT VARCHAR2,
                                          VSSL_PKG_TYPE_DESC    OUT VARCHAR2)
    IS
        v_req ba_strg_reqs%ROWTYPE := request_row(P_PAGE_PK);
        v_bl  t_bl;
        v     t_vbi;
    BEGIN
        IF BL_SEQ2 IS NULL OR MFST_NBR2 IS NULL OR MFST_DT2 IS NULL THEN
            RETURN;
        END IF;
        v_bl := bl_keys(v_req, MFST_TYPE, MFST_NBR2, MFST_DT2, BL_SEQ2);
        FORMS_APX.CHECK_ERROR(bl_error(v_req, v_bl));            -- IF IS_BL_VALID ... ELSE RAISE FORM_TRIGGER_FAILURE
        -- PU DISP_BL_DATA
        SELECT vb.bl_nbr, vb.bl_tot_kg_wgt, vb.bl_tot_items
          INTO BL_SEQ2_WHEN_VALIDATE_ITEM.BL_NBR, BL_SEQ2_WHEN_VALIDATE_ITEM.BL_TOT_KG_WGT,
               BL_SEQ2_WHEN_VALIDATE_ITEM.BL_TOT_ITEMS
          FROM vssl_bls vb
         WHERE vb.port_cd = v_bl.port_cd AND vb.mfst_type = v_bl.mfst_type AND vb.mfst_nbr = v_bl.mfst_nbr
           AND vb.mfst_dt = v_bl.mfst_dt AND vb.bl_seq = v_bl.bl_seq;
        v := vbi_values(v_bl);                                   -- the first item of the BL (ROWNUM = 1)
        BL_ITEM_SEQ := v.item_seq;
        ITEM_GDS_DESC := v.item_gds_desc;
        VBI_CNTNR_SEQ := v.cntnr_seq;
        VBI_GDS_TYPE_CD := v.gds_type_cd;
        ITEM_MARK := v.item_mark;
        VBI_ACTL_QTY := v.actl_qty;
        VBI_ACTL_WGT := v.actl_wgt;
        VBI_PKG_TYPE_CD := v.pkg_type_cd;
        VSSL_GDS_TYPE_DESC := v.gds_type_desc;
        VSSL_PKG_TYPE_DESC := v.pkg_type_desc;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 240);             -- DISP_BL_DATA: STR.DISPARBMSG(18, 240)
    END BL_SEQ2_WHEN_VALIDATE_ITEM;

    FUNCTION BL_ITEM_SEQ_VALIDATION (P_PAGE_PK   IN VARCHAR2,
                                     MFST_TYPE   IN NUMBER,
                                     MFST_NBR2   IN NUMBER,
                                     MFST_DT2    IN VARCHAR2,
                                     BL_SEQ2     IN NUMBER,
                                     BL_ITEM_SEQ IN NUMBER)
       RETURN VARCHAR2
    IS
        v_req ba_strg_reqs%ROWTYPE := request_row(P_PAGE_PK);
    BEGIN
        IF BL_ITEM_SEQ IS NULL OR BL_SEQ2 IS NULL OR MFST_NBR2 IS NULL OR MFST_DT2 IS NULL THEN
            -- origin 2 attaches one item: the item is required (ATTCH_BL_ITEMS(:BL_ITEM_SEQ))
            RETURN CASE WHEN NVL(v_req.goods_origin_cd, 0) = c_origin_inside AND BL_ITEM_SEQ IS NULL AND BL_SEQ2 IS NOT NULL
                        THEN FORMS_APX.REQUIRED_VALIDATION(ITEM_VALUE => NULL, ITEM_LABEL => 'مسلسل الصنـــف') END;
        END IF;
        RETURN bl_item_error(v_req, bl_keys(v_req, MFST_TYPE, MFST_NBR2, MFST_DT2, BL_SEQ2, BL_ITEM_SEQ));
    END BL_ITEM_SEQ_VALIDATION;

    PROCEDURE BL_ITEM_SEQ_VALIDATE_ITEM (P_PAGE_PK          IN     VARCHAR2,
                                         MFST_TYPE          IN     NUMBER,
                                         MFST_NBR2          IN     NUMBER,
                                         MFST_DT2           IN     VARCHAR2,
                                         BL_SEQ2            IN     NUMBER,
                                         BL_ITEM_SEQ        IN     NUMBER,
                                         ITEM_GDS_DESC         OUT VARCHAR2,
                                         VBI_CNTNR_SEQ         OUT NUMBER,
                                         VBI_GDS_TYPE_CD       OUT NUMBER,
                                         ITEM_MARK             OUT VARCHAR2,
                                         VBI_ACTL_QTY          OUT NUMBER,
                                         VBI_ACTL_WGT          OUT NUMBER,
                                         VBI_PKG_TYPE_CD       OUT NUMBER,
                                         VSSL_GDS_TYPE_DESC    OUT VARCHAR2,
                                         VSSL_PKG_TYPE_DESC    OUT VARCHAR2)
    IS
        v_req ba_strg_reqs%ROWTYPE := request_row(P_PAGE_PK);
        v_bl  t_bl;
        v     t_vbi;
    BEGIN
        IF BL_ITEM_SEQ IS NULL OR BL_SEQ2 IS NULL OR MFST_NBR2 IS NULL OR MFST_DT2 IS NULL THEN
            RETURN;
        END IF;
        v_bl := bl_keys(v_req, MFST_TYPE, MFST_NBR2, MFST_DT2, BL_SEQ2, BL_ITEM_SEQ);
        FORMS_APX.CHECK_ERROR(bl_item_error(v_req, v_bl));
        v := vbi_values(v_bl);
        ITEM_GDS_DESC := v.item_gds_desc;
        VBI_CNTNR_SEQ := v.cntnr_seq;
        VBI_GDS_TYPE_CD := v.gds_type_cd;
        ITEM_MARK := v.item_mark;
        VBI_ACTL_QTY := v.actl_qty;
        VBI_ACTL_WGT := v.actl_wgt;
        VBI_PKG_TYPE_CD := v.pkg_type_cd;
        VSSL_GDS_TYPE_DESC := v.gds_type_desc;
        VSSL_PKG_TYPE_DESC := v.pkg_type_desc;
    END BL_ITEM_SEQ_VALIDATE_ITEM;

    PROCEDURE BA_STRG_REQ_ITEMS_SAVE_ROW (APEX$ROW_STATUS  IN VARCHAR2,
                                          ROW_ID           IN VARCHAR2,
                                          P_PAGE_PK        IN VARCHAR2,
                                          MFST_TYPE        IN NUMBER,
                                          MFST_NBR2        IN NUMBER,
                                          MFST_DT2         IN VARCHAR2,
                                          BL_SEQ2          IN NUMBER,
                                          BL_ITEM_SEQ      IN NUMBER,
                                          P_CURR_PORT_CD   IN NUMBER,
                                          SSO_APP_USER     IN VARCHAR2,
                                          P_GLOBAL_V_WS_ID IN VARCHAR2)
    IS
        v_req    ba_strg_reqs%ROWTYPE := request_row(P_PAGE_PK);
        v_row_id VARCHAR2(30) := ROW_ID;
        v_item   ba_strg_req_items%ROWTYPE;
        v_bl     t_bl;
        v_bl_sta NUMBER;
    BEGIN
        refuse_when_closed(v_req, APEX$ROW_STATUS);              -- WHEN-NEW-RECORD-INSTANCE (REQ_STA_CD 4 / 6)
        IF APEX$ROW_STATUS = 'C' THEN
            -- ON-INSERT: the row is not inserted itself, ATTCH_BL_ITEMS inserts the items of the BL (origin 2: the item)
            v_bl := bl_keys(v_req, MFST_TYPE, MFST_NBR2, MFST_DT2, BL_SEQ2, BL_ITEM_SEQ);
            FORMS_APX.CHECK_ERROR(MFST_TYPE_VALIDATION(P_PAGE_PK, MFST_TYPE));
            FORMS_APX.CHECK_ERROR(MFST_NBR2_VALIDATION(P_PAGE_PK, MFST_TYPE, MFST_NBR2, MFST_DT2));
            FORMS_APX.CHECK_ERROR(bl_error(v_req, v_bl));
            IF NVL(v_req.goods_origin_cd, 0) = c_origin_inside THEN
                FORMS_APX.CHECK_ERROR(BL_ITEM_SEQ_VALIDATION(P_PAGE_PK, MFST_TYPE, MFST_NBR2, MFST_DT2, BL_SEQ2, BL_ITEM_SEQ));
                attach_bl_items(v_req, v_bl, BL_ITEM_SEQ, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
            ELSE
                attach_bl_items(v_req, v_bl, NULL, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
            END IF;
            RETURN;
        END IF;
        BEGIN
            SELECT * INTO v_item FROM ba_strg_req_items sri
             WHERE sri.ROWID = CHARTOROWID(v_row_id)
               AND sri.port_cd = v_req.port_cd AND sri.strg_req_nbr = v_req.strg_req_nbr
               AND sri.strg_req_dt = v_req.strg_req_dt;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                -- 002: a deleted row of a BL already detached by an earlier deleted row of the same save (DETACH_BL_ITEMS
                -- removes every row of the BL); Forms ON-DELETE of that row found nothing to detach and went on
                IF APEX$ROW_STATUS = 'D' THEN
                    RETURN;
                END IF;
                RAISE;
        END;
        IF APEX$ROW_STATUS = 'U' THEN
            -- WHEN-NEW-RECORD-INSTANCE Make_Block_Full_Operation(TRUE, FALSE, ...): an existing row is not updated
            -- (the alternate container is set by the function MV_ITEM_TO_NEW_CNTNR)
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_update);
        ELSIF APEX$ROW_STATUS = 'D' THEN
            -- WHEN-NEW-RECORD-INSTANCE: PKGS_WGT_BALC < ACTL_WGT (partly taken out / repackaged) -> Delete Allowed false
            IF v_item.pkgs_wgt_balc < v_item.actl_wgt OR v_item.bl_seq IS NULL THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_delete);
            END IF;
            -- ON-DELETE: BL_STA_CD 33 -> 18-317, else DETACH_BL_ITEMS (the whole BL, :GLOBAL.BL_SEQ of PRE-DELETE)
            v_bl.port_cd := v_item.port_cd;
            v_bl.mfst_type := v_item.mfst_type;
            v_bl.mfst_nbr := v_item.mfst_nbr;
            v_bl.mfst_dt := v_item.mfst_dt;
            v_bl.bl_seq := v_item.bl_seq;
            v_bl.bl_item_seq := v_item.bl_item_seq;
            SELECT vb.bl_sta_cd INTO v_bl_sta FROM vssl_bls vb
             WHERE vb.port_cd = v_bl.port_cd AND vb.mfst_type = v_bl.mfst_type AND vb.mfst_nbr = v_bl.mfst_nbr
               AND vb.mfst_dt = v_bl.mfst_dt AND vb.bl_seq = v_bl.bl_seq;
            IF v_bl_sta = c_bl_instructions THEN
                FORMS_APX.DISPLAY_ARABIC_ERROR(18, 317);
            END IF;
            detach_bl_items(v_req, v_bl, NULL, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
        END IF;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN                                  -- the row / its BL is not of the open request
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_request);
    END BA_STRG_REQ_ITEMS_SAVE_ROW;

    -- =========================================================================
    -- BLOCK BA_STRG_CNTNRS  (tab page 2)
    -- =========================================================================
    FUNCTION STRD_CNTNR_MRK_VALIDATION (STRD_CNTNR_MRK IN VARCHAR2)
       RETURN VARCHAR2
    IS
        c_chars   CONSTANT VARCHAR2(50) := 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
        c_numbers CONSTANT VARCHAR2(50) := '0123456789';
        v_error   NUMBER := 0;
    BEGIN
        -- Source: BA_STRG_CNTNRS.STRD_CNTNR_MRK.WHEN-VALIDATE-ITEM (only when a value is entered)
        IF STRD_CNTNR_MRK IS NULL THEN
            RETURN NULL;
        END IF;
        FOR i IN 1 .. 4 LOOP                                     -- the first 4 characters are capital letters
            IF NVL(INSTR(c_chars, SUBSTR(STRD_CNTNR_MRK, i, 1)), 0) = 0 THEN
                v_error := 1;
            END IF;
        END LOOP;
        IF NVL(SUBSTR(STRD_CNTNR_MRK, 5, 1), 'x') <> ' ' THEN    -- the fifth character is a space
            v_error := 1;
        END IF;
        IF NVL(LENGTH(SUBSTR(STRD_CNTNR_MRK, 6)), 0) >= 4 THEN   -- then at least 4 digits
            FOR i IN 6 .. LENGTH(STRD_CNTNR_MRK) LOOP
                IF INSTR(c_numbers, SUBSTR(STRD_CNTNR_MRK, i, 1)) = 0 THEN
                    v_error := 1;
                END IF;
            END LOOP;
        ELSE
            v_error := 1;
        END IF;
        RETURN CASE WHEN v_error = 1 THEN c_msg_mark_invalid END;   -- STR.DISPALERT(..., 'CFG_ERROR')
    END STRD_CNTNR_MRK_VALIDATION;

    FUNCTION STRD_CNTNR_TYPE_CD_VALIDATION (STRD_CNTNR_TYPE_CD IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_code   NUMBER;
        v_status cntnr_types.type_status%TYPE;
    BEGIN
        IF STRD_CNTNR_TYPE_CD IS NULL THEN
            RETURN NULL;
        END IF;
        v_code := TO_NUMBER(STRD_CNTNR_TYPE_CD);
        SELECT ct.type_status INTO v_status FROM cntnr_types ct WHERE ct.cntnr_type_cd = v_code;
        IF NVL(v_status, 0) <> 1 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 64);             -- STR.DISPARBMSG(18, 64, 'ERROR') inactive type
        END IF;
        RETURN NULL;
    EXCEPTION
        WHEN NO_DATA_FOUND OR TOO_MANY_ROWS OR VALUE_ERROR THEN  -- CGFK$CHK_BA_STRG_CNTNRS_BSC_CT 'رمز غير صحيح'
            RETURN c_msg_code_invalid;
    END STRD_CNTNR_TYPE_CD_VALIDATION;

    PROCEDURE CNTNR_TYPE_CD_VALIDATE_ITEM (STRD_CNTNR_TYPE_CD  IN     NUMBER,
                                           VSSL_CNTNR_TYPE        OUT VARCHAR2,
                                           STRD_CNTNR_TARE_WGT IN OUT NUMBER)
    IS
        v_code NUMBER := STRD_CNTNR_TYPE_CD;
        v_wgt  cntnr_types.min_tare_wgt%TYPE;
    BEGIN
        -- Source: BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD.WHEN-VALIDATE-ITEM (side effects of an active type)
        FORMS_APX.CHECK_ERROR(STRD_CNTNR_TYPE_CD_VALIDATION(TO_CHAR(v_code)));
        IF v_code IS NULL THEN
            VSSL_CNTNR_TYPE := NULL;
            RETURN;
        END IF;
        SELECT ct.cntnr_type, ct.min_tare_wgt INTO CNTNR_TYPE_CD_VALIDATE_ITEM.VSSL_CNTNR_TYPE, v_wgt FROM cntnr_types ct
         WHERE ct.cntnr_type_cd = v_code;
        STRD_CNTNR_TARE_WGT := v_wgt;                            -- also :GLOBAL.CNTNR_TARE_WGT (read by the tare check)
    END CNTNR_TYPE_CD_VALIDATE_ITEM;

    FUNCTION STRD_CNTNR_TARE_WGT_VALIDATION (STRD_CNTNR_TYPE_CD  IN NUMBER,
                                             STRD_CNTNR_TARE_WGT IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_code NUMBER := STRD_CNTNR_TYPE_CD;
        v_min  cntnr_types.min_tare_wgt%TYPE;
    BEGIN
        IF STRD_CNTNR_TARE_WGT IS NULL OR v_code IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT ct.min_tare_wgt INTO v_min FROM cntnr_types ct WHERE ct.cntnr_type_cd = v_code;
        IF v_min > TO_NUMBER(STRD_CNTNR_TARE_WGT) THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 66);             -- tare below the weight of the type
        END IF;
        RETURN NULL;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN                                  -- the type check reports the code
            RETURN NULL;
        WHEN VALUE_ERROR THEN                                    -- FRM-40212 in Forms
            RETURN c_msg_code_invalid;
    END STRD_CNTNR_TARE_WGT_VALIDATION;

    FUNCTION STRD_CNTNR_GDS_WGT_VALIDATION (P_PAGE_PK          IN VARCHAR2,
                                            STRD_CNTNR_SEQ     IN NUMBER,
                                            STRD_CNTNR_GDS_WGT IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_req    ba_strg_reqs%ROWTYPE;
        v_seq    NUMBER := STRD_CNTNR_SEQ;
        v_tot_wt NUMBER;
    BEGIN
        IF STRD_CNTNR_GDS_WGT IS NULL OR v_seq IS NULL THEN
            RETURN NULL;
        END IF;
        v_req := request_row(P_PAGE_PK);
        SELECT SUM(sri.actl_wgt) INTO v_tot_wt FROM ba_strg_req_items sri
         WHERE sri.port_cd = v_req.port_cd AND sri.strg_req_nbr = v_req.strg_req_nbr AND sri.strg_req_dt = v_req.strg_req_dt
           AND sri.new_strd_cntnr_seq = v_seq;
        IF v_tot_wt > TO_NUMBER(STRD_CNTNR_GDS_WGT) THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 198);            -- goods weight below the items moved into it
        END IF;
        RETURN NULL;
    EXCEPTION
        WHEN VALUE_ERROR THEN
            RETURN c_msg_code_invalid;
    END STRD_CNTNR_GDS_WGT_VALIDATION;

    PROCEDURE BA_STRG_CNTNRS_SAVE_ROW (APEX$ROW_STATUS     IN VARCHAR2,
                                       ROW_ID              IN VARCHAR2,
                                       P_PAGE_PK           IN VARCHAR2,
                                       STRD_CNTNR_MRK      IN VARCHAR2,
                                       STRD_CNTNR_TYPE_CD  IN NUMBER,
                                       STRD_CNTNR_TARE_WGT IN NUMBER,
                                       STRD_CNTNR_GDS_WGT  IN NUMBER,
                                       STRD_CNTNR_RMRKS    IN VARCHAR2)
    IS
        v_req    ba_strg_reqs%ROWTYPE := request_row(P_PAGE_PK);
        v_row_id VARCHAR2(30) := ROW_ID;
        v_mrk    VARCHAR2(100) := STRD_CNTNR_MRK;
        v_type   NUMBER := STRD_CNTNR_TYPE_CD;
        v_tare   NUMBER := STRD_CNTNR_TARE_WGT;
        v_gds    NUMBER := STRD_CNTNR_GDS_WGT;
        v_rmrks  VARCHAR2(4000) := STRD_CNTNR_RMRKS;
        v_sta    NUMBER;
        v_seq    NUMBER;
    BEGIN
        refuse_when_closed(v_req, APEX$ROW_STATUS);              -- WHEN-NEW-RECORD-INSTANCE (REQ_STA_CD 4 / 6)
        IF APEX$ROW_STATUS = 'C' THEN
            -- ON-INSERT only while :GLOBAL.CNTNR_INS = 1 (function ADD_NEW_CNTNR, PU ADJ_FUNS rule); STRD_CNTNR_STA := 3;
            -- PRE-INSERT STRD_CNTNR_SEQ := GET_NEXT_CNTNR_SEQ; CGFK$CLR_FK_ON_INS: no vessel container
            IF NOT new_cntnr_allowed(v_req) THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_insert);
            END IF;
            v_seq := next_cntnr_seq(v_req);
            INSERT INTO ba_strg_cntnrs (port_cd, strg_req_nbr, strg_req_dt, strd_cntnr_seq, cntnr_mrk, cntnr_type_cd,
                                        actl_tare_wgt, gds_wgt, cntnr_rmrks, strd_cntnr_sta)
            VALUES (v_req.port_cd, v_req.strg_req_nbr, v_req.strg_req_dt, v_seq, v_mrk, v_type, v_tare,
                    v_gds, v_rmrks, c_cntnr_alternate);
            RETURN;
        END IF;
        SELECT bsc.strd_cntnr_sta INTO v_sta FROM ba_strg_cntnrs bsc
         WHERE bsc.ROWID = CHARTOROWID(v_row_id)
           AND bsc.port_cd = v_req.port_cd AND bsc.strg_req_nbr = v_req.strg_req_nbr AND bsc.strg_req_dt = v_req.strg_req_dt;
        IF NVL(v_sta, 0) <> c_cntnr_alternate THEN               -- STRD_CNTNR_STA <> 3: no update / no delete
            FORMS_APX.FORM_TRIGGER_FAILURE(CASE APEX$ROW_STATUS WHEN 'U' THEN c_msg_no_update ELSE c_msg_no_delete END);
        END IF;
        IF APEX$ROW_STATUS = 'U' THEN
            UPDATE ba_strg_cntnrs bsc
               SET bsc.cntnr_mrk = v_mrk, bsc.cntnr_type_cd = v_type, bsc.actl_tare_wgt = v_tare, bsc.gds_wgt = v_gds,
                   bsc.cntnr_rmrks = v_rmrks
             WHERE bsc.ROWID = CHARTOROWID(v_row_id);
        ELSIF APEX$ROW_STATUS = 'D' THEN
            -- KEY-DELREC; the FK SRI_CHNG_BSC_FK / SRI_BSC_FK refuses a container with items (Text Messages)
            DELETE FROM ba_strg_cntnrs bsc WHERE bsc.ROWID = CHARTOROWID(v_row_id);
        END IF;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_request);
    END BA_STRG_CNTNRS_SAVE_ROW;

    -- =========================================================================
    -- FUNCTIONS
    -- =========================================================================
    FUNCTION ADJ_FUNS (P_PAGE_PK            IN VARCHAR2,
                       P_SELECTED_CNTNR_SEQ IN NUMBER,
                       P_SELECTED_ITEM_SEQ  IN NUMBER)
       RETURN VARCHAR2
    IS
        v_req   ba_strg_reqs%ROWTYPE := request_row(P_PAGE_PK);
        v_cntnr ba_strg_cntnrs%ROWTYPE;
        v_count NUMBER;
        v_list  VARCHAR2(200);
    BEGIN
        IF v_req.strg_req_nbr IS NULL THEN
            RETURN NULL;
        END IF;
        IF P_SELECTED_CNTNR_SEQ IS NOT NULL THEN                -- block BA_STRG_CNTNRS
            v_list := v_list || ',CNTNR_UNPACK';
            v_cntnr := cntnr_row(v_req, P_SELECTED_CNTNR_SEQ);
            SELECT COUNT(*) INTO v_count FROM ba_strg_req_items sri
             WHERE sri.port_cd = v_req.port_cd AND sri.strg_req_nbr = v_req.strg_req_nbr AND sri.strg_req_dt = v_req.strg_req_dt
               AND sri.strd_cntnr_seq = P_SELECTED_CNTNR_SEQ AND sri.new_strd_cntnr_seq IS NULL;
            IF v_count > 0 AND NVL(v_cntnr.strd_cntnr_sta, 0) = c_cntnr_unpacked AND NOT request_is_closed(v_req.req_sta_cd) THEN
                v_list := v_list || ',MV_ALL_ITEMS_TO_NEW_CNTNR';
            END IF;
        END IF;
        IF new_cntnr_allowed(v_req) THEN                        -- adds a row to the containers grid
            v_list := v_list || ',ADD_NEW_CNTNR';
        END IF;
        IF P_SELECTED_ITEM_SEQ IS NOT NULL THEN                 -- block BA_STRG_REQ_ITEMS
            v_list := v_list || ',MV_ITEM_TO_NEW_CNTNR';
        END IF;
        RETURN LTRIM(v_list, ',');
    END ADJ_FUNS;

    PROCEDURE CHECK_FUNCTION (FUNCTION_CODE        IN     VARCHAR2,
                              P_PAGE_PK            IN     VARCHAR2,
                              P_SELECTED_CNTNR_SEQ IN     NUMBER,
                              P_SELECTED_ITEM_SEQ  IN     NUMBER,
                              P_NEW_CNTNR_SEQ      IN     NUMBER,
                              P_CONFIRM_TEXT          OUT VARCHAR2)
    IS
        v_req ba_strg_reqs%ROWTYPE := request_row(P_PAGE_PK);
        v_nbr NUMBER;
    BEGIN
        v_nbr := function_confirm(UPPER(TRIM(FUNCTION_CODE)), v_req, P_SELECTED_CNTNR_SEQ, P_SELECTED_ITEM_SEQ,
                                  P_NEW_CNTNR_SEQ);
        IF v_nbr IS NOT NULL THEN
            P_CONFIRM_TEXT := FORMS_APX.ARABIC_MESSAGE(18, v_nbr);   -- STR.DISPARBMSG(18, n, 'CONFIRM')
        END IF;
    END CHECK_FUNCTION;

    PROCEDURE EXEC_FUNS (FUNCTION_CODE        IN     VARCHAR2,
                         P_PAGE_PK            IN     VARCHAR2,
                         P_SELECTED_CNTNR_SEQ IN     NUMBER,
                         P_SELECTED_ITEM_SEQ  IN     NUMBER,
                         P_NEW_CNTNR_SEQ      IN     NUMBER,
                         P_MESSAGE               OUT VARCHAR2)
    IS
        v_code      VARCHAR2(50) := UPPER(TRIM(FUNCTION_CODE));
        v_req       ba_strg_reqs%ROWTYPE := request_row(P_PAGE_PK);
        v_cntnr_seq NUMBER := P_SELECTED_CNTNR_SEQ;
        v_new_seq   NUMBER := P_NEW_CNTNR_SEQ;
        v_cntnr     ba_strg_cntnrs%ROWTYPE;
        v_item      ba_strg_req_items%ROWTYPE;
        v_vc        vssl_cntnrs%ROWTYPE;
        v_nbr       NUMBER;
        v_items_wt  NUMBER;
        v_new_wt    NUMBER;
        v_gds_wt    NUMBER;
        v_item_seq  NUMBER;
    BEGIN
        v_nbr := function_confirm(v_code, v_req, v_cntnr_seq, P_SELECTED_ITEM_SEQ, v_new_seq);   -- answered on the page
        P_MESSAGE := c_msg_saved;
        IF v_code = 'CNTNR_UNPACK' THEN
            -- PU CNTNR_UNPACK: the items of the container unpacked (2), the container unpacked (2), the empty container
            -- becomes an item (VC_ACTL_TARE_WT / VC_CNTNR_MRK of the vessel container, POST-QUERY CGFK$QRY_..._BSC_VC)
            v_cntnr := cntnr_row(v_req, v_cntnr_seq);
            BEGIN
                SELECT * INTO v_vc FROM vssl_cntnrs vc
                 WHERE vc.port_cd = v_cntnr.port_cd AND vc.mfst_type = v_cntnr.mfst_type AND vc.mfst_nbr = v_cntnr.mfst_nbr
                   AND vc.mfst_dt = v_cntnr.mfst_dt AND vc.cntnr_seq = v_cntnr.origl_vssl_cntnr_seq;
            EXCEPTION
                WHEN NO_DATA_FOUND THEN
                    NULL;                                        -- POST-QUERY 18-199 only shown; the item gets NULLs
            END;
            UPDATE ba_strg_req_items sri SET sri.strd_item_sta = c_item_unpacked
             WHERE sri.port_cd = v_req.port_cd AND sri.strg_req_nbr = v_req.strg_req_nbr
               AND sri.strg_req_dt = v_req.strg_req_dt AND sri.strd_cntnr_seq = v_cntnr_seq;
            UPDATE ba_strg_cntnrs bsc SET bsc.strd_cntnr_sta = c_cntnr_unpacked
             WHERE bsc.port_cd = v_req.port_cd AND bsc.strg_req_nbr = v_req.strg_req_nbr
               AND bsc.strg_req_dt = v_req.strg_req_dt AND bsc.strd_cntnr_seq = v_cntnr_seq;
            v_item_seq := next_item_seq(v_req);
            INSERT INTO ba_strg_req_items (port_cd, strg_req_nbr, strg_req_dt, strd_item_seq, strd_cntnr_seq, gds_type_cd,
                                           pkg_type_cd, gds_desc, actl_qty, pkgs_qty_balc, actl_wgt, pkgs_wgt_balc, item_mark,
                                           strd_item_sta)
            VALUES (v_req.port_cd, v_req.strg_req_nbr, v_req.strg_req_dt, v_item_seq, NULL, c_empty_gds_type,
                    c_empty_pkg_type, c_empty_desc, 1, 1, v_vc.actl_tare_wt, v_vc.actl_tare_wt, v_vc.cntnr_mrk, NULL);
            P_MESSAGE := FORMS_APX.ARABIC_MESSAGE(18, 71);       -- STR.DISPARBMSG(18, 71, 'INFORMATION')
        ELSIF v_code = 'MV_ALL_ITEMS_TO_NEW_CNTNR' THEN
            -- PU MOVE_ALL_CNTNR_ITEMS
            SELECT NVL(SUM(sri.actl_wgt), 0) INTO v_items_wt FROM ba_strg_req_items sri
             WHERE sri.port_cd = v_req.port_cd AND sri.strg_req_nbr = v_req.strg_req_nbr
               AND sri.strg_req_dt = v_req.strg_req_dt AND sri.strd_cntnr_seq = v_cntnr_seq
               AND sri.new_strd_cntnr_seq IS NULL;
            SELECT NVL(SUM(sri.actl_wgt), 0) INTO v_new_wt FROM ba_strg_req_items sri
             WHERE sri.port_cd = v_req.port_cd AND sri.strg_req_nbr = v_req.strg_req_nbr
               AND sri.strg_req_dt = v_req.strg_req_dt AND sri.strd_cntnr_seq = v_new_seq;
            v_gds_wt := NVL(cntnr_row(v_req, v_new_seq).gds_wgt, 0);
            IF v_gds_wt >= v_items_wt + v_new_wt THEN
                UPDATE ba_strg_req_items sri SET sri.new_strd_cntnr_seq = v_new_seq, sri.strd_item_sta = c_item_moved
                 WHERE sri.port_cd = v_req.port_cd AND sri.strg_req_nbr = v_req.strg_req_nbr
                   AND sri.strg_req_dt = v_req.strg_req_dt AND sri.strd_cntnr_seq = v_cntnr_seq
                   AND sri.new_strd_cntnr_seq IS NULL;
                P_MESSAGE := FORMS_APX.ARABIC_MESSAGE(18, 77);   -- STR.DISPARBMSG(18, 77, 'INFORMATION')
            ELSE
                FORMS_APX.DISPLAY_ARABIC_ERROR(18, 78);          -- the items weigh more than the alternate container
            END IF;
        ELSIF v_code = 'MV_ITEM_TO_NEW_CNTNR' THEN
            v_item := item_row(v_req, P_SELECTED_ITEM_SEQ);
            v_gds_wt := cntnr_row(v_req, v_new_seq).gds_wgt;
            SELECT SUM(sri.actl_wgt) INTO v_new_wt FROM ba_strg_req_items sri
             WHERE sri.port_cd = v_req.port_cd AND sri.strg_req_nbr = v_req.strg_req_nbr
               AND sri.strg_req_dt = v_req.strg_req_dt AND sri.new_strd_cntnr_seq = v_new_seq;
            -- SUM_ITEM_WGT + :BA_STRG_REQ_ITEMS.VBI_ACTL_WGT > CNTNR_GDS_WGT (no NVL in Forms: an empty alternate
            -- container is never refused - SUGGESTION: NVL(SUM, 0), business decision, spec D9)
            IF v_new_wt + v_item.actl_wgt > v_gds_wt THEN
                FORMS_APX.DISPLAY_ARABIC_ERROR(18, 198);
            END IF;
            UPDATE ba_strg_req_items sri SET sri.strd_item_sta = c_item_moved, sri.new_strd_cntnr_seq = v_new_seq
             WHERE sri.port_cd = v_req.port_cd AND sri.strg_req_nbr = v_req.strg_req_nbr
               AND sri.strg_req_dt = v_req.strg_req_dt AND sri.strd_item_seq = v_item.strd_item_seq;
        END IF;
    END EXEC_FUNS;

    -- =========================================================================
    -- PACKAGE VERSION   (SELECT SPSS4140.PKG_VERSION FROM dual;)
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
    -- -- APEX-DA: BA_STRG_REQS.STRG_REQ_NBR.KEY-NEXT-ITEM / KEY-LISTVAL (LOV form LOV_BA_STRG_REQS), REQ_NBR_LOV_BUT,
    --    STRG_REQ_DT KEY-NEXT-ITEM / WHEN-VALIDATE-ITEM, PU ENABLE_REQ_NBR / INIT_REQ_REC - not converted: the page is
    --    opened by SPSS4120 OPEN_OUT_ITEMS on the open request; the header is query only (spec D2).
    -- -- APEX-DA: BA_STRG_REQS.GOODS_ORIGIN_CD.WHEN-VALIDATE-ITEM shows tab pages that do not exist in this form - dropped (D3).
    -- -- APEX-DA: BA_STRG_REQ_ITEMS.MFST_NBR2.KEY-LISTVAL / MFST_NBR_LOV (LOV form LOV_VSSL_MFSTS -> :GLOBAL.MFST_NBR /
    --    MFST_DT / ARRVL_DT / VSSL_ARBC_NAME / VYG_NBR) = Popup LOV of the column MFST_NBR2 with Additional Outputs.
    -- -- APEX-DA: BA_STRG_REQ_ITEMS.BL_SEQ2.KEY-LISTVAL / BL_SEQ_BTN (LOV form LOV_VSSL_BLS -> :GLOBAL.BL_SEQ / BL_NBR /
    --    BL_TOT_ITEMS / BL_TOT_KG_WGT) = Popup LOV LOV_STORAGE_REQUEST_BLS of the column BL_SEQ2.
    -- -- APEX-DA: BA_STRG_REQ_ITEMS.BL_ITEM_SEQ.KEY-LISTVAL / BL_ITEMS_SEQ_BUT (origin 2, LOV form LOV_VSSL_BL_ITEMS ->
    --    :GLOBAL.ITEM_SEQ) = Popup LOV of the column BL_ITEM_SEQ (P_BL_SEQ := BL_ITEM_SEQ in Forms - the BL sequence
    --    BL_SEQ2 is passed here, spec D7).
    -- -- APEX-DA: BA_STRG_REQ_ITEMS.NEW_STRD_CNTNR_SEQ.KEY-LISTVAL / WHEN-VALIDATE-ITEM / NEW_STRD_CNTNR_SEQ2 - only
    --    entrable in the CHANGE_CNTNR mode of MV_ITEM_TO_NEW_CNTNR: the function sets it (P4140_NEW_CNTNR_SEQ, 18-198).
    -- -- APEX-DA: BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ.KEY-LISTVAL / KEY-NEXT-ITEM, BA_STRG_CNTNRS.STRD_CNTNR_SEQ.KEY-LISTVAL /
    --    KEY-NEXT-ITEM (re-query of one row) - the grids show every row of the request (toolbar search, spec D4).
    -- -- APEX-DA: BA_STRG_CNTNRS.VC_CNTNR_RMRKS.KEY-LISTVAL / WHEN-VALIDATE-ITEM (vessel container LOV, not entrable:
    --    INTRFACE.MAKE_FIELD_ENTRABLE FALSE in WHEN-NEW-RECORD-INSTANCE) - display only.
    -- -- APEX-DA: WHEN-NEW-BLOCK-INSTANCE CLEAR_BLOCK / EXECUTE_QUERY after an attach (:GLOBAL.ATT_BL) - the page reloads
    --    after SAVE (branch).
    -- -- APEX-DA: PU ADJ_FUNS enable / disable per block - checked when the function runs (CHECK_FUNCTION, spec D8).
END SPSS4140;
/
SHOW ERRORS
