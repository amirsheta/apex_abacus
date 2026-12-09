-- =============================================================================
-- Package     : SPSS8192             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS8192.fmb (Oracle Forms 12c) - report parameter form of SPSS8192.rdf
--               (تقرير البوالص الزيادة خلال فترة: excess BLs (MFST_FRAMES.EXCESS_BLS > 0) of type-1 manifests per
--               shipping agent, in a manifest-date period or in one manifest)
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS) built from f345
--               page 8192 (SPSS8192) - report page: no search page, no DML
-- Author      : Claude Code
-- Created     : 2026-12-09
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS (items in navigation order)
--               -> BLOCK TOOLBAR (PRINT) -> PROGRAM UNITS (PRINT_SPSS8192_ARD).
-- Report      : SPSS8192.rdf is the ARD package SPSS8192_ARD (plsql/SPSS8192, standard 13-c,
--               scripts/gen_ard_spss_reports.py). REP.Run_Product becomes PRINT_SPSS8192_ARD, which returns the ardpdf
--               link; the page opens it in a new tab (standard 13-b). Report page buttons: PRINT, CLEAR, BACK only.
-- Decisions   : (spec D1) KEY-F5 = PU CHECK_VAL and KEY-F4 = PU PRINT_CHECK_VAL (same checks, same count, only
--               DESTYPE differs); KEY-PRINT ran the report without the count: the page PRINT follows CHECK_VAL.
--               (spec D4) START_DT / END_DT PRE-TEXT-ITEM refused the period while a manifest is chosen: a picked
--               manifest clears the period (DA), PRINT_CHECK_VAL keeps the Forms rule "period first".
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P8192_<ITEM> -> P_<ITEM>; application items keep their name
--               (P_CURR_PORT_CD). Inside SQL a parameter is qualified with its member name. Hijri dates arrive as
--               text in FORMS_APX.HIJRI_DATE_FORMAT (the Additional Output of the manifest Popup LOV).
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no COMMIT / ROLLBACK; no V('...').
-- Owner       : LIB_APX_USR; public synonym SPSS8192 + EXECUTE grants at the end of this file.
--               LIB_APX_USR needs direct grants: SELECT on SD_PORTS, VSSL_MFSTS, MFST_FRAMES, SHIPS, SHPG_AGNTS,
--               SC_PORT_SETTING; EXECUTE on FORMS_APX.
-- Status      : NOT COMPILED.
-- History     : 2026-12-09 Claude Code 001 Initial migration (report = new ARD package SPSS8192_ARD 001,
--                          clone of SPSS8140 without the owner items, manifest type fixed 1)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8192 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8192';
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
    -- APEX  : Server-side Condition of P8192_PORT.
    FUNCTION PORT_IS_VISIBLE (P_CURR_PORT_CD IN VARCHAR2)
       RETURN BOOLEAN;

    -- =========================================================================
    -- BLOCK CALLING_PARAMETERS  (control block: report parameters)
    -- =========================================================================
    -- Source: MFST_NBR.WHEN-VALIDATE-ITEM / KEY-LISTVAL, LOV_MFST_NBR (LOV form LOV_VSSL_MFSTS -> :GLOBAL.MFST_NBR /
    --         MFST_DT, START_DT / END_DT := NULL). APEX: Popup LOV P8192_MFST_NBR on SPSS8192_MANIFESTS (cascade port, MFST_DT = Additional Output) + DA clearing the period; no member.
    -- Source: SHIP_AGENT_NBR.WHEN-VALIDATE-ITEM / LOV_SPMT_AGNT (LOV form LOV_SHPG_AGNTS -> :GLOBAL.SHPG_AGNT_NBR /
    --         AGNT_ARBC_NAME). APEX: Popup LOV P8192_SHIP_AGENT_NBR on LOV_SHPG_AGNTS, AGNT_ARBC_NAME = Additional
    --         Output to P8192_SHMNT_AGNT_NAME; no member.

    -- =========================================================================
    -- BLOCK TOOLBAR  (PRINT -> page 0 button REPORT_PRINT)
    -- =========================================================================
    -- Source: PU CHECK_VAL (KEY-F5) = PU PRINT_CHECK_VAL (KEY-F4) - spec D1:
    --   IF port visible AND :PORT IS NULL -> 'يجب اختيار الجمرك '; START_DT without END_DT (or the reverse) ->
    --   STR.DISPARBMSG(1, 110); SELECT COUNT(VM.PORT_CD) FROM SHIPS, VSSL_MFSTS, SHPG_AGNTS, MFST_FRAMES WHERE (period,
    --   type 1, MFST_NBR > 0, MFST_DT BETWEEN) OR (START_DT NULL, type 1, MFST_NBR, MFST_DT) AND agent NVL AND
    --   EXCESS_BLS > 0; 0 -> 'لا توجد سجلات تحقق المطلوب'; else REP.Run_Product(SPSS8192).
    -- APEX  : DA "REPORT_PRINT" (custom event of page 0): FOS, Items to Return P8192_REPORT_URL.
    PROCEDURE PRINT_CHECK_VAL (P_PORT             IN  VARCHAR2,
                               P_START_DT         IN  VARCHAR2,
                               P_END_DT           IN  VARCHAR2,
                               P_MFST_NBR         IN  VARCHAR2,
                               P_MFST_DT          IN  VARCHAR2,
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
    -- Returns the ardpdf link of SPSS8192_ARD.ARD_SPSS8192 (standard 13-c), parameters in the order of
    -- plsql/SPSS8192/SPSS8192_ARD_spec.sql: 1 P_CURR_PORT_CD, 2 START_DT, 3 END_DT, 4 P_MFST_NBR, 5 P_MFST_DT
    -- (dates 'YYYY-MM-MI'), 6 P_SHIP_AGENT_NBR, 7 P_SHMNT_AGNT_NAME, 8 P_MODULE_NAME, 9 P_REPORT_NO (P_MFST_TYPE 1 of
    -- the form is not sent: the RDF writes MFST_TYPE = 1). ARD_URL / ARD_DSNAME: SC_PORT_SETTING (SYSOBJ_ID 999, PORT_CD 99); missing ->
    -- error message. Not sent: DESTYPE, PARAMFORM, PRINTJOB, MAXIMIZE, ORACLE_SHUTDOWN (Reports options).
    FUNCTION PRINT_SPSS8192_ARD (p_curr_port_cd     IN VARCHAR2,
                                 p_start_dt         IN VARCHAR2,
                                 p_end_dt           IN VARCHAR2,
                                 p_mfst_nbr         IN VARCHAR2,
                                 p_mfst_dt          IN VARCHAR2,
                                 p_ship_agent_nbr   IN VARCHAR2,
                                 p_shmnt_agnt_name  IN VARCHAR2,
                                 p_module_name      IN VARCHAR2,
                                 p_report_no        IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only)
    -- =========================================================================
    -- APEX-DA: [Source: PU PORTS (SD_PORTS)] -> Popup LOV P8192_PORT on LOV_SD_PORTS (spec D2).
    -- APEX-DA: [Source: START_DT / END_DT PRE-TEXT-ITEM, LOV_MFST_NBR (START_DT / END_DT := NULL)] -> DA on MFST_NBR
    --          clears the period (spec D4).
    -- APEX-DA: [Source: FORM.WHEN-NEW-ITEM-INSTANCE (:GLOBAL.FLAG, never set to 1)] -> not converted.
    -- APEX-DA: [Source: WHEN-WINDOW-ACTIVATED, PRE-FORM, KEY-EXIT, LOAD_ZATCA_LOGOS, block ZATCA_LOGOS] -> f345 shell.

END SPSS8192;
/
SHOW ERRORS

-- -----------------------------------------------------------------------------
-- Synonym and grants (run as a user allowed to create public synonyms / grant on LIB_APX_USR)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PUBLIC SYNONYM SPSS8192 FOR LIB_APX_USR.SPSS8192;

GRANT EXECUTE ON LIB_APX_USR.SPSS8192 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8192 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8192 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS8192 TO CUSTOMS;
