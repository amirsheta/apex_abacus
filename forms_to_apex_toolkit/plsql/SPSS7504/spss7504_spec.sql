-- =============================================================================
-- Package     : SPSS7504             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS7504.fmb (Oracle Forms 12c, Designer module) - choose the containers of a declaration that are
--               inspected by X-ray (اختيار الحاويات المطلوب فحصها بالأشعة), manual / live-means inspection after or
--               instead of the X-ray. Modules 5872 (supervisor), 5932 (group head, P_OPRTN_MODE 2), 6653 (export,
--               P_DCLTN_MODE 2); SC_PORT_SETTING rows set by the application process MODULE NAME.
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS, built from f345), page 7504:
--               query-only Form region DCLTN (DECLARATIONS, key ROWID = P0_PAGE_PK; its key items are the search) +
--               Tabs Container CG_M_TAB_1 (import: SDO + SEA_DLVY_ITEMS, export: E_VSSL_BLS + E_VSLL_BL_ITEMS) +
--               current container region (X-ray tick) + read-only grid VC_INSPCTS + DCLTN_ITEMS grid.
-- Author      : Claude Code
-- Created     : 2026-12-09
-- Version     : 001
-- Purpose     : Business logic of the form: VERSION -> f345 HELPERS -> FORM LEVEL -> BLOCK DCLTN -> SELECTION ->
--               CONTAINER -> FUNCTIONS. The pending X-ray ticks are the collection COLLECTION_XRAY_SELECTION
--               (c001 ROWID of VSSL_CNTNRS, c002 ticked Y/N, c003 tick allowed Y/N, c004 saved Y/N, c010 declaration).
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P7504_<ITEM> -> P_<ITEM>; Forms parameter item P7504_P_<X> -> P_<X>;
--               application items keep their names. Inside SQL a parameter is qualified with its member name.
-- Messages    : STR.DISPARBMSG(n, m) = FORMS_APX.ARABIC_MESSAGE; STR.DISPALERT / MESSAGE texts verbatim.
-- Rules       : identifiers <= 30 bytes; no qualified expressions; no BOOLEAN in SQL; no COMMIT / ROLLBACK.
-- Owner       : LIB_APX_USR; public synonym SPSS7504 + EXECUTE grants at the end of this file.
-- Status      : NOT COMPILED. Needs SELECT on DECLARATIONS, DCLTN_STATUS, DCLTN_TYPES, DCLTN_SUSPNS, DCLTN_RECEIVED,
--               DCLTN_PRTL_DOCS, DCLTN_GATE_TRANS, IMPORTERS, SD_PORTS, SEA_DLVY_ITEMS, VSSL_BLS, VSSL_BL_ITEMS,
--               VSSL_CNTNRS, CNTNR_TYPES, PORT_CONTRACTORS, INSPTR_GRPS, SC_PORT_SETTING, MSG_HDRS,
--               ACTIVITY_TRANSACTIONS, CNTNR_INSPECT_RSNS (+ DELETE); SELECT, INSERT, UPDATE, DELETE on
--               VSSL_CNTNR_INSPCTS; SELECT, UPDATE on SEA_DLVY_ORDERS, DCLTN_ITEMS; EXECUTE on GNRL, EDI_TRG, SAS_UTL,
--               ACTIVITY_DB, FORMS_APX, APEX_COLLECTION.
-- History     : 2026-12-09 Claude Code 001 Initial migration (steps 02 - 04)
--               2026-12-17 Claude Code 002 ADJ_FUNS: allow-list of the f345 Page Functions drawer (P7504_ADJ_FUNS)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS7504 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '002';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '002';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '002';

   FUNCTION PKG_VERSION
      RETURN VARCHAR2;

   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS7504';
   V_LAST_MODIFY_DT    VARCHAR2 (10) := '09-12-2026';
   V_MODIFIED_BY       VARCHAR2 (50) := 'Claude Code';
   V_INFO              VARCHAR2 (500)
      :=    'PACKAGE NAME :  '
         || V_PACKAGE_NAME
         || CHR (10)
         || CHR (13)
         || V_PKG_VERSION
         || CHR (10)
         || CHR (13)
         || 'MODIFIED DATE : '
         || V_LAST_MODIFY_DT
         || CHR (10)
         || CHR (13)
         || 'MODIFIED BY : '
         || V_MODIFIED_BY;

    -- =========================================================================
    -- f345 HELPERS
    -- =========================================================================
    -- Source: f345 P0_PAGE_PK (key = URL-safe ROWID of DECLARATIONS)            APEX: process P0_PAGE_PK CHECK
    PROCEDURE P0_PAGE_PK_CHECK (P_PAGE_PK IN OUT VARCHAR2);

    -- Source: current record of SEA_DLVY_ITEMS / E_VSLL_BL_ITEMS (a container of the declaration shown)
    -- APEX  : process CNTNR_PK CHECK
    PROCEDURE CNTNR_PK_CHECK (P_PAGE_PK  IN     VARCHAR2,
                              P_CNTNR_PK IN OUT VARCHAR2);

    -- =========================================================================
    -- FORM LEVEL
    -- =========================================================================
    -- Source: FORM.WHEN-NEW-FORM-INSTANCE (:PARAMETER.P_DCLTN_ISN -> EXECUTE_QUERY)   APEX: process PARAMETERS ENTRY
    PROCEDURE PARAMETERS_ENTRY (P_DCLTN_ISN     IN     NUMBER,
                                P_CURR_PORT_CD  IN     NUMBER,
                                P_PAGE_PK          OUT VARCHAR2,
                                P_CNTNR_PK         OUT VARCHAR2);

    -- Source: FORM.WHEN-NEW-FORM-INSTANCE :PARAMETER.P_LCL_NSP_BY_DCLN_DT          APEX: computation (grid SQL bind)
    FUNCTION LOCAL_INSPECTION_DATE_TEXT
       RETURN VARCHAR2;

    -- =========================================================================
    -- BLOCK DCLTN
    -- =========================================================================
    -- Source: DCLTN.PORT_CD4.WHEN-VALIDATE-ITEM (18-200)
    FUNCTION PORT_CD4_VALIDATION (P_PORT_CD4 IN NUMBER)
       RETURN VARCHAR2;

    -- Source: DCLTN.DCLTN_DT.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE)
    FUNCTION DCLTN_DT_VALIDATION (P_DCLTN_DT IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: DCLTN_ISN2 / DCLTN_NBR WHEN-VALIDATE-ITEM + EXECUTE_QUERY + DCLTN.POST-QUERY (import / export mode)
    -- APEX  : process DCLTN EXECUTE-QUERY (request EXECUTE_QUERY)
    PROCEDURE DCLTN_EXECUTE_QUERY (P_PORT_CD4      IN     NUMBER,
                                   P_DCLTN_ISN2    IN     NUMBER,
                                   P_DCLTN_TYPE_CD IN     NUMBER,
                                   P_DCLTN_NBR     IN     NUMBER,
                                   P_DCLTN_DT      IN     VARCHAR2,
                                   P_DCLTN_MODE    IN     NUMBER,
                                   P_PAGE_PK          OUT VARCHAR2,
                                   P_CNTNR_PK         OUT VARCHAR2);

    -- Source: PU GET_ORG_DCLTN_STATUS
    FUNCTION GET_ORG_DCLTN_STATUS (P_PORT_CD   IN NUMBER,
                                   P_DCLTN_ISN IN NUMBER)
       RETURN NUMBER;

    -- Source: DCLTN.POST-QUERY (port name, original status + description, type name, agent, handling company, SAS)
    PROCEDURE DCLTN_POST_QUERY (P_PAGE_PK              IN     VARCHAR2,
                                P_USER_TYPE            IN     NUMBER,
                                P_L_SDP_PORT_NAME         OUT VARCHAR2,
                                P_NEW_DCLTN_STA_CD        OUT NUMBER,
                                P_NEW_DCLTN_STA_DESC      OUT VARCHAR2,
                                P_L_DCLTNT_TYPE_NAME      OUT VARCHAR2,
                                P_L_IMP_ARBC_IMPR_NAME    OUT VARCHAR2,
                                P_PORT_CNTRCTR_CD         OUT NUMBER,
                                P_PORT_CNTRCTR_ANAME      OUT VARCHAR2,
                                P_DSCHRG_AREA_CD          OUT NUMBER,
                                P_MESSAGE              IN OUT VARCHAR2);

    -- Source: DCLTN.PORT_CNTRCTR_CD.WHEN-VALIDATE-ITEM
    FUNCTION PORT_CNTRCTR_CD_VALIDATION (P_PORT_CNTRCTR_CD IN NUMBER)
       RETURN VARCHAR2;

    -- Source: PU SHOW_DCLTN_CNTNRS_COUNT / E_SHOW_DCLTN_CNTNRS_COUNT
    PROCEDURE SHOW_DCLTN_CNTNRS_COUNT (P_PAGE_PK          IN     VARCHAR2,
                                       P_CNTNR_COUNT         OUT NUMBER,
                                       P_CNTNR_COUNT2        OUT NUMBER,
                                       P_TOT_CNTNR_COUNT     OUT NUMBER,
                                       P_CNTNR_COUNT2_LABEL  OUT VARCHAR2);

    -- =========================================================================
    -- SELECTION (CNTNR_SELECT_CHK / EXP_CNTNR_SELECT_CHK)
    -- =========================================================================
    -- Source: DCLTN.WHEN-NEW-RECORD-INSTANCE (AUTO_SELECT_ALL_CNTNR) + item block POST-QUERY (UPDATE_ALLOWED, auto tick)
    PROCEDURE SELECTION_INITIALIZE (P_PAGE_PK    IN VARCHAR2,
                                    P_OPRTN_MODE IN NUMBER,
                                    SSO_APP_USER    IN VARCHAR2);

    -- Source: CNTNR_SELECT_CHK.WHEN-MOUSE-CLICK + WHEN-CHECKBOX-CHANGED      APEX: request TOGGLE_XRAY
    PROCEDURE CNTNR_SELECT_CHK_CHANGED (P_PAGE_PK    IN VARCHAR2,
                                        P_CNTNR_PK   IN VARCHAR2,
                                        P_OPRTN_MODE IN NUMBER,
                                        SSO_APP_USER    IN VARCHAR2);

    -- Source: PU SELECT_CNTNR / SELECT_CNTNR_EXP (insert / delete of the X-ray choice, at the Forms COMMIT)
    PROCEDURE SELECTION_APPLY (P_PAGE_PK      IN VARCHAR2,
                               P_CURR_PORT_CD IN NUMBER,
                               SSO_APP_USER      IN VARCHAR2,
                               P_GLOBAL_V_WS_ID        IN VARCHAR2);

    -- =========================================================================
    -- CONTAINER (current record)
    -- =========================================================================
    -- Source: SEA_DLVY_ITEMS / E_VSLL_BL_ITEMS POST-QUERY of the current record (CNTNR_SELECT_CHK, HAND, ISD)
    PROCEDURE CONTAINER_POST_QUERY (P_PAGE_PK           IN     VARCHAR2,
                                    P_CNTNR_PK          IN     VARCHAR2,
                                    P_CNTNR_MRK            OUT VARCHAR2,
                                    P_CNTNR_SEQ            OUT NUMBER,
                                    P_L_CNTT_CNTNR_TYPE    OUT VARCHAR2,
                                    P_CNTNR_SELECT_CHK     OUT VARCHAR2,
                                    P_SELECT_ALLOWED       OUT VARCHAR2,
                                    P_HAND                 OUT VARCHAR2,
                                    P_ISD                  OUT VARCHAR2);

    -- Source: VC_INSPCTS.INSPCT_RMRKS.WHEN-VALIDATE-ITEM (UPDATE of every row of the container)
    PROCEDURE INSPCT_RMRKS_WHEN_VALIDATE (P_PAGE_PK      IN VARCHAR2,
                                          P_CNTNR_PK     IN VARCHAR2,
                                          P_INSPCT_RMRKS IN VARCHAR2);

    -- Source: TOOLBAR.SAVE (COMMIT_FORM of the pending rows + POST-DATABASE-COMMIT 1-170)   APEX: request SAVE
    PROCEDURE SAVE_SELECTION (P_PAGE_PK          IN     VARCHAR2,
                              P_CNTNR_PK         IN     VARCHAR2,
                              P_INSPCT_RMRKS     IN     VARCHAR2,
                              P_OPRTN_MODE       IN     NUMBER,
                              P_CURR_PORT_CD     IN     NUMBER,
                              SSO_APP_USER          IN     VARCHAR2,
                              P_GLOBAL_V_WS_ID            IN     VARCHAR2,
                              P_FUNCTION_MESSAGE    OUT VARCHAR2);

    -- =========================================================================
    -- FUNCTIONS (side menu)
    -- =========================================================================
    -- Source: PU ADJ_FUNS              APEX: Before Header process ADJ_FUNS -> P7504_ADJ_FUNS (codes separated by ',')
    FUNCTION ADJ_FUNS (P_PAGE_PK         IN VARCHAR2,
                       P_CNTNR_PK        IN VARCHAR2,
                       P_OPRTN_MODE      IN NUMBER,
                       P_DCLTN_MODE      IN NUMBER,
                       P_PORT_CNTRCTR_CD IN NUMBER)
       RETURN VARCHAR2;

    -- Source: TMPLT EXECUTE_FUNCTION + PU ADJ_FUNS (enabled functions) + the alerts of PU EXEC_FUNS
    -- APEX  : FOS of DA "<CODE> EXECUTE-FUNCTION"
    PROCEDURE CHECK_FUNCTION (FUNCTION_CODE     IN     VARCHAR2,
                              P_PAGE_PK         IN     VARCHAR2,
                              P_CNTNR_PK        IN     VARCHAR2,
                              P_OPRTN_MODE      IN     NUMBER,
                              P_DCLTN_MODE      IN     NUMBER,
                              P_PORT_CNTRCTR_CD IN     NUMBER,
                              P_CONFIRM_TEXT       OUT VARCHAR2);

    -- Source: PU EXEC_FUNS                                                    APEX: process EXECUTE-FUNCTION
    PROCEDURE EXEC_FUNS (FUNCTION_CODE     IN     VARCHAR2,
                         P_PAGE_PK         IN     VARCHAR2,
                         P_CNTNR_PK        IN     VARCHAR2,
                         P_OPRTN_MODE      IN     NUMBER,
                         P_PORT_CNTRCTR_CD IN     NUMBER,
                         P_DSCHRG_AREA_CD  IN     NUMBER,
                         P_CURR_PORT_CD    IN     NUMBER,
                         SSO_APP_USER         IN     VARCHAR2,
                         P_GLOBAL_V_WS_ID           IN     VARCHAR2,
                         P_FUNCTION_MESSAGE   OUT VARCHAR2);
END SPSS7504;
/
SHOW ERRORS

CREATE OR REPLACE PUBLIC SYNONYM SPSS7504 FOR LIB_APX_USR.SPSS7504;
GRANT EXECUTE ON LIB_APX_USR.SPSS7504 TO LIB_USR;
GRANT EXECUTE ON LIB_APX_USR.SPSS7504 TO SECURITY_DEFAULT;
GRANT EXECUTE ON LIB_APX_USR.SPSS7504 TO SECURITY_PROD;
GRANT EXECUTE ON LIB_APX_USR.SPSS7504 TO CUSTOMS;
