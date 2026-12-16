-- =============================================================================
-- Package     : SPSS8952             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS8952.fmb (Oracle Forms 12c) - report parameter form of SPSS8952.rdf
--               (تقرير بنتائج فحص الأشعة لجميع حاويات بيان استيراد: last X-ray inspection of every container of one
--               declaration, or of the declarations of a Hijri inspection period; import (DO branch) or export
--               (BL branch); per declaration the cleared / not cleared container counts)
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS) built from f345
--               page 8952 (SPSS8952) - report page: no search page, no DML
-- Author      : Claude Code
-- Created     : 2026-12-16
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS (items in navigation order)
--               -> BLOCK TOOLBAR (PRINT) -> PROGRAM UNITS (PRINT_SPSS8952_ARD).
-- Report      : SPSS8952.rdf is the ARD package SPSS8952_ARD (plsql/SPSS8952, standard 13-c,
--               scripts/gen_ard_spss_reports.py). REP.Run_Product becomes PRINT_SPSS8952_ARD, which returns the ardpdf
--               link; the page opens it in a new tab (standard 13-b). Report page buttons: PRINT, CLEAR, BACK only.
-- Decisions   : CHECK_VAL (KEY-F5, SCREEN) and PRINT_CHECK_VAL (KEY-PRINT / KEY-F4, PRINTER) are identical except
--               DESTYPE: one member PRINT_CHECK_VAL. V_COUNT := 1 in Forms (no count): the report always opens.
--               (spec D2) several declarations with the typed number: Forms opened the list; here a message asks to
--               pick the declaration from the Popup LOV. (spec D3) END_DT < START_DT: Forms stopped silently; here
--               DispArbMsg(1,50).
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P8952_<ITEM> -> P_<ITEM>; application items keep their name
--               (P_CURR_PORT_CD). Inside SQL a parameter is qualified with its member name.
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no COMMIT / ROLLBACK; no V('...').
-- Owner       : LIB_APX_USR; public synonym SPSS8952 + EXECUTE grants at the end of this file.
--               LIB_APX_USR needs direct grants: SELECT on SD_PORTS, DECLARATIONS; EXECUTE on FORMS_APX.
-- Status      : NOT COMPILED.
-- History     : 2026-12-16 Claude Code 001 Initial migration (report = new ARD package SPSS8952_ARD 001,
--                          ARD_URL / ARD_DSNAME from SC_PORT_SETTING 999 / 99, as SPSS8951)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8952 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8952';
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
    --   :GLOBAL.ADD_PAR := 0 (CHECK_LIST_VAL flag -> not needed: the Popup LOV searches the typed number).
    --   window / title -> f345 shell.
    -- APEX  : Process "WHEN-NEW-FORM-INSTANCE" (Before Header).
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_REPORT_NO        OUT VARCHAR2,
                                      P_PORT_CD          OUT VARCHAR2,
                                      P_CURR_PORT_NAME   OUT VARCHAR2,
                                      P_MODULE_ID        IN  VARCHAR2,
                                      P_CURR_PORT_CD     IN  VARCHAR2);

    -- Source: WHEN-NEW-FORM-INSTANCE: P_CURR_PORT_CD != 99 -> P_PORT_CD / P_PORT_NAME / P_LOV_PORT invisible
    -- APEX  : page-load DA "PORT HIDE" (server condition) of P8952_P_PORT_CD / P8952_P_PORT_NAME.
    FUNCTION PORT_IS_VISIBLE (P_CURR_PORT_CD IN VARCHAR2)
       RETURN BOOLEAN;

    -- =========================================================================
    -- BLOCK CALLING_PARAMETERS  (control block: report parameters)
    -- =========================================================================
    -- Source: P_PORT_CD.KEY-LISTVAL / P_LOV_PORT -> REP_LOV_SD_PORTS; WHEN-VALIDATE-ITEM SELECT PORT_NAME
    --         -> Popup LOV LOV_SD_PORTS, name = Additional Output (rule 3j); no member.
    -- Source: DCLTN_NBR.KEY-LISTVAL / LOV_DECLT_NBR -> PU CHECK_LIST_VAL (LOV form LOV_DCLTN) -> Popup LOV
    --         SPSS8952_DECLARATIONS (LOV_APX.LOV_DIRECTION_DECLARATIONS), DCLTN_ISN / DCLTN_DT = Additional Outputs.
    -- Source: DCLTN_NBR.WHEN-VALIDATE-ITEM
    --   SELECT COUNT(DCLTN_ISN) FROM DECLARATIONS WHERE DCLTN_NBR = :DCLTN_NBR AND ((:DCLTN_TYPE = 1 AND
    --   DCLTN_TYPE_CD IN (1,2)) OR (:DCLTN_TYPE = 2 AND DCLTN_TYPE_CD NOT IN (1,2)));
    --   > 1 -> :GLOBAL.ADD_PAR := 1; CHECK_LIST_VAL (spec D2); = 1 -> :P_DCLTN_ISN, :DCLTN_DT; 0 -> DispArbMsg(1,120).
    --   P_DCLTN_ISN / DCLTN_DT are the Additional Outputs of the Popup LOV (rule 3j): only the check is kept -
    --   the ISN must be a declaration of the number and direction; none -> DispArbMsg(1,120), several -> pick one.
    -- APEX  : DA "DCLTN_NBR WHEN-VALIDATE-ITEM": FORMS_APX.CHECK_ERROR(DCLTN_NBR_VALIDATION(...)). NULL = valid.
    FUNCTION DCLTN_NBR_VALIDATION (P_DCLTN_NBR    IN VARCHAR2,
                                   P_DCLTN_TYPE   IN VARCHAR2,
                                   P_DCLTN_ISN    IN VARCHAR2)
       RETURN VARCHAR2;
    -- Source: START_DT / END_DT (Datetime10 Hijri; WHEN-VALIDATE-ITEM HIJDATE.VALID_HIJ_DATE) -> Hijri Text Fields.

    -- =========================================================================
    -- BLOCK TOOLBAR  (PRINT -> page 0 button REPORT_PRINT)
    -- =========================================================================
    -- Source: PU CHECK_VAL (KEY-F5; PU PRINT_CHECK_VAL of KEY-PRINT / KEY-F4 identical but DESTYPE PRINTER):
    --   START_DT / END_DT both given and END_DT < START_DT -> RAISE FORM_TRIGGER_FAILURE (spec D3);
    --   port: head office -> :P_PORT_CD, else P_CURR_PORT_CD; V_MFST_PORT_CD = port, 34 -> 30;
    --   V_COUNT := 1 -> REP.Run_Product(SPSS8952) with P_CURR_PORT_CD (:P_PORT_CD), START_DT, END_DT, P_DCLTN_ISN,
    --   P_DCLTN_TYPE, P_REPORT_NO, P_MODULE_NAME, P_MFST_PORT_CD.
    --   The declaration number is checked again (P_DCLTN_ISN must belong to it - spec D2).
    -- APEX  : DA "REPORT_PRINT" (custom event of page 0): FOS, Items to Return P8952_REPORT_URL.
    PROCEDURE PRINT_CHECK_VAL (P_PORT_CD        IN  VARCHAR2,
                               P_START_DT       IN  VARCHAR2,
                               P_END_DT         IN  VARCHAR2,
                               P_DCLTN_NBR      IN  VARCHAR2,
                               P_DCLTN_ISN      IN  VARCHAR2,
                               P_DCLTN_TYPE     IN  VARCHAR2,
                               P_REPORT_NO      IN  VARCHAR2,
                               P_HERO_TITLE     IN  VARCHAR2,
                               P_CURR_PORT_CD   IN  VARCHAR2,
                               P_REPORT_URL     OUT VARCHAR2);

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================
    -- Source: REP.Run_Product(REPORTS, :PARAMETER.P_REPORT_PATH || :PARAMETER.P_REPORT_FILE, ...)
    -- Returns the ardpdf link of SPSS8952_ARD.ARD_SPSS8952 (standard 13-c), parameters in the order of
    -- plsql/SPSS8952/SPSS8952_ARD_spec.sql: 1 P_MFST_PORT_CD, 2 P_CURR_PORT_CD, 3 START_DT (YYYY-MM-MI),
    -- 4 END_DT (YYYY-MM-MI), 5 P_DCLTN_ISN, 6 P_DCLTN_TYPE, 7 P_MODULE_NAME, 8 P_REPORT_NO.
    -- ARD_URL / ARD_DSNAME: SC_PORT_SETTING (SYSOBJ_ID 999, PORT_CD 99).
    -- Not sent: DESTYPE, PARAMFORM, PRINTJOB, MAXIMIZE, ORACLE_SHUTDOWN (Reports options).
    FUNCTION PRINT_SPSS8952_ARD (p_mfst_port_cd   IN VARCHAR2,
                                 p_curr_port_cd   IN VARCHAR2,
                                 p_start_dt       IN VARCHAR2,
                                 p_end_dt         IN VARCHAR2,
                                 p_dcltn_isn      IN VARCHAR2,
                                 p_dcltn_type     IN VARCHAR2,
                                 p_module_name    IN VARCHAR2,
                                 p_report_no      IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only)
    -- =========================================================================
    -- APEX-DA: [Source: DCLTN_NBR / DCLTN_DT.WHEN-NEW-ITEM-INSTANCE 'يجب تحديد نوع البيان أولاً'] -> DCLTN_TYPE has a
    --          value always (initial 1, no empty entry) and is the cascading parent of the declaration Popup LOV;
    --          DA "DCLTN_TYPE WHEN-LIST-CHANGED" clears the declaration.
    -- APEX-DA: [Source: LOV_DECLT_NBR (CHECK_LIST_VAL)] -> the Popup LOV button.
    -- APEX-DA: [Source: WHEN-WINDOW-ACTIVATED, PRE-FORM, block ZATCA_LOGOS] -> f345 shell.

END SPSS8952;
/
SHOW ERRORS

-- -----------------------------------------------------------------------------
-- Synonym and grants (run as a user allowed to create public synonyms / grant on LIB_APX_USR)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PUBLIC SYNONYM SPSS8952 FOR LIB_APX_USR.SPSS8952;

GRANT EXECUTE ON LIB_APX_USR.SPSS8952 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8952 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8952 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS8952 TO CUSTOMS;
