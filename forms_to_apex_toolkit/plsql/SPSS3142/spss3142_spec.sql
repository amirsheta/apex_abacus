-- =============================================================================
-- Package     : SPSS3142             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS3142.fmb (Oracle Forms 12c, Designer module SPSS3142_CNTRL, created by the Form Generator 10-01-2022) -
--               "طلبات إخراج الحاويات من الجمرك" (requests to take a container out of customs, table
--               CNTNRS_IN_OUT_REQUEST, block WHERE CNTNR_REQ_TYPE = 2 AND PORT_CD = P_CURR_PORT_CD; title = assumption, inventory §15 #1)
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS, built from f345)
--               main page 3142 (SPSS3142), search page 314201 (SPSS3142_SEARCH)
-- Author      : Claude Code
-- Created     : 2026-12-02
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> f345 HELPERS -> BLOCK CNTNRS_IN_OUT_REQUEST (one record, Form region: query, record,
--               items in navigation order, DML) -> PROGRAM UNITS (docs/f345_reference_standard.md §10).
--               Insert and update are the native Form DML. A new request takes every item; a queried request
--               only its status, and only while it waits for approval (PRE-RECORD). Approving an exit request adds
--               the container movement (PRE-UPDATE -> INS_CNTNRS_MOVMENTS). Delete Allowed = false.
-- Parameters  : no I_ / IO_ / O_ prefix. A parameter carrying the page item P3142_<ITEM> is named P_<ITEM>
--               (P_REQ_STATUS => :P3142_REQ_STATUS, P_PAGE_PK => :P0_PAGE_PK); the application item P_CURR_PORT_CD
--               keeps its name. Inside SQL a parameter is qualified with its member name.
--               Common helpers (FORM_TRIGGER_FAILURE, ROWID_FROM_URL, CHECK_ERROR) are in FORMS_APX (005).
-- Messages    : Des$Form_errors.MSGGETTEXT texts as the library CIC_AMSG shows them (Arabic, scripts/cic_amsg.py);
--               the constraint texts are the Text Messages COCUSTOMS_PK / COCUSTOMS_REP_FK / COCUSTOMS_CNTT_FK of
--               the page (FORMS_APX.apex_error_handler), not package code.
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no qualified expressions (18c); no COMMIT / ROLLBACK
--               (the page commits); no BOOLEAN inside SQL.
-- Owner       : LIB_APX_USR; public synonym SPSS3142 + EXECUTE grants at the end of this file.
-- Status      : NOT COMPILED. Needs SELECT on CNTNRS_IN_OUT_REQUEST, SD_PORTS, REPS, CNTNR_TYPES and EXECUTE on
--               GNRL (GET_SEQUENCE_VALUE) and SEA_SHPMT (CNTNR_MOVMENT) - DB packages, MISSING SOURCE, called unchanged.
-- History     : 2026-12-02 Claude Code 001 Initial migration (step 02); same day, before any compile: request type
--               locked to 2 in PRE_INSERT (user decision, spec D3)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS3142 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';

   FUNCTION PKG_VERSION
      RETURN VARCHAR2;

   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS3142';
   V_LAST_MODIFY_DT    VARCHAR2 (10) := '02-12-2026';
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
    -- APEX  : Process "P0_PAGE_PK CHECK" (Before Header). P0_PAGE_PK holds the ROWID of the CNTNRS_IN_OUT_REQUEST
    --         row; a key that is not a row of the block (WHERE CNTNR_REQ_TYPE = 2 AND PORT_CD = P_CURR_PORT_CD) is dropped. Page 314201 passes the
    --         ROWID URL-safe (TRANSLATE(ROWID, '+/', '-_')); FORMS_APX.ROWID_FROM_URL restores it.
    PROCEDURE P0_PAGE_PK_CHECK (P_PAGE_PK      IN OUT VARCHAR2,
                                P_CURR_PORT_CD IN     NUMBER);

    -- =========================================================================
    -- BLOCK CNTNRS_IN_OUT_REQUEST  (1 record, insert / update, Delete Allowed = false)
    -- =========================================================================
    -- ------------------------------------------------------------------ query
    -- Source: CNTNRS_IN_OUT_REQUEST.POST-QUERY (port name of SD_PORTS, representative name of REPS of the port,
    --         container type name of CNTNR_TYPES; WHEN OTHERS THEN NULL each)
    -- APEX  : Process "POST-QUERY" (Before Header, after "Initialize form", queried record).
    PROCEDURE POST_QUERY (P_PORT_CD             IN     NUMBER,
                          P_REP_NBR             IN     NUMBER,
                          P_CNTNER_TYPE_CD      IN     NUMBER,
                          P_DSP_PORT_NAME          OUT VARCHAR2,
                          P_DSP_REP_NAME           OUT VARCHAR2,
                          P_DSP_CNTNR_TYPE_NAME    OUT VARCHAR2);

    -- ------------------------------------------------------------------ record
    -- Source: CNTNRS_IN_OUT_REQUEST.PRE-RECORD (SET_BLOCK_PROPERTY UPDATE_ALLOWED: true only while the stored
    --         REQ_STATUS = 1 انتظار موافقة; approved (2) or rejected (3) requests cannot be changed) + REQ_STATUS is the
    --         only item with Update Allowed = true.
    -- APEX  : Read Only condition of P3142_REQ_STATUS (TRUE for a queried request whose stored status is not 1).
    FUNCTION REQ_STATUS_IS_READ_ONLY (P_PAGE_PK IN VARCHAR2)
       RETURN BOOLEAN;

    -- ------------------------------------------------------------------ items (navigation order)
    -- Source: CNTNRS_IN_OUT_REQUEST.PORT_CD.KEY-LISTVAL -> PU CALL_PORTS_LOV (WHERE port_cd = P_CURR_PORT_CD AND
    --         PORT_TYPE = 1 AND PORT_STATUS = 1: the list offers only the user's own customs port).
    -- APEX  : Validation "PORT_CD VALIDATION" (CREATE): the Popup LOV LOV_SD_PORTS lists every active port, so the
    --         restriction of the Forms list becomes a check (spec D1). Error text, else NULL.
    FUNCTION PORT_CD_VALIDATION (P_PORT_CD      IN NUMBER,
                                 P_CURR_PORT_CD IN NUMBER)
       RETURN VARCHAR2;

    -- Source: PU CALL_PORTS_LOV (return: P_GLOB_COL_1 -> PORT_CD, P_GLOB_COL_3 PORT_NAME -> DSP_PORT_NAME)
    -- APEX  : DA "PORT_CD KEY-LISTVAL" (Change, FOS, returns P3142_DSP_PORT_NAME): the name of the chosen port.
    PROCEDURE CALL_PORTS_LOV (P_PORT_CD       IN     NUMBER,
                              P_DSP_PORT_NAME    OUT VARCHAR2);

    -- Source: PU CALL_REP_LOV (REPS where port_cd = :PORT_CD when entered, ORDER BY rep_nbr; return: P_GLOB_COL_1 ->
    --         REP_NBR, P_GLOB_COL_2 REP_NAME -> DSP_REP_NAME)
    -- APEX  : DA "REP_NBR KEY-LISTVAL" (Change, FOS, returns P3142_DSP_REP_NAME); the list is LOV_REPS.
    PROCEDURE CALL_REP_LOV (P_PORT_CD      IN     NUMBER,
                            P_REP_NBR      IN     NUMBER,
                            P_DSP_REP_NAME    OUT VARCHAR2);

    -- Source: PU CALL_CNTNR_TYPE_LOV (CNTNR_TYPES ORDER BY CNTNR_TYPE_CD; return: P_GLOB_COL_1 -> CNTNER_TYPE_CD,
    --         P_GLOB_COL_2 CNTNR_TYPE -> DSP_CNTNR_TYPE_NAME)
    -- APEX  : DA "CNTNER_TYPE_CD KEY-LISTVAL" (Change, FOS, returns P3142_DSP_CNTNR_TYPE_NAME).
    PROCEDURE CALL_CNTNR_TYPE_LOV (P_CNTNER_TYPE_CD      IN     NUMBER,
                                   P_DSP_CNTNR_TYPE_NAME    OUT VARCHAR2);

    -- ------------------------------------------------------------------ DML
    -- Source: CNTNRS_IN_OUT_REQUEST.PRE-INSERT (CGUI$GET_UNIQUE_ID -> PU CGUI$GET_NEXT_CNTNR_IN_OUT_REQ:
    --         GNRL.GET_SEQUENCE_VALUE(:PARAMETER.P_CURR_PORT_CD, 'CNTNR_IN_OUT_REQ_SEQ') when the ISN is empty)
    -- APEX  : Process "PRE-INSERT" (After Submit, new record, request CREATE, before "Process form"). Also sets
    --         P_CNTNR_REQ_TYPE = 2 (user decision 2026-12-02, spec D3: the item is locked to 2; Forms default 1).
    PROCEDURE PRE_INSERT (P_CURR_PORT_CD         IN     NUMBER,
                          P_CNTNR_IN_OUT_REQ_ISN IN OUT NUMBER,
                          P_CNTNR_REQ_TYPE       IN OUT NUMBER);

    -- Source: CNTNRS_IN_OUT_REQUEST.PRE-UPDATE -> PU INS_CNTNRS_MOVMENTS, and PRE-RECORD (no update of a request that
    --         is no longer waiting). Forms fires PRE-UPDATE only for a changed record: REQ_STATUS is the only item that
    --         can change, so nothing runs while the status stays as stored.
    -- APEX  : Process "PRE-UPDATE" (After Submit, queried record, request SAVE, before "Process form").
    PROCEDURE PRE_UPDATE (P_PAGE_PK    IN VARCHAR2,
                          P_REQ_STATUS IN NUMBER);

    -- Source: block CNTNRS_IN_OUT_REQUEST Delete Allowed = false (FORM.KEY-DELREC Delete_record fails, FRM-41049).
    -- APEX  : Process "PRE-DELETE" (After Submit, request DELETE): page 0 DELETE is refused.
    PROCEDURE PRE_DELETE;

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================
    -- Source: PU INS_CNTNRS_MOVMENTS: an approved (REQ_STATUS 2) exit request (CNTNR_REQ_TYPE 2) adds the
    --         container movement SEA_SHPMT.CNTNR_MOVMENT(port, container mark, container type, 3, 9, code, text).
    -- APEX  : called by PRE_UPDATE.
    PROCEDURE INS_CNTNRS_MOVMENTS (P_PORT_CD        IN NUMBER,
                                   P_CNTNR_MRK      IN VARCHAR2,
                                   P_CNTNER_TYPE_CD IN NUMBER,
                                   P_CNTNR_REQ_TYPE IN NUMBER,
                                   P_REQ_STATUS     IN NUMBER);

    -- =========================================================================
    -- Forms objects without a member (spec §14 / logic extraction §2)
    -- =========================================================================
    -- CNTNRS_IN_OUT_REQUEST.ON-ERROR, PU CGTE$CHECK_CONSTRAINT_VIO -> Text Messages COCUSTOMS_PK, COCUSTOMS_REP_FK,
    --   COCUSTOMS_CNTT_FK (FORMS_APX.apex_error_handler); ORA-01031 privilege texts -> f345 privileges
    -- PU CGDV$POPULATE_DYNAMIC_LISTS -> shared LOVs LOV_CNTNR_REQ_TYPE, LOV_IN_OUT_CNTNR_STAT (REFERENCE_CODES)
    -- PU CALL_GENERAL_LOV (LOV form of the generic look-up) -> Popup LOVs LOV_SD_PORTS / LOV_REPS / LOV_CNTNR_TYPES
    -- KEY-NEXT-ITEM / BTN_*_LOV WHEN-BUTTON-PRESSED (open the list while the code is empty) -> Popup LOV button
    -- KEY-LISTVAL "may the list be shown" guards of every item -> Read Only conditions
    -- CNTNRS_IN_OUT_REQUEST.KEY-DUPREC (keep the ISN on Duplicate Record) -> no Duplicate Record in APEX
    -- REQ_DATE KEY-LISTVAL / KEY-F4 calendars (intrface.Disp_Calendar / Disp_date_con) -> Date Picker item
    -- REQ_DATE.WHEN-VALIDATE-ITEM -> whole body commented out in Forms (NULL;): no member
    -- PU EXEC_FUNS, ADJ_FUNS -> empty in Forms (NULL;): no member, no drawer function

END SPSS3142;
/
SHOW ERRORS

-- -----------------------------------------------------------------------------
-- Synonym and grants (run as a user allowed to create public synonyms / grant on LIB_APX_USR)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PUBLIC SYNONYM SPSS3142 FOR LIB_APX_USR.SPSS3142;

GRANT EXECUTE ON LIB_APX_USR.SPSS3142 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS3142 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS3142 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS3142 TO CUSTOMS;
