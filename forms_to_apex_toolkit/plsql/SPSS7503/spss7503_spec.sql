-- =============================================================================
-- Package     : SPSS7503             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS7503.fmb (Oracle Forms 12c, Designer module SPSS7503_INPORTS) - X-ray work stations: the block
--               XRAY_CUSTOMS_STATIONS (10 rows, insert / update / delete; key PORT_CD + XRAY_WS_ID + CSTMS_WS_ID;
--               PORT_CD comes with XRAY_BUILDING_HOST from the LOV on XRAY_SYSTEMS_INFO). No side-menu function.
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS, built from f345)
--               page 7503 (Form region XRAY_CUSTOMS_STATIONS i/u/d, one record per page), search page 750301
-- Author      : Claude Code
-- Created     : 2026-12-09
-- Version     : 001
-- Purpose     : Business logic of the form: VERSION -> f345 HELPERS -> BLOCK XRAY_CUSTOMS_STATIONS
--               (docs/f345_reference_standard.md §10). No session-state reads: every value comes in as a parameter.
--               The open station is P0_PAGE_PK (ROWID of XRAY_CUSTOMS_STATIONS).
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P7503_<ITEM> -> P_<ITEM>. Inside SQL qualified with the member name.
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no BOOLEAN in SQL; no COMMIT / ROLLBACK (the page commits).
-- Owner       : LIB_APX_USR; public synonym SPSS7503 + EXECUTE grants at the end of this file.
-- Status      : NOT COMPILED. Needs SELECT on XRAY_SYSTEMS_INFO, XRAY_BILL_INSPCTS, XRAY_CNTNR_INSPCTS;
--               SELECT, INSERT, UPDATE, DELETE on XRAY_CUSTOMS_STATIONS; EXECUTE on FORMS_APX.
-- History     : 2026-12-09 Claude Code 001 Initial migration (steps 02 - 04)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS7503 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';

   FUNCTION PKG_VERSION
      RETURN VARCHAR2;

   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS7503';
   V_LAST_MODIFY_DT    VARCHAR2 (10) := '09-12-2026';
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
    -- Source: f345 P0_PAGE_PK (key = ROWID of XRAY_CUSTOMS_STATIONS; URL-safe ROWID of the search page 750301)
    -- APEX  : Process "P0_PAGE_PK CHECK" (Before Header)
    PROCEDURE P0_PAGE_PK_CHECK (P_PAGE_PK IN OUT VARCHAR2);

    -- Source: Forms keeps the inserted record current after COMMIT_FORM
    -- APEX  : Process "P0_PAGE_PK" (After Submit, request CREATE): ROWID of the inserted station
    FUNCTION STATION_PAGE_PK (P_PORT_CD      IN NUMBER,
                              P_XRAY_WS_ID   IN VARCHAR2,
                              P_CSTMS_WS_ID  IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- BLOCK XRAY_CUSTOMS_STATIONS
    -- =========================================================================
    -- Source: XRAY_BUILDING_HOST.WHEN-VALIDATE-ITEM (PU CGFK$CHK_XRAY_CUSTOMS_STATIONS) + PORT_CD Update Allowed = false
    -- APEX  : Validation "XRAY_BUILDING_HOST VALIDATION" (CREATE / SAVE); returns the error text or NULL
    FUNCTION XRAY_BUILDING_HOST_VALIDATION (P_PAGE_PK             IN VARCHAR2,
                                            P_XRAY_BUILDING_HOST  IN VARCHAR2,
                                            P_PORT_CD             IN NUMBER)
       RETURN VARCHAR2;

    -- Source: XRAY_CUSTOMS_STATIONS.KEY-DELREC (PU CGRI$CHK_XRAY_CUSTOMS_STATIONS, then DELETE_RECORD)
    -- APEX  : Process "PRE-DELETE" (After Submit, request DELETE, before "Process form")
    PROCEDURE PRE_DELETE (P_PAGE_PK IN VARCHAR2);

    -- =========================================================================
    -- Forms objects without a member
    -- =========================================================================
    -- XRAY_CUSTOMS_STATIONS.ON-ERROR, PU CGTE$CHECK_CONSTRAINT_VIO -> Text Messages XCS_PK, XRYCUSTOM_STN_USR_FK,
    --   CS_XR_SYS_INF_FK, XBI_XCST_FK, CINSPS_XCS_FK
    -- XRAY_BUILDING_HOST2.WHEN-BUTTON-PRESSED (LIST_VALUES) -> Popup LOV LOV_XRAY_BUILDING_HOSTS (LOV_APX 032)
    -- KEY-LISTVAL Designer guards, PU EXEC_FUNS / ADJ_FUNS (NULL), template units -> dropped
END SPSS7503;
/
SHOW ERRORS

CREATE OR REPLACE PUBLIC SYNONYM SPSS7503 FOR LIB_APX_USR.SPSS7503;
GRANT EXECUTE ON LIB_APX_USR.SPSS7503 TO LIB_USR;
GRANT EXECUTE ON LIB_APX_USR.SPSS7503 TO SECURITY_DEFAULT;
GRANT EXECUTE ON LIB_APX_USR.SPSS7503 TO SECURITY_PROD;
GRANT EXECUTE ON LIB_APX_USR.SPSS7503 TO CUSTOMS;
