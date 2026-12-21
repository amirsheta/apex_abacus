-- =============================================================================
-- Package     : SPSS2110             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS2110.fmb (Oracle Forms 12c, Designer module SPSS2110, version 6 of 19-06-2025 CRQ38218) -
--               vessel manifest: header VSSL_MFSTS with the details MFST_FRAMES (agent frames), VSSL_PSNGR_STATS
--               (passengers), MFST_ROUTES (voyage route) and MFST_PCS (unloading contractors)
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS, built from f345)
--               main page 2110 (SPSS2110: Form region VSSL_MFSTS + 4 editable grids), search page 211001
-- Author      : Claude Code
-- Created     : 2026-11-29
-- Version     : 002 (phases 1 and 2, user decision 2026-11-29 - inventory 15 #2)
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> f345 HELPERS -> FORM LEVEL -> BLOCK VSSL_MFSTS (query, record, items, DML)
--               -> BLOCKS MFST_FRAMES, VSSL_PSNGR_STATS, MFST_ROUTES, MFST_PCS (items, row save)
--               -> FUNCTIONS (ADJ_FUNS, EXEC_FUNS) (docs/f345_reference_standard.md §10).
--               No UI state, no session-state reads: every value comes in as a parameter.
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P2110_<ITEM> -> P_<ITEM>; grid columns keep their names;
--               application items keep their names (SSO_APP_USER, P_CURR_PORT_CD, G_LETTER_NBR); an application
--               item whose name equals a page-item parameter is APP_<NAME> (APP_P_MFST_TYPE => :P_MFST_TYPE while
--               P_MFST_TYPE => :P2110_MFST_TYPE). Inside SQL a parameter is qualified with its member name.
-- Dates       : MFST_DT, ARRVL_DT, UNLD_DT, DPTR_DT are Hijri dates in DATE columns (CGSO$HDATE_ARB). Entry points
--               take them as text in FORMS_APX.HIJRI_DATE_FORMAT and convert with FORMS_APX.HIJRI_TEXT_TO_DATE.
--               AGNT_MFST_DT is Gregorian (DD-MM-YYYY, the date picker of SPSS1900).
-- Messages    : STR.DISPARBMSG(s, n) = FORMS_APX.ARABIC_MESSAGE / DISPLAY_ARABIC_ERROR / _INFO (CIC_AMSG);
--               the Arabic literals of the Forms code are kept verbatim.
-- Phase 2     : version 002 (2026-11-30): EXEC_FUNS ACCPT_EXCESS_BLS, APPROVE_EXCESS_BLS (penalties of the form package
--               SEA_SHPMT_SCREEN as private helpers), ACCPT_TRNSFR_BLS; CALL_FUNCTION for the display lists (LOV forms
--               LOV_VSSL_CNTNRS, LOV_VSSL_BLS, LOV_SEA_MFST_LOG, LOV_SEA_LOAD_PERMITS = dialog pages 9002 - 9005), the
--               module calls (CD20_OPEN_DTLS_FRM, CD35_OPEN_PRMTS_FRM, DSP_MFST_STAT, DSP_BLS_DTLS: page of the module
--               SC_SYSTEM_OBJECTS.FUN_MODULE) and the reports (PRINT_*: ARD packages SPSS8680_ARD, SPSS8116_ARD,
--               SPSS8115_ARD). RESUB_EDI_MFST stays off (its Forms code is commented out).
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no qualified expressions (18c); no COMMIT / ROLLBACK
--               (the page commits; the COMMITs of EXEC_FUNS / CHNG_MFST_STG are the page's commit).
-- Owner       : LIB_APX_USR; public synonym SPSS2110 + EXECUTE grants at the end of this file.
-- Status      : NOT COMPILED. Needs SELECT on SD_PORTS, SHPG_AGNTS, SHIPS, COUNTRIES, FORIEGN_PORTS,
--               PORT_CONTRACTORS, PORT_CNTRCTR_DSCHRG_AREAS, SC_PORT_SETTING, ACTIVITY_TRANSACTIONS, VSSL_CNTNRS,
--               LOAD_PERMITS, TRANSHP_ITEMS, BL_STRG_FEES, SUSP_SHIPS, SEA_DLVY_ORDERS, SEA_DLVY_ITEMS, DCLTN_DLVY_STRGS,
--               DCLTN_STRGS, COLL_ORDERS; SELECT / INSERT / UPDATE / DELETE on VSSL_MFSTS, MFST_FRAMES,
--               VSSL_PSNGR_STATS, MFST_ROUTES, MFST_PCS, VSSL_BLS, BL_OWNERS; UPDATE on LOAD_PERMITS, DECLARATIONS,
--               STATS_DCLTNS; EXECUTE on ACTIVITY_DB, HIJDATE_DB, DB_JOURNAL, SEA_SHPMT, GNRL, SADAD4PORT.
--               Version 002 adds: SELECT on VSSL_BL_ITEMS, SC_SYSTEM_OBJECTS, PENALTIES, PENALTY_DTLS; INSERT on
--               PENALTIES, PENALTY_DTLS; EXECUTE on REVENUE; the APEX views APEX_APPLICATION_PAGES / _PAGE_ITEMS.
--               TODO: MISSING SOURCE SEA_SHPMT (also CHK_CNTNR_CONTENTS, ACCEPT_SPECIAL_BL), GNRL, SADAD4PORT,
--               REVENUE.GET_FISCAL_YEAR_START (signatures taken from the Forms calls, inventory 15 #4).
-- History     : 2026-11-29 Claude Code 001 Initial migration (step 02, phase 1)
--               2026-11-30 Claude Code 002 Phase 2: ADJ_FUNS phase-2 codes (+ P_CURR_PORT_CD), EXEC_FUNS
--                          ACCPT_EXCESS_BLS / APPROVE_EXCESS_BLS / ACCPT_TRNSFR_BLS (+ P_FRAME_AGNT_NBR), CALL_FUNCTION,
--                          MFST_NBR_WHEN_VALIDATE_ITEM 'M' (several manifests -> search page). Rollback: v001 in
--                          rollback/SPSS2110/v001/.
--                          Same day (not installed): P_SHP_TANKER_OWNER_ARBC_NAME / _ENG_NAME -> P_TANKER_OWNER_*
--                          (page items P2110_TANKER_OWNER_*: the P2110_SHP_ names were 32 bytes, ORA-20001 Unable to bind).
--               2026-11-30 Claude Code 003 CALL_FUNCTION open_module: CD20_OPEN_DTLS_FRM (module SPSS2120) also sets
--                          the application items P_MFST_PORT_CD / P_MFST_NBR / P_MFST_DT / P_MFST_STAT (APEX_UTIL.
--                          SET_SESSION_STATE): the f345 entry reset clears the page items of the URL and page 2120 reads
--                          its caller parameters from those items (SPSS2120 PARAMETERS ENTRY); a manifest at stage <= 1
--                          gets 18-810 here (SPSS2120 WHEN-NEW-FORM-INSTANCE + EXIT_FORM). Rollback: v002 in
--                          rollback/SPSS2110/v002/.
--               2026-12-03 Claude Code 004 Review (LOV form -> Popup LOV, user decision 2026-12-02): MFST_NBR is a
--                          Popup LOV (LOV_MANIFEST_NUMBERS) with the Additional Output MFST_DT; PRE_QUERY takes
--                          P_MFST_DT; MFST_NBR_WHEN_VALIDATE_ITEM removed (P2110_MFST_EXISTS, search-dialog JS gone).
--                          Same review, user report: MFST_TYPE has the Forms Initial Value 1 (parameter
--                          P_MFST_TYPE too): c_default_mfst_type when P_MFST_TYPE is empty; CTRY_CD_ / FRGN_PORT_ /
--                          CNTRCTR_WHEN_VALIDATE_ITEM removed (the names are Additional Outputs of the grid Popup LOVs).
--                          Rollback: rollback/SPSS2110/v003/.
--               2026-12-06 Claude Code 005 Fix: compile error PLS-00201 FRGN_PORT_WHEN_VALIDATE_ITEM must be declared
--                          (004 removed it, ROUTES_FRGN_PORT_VALIDATION still called it): the active sea port check
--                          is now inline in ROUTES_FRGN_PORT_VALIDATION. Rollback: rollback/SPSS2110/v004/.
--               2026-12-10 Claude Code 006 Review (rule 3m): MFST_G_DT by FORMS_APX.GREGORIAN_DATE_FORMAT (no
--                          literal mask), dates in messages by FORMS_APX.HIJRI_TEXT; ITEM_IS_READ_ONLY no longer opens MFST_DT
--                          (CGSO$HDATE_ARB_DO, Enabled = false in Forms: always locked on the page).
--                          Rollback: rollback/SPSS2110/v005/.
--               2026-12-20 Claude Code 008 Speed (user report: the functions drawer is slow): ADJ_FUNS reads the BLs
--                          of the manifest in one query (was COUNT + three EXISTS on VSSL_BLS); same result.
--                          Rollback: rollback/SPSS2110/v007/.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS2110 AS
   -- 007 2026-12-15 Claude Code: links to other form pages send request CALLER_PARAMETERS (SCREEN ENTRY RESET
   --     keeps the caller parameters of the URL; scripts/screen_entry_reset.py)
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '008';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '008';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '008';

   FUNCTION PKG_VERSION
      RETURN VARCHAR2;

   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS2110';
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
    -- APEX  : Process "P0_PAGE_PK CHECK" (Before Header). P0_PAGE_PK = ROWID of the VSSL_MFSTS row (URL-safe from
    --         page 211001); a key of another manifest type is cleared (block WHERE MFST_TYPE = :PARAMETER.P_MFST_TYPE).
    PROCEDURE P0_PAGE_PK_CHECK (P_PAGE_PK       IN OUT VARCHAR2,
                                APP_P_MFST_TYPE IN     NUMBER);

    -- =========================================================================
    -- FORM LEVEL
    -- =========================================================================
    -- Source: FORM.WHEN-NEW-FORM-INSTANCE (settings ALLOW_PSNGRS, MFST_DT_CHK_DAYS, EDI_START_DATE, CNTNR_TIME;
    --         agent user without agent number -> 18-70) + PU CALL_SHIPS_LOV (ship type of the manifest type).
    -- APEX  : Process "WHEN-NEW-FORM-INSTANCE" (Before Header); the OUT values are hidden page items.
    PROCEDURE WHEN_NEW_FORM_INSTANCE (APP_P_MFST_TYPE      IN     NUMBER,
                                      P_TRNFRD_MFST        IN     VARCHAR2,
                                      V_USR_TYPE           IN     NUMBER,
                                      APP_P_SHPG_AGNT_NBR  IN     NUMBER,
                                      P_ALLOW_PSNGRS          OUT VARCHAR2,
                                      P_MFST_DT_CHK_DAYS      OUT NUMBER,
                                      P_EDI_START_DATE        OUT VARCHAR2,
                                      P_CNTNR_TIME            OUT VARCHAR2,
                                      P_SHIP_TYPE             OUT NUMBER);

    -- =========================================================================
    -- BLOCK VSSL_MFSTS (master)
    -- =========================================================================
    -- Source: VSSL_MFSTS.PRE-QUERY / block WHERE clause + MFST_NBR.KEY-NEXT-ITEM / KEY-LISTVAL (CALL_MFSTS_LOV:
    --         :GLOBAL.MFST_NBR / MFST_DT of the chosen manifest).
    -- APEX  : Process "EXECUTE-QUERY" (After Submit, request EXECUTE_QUERY, submitted when the Popup LOV of MFST_NBR
    --         sets its Additional Output MFST_DT): returns the ROWID for P0_PAGE_PK. P_MFST_DT (version 004) = the date of
    --         the chosen row; without it only a number that exists once is queried (KEY-NEXT-ITEM COUNT = 1).
    FUNCTION PRE_QUERY (P_PORT_CD   IN NUMBER,
                        P_MFST_TYPE IN NUMBER,
                        P_MFST_NBR  IN NUMBER,
                        P_MFST_DT   IN VARCHAR2 DEFAULT NULL)
       RETURN VARCHAR2;

    -- Source: VSSL_MFSTS.POST-QUERY (CGFK$QRY_* look-ups, TRANSMISSION_LOC, EDI_STA_CD) + MFST_DT.POST-CHANGE
    -- APEX  : Process "POST-QUERY" (Before Header, after Initialize form).
    PROCEDURE POST_QUERY (P_PORT_CD                    IN     NUMBER,
                          P_MFST_TYPE                  IN     NUMBER,
                          P_MFST_NBR                   IN     NUMBER,
                          P_MFST_DT                    IN     VARCHAR2,
                          P_SHIP_CD                    IN     NUMBER,
                          P_SHPG_AGNT_NBR              IN     NUMBER,
                          P_TRNFR_SRCE_PORT_CD         IN     NUMBER,
                          P_PORT_NAME                     OUT VARCHAR2,
                          P_MFST_G_DT                     OUT VARCHAR2,
                          P_AGNT_ARBC_NAME                OUT VARCHAR2,
                          P_VSSL_ARBC_NAME2               OUT VARCHAR2,
                          P_SHP_VSSL_ENG_NAME             OUT VARCHAR2,
                          P_SHP_NTLY_CTRY_CD              OUT NUMBER,
                          P_CRTY_ARBC_NAME                OUT VARCHAR2,
                          P_TANKER_OWNER_ARBC_NAME    OUT VARCHAR2,
                          P_TANKER_OWNER_ENG_NAME     OUT VARCHAR2,
                          P_TRNFR_PORT_NAME               OUT VARCHAR2,
                          P_TRANSMISSION_LOC              OUT VARCHAR2,
                          P_EDI_STA_CD                    OUT NUMBER);

    -- Source: VSSL_MFSTS.WHEN-CREATE-RECORD / WHEN-NEW-RECORD-INSTANCE -> PU SET_DFLTS (+ MFST_STG_CD 2 for 2, 3, 5)
    -- APEX  : Process "WHEN-CREATE-RECORD" (Before Header, new record only).
    PROCEDURE WHEN_CREATE_RECORD (P_CURR_PORT_CD      IN     NUMBER,
                                  APP_P_MFST_TYPE     IN     NUMBER,
                                  APP_P_SHPG_AGNT_NBR IN     NUMBER,
                                  P_PORT_CD              OUT NUMBER,
                                  P_PORT_NAME            OUT VARCHAR2,
                                  P_MFST_TYPE            OUT NUMBER,
                                  P_SHPG_AGNT_NBR        OUT NUMBER,
                                  P_AGNT_ARBC_NAME       OUT VARCHAR2,
                                  P_MFST_DT              OUT VARCHAR2,
                                  P_MFST_G_DT            OUT VARCHAR2,
                                  P_MFST_YEAR            OUT NUMBER,
                                  P_MFST_STG_CD          OUT NUMBER);

    -- Source: VSSL_MFSTS.WHEN-NEW-RECORD-INSTANCE (MAKE_BLOCK_QUERY_ONLY rules) + PU CHK_USER_ALWD_OPRTNS
    -- Returns Y when the stored header may not be changed (Update Allowed = false), else N.
    -- APEX  : Process "WHEN-NEW-RECORD-INSTANCE" (Before Header) -> P2110_HEADER_LOCKED.
    FUNCTION HEADER_IS_LOCKED (P_PORT_CD           IN NUMBER,
                               P_MFST_TYPE         IN NUMBER,
                               P_MFST_NBR          IN NUMBER,
                               P_MFST_DT           IN VARCHAR2,
                               P_MFST_STG_CD       IN NUMBER,
                               P_EDI_STA_CD        IN NUMBER,
                               P_SHPG_AGNT_NBR     IN NUMBER,
                               P_DPTR_DT           IN VARCHAR2,
                               P_CHANGE_ACTIVITY   IN VARCHAR2,
                               P_CURR_PORT_CD      IN NUMBER,
                               V_USR_TYPE          IN NUMBER,
                               APP_P_SHPG_AGNT_NBR IN NUMBER)
       RETURN VARCHAR2;

    -- Source: WHEN-NEW-RECORD-INSTANCE of MFST_FRAMES / VSSL_PSNGR_STATS / MFST_ROUTES / MFST_PCS and the
    --         MAKE_BLOCK_QUERY_ONLY calls of VSSL_MFSTS.WHEN-NEW-RECORD-INSTANCE for the details.
    -- P_BLOCK = MFST_FRAMES | VSSL_PSNGR_STATS | MFST_ROUTES | MFST_PCS. Returns Y = no row may be added / deleted.
    -- APEX  : Process "WHEN-NEW-RECORD-INSTANCE" -> P2110_<BLOCK>_LOCKED (grid validation + row operations).
    FUNCTION DETAIL_IS_LOCKED (P_BLOCK             IN VARCHAR2,
                               P_HEADER_LOCKED     IN VARCHAR2,
                               P_PORT_CD           IN NUMBER,
                               P_MFST_TYPE         IN NUMBER,
                               P_MFST_NBR          IN NUMBER,
                               P_MFST_DT           IN VARCHAR2,
                               P_MFST_STG_CD       IN NUMBER,
                               P_EDI_STA_CD        IN NUMBER,
                               P_SHPG_AGNT_NBR     IN NUMBER,
                               P_CURR_PORT_CD      IN NUMBER,
                               V_USR_TYPE          IN NUMBER,
                               APP_P_SHPG_AGNT_NBR IN NUMBER)
       RETURN VARCHAR2;

    -- Source: MFST_FRAMES.WHEN-NEW-RECORD-INSTANCE (AGNT_TOT_BLS, EXCESS_BLS, SHORTAGE_BLS, AGNT_TOT_CNTNRS not
    --         updatable: stage 5 import, EDI 4, stage 6 / 5 export some days after arrival / departure; job 1 keeps
    --         EXCESS / SHORTAGE / CNTNRS; oil manifests always open). P_COLUMN = AGNT_TOT_BLS for the first rule.
    -- APEX  : Read-only condition of those grid columns (per row: EDI_STA_CD of the frame).
    FUNCTION FRAMES_COUNT_IS_READ_ONLY (P_COLUMN      IN VARCHAR2,
                                        P_MFST_TYPE   IN NUMBER,
                                        P_MFST_STG_CD IN NUMBER,
                                        P_HDR_EDI_STA IN NUMBER,
                                        EDI_STA_CD    IN NUMBER,
                                        P_ARRVL_DT    IN VARCHAR2,
                                        P_DPTR_DT     IN VARCHAR2,
                                        P_JOB_ID      IN NUMBER)
       RETURN BOOLEAN;

    -- Source: the property changes of WHEN-NEW-FORM-INSTANCE (PORT_CD for ports 99 / 34), CHK_USER_ALWD_OPRTNS
    --         (agent users), WHEN-NEW-RECORD-INSTANCE (EDI manifests: SHPG_AGNT_NBR; CHOSEN_FUN: only the item of
    --         the support function) and UPDT_UNLD_DT / UPDT_DPTR_DT (P_CHANGE_ACTIVITY UNLD / DPTR).
    -- APEX  : Read Only condition of the header items: SPSS2110.ITEM_IS_READ_ONLY(P_ITEM_NAME => '<ITEM>', ...).
    FUNCTION ITEM_IS_READ_ONLY (P_ITEM_NAME       IN VARCHAR2,
                                P_PAGE_PK         IN VARCHAR2,
                                P_HEADER_LOCKED   IN VARCHAR2,
                                P_CHOSEN_FUN      IN VARCHAR2,
                                P_CHANGE_ACTIVITY IN VARCHAR2,
                                P_MFST_TYPE       IN NUMBER,
                                P_EDI_ACCOUNT_ID  IN VARCHAR2,
                                P_CURR_PORT_CD    IN NUMBER,
                                V_USR_TYPE        IN NUMBER)
       RETURN BOOLEAN;

    -- ---------------------------------------------------------------- items (navigation order)
    -- Source: VSSL_MFSTS.PORT_CD.WHEN-VALIDATE-ITEM (CGFK$CHK_VSSL_MFSTS_VM_SDP_FK "رمز الجمرك غير صحيح")
    FUNCTION PORT_CD_VALIDATION (P_PORT_CD IN NUMBER) RETURN VARCHAR2;
    PROCEDURE PORT_CD_WHEN_VALIDATE_ITEM (P_PORT_CD   IN     NUMBER,
                                          P_PORT_NAME    OUT VARCHAR2);

    -- Source: VSSL_MFSTS.MFST_DT.WHEN-VALIDATE-ITEM (valid Hijri date, not after today: 18-90) + POST-CHANGE
    --         (HIJDATE.TO_GREG -> MFST_G_DT) + SET_DFLTS (MFST_YEAR)
    FUNCTION MFST_DT_VALIDATION (P_MFST_DT IN VARCHAR2) RETURN VARCHAR2;
    PROCEDURE MFST_DT_WHEN_VALIDATE_ITEM (P_MFST_DT   IN     VARCHAR2,
                                          P_MFST_TYPE IN     NUMBER,
                                          P_MFST_G_DT    OUT VARCHAR2,
                                          P_MFST_YEAR    OUT NUMBER);

    -- Source: VSSL_MFSTS.SHPG_AGNT_NBR.WHEN-VALIDATE-ITEM / KEY-NEXT-ITEM (SEA_SHPMT.CHK_AGNT_IS_ACTV; EDI agents
    --         may not enter import manifests; CGFK$CHK_VSSL_MFSTS_VM_SHAG_FK)
    FUNCTION SHPG_AGNT_NBR_VALIDATION (P_SHPG_AGNT_NBR  IN NUMBER,
                                       P_MFST_TYPE      IN NUMBER,
                                       P_EDI_START_DATE IN VARCHAR2)
       RETURN VARCHAR2;
    -- Source: CGFK$CHK_VSSL_MFSTS_VM_SHAG_FK (AGNT_ARBC_NAME); SHPG_AGNT_NBR_WHEN_VALIDATE_ITEM shortened (30 bytes)
    PROCEDURE SHPG_AGNT_NBR_VALIDATE_ITEM (P_SHPG_AGNT_NBR  IN     NUMBER,
                                           P_AGNT_ARBC_NAME    OUT VARCHAR2);

    -- Source: VSSL_MFSTS.SHIP_CD.WHEN-VALIDATE-ITEM (IMO number, ship type 5 for a transferred manifest: 18-100,
    --         type 2 for oil: 18-105; DSP_SHIP_DATA: inactive ship on a new manifest / SUP_CHNG_SHIP_CD)
    FUNCTION SHIP_CD_VALIDATION (P_PORT_CD     IN NUMBER,
                                 P_SHIP_CD     IN NUMBER,
                                 P_MFST_TYPE   IN NUMBER,
                                 P_MFST_NBR    IN NUMBER,
                                 P_MFST_STG_CD IN NUMBER,
                                 P_CHOSEN_FUN  IN VARCHAR2,
                                 P_TRNFRD_MFST IN VARCHAR2)
       RETURN VARCHAR2;
    -- Source: PU DSP_SHIP_DATA / CGFK$CHK_VSSL_MFSTS_VM_SHP_FK (ship names, nationality, tanker owner)
    PROCEDURE SHIP_CD_WHEN_VALIDATE_ITEM (P_PORT_CD                    IN     NUMBER,
                                          P_SHIP_CD                    IN     NUMBER,
                                          P_VSSL_ARBC_NAME2               OUT VARCHAR2,
                                          P_VSSL_ARBC_NAME                OUT VARCHAR2,
                                          P_SHP_VSSL_ENG_NAME             OUT VARCHAR2,
                                          P_SHP_NTLY_CTRY_CD              OUT NUMBER,
                                          P_CRTY_ARBC_NAME                OUT VARCHAR2,
                                          P_TANKER_OWNER_ARBC_NAME    OUT VARCHAR2,
                                          P_TANKER_OWNER_ENG_NAME     OUT VARCHAR2);

    -- Source: VSSL_MFSTS.TRNFR_SRCE_PORT_CD.WHEN-VALIDATE-ITEM (required for a transferred manifest, not the user's
    --         port: 18-110, CGFK$CHK_VSSL_MFSTS_VM_SDP_FK2 "رمز جمرك التحويل غير صحيح")
    FUNCTION TRNFR_SRCE_PORT_CD_VALIDATION (P_TRNFR_SRCE_PORT_CD IN NUMBER,
                                            P_MFST_TYPE          IN NUMBER,
                                            P_TRNFRD_MFST        IN VARCHAR2,
                                            P_CURR_PORT_CD       IN NUMBER)
       RETURN VARCHAR2;
    -- Source: CGFK$CHK_VSSL_MFSTS_VM_SDP_FK2; TRNFR_SRCE_PORT_CD_WHEN_VALIDATE_ITEM shortened (30 bytes)
    PROCEDURE TRNFR_PORT_WHEN_VALIDATE_ITEM (P_TRNFR_SRCE_PORT_CD IN     NUMBER,
                                             P_TRNFR_PORT_NAME       OUT VARCHAR2);

    -- Source: VSSL_MFSTS.ARRVL_DT.WHEN-VALIDATE-ITEM (required for 1 / 3; MFST_DT_CHK_DAYS; 18-115 / 18-130)
    FUNCTION ARRVL_DT_VALIDATION (P_ARRVL_DT         IN VARCHAR2,
                                  P_UNLD_DT          IN VARCHAR2,
                                  P_DPTR_DT          IN VARCHAR2,
                                  P_MFST_DT          IN VARCHAR2,
                                  P_MFST_TYPE        IN NUMBER,
                                  P_CHOSEN_FUN       IN VARCHAR2,
                                  P_MFST_DT_CHK_DAYS IN NUMBER)
       RETURN VARCHAR2;

    -- Source: VSSL_MFSTS.UNLD_DT.WHEN-VALIDATE-ITEM (required for 1 / 4; 18-120; MFST_DT_CHK_DAYS)
    FUNCTION UNLD_DT_VALIDATION (P_UNLD_DT          IN VARCHAR2,
                                 P_ARRVL_DT         IN VARCHAR2,
                                 P_MFST_DT          IN VARCHAR2,
                                 P_MFST_TYPE        IN NUMBER,
                                 P_CHOSEN_FUN       IN VARCHAR2,
                                 P_MFST_DT_CHK_DAYS IN NUMBER)
       RETURN VARCHAR2;

    -- Source: VSSL_MFSTS.DPTR_DT.WHEN-VALIDATE-ITEM (required for 2 / 3 / 5: 18-125; MFST_DT_CHK_DAYS; 18-130;
    --         transshipment BL unloaded after the departure: 18-336)
    FUNCTION DPTR_DT_VALIDATION (P_DPTR_DT          IN VARCHAR2,
                                 P_ARRVL_DT         IN VARCHAR2,
                                 P_PORT_CD          IN NUMBER,
                                 P_MFST_TYPE        IN NUMBER,
                                 P_MFST_NBR         IN NUMBER,
                                 P_MFST_DT          IN VARCHAR2,
                                 P_CHOSEN_FUN       IN VARCHAR2,
                                 P_MFST_DT_CHK_DAYS IN NUMBER)
       RETURN VARCHAR2;

    -- Source: VSSL_MFSTS.TANKER_GROSS_WT / TANKER_NET_WT.WHEN-VALIDATE-ITEM (oil manifest: 18-135, 18-140, 18-145)
    FUNCTION TANKER_GROSS_WT_VALIDATION (P_MFST_TYPE       IN NUMBER,
                                         P_TANKER_GROSS_WT IN NUMBER)
       RETURN VARCHAR2;
    FUNCTION TANKER_NET_WT_VALIDATION (P_MFST_TYPE       IN NUMBER,
                                       P_TANKER_GROSS_WT IN NUMBER,
                                       P_TANKER_NET_WT   IN NUMBER)
       RETURN VARCHAR2;

    -- ---------------------------------------------------------------- DML
    -- Source: VSSL_MFSTS.PRE-INSERT (transshipment checks of the agent, arrival / unloading dates of 1 / 4 / 6,
    --         MFST_NBR := SEA_SHPMT.GET_NEXT_MFST_NBR, port type 2, activity 18-1-1) + MFST_NBR.WHEN-VALIDATE-ITEM
    --         (AGNT_EXPRT_DISBLE_DT for agent users). The MFST_PCS check moved to the stage functions (user decision).
    -- APEX  : Process "PRE-INSERT" (After Submit, CREATE).
    PROCEDURE PRE_INSERT (P_PORT_CD        IN     NUMBER,
                          P_MFST_TYPE      IN     NUMBER,
                          P_MFST_NBR       IN OUT NUMBER,
                          P_MFST_DT        IN     VARCHAR2,
                          P_SHPG_AGNT_NBR  IN     NUMBER,
                          P_ARRVL_DT       IN     VARCHAR2,
                          P_UNLD_DT        IN     VARCHAR2,
                          P_PORT_TYPE      IN     NUMBER,
                          V_USR_TYPE       IN     NUMBER,
                          P_CURR_PORT_CD   IN     NUMBER,
                          SSO_APP_USER     IN     VARCHAR2,
                          P_GLOBAL_V_WS_ID IN     VARCHAR2);

    -- Source: VSSL_MFSTS.PRE-UPDATE (MAFAME, port type 2, UPDATE_BLS, UPDATE_MNFST_SADAD_BILLS, activities 6 / 7,
    --         load permits, CHOSEN_FUN activities 8 - 12 / 20 with DB_JOURNAL, NEED_PRINT) + UPDT_UNLD_DT /
    --         UPDT_DPTR_DT / SUP_CHNG_UNLD_DT / SUP_CHNG_DPTR_DT (DPTR_DT := UNLD_DT or UNLD_DT := DPTR_DT)
    -- APEX  : Process "PRE-UPDATE" (After Submit, SAVE).
    PROCEDURE PRE_UPDATE (P_PORT_CD         IN     NUMBER,
                          P_MFST_TYPE       IN     NUMBER,
                          P_MFST_NBR        IN     NUMBER,
                          P_MFST_DT         IN     VARCHAR2,
                          P_UNLD_DT         IN OUT VARCHAR2,
                          P_DPTR_DT         IN OUT VARCHAR2,
                          P_EDI_ACCOUNT_ID  IN     VARCHAR2,
                          P_EDI_STA_CD      IN     NUMBER,
                          P_CHOSEN_FUN      IN     VARCHAR2,
                          P_CHANGE_ACTIVITY IN     VARCHAR2,
                          P_PORT_TYPE       IN     NUMBER,
                          G_PORT_CD         IN     VARCHAR2,
                          G_SUPP_TITLE_CD   IN     VARCHAR2,
                          G_LETTER_NBR      IN     VARCHAR2,
                          G_LETTER_DT       IN     VARCHAR2,
                          P_CURR_PORT_CD    IN     NUMBER,
                          SSO_APP_USER      IN     VARCHAR2,
                          P_GLOBAL_V_WS_ID  IN     VARCHAR2);

    -- Source: VSSL_MFSTS.POST-UPDATE (DB_JOURNAL.JOURNALING_OFF, SEA_SHPMT.DISABLE_MAFAME)
    -- APEX  : Process "POST-UPDATE" (After Submit, after Process form).
    PROCEDURE POST_UPDATE;

    -- Source: VSSL_MFSTS.PRE-DELETE (RAISE FORM_TRIGGER_FAILURE; block Delete Allowed = false)
    -- APEX  : Process "PRE-DELETE" (After Submit, DELETE): always refuses.
    PROCEDURE PRE_DELETE;

    -- =========================================================================
    -- BLOCK MFST_FRAMES (detail)
    -- =========================================================================
    -- Source: MFST_FRAMES.SHPG_AGNT_NBR.WHEN-VALIDATE-ITEM / KEY-NEXT-ITEM (active agent, EDI agent of the header,
    --         CGFK$CHK_MFST_FRAMES_MF_SHAG_F, CGUV$CHK_MF_PK); MFST_FRAMES_SHPG_AGNT_NBR_VALIDATION shortened (30 bytes)
    FUNCTION FRAMES_AGNT_NBR_VALIDATION (SHPG_AGNT_NBR     IN NUMBER,
                                         APEX$ROW_STATUS   IN VARCHAR2,
                                         P_PORT_CD         IN NUMBER,
                                         P_MFST_TYPE       IN NUMBER,
                                         P_MFST_NBR        IN NUMBER,
                                         P_MFST_DT         IN VARCHAR2,
                                         P_SHPG_AGNT_NBR   IN NUMBER,
                                         P_EDI_START_DATE  IN VARCHAR2)
       RETURN VARCHAR2;
    -- Source: CGFK$CHK_MFST_FRAMES_MF_SHAG_F + PU DSP_RGSTRD_BLS_CNTS (registered BLs / containers of the agent);
    --         MFST_FRAMES_SHPG_AGNT_NBR_WHEN_VALIDATE_ITEM shortened (30 bytes)
    PROCEDURE FRAMES_AGNT_NBR_VALIDATE_ITEM (SHPG_AGNT_NBR      IN     NUMBER,
                                             P_PORT_CD          IN     NUMBER,
                                             P_MFST_TYPE        IN     NUMBER,
                                             P_MFST_NBR         IN     NUMBER,
                                             P_MFST_DT          IN     VARCHAR2,
                                             AGNT_ARBC_NAME        OUT VARCHAR2,
                                             ACTL_RGSTRD_BLS       OUT NUMBER,
                                             ACTL_RGSTRD_CNTNRS    OUT NUMBER);

    -- Source: MFST_FRAMES.WHEN-VALIDATE-RECORD / POST-RECORD (PU CHK_FRAME_BLS: 18-25, 18-30; CHK_FRAME_CNTNRS:
    --         18-35) + AGNT_TOT_LDPRMTS.WHEN-VALIDATE-ITEM (warning "يجب أن يكون مجموع البوالص أكبر من الصفر")
    FUNCTION MFST_FRAMES_RECORD_VALIDATION (SHPG_AGNT_NBR      IN NUMBER,
                                            AGNT_TOT_BLS       IN NUMBER,
                                            EXCESS_BLS         IN NUMBER,
                                            SHORTAGE_BLS       IN NUMBER,
                                            AGNT_TOT_CNTNRS    IN NUMBER,
                                            AGNT_TOT_LDPRMTS   IN NUMBER,
                                            ACTL_RGSTRD_BLS    IN NUMBER,
                                            ACTL_RGSTRD_CNTNRS IN NUMBER,
                                            P_MFST_TYPE        IN NUMBER)
       RETURN VARCHAR2;

    -- Source: MFST_FRAMES.PRE-INSERT / PRE-UPDATE / KEY-DELREC + PRE-DELETE / POST-* (MAFAME, port type 2, activity
    --         18-2-1/2/3, registered BLs) + row DML
    -- APEX  : Process "MFST_FRAMES - Save Interactive Grid Data" (IG DML Target Type PL/SQL Code).
    PROCEDURE MFST_FRAMES_SAVE_ROW (APEX$ROW_STATUS  IN     VARCHAR2,
                                    ROW_ID           IN OUT VARCHAR2,
                                    PORT_CD          IN     NUMBER,
                                    MFST_TYPE        IN     NUMBER,
                                    MFST_NBR         IN     NUMBER,
                                    MFST_DT          IN     VARCHAR2,
                                    SHPG_AGNT_NBR    IN     NUMBER,
                                    AGNT_TOT_BLS     IN     NUMBER,
                                    EXCESS_BLS       IN     NUMBER,
                                    SHORTAGE_BLS     IN     NUMBER,
                                    AGNT_TOT_CNTNRS  IN     NUMBER,
                                    AGNT_TOT_LDPRMTS IN     NUMBER,
                                    ACTL_RGSTRD_BLS  IN     NUMBER,
                                    P_EDI_ACCOUNT_ID IN     VARCHAR2,
                                    P_EDI_STA_CD     IN     NUMBER,
                                    P_PORT_TYPE      IN     NUMBER,
                                    P_CURR_PORT_CD   IN     NUMBER,
                                    SSO_APP_USER     IN     VARCHAR2,
                                    P_GLOBAL_V_WS_ID IN     VARCHAR2);

    -- =========================================================================
    -- BLOCKS VSSL_PSNGR_STATS / MFST_ROUTES (countries)
    -- =========================================================================
    -- Source: VSSL_PSNGR_STATS.CTRY_CD.WHEN-VALIDATE-ITEM (active country: 1-80; CGFK$CHK_VSSL_PSNGR_STATS_V2)
    FUNCTION PSNGR_CTRY_CD_VALIDATION (CTRY_CD IN NUMBER) RETURN VARCHAR2;

    -- Source: VSSL_PSNGR_STATS.PRE-INSERT (STAT_SEQ = MAX + 1, port type 2, activity 18-26-1) / PRE-UPDATE (18-26-2)
    --         / PRE-DELETE (18-26-3) + row DML
    PROCEDURE VSSL_PSNGR_STATS_SAVE_ROW (APEX$ROW_STATUS  IN     VARCHAR2,
                                         ROW_ID           IN OUT VARCHAR2,
                                         PORT_CD          IN     NUMBER,
                                         MFST_TYPE        IN     NUMBER,
                                         MFST_NBR         IN     NUMBER,
                                         MFST_DT          IN     VARCHAR2,
                                         STAT_SEQ         IN OUT NUMBER,
                                         CTRY_CD          IN     NUMBER,
                                         VISA_TYPE_CD     IN     NUMBER,
                                         PSNGRS_COUNT     IN     NUMBER,
                                         P_PORT_TYPE      IN     NUMBER,
                                         P_CURR_PORT_CD   IN     NUMBER,
                                         SSO_APP_USER     IN     VARCHAR2,
                                         P_GLOBAL_V_WS_ID IN     VARCHAR2);

    -- Source: MFST_ROUTES.CTRY_CD.WHEN-VALIDATE-ITEM (active country; required when a port is entered)
    FUNCTION ROUTES_CTRY_CD_VALIDATION (CTRY_CD      IN NUMBER,
                                        FRGN_PORT_CD IN VARCHAR2)
       RETURN VARCHAR2;
    -- Source: MFST_ROUTES.FRGN_PORT_CD.WHEN-VALIDATE-ITEM (active sea port of the country)
    FUNCTION ROUTES_FRGN_PORT_VALIDATION (CTRY_CD      IN NUMBER,
                                          FRGN_PORT_CD IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: MFST_ROUTES.PRE-INSERT (MAFAME, port type 2, activity 18-3-1, PORT_TYPE_CD 1, ORDER_SEQ = MAX + 1,
    --         ROUTE_ISN = GNRL.GET_SEQUENCE_VALUE) / PRE-UPDATE / KEY-DELREC + PRE-DELETE (18-3-2) + row DML
    PROCEDURE MFST_ROUTES_SAVE_ROW (APEX$ROW_STATUS  IN     VARCHAR2,
                                    ROW_ID           IN OUT VARCHAR2,
                                    PORT_CD          IN     NUMBER,
                                    MFST_TYPE        IN     NUMBER,
                                    MFST_NBR         IN     NUMBER,
                                    MFST_DT          IN     VARCHAR2,
                                    ORDER_SEQ        IN OUT NUMBER,
                                    CTRY_CD          IN     NUMBER,
                                    FRGN_PORT_CD     IN     VARCHAR2,
                                    FRGN_PORT_RMRKS  IN     VARCHAR2,
                                    ROUTE_ISN        IN OUT NUMBER,
                                    P_EDI_ACCOUNT_ID IN     VARCHAR2,
                                    P_EDI_STA_CD     IN     NUMBER,
                                    P_PORT_TYPE      IN     NUMBER,
                                    P_CURR_PORT_CD   IN     NUMBER,
                                    SSO_APP_USER     IN     VARCHAR2,
                                    P_GLOBAL_V_WS_ID IN     VARCHAR2);

    -- =========================================================================
    -- BLOCK MFST_PCS (detail)
    -- =========================================================================
    -- Source: MFST_PCS.PORT_CNTRCTR_CD.WHEN-VALIDATE-ITEM (active contractor of the port: 1-120; CGUV$CHK_MPC_PK)
    FUNCTION PORT_CNTRCTR_CD_VALIDATION (PORT_CNTRCTR_CD IN VARCHAR2,
                                         APEX$ROW_STATUS IN VARCHAR2,
                                         P_PORT_CD       IN NUMBER,
                                         P_MFST_TYPE     IN NUMBER,
                                         P_MFST_NBR      IN NUMBER,
                                         P_MFST_DT       IN VARCHAR2,
                                         P_CURR_PORT_CD  IN NUMBER)
       RETURN VARCHAR2;
    -- Source: block MFST_PCS row DML (no PRE- triggers in the form)
    PROCEDURE MFST_PCS_SAVE_ROW (APEX$ROW_STATUS IN     VARCHAR2,
                                 ROW_ID          IN OUT VARCHAR2,
                                 PORT_CD         IN     NUMBER,
                                 MFST_TYPE       IN     NUMBER,
                                 MFST_NBR        IN     NUMBER,
                                 MFST_DT         IN     VARCHAR2,
                                 PORT_CNTRCTR_CD IN     VARCHAR2,
                                 PC_RMRKS        IN     VARCHAR2);

    -- =========================================================================
    -- FUNCTIONS (side menu)
    -- =========================================================================
    -- Source: PU ADJ_FUNS (TMPLT.ENABLE_FUN / DISABLE_FUN by stage, user type, data). Returns the comma list of the
    --         enabled function codes (f345 Page Functions filter P2110_ADJ_FUNS). P_CURR_PORT_CD = :PARAMETER.P_CURR_PORT_CD
    --         (ACCPT_TRNSFR_BLS: BLs delivered to another customs office).
    FUNCTION ADJ_FUNS (P_PORT_CD           IN NUMBER,
                       P_MFST_TYPE         IN NUMBER,
                       P_MFST_NBR          IN NUMBER,
                       P_MFST_DT           IN VARCHAR2,
                       P_MFST_STG_CD       IN NUMBER,
                       P_SHPG_AGNT_NBR     IN NUMBER,
                       P_EDI_ACCOUNT_ID    IN VARCHAR2,
                       P_CHOSEN_FUN        IN VARCHAR2,
                       P_HEADER_LOCKED     IN VARCHAR2,
                       P_PORT_TYPE         IN NUMBER,
                       V_USR_TYPE          IN NUMBER,
                       APP_P_SHPG_AGNT_NBR IN NUMBER,
                       P_CURR_PORT_CD      IN NUMBER)
       RETURN VARCHAR2;

    -- Source: PU EXEC_FUNS (phase-1 codes) with CHNG_MFST_STG, CHK_FRAME_EXIST, CHK_LOAD_PERMITS, CHECH_SUSP_SHIPS,
    --         DEL_UNUSED_OWNRS, UPDT_UNLD_DT, UPDT_DPTR_DT. FUNCTION_CODE = SYS_OS_FILE_NAME of the function.
    --         P_CHOSEN_FUN / P_CHANGE_ACTIVITY (IN OUT) replace :VSSL_MFSTS.CHOSEN_FUN and :GLOBAL.ADD_UNLD_CHNG_ACTVTY /
    --         ADD_DPTR_CHNG_ACTVTY; G_LETTER_NBR = :GLOBAL.LETTER_NBR of SUPPORT_ENTRY (page 9001).
    --         Version 002: ACCPT_EXCESS_BLS (PU ACCPT_EXCESS_BLS_AGNT), APPROVE_EXCESS_BLS (APPROVE_EXCESS_BLS[_AGNT],
    --         SEA_SHPMT_SCREEN penalties, DISP_PENALTY_MSG_DTLS), ACCPT_TRNSFR_BLS. P_FRAME_AGNT_NBR = SHPG_AGNT_NBR of the
    --         MFST_FRAMES row selected in the contents grid (:MFST_FRAMES.SHPG_AGNT_NBR when CURR_BLOCK = MFST_FRAMES).
    -- APEX  : Process "EXECUTE-FUNCTION" (After Submit, request EXECUTE_FUNCTION).
    PROCEDURE EXEC_FUNS (FUNCTION_CODE      IN     VARCHAR2,
                         P_PORT_CD          IN     NUMBER,
                         P_MFST_TYPE        IN     NUMBER,
                         P_MFST_NBR         IN     NUMBER,
                         P_MFST_DT          IN     VARCHAR2,
                         P_SHPG_AGNT_NBR    IN     NUMBER,
                         P_SHIP_CD          IN     NUMBER,
                         P_VSSL_ARBC_NAME2  IN     VARCHAR2,
                         P_SHP_VSSL_ENG_NAME IN    VARCHAR2,
                         P_UNLD_DT          IN     VARCHAR2,
                         P_DPTR_DT          IN     VARCHAR2,
                         P_EDI_ACCOUNT_ID   IN     VARCHAR2,
                         P_EDI_STA_CD       IN     NUMBER,
                         P_CHOSEN_FUN       IN OUT VARCHAR2,
                         P_CHANGE_ACTIVITY  IN OUT VARCHAR2,
                         P_FRAME_AGNT_NBR   IN     NUMBER,
                         G_LETTER_NBR       IN     VARCHAR2,
                         V_USR_TYPE         IN     NUMBER,
                         P_CLASS_CD         IN     NUMBER,
                         P_JOB_ID           IN     NUMBER,
                         P_CURR_PORT_CD     IN     NUMBER,
                         SSO_APP_USER       IN     VARCHAR2,
                         P_GLOBAL_V_WS_ID   IN     VARCHAR2);

    -- Source: PU EXEC_FUNS / TMPLT EXECUTE_FUNCTION for the functions that open something instead of changing data:
    --         CD40_DSP_MFST_CNTNRS / CD45_DSP_MFST_BLS / DSP_MFST_ERRS / DISP_LPS (CALL_CNTNRS_LOV, CALL_BLS_LOV,
    --         CALL_MFST_ERRS_LOV, CALL_LOAD_PERMITS_LOV -> dialog pages 9002 - 9005), CD20_OPEN_DTLS_FRM /
    --         CD35_OPEN_PRMTS_FRM / DSP_MFST_STAT / DSP_BLS_DTLS (CALL_FORM of TMPLT.FUN_ITEMS.MID -> the page named like
    --         the module), PRINT_MNFST_DTLS / PRINT_TRAVEL_PERMIT / PRINT_UNLOAD_PERMIT (REP.Run_Product -> ARD link).
    --         P_MODULE_ID = SYSOBJ_ID of SPSS2110 (P2110_MODULE_ID); APP_ID = :APP_ID. MOD_CALL_BACK (re-query after
    --         CD20) is the reload of page 2110 when the user comes back.
    -- APEX  : DA "<code> EXECUTE-FUNCTION" (FOS, returns P2110_CALL_URL / P2110_CALL_TARGET; one line of JavaScript
    --         opens the URL: REDIRECT = page / dialog, _blank = report in a new tab).
    PROCEDURE CALL_FUNCTION (FUNCTION_CODE    IN     VARCHAR2,
                             P_PORT_CD        IN     NUMBER,
                             P_MFST_TYPE      IN     NUMBER,
                             P_MFST_NBR       IN     NUMBER,
                             P_MFST_DT        IN     VARCHAR2,
                             P_MFST_STG_CD    IN     NUMBER,
                             P_FRAME_AGNT_NBR IN     NUMBER,
                             P_MODULE_ID      IN     NUMBER,
                             P_CURR_PORT_CD   IN     NUMBER,
                             APP_ID           IN     NUMBER,
                             P_CALL_URL          OUT VARCHAR2,
                             P_CALL_TARGET       OUT VARCHAR2);

    -- =========================================================================
    -- UI LOGIC (comments only, see the body)
    -- =========================================================================
END SPSS2110;
/
SHOW ERRORS

CREATE OR REPLACE PUBLIC SYNONYM SPSS2110 FOR LIB_APX_USR.SPSS2110;
GRANT EXECUTE ON LIB_APX_USR.SPSS2110 TO LIB_USR;
GRANT EXECUTE ON LIB_APX_USR.SPSS2110 TO SECURITY_DEFAULT;
GRANT EXECUTE ON LIB_APX_USR.SPSS2110 TO SECURITY_PROD;
GRANT EXECUTE ON LIB_APX_USR.SPSS2110 TO CUSTOMS;
