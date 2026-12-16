-- =============================================================================
-- Package     : SPSS9202             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS9202.fmb (Oracle Forms 12c) - report parameter form of SPSS9202.rdf
--               (تقرير مختصر عن البوالص المفتحات بالجمرك: BL journal VSSL_BLS_JN rows opened by a support letter
--               + owner changes BL_OWNERS_JN; the form shows only port, declaration number and START_DT)
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS) built from f345
--               page 9202 (SPSS9202) - report page: no search page, no DML
-- Author      : Claude Code
-- Created     : 2026-12-16
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS (items in navigation order)
--               -> BLOCK TOOLBAR (PRINT) -> PROGRAM UNITS (PRINT_SPSS9202_ARD).
-- Report      : SPSS9202.rdf is the ARD package SPSS9202_ARD (plsql/SPSS9202, standard 13-c,
--               scripts/gen_ard_spss_reports.py). REP.Run_Product becomes PRINT_SPSS9202_ARD, which returns the ardpdf
--               link; the page opens it in a new tab (standard 13-b). Report page buttons: PRINT, CLEAR, BACK only.
-- Decisions   : CHECK_VAL (SCREEN) and PRINT_CHECK_VAL (PRINTER) are identical except DESTYPE: one member
--               PRINT_CHECK_VAL. The form code was copied from SPSS9202 and names items the canvas does not hold
--               (END_DT, LETTER_*, SUP_PORT_CD, SUPP_TITLE_CD, USER_ID, MFST_*, BL_*): those are NULL here, and
--               P_ADD_WHERE / MFST_TYPE (NULL -> no row in Forms) are dropped - all manifest types (review D1/D2).
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P9202_<ITEM> -> P_<ITEM>; application items keep their name
--               (P_CURR_PORT_CD). Inside SQL a parameter is qualified with its member name.
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no COMMIT / ROLLBACK; no V('...').
-- Owner       : LIB_APX_USR; public synonym SPSS9202 + EXECUTE grants at the end of this file.
--               LIB_APX_USR needs direct grants: SELECT on SD_PORTS, VSSL_BLS_JN;
--               EXECUTE on FORMS_APX.
-- Status      : NOT COMPILED.
-- History     : 2026-12-16 Claude Code 001 Initial migration (report = new ARD package SPSS9202_ARD 001)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS9202 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS9202';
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
    -- Source: WHEN-NEW-FORM-INSTANCE (business part): REPORT_NO = P_SYS_ID - P_REP_NO; P_CURR_PORT_CD != 99 ->
    --   P_CURR_PORT_NAME, :P_PORT_CD := P_CURR_PORT_CD, port items invisible (MFST_TYPE POPULATE_LIST: no such
    --   item on the canvas - dropped). CALLING_PARAMETERS.WHEN-NEW-RECORD-INSTANCE: same :P_PORT_CD.
    -- APEX  : Process "WHEN-NEW-FORM-INSTANCE" (Before Header).
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_REPORT_NO        OUT VARCHAR2,
                                      P_PORT_CD          OUT VARCHAR2,
                                      P_CURR_PORT_NAME   OUT VARCHAR2,
                                      P_MODULE_ID        IN  VARCHAR2,
                                      P_CURR_PORT_CD     IN  VARCHAR2);

    -- Source: WHEN-NEW-FORM-INSTANCE: P_CURR_PORT_CD != 99 -> P_PORT_CD / P_PORT_NAME / P_LOV_PORT invisible
    -- APEX  : page-load DA "PORT HIDE" (server condition).
    FUNCTION PORT_IS_VISIBLE (P_CURR_PORT_CD IN VARCHAR2)
       RETURN BOOLEAN;

    -- =========================================================================
    -- BLOCK CALLING_PARAMETERS
    -- =========================================================================
    -- Source: P_PORT_CD KEY-LISTVAL -> REP_LOV_SD_PORTS; WHEN-VALIDATE-ITEM name lookup -> Popup LOV with
    --         Additional Output (rule 3j); START_DT WHEN-VALIDATE-ITEM -> FORMS_APX.HIJRI_DATE_ERROR. No member.

    -- =========================================================================
    -- BLOCK TOOLBAR  (PRINT -> page 0 button REPORT_PRINT)
    -- =========================================================================
    -- Source: PU CHECK_VAL / PRINT_CHECK_VAL: V_COUNT (VSSL_BLS_JN, SUPP_LETR_DT >= START_DT) = 0 ->
    --   'لا يوجد سجلات تحقق المطلوب'; REP.Run_Product(SPSS9202) with P_CURR_PORT_CD (:P_PORT_CD), START_DT,
    --   P_MODULE_NAME, P_REPORT_NO (the other parameters name items the form does not hold: NULL).
    -- APEX  : DA "REPORT_PRINT" (custom event of page 0): FOS, Items to Return P9202_REPORT_URL.
    PROCEDURE PRINT_CHECK_VAL (P_PORT_CD        IN  VARCHAR2,
                               P_START_DT       IN  VARCHAR2,
                               P_REPORT_NO      IN  VARCHAR2,
                               P_HERO_TITLE     IN  VARCHAR2,
                               P_CURR_PORT_CD   IN  VARCHAR2,
                               P_REPORT_URL     OUT VARCHAR2);

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================
    -- Source: REP.Run_Product - ardpdf link of SPSS9202_ARD.ARD_SPSS9202 (standard 13-c), parameters in the order
    -- of SPSS9202_ARD_spec.sql: 1 P_CURR_PORT_CD, 2 START_DT (YYYY-MM-MI), 3 P_MODULE_NAME, 4 P_REPORT_NO.
    -- ARD_URL / ARD_DSNAME: SC_PORT_SETTING (SYSOBJ_ID 999, PORT_CD 99).
    FUNCTION PRINT_SPSS9202_ARD (p_curr_port_cd   IN VARCHAR2,
                                 p_start_dt       IN VARCHAR2,
                                 p_module_name    IN VARCHAR2,
                                 p_report_no      IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only)
    -- =========================================================================
    -- APEX-DA: [Source: P_LOV_PORT] -> Popup LOV button.
    -- APEX-DA: [Source: START_DT KEY-LISTVAL / KEY-F4 intrface.Disp_Calendar] -> Hijri item.
    -- APEX-DA: [Source: TITLE.D_DCLTN_NBR] -> page item, not sent to the report (review D3).
    -- APEX-DA: [Source: WHEN-WINDOW-ACTIVATED, PRE-FORM, block ZATCA_LOGOS] -> f345 shell.

END SPSS9202;
/
SHOW ERRORS

CREATE OR REPLACE PUBLIC SYNONYM SPSS9202 FOR LIB_APX_USR.SPSS9202;

GRANT EXECUTE ON LIB_APX_USR.SPSS9202 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS9202 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS9202 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS9202 TO CUSTOMS;
