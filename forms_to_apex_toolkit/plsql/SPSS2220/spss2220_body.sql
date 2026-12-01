-- =============================================================================
-- Package body: SPSS2220   (matches spss2220_spec.sql - f345 standard)
-- Source form : SPSS2220.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 002 (default port P_CURR_PORT_CD)
-- Author      : Claude Code     Created: 2026-12-01
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK, no DML (query-only form),
--        parameters named after their binds without I_ / IO_ / O_; page items P<page>_X -> P_X;
--        inside SQL every parameter is qualified with its member name; identifiers <= 30 bytes; no BOOLEAN in SQL.
-- Layout: PRIVATE HELPERS -> f345 HELPERS -> BLOCK TRNF_LTRS -> FUNCTIONS -> VERSION
--         -> UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only).
-- Status: NOT COMPILED.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS2220
AS
    c_page_bl_cntnrs   CONSTANT NUMBER := 9007;   -- LOV_BL_CNTNRS (SPSS2120 export)
    c_page_bl_items    CONSTANT NUMBER := 9009;   -- LOV_VSSL_BL_ITEMS (SPSS2130 export)
    c_page_bl_dlvry    CONSTANT NUMBER := 9010;   -- LOV_BL_DLVRY (SPSS2130 export)

    -- Forms texts (verbatim)
    c_msg_port_invalid  CONSTANT VARCHAR2(200) := 'رمز جمرك الاصدار غير صحيح';
    -- APEX-only texts (Forms: FRM messages or a disabled function) - review at UAT
    c_msg_no_voyage     CONSTANT VARCHAR2(200) := 'لا توجد رحلة مفتوحة، اختر الرحلة أولاً';
    c_msg_choose_item   CONSTANT VARCHAR2(200) := 'اختر صنف البوليصة من قائمة الأصناف أولاً';
    c_msg_no_container  CONSTANT VARCHAR2(200) := 'لا توجد حاويات لهذه البوليصة';
    c_msg_no_update     CONSTANT VARCHAR2(200) := 'لا توجد تعديلات للحفظ - هذه الشاشة للاستعلام فقط';   -- FRM-40401
    c_msg_no_delete     CONSTANT VARCHAR2(200) := 'لا يمكن حذف هذا السجل';                              -- FRM-41049
    c_msg_unknown_fun   CONSTANT VARCHAR2(200) := 'خطأ داخلي في أكواد الوظائف - إتصل بالمساندة الفنية';  -- EXECUTE_FUNCTION

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================
    -- CGFK$QRY_TRNF_LTRS_TV_SDP_FK / CGFK$CHK_TRNF_LTRS_TV_SDP_FK (NULL when not found)
    FUNCTION port_name (p_port_cd IN NUMBER) RETURN VARCHAR2
    IS
        v_name sd_ports.port_name%TYPE;
    BEGIN
        SELECT sdp.port_name INTO v_name FROM sd_ports sdp WHERE sdp.port_cd = p_port_cd;
        RETURN v_name;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN NULL;
    END port_name;

    -- APEX_PAGE.GET_URL of a list dialog with the page items P<page>_<name> that exist on that page (as SPSS2130)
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
        RETURN APEX_PAGE.GET_URL(p_application => p_app_id, p_page => p_page, p_clear_cache => TO_CHAR(p_page),
                                 p_items => v_items, p_values => v_values, p_triggering_element => 'apex.jQuery(document)');
    END page_url;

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
        P_PAGE_PK := FORMS_APX.ROWID_FROM_URL(P_PAGE_PK);   -- URL-safe ROWID of page 222001 -> ROWID
        SELECT COUNT(*) INTO v_cnt FROM shpmts_trnfr_letrs stl
         WHERE stl.ROWID = CHARTOROWID(P0_PAGE_PK_CHECK.P_PAGE_PK);
        IF v_cnt = 0 THEN
            P_PAGE_PK := NULL;
        END IF;
    EXCEPTION
        WHEN OTHERS THEN   -- not a ROWID (ORA-01410)
            P_PAGE_PK := NULL;
    END P0_PAGE_PK_CHECK;

    -- =========================================================================
    -- BLOCK TRNF_LTRS  (voyage header, query only)
    -- =========================================================================
    PROCEDURE WHEN_CREATE_RECORD (P_CURR_PORT_CD       IN     NUMBER,
                                  P_L_STL_SRCE_PORT_CD    OUT NUMBER,
                                  P_PORT_NAME             OUT VARCHAR2)
    IS
    BEGIN
        -- item L_STL_SRCE_PORT_CD InitializeValue = 30 in Forms; the user's port in APEX (user decision 2026-12-01)
        P_L_STL_SRCE_PORT_CD := P_CURR_PORT_CD;
        P_PORT_NAME := port_name(P_CURR_PORT_CD);
    END WHEN_CREATE_RECORD;

    FUNCTION L_STL_SRCE_PORT_CD_VALIDATION (P_L_STL_SRCE_PORT_CD IN NUMBER)
       RETURN VARCHAR2
    IS
        v_count NUMBER;
    BEGIN
        IF P_L_STL_SRCE_PORT_CD IS NULL THEN                    -- Required: checked by the validation REQUIRED
            RETURN NULL;
        END IF;
        SELECT COUNT(sdp.port_cd) INTO v_count FROM sd_ports sdp
         WHERE sdp.port_cd = L_STL_SRCE_PORT_CD_VALIDATION.P_L_STL_SRCE_PORT_CD AND sdp.port_status = 1;
        IF v_count = 0 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 200);           -- STR.DISPARBMSG(18, 200, 'ERROR') + FTF
        END IF;
        IF port_name(P_L_STL_SRCE_PORT_CD) IS NULL THEN         -- CGFK$CHK_TRNF_LTRS_TV_SDP_FK
            RETURN c_msg_port_invalid;
        END IF;
        RETURN NULL;
    END L_STL_SRCE_PORT_CD_VALIDATION;

    PROCEDURE SRCE_PORT_CD_VALIDATE_ITEM (P_L_STL_SRCE_PORT_CD IN     NUMBER,
                                          P_PORT_NAME             OUT VARCHAR2)
    IS
    BEGIN
        FORMS_APX.CHECK_ERROR(L_STL_SRCE_PORT_CD_VALIDATION(P_L_STL_SRCE_PORT_CD));
        P_PORT_NAME := port_name(P_L_STL_SRCE_PORT_CD);
    END SRCE_PORT_CD_VALIDATE_ITEM;

    PROCEDURE L_STL_VYG_NBR_KEY_NEXT_ITEM (P_L_STL_SRCE_PORT_CD IN     NUMBER,
                                           P_L_STL_VYG_NBR      IN     NUMBER,
                                           P_VYG_EXISTS            OUT VARCHAR2)
    IS
        v_count NUMBER;
    BEGIN
        P_VYG_EXISTS := 'N';
        IF P_L_STL_VYG_NBR IS NULL THEN                         -- Forms: RAISE FORM_TRIGGER_FAILURE (cursor stays)
            RETURN;
        END IF;
        SELECT COUNT(stl.vyg_nbr) INTO v_count FROM shpmts_trnfr_letrs stl
         WHERE stl.srce_port_cd = L_STL_VYG_NBR_KEY_NEXT_ITEM.P_L_STL_SRCE_PORT_CD
           AND stl.vyg_nbr = L_STL_VYG_NBR_KEY_NEXT_ITEM.P_L_STL_VYG_NBR;
        IF v_count = 0 THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 550);            -- لا توجد رحلة بهذا الرقم
        ELSIF v_count = 1 THEN
            P_VYG_EXISTS := 'Y';                                -- EXECUTE_QUERY
        ELSE
            P_VYG_EXISTS := 'M';                                -- CALL_VYG_LOV -> search page 222001
        END IF;
    END L_STL_VYG_NBR_KEY_NEXT_ITEM;

    FUNCTION PRE_QUERY (P_L_STL_SRCE_PORT_CD IN NUMBER,
                        P_L_STL_VYG_NBR      IN NUMBER)
       RETURN VARCHAR2
    IS
        v_rowid VARCHAR2(30);
    BEGIN
        -- KEY-NEXT-ITEM (VYG_COUNT = 1): :GLOBAL.PORT_CD / VYG_NBR -> PRE-QUERY copies them into the query criteria
        -- (:GLOBAL.VYG_DT stays NULL on this path); the voyage is the only one of the port with that number.
        SELECT ROWIDTOCHAR(stl.ROWID) INTO v_rowid FROM shpmts_trnfr_letrs stl
         WHERE stl.srce_port_cd = PRE_QUERY.P_L_STL_SRCE_PORT_CD AND stl.vyg_nbr = PRE_QUERY.P_L_STL_VYG_NBR;
        RETURN v_rowid;
    EXCEPTION
        WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 550);            -- Forms: 18-550 / FRM-40301 (query caused no records)
            RETURN NULL;
    END PRE_QUERY;

    PROCEDURE POST_QUERY (P_L_STL_SRCE_PORT_CD IN     NUMBER,
                          P_PORT_NAME             OUT VARCHAR2)
    IS
    BEGIN
        -- CGFK$QRY_TRNF_LTRS_TV_SDP_FK (NO_DATA_FOUND -> Des$Form_errors.PUSH message, no failure)
        P_PORT_NAME := NVL(port_name(P_L_STL_SRCE_PORT_CD), c_msg_port_invalid);
    END POST_QUERY;

    PROCEDURE PRE_UPDATE
    IS
    BEGIN
        FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_update);       -- Update Allowed = false on every block
    END PRE_UPDATE;

    PROCEDURE PRE_DELETE
    IS
    BEGIN
        FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_delete);       -- Delete Allowed = false on every block
    END PRE_DELETE;

    -- =========================================================================
    -- FUNCTIONS (side menu)
    -- =========================================================================
    FUNCTION ADJ_FUNS (P_PAGE_PK IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        -- TRNFR_TO_LEFT is never disabled by ADJ_FUNS; the three list functions need a BL item (a queried voyage)
        IF P_PAGE_PK IS NULL THEN
            RETURN 'TRNFR_TO_LEFT';
        END IF;
        RETURN 'CD5_BL_CNTNRS,CD10_BL_ITEMS,CD20_BL_DLVRY,TRNFR_TO_LEFT';
    END ADJ_FUNS;

    PROCEDURE CALL_FUNCTION (FUNCTION_CODE        IN     VARCHAR2,
                             P_PAGE_PK            IN     VARCHAR2,
                             P_TRNFR_ITEMS_ROW_ID IN     VARCHAR2,
                             APP_ID               IN     NUMBER,
                             P_CALL_URL              OUT VARCHAR2,
                             P_CALL_TARGET           OUT VARCHAR2)
    IS
        v_code  VARCHAR2(50) := UPPER(TRIM(FUNCTION_CODE));
        v_item  shpmts_trnfr_items%ROWTYPE;
        v_count NUMBER;
        v_page  NUMBER;
        v_port  VARCHAR2(30) := 'P_PORT_CD';
    BEGIN
        P_CALL_TARGET := 'NONE';
        IF v_code = 'TRNFR_TO_LEFT' THEN
            -- EXEC_FUNS: COMMIT_FORM (nothing can change in this form) -> page submit, request SAVE (PRE-UPDATE)
            P_CALL_TARGET := 'SUBMIT';
            RETURN;
        END IF;
        v_page := CASE v_code WHEN 'CD5_BL_CNTNRS' THEN c_page_bl_cntnrs WHEN 'CD10_BL_ITEMS' THEN c_page_bl_items
                              WHEN 'CD20_BL_DLVRY' THEN c_page_bl_dlvry END;
        IF v_page IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_unknown_fun);  -- TMPLT EXECUTE_FUNCTION: code not found
        END IF;
        IF P_PAGE_PK IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_voyage);
        END IF;
        -- the current TRNFR_ITEMS record = the row selected in the grid TRNFR_ITEMS, an item of the open voyage
        BEGIN
            SELECT sti.* INTO v_item FROM shpmts_trnfr_items sti, shpmts_trnfr_mfsts stm, shpmts_trnfr_letrs stl
             WHERE sti.ROWID = CHARTOROWID(CALL_FUNCTION.P_TRNFR_ITEMS_ROW_ID)
               AND stl.ROWID = CHARTOROWID(FORMS_APX.ROWID_FROM_URL(CALL_FUNCTION.P_PAGE_PK))
               AND stm.srce_port_cd = sti.srce_port_cd AND stm.vyg_mfst_nbr = sti.vyg_mfst_nbr
               AND stm.vyg_mfst_dt = sti.vyg_mfst_dt
               AND stm.srce_port_cd = stl.srce_port_cd AND stm.vyg_dt = stl.vyg_dt AND stm.vyg_nbr = stl.vyg_nbr;
        EXCEPTION
            WHEN NO_DATA_FOUND OR VALUE_ERROR OR SYS_INVALID_ROWID THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_choose_item);
        END;
        -- ADJ_FUNS: the functions are disabled while :TRNFR_ITEMS.BL_SEQ is null
        IF v_item.bl_seq IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_choose_item);
        END IF;
        IF v_page = c_page_bl_cntnrs THEN
            -- ADJ_FUNS: CD5_BL_CNTNRS only when an item of the BL is in a container
            SELECT COUNT(1) INTO v_count FROM dual
             WHERE EXISTS (SELECT 1 FROM vssl_bl_items vbi
                            WHERE vbi.port_cd = v_item.srce_port_cd AND vbi.mfst_type = v_item.mfst_type
                              AND vbi.mfst_nbr = v_item.vssl_mfst_nbr AND vbi.mfst_dt = v_item.vssl_mfst_dt
                              AND vbi.bl_seq = v_item.bl_seq AND vbi.cntnr_seq IS NOT NULL);
            IF v_count = 0 THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_container);
            END IF;
        ELSIF v_page = c_page_bl_dlvry THEN
            v_port := 'P_MFST_PORT_CD';                         -- CALL_BL_DLVRY_LOV: Add_Parameter('P_MFST_PORT_CD', ...)
        END IF;
        -- CALL_BL_CNTNRS_LOV / CALL_BL_ITEMS_LOV / CALL_BL_DLVRY_LOV: :TRNFR_ITEMS.SRCE_PORT_CD / MFST_TYPE /
        -- VSSL_MFST_NBR / VSSL_MFST_DT / BL_SEQ
        P_CALL_URL := page_url(APP_ID, v_page,
                               apex_t_varchar2(v_port, 'P_MFST_TYPE', 'P_MFST_NBR', 'P_MFST_DT', 'P_BL_SEQ'),
                               apex_t_varchar2(TO_CHAR(v_item.srce_port_cd), TO_CHAR(v_item.mfst_type),
                                               TO_CHAR(v_item.vssl_mfst_nbr), FORMS_APX.HIJRI_TEXT(v_item.vssl_mfst_dt),
                                               TO_CHAR(v_item.bl_seq)));
        P_CALL_TARGET := 'DIALOG';
    END CALL_FUNCTION;

    -- =========================================================================
    -- PACKAGE VERSION   (SELECT SPSS2220.PKG_VERSION FROM dual;)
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
    -- -- APEX-DA: TRNF_LTRS.L_STL_VYG_NBR.KEY-NEXT-ITEM -> DA "L_STL_VYG_NBR KEY-NEXT-ITEM": FOS
    --    L_STL_VYG_NBR_KEY_NEXT_ITEM, then Submit EXECUTE_QUERY (P2220_VYG_EXISTS = Y) or the search dialog 222001 (M).
    -- -- APEX-DA: L_STL_VYG_NBR.KEY-LISTVAL / VYG_NBR_LOV button (CALL_VYG_LOV, LOV form LOV_SEA_TRNFR_VYGS) = page 0
    --    SEARCH (page 222001). L_STL_SRCE_PORT_CD.KEY-LISTVAL / L_STL_SRCE_PORT_CD2 button (CALL_PORT_LOV, PORTS_LOV
    --    P_STATUS 1) = the Popup LOV LOV_SD_PORTS of the item.
    -- -- APEX-DA: the current manifest / item = the row selected in the grid TRNFR_MFSTS / TRNFR_ITEMS (DAs
    --    "TRNFR_MFSTS SELECTION CHANGE" / "TRNFR_ITEMS SELECTION CHANGE": CGBS$ block synchronisation of the details).
    -- -- APEX-DA: the Hijri WHEN-VALIDATE-ITEM of VYG_DT / VYG_ARVL_DT / VYG_UNLD_DT / VYG_MFST_DT / VSSL_MFST_DT and the
    --    calendars (KEY-LISTVAL / KEY-F4 INTRFACE.DISP_CALENDAR) only act on an entrable item - none (all query only).
    -- -- APEX-DA: TRNFR_ITEMS.POST-QUERY DUPLICATE_TIMER / WHEN-TIMER-EXPIRED (NIB library) - not converted.
END SPSS2220;
/
SHOW ERRORS
