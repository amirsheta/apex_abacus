-- =============================================================================
-- Package     : SPSS7506             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS7506.fmb (Oracle Forms 12c, Designer module) - enlarged X-ray image of a container
--               (صورة الفحص بالأشعة), opened by SPSS7505 button SHOW_PIC (CALL_FORM no_hide): block XRAY_IMG_BLK on
--               XRAY_CNTNR_INSPCTS, query only; POST-QUERY SHOW_IMAGE reads the file XRAY_IMAGE_PATH.
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS, built from f345), page 7506
--               (modal dialog): query-only Form region XRAY_IMG_BLK (key ROWID from P7506_XRAY_ROW_ID) + Display
--               Image item P7506_XRAY_IMAGE.
-- Author      : Claude Code
-- Created     : 2026-12-09
-- Version     : 001
-- Purpose     : Business logic of the form: VERSION -> FORM LEVEL -> BLOCK XRAY_IMG_BLK. No UI state.
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P7506_<ITEM> -> P_<ITEM>; qualified with the member name in SQL.
-- Rules       : identifiers <= 30 bytes; no qualified expressions; no BOOLEAN in SQL; no COMMIT / ROLLBACK.
-- Owner       : LIB_APX_USR; public synonym SPSS7506 + EXECUTE grants at the end of this file.
-- Status      : NOT COMPILED. Needs SELECT on XRAY_CNTNR_INSPCTS, EXECUTE on FORMS_APX and LIB_USR.GNRL.
-- History     : 2026-12-09 Claude Code 001 Initial migration (steps 02 - 04)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS7506 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';

   FUNCTION PKG_VERSION
      RETURN VARCHAR2;

   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS7506';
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
    -- Source: FORM.WHEN-NEW-FORM-INSTANCE (EXECUTE_QUERY only when the caller sent the record; the caller parameters
    --         P_CURR_PORT_CD / P_MFST_TYPE / P_MFST_NBR / P_MFST_DT / P_CNTNR_SEQ = the URL-safe ROWID of the image
    --         record chosen in the SPSS7505 grid - spec D2)
    -- APEX  : Process "PARAMETERS ENTRY" (Before Header) -> P7506_ROW_ID (NULL = no record, empty page)
    FUNCTION PARAMETERS_ENTRY (P_XRAY_ROW_ID IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- BLOCK XRAY_IMG_BLK
    -- =========================================================================
    -- Source: XRAY_IMG_BLK.POST-QUERY -> PU SHOW_IMAGE (customs setting XRAY_IMAGE_PATH + record path; the image
    --         itself is read from the column XRAY_IMAGE - spec D1)
    -- APEX  : Process "POST-QUERY" (Before Header, P7506_ROW_ID given) -> P7506_IMAGE_MESSAGE (NULL = image shown)
    PROCEDURE POST_QUERY (P_ROW_ID          IN     VARCHAR2,
                          P_XRAY_IMAGE_PATH IN     VARCHAR2,
                          P_IMAGE_MESSAGE      OUT VARCHAR2);
END SPSS7506;
/
SHOW ERRORS

CREATE OR REPLACE PUBLIC SYNONYM SPSS7506 FOR LIB_APX_USR.SPSS7506;
GRANT EXECUTE ON LIB_APX_USR.SPSS7506 TO LIB_USR;
GRANT EXECUTE ON LIB_APX_USR.SPSS7506 TO SECURITY_DEFAULT;
GRANT EXECUTE ON LIB_APX_USR.SPSS7506 TO SECURITY_PROD;
GRANT EXECUTE ON LIB_APX_USR.SPSS7506 TO CUSTOMS;
