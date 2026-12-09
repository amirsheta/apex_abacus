-- =============================================================================
-- Package     : SPSS8194             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS8194.fmb (Oracle Forms 12c) - report parameter form of SPSS8194.rdf
--               (تقرير بالحاويات الواردة بالجمرك ولم تفسح: containers of import manifests not cleared, by link
--               state BL / declaration, VSSL_CNTNRS + VSSL_BL_ITEMS + SEA_DLVY_* + DECLARATIONS)
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS) built from f345
--               page 8190 (SPSS8194) - report page: no search page, no DML
-- Author      : Claude Code
-- Created     : 2026-12-09
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS (items in navigation order)
--               -> BLOCK TOOLBAR (PRINT) -> PROGRAM UNITS (PRINT_SPSS8194_ARD).
-- Report      : SPSS8194.rdf is the ARD package SPSS8194_ARD (plsql/SPSS8194, standard 13-c,
--               scripts/gen_ard_spss_reports.py). REP.Run_Product becomes PRINT_SPSS8194_ARD, which returns the ardpdf
--               link; the page opens it in a new tab (standard 13-b). Report page buttons: PRINT, CLEAR, BACK only.
-- Decisions   : (spec D1) KEY-F5 -> CHECK_VAL (SCREEN), KEY-PRINT / KEY-F4 -> PRINT_CHECK_VAL (PRINTER): the same
--               count, one page PRINT. Dates optional (OR :X IS NULL in Forms and RDF). No port filter (spec D3).
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P8190_<ITEM> -> P_<ITEM>; application items keep their name
--               (P_CURR_PORT_CD). Inside SQL a parameter is qualified with its member name. Hijri dates arrive as
--               text in FORMS_APX.HIJRI_DATE_FORMAT.
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no COMMIT / ROLLBACK; no V('...').
-- Owner       : LIB_APX_USR; public synonym SPSS8194 + EXECUTE grants at the end of this file.
--               LIB_APX_USR needs direct grants: SELECT on SD_PORTS, VSSL_CNTNRS, VSSL_BL_ITEMS, SEA_DLVY_ITEMS,
--               SEA_DLVY_ORDERS, DECLARATIONS, SHPG_AGNTS, SC_PORT_SETTING; EXECUTE on FORMS_APX.
-- Status      : NOT COMPILED.
-- History     : 2026-12-09 Claude Code 001 Initial migration (report = new ARD package SPSS8194_ARD 001,
--                          ARD_URL / ARD_DSNAME from SC_PORT_SETTING 999 / 99, as SPSS8110)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8194 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8194';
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
    -- FORM LEVEL
    -- =========================================================================
    -- Source: WHEN-NEW-FORM-INSTANCE (business part)
    --   :REPORT_NO := :PARAMETER.P_SYS_ID || '-' || :PARAMETER.P_REP_NO;   -> FORMS_APX.REPORT_NUMBER
    --   SELECT PORT_NAME INTO :PORT_TITLE FROM SD_PORTS WHERE PORT_CD = :PARAMETER.P_CURR_PORT_CD;  -> hero
    --   window / title / LOAD_ZATCA_LOGOS -> f345 shell.
    -- APEX  : Process "WHEN-NEW-FORM-INSTANCE" (Before Header).
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_REPORT_NO        OUT VARCHAR2,
                                      P_CURR_PORT_NAME   OUT VARCHAR2,
                                      P_MODULE_ID        IN  VARCHAR2,
                                      P_CURR_PORT_CD     IN  VARCHAR2);

    -- =========================================================================
    -- BLOCK TOOLBAR  (PRINT -> page 0 button REPORT_PRINT)
    -- =========================================================================
    -- Source: PU CHECK_VAL (KEY-F5, SCREEN) / PU PRINT_CHECK_VAL (KEY-PRINT, KEY-F4, PRINTER) - spec D1:
    --   P_STA_CD 1 -> containers with a BL item and no declaration, LE 2; 2 -> no BL item, LE 2; 4 -> all, LE 1;
    --   EXISTS on the RDF join (import manifest, container not cleared, period on NVL(DO_ISS_DT, MFST_DT));
    --   none -> 'لا توجد سجلات تحقق المطلوب'; else REP.Run_Product(SPSS8194) with P_CURR_PORT_CD, P_MODULE_NAME,
    --   P_REPORT_NO, P_STA_CD, LE, CG$P_START_DATE, CG$P_END_DATE.
    -- APEX  : DA "REPORT_PRINT" (custom event of page 0): FOS, Items to Return P8194_REPORT_URL.
    PROCEDURE PRINT_CHECK_VAL (P_STA_CD         IN  VARCHAR2,
                               P_START_DT       IN  VARCHAR2,
                               P_END_DT         IN  VARCHAR2,
                               P_REPORT_NO      IN  VARCHAR2,
                               P_HERO_TITLE     IN  VARCHAR2,
                               P_CURR_PORT_CD   IN  VARCHAR2,
                               P_REPORT_URL     OUT VARCHAR2);

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================
    -- Source: REP.Run_Product(REPORTS, :PARAMETER.P_REPORT_PATH || :PARAMETER.P_REPORT_FILE, ...)
    -- Returns the ardpdf link of SPSS8194_ARD.ARD_SPSS8194 (standard 13-c), parameters in the order of
    -- plsql/SPSS8194/SPSS8194_ARD_spec.sql: 1 P_CURR_PORT_CD, 2 START_DT 'YYYY-MM-MI', 3 END_DT 'YYYY-MM-MI',
    -- 4 P_STA_CD, 5 LE, 6 P_MODULE_NAME, 7 P_REPORT_NO. ARD_URL / ARD_DSNAME: SC_PORT_SETTING (SYSOBJ_ID 999,
    -- PORT_CD 99); missing -> error message. Not sent: DESTYPE, PARAMFORM, PRINTJOB, MAXIMIZE, ORACLE_SHUTDOWN.
    FUNCTION PRINT_SPSS8194_ARD (p_curr_port_cd  IN VARCHAR2,
                                 p_start_dt      IN VARCHAR2,
                                 p_end_dt        IN VARCHAR2,
                                 p_sta_cd        IN VARCHAR2,
                                 p_le            IN VARCHAR2,
                                 p_module_name   IN VARCHAR2,
                                 p_report_no     IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only)
    -- =========================================================================
    -- APEX-DA: [Source: P_STA_CD List Item (1 / 2 / 4, initial 4)] -> Select List P8194_P_STA_CD, inline STATIC2.
    -- APEX-DA: [Source: START_DT / END_DT Datetime items] -> Hijri text items, DA FORMS_APX.HIJRI_DATE_ERROR.
    -- APEX-DA: [Source: WHEN-WINDOW-ACTIVATED, PRE-FORM, LOAD_ZATCA_LOGOS, block ZATCA_LOGOS] -> f345 shell.

END SPSS8194;
/
SHOW ERRORS

-- -----------------------------------------------------------------------------
-- Synonym and grants (run as a user allowed to create public synonyms / grant on LIB_APX_USR)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PUBLIC SYNONYM SPSS8194 FOR LIB_APX_USR.SPSS8194;

GRANT EXECUTE ON LIB_APX_USR.SPSS8194 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8194 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8194 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS8194 TO CUSTOMS;
