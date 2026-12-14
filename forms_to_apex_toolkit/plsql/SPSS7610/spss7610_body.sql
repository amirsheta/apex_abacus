-- =============================================================================
-- Package body: SPSS7610   (matches spss7610_spec.sql - f345 standard)
-- Source form : SPSS7610.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 002
-- Author      : Claude Code     Created: 2026-12-09
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK, parameters named after their binds without
--        I_ / IO_ / O_; inside SQL every parameter is qualified with its member name; identifiers <= 30 bytes;
--        no BOOLEAN in SQL.
-- Layout: CONSTANTS -> PRIVATE HELPERS -> f345 HELPERS -> BLOCK PC_VSL_PRE_ARVLS -> BLOCK PC_VSL_APRVLS -> FUNCTIONS
--         -> VERSION -> UI LOGIC (comments only).
-- Status: NOT COMPILED.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS7610
AS
    c_function_code     CONSTANT VARCHAR2(30) := 'APPROV_PC_VSL_OPRTN';   -- SC_SYSTEM_OBJECTS 10050
    -- Forms texts (CIC_AMSG Arabic text of MSGGETTEXT 13, POST-QUERY)
    c_msg_no_port       CONSTANT VARCHAR2(200) := 'هذا اسم الجمرك غير موجود';
    -- APEX-only texts - review at UAT
    c_msg_no_record     CONSTANT VARCHAR2(200) := 'لا توجد بيانات سفينة معروضة، ابحث عن السفينة أولاً';
    c_msg_unknown_fun   CONSTANT VARCHAR2(200) := 'خطأ داخلي في أكواد الوظائف - إتصل بالمساندة الفنية';
    c_msg_query_only    CONSTANT VARCHAR2(200) := 'اختر وظيفة الموافقة على بدء العمليات على السفينة أولاً';
    c_msg_delete        CONSTANT VARCHAR2(200) := 'لا يسمح بحذف الموافقة';

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================
    FUNCTION pre_arrival (p_page_pk IN VARCHAR2) RETURN pc_vsl_pre_arvls%ROWTYPE
    IS
        v_row pc_vsl_pre_arvls%ROWTYPE;
    BEGIN
        IF p_page_pk IS NULL THEN
            RETURN v_row;
        END IF;
        SELECT * INTO v_row FROM pc_vsl_pre_arvls pvpr WHERE pvpr.ROWID = CHARTOROWID(pre_arrival.p_page_pk);
        RETURN v_row;
    EXCEPTION
        WHEN NO_DATA_FOUND OR VALUE_ERROR OR SYS_INVALID_ROWID THEN
            RETURN v_row;
    END pre_arrival;

    -- =========================================================================
    -- f345 HELPERS
    -- =========================================================================
    PROCEDURE P0_PAGE_PK_CHECK (P_PAGE_PK IN OUT VARCHAR2)
    IS
        v_count NUMBER;
    BEGIN
        IF P_PAGE_PK IS NOT NULL THEN
            SELECT COUNT(*) INTO v_count FROM pc_vsl_pre_arvls pvpr
             WHERE pvpr.ROWID = CHARTOROWID(FORMS_APX.ROWID_FROM_URL(P0_PAGE_PK_CHECK.P_PAGE_PK));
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
    -- BLOCK PC_VSL_PRE_ARVLS
    -- =========================================================================
    PROCEDURE POST_QUERY (P_PAGE_PK                IN     VARCHAR2,
                          P_SDP_PORT_NAME             OUT VARCHAR2,
                          P_PVI_VSSL_NATIONALITY      OUT VARCHAR2,
                          P_PVI_VSSL_ENG_NAME         OUT VARCHAR2,
                          P_PVI_VSSL_ARB_NAME         OUT VARCHAR2,
                          P_PVI_VSSL_TYPE             OUT VARCHAR2,
                          P_PVI_OWNER_TENANT          OUT VARCHAR2,
                          P_PVI_LENGTH_OVERALL        OUT VARCHAR2,
                          P_PVI_MAX_DRAFT             OUT VARCHAR2,
                          P_PVI_GROSS_REG_TNAGE       OUT VARCHAR2,
                          P_PVI_NET_REG_TNAGE         OUT VARCHAR2,
                          P_PVI_DEAD_WT_TNAGE         OUT VARCHAR2,
                          P_PVI_SECURITY_LVL          OUT VARCHAR2,
                          P_PVI_NO_OF_HATCHES         OUT VARCHAR2,
                          P_PVI_HATCH_DISTRIBUTION    OUT VARCHAR2,
                          P_MESSAGE                   OUT VARCHAR2)
    IS
        v_pvpr pc_vsl_pre_arvls%ROWTYPE := pre_arrival(P_PAGE_PK);
    BEGIN
        IF v_pvpr.port_cd IS NULL THEN
            RETURN;
        END IF;
        -- CGFK$QRY_PC_VSL_PRE_ARVLS_PVPR (NO_DATA_FOUND -> MSGGETTEXT 13, the record stays shown)
        BEGIN
            SELECT sdp.port_name INTO POST_QUERY.P_SDP_PORT_NAME FROM sd_ports sdp WHERE sdp.port_cd = v_pvpr.port_cd;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                P_MESSAGE := c_msg_no_port;
        END;
        -- SUGGESTION: Forms fills the PVI_* items only through the LOV CGFK$PC_VSL_PRE_ARVLS_PVI_VSSL (never in this
        -- query-only form, so they stay empty). Here they are read from PC_VSL_INFO by VSSL_IMO_NO - spec D2.
        BEGIN
            SELECT pvi.vssl_nationality, pvi.vssl_eng_name, pvi.vssl_arb_name, pvi.vssl_type, pvi.owner_tenant,
                   TO_CHAR(pvi.length_overall), TO_CHAR(pvi.max_draft), TO_CHAR(pvi.gross_reg_tnage),
                   TO_CHAR(pvi.net_reg_tnage), TO_CHAR(pvi.dead_wt_tnage), TO_CHAR(pvi.security_lvl),
                   TO_CHAR(pvi.no_of_hatches), pvi.hatch_distribution
              INTO POST_QUERY.P_PVI_VSSL_NATIONALITY, POST_QUERY.P_PVI_VSSL_ENG_NAME, POST_QUERY.P_PVI_VSSL_ARB_NAME, POST_QUERY.P_PVI_VSSL_TYPE, POST_QUERY.P_PVI_OWNER_TENANT,
                   POST_QUERY.P_PVI_LENGTH_OVERALL, POST_QUERY.P_PVI_MAX_DRAFT, POST_QUERY.P_PVI_GROSS_REG_TNAGE, POST_QUERY.P_PVI_NET_REG_TNAGE,
                   POST_QUERY.P_PVI_DEAD_WT_TNAGE, POST_QUERY.P_PVI_SECURITY_LVL, POST_QUERY.P_PVI_NO_OF_HATCHES, POST_QUERY.P_PVI_HATCH_DISTRIBUTION
              FROM pc_vsl_info pvi
             WHERE pvi.vssl_imo_no = v_pvpr.vssl_imo_no
               AND ROWNUM = 1;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                NULL;
        END;
    END POST_QUERY;

    -- =========================================================================
    -- BLOCK PC_VSL_APRVLS
    -- =========================================================================
    PROCEDURE PC_VSL_APRVLS_SAVE_ROW (APEX$ROW_STATUS  IN VARCHAR2,
                                      ROW_ID           IN VARCHAR2,
                                      P_PAGE_PK        IN VARCHAR2,
                                      P_APPROVAL_MODE  IN VARCHAR2,
                                      GOVR_AGENCY_NAME IN VARCHAR2,
                                      START_ACT_RQST   IN VARCHAR2,
                                      REMARK           IN VARCHAR2)
    IS
        v_pvpr   pc_vsl_pre_arvls%ROWTYPE := pre_arrival(P_PAGE_PK);
        v_row    VARCHAR2(30) := ROW_ID;
        v_agency VARCHAR2(100) := GOVR_AGENCY_NAME;
        v_rqst   VARCHAR2(3) := START_ACT_RQST;
        v_remark VARCHAR2(100) := REMARK;
    BEGIN
        IF NVL(P_APPROVAL_MODE, 'N') <> 'Y' THEN   -- WHEN-NEW-FORM-INSTANCE / POST-INSERT / POST-UPDATE: query only
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_query_only);
        END IF;
        IF v_pvpr.port_cd IS NULL THEN             -- PreventMasterlessOperations (relation CGFK$PCA_PVPR_FK)
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_record);
        END IF;
        IF APEX$ROW_STATUS = 'C' THEN
            -- relation CGFK$PCA_PVPR_FK copies PORT_CD / DOC_REF_NO of the master; PCA_PK -> Text Message
            INSERT INTO pc_vsl_aprvls (port_cd, doc_ref_no, govr_agency_name, start_act_rqst, remark)
            VALUES (v_pvpr.port_cd, v_pvpr.doc_ref_no, v_agency, NVL(v_rqst, 'APR'), v_remark);
        ELSIF APEX$ROW_STATUS = 'U' THEN
            UPDATE pc_vsl_aprvls pca
               SET pca.govr_agency_name = v_agency, pca.start_act_rqst = v_rqst, pca.remark = v_remark
             WHERE pca.ROWID = CHARTOROWID(v_row);
        ELSIF APEX$ROW_STATUS = 'D' THEN           -- block has no delete allowed
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_delete);
        END IF;
        -- SUGGESTION: the EDI message edi_trg.database_xml_create (3, 'PCS_MSG.CAPSAVAme', 'DBStartActVsl', ...) with
        -- the approval values is in PC_VSL_PRE_ARVLS.POST-INSERT / POST-UPDATE; that block is query only, so Forms never
        -- sends it. Not called here (behaviour kept) - spec D1.
    END PC_VSL_APRVLS_SAVE_ROW;

    -- =========================================================================
    -- FUNCTIONS
    -- =========================================================================
    FUNCTION ADJ_FUNS (P_PAGE_PK   IN VARCHAR2,
                       P_MODULE_ID IN NUMBER)
       RETURN VARCHAR2
    IS
    BEGIN
        IF pre_arrival(P_PAGE_PK).port_cd IS NULL THEN
            RETURN NULL;                                -- no record: no function
        END IF;
        RETURN c_function_code;                         -- PU ADJ_FUNS is NULL: the function is always enabled
                                                        -- (f345 Page Functions list splits by ',')
    END ADJ_FUNS;

    PROCEDURE CHECK_FUNCTION (FUNCTION_CODE  IN     VARCHAR2,
                              P_PAGE_PK      IN     VARCHAR2,
                              P_MODULE_ID    IN     NUMBER,
                              P_CONFIRM_TEXT    OUT VARCHAR2)
    IS
    BEGIN
        IF UPPER(TRIM(FUNCTION_CODE)) <> c_function_code THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_unknown_fun);
        END IF;
        IF pre_arrival(P_PAGE_PK).port_cd IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_record);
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
        -- EXEC_FUNS: SET_BLOCK_PROPERTY PC_VSL_APRVLS update / insert allowed TRUE -> the page again with the
        -- approval grid editable (Per Request item: after SAVE it is query only again, as POST-INSERT / POST-UPDATE)
        P_CALL_URL := APEX_PAGE.GET_URL(p_page => 7610, p_items => 'P7610_APPROVAL_MODE', p_values => 'Y');
        P_CALL_TARGET := 'PAGE';
    END CALL_FUNCTION;

    -- =========================================================================
    -- PACKAGE VERSION   (SELECT SPSS7610.PKG_VERSION FROM dual;)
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
    -- -- APEX-DA: CGLY$CANVAS_MANAGEMENT / WHEN-TAB-PAGE-CHANGED -> Tabs Containers CG_TAB_1 / CG_M_TAB_1.
    -- -- APEX-DA: VSSL_STATUS_CD2 buttons (GO_ITEM + LIST_VALUES on items not on any canvas) -> not converted (D5).
    -- -- APEX-DA: PC_VSL_DOCS.B1 / PC_VSL_CLRNC_CRTFCTS.B1 HOST('explorer.exe ' || path || file) -> path and file
    --    name shown in the grid; opening a client file needs a decision (D3).
    -- -- APEX-DA: PORT_CD.KEY-LISTVAL / B1 (CALL_FORM REP_LOV_SD_PORTS) only in enter-query -> the search page 761001.
END SPSS7610;
/
SHOW ERRORS
