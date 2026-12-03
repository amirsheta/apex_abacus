-- =============================================================================
-- Package     : SPSS3140             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS3140.fmb (Oracle Forms 12c, Designer module SPSS3140 "دخول الحاويات - الصادر", version 10
--               DM-364B 25-10-2022) - the search item SEARCH_BLK.SEARCH_CNTNR, the query-only export container VC
--               (VSSL_CNTNRS, MFST_TYPE IN (2, 6), CNTNR_STA_CD 0, newest manifest first), the read-only BL items
--               VBI (VSSL_BL_ITEMS of the container, 3 rows) and the non-database entry block BL_ITEM_ENT
--               (entry date / place / remarks / exit request). The side menu functions ALLOW_CNTNR_ENTRY (insert
--               one BL_ITEM_ENTRIES row per item of the container) and DELET_CONTNR_ENTRY (delete them).
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS, built from f345)
--               page 3140 (SPSS3140: SEARCH_BLK static region + VC Form region + read-only grid VBI + BL_ITEM_ENT
--               static region), search page 314001 (open export containers)
-- Author      : Claude Code
-- Created     : 2026-12-02
-- Version     : 003 (2026-12-03) exit request Popup LOV on the item, no _PK (002: Popup LOV, 001: initial migration)
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> f345 HELPERS -> FORM LEVEL -> BLOCK SEARCH_BLK -> BLOCK VC -> BLOCK BL_ITEM_ENT -> FUNCTIONS
--               (docs/f345_reference_standard.md §10). No UI state, no session-state reads: every value comes in as a
--               parameter. The open container is P0_PAGE_PK (ROWID of VSSL_CNTNRS); the current VBI record is the row
--               selected in the grid VBI (P3140_BL_SEQ / P3140_ITEM_SEQ).
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P3140_<ITEM> -> P_<ITEM>; application items keep their names.
--               Inside SQL a parameter is qualified with its member name.
-- Dates       : MFST_DT, DCLTN_DT, ENTRY_DT, EXIT_REQ_DT are Hijri dates shown as text in FORMS_APX.HIJRI_DATE_FORMAT;
--               OPERATION_YARD_IN / OUT are Gregorian date-times (DD-MM-RRRR HH24:MI:SS).
-- Messages    : STR.DISPARBMSG(18, n) = FORMS_APX.DISPLAY_ARABIC_ERROR (CIC_AMSG table); STR.DISPALERT texts verbatim.
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no qualified expressions (18c); no BOOLEAN in SQL;
--               no COMMIT / ROLLBACK (the page commits; the FORMS_DDL('COMMIT') of the form are dropped - spec D6).
-- Owner       : LIB_APX_USR; public synonym SPSS3140 + EXECUTE grants at the end of this file.
-- Status      : NOT COMPILED. Needs SELECT on VSSL_BL_ITEMS, VSSL_BLS, DECLARATIONS, STATS_DCLTNS, IMPORTERS,
--               CNTNR_TYPES, CG_REF_CODES, SEA_DLVY_ITEMS, SEA_DLVY_ORDERS, MSG_HDRS, VSSL_CNTNR_INSPCTS, BA_OUT_REQS,
--               BA_OUT_REQS_VW; SELECT / UPDATE on VSSL_CNTNRS; SELECT / INSERT / DELETE on BL_ITEM_ENTRIES;
--               EXECUTE on FORMS_APX, ACTIVITY_DB, GNRL, SEA_SHPMT, EDI_TRG, LIB_USR.PRTL_NEBRAS_SERVICES.
-- History     : 2026-12-02 Claude Code 001 Initial migration (steps 02 - 04)
--               2026-12-02 Claude Code 002 LOV form LOV_BA_OUT_REQS = Popup LOV P3140_EXIT_REQ_NBR_PK (R = number-Hijri
--               date, LOV_APX 020): :GLOBAL.OUT_REQ_NBR / OUT_REQ_DT = Additional Outputs; EXIT_REQ_NBR_VALIDATE_ITEM
--               takes the chosen date (no MAX date look-up, D3 closed; no BA_OUT_REQS re-read; P_DCLTN_AGENT_NBR
--               dropped). Previous: rollback/SPSS3140/v001/
--               2026-12-03 Claude Code 003 comments only (user: no _PK item, cascading LOV): EXIT_REQ_NBR is the
--               Popup LOV itself (R = number, no manual entry, output OUT_REQ_DT, cascading parent DCLTN_AGENT_NBR;
--               OUT_ITEM_SEQ cascades on EXIT_REQ_NBR / EXIT_REQ_DT). Previous: rollback/SPSS3140/v002/
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS3140 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '003';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '003';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '003';

   FUNCTION PKG_VERSION
      RETURN VARCHAR2;

   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS3140';
   V_LAST_MODIFY_DT    VARCHAR2 (10) := '03-12-2026';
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
    -- APEX  : Process "P0_PAGE_PK CHECK" (Before Header, page 3140). P0_PAGE_PK = ROWID of the VSSL_CNTNRS row
    --         (URL-safe from page 314001); a container that is not an export container (MFST_TYPE 2 / 6) is cleared.
    --         The status is not checked, so the container stays shown after ALLOW_CNTNR_ENTRY (spec D7).
    PROCEDURE P0_PAGE_PK_CHECK (P_PAGE_PK IN OUT VARCHAR2);

    -- =========================================================================
    -- FORM LEVEL
    -- =========================================================================
    -- Source: FORM.WHEN-NEW-FORM-INSTANCE (:BL_ITEM_ENT.ENTRY_DT := HIJDATE.CUR_HIJ_DATE; ENTRY_TYPE_CD := 1; the
    --         exit request items hidden = DA "ENTRY_LOC_CD WHEN-LIST-CHANGED" on page load).
    -- APEX  : Process "WHEN-NEW-FORM-INSTANCE" (Before Header, page 3140, while P3140_ENTRY_DT is empty).
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_ENTRY_DT      IN OUT VARCHAR2,
                                      P_ENTRY_TYPE_CD IN OUT NUMBER);

    -- =========================================================================
    -- BLOCK SEARCH_BLK  (control block: the container number)
    -- =========================================================================
    -- Source: SEARCH_BLK.SEARCH_CNTNR.KEY-NEXT-ITEM (GO_BLOCK VC; EXECUTE_QUERY) + block VC WHERE
    --         (CNTNR_MRK LIKE :SEARCH_CNTNR AND MFST_TYPE IN (2, 6) AND NVL(CNTNR_STA_CD, 0) = 0), ORDER BY MFST_DT DESC.
    --         Returns the ROWID of the first container (the new P0_PAGE_PK); none -> FRM-40350.
    -- APEX  : Process "EXECUTE-QUERY" (After Submit, request EXECUTE_QUERY). The other containers: page 0 SEARCH.
    FUNCTION PRE_QUERY (P_SEARCH_CNTNR IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SEARCH_BLK.SEARCH_CNTNR.KEY-NEXT-ITEM (AHMED MOMEN DM-3402: setting JOIN_EXP_DEC_DATA = 1 -> the
    --         statistical export declaration of the container replaces :DCLTN_DCLTN_NBR / :DCLTN_DCLTN_DT /
    --         :IMP2_ARBC_IMPR_NAME of the VBI record). OUT values are NULL when the setting is off or nothing found.
    -- APEX  : Process "SEARCH_CNTNR KEY-NEXT-ITEM" (Before Header, container open) -> hidden P3140_JOIN_*; the grid VBI
    --         and EXEC_FUNS use them (spec D2).
    PROCEDURE SEARCH_CNTNR_KEY_NEXT_ITEM (P_PAGE_PK          IN     VARCHAR2,
                                          P_JOIN_DCLTN_NBR      OUT VARCHAR2,
                                          P_JOIN_DCLTN_DT       OUT VARCHAR2,
                                          P_JOIN_IMPR_NAME      OUT VARCHAR2);

    -- =========================================================================
    -- BLOCK VC  (VSSL_CNTNRS, query only)
    -- =========================================================================
    -- Source: VC.POST-QUERY (MEAN_MFST_TYPE3 texts + VC.MFST_TYPE3.POST-CHANGE CG_REF_CODES MFST_TYPES; "already left the
    --         gate" alert; setting CNTNR_TIME -> OPERATION_YARD_IN / OUT; CGFK$QRY_VC_VC_CT_FK container type).
    --         P_POST_QUERY_MESSAGE = the alerts / Des$Form_errors texts of the trigger (NULL = none).
    -- APEX  : Process "POST-QUERY" (Before Header, container open); a page-load alert shows P3140_POST_QUERY_MESSAGE.
    PROCEDURE POST_QUERY (P_SEARCH_CNTNR        IN     VARCHAR2,
                          P_PAGE_PK             IN     VARCHAR2,
                          P_MEAN_MFST_TYPE3        OUT VARCHAR2,
                          P_L_CNTT_CNTNR_TYPE      OUT VARCHAR2,
                          P_OPERATION_YARD_IN      OUT VARCHAR2,
                          P_OPERATION_YARD_OUT     OUT VARCHAR2,
                          P_POST_QUERY_MESSAGE     OUT VARCHAR2);

    -- Source: blocks VC / VBI Insert / Update / Delete Allowed = false (FRM-41049). APEX: Process "PRE-DELETE".
    PROCEDURE PRE_DELETE;

    -- =========================================================================
    -- BLOCK BL_ITEM_ENT  (control block)
    -- =========================================================================
    -- Source: BL_ITEM_ENT.ENTRY_DT.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE). Returns the error text (NULL = valid).
    -- APEX  : Validation "ENTRY_DT VALIDATION" (request EXECUTE_FUNCTION) and DA "ENTRY_DT WHEN-VALIDATE-ITEM" (FOS).
    FUNCTION ENTRY_DT_VALIDATION (P_ENTRY_DT IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: BL_ITEM_ENT.EXIT_REQ_NBR.KEY-LISTVAL -> PU CALL_OUT_REQ_NBR_LOV (LOV form LOV_BA_OUT_REQS: P_PORT_CD,
    --         P_IMPR_NBR = :VBI.DCLTN_AGENT_NBR, P_REQ_STA_CD 4; returned :GLOBAL.OUT_REQ_NBR / OUT_REQ_DT = the
    --         Additional Outputs P_EXIT_REQ_NBR / P_EXIT_REQ_DT (Hijri text); a request already given to a delivery
    --         order -> alert, number and date cleared; the re-read of BA_OUT_REQS is not needed) and CALL_OUT_ITEMS_LOV
    --         (OUT_ITEM_SEQ cleared; the DA then opens the Popup LOV LOV_BA_OUT_ITEMS, spec D4).
    -- APEX  : DA "EXIT_REQ_NBR WHEN-VALIDATE-ITEM" (FOS on the change of EXIT_REQ_DT = the Additional Output of the Popup LOV P3140_EXIT_REQ_NBR). Name: EXIT_REQ_NBR_WHEN_VALIDATE_ITEM
    --         is 31 bytes - WHEN_ dropped (CLAUDE.md 4).
    PROCEDURE EXIT_REQ_NBR_VALIDATE_ITEM (P_PAGE_PK            IN     VARCHAR2,
                                          P_EXIT_REQ_NBR       IN OUT NUMBER,
                                          P_EXIT_REQ_DT        IN OUT VARCHAR2,
                                          P_OUT_ITEM_SEQ          OUT NUMBER,
                                          P_EXIT_REQ_MESSAGE      OUT VARCHAR2);

    -- =========================================================================
    -- FUNCTIONS (side menu: PU ADJ_FUNS / EXEC_FUNS, TMPLT EXECUTE_FUNCTION)
    -- =========================================================================
    -- Source: PU ADJ_FUNS (NULL: every function stays enabled). Returns the codes for the f345 list Page Functions.
    -- APEX  : Process "ADJ_FUNS" (Before Header) -> P3140_ADJ_FUNS.
    FUNCTION ADJ_FUNS (P_PAGE_PK IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: PU EXEC_FUNS:
    --   ALLOW_CNTNR_ENTRY  : the current item has no entry yet (else alert) -> DO_INSERT_IN_BL_IT_ENTRY (CHECK_BEFORE_INSERT,
    --                        one BL_ITEM_ENTRIES row per VBI record, container movement, activities 18-5-40 / 18-24-1)
    --                        -> SADR_INI (Tabadul DECINI) -> X-ray notice (VSSL_CNTNR_INSPCTS action 5 result 9);
    --   DELET_CONTNR_ENTRY : the current item has an entry (else alert) -> DEL_BL_IT_ENTRY (refused when the BL has a
    --                        released declaration; else the entries of the container are deleted, spec D5).
    --         P_MESSAGE = the success text (STR.DISPALERT INFORMATION). Errors: FORMS_APX.FORM_TRIGGER_FAILURE.
    -- APEX  : Process "EXECUTE-FUNCTION" (After Submit, request EXECUTE_FUNCTION; DA "<code> EXECUTE-FUNCTION" of the
    --         drawer sets P3140_FUNCTION_CODE and submits). Success message = P3140_FUNCTION_MESSAGE.
    PROCEDURE EXEC_FUNS (FUNCTION_CODE    IN     VARCHAR2,
                         P_PAGE_PK        IN     VARCHAR2,
                         P_BL_SEQ2        IN     NUMBER,
                         P_ITEM_SEQ2      IN     NUMBER,
                         P_JOIN_DCLTN_NBR IN     VARCHAR2,
                         P_ENTRY_DT       IN     VARCHAR2,
                         P_ENTRY_TYPE_CD  IN     NUMBER,
                         P_ENTRY_LOC_CD   IN     NUMBER,
                         P_ENTRY_RMRKS    IN     VARCHAR2,
                         P_EXIT_REQ_NBR   IN     NUMBER,
                         P_EXIT_REQ_DT    IN     VARCHAR2,
                         P_OUT_ITEM_SEQ   IN     NUMBER,
                         P_CURR_PORT_CD   IN     NUMBER,
                         SSO_APP_USER     IN     VARCHAR2,
                         P_GLOBAL_V_WS_ID IN     VARCHAR2,
                         P_MESSAGE           OUT VARCHAR2);

    -- =========================================================================
    -- UI LOGIC (comments only, see the body)
    -- =========================================================================
END SPSS3140;
/
SHOW ERRORS

CREATE OR REPLACE PUBLIC SYNONYM SPSS3140 FOR LIB_APX_USR.SPSS3140;
GRANT EXECUTE ON LIB_APX_USR.SPSS3140 TO LIB_USR;
GRANT EXECUTE ON LIB_APX_USR.SPSS3140 TO SECURITY_DEFAULT;
GRANT EXECUTE ON LIB_APX_USR.SPSS3140 TO SECURITY_PROD;
GRANT EXECUTE ON LIB_APX_USR.SPSS3140 TO CUSTOMS;
