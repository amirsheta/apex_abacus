-- =============================================================================
-- Package     : SPSS8116             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS8116.fmb (Oracle Forms 12c) - report parameter form of SPSS8116.rdf
--               (تصريح سفر باخرة: travel permit of one import manifest)
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS) built from f345
--               page 8116 (SPSS8116) - report page: no search page, no DML
-- Author      : Claude Code
-- Created     : 2026-12-09
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS (items in navigation order)
--               -> BLOCK TOOLBAR (PRINT) -> PROGRAM UNITS (PRINT_SPSS8116_ARD).
-- Report      : SPSS8116.rdf is the ARD package SPSS8116_ARD (plsql/SPSS2110, shared with SPSS2110, standard 13-c,
--               scripts/gen_ard_spss_reports.py). REP.Run_Product becomes PRINT_SPSS8116_ARD, which returns the ardpdf
--               link; the page opens it in a new tab (standard 13-b). Report page buttons: PRINT, CLEAR, BACK only.
-- Decisions   : (spec D1) KEY-F4 / KEY-F5 call PU CHECK_VAL (PRINTER / SCREEN); PU PRINT_CHECK_VAL is never
--               called (KEY-PRINT = NULL): the page PRINT follows CHECK_VAL (IMPR3100 decision), member named
--               PRINT_CHECK_VAL as the report pages.
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P8116_<ITEM> -> P_<ITEM>; application items keep their name
--               (P_CURR_PORT_CD). Inside SQL a parameter is qualified with its member name. Hijri dates arrive as
--               text in FORMS_APX.HIJRI_DATE_FORMAT (the Additional Output of the manifest Popup LOV).
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no COMMIT / ROLLBACK; no V('...').
-- Owner       : LIB_APX_USR; public synonym SPSS8116 + EXECUTE grants at the end of this file.
--               LIB_APX_USR needs direct grants: SELECT on SD_PORTS, VSSL_MFSTS, SHIPS, COUNTRIES, SHPG_AGNTS,
--               SC_PORT_SETTING; EXECUTE on FORMS_APX.
-- Status      : NOT COMPILED.
-- History     : 2026-12-09 Claude Code 001 Initial migration (report = existing ARD package SPSS8116_ARD 001,
--                          ARD_URL / ARD_DSNAME from SC_PORT_SETTING 999 / 99, as SPSS8110)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8116 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8116';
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
    --   SELECT PORT_NAME INTO :P_CURR_PORT_NAME FROM SD_PORTS WHERE PORT_CD = :PARAMETER.P_CURR_PORT_CD;
    --   (V_MFST_TYPE -> Select List on LOV_MFST_TYPES, default 2; window / title / LOAD_ZATCA_LOGOS -> f345 shell)
    -- APEX  : Process "WHEN-NEW-FORM-INSTANCE" (Before Header).
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_REPORT_NO        OUT VARCHAR2,
                                      P_CURR_PORT_NAME   OUT VARCHAR2,
                                      P_MODULE_ID        IN  VARCHAR2,
                                      P_CURR_PORT_CD     IN  VARCHAR2);

    -- =========================================================================
    -- BLOCK CALLING_PARAMETERS  (control block: report parameters)
    -- =========================================================================
    -- Source: CALLING_PARAMETERS.P_PORT_CD.WHEN-VALIDATE-ITEM (SELECT PORT_NAME ... ; ORA-01403 for an unknown port)
    --         + P_LOV_PORT -> REP_LOV_SD_PORTS. The name is the Additional Output of the Popup LOV (rule 3j); this
    --         returns the check only: 'رمز الجمرك غير صحيح' for an unknown port, NULL = OK.
    FUNCTION P_PORT_CD_VALIDATION (P_PORT_CD IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: P_MFST_NBR.KEY-LISTVAL / WHEN-VALIDATE-ITEM (count on VSSL_BLS, 1 -> START_DT, > 1 -> LOV,
    --         0 -> DispArbMsg(1, 130)) and PU CALL_LOV_VSSL_MFSTS ('يجب اختيار الجمرك',
    --         'يجب اختيار نوع المنفست من القائمة', LOV form LOV_VSSL_MFSTS -> :GLOBAL.MFST_NBR / MFST_DT)
    -- APEX  : Popup LOV P8116_P_MFST_NBR on SPSS8116_MANIFESTS (cascading parents port + type, MFST_DT = Additional
    --         Output to P8116_START_DT); no member (spec D2).

    -- =========================================================================
    -- BLOCK TOOLBAR  (PRINT -> page 0 button REPORT_PRINT)
    -- =========================================================================
    -- Source: PU CHECK_VAL (KEY-F4 PRINTER / KEY-F5 SCREEN) - spec D1:
    --   IF :START_DT IS NULL THEN MESSAGE(' يجب إدخال رقم وتاريخ المانفيست '); FTF;
    --   P_CURR_PORT_CD := NVL(:P_PORT_CD, :PARAMETER.P_CURR_PORT_CD);
    --   SELECT COUNT(1) FROM DUAL WHERE EXISTS (VSSL_MFSTS VMF, SHIPS SP, COUNTRIES CNT, SHPG_AGNTS SPA of the
    --   manifest: VMF.MFST_TYPE / PORT_CD = :P_PORT_CD / MFST_NBR / MFST_DT = :START_DT);
    --   0 -> 'لا يوجد سجلات تحقق المطلوب'; else REP.Run_Product(SPSS8116) with P_MODULE_NAME, P_MFST_DT
    --   (TO_CHAR(:START_DT,'MI-MM-RRRR')), P_MFST_NBR, P_MFST_TYPE, P_CURR_PORT_CD, P_PORT_CD, P_REPORT_NO.
    -- APEX  : DA "REPORT_PRINT" (custom event of page 0): FOS, Items to Return P8116_REPORT_URL.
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
    -- Returns the ardpdf link of SPSS8116_ARD.ARD_SPSS8116 (standard 13-c), parameters in the order of
    -- plsql/SPSS2110/SPSS8116_ARD_spec.sql: 1 P_PORT_CD, 2 P_MFST_TYPE, 3 P_MFST_NBR, 4 P_MFST_DT 'YYYY-MM-MI',
    -- 5 P_CURR_PORT_CD, 6 P_MODULE_NAME, 7 P_REPORT_NO. ARD_URL / ARD_DSNAME: SC_PORT_SETTING (SYSOBJ_ID 999,
    -- PORT_CD 99); missing -> error message. Not sent: DESTYPE, PARAMFORM, PRINTJOB, MAXIMIZE (Reports options).
    FUNCTION PRINT_SPSS8116_ARD (p_port_cd       IN VARCHAR2,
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
    -- APEX-DA: [Source: PU V_MFST_TYPE (CG_REF_CODES MFST_TYPES, RV_LOW_VALUE IN (1, 2, 3))] -> Select List
    --          P8116_P_MFST_TYPE on LOV_MFST_TYPES, default 2 (spec D4).
    -- APEX-DA: [Source: P_LOV_PORT -> REP_LOV_SD_PORTS (:GLOBAL.PORT_CD / PORT_NAME)] -> Popup LOV P8116_P_PORT_CD.
    -- APEX-DA: [Source: P_STA_CD / P_DCLTN_STA (no canvas, WHEN-LIST-CHANGED, PU LOAD_LIST)] -> not converted:
    --          not shown in Forms and not sent to the report (spec D6).
    -- APEX-DA: [Source: WHEN-WINDOW-ACTIVATED, PRE-FORM, LOAD_ZATCA_LOGOS, block ZATCA_LOGOS] -> f345 shell.

END SPSS8116;
/
SHOW ERRORS

-- -----------------------------------------------------------------------------
-- Synonym and grants (run as a user allowed to create public synonyms / grant on LIB_APX_USR)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PUBLIC SYNONYM SPSS8116 FOR LIB_APX_USR.SPSS8116;

GRANT EXECUTE ON LIB_APX_USR.SPSS8116 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8116 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8116 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS8116 TO CUSTOMS;
