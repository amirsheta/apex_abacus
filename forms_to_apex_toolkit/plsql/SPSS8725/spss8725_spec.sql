-- =============================================================================
-- Package     : SPSS8725             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS8725.fmb (Oracle Forms 12c, Designer module) - export container inquiry: control block
--               SEARCH_BLK (container mark) -> query-only block VSSL_CNTNRS (latest manifest date of the mark, manifest
--               type 2 = export) -> query-only detail VSSL_BL_ITEMS (BL, goods, declaration, status, broker).
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS, built from f345), page 8725.
--               No record key (P0_PAGE_PK NULL); no DML.
-- Author      : Claude Code
-- Created     : 2026-12-16
-- Version     : 001
-- Purpose     : VERSION -> BLOCK SEARCH_BLK.
-- Parameters  : no I_ / IO_ / O_ prefix; page item P8725_<ITEM> -> P_<ITEM>.
-- Rules       : identifiers <= 30 bytes; no qualified expressions; no BOOLEAN in SQL; no COMMIT / ROLLBACK.
-- Owner       : LIB_APX_USR; public synonym SPSS8725 + EXECUTE grants at the end of this file.
-- Status      : NOT COMPILED. The page grids read VSSL_CNTNRS, VSSL_MFSTS, SHIPS, SHPG_AGNTS, CNTNR_TYPES,
--               VSSL_BL_ITEMS, VSSL_BLS, DECLARATIONS, DCLTN_STATUS, BRKR_MSTR (SELECT granted to CUSTOMS, the
--               parsing schema); EXECUTE on FORMS_APX.
-- History     : 2026-12-16 Claude Code 001 Initial migration (steps 02 - 04)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8725 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';

   FUNCTION PKG_VERSION
      RETURN VARCHAR2;

   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8725';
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
    -- Source: SEARCH_BLK.SEARCH_CNTNR (Required) + KEY-NEXT-ITEM (EXECUTE_QUERY of VSSL_CNTNRS)
    -- APEX  : DA "SEARCH" (button SEARCH / Enter in SEARCH_CNTNR) before the grid VSSL_CNTNRS is refreshed
    PROCEDURE SEARCH_CHECK (P_SEARCH_CNTNR IN VARCHAR2);
END SPSS8725;
/
SHOW ERRORS

CREATE OR REPLACE PUBLIC SYNONYM SPSS8725 FOR LIB_APX_USR.SPSS8725;

GRANT EXECUTE ON LIB_APX_USR.SPSS8725 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8725 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8725 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS8725 TO CUSTOMS;
