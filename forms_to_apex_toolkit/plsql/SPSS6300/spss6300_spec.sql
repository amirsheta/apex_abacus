-- =============================================================================
-- Package     : SPSS6300             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS6300.fmb (Oracle Forms 12c, Designer module) - review of the BL statuses of a manifest: the
--               manifest VSSL_MFSTS (query only here, any manifest type), the count of its BLs per status (control
--               block MFST_BLS, PU DISP_STATUS) and the side menu (PU EXEC_FUNS): RVIW_CRNT_MFST (PU SPECIFIC_MFST:
--               recompute BL_STA_CD of every BL of the manifest), RVIW_ALL_BLS (PU ALL_MFSTS: every manifest of the
--               port, P_CLASS_CD 5 only) and OPEN_UNCLM_FRM (inward manifest -> SPSS6100).
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS, built from f345), page 6300
--               (fetch-only Form region VSSL_MFSTS + read-only Interactive Grid MFST_BLS), search page 630001
--               (LOV form LOV_VSSL_MFSTS).
-- Author      : Claude Code
-- Created     : 2026-12-08
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> f345 HELPERS -> BLOCK VSSL_MFSTS -> FUNCTIONS (PU EXEC_FUNS, SPECIFIC_MFST, SPECIFIC_BELL,
--               ALL_MFSTS, ADJUST_GLOBALS, SHOW_GLOBALS). The MFST_BLS counts are the region SQL (PU DISP_STATUS).
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P6300_<ITEM> -> P_<ITEM>; application items keep their names.
--               Inside SQL a parameter is qualified with its member name.
-- Dates       : MFST_DT is a Hijri date shown as text in FORMS_APX.HIJRI_DATE_FORMAT.
-- Messages    : STR.DISPARBMSG(18, n) = FORMS_APX.ARABIC_MESSAGE; Forms literals verbatim.
-- Rules       : identifiers <= 30 bytes; no qualified expressions; no BOOLEAN in SQL; no COMMIT / ROLLBACK (Forms
--               commits after every BL in SPECIFIC_BELL; here the page commits once - spec D4).
-- Owner       : LIB_APX_USR; public synonym SPSS6300 + EXECUTE grants at the end of this file.
-- Status      : NOT COMPILED. Needs SELECT on VSSL_MFSTS, SD_PORTS, SHIPS, COUNTRIES, SHPG_AGNTS, SEA_DLVY_ITEMS,
--               SEA_DLVY_ORDERS, DECLARATIONS, TRANSHP_ITEMS, SHPMTS_TRNFR_ITEMS, BA_STRG_REQ_ITEMS; SELECT, UPDATE on
--               VSSL_BLS; EXECUTE on FORMS_APX, APEX_UTIL, APEX_PAGE.
-- History     : 2026-12-08 Claude Code 001 Initial migration (steps 02 - 04)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS6300 AS
   -- 002 2026-12-15 Claude Code: links to other form pages send request CALLER_PARAMETERS (SCREEN ENTRY RESET
   --     keeps the caller parameters of the URL; scripts/screen_entry_reset.py)
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '002';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '002';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '002';

   FUNCTION PKG_VERSION
      RETURN VARCHAR2;

   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS6300';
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
   -- f345 HELPERS
   -- =========================================================================
   -- Source: f345 P0_PAGE_PK (ROWID of VSSL_MFSTS, URL-safe text); NULL when it is not a manifest
   PROCEDURE P0_PAGE_PK_CHECK (P_PAGE_PK IN OUT VARCHAR2);

   -- =========================================================================
   -- BLOCK VSSL_MFSTS
   -- =========================================================================
   -- Source: FORM.WHEN-NEW-FORM-INSTANCE (:PARAMETER.P_MFST_PORT_CD / P_MFST_TYPE / P_MFST_NBR / P_MFST_DT all set ->
   --         EXECUTE_QUERY). The application items are used once and cleared (spec D6).
   PROCEDURE WHEN_NEW_FORM_INSTANCE (P_MFST_PORT_CD IN OUT VARCHAR2,
                                     P_MFST_TYPE    IN OUT VARCHAR2,
                                     P_MFST_NBR     IN OUT VARCHAR2,
                                     P_MFST_DT      IN OUT VARCHAR2,
                                     P_PAGE_PK      IN OUT VARCHAR2);

   -- Source: VSSL_MFSTS.WHEN-NEW-RECORD-INSTANCE (port of the user when not NULL / 99)
   PROCEDURE WHEN_CREATE_RECORD (P_CURR_PORT_CD    IN     NUMBER,
                                 P_PORT_CD         IN OUT NUMBER,
                                 P_L_SDP_PORT_NAME    OUT VARCHAR2);

   -- Source: VSSL_MFSTS.POST-QUERY (CGFK VM_SHP_FK / VM_SHAG_FK / VM_SDP_FK)
   PROCEDURE POST_QUERY (P_PAGE_PK               IN     VARCHAR2,
                         P_L_SDP_PORT_NAME          OUT VARCHAR2,
                         P_L_SHP_VSSL_ARBC_NAME     OUT VARCHAR2,
                         P_L_SHP_NTLY_CTRY_CD       OUT NUMBER,
                         P_L_CTRY_CRTY_ARBC_NAME    OUT VARCHAR2,
                         P_L_SHAG_AGNT_ARBC_NAME    OUT VARCHAR2);

   -- Source: VSSL_MFSTS.PORT_CD.WHEN-VALIDATE-ITEM (18-200); the name is the Additional Output of the Popup LOV
   FUNCTION PORT_CD_VALIDATION (P_PORT_CD IN NUMBER)
      RETURN VARCHAR2;

   -- Source: VSSL_MFSTS.MFST_NBR.KEY-NEXT-ITEM (18-570: no manifest of the number)
   FUNCTION MFST_NBR_VALIDATION (P_PORT_CD   IN NUMBER,
                                 P_MFST_TYPE IN NUMBER,
                                 P_MFST_NBR  IN NUMBER,
                                 P_MFST_DT   IN VARCHAR2)
      RETURN VARCHAR2;

   -- Source: VSSL_MFSTS.PRE-QUERY / MFST_NBR.KEY-NEXT-ITEM (EXECUTE_QUERY): ROWID of the chosen manifest
   FUNCTION PRE_QUERY (P_PORT_CD   IN NUMBER,
                       P_MFST_TYPE IN NUMBER,
                       P_MFST_NBR  IN NUMBER,
                       P_MFST_DT   IN VARCHAR2)
      RETURN VARCHAR2;

   -- =========================================================================
   -- FUNCTIONS (side menu)
   -- =========================================================================
   -- Source: PU ADJ_FUNS (comma list of the enabled function codes)
   FUNCTION ADJ_FUNS (P_PAGE_PK  IN VARCHAR2,
                      P_CLASS_CD IN NUMBER)
      RETURN VARCHAR2;

   -- Source: TMPLT EXECUTE_FUNCTION + PU ADJ_FUNS (refuses a disabled function)
   PROCEDURE CHECK_FUNCTION (FUNCTION_CODE  IN     VARCHAR2,
                             P_PAGE_PK      IN     VARCHAR2,
                             P_CLASS_CD     IN     NUMBER,
                             P_CONFIRM_TEXT    OUT VARCHAR2);

   -- Source: TMPLT EXECUTE_FUNCTION: SUBMIT (RVIW_*) or the URL of SPSS6100 (OPEN_UNCLM_FRM, sets P_MFST_*)
   PROCEDURE CALL_FUNCTION (FUNCTION_CODE IN     VARCHAR2,
                            P_PAGE_PK     IN     VARCHAR2,
                            P_CLASS_CD    IN     NUMBER,
                            APP_ID        IN     NUMBER,
                            P_CALL_URL       OUT VARCHAR2,
                            P_CALL_TARGET    OUT VARCHAR2);

   -- Source: PU EXEC_FUNS (RVIW_CRNT_MFST / RVIW_ALL_BLS) + VSSL_MFSTS.ADJUST_CURRENT_MFST / ADJUST_ALL_MFSTS
   --         .WHEN-BUTTON-PRESSED (same code); P_MESSAGE = the texts of PU SHOW_GLOBALS
   PROCEDURE EXEC_FUNS (FUNCTION_CODE IN     VARCHAR2,
                        P_PAGE_PK     IN     VARCHAR2,
                        P_CLASS_CD    IN     NUMBER,
                        P_MESSAGE        OUT VARCHAR2);

   -- Source: PU SPECIFIC_MFST (every BL of one manifest -> SPECIFIC_BELL); public for a scheduler job (spec D5)
   PROCEDURE SPECIFIC_MFST (ARG_PORT_CD   IN NUMBER,
                            ARG_MFST_NBR  IN NUMBER,
                            ARG_MFST_DT   IN DATE,
                            ARG_MFST_TYPE IN NUMBER);

   -- Source: PU ALL_MFSTS (every manifest of the port, NULL = all ports); public for a scheduler job (spec D5)
   PROCEDURE ALL_MFSTS (ARG_PORT_CD IN NUMBER DEFAULT NULL);
END SPSS6300;
/
SHOW ERRORS

CREATE OR REPLACE PUBLIC SYNONYM SPSS6300 FOR LIB_APX_USR.SPSS6300;
GRANT EXECUTE ON LIB_APX_USR.SPSS6300 TO LIB_USR;
GRANT EXECUTE ON LIB_APX_USR.SPSS6300 TO SECURITY_DEFAULT;
GRANT EXECUTE ON LIB_APX_USR.SPSS6300 TO SECURITY_PROD;
GRANT EXECUTE ON LIB_APX_USR.SPSS6300 TO CUSTOMS;
