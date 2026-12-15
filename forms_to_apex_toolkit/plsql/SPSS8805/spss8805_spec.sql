-- =============================================================================
-- Package     : SPSS8805             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS8805.fmb (Oracle Forms 12c) - report parameter form of SPSS8805.rdf
--               (إحصائية بالمعاملات المفسوحة: per clearance day DECLARATIONS.CLRNC_DT in a Hijri period and an
--               optional inspection group: containers / without containers / cars / livestock / totals)
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS) built from f345
--               page 8805 (SPSS8805) - report page: no search page, no DML
-- Author      : Claude Code
-- Created     : 2026-12-15
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS (items in navigation order)
--               -> BLOCK TOOLBAR (PRINT) -> PROGRAM UNITS (PRINT_SPSS8805_ARD).
-- Report      : SPSS8805.rdf is the ARD package SPSS8805_ARD (plsql/SPSS8805, standard 13-c,
--               scripts/gen_ard_spss_reports.py). REP.Run_Product becomes PRINT_SPSS8805_ARD, which returns the ardpdf
--               link; the page opens it in a new tab (standard 13-b). Report page buttons: PRINT, CLEAR, BACK only.
-- Decisions   : (spec D1) KEY-PRINT / KEY-F4 -> PU PRINT_CHECK_VAL (PRINTER) and KEY-F5 -> PU CHECK_VAL (SCREEN) have
--               the same code: one page PRINT, member named PRINT_CHECK_VAL as the report pages.
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P8805_<ITEM> -> P_<ITEM>; application items keep their name
--               (P_CURR_PORT_CD). Inside SQL a parameter is qualified with its member name.
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no COMMIT / ROLLBACK; no V('...').
-- Owner       : LIB_APX_USR; public synonym SPSS8805 + EXECUTE grants at the end of this file.
--               LIB_APX_USR needs direct grants: SELECT on SD_PORTS, SC_PORT_SETTING, DCLTN_GRPS (the ARD reads DECLARATIONS, DCLTN_ITEMS, DCLTN_GRPS, SEA_DLVY_ORDERS, SEA_DLVY_ITEMS, VSSL_BL_ITEMS, VSSL_CNTNRS, CNTNR_TYPES, SEA_GOODS_TYPES); EXECUTE on FORMS_APX.
-- Status      : NOT COMPILED.
-- History     : 2026-12-15 Claude Code 001 Initial migration (report = new ARD package SPSS8805_ARD 001,
--                          ARD_URL / ARD_DSNAME from SC_PORT_SETTING 999 / 99, as SPSS8110)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8805 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8805';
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
    -- Source: WHEN-NEW-FORM-INSTANCE / CALLING_PARAMETERS.WHEN-CREATE-RECORD (business part)
    --   :REPORT_NO := :parameter.p_sys_id || '-' || :parameter.p_rep_no;   -> FORMS_APX.REPORT_NUMBER
    --   SELECT port_name INTO :PORT_title FROM SD_PORTS WHERE PORT_CD = :parameter.P_CURR_PORT_CD;
    --   PORTS (list PORT from SD_PORTS); :port := TO_CHAR(:parameter.P_CURR_PORT_CD);
    --   IF P_CURR_PORT_CD <> 99 THEN PORT invisible; window / title / LOAD_ZATCA_LOGOS -> f345 shell.
    -- APEX  : Process "WHEN-NEW-FORM-INSTANCE" (Before Header).
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_REPORT_NO        OUT VARCHAR2,
                                      P_PORT             OUT VARCHAR2,
                                      P_CURR_PORT_NAME   OUT VARCHAR2,
                                      P_MODULE_ID        IN  VARCHAR2,
                                      P_CURR_PORT_CD     IN  VARCHAR2);

    -- Source: WHEN-NEW-FORM-INSTANCE: P_CURR_PORT_CD <> 99 -> set_item_property('port', visible, false)
    -- APEX  : page-load DA "PORT HIDE" (server condition) of P8805_PORT.
    FUNCTION PORT_IS_VISIBLE (P_CURR_PORT_CD IN VARCHAR2)
       RETURN BOOLEAN;

    -- =========================================================================
    -- BLOCK CALLING_PARAMETERS  (control block: report parameters)
    -- =========================================================================
    -- Source: PORT (List Item, PU PORTS: SELECT PORT_NAME, TO_CHAR(PORT_CD) FROM SD_PORTS) -> Select List LOV_SD_PORTS.
    -- Source: START_DT / END_DT (Datetime10 Hijri; KEY-LISTVAL calendar; WHEN-VALIDATE-ITEM HIJDATE.VALID_HIJ_DATE)
    --         -> Hijri Text Fields (FORMS_APX.HIJRI_DATE_ERROR on change).
    -- Source: P_DCLTN_TYPE (List Item 0 وارد / 1 صادر) -> static Select List; not sent (CHECK_VAL sends 0, the RDF
    --         does not use it - spec D2).
    -- Source: P_GROUP_ID (List Item, PU GROUPS1: SELECT GRP_NAME, TO_CHAR(GRP_ID) FROM DCLTN_GRPS WHERE PORT_CD =
    --         :PORT) -> Select List LOV_PORT_DECLARATION_GROUPS (LOV_APX 052) cascading on P8805_PORT; empty = all.

    -- =========================================================================
    -- BLOCK TOOLBAR  (PRINT -> page 0 button REPORT_PRINT)
    -- =========================================================================
    -- Source: PU PRINT_CHECK_VAL = PU CHECK_VAL - spec D1:
    --   START_DT or END_DT empty -> 'الرجاء تحديد تاريخ البداية والنهاية أولاً';
    --   v_count := 1 (no count: the report always runs - spec D3); REP.Run_Product(SPSS8805) with
    --   P_GROUP_ID, P_MODULE_NAME, P_REPORT_NO, P_CURR_PORT_CD := :PORT, START_DT, END_DT (MI-MM-YYYY),
    --   P_DCLTN_TYPE 0.
    -- APEX  : DA "REPORT_PRINT" (custom event of page 0): FOS, Items to Return P8805_REPORT_URL.
    PROCEDURE PRINT_CHECK_VAL (P_PORT           IN  VARCHAR2,
                               P_START_DT       IN  VARCHAR2,
                               P_END_DT         IN  VARCHAR2,
                               P_GROUP_ID       IN  VARCHAR2,
                               P_REPORT_NO      IN  VARCHAR2,
                               P_HERO_TITLE     IN  VARCHAR2,
                               P_CURR_PORT_CD   IN  VARCHAR2,
                               P_REPORT_URL     OUT VARCHAR2);

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================
    -- Source: REP.Run_Product(REPORTS, :PARAMETER.P_REPORT_PATH || :PARAMETER.P_REPORT_FILE, ...)
    -- Returns the ardpdf link of SPSS8805_ARD.ARD_SPSS8805 (standard 13-c), parameters in the order of
    -- plsql/SPSS8805/SPSS8805_ARD_spec.sql: 1 P_CURR_PORT_CD, 2 START_DT (YYYY-MM-MI), 3 END_DT (YYYY-MM-MI),
    -- 4 P_MODULE_NAME, 5 P_REPORT_NO, 6 P_GROUP_ID.
    -- ARD_URL / ARD_DSNAME: SC_PORT_SETTING (SYSOBJ_ID 999, PORT_CD 99); missing -> error message.
    -- Not sent: DESTYPE, PARAMFORM, PRINTJOB, MAXIMIZE, ORACLE_SHUTDOWN (Reports options), P_DCLTN_TYPE (unused).
    FUNCTION PRINT_SPSS8805_ARD (p_curr_port_cd   IN VARCHAR2,
                                 p_start_dt       IN VARCHAR2,
                                 p_end_dt         IN VARCHAR2,
                                 p_module_name    IN VARCHAR2,
                                 p_report_no      IN VARCHAR2,
                                 p_group_id       IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only)
    -- =========================================================================
    -- APEX-DA: [Source: START_DT / END_DT KEY-LISTVAL / KEY-F4 (intrface calendar)] -> Hijri date item class.
    -- APEX-DA: [Source: WHEN-WINDOW-ACTIVATED, PRE-FORM, LOAD_ZATCA_LOGOS, block ZATCA_LOGOS] -> f345 shell.

END SPSS8805;
/
SHOW ERRORS

-- -----------------------------------------------------------------------------
-- Synonym and grants (run as a user allowed to create public synonyms / grant on LIB_APX_USR)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PUBLIC SYNONYM SPSS8805 FOR LIB_APX_USR.SPSS8805;

GRANT EXECUTE ON LIB_APX_USR.SPSS8805 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8805 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8805 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS8805 TO CUSTOMS;
