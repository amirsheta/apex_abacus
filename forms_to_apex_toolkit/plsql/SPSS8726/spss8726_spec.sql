-- =============================================================================
-- Package     : SPSS8726             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS8726.fmb (Oracle Forms 12c) - report parameter form of SPSS8726.rdf
--               "إحصائية بالمعاملات المفسوحة" (containers of import manifests MFST_TYPE 2 of a Hijri
--               period with their BL items and cleared declarations - VSSL_CNTNRS, VSSL_BL_ITEMS, VSSL_BLS)
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS) built from f345
--               page 8726 (SPSS8726) - report page: no search page, no DML
-- Author      : Claude Code
-- Created     : 2026-12-16
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS (items in navigation order)
--               -> BLOCK TOOLBAR (PRINT) -> PROGRAM UNITS (PRINT_SPSS8726_ARD).
-- Report      : SPSS8726.rdf is the ARD package SPSS8726_ARD (plsql/SPSS8726, standard 13-c,
--               scripts/gen_ard_spss_reports.py). REP.Run_Product becomes PRINT_SPSS8726_ARD, which returns the ardpdf
--               link; the page opens it in a new tab (standard 13-b). Report page buttons: PRINT, CLEAR, BACK only.
-- Decisions   : (review D6) KEY-F5 -> PU CHECK_VAL (SCREEN) and KEY-PRINT / KEY-F4 -> PU PRINT_CHECK_VAL (PRINTER) send
--               the same parameters: one page PRINT; member named PRINT_CHECK_VAL as the report pages.
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P8726_<ITEM> -> P_<ITEM>; application items keep their name
--               (P_CURR_PORT_CD). Inside SQL a parameter is qualified with its member name.
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no COMMIT / ROLLBACK; no V('...').
-- Owner       : LIB_APX_USR; public synonym SPSS8726 + EXECUTE grants at the end of this file.
--               LIB_APX_USR needs direct grants: SELECT on SD_PORTS, SC_PORT_SETTING, VSSL_CNTNRS, VSSL_BL_ITEMS; EXECUTE on FORMS_APX.
-- Status      : NOT COMPILED.
-- History     : 2026-12-16 Claude Code 001 Initial migration (report = ARD package SPSS8726_ARD, new; ARD_URL /
--                          ARD_DSNAME from SC_PORT_SETTING 999 / 99, as SPSS8110)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8726 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8726';
   V_LAST_MODIFY_DT    VARCHAR2 (10) := '16-12-2026';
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
    --   PORTS;   (PU PORTS body is NULL: the form has no port item)
    --   window / title / LOAD_ZATCA_LOGOS -> f345 shell.
    -- APEX  : Process "WHEN-NEW-FORM-INSTANCE" (Before Header). P_CURR_PORT_NAME = :PORT_title (hero).
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_REPORT_NO        OUT VARCHAR2,
                                      P_CURR_PORT_NAME   OUT VARCHAR2,
                                      P_MODULE_ID        IN  VARCHAR2,
                                      P_CURR_PORT_CD     IN  VARCHAR2);

    -- =========================================================================
    -- BLOCK CALLING_PARAMETERS  (control block: report parameters)
    -- =========================================================================
    -- Source: START_DT / END_DT WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE) -> DAs FORMS_APX.HIJRI_DATE_ERROR;
    --         both required by PU CHECK_VAL ('الرجاء تحديد تاريخ البداية والنهاية أولاً').
    -- Source: P_DCLTN_TYPE: CHECK_VAL sends 0, the RDF has no such parameter -> not sent.

    -- =========================================================================
    -- BLOCK TOOLBAR  (PRINT -> page 0 button REPORT_PRINT)
    -- =========================================================================
    -- Source: PU CHECK_VAL (KEY-F5) / PU PRINT_CHECK_VAL (KEY-PRINT, KEY-F4) - review D6:
    --   START_DT or END_DT empty -> 'الرجاء تحديد تاريخ البداية والنهاية أولاً' (MESSAGE + FORM_TRIGGER_FAILURE);
    --   no end >= start check in Forms; SELECT COUNT(1) ... WHERE EXISTS (VSSL_CNTNRS x VSSL_BL_ITEMS, MFST_TYPE 2,
    --   MFST_DT BETWEEN :START_DT AND :END_DT) = 0 -> STR.DISPALERT('لا توجد سجلات تحقق المطلوب');
    --   REP.Run_Product(SPSS8726) with START_DT, END_DT, P_MODULE_NAME, P_REPORT_NO (no port - review D2).
    -- APEX  : DA "REPORT_PRINT" (custom event of page 0): FOS, Items to Return P8726_REPORT_URL.
    PROCEDURE PRINT_CHECK_VAL (P_START_DT       IN  VARCHAR2,
                               P_END_DT         IN  VARCHAR2,
                               P_REPORT_NO      IN  VARCHAR2,
                               P_HERO_TITLE     IN  VARCHAR2,
                               P_CURR_PORT_CD   IN  VARCHAR2,
                               P_REPORT_URL     OUT VARCHAR2);

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================
    -- Source: REP.Run_Product(REPORTS, :PARAMETER.P_REPORT_PATH || :PARAMETER.P_REPORT_FILE, ...)
    -- Returns the ardpdf link of SPSS8726_ARD.ARD_SPSS8726 (standard 13-c), parameters in the order of
    -- plsql/SPSS8726/SPSS8726_ARD_spec.sql: 1 P_CURR_PORT_CD (header name only), 2 START_DT (YYYY-MM-MI), 3 END_DT (YYYY-MM-MI),
    -- 4 P_MODULE_NAME, 5 P_REPORT_NO.
    -- ARD_URL / ARD_DSNAME: SC_PORT_SETTING (SYSOBJ_ID 999, PORT_CD 99); missing -> error message.
    -- Not sent: DESTYPE, PARAMFORM, PRINTJOB, MAXIMIZE, ORACLE_SHUTDOWN (Reports options).
    FUNCTION PRINT_SPSS8726_ARD (p_curr_port_cd   IN VARCHAR2,
                                 p_start_dt       IN VARCHAR2,
                                 p_end_dt         IN VARCHAR2,
                                 p_module_name    IN VARCHAR2,
                                 p_report_no      IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only)
    -- =========================================================================
    -- APEX-DA: [Source: START_DT / END_DT KEY-LISTVAL / KEY-F4 (intrface calendars)] -> f345 Hijri picker.
    -- APEX-DA: [Source: WHEN-WINDOW-ACTIVATED, PRE-FORM, LOAD_ZATCA_LOGOS, block ZATCA_LOGOS] -> f345 shell.

END SPSS8726;
/
SHOW ERRORS

-- -----------------------------------------------------------------------------
-- Synonym and grants (run as a user allowed to create public synonyms / grant on LIB_APX_USR)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PUBLIC SYNONYM SPSS8726 FOR LIB_APX_USR.SPSS8726;

GRANT EXECUTE ON LIB_APX_USR.SPSS8726 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8726 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8726 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS8726 TO CUSTOMS;
