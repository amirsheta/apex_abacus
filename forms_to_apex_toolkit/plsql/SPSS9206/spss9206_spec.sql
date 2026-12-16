-- =============================================================================
-- Package     : SPSS9206             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS9206.fmb (Oracle Forms 12c) - report parameter form of SPSS9206.rdf: X-ray suspicion feedback
--               (suspected containers VSSL_CNTNR_INSPCTS action 1 result 2 also checked by live means 8 and
--               investigation 7) of the declarations of a Gregorian period (sent Hijri), port P_CURR_PORT_CD
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS) built from f345
--               page 9206 (SPSS9206) - report page: no search page, no DML
-- Author      : Claude Code
-- Created     : 2026-12-16
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS -> BLOCK TOOLBAR (PRINT) -> PROGRAM UNITS.
-- Report      : SPSS9206.rdf is the ARD package SPSS9206_ARD (plsql/SPSS9206, standard 13-c,
--               scripts/gen_ard_spss_reports.py). REP.Run_Product becomes PRINT_SPSS9206_ARD, which returns the
--               ardpdf link; the page opens it in a new tab (standard 13-b). Buttons: PRINT, CLEAR, BACK.
-- Decisions   : CHECK_VAL (KEY-F5, DESTYPE SCREEN) and PRINT_CHECK_VAL (KEY-F4, DESTYPE PRINTER) are the same (dates
--               required, V_COUNT := 1: no count): one member PRINT_CHECK_VAL. Gregorian page dates -> Hijri
--               (HIJDATE_DB.TO_HIJRI, as TO_HIJRI of WHEN-VALIDATE-ITEM / POST-CHANGE) for the report.
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P9206_<ITEM> -> P_<ITEM>; application items keep their name
--               (P_CURR_PORT_CD, P_GLOBAL_V_WS_ID = :PARAMETER.P_WS_ID). Inside SQL a parameter is qualified.
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no COMMIT / ROLLBACK; no V('...').
-- Owner       : LIB_APX_USR; public synonym SPSS9206 + EXECUTE grants at the end of this file.
--               LIB_APX_USR needs direct grants: SELECT on SD_PORTS; EXECUTE on FORMS_APX, HIJDATE_DB.
-- Status      : NOT COMPILED.
-- History     : 2026-12-16 Claude Code 001 Initial migration (report = new ARD package SPSS9206_ARD 001,
--                          ARD_URL / ARD_DSNAME from SC_PORT_SETTING 999 / 99, as SPSS8968)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS9206 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS9206';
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
    --   :REPORT_NO := :PARAMETER.P_SYS_ID || '-' || :PARAMETER.P_REP_NO;   -> FORMS_APX.REPORT_NUMBER
    --   :PORT_TITLE := SD_PORTS.PORT_NAME of P_CURR_PORT_CD
    --   GET_SET := GNRL.GET_CUSTOMS_SETTING('ALL_PORTS', 999): read and never used -> dropped (spec D5)
    -- APEX  : Process "WHEN-NEW-FORM-INSTANCE" (Before Header).
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_REPORT_NO        OUT VARCHAR2,
                                      P_CURR_PORT_NAME   OUT VARCHAR2,
                                      P_MODULE_ID        IN  VARCHAR2,
                                      P_CURR_PORT_CD     IN  VARCHAR2);

    -- =========================================================================
    -- BLOCK CALLING_PARAMETERS
    -- =========================================================================
    -- Source: START_G_DT / END_G_DT WHEN-VALIDATE-ITEM: wrong Gregorian date -> FORMS_APX.DATE_FORMAT_MESSAGE;
    --         END_G_DT (P_BOTH_REQUIRED = 'Y'): one date empty -> 'يجب ادخال التواريخ';
    --         both set and END < START -> 'تاريخ النهاية اصغر من تاريخ البدايه'. Returns the message (NULL = valid).
    -- APEX  : DA "START_G_DT / END_G_DT WHEN-VALIDATE-ITEM": FORMS_APX.CHECK_ERROR(DATE_VALIDATION(...)).
    FUNCTION DATE_VALIDATION (P_DATE            IN VARCHAR2,
                              P_START_G_DT      IN VARCHAR2,
                              P_END_G_DT        IN VARCHAR2,
                              P_BOTH_REQUIRED   IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- BLOCK TOOLBAR  (PRINT -> page 0 button REPORT_PRINT)
    -- =========================================================================
    -- Source: PU CHECK_VAL / PRINT_CHECK_VAL: dates empty -> 'يجب ادخال التواريخ'; V_COUNT := 1 (no count) ->
    --   SPSS9206.rdf with P_PORT_TYPE, P_CURR_PORT_CD, P_MODULE_NAME, P_REPORT_NO, START_DT / END_DT (Hijri
    --   TO_CHAR 'MI-MM-YYYY' of TO_HIJRI(START_G_DT / END_G_DT)). END < START checked again here.
    -- APEX  : DA "REPORT_PRINT" (custom event of page 0): FOS, Items to Return P9206_REPORT_URL.
    PROCEDURE PRINT_CHECK_VAL (P_START_G_DT     IN  VARCHAR2,
                               P_END_G_DT       IN  VARCHAR2,
                               P_CURR_PORT_CD   IN  VARCHAR2,
                               P_MODULE_NAME    IN  VARCHAR2,
                               P_REPORT_NO      IN  VARCHAR2,
                               P_REPORT_URL     OUT VARCHAR2);

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================
    -- Source: REP.Run_Product(REPORTS, :PARAMETER.P_REPORT_PATH || :PARAMETER.P_REPORT_FILE, ...)
    -- Returns the ardpdf link of SPSS9206_ARD.ARD_SPSS9206 (1 P_CURR_PORT_CD, 2 P_START_DT, 3 P_END_DT,
    -- 4 P_MODULE_NAME, 5 P_REPORT_NO). Hijri dates as 'YYYY-MM-MI'. P_PORT_TYPE is not used by the RDF: not sent.
    -- ARD_URL / ARD_DSNAME: SC_PORT_SETTING (999, 99). Not sent: DESTYPE, PARAMFORM, PRINTJOB, MAXIMIZE, ORACLE_SHUTDOWN.
    FUNCTION PRINT_SPSS9206_ARD (p_curr_port_cd   IN VARCHAR2,
                                 p_start_dt       IN VARCHAR2,
                                 p_end_dt         IN VARCHAR2,
                                 p_module_name    IN VARCHAR2,
                                 p_report_no      IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only)
    -- =========================================================================
    -- APEX-DA: [Source: START_G_DT / END_G_DT KEY-LISTVAL / KEY-F4 (Gregorian calendar)] -> Date Picker.
    -- APEX-DA: [Source: START_G_DT / END_G_DT POST-CHANGE (TO_HIJRI)] -> done in PRINT_CHECK_VAL.
    -- APEX-DA: [Source: WHEN-WINDOW-ACTIVATED, PRE-FORM, block ZATCA_LOGOS] -> f345 shell.

END SPSS9206;
/
SHOW ERRORS

-- -----------------------------------------------------------------------------
-- Synonym and grants (run as a user allowed to create public synonyms / grant on LIB_APX_USR)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PUBLIC SYNONYM SPSS9206 FOR LIB_APX_USR.SPSS9206;

GRANT EXECUTE ON LIB_APX_USR.SPSS9206 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS9206 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS9206 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS9206 TO CUSTOMS;
