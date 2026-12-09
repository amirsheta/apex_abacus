-- =============================================================================
-- Package     : SPSS8250             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS8250.fmb (Oracle Forms 12c) - report parameter form of SPSS8250.rdf
--               (the letter of one sea delivery order transferred to the dry port: DO, BL, transfer voyage, items /
--               containers; menu title of the form: P_MODULE_NAME)
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS) built from f345
--               page 8250 (SPSS8250) - report page: no search page, no DML
-- Author      : Claude Code
-- Created     : 2026-12-10
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS -> BLOCK TOOLBAR (PRINT).
-- Report      : SPSS8250.rdf is the ARD package SPSS8250_ARD (plsql/SPSS8250, standard 13-c,
--               scripts/gen_ard_spss_reports.py). REP.Run_Product becomes the private ard_link, PRINT_CHECK_VAL returns
--               the ardpdf link; the page opens it in a new tab (standard 13-b). Report page buttons: PRINT, CLEAR, BACK.
-- Decisions   : (spec D1) KEY-F4 / KEY-F5 call PU CHECK_VAL; PU PRINT_CHECK_VAL (DESTYPE PRINTER) is not called.
--               (spec D2) P_PORT_CD starts with the user port. (spec D3) DO_ISS_DT compared by day ('YYYY-MM-MI').
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P8250_<ITEM> -> P_<ITEM> (P8250_P_PORT_CD -> P_PORT_CD);
--               application items keep their name (P_CURR_PORT_CD). LOV values stay text; Hijri dates arrive as text.
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no COMMIT / ROLLBACK; no V('...').
-- Owner       : LIB_APX_USR; public synonym SPSS8250 + EXECUTE grants at the end of this file.
--               LIB_APX_USR needs direct grants: SELECT on SD_PORTS, SEA_DLVY_ORDERS, SEA_DLVY_ITEMS, BL_OWNERS,
--               SC_PORT_SETTING; EXECUTE on FORMS_APX.
-- Status      : NOT COMPILED.
-- History     : 2026-12-10 Claude Code 001 Initial migration (report = new ARD package SPSS8250_ARD 001)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8250 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8250';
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
    --   P_PORT_CD starts with the user port (spec D2; Forms: empty, CHECK_VAL / the DO LOV fell back to it).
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
    -- Source: P_PORT_CD.KEY-LISTVAL / P_LOV_PORT / WHEN-VALIDATE-ITEM (name SELECT): Popup LOV P8250_P_PORT_CD on
    --         LOV_SD_PORTS, PORT_NAME = Additional Output; no member.
    -- Source: SHIP_AGENT_NBR.KEY-LISTVAL / LOV_SPMT_AGNT / WHEN-VALIDATE-ITEM (name SELECT): Popup LOV
    --         P8250_SHIP_AGENT_NBR on LOV_SHPG_AGNTS, AGNT_ARBC_NAME = Additional Output; no member.
    -- Source: DO_NBR.KEY-LISTVAL / ITEM461 (LOV form LOV_SEA_DLVY_ORDERS: port, agent): Popup LOV P8250_DO_NBR on
    --         LOV_APX.LOV_SEA_DELIVERY_ORDERS (042), DO_ISS_DT = Additional Output; no member.

    -- =========================================================================
    -- BLOCK TOOLBAR  (PRINT -> page 0 button REPORT_PRINT)
    -- =========================================================================
    -- Source: PU CHECK_VAL (KEY-F4 / KEY-F5) - spec D1:
    --   port = :P_PORT_CD or the user port; COUNT (EXISTS) of the delivery order (port, DO, agent, date) with its
    --   items and BL owner; 0 -> 'لا يوجد سجلات تحقق المطلوب'; else REP.Run_Product(SPSS8250).
    -- APEX  : DA "REPORT_PRINT" (custom event of page 0): FOS, Items to Return P8250_REPORT_URL.
    PROCEDURE PRINT_CHECK_VAL (P_PORT_CD          IN  VARCHAR2,
                               P_SHIP_AGENT_NBR   IN  VARCHAR2,
                               P_DO_NBR           IN  VARCHAR2,
                               P_DO_ISS_DT        IN  VARCHAR2,
                               P_REPORT_NO        IN  VARCHAR2,
                               P_HERO_TITLE       IN  VARCHAR2,
                               P_CURR_PORT_CD     IN  VARCHAR2,
                               P_REPORT_URL       OUT VARCHAR2);

    -- =========================================================================
    -- UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only)
    -- =========================================================================
    -- APEX-DA: [Source: DO_NBR.KEY-LISTVAL EXECUTE_QUERY(NO_VALIDATE)] -> nothing (control block, no query).
    -- APEX-DA: [Source: WHEN-WINDOW-ACTIVATED, PRE-FORM, LOAD_ZATCA_LOGOS, block ZATCA_LOGOS] -> f345 shell.

END SPSS8250;
/
SHOW ERRORS

-- -----------------------------------------------------------------------------
-- Synonym and grants (run as a user allowed to create public synonyms / grant on LIB_APX_USR)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PUBLIC SYNONYM SPSS8250 FOR LIB_APX_USR.SPSS8250;

GRANT EXECUTE ON LIB_APX_USR.SPSS8250 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8250 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8250 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS8250 TO CUSTOMS;
