-- =============================================================================
-- Package     : SPSS3130             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS3130.fmb (Oracle Forms 12c, Designer module SPSS3130, function SPSS6100 "MAINTAIN OPEN AND
--               LEFT BILLS OF LADING", export manifests: block WHERE MFST_TYPE = 2) - the query-only manifest header
--               VSSL_MFSTS, the multi-record block VSSL_BLS (4 rows; BL_STA_CD and BL_CNTNRS_QTY updatable), the
--               read-only items BL_ITEMS of the current BL and the read-only entry totals ENTRS_SUM
--               (view BL_ITEM_ENTRS_SUM_VW) of the current item (Designer block synchronisation CGBS$, no Forms relation)
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS, built from f345)
--               page 3130 (SPSS3130: header Form region + editable grid VSSL_BLS + read-only grids BL_ITEMS, ENTRS_SUM),
--               search page 313001 (LOV form LOV_VSSL_MFSTS), list dialogs 9007 LOV_BL_CNTNRS (SPSS2120 export),
--               9009 LOV_VSSL_BL_ITEMS, 9010 LOV_BL_DLVRY (SPSS2130 export)
-- Author      : Claude Code
-- Created     : 2026-12-01
-- Version     : 003 (2026-12-02) MFST_NBR.KEY-LISTVAL / CALL_MFSTS_LOV = Popup LOV with Additional Outputs; PRE_QUERY
--               takes the chosen MFST_DT (001: cloned from SPSS2130 002, same Designer function SPSS6100)
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> f345 HELPERS -> FORM LEVEL -> BLOCK VSSL_MFSTS -> BLOCK VSSL_BLS -> FUNCTIONS
--               (docs/f345_reference_standard.md §10). No UI state, no session-state reads: every value comes in as a
--               parameter. The open manifest is P0_PAGE_PK (ROWID of VSSL_MFSTS).
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P3130_<ITEM> -> P_<ITEM>; the page item of a Forms parameter
--               P3130_P_<X> -> P_<X>; IG columns and application items keep their names.
--               Inside SQL a parameter is qualified with its member name.
-- Dates       : MFST_DT, ARRVL_DT, UNLD_DT, ENTRY_DT are Hijri dates (CGSO$HDATE_ARB) shown as text in
--               FORMS_APX.HIJRI_DATE_FORMAT.
-- Messages    : STR.DISPARBMSG(18, n) = FORMS_APX.DISPLAY_ARABIC_ERROR (CIC_AMSG table); Forms literals verbatim.
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no qualified expressions (18c); no BOOLEAN in SQL;
--               no COMMIT / ROLLBACK (the page commits).
-- Owner       : LIB_APX_USR; public synonym SPSS3130 + EXECUTE grants at the end of this file.
-- Status      : NOT COMPILED. Needs SELECT on VSSL_MFSTS, VSSL_BL_ITEMS, VSSL_CNTNRS, CNTNR_TYPES, PKG_TYPES, BL_OWNERS,
--               BL_ITEM_ENTRS_SUM_VW, SHPG_AGNTS, SHIPS, SD_PORTS; SELECT / UPDATE on VSSL_BLS; SELECT on
--               APEX_APPLICATION_PAGE_ITEMS (APEX view, public).
-- History     : 2026-12-01 Claude Code 001 Initial migration (steps 02 - 04)
--               2026-12-02 Claude Code 002 LOV form LOV_VSSL_MFSTS of MFST_NBR = Popup LOV P3130_MFST_NBR_PK (shared LOV
--               SPSS3130_MANIFEST_NUMBERS, R = number-Hijri date; :GLOBAL.MFST_NBR / MFST_DT = Additional Outputs);
--               PRE_QUERY gets P_MFST_DT (the chosen manifest, no second lookup). Previous: rollback/SPSS3130/v001/
--               2026-12-03 Claude Code 003 comments only (user: no _PK item, cascading LOV): MFST_NBR is the Popup LOV
--               itself (R = number, no manual entry, output MFST_DT, cascading parent PORT_CD, read-only when a
--               record is open); MFST_NBR_WHEN_VALIDATE_ITEM not called. Previous: rollback/SPSS3130/v002/
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS3130 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '003';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '003';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '003';

   FUNCTION PKG_VERSION
      RETURN VARCHAR2;

   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS3130';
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
    -- APEX  : Process "P0_PAGE_PK CHECK" (Before Header, page 3130). P0_PAGE_PK = ROWID of the VSSL_MFSTS row (URL-safe
    --         from page 313001 or PARAMETERS_ENTRY); a key the block WHERE clause would not query is cleared
    --         (block WHERE MFST_TYPE = 2).
    PROCEDURE P0_PAGE_PK_CHECK (P_PAGE_PK IN OUT VARCHAR2);

    -- =========================================================================
    -- FORM LEVEL
    -- =========================================================================
    -- Source: FORM.WHEN-NEW-FORM-INSTANCE (caller parameters P_MFST_PORT_CD / P_MFST_TYPE / P_MFST_NBR / P_MFST_DT all
    --         set -> EXECUTE_QUERY; block WHERE MFST_TYPE = 2). The application items are cleared after use.
    -- APEX  : Process "PARAMETERS ENTRY" (Before Header, page 3130, when :P_MFST_NBR IS NOT NULL).
    PROCEDURE PARAMETERS_ENTRY (P_MFST_PORT_CD IN OUT NUMBER,
                                P_MFST_NBR     IN OUT NUMBER,
                                P_MFST_DT      IN OUT VARCHAR2,
                                P_PAGE_PK      IN OUT VARCHAR2);

    -- Source: FORM.PRE-FORM (IF :PARAMETER.P_QUERY_ONLY = 1: every block QUERY_ONLY) + PU EXEC_FUNS
    --         (P_QUERY_ONLY = 1 -> TMPLT.DISABLE_ALL_FUNS). Returns 'Y' when the form is opened query only.
    -- APEX  : read-only condition of the grid columns, condition of the grid save, ADJ_FUNS / CALL_FUNCTION.
    FUNCTION IS_QUERY_ONLY (P_QUERY_ONLY IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- BLOCK VSSL_MFSTS  (header, query only)
    -- =========================================================================
    -- Source: FORM.WHEN-NEW-FORM-INSTANCE (:VSSL_MFSTS.MFST_TYPE := NVL(:PARAMETER.P_MFST_TYPE, 1), parameter default 2,
    --         block WHERE MFST_TYPE = 2 -> always 2) + VSSL_MFSTS.WHEN-NEW-RECORD-INSTANCE (PORT_CD := P_CURR_PORT_CD,
    --         PORT_NAME from SD_PORTS).
    -- APEX  : Process "WHEN-CREATE-RECORD" (Before Header, page 3130, no manifest open).
    PROCEDURE WHEN_CREATE_RECORD (P_CURR_PORT_CD IN     NUMBER,
                                  P_PORT_CD         OUT NUMBER,
                                  P_PORT_NAME       OUT VARCHAR2,
                                  P_MFST_TYPE       OUT NUMBER);

    -- Source: VSSL_MFSTS.PORT_CD.WHEN-VALIDATE-ITEM (SD_PORTS PORT_STATUS = 1 else 18-200; CGFK$CHK_VSSL_MFSTS_VM_SDP_FK
    --         'رمز الجمرك غير صحيح'). Returns the error text (NULL = valid).
    -- APEX  : Validation "PORT_CD VALIDATION" (request EXECUTE_QUERY) and DA "PORT_CD WHEN-VALIDATE-ITEM"
    --         (FOS: PORT_CD_WHEN_VALIDATE_ITEM).
    FUNCTION PORT_CD_VALIDATION (P_PORT_CD IN NUMBER)
       RETURN VARCHAR2;

    -- Source: VSSL_MFSTS.PORT_CD.WHEN-VALIDATE-ITEM (checks + PORT_NAME of CGFK$CHK_VSSL_MFSTS_VM_SDP_FK).
    PROCEDURE PORT_CD_WHEN_VALIDATE_ITEM (P_PORT_CD   IN     NUMBER,
                                          P_PORT_NAME    OUT VARCHAR2);

    -- Source: VSSL_MFSTS.MFST_NBR.KEY-NEXT-ITEM (COUNT of the manifests with the number: 0 -> 18-570,
    --         1 -> EXECUTE_QUERY (P_MFST_EXISTS = Y), > 1 -> CALL_MFSTS_LOV (P_MFST_EXISTS = M, CALL_MFSTS_LOV)).
    -- APEX  : not called since version 003 - the Popup LOV P3130_MFST_NBR has no manual entry (the number repeats), so
    --         the user always picks the manifest; kept for the Forms trace.
    PROCEDURE MFST_NBR_WHEN_VALIDATE_ITEM (P_PORT_CD     IN     NUMBER,
                                           P_MFST_TYPE   IN     NUMBER,
                                           P_MFST_NBR    IN     NUMBER,
                                           P_MFST_EXISTS    OUT VARCHAR2);

    -- Source: VSSL_MFSTS.MFST_NBR.KEY-NEXT-ITEM (V_COUNT = 1: MFST_DT of the manifest) / KEY-LISTVAL (:GLOBAL.MFST_DT
    --         of the LOV form = P_MFST_DT, Hijri text) + VSSL_MFSTS.PRE-QUERY (:VSSL_MFSTS.MFST_TYPE := 2) + block
    --         WHERE (MFST_TYPE = 2). Returns the ROWID of the manifest (the new P0_PAGE_PK).
    -- APEX  : Process "EXECUTE-QUERY" (After Submit, request EXECUTE_QUERY).
    FUNCTION PRE_QUERY (P_PORT_CD  IN NUMBER,
                        P_MFST_NBR IN NUMBER,
                        P_MFST_DT  IN VARCHAR2 DEFAULT NULL)
       RETURN VARCHAR2;

    -- Source: VSSL_MFSTS.POST-QUERY (CGFK$QRY_VSSL_MFSTS_VM_SHP_FK, _VM_SHAG_FK, _VM_SDP_FK look-ups).
    -- APEX  : Process "POST-QUERY" (Before Header, page 3130, manifest open).
    PROCEDURE POST_QUERY (P_PORT_CD         IN     NUMBER,
                          P_SHIP_CD2        IN     NUMBER,
                          P_SHPG_AGNT_NBR2  IN     NUMBER,
                          P_PORT_NAME          OUT VARCHAR2,
                          P_VSSL_ARBC_NAME2    OUT VARCHAR2,
                          P_AGNT_ARBC_NAME     OUT VARCHAR2);

    -- Source: block VSSL_MFSTS Delete Allowed = false (FRM-41049). APEX: Process "PRE-DELETE" (page 0 DELETE).
    PROCEDURE PRE_DELETE;

    -- =========================================================================
    -- BLOCK VSSL_BLS  (multi record, update only)
    -- =========================================================================
    -- Source: item VSSL_BLS.BL_CNTNRS_QTY (CGSO$NUMBER_MR, LowestAllowedValue -9999, HighestAllowedValue 9999).
    -- APEX  : grid row validation "VSSL_BLS BL_CNTNRS_QTY VALIDATION". Returns the error text (NULL = valid).
    FUNCTION BL_CNTNRS_QTY_VALIDATION (BL_CNTNRS_QTY IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: block VSSL_BLS DML (Insert / Delete Allowed = false; Designer column usages UPD: BL_STA_CD, BL_CNTNRS_QTY)
    --         = TOOLBAR.SAVE / FORM.KEY-F5 COMMIT and EXEC_FUNS('TRNFR_TO_LEFT') COMMIT_FORM; FORM.PRE-FORM
    --         P_QUERY_ONLY = 1 -> block QUERY_ONLY (nothing saved).
    -- APEX  : Process "VSSL_BLS - Save Interactive Grid Data" (NATIVE_IG_DML, PL/SQL Code, request SAVE):
    --           SPSS3130.VSSL_BLS_SAVE_ROW(APEX$ROW_STATUS => :APEX$ROW_STATUS, ROW_ID => :ROW_ID, ...);
    PROCEDURE VSSL_BLS_SAVE_ROW (APEX$ROW_STATUS IN VARCHAR2,
                                 ROW_ID          IN VARCHAR2,
                                 P_PAGE_PK       IN VARCHAR2,
                                 P_QUERY_ONLY    IN VARCHAR2,
                                 BL_STA_CD       IN NUMBER,
                                 BL_CNTNRS_QTY   IN NUMBER);

    -- =========================================================================
    -- FUNCTIONS (side menu: PU ADJ_FUNS / EXEC_FUNS, TMPLT EXECUTE_FUNCTION)
    -- =========================================================================
    -- Source: PU ADJ_FUNS (CD20_BL_DLVRY, CD10_BL_ITEMS, CD5_BL_CNTNRS enabled when :VSSL_BLS.BL_SEQ IS NOT NULL;
    --         TRNFR_TO_LEFT is not touched = always enabled) + PU EXEC_FUNS (P_QUERY_ONLY = 1 -> DISABLE_ALL_FUNS).
    --         Returns the codes for the f345 list Page Functions.
    -- APEX  : Process "ADJ_FUNS" (Before Header) -> P3130_ADJ_FUNS. The BL part is checked by CALL_FUNCTION.
    FUNCTION ADJ_FUNS (P_PAGE_PK    IN VARCHAR2,
                       P_QUERY_ONLY IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: PU EXEC_FUNS (P_QUERY_ONLY = 1 -> nothing; CD5_BL_CNTNRS -> CALL_BL_CNTNRS_LOV, CD10_BL_ITEMS ->
    --         CALL_BL_ITEMS_LOV, CD20_BL_DLVRY -> CALL_BL_DLVRY_LOV, TRNFR_TO_LEFT -> COMMIT_FORM + EXECUTE_QUERY of VSSL_BLS).
    -- APEX  : DA "<code> EXECUTE-FUNCTION" (custom event of the drawer, FOS) returns P_CALL_URL (list dialog) and
    --         P_CALL_TARGET (DIALOG / SUBMIT = page submit with request SAVE).
    PROCEDURE CALL_FUNCTION (FUNCTION_CODE IN     VARCHAR2,
                             P_PAGE_PK     IN     VARCHAR2,
                             P_QUERY_ONLY  IN     VARCHAR2,
                             P_BL_SEQ      IN     NUMBER,
                             APP_ID        IN     NUMBER,
                             P_CALL_URL       OUT VARCHAR2,
                             P_CALL_TARGET    OUT VARCHAR2);

    -- =========================================================================
    -- UI LOGIC (comments only, see the body)
    -- =========================================================================
END SPSS3130;
/
SHOW ERRORS

CREATE OR REPLACE PUBLIC SYNONYM SPSS3130 FOR LIB_APX_USR.SPSS3130;
GRANT EXECUTE ON LIB_APX_USR.SPSS3130 TO LIB_USR;
GRANT EXECUTE ON LIB_APX_USR.SPSS3130 TO SECURITY_DEFAULT;
GRANT EXECUTE ON LIB_APX_USR.SPSS3130 TO SECURITY_PROD;
GRANT EXECUTE ON LIB_APX_USR.SPSS3130 TO CUSTOMS;
