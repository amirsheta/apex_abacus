-- =============================================================================
-- Package     : SPSS8953             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS8953.fmb (Oracle Forms 12c) - report parameter form of SPSS8953.rdf
--               (تقرير بجميع الحاويات التي تم فحصها بالأشعة بواسطة معاين محدد: every container X-rayed
--               (INSPCT_ACTN_CD 1) by one inspector in a Hijri inspection period, import and export manifests,
--               grouped by inspector)
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS) built from f345
--               page 8953 (SPSS8953) - report page: no search page, no DML
-- Author      : Claude Code
-- Created     : 2026-12-16
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS (items in navigation order)
--               -> BLOCK TOOLBAR (PRINT) -> PROGRAM UNITS (PRINT_SPSS8953_ARD).
-- Report      : SPSS8953.rdf is the ARD package SPSS8953_ARD (plsql/SPSS8953, standard 13-c,
--               scripts/gen_ard_spss_reports.py). REP.Run_Product becomes PRINT_SPSS8953_ARD, which returns the ardpdf
--               link; the page opens it in a new tab (standard 13-b). Report page buttons: PRINT, CLEAR, BACK only.
-- Decisions   : CHECK_VAL (KEY-F4 / KEY-F5, SCREEN) and PRINT_CHECK_VAL (KEY-PRINT, PRINTER) are identical except
--               DESTYPE: one member PRINT_CHECK_VAL. (spec D2) the Forms row check joined DO / BL tables that the
--               RDF does not need (and USER_PORT_CD the RDF comments out); here the check reads
--               VSSL_CNTNR_INSPCTS with the RDF filters only.
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P8953_<ITEM> -> P_<ITEM>; application items keep their name
--               (P_CURR_PORT_CD). Inside SQL a parameter is qualified with its member name.
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no COMMIT / ROLLBACK; no V('...').
-- Owner       : LIB_APX_USR; public synonym SPSS8953 + EXECUTE grants at the end of this file.
--               LIB_APX_USR needs direct grants: SELECT on SD_PORTS, SC_USERS, INSPTR_GRPS, VSSL_CNTNR_INSPCTS; EXECUTE on FORMS_APX.
-- Status      : NOT COMPILED.
-- History     : 2026-12-16 Claude Code 001 Initial migration (report = new ARD package SPSS8953_ARD 001,
--                          ARD_URL / ARD_DSNAME from SC_PORT_SETTING 999 / 99, as SPSS8952)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8953 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8953';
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
    -- Source: WHEN-NEW-FORM-INSTANCE (business part)
    --   :REPORT_NO := :parameter.p_sys_id || '-' || :parameter.p_rep_no;   -> FORMS_APX.REPORT_NUMBER
    --   IF :PARAMETER.P_CURR_PORT_CD != 99 THEN SELECT PORT_NAME INTO :P_CURR_PORT_NAME ...; :P_PORT_CD := P_CURR_PORT_CD;
    --      P_LOV_PORT / P_PORT_NAME / P_PORT_CD invisible; ELSE :P_CURR_PORT_NAME := NULL; END IF;
    --   LOAD_ZATCA_LOGOS, window / title -> f345 shell.
    -- Source: CALLING_PARAMETERS.WHEN-NEW-RECORD-INSTANCE (same :P_PORT_CD := P_CURR_PORT_CD outside head office).
    -- APEX  : Process "WHEN-NEW-FORM-INSTANCE" (Before Header).
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_REPORT_NO        OUT VARCHAR2,
                                      P_PORT_CD          OUT VARCHAR2,
                                      P_CURR_PORT_NAME   OUT VARCHAR2,
                                      P_MODULE_ID        IN  VARCHAR2,
                                      P_CURR_PORT_CD     IN  VARCHAR2);

    -- Source: WHEN-NEW-FORM-INSTANCE: P_CURR_PORT_CD != 99 -> P_PORT_CD / P_PORT_NAME / P_LOV_PORT invisible
    -- APEX  : page-load DA "PORT HIDE" (server condition) of P8953_P_PORT_CD / P8953_P_PORT_NAME.
    FUNCTION PORT_IS_VISIBLE (P_CURR_PORT_CD IN VARCHAR2)
       RETURN BOOLEAN;

    -- =========================================================================
    -- BLOCK CALLING_PARAMETERS  (control block: report parameters)
    -- =========================================================================
    -- Source: P_PORT_CD.KEY-LISTVAL / P_LOV_PORT -> REP_LOV_SD_PORTS; WHEN-VALIDATE-ITEM SELECT PORT_NAME
    --         -> Popup LOV LOV_SD_PORTS, name = Additional Output (rule 3j); no member.
    -- Source: START_DT / END_DT (Datetime10 Hijri; WHEN-VALIDATE-ITEM HIJDATE.VALID_HIJ_DATE) -> Hijri Text Fields.
    -- Source: P_USER_ID.KEY-LISTVAL / P_USER_LOV -> LOV form LOV_INSPECTORS -> Popup LOV SPSS8953_INSPECTORS
    --         (LOV_APX.LOV_INSPECTORS), USR_ANAME = Additional Output.
    -- Source: P_USER_ID.WHEN-VALIDATE-ITEM
    --   SELECT USR_ANAME INTO :P_USER_NAME FROM SC_USERS WHERE USER_ID IN (SELECT USER_ID FROM INSPTR_GRPS
    --   WHERE USER_ID = :P_USER_ID); NO_DATA_FOUND -> DispArbMsg(1,120).
    --   The name is the Additional Output (rule 3j): only the check is kept. NULL = valid.
    -- APEX  : DA "P_USER_ID WHEN-VALIDATE-ITEM": FORMS_APX.CHECK_ERROR(USER_ID_VALIDATION(...)).
    FUNCTION USER_ID_VALIDATION (P_USER_ID IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- BLOCK TOOLBAR  (PRINT -> page 0 button REPORT_PRINT)
    -- =========================================================================
    -- Source: PU CHECK_VAL (KEY-F4 / KEY-F5; PU PRINT_CHECK_VAL of KEY-PRINT identical but DESTYPE PRINTER):
    --   START_DT / END_DT both given and END_DT < START_DT -> DispArbMsg(1,50);
    --   P_USER_ID empty -> DispArbMsg(1,120);
    --   port: head office -> :P_PORT_CD, else P_CURR_PORT_CD; V_MFST_PORT_CD = port, 34 -> 30;
    --   V_COUNT = rows of the inspector in the period (spec D2) = 0 -> 'لا يوجد سجلات تحقق المطلوب';
    --   REP.Run_Product(SPSS8953) with P_CURR_PORT_CD (:P_PORT_CD), START_DT, END_DT, P_USER_ID, P_REPORT_NO,
    --   P_MODULE_NAME, P_MFST_PORT_CD.
    -- APEX  : DA "REPORT_PRINT" (custom event of page 0): FOS, Items to Return P8953_REPORT_URL.
    PROCEDURE PRINT_CHECK_VAL (P_PORT_CD        IN  VARCHAR2,
                               P_START_DT       IN  VARCHAR2,
                               P_END_DT         IN  VARCHAR2,
                               P_USER_ID        IN  VARCHAR2,
                               P_REPORT_NO      IN  VARCHAR2,
                               P_HERO_TITLE     IN  VARCHAR2,
                               P_CURR_PORT_CD   IN  VARCHAR2,
                               P_REPORT_URL     OUT VARCHAR2);

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================
    -- Source: REP.Run_Product(REPORTS, :PARAMETER.P_REPORT_PATH || :PARAMETER.P_REPORT_FILE, ...)
    -- Returns the ardpdf link of SPSS8953_ARD.ARD_SPSS8953 (standard 13-c), parameters in the order of
    -- plsql/SPSS8953/SPSS8953_ARD_spec.sql: 1 P_MFST_PORT_CD, 2 P_CURR_PORT_CD, 3 START_DT (YYYY-MM-MI),
    -- 4 END_DT (YYYY-MM-MI), 5 P_USER_ID, 6 P_MODULE_NAME, 7 P_REPORT_NO.
    -- ARD_URL / ARD_DSNAME: SC_PORT_SETTING (SYSOBJ_ID 999, PORT_CD 99).
    -- Not sent: DESTYPE, PARAMFORM, PRINTJOB, MAXIMIZE, ORACLE_SHUTDOWN (Reports options).
    FUNCTION PRINT_SPSS8953_ARD (p_mfst_port_cd   IN VARCHAR2,
                                 p_curr_port_cd   IN VARCHAR2,
                                 p_start_dt       IN VARCHAR2,
                                 p_end_dt         IN VARCHAR2,
                                 p_user_id        IN VARCHAR2,
                                 p_module_name    IN VARCHAR2,
                                 p_report_no      IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only)
    -- =========================================================================
    -- APEX-DA: [Source: P_USER_ID.WHEN-NEW-ITEM-INSTANCE SET_ITEM_PROPERTY DIRECTION LEFT_TO_RIGHT] -> f345 item.
    -- APEX-DA: [Source: P_USER_LOV (GO_ITEM + LIST_VALUES)] -> the Popup LOV button.
    -- APEX-DA: [Source: WHEN-WINDOW-ACTIVATED, PRE-FORM, block ZATCA_LOGOS] -> f345 shell.

END SPSS8953;
/
SHOW ERRORS

-- -----------------------------------------------------------------------------
-- Synonym and grants (run as a user allowed to create public synonyms / grant on LIB_APX_USR)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PUBLIC SYNONYM SPSS8953 FOR LIB_APX_USR.SPSS8953;

GRANT EXECUTE ON LIB_APX_USR.SPSS8953 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8953 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8953 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS8953 TO CUSTOMS;
