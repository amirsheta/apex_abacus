-- =============================================================================
-- Package     : SPSS8417             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS8417.fmb (Oracle Forms 12c) - report parameter form of SPSS8415_MOSTAFA3.REP (not in the repository - spec D1)
--               (تقرير إحصائي عن البوالص المفتحات بالجمرك: the open BLs of manifest type 1 unloaded in a Hijri period,
--               optional shipping agent; report rebuilt from the count query of PU CHECK_VAL - spec D1)
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS) built from f345
--               page 8417 (SPSS8417) - report page: no search page, no DML
-- Author      : Claude Code
-- Created     : 2026-12-13
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS (items in navigation order)
--               -> BLOCK TOOLBAR (PRINT) -> PROGRAM UNITS (PRINT_SPSS8417_ARD).
-- Report      : SPSS8415_MOSTAFA3.REP (missing, D1) is the ARD package SPSS8417_ARD (plsql/SPSS8417, standard 13-c,
--               scripts/gen_ard_spss_reports.py). REP.Run_Product becomes PRINT_SPSS8417_ARD, which returns the ardpdf
--               link; the page opens it in a new tab (standard 13-b). Report page buttons: PRINT, CLEAR, BACK only.
-- Decisions   : (spec D2) KEY-F4 / KEY-F5 -> PU CHECK_VAL (SCREEN); PU PRINT_CHECK_VAL (PRINTER) is never called and
--               has the same checks and count: one page PRINT, member named PRINT_CHECK_VAL as the report pages.
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P8417_<ITEM> -> P_<ITEM>; application items keep their name
--               (P_CURR_PORT_CD). Inside SQL a parameter is qualified with its member name.
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no COMMIT / ROLLBACK; no V('...').
-- Owner       : LIB_APX_USR; public synonym SPSS8417 + EXECUTE grants at the end of this file.
--               LIB_APX_USR needs direct grants: SELECT on SD_PORTS, VSSL_BLS, VSSL_MFSTS, SHPG_AGNTS,
--               SC_PORT_SETTING; EXECUTE on FORMS_APX.
-- Status      : NOT COMPILED.
-- History     : 2026-12-13 Claude Code 001 Initial migration (report = new ARD package SPSS8417_ARD 001,
--                          ARD_URL / ARD_DSNAME from SC_PORT_SETTING 999 / 99, as SPSS8110)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8417 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8417';
   V_LAST_MODIFY_DT    VARCHAR2 (10) := '13-12-2026';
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
    --   IF :PARAMETER.P_CURR_PORT_CD != 99 THEN SELECT PORT_NAME INTO :P_CURR_PORT_NAME ...;
    --      P_LOV_PORT / P_PORT_NAME / P_PORT_CD invisible; ELSE :P_CURR_PORT_NAME := NULL; END IF;
    --   window / title / LOAD_ZATCA_LOGOS -> f345 shell.
    -- APEX  : Process "WHEN-NEW-FORM-INSTANCE" (Before Header). Outside head office P_PORT_CD gets the user port
    --         (Forms left it empty and PU CHECK_VAL used P_CURR_PORT_CD: same port).
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_REPORT_NO        OUT VARCHAR2,
                                      P_PORT_CD          OUT VARCHAR2,
                                      P_CURR_PORT_NAME   OUT VARCHAR2,
                                      P_MODULE_ID        IN  VARCHAR2,
                                      P_CURR_PORT_CD     IN  VARCHAR2);

    -- Source: WHEN-NEW-FORM-INSTANCE: P_CURR_PORT_CD != 99 -> P_PORT_CD / P_PORT_NAME / P_LOV_PORT invisible
    -- APEX  : page-load DA "PORT HIDE" (server condition) of P8417_P_PORT_CD / P8417_P_PORT_NAME.
    FUNCTION PORT_IS_VISIBLE (P_CURR_PORT_CD IN VARCHAR2)
       RETURN BOOLEAN;

    -- =========================================================================
    -- BLOCK CALLING_PARAMETERS  (control block: report parameters)
    -- =========================================================================
    -- Source: P_PORT_CD.KEY-LISTVAL / P_LOV_PORT -> REP_LOV_SD_PORTS (:GLOBAL.PORT_CD / PORT_NAME);
    --         P_PORT_CD.WHEN-VALIDATE-ITEM: SELECT PORT_NAME INTO :P_PORT_NAME FROM SD_PORTS (ORA-01403 when unknown).
    --         The name is the Additional Output of the Popup LOV (rule 3j); this returns the check only:
    --         'رمز الجمرك غير صحيح' for an unknown port, NULL = OK.
    FUNCTION P_PORT_CD_VALIDATION (P_PORT_CD IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: START_DT / END_DT (Datetime10, Hijri calendar, HIJDATE.VALID_HIJ_DATE) -> Hijri text items (rule 3m),
    --         check by FORMS_APX.HIJRI_DATE_ERROR; required in PRINT_CHECK_VAL.

    -- Source: SHIP_AGENT_NBR.WHEN-VALIDATE-ITEM: SELECT AGNT_ARBC_NAME INTO :SHMNT_AGNT_NAME FROM SHPG_AGNTS;
    --         WHEN OTHERS -> MESSAGE('رقم الوكيل خاطئ') and the LOV form LOV_SHPG_AGNTS (type 9, status 2).
    --         APEX: Popup LOV LOV_SHPG_AGNTS, name = Additional Output (rule 3j); this returns the check only.
    FUNCTION SHIP_AGENT_NBR_VALIDATION (P_SHIP_AGENT_NBR IN VARCHAR2)
       RETURN VARCHAR2;
    -- =========================================================================
    -- BLOCK TOOLBAR  (PRINT -> page 0 button REPORT_PRINT)
    -- =========================================================================
    -- Source: PU CHECK_VAL (KEY-F4 / KEY-F5, DESTYPE SCREEN) - spec D2 (PU PRINT_CHECK_VAL = PRINTER, never called,
    --         uses P_PORT_CD and START_DT twice - spec D3):
    --   IF :START_DT IS NULL OR :END_DT IS NULL THEN MESSAGE('يجب إدخال الفترة'); FTF;
    --   SELECT COUNT(VB.BL_NBR) FROM VSSL_MFSTS VM, VSSL_BLS VB WHERE VB.PORT_CD = :PARAMETER.P_CURR_PORT_CD
    --     AND MFST_TYPE 1 AND BL_UNLD_DT BETWEEN START_DT AND END_DT AND STRG_LOC_CD NOT IN (3,4,5)
    --     AND BL_STA_CD IN (0,1,2,4,21,22,24) AND (SHPG_AGNT_NBR = :SHIP_AGENT_NBR OR NULL);
    --   0 -> 'لا يوجد سجلات تحقق المطلوب'; else REP.Run_Product(SPSS8415_MOSTAFA3.REP) with P_CURR_PORT_CD,
    --   P_START_DT, P_END_DT, P_SHPG_AGNT_NBR, P_SHMNT_AGNT_NAME, P_MODULE_NAME, P_REPORT_NO.
    --   Port: the form counted with P_CURR_PORT_CD even at head office (99 = no rows) - here NVL(P_PORT_CD, user
    --   port), required at head office (spec D3).
    -- APEX  : DA "REPORT_PRINT" (custom event of page 0): FOS, Items to Return P8417_REPORT_URL.
    PROCEDURE PRINT_CHECK_VAL (P_PORT_CD          IN  VARCHAR2,
                               P_START_DT         IN  VARCHAR2,
                               P_END_DT           IN  VARCHAR2,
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
    -- Returns the ardpdf link of SPSS8417_ARD.ARD_SPSS8417 (standard 13-c), parameters in the order of
    -- plsql/SPSS8417/SPSS8417_ARD_spec.sql: 1 P_CURR_PORT_CD, 2 START_DT, 3 END_DT (YYYY-MM-MI), 4 P_SHPG_AGNT_NBR,
    -- 5 P_SHMNT_AGNT_NAME, 6 P_MODULE_NAME, 7 P_REPORT_NO.
    -- ARD_URL / ARD_DSNAME: SC_PORT_SETTING (SYSOBJ_ID 999, PORT_CD 99); missing -> error message.
    -- Not sent: DESTYPE, PARAMFORM, PRINTJOB, MAXIMIZE, ORACLE_SHUTDOWN (Reports options), P_STA_CD1 (TRAN_SELECT,
    -- never set by the form), P_ADD_WHERE (always empty).
    FUNCTION PRINT_SPSS8417_ARD (p_curr_port_cd       IN VARCHAR2,
                                 p_start_dt           IN VARCHAR2,
                                 p_end_dt             IN VARCHAR2,
                                 p_shpg_agnt_nbr      IN VARCHAR2,
                                 p_shmnt_agnt_name    IN VARCHAR2,
                                 p_module_name        IN VARCHAR2,
                                 p_report_no          IN VARCHAR2)
       RETURN VARCHAR2;
    -- =========================================================================
    -- UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only)
    -- =========================================================================
    -- APEX-DA: [Source: P_LOV_PORT -> REP_LOV_SD_PORTS (:GLOBAL.PORT_CD / PORT_NAME)] -> Popup LOV P8417_P_PORT_CD.
    -- APEX-DA: [Source: KEY-PRINT = NULL] -> no member.
    -- APEX-DA: [Source: WHEN-WINDOW-ACTIVATED, PRE-FORM, LOAD_ZATCA_LOGOS, block ZATCA_LOGOS] -> f345 shell.

END SPSS8417;
/
SHOW ERRORS

-- -----------------------------------------------------------------------------
-- Synonym and grants (run as a user allowed to create public synonyms / grant on LIB_APX_USR)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PUBLIC SYNONYM SPSS8417 FOR LIB_APX_USR.SPSS8417;

GRANT EXECUTE ON LIB_APX_USR.SPSS8417 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8417 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8417 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS8417 TO CUSTOMS;
