-- =============================================================================
-- Package     : SPSS8670             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS8670.fmb (Oracle Forms 12c) - report parameter form of SPSS8670.rdf
--               (تقرير بوالص تخص وكيل الشحن / مالك على رحلة: the BLs of status 0 / 1 in storage location 3 / 5
--               with their items, of one incoming manifest or of the manifests of type 1 / 4 in a Hijri period)
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS) built from f345
--               page 8670 (SPSS8670) - report page: no search page, no DML
-- Author      : Claude Code
-- Created     : 2026-12-15
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS (items in navigation order)
--               -> BLOCK TOOLBAR (PRINT) -> PROGRAM UNITS (PRINT_SPSS8670_ARD).
-- Report      : SPSS8670.rdf is the ARD package SPSS8670_ARD (plsql/SPSS8670, standard 13-c,
--               scripts/gen_ard_spss_reports.py). REP.Run_Product becomes PRINT_SPSS8670_ARD, which returns the ardpdf
--               link; the page opens it in a new tab (standard 13-b). Report page buttons: PRINT, CLEAR, BACK only.
-- Decisions   : (spec D1) KEY-F4 / KEY-F5 -> PU CHECK_VAL (SCREEN); PU PRINT_CHECK_VAL (PRINTER, same code) is
--               never called; one page PRINT, member named PRINT_CHECK_VAL as the report pages.
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P8670_<ITEM> -> P_<ITEM>; application items keep their name
--               (P_CURR_PORT_CD). Inside SQL a parameter is qualified with its member name. Hijri dates arrive as
--               text in FORMS_APX.HIJRI_DATE_FORMAT (typed START_DT / END_DT, Additional Output P_MFST_DT).
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no COMMIT / ROLLBACK; no V('...').
-- Owner       : LIB_APX_USR; public synonym SPSS8670 + EXECUTE grants at the end of this file.
--               LIB_APX_USR needs direct grants: SELECT on SD_PORTS, VSSL_BLS, SC_PORT_SETTING; EXECUTE on FORMS_APX.
-- Status      : NOT COMPILED.
-- History     : 2026-12-15 Claude Code 001 Initial migration (report = new ARD package SPSS8670_ARD 001,
--                          ARD_URL / ARD_DSNAME from SC_PORT_SETTING 999 / 99, clone of SPSS8610)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8670 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8670';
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
    -- APEX  : page-load DA "PORT HIDE" (server condition) of P8670_P_PORT_CD / P8670_P_PORT_NAME.
    FUNCTION PORT_IS_VISIBLE (P_CURR_PORT_CD IN VARCHAR2)
       RETURN BOOLEAN;

    -- =========================================================================
    -- BLOCK CALLING_PARAMETERS  (control block: report parameters)
    -- =========================================================================
    -- Source: P_PORT_CD.KEY-LISTVAL / P_LOV_PORT -> REP_LOV_SD_PORTS (:GLOBAL.PORT_CD / PORT_NAME);
    --         P_PORT_CD.WHEN-VALIDATE-ITEM: SELECT PORT_NAME INTO :P_PORT_NAME FROM SD_PORTS (ORA-01403 on an unknown
    --         port -> 'رمز الجمرك غير موجود'). The name is the Additional Output of the Popup LOV (rule 3j); this returns
    --         the check only: 'رمز الجمرك غير موجود' for an unknown port, NULL = OK.
    FUNCTION P_PORT_CD_VALIDATION (P_PORT_CD IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: P_MFST_NBR.KEY-LISTVAL / LOV_MFST_NBR (LOV form LOV_VSSL_MFSTS with P_MFST_TYPE and PORT ->
    --         :GLOBAL.MFST_NBR / MFST_DT into P_MFST_NBR / P_MFST_DT). Forms bug: PORT := :P_PORT_CD only when it is
    --         NULL, else the user port (spec D3).
    -- APEX  : Popup LOV P8670_P_MFST_NBR on SPSS8670_MANIFESTS (LOV_APX.LOV_MANIFEST_NUMBERS, cascading parents
    --         port + type, MFST_DT = Additional Output to P8670_P_MFST_DT); no member (spec D2 / D3).
    -- Source: START_DT / END_DT.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE) -> DA, FORMS_APX.HIJRI_DATE_ERROR.

    -- =========================================================================
    -- BLOCK TOOLBAR  (PRINT -> page 0 button REPORT_PRINT)
    -- =========================================================================
    -- Source: PU CHECK_VAL (KEY-F4 / KEY-F5) - spec D1:
    --   (START_DT or END_DT) and P_MFST_NBR -> 'أدخل الفترة أو المانفيست وليس كليهما';
    --   P_MFST_NBR without P_MFST_DT -> 'أدخل رقم وتاريخ المانفيست';
    --   P_CURR_PORT_CD := NVL(:P_PORT_CD, :PARAMETER.P_CURR_PORT_CD);
    --   SELECT COUNT(1) FROM DUAL WHERE EXISTS (VSSL_BLS VB: port, BL_STA_CD IN (0,1), STRG_LOC_CD IN (3,5) and
    --   the manifest (type + number + day of MFST_DT) or MFST_TYPE IN (1,4) + the period by day);
    --   0 -> 'لا يوجد سجلات تحقق المطلوب'; else REP.Run_Product(SPSS8670) with P_MODULE_NAME, 'P_CURR_PORT_CD '
    --   (trailing blank), P_MFST_TYPE / P_MFST_NBR / P_MFST_DT or START_DT / END_DT, P_ADD_WHERE (SQL text -> binds
    --   in the ARD), P_REPORT_NO.
    -- APEX  : DA "REPORT_PRINT" (custom event of page 0): FOS, Items to Return P8670_REPORT_URL.
    PROCEDURE PRINT_CHECK_VAL (P_PORT_CD        IN  VARCHAR2,
                               P_MFST_TYPE      IN  VARCHAR2,
                               P_MFST_NBR       IN  VARCHAR2,
                               P_MFST_DT        IN  VARCHAR2,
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
    -- Returns the ardpdf link of SPSS8670_ARD.ARD_SPSS8670 (standard 13-c), parameters in the order of
    -- plsql/SPSS8670/SPSS8670_ARD_spec.sql: 1 P_CURR_PORT_CD, 2 P_MFST_TYPE, 3 P_MFST_NBR, 4 P_MFST_DT, 5 START_DT,
    -- 6 END_DT (dates 'YYYY-MM-MI'), 7 P_MODULE_NAME, 8 P_REPORT_NO.
    -- ARD_URL / ARD_DSNAME: SC_PORT_SETTING (SYSOBJ_ID 999, PORT_CD 99); missing -> error message.
    -- Not sent: DESTYPE, PARAMFORM, PRINTJOB, MAXIMIZE, ORACLE_SHUTDOWN (Reports options), P_ADD_WHERE (binds).
    FUNCTION PRINT_SPSS8670_ARD (p_curr_port_cd  IN VARCHAR2,
                                 p_mfst_type     IN VARCHAR2,
                                 p_mfst_nbr      IN VARCHAR2,
                                 p_mfst_dt       IN VARCHAR2,
                                 p_start_dt      IN VARCHAR2,
                                 p_end_dt        IN VARCHAR2,
                                 p_module_name   IN VARCHAR2,
                                 p_report_no     IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only)
    -- =========================================================================
    -- APEX-DA: [Source: P_MFST_TYPE List Item (1 مانفيست وارد / 4 مسافنة وارد -مباشر, initial 1)] -> Select List
    --          P8670_P_MFST_TYPE (STATIC2), default 1 (spec D5).
    -- APEX-DA: [Source: P_LOV_PORT -> REP_LOV_SD_PORTS (:GLOBAL.PORT_CD / PORT_NAME)] -> Popup LOV P8670_P_PORT_CD.
    -- APEX-DA: [Source: KEY-PRINT = NULL, START_DT / END_DT KEY-LISTVAL / KEY-F4 calendars] -> Hijri text items.
    -- APEX-DA: [Source: WHEN-WINDOW-ACTIVATED, PRE-FORM, LOAD_ZATCA_LOGOS, block ZATCA_LOGOS] -> f345 shell.

END SPSS8670;
/
SHOW ERRORS

-- -----------------------------------------------------------------------------
-- Synonym and grants (run as a user allowed to create public synonyms / grant on LIB_APX_USR)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PUBLIC SYNONYM SPSS8670 FOR LIB_APX_USR.SPSS8670;

GRANT EXECUTE ON LIB_APX_USR.SPSS8670 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8670 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8670 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS8670 TO CUSTOMS;
