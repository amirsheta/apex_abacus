-- =============================================================================
-- Package     : SPSS8304             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS8304.fmb (Oracle Forms 12c) - report parameter form of SPSS8304.rdf
--               (تقرير بوالص مانفيست محالة الى منطقة الإيداع: the BLs of one manifest with STRG_LOC_CD 1 / 2, their
--               items, containers and storage request)
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS) built from f345
--               page 8304 (SPSS8304) - report page: no search page, no DML
-- Author      : Claude Code
-- Created     : 2026-12-10
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS (items in navigation order)
--               -> BLOCK TOOLBAR (PRINT) -> PROGRAM UNITS (PRINT_SPSS8304_ARD).
-- Report      : SPSS8304.rdf is the ARD package SPSS8304_ARD (plsql/SPSS8304, standard 13-c,
--               scripts/gen_ard_spss_reports.py). REP.Run_Product becomes PRINT_SPSS8304_ARD, which returns the ardpdf
--               link; the page opens it in a new tab (standard 13-b). Report page buttons: PRINT, CLEAR, BACK only.
-- Decisions   : (spec D1) KEY-F4 / KEY-F5 -> PU CHECK_VAL (count + SCREEN); KEY-PRINT (no count) and PU
--               PRINT_CHECK_VAL (other count, never called) are not converted; the member keeps the report-page name
--               PRINT_CHECK_VAL (user rule IMPR3100: PRINT follows CHECK_VAL).
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P8304_<ITEM> -> P_<ITEM>; application items keep their name
--               (P_CURR_PORT_CD). Inside SQL a parameter is qualified with its member name. Hijri dates arrive as
--               text in FORMS_APX.HIJRI_DATE_FORMAT (the Additional Output of the manifest Popup LOV).
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no COMMIT / ROLLBACK; no V('...').
-- Owner       : LIB_APX_USR; public synonym SPSS8304 + EXECUTE grants at the end of this file.
--               LIB_APX_USR needs direct grants: SELECT on SD_PORTS, VSSL_MFSTS, VSSL_BLS, VSSL_BL_ITEMS,
--               VSSL_CNTNRS, CNTNR_TYPES, PKG_TYPES, SHIPS, SHPG_AGNTS, SC_PORT_SETTING; EXECUTE on FORMS_APX.
-- Status      : NOT COMPILED.
-- History     : 2026-12-10 Claude Code 001 Initial migration (report = new ARD package SPSS8304_ARD 001,
--                          ARD_URL / ARD_DSNAME from SC_PORT_SETTING 999 / 99, clone of SPSS8191)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8304 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8304';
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
    -- Source: WHEN-NEW-FORM-INSTANCE / CALLING_PARAMETERS.WHEN-CREATE-RECORD (business part)
    --   :REPORT_NO := :parameter.p_sys_id || '-' || :parameter.p_rep_no;   -> FORMS_APX.REPORT_NUMBER
    --   SELECT port_name INTO :PORT_title FROM SD_PORTS WHERE PORT_CD = :parameter.P_CURR_PORT_CD;
    --   :port := TO_CHAR(:parameter.P_CURR_PORT_CD); IF P_CURR_PORT_CD <> 99 THEN PORT invisible; END IF;
    --   MNFST_TYPE (CG_REF_CODES MFST_TYPES -> LOV_MFST_TYPES); :MFST_TYPE := 1; window / title / LOAD_ZATCA_LOGOS
    --   -> f345 shell.
    -- APEX  : Process "WHEN-NEW-FORM-INSTANCE" (Before Header). Outside head office P_PORT gets the user port (the
    --         Forms WHEN-CREATE-RECORD sets it for every user; at head office the page starts empty - spec D2).
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_REPORT_NO        OUT VARCHAR2,
                                      P_PORT             OUT VARCHAR2,
                                      P_CURR_PORT_NAME   OUT VARCHAR2,
                                      P_MODULE_ID        IN  VARCHAR2,
                                      P_CURR_PORT_CD     IN  VARCHAR2);

    -- Source: WHEN-NEW-FORM-INSTANCE: P_CURR_PORT_CD <> 99 -> PORT invisible
    -- APEX  : page-load DA "PORT HIDE" (server condition) of P8304_PORT / P8304_PORT_NAME.
    FUNCTION PORT_IS_VISIBLE (P_CURR_PORT_CD IN VARCHAR2)
       RETURN BOOLEAN;

    -- =========================================================================
    -- BLOCK CALLING_PARAMETERS  (control block: report parameters)
    -- =========================================================================
    -- Source: PORT (List Item filled by PU PORTS: SELECT PORT_NAME, TO_CHAR(PORT_CD) FROM SD_PORTS) - only a code of
    --         SD_PORTS can be chosen. The name is the Additional Output of the Popup LOV (rule 3j); this returns the
    --         check only: 'رمز الجمرك غير صحيح' for an unknown port, NULL = OK.
    FUNCTION PORT_VALIDATION (P_PORT IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: MFST_NBR.KEY-LISTVAL / LOV_MFST_NBR.WHEN-BUTTON-PRESSED / MFST_NBR.POST-CHANGE (LOV form
    --         LOV_VSSL_MFSTS -> :GLOBAL.MFST_NBR / MFST_DT; port and type required first)
    -- APEX  : Popup LOV P8304_MFST_NBR on SPSS8304_MANIFESTS (cascading parents port + type, MFST_DT = Additional
    --         Output to P8304_MFST_DT); no member (spec D4).
    -- Source: MFST_TYPE.WHEN-LIST-CHANGED (:MFST_NBR := NULL; :MFST_DT := NULL) -> DA, no member.

    -- =========================================================================
    -- BLOCK TOOLBAR  (PRINT -> page 0 button REPORT_PRINT)
    -- =========================================================================
    -- Source: PU CHECK_VAL (KEY-F4 / KEY-F5) - spec D1:
    --   SELECT COUNT(*) FROM SHPG_AGNTS, SHIPS, VSSL_MFSTS, VSSL_BLS, PKG_TYPES, CNTNR_TYPES, VSSL_CNTNRS,
    --   VSSL_BL_ITEMS (the joins of the report query Q_1, VB.STRG_LOC_CD IN (1,2)) WHERE VM.PORT_CD = :PORT AND
    --   VM.MFST_TYPE = :MFST_TYPE AND VM.MFST_NBR = :MFST_NBR AND day of VM.MFST_DT = :MFST_DT;
    --   0 -> ' لا توجد سجلا ت تحقق المطلوب '; else REP.Run_Product(SPSS8304) with P_CURR_PORT_CD (= :port),
    --   P_MODULE_NAME, P_REPORT_NO, P_MFST_TYPE, P_MFST_DT (TO_CHAR(:MFST_DT,'MI-MM-RRRR')), P_MFST_NBR.
    -- APEX  : DA "REPORT_PRINT" (custom event of page 0): FOS, Items to Return P8304_REPORT_URL.
    PROCEDURE PRINT_CHECK_VAL (P_PORT           IN  VARCHAR2,
                               P_MFST_TYPE      IN  VARCHAR2,
                               P_MFST_NBR       IN  VARCHAR2,
                               P_MFST_DT        IN  VARCHAR2,
                               P_REPORT_NO      IN  VARCHAR2,
                               P_HERO_TITLE     IN  VARCHAR2,
                               P_CURR_PORT_CD   IN  VARCHAR2,
                               P_REPORT_URL     OUT VARCHAR2);

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================
    -- Source: REP.Run_Product(REPORTS, :PARAMETER.P_REPORT_PATH || :PARAMETER.P_REPORT_FILE, ...)
    -- Returns the ardpdf link of SPSS8304_ARD.ARD_SPSS8304 (standard 13-c), parameters in the order of
    -- plsql/SPSS8304/SPSS8304_ARD_spec.sql: 1 P_PORT_CD, 2 P_MFST_TYPE, 3 P_MFST_NBR, 4 P_MFST_DT 'YYYY-MM-MI',
    -- 5 P_CURR_PORT_CD, 6 P_MODULE_NAME, 7 P_REPORT_NO (the form sends the port as P_CURR_PORT_CD; the RDF filters on
    -- P_PORT_CD - spec D3).
    -- ARD_URL / ARD_DSNAME: SC_PORT_SETTING (SYSOBJ_ID 999, PORT_CD 99); missing -> error message.
    -- Not sent: DESTYPE, PARAMFORM, PRINTJOB, MAXIMIZE, ORACLE_SHUTDOWN (Reports options).
    FUNCTION PRINT_SPSS8304_ARD (p_port_cd       IN VARCHAR2,
                                 p_mfst_type     IN VARCHAR2,
                                 p_mfst_nbr      IN VARCHAR2,
                                 p_mfst_dt       IN VARCHAR2,
                                 p_curr_port_cd  IN VARCHAR2,
                                 p_module_name   IN VARCHAR2,
                                 p_report_no     IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only)
    -- =========================================================================
    -- APEX-DA: [Source: PU MNFST_TYPE (CG_REF_CODES MFST_TYPES)] -> Select List P8304_MFST_TYPE on LOV_MFST_TYPES,
    --          default 1.
    -- APEX-DA: [Source: PU PORTS (List Item PORT)] -> Popup LOV P8304_PORT on LOV_SD_PORTS + name P8304_PORT_NAME.
    -- APEX-DA: [Source: KEY-EXIT] -> page 0 BACK.
    -- APEX-DA: [Source: WHEN-WINDOW-ACTIVATED, PRE-FORM, LOAD_ZATCA_LOGOS, block ZATCA_LOGOS] -> f345 shell.

END SPSS8304;
/
SHOW ERRORS

-- -----------------------------------------------------------------------------
-- Synonym and grants (run as a user allowed to create public synonyms / grant on LIB_APX_USR)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PUBLIC SYNONYM SPSS8304 FOR LIB_APX_USR.SPSS8304;

GRANT EXECUTE ON LIB_APX_USR.SPSS8304 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8304 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8304 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS8304 TO CUSTOMS;
