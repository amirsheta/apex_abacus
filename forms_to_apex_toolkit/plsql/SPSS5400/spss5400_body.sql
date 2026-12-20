-- =============================================================================
-- Package body: SPSS5400   (matches spss5400_spec.sql - f345 standard)
-- Source form : SPSS5400.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 002 (2026-12-20)
-- Author      : Claude Code     Created: 2026-12-16
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK (the page commits; an error rolls the whole
--        correction back), parameters named after their binds without I_ / IO_ / O_; page items P<page>_X -> P_X;
--        inside SQL every parameter is qualified with its member name; identifiers <= 30 bytes; no BOOLEAN in SQL.
--        Values of a Popup LOV (port, agent) arrive as VARCHAR2 (never TO_NUMBER).
-- Layout: CONSTANTS -> PRIVATE HELPERS -> f345 HELPERS -> BLOCK SEA_DLVY_ORDERS -> BLOCK CRRCT_DATA -> FUNCTIONS
--         -> VERSION -> UI LOGIC (comments only).
-- Status: NOT COMPILED.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS5400
AS
    -- ACTIVITY.ADD_ACTIVITY(18, 7, 8, PKEY): object 18, subject 7 = delivery order, type 8 = number / date correction
    c_activity_object  CONSTANT NUMBER := 18;
    c_subject_order    CONSTANT NUMBER := 7;
    c_type_correction  CONSTANT NUMBER := 8;
    c_key_date_format  CONSTANT VARCHAR2(30) := 'YYYY/MM/DD HH24:MI:SS';   -- FORM.PRE-FORM NLS_DATE_FORMAT
    c_agent_user       CONSTANT NUMBER := 3;          -- :PARAMETER.P_USER_TYPE of a shipping agent
    c_transfer_voyage  CONSTANT VARCHAR2(1) := '3';   -- :PARAMETER.P_DO_ISS_LOC 3 = goods of a transfer voyage
    c_function_correct CONSTANT VARCHAR2(30) := 'CRRCT_DATA';

    -- Forms texts (verbatim)
    c_msg_no_port      CONSTANT VARCHAR2(200) := 'رمز جمرك غير موجود';
    c_msg_agent_none   CONSTANT VARCHAR2(200) := 'لا يوجد وكيل شحن بهذا الرقم';
    c_letter_intro     CONSTANT VARCHAR2(200) := 'لقد أدخلت بيانات المساندة الفنية التالية';
    c_letter_port      CONSTANT VARCHAR2(100) := 'جمرك الخطاب: ';
    c_letter_title     CONSTANT VARCHAR2(100) := 'جهة الخطاب: ';
    c_letter_nbr       CONSTANT VARCHAR2(100) := 'رقم الخطاب: ';
    c_letter_dt        CONSTANT VARCHAR2(100) := 'تاريخ الخطاب: ';
    c_letter_question  CONSTANT VARCHAR2(200) := 'هل ترغب في إجراء المساندة الفنية وفق هذه البيانات؟';
    -- APEX-only texts (Forms: silent end of the function) - review at UAT
    c_msg_done         CONSTANT VARCHAR2(200) := 'تم تصحيح بيانات إذن التسليم بنجاح';
    c_msg_number       CONSTANT VARCHAR2(200) := 'الرقم الصحيح للاذن يجب أن يكون رقماً';

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================

    -- ACTIVITY.ADD_ACTIVITY of CIC_LIB.pld -> ACTIVITY_DB with the f345 items (as SPSS5100)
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

    -- the open delivery order (P0_PAGE_PK) of the block (WHERE EXISTS an inward manifest, type 1); NULL row when none
    FUNCTION order_row (p_page_pk IN VARCHAR2) RETURN sea_dlvy_orders%ROWTYPE
    IS
        v_row sea_dlvy_orders%ROWTYPE;
    BEGIN
        IF p_page_pk IS NOT NULL THEN
            SELECT sdo.* INTO v_row FROM sea_dlvy_orders sdo
             WHERE sdo.ROWID = CHARTOROWID(FORMS_APX.ROWID_FROM_URL(p_page_pk))
               AND EXISTS (SELECT 1 FROM vssl_mfsts vm
                            WHERE vm.mfst_type = sdo.mfst_type AND vm.port_cd = sdo.mfst_port_cd
                              AND vm.mfst_nbr = sdo.mfst_nbr AND vm.mfst_dt = sdo.mfst_dt AND vm.mfst_type = 1);
        END IF;
        RETURN v_row;
    EXCEPTION
        WHEN NO_DATA_FOUND OR VALUE_ERROR OR SYS_INVALID_ROWID THEN
            RETURN v_row;
    END order_row;

    -- PKEY := PORT_CD || '!' || SHPG_AGNT_NBR || '!' || DO_NBR || '!' || DO_ISS_DT (PRE-FORM date format)
    FUNCTION order_key (p_sdo IN sea_dlvy_orders%ROWTYPE) RETURN VARCHAR2
    IS
    BEGIN
        RETURN p_sdo.port_cd || '!' || p_sdo.shpg_agnt_nbr || '!' || p_sdo.do_nbr || '!'
               || TO_CHAR(p_sdo.do_iss_dt, c_key_date_format);
    END order_key;

    -- PU EXEC_FUNS checks 18-408 (no declaration), 18-409 (EDI pending), 18-411 (a BL of the order is EDI pending)
    PROCEDURE check_correction (p_sdo IN sea_dlvy_orders%ROWTYPE)
    IS
        v_pending NUMBER;
    BEGIN
        IF p_sdo.dcltn_isn IS NULL AND p_sdo.stats_dcltn_isn IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(FORMS_APX.ARABIC_MESSAGE(18, 408));
        END IF;
        IF p_sdo.edi_sta_cd = 4 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(FORMS_APX.ARABIC_MESSAGE(18, 409));
        END IF;
        SELECT COUNT(1) INTO v_pending FROM dual
         WHERE EXISTS (SELECT 1 FROM sea_dlvy_items sdi, vssl_bls vb
                        WHERE sdi.port_cd = p_sdo.port_cd AND sdi.shpg_agnt_nbr = p_sdo.shpg_agnt_nbr
                          AND sdi.do_nbr = p_sdo.do_nbr AND sdi.do_iss_dt = p_sdo.do_iss_dt
                          AND sdi.mfst_port_cd = vb.port_cd AND sdi.mfst_type = vb.mfst_type
                          AND sdi.mfst_nbr = vb.mfst_nbr AND sdi.mfst_dt = vb.mfst_dt AND sdi.bl_seq = vb.bl_seq
                          AND vb.edi_sta_cd = 4);
        IF v_pending > 0 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(FORMS_APX.ARABIC_MESSAGE(18, 411));
        END IF;
    END check_correction;

    -- the correct number as typed (a Number Field, not a LOV value); NULL when it is not a number
    FUNCTION correct_number (p_text IN VARCHAR2) RETURN NUMBER
    IS
    BEGIN
        RETURN TO_NUMBER(TRIM(p_text));
    EXCEPTION
        WHEN VALUE_ERROR OR INVALID_NUMBER THEN
            RETURN NULL;
    END correct_number;

    -- =========================================================================
    -- f345 HELPERS
    -- =========================================================================
    PROCEDURE P0_PAGE_PK_CHECK (P_PAGE_PK IN OUT VARCHAR2)
    IS
        v_sdo sea_dlvy_orders%ROWTYPE;
    BEGIN
        IF P_PAGE_PK IS NULL THEN
            RETURN;
        END IF;
        P_PAGE_PK := FORMS_APX.ROWID_FROM_URL(P_PAGE_PK);
        v_sdo := order_row(P_PAGE_PK);
        IF v_sdo.do_nbr IS NULL THEN
            P_PAGE_PK := NULL;
        END IF;
    EXCEPTION
        WHEN OTHERS THEN   -- not a ROWID (ORA-01410)
            P_PAGE_PK := NULL;
    END P0_PAGE_PK_CHECK;

    -- =========================================================================
    -- BLOCK SEA_DLVY_ORDERS
    -- =========================================================================
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_DO_ISS_LOC         IN     VARCHAR2,
                                      P_CURR_PORT_CD       IN     NUMBER,
                                      V_USR_TYPE           IN     NUMBER,
                                      APP_P_SHPG_AGNT_NBR  IN     VARCHAR2,
                                      APP_P_BRKR_NBR       IN     VARCHAR2,
                                      P_PORT_CD               OUT VARCHAR2,
                                      P_PORT_NAME             OUT VARCHAR2,
                                      P_DO_ISS_LOC_CD         OUT VARCHAR2,
                                      P_SHPG_AGNT_NBR         OUT VARCHAR2,
                                      P_AGNT_ARBC_NAME        OUT VARCHAR2)
    IS
    BEGIN
        P_DO_ISS_LOC_CD := NVL(TRIM(P_DO_ISS_LOC), '1');          -- :DO_ISS_LOC_CD := :PARAMETER.P_DO_ISS_LOC
        P_PORT_CD := P_CURR_PORT_CD;                               -- FILL_PORT_FLDS
        SELECT MIN(sdp.port_name) INTO WHEN_NEW_FORM_INSTANCE.P_PORT_NAME FROM sd_ports sdp
         WHERE sdp.port_cd = WHEN_NEW_FORM_INSTANCE.P_CURR_PORT_CD;
        IF V_USR_TYPE = c_agent_user AND APP_P_BRKR_NBR IS NULL AND APP_P_SHPG_AGNT_NBR IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(FORMS_APX.ARABIC_MESSAGE(18, 70));    -- Forms: EXIT_FORM
        ELSIF V_USR_TYPE = c_agent_user AND APP_P_SHPG_AGNT_NBR IS NOT NULL THEN
            P_SHPG_AGNT_NBR := APP_P_SHPG_AGNT_NBR;
            SELECT MIN(shag.agnt_arbc_name) INTO WHEN_NEW_FORM_INSTANCE.P_AGNT_ARBC_NAME FROM shpg_agnts shag
             WHERE shag.shpg_agnt_nbr = TRIM(WHEN_NEW_FORM_INSTANCE.APP_P_SHPG_AGNT_NBR);
        END IF;
    END WHEN_NEW_FORM_INSTANCE;

    PROCEDURE POST_QUERY (P_PAGE_PK         IN     VARCHAR2,
                          P_DO_ISS_LOC      IN     VARCHAR2,
                          P_PORT_NAME          OUT VARCHAR2,
                          P_AGNT_ARBC_NAME     OUT VARCHAR2,
                          P_VSSL_PORT_NAME     OUT VARCHAR2,
                          P_UB_VYG_NBR         OUT VARCHAR2,
                          P_UB_VYG_DT          OUT VARCHAR2,
                          P_VYG_ARVL_DT        OUT VARCHAR2,
                          P_VYG_UNLD_DT        OUT VARCHAR2,
                          P_VM_SHIP_CD         OUT VARCHAR2,
                          P_VSSL_ARBC_NAME     OUT VARCHAR2,
                          P_VM_VYG_NBR         OUT VARCHAR2,
                          P_VM_ARRVL_DT        OUT VARCHAR2,
                          P_VM_UNLD_DT         OUT VARCHAR2,
                          P_OWNER_NAME         OUT VARCHAR2,
                          P_DCLTN_NBR          OUT VARCHAR2,
                          P_DCLTN_DT           OUT VARCHAR2,
                          P_DCLTN_STA_CD       OUT VARCHAR2,
                          P_DCLTN_STA_DESC     OUT VARCHAR2,
                          P_LIC_NBR            OUT VARCHAR2,
                          P_BRKR_NAME          OUT VARCHAR2)
    IS
        v_sdo sea_dlvy_orders%ROWTYPE := order_row(P_PAGE_PK);
    BEGIN
        IF v_sdo.do_nbr IS NULL THEN
            RETURN;
        END IF;
        SELECT MIN(sdp.port_name) INTO POST_QUERY.P_PORT_NAME FROM sd_ports sdp WHERE sdp.port_cd = v_sdo.port_cd;     -- SD2
        SELECT MIN(shag.agnt_arbc_name) INTO POST_QUERY.P_AGNT_ARBC_NAME FROM shpg_agnts shag                         -- SDO_S
         WHERE shag.shpg_agnt_nbr = v_sdo.shpg_agnt_nbr;
        IF v_sdo.vyg_mfst_nbr IS NOT NULL THEN                                                                    -- SDO_T
            FOR t IN (SELECT tvm.vyg_nbr, tvm.vyg_dt, stl.vyg_arvl_dt, stl.vyg_unld_dt
                        FROM shpmts_trnfr_mfsts tvm, shpmts_trnfr_letrs stl
                       WHERE tvm.srce_port_cd = v_sdo.mfst_port_cd AND tvm.vyg_mfst_nbr = v_sdo.vyg_mfst_nbr
                         AND tvm.vyg_mfst_dt = v_sdo.vyg_mfst_dt AND stl.srce_port_cd (+) = tvm.srce_port_cd
                         AND stl.vyg_nbr (+) = tvm.vyg_nbr AND stl.vyg_dt (+) = tvm.vyg_dt) LOOP
                IF NVL(TRIM(P_DO_ISS_LOC), '1') = c_transfer_voyage THEN   -- POST-QUERY: UB_VYG_* only for P_DO_ISS_LOC 3
                    P_UB_VYG_NBR := t.vyg_nbr;
                    P_UB_VYG_DT := FORMS_APX.HIJRI_TEXT(t.vyg_dt);
                END IF;
                P_VYG_ARVL_DT := FORMS_APX.HIJRI_TEXT(t.vyg_arvl_dt);
                P_VYG_UNLD_DT := FORMS_APX.HIJRI_TEXT(t.vyg_unld_dt);
            END LOOP;
        END IF;
        FOR m IN (SELECT vm.ship_cd, vm.vyg_nbr, vm.arrvl_dt, vm.unld_dt, sdp.port_name, shp.vssl_arbc_name     -- SDO_V
                    FROM vssl_mfsts vm, sd_ports sdp, ships shp
                   WHERE vm.port_cd = v_sdo.mfst_port_cd AND vm.mfst_type = v_sdo.mfst_type AND vm.mfst_nbr = v_sdo.mfst_nbr
                     AND vm.mfst_dt = v_sdo.mfst_dt AND sdp.port_cd (+) = vm.port_cd
                     AND shp.port_cd (+) = vm.port_cd AND shp.ship_cd (+) = vm.ship_cd) LOOP
            P_VM_SHIP_CD := m.ship_cd;
            P_VM_VYG_NBR := m.vyg_nbr;
            P_VM_ARRVL_DT := FORMS_APX.HIJRI_TEXT(m.arrvl_dt);
            P_VM_UNLD_DT := FORMS_APX.HIJRI_TEXT(m.unld_dt);
            P_VSSL_PORT_NAME := m.port_name;
            P_VSSL_ARBC_NAME := m.vssl_arbc_name;
        END LOOP;
        SELECT MIN(bo.owner_name) INTO POST_QUERY.P_OWNER_NAME FROM bl_owners bo                                        -- SDO_B
         WHERE bo.port_cd = v_sdo.mfst_port_cd AND bo.mfst_type = v_sdo.mfst_type AND bo.mfst_nbr = v_sdo.mfst_nbr
           AND bo.mfst_dt = v_sdo.mfst_dt AND bo.owner_nbr = v_sdo.owner_nbr;
        IF v_sdo.dcltn_isn IS NOT NULL THEN                                                                       -- SDO_D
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
    END POST_QUERY;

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
        IF sea_shpmt.chk_agnt_is_actv(TRIM(P_SHPG_AGNT_NBR), v_error, v_edi) = 0 THEN   -- KEY-NEXT-ITEM
            RETURN v_error;
        END IF;
        RETURN NULL;
    END SHPG_AGNT_NBR_VALIDATION;

    FUNCTION DO_NBR_VALIDATION (P_PORT_CD       IN VARCHAR2,
                                P_SHPG_AGNT_NBR IN VARCHAR2,
                                P_DO_NBR        IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_cnt NUMBER;
    BEGIN
        IF P_DO_NBR IS NULL THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 560);
        END IF;
        SELECT COUNT(sdo.do_nbr) INTO v_cnt FROM sea_dlvy_orders sdo
         WHERE sdo.port_cd = TRIM(DO_NBR_VALIDATION.P_PORT_CD) AND sdo.do_nbr = TRIM(DO_NBR_VALIDATION.P_DO_NBR)
           AND sdo.shpg_agnt_nbr = TRIM(DO_NBR_VALIDATION.P_SHPG_AGNT_NBR);
        RETURN CASE WHEN v_cnt = 0 THEN FORMS_APX.ARABIC_MESSAGE(18, 171) END;
    END DO_NBR_VALIDATION;

    PROCEDURE DO_KEY_WHEN_VALIDATE_ITEM (P_PORT_CD       IN     VARCHAR2,
                                         P_SHPG_AGNT_NBR IN     VARCHAR2,
                                         P_DO_NBR        IN     VARCHAR2,
                                         P_DO_ISS_DT        OUT VARCHAR2,
                                         P_DO_EXISTS        OUT VARCHAR2,
                                         P_FOUND_ROW_ID     OUT VARCHAR2)
    IS
        v_cnt NUMBER;
        v_dt  DATE;
        v_row VARCHAR2(30);
    BEGIN
        P_DO_EXISTS := 'N';
        IF P_PORT_CD IS NULL OR P_SHPG_AGNT_NBR IS NULL OR P_DO_NBR IS NULL THEN
            RETURN;
        END IF;
        SELECT COUNT(*), MIN(sdo.do_iss_dt), MIN(ROWIDTOCHAR(sdo.ROWID)) INTO v_cnt, v_dt, v_row FROM sea_dlvy_orders sdo
         WHERE sdo.port_cd = TRIM(DO_KEY_WHEN_VALIDATE_ITEM.P_PORT_CD) AND sdo.do_nbr = TRIM(DO_KEY_WHEN_VALIDATE_ITEM.P_DO_NBR)
           AND sdo.shpg_agnt_nbr = TRIM(DO_KEY_WHEN_VALIDATE_ITEM.P_SHPG_AGNT_NBR);
        IF v_cnt > 1 THEN
            P_DO_EXISTS := 'M';                                   -- CALL_DO_LOV: the list of the orders (page 540001)
        ELSIF v_cnt = 1 THEN
            P_DO_ISS_DT := FORMS_APX.HIJRI_TEXT(v_dt);
            IF order_row(v_row).do_nbr IS NOT NULL THEN           -- EXECUTE_QUERY with the block WHERE (manifest type 1)
                P_FOUND_ROW_ID := v_row;
                P_DO_EXISTS := 'Y';
            END IF;
        END IF;
    END DO_KEY_WHEN_VALIDATE_ITEM;

    -- =========================================================================
    -- BLOCK CRRCT_DATA
    -- =========================================================================
    FUNCTION CRRCT_DO_DT_VALIDATION (P_CRRCT_DO_DT IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        IF P_CRRCT_DO_DT IS NULL THEN
            RETURN NULL;
        END IF;
        RETURN FORMS_APX.HIJRI_DATE_ERROR(P_CRRCT_DO_DT);
    END CRRCT_DO_DT_VALIDATION;

    -- =========================================================================
    -- FUNCTIONS (PU EXEC_FUNS)
    -- =========================================================================
    PROCEDURE CHECK_FUNCTION (FUNCTION_CODE      IN     VARCHAR2,
                              P_PAGE_PK          IN     VARCHAR2,
                              P_CRRCT_DO_NBR     IN     VARCHAR2,
                              P_CRRCT_DO_DT      IN     VARCHAR2,
                              P_FUNCTION_PENDING    OUT VARCHAR2)
    IS
        v_sdo sea_dlvy_orders%ROWTYPE;
    BEGIN
        P_FUNCTION_PENDING := 'N';
        IF NVL(FUNCTION_CODE, '-') <> c_function_correct THEN
            RETURN;
        END IF;
        v_sdo := order_row(P_PAGE_PK);
        IF v_sdo.do_nbr IS NULL OR P_CRRCT_DO_NBR IS NULL OR P_CRRCT_DO_DT IS NULL THEN
            RETURN;                                               -- Forms: RETURN (nothing happens)
        END IF;
        IF correct_number(P_CRRCT_DO_NBR) IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_number);
        END IF;
        FORMS_APX.CHECK_ERROR(FORMS_APX.HIJRI_DATE_ERROR(P_CRRCT_DO_DT));
        check_correction(v_sdo);
        P_FUNCTION_PENDING := FUNCTION_CODE;                      -- CALL_FORM('SUPPORT_ENTRY') next
    END CHECK_FUNCTION;

    PROCEDURE LETTER_CONFIRM_TEXT (FUNCTION_CODE    IN     VARCHAR2,
                                   G_PORT_CD        IN     VARCHAR2,
                                   G_SUPP_TITLE_CD  IN     VARCHAR2,
                                   G_LETTER_NBR     IN     VARCHAR2,
                                   G_LETTER_DT      IN     VARCHAR2,
                                   P_CONFIRM_TEXT      OUT VARCHAR2)
    IS
        v_port_name  sd_ports.port_name%TYPE;
        v_title_name supp_titles.supp_title_nm%TYPE;
    BEGIN
        IF NVL(FUNCTION_CODE, '-') <> c_function_correct OR G_LETTER_NBR IS NULL THEN
            RETURN;                                               -- :GLOBAL.LETTER_NBR IS NULL: FORM_TRIGGER_FAILURE
        END IF;
        SELECT MIN(sdp.port_name) INTO v_port_name FROM sd_ports sdp
         WHERE sdp.port_cd = TRIM(LETTER_CONFIRM_TEXT.G_PORT_CD);
        SELECT MIN(st.supp_title_nm) INTO v_title_name FROM supp_titles st
         WHERE st.supp_title_cd = TRIM(LETTER_CONFIRM_TEXT.G_SUPP_TITLE_CD);
        P_CONFIRM_TEXT := c_letter_intro || CHR(10)
                       || c_letter_port || v_port_name || CHR(10)
                       || c_letter_title || v_title_name || CHR(10)
                       || c_letter_nbr || G_LETTER_NBR || CHR(10)
                       || c_letter_dt || G_LETTER_DT || CHR(10)
                       || c_letter_question;
    END LETTER_CONFIRM_TEXT;

    PROCEDURE EXEC_FUNS (FUNCTION_CODE     IN     VARCHAR2,
                         P_PAGE_PK         IN OUT VARCHAR2,
                         P_CRRCT_DO_NBR    IN OUT VARCHAR2,
                         P_CRRCT_DO_DT     IN OUT VARCHAR2,
                         G_PORT_CD         IN     VARCHAR2,
                         G_SUPP_TITLE_CD   IN     VARCHAR2,
                         G_LETTER_NBR      IN     VARCHAR2,
                         G_LETTER_DT       IN     VARCHAR2,
                         P_CURR_PORT_CD    IN     NUMBER,
                         SSO_APP_USER      IN     VARCHAR2,
                         P_GLOBAL_V_WS_ID  IN     VARCHAR2,
                         P_MESSAGE            OUT VARCHAR2)
    IS
        v_sdo     sea_dlvy_orders%ROWTYPE;
        v_new_nbr NUMBER;
        v_new_dt  DATE;
        v_status  NUMBER;                                         -- DCLTN_STATUS (NULL without a declaration)
        v_row_id  VARCHAR2(30);
    BEGIN
        IF NVL(FUNCTION_CODE, '-') <> c_function_correct THEN
            RETURN;
        END IF;
        v_sdo := order_row(P_PAGE_PK);
        IF v_sdo.do_nbr IS NULL OR P_CRRCT_DO_NBR IS NULL OR P_CRRCT_DO_DT IS NULL OR G_LETTER_NBR IS NULL THEN
            RETURN;
        END IF;
        check_correction(v_sdo);                                  -- again on submit (the data may have changed)
        v_new_nbr := correct_number(P_CRRCT_DO_NBR);
        v_new_dt := FORMS_APX.HIJRI_TEXT_TO_DATE(P_CRRCT_DO_DT);
        IF v_new_nbr IS NULL OR v_new_dt IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(FORMS_APX.ARABIC_MESSAGE(18, 162));
        END IF;
        db_journal.journaling_on(G_PORT_CD, G_SUPP_TITLE_CD, G_LETTER_NBR,   -- LOV values, never TO_NUMBER (as IMPR1110)
                                 FORMS_APX.HIJRI_TEXT_TO_DATE(G_LETTER_DT));
        BEGIN
            IF v_sdo.dcltn_isn IS NOT NULL THEN
                SELECT dc.dcltn_sta_cd INTO v_status FROM declarations dc
                 WHERE dc.port_cd = v_sdo.port_cd AND dc.dcltn_isn = v_sdo.dcltn_isn;
                IF v_status <> 9 THEN
                    UPDATE declarations dc SET dc.dcltn_sta_cd = 14
                     WHERE dc.port_cd = v_sdo.port_cd AND dc.dcltn_isn = v_sdo.dcltn_isn;
                END IF;
            END IF;
            db_journal.set_oldkey(order_key(v_sdo));
            INSERT INTO sea_dlvy_orders
                   (port_cd, shpg_agnt_nbr, do_nbr, do_iss_dt, owner_nbr, mfst_type, mfst_nbr, mfst_dt, mfst_port_cd,
                    do_sta_cd, do_iss_loc_cd, clrnc_dt, dcltn_isn, impr_nbr, vyg_mfst_nbr, vyg_mfst_dt, stats_dcltn_isn,
                    last_dcltn_isn, port_cntrctr_cd, dschrg_area_cd)
            SELECT sdo.port_cd, sdo.shpg_agnt_nbr, v_new_nbr, v_new_dt, sdo.owner_nbr, sdo.mfst_type, sdo.mfst_nbr,
                   sdo.mfst_dt, sdo.mfst_port_cd, sdo.do_sta_cd, sdo.do_iss_loc_cd, sdo.clrnc_dt, sdo.dcltn_isn,
                   sdo.impr_nbr, sdo.vyg_mfst_nbr, sdo.vyg_mfst_dt, sdo.stats_dcltn_isn, sdo.last_dcltn_isn,
                   sdo.port_cntrctr_cd, sdo.dschrg_area_cd
              FROM sea_dlvy_orders sdo
             WHERE sdo.port_cd = v_sdo.port_cd AND sdo.shpg_agnt_nbr = v_sdo.shpg_agnt_nbr
               AND sdo.do_nbr = v_sdo.do_nbr AND sdo.do_iss_dt = v_sdo.do_iss_dt;
            INSERT INTO sea_dlvy_items
                   (port_cd, shpg_agnt_nbr, do_nbr, do_iss_dt, prcsd_item_seq, mfst_port_cd, mfst_type, mfst_nbr, mfst_dt,
                    bl_seq, item_seq, dlvrd_qty, dlvrd_wt, exit_req_nbr, exit_req_dt, out_item_seq)
            SELECT sdi.port_cd, sdi.shpg_agnt_nbr, v_new_nbr, v_new_dt, sdi.prcsd_item_seq, sdi.mfst_port_cd, sdi.mfst_type,
                   sdi.mfst_nbr, sdi.mfst_dt, sdi.bl_seq, sdi.item_seq, sdi.dlvrd_qty, sdi.dlvrd_wt, sdi.exit_req_nbr,
                   sdi.exit_req_dt, sdi.out_item_seq
              FROM sea_dlvy_items sdi
             WHERE sdi.port_cd = v_sdo.port_cd AND sdi.shpg_agnt_nbr = v_sdo.shpg_agnt_nbr
               AND sdi.do_nbr = v_sdo.do_nbr AND sdi.do_iss_dt = v_sdo.do_iss_dt;
            UPDATE dcltn_gate_trans dgt SET dgt.sea_dlvy_nbr = v_new_nbr, dgt.sea_dlvy_dt = v_new_dt
             WHERE dgt.port_cd = v_sdo.port_cd AND dgt.sea_shpg_agnt_nbr = v_sdo.shpg_agnt_nbr
               AND dgt.sea_dlvy_nbr = v_sdo.do_nbr AND dgt.sea_dlvy_dt = v_sdo.do_iss_dt;
            UPDATE dcltn_dlvy_strgs dds SET dds.sea_dlvy_nbr = v_new_nbr, dds.sea_dlvy_dt = v_new_dt
             WHERE dds.port_cd = v_sdo.port_cd AND dds.sea_shpg_agnt_nbr = v_sdo.shpg_agnt_nbr
               AND dds.sea_dlvy_nbr = v_sdo.do_nbr AND dds.sea_dlvy_dt = v_sdo.do_iss_dt;
            IF v_sdo.edi_account_id IS NOT NULL THEN
                sea_shpmt.enable_deoame;
            END IF;
            UPDATE sea_dlvy_orders sdo
               SET sdo.do_sta_cd = 5, sdo.last_dcltn_isn = sdo.dcltn_isn, sdo.dcltn_isn = NULL,
                   sdo.new_do_nbr = v_new_nbr, sdo.new_do_iss_dt = v_new_dt
             WHERE sdo.port_cd = v_sdo.port_cd AND sdo.shpg_agnt_nbr = v_sdo.shpg_agnt_nbr
               AND sdo.do_nbr = v_sdo.do_nbr AND sdo.do_iss_dt = v_sdo.do_iss_dt;
            sea_shpmt.disable_deoame;
            DELETE FROM sea_dlvy_items sdi
             WHERE sdi.port_cd = v_sdo.port_cd AND sdi.shpg_agnt_nbr = v_sdo.shpg_agnt_nbr
               AND sdi.do_nbr = v_sdo.do_nbr AND sdi.do_iss_dt = v_sdo.do_iss_dt;
            IF v_status <> 9 THEN
                UPDATE declarations dc SET dc.dcltn_sta_cd = v_status
                 WHERE dc.port_cd = v_sdo.port_cd AND dc.dcltn_isn = v_sdo.dcltn_isn;
            END IF;
            add_activity(c_subject_order, c_type_correction, order_key(v_sdo), P_CURR_PORT_CD, SSO_APP_USER,
                         P_GLOBAL_V_WS_ID);
            SELECT MIN(ROWIDTOCHAR(sdo.ROWID)) INTO v_row_id FROM sea_dlvy_orders sdo
             WHERE sdo.port_cd = v_sdo.port_cd AND sdo.shpg_agnt_nbr = v_sdo.shpg_agnt_nbr
               AND sdo.do_nbr = v_new_nbr AND sdo.do_iss_dt = v_new_dt;
            db_journal.journaling_off;
        EXCEPTION
            WHEN OTHERS THEN                                      -- Forms: 18-162, ROLLBACK, status back, journaling off
                BEGIN
                    sea_shpmt.disable_deoame;
                    db_journal.journaling_off;
                EXCEPTION
                    WHEN OTHERS THEN
                        NULL;
                END;
                FORMS_APX.FORM_TRIGGER_FAILURE(FORMS_APX.ARABIC_MESSAGE(18, 162) || ' (' || SQLERRM || ')');
        END;
        P_PAGE_PK := v_row_id;                                    -- EXECUTE_QUERY of the corrected order
        P_CRRCT_DO_NBR := NULL;
        P_CRRCT_DO_DT := NULL;
        P_MESSAGE := c_msg_done;
    END EXEC_FUNS;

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
    -- UI LOGIC (comments only)
    -- =========================================================================
    -- APEX-DA: PORT_CD / SHPG_AGNT_NBR / DO_NBR / DO_ISS_DT keys locked once an order is open (Insert Allowed only).
    -- APEX-DA: PORT_CD locked when P_CURR_PORT_CD <> 99, SHPG_AGNT_NBR locked for an agent user (MAKE_FIELD_ENTRABLE).
    -- APEX-DA: tab page CG$TAB_PAGE_1 shown only for P_DO_ISS_LOC 3 (SET_TAB_PAGE_PROPERTY VISIBLE).
    -- APEX-DA: DO_LOV_BUT = page 0 SEARCH (search page 540001); KEY-F9 = the functions drawer of page 0.
END SPSS5400;
/
SHOW ERRORS
