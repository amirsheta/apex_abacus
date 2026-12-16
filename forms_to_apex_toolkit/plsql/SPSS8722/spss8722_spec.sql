-- =============================================================================
-- Package     : SPSS8722             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS8722.fmb (Oracle Forms 12c, Designer module) - X-ray suspected containers of a declaration
--               period sent to the means of inspection (action 7, no action 8): control block SRCH_BLK (FROM_DT / TO_DT Gregorian),
--               query-only block VSSL_CNTNRS (EXISTS declaration + VSSL_CNTNR_INSPCTS action 1 result 2, action 7, no 8),
--               control block PORTS_NAME, side-menu functions SPSS2141 / SPSS2143 (CALL of another module).
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS, built from f345), page 8722.
--               No record key (P0_PAGE_PK NULL); no DML.
-- Author      : Claude Code
-- Created     : 2026-12-16
-- Version     : 001
-- Purpose     : VERSION -> BLOCK SRCH_BLK -> FUNCTIONS (CALL_FUNCTION).
-- Parameters  : no I_ / IO_ / O_ prefix; page item P8722_<ITEM> -> P_<ITEM>; LOV values stay VARCHAR2.
-- Rules       : identifiers <= 30 bytes; no qualified expressions; no BOOLEAN in SQL; no COMMIT / ROLLBACK.
-- Owner       : LIB_APX_USR; public synonym SPSS8722 + EXECUTE grants at the end of this file.
-- Status      : NOT COMPILED. Needs SELECT on DECLARATIONS, SEA_DLVY_ORDERS, SEA_DLVY_ITEMS, VSSL_BL_ITEMS,
--               VSSL_CNTNRS, VSSL_CNTNR_INSPCTS, CG_REF_CODES, SD_PORTS, SC_SYSTEM_OBJECTS (granted to CUSTOMS too: the
--               grid query runs in the parsing schema and calls SPSS8722.HIJRI_DATE / GNRL.GET_CUSTOMS_SETTING);
--               EXECUTE on FORMS_APX, GNRL, HIJDATE_DB; SELECT on APEX_APPLICATION_PAGES / _PAGE_ITEMS.
-- History     : 2026-12-16 Claude Code 001 Initial migration (steps 02 - 04)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8722 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';

   FUNCTION PKG_VERSION
      RETURN VARCHAR2;

   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8722';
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
    -- BLOCK SRCH_BLK
    -- =========================================================================
    -- Source: SRCH_BLK.FROM_DT / TO_DT (Required) + SRCH_BTN.WHEN-BUTTON-PRESSED (:PARAMETER.PORT_CD :=
    --         GNRL.GET_CUSTOMS_SETTING('PORT_CD', 999) default 30) + VSSL_CNTNRS.POST-QUERY (PORT_NAME)
    -- APEX  : DA "SEARCH" (button SEARCH) before the grid VSSL_CNTNRS is refreshed
    PROCEDURE SEARCH_CHECK (P_FROM_DT     IN     VARCHAR2,
                            P_TO_DT       IN     VARCHAR2,
                            P_PORT_CD        OUT VARCHAR2,
                            P_PORT_NAME      OUT VARCHAR2);

    -- Source: SRCH_BLK.TO_DT.WHEN-VALIDATE-ITEM (TO_DT < FROM_DT -> STR.DISPALERT ERROR)
    -- APEX  : DA "TO_DT WHEN-VALIDATE-ITEM": FORMS_APX.CHECK_ERROR(TO_DT_VALIDATION(...)); NULL = valid
    FUNCTION TO_DT_VALIDATION (P_FROM_DT IN VARCHAR2, P_TO_DT IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SRCH_BTN :PARAMETER.FROM_DT / TO_DT := HIJDATE_DB.TO_HIJRI(:FROM_DT / :TO_DT)
    -- APEX  : grid VSSL_CNTNRS query (scalar subquery, evaluated once): the Gregorian page date text -> Hijri DATE
    FUNCTION HIJRI_DATE (P_DATE IN VARCHAR2)
       RETURN DATE;

    -- =========================================================================
    -- FUNCTIONS
    -- =========================================================================
    -- Source: TMPLT EXECUTE_FUNCTION + PU EXEC_FUNS -> EXEC_SPSS2141 (P_DCLTN_ISN, P_PORT_CD) / EXEC_SPSS2143
    --         (P_PORT_CD, P_CNTNR_MFST_PORT_CD / TYPE / NBR / DT, P_CNTNR_SEQ, P_CNTNR_MRK, P_DCLTN_ISN, P_LIST 1)
    -- APEX  : DA "<code> EXECUTE-FUNCTION" (FOS) -> P8722_CALL_URL / P8722_CALL_TARGET (REDIRECT)
    PROCEDURE CALL_FUNCTION (FUNCTION_CODE   IN     VARCHAR2,
                             P_VC_ROW_ID     IN     VARCHAR2,
                             P_MODULE_ID     IN     NUMBER,
                             APP_ID          IN     NUMBER,
                             P_CALL_URL         OUT VARCHAR2,
                             P_CALL_TARGET      OUT VARCHAR2);
END SPSS8722;
/
SHOW ERRORS

CREATE OR REPLACE PUBLIC SYNONYM SPSS8722 FOR LIB_APX_USR.SPSS8722;

GRANT EXECUTE ON LIB_APX_USR.SPSS8722 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8722 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8722 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS8722 TO CUSTOMS;
