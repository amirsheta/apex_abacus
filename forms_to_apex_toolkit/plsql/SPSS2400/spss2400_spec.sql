-- =============================================================================
-- Package     : SPSS2400             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS2400.fmb (Oracle Forms 12c, Designer module SPSS2400, title SPSS2400_IN_PORTS) - penalty reports
--               of an incoming sea BL: the BL header VSSL_BLS (base table VSSL_BLS, typed key PORT_CD2 + MFST_NBR +
--               BL_SEQ; Update / Delete Allowed = false) and its action report SEA_BL_ACTN_RPTS (base table
--               SEA_BL_ACTN_RPTS, 1 record, insert / update / delete; key read from SEA_BL_ACTNS ACTN_CD 10 / 11 of the BL).
--               The side menu (PU EXEC_FUNS) sets the penalty status of the BL and moves the report through its states.
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS, built from f345)
--               page 2400 (SPSS2400: Form region VSSL_BLS, query only + Form region SEA_BL_ACTN_RPTS, i/u/d),
--               search page 240001 (LOV forms LOV_VSSL_BLS / LOV_VSSL_MFSTS), LOV LOV_COLL_DURTNS (LOV form LOV_COLL_DURTNS)
-- Author      : Claude Code
-- Created     : 2026-12-01
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> f345 HELPERS -> FORM -> BLOCK VSSL_BLS -> BLOCK SEA_BL_ACTN_RPTS -> FUNCTIONS
--               (docs/f345_reference_standard.md §10). No UI state, no session-state reads: every value comes in as a
--               parameter. The open BL is P0_PAGE_PK (ROWID of VSSL_BLS), its report P2400_RPT_ROW_ID (ROWID of
--               SEA_BL_ACTN_RPTS); the Forms :GLOBAL.PAYMENT_UPDATE is the page item P2400_PAYMENT_UPDATE (Y / N).
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P2400_<ITEM> -> P_<ITEM>; the caller parameters P2400_P_<X> -> P_<X>;
--               application items keep their names. Inside SQL a parameter is qualified with its member name.
-- Dates       : MFST_DT, RPT_DT, REV_DT are Hijri dates shown as text in FORMS_APX.HIJRI_DATE_FORMAT.
-- Messages    : STR.DISPARBMSG(18, n) = FORMS_APX.DISPLAY_ARABIC_ERROR / ARABIC_MESSAGE (CIC_AMSG table); Forms
--               literals verbatim.
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no qualified expressions (18c); no BOOLEAN in SQL;
--               no COMMIT / ROLLBACK (the page commits).
-- Owner       : LIB_APX_USR; public synonym SPSS2400 + EXECUTE grants at the end of this file.
-- Status      : NOT COMPILED. Needs SELECT on VSSL_BLS, VSSL_MFSTS, VSSL_BL_ITEMS, SD_PORTS, SHPG_AGNTS, BL_OWNERS,
--               SEA_RPT_TYPES, BANKS, BANK_BRNCHS, BANK_RCPTS, COLL_DURTNS, SC_SYSTEM_OBJECTS, SC_PORT_SETTING;
--               SELECT, INSERT, UPDATE, DELETE on SEA_BL_ACTN_RPTS, SEA_BL_ACTNS; UPDATE on VSSL_BLS, MFST_FRAMES,
--               VSSL_CNTNRS; EXECUTE on GNRL, ACTIVITY_DB, FORMS_APX; SELECT on APEX_APPLICATION_PAGE_ITEMS /
--               APEX_APPLICATION_PAGES.
-- History     : 2026-12-01 Claude Code 001 Initial migration (steps 02 - 04)
--               2026-12-17 Claude Code 003 ADJ_FUNS parameter P_JOB_ID -> V_JOB_ID (page 0 process ADJ_FUNS maps it to the application item)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS2400 AS
   -- 002 2026-12-15 Claude Code: links to other form pages send request CALLER_PARAMETERS (SCREEN ENTRY RESET
   --     keeps the caller parameters of the URL; scripts/screen_entry_reset.py)
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '003';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '003';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '003';

   FUNCTION PKG_VERSION
      RETURN VARCHAR2;

   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS2400';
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
    -- Source: f345 P0_PAGE_PK (key = ROWID of VSSL_BLS; URL-safe ROWID of the search page 240001)
    -- APEX  : Process "P0_PAGE_PK CHECK" (Before Header)
    PROCEDURE P0_PAGE_PK_CHECK (P_PAGE_PK IN OUT VARCHAR2);

    -- =========================================================================
    -- FORM
    -- =========================================================================
    -- Source: FORM.WHEN-NEW-FORM-INSTANCE (caller parameters P_MFST_PORT_CD, P_MFST_TYPE, P_MFST_NBR, P_MFST_DT,
    --         P_BL_SEQ all given -> EXECUTE_QUERY of the BL); the parameters are cleared once read
    -- APEX  : Process "WHEN-NEW-FORM-INSTANCE" (Before Header)
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_MFST_PORT_CD IN OUT NUMBER,
                                      P_MFST_TYPE    IN OUT NUMBER,
                                      P_MFST_NBR     IN OUT NUMBER,
                                      P_MFST_DT      IN OUT VARCHAR2,
                                      P_BL_SEQ       IN OUT NUMBER,
                                      P_PAGE_PK      IN OUT VARCHAR2);

    -- =========================================================================
    -- BLOCK VSSL_BLS  (BL header, query only)
    -- =========================================================================
    -- Source: VSSL_BLS.WHEN-NEW-RECORD-INSTANCE (empty PORT_CD2: 30 for a dry-port user P_PORT_TYPE = 2, else the
    --         user's port; PORT_NAME)
    -- APEX  : Process "WHEN-CREATE-RECORD" (Before Header, no BL open)
    PROCEDURE WHEN_CREATE_RECORD (P_PORT_TYPE    IN     NUMBER,
                                  P_CURR_PORT_CD IN     NUMBER,
                                  P_PORT_CD2        OUT NUMBER,
                                  P_PORT_NAME       OUT VARCHAR2);

    -- Source: VSSL_BLS.POST-QUERY (CGFK$QRY_VSSL_BLS_VB_VM_FK / _VB_SHAG_FK / _VB_BO_FK)
    -- APEX  : Process "POST-QUERY" (Before Header, a BL open)
    PROCEDURE POST_QUERY (P_PORT_CD2       IN     NUMBER,
                          P_MFST_TYPE      IN     NUMBER,
                          P_MFST_NBR       IN     NUMBER,
                          P_MFST_DT        IN     VARCHAR2,
                          P_SHPG_AGNT_NBR2 IN     NUMBER,
                          P_OWNER_NBR2     IN     NUMBER,
                          P_PORT_NAME         OUT VARCHAR2,
                          P_AGNT_ARBC_NAME    OUT VARCHAR2,
                          P_OWNER_NAME        OUT VARCHAR2);

    -- Source: VSSL_BLS.PORT_CD2.WHEN-VALIDATE-ITEM (SD_PORTS PORT_STATUS 1 -> 18-200)
    -- APEX  : Validation "PORT_CD2 VALIDATION" + DA "PORT_CD2 WHEN-VALIDATE-ITEM" (PORT_CD2_WHEN_VALIDATE_ITEM)
    FUNCTION PORT_CD2_VALIDATION (P_PORT_CD2 IN NUMBER)
       RETURN VARCHAR2;

    PROCEDURE PORT_CD2_WHEN_VALIDATE_ITEM (P_PORT_CD2  IN     NUMBER,
                                           P_PORT_NAME    OUT VARCHAR2);

    -- Source: VSSL_BLS.MFST_NBR.WHEN-VALIDATE-ITEM (VSSL_MFSTS of the port, MFST_TYPE 1: 0 -> 18-205; 1 -> MFST_DT;
    --         > 1 -> CALL_MFST_LOV = search page 240001 of the BLs of those manifests)
    -- APEX  : Validation "MFST_NBR VALIDATION" + DA "MFST_NBR WHEN-VALIDATE-ITEM" (P_MFST_EXISTS Y / M / N)
    FUNCTION MFST_NBR_VALIDATION (P_PORT_CD2 IN NUMBER,
                                  P_MFST_NBR IN NUMBER)
       RETURN VARCHAR2;

    PROCEDURE MFST_NBR_WHEN_VALIDATE_ITEM (P_PORT_CD2    IN     NUMBER,
                                           P_MFST_NBR    IN     NUMBER,
                                           P_MFST_DT        OUT VARCHAR2,
                                           P_MFST_EXISTS    OUT VARCHAR2);

    -- Source: VSSL_BLS.BL_SEQ.WHEN-VALIDATE-ITEM (BL of the manifest: 0 -> 18-210, else EXECUTE_QUERY)
    -- APEX  : Validation "BL_SEQ VALIDATION" + DA "BL_SEQ WHEN-VALIDATE-ITEM" (P_BL_EXISTS Y -> Submit EXECUTE_QUERY)
    FUNCTION BL_SEQ_VALIDATION (P_PORT_CD2  IN NUMBER,
                                P_MFST_TYPE IN NUMBER,
                                P_MFST_NBR  IN NUMBER,
                                P_MFST_DT   IN VARCHAR2,
                                P_BL_SEQ    IN NUMBER)
       RETURN VARCHAR2;

    PROCEDURE BL_SEQ_WHEN_VALIDATE_ITEM (P_PORT_CD2  IN     NUMBER,
                                         P_MFST_TYPE IN     NUMBER,
                                         P_MFST_NBR  IN     NUMBER,
                                         P_MFST_DT   IN     VARCHAR2,
                                         P_BL_SEQ    IN     NUMBER,
                                         P_BL_EXISTS    OUT VARCHAR2);

    -- Source: VSSL_BLS.PRE-QUERY (the :GLOBAL key of BL_SEQ.WHEN-VALIDATE-ITEM / KEY-LISTVAL -> query criteria)
    -- APEX  : Process "EXECUTE-QUERY" (After Submit, request EXECUTE_QUERY) -> P0_PAGE_PK
    FUNCTION PRE_QUERY (P_PORT_CD2  IN NUMBER,
                        P_MFST_TYPE IN NUMBER,
                        P_MFST_NBR  IN NUMBER,
                        P_MFST_DT   IN VARCHAR2,
                        P_BL_SEQ    IN NUMBER)
       RETURN VARCHAR2;

    -- =========================================================================
    -- BLOCK SEA_BL_ACTN_RPTS  (action report of the BL, 1 record)
    -- =========================================================================
    -- Source: SEA_BL_ACTN_RPTS.PRE-QUERY (key of the report from SEA_BL_ACTNS ACTN_CD 10 / 11 of the BL) and
    --         VSSL_BLS.WHEN-NEW-RECORD-INSTANCE (queried only when PNLTY_STA <> 0 and an action exists)
    -- APEX  : Process "SEA_BL_ACTN_RPTS PRE-QUERY" (Before Header) -> P2400_RPT_ROW_ID (NULL = no report)
    FUNCTION SEA_BL_ACTN_RPTS_PRE_QUERY (P_PAGE_PK IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SEA_BL_ACTN_RPTS.POST-QUERY (CGFK$QRY_SEA_BL_ACTN_RPTS_SBAR, BANKS, BANK_BRNCHS) +
    --         WHEN-NEW-RECORD-INSTANCE (L_SRT_RPT_TYPE_DESC from SEA_RPT_TYPES)
    -- APEX  : Process "SEA_BL_ACTN_RPTS POST-QUERY" (Before Header, a report open)
    PROCEDURE SEA_BL_ACTN_RPTS_POST_QUERY (P_BANK_CD               IN     NUMBER,
                                           P_BANK_BRNCH_CD         IN     NUMBER,
                                           P_RPT_TYPE_CD           IN     NUMBER,
                                           P_BANK_NAME                OUT VARCHAR2,
                                           P_L_BBC_BANK_BRNCH_NAME    OUT VARCHAR2,
                                           P_L_SRT_RPT_TYPE_DESC      OUT VARCHAR2);

    -- Source: SEA_BL_ACTN_RPTS.WHEN-NEW-RECORD-INSTANCE of a new record (RPT_STA 1, RPT_DT today (Hijri), RPT_TYPE_CD
    --         5 for an excess / 6 for a shortage, PORT_CD = user's port, RESPONS_COMMTE_CD 4)
    --         (SEA_BL_ACTN_RPTS_WHEN_NEW_RECORD_INSTANCE > 30 bytes)
    -- APEX  : Process "SEA_BL_ACTN_RPTS WHEN-NEW-RECORD-INSTANCE" (Before Header, a BL open and no report)
    PROCEDURE SEA_BL_ACTN_RPTS_NEW_RECORD (P_PAGE_PK             IN     VARCHAR2,
                                           P_CURR_PORT_CD        IN     NUMBER,
                                           P_RPT_STA                OUT NUMBER,
                                           P_RPT_DT                 OUT VARCHAR2,
                                           P_RPT_TYPE_CD            OUT NUMBER,
                                           P_PORT_CD                OUT NUMBER,
                                           P_RESPONS_COMMTE_CD      OUT NUMBER,
                                           P_L_SRT_RPT_TYPE_DESC    OUT VARCHAR2);

    -- Source: MAKE_BLOCK_FULL_OPERATION / MAKE_BLOCK_QUERY_ONLY of SEA_BL_ACTN_RPTS (POST-QUERY: query only when
    --         RPT_STA <> 1; EXEC_FUNS CD15_PAYMT: updatable while :GLOBAL.PAYMENT_UPDATE = 1)
    -- APEX  : Read Only condition of the report items (TRUE = stored report not in status 1 and no payment open)
    FUNCTION SEA_BL_ACTN_RPTS_IS_READ_ONLY (P_RPT_ROW_ID     IN VARCHAR2,
                                            P_PAYMENT_UPDATE IN VARCHAR2)
       RETURN BOOLEAN;

    -- Source: SEA_BL_ACTN_RPTS.RPT_DT.WHEN-VALIDATE-ITEM (Hijri date; future date -> 18-175)
    -- APEX  : Validation "RPT_DT VALIDATION" + DA "RPT_DT WHEN-VALIDATE-ITEM"
    FUNCTION RPT_DT_VALIDATION (P_RPT_DT IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SEA_BL_ACTN_RPTS.PNLTY_FEES.WHEN-VALIDATE-ITEM (negative fees -> 18-1)
    -- APEX  : Validation "PNLTY_FEES VALIDATION" + DA "PNLTY_FEES WHEN-VALIDATE-ITEM"
    FUNCTION PNLTY_FEES_VALIDATION (P_PNLTY_FEES IN NUMBER)
       RETURN VARCHAR2;

    -- Source: SEA_BL_ACTN_RPTS.REV_DT.WHEN-VALIDATE-ITEM (Hijri date; future -> 18-180; before RPT_DT -> 18-185)
    -- APEX  : Validation "REV_DT VALIDATION" + DA "REV_DT WHEN-VALIDATE-ITEM"
    FUNCTION REV_DT_VALIDATION (P_RPT_DT IN VARCHAR2,
                                P_REV_DT IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SEA_BL_ACTN_RPTS.NEW_BANK_LOV_BUT.WHEN-BUTTON-PRESSED / BANK_CD.KEY-LISTVAL / BANK_CD.WHEN-VALIDATE-ITEM /
    --         WHEN-NEW-ITEM-INSTANCE -> CALL_BANK_LOV (LOV form LOV_COLL_DURTNS: :GLOBAL.BANK_CD, BANK_BRNCH_CD,
    --         BANK_NAME, BANK_BRNCH_NAME) (NEW_BANK_LOV_BUT_WHEN_BUTTON_PRESSED > 30 bytes)
    -- APEX  : DA "NEW_BANK_LOV_BUT WHEN-BUTTON-PRESSED" (change of the Popup LOV P2400_NEW_BANK_LOV_BUT, value
    --         '<BANK_CD>-<BANK_BRNCH_CD>')
    PROCEDURE NEW_BANK_LOV_BUT_PRESSED (P_NEW_BANK_LOV_BUT     IN     VARCHAR2,
                                        P_BANK_CD                 OUT VARCHAR2,
                                        P_BANK_BRNCH_CD           OUT VARCHAR2,
                                        P_BANK_NAME               OUT VARCHAR2,
                                        P_L_BBC_BANK_BRNCH_NAME   OUT VARCHAR2);

    -- Source: SEA_BL_ACTN_RPTS.PRE-INSERT (RPT_NBR = GNRL.GET_SEQUENCE_VALUE(port, 'SEA_BL_RPT_SEQ'); ACTIVITY 18-4-15
    --         / 13 of the BL and 18-6-1 of the report); PRE-BLOCK (PNLTY_STA = 0 -> no entry) and the Insert Allowed
    --         of the block (one report per BL)
    -- APEX  : Process "SEA_BL_ACTN_RPTS PRE-INSERT" (After Submit, request CREATE)
    PROCEDURE SEA_BL_ACTN_RPTS_PRE_INSERT (P_PAGE_PK          IN     VARCHAR2,
                                           P_RPT_ROW_ID       IN     VARCHAR2,
                                           P_RPT_DT           IN     VARCHAR2,
                                           P_RPT_TYPE_CD      IN     NUMBER,
                                           P_PORT_CD          IN     NUMBER,
                                           P_CURR_PORT_CD     IN     NUMBER,
                                           SSO_APP_USER       IN     VARCHAR2,
                                           P_GLOBAL_V_WS_ID   IN     VARCHAR2,
                                           P_RPT_NBR             OUT NUMBER);

    -- Source: SEA_BL_ACTN_RPTS.POST-INSERT (SEA_BL_ACTNS action 10 excess / 11 shortage of the BL, linked to the report)
    -- APEX  : Process "SEA_BL_ACTN_RPTS POST-INSERT" (After Submit, request CREATE, after Process form)
    PROCEDURE SEA_BL_ACTN_RPTS_POST_INSERT (P_PAGE_PK      IN VARCHAR2,
                                            P_RPT_NBR      IN NUMBER,
                                            P_RPT_DT       IN VARCHAR2,
                                            P_RPT_TYPE_CD  IN NUMBER,
                                            P_CURR_PORT_CD IN NUMBER);

    -- Source: SEA_BL_ACTN_RPTS.PRE-UPDATE (payment: receipt, date, bank, branch required (18-155 / 160 / 165 / 170), the
    --         receipt must exist in BANK_RCPTS (18-3), ACTIVITY 18-6-5, RPT_STA 3) + the Update Allowed of the block
    -- APEX  : Process "SEA_BL_ACTN_RPTS PRE-UPDATE" (After Submit, request SAVE)
    PROCEDURE SEA_BL_ACTN_RPTS_PRE_UPDATE (P_RPT_ROW_ID       IN     VARCHAR2,
                                           P_RCPT_NBR         IN     NUMBER,
                                           P_REV_DT           IN     VARCHAR2,
                                           P_BANK_CD          IN     NUMBER,
                                           P_BANK_BRNCH_CD    IN     NUMBER,
                                           P_CURR_PORT_CD     IN     NUMBER,
                                           SSO_APP_USER       IN     VARCHAR2,
                                           P_GLOBAL_V_WS_ID   IN     VARCHAR2,
                                           P_PAYMENT_UPDATE   IN OUT VARCHAR2,
                                           P_RPT_STA          IN OUT NUMBER);

    -- Source: SEA_BL_ACTN_RPTS.KEY-DELREC (Delete Allowed of the block) + PRE-DELETE (SEA_BL_ACTNS of the report,
    --         ACTIVITY 18-4-16 / 14 of the BL and 18-6-2 of the report)
    -- APEX  : Process "SEA_BL_ACTN_RPTS PRE-DELETE" (After Submit, request DELETE)
    PROCEDURE SEA_BL_ACTN_RPTS_PRE_DELETE (P_PAGE_PK          IN VARCHAR2,
                                           P_RPT_ROW_ID       IN VARCHAR2,
                                           P_CURR_PORT_CD     IN NUMBER,
                                           SSO_APP_USER       IN VARCHAR2,
                                           P_GLOBAL_V_WS_ID   IN VARCHAR2);

    -- =========================================================================
    -- FUNCTIONS (side menu: PU ADJ_FUNS / EXEC_FUNS, TMPLT EXECUTE_FUNCTION)
    -- =========================================================================
    -- Source: PU ADJ_FUNS (enabled functions by PNLTY_STA, BL_STA_CD, the report, RPT_STA, PNLTY_FEES, P_JOB_ID)
    -- APEX  : Process "ADJ_FUNS" (Before Header) -> P2400_ADJ_FUNS (allow-list of the f345 Page Functions)
    FUNCTION ADJ_FUNS (P_PAGE_PK    IN VARCHAR2,
                       P_RPT_ROW_ID IN VARCHAR2,
                       V_JOB_ID     IN NUMBER)          -- 003: named as the f345 application item V_JOB_ID
       RETURN VARCHAR2;

    -- Source: TMPLT EXECUTE_FUNCTION (function enabled) + the STR.DISPARBMSG(18, n, 'CONFIRM') of PU EXEC_FUNS
    -- APEX  : DA "<code> EXECUTE-FUNCTION" (FOS) -> P2400_CONFIRM_TEXT, then apex.message.confirm
    PROCEDURE CHECK_FUNCTION (FUNCTION_CODE  IN     VARCHAR2,
                              P_PAGE_PK      IN     VARCHAR2,
                              P_RPT_ROW_ID   IN     VARCHAR2,
                              P_JOB_ID       IN     NUMBER,
                              P_CONFIRM_TEXT    OUT VARCHAR2);

    -- Source: TMPLT EXECUTE_FUNCTION: EXEC_FUNS of a data function (page submit), CALL_FORM of a module, REP.Run_Product
    --         of a report (OPEN_ITEMS_FRM / PRNT_PNLTY_RPT: Add_Parameter P_MFST_PORT_CD ... P_BL_SEQ)
    -- APEX  : DA "FUNCTION CONFIRMED" (FOS) -> P2400_CALL_URL / P2400_CALL_TARGET (SUBMIT / REDIRECT / _blank / NONE)
    PROCEDURE CALL_FUNCTION (FUNCTION_CODE  IN     VARCHAR2,
                             P_PAGE_PK      IN     VARCHAR2,
                             P_RPT_ROW_ID   IN     VARCHAR2,
                             P_JOB_ID       IN     NUMBER,
                             P_MODULE_ID    IN     NUMBER,
                             P_CURR_PORT_CD IN     NUMBER,
                             APP_ID         IN     NUMBER,
                             P_CALL_URL        OUT VARCHAR2,
                             P_CALL_TARGET     OUT VARCHAR2);

    -- Source: PU EXEC_FUNS (CD5_ACCEPT_RPT, CD10_CANCEL_ACCEPT, CD15_PAYMT, CD20_CANCEL_PAYMT, APPLY_EXCESS,
    --         APPLY_FULL_SHORT, APPLY_PART_SHORT, CANCEL_PNLTY; COMMIT / COMMIT_FORM = the page commit)
    -- APEX  : Process "EXECUTE-FUNCTION" (After Submit, request EXECUTE_FUNCTION)
    PROCEDURE EXEC_FUNS (FUNCTION_CODE    IN     VARCHAR2,
                         P_PAGE_PK        IN     VARCHAR2,
                         P_RPT_ROW_ID     IN     VARCHAR2,
                         P_JOB_ID         IN     NUMBER,
                         P_CURR_PORT_CD   IN     NUMBER,
                         SSO_APP_USER     IN     VARCHAR2,
                         P_GLOBAL_V_WS_ID IN     VARCHAR2,
                         P_PAYMENT_UPDATE    OUT VARCHAR2,
                         P_MESSAGE           OUT VARCHAR2);

    -- =========================================================================
    -- UI LOGIC (comments only, see the body)
    -- =========================================================================
END SPSS2400;
/
SHOW ERRORS

CREATE OR REPLACE PUBLIC SYNONYM SPSS2400 FOR LIB_APX_USR.SPSS2400;
GRANT EXECUTE ON LIB_APX_USR.SPSS2400 TO LIB_USR;
GRANT EXECUTE ON LIB_APX_USR.SPSS2400 TO SECURITY_DEFAULT;
GRANT EXECUTE ON LIB_APX_USR.SPSS2400 TO SECURITY_PROD;
GRANT EXECUTE ON LIB_APX_USR.SPSS2400 TO CUSTOMS;
