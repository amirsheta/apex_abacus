-- =============================================================================
-- Package     : SPSS8427             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS8427.fmb (Oracle Forms 12c) - report parameter form of SPSS8427.rdf
--               (تقرير مفتحات الميناء الجاف خلال فترة, SC_SYSTEM_OBJECTS 4708: items of the transfer-voyage BLs -
--               VSSL_BLS type 1 on SHPMTS_TRNFR_ITEMS - by BL status P_STA_CD and shipment type, transfer voyage
--               unloaded in a Hijri period)
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS) built from f345
--               page 8427 (SPSS8427) - report page: no search page, no DML
-- Author      : Claude Code
-- Created     : 2026-12-15
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS (items in navigation order)
--               -> BLOCK TOOLBAR (PRINT) -> PROGRAM UNITS (PRINT_SPSS8427_ARD).
-- Report      : SPSS8427.rdf is the ARD package SPSS8427_ARD (plsql/SPSS8427, standard 13-c,
--               scripts/gen_ard_spss_reports.py). REP.Run_Product becomes PRINT_SPSS8427_ARD, which returns the ardpdf
--               link; the page opens it in a new tab (standard 13-b). Report page buttons: PRINT, CLEAR, BACK only.
-- Decisions   : (review D1) KEY-F5 -> CHECK_VAL (SCREEN), KEY-F4 -> PRINT_CHECK_VAL (PRINTER), same code: one PRINT.
--               (review D2) Forms: P_PORT_CD empty -> fixed :PARAMETER.P_CURR_PORT_CD2 = 30, count on
--               VB.PORT_CD BETWEEN 1 AND 100, RDF without port. Here: VB.PORT_CD = the port (user port outside head
--               office, required at head office) in the count and the report.
--               (review D3) the count uses the predicate of the report (Forms counted statuses 4 / 5 / 6 as 3).
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P8427_<ITEM> -> P_<ITEM>; application items keep their name
--               (P_CURR_PORT_CD). Inside SQL a parameter is qualified with its member name. LOV / list values stay
--               text (TRIM only). Hijri dates arrive as text in FORMS_APX.HIJRI_DATE_FORMAT.
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no COMMIT / ROLLBACK; no V('...').
-- Owner       : LIB_APX_USR; public synonym SPSS8427 + EXECUTE grants at the end of this file.
--               LIB_APX_USR needs direct grants: SELECT on SD_PORTS, VSSL_BLS, VSSL_BL_ITEMS, VSSL_MFSTS, VSSL_CNTNRS,
--               SHIPS, SHPG_AGNTS, BL_OWNERS, PKG_TYPES, SEA_GOODS_TYPES, SHPMTS_TRNFR_ITEMS, SHPMTS_TRNFR_MFSTS,
--               SHPMTS_TRNFR_LETRS, SEA_DLVY_ITEMS, SEA_DLVY_ORDERS, DECLARATIONS; EXECUTE on FORMS_APX.
-- Status      : NOT COMPILED.
-- History     : 2026-12-15 Claude Code 001 Initial migration (report = new ARD package SPSS8427_ARD 001,
--                          ARD_URL / ARD_DSNAME from SC_PORT_SETTING 999 / 99, as SPSS8110)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8427 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8427';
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
    --   :REPORT_NO := :PARAMETER.P_SYS_ID || '-' || :PARAMETER.P_REP_NO;   -> FORMS_APX.REPORT_NUMBER
    --   IF P_CURR_PORT_CD != 99 THEN SELECT PORT_NAME INTO :P_CURR_PORT_NAME; P_LOV_PORT / P_PORT_NAME / P_PORT_CD
    --      invisible ELSE :P_CURR_PORT_NAME := NULL;  (P_PORT_CD := the user port here - review D2)
    --   populate_list_with_query LIST_SHPMT (CG_REF_CODES SHPMT_TYPE) -> shared LOV LOV_SHPMT_TYPE.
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
    -- Source: PU CHECK_VAL (KEY-F5, SCREEN) / PU PRINT_CHECK_VAL (KEY-F4, PRINTER) - same code (review D1):
    --   START_DT / END_DT required ('يجب إدخال الفترة'); TRAN_SELECT / ADD_WHERE by P_STA_CD (binds here);
    --   P_CURR_PORT_CD := NVL(:P_PORT_CD, P_CURR_PORT_CD2) (review D2); EXISTS of items in the period
    --   (review D3); 0 -> 'لا يوجد سجلات تحقق المطلوب'; else REP.Run_Product(SPSS8427) with P_STA_CD, P_LIST_SHPMT,
    --   START_DT / END_DT (Hijri), P_CURR_PORT_CD, P_CURR_PORT_CD2, P_MODULE_NAME, P_REPORT_NO.
    -- APEX  : DA "REPORT_PRINT" (custom event of page 0): FOS, Items to Return P8427_REPORT_URL.
    PROCEDURE PRINT_CHECK_VAL (P_PORT_CD        IN  VARCHAR2,
                               P_STA_CD         IN  VARCHAR2,
                               P_LIST_SHPMT     IN  VARCHAR2,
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
    -- Returns the ardpdf link of SPSS8427_ARD.ARD_SPSS8427 (standard 13-c), parameters in the order of
    -- plsql/SPSS8427/SPSS8427_ARD_spec.sql: 1 P_CURR_PORT_CD2 (filter), 2 P_STA_CD, 3 P_LIST_SHPMT,
    -- 4 START_DT / 5 END_DT Hijri 'YYYY-MM-MI', 6 P_CURR_PORT_CD (user port), 7 P_MODULE_NAME, 8 P_REPORT_NO.
    -- ARD_URL / ARD_DSNAME: SC_PORT_SETTING (SYSOBJ_ID 999, PORT_CD 99); missing -> error message.
    -- Not sent: DESTYPE, PARAMFORM, PRINTJOB, MAXIMIZE, ORACLE_SHUTDOWN (Reports options), P_STA_CD1 / P_ADD_WHERE
    -- (lexical SQL text, replaced by binds on P_STA_CD).
    FUNCTION PRINT_SPSS8427_ARD (p_curr_port_cd2 IN VARCHAR2,
                                 p_sta_cd        IN VARCHAR2,
                                 p_list_shpmt    IN VARCHAR2,
                                 p_start_dt      IN VARCHAR2,
                                 p_end_dt        IN VARCHAR2,
                                 p_curr_port_cd  IN VARCHAR2,
                                 p_module_name   IN VARCHAR2,
                                 p_report_no     IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only)
    -- =========================================================================
    -- APEX-DA: [Source: P_LOV_PORT -> REP_LOV_SD_PORTS (:GLOBAL.PORT_CD / PORT_NAME)] -> Popup LOV P8427_P_PORT_CD.
    -- APEX-DA: [Source: START_DT / END_DT KEY-LISTVAL / KEY-F4 calendars, WHEN-VALIDATE-ITEM VALID_HIJ_DATE] ->
    --          Hijri text items + DA FORMS_APX.HIJRI_DATE_ERROR.
    -- APEX-DA: [Source: KEY-PRINT = NULL] -> no own key; page 0 PRINT.
    -- APEX-DA: [Source: WHEN-WINDOW-ACTIVATED, PRE-FORM, LOAD_ZATCA_LOGOS, block ZATCA_LOGOS] -> f345 shell.

END SPSS8427;
/
SHOW ERRORS

-- -----------------------------------------------------------------------------
-- Synonym and grants (run as a user allowed to create public synonyms / grant on LIB_APX_USR)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PUBLIC SYNONYM SPSS8427 FOR LIB_APX_USR.SPSS8427;

GRANT EXECUTE ON LIB_APX_USR.SPSS8427 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8427 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8427 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS8427 TO CUSTOMS;
