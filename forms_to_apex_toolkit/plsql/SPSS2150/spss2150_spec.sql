-- =============================================================================
-- Package     : SPSS2150             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS2150.fmb (Oracle Forms 12c, Designer module SPSS2150, title SPSS2150_PROD) - container closing
--               requests (ملف طلبات اغلاق حاويات): the single-record block CNTNR_CLOSING (query + update only:
--               request status, request date, request / reject reasons) and the read-only documents of the request
--               CNTNR_CLOSING_DOC. Accepting a request closes the container (VSSL_CNTNRS.CNTNR_STA_CD = 2, container
--               movements); every update sends the answer to Tabadul (SEA_SHPMT.CNTNR_CLOSE_RESPONSE).
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS, built from f345)
--               page 2150 (SPSS2150: Form region CNTNR_CLOSING + read-only grid CNTNR_CLOSING_DOC),
--               search page 215001 (PU CALL_ISN_LOV)
-- Author      : Claude Code
-- Created     : 2026-11-30
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> f345 HELPERS -> BLOCK CNTNR_CLOSING (query, record, items, DML) -> BLOCK CNTNR_CLOSING_DOC
--               (docs/f345_reference_standard.md §10). No UI state, no session-state reads: every value comes in as a
--               parameter. The open request is P0_PAGE_PK (ROWID of CNTNR_CLOSING).
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P2150_<ITEM> -> P_<ITEM>; application items and IG columns keep
--               their names. Inside SQL a parameter is qualified with its member name.
-- Dates       : CNTNR_CLOSING_DT and MFST_DT are Hijri dates (CGSO$HDATE_ARB) shown as text in FORMS_APX.HIJRI_DATE_FORMAT.
-- Messages    : Forms literals verbatim (STR.DISPALERT texts).
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no qualified expressions (18c); no BOOLEAN in SQL;
--               no COMMIT / ROLLBACK (the page commits; the FORMS_DDL('commit') of UPD_VSSL_CNTNRS is not converted).
-- Owner       : LIB_APX_USR; public synonym SPSS2150 + EXECUTE grants at the end of this file.
-- Status      : NOT COMPILED. Needs SELECT / UPDATE on CNTNR_CLOSING, SELECT on CNTNR_CLOSING_DOC, SD_PORTS, REPS,
--               CG_REF_CODES, SELECT / UPDATE on VSSL_CNTNRS, EXECUTE on SEA_SHPMT and GNRL.
-- History     : 2026-11-30 Claude Code 001 Initial migration (steps 02 - 04)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS2150 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';

   FUNCTION PKG_VERSION
      RETURN VARCHAR2;

   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS2150';
   V_LAST_MODIFY_DT    VARCHAR2 (10) := '30-11-2026';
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
    -- APEX  : Process "P0_PAGE_PK CHECK" (Before Header, page 2150). P0_PAGE_PK = ROWID of the CNTNR_CLOSING row
    --         (URL-safe from page 215001); a key that is not a request is cleared (the block has no WHERE clause).
    PROCEDURE P0_PAGE_PK_CHECK (P_PAGE_PK IN OUT VARCHAR2);

    -- =========================================================================
    -- BLOCK CNTNR_CLOSING  (single record; Insert / Delete Allowed = false)
    -- =========================================================================
    -- Source: CNTNR_CLOSING.PORT_CD.WHEN-VALIDATE-ITEM (record not queried: PORT_NAME from SD_PORTS, not found -> NULL).
    -- APEX  : DA "PORT_CD WHEN-VALIDATE-ITEM" (FOS; the key is typed only while no request is open).
    PROCEDURE PORT_CD_WHEN_VALIDATE_ITEM (P_PORT_CD   IN     NUMBER,
                                          P_PORT_NAME    OUT VARCHAR2);

    -- Source: CNTNR_CLOSING.CNTNR_CLOSING_ISN.KEY-NEXT-ITEM (empty -> LOV CALL_ISN_LOV) and the Forms query by the
    --         typed key: 0 requests -> message, 1 -> EXECUTE_QUERY (P_REQUEST_EXISTS = Y), several (no port typed)
    --         -> the LOV CALL_ISN_LOV = search page 215001 (P_REQUEST_EXISTS = M).
    --         Full name CNTNR_CLOSING_ISN_WHEN_VALIDATE_ITEM (36 bytes): WHEN_ and the block part CNTNR_ dropped.
    -- APEX  : DA "CNTNR_CLOSING_ISN WHEN-VALIDATE-ITEM" (FOS, then Submit EXECUTE_QUERY / search dialog).
    PROCEDURE CLOSING_ISN_VALIDATE_ITEM (P_PORT_CD           IN     NUMBER,
                                         P_CNTNR_CLOSING_ISN IN     NUMBER,
                                         P_REQUEST_EXISTS       OUT VARCHAR2);

    -- Source: Forms EXECUTE_QUERY of block CNTNR_CLOSING with the typed PORT_CD / CNTNR_CLOSING_ISN (ENTER_QUERY
    --         criteria, block ORDER BY port_cd, cntnr_closing_isn: the first request). Returns its ROWID (P0_PAGE_PK).
    -- APEX  : Process "EXECUTE-QUERY" (After Submit, request EXECUTE_QUERY).
    FUNCTION PRE_QUERY (P_PORT_CD           IN NUMBER,
                        P_CNTNR_CLOSING_ISN IN NUMBER)
       RETURN VARCHAR2;

    -- Source: CNTNR_CLOSING.POST-QUERY: PORT_NAME (SD_PORTS), REP_NAME (REPS of the port), MFST_NBR / MFST_DT /
    --         MFST_TYPE of the last open manifest of the container (VSSL_CNTNRS NVL(CNTNR_STA_CD, 0) = 0, MFST_DT DESC).
    -- APEX  : Process "POST-QUERY" (Before Header, a request is open).
    PROCEDURE POST_QUERY (P_PORT_CD     IN     NUMBER,
                          P_REP_NBR     IN     NUMBER,
                          P_CNTNR_MRK   IN     VARCHAR2,
                          P_PORT_NAME      OUT VARCHAR2,
                          P_REP_NAME       OUT VARCHAR2,
                          P_MFST_NBR       OUT NUMBER,
                          P_MFST_DT        OUT VARCHAR2,
                          P_MFST_TYPE      OUT NUMBER);

    -- Source: PU DO_RECORD_UN_UPDATABLE (PRE-RECORD): CLOSING_REQ_STAT is updatable only while the stored request is
    --         معروض على الجمرك (1); no request open -> read only (Insert Allowed = false).
    -- APEX  : Read Only condition of P2150_CLOSING_REQ_STAT.
    FUNCTION CLOSING_REQ_STAT_IS_READ_ONLY (P_PAGE_PK IN VARCHAR2)
       RETURN BOOLEAN;

    -- Source: PU DO_RECORD_UN_UPDATABLE (PRE-RECORD): REQ_REASON as CLOSING_REQ_STAT.
    -- APEX  : Read Only condition of P2150_REQ_REASON.
    FUNCTION REQ_REASON_IS_READ_ONLY (P_PAGE_PK IN VARCHAR2)
       RETURN BOOLEAN;

    -- Source: PU DO_RECORD_UN_UPDATABLE (stored request accepted / rejected -> REQ_REJECT_REASON disabled; the
    --         UPD_REASON_FLAG exception is not converted) + PU DIS_ENA_REJECT_REASON (enabled only for status 3 - DA).
    -- APEX  : Read Only condition of P2150_REQ_REJECT_REASON; DA "CLOSING_REQ_STAT WHEN-LIST-CHANGED" locks / unlocks it.
    FUNCTION REQ_REJECT_REASON_IS_READ_ONLY (P_PAGE_PK IN VARCHAR2)
       RETURN BOOLEAN;

    -- Source: CNTNR_CLOSING.CNTNR_CLOSING_DT.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE). Returns the error text.
    -- APEX  : Validation "CNTNR_CLOSING_DT VALIDATION" (SAVE) and DA "CNTNR_CLOSING_DT WHEN-VALIDATE-ITEM" (FOS).
    FUNCTION CNTNR_CLOSING_DT_VALIDATION (P_CNTNR_CLOSING_DT IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: PU DIS_ENA_REJECT_REASON (REQ_REJECT_REASON Required for status 3) + PU UPD_VSSL_CNTNRS
    --         ('يجب إدخال سبب الرفض'). Returns the error text (NULL = valid).
    -- APEX  : Validation "REQ_REJECT_REASON VALIDATION" (SAVE).
    FUNCTION REQ_REJECT_REASON_VALIDATION (P_CLOSING_REQ_STAT  IN VARCHAR2,
                                           P_REQ_REJECT_REASON IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: block CNTNR_CLOSING Insert Allowed = false (the PRE-INSERT call of UPD_VSSL_CNTNRS is unreachable).
    -- APEX  : Process "PRE-INSERT" (After Submit, request CREATE): page 0 CREATE is refused.
    PROCEDURE PRE_INSERT;

    -- Source: CNTNR_CLOSING.PRE-UPDATE -> PU UPD_VSSL_CNTNRS (only when the record was changed, as Forms fires
    --         PRE-UPDATE for a changed record): status 3 needs a reject reason, any other status clears it; status 2
    --         (accepted) closes the container (VSSL_CNTNRS.CNTNR_STA_CD = 2) and, with the customs setting
    --         CNTNR_MOVMENT_DM364 = 1, adds its movements (SEA_SHPMT.CNTNR_MOVMENT). P_RECORD_CHANGED = Y / N.
    -- APEX  : Process "PRE-UPDATE" (After Submit, request SAVE, before "Process form").
    PROCEDURE PRE_UPDATE (P_PAGE_PK           IN     VARCHAR2,
                          P_CNTNR_CLOSING_DT  IN     VARCHAR2,
                          P_CLOSING_REQ_STAT  IN     VARCHAR2,
                          P_REQ_REASON        IN     VARCHAR2,
                          P_REQ_REJECT_REASON IN OUT VARCHAR2,
                          P_RECORD_CHANGED       OUT VARCHAR2);

    -- Source: CNTNR_CLOSING.PRE-UPDATE -> PU SEND_TO_TABADUL (SEA_SHPMT.CNTNR_CLOSE_RESPONSE: ACCEPTED / REJECTED and
    --         the reject reason of the saved request; success / failure alert, the save goes on).
    -- APEX  : Process "SEND_TO_TABADUL" (After Submit, request SAVE, after "Process form", when P2150_RECORD_CHANGED = Y).
    PROCEDURE SEND_TO_TABADUL (P_PAGE_PK IN VARCHAR2);

    -- Source: block CNTNR_CLOSING Delete Allowed = false.
    -- APEX  : Process "PRE-DELETE" (After Submit, request DELETE): page 0 DELETE is refused.
    PROCEDURE PRE_DELETE;

    -- =========================================================================
    -- BLOCK CNTNR_CLOSING_DOC  (5 rows, query only)
    -- =========================================================================
    -- Source: CNTNR_CLOSING_DOC.SHOW_DOC_BTN.WHEN-BUTTON-PRESSED -> PU OPEN_FROM_DOS: CG_REF_CODES CNTNR_CLOSE_PATH of
    --         the user's port || DOC_PATH, opened on the client with HOST('cmd /c ... start'). Returns that path as a
    --         file: URL (NULL when the setting or the path is missing). Called in the grid query (public, no BOOLEAN).
    -- APEX  : link column SHOW_DOC_BTN of the grid CNTNR_CLOSING_DOC (open question O1: browsers do not open file:
    --         links of an http page; a server download needs a database directory).
    FUNCTION DOCUMENT_URL (P_CURR_PORT_CD IN NUMBER,
                           DOC_PATH       IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- UI LOGIC (comments only, see the body)
    -- =========================================================================
END SPSS2150;
/
SHOW ERRORS

CREATE OR REPLACE PUBLIC SYNONYM SPSS2150 FOR LIB_APX_USR.SPSS2150;
GRANT EXECUTE ON LIB_APX_USR.SPSS2150 TO LIB_USR;
GRANT EXECUTE ON LIB_APX_USR.SPSS2150 TO SECURITY_DEFAULT;
GRANT EXECUTE ON LIB_APX_USR.SPSS2150 TO SECURITY_PROD;
GRANT EXECUTE ON LIB_APX_USR.SPSS2150 TO CUSTOMS;
