-- =============================================================================
-- Package     : SPSS7610             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS7610.fmb (Oracle Forms 12c, Designer module) - link with the port community
--               (شاشة الربط مع مجتمع الموانىء, module 10049): vessel pre-arrival record PC_VSL_PRE_ARVLS (query only)
--               with its port community details in tab canvas CG$M_TAB_1 (documents, cargo, crews, pier assigns,
--               actual arrival + remarks, completion / clearance certificates, actual departure + remarks, approvals).
--               The side-menu function APPROV_PC_VSL_OPRTN (module 10050) opens PC_VSL_APRVLS for insert / update.
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS, built from f345), page 7610 +
--               search page 761001. Key = ROWID of PC_VSL_PRE_ARVLS (P0_PAGE_PK).
-- Author      : Claude Code
-- Created     : 2026-12-09
-- Version     : 001
-- Purpose     : VERSION -> f345 HELPERS -> BLOCK PC_VSL_PRE_ARVLS -> BLOCK PC_VSL_APRVLS -> FUNCTIONS.
-- Parameters  : no I_ / IO_ / O_ prefix; page item P7610_<ITEM> -> P_<ITEM>; grid columns keep their names.
-- Rules       : identifiers <= 30 bytes; no qualified expressions; no BOOLEAN in SQL; no COMMIT / ROLLBACK.
-- Owner       : LIB_APX_USR; public synonym SPSS7610 + EXECUTE grants at the end of this file.
-- Status      : NOT COMPILED. Needs SELECT on PC_VSL_PRE_ARVLS, PC_VSL_INFO, SD_PORTS, PC_VSL_DOCS, PC_VSL_CARGO_DTLS,
--               PC_VSL_CREWS, PC_VSL_PIER_ASSIGNS, PC_VSL_ACTL_ARVLS, PC_VSL_ARVL_RMRKS, PC_VSL_CMPLT_CRTFCTS,
--               PC_VSL_CLRNC_CRTFCTS, PC_VSL_ACTL_DPRLS, PC_VSL_DPRL_RMRKS, CG_REF_CODES; SELECT / INSERT / UPDATE on
--               PC_VSL_APRVLS; EXECUTE on FORMS_APX.
-- History     : 2026-12-09 Claude Code 001 Initial migration (steps 02 - 04)
--               2026-12-14 Claude Code 002 ADJ_FUNS returns the function codes separated by ',' (the f345 Page
--                    Functions list splits P<page>_ADJ_FUNS by ','; ':' matched no function)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS7610 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '002';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '002';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '002';

   FUNCTION PKG_VERSION
      RETURN VARCHAR2;

   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS7610';
   V_LAST_MODIFY_DT    VARCHAR2 (10) := '14-12-2026';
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
    -- Source: f345 P0_PAGE_PK (ROWID of PC_VSL_PRE_ARVLS, URL-safe '-_' decoded)
    -- APEX  : Process "P0_PAGE_PK CHECK" (Before Header)
    PROCEDURE P0_PAGE_PK_CHECK (P_PAGE_PK IN OUT VARCHAR2);

    -- =========================================================================
    -- BLOCK PC_VSL_PRE_ARVLS (master, query only)
    -- =========================================================================
    -- Source: PC_VSL_PRE_ARVLS.POST-QUERY (CGFK$QRY_PC_VSL_PRE_ARVLS_PVPR: SD_PORTS.PORT_NAME) + the PVI_* items of
    --         LOV CGFK$PC_VSL_PRE_ARVLS_PVI_VSSL (PC_VSL_INFO; Forms fills them only from the LOV - spec D2)
    -- APEX  : Process "PC_VSL_PRE_ARVLS POST-QUERY" (Before Header, record shown)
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
                          P_MESSAGE                   OUT VARCHAR2);

    -- =========================================================================
    -- BLOCK PC_VSL_APRVLS (detail, one record; insert / update only after the function APPROV_PC_VSL_OPRTN)
    -- =========================================================================
    -- Source: PC_VSL_APRVLS DML (block flags IUQ; WHEN-NEW-FORM-INSTANCE / POST-INSERT / POST-UPDATE switch insert and
    --         update off, PU EXEC_FUNS switches them on); PCA_PK = Text Message
    -- APEX  : Process "PC_VSL_APRVLS - Save Interactive Grid Data" (PL/SQL code, P7610_APPROVAL_MODE = Y)
    PROCEDURE PC_VSL_APRVLS_SAVE_ROW (APEX$ROW_STATUS  IN VARCHAR2,
                                      ROW_ID           IN VARCHAR2,
                                      P_PAGE_PK        IN VARCHAR2,
                                      P_APPROVAL_MODE  IN VARCHAR2,
                                      GOVR_AGENCY_NAME IN VARCHAR2,
                                      START_ACT_RQST   IN VARCHAR2,
                                      REMARK           IN VARCHAR2);

    -- =========================================================================
    -- FUNCTIONS (side menu, PU EXEC_FUNS / ADJ_FUNS)
    -- =========================================================================
    -- Source: PU ADJ_FUNS (NULL: every function of the module while a record is shown)
    -- APEX  : Process "ADJ_FUNS" (Before Header) -> P7610_ADJ_FUNS (f345 Page Functions allow-list)
    FUNCTION ADJ_FUNS (P_PAGE_PK   IN VARCHAR2,
                       P_MODULE_ID IN NUMBER)
       RETURN VARCHAR2;

    -- Source: PU EXEC_FUNS (checks before the function)
    -- APEX  : FOS of DA "APPROV_PC_VSL_OPRTN EXECUTE-FUNCTION"
    PROCEDURE CHECK_FUNCTION (FUNCTION_CODE  IN     VARCHAR2,
                              P_PAGE_PK      IN     VARCHAR2,
                              P_MODULE_ID    IN     NUMBER,
                              P_CONFIRM_TEXT    OUT VARCHAR2);

    -- Source: PU EXEC_FUNS (SET_BLOCK_PROPERTY PC_VSL_APRVLS insert / update allowed + GO_ITEM GOVR_AGENCY_NAME)
    -- APEX  : FOS of DA "FUNCTION CONFIRMED" -> URL of page 7610 with P7610_APPROVAL_MODE = Y
    PROCEDURE CALL_FUNCTION (FUNCTION_CODE IN     VARCHAR2,
                             P_PAGE_PK     IN     VARCHAR2,
                             P_MODULE_ID   IN     NUMBER,
                             P_CALL_URL       OUT VARCHAR2,
                             P_CALL_TARGET    OUT VARCHAR2);
END SPSS7610;
/
SHOW ERRORS

CREATE OR REPLACE PUBLIC SYNONYM SPSS7610 FOR LIB_APX_USR.SPSS7610;
GRANT EXECUTE ON LIB_APX_USR.SPSS7610 TO LIB_USR;
GRANT EXECUTE ON LIB_APX_USR.SPSS7610 TO SECURITY_DEFAULT;
GRANT EXECUTE ON LIB_APX_USR.SPSS7610 TO SECURITY_PROD;
GRANT EXECUTE ON LIB_APX_USR.SPSS7610 TO CUSTOMS;
