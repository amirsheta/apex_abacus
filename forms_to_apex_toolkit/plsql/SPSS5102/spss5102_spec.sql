-- =============================================================================
-- Package     : SPSS5102             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS5102.fmb (Oracle Forms 12c, Forms version 3, 05-08-2026) - attach an import declaration to a
--               sea delivery order (ربط البيان بأذونات التسليم) and send the declaration to Mawani.
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS, built from f345), page 5102:
--               query-only Form region DECLARATIONS (key ROWID = P0_PAGE_PK; DCLTN_NBR / DCLTN_DT are the search) +
--               region ORDER_SEARCH (DO_NBR / DO_ISS_DT) + Region Display Selector with the read-only grids
--               SEA_DLVY_ORDERS (link column = the current order, P5102_ORDER_PK) and SEA_DLVY_ITEMS + region of the
--               current order with the button ATTACH (check box U_DO + TOOLBAR.SAVE, label 'ربط').
-- Author      : Claude Code
-- Created     : 2026-12-16
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> f345 HELPERS -> BLOCK DECLARATIONS -> BLOCK SEA_DLVY_ORDERS -> COMMIT (attach).
--               No UI state: every value comes in as a parameter.
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P5102_<ITEM> -> P_<ITEM>; application items keep their names.
--               DCLTN_NBR is the return value of a Popup LOV: VARCHAR2, TRIM only (never TO_NUMBER).
-- Rules       : identifiers <= 30 bytes; no qualified expressions; no BOOLEAN in SQL; no COMMIT / ROLLBACK
--               (only ROLLBACK TO SAVEPOINT of the Mawani call, spec D7).
-- Owner       : LIB_APX_USR; public synonym SPSS5102 + EXECUTE grants at the end of this file.
-- Status      : NOT COMPILED. Needs SELECT on DECLARATIONS, SEA_DLVY_ITEMS; SELECT, UPDATE on SEA_DLVY_ORDERS;
--               EXECUTE on GNRL (GET_CUSTOMS_SETTING), LIB_USR.MWANI (INSERT_MWANI_DCLTN_TRANS_FRM) and FORMS_APX.
-- History     : 2026-12-16 Claude Code 001 Initial migration (steps 02 - 04)
--               2026-12-19 Claude Code 002 ADJ_FUNS (Forms TMPLT.DISABLE_ALL_FUNS: no function)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS5102 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '002';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '002';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '002';

   FUNCTION PKG_VERSION
      RETURN VARCHAR2;

   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS5102';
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

    -- Source: SEA_DLVY_ORDERS current record (master of SEA_DLVY_ITEMS, attached by ATTACH)
    -- APEX  : Process "ORDER_PK CHECK" (Before Header): P5102_ORDER_PK = ROWID of a SEA_DLVY_ORDERS row that is free or
    --         attached to the declaration shown (URL-safe value decoded), else NULL
    PROCEDURE ORDER_PK_CHECK (P_PAGE_PK   IN     VARCHAR2,
                              P_ORDER_PK  IN OUT VARCHAR2);

    -- =========================================================================
    -- BLOCK DECLARATIONS
    -- =========================================================================
    -- Source: DECLARATIONS.DCLTN_DT.WHEN-VALIDATE-ITEM / SEA_DLVY_ORDERS.DO_ISS_DT.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE)
    -- APEX  : Validations "DCLTN_DT VALIDATION" / "DO_ISS_DT VALIDATION" + DA FOS
    FUNCTION DCLTN_DT_VALIDATION (P_DCLTN_DT IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: DECLARATIONS.DCLTN_NBR.WHEN-VALIDATE-ITEM (gate check on an unset V_DCLTN_ISN = never fires, spec D3) +
    --         POST-BLOCK (:GLOBAL.DCLTN_ISN of DCLTN_NBR / DCLTN_DT)
    -- APEX  : Validation "DCLTN_NBR VALIDATION" (request EXECUTE_QUERY) + DA FOS on DCLTN_DT change
    FUNCTION DCLTN_NBR_VALIDATION (P_DCLTN_NBR IN VARCHAR2,
                                   P_DCLTN_DT  IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: DCLTN_NBR.KEY-NEXT-ITEM + DECLARATIONS.POST-BLOCK (the declaration of the key)
    -- APEX  : Process "DECLARATIONS EXECUTE-QUERY" (After Submit, request EXECUTE_QUERY)
    PROCEDURE DCLTN_EXECUTE_QUERY (P_DCLTN_NBR  IN     VARCHAR2,
                                   P_DCLTN_DT   IN     VARCHAR2,
                                   P_PAGE_PK       OUT VARCHAR2,
                                   P_ORDER_PK      OUT VARCHAR2,
                                   P_DO_NBR        OUT VARCHAR2,
                                   P_DO_ISS_DT     OUT VARCHAR2);

    -- Source: DECLARATIONS (the non-database DCLTN_NBR / DCLTN_DT shown again after the query)
    -- APEX  : Process "DECLARATIONS POST-QUERY" (Before Header, P0_PAGE_PK set)
    PROCEDURE DECLARATIONS_POST_QUERY (P_PAGE_PK   IN     VARCHAR2,
                                       P_DCLTN_NBR    OUT VARCHAR2,
                                       P_DCLTN_DT     OUT VARCHAR2);

    -- =========================================================================
    -- BLOCK SEA_DLVY_ORDERS
    -- =========================================================================
    -- Source: SEA_DLVY_ORDERS.PRE-QUERY ('يجب أن يتم البحث برقم أذن تسليم محدد')
    -- APEX  : Validation "DO_NBR VALIDATION" (request ORDERS_QUERY)
    FUNCTION DO_NBR_VALIDATION (P_DO_NBR IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SEA_DLVY_ORDERS execute-query (PRE-QUERY DEFAULT_WHERE: free or this declaration, DO_NBR, from 1447)
    -- APEX  : Process "SEA_DLVY_ORDERS EXECUTE-QUERY" (After Submit, request ORDERS_QUERY); one row = current order
    PROCEDURE ORDERS_EXECUTE_QUERY (P_PAGE_PK    IN     VARCHAR2,
                                    P_DO_NBR     IN     VARCHAR2,
                                    P_DO_ISS_DT  IN     VARCHAR2,
                                    P_ORDER_PK      OUT VARCHAR2);

    -- =========================================================================
    -- COMMIT (check box U_DO + TOOLBAR.SAVE labelled 'ربط')
    -- =========================================================================
    -- Source: SEA_DLVY_ORDERS.U_DO.WHEN-CHECKBOX-CHANGED (DCLTN_ISN := :GLOBAL.DCLTN_ISN) + the update of the commit +
    --         FORM.POST-DATABASE-COMMIT (MWANI_SEND_DATA -> LIB_USR.MWANI.INSERT_MWANI_DCLTN_TRANS_FRM)
    -- APEX  : Process "ATTACH" (After Submit, request ATTACH)
    PROCEDURE ATTACH_DECLARATION (P_PAGE_PK       IN     VARCHAR2,
                                  P_ORDER_PK      IN     VARCHAR2,
                                  P_CURR_PORT_CD  IN     VARCHAR2,
                                  P_MESSAGE          OUT VARCHAR2);

    -- =========================================================================
    -- FUNCTIONS (side menu)
    -- =========================================================================
    -- Source: PU ADJ_FUNS (TMPLT.DISABLE_ALL_FUNS)   APEX: page 0 application process ADJ_FUNS (FUNCS button)
    FUNCTION ADJ_FUNS
       RETURN VARCHAR2;
END SPSS5102;
/
SHOW ERRORS

CREATE OR REPLACE PUBLIC SYNONYM SPSS5102 FOR LIB_APX_USR.SPSS5102;
GRANT EXECUTE ON LIB_APX_USR.SPSS5102 TO LIB_USR;
GRANT EXECUTE ON LIB_APX_USR.SPSS5102 TO SECURITY_DEFAULT;
GRANT EXECUTE ON LIB_APX_USR.SPSS5102 TO SECURITY_PROD;
GRANT EXECUTE ON LIB_APX_USR.SPSS5102 TO CUSTOMS;
