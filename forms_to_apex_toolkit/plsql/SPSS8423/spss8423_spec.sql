-- =============================================================================
-- Package     : SPSS8423             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS8423.fmb (Oracle Forms 12c) - report parameter form of SPSS8423.rdf
--               (بوالص رحلات النقل التي مر على تفريغها أكثر من عدد أيام: the BLs and items of manifest type 1 moved on a
--               transfer voyage (SHPMTS_TRNFR_*) unloaded more than P_UNLD_NBR Hijri days ago, by BL status, with
--               delivery order / declaration of each item)
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS) built from f345
--               page 8412 (SPSS8423) - report page: no search page, no DML
-- Author      : Claude Code
-- Created     : 2026-12-15
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS (items in navigation order)
--               -> BLOCK TOOLBAR (PRINT) -> PROGRAM UNITS (PRINT_SPSS8423_ARD).
-- Report      : SPSS8423.rdf is the ARD package SPSS8423_ARD (plsql/SPSS8423, standard 13-c,
--               scripts/gen_ard_spss_reports.py). REP.Run_Product becomes PRINT_SPSS8423_ARD, which returns the ardpdf
--               link; the page opens it in a new tab (standard 13-b). Report page buttons: PRINT, CLEAR, BACK only.
-- Decisions   : (spec D1) KEY-F4 / KEY-F5 -> PU CHECK_VAL (SCREEN); PU PRINT_CHECK_VAL (PRINTER) is never called and
--               has the same checks and count: one page PRINT, member named PRINT_CHECK_VAL as the report pages.
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P8423_<ITEM> -> P_<ITEM>; application items keep their name
--               (P_CURR_PORT_CD). Inside SQL a parameter is qualified with its member name.
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no COMMIT / ROLLBACK; no V('...').
-- Owner       : LIB_APX_USR; public synonym SPSS8423 + EXECUTE grants at the end of this file.
--               LIB_APX_USR needs direct grants: SELECT on SD_PORTS, VSSL_BLS, SEA_DLVY_ITEMS, SEA_DLVY_ORDERS,
--               DECLARATIONS, SHPMTS_TRNFR_LETRS, SHPMTS_TRNFR_MFSTS, SHPMTS_TRNFR_ITEMS, SC_PORT_SETTING; EXECUTE on FORMS_APX, HIJDATE_DB.
-- Status      : NOT COMPILED.
-- History     : 2026-12-15 Claude Code 001 Initial migration (report = new ARD package SPSS8423_ARD 001,
--                          ARD_URL / ARD_DSNAME from SC_PORT_SETTING 999 / 99, as SPSS8110)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8423 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8423';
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
    -- APEX  : page-load DA "PORT HIDE" (server condition) of P8423_P_PORT_CD / P8423_P_PORT_NAME.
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

    -- Source: P_STA_CD (List Item 1 مفتحات / 4 / 5 / 6 / 2 متروكات / 3 مفتحات ومتروكات, initial 1) -> static Select List.
    -- Source: P_UNLD_NBR (Number) -> Number Field; checked in PRINT_CHECK_VAL.

    -- =========================================================================
    -- BLOCK TOOLBAR  (PRINT -> page 0 button REPORT_PRINT)
    -- =========================================================================
    -- Source: PU CHECK_VAL (KEY-F4 / KEY-F5) = PU PRINT_CHECK_VAL - spec D1:
    --   IF :P_UNLD_NBR IS NULL THEN MESSAGE(' يجب إدخال عدد الإيام '); FTF;
    --   P_UNLD_DT := HIJDATE.ADD_HIJ_DAYS(HIJDATE.CUR_HIJ_DATE, -:P_UNLD_NBR);
    --   P_STA_CD -> TRAN_SELECT (BL_STA_CD list: 1 (0,1,21,24) / 2 (2,22) / 3 all / 4 (0,1,21) / 5, 6 = 24) +
    --   ADD_WHERE (5: DO without declaration, 6: declaration not 9);
    --   P_CURR_PORT_CD := NVL(:P_PORT_CD, :PARAMETER.P_CURR_PORT_CD2);
    --   SELECT COUNT(1) FROM DUAL WHERE EXISTS (VSSL_BLS + SHPMTS_TRNFR_ITEMS / _MFSTS / _LETRS, VB.PORT_CD BETWEEN
    --   1 AND 100, STL.VYG_UNLD_DT < P_UNLD_DT, status list of 1 / 2 / else all); 0 -> 'لا يوجد سجلات تحقق المطلوب';
    --   else REP.Run_Product(SPSS8423) with P_STA_CD1 (TRAN_SELECT), P_ADD_WHERE, P_COUNT_NUM, P_CURR_PORT_CD,
    --   P_CURR_PORT_CD2, P_UNLD_DT, P_STA_CD, P_MODULE_NAME, P_REPORT_NO.
    --   The lexical TRAN_SELECT / ADD_WHERE become a P_STA_CD branch inside SPSS8423_ARD (binds, no dynamic SQL).
    -- APEX  : DA "REPORT_PRINT" (custom event of page 0): FOS, Items to Return P8423_REPORT_URL.
    PROCEDURE PRINT_CHECK_VAL (P_PORT_CD        IN  VARCHAR2,
                               P_STA_CD         IN  VARCHAR2,
                               P_UNLD_NBR       IN  VARCHAR2,
                               P_REPORT_NO      IN  VARCHAR2,
                               P_HERO_TITLE     IN  VARCHAR2,
                               P_CURR_PORT_CD   IN  VARCHAR2,
                               P_REPORT_URL     OUT VARCHAR2);

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================
    -- Source: REP.Run_Product(REPORTS, :PARAMETER.P_REPORT_PATH || :PARAMETER.P_REPORT_FILE, ...)
    -- Returns the ardpdf link of SPSS8423_ARD.ARD_SPSS8423 (standard 13-c), parameters in the order of
    -- plsql/SPSS8423/SPSS8423_ARD_spec.sql: 1 P_CURR_PORT_CD2 (port), 2 P_STA_CD, 3 P_COUNT_NUM,
    -- 4 P_UNLD_DT (YYYY-MM-MI), 5 P_CURR_PORT_CD (user port, header name), 6 P_MODULE_NAME, 7 P_REPORT_NO.
    -- ARD_URL / ARD_DSNAME: SC_PORT_SETTING (SYSOBJ_ID 999, PORT_CD 99); missing -> error message.
    -- Not sent: DESTYPE, PARAMFORM, PRINTJOB, MAXIMIZE, ORACLE_SHUTDOWN (Reports options), P_STA_CD1 / P_ADD_WHERE
    -- (lexicals: rebuilt from P_STA_CD in the ARD).
    FUNCTION PRINT_SPSS8423_ARD (p_curr_port_cd2  IN VARCHAR2,
                                 p_sta_cd         IN VARCHAR2,
                                 p_count_num      IN VARCHAR2,
                                 p_unld_dt        IN VARCHAR2,
                                 p_curr_port_cd   IN VARCHAR2,
                                 p_module_name    IN VARCHAR2,
                                 p_report_no      IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only)
    -- =========================================================================
    -- APEX-DA: [Source: P_LOV_PORT -> REP_LOV_SD_PORTS (:GLOBAL.PORT_CD / PORT_NAME)] -> Popup LOV P8423_P_PORT_CD.
    -- APEX-DA: [Source: KEY-PRINT = NULL] -> no member.
    -- APEX-DA: [Source: WHEN-WINDOW-ACTIVATED, PRE-FORM, LOAD_ZATCA_LOGOS, block ZATCA_LOGOS] -> f345 shell.

END SPSS8423;
/
SHOW ERRORS

-- -----------------------------------------------------------------------------
-- Synonym and grants (run as a user allowed to create public synonyms / grant on LIB_APX_USR)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PUBLIC SYNONYM SPSS8423 FOR LIB_APX_USR.SPSS8423;

GRANT EXECUTE ON LIB_APX_USR.SPSS8423 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8423 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8423 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS8423 TO CUSTOMS;
