-- =============================================================================
-- Package     : SPSS8130             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS8130.fmb (Oracle Forms 12c) - report parameter form of SPSS8130.rdf
--               (تقرير المركبات بمنافست محدد: vehicles - MARK_REQ = 1 items - of one manifest)
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS) built from f345
--               page 8130 (SPSS8130) - report page: no search page, no DML
-- Author      : Claude Code
-- Created     : 2026-12-09
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS (items in navigation order)
--               -> BLOCK TOOLBAR (PRINT) -> PROGRAM UNITS (PRINT_SPSS8130_ARD).
-- Report      : SPSS8130.rdf is the ARD package SPSS8130_ARD (plsql/SPSS8130, standard 13-c,
--               scripts/gen_ard_spss_reports.py). REP.Run_Product becomes PRINT_SPSS8130_ARD, which returns the ardpdf
--               link; the page opens it in a new tab (standard 13-b). Report page buttons: PRINT, CLEAR, BACK only.
-- Decisions   : (spec D1) KEY-F4 / KEY-F5 call PU CHECK_VAL (count, then the report); KEY-PRINT ran the report
--               without the count and PU PRINT_CHECK_VAL is never called: the page PRINT follows CHECK_VAL
--               (IMPR3100 decision), member named PRINT_CHECK_VAL as the report pages.
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P8130_<ITEM> -> P_<ITEM>; application items keep their name
--               (P_CURR_PORT_CD). Inside SQL a parameter is qualified with its member name. Hijri dates arrive as
--               text in FORMS_APX.HIJRI_DATE_FORMAT (the Additional Output of the manifest Popup LOV).
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no COMMIT / ROLLBACK; no V('...').
-- Owner       : LIB_APX_USR; public synonym SPSS8130 + EXECUTE grants at the end of this file.
--               LIB_APX_USR needs direct grants: SELECT on SD_PORTS, VSSL_MFSTS, VSSL_BLS, VSSL_BL_ITEMS,
--               SEA_GOODS_TYPES, BL_OWNERS, SHIPS, COUNTRIES, SHPG_AGNTS, FORIEGN_PORTS, SC_PORT_SETTING; EXECUTE on FORMS_APX.
-- Status      : NOT COMPILED.
-- History     : 2026-12-09 Claude Code 001 Initial migration (report = new ARD package SPSS8130_ARD 001,
--                          ARD_URL / ARD_DSNAME from SC_PORT_SETTING 999 / 99, as SPSS8110)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8130 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8130';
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
    -- Source: WHEN-NEW-FORM-INSTANCE (business part) + CALLING_PARAMETERS.WHEN-CREATE-RECORD
    --   :REPORT_NO := :parameter.p_sys_id || '-' || :parameter.p_rep_no;   -> FORMS_APX.REPORT_NUMBER
    --   SELECT port_name INTO :PORT_title FROM SD_PORTS WHERE PORT_CD = :parameter.P_CURR_PORT_CD;
    --   PORTS; :port := TO_CHAR(:parameter.P_CURR_PORT_CD);
    --   (PU PORTS / MNFST_TYPE -> LOVs LOV_SD_PORTS / LOV_MFST_TYPES; window / title / LOAD_ZATCA_LOGOS -> f345 shell)
    -- APEX  : Process "WHEN-NEW-FORM-INSTANCE" (Before Header).
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_REPORT_NO        OUT VARCHAR2,
                                      P_PORT             OUT VARCHAR2,
                                      P_CURR_PORT_NAME   OUT VARCHAR2,
                                      P_MODULE_ID        IN  VARCHAR2,
                                      P_CURR_PORT_CD     IN  VARCHAR2);

    -- Source: WHEN-NEW-FORM-INSTANCE: if :parameter.P_CURR_PORT_CD <> 99 then set_item_property('port', visible, false)
    -- APEX  : Server-side Condition of P8130_PORT.
    FUNCTION PORT_IS_VISIBLE (P_CURR_PORT_CD IN VARCHAR2)
       RETURN BOOLEAN;

    -- =========================================================================
    -- BLOCK CALLING_PARAMETERS  (control block: report parameters)
    -- =========================================================================
    -- Source: MFST_NBR.WHEN-VALIDATE-ITEM (SELECT MFST_DT ... ; NO_DATA_FOUND 'هذا المنفست غير موجود';
    --         TOO_MANY_ROWS -> LOV form LOV_VSSL_MFSTS), MFST_NBR.WHEN-NEW-ITEM-INSTANCE ('يجب اختيار نوع المنفست من
    --         القائمة ') and LOV_MFST_NBR ('يجب اختيار الجمرك ', LOV form -> :GLOBAL.MFST_NBR / MFST_DT).
    -- APEX  : Popup LOV P8130_MFST_NBR on SPSS8130_MANIFESTS (cascading parents port + type, MFST_DT = Additional
    --         Output to P8130_MFST_DT); no member (spec D3). MFST_TYPE.WHEN-LIST-CHANGED = cascade + clear DA.

    -- =========================================================================
    -- BLOCK TOOLBAR  (PRINT -> page 0 button REPORT_PRINT)
    -- =========================================================================
    -- Source: PU CHECK_VAL (KEY-F4 / KEY-F5) - spec D1:
    --   SELECT COUNT(VM.MFST_NBR) FROM the report joins (VSSL_BL_ITEMS of SEA_GOODS_TYPES MARK_REQ = 1, VSSL_BLS,
    --   VSSL_MFSTS, ...) WHERE VM.PORT_CD = :PORT AND MFST_TYPE / MFST_NBR / TO_CHAR(MFST_DT,'MI-MM-RRRR');
    --   0 -> ' لا توجد سجلا ت تحقق المطلوب '; else REP.Run_Product(SPSS8130) with P_CURR_PORT_CD (:port),
    --   P_MODULE_NAME, P_REPORT_NO, P_MFST_TYPE, P_MFST_DT (TO_CHAR(:MFST_DT,'MI-MM-RRRR')), P_MFST_NBR.
    --   The page adds the checks of LOV_MFST_NBR (port, type) before the count.
    -- APEX  : DA "REPORT_PRINT" (custom event of page 0): FOS, Items to Return P8130_REPORT_URL.
    PROCEDURE PRINT_CHECK_VAL (P_PORT           IN  VARCHAR2,
                               P_MFST_TYPE      IN  VARCHAR2,
                               P_MFST_NBR       IN  VARCHAR2,
                               P_MFST_DT        IN  VARCHAR2,
                               P_REPORT_NO      IN  VARCHAR2,
                               P_HERO_TITLE     IN  VARCHAR2,
                               P_CURR_PORT_CD   IN  VARCHAR2,
                               P_REPORT_URL     OUT VARCHAR2);

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================
    -- Source: REP.Run_Product(REPORTS, :PARAMETER.P_REPORT_PATH || :PARAMETER.P_REPORT_FILE, ...)
    -- Returns the ardpdf link of SPSS8130_ARD.ARD_SPSS8130 (standard 13-c), parameters in the order of
    -- plsql/SPSS8130/SPSS8130_ARD_spec.sql: 1 P_CURR_PORT_CD, 2 P_MFST_TYPE, 3 P_MFST_NBR, 4 P_MFST_DT 'YYYY-MM-MI',
    -- 5 P_MODULE_NAME, 6 P_REPORT_NO. ARD_URL / ARD_DSNAME: SC_PORT_SETTING (SYSOBJ_ID 999, PORT_CD 99); missing ->
    -- error message. Not sent: DESTYPE, PARAMFORM, PRINTJOB, MAXIMIZE, ORACLE_SHUTDOWN (Reports options).
    FUNCTION PRINT_SPSS8130_ARD (p_curr_port_cd  IN VARCHAR2,
                                 p_mfst_type     IN VARCHAR2,
                                 p_mfst_nbr      IN VARCHAR2,
                                 p_mfst_dt       IN VARCHAR2,
                                 p_module_name   IN VARCHAR2,
                                 p_report_no     IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only)
    -- =========================================================================
    -- APEX-DA: [Source: PU MNFST_TYPE (CG_REF_CODES MFST_TYPES)] -> Select List P8130_MFST_TYPE on LOV_MFST_TYPES.
    -- APEX-DA: [Source: PU PORTS (SD_PORTS)] -> Popup LOV P8130_PORT on LOV_SD_PORTS (spec D2).
    -- APEX-DA: [Source: WHEN-WINDOW-ACTIVATED, PRE-FORM, KEY-EXIT, LOAD_ZATCA_LOGOS, block ZATCA_LOGOS] -> f345 shell.

END SPSS8130;
/
SHOW ERRORS

-- -----------------------------------------------------------------------------
-- Synonym and grants (run as a user allowed to create public synonyms / grant on LIB_APX_USR)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PUBLIC SYNONYM SPSS8130 FOR LIB_APX_USR.SPSS8130;

GRANT EXECUTE ON LIB_APX_USR.SPSS8130 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8130 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8130 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS8130 TO CUSTOMS;
