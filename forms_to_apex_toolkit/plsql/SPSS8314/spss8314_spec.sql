-- =============================================================================
-- Package     : SPSS8314             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS8314.fmb (Oracle Forms 12c) - report parameter form of SPSS8312.rdf
--               (import declarations of the user port in a Hijri period whose goods left the storage area: declaration,
--               out / storage request, owner, goods origin; and the declaration items of the tariff chapter / item)
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS) built from f345
--               page 8314 (SPSS8314) - report page: no search page, no DML
-- Author      : Claude Code
-- Created     : 2026-12-16
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS -> BLOCK TOOLBAR (PRINT).
-- Report      : SPSS8312.rdf is the ARD package SPSS8312_ARD (plsql/SPSS8312, standard 13-c,
--               scripts/gen_ard_spss_reports.py). REP.Run_Product becomes the private ard_link, PRINT_CHECK_VAL returns
--               the ardpdf link; the page opens it in a new tab (standard 13-b). Report page buttons: PRINT, CLEAR, BACK.
-- Decisions   : (spec D1) KEY-PRINT / KEY-F4 / KEY-F5 call PU CHECK_VAL (V_COUNT := 1: no count, no check); PU
--               PRINT_CHECK_VAL (V_COUNT never set) is not called. (spec D2) no record count, as the form: an empty
--               period gives an empty report. (spec D3) P_PORT_CD / P_CTRY_CD are not on a canvas (dead items): the
--               port of the importer list / check is the user port.
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P8314_<ITEM> -> P_<ITEM>; application items keep their name
--               (P_CURR_PORT_CD). LOV values stay text; Hijri dates arrive as text.
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no COMMIT / ROLLBACK; no V('...').
-- Owner       : LIB_APX_USR; public synonym SPSS8314 + EXECUTE grants at the end of this file.
--               LIB_APX_USR needs direct grants: SELECT on SD_PORTS, IMPORTERS, TARIFF_CHAPTERS,
--               HARMONIZED_TARIFF, SC_PORT_SETTING; EXECUTE on FORMS_APX.
-- Status      : NOT COMPILED.
-- History     : 2026-12-16 Claude Code 001 Initial migration (clone of SPSS8312 001; report = existing SPSS8312_ARD, reused)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8314 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8314';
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
    --   :REPORT_NO := :PARAMETER.P_SYS_ID || '-' || :PARAMETER.P_REP_NO;   -> FORMS_APX.REPORT_NUMBER
    --   SELECT PORT_NAME INTO :PORT_TITLE FROM SD_PORTS WHERE PORT_CD = :PARAMETER.P_CURR_PORT_CD;
    --   :GLOBAL.CHPT_CODE / CHPT_ARB / SEC_CODE / SEC_ARB := NULL (LOV form globals: not needed, Popup LOVs).
    -- APEX  : Process "WHEN-NEW-FORM-INSTANCE" (Before Header).
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_REPORT_NO        OUT VARCHAR2,
                                      P_CURR_PORT_NAME   OUT VARCHAR2,
                                      P_MODULE_ID        IN  VARCHAR2,
                                      P_CURR_PORT_CD     IN  VARCHAR2);

    -- =========================================================================
    -- BLOCK CALLING_PARAMETERS  (control block: report parameters)
    -- =========================================================================
    -- Source: P_IMPR_NBR.KEY-LISTVAL / IMPR_NBR_B -> LOV form LOV_IMPR (PORT_CD = :PARAMETER.P_CURR_PORT_CD; P_PORT_CD
    --         is not on a canvas - spec D3): Popup LOV P8314_P_IMPR_NBR on LOV_IMPR, ARBC_IMPR_NAME = Additional Output.
    -- Source: P_IMPR_NBR.WHEN-VALIDATE-ITEM
    --   SELECT ARBC_IMPR_NAME FROM IMPORTERS WHERE PORT_CD = NVL(:P_PORT_CD, :PARAMETER.P_CURR_PORT_CD)
    --   AND IMPR_NBR = :P_IMPR_NBR;  NO_DATA_FOUND -> STR.DISPARBMSG(1, 130).  Returns the error text (NULL = valid).
    -- APEX  : DA "P_IMPR_NBR WHEN-VALIDATE-ITEM" (FOS, FORMS_APX.CHECK_ERROR).
    FUNCTION IMPR_NBR_VALIDATION (P_IMPR_NBR       IN VARCHAR2,
                                  P_CURR_PORT_CD   IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: CHPT_CODE.KEY-LISTVAL / CHPT_CODE2 -> PU CALL_CHPT_LOV (LOV form LOV_TARRIF_CHAPTER): Popup LOV
    --         P8314_CHPT_CODE on LOV_TARIFF_CHAPTERS, CHPT_ARBC_DESC = Additional Output.
    -- Source: CHPT_CODE.WHEN-VALIDATE-ITEM
    --   SELECT CHPT_ARBC_DESC FROM TARIFF_CHAPTERS WHERE CHPT_CODE = :CHPT_CODE;
    --   WHEN OTHERS -> STR.DISPALERT('هذا الرقم غير صحيح', 'ERROR').  Returns the error text (NULL = valid).
    -- APEX  : DA "CHPT_CODE WHEN-VALIDATE-ITEM" (FOS, FORMS_APX.CHECK_ERROR).
    FUNCTION CHPT_CODE_VALIDATION (P_CHPT_CODE IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: HRMNZD_CODE.KEY-LISTVAL / SECT_LOV -> LOV form LOV_HARM_TARIFF (P_CHPT_CODE = :CHPT_CODE): Popup LOV
    --         P8314_HRMNZD_CODE on LOV_CHAPTER_HARMONIZED_TARIFF (cascading parent P8314_CHPT_CODE),
    --         ITEM_ARBC_DESC = Additional Output.
    -- Source: HRMNZD_CODE.WHEN-VALIDATE-ITEM
    --   SELECT ITEM_ARBC_DESC FROM HARMONIZED_TARIFF WHERE HRMNZD_CODE = :HRMNZD_CODE
    --   AND CHPT_CODE = NVL(:CHPT_CODE, CHPT_CODE);  WHEN OTHERS -> 'هذا الرقم غير صحيح'.
    -- APEX  : DA "HRMNZD_CODE WHEN-VALIDATE-ITEM" (FOS, FORMS_APX.CHECK_ERROR).
    FUNCTION HRMNZD_CODE_VALIDATION (P_HRMNZD_CODE IN VARCHAR2,
                                     P_CHPT_CODE   IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- BLOCK TOOLBAR  (PRINT -> page 0 button REPORT_PRINT)
    -- =========================================================================
    -- Source: PU CHECK_VAL (KEY-PRINT / KEY-F4 / KEY-F5) - spec D1 / D2: V_COUNT := 1 (no count);
    --   REP.Run_Product(SPSS8314) with START_DT / END_DT ('MI-MM-YYYY'), P_FINAL_TARIFF_CD (:HRMNZD_CODE),
    --   P_CHPT_CODE, P_IMPR_NBR, P_MODULE_NAME, P_CURR_PORT_CD, P_REPORT_NO.
    --   The item checks of the page run again here (the user may print without leaving the item).
    -- APEX  : DA "REPORT_PRINT" (custom event of page 0): FOS, Items to Return P8314_REPORT_URL.
    PROCEDURE PRINT_CHECK_VAL (P_START_DT         IN  VARCHAR2,
                               P_END_DT           IN  VARCHAR2,
                               P_IMPR_NBR         IN  VARCHAR2,
                               P_CHPT_CODE        IN  VARCHAR2,
                               P_HRMNZD_CODE      IN  VARCHAR2,
                               P_REPORT_NO        IN  VARCHAR2,
                               P_HERO_TITLE       IN  VARCHAR2,
                               P_CURR_PORT_CD     IN  VARCHAR2,
                               P_REPORT_URL       OUT VARCHAR2);

    -- =========================================================================
    -- UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only)
    -- =========================================================================
    -- APEX-DA: [Source: START_DT / END_DT KEY-LISTVAL / KEY-F4 (intrface.Disp_Calendar / Disp_date_con)] -> Hijri date
    --          items (FORMS_APX.HIJRI_DATE_ERROR on change).
    -- APEX-DA: [Source: P_PORT_CD / P_LOV_PORT / P_CTRY_CD / ITEM298 (no canvas)] -> not converted (spec D3).
    -- APEX-DA: [Source: PU PORTS (list item PORT does not exist)] -> not converted.
    -- APEX-DA: [Source: WHEN-WINDOW-ACTIVATED, PRE-FORM, LOAD_ZATCA_LOGOS, block ZATCA_LOGOS] -> f345 shell.

END SPSS8314;
/
SHOW ERRORS

-- -----------------------------------------------------------------------------
-- Synonym and grants (run as a user allowed to create public synonyms / grant on LIB_APX_USR)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PUBLIC SYNONYM SPSS8314 FOR LIB_APX_USR.SPSS8314;

GRANT EXECUTE ON LIB_APX_USR.SPSS8314 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8314 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8314 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS8314 TO CUSTOMS;
