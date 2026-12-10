-- =============================================================================
-- Package     : SPSS8413             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS8413.fmb (Oracle Forms 12c) - report parameter form of SPSS8413.rdf
--               (طباعة إشعار لمالك بوليصة مفتحة بالجمرك: the notice «إخطار بمضي المدة النظامية» to the owner of one
--               unclaimed BL of a manifest of type 1, with its items)
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS) built from f345
--               page 8413 (SPSS8413) - report page: no search page, no DML
-- Author      : Claude Code
-- Created     : 2026-12-10
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS (items in navigation order)
--               -> BLOCK TOOLBAR (PRINT) -> PROGRAM UNITS (PRINT_SPSS8413_ARD).
-- Report      : SPSS8413.rdf is the ARD package SPSS8413_ARD (plsql/SPSS8413, standard 13-c,
--               scripts/gen_ard_spss_reports.py). REP.Run_Product becomes PRINT_SPSS8413_ARD, which returns the ardpdf
--               link; the page opens it in a new tab (standard 13-b). Report page buttons: PRINT, CLEAR, BACK only.
-- Decisions   : (spec D1) KEY-F5 -> PU CHECK_VAL (SCREEN), KEY-F4 -> PU PRINT_CHECK_VAL (PRINTER): one page PRINT that
--               follows CHECK_VAL (user rule IMPR3100), member named PRINT_CHECK_VAL as the report pages.
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P8413_<ITEM> -> P_<ITEM>; application items keep their name
--               (P_CURR_PORT_CD). Inside SQL a parameter is qualified with its member name.
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no COMMIT / ROLLBACK; no V('...').
-- Owner       : LIB_APX_USR; public synonym SPSS8413 + EXECUTE grants at the end of this file.
--               LIB_APX_USR needs direct grants: SELECT on SD_PORTS, VSSL_BLS, SC_PORT_SETTING; EXECUTE on FORMS_APX, HIJDATE_DB.
-- Status      : NOT COMPILED.
-- History     : 2026-12-10 Claude Code 001 Initial migration (report = new ARD package SPSS8413_ARD 001,
--                          ARD_URL / ARD_DSNAME from SC_PORT_SETTING 999 / 99, as SPSS8110)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8413 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8413';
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
    --   IF :PARAMETER.P_CURR_PORT_CD != 99 THEN SELECT PORT_NAME INTO :P_CURR_PORT_NAME ...;
    --      P_LOV_PORT / P_PORT_NAME / P_PORT_CD invisible; ELSE :P_CURR_PORT_NAME := NULL; END IF;
    --   window / title / LOAD_ZATCA_LOGOS -> f345 shell.
    --   outside head office: IF :PARAMETER.P_CURR_PORT_CD = 34 THEN :P_PORT_CD := 30; ELSE :P_PORT_CD := P_CURR_PORT_CD;
    --   PU V_MFST_TYPE (list P_MFST_TYPE from CG_REF_CODES MFST_TYPES) -> hidden P8413_P_MFST_TYPE = 1 (spec D4).
    -- APEX  : Process "WHEN-NEW-FORM-INSTANCE" (Before Header).
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_REPORT_NO        OUT VARCHAR2,
                                      P_PORT_CD          OUT VARCHAR2,
                                      P_CURR_PORT_NAME   OUT VARCHAR2,
                                      P_MODULE_ID        IN  VARCHAR2,
                                      P_CURR_PORT_CD     IN  VARCHAR2);

    -- Source: WHEN-NEW-FORM-INSTANCE: P_CURR_PORT_CD 34 -> manifest port 30, else the user port (outside head office)
    FUNCTION MANIFEST_PORT (P_CURR_PORT_CD IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: WHEN-NEW-FORM-INSTANCE: P_CURR_PORT_CD != 99 -> P_PORT_CD / P_PORT_NAME / P_LOV_PORT invisible
    -- APEX  : page-load DA "PORT HIDE" (server condition) of P8413_P_PORT_CD / P8413_P_PORT_NAME.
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

    -- Source: P_MFST_NBR.KEY-LISTVAL / LOV_MFST_NBR -> LOV form LOV_VSSL_MFSTS (P_MFST_TYPE) -> :GLOBAL.MFST_NBR /
    --         MFST_DT into P_MFST_NBR / START_DT. APEX: Popup LOV SPSS8413_MANIFESTS (LOV_APX.LOV_MANIFEST_NUMBERS),
    --         MFST_DT = Additional Output to P8413_START_DT; no member.
    -- Source: P_BL_SEQ.KEY-LISTVAL / ITEM465 -> LOV form LOV_VSSL_BLS (P_MFST_TYPE, P_MFST_NBR, P_MFST_DT,
    --         NVL(P_PORT_CD, P_CURR_PORT_CD)) -> :GLOBAL.BL_SEQ. APEX: Popup LOV SPSS8413_MANIFEST_BLS
    --         (LOV_APX.LOV_MANIFEST_BLS), typed value allowed; no member.

    -- =========================================================================
    -- BLOCK TOOLBAR  (PRINT -> page 0 button REPORT_PRINT)
    -- =========================================================================
    -- Source: PU CHECK_VAL (KEY-F5) - spec D1:
    --   :START_DT empty -> ' يجب إدخال رقم وتاريخ المانفيست '; :P_BL_SEQ empty -> ' يجب إدخال مسلسل البوليصة ';
    --   :P_PORT_CD empty -> ' يجب إدخال الجمرك ';
    --   SELECT COUNT(1) FROM DUAL WHERE EXISTS (VSSL_BLS VB WHERE port / BL_SEQ / MFST_NBR / MFST_DT (MI-MM-YYYY) /
    --   MFST_TYPE = 1); 0 -> 'لا يوجد سجلات تحقق المطلوب'; else REP.Run_Product(SPSS8413) with P_MFST_DT, P_MFST_NBR,
    --   P_BL_SEQ, P_CURR_PORT_CD (user port), P_MFST_PORT_CD (:P_PORT_CD), P_MODULE_NAME, P_REPORT_NO.
    -- APEX  : DA "REPORT_PRINT" (custom event of page 0): FOS, Items to Return P8413_REPORT_URL.
    PROCEDURE PRINT_CHECK_VAL (P_PORT_CD        IN  VARCHAR2,
                               P_MFST_NBR       IN  VARCHAR2,
                               P_START_DT       IN  VARCHAR2,
                               P_BL_SEQ         IN  VARCHAR2,
                               P_REPORT_NO      IN  VARCHAR2,
                               P_HERO_TITLE     IN  VARCHAR2,
                               P_CURR_PORT_CD   IN  VARCHAR2,
                               P_REPORT_URL     OUT VARCHAR2);

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================
    -- Source: REP.Run_Product(REPORTS, :PARAMETER.P_REPORT_PATH || :PARAMETER.P_REPORT_FILE, ...)
    -- Returns the ardpdf link of SPSS8413_ARD.ARD_SPSS8413 (standard 13-c), parameters in the order of
    -- plsql/SPSS8413/SPSS8413_ARD_spec.sql: 1 P_CURR_PORT_CD (user port: header / signature port name), 2 P_MFST_PORT_CD,
    -- 3 P_MFST_NBR, 4 P_MFST_DT (YYYY-MM-MI), 5 P_BL_SEQ, 6 P_MODULE_NAME, 7 P_REPORT_NO.
    -- ARD_URL / ARD_DSNAME: SC_PORT_SETTING (SYSOBJ_ID 999, PORT_CD 99); missing -> error message.
    -- Not sent: DESTYPE, PARAMFORM, PRINTJOB, MAXIMIZE, ORACLE_SHUTDOWN (Reports options).
    FUNCTION PRINT_SPSS8413_ARD (p_curr_port_cd   IN VARCHAR2,
                                 p_mfst_port_cd   IN VARCHAR2,
                                 p_mfst_nbr       IN VARCHAR2,
                                 p_mfst_dt        IN VARCHAR2,
                                 p_bl_seq         IN VARCHAR2,
                                 p_module_name    IN VARCHAR2,
                                 p_report_no      IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only)
    -- =========================================================================
    -- APEX-DA: [Source: P_LOV_PORT -> REP_LOV_SD_PORTS (:GLOBAL.PORT_CD / PORT_NAME)] -> Popup LOV P8413_P_PORT_CD.
    -- APEX-DA: [Source: KEY-PRINT = NULL] -> no member.
    -- APEX-DA: [Source: WHEN-WINDOW-ACTIVATED, PRE-FORM, LOAD_ZATCA_LOGOS, block ZATCA_LOGOS] -> f345 shell.

END SPSS8413;
/
SHOW ERRORS

-- -----------------------------------------------------------------------------
-- Synonym and grants (run as a user allowed to create public synonyms / grant on LIB_APX_USR)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PUBLIC SYNONYM SPSS8413 FOR LIB_APX_USR.SPSS8413;

GRANT EXECUTE ON LIB_APX_USR.SPSS8413 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8413 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8413 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS8413 TO CUSTOMS;
