-- =============================================================================
-- Package     : SPSS2220             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS2220.fmb (Oracle Forms 12c, Designer module SPSS2220, function SPSS6200) - enquiry on a transfer
--               voyage: the voyage header TRNF_LTRS (base table SHPMTS_TRNFR_LETRS, typed key SRCE_PORT_CD + VYG_NBR),
--               its transfer manifests TRNFR_MFSTS (SHPMTS_TRNFR_MFSTS, 5 rows) and the transferred BL items TRNFR_ITEMS
--               (SHPMTS_TRNFR_ITEMS, 8 rows) of the current manifest. Every block is query only (Update / Delete Allowed
--               = false; the detail blocks also Insert Allowed = false); Designer block synchronisation CGBS$, no relation.
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS, built from f345)
--               page 2220 (SPSS2220: header Form region + read-only grids TRNFR_MFSTS / TRNFR_ITEMS), search page 222001
--               (LOV form LOV_SEA_TRNFR_VYGS), list dialogs 9007 LOV_BL_CNTNRS (SPSS2120 export), 9009 LOV_VSSL_BL_ITEMS,
--               9010 LOV_BL_DLVRY (SPSS2130 export)
-- Author      : Claude Code
-- Created     : 2026-12-01
-- Version     : 002 (2026-12-01) default port = P_CURR_PORT_CD instead of the Forms literal 30 (user decision);
--               001 in rollback/SPSS2220/v001/
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> f345 HELPERS -> BLOCK TRNF_LTRS -> FUNCTIONS (docs/f345_reference_standard.md §10).
--               The detail blocks have no member: their POST-QUERY look-ups are outer joins of the grid queries.
--               No UI state, no session-state reads: every value comes in as a parameter. The open voyage is
--               P0_PAGE_PK (ROWID of SHPMTS_TRNFR_LETRS).
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P2220_<ITEM> -> P_<ITEM>; application items keep their names.
--               Inside SQL a parameter is qualified with its member name.
-- Dates       : VYG_DT, VYG_ARVL_DT, VYG_UNLD_DT, VYG_MFST_DT, VSSL_MFST_DT are Hijri dates shown as text in
--               FORMS_APX.HIJRI_DATE_FORMAT.
-- Messages    : STR.DISPARBMSG(18, n) = FORMS_APX.DISPLAY_ARABIC_ERROR / ARABIC_MESSAGE (CIC_AMSG table); Forms
--               literals verbatim.
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no qualified expressions (18c); no BOOLEAN in SQL;
--               no COMMIT / ROLLBACK; no DML (query-only form).
-- Owner       : LIB_APX_USR; public synonym SPSS2220 + EXECUTE grants at the end of this file.
-- Status      : NOT COMPILED. Needs SELECT on SHPMTS_TRNFR_LETRS, SHPMTS_TRNFR_MFSTS, SHPMTS_TRNFR_ITEMS,
--               VSSL_BL_ITEMS, SD_PORTS (the grid queries of page 2220 also read VSSL_MFSTS, SHIPS, SHPG_AGNTS,
--               VSSL_CNTNRS, VSSL_BLS, BL_OWNERS through the parsing schema); SELECT on APEX_APPLICATION_PAGE_ITEMS.
-- History     : 2026-12-01 Claude Code 001 Initial migration (steps 02 - 04)
--               2026-12-01 Claude Code 002 WHEN_CREATE_RECORD: port of the user (P_CURR_PORT_CD), not 30
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS2220 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '002';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '002';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '002';

   FUNCTION PKG_VERSION
      RETURN VARCHAR2;

   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS2220';
   V_LAST_MODIFY_DT    VARCHAR2 (10) := '01-12-2026';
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
    -- APEX  : Process "P0_PAGE_PK CHECK" (Before Header, page 2220). P0_PAGE_PK = ROWID of the SHPMTS_TRNFR_LETRS row
    --         (URL-safe from page 222001, or set by EXECUTE-QUERY); anything else is cleared.
    PROCEDURE P0_PAGE_PK_CHECK (P_PAGE_PK IN OUT VARCHAR2);

    -- =========================================================================
    -- BLOCK TRNF_LTRS  (voyage header, query only)
    -- =========================================================================
    -- Source: item TRNF_LTRS.L_STL_SRCE_PORT_CD InitializeValue (30 in Forms; the user's port P_CURR_PORT_CD in APEX -
    --         user decision 2026-12-01, version 002) + PORT_NAME of that port (CGFK look-up).
    -- APEX  : Process "WHEN-CREATE-RECORD" (Before Header, page 2220, no voyage open).
    PROCEDURE WHEN_CREATE_RECORD (P_CURR_PORT_CD       IN     NUMBER,
                                  P_L_STL_SRCE_PORT_CD    OUT NUMBER,
                                  P_PORT_NAME             OUT VARCHAR2);

    -- Source: TRNF_LTRS.L_STL_SRCE_PORT_CD.WHEN-VALIDATE-ITEM (SD_PORTS PORT_STATUS = 1 else 18-200;
    --         CGFK$CHK_TRNF_LTRS_TV_SDP_FK 'رمز جمرك الاصدار غير صحيح'). Returns the error text (NULL = valid).
    -- APEX  : Validation "L_STL_SRCE_PORT_CD VALIDATION" (request EXECUTE_QUERY) and DA
    --         "L_STL_SRCE_PORT_CD WHEN-VALIDATE-ITEM" (FOS: SRCE_PORT_CD_VALIDATE_ITEM).
    FUNCTION L_STL_SRCE_PORT_CD_VALIDATION (P_L_STL_SRCE_PORT_CD IN NUMBER)
       RETURN VARCHAR2;

    -- Source: same trigger (the checks + SELECT PORT_NAME INTO :TRNF_LTRS.PORT_NAME).
    --         Full name L_STL_SRCE_PORT_CD_WHEN_VALIDATE_ITEM (> 30 bytes: WHEN_ dropped, item part shortened).
    PROCEDURE SRCE_PORT_CD_VALIDATE_ITEM (P_L_STL_SRCE_PORT_CD IN     NUMBER,
                                          P_PORT_NAME             OUT VARCHAR2);

    -- Source: TRNF_LTRS.L_STL_VYG_NBR.KEY-NEXT-ITEM (COUNT of the voyages of the port with the number:
    --         0 -> 18-550, 1 -> EXECUTE_QUERY (P_VYG_EXISTS = Y), > 1 -> CALL_VYG_LOV (P_VYG_EXISTS = M, page 222001)).
    -- APEX  : DA "L_STL_VYG_NBR KEY-NEXT-ITEM" (FOS, then Submit EXECUTE_QUERY / search dialog).
    PROCEDURE L_STL_VYG_NBR_KEY_NEXT_ITEM (P_L_STL_SRCE_PORT_CD IN     NUMBER,
                                           P_L_STL_VYG_NBR      IN     NUMBER,
                                           P_VYG_EXISTS            OUT VARCHAR2);

    -- Source: TRNF_LTRS.L_STL_VYG_NBR.KEY-NEXT-ITEM (VYG_COUNT = 1: :GLOBAL.PORT_CD / VYG_NBR, EXEC_QRY_NOW := 1,
    --         EXECUTE_QUERY) + TRNF_LTRS.PRE-QUERY (the globals become the query criteria).
    --         Returns the ROWID of the voyage (the new P0_PAGE_PK).
    -- APEX  : Process "EXECUTE-QUERY" (After Submit, request EXECUTE_QUERY).
    FUNCTION PRE_QUERY (P_L_STL_SRCE_PORT_CD IN NUMBER,
                        P_L_STL_VYG_NBR      IN NUMBER)
       RETURN VARCHAR2;

    -- Source: TRNF_LTRS.POST-QUERY (CGFK$QRY_TRNF_LTRS_TV_SDP_FK: PORT_NAME; not found -> 'رمز جمرك الاصدار غير صحيح').
    -- APEX  : Process "POST-QUERY" (Before Header, page 2220, voyage open).
    PROCEDURE POST_QUERY (P_L_STL_SRCE_PORT_CD IN     NUMBER,
                          P_PORT_NAME             OUT VARCHAR2);

    -- Source: blocks TRNF_LTRS / TRNFR_MFSTS / TRNFR_ITEMS Update Allowed = false; TOOLBAR.SAVE / KEY-F5 COMMIT and
    --         EXEC_FUNS('TRNFR_TO_LEFT') COMMIT_FORM have nothing to save (FRM-40401).
    -- APEX  : Process "PRE-UPDATE" (page 0 SAVE, function TRNFR_TO_LEFT).
    PROCEDURE PRE_UPDATE;

    -- Source: blocks TRNF_LTRS / TRNFR_MFSTS / TRNFR_ITEMS Delete Allowed = false (FRM-41049).
    -- APEX  : Process "PRE-DELETE" (page 0 DELETE).
    PROCEDURE PRE_DELETE;

    -- =========================================================================
    -- FUNCTIONS (side menu: PU ADJ_FUNS / EXEC_FUNS, TMPLT EXECUTE_FUNCTION)
    -- =========================================================================
    -- Source: PU ADJ_FUNS (CD20_BL_DLVRY, CD10_BL_ITEMS, CD5_BL_CNTNRS enabled when :TRNFR_ITEMS.BL_SEQ IS NOT NULL,
    --         CD5_BL_CNTNRS only when the BL has an item in a container; TRNFR_TO_LEFT not touched = always enabled).
    --         Returns the codes for the f345 list Page Functions.
    -- APEX  : Process "ADJ_FUNS" (Before Header) -> P2220_ADJ_FUNS. The BL part is checked by CALL_FUNCTION (the
    --         drawer is rendered with the page; the selected item row is known only when the function runs).
    FUNCTION ADJ_FUNS (P_PAGE_PK IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: PU EXEC_FUNS (CD5_BL_CNTNRS -> CALL_BL_CNTNRS_LOV, CD10_BL_ITEMS -> CALL_BL_ITEMS_LOV, CD20_BL_DLVRY ->
    --         CALL_BL_DLVRY_LOV with the keys of the current TRNFR_ITEMS row; TRNFR_TO_LEFT -> COMMIT_FORM).
    -- APEX  : DA "<code> EXECUTE-FUNCTION" (custom event of the drawer, FOS) returns P_CALL_URL (list dialog) and
    --         P_CALL_TARGET (DIALOG / SUBMIT = page submit with request SAVE).
    PROCEDURE CALL_FUNCTION (FUNCTION_CODE        IN     VARCHAR2,
                             P_PAGE_PK            IN     VARCHAR2,
                             P_TRNFR_ITEMS_ROW_ID IN     VARCHAR2,
                             APP_ID               IN     NUMBER,
                             P_CALL_URL              OUT VARCHAR2,
                             P_CALL_TARGET           OUT VARCHAR2);

    -- =========================================================================
    -- UI LOGIC (comments only, see the body)
    -- =========================================================================
END SPSS2220;
/
SHOW ERRORS

CREATE OR REPLACE PUBLIC SYNONYM SPSS2220 FOR LIB_APX_USR.SPSS2220;
GRANT EXECUTE ON LIB_APX_USR.SPSS2220 TO LIB_USR;
GRANT EXECUTE ON LIB_APX_USR.SPSS2220 TO SECURITY_DEFAULT;
GRANT EXECUTE ON LIB_APX_USR.SPSS2220 TO SECURITY_PROD;
GRANT EXECUTE ON LIB_APX_USR.SPSS2220 TO CUSTOMS;
