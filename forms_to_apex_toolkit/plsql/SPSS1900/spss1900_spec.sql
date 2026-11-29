-- =============================================================================
-- Package     : SPSS1900             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS1900.fmb (Oracle Forms 12c, module SPSS1900, title "CR1989", no module description) -
--               "متغيرات رسوم الأرضيات" (storage-fee settings of a port, table STRG_FEES_SETTINGS; title = assumption,
--               inventory §15 #1)
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS, built from f345)
--               main page 1900 (SPSS1900), search page 190001 (SPSS1900_SEARCH)
-- Author      : Claude Code
-- Created     : 2026-11-29
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> f345 HELPERS -> BLOCK SC_PORTS (port of the record) -> BLOCK STRG_FEES_SETTINGS (one record
--               per page, Form region: items in navigation order, DML) (docs/f345_reference_standard.md §10).
--               Insert, update and delete are the native Form DML; the code is the port name, the item checks
--               (English name, dates, value by data type), the name / port / start date warning, the sequence of
--               PRE-INSERT and the date rule of PRE-UPDATE. No UI state, no session-state reads.
-- Parameters  : no I_ / IO_ / O_ prefix. A parameter carrying the page item P1900_<ITEM> is named P_<ITEM>
--               (P_SETTING_NAME => :P1900_SETTING_NAME, P_PAGE_PK => :P0_PAGE_PK); the application item P_CURR_PORT_CD
--               keeps its name. Dates are passed as DATE (the page converts with TO_DATE(:P1900_X, 'DD-MM-YYYY'), the
--               Forms format mask dd-mm-yyyy). Inside SQL a parameter is qualified with its member name.
--               Common helpers (FORM_TRIGGER_FAILURE, MESSAGE, ROWID_FROM_URL, CHECK_ERROR) are in FORMS_APX (004).
-- Names       : SETTING_NAME_WHEN_VALIDATE_ITEM (31 bytes) and SETTING_VALUE_WHEN_VALIDATE_ITEM (32 bytes) are longer
--               than 30 bytes: WHEN_ is dropped (SETTING_NAME_VALIDATE_ITEM, SETTING_VALUE_VALIDATE_ITEM), CLAUDE.md §4.
-- Messages    : the STR.DISPALERT texts of the form; Des$Form_errors.MSGGETTEXT texts as the library CIC_AMSG shows them
--               (Des$Message.mess_list, Arabic; scripts/cic_amsg.py), not the English Designer default.
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no qualified expressions (18c); no COMMIT / ROLLBACK
--               (the page commits).
-- Owner       : LIB_APX_USR; public synonym SPSS1900 + EXECUTE grants at the end of this file.
-- Status      : NOT COMPILED. Needs SELECT on STRG_FEES_SETTINGS, SD_PORTS and EXECUTE on GNRL (GET_SEQUENCE_VALUE)
--               and STR_DB (RemoveRepeat) - both DB packages are MISSING SOURCE, called unchanged.
-- History     : 2026-11-29 Claude Code 001 Initial migration (step 02)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS1900 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';

   FUNCTION PKG_VERSION
      RETURN VARCHAR2;

   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS1900';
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
    -- APEX  : Process "P0_PAGE_PK CHECK" (Before Header). P0_PAGE_PK holds the ROWID of the STRG_FEES_SETTINGS row
    --         (as SPSS1200 .. SPSS1800); a key that is not a STRG_FEES_SETTINGS row is dropped. The block WHERE clause
    --         (PORT_CD = :SC_PORTS.PORT_CD OR :SC_PORTS.PORT_CD IS NULL) is the port filter of the search page 190001,
    --         so every row is a valid key. Page 190001 passes the ROWID URL-safe (TRANSLATE(ROWID, '+/', '-_'));
    --         FORMS_APX.ROWID_FROM_URL restores it.
    PROCEDURE P0_PAGE_PK_CHECK (P_PAGE_PK IN OUT VARCHAR2);

    -- =========================================================================
    -- BLOCK SC_PORTS  (control block: the port; APEX: item PORT_CD of the record + PORT_NAME)
    -- =========================================================================
    -- Source: SC_PORTS.PORT_CD.WHEN-VALIDATE-ITEM
    -- APEX  : DA "PORT_CD WHEN-VALIDATE-ITEM" (Change, FOS, returns P1900_PORT_NAME; also after the Popup LOV
    --         LOV_SD_PORTS = PU CALL_SD_PORTS_LOV) and process "PORT_CD WHEN-VALIDATE-ITEM" (Before Header, a queried
    --         record: the name of its port). The port name of SD_PORTS; an empty code empties the name; a code that is
    --         not in SD_PORTS leaves the name as it was (Forms: EXCEPTION WHEN NO_DATA_FOUND THEN NULL).
    PROCEDURE PORT_CD_WHEN_VALIDATE_ITEM (P_PORT_CD   IN     NUMBER,
                                          P_PORT_NAME IN OUT VARCHAR2);

    -- =========================================================================
    -- BLOCK STRG_FEES_SETTINGS  (Forms: 10 records of the chosen port; APEX: one record per page, decision #1;
    --                            insert, update, delete)
    -- =========================================================================
    -- ------------------------------------------------------------------ items
    -- Source: STRG_FEES_SETTINGS.SETTING_NAME.WHEN-VALIDATE-ITEM (first part: English characters only)
    -- APEX  : Validation "SETTING_NAME VALIDATION" (CREATE / SAVE). Error text when the name has a character other
    --         than 0-9, A-Z, a-z, space, _ or -, else NULL.
    FUNCTION SETTING_NAME_VALIDATION (P_SETTING_NAME IN VARCHAR2) RETURN VARCHAR2;

    -- Source: STRG_FEES_SETTINGS.SETTING_NAME.WHEN-VALIDATE-ITEM (+ CGUV$CHK_KEYS_ON_VAL_FLD -> PU CGUV$CHK_OCO_4790756)
    -- APEX  : DA "SETTING_NAME WHEN-VALIDATE-ITEM" (Change, FOS, returns P1900_SETTING_NAME). Raises the
    --         SETTING_NAME_VALIDATION text, upper-cases the name and shows the warning "يوجد سجل بنفس القيمه ..." when a
    --         new setting has the name, port and start date of an existing one (Forms: PUSH 'W', no failure).
    --         Name without WHEN_: SETTING_NAME_WHEN_VALIDATE_ITEM is 31 bytes.
    PROCEDURE SETTING_NAME_VALIDATE_ITEM (P_SETTING_NAME IN OUT VARCHAR2,
                                          P_START_DATE   IN     DATE,
                                          P_PORT_CD      IN     NUMBER,
                                          P_PAGE_PK      IN     VARCHAR2);

    -- Source: STRG_FEES_SETTINGS.START_DATE.WHEN-VALIDATE-ITEM (end date before the start date)
    -- APEX  : used by START_DATE_WHEN_VALIDATE_ITEM. Error text "تاريخ البداية اكبر من تاريخ النهاية", else NULL.
    FUNCTION START_DATE_VALIDATION (P_START_DATE IN DATE,
                                    P_END_DATE   IN DATE) RETURN VARCHAR2;

    -- Source: STRG_FEES_SETTINGS.START_DATE.WHEN-VALIDATE-ITEM (+ CGUV$CHK_KEYS_ON_VAL_FLD -> PU CGUV$CHK_OCO_4790756)
    -- APEX  : DA "START_DATE WHEN-VALIDATE-ITEM" (Change, FOS). Raises the START_DATE_VALIDATION text and shows the
    --         name / port / start date warning as SETTING_NAME_VALIDATE_ITEM.
    PROCEDURE START_DATE_WHEN_VALIDATE_ITEM (P_SETTING_NAME IN VARCHAR2,
                                             P_START_DATE   IN DATE,
                                             P_END_DATE     IN DATE,
                                             P_PORT_CD      IN NUMBER,
                                             P_PAGE_PK      IN VARCHAR2);

    -- Source: STRG_FEES_SETTINGS.END_DATE.WHEN-VALIDATE-ITEM
    -- APEX  : Validation "END_DATE VALIDATION" (CREATE / SAVE; also covers the date check of START_DATE, the same
    --         condition) + DA "END_DATE WHEN-VALIDATE-ITEM" (FOS FORMS_APX.CHECK_ERROR(SPSS1900.END_DATE_VALIDATION(...))).
    --         Error text "تاريخ البداية اكبر من تاريخ النهاية", else NULL.
    FUNCTION END_DATE_VALIDATION (P_START_DATE IN DATE,
                                  P_END_DATE   IN DATE) RETURN VARCHAR2;

    -- Source: STRG_FEES_SETTINGS.SETTING_VALUE.WHEN-VALIDATE-ITEM (the checks)
    -- APEX  : Validation "SETTING_VALUE VALIDATION" (CREATE / SAVE). Data type 2: digits only; data type 3: a date
    --         typed ddmmyyyy (day 1..31, month 1..12). The stored form dd-mm-yyyy is accepted too (deviation, inventory
    --         §15 #3: Forms validates a changed item only, APEX every submit). Error text, else NULL.
    FUNCTION SETTING_VALUE_VALIDATION (P_SETTING_DATATYPE IN NUMBER,
                                       P_SETTING_VALUE    IN VARCHAR2) RETURN VARCHAR2;

    -- Source: STRG_FEES_SETTINGS.SETTING_VALUE.WHEN-VALIDATE-ITEM
    -- APEX  : DA "SETTING_VALUE WHEN-VALIDATE-ITEM" (Change, FOS, returns P1900_SETTING_VALUE). Data type 3:
    --         STR_DB.RemoveRepeat, the checks of SETTING_VALUE_VALIDATION, then the value as dd-mm-yyyy.
    --         Name without WHEN_: SETTING_VALUE_WHEN_VALIDATE_ITEM is 32 bytes.
    PROCEDURE SETTING_VALUE_VALIDATE_ITEM (P_SETTING_DATATYPE IN     NUMBER,
                                           P_SETTING_VALUE    IN OUT VARCHAR2);

    -- ------------------------------------------------------------------ DML
    -- Source: STRG_FEES_SETTINGS.PRE-INSERT (+ CGUI$GET_UNIQUE_ID -> PU CGUI$GET_NEXT_STRG_FEE_STNG_SE)
    -- APEX  : Process "PRE-INSERT" (After Submit, new record, before "Process form"). STRG_FEE_STNG_ISN = next value
    --         of the sequence STRG_FEE_STNG_SEQ of the user's port (GNRL.GET_SEQUENCE_VALUE(P_CURR_PORT_CD, ...)).
    --         PORT_CD := SC_PORTS.PORT_CD is the page item P1900_PORT_CD itself (no code).
    PROCEDURE PRE_INSERT (P_CURR_PORT_CD      IN     NUMBER,
                          P_STRG_FEE_STNG_ISN IN OUT NUMBER);

    -- Source: STRG_FEES_SETTINGS.PRE-UPDATE
    -- APEX  : Process "PRE-UPDATE" (After Submit, queried record, request SAVE, before "Process form"). Refuses the
    --         update of a setting whose start date is before SYSDATE. PORT_CD := SC_PORTS.PORT_CD is the page item.
    PROCEDURE PRE_UPDATE (P_START_DATE   IN DATE,
                          P_SETTING_NAME IN VARCHAR2);

    -- =========================================================================
    -- Forms objects without a member (spec §14 / logic extraction §2)
    -- =========================================================================
    -- STRG_FEES_SETTINGS.ON-ERROR, PU CGTE$CHECK_CONSTRAINT_VIO -> Text Messages SFS_PK, OCO_4790756
    -- PU CGDV$POPULATE_DYNAMIC_LISTS -> shared LOV LOV_FIELD_DATATYPE (SETTING_DATATYPE)
    -- PU CALL_SD_PORTS_LOV, SC_PORTS.BUTT, PORT_CD / PORT_NAME KEY-LISTVAL -> Popup LOV LOV_SD_PORTS on P1900_PORT_CD
    -- SC_PORTS.PORT_CD.KEY-NEXT-ITEM, STRG_FEES_SETTINGS.WHEN-NEW-BLOCK-INSTANCE (EXECUTE_QUERY of the port) ->
    --   search page 190001 (port filter, refresh on change)
    -- STRG_FEES_SETTINGS.SETTING_DATATYPE.WHEN-LIST-CHANGED (:SETTING_VALUE := NULL) -> DA Clear (no code)
    -- STRG_FEES_SETTINGS.KEY-DUPREC (keep the ISN on Duplicate Record) -> no Duplicate Record in APEX
    -- KEY-LISTVAL / KEY-F4 calendars (intrface.Disp_Calendar / Disp_date_con) -> Date Picker items
    -- PU EXEC_FUNS, ADJ_FUNS -> empty in Forms (NULL;): no member

END SPSS1900;
/
SHOW ERRORS

-- -----------------------------------------------------------------------------
-- Synonym and grants (run as a user allowed to create public synonyms / grant on LIB_APX_USR)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PUBLIC SYNONYM SPSS1900 FOR LIB_APX_USR.SPSS1900;

GRANT EXECUTE ON LIB_APX_USR.SPSS1900 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS1900 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS1900 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS1900 TO CUSTOMS;
