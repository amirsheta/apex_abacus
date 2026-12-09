-- =============================================================================
-- Package     : SPSS8270             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS8270.fmb (Oracle Forms 12c) - report parameter form of SPSS8270.rdf
--               (transfer voyages (train) of consignments from one source port in a period: voyage, transfer
--               letter, dates, counts of manifests / BLs / containers / vehicles)
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS) built from f345
--               page 8270 (SPSS8270) - report page: no search page, no DML
-- Author      : Claude Code
-- Created     : 2026-12-10
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS -> BLOCK TOOLBAR (PRINT).
-- Report      : SPSS8270.rdf is the ARD package SPSS8270_ARD (plsql/SPSS8270, standard 13-c,
--               scripts/gen_ard_spss_reports.py). REP.Run_Product becomes the private ard_link, PRINT_CHECK_VAL returns
--               the ardpdf link; the page opens it in a new tab (standard 13-b). Report page buttons: PRINT, CLEAR, BACK.
-- Decisions   : (spec D1) KEY-F4 / KEY-F5 call PU CHECK_VAL; PU PRINT_CHECK_VAL (DESTYPE PRINTER) is not called.
--               (spec D2) P_PORT_CD (source port, required) starts with the user port. (spec D3) the period is
--               compared as the form: 'YYYY-MM-MI'. (spec D4) the report header port = the user port.
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P8270_<ITEM> -> P_<ITEM> (P8270_P_PORT_CD -> P_PORT_CD);
--               application items keep their name (P_CURR_PORT_CD). LOV values stay text; Hijri dates arrive as text.
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no COMMIT / ROLLBACK; no V('...').
-- Owner       : LIB_APX_USR; public synonym SPSS8270 + EXECUTE grants at the end of this file.
--               LIB_APX_USR needs direct grants: SELECT on SD_PORTS, SHPMTS_TRNFR_LETRS, SHPMTS_TRNFR_MFSTS,
--               SHPMTS_TRNFR_ITEMS, VSSL_BL_ITEMS, SEA_GOODS_TYPES,
--               SC_PORT_SETTING; EXECUTE on FORMS_APX.
-- Status      : NOT COMPILED.
-- History     : 2026-12-10 Claude Code 001 Initial migration (report = new ARD package SPSS8270_ARD 001)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8270 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8270';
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
    -- Source: WHEN-NEW-FORM-INSTANCE (business part)
    --   :REPORT_NO := :parameter.p_sys_id || '-' || :parameter.p_rep_no;   -> FORMS_APX.REPORT_NUMBER
    --   SELECT port_name INTO :P_CURR_PORT_NAME FROM SD_PORTS WHERE PORT_CD = :parameter.P_CURR_PORT_CD;
    --   P_PORT_CD starts with the user port (spec D2; Forms: empty and required by WHEN-VALIDATE-ITEM).
    -- APEX  : Process "WHEN-NEW-FORM-INSTANCE" (Before Header).
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_REPORT_NO        OUT VARCHAR2,
                                      P_PORT_CD          OUT VARCHAR2,
                                      P_PORT_NAME        OUT VARCHAR2,
                                      P_CURR_PORT_NAME   OUT VARCHAR2,
                                      P_MODULE_ID        IN  VARCHAR2,
                                      P_CURR_PORT_CD     IN  VARCHAR2);

    -- =========================================================================
    -- BLOCK CALLING_PARAMETERS  (control block: report parameters)
    -- =========================================================================
    -- Source: P_PORT_CD.KEY-LISTVAL / P_LOV_PORT / WHEN-VALIDATE-ITEM (name SELECT): Popup LOV P8270_P_PORT_CD on
    --         LOV_SD_PORTS, PORT_NAME = Additional Output; ' يجب تحديد جمرك المصدر ' when empty = PRINT_CHECK_VAL.
    -- Source: START_DT.WHEN-VALIDATE-ITEM
    --   IF NOT HIJDATE.VALID_HIJ_DATE(HDATE) THEN RAISE FORM_TRIGGER_FAILURE;
    --   IF :START_DT IS NOT NULL AND :END_DT IS NULL THEN :END_DT := :START_DT;
    -- APEX  : DA "START_DT WHEN-VALIDATE-ITEM" (FOS, Items to Return P8270_END_DT).
    --         END_DT.WHEN-VALIDATE-ITEM = FORMS_APX.HIJRI_DATE_ERROR in its DA, no member.
    PROCEDURE START_DT_WHEN_VALIDATE_ITEM (P_START_DT   IN     VARCHAR2,
                                           P_END_DT     IN OUT VARCHAR2);

    -- =========================================================================
    -- BLOCK TOOLBAR  (PRINT -> page 0 button REPORT_PRINT)
    -- =========================================================================
    -- Source: PU CHECK_VAL (KEY-F4 / KEY-F5) - spec D1:
    --   :P_PORT_CD IS NULL -> ' يجب تحديد جمرك المصدر ' (P_PORT_CD.WHEN-VALIDATE-ITEM);
    --   :START_DT IS NULL -> ' يجب إدخال الفترة '; :END_DT IS NULL -> 'يجب إدخال نهاية الفترة';
    --   COUNT (EXISTS) of SHPMTS_TRNFR_LETRS / _MFSTS / _ITEMS / VSSL_BL_ITEMS / SEA_GOODS_TYPES (source port, period
    --   'RRRR-MM-MI'); 0 -> 'لا يوجد سجلات تحقق المطلوب'; else REP.Run_Product(SPSS8270).
    -- APEX  : DA "REPORT_PRINT" (custom event of page 0): FOS, Items to Return P8270_REPORT_URL.
    PROCEDURE PRINT_CHECK_VAL (P_PORT_CD          IN  VARCHAR2,
                               P_START_DT         IN  VARCHAR2,
                               P_END_DT           IN  VARCHAR2,
                               P_REPORT_NO        IN  VARCHAR2,
                               P_HERO_TITLE       IN  VARCHAR2,
                               P_CURR_PORT_CD     IN  VARCHAR2,
                               P_REPORT_URL       OUT VARCHAR2);

    -- =========================================================================
    -- UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only)
    -- =========================================================================
    -- APEX-DA: [Source: START_DT / END_DT KEY-LISTVAL / KEY-F4 (intrface.Disp_Calendar)] -> Hijri date item of the page.
    -- APEX-DA: [Source: :PARAMETER.P_REPORT_FILE2 (SPSS8280.REP), P_CURR_PORT_CD2, FLAG_DT] -> not used (spec D5).
    -- APEX-DA: [Source: WHEN-WINDOW-ACTIVATED, PRE-FORM, LOAD_ZATCA_LOGOS, block ZATCA_LOGOS] -> f345 shell.

END SPSS8270;
/
SHOW ERRORS

-- -----------------------------------------------------------------------------
-- Synonym and grants (run as a user allowed to create public synonyms / grant on LIB_APX_USR)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PUBLIC SYNONYM SPSS8270 FOR LIB_APX_USR.SPSS8270;

GRANT EXECUTE ON LIB_APX_USR.SPSS8270 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8270 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8270 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS8270 TO CUSTOMS;
