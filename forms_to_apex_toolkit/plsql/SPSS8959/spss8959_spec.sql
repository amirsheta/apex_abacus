-- =============================================================================
-- Package     : SPSS8959             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS8959.fmb (Oracle Forms 12c) - report parameter form of SPSS8959.rdf: X-ray inspection
--               containers per clearance date (total, X-ray, unloading, percentage) in a Hijri period, all / import
--               only / export only
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS) built from f345
--               page 8958 (SPSS8959) - report page: no search page, no DML
-- Author      : Claude Code
-- Created     : 2026-12-16
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> FORM LEVEL -> BLOCK TOOLBAR (PRINT) -> PROGRAM UNITS (PRINT_SPSS8959_ARD).
-- Report      : SPSS8959.rdf is the ARD package SPSS8959_ARD (plsql/SPSS8959, standard 13-c,
--               scripts/gen_ard_spss_reports.py). REP.Run_Product becomes PRINT_SPSS8959_ARD, which returns the
--               ardpdf link; the page opens it in a new tab (standard 13-b). Buttons: PRINT, CLEAR, BACK.
-- Decisions   : PRINT_CHECK_VAL (SCREEN buttons) and CHECK_VALUE4013 (same + debug alert of SELECT1) are one member
--               PRINT_CHECK_VAL. The Forms EXISTS checks are kept verbatim (spec D3: no port filter).
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P8958_<ITEM> -> P_<ITEM>; application items keep their name
--               (P_CURR_PORT_CD, P_CLASS_CD). Inside SQL a parameter is qualified with its member name.
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no COMMIT / ROLLBACK; no V('...').
-- Owner       : LIB_APX_USR; public synonym SPSS8959 + EXECUTE grants at the end of this file.
--               LIB_APX_USR needs direct grants: SELECT on SD_PORTS, SC_USER_CLASS, VSSL_CNTNRS, VSSL_BL_ITEMS,
--               SEA_DLVY_ITEMS, SEA_DLVY_ORDERS, DECLARATIONS, VSSL_CNTNR_INSPCTS, VSSL_BLS, DCLTN_GATE_TRANS;
--               EXECUTE on FORMS_APX. EXECUTE on FORMS_APX.
-- Status      : NOT COMPILED.
-- History     : 2026-12-16 Claude Code 001 Initial migration (report = new ARD package SPSS8959_ARD 001,
--                          ARD_URL / ARD_DSNAME from SC_PORT_SETTING 999 / 99, as SPSS8958)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8959 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8959';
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
    -- Source: WHEN-NEW-FORM-INSTANCE (business part; the block-level copy on CALLING_PARAMETERS never fires)
    --   :REPORT_NO := :PARAMETER.P_SYS_ID || '-' || :PARAMETER.P_REP_NO;   -> FORMS_APX.REPORT_NUMBER
    --   P_CURR_PORT_CD = 98 -> SC_USER_CLASS.CLASS_ANAME of P_CLASS_CD (no application
    --   item P_USER_TYPE: first class row, spec D5); else SD_PORTS.PORT_NAME;
    --   NO_DATA_FOUND -> NULL.  :GLOBAL.TYPE_REPORT := 1 (KEY-CLRBLK only) - page 0 CLEAR.
    -- APEX  : Process "WHEN-NEW-FORM-INSTANCE" (Before Header).
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_REPORT_NO        OUT VARCHAR2,
                                      P_CURR_PORT_NAME   OUT VARCHAR2,
                                      P_MODULE_ID        IN  VARCHAR2,
                                      P_CURR_PORT_CD     IN  VARCHAR2,
                                      P_CLASS_CD         IN  VARCHAR2);

    -- Source: CALLING_PARAMETERS.START_DT / END_DT (Datetime10 MI-MM-RRRR Hijri; KEY-F4 = Hijri calendar; ON-ERROR
    --         FRM-50025 'التاريخ الهجري المدخل غير صحيح') -> Hijri Text Fields, DA FORMS_APX.HIJRI_DATE_ERROR.
    -- Source: CALLING_PARAMETERS.SELECT1 (Radio Group 0 جميع الحاويات / 1 الوارد فقط / 2 الصادر فقط, initial 0).

    -- =========================================================================
    -- BLOCK TOOLBAR  (PRINT -> page 0 button REPORT_PRINT)
    -- =========================================================================
    -- Source: PU PRINT_CHECK_VAL (PU CHECK_VALUE4013 identical + STR.DISPALERT(:GLOBAL.SELECT1) debug alert):
    --   SELECT1 IN (0, 1): EXISTS import containers (VSSL_CNTNRS / VSSL_BL_ITEMS / SEA_DLVY_ITEMS / SEA_DLVY_ORDERS /
    --   DECLARATIONS, DC.CLRNC_DT in the period); SELECT1 = 2 or (0 and none): EXISTS export containers (VSSL_CNTNRS /
    --   VSSL_CNTNR_INSPCTS / VSSL_BLS / VSSL_BL_ITEMS / DCLTN_GATE_TRANS DGT_TYPE 1, DGT.CLRNC_DT in the period);
    --   none (or NO_DATA_FOUND) -> 'لا يوجد سجلات تحقق المطلوب'; else SPSS8959.rdf with P_CURR_PORT_CD,
    --   P_MODULE_NAME, SELECT1, P_START_DATE / P_END_DATE (MI-MM-RRRR), P_REPORT_NO.
    -- APEX  : DA "REPORT_PRINT" (custom event of page 0): FOS, Items to Return P8959_REPORT_URL.
    PROCEDURE PRINT_CHECK_VAL (P_START_DT       IN  VARCHAR2,
                               P_END_DT         IN  VARCHAR2,
                               P_SELECT1        IN  VARCHAR2,
                               P_MODULE_NAME    IN  VARCHAR2,
                               P_REPORT_NO      IN  VARCHAR2,
                               P_CURR_PORT_CD   IN  VARCHAR2,
                               P_REPORT_URL     OUT VARCHAR2);

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================
    -- Source: REP.Run_Product(REPORTS, :PARAMETER.P_REPORT_PATH || 'SPSS8959', ...)
    -- Returns the ardpdf link of SPSS8959_ARD.ARD_SPSS8959 (1 P_CURR_PORT_CD, 2 P_START_DATE, 3 P_END_DATE, 4 SELECT1,
    -- 5 P_MODULE_NAME, 6 P_REPORT_NO). Dates YYYY-MM-MI. ARD_URL / ARD_DSNAME: SC_PORT_SETTING (SYSOBJ_ID 999, PORT_CD 99).
    -- Not sent: DESTYPE, PARAMFORM, PRINTJOB, MAXIMIZE, ORACLE_SHUTDOWN (Reports options).
    FUNCTION PRINT_SPSS8959_ARD (p_curr_port_cd   IN VARCHAR2,
                                 p_start_date     IN VARCHAR2,
                                 p_end_date       IN VARCHAR2,
                                 p_select1        IN VARCHAR2,
                                 p_module_name    IN VARCHAR2,
                                 p_report_no      IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only)
    -- =========================================================================
    -- APEX-DA: [Source: KEY-CLRBLK (START_DT / END_DT := NULL, GO_ITEM START_DT)] -> page 0 CLEAR.
    -- APEX-DA: [Source: KEY-LISTVAL CLEAR_BLOCK, PU POP_STATUS (list FROM_SUS_LV not on the form)] -> not converted.
    -- APEX-DA: [Source: WHEN-WINDOW-ACTIVATED, PRE-FORM, block ZATCA_LOGOS] -> f345 shell.

END SPSS8959;
/
SHOW ERRORS

-- -----------------------------------------------------------------------------
-- Synonym and grants (run as a user allowed to create public synonyms / grant on LIB_APX_USR)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PUBLIC SYNONYM SPSS8959 FOR LIB_APX_USR.SPSS8959;

GRANT EXECUTE ON LIB_APX_USR.SPSS8959 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8959 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8959 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS8959 TO CUSTOMS;
