-- =============================================================================
-- Package     : SPSS7508             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS7508.fmb (Oracle Forms 12c, module SPSS_REASON) - manual inspection reasons: the block
--               MANUAL_INSPCT_RESONS (17 rows, insert / query only; key RESON_CD numbered by PRE-INSERT MAX + 1).
--               No side-menu function.
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS, built from f345)
--               page 7508 (Form region MANUAL_INSPCT_RESONS, insert only, one record per page), search page 750801
-- Author      : Claude Code
-- Created     : 2026-12-09
-- Version     : 001
-- Purpose     : Business logic of the form: VERSION -> f345 HELPERS -> BLOCK MANUAL_INSPCT_RESONS
--               (docs/f345_reference_standard.md §10). No session-state reads: every value comes in as a parameter.
--               The open station is P0_PAGE_PK (ROWID of MANUAL_INSPCT_RESONS).
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P7503_<ITEM> -> P_<ITEM>. Inside SQL qualified with the member name.
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no BOOLEAN in SQL; no COMMIT / ROLLBACK (the page commits).
-- Owner       : LIB_APX_USR; public synonym SPSS7508 + EXECUTE grants at the end of this file.
-- Status      : NOT COMPILED. Needs SELECT, INSERT on MANUAL_INSPCT_RESONS.
-- History     : 2026-12-09 Claude Code 001 Initial migration (steps 02 - 04)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS7508 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';

   FUNCTION PKG_VERSION
      RETURN VARCHAR2;

   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS7508';
   V_LAST_MODIFY_DT    VARCHAR2 (10) := '09-12-2026';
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
    -- Source: f345 P0_PAGE_PK (key = ROWID of MANUAL_INSPCT_RESONS; URL-safe ROWID of the search page 750801)
    -- APEX  : Process "P0_PAGE_PK CHECK" (Before Header)
    PROCEDURE P0_PAGE_PK_CHECK (P_PAGE_PK IN OUT VARCHAR2);

    -- Source: Forms keeps the inserted record current after COMMIT_FORM
    -- APEX  : Process "P0_PAGE_PK" (After Submit, request CREATE): ROWID of the inserted reason
    FUNCTION REASON_PAGE_PK (P_RESON_CD IN NUMBER)
       RETURN VARCHAR2;

    -- =========================================================================
    -- BLOCK MANUAL_INSPCT_RESONS
    -- =========================================================================
    -- Source: MANUAL_INSPCT_RESONS.PRE-INSERT (SELECT NVL(MAX(RESON_CD), 0) + 1 INTO :RESON_CD)
    -- APEX  : Process "PRE-INSERT" (After Submit, request CREATE, before "Process form")
    FUNCTION NEXT_REASON_CODE
       RETURN NUMBER;

    -- =========================================================================
    -- Forms objects without a member
    -- =========================================================================
    -- MANUAL_INSPCT_RESONS.ON-ERROR, PU CGTE$CHECK_CONSTRAINT_VIO -> Text Messages MIR_PK, MIR_DSDR_FK
    -- CGDV$POPULATE_DYNAMIC_LISTS (CG_REF_CODES REC_STATUS) -> shared LOV LOV_REC_STATUS (SPSS1100)
    -- KEY-LISTVAL Designer guards, KEY-F9, PU EXEC_FUNS / ADJ_FUNS (NULL), template units -> dropped
END SPSS7508;
/
SHOW ERRORS

CREATE OR REPLACE PUBLIC SYNONYM SPSS7508 FOR LIB_APX_USR.SPSS7508;
GRANT EXECUTE ON LIB_APX_USR.SPSS7508 TO LIB_USR;
GRANT EXECUTE ON LIB_APX_USR.SPSS7508 TO SECURITY_DEFAULT;
GRANT EXECUTE ON LIB_APX_USR.SPSS7508 TO SECURITY_PROD;
GRANT EXECUTE ON LIB_APX_USR.SPSS7508 TO CUSTOMS;
