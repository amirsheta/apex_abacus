-- =============================================================================
-- Package     : SPSS6100             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS6100.fmb (Oracle Forms 12c, Designer module SPSS6100_PROD) - maintenance of open and left
--               (abandoned) bills of lading of an inward manifest: the manifest VSSL_MFSTS (MFST_TYPE 1, query only),
--               its BLs VSSL_BLS of the chosen BL domain (BLS_DOMAIN, PU SET_REQ_BLS_QRY; the user ticks INCLUDE_FLAG),
--               an action SEA_BL_ACTNS for every ticked BL (ON-INSERT + timer -> PU SAVE_ALL_SELECTED_BLS: new BL
--               status, ACTIVITY) with its report SEA_BL_ACTN_RPTS (PRE-INSERT number, ACTIVITY), and the side menu
--               (PU EXEC_FUNS: CD30_BL_CHK_ALL, TRNFR_TO_LEFT, CONFIRM_TRNFR_TO_LEFT, the BL list forms).
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS, built from f345), page 6100
--               (fetch-only Form region VSSL_MFSTS + Region Display Selector: editable Interactive Grid VSSL_BLS
--               (INCLUDE_FLAG only), Static region SEA_BL_ACTNS with the report items SEA_BL_ACTN_RPTS, read-only
--               Interactive Grid of the actions taken); search = the Popup LOV of MFST_NBR (no search page, spec D1)
-- Author      : Claude Code
-- Created     : 2026-12-08
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> f345 HELPERS -> BLOCK VSSL_MFSTS -> BLOCK VSSL_BLS -> BLOCKS SEA_BL_ACTNS /
--               SEA_BL_ACTN_RPTS -> FUNCTIONS. No UI state: every value comes in as a parameter; the ticked BLs are
--               the APEX collection SPSS6100_SELECTED_BLS (Forms: INCLUDE_FLAG of the block records, spec D3).
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P6100_<ITEM> -> P_<ITEM>; grid columns keep their names;
--               application items keep their names. Inside SQL a parameter is qualified with its member name.
-- Dates       : MFST_DT, RPT_DT, REF_DT are Hijri dates shown as text in FORMS_APX.HIJRI_DATE_FORMAT.
-- Messages    : STR.DISPARBMSG(18, n) = FORMS_APX.ARABIC_MESSAGE / DISPLAY_ARABIC_ERROR; Forms literals verbatim.
-- Rules       : identifiers <= 30 bytes; no qualified expressions; no BOOLEAN in SQL; no COMMIT / ROLLBACK.
-- Owner       : LIB_APX_USR; public synonym SPSS6100 + EXECUTE grants at the end of this file.
-- Status      : NOT COMPILED. Needs SELECT on VSSL_MFSTS, SD_PORTS, SHIPS, SHPG_AGNTS, BL_OWNERS, SEA_BL_ACTN_TYPES,
--               SEA_RPT_TYPES, SEA_DLVY_ITEMS, VSSL_BL_ITEMS, VSSL_CNTNRS, CSTMS_INSTS, VHCL_TRANSACTIONS, RET_REPS,
--               SC_PORT_SETTING, APEX_APPLICATION_PAGE_ITEMS; SELECT, UPDATE on VSSL_BLS; SELECT, INSERT, UPDATE on
--               SEA_BL_ACTNS; SELECT, INSERT on SEA_BL_ACTN_RPTS; INSERT on LFT_BILLS, LFT_ITEMS; EXECUTE on
--               ACTIVITY_DB, GNRL, HAWKMA, HIJDATE_DB, FORMS_APX, APEX_COLLECTION.
-- History     : 2026-12-08 Claude Code 001 Initial migration (steps 02 - 04)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS6100 AS
   -- 002 2026-12-15 Claude Code: links to other form pages send request CALLER_PARAMETERS (SCREEN ENTRY RESET
   --     keeps the caller parameters of the URL; scripts/screen_entry_reset.py)
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '002';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '002';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '002';

   FUNCTION PKG_VERSION
      RETURN VARCHAR2;

   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS6100';
   V_LAST_MODIFY_DT    VARCHAR2 (10) := '15-12-2026';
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
    -- APEX  : Process "P0_PAGE_PK CHECK" (Before Header): P0_PAGE_PK = ROWID of VSSL_MFSTS, else NULL
    PROCEDURE P0_PAGE_PK_CHECK (P_PAGE_PK IN OUT VARCHAR2);

    -- =========================================================================
    -- BLOCK VSSL_MFSTS
    -- =========================================================================
    -- Source: FORM.WHEN-NEW-FORM-INSTANCE (:PARAMETER.P_MFST_PORT_CD / P_MFST_NBR / P_MFST_DT -> EXECUTE_QUERY)
    -- APEX  : Process "WHEN-NEW-FORM-INSTANCE" (Before Header, only while P0_PAGE_PK is NULL)
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_MFST_PORT_CD IN     NUMBER,
                                      P_MFST_NBR      IN     NUMBER,
                                      P_MFST_DT       IN     VARCHAR2,
                                      P_PAGE_PK       IN OUT VARCHAR2);

    -- Source: VSSL_MFSTS.WHEN-NEW-RECORD-INSTANCE (port of the user; entrable only for P_CURR_PORT_CD NULL / 99)
    PROCEDURE WHEN_CREATE_RECORD (P_CURR_PORT_CD IN     NUMBER,
                                  P_PORT_CD      IN OUT NUMBER,
                                  P_PORT_NAME       OUT VARCHAR2);

    -- Source: VSSL_MFSTS.POST-QUERY (CGFK lookups of the ship, the shipping agent and the port)
    PROCEDURE POST_QUERY (P_PAGE_PK          IN     VARCHAR2,
                          P_PORT_NAME           OUT VARCHAR2,
                          P_VSSL_ARBC_NAME2     OUT VARCHAR2,
                          P_AGNT_ARBC_NAME      OUT VARCHAR2);

    -- Source: VSSL_MFSTS.PORT_CD.WHEN-VALIDATE-ITEM (18-200)
    FUNCTION PORT_CD_VALIDATION (P_PORT_CD IN NUMBER)
       RETURN VARCHAR2;

    -- Source: VSSL_MFSTS.MFST_NBR.KEY-NEXT-ITEM (no manifest of the port / type 1 -> 18-570)
    FUNCTION MFST_NBR_VALIDATION (P_PORT_CD  IN NUMBER,
                                  P_MFST_NBR IN NUMBER,
                                  P_MFST_DT  IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: VSSL_MFSTS.PRE-QUERY + KEY-NEXT-ITEM / CALL_MFSTS_LOV (EXECUTE_QUERY of the chosen manifest, type 1)
    -- APEX  : Process "EXECUTE-QUERY" -> P0_PAGE_PK
    FUNCTION PRE_QUERY (P_PORT_CD  IN NUMBER,
                        P_MFST_NBR IN NUMBER,
                        P_MFST_DT  IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: VSSL_MFSTS.BLS_DOMAIN.WHEN-VALIDATE-ITEM (6, 9: actions / reports query only; 10, 11: delete only)
    -- APEX  : display condition of the region SEA_BL_ACTNS, read-only condition of the grid column INCLUDE_FLAG
    FUNCTION ACTIONS_ALLOWED (P_BLS_DOMAIN IN NUMBER)
       RETURN BOOLEAN;

    -- =========================================================================
    -- BLOCK VSSL_BLS
    -- =========================================================================
    -- Source: VSSL_BLS.INCLUDE_FLAG (ticked BLs) -> APEX collection SPSS6100_SELECTED_BLS
    -- APEX  : Process "VSSL_BLS - Save Interactive Grid Data" (PL/SQL code, one call per changed row)
    PROCEDURE VSSL_BLS_SAVE_ROW (APEX$ROW_STATUS IN VARCHAR2,
                                 ROW_ID          IN VARCHAR2,
                                 INCLUDE_FLAG    IN NUMBER);

    -- APEX  : Process "SELECTED BLS RESET" (another manifest / BL domain: Forms re-queries the block, every
    --         INCLUDE_FLAG is empty again)
    PROCEDURE SELECTED_BLS_RESET (P_PAGE_PK    IN VARCHAR2,
                                  P_BLS_DOMAIN IN NUMBER);

    -- =========================================================================
    -- BLOCKS SEA_BL_ACTNS / SEA_BL_ACTN_RPTS
    -- =========================================================================
    -- Source: SEA_BL_ACTNS.ACTN_CD.WHEN-VALIDATE-ITEM (RECORD_STA 1, the codes of the BL domain -> 18-600)
    FUNCTION ACTN_CD_VALIDATION (P_BLS_DOMAIN IN NUMBER,
                                 P_ACTN_CD    IN NUMBER)
       RETURN VARCHAR2;

    -- Source: SEA_BL_ACTNS.ACTN_CD.WHEN-VALIDATE-ITEM / KEY-LISTVAL (report type, issuing committee, report date
    --         defaults of the action; the action description is the Additional Output of the Popup LOV)
    PROCEDURE ACTN_CD_VALIDATE_ITEM (P_ACTN_CD           IN     NUMBER,
                                     P_RPT_TYPE_CD       IN OUT NUMBER,
                                     P_RPT_TYPE_DESC        OUT VARCHAR2,
                                     P_RESPONS_COMMTE_CD IN OUT NUMBER,
                                     P_RPT_DT            IN OUT VARCHAR2);

    -- Source: SEA_BL_ACTN_RPTS.RPT_TYPE_CD.WHEN-VALIDATE-ITEM (18-11 / 18-605)
    FUNCTION RPT_TYPE_CD_VALIDATION (P_BLS_DOMAIN  IN NUMBER,
                                     P_ACTN_CD     IN NUMBER,
                                     P_RPT_TYPE_CD IN NUMBER)
       RETURN VARCHAR2;

    -- Source: SEA_BL_ACTN_RPTS.RPT_TYPE_CD.WHEN-VALIDATE-ITEM (issuing committee of the report type, date today)
    PROCEDURE RPT_TYPE_CD_VALIDATE_ITEM (P_ACTN_CD           IN     NUMBER,
                                         P_RPT_TYPE_CD       IN     NUMBER,
                                         P_RESPONS_COMMTE_CD IN OUT NUMBER,
                                         P_RPT_DT            IN OUT VARCHAR2);

    -- Source: PU VALIDATE_RPT (SEA_BL_ACTNS.PRE-INSERT: a report is required for the actions 1, 4-7, 13, 14 -> 18-595;
    --         action 14 needs the vehicle card in VHCL_TRANSACTIONS) + REF_NBR.WHEN-VALIDATE-ITEM (REF_DT required)
    FUNCTION VALIDATE_RPT (P_ACTN_CD     IN NUMBER,
                           P_RPT_TYPE_CD IN NUMBER,
                           P_REF_NBR     IN VARCHAR2,
                           P_REF_DT      IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SEA_BL_ACTNS.ON-INSERT + WHEN-TIMER-EXPIRED SAVE_TIMER -> PU SAVE_ALL_SELECTED_BLS / GET_SELECTED_BLS,
    --         SEA_BL_ACTN_RPTS.PRE-INSERT (number GNRL SEA_BL_RPT_SEQ, ACTIVITY 18-6-1), PU VALIDATE_RPT (HAWKMA)
    -- APEX  : Process "SAVE ACTION" (After Submit, request SAVE with an action)
    PROCEDURE SAVE_ACTION (P_PAGE_PK           IN     VARCHAR2,
                           P_BLS_DOMAIN        IN     NUMBER,
                           P_ACTN_CD           IN     NUMBER,
                           P_ACTN_RSN          IN     VARCHAR2,
                           P_ACTN_NOTE         IN     VARCHAR2,
                           P_RPT_TYPE_CD       IN     NUMBER,
                           P_RPT_DT            IN     VARCHAR2,
                           P_REF_NBR           IN     VARCHAR2,
                           P_REF_DT            IN     VARCHAR2,
                           P_RESPONS_COMMTE_CD IN     NUMBER,
                           P_RPT_NOTE          IN     VARCHAR2,
                           P_CURR_PORT_CD      IN     NUMBER,
                           SSO_APP_USER        IN     VARCHAR2,
                           P_GLOBAL_V_WS_ID    IN     VARCHAR2,
                           P_MESSAGE              OUT VARCHAR2);

    -- =========================================================================
    -- FUNCTIONS (side menu)
    -- =========================================================================
    -- Source: PU ADJ_FUNS (comma list of the allowed function codes)
    FUNCTION ADJ_FUNS (P_PAGE_PK    IN VARCHAR2,
                       P_BL_ROW_ID  IN VARCHAR2,
                       P_BLS_DOMAIN IN NUMBER,
                       P_JOB_ID     IN NUMBER,
                       P_CLASS_CD   IN NUMBER)
       RETURN VARCHAR2;

    -- APEX  : DA "<CODE> EXECUTE-FUNCTION" (FOS) -> P6100_CONFIRM_TEXT
    PROCEDURE CHECK_FUNCTION (FUNCTION_CODE  IN     VARCHAR2,
                              P_PAGE_PK      IN     VARCHAR2,
                              P_BL_ROW_ID    IN     VARCHAR2,
                              P_BLS_DOMAIN   IN     NUMBER,
                              P_JOB_ID       IN     NUMBER,
                              P_CLASS_CD     IN     NUMBER,
                              P_CONFIRM_TEXT    OUT VARCHAR2);

    -- Source: TMPLT EXECUTE_FUNCTION: EXEC_FUNS of a data function (submit) or the LOV form of the current BL
    -- APEX  : DA "FUNCTION CONFIRMED" (FOS) -> P6100_CALL_URL / P6100_CALL_TARGET (SUBMIT / DIALOG / NONE)
    PROCEDURE CALL_FUNCTION (FUNCTION_CODE  IN     VARCHAR2,
                             P_PAGE_PK      IN     VARCHAR2,
                             P_BL_ROW_ID    IN     VARCHAR2,
                             P_BLS_DOMAIN   IN     NUMBER,
                             P_JOB_ID       IN     NUMBER,
                             P_CLASS_CD     IN     NUMBER,
                             APP_ID         IN     NUMBER,
                             P_CALL_URL        OUT VARCHAR2,
                             P_CALL_TARGET     OUT VARCHAR2);

    -- Source: PU EXEC_FUNS (CD30_BL_CHK_ALL -> PU CHK_ALL_BLS; TRNFR_TO_LEFT -> PU TRNFR_ALL_SELECTED_BLS /
    --         GET_TRNFR_BLS; CONFIRM_TRNFR_TO_LEFT -> PU CONFIRM_TRNFR_TO_LEFT / INSERT_LFT_BLS)
    -- APEX  : Process "EXECUTE-FUNCTION" (After Submit, request EXECUTE_FUNCTION)
    PROCEDURE EXEC_FUNS (FUNCTION_CODE    IN     VARCHAR2,
                         P_PAGE_PK        IN     VARCHAR2,
                         P_BLS_DOMAIN     IN     NUMBER,
                         P_JOB_ID         IN     NUMBER,
                         P_CLASS_CD       IN     NUMBER,
                         P_ACTN_CD        IN     NUMBER,
                         P_ACTN_RSN       IN     VARCHAR2,
                         P_ACTN_NOTE      IN     VARCHAR2,
                         P_CURR_PORT_CD   IN     NUMBER,
                         SSO_APP_USER     IN     VARCHAR2,
                         P_GLOBAL_V_WS_ID IN     VARCHAR2,
                         P_MESSAGE           OUT VARCHAR2);
END SPSS6100;
/
SHOW ERRORS

CREATE OR REPLACE PUBLIC SYNONYM SPSS6100 FOR LIB_APX_USR.SPSS6100;
GRANT EXECUTE ON LIB_APX_USR.SPSS6100 TO LIB_USR;
GRANT EXECUTE ON LIB_APX_USR.SPSS6100 TO SECURITY_DEFAULT;
GRANT EXECUTE ON LIB_APX_USR.SPSS6100 TO SECURITY_PROD;
GRANT EXECUTE ON LIB_APX_USR.SPSS6100 TO CUSTOMS;
