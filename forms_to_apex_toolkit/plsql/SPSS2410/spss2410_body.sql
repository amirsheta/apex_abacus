-- =============================================================================
-- Package body: SPSS2410   (matches spss2410_spec.sql - f345 standard)
-- Source form : SPSS2410.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 002 (comments: ITEM_SEQ Popup LOV)
-- Author      : Claude Code     Created: 2026-12-01
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK (the page commits),
--        parameters named after their binds without I_ / IO_ / O_; page items P<page>_X -> P_X;
--        inside SQL every parameter is qualified with its member name; identifiers <= 30 bytes; no BOOLEAN in SQL.
-- Layout: CONSTANTS -> PRIVATE HELPERS -> f345 HELPERS -> BLOCK VSSL_BL_ITEMS (query, record, items, DML)
--         -> VERSION -> UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only).
-- Status: NOT COMPILED.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS2410
AS
    -- VSSL_BLS.PNLTY_STA (CG_REF_CODES PNLTY_STATUS) and VSSL_BL_ITEMS.VARIANCE_STA_CD (BL_ITEM_VARIANCE_STATUS)
    c_pnlty_excess      CONSTANT NUMBER := 1;    -- زيادة
    c_pnlty_full_short  CONSTANT NUMBER := 2;    -- نقص كامل
    c_pnlty_part_short  CONSTANT NUMBER := 3;    -- نقص جزئي
    -- variance types 1 نقص كامل, 2 نقص طرود, 3 زيادة بالكامل, 4 زيادة طرود (XML list of VARIANCE_STA_CD)

    -- APEX-only texts (Forms: a block property or an FRM message) - review at UAT
    c_msg_no_record     CONSTANT VARCHAR2(200) := 'لا يوجد صنف مفتوح، اختر الصنف أولاً';
    c_msg_no_insert     CONSTANT VARCHAR2(200) := 'لا يمكن إضافة صنف جديد للبوليصة من هذه الشاشة';      -- D1
    c_msg_parent        CONSTANT VARCHAR2(100) := 'أصناف بوليصة شحن';                                   -- CGRI$ <p1>

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================

    -- delete checks of the Designer CGRI$CHK_VSSL_BL_ITEMS: a dependent row exists -> MSGGETTEXT(5, 'Cannot delete <p1>
    -- while dependent <p2> exists', parent, child) = CIC_AMSG 5 'لا يمكن حذف %s طالما أن التابع %s موجود' (as SPSS2120)
    PROCEDURE refuse_if_children (p_count IN NUMBER, p_parent IN VARCHAR2, p_child IN VARCHAR2)
    IS
    BEGIN
        IF p_count > 0 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE('لا يمكن حذف ' || p_parent || ' طالما أن التابع ' || p_child || ' موجود');
        END IF;
    END refuse_if_children;

    -- the open record (P0_PAGE_PK = ROWID of VSSL_BL_ITEMS); no record -> c_msg_no_record
    FUNCTION item_row (p_page_pk IN VARCHAR2) RETURN vssl_bl_items%ROWTYPE
    IS
        v_row vssl_bl_items%ROWTYPE;
    BEGIN
        IF p_page_pk IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_record);
        END IF;
        SELECT * INTO v_row FROM vssl_bl_items vbi WHERE vbi.ROWID = CHARTOROWID(p_page_pk);
        RETURN v_row;
    EXCEPTION
        WHEN NO_DATA_FOUND OR SYS_INVALID_ROWID THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_record);   -- raises: no RETURN needed
            RAISE;
    END item_row;

    -- the item exists in the BL (ITEM_SEQ.WHEN-VALIDATE-ITEM count)
    FUNCTION item_count (p_port_cd   IN NUMBER,
                         p_mfst_type IN NUMBER,
                         p_mfst_nbr  IN NUMBER,
                         p_mfst_dt   IN DATE,
                         p_bl_seq    IN NUMBER,
                         p_item_seq  IN NUMBER) RETURN NUMBER
    IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_count FROM vssl_bl_items vbi
         WHERE vbi.port_cd = p_port_cd AND vbi.mfst_type = p_mfst_type
           AND vbi.mfst_nbr = p_mfst_nbr AND vbi.mfst_dt = p_mfst_dt
           AND vbi.bl_seq = p_bl_seq AND vbi.item_seq = p_item_seq;
        RETURN v_count;
    END item_count;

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
        P_PAGE_PK := FORMS_APX.ROWID_FROM_URL(P_PAGE_PK);   -- URL-safe ROWID of page 241001 -> ROWID
        SELECT COUNT(*) INTO v_cnt FROM vssl_bl_items vbi WHERE vbi.ROWID = CHARTOROWID(P0_PAGE_PK_CHECK.P_PAGE_PK);
        IF v_cnt = 0 THEN
            P_PAGE_PK := NULL;
        END IF;
    EXCEPTION
        WHEN OTHERS THEN   -- not a ROWID (ORA-01410)
            P_PAGE_PK := NULL;
    END P0_PAGE_PK_CHECK;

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
        -- PRE-QUERY: PORT_CD .. BL_SEQ := :PARAMETER.P_MFST_* / P_BL_SEQ (here the header items, copied from the
        -- parameters by the page process PARAMETERS); ITEM_SEQ := :GLOBAL.ITEM_SEQ. The QBE sub-queries on CNTNR_MRK,
        -- BL_NBR, GDS_TYPE_DESC, PKG_TYPE_DESC are not needed: the record is found by its key.
        SELECT MIN(ROWIDTOCHAR(vbi.ROWID)) INTO v_rowid FROM vssl_bl_items vbi
         WHERE vbi.port_cd = PRE_QUERY.P_PORT_CD AND vbi.mfst_type = PRE_QUERY.P_MFST_TYPE
           AND vbi.mfst_nbr = PRE_QUERY.P_MFST_NBR AND vbi.mfst_dt = v_mfst_dt
           AND vbi.bl_seq = PRE_QUERY.P_BL_SEQ AND vbi.item_seq = PRE_QUERY.P_ITEM_SEQ;
        RETURN v_rowid;                                   -- NULL: FRM-40301 query caused no records
    END PRE_QUERY;

    PROCEDURE POST_QUERY (P_PORT_CD              IN     NUMBER,
                          P_MFST_TYPE            IN     NUMBER,
                          P_MFST_NBR             IN     NUMBER,
                          P_MFST_DT              IN     VARCHAR2,
                          P_BL_SEQ               IN     NUMBER,
                          P_CNTNR_SEQ            IN     NUMBER,
                          P_GDS_TYPE_CD          IN     NUMBER,
                          P_PKG_TYPE_CD          IN     NUMBER,
                          P_L_CNTT_CNTNR_TYPE       OUT VARCHAR2,
                          P_L_VC_CNTNR_TYPE_CD      OUT NUMBER,
                          P_L_VC_CNTNR_MRK          OUT VARCHAR2,
                          P_L_SHP_VSSL_ARBC_NAME    OUT VARCHAR2,
                          P_L_SDP_PORT_NAME         OUT VARCHAR2,
                          P_L_VM_SHIP_CD            OUT NUMBER,
                          P_BL_PNLTY_STA            OUT NUMBER,
                          P_L_VB_BL_NBR             OUT VARCHAR2,
                          P_L_VB_BL_STG_CD          OUT NUMBER,
                          P_L_SGT_GDS_TYPE_DESC     OUT VARCHAR2,
                          P_L_SGT_MARK_REQ          OUT NUMBER,
                          P_L_PT_PKG_TYPE_DESC      OUT VARCHAR2)
    IS
        v_mfst_dt DATE := FORMS_APX.HIJRI_TEXT_TO_DATE(P_MFST_DT);
    BEGIN
        -- Forms: each look-up runs when its keys are not null; NO_DATA_FOUND -> STR.DISPARBMSG(18, n, 'ERROR') without
        -- a failure (the record stays). Here the message text is shown in the name item (as SPSS2400 POST_QUERY).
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
                    P_L_VC_CNTNR_MRK := FORMS_APX.ARABIC_MESSAGE(18, 227);
            END;
        END IF;
        -- CGFK$QRY_VSSL_BL_ITEMS_VBI_VB_ (BL, manifest, port, vessel)
        BEGIN
            SELECT l_vb.bl_stg_cd, l_vb.bl_nbr, l_vb.pnlty_sta, l_vm.ship_cd, l_sdp.port_name, l_shp.vssl_arbc_name
              INTO POST_QUERY.P_L_VB_BL_STG_CD, POST_QUERY.P_L_VB_BL_NBR, POST_QUERY.P_BL_PNLTY_STA,
                   POST_QUERY.P_L_VM_SHIP_CD, POST_QUERY.P_L_SDP_PORT_NAME, POST_QUERY.P_L_SHP_VSSL_ARBC_NAME
              FROM vssl_bls l_vb, vssl_mfsts l_vm, sd_ports l_sdp, ships l_shp
             WHERE l_vb.mfst_type = POST_QUERY.P_MFST_TYPE AND l_vb.mfst_nbr = POST_QUERY.P_MFST_NBR
               AND l_vb.mfst_dt = v_mfst_dt AND l_vb.bl_seq = POST_QUERY.P_BL_SEQ
               AND l_vb.port_cd = POST_QUERY.P_PORT_CD
               AND l_vm.mfst_dt = l_vb.mfst_dt AND l_vm.port_cd = l_vb.port_cd
               AND l_vm.mfst_type = l_vb.mfst_type AND l_vm.mfst_nbr = l_vb.mfst_nbr
               AND l_sdp.port_cd = l_vm.port_cd
               AND l_shp.port_cd = l_vm.port_cd AND l_shp.ship_cd = l_vm.ship_cd
               AND ROWNUM = 1;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                P_L_VB_BL_NBR := FORMS_APX.ARABIC_MESSAGE(18, 228);
        END;
        -- CGFK$QRY_VSSL_BL_ITEMS_VBI_SGT (goods type)
        IF P_GDS_TYPE_CD IS NOT NULL THEN
            BEGIN
                SELECT l_sgt.mark_req, l_sgt.gds_type_desc
                  INTO POST_QUERY.P_L_SGT_MARK_REQ, POST_QUERY.P_L_SGT_GDS_TYPE_DESC
                  FROM sea_goods_types l_sgt
                 WHERE l_sgt.gds_type_cd = POST_QUERY.P_GDS_TYPE_CD;
            EXCEPTION
                WHEN NO_DATA_FOUND THEN
                    P_L_SGT_GDS_TYPE_DESC := FORMS_APX.ARABIC_MESSAGE(18, 229);
            END;
        END IF;
        -- CGFK$QRY_VSSL_BL_ITEMS_VBI_PT_ (package type)
        IF P_PKG_TYPE_CD IS NOT NULL THEN
            BEGIN
                SELECT l_pt.pkg_type_desc INTO POST_QUERY.P_L_PT_PKG_TYPE_DESC
                  FROM pkg_types l_pt
                 WHERE l_pt.pkg_type_cd = POST_QUERY.P_PKG_TYPE_CD;
            EXCEPTION
                WHEN NO_DATA_FOUND THEN
                    P_L_PT_PKG_TYPE_DESC := FORMS_APX.ARABIC_MESSAGE(18, 231);
            END;
        END IF;
    END POST_QUERY;

    -- =========================================================================
    -- BLOCK VSSL_BL_ITEMS - record
    -- =========================================================================
    PROCEDURE WHEN_NEW_RECORD_INSTANCE (P_PORT_CD              IN     NUMBER,
                                        P_MFST_TYPE            IN     NUMBER,
                                        P_MFST_NBR             IN     NUMBER,
                                        P_MFST_DT              IN     VARCHAR2,
                                        P_BL_SEQ               IN     NUMBER,
                                        P_L_SDP_PORT_NAME         OUT VARCHAR2,
                                        P_L_SHP_VSSL_ARBC_NAME    OUT VARCHAR2,
                                        P_L_VB_BL_NBR             OUT VARCHAR2,
                                        P_BL_PNLTY_STA            OUT NUMBER)
    IS
        v_mfst_dt DATE := FORMS_APX.HIJRI_TEXT_TO_DATE(P_MFST_DT);
    BEGIN
        -- IF :SYSTEM.RECORD_STATUS <> 'NEW' THEN RETURN (the page process runs only while no record is open);
        -- :PORT_CD .. :BL_SEQ := :PARAMETER.* is the page process PARAMETERS. The lock of VARIANCE_QTY / VARIANCE_WT
        -- (INSERT / UPDATE_ALLOWED false) = their Read Only condition (no record open).
        IF P_BL_SEQ IS NULL THEN
            RETURN;                                        -- no caller BL (D4)
        END IF;
        BEGIN
            SELECT sdp.port_name INTO WHEN_NEW_RECORD_INSTANCE.P_L_SDP_PORT_NAME
              FROM sd_ports sdp WHERE sdp.port_cd = WHEN_NEW_RECORD_INSTANCE.P_PORT_CD;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                P_L_SDP_PORT_NAME := FORMS_APX.ARABIC_MESSAGE(18, 167);   -- STR.DISPARBMSG(18, 167, 'ERROR')
        END;
        BEGIN
            SELECT shp.vssl_arbc_name INTO WHEN_NEW_RECORD_INSTANCE.P_L_SHP_VSSL_ARBC_NAME
              FROM vssl_mfsts vm, ships shp
             WHERE vm.port_cd = WHEN_NEW_RECORD_INSTANCE.P_PORT_CD AND vm.mfst_type = WHEN_NEW_RECORD_INSTANCE.P_MFST_TYPE
               AND vm.mfst_nbr = WHEN_NEW_RECORD_INSTANCE.P_MFST_NBR AND vm.mfst_dt = v_mfst_dt
               AND vm.port_cd = shp.port_cd AND vm.ship_cd = shp.ship_cd;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                P_L_SHP_VSSL_ARBC_NAME := FORMS_APX.ARABIC_MESSAGE(18, 232);
        END;
        BEGIN
            SELECT vb.bl_nbr, vb.pnlty_sta
              INTO WHEN_NEW_RECORD_INSTANCE.P_L_VB_BL_NBR, WHEN_NEW_RECORD_INSTANCE.P_BL_PNLTY_STA
              FROM vssl_bls vb
             WHERE vb.port_cd = WHEN_NEW_RECORD_INSTANCE.P_PORT_CD AND vb.mfst_type = WHEN_NEW_RECORD_INSTANCE.P_MFST_TYPE
               AND vb.mfst_nbr = WHEN_NEW_RECORD_INSTANCE.P_MFST_NBR AND vb.mfst_dt = v_mfst_dt
               AND vb.bl_seq = WHEN_NEW_RECORD_INSTANCE.P_BL_SEQ;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                P_L_VB_BL_NBR := FORMS_APX.ARABIC_MESSAGE(18, 233);
        END;
    END WHEN_NEW_RECORD_INSTANCE;

    FUNCTION WHEN_VALIDATE_RECORD (P_VARIANCE_STA_CD IN NUMBER,
                                   P_VARIANCE_QTY    IN NUMBER,
                                   P_VARIANCE_WT     IN NUMBER,
                                   P_ACTL_QTY        IN NUMBER,
                                   P_ACTL_WGT        IN NUMBER)
       RETURN VARCHAR2
    IS
    BEGIN
        -- the trigger repeats the checks of VARIANCE_QTY / VARIANCE_WT WHEN-VALIDATE-ITEM (first failure wins)
        RETURN NVL(VARIANCE_QTY_VALIDATION(P_VARIANCE_STA_CD, P_VARIANCE_QTY, P_ACTL_QTY),
                   VARIANCE_WT_VALIDATION(P_VARIANCE_STA_CD, P_VARIANCE_WT, P_ACTL_WGT));
    END WHEN_VALIDATE_RECORD;

    -- =========================================================================
    -- BLOCK VSSL_BL_ITEMS - items (navigation order)
    -- =========================================================================
    FUNCTION ITEM_SEQ_VALIDATION (P_PORT_CD   IN NUMBER,
                                  P_MFST_TYPE IN NUMBER,
                                  P_MFST_NBR  IN NUMBER,
                                  P_MFST_DT   IN VARCHAR2,
                                  P_BL_SEQ    IN NUMBER,
                                  P_ITEM_SEQ  IN NUMBER)
       RETURN VARCHAR2
    IS
    BEGIN
        IF P_ITEM_SEQ IS NULL THEN
            RETURN NULL;
        END IF;
        -- SUGGESTION: Forms tests ITEM_EXIST < 0 (never true) and then gets FRM-40301 from the query; the intent of
        -- message 18-219 is "no such item in the BL" (D3)
        IF item_count(P_PORT_CD, P_MFST_TYPE, P_MFST_NBR, FORMS_APX.HIJRI_TEXT_TO_DATE(P_MFST_DT), P_BL_SEQ,
                      P_ITEM_SEQ) = 0 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 219);   -- STR.DISPARBMSG(18, 219, 'ERROR') + FTF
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
        IF P_ITEM_SEQ IS NOT NULL THEN
            P_ITEM_EXISTS := 'Y';                          -- :GLOBAL.ITEM_SEQ := :ITEM_SEQ -> EXECUTE_QUERY
        END IF;
    END ITEM_SEQ_WHEN_VALIDATE_ITEM;

    FUNCTION VARIANCE_STA_CD_VALIDATION (P_BL_PNLTY_STA    IN NUMBER,
                                         P_VARIANCE_STA_CD IN NUMBER)
       RETURN VARCHAR2
    IS
    BEGIN
        IF (P_BL_PNLTY_STA = c_pnlty_excess AND P_VARIANCE_STA_CD NOT IN (3, 4))
           OR (P_BL_PNLTY_STA = c_pnlty_full_short AND P_VARIANCE_STA_CD <> 1)
           OR (P_BL_PNLTY_STA = c_pnlty_part_short AND P_VARIANCE_STA_CD <> 2) THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 221);   -- STR.DISPARBMSG(18, 221, 'ERROR') + FTF
        END IF;
        RETURN NULL;
    END VARIANCE_STA_CD_VALIDATION;

    PROCEDURE VARIANCE_STA_CD_VALIDATE_ITEM (P_BL_PNLTY_STA    IN     NUMBER,
                                             P_VARIANCE_STA_CD IN     NUMBER,
                                             P_ACTL_QTY        IN     NUMBER,
                                             P_ACTL_WGT        IN     NUMBER,
                                             P_VARIANCE_QTY    IN OUT NUMBER,
                                             P_VARIANCE_WT     IN OUT NUMBER)
    IS
    BEGIN
        FORMS_APX.CHECK_ERROR(VARIANCE_STA_CD_VALIDATION(P_BL_PNLTY_STA, P_VARIANCE_STA_CD));
        IF P_VARIANCE_STA_CD IN (1, 3) THEN               -- full shortage / full excess: the whole item
            P_VARIANCE_QTY := P_ACTL_QTY;
            P_VARIANCE_WT := P_ACTL_WGT;
        END IF;
        -- APEX-DA: SET_ITEM_PROPERTY VARIANCE_QTY / VARIANCE_WT INSERT / UPDATE_ALLOWED (false for 1 / 3, else true)
        --          = DA "VARIANCE_STA_CD LOCK"; ITEM_IS_VALID false = the next change / SAVE validates them again.
    END VARIANCE_STA_CD_VALIDATE_ITEM;

    FUNCTION VARIANCE_QTY_VALIDATION (P_VARIANCE_STA_CD IN NUMBER,
                                      P_VARIANCE_QTY    IN NUMBER,
                                      P_ACTL_QTY        IN NUMBER)
       RETURN VARCHAR2
    IS
    BEGIN
        IF P_VARIANCE_STA_CD IN (1, 3) THEN
            IF P_VARIANCE_QTY <> P_ACTL_QTY THEN
                RETURN FORMS_APX.ARABIC_MESSAGE(18, 222);
            END IF;
        ELSIF P_VARIANCE_QTY >= P_ACTL_QTY THEN            -- Forms ELSE: also a NULL variance type
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 223);
        END IF;
        RETURN NULL;
    END VARIANCE_QTY_VALIDATION;

    FUNCTION VARIANCE_WT_VALIDATION (P_VARIANCE_STA_CD IN NUMBER,
                                     P_VARIANCE_WT     IN NUMBER,
                                     P_ACTL_WGT        IN NUMBER)
       RETURN VARCHAR2
    IS
    BEGIN
        IF P_VARIANCE_STA_CD IN (1, 3) THEN
            IF P_VARIANCE_WT <> P_ACTL_WGT THEN
                RETURN FORMS_APX.ARABIC_MESSAGE(18, 224);
            END IF;
        ELSIF P_VARIANCE_WT >= P_ACTL_WGT THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 226);
        END IF;
        RETURN NULL;
    END VARIANCE_WT_VALIDATION;

    -- =========================================================================
    -- BLOCK VSSL_BL_ITEMS - DML
    -- =========================================================================
    PROCEDURE PRE_INSERT
    IS
    BEGIN
        -- SUGGESTION (D1): the Forms block allows an insert, but its new record only carries the query keys (every
        -- other column is display only) - an insert would create an empty BL item. Refused here.
        FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_insert);
    END PRE_INSERT;

    PROCEDURE SAVE_ROW (P_PAGE_PK         IN VARCHAR2,
                        P_VARIANCE_STA_CD IN NUMBER,
                        P_VARIANCE_QTY    IN NUMBER,
                        P_VARIANCE_WT     IN NUMBER)
    IS
        v_row vssl_bl_items%ROWTYPE := item_row(P_PAGE_PK);
    BEGIN
        -- default UPDATE of the changed updatable columns (Designer table usage: VARIANCE_STA_CD / QTY / WT, NUL allowed)
        UPDATE vssl_bl_items vbi
           SET vbi.variance_sta_cd = SAVE_ROW.P_VARIANCE_STA_CD,
               vbi.variance_qty = SAVE_ROW.P_VARIANCE_QTY,
               vbi.variance_wt = SAVE_ROW.P_VARIANCE_WT
         WHERE vbi.ROWID = CHARTOROWID(SAVE_ROW.P_PAGE_PK)
           AND vbi.item_seq = v_row.item_seq;
    END SAVE_ROW;

    PROCEDURE KEY_DELREC (P_PAGE_PK IN VARCHAR2)
    IS
        v_row vssl_bl_items%ROWTYPE := item_row(P_PAGE_PK);
        v_cnt NUMBER;
    BEGIN
        -- CGRI$CHK_VSSL_BL_ITEMS (P_CHECK_BOTH TRUE): the Designer "(x = p OR x IS NULL AND p IS NULL)" terms are plain
        -- equalities here because every key of an open record is set
        SELECT COUNT(*) INTO v_cnt FROM sea_dlvy_items sdi
         WHERE sdi.mfst_dt = v_row.mfst_dt AND sdi.mfst_type = v_row.mfst_type AND sdi.mfst_port_cd = v_row.port_cd
           AND sdi.item_seq = v_row.item_seq AND sdi.bl_seq = v_row.bl_seq AND sdi.mfst_nbr = v_row.mfst_nbr
           AND ROWNUM = 1;
        refuse_if_children(v_cnt, c_msg_parent, 'أصناف اذن التسليم');
        SELECT COUNT(*) INTO v_cnt FROM transhp_items tri
         WHERE tri.mfst_nbr = v_row.mfst_nbr AND tri.mfst_dt = v_row.mfst_dt AND tri.item_seq = v_row.item_seq
           AND tri.bl_seq = v_row.bl_seq AND tri.port_cd = v_row.port_cd AND tri.mfst_type = v_row.mfst_type
           AND ROWNUM = 1;
        refuse_if_children(v_cnt, 'VSSL_BL_ITEMS', 'TRANSHP_ITEMS');
        SELECT COUNT(*) INTO v_cnt FROM dec_sea_crgo_dtl_lnk dscdl
         WHERE dscdl.mfst_dt = v_row.mfst_dt AND dscdl.mfst_type = v_row.mfst_type AND dscdl.mfst_port_cd = v_row.port_cd
           AND dscdl.bl_item_seq = v_row.item_seq AND dscdl.bl_seq = v_row.bl_seq AND dscdl.mfst_nbr = v_row.mfst_nbr
           AND ROWNUM = 1;
        refuse_if_children(v_cnt, 'VSSL_BL_ITEMS', 'DEC_SEA_CRGO_DTL_LNK');
        SELECT COUNT(*) INTO v_cnt FROM smpl_items sitms
         WHERE sitms.mfst_type = v_row.mfst_type AND sitms.item_seq = v_row.item_seq AND sitms.bl_seq = v_row.bl_seq
           AND sitms.mfst_port_cd = v_row.port_cd AND sitms.mfst_nbr = v_row.mfst_nbr AND sitms.mfst_dt = v_row.mfst_dt
           AND ROWNUM = 1;
        refuse_if_children(v_cnt, 'VSSL_BL_ITEMS', 'SMPL_ITEMS');
        SELECT COUNT(*) INTO v_cnt FROM ba_strg_req_items sri
         WHERE sri.mfst_dt = v_row.mfst_dt AND sri.mfst_type = v_row.mfst_type AND sri.bl_item_seq = v_row.item_seq
           AND sri.bl_seq = v_row.bl_seq AND sri.port_cd = v_row.port_cd AND sri.mfst_nbr = v_row.mfst_nbr
           AND ROWNUM = 1;
        refuse_if_children(v_cnt, 'VSSL_BL_ITEMS', 'BA_STRG_REQ_ITEMS');
        SELECT COUNT(*) INTO v_cnt FROM transhp_items tri
         WHERE tri.out_mfst_nbr = v_row.mfst_nbr AND tri.out_mfst_dt = v_row.mfst_dt
           AND tri.out_mfst_type = v_row.mfst_type AND tri.out_item_seq = v_row.item_seq
           AND tri.out_bl_seq = v_row.bl_seq AND tri.port_cd = v_row.port_cd
           AND ROWNUM = 1;
        refuse_if_children(v_cnt, 'VSSL_BL_ITEMS', 'TRANSHP_ITEMS');
        SELECT COUNT(*) INTO v_cnt FROM bl_item_entries bintries
         WHERE bintries.port_cd = v_row.port_cd AND bintries.mfst_nbr = v_row.mfst_nbr
           AND bintries.mfst_dt = v_row.mfst_dt AND bintries.mfst_type = v_row.mfst_type
           AND bintries.item_seq = v_row.item_seq AND bintries.bl_seq = v_row.bl_seq
           AND ROWNUM = 1;
        refuse_if_children(v_cnt, c_msg_parent, 'Bl Item Entries');
        SELECT COUNT(*) INTO v_cnt FROM shpmts_trnfr_items sti
         WHERE sti.srce_port_cd = v_row.port_cd AND sti.vssl_mfst_nbr = v_row.mfst_nbr
           AND sti.mfst_type = v_row.mfst_type AND sti.vssl_mfst_dt = v_row.mfst_dt
           AND sti.bl_item_seq = v_row.item_seq AND sti.bl_seq = v_row.bl_seq
           AND ROWNUM = 1;
        refuse_if_children(v_cnt, 'VSSL_BL_ITEMS', 'SHPMTS_TRNFR_ITEMS');
        SELECT COUNT(*) INTO v_cnt FROM dcltn_insptn_poses dip
         WHERE dip.item_seq = v_row.item_seq AND dip.bl_seq = v_row.bl_seq AND dip.mfst_port_cd = v_row.port_cd
           AND dip.mfst_nbr = v_row.mfst_nbr AND dip.mfst_dt = v_row.mfst_dt AND dip.mfst_type = v_row.mfst_type
           AND ROWNUM = 1;
        refuse_if_children(v_cnt, c_msg_parent, 'Dcltn Insptn Poses');
        SELECT COUNT(*) INTO v_cnt FROM bl_item_entrs_sum_vw biesvw
         WHERE biesvw.item_seq = v_row.item_seq AND biesvw.bl_seq = v_row.bl_seq AND biesvw.port_cd = v_row.port_cd
           AND biesvw.mfst_nbr = v_row.mfst_nbr AND biesvw.mfst_dt = v_row.mfst_dt AND biesvw.mfst_type = v_row.mfst_type
           AND ROWNUM = 1;
        refuse_if_children(v_cnt, 'VSSL_BL_ITEMS', 'BL_ITEM_ENTRS_SUM_VW');
    END KEY_DELREC;

    PROCEDURE ON_DELETE (P_PAGE_PK IN VARCHAR2)
    IS
        v_row vssl_bl_items%ROWTYPE := item_row(P_PAGE_PK);
    BEGIN
        -- SUGGESTION (D2): ON-DELETE replaces the DELETE and only sets the three items to NULL, so Forms posts nothing;
        -- the evident intent ("delete the variance of the item") is implemented: the columns are cleared, the BL item
        -- stays. Business confirmation pending.
        UPDATE vssl_bl_items vbi
           SET vbi.variance_sta_cd = NULL, vbi.variance_qty = NULL, vbi.variance_wt = NULL
         WHERE vbi.ROWID = CHARTOROWID(ON_DELETE.P_PAGE_PK)
           AND vbi.item_seq = v_row.item_seq;
    END ON_DELETE;

    -- =========================================================================
    -- VERSION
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
    -- -- APEX-DA: VSSL_BL_ITEMS.ITEM_SEQ.WHEN-VALIDATE-ITEM -> DA "ITEM_SEQ WHEN-VALIDATE-ITEM": FOS
    --    ITEM_SEQ_WHEN_VALIDATE_ITEM, then Submit EXECUTE_QUERY (P2410_ITEM_EXISTS = Y). ITEM_SEQ.KEY-LISTVAL /
    --    BLI_LOV_BUT (LOV form LOV_VSSL_BL_ITEMS, returns only :GLOBAL.ITEM_SEQ) = Popup LOV P2410_ITEM_SEQ
    --    (SPSS2410_MANIFEST_BL_ITEMS, typing allowed); the chosen value runs the same DA. Page 0 SEARCH = page 241001.
    -- -- APEX-DA: VARIANCE_STA_CD.WHEN-NEW-ITEM-INSTANCE (:GLOBAL.ITEM_SEQ -> CLEAR_BLOCK + EXECUTE_QUERY) - the query
    --    already ran by the ITEM_SEQ DA submit.
    -- -- APEX-DA: VARIANCE_STA_CD.WHEN-VALIDATE-ITEM -> DA "VARIANCE_STA_CD WHEN-VALIDATE-ITEM" (FOS
    --    VARIANCE_STA_CD_VALIDATE_ITEM -> VARIANCE_QTY / VARIANCE_WT) + DA "VARIANCE_STA_CD LOCK" (lock QTY / WT for
    --    1 / 3, unlock otherwise; also on page load).
    -- -- APEX-DA: VARIANCE_QTY / VARIANCE_WT WHEN-VALIDATE-ITEM -> DAs with FORMS_APX.CHECK_ERROR(<ITEM>_VALIDATION).
    -- -- APEX-DA: WHEN-NEW-RECORD-INSTANCE SET_ITEM_PROPERTY VARIANCE_QTY / WT INSERT / UPDATE_ALLOWED false -> Read Only
    --    condition (no record open) of the variance items.
    -- -- APEX-DA: MFST_DT.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE of a display-only item) - not needed.
END SPSS2410;
/
SHOW ERRORS
