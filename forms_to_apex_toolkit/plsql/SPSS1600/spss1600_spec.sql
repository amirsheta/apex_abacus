-- =============================================================================
-- Package     : SPSS1600             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS1600.fmb (Oracle Forms 12c, module SPSS1600, "Maintain Data of Bonded Area Buildings and
--               Warehouses") - "صيانة بيانات مباني ومستودعات منطقة الإيداع" (tables BA_BUILDINGS, BA_WAREHOUSES)
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS, built from f345)
--               main page 1600 (SPSS1600: Form region BA_BUILDINGS + editable grid BA_WAREHOUSES),
--               search page 160001 (SPSS1600_SEARCH)
-- Author      : Claude Code
-- Created     : 2026-11-29
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> f345 HELPERS -> BLOCK BA_BUILDINGS (master: query, record, items, DML)
--               -> BLOCK BA_WAREHOUSES (detail: items, DML, grid row save) (docs/f345_reference_standard.md §10).
--               No UI state, no session-state reads.
-- Parameters  : no I_ / IO_ / O_ prefix. A parameter carrying the page item P1600_<ITEM> is named P_<ITEM>
--               (P_BLDG_CD => :P1600_BLDG_CD, P_PAGE_PK => :P0_PAGE_PK); grid columns and application items keep
--               their names (WHSE_CD => :WHSE_CD, SSO_APP_USER => :SSO_APP_USER). Inside SQL a parameter is
--               qualified with its member name (PRE_QUERY.P_BLDG_CD). Common helpers (FORM_TRIGGER_FAILURE,
--               ROWID_FROM_URL, ARABIC_MESSAGE) are in FORMS_APX (version 004).
-- Messages    : Des$Form_errors.MSGGETTEXT texts as the library CIC_AMSG shows them (Des$Message.mess_list, Arabic;
--               scripts/cic_amsg.py), not the English Designer default.
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no qualified expressions (18c); no COMMIT / ROLLBACK
--               (the page commits, logic extraction #6).
-- Owner       : LIB_APX_USR; public synonym SPSS1600 + EXECUTE grants at the end of this file.
-- Status      : NOT COMPILED. Needs SELECT on BA_BUILDINGS, BA_OWNERSHIPS, IMPORTERS, SD_PORTS,
--               SELECT / INSERT / UPDATE / DELETE on BA_WAREHOUSES, EXECUTE on ACTIVITY_DB.
-- History     : 2026-11-29 Claude Code 001 Initial migration (step 02)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS1600 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';

   FUNCTION PKG_VERSION
      RETURN VARCHAR2;

   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS1600';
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
    -- APEX  : Process "P0_PAGE_PK CHECK" (Before Header). P0_PAGE_PK holds the ROWID of the BA_BUILDINGS row
    --         (URL-safe from the search page 160001, restored by FORMS_APX.ROWID_FROM_URL); a key that is not a
    --         BA_BUILDINGS row is dropped. The block has no WHERE clause.
    PROCEDURE P0_PAGE_PK_CHECK (P_PAGE_PK IN OUT VARCHAR2);

    -- =========================================================================
    -- BLOCK BA_BUILDINGS  (master, single record; insert, update of BLDG_NAME / BLDG_RMRKS, delete)
    -- =========================================================================
    -- ------------------------------------------------------------------ query
    -- Source: BA_BUILDINGS.PRE-QUERY + BLDG_CD.WHEN-VALIDATE-ITEM + BLDG_NAME.WHEN-NEW-ITEM-INSTANCE
    --         (:GLOBAL.PORT_CD / BLDG_CD / Exec_Query_Now -> CLEAR_BLOCK + EXECUTE_QUERY)
    -- APEX  : Process "EXECUTE-QUERY" (After Submit, request EXECUTE_QUERY):
    --           :P0_PAGE_PK := SPSS1600.PRE_QUERY(P_PORT_CD => :P1600_PORT_CD, P_BLDG_CD => :P1600_BLDG_CD);
    --         Returns the ROWID of the building (NULL when there is none).
    FUNCTION PRE_QUERY (P_PORT_CD IN NUMBER,
                        P_BLDG_CD IN VARCHAR2) RETURN VARCHAR2;

    -- Source: BA_BUILDINGS.POST-QUERY (CGFK$QRY_BA_BUILDINGS_BB_SDP_F: L_SDP_PORT_NAME)
    -- APEX  : Process "POST-QUERY" (Before Header, after "Initialize form", when the record exists).
    PROCEDURE POST_QUERY (P_PORT_CD         IN     NUMBER,
                          P_L_SDP_PORT_NAME IN OUT VARCHAR2);

    -- ------------------------------------------------------------------ record
    -- Source: BA_BUILDINGS.WHEN-CREATE-RECORD (PORT_CD := P_CURR_PORT_CD, item disabled, port name)
    -- APEX  : Process "WHEN-CREATE-RECORD" (Before Header, new record).
    PROCEDURE WHEN_CREATE_RECORD (P_CURR_PORT_CD    IN     NUMBER,
                                  P_PORT_CD         IN OUT NUMBER,
                                  P_L_SDP_PORT_NAME IN OUT VARCHAR2);

    -- ------------------------------------------------------------------ items
    -- Source: BA_BUILDINGS.BLDG_CD.WHEN-VALIDATE-ITEM + BA_BUILDINGS.BLDG_NAME.WHEN-NEW-ITEM-INSTANCE (COUNT(*))
    -- APEX  : DA "BLDG_CD WHEN-VALIDATE-ITEM" (FOS): P_BLDG_EXISTS = 'Y' when the building exists in the port,
    --         then the native Submit EXECUTE_QUERY runs (client condition P1600_BLDG_EXISTS = 'Y'); 'N' keeps the
    --         new record.
    PROCEDURE BLDG_CD_WHEN_VALIDATE_ITEM (P_PORT_CD     IN     NUMBER,
                                          P_BLDG_CD     IN     VARCHAR2,
                                          P_BLDG_EXISTS IN OUT VARCHAR2);

    -- ------------------------------------------------------------------ DML
    -- Source: BA_BUILDINGS.PRE-INSERT (ACTIVITY.ADD_ACTIVITY(18, 17, 1, PORT_CD!BLDG_CD))
    -- APEX  : Process "PRE-INSERT" (After Submit, request CREATE, before "Process form").
    PROCEDURE PRE_INSERT (P_PORT_CD        IN NUMBER,
                          P_BLDG_CD        IN VARCHAR2,
                          P_CURR_PORT_CD   IN NUMBER,
                          SSO_APP_USER     IN VARCHAR2,
                          P_GLOBAL_V_WS_ID IN VARCHAR2);

    -- Source: BA_BUILDINGS.PRE-UPDATE (ACTIVITY.ADD_ACTIVITY(18, 17, 2, PORT_CD!BLDG_CD))
    -- APEX  : Process "PRE-UPDATE" (After Submit, request SAVE). Forms fires it only for a changed building:
    --         the activity is logged only when BLDG_NAME or BLDG_RMRKS differ from the stored row (a SAVE of the
    --         warehouse grid alone does not log a building update).
    PROCEDURE PRE_UPDATE (P_PORT_CD        IN NUMBER,
                          P_BLDG_CD        IN VARCHAR2,
                          P_BLDG_NAME      IN VARCHAR2,
                          P_BLDG_RMRKS     IN VARCHAR2,
                          P_CURR_PORT_CD   IN NUMBER,
                          SSO_APP_USER     IN VARCHAR2,
                          P_GLOBAL_V_WS_ID IN VARCHAR2);

    -- Source: BA_BUILDINGS.KEY-DELREC (CGRI$CHK_BA_BUILDINGS) + BA_BUILDINGS.PRE-DELETE (activity 3)
    -- APEX  : Process "PRE-DELETE" (After Submit, request DELETE, before "Process form - DELETE"). Raises the
    --         CIC_AMSG text 5 when the building has warehouses (BA_WAREHOUSES, FK BW_BB_FK).
    PROCEDURE PRE_DELETE (P_PORT_CD        IN NUMBER,
                          P_BLDG_CD        IN VARCHAR2,
                          P_CURR_PORT_CD   IN NUMBER,
                          SSO_APP_USER     IN VARCHAR2,
                          P_GLOBAL_V_WS_ID IN VARCHAR2);

    -- =========================================================================
    -- BLOCK BA_WAREHOUSES  (detail of BA_BUILDINGS, relation CGFK$BW_BB_FK, 5 rows shown; insert, update of
    --                       WHSE_NAME / IMPR_NBR / WHSE_RMRKS, delete)
    -- =========================================================================
    -- ------------------------------------------------------------------ items
    -- Source: BA_WAREHOUSES.WHSE_CD.WHEN-VALIDATE-ITEM (CGUV$CHK_BW_PK: the code exists in the port)
    -- APEX  : DA "BA_WAREHOUSES WHSE_CD WHEN-VALIDATE-ITEM" (FOS FORMS_APX.CHECK_ERROR) + validation
    --         "BA_WAREHOUSES WHSE_CD VALIDATION" (new rows). Returns the error text or NULL.
    FUNCTION WHSE_CD_VALIDATION (PORT_CD IN NUMBER,
                                 WHSE_CD IN VARCHAR2) RETURN VARCHAR2;

    -- Source: BA_WAREHOUSES.IMPR_NBR.WHEN-VALIDATE-ITEM (CGFK$CHK_BA_WAREHOUSES_BW_IMP_: importer of the port)
    -- APEX  : DA "BA_WAREHOUSES IMPR_NBR WHEN-VALIDATE-ITEM" (2nd FOS action) + validation
    --         "BA_WAREHOUSES IMPR_NBR VALIDATION" (new / changed rows). Returns the error text or NULL.
    FUNCTION IMPR_NBR_VALIDATION (PORT_CD  IN NUMBER,
                                  IMPR_NBR IN NUMBER) RETURN VARCHAR2;

    -- Source: BA_WAREHOUSES.IMPR_NBR.WHEN-VALIDATE-ITEM (L_IMP_ARBC_IMPR_NAME2; CGFK$WVI_CLR_DEPS_OVF)
    --         IMPR_NBR_WHEN_VALIDATE_ITEM
    -- APEX  : DA "BA_WAREHOUSES IMPR_NBR WHEN-VALIDATE-ITEM" (1st FOS action, returns L_IMP_ARBC_IMPR_NAME2).
    PROCEDURE IMPR_NBR_WHEN_VALIDATE_ITEM (PORT_CD               IN     NUMBER,
                                           IMPR_NBR              IN     NUMBER,
                                           L_IMP_ARBC_IMPR_NAME2 IN OUT VARCHAR2);

    -- ------------------------------------------------------------------ DML
    -- Source: BA_WAREHOUSES.PRE-INSERT (activity (18, 18, 1, PORT_CD!WHSE_CD); CGSP$DERIVE_BA_WAREHOUSES_WHSE:
    --         WHSE_NBR = MAX + 1 in the building)
    PROCEDURE BA_WAREHOUSES_PRE_INSERT (PORT_CD          IN     NUMBER,
                                        BLDG_CD          IN     VARCHAR2,
                                        WHSE_CD          IN     VARCHAR2,
                                        P_CURR_PORT_CD   IN     NUMBER,
                                        SSO_APP_USER     IN     VARCHAR2,
                                        P_GLOBAL_V_WS_ID IN     VARCHAR2,
                                        WHSE_NBR         IN OUT NUMBER);

    -- Source: BA_WAREHOUSES.PRE-UPDATE (activity (18, 18, 2, PORT_CD!WHSE_CD))
    PROCEDURE BA_WAREHOUSES_PRE_UPDATE (PORT_CD          IN NUMBER,
                                        WHSE_CD          IN VARCHAR2,
                                        P_CURR_PORT_CD   IN NUMBER,
                                        SSO_APP_USER     IN VARCHAR2,
                                        P_GLOBAL_V_WS_ID IN VARCHAR2);

    -- Source: BA_WAREHOUSES.KEY-DELREC (CGRI$CHK_BA_WAREHOUSES: ownerships) + BA_WAREHOUSES.PRE-DELETE (activity 3)
    PROCEDURE BA_WAREHOUSES_PRE_DELETE (PORT_CD          IN NUMBER,
                                        WHSE_CD          IN VARCHAR2,
                                        P_CURR_PORT_CD   IN NUMBER,
                                        SSO_APP_USER     IN VARCHAR2,
                                        P_GLOBAL_V_WS_ID IN VARCHAR2);

    -- Source: block BA_WAREHOUSES row DML in Forms order (PRE-<op> trigger, then INSERT / UPDATE / DELETE)
    -- APEX  : Process "BA_WAREHOUSES - Save Interactive Grid Data" (IG DML, Target Type PL/SQL Code, request SAVE):
    --           SPSS1600.BA_WAREHOUSES_SAVE_ROW(APEX$ROW_STATUS => :APEX$ROW_STATUS, ROW_ID => :ROW_ID, ...);
    --         ROW_ID = ROWIDTOCHAR of the row and WHSE_NBR are returned for a new row. WHSE_CD, PORT_CD, BLDG_CD
    --         are not updatable (Update Allowed = false / column usage SEL INS).
    PROCEDURE BA_WAREHOUSES_SAVE_ROW (APEX$ROW_STATUS  IN     VARCHAR2,
                                      ROW_ID           IN OUT VARCHAR2,
                                      PORT_CD          IN     NUMBER,
                                      BLDG_CD          IN     VARCHAR2,
                                      WHSE_CD          IN     VARCHAR2,
                                      WHSE_NAME        IN     VARCHAR2,
                                      IMPR_NBR         IN     NUMBER,
                                      WHSE_RMRKS       IN     VARCHAR2,
                                      P_CURR_PORT_CD   IN     NUMBER,
                                      SSO_APP_USER     IN     VARCHAR2,
                                      P_GLOBAL_V_WS_ID IN     VARCHAR2,
                                      WHSE_NBR         IN OUT NUMBER);

    -- =========================================================================
    -- Forms objects without a member (spec §14 / logic extraction §2)
    -- =========================================================================
    -- BA_BUILDINGS.ON-ERROR, BA_WAREHOUSES.ON-ERROR, PU CGTE$CHECK_CONSTRAINT_VIO -> Text Messages BB_PK, BW_PK,
    --   BW_BW_UK_UK, BW_IMP_FK, BW_BB_FK, BOW_BW_FK
    -- BA_WAREHOUSES.POST-QUERY (CGFK$QRY_BA_WAREHOUSES_BW_IMP_) -> outer join of the grid SQL (L_IMP_ARBC_IMPR_NAME2)
    -- BA_BUILDINGS.PORT_CD.WHEN-VALIDATE-ITEM, PORT_CD2, LOV CGFK$BA_BUILDINGS_PORT_CD -> unreachable (PORT_CD disabled)
    -- BA_WAREHOUSES.PORT_CD.WHEN-VALIDATE-ITEM, CGFK$CLR_FK_ON_INS / _ON_UPD, PU CGSF$CLRLU_BA_WAREHOUSES_BW_IM ->
    --   never run (PORT_CD is always set: CopyValueFrom BA_BUILDINGS.PORT_CD)
    -- PU CGUV$CHK_BW_BW_UK_UK, CGFK$CHK_BA_WAREHOUSES_BW_BB_F -> never called (constraint texts BW_BW_UK_UK, BW_BB_FK)
    -- PU LOV_IMPR (LOV form LOV_IMPR) -> Popup LOV column IMPR_NBR on the shared LOV LOV_IMPR
    -- PU KEY_CONTROL (role rights insert / update / delete) -> f345 application privileges (spec §13)
    -- KEY-LISTVAL checks, KEY-HELP, KEY-NEXT-ITEM, CGBS$ block synchronisation, EDI_MSG timer -> dropped
    -- PU EXEC_FUNS, ADJ_FUNS -> empty in Forms (NULL;): no member

END SPSS1600;
/
SHOW ERRORS

-- -----------------------------------------------------------------------------
-- Synonym and grants (run as a user allowed to create public synonyms / grant on LIB_APX_USR)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PUBLIC SYNONYM SPSS1600 FOR LIB_APX_USR.SPSS1600;

GRANT EXECUTE ON LIB_APX_USR.SPSS1600 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS1600 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS1600 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS1600 TO CUSTOMS;
