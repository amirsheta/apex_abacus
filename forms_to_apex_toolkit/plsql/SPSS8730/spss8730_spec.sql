-- =============================================================================
-- Package     : SPSS8730             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS8730.fmb (Oracle Forms 12c, Designer module) - declaration inquiry: block DCLTN (DECLARATIONS,
--               query by example on port / provisional number / type / number / date) -> SDO (SEA_DLVY_ORDERS) ->
--               SEA_DLVY_ITEMS; block DCLTN_ITEMS. All read only.
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS, built from f345), page 8730.
--               No record key (P0_PAGE_PK NULL); no DML.
-- Author      : Claude Code
-- Created     : 2026-12-16
-- Version     : 001
-- Purpose     : VERSION -> BLOCK DCLTN (default port, port validation, query check).
-- Parameters  : no I_ / IO_ / O_ prefix; page item P8730_<ITEM> -> P_<ITEM>.
-- Rules       : identifiers <= 30 bytes; no qualified expressions; no BOOLEAN in SQL; no COMMIT / ROLLBACK.
-- Owner       : LIB_APX_USR; public synonym SPSS8730 + EXECUTE grants at the end of this file.
-- Status      : NOT COMPILED. The page grids read DECLARATIONS, DCLTN_TYPES, DCLTN_STATUS, IMPORTERS, DCLTN_ITEMS,
--               SEA_DLVY_ORDERS, SHPG_AGNTS, VSSL_MFSTS, SEA_DLVY_ITEMS, VSSL_BL_ITEMS, VSSL_CNTNRS, CNTNR_TYPES,
--               VSSL_BLS (SELECT granted to CUSTOMS, the parsing schema); the package reads SD_PORTS; EXECUTE on FORMS_APX.
-- History     : 2026-12-16 Claude Code 001 Initial migration (steps 02 - 04)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8730 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';

   FUNCTION PKG_VERSION
      RETURN VARCHAR2;

   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8730';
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
    -- BLOCK DCLTN
    -- =========================================================================
    -- Source: DCLTN.WHEN-CREATE-RECORD (:PORT_CD4 := :PARAMETER.P_CURR_PORT_CD; SD_PORTS.PORT_NAME)
    -- APEX  : Before Header process WHEN-CREATE-RECORD (only while the port item is empty)
    PROCEDURE WHEN_CREATE_RECORD (P_PORT_CD4          IN OUT VARCHAR2,
                                  P_L_SDP_PORT_NAME   IN OUT VARCHAR2,
                                  P_CURR_PORT_CD      IN     VARCHAR2);

    -- Source: DCLTN.PORT_CD4.WHEN-VALIDATE-ITEM (SD_PORTS PORT_STATUS 1 else STR.DISPARBMSG(18, 200))
    -- APEX  : DA "PORT_CD4 WHEN-VALIDATE-ITEM" (change); the name is an Additional Output of the Popup LOV
    FUNCTION PORT_CD4_VALIDATION (P_PORT_CD4 IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: DCLTN.PORT_CD4 Required (MSGGETTEXT 78) + DCLTN_DT.WHEN-VALIDATE-ITEM before the execute query
    -- APEX  : DA "SEARCH" before the grid DCLTN is refreshed
    PROCEDURE SEARCH_CHECK (P_PORT_CD4 IN VARCHAR2, P_DCLTN_DT IN VARCHAR2);
END SPSS8730;
/
SHOW ERRORS

CREATE OR REPLACE PUBLIC SYNONYM SPSS8730 FOR LIB_APX_USR.SPSS8730;

GRANT EXECUTE ON LIB_APX_USR.SPSS8730 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8730 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8730 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS8730 TO CUSTOMS;
