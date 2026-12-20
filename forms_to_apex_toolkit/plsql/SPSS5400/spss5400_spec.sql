-- =============================================================================
-- Package     : SPSS5400             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS5400.fmb (Oracle Forms 12c, Designer module) - correction of a sea delivery order number / date
--               (window "Sea Dlvy Orders"): SEA_DLVY_ORDERS query only (orders of inward manifests, type 1) + the
--               control block CRRCT_DATA (correct number / date) and the side-menu function CRRCT_DATA (PU EXEC_FUNS,
--               after the technical-support letter of SUPPORT_ENTRY).
-- Target      : Oracle APEX 21.2 / DB 12.1.0.2, application 203530 (SPSS), page 5400 (query-only Form SEA_DLVY_ORDERS +
--               region CRRCT_DATA + Tabs Container CG_TAB_1), search page 540001 (LOV_SEA_DLVY_ORDERS).
-- Author      : Claude Code
-- Created     : 2026-12-16
-- Version     : 002
-- Parameters  : no I_ / IO_ / O_ prefix; page item P5400_X -> P_X; app item clash -> APP_P_X; qualified in SQL.
-- Owner       : LIB_APX_USR; public synonym + grants at the end.
-- Status      : NOT COMPILED. Needs SELECT on SD_PORTS, SHPG_AGNTS, VSSL_MFSTS, SHIPS, BL_OWNERS, DECLARATIONS,
--               DCLTN_STATUS, BRKR_MSTR, SHPMTS_TRNFR_MFSTS, SHPMTS_TRNFR_LETRS, VSSL_BLS, SUPP_TITLES,
--               ACTIVITY_TRANSACTIONS; SELECT, INSERT, UPDATE on SEA_DLVY_ORDERS; SELECT, INSERT, DELETE on
--               SEA_DLVY_ITEMS; SELECT, UPDATE on DECLARATIONS, DCLTN_GATE_TRANS, DCLTN_DLVY_STRGS;
--               EXECUTE on ACTIVITY_DB, SEA_SHPMT, DB_JOURNAL, FORMS_APX.
-- History     : 2026-12-16 Claude Code 001 Initial migration
--               2026-12-20 Claude Code 002 review: DB_JOURNAL.JOURNALING_ON gets the letter port / title as
--               they come from the SUPPORT_ENTRY lists (no TO_NUMBER).
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS5400 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '002';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '002';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '002';

   FUNCTION PKG_VERSION
      RETURN VARCHAR2;

   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS5400';
   V_LAST_MODIFY_DT    VARCHAR2 (10) := '20-12-2026';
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
    -- Source: f345 key check (ROWID of SEA_DLVY_ORDERS, URL-safe from page 540001; block WHERE = manifest type 1)
    -- APEX  : Process "P0_PAGE_PK CHECK" (Before Header)
    PROCEDURE P0_PAGE_PK_CHECK (P_PAGE_PK IN OUT VARCHAR2);

    -- =========================================================================
    -- FORM LEVEL / BLOCK SEA_DLVY_ORDERS  (query only)
    -- =========================================================================
    -- Source: FORM.WHEN-NEW-FORM-INSTANCE (DO_ISS_LOC_CD := P_DO_ISS_LOC, FILL_PORT_FLDS, agent of the agent user,
    --         18-70 for an agent user without agent / broker) + SEA_DLVY_ORDERS.WHEN-NEW-RECORD-INSTANCE
    -- APEX  : Process "WHEN-NEW-FORM-INSTANCE" (Before Header, no record open)
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_DO_ISS_LOC         IN     VARCHAR2,
                                      P_CURR_PORT_CD       IN     NUMBER,
                                      V_USR_TYPE           IN     NUMBER,
                                      APP_P_SHPG_AGNT_NBR  IN     VARCHAR2,
                                      APP_P_BRKR_NBR       IN     VARCHAR2,
                                      P_PORT_CD               OUT VARCHAR2,
                                      P_PORT_NAME             OUT VARCHAR2,
                                      P_DO_ISS_LOC_CD         OUT VARCHAR2,
                                      P_SHPG_AGNT_NBR         OUT VARCHAR2,
                                      P_AGNT_ARBC_NAME        OUT VARCHAR2);

    -- Source: SEA_DLVY_ORDERS.POST-QUERY (CGFK$QRY_SEA_DLVY_ORDERS_SDO_V / SDO_T / SDO_S / SD2 / SDO_D / SDO_B and the
    --         transfer voyage of P_DO_ISS_LOC 3)
    -- APEX  : Process "POST-QUERY" (Before Header, record open)
    PROCEDURE POST_QUERY (P_PAGE_PK         IN     VARCHAR2,
                          P_DO_ISS_LOC      IN     VARCHAR2,
                          P_PORT_NAME          OUT VARCHAR2,
                          P_AGNT_ARBC_NAME     OUT VARCHAR2,
                          P_VSSL_PORT_NAME     OUT VARCHAR2,
                          P_UB_VYG_NBR         OUT VARCHAR2,
                          P_UB_VYG_DT          OUT VARCHAR2,
                          P_VYG_ARVL_DT        OUT VARCHAR2,
                          P_VYG_UNLD_DT        OUT VARCHAR2,
                          P_VM_SHIP_CD         OUT VARCHAR2,
                          P_VSSL_ARBC_NAME     OUT VARCHAR2,
                          P_VM_VYG_NBR         OUT VARCHAR2,
                          P_VM_ARRVL_DT        OUT VARCHAR2,
                          P_VM_UNLD_DT         OUT VARCHAR2,
                          P_OWNER_NAME         OUT VARCHAR2,
                          P_DCLTN_NBR          OUT VARCHAR2,
                          P_DCLTN_DT           OUT VARCHAR2,
                          P_DCLTN_STA_CD       OUT VARCHAR2,
                          P_DCLTN_STA_DESC     OUT VARCHAR2,
                          P_LIC_NBR            OUT VARCHAR2,
                          P_BRKR_NAME          OUT VARCHAR2);

    -- Source: SEA_DLVY_ORDERS.PORT_CD.WHEN-VALIDATE-ITEM (CGFK$CHK_SEA_DLVY_ORDERS_SD3: 'رمز جمرك غير موجود')
    -- APEX  : DA "PORT_CD WHEN-VALIDATE-ITEM" FORMS_APX.CHECK_ERROR(SPSS5400.PORT_CD_VALIDATION(...))
    FUNCTION PORT_CD_VALIDATION (P_PORT_CD IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SEA_DLVY_ORDERS.SHPG_AGNT_NBR.WHEN-VALIDATE-ITEM (CGFK SDO_S) + KEY-NEXT-ITEM (SEA_SHPMT.CHK_AGNT_IS_ACTV)
    -- APEX  : DA "SHPG_AGNT_NBR WHEN-VALIDATE-ITEM"
    FUNCTION SHPG_AGNT_NBR_VALIDATION (P_SHPG_AGNT_NBR IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SEA_DLVY_ORDERS.DO_NBR.KEY-NEXT-ITEM (V_COUNT = 0 -> 18-171)
    -- APEX  : DA "DO_NBR WHEN-VALIDATE-ITEM" first action
    FUNCTION DO_NBR_VALIDATION (P_PORT_CD       IN VARCHAR2,
                                P_SHPG_AGNT_NBR IN VARCHAR2,
                                P_DO_NBR        IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SEA_DLVY_ORDERS.DO_NBR.KEY-NEXT-ITEM (V_COUNT = 1 -> DO_ISS_DT + EXECUTE_QUERY; > 1 -> CALL_DO_LOV)
    -- APEX  : DA "DO_NBR WHEN-VALIDATE-ITEM": P_DO_EXISTS Y = submit EXECUTE_QUERY, M = search page 540001
    PROCEDURE DO_KEY_WHEN_VALIDATE_ITEM (P_PORT_CD       IN     VARCHAR2,
                                         P_SHPG_AGNT_NBR IN     VARCHAR2,
                                         P_DO_NBR        IN     VARCHAR2,
                                         P_DO_ISS_DT        OUT VARCHAR2,
                                         P_DO_EXISTS        OUT VARCHAR2,
                                         P_FOUND_ROW_ID     OUT VARCHAR2);

    -- =========================================================================
    -- BLOCK CRRCT_DATA  (control block)
    -- =========================================================================
    -- Source: CRRCT_DATA.CRRCT_DO_DT.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE)
    -- APEX  : DA "CRRCT_DO_DT WHEN-VALIDATE-ITEM"
    FUNCTION CRRCT_DO_DT_VALIDATION (P_CRRCT_DO_DT IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- FUNCTIONS (PU EXEC_FUNS, side menu)
    -- =========================================================================
    -- Source: PU EXEC_FUNS, first part (record queried + correct number / date entered, else RETURN; 18-408 / 409 / 411)
    -- APEX  : DA "CRRCT_DATA EXECUTE-FUNCTION": P_FUNCTION_PENDING = the function when SUPPORT_ENTRY must open, else N
    PROCEDURE CHECK_FUNCTION (FUNCTION_CODE      IN     VARCHAR2,
                              P_PAGE_PK          IN     VARCHAR2,
                              P_CRRCT_DO_NBR     IN     VARCHAR2,
                              P_CRRCT_DO_DT      IN     VARCHAR2,
                              P_FUNCTION_PENDING    OUT VARCHAR2);

    -- Source: PU EXEC_FUNS, ALERT_MESSAGE of the support letter (:GLOBAL.PORT_NAME / SUPP_TITLE_NAME / LETTER_NBR /
    --         LETTER_DT) shown in USR_CONFIRM
    -- APEX  : DA "SUPPORT_ENTRY DIALOG CLOSED": NULL = no letter (Forms: RAISE FORM_TRIGGER_FAILURE)
    PROCEDURE LETTER_CONFIRM_TEXT (FUNCTION_CODE    IN     VARCHAR2,
                                   G_PORT_CD        IN     VARCHAR2,
                                   G_SUPP_TITLE_CD  IN     VARCHAR2,
                                   G_LETTER_NBR     IN     VARCHAR2,
                                   G_LETTER_DT      IN     VARCHAR2,
                                   P_CONFIRM_TEXT      OUT VARCHAR2);

    -- Source: PU EXEC_FUNS (F_CODE = 'CRRCT_DATA'): journaling on the letter, copy of the order and its items under the
    --         correct number / date, gate / storage links moved, old order status 5, ACTIVITY 18-7-8
    -- APEX  : Process "EXECUTE-FUNCTION" (After Submit, request EXECUTE_FUNCTION); P_PAGE_PK = the new order
    PROCEDURE EXEC_FUNS (FUNCTION_CODE     IN     VARCHAR2,
                         P_PAGE_PK         IN OUT VARCHAR2,
                         P_CRRCT_DO_NBR    IN OUT VARCHAR2,
                         P_CRRCT_DO_DT     IN OUT VARCHAR2,
                         G_PORT_CD         IN     VARCHAR2,
                         G_SUPP_TITLE_CD   IN     VARCHAR2,
                         G_LETTER_NBR      IN     VARCHAR2,
                         G_LETTER_DT       IN     VARCHAR2,
                         P_CURR_PORT_CD    IN     NUMBER,
                         SSO_APP_USER      IN     VARCHAR2,
                         P_GLOBAL_V_WS_ID  IN     VARCHAR2,
                         P_MESSAGE            OUT VARCHAR2);

    -- Source: SPSS5400 PKG_VERSION
    FUNCTION PKG_VERSION
       RETURN VARCHAR2;
END SPSS5400;
/
SHOW ERRORS

CREATE OR REPLACE PUBLIC SYNONYM SPSS5400 FOR LIB_APX_USR.SPSS5400;
GRANT EXECUTE ON LIB_APX_USR.SPSS5400 TO LIB_USR;
GRANT EXECUTE ON LIB_APX_USR.SPSS5400 TO SECURITY_DEFAULT;
GRANT EXECUTE ON LIB_APX_USR.SPSS5400 TO SECURITY_PROD;
GRANT EXECUTE ON LIB_APX_USR.SPSS5400 TO CUSTOMS;
