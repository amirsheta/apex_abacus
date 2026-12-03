-- =============================================================================
-- Package     : SPSS4121             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS4121.fmb (Oracle Forms 12c, Designer module SPSS4121) - actual quantities / weights of the items
--               of a bonded-area storage request: the query-only header BA_STRG_REQS (block WHERE = the caller
--               parameters P_PORT_CD / P_STRG_REQ_NBR / P_STRG_REQ_DT) and the multi-record block BA_STRG_REQ_ITEMS
--               (8 rows, update only: ACTL_QTY, PKGS_QTY_BALC, ACTL_WGT, PKGS_WGT_BALC)
-- Caller      : SPSS4120 function UPT_ITEMS_Q_WT (SPSS4120.CALL_FUNCTION -> page 4121 with P4121_MODULE_ID,
--               P4121_P_PORT_CD, P4121_P_STRG_REQ_NBR, P4121_P_STRG_REQ_DT)
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS, built from f345)
--               page 4121 (SPSS4121: header Form region + editable grid BA_STRG_REQ_ITEMS); no search page
-- Author      : Claude Code
-- Created     : 2026-12-02
-- Version     : 001 (2026-12-02) initial migration
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> f345 HELPERS / FORM LEVEL -> BLOCK BA_STRG_REQS -> BLOCK BA_STRG_REQ_ITEMS
--               (docs/f345_reference_standard.md §10). No UI state, no session-state reads: every value comes in as a
--               parameter. The open request is P0_PAGE_PK (ROWID of BA_STRG_REQS).
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P4121_<ITEM> -> P_<ITEM>, P4121_P_<X> -> P_<X>; IG columns keep
--               their names. Inside SQL a parameter is qualified with its member name.
-- Dates       : STRG_REQ_DT is a Hijri date (CGSO$HDATE_ARB); SPSS4120 passes it as FORMS_APX.HIJRI_TEXT (the Forms
--               caller passed TO_CHAR(STRG_REQ_DT) read back with to_date(..., 'mi-mm-yyyy')).
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no qualified expressions (18c); no BOOLEAN in SQL;
--               no COMMIT / ROLLBACK (the page commits).
-- Owner       : LIB_APX_USR; public synonym SPSS4121 + EXECUTE grants at the end of this file.
-- Status      : NOT COMPILED. Needs SELECT on BA_STRG_REQS, SD_PORTS; SELECT / UPDATE on BA_STRG_REQ_ITEMS.
-- History     : 2026-12-02 Claude Code 001 Initial migration (steps 02 - 04)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS4121 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';

   FUNCTION PKG_VERSION
      RETURN VARCHAR2;

   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS4121';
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
    -- FORM LEVEL / f345 HELPERS
    -- =========================================================================
    -- Source: FORM.WHEN-NEW-FORM-INSTANCE (EXECUTE_QUERY; GO_BLOCK('BA_STRG_REQ_ITEMS')) with the block WHERE of
    --         BA_STRG_REQS: PORT_CD = :PARAMETER.P_PORT_CD AND STRG_REQ_NBR = :PARAMETER.P_STRG_REQ_NBR AND
    --         STRG_REQ_DT = to_date(:PARAMETER.P_STRG_REQ_DT, 'mi-mm-yyyy').
    --         Returns the ROWID of the request (the new P0_PAGE_PK); NULL without parameters or without the request
    --         (Forms: the query finds no row) - so a P0_PAGE_PK left by another page is never used here.
    -- APEX  : Process "PARAMETERS ENTRY" (Before Header, page 4121).
    FUNCTION PARAMETERS_ENTRY (P_PORT_CD      IN NUMBER,
                               P_STRG_REQ_NBR IN NUMBER,
                               P_STRG_REQ_DT  IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- BLOCK BA_STRG_REQS  (header, query only: Insert / Update / Delete Allowed = false)
    -- =========================================================================
    -- Source: BA_STRG_REQS.POST-QUERY (CGFK$QRY_BA_STRG_REQS_BASR_SDP: port name; NO_DATA_FOUND -> 'رمز الجمرك غير صحيح'
    --         pushed without failure: the name stays empty).
    -- APEX  : Process "POST-QUERY" (Before Header, page 4121, request open).
    PROCEDURE POST_QUERY (P_PORT_CD         IN     NUMBER,
                          P_L_SDP_PORT_NAME    OUT VARCHAR2);

    -- Source: blocks BA_STRG_REQS / BA_STRG_REQ_ITEMS Insert Allowed = false (FRM-41050 / KEY-CREREC refused).
    -- APEX  : Process "PRE-INSERT" (After Submit, request CREATE): page 0 CREATE is refused.
    PROCEDURE PRE_INSERT;

    -- Source: blocks BA_STRG_REQS / BA_STRG_REQ_ITEMS Delete Allowed = false (FORM.KEY-DELREC, FRM-41049).
    -- APEX  : Process "PRE-DELETE" (After Submit, request DELETE): page 0 DELETE is refused.
    PROCEDURE PRE_DELETE;

    -- =========================================================================
    -- BLOCK BA_STRG_REQ_ITEMS  (multi record, update only)
    -- =========================================================================
    -- Source: items BA_STRG_REQ_ITEMS.ACTL_QTY / PKGS_QTY_BALC / ACTL_WGT / PKGS_WGT_BALC (CGSO$NUMBER_MR_MD, Required,
    --         LowestAllowedValue -999999999999.9999, HighestAllowedValue 999999999999.9999 = FRM-40209 / FRM-40212).
    -- APEX  : grid row validations "BA_STRG_REQ_ITEMS <column> VALIDATION". Return the error text (NULL = valid);
    --         an empty value is left to the REQUIRED validation.
    FUNCTION ACTL_QTY_VALIDATION (ACTL_QTY IN VARCHAR2)
       RETURN VARCHAR2;

    FUNCTION PKGS_QTY_BALC_VALIDATION (PKGS_QTY_BALC IN VARCHAR2)
       RETURN VARCHAR2;

    FUNCTION ACTL_WGT_VALIDATION (ACTL_WGT IN VARCHAR2)
       RETURN VARCHAR2;

    FUNCTION PKGS_WGT_BALC_VALIDATION (PKGS_WGT_BALC IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: block BA_STRG_REQ_ITEMS DML (Insert / Delete Allowed = false; Designer column usages UPD: ACTL_QTY,
    --         PKGS_QTY_BALC, ACTL_WGT, PKGS_WGT_BALC) = TOOLBAR.SAVE / FORM.KEY-F5 COMMIT.
    -- APEX  : Process "BA_STRG_REQ_ITEMS - Save Interactive Grid Data" (NATIVE_IG_DML, PL/SQL Code, request SAVE):
    --           SPSS4121.BA_STRG_REQ_ITEMS_SAVE_ROW(APEX$ROW_STATUS => :APEX$ROW_STATUS, ROW_ID => :ROW_ID, ...);
    PROCEDURE BA_STRG_REQ_ITEMS_SAVE_ROW (APEX$ROW_STATUS IN VARCHAR2,
                                          ROW_ID          IN VARCHAR2,
                                          P_PAGE_PK       IN VARCHAR2,
                                          ACTL_QTY        IN NUMBER,
                                          PKGS_QTY_BALC   IN NUMBER,
                                          ACTL_WGT        IN NUMBER,
                                          PKGS_WGT_BALC   IN NUMBER);

    -- =========================================================================
    -- UI LOGIC (comments only, see the body)
    -- =========================================================================
END SPSS4121;
/
SHOW ERRORS

CREATE OR REPLACE PUBLIC SYNONYM SPSS4121 FOR LIB_APX_USR.SPSS4121;
GRANT EXECUTE ON LIB_APX_USR.SPSS4121 TO LIB_USR;
GRANT EXECUTE ON LIB_APX_USR.SPSS4121 TO SECURITY_DEFAULT;
GRANT EXECUTE ON LIB_APX_USR.SPSS4121 TO SECURITY_PROD;
GRANT EXECUTE ON LIB_APX_USR.SPSS4121 TO CUSTOMS;
