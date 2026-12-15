-- =============================================================================
-- Package     : SPSS6200             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS6200.fmb (Oracle Forms 12c, Designer module SPSS6200) - maintenance of open and left (abandoned)
--               bills of lading that came by a transfer voyage: the transfer letter SHPMTS_TRNFR_LETRS (source port +
--               voyage, destination = the user's port, query only), its transfer manifests SHPMTS_TRNFR_MFSTS, their BLs
--               (SHPMTS_TRNFR_ITEMS -> VSSL_BLS of the chosen BL domain; the user ticks BL_INCLUDE_FLAG), an action
--               SEA_BL_ACTNS for every ticked BL (ON-INSERT + timer -> PU SAVE_ALL_SELECTED_BLS: new BL status,
--               ACTIVITY) with its report SEA_BL_ACTN_RPTS (PRE-INSERT number, ACTIVITY), and the side menu (PU EXEC_FUNS).
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS, built from f345), page 6200
--               (fetch-only Form region TRNF_LTRS + Region Display Selector: read-only grid TRNFR_MFSTS, editable grid
--               TRNFR_ITEMS (BL_INCLUDE_FLAG only), Static regions SEA_BL_ACTNS / SEA_BL_ACTN_RPTS, read-only grid of
--               the actions taken); search page 620001 = LOV form LOV_SEA_TRNFR_VYGS
-- Author      : Claude Code
-- Created     : 2026-12-08
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> f345 HELPERS -> BLOCK TRNF_LTRS -> BLOCK TRNFR_ITEMS -> BLOCKS SEA_BL_ACTNS /
--               SEA_BL_ACTN_RPTS -> FUNCTIONS. No UI state: every value comes in as a parameter; the ticked BLs are
--               the APEX collection SPSS6200_SELECTED_BLS (ROWIDs of VSSL_BLS; Forms: BL_INCLUDE_FLAG, spec D3).
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P6200_<ITEM> -> P_<ITEM>; grid columns keep their names;
--               application items keep their names. Inside SQL a parameter is qualified with its member name.
-- Dates       : VYG_DT, RPT_DT, REF_DT are Hijri dates shown as text in FORMS_APX.HIJRI_DATE_FORMAT.
-- Messages    : STR.DISPARBMSG(18, n) = FORMS_APX.ARABIC_MESSAGE / DISPLAY_ARABIC_ERROR; Forms literals verbatim.
-- Rules       : identifiers <= 30 bytes; no qualified expressions; no BOOLEAN in SQL; no COMMIT / ROLLBACK.
-- Owner       : LIB_APX_USR; public synonym SPSS6200 + EXECUTE grants at the end of this file.
-- Status      : NOT COMPILED. Needs SELECT on SHPMTS_TRNFR_LETRS, SHPMTS_TRNFR_MFSTS, SHPMTS_TRNFR_ITEMS, SD_PORTS,
--               SEA_BL_ACTN_TYPES, SEA_RPT_TYPES, SEA_DLVY_ITEMS, VSSL_BL_ITEMS, RET_REPS, SC_PORT_SETTING,
--               APEX_APPLICATION_PAGE_ITEMS; SELECT, UPDATE on VSSL_BLS; SELECT, INSERT, UPDATE on SEA_BL_ACTNS;
--               SELECT, INSERT on SEA_BL_ACTN_RPTS; INSERT on LFT_BILLS, LFT_ITEMS; EXECUTE on ACTIVITY_DB, GNRL,
--               HIJDATE_DB, FORMS_APX, APEX_COLLECTION.
-- History     : 2026-12-08 Claude Code 001 Initial migration (steps 02 - 04)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS6200 AS
   -- 002 2026-12-15 Claude Code: links to other form pages send request CALLER_PARAMETERS (SCREEN ENTRY RESET
   --     keeps the caller parameters of the URL; scripts/screen_entry_reset.py)
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '002';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '002';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '002';

   FUNCTION PKG_VERSION
      RETURN VARCHAR2;

   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS6200';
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
    -- APEX  : Process "P0_PAGE_PK CHECK" (Before Header): P0_PAGE_PK = ROWID of SHPMTS_TRNFR_LETRS, else NULL
    PROCEDURE P0_PAGE_PK_CHECK (P_PAGE_PK      IN OUT VARCHAR2,
                                P_CURR_PORT_CD IN     NUMBER);

    -- =========================================================================
    -- BLOCK TRNF_LTRS
    -- =========================================================================
    -- Source: TRNF_LTRS.POST-QUERY (CGFK TV_SDP_FK: name of the source port)
    PROCEDURE POST_QUERY (P_PAGE_PK   IN     VARCHAR2,
                          P_PORT_NAME    OUT VARCHAR2);

    -- Source: TRNF_LTRS.L_STL_SRCE_PORT_CD.WHEN-VALIDATE-ITEM (PORT_STATUS 1 -> 18-200)
    FUNCTION L_STL_SRCE_PORT_CD_VALIDATION (P_L_STL_SRCE_PORT_CD IN NUMBER)
       RETURN VARCHAR2;

    -- Source: TRNF_LTRS.L_STL_VYG_NBR.KEY-NEXT-ITEM (no letter of the voyage to the user's port -> 18-550)
    FUNCTION L_STL_VYG_NBR_VALIDATION (P_L_STL_SRCE_PORT_CD IN NUMBER,
                                       P_L_STL_VYG_NBR      IN NUMBER,
                                       P_L_STL_VYG_DT       IN VARCHAR2,
                                       P_CURR_PORT_CD       IN NUMBER)
       RETURN VARCHAR2;

    -- Source: TRNF_LTRS.PRE-QUERY + L_STL_VYG_NBR.KEY-NEXT-ITEM / CALL_VYG_LOV (EXECUTE_QUERY of the voyage; block
    --         WHERE DEST_PORT_CD = NVL(:PARAMETER.P_CURR_PORT_CD, DEST_PORT_CD))
    -- APEX  : Process "EXECUTE-QUERY" -> P0_PAGE_PK
    FUNCTION PRE_QUERY (P_L_STL_SRCE_PORT_CD IN NUMBER,
                        P_L_STL_VYG_NBR      IN NUMBER,
                        P_L_STL_VYG_DT       IN VARCHAR2,
                        P_CURR_PORT_CD       IN NUMBER)
       RETURN VARCHAR2;

    -- Source: TRNF_LTRS.BLS_DOMAIN.WHEN-VALIDATE-ITEM (6, 9: actions / reports query only, BL_INCLUDE_FLAG not
    --         updateable) + CALL_ACTN_TYPES_LOV (domains 1 - 5)
    -- APEX  : display condition of the regions SEA_BL_ACTNS / SEA_BL_ACTN_RPTS
    FUNCTION ACTIONS_ALLOWED (P_BLS_DOMAIN IN NUMBER)
       RETURN BOOLEAN;

    -- =========================================================================
    -- BLOCK TRNFR_ITEMS
    -- =========================================================================
    -- Source: TRNFR_ITEMS.BL_INCLUDE_FLAG (ticked BLs) -> APEX collection SPSS6200_SELECTED_BLS
    -- APEX  : Process "TRNFR_ITEMS - Save Interactive Grid Data" (PL/SQL code, one call per changed row)
    PROCEDURE TRNFR_ITEMS_SAVE_ROW (APEX$ROW_STATUS  IN VARCHAR2,
                                    ROW_ID           IN VARCHAR2,
                                    BL_INCLUDE_FLAG  IN NUMBER);

    -- APEX  : Process "SELECTED BLS RESET" (another voyage / BL domain: Forms re-queries the block, every
    --         BL_INCLUDE_FLAG is empty again)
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

    -- Source: SEA_BL_ACTNS.PRE-INSERT (a report is required for the actions 1, 4-7 -> 18-595), ACTN_CD.WHEN-VALIDATE-ITEM
    --         (REF_NBR Required for the actions 4, 5, 6, 12) + REF_NBR.WHEN-VALIDATE-ITEM (REF_DT required)
    FUNCTION VALIDATE_RPT (P_ACTN_CD     IN NUMBER,
                           P_RPT_TYPE_CD IN NUMBER,
                           P_REF_NBR     IN VARCHAR2,
                           P_REF_DT      IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SEA_BL_ACTNS.ON-INSERT + WHEN-TIMER-EXPIRED SAVE_TIMER -> PU SAVE_ALL_SELECTED_BLS / GET_SELECTED_BLS,
    --         SEA_BL_ACTN_RPTS.PRE-INSERT (number GNRL SEA_BL_RPT_SEQ, ACTIVITY 18-6-1)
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

    -- APEX  : DA "<CODE> EXECUTE-FUNCTION" (FOS) -> P6200_CONFIRM_TEXT
    PROCEDURE CHECK_FUNCTION (FUNCTION_CODE  IN     VARCHAR2,
                              P_PAGE_PK      IN     VARCHAR2,
                              P_BL_ROW_ID    IN     VARCHAR2,
                              P_BLS_DOMAIN   IN     NUMBER,
                              P_JOB_ID       IN     NUMBER,
                              P_CLASS_CD     IN     NUMBER,
                              P_CONFIRM_TEXT    OUT VARCHAR2);

    -- Source: TMPLT EXECUTE_FUNCTION: EXEC_FUNS of a data function (submit) or the LOV form of the current BL
    -- APEX  : DA "FUNCTION CONFIRMED" (FOS) -> P6200_CALL_URL / P6200_CALL_TARGET (SUBMIT / DIALOG / NONE)
    PROCEDURE CALL_FUNCTION (FUNCTION_CODE  IN     VARCHAR2,
                             P_PAGE_PK      IN     VARCHAR2,
                             P_BL_ROW_ID    IN     VARCHAR2,
                             P_BLS_DOMAIN   IN     NUMBER,
                             P_JOB_ID       IN     NUMBER,
                             P_CLASS_CD     IN     NUMBER,
                             APP_ID         IN     NUMBER,
                             P_CALL_URL        OUT VARCHAR2,
                             P_CALL_TARGET     OUT VARCHAR2);

    -- Source: PU EXEC_FUNS (CD30_BL_CHK_ALL -> PU CHK_ALL_BLS; TRNFR_TO_LEFT -> COMMIT_FORM with :GLOBAL.TRNFR_BLS 1
    --         -> PU SAVE_ALL_SELECTED_BLS (ACTN_STA_CD 2); CONFIRM_TRNFR_TO_LEFT -> PU CONFIRM_TRNFR_TO_LEFT / INSERT_LFT_BLS)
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
END SPSS6200;
/
SHOW ERRORS

CREATE OR REPLACE PUBLIC SYNONYM SPSS6200 FOR LIB_APX_USR.SPSS6200;
GRANT EXECUTE ON LIB_APX_USR.SPSS6200 TO LIB_USR;
GRANT EXECUTE ON LIB_APX_USR.SPSS6200 TO SECURITY_DEFAULT;
GRANT EXECUTE ON LIB_APX_USR.SPSS6200 TO SECURITY_PROD;
GRANT EXECUTE ON LIB_APX_USR.SPSS6200 TO CUSTOMS;
