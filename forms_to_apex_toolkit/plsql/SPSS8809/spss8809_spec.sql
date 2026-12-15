-- =============================================================================
-- Package     : SPSS8809             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS8809.fmb (Oracle Forms 12c) - report parameter form of SPSS8809.rdf
--               "إحصائية بالمعاملات المفسوحة" (cleared import transactions per day of a Hijri period: containers,
--               without containers, cars, livestock - ACTIVITIES, DCLTN ...)
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS) built from f345
--               page 8809 (SPSS8809) - report page: no search page, no DML
-- Author      : Claude Code
-- Created     : 2026-12-15
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS (items in navigation order)
--               -> BLOCK TOOLBAR (PRINT) -> PROGRAM UNITS (PRINT_SPSS8809_ARD).
-- Report      : SPSS8809.rdf is the ARD package SPSS8809_ARD (plsql/SPSS8809, standard 13-c,
--               scripts/gen_ard_spss_reports.py). REP.Run_Product becomes PRINT_SPSS8809_ARD, which returns the ardpdf
--               link; the page opens it in a new tab (standard 13-b). Report page buttons: PRINT, CLEAR, BACK only.
-- Decisions   : (spec D1) KEY-F5 -> PU CHECK_VAL (SCREEN, END_DT + 1) and KEY-PRINT / KEY-F4 -> PU PRINT_CHECK_VAL
--               (PRINTER, without + 1): one page PRINT that follows CHECK_VAL (the + 1 runs in SPSS8809_ARD, whose
--               CF_dateFormula shows END_DT - 1); member named PRINT_CHECK_VAL as the report pages.
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P8809_<ITEM> -> P_<ITEM>; application items keep their name
--               (P_CURR_PORT_CD). Inside SQL a parameter is qualified with its member name.
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no COMMIT / ROLLBACK; no V('...').
-- Owner       : LIB_APX_USR; public synonym SPSS8809 + EXECUTE grants at the end of this file.
--               LIB_APX_USR needs direct grants: SELECT on SD_PORTS, SC_PORT_SETTING; EXECUTE on FORMS_APX.
-- Status      : NOT COMPILED.
-- History     : 2026-12-15 Claude Code 001 Initial migration (report = ARD package SPSS8809_ARD of 2026-12-06; the
--                          uncompiled draft spec of 2026-12-06 replaced - rollback/SPSS8809_draft_20261206,
--                          ARD_URL / ARD_DSNAME from SC_PORT_SETTING 999 / 99, as SPSS8110)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8809 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8809';
   V_LAST_MODIFY_DT    VARCHAR2 (10) := '15-12-2026';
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
    -- APEX  : page-load DA "PORT HIDE" (server condition) of P8809_PORT / P8809_PORT_NAME.
    FUNCTION PORT_IS_VISIBLE (P_CURR_PORT_CD IN VARCHAR2)
       RETURN BOOLEAN;

    -- =========================================================================
    -- BLOCK CALLING_PARAMETERS  (control block: report parameters)
    -- =========================================================================
    -- Source: PORT (List Item filled by PU PORTS: SELECT PORT_NAME, TO_CHAR(PORT_CD) FROM SD_PORTS)
    --         APEX: Popup LOV LOV_SD_PORTS (code + name as Additional Output, as SPSS8808 - spec D2); no member.
    -- Source: START_DT / END_DT WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE) -> DAs FORMS_APX.HIJRI_DATE_ERROR;
    --         both required by PU CHECK_VAL ('الرجاء تحديد تاريخ البداية والنهاية أولاً').
    -- Source: P_DCLTN_TYPE (List Item وارد / صادر, Visible No; CHECK_VAL always sends 0, the RDF ignores it) -> not
    --         converted (spec D3).

    -- =========================================================================
    -- BLOCK TOOLBAR  (PRINT -> page 0 button REPORT_PRINT)
    -- =========================================================================
    -- Source: PU CHECK_VAL (KEY-F5) / PU PRINT_CHECK_VAL (KEY-PRINT, KEY-F4) - spec D1:
    --   START_DT or END_DT empty -> 'الرجاء تحديد تاريخ البداية والنهاية أولاً'; no end >= start check in Forms;
    --   P_CURR_PORT_CD := :PORT (user port outside head office); V_COUNT := 1 (no count);
    --   REP.Run_Product(SPSS8809) with P_CURR_PORT_CD, START_DT, END_DT (+ 1 in the ARD), P_MODULE_NAME, P_REPORT_NO.
    -- APEX  : DA "REPORT_PRINT" (custom event of page 0): FOS, Items to Return P8809_REPORT_URL.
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
    -- Returns the ardpdf link of SPSS8809_ARD.ARD_SPSS8809 (standard 13-c), parameters in the order of
    -- plsql/SPSS8809/SPSS8809_ARD_spec.sql: 1 P_CURR_PORT_CD, 2 START_DT (YYYY-MM-MI), 3 END_DT (YYYY-MM-MI),
    -- 4 P_MODULE_NAME, 5 P_REPORT_NO.
    -- ARD_URL / ARD_DSNAME: SC_PORT_SETTING (SYSOBJ_ID 999, PORT_CD 99); missing -> error message.
    -- Not sent: DESTYPE, PARAMFORM, PRINTJOB, MAXIMIZE, ORACLE_SHUTDOWN (Reports options).
    FUNCTION PRINT_SPSS8809_ARD (p_curr_port_cd   IN VARCHAR2,
                                 p_start_dt       IN VARCHAR2,
                                 p_end_dt         IN VARCHAR2,
                                 p_module_name    IN VARCHAR2,
                                 p_report_no      IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only)
    -- =========================================================================
    -- APEX-DA: [Source: PU PORTS (POPULATE_LIST 'PORT')] -> Popup LOV P8809_PORT (LOV_SD_PORTS).
    -- APEX-DA: [Source: START_DT / END_DT KEY-LISTVAL / KEY-F4 (intrface calendars)] -> f345 Hijri picker.
    -- APEX-DA: [Source: WHEN-WINDOW-ACTIVATED, PRE-FORM, LOAD_ZATCA_LOGOS, block ZATCA_LOGOS] -> f345 shell.

END SPSS8809;
/
SHOW ERRORS

-- -----------------------------------------------------------------------------
-- Synonym and grants (run as a user allowed to create public synonyms / grant on LIB_APX_USR)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PUBLIC SYNONYM SPSS8809 FOR LIB_APX_USR.SPSS8809;

GRANT EXECUTE ON LIB_APX_USR.SPSS8809 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8809 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8809 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS8809 TO CUSTOMS;
