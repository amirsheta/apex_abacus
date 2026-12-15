-- =============================================================================
-- Package     : SPSS3120             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS3120.fmb (Oracle Forms 12c, Designer module SPSS3120) - entries (gate-in) of the items of an
--               export sea BL. Master block VSSL_BL_ITEMS (single record, never saved: the user types the keys
--               port / manifest type 2 or 6 / manifest number / BL sequence / item sequence, or picks them from the LOV
--               forms LOV_VSSL_MFSTS, LOV_VSSL_BLS, LOV_VSSL_BL_ITEMS); detail block BL_ITEM_ENTRIES (relation
--               CGFK$BIN_VBI_FK, insert / update / delete): the quantity and weight entered for the item.
--               Side-menu functions DSP_ITEM_ENTRS / DSP_DT_ENTRS / DSP_BL_ENTRS (LOV form LOV_BL_ENTRD_ITEMS) and
--               ENTR_ALL_BL_ITEMS (automatic entry of every item of the BL).
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS, built from f345)
--               page 3120 (SPSS3120: Form region VSSL_BL_ITEMS, key ROWID, fetch only + editable grid BL_ITEM_ENTRIES),
--               search page 312001 (page 0 SEARCH: the BL items); LOV forms LOV_VSSL_MFSTS / LOV_VSSL_BLS /
--               LOV_VSSL_BL_ITEMS = Popup LOVs (LOV_APX.LOV_MANIFEST_*),
--               list dialog 9014 (LOV form LOV_BL_ENTRD_ITEMS)
-- Author      : Claude Code
-- Created     : 2026-12-01
-- Version     : 003
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> f345 HELPERS -> FORM -> BLOCK VSSL_BL_ITEMS (query, record, items, DML) -> BLOCK
--               BL_ITEM_ENTRIES (record, items, DML) -> FUNCTIONS (docs/f345_reference_standard.md §10).
--               No UI state, no session-state reads: every value comes in as a parameter. The open BL item is
--               P0_PAGE_PK (ROWID of VSSL_BL_ITEMS); the Forms SELECT ... INTO of DISP_BL_DATA / DISP_ITEM_DATA is the
--               page submit EXECUTE_QUERY (PRE_QUERY returns the ROWID). The detail rows take their keys from that
--               ROWID (Forms CopyValueFrom VSSL_BL_ITEMS.*).
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P3120_<ITEM> -> P_<ITEM>; application items (P_CURR_PORT_CD,
--               P_CLASS_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID) and grid columns keep their names. Inside SQL a parameter
--               is qualified with its member name.
-- Dates       : MFST_DT / ENTRY_DT are Hijri dates shown as text in FORMS_APX.HIJRI_DATE_FORMAT.
-- Messages    : STR.DISPARBMSG(18, n) = FORMS_APX.ARABIC_MESSAGE / DISPLAY_ARABIC_ERROR (CIC_AMSG table).
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no qualified expressions (18c); no BOOLEAN in SQL;
--               no COMMIT / ROLLBACK (the page commits; SADR_INI's FORMS_DDL('COMMIT') is dropped).
-- Owner       : LIB_APX_USR; public synonym SPSS3120 + EXECUTE grants at the end of this file.
-- Status      : NOT COMPILED. Needs SELECT on VSSL_BLS, VSSL_MFSTS, VSSL_CNTNRS, VSSL_CNTNR_INSPCTS, CNTNR_TYPES,
--               SD_PORTS, SHIPS, SEA_GOODS_TYPES, PKG_TYPES, DECLARATIONS, DCLTN_STATUS, STATS_DCLTNS, CG_REF_CODES,
--               MSG_HDRS, VSSL_BL_ITEMS; SELECT, INSERT, UPDATE, DELETE on BL_ITEM_ENTRIES;
--               EXECUTE on FORMS_APX, ACTIVITY_DB, GNRL, EDI_TRG, LIB_USR.PRTL_NEBRAS_SERVICES.
-- History     : 2026-12-01 Claude Code 001 Initial migration (steps 02 - 04)
--               2026-12-02 Claude Code 002 LOV forms LOV_VSSL_MFSTS / LOV_VSSL_BLS / LOV_VSSL_BL_ITEMS = Popup LOVs on
--               MFST_NBR_PK / BL_SEQ / ITEM_SEQ with Additional Outputs (LOV_APX 017; user request): several
--               manifests of a typed number -> the MFST_NBR_PK Popup LOV opens
--               2026-12-02 Claude Code 003 comments only (user: no _PK item): MFST_NBR is the Popup LOV itself (R = number,
--               no manual entry: a typed number opens the list searched by it; outputs MFST_DT / vessel; cascading
--               MFST_TYPE -> MFST_NBR -> BL_SEQ -> ITEM_SEQ, LOV_APX 021); MFST_NBR_WHEN_VALIDATE_ITEM is not called
--               any more. Previous: rollback/SPSS3120/v002/
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS3120 AS
   -- 004 2026-12-15 Claude Code: links to other form pages send request CALLER_PARAMETERS (SCREEN ENTRY RESET
   --     keeps the caller parameters of the URL; scripts/screen_entry_reset.py)
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '004';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '004';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '004';

   FUNCTION PKG_VERSION
      RETURN VARCHAR2;

   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS3120';
   V_LAST_MODIFY_DT    VARCHAR2 (10) := '15-12-2026';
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
    -- Source: f345 P0_PAGE_PK (key = ROWID of VSSL_BL_ITEMS; URL-safe ROWID of the search page 312001)
    -- APEX  : Process "P0_PAGE_PK CHECK" (Before Header)
    PROCEDURE P0_PAGE_PK_CHECK (P_PAGE_PK IN OUT VARCHAR2);

    -- =========================================================================
    -- FORM
    -- =========================================================================
    -- Source: FORM.WHEN-NEW-FORM-INSTANCE (BL_ITEM_ENTRIES.ENTRY_LOC_CD list by :PARAMETER.P_CLASS_CD: 19 customs
    --         security -> location 1, 22 export section -> locations 2 / 3 with the default 3; :GLOBAL.ENTRY_DT /
    --         ENTRY_SEQ / LAST_QTY / LAST_WT := NULL / 0 are not needed). The list itself is the validation
    --         ENTRY_LOC_CD VALIDATION (D3).
    -- APEX  : Process "WHEN-NEW-FORM-INSTANCE" (Before Header): default of the grid column ENTRY_LOC_CD
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_CLASS_CD          IN     NUMBER,
                                      P_ENTRY_LOC_DEFAULT    OUT NUMBER);

    -- =========================================================================
    -- BLOCK VSSL_BL_ITEMS - query
    -- =========================================================================
    -- Source: EXECUTE_QUERY of the typed keys (DISP_BL_DATA / DISP_ITEM_DATA SELECT ... INTO): the ROWID of the BL item
    --         or NULL (FRM-40301)
    -- APEX  : Process "EXECUTE-QUERY" (After Submit, request EXECUTE_QUERY): :P0_PAGE_PK := PRE_QUERY(...)
    FUNCTION PRE_QUERY (P_PORT_CD   IN NUMBER,
                        P_MFST_TYPE IN NUMBER,
                        P_MFST_NBR  IN NUMBER,
                        P_MFST_DT   IN VARCHAR2,
                        P_BL_SEQ    IN NUMBER,
                        P_ITEM_SEQ  IN NUMBER)
       RETURN VARCHAR2;

    -- Source: VSSL_BL_ITEMS.POST-QUERY (declaration / statistical declaration of the BL; CGFK$QRY_VSSL_BL_ITEMS_VBI_VC_
    --         container, _VBI_VB_ BL / vessel / port, _VBI_SGT goods type, _VBI_PT_ package type; NO_DATA_FOUND ->
    --         Des$Form_errors.PUSH 'E' without a failure) = DISP_BL_DATA + DISP_ITEM_DATA of a typed key
    -- APEX  : Process "POST-QUERY" (Before Header, a record is open)
    PROCEDURE POST_QUERY (P_PORT_CD                   IN     NUMBER,
                          P_MFST_TYPE                 IN     NUMBER,
                          P_MFST_NBR                  IN     NUMBER,
                          P_MFST_DT                   IN     VARCHAR2,
                          P_BL_SEQ                    IN     NUMBER,
                          P_CNTNR_SEQ                 IN     NUMBER,
                          P_GDS_TYPE_CD               IN     NUMBER,
                          P_PKG_TYPE_CD               IN     NUMBER,
                          P_L_CNTT_CNTNR_TYPE            OUT VARCHAR2,
                          P_L_VC_CNTNR_TYPE_CD           OUT NUMBER,
                          P_L_VC_CNTNR_MRK               OUT VARCHAR2,
                          P_L_SHP_VSSL_ARBC_NAME         OUT VARCHAR2,
                          P_L_SDP_PORT_NAME              OUT VARCHAR2,
                          P_L_VM_SHIP_CD                 OUT NUMBER,
                          P_L_VB_DCLTN_ISN               OUT NUMBER,
                          P_L_VB_STATS_DCLTN_ISN         OUT NUMBER,
                          P_L_VB_BL_NBR                  OUT VARCHAR2,
                          P_L_VB_BL_STG_CD               OUT NUMBER,
                          P_L_SGT_GDS_TYPE_DESC          OUT VARCHAR2,
                          P_L_SGT_MARK_REQ               OUT NUMBER,
                          P_L_PT_PKG_TYPE_DESC           OUT VARCHAR2,
                          P_L_DCLTN_DCLTN_NBR            OUT NUMBER,
                          P_L_DCLTN_DCLTN_DT             OUT VARCHAR2,
                          P_L_DCLTN_DCLTN_STA_CD         OUT NUMBER,
                          P_L_DCLTN_ST_STA_DESC    OUT VARCHAR2,
                          P_PRINT_CNT                    OUT NUMBER,
                          P_L_DCLTN_EDI_STA_CD           OUT NUMBER);

    -- =========================================================================
    -- BLOCK VSSL_BL_ITEMS - record
    -- =========================================================================
    -- Source: VSSL_BL_ITEMS.WHEN-CREATE-RECORD (:PORT_CD := :PARAMETER.P_CURR_PORT_CD + port name; PORT_CD not
    --         entrable)
    -- APEX  : Process "WHEN-CREATE-RECORD" (Before Header, no record open)
    PROCEDURE WHEN_CREATE_RECORD (P_CURR_PORT_CD    IN     NUMBER,
                                  P_PORT_CD            OUT NUMBER,
                                  P_L_SDP_PORT_NAME    OUT VARCHAR2);

    -- Source: VSSL_BL_ITEMS.WHEN-NEW-RECORD-INSTANCE (DSP_QTYS + BL / declaration checks 18-218 / 995 / 996 / 997 ->
    --         MAKE_BLOCK_QUERY_ONLY('BL_ITEM_ENTRIES')) + BL_ITEM_ENTRIES.WHEN-NEW-RECORD-INSTANCE (24HOURSEXP:
    --         declaration not received -> TERMINATE_FUN; the same checks with declaration status 17 / EDI 2).
    --         P_ENTRIES_LOCKED = the alert text of the first failing check (the grid is then read only), else NULL.
    -- APEX  : Process "WHEN-NEW-RECORD-INSTANCE" (Before Header, a record is open)
    PROCEDURE WHEN_NEW_RECORD_INSTANCE (P_PAGE_PK        IN     VARCHAR2,
                                        P_TOT_ENTRD_QTY     OUT NUMBER,
                                        P_REST_QTY          OUT NUMBER,
                                        P_TOT_ENTRD_WT      OUT NUMBER,
                                        P_REST_WT           OUT NUMBER,
                                        P_ENTRIES_LOCKED    OUT VARCHAR2);

    -- =========================================================================
    -- BLOCK VSSL_BL_ITEMS - items (navigation order)
    -- =========================================================================
    -- Source: VSSL_BL_ITEMS.MFST_NBR.WHEN-VALIDATE-ITEM (no manifest of the port / type with that number -> 18-570);
    --         error text or NULL
    -- APEX  : Validation "MFST_NBR VALIDATION" (request EXECUTE_QUERY)
    FUNCTION MFST_NBR_VALIDATION (P_PORT_CD   IN NUMBER,
                                  P_MFST_TYPE IN NUMBER,
                                  P_MFST_NBR  IN NUMBER)
       RETURN VARCHAR2;

    -- Source: VSSL_BL_ITEMS.MFST_NBR.WHEN-VALIDATE-ITEM (one manifest -> MFST_DT + vessel name; several and no date ->
    --         CALL_MFSTS_LOV, P_MFST_EXISTS = M)
    -- APEX  : not called since version 003 - the Popup LOV P3120_MFST_NBR has no manual entry (the number repeats), so
    --         the manifest is always a chosen row whose date / vessel are Additional Outputs. Kept as the trace of the
    --         Forms trigger (the 18-570 check runs in MFST_NBR_VALIDATION).
    PROCEDURE MFST_NBR_WHEN_VALIDATE_ITEM (P_PORT_CD              IN     NUMBER,
                                           P_MFST_TYPE            IN     NUMBER,
                                           P_MFST_NBR             IN     NUMBER,
                                           P_MFST_DT              IN OUT VARCHAR2,
                                           P_L_SHP_VSSL_ARBC_NAME    OUT VARCHAR2,
                                           P_MFST_EXISTS             OUT VARCHAR2);

    -- Source: VSSL_BL_ITEMS.BL_SEQ.WHEN-VALIDATE-ITEM -> DISP_BL_DATA (the BL and its first item; NO_DATA_FOUND ->
    --         18-440); error text or NULL
    -- APEX  : Validation "BL_SEQ VALIDATION" (request EXECUTE_QUERY)
    FUNCTION BL_SEQ_VALIDATION (P_PORT_CD   IN NUMBER,
                                P_MFST_TYPE IN NUMBER,
                                P_MFST_NBR  IN NUMBER,
                                P_MFST_DT   IN VARCHAR2,
                                P_BL_SEQ    IN NUMBER)
       RETURN VARCHAR2;

    -- Source: VSSL_BL_ITEMS.BL_SEQ.WHEN-VALIDATE-ITEM / BL_SEQ.KEY-LISTVAL -> DISP_BL_DATA (:ITEM_SEQ := the first item
    --         of the BL); P_BL_EXISTS = Y -> Submit EXECUTE_QUERY (the item is then checked by ITEM_SEQ VALIDATION)
    -- APEX  : DA "BL_SEQ WHEN-VALIDATE-ITEM" (FOS)
    PROCEDURE BL_SEQ_WHEN_VALIDATE_ITEM (P_PORT_CD   IN     NUMBER,
                                         P_MFST_TYPE IN     NUMBER,
                                         P_MFST_NBR  IN     NUMBER,
                                         P_MFST_DT   IN     VARCHAR2,
                                         P_BL_SEQ    IN     NUMBER,
                                         P_ITEM_SEQ     OUT NUMBER,
                                         P_BL_EXISTS    OUT VARCHAR2);

    -- Source: VSSL_BL_ITEMS.ITEM_SEQ.WHEN-VALIDATE-ITEM (BL / declaration checks 18-218 / 995 / 996 / 997, then
    --         DISP_ITEM_DATA: NO_DATA_FOUND -> 18-440); error text or NULL
    -- APEX  : Validation "ITEM_SEQ VALIDATION" (request EXECUTE_QUERY)
    FUNCTION ITEM_SEQ_VALIDATION (P_PORT_CD   IN NUMBER,
                                  P_MFST_TYPE IN NUMBER,
                                  P_MFST_NBR  IN NUMBER,
                                  P_MFST_DT   IN VARCHAR2,
                                  P_BL_SEQ    IN NUMBER,
                                  P_ITEM_SEQ  IN NUMBER)
       RETURN VARCHAR2;

    -- Source: VSSL_BL_ITEMS.ITEM_SEQ.WHEN-VALIDATE-ITEM / KEY-LISTVAL (CALL_BL_ITEMS_LOV -> DISP_ITEM_DATA);
    --         P_ITEM_EXISTS = Y -> Submit EXECUTE_QUERY
    -- APEX  : DA "ITEM_SEQ WHEN-VALIDATE-ITEM" (FOS)
    PROCEDURE ITEM_SEQ_WHEN_VALIDATE_ITEM (P_PORT_CD     IN     NUMBER,
                                           P_MFST_TYPE   IN     NUMBER,
                                           P_MFST_NBR    IN     NUMBER,
                                           P_MFST_DT     IN     VARCHAR2,
                                           P_BL_SEQ      IN     NUMBER,
                                           P_ITEM_SEQ    IN     NUMBER,
                                           P_ITEM_EXISTS    OUT VARCHAR2);

    -- =========================================================================
    -- BLOCK VSSL_BL_ITEMS - DML
    -- =========================================================================
    -- Source: KEY-DELREC on VSSL_BL_ITEMS (Delete Allowed = false: FRM-40510 / ON-ERROR 'ليس لديك صلاحية الحذف') -
    --         refused; an entry is deleted in the grid BL_ITEM_ENTRIES (row action + SAVE)
    -- APEX  : Process "KEY-DELREC" (request DELETE)
    PROCEDURE KEY_DELREC;

    -- =========================================================================
    -- BLOCK BL_ITEM_ENTRIES - items (grid columns)
    -- =========================================================================
    -- Source: FORM.WHEN-NEW-FORM-INSTANCE ENTRY_LOC_CD list (class 19 -> 1, class 22 -> 2 / 3) - D3; error text or NULL
    -- APEX  : Validation "BL_ITEM_ENTRIES ENTRY_LOC_CD VALIDATION" (grid row)
    FUNCTION ENTRY_LOC_CD_VALIDATION (P_CLASS_CD   IN NUMBER,
                                      ENTRY_LOC_CD IN NUMBER)
       RETURN VARCHAR2;

    -- Source: BL_ITEM_ENTRIES.ENTRY_TYPE_CD.WHEN-VALIDATE-ITEM (name > 30 bytes: ENTRY_TYPE_CD_WHEN_VALIDATE_ITEM -
    --         WHEN_ dropped): full container (1) -> ENTRD_QTY := REST_QTY, ENTRD_WT := REST_WT
    -- APEX  : DA "BL_ITEM_ENTRIES ENTRY_TYPE_CD WHEN-VALIDATE-ITEM" (native Execute Server-side Code on the column)
    PROCEDURE ENTRY_TYPE_CD_VALIDATE_ITEM (P_PAGE_PK     IN     VARCHAR2,
                                           ENTRY_TYPE_CD IN     NUMBER,
                                           ENTRD_QTY     IN OUT NUMBER,
                                           ENTRD_WT      IN OUT NUMBER);

    -- Source: BL_ITEM_ENTRIES.ENTRD_QTY.WHEN-VALIDATE-ITEM (> REST_QTY + :GLOBAL.LAST_QTY -> 18-211; <= 0 -> 18-212)
    --         with LAST_QTY = the stored quantity of the row (ENTRD_QTY.WHEN-NEW-ITEM-INSTANCE); error text or NULL
    -- APEX  : Validation "BL_ITEM_ENTRIES ENTRD_QTY VALIDATION" (grid row) + the column DA
    FUNCTION ENTRD_QTY_VALIDATION (P_PAGE_PK IN VARCHAR2,
                                   ROW_ID    IN VARCHAR2,
                                   ENTRD_QTY IN NUMBER)
       RETURN VARCHAR2;

    -- Source: BL_ITEM_ENTRIES.ENTRD_QTY.WHEN-VALIDATE-ITEM (check; = REST_QTY -> ENTRD_WT := REST_WT; < ACTL_QTY ->
    --         ENTRY_TYPE_CD := 2)
    -- APEX  : DA "BL_ITEM_ENTRIES ENTRD_QTY WHEN-VALIDATE-ITEM" (native Execute Server-side Code on the column)
    PROCEDURE ENTRD_QTY_WHEN_VALIDATE_ITEM (P_PAGE_PK     IN     VARCHAR2,
                                            ROW_ID        IN     VARCHAR2,
                                            ENTRD_QTY     IN     NUMBER,
                                            ENTRD_WT      IN OUT NUMBER,
                                            ENTRY_TYPE_CD IN OUT NUMBER);

    -- Source: BL_ITEM_ENTRIES.ENTRD_WT.WHEN-VALIDATE-ITEM (> REST_WT + :GLOBAL.LAST_WT -> 18-213; <= 0 for a user
    --         that is not customs security (P_CLASS_CD <> 19) -> 18-214); error text or NULL
    -- APEX  : Validation "BL_ITEM_ENTRIES ENTRD_WT VALIDATION" (grid row) + the column DA
    FUNCTION ENTRD_WT_VALIDATION (P_PAGE_PK  IN VARCHAR2,
                                  ROW_ID     IN VARCHAR2,
                                  ENTRD_WT   IN NUMBER,
                                  P_CLASS_CD IN NUMBER)
       RETURN VARCHAR2;

    -- Source: BL_ITEM_ENTRIES.ENTRD_WT.WHEN-VALIDATE-ITEM (check; = REST_WT -> ENTRD_QTY := REST_QTY)
    -- APEX  : DA "BL_ITEM_ENTRIES ENTRD_WT WHEN-VALIDATE-ITEM" (native Execute Server-side Code on the column)
    PROCEDURE ENTRD_WT_WHEN_VALIDATE_ITEM (P_PAGE_PK  IN     VARCHAR2,
                                           ROW_ID     IN     VARCHAR2,
                                           ENTRD_WT   IN     NUMBER,
                                           P_CLASS_CD IN     NUMBER,
                                           ENTRD_QTY  IN OUT NUMBER);

    -- =========================================================================
    -- BLOCK BL_ITEM_ENTRIES - record
    -- =========================================================================
    -- Source: BL_ITEM_ENTRIES.WHEN-VALIDATE-RECORD (name > 30 bytes: BL_ITEM_ENTRIES_WHEN_VALIDATE_RECORD - WHEN_ dropped,
    --         block part shortened): the whole remaining weight with another quantity, or the whole remaining quantity
    --         with another weight -> error; error text or NULL
    -- APEX  : Validation "BL_ITEM_ENTRIES WHEN-VALIDATE-RECORD" (grid row)
    FUNCTION BL_ENTRIES_VALIDATE_RECORD (P_PAGE_PK IN VARCHAR2,
                                         ROW_ID    IN VARCHAR2,
                                         ENTRD_QTY IN NUMBER,
                                         ENTRD_WT  IN NUMBER)
       RETURN VARCHAR2;

    -- =========================================================================
    -- BLOCK BL_ITEM_ENTRIES - DML
    -- =========================================================================
    -- Source: block BL_ITEM_ENTRIES DML (Designer table usage: INS all key columns, UPD ENTRY_LOC_CD / ENTRY_TYPE_CD /
    --         ENTRD_QTY / ENTRD_WT / ENTRY_RMRKS) with PRE-INSERT (ENTRY_DT := HIJDATE.Cur_Hij_Date, ENTRY_SEQ := MAX + 1
    --         of the day, activity 18-24-1), PRE-UPDATE (activity 18-24-2), PRE-DELETE (activity 18-24-3); the master keys
    --         come from the open item (CopyValueFrom VSSL_BL_ITEMS.*)
    -- APEX  : Process "BL_ITEM_ENTRIES - Save Interactive Grid Data" (IG DML, PL/SQL code per row)
    PROCEDURE BL_ITEM_ENTRIES_SAVE_ROW (APEX$ROW_STATUS  IN VARCHAR2,
                                        ROW_ID           IN VARCHAR2,
                                        P_PAGE_PK        IN VARCHAR2,
                                        ENTRY_LOC_CD     IN NUMBER,
                                        ENTRY_TYPE_CD    IN NUMBER,
                                        ENTRD_QTY        IN NUMBER,
                                        ENTRD_WT         IN NUMBER,
                                        ENTRY_RMRKS      IN VARCHAR2,
                                        P_CURR_PORT_CD   IN NUMBER,
                                        SSO_APP_USER     IN VARCHAR2,
                                        P_GLOBAL_V_WS_ID IN VARCHAR2);

    -- Source: BL_ITEM_ENTRIES.POST-INSERT (SADR_INI: Tabadul DECINI message of a received declaration + activity
    --         21-1-166; X-ray notice when the container of the item has inspection action 5 / result 9) - runs after the
    --         grid save when the save inserted a row; P_MESSAGE = the success message (+ the X-ray notice)
    -- APEX  : Process "BL_ITEM_ENTRIES POST-INSERT" (After Submit, after the grid save)
    PROCEDURE BL_ITEM_ENTRIES_POST_INSERT (P_PAGE_PK        IN     VARCHAR2,
                                           P_CURR_PORT_CD   IN     NUMBER,
                                           SSO_APP_USER     IN     VARCHAR2,
                                           P_GLOBAL_V_WS_ID IN     VARCHAR2,
                                           P_MESSAGE           OUT VARCHAR2);

    -- =========================================================================
    -- FUNCTIONS (side menu)
    -- =========================================================================
    -- Source: TMPLT EXECUTE_FUNCTION + PU EXEC_FUNS (ADJ_FUNS is NULL: every function enabled; CALL_ENTRD_ITEMS_LOV
    --         needs the BL; ENTR_ALL_BL_ITEMS asks STR.DISPARBMSG(18, 209, 'CONFIRM')): P_CONFIRM_TEXT or NULL
    -- APEX  : DA "<code> EXECUTE-FUNCTION" (FOS), then apex.message.confirm
    PROCEDURE CHECK_FUNCTION (FUNCTION_CODE  IN     VARCHAR2,
                              P_PAGE_PK      IN     VARCHAR2,
                              P_CONFIRM_TEXT    OUT VARCHAR2);

    -- Source: PU EXEC_FUNS DSP_ITEM_ENTRS / DSP_DT_ENTRS / DSP_BL_ENTRS -> CALL_ENTRD_ITEMS_LOV (LOV form
    --         LOV_BL_ENTRD_ITEMS = list dialog 9014: P_CALL_TARGET DIALOG); ENTR_ALL_BL_ITEMS -> SUBMIT (EXEC_FUNS)
    -- APEX  : DA "FUNCTION CONFIRMED" (FOS)
    PROCEDURE CALL_FUNCTION (FUNCTION_CODE   IN     VARCHAR2,
                             P_PAGE_PK       IN     VARCHAR2,
                             P_ENTRY_ROW_ID  IN     VARCHAR2,
                             APP_ID          IN     NUMBER,
                             P_CALL_URL         OUT VARCHAR2,
                             P_CALL_TARGET      OUT VARCHAR2);

    -- Source: PU EXEC_FUNS ENTR_ALL_BL_ITEMS -> PU ENTR_ALL_BL_ITEMS (one entry ENTRY_SEQ 1, type 2, location 3,
    --         quantity / weight = ACTL_QTY / ACTL_WGT for every item of the BL without an entry; activity 18-24-1)
    -- APEX  : Process "EXECUTE-FUNCTION" (After Submit, request EXECUTE_FUNCTION)
    PROCEDURE EXEC_FUNS (FUNCTION_CODE    IN     VARCHAR2,
                         P_PAGE_PK        IN     VARCHAR2,
                         P_CURR_PORT_CD   IN     NUMBER,
                         SSO_APP_USER     IN     VARCHAR2,
                         P_GLOBAL_V_WS_ID IN     VARCHAR2,
                         P_MESSAGE           OUT VARCHAR2);
END SPSS3120;
/
SHOW ERRORS

CREATE OR REPLACE PUBLIC SYNONYM SPSS3120 FOR LIB_APX_USR.SPSS3120;
GRANT EXECUTE ON LIB_APX_USR.SPSS3120 TO LIB_USR;
GRANT EXECUTE ON LIB_APX_USR.SPSS3120 TO SECURITY_DEFAULT;
GRANT EXECUTE ON LIB_APX_USR.SPSS3120 TO SECURITY_PROD;
GRANT EXECUTE ON LIB_APX_USR.SPSS3120 TO CUSTOMS;
