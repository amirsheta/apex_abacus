-- =============================================================================
-- Package     : SPSS8955             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS8955.fmb (Oracle Forms 12c) - report parameter form of SPSS8955.rdf
--               (X-ray inspection containers of one declaration, import or export: declaration, manifests / BLs,
--               the container counts and the lists direct X-ray / manual then X-ray / door then X-ray / manual / ISD)
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS) built from f345
--               page 8955 (SPSS8955) - report page: no search page, no DML
-- Author      : Claude Code
-- Created     : 2026-12-16
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS (items in navigation order)
--               -> BLOCK TOOLBAR (PRINT) -> PROGRAM UNITS (PRINT_SPSS8955_ARD).
-- Report      : SPSS8955.rdf is the ARD package SPSS8955_ARD (plsql/SPSS8955, standard 13-c,
--               scripts/gen_ard_spss_reports.py). The form runs only P_REPORT_FILE = SPSS8955.REP (SPSS8955E.rdf is
--               not called - spec D1). REP.Run_Product becomes PRINT_SPSS8955_ARD, which returns the ardpdf link; the
--               page opens it in a new tab (standard 13-b). Report page buttons: PRINT, CLEAR, BACK only.
-- Decisions   : CHECK_VAL (KEY-F4 / KEY-F5, SCREEN) and PRINT_CHECK_VAL (KEY-PRINT, PRINTER) are identical except
--               DESTYPE: one member PRINT_CHECK_VAL. (spec D2) several declarations with the typed number: Forms opened
--               LOV_DCLTN; here a message asks to pick the declaration from the Popup LOV.
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P8955_<ITEM> -> P_<ITEM>; application items keep their name
--               (P_CURR_PORT_CD). Inside SQL a parameter is qualified with its member name.
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no COMMIT / ROLLBACK; no V('...').
-- Owner       : LIB_APX_USR; public synonym SPSS8955 + EXECUTE grants at the end of this file.
--               LIB_APX_USR needs direct grants: SELECT on SD_PORTS, DECLARATIONS, VSSL_CNTNRS, VSSL_CNTNR_INSPCTS,
--               VSSL_BL_ITEMS, VSSL_BLS, SEA_DLVY_ITEMS, SEA_DLVY_ORDERS; EXECUTE on FORMS_APX.
-- Status      : NOT COMPILED.
-- History     : 2026-12-16 Claude Code 001 Initial migration (report = new ARD package SPSS8955_ARD 001,
--                          ARD_URL / ARD_DSNAME from SC_PORT_SETTING 999 / 99, as SPSS8952)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8955 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8955';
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
    --   :REPORT_NO := :PARAMETER.P_SYS_ID || '-' || :PARAMETER.P_REP_NO;   -> FORMS_APX.REPORT_NUMBER
    --   IF :PARAMETER.P_CURR_PORT_CD != 99 THEN SELECT ' ' || PORT_NAME INTO :P_PORT_NAME ...; :P_PORT_CD :=
    --      P_CURR_PORT_CD; :PORT_TITLE := :P_PORT_NAME; P_PORT_CD / P_LOV_PORT / P_PORT_NAME invisible;
    --   ELSE :P_PORT_NAME := NULL; END IF.   CALLING_PARAMETERS.WHEN-CREATE-RECORD (same port) is covered here.
    -- APEX  : Process "WHEN-NEW-FORM-INSTANCE" (Before Header).
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_REPORT_NO        OUT VARCHAR2,
                                      P_PORT_CD          OUT VARCHAR2,
                                      P_CURR_PORT_NAME   OUT VARCHAR2,
                                      P_MODULE_ID        IN  VARCHAR2,
                                      P_CURR_PORT_CD     IN  VARCHAR2);

    -- Source: WHEN-NEW-FORM-INSTANCE: P_CURR_PORT_CD != 99 -> P_PORT_CD / P_PORT_NAME / P_LOV_PORT invisible
    -- APEX  : page-load DA "PORT HIDE" (server condition) of P8955_P_PORT_CD / P8955_P_PORT_NAME.
    FUNCTION PORT_IS_VISIBLE (P_CURR_PORT_CD IN VARCHAR2)
       RETURN BOOLEAN;

    -- =========================================================================
    -- BLOCK CALLING_PARAMETERS  (control block: report parameters)
    -- =========================================================================
    -- Source: P_PORT_CD.KEY-LISTVAL / P_LOV_PORT -> REP_LOV_SD_PORTS (:GLOBAL.PORT_CD / PORT_NAME)
    --         -> Popup LOV LOV_SD_PORTS, name = Additional Output (rule 3j); no member.
    -- Source: DCLTN_NBR.KEY-LISTVAL / SELECT button -> LOV form LOV_DCLTN (PORT_CD = P_CURR_PORT_CD, ONLY_IMP_OR_EXP
    --         = :DCLTN_TYPE) -> Popup LOV SPSS8955_DECLARATIONS (LOV_APX.LOV_DIRECTION_DECLARATIONS on P8955_P_PORT_CD),
    --         DCLTN_ISN / DCLTN_DT = Additional Outputs.
    -- Source: DCLTN_NBR.WHEN-VALIDATE-ITEM -> PU VALIDATE_DCLTN_NBR
    --   SELECT DCLTN_ISN, DCLTN_DT FROM DECLARATIONS WHERE PORT_CD = :P_PORT_CD AND DCLTN_NBR = :DCLTN_NBR AND
    --   (DCLTN_DT = :DCLTN_DT OR :DCLTN_DT IS NULL) AND direction; NO_DATA_FOUND -> DispArbMsg(21,966);
    --   TOO_MANY_ROWS -> LOV_DCLTN (spec D2). ISN / date are the Additional Outputs of the Popup LOV (rule 3j):
    --   only the check is kept. NULL = valid.
    -- APEX  : DA "DCLTN_NBR WHEN-VALIDATE-ITEM": FORMS_APX.CHECK_ERROR(DCLTN_NBR_VALIDATION(...)).
    FUNCTION DCLTN_NBR_VALIDATION (P_PORT_CD      IN VARCHAR2,
                                   P_DCLTN_NBR    IN VARCHAR2,
                                   P_DCLTN_TYPE   IN VARCHAR2,
                                   P_DCLTN_ISN    IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- BLOCK TOOLBAR  (PRINT -> page 0 button REPORT_PRINT)
    -- =========================================================================
    -- Source: PU CHECK_VAL (KEY-F4 / KEY-F5; PU PRINT_CHECK_VAL of KEY-PRINT identical but DESTYPE PRINTER):
    --   DCLTN_NBR empty -> 'يجب إدخال رقم البيان'; V_MFST_PORT_CD = :P_PORT_CD, 34 -> 30;
    --   EXISTS an X-ray inspection (INSPCT_ACTN_CD 5) container of the declaration (import through the DO, export
    --   through VSSL_BLS with VCI.PORT_CD = V_MFST_PORT_CD) else DispArbMsg(1,100);
    --   REP.Run_Product(SPSS8955) with P_DCLTN_ISN, P_CURR_PORT_CD (:P_PORT_CD), P_DCLTN_MODE (:DCLTN_TYPE),
    --   P_MODULE_NAME, P_REPORT_NO (P_PORT_TYPE / P_MFST_PORT_CD are not RDF parameters: not sent).
    -- APEX  : DA "REPORT_PRINT" (custom event of page 0): FOS, Items to Return P8955_REPORT_URL.
    PROCEDURE PRINT_CHECK_VAL (P_PORT_CD        IN  VARCHAR2,
                               P_DCLTN_NBR      IN  VARCHAR2,
                               P_DCLTN_ISN      IN  VARCHAR2,
                               P_DCLTN_TYPE     IN  VARCHAR2,
                               P_REPORT_NO      IN  VARCHAR2,
                               P_HERO_TITLE     IN  VARCHAR2,
                               P_REPORT_URL     OUT VARCHAR2);

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================
    -- Source: REP.Run_Product(REPORTS, :PARAMETER.P_REPORT_PATH || :PARAMETER.P_REPORT_FILE, ...)
    -- Returns the ardpdf link of SPSS8955_ARD.ARD_SPSS8955 (standard 13-c), parameters in the order of
    -- plsql/SPSS8955/SPSS8955_ARD_spec.sql: 1 P_CURR_PORT_CD, 2 P_DCLTN_ISN, 3 P_DCLTN_MODE, 4 P_MODULE_NAME,
    -- 5 P_REPORT_NO. ARD_URL / ARD_DSNAME: SC_PORT_SETTING (SYSOBJ_ID 999, PORT_CD 99).
    FUNCTION PRINT_SPSS8955_ARD (p_curr_port_cd   IN VARCHAR2,
                                 p_dcltn_isn      IN VARCHAR2,
                                 p_dcltn_mode     IN VARCHAR2,
                                 p_module_name    IN VARCHAR2,
                                 p_report_no      IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only)
    -- =========================================================================
    -- APEX-DA: [Source: DCLTN_NBR / DCLTN_DT.WHEN-NEW-ITEM-INSTANCE, SELECT button 'يجب تحديد نوع البيان أولاً'] ->
    --          DCLTN_TYPE always has a value (initial 1, no empty entry) and is a cascading parent of the declaration
    --          Popup LOV; DA "DCLTN_TYPE WHEN-LIST-CHANGED" clears the declaration.
    -- APEX-DA: [Source: SELECT button (DO_KEY LIST_VALUES)] -> the Popup LOV button.
    -- APEX-DA: [Source: WHEN-WINDOW-ACTIVATED, PRE-FORM, block ZATCA_LOGOS] -> f345 shell.

END SPSS8955;
/
SHOW ERRORS

-- -----------------------------------------------------------------------------
-- Synonym and grants (run as a user allowed to create public synonyms / grant on LIB_APX_USR)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PUBLIC SYNONYM SPSS8955 FOR LIB_APX_USR.SPSS8955;

GRANT EXECUTE ON LIB_APX_USR.SPSS8955 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8955 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8955 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS8955 TO CUSTOMS;
