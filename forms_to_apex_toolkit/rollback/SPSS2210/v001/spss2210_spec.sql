-- =============================================================================
-- Package     : SPSS2210             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS2210.fmb (Oracle Forms 12c, Designer module SPSS2210 "PREPARE DATA OF TRANSFERRED SHIPMENTS
--               VOYAGE" - رحلات نقل البضائع بين الجمارك البحرية والميناء الجاف): the voyage / transfer letter
--               SHPMTS_TRNFR_LETRS (master, single record), and on the tab canvas CG$M_TAB_1 its transfer manifests
--               SHPMTS_TRNFR_MFSTS, the transferred BL items SHPMTS_TRNFR_ITEMS of the current manifest, the container
--               attach / detach (control block DUMMY + SHPMTS_TRNFR_ITEMS_CNTNR) and the transport methods TRNFR_MTHDS
--               (Designer block synchronisation CGBS$, no Forms relation; the joins are in the block comments)
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS, built from f345)
--               page 2210 (header Form region + Tabs Container with 4 read-only grids and the container entry),
--               search page 221001, modal Form dialogs 221002 SHPMTS_TRNFR_MFSTS, 221003 SHPMTS_TRNFR_ITEMS,
--               221004 TRNFR_MTHDS
-- Author      : Claude Code
-- Created     : 2026-12-01
-- Version     : 001 (phase 1 of 2: header, the four tab blocks, DML and checks; the side-menu functions of
--               PU ADJ_FUNS / EXEC_FUNS are phase 2)
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> f345 HELPERS -> FORM LEVEL -> BLOCK SHPMTS_TRNFR_LETRS -> BLOCK SHPMTS_TRNFR_MFSTS ->
--               BLOCK SHPMTS_TRNFR_ITEMS -> BLOCKS DUMMY / SHPMTS_TRNFR_ITEMS_CNTNR -> BLOCK TRNFR_MTHDS
--               (docs/f345_reference_standard.md §10). No UI state, no session-state reads: every value comes in as a
--               parameter. The open voyage is P0_PAGE_PK (ROWID of SHPMTS_TRNFR_LETRS).
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P2210_<ITEM> -> P_<ITEM>; application items keep their names.
--               Inside SQL a parameter is qualified with its member name.
-- Dates       : VYG_DT, TRNF_LETR_DT, VYG_ARVL_DT, VYG_UNLD_DT, VYG_MFST_DT, VSSL_MFST_DT, LETR_DATE are Hijri dates
--               (CGSO$HDATE_ARB) shown as text in FORMS_APX.HIJRI_DATE_FORMAT; parameters carry that text.
-- Messages    : STR.DISPARBMSG(18, n) = FORMS_APX.ARABIC_MESSAGE / DISPLAY_ARABIC_ERROR (CIC_AMSG table);
--               STR.DISPALERT texts verbatim.
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no qualified expressions (18c); no BOOLEAN in SQL;
--               no COMMIT / ROLLBACK (the page commits).
-- Owner       : LIB_APX_USR; public synonym SPSS2210 + EXECUTE grants at the end of this file.
-- Status      : NOT COMPILED. Needs SELECT / INSERT / UPDATE on SHPMTS_TRNFR_LETRS, SHPMTS_TRNFR_MFSTS, TRNFR_MTHDS;
--               SELECT / INSERT / DELETE on SHPMTS_TRNFR_ITEMS; SELECT / UPDATE on VSSL_BLS, VSSL_BL_ITEMS; SELECT on
--               VSSL_MFSTS, VSSL_CNTNRS, CNTNR_TYPES, BL_OWNERS, SHPG_AGNTS, SHIPS, SD_PORTS, SEA_GOODS_TYPES,
--               SC_PORT_SETTING; EXECUTE on ACTIVITY_DB, SEA_SHPMT, REVENUE, HIJDATE_DB, FORMS_APX.
-- History     : 2026-12-01 Claude Code 001 Initial migration (steps 02 - 04), phase 1
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS2210 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';

   FUNCTION PKG_VERSION
      RETURN VARCHAR2;

   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS2210';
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
    -- APEX  : Process "P0_PAGE_PK CHECK" (Before Header, page 2210). P0_PAGE_PK = ROWID of the SHPMTS_TRNFR_LETRS row
    --         (URL-safe from page 221001 or PRE_QUERY); anything else is cleared.
    PROCEDURE P0_PAGE_PK_CHECK (P_PAGE_PK IN OUT VARCHAR2);

    -- Source: copy-value-from SHPMTS_TRNFR_LETRS.SRCE_PORT_CD / VYG_NBR / VYG_DT of a new detail row (Designer join
    --         condition of SHPMTS_TRNFR_MFSTS, TRNFR_MTHDS).
    -- APEX  : Process "VOYAGE CONTEXT" (Before Header, dialogs 221002 / 221004, new row).
    PROCEDURE VOYAGE_CONTEXT (P_PAGE_PK      IN     VARCHAR2,
                              P_SRCE_PORT_CD    OUT NUMBER,
                              P_VYG_NBR         OUT NUMBER,
                              P_VYG_DT          OUT VARCHAR2);

    -- Source: Forms CREATE_RECORD in the block of the current tab page (toolbar INSERT_RECORD).
    -- APEX  : DA "<BLOCK> CREATE-RECORD" (FOS, page 2210): URL of the dialog of P_BLOCK for a new row; the items dialog
    --         needs the transfer manifest selected in the manifests grid ('اختر مانفيست النقل ...' when none).
    PROCEDURE OPEN_DIALOG (P_BLOCK        IN     VARCHAR2,
                           P_PAGE_PK      IN     VARCHAR2,
                           P_VYG_MFST_NBR IN     NUMBER,
                           P_VYG_MFST_DT  IN     VARCHAR2,
                           APP_ID         IN     NUMBER,
                           P_CALL_URL        OUT VARCHAR2);

    -- =========================================================================
    -- FORM LEVEL
    -- =========================================================================
    -- Source: SHPMTS_TRNFR_LETRS.WHEN-NEW-RECORD-INSTANCE (new record): :PARAMETER.P_VYG_OPRTN = 1 (prepare voyage)
    --         -> SRCE_PORT_CD := P_CURR_PORT_CD, else (maintain the voyage in the destination port, default 2)
    --         DEST_PORT_CD := P_CURR_PORT_CD; FILL_PORT_FLDS; VYG_STA_CD default 1.
    -- APEX  : Process "WHEN-CREATE-RECORD" (Before Header, page 2210, no record).
    PROCEDURE WHEN_CREATE_RECORD (P_VYG_OPRTN       IN     NUMBER,
                                  P_CURR_PORT_CD    IN     NUMBER,
                                  P_SRCE_PORT_CD    IN OUT NUMBER,
                                  P_DEST_PORT_CD    IN OUT NUMBER,
                                  P_VYG_PORT_NAME      OUT VARCHAR2,
                                  P_DEST_PORT_NAME     OUT VARCHAR2,
                                  P_VYG_STA_CD      IN OUT NUMBER);

    -- Source: PU CHK_USR_STAT (rights of the blocks by voyage status and user type; MAKE_BLOCK_FULL_OPERATION =
    --         insert / update / delete). Insert is allowed in every case; Y / N flags:
    --         P_HEADER_UPDATE  update of SHPMTS_TRNFR_LETRS
    --         P_DETAILS_CHANGE update / delete of SHPMTS_TRNFR_MFSTS, delete of SHPMTS_TRNFR_ITEMS and
    --                          SHPMTS_TRNFR_ITEMS_CNTNR (container detach)
    -- APEX  : Process "CHK_USR_STAT" (Before Header, page 2210): add buttons, Read Only conditions, detach button.
    PROCEDURE CHK_USR_STAT (P_PAGE_PK        IN     VARCHAR2,
                            V_USR_TYPE       IN     NUMBER,
                            P_HEADER_UPDATE     OUT VARCHAR2,
                            P_DETAILS_CHANGE    OUT VARCHAR2);

    -- =========================================================================
    -- BLOCK SHPMTS_TRNFR_LETRS (master)
    -- =========================================================================
    -- Source: CHK_USR_STAT MAKE_BLOCK_FULL_OPERATION('SHPMTS_TRNFR_LETRS', TRUE, FALSE, FALSE) (FRM-40200).
    -- APEX  : Validation "SHPMTS_TRNFR_LETRS UPDATE" (page 2210, request SAVE).
    FUNCTION HEADER_UPDATE_VALIDATION (P_PAGE_PK  IN VARCHAR2,
                                       V_USR_TYPE IN NUMBER)
       RETURN VARCHAR2;

    -- Source: SHPMTS_TRNFR_LETRS.SRCE_PORT_CD.WHEN-VALIDATE-ITEM (active port; CGFK$CHK_SHPMTS_TRNFR_LETRS2).
    -- APEX  : Validation "SRCE_PORT_CD VALIDATION" + DA "SRCE_PORT_CD WHEN-VALIDATE-ITEM".
    FUNCTION SRCE_PORT_CD_VALIDATION (P_SRCE_PORT_CD IN NUMBER)
       RETURN VARCHAR2;

    -- Source: same trigger, the port name (VYG_PORT_NAME). Name without WHEN_ (> 30 bytes).
    -- APEX  : DA "SRCE_PORT_CD WHEN-VALIDATE-ITEM" (FOS).
    PROCEDURE SRCE_PORT_CD_VALIDATE_ITEM (P_SRCE_PORT_CD  IN     NUMBER,
                                          P_VYG_PORT_NAME    OUT VARCHAR2);

    -- Source: SHPMTS_TRNFR_LETRS.DEST_PORT_CD.WHEN-VALIDATE-ITEM (PU DISP_DEST_PORT_NM, CGFK$CHK_SHPMTS_TRNFR_LETRS_TV).
    -- APEX  : Validation "DEST_PORT_CD VALIDATION" + DA "DEST_PORT_CD WHEN-VALIDATE-ITEM".
    FUNCTION DEST_PORT_CD_VALIDATION (P_DEST_PORT_CD IN NUMBER)
       RETURN VARCHAR2;

    -- Source: same trigger, the port name (DEST_PORT_NAME). Name without WHEN_ (> 30 bytes).
    PROCEDURE DEST_PORT_CD_VALIDATE_ITEM (P_DEST_PORT_CD   IN     NUMBER,
                                          P_DEST_PORT_NAME    OUT VARCHAR2);

    -- Source: SHPMTS_TRNFR_LETRS.VYG_NBR.WHEN-VALIDATE-ITEM: voyages of the port with the number:
    --         0 -> 18-44, 1 -> query it (P_VYG_EXISTS = Y), > 1 -> CALL_TRNFR_VYGS_LOV (M = search page 221001).
    -- APEX  : DA "VYG_NBR WHEN-VALIDATE-ITEM" (FOS; Submit EXECUTE_QUERY when Y, the search dialog when M).
    PROCEDURE VYG_NBR_WHEN_VALIDATE_ITEM (P_SRCE_PORT_CD IN     NUMBER,
                                          P_VYG_NBR      IN     NUMBER,
                                          P_VYG_EXISTS      OUT VARCHAR2);

    -- Source: VYG_NBR.WHEN-VALIDATE-ITEM (V_COUNT = 1) + VYG_DT.WHEN-NEW-ITEM-INSTANCE + PRE-QUERY (EXECUTE_QUERY of
    --         the voyage with the typed number). Returns the ROWID (NULL when not exactly one voyage).
    -- APEX  : Process "EXECUTE-QUERY" (After Submit, request EXECUTE_QUERY) -> P0_PAGE_PK.
    FUNCTION PRE_QUERY (P_SRCE_PORT_CD IN NUMBER,
                        P_VYG_NBR      IN NUMBER)
       RETURN VARCHAR2;

    -- Source: SHPMTS_TRNFR_LETRS.VYG_DT.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE; more than 5 days after today ->
    --         18-46).
    -- APEX  : Validation "VYG_DT VALIDATION" + DA "VYG_DT WHEN-VALIDATE-ITEM".
    FUNCTION VYG_DT_VALIDATION (P_VYG_DT IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: same trigger: more than 60 days before today -> STR.DISPARBMSG(18,247,'ERROR') without RAISE (warning).
    -- APEX  : DA "VYG_DT WHEN-VALIDATE-ITEM" (FOS) -> P2210_VYG_DT_WARNING (shown by one line of JavaScript).
    PROCEDURE VYG_DT_WHEN_VALIDATE_ITEM (P_VYG_DT         IN     VARCHAR2,
                                         P_VYG_DT_WARNING    OUT VARCHAR2);

    -- Source: SHPMTS_TRNFR_LETRS.VYG_UNLD_DT.WHEN-VALIDATE-ITEM (Hijri date; arrival after unloading -> 18-49).
    --         (VYG_ARVL_DT.WHEN-VALIDATE-ITEM: Hijri check only, its date rules are commented out.)
    -- APEX  : Validation "VYG_UNLD_DT VALIDATION" + DA "VYG_UNLD_DT WHEN-VALIDATE-ITEM".
    FUNCTION VYG_UNLD_DT_VALIDATION (P_VYG_ARVL_DT IN VARCHAR2,
                                     P_VYG_UNLD_DT IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SHPMTS_TRNFR_LETRS.POST-QUERY (DISP_DEST_PORT_NM, DSP_TOTALS, CGFK$QRY_SHPMTS_TRNFR_LETRS_TV / 2).
    -- APEX  : Process "POST-QUERY" (Before Header, page 2210, record).
    PROCEDURE POST_QUERY (P_SRCE_PORT_CD   IN     NUMBER,
                          P_VYG_NBR        IN     NUMBER,
                          P_VYG_DT         IN     VARCHAR2,
                          P_DEST_PORT_CD   IN     NUMBER,
                          P_VYG_PORT_NAME     OUT VARCHAR2,
                          P_DEST_PORT_NAME    OUT VARCHAR2,
                          P_TOT_VYG_MFSTS     OUT NUMBER,
                          P_TOT_BLS           OUT NUMBER,
                          P_TOT_CNTNRS        OUT NUMBER,
                          P_TOT_CHASIH        OUT NUMBER);

    -- Source: SHPMTS_TRNFR_LETRS.PRE-INSERT: no voyage through the customs system after SC_PORT_SETTING
    --         EDI_TRFMAF_STRT_DT; fiscal year start (REVENUE.GET_FISCAL_YEAR_START); VYG_NBR := MAX + 1 of the
    --         fiscal year for the user's port; ACTIVITY 18-12-1.
    -- APEX  : Process "PRE-INSERT" (After Submit, request CREATE, before Process form).
    PROCEDURE PRE_INSERT (P_SRCE_PORT_CD    IN     NUMBER,
                          P_VYG_NBR         IN OUT NUMBER,
                          P_VYG_DT          IN     VARCHAR2,
                          P_CURR_PORT_CD    IN     NUMBER,
                          SSO_APP_USER      IN     VARCHAR2,
                          P_GLOBAL_V_WS_ID  IN     VARCHAR2);

    -- Source: SHPMTS_TRNFR_LETRS.PRE-UPDATE (ACTIVITY 18-12-2 when not from EXEC_FUNS; EDI voyage ->
    --         SEA_SHPMT.ENABLE_MAFAME).
    -- APEX  : Process "PRE-UPDATE" (After Submit, request SAVE).
    PROCEDURE PRE_UPDATE (P_SRCE_PORT_CD    IN     NUMBER,
                          P_VYG_NBR         IN     NUMBER,
                          P_VYG_DT          IN     VARCHAR2,
                          P_EDI_ACCOUNT_ID  IN     VARCHAR2,
                          P_CURR_PORT_CD    IN     NUMBER,
                          SSO_APP_USER      IN     VARCHAR2,
                          P_GLOBAL_V_WS_ID  IN     VARCHAR2);

    -- Source: SHPMTS_TRNFR_LETRS.POST-UPDATE (SEA_SHPMT.DISABLE_MAFAME).
    -- APEX  : Process "POST-UPDATE" (After Submit, request SAVE, after Process form).
    PROCEDURE POST_UPDATE;

    -- Source: block SHPMTS_TRNFR_LETRS Delete Allowed = false (FRM-41049).
    -- APEX  : Process "PRE-DELETE" (After Submit, page 0 request DELETE).
    PROCEDURE PRE_DELETE;

    -- =========================================================================
    -- BLOCK SHPMTS_TRNFR_MFSTS (transfer manifests, dialog 221002)
    -- =========================================================================
    -- Source: SHPMTS_TRNFR_MFSTS.WHEN-NEW-RECORD-INSTANCE (CHK_VYG_MFST_DTLS_EXIST: VSSL_MFST_NBR not entrable when
    --         items exist) + CHK_USR_STAT rights. Y / N flags.
    -- APEX  : Process "WHEN-NEW-RECORD-INSTANCE" (Before Header, dialog 221002).
    PROCEDURE MFSTS_NEW_RECORD_INSTANCE (P_PAGE_PK           IN     VARCHAR2,
                                         V_USR_TYPE          IN     NUMBER,
                                         P_SRCE_PORT_CD      IN     NUMBER,
                                         P_VYG_MFST_NBR      IN     NUMBER,
                                         P_VYG_MFST_DT       IN     VARCHAR2,
                                         P_INSERT_ALLOWED       OUT VARCHAR2,
                                         P_UPDATE_ALLOWED       OUT VARCHAR2,
                                         P_DELETE_ALLOWED       OUT VARCHAR2,
                                         P_VSSL_MFST_LOCKED     OUT VARCHAR2);

    -- Source: SHPMTS_TRNFR_MFSTS.POST-QUERY (CGFK$QRY_SHPMTS_TRNFR_MFSTS_TV) / PU DISP_MFST_DATA: the vessel
    --         manifest data (ship, agent, voyage, arrival / unloading dates).
    -- APEX  : Process "POST-QUERY" (Before Header, dialog 221002, record).
    PROCEDURE MFSTS_POST_QUERY (P_SRCE_PORT_CD     IN     NUMBER,
                                P_VSSL_MFST_TYPE   IN     NUMBER,
                                P_VSSL_MFST_NBR    IN     NUMBER,
                                P_VSSL_MFST_DT     IN     VARCHAR2,
                                P_VM_SHIP_CD          OUT NUMBER,
                                P_VSSL_ARBC_NAME      OUT VARCHAR2,
                                P_VM_SHPG_AGNT_NBR    OUT NUMBER,
                                P_AGNT_ARBC_NAME      OUT VARCHAR2,
                                P_VM_VYG_NBR          OUT VARCHAR2,
                                P_VM_ARRVL_DT         OUT VARCHAR2,
                                P_VM_UNLD_DT          OUT VARCHAR2);

    -- Source: SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR.WHEN-VALIDATE-ITEM (empty -> 18-555).
    -- APEX  : Validation "VYG_MFST_NBR VALIDATION" (dialog 221002, CREATE / SAVE).
    FUNCTION VYG_MFST_NBR_VALIDATION (P_VYG_MFST_NBR IN NUMBER)
       RETURN VARCHAR2;

    -- Source: SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR.WHEN-VALIDATE-ITEM: vessel manifests of the port with the number and
    --         type: none -> 18-51; several and no date chosen -> the list (APEX text).
    -- APEX  : Validation "VSSL_MFST_NBR VALIDATION" + DA "VSSL_MFST_NBR WHEN-VALIDATE-ITEM".
    FUNCTION VSSL_MFST_NBR_VALIDATION (P_SRCE_PORT_CD   IN NUMBER,
                                       P_VSSL_MFST_TYPE IN NUMBER,
                                       P_VSSL_MFST_NBR  IN NUMBER,
                                       P_VSSL_MFST_DT   IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: same trigger (V_COUNT = 1: VSSL_MFST_DT + DISP_MFST_DATA). Name without WHEN_ (> 30 bytes).
    -- APEX  : DA "VSSL_MFST_NBR WHEN-VALIDATE-ITEM" (FOS).
    PROCEDURE VSSL_MFST_NBR_VALIDATE_ITEM (P_SRCE_PORT_CD     IN     NUMBER,
                                           P_VSSL_MFST_TYPE   IN     NUMBER,
                                           P_VSSL_MFST_NBR    IN     NUMBER,
                                           P_VSSL_MFST_DT        OUT VARCHAR2,
                                           P_VM_SHIP_CD          OUT NUMBER,
                                           P_VSSL_ARBC_NAME      OUT VARCHAR2,
                                           P_VM_SHPG_AGNT_NBR    OUT NUMBER,
                                           P_AGNT_ARBC_NAME      OUT VARCHAR2,
                                           P_VM_VYG_NBR          OUT VARCHAR2,
                                           P_VM_ARRVL_DT         OUT VARCHAR2,
                                           P_VM_UNLD_DT          OUT VARCHAR2);

    -- Source: SHPMTS_TRNFR_MFSTS.VSSL_MFST_LOV_BUT.WHEN-BUTTON-PRESSED (KEY-LISTVAL -> CGFK LOV / PU CALL_VSSL_MFSTS_LOV,
    --         LOV form LOV_VSSL_MFSTS): the chosen vessel manifest (ROWID of the Popup LOV LOV_VSSL_MFSTS) ->
    --         number, date and DISP_MFST_DATA.
    -- APEX  : DA "VSSL_MFST_LOV_BUT WHEN-BUTTON-PRESSED" (change of the Popup LOV item, FOS).
    PROCEDURE VSSL_MFST_LOV_BUT_SELECTED (P_VSSL_MFST_LOV_BUT IN     VARCHAR2,
                                          P_VSSL_MFST_NBR        OUT NUMBER,
                                          P_VSSL_MFST_DT         OUT VARCHAR2,
                                          P_VM_SHIP_CD           OUT NUMBER,
                                          P_VSSL_ARBC_NAME       OUT VARCHAR2,
                                          P_VM_SHPG_AGNT_NBR     OUT NUMBER,
                                          P_AGNT_ARBC_NAME       OUT VARCHAR2,
                                          P_VM_VYG_NBR           OUT VARCHAR2,
                                          P_VM_ARRVL_DT          OUT VARCHAR2,
                                          P_VM_UNLD_DT           OUT VARCHAR2);

    -- Source: SHPMTS_TRNFR_MFSTS.PRE-INSERT (P_PORT_TYPE 2 -> DEST_PORT_CD := P_CURR_PORT_CD; the transfer manifest
    --         number already in the voyage -> 'تم إدخال نفس رقم مانفيست النقل بتاريخ ...'; ACTIVITY 18-13-1).
    -- APEX  : Process "SHPMTS_TRNFR_MFSTS PRE-INSERT" (After Submit, dialog 221002, request CREATE).
    PROCEDURE SHPMTS_TRNFR_MFSTS_PRE_INSERT (P_SRCE_PORT_CD    IN     NUMBER,
                                             P_VYG_MFST_NBR    IN     NUMBER,
                                             P_VYG_MFST_DT     IN     VARCHAR2,
                                             P_VYG_NBR         IN     NUMBER,
                                             P_VYG_DT          IN     VARCHAR2,
                                             P_DEST_PORT_CD    IN OUT VARCHAR2,
                                             P_PORT_TYPE       IN     NUMBER,
                                             P_CURR_PORT_CD    IN     NUMBER,
                                             SSO_APP_USER      IN     VARCHAR2,
                                             P_GLOBAL_V_WS_ID  IN     VARCHAR2);

    -- Source: SHPMTS_TRNFR_MFSTS.PRE-UPDATE (ACTIVITY 18-13-2).
    -- APEX  : Process "SHPMTS_TRNFR_MFSTS PRE-UPDATE" (After Submit, dialog 221002, request SAVE).
    PROCEDURE SHPMTS_TRNFR_MFSTS_PRE_UPDATE (P_SRCE_PORT_CD    IN     NUMBER,
                                             P_VYG_MFST_NBR    IN     NUMBER,
                                             P_VYG_MFST_DT     IN     VARCHAR2,
                                             P_CURR_PORT_CD    IN     NUMBER,
                                             SSO_APP_USER      IN     VARCHAR2,
                                             P_GLOBAL_V_WS_ID  IN     VARCHAR2);

    -- Source: SHPMTS_TRNFR_MFSTS.PRE-DELETE (P_PORT_TYPE 2 refused; ACTIVITY 18-13-3).
    -- APEX  : Process "SHPMTS_TRNFR_MFSTS PRE-DELETE" (After Submit, dialog 221002, request DELETE).
    PROCEDURE SHPMTS_TRNFR_MFSTS_PRE_DELETE (P_SRCE_PORT_CD    IN     NUMBER,
                                             P_VYG_MFST_NBR    IN     NUMBER,
                                             P_VYG_MFST_DT     IN     VARCHAR2,
                                             P_PORT_TYPE       IN     NUMBER,
                                             P_CURR_PORT_CD    IN     NUMBER,
                                             SSO_APP_USER      IN     VARCHAR2,
                                             P_GLOBAL_V_WS_ID  IN     VARCHAR2);

    -- =========================================================================
    -- BLOCK SHPMTS_TRNFR_ITEMS (transferred BL items of the current transfer manifest, dialog 221003)
    -- =========================================================================
    -- Source: SHPMTS_TRNFR_ITEMS.WHEN-CREATE-RECORD / WHEN-NEW-RECORD-INSTANCE (VSSL_MFST_NBR / VSSL_MFST_DT of the
    --         manifest, MFST_TYPE 1) + copy-value-from SHPMTS_TRNFR_MFSTS / SHPMTS_TRNFR_LETRS of a new row.
    -- APEX  : Process "ITEMS CONTEXT" (Before Header, dialog 221003, new row; the manifest = session state of
    --         P2210_VYG_MFST_NBR / P2210_VYG_MFST_DT, the row selected in the manifests grid).
    PROCEDURE ITEMS_CONTEXT (P_PAGE_PK       IN     VARCHAR2,
                             P_VYG_MFST_NBR  IN     NUMBER,
                             P_VYG_MFST_DT   IN     VARCHAR2,
                             P_SRCE_PORT_CD     OUT NUMBER,
                             P_VYG_NBR          OUT NUMBER,
                             P_VYG_DT           OUT VARCHAR2,
                             P_VSSL_MFST_NBR    OUT NUMBER,
                             P_VSSL_MFST_DT     OUT VARCHAR2,
                             P_MFST_TYPE        OUT NUMBER,
                             P_LETRS_DEST_PORT_CD OUT NUMBER);

    -- Source: CHK_USR_STAT rights of SHPMTS_TRNFR_ITEMS (insert always, delete by status / user type) and the voyage
    --         status (ON-INSERT / ON-DELETE refuse status 6).
    -- APEX  : Process "WHEN-NEW-RECORD-INSTANCE" (Before Header, dialog 221003).
    PROCEDURE ITEMS_NEW_RECORD_INSTANCE (P_PAGE_PK        IN     VARCHAR2,
                                         V_USR_TYPE       IN     NUMBER,
                                         P_INSERT_ALLOWED    OUT VARCHAR2,
                                         P_DELETE_ALLOWED    OUT VARCHAR2,
                                         P_VYG_STA_CD        OUT NUMBER);

    -- Source: SHPMTS_TRNFR_ITEMS.POST-QUERY (CGFK$QRY_SHPMTS_TRNFR_ITEMS_ST) and PU DISP_BL_DATA / DISP_BL_ITEM_DATA
    --         (BL_SEQ chosen: the BL and its first item, P_BL_ITEM_SEQ NULL on entry).
    -- APEX  : Process "POST-QUERY" (dialog 221003, record) + DA "BL_SEQ WHEN-VALIDATE-ITEM" (FOS).
    PROCEDURE ITEMS_POST_QUERY (P_SRCE_PORT_CD          IN     NUMBER,
                                P_MFST_TYPE             IN     NUMBER,
                                P_VSSL_MFST_NBR         IN     NUMBER,
                                P_VSSL_MFST_DT          IN     VARCHAR2,
                                P_BL_SEQ                IN     NUMBER,
                                P_BL_ITEM_SEQ           IN OUT NUMBER,
                                P_BL_NBR                   OUT VARCHAR2,
                                P_SHPMT_TYPE_CD            OUT NUMBER,
                                P_VB_OWNER_NBR             OUT NUMBER,
                                P_OWNER_NAME               OUT VARCHAR2,
                                P_VB_SHPG_AGNT_NBR         OUT NUMBER,
                                P_L_SHAG_AGNT_ARBC_NAME    OUT VARCHAR2,
                                P_BL_CNTNRS_QTY            OUT NUMBER,
                                P_BL_TOT_ITEMS             OUT NUMBER,
                                P_BL_TOT_KG_WGT            OUT NUMBER,
                                P_VBI_EDI_STA_CD           OUT NUMBER,
                                P_VBI_CNTNR_SEQ            OUT NUMBER,
                                P_CNTNR_MRK                OUT VARCHAR2,
                                P_CNTNR_TYPE_CD            OUT NUMBER,
                                P_L_CNTT_CNTNR_TYPE        OUT VARCHAR2,
                                P_ITEM_GDS_DESC            OUT VARCHAR2,
                                P_VBI_ACTL_QTY             OUT NUMBER,
                                P_VBI_ACTL_WGT             OUT NUMBER,
                                P_ITEM_MARK                OUT VARCHAR2);

    -- Source: SHPMTS_TRNFR_ITEMS.BL_SEQ.WHEN-VALIDATE-ITEM -> PU CHK_VALID_BL (delivery port, storage location, BL
    --         status / stage / shortage / EDI pending, BL already in another voyage - CHK_BL_ATTCHD_VYG).
    -- APEX  : Validation "BL_SEQ VALIDATION" (dialog 221003, request CREATE) + DA "BL_SEQ WHEN-VALIDATE-ITEM".
    FUNCTION BL_SEQ_VALIDATION (P_PAGE_PK      IN VARCHAR2,
                                P_VYG_MFST_NBR IN NUMBER,
                                P_VYG_MFST_DT  IN VARCHAR2,
                                P_BL_SEQ       IN NUMBER,
                                P_CURR_PORT_CD IN NUMBER)
       RETURN VARCHAR2;

    -- Source: SHPMTS_TRNFR_ITEMS.PRE-INSERT + ON-INSERT (PU ATTCH_BL_ITEMS: every item of the BL is inserted with
    --         GET_NEXT_TI_SEQ; CHNG_BL_STATUS(TRUE)) + POST-INSERT (SEA_SHPMT.DISABLE_MAFAME); voyage status 6 -> 18-246;
    --         ACTIVITY 18-4-32.
    -- APEX  : Process "SHPMTS_TRNFR_ITEMS ON-INSERT" (After Submit, dialog 221003, request CREATE; no Process form).
    PROCEDURE SHPMTS_TRNFR_ITEMS_ON_INSERT (P_PAGE_PK          IN     VARCHAR2,
                                            P_VYG_MFST_NBR     IN     NUMBER,
                                            P_VYG_MFST_DT      IN     VARCHAR2,
                                            P_BL_SEQ           IN     NUMBER,
                                            P_TRNSPRT_CAR_MRK  IN     VARCHAR2,
                                            P_PORT_TYPE        IN     NUMBER,
                                            P_CURR_PORT_CD     IN     NUMBER,
                                            SSO_APP_USER       IN     VARCHAR2,
                                            P_GLOBAL_V_WS_ID   IN     VARCHAR2);

    -- Source: SHPMTS_TRNFR_ITEMS.PRE-DELETE (ACTIVITY 18-4-33) + ON-DELETE (BL status 8 / 21 -> DETACH_BL_ITEMS: every
    --         item of the BL leaves the voyage, CHNG_BL_STATUS(FALSE); else 18-244; voyage status 6 refused) +
    --         POST-DELETE (SEA_SHPMT.DISABLE_MAFAME).
    -- APEX  : Process "SHPMTS_TRNFR_ITEMS ON-DELETE" (After Submit, dialog 221003, request DELETE).
    PROCEDURE SHPMTS_TRNFR_ITEMS_ON_DELETE (P_PAGE_PK          IN     VARCHAR2,
                                            P_VYG_MFST_NBR     IN     NUMBER,
                                            P_VYG_MFST_DT      IN     VARCHAR2,
                                            P_BL_SEQ           IN     NUMBER,
                                            P_CURR_PORT_CD     IN     NUMBER,
                                            SSO_APP_USER       IN     VARCHAR2,
                                            P_GLOBAL_V_WS_ID   IN     VARCHAR2);

    -- =========================================================================
    -- BLOCKS DUMMY / SHPMTS_TRNFR_ITEMS_CNTNR (attach / detach by container, tab page الحاويات)
    -- =========================================================================
    -- Source: DUMMY.VAR_CNTNR_MRK.WHEN-VALIDATE-ITEM (4 letters, a space, at least 4 digits).
    -- APEX  : Validation "VAR_CNTNR_MRK VALIDATION" (page 2210, request ATTACH_CNTNR) + DA.
    FUNCTION VAR_CNTNR_MRK_VALIDATION (P_VAR_CNTNR_MRK IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: DUMMY.VAR_CNTNR_MRK.KEY-NEXT-ITEM: every open BL of the container on the vessel manifest of the current
    --         transfer manifest is attached to the voyage (ATTACH_SPECIFIC_BILL, ACTIVITY 18-4-32,
    --         CHANGE_SPECIFIC_BL_STATUS); the container already in a voyage -> GET_CNTNR_ATTACHED_VYG_MSG.
    --         P_MESSAGE = the INFORMATION text of the Forms alert.
    -- APEX  : Process "VAR_CNTNR_MRK KEY-NEXT-ITEM" (After Submit, page 2210, request ATTACH_CNTNR).
    PROCEDURE VAR_CNTNR_MRK_KEY_NEXT_ITEM (P_PAGE_PK          IN     VARCHAR2,
                                           P_VYG_MFST_NBR     IN     NUMBER,
                                           P_VYG_MFST_DT      IN     VARCHAR2,
                                           P_VAR_CNTNR_MRK    IN     VARCHAR2,
                                           P_PORT_TYPE        IN     NUMBER,
                                           P_CURR_PORT_CD     IN     NUMBER,
                                           SSO_APP_USER       IN     VARCHAR2,
                                           P_GLOBAL_V_WS_ID   IN     VARCHAR2,
                                           P_MESSAGE             OUT VARCHAR2);

    -- Source: SHPMTS_TRNFR_ITEMS_CNTNR.KEY-DELREC confirmation: a container row -> 'سيتم فصل جميع البوالص المربوطة على
    --         الحاوية', a row without container -> 'سيتم فصل البوليصة' (STR.DISPALERT CONFIRM).
    -- APEX  : DA "SHPMTS_TRNFR_ITEMS_CNTNR KEY-DELREC" (FOS) -> P2210_CONFIRM_TEXT.
    FUNCTION ITEMS_CNTNR_CONFIRM_TEXT (P_CNTNR_ROW_ID IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SHPMTS_TRNFR_ITEMS_CNTNR.KEY-DELREC: the BL of the row (FCL) or every BL of its container leaves the
    --         voyage (DETACH_SPECIFIC_BL, ACTIVITY 18-4-33, CHANGE_SPECIFIC_BL_STATUS); voyage status 6 refused.
    -- APEX  : Process "SHPMTS_TRNFR_ITEMS_CNTNR KEY-DELREC" (After Submit, page 2210, request DETACH_CNTNR).
    PROCEDURE ITEMS_CNTNR_KEY_DELREC (P_PAGE_PK          IN     VARCHAR2,
                                      P_CNTNR_ROW_ID     IN     VARCHAR2,
                                      V_USR_TYPE         IN     NUMBER,
                                      P_CURR_PORT_CD     IN     NUMBER,
                                      SSO_APP_USER       IN     VARCHAR2,
                                      P_GLOBAL_V_WS_ID   IN     VARCHAR2,
                                      P_MESSAGE             OUT VARCHAR2);

    -- =========================================================================
    -- BLOCK TRNFR_MTHDS (transport methods of the voyage, dialog 221004)
    -- =========================================================================
    -- Source: TRNFR_MTHDS.PRE-INSERT (MTHD_SEQ := MAX + 1 of the voyage, 1 for the first).
    -- APEX  : Process "TRNFR_MTHDS PRE-INSERT" (After Submit, dialog 221004, request CREATE).
    PROCEDURE TRNFR_MTHDS_PRE_INSERT (P_SRCE_PORT_CD IN     NUMBER,
                                      P_VYG_NBR      IN     NUMBER,
                                      P_VYG_DT       IN     VARCHAR2,
                                      P_MTHD_SEQ        OUT NUMBER);

END SPSS2210;
/
SHOW ERRORS

CREATE OR REPLACE PUBLIC SYNONYM SPSS2210 FOR LIB_APX_USR.SPSS2210;
GRANT EXECUTE ON LIB_APX_USR.SPSS2210 TO LIB_USR;
GRANT EXECUTE ON LIB_APX_USR.SPSS2210 TO SECURITY_DEFAULT;
GRANT EXECUTE ON LIB_APX_USR.SPSS2210 TO SECURITY_PROD;
GRANT EXECUTE ON LIB_APX_USR.SPSS2210 TO CUSTOMS;
