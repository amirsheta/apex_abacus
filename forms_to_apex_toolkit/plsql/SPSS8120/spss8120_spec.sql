-- =============================================================================
-- Package     : SPSS8120             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS8120.fmb (Oracle Forms 12c) - report parameter form of SPSS8120.rdf
--               (inquire and print the manifests of a vessel: port, vessel / IMO, type, Hijri period)
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS) built from f345
--               page 8120 (SPSS8120) - report page: no search page, no DML
-- Author      : Claude Code
-- Created     : 2026-12-09
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS (items in navigation order)
--               -> BLOCK TOOLBAR (PRINT) -> PROGRAM UNITS (PRINT_SPSS8120_ARD).
-- Report      : SPSS8120.rdf is the ARD package SPSS8120_ARD (plsql/SPSS8120, standard 13-c,
--               scripts/gen_ard_spss_reports.py). REP.Run_Product becomes PRINT_SPSS8120_ARD, which returns the ardpdf
--               link; the page opens it in a new tab (standard 13-b). Report page buttons: PRINT, CLEAR, BACK only.
-- Decisions   : (spec D1) CHECK_VALUE (KEY-F5, DESTYPE SCREEN: checks + count) and PRINT_CHECK_VAL (KEY-PRINT /
--               KEY-F4, DESTYPE PRINTER: no checks, no P_IMO_CD) -> one member PRINT_CHECK_VAL with the CHECK_VALUE
--               checks and all parameters, one PDF.
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P8120_<ITEM> -> P_<ITEM>; application items keep their name
--               (P_CURR_PORT_CD). Inside SQL a parameter is qualified with its member name. Hijri dates arrive as
--               text in FORMS_APX.HIJRI_DATE_FORMAT (P_FROM / P_TO, Hijri picker).
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no COMMIT / ROLLBACK; no V('...').
-- Owner       : LIB_APX_USR; public synonym SPSS8120 + EXECUTE grants at the end of this file.
--               LIB_APX_USR needs direct grants: SELECT on SD_PORTS, VSSL_MFSTS, SHIPS, SHPG_AGNTS, COUNTRIES,
--               SC_PORT_SETTING; EXECUTE on FORMS_APX.
-- Status      : NOT COMPILED.
-- History     : 2026-12-09 Claude Code 001 Initial migration (report as ARD package SPSS8120_ARD, ARD_URL /
--                          ARD_DSNAME from SC_PORT_SETTING 999 / 99, as the IMPR / SPSS8809 report screens)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8120 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8120';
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
    --   :REPORT_NO := :PARAMETER.P_SYS_ID || '-' || :PARAMETER.P_REP_NO;   -> FORMS_APX.REPORT_NUMBER
    --   IF :PARAMETER.P_CURR_PORT_CD != 99 THEN SELECT PORT_NAME INTO :P_CURR_PORT_NAME ...;
    --      SET_ITEM_PROPERTY(P_PORT_CD / P_PORT_NAME / P_LOV_PORT, VISIBLE, FALSE); ELSE :P_CURR_PORT_NAME := NULL;
    --   (populat_list -> Select List on LOV_MFST_TYPES; window / title / logo lines -> f345 shell)
    -- P_PORT_CD gets the user's port outside head office (the hidden port; the ship LOV reads it).
    -- APEX  : Process "WHEN-NEW-FORM-INSTANCE" (Before Header).
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_REPORT_NO        OUT VARCHAR2,
                                      P_PORT_CD          OUT VARCHAR2,
                                      P_CURR_PORT_NAME   OUT VARCHAR2,
                                      P_MODULE_ID        IN  VARCHAR2,
                                      P_CURR_PORT_CD     IN  VARCHAR2);

    -- Source: WHEN-NEW-FORM-INSTANCE, branch P_CURR_PORT_CD != 99 (VISIBLE FALSE). TRUE = head office.
    -- APEX  : server-side condition of P8120_P_PORT_CD / P8120_P_PORT_NAME.
    FUNCTION P_PORT_CD_IS_VISIBLE (P_CURR_PORT_CD IN VARCHAR2)
       RETURN BOOLEAN;

    -- =========================================================================
    -- BLOCK CALLING_PARAMETERS  (control block: report parameters)
    -- =========================================================================
    -- Source: CALLING_PARAMETERS.P_PORT_CD.POST-CHANGE (port name; NO_DATA_FOUND -> NULL) +
    --         P_LOV_PORT -> REP_LOV_SD_PORTS. The name is the Additional Output of the Popup LOV (rule 3j); this
    --         returns the check only: 'رمز الجمرك غير صحيح' for an unknown port, NULL = OK. SUGGESTION: POST-CHANGE
    --         had no message (the name stayed empty).
    FUNCTION P_PORT_CD_VALIDATION (P_PORT_CD IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: CALLING_PARAMETERS.SHIP_CD.WHEN-VALIDATE-ITEM (= POST-CHANGE)
    --   port visible and empty -> 'يجب اختيار الجمرك '; SELECT VSSL_ARBC_NAME, SHP.NTLY_CTRY_CD, L_CTRY.CRTY_ARBC_NAME
    --   FROM SHIPS SHP, COUNTRIES L_CTRY WHERE ... SHP.SHIP_CD = :SHIP_CD AND PORT_CD = V_PORT; NO_DATA_FOUND -> NULL.
    -- VSSL_ARBC_NAME / NTLY_CTRY_CD are Additional Outputs of the Popup LOV (rule 3j); this returns the one value the
    -- LOV has not, the country name, and raises the Forms message.
    -- APEX  : DA "SHIP_CD WHEN-VALIDATE-ITEM" (change of P8120_SHIP_CD), FOS.
    PROCEDURE SHIP_CD_WHEN_VALIDATE_ITEM (P_PORT_CD                IN  VARCHAR2,
                                          P_SHIP_CD                IN  VARCHAR2,
                                          P_CURR_PORT_CD           IN  VARCHAR2,
                                          P_L_CTRY_CRTY_ARBC_NAME  OUT VARCHAR2);

    -- Source: CALLING_PARAMETERS.P_FROM / P_TO.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE) -> page DA
    --         FORMS_APX.HIJRI_DATE_ERROR (no member).

    -- =========================================================================
    -- BLOCK TOOLBAR  (PRINT -> page 0 button REPORT_PRINT)
    -- =========================================================================
    -- Source: PU CHECK_VALUE (KEY-F5) + PU PRINT_CHECK_VAL (KEY-PRINT / KEY-F4) - spec D1:
    --   port (head office only) required -> 'يجب اختيار الجمرك '; P_FROM / P_TO required -> DISPARBMSG(1, 90);
    --   P_FROM > P_TO -> DISPARBMSG(1, 50); SELECT count(*) FROM COUNTRIES, SHIPS, SHPG_AGNTS, VSSL_MFSTS (the Q_1
    --   filter); 0 -> 'لا يوجد سجلات تحقق المطلوب'; else REP.Run_Product(SPSS8120) with P_REPORT_NO, P_MODULE_NAME,
    --   P_CURR_PORT_CD, P_SHIP_CD, P_IMO_CD, P_MFST_TYPE, START_DT, END_DT.
    -- APEX  : DA "REPORT_PRINT" (custom event of page 0): FOS, Items to Return P8120_REPORT_URL.
    PROCEDURE PRINT_CHECK_VAL (P_PORT_CD        IN  VARCHAR2,
                               P_SHIP_CD        IN  VARCHAR2,
                               P_IMO_CD         IN  VARCHAR2,
                               P_MFST_TYPE      IN  VARCHAR2,
                               P_FROM           IN  VARCHAR2,
                               P_TO             IN  VARCHAR2,
                               P_REPORT_NO      IN  VARCHAR2,
                               P_HERO_TITLE     IN  VARCHAR2,
                               P_CURR_PORT_CD   IN  VARCHAR2,
                               P_REPORT_URL     OUT VARCHAR2);

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================
    -- Source: REP.Run_Product(REPORTS, :PARAMETER.P_REPORT_PATH || :PARAMETER.P_REPORT_FILE, ...)
    -- Returns the ardpdf link of SPSS8120_ARD.ARD_SPSS8120 (standard 13-c), parameters in the order of
    -- SPSS8120_ARD_spec.sql: 1 P_CURR_PORT_CD, 2 P_SHIP_CD, 3 P_IMO_CD, 4 P_MFST_TYPE, 5 START_DT, 6 END_DT
    -- ('YYYY-MM-MI'), 7 P_MODULE_NAME, 8 P_REPORT_NO. ARD_URL / ARD_DSNAME: SC_PORT_SETTING (SYSOBJ_ID 999,
    -- PORT_CD 99); missing -> error message. Not sent: DESTYPE, DESNAME, PARAMFORM, PRINTJOB, MAXIMIZE,
    -- ORACLE_SHUTDOWN (Reports Runtime options; WIN_API_DIALOG.SELECT_PRINTER -> the browser prints the PDF).
    FUNCTION PRINT_SPSS8120_ARD (p_curr_port_cd  IN VARCHAR2,
                                 p_ship_cd       IN VARCHAR2,
                                 p_imo_cd        IN VARCHAR2,
                                 p_mfst_type     IN VARCHAR2,
                                 p_start_dt      IN VARCHAR2,
                                 p_end_dt        IN VARCHAR2,
                                 p_module_name   IN VARCHAR2,
                                 p_report_no     IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only)
    -- =========================================================================
    -- APEX-DA: [Source: PU POPULAT_LIST (CG_REF_CODES MFST_TYPES)] -> Select List P8120_MFST_TYPE on LOV_MFST_TYPES
    --          (empty = every type, as the Q_1 filter).
    -- APEX-DA: [Source: FROM_BUTTON_LOV / KEY-LISTVAL -> PU CHECK_LIST_VAL -> LOV form LOV_SHIPS (P_PORT_CD;
    --          :GLOBAL.SHIP_CD)] -> Popup LOV P8120_SHIP_CD on SPSS8120_SHIPS (cascading parent the port).
    -- APEX-DA: [Source: P_LOV_PORT / KEY-LISTVAL -> PU CHECK_LIST_VAL1 -> REP_LOV_SD_PORTS] -> Popup LOV P8120_P_PORT_CD.
    -- APEX-DA: [Source: P_FROM / P_TO KEY-LISTVAL / KEY-F4 (intrface.Disp_Calendar / Disp_date_con)] -> Hijri picker.
    -- APEX-DA: [Source: KEY-F8 EXIT_FORM, WHEN-WINDOW-ACTIVATED, PRE-FORM, LOAD_ZATCA_LOGOS, block ZATCA_LOGOS]
    --          -> f345 shell (page 0 BACK, hero, header).

END SPSS8120;
/
SHOW ERRORS

-- -----------------------------------------------------------------------------
-- Synonym and grants (run as a user allowed to create public synonyms / grant on LIB_APX_USR)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PUBLIC SYNONYM SPSS8120 FOR LIB_APX_USR.SPSS8120;

GRANT EXECUTE ON LIB_APX_USR.SPSS8120 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8120 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8120 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS8120 TO CUSTOMS;
