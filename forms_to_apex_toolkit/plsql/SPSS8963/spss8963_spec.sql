-- =============================================================================
-- Package     : SPSS8963             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS8963.fmb (Oracle Forms 12c) - report parameter form of SPSS8963.rdf: number of containers
--               inspected by the X-ray device (VSSL_CNTNR_INSPCTS action 1) per day of a Hijri period, port (header
--               name only)
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS) built from f345
--               page 8963 (SPSS8963) - report page: no search page, no DML
-- Author      : Claude Code
-- Created     : 2026-12-16
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS -> BLOCK TOOLBAR (PRINT) -> PROGRAM UNITS.
-- Report      : SPSS8963.rdf is the ARD package SPSS8963_ARD (plsql/SPSS8963, standard 13-c,
--               scripts/gen_ard_spss_reports.py). REP.Run_Product becomes PRINT_SPSS8963_ARD, which returns the
--               ardpdf link; the page opens it in a new tab (standard 13-b). Buttons: PRINT, CLEAR, BACK.
-- Decisions   : CHECK_VAL (KEY-F5, EXISTS, DESTYPE SCREEN) and PRINT_CHECK_VAL (KEY-PRINT / KEY-F4, COUNT, DESTYPE
--               PRINTER) give the same answer: one member PRINT_CHECK_VAL with the EXISTS check (no port filter, as
--               the Forms text and the RDF Q_1 - spec D1).
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P8963_<ITEM> -> P_<ITEM>; application items keep their name
--               (P_CURR_PORT_CD). Inside SQL a parameter is qualified with its member name.
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no COMMIT / ROLLBACK; no V('...').
-- Owner       : LIB_APX_USR; public synonym SPSS8963 + EXECUTE grants at the end of this file.
--               LIB_APX_USR needs direct grants: SELECT on SD_PORTS, VSSL_CNTNR_INSPCTS; EXECUTE on FORMS_APX.
-- Status      : NOT COMPILED.
-- History     : 2026-12-16 Claude Code 001 Initial migration (report = new ARD package SPSS8963_ARD 001,
--                          ARD_URL / ARD_DSNAME from SC_PORT_SETTING 999 / 99, as SPSS8960)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8963 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8963';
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
    --   P_CURR_PORT_CD != 99 -> :P_CURR_PORT_NAME := SD_PORTS.PORT_NAME, :P_PORT_CD := P_CURR_PORT_CD
    --   (Forms leaves P_PORT_NAME empty; here it gets the same name - spec D2). :GLOBAL.ADD_PAR := 0 (unused).
    -- APEX  : Process "WHEN-NEW-FORM-INSTANCE" (Before Header).
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_REPORT_NO        OUT VARCHAR2,
                                      P_PORT_CD          OUT VARCHAR2,
                                      P_PORT_NAME        OUT VARCHAR2,
                                      P_CURR_PORT_NAME   OUT VARCHAR2,
                                      P_MODULE_ID        IN  VARCHAR2,
                                      P_CURR_PORT_CD     IN  VARCHAR2);

    -- =========================================================================
    -- BLOCK CALLING_PARAMETERS
    -- =========================================================================
    -- Source: CALLING_PARAMETERS.P_PORT_CD.KEY-LISTVAL / P_LOV_PORT (REP_LOV_SD_PORTS) + WHEN-VALIDATE-ITEM
    --         -> Popup LOV LOV_SD_PORTS, PORT_NAME = Additional Output (no member).
    -- Source: CALLING_PARAMETERS.START_DT / END_DT.WHEN-VALIDATE-ITEM: HIJDATE.VALID_HIJ_DATE (wrong Hijri date ->
    --         FORMS_APX.HIJRI_DATE_ERROR) and END_DT < START_DT -> STR.DispArbMsg(1, 50)
    --         'لابد أن يكون تاريخ النهاية اكبر اويساوى تاريخ البداية'. Returns the message (NULL = valid).
    -- APEX  : DA "START_DT / END_DT WHEN-VALIDATE-ITEM": FORMS_APX.CHECK_ERROR(DATE_VALIDATION(...)).
    FUNCTION DATE_VALIDATION (P_DATE IN VARCHAR2, P_START_DT IN VARCHAR2, P_END_DT IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- BLOCK TOOLBAR  (PRINT -> page 0 button REPORT_PRINT)
    -- =========================================================================
    -- Source: PU CHECK_VAL / PRINT_CHECK_VAL:
    --   START_DT or END_DT empty -> STR.DispArbMsg(1, 90); END_DT < START_DT ->
    --   'لابد أن يكون تاريخ النهاية اكبر اويساوى تاريخ البداية'; no VSSL_CNTNR_INSPCTS row (INSPCT_ACTN_CD 1,
    --   INSPCT_ACTN_DATE BETWEEN START_DT AND END_DT) -> 'لا يوجد سجلات تحقق المطلوب'; else SPSS8963.rdf with
    --   P_MODULE_NAME, P_CURR_PORT_CD (:P_PORT_CD), START_DT / END_DT (MI-MM-YYYY Hijri), P_REPORT_NO.
    -- APEX  : DA "REPORT_PRINT" (custom event of page 0): FOS, Items to Return P8963_REPORT_URL.
    PROCEDURE PRINT_CHECK_VAL (P_PORT_CD        IN  VARCHAR2,
                               P_START_DT       IN  VARCHAR2,
                               P_END_DT         IN  VARCHAR2,
                               P_MODULE_NAME    IN  VARCHAR2,
                               P_REPORT_NO      IN  VARCHAR2,
                               P_REPORT_URL     OUT VARCHAR2);

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================
    -- Source: REP.Run_Product(REPORTS, :PARAMETER.P_REPORT_PATH || :PARAMETER.P_REPORT_FILE, ...)
    -- Returns the ardpdf link of SPSS8963_ARD.ARD_SPSS8963 (1 P_CURR_PORT_CD, 2 START_DT, 3 END_DT, 4 P_MODULE_NAME,
    -- 5 P_REPORT_NO). Hijri dates as 'YYYY-MM-MI' (converted by the ARD BeforeReport). ARD_URL / ARD_DSNAME: SC_PORT_SETTING (999, 99).
    -- Not sent: DESTYPE, PARAMFORM, PRINTJOB, MAXIMIZE, ORACLE_SHUTDOWN (Reports options).
    FUNCTION PRINT_SPSS8963_ARD (p_curr_port_cd   IN VARCHAR2,
                                 p_start_dt       IN VARCHAR2,
                                 p_end_dt         IN VARCHAR2,
                                 p_module_name    IN VARCHAR2,
                                 p_report_no      IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only)
    -- =========================================================================
    -- APEX-DA: [Source: START_DT / END_DT KEY-LISTVAL / KEY-F4 (Hijri calendar / date converter)] -> Hijri Text Field (rule 3m).
    -- APEX-DA: [Source: WHEN-WINDOW-ACTIVATED, PRE-FORM, block ZATCA_LOGOS] -> f345 shell.

END SPSS8963;
/
SHOW ERRORS

-- -----------------------------------------------------------------------------
-- Synonym and grants (run as a user allowed to create public synonyms / grant on LIB_APX_USR)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PUBLIC SYNONYM SPSS8963 FOR LIB_APX_USR.SPSS8963;

GRANT EXECUTE ON LIB_APX_USR.SPSS8963 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8963 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8963 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS8963 TO CUSTOMS;
