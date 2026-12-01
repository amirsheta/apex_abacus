-- =============================================================================
-- Package     : SPSS2151             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS2151.fmb (Oracle Forms 12c, Designer module SPSS2151) - container movements
--               (ملف حركة الحاويات الرئيسي): the query-only multi-record block CNTNRS_MOVMENTS (10 rows; Insert /
--               Update / Delete Allowed = false, ORDER BY CNTNR_MOV_ISN DESC, MOVING_TIME DESC). POST-QUERY reads the
--               port name of SD_PORTS (converted as a join in the grid query).
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS, built from f345)
--               page 2151 (SPSS2151: read-only Interactive Grid CNTNRS_MOVMENTS, Forms query mode = grid filters)
-- Author      : Claude Code
-- Created     : 2026-11-30
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> BLOCK CNTNRS_MOVMENTS (DML refused) (docs/f345_reference_standard.md §10).
--               The block has no other trigger with business code (MOVING_TIME.WHEN-VALIDATE-ITEM is commented out
--               in Forms, KEY-LISTVAL / KEY-NEXT-ITEM are LOV guards).
-- Parameters  : none (the members take no page item).
-- Messages    : APEX-only texts for the Forms FRM refusals (review at UAT).
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no BOOLEAN in SQL; no COMMIT / ROLLBACK.
-- Owner       : LIB_APX_USR; public synonym SPSS2151 + EXECUTE grants at the end of this file.
-- Status      : NOT COMPILED. Needs no table grant (the grid query runs in the parsing schema: SELECT on
--               CNTNRS_MOVMENTS and SD_PORTS).
-- History     : 2026-11-30 Claude Code 001 Initial migration (steps 02 - 04)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS2151 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';

   FUNCTION PKG_VERSION
      RETURN VARCHAR2;

   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS2151';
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
    -- BLOCK CNTNRS_MOVMENTS  (10 rows, query only)
    -- =========================================================================
    -- Source: block CNTNRS_MOVMENTS Insert Allowed = false (FRM-41050 / KEY-CREREC refused).
    -- APEX  : Process "PRE-INSERT" (After Submit, request CREATE): page 0 حفظ is refused.
    PROCEDURE PRE_INSERT;

    -- Source: block CNTNRS_MOVMENTS Update Allowed = false (every item Update Allowed = false).
    -- APEX  : Process "PRE-UPDATE" (After Submit, request SAVE): page 0 SAVE is refused.
    PROCEDURE PRE_UPDATE;

    -- Source: block CNTNRS_MOVMENTS Delete Allowed = false (FORM.KEY-DELREC, FRM-41049).
    -- APEX  : Process "PRE-DELETE" (After Submit, request DELETE): page 0 DELETE is refused.
    PROCEDURE PRE_DELETE;

    -- =========================================================================
    -- UI LOGIC (comments only, see the body)
    -- =========================================================================
END SPSS2151;
/
SHOW ERRORS

CREATE OR REPLACE PUBLIC SYNONYM SPSS2151 FOR LIB_APX_USR.SPSS2151;
GRANT EXECUTE ON LIB_APX_USR.SPSS2151 TO LIB_USR;
GRANT EXECUTE ON LIB_APX_USR.SPSS2151 TO SECURITY_DEFAULT;
GRANT EXECUTE ON LIB_APX_USR.SPSS2151 TO SECURITY_PROD;
GRANT EXECUTE ON LIB_APX_USR.SPSS2151 TO CUSTOMS;
