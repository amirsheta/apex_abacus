-- =============================================================================
-- Package     : SPSS6520             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS6520.fmb (Oracle Forms 12c, Designer module SPSS6520) - registered containers: the registration
--               CNTNR_REGS (single record, insert / update / delete, number from PRE-INSERT in the fiscal year; owner =
--               shipping agent (OWNER_TYPE 1) or importer, proof of ownership = collection order) and its containers
--               CNTNR_REG_DETAILS (7 rows, insert / update / delete). No side-menu function (EXEC_FUNS / ADJ_FUNS NULL).
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS, built from f345)
--               page 6520 (Form region CNTNR_REGS i/u/d + editable Interactive Grid CNTNR_REG_DETAILS),
--               search page 652001 (query on entry of the form)
-- Author      : Claude Code
-- Created     : 2026-12-08
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> f345 HELPERS -> BLOCK CNTNR_REGS -> BLOCK CNTNR_REG_DETAILS
--               (docs/f345_reference_standard.md §10). No session-state reads: every value comes in as a parameter.
--               The open registration is P0_PAGE_PK (ROWID of CNTNR_REGS), a container row ROW_ID (ROWID of
--               CNTNR_REG_DETAILS).
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P6520_<ITEM> -> P_<ITEM>; grid columns keep their names.
--               Inside SQL a parameter is qualified with its member name.
-- Dates       : REG_DT, COLL_ORDR_DT are Hijri dates shown as text in FORMS_APX.HIJRI_DATE_FORMAT.
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no qualified expressions (18c); no BOOLEAN in SQL;
--               no COMMIT / ROLLBACK (the page commits).
-- Owner       : LIB_APX_USR; public synonym SPSS6520 + EXECUTE grants at the end of this file.
-- Status      : NOT COMPILED. Needs SELECT on SD_PORTS, SHPG_AGNTS, SINGLE_IMPORTERS, CNTNR_TYPES, COLL_ORDERS;
--               SELECT, INSERT, UPDATE, DELETE on CNTNR_REGS, CNTNR_REG_DETAILS; EXECUTE on REVENUE, FORMS_APX.
-- History     : 2026-12-08 Claude Code 001 Initial migration (steps 02 - 04)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS6520 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';

   FUNCTION PKG_VERSION
      RETURN VARCHAR2;

   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS6520';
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
    -- Source: f345 P0_PAGE_PK (key = ROWID of CNTNR_REGS; URL-safe ROWID of the search page 652001)
    -- APEX  : Process "P0_PAGE_PK CHECK" (Before Header)
    PROCEDURE P0_PAGE_PK_CHECK (P_PAGE_PK IN OUT VARCHAR2);

    -- =========================================================================
    -- BLOCK CNTNR_REGS  (registration, single record)
    -- =========================================================================
    -- Source: CNTNR_REGS.WHEN-CREATE-RECORD (REG_DT := HIJDATE.CUR_HIJ_DATE; PORT_CD / PORT_NAME of
    --         :PARAMETER.P_CURR_PORT_CD) + FORM.WHEN-NEW-FORM-INSTANCE (the same port)
    -- APEX  : Process "WHEN-CREATE-RECORD" (Before Header, no registration open)
    PROCEDURE WHEN_CREATE_RECORD (P_CURR_PORT_CD IN     NUMBER,
                                  P_PORT_CD         OUT NUMBER,
                                  P_PORT_NAME       OUT VARCHAR2,
                                  P_REG_DT          OUT VARCHAR2);

    -- Source: CNTNR_REGS.POST-QUERY (port, collection port, agent and importer names)
    -- APEX  : Process "POST-QUERY" (Before Header, registration open)
    PROCEDURE POST_QUERY (P_PAGE_PK         IN     VARCHAR2,
                          P_PORT_NAME          OUT VARCHAR2,
                          P_COLL_PORT_NAME     OUT VARCHAR2,
                          P_SHPG_AGNT_NAME     OUT VARCHAR2,
                          P_ARBC_IMPR_NAME     OUT VARCHAR2);

    -- Source: CNTNR_REGS.SHPG_AGNT_NBR.WHEN-VALIDATE-ITEM (CGFK$CHK_CNTNR_REGS_CR_SHAG_FK, MSGGETTEXT 13)
    -- APEX  : Validation "SHPG_AGNT_NBR VALIDATION"
    FUNCTION SHPG_AGNT_NBR_VALIDATION (P_SHPG_AGNT_NBR IN NUMBER)
       RETURN VARCHAR2;

    -- Source: CNTNR_REGS.PRE-INSERT / PRE-UPDATE (the collection order of COLL_PORT_CD / COLL_ORDR_CTGRY /
    --         COLL_ORDR_NBR / COLL_ORDR_DT must exist in COLL_ORDERS when any of them is entered)
    -- APEX  : Validation "COLL_ORDR_NBR VALIDATION"
    FUNCTION COLL_ORDER_VALIDATION (P_COLL_PORT_CD    IN VARCHAR2,
                                    P_COLL_ORDR_CTGRY IN VARCHAR2,
                                    P_COLL_ORDR_NBR   IN VARCHAR2,
                                    P_COLL_ORDR_DT    IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: CNTNR_REGS.PRE-INSERT (REG_NBR := MAX + 1 since the start of the fiscal year (REVENUE);
    --         OWNER_NAME := NVL(SHPG_AGNT_NAME, ARBC_IMPR_NAME))
    -- APEX  : Process "CNTNR_REGS PRE-INSERT" (After Submit, request CREATE, before Process form)
    PROCEDURE PRE_INSERT (P_PAGE_PK       IN     VARCHAR2,
                          P_SHPG_AGNT_NBR IN     NUMBER,
                          P_HQ_IMPR_NBR   IN     NUMBER,
                          P_REG_NBR          OUT NUMBER,
                          P_OWNER_NAME       OUT VARCHAR2);

    -- Source: CNTNR_REGS.PRE-UPDATE (OWNER_NAME := NVL(SHPG_AGNT_NAME, ARBC_IMPR_NAME))
    -- APEX  : Process "CNTNR_REGS PRE-UPDATE" (After Submit, request SAVE, before Process form)
    PROCEDURE PRE_UPDATE (P_SHPG_AGNT_NBR IN     NUMBER,
                          P_HQ_IMPR_NBR   IN     NUMBER,
                          P_OWNER_NAME       OUT VARCHAR2);

    -- Source: f345 P0_PAGE_PK of the inserted registration (Forms keeps the record current after COMMIT_FORM)
    -- APEX  : Process "P0_PAGE_PK" (After Submit, request CREATE, after Process form)
    FUNCTION REGISTRATION_PAGE_PK (P_PORT_CD IN NUMBER,
                                   P_REG_NBR IN NUMBER,
                                   P_REG_DT  IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- BLOCK CNTNR_REG_DETAILS  (containers, 7 rows)
    -- =========================================================================
    -- Source: CNTNR_REG_DETAILS.CNTNR_MRK.WHEN-VALIDATE-ITEM (4 capital letters, a blank, at least 4 digits)
    -- APEX  : Grid validation "CNTNR_REG_DETAILS CNTNR_MRK VALIDATION"
    FUNCTION CNTNR_MRK_VALIDATION (CNTNR_MRK IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: CNTNR_REG_DETAILS.CNTNR_TYPE_CD.WHEN-VALIDATE-ITEM (CGFK$CHK_CNTNR_REG_DETAILS_CRD, MSGGETTEXT 13)
    -- APEX  : Grid validation "CNTNR_REG_DETAILS CNTNR_TYPE_CD VALIDATION"
    FUNCTION CNTNR_TYPE_CD_VALIDATION (CNTNR_TYPE_CD IN NUMBER)
       RETURN VARCHAR2;

    -- Source: block CNTNR_REG_DETAILS DML + CNTNR_REG_DETAILS.PRE-INSERT (CNTNR_SEQ := MAX + 1 of the registration)
    -- APEX  : Process "CNTNR_REG_DETAILS - Save Interactive Grid Data" (PL/SQL Code)
    PROCEDURE CNTNR_REG_DETAILS_SAVE_ROW (APEX$ROW_STATUS IN VARCHAR2,
                                          ROW_ID          IN VARCHAR2,
                                          P_PAGE_PK       IN VARCHAR2,
                                          CNTNR_MRK       IN VARCHAR2,
                                          CNTNR_TYPE_CD   IN NUMBER,
                                          ACTL_TARE_WT    IN NUMBER);

    -- =========================================================================
    -- UI LOGIC (comments only, see the body)
    -- =========================================================================
END SPSS6520;
/
SHOW ERRORS

CREATE OR REPLACE PUBLIC SYNONYM SPSS6520 FOR LIB_APX_USR.SPSS6520;
GRANT EXECUTE ON LIB_APX_USR.SPSS6520 TO LIB_USR;
GRANT EXECUTE ON LIB_APX_USR.SPSS6520 TO SECURITY_DEFAULT;
GRANT EXECUTE ON LIB_APX_USR.SPSS6520 TO SECURITY_PROD;
GRANT EXECUTE ON LIB_APX_USR.SPSS6520 TO CUSTOMS;
