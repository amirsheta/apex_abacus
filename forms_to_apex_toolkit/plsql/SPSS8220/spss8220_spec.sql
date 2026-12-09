-- =============================================================================
-- Package     : SPSS8220             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS8220.fmb (Oracle Forms 12c) - report parameter form of SPSS8220.rdf
--               (تقرير بوالص وكيل شحن أو مالك محدد على رحلة نقل: the transferred BL items of a shipping agent or an
--               owner on one transfer voyage, or on the voyages of a period)
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS) built from f345
--               page 8220 (SPSS8220) - report page: no search page, no DML
-- Author      : Claude Code
-- Created     : 2026-12-09
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS (items in navigation order)
--               -> BLOCK TOOLBAR (PRINT) -> PROGRAM UNITS (PRINT_SPSS8220_ARD).
-- Report      : SPSS8220.rdf is the ARD package SPSS8220_ARD (plsql/SPSS8220, standard 13-c,
--               scripts/gen_ard_spss_reports.py). REP.Run_Product becomes PRINT_SPSS8220_ARD, which returns the ardpdf
--               link; the page opens it in a new tab (standard 13-b). Report page buttons: PRINT, CLEAR, BACK only.
-- Decisions   : (spec D1) KEY-F4 / KEY-F5 call PU CHECK_VAL; PU PRINT_CHECK_VAL (DESTYPE PRINTER, same checks) is
--               not called by any trigger; the page PRINT follows CHECK_VAL.
--               (spec D3) the count adds the source port filter of the report (format trigger R_CG$G_G2).
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P8220_<ITEM> -> P_<ITEM> (P8220_P_PORT_CD -> P_PORT_CD);
--               application items keep their name (P_CURR_PORT_CD, P_SHPG_AGNT_NBR). Hijri dates arrive as text.
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no COMMIT / ROLLBACK; no V('...').
-- Owner       : LIB_APX_USR; public synonym SPSS8220 + EXECUTE grants at the end of this file.
--               LIB_APX_USR needs direct grants: SELECT on SD_PORTS, SHPG_AGNTS, SHPMTS_TRNFR_MFSTS,
--               SHPMTS_TRNFR_ITEMS, VSSL_BLS, BL_OWNERS, SC_PORT_SETTING; EXECUTE on FORMS_APX.
-- Status      : NOT COMPILED.
-- History     : 2026-12-09 Claude Code 001 Initial migration (report = new ARD package SPSS8220_ARD 001)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8220 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8220';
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
    --   SELECT port_name INTO :P_CURR_PORT_NAME FROM SD_PORTS WHERE PORT_CD = :parameter.P_CURR_PORT_CD;
    --   IF :PARAMETER.P_SHPG_AGNT_NBR IS NOT NULL THEN :SHIP_AGENT_NBR := it; SELECT AGNT_ARBC_NAME INTO
    --   :SHMNT_AGNT_NAME ...; SHIP_AGENT_NBR / LOV_SPMT_AGNT / SHMNT_AGNT_NAME ENABLED false (-> read-only item).
    --   P_PORT_CD starts with the user port (spec D2; Forms: empty, CHECK_VAL fell back to P_CURR_PORT_CD).
    -- APEX  : Process "WHEN-NEW-FORM-INSTANCE" (Before Header).
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_REPORT_NO        OUT VARCHAR2,
                                      P_PORT_CD          OUT VARCHAR2,
                                      P_PORT_NAME        OUT VARCHAR2,
                                      P_CURR_PORT_NAME   OUT VARCHAR2,
                                      P_SHIP_AGENT_NBR   OUT VARCHAR2,
                                      P_SHMNT_AGNT_NAME  OUT VARCHAR2,
                                      P_MODULE_ID        IN  VARCHAR2,
                                      P_SHPG_AGNT_NBR    IN  VARCHAR2,
                                      P_CURR_PORT_CD     IN  VARCHAR2);

    -- =========================================================================
    -- BLOCK CALLING_PARAMETERS  (control block: report parameters)
    -- =========================================================================
    -- Source: P_PORT_CD.WHEN-VALIDATE-ITEM: IF :P_PORT_CD IS NULL THEN MESSAGE(' يجب تحديد جمرك المصدر ') ...
    --         (the name SELECT = Additional Output of the Popup LOV P8220_P_PORT_CD on LOV_SD_PORTS).
    -- APEX  : Validation / DA "P_PORT_CD WHEN-VALIDATE-ITEM" (FOS FORMS_APX.CHECK_ERROR).
    FUNCTION P_PORT_CD_VALIDATION (P_PORT_CD IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: VYG_NBR.WHEN-VALIDATE-ITEM: IF :START_DT IS NOT NULL AND :VYG_NBR IS NOT NULL THEN
    --         MESSAGE(' لا يمكن تحديد الفترة والرحلة معا ') (KEY-LISTVAL / ITEM461 -> LOV form LOV_SEA_TRNFR_VYGS =
    --         Popup LOV P8220_VYG_NBR, :GLOBAL.VYG_DT = Additional Output).
    -- APEX  : DA "VYG_NBR WHEN-VALIDATE-ITEM" (FOS FORMS_APX.CHECK_ERROR).
    FUNCTION VYG_NBR_VALIDATION (P_START_DT IN VARCHAR2,
                                 P_VYG_NBR  IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: OWNER_NAME.WHEN-VALIDATE-ITEM (LOV form REP_LOV_BL_OWNERS on '%name%' of the port): free text, the
    --         report filters OWNER_NAME LIKE '%name%' (spec D5); no member.
    -- Source: SHIP_AGENT_NBR.WHEN-VALIDATE-ITEM / KEY-LISTVAL / LOV_SPMT_AGNT (LOV form LOV_SHPG_AGNTS, type 9,
    --         status 2): Popup LOV P8220_SHIP_AGENT_NBR on LOV_SHPG_AGNTS, AGNT_ARBC_NAME = Additional Output; no member.

    -- =========================================================================
    -- BLOCK TOOLBAR  (PRINT -> page 0 button REPORT_PRINT)
    -- =========================================================================
    -- Source: PU CHECK_VAL (KEY-F4 / KEY-F5) - spec D1 / D3:
    --   period or voyage required, not both; owner or agent required; END_DT with the period, VYG_DT with the voyage;
    --   COUNT on SHPMTS_TRNFR_MFSTS / VSSL_BLS / SHPMTS_TRNFR_ITEMS (+ BL_OWNERS when an owner is given) with the
    --   voyage, agent, owner LIKE '%name%' and VYG_DT in the period (FLAG_DT 0) or on the voyage day (FLAG_DT 1);
    --   0 -> 'لا يوجد سجلات تحقق المطلوب'; else REP.Run_Product(SPSS8220).
    -- APEX  : DA "REPORT_PRINT" (custom event of page 0): FOS, Items to Return P8220_REPORT_URL.
    PROCEDURE PRINT_CHECK_VAL (P_PORT_CD          IN  VARCHAR2,
                               P_START_DT         IN  VARCHAR2,
                               P_END_DT           IN  VARCHAR2,
                               P_VYG_NBR          IN  VARCHAR2,
                               P_VYG_DT           IN  VARCHAR2,
                               P_OWNER_NAME       IN  VARCHAR2,
                               P_SHIP_AGENT_NBR   IN  VARCHAR2,
                               P_SHMNT_AGNT_NAME  IN  VARCHAR2,
                               P_REPORT_NO        IN  VARCHAR2,
                               P_HERO_TITLE       IN  VARCHAR2,
                               P_CURR_PORT_CD     IN  VARCHAR2,
                               P_REPORT_URL       OUT VARCHAR2);

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================
    -- Source: REP.Run_Product(REPORTS, :PARAMETER.P_REPORT_PATH || :PARAMETER.P_REPORT_FILE, ...)
    -- Returns the ardpdf link of SPSS8220_ARD.ARD_SPSS8220 (standard 13-c), parameters in the order of
    -- plsql/SPSS8220/SPSS8220_ARD_spec.sql: 1 P_CURR_PORT_CD (source port), 2 FLAG_DT, 3 START_DT, 4 END_DT,
    -- 5 P_VYG_DT (dates 'YYYY-MM-MI'), 6 P_VYG_NBR, 7 P_OWNER_NAME ('%name%'), 8 P_SHPG_AGNT_NBR, 9 P_MODULE_NAME,
    -- 10 P_REPORT_NO. Not sent: DESTYPE, PARAMFORM, PRINTJOB, MAXIMIZE, ORACLE_SHUTDOWN (Reports options) and
    -- P_CURR_PORT_CD2 (not used by the RDF). ARD_URL / ARD_DSNAME: SC_PORT_SETTING (SYSOBJ_ID 999, PORT_CD 99).
    FUNCTION PRINT_SPSS8220_ARD (p_curr_port_cd    IN VARCHAR2,
                                 p_flag_dt         IN VARCHAR2,
                                 p_start_dt        IN VARCHAR2,
                                 p_end_dt          IN VARCHAR2,
                                 p_vyg_dt          IN VARCHAR2,
                                 p_vyg_nbr         IN VARCHAR2,
                                 p_owner_name      IN VARCHAR2,
                                 p_shpg_agnt_nbr   IN VARCHAR2,
                                 p_module_name     IN VARCHAR2,
                                 p_report_no       IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only)
    -- =========================================================================
    -- APEX-DA: [Source: P_PORT_CD.KEY-LISTVAL / P_LOV_PORT (REP_LOV_SD_PORTS)] -> Popup LOV P8220_P_PORT_CD,
    --          PORT_NAME = Additional Output to P8220_P_PORT_NAME.
    -- APEX-DA: [Source: WHEN-WINDOW-ACTIVATED, PRE-FORM, LOAD_ZATCA_LOGOS, block ZATCA_LOGOS] -> f345 shell.

END SPSS8220;
/
SHOW ERRORS

-- -----------------------------------------------------------------------------
-- Synonym and grants (run as a user allowed to create public synonyms / grant on LIB_APX_USR)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PUBLIC SYNONYM SPSS8220 FOR LIB_APX_USR.SPSS8220;

GRANT EXECUTE ON LIB_APX_USR.SPSS8220 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8220 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8220 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS8220 TO CUSTOMS;
