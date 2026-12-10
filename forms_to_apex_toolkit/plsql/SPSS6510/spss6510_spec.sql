-- =============================================================================
-- Package     : SPSS6510             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS6510.fmb (Oracle Forms 12c, Designer module SPSS6510) - exit permits of empty containers:
--               the permit EXIT_CNTNR_PERMITS (single record, insert / update / delete, number from PRE-INSERT in the
--               fiscal year) on an export manifest / BL, and its containers EXIT_CNTNR_DETAILS (9 rows, insert / update /
--               delete). Choosing the BL fills the containers of the BL (PU CALL_LOV_BL_SEQ). The side menu (PU EXEC_FUNS)
--               moves the permit through its states (CD_TRNFR2REVIEW, CD_REJECT, CD_ACCEPT, CD_CANCEL ACCEPTANCE) and
--               prints it (CD_PRINT = report SPSS6610).
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS, built from f345)
--               page 6510 (Form region EXIT_CNTNR_PERMITS i/u/d + editable Interactive Grid EXIT_CNTNR_DETAILS),
--               search page 651001 (query on entry of the form)
-- Author      : Claude Code
-- Created     : 2026-12-08
-- Version     : 002
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> f345 HELPERS -> BLOCK EXIT_CNTNR_PERMITS -> BLOCK EXIT_CNTNR_DETAILS -> FUNCTIONS
--               (docs/f345_reference_standard.md §10). No session-state reads: every value comes in as a parameter.
--               The open permit is P0_PAGE_PK (ROWID of EXIT_CNTNR_PERMITS), a container row ROW_ID (ROWID of
--               EXIT_CNTNR_DETAILS).
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P6510_<ITEM> -> P_<ITEM>; grid columns keep their names.
--               Inside SQL a parameter is qualified with its member name.
-- Dates       : PERMIT_DT, MFST_DT, DPTR_DT, ENTRY_DT are Hijri dates shown as text in FORMS_APX.HIJRI_DATE_FORMAT.
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no qualified expressions (18c); no BOOLEAN in SQL;
--               no COMMIT / ROLLBACK (the page commits).
-- Owner       : LIB_APX_USR; public synonym SPSS6510 + EXECUTE grants at the end of this file.
-- Status      : NOT COMPILED. Needs SELECT on SD_PORTS, SHPG_AGNTS, VSSL_MFSTS, CNTNR_TYPES, SC_SYSTEM_OBJECTS,
--               SC_PORT_SETTING, APEX_APPLICATION_PAGES; SELECT, INSERT, UPDATE, DELETE on EXIT_CNTNR_PERMITS,
--               EXIT_CNTNR_DETAILS; SELECT, UPDATE on VSSL_BLS, VSSL_CNTNRS; SELECT on VSSL_BL_ITEMS; EXECUTE on
--               REVENUE, GNRL, SEA_SHPMT, FORMS_APX, UTL_URL.
-- History     : 2026-12-08 Claude Code 001 Initial migration (steps 02 - 04)
--               2026-12-10 Claude Code 002 CD_PRINT: report SPSS6610 converted (SPSS6610_ARD); date sent as
--                          'YYYY-MM-MI', report number FORMS_APX.REPORT_NUMBER. Previous version: rollback/SPSS6510/v001/
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS6510 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '002';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '002';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '002';

   FUNCTION PKG_VERSION
      RETURN VARCHAR2;

   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS6510';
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
    -- f345 HELPERS
    -- =========================================================================
    -- Source: f345 P0_PAGE_PK (key = ROWID of EXIT_CNTNR_PERMITS; URL-safe ROWID of the search page 651001)
    -- APEX  : Process "P0_PAGE_PK CHECK" (Before Header)
    PROCEDURE P0_PAGE_PK_CHECK (P_PAGE_PK IN OUT VARCHAR2);

    -- =========================================================================
    -- BLOCK EXIT_CNTNR_PERMITS  (exit permit, single record)
    -- =========================================================================
    -- Source: EXIT_CNTNR_PERMITS.WHEN-CREATE-RECORD (PERMIT_DT := HIJDATE.CUR_HIJ_DATE; PORT_CD / PORT_NAME of
    --         :PARAMETER.P_CURR_PORT_CD) + FORM.WHEN-NEW-FORM-INSTANCE (the same port)
    -- APEX  : Process "WHEN-CREATE-RECORD" (Before Header, no permit open)
    PROCEDURE WHEN_CREATE_RECORD (P_CURR_PORT_CD IN     NUMBER,
                                  P_PORT_CD         OUT NUMBER,
                                  P_PORT_NAME       OUT VARCHAR2,
                                  P_PERMIT_DT       OUT VARCHAR2);

    -- Source: EXIT_CNTNR_PERMITS.POST-QUERY (BL description, port name, agent name, departure date and vessel)
    -- APEX  : Process "POST-QUERY" (Before Header, permit open)
    PROCEDURE POST_QUERY (P_PAGE_PK            IN     VARCHAR2,
                          P_PORT_NAME             OUT VARCHAR2,
                          P_SHPG_AGNT_NAME        OUT VARCHAR2,
                          P_SHIP_NAME             OUT VARCHAR2,
                          P_DPTR_DT               OUT VARCHAR2,
                          P_BL_SHPMT_GNRL_DESC    OUT VARCHAR2);

    -- Source: EXIT_CNTNR_PERMITS.POST-QUERY (SELECT PORT_NAME ... NO_DATA_FOUND) - the port must exist
    -- APEX  : Validation "PORT_CD VALIDATION"
    FUNCTION PORT_CD_VALIDATION (P_PORT_CD IN NUMBER)
       RETURN VARCHAR2;

    -- Source: EXIT_CNTNR_PERMITS.SHPG_AGNT_NBR.WHEN-VALIDATE-ITEM (SELECT AGNT_ARBC_NAME ... NO_DATA_FOUND); the name
    --         is the Additional Output of the Popup LOV
    -- APEX  : Validation "SHPG_AGNT_NBR VALIDATION"
    FUNCTION SHPG_AGNT_NBR_VALIDATION (P_SHPG_AGNT_NBR IN NUMBER)
       RETURN VARCHAR2;

    -- Source: EXIT_CNTNR_PERMITS.MFST_NBR.WHEN-VALIDATE-ITEM (CGFK$CHK_EXIT_CNTNR_PERMITS_EC) + KEY-NEXT-ITEM
    --         (no manifest of the port / type -> 18-570)
    -- APEX  : Validation "MFST_NBR VALIDATION" + DA "MFST_NBR WHEN-VALIDATE-ITEM"
    FUNCTION MFST_NBR_VALIDATION (P_PORT_CD   IN NUMBER,
                                  P_MFST_TYPE IN NUMBER,
                                  P_MFST_NBR  IN NUMBER,
                                  P_MFST_DT   IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: EXIT_CNTNR_PERMITS.PRE-INSERT (PERMIT_NBR := MAX + 1 in the fiscal year of REVENUE.GET_FISCAL_YEAR_START)
    -- APEX  : Process "EXIT_CNTNR_PERMITS PRE-INSERT" (request CREATE)
    PROCEDURE PRE_INSERT (P_PAGE_PK    IN     VARCHAR2,
                          P_PERMIT_NBR    OUT NUMBER);

    -- Source: EXIT_CNTNR_PERMITS.KEY-DELREC + CGRI$CHK_EXIT_CNTNR_PERMITS (no delete while containers exist)
    -- APEX  : Process "EXIT_CNTNR_PERMITS PRE-DELETE" (request DELETE)
    PROCEDURE PRE_DELETE (P_PAGE_PK IN VARCHAR2);

    -- Source: f345 key of the inserted permit (the record stays current after COMMIT_FORM)
    -- APEX  : Process "P0_PAGE_PK" (After Submit, request CREATE)
    FUNCTION PERMIT_PAGE_PK (P_PORT_CD    IN NUMBER,
                             P_PERMIT_NBR IN NUMBER,
                             P_PERMIT_DT  IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: PU CALL_LOV_BL_SEQ (after the BL is chosen: alert 'عدد الحاويات بالبوليصة' + the containers of the BL
    --         written into the rows of EXIT_CNTNR_DETAILS) - spec D3: the containers of the BL that are not in the
    --         permit yet are inserted after the save; P_MESSAGE = the Forms alert text
    -- APEX  : Process "BL_SEQ CONTAINERS" (After Submit, CREATE / SAVE when BL_SEQ changed)
    PROCEDURE BL_SEQ_CONTAINERS (P_PAGE_PK IN     VARCHAR2,
                                 P_MESSAGE    OUT VARCHAR2);

    -- =========================================================================
    -- BLOCK EXIT_CNTNR_DETAILS  (containers of the permit, 9 rows)
    -- =========================================================================
    -- Source: EXIT_CNTNR_DETAILS.CNTNR_MRK.WHEN-VALIDATE-ITEM (4 letters, a blank, at least 4 digits)
    -- APEX  : Grid validation "EXIT_CNTNR_DETAILS CNTNR_MRK VALIDATION"
    FUNCTION CNTNR_MRK_VALIDATION (CNTNR_MRK IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: EXIT_CNTNR_DETAILS.ON-ERROR CD_CNTT_FK (ORA-02291) / CNTNR_TYPE.KEY-NEXT-ITEM lookup
    -- APEX  : Grid validation "EXIT_CNTNR_DETAILS CNTNR_TYPE_CD VALIDATION"
    FUNCTION CNTNR_TYPE_CD_VALIDATION (CNTNR_TYPE_CD IN NUMBER)
       RETURN VARCHAR2;

    -- Source: EXIT_CNTNR_DETAILS.ENTRY_DT.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE)
    -- APEX  : Grid validation "EXIT_CNTNR_DETAILS ENTRY_DT VALIDATION"
    FUNCTION ENTRY_DT_VALIDATION (ENTRY_DT IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: block EXIT_CNTNR_DETAILS DML + PRE-INSERT (PRCSD_ITEM_SEQ := MAX + 1 of the permit)
    -- APEX  : Interactive Grid "EXIT_CNTNR_DETAILS - Save Interactive Grid Data" (PL/SQL code, one call per row)
    PROCEDURE EXIT_CNTNR_DETAILS_SAVE_ROW (APEX$ROW_STATUS IN VARCHAR2,
                                           ROW_ID          IN VARCHAR2,
                                           P_PAGE_PK       IN VARCHAR2,
                                           CNTNR_MRK       IN VARCHAR2,
                                           CNTNR_TYPE_CD   IN NUMBER,
                                           OUT_CNTNR_SEQ   IN NUMBER,
                                           ENTRY_PORT_CD   IN NUMBER,
                                           ENTRY_DT        IN VARCHAR2);

    -- =========================================================================
    -- FUNCTIONS (side menu: PU ADJ_FUNS / EXEC_FUNS, TMPLT EXECUTE_FUNCTION)
    -- =========================================================================
    -- Source: PU ADJ_FUNS (functions by STA_CD; CD_PRINT with a permit number)
    -- APEX  : Process "ADJ_FUNS" (Before Header) -> P6510_ADJ_FUNS (allow-list of the f345 Page Functions list)
    FUNCTION ADJ_FUNS (P_PAGE_PK IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: TMPLT EXECUTE_FUNCTION (function enabled); PU EXEC_FUNS has no confirm (P_CONFIRM_TEXT stays NULL)
    -- APEX  : DA "<code> EXECUTE-FUNCTION" (FOS) -> P6510_CONFIRM_TEXT
    PROCEDURE CHECK_FUNCTION (FUNCTION_CODE  IN     VARCHAR2,
                              P_PAGE_PK      IN     VARCHAR2,
                              P_CONFIRM_TEXT    OUT VARCHAR2);

    -- Source: TMPLT EXECUTE_FUNCTION: EXEC_FUNS of a data function (page submit), PU CALL_REP of CD_PRINT (report
    --         SPSS6610, P_PORT_CD / P_PERMIT_NBR / P_PERMIT_DT)
    -- APEX  : DA "FUNCTION CONFIRMED" (FOS) -> P6510_CALL_URL / P6510_CALL_TARGET (SUBMIT / _blank / NONE)
    PROCEDURE CALL_FUNCTION (FUNCTION_CODE  IN     VARCHAR2,
                             P_PAGE_PK      IN     VARCHAR2,
                             P_MODULE_ID    IN     NUMBER,
                             P_CURR_PORT_CD IN     NUMBER,
                             P_CALL_URL        OUT VARCHAR2,
                             P_CALL_TARGET     OUT VARCHAR2);

    -- Source: PU EXEC_FUNS (CD_TRNFR2REVIEW -> STA_CD 2, CD_REJECT -> 3, CD_ACCEPT -> container count check, BLs
    --         BL_STA_CD 42, containers CNTNR_STA_CD 1, SEA_SHPMT.CNTNR_MOVMENT when CNTNR_MOVMENT_DM364 = 1, STA_CD 4;
    --         CD_CANCEL ACCEPTANCE -> 2; COMMIT = the page commit)
    -- APEX  : Process "EXECUTE-FUNCTION" (After Submit, request EXECUTE_FUNCTION)
    PROCEDURE EXEC_FUNS (FUNCTION_CODE IN     VARCHAR2,
                         P_PAGE_PK     IN     VARCHAR2,
                         P_MESSAGE        OUT VARCHAR2);

    -- =========================================================================
    -- UI LOGIC (comments only, see the body)
    -- =========================================================================
END SPSS6510;
/
SHOW ERRORS

CREATE OR REPLACE PUBLIC SYNONYM SPSS6510 FOR LIB_APX_USR.SPSS6510;
GRANT EXECUTE ON LIB_APX_USR.SPSS6510 TO LIB_USR;
GRANT EXECUTE ON LIB_APX_USR.SPSS6510 TO SECURITY_DEFAULT;
GRANT EXECUTE ON LIB_APX_USR.SPSS6510 TO SECURITY_PROD;
GRANT EXECUTE ON LIB_APX_USR.SPSS6510 TO CUSTOMS;
