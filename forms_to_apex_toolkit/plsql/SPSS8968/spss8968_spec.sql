-- =============================================================================
-- Package     : SPSS8968             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS8968.fmb (Oracle Forms 12c) - report parameter form of SPSS8968.rdf: containers of a
--               declaration re-inspected by the X-ray (VSSL_CNTNR_INSPCTS action 1, result 4, reason 2) in a Hijri
--               inspection period, optional manifest number, stations of the X-ray building of the work station
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS) built from f345
--               page 8968 (SPSS8968) - report page: no search page, no DML
-- Author      : Claude Code
-- Created     : 2026-12-16
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS -> BLOCK TOOLBAR (PRINT) -> PROGRAM UNITS.
-- Report      : SPSS8968.rdf is the ARD package SPSS8968_ARD (plsql/SPSS8968, standard 13-c,
--               scripts/gen_ard_spss_reports.py). REP.Run_Product becomes PRINT_SPSS8968_ARD, which returns the
--               ardpdf link; the page opens it in a new tab (standard 13-b). Buttons: PRINT, CLEAR, BACK.
-- Decisions   : CHECK_VAL (KEY-F5, DESTYPE SCREEN) and PRINT_CHECK_VAL (KEY-F4, DESTYPE PRINTER) run the same COUNT:
--               one member PRINT_CHECK_VAL. The Forms count has no "last action" filter of Q_1 (kept verbatim).
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P8968_<ITEM> -> P_<ITEM>; application items keep their name
--               (P_CURR_PORT_CD, P_GLOBAL_V_WS_ID = :PARAMETER.P_WS_ID). Inside SQL a parameter is qualified.
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no COMMIT / ROLLBACK; no V('...').
-- Owner       : LIB_APX_USR; public synonym SPSS8968 + EXECUTE grants at the end of this file.
--               LIB_APX_USR needs direct grants: SELECT on SD_PORTS, VSSL_CNTNR_INSPCTS, VSSL_CNTNRS, VSSL_BL_ITEMS,
--               SEA_DLVY_ITEMS, SEA_DLVY_ORDERS, XRAY_CNTNR_INSPCTS, XRAY_CUSTOMS_STATIONS; EXECUTE on FORMS_APX,
--               HIJDATE_DB.
-- Status      : NOT COMPILED.
-- History     : 2026-12-16 Claude Code 001 Initial migration (report = new ARD package SPSS8968_ARD 001,
--                          ARD_URL / ARD_DSNAME from SC_PORT_SETTING 999 / 99, as SPSS8963)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8968 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8968';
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
    --   :FROM_INSPCT_DATE := Hijri today - 30 days; :TO_INSPCT_DATE := Hijri today (only while empty here)
    -- APEX  : Process "WHEN-NEW-FORM-INSTANCE" (Before Header).
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_REPORT_NO          OUT    VARCHAR2,
                                      P_FROM_INSPCT_DATE   IN OUT VARCHAR2,
                                      P_TO_INSPCT_DATE     IN OUT VARCHAR2,
                                      P_CURR_PORT_NAME     OUT    VARCHAR2,
                                      P_MODULE_ID          IN     VARCHAR2,
                                      P_CURR_PORT_CD       IN     VARCHAR2);

    -- =========================================================================
    -- BLOCK CALLING_PARAMETERS
    -- =========================================================================
    -- Source: FROM_INSPCT_DATE / TO_INSPCT_DATE (Date items: Forms refuses a wrong date). Added: TO < FROM ->
    --         'لابد أن يكون تاريخ النهاية اكبر اويساوى تاريخ البداية' (spec D4). Returns the message (NULL = valid).
    -- APEX  : DA "FROM_INSPCT_DATE / TO_INSPCT_DATE VALIDATE": FORMS_APX.CHECK_ERROR(DATE_VALIDATION(...)).
    FUNCTION DATE_VALIDATION (P_DATE IN VARCHAR2, P_START_DT IN VARCHAR2, P_END_DT IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- BLOCK TOOLBAR  (PRINT -> page 0 button REPORT_PRINT)
    -- =========================================================================
    -- Source: PU CHECK_VAL / PRINT_CHECK_VAL: COUNT of the Q_1 joins (port P_CURR_PORT_CD, station building of
    --   P_WS_ID, declaration, action 1 / result 4 / reason 2, INSPCT_ACTN_DATE in the period, MFST_NBR optional);
    --   0 -> STR.DispArbMsg(1, 100); else SPSS8968.rdf with P_MODULE_NAME, P_REPORT_NO, P_CURR_PORT_CD, P_MFST_NBR,
    --   P_FROM_INSPCT_DATE, P_TO_INSPCT_DATE, P_WS_ID. Required dates (Forms Required = Yes) -> DispArbMsg(1, 90).
    -- APEX  : DA "REPORT_PRINT" (custom event of page 0): FOS, Items to Return P8968_REPORT_URL.
    PROCEDURE PRINT_CHECK_VAL (P_MFST_NBR          IN  VARCHAR2,
                               P_FROM_INSPCT_DATE  IN  VARCHAR2,
                               P_TO_INSPCT_DATE    IN  VARCHAR2,
                               P_CURR_PORT_CD      IN  VARCHAR2,
                               P_GLOBAL_V_WS_ID    IN  VARCHAR2,
                               P_MODULE_NAME       IN  VARCHAR2,
                               P_REPORT_NO         IN  VARCHAR2,
                               P_REPORT_URL        OUT VARCHAR2);

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================
    -- Source: REP.Run_Product(REPORTS, :PARAMETER.P_REPORT_PATH || :PARAMETER.P_REPORT_FILE, ...)
    -- Returns the ardpdf link of SPSS8968_ARD.ARD_SPSS8968 (1 P_CURR_PORT_CD, 2 P_MFST_NBR, 3 P_FROM_INSPCT_DATE,
    -- 4 P_TO_INSPCT_DATE, 5 P_WS_ID, 6 P_MODULE_NAME, 7 P_REPORT_NO). Hijri dates as 'YYYY-MM-MI'.
    -- ARD_URL / ARD_DSNAME: SC_PORT_SETTING (999, 99). Not sent: DESTYPE, PARAMFORM, PRINTJOB, MAXIMIZE, ORACLE_SHUTDOWN.
    FUNCTION PRINT_SPSS8968_ARD (p_curr_port_cd       IN VARCHAR2,
                                 p_mfst_nbr           IN VARCHAR2,
                                 p_from_inspct_date   IN VARCHAR2,
                                 p_to_inspct_date     IN VARCHAR2,
                                 p_ws_id              IN VARCHAR2,
                                 p_module_name        IN VARCHAR2,
                                 p_report_no          IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only)
    -- =========================================================================
    -- APEX-DA: [Source: MFST_NBR WHEN-VALIDATE-ITEM / KEY-LISTVAL / KEY-F4 (copied Gregorian calendar code)] -> none (spec D2).
    -- APEX-DA: [Source: WHEN-WINDOW-ACTIVATED, PRE-FORM, block ZATCA_LOGOS, PU CTRY (unused)] -> f345 shell.

END SPSS8968;
/
SHOW ERRORS

-- -----------------------------------------------------------------------------
-- Synonym and grants (run as a user allowed to create public synonyms / grant on LIB_APX_USR)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PUBLIC SYNONYM SPSS8968 FOR LIB_APX_USR.SPSS8968;

GRANT EXECUTE ON LIB_APX_USR.SPSS8968 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8968 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8968 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS8968 TO CUSTOMS;
