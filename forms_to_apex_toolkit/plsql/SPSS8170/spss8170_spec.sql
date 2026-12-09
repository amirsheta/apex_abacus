-- =============================================================================
-- Package     : SPSS8170             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS8170.fmb (Oracle Forms 12c) - report parameter form of SPSS8170.rdf
--               (تقرير البوالص الواردة من بلد أو ميناء شحن محدد: BLs and items of the manifests loaded in one
--               country / foreign port, VSSL_BLS + VSSL_BL_ITEMS)
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS) built from f345
--               page 8170 (SPSS8170) - report page: no search page, no DML
-- Author      : Claude Code
-- Created     : 2026-12-09
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS (items in navigation order)
--               -> BLOCK TOOLBAR (PRINT) -> PROGRAM UNITS (PRINT_SPSS8170_ARD).
-- Report      : SPSS8170.rdf is the ARD package SPSS8170_ARD (plsql/SPSS8170, standard 13-c,
--               scripts/gen_ard_spss_reports.py). REP.Run_Product becomes PRINT_SPSS8170_ARD, which returns the ardpdf
--               link; the page opens it in a new tab (standard 13-b). Report page buttons: PRINT, CLEAR, BACK only.
-- Decisions   : (spec D1) KEY-F5 -> CHECK_VAL (SCREEN: country + type required), KEY-PRINT / KEY-F4 ->
--               PRINT_CHECK_VAL (PRINTER: START_DT required, DISPARBMSG 1/90). One page PRINT = the CHECK_VAL checks
--               (the ardpdf link is the screen preview); START_DT stays optional - spec D1 needs a decision.
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P8170_<ITEM> -> P_<ITEM>; application items keep their name
--               (P_CURR_PORT_CD). Inside SQL a parameter is qualified with its member name. Hijri dates arrive as
--               text in FORMS_APX.HIJRI_DATE_FORMAT (the Additional Output of the manifest Popup LOV).
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no COMMIT / ROLLBACK; no V('...').
-- Owner       : LIB_APX_USR; public synonym SPSS8170 + EXECUTE grants at the end of this file.
--               LIB_APX_USR needs direct grants: SELECT on SD_PORTS, VSSL_MFSTS, VSSL_BLS, VSSL_BL_ITEMS,
--               VSSL_CNTNRS, CNTNR_TYPES, PKG_TYPES, BL_OWNERS, SHIPS, COUNTRIES, SHPG_AGNTS, FORIEGN_PORTS,
--               CG_REF_CODES, SC_PORT_SETTING; EXECUTE on FORMS_APX.
-- Status      : NOT COMPILED.
-- History     : 2026-12-09 Claude Code 001 Initial migration (report = new ARD package SPSS8170_ARD 001,
--                          ARD_URL / ARD_DSNAME from SC_PORT_SETTING 999 / 99, as SPSS8110)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8170 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8170';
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
    --   :REPORT_NO := :parameter.p_sys_id || '-' || :parameter.p_rep_no;   -> FORMS_APX.REPORT_NUMBER
    --   IF :PARAMETER.P_CURR_PORT_CD != 99 THEN SELECT PORT_NAME INTO :P_CURR_PORT_NAME ...;
    --      P_LOV_PORT / P_PORT_NAME / P_PORT_CD invisible; ELSE :P_CURR_PORT_NAME := NULL; END IF;
    --   POP_LIST (P_MFST_TYPE from CG_REF_CODES MFST_TYPES -> LOV_MFST_TYPES); window / title / LOAD_ZATCA_LOGOS
    --   -> f345 shell.
    -- APEX  : Process "WHEN-NEW-FORM-INSTANCE" (Before Header). Outside head office P_PORT_CD gets the user port
    --         (Forms left it empty and PU CHECK_VAL used P_CURR_PORT_CD: same port; the manifest Popup LOV needs it).
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_REPORT_NO        OUT VARCHAR2,
                                      P_PORT_CD          OUT VARCHAR2,
                                      P_CURR_PORT_NAME   OUT VARCHAR2,
                                      P_MODULE_ID        IN  VARCHAR2,
                                      P_CURR_PORT_CD     IN  VARCHAR2);

    -- Source: WHEN-NEW-FORM-INSTANCE: P_CURR_PORT_CD != 99 -> P_PORT_CD / P_PORT_NAME / P_LOV_PORT invisible
    -- APEX  : Server-side Condition of P8170_P_PORT_CD / P8170_P_PORT_NAME.
    FUNCTION PORT_IS_VISIBLE (P_CURR_PORT_CD IN VARCHAR2)
       RETURN BOOLEAN;

    -- =========================================================================
    -- BLOCK CALLING_PARAMETERS  (control block: report parameters)
    -- =========================================================================
    -- Source: P_PORT_CD.KEY-LISTVAL / P_LOV_PORT -> REP_LOV_SD_PORTS (:GLOBAL.PORT_CD / PORT_NAME);
    --         P_PORT_CD.WHEN-VALIDATE-ITEM = NULL. The name is the Additional Output of the Popup LOV (rule 3j);
    --         this returns the check only: 'رمز الجمرك غير صحيح' for an unknown port, NULL = OK.
    FUNCTION P_PORT_CD_VALIDATION (P_PORT_CD IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: TXT_CTRY_NBR.WHEN-VALIDATE-ITEM (SELECT CRTY_ARBC_NAME FROM COUNTRIES WHERE CTRY_CD = :TXT_CTRY_NBR;
    --         NO_DATA_FOUND and not null -> ' لا توجد دولة بهذا الرقم'). Name = Additional Output; NULL = OK.
    FUNCTION TXT_CTRY_NBR_VALIDATION (P_TXT_CTRY_NBR IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: TXT_FRGN_NBR.WHEN-VALIDATE-ITEM (FORIEGN_PORTS of the country, PORT_TYPE_CD = 1; not found ->
    --         ' لا يوجد ميناء بهذا الرمز'). Name = Additional Output; NULL = OK. PORT_CD is a code text
    --         (VARCHAR2, e.g. JED): compared as text, never TO_NUMBER (ORA-01722).
    FUNCTION TXT_FRGN_NBR_VALIDATION (P_TXT_CTRY_NBR IN VARCHAR2,
                                      P_TXT_FRGN_NBR IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: LOV_MFST_NBR.WHEN-BUTTON-PRESSED -> PU CHECK_LIST_VAL (port at head office + type required, LOV form
    --         LOV_VSSL_MFSTS -> :GLOBAL.MFST_NBR / MFST_DT / VSSL_ARBC_NAME / SHIP_CD)
    -- APEX  : Popup LOV P8170_MFST_NBR on SPSS8170_MANIFESTS (cascading parents port + type); no member (spec D2).

    -- =========================================================================
    -- BLOCK TOOLBAR  (PRINT -> page 0 button REPORT_PRINT)
    -- =========================================================================
    -- Source: PU CHECK_VAL (KEY-F5, SCREEN) / PU PRINT_CHECK_VAL (KEY-PRINT, KEY-F4, PRINTER) - spec D1:
    --   TXT_CTRY_NBR required 'أدخل رمز بلد الشحن', MFST_TYPE required 'يجب إختيار نوع المنافيست';
    --   COUNT(*) of the RDF join (VSSL_BLS of the country / foreign port / number / type / period); 0 ->
    --   'لا يوجد سجلات تحقق المطلوب'; else REP.Run_Product(SPSS8170) with P_CTRY, P_FRGN_PORT_CD, P_MFST_TYPE,
    --   P_MFST_NBR, START_DT, END_DT, P_MODULE_NAME, P_CURR_PORT_CD (NVL(:P_PORT_CD, P_CURR_PORT_CD)), P_REPORT_NO.
    --   The count uses the period test of the RDF (not the BETWEEN of the form) so that count = report (spec D6).
    -- APEX  : DA "REPORT_PRINT" (custom event of page 0): FOS, Items to Return P8170_REPORT_URL.
    PROCEDURE PRINT_CHECK_VAL (P_PORT_CD        IN  VARCHAR2,
                               P_MFST_TYPE      IN  VARCHAR2,
                               P_TXT_CTRY_NBR   IN  VARCHAR2,
                               P_TXT_FRGN_NBR   IN  VARCHAR2,
                               P_START_DT       IN  VARCHAR2,
                               P_END_DT         IN  VARCHAR2,
                               P_MFST_NBR       IN  VARCHAR2,
                               P_REPORT_NO      IN  VARCHAR2,
                               P_HERO_TITLE     IN  VARCHAR2,
                               P_CURR_PORT_CD   IN  VARCHAR2,
                               P_REPORT_URL     OUT VARCHAR2);

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================
    -- Source: REP.Run_Product(REPORTS, :PARAMETER.P_REPORT_PATH || :PARAMETER.P_REPORT_FILE, ...)
    -- Returns the ardpdf link of SPSS8170_ARD.ARD_SPSS8170 (standard 13-c), parameters in the order of
    -- plsql/SPSS8170/SPSS8170_ARD_spec.sql: 1 P_CURR_PORT_CD, 2 P_CTRY, 3 P_FRGN_PORT_CD, 4 P_MFST_TYPE, 5 P_MFST_NBR,
    -- 6 START_DT 'YYYY-MM-MI', 7 END_DT 'YYYY-MM-MI', 8 P_MODULE_NAME, 9 P_REPORT_NO.
    -- ARD_URL / ARD_DSNAME: SC_PORT_SETTING (SYSOBJ_ID 999, PORT_CD 99); missing -> error message.
    -- Not sent: DESTYPE, PARAMFORM, PRINTJOB, DESNAME, MAXIMIZE, ORACLE_SHUTDOWN (Reports options).
    FUNCTION PRINT_SPSS8170_ARD (p_curr_port_cd  IN VARCHAR2,
                                 p_ctry          IN VARCHAR2,
                                 p_frgn_port_cd  IN VARCHAR2,
                                 p_mfst_type     IN VARCHAR2,
                                 p_mfst_nbr      IN VARCHAR2,
                                 p_start_dt      IN VARCHAR2,
                                 p_end_dt        IN VARCHAR2,
                                 p_module_name   IN VARCHAR2,
                                 p_report_no     IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only)
    -- =========================================================================
    -- APEX-DA: [Source: PU POPULAT_LIST (CG_REF_CODES MFST_TYPES)] -> Select List P8170_MFST_TYPE on LOV_MFST_TYPES,
    --          default 1.
    -- APEX-DA: [Source: P_LOV_PORT -> REP_LOV_SD_PORTS (:GLOBAL.PORT_CD / PORT_NAME)] -> Popup LOV P8170_P_PORT_CD.
    -- APEX-DA: [Source: TXT_CTRY_NBR / LOV_CTRY -> LOV_CTR / LOV_COUNTRIES] -> Popup LOV P8170_TXT_CTRY_NBR (LOV_COUNTRIES).
    -- APEX-DA: [Source: TXT_FRGN_NBR / LOV_FRGN -> LOV_SEA_FRGN_PORTS] -> Popup LOV P8170_TXT_FRGN_NBR (SPSS8170_FOREIGN_PORTS).
    -- APEX-DA: [Source: START_DT KEY-LISTVAL / KEY-F4 Hijri calendar] -> Hijri date text item.
    -- APEX-DA: [Source: WHEN-WINDOW-ACTIVATED, PRE-FORM, LOAD_ZATCA_LOGOS, block ZATCA_LOGOS] -> f345 shell.

END SPSS8170;
/
SHOW ERRORS

-- -----------------------------------------------------------------------------
-- Synonym and grants (run as a user allowed to create public synonyms / grant on LIB_APX_USR)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PUBLIC SYNONYM SPSS8170 FOR LIB_APX_USR.SPSS8170;

GRANT EXECUTE ON LIB_APX_USR.SPSS8170 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8170 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8170 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS8170 TO CUSTOMS;
