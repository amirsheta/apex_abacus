-- =============================================================================
-- Package     : SPSS2410             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS2410.fmb (Oracle Forms 12c, Designer module SPSS2410) - shortage / excess (variance) of the items
--               of an incoming sea BL: one base-table block VSSL_BL_ITEMS (single record). The BL comes from the caller
--               parameters P_MFST_PORT_CD, P_MFST_TYPE, P_MFST_NBR, P_MFST_DT, P_BL_SEQ (SPSS2400 OPEN_ITEMS_FRM); the
--               user picks a BL item (ITEM_SEQ, LOV form LOV_VSSL_BL_ITEMS) and records VARIANCE_STA_CD, VARIANCE_QTY,
--               VARIANCE_WT (the only updatable columns of the Designer table usage).
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS, built from f345)
--               page 2410 (SPSS2410: Form region VSSL_BL_ITEMS, key ROWID, saved by SAVE_ROW / ON_DELETE),
--               search page 241001 (LOV form LOV_VSSL_BL_ITEMS: the items of the BL)
-- Author      : Claude Code
-- Created     : 2026-12-01
-- Version     : 002 (2026-12-02: ITEM_SEQ LOV form = Popup LOV, comments only)
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> f345 HELPERS -> BLOCK VSSL_BL_ITEMS (query, record, items, DML) (docs/f345_reference_standard.md
--               §10). No UI state, no session-state reads: every value comes in as a parameter. The open BL item is
--               P0_PAGE_PK (ROWID of VSSL_BL_ITEMS); the Forms :GLOBAL.ITEM_SEQ hand-over is the page submit
--               EXECUTE_QUERY (PRE_QUERY returns the ROWID).
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P2410_<ITEM> -> P_<ITEM>; application items keep their names.
--               The caller parameters P2410_P_<X> are copied into the header items by the page process PARAMETERS
--               (Forms WHEN-NEW-RECORD-INSTANCE :PORT_CD := :PARAMETER.P_MFST_PORT_CD ...), so no member receives both.
--               Inside SQL a parameter is qualified with its member name.
-- Dates       : MFST_DT is a Hijri date shown as text in FORMS_APX.HIJRI_DATE_FORMAT.
-- Messages    : STR.DISPARBMSG(18, n) = FORMS_APX.ARABIC_MESSAGE / DISPLAY_ARABIC_ERROR (CIC_AMSG table).
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no qualified expressions (18c); no BOOLEAN in SQL;
--               no COMMIT / ROLLBACK (the page commits).
-- Owner       : LIB_APX_USR; public synonym SPSS2410 + EXECUTE grants at the end of this file.
-- Status      : NOT COMPILED. Needs SELECT on VSSL_BLS, VSSL_MFSTS, VSSL_CNTNRS, CNTNR_TYPES, SD_PORTS, SHIPS,
--               SEA_GOODS_TYPES, PKG_TYPES, SEA_DLVY_ITEMS, TRANSHP_ITEMS, DEC_SEA_CRGO_DTL_LNK, SMPL_ITEMS,
--               BA_STRG_REQ_ITEMS, BL_ITEM_ENTRIES, BL_ITEM_ENTRS_SUM_VW, DCLTN_INSPTN_POSES, SHPMTS_TRNFR_ITEMS;
--               SELECT, UPDATE on VSSL_BL_ITEMS;
--               EXECUTE on FORMS_APX.
-- History     : 2026-12-01 Claude Code 001 Initial migration (steps 02 - 04)
--               2026-12-02 Claude Code 002 ITEM_SEQ.KEY-LISTVAL / BLI_LOV_BUT (LOV form LOV_VSSL_BL_ITEMS) = Popup LOV
--               P2410_ITEM_SEQ (SPSS2410_MANIFEST_BL_ITEMS); comments only. Previous: rollback/SPSS2410/v001/
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS2410 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '002';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '002';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '002';

   FUNCTION PKG_VERSION
      RETURN VARCHAR2;

   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS2410';
   V_LAST_MODIFY_DT    VARCHAR2 (10) := '01-12-2026';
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
    -- Source: f345 P0_PAGE_PK (key = ROWID of VSSL_BL_ITEMS; URL-safe ROWID of the search page 241001)
    -- APEX  : Process "P0_PAGE_PK CHECK" (Before Header)
    PROCEDURE P0_PAGE_PK_CHECK (P_PAGE_PK IN OUT VARCHAR2);

    -- =========================================================================
    -- BLOCK VSSL_BL_ITEMS - query
    -- =========================================================================
    -- Source: VSSL_BL_ITEMS.PRE-QUERY (criteria = the caller BL + :GLOBAL.ITEM_SEQ) + EXECUTE_QUERY of
    --         ITEM_SEQ.KEY-LISTVAL / VARIANCE_STA_CD.WHEN-NEW-ITEM-INSTANCE; returns the ROWID of the item or NULL
    -- APEX  : Process "EXECUTE-QUERY" (After Submit, request EXECUTE_QUERY): :P0_PAGE_PK := PRE_QUERY(...)
    FUNCTION PRE_QUERY (P_PORT_CD   IN NUMBER,
                        P_MFST_TYPE IN NUMBER,
                        P_MFST_NBR  IN NUMBER,
                        P_MFST_DT   IN VARCHAR2,
                        P_BL_SEQ    IN NUMBER,
                        P_ITEM_SEQ  IN NUMBER)
       RETURN VARCHAR2;

    -- Source: VSSL_BL_ITEMS.POST-QUERY (CGFK$QRY_VSSL_BL_ITEMS_VBI_VC_ container, _VBI_VB_ BL / vessel / port,
    --         _VBI_SGT goods type, _VBI_PT_ package type; NO_DATA_FOUND -> STR.DISPARBMSG 18-227 / 228 / 229 / 231)
    -- APEX  : Process "POST-QUERY" (Before Header, a record is open)
    PROCEDURE POST_QUERY (P_PORT_CD              IN     NUMBER,
                          P_MFST_TYPE            IN     NUMBER,
                          P_MFST_NBR             IN     NUMBER,
                          P_MFST_DT              IN     VARCHAR2,
                          P_BL_SEQ               IN     NUMBER,
                          P_CNTNR_SEQ            IN     NUMBER,
                          P_GDS_TYPE_CD          IN     NUMBER,
                          P_PKG_TYPE_CD          IN     NUMBER,
                          P_L_CNTT_CNTNR_TYPE       OUT VARCHAR2,
                          P_L_VC_CNTNR_TYPE_CD      OUT NUMBER,
                          P_L_VC_CNTNR_MRK          OUT VARCHAR2,
                          P_L_SHP_VSSL_ARBC_NAME    OUT VARCHAR2,
                          P_L_SDP_PORT_NAME         OUT VARCHAR2,
                          P_L_VM_SHIP_CD            OUT NUMBER,
                          P_BL_PNLTY_STA            OUT NUMBER,
                          P_L_VB_BL_NBR             OUT VARCHAR2,
                          P_L_VB_BL_STG_CD          OUT NUMBER,
                          P_L_SGT_GDS_TYPE_DESC     OUT VARCHAR2,
                          P_L_SGT_MARK_REQ          OUT NUMBER,
                          P_L_PT_PKG_TYPE_DESC      OUT VARCHAR2);

    -- =========================================================================
    -- BLOCK VSSL_BL_ITEMS - record
    -- =========================================================================
    -- Source: VSSL_BL_ITEMS.WHEN-NEW-RECORD-INSTANCE of a NEW record (the keys come from the caller parameters through
    --         the page process PARAMETERS): port name (18-167), vessel name (18-232), BL number + penalty status (18-233)
    -- APEX  : Process "WHEN-NEW-RECORD-INSTANCE" (Before Header, no record open)
    PROCEDURE WHEN_NEW_RECORD_INSTANCE (P_PORT_CD              IN     NUMBER,
                                        P_MFST_TYPE            IN     NUMBER,
                                        P_MFST_NBR             IN     NUMBER,
                                        P_MFST_DT              IN     VARCHAR2,
                                        P_BL_SEQ               IN     NUMBER,
                                        P_L_SDP_PORT_NAME         OUT VARCHAR2,
                                        P_L_SHP_VSSL_ARBC_NAME    OUT VARCHAR2,
                                        P_L_VB_BL_NBR             OUT VARCHAR2,
                                        P_BL_PNLTY_STA            OUT NUMBER);

    -- Source: VSSL_BL_ITEMS.WHEN-VALIDATE-RECORD (VARIANCE_QTY / VARIANCE_WT against ACTL_QTY / ACTL_WGT: 18-222 /
    --         223 / 224 / 226); returns the error text or NULL
    -- APEX  : Validation "WHEN-VALIDATE-RECORD" (request SAVE)
    FUNCTION WHEN_VALIDATE_RECORD (P_VARIANCE_STA_CD IN NUMBER,
                                   P_VARIANCE_QTY    IN NUMBER,
                                   P_VARIANCE_WT     IN NUMBER,
                                   P_ACTL_QTY        IN NUMBER,
                                   P_ACTL_WGT        IN NUMBER)
       RETURN VARCHAR2;

    -- =========================================================================
    -- BLOCK VSSL_BL_ITEMS - items (navigation order)
    -- =========================================================================
    -- Source: VSSL_BL_ITEMS.ITEM_SEQ.WHEN-VALIDATE-ITEM (item of the BL; Forms tests COUNT(*) < 0, which never fails -
    --         here 18-219 when the item does not exist, D3); returns the error text or NULL
    -- APEX  : Validation "ITEM_SEQ VALIDATION" (request EXECUTE_QUERY)
    FUNCTION ITEM_SEQ_VALIDATION (P_PORT_CD   IN NUMBER,
                                  P_MFST_TYPE IN NUMBER,
                                  P_MFST_NBR  IN NUMBER,
                                  P_MFST_DT   IN VARCHAR2,
                                  P_BL_SEQ    IN NUMBER,
                                  P_ITEM_SEQ  IN NUMBER)
       RETURN VARCHAR2;

    -- Source: VSSL_BL_ITEMS.ITEM_SEQ.WHEN-VALIDATE-ITEM (:GLOBAL.ITEM_SEQ := :ITEM_SEQ -> the next item re-queries the
    --         block) + KEY-LISTVAL (LOV form -> CLEAR_BLOCK + EXECUTE_QUERY); P_ITEM_EXISTS = Y -> Submit EXECUTE_QUERY
    -- APEX  : DA "ITEM_SEQ WHEN-VALIDATE-ITEM" (FOS)
    PROCEDURE ITEM_SEQ_WHEN_VALIDATE_ITEM (P_PORT_CD     IN     NUMBER,
                                           P_MFST_TYPE   IN     NUMBER,
                                           P_MFST_NBR    IN     NUMBER,
                                           P_MFST_DT     IN     VARCHAR2,
                                           P_BL_SEQ      IN     NUMBER,
                                           P_ITEM_SEQ    IN     NUMBER,
                                           P_ITEM_EXISTS    OUT VARCHAR2);

    -- Source: VSSL_BL_ITEMS.VARIANCE_STA_CD.WHEN-VALIDATE-ITEM (variance type allowed by the BL penalty status:
    --         excess BL (1) -> 3 / 4, full shortage (2) -> 1, partial shortage (3) -> 2; 18-221); error text or NULL
    -- APEX  : Validation "VARIANCE_STA_CD VALIDATION" (request SAVE)
    FUNCTION VARIANCE_STA_CD_VALIDATION (P_BL_PNLTY_STA    IN NUMBER,
                                         P_VARIANCE_STA_CD IN NUMBER)
       RETURN VARCHAR2;

    -- Source: VSSL_BL_ITEMS.VARIANCE_STA_CD.WHEN-VALIDATE-ITEM (name > 30 bytes: VARIANCE_STA_CD_WHEN_VALIDATE_ITEM -
    --         WHEN_ dropped): check, then full shortage / full excess (1, 3) copy ACTL_QTY / ACTL_WGT
    -- APEX  : DA "VARIANCE_STA_CD WHEN-VALIDATE-ITEM" (FOS; the lock of QTY / WT is the DA "VARIANCE_STA_CD LOCK")
    PROCEDURE VARIANCE_STA_CD_VALIDATE_ITEM (P_BL_PNLTY_STA    IN     NUMBER,
                                             P_VARIANCE_STA_CD IN     NUMBER,
                                             P_ACTL_QTY        IN     NUMBER,
                                             P_ACTL_WGT        IN     NUMBER,
                                             P_VARIANCE_QTY    IN OUT NUMBER,
                                             P_VARIANCE_WT     IN OUT NUMBER);

    -- Source: VSSL_BL_ITEMS.VARIANCE_QTY.WHEN-VALIDATE-ITEM (1 / 3: = ACTL_QTY, 18-222; else < ACTL_QTY, 18-223)
    -- APEX  : DA "VARIANCE_QTY WHEN-VALIDATE-ITEM" (FOS CHECK_ERROR); at SAVE through WHEN_VALIDATE_RECORD
    FUNCTION VARIANCE_QTY_VALIDATION (P_VARIANCE_STA_CD IN NUMBER,
                                      P_VARIANCE_QTY    IN NUMBER,
                                      P_ACTL_QTY        IN NUMBER)
       RETURN VARCHAR2;

    -- Source: VSSL_BL_ITEMS.VARIANCE_WT.WHEN-VALIDATE-ITEM (1 / 3: = ACTL_WGT, 18-224; else < ACTL_WGT, 18-226)
    -- APEX  : DA "VARIANCE_WT WHEN-VALIDATE-ITEM" (FOS CHECK_ERROR); at SAVE through WHEN_VALIDATE_RECORD
    FUNCTION VARIANCE_WT_VALIDATION (P_VARIANCE_STA_CD IN NUMBER,
                                     P_VARIANCE_WT     IN NUMBER,
                                     P_ACTL_WGT        IN NUMBER)
       RETURN VARCHAR2;

    -- =========================================================================
    -- BLOCK VSSL_BL_ITEMS - DML
    -- =========================================================================
    -- Source: block VSSL_BL_ITEMS insert (no Forms trigger; the new record only carries the query keys) - refused
    --         (D1): a BL item is not created in this form
    -- APEX  : Process "PRE-INSERT" (request CREATE)
    PROCEDURE PRE_INSERT;

    -- Source: block VSSL_BL_ITEMS default UPDATE (Designer table usage: UPD only VARIANCE_STA_CD, VARIANCE_QTY,
    --         VARIANCE_WT) of the open record (TOOLBAR.SAVE / KEY-F5 COMMIT)
    -- APEX  : Process "VSSL_BL_ITEMS UPDATE" (request SAVE)
    PROCEDURE SAVE_ROW (P_PAGE_PK         IN VARCHAR2,
                        P_VARIANCE_STA_CD IN NUMBER,
                        P_VARIANCE_QTY    IN NUMBER,
                        P_VARIANCE_WT     IN NUMBER);

    -- Source: VSSL_BL_ITEMS.KEY-DELREC (CGRI$CHK_VSSL_BL_ITEMS: no delivery / transhipment / declaration / sample /
    --         storage request of the item - CIC_AMSG 5)
    -- APEX  : Process "KEY-DELREC" (request DELETE)
    PROCEDURE KEY_DELREC (P_PAGE_PK IN VARCHAR2);

    -- Source: VSSL_BL_ITEMS.ON-DELETE (:VARIANCE_STA_CD / QTY / WT := NULL instead of the DELETE; Forms posts nothing -
    --         here the three columns are cleared, D2)
    -- APEX  : Process "ON-DELETE" (request DELETE)
    PROCEDURE ON_DELETE (P_PAGE_PK IN VARCHAR2);

    -- =========================================================================
    -- UI LOGIC (comments only, see the body)
    -- =========================================================================
END SPSS2410;
/
SHOW ERRORS

CREATE OR REPLACE PUBLIC SYNONYM SPSS2410 FOR LIB_APX_USR.SPSS2410;
GRANT EXECUTE ON LIB_APX_USR.SPSS2410 TO LIB_USR;
GRANT EXECUTE ON LIB_APX_USR.SPSS2410 TO SECURITY_DEFAULT;
GRANT EXECUTE ON LIB_APX_USR.SPSS2410 TO SECURITY_PROD;
GRANT EXECUTE ON LIB_APX_USR.SPSS2410 TO CUSTOMS;
