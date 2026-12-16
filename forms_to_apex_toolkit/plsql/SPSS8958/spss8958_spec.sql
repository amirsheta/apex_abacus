-- =============================================================================
-- Package     : SPSS8958             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS8958.fmb (Oracle Forms 12c) - report parameter form of SPSS8958.rdf (REPORT_TYPE 1, detailed)
--               and SPSS8961.rdf (REPORT_TYPE 2, statistics): containers selected for the X-ray device and not
--               inspected yet (last action 0 / 5), per declaration, in a Hijri selection period, optional declaration
--               and broker licence, import or export
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS) built from f345
--               page 8958 (SPSS8958) - report page: no search page, no DML
-- Author      : Claude Code
-- Created     : 2026-12-16
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS (items in navigation order)
--               -> BLOCK TOOLBAR (PRINT) -> PROGRAM UNITS (PRINT_SPSS8958_ARD).
-- Report      : SPSS8958.rdf / SPSS8961.rdf are the ARD packages SPSS8958_ARD / SPSS8961_ARD (plsql/SPSS8958,
--               standard 13-c, scripts/gen_ard_spss_reports.py). REP.Run_Product becomes PRINT_SPSS8958_ARD, which
--               returns the ardpdf link; the page opens it in a new tab (standard 13-b). Buttons: PRINT, CLEAR, BACK.
-- Decisions   : CHECK_VAL (KEY-F5, SCREEN) and PRINT_CHECK_VAL (KEY-PRINT / KEY-F4, PRINTER) are identical except
--               DESTYPE: one member PRINT_CHECK_VAL. The Forms EXISTS count is kept verbatim (spec D2: it has no port
--               filter). (spec D6) several declarations with the typed number: Forms opened the list; here a message
--               asks to pick the declaration from the Popup LOV. (spec D7) END_DT < START_DT: Forms stopped silently;
--               here DispArbMsg(1,50).
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P8958_<ITEM> -> P_<ITEM>; application items keep their name
--               (P_CURR_PORT_CD). Inside SQL a parameter is qualified with its member name.
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no COMMIT / ROLLBACK; no V('...').
-- Owner       : LIB_APX_USR; public synonym SPSS8958 + EXECUTE grants at the end of this file.
--               LIB_APX_USR needs direct grants: SELECT on SD_PORTS, DECLARATIONS, BRKR_MSTR, VSSL_CNTNR_INSPCTS,
--               SEA_DLVY_ITEMS, SEA_DLVY_ORDERS, VSSL_CNTNRS, VSSL_BL_ITEMS, VSSL_BLS; EXECUTE on FORMS_APX.
-- Status      : NOT COMPILED.
-- History     : 2026-12-16 Claude Code 001 Initial migration (reports = new ARD packages SPSS8958_ARD / SPSS8961_ARD
--                          001, ARD_URL / ARD_DSNAME from SC_PORT_SETTING 999 / 99, as SPSS8952)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8958 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8958';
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
    --   LIC_TYPE (Select List, LOV_APX.REFERENCE_CODES); :GLOBAL.ADD_PAR := 0 (not needed: Popup LOV).
    --   :PARAMETER.P_LIC_TYPE / P_BRKR_NBR given -> licence preset and locked (spec D8: no caller passes them).
    -- APEX  : Process "WHEN-NEW-FORM-INSTANCE" (Before Header).
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_REPORT_NO        OUT VARCHAR2,
                                      P_PORT_CD          OUT VARCHAR2,
                                      P_CURR_PORT_NAME   OUT VARCHAR2,
                                      P_MODULE_ID        IN  VARCHAR2,
                                      P_CURR_PORT_CD     IN  VARCHAR2);

    -- Source: WHEN-NEW-FORM-INSTANCE: P_CURR_PORT_CD != 99 -> P_PORT_CD / P_PORT_NAME / P_LOV_PORT invisible
    -- APEX  : page-load DA "PORT HIDE" (server condition) of P8958_P_PORT_CD / P8958_P_PORT_NAME.
    FUNCTION PORT_IS_VISIBLE (P_CURR_PORT_CD IN VARCHAR2)
       RETURN BOOLEAN;

    -- =========================================================================
    -- BLOCK CALLING_PARAMETERS  (control block: report parameters)
    -- =========================================================================
    -- Source: P_PORT_CD.KEY-LISTVAL / P_LOV_PORT -> REP_LOV_SD_PORTS; WHEN-VALIDATE-ITEM SELECT PORT_NAME
    --         -> Popup LOV LOV_SD_PORTS, name = Additional Output (rule 3j); no member.
    -- Source: DCLTN_NBR.KEY-LISTVAL / LOV_DECLT_NBR -> PU CHECK_LIST_VAL (LOV form LOV_DCLTN) -> Popup LOV
    --         SPSS8958_DECLARATIONS (LOV_APX.LOV_DIRECTION_DECLARATIONS), DCLTN_ISN / DCLTN_DT = Additional Outputs.
    -- Source: DCLTN_NBR.WHEN-VALIDATE-ITEM (COUNT of DECLARATIONS of the number and direction: > 1 -> list, = 1 ->
    --         P_DCLTN_ISN / DCLTN_DT, 0 -> DispArbMsg(1,120)); only the check is kept (rule 3j, spec D6).
    -- APEX  : DA "DCLTN_NBR WHEN-VALIDATE-ITEM": FORMS_APX.CHECK_ERROR(DCLTN_NBR_VALIDATION(...)). NULL = valid.
    FUNCTION DCLTN_NBR_VALIDATION (P_DCLTN_NBR    IN VARCHAR2,
                                   P_DCLTN_TYPE   IN VARCHAR2,
                                   P_DCLTN_ISN    IN VARCHAR2)
       RETURN VARCHAR2;
    -- Source: START_DT / END_DT (Datetime10 Hijri; WHEN-VALIDATE-ITEM HIJDATE.VALID_HIJ_DATE) -> Hijri Text Fields.

    -- Source: P_LIC_NBR.WHEN-VALIDATE-ITEM
    --   no number -> :P_LIC_TYPE := NULL (spec D9); no type -> :P_LIC_NBR := NULL (the page locks it);
    --   SELECT BRKR_NAME FROM BRKR_MSTR WHERE PORT_CD = DECODE(:P_LIC_TYPE, 1, NVL(:P_PORT_CD, P_CURR_PORT_CD), 2, 99)
    --   AND LIC_TYPE AND LIC_NBR; NO_DATA_FOUND -> DispArbMsg(25,20). BRKR_NAME = Additional Output (rule 3j).
    -- APEX  : DA "P_LIC_NBR WHEN-VALIDATE-ITEM": FORMS_APX.CHECK_ERROR(LIC_NBR_VALIDATION(...)). NULL = valid.
    FUNCTION LIC_NBR_VALIDATION (P_PORT_CD        IN VARCHAR2,
                                 P_LIC_TYPE       IN VARCHAR2,
                                 P_LIC_NBR        IN VARCHAR2,
                                 P_CURR_PORT_CD   IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- BLOCK TOOLBAR  (PRINT -> page 0 button REPORT_PRINT)
    -- =========================================================================
    -- Source: PU CHECK_VAL (KEY-F5; PU PRINT_CHECK_VAL of KEY-PRINT / KEY-F4 identical but DESTYPE PRINTER):
    --   START_DT / END_DT both given and END_DT < START_DT -> RAISE FORM_TRIGGER_FAILURE (spec D7);
    --   SELECT COUNT(1) FROM DUAL WHERE EXISTS (import branch through the DO UNION export branch through the BL)
    --   -> 0: MESSAGE('لا يوجد سجلات تحقق المطلوب'); else REPORT_TYPE 1 -> SPSS8958, 2 -> SPSS8961 with
    --   P_MODULE_NAME (title of the report type), P_CURR_PORT_CD (:P_PORT_CD), START_DT, END_DT, P_DCLTN_ISN,
    --   P_LIC_TYPE, P_DCLTN_TYPE, P_LIC_NBR, P_REPORT_NO.
    -- APEX  : DA "REPORT_PRINT" (custom event of page 0): FOS, Items to Return P8958_REPORT_URL.
    PROCEDURE PRINT_CHECK_VAL (P_PORT_CD        IN  VARCHAR2,
                               P_START_DT       IN  VARCHAR2,
                               P_END_DT         IN  VARCHAR2,
                               P_DCLTN_NBR      IN  VARCHAR2,
                               P_DCLTN_ISN      IN  VARCHAR2,
                               P_DCLTN_TYPE     IN  VARCHAR2,
                               P_LIC_TYPE       IN  VARCHAR2,
                               P_LIC_NBR        IN  VARCHAR2,
                               P_REPORT_TYPE    IN  VARCHAR2,
                               P_REPORT_NO      IN  VARCHAR2,
                               P_CURR_PORT_CD   IN  VARCHAR2,
                               P_REPORT_URL     OUT VARCHAR2);

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================
    -- Source: REP.Run_Product(REPORTS, :PARAMETER.P_REPORT_PATH || :PARAMETER.P_REPORT_FILE, ...)
    -- Returns the ardpdf link of SPSS8958_ARD.ARD_SPSS8958 (REPORT_TYPE 1: 1 P_CURR_PORT_CD, 2 START_DT, 3 END_DT,
    -- 4 P_DCLTN_ISN, 5 P_LIC_TYPE, 6 P_LIC_NBR, 7 P_DCLTN_TYPE, 8 P_MODULE_NAME, 9 P_REPORT_NO) or of
    -- SPSS8961_ARD.ARD_SPSS8961 (REPORT_TYPE 2: the same without P_DCLTN_TYPE - not a parameter of SPSS8961.rdf).
    -- Dates YYYY-MM-MI. ARD_URL / ARD_DSNAME: SC_PORT_SETTING (SYSOBJ_ID 999, PORT_CD 99).
    -- Not sent: DESTYPE, PARAMFORM, PRINTJOB, MAXIMIZE, ORACLE_SHUTDOWN (Reports options).
    FUNCTION PRINT_SPSS8958_ARD (p_report_type    IN VARCHAR2,
                                 p_curr_port_cd   IN VARCHAR2,
                                 p_start_dt       IN VARCHAR2,
                                 p_end_dt         IN VARCHAR2,
                                 p_dcltn_isn      IN VARCHAR2,
                                 p_lic_type       IN VARCHAR2,
                                 p_lic_nbr        IN VARCHAR2,
                                 p_dcltn_type     IN VARCHAR2,
                                 p_module_name    IN VARCHAR2,
                                 p_report_no      IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only)
    -- =========================================================================
    -- APEX-DA: [Source: DCLTN_NBR.WHEN-NEW-ITEM-INSTANCE / LOV_DECLT_NBR 'يجب تحديد نوع البيان أولاً'] -> DCLTN_TYPE
    --          has a value always (initial 1, no empty entry) and is the cascading parent of the declaration Popup LOV;
    --          DA "DCLTN_TYPE WHEN-LIST-CHANGED" clears the declaration.
    -- APEX-DA: [Source: P_LIC_TYPE.WHEN-LIST-CHANGED / WHEN-VALIDATE-ITEM] -> DA locks / unlocks P_LIC_NBR and
    --          clears P_LIC_NBR / BRKR_NAME (lock_items.py, never Disable).
    -- APEX-DA: [Source: BRKR_B (GO_ITEM P_LIC_NBR; LIST_VALUES)] -> the Popup LOV button.
    -- APEX-DA: [Source: WHEN-WINDOW-ACTIVATED, PRE-FORM, block ZATCA_LOGOS] -> f345 shell.

END SPSS8958;
/
SHOW ERRORS

-- -----------------------------------------------------------------------------
-- Synonym and grants (run as a user allowed to create public synonyms / grant on LIB_APX_USR)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PUBLIC SYNONYM SPSS8958 FOR LIB_APX_USR.SPSS8958;

GRANT EXECUTE ON LIB_APX_USR.SPSS8958 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8958 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8958 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS8958 TO CUSTOMS;
