-- =============================================================================
-- Package     : SPSS4140             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS4140.fmb (Oracle Forms 12c, Designer module SPSS4140, version 7) - items and containers of a
--               bonded-area storage request whose goods come from the customs yard (manifest BLs): the header BA_STRG_REQS
--               (single record, query only - the request comes from SPSS4120), and on the tab canvas CG$M_TAB_1 the
--               detail blocks BA_STRG_REQ_ITEMS (tab page 1: a new row attaches a manifest BL - or one BL item for goods
--               origin 2 - with ON-INSERT ATTCH_BL_ITEMS; a deleted row detaches the BL with ON-DELETE DETACH_BL_ITEMS)
--               and BA_STRG_CNTNRS (tab page 2: the containers of the attached BLs and the alternate containers, status
--               3). Side menu PU EXEC_FUNS: CNTNR_UNPACK, ADD_NEW_CNTNR, MV_ALL_ITEMS_TO_NEW_CNTNR, MV_ITEM_TO_NEW_CNTNR.
-- Caller      : SPSS4120 function OPEN_OUT_ITEMS (SPSS4120.CALL_FUNCTION -> page 4140 with P4140_MODULE_ID,
--               P4140_P_PORT_CD, P4140_P_REQ_NBR, P4140_P_REQ_DT)
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS, built from f345)
--               page 4140 (SPSS4140: header Form region + Tabs Container with the editable grids BA_STRG_REQ_ITEMS and
--               BA_STRG_CNTNRS); no search page
-- Author      : Claude Code
-- Created     : 2026-12-05
-- Version     : 001 (2026-12-05) initial migration
--               002 (2026-12-05) BA_STRG_REQ_ITEMS_SAVE_ROW: a deleted row of a BL already detached in the same save is skipped
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> FORM LEVEL -> BLOCK BA_STRG_REQS -> BLOCK BA_STRG_REQ_ITEMS -> BLOCK BA_STRG_CNTNRS -> FUNCTIONS
--               (docs/f345_reference_standard.md §10). No UI state, no session-state reads: every value comes in as a
--               parameter. The open request is P0_PAGE_PK (ROWID of BA_STRG_REQS).
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P4140_<ITEM> -> P_<ITEM>, P4140_P_<X> -> P_<X>; IG columns and
--               application items keep their names. Inside SQL a parameter is qualified with its member name.
-- Dates       : STRG_REQ_DT / MFST_DT are Hijri dates: the page holds FORMS_APX.HIJRI_TEXT. The activity keys keep the
--               Forms text of the date (NLS_DATE_FORMAT 'YYYY/MM/DD HH24:MI:SS' of PRE-FORM).
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no qualified expressions (18c); no BOOLEAN in SQL;
--               no COMMIT / ROLLBACK (the page commits; the Forms COMMIT of the functions = the page commit).
-- Owner       : LIB_APX_USR; public synonym SPSS4140 + EXECUTE grants at the end of this file.
-- Status      : NOT COMPILED. Needs SELECT on BA_STRG_REQS, SD_PORTS, CNTNR_TYPES, SEA_GOODS_TYPES, PKG_TYPES, VSSL_MFSTS,
--               VSSL_CNTNRS, VSSL_CNTNR_INSPCTS, BL_ITEM_ENTRIES; SELECT / UPDATE on VSSL_BLS, VSSL_BL_ITEMS; SELECT /
--               INSERT / UPDATE / DELETE on BA_STRG_CNTNRS, BA_STRG_REQ_ITEMS; EXECUTE on ACTIVITY_DB, STR_DB
--               (FORMS_APX.ARABIC_MESSAGE).
-- History     : 2026-12-05 Claude Code 001 Initial migration (steps 02 - 04)
--               2026-12-19 Claude Code 003 ADJ_FUNS: functions of the selected container / item row (PU ADJ_FUNS)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS4140 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '003';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '003';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '003';

   FUNCTION PKG_VERSION
      RETURN VARCHAR2;

   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS4140';
   V_LAST_MODIFY_DT    VARCHAR2 (10) := '05-12-2026';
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
    -- Source: FORM.WHEN-NEW-FORM-INSTANCE (IF :PARAMETER.P_REQ_NBR IS NOT NULL -> EXECUTE_QUERY) with
    --         BA_STRG_REQS.PRE-QUERY: PORT_CD / STRG_REQ_NBR / STRG_REQ_DT := :PARAMETER.P_PORT_CD / P_REQ_NBR / P_REQ_DT.
    --         Returns the ROWID of the request (the new P0_PAGE_PK); NULL without parameters or without the request.
    -- APEX  : Process "PARAMETERS ENTRY" (Before Header, page 4140).
    FUNCTION PARAMETERS_ENTRY (P_PORT_CD IN NUMBER,
                               P_REQ_NBR IN NUMBER,
                               P_REQ_DT  IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- BLOCK BA_STRG_REQS  (header, query only)
    -- =========================================================================
    -- Source: BA_STRG_REQS.POST-QUERY (CGFK$QRY_BA_STRG_REQS_BASR_SDP: port name; NO_DATA_FOUND -> the name stays empty).
    -- APEX  : Process "POST-QUERY" (Before Header, page 4140, request open).
    PROCEDURE POST_QUERY (P_PORT_CD         IN     NUMBER,
                          P_L_SDP_PORT_NAME    OUT VARCHAR2);

    -- Source: BA_STRG_REQS - every item Insert Allowed = false (the requests are entered in SPSS4120).
    -- APEX  : Process "PRE-INSERT" (After Submit, request CREATE): page 0 CREATE is refused.
    PROCEDURE PRE_INSERT;

    -- Source: BA_STRG_REQS Delete Allowed = false.
    -- APEX  : Process "PRE-DELETE" (After Submit, request DELETE): page 0 DELETE is refused.
    PROCEDURE PRE_DELETE;

    -- Source: BA_STRG_REQ_ITEMS.WHEN-NEW-RECORD-INSTANCE: REQ_STA_CD 4 (accepted) or 6 (bound to a delivery permit) ->
    --         INTRFACE.Make_Block_Query_Only.
    -- APEX  : read-only condition of the BA_STRG_REQ_ITEMS grid columns (one test for the grid); the row save refuses too.
    FUNCTION BA_STRG_REQ_ITEMS_IS_READ_ONLY (P_REQ_STA_CD IN NUMBER)
       RETURN BOOLEAN;

    -- Source: BA_STRG_REQ_ITEMS.BL_ITEM_SEQ.KEY-LISTVAL (LOV form only for GOODS_ORIGIN_CD 2) + the read-only grid.
    -- APEX  : read-only condition of the column BL_ITEM_SEQ.
    FUNCTION BL_ITEM_SEQ_IS_READ_ONLY (P_REQ_STA_CD      IN NUMBER,
                                       P_GOODS_ORIGIN_CD IN NUMBER)
       RETURN BOOLEAN;

    -- Source: BA_STRG_CNTNRS.WHEN-NEW-RECORD-INSTANCE: REQ_STA_CD 4 / 6 -> query only; STRD_CNTNR_STA <> 3 -> no update /
    --         no delete (Make_Block_Full_Operation TRUE, FALSE, FALSE); a new row (ADD_NEW_CNTNR) is entered.
    -- APEX  : read-only condition of the BA_STRG_CNTNRS grid columns (row by row).
    FUNCTION BA_STRG_CNTNRS_IS_READ_ONLY (P_REQ_STA_CD    IN NUMBER,
                                          STRD_CNTNR_STA IN NUMBER)
       RETURN BOOLEAN;

    -- =========================================================================
    -- BLOCK BA_STRG_REQ_ITEMS  (tab page 1: attach / detach manifest BLs)
    -- =========================================================================
    -- Source: BA_STRG_REQ_ITEMS.MFST_TYPE.WHEN-VALIDATE-ITEM (GOODS_ORIGIN_CD 2 -> 6 only, alert 'جهة ورود البضاعه من داخل
    --         المملكه , نوع المنافست يجب ان يكون ايداع'; else 1 / 4 only) + Required (Designer).
    -- APEX  : Validation "BA_STRG_REQ_ITEMS MFST_TYPE VALIDATION" (grid row, new rows).
    FUNCTION MFST_TYPE_VALIDATION (P_PAGE_PK IN VARCHAR2,
                                   MFST_TYPE IN NUMBER)
       RETURN VARCHAR2;

    -- Source: BA_STRG_REQ_ITEMS.MFST_NBR2.WHEN-VALIDATE-ITEM (origin 2: a BL of the manifest with DCLTN_ISN =
    --         DCLTN_STATS_ISN of the request, else 'برجاء التاكد من رقم المنافست'; VSSL_MFSTS of the port / type / number
    --         [/ date]: 0 -> 18-570; another manifest already on the request (REQ_MFST_NUM) -> 18-260).
    -- APEX  : Validation "BA_STRG_REQ_ITEMS MFST_NBR2 VALIDATION" (grid row, new rows).
    FUNCTION MFST_NBR2_VALIDATION (P_PAGE_PK IN VARCHAR2,
                                   MFST_TYPE IN NUMBER,
                                   MFST_NBR2 IN NUMBER,
                                   MFST_DT2  IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: BA_STRG_REQ_ITEMS.BL_SEQ2.WHEN-VALIDATE-ITEM -> PU IS_BL_VALID (18-245, 18-255, no storable item, 18-520,
    --         18-67, 18-68, 18-69, 18-412, transhipment BL with STRG_DIRECTION_CD <> 4, 18-250).
    -- APEX  : Validation "BA_STRG_REQ_ITEMS BL_SEQ2 VALIDATION" (grid row, new rows).
    FUNCTION BL_SEQ2_VALIDATION (P_PAGE_PK IN VARCHAR2,
                                 MFST_TYPE IN NUMBER,
                                 MFST_NBR2 IN NUMBER,
                                 MFST_DT2  IN VARCHAR2,
                                 BL_SEQ2   IN NUMBER)
       RETURN VARCHAR2;

    -- Source: BA_STRG_REQ_ITEMS.BL_SEQ2.WHEN-VALIDATE-ITEM (IS_BL_VALID, then PU DISP_BL_DATA: BL number / totals of
    --         VSSL_BLS, the first VSSL_BL_ITEMS row of the BL and the goods / package type names; not found -> 18-240).
    -- APEX  : DA "BA_STRG_REQ_ITEMS BL_SEQ2 WHEN-VALIDATE-ITEM" (grid column, native server code).
    PROCEDURE BL_SEQ2_WHEN_VALIDATE_ITEM (P_PAGE_PK          IN     VARCHAR2,
                                          MFST_TYPE          IN     NUMBER,
                                          MFST_NBR2          IN     NUMBER,
                                          MFST_DT2           IN     VARCHAR2,
                                          BL_SEQ2            IN     NUMBER,
                                          BL_NBR                OUT VARCHAR2,
                                          BL_TOT_ITEMS          OUT NUMBER,
                                          BL_TOT_KG_WGT         OUT NUMBER,
                                          BL_ITEM_SEQ           OUT NUMBER,
                                          ITEM_GDS_DESC         OUT VARCHAR2,
                                          VBI_CNTNR_SEQ         OUT NUMBER,
                                          VBI_GDS_TYPE_CD       OUT NUMBER,
                                          ITEM_MARK             OUT VARCHAR2,
                                          VBI_ACTL_QTY          OUT NUMBER,
                                          VBI_ACTL_WGT          OUT NUMBER,
                                          VBI_PKG_TYPE_CD       OUT NUMBER,
                                          VSSL_GDS_TYPE_DESC    OUT VARCHAR2,
                                          VSSL_PKG_TYPE_DESC    OUT VARCHAR2);

    -- Source: BA_STRG_REQ_ITEMS.BL_ITEM_SEQ.WHEN-VALIDATE-ITEM (origin 2: item already stored -> 'تم ادخال صنف البوليصة
    --         الى منطقة الايداع من قبل'; STRG_LOC_CD not 1 / 3 -> 'هذا الصنف لا يصلح للتخزين بمنطقة الأيداع'; every
    --         origin: X-ray inspections of the item container -> one accepted, 'هذا الصنف بالأشعه وحالته لا يصلح للتخزين
    --         بمنطقة الأيداع', else an entry at the gate BL_ITEM_ENTRIES, 'هذا الصنف غير موجود على بوابة منطقة الأيداع').
    -- APEX  : Validation "BA_STRG_REQ_ITEMS BL_ITEM_SEQ VALIDATION" (grid row, new rows).
    FUNCTION BL_ITEM_SEQ_VALIDATION (P_PAGE_PK   IN VARCHAR2,
                                     MFST_TYPE   IN NUMBER,
                                     MFST_NBR2   IN NUMBER,
                                     MFST_DT2    IN VARCHAR2,
                                     BL_SEQ2     IN NUMBER,
                                     BL_ITEM_SEQ IN NUMBER)
       RETURN VARCHAR2;

    -- Source: BA_STRG_REQ_ITEMS.BL_ITEM_SEQ.WHEN-VALIDATE-ITEM / KEY-LISTVAL (origin 2: the VSSL_BL_ITEMS values of the
    --         chosen item and the goods / package type names).
    -- APEX  : DA "BA_STRG_REQ_ITEMS BL_ITEM_SEQ WHEN-VALIDATE-ITEM" (grid column, native server code).
    PROCEDURE BL_ITEM_SEQ_VALIDATE_ITEM (P_PAGE_PK          IN     VARCHAR2,
                                         MFST_TYPE          IN     NUMBER,
                                         MFST_NBR2          IN     NUMBER,
                                         MFST_DT2           IN     VARCHAR2,
                                         BL_SEQ2            IN     NUMBER,
                                         BL_ITEM_SEQ        IN     NUMBER,
                                         ITEM_GDS_DESC         OUT VARCHAR2,
                                         VBI_CNTNR_SEQ         OUT NUMBER,
                                         VBI_GDS_TYPE_CD       OUT NUMBER,
                                         ITEM_MARK             OUT VARCHAR2,
                                         VBI_ACTL_QTY          OUT NUMBER,
                                         VBI_ACTL_WGT          OUT NUMBER,
                                         VBI_PKG_TYPE_CD       OUT NUMBER,
                                         VSSL_GDS_TYPE_DESC    OUT VARCHAR2,
                                         VSSL_PKG_TYPE_DESC    OUT VARCHAR2);

    -- Source: block BA_STRG_REQ_ITEMS DML: ON-INSERT (ATTCH_BL_ITEMS: DETACH_BL_ITEMS, then every storable item
    --         (STRG_LOC_CD 1 / 3) of the BL - or the one item for GOODS_ORIGIN_CD 2 - becomes a request item, its vessel
    --         container a request container; UPDT_BL_STATUS(TRUE); activity 18-4-11), ON-DELETE (BL_STA_CD 33 -> 18-317;
    --         DETACH_BL_ITEMS: the items of the BL and the containers left empty are deleted; UPDT_BL_STATUS(FALSE);
    --         activity 18-4-12), WHEN-NEW-RECORD-INSTANCE (REQ_STA_CD 4 / 6 query only; existing rows not updatable;
    --         PKGS_WGT_BALC < ACTL_WGT -> no delete).
    -- APEX  : Process "BA_STRG_REQ_ITEMS - Save Interactive Grid Data" (PL/SQL Code, row by row).
    PROCEDURE BA_STRG_REQ_ITEMS_SAVE_ROW (APEX$ROW_STATUS  IN VARCHAR2,
                                          ROW_ID           IN VARCHAR2,
                                          P_PAGE_PK        IN VARCHAR2,
                                          MFST_TYPE        IN NUMBER,
                                          MFST_NBR2        IN NUMBER,
                                          MFST_DT2         IN VARCHAR2,
                                          BL_SEQ2          IN NUMBER,
                                          BL_ITEM_SEQ      IN NUMBER,
                                          P_CURR_PORT_CD   IN NUMBER,
                                          SSO_APP_USER     IN VARCHAR2,
                                          P_GLOBAL_V_WS_ID IN VARCHAR2);

    -- =========================================================================
    -- BLOCK BA_STRG_CNTNRS  (tab page 2)
    -- =========================================================================
    -- Source: BA_STRG_CNTNRS.STRD_CNTNR_MRK.WHEN-VALIDATE-ITEM: 4 letters A-Z, a space, then at least 4 digits ->
    --         else STR.DISPALERT('رقم الحاوية غير صحيح', 'CFG_ERROR').
    -- APEX  : Validation "BA_STRG_CNTNRS STRD_CNTNR_MRK VALIDATION" (grid row).
    FUNCTION STRD_CNTNR_MRK_VALIDATION (STRD_CNTNR_MRK IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD.WHEN-VALIDATE-ITEM (CNTNR_TYPES: TYPE_STATUS 1 else STR.DISPARBMSG(18, 64);
    --         CGFK$CHK_BA_STRG_CNTNRS_BSC_CT: 'رمز غير صحيح').
    -- APEX  : Validation "BA_STRG_CNTNRS STRD_CNTNR_TYPE_CD VALIDATION" (grid row).
    FUNCTION STRD_CNTNR_TYPE_CD_VALIDATION (STRD_CNTNR_TYPE_CD IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD.WHEN-VALIDATE-ITEM side effects: VSSL_CNTNR_TYPE := CNTNR_TYPE,
    --         STRD_CNTNR_TARE_WGT := MIN_TARE_WGT (:GLOBAL.CNTNR_TARE_WGT). Full name ..._WHEN_VALIDATE_ITEM > 30 bytes.
    -- APEX  : DA "BA_STRG_CNTNRS STRD_CNTNR_TYPE_CD WHEN-VALIDATE-ITEM" (grid column, native server code).
    PROCEDURE CNTNR_TYPE_CD_VALIDATE_ITEM (STRD_CNTNR_TYPE_CD  IN     NUMBER,
                                           VSSL_CNTNR_TYPE        OUT VARCHAR2,
                                           STRD_CNTNR_TARE_WGT IN OUT NUMBER);

    -- Source: BA_STRG_CNTNRS.STRD_CNTNR_TARE_WGT.WHEN-VALIDATE-ITEM (:GLOBAL.CNTNR_TARE_WGT = MIN_TARE_WGT of the type >
    --         the tare -> STR.DISPARBMSG(18, 66)).
    -- APEX  : Validation "BA_STRG_CNTNRS STRD_CNTNR_TARE_WGT VALIDATION" (grid row).
    FUNCTION STRD_CNTNR_TARE_WGT_VALIDATION (STRD_CNTNR_TYPE_CD  IN NUMBER,
                                             STRD_CNTNR_TARE_WGT IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: BA_STRG_CNTNRS.STRD_CNTNR_GDS_WGT.WHEN-VALIDATE-ITEM (SUM(ACTL_WGT) of the items moved to the container
    --         (NEW_STRD_CNTNR_SEQ) > the goods weight -> STR.DISPARBMSG(18, 198)).
    -- APEX  : Validation "BA_STRG_CNTNRS STRD_CNTNR_GDS_WGT VALIDATION" (grid row).
    FUNCTION STRD_CNTNR_GDS_WGT_VALIDATION (P_PAGE_PK          IN VARCHAR2,
                                            STRD_CNTNR_SEQ     IN NUMBER,
                                            STRD_CNTNR_GDS_WGT IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: block BA_STRG_CNTNRS DML: ON-INSERT (only while :GLOBAL.CNTNR_INS = 1 - function ADD_NEW_CNTNR, enabled by
    --         PU ADJ_FUNS when items without a container / unpacked exist), PRE-INSERT (STRD_CNTNR_SEQ := GET_NEXT_CNTNR_SEQ),
    --         WHEN-NEW-RECORD-INSTANCE (new row STRD_CNTNR_STA := 3; STRD_CNTNR_STA <> 3 -> no update / delete; REQ_STA_CD
    --         4 / 6 query only).
    -- APEX  : Process "BA_STRG_CNTNRS - Save Interactive Grid Data" (PL/SQL Code, row by row).
    PROCEDURE BA_STRG_CNTNRS_SAVE_ROW (APEX$ROW_STATUS     IN VARCHAR2,
                                       ROW_ID              IN VARCHAR2,
                                       P_PAGE_PK           IN VARCHAR2,
                                       STRD_CNTNR_MRK      IN VARCHAR2,
                                       STRD_CNTNR_TYPE_CD  IN NUMBER,
                                       STRD_CNTNR_TARE_WGT IN NUMBER,
                                       STRD_CNTNR_GDS_WGT  IN NUMBER,
                                       STRD_CNTNR_RMRKS    IN VARCHAR2);

    -- =========================================================================
    -- FUNCTIONS (side menu: PU ADJ_FUNS / EXEC_FUNS, TMPLT EXECUTE_FUNCTION)
    -- =========================================================================
    -- Source: PU ADJ_FUNS (functions enabled by the current block / record) + the checks and STR.DISPARBMSG(18, n,
    --         'CONFIRM') of PU EXEC_FUNS (CNTNR_UNPACK: 18-73, 18-197, confirm 18-72; MV_ITEM_TO_NEW_CNTNR: 18-76, confirm
    --         18-74). The selected grid rows P4140_SELECTED_CNTNR_SEQ / P4140_SELECTED_ITEM_SEQ are the Forms current
    --         records; the alternate container P4140_NEW_CNTNR_SEQ is the choice of the LOV form LOV_BA_STRG_CNTNRS.
    -- APEX  : DA "<code> EXECUTE-FUNCTION" (FOS) -> P4140_CONFIRM_TEXT, then apex.message.confirm
    -- Source: PU ADJ_FUNS (block BA_STRG_REQ_ITEMS: MV_ITEM_TO_NEW_CNTNR; block BA_STRG_CNTNRS: CNTNR_UNPACK,
    --         ADD_NEW_CNTNR, MV_ALL_ITEMS_TO_NEW_CNTNR by their rules). Both grids are on the page: the Forms current
    --         block = the grid with a selected row (P4140_SELECTED_ITEM_SEQ / P4140_SELECTED_CNTNR_SEQ).
    -- APEX  : page 0 application process ADJ_FUNS (FUNCS button) -> codes separated by ','
    FUNCTION ADJ_FUNS (P_PAGE_PK            IN VARCHAR2,
                       P_SELECTED_CNTNR_SEQ IN NUMBER,
                       P_SELECTED_ITEM_SEQ  IN NUMBER)
       RETURN VARCHAR2;

    PROCEDURE CHECK_FUNCTION (FUNCTION_CODE        IN     VARCHAR2,
                              P_PAGE_PK            IN     VARCHAR2,
                              P_SELECTED_CNTNR_SEQ IN     NUMBER,
                              P_SELECTED_ITEM_SEQ  IN     NUMBER,
                              P_NEW_CNTNR_SEQ      IN     NUMBER,
                              P_CONFIRM_TEXT          OUT VARCHAR2);

    -- Source: PU EXEC_FUNS (CNTNR_UNPACK -> PU CNTNR_UNPACK, 18-71; MV_ALL_ITEMS_TO_NEW_CNTNR -> PU MOVE_ALL_CNTNR_ITEMS,
    --         18-77 / 18-78; MV_ITEM_TO_NEW_CNTNR -> weight 18-198, STRD_ITEM_STA 3 + NEW_STRD_CNTNR_SEQ). ADD_NEW_CNTNR
    --         adds a row to the containers grid on the page (no server work).
    -- APEX  : Process "EXECUTE-FUNCTION" (After Submit, request EXECUTE_FUNCTION) -> P4140_FUNCTION_MESSAGE
    PROCEDURE EXEC_FUNS (FUNCTION_CODE        IN     VARCHAR2,
                         P_PAGE_PK            IN     VARCHAR2,
                         P_SELECTED_CNTNR_SEQ IN     NUMBER,
                         P_SELECTED_ITEM_SEQ  IN     NUMBER,
                         P_NEW_CNTNR_SEQ      IN     NUMBER,
                         P_MESSAGE               OUT VARCHAR2);

    -- =========================================================================
    -- UI LOGIC (comments only, see the body)
    -- =========================================================================
END SPSS4140;
/
SHOW ERRORS

CREATE OR REPLACE PUBLIC SYNONYM SPSS4140 FOR LIB_APX_USR.SPSS4140;
GRANT EXECUTE ON LIB_APX_USR.SPSS4140 TO LIB_USR;
GRANT EXECUTE ON LIB_APX_USR.SPSS4140 TO SECURITY_DEFAULT;
GRANT EXECUTE ON LIB_APX_USR.SPSS4140 TO SECURITY_PROD;
GRANT EXECUTE ON LIB_APX_USR.SPSS4140 TO CUSTOMS;
