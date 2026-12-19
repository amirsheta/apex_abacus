-- =============================================================================
-- Package     : SPSS8700             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS8700.fmb (Oracle Forms 12c, Designer module) - manifest / BL / container / item inquiry:
--               control block SEARCH_PERIOD (port, manifest type, Hijri period, BL number, container mark, item mark)
--               and five query-only blocks in the tab canvas CG$M_TAB_1 (VSSL_MFSTS, VSSL_CNTNRS, VSSL_BLS,
--               VSSL_BL_ITEMS, BL_OWNER); the BL block shows its transfer voyage / delivery order / declaration /
--               storage request / load permit in the tab canvas CG$TAB_1 (POST-QUERY FILL_* program units).
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS, built from f345), page 8700.
--               No record key (P0_PAGE_PK NULL), no DML.
-- Author      : Claude Code
-- Created     : 2026-12-16
-- Version     : 001
-- Purpose     : VERSION -> FORM LEVEL -> BLOCK SEARCH_PERIOD -> BLOCK VSSL_BLS (BL details).
-- Parameters  : no I_ / IO_ / O_ prefix; page item P8700_<ITEM> -> P_<ITEM>; LOV values stay VARCHAR2.
-- Rules       : identifiers <= 30 bytes; no qualified expressions; no BOOLEAN in SQL; no COMMIT / ROLLBACK.
-- Owner       : LIB_APX_USR; public synonym SPSS8700 + EXECUTE grants at the end of this file.
-- Status      : NOT COMPILED. Needs SELECT on VSSL_MFSTS, VSSL_CNTNRS, VSSL_BLS, VSSL_BL_ITEMS, BL_OWNERS, SD_PORTS,
--               SHIPS, COUNTRIES, SHPG_AGNTS, CNTNR_TYPES, FORIEGN_PORTS, SEA_GOODS_TYPES, PKG_TYPES, IMPORTERS,
--               SHPMTS_TRNFR_MFSTS, SHPMTS_TRNFR_ITEMS, BA_STRG_REQ_ITEMS, TRANSHP_ITEMS, SEA_DLVY_ITEMS,
--               SEA_DLVY_ORDERS, DECLARATIONS, DCLTN_TYPES, DCLTN_STATUS, STATS_DCLTNS, CG_REF_CODES (granted to
--               CUSTOMS too: the grid queries of page 8700 run in the parsing schema); EXECUTE on FORMS_APX.
-- History     : 2026-12-16 Claude Code 001 Initial migration (steps 02 - 04)
--               2026-12-19 Claude Code 002 ADJ_FUNS by the current tab (P8700_CURRENT_TAB = :GLOBAL.CUR_TAB)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8700 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '002';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '002';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '002';

   FUNCTION PKG_VERSION
      RETURN VARCHAR2;

   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8700';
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
    -- FORM LEVEL
    -- =========================================================================
    -- Source: SEARCH_PERIOD.WHEN-NEW-RECORD-INSTANCE (port of the user; port 34 -> 30 and the tab pages
    --         CG$TAB_PAGE_4 / CG$TAB_PAGE_5 hidden; SD_PORTS.PORT_NAME)
    -- APEX  : Process "WHEN-NEW-RECORD-INSTANCE" (Before Header)
    PROCEDURE WHEN_NEW_RECORD_INSTANCE (P_PORT_CD        IN OUT VARCHAR2,
                                        P_PORT_NAME      IN OUT VARCHAR2,
                                        P_CURR_PORT_CD   IN     VARCHAR2);

    -- Source: SEARCH_PERIOD.WHEN-NEW-RECORD-INSTANCE (SET_TAB_PAGE_PROPERTY CG$TAB_PAGE_4 / 5 VISIBLE false for port 34)
    -- APEX  : display condition of the regions CG_TAB_PAGE_4 / CG_TAB_PAGE_5
    FUNCTION STORAGE_TABS_VISIBLE (P_CURR_PORT_CD IN VARCHAR2)
       RETURN BOOLEAN;

    -- =========================================================================
    -- BLOCK SEARCH_PERIOD
    -- =========================================================================
    -- Source: SEARCH_PERIOD.PORT_CD (Required) + PORT_CD.WHEN-VALIDATE-ITEM (STR.DISPARBMSG 18/200),
    --         MFST_TYPE (Required), PERIOD_STRT / PERIOD_END.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE)
    -- APEX  : DA "SEARCH" (button SEARCH / ITEM_MARK KEY-NEXT-ITEM) before the grids are refreshed
    PROCEDURE SEARCH_CHECK (P_PORT_CD       IN VARCHAR2,
                            P_MFST_TYPE     IN VARCHAR2,
                            P_PERIOD_STRT   IN VARCHAR2,
                            P_PERIOD_END    IN VARCHAR2);

    -- =========================================================================
    -- BLOCK VSSL_BLS (BL details, tab canvas CG$TAB_1)
    -- =========================================================================
    -- Source: VSSL_BLS.POST-QUERY -> PU FILL_STRG_REQ, FILL_VYG, FILL_LOAD_PERMIT, FILL_DLVY_ORDER, FILL_DCLTN
    -- APEX  : DA "VSSL_BLS SELECTION" (selection change of the BL grid) -> the items of the tab pages CG_TAB_PAGE_1..5
    PROCEDURE BL_DETAILS (P_BL_ROW_ID             IN  VARCHAR2,
                          P_PORT_CD               IN  VARCHAR2,
                          P_MFST_TYPE             IN  VARCHAR2,
                          P_CURR_PORT_CD          IN  VARCHAR2,
                          P_VYG_NBR               OUT VARCHAR2,
                          P_VYG_DT                OUT VARCHAR2,
                          P_VYG_MFST_NBR          OUT VARCHAR2,
                          P_VYG_MFST_DT           OUT VARCHAR2,
                          P_DO_NBR                OUT VARCHAR2,
                          P_DO_ISS_DT             OUT VARCHAR2,
                          P_DLVY_SHPG_AGNT_NBR    OUT VARCHAR2,
                          P_DLVY_SHPG_AGNT_NAME   OUT VARCHAR2,
                          P_DCLTN_NBR             OUT VARCHAR2,
                          P_DCLTN_DT              OUT VARCHAR2,
                          P_DCLTN_TYPE_NAME       OUT VARCHAR2,
                          P_DCLTN_STA             OUT VARCHAR2,
                          P_STRG_REQ_NBR          OUT VARCHAR2,
                          P_STRG_REQ_DT           OUT VARCHAR2,
                          P_PERMIT_NBR            OUT VARCHAR2,
                          P_PERMIT_DT             OUT VARCHAR2);

    -- =========================================================================
    -- FUNCTIONS (side menu)
    -- =========================================================================
    -- Source: PU ADJ_FUNS (DSP_BL_CNTNRS on the tab VSSL_BLS, DSP_CNTNR_BLS on the tab VSSL_CNTNRS, :GLOBAL.CUR_TAB)
    -- APEX  : page 0 application process ADJ_FUNS (FUNCS button); P_CURRENT_TAB = P8700_CURRENT_TAB (static id of the tab)
    FUNCTION ADJ_FUNS (P_CURRENT_TAB IN VARCHAR2)
       RETURN VARCHAR2;
END SPSS8700;
/
SHOW ERRORS

CREATE OR REPLACE PUBLIC SYNONYM SPSS8700 FOR LIB_APX_USR.SPSS8700;

GRANT EXECUTE ON LIB_APX_USR.SPSS8700 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8700 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8700 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS8700 TO CUSTOMS;
