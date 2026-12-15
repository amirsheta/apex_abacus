-- =============================================================================
-- Package     : SPSS8610             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS8610.fmb (Oracle Forms 12c) - report parameter form of SPSS8610.rdf
--               (تقرير بالبوالص المسافنة الواردة على مانفيست محدد: the transshipped BL items (TRANSHP_ITEMS,
--               storage location 3 / 5) of one manifest of type 1 / 4 with their load permit and export vessel)
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS) built from f345
--               page 8610 (SPSS8610) - report page: no search page, no DML
-- Author      : Claude Code
-- Created     : 2026-12-15
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS (items in navigation order)
--               -> BLOCK TOOLBAR (PRINT) -> PROGRAM UNITS (PRINT_SPSS8610_ARD).
-- Report      : SPSS8610.rdf is the ARD package SPSS8610_ARD (plsql/SPSS8610, standard 13-c,
--               scripts/gen_ard_spss_reports.py). REP.Run_Product becomes PRINT_SPSS8610_ARD, which returns the ardpdf
--               link; the page opens it in a new tab (standard 13-b). Report page buttons: PRINT, CLEAR, BACK only.
-- Decisions   : (spec D1) KEY-F4 -> PU PRINT_CHECK_VAL (PRINTER), KEY-F5 -> PU CHECK_VAL (SCREEN); both have
--               the same checks and count: one page PRINT, member named PRINT_CHECK_VAL as the report pages.
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P8610_<ITEM> -> P_<ITEM>; application items keep their name
--               (P_CURR_PORT_CD). Inside SQL a parameter is qualified with its member name. Hijri dates arrive as
--               text in FORMS_APX.HIJRI_DATE_FORMAT (the Additional Output of the manifest Popup LOV).
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no COMMIT / ROLLBACK; no V('...').
-- Owner       : LIB_APX_USR; public synonym SPSS8610 + EXECUTE grants at the end of this file.
--               LIB_APX_USR needs direct grants: SELECT on SD_PORTS, VSSL_MFSTS, VSSL_BLS, VSSL_BL_ITEMS,
--               VSSL_CNTNRS, BL_OWNERS, SHIPS, LOAD_PERMITS, TRANSHP_ITEMS, SC_PORT_SETTING; EXECUTE on FORMS_APX.
-- Status      : NOT COMPILED.
-- History     : 2026-12-15 Claude Code 001 Initial migration (report = new ARD package SPSS8610_ARD 001,
--                          ARD_URL / ARD_DSNAME from SC_PORT_SETTING 999 / 99, clone of SPSS8191)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8610 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8610';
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
    --   IF :PARAMETER.P_CURR_PORT_CD != 99 THEN SELECT PORT_NAME INTO :P_CURR_PORT_NAME FROM SD_PORTS ...;
    --      P_LOV_PORT / P_PORT_NAME / P_PORT_CD invisible; ELSE :P_CURR_PORT_NAME := NULL; END IF;
    --   window / title / LOAD_ZATCA_LOGOS -> f345 shell.
    -- APEX  : Process "WHEN-NEW-FORM-INSTANCE" (Before Header). Outside head office P_PORT_CD gets the user port
    --         (Forms left it empty and PU CHECK_VAL used P_CURR_PORT_CD: same port; the manifest Popup LOV needs it).
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_REPORT_NO        OUT VARCHAR2,
                                      P_PORT_CD          OUT VARCHAR2,
                                      P_CURR_PORT_NAME   OUT VARCHAR2,
                                      P_MODULE_ID        IN  VARCHAR2,
                                      P_CURR_PORT_CD     IN  VARCHAR2);

    -- Source: WHEN-NEW-FORM-INSTANCE: P_CURR_PORT_CD != 99 -> P_PORT_CD / P_PORT_NAME / P_LOV_PORT invisible
    -- APEX  : Server-side Condition of P8610_P_PORT_CD / P8610_P_PORT_NAME.
    FUNCTION PORT_IS_VISIBLE (P_CURR_PORT_CD IN VARCHAR2)
       RETURN BOOLEAN;

    -- =========================================================================
    -- BLOCK CALLING_PARAMETERS  (control block: report parameters)
    -- =========================================================================
    -- Source: P_PORT_CD.KEY-LISTVAL / P_LOV_PORT -> REP_LOV_SD_PORTS (:GLOBAL.PORT_CD / PORT_NAME);
    --         P_PORT_CD.WHEN-VALIDATE-ITEM: SELECT PORT_NAME INTO :P_PORT_NAME FROM SD_PORTS (ORA-01403 on an unknown
    --         port). The name is the Additional Output of the Popup LOV (rule 3j); this returns the check only:
    --         'رمز الجمرك غير صحيح' for an unknown port, NULL = OK.
    FUNCTION P_PORT_CD_VALIDATION (P_PORT_CD IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: P_MFST_NBR.KEY-LISTVAL / LOV_MFST_NBR (LOV form LOV_VSSL_MFSTS with P_MFST_TYPE and PORT ->
    --         :GLOBAL.MFST_NBR / MFST_DT into P_MFST_NBR / START_DT). Forms bug: PORT := :P_PORT_CD only when it is
    --         NULL, else the user port (spec D3).
    -- APEX  : Popup LOV P8610_P_MFST_NBR on SPSS8610_MANIFESTS (LOV_APX.LOV_MANIFEST_NUMBERS, cascading parents
    --         port + type, MFST_DT = Additional Output to P8610_START_DT); no member (spec D2 / D3).

    -- =========================================================================
    -- BLOCK TOOLBAR  (PRINT -> page 0 button REPORT_PRINT)
    -- =========================================================================
    -- Source: PU CHECK_VAL (KEY-F5) = PU PRINT_CHECK_VAL (KEY-F4) - spec D1:
    --   IF :P_MFST_NBR IS NULL OR :START_DT IS NULL THEN MESSAGE(' يجب إدخال رقم وتاريخ المانفيست '); FTF;
    --   P_CURR_PORT_CD := NVL(:P_PORT_CD, :PARAMETER.P_CURR_PORT_CD);
    --   SELECT COUNT(1) FROM DUAL WHERE EXISTS (TRANSHP_ITEMS TRI + LOAD_PERMITS + VSSL_BL_ITEMS / VSSL_BLS in storage
    --   location 3 / 5, TRI.MFST_TYPE = :P_MFST_TYPE); 0 -> 'لا يوجد سجلات تحقق المطلوب'; else REP.Run_Product(SPSS8610)
    --   with P_MODULE_NAME, P_MFST_DT (TO_CHAR(:START_DT,'MI-MM-YYYY')), P_MFST_NBR, P_MFST_TYPE,
    --   'P_CURR_PORT_CD ' (name with a trailing blank - spec D5), P_REPORT_NO.
    -- APEX  : DA "REPORT_PRINT" (custom event of page 0): FOS, Items to Return P8610_REPORT_URL.
    PROCEDURE PRINT_CHECK_VAL (P_PORT_CD        IN  VARCHAR2,
                               P_MFST_TYPE      IN  VARCHAR2,
                               P_MFST_NBR       IN  VARCHAR2,
                               P_START_DT       IN  VARCHAR2,
                               P_REPORT_NO      IN  VARCHAR2,
                               P_HERO_TITLE     IN  VARCHAR2,
                               P_CURR_PORT_CD   IN  VARCHAR2,
                               P_REPORT_URL     OUT VARCHAR2);

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================
    -- Source: REP.Run_Product(REPORTS, :PARAMETER.P_REPORT_PATH || :PARAMETER.P_REPORT_FILE, ...)
    -- Returns the ardpdf link of SPSS8610_ARD.ARD_SPSS8610 (standard 13-c), parameters in the order of
    -- plsql/SPSS8610/SPSS8610_ARD_spec.sql: 1 P_CURR_PORT_CD, 2 P_MFST_TYPE, 3 P_MFST_NBR, 4 P_MFST_DT 'YYYY-MM-MI',
    -- 5 P_MODULE_NAME, 6 P_REPORT_NO.
    -- ARD_URL / ARD_DSNAME: SC_PORT_SETTING (SYSOBJ_ID 999, PORT_CD 99); missing -> error message.
    -- Not sent: DESTYPE, PARAMFORM, PRINTJOB, MAXIMIZE, ORACLE_SHUTDOWN (Reports options).
    FUNCTION PRINT_SPSS8610_ARD (p_curr_port_cd  IN VARCHAR2,
                                 p_mfst_type     IN VARCHAR2,
                                 p_mfst_nbr      IN VARCHAR2,
                                 p_mfst_dt       IN VARCHAR2,
                                 p_module_name   IN VARCHAR2,
                                 p_report_no     IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only)
    -- =========================================================================
    -- APEX-DA: [Source: P_MFST_TYPE List Item (1 مانفيست وارد / 4 مسافنة وارد -مباشر, initial 1)] -> Select List
    --          P8610_P_MFST_TYPE (STATIC2), default 1 (spec D6).
    -- APEX-DA: [Source: P_LOV_PORT -> REP_LOV_SD_PORTS (:GLOBAL.PORT_CD / PORT_NAME)] -> Popup LOV P8610_P_PORT_CD.
    -- APEX-DA: [Source: KEY-PRINT = NULL] -> no member.
    -- APEX-DA: [Source: WHEN-WINDOW-ACTIVATED, PRE-FORM, LOAD_ZATCA_LOGOS, block ZATCA_LOGOS] -> f345 shell.

END SPSS8610;
/
SHOW ERRORS

-- -----------------------------------------------------------------------------
-- Synonym and grants (run as a user allowed to create public synonyms / grant on LIB_APX_USR)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PUBLIC SYNONYM SPSS8610 FOR LIB_APX_USR.SPSS8610;

GRANT EXECUTE ON LIB_APX_USR.SPSS8610 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8610 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8610 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS8610 TO CUSTOMS;
