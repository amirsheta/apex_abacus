-- =============================================================================
-- Package     : SPSS8110             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS8110.fmb (Oracle Forms 12c) - report parameter form of SPSS8110.rdf
--               (BLs and items of a sea manifest: manifest -> BL -> items, optional one BL)
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS) built from f345
--               page 8110 (SPSS8110) - report page: no search page, no DML
-- Author      : Claude Code
-- Created     : 2026-12-09
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS (items in navigation order)
--               -> BLOCK TOOLBAR (PRINT) -> PROGRAM UNITS (PRINT_SPSS8110_ARD).
-- Report      : SPSS8110.rdf is the ARD package SPSS8110_ARD (plsql/SPSS8110, standard 13-c,
--               scripts/gen_ard_spss_reports.py). REP.Run_Product becomes PRINT_SPSS8110_ARD, which returns the ardpdf
--               link; the page opens it in a new tab (standard 13-b). Report page buttons: PRINT, CLEAR, BACK only.
-- Decisions   : (spec D1) CHECK_VALUE (KEY-F5, DESTYPE SCREEN) and PRINT_CHECK_VAL (KEY-PRINT / KEY-F4, DESTYPE
--               PRINTER) have the same checks and parameters: one member PRINT_CHECK_VAL, one PDF.
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P8110_<ITEM> -> P_<ITEM>; application items keep their name
--               (P_CURR_PORT_CD). Inside SQL a parameter is qualified with its member name. Hijri dates arrive as
--               text in FORMS_APX.HIJRI_DATE_FORMAT (the Additional Output of the manifest Popup LOV).
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no COMMIT / ROLLBACK; no V('...').
-- Owner       : LIB_APX_USR; public synonym SPSS8110 + EXECUTE grants at the end of this file.
--               LIB_APX_USR needs direct grants: SELECT on SD_PORTS, VSSL_MFSTS, VSSL_BLS, SHIPS, COUNTRIES,
--               SC_PORT_SETTING; EXECUTE on FORMS_APX.
-- Status      : NOT COMPILED.
-- History     : 2026-12-09 Claude Code 001 Initial migration (report as ARD package SPSS8110_ARD, ARD_URL /
--                          ARD_DSNAME from SC_PORT_SETTING 999 / 99, as the IMPR / SPSS8809 report screens)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8110 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8110';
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
    -- Source: WHEN-NEW-FORM-INSTANCE (business part) + CALLING_PARAMETERS.WHEN-CREATE-RECORD (same lines)
    --   :REPORT_NO := :PARAMETER.P_SYS_ID || '-' || :PARAMETER.P_REP_NO;   -> FORMS_APX.REPORT_NUMBER
    --   IF :PARAMETER.P_CURR_PORT_CD != 99 THEN :P_PORT_CD := P_CURR_PORT_CD; SELECT PORT_NAME INTO
    --      :P_CURR_PORT_NAME ...; SET_ITEM_PROPERTY(P_PORT_CD / P_PORT_NAME / P_LOV_PORT, VISIBLE, FALSE);
    --   ELSE :P_CURR_PORT_NAME := NULL; END IF;
    --   (populat_list -> Select List on LOV_MFST_TYPES; window / title / logo lines -> f345 shell)
    -- APEX  : Process "WHEN-NEW-FORM-INSTANCE" (Before Header).
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_REPORT_NO        OUT VARCHAR2,
                                      P_PORT_CD          OUT VARCHAR2,
                                      P_CURR_PORT_NAME   OUT VARCHAR2,
                                      P_MODULE_ID        IN  VARCHAR2,
                                      P_CURR_PORT_CD     IN  VARCHAR2);

    -- Source: WHEN-NEW-FORM-INSTANCE, branch P_CURR_PORT_CD != 99 (VISIBLE FALSE). TRUE = head office.
    -- APEX  : server-side condition of P8110_P_PORT_CD / P8110_P_PORT_NAME.
    FUNCTION P_PORT_CD_IS_VISIBLE (P_CURR_PORT_CD IN VARCHAR2)
       RETURN BOOLEAN;

    -- =========================================================================
    -- BLOCK CALLING_PARAMETERS  (control block: report parameters)
    -- =========================================================================
    -- Source: CALLING_PARAMETERS.P_PORT_CD.POST-CHANGE (port name; NO_DATA_FOUND -> NULL) +
    --         P_LOV_PORT -> REP_LOV_SD_PORTS. The name is the Additional Output of the Popup LOV (rule 3j); this
    --         returns the Forms check only: 'رمز الجمرك غير صحيح' for an unknown port, NULL = OK. SUGGESTION:
    --         POST-CHANGE had no message (the name stayed empty).
    FUNCTION P_PORT_CD_VALIDATION (P_PORT_CD IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: CALLING_PARAMETERS.WHEN-NEW-ITEM-INSTANCE (full name 39 bytes: block part shortened)
    --   SELECT VM.MFST_NBR, VM.MFST_DT, VM.VSSL_ARBC_NAME, VM.ARRVL_DT, VM.VYG_NBR, L_CTRY.CRTY_ARBC_NAME
    --   FROM VSSL_MFSTS VM, COUNTRIES L_CTRY, SHIPS SHP WHERE port / type / number / date ...
    -- Vessel, voyage, arrival date come with the manifest Popup LOV (Additional Outputs); this returns the one
    -- value the LOV has not: the nationality of the vessel (CRTY_ARBC_NAME). NO_DATA_FOUND -> NULL as Forms.
    -- APEX  : DA "MFST_NBR WHEN-NEW-ITEM-INSTANCE" (change of P8110_MFST_NBR), FOS.
    PROCEDURE PARAMETERS_NEW_ITEM_INSTANCE (P_PORT_CD          IN  VARCHAR2,
                                            P_MFST_TYPE        IN  VARCHAR2,
                                            P_MFST_NBR         IN  VARCHAR2,
                                            P_MFST_DT          IN  VARCHAR2,
                                            P_CURR_PORT_CD     IN  VARCHAR2,
                                            P_CRTY_ARBC_NAME   OUT VARCHAR2);

    -- Source: CALLING_PARAMETERS.BL_SEQ.POST-CHANGE (BL_NBR, BL_SHPMT_GNRL_DESC, OWNER_NBR = BO.OWNER_NAME)
    -- APEX  : Popup LOV P8110_BL_SEQ on SPSS8110_MANIFEST_BLS, Additional Outputs BL_NBR / BL_SHPMT_GNRL_DESC /
    --         OWNER_NAME (rule 3j, LOV form LOV_VSSL_BLS of PU CHECK_LIST_VAL1) - no member (spec D4).

    -- =========================================================================
    -- BLOCK TOOLBAR  (PRINT -> page 0 button REPORT_PRINT)
    -- =========================================================================
    -- Source: PU PRINT_CHECK_VAL (KEY-PRINT / KEY-F4) = PU CHECK_VALUE (KEY-F5) - spec D1:
    --   port (head office only) / MFST_TYPE / MFST_NBR / MFST_DT required (MESSAGE + FORM_TRIGGER_FAILURE);
    --   SELECT COUNT(1) FROM DUAL WHERE EXISTS (VSSL_BLS of the manifest, (:BL_SEQ IS NULL OR BL_SEQ = :BL_SEQ));
    --   0 -> 'لا يوجد سجلات تحقق المطلوب'; else REP.Run_Product(SPSS8110) with P_REPORT_NO, P_MODULE_NAME,
    --   P_CURR_PORT_CD (= :P_PORT_CD), P_MFST_TYPE, P_MFST_NBR, P_MFST_DT, P_BL_SEQ.
    -- APEX  : DA "REPORT_PRINT" (custom event of page 0): FOS, Items to Return P8110_REPORT_URL.
    PROCEDURE PRINT_CHECK_VAL (P_PORT_CD        IN  VARCHAR2,
                               P_MFST_TYPE      IN  VARCHAR2,
                               P_MFST_NBR       IN  VARCHAR2,
                               P_MFST_DT        IN  VARCHAR2,
                               P_BL_SEQ         IN  VARCHAR2,
                               P_REPORT_NO      IN  VARCHAR2,
                               P_HERO_TITLE     IN  VARCHAR2,
                               P_CURR_PORT_CD   IN  VARCHAR2,
                               P_REPORT_URL     OUT VARCHAR2);

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================
    -- Source: REP.Run_Product(REPORTS, :PARAMETER.P_REPORT_PATH || :PARAMETER.P_REPORT_FILE, ...)
    -- Returns the ardpdf link of SPSS8110_ARD.ARD_SPSS8110 (standard 13-c), parameters in the order of
    -- SPSS8110_ARD_spec.sql: 1 P_CURR_PORT_CD, 2 P_MFST_TYPE, 3 P_MFST_NBR, 4 P_MFST_DT 'YYYY-MM-MI', 5 P_BL_SEQ,
    -- 6 P_MODULE_NAME, 7 P_REPORT_NO. ARD_URL / ARD_DSNAME: SC_PORT_SETTING (SYSOBJ_ID 999, PORT_CD 99); missing ->
    -- error message. Not sent: DESTYPE, PARAMFORM, PRINTJOB, MAXIMIZE, ORACLE_SHUTDOWN (Reports Runtime options).
    FUNCTION PRINT_SPSS8110_ARD (p_curr_port_cd  IN VARCHAR2,
                                 p_mfst_type     IN VARCHAR2,
                                 p_mfst_nbr      IN VARCHAR2,
                                 p_mfst_dt       IN VARCHAR2,
                                 p_bl_seq        IN VARCHAR2,
                                 p_module_name   IN VARCHAR2,
                                 p_report_no     IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only)
    -- =========================================================================
    -- APEX-DA: [Source: PU POPULAT_LIST (CG_REF_CODES MFST_TYPES)] -> Select List P8110_MFST_TYPE on LOV_MFST_TYPES.
    -- APEX-DA: [Source: LOV_MFST_NBR -> PU CHECK_LIST_VAL -> LOV form LOV_VSSL_MFSTS (:GLOBAL.MFST_NBR / MFST_DT)]
    --          -> Popup LOV P8110_MFST_NBR on SPSS8110_MANIFESTS (cascading parents port + type; the messages
    --          'يجب اختيار الجمرك' / 'يجب اختيار نوع المنفست من القائمة' -> the list is empty without them).
    -- APEX-DA: [Source: LOV_BL_NBR -> PU CHECK_LIST_VAL1 -> LOV form LOV_VSSL_BLS (:GLOBAL.BL_SEQ)] -> Popup LOV
    --          P8110_BL_SEQ on SPSS8110_MANIFEST_BLS (parents port, type, number, date).
    -- APEX-DA: [Source: P_LOV_PORT -> REP_LOV_SD_PORTS (:GLOBAL.PORT_CD / PORT_NAME)] -> Popup LOV P8110_P_PORT_CD.
    -- APEX-DA: [Source: KEY-F8 EXIT_FORM, KEY-NEXT-ITEM, WHEN-WINDOW-ACTIVATED, PRE-FORM, LOAD_ZATCA_LOGOS, block
    --          ZATCA_LOGOS] -> f345 shell (page 0 BACK, hero, header).

END SPSS8110;
/
SHOW ERRORS

-- -----------------------------------------------------------------------------
-- Synonym and grants (run as a user allowed to create public synonyms / grant on LIB_APX_USR)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PUBLIC SYNONYM SPSS8110 FOR LIB_APX_USR.SPSS8110;

GRANT EXECUTE ON LIB_APX_USR.SPSS8110 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8110 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8110 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS8110 TO CUSTOMS;
