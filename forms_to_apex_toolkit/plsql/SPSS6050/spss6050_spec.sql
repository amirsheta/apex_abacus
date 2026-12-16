-- =============================================================================
-- Package     : SPSS6050             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS6050.fmb (Oracle Forms 12c, Designer module MOD_3086368) - open / delivered BLs unloaded more
--               than 60 days ago: control block SD_PORTS (port of the user + CHOICE = BL kind), block VSSL_BLS
--               (query only, CHECK_BL tick) and the side-menu function CD10_BLS_REV (ticked BLs -> SPSS6100).
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS, built from f345), page 6050
--               (Static region SD_PORTS + editable Interactive Grid VSSL_BLS, CHECK_BL only).
-- Author      : Claude Code
-- Created     : 2026-12-16
-- Version     : 001
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P6050_<ITEM> -> P_<ITEM>; application items keep their names.
--               Inside SQL a parameter is qualified with its member name.
-- Rules       : identifiers <= 30 bytes; no BOOLEAN in SQL; no COMMIT / ROLLBACK (the page commits).
-- Owner       : LIB_APX_USR; public synonym SPSS6050 + EXECUTE grants at the end of this file.
-- Status      : NOT COMPILED. Needs SELECT on SD_PORTS, VSSL_BLS; EXECUTE on FORMS_APX, APEX_UTIL, APEX_PAGE,
--               APEX_COLLECTION.
-- History     : 2026-12-16 Claude Code 001 Initial migration
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS6050 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';

   FUNCTION PKG_VERSION
      RETURN VARCHAR2;

   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS6050';
   V_LAST_MODIFY_DT    VARCHAR2 (10) := '16-12-2026';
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
   -- BLOCK SD_PORTS
   -- =========================================================================
   -- Source: FORM.WHEN-NEW-FORM-INSTANCE / WHEN-WINDOW-ACTIVATED (:GLOBAL.BL_SEQ_ARRAY := '(' ... EXECUTE_QUERY):
   --         SD_PORTS of :PARAMETER.P_CURR_PORT_CD and no BL ticked
   PROCEDURE WHEN_NEW_FORM_INSTANCE (P_CURR_PORT_CD IN     NUMBER,
                                     P_PORT_CD         OUT NUMBER,
                                     P_PORT_NAME       OUT VARCHAR2);

   -- =========================================================================
   -- BLOCK VSSL_BLS
   -- =========================================================================
   -- Source: VSSL_BLS.CHECK_BL.WHEN-VALIDATE-ITEM (:GLOBAL.MFST_NBR / MFST_DT = manifest of the first ticked BL;
   --         :GLOBAL.BL_SEQ_ARRAY = the ticked BLs of that manifest) = collection SPSS6050_SELECTED_BLS
   PROCEDURE VSSL_BLS_SAVE_ROW (APEX$ROW_STATUS IN VARCHAR2,
                                ROW_ID          IN VARCHAR2,
                                CHECK_BL        IN VARCHAR2);

   -- =========================================================================
   -- FUNCTIONS (side menu)
   -- =========================================================================
   -- Source: PU ADJ_FUNS (NULL: every function of the form enabled)
   FUNCTION ADJ_FUNS (P_CLASS_CD IN NUMBER)
      RETURN VARCHAR2;

   -- Source: TMPLT EXECUTE_FUNCTION (refuses an unknown function)
   PROCEDURE CHECK_FUNCTION (FUNCTION_CODE  IN     VARCHAR2,
                             P_CLASS_CD     IN     NUMBER,
                             P_CONFIRM_TEXT    OUT VARCHAR2);

   -- Source: TMPLT EXECUTE_FUNCTION: SUBMIT (the grid saves the ticks first, EXEC_FUNS opens SPSS6100)
   PROCEDURE CALL_FUNCTION (FUNCTION_CODE IN     VARCHAR2,
                            P_CLASS_CD    IN     NUMBER,
                            P_CALL_TARGET    OUT VARCHAR2);

   -- Source: PU EXEC_FUNS (CD10_BLS_REV: CALL_FORM SPSS6100 with P_MFST_PORT_CD / P_MFST_NBR / P_MFST_DT /
   --         P_BL_SEQ_ARRAY) -> application items P_MFST_* + the ticked BLs in SPSS6100_SELECTED_BLS, URL of page 6100
   PROCEDURE EXEC_FUNS (FUNCTION_CODE IN     VARCHAR2,
                        P_CLASS_CD    IN     NUMBER,
                        APP_ID        IN     NUMBER,
                        P_CALL_URL       OUT VARCHAR2);
END SPSS6050;
/
SHOW ERRORS

CREATE OR REPLACE PUBLIC SYNONYM SPSS6050 FOR LIB_APX_USR.SPSS6050;
GRANT EXECUTE ON LIB_APX_USR.SPSS6050 TO LIB_USR;
GRANT EXECUTE ON LIB_APX_USR.SPSS6050 TO SECURITY_DEFAULT;
GRANT EXECUTE ON LIB_APX_USR.SPSS6050 TO SECURITY_PROD;
GRANT EXECUTE ON LIB_APX_USR.SPSS6050 TO CUSTOMS;
