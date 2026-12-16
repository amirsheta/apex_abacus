-- =============================================================================
-- Package     : SPSS8965             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS8965.fmb (Oracle Forms 12c) - report parameter form of SPSS8965.rdf
--               (تقرير إشعار فسح بضاعة per handling company: import declarations with more than one container
--               whose last X-ray inspection action / result is 5/9, 0/0 or 1/4; Hijri declaration period,
--               declaration number / type / group / status, three action check boxes, handling company)
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS) built from f345
--               page 8965 (SPSS8965) - report page: no search page, no DML
-- Author      : Claude Code
-- Created     : 2026-12-16
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS (items in navigation order)
--               -> BLOCK TOOLBAR (PRINT) -> PROGRAM UNITS (PRINT_SPSS8965_ARD).
-- Report      : SPSS8965.rdf is the ARD package SPSS8965_ARD (plsql/SPSS8965, standard 13-c,
--               scripts/gen_ard_spss_reports.py). REP.Run_Product becomes PRINT_SPSS8965_ARD, which returns the ardpdf
--               link; the page opens it in a new tab (standard 13-b). Report page buttons: PRINT, CLEAR, BACK only.
-- Decisions   : (spec D1) CHECK_VAL (KEY-F5, SCREEN) and PRINT_CHECK_VAL (KEY-PRINT / KEY-F4, PRINTER) differ only in
--               DESTYPE and P_PORT_CNTRCTR_CD (sent by PRINT_CHECK_VAL only): one member PRINT_CHECK_VAL that sends it.
--               The count keeps the Forms text (no handling company filter, as Forms).
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P8965_<ITEM> -> P_<ITEM>; application items keep their name
--               (P_CURR_PORT_CD). Inside SQL a parameter is qualified with its member name.
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no COMMIT / ROLLBACK; no V('...').
-- Owner       : LIB_APX_USR; public synonym SPSS8965 + EXECUTE grants at the end of this file.
--               LIB_APX_USR needs direct grants: SELECT on SD_PORTS, DCLTN_GRPS, PORT_CONTRACTORS, DCLTN_CONTRACTOR_GRP,
--               DECLARATIONS, IMPORTERS, BRKR_MSTR, SEA_DLVY_ORDERS, SEA_DLVY_ITEMS, VSSL_BL_ITEMS, VSSL_CNTNRS,
--               VSSL_CNTNR_INSPCTS; EXECUTE on FORMS_APX.
-- Status      : NOT COMPILED.
-- History     : 2026-12-16 Claude Code 001 Initial migration (report = new ARD package SPSS8965_ARD 001,
--                          ARD_URL / ARD_DSNAME from SC_PORT_SETTING 999 / 99, as SPSS8951)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8965 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8965';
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
    --   PORTS / DCLTN_STA (list items) -> Select Lists on LOV_SD_PORTS / SPSS8965_DECLARATION_STATUSES; :port := TO_CHAR(P_CURR_PORT_CD); P_CURR_PORT_CD <> 99 -> PORT invisible.
    --   (CALLING_PARAMETERS.WHEN-CREATE-RECORD repeats the port name / list / value.)
    --   window / title / LOAD_ZATCA_LOGOS -> f345 shell.
    -- APEX  : Process "WHEN-NEW-FORM-INSTANCE" (Before Header).
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_REPORT_NO        OUT VARCHAR2,
                                      P_PORT             OUT VARCHAR2,
                                      P_CURR_PORT_NAME   OUT VARCHAR2,
                                      P_MODULE_ID        IN  VARCHAR2,
                                      P_CURR_PORT_CD     IN  VARCHAR2);

    -- Source: WHEN-NEW-FORM-INSTANCE: P_CURR_PORT_CD <> 99 -> PORT invisible
    -- APEX  : page-load DA "PORT HIDE" (server condition) of P8965_PORT.
    FUNCTION PORT_IS_VISIBLE (P_CURR_PORT_CD IN VARCHAR2)
       RETURN BOOLEAN;

    -- =========================================================================
    -- BLOCK CALLING_PARAMETERS  (control block: report parameters)
    -- =========================================================================
    -- Source: START_DT / END_DT (Datetime10 Hijri, optional) -> Hijri Text Fields (FORMS_APX.HIJRI_DATE_ERROR).

    -- Source: P_GRP_ID.WHEN-VALIDATE-ITEM
    --   P_GRP_ID given: SELECT GRP_NAME INTO :GRP_NAME FROM DCLTN_GRPS WHERE PORT_CD = P_CURR_PORT_CD AND GRP_ID =
    --   :P_GRP_ID; NO_DATA_FOUND -> NULL (no message, the old name stays in Forms - spec D6: here it is emptied).
    -- APEX  : DA "P_GRP_ID WHEN-VALIDATE-ITEM": FOS, Items to Return P8965_GRP_NAME.
    PROCEDURE P_GRP_ID_VALIDATION (P_GRP_ID         IN  VARCHAR2,
                                   P_CURR_PORT_CD   IN  VARCHAR2,
                                   P_GRP_NAME       OUT VARCHAR2);

    -- Source: PORT_CNTRCTR_CD.WHEN-VALIDATE-ITEM
    --   PORT_CONTRACTORS joined with DCLTN_CONTRACTOR_GRP by PORT_CNTRCTR_CD; any error -> code := NULL and
    --   'رقم شركة المناولة غير صحيح'. The name is the Additional Output of Popup LOV SPSS8965_PORT_CONTRACTORS (rule 3j).
    -- APEX  : DA "PORT_CNTRCTR_CD WHEN-VALIDATE-ITEM": FORMS_APX.CHECK_ERROR(PORT_CNTRCTR_CD_VALIDATION(...)).
    FUNCTION PORT_CNTRCTR_CD_VALIDATION (P_PORT_CNTRCTR_CD IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- BLOCK TOOLBAR  (PRINT -> page 0 button REPORT_PRINT)
    -- =========================================================================
    -- Source: PU CHECK_VAL (KEY-F5) / PU PRINT_CHECK_VAL (KEY-PRINT / KEY-F4) - spec D1:
    --   SELECT COUNT(1) FROM DUAL WHERE EXISTS (the RDF query without VSSL_MFSTS and the handling company filter):
    --   0 -> DispArbMsg(1,100); else REP.Run_Product(SPSS8965) with P_CURR_PORT_CD (:port), P_DCLTN_STA, P_DCLTN_TYPE,
    --   P_DCLTN_NBR, P_GRP_ID, START_DT, END_DT, P_ACT_5_9 / P_ACT_0_0 / P_ACT_1_4, P_PORT_CNTRCTR_CD, P_MODULE_NAME,
    --   P_REPORT_NO (P_MFST_PORT_CD / P_PORT_TYPE are sent by Forms but the RDF has no such parameter).
    -- APEX  : DA "REPORT_PRINT" (custom event of page 0): FOS, Items to Return P8965_REPORT_URL.
    PROCEDURE PRINT_CHECK_VAL (P_PORT              IN  VARCHAR2,
                               P_START_DT          IN  VARCHAR2,
                               P_END_DT            IN  VARCHAR2,
                               P_DCLTN_NBR         IN  VARCHAR2,
                               P_DCLTN_TYPE        IN  VARCHAR2,
                               P_GRP_ID            IN  VARCHAR2,
                               P_DCLTN_STA         IN  VARCHAR2,
                               P_ACT_5_9           IN  VARCHAR2,
                               P_ACT_0_0           IN  VARCHAR2,
                               P_ACT_1_4           IN  VARCHAR2,
                               P_PORT_CNTRCTR_CD   IN  VARCHAR2,
                               P_REPORT_NO         IN  VARCHAR2,
                               P_HERO_TITLE        IN  VARCHAR2,
                               P_CURR_PORT_CD      IN  VARCHAR2,
                               P_REPORT_URL        OUT VARCHAR2);

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================
    -- Source: REP.Run_Product(REPORTS, :PARAMETER.P_REPORT_PATH || :PARAMETER.P_REPORT_FILE, ...)
    -- Returns the ardpdf link of SPSS8965_ARD.ARD_SPSS8965 (standard 13-c), parameters in the order of
    -- plsql/SPSS8965/SPSS8965_ARD_spec.sql: 1 P_CURR_PORT_CD, 2 START_DT (YYYY-MM-MI), 3 END_DT (YYYY-MM-MI),
    -- 4 P_DCLTN_NBR, 5 P_DCLTN_TYPE, 6 P_GRP_ID, 7 P_DCLTN_STA, 8 P_ACT_5_9, 9 P_ACT_0_0, 10 P_ACT_1_4,
    -- 11 P_PORT_CNTRCTR_CD, 12 P_MODULE_NAME, 13 P_REPORT_NO.
    -- ARD_URL / ARD_DSNAME: SC_PORT_SETTING (SYSOBJ_ID 999, PORT_CD 99).
    -- Not sent: DESTYPE, PARAMFORM, PRINTJOB, MAXIMIZE, ORACLE_SHUTDOWN (Reports options).
    FUNCTION PRINT_SPSS8965_ARD (p_curr_port_cd      IN VARCHAR2,
                                 p_start_dt          IN VARCHAR2,
                                 p_end_dt            IN VARCHAR2,
                                 p_dcltn_nbr         IN VARCHAR2,
                                 p_dcltn_type        IN VARCHAR2,
                                 p_grp_id            IN VARCHAR2,
                                 p_dcltn_sta         IN VARCHAR2,
                                 p_act_5_9           IN VARCHAR2,
                                 p_act_0_0           IN VARCHAR2,
                                 p_act_1_4           IN VARCHAR2,
                                 p_port_cntrctr_cd   IN VARCHAR2,
                                 p_module_name       IN VARCHAR2,
                                 p_report_no         IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only)
    -- =========================================================================
    -- APEX-DA: [Source: CNTRCTR_BUT (GO_ITEM + LIST_VALUES)] -> the Popup LOV button.
    -- APEX-DA: [Source: WHEN-WINDOW-ACTIVATED, PRE-FORM, LOAD_ZATCA_LOGOS, block ZATCA_LOGOS] -> f345 shell.

END SPSS8965;
/
SHOW ERRORS

-- -----------------------------------------------------------------------------
-- Synonym and grants (run as a user allowed to create public synonyms / grant on LIB_APX_USR)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PUBLIC SYNONYM SPSS8965 FOR LIB_APX_USR.SPSS8965;

GRANT EXECUTE ON LIB_APX_USR.SPSS8965 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8965 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8965 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS8965 TO CUSTOMS;
