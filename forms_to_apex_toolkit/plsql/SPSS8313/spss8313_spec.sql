-- =============================================================================
-- Package     : SPSS8313             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS8313.fmb (Oracle Forms 12c) - report parameter form of SPSS8313.rdf
--               (stored items of the storage area with a remaining balance up to a date, optional start date)
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS) built from f345
--               page 8313 (SPSS8313) - report page: no search page, no DML
-- Author      : Claude Code
-- Created     : 2026-12-10
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> FORM LEVEL -> BLOCK TOOLBAR (PRINT).
-- Report      : SPSS8313.rdf is the ARD package SPSS8313_ARD (plsql/SPSS8313, standard 13-c,
--               scripts/gen_ard_spss_reports.py). REP.Run_Product becomes the private ard_link, PRINT_CHECK_VAL returns
--               the ardpdf link; the page opens it in a new tab (standard 13-b). Report page buttons: PRINT, CLEAR, BACK.
-- Decisions   : (spec D1) KEY-F4 / KEY-F5 call PU CHECK_VAL (V_COUNT := 1: no count); PU PRINT_CHECK_VAL is not called.
--               (spec D2) END_DT required here (the RDF BETWEEN ... AND :END_DT prints nothing without it).
--               (spec D4) :P_DETAILS / :P_OWNER_NAME of CHECK_VAL are no form item: sent as '0' / empty.
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P8313_<ITEM> -> P_<ITEM>; application items keep their name
--               (P_CURR_PORT_CD). Hijri dates arrive as text.
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no COMMIT / ROLLBACK; no V('...').
-- Owner       : LIB_APX_USR; public synonym SPSS8313 + EXECUTE grants at the end of this file.
--               LIB_APX_USR needs direct grants: SELECT on SD_PORTS, SC_PORT_SETTING; EXECUTE on FORMS_APX.
-- Status      : NOT COMPILED.
-- History     : 2026-12-10 Claude Code 001 Initial migration (report = new ARD package SPSS8313_ARD 001)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8313 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8313';
   V_LAST_MODIFY_DT    VARCHAR2 (10) := '10-12-2026';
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
    -- FORM LEVEL
    -- =========================================================================
    -- Source: WHEN-NEW-FORM-INSTANCE (business part)
    --   :REPORT_NO := :parameter.p_sys_id || '-' || :parameter.p_rep_no;   -> FORMS_APX.REPORT_NUMBER
    --   SELECT port_name INTO :PORT_title FROM SD_PORTS WHERE PORT_CD = :parameter.P_CURR_PORT_CD;
    --   PORTS / GOODS_ORIGINS lists: items without canvas - not converted (spec D3).
    -- APEX  : Process "WHEN-NEW-FORM-INSTANCE" (Before Header).
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_REPORT_NO        OUT VARCHAR2,
                                      P_CURR_PORT_NAME   OUT VARCHAR2,
                                      P_MODULE_ID        IN  VARCHAR2,
                                      P_CURR_PORT_CD     IN  VARCHAR2);

    -- =========================================================================
    -- BLOCK TOOLBAR  (PRINT -> page 0 button REPORT_PRINT)
    -- =========================================================================
    -- Source: PU CHECK_VAL (KEY-F4 / KEY-F5) - spec D1: V_COUNT := 1 (no count), REP.Run_Product(SPSS8313) with
    --   START_DT / END_DT 'MI-MM-YYYY', P_DETAILS, P_OWNER_NAME, P_MODULE_NAME, P_CURR_PORT_CD, P_REPORT_NO
    --   (P_FINAL_TARIFF_CD / P_CHPT_CODE / P_IMPR_NBR: items without canvas, always empty - spec D3).
    --   CHECK_BOX475 = 0 -> START_DT NULL (WHEN-CHECKBOX-CHANGED). END_DT required (spec D2).
    -- APEX  : DA "REPORT_PRINT" (custom event of page 0): FOS, Items to Return P8313_REPORT_URL.
    PROCEDURE PRINT_CHECK_VAL (P_USE_START_DT     IN  VARCHAR2,
                               P_START_DT         IN  VARCHAR2,
                               P_END_DT           IN  VARCHAR2,
                               P_REPORT_NO        IN  VARCHAR2,
                               P_HERO_TITLE       IN  VARCHAR2,
                               P_CURR_PORT_CD     IN  VARCHAR2,
                               P_REPORT_URL       OUT VARCHAR2);

    -- =========================================================================
    -- UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only)
    -- =========================================================================
    -- APEX-DA: [Source: CHECK_BOX475.WHEN-CHECKBOX-CHANGED] -> DA show / hide P8313_START_DT + END_DT label.
    -- APEX-DA: [Source: START_DT / END_DT (Datetime items)] -> Hijri date items, DA FORMS_APX.HIJRI_DATE_ERROR.
    -- APEX-DA: [Source: WHEN-WINDOW-ACTIVATED, PRE-FORM, LOAD_ZATCA_LOGOS, block ZATCA_LOGOS] -> f345 shell.

END SPSS8313;
/
SHOW ERRORS

-- -----------------------------------------------------------------------------
-- Synonym and grants (run as a user allowed to create public synonyms / grant on LIB_APX_USR)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PUBLIC SYNONYM SPSS8313 FOR LIB_APX_USR.SPSS8313;

GRANT EXECUTE ON LIB_APX_USR.SPSS8313 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8313 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8313 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS8313 TO CUSTOMS;
