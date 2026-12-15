-- =============================================================================
-- Package     : SPSS8422             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS8422.fmb (Oracle Forms 12c) - report parameter form of SPSS8422.rdf
--               (تقرير بوالص تخص وكيل الشحن / مالك على رحلة: the BLs and items of an owner and / or a shipping
--               agent carried on transfer voyages, BL status 0 / 1 / 21)
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS) built from f345
--               page 8422 (SPSS8422) - report page: no search page, no DML
-- Author      : Claude Code
-- Created     : 2026-12-15
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS (items in navigation order)
--               -> BLOCK TOOLBAR (PRINT) -> PROGRAM UNITS (PRINT_SPSS8422_ARD).
-- Report      : SPSS8422.rdf is the ARD package SPSS8422_ARD (plsql/SPSS8422, standard 13-c,
--               scripts/gen_ard_spss_reports.py). REP.Run_Product becomes PRINT_SPSS8422_ARD, which returns the ardpdf
--               link; the page opens it in a new tab (standard 13-b). Report page buttons: PRINT, CLEAR, BACK only.
-- Decisions   : (spec D1) KEY-F4 / KEY-F5 -> PU CHECK_VAL (SCREEN); PU PRINT_CHECK_VAL (PRINTER) is never called and
--               has the same checks and count: one page PRINT, member named PRINT_CHECK_VAL as the report pages.
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P8422_<ITEM> -> P_<ITEM>; application items keep their name
--               (P_CURR_PORT_CD). Inside SQL a parameter is qualified with its member name.
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no COMMIT / ROLLBACK; no V('...').
-- Owner       : LIB_APX_USR; public synonym SPSS8422 + EXECUTE grants at the end of this file.
--               LIB_APX_USR needs direct grants: SELECT on SD_PORTS, VSSL_MFSTS, VSSL_BLS, VSSL_BL_ITEMS,
--               VSSL_CNTNRS, CNTNR_TYPES, PKG_TYPES, BL_OWNERS, SHIPS, COUNTRIES, SHPG_AGNTS, FORIEGN_PORTS,
--               CG_REF_CODES, SC_PORT_SETTING; EXECUTE on FORMS_APX.
-- Status      : NOT COMPILED.
-- History     : 2026-12-15 Claude Code 001 Initial migration (report = new ARD package SPSS8422_ARD 001,
--                          ARD_URL / ARD_DSNAME from SC_PORT_SETTING 999 / 99, as SPSS8110)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8422 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8422';
   V_LAST_MODIFY_DT    VARCHAR2 (10) := '15-12-2026';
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
    -- APEX  : page-load DA "PORT HIDE" (server condition) of P8422_P_PORT_CD / P8422_P_PORT_NAME.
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

    -- Source: OWNER_NAME.WHEN-VALIDATE-ITEM -> CALL_FORM LOV_BL_OWNERS (P_PORT_CD, P_OWNER_NAME only; the LOV form
    --         filters on the manifest parameters that are not sent, so it lists nothing) -> free text; no member (spec D3).
    -- Source: P_SHPG_AGNT_NBR.KEY-LISTVAL / LOV_SPMT_AGNT (LOV form LOV_SHPG_AGNTS -> :GLOBAL.SHPG_AGNT_NBR /
    --         AGNT_ARBC_NAME); P_SHPG_AGNT_NBR.WHEN-VALIDATE-ITEM reads AGNT_ARBC_NAME.
    --         APEX: Popup LOV P8422_P_SHPG_AGNT_NBR on LOV_SHPG_AGNTS, AGNT_ARBC_NAME = Additional Output to
    --         P8422_SHMNT_AGNT_NAME (as SPSS8140); no member.

    -- =========================================================================
    -- BLOCK TOOLBAR  (PRINT -> page 0 button REPORT_PRINT)
    -- =========================================================================
    -- Source: PU CHECK_VAL (KEY-F4 / KEY-F5) = PU PRINT_CHECK_VAL - spec D1:
    --   IF :OWNER_NAME IS NULL AND :P_SHPG_AGNT_NBR IS NULL THEN MESSAGE(' يجب إدخال المالك أو وكيل الشحن '); FTF;
    --   P_CURR_PORT_CD := NVL(:P_PORT_CD, :PARAMETER.P_CURR_PORT_CD);
    --   OWNER_NAME := '%' || :OWNER_NAME || '%';
    --   SELECT COUNT(1) FROM DUAL WHERE EXISTS (VSSL_BLS / VSSL_MFSTS / BL_OWNERS / SHPG_AGNTS, port, MFST_TYPE 1,
    --   BL_STA_CD IN (0,1,21), agent, owner LIKE; + the transfer-voyage join of the report - spec D2);
    --   0 -> 'لا يوجد سجلات تحقق المطلوب'; else REP.Run_Product(SPSS8422) with P_MODULE_NAME, P_CURR_PORT_CD2,
    --   P_OWNER_NAME, P_SHPG_AGNT_NBR, P_CURR_PORT_CD, P_REPORT_NO.
    -- APEX  : DA "REPORT_PRINT" (custom event of page 0): FOS, Items to Return P8422_REPORT_URL.
    PROCEDURE PRINT_CHECK_VAL (P_PORT_CD        IN  VARCHAR2,
                               P_OWNER_NAME     IN  VARCHAR2,
                               P_SHPG_AGNT_NBR  IN  VARCHAR2,
                               P_REPORT_NO      IN  VARCHAR2,
                               P_HERO_TITLE     IN  VARCHAR2,
                               P_CURR_PORT_CD   IN  VARCHAR2,
                               P_REPORT_URL     OUT VARCHAR2);

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================
    -- Source: REP.Run_Product(REPORTS, :PARAMETER.P_REPORT_PATH || :PARAMETER.P_REPORT_FILE, ...)
    -- Returns the ardpdf link of SPSS8422_ARD.ARD_SPSS8422 (standard 13-c), parameters in the order of
    -- plsql/SPSS8422/SPSS8422_ARD_spec.sql: 1 P_CURR_PORT_CD2, 2 P_OWNER_NAME, 3 P_SHPG_AGNT_NBR,
    -- 4 P_MODULE_NAME, 5 P_REPORT_NO.
    -- ARD_URL / ARD_DSNAME: SC_PORT_SETTING (SYSOBJ_ID 999, PORT_CD 99); missing -> error message.
    -- Not sent: DESTYPE, PARAMFORM, PRINTJOB, MAXIMIZE, ORACLE_SHUTDOWN (Reports options).
    FUNCTION PRINT_SPSS8422_ARD (p_curr_port_cd2   IN VARCHAR2,
                                 p_owner_name     IN VARCHAR2,
                                 p_shpg_agnt_nbr  IN VARCHAR2,
                                 p_module_name    IN VARCHAR2,
                                 p_report_no      IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only)
    -- =========================================================================
    -- APEX-DA: [Source: P_LOV_PORT -> REP_LOV_SD_PORTS (:GLOBAL.PORT_CD / PORT_NAME)] -> Popup LOV P8422_P_PORT_CD.
    -- APEX-DA: [Source: KEY-PRINT = NULL] -> no member.
    -- APEX-DA: [Source: WHEN-WINDOW-ACTIVATED, PRE-FORM, LOAD_ZATCA_LOGOS, block ZATCA_LOGOS] -> f345 shell.

END SPSS8422;
/
SHOW ERRORS

-- -----------------------------------------------------------------------------
-- Synonym and grants (run as a user allowed to create public synonyms / grant on LIB_APX_USR)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PUBLIC SYNONYM SPSS8422 FOR LIB_APX_USR.SPSS8422;

GRANT EXECUTE ON LIB_APX_USR.SPSS8422 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8422 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8422 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS8422 TO CUSTOMS;
