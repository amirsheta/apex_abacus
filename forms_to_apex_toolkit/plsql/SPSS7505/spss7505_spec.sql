-- =============================================================================
-- Package     : SPSS7505             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS7505.fmb (Oracle Forms 12c, Designer module) - X-ray image of a container
--               (استعراض صورة الفحص بالأشعة): the container VSSL_CNTNRS is found by manifest + container sequence
--               (CNTNR_SEQ2.KEY-NEXT-ITEM) or from the list of X-rayed containers (LOV form LOV_XRAY_CNTNRS); the page
--               shows its BL items / delivery orders (import) or export BL items, the declaration items and the X-ray
--               image records XRAY_CNTNR_INSPCTS. Query only. Modules 5855 (import, P_DCLTN_MODE 1), 6655 (export,
--               P_DCLTN_MODE 2), 10717 (transhipment, P_MOSAFANEH - no SC_PORT_SETTING row, spec D6).
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS, built from f345), page 7505:
--               search region SEARCH_BLK + query-only Form region VC (VSSL_CNTNRS, key ROWID = P0_PAGE_PK) + Tabs
--               Container CG_M_TAB_1 (import / export) + Region Display Selector DCLTN_ITEMS / XRAY_IMG_BLK.
-- Author      : Claude Code
-- Created     : 2026-12-09
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> f345 HELPERS -> FORM LEVEL -> BLOCK VC -> DETAIL BLOCKS -> FUNCTIONS.
--               No UI state: every value comes in as a parameter.
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P7505_<ITEM> -> P_<ITEM>; Forms parameter item P7505_P_<X> -> P_<X>;
--               application items keep their names. Inside SQL a parameter is qualified with its member name.
-- Rules       : identifiers <= 30 bytes; no qualified expressions; no BOOLEAN in SQL; no COMMIT / ROLLBACK.
-- Owner       : LIB_APX_USR; public synonym SPSS7505 + EXECUTE grants at the end of this file.
-- Status      : NOT COMPILED. Needs SELECT on VSSL_CNTNRS, VSSL_MFSTS, VSSL_BLS, VSSL_BL_ITEMS, SEA_DLVY_ORDERS,
--               SEA_DLVY_ITEMS, DECLARATIONS, DCLTN_STATUS, DCLTN_SUSPNS, DCLTN_ITEMS, CNTNR_TYPES, CG_REF_CODES,
--               VSSL_CNTNR_INSPCTS, XRAY_CNTNR_INSPCTS; EXECUTE on FORMS_APX.
-- History     : 2026-12-09 Claude Code 001 Initial migration (steps 02 - 04)
--               2026-12-14 Claude Code 002 ADJ_FUNS returns the function codes separated by ',' (the f345 Page
--                    Functions list splits P<page>_ADJ_FUNS by ','; ':' matched no function)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS7505 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '002';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '002';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '002';

   FUNCTION PKG_VERSION
      RETURN VARCHAR2;

   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS7505';
   V_LAST_MODIFY_DT    VARCHAR2 (10) := '14-12-2026';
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
    -- Source: f345 P0_PAGE_PK (ROWID of VSSL_CNTNRS, URL-safe '-_' decoded)
    -- APEX  : Process "P0_PAGE_PK CHECK" (Before Header)
    PROCEDURE P0_PAGE_PK_CHECK (P_PAGE_PK IN OUT VARCHAR2);

    -- =========================================================================
    -- FORM LEVEL
    -- =========================================================================
    -- Source: FORM.WHEN-NEW-FORM-INSTANCE (P_DCLTN_ISN of the caller: X-ray images of its containers -> the list
    --         CALL_LOV_XRAY_CNTNR; here the Popup LOV SEARCH_XRAY_CNTNR, filtered by the declaration - spec D3)
    -- APEX  : Process "WHEN-NEW-FORM-INSTANCE" (Before Header, P7505_P_DCLTN_ISN or P7505_P_STATS_ISN given)
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_DCLTN_ISN     IN     NUMBER,
                                      P_STATS_ISN     IN     NUMBER,
                                      P_DCLTN_MODE    IN     NUMBER,
                                      P_CURR_PORT_CD  IN     NUMBER,
                                      P_MESSAGE          OUT VARCHAR2);

    -- Source: FORM.WHEN-NEW-FORM-INSTANCE (caller parameters P_MFST_PORT_CD / P_MFST_TYPE / P_MFST_NBR / P_MFST_DT /
    --         P_CNTNR_SEQ -> VC.PRE-QUERY + EXECUTE_QUERY)
    -- APEX  : Process "PARAMETERS ENTRY" (Before Header, only with caller parameters)
    PROCEDURE PARAMETERS_ENTRY (P_MFST_PORT_CD IN     NUMBER,
                                P_MFST_TYPE    IN     NUMBER,
                                P_MFST_NBR     IN     NUMBER,
                                P_MFST_DT      IN     VARCHAR2,
                                P_CNTNR_SEQ    IN     NUMBER,
                                P_MOSAFANEH    IN     NUMBER,
                                P_PAGE_PK         OUT VARCHAR2,
                                P_MESSAGE         OUT VARCHAR2);

    -- =========================================================================
    -- BLOCK VC
    -- =========================================================================
    -- Source: VC.CNTNR_SEQ2.KEY-NEXT-ITEM (manifest + container sequence), VC.SHOW_CNTNR_LOV / SHOW_VSL_MNFST,
    --         VC.CNTNR_MRK.KEY-NEXT-ITEM / SHOW_XRAY_CNTNR (PU CALL_LOV_XRAY_CNTNR) + VC.PRE-QUERY + block WHERE
    -- APEX  : Process "CNTNR_SEQ2 KEY-NEXT-ITEM" (After Submit, request EXECUTE_QUERY)
    PROCEDURE CNTNR_SEQ2_KEY_NEXT_ITEM (P_SEARCH_XRAY_CNTNR IN     VARCHAR2,
                                        P_SEARCH_MANIFEST   IN     VARCHAR2,
                                        P_SEARCH_CNTNR_SEQ  IN     NUMBER,
                                        P_MOSAFANEH         IN     NUMBER,
                                        P_PAGE_PK              OUT VARCHAR2,
                                        P_MESSAGE              OUT VARCHAR2);

    -- Source: VC.CNTNR_SEQ2.KEY-NEXT-ITEM (nothing to search: Forms does not query)
    -- APEX  : Validation "CNTNR_SEQ2 VALIDATION" (request EXECUTE_QUERY)
    FUNCTION CNTNR_SEQ2_VALIDATION (P_SEARCH_XRAY_CNTNR IN VARCHAR2,
                                    P_SEARCH_MANIFEST   IN VARCHAR2,
                                    P_SEARCH_CNTNR_SEQ  IN NUMBER)
       RETURN VARCHAR2;

    -- Source: VC.POST-QUERY (CGFK$QRY_VC_VC_CT_FK + PU GET_CNTNR_STATUS)
    -- APEX  : Process "VC POST-QUERY" (Before Header)
    PROCEDURE VC_POST_QUERY (P_PAGE_PK           IN     VARCHAR2,
                             P_DCLTN_ISN         IN     NUMBER,
                             P_L_CNTT_CNTNR_TYPE    OUT VARCHAR2,
                             P_CNTNR_STATUS         OUT VARCHAR2,
                             P_MESSAGE           IN OUT VARCHAR2);

    -- =========================================================================
    -- DETAIL BLOCKS
    -- =========================================================================
    -- Source: SEA_DLVY_ITEMS.POST-QUERY (PU GET_ORG_DCLTN_STATUS + GET_DCLTN_STATUS_DESC: status before a suspension)
    -- APEX  : column L_DCLTN_ST_DCLTN_STA_DESC of the grid SEA_DLVY_ITEMS
    FUNCTION DECLARATION_STATUS_DESC (P_PORT_CD       IN NUMBER,
                                      P_DCLTN_ISN     IN NUMBER,
                                      P_DCLTN_TYPE_CD IN NUMBER)
       RETURN VARCHAR2;

    -- =========================================================================
    -- FUNCTIONS (side menu, PU EXEC_FUNS / ADJ_FUNS)
    -- =========================================================================
    -- Source: PU ADJ_FUNS (SPSS7505F1, SPSS7505F2)
    -- APEX  : Process "ADJ_FUNS" (Before Header) -> P7505_ADJ_FUNS (f345 Page Functions allow-list)
    FUNCTION ADJ_FUNS (P_PAGE_PK   IN VARCHAR2,
                       P_MODULE_ID IN NUMBER)
       RETURN VARCHAR2;

    -- Source: PU EXEC_FUNS (checks before the function)
    -- APEX  : FOS of DA "<CODE> EXECUTE-FUNCTION"
    PROCEDURE CHECK_FUNCTION (FUNCTION_CODE  IN     VARCHAR2,
                              P_PAGE_PK      IN     VARCHAR2,
                              P_MODULE_ID    IN     NUMBER,
                              P_CONFIRM_TEXT    OUT VARCHAR2);

    -- Source: PU EXEC_FUNS -> CALL_SPSS7505F1 / CALL_SPSS7505F2 (parameter list of the reports, spec D8)
    -- APEX  : FOS of DA "FUNCTION CONFIRMED"
    PROCEDURE CALL_FUNCTION (FUNCTION_CODE IN     VARCHAR2,
                             P_PAGE_PK     IN     VARCHAR2,
                             P_MODULE_ID   IN     NUMBER,
                             P_CALL_URL       OUT VARCHAR2,
                             P_CALL_TARGET    OUT VARCHAR2);
END SPSS7505;
/
SHOW ERRORS

CREATE OR REPLACE PUBLIC SYNONYM SPSS7505 FOR LIB_APX_USR.SPSS7505;
GRANT EXECUTE ON LIB_APX_USR.SPSS7505 TO LIB_USR;
GRANT EXECUTE ON LIB_APX_USR.SPSS7505 TO SECURITY_DEFAULT;
GRANT EXECUTE ON LIB_APX_USR.SPSS7505 TO SECURITY_PROD;
GRANT EXECUTE ON LIB_APX_USR.SPSS7505 TO CUSTOMS;
