-- =============================================================================
-- Package     : SPSS8240             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS8240.fmb (Oracle Forms 12c) - report parameter form of SPSS8240.rdf
--               (تقرير المركبات الموجودة على رحلة نقل: the vehicles - items without a container whose goods type needs a
--               mark - transferred on one transfer voyage, or on the voyages of a period)
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS) built from f345
--               page 8240 (SPSS8240) - report page: no search page, no DML
-- Author      : Claude Code
-- Created     : 2026-12-10
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS (items in navigation order)
--               -> BLOCK TOOLBAR (PRINT) -> PROGRAM UNITS (PRINT_SPSS8240_ARD).
-- Report      : SPSS8240.rdf is the ARD package SPSS8240_ARD (plsql/SPSS8240, standard 13-c,
--               scripts/gen_ard_spss_reports.py). REP.Run_Product becomes PRINT_SPSS8240_ARD, which returns the ardpdf
--               link; the page opens it in a new tab (standard 13-b). Report page buttons: PRINT, CLEAR, BACK only.
-- Decisions   : (spec D1) KEY-F4 / KEY-F5 call PU CHECK_VAL; PU PRINT_CHECK_VAL (DESTYPE PRINTER, same checks) is
--               not called by any trigger; the page PRINT follows CHECK_VAL.
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P8240_<ITEM> -> P_<ITEM> (P8240_P_PORT_CD -> P_PORT_CD);
--               application items keep their name (P_CURR_PORT_CD). Hijri dates arrive as text.
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no COMMIT / ROLLBACK; no V('...').
-- Owner       : LIB_APX_USR; public synonym SPSS8240 + EXECUTE grants at the end of this file.
--               LIB_APX_USR needs direct grants: SELECT on SD_PORTS, SHPMTS_TRNFR_MFSTS, SHPMTS_TRNFR_ITEMS,
--               VSSL_BLS, VSSL_BL_ITEMS, SEA_GOODS_TYPES, SC_PORT_SETTING; EXECUTE on FORMS_APX.
-- Status      : NOT COMPILED.
-- History     : 2026-12-10 Claude Code 001 Initial migration (report = new ARD package SPSS8240_ARD 001)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8240 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8240';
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
    --   P_PORT_CD starts with the user port (spec D2; Forms: empty, CHECK_VAL fell back to P_CURR_PORT_CD2).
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
    -- Source: P_PORT_CD.WHEN-VALIDATE-ITEM: IF :P_PORT_CD IS NULL THEN MESSAGE(' يجب تحديد جمرك المصدر ') ...
    --         (the name SELECT = Additional Output of the Popup LOV P8240_P_PORT_CD on LOV_SD_PORTS).
    -- APEX  : DA "P_PORT_CD WHEN-VALIDATE-ITEM" (FOS FORMS_APX.CHECK_ERROR).
    FUNCTION P_PORT_CD_VALIDATION (P_PORT_CD IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: VYG_NBR.WHEN-VALIDATE-ITEM: IF :START_DT IS NOT NULL AND :VYG_NBR IS NOT NULL THEN
    --         MESSAGE(' لا يمكن تحديد الفترة والرحلة معا '). VYG_NBR / VYG_DT are typed (no LOV in the form).
    -- APEX  : DA "VYG_NBR WHEN-VALIDATE-ITEM" (FOS FORMS_APX.CHECK_ERROR).
    FUNCTION VYG_NBR_VALIDATION (P_START_DT IN VARCHAR2,
                                 P_VYG_NBR  IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SHIP_AGENT_NBR.WHEN-VALIDATE-ITEM / KEY-LISTVAL / LOV_SPMT_AGNT (LOV form LOV_SHPG_AGNTS, type 9,
    --         status 2): Popup LOV P8240_SHIP_AGENT_NBR on LOV_SHPG_AGNTS, AGNT_ARBC_NAME = Additional Output; no member.

    -- =========================================================================
    -- BLOCK TOOLBAR  (PRINT -> page 0 button REPORT_PRINT)
    -- =========================================================================
    -- Source: PU CHECK_VAL (KEY-F4 / KEY-F5) - spec D1:
    --   period or voyage required; END_DT with the period, VYG_DT with the voyage; source port = :P_PORT_CD or the
    --   user port; COUNT (EXISTS) on SHPMTS_TRNFR_MFSTS / VSSL_BLS / VSSL_BL_ITEMS / SEA_GOODS_TYPES (MARK_REQ 1) /
    --   SHPMTS_TRNFR_ITEMS with voyage, agent (VB), VBI.CNTNR_SEQ IS NULL and VYG_DT in the period (FLAG_DT 0) or on
    --   the voyage day (FLAG_DT 1); 0 -> 'لا يوجد سجلات تحقق المطلوب'; else REP.Run_Product(SPSS8240).
    -- APEX  : DA "REPORT_PRINT" (custom event of page 0): FOS, Items to Return P8240_REPORT_URL.
    PROCEDURE PRINT_CHECK_VAL (P_PORT_CD          IN  VARCHAR2,
                               P_START_DT         IN  VARCHAR2,
                               P_END_DT           IN  VARCHAR2,
                               P_VYG_NBR          IN  VARCHAR2,
                               P_VYG_DT           IN  VARCHAR2,
                               P_SHIP_AGENT_NBR   IN  VARCHAR2,
                               P_REPORT_NO        IN  VARCHAR2,
                               P_HERO_TITLE       IN  VARCHAR2,
                               P_CURR_PORT_CD     IN  VARCHAR2,
                               P_REPORT_URL       OUT VARCHAR2);

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================
    -- Source: REP.Run_Product(REPORTS, :PARAMETER.P_REPORT_PATH || :PARAMETER.P_REPORT_FILE, ...)
    -- Returns the ardpdf link of SPSS8240_ARD.ARD_SPSS8240 (standard 13-c), parameters in the order of
    -- plsql/SPSS8240/SPSS8240_ARD_spec.sql: 1 P_CURR_PORT_CD2 (source port), 2 FLAG_DT, 3 START_DT, 4 END_DT,
    -- 5 P_VYG_DT (dates 'YYYY-MM-MI'), 6 P_VYG_NBR, 7 P_SHPG_AGNT_NBR, 8 P_CURR_PORT_CD (user port),
    -- 9 P_MODULE_NAME, 10 P_REPORT_NO. Not sent: DESTYPE, PARAMFORM, PRINTJOB, MAXIMIZE, ORACLE_SHUTDOWN (Reports
    -- options), P_ADD_WHERE (written in the ARD WHERE).
    -- ARD_URL / ARD_DSNAME: SC_PORT_SETTING (SYSOBJ_ID 999, PORT_CD 99).
    FUNCTION PRINT_SPSS8240_ARD (p_curr_port_cd2   IN VARCHAR2,
                                 p_flag_dt         IN VARCHAR2,
                                 p_start_dt        IN VARCHAR2,
                                 p_end_dt          IN VARCHAR2,
                                 p_vyg_dt          IN VARCHAR2,
                                 p_vyg_nbr         IN VARCHAR2,
                                 p_shpg_agnt_nbr   IN VARCHAR2,
                                 p_curr_port_cd    IN VARCHAR2,
                                 p_module_name     IN VARCHAR2,
                                 p_report_no       IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only)
    -- =========================================================================
    -- APEX-DA: [Source: P_PORT_CD.KEY-LISTVAL / P_LOV_PORT (REP_LOV_SD_PORTS)] -> Popup LOV P8240_P_PORT_CD,
    --          PORT_NAME = Additional Output to P8240_P_PORT_NAME.
    -- APEX-DA: [Source: START_DT / END_DT / VYG_DT Datetime items] -> FOS FORMS_APX.HIJRI_DATE_ERROR on change.
    -- APEX-DA: [Source: WHEN-WINDOW-ACTIVATED, PRE-FORM, LOAD_ZATCA_LOGOS, block ZATCA_LOGOS] -> f345 shell.

END SPSS8240;
/
SHOW ERRORS

-- -----------------------------------------------------------------------------
-- Synonym and grants (run as a user allowed to create public synonyms / grant on LIB_APX_USR)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PUBLIC SYNONYM SPSS8240 FOR LIB_APX_USR.SPSS8240;

GRANT EXECUTE ON LIB_APX_USR.SPSS8240 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8240 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8240 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS8240 TO CUSTOMS;
