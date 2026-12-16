-- =============================================================================
-- Package body: SPSS5101   (matches spss5101_spec.sql - f345 standard)
-- Source form : SPSS5101.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-12-16
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK (the page commits),
--        parameters named after their binds without I_ / IO_ / O_; page items P<page>_X -> P_X;
--        inside SQL every parameter is qualified with its member name; identifiers <= 30 bytes; no BOOLEAN in SQL.
-- Layout: CONSTANTS -> PRIVATE HELPERS -> f345 HELPERS -> BLOCK DECLARATIONS -> BLOCK SEA_DLVY_ORDERS -> COMMIT
--         -> VERSION -> UI LOGIC (comments only).
-- Status: NOT COMPILED.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS5101
AS
    -- Forms texts (verbatim)
    c_msg_status        CONSTANT VARCHAR2(200) := 'حالة البيان لا تسمح بالفصل';
    c_msg_released      CONSTANT VARCHAR2(200) := 'تم فسح البيان أو جزء منه';
    c_msg_no_order      CONSTANT VARCHAR2(200) := 'لا يوجد إذن تسليم على البيان';
    c_msg_gate          CONSTANT VARCHAR2(200) := 'لا يمكن إكمال عملية مسح إذن التسليم';
    c_msg_deleted       CONSTANT VARCHAR2(200) := 'تم حذف إذن التسليم بنجاح';
    c_msg_detached      CONSTANT VARCHAR2(200) := 'تم فصل االشحنات عن البيان';
    -- APEX-only texts (Forms: Required item / FRM-40301 / no current record) - review at UAT
    c_msg_key_required  CONSTANT VARCHAR2(200) := 'يجب إدخال رقم البيان وتاريخه';
    c_msg_choose_order  CONSTANT VARCHAR2(200) := 'اختر إذن التسليم أولاً من قائمة أذونات التسليم';

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================

    -- a new line in an information text
    PROCEDURE add_message (p_message IN OUT VARCHAR2, p_text IN VARCHAR2)
    IS
    BEGIN
        IF p_text IS NOT NULL THEN
            p_message := SUBSTR(CASE WHEN p_message IS NOT NULL THEN p_message || '<br>' END
                                || APEX_ESCAPE.HTML(p_text), 1, 4000);
        END IF;
    END add_message;

    -- the declaration shown (P0_PAGE_PK = ROWID of DECLARATIONS); NULL row when none
    FUNCTION dcltn_row (p_page_pk IN VARCHAR2) RETURN declarations%ROWTYPE
    IS
        v_row declarations%ROWTYPE;
    BEGIN
        IF p_page_pk IS NOT NULL THEN
            SELECT d.* INTO v_row FROM declarations d WHERE d.ROWID = CHARTOROWID(FORMS_APX.ROWID_FROM_URL(p_page_pk));
        END IF;
        RETURN v_row;
    EXCEPTION
        WHEN NO_DATA_FOUND OR VALUE_ERROR OR SYS_INVALID_ROWID THEN
            RETURN v_row;
    END dcltn_row;

    -- the current delivery order (P5101_ORDER_PK = ROWID of SEA_DLVY_ORDERS); NULL row when none
    FUNCTION order_row (p_order_pk IN VARCHAR2) RETURN sea_dlvy_orders%ROWTYPE
    IS
        v_row sea_dlvy_orders%ROWTYPE;
    BEGIN
        IF p_order_pk IS NOT NULL THEN
            SELECT sdo.* INTO v_row FROM sea_dlvy_orders sdo
             WHERE sdo.ROWID = CHARTOROWID(FORMS_APX.ROWID_FROM_URL(p_order_pk));
        END IF;
        RETURN v_row;
    EXCEPTION
        WHEN NO_DATA_FOUND OR VALUE_ERROR OR SYS_INVALID_ROWID THEN
            RETURN v_row;
    END order_row;

    -- the current order of the declaration shown, or the message of a missing one
    FUNCTION open_order (p_page_pk IN VARCHAR2, p_order_pk IN VARCHAR2) RETURN sea_dlvy_orders%ROWTYPE
    IS
        v_d   declarations%ROWTYPE    := dcltn_row(p_page_pk);
        v_sdo sea_dlvy_orders%ROWTYPE := order_row(p_order_pk);
    BEGIN
        IF v_d.dcltn_isn IS NULL OR v_sdo.do_nbr IS NULL OR NVL(v_sdo.dcltn_isn, -1) <> v_d.dcltn_isn THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_choose_order);
        END IF;
        RETURN v_sdo;
    END open_order;

    -- =========================================================================
    -- f345 HELPERS
    -- =========================================================================
    PROCEDURE P0_PAGE_PK_CHECK (P_PAGE_PK IN OUT VARCHAR2)
    IS
    BEGIN
        IF dcltn_row(P0_PAGE_PK_CHECK.P_PAGE_PK).dcltn_isn IS NULL THEN
            P_PAGE_PK := NULL;
        ELSE
            P_PAGE_PK := FORMS_APX.ROWID_FROM_URL(P0_PAGE_PK_CHECK.P_PAGE_PK);   -- the ROWID of the Form region fetch
        END IF;
    END P0_PAGE_PK_CHECK;

    PROCEDURE ORDER_PK_CHECK (P_PAGE_PK   IN     VARCHAR2,
                              P_ORDER_PK  IN OUT VARCHAR2)
    IS
        v_d   declarations%ROWTYPE    := dcltn_row(P_PAGE_PK);
        v_sdo sea_dlvy_orders%ROWTYPE := order_row(P_ORDER_PK);
    BEGIN
        IF v_d.dcltn_isn IS NULL OR v_sdo.do_nbr IS NULL OR NVL(v_sdo.dcltn_isn, -1) <> v_d.dcltn_isn THEN
            P_ORDER_PK := NULL;
        ELSE
            P_ORDER_PK := FORMS_APX.ROWID_FROM_URL(ORDER_PK_CHECK.P_ORDER_PK);    -- the ROWID read by the grid SQL
        END IF;
    END ORDER_PK_CHECK;

    -- =========================================================================
    -- BLOCK DECLARATIONS
    -- =========================================================================
    FUNCTION DCLTN_DT_VALIDATION (P_DCLTN_DT IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        RETURN FORMS_APX.HIJRI_DATE_ERROR(P_DCLTN_DT);
    END DCLTN_DT_VALIDATION;

    FUNCTION DCLTN_NBR_VALIDATION (P_DCLTN_NBR IN VARCHAR2,
                                   P_DCLTN_DT  IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_dt        DATE;
        v_dcltn_isn declarations.dcltn_isn%TYPE;
        v_count     NUMBER;
    BEGIN
        IF TRIM(P_DCLTN_NBR) IS NULL OR P_DCLTN_DT IS NULL THEN
            RETURN NULL;                              -- Forms: DO_KEY('LIST_VALUES') when the date is missing
        END IF;
        IF FORMS_APX.HIJRI_DATE_ERROR(P_DCLTN_DT) IS NOT NULL THEN
            RETURN FORMS_APX.HIJRI_DATE_ERROR(P_DCLTN_DT);
        END IF;
        v_dt := FORMS_APX.HIJRI_TEXT_TO_DATE(P_DCLTN_DT);
        BEGIN
            SELECT d.dcltn_isn INTO v_dcltn_isn FROM declarations d
             WHERE TO_CHAR(d.dcltn_nbr) = TRIM(DCLTN_NBR_VALIDATION.P_DCLTN_NBR) AND d.dcltn_dt = v_dt
               AND d.dcltn_sta_cd = 5 AND d.dcltn_type_cd = 1;
        EXCEPTION
            WHEN OTHERS THEN                          -- Forms WHEN OTHERS: none or several declarations
                RETURN c_msg_status;
        END;
        SELECT COUNT(*) INTO v_count FROM dcltn_gate_trans g WHERE g.dcltn_isn = v_dcltn_isn;
        IF v_count > 0 THEN
            RETURN c_msg_released;
        END IF;
        RETURN NULL;
    END DCLTN_NBR_VALIDATION;

    PROCEDURE DCLTN_EXECUTE_QUERY (P_DCLTN_NBR IN     VARCHAR2,
                                   P_DCLTN_DT  IN     VARCHAR2,
                                   P_PAGE_PK      OUT VARCHAR2,
                                   P_ORDER_PK     OUT VARCHAR2)
    IS
        v_dt DATE;
    BEGIN
        P_PAGE_PK := NULL;
        P_ORDER_PK := NULL;                           -- another declaration: no order chosen yet
        IF TRIM(P_DCLTN_NBR) IS NULL OR P_DCLTN_DT IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_key_required);
        END IF;
        FORMS_APX.CHECK_ERROR(DCLTN_DT_VALIDATION(P_DCLTN_DT));
        FORMS_APX.CHECK_ERROR(DCLTN_NBR_VALIDATION(P_DCLTN_NBR, P_DCLTN_DT));
        v_dt := FORMS_APX.HIJRI_TEXT_TO_DATE(P_DCLTN_DT);
        -- WHEN-TIMER-EXPIRED: the declaration of status 5 / type 1 (one row, checked by DCLTN_NBR_VALIDATION)
        SELECT TRANSLATE(ROWIDTOCHAR(d.ROWID), '+/', '-_') INTO DCLTN_EXECUTE_QUERY.P_PAGE_PK FROM declarations d
         WHERE TO_CHAR(d.dcltn_nbr) = TRIM(DCLTN_EXECUTE_QUERY.P_DCLTN_NBR) AND d.dcltn_dt = v_dt
           AND d.dcltn_sta_cd = 5 AND d.dcltn_type_cd = 1;
    END DCLTN_EXECUTE_QUERY;

    PROCEDURE DECLARATIONS_POST_QUERY (P_PAGE_PK   IN     VARCHAR2,
                                       P_DCLTN_NBR    OUT VARCHAR2,
                                       P_DCLTN_DT     OUT VARCHAR2)
    IS
        v_d declarations%ROWTYPE := dcltn_row(P_PAGE_PK);
    BEGIN
        P_DCLTN_NBR := TO_CHAR(v_d.dcltn_nbr);
        P_DCLTN_DT := FORMS_APX.HIJRI_TEXT(v_d.dcltn_dt);
    END DECLARATIONS_POST_QUERY;

    -- =========================================================================
    -- BLOCK SEA_DLVY_ORDERS
    -- =========================================================================
    PROCEDURE DELETE_DELIVERY_ORDER (P_PAGE_PK   IN     VARCHAR2,
                                     P_ORDER_PK  IN OUT VARCHAR2,
                                     P_MESSAGE      OUT VARCHAR2)
    IS
        v_sdo      sea_dlvy_orders%ROWTYPE := open_order(P_PAGE_PK, P_ORDER_PK);
        v_cnt_gate NUMBER;
    BEGIN
        IF v_sdo.dcltn_isn IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_order);
        END IF;
        SELECT COUNT(*) INTO v_cnt_gate FROM dcltn_gate_trans g
         WHERE g.dcltn_isn = v_sdo.dcltn_isn AND g.port_cd = v_sdo.port_cd AND g.sea_shpg_agnt_nbr = v_sdo.shpg_agnt_nbr
           AND g.sea_dlvy_nbr = v_sdo.do_nbr AND g.sea_dlvy_dt = v_sdo.do_iss_dt;
        IF v_cnt_gate > 0 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_gate);
        END IF;
        -- Forms works on the current SEA_DLVY_ITEMS record only; here every item of the order (spec D4)
        FOR i IN (SELECT sdi.port_cd, sdi.mfst_type, sdi.mfst_nbr, sdi.mfst_dt, sdi.bl_seq, sdi.item_seq
                    FROM sea_dlvy_items sdi
                   WHERE sdi.port_cd = v_sdo.port_cd AND sdi.shpg_agnt_nbr = v_sdo.shpg_agnt_nbr
                     AND sdi.do_nbr = v_sdo.do_nbr AND sdi.do_iss_dt = v_sdo.do_iss_dt) LOOP
            UPDATE vssl_bl_items vbi SET vbi.item_sta_cd = 1
             WHERE vbi.port_cd = i.port_cd AND vbi.mfst_type = i.mfst_type AND vbi.mfst_nbr = i.mfst_nbr
               AND vbi.mfst_dt = i.mfst_dt AND vbi.bl_seq = i.bl_seq AND vbi.item_seq = i.item_seq;
            UPDATE vssl_bls vb SET vb.bl_sta_cd = 1
             WHERE vb.port_cd = i.port_cd AND vb.mfst_type = i.mfst_type AND vb.mfst_nbr = i.mfst_nbr
               AND vb.mfst_dt = i.mfst_dt AND vb.bl_seq = i.bl_seq;
            DELETE FROM dec_sea_crgo_dtl_lnk l
             WHERE l.port_cd = i.port_cd AND l.mfst_type = i.mfst_type AND l.mfst_nbr = i.mfst_nbr
               AND l.mfst_dt = i.mfst_dt AND l.bl_seq = i.bl_seq AND l.bl_item_seq = i.item_seq;
        END LOOP;
        IF v_sdo.edi_account_id = 'BRKR' THEN
            UPDATE delay_sea_dlvy_items dsi SET dsi.brkr_do_nbr = NULL, dsi.brkr_do_iss_dt = NULL
             WHERE dsi.brkr_do_nbr = v_sdo.do_nbr AND dsi.brkr_do_iss_dt = v_sdo.do_iss_dt
               AND dsi.port_cd = v_sdo.port_cd AND dsi.shpg_agnt_nbr = v_sdo.shpg_agnt_nbr;
        END IF;
        UPDATE dcltn_dlvy_strgs ds SET ds.sea_dlvy_nbr = NULL, ds.sea_dlvy_dt = NULL
         WHERE ds.sea_dlvy_nbr = v_sdo.do_nbr AND ds.sea_dlvy_dt = v_sdo.do_iss_dt
           AND ds.sea_shpg_agnt_nbr = v_sdo.shpg_agnt_nbr AND ds.port_cd = v_sdo.port_cd;
        DELETE FROM sea_dlvy_items sdi
         WHERE sdi.port_cd = v_sdo.port_cd AND sdi.shpg_agnt_nbr = v_sdo.shpg_agnt_nbr
           AND sdi.do_nbr = v_sdo.do_nbr AND sdi.do_iss_dt = v_sdo.do_iss_dt;
        DELETE FROM sea_dlvy_orders sdo
         WHERE sdo.do_nbr = v_sdo.do_nbr AND sdo.do_iss_dt = v_sdo.do_iss_dt AND sdo.port_cd = v_sdo.port_cd
           AND sdo.shpg_agnt_nbr = v_sdo.shpg_agnt_nbr;
        IF SQL%ROWCOUNT >= 1 THEN
            P_MESSAGE := c_msg_deleted;
        END IF;
        P_ORDER_PK := NULL;                           -- Forms DO_KEY('CLEAR_BLOCK')
    END DELETE_DELIVERY_ORDER;

    -- =========================================================================
    -- COMMIT (TOOLBAR.SAVE labelled 'فصل')
    -- =========================================================================
    PROCEDURE DETACH_DECLARATION (P_PAGE_PK   IN     VARCHAR2,
                                  P_ORDER_PK  IN OUT VARCHAR2,
                                  P_MESSAGE      OUT VARCHAR2)
    IS
        v_d             declarations%ROWTYPE    := dcltn_row(P_PAGE_PK);
        v_sdo           sea_dlvy_orders%ROWTYPE := open_order(P_PAGE_PK, P_ORDER_PK);
        v_dlvry_port_cd vssl_bls.dlvry_port_cd%TYPE;
        v_type_port     sc_port_setting.var_value%TYPE;
        v_txt_msg       VARCHAR2(9000);
        v_ret           NUMBER;
        v_status        NUMBER;
    BEGIN
        -- the declaration may have changed since it was shown (Forms: checked once, WHEN-VALIDATE-ITEM)
        FORMS_APX.CHECK_ERROR(DCLTN_NBR_VALIDATION(TO_CHAR(v_d.dcltn_nbr), FORMS_APX.HIJRI_TEXT(v_d.dcltn_dt)));
        SELECT s.var_value INTO v_type_port FROM sc_port_setting s WHERE s.var_name = 'PORT_TYPE';
        v_status := CASE TRIM(v_type_port) WHEN '1' THEN 1 WHEN '2' THEN 21 END;
        -- PRE-INSERT / UPDATE_BTN: the BLs of the delivery items (Forms: the current item record only - spec D3)
        FOR i IN (SELECT DISTINCT sdi.port_cd, sdi.mfst_type, sdi.mfst_nbr, sdi.mfst_dt, sdi.bl_seq
                    FROM sea_dlvy_items sdi
                   WHERE sdi.port_cd = v_sdo.port_cd AND sdi.shpg_agnt_nbr = v_sdo.shpg_agnt_nbr
                     AND sdi.do_nbr = v_sdo.do_nbr AND sdi.do_iss_dt = v_sdo.do_iss_dt
                     AND sdi.mfst_nbr IS NOT NULL AND sdi.mfst_dt IS NOT NULL) LOOP
            SELECT vb.dlvry_port_cd INTO v_dlvry_port_cd FROM vssl_bls vb
             WHERE vb.mfst_nbr = i.mfst_nbr AND vb.mfst_dt = i.mfst_dt AND vb.mfst_type = i.mfst_type
               AND vb.bl_seq = i.bl_seq;
            v_txt_msg := NULL;
            v_ret := lib_usr.do_sea.deattach_vssl_bls_do(v_dlvry_port_cd, i.mfst_type, i.mfst_nbr, i.mfst_dt, i.bl_seq,
                                                         i.port_cd, v_d.dcltn_isn, v_txt_msg);
            IF v_status IS NOT NULL THEN
                UPDATE customs.vssl_bls vb SET vb.bl_sta_cd = v_status
                 WHERE vb.port_cd = i.port_cd AND vb.mfst_nbr = i.mfst_nbr AND vb.mfst_dt = i.mfst_dt
                   AND vb.mfst_type = i.mfst_type AND vb.bl_seq = i.bl_seq;
                UPDATE customs.vssl_bl_items vbi SET vbi.item_sta_cd = v_status
                 WHERE vbi.port_cd = i.port_cd AND vbi.mfst_nbr = i.mfst_nbr AND vbi.mfst_dt = i.mfst_dt
                   AND vbi.mfst_type = i.mfst_type AND vbi.bl_seq = i.bl_seq;
            END IF;
            DELETE FROM dec_sea_crgo_dtl_lnk l
             WHERE l.port_cd = i.port_cd AND l.mfst_nbr = i.mfst_nbr AND l.mfst_dt = i.mfst_dt
               AND l.mfst_type = i.mfst_type AND l.bl_seq = i.bl_seq;
            add_message(P_MESSAGE, v_txt_msg);         -- Forms: STR.DISPALERT(v_txt_msg, 'ERROR') without a failure
        END LOOP;
        -- ON-COMMIT: the order keeps the declaration as LAST_DCLTN_ISN
        UPDATE sea_dlvy_orders sdo SET sdo.last_dcltn_isn = sdo.dcltn_isn, sdo.dcltn_isn = NULL
         WHERE sdo.do_nbr = v_sdo.do_nbr AND sdo.do_iss_dt = v_sdo.do_iss_dt AND sdo.port_cd = v_sdo.port_cd
           AND sdo.shpg_agnt_nbr = v_sdo.shpg_agnt_nbr;
        add_message(P_MESSAGE, c_msg_detached);
        P_ORDER_PK := NULL;                           -- Forms clear_block SEA_DLVY_ORDERS / SEA_DLVY_ITEMS
    END DETACH_DECLARATION;

    -- =========================================================================
    -- PACKAGE VERSION   (SELECT SPSS5101.PKG_VERSION FROM dual;)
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
    -- -- APEX-DA: STR.DISPALERT(..., 'CONFIRM') of DELETE_DO_NBR / PRE-INSERT / ON-COMMIT -> apex.message.confirm.
    -- -- APEX-DA: DCLTN_BUT / KEY-LISTVAL -> PU LOV_DCLTN (LOV form LOV_DCLTN) = Popup LOV on P5101_DCLTN_NBR,
    --    DCLTN_DT = Additional Output.
    -- -- APEX-DA: set_item_property('TOOLBAR.SAVE', LABEL, 'فصل') / ENABLED -> button DETACH shown with a current order.
END SPSS5101;
/
SHOW ERRORS
