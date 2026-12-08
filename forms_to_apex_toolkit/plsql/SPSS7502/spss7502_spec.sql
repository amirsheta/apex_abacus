-- =============================================================================
-- Package     : SPSS7502             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS7502.fmb (Oracle Forms 12c, Designer module) - review and record the manual inspection result of
--               the containers of one declaration (مراجعة وتسجيل نتيجة المعاينة اليدوية لحاويات بيان محدد).
--               Modules 5549 / 5550 (import, P_OPRTN_MODE 5 inspector / 6 supervisor) and 6651 / 6652 (export,
--               P_DCLTN_MODE 2); SC_PORT_SETTING rows set by the application process MODULE NAME.
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS, built from f345), page 7502:
--               query-only Form region DCLTN (DECLARATIONS, key ROWID = P0_PAGE_PK; its key items are the search) +
--               Tabs Container CG_M_TAB_1 (import: SDO + SEA_DLVY_ITEMS, export: E_VSSL_BLS + E_VSLL_BL_ITEMS) +
--               read-only grid VC_INSPCTS of the chosen container (P7502_CNTNR_PK) + region of the new inspection.
-- Author      : Claude Code
-- Created     : 2026-12-09
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> f345 HELPERS -> FORM LEVEL -> BLOCK DCLTN -> CONTAINER -> BLOCK VC_INSPCTS -> FUNCTIONS.
--               No UI state: every value comes in as a parameter.
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P7502_<ITEM> -> P_<ITEM>; Forms parameter item P7502_P_<X> -> P_<X>;
--               application items keep their names. Inside SQL a parameter is qualified with its member name.
-- Globals     : :GLOBAL.XRAY_SETEWRSULT_FLAG / XRAY_CNFRM_USR_EXIST of PU GET_XRAY_VAR are read again from
--               GNRL.GET_CUSTOMS_SETTING (private function xray_flag).
-- Messages    : STR.DISPARBMSG(18, n) = FORMS_APX.ARABIC_MESSAGE; STR.DISPALERT / MESSAGE texts verbatim. An 'ERROR'
--               alert that Forms only shows (no FORM_TRIGGER_FAILURE) is returned as an information text (P_MESSAGE).
-- Rules       : identifiers <= 30 bytes; no qualified expressions; no BOOLEAN in SQL; no COMMIT / ROLLBACK.
-- Owner       : LIB_APX_USR; public synonym SPSS7502 + EXECUTE grants at the end of this file.
-- Status      : NOT COMPILED. Needs SELECT on DECLARATIONS, DCLTN_STATUS, DCLTN_TYPES, DCLTN_SUSPNS, IMPORTERS,
--               SD_PORTS, SEA_DLVY_ORDERS, SEA_DLVY_ITEMS, SHPG_AGNTS, VSSL_MFSTS, VSSL_BLS, VSSL_BL_ITEMS, VSSL_CNTNRS,
--               CNTNR_TYPES, FORIEGN_PORTS, COUNTRIES, XRAY_CUSTOMS_STATIONS; SELECT, INSERT on VSSL_CNTNR_INSPCTS;
--               EXECUTE on GNRL, XRAYHOST, ACTIVITY_DB, FORMS_APX.
-- History     : 2026-12-09 Claude Code 001 Initial migration (steps 02 - 04)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS7502 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';

   FUNCTION PKG_VERSION
      RETURN VARCHAR2;

   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS7502';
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
    -- APEX  : Process "P0_PAGE_PK CHECK" (Before Header): P0_PAGE_PK = ROWID of DECLARATIONS (URL-safe value decoded), else NULL
    PROCEDURE P0_PAGE_PK_CHECK (P_PAGE_PK IN OUT VARCHAR2);

    -- Source: SEA_DLVY_ITEMS / E_VSLL_BL_ITEMS current record (the container of VC_INSPCTS)
    -- APEX  : Process "CNTNR_PK CHECK" (Before Header): P7502_CNTNR_PK = URL-safe ROWID of a VSSL_CNTNRS row of the
    --         declaration shown (delivery items in import mode, BL items in export mode), else NULL
    PROCEDURE CNTNR_PK_CHECK (P_PAGE_PK     IN     VARCHAR2,
                              P_DCLTN_MODE  IN     NUMBER,
                              P_CNTNR_PK    IN OUT VARCHAR2);

    -- =========================================================================
    -- FORM LEVEL
    -- =========================================================================
    -- Source: FORM.WHEN-NEW-FORM-INSTANCE (:PARAMETER.P_DCLTN_ISN IS NOT NULL -> EXECUTE_QUERY in the user's port)
    -- APEX  : Process "PARAMETERS ENTRY" (Before Header, only when P7502_P_DCLTN_ISN is set by the caller)
    PROCEDURE PARAMETERS_ENTRY (P_DCLTN_ISN     IN     NUMBER,
                                P_CURR_PORT_CD  IN     NUMBER,
                                P_PAGE_PK          OUT VARCHAR2,
                                P_CNTNR_PK         OUT VARCHAR2);

    -- =========================================================================
    -- BLOCK DCLTN
    -- =========================================================================
    -- Source: DCLTN.PORT_CD4.WHEN-VALIDATE-ITEM (SD_PORTS PORT_STATUS = 1, STR.DISPARBMSG 18-200; DCLTN_PORT_FK)
    -- APEX  : Validation "PORT_CD4 VALIDATION" + DA "PORT_CD4 WHEN-VALIDATE-ITEM"
    FUNCTION PORT_CD4_VALIDATION (P_PORT_CD4 IN NUMBER)
       RETURN VARCHAR2;

    -- Source: DCLTN.DCLTN_TYPE_CD.WHEN-VALIDATE-ITEM (export mode: type 3 or 4)
    -- APEX  : Validation "DCLTN_TYPE_CD VALIDATION" + DA "DCLTN_TYPE_CD WHEN-VALIDATE-ITEM"
    FUNCTION DCLTN_TYPE_CD_VALIDATION (P_DCLTN_MODE    IN NUMBER,
                                       P_DCLTN_TYPE_CD IN NUMBER)
       RETURN VARCHAR2;

    -- Source: DCLTN.DCLTN_DT.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE)
    -- APEX  : Validation "DCLTN_DT VALIDATION"
    FUNCTION DCLTN_DT_VALIDATION (P_DCLTN_DT IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: DCLTN.DCLTN_ISN2 / DCLTN_NBR WHEN-VALIDATE-ITEM + DCLTN_NBR / DCLTN_DT WHEN-NEW-ITEM-INSTANCE
    --         (EXECUTE_QUERY of DCLTN) + DCLTN.PRE-QUERY + PU DECLTN_LOV (several declarations of the number)
    -- APEX  : Process "DCLTN EXECUTE-QUERY" (After Submit, request EXECUTE_QUERY): the declaration key -> P0_PAGE_PK
    PROCEDURE DCLTN_EXECUTE_QUERY (P_PORT_CD4      IN     NUMBER,
                                   P_DCLTN_ISN2    IN     NUMBER,
                                   P_DCLTN_TYPE_CD IN     NUMBER,
                                   P_DCLTN_NBR     IN     NUMBER,
                                   P_DCLTN_DT      IN     VARCHAR2,
                                   P_DCLTN_MODE    IN     NUMBER,
                                   P_PAGE_PK          OUT VARCHAR2,
                                   P_CNTNR_PK         OUT VARCHAR2);

    -- Source: DCLTN.POST-QUERY (port name, GET_ORG_DCLTN_STATUS, CGFK$QRY_DCLTN_DCLTN_STATUS_FK,
    --         CGFK$QRY_DCLTN_DCLTN_AGNT_IMPR)
    -- APEX  : Process "DCLTN POST-QUERY" (Before Header, when P0_PAGE_PK is set)
    PROCEDURE DCLTN_POST_QUERY (P_PAGE_PK                    IN     VARCHAR2,
                                P_L_SDP_PORT_NAME               OUT VARCHAR2,
                                P_DCLTN_STA_CD                  OUT NUMBER,
                                P_L_DCLTNT_TYPE_NAME            OUT VARCHAR2,
                                P_L_DCLTN_STA_DESC              OUT VARCHAR2,
                                P_L_IMP_ARBC_IMPR_NAME          OUT VARCHAR2,
                                P_MESSAGE                    IN OUT VARCHAR2);

    -- Source: PU GET_ORG_DCLTN_STATUS (status before a suspension)
    -- APEX  : private use + SQL of the grids
    FUNCTION GET_ORG_DCLTN_STATUS (P_PORT_CD   IN NUMBER,
                                   P_DCLTN_ISN IN NUMBER)
       RETURN NUMBER;

    -- =========================================================================
    -- CONTAINER (current record of SEA_DLVY_ITEMS / E_VSLL_BL_ITEMS)
    -- =========================================================================
    -- Source: SEA_DLVY_ITEMS / E_VSLL_BL_ITEMS WHEN-NEW-RECORD-INSTANCE (VC_INSPCTS of the container)
    -- APEX  : Process "CONTAINER POST-QUERY" (Before Header, when P7502_CNTNR_PK is set)
    PROCEDURE CONTAINER_POST_QUERY (P_CNTNR_PK        IN     VARCHAR2,
                                    P_CNTNR_MRK          OUT VARCHAR2,
                                    P_CNTNR_SEQ          OUT NUMBER,
                                    P_L_CNTT_CNTNR_TYPE  OUT VARCHAR2);

    -- =========================================================================
    -- BLOCK VC_INSPCTS
    -- =========================================================================
    -- Source: VC_INSPCTS.WHEN-CREATE-RECORD (values of the mode, the stage checks, the declaration status check)
    -- APEX  : Process "VC_INSPCTS WHEN-CREATE-RECORD" (Before Header, when a container is chosen)
    PROCEDURE VC_INSPCTS_WHEN_CREATE_RECORD (P_PAGE_PK              IN     VARCHAR2,
                                             P_CNTNR_PK             IN     VARCHAR2,
                                             P_OPRTN_MODE           IN     NUMBER,
                                             P_DCLTN_MODE           IN     NUMBER,
                                             SSO_APP_USER           IN     VARCHAR2,
                                             P_INSPCT_ACTN_SEQ         OUT NUMBER,
                                             P_INSPCT_ACTN_CD          OUT NUMBER,
                                             P_INSPCT_RESULT_CD        OUT NUMBER,
                                             P_INSPCT_STA_CD           OUT NUMBER,
                                             P_INSPCT_USER_ID          OUT VARCHAR2,
                                             P_INSPECTION_ALLOWED      OUT VARCHAR2,
                                             P_RESULT_ENTERABLE        OUT VARCHAR2,
                                             P_MESSAGE              IN OUT VARCHAR2);

    -- Source: VC_INSPCTS.INSPCT_RESULT_CD.WHEN-VALIDATE-ITEM (results 1, 3, 4, 5 only)
    -- APEX  : Validation "INSPCT_RESULT_CD VALIDATION" + DA "INSPCT_RESULT_CD WHEN-VALIDATE-ITEM"
    FUNCTION INSPCT_RESULT_CD_VALIDATION (P_INSPCT_RESULT_CD IN NUMBER)
       RETURN VARCHAR2;

    -- Source: VC_INSPCTS.PRE-INSERT (ACTIVITY.ADD_ACTIVITY, next INSPCT_ACTN_SEQ, XRAYHOST.setEWSResultCall)
    -- APEX  : Process "VC_INSPCTS PRE-INSERT" (After Submit, request SAVE_INSPECTION); the two Forms confirms are the
    --         one confirm of the SAVE_INSPECTION button
    PROCEDURE VC_INSPCTS_PRE_INSERT (P_PAGE_PK           IN     VARCHAR2,
                                     P_CNTNR_PK          IN     VARCHAR2,
                                     P_OPRTN_MODE        IN     NUMBER,
                                     P_DCLTN_MODE        IN     NUMBER,
                                     P_INSPCT_RESULT_CD  IN     NUMBER,
                                     P_INSPCT_RMRKS      IN     VARCHAR2,
                                     P_INSPCT_ACTN_SEQ      OUT NUMBER,
                                     P_CURR_PORT_CD      IN     NUMBER,
                                     SSO_APP_USER        IN     VARCHAR2,
                                     P_GLOBAL_V_WS_ID    IN     VARCHAR2);

    -- Source: block VC_INSPCTS insert (COMMIT_FORM of the new record; USER_PORT_CD = port of the container)
    -- APEX  : Process "VC_INSPCTS INSERT" (After Submit, request SAVE_INSPECTION)
    PROCEDURE VC_INSPCTS_INSERT (P_CNTNR_PK          IN     VARCHAR2,
                                 P_INSPCT_ACTN_SEQ   IN     NUMBER,
                                 P_INSPCT_ACTN_CD    IN     NUMBER,
                                 P_INSPCT_RESULT_CD  IN     NUMBER,
                                 P_INSPCT_RMRKS      IN     VARCHAR2,
                                 P_INSPCT_STA_CD     IN     NUMBER,
                                 SSO_APP_USER        IN     VARCHAR2,
                                 P_MESSAGE              OUT VARCHAR2);

    -- =========================================================================
    -- FUNCTIONS (side menu)
    -- =========================================================================
    -- Source: TMPLT EXECUTE_FUNCTION + PU EXEC_FUNS (DSP_CNTNR_XRAY_IMG calls the image form: not converted)
    -- APEX  : FOS of DA "<CODE> EXECUTE-FUNCTION"
    PROCEDURE CHECK_FUNCTION (FUNCTION_CODE IN VARCHAR2,
                              P_CNTNR_PK    IN VARCHAR2);
END SPSS7502;
/
SHOW ERRORS

CREATE OR REPLACE PUBLIC SYNONYM SPSS7502 FOR LIB_APX_USR.SPSS7502;
GRANT EXECUTE ON LIB_APX_USR.SPSS7502 TO LIB_USR;
GRANT EXECUTE ON LIB_APX_USR.SPSS7502 TO SECURITY_DEFAULT;
GRANT EXECUTE ON LIB_APX_USR.SPSS7502 TO SECURITY_PROD;
GRANT EXECUTE ON LIB_APX_USR.SPSS7502 TO CUSTOMS;
