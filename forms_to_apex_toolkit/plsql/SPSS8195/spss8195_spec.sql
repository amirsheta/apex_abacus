-- =============================================================================
-- Package     : SPSS8195             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS8195.fmb (Oracle Forms 12c) - report parameter form of SPSS8195.rdf
--               (manifests of a vessel chosen by name + nationality or by IMO number, every port:
--               SHIPS_CD + VSSL_MFSTS_CD)
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS) built from f345
--               page 8195 (SPSS8195) - report page: no search page, no DML
-- Author      : Claude Code
-- Created     : 2026-12-09
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS (items in navigation order)
--               -> BLOCK TOOLBAR (PRINT) -> PROGRAM UNITS (PRINT_SPSS8195_ARD).
-- Report      : SPSS8195.rdf is the ARD package SPSS8195_ARD (plsql/SPSS8195, standard 13-c,
--               scripts/gen_ard_spss_reports.py). REP.Run_Product becomes PRINT_SPSS8195_ARD, which returns the ardpdf
--               link; the page opens it in a new tab (standard 13-b). Report page buttons: PRINT, CLEAR, BACK only.
-- Decisions   : (spec D1) KEY-F5 (SCREEN) and KEY-PRINT / KEY-F4 (PRINTER) both call CHECK_VALUE: one page PRINT.
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P8195_<ITEM> -> P_<ITEM>; application items keep their name
--               (P_CURR_PORT_CD). Inside SQL a parameter is qualified with its member name. Hijri dates arrive as
--               text in FORMS_APX.HIJRI_DATE_FORMAT. LOV values stay text (never TO_NUMBER).
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no COMMIT / ROLLBACK; no V('...').
-- Owner       : LIB_APX_USR; public synonym SPSS8195 + EXECUTE grants at the end of this file.
--               LIB_APX_USR needs direct grants: SELECT on SD_PORTS, SHIPS_CD, VSSL_MFSTS_CD, COUNTRIES,
--               CG_REF_CODES, SC_PORT_SETTING; EXECUTE on FORMS_APX, STR_DB.
-- Status      : NOT COMPILED.
-- History     : 2026-12-09 Claude Code 001 Initial migration (report = new ARD package SPSS8195_ARD 001,
--                          ARD_URL / ARD_DSNAME from SC_PORT_SETTING 999 / 99, as SPSS8170)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8195 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8195';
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
    -- Source: WHEN-NEW-FORM-INSTANCE (:REPORT_NO := P_SYS_ID || '-' || P_REP_NO -> FORMS_APX.REPORT_NUMBER) and
    --         CALLING_PARAMETERS.WHEN-CREATE-RECORD (:P_PORT_CD := :PARAMETER.P_CURR_PORT_CD; :REP_TYPE := 1) +
    --         P_PORT_CD.POST-CHANGE (P_PORT_NAME from SD_PORTS). Window / title / LOAD_ZATCA_LOGOS -> f345 shell.
    -- APEX  : Process "WHEN-NEW-FORM-INSTANCE" (Before Header).
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_REPORT_NO        OUT VARCHAR2,
                                      P_PORT_CD          OUT VARCHAR2,
                                      P_PORT_NAME        OUT VARCHAR2,
                                      P_MODULE_ID        IN  VARCHAR2,
                                      P_CURR_PORT_CD     IN  VARCHAR2);

    -- Source: P_LOV_PORT -> REP_LOV_SD_PORTS gets P_CURR_PORT_CD when it is not 99 (only the user port can be chosen)
    -- APEX  : page-load DA "PORT LOCK" (server condition NOT PORT_IS_CHANGEABLE): port locked outside head office.
    FUNCTION PORT_IS_CHANGEABLE (P_CURR_PORT_CD IN VARCHAR2)
       RETURN BOOLEAN;

    -- =========================================================================
    -- BLOCK CALLING_PARAMETERS  (control block: report parameters)
    -- =========================================================================
    -- Source: P_PORT_CD.POST-CHANGE (SELECT PORT_NAME FROM SD_PORTS; NO_DATA_FOUND -> NULL). The name is the
    --         Additional Output of the Popup LOV (rule 3j); this returns the check only ('رمز الجمرك غير صحيح').
    FUNCTION P_PORT_CD_VALIDATION (P_PORT_CD IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: VSSL_ARBC_NAME.WHEN-VALIDATE-ITEM (COUNT of SHIPS_CD WHERE VSSL_STD_NAME LIKE '%'||STRFORMAT(name)||'%';
    --         0 -> 'اسم الباخرة المدخل غير موجود. أدخل الاسم الصحيح أو استخدم القائمة المرفقة'). NULL = OK.
    FUNCTION VSSL_ARBC_NAME_VALIDATION (P_VSSL_ARBC_NAME IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: NTLY_CTRY_CD.WHEN-VALIDATE-ITEM (COUNTRIES, CTRY_STATUS = 1; not found -> 'رمز الدولة المدخل غير صحيح.
    --         أدخل الرمز الصحيح أو استخدم القائمة المرفقة'). The name is the Additional Output; NULL = OK.
    FUNCTION NTLY_CTRY_CD_VALIDATION (P_NTLY_CTRY_CD IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: IMO.WHEN-VALIDATE-ITEM (COUNT of SHIPS_CD WHERE IMO_CD = :IMO; 0 -> 'رقم IMO الباخرة المدخل غير موجود.
    --         أدخل الرقم الصحيح أو استخدم القائمة المرفقة'; > 1 -> CALL_SHIP_LOV; 1 -> VSSL_ARBC_NAME).
    -- APEX  : the vessel name is the Additional Output of the IMO Popup LOV; this is the check only (spec D4).
    FUNCTION IMO_VALIDATION (P_IMO IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: VSSL_ARBC_NAME / IMO KEY-LISTVAL, B_VSL_NAME / B_IMO -> PU CALL_SHIP_LOV (LOV form LOV_SHIPS_ALL_PORTS)
    -- APEX  : Popup LOVs P8195_VSSL_ARBC_NAME (SPSS8195_SHIP_NAMES) / P8195_IMO (SPSS8195_SHIP_IMO); no member.

    -- =========================================================================
    -- BLOCK TOOLBAR  (PRINT -> page 0 button REPORT_PRINT)
    -- =========================================================================
    -- Source: PU CHECK_VALUE (KEY-F5 SCREEN / KEY-PRINT, KEY-F4 PRINTER - spec D1):
    --   P_FROM / P_TO required (DISPARBMSG 1/90), P_FROM > P_TO (DISPARBMSG 1/50);
    --   V_STD := '%' || STR.STRFORMAT(:VSSL_ARBC_NAME) || '%'; EXISTS of the Q_1 join; none ->
    --   'لا يوجد سجلات تحقق المطلوب'; else REP.Run_Product(SPSS8195) with P_CURR_PORT_CD (:P_PORT_CD), P_STD_NAME,
    --   P_NTLY_CTRY_CD, P_IMO, P_START_DT, P_END_DT, P_MODULE_NAME, P_REPORT_NO.
    -- APEX  : DA "REPORT_PRINT" (custom event of page 0): FOS, Items to Return P8195_REPORT_URL.
    PROCEDURE PRINT_CHECK_VAL (P_PORT_CD        IN  VARCHAR2,
                               P_VSSL_ARBC_NAME IN  VARCHAR2,
                               P_NTLY_CTRY_CD   IN  VARCHAR2,
                               P_IMO            IN  VARCHAR2,
                               P_FROM           IN  VARCHAR2,
                               P_TO             IN  VARCHAR2,
                               P_REPORT_NO      IN  VARCHAR2,
                               P_HERO_TITLE     IN  VARCHAR2,
                               P_CURR_PORT_CD   IN  VARCHAR2,
                               P_REPORT_URL     OUT VARCHAR2);

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================
    -- Source: REP.Run_Product(REPORTS, :PARAMETER.P_REPORT_PATH || :PARAMETER.P_REPORT_FILE, ...)
    -- Returns the ardpdf link of SPSS8195_ARD.ARD_SPSS8195 (standard 13-c), parameters in the order of
    -- plsql/SPSS8195/SPSS8195_ARD_spec.sql: 1 P_CURR_PORT_CD, 2 P_STD_NAME, 3 P_NTLY_CTRY_CD, 4 P_IMO,
    -- 5 P_START_DT 'YYYY-MM-MI', 6 P_END_DT 'YYYY-MM-MI', 7 P_MODULE_NAME, 8 P_REPORT_NO.
    -- ARD_URL / ARD_DSNAME: SC_PORT_SETTING (SYSOBJ_ID 999, PORT_CD 99); missing -> error message.
    FUNCTION PRINT_SPSS8195_ARD (p_curr_port_cd  IN VARCHAR2,
                                 p_std_name      IN VARCHAR2,
                                 p_ntly_ctry_cd  IN VARCHAR2,
                                 p_imo           IN VARCHAR2,
                                 p_start_dt      IN VARCHAR2,
                                 p_end_dt        IN VARCHAR2,
                                 p_module_name   IN VARCHAR2,
                                 p_report_no     IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only)
    -- =========================================================================
    -- APEX-DA: [Source: REP_TYPE.WHEN-RADIO-CHANGED] -> DA "REP_TYPE WHEN-RADIO-CHANGED": clear VSSL_ARBC_NAME /
    --          NTLY_CTRY_CD / IMO, unlock name + nationality for 1, IMO for 2 (lock class, never Disable).
    -- APEX-DA: [Source: WHEN-CREATE-RECORD Make_Field_Entrable('IMO', FALSE)] -> same DA fired on page load.
    -- APEX-DA: [Source: P_FROM / P_TO KEY-LISTVAL / KEY-F4 Hijri calendar] -> Hijri date text items.
    -- APEX-DA: [Source: WHEN-WINDOW-ACTIVATED, PRE-FORM, LOAD_ZATCA_LOGOS, block ZATCA_LOGOS] -> f345 shell.

END SPSS8195;
/
SHOW ERRORS

-- -----------------------------------------------------------------------------
-- Synonym and grants (run as a user allowed to create public synonyms / grant on LIB_APX_USR)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PUBLIC SYNONYM SPSS8195 FOR LIB_APX_USR.SPSS8195;

GRANT EXECUTE ON LIB_APX_USR.SPSS8195 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8195 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8195 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS8195 TO CUSTOMS;
