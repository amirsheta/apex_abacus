-- =============================================================================
-- Package     : SPSS8951             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS8951.fmb (Oracle Forms 12c) - report parameter form of SPSS8951.rdf
--               (تقرير بجميع الحاويات التي تم فحصها بجهاز الأشعة: last X-ray inspection (action 1) of a Hijri
--               period, detailed or statistics per day, optional importer and broker licence)
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS) built from f345
--               page 8951 (SPSS8951) - report page: no search page, no DML
-- Author      : Claude Code
-- Created     : 2026-12-16
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS (items in navigation order)
--               -> BLOCK TOOLBAR (PRINT) -> PROGRAM UNITS (PRINT_SPSS8951_ARD).
-- Report      : SPSS8951.rdf is the ARD package SPSS8951_ARD (plsql/SPSS8951, standard 13-c,
--               scripts/gen_ard_spss_reports.py). REP.Run_Product becomes PRINT_SPSS8951_ARD, which returns the ardpdf
--               link; the page opens it in a new tab (standard 13-b). Report page buttons: PRINT, CLEAR, BACK only.
-- Decisions   : (spec D1) CHECK_VAL (KEY-F4/F5, SCREEN) and PRINT_CHECK_VAL (KEY-PRINT, PRINTER) are identical except
--               DESTYPE: one member PRINT_CHECK_VAL.
--               (spec D2) the Forms count (EXISTS of a UNION whose 2nd part is an aggregate COUNT) always finds a row,
--               so 'لا يوجد سجلات تحقق المطلوب' never appeared; here the count tests the two branches as intended.
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P8951_<ITEM> -> P_<ITEM>; application items keep their name
--               (P_CURR_PORT_CD). Inside SQL a parameter is qualified with its member name.
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no COMMIT / ROLLBACK; no V('...').
-- Owner       : LIB_APX_USR; public synonym SPSS8951 + EXECUTE grants at the end of this file.
--               LIB_APX_USR needs direct grants: SELECT on SD_PORTS, IMPORTERS, BRKIMPS, BRKR_MSTR, VSSL_CNTNR_INSPCTS,
--               VSSL_CNTNRS, VSSL_BL_ITEMS, VSSL_BLS, SEA_DLVY_ITEMS, SEA_DLVY_ORDERS, DECLARATIONS; EXECUTE on FORMS_APX.
-- Status      : NOT COMPILED.
-- History     : 2026-12-16 Claude Code 001 Initial migration (report = new ARD package SPSS8951_ARD 001,
--                          ARD_URL / ARD_DSNAME from SC_PORT_SETTING 999 / 99, as SPSS8801)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8951 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8951';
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
    --   IF :PARAMETER.P_CURR_PORT_CD != 99 THEN SELECT PORT_NAME INTO :P_CURR_PORT_NAME ...; :P_PORT_CD := P_CURR_PORT_CD;
    --      P_LOV_PORT / P_PORT_NAME / P_PORT_CD invisible; ELSE :P_CURR_PORT_NAME := NULL; END IF;
    --   (CALLING_PARAMETERS.WHEN-NEW-RECORD-INSTANCE sets the same P_PORT_CD.)
    --   LIC_TYPE (P_LIC_TYPE list from CG_REF_CODES 'LICENSE TYPE') -> Select List on LOV SPSS8951_LICENSE_TYPES.
    --   window / title / LOAD_ZATCA_LOGOS -> f345 shell.
    -- APEX  : Process "WHEN-NEW-FORM-INSTANCE" (Before Header).
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_REPORT_NO        OUT VARCHAR2,
                                      P_PORT_CD          OUT VARCHAR2,
                                      P_CURR_PORT_NAME   OUT VARCHAR2,
                                      P_MODULE_ID        IN  VARCHAR2,
                                      P_CURR_PORT_CD     IN  VARCHAR2);

    -- Source: WHEN-NEW-FORM-INSTANCE: P_CURR_PORT_CD != 99 -> P_PORT_CD / P_PORT_NAME / P_LOV_PORT invisible
    -- APEX  : page-load DA "PORT HIDE" (server condition) of P8951_P_PORT_CD / P8951_P_PORT_NAME.
    FUNCTION PORT_IS_VISIBLE (P_CURR_PORT_CD IN VARCHAR2)
       RETURN BOOLEAN;

    -- =========================================================================
    -- BLOCK CALLING_PARAMETERS  (control block: report parameters)
    -- =========================================================================
    -- Source: P_PORT_CD.KEY-LISTVAL / P_LOV_PORT -> REP_LOV_SD_PORTS; WHEN-VALIDATE-ITEM SELECT PORT_NAME
    --         -> Popup LOV LOV_SD_PORTS, name = Additional Output (rule 3j); no member.
    -- Source: START_DT / END_DT (Datetime10 Hijri; WHEN-VALIDATE-ITEM HIJDATE.VALID_HIJ_DATE) -> Hijri Text Fields.

    -- Source: P_IMPR_NBR.WHEN-VALIDATE-ITEM
    --   licence type + number + importer given: importer must be in BRKIMPS of the port / licence
    --     (SELECT ARBC_IMPR_NAME ... IMPR_NBR IN (SELECT IMPR_NBR FROM BRKIMPS ...)) NO_DATA_FOUND -> DispArbMsg(21,965);
    --   else importer of the port (IMPORTERS) NO_DATA_FOUND -> DispArbMsg(1,130).
    --   The name is the Additional Output of Popup LOV SPSS8951_IMPORTERS (rule 3j): only the check is kept.
    -- APEX  : DA "P_IMPR_NBR WHEN-VALIDATE-ITEM": FORMS_APX.CHECK_ERROR(IMPR_NBR_VALIDATION(...)). NULL = valid.
    FUNCTION IMPR_NBR_VALIDATION (P_PORT_CD        IN VARCHAR2,
                                  P_IMPR_NBR       IN VARCHAR2,
                                  P_LIC_TYPE       IN VARCHAR2,
                                  P_LIC_NBR        IN VARCHAR2,
                                  P_CURR_PORT_CD   IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: P_LIC_TYPE.WHEN-LIST-CHANGED (empty -> P_LIC_NBR / BRKR_NAME := NULL, P_LIC_NBR disabled) -> page DA
    --         (lock, never Disable).
    -- Source: P_LIC_NBR.WHEN-VALIDATE-ITEM
    --   type + number: BRKR_MSTR (PORT_CD = DECODE(:P_LIC_TYPE, 1, NVL(:P_PORT_CD, P_CURR_PORT_CD), 2, 99))
    --     NO_DATA_FOUND -> DispArbMsg(25,20); then importer given: COUNT of BRKIMPS = 0 -> DispArbMsg(21,960).
    --   BRKR_NAME = Additional Output of Popup LOV SPSS8951_BROKERS (rule 3j): only the check is kept.
    -- APEX  : DA "P_LIC_NBR WHEN-VALIDATE-ITEM": FORMS_APX.CHECK_ERROR(LIC_NBR_VALIDATION(...)). NULL = valid.
    FUNCTION LIC_NBR_VALIDATION (P_PORT_CD        IN VARCHAR2,
                                 P_IMPR_NBR       IN VARCHAR2,
                                 P_LIC_TYPE       IN VARCHAR2,
                                 P_LIC_NBR        IN VARCHAR2,
                                 P_CURR_PORT_CD   IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- BLOCK TOOLBAR  (PRINT -> page 0 button REPORT_PRINT)
    -- =========================================================================
    -- Source: PU CHECK_VAL (KEY-F4 / KEY-F5; PU PRINT_CHECK_VAL of KEY-PRINT identical but DESTYPE PRINTER - spec D1):
    --   START_DT / END_DT both given and END_DT < START_DT -> DispArbMsg(1,50); one empty -> DispArbMsg(1,90);
    --   port: head office -> :P_PORT_CD, else P_CURR_PORT_CD; V_MFST_PORT_CD = port, 34 -> 30;
    --   SELECT COUNT(1) FROM DUAL WHERE EXISTS (DO branch UNION BL branch) (spec D2);
    --   0 -> 'لا يوجد سجلات تحقق المطلوب'; else REP.Run_Product(SPSS8951) with P_CURR_PORT_CD (:P_PORT_CD), P_REP_SELECT,
    --   P_IMPR_NBR, P_LIC_TYPE, P_LIC_NBR, START_DT, END_DT, P_REPORT_NO, P_MODULE_NAME, P_MFST_PORT_CD.
    -- APEX  : DA "REPORT_PRINT" (custom event of page 0): FOS, Items to Return P8951_REPORT_URL.
    PROCEDURE PRINT_CHECK_VAL (P_PORT_CD        IN  VARCHAR2,
                               P_START_DT       IN  VARCHAR2,
                               P_END_DT         IN  VARCHAR2,
                               P_IMPR_NBR       IN  VARCHAR2,
                               P_LIC_TYPE       IN  VARCHAR2,
                               P_LIC_NBR        IN  VARCHAR2,
                               P_REP_SELECT     IN  VARCHAR2,
                               P_REPORT_NO      IN  VARCHAR2,
                               P_HERO_TITLE     IN  VARCHAR2,
                               P_CURR_PORT_CD   IN  VARCHAR2,
                               P_REPORT_URL     OUT VARCHAR2);

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================
    -- Source: REP.Run_Product(REPORTS, :PARAMETER.P_REPORT_PATH || :PARAMETER.P_REPORT_FILE, ...)
    -- Returns the ardpdf link of SPSS8951_ARD.ARD_SPSS8951 (standard 13-c), parameters in the order of
    -- plsql/SPSS8951/SPSS8951_ARD_spec.sql: 1 P_MFST_PORT_CD, 2 P_CURR_PORT_CD, 3 START_DT (YYYY-MM-MI),
    -- 4 END_DT (YYYY-MM-MI), 5 P_REP_SELECT, 6 P_IMPR_NBR, 7 P_LIC_TYPE, 8 P_LIC_NBR, 9 P_MODULE_NAME, 10 P_REPORT_NO.
    -- ARD_URL / ARD_DSNAME: SC_PORT_SETTING (SYSOBJ_ID 999, PORT_CD 99).
    -- Not sent: DESTYPE, PARAMFORM, PRINTJOB, MAXIMIZE, ORACLE_SHUTDOWN (Reports options).
    FUNCTION PRINT_SPSS8951_ARD (p_mfst_port_cd   IN VARCHAR2,
                                 p_curr_port_cd   IN VARCHAR2,
                                 p_start_dt       IN VARCHAR2,
                                 p_end_dt         IN VARCHAR2,
                                 p_rep_select     IN VARCHAR2,
                                 p_impr_nbr       IN VARCHAR2,
                                 p_lic_type       IN VARCHAR2,
                                 p_lic_nbr        IN VARCHAR2,
                                 p_module_name    IN VARCHAR2,
                                 p_report_no      IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only)
    -- =========================================================================
    -- APEX-DA: [Source: P_LIC_TYPE.WHEN-LIST-CHANGED] -> DA "P_LIC_TYPE WHEN-LIST-CHANGED" (unlock / clear + lock).
    -- APEX-DA: [Source: BRKR_B / IMPR_NBR_B (GO_ITEM + LIST_VALUES)] -> the Popup LOV buttons.
    -- APEX-DA: [Source: WHEN-WINDOW-ACTIVATED, PRE-FORM, LOAD_ZATCA_LOGOS, block ZATCA_LOGOS] -> f345 shell.

END SPSS8951;
/
SHOW ERRORS

-- -----------------------------------------------------------------------------
-- Synonym and grants (run as a user allowed to create public synonyms / grant on LIB_APX_USR)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PUBLIC SYNONYM SPSS8951 FOR LIB_APX_USR.SPSS8951;

GRANT EXECUTE ON LIB_APX_USR.SPSS8951 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8951 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8951 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS8951 TO CUSTOMS;
