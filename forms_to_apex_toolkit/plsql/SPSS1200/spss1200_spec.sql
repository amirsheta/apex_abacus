-- =============================================================================
-- Package     : SPSS1200             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS1200.fmb (Oracle Forms 12c, module SPSS1200, title "MAINTAIN GOODS TYPES.") -
--               "صيانة أنواع البضاعة" (goods types of sea shipments, reference table SEA_GOODS_TYPES)
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS, built from f345)
--               main page 1200 (SPSS1200), search page 120001 (SPSS1200_SEARCH)
-- Author      : Claude Code
-- Created     : 2026-11-29
-- Version     : 002
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> f345 HELPERS -> BLOCK SEA_GOODS_TYPES (one record per page, Form region: DML)
--               (docs/f345_reference_standard.md §10). The form has no query / record / item triggers with
--               business code: insert and update are the native Form DML; only the delete check is code.
--               No UI state, no session-state reads.
-- Parameters  : no I_ / IO_ / O_ prefix. A parameter carrying the page item P1200_<ITEM> is named P_<ITEM>
--               (P_GDS_TYPE_CD => :P1200_GDS_TYPE_CD, P_PAGE_PK => :P0_PAGE_PK). Inside SQL a parameter is
--               qualified with its member name (PRE_DELETE.P_GDS_TYPE_CD). Common helpers (FORM_TRIGGER_FAILURE,
--               ROWID_FROM_URL) are in FORMS_APX (version 004).
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no qualified expressions (18c); no COMMIT / ROLLBACK
--               (the delete is committed by the APEX page, logic extraction #4).
-- Owner       : LIB_APX_USR; public synonym SPSS1200 + EXECUTE grants at the end of this file.
-- Status      : NOT COMPILED. Needs SELECT on SEA_GOODS_TYPES, VSSL_BL_ITEMS, BA_STRG_REQ_ITEMS.
-- History     : 2026-11-29 Claude Code 001 Initial migration (step 02)
-- Change      : 29-11-2026 Claude Code 002 - Des$Form_errors.MSGGETTEXT texts = library CIC_AMSG (Des$Message.mess_list, Arabic),
--               not the English Designer default; previous version: rollback/SPSS1200/messages_v001/
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS1200 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '002';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '002';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '002';

   FUNCTION PKG_VERSION
      RETURN VARCHAR2;

   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS1200';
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
    -- APEX  : Process "P0_PAGE_PK CHECK" (Before Header). P0_PAGE_PK holds the ROWID of the SEA_GOODS_TYPES row
    --         (as SPSS1100); a key that is not a SEA_GOODS_TYPES row is dropped. The block has no WHERE clause. The
    --         search page 120001 passes the ROWID URL-safe (TRANSLATE(ROWID, '+/', '-_')); FORMS_APX.ROWID_FROM_URL
    --         restores it.
    PROCEDURE P0_PAGE_PK_CHECK (P_PAGE_PK IN OUT VARCHAR2);

    -- =========================================================================
    -- BLOCK SEA_GOODS_TYPES  (Forms: 15 records shown; APEX: one record per page, decision #1; insert, update
    --                         of GDS_TYPE_DESC / MARK_REQ / GDS_TYPE_STAT, delete)
    -- =========================================================================
    -- ------------------------------------------------------------------ DML
    -- Source: SEA_GOODS_TYPES.KEY-DELREC (CGRI$CHECK_ON_DELETE -> PU CGRI$CHK_SEA_GOODS_TYPES, then DELETE_RECORD)
    -- APEX  : Process "PRE-DELETE" (After Submit, request DELETE, before "Process form - DELETE"). Raises the
    --         Forms text when a bill of lading item (VSSL_BL_ITEMS, FK VBI_SGT_FK) or a storage request item
    --         (BA_STRG_REQ_ITEMS, FK SRI_SGT_FK) uses the goods type.
    PROCEDURE PRE_DELETE (P_GDS_TYPE_CD IN NUMBER);

    -- =========================================================================
    -- Forms objects without a member (spec §14 / logic extraction §2)
    -- =========================================================================
    -- SEA_GOODS_TYPES.ON-ERROR, PU CGTE$CHECK_CONSTRAINT_VIO -> Text Messages GT_PK, VBI_SGT_FK, SRI_SGT_FK
    -- PU CGDV$POPULATE_DYNAMIC_LISTS -> shared LOVs LOV_CHASSIH_REQ_STA (MARK_REQ), LOV_REC_STATUS (GDS_TYPE_STAT)
    -- PU KEY_CONTROL (role rights insert / update / delete of module 1143) -> f345 application privileges (spec §13)
    -- GDS_TYPE_DESC.KEY-LISTVAL (Designer "may the LOV be shown" check, no LOV) -> dropped
    -- PU EXEC_FUNS, ADJ_FUNS -> empty in Forms (NULL;): no member

END SPSS1200;
/
SHOW ERRORS

-- -----------------------------------------------------------------------------
-- Synonym and grants (run as a user allowed to create public synonyms / grant on LIB_APX_USR)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PUBLIC SYNONYM SPSS1200 FOR LIB_APX_USR.SPSS1200;

GRANT EXECUTE ON LIB_APX_USR.SPSS1200 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS1200 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS1200 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS1200 TO CUSTOMS;
