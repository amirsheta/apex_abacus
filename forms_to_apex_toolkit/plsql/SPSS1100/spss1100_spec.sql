-- =============================================================================
-- Package     : SPSS1100             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS1100.fmb (Oracle Forms 12c, module SPSS1100) - "صيانة بيانات البواخر"
--               (ships / carriers registered in a port, table SHIPS)
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS, built from f345)
--               main page 1100 (SPSS1100), search page 110001 (SPSS1100_SEARCH)
-- Author      : Claude Code
-- Created     : 2026-11-29
-- Version     : 002
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> f345 HELPERS -> BLOCK SHIPS (single record, Form region: query, record, items in
--               navigation order, DML) -> PROGRAM UNITS (CHECK_IMO) (docs/f345_reference_standard.md §10).
--               No UI state, no session-state reads: UI rules are DAs / APEX conditions (§9).
-- Parameters  : no I_ / IO_ / O_ prefix (the mode is in IN / IN OUT / OUT). A parameter carrying the page
--               item P1100_<ITEM> is named P_<ITEM> (P_SHIP_CD => :P1100_SHIP_CD, P_PAGE_PK => :P0_PAGE_PK);
--               the page item of the Forms parameter P1100_P_SHPG_AGNT_NBR is P_SHPG_AGNT_NBR; f345 application
--               items keep their names (P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID). Inside SQL a parameter is
--               qualified with its member name (PRE_QUERY.P_SHIP_CD). Internal members keep p_<name>. Common
--               helpers (ARABIC_MESSAGE, FORM_TRIGGER_FAILURE, ROWID_FROM_URL ...) are in FORMS_APX (version 004).
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no qualified expressions (18c); no COMMIT / ROLLBACK
--               (the Forms COMMIT of TMPLT.KEY_DELETE_RECORD is the APEX page commit, logic extraction #6).
-- Owner       : LIB_APX_USR; public synonym SPSS1100 + EXECUTE grants at the end of this file.
-- Status      : NOT COMPILED. Depends on DB packages without source in the repository (calls copied
--               unchanged from the Forms code): GNRL (GET_SEQUENCE_VALUE), STR_DB (STRFORMAT, GETARBMSG through
--               FORMS_APX); and on ACTIVITY_DB (plsql/Shared).
-- History     : 2026-11-29 Claude Code 001 Initial migration (step 02)
--               2026-11-29 Claude Code 002 CGRI$CHK_SHIPS text = CIC_AMSG Des$Message.mess_list message 5 (Arabic),
--                                      not the English MsgGetText default (previous version: rollback/SPSS1100/step02_v001/)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS1100 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '002';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '002';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '002';

   FUNCTION PKG_VERSION
      RETURN VARCHAR2;

   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS1100';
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
    -- APEX  : Process "P0_PAGE_PK CHECK" (Before Header). P0_PAGE_PK holds the ROWID of the SHIPS row (as
    --         IMPR1210); a key that is not a SHIPS row is dropped. The block has no WHERE clause, so a ship of any
    --         port is accepted (inventory 14 #2). The search page 110001 passes the ROWID URL-safe
    --         (TRANSLATE(ROWID, '+/', '-_')); FORMS_APX.ROWID_FROM_URL restores it.
    PROCEDURE P0_PAGE_PK_CHECK (P_PAGE_PK IN OUT VARCHAR2);

    -- =========================================================================
    -- BLOCK SHIPS  (single record; insert; update while the ship has no vessel manifest; delete)
    -- =========================================================================
    -- ------------------------------------------------------------------ query
    -- Source: SHIPS.PRE-QUERY (:SHIP_CD := :GLOBAL.SHIP_CD when :GLOBAL.EXEC_QUERY_NOW = 1, set by
    --         SHIP_CD.WHEN-VALIDATE-ITEM) + SHIP_STATUS.WHEN-NEW-ITEM-INSTANCE (CLEAR_BLOCK + EXECUTE_QUERY)
    -- APEX  : Process "EXECUTE-QUERY" (After Submit, request EXECUTE_QUERY): :P0_PAGE_PK := SPSS1100.PRE_QUERY(...);
    --         returns the ROWID of the ship of the port with that code (NULL when there is none).
    FUNCTION  PRE_QUERY (P_PORT_CD IN NUMBER,
                         P_SHIP_CD IN NUMBER) RETURN VARCHAR2;

    -- Source: SHIPS.POST-QUERY (CRTY_ARBC_NAME select, CGFK$QRY_SHIPS_SHP_SDP_FK, CGFK$QRY_SHIPS_SHP_CTRY_FK)
    -- APEX  : Process "POST-QUERY" (Before Header, after "Initialize form", when P1100_ROW_ID is not null)
    PROCEDURE POST_QUERY (P_PORT_CD        IN     NUMBER,
                          P_NTLY_CTRY_CD   IN     NUMBER,
                          P_PORT_NAME      IN OUT VARCHAR2,
                          P_CRTY_ARBC_NAME IN OUT VARCHAR2);

    -- ------------------------------------------------------------------ record
    -- Source: SHIPS.WHEN-CREATE-RECORD (PORT_CD := :PARAMETER.P_CURR_PORT_CD, disabled; its PORT_NAME)
    -- APEX  : Process "WHEN-CREATE-RECORD" (Before Header, after "Initialize form", P1100_ROW_ID null = new record)
    PROCEDURE WHEN_CREATE_RECORD (P_CURR_PORT_CD IN     NUMBER,
                                  P_PORT_CD      IN OUT NUMBER,
                                  P_PORT_NAME    IN OUT VARCHAR2);

    -- Source: SHIPS.WHEN-NEW-RECORD-INSTANCE (SET_BLOCK_PROPERTY('SHIPS', UPDATE_ALLOWED, PROPERTY_FALSE) when a
    --         VSSL_MFSTS row exists for the ship). TRUE = the queried ship cannot be changed.
    -- APEX  : Read Only condition (PL/SQL expression) of the enterable items of region SHIPS (spec §4) and
    --         the server check of PRE_UPDATE.
    FUNCTION  SHIPS_IS_READ_ONLY (P_PORT_CD IN NUMBER,
                                  P_SHIP_CD IN NUMBER) RETURN BOOLEAN;

    -- ------------------------------------------------------------------ items (navigation order)
    -- Source: SHIPS.SHIP_CD.WHEN-VALIDATE-ITEM (a typed code must be a ship of the port: message 18-43;
    --         found -> query, see PRE_QUERY)
    -- APEX  : Validation "SHIP_CD VALIDATION" + DA "SHIP_CD WHEN-VALIDATE-ITEM"
    --         (FOS CHECK_ERROR, then Submit Page EXECUTE_QUERY). Returns the error text, NULL = OK.
    FUNCTION  SHIP_CD_VALIDATION (P_PORT_CD IN NUMBER,
                                  P_SHIP_CD IN NUMBER) RETURN VARCHAR2;

    -- Source: SHIPS.NTLY_CTRY_CD.WHEN-VALIDATE-ITEM (active country, CTRY_STATUS = 1: message 1-80) +
    --         CGFK$CHK_SHIPS_SHP_CTRY_FK
    -- APEX  : Validation "NTLY_CTRY_CD VALIDATION" (CREATE / SAVE). Returns the error text, NULL = OK.
    FUNCTION  NTLY_CTRY_CD_VALIDATION (P_NTLY_CTRY_CD IN NUMBER) RETURN VARCHAR2;

    -- Source: SHIPS.NTLY_CTRY_CD.WHEN-VALIDATE-ITEM (SELECT CRTY_ARBC_NAME INTO :CRTY_ARBC_NAME); raises the
    --         NTLY_CTRY_CD_VALIDATION error first.
    -- APEX  : DA "NTLY_CTRY_CD WHEN-VALIDATE-ITEM" (Change, FOS, Items to Return P1100_CRTY_ARBC_NAME); also after
    --         the Popup LOV LOV_COUNTRIES (LOV form LOV_CTR returned :GLOBAL.CTRY_CD / CRTY_ARBC_NAME).
    --         Full name NTLY_CTRY_CD_WHEN_VALIDATE_ITEM is 31 bytes: WHEN_ dropped (CLAUDE.md §4, <= 30 bytes).
    PROCEDURE NTLY_CTRY_CD_VALIDATE_ITEM (P_NTLY_CTRY_CD   IN     NUMBER,
                                          P_CRTY_ARBC_NAME IN OUT VARCHAR2);

    -- Source: SHIPS.IMO_CD.WHEN-VALIDATE-ITEM (LENGTH(:IMO_CD) != 7 -> alert)
    -- APEX  : Validation "IMO_CD VALIDATION" (CREATE / SAVE) + DA "IMO_CD WHEN-VALIDATE-ITEM" (FOS CHECK_ERROR).
    --         Returns the error text, NULL = OK.
    FUNCTION  IMO_CD_VALIDATION (P_IMO_CD IN NUMBER) RETURN VARCHAR2;

    -- ------------------------------------------------------------------ DML
    -- Source: SHIPS.PRE-INSERT (CHECK_IMO; VSSL_STD_NAME := STR.STRFORMAT(VSSL_ARBC_NAME);
    --         SHIP_CD := GNRL.GET_SEQUENCE_VALUE(P_CURR_PORT_CD, 'SEA_SHIP_CD');
    --         ACTIVITY.ADD_ACTIVITY(18, 15, 1, PORT_CD!SHIP_CD))
    -- APEX  : Process "PRE-INSERT" (After Submit, P0_PAGE_PK null and request CREATE, before "Process form")
    PROCEDURE PRE_INSERT (P_PORT_CD        IN     NUMBER,
                          P_NTLY_CTRY_CD   IN     NUMBER,
                          P_IMO_CD         IN     NUMBER,
                          P_VSSL_ARBC_NAME IN     VARCHAR2,
                          P_CURR_PORT_CD   IN     NUMBER,
                          SSO_APP_USER     IN     VARCHAR2,
                          P_GLOBAL_V_WS_ID IN     VARCHAR2,
                          P_VSSL_STD_NAME  IN OUT VARCHAR2,
                          P_SHIP_CD        IN OUT NUMBER);

    -- Source: SHIPS.PRE-UPDATE (P_SHPG_AGNT_NBR set -> no update; ACTIVITY.ADD_ACTIVITY(18, 15, 2, ...); CHECK_IMO)
    --         + the update rule of WHEN-NEW-RECORD-INSTANCE (server check: a ship with a manifest cannot be changed)
    -- APEX  : Process "PRE-UPDATE" (After Submit, P0_PAGE_PK not null and request SAVE, before "Process form")
    PROCEDURE PRE_UPDATE (P_PORT_CD         IN NUMBER,
                          P_SHIP_CD         IN NUMBER,
                          P_NTLY_CTRY_CD    IN NUMBER,
                          P_IMO_CD          IN NUMBER,
                          P_SHPG_AGNT_NBR   IN VARCHAR2,
                          P_CURR_PORT_CD    IN NUMBER,
                          SSO_APP_USER      IN VARCHAR2,
                          P_GLOBAL_V_WS_ID  IN VARCHAR2);

    -- Source: SHIPS.KEY-DELREC (TMPLT.KEY_DELETE_RECORD confirm + CGRI$CHK_SHIPS: no delete while a vessel manifest
    --         exists) + SHIPS.PRE-DELETE (ACTIVITY.ADD_ACTIVITY(18, 15, 3, ...))
    -- APEX  : Process "PRE-DELETE" (After Submit, request DELETE, before "Process form - DELETE"); the confirmation
    --         is the page 0 DELETE Confirm action of f345 (same text as TMPLT.KEY_DELETE_RECORD).
    PROCEDURE PRE_DELETE (P_PORT_CD        IN NUMBER,
                          P_SHIP_CD        IN NUMBER,
                          P_CURR_PORT_CD   IN NUMBER,
                          SSO_APP_USER     IN VARCHAR2,
                          P_GLOBAL_V_WS_ID IN VARCHAR2);

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================
    -- Source: PU CHECK_IMO (nationality in country group 15 and no IMO number -> alert + RAISE FORM_TRIGGER_FAILURE)
    -- Called by PRE_INSERT and PRE_UPDATE (as in Forms); raises the error text.
    PROCEDURE CHECK_IMO (P_NTLY_CTRY_CD IN NUMBER,
                         P_IMO_CD       IN NUMBER);

    -- Program units without a member:
    -- PU CGFK$QRY_* / CGFK$CHK_*      -> POST_QUERY, WHEN_CREATE_RECORD, NTLY_CTRY_CD_VALIDATE_ITEM (port / country names)
    -- PU CGUV$CHK_SHP_UK              -> dropped: can never find a row (inventory 14 #3); DB constraint SHP_UK -> Text Message
    -- PU CGRI$CHK_SHIPS               -> PRE_DELETE (manifest check)
    -- PU CGDV$POPULATE_DYNAMIC_LISTS  -> shared LOVs LOV_REC_STATUS, LOV_SHIP_TYPE on SHIP_STATUS, SHIP_TYPE_CD
    -- PU CGTE$CHECK_CONSTRAINT_VIO    -> Text Messages SHP_PK, SHP_UK (SDP_PK / CTRY_PK are other tables)
    -- PU LOV_CTR                      -> Popup LOV LOV_COUNTRIES (LOV_APX.LOV_COUNTRIES, active countries)
    -- PU EXEC_FUNS, ADJ_FUNS          -> empty in Forms (NULL;): no member

END SPSS1100;
/
SHOW ERRORS

-- -----------------------------------------------------------------------------
-- Synonym and grants (run as a user allowed to create public synonyms / grant on LIB_APX_USR)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PUBLIC SYNONYM SPSS1100 FOR LIB_APX_USR.SPSS1100;

GRANT EXECUTE ON LIB_APX_USR.SPSS1100 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS1100 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS1100 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS1100 TO CUSTOMS;
