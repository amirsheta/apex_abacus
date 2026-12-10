-- =============================================================================
-- Package     : SPSS8414             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS8414.fmb (Oracle Forms 12c) - report parameter form of SPSS8414.rdf
--               (تقرير البوالص المتروكة و المسددة بطريقة محددة خلال فترة, SC_SYSTEM_OBJECTS 2533: unclaimed import BLs
--               - VSSL_BLS type 1, status 3 - closed by one SEA_BL_ACTNS action in a Hijri period)
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS) built from f345
--               page 8414 (SPSS8414) - report page: no search page, no DML
-- Author      : Claude Code
-- Created     : 2026-12-10
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS (items in navigation order)
--               -> BLOCK TOOLBAR (PRINT) -> PROGRAM UNITS (PRINT_SPSS8414_ARD).
-- Report      : SPSS8414.rdf is the ARD package SPSS8414_ARD (plsql/SPSS8414, standard 13-c,
--               scripts/gen_ard_spss_reports.py). REP.Run_Product becomes PRINT_SPSS8414_ARD, which returns the ardpdf
--               link; the page opens it in a new tab (standard 13-b). Report page buttons: PRINT, CLEAR, BACK only.
-- Decisions   : (spec D1) KEY-F5 -> CHECK_VAL (SCREEN), KEY-F4 -> PRINT_CHECK_VAL (PRINTER), same code: one PRINT.
--               (spec D2) action 11: the Forms count branch can never return a row (BL_STA_CD IN (11,26) AND
--               BL_STA_CD = 3) and the RDF has no such branch -> 'لا يوجد سجلات تحقق المطلوب', kept as the source.
--               (spec D3) empty port at head office: Forms count = every port, the RDF (SBA.PORT_CD = :P_CURR_PORT_CD)
--               = no row; the report takes every port too (same answer as the count).
--               (spec D4) the count uses the FROM / WHERE of the RDF (Forms counted VSSL_BLS x SEA_BL_ACTNS only).
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P8414_<ITEM> -> P_<ITEM>; application items keep their name
--               (P_CURR_PORT_CD). Inside SQL a parameter is qualified with its member name. LOV / list values stay
--               text (TRIM only). Hijri dates arrive as text in FORMS_APX.HIJRI_DATE_FORMAT.
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no COMMIT / ROLLBACK; no V('...').
-- Owner       : LIB_APX_USR; public synonym SPSS8414 + EXECUTE grants at the end of this file.
--               LIB_APX_USR needs direct grants: SELECT on SD_PORTS, VSSL_BLS, SEA_BL_ACTNS, VSSL_MFSTS, SHIPS,
--               SHPG_AGNTS, FORIEGN_PORTS, COUNTRIES; EXECUTE on FORMS_APX, HIJDATE_DB.
-- Status      : NOT COMPILED.
-- History     : 2026-12-10 Claude Code 001 Initial migration (report = new ARD package SPSS8414_ARD 001,
--                          ARD_URL / ARD_DSNAME from SC_PORT_SETTING 999 / 99, as SPSS8110)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8414 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8414';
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
    -- Source: WHEN-NEW-FORM-INSTANCE + CALLING_PARAMETERS.WHEN-CREATE-RECORD (business part)
    --   :REPORT_NO := :PARAMETER.P_SYS_ID || '-' || :PARAMETER.P_REP_NO;   -> FORMS_APX.REPORT_NUMBER
    --   IF P_CURR_PORT_CD != 99 THEN SELECT PORT_NAME INTO :P_CURR_PORT_NAME; :P_PORT_CD := P_CURR_PORT_CD;
    --      P_LOV_PORT / P_PORT_NAME / P_PORT_CD invisible ELSE :P_CURR_PORT_NAME := NULL;
    --   window / title / LOAD_ZATCA_LOGOS -> f345 shell.
    -- APEX  : Process "WHEN-NEW-FORM-INSTANCE" (Before Header).
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_REPORT_NO        OUT VARCHAR2,
                                      P_PORT_CD          OUT VARCHAR2,
                                      P_CURR_PORT_NAME   OUT VARCHAR2,
                                      P_MODULE_ID        IN  VARCHAR2,
                                      P_CURR_PORT_CD     IN  VARCHAR2);

    -- Source: P_CURR_PORT_CD != 99 -> P_PORT_CD / P_PORT_NAME / P_LOV_PORT invisible
    -- APEX  : page-load DA "PORT HIDE" (server condition).
    FUNCTION PORT_IS_VISIBLE (P_CURR_PORT_CD IN VARCHAR2)
       RETURN BOOLEAN;

    -- =========================================================================
    -- BLOCK CALLING_PARAMETERS  (control block: report parameters)
    -- =========================================================================
    -- Source: P_PORT_CD.WHEN-VALIDATE-ITEM (SELECT PORT_NAME INTO :P_PORT_NAME FROM SD_PORTS - NO_DATA_FOUND on an
    --         unknown code) / KEY-LISTVAL -> REP_LOV_SD_PORTS. Name = Additional Output of the Popup LOV (rule 3j);
    --         this returns the check only: 'رمز الجمرك غير صحيح' for an unknown port, NULL = OK.
    FUNCTION P_PORT_CD_VALIDATION (P_PORT_CD IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- BLOCK TOOLBAR  (PRINT -> page 0 button REPORT_PRINT)
    -- =========================================================================
    -- Source: PU CHECK_VAL (KEY-F5, SCREEN) / PU PRINT_CHECK_VAL (KEY-F4, PRINTER) - same code (spec D1):
    --   START_DT / END_DT required (' يجب إدخال التاريخ '); HIJDATE.TO_GREG of both; EXISTS of BLs closed by
    --   P_ACTN_CD in the period (spec D2 / D3 / D4); 0 -> 'لا يوجد سجلات تحقق المطلوب'; else REP.Run_Product(SPSS8414)
    --   with START_DT / END_DT (Gregorian), P_ACTN_CD, P_CURR_PORT_CD (:P_PORT_CD), HIJ_START_DT / HIJ_END_DT,
    --   P_MODULE_NAME, P_REPORT_NO.
    -- APEX  : DA "REPORT_PRINT" (custom event of page 0): FOS, Items to Return P8414_REPORT_URL.
    PROCEDURE PRINT_CHECK_VAL (P_ACTN_CD        IN  VARCHAR2,
                               P_PORT_CD        IN  VARCHAR2,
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
    -- Returns the ardpdf link of SPSS8414_ARD.ARD_SPSS8414 (standard 13-c), parameters in the order of
    -- plsql/SPSS8414/SPSS8414_ARD_spec.sql: 1 P_CURR_PORT_CD (filter, empty = every port), 2 P_ACTN_CD,
    -- 3 START_DT / 4 END_DT Gregorian 'YYYY-MM-DD', 5 HIJ_START_DT / 6 HIJ_END_DT Hijri 'YYYY-MM-MI',
    -- 7 P_MODULE_NAME, 8 P_REPORT_NO.
    -- ARD_URL / ARD_DSNAME: SC_PORT_SETTING (SYSOBJ_ID 999, PORT_CD 99); missing -> error message.
    -- Not sent: DESTYPE, PARAMFORM, PRINTJOB, MAXIMIZE, ORACLE_SHUTDOWN (Reports options).
    FUNCTION PRINT_SPSS8414_ARD (p_curr_port_cd  IN VARCHAR2,
                                 p_actn_cd       IN VARCHAR2,
                                 p_start_dt      IN VARCHAR2,
                                 p_end_dt        IN VARCHAR2,
                                 p_hij_start_dt  IN VARCHAR2,
                                 p_hij_end_dt    IN VARCHAR2,
                                 p_module_name   IN VARCHAR2,
                                 p_report_no     IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only)
    -- =========================================================================
    -- APEX-DA: [Source: P_ACTN_CD List Item (4 / 5 / 6 / 14 / 12 / 11), initial 4] -> Select List P8414_P_ACTN_CD
    --          (static LOV, no null entry, default 4).
    -- APEX-DA: [Source: P_LOV_PORT -> REP_LOV_SD_PORTS (:GLOBAL.PORT_CD / PORT_NAME)] -> Popup LOV P8414_P_PORT_CD.
    -- APEX-DA: [Source: START_DT / END_DT KEY-LISTVAL / KEY-F4 calendars, WHEN-VALIDATE-ITEM VALID_HIJ_DATE] ->
    --          Hijri text items + DA FORMS_APX.HIJRI_DATE_ERROR.
    -- APEX-DA: [Source: KEY-PRINT = NULL] -> no own key; page 0 PRINT.
    -- APEX-DA: [Source: WHEN-WINDOW-ACTIVATED, PRE-FORM, LOAD_ZATCA_LOGOS, block ZATCA_LOGOS] -> f345 shell.
    -- Not converted: PU V_MFST_TYPE (populates an item P_MFST_TYPE that the form does not have; never called).

END SPSS8414;
/
SHOW ERRORS

-- -----------------------------------------------------------------------------
-- Synonym and grants (run as a user allowed to create public synonyms / grant on LIB_APX_USR)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PUBLIC SYNONYM SPSS8414 FOR LIB_APX_USR.SPSS8414;

GRANT EXECUTE ON LIB_APX_USR.SPSS8414 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8414 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8414 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS8414 TO CUSTOMS;
