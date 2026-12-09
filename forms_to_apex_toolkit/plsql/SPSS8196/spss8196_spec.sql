-- =============================================================================
-- Package     : SPSS8196             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS8196.fmb (Oracle Forms 12c) - report parameter form of SPSS8196.rdf
--               (شاشة تقرير بوالص الشحن التي تخص مالك محدد أو وكيل شحن محدد: the endorsed BLs (VSSL_BLS.ENDORSEMENT = 1)
--               of an owner or a shipping agent, in one manifest or in an endorsement-date period; SPSS8140 twin)
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS) built from f345
--               page 8196 (SPSS8196) - report page: no search page, no DML
-- Author      : Claude Code
-- Created     : 2026-12-09
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS (items in navigation order)
--               -> BLOCK TOOLBAR (PRINT) -> PROGRAM UNITS (PRINT_SPSS8196_ARD).
-- Report      : SPSS8196.rdf is the ARD package SPSS8196_ARD (plsql/SPSS8196, standard 13-c,
--               scripts/gen_ard_spss_reports.py). REP.Run_Product becomes PRINT_SPSS8196_ARD, which returns the ardpdf
--               link; the page opens it in a new tab (standard 13-b). Report page buttons: PRINT, CLEAR, BACK only.
-- Decisions   : (spec D1) KEY-F4 / KEY-F5 call PU CHECK_VAL (count, then the report, P_OWNER_NAME sent); KEY-PRINT
--               ran the report without the count and PU PRINT_CHECK_VAL (LIKE :OWNER_NAME without '%', no
--               P_OWNER_NAME) is never called: the page PRINT follows CHECK_VAL (IMPR3100 decision).
--               (spec D4) the two modes of the form - period START_DT / END_DT (owner by name) or one manifest
--               (owner by number) - are checked in PRINT_CHECK_VAL with the Forms messages of OWNER_NBR / OWNER_NAME
--               WHEN-NEW-ITEM-INSTANCE.
--               (spec D2) CHECK_VAL sent :parameter.P_CURR_PORT_CD (the user's port) to the report while counting on
--               :PORT: at head office (99) the report printed nothing; the page sends the chosen port (as KEY-PRINT).
--               (spec D3) OWNERNAMEPART is sent as P_OWNERNAMEPART (13) but the RDF query does not use it.
--               (spec D5) the count keeps the Forms query (MFST_DT period, joins of SPSS8140, + ENDORSEMENT = 1);
--               the report filters the period on ENDORSEMENT_DATE.
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P8196_<ITEM> -> P_<ITEM>; application items keep their name
--               (P_CURR_PORT_CD). Inside SQL a parameter is qualified with its member name. Hijri dates arrive as
--               text in FORMS_APX.HIJRI_DATE_FORMAT (the Additional Output of the manifest Popup LOV).
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no COMMIT / ROLLBACK; no V('...').
-- Owner       : LIB_APX_USR; public synonym SPSS8196 + EXECUTE grants at the end of this file.
--               LIB_APX_USR needs direct grants: SELECT on SD_PORTS, VSSL_MFSTS, VSSL_BLS, BL_OWNERS, SHIPS,
--               COUNTRIES, SHPG_AGNTS, FORIEGN_PORTS, SC_PORT_SETTING; EXECUTE on FORMS_APX.
-- Status      : NOT COMPILED.
-- History     : 2026-12-09 Claude Code 001 Initial migration (report = new ARD package SPSS8196_ARD 001,
--                          ARD_URL / ARD_DSNAME from SC_PORT_SETTING 999 / 99, as SPSS8130)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8196 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8196';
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
    --   SELECT port_name INTO :PORT_title FROM SD_PORTS WHERE PORT_CD = :parameter.P_CURR_PORT_CD;
    --   PORTS; :port := TO_CHAR(:parameter.P_CURR_PORT_CD); MNFST_TYPE;
    --   IF :PARAMETER.P_SHPG_AGNT_NBR IS NOT NULL THEN :SHIP_AGENT_NBR := it; SELECT AGNT_ARBC_NAME INTO
    --   :SHMNT_AGNT_NAME ...; SHIP_AGENT_NBR / LOV_SPMT_AGNT ENABLED false (-> read-only item, spec D6).
    -- APEX  : Process "WHEN-NEW-FORM-INSTANCE" (Before Header).
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_REPORT_NO        OUT VARCHAR2,
                                      P_PORT             OUT VARCHAR2,
                                      P_CURR_PORT_NAME   OUT VARCHAR2,
                                      P_SHIP_AGENT_NBR   OUT VARCHAR2,
                                      P_SHMNT_AGNT_NAME  OUT VARCHAR2,
                                      P_MODULE_ID        IN  VARCHAR2,
                                      P_P_SHPG_AGNT_NBR  IN  VARCHAR2,
                                      P_CURR_PORT_CD     IN  VARCHAR2);

    -- Source: WHEN-NEW-FORM-INSTANCE: if :parameter.P_CURR_PORT_CD <> 99 then set_item_property('port', visible, false)
    -- APEX  : Server-side Condition of P8196_PORT.
    FUNCTION PORT_IS_VISIBLE (P_CURR_PORT_CD IN VARCHAR2)
       RETURN BOOLEAN;

    -- =========================================================================
    -- BLOCK CALLING_PARAMETERS  (control block: report parameters)
    -- =========================================================================
    -- Source: MFST_NBR.WHEN-VALIDATE-ITEM / KEY-LISTVAL, LOV_MFST_NBR (LOV form LOV_VSSL_MFSTS -> :GLOBAL.MFST_NBR /
    --         MFST_DT, START_DT / END_DT := NULL). APEX: Popup LOV P8196_MFST_NBR on SPSS8196_MANIFESTS (cascade port +
    --         type, MFST_DT = Additional Output) + DA clearing the period; no member.
    -- Source: LOV_MFST_OWNER (LOV form LOV_BL_OWNERS of the manifest -> :GLOBAL.OWNER_NBR / OWNER_NAME).
    --         APEX: Popup LOV P8196_OWNER_NBR on SPSS8196_OWNERS (cascade manifest items); the name sent to the report
    --         is read in PRINT_CHECK_VAL (spec D5).
    -- Source: SHIP_AGENT_NBR.WHEN-VALIDATE-ITEM / LOV_SPMT_AGNT (LOV form LOV_SHPG_AGNTS -> :GLOBAL.SHPG_AGNT_NBR /
    --         AGNT_ARBC_NAME). APEX: Popup LOV P8196_SHIP_AGENT_NBR on LOV_SHPG_AGNTS, AGNT_ARBC_NAME = Additional
    --         Output to P8196_SHMNT_AGNT_NAME; no member.

    -- =========================================================================
    -- BLOCK TOOLBAR  (PRINT -> page 0 button REPORT_PRINT)
    -- =========================================================================
    -- Source: PU CHECK_VAL (KEY-F4 / KEY-F5) - spec D1 / D4:
    --   SELECT COUNT(VB.PORT_CD) FROM the report joins (VSSL_BLS, VSSL_MFSTS, SHIPS, SHPG_AGNTS, FORIEGN_PORTS,
    --   COUNTRIES, BL_OWNERS (+)) WHERE VB.PORT_CD = :PORT AND ((period: dates 'RRRR-MM-MI', MFST_TYPE, OWNER_NAME LIKE
    --   '%name%') OR (manifest: MFST_TYPE, MFST_NBR, TO_CHAR(MFST_DT,'MI-MM-RRRR'), OWNER_NBR)) AND SHPG_AGNT_NBR
    --   AND VB.ENDORSEMENT = 1;
    --   0 -> ' لا توجد سجلا ت تحقق المطلوب '; else REP.Run_Product(SPSS8196).
    --   The page adds the checks of the LOV buttons / WHEN-NEW-ITEM-INSTANCE triggers (port, type, period or manifest).
    -- APEX  : DA "REPORT_PRINT" (custom event of page 0): FOS, Items to Return P8196_REPORT_URL.
    PROCEDURE PRINT_CHECK_VAL (P_PORT             IN  VARCHAR2,
                               P_MFST_TYPE        IN  VARCHAR2,
                               P_START_DT         IN  VARCHAR2,
                               P_END_DT           IN  VARCHAR2,
                               P_MFST_NBR         IN  VARCHAR2,
                               P_MFST_DT          IN  VARCHAR2,
                               P_OWNER_NBR        IN  VARCHAR2,
                               P_OWNER_NAME       IN  VARCHAR2,
                               P_SHIP_AGENT_NBR   IN  VARCHAR2,
                               P_SHMNT_AGNT_NAME  IN  VARCHAR2,
                               P_REPORT_NO        IN  VARCHAR2,
                               P_HERO_TITLE       IN  VARCHAR2,
                               P_CURR_PORT_CD     IN  VARCHAR2,
                               P_OWNERNAMEPART    IN  VARCHAR2,
                               P_REPORT_URL       OUT VARCHAR2);

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================
    -- Source: REP.Run_Product(REPORTS, :PARAMETER.P_REPORT_PATH || :PARAMETER.P_REPORT_FILE, ...)
    -- Returns the ardpdf link of SPSS8196_ARD.ARD_SPSS8196 (standard 13-c), parameters in the order of
    -- plsql/SPSS8196/SPSS8196_ARD_spec.sql: 1 P_CURR_PORT_CD, 2 START_DT, 3 END_DT, 4 P_MFST_TYPE, 5 P_MFST_NBR,
    -- 6 P_MFST_DT (dates 'YYYY-MM-MI'), 7 P_OWNER_NBR, 8 P_OWNER_NAME, 9 P_SHIP_AGENT_NBR, 10 P_SHMNT_AGNT_NAME,
    -- 11 P_MODULE_NAME, 12 P_REPORT_NO, 13 P_OWNERNAMEPART. ARD_URL / ARD_DSNAME: SC_PORT_SETTING (SYSOBJ_ID 999, PORT_CD 99); missing ->
    -- error message. Not sent: DESTYPE, PARAMFORM, PRINTJOB, MAXIMIZE, ORACLE_SHUTDOWN (Reports options).
    FUNCTION PRINT_SPSS8196_ARD (p_curr_port_cd     IN VARCHAR2,
                                 p_start_dt         IN VARCHAR2,
                                 p_end_dt           IN VARCHAR2,
                                 p_mfst_type        IN VARCHAR2,
                                 p_mfst_nbr         IN VARCHAR2,
                                 p_mfst_dt          IN VARCHAR2,
                                 p_owner_nbr        IN VARCHAR2,
                                 p_owner_name       IN VARCHAR2,
                                 p_ship_agent_nbr   IN VARCHAR2,
                                 p_shmnt_agnt_name  IN VARCHAR2,
                                 p_module_name      IN VARCHAR2,
                                 p_report_no        IN VARCHAR2,
                                 p_ownernamepart    IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only)
    -- =========================================================================
    -- APEX-DA: [Source: PU MNFST_TYPE (CG_REF_CODES MFST_TYPES)] -> Select List P8196_MFST_TYPE on LOV_MFST_TYPES.
    -- APEX-DA: [Source: PU PORTS (SD_PORTS)] -> Popup LOV P8196_PORT on LOV_SD_PORTS (spec D2).
    -- APEX-DA: [Source: MFST_TYPE.WHEN-LIST-CHANGED] -> cascading LOVs + DA clearing MFST_DT / owner.
    -- APEX-DA: [Source: OWNER_NBR / OWNER_NAME WHEN-NEW-ITEM-INSTANCE (period clears the manifest)] -> DA on START_DT /
    --          END_DT clears the manifest + owner number; DA on MFST_NBR clears the period + owner (spec D4).
    -- APEX-DA: [Source: WHEN-WINDOW-ACTIVATED, PRE-FORM, KEY-EXIT, LOAD_ZATCA_LOGOS, block ZATCA_LOGOS] -> f345 shell.

END SPSS8196;
/
SHOW ERRORS

-- -----------------------------------------------------------------------------
-- Synonym and grants (run as a user allowed to create public synonyms / grant on LIB_APX_USR)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PUBLIC SYNONYM SPSS8196 FOR LIB_APX_USR.SPSS8196;

GRANT EXECUTE ON LIB_APX_USR.SPSS8196 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8196 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8196 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS8196 TO CUSTOMS;
