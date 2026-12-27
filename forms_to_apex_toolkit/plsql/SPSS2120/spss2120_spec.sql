-- =============================================================================
-- Package     : SPSS2120             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS2120.fmb (Oracle Forms 12c, Designer module SPSS2120 "SPSS2120_QA", generated 31/10/24) -
--               manifest details: the query-only manifest header VSSL_MFSTS with the single-record detail blocks
--               VSSL_BLS (bills of lading), VSSL_CNTNRS (containers), VSSL_BL_ITEMS (items of the current BL) and
--               BL_OWNER (BL owners)
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS, built from f345)
--               page 2120 (SPSS2120: read-only header + 4 read-only grids), search page 212001, modal Form dialogs
--               212002 VSSL_BLS, 212003 VSSL_CNTNRS, 212004 VSSL_BL_ITEMS, 212005 BL_OWNER (user decision 2026-11-30)
-- Author      : Claude Code
-- Created     : 2026-11-30
-- Version     : 002 (phase 2: the functions of the side menu - PU ADJ_FUNS / EXEC_FUNS, TMPLT EXECUTE_FUNCTION - on the
--               functions drawer of page 2120, user decision 2026-11-30; 001 = phase 1 in rollback/SPSS2120/v001/)
-- Version     : 003 (2026-11-30) ORA-00920 at compile: the BOOLEAN parameters p_stats / p_weight / p_export were used
--               inside SQL (CASE WHEN p_export ...); now NUMBER locals (v_<name>_flag 0 / 1). 002 in rollback/SPSS2120/v002/
-- Version     : 004 (2026-11-30) PLS-00201 at compile: the exception INVALID_ROWID does not exist; the predefined
--               exception of ORA-01410 (CHARTOROWID) is SYS_INVALID_ROWID. 003 in rollback/SPSS2120/v003/
-- Version     : 005 (2026-12-10) Review (rule 3m): VSSL_BLS PRE-DELETE penalty list date by FORMS_APX.HIJRI_TEXT (no
   -- 006 2026-12-15 Claude Code: links to other form pages send request CALLER_PARAMETERS (SCREEN ENTRY RESET
   --     keeps the caller parameters of the URL; scripts/screen_entry_reset.py)
   -- 007 2026-12-23 Claude Code: Forms SPSS2120 v19 - PU VALIDATE_HAWKMA replaced by HAWKMA.IS_HAWKAMA_CNTNR_COMPLT
   --     over the BL's containers (POST-QUERY SUSP_GOV_FLAG / BILL_TYPE: 3 / 5 = مسافنة; PRE-INSERT, PRE-UPDATE (new
   --     P_STRG_LOC_CD) and EXEC_FUNS refuse 'لا يمكن إتمام الخدمة البوليصة تحت الإجراء الجمركي'; no more
   --     HAWKMA.ADD_HAWKMA_BLS_CNTNRS). 006 in rollback/SPSS2120/v006/
   -- 008 2026-12-23 Claude Code: P0_PAGE_PK_CHECK checks the chosen VSSL_MFSTS row itself (PRE_QUERY has no date:
   --     a manifest number on several dates, picked on search page 212001, came back as an empty page 2120).
   --     007 in rollback/SPSS2120/v007/
