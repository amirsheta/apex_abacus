-- =============================================================================
-- Package     : SPSS2140             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS2140.fmb (Oracle Forms 12c, Designer module SPSS2140) - container seals: the control block
--               CONTROLS (port, manifest type / number / date, container sequence of the container) and the
--               multi-record block CNTNR_SEALS (5 rows; insert / update / delete of the seals of that container)
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS, built from f345)
--               page 2140 (SPSS2140: static region CONTROLS + editable Interactive Grid CNTNR_SEALS)
-- Author      : Claude Code
-- Created     : 2026-11-30
-- Version     : 001 (2026-11-30) initial migration
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> FORM LEVEL -> BLOCK CNTNR_SEALS (docs/f345_reference_standard.md §10). No UI state, no
--               session-state reads: every value comes in as a parameter.
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P2140_<ITEM> -> P_<ITEM>; IG columns keep their names; an
--               application item whose name equals a page-item parameter is APP_<NAME> (P_PORT_CD -> APP_P_PORT_CD).
--               Inside SQL a parameter is qualified with its member name.
-- Dates       : MFST_DT is a Hijri date (CGSO$HDATE_ARB, Forms mask MI-MM-YYYY) shown as text in
--               FORMS_APX.HIJRI_DATE_FORMAT (default YYYY-MM-MI) and converted with FORMS_APX.HIJRI_TEXT_TO_DATE.
-- Messages    : constraint texts of CNTNR_SEALS.ON-ERROR / CGTE$CHECK_CONSTRAINT_VIO = Text Messages CNTNR_SEALS_PK,
--               CNTNR_SEALS_FK, CNTNR_SEAL_USR_FK (FORMS_APX.apex_error_handler).
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no qualified expressions (18c); no BOOLEAN in SQL;
--               no COMMIT / ROLLBACK (the page commits).
-- Owner       : LIB_APX_USR; public synonym SPSS2140 + EXECUTE grants at the end of this file.
-- Status      : NOT COMPILED. Needs SELECT / INSERT / UPDATE / DELETE on CNTNR_SEALS.
-- History     : 2026-11-30 Claude Code 001 Initial migration (steps 02 - 04)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS2140 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';

   FUNCTION PKG_VERSION
      RETURN VARCHAR2;

   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS2140';
   V_LAST_MODIFY_DT    VARCHAR2 (10) := '30-11-2026';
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
    -- Source: FORM.WHEN-NEW-FORM-INSTANCE: :CONTROLS.PORT_CD / MFST_TYPE / MFST_NBR / MFST_DT / CNTNR_SEQ :=
    --         :PARAMETER.P_PORT_CD / P_MFST_TYPE / P_MFST_NBR / P_MFST_DT / P_CNTNR_SEQ.
    -- APEX  : Process "WHEN-NEW-FORM-INSTANCE" (Before Header, page 2140, when the caller set one of the application
    --         items P_PORT_CD / P_MFST_NBR / P_CNTNR_SEQ). The caller application items are cleared after use
    --         (P_MFST_TYPE is also the menu type and is kept). MFST_TYPE := NVL(P_MFST_TYPE, 1) (Forms parameter default
    --         1 = item initial value).
    PROCEDURE PARAMETERS_ENTRY (APP_P_PORT_CD   IN OUT NUMBER,
                                APP_P_MFST_TYPE IN     NUMBER,
                                APP_P_MFST_NBR  IN OUT NUMBER,
                                APP_P_MFST_DT   IN OUT VARCHAR2,
                                APP_P_CNTNR_SEQ IN OUT NUMBER,
                                P_PORT_CD          OUT NUMBER,
                                P_MFST_TYPE        OUT NUMBER,
                                P_MFST_NBR         OUT NUMBER,
                                P_MFST_DT          OUT VARCHAR2,
                                P_CNTNR_SEQ        OUT NUMBER);

    -- =========================================================================
    -- BLOCK CNTNR_SEALS
    -- =========================================================================
    -- Source: block CNTNR_SEALS DML (TABLE USAGES: keys + SEAL_NO SEL INS; STATUS, SEAL_BY, NOTE SEL INS UPD) and
    --         CNTNR_SEALS.SEAL_NO_DISP.WHEN-VALIDATE-ITEM (keys of the container + SEAL_NO := SEAL_NO_DISP on a new row).
    -- APEX  : Process "CNTNR_SEALS - Save Interactive Grid Data" (NATIVE_IG_DML, PL/SQL Code), one call per changed row.
    --         P_PORT_CD ... P_CNTNR_SEQ = the CONTROLS items of page 2140 (Forms: the :PARAMETER values, which
    --         WHEN-NEW-FORM-INSTANCE copied into CONTROLS - see the spec, section 13).
    PROCEDURE CNTNR_SEALS_SAVE_ROW (APEX$ROW_STATUS IN     VARCHAR2,
                                    ROW_ID          IN OUT VARCHAR2,
                                    P_PORT_CD       IN     NUMBER,
                                    P_MFST_TYPE     IN     NUMBER,
                                    P_MFST_NBR      IN     NUMBER,
                                    P_MFST_DT       IN     VARCHAR2,
                                    P_CNTNR_SEQ     IN     NUMBER,
                                    SEAL_NO_DISP    IN     VARCHAR2,
                                    STATUS          IN     NUMBER,
                                    SEAL_BY         IN     NUMBER,
                                    NOTE            IN     VARCHAR2);

    -- =========================================================================
    -- UI LOGIC (comments only, see the body)
    -- =========================================================================
END SPSS2140;
/
SHOW ERRORS

CREATE OR REPLACE PUBLIC SYNONYM SPSS2140 FOR LIB_APX_USR.SPSS2140;
GRANT EXECUTE ON LIB_APX_USR.SPSS2140 TO LIB_USR;
GRANT EXECUTE ON LIB_APX_USR.SPSS2140 TO SECURITY_DEFAULT;
GRANT EXECUTE ON LIB_APX_USR.SPSS2140 TO SECURITY_PROD;
GRANT EXECUTE ON LIB_APX_USR.SPSS2140 TO CUSTOMS;
