-- =============================================================================
-- Package     : SPSS1700             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS1700.fmb (Oracle Forms 12c, module SPSS1700, window "Oil Buyers") - oil buyers of a port
--               (table OIL_BUYERS)
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS, built from f345)
--               main page 1700 (SPSS1700), search page 170001 (SPSS1700_SEARCH)
-- Author      : Claude Code
-- Created     : 2026-11-29
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> f345 HELPERS -> BLOCK OIL_BUYERS (single record, Form region: query, record, items in
--               navigation order, DML) (docs/f345_reference_standard.md §10).
--               No UI state, no session-state reads: UI rules are DAs / APEX conditions (§9).
-- Parameters  : no I_ / IO_ / O_ prefix (the mode is in IN / IN OUT / OUT). A parameter carrying the page
--               item P1700_<ITEM> is named P_<ITEM> (P_BUYER_NBR => :P1700_BUYER_NBR, P_PAGE_PK => :P0_PAGE_PK);
--               f345 application items keep their names (P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID). Inside SQL
--               a parameter is qualified with its member name (PRE_QUERY.P_BUYER_NBR). Internal members keep p_<name>.
--               Common helpers (ARABIC_MESSAGE, CHECK_ERROR, FORM_TRIGGER_FAILURE, ROWID_FROM_URL) are in FORMS_APX (004).
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no qualified expressions (18c); no COMMIT / ROLLBACK
--               (the Forms COMMIT of TMPLT.KEY_DELETE_RECORD is the APEX page commit).
-- Owner       : LIB_APX_USR; public synonym SPSS1700 + EXECUTE grants at the end of this file.
-- Status      : NOT COMPILED. Depends on the DB package GNRL (GET_SEQUENCE_VALUE, MISSING SOURCE, call copied
--               unchanged from the Forms code), STR_DB (GETARBMSG through FORMS_APX) and ACTIVITY_DB (plsql/Shared).
-- History     : 2026-11-29 Claude Code 001 Initial migration (step 02)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS1700 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';

   FUNCTION PKG_VERSION
      RETURN VARCHAR2;

   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS1700';
   V_LAST_MODIFY_DT    VARCHAR2 (10) := '29-11-2026';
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
    -- f345 HELPERS  (the common ones are in FORMS_APX; this form keeps its own key check)
    -- =========================================================================
    -- APEX  : Process "P0_PAGE_PK CHECK" (Before Header). P0_PAGE_PK holds the ROWID of the OIL_BUYERS row (as
    --         SPSS1100); a key that is not an OIL_BUYERS row is dropped. The block has no WHERE clause, so a buyer of
    --         any port is accepted (inventory 14 #2). The search page 170001 passes the ROWID URL-safe
    --         (TRANSLATE(ROWID, '+/', '-_')); FORMS_APX.ROWID_FROM_URL restores it.
    PROCEDURE P0_PAGE_PK_CHECK (P_PAGE_PK IN OUT VARCHAR2);

    -- =========================================================================
    -- BLOCK OIL_BUYERS  (single record; insert; update; delete while no sea bill of lading uses the buyer)
    -- =========================================================================
    -- ------------------------------------------------------------------ query
    -- Source: OIL_BUYERS.PRE-QUERY (:BUYER_NBR := :GLOBAL.BUYER_NBR when :GLOBAL.EXEC_QUERY_NOW = 1, set by
    --         BUYER_NBR.WHEN-VALIDATE-ITEM) + BUYER_ARBC_NAME.WHEN-NEW-ITEM-INSTANCE (CLEAR_BLOCK + EXECUTE_QUERY)
    -- APEX  : Process "EXECUTE-QUERY" (After Submit, request EXECUTE_QUERY): :P0_PAGE_PK := SPSS1700.PRE_QUERY(...);
    --         returns the ROWID of the buyer of the port with that number (NULL when there is none).
    FUNCTION  PRE_QUERY (P_PORT_CD   IN NUMBER,
                         P_BUYER_NBR IN NUMBER) RETURN VARCHAR2;

    -- Source: OIL_BUYERS.POST-QUERY (CRTY_ARBC_NAME select, CGFK$QRY_OIL_BUYERS_OBYR_SDP_F, CGFK$QRY_OIL_BUYERS_OBYR_CTRY_)
    -- APEX  : Process "POST-QUERY" (Before Header, after "Initialize form", when P1700_ROW_ID is not null)
    PROCEDURE POST_QUERY (P_PORT_CD        IN     NUMBER,
                          P_CTRY_CD2       IN     NUMBER,
                          P_PORT_NAME      IN OUT VARCHAR2,
                          P_CRTY_ARBC_NAME IN OUT VARCHAR2);

    -- ------------------------------------------------------------------ record
    -- Source: OIL_BUYERS.WHEN-CREATE-RECORD (PORT_CD := :PARAMETER.P_CURR_PORT_CD, disabled; its PORT_NAME)
    -- APEX  : Process "WHEN-CREATE-RECORD" (Before Header, after "Initialize form", P1700_ROW_ID null = new record)
    PROCEDURE WHEN_CREATE_RECORD (P_CURR_PORT_CD IN     NUMBER,
                                  P_PORT_CD      IN OUT NUMBER,
                                  P_PORT_NAME    IN OUT VARCHAR2);

    -- ------------------------------------------------------------------ items (navigation order)
    -- Source: OIL_BUYERS.BUYER_NBR.WHEN-VALIDATE-ITEM (a typed number must be a buyer of the port: message 18-20;
    --         found -> query, see PRE_QUERY)
    -- APEX  : Validation "BUYER_NBR VALIDATION" + DA "BUYER_NBR WHEN-VALIDATE-ITEM"
    --         (FOS CHECK_ERROR, then Submit Page EXECUTE_QUERY). Returns the error text, NULL = OK.
    FUNCTION  BUYER_NBR_VALIDATION (P_PORT_CD   IN NUMBER,
                                    P_BUYER_NBR IN NUMBER) RETURN VARCHAR2;

    -- Source: OIL_BUYERS.CTRY_CD2.WHEN-VALIDATE-ITEM (active country, CTRY_STATUS = 1: message 1-80) +
    --         CGFK$CHK_OIL_BUYERS_OBYR_CTRY_
    -- APEX  : Validation "CTRY_CD2 VALIDATION" (CREATE / SAVE). Returns the error text, NULL = OK.
    FUNCTION  CTRY_CD2_VALIDATION (P_CTRY_CD2 IN NUMBER) RETURN VARCHAR2;

    -- Source: OIL_BUYERS.CTRY_CD2.WHEN-VALIDATE-ITEM (SELECT CRTY_ARBC_NAME INTO :CRTY_ARBC_NAME; an emptied code clears
    --         the name: CGSF$CLRLU_OIL_BUYERS_OBYR_CTR); raises the CTRY_CD2_VALIDATION error first.
    -- APEX  : DA "CTRY_CD2 WHEN-VALIDATE-ITEM" (Change, FOS, Items to Return P1700_CRTY_ARBC_NAME); also after the
    --         Popup LOV LOV_COUNTRIES (LOV form LOV_CTR returned :GLOBAL.CTRY_CD / CRTY_ARBC_NAME).
    PROCEDURE CTRY_CD2_WHEN_VALIDATE_ITEM (P_CTRY_CD2       IN     NUMBER,
                                           P_CRTY_ARBC_NAME IN OUT VARCHAR2);

    -- ------------------------------------------------------------------ DML
    -- Source: OIL_BUYERS.PRE-INSERT (BUYER_EXT_NBR unique in the port: message 18-417;
    --         BUYER_NBR := GNRL.GET_SEQUENCE_VALUE(P_CURR_PORT_CD, 'SEA_OIL_BUYER_NBR'); STD_NAME := BUYER_ARBC_NAME;
    --         ACTIVITY.ADD_ACTIVITY(18, 16, 1, PORT_CD!BUYER_NBR))
    -- APEX  : Process "PRE-INSERT" (After Submit, P0_PAGE_PK null and request CREATE, before "Process form")
    PROCEDURE PRE_INSERT (P_PORT_CD         IN     NUMBER,
                          P_BUYER_EXT_NBR   IN     NUMBER,
                          P_BUYER_ARBC_NAME IN     VARCHAR2,
                          P_CURR_PORT_CD    IN     NUMBER,
                          SSO_APP_USER      IN     VARCHAR2,
                          P_GLOBAL_V_WS_ID  IN     VARCHAR2,
                          P_STD_NAME        IN OUT VARCHAR2,
                          P_BUYER_NBR       IN OUT NUMBER);

    -- Source: OIL_BUYERS.PRE-UPDATE (BUYER_EXT_NBR changed -> unique in the port: message 18-417;
    --         ACTIVITY.ADD_ACTIVITY(18, 16, 2, PORT_CD!BUYER_NBR))
    -- APEX  : Process "PRE-UPDATE" (After Submit, P0_PAGE_PK not null and request SAVE, before "Process form")
    PROCEDURE PRE_UPDATE (P_PORT_CD        IN NUMBER,
                          P_BUYER_NBR      IN NUMBER,
                          P_BUYER_EXT_NBR  IN NUMBER,
                          P_CURR_PORT_CD   IN NUMBER,
                          SSO_APP_USER     IN VARCHAR2,
                          P_GLOBAL_V_WS_ID IN VARCHAR2);

    -- Source: OIL_BUYERS.KEY-DELREC (CGRI$CHK_OIL_BUYERS: no delete while a VSSL_BLS row uses the buyer;
    --         TMPLT.KEY_DELETE_RECORD confirm) + OIL_BUYERS.PRE-DELETE (ACTIVITY.ADD_ACTIVITY(18, 16, 3, ...))
    -- APEX  : Process "PRE-DELETE" (After Submit, request DELETE, before "Process form - DELETE"); the confirmation
    --         is the page 0 DELETE Confirm action of f345 (same text as TMPLT.KEY_DELETE_RECORD).
    PROCEDURE PRE_DELETE (P_PORT_CD        IN NUMBER,
                          P_BUYER_NBR      IN NUMBER,
                          P_CURR_PORT_CD   IN NUMBER,
                          SSO_APP_USER     IN VARCHAR2,
                          P_GLOBAL_V_WS_ID IN VARCHAR2);

    -- Program units without a member:
    -- PU CGFK$QRY_* / CGFK$CHK_*        -> POST_QUERY, WHEN_CREATE_RECORD, CTRY_CD2_WHEN_VALIDATE_ITEM (port / country names)
    -- PU CGSF$CLRLU_OIL_BUYERS_OBYR_CTR -> CTRY_CD2_WHEN_VALIDATE_ITEM (empty code: empty name)
    -- PU CGRI$CHK_OIL_BUYERS            -> PRE_DELETE (bill of lading check)
    -- PU CGTE$CHECK_CONSTRAINT_VIO      -> Text Message OBYR_PK (CTRY_PK / SDP_PK are other tables)
    -- PU LOV_CTR                        -> Popup LOV LOV_COUNTRIES (LOV_APX.LOV_COUNTRIES, active countries)
    -- PU EXEC_FUNS, ADJ_FUNS            -> empty in Forms (NULL;): no member

END SPSS1700;
/
SHOW ERRORS

-- -----------------------------------------------------------------------------
-- Synonym and grants (run as a user allowed to create public synonyms / grant on LIB_APX_USR)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PUBLIC SYNONYM SPSS1700 FOR LIB_APX_USR.SPSS1700;

GRANT EXECUTE ON LIB_APX_USR.SPSS1700 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS1700 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS1700 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS1700 TO CUSTOMS;