--               literal mask); V_PKG_VERSION / _QC / _DEV aligned. 004 in rollback/SPSS2120/v004/
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> f345 HELPERS -> FORM LEVEL -> BLOCK VSSL_MFSTS -> BLOCK VSSL_BLS -> BLOCK VSSL_CNTNRS
--               -> BLOCK VSSL_BL_ITEMS -> BLOCK BL_OWNER -> FUNCTIONS (docs/f345_reference_standard.md §10).
--               No UI state, no session-state reads: every value comes in as a parameter. The manifest of a dialog is
--               P0_PAGE_PK (ROWID of VSSL_MFSTS); the members read the header row themselves.
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P2120nn_<ITEM> -> P_<ITEM>; application items keep their names
--               (SSO_APP_USER, P_CURR_PORT_CD, P_PORT_TYPE, V_USR_TYPE ...); an application item whose name equals a
--               page-item parameter of the same member is APP_<NAME> (APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR while
--               P_SHPG_AGNT_NBR => :P212002_SHPG_AGNT_NBR). Inside SQL a parameter is qualified with its member name.
-- Dates       : MFST_DT, BL_UNLD_DT, DCLTN_DT, DO_DATE, APP_DT are Hijri dates (CGSO$HDATE_ARB) passed as text in
--               FORMS_APX.HIJRI_DATE_FORMAT; OPERATION_YARD_IN / _OUT are Gregorian date-times (display only).
-- Activity    : ACTIVITY.ADD_ACTIVITY(18, subject, type, key) with the Forms key
--               PORT_CD!MFST_TYPE!MFST_NBR!TO_CHAR(MFST_DT,'YYYY-MM-MI')!<seq> (the explicit Forms mask is kept).
--               Subjects: 2 frame, 4 BL, 5 container, 23 owner, 25 item (support functions); DEL_INDORSEMENT logs on 74.
-- Messages    : STR.DISPARBMSG(18, n) = FORMS_APX.ARABIC_MESSAGE / DISPLAY_ARABIC_ERROR (CIC_AMSG table); the
--               Arabic literals of the Forms code are kept verbatim.
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no qualified expressions (18c); no COMMIT / ROLLBACK
--               (the page commits; FORMS_DDL('COMMIT') of ACTION_CRCT_ITEM_QTY / _WT is the page's commit).
-- Owner       : LIB_APX_USR; public synonym SPSS2120 + EXECUTE grants at the end of this file.
-- Status      : NOT COMPILED. Needs SELECT on VSSL_MFSTS, MFST_FRAMES, SHPG_AGNTS, SHIPS, SD_PORTS, COUNTRIES,
--               FORIEGN_PORTS, CITIES, IMPORTERS, OIL_BUYERS, PORT_CONTRACTORS, CNTNR_TYPES, SEA_GOODS_TYPES, PKG_TYPES,
--               CG_REF_CODES, SC_PORT_SETTING, ACTIVITY_TRANSACTIONS, DECLARATIONS, DCLTN_TYPES, DCLTN_STATUS,
--               STATS_DCLTNS, SEA_DLVY_ITEMS, SEA_DLVY_ORDERS, TRANSHP_ITEMS, BA_STRG_REQ_ITEMS, SHPMTS_TRNFR_ITEMS,
--               SHPMTS_TRNFR_MFSTS, TRNST_SHPMNTS, XRAY_PENDING_RESULTS, VSSL_CNTNR_INSPCTS, PENALTIES, PENALTY_DTLS,
--               BL_ITEM_ENTRIES, SEA_BL_ACTNS, DELAY_SEA_DLVY_ITEMS, DCLTN_REJ_ITEMS_VSSL, BL_OWNER_HIST, BL_FEES_CALC,
--               MFST_ROUTES, BL_STRG_FEES, XRAY_CNTNR_INSPCTS, BA_STRG_CNTNRS, DEC_SEA_CRGO_DTL_LNK, CNTNR_SEALS,
--               CNTNR_INSPECT_RSNS, XRAY_SUSPCT_PRE_GATE; SELECT / INSERT / UPDATE / DELETE on VSSL_BLS, VSSL_CNTNRS,
--               VSSL_BL_ITEMS, BL_OWNERS; UPDATE on MFST_FRAMES, SEA_DLVY_ITEMS, BA_STRG_REQ_ITEMS; DELETE on
--               VSSL_CNTNR_INSPCTS; EXECUTE on ACTIVITY_DB, HIJDATE_DB, STR_DB, DB_JOURNAL, SEA_SHPMT, GNRL, HAWKMA.
--               TODO: MISSING SOURCE SEA_SHPMT (CHK_AGNT_IS_ACTV, CHK_CNTNR_MRK_ENTRY, UPDATE_BL_DLVY_OWNER, ENABLE_MAFAME,
--               DISABLE_MAFAME), HAWKMA.IS_HAWKAMA_CNTNR_COMPLT, GNRL.GET_CUSTOMS_SETTING (signatures from the Forms calls).
-- History     : 2026-11-30 Claude Code 001 Initial migration (step 02, phase 1)
--               2026-11-30 Claude Code 002 Phase 2: ADJ_FUNS, CHECK_FUNCTION, CALL_FUNCTION, EXEC_FUNS, CHOSEN_DIALOG,
--                          FUNCTION_MODE, BLS_FUNCTION, CNTNRS_FUNCTION, DECOMP_START / DECOMP_NEXT,
--                          BL_ITEMS_GROUP_INSERT; the CHOSEN_FUN branches of VSSL_BLS / VSSL_CNTNRS / VSSL_BL_ITEMS PRE-UPDATE,
--                          VSSL_CNTNRS PRE-INSERT, OWNR_NM / GDS_TYPE_CD WHEN-VALIDATE-ITEM and BL_UNLD_DT VALIDATION (new
--                          trailing parameters with DEFAULT NULL: the 001 calls stay valid). Extra grants: SELECT on
--                          VSSL_BL_SHORTAGES (+ INSERT / UPDATE), SC_SYSTEM_OBJECTS, CSTMS_INSTS, SZD_REPORTS,
--                          DCLTN_GATE_TRANS, DCLTN_DLVY_STRGS, DCLTN_STRGS, COLL_ORDERS, LOAD_PERMITS; INSERT on VSSL_CNTNR_INSPCTS,
--                          BL_ITEM_ENTRIES, MFST_FRAMES; UPDATE on BA_STRG_CNTNRS; EXECUTE on REVENUE, SUPPORT_ENTRY,
--                          APEX_COLLECTION; SEA_SHPMT gets REVIEW_MFST_DATA, REVIEW_BL_DATA, CHNG_BL_STG, READJUST_MFST_STAGE,
--                          ACCEPT_SPECIAL_BL, CHK_CNTNR_CONTENTS, CAN_UPDATE_BL_OWNER (TODO: MISSING SOURCE, signatures
--                          from the Forms calls).
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS2120 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '008';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '008';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '008';

   FUNCTION PKG_VERSION
      RETURN VARCHAR2;

   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS2120';
   V_LAST_MODIFY_DT    VARCHAR2 (10) := '23-12-2026';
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
    -- APEX  : Process "P0_PAGE_PK CHECK" (Before Header, page 2120). P0_PAGE_PK = ROWID of the VSSL_MFSTS row (URL-safe
    --         from page 212001); a key the block WHERE clause would not query is cleared (MFST_TYPE of the menu, stage
    --         <> 1, P_MOSAFANEH, stage allowed for the user type - MFST_DT.KEY-NEXT-ITEM VALIDE_REC).
    PROCEDURE P0_PAGE_PK_CHECK (P_PAGE_PK       IN OUT VARCHAR2,
                                APP_P_MFST_TYPE IN     NUMBER,
                                P_MOSAFANEH     IN     NUMBER,
                                V_USR_TYPE      IN     NUMBER);

    -- Source: the "go to block" of the detail tabs (CG$M_TAB_1) - CREATE_RECORD in a detail block.
    -- APEX  : DA "<BLOCK> CREATE-RECORD" (FOS) of the add buttons of page 2120: checks that a record may be added
    --         (VSSL_BL_ITEMS needs the current BL, WHEN-NEW-RECORD-INSTANCE GO_BLOCK('VSSL_BLS')) and returns the URL of
    --         the dialog page (212002 - 212005); one line of JavaScript opens it.
    PROCEDURE OPEN_DIALOG (P_BLOCK     IN     VARCHAR2,
                           P_PAGE_PK   IN     VARCHAR2,
                           P_BL_SEQ    IN     NUMBER,
                           APP_ID      IN     NUMBER,
                           P_CALL_URL     OUT VARCHAR2);

    -- APEX  : Before Header process "MANIFEST CONTEXT" of the dialogs 212002 - 212005 (new record only): the master
    --         keys of the detail row (Designer copy-value-from VSSL_MFSTS.PORT_CD / MFST_TYPE / MFST_NBR / MFST_DT).
    PROCEDURE MANIFEST_CONTEXT (P_PAGE_PK   IN     VARCHAR2,
                                P_PORT_CD      OUT NUMBER,
                                P_MFST_TYPE    OUT NUMBER,
                                P_MFST_NBR     OUT NUMBER,
                                P_MFST_DT      OUT VARCHAR2);

    -- Source: POST-INSERT / POST-DELETE of VSSL_BLS, VSSL_CNTNRS, VSSL_BL_ITEMS and BL_OWNER.POST-UPDATE
    --         (SEA_SHPMT.DISABLE_MAFAME) + FORM.POST-DATABASE-COMMIT.
    -- APEX  : Processes "<BLOCK> POST-INSERT" / "<BLOCK> POST-DELETE" of the dialogs.
    PROCEDURE DISABLE_MAFAME;

    -- =========================================================================
    -- FORM LEVEL
    -- =========================================================================
    -- Source: FORM.WHEN-NEW-FORM-INSTANCE (agent user without agent number -> 18-70, EXIT_FORM) + INIT_FORM.
    -- APEX  : Process "WHEN-NEW-FORM-INSTANCE" (Before Header, page 2120).
    PROCEDURE WHEN_NEW_FORM_INSTANCE (V_USR_TYPE      IN NUMBER,
                                      P_SHPG_AGNT_NBR IN NUMBER);

    -- Source: FORM.WHEN-NEW-FORM-INSTANCE - the caller's parameters P_MFST_PORT_CD / P_MFST_NBR / P_MFST_DT (and
    --         P_MFST_STAT <= 1 -> 18-810, EXIT_FORM): EXECUTE_QUERY of the manifest.
    -- APEX  : Process "PARAMETERS ENTRY" (Before Header, page 2120). The caller (SPSS2110 CD20_OPEN_DTLS_FRM) sets the
    --         application items; the manifest found becomes P0_PAGE_PK and the items are cleared (used once).
    PROCEDURE PARAMETERS_ENTRY (P_MFST_PORT_CD  IN OUT NUMBER,
                                P_MFST_NBR      IN OUT NUMBER,
                                P_MFST_DT       IN OUT VARCHAR2,
                                P_MFST_STAT     IN OUT NUMBER,
                                APP_P_MFST_TYPE IN     NUMBER,
                                P_MOSAFANEH     IN     NUMBER,
                                V_USR_TYPE      IN     NUMBER,
                                P_PAGE_PK       IN OUT VARCHAR2);

    -- =========================================================================
    -- BLOCK VSSL_MFSTS (query-only header)
    -- =========================================================================
    -- Source: VSSL_MFSTS.MFST_NBR.KEY-NEXT-ITEM (COUNT: 0 -> 18-710, 1 -> EXECUTE_QUERY, > 1 -> SHOW_MFST_LOV)
    -- APEX  : DA "MFST_NBR WHEN-VALIDATE-ITEM" (FOS); P_MFST_EXISTS = Y fires the Submit EXECUTE_QUERY, M (several
    --         manifests with the number) opens the search page 212001 in place of LOV form LOV_VSSL_MFSTS.
    PROCEDURE MFST_NBR_WHEN_VALIDATE_ITEM (P_PORT_CD     IN     NUMBER,
                                           P_MFST_TYPE   IN     NUMBER,
                                           P_MFST_NBR    IN     NUMBER,
                                           P_MFST_EXISTS    OUT VARCHAR2);

    -- Source: block WHERE clause of VSSL_MFSTS (PORT_CD / MFST_TYPE / MFST_NBR, MFST_STG_CD <> 1, P_MOSAFANEH) +
    --         MFST_DT.KEY-NEXT-ITEM / SHOW_MFST_LOV (VALIDE_REC: user type 2 not stage 1, user type 3 not 1, 4, 6).
    -- APEX  : Process "EXECUTE-QUERY" (After Submit, request EXECUTE_QUERY): returns the ROWID for P0_PAGE_PK.
    FUNCTION PRE_QUERY (P_PORT_CD   IN NUMBER,
                        P_MFST_TYPE IN NUMBER,
                        P_MFST_NBR  IN NUMBER,
                        P_MOSAFANEH IN NUMBER,
                        V_USR_TYPE  IN NUMBER)
       RETURN VARCHAR2;

    -- Source: VSSL_MFSTS.POST-QUERY (CGFK$QRY_VSSL_MFSTS_VM_SHP_FK ship name / nationality, VM_SHAG_FK agent,
    --         VM_SDP_FK port) + PRE-RECORD CHECK_MFST_CNTNRS (SUM of MFST_FRAMES.AGNT_TOT_CNTNRS: containers tab).
    -- APEX  : Process "POST-QUERY" (Before Header, page 2120, after Initialize form).
    PROCEDURE POST_QUERY (P_PORT_CD              IN     NUMBER,
                          P_MFST_TYPE            IN     NUMBER,
                          P_MFST_NBR             IN     NUMBER,
                          P_MFST_DT              IN     VARCHAR2,
                          P_SHIP_CD              IN     NUMBER,
                          P_SHPG_AGNT_NBR        IN     NUMBER,
                          P_PORT_NAME               OUT VARCHAR2,
                          P_AGNT_ARBC_NAME          OUT VARCHAR2,
                          P_L_SHP_VSSL_ARBC_NAME    OUT VARCHAR2,
                          P_L_SHP_NTLY_CTRY_CD      OUT NUMBER,
                          P_FRAME_CNTNRS            OUT NUMBER);

    -- Source: VSSL_MFSTS.WHEN-CREATE-RECORD -> PU INIT_REC (MFST_TYPE := :PARAMETER.P_MFST_TYPE; PORT_CD := the user's
    --         port, 30 for port 34 where it stays entrable; PORT_NAME).
    -- APEX  : Process "WHEN-CREATE-RECORD" (Before Header, page 2120, no manifest open).
    PROCEDURE WHEN_CREATE_RECORD (P_CURR_PORT_CD   IN     NUMBER,
                                  APP_P_MFST_TYPE  IN     NUMBER,
                                  P_PORT_CD           OUT NUMBER,
                                  P_PORT_NAME         OUT VARCHAR2,
                                  P_MFST_TYPE         OUT NUMBER);

    -- Source: the detail blocks' insert rules that do not depend on a record: P_PORT_TYPE = 2 (PRE-INSERT FTF) and
    --         the EDI manifest of an agent user with activity 18-1-15 (WHEN-NEW-RECORD-INSTANCE MAKE_BLOCK_QUERY_ONLY).
    -- APEX  : Computation P2120_DETAILS_INSERT (Y / N) - condition of the add buttons of page 2120.
    FUNCTION DETAILS_INSERT_ALLOWED (P_PAGE_PK   IN VARCHAR2,
                                     P_PORT_TYPE IN NUMBER,
                                     V_USR_TYPE  IN NUMBER)
       RETURN VARCHAR2;

    -- Source: block VSSL_MFSTS - no delete (the header is query-only in this form).
    -- APEX  : Process "PRE-DELETE" (After Submit, request DELETE of the page 0 toolbar).
    PROCEDURE PRE_DELETE;

    -- =========================================================================
    -- BLOCK VSSL_BLS (dialog 212002)
    -- =========================================================================
    -- Source: VSSL_BLS.POST-QUERY (owner name / importer, HAWKMA flags, SHOW_DCLTN / declaration of types 2, 3,
    --         ENDORSEMENT lock, contractor, FILL_LOAD_PERMIT / FILL_STRG_REQ / FILL_VYG, CGFK$QRY_VSSL_BLS_* names).
    -- APEX  : Process "VSSL_BLS POST-QUERY" (Before Header, after Initialize form, when P212002_ROW_ID is set).
    PROCEDURE VSSL_BLS_POST_QUERY (P_PAGE_PK                  IN     VARCHAR2,
                                   P_CURR_PORT_CD             IN     NUMBER,
                                   P_BL_SEQ                   IN     NUMBER,
                                   P_OWNER_NBR                IN     NUMBER,
                                   P_STRG_LOC_CD              IN     NUMBER,
                                   P_ENDORSEMENT              IN     NUMBER,
                                   P_PORT_CNTRCTR_CD          IN     VARCHAR2,
                                   P_BL_STA_CD                IN     NUMBER,
                                   P_SHPG_AGNT_NBR            IN     NUMBER,
                                   P_DLVRY_PORT_CD            IN     NUMBER,
                                   P_BUYER_NBR                IN     NUMBER,
                                   P_CTRY_CD                  IN     NUMBER,
                                   P_FRGN_PORT_CD             IN     VARCHAR2,
                                   P_DCLTN_ISN                IN OUT NUMBER,
                                   P_STATS_DCLTN_ISN          IN     NUMBER,
                                   P_OWNR_NM                     OUT VARCHAR2,
                                   P_IMPR_NBR                    OUT NUMBER,
                                   P_SUSP_GOV_FLAG               OUT NUMBER,
                                   P_BILL_TYPE                   OUT VARCHAR2,
                                   P_DCLTN_STAT_TYPE             OUT VARCHAR2,
                                   P_DCLTN_STA_DESC              OUT VARCHAR2,
                                   P_DCLTN_NBR                   OUT NUMBER,
                                   P_DCLTN_DT                    OUT VARCHAR2,
                                   P_DO_NO                       OUT VARCHAR2,
                                   P_DO_DATE                     OUT VARCHAR2,
                                   P_DLVRY_PORT_LABEL            OUT VARCHAR2,
                                   P_ENDORSEMENT_LOCKED          OUT VARCHAR2,
                                   P_PC_PORT_CNTRCTR_ANAME       OUT VARCHAR2,
                                   P_APP_NBR                     OUT NUMBER,
                                   P_APP_DT                      OUT VARCHAR2,
                                   P_APP_NBR_LABEL               OUT VARCHAR2,
                                   P_APP_DT_LABEL                OUT VARCHAR2,
                                   P_AGNT_ARBC_NAME              OUT VARCHAR2,
                                   P_PORT_NAME                   OUT VARCHAR2,
                                   P_BUYER_ARBC_NAME             OUT VARCHAR2,
                                   P_BUYER_ENG_NAME              OUT VARCHAR2,
                                   P_CRTY_ARBC_NAME              OUT VARCHAR2,
                                   P_PORT_ENG_NAME               OUT VARCHAR2);

    -- Source: VSSL_BLS.WHEN-CREATE-RECORD (agent of an agent user / the only frame agent, BL_UNLD_DT := header UNLD_DT,
    --         DLVRY_PORT_CD := P_CURR_PORT_CD, type 3 description, VB_TYPE, type 4 storage) + WHEN-NEW-RECORD-INSTANCE
    --         defaults of a new record (type 2 -> SHPMT_TYPE_CD 9).
    -- APEX  : Process "VSSL_BLS WHEN-CREATE-RECORD" (Before Header, when P212002_ROW_ID is null).
    PROCEDURE VSSL_BLS_WHEN_CREATE_RECORD (P_PAGE_PK            IN     VARCHAR2,
                                           P_CURR_PORT_CD       IN     NUMBER,
                                           V_USR_TYPE           IN     NUMBER,
                                           APP_P_SHPG_AGNT_NBR  IN     NUMBER,
                                           P_SHPG_AGNT_NBR         OUT NUMBER,
                                           P_AGNT_ARBC_NAME        OUT VARCHAR2,
                                           P_BL_UNLD_DT            OUT VARCHAR2,
                                           P_DLVRY_PORT_CD         OUT NUMBER,
                                           P_PORT_NAME             OUT VARCHAR2,
                                           P_BL_SHPMT_GNRL_DESC    OUT VARCHAR2,
                                           P_VB_TYPE               OUT NUMBER,
                                           P_STRG_LOC_CD        IN OUT NUMBER,
                                           P_SHPMT_TYPE_CD      IN OUT NUMBER);

    -- Source: VSSL_BLS.WHEN-NEW-RECORD-INSTANCE (MAKE_BLOCK_FULL_OPERATION / QUERY_ONLY and MAKE_FIELD_ENTRABLE rules,
    --         EDI / delivery-order EDI pending, BL_STA_CD 33 of an agent user recomputed, DO_SET_2_COLS X-ray items) -
    --         the full name VSSL_BLS_WHEN_NEW_RECORD_INSTANCE is 33 bytes.
    -- APEX  : Process "VSSL_BLS WHEN-NEW-RECORD-INSTANCE" (Before Header): flag items (Y / N) used by the item Read Only
    --         conditions and the button conditions of dialog 212002.
    PROCEDURE VSSL_BLS_NEW_RECORD_INSTANCE (P_PAGE_PK             IN     VARCHAR2,
                                            P_BL_SEQ              IN     NUMBER,
                                            P_BL_STG_CD           IN     NUMBER,
                                            P_BL_STA_CD           IN OUT NUMBER,
                                            P_SHPG_AGNT_NBR       IN     NUMBER,
                                            P_SHPMT_TYPE_CD       IN     NUMBER,
                                            P_BL_TOT_ITEMS        IN     NUMBER,
                                            P_DCLTN_ISN           IN     NUMBER,
                                            P_STATS_DCLTN_ISN     IN     NUMBER,
                                            P_BL_RMRKS            IN     VARCHAR2,
                                            P_STRG_LOC_CD         IN     NUMBER,
                                            P_MOSAFANEH           IN     NUMBER,
                                            V_USR_TYPE            IN     NUMBER,
                                            APP_P_SHPG_AGNT_NBR   IN     NUMBER,
                                            P_PORT_TYPE           IN     NUMBER,
                                            P_JOB_ID              IN     NUMBER,
                                            P_INSERT_ALLOWED         OUT VARCHAR2,
                                            P_UPDATE_ALLOWED         OUT VARCHAR2,
                                            P_DELETE_ALLOWED         OUT VARCHAR2,
                                            P_AGENT_LOCKED           OUT VARCHAR2,
                                            P_SHPMT_TYPE_LOCKED      OUT VARCHAR2,
                                            P_PNLTY_STA_LOCKED       OUT VARCHAR2,
                                            P_DECOMP_VISIBLE         OUT VARCHAR2,
                                            P_RMRKS_LOCKED           OUT VARCHAR2,
                                            P_DCLTN_STA_VISIBLE      OUT VARCHAR2,
                                            P_XRAY_VISIBLE           OUT VARCHAR2,
                                            P_XRAY_LOCKED            OUT VARCHAR2,
                                            P_EDI_STA_CD             OUT NUMBER,
                                            P_DLVY_EDI_PENDING       OUT NUMBER,
                                            P_SRCE_SITE              OUT VARCHAR2,
                                            P_OLD_STRG_LOC_CD        OUT NUMBER);

    -- Source: VSSL_BLS.WHEN-VALIDATE-RECORD (type 1: containers / items by SHPMT_TYPE_CD, 18-820 ... 18-850) +
    --         CGCC$CHK_CONS_ON_VF of DLVRY_PORT_CD (types 1, 4 need BL_UNLD_DT and DLVRY_PORT_CD).
    -- APEX  : Validation "VSSL_BLS WHEN-VALIDATE-RECORD" (requests CREATE / SAVE).
    FUNCTION VSSL_BLS_RECORD_VALIDATION (P_MFST_TYPE     IN NUMBER,
                                         P_SHPMT_TYPE_CD IN NUMBER,
                                         P_BL_CNTNRS_QTY IN NUMBER,
                                         P_BL_TOT_ITEMS  IN NUMBER,
                                         P_BL_UNLD_DT    IN VARCHAR2,
                                         P_DLVRY_PORT_CD IN NUMBER)
       RETURN VARCHAR2;

    -- Source: VSSL_BLS.BL_SEQ.WHEN-VALIDATE-ITEM (new BL of an agent user of another agent: CHECK_BL_AGNT -> 18-860)
    -- APEX  : Validation "BL_SEQ VALIDATION" (request CREATE).
    FUNCTION BL_SEQ_VALIDATION (P_PAGE_PK     IN VARCHAR2,
                                V_USR_TYPE    IN NUMBER,
                                P_SHPG_AGNT_NBR IN NUMBER)
       RETURN VARCHAR2;

    -- Source: VSSL_BLS.BL_NBR.WHEN-VALIDATE-ITEM (special characters -> FTF, CGUV$CHK_VB_BL_NBR_UK, MSGGETTEXT 78)
    -- APEX  : Validation "BL_NBR VALIDATION" + DA "BL_NBR WHEN-VALIDATE-ITEM".
    FUNCTION BL_NBR_VALIDATION (P_PAGE_PK IN VARCHAR2,
                                P_ROW_ID  IN VARCHAR2,
                                P_BL_NBR  IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: VSSL_BLS.SHPG_AGNT_NBR.WHEN-VALIDATE-ITEM (SEA_SHPMT.CHK_AGNT_IS_ACTV; own port: frame 18-985, frame EDI 4
    --         18-374, BLs >= frame total 18-870, frame EDI activity + EDI 3 18-373; CGFK$CHK_VSSL_BLS_VB_SHAG_FK)
    -- APEX  : Validation "VSSL_BLS SHPG_AGNT_NBR VALIDATION" + DA "VSSL_BLS SHPG_AGNT_NBR WHEN-VALIDATE-ITEM".
    FUNCTION BLS_SHPG_AGNT_NBR_VALIDATION (P_PAGE_PK       IN VARCHAR2,
                                           P_ROW_ID        IN VARCHAR2,
                                           P_SHPG_AGNT_NBR IN NUMBER,
                                           P_CURR_PORT_CD  IN NUMBER)
       RETURN VARCHAR2;

    -- Source: same trigger - agent name and PNLTY_STA entrable (GET_EXCEED_BL > 0 and P_PORT_TYPE <> 2).
    -- APEX  : DA "VSSL_BLS SHPG_AGNT_NBR WHEN-VALIDATE-ITEM" (FOS, Items to Return).
    PROCEDURE BLS_AGNT_WHEN_VALIDATE_ITEM (P_PAGE_PK          IN     VARCHAR2,
                                           P_SHPG_AGNT_NBR    IN     NUMBER,
                                           P_BL_STG_CD        IN     NUMBER,
                                           P_PORT_TYPE        IN     NUMBER,
                                           P_AGNT_ARBC_NAME      OUT VARCHAR2,
                                           P_PNLTY_STA_LOCKED    OUT VARCHAR2);

    -- Source: VSSL_BLS.SHPMT_TYPE_CD.WHEN-VALIDATE-ITEM (type 1: required; frame without containers -> only 4, 6, 9
    --         (18-396)).
    -- APEX  : Validation "VSSL_BLS SHPMT_TYPE_CD VALIDATION".
    FUNCTION BLS_SHPMT_TYPE_CD_VALIDATION (P_PAGE_PK       IN VARCHAR2,
                                           P_SHPMT_TYPE_CD IN NUMBER,
                                           P_SHPG_AGNT_NBR IN NUMBER)
       RETURN VARCHAR2;

    -- Source: same trigger - BL_CNTNRS_QTY set / locked by the shipment type (2, 3 -> 1; 4, 6, 9 -> 0; 8 locked).
    -- APEX  : DA "VSSL_BLS SHPMT_TYPE_CD WHEN-VALIDATE-ITEM" (FOS, Items to Return).
    PROCEDURE SHPMT_TYPE_WHEN_VALIDATE_ITEM (P_MFST_TYPE          IN     NUMBER,
                                             P_SHPMT_TYPE_CD      IN     NUMBER,
                                             P_BL_CNTNRS_QTY      IN OUT NUMBER,
                                             P_CNTNRS_QTY_LOCKED     OUT VARCHAR2);

    -- Source: VSSL_BLS.OWNER_NBR.WHEN-VALIDATE-ITEM (owner of the manifest; not found -> FTF) + CGFK$CHK_VSSL_BLS_VB_BO_FK
    -- APEX  : Validation "OWNER_NBR VALIDATION" + DA "OWNER_NBR WHEN-VALIDATE-ITEM".
    FUNCTION OWNER_NBR_VALIDATION (P_PAGE_PK   IN VARCHAR2,
                                   P_OWNER_NBR IN NUMBER)
       RETURN VARCHAR2;

    -- Source: same trigger - owner name and importer (BL_OWNERS).
    PROCEDURE OWNER_NBR_WHEN_VALIDATE_ITEM (P_PAGE_PK   IN     VARCHAR2,
                                            P_OWNER_NBR IN     NUMBER,
                                            P_OWNR_NM      OUT VARCHAR2,
                                            P_IMPR_NBR     OUT NUMBER);

    -- Source: VSSL_BLS.OWNR_NM.WHEN-VALIDATE-ITEM (no owner number: an owner with the same standard name -> 18-855 and its
    --         number)
    -- APEX  : DA "OWNR_NM WHEN-VALIDATE-ITEM" (FOS, Items to Return P212002_OWNER_NBR).
    PROCEDURE OWNR_NM_WHEN_VALIDATE_ITEM (P_PAGE_PK   IN     VARCHAR2,
                                          P_OWNR_NM   IN     VARCHAR2,
                                          P_OWNER_NBR IN OUT NUMBER,
                                          P_CHOSEN_FUN IN     VARCHAR2 DEFAULT NULL);

    -- Source: VSSL_BLS.IMPR_NBR.WHEN-VALIDATE-ITEM (types <> 3: importer of the manifest port -> owner name, 18-220)
    -- APEX  : Validation "VSSL_BLS IMPR_NBR VALIDATION" + DA "VSSL_BLS IMPR_NBR WHEN-VALIDATE-ITEM".
    FUNCTION BLS_IMPR_NBR_VALIDATION (P_PAGE_PK  IN VARCHAR2,
                                      P_IMPR_NBR IN NUMBER)
       RETURN VARCHAR2;

    PROCEDURE IMPR_NBR_WHEN_VALIDATE_ITEM (P_PAGE_PK  IN     VARCHAR2,
                                           P_IMPR_NBR IN     NUMBER,
                                           P_OWNR_NM  IN OUT VARCHAR2);

    -- Source: VSSL_BLS.FRGN_PORT_CD.WHEN-VALIDATE-ITEM (FORIEGN_PORTS of CTRY_CD, sea port, status 1; FTF) +
    --         CGFK$CHK_VSSL_BLS_VB_FP_FK
    -- APEX  : Validation "FRGN_PORT_CD VALIDATION" + DA "FRGN_PORT_CD WHEN-VALIDATE-ITEM".
    FUNCTION FRGN_PORT_CD_VALIDATION (P_CTRY_CD      IN NUMBER,
                                      P_FRGN_PORT_CD IN VARCHAR2)
       RETURN VARCHAR2;

    PROCEDURE FRGN_PORT_WHEN_VALIDATE_ITEM (P_CTRY_CD       IN     NUMBER,
                                            P_FRGN_PORT_CD  IN     VARCHAR2,
                                            P_PORT_ENG_NAME    OUT VARCHAR2);

    -- Source: VSSL_BLS.BL_TOT_KG_WGT.WHEN-VALIDATE-ITEM (types <> 3: > 0 (18-875), >= weight of the items (18-880))
    FUNCTION BL_TOT_KG_WGT_VALIDATION (P_PAGE_PK       IN VARCHAR2,
                                       P_BL_SEQ        IN NUMBER,
                                       P_BL_TOT_KG_WGT IN NUMBER)
       RETURN VARCHAR2;

    -- Source: VSSL_BLS.BL_TOT_ITEMS.WHEN-VALIDATE-ITEM (types <> 3: > 0 (18-890), >= items entered (18-287))
    FUNCTION BL_TOT_ITEMS_VALIDATION (P_PAGE_PK      IN VARCHAR2,
                                      P_BL_SEQ       IN NUMBER,
                                      P_BL_TOT_ITEMS IN NUMBER)
       RETURN VARCHAR2;

    -- Source: same trigger - SHPMT_TYPE_CD 1 and more than 2 items: suggested weight per item in BL_RMRKS; 8:
    --         BL_CNTNRS_QTY := BL_TOT_ITEMS.
    PROCEDURE BL_TOT_ITEMS_VALIDATE_ITEM (P_MFST_TYPE     IN     NUMBER,
                                          P_SHPMT_TYPE_CD IN     NUMBER,
                                          P_BL_TOT_ITEMS  IN     NUMBER,
                                          P_BL_TOT_KG_WGT IN     NUMBER,
                                          P_BL_RMRKS      IN OUT VARCHAR2,
                                          P_BL_CNTNRS_QTY IN OUT NUMBER);

    -- Source: VSSL_BLS.BL_CNTNRS_QTY.WHEN-VALIDATE-ITEM (types <> 3: >= containers of the items (18-288))
    FUNCTION BL_CNTNRS_QTY_VALIDATION (P_PAGE_PK       IN VARCHAR2,
                                       P_BL_SEQ        IN NUMBER,
                                       P_BL_CNTNRS_QTY IN NUMBER)
       RETURN VARCHAR2;

    -- Source: VSSL_BLS.BL_UNLD_DT.WHEN-VALIDATE-ITEM (Hijri date; header UNLD_DT later -> 18-284; more than
    --         MFST_DT_CHK_DAYS days from the header UNLD_DT -> text)
    FUNCTION BL_UNLD_DT_VALIDATION (P_PAGE_PK    IN VARCHAR2,
                                    P_BL_UNLD_DT IN VARCHAR2,
                                    P_CHOSEN_FUN IN VARCHAR2 DEFAULT NULL)
       RETURN VARCHAR2;

    -- Source: VSSL_BLS.STRG_LOC_CD.WHEN-VALIDATE-ITEM (transferred manifest and transit yard 4 -> 18-286)
    FUNCTION BLS_STRG_LOC_CD_VALIDATION (P_PAGE_PK     IN VARCHAR2,
                                         P_STRG_LOC_CD IN NUMBER)
       RETURN VARCHAR2;

    -- Source: VSSL_BLS.CTRY_CD.WHEN-VALIDATE-ITEM (ALLOW_SHPNG_FROM_SA = N: not 100, active country; FTF)
    FUNCTION BLS_CTRY_CD_VALIDATION (P_CTRY_CD IN NUMBER)
       RETURN VARCHAR2;

    -- Source: same trigger - country name; the foreign port is cleared.
    PROCEDURE BLS_CTRY_WHEN_VALIDATE_ITEM (P_CTRY_CD        IN     NUMBER,
                                           P_CRTY_ARBC_NAME    OUT VARCHAR2,
                                           P_FRGN_PORT_CD      OUT VARCHAR2,
                                           P_PORT_ENG_NAME     OUT VARCHAR2);

    -- Source: VSSL_BLS.DLVRY_PORT_CD.WHEN-VALIDATE-ITEM (active SD_PORTS; FTF / 'لا يوجد جمرك بهذا الرمز')
    FUNCTION DLVRY_PORT_CD_VALIDATION (P_DLVRY_PORT_CD IN NUMBER)
       RETURN VARCHAR2;

    PROCEDURE DLVRY_PORT_WHEN_VALIDATE_ITEM (P_DLVRY_PORT_CD IN     NUMBER,
                                             P_PORT_NAME        OUT VARCHAR2);

    -- Source: VSSL_BLS.PORT_CNTRCTR_CD.WHEN-VALIDATE-ITEM (required, active contractor; 18-406)
    FUNCTION PORT_CNTRCTR_CD_VALIDATION (P_PORT_CNTRCTR_CD IN VARCHAR2)
       RETURN VARCHAR2;

    PROCEDURE CNTRCTR_WHEN_VALIDATE_ITEM (P_PORT_CNTRCTR_CD       IN     VARCHAR2,
                                          P_PC_PORT_CNTRCTR_ANAME    OUT VARCHAR2);

    -- Source: VSSL_BLS.BUYER_NBR.WHEN-VALIDATE-ITEM (oil manifest: required, OIL_BUYERS of the port with REC_STA 1)
    FUNCTION BUYER_NBR_VALIDATION (P_PAGE_PK   IN VARCHAR2,
                                   P_BUYER_NBR IN NUMBER)
       RETURN VARCHAR2;

    PROCEDURE BUYER_NBR_WHEN_VALIDATE_ITEM (P_PAGE_PK         IN     VARCHAR2,
                                            P_BUYER_NBR       IN     NUMBER,
                                            P_BUYER_ARBC_NAME    OUT VARCHAR2,
                                            P_BUYER_ENG_NAME     OUT VARCHAR2);

    -- Source: VSSL_BLS.TONS_QTY.WHEN-VALIDATE-ITEM (oil manifest: > 0; FTF) - BARRELS_QTY 18-885 is a message only.
    FUNCTION TONS_QTY_VALIDATION (P_MFST_TYPE IN NUMBER,
                                  P_TONS_QTY  IN NUMBER)
       RETURN VARCHAR2;

    -- Source: VSSL_BLS.PRE-INSERT (P_PORT_TYPE 2 FTF, DEST_PORT_CD, frame counts by PNLTY_STA, contractor 18-406,
    --         FRGN_PORT_TYPE_CD 1, new BL_OWNERS row, BL_SEQ MAX + 1, SHPMT_TYPE_CD 9 for export, HAWKMA refusal (v19), activity
    --         18-4-1, ENABLE_MAFAME) + PNLTY_STA.WHEN-VALIDATE-ITEM (PNLTY_STA 2 -> BL_STA_CD 11, else 1)
    -- APEX  : Process "VSSL_BLS PRE-INSERT" (After Submit, request CREATE, before Process form). P_MESSAGE stays empty
    --         since Forms v19 (the HAWKMA information text became a refusal).
    PROCEDURE VSSL_BLS_PRE_INSERT (P_PAGE_PK          IN     VARCHAR2,
                                   P_SHPG_AGNT_NBR    IN     NUMBER,
                                   P_PNLTY_STA        IN     NUMBER,
                                   P_PORT_CNTRCTR_CD  IN     VARCHAR2,
                                   P_OWNR_NM          IN     VARCHAR2,
                                   P_IMPR_NBR         IN     NUMBER,
                                   P_STRG_LOC_CD      IN     NUMBER,
                                   P_BL_NBR           IN     VARCHAR2,
                                   P_BL_SEQ           IN OUT NUMBER,
                                   P_OWNER_NBR        IN OUT NUMBER,
                                   P_DEST_PORT_CD     IN OUT VARCHAR2,
                                   P_FRGN_PORT_TYPE_CD   OUT VARCHAR2,
                                   P_SHPMT_TYPE_CD    IN OUT NUMBER,
                                   P_BL_STA_CD        IN OUT NUMBER,
                                   P_MESSAGE             OUT VARCHAR2,
                                   P_PORT_TYPE        IN     NUMBER,
                                   P_CURR_PORT_CD     IN     NUMBER,
                                   SSO_APP_USER       IN     VARCHAR2,
                                   P_GLOBAL_V_WS_ID   IN     VARCHAR2);

    -- Source: VSSL_BLS.PRE-UPDATE (contractor 18-406, HAWKMA refusal (v19), ENABLE_MAFAME, PNLTY_STA changes and the frame counts, new owner,
    --         activity 18-4-2; the CHOSEN_FUN / GLOBAL.BL_UNLD_DT / BL_CRRCT branches are phase 2) +
    --         PNLTY_STA.WHEN-VALIDATE-ITEM (a changed PNLTY_STA: 2 -> BL_STA_CD 11, else 1)
    -- APEX  : Process "VSSL_BLS PRE-UPDATE" (request SAVE). P_MESSAGE = information text (frame counts changed).
    PROCEDURE VSSL_BLS_PRE_UPDATE (P_PAGE_PK          IN     VARCHAR2,
                                   P_ROW_ID           IN     VARCHAR2,
                                   P_BL_SEQ           IN     NUMBER,
                                   P_SHPG_AGNT_NBR    IN     NUMBER,
                                   P_PNLTY_STA        IN     NUMBER,
                                   P_PORT_CNTRCTR_CD  IN     VARCHAR2,
                                   P_STRG_LOC_CD      IN     NUMBER,
                                   P_OWNR_NM          IN     VARCHAR2,
                                   P_IMPR_NBR         IN     NUMBER,
                                   P_OWNER_NBR        IN OUT NUMBER,
                                   P_BL_STA_CD        IN OUT NUMBER,
                                   P_MESSAGE             OUT VARCHAR2,
                                   P_CURR_PORT_CD     IN     NUMBER,
                                   SSO_APP_USER       IN     VARCHAR2,
                                   P_GLOBAL_V_WS_ID   IN     VARCHAR2,
                                   P_BL_SHPMT_GNRL_DESC IN     VARCHAR2 DEFAULT NULL,
                                   P_CHOSEN_FUN       IN     VARCHAR2 DEFAULT NULL,
                                   P_UPDATE_ITEMS     IN     VARCHAR2 DEFAULT NULL,
                                   G_PORT_CD          IN     VARCHAR2 DEFAULT NULL,
                                   G_SUPP_TITLE_CD    IN     VARCHAR2 DEFAULT NULL,
                                   G_LETTER_NBR       IN     VARCHAR2 DEFAULT NULL,
                                   G_LETTER_DT        IN     VARCHAR2 DEFAULT NULL);

    -- Source: VSSL_BLS.POST-UPDATE (storage location changed and not 2 / 4: items of the BL and their containers get it;
    --         journaling off; DISABLE_MAFAME)
    -- APEX  : Process "VSSL_BLS POST-UPDATE" (request SAVE, after Process form).
    PROCEDURE VSSL_BLS_POST_UPDATE (P_PAGE_PK         IN VARCHAR2,
                                    P_BL_SEQ          IN NUMBER,
                                    P_STRG_LOC_CD     IN NUMBER,
                                    P_SHPMT_TYPE_CD   IN NUMBER,
                                    P_OLD_STRG_LOC_CD IN NUMBER);

    -- Source: VSSL_BLS.KEY-DELREC + PRE-DELETE (CHECK_PENALITIES_VSS_BILLS, P_PORT_TYPE 2, frame EDI 4 -> 18-376,
    --         activity 18-4-3, ENABLE_MAFAME, CGRI$CHK_VSSL_BLS)
    -- APEX  : Process "VSSL_BLS PRE-DELETE" (request DELETE, before Process form - DELETE).
    PROCEDURE VSSL_BLS_PRE_DELETE (P_PAGE_PK        IN VARCHAR2,
                                   P_BL_SEQ         IN NUMBER,
                                   P_SHPG_AGNT_NBR  IN NUMBER,
                                   P_PORT_TYPE      IN NUMBER,
                                   P_CURR_PORT_CD   IN NUMBER,
                                   SSO_APP_USER     IN VARCHAR2,
                                   P_GLOBAL_V_WS_ID IN VARCHAR2);

    -- =========================================================================
    -- BLOCK VSSL_CNTNRS (dialog 212003)
    -- =========================================================================
    -- Source: VSSL_CNTNRS.POST-QUERY (agent, container type) + WHEN-NEW-RECORD-INSTANCE XRAY_RESULT and EMPTY_BL_SEQ /
    --         EMPTY_BL_NBR (current BL of type 8) + PRE-DELETE count of VSSL_CNTNR_INSPCTS.
    -- APEX  : Process "VSSL_CNTNRS POST-QUERY" (Before Header, P212003_ROW_ID set).
    PROCEDURE VSSL_CNTNRS_POST_QUERY (P_PAGE_PK          IN     VARCHAR2,
                                      P_CURRENT_BL_SEQ   IN     NUMBER,
                                      P_CNTNR_SEQ        IN     NUMBER,
                                      P_SHPG_AGNT_NBR    IN     NUMBER,
                                      P_CNTNR_TYPE_CD    IN     NUMBER,
                                      P_STRG_LOC_CD      IN     NUMBER,
                                      P_AGNT_ARBC_NAME      OUT VARCHAR2,
                                      P_CNTNR_TYPE          OUT VARCHAR2,
                                      P_XRAY_RESULT         OUT VARCHAR2,
                                      P_EMPTY_BL_SEQ        OUT NUMBER,
                                      P_EMPTY_BL_NBR        OUT VARCHAR2,
                                      P_INSPECTION_COUNT    OUT NUMBER);

    -- Source: VSSL_CNTNRS.WHEN-CREATE-RECORD (agent, storage / shipment type of the last container, type 4 storage,
    --         empty container of the current BL of type 8) + WHEN-NEW-RECORD-INSTANCE (type 2 -> SHPMT_TYPE_CD 5)
    PROCEDURE VSSL_CNTNRS_WHEN_CREATE_RECORD (P_PAGE_PK            IN     VARCHAR2,
                                              P_CURRENT_BL_SEQ     IN     NUMBER,
                                              V_USR_TYPE           IN     NUMBER,
                                              APP_P_SHPG_AGNT_NBR  IN     NUMBER,
                                              P_SHPG_AGNT_NBR         OUT NUMBER,
                                              P_AGNT_ARBC_NAME        OUT VARCHAR2,
                                              P_STRG_LOC_CD        IN OUT NUMBER,
                                              P_SHPMT_TYPE_CD      IN OUT NUMBER,
                                              P_EMPTY_BL_SEQ          OUT NUMBER,
                                              P_EMPTY_BL_NBR          OUT VARCHAR2);

    -- Source: VSSL_CNTNRS.WHEN-NEW-RECORD-INSTANCE (+ PRE-RECORD ADJ_1_COL) - full name 34 bytes.
    -- APEX  : Process "VSSL_CNTNRS WHEN-NEW-RECORD-INSTANCE" (Before Header): flag items of dialog 212003.
    PROCEDURE CNTNRS_NEW_RECORD_INSTANCE (P_PAGE_PK            IN     VARCHAR2,
                                          P_CURRENT_BL_SEQ     IN     NUMBER,
                                          P_CNTNR_SEQ          IN     NUMBER,
                                          P_SHPG_AGNT_NBR      IN     NUMBER,
                                          P_CNTNR_TYPE_CD      IN     NUMBER,
                                          P_MOSAFANEH          IN     NUMBER,
                                          V_USR_TYPE           IN     NUMBER,
                                          APP_P_SHPG_AGNT_NBR  IN     NUMBER,
                                          P_INSERT_ALLOWED        OUT VARCHAR2,
                                          P_UPDATE_ALLOWED        OUT VARCHAR2,
                                          P_DELETE_ALLOWED        OUT VARCHAR2,
                                          P_AGENT_LOCKED          OUT VARCHAR2,
                                          P_SHPMT_TYPE_LOCKED     OUT VARCHAR2,
                                          P_STRG_LOC_LOCKED       OUT VARCHAR2,
                                          P_GOODS_WT_LOCKED       OUT VARCHAR2,
                                          P_EMPTY_BL_VISIBLE      OUT VARCHAR2,
                                          P_INSPCT_VISIBLE        OUT VARCHAR2,
                                          P_INSPCT_LOCKED         OUT VARCHAR2,
                                          P_MIN_TARE_WGT          OUT NUMBER);

    -- Source: VSSL_CNTNRS.WHEN-VALIDATE-RECORD + STRG_LOC_CD.WHEN-VALIDATE-ITEM (SHPMT_TYPE_CD NOT IN 2, 3, 5 with
    --         STRG_LOC_CD 2 or 5 -> 18-308)
    FUNCTION CNTNRS_RECORD_VALIDATION (P_SHPMT_TYPE_CD IN NUMBER,
                                       P_STRG_LOC_CD   IN NUMBER)
       RETURN VARCHAR2;

    -- Source: VSSL_CNTNRS.CNTNR_SEQ.WHEN-VALIDATE-ITEM (new container of an agent user of another agent: CHECK_CNTNR_AGNT
    --         -> 18-980)
    FUNCTION CNTNR_SEQ_VALIDATION (P_PAGE_PK       IN VARCHAR2,
                                   V_USR_TYPE      IN NUMBER,
                                   P_SHPG_AGNT_NBR IN NUMBER)
       RETURN VARCHAR2;

    -- Source: VSSL_CNTNRS.SHPG_AGNT_NBR.WHEN-VALIDATE-ITEM (not for a queried record: CHK_AGNT_IS_ACTV, frame 18-985,
    --         EDI 4 18-378, EDI activity + EDI 3 18-377, containers >= frame total 18-990; CGFK$CHK_VSSL_CNTNRS_VC_SHAG_F)
    FUNCTION CNTNRS_AGNT_NBR_VALIDATION (P_PAGE_PK       IN VARCHAR2,
                                         P_ROW_ID        IN VARCHAR2,
                                         P_SHPG_AGNT_NBR IN NUMBER)
       RETURN VARCHAR2;

    PROCEDURE CNTNRS_AGNT_VALIDATE_ITEM (P_SHPG_AGNT_NBR  IN     NUMBER,
                                         P_AGNT_ARBC_NAME    OUT VARCHAR2);

    -- Source: VSSL_CNTNRS.CNTNR_MRK.WHEN-VALIDATE-ITEM (4 letters, a space, at least 4 digits; CGUV$CHK_SVCNTNR_UK)
    FUNCTION CNTNR_MRK_VALIDATION (P_PAGE_PK   IN VARCHAR2,
                                   P_ROW_ID    IN VARCHAR2,
                                   P_CNTNR_MRK IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: VSSL_CNTNRS.CNTNR_TYPE_CD.WHEN-VALIDATE-ITEM (CGFK$CHK_VSSL_CNTNRS_VC_CT_FK, active type 18-307)
    FUNCTION CNTNR_TYPE_CD_VALIDATION (P_CNTNR_TYPE_CD IN NUMBER)
       RETURN VARCHAR2;

    -- Source: same trigger - type name; ACTL_TARE_WT raised to MIN_TARE_WGT (:GLOBAL.MIN_TARE_WGT).
    PROCEDURE CNTNR_TYPE_WHEN_VALIDATE_ITEM (P_CNTNR_TYPE_CD IN     NUMBER,
                                             P_CNTNR_TYPE       OUT VARCHAR2,
                                             P_ACTL_TARE_WT  IN OUT NUMBER,
                                             P_MIN_TARE_WGT     OUT NUMBER);

    -- Source: VSSL_CNTNRS.ACTL_TARE_WT.WHEN-VALIDATE-ITEM (>= MIN_TARE_WGT of the container type)
    FUNCTION ACTL_TARE_WT_VALIDATION (P_CNTNR_TYPE_CD IN NUMBER,
                                      P_ACTL_TARE_WT  IN NUMBER)
       RETURN VARCHAR2;

    -- Source: same trigger - shipment type 8: GOODS_WT := ACTL_TARE_WT.
    PROCEDURE ACTL_TARE_WT_VALIDATE_ITEM (P_SHPMT_TYPE_CD IN     NUMBER,
                                          P_ACTL_TARE_WT  IN     NUMBER,
                                          P_GOODS_WT      IN OUT NUMBER);

    -- Source: VSSL_CNTNRS.GOODS_WT.WHEN-VALIDATE-ITEM (> 0 (18-309); >= weight of the items unless type 8 (18-311))
    FUNCTION GOODS_WT_VALIDATION (P_PAGE_PK       IN VARCHAR2,
                                  P_CNTNR_SEQ     IN NUMBER,
                                  P_SHPMT_TYPE_CD IN NUMBER,
                                  P_GOODS_WT      IN NUMBER)
       RETURN VARCHAR2;

    -- Source: VSSL_CNTNRS.PRE-INSERT (SEA_SHPMT.CHK_CNTNR_MRK_ENTRY when DUP_CNTNR_MRK_ALLOW = 0, ENABLE_MAFAME,
    --         DEST_PORT_CD, CNTNR_SEQ below 5000 / from 5001, activity 18-5-1)
    PROCEDURE VSSL_CNTNRS_PRE_INSERT (P_PAGE_PK        IN     VARCHAR2,
                                      P_CNTNR_MRK      IN     VARCHAR2,
                                      P_CNTNR_SEQ      IN OUT NUMBER,
                                      P_DEST_PORT_CD   IN OUT VARCHAR2,
                                      P_CURR_PORT_CD   IN     NUMBER,
                                      SSO_APP_USER     IN     VARCHAR2,
                                      P_GLOBAL_V_WS_ID IN     VARCHAR2,
                                      P_CHOSEN_FUN     IN     VARCHAR2 DEFAULT NULL);

    -- Source: VSSL_CNTNRS.POST-INSERT (shipment type 8: an item of the current BL for the empty container;
    --         DISABLE_MAFAME)
    PROCEDURE VSSL_CNTNRS_POST_INSERT (P_PAGE_PK        IN VARCHAR2,
                                       P_CURRENT_BL_SEQ IN NUMBER,
                                       P_CNTNR_SEQ      IN NUMBER,
                                       P_SHPMT_TYPE_CD  IN NUMBER,
                                       P_CNTNR_TYPE     IN VARCHAR2,
                                       P_ACTL_TARE_WT   IN NUMBER,
                                       P_STRG_LOC_CD    IN NUMBER);

    -- Source: VSSL_CNTNRS.PRE-UPDATE (mark changed: CHK_CNTNR_MRK_ENTRY, ENABLE_MAFAME, type 8 item rebuilt for
    --         EMPTY_BL_SEQ, activity 18-5-2; CNTNR_MARK_CHANGE / CHOSEN_FUN branches = phase 2)
    PROCEDURE VSSL_CNTNRS_PRE_UPDATE (P_PAGE_PK        IN VARCHAR2,
                                      P_ROW_ID         IN VARCHAR2,
                                      P_CURRENT_BL_SEQ IN NUMBER,
                                      P_CNTNR_SEQ      IN NUMBER,
                                      P_CNTNR_MRK      IN VARCHAR2,
                                      P_SHPMT_TYPE_CD  IN NUMBER,
                                      P_EMPTY_BL_SEQ   IN NUMBER,
                                      P_CNTNR_TYPE     IN VARCHAR2,
                                      P_ACTL_TARE_WT   IN NUMBER,
                                      P_STRG_LOC_CD    IN NUMBER,
                                      P_CURR_PORT_CD   IN NUMBER,
                                      SSO_APP_USER     IN VARCHAR2,
                                      P_GLOBAL_V_WS_ID IN VARCHAR2,
                                      P_CNTNR_TYPE_CD  IN NUMBER   DEFAULT NULL,
                                      P_GOODS_WT       IN NUMBER   DEFAULT NULL,
                                      P_CHOSEN_FUN     IN VARCHAR2 DEFAULT NULL,
                                      G_PORT_CD        IN VARCHAR2 DEFAULT NULL,
                                      G_SUPP_TITLE_CD  IN VARCHAR2 DEFAULT NULL,
                                      G_LETTER_NBR     IN VARCHAR2 DEFAULT NULL,
                                      G_LETTER_DT      IN VARCHAR2 DEFAULT NULL);

    -- Source: VSSL_CNTNRS.POST-UPDATE (journaling off, DISABLE_MAFAME)
    PROCEDURE VSSL_CNTNRS_POST_UPDATE;

    -- Source: VSSL_CNTNRS.KEY-DELREC + PRE-DELETE (inspections: > 1 refused, 1 deleted after the confirmation; type 8
    --         items deleted; frame EDI 4 -> 18-379; activity 18-5-3; CGRI$CHK_VSSL_CNTNRS)
    -- APEX  : Process "VSSL_CNTNRS PRE-DELETE"; the USR_CONFIRM question is the native Confirm of the DELETE button
    --         (shown when P212003_INSPECTION_COUNT = 1).
    PROCEDURE VSSL_CNTNRS_PRE_DELETE (P_PAGE_PK        IN VARCHAR2,
                                      P_CURRENT_BL_SEQ IN NUMBER,
                                      P_CNTNR_SEQ      IN NUMBER,
                                      P_SHPMT_TYPE_CD  IN NUMBER,
                                      P_SHPG_AGNT_NBR  IN NUMBER,
                                      P_CURR_PORT_CD   IN NUMBER,
                                      SSO_APP_USER     IN VARCHAR2,
                                      P_GLOBAL_V_WS_ID IN VARCHAR2);

    -- =========================================================================
    -- BLOCK VSSL_BL_ITEMS (dialog 212004 - items of the current BL)
    -- =========================================================================
    -- Source: VSSL_BL_ITEMS.POST-QUERY (container, goods type, package type) + ITEM_BL_SEQ / ITEM_BL_NO of the BL.
    PROCEDURE VSSL_BL_ITEMS_POST_QUERY (P_PAGE_PK             IN     VARCHAR2,
                                        P_BL_SEQ              IN     NUMBER,
                                        P_CNTNR_SEQ           IN     NUMBER,
                                        P_GDS_TYPE_CD         IN     NUMBER,
                                        P_PKG_TYPE_CD         IN     NUMBER,
                                        P_ITEM_BL_SEQ            OUT NUMBER,
                                        P_ITEM_BL_NO             OUT VARCHAR2,
                                        P_L_VC_CNTNR_MRK         OUT VARCHAR2,
                                        P_L_VC_CNTNR_TYPE_CD     OUT NUMBER,
                                        P_L_CNTT_CNTNR_TYPE      OUT VARCHAR2,
                                        P_L_VC_SHPG_AGNT_NBR     OUT NUMBER,
                                        P_GDS_TYPE_DESC          OUT VARCHAR2,
                                        P_PKG_TYPE_DESC          OUT VARCHAR2);

    -- Source: VSSL_BL_ITEMS.WHEN-CREATE-RECORD (description of the BL, storage location, copy of the BL's last item,
    --         type 4 storage) - full name VSSL_BL_ITEMS_WHEN_CREATE_RECORD is 32 bytes.
    PROCEDURE VSSL_BL_ITEMS_CREATE_RECORD (P_PAGE_PK          IN     VARCHAR2,
                                           P_CURRENT_BL_SEQ   IN     NUMBER,
                                           P_BL_SEQ              OUT NUMBER,
                                           P_ITEM_BL_SEQ         OUT NUMBER,
                                           P_ITEM_BL_NO          OUT VARCHAR2,
                                           P_ITEM_GDS_DESC       OUT VARCHAR2,
                                           P_GDS_TYPE_CD      IN OUT NUMBER,
                                           P_PKG_TYPE_CD         OUT NUMBER,
                                           P_ITEM_MARK           OUT VARCHAR2,
                                           P_REGSTRD_QTY         OUT NUMBER,
                                           P_ACTL_QTY            OUT NUMBER,
                                           P_REGSTRD_WT          OUT NUMBER,
                                           P_ACTL_WGT            OUT NUMBER,
                                           P_STRG_LOC_CD      IN OUT NUMBER,
                                           P_DANGER_STA_CD    IN OUT NUMBER,
                                           P_STRG_LOC_LOCKED     OUT VARCHAR2);

    -- Source: VSSL_BL_ITEMS.WHEN-NEW-RECORD-INSTANCE (current BL required, CNTNR_SEQ locked without containers, block
    --         rules of the BL stage / status / declaration / variance / EDI; :GLOBAL.ITEM_WT) - full name 38 bytes.
    PROCEDURE BL_ITEMS_NEW_RECORD_INSTANCE (P_PAGE_PK            IN     VARCHAR2,
                                            P_BL_SEQ             IN     NUMBER,
                                            P_ITEM_SEQ           IN     NUMBER,
                                            P_ACTL_WGT           IN     NUMBER,
                                            P_VARIANCE_QTY       IN     NUMBER,
                                            P_VARIANCE_WT        IN     NUMBER,
                                            P_VARIANCE_STA_CD    IN     NUMBER,
                                            V_USR_TYPE           IN     NUMBER,
                                            P_SHPG_AGNT_NBR      IN     NUMBER,
                                            P_INSERT_ALLOWED        OUT VARCHAR2,
                                            P_UPDATE_ALLOWED        OUT VARCHAR2,
                                            P_DELETE_ALLOWED        OUT VARCHAR2,
                                            P_CNTNR_SEQ_LOCKED      OUT VARCHAR2,
                                            P_ITEM_WT               OUT NUMBER);

    -- Source: VSSL_BL_ITEMS.ITEM_SEQ.WHEN-VALIDATE-ITEM (new item: more items than BL_TOT_ITEMS -> 18-900)
    FUNCTION ITEM_SEQ_VALIDATION (P_PAGE_PK IN VARCHAR2,
                                  P_BL_SEQ  IN NUMBER)
       RETURN VARCHAR2;

    -- Source: VSSL_BL_ITEMS.GDS_TYPE_CD.WHEN-VALIDATE-ITEM (active goods type 18-296, mark duplicate 18-891,
    --         CGFK$CHK_VSSL_BL_ITEMS_VBI_SGT) + ITEM_MARK.WHEN-VALIDATE-ITEM (18-891)
    FUNCTION GDS_TYPE_CD_VALIDATION (P_PAGE_PK     IN VARCHAR2,
                                     P_BL_SEQ      IN NUMBER,
                                     P_ITEM_SEQ    IN NUMBER,
                                     P_GDS_TYPE_CD IN NUMBER,
                                     P_ITEM_MARK   IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: same trigger - goods type name; MARK_REQ = 1 outside the transshipment yards: package 2 'وحدة',
    --         quantities 1, ITEM_MARK required, package / quantities locked (P_MARK_REQUIRED = Y).
    PROCEDURE GDS_TYPE_WHEN_VALIDATE_ITEM (P_PAGE_PK       IN     VARCHAR2,
                                           P_BL_SEQ        IN     NUMBER,
                                           P_GDS_TYPE_CD   IN     NUMBER,
                                           P_GDS_TYPE_DESC    OUT VARCHAR2,
                                           P_MARK_REQUIRED    OUT VARCHAR2,
                                           P_PKG_TYPE_CD   IN OUT NUMBER,
                                           P_PKG_TYPE_DESC IN OUT VARCHAR2,
                                           P_ACTL_QTY      IN OUT NUMBER,
                                           P_REGSTRD_QTY   IN OUT NUMBER,
                                           P_CHOSEN_FUN    IN     VARCHAR2 DEFAULT NULL);

    -- Source: VSSL_BL_ITEMS.PKG_TYPE_CD.WHEN-VALIDATE-ITEM (active package type 18-297, CGFK$CHK_VSSL_BL_ITEMS_VBI_PT_)
    FUNCTION PKG_TYPE_CD_VALIDATION (P_PKG_TYPE_CD IN NUMBER)
       RETURN VARCHAR2;

    PROCEDURE PKG_TYPE_WHEN_VALIDATE_ITEM (P_PKG_TYPE_CD   IN     NUMBER,
                                           P_PKG_TYPE_DESC    OUT VARCHAR2);

    -- Source: VSSL_BL_ITEMS.CNTNR_SEQ.WHEN-VALIDATE-ITEM (type 1 rules by the BL shipment type 18-905 ... 18-930,
    --         storage 18-298 / 18-299, container weight 18-935 / 18-940, not found 18-945)
    FUNCTION ITEMS_CNTNR_SEQ_VALIDATION (P_PAGE_PK   IN VARCHAR2,
                                         P_BL_SEQ    IN NUMBER,
                                         P_ITEM_SEQ  IN NUMBER,
                                         P_CNTNR_SEQ IN NUMBER)
       RETURN VARCHAR2;

    -- Source: same trigger - storage location of the container for BL storage 2 / 5 (locked) + CGFK container names.
    PROCEDURE ITEMS_CNTNR_VALIDATE_ITEM (P_PAGE_PK            IN     VARCHAR2,
                                         P_BL_SEQ             IN     NUMBER,
                                         P_CNTNR_SEQ          IN     NUMBER,
                                         P_L_VC_CNTNR_MRK        OUT VARCHAR2,
                                         P_L_VC_CNTNR_TYPE_CD    OUT NUMBER,
                                         P_L_CNTT_CNTNR_TYPE     OUT VARCHAR2,
                                         P_L_VC_SHPG_AGNT_NBR    OUT NUMBER,
                                         P_STRG_LOC_CD        IN OUT NUMBER,
                                         P_STRG_LOC_LOCKED       OUT VARCHAR2);

    -- Source: VSSL_BL_ITEMS.L_VC_CNTNR_MRK.WHEN-VALIDATE-ITEM (container of the manifest with the typed mark; 18-975)
    PROCEDURE CNTNR_MRK_WHEN_VALIDATE_ITEM (P_PAGE_PK            IN     VARCHAR2,
                                            P_L_VC_CNTNR_MRK     IN     VARCHAR2,
                                            P_CNTNR_SEQ          IN OUT NUMBER,
                                            P_L_VC_CNTNR_TYPE_CD    OUT NUMBER,
                                            P_L_CNTT_CNTNR_TYPE     OUT VARCHAR2);

    -- Source: VSSL_BL_ITEMS.REGSTRD_QTY.WHEN-VALIDATE-ITEM (> 0, no decimals) / ACTL_QTY (> 0, no decimals, export:
    --         >= entered quantity 18-301)
    FUNCTION REGSTRD_QTY_VALIDATION (P_REGSTRD_QTY IN NUMBER)
       RETURN VARCHAR2;

    PROCEDURE REGSTRD_QTY_VALIDATE_ITEM (P_REGSTRD_QTY IN     NUMBER,
                                         P_ACTL_QTY       OUT NUMBER,
                                         P_QTY_BALC       OUT NUMBER);

    FUNCTION ACTL_QTY_VALIDATION (P_PAGE_PK  IN VARCHAR2,
                                  P_BL_SEQ   IN NUMBER,
                                  P_ITEM_SEQ IN NUMBER,
                                  P_ACTL_QTY IN NUMBER)
       RETURN VARCHAR2;

    -- Source: VSSL_BL_ITEMS.REGSTRD_WT.WHEN-VALIDATE-ITEM (> 0) / ACTL_WGT (> 0, BL weight 'وزن الأصناف للبوليصة لا يمكن أن
    --         يزيد ...', container weight 18-935, export: >= entered weight 18-302)
    FUNCTION REGSTRD_WT_VALIDATION (P_REGSTRD_WT IN NUMBER)
       RETURN VARCHAR2;

    PROCEDURE REGSTRD_WT_VALIDATE_ITEM (P_REGSTRD_WT IN     NUMBER,
                                        P_ACTL_WGT      OUT NUMBER,
                                        P_WT_BALC       OUT NUMBER);

    FUNCTION ACTL_WGT_VALIDATION (P_PAGE_PK   IN VARCHAR2,
                                  P_BL_SEQ    IN NUMBER,
                                  P_ITEM_SEQ  IN NUMBER,
                                  P_CNTNR_SEQ IN NUMBER,
                                  P_ACTL_WGT  IN NUMBER,
                                  P_ITEM_WT   IN NUMBER)
       RETURN VARCHAR2;

    -- Source: VSSL_BL_ITEMS.STRG_LOC_CD.WHEN-VALIDATE-ITEM -> PU CHK_BL_STRG (type 1: item storage by the BL storage,
    --         18-955 / 18-960 / 18-965 / 18-970 and two texts)
    FUNCTION ITEMS_STRG_LOC_CD_VALIDATION (P_PAGE_PK     IN VARCHAR2,
                                           P_BL_SEQ      IN NUMBER,
                                           P_STRG_LOC_CD IN NUMBER)
       RETURN VARCHAR2;

    -- Source: VSSL_BL_ITEMS.PRE-INSERT (mark duplicate 18-891, CHK_BL_STRG, DEST_PORT_CD, ITEM_SEQ MAX + 1 of the BL,
    --         ENABLE_MAFAME)
    PROCEDURE VSSL_BL_ITEMS_PRE_INSERT (P_PAGE_PK      IN     VARCHAR2,
                                        P_BL_SEQ       IN     NUMBER,
                                        P_GDS_TYPE_CD  IN     NUMBER,
                                        P_ITEM_MARK    IN     VARCHAR2,
                                        P_STRG_LOC_CD  IN     NUMBER,
                                        P_ITEM_SEQ     IN OUT NUMBER,
                                        P_DEST_PORT_CD IN OUT VARCHAR2,
                                        P_CURR_PORT_CD IN     NUMBER);

    -- Source: VSSL_BL_ITEMS.PRE-UPDATE (REGSTRD_QTY / REGSTRD_WT changed: ACTION_CRCT_ITEM_QTY / ACTION_CRCT_ITEM_WT;
    --         mark duplicate 18-891; ENABLE_MAFAME; CHOSEN_FUN branches = phase 2)
    PROCEDURE VSSL_BL_ITEMS_PRE_UPDATE (P_PAGE_PK      IN VARCHAR2,
                                        P_ROW_ID       IN VARCHAR2,
                                        P_BL_SEQ       IN NUMBER,
                                        P_ITEM_SEQ     IN NUMBER,
                                        P_CNTNR_SEQ    IN NUMBER,
                                        P_GDS_TYPE_CD  IN NUMBER,
                                        P_ITEM_MARK    IN VARCHAR2,
                                        P_REGSTRD_QTY  IN NUMBER,
                                        P_REGSTRD_WT   IN NUMBER,
                                        P_CURR_PORT_CD IN NUMBER,
                                        SSO_APP_USER     IN VARCHAR2 DEFAULT NULL,
                                        P_GLOBAL_V_WS_ID IN VARCHAR2 DEFAULT NULL,
                                        P_CHOSEN_FUN     IN VARCHAR2 DEFAULT NULL,
                                        G_PORT_CD        IN VARCHAR2 DEFAULT NULL,
                                        G_SUPP_TITLE_CD  IN VARCHAR2 DEFAULT NULL,
                                        G_LETTER_NBR     IN VARCHAR2 DEFAULT NULL,
                                        G_LETTER_DT      IN VARCHAR2 DEFAULT NULL);

    -- Source: VSSL_BL_ITEMS.POST-UPDATE (DISABLE_MAFAME, journaling off)
    PROCEDURE VSSL_BL_ITEMS_POST_UPDATE;

    -- Source: VSSL_BL_ITEMS.KEY-DELREC (BL_ITEM_ENTRIES -> 18-397) + PRE-DELETE (ENABLE_MAFAME)
    PROCEDURE VSSL_BL_ITEMS_PRE_DELETE (P_PAGE_PK  IN VARCHAR2,
                                        P_BL_SEQ   IN NUMBER,
                                        P_ITEM_SEQ IN NUMBER);

    -- =========================================================================
    -- BLOCK BL_OWNER (dialog 212005)
    -- =========================================================================
    -- Source: BL_OWNER.POST-QUERY (importer, delivery country / foreign port, city) + PRE-UPDATE count of the owner's BLs
    PROCEDURE BL_OWNER_POST_QUERY (P_PAGE_PK          IN     VARCHAR2,
                                   P_OWNER_NBR        IN     NUMBER,
                                   P_IMPR_NBR         IN     NUMBER,
                                   P_FP_CTRY_CD       IN     NUMBER,
                                   P_FP_PORT_CD       IN     VARCHAR2,
                                   P_FP_PORT_TYPE_CD  IN     VARCHAR2,
                                   P_CTRY_CD          IN     NUMBER,
                                   P_CITY_CD          IN     NUMBER,
                                   P_ARBC_IMPR_NAME      OUT VARCHAR2,
                                   P_CRTY_ARBC_NAME      OUT VARCHAR2,
                                   P_FP_PORT_ENG_NAME    OUT VARCHAR2,
                                   P_CITY_ARB_NAME       OUT VARCHAR2,
                                   P_BLS_COUNT           OUT NUMBER);

    -- Source: BL_OWNER.WHEN-NEW-RECORD-INSTANCE (agent user: manifest stage / CHECK_OWNER_BL_STATE; others:
    --         CHECK_OWNER_BL_STATE of the current BL's owner, stage 5 without BLs in correction; EDI) - 33 bytes in full.
    PROCEDURE BL_OWNER_NEW_RECORD_INSTANCE (P_PAGE_PK          IN     VARCHAR2,
                                            P_CURRENT_BL_SEQ   IN     NUMBER,
                                            P_OWNER_NBR        IN     NUMBER,
                                            V_USR_TYPE         IN     NUMBER,
                                            P_INSERT_ALLOWED      OUT VARCHAR2,
                                            P_UPDATE_ALLOWED      OUT VARCHAR2,
                                            P_DELETE_ALLOWED      OUT VARCHAR2);

    -- Source: BL_OWNER.IMPR_NBR.WHEN-VALIDATE-ITEM (CGFK$CHK_BL_OWNER_BO_IMP_FK, warning 'W')
    PROCEDURE OWNER_IMPR_WHEN_VALIDATE_ITEM (P_PAGE_PK        IN     VARCHAR2,
                                             P_IMPR_NBR       IN     NUMBER,
                                             P_ARBC_IMPR_NAME    OUT VARCHAR2);

    -- Source: BL_OWNER.FP_CTRY_CD.WHEN-VALIDATE-ITEM (active country; FTF)
    FUNCTION FP_CTRY_CD_VALIDATION (P_FP_CTRY_CD IN NUMBER)
       RETURN VARCHAR2;

    PROCEDURE FP_CTRY_WHEN_VALIDATE_ITEM (P_FP_CTRY_CD     IN     NUMBER,
                                          P_CRTY_ARBC_NAME    OUT VARCHAR2);

    -- Source: BL_OWNER.FP_PORT_CD.WHEN-VALIDATE-ITEM (country required 18-281; sea port of the country, status 1)
    FUNCTION FP_PORT_CD_VALIDATION (P_FP_CTRY_CD IN NUMBER,
                                    P_FP_PORT_CD IN VARCHAR2)
       RETURN VARCHAR2;

    PROCEDURE FP_PORT_WHEN_VALIDATE_ITEM (P_FP_CTRY_CD       IN     NUMBER,
                                          P_FP_PORT_CD       IN     VARCHAR2,
                                          P_FP_PORT_ENG_NAME    OUT VARCHAR2);

    -- Source: BL_OWNER.CITY_CD.WHEN-VALIDATE-ITEM (country required 18-281; active city of the country)
    FUNCTION CITY_CD_VALIDATION (P_FP_CTRY_CD IN NUMBER,
                                 P_CITY_CD    IN NUMBER)
       RETURN VARCHAR2;

    PROCEDURE CITY_CD_WHEN_VALIDATE_ITEM (P_FP_CTRY_CD    IN     NUMBER,
                                          P_CITY_CD       IN     NUMBER,
                                          P_CITY_ARB_NAME    OUT VARCHAR2);

    -- Source: BL_OWNER.PRE-INSERT (ENABLE_MAFAME, DEST_PORT_CD, OWNER_NBR below 800 / from 801, FP_PORT_TYPE_CD,
    --         CTRY_CD, OWNER_STD_NAME, OWNER_ENG_NAME, activity 18-23-1)
    PROCEDURE BL_OWNER_PRE_INSERT (P_PAGE_PK          IN     VARCHAR2,
                                   P_FP_CTRY_CD       IN     NUMBER,
                                   P_FP_PORT_CD       IN     VARCHAR2,
                                   P_CITY_CD          IN     NUMBER,
                                   P_OWNER_NAME       IN     VARCHAR2,
                                   P_OWNER_NBR        IN OUT NUMBER,
                                   P_DEST_PORT_CD     IN OUT VARCHAR2,
                                   P_FP_PORT_TYPE_CD     OUT VARCHAR2,
                                   P_CTRY_CD             OUT NUMBER,
                                   P_OWNER_STD_NAME      OUT VARCHAR2,
                                   P_OWNER_ENG_NAME   IN OUT VARCHAR2,
                                   P_CURR_PORT_CD     IN     NUMBER,
                                   SSO_APP_USER       IN     VARCHAR2,
                                   P_GLOBAL_V_WS_ID   IN     VARCHAR2);

    -- Source: BL_OWNER.PRE-UPDATE (activity 18-23-2, ENABLE_MAFAME, FP_PORT_TYPE_CD / CTRY_CD / OWNER_ENG_NAME;
    --         confirmation 18-283 = native Confirm of SAVE when the owner has BLs) + OWNER_NAME.WHEN-VALIDATE-ITEM
    PROCEDURE BL_OWNER_PRE_UPDATE (P_PAGE_PK          IN     VARCHAR2,
                                   P_OWNER_NBR        IN     NUMBER,
                                   P_FP_CTRY_CD       IN     NUMBER,
                                   P_FP_PORT_CD       IN     VARCHAR2,
                                   P_CITY_CD          IN     NUMBER,
                                   P_OWNER_NAME       IN     VARCHAR2,
                                   P_FP_PORT_TYPE_CD     OUT VARCHAR2,
                                   P_CTRY_CD             OUT NUMBER,
                                   P_OWNER_STD_NAME      OUT VARCHAR2,
                                   P_OWNER_ENG_NAME   IN OUT VARCHAR2,
                                   P_CURR_PORT_CD     IN     NUMBER,
                                   SSO_APP_USER       IN     VARCHAR2,
                                   P_GLOBAL_V_WS_ID   IN     VARCHAR2);

    -- Source: BL_OWNER.PRE-DELETE (activity 18-23-3, ENABLE_MAFAME)
    PROCEDURE BL_OWNER_PRE_DELETE (P_PAGE_PK        IN VARCHAR2,
                                   P_OWNER_NBR      IN NUMBER,
                                   P_CURR_PORT_CD   IN NUMBER,
                                   SSO_APP_USER     IN VARCHAR2,
                                   P_GLOBAL_V_WS_ID IN VARCHAR2);

    -- =========================================================================
    -- FUNCTIONS  (PU ADJ_FUNS / EXEC_FUNS, TMPLT EXECUTE_FUNCTION)   - version 002
    -- =========================================================================
    -- The functions drawer of page 2120 (f345 list Page Functions, user decision 2026-11-30). A function works on
    -- the rows selected in the grids (P2120_BL_SEQ, P2120_CNTNR_SEQ, P2120_ITEM_BL_SEQ / P2120_ITEM_SEQ,
    -- P2120_OWNER_NBR); P_CURRENT_BLOCK = the grid clicked last (Forms: the block of the cursor / topmost tab).

    -- Source: PU ADJ_FUNS (manifest part) - the codes of the drawer (P2120_ADJ_FUNS); the record part is checked
    --         by CHECK_FUNCTION when a function is chosen (the drawer is built with the page).
    -- APEX  : Process "ADJ_FUNS" (Before Header, page 2120).
    FUNCTION ADJ_FUNS (P_PAGE_PK      IN VARCHAR2,
                       P_FRAME_CNTNRS IN NUMBER,
                       P_MOSAFANEH    IN NUMBER)
       RETURN VARCHAR2;

    -- Source: PU ADJ_FUNS (record part) + the checks of PU EXEC_FUNS before the function does anything (WAKEEL
    --         CR_7481 governance, CHECK_DCLTN, EDI states 18-381 ... 18-393, agent 18-249 / 18-254, train 18-267 ...).
    -- APEX  : DA "<CODE> EXECUTE-FUNCTION" (FOS); P_CONFIRM_TEXT = the Forms CONFIRM question of the function.
    PROCEDURE CHECK_FUNCTION (FUNCTION_CODE       IN     VARCHAR2,
                              P_PAGE_PK           IN     VARCHAR2,
                              P_BL_SEQ            IN     NUMBER,
                              P_CNTNR_SEQ         IN     NUMBER,
                              P_ITEM_BL_SEQ       IN     NUMBER,
                              P_ITEM_SEQ          IN     NUMBER,
                              P_OWNER_NBR         IN     NUMBER,
                              P_CURRENT_BLOCK     IN     VARCHAR2,
                              P_MODULE_ID         IN     NUMBER,
                              V_USR_TYPE          IN     NUMBER,
                              APP_P_SHPG_AGNT_NBR IN     NUMBER,
                              P_PORT_TYPE         IN     NUMBER,
                              P_MOSAFANEH         IN     NUMBER,
                              P_CURR_PORT_CD      IN     NUMBER,
                              SSO_APP_USER        IN     VARCHAR2,
                              P_GLOBAL_V_WS_ID    IN     VARCHAR2,
                              P_CONFIRM_TEXT         OUT VARCHAR2);

    -- Source: TMPLT EXECUTE_FUNCTION + PU EXEC_FUNS: what the function opens - P_CALL_TARGET SUBMIT (a data function:
    --         EXEC_FUNS on submit), REDIRECT (a list dialog 9003 / 9006 - 9008, a module page, the record dialog in
    --         the function's mode), _blank (an ARD report), SUPPORT (dialog 9001 SUPPORT_ENTRY first, then
    --         CHOSEN_DIALOG), NONE (nothing to do).
    -- APEX  : DA "FUNCTION CONFIRMED" (FOS) + one line of JavaScript that opens P2120_CALL_URL.
    PROCEDURE CALL_FUNCTION (FUNCTION_CODE       IN     VARCHAR2,
                             P_PAGE_PK           IN     VARCHAR2,
                             P_BL_SEQ            IN     NUMBER,
                             P_CNTNR_SEQ         IN     NUMBER,
                             P_ITEM_BL_SEQ       IN     NUMBER,
                             P_ITEM_SEQ          IN     NUMBER,
                             P_OWNER_NBR         IN     NUMBER,
                             P_CURRENT_BLOCK     IN     VARCHAR2,
                             P_MODULE_ID         IN     NUMBER,
                             V_USR_TYPE          IN     NUMBER,
                             APP_P_SHPG_AGNT_NBR IN     NUMBER,
                             P_PORT_TYPE         IN     NUMBER,
                             P_MOSAFANEH         IN     NUMBER,
                             P_CURR_PORT_CD      IN     NUMBER,
                             SSO_APP_USER        IN     VARCHAR2,
                             P_GLOBAL_V_WS_ID    IN     VARCHAR2,
                             APP_ID              IN     NUMBER,
                             P_CALL_URL             OUT VARCHAR2,
                             P_CALL_TARGET          OUT VARCHAR2,
                             P_FUNCTION_PENDING     OUT VARCHAR2);

    -- Source: PU EXEC_FUNS, the data functions (CD25_OPEN_MSTR_FRM, APPROVE_BL_CRCT, CD35_ACPT_SPCL_BL, BL_BACK2AGNT,
    --         BL_REVIW_DATA, SUBMIT_BL, DEL_ALL_ITEMS, CRRCT_BL, UPDT_ALL_ITEMS_DESC, CANCL_BL_INSTS,
    --         MODIFY_WITH_DCLTN_ATCHD, UPD_CNTNR_STATUS, DEL_INDORSEMENT, CANCEL_OLD_CNTN, CANCEL_BL, CD_04451) +
    --         ACCEPT_BL, SUBMIT_BL, BL_DEL_ALL_ITEMS, CALL_CANCEL_BL, CLEAR_CNTNR_WITH_CASE, CANCEL_CNTNR_XRAY.
    -- APEX  : Process "EXECUTE-FUNCTION" (After Submit, request EXECUTE_FUNCTION); P_MESSAGE = success message.
    PROCEDURE EXEC_FUNS (FUNCTION_CODE       IN     VARCHAR2,
                         P_PAGE_PK           IN     VARCHAR2,
                         P_BL_SEQ            IN     NUMBER,
                         P_CNTNR_SEQ         IN     NUMBER,
                         P_ITEM_BL_SEQ       IN     NUMBER,
                         P_ITEM_SEQ          IN     NUMBER,
                         P_OWNER_NBR         IN     NUMBER,
                         P_CURRENT_BLOCK     IN     VARCHAR2,
                         P_MODULE_ID         IN     NUMBER,
                         V_USR_TYPE          IN     NUMBER,
                         APP_P_SHPG_AGNT_NBR IN     NUMBER,
                         P_PORT_TYPE         IN     NUMBER,
                         P_MOSAFANEH         IN     NUMBER,
                         P_CURR_PORT_CD      IN     NUMBER,
                         SSO_APP_USER        IN     VARCHAR2,
                         P_GLOBAL_V_WS_ID    IN     VARCHAR2,
                         P_MESSAGE              OUT VARCHAR2);

    -- Source: PU EXEC_FUNS of the support functions after CALL_FORM('SUPPORT_ENTRY'): :GLOBAL.LETTER_NBR set ->
    --         :<BLOCK>.CHOSEN_FUN := F_CODE + GO_ITEM (CRCT_BL_PNLTY_STAT / CRCT_SHPMT_TYPE also update and COMMIT).
    -- APEX  : DA "SUPPORT_ENTRY DIALOG CLOSED" (FOS) -> the record dialog with only the field of the function open.
    PROCEDURE CHOSEN_DIALOG (FUNCTION_CODE       IN     VARCHAR2,
                             P_PAGE_PK           IN     VARCHAR2,
                             P_BL_SEQ            IN     NUMBER,
                             P_CNTNR_SEQ         IN     NUMBER,
                             P_ITEM_BL_SEQ       IN     NUMBER,
                             P_ITEM_SEQ          IN     NUMBER,
                             P_CURRENT_BLOCK     IN     VARCHAR2,
                             P_CURR_PORT_CD      IN     NUMBER,
                             G_LETTER_NBR        IN     VARCHAR2,
                             APP_ID              IN     NUMBER,
                             P_CALL_URL             OUT VARCHAR2);

    -- Source: WHEN-NEW-RECORD-INSTANCE of VSSL_BLS / VSSL_CNTNRS / VSSL_BL_ITEMS, the CHOSEN_FUN part
    --         (CHANGE_BLOCK_ITEMS_PROPS + SET_ITEM_PROPERTY UPDATE_ALLOWED of the field, :GLOBAL.BL_UNLD_DT,
    --         :GLOBAL.CRRCT_CNTNR) - the items the function opens (P_FUNCTION_ITEMS, '*' = every item) and whether
    --         the other items stay closed (P_FUNCTION_ONLY).
    -- APEX  : Process "FUNCTION MODE" (Before Header, dialogs 212002 - 212004, after WHEN-NEW-RECORD-INSTANCE).
    PROCEDURE FUNCTION_MODE (P_BLOCK          IN     VARCHAR2,
                             P_CHOSEN_FUN     IN     VARCHAR2,
                             P_INSERT_ALLOWED IN OUT VARCHAR2,
                             P_UPDATE_ALLOWED IN OUT VARCHAR2,
                             P_DELETE_ALLOWED IN OUT VARCHAR2,
                             P_FUNCTION_ITEMS    OUT VARCHAR2,
                             P_FUNCTION_ONLY     OUT VARCHAR2);

    -- Source: EXEC_FUN_CD_04453 (tab البوالص), PU TRNFR_BL_TO_ANTHR_MFST, RE_EXPORT_BILL (CALL_VSSL_MNFST_LOV = the
    --         Popup LOV P212002_TARGET_MFST; RE_EXPORT_PAYMENT without a manifest = "للتسديد فقط").
    -- APEX  : Process "BLS FUNCTION" (After Submit, dialog 212002, request = the function code).
    PROCEDURE BLS_FUNCTION (FUNCTION_CODE         IN     VARCHAR2,
                            P_PAGE_PK             IN     VARCHAR2,
                            P_BL_SEQ              IN     NUMBER,
                            P_XRAY_PLC_TRANSFER   IN     NUMBER,
                            P_DSP_INSPCT_REASONS  IN     NUMBER,
                            P_BILL_INSPCT_REASONS IN     VARCHAR2,
                            P_TARGET_MFST         IN     VARCHAR2,
                            P_MOSAFANEH           IN     NUMBER,
                            V_USR_TYPE            IN     NUMBER,
                            APP_P_SHPG_AGNT_NBR   IN     NUMBER,
                            P_PORT_TYPE           IN     NUMBER,
                            P_CURR_PORT_CD        IN     NUMBER,
                            SSO_APP_USER          IN     VARCHAR2,
                            P_GLOBAL_V_WS_ID      IN     VARCHAR2,
                            P_MESSAGE                OUT VARCHAR2);

    -- Source: EXEC_FUN_CD_04453 (tab الحاويات): X-ray transfer of the container.
    -- APEX  : Process "CNTNRS FUNCTION" (After Submit, dialog 212003, request CD_04453).
    PROCEDURE CNTNRS_FUNCTION (FUNCTION_CODE       IN     VARCHAR2,
                               P_PAGE_PK           IN     VARCHAR2,
                               P_CNTNR_SEQ         IN     NUMBER,
                               P_CURRENT_BL_SEQ    IN     NUMBER,
                               P_INSPCT_REASONS_CD IN     NUMBER,
                               P_INSPCT_REASONS    IN     VARCHAR2,
                               P_MOSAFANEH         IN     NUMBER,
                               P_CURR_PORT_CD      IN     NUMBER,
                               SSO_APP_USER        IN     VARCHAR2,
                               P_GLOBAL_V_WS_ID    IN     VARCHAR2,
                               P_MESSAGE              OUT VARCHAR2);

    -- Source: PU BL_PARTATIONS (BL_DECOMP): DECOMP_START empties the collection COLLECTION_BL_DECOMP
    --         (:GLOBAL.SELECTED_ITEMS of every round), DECOMP_NEXT keeps the items chosen for the new BL
    --         P_DECOMP_STEP (CALL_MULTI_BL_ITEMS_LOV) and splits the BL after the last one (P_DONE = Y).
    -- APEX  : Processes "DECOMP START" (Before Header) / "DECOMP NEXT" (After Submit, request DECOMP_NEXT), dialog 212002.
    PROCEDURE DECOMP_START (P_DECOMP_STEP OUT NUMBER);

    PROCEDURE DECOMP_NEXT (P_PAGE_PK          IN     VARCHAR2,
                           P_BL_SEQ           IN     NUMBER,
                           P_DECOMP_BLS       IN     NUMBER,
                           P_APP_NBR          IN     NUMBER,
                           P_DECOMP_ITEMS     IN     VARCHAR2,
                           P_DECOMP_STEP      IN OUT NUMBER,
                           P_CURR_PORT_CD     IN     NUMBER,
                           SSO_APP_USER       IN     VARCHAR2,
                           P_GLOBAL_V_WS_ID   IN     VARCHAR2,
                           P_DONE                OUT VARCHAR2,
                           P_MESSAGE             OUT VARCHAR2);

    -- Source: EXEC_FUNS CD50_INSRT_CNTNRS_GRP (CALL_MULTI_CNTNR_LOV, INSERT_GROUP_CHECK(1), ADD_CNTNS_GRP_ITEMS) /
    --         CD55_INSRT_CHASIH_GRP (CHECK_ITEMS_SHACIH, INSERT_GROUP_CHECK(2), INSERT_CHASIH_GROUP).
    -- APEX  : Process "BL_ITEMS GROUP INSERT" (After Submit, dialog 212004, request CD50_INSRT_CNTNRS_GRP / CD55_...).
    PROCEDURE BL_ITEMS_GROUP_INSERT (FUNCTION_CODE     IN     VARCHAR2,
                                     P_PAGE_PK         IN     VARCHAR2,
                                     P_CURRENT_BL_SEQ  IN     NUMBER,
                                     P_GDS_TYPE_CD     IN     NUMBER,
                                     P_PKG_TYPE_CD     IN     NUMBER,
                                     P_ITEM_GDS_DESC   IN     VARCHAR2,
                                     P_ITEM_MARK       IN     VARCHAR2,
                                     P_REGSTRD_QTY     IN     NUMBER,
                                     P_ACTL_QTY        IN     NUMBER,
                                     P_REGSTRD_WT      IN     NUMBER,
                                     P_ACTL_WGT        IN     NUMBER,
                                     P_STRG_LOC_CD     IN     NUMBER,
                                     P_DANGER_STA_CD   IN     NUMBER,
                                     P_ITEM_STA_CD     IN     NUMBER,
                                     P_CNTNR_SEQ       IN     NUMBER,
                                     P_SELECTED_CNTNRS IN     VARCHAR2,
                                     P_SH_COUNT        IN     NUMBER,
                                     P_CURR_PORT_CD    IN     NUMBER,
                                     P_MESSAGE            OUT VARCHAR2);

    -- =========================================================================
    -- UI LOGIC (comments only, see the body)
    -- =========================================================================
END SPSS2120;
/
SHOW ERRORS

CREATE OR REPLACE PUBLIC SYNONYM SPSS2120 FOR LIB_APX_USR.SPSS2120;
GRANT EXECUTE ON LIB_APX_USR.SPSS2120 TO LIB_USR;
GRANT EXECUTE ON LIB_APX_USR.SPSS2120 TO SECURITY_DEFAULT;
GRANT EXECUTE ON LIB_APX_USR.SPSS2120 TO SECURITY_PROD;
GRANT EXECUTE ON LIB_APX_USR.SPSS2120 TO CUSTOMS;
