-- =============================================================================
-- Package body: SPSS6300   (matches spss6300_spec.sql - f345 standard)
-- Source form : SPSS6300.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 002
-- Author      : Claude Code     Created: 2026-12-08
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK (the page commits),
--        parameters named after their binds without I_ / IO_ / O_; page items P<page>_X -> P_X;
--        inside SQL every parameter is qualified with its member name; identifiers <= 30 bytes; no BOOLEAN in SQL.
-- Layout: CONSTANTS -> PRIVATE HELPERS -> f345 HELPERS -> BLOCK VSSL_MFSTS -> FUNCTIONS -> PROGRAM UNITS
--         -> VERSION -> UI LOGIC (comments only).
-- Status: NOT COMPILED.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS6300
AS
    c_inward           CONSTANT NUMBER := 1;          -- MFST_TYPE of OPEN_UNCLM_FRM / CALL_SPSS6100
    c_page_unclaimed   CONSTANT NUMBER := 6100;       -- SPSS6100 (open / left BLs of an inward manifest)

    -- Forms texts (verbatim, PU SHOW_GLOBALS)
    c_msg_dcln         CONSTANT VARCHAR2(100) := 'البوالص المفسوحة ';
    c_msg_dlvy         CONSTANT VARCHAR2(100) := 'البوالص المسلمة ';
    c_msg_strg         CONSTANT VARCHAR2(100) := 'البوالص المخزنة ';
    c_msg_shpmt        CONSTANT VARCHAR2(100) := 'البوالص المنقولة ';
    c_msg_trnshp       CONSTANT VARCHAR2(100) := 'بوالص المسافنة ';
    c_msg_all          CONSTANT VARCHAR2(100) := 'مجموع البوالص ';
    c_msg_unknown_fun  CONSTANT VARCHAR2(200) := 'خطأ داخلي في أكواد الوظائف - إتصل بالمساندة الفنية';
    -- APEX-only texts (Forms: a disabled function) - review at UAT
    c_msg_no_record    CONSTANT VARCHAR2(200) := 'لا يوجد مانفيست مفتوح، اختر المانفيست أولاً';
    c_msg_fun_disabled CONSTANT VARCHAR2(200) := 'هذه الوظيفة غير متاحة في الحالة الحالية';
    c_msg_done         CONSTANT VARCHAR2(200) := 'تمت مراجعة حالة البوالص';

    -- :GLOBAL.DCLN_COUNT / DLVY_COUNT / STRG_COUNT / SHPMT_COUNT / TRNSHP_COUNT (one call of EXEC_FUNS)
    g_dcln_count   NUMBER := 0;
    g_dlvy_count   NUMBER := 0;
    g_strg_count   NUMBER := 0;
    g_shpmt_count  NUMBER := 0;
    g_trnshp_count NUMBER := 0;

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================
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

    FUNCTION in_list (p_list IN VARCHAR2, p_code IN VARCHAR2) RETURN BOOLEAN
    IS
    BEGIN
        RETURN INSTR(',' || p_list || ',', ',' || p_code || ',') > 0;
    END in_list;

    -- PU INIT_GLOBALS
    PROCEDURE init_globals
    IS
    BEGIN
        g_dcln_count := 0;
        g_dlvy_count := 0;
        g_strg_count := 0;
        g_shpmt_count := 0;
        g_trnshp_count := 0;
    END init_globals;

    -- PU ADJUST_GLOBALS
    PROCEDURE adjust_globals (p_bl_sta_cd IN NUMBER)
    IS
    BEGIN
        IF p_bl_sta_cd = 5 THEN
            g_dcln_count := g_dcln_count + 1;
        ELSIF p_bl_sta_cd = 4 THEN
            g_dlvy_count := g_dlvy_count + 1;
        ELSIF p_bl_sta_cd = 7 THEN
            g_strg_count := g_strg_count + 1;
        ELSIF p_bl_sta_cd = 8 THEN
            g_shpmt_count := g_shpmt_count + 1;
        ELSIF p_bl_sta_cd = 6 THEN
            g_trnshp_count := g_trnshp_count + 1;
        END IF;
    END adjust_globals;

    -- PU SHOW_GLOBALS: Forms shows one alert per count; here one message (spec D3)
    FUNCTION show_globals (p_all_bl_count IN NUMBER) RETURN VARCHAR2
    IS
        v_msg VARCHAR2(4000);
        PROCEDURE add (p_text IN VARCHAR2, p_count IN NUMBER) IS
        BEGIN
            IF p_count > 0 THEN
                v_msg := v_msg || CASE WHEN v_msg IS NOT NULL THEN ' - ' END || p_text || p_count;
            END IF;
        END add;
    BEGIN
        add(c_msg_dcln, g_dcln_count);
        add(c_msg_dlvy, g_dlvy_count);
        add(c_msg_strg, g_strg_count);
        add(c_msg_shpmt, g_shpmt_count);
        add(c_msg_trnshp, g_trnshp_count);
        add(c_msg_all, p_all_bl_count);
        RETURN NVL(v_msg, c_msg_done);
    END show_globals;

    -- the delivery orders of a BL whose declaration is (p_cancelled 1) / is not (0) in status 9
    FUNCTION delivery_declarations (p_port_cd   IN NUMBER,
                                    p_mfst_type IN NUMBER,
                                    p_mfst_nbr  IN NUMBER,
                                    p_mfst_dt   IN DATE,
                                    p_bl_seq    IN NUMBER,
                                    p_status_9  IN NUMBER) RETURN NUMBER
    IS
        v_cnt NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_cnt FROM dual
         WHERE EXISTS (SELECT 1 FROM sea_dlvy_items sdi, sea_dlvy_orders sdo, declarations dcl
                        WHERE sdi.mfst_port_cd = delivery_declarations.p_port_cd
                          AND sdi.mfst_type = delivery_declarations.p_mfst_type
                          AND sdi.mfst_nbr = delivery_declarations.p_mfst_nbr
                          AND sdi.mfst_dt = delivery_declarations.p_mfst_dt
                          AND sdi.bl_seq = delivery_declarations.p_bl_seq
                          AND sdi.port_cd = sdo.port_cd AND sdi.shpg_agnt_nbr = sdo.shpg_agnt_nbr
                          AND sdi.do_nbr = sdo.do_nbr AND sdi.do_iss_dt = sdo.do_iss_dt
                          AND sdo.port_cd = dcl.port_cd AND sdo.dcltn_isn = dcl.dcltn_isn
                          AND ((delivery_declarations.p_status_9 = 1 AND dcl.dcltn_sta_cd = 9)
                               OR (delivery_declarations.p_status_9 = 0 AND dcl.dcltn_sta_cd <> 9)));
        RETURN v_cnt;
    END delivery_declarations;

    -- PU SPECIFIC_BELL (one BL: new BL_STA_CD from deliveries, transhipment, transfer, bonded storage)
    PROCEDURE specific_bell (arg_port_cd       IN NUMBER,
                             arg_mfst_nbr      IN NUMBER,
                             arg_mfst_dt       IN DATE,
                             arg_mfst_type     IN NUMBER,
                             arg_bl_seq        IN NUMBER,
                             arg_strg_loc_cd   IN NUMBER,
                             arg_bl_tot_kg_wgt IN NUMBER)
    IS
        v_temp      NUMBER := 0;
        v_bl_sta_cd NUMBER := -1;

        FUNCTION delivered_status RETURN NUMBER IS   -- 4 delivered; 5 when only cancelled (9) declarations exist
        BEGIN
            IF delivery_declarations(arg_port_cd, arg_mfst_type, arg_mfst_nbr, arg_mfst_dt, arg_bl_seq, 0) = 0
               AND delivery_declarations(arg_port_cd, arg_mfst_type, arg_mfst_nbr, arg_mfst_dt, arg_bl_seq, 1) > 0 THEN
                RETURN 5;
            END IF;
            RETURN 4;
        END delivered_status;

        FUNCTION has_rows (p_table IN VARCHAR2) RETURN BOOLEAN IS
            v_cnt NUMBER;
        BEGIN
            IF p_table = 'TRANSHP_ITEMS' THEN
                SELECT COUNT(1) INTO v_cnt FROM dual
                 WHERE EXISTS (SELECT 1 FROM transhp_items ti
                                WHERE ti.port_cd = arg_port_cd AND ti.mfst_type = arg_mfst_type
                                  AND ti.mfst_nbr = arg_mfst_nbr AND ti.mfst_dt = arg_mfst_dt AND ti.bl_seq = arg_bl_seq);
            ELSIF p_table = 'SHPMTS_TRNFR_ITEMS' THEN
                SELECT COUNT(1) INTO v_cnt FROM dual
                 WHERE EXISTS (SELECT 1 FROM shpmts_trnfr_items sti
                                WHERE sti.srce_port_cd = arg_port_cd AND sti.mfst_type = arg_mfst_type
                                  AND sti.vssl_mfst_nbr = arg_mfst_nbr AND sti.vssl_mfst_dt = arg_mfst_dt
                                  AND sti.bl_seq = arg_bl_seq);
            ELSIF p_table = 'BA_STRG_REQ_ITEMS' THEN
                SELECT COUNT(1) INTO v_cnt FROM dual
                 WHERE EXISTS (SELECT 1 FROM ba_strg_req_items bsri
                                WHERE bsri.port_cd = arg_port_cd AND bsri.mfst_type = arg_mfst_type
                                  AND bsri.mfst_nbr = arg_mfst_nbr AND bsri.mfst_dt = arg_mfst_dt
                                  AND bsri.bl_seq = arg_bl_seq);
            ELSE   -- SEA_DLVY_ITEMS
                SELECT COUNT(1) INTO v_cnt FROM dual
                 WHERE EXISTS (SELECT 1 FROM sea_dlvy_items sdi
                                WHERE sdi.mfst_port_cd = arg_port_cd AND sdi.mfst_type = arg_mfst_type
                                  AND sdi.mfst_nbr = arg_mfst_nbr AND sdi.mfst_dt = arg_mfst_dt
                                  AND sdi.bl_seq = arg_bl_seq);
            END IF;
            RETURN v_cnt > 0;
        END has_rows;
    BEGIN
        IF arg_strg_loc_cd IN (1, 2) THEN
            SELECT SUM(sdi.dlvrd_wt) INTO v_temp FROM sea_dlvy_items sdi
             WHERE sdi.mfst_port_cd = arg_port_cd AND sdi.mfst_type = arg_mfst_type AND sdi.mfst_nbr = arg_mfst_nbr
               AND sdi.mfst_dt = arg_mfst_dt AND sdi.bl_seq = arg_bl_seq;
            IF v_temp >= arg_bl_tot_kg_wgt THEN
                v_bl_sta_cd := delivered_status;
            ELSIF has_rows('TRANSHP_ITEMS') THEN
                v_bl_sta_cd := 6;
            ELSIF has_rows('SHPMTS_TRNFR_ITEMS') THEN
                v_bl_sta_cd := 8;
            ELSIF has_rows('BA_STRG_REQ_ITEMS') THEN
                v_bl_sta_cd := 7;
            END IF;
        ELSE
            IF has_rows('SEA_DLVY_ITEMS') THEN
                v_bl_sta_cd := delivered_status;
            ELSIF has_rows('TRANSHP_ITEMS') THEN
                v_bl_sta_cd := 6;
            ELSIF has_rows('SHPMTS_TRNFR_ITEMS') THEN
                v_bl_sta_cd := 8;
            END IF;
        END IF;
        IF v_bl_sta_cd <> -1 THEN
            -- Forms: UPDATE + COMMIT per BL (MESSAGE_LEVEL 25); the page commits once (spec D4)
            UPDATE vssl_bls vb SET vb.bl_sta_cd = v_bl_sta_cd
             WHERE vb.port_cd = arg_port_cd AND vb.mfst_type = arg_mfst_type AND vb.mfst_nbr = arg_mfst_nbr
               AND vb.mfst_dt = arg_mfst_dt AND vb.bl_seq = arg_bl_seq;
        END IF;
        -- PROCESSED_BL_COUNT + 1 (progress counter while running): not converted (spec D2)
        adjust_globals(v_bl_sta_cd);
    END specific_bell;

    -- =========================================================================
    -- f345 HELPERS
    -- =========================================================================
    PROCEDURE P0_PAGE_PK_CHECK (P_PAGE_PK IN OUT VARCHAR2)
    IS
    BEGIN
        IF P_PAGE_PK IS NULL THEN
            RETURN;
        END IF;
        P_PAGE_PK := FORMS_APX.ROWID_FROM_URL(P_PAGE_PK);
        IF manifest_row(P_PAGE_PK).mfst_nbr IS NULL THEN
            P_PAGE_PK := NULL;
        END IF;
    END P0_PAGE_PK_CHECK;

    -- =========================================================================
    -- BLOCK VSSL_MFSTS
    -- =========================================================================
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_MFST_PORT_CD IN OUT VARCHAR2,
                                      P_MFST_TYPE    IN OUT VARCHAR2,
                                      P_MFST_NBR     IN OUT VARCHAR2,
                                      P_MFST_DT      IN OUT VARCHAR2,
                                      P_PAGE_PK      IN OUT VARCHAR2)
    IS
    BEGIN
        IF P_PAGE_PK IS NULL AND P_MFST_PORT_CD IS NOT NULL AND P_MFST_TYPE IS NOT NULL
           AND P_MFST_NBR IS NOT NULL AND P_MFST_DT IS NOT NULL THEN
            P_PAGE_PK := PRE_QUERY(TO_NUMBER(P_MFST_PORT_CD), TO_NUMBER(P_MFST_TYPE), TO_NUMBER(P_MFST_NBR), P_MFST_DT);
            -- POST-QUERY: :PARAMETER.P_MFST_* := NULL (used once)
            P_MFST_PORT_CD := NULL;
            P_MFST_TYPE := NULL;
            P_MFST_NBR := NULL;
            P_MFST_DT := NULL;
        END IF;
    END WHEN_NEW_FORM_INSTANCE;

    PROCEDURE WHEN_CREATE_RECORD (P_CURR_PORT_CD    IN     NUMBER,
                                  P_PORT_CD         IN OUT NUMBER,
                                  P_L_SDP_PORT_NAME    OUT VARCHAR2)
    IS
    BEGIN
        IF P_PORT_CD IS NULL AND P_CURR_PORT_CD IS NOT NULL AND P_CURR_PORT_CD <> 99 THEN
            P_PORT_CD := P_CURR_PORT_CD;
        END IF;
        IF P_PORT_CD IS NOT NULL THEN
            SELECT MIN(sdp.port_name) INTO WHEN_CREATE_RECORD.P_L_SDP_PORT_NAME FROM sd_ports sdp
             WHERE sdp.port_cd = WHEN_CREATE_RECORD.P_PORT_CD;
        END IF;
    END WHEN_CREATE_RECORD;

    PROCEDURE POST_QUERY (P_PAGE_PK               IN     VARCHAR2,
                          P_L_SDP_PORT_NAME          OUT VARCHAR2,
                          P_L_SHP_VSSL_ARBC_NAME     OUT VARCHAR2,
                          P_L_SHP_NTLY_CTRY_CD       OUT NUMBER,
                          P_L_CTRY_CRTY_ARBC_NAME    OUT VARCHAR2,
                          P_L_SHAG_AGNT_ARBC_NAME    OUT VARCHAR2)
    IS
        v_mfst vssl_mfsts%ROWTYPE := manifest_row(P_PAGE_PK);
    BEGIN
        SELECT MIN(sdp.port_name) INTO POST_QUERY.P_L_SDP_PORT_NAME FROM sd_ports sdp WHERE sdp.port_cd = v_mfst.port_cd;
        SELECT MIN(shp.vssl_arbc_name), MIN(shp.ntly_ctry_cd), MIN(ctry.crty_arbc_name)
          INTO POST_QUERY.P_L_SHP_VSSL_ARBC_NAME, POST_QUERY.P_L_SHP_NTLY_CTRY_CD, POST_QUERY.P_L_CTRY_CRTY_ARBC_NAME
          FROM ships shp, countries ctry
         WHERE shp.port_cd = v_mfst.port_cd AND shp.ship_cd = v_mfst.ship_cd AND ctry.ctry_cd = shp.ntly_ctry_cd;
        SELECT MIN(shag.agnt_arbc_name) INTO POST_QUERY.P_L_SHAG_AGNT_ARBC_NAME FROM shpg_agnts shag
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

    FUNCTION MFST_NBR_VALIDATION (P_PORT_CD   IN NUMBER,
                                  P_MFST_TYPE IN NUMBER,
                                  P_MFST_NBR  IN NUMBER,
                                  P_MFST_DT   IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        IF P_MFST_NBR IS NULL THEN
            RETURN NULL;
        END IF;
        IF PRE_QUERY(P_PORT_CD, P_MFST_TYPE, P_MFST_NBR, P_MFST_DT) IS NULL THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 570);
        END IF;
        RETURN NULL;
    END MFST_NBR_VALIDATION;

    FUNCTION PRE_QUERY (P_PORT_CD   IN NUMBER,
                        P_MFST_TYPE IN NUMBER,
                        P_MFST_NBR  IN NUMBER,
                        P_MFST_DT   IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_rowid VARCHAR2(30);
    BEGIN
        -- KEY-NEXT-ITEM: one manifest of the number = that one; more = SHOW_VSSL_MNFST_LOV (the Popup LOV gives the date)
        SELECT MIN(ROWIDTOCHAR(vm.ROWID)) INTO v_rowid FROM vssl_mfsts vm
         WHERE vm.port_cd = PRE_QUERY.P_PORT_CD AND vm.mfst_type = PRE_QUERY.P_MFST_TYPE AND vm.mfst_nbr = PRE_QUERY.P_MFST_NBR
           AND (PRE_QUERY.P_MFST_DT IS NULL OR vm.mfst_dt = FORMS_APX.HIJRI_TEXT_TO_DATE(PRE_QUERY.P_MFST_DT))
           AND (PRE_QUERY.P_MFST_DT IS NOT NULL
                OR 1 = (SELECT COUNT(*) FROM vssl_mfsts vm2
                         WHERE vm2.port_cd = PRE_QUERY.P_PORT_CD AND vm2.mfst_type = PRE_QUERY.P_MFST_TYPE
                           AND vm2.mfst_nbr = PRE_QUERY.P_MFST_NBR));
        RETURN v_rowid;
    END PRE_QUERY;

    -- =========================================================================
    -- FUNCTIONS (side menu)
    -- =========================================================================
    FUNCTION ADJ_FUNS (P_PAGE_PK  IN VARCHAR2,
                       P_CLASS_CD IN NUMBER)
       RETURN VARCHAR2
    IS
        v_mfst vssl_mfsts%ROWTYPE := manifest_row(P_PAGE_PK);
        v_list VARCHAR2(200);
    BEGIN
        IF v_mfst.port_cd IS NOT NULL AND P_CLASS_CD = 5 THEN
            v_list := 'RVIW_ALL_BLS';
        END IF;
        IF v_mfst.mfst_nbr IS NOT NULL AND v_mfst.mfst_dt IS NOT NULL AND v_mfst.mfst_type IS NOT NULL THEN
            v_list := v_list || ',RVIW_CRNT_MFST';
            IF v_mfst.mfst_type = c_inward THEN
                v_list := v_list || ',OPEN_UNCLM_FRM';
            END IF;
        END IF;
        RETURN LTRIM(v_list, ',');
    END ADJ_FUNS;

    PROCEDURE CHECK_FUNCTION (FUNCTION_CODE  IN     VARCHAR2,
                              P_PAGE_PK      IN     VARCHAR2,
                              P_CLASS_CD     IN     NUMBER,
                              P_CONFIRM_TEXT    OUT VARCHAR2)
    IS
        v_code VARCHAR2(50) := UPPER(TRIM(FUNCTION_CODE));
    BEGIN
        IF v_code NOT IN ('RVIW_CRNT_MFST', 'RVIW_ALL_BLS', 'OPEN_UNCLM_FRM') THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_unknown_fun);
        END IF;
        IF manifest_row(P_PAGE_PK).mfst_nbr IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_record);
        END IF;
        IF NOT in_list(ADJ_FUNS(P_PAGE_PK, P_CLASS_CD), v_code) THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_fun_disabled);
        END IF;
        P_CONFIRM_TEXT := NULL;   -- PU EXEC_FUNS asks nothing (spec D5: RVIW_ALL_BLS may run long)
    END CHECK_FUNCTION;

    PROCEDURE CALL_FUNCTION (FUNCTION_CODE IN     VARCHAR2,
                             P_PAGE_PK     IN     VARCHAR2,
                             P_CLASS_CD    IN     NUMBER,
                             APP_ID        IN     NUMBER,
                             P_CALL_URL       OUT VARCHAR2,
                             P_CALL_TARGET    OUT VARCHAR2)
    IS
        v_code    VARCHAR2(50) := UPPER(TRIM(FUNCTION_CODE));
        v_confirm VARCHAR2(4000);
        v_mfst    vssl_mfsts%ROWTYPE;
    BEGIN
        CHECK_FUNCTION(v_code, P_PAGE_PK, P_CLASS_CD, v_confirm);
        IF v_code IN ('RVIW_CRNT_MFST', 'RVIW_ALL_BLS') THEN
            P_CALL_TARGET := 'SUBMIT';                     -- EXEC_FUNS on submit (request EXECUTE_FUNCTION)
            RETURN;
        END IF;
        -- OPEN_UNCLM_FRM (TMPLT_MOD_CALL: P_MFST_NBR, P_MFST_DT, P_MFST_PORT_CD) -> SPSS6100, which reads its caller
        -- parameters from the application items P_MFST_* (WHEN-NEW-FORM-INSTANCE; the f345 SCREEN ENTRY RESET clears
        -- the page items of the URL)
        v_mfst := open_manifest(P_PAGE_PK);
        APEX_UTIL.SET_SESSION_STATE('P_MFST_PORT_CD', TO_CHAR(v_mfst.port_cd));
        APEX_UTIL.SET_SESSION_STATE('P_MFST_NBR', TO_CHAR(v_mfst.mfst_nbr));
        APEX_UTIL.SET_SESSION_STATE('P_MFST_DT', FORMS_APX.HIJRI_TEXT(v_mfst.mfst_dt));
        P_CALL_URL := APEX_PAGE.GET_URL(p_application => CALL_FUNCTION.APP_ID, p_page => c_page_unclaimed, p_request => 'CALLER_PARAMETERS',
                                        p_clear_cache => TO_CHAR(c_page_unclaimed));
        P_CALL_TARGET := 'REDIRECT';
    END CALL_FUNCTION;

    PROCEDURE EXEC_FUNS (FUNCTION_CODE IN     VARCHAR2,
                         P_PAGE_PK     IN     VARCHAR2,
                         P_CLASS_CD    IN     NUMBER,
                         P_MESSAGE        OUT VARCHAR2)
    IS
        v_code    VARCHAR2(50) := UPPER(TRIM(FUNCTION_CODE));
        v_confirm VARCHAR2(4000);
        v_mfst    vssl_mfsts%ROWTYPE := open_manifest(P_PAGE_PK);
        v_all     NUMBER;
    BEGIN
        CHECK_FUNCTION(v_code, P_PAGE_PK, P_CLASS_CD, v_confirm);
        init_globals;
        IF v_code = 'RVIW_CRNT_MFST' THEN
            SELECT COUNT(*) INTO v_all FROM vssl_bls vb
             WHERE vb.port_cd = v_mfst.port_cd AND vb.mfst_nbr = v_mfst.mfst_nbr
               AND vb.mfst_dt = v_mfst.mfst_dt AND vb.mfst_type = v_mfst.mfst_type;
            SPECIFIC_MFST(v_mfst.port_cd, v_mfst.mfst_nbr, v_mfst.mfst_dt, v_mfst.mfst_type);
        ELSIF v_code = 'RVIW_ALL_BLS' THEN
            SELECT COUNT(*) INTO v_all FROM vssl_bls vb WHERE vb.port_cd = v_mfst.port_cd;
            ALL_MFSTS(v_mfst.port_cd);
        ELSE
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_unknown_fun);
        END IF;
        P_MESSAGE := show_globals(v_all);
    END EXEC_FUNS;

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================
    PROCEDURE SPECIFIC_MFST (ARG_PORT_CD   IN NUMBER,
                             ARG_MFST_NBR  IN NUMBER,
                             ARG_MFST_DT   IN DATE,
                             ARG_MFST_TYPE IN NUMBER)
    IS
    BEGIN
        FOR r IN (SELECT vb.port_cd, vb.mfst_nbr, vb.mfst_dt, vb.mfst_type, vb.bl_seq, vb.strg_loc_cd, vb.bl_tot_kg_wgt
                    FROM vssl_bls vb
                   WHERE vb.port_cd = SPECIFIC_MFST.ARG_PORT_CD AND vb.mfst_type = SPECIFIC_MFST.ARG_MFST_TYPE
                     AND vb.mfst_nbr = SPECIFIC_MFST.ARG_MFST_NBR AND vb.mfst_dt = SPECIFIC_MFST.ARG_MFST_DT) LOOP
            specific_bell(r.port_cd, r.mfst_nbr, r.mfst_dt, r.mfst_type, r.bl_seq, r.strg_loc_cd, r.bl_tot_kg_wgt);
        END LOOP;
    END SPECIFIC_MFST;

    PROCEDURE ALL_MFSTS (ARG_PORT_CD IN NUMBER DEFAULT NULL)
    IS
    BEGIN
        FOR r IN (SELECT vm.port_cd, vm.mfst_nbr, vm.mfst_dt, vm.mfst_type FROM vssl_mfsts vm
                   WHERE vm.port_cd = NVL(ALL_MFSTS.ARG_PORT_CD, vm.port_cd)) LOOP
            SPECIFIC_MFST(r.port_cd, r.mfst_nbr, r.mfst_dt, r.mfst_type);
        END LOOP;
    END ALL_MFSTS;

    -- =========================================================================
    -- PACKAGE VERSION   (SELECT SPSS6300.PKG_VERSION FROM dual;)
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
    -- -- APEX-DA: VSSL_MFSTS.MFST_NBR.KEY-LISTVAL / MFST_LOV_BUT (LOV form LOV_VSSL_MFSTS) -> Popup LOV
    --    SPSS6300_MANIFEST_NUMBERS (output MFST_DT) + search page 630001; KEY-NEXT-ITEM -> DA
    --    "MFST_NBR WHEN-VALIDATE-ITEM" (check, Submit EXECUTE_QUERY).
    -- -- APEX-DA: PU DISP_STATUS (MFST_BLS counts) -> SQL of the read-only grid MFST_BLS.
    -- -- APEX-DA: PROCESSED_BL_COUNT / ALL_BL_COUNT shown while running -> not converted (one page submit).
END SPSS6300;
/
SHOW ERRORS
