-- =============================================================================
-- Package     : SPSS8801             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS8801.fmb (Oracle Forms 12c) - report parameter form of SPSS8801.rdf
--               (البيانات الجمركية المرتبطة بأوامر التسليم البحرية وحاوياتها: declarations of a Hijri period,
--               optional declaration status, inspection group and broker licence, with the container marks)
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS) built from f345
--               page 8801 (SPSS8801) - report page: no search page, no DML
-- Author      : Claude Code
-- Created     : 2026-12-15
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS (items in navigation order)
--               -> BLOCK TOOLBAR (PRINT) -> PROGRAM UNITS (PRINT_SPSS8801_ARD).
-- Report      : SPSS8801.rdf is the ARD package SPSS8801_ARD (plsql/SPSS8801, standard 13-c,
--               scripts/gen_ard_spss_reports.py). REP.Run_Product becomes PRINT_SPSS8801_ARD, which returns the ardpdf
--               link; the page opens it in a new tab (standard 13-b). Report page buttons: PRINT, CLEAR, BACK only.
-- Decisions   : (spec D1) KEY-F5 PU CHECK_VAL (SCREEN) and KEY-F4 PU PRINT_CHECK_VAL (PRINTER) differ (dates
--               required / NVL filters / licence pair): the page PRINT follows CHECK_VAL (user rule IMPR3100), member
--               named PRINT_CHECK_VAL as the report pages.
--               (spec D3) neither the count nor the report filters the port: the port only names the report.
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P8801_<ITEM> -> P_<ITEM>; application items keep their name
--               (P_CURR_PORT_CD). Inside SQL a parameter is qualified with its member name.
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no COMMIT / ROLLBACK; no V('...').
-- Owner       : LIB_APX_USR; public synonym SPSS8801 + EXECUTE grants at the end of this file.
--               LIB_APX_USR needs direct grants: SELECT on SD_PORTS, DECLARATIONS, SEA_DLVY_ORDERS, SC_PORT_SETTING;
--               EXECUTE on FORMS_APX.
-- Status      : NOT COMPILED.
-- History     : 2026-12-15 Claude Code 001 Initial migration (report = new ARD package SPSS8801_ARD 001,
--                          ARD_URL / ARD_DSNAME from SC_PORT_SETTING 999 / 99, as SPSS8110)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8801 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8801';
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
    --   LIC_TYPE (P_LIC_TYPE list from CG_REF_CODES 'LICENSE TYPE') -> Select List on LOV SPSS8801_LICENSE_TYPES.
    --   window / title / LOAD_ZATCA_LOGOS -> f345 shell.
    -- APEX  : Process "WHEN-NEW-FORM-INSTANCE" (Before Header). Outside head office P_PORT_CD gets the user port.
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_REPORT_NO        OUT VARCHAR2,
                                      P_PORT_CD          OUT VARCHAR2,
                                      P_CURR_PORT_NAME   OUT VARCHAR2,
                                      P_MODULE_ID        IN  VARCHAR2,
                                      P_CURR_PORT_CD     IN  VARCHAR2);

    -- Source: WHEN-NEW-FORM-INSTANCE: P_CURR_PORT_CD != 99 -> P_PORT_CD / P_PORT_NAME / P_LOV_PORT invisible
    -- APEX  : page-load DA "PORT HIDE" (server condition) of P8801_P_PORT_CD / P8801_P_PORT_NAME.
    FUNCTION PORT_IS_VISIBLE (P_CURR_PORT_CD IN VARCHAR2)
       RETURN BOOLEAN;

    -- =========================================================================
    -- BLOCK CALLING_PARAMETERS  (control block: report parameters)
    -- =========================================================================
    -- Source: P_PORT_CD.KEY-LISTVAL / P_LOV_PORT -> REP_LOV_SD_PORTS; WHEN-VALIDATE-ITEM SELECT PORT_NAME
    --         -> Popup LOV LOV_SD_PORTS, name = Additional Output (rule 3j); no member.
    -- Source: P_DCLTN_STA_CD.KEY-LISTVAL / LOV_DCLTN_STA_CD -> LOV form LOV_DCLTN_STATUS (DCLTN_TYPE 1)
    --         -> Popup LOV SPSS8801_DECLARATION_STATUSES, DCLTN_STA_DESC = Additional Output; no member.
    --         WHEN-VALIDATE-ITEM = copy of the port trigger (SELECT PORT_NAME INTO :P_PORT_NAME WHERE PORT_CD =
    --         :P_PORT_CD) - a Forms bug, not converted (spec D4).
    -- Source: START_DT / END_DT (Datetime10 Hijri; WHEN-VALIDATE-ITEM HIJDATE.VALID_HIJ_DATE) -> Hijri Text Fields,
    --         both required by PU CHECK_VAL ('يجب إدخال تاريخ البداية والنهاية').
    -- Source: P_GRP_ID.KEY-LISTVAL / P_GRP_LOV -> LOV form LOV_GROUP_ID -> Popup LOV SPSS8801_DECLARATION_GROUPS,
    --         GRP_NAME = Additional Output; WHEN-VALIDATE-ITEM NO_DATA_FOUND -> DispArbMsg(1,150): the Popup LOV
    --         refuses an unknown group (spec D2); no member.
    -- Source: P_LIC_TYPE.WHEN-LIST-CHANGED (empty -> P_LIC_NBR := NULL, invisible; else visible) -> page DA.

    -- =========================================================================
    -- BLOCK TOOLBAR  (PRINT -> page 0 button REPORT_PRINT)
    -- =========================================================================
    -- Source: PU CHECK_VAL (KEY-F5; PU PRINT_CHECK_VAL KEY-F4 differs - spec D1):
    --   START_DT or END_DT empty -> 'يجب إدخال تاريخ البداية والنهاية';
    --   P_CURR_PORT_CD := NVL(:P_PORT_CD, :PARAMETER.P_CURR_PORT_CD) (report heading only);
    --   SELECT COUNT(1) FROM DUAL WHERE EXISTS (DECLARATIONS DCLTN, SEA_DLVY_ORDERS SDO joined on port / ISN,
    --   DCLTN_NBR not null, GROUP_ID / DCLTN_STA_CD / LIC_TYPE / LIC_NBR = NVL(:item, column), DCLTN_DT BETWEEN);
    --   0 -> 'لا يوجد سجلات تحقق المطلوب'; else REP.Run_Product(SPSS8801) with START_DT, END_DT, P_CURR_PORT_CD,
    --   P_GRP_ID, P_DCLTN_STA_CD, P_LIC_TYPE, P_LIC_NBR, whereord (status <> 5: inner joins; empty / 5: outer
    --   joins + containers not out of the gate), P_MODULE_NAME, P_REPORT_NO.
    -- APEX  : DA "REPORT_PRINT" (custom event of page 0): FOS, Items to Return P8801_REPORT_URL.
    PROCEDURE PRINT_CHECK_VAL (P_PORT_CD        IN  VARCHAR2,
                               P_DCLTN_STA_CD   IN  VARCHAR2,
                               P_START_DT       IN  VARCHAR2,
                               P_END_DT         IN  VARCHAR2,
                               P_GRP_ID         IN  VARCHAR2,
                               P_LIC_TYPE       IN  VARCHAR2,
                               P_LIC_NBR        IN  VARCHAR2,
                               P_REPORT_NO      IN  VARCHAR2,
                               P_HERO_TITLE     IN  VARCHAR2,
                               P_CURR_PORT_CD   IN  VARCHAR2,
                               P_REPORT_URL     OUT VARCHAR2);

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================
    -- Source: REP.Run_Product(REPORTS, :PARAMETER.P_REPORT_PATH || :PARAMETER.P_REPORT_FILE, ...)
    -- Returns the ardpdf link of SPSS8801_ARD.ARD_SPSS8801 (standard 13-c), parameters in the order of
    -- plsql/SPSS8801/SPSS8801_ARD_spec.sql: 1 P_CURR_PORT_CD, 2 START_DT (YYYY-MM-MI), 3 END_DT (YYYY-MM-MI),
    -- 4 P_DCLTN_STA_CD, 5 P_GRP_ID, 6 P_LIC_TYPE, 7 P_LIC_NBR, 8 P_MODULE_NAME, 9 P_REPORT_NO
    -- (whereord -> binds in the ARD). ARD_URL / ARD_DSNAME: SC_PORT_SETTING (SYSOBJ_ID 999, PORT_CD 99).
    -- Not sent: DESTYPE, PARAMFORM, PRINTJOB, MAXIMIZE, ORACLE_SHUTDOWN (Reports options).
    FUNCTION PRINT_SPSS8801_ARD (p_curr_port_cd   IN VARCHAR2,
                                 p_start_dt       IN VARCHAR2,
                                 p_end_dt         IN VARCHAR2,
                                 p_dcltn_sta_cd   IN VARCHAR2,
                                 p_grp_id         IN VARCHAR2,
                                 p_lic_type       IN VARCHAR2,
                                 p_lic_nbr        IN VARCHAR2,
                                 p_module_name    IN VARCHAR2,
                                 p_report_no      IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only)
    -- =========================================================================
    -- APEX-DA: [Source: P_LIC_TYPE.WHEN-LIST-CHANGED] -> DA "P_LIC_TYPE WHEN-LIST-CHANGED" (show / clear + hide).
    -- APEX-DA: [Source: KEY-PRINT = NULL; PU V_MFST_TYPE (P_MFST_TYPE does not exist, never called)] -> no member.
    -- APEX-DA: [Source: WHEN-WINDOW-ACTIVATED, PRE-FORM, LOAD_ZATCA_LOGOS, block ZATCA_LOGOS] -> f345 shell.

END SPSS8801;
/
SHOW ERRORS

-- -----------------------------------------------------------------------------
-- Synonym and grants (run as a user allowed to create public synonyms / grant on LIB_APX_USR)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PUBLIC SYNONYM SPSS8801 FOR LIB_APX_USR.SPSS8801;

GRANT EXECUTE ON LIB_APX_USR.SPSS8801 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8801 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8801 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS8801 TO CUSTOMS;
