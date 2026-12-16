-- =============================================================================
-- Package     : SPSS8814             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS8814.fmb (Oracle Forms 12c) - report parameter form of SPSS8814.rdf
--               "إحصائية بالمعاملات المفسوحة" (cleared containers and weight per gate and clearance day of a Hijri
--               period - DCLTN_GATE_TRANS, SEA_DLVY_ORDERS / ITEMS, VSSL_BL_ITEMS, PORT_GATES)
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS) built from f345
--               page 8814 (SPSS8814) - report page: no search page, no DML
-- Author      : Claude Code
-- Created     : 2026-12-16
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS (items in navigation order)
--               -> BLOCK TOOLBAR (PRINT) -> PROGRAM UNITS (PRINT_SPSS8814_ARD).
-- Report      : SPSS8814.rdf is the ARD package SPSS8814_ARD (plsql/SPSS8814, standard 13-c,
--               scripts/gen_ard_spss_reports.py). REP.Run_Product becomes PRINT_SPSS8814_ARD, which returns the ardpdf
--               link; the page opens it in a new tab (standard 13-b). Report page buttons: PRINT, CLEAR, BACK only.
-- Decisions   : (spec D1) KEY-F5 -> PU CHECK_VAL (SCREEN) and KEY-PRINT / KEY-F4 -> PU PRINT_CHECK_VAL (PRINTER) send
--               the same parameters: one page PRINT; member named PRINT_CHECK_VAL as the report pages.
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P8814_<ITEM> -> P_<ITEM>; application items keep their name
--               (P_CURR_PORT_CD). Inside SQL a parameter is qualified with its member name.
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no COMMIT / ROLLBACK; no V('...').
-- Owner       : LIB_APX_USR; public synonym SPSS8814 + EXECUTE grants at the end of this file.
--               LIB_APX_USR needs direct grants: SELECT on SD_PORTS, SC_PORT_SETTING; EXECUTE on FORMS_APX.
-- Status      : NOT COMPILED.
-- History     : 2026-12-16 Claude Code 001 Initial migration (report = ARD package SPSS8814_ARD, new; ARD_URL /
--                          ARD_DSNAME from SC_PORT_SETTING 999 / 99, as SPSS8110)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8814 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8814';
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
    --   SELECT port_name INTO :PORT_title FROM SD_PORTS WHERE PORT_CD = :parameter.P_CURR_PORT_CD; PORTS;
    --   :port := TO_CHAR(:parameter.P_CURR_PORT_CD);   (also CALLING_PARAMETERS.WHEN-CREATE-RECORD)
    --   IF :parameter.P_CURR_PORT_CD <> 99 THEN NEXT_ITEM; SET_ITEM_PROPERTY('port', VISIBLE, FALSE); END IF;
    --   window / title / LOAD_ZATCA_LOGOS -> f345 shell.
    -- APEX  : Process "WHEN-NEW-FORM-INSTANCE" (Before Header). P_PORT = the user port (head office too: 99, as
    --         :port := P_CURR_PORT_CD), P_CURR_PORT_NAME = :PORT_title (hero).
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_REPORT_NO        OUT VARCHAR2,
                                      P_PORT             OUT VARCHAR2,
                                      P_PORT_NAME        OUT VARCHAR2,
                                      P_CURR_PORT_NAME   OUT VARCHAR2,
                                      P_MODULE_ID        IN  VARCHAR2,
                                      P_CURR_PORT_CD     IN  VARCHAR2);

    -- Source: WHEN-NEW-FORM-INSTANCE: P_CURR_PORT_CD <> 99 -> item PORT invisible
    -- APEX  : page-load DA "PORT HIDE" (server condition) of P8814_PORT / P8814_PORT_NAME.
    FUNCTION PORT_IS_VISIBLE (P_CURR_PORT_CD IN VARCHAR2)
       RETURN BOOLEAN;

    -- =========================================================================
    -- BLOCK CALLING_PARAMETERS  (control block: report parameters)
    -- =========================================================================
    -- Source: PORT (List Item filled by PU PORTS: SELECT PORT_NAME, TO_CHAR(PORT_CD) FROM SD_PORTS)
    --         APEX: Popup LOV LOV_SD_PORTS (code + name as Additional Output, as SPSS8809 - spec D2); no member.
    -- Source: START_DT / END_DT WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE) -> DAs FORMS_APX.HIJRI_DATE_ERROR;
    --         both required by PU CHECK_VAL ('الرجاء تحديد تاريخ البداية والنهاية أولاً').
    -- Source: P_DCLTN_TYPE (List Item وارد / صادر, Visible No; CHECK_VAL always sends 0, the RDF ignores it) -> not
    --         converted (spec D3).

    -- =========================================================================
    -- BLOCK TOOLBAR  (PRINT -> page 0 button REPORT_PRINT)
    -- =========================================================================
    -- Source: PU CHECK_VAL (KEY-F5) / PU PRINT_CHECK_VAL (KEY-PRINT, KEY-F4) - spec D1:
    --   START_DT or END_DT empty -> 'الرجاء تحديد تاريخ البداية والنهاية أولاً'; no end >= start check in Forms;
    --   P_PORT_CD := :PORT (user port outside head office); V_COUNT = EXISTS DCLTN_GATE_TRANS of the port in the
    --   period, 0 -> message (Forms: silent, spec D5);
    --   REP.Run_Product(SPSS8814) with P_CURR_PORT_CD, START_DT, END_DT, P_MODULE_NAME, P_REPORT_NO.
    -- APEX  : DA "REPORT_PRINT" (custom event of page 0): FOS, Items to Return P8814_REPORT_URL.
    PROCEDURE PRINT_CHECK_VAL (P_PORT           IN  VARCHAR2,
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
    -- Returns the ardpdf link of SPSS8814_ARD.ARD_SPSS8814 (standard 13-c), parameters in the order of
    -- plsql/SPSS8814/SPSS8814_ARD_spec.sql: 1 P_CURR_PORT_CD, 2 START_DT (YYYY-MM-MI), 3 END_DT (YYYY-MM-MI),
    -- 4 P_MODULE_NAME, 5 P_REPORT_NO.
    -- ARD_URL / ARD_DSNAME: SC_PORT_SETTING (SYSOBJ_ID 999, PORT_CD 99); missing -> error message.
    -- Not sent: DESTYPE, PARAMFORM, PRINTJOB, MAXIMIZE, ORACLE_SHUTDOWN (Reports options).
    FUNCTION PRINT_SPSS8814_ARD (p_port_cd        IN VARCHAR2,
                                 p_start_dt       IN VARCHAR2,
                                 p_end_dt         IN VARCHAR2,
                                 p_module_name    IN VARCHAR2,
                                 p_report_no      IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only)
    -- =========================================================================
    -- APEX-DA: [Source: PU PORTS (POPULATE_LIST 'PORT')] -> Popup LOV P8814_PORT (LOV_SD_PORTS).
    -- APEX-DA: [Source: START_DT / END_DT KEY-LISTVAL / KEY-F4 (intrface calendars)] -> f345 Hijri picker.
    -- APEX-DA: [Source: WHEN-WINDOW-ACTIVATED, PRE-FORM, LOAD_ZATCA_LOGOS, block ZATCA_LOGOS] -> f345 shell.

END SPSS8814;
/
SHOW ERRORS

-- -----------------------------------------------------------------------------
-- Synonym and grants (run as a user allowed to create public synonyms / grant on LIB_APX_USR)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PUBLIC SYNONYM SPSS8814 FOR LIB_APX_USR.SPSS8814;

GRANT EXECUTE ON LIB_APX_USR.SPSS8814 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8814 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8814 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS8814 TO CUSTOMS;
