-- =============================================================================
-- Package     : SPSS8967             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS8967.fmb (Oracle Forms 12c) - report parameter form of SPSS8967.rdf
--               (تقرير نتيجة فحص اشعة: containers of one import manifest (number + Hijri date) whose last X-ray
--               inspection action / result is 5/9 or 5/8, 0/0 or 1/4, per handling company; port, manifest date,
--               manifest number, six action check boxes, handling company)
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS) built from f345
--               page 8967 (SPSS8967) - report page: no search page, no DML
-- Author      : Claude Code
-- Created     : 2026-12-16
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS (items in navigation order)
--               -> BLOCK TOOLBAR (PRINT) -> PROGRAM UNITS (PRINT_SPSS8967_ARD).
-- Report      : SPSS8967.rdf is the ARD package SPSS8967_ARD (plsql/SPSS8967, standard 13-c,
--               scripts/gen_ard_spss_reports.py). REP.Run_Product becomes PRINT_SPSS8967_ARD, which returns the ardpdf
--               link; the page opens it in a new tab (standard 13-b). Report page buttons: PRINT, CLEAR, BACK only.
-- Decisions   : (spec D1) CHECK_VAL (KEY-F5, SCREEN) and PRINT_CHECK_VAL (KEY-PRINT / KEY-F4, PRINTER) differ only in
--               DESTYPE and P_PORT_CNTRCTR_CD (sent by PRINT_CHECK_VAL only): one member PRINT_CHECK_VAL that sends it.
--               No count check: CHECK_VAL / PRINT_CHECK_VAL of SPSS8967 run the report directly.
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P8967_<ITEM> -> P_<ITEM>; application items keep their name
--               (P_CURR_PORT_CD). Inside SQL a parameter is qualified with its member name.
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no COMMIT / ROLLBACK; no V('...').
-- Owner       : LIB_APX_USR; public synonym SPSS8967 + EXECUTE grants at the end of this file.
--               LIB_APX_USR needs direct grants: SELECT on SD_PORTS, PORT_CONTRACTORS, DCLTN_CONTRACTOR_GRP;
--               EXECUTE on FORMS_APX.
-- Status      : NOT COMPILED.
-- History     : 2026-12-16 Claude Code 001 Initial migration (report = new ARD package SPSS8967_ARD 001,
--                          ARD_URL / ARD_DSNAME from SC_PORT_SETTING 999 / 99, as SPSS8966)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8967 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8967';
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
    --   SELECT port_name INTO :PORT_title FROM SD_PORTS WHERE PORT_CD = P_CURR_PORT_CD;   -> hero
    --   PORTS (list item) -> Select List on LOV_SD_PORTS; :port := TO_CHAR(P_CURR_PORT_CD); P_CURR_PORT_CD <> 99 ->
    --   PORT invisible. (CALLING_PARAMETERS.WHEN-CREATE-RECORD repeats the port name / list / value.)
    --   window / title / LOAD_ZATCA_LOGOS -> f345 shell.
    -- APEX  : Process "WHEN-NEW-FORM-INSTANCE" (Before Header).
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_REPORT_NO        OUT VARCHAR2,
                                      P_PORT             OUT VARCHAR2,
                                      P_CURR_PORT_NAME   OUT VARCHAR2,
                                      P_MODULE_ID        IN  VARCHAR2,
                                      P_CURR_PORT_CD     IN  VARCHAR2);

    -- Source: WHEN-NEW-FORM-INSTANCE: P_CURR_PORT_CD <> 99 -> PORT invisible
    -- APEX  : page-load DA "PORT HIDE" (server condition) of P8967_PORT.
    FUNCTION PORT_IS_VISIBLE (P_CURR_PORT_CD IN VARCHAR2)
       RETURN BOOLEAN;

    -- =========================================================================
    -- BLOCK CALLING_PARAMETERS  (control block: report parameters)
    -- =========================================================================
    -- Source: P_MFST_DT (Datetime10 Hijri, Required) -> Hijri Text Field (FORMS_APX.HIJRI_DATE_ERROR).
    -- Source: P_MFST_NBR + LOV_MFST_NBR (PU CALL_MFST_LOV -> LOV form LOV_VSSL_MFSTS_REP) -> Popup LOV, :GLOBAL.MFST_DT
    --         -> Additional Output P8967_P_MFST_DT (spec D2).

    -- Source: PORT_CNTRCTR_CD.WHEN-VALIDATE-ITEM
    --   SELECT PORT_CNTRCTR_ANAME FROM PORT_CONTRACTORS P1, DCLTN_CONTRACTOR_GRP P2 WHERE P1.PORT_CNTRCTR_CD =
    --   P2.PORT_CNTRCTR_CD AND P1.PORT_CNTRCTR_CD = :PORT_CNTRCTR_CD; any error (0 / more rows) -> code := NULL and
    --   'رقم شركة المناولة غير صحيح'. The name is the Additional Output of Popup LOV SPSS8967_PORT_CONTRACTORS (rule 3j).
    -- APEX  : DA "PORT_CNTRCTR_CD WHEN-VALIDATE-ITEM": FORMS_APX.CHECK_ERROR(PORT_CNTRCTR_CD_VALIDATION(...)).
    FUNCTION PORT_CNTRCTR_CD_VALIDATION (P_PORT_CNTRCTR_CD IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- BLOCK TOOLBAR  (PRINT -> page 0 button REPORT_PRINT)
    -- =========================================================================
    -- Source: PU CHECK_VAL (KEY-F5) / PU PRINT_CHECK_VAL (KEY-PRINT / KEY-F4) - spec D1:
    --   REP.Run_Product(SPSS8967) with P_CURR_PORT_CD (:port), P_MFST_NBR, P_MFST_DT (TO_CHAR 'MI-MM-YYYY'),
    --   P_ACT_5_9 / P_ACT_0_0 / P_ACT_1_4 / P_ACT_1_1 / P_ACT_1_2 / P_ACT_NOT_5_9 (check boxes of blocks
    --   CALLING_PARAMETERS and TITLE), P_PORT_CNTRCTR_CD, P_MODULE_NAME, P_REPORT_NO. P_MFST_PORT_CD (34 -> 30) and
    --   P_PORT_TYPE are sent by Forms but are no RDF parameters: not sent (spec D5).
    -- APEX  : DA "REPORT_PRINT" (custom event of page 0): FOS, Items to Return P8967_REPORT_URL.
    PROCEDURE PRINT_CHECK_VAL (P_PORT              IN  VARCHAR2,
                               P_MFST_DT           IN  VARCHAR2,
                               P_MFST_NBR          IN  VARCHAR2,
                               P_ACT_5_9           IN  VARCHAR2,
                               P_ACT_0_0           IN  VARCHAR2,
                               P_ACT_1_4           IN  VARCHAR2,
                               P_ACT_1_1           IN  VARCHAR2,
                               P_ACT_1_2           IN  VARCHAR2,
                               P_ACT_NOT_5_9       IN  VARCHAR2,
                               P_PORT_CNTRCTR_CD   IN  VARCHAR2,
                               P_REPORT_NO         IN  VARCHAR2,
                               P_HERO_TITLE        IN  VARCHAR2,
                               P_CURR_PORT_CD      IN  VARCHAR2,
                               P_REPORT_URL        OUT VARCHAR2);

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================
    -- Source: REP.Run_Product(REPORTS, :PARAMETER.P_REPORT_PATH || :PARAMETER.P_REPORT_FILE, ...)
    -- Returns the ardpdf link of SPSS8967_ARD.ARD_SPSS8967 (standard 13-c), parameters in the order of
    -- plsql/SPSS8967/SPSS8967_ARD_spec.sql: 1 P_CURR_PORT_CD, 2 P_MFST_DT (YYYY-MM-MI), 3 P_MFST_NBR, 4 P_ACT_5_9,
    -- 5 P_ACT_0_0, 6 P_ACT_1_4, 7 P_ACT_1_1, 8 P_ACT_1_2, 9 P_ACT_NOT_5_9, 10 P_PORT_CNTRCTR_CD, 11 P_MODULE_NAME,
    -- 12 P_REPORT_NO.
    -- ARD_URL / ARD_DSNAME: SC_PORT_SETTING (SYSOBJ_ID 999, PORT_CD 99).
    -- Not sent: DESTYPE, PARAMFORM, PRINTJOB, MAXIMIZE, ORACLE_SHUTDOWN (Reports options).
    FUNCTION PRINT_SPSS8967_ARD (p_curr_port_cd      IN VARCHAR2,
                                 p_mfst_dt           IN VARCHAR2,
                                 p_mfst_nbr          IN VARCHAR2,
                                 p_act_5_9           IN VARCHAR2,
                                 p_act_0_0           IN VARCHAR2,
                                 p_act_1_4           IN VARCHAR2,
                                 p_act_1_1           IN VARCHAR2,
                                 p_act_1_2           IN VARCHAR2,
                                 p_act_not_5_9       IN VARCHAR2,
                                 p_port_cntrctr_cd   IN VARCHAR2,
                                 p_module_name       IN VARCHAR2,
                                 p_report_no         IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only)
    -- =========================================================================
    -- APEX-DA: [Source: CNTRCTR_BUT (GO_ITEM + LIST_VALUES), LOV_MFST_NBR (CALL_MFST_LOV)] -> the Popup LOV buttons.
    -- APEX-DA: [Source: WHEN-WINDOW-ACTIVATED, PRE-FORM, LOAD_ZATCA_LOGOS, block ZATCA_LOGOS] -> f345 shell.

END SPSS8967;
/
SHOW ERRORS

-- -----------------------------------------------------------------------------
-- Synonym and grants (run as a user allowed to create public synonyms / grant on LIB_APX_USR)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PUBLIC SYNONYM SPSS8967 FOR LIB_APX_USR.SPSS8967;

GRANT EXECUTE ON LIB_APX_USR.SPSS8967 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8967 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8967 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS8967 TO CUSTOMS;
