-- =============================================================================
-- Package     : SPSS5100             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS5100.fmb (Oracle Forms 12c, Designer module) - sea delivery orders (أذونات التسليم):
--               SEA_DLVY_ORDERS (master) + SEA_DLVY_ITEMS (BL items / out-request items), side menu functions
--               (review, reject, accept, cancel accept, (dis)connect declaration, print).
-- Target      : Oracle APEX 21.2 / DB 12.1.0.2, application 203530 (SPSS), page 5100 (Form SEA_DLVY_ORDERS + Tabs
--               Container CG_TAB_1, add items + IG SEA_DLVY_ITEMS), search page 510001 (LOV_SEA_DLVY_ORDERS).
-- Author      : Claude Code
-- Created     : 2026-12-16
-- Version     : 002
-- Parameters  : no I_ / IO_ / O_ prefix; page item P5100_X -> P_X; app item clash -> APP_P_X; qualified in SQL.
-- Owner       : LIB_APX_USR; public synonym + grants at the end.
-- Status      : NOT COMPILED. Needs SELECT on SD_PORTS, SHPG_AGNTS, VSSL_MFSTS, SHIPS, BL_OWNERS, IMPORTERS,
--               DECLARATIONS, DCLTN_STATUS, BRKR_MSTR, STATS_DCLTNS, PORT_CONTRACTORS, DISCHARGE_AREAS,
--               PORT_CNTRCTR_DSCHRG_AREAS, SHPMTS_TRNFR_MFSTS, SHPMTS_TRNFR_LETRS, SHPMTS_TRNFR_ITEMS, VSSL_CNTNRS,
--               BA_OUT_REQS, BA_OUT_ITEMS, BA_STRG_REQ_ITEMS, ACTIVITY_TRANSACTIONS, SC_PORT_SETTING, MWANI_SEND_DATA;
--               SELECT, INSERT, UPDATE, DELETE on SEA_DLVY_ORDERS, SEA_DLVY_ITEMS; UPDATE on VSSL_BLS, VSSL_BL_ITEMS;
--               DELETE on DCLTN_STRGS, DCLTN_DLVY_STRGS; EXECUTE on ACTIVITY_DB, SEA_SHPMT, STRG, GNRL,
--               LIB_USR.MWANI, FORMS_APX.
-- History     : 2026-12-16 Claude Code 001 Initial migration
--               2026-12-20 Claude Code 002 review: DISCNCT_DO_DCLTN / RECNCT_DO_DCLTN / DISCNCT_LAST_DCLTN run the
--               SEA_DLVY_ORDERS.PRE-UPDATE of the Forms COMMIT (18-406/407, ENABLE_DEOAME, ACTIVITY 18-7-2);
--               out request date required in EXIT_REQ_NBR_VALIDATION; add items follow the order's DO_ISS_LOC_CD.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS5100 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '002';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '002';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '002';

   FUNCTION PKG_VERSION
      RETURN VARCHAR2;

   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS5100';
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

    -- Source: SPSS5100 P0_PAGE_PK_CHECK
    PROCEDURE P0_PAGE_PK_CHECK (P_PAGE_PK IN OUT VARCHAR2);

    -- Source: SPSS5100 WHEN_NEW_FORM_INSTANCE
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_DO_PORT_CD    IN     VARCHAR2,
                                      P_DO_SHPG_AGNT  IN     VARCHAR2,
                                      P_DO_NBR        IN     VARCHAR2,
                                      P_DO_DT         IN     VARCHAR2,
                                      P_PAGE_PK       IN OUT VARCHAR2);

    -- Source: SPSS5100 ISSUE_LOCATION
    FUNCTION ISSUE_LOCATION (P_PAGE_PK IN VARCHAR2, P_DO_ISS_LOC IN VARCHAR2)
       RETURN NUMBER;

    -- Source: SPSS5100 WHEN_CREATE_RECORD
    PROCEDURE WHEN_CREATE_RECORD (P_CURR_PORT_CD      IN     NUMBER,
                                  V_USR_TYPE          IN     NUMBER,
                                  APP_P_SHPG_AGNT_NBR IN     NUMBER,
                                  P_ISSUE_LOCATION    IN     NUMBER,
                                  P_PORT_CD              OUT VARCHAR2,
                                  P_PORT_NAME            OUT VARCHAR2,
                                  P_DO_ISS_LOC_CD        OUT NUMBER,
                                  P_MFST_PORT_CD         OUT VARCHAR2,
                                  P_VSSL_PORT_NAME       OUT VARCHAR2,
                                  P_SHPG_AGNT_NBR        OUT VARCHAR2,
                                  P_AGNT_ARBC_NAME       OUT VARCHAR2,
                                  P_DO_STA_CD            OUT NUMBER);

    -- Source: SPSS5100 POST_QUERY
    PROCEDURE POST_QUERY (P_PAGE_PK                 IN     VARCHAR2,
                          P_PORT_NAME                  OUT VARCHAR2,
                          P_AGNT_ARBC_NAME             OUT VARCHAR2,
                          P_VSSL_PORT_NAME             OUT VARCHAR2,
                          P_UB_VYG_NBR                 OUT VARCHAR2,
                          P_UB_VYG_DT                  OUT VARCHAR2,
                          P_VYG_ARVL_DT                OUT VARCHAR2,
                          P_VYG_UNLD_DT                OUT VARCHAR2,
                          P_VM_SHIP_CD                 OUT NUMBER,
                          P_VSSL_ARBC_NAME             OUT VARCHAR2,
                          P_VM_VYG_NBR                 OUT VARCHAR2,
                          P_VM_ARRVL_DT                OUT VARCHAR2,
                          P_VM_UNLD_DT                 OUT VARCHAR2,
                          P_VM_SHPG_AGNT_NBR           OUT NUMBER,
                          P_OWNER_NAME                 OUT VARCHAR2,
                          P_DCLTN_NBR                  OUT NUMBER,
                          P_DCLTN_DT                   OUT VARCHAR2,
                          P_DCLTN_STA_CD               OUT NUMBER,
                          P_DCLTN_STA_DESC             OUT VARCHAR2,
                          P_LIC_NBR                    OUT NUMBER,
                          P_BRKR_NAME                  OUT VARCHAR2,
                          P_L_SD_STATS_NBR             OUT NUMBER,
                          P_L_SD_STATS_DT              OUT VARCHAR2,
                          P_L_SD_STATS_STATUS          OUT NUMBER,
                          P_L_SD_LIC_NBR               OUT NUMBER,
                          P_L_BKM_SD_BRKR_NAME         OUT VARCHAR2,
                          P_L_PC_PORT_CNTRCTR_ANAME    OUT VARCHAR2,
                          P_L_DA_DSCHRG_AREA_ANAME     OUT VARCHAR2);

    -- Source: SPSS5100 RECORD_STATE
    PROCEDURE RECORD_STATE (P_PAGE_PK       IN     VARCHAR2,
                            V_USR_TYPE      IN     NUMBER,
                            P_QUERY_ONLY       OUT VARCHAR2,
                            P_ITEMS_LOCKED     OUT VARCHAR2);

    -- Source: SPSS5100 TAB_VISIBLE
    FUNCTION TAB_VISIBLE (P_TAB        IN VARCHAR2,
                          P_PAGE_PK    IN VARCHAR2,
                          P_ISSUE_LOCATION IN NUMBER)
       RETURN BOOLEAN;

    -- Source: SPSS5100 PORT_CD_VALIDATION
    FUNCTION PORT_CD_VALIDATION (P_PORT_CD IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SPSS5100 SHPG_AGNT_NBR_VALIDATION
    FUNCTION SHPG_AGNT_NBR_VALIDATION (P_SHPG_AGNT_NBR IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SPSS5100 DO_NBR_VALIDATION
    FUNCTION DO_NBR_VALIDATION (P_DO_NBR IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SPSS5100 DO_KEY_WHEN_VALIDATE_ITEM
    PROCEDURE DO_KEY_WHEN_VALIDATE_ITEM (P_PORT_CD       IN     VARCHAR2,
                                         P_SHPG_AGNT_NBR IN     VARCHAR2,
                                         P_DO_NBR        IN     VARCHAR2,
                                         P_DO_ISS_DT     IN OUT VARCHAR2,
                                         P_DO_EXISTS        OUT VARCHAR2,
                                         P_FOUND_ROW_ID     OUT VARCHAR2);

    -- Source: SPSS5100 DO_ISS_DT_VALIDATION
    FUNCTION DO_ISS_DT_VALIDATION (P_DO_ISS_DT IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SPSS5100 MFST_PORT_CD_VALIDATION
    FUNCTION MFST_PORT_CD_VALIDATION (P_MFST_PORT_CD IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SPSS5100 UB_VYG_NBR_VALIDATION
    FUNCTION UB_VYG_NBR_VALIDATION (P_MFST_PORT_CD   IN VARCHAR2,
                                    P_UB_VYG_NBR     IN VARCHAR2,
                                    P_ISSUE_LOCATION IN NUMBER)
       RETURN VARCHAR2;

    -- Source: SPSS5100 VYG_MFST_NBR_VALIDATION
    FUNCTION VYG_MFST_NBR_VALIDATION (P_MFST_PORT_CD   IN VARCHAR2,
                                      P_UB_VYG_NBR     IN VARCHAR2,
                                      P_UB_VYG_DT      IN VARCHAR2,
                                      P_VYG_MFST_NBR   IN VARCHAR2,
                                      P_ISSUE_LOCATION IN NUMBER)
       RETURN VARCHAR2;

    -- Source: SPSS5100 MFST_NBR_VALIDATION
    FUNCTION MFST_NBR_VALIDATION (P_MFST_PORT_CD IN VARCHAR2,
                                  P_MFST_NBR     IN VARCHAR2,
                                  P_MFST_DT      IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SPSS5100 OWNER_NBR_VALIDATION
    FUNCTION OWNER_NBR_VALIDATION (P_MFST_PORT_CD IN VARCHAR2,
                                   P_MFST_TYPE    IN VARCHAR2,
                                   P_MFST_NBR     IN VARCHAR2,
                                   P_MFST_DT      IN VARCHAR2,
                                   P_OWNER_NBR    IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SPSS5100 IMPR_NBR_VALIDATION
    FUNCTION IMPR_NBR_VALIDATION (P_PORT_CD           IN VARCHAR2,
                                  P_IMPR_NBR          IN VARCHAR2,
                                  APP_P_SHPG_AGNT_NBR IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SPSS5100 PORT_CNTRCTR_CD_VALIDATION
    FUNCTION PORT_CNTRCTR_CD_VALIDATION (P_PORT_CD         IN VARCHAR2,
                                         P_PORT_CNTRCTR_CD IN VARCHAR2,
                                         P_DSCHRG_AREA_CD  IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SPSS5100 DSCHRG_AREA_CD_VALIDATION
    FUNCTION DSCHRG_AREA_CD_VALIDATION (P_PORT_CD         IN VARCHAR2,
                                        P_PORT_CNTRCTR_CD IN VARCHAR2,
                                        P_DSCHRG_AREA_CD  IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SPSS5100 PRE_INSERT
    PROCEDURE PRE_INSERT (P_PORT_CD          IN VARCHAR2,
                          P_SHPG_AGNT_NBR    IN VARCHAR2,
                          P_DO_NBR           IN VARCHAR2,
                          P_DO_ISS_DT        IN VARCHAR2,
                          P_MFST_PORT_CD     IN VARCHAR2,
                          P_MFST_NBR         IN VARCHAR2,
                          P_MFST_DT          IN VARCHAR2,
                          P_PORT_CNTRCTR_CD  IN VARCHAR2,
                          P_DSCHRG_AREA_CD   IN VARCHAR2,
                          P_ISSUE_LOCATION   IN NUMBER,
                          V_USR_TYPE         IN NUMBER,
                          P_CURR_PORT_CD     IN NUMBER,
                          SSO_APP_USER       IN VARCHAR2,
                          P_GLOBAL_V_WS_ID   IN VARCHAR2);

    -- Source: SPSS5100 PRE_UPDATE
    PROCEDURE PRE_UPDATE (P_PAGE_PK          IN VARCHAR2,
                          P_PORT_CNTRCTR_CD  IN VARCHAR2,
                          P_DSCHRG_AREA_CD   IN VARCHAR2,
                          V_USR_TYPE         IN NUMBER,
                          P_CURR_PORT_CD     IN NUMBER,
                          SSO_APP_USER       IN VARCHAR2,
                          P_GLOBAL_V_WS_ID   IN VARCHAR2);

    -- Source: SPSS5100 PRE_DELETE
    PROCEDURE PRE_DELETE (P_PAGE_PK          IN VARCHAR2,
                          V_USR_TYPE         IN NUMBER,
                          P_CURR_PORT_CD     IN NUMBER,
                          SSO_APP_USER       IN VARCHAR2,
                          P_GLOBAL_V_WS_ID   IN VARCHAR2);

    -- Source: SPSS5100 ORDER_ROW_ID
    FUNCTION ORDER_ROW_ID (P_PORT_CD       IN VARCHAR2,
                           P_SHPG_AGNT_NBR IN VARCHAR2,
                           P_DO_NBR        IN VARCHAR2,
                           P_DO_ISS_DT     IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SPSS5100 BL_SEQ_VALIDATION
    FUNCTION BL_SEQ_VALIDATION (P_PAGE_PK        IN VARCHAR2,
                                P_ADD_BL_SEQ     IN VARCHAR2,
                                P_ISSUE_LOCATION IN NUMBER,
                                P_CURR_PORT_CD   IN NUMBER)
       RETURN VARCHAR2;

    -- Source: SPSS5100 EXIT_REQ_NBR_VALIDATION
    FUNCTION EXIT_REQ_NBR_VALIDATION (P_PAGE_PK          IN VARCHAR2,
                                      P_ADD_EXIT_REQ_NBR IN VARCHAR2,
                                      P_ADD_EXIT_REQ_DT  IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SPSS5100 ITEMS_ON_INSERT
    PROCEDURE ITEMS_ON_INSERT (P_PAGE_PK          IN     VARCHAR2,
                               P_ADD_BL_SEQ       IN     VARCHAR2,
                               P_ADD_EXIT_REQ_NBR IN     VARCHAR2,
                               P_ADD_EXIT_REQ_DT  IN     VARCHAR2,
                               P_ISSUE_LOCATION   IN     NUMBER,
                               V_USR_TYPE         IN     NUMBER,
                               P_CURR_PORT_CD     IN     NUMBER,
                               SSO_APP_USER       IN     VARCHAR2,
                               P_GLOBAL_V_WS_ID   IN     VARCHAR2,
                               P_MESSAGE             OUT VARCHAR2);

    -- Source: SPSS5100 ITEMS_SAVE_ROW
    PROCEDURE ITEMS_SAVE_ROW (APEX$ROW_STATUS  IN VARCHAR2,
                              ROW_ID           IN VARCHAR2,
                              P_PAGE_PK        IN VARCHAR2,
                              P_ISSUE_LOCATION IN NUMBER,
                              V_USR_TYPE       IN NUMBER,
                              P_CURR_PORT_CD   IN NUMBER,
                              SSO_APP_USER     IN VARCHAR2,
                              P_GLOBAL_V_WS_ID IN VARCHAR2);

    -- Source: SPSS5100 ADJ_FUNS
    FUNCTION ADJ_FUNS (P_PAGE_PK IN VARCHAR2, V_USR_TYPE IN NUMBER)
       RETURN VARCHAR2;

    -- Source: SPSS5100 CHECK_FUNCTION
    PROCEDURE CHECK_FUNCTION (FUNCTION_CODE    IN     VARCHAR2,
                              P_PAGE_PK        IN     VARCHAR2,
                              P_ISSUE_LOCATION IN     NUMBER,
                              V_USR_TYPE       IN     NUMBER,
                              P_CONFIRM_TEXT      OUT VARCHAR2);

    -- Source: SPSS5100 CALL_FUNCTION
    PROCEDURE CALL_FUNCTION (FUNCTION_CODE    IN     VARCHAR2,
                             P_PAGE_PK        IN     VARCHAR2,
                             P_ISSUE_LOCATION IN     NUMBER,
                             V_USR_TYPE       IN     NUMBER,
                             P_CALL_URL          OUT VARCHAR2,
                             P_CALL_TARGET       OUT VARCHAR2);

    -- Source: SPSS5100 EXEC_FUNS
    PROCEDURE EXEC_FUNS (FUNCTION_CODE    IN     VARCHAR2,
                         P_PAGE_PK        IN     VARCHAR2,
                         P_ISSUE_LOCATION IN     NUMBER,
                         V_USR_TYPE       IN     NUMBER,
                         P_CURR_PORT_CD   IN     NUMBER,
                         SSO_APP_USER     IN     VARCHAR2,
                         P_GLOBAL_V_WS_ID IN     VARCHAR2,
                         P_MESSAGE           OUT VARCHAR2);

    -- Source: SPSS5100 PKG_VERSION
    FUNCTION PKG_VERSION
       RETURN VARCHAR2;
END SPSS5100;
/
SHOW ERRORS

CREATE OR REPLACE PUBLIC SYNONYM SPSS5100 FOR LIB_APX_USR.SPSS5100;
GRANT EXECUTE ON LIB_APX_USR.SPSS5100 TO LIB_USR;
GRANT EXECUTE ON LIB_APX_USR.SPSS5100 TO SECURITY_DEFAULT;
GRANT EXECUTE ON LIB_APX_USR.SPSS5100 TO SECURITY_PROD;
GRANT EXECUTE ON LIB_APX_USR.SPSS5100 TO CUSTOMS;
