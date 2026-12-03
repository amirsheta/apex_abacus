-- =============================================================================
-- Package body: SPSS3130   (matches spss3130_spec.sql - f345 standard)
-- Source form : SPSS3130.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 002 (001 cloned from SPSS2130 002; 002 PRE_QUERY P_MFST_DT)
-- Author      : Claude Code     Created: 2026-12-01
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK (APEX commits the page),
--        parameters named after their binds without I_ / IO_ / O_; page items P<page>_X -> P_X;
--        inside SQL every parameter is qualified with its member name; identifiers <= 30 bytes; no BOOLEAN in SQL.
-- Layout: PRIVATE HELPERS -> f345 HELPERS -> FORM LEVEL -> BLOCK VSSL_MFSTS -> BLOCK VSSL_BLS -> FUNCTIONS -> VERSION
--         -> UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only).
-- Status: NOT COMPILED.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS3130
AS
    c_mfst_type        CONSTANT NUMBER := 2;      -- block WHERE VSSL_MFSTS.MFST_TYPE = 2 (export manifests)
    c_page_bl_cntnrs   CONSTANT NUMBER := 9007;   -- LOV_BL_CNTNRS (SPSS2120 export)
    c_page_bl_items    CONSTANT NUMBER := 9009;   -- LOV_VSSL_BL_ITEMS (SPSS2130 export)
    c_page_bl_dlvry    CONSTANT NUMBER := 9010;   -- LOV_BL_DLVRY (SPSS2130 export)

    -- Forms texts (verbatim)
    c_msg_port_invalid  CONSTANT VARCHAR2(200) := 'رمز الجمرك غير صحيح';
    c_msg_ship_invalid  CONSTANT VARCHAR2(200) := 'رمز باخرة غير موجود..تأكد من الرمز الصحيح';
    c_msg_agent_invalid CONSTANT VARCHAR2(200) := 'رمز وكيل الشحن غير صحيح ..استخدم القائمة للاستعلام';
    -- APEX-only texts (Forms: FRM messages or a disabled function) - review at UAT
    c_msg_no_manifest   CONSTANT VARCHAR2(200) := 'لا يوجد مانفيست مفتوح، اختر المانفيست أولاً';
    c_msg_choose_bl     CONSTANT VARCHAR2(200) := 'اختر البوليصة من قائمة البوالص أولاً';
    c_msg_no_delete     CONSTANT VARCHAR2(200) := 'لا يمكن حذف هذا السجل';
    c_msg_no_insert     CONSTANT VARCHAR2(200) := 'لا يمكن إضافة أو حذف بوالص في هذه الشاشة';
    c_msg_query_only    CONSTANT VARCHAR2(200) := 'الشاشة مفتوحة للاستعلام فقط';                       -- FRM-40200 / 41049
    c_msg_range         CONSTANT VARCHAR2(200) := 'عدد الحاويات يجب أن يكون بين -9999 و 9999';          -- FRM-40209
    c_msg_unknown_fun   CONSTANT VARCHAR2(200) := 'خطأ داخلي في أكواد الوظائف - إتصل بالمساندة الفنية';  -- EXECUTE_FUNCTION

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================
    -- the header row of the open manifest (P0_PAGE_PK = ROWID of VSSL_MFSTS, URL-safe or not)
    FUNCTION manifest (p_page_pk IN VARCHAR2) RETURN vssl_mfsts%ROWTYPE
    IS
        v_row   vssl_mfsts%ROWTYPE;
        v_rowid VARCHAR2(30) := FORMS_APX.ROWID_FROM_URL(p_page_pk);
    BEGIN
        SELECT * INTO v_row FROM vssl_mfsts vm WHERE vm.ROWID = CHARTOROWID(v_rowid) AND vm.mfst_type = c_mfst_type;
        RETURN v_row;
    EXCEPTION
        WHEN NO_DATA_FOUND OR VALUE_ERROR OR SYS_INVALID_ROWID THEN    -- ORA-01410 of CHARTOROWID
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_manifest);
            RETURN v_row;
    END manifest;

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

    -- APEX_PAGE.GET_URL of a list dialog with the page items P<page>_<name> that exist on that page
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
        v_row vssl_mfsts%ROWTYPE;
    BEGIN
        IF P_PAGE_PK IS NULL THEN
            RETURN;
        END IF;
        P_PAGE_PK := FORMS_APX.ROWID_FROM_URL(P_PAGE_PK);   -- URL-safe ROWID of page 313001 -> ROWID
        SELECT * INTO v_row FROM vssl_mfsts vm WHERE vm.ROWID = CHARTOROWID(P0_PAGE_PK_CHECK.P_PAGE_PK);
        -- block WHERE: MFST_TYPE = 2 (an import manifest of another page is never shown here)
        IF v_row.mfst_type <> c_mfst_type THEN
            P_PAGE_PK := NULL;
        END IF;
    EXCEPTION
        WHEN OTHERS THEN   -- not a ROWID (ORA-01410), no row
            P_PAGE_PK := NULL;
    END P0_PAGE_PK_CHECK;

    -- =========================================================================
    -- FORM LEVEL
    -- =========================================================================
    PROCEDURE PARAMETERS_ENTRY (P_MFST_PORT_CD IN OUT NUMBER,
                                P_MFST_NBR     IN OUT NUMBER,
                                P_MFST_DT      IN OUT VARCHAR2,
                                P_PAGE_PK      IN OUT VARCHAR2)
    IS
        v_dt   DATE;
        v_rows NUMBER;
    BEGIN
        -- Source: FORM.WHEN-NEW-FORM-INSTANCE: IF P_MFST_PORT_CD, P_MFST_TYPE, P_MFST_NBR and P_MFST_DT are all set
        -- THEN EXECUTE_QUERY (block WHERE = the parameters, MFST_TYPE = 2). The parameters are used once (application
        -- items); P_MFST_TYPE has the Forms default 2 and the block WHERE ignores it.
        IF P_MFST_PORT_CD IS NULL OR P_MFST_NBR IS NULL OR P_MFST_DT IS NULL THEN
            RETURN;
        END IF;
        v_dt := FORMS_APX.HIJRI_TEXT_TO_DATE(P_MFST_DT);
        SELECT COUNT(*), MIN(ROWIDTOCHAR(vm.ROWID)) INTO v_rows, PARAMETERS_ENTRY.P_PAGE_PK FROM vssl_mfsts vm
         WHERE vm.port_cd = PARAMETERS_ENTRY.P_MFST_PORT_CD AND vm.mfst_type = c_mfst_type
           AND vm.mfst_nbr = PARAMETERS_ENTRY.P_MFST_NBR AND vm.mfst_dt = v_dt;
        P_MFST_PORT_CD := NULL;
        P_MFST_NBR := NULL;
        P_MFST_DT := NULL;
        IF v_rows <> 1 THEN
            P_PAGE_PK := NULL;
        END IF;
    END PARAMETERS_ENTRY;

    FUNCTION IS_QUERY_ONLY (P_QUERY_ONLY IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        -- Source: FORM.PRE-FORM: IF :PARAMETER.P_QUERY_ONLY = 1 THEN SET_BLOCK_PROPERTY(<every block>, QUERY_ONLY)
        RETURN CASE WHEN TRIM(P_QUERY_ONLY) = '1' THEN 'Y' ELSE 'N' END;
    END IS_QUERY_ONLY;

    -- =========================================================================
    -- BLOCK VSSL_MFSTS  (header, query only)
    -- =========================================================================
    PROCEDURE WHEN_CREATE_RECORD (P_CURR_PORT_CD IN     NUMBER,
                                  P_PORT_CD         OUT NUMBER,
                                  P_PORT_NAME       OUT VARCHAR2,
                                  P_MFST_TYPE       OUT NUMBER)
    IS
    BEGIN
        -- Source: FORM.WHEN-NEW-FORM-INSTANCE :VSSL_MFSTS.MFST_TYPE := NVL(:PARAMETER.P_MFST_TYPE, 1) - parameter default 2;
        -- the block WHERE (MFST_TYPE = 2) and PRE-QUERY (MFST_TYPE := 2) only ever query type 2, so APEX uses 2 and not
        -- the application item P_MFST_TYPE of the menu (spec D1).
        P_MFST_TYPE := c_mfst_type;
        -- Source: VSSL_MFSTS.WHEN-NEW-RECORD-INSTANCE: PORT_CD := P_CURR_PORT_CD, PORT_NAME from SD_PORTS
        -- (NO_DATA_FOUND -> NULL).
        P_PORT_CD := P_CURR_PORT_CD;
        P_PORT_NAME := port_name(P_CURR_PORT_CD);
    END WHEN_CREATE_RECORD;

    FUNCTION PORT_CD_VALIDATION (P_PORT_CD IN NUMBER)
       RETURN VARCHAR2
    IS
        v_count NUMBER;
    BEGIN
        IF P_PORT_CD IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(l_sdp.port_cd) INTO v_count FROM sd_ports l_sdp
         WHERE l_sdp.port_cd = PORT_CD_VALIDATION.P_PORT_CD AND l_sdp.port_status = 1;
        IF v_count = 0 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 200);           -- STR.DISPARBMSG(18, 200, 'ERROR') + FTF
        END IF;
        IF port_name(P_PORT_CD) IS NULL THEN                    -- CGFK$CHK_VSSL_MFSTS_VM_SDP_FK
            RETURN c_msg_port_invalid;
        END IF;
        -- CGFK$CHK_VSSL_MFSTS_VM_SHP_FK and CGUV$CHK_VM_UK / CGUV$CHK_VM_ARVL_UK of this trigger check a NEW manifest
        -- (ship of the port, unique keys); the header is never inserted here (query only) - not converted.
        RETURN NULL;
    END PORT_CD_VALIDATION;

    PROCEDURE PORT_CD_WHEN_VALIDATE_ITEM (P_PORT_CD   IN     NUMBER,
                                          P_PORT_NAME    OUT VARCHAR2)
    IS
    BEGIN
        FORMS_APX.CHECK_ERROR(PORT_CD_VALIDATION(P_PORT_CD));
        P_PORT_NAME := port_name(P_PORT_CD);
    END PORT_CD_WHEN_VALIDATE_ITEM;

    PROCEDURE MFST_NBR_WHEN_VALIDATE_ITEM (P_PORT_CD     IN     NUMBER,
                                           P_MFST_TYPE   IN     NUMBER,
                                           P_MFST_NBR    IN     NUMBER,
                                           P_MFST_EXISTS    OUT VARCHAR2)
    IS
        v_count NUMBER;
    BEGIN
        P_MFST_EXISTS := 'N';
        IF P_MFST_NBR IS NULL THEN                              -- Forms: RAISE FORM_TRIGGER_FAILURE (cursor stays)
            RETURN;
        END IF;
        SELECT COUNT(vm.mfst_nbr) INTO v_count FROM vssl_mfsts vm
         WHERE vm.port_cd = MFST_NBR_WHEN_VALIDATE_ITEM.P_PORT_CD
           AND vm.mfst_nbr = MFST_NBR_WHEN_VALIDATE_ITEM.P_MFST_NBR
           AND vm.mfst_type = MFST_NBR_WHEN_VALIDATE_ITEM.P_MFST_TYPE;
        IF v_count = 0 THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 570);            -- لا يوجد مانفيست بهذا الرقم
        ELSIF v_count = 1 THEN
            P_MFST_EXISTS := 'Y';                               -- EXECUTE_QUERY
        ELSE
            P_MFST_EXISTS := 'M';                               -- CALL_MFSTS_LOV -> the Popup LOV opens
        END IF;
    END MFST_NBR_WHEN_VALIDATE_ITEM;

    FUNCTION PRE_QUERY (P_PORT_CD  IN NUMBER,
                        P_MFST_NBR IN NUMBER,
                        P_MFST_DT  IN VARCHAR2 DEFAULT NULL)
       RETURN VARCHAR2
    IS
        v_dt    DATE := FORMS_APX.HIJRI_TEXT_TO_DATE(P_MFST_DT);
        v_rowid VARCHAR2(30);
    BEGIN
        IF v_dt IS NULL THEN
            -- MFST_NBR.KEY-NEXT-ITEM (V_COUNT = 1): SELECT MFST_DT ... WHERE PORT_CD, MFST_NBR, MFST_TYPE of the items.
            -- KEY-LISTVAL: the date is :GLOBAL.MFST_DT of the chosen row (Additional Output) - no look-up.
            SELECT vm.mfst_dt INTO v_dt FROM vssl_mfsts vm
             WHERE vm.port_cd = PRE_QUERY.P_PORT_CD AND vm.mfst_nbr = PRE_QUERY.P_MFST_NBR
               AND vm.mfst_type = c_mfst_type;
        END IF;
        -- PRE-QUERY (:GLOBAL.EXEC_QRY_NOW = 1): PORT_CD, MFST_NBR, MFST_DT of the globals, MFST_TYPE := 2;
        -- block WHERE MFST_TYPE = 2.
        SELECT ROWIDTOCHAR(vm.ROWID) INTO v_rowid FROM vssl_mfsts vm
         WHERE vm.port_cd = PRE_QUERY.P_PORT_CD AND vm.mfst_nbr = PRE_QUERY.P_MFST_NBR AND vm.mfst_dt = v_dt
           AND vm.mfst_type = c_mfst_type;
        RETURN v_rowid;
    EXCEPTION
        WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 570);            -- Forms FRM-40301 (query caused no records)
            RETURN NULL;
    END PRE_QUERY;

    PROCEDURE POST_QUERY (P_PORT_CD         IN     NUMBER,
                          P_SHIP_CD2        IN     NUMBER,
                          P_SHPG_AGNT_NBR2  IN     NUMBER,
                          P_PORT_NAME          OUT VARCHAR2,
                          P_VSSL_ARBC_NAME2    OUT VARCHAR2,
                          P_AGNT_ARBC_NAME     OUT VARCHAR2)
    IS
    BEGIN
        -- CGFK$QRY_VSSL_MFSTS_VM_SHP_FK (ship of the port; not found -> Des$Form_errors.PUSH message, no failure)
        BEGIN
            SELECT shp.vssl_arbc_name INTO POST_QUERY.P_VSSL_ARBC_NAME2 FROM ships shp
             WHERE shp.port_cd = POST_QUERY.P_PORT_CD
               AND (shp.ship_cd = POST_QUERY.P_SHIP_CD2 OR (shp.ship_cd IS NULL AND POST_QUERY.P_SHIP_CD2 IS NULL))
               AND ROWNUM = 1;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                P_VSSL_ARBC_NAME2 := c_msg_ship_invalid;
        END;
        -- CGFK$QRY_VSSL_MFSTS_VM_SHAG_FK
        IF P_SHPG_AGNT_NBR2 IS NOT NULL THEN
            BEGIN
                SELECT shag.agnt_arbc_name INTO POST_QUERY.P_AGNT_ARBC_NAME FROM shpg_agnts shag
                 WHERE shag.shpg_agnt_nbr = POST_QUERY.P_SHPG_AGNT_NBR2;
            EXCEPTION
                WHEN NO_DATA_FOUND THEN
                    P_AGNT_ARBC_NAME := c_msg_agent_invalid;
            END;
        END IF;
        -- CGFK$QRY_VSSL_MFSTS_VM_SDP_FK
        P_PORT_NAME := NVL(port_name(P_PORT_CD), c_msg_port_invalid);
    END POST_QUERY;

    PROCEDURE PRE_DELETE
    IS
    BEGIN
        FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_delete);       -- FRM-41049 (block VSSL_MFSTS Delete Allowed = false)
    END PRE_DELETE;

    -- =========================================================================
    -- BLOCK VSSL_BLS  (multi record, update only)
    -- =========================================================================
    FUNCTION BL_CNTNRS_QTY_VALIDATION (BL_CNTNRS_QTY IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_qty NUMBER;
    BEGIN
        IF BL_CNTNRS_QTY IS NULL THEN                           -- column usage NUL: may be empty
            RETURN NULL;
        END IF;
        v_qty := TO_NUMBER(BL_CNTNRS_QTY);
        IF v_qty < -9999 OR v_qty > 9999 OR v_qty <> TRUNC(v_qty) THEN
            RETURN c_msg_range;
        END IF;
        RETURN NULL;
    EXCEPTION
        WHEN VALUE_ERROR THEN
            RETURN c_msg_range;
    END BL_CNTNRS_QTY_VALIDATION;

    PROCEDURE VSSL_BLS_SAVE_ROW (APEX$ROW_STATUS IN VARCHAR2,
                                 ROW_ID          IN VARCHAR2,
                                 P_PAGE_PK       IN VARCHAR2,
                                 P_QUERY_ONLY    IN VARCHAR2,
                                 BL_STA_CD       IN NUMBER,
                                 BL_CNTNRS_QTY   IN NUMBER)
    IS
        v_mfst vssl_mfsts%ROWTYPE;
    BEGIN
        IF IS_QUERY_ONLY(P_QUERY_ONLY) = 'Y' THEN               -- FORM.PRE-FORM: block VSSL_BLS QUERY_ONLY
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_query_only);
        ELSIF APEX$ROW_STATUS IN ('C', 'D') THEN                -- Insert / Delete Allowed = false (grid is u only)
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_insert);
        ELSIF APEX$ROW_STATUS = 'U' THEN
            v_mfst := manifest(P_PAGE_PK);
            -- the BL of the open manifest (Forms: the detail rows of the master record)
            UPDATE vssl_bls vb
               SET vb.bl_sta_cd     = VSSL_BLS_SAVE_ROW.BL_STA_CD,
                   vb.bl_cntnrs_qty = VSSL_BLS_SAVE_ROW.BL_CNTNRS_QTY
             WHERE vb.ROWID = CHARTOROWID(VSSL_BLS_SAVE_ROW.ROW_ID)
               AND vb.port_cd = v_mfst.port_cd AND vb.mfst_type = v_mfst.mfst_type
               AND vb.mfst_nbr = v_mfst.mfst_nbr AND vb.mfst_dt = v_mfst.mfst_dt;
            IF SQL%ROWCOUNT = 0 THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_manifest);
            END IF;
        END IF;
    END VSSL_BLS_SAVE_ROW;

    -- =========================================================================
    -- FUNCTIONS (side menu)
    -- =========================================================================
    FUNCTION ADJ_FUNS (P_PAGE_PK    IN VARCHAR2,
                       P_QUERY_ONLY IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        -- EXEC_FUNS: P_QUERY_ONLY = 1 -> TMPLT.DISABLE_ALL_FUNS
        IF IS_QUERY_ONLY(P_QUERY_ONLY) = 'Y' THEN
            RETURN NULL;
        END IF;
        -- TRNFR_TO_LEFT is never disabled by ADJ_FUNS; the three list functions need a BL (a queried manifest)
        IF P_PAGE_PK IS NULL THEN
            RETURN 'TRNFR_TO_LEFT';
        END IF;
        RETURN 'CD5_BL_CNTNRS,CD10_BL_ITEMS,CD20_BL_DLVRY,TRNFR_TO_LEFT';
    END ADJ_FUNS;

    PROCEDURE CALL_FUNCTION (FUNCTION_CODE IN     VARCHAR2,
                             P_PAGE_PK     IN     VARCHAR2,
                             P_QUERY_ONLY  IN     VARCHAR2,
                             P_BL_SEQ      IN     NUMBER,
                             APP_ID        IN     NUMBER,
                             P_CALL_URL       OUT VARCHAR2,
                             P_CALL_TARGET    OUT VARCHAR2)
    IS
        v_code  VARCHAR2(50) := UPPER(TRIM(FUNCTION_CODE));
        v_mfst  vssl_mfsts%ROWTYPE;
        v_count NUMBER;
        v_page  NUMBER;
        v_port  VARCHAR2(30) := 'P_PORT_CD';
    BEGIN
        P_CALL_TARGET := 'NONE';
        IF IS_QUERY_ONLY(P_QUERY_ONLY) = 'Y' THEN               -- EXEC_FUNS: TMPLT.DISABLE_ALL_FUNS
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_query_only);
        END IF;
        IF v_code = 'TRNFR_TO_LEFT' THEN
            -- EXEC_FUNS: COMMIT_FORM; COMMIT; GO_BLOCK('VSSL_BLS'); EXECUTE_QUERY -> page submit, request SAVE
            P_CALL_TARGET := 'SUBMIT';
            RETURN;
        END IF;
        v_page := CASE v_code WHEN 'CD5_BL_CNTNRS' THEN c_page_bl_cntnrs WHEN 'CD10_BL_ITEMS' THEN c_page_bl_items
                              WHEN 'CD20_BL_DLVRY' THEN c_page_bl_dlvry END;
        IF v_page IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_unknown_fun);  -- TMPLT EXECUTE_FUNCTION: code not found
        END IF;
        -- ADJ_FUNS: the function is disabled while :VSSL_BLS.BL_SEQ is null
        v_mfst := manifest(P_PAGE_PK);
        SELECT COUNT(*) INTO v_count FROM vssl_bls vb
         WHERE vb.port_cd = v_mfst.port_cd AND vb.mfst_type = v_mfst.mfst_type AND vb.mfst_nbr = v_mfst.mfst_nbr
           AND vb.mfst_dt = v_mfst.mfst_dt AND vb.bl_seq = CALL_FUNCTION.P_BL_SEQ;
        IF P_BL_SEQ IS NULL OR v_count = 0 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_choose_bl);
        END IF;
        IF v_page = c_page_bl_dlvry THEN
            v_port := 'P_MFST_PORT_CD';                         -- CALL_BL_DLVRY_LOV: Add_Parameter('P_MFST_PORT_CD', ...)
        END IF;
        -- CALL_BL_CNTNRS_LOV / CALL_BL_ITEMS_LOV / CALL_BL_DLVRY_LOV: the manifest keys + :VSSL_BLS.BL_SEQ
        P_CALL_URL := page_url(APP_ID, v_page,
                               apex_t_varchar2(v_port, 'P_MFST_TYPE', 'P_MFST_NBR', 'P_MFST_DT', 'P_BL_SEQ'),
                               apex_t_varchar2(TO_CHAR(v_mfst.port_cd), TO_CHAR(v_mfst.mfst_type), TO_CHAR(v_mfst.mfst_nbr),
                                               FORMS_APX.HIJRI_TEXT(v_mfst.mfst_dt), TO_CHAR(P_BL_SEQ)));
        P_CALL_TARGET := 'DIALOG';
    END CALL_FUNCTION;

    -- =========================================================================
    -- PACKAGE VERSION   (SELECT SPSS3130.PKG_VERSION FROM dual;)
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
    -- -- APEX-DA: VSSL_MFSTS.MFST_NBR.KEY-NEXT-ITEM -> DA "MFST_NBR WHEN-VALIDATE-ITEM": FOS MFST_NBR_WHEN_VALIDATE_ITEM,
    --    for a typed number (P3130_MFST_NBR_PK without '-'), then Submit EXECUTE_QUERY (P3130_MFST_EXISTS = Y) or the
    --    Popup LOV P3130_MFST_NBR_PK opens (M).
    -- -- APEX-DA: VSSL_MFSTS.VSSL_BLS_LOV_BUT / MFST_NBR.KEY-LISTVAL (CALL_MFSTS_LOV -> LOV form LOV_VSSL_MFSTS) = Popup
    --    LOV P3130_MFST_NBR_PK (SPSS3130_MANIFEST_NUMBERS, R = number-Hijri date): the chosen row fills P3130_MFST_NBR /
    --    P3130_MFST_DT by Additional Outputs (:GLOBAL.MFST_NBR / MFST_DT), DA "MFST_NBR LOV RETURN" submits
    --    EXECUTE_QUERY (PRE_QUERY with the date, no second lookup). Page 0 SEARCH = page 313001 (same list).
    -- -- APEX-DA: the current BL (:VSSL_BLS.BL_SEQ) = the row selected in the grid VSSL_BLS (DA "VSSL_BLS SELECTION
    --    CHANGE" sets P3130_BL_SEQ, clears P3130_ITEM_SEQ and refreshes BL_ITEMS / ENTRS_SUM); the current item
    --    (:BL_ITEMS.ITEM_SEQ) = the row selected in BL_ITEMS (DA "BL_ITEMS SELECTION CHANGE" sets P3130_ITEM_SEQ and
    --    refreshes ENTRS_SUM): CGBS$ block synchronisation of the detail blocks.
    -- -- APEX-DA: FORM.PRE-FORM P_QUERY_ONLY = 1 -> the grid columns BL_STA_CD / BL_CNTNRS_QTY are read only
    --    (condition SPSS3130.IS_QUERY_ONLY) and the BL list is limited to :PARAMETER.P_BL_SEQ (grid SQL).
    -- -- APEX-DA: STRG_LOC_CD2 / SHPMT_TYPE_CD2 / MFST_TYPE2 LOV buttons belong to hidden items (Visible = false) - none.
    -- -- APEX-DA: ENTRS_SUM.ENTRY_DT KEY-LISTVAL / KEY-F4 / WHEN-VALIDATE-ITEM (Hijri calendar / check of a query value)
    --    - the block is query only, the date is shown as text.
END SPSS3130;
/
SHOW ERRORS
