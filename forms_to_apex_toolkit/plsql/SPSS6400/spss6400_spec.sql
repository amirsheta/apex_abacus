-- =============================================================================
-- Package     : SPSS6400             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS6400.fmb (Oracle Forms 12c, Designer module) - BL status review of a transfer voyage: the voyage
--               letter SHPMTS_TRNFR_LETRS (query only here, chosen by SRCE_PORT_CD / VYG_NBR / VYG_DT) and the count
--               of the BLs of the voyage per status (control block MFST_BLS, PU DISP_STATUS = region SQL).
--               ALL_MFSTS / PROCESSED_BL_COUNT are on no canvas and BLS_ACTNS is never called: not converted (spec D2).
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS, built from f345), page 6400
--               (fetch-only Form region SHPMTS_TRNFR_LETRS + read-only Interactive Grid MFST_BLS), search page 640001
--               (LOV form LOV_SEA_TRNFR_VYGS).
-- Author      : Claude Code
-- Created     : 2026-12-08
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> f345 HELPERS -> BLOCK SHPMTS_TRNFR_LETRS.
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P6400_<ITEM> -> P_<ITEM>; application items keep their names.
--               Inside SQL a parameter is qualified with its member name.
-- Dates       : VYG_DT is a Hijri date shown as text in FORMS_APX.HIJRI_DATE_FORMAT.
-- Messages    : STR.DISPARBMSG(18, n) = FORMS_APX.ARABIC_MESSAGE; Forms literals verbatim.
-- Rules       : identifiers <= 30 bytes; no qualified expressions; no BOOLEAN in SQL; no COMMIT / ROLLBACK.
-- Owner       : LIB_APX_USR; public synonym SPSS6400 + EXECUTE grants at the end of this file.
-- Status      : NOT COMPILED. Needs SELECT on SHPMTS_TRNFR_LETRS, SHPMTS_TRNFR_MFSTS, SHPMTS_TRNFR_ITEMS, VSSL_BLS,
--               SD_PORTS; EXECUTE on FORMS_APX.
-- History     : 2026-12-08 Claude Code 001 Initial migration (steps 02 - 04)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS6400 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';

   FUNCTION PKG_VERSION
      RETURN VARCHAR2;

   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS6400';
   V_LAST_MODIFY_DT    VARCHAR2 (10) := '08-12-2026';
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
   -- Source: f345 P0_PAGE_PK (ROWID of SHPMTS_TRNFR_LETRS, URL-safe text); NULL when it is not a voyage letter
   PROCEDURE P0_PAGE_PK_CHECK (P_PAGE_PK IN OUT VARCHAR2);

   -- =========================================================================
   -- BLOCK SHPMTS_TRNFR_LETRS
   -- =========================================================================
   -- Source: SHPMTS_TRNFR_LETRS.WHEN-NEW-RECORD-INSTANCE (DEST_PORT_CD := P_CURR_PORT_CD when not NULL / 99)
   PROCEDURE WHEN_CREATE_RECORD (P_CURR_PORT_CD     IN     NUMBER,
                                 P_DEST_PORT_CD     IN OUT NUMBER,
                                 P_L_SDP_PORT_NAME2    OUT VARCHAR2);

   -- Source: SHPMTS_TRNFR_LETRS.POST-QUERY (CGFK TV_SDP_FK / TV_SDP_GO_TO_FK: source and destination port names)
   PROCEDURE POST_QUERY (P_PAGE_PK          IN     VARCHAR2,
                         P_L_SDP_PORT_NAME     OUT VARCHAR2,
                         P_L_SDP_PORT_NAME2    OUT VARCHAR2);

   -- Source: SHPMTS_TRNFR_LETRS.SRCE_PORT_CD.WHEN-VALIDATE-ITEM (PORT_STATUS 1 + CGFK TV_SDP_FK)
   FUNCTION SRCE_PORT_CD_VALIDATION (P_SRCE_PORT_CD IN NUMBER)
      RETURN VARCHAR2;

   -- Source: SHPMTS_TRNFR_LETRS.ON-ERROR TV_SDP_GO_TO_FK (destination port of the query)
   FUNCTION DEST_PORT_CD_VALIDATION (P_DEST_PORT_CD IN NUMBER)
      RETURN VARCHAR2;

   -- Source: SHPMTS_TRNFR_LETRS.VYG_NBR.WHEN-VALIDATE-ITEM (18-158: no voyage of the number)
   FUNCTION VYG_NBR_VALIDATION (P_SRCE_PORT_CD IN NUMBER,
                                P_VYG_NBR      IN NUMBER,
                                P_DEST_PORT_CD IN NUMBER)
      RETURN VARCHAR2;

   -- Source: VYG_NBR.WHEN-VALIDATE-ITEM / VYG_DT.WHEN-NEW-ITEM-INSTANCE (EXECUTE_QUERY): ROWID of the chosen letter
   FUNCTION PRE_QUERY (P_SRCE_PORT_CD IN NUMBER,
                       P_VYG_NBR      IN NUMBER,
                       P_VYG_DT       IN VARCHAR2,
                       P_DEST_PORT_CD IN NUMBER)
      RETURN VARCHAR2;
END SPSS6400;
/
SHOW ERRORS

CREATE OR REPLACE PUBLIC SYNONYM SPSS6400 FOR LIB_APX_USR.SPSS6400;
GRANT EXECUTE ON LIB_APX_USR.SPSS6400 TO LIB_USR;
GRANT EXECUTE ON LIB_APX_USR.SPSS6400 TO SECURITY_DEFAULT;
GRANT EXECUTE ON LIB_APX_USR.SPSS6400 TO SECURITY_PROD;
GRANT EXECUTE ON LIB_APX_USR.SPSS6400 TO CUSTOMS;
