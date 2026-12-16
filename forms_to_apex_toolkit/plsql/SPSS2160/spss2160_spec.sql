-- =============================================================================
-- Package     : SPSS2160             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS2160.fmb (Oracle Forms 12c, Designer module SPSS2160) - bill of lading endorsement requests
--               (طلبات تجيير البوالص): one single-record block BILL_TRANSFORM_RQSTS. A request is decided in four
--               stages: manifest section employee (SECURITY_EMP, class 28 job 2) -> manifest section head
--               (SECURITY_MNGR, class 28 job 1) -> central operations employee (FINANCIAL_EMP, class 14 job 2) ->
--               central operations manager (FINANCIAL_MNGR, class 14 job 1 / 13). Only head office (port 99) decides.
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS, built from f345)
--               page 2160 (fetch-only Form region BILL_TRANSFORM_RQSTS, saved by PRE_UPDATE),
--               search page 216001 (LOV form LOV_TRANSFORM_NBRS: requests waiting for the user's decision)
-- Author      : Claude Code
-- Created     : 2026-12-16
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> f345 HELPERS -> FORM LEVEL -> BLOCK BILL_TRANSFORM_RQSTS (query, record, DML) -> search.
--               No session-state reads: every value comes in as a parameter. The open request is P0_PAGE_PK (ROWID).
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P2160_<ITEM> -> P_<ITEM>; application items keep their names.
--               Forms :PARAMETER.P_USER_ID = SSO_APP_USER (login user), :PARAMETER.P_CURR_PORT_CD = P_CURR_PORT_CD.
-- Messages    : Forms literals verbatim (STR.DISPALERT texts).
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no qualified expressions; no BOOLEAN in SQL; no COMMIT.
-- Owner       : LIB_APX_USR; public synonym SPSS2160 + EXECUTE grants at the end of this file.
-- Status      : NOT COMPILED. Needs SELECT / UPDATE on BILL_TRANSFORM_RQSTS, SELECT on SC_USERS, SD_PORTS, IMPORTERS,
--               VSSL_BLS, CG_REF_CODES, EXECUTE on GNRL and FORMS_APX.
-- History     : 2026-12-16 Claude Code 001 Initial migration
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS2160 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';

   FUNCTION PKG_VERSION
      RETURN VARCHAR2;

   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS2160';
   V_LAST_MODIFY_DT    VARCHAR2 (10) := '16-12-2026';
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
    -- APEX  : Process "P0_PAGE_PK CHECK" (Before Header, page 2160). P0_PAGE_PK = ROWID of BILL_TRANSFORM_RQSTS
    --         (URL-safe from page 216001); a key that is not a request is cleared.
    PROCEDURE P0_PAGE_PK_CHECK (P_PAGE_PK IN OUT VARCHAR2);

    -- =========================================================================
    -- FORM LEVEL
    -- =========================================================================
    -- Source: FORM.WHEN-NEW-FORM-INSTANCE (port name of the current customs; only manifest section / central
    --         operations users may work on the screen, else the Forms alert + EXIT_FORM).
    -- APEX  : Process "WHEN-NEW-FORM-INSTANCE" (Before Header); the refusal is an error page (spec D1).
    PROCEDURE WHEN_NEW_FORM_INSTANCE (SSO_APP_USER IN     VARCHAR2,
                                      P_PORT_NAME     OUT VARCHAR2);

    -- Source: FORM.WHEN-NEW-FORM-INSTANCE :GLOBAL.SECURITY_EMP / SECURITY_MGR / FINANCE_EMP / FINANCE_MGR
    --         (P_ROLE = SEC_EMP / SEC_MGR / FIN_EMP / FIN_MGR). Returns 1 / 0 (called in the SQL of page 216001).
    FUNCTION USER_ROLE (P_ROLE       IN VARCHAR2,
                        SSO_APP_USER IN VARCHAR2)
       RETURN NUMBER;

    -- =========================================================================
    -- BLOCK BILL_TRANSFORM_RQSTS  (single record; the page never inserts or deletes)
    -- =========================================================================
    -- Source: BILL_TRANSFORM_RQSTS.POST-QUERY (names, reject reason of each department, Hijri manifest date, the
    --         current user as SECURITY_EMP / SECURITY_MNGR / FINANCIAL_EMP / FINANCIAL_MNGR when empty, and the
    --         "waiting for" alert of the stage of the user, shown as P2160_WAITING_MESSAGE).
    -- APEX  : Process "POST-QUERY" (Before Header, after Initialize form).
    PROCEDURE POST_QUERY (P_PAGE_PK                     IN     VARCHAR2,
                          P_CURR_PORT_CD                IN     VARCHAR2,
                          SSO_APP_USER                  IN     VARCHAR2,
                          P_PORT_NAME                      OUT VARCHAR2,
                          P_MFST_TYPE_NAME                 OUT VARCHAR2,
                          P_MFST_DT                        OUT VARCHAR2,
                          P_SALES_IMPR_NAME                OUT VARCHAR2,
                          P_SALLER_CR                      OUT VARCHAR2,
                          P_BUYER_IMPR_NAME                OUT VARCHAR2,
                          P_BUYER_CR                       OUT VARCHAR2,
                          P_BL_NBR                         OUT VARCHAR2,
                          P_SECURITY_EMP                IN OUT VARCHAR2,
                          P_SECURITY_MNGR               IN OUT VARCHAR2,
                          P_FINANCIAL_EMP               IN OUT VARCHAR2,
                          P_FINANCIAL_MNGR              IN OUT VARCHAR2,
                          P_SECURITY_EMP_NAME              OUT VARCHAR2,
                          P_SECURITY_MNGR_NAME             OUT VARCHAR2,
                          P_FINANCIAL_EMP_NAME             OUT VARCHAR2,
                          P_FINANCIAL_MGR_NAME             OUT VARCHAR2,
                          P_REJECT_REASON_SECURITY    OUT VARCHAR2,
                          P_REJECT_REASON_FINANCE     OUT VARCHAR2,
                          P_WAITING_MESSAGE                OUT VARCHAR2);

    -- Source: POST-QUERY + PU DISABLE_FULL_BLOCK / DISABLE_SECURITY_EMP_REGION / DISABLE_SECURITY_MNGR_REGION /
    --         DISABLE_FINANCE_EMP_REGION / DISABLE_FINANCE_MGR_REGION (INTRFACE.MAKE_FIELD_ENTRABLE).
    --         P_STAGE = SEC_EMP / SEC_MGR / FIN_EMP / FIN_MGR. TRUE = the decision of that stage cannot be entered.
    -- APEX  : Read Only condition of the decision / reject reason items of the stage.
    FUNCTION STAGE_IS_READ_ONLY (P_STAGE      IN VARCHAR2,
                                 P_PAGE_PK    IN VARCHAR2,
                                 SSO_APP_USER IN VARCHAR2)
       RETURN BOOLEAN;

    -- Source: BILL_TRANSFORM_RQSTS.PRE-UPDATE (reject reason required, "under review" refused, PU DECISION_STAGING),
    --         the WHEN-LIST-CHANGED decision dates and the Forms update of the record (COMMIT_FORM).
    --         A decision of a read-only stage is not submitted: its stored value is used.
    -- APEX  : Process "PRE-UPDATE" (After Submit, request SAVE) - replaces Process form (spec D3).
    PROCEDURE PRE_UPDATE (P_PAGE_PK                     IN VARCHAR2,
                          SSO_APP_USER                  IN VARCHAR2,
                          P_SECURITY_DECISION_EMP       IN VARCHAR2,
                          P_SECURITY_DECISION_MNGR      IN VARCHAR2,
                          P_FINANCIAL_DECISION_EMP      IN VARCHAR2,
                          P_FINANCIAL_DECISION_MNGR     IN VARCHAR2,
                          P_REJECT_REASON_SECURITY IN VARCHAR2,
                          P_REJECT_REASON_FINANCE  IN VARCHAR2);

    -- Source: BILL_TRANSFORM_RQSTS.ON-ERROR / CGTE$CHECK_CONSTRAINT_VIO: the page has no INSERT / DELETE.
    -- APEX  : Process "PRE-INSERT / PRE-DELETE" (requests CREATE / DELETE of the page 0 toolbar).
    PROCEDURE REFUSE_INSERT_DELETE (P_REQUEST IN VARCHAR2);
END SPSS2160;
/
SHOW ERRORS

CREATE OR REPLACE PUBLIC SYNONYM SPSS2160 FOR LIB_APX_USR.SPSS2160;
GRANT EXECUTE ON LIB_APX_USR.SPSS2160 TO LIB_USR;
GRANT EXECUTE ON LIB_APX_USR.SPSS2160 TO SECURITY_DEFAULT;
GRANT EXECUTE ON LIB_APX_USR.SPSS2160 TO SECURITY_PROD;
GRANT EXECUTE ON LIB_APX_USR.SPSS2160 TO CUSTOMS;
