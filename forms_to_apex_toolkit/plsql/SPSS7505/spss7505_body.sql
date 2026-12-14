-- =============================================================================
-- Package body: SPSS7505   (matches spss7505_spec.sql - f345 standard)
-- Source form : SPSS7505.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 002
-- Author      : Claude Code     Created: 2026-12-09
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK, parameters named after their binds without
--        I_ / IO_ / O_; inside SQL every parameter is qualified with its member name; identifiers <= 30 bytes;
--        no BOOLEAN in SQL.
-- Layout: CONSTANTS -> PRIVATE HELPERS -> f345 HELPERS -> FORM LEVEL -> BLOCK VC -> DETAIL BLOCKS -> FUNCTIONS
--         -> VERSION -> UI LOGIC (comments only).
-- Status: NOT COMPILED.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS7505
AS
    -- Forms texts (verbatim)
    c_msg_no_cntnr_type CONSTANT VARCHAR2(200) := 'لا يوجد نوع حاوية بهذا الرقم';           -- VC.POST-QUERY
    c_msg_choose_xray   CONSTANT VARCHAR2(200) := 'قائمة الحاويات التي تم تصويرها بالأشعة';  -- CALL_LOV_XRAY_CNTNR title
    -- APEX-only texts (Forms: an empty query / a silent KEY-NEXT-ITEM / a report call) - review at UAT
    c_msg_not_found     CONSTANT VARCHAR2(200) := 'لا توجد حاوية مطابقة لبيانات البحث';
    c_msg_search_req    CONSTANT VARCHAR2(200) := 'يجب اختيار الحاوية من قائمة الحاويات المصورة أو إدخال المانفيست ومسلسل الحاوية';
    c_msg_no_record     CONSTANT VARCHAR2(200) := 'لا توجد حاوية معروضة، ابحث عن الحاوية أولاً';
    c_msg_fun_disabled  CONSTANT VARCHAR2(200) := 'هذه الوظيفة غير متاحة في الحالة الحالية';
    c_msg_unknown_fun   CONSTANT VARCHAR2(200) := 'خطأ داخلي في أكواد الوظائف - إتصل بالمساندة الفنية';
    c_msg_not_converted CONSTANT VARCHAR2(200) := 'هذه الوظيفة تطبع تقريراً لم يحول بعد إلى APEX';

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================
    FUNCTION cntnr_row (p_page_pk IN VARCHAR2) RETURN vssl_cntnrs%ROWTYPE
    IS
        v_vc vssl_cntnrs%ROWTYPE;
    BEGIN
        IF p_page_pk IS NOT NULL THEN
            SELECT * INTO v_vc FROM vssl_cntnrs vc WHERE vc.ROWID = CHARTOROWID(FORMS_APX.ROWID_FROM_URL(p_page_pk));
        END IF;
        RETURN v_vc;
    EXCEPTION
        WHEN NO_DATA_FOUND OR VALUE_ERROR OR SYS_INVALID_ROWID THEN
            RETURN v_vc;
    END cntnr_row;

    -- block VC WHERE: transhipment screen (P_MOSAFANEH = 1) shows only containers in the transhipment yard (3)
    FUNCTION in_block_where (p_strg_loc_cd IN NUMBER, p_mosafaneh IN NUMBER) RETURN VARCHAR2
    IS
    BEGIN
        IF (NVL(p_mosafaneh, 0) = 1 AND p_strg_loc_cd = 3) OR NVL(p_mosafaneh, 0) = 0 THEN
            RETURN 'Y';
        END IF;
        RETURN 'N';
    END in_block_where;

    -- VC.PRE-QUERY + EXECUTE_QUERY: the first container of the key (block ORDER BY MFST_DT DESC)
    FUNCTION find_container (p_port_cd   IN NUMBER,
                             p_mfst_type IN NUMBER,
                             p_mfst_nbr  IN NUMBER,
                             p_mfst_dt   IN DATE,
                             p_cntnr_seq IN NUMBER,
                             p_mosafaneh IN NUMBER) RETURN VARCHAR2
    IS
        v_flag NUMBER := NVL(p_mosafaneh, 0);
    BEGIN
        FOR r IN (SELECT ROWIDTOCHAR(vc.ROWID) AS row_id
                    FROM vssl_cntnrs vc
                   WHERE (vc.port_cd = find_container.p_port_cd OR find_container.p_port_cd IS NULL)
                     AND vc.mfst_type = find_container.p_mfst_type
                     AND vc.mfst_nbr = find_container.p_mfst_nbr
                     AND vc.mfst_dt = find_container.p_mfst_dt
                     AND vc.cntnr_seq = find_container.p_cntnr_seq
                     AND ((v_flag = 1 AND vc.strg_loc_cd = 3) OR v_flag = 0)
                   ORDER BY vc.mfst_dt DESC)
        LOOP
            RETURN r.row_id;
        END LOOP;
        RETURN NULL;
    END find_container;

    -- PU GET_ORG_DCLTN_STATUS (status before a suspension: 6 for types 1 / 2, 8 for types 3 - 6)
    FUNCTION get_org_dcltn_status (p_port_cd IN NUMBER, p_dcltn_isn IN NUMBER) RETURN NUMBER
    IS
        v_dcltn_sta_cd     NUMBER;
        v_dcltn_type_cd    NUMBER;
        v_dcltn_sta_cd_org NUMBER;
    BEGIN
        BEGIN
            SELECT d.dcltn_sta_cd, d.dcltn_type_cd INTO v_dcltn_sta_cd, v_dcltn_type_cd
              FROM declarations d
             WHERE d.port_cd = get_org_dcltn_status.p_port_cd AND d.dcltn_isn = get_org_dcltn_status.p_dcltn_isn;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                RETURN NULL;
        END;
        IF NOT (v_dcltn_type_cd IN (1, 2) AND v_dcltn_sta_cd = 6)
           AND NOT (v_dcltn_type_cd IN (3, 4, 5, 6) AND v_dcltn_sta_cd = 8) THEN
            v_dcltn_sta_cd_org := v_dcltn_sta_cd;
        ELSE
            BEGIN
                -- Forms: WHERE ... AND ROWNUM = 1 ORDER BY SUSPN_SEQ DESC (any one row; kept - spec D9)
                SELECT s.dcltn_sta_cd INTO v_dcltn_sta_cd_org
                  FROM dcltn_suspns s
                 WHERE s.port_cd = get_org_dcltn_status.p_port_cd AND s.dcltn_isn = get_org_dcltn_status.p_dcltn_isn
                   AND ROWNUM = 1;
            EXCEPTION
                WHEN NO_DATA_FOUND THEN
                    NULL;
            END;
        END IF;
        RETURN v_dcltn_sta_cd_org;
    END get_org_dcltn_status;

    -- PU GET_DCLTN_STATUS_DESC
    FUNCTION get_dcltn_status_desc (p_dcltn_type_cd IN NUMBER, p_dcltn_sta_cd IN NUMBER) RETURN VARCHAR2
    IS
        v_desc dcltn_status.dcltn_sta_desc%TYPE;
    BEGIN
        SELECT ds.dcltn_sta_desc INTO v_desc
          FROM dcltn_status ds
         WHERE ds.dcltn_type_cd = get_dcltn_status_desc.p_dcltn_type_cd
           AND ds.dcltn_sta_cd = get_dcltn_status_desc.p_dcltn_sta_cd;
        RETURN v_desc;
    EXCEPTION
        WHEN OTHERS THEN
            RETURN NULL;
    END get_dcltn_status_desc;

    -- PU GET_CNTNR_STATUS: meaning of the result of the last inspection action (not 2) of the container
    FUNCTION get_cntnr_status (p_vc IN vssl_cntnrs%ROWTYPE, p_dcltn_isn IN NUMBER) RETURN VARCHAR2
    IS
        v_result_cd NUMBER;
        v_meaning   cg_ref_codes.rv_meaning%TYPE;
    BEGIN
        SELECT ci.inspct_result_cd INTO v_result_cd
          FROM vssl_cntnr_inspcts ci
         WHERE ci.port_cd = p_vc.port_cd AND ci.mfst_type = p_vc.mfst_type AND ci.mfst_nbr = p_vc.mfst_nbr
           AND ci.mfst_dt = p_vc.mfst_dt AND ci.cntnr_seq = p_vc.cntnr_seq
           AND (ci.dcltn_isn = get_cntnr_status.p_dcltn_isn OR get_cntnr_status.p_dcltn_isn IS NULL OR ci.dcltn_isn IS NULL)
           AND ci.inspct_actn_seq =
               (SELECT MAX(c2.inspct_actn_seq)
                  FROM vssl_cntnr_inspcts c2
                 WHERE c2.port_cd = p_vc.port_cd AND c2.mfst_type = p_vc.mfst_type AND c2.mfst_nbr = p_vc.mfst_nbr
                   AND c2.mfst_dt = p_vc.mfst_dt AND c2.cntnr_seq = p_vc.cntnr_seq AND c2.inspct_actn_cd <> 2
                   AND (c2.dcltn_isn = get_cntnr_status.p_dcltn_isn OR get_cntnr_status.p_dcltn_isn IS NULL
                        OR c2.dcltn_isn IS NULL));
        SELECT rc.rv_meaning INTO v_meaning
          FROM cg_ref_codes rc
         WHERE rc.rv_domain = 'INSPCT_RESULTS' AND rc.rv_low_value = TO_CHAR(v_result_cd);
        RETURN v_meaning;
    EXCEPTION
        WHEN OTHERS THEN
            RETURN NULL;
    END get_cntnr_status;

    FUNCTION allowed_functions (p_vc IN vssl_cntnrs%ROWTYPE) RETURN VARCHAR2
    IS
    BEGIN
        IF p_vc.cntnr_seq IS NULL THEN
            RETURN ':';
        END IF;
        RETURN ':SPSS7505F1:SPSS7505F2:';                -- PU ADJ_FUNS: TMPLT.ENABLE_FUN of both
    END allowed_functions;

    -- =========================================================================
    -- f345 HELPERS
    -- =========================================================================
    PROCEDURE P0_PAGE_PK_CHECK (P_PAGE_PK IN OUT VARCHAR2)
    IS
        v_count NUMBER;
    BEGIN
        IF P_PAGE_PK IS NOT NULL THEN
            SELECT COUNT(*) INTO v_count FROM vssl_cntnrs vc
             WHERE vc.ROWID = CHARTOROWID(FORMS_APX.ROWID_FROM_URL(P0_PAGE_PK_CHECK.P_PAGE_PK));
            IF v_count = 0 THEN
                P_PAGE_PK := NULL;
            ELSE
                P_PAGE_PK := FORMS_APX.ROWID_FROM_URL(P0_PAGE_PK_CHECK.P_PAGE_PK);
            END IF;
        END IF;
    EXCEPTION
        WHEN VALUE_ERROR OR SYS_INVALID_ROWID THEN
            P_PAGE_PK := NULL;
    END P0_PAGE_PK_CHECK;

    -- =========================================================================
    -- FORM LEVEL
    -- =========================================================================
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_DCLTN_ISN     IN     NUMBER,
                                      P_STATS_ISN     IN     NUMBER,
                                      P_DCLTN_MODE    IN     NUMBER,
                                      P_CURR_PORT_CD  IN     NUMBER,
                                      P_MESSAGE          OUT VARCHAR2)
    IS
        v_total_xray NUMBER;
    BEGIN
        P_MESSAGE := NULL;
        IF P_DCLTN_ISN IS NULL AND P_STATS_ISN IS NULL THEN
            RETURN;                                      -- Forms: IF :PARAMETER.P_DCLTN_ISN IS NOT NULL
        END IF;
        IF P_DCLTN_MODE = 2 THEN
            SELECT COUNT(*) INTO v_total_xray
              FROM xray_cntnr_inspcts x
             WHERE (x.port_cd, x.mfst_type, x.mfst_nbr, x.mfst_dt, x.cntnr_seq) IN
                   (SELECT vci.port_cd, vci.mfst_type, vci.mfst_nbr, vci.mfst_dt, vci.cntnr_seq
                      FROM vssl_bls vb, vssl_bl_items vbi, vssl_cntnrs vc, vssl_cntnr_inspcts vci
                     WHERE vbi.port_cd = vb.port_cd AND vbi.mfst_type = vb.mfst_type AND vbi.mfst_nbr = vb.mfst_nbr
                       AND vbi.mfst_dt = vb.mfst_dt AND vbi.bl_seq = vb.bl_seq
                       AND vc.port_cd = vbi.port_cd AND vc.mfst_type = vbi.mfst_type AND vc.mfst_nbr = vbi.mfst_nbr
                       AND vc.mfst_dt = vbi.mfst_dt AND vc.cntnr_seq = vbi.cntnr_seq
                       AND vci.port_cd = vc.port_cd AND vci.mfst_type = vc.mfst_type AND vci.mfst_nbr = vc.mfst_nbr
                       AND vci.mfst_dt = vc.mfst_dt AND vci.cntnr_seq = vc.cntnr_seq
                       AND ((vb.dcltn_isn = WHEN_NEW_FORM_INSTANCE.P_DCLTN_ISN AND WHEN_NEW_FORM_INSTANCE.P_DCLTN_ISN IS NOT NULL)
                            OR (vb.stats_dcltn_isn = WHEN_NEW_FORM_INSTANCE.P_STATS_ISN
                                AND WHEN_NEW_FORM_INSTANCE.P_STATS_ISN IS NOT NULL))
                       AND vci.inspct_actn_cd = 1);
        ELSE
            SELECT COUNT(*) INTO v_total_xray
              FROM xray_cntnr_inspcts x
             WHERE (x.port_cd, x.mfst_type, x.mfst_nbr, x.mfst_dt, x.cntnr_seq) IN
                   (SELECT vci.port_cd, vci.mfst_type, vci.mfst_nbr, vci.mfst_dt, vci.cntnr_seq
                      FROM sea_dlvy_orders ad, sea_dlvy_items sdi, vssl_bl_items vbi, vssl_cntnrs vc, vssl_cntnr_inspcts vci
                     WHERE ad.port_cd = sdi.port_cd AND ad.shpg_agnt_nbr = sdi.shpg_agnt_nbr AND ad.do_nbr = sdi.do_nbr
                       AND ad.do_iss_dt = sdi.do_iss_dt
                       AND vbi.port_cd = sdi.mfst_port_cd AND vbi.mfst_type = sdi.mfst_type AND vbi.mfst_nbr = sdi.mfst_nbr
                       AND vbi.mfst_dt = sdi.mfst_dt AND vbi.bl_seq = sdi.bl_seq AND vbi.item_seq = sdi.item_seq
                       AND vc.port_cd = vbi.port_cd AND vc.mfst_type = vbi.mfst_type AND vc.mfst_nbr = vbi.mfst_nbr
                       AND vc.mfst_dt = vbi.mfst_dt AND vc.cntnr_seq = vbi.cntnr_seq
                       AND vci.port_cd = vc.port_cd AND vci.mfst_type = vc.mfst_type AND vci.mfst_nbr = vc.mfst_nbr
                       AND vci.mfst_dt = vc.mfst_dt AND vci.cntnr_seq = vc.cntnr_seq
                       AND ad.port_cd = WHEN_NEW_FORM_INSTANCE.P_CURR_PORT_CD
                       AND ((ad.dcltn_isn = WHEN_NEW_FORM_INSTANCE.P_DCLTN_ISN AND WHEN_NEW_FORM_INSTANCE.P_DCLTN_ISN IS NOT NULL)
                            OR (ad.stats_dcltn_isn = WHEN_NEW_FORM_INSTANCE.P_STATS_ISN
                                AND WHEN_NEW_FORM_INSTANCE.P_STATS_ISN IS NOT NULL))
                       AND vci.inspct_actn_cd = 1);
        END IF;
        IF v_total_xray > 0 THEN
            -- CALL_LOV_XRAY_CNTNR(:PARAMETER.P_CNTNR_MRK): the list is the Popup LOV SEARCH_XRAY_CNTNR (spec D3)
            P_MESSAGE := c_msg_choose_xray;
        END IF;
    END WHEN_NEW_FORM_INSTANCE;

    PROCEDURE PARAMETERS_ENTRY (P_MFST_PORT_CD IN     NUMBER,
                                P_MFST_TYPE    IN     NUMBER,
                                P_MFST_NBR     IN     NUMBER,
                                P_MFST_DT      IN     VARCHAR2,
                                P_CNTNR_SEQ    IN     NUMBER,
                                P_MOSAFANEH    IN     NUMBER,
                                P_PAGE_PK         OUT VARCHAR2,
                                P_MESSAGE         OUT VARCHAR2)
    IS
    BEGIN
        P_MESSAGE := NULL;
        P_PAGE_PK := find_container(P_MFST_PORT_CD, P_MFST_TYPE, P_MFST_NBR, FORMS_APX.HIJRI_TEXT_TO_DATE(P_MFST_DT),
                                    P_CNTNR_SEQ, P_MOSAFANEH);
        IF P_PAGE_PK IS NULL THEN
            P_MESSAGE := c_msg_not_found;
        END IF;
    END PARAMETERS_ENTRY;

    -- =========================================================================
    -- BLOCK VC
    -- =========================================================================
    FUNCTION CNTNR_SEQ2_VALIDATION (P_SEARCH_XRAY_CNTNR IN VARCHAR2,
                                    P_SEARCH_MANIFEST   IN VARCHAR2,
                                    P_SEARCH_CNTNR_SEQ  IN NUMBER)
       RETURN VARCHAR2
    IS
    BEGIN
        IF P_SEARCH_XRAY_CNTNR IS NULL AND (P_SEARCH_MANIFEST IS NULL OR P_SEARCH_CNTNR_SEQ IS NULL) THEN
            RETURN c_msg_search_req;
        END IF;
        RETURN NULL;
    END CNTNR_SEQ2_VALIDATION;

    PROCEDURE CNTNR_SEQ2_KEY_NEXT_ITEM (P_SEARCH_XRAY_CNTNR IN     VARCHAR2,
                                        P_SEARCH_MANIFEST   IN     VARCHAR2,
                                        P_SEARCH_CNTNR_SEQ  IN     NUMBER,
                                        P_MOSAFANEH         IN     NUMBER,
                                        P_PAGE_PK              OUT VARCHAR2,
                                        P_MESSAGE              OUT VARCHAR2)
    IS
        v_vc vssl_cntnrs%ROWTYPE;
        v_vm vssl_mfsts%ROWTYPE;
    BEGIN
        P_MESSAGE := NULL;
        P_PAGE_PK := NULL;
        FORMS_APX.CHECK_ERROR(CNTNR_SEQ2_VALIDATION(P_SEARCH_XRAY_CNTNR, P_SEARCH_MANIFEST, P_SEARCH_CNTNR_SEQ));
        IF P_SEARCH_XRAY_CNTNR IS NOT NULL THEN
            -- CALL_LOV_XRAY_CNTNR: :GLOBAL.MFST_TYPE / CNTNR_SEQ / MFST_DT / MFST_NBR of the chosen row (R = ROWID)
            v_vc := cntnr_row(P_SEARCH_XRAY_CNTNR);
            IF v_vc.cntnr_seq IS NOT NULL AND in_block_where(v_vc.strg_loc_cd, P_MOSAFANEH) = 'Y' THEN
                P_PAGE_PK := FORMS_APX.ROWID_FROM_URL(P_SEARCH_XRAY_CNTNR);
            END IF;
        ELSE
            -- CNTNR_SEQ2.KEY-NEXT-ITEM: the manifest of the Popup LOV (R = ROWID of VSSL_MFSTS) + the sequence
            BEGIN
                SELECT * INTO v_vm FROM vssl_mfsts vm
                 WHERE vm.ROWID = CHARTOROWID(FORMS_APX.ROWID_FROM_URL(CNTNR_SEQ2_KEY_NEXT_ITEM.P_SEARCH_MANIFEST));
            EXCEPTION
                WHEN NO_DATA_FOUND OR VALUE_ERROR OR SYS_INVALID_ROWID THEN
                    v_vm := NULL;
            END;
            IF v_vm.mfst_nbr IS NOT NULL THEN
                P_PAGE_PK := find_container(v_vm.port_cd, v_vm.mfst_type, v_vm.mfst_nbr, v_vm.mfst_dt,
                                            P_SEARCH_CNTNR_SEQ, P_MOSAFANEH);
            END IF;
        END IF;
        IF P_PAGE_PK IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_not_found);
        END IF;
    END CNTNR_SEQ2_KEY_NEXT_ITEM;

    PROCEDURE VC_POST_QUERY (P_PAGE_PK           IN     VARCHAR2,
                             P_DCLTN_ISN         IN     NUMBER,
                             P_L_CNTT_CNTNR_TYPE    OUT VARCHAR2,
                             P_CNTNR_STATUS         OUT VARCHAR2,
                             P_MESSAGE           IN OUT VARCHAR2)
    IS
        v_vc   vssl_cntnrs%ROWTYPE := cntnr_row(P_PAGE_PK);
        v_type cntnr_types.cntnr_type%TYPE;
    BEGIN
        P_L_CNTT_CNTNR_TYPE := NULL;
        P_CNTNR_STATUS := get_cntnr_status(v_vc, P_DCLTN_ISN);
        IF v_vc.cntnr_type_cd IS NOT NULL THEN
            BEGIN
                SELECT ct.cntnr_type INTO v_type
                  FROM cntnr_types ct WHERE ct.cntnr_type_cd = v_vc.cntnr_type_cd;
                P_L_CNTT_CNTNR_TYPE := v_type;
            EXCEPTION
                WHEN NO_DATA_FOUND THEN
                    P_MESSAGE := CASE WHEN P_MESSAGE IS NOT NULL THEN P_MESSAGE || ' - ' END || c_msg_no_cntnr_type;
            END;
        END IF;
    END VC_POST_QUERY;

    -- =========================================================================
    -- DETAIL BLOCKS
    -- =========================================================================
    FUNCTION DECLARATION_STATUS_DESC (P_PORT_CD       IN NUMBER,
                                      P_DCLTN_ISN     IN NUMBER,
                                      P_DCLTN_TYPE_CD IN NUMBER)
       RETURN VARCHAR2
    IS
    BEGIN
        IF P_DCLTN_ISN IS NULL THEN
            RETURN NULL;
        END IF;
        RETURN get_dcltn_status_desc(P_DCLTN_TYPE_CD, get_org_dcltn_status(P_PORT_CD, P_DCLTN_ISN));
    END DECLARATION_STATUS_DESC;

    -- =========================================================================
    -- FUNCTIONS
    -- =========================================================================
    FUNCTION ADJ_FUNS (P_PAGE_PK   IN VARCHAR2,
                       P_MODULE_ID IN NUMBER)
       RETURN VARCHAR2
    IS
    BEGIN
        -- f345 Page Functions list: apex_string.split(P7505_ADJ_FUNS, ',') - allowed_functions keeps ':A:B:'
        RETURN TRIM(BOTH ',' FROM REPLACE(allowed_functions(cntnr_row(P_PAGE_PK)), ':', ','));
    END ADJ_FUNS;

    PROCEDURE CHECK_FUNCTION (FUNCTION_CODE  IN     VARCHAR2,
                              P_PAGE_PK      IN     VARCHAR2,
                              P_MODULE_ID    IN     NUMBER,
                              P_CONFIRM_TEXT    OUT VARCHAR2)
    IS
        v_code VARCHAR2(50) := UPPER(TRIM(FUNCTION_CODE));
        v_vc   vssl_cntnrs%ROWTYPE := cntnr_row(P_PAGE_PK);
    BEGIN
        IF v_code NOT IN ('SPSS7505F1', 'SPSS7505F2') THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_unknown_fun);
        END IF;
        IF v_vc.cntnr_seq IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_record);
        END IF;
        IF INSTR(allowed_functions(v_vc), ':' || v_code || ':') = 0 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_fun_disabled);
        END IF;
        P_CONFIRM_TEXT := NULL;                          -- Forms EXEC_FUNS asks no confirmation
    END CHECK_FUNCTION;

    PROCEDURE CALL_FUNCTION (FUNCTION_CODE IN     VARCHAR2,
                             P_PAGE_PK     IN     VARCHAR2,
                             P_MODULE_ID   IN     NUMBER,
                             P_CALL_URL       OUT VARCHAR2,
                             P_CALL_TARGET    OUT VARCHAR2)
    IS
        v_confirm VARCHAR2(4000);
    BEGIN
        CHECK_FUNCTION(FUNCTION_CODE, P_PAGE_PK, P_MODULE_ID, v_confirm);
        P_CALL_URL := NULL;
        P_CALL_TARGET := NULL;
        -- CALL_SPSS7505F1 (طباعة صورة الفحص بالأشعة) / CALL_SPSS7505F2 (طباعة نتيجة الفحص بالأشعة) build the parameter
        -- list of the reports (P_DCLTN_ISN, P_CNTNR_MRK, the container key, P_MFST_PORT_CD, P_ENTRY_DATE_TIME) and run
        -- nothing in the XML (TMPLT runs the report of SC_SYSTEM_OBJECTS 9239 / 9240); reports not converted (spec D8).
        FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_not_converted);
    END CALL_FUNCTION;

    -- =========================================================================
    -- PACKAGE VERSION   (SELECT SPSS7505.PKG_VERSION FROM dual;)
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
    -- -- APEX-DA: FORM.PRE-FORM SET_TAB_PAGE_PROPERTY CG$M_TAB_1_PAGE_1 / 2 -> server-side conditions on
    --    P7505_P_DCLTN_MODE (2 = export tab only, else import tab only).
    -- -- APEX-DA: WHEN-NEW-RECORD-INSTANCE / WHEN-NEW-ITEM-INSTANCE re-query of DCLTN_ITEMS / XRAY_IMG_BLK for the
    --    current detail row -> the grids show the rows of every declaration of the container (spec D4).
    -- -- APEX-DA: XRAY_IMG_BLK.POST-QUERY SHOW_IMAGE (READ_IMAGE_FILE of XRAY_IMAGE_PATH) and SHOW_PIC (CALL_FORM
    --    SPSS7506) -> image path / file name columns; the image itself needs a decision (spec D5).
END SPSS7505;
/
SHOW ERRORS
