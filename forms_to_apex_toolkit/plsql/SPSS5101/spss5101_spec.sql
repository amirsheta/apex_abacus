-- =============================================================================
-- Package     : SPSS5101             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS5101.fmb (Oracle Forms 12c, Designer module SPSS5101_PROD, Forms version 3, 27-08-2023) -
--               detach an import declaration from its sea delivery orders (فصل البيان عن أذونات التسليم) and
--               delete a delivery order of the declaration.
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS, built from f345), page 5101:
--               query-only Form region DECLARATIONS (key ROWID = P0_PAGE_PK; DCLTN_NBR / DCLTN_DT are the search) +
--               Region Display Selector with the read-only grids SEA_DLVY_ORDERS (link column = the current order,
--               P5101_ORDER_PK) and SEA_DLVY_ITEMS (items of the current order) + region of the current order with
--               the buttons DELETE_DO_NBR and DETACH (TOOLBAR.SAVE, label 'فصل').
-- Author      : Claude Code
-- Created     : 2026-12-16
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> f345 HELPERS -> BLOCK DECLARATIONS -> BLOCK SEA_DLVY_ORDERS -> COMMIT (detach).
--               No UI state: every value comes in as a parameter.
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P5101_<ITEM> -> P_<ITEM>; application items keep their names.
--               DCLTN_NBR is the return value of a Popup LOV: VARCHAR2, TRIM only (never TO_NUMBER).
-- Messages    : STR.DISPALERT texts verbatim (including the Forms spelling 'االشحنات').
-- Rules       : identifiers <= 30 bytes; no qualified expressions; no BOOLEAN in SQL; no COMMIT / ROLLBACK
--               (Forms FORMS_DDL('COMMIT') = the APEX page commit at the end of the request).
-- Owner       : LIB_APX_USR; public synonym SPSS5101 + EXECUTE grants at the end of this file.
-- Status      : NOT COMPILED. Needs SELECT on DECLARATIONS, DCLTN_GATE_TRANS, SC_PORT_SETTING; SELECT, UPDATE, DELETE
--               on SEA_DLVY_ORDERS, SEA_DLVY_ITEMS; SELECT, UPDATE on VSSL_BLS, VSSL_BL_ITEMS, DCLTN_DLVY_STRGS;
--               UPDATE on DELAY_SEA_DLVY_ITEMS; SELECT, DELETE on DEC_SEA_CRGO_DTL_LNK;
--               EXECUTE on LIB_USR.DO_SEA (DEATTACH_VSSL_BLS_DO) and FORMS_APX.
-- History     : 2026-12-16 Claude Code 001 Initial migration (steps 02 - 04)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS5101 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';

   FUNCTION PKG_VERSION
      RETURN VARCHAR2;

   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS5101';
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
    -- f345 HELPERS
    -- =========================================================================
    -- APEX  : Process "P0_PAGE_PK CHECK" (Before Header): P0_PAGE_PK = ROWID of DECLARATIONS (URL-safe value decoded), else NULL
    PROCEDURE P0_PAGE_PK_CHECK (P_PAGE_PK IN OUT VARCHAR2);

    -- Source: SEA_DLVY_ORDERS current record (master of SEA_DLVY_ITEMS, used by DELETE_DO_NBR and the commit)
    -- APEX  : Process "ORDER_PK CHECK" (Before Header): P5101_ORDER_PK = ROWID of a SEA_DLVY_ORDERS row of the
    --         declaration shown (URL-safe value decoded), else NULL
    PROCEDURE ORDER_PK_CHECK (P_PAGE_PK   IN     VARCHAR2,
                              P_ORDER_PK  IN OUT VARCHAR2);

    -- =========================================================================
    -- BLOCK DECLARATIONS
    -- =========================================================================
    -- Source: DECLARATIONS.DCLTN_DT.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE)
    -- APEX  : Validation "DCLTN_DT VALIDATION" (request EXECUTE_QUERY)
    FUNCTION DCLTN_DT_VALIDATION (P_DCLTN_DT IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: DECLARATIONS.DCLTN_NBR.WHEN-VALIDATE-ITEM (status 5, type 1, no DCLTN_GATE_TRANS)
    -- APEX  : Validation "DCLTN_NBR VALIDATION" (request EXECUTE_QUERY / DETACH) + DA FOS on DCLTN_DT change
    FUNCTION DCLTN_NBR_VALIDATION (P_DCLTN_NBR IN VARCHAR2,
                                   P_DCLTN_DT  IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: DCLTN_NBR.KEY-NEXT-ITEM (timer EXIST) + FORM.WHEN-TIMER-EXPIRED (EXECUTE_QUERY of SEA_DLVY_ORDERS
    --         WHERE DCLTN_ISN = the declaration)
    -- APEX  : Process "DECLARATIONS EXECUTE-QUERY" (After Submit, request EXECUTE_QUERY)
    PROCEDURE DCLTN_EXECUTE_QUERY (P_DCLTN_NBR IN     VARCHAR2,
                                   P_DCLTN_DT  IN     VARCHAR2,
                                   P_PAGE_PK      OUT VARCHAR2,
                                   P_ORDER_PK     OUT VARCHAR2);

    -- Source: DECLARATIONS (the non-database DCLTN_NBR / DCLTN_DT shown again after the query)
    -- APEX  : Process "DECLARATIONS POST-QUERY" (Before Header, P0_PAGE_PK set)
    PROCEDURE DECLARATIONS_POST_QUERY (P_PAGE_PK   IN     VARCHAR2,
                                       P_DCLTN_NBR    OUT VARCHAR2,
                                       P_DCLTN_DT     OUT VARCHAR2);

    -- =========================================================================
    -- BLOCK SEA_DLVY_ORDERS
    -- =========================================================================
    -- Source: SEA_DLVY_ORDERS.DELETE_DO_NBR.WHEN-BUTTON-PRESSED (confirm 'سيتم حذف إذن التسليم' = DA)
    -- APEX  : Process "DELETE_DO_NBR" (After Submit, request DELETE_DO_NBR)
    PROCEDURE DELETE_DELIVERY_ORDER (P_PAGE_PK   IN     VARCHAR2,
                                     P_ORDER_PK  IN OUT VARCHAR2,
                                     P_MESSAGE      OUT VARCHAR2);

    -- =========================================================================
    -- COMMIT (TOOLBAR.SAVE labelled 'فصل')
    -- =========================================================================
    -- Source: FORM.PRE-INSERT / PRE-UPDATE / PU UPDATE_BTN (BLs of the delivery items: DO_SEA.DEATTACH_VSSL_BLS_DO,
    --         BL / item status by PORT_TYPE, DEC_SEA_CRGO_DTL_LNK) + FORM.ON-COMMIT (SEA_DLVY_ORDERS.LAST_DCLTN_ISN :=
    --         DCLTN_ISN, DCLTN_ISN := NULL); one confirm (DA) instead of two
    -- APEX  : Process "DETACH" (After Submit, request DETACH)
    PROCEDURE DETACH_DECLARATION (P_PAGE_PK   IN     VARCHAR2,
                                  P_ORDER_PK  IN OUT VARCHAR2,
                                  P_MESSAGE      OUT VARCHAR2);
END SPSS5101;
/
SHOW ERRORS

CREATE OR REPLACE PUBLIC SYNONYM SPSS5101 FOR LIB_APX_USR.SPSS5101;
GRANT EXECUTE ON LIB_APX_USR.SPSS5101 TO LIB_USR;
GRANT EXECUTE ON LIB_APX_USR.SPSS5101 TO SECURITY_DEFAULT;
GRANT EXECUTE ON LIB_APX_USR.SPSS5101 TO SECURITY_PROD;
GRANT EXECUTE ON LIB_APX_USR.SPSS5101 TO CUSTOMS;
