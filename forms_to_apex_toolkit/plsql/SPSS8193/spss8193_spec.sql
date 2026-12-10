-- =============================================================================
-- Package     : SPSS8193             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS8193.fmb (Oracle Forms 12c) - report parameter form of SPSS8193.rdf
--               (تقرير الحاويات المختاره للتفريغ: the containers of one customs declaration that have no
--               VSSL_CNTNR_INSPCTS row - import declarations through the delivery orders, export through VSSL_BLS)
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS) built from f345
--               page 8193 (SPSS8193) - report page: no search page, no DML
-- Author      : Claude Code
-- Created     : 2026-12-09
-- Version     : 002
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> FORM LEVEL -> BLOCK PA (items in navigation order) -> BLOCK TOOLBAR (PRINT)
--               -> PROGRAM UNITS (PRINT_SPSS8193_ARD).
-- Report      : SPSS8193.rdf is the ARD package SPSS8193_ARD (plsql/SPSS8193, standard 13-c,
--               scripts/gen_ard_spss_reports.py). REP.Run_Product becomes PRINT_SPSS8193_ARD, which returns the ardpdf
--               link; the page opens it in a new tab (standard 13-b). Report page buttons: PRINT, CLEAR, BACK only.
-- Decisions   : (spec D1) KEY-F4 = CHECK_VAL(1) runs the checks + count + report; KEY-PRINT / KEY-F5 call
--               PRINT_CHECK_VAL whose body is NULL (nothing happens): the page PRINT follows CHECK_VAL.
--               (spec D3) the declaration is the chosen DCLTN_ISN (Forms: CHECK_VAL looked it up by number + type +
--               date); it must still match the number, type, date and port on the page.
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P8193_<ITEM> -> P_<ITEM>; application items keep their name
--               (P_CURR_PORT_CD). Inside SQL a parameter is qualified with its member name. The declaration date
--               arrives as Hijri text in FORMS_APX.HIJRI_DATE_FORMAT (Additional Output of the declaration Popup LOV).
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no COMMIT / ROLLBACK; no V('...').
-- Owner       : LIB_APX_USR; public synonym SPSS8193 + EXECUTE grants at the end of this file.
--               LIB_APX_USR needs direct grants: SELECT on SD_PORTS, DECLARATIONS, VSSL_CNTNRS, VSSL_BL_ITEMS,
--               VSSL_BLS, VSSL_CNTNR_INSPCTS, SEA_DLVY_ITEMS, SEA_DLVY_ORDERS, SC_PORT_SETTING; EXECUTE on FORMS_APX.
-- Status      : NOT COMPILED.
-- History     : 2026-12-09 Claude Code 001 Initial migration (report = new ARD package SPSS8193_ARD 001)
--               2026-12-10 Claude Code 002 DCLTN_ISN = Additional Output of the declaration Popup LOV into
--                          P8193_P_DCLTN_ISN (user 2026-12-10): PRINT_CHECK_VAL gets P_P_DCLTN_ISN and reads the
--                          declaration by its ISN.
--                          Previous version: rollback/SPSS8193/v001/
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8193 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '002';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8193';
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
    -- Source: WHEN-NEW-FORM-INSTANCE (business part) + PA.WHEN-NEW-RECORD-INSTANCE
    --   :REPORT_NO := :parameter.p_sys_id || '-' || :parameter.p_rep_no;   -> FORMS_APX.REPORT_NUMBER
    --   IF :PARAMETER.P_CURR_PORT_CD != 99 THEN SELECT PORT_NAME INTO :P_CURR_PORT_NAME ...; :P_PORT_CD :=
    --   P_CURR_PORT_CD; P_LOV_PORT / P_PORT_NAME / P_PORT_CD visible false (-> DA PORT HIDE); :DCLTN_TYPE := 1.
    -- APEX  : Process "WHEN-NEW-FORM-INSTANCE" (Before Header).
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_REPORT_NO        OUT VARCHAR2,
                                      P_PORT_CD          OUT VARCHAR2,
                                      P_CURR_PORT_NAME   OUT VARCHAR2,
                                      P_DCLTN_TYPE       OUT VARCHAR2,
                                      P_MODULE_ID        IN  VARCHAR2,
                                      P_CURR_PORT_CD     IN  VARCHAR2);

    -- Source: WHEN-NEW-FORM-INSTANCE: IF :PARAMETER.P_CURR_PORT_CD != 99 THEN the port items are hidden
    -- APEX  : Server-side condition of the page-load DA "PORT HIDE".
    FUNCTION PORT_IS_VISIBLE (P_CURR_PORT_CD IN VARCHAR2)
       RETURN BOOLEAN;

    -- =========================================================================
    -- BLOCK PA  (control block: report parameters)
    -- =========================================================================
    -- Source: P_PORT_CD.KEY-LISTVAL / P_LOV_PORT (LOV form REP_LOV_SD_PORTS -> :GLOBAL.PORT_CD / PORT_NAME) and
    --         WHEN-VALIDATE-ITEM (PORT_NAME). APEX: Popup LOV P8193_PORT_CD on LOV_SD_PORTS, PORT_NAME = Additional
    --         Output; no member.
    -- Source: DCLTN_TYPE (list item, CG_REF_CODES domain DCLTN_TYPE). APEX: Select List on LOV_DCLTN_TYPE; no member.
    -- Source: D_DCLTN_NBR.KEY-LISTVAL / LOV_DECLT_NBR -> PU CHECK_LIST_VAL (LOV form LOV_BRKR_DCLTNS -> :GLOBAL.DCLTN_NBR
    --         / DCLTN_DT / DCLTN_ISN) and WHEN-VALIDATE-ITEM (typed number -> the latest declaration of the number).
    --         APEX: Popup LOV P8193_D_DCLTN_NBR on LOV_BROKER_DECLARATIONS (R = D = DCLTN_NBR; cascade port + type;
    --         DCLTN_ISN / DCLTN_DT = Additional Outputs to P8193_P_DCLTN_ISN / P8193_START_DT); the number repeats: no
    --         manual entry (spec D2); no member.

    -- =========================================================================
    -- BLOCK TOOLBAR  (PRINT -> page 0 button REPORT_PRINT)
    -- =========================================================================
    -- Source: PU CHECK_VAL(md) (KEY-F4) - spec D1:
    --   D_DCLTN_NBR NULL -> 'يجب ادخال رقم البيان اولا'; DCLTN_TYPE NULL -> 'يجب اختيار نوع البيان اولا'; START_DT NULL
    --   -> 'يجب اختيار تاريخ البيان اولا'; mode 1 (types 1, 2) / 2 (types 3, 4); DECLARATIONS by number / type / date
    --   (NO_DATA_FOUND -> 'لا يوجد بيان بهذه البيانات '); EXISTS (containers without VSSL_CNTNR_INSPCTS of the mode);
    --   none -> 'هذا البيان لا توجد به حاويات موجهه للتفريغ فقط'; else REP.Run_Product(SPSS8193).
    -- APEX  : DA "REPORT_PRINT" (custom event of page 0): FOS, Items to Return P8193_REPORT_URL.
    PROCEDURE PRINT_CHECK_VAL (P_PORT_CD          IN  VARCHAR2,
                               P_DCLTN_TYPE       IN  VARCHAR2,
                               P_D_DCLTN_NBR      IN  VARCHAR2,
                               P_P_DCLTN_ISN      IN  VARCHAR2,
                               P_START_DT         IN  VARCHAR2,
                               P_REPORT_NO        IN  VARCHAR2,
                               P_HERO_TITLE       IN  VARCHAR2,
                               P_CURR_PORT_CD     IN  VARCHAR2,
                               P_REPORT_URL       OUT VARCHAR2);

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================
    -- Source: REP.Run_Product(REPORTS, :PARAMETER.P_REPORT_PATH || :PARAMETER.P_REPORT_FILE, ...)
    -- Returns the ardpdf link of SPSS8193_ARD.ARD_SPSS8193 (standard 13-c), parameters in the order of
    -- plsql/SPSS8193/SPSS8193_ARD_spec.sql: 1 P_CURR_PORT_CD (:P_PORT_CD), 2 P_DCLTN_ISN, 3 P_DCLTN_MODE, 4 P_MODULE_NAME,
    -- 5 P_REPORT_NO. ARD_URL / ARD_DSNAME: SC_PORT_SETTING (SYSOBJ_ID 999, PORT_CD 99); missing -> error message.
    -- Not sent: DESTYPE, PARAMFORM, PRINTJOB, MAXIMIZE, ORACLE_SHUTDOWN (Reports options).
    FUNCTION PRINT_SPSS8193_ARD (p_curr_port_cd     IN VARCHAR2,
                                 p_dcltn_isn        IN VARCHAR2,
                                 p_dcltn_mode       IN VARCHAR2,
                                 p_module_name      IN VARCHAR2,
                                 p_report_no        IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only)
    -- =========================================================================
    -- APEX-DA: [Source: WHEN-NEW-FORM-INSTANCE set_item_property visible false] -> page-load DA PORT HIDE.
    -- APEX-DA: [Source: CHECK_VAL message(V_DCLTN_ISN || ...)] -> debug message of the form, not converted.
    -- APEX-DA: [Source: START_DT KEY-LISTVAL / KEY-F4 (intrface.Disp_Calendar / Disp_date_con), WHEN-VALIDATE-ITEM]
    --          -> the date comes from the declaration Popup LOV (read-only item, spec D2).
    -- APEX-DA: [Source: WHEN-WINDOW-ACTIVATED, PRE-FORM, LOAD_ZATCA_LOGOS, block ZATCA_LOGOS, PU LOV_USER (NULL)]
    --          -> f345 shell / not converted.

END SPSS8193;
/
SHOW ERRORS

-- -----------------------------------------------------------------------------
-- Synonym and grants (run as a user allowed to create public synonyms / grant on LIB_APX_USR)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PUBLIC SYNONYM SPSS8193 FOR LIB_APX_USR.SPSS8193;

GRANT EXECUTE ON LIB_APX_USR.SPSS8193 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8193 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8193 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS8193 TO CUSTOMS;
