-- =============================================================================
-- Package     : SPSS7507             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS7507.fmb (Oracle Forms 12c, Designer module) - manual inspection reasons of a container
--               (شاشة إدخال أسباب الفحص اليدوي), opened by SPSS7504 PU OPEN_MANUAL_INSP_REASONS / _EXP (CALL_FORM
--               no_hide, P_PRIVILIGE_FLAG 1 = entry, 2 = query): control block CNTNR_INFO + block CNTNR_INSPECT_RSNS.
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS, built from f345), page 7507
--               (modal dialog): header region CNTNR_INFO + editable Interactive Grid CNTNR_INSPECT_RSNS.
-- Author      : Claude Code
-- Created     : 2026-12-09
-- Version     : 001
-- Purpose     : Business logic of the form: VERSION -> FORM LEVEL -> BLOCK CNTNR_INSPECT_RSNS. No UI state.
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P7507_<ITEM> -> P_<ITEM>; qualified with the member name in SQL.
-- Rules       : identifiers <= 30 bytes; no qualified expressions; no BOOLEAN in SQL; no COMMIT / ROLLBACK.
-- Owner       : LIB_APX_USR; public synonym SPSS7507 + EXECUTE grants at the end of this file.
-- Status      : NOT COMPILED. Needs SELECT on VSSL_CNTNRS, DECLARATIONS, DCLTN_EXPLAIN,
--               DCLTN_EXPLAIN_ACTION, MANUAL_INSPCT_RESONS, MANUAL_INSP_SUB_RSNS; SELECT / INSERT / UPDATE / DELETE on
--               CNTNR_INSPECT_RSNS; EXECUTE on FORMS_APX and LIB_USR.GNRL.
-- History     : 2026-12-09 Claude Code 001 Initial migration (steps 02 - 04)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS7507 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';

   FUNCTION PKG_VERSION
      RETURN VARCHAR2;

   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS7507';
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
    -- FORM LEVEL
    -- =========================================================================
    -- Source: FORM.WHEN-NEW-FORM-INSTANCE (PU CHK_DCLTN_EXPLAIN: reason added automatically for the special department
    --         of the declaration explanation, action 3) - the caller parameters P_PORT_CD / P_MFST_TYPE / P_MFST_NBR /
    --         P_MFST_DT / P_CNTNR_SEQ = the URL-safe ROWID of VSSL_CNTNRS (spec D1).
    -- APEX  : Process "PARAMETERS ENTRY" (Before Header, caller ROWID sent) -> P7507_CNTNR_ROW_ID (NULL = no container)
    FUNCTION PARAMETERS_ENTRY (P_CNTNR_ROW_ID  IN VARCHAR2,
                               P_DCLTN_PORT_CD IN NUMBER,
                               P_DCLTN_ISN     IN NUMBER,
                               P_CURR_PORT_CD  IN NUMBER)
       RETURN VARCHAR2;

    -- Source: FORM.WHEN-NEW-FORM-INSTANCE (:CNTNR_INFO.* := :PARAMETER.P_CNTNR_MRK / P_DCLTN_NBR / P_DCLTN_DT)
    -- APEX  : Process "CNTNR_INFO" (Before Header, container known) - read from VSSL_CNTNRS / DECLARATIONS (spec D1)
    PROCEDURE CONTAINER_INFO (P_CNTNR_ROW_ID  IN     VARCHAR2,
                              P_DCLTN_PORT_CD IN     NUMBER,
                              P_DCLTN_ISN     IN     NUMBER,
                              P_CNTNR_MRK        OUT VARCHAR2,
                              P_DCLTN_NBR        OUT VARCHAR2,
                              P_DCLTN_DT         OUT VARCHAR2);

    -- =========================================================================
    -- BLOCK CNTNR_INSPECT_RSNS
    -- =========================================================================
    -- Source: CNTNR_INSPECT_RSNS.RESON_CD.WHEN-VALIDATE-ITEM (STATUS 0 / unknown code / empty code)
    -- APEX  : grid validation "CNTNR_INSPECT_RSNS RESON_CD VALIDATION" (rows C / U); NULL = valid
    FUNCTION RESON_CD_VALIDATION (RESON_CD IN NUMBER)
       RETURN VARCHAR2;

    -- Source: CNTNR_INSPECT_RSNS.WHEN-VALIDATE-RECORD + PU CHK_PRE_COMMIT (PRE-INSERT / PRE-UPDATE / FORM.PRE-COMMIT)
    -- APEX  : grid validation "CNTNR_INSPECT_RSNS RECORD VALIDATION" (rows C / U); NULL = valid
    FUNCTION RECORD_VALIDATION (RESON_CD     IN NUMBER,
                                SUB_RESON_CD IN NUMBER,
                                RESON_RMRKS  IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: block CNTNR_INSPECT_RSNS DML: PRE-INSERT (INSP_RSN_SEQ, declaration keys), PRE-DELETE (automatic reason),
    --         WHEN-NEW-FORM-INSTANCE P_PRIVILIGE_FLAG (1 = insert / update / delete, else query only)
    -- APEX  : Interactive Grid - Automatic Row Processing (DML), Target Type PL/SQL Code
    PROCEDURE CNTNR_INSPECT_RSNS_SAVE_ROW (APEX$ROW_STATUS  IN VARCHAR2,
                                           ROW_ID           IN VARCHAR2,
                                           P_CNTNR_ROW_ID   IN VARCHAR2,
                                           P_DCLTN_PORT_CD  IN NUMBER,
                                           P_DCLTN_ISN      IN NUMBER,
                                           P_PRIVILIGE_FLAG IN NUMBER,
                                           P_CURR_PORT_CD   IN NUMBER,
                                           RESON_CD         IN NUMBER,
                                           SUB_RESON_CD     IN NUMBER,
                                           RESON_RMRKS      IN VARCHAR2);
END SPSS7507;
/
SHOW ERRORS

CREATE OR REPLACE PUBLIC SYNONYM SPSS7507 FOR LIB_APX_USR.SPSS7507;
GRANT EXECUTE ON LIB_APX_USR.SPSS7507 TO LIB_USR;
GRANT EXECUTE ON LIB_APX_USR.SPSS7507 TO SECURITY_DEFAULT;
GRANT EXECUTE ON LIB_APX_USR.SPSS7507 TO SECURITY_PROD;
GRANT EXECUTE ON LIB_APX_USR.SPSS7507 TO CUSTOMS;
