-- =============================================================================
-- Package     : SPSS8200             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS8200.fmb (Oracle Forms 12c, Designer module) - transfer voyage manifests: the voyage letter
--               SHPMTS_TRNFR_LETRS (query only, chosen by SRCE_PORT_CD / VYG_NBR / VYG_DT) and its transfer manifests
--               SHPMTS_TRNFR_MFSTS (insert / update / delete, each linked to an import vessel manifest VSSL_MFSTS).
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS, built from f345), page 8200
--               (fetch-only Form region SHPMTS_TRNFR_LETRS + editable Interactive Grid SHPMTS_TRNFR_MFSTS), search page
--               820001 (LOV form LOV_SEA_TRNFR_VYGS).
-- Author      : Claude Code
-- Created     : 2026-12-09
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> f345 HELPERS -> BLOCK SHPMTS_TRNFR_LETRS -> BLOCK SHPMTS_TRNFR_MFSTS.
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P8200_<ITEM> -> P_<ITEM>; application items keep their names.
--               Inside SQL a parameter is qualified with its member name.
-- Dates       : VYG_DT / VYG_MFST_DT / VSSL_MFST_DT are a Hijri date shown as text in FORMS_APX.HIJRI_DATE_FORMAT.
-- Messages    : STR.DISPARBMSG(18, n) = FORMS_APX.ARABIC_MESSAGE; Forms literals verbatim.
-- Rules       : identifiers <= 30 bytes; no qualified expressions; no BOOLEAN in SQL; no COMMIT / ROLLBACK.
-- Owner       : LIB_APX_USR; public synonym SPSS8200 + EXECUTE grants at the end of this file.
-- Status      : NOT COMPILED. Needs SELECT on SHPMTS_TRNFR_LETRS, VSSL_MFSTS, SD_PORTS; SELECT / INSERT / UPDATE /
--               DELETE on SHPMTS_TRNFR_MFSTS; EXECUTE on FORMS_APX.
-- History     : 2026-12-09 Claude Code 001 Initial migration (steps 02 - 04)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8200 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';

   FUNCTION PKG_VERSION
      RETURN VARCHAR2;

   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8200';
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
   -- Source: f345 P0_PAGE_PK (ROWID of SHPMTS_TRNFR_LETRS, URL-safe text); NULL when it is not a voyage letter
   PROCEDURE P0_PAGE_PK_CHECK (P_PAGE_PK IN OUT VARCHAR2);

   -- =========================================================================
   -- BLOCK SHPMTS_TRNFR_LETRS (query only)
   -- =========================================================================
   -- Source: SHPMTS_TRNFR_LETRS.POST-QUERY (DISP_DEST_PORT_NM, CGFK$QRY_SHPMTS_TRNFR_LETRS_TV / _LETRS2: port names)
   PROCEDURE POST_QUERY (P_PAGE_PK        IN     VARCHAR2,
                         P_VYG_PORT_NAME     OUT VARCHAR2,
                         P_DEST_PORT_NAME    OUT VARCHAR2);

   -- Source: SHPMTS_TRNFR_LETRS.VYG_NBR.WHEN-VALIDATE-ITEM (V_COUNT = 0 -> 18-44)
   FUNCTION VYG_NBR_VALIDATION (P_SRCE_PORT_CD IN NUMBER,
                                P_VYG_NBR      IN NUMBER)
      RETURN VARCHAR2;

   -- Source: VYG_NBR.WHEN-VALIDATE-ITEM / KEY-LISTVAL + VYG_DT.WHEN-NEW-ITEM-INSTANCE (EXECUTE_QUERY): ROWID of the letter
   FUNCTION PRE_QUERY (P_SRCE_PORT_CD IN NUMBER,
                       P_VYG_NBR      IN NUMBER,
                       P_VYG_DT       IN VARCHAR2)
      RETURN VARCHAR2;

   -- =========================================================================
   -- BLOCK SHPMTS_TRNFR_MFSTS (grid columns keep their names)
   -- =========================================================================
   -- Source: SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR.WHEN-VALIDATE-ITEM (empty -> 18-555)
   FUNCTION VYG_MFST_NBR_VALIDATION (VYG_MFST_NBR IN NUMBER)
      RETURN VARCHAR2;

   -- Source: SHPMTS_TRNFR_MFSTS.VYG_MFST_DT (Required) .WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE)
   FUNCTION VYG_MFST_DT_VALIDATION (VYG_MFST_DT IN VARCHAR2)
      RETURN VARCHAR2;

   -- Source: SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR.KEY-NEXT-ITEM / WHEN-VALIDATE-ITEM (import manifest of the port: 18-51)
   FUNCTION VSSL_MFST_NBR_VALIDATION (P_SRCE_PORT_CD IN NUMBER,
                                      VSSL_MFST_NBR  IN NUMBER,
                                      VSSL_MFST_DT   IN VARCHAR2)
      RETURN VARCHAR2;

   -- Source: block SHPMTS_TRNFR_MFSTS DML (TOOLBAR.SAVE / KEY-F5 COMMIT, KEY-DELREC; WHEN-CREATE-RECORD VSSL_MFST_TYPE 1;
   --         join SRCE_PORT_CD / VYG_NBR / VYG_DT of the letter). Delete: ON-ERROR STI_TVM_FK / SDO_TM_FK texts
   --         (CGRI$CHK_SHPMTS_TRNFR_MFSTS) come from the Text Messages of the constraints (FORMS_APX handler).
   -- APEX  : Interactive Grid SHPMTS_TRNFR_MFSTS - Save Interactive Grid Data (PL/SQL Code).
   PROCEDURE MFSTS_SAVE_ROW (APEX$ROW_STATUS IN VARCHAR2,
                             ROW_ID          IN VARCHAR2,
                             P_PAGE_PK       IN VARCHAR2,
                             VYG_MFST_NBR    IN NUMBER,
                             VYG_MFST_DT     IN VARCHAR2,
                             VSSL_MFST_NBR   IN NUMBER,
                             VSSL_MFST_DT    IN VARCHAR2);
END SPSS8200;
/
SHOW ERRORS

CREATE OR REPLACE PUBLIC SYNONYM SPSS8200 FOR LIB_APX_USR.SPSS8200;
GRANT EXECUTE ON LIB_APX_USR.SPSS8200 TO LIB_USR;
GRANT EXECUTE ON LIB_APX_USR.SPSS8200 TO SECURITY_DEFAULT;
GRANT EXECUTE ON LIB_APX_USR.SPSS8200 TO SECURITY_PROD;
GRANT EXECUTE ON LIB_APX_USR.SPSS8200 TO CUSTOMS;
