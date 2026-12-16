-- =============================================================================
-- Package     : SPSS8720             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS8720.fmb (Oracle Forms 12c, Designer module) - container inquiry (reverse inspection):
--               control block SEARCH_BLK (container mark) -> query-only blocks VC (VSSL_CNTNRS) -> VBI
--               (VSSL_BL_ITEMS) -> SEA_DLVY_ITEMS -> DCLTN_ITEMS, and two side-menu functions ADD_CNTNR_INST /
--               ADD_DCLTN_INST (PU EXEC_FUNS / ADD_INSTRUCTION: customs instruction on the container or on the
--               declaration, CSTMS_INSTS + DCLTN_SUSPNS + DECLARATIONS status 6).
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS, built from f345), page 8720.
--               No record key (P0_PAGE_PK NULL); DML only in EXEC_FUNS.
-- Author      : Claude Code
-- Created     : 2026-12-16
-- Version     : 001
-- Purpose     : VERSION -> BLOCK SEARCH_BLK -> FUNCTIONS (EXEC_FUNS).
-- Parameters  : no I_ / IO_ / O_ prefix; page item P8720_<ITEM> -> P_<ITEM>; LOV values stay VARCHAR2.
-- Rules       : identifiers <= 30 bytes; no qualified expressions; no BOOLEAN in SQL; no COMMIT / ROLLBACK
--               (Forms FORMS_DDL('COMMIT') -> the APEX request commits).
-- Owner       : LIB_APX_USR; public synonym SPSS8720 + EXECUTE grants at the end of this file.
-- Status      : NOT COMPILED. Needs SELECT on VSSL_CNTNRS, VSSL_BL_ITEMS, VSSL_BLS, SEA_DLVY_ITEMS, SEA_DLVY_ORDERS,
--               DECLARATIONS, IMPORTERS, DCLTN_STATUS, DCLTN_ITEMS, COUNTRIES, MEASURE_UNITS, CNTNR_TYPES,
--               FORIEGN_PORTS, SHPMTS_TRNFR_ITEMS, CG_REF_CODES (granted to CUSTOMS too: the grid queries run in the
--               parsing schema); INSERT on CSTMS_INSTS, DCLTN_SUSPNS; UPDATE on DECLARATIONS; EXECUTE on
--               FORMS_APX, GNRL, ACTIVITY_DB.
-- History     : 2026-12-16 Claude Code 001 Initial migration (steps 02 - 04)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8720 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';

   FUNCTION PKG_VERSION
      RETURN VARCHAR2;

   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8720';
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
    -- BLOCK SEARCH_BLK
    -- =========================================================================
    -- Source: SEARCH_BLK.SEARCH_CNTNR (Required) + KEY-NEXT-ITEM (EXECUTE_QUERY of VC)
    -- APEX  : DA "SEARCH" (button SEARCH / Enter in SEARCH_CNTNR) before the grid VC is refreshed
    PROCEDURE SEARCH_CHECK (P_SEARCH_CNTNR IN VARCHAR2);

    -- =========================================================================
    -- FUNCTIONS (side menu, PU EXEC_FUNS; ADJ_FUNS is NULL in Forms)
    -- =========================================================================
    -- Source: PU EXEC_FUNS (STR.DispALERT CONFIRM text of each function)
    -- APEX  : DA "<code> EXECUTE-FUNCTION" (custom event of the Page Functions drawer) -> P8720_CONFIRM_TEXT
    PROCEDURE CHECK_FUNCTION (FUNCTION_CODE   IN     VARCHAR2,
                              P_VC_ROW_ID     IN     VARCHAR2,
                              P_SDI_ROW_ID    IN     VARCHAR2,
                              P_CONFIRM_TEXT     OUT VARCHAR2);

    -- Source: PU EXEC_FUNS -> PU ADD_INSTRUCTION(8) (container) / ADD_INSTRUCTION(9) (declaration)
    -- APEX  : DA "FUNCTION CONFIRMED" (FOS) -> P8720_FUNCTION_MESSAGE, then the grid SEA_DLVY_ITEMS is refreshed
    PROCEDURE EXEC_FUNS (FUNCTION_CODE      IN     VARCHAR2,
                         P_VC_ROW_ID        IN     VARCHAR2,
                         P_SDI_ROW_ID       IN     VARCHAR2,
                         P_CURR_PORT_CD     IN     VARCHAR2,
                         SSO_APP_USER       IN     VARCHAR2,
                         P_GLOBAL_V_WS_ID   IN     VARCHAR2,
                         P_MESSAGE             OUT VARCHAR2);
END SPSS8720;
/
SHOW ERRORS

CREATE OR REPLACE PUBLIC SYNONYM SPSS8720 FOR LIB_APX_USR.SPSS8720;

GRANT EXECUTE ON LIB_APX_USR.SPSS8720 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8720 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8720 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS8720 TO CUSTOMS;
