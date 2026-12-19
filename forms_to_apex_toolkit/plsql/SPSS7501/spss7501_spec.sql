-- =============================================================================
-- Package     : SPSS7501             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS7501.fmb (Oracle Forms 12c, Designer module) - X-ray / manual inspection of a container
--               (ادخال بيانات الحاوية لجهاز الفحص وتسجيل نتيجة الفحص): one form for 9 operation modes chosen by the menu
--               entry (SC_PORT_SETTING P_OPRTN_MODE 1 entry, 2 cancel entry, 3 X-ray result, 4 supervisor change,
--               5 / 6 manual inspection, 7 X-ray result confirmation, 8 door inspection, 9 cancel the choice;
--               P_DCLTN_MODE 1 import / 2 export; P_WORK_MODE 1 automatic (X-ray station) / 2 manual).
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS, built from f345), page 7501:
--               search item SEARCH_CNTNR + query-only Form region VC (VSSL_CNTNRS, key ROWID = P0_PAGE_PK) + Tabs
--               Container CG_M_TAB_1 (import BL items / delivery items, export BL items, transit) + read-only grids
--               DCLTN_ITEMS / STATS_ITEMS / VC_INSPCTS + the region of the new inspection action (VC_INSPCTS insert).
-- Author      : Claude Code
-- Created     : 2026-12-09
-- Version     : 002
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> f345 HELPERS -> FORM LEVEL -> BLOCK SEARCH_BLK -> BLOCK VC -> DETAIL BLOCKS ->
--               BLOCK VC_INSPCTS -> FUNCTIONS. No UI state: every value comes in as a parameter.
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P7501_<ITEM> -> P_<ITEM>; Forms parameter item P7501_P_<X> -> P_<X>;
--               application items keep their names. Inside SQL a parameter is qualified with its member name.
-- Globals     : :GLOBAL.XRAY_* flags of PU GET_XRAY_VAR are read again from GNRL.GET_CUSTOMS_SETTING (private
--               function xray_flag); :PARAMETER.P_WS_ID2 is computed (private function work_station).
-- Messages    : STR.DISPARBMSG(18, n) = FORMS_APX.ARABIC_MESSAGE; STR.DISPALERT texts verbatim. An 'ERROR' alert
--               that Forms only shows (no FORM_TRIGGER_FAILURE) is returned as an information text (P_MESSAGE).
-- Rules       : identifiers <= 30 bytes; no qualified expressions; no BOOLEAN in SQL; no COMMIT / ROLLBACK.
-- Owner       : LIB_APX_USR; public synonym SPSS7501 + EXECUTE grants at the end of this file.
-- Status      : NOT COMPILED. Needs SELECT on VSSL_CNTNRS, VSSL_BLS, VSSL_BL_ITEMS, SEA_DLVY_ORDERS, SEA_DLVY_ITEMS,
--               DECLARATIONS, DCLTN_STATUS, DCLTN_SUSPNS, DCLTN_ITEMS, STATS_DCLTNS, IMPORTERS, BL_OWNERS, CG_REF_CODES,
--               CNTNR_TYPES, TRNST_SHPMNTS, TRANSITS, TRNST_STATUS, XRAY_CUSTOMS_STATIONS, XRAY_CSTMS_STATIONS,
--               XRAY_PENDING_RESULTS, VSSL_CNTNRS_RISK_MSGS, SC_PORT_SETTING; SELECT, INSERT, UPDATE, DELETE on
--               VSSL_CNTNR_INSPCTS; UPDATE on XRAY_CNTNR_INSPCTS; EXECUTE on GNRL, XRAY_SEA, XRAYHOST, AGT,
--               XRAY_PENDING_PKG, SAS_UTL, CONSTS, ACTIVITY_DB, FORMS_APX; 010 also INSERT on XRAY_PENDING_RESULTS /
--               CUSTOMS.XRAY_PENDING_RESULTS_LOG, UPDATE on XRAY_PENDING_RESULTS, SELECT on BOUND_STRG_REQ and the
--               sequences XRY_PNDNG_RSLT_SEQ / XRY_PENDING_LOG_SEQ.
-- History     : 2026-12-09 Claude Code 001 Initial migration (steps 02 - 04)
--               2026-12-15 Claude Code 010 LOV form LOV_PENDING_RSLTS -> dialog 750104: CALL_FUNCTION ADD_INTL_RSLT /
--                    ADD_INTL_RSLT_S opens it (P_WORK_MODE added), PENDING_RESULTS_PARAMETERS, SEND_PENDING_RESULT
--               2026-12-15 Claude Code 011 called form ocr_SPSS01 -> dialog 750105: CALL_FUNCTION SHOW_OCR (PU
--                    UPDATE_CNTNR_MRK, P_SEARCH_CNTNR added), USED_FLAG_CHECKBOX_CHANGED, OCR_CNTNR_IMAGES_SAVE_ROW;
--                    grants: SELECT / UPDATE on OCR_CNTNR_IMAGES
--               2026-12-15 Claude Code 012 functions review: the menu codes of SC_SYSTEM_OBJECTS - DSP_DEC_CNTNRS_LOV
--               (dialog 750103; Forms tested DSP_DEC_CNTNR_LOV) and CANCEL_ENTRY (the Forms branch CANCEL_CNTNR_XRAY)
--               2026-12-17 Claude Code 013 Forms version 77: X-ray selection = action 5 with result 9 / 8 (+ text
--                    'لم يتم اختيارها للأشعة'); export pending result (PENDING_RSLT_EXP, CHK_PENDING_RSLT_EXP) in
--                    POST-QUERY / result checks / PRE-INSERT; function ADD_INTL_RSLT_EXP (dialog 750104, export
--                    declaration from STATS_DCLTNS); INBOUND_SEA (BZMS entry-ticket checks, screen D4) and
--                    DSP_CNTNR_DATA_CMPLT_BZMS (LOV form LOV_CNTNR_BZMS_DATA -> Popup LOV P7501_SEARCH_BZMS_CNTNR, LOV_APX 061); needs SELECT on BZMS_VSSL_BLS,
--                    STATS_DCLTNS and EXECUTE on APEX_WS_BZMS
--               2026-12-09 Claude Code 002 P0_PAGE_PK_CHECK decodes the URL-safe ROWID ('-_' -> '+/'):
--               the grids / Form region read CHARTOROWID(:P0_PAGE_PK) (ORA-01410 for a ROWID with + or /)
--               2026-12-13 Claude Code 003 review 13-12-2026: INSPCT_ACTN_CD / INSPCT_RESULT_CD / REINSPCT_RSNS
--               (static LOV values) VARCHAR2; VC_INSPCTS_PRE_INSERT recomputes INSPCT_ACTN_SEQ (IN OUT, not typed)
--               2026-12-14 Claude Code 008 CALL_FUNCTION DSP_CNTNR_XRAY_IMG opens page 7505 (SPSS7505, module 5855)
--                    with the container keys and request CALLER_PARAMETERS
--               2026-12-14 Claude Code 007 ADJ_FUNS returns the codes separated by ',' (f345 Page Functions list
--                    splits by ','); allowed_functions keeps ':A:B:' for CHECK_FUNCTION
--               2026-12-13 Claude Code 006 SEARCH_CNTNR_KEY_NEXT_ITEM: apex_error.add_error instead of a raise (the page
--                    opens with the message in the notification, user request)
--               2026-12-13 Claude Code 005 LOV form LOV_INSPCT_DEC_CNTNR: CALL_FUNCTION P_SDO_DCLTN_ISN, dialog 750103
--               2026-12-13 Claude Code 004 spec D1: XRAY_TIMER_INTERVAL + NEW_XRAY_CONTAINER for the page timer
--               (FORM.WHEN-TIMER-EXPIRED CHECK_NEW_CNTNR); CHECK_NEW_CNTNR unchanged (page load + its messages)
--               D4 LOV forms: VC_INSPCTS_WHEN_CREATE_RECORD gets P_EXCEPTION_RESULT_4 (:GLOBAL.EXCEPTION_RESULT_4 of
--               LOV_CNTNR_TRNST_DATA); XRAY_REC_STATUS / XRAY_WORK_STATION for LOV_XRAY_CNTNRS; HANG_XRAY_IMAGES (LOV_XRAY_CNTNR_IMG_HANG)
--               2026-12-13 Claude Code 006 report SPSS8956 (SPSS8956_ARD, spec D5): VC_INSPCTS_INSERT returns
--               P_PRINT_URL (FORM.POST-DATABASE-COMMIT), CALL_FUNCTION PRINT_INSPCT_RESULT opens it (_blank);
--               needs EXECUTE on SPSS8956_ARD (through the ARD server) and SELECT on SC_PORT_SETTING (ARD_URL / ARD_DSNAME)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS7501 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '013';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '013';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '013';

   FUNCTION PKG_VERSION
      RETURN VARCHAR2;

   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS7501';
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
    -- APEX  : Process "P0_PAGE_PK CHECK" (Before Header): P0_PAGE_PK = ROWID of VSSL_CNTNRS (URL-safe value decoded), else NULL
    PROCEDURE P0_PAGE_PK_CHECK (P_PAGE_PK IN OUT VARCHAR2);

    -- =========================================================================
    -- FORM LEVEL
    -- =========================================================================
    -- Source: FORM.PRE-FORM (GET_XRAY_VAR) + FORM.WHEN-NEW-FORM-INSTANCE (wrong X-ray entries of the user, the
    --         declaration of the caller: non-import declaration -> P_OPRTN_MODE 5; one selected container -> its mark
    --         in SEARCH_CNTNR; INSP_LOV visible only with more than one)
    -- APEX  : Process "WHEN-NEW-FORM-INSTANCE" (Before Header, once per entry: P7501_FORM_STARTED <> 'Y')
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_PORT_CD           IN     NUMBER,
                                      P_DCLTN_ISN         IN     NUMBER,
                                      P_OPRTN_MODE        IN OUT NUMBER,
                                      P_SEARCH_CNTNR      IN OUT VARCHAR2,
                                      P_INSP_LOV_VISIBLE     OUT VARCHAR2,
                                      SSO_APP_USER        IN     VARCHAR2,
                                      P_MESSAGE              OUT VARCHAR2);

    -- Source: FORM.WHEN-WINDOW-ACTIVATED / WHEN-TIMER-EXPIRED CHECK_NEW_CNTNR (automatic work mode: the container whose
    --         X-ray image waits for this station, REC_STATUS_CD 2 / 4 of XRAY_CNTNR_INSPCTS; the timer = NEW_XRAY_CONTAINER, spec D1)
    -- APEX  : Process "CHECK_NEW_CNTNR" (Before Header, P_WORK_MODE = 1 and no container shown)
    PROCEDURE CHECK_NEW_CNTNR (P_WORK_MODE        IN     NUMBER,
                               P_OPRTN_MODE       IN     NUMBER,
                               P_GLOBAL_V_WS_ID   IN     VARCHAR2,
                               P_SEARCH_CNTNR     IN OUT VARCHAR2,
                               P_MESSAGE          IN OUT VARCHAR2);

    -- Source: FORM.WHEN-NEW-FORM-INSTANCE (CREATE_TIMER('CHECK_NEW_CNTNR', GNRL.GET_CUSTOMS_SETTING('XRAY_TIMER', 180),
    --         REPEAT); NULL -> 15000 ms)
    -- APEX  : Computation P7501_XRAY_TIMER (the interval of the page timer, DA "CHECK_NEW_CNTNR TIMER", spec D1)
    FUNCTION XRAY_TIMER_INTERVAL RETURN NUMBER;

    -- Source: FORM.WHEN-TIMER-EXPIRED, timer CHECK_NEW_CNTNR -> PU CHECK_NEW_CNTNR (the mark of the container whose
    --         X-ray image waits for this station; NULL when none or several - several: CHECK_NEW_CNTNR on page load says so)
    -- APEX  : DA "CHECK_NEW_CNTNR WHEN-TIMER-EXPIRED" (FOS); the page loads the mark when it differs from SEARCH_CNTNR
    FUNCTION NEW_XRAY_CONTAINER (P_WORK_MODE      IN NUMBER,
                                 P_OPRTN_MODE     IN NUMBER,
                                 P_GLOBAL_V_WS_ID IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: PU CALL_LOV_XRAY_CNTNR (:PARAMETER.P_WS_ID2 + V_REC_STATUS_CD 2 / 4 passed to LOV form LOV_XRAY_CNTNRS)
    -- APEX  : Computations P7501_XRAY_WS_ID2 / P7501_XRAY_REC_STATUS (parents of the Popup LOV SEARCH_XRAY_CNTNR)
    FUNCTION XRAY_WORK_STATION (P_GLOBAL_V_WS_ID IN VARCHAR2,
                                P_OPRTN_MODE     IN NUMBER)
       RETURN VARCHAR2;

    FUNCTION XRAY_REC_STATUS (P_OPRTN_MODE IN NUMBER)
       RETURN NUMBER;

    -- Source: LOV forms LOV_CNTNR_DATA_CMPLT / LOV_CNTNR_TRNST_DATA WHEN-NEW-FORM-INSTANCE (FROM_INSPCT_DATE :=
    --         Hijdate_Db.Add_Hij_Days(Hijdate_Db.Cur_Hij_Date, -30)), as Hijri text
    -- APEX  : Computation P7501_INSPCT_FROM_DATE
    FUNCTION INSPECTION_PERIOD_START RETURN VARCHAR2;

    -- Source: LOV form LOV_XRAY_CNTNR_IMG_HANG (function CD01_DEL_CNTNR_IMG): COPY_SELECTED_VALUES - every ticked
    --         X-ray image waiting for a result (REC_STATUS_CD 2) gets REC_STATUS_CD 9 + ACTIVITY.ADD_ACTIVITY(18, 5, 29)
    -- APEX  : Process "PB_OK WHEN-BUTTON-PRESSED" of dialog 750102 (P_ROW_IDS = selected grid rows, ':' separated)
    PROCEDURE HANG_XRAY_IMAGES (P_ROW_IDS        IN     VARCHAR2,
                                SSO_APP_USER     IN     VARCHAR2,
                                P_GLOBAL_V_WS_ID IN     VARCHAR2,
                                P_MESSAGE           OUT VARCHAR2);

    -- =========================================================================
    -- BLOCK SEARCH_BLK
    -- =========================================================================
    -- Source: SEARCH_BLK.SEARCH_CNTNR.KEY-NEXT-ITEM / WHEN-VALIDATE-ITEM (the newest selected container with this
    --         mark: by the caller's declaration, else the export (2 / 6) or import (1) container of the mode; checks of
    --         the remaining contents, the paid declaration and the declaration status; EXECUTE_QUERY of VC)
    -- APEX  : Process "SEARCH_CNTNR KEY-NEXT-ITEM" (After Submit, request EXECUTE_QUERY): P0_PAGE_PK = ROWID of the
    --         container; P_DCLTN_MODE 2 for an export container
    PROCEDURE SEARCH_CNTNR_KEY_NEXT_ITEM (P_SEARCH_CNTNR  IN     VARCHAR2,
                                          P_PORT_CD       IN     NUMBER,
                                          P_DCLTN_ISN     IN     NUMBER,
                                          P_DCLTN_MODE    IN OUT NUMBER,
                                          P_CURR_PORT_CD  IN     NUMBER,
                                          P_PAGE_PK          OUT VARCHAR2,
                                          P_MESSAGE          OUT VARCHAR2);

    -- APEX  : Validation "SEARCH_CNTNR VALIDATION" (request EXECUTE_QUERY): the mark is required
    FUNCTION SEARCH_CNTNR_VALIDATION (P_SEARCH_CNTNR IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- BLOCK VC
    -- =========================================================================
    -- Source: VC.POST-QUERY (risk message VSSL_CNTNRS_RISK_MSGS, pending result messages of modes 3 / 4, the
    --         declaration status check - FORM_TRIGGER_FAILURE = no record -, SHOW_CNTNR_QTY, CGFK VC_CT_FK) +
    --         VC.SHPMT_TYPE_CD.POST-CHANGE (meaning of CNTNR_SHPMT_TYPE)
    -- APEX  : Process "VC POST-QUERY" (Before Header, P0_PAGE_PK set); a failed check clears P0_PAGE_PK
    PROCEDURE VC_POST_QUERY (P_PAGE_PK            IN OUT VARCHAR2,
                             P_SEARCH_CNTNR       IN     VARCHAR2,
                             P_OPRTN_MODE         IN     NUMBER,
                             P_DCLTN_MODE         IN     NUMBER,
                             P_CURR_PORT_CD       IN     NUMBER,
                             P_MEAN_SHPMT_TYPE_CD    OUT VARCHAR2,
                             P_L_CNTT_CNTNR_TYPE     OUT VARCHAR2,
                             P_ACTL_QTY              OUT NUMBER,
                             P_ACTL_WGT              OUT NUMBER,
                             P_MESSAGE            IN OUT VARCHAR2);

    -- =========================================================================
    -- DETAIL BLOCKS (SEA_DLVY_ITEMS / E_VSSL_BL_ITEMS / DCLTN_ITEMS / STATS_ITEMS / CNTRL_BLK / CNTRL_BLK2)
    -- =========================================================================
    -- Source: SEA_DLVY_ITEMS.POST-QUERY / E_VSSL_BL_ITEMS.POST-QUERY (the declaration of the container: delivery order
    --         of the import items, DCLTN_ISN of the BL - or the statistical declaration, JOIN_EXP_DEC_DATA - for export),
    --         CNTRL_BLK.EXPORT_IMPR_NAME (GET_IMPR_NAME_EXPORT), DCLTN_ITEMS.POST-QUERY SHOW_DCLTN_CNTNRS_COUNT /
    --         SHOW_CLEARED_CNTRS (SEARCH_BLK.CNTNR_COUNT / CLEARED_CNTNRS) and the risk engine messages (SAS_UTL)
    -- APEX  : Process "DECLARATION POST-QUERY" (Before Header, P0_PAGE_PK set)
    PROCEDURE DECLARATION_POST_QUERY (P_PAGE_PK            IN     VARCHAR2,
                                      P_DCLTN_MODE         IN     NUMBER,
                                      P_CURR_PORT_CD       IN     NUMBER,
                                      P_SDO_DCLTN_ISN         OUT NUMBER,
                                      P_DCLTN_STA_CD          OUT NUMBER,
                                      P_DCLTN_TYPE_CD         OUT NUMBER,
                                      P_EXPORT_IMPR_NAME      OUT VARCHAR2,
                                      P_CNTNR_COUNT           OUT VARCHAR2,
                                      P_CLEARED_CNTNRS        OUT VARCHAR2,
                                      P_MESSAGE            IN OUT VARCHAR2);

    -- Source: VBI.POST-QUERY (transit of the first BL of the container: TRANSITS / TRNST_SHPMNTS / TRNST_STATUS; tab
    --         page CG$M_TAB_1_PAGE_3 visible when a transit exists)
    -- APEX  : Process "VBI POST-QUERY" (Before Header, P0_PAGE_PK set); tab TRANSIT shown when P7501_TRNST_NBR is set
    PROCEDURE VBI_POST_QUERY (P_PAGE_PK         IN     VARCHAR2,
                              P_TRNST_NBR          OUT NUMBER,
                              P_TRNST_DT           OUT VARCHAR2,
                              P_TRNST_STATUS       OUT VARCHAR2,
                              P_GOODS_DES          OUT VARCHAR2);

    -- Source: PU GET_DCLTN_STATUS_DESC (GET_ORG_DCLTN_STATUS: the status before a suspension) - grid columns
    --         L_DCLTN_ST_DCLTN_STA_DESC of SEA_DLVY_ITEMS / E_VSSL_BL_ITEMS
    FUNCTION DECLARATION_STATUS_DESC (P_PORT_CD   IN NUMBER,
                                      P_DCLTN_ISN IN NUMBER)
       RETURN VARCHAR2;

    -- =========================================================================
    -- BLOCK VC_INSPCTS
    -- =========================================================================
    -- Source: VC_INSPCTS.WHEN-NEW-BLOCK-INSTANCE (CREATE_RECORD) + WHEN-CREATE-RECORD + WHEN-NEW-RECORD-INSTANCE
    --         (next INSPCT_ACTN_SEQ, action / result / status of the mode - INITIALIZE_LIST_VALUES -, the rules of the
    --         last action of the container per mode: MAKE_BLOCK_FULL_OPERATION / MAKE_BLOCK_QUERY_ONLY, result entrable)
    -- APEX  : Process "VC_INSPCTS WHEN-CREATE-RECORD" (Before Header, P0_PAGE_PK set): P_INSPECTION_ALLOWED Y / N
    --         (region of the new action), P_RESULT_ENTERABLE Y / N, P_MESSAGE = the Forms alert when not allowed
    PROCEDURE VC_INSPCTS_WHEN_CREATE_RECORD (P_PAGE_PK              IN     VARCHAR2,
                                             P_SEARCH_CNTNR         IN     VARCHAR2,
                                             P_OPRTN_MODE           IN     NUMBER,
                                             P_DCLTN_MODE           IN     NUMBER,
                                             P_PORT_CD              IN     NUMBER,
                                             P_DCLTN_ISN            IN     NUMBER,
                                             P_SDO_DCLTN_ISN        IN     NUMBER,
                                             P_DCLTN_STA_CD         IN     NUMBER,
                                             P_CURR_PORT_CD         IN     NUMBER,
                                             SSO_APP_USER           IN     VARCHAR2,
                                             P_EXCEPTION_RESULT_4   IN     VARCHAR2,
                                             P_INSPCT_ACTN_SEQ         OUT NUMBER,
                                             P_INSPCT_ACTN_CD          OUT VARCHAR2,
                                             P_INSPCT_RESULT_CD        OUT VARCHAR2,
                                             P_INSPCT_STA_CD           OUT NUMBER,
                                             P_MEAN_INSPCT_STA_CD      OUT VARCHAR2,
                                             P_INSPCT_USER_ID          OUT VARCHAR2,
                                             P_XRAY_SCAN_ID            OUT VARCHAR2,
                                             P_INSPECTION_ALLOWED      OUT VARCHAR2,
                                             P_RESULT_ENTERABLE        OUT VARCHAR2,
                                             P_MESSAGE              IN OUT VARCHAR2);

    -- Source: VC_INSPCTS.INSPCT_RESULT_CD.WHEN-VALIDATE-ITEM (results allowed per mode: 1 / 2 -> 0; 3 / 4 / 7 ->
    --         1-4; 5 / 6 -> 1, 3, 4, 5; 8 -> 6) + RSTRCT_RSLT_LIST
    -- APEX  : Validation "INSPCT_RESULT_CD VALIDATION" + DA "INSPCT_RESULT_CD WHEN-VALIDATE-ITEM"
    FUNCTION INSPCT_RESULT_CD_VALIDATION (P_OPRTN_MODE       IN NUMBER,
                                          P_INSPCT_RESULT_CD IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: VC_INSPCTS.INSPCT_RESULT_CD.WHEN-LIST-CHANGED (pending result messages of modes 3 / 4)
    -- APEX  : DA "INSPCT_RESULT_CD WHEN-LIST-CHANGED" (information text)
    FUNCTION PENDING_RESULT_MESSAGE (P_PAGE_PK    IN VARCHAR2,
                                     P_OPRTN_MODE IN NUMBER)
       RETURN VARCHAR2;

    -- Source: VC_INSPCTS.PRE-INSERT (pending results, governance, remaining contents, paid declaration,
    --         CHK_CONFRM_B4_INSRT, ACTIVITY 18-5-<7..24>, REINSPCT_RSNS of result 4, duplicate sequence, declaration of
    --         a manual inspection, the X-ray web services MakeCase / DeleteCase / SetAWSResult of XRAYHOST and
    --         XRAY_CNTNR_INSPCTS.REC_STATUS_CD) - the confirm 18-363 is the button's confirm dialog
    -- APEX  : Process "VC_INSPCTS PRE-INSERT" (After Submit, request SAVE_INSPECTION)
    PROCEDURE VC_INSPCTS_PRE_INSERT (P_PAGE_PK            IN     VARCHAR2,
                                     P_SEARCH_CNTNR       IN     VARCHAR2,
                                     P_OPRTN_MODE         IN     NUMBER,
                                     P_WORK_MODE          IN     NUMBER,
                                     P_DCLTN_MODE         IN     NUMBER,
                                     P_PORT_CD            IN     NUMBER,
                                     P_DCLTN_ISN          IN     NUMBER,
                                     P_SDO_DCLTN_ISN      IN     NUMBER,
                                     P_INSPCT_ACTN_SEQ    IN OUT NUMBER,
                                     P_INSPCT_ACTN_CD     IN     VARCHAR2,
                                     P_INSPCT_RESULT_CD   IN     VARCHAR2,
                                     P_REINSPCT_RSNS      IN OUT VARCHAR2,
                                     P_INSPCT_RMRKS       IN     VARCHAR2,
                                     P_CONFIRM_DIFFERENT  IN     VARCHAR2,
                                     P_XRAY_SCAN_ID       IN OUT VARCHAR2,
                                     P_AUTO_SELECT_FLAG      OUT VARCHAR2,
                                     P_INSPCT_DCLTN_ISN      OUT NUMBER,
                                     P_CURR_PORT_CD       IN     NUMBER,
                                     SSO_APP_USER         IN     VARCHAR2,
                                     P_GLOBAL_V_WS_ID     IN     VARCHAR2,
                                     P_MESSAGE               OUT VARCHAR2);

    -- Source: block VC_INSPCTS insert (Designer DML of the new record; INSPCT_ACTN_DATE / TIME = now, USER_ID, USER_PORT_CD)
    -- APEX  : Process "VC_INSPCTS INSERT" (After Submit, request SAVE_INSPECTION)
    PROCEDURE VC_INSPCTS_INSERT (P_PAGE_PK            IN     VARCHAR2,
                                 P_INSPCT_ACTN_SEQ    IN     NUMBER,
                                 P_INSPCT_ACTN_CD     IN     VARCHAR2,
                                 P_INSPCT_RESULT_CD   IN     VARCHAR2,
                                 P_REINSPCT_RSNS      IN     VARCHAR2,
                                 P_INSPCT_RMRKS       IN     VARCHAR2,
                                 P_INSPCT_STA_CD      IN     NUMBER,
                                 P_XRAY_SCAN_ID       IN     VARCHAR2,
                                 P_AUTO_SELECT_FLAG   IN     VARCHAR2,
                                 P_INSPCT_DCLTN_ISN   IN     NUMBER,
                                 P_CURR_PORT_CD       IN     NUMBER,
                                 SSO_APP_USER         IN     VARCHAR2,
                                 P_OPRTN_MODE         IN     NUMBER,
                                 P_DCLTN_MODE         IN     NUMBER,
                                 P_SDO_DCLTN_ISN      IN     VARCHAR2,
                                 P_PRINT_URL             OUT VARCHAR2,
                                 P_MESSAGE            IN OUT VARCHAR2);

    -- Source: PU CHK_CONFRM_B4_INSRT (mode 7: the confirmed result differs from the operator's result -> warning
    --         alert with a continue button)
    -- APEX  : FOS of the button SAVE_INSPECTION: the text of the second confirm (NULL = same result)
    FUNCTION CONFIRM_DIFFERENT_TEXT (P_PAGE_PK          IN VARCHAR2,
                                     P_OPRTN_MODE       IN NUMBER,
                                     P_INSPCT_RESULT_CD IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- FUNCTIONS (side menu)
    -- =========================================================================
    -- Source: PU ADJ_FUNS (TMPLT.ENABLE_ALL_FUNS / DISABLE_FUN): allow-list of the side menu
    -- APEX  : Process "ADJ_FUNS" (Before Header) -> P7501_ADJ_FUNS
    FUNCTION ADJ_FUNS (P_PAGE_PK          IN VARCHAR2,
                       P_MODULE_ID        IN NUMBER,
                       P_RESULT_ENTERABLE IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: TMPLT EXECUTE_FUNCTION + PU ADJ_FUNS (a disabled function) + the alerts of PU EXEC_FUNS
    -- APEX  : FOS of DA "<CODE> EXECUTE-FUNCTION"
    PROCEDURE CHECK_FUNCTION (FUNCTION_CODE      IN     VARCHAR2,
                              P_PAGE_PK          IN     VARCHAR2,
                              P_MODULE_ID        IN     NUMBER,
                              P_RESULT_ENTERABLE IN     VARCHAR2,
                              P_CONFIRM_TEXT        OUT VARCHAR2);

    -- APEX  : FOS of DA "FUNCTION CONFIRMED" (SUBMIT = PU EXEC_FUNS on the server; the called forms are not converted)
    PROCEDURE CALL_FUNCTION (FUNCTION_CODE      IN     VARCHAR2,
                             P_PAGE_PK          IN     VARCHAR2,
                             P_MODULE_ID        IN     NUMBER,
                             P_RESULT_ENTERABLE IN     VARCHAR2,
                             P_SDO_DCLTN_ISN    IN     VARCHAR2,
                             P_CALL_URL            OUT VARCHAR2,
                             P_CALL_TARGET         OUT VARCHAR2,
                             P_OPRTN_MODE       IN     NUMBER DEFAULT NULL,
                             P_DCLTN_MODE       IN     NUMBER DEFAULT NULL,
                             P_CURR_PORT_CD     IN     NUMBER DEFAULT NULL,
                             P_WORK_MODE        IN     NUMBER DEFAULT NULL,
                             P_SEARCH_CNTNR     IN     VARCHAR2 DEFAULT NULL);

    -- Source: PU EXEC_FUNS (SWITCH_AUTO / SWITCH_MANUAL = SWITCH_WORK_MODE, CANCEL_CNTNR_XRAY = CHECK_CAN_CANCEL_XRAY,
    --         ADD_INTL_RSLT / ADD_INTL_RSLT_S = CHK_PENDING_RSLT checks before LOV_PENDING_RSLTS)
    -- APEX  : Process "EXECUTE-FUNCTION" (After Submit, request EXECUTE_FUNCTION)
    PROCEDURE EXEC_FUNS (FUNCTION_CODE      IN     VARCHAR2,
                         P_PAGE_PK          IN     VARCHAR2,
                         P_MODULE_ID        IN     NUMBER,
                         P_RESULT_ENTERABLE IN     VARCHAR2,
                         P_WORK_MODE        IN OUT NUMBER,
                         P_CLEAR_CONTAINER     OUT VARCHAR2,
                         P_CURR_PORT_CD     IN     NUMBER,
                         SSO_APP_USER       IN     VARCHAR2,
                         P_GLOBAL_V_WS_ID   IN     VARCHAR2,
                         P_MESSAGE             OUT VARCHAR2);

    -- =========================================================================
    -- LOV FORM LOV_PENDING_RSLTS (dialog 750104, functions ADD_INTL_RSLT / ADD_INTL_RSLT_S; version 010)
    -- Called by PU CALL_PENDING_RSLTS_LOV with P_PORT_TYPE = 1 (sea): only the sea branches are converted.
    -- =========================================================================
    -- Source: LOV_PENDING_RSLTS FORM.WHEN-NEW-FORM-INSTANCE (result list of the mode, BTN_SND label, REINSPCT_RSNS
    --         enterable) + the parameters CALL_PENDING_RSLTS_LOV computes
    -- APEX  : Process "WHEN-NEW-FORM-INSTANCE" (Before Header, page 750104)
    PROCEDURE PENDING_RESULTS_PARAMETERS (P_PAGE_PK           IN     VARCHAR2,
                                          P_OPRTN_MODE        IN     NUMBER,
                                          P_RESULT_LIST          OUT VARCHAR2,
                                          P_SEND_LABEL           OUT VARCHAR2,
                                          P_REINSPECT_LOCKED     OUT VARCHAR2);

    -- Source: LOV_PENDING_RSLTS CTR_BLK.BTN_SND.WHEN-BUTTON-PRESSED (SEND_RESULT_APPROVAL mode 3 /
    --         SEND_RESULT_APPR_SPRVISR mode 4, with INSERT_AUTO_INSPCT(_SPRVISR), CHK_B4_SENDING_SEA(_SPRVISR))
    -- APEX  : Process "BTN_SND WHEN-BUTTON-PRESSED" (After Submit, request BTN_SND, page 750104)
    PROCEDURE SEND_PENDING_RESULT (P_PAGE_PK               IN     VARCHAR2,
                                   P_OPRTN_MODE            IN     NUMBER,
                                   P_WORK_MODE             IN     NUMBER,
                                   P_RESULT_CD             IN     VARCHAR2,   -- LOV value: text
                                   P_REINSPCT_RSNS         IN OUT VARCHAR2,   -- LOV value: text
                                   P_REMARKS               IN     VARCHAR2,
                                   P_INTRNL_INSPCT_REMARKS IN     VARCHAR2,
                                   P_SEARCH_CNTNR          IN     VARCHAR2,
                                   P_CURR_PORT_CD          IN     NUMBER,
                                   SSO_APP_USER            IN     VARCHAR2,
                                   P_GLOBAL_V_WS_ID        IN     VARCHAR2,
                                   P_MESSAGE                  OUT VARCHAR2);
    -- =========================================================================
    -- CALLED FORM ocr_SPSS01 (dialog 750105, function SHOW_OCR = PU UPDATE_CNTNR_MRK; version 011)
    -- Block OCR_CNTNR_IMAGES (8 rows, update / query): the OCR images of today not yet scanned; the user ticks
    -- USED_FLAG on the wrong reading and the container mark of SPSS7501 becomes MANUAL_CNTNR_MRK.
    -- =========================================================================
    -- Source: ocr_SPSS01 OCR_CNTNR_IMAGES.USED_FLAG.WHEN-CHECKBOX-CHANGED
    -- APEX  : DA "OCR_CNTNR_IMAGES USED_FLAG WHEN-CHECKBOX-CHANGED" (grid column, server code, page 750105)
    PROCEDURE USED_FLAG_CHECKBOX_CHANGED (USED_FLAG          IN     VARCHAR2,   -- LOV value: text
                                          P_MANUAL_CNTNR_MRK IN     VARCHAR2,
                                          MANUAL_CNTNR_MRK      OUT VARCHAR2);

    -- Source: ocr_SPSS01 OCR_CNTNR_IMAGES.PRE-UPDATE (+ WHEN-CHECKBOX-CHANGED again on the server, ON-UPDATE default)
    -- APEX  : Process "OCR_CNTNR_IMAGES SAVE_ROW" (Interactive Grid - Automatic Row Processing, PL/SQL Code, page 750105)
    PROCEDURE OCR_CNTNR_IMAGES_SAVE_ROW (APEX$ROW_STATUS    IN VARCHAR2,
                                         ROW_ID             IN VARCHAR2,
                                         USED_FLAG          IN VARCHAR2,   -- LOV value: text
                                         NOTES              IN VARCHAR2,
                                         P_MANUAL_CNTNR_MRK IN VARCHAR2,
                                         SSO_APP_USER       IN VARCHAR2);
END SPSS7501;
/
SHOW ERRORS

CREATE OR REPLACE PUBLIC SYNONYM SPSS7501 FOR LIB_APX_USR.SPSS7501;
GRANT EXECUTE ON LIB_APX_USR.SPSS7501 TO LIB_USR;
GRANT EXECUTE ON LIB_APX_USR.SPSS7501 TO SECURITY_DEFAULT;
GRANT EXECUTE ON LIB_APX_USR.SPSS7501 TO SECURITY_PROD;
GRANT EXECUTE ON LIB_APX_USR.SPSS7501 TO CUSTOMS;
