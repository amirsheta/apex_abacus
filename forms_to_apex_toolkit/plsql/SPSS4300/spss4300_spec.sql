-- =============================================================================
-- Package     : SPSS4300             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS4300.fmb (Oracle Forms 12c, Designer module SPSS4300_PROD) - out (exit) requests of goods from
--               the bonded (deposit) area: the request BA_OUT_REQS (single record, insert / update / delete, number
--               from PRE-INSERT in the fiscal year), the storage item it takes goods from BA_STRG_REQ_ITEMS (single
--               record, chosen by STRG_REQ_NBR / STRD_ITEM_SEQ of an accepted storage request), the results of an
--               accepted repackaging of that item BA_RPKG_RSLTD_ITEMS (3 rows, query only here) and the out items
--               BA_OUT_ITEMS (2 rows, insert / update / delete; the balances PKGS_QTY_BALC / PKGS_WGT_BALC of the
--               storage item or RSLTD_QTY_BALC / RSLTD_WGT_BALC of the result move with them). The side menu (PU
--               EXEC_FUNS) books every item (OUT_ALL / OUT_SELECTED_ITEMS), cancels them (DEL_ALL), moves the request
--               through its states (TRNFR2REVIEW, REJECT_REQ, ACCEPT_REQ, CRRCT_REQ), prints it and opens the item
--               modules of the storage request.
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS, built from f345)
--               page 4300 (Form region BA_OUT_REQS i/u/d + Region Display Selector with the fetch-only Form region
--               BA_STRG_REQ_ITEMS, the read-only Interactive Grid BA_RPKG_RSLTD_ITEMS and the editable Interactive Grid
--               BA_OUT_ITEMS), search page 430001 (LOV form LOV_BA_OUT_REQS)
-- Author      : Claude Code
-- Created     : 2026-12-05
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> f345 HELPERS -> BLOCK BA_OUT_REQS -> BLOCK BA_STRG_REQ_ITEMS -> BLOCK BA_OUT_ITEMS ->
--               FUNCTIONS (docs/f345_reference_standard.md §10). No UI state, no session-state reads: every value comes
--               in as a parameter. The open request is P0_PAGE_PK (ROWID of BA_OUT_REQS), its storage item
--               P4300_ITEM_ROW_ID (ROWID of BA_STRG_REQ_ITEMS), an out item ROW_ID (ROWID of BA_OUT_ITEMS).
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P4300_<ITEM> -> P_<ITEM>; grid columns keep their names
--               (OUT_PKGS_QTY ...); application items keep their names (P_JOB_ID; :PARAMETER.P_USER_TYPE = V_USR_TYPE
--               -> P_USER_TYPE). Inside SQL a parameter is qualified with its member name.
-- Dates       : OUT_REQ_DT, STRG_REQ_DT, MFST_DT are Hijri dates shown as text in FORMS_APX.HIJRI_DATE_FORMAT.
-- Messages    : STR.DISPARBMSG(18, n) = FORMS_APX.DISPLAY_ARABIC_ERROR / ARABIC_MESSAGE (CIC_AMSG table); Forms
--               literals verbatim.
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no qualified expressions (18c); no BOOLEAN in SQL;
--               no COMMIT / ROLLBACK (the page commits).
-- Owner       : LIB_APX_USR; public synonym SPSS4300 + EXECUTE grants at the end of this file.
-- Status      : NOT COMPILED. Needs SELECT on SD_PORTS, BA_STRG_REQS, BA_REPKG_REQS, IMPORTERS, VSSL_BLS,
--               VSSL_BL_ITEMS, PKG_TYPES, BA_STRG_CNTNRS, SEA_DLVY_ITEMS, BL_ITEM_ENTRIES, TRANSHP_ITEMS, TRNST_SHPMNTS,
--               COLL_ORDERS, COLL_ORDER_DTLS, DECLARATIONS, SC_SYSTEM_OBJECTS, SC_PORT_SETTING,
--               APEX_APPLICATION_PAGE_ITEMS / APEX_APPLICATION_PAGES; SELECT, INSERT, UPDATE, DELETE on BA_OUT_REQS,
--               BA_OUT_ITEMS; SELECT, UPDATE on BA_STRG_REQ_ITEMS, BA_RPKG_RSLTD_ITEMS, VSSL_BLS, VSSL_BL_ITEMS;
--               EXECUTE on REVENUE, ACTIVITY_DB, GNRL, HIJDATE_DB, FORMS_APX.
-- History     : 2026-12-05 Claude Code 001 Initial migration (steps 02 - 04)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS4300 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';

   FUNCTION PKG_VERSION
      RETURN VARCHAR2;

   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS4300';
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
    -- f345 HELPERS
    -- =========================================================================
    -- Source: f345 P0_PAGE_PK (key = ROWID of BA_OUT_REQS; URL-safe ROWID of the search page 430001)
    -- APEX  : Process "P0_PAGE_PK CHECK" (Before Header)
    PROCEDURE P0_PAGE_PK_CHECK (P_PAGE_PK IN OUT VARCHAR2);

    -- =========================================================================
    -- BLOCK BA_OUT_REQS  (out request, single record)
    -- =========================================================================
    -- Source: BA_OUT_REQS.WHEN-NEW-RECORD-INSTANCE (PORT_CD := :PARAMETER.P_CURR_PORT_CD + its name unless the port
    --         is NULL / 99) + FORM.WHEN-NEW-FORM-INSTANCE / OUT_REQ_DT.WHEN-NEW-ITEM-INSTANCE (OUT_REQ_DT := today)
    -- APEX  : Process "WHEN-CREATE-RECORD" (Before Header, no request open)
    PROCEDURE WHEN_CREATE_RECORD (P_CURR_PORT_CD    IN     NUMBER,
                                  P_PORT_CD            OUT NUMBER,
                                  P_OUT_REQ_DT         OUT VARCHAR2,
                                  P_L_SDP_PORT_NAME    OUT VARCHAR2);

    -- Source: BA_OUT_REQS.POST-QUERY (CGFK$QRY_BA_OUT_REQS_OTRQ_SDP_ port name; CGFK$QRY_BA_OUT_REQS_OTRQ_BASR goods
    --         origin of the storage request of the request; NO_DATA_FOUND -> the values stay empty)
    -- APEX  : Process "POST-QUERY" (Before Header, request open)
    PROCEDURE POST_QUERY (P_PORT_CD           IN     NUMBER,
                          P_OUT_STRG_REQ_NBR  IN     NUMBER,
                          P_OUT_STRG_REQ_DT   IN     VARCHAR2,
                          P_L_SDP_PORT_NAME      OUT VARCHAR2,
                          P_GOODS_ORIGIN_CD      OUT NUMBER);

    -- Source: PU SET_OUT_ORDER_STATUS (queried request: OUT_DIRECTION_CD, OUT_OWNR_NM, IMPR_NBR, REQ_RMRKS, the storage
    --         item keys and the out items editable only for REQ_STA_CD 1 / 3 with P_USER_TYPE 3 or JOB_ID 1 / 2,
    --         REQ_STA_CD 2 with JOB_ID 1 / 2; a new request is editable)
    -- APEX  : Read Only condition of P4300_REQ_RMRKS ..., PRE-UPDATE / Process form conditions
    FUNCTION BA_OUT_REQS_IS_READ_ONLY (P_PAGE_PK   IN VARCHAR2,
                                       P_JOB_ID    IN NUMBER,
                                       P_USER_TYPE IN NUMBER)
       RETURN BOOLEAN;

    -- Source: BA_OUT_REQS.WHEN-NEW-RECORD-INSTANCE (a delivery order SEA_DLVY_ITEMS on the request -> OUT_OWNR_NM,
    --         IMPR_NBR, OUT_DIRECTION_CD not entrable) + SET_OUT_ORDER_STATUS
    -- APEX  : Read Only condition of P4300_OUT_DIRECTION_CD / P4300_IMPR_NBR / P4300_OUT_OWNR_NM
    FUNCTION OWNER_IS_READ_ONLY (P_PAGE_PK   IN VARCHAR2,
                                 P_JOB_ID    IN NUMBER,
                                 P_USER_TYPE IN NUMBER)
       RETURN BOOLEAN;

    -- Source: BA_OUT_REQS.WHEN-NEW-RECORD-INSTANCE (MFST_NBR / BL_SEQ entrable for OUT_DIRECTION_CD 3 and REQ_STA_CD 1;
    --         the direction part is the client lock of DA "OUT_DIRECTION_CD LOCK")
    -- APEX  : Read Only condition of P4300_MFST_NBR / P4300_BL_SEQ
    FUNCTION MANIFEST_IS_READ_ONLY (P_PAGE_PK   IN VARCHAR2,
                                    P_JOB_ID    IN NUMBER,
                                    P_USER_TYPE IN NUMBER)
       RETURN BOOLEAN;

    -- Source: BA_OUT_REQS.PORT_CD.WHEN-VALIDATE-ITEM (SD_PORTS PORT_STATUS 1 else STR.DISPARBMSG(18, 200))
    -- APEX  : Validation "PORT_CD VALIDATION" (CREATE); the name is the Additional Output of the Popup LOV
    FUNCTION PORT_CD_VALIDATION (P_PORT_CD IN NUMBER)
       RETURN VARCHAR2;

    -- Source: BA_OUT_REQS.OUT_REQ_NBR.WHEN-VALIDATE-ITEM (no request of the port with this number -> 18-405)
    -- APEX  : Validation "OUT_REQ_NBR VALIDATION" (EXECUTE_QUERY)
    FUNCTION OUT_REQ_NBR_VALIDATION (P_PORT_CD     IN NUMBER,
                                     P_OUT_REQ_NBR IN NUMBER)
       RETURN VARCHAR2;

    -- Source: OUT_REQ_NBR.WHEN-VALIDATE-ITEM + OUT_REQ_DT.WHEN-NEW-ITEM-INSTANCE (:GLOBAL.OUT_REQ_COUNT 1 ->
    --         EXECUTE_QUERY, > 1 -> CALL_OUT_REQ_NBR_LOV = search page 430001)
    -- APEX  : DA "OUT_REQ_NBR WHEN-VALIDATE-ITEM" (FOS) -> P4300_OUT_REQ_EXISTS (Y / M)
    PROCEDURE OUT_REQ_NBR_VALIDATE_ITEM (P_PORT_CD        IN     NUMBER,
                                         P_OUT_REQ_NBR    IN     NUMBER,
                                         P_OUT_REQ_EXISTS    OUT VARCHAR2);

    -- Source: block ORDER BY OUT_REQ_DT DESC of the EXECUTE_QUERY of OUT_REQ_DT.WHEN-NEW-ITEM-INSTANCE (newest request)
    -- APEX  : Process "EXECUTE-QUERY" (After Submit, request EXECUTE_QUERY) -> P0_PAGE_PK
    FUNCTION PRE_QUERY (P_PORT_CD     IN NUMBER,
                        P_OUT_REQ_NBR IN NUMBER)
       RETURN VARCHAR2;

    -- Source: BA_OUT_REQS.OUT_REQ_DT.WHEN-VALIDATE-ITEM (Hijri date; > today -> 18-290; STRG_REQ_DT > OUT_REQ_DT -> 18-380)
    -- APEX  : Validation "OUT_REQ_DT VALIDATION" (CREATE) + DA "OUT_REQ_DT WHEN-VALIDATE-ITEM"
    FUNCTION OUT_REQ_DT_VALIDATION (P_OUT_REQ_DT      IN VARCHAR2,
                                    P_OUT_STRG_REQ_DT IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: BA_OUT_REQS.OUT_DIRECTION_CD.WHEN-VALIDATE-ITEM (out items of a storage request with STRG_DIRECTION_CD 4
    --         -> the direction must be 4: 'يجب أن يكون سبب الإخراج مسافنة ...')
    -- APEX  : Validation "OUT_DIRECTION_CD VALIDATION" (CREATE / SAVE) + DA "OUT_DIRECTION_CD WHEN-VALIDATE-ITEM"
    FUNCTION OUT_DIRECTION_CD_VALIDATION (P_PAGE_PK          IN VARCHAR2,
                                          P_OUT_DIRECTION_CD IN NUMBER)
       RETURN VARCHAR2;

    -- Source: BA_OUT_REQS.OUT_DIRECTION_CD.WHEN-VALIDATE-ITEM (3 export: owner / importer cleared, MFST_TYPE 2; other
    --         directions: MFST_NBR / MFST_TYPE / MFST_DT / BL_SEQ cleared)
    -- APEX  : DA "OUT_DIRECTION_CD WHEN-VALIDATE-ITEM" (FOS) - the entrable part is DA "OUT_DIRECTION_CD LOCK"
    PROCEDURE OUT_DIRECTION_CD_VALIDATE_ITEM (P_PAGE_PK          IN     VARCHAR2,
                                              P_OUT_DIRECTION_CD IN     NUMBER,
                                              P_OUT_OWNR_NM      IN OUT VARCHAR2,
                                              P_IMPR_NBR         IN OUT NUMBER,
                                              P_MFST_TYPE        IN OUT NUMBER,
                                              P_MFST_NBR         IN OUT NUMBER,
                                              P_MFST_DT          IN OUT VARCHAR2,
                                              P_BL_SEQ           IN OUT NUMBER);

    -- Source: BA_OUT_REQS.IMPR_NBR.KEY-NEXT-ITEM (importer of the port else 18-220; no importer with OUT_DIRECTION_CD 1
    --         -> 18-191); the name comes from the Popup LOV (LOV form LOV_IMPR, :GLOBAL.IMPR_NAME)
    -- APEX  : Validation "IMPR_NBR VALIDATION" (CREATE / SAVE) + DA "IMPR_NBR WHEN-VALIDATE-ITEM"
    FUNCTION IMPR_NBR_VALIDATION (P_PORT_CD          IN NUMBER,
                                  P_IMPR_NBR         IN NUMBER,
                                  P_OUT_DIRECTION_CD IN NUMBER)
       RETURN VARCHAR2;

    -- Source: BA_OUT_REQS.BL_SEQ.WHEN-VALIDATE-ITEM (no VSSL_BLS row of the manifest with OUT_DIRECTION_CD 3 ->
    --         'برجاء التأكد من رقم مسلسل البوليصه .. استخدم القائمه')
    -- APEX  : Validation "BL_SEQ VALIDATION" (CREATE / SAVE) + DA "BL_SEQ WHEN-VALIDATE-ITEM"
    FUNCTION BL_SEQ_VALIDATION (P_PORT_CD          IN NUMBER,
                                P_MFST_TYPE        IN NUMBER,
                                P_MFST_NBR         IN NUMBER,
                                P_MFST_DT          IN VARCHAR2,
                                P_BL_SEQ           IN NUMBER,
                                P_OUT_DIRECTION_CD IN NUMBER)
       RETURN VARCHAR2;

    -- Source: BA_OUT_REQS.PRE-INSERT (PU CHK_AGNT_INV: unpaid invoice of the shipping agent; 18-191 / 18-192 owner;
    --         OUT_OWNR_NM '-' for direction 3; the importer name; number = MAX + 1 of the user's port in the fiscal
    --         year (REVENUE.GET_FISCAL_YEAR_START); ACTIVITY 18-11-1)
    -- APEX  : Process "BA_OUT_REQS PRE-INSERT" (After Submit, CREATE, before the Process form)
    PROCEDURE PRE_INSERT (P_PAGE_PK          IN     VARCHAR2,
                          P_PORT_CD          IN     NUMBER,
                          P_OUT_REQ_DT       IN     VARCHAR2,
                          P_OUT_DIRECTION_CD IN     NUMBER,
                          P_IMPR_NBR         IN     NUMBER,
                          P_CURR_PORT_CD     IN     NUMBER,
                          SSO_APP_USER       IN     VARCHAR2,
                          P_GLOBAL_V_WS_ID   IN     VARCHAR2,
                          P_OUT_OWNR_NM      IN OUT VARCHAR2,
                          P_SHPG_AGNT_NBR       OUT NUMBER,
                          P_COLL_ORDR_STA       OUT NUMBER,
                          P_OUT_REQ_NBR         OUT NUMBER);

    -- Source: BA_OUT_REQS.PRE-UPDATE (18-191 / 18-192; ACTIVITY 18-11-2 unless :GLOBAL.FROM_EXEC_FUNS)
    -- APEX  : Process "BA_OUT_REQS PRE-UPDATE" (After Submit, SAVE of an editable request)
    PROCEDURE PRE_UPDATE (P_PAGE_PK          IN VARCHAR2,
                          P_OUT_DIRECTION_CD IN NUMBER,
                          P_IMPR_NBR         IN NUMBER,
                          P_OUT_OWNR_NM      IN VARCHAR2,
                          P_CURR_PORT_CD     IN NUMBER,
                          SSO_APP_USER       IN VARCHAR2,
                          P_GLOBAL_V_WS_ID   IN VARCHAR2);

    -- Source: BA_OUT_REQS.KEY-DELREC (CGRI$CHK_BA_OUT_REQS: out items -> MSG 5) + PRE-DELETE (ACTIVITY 18-11-3)
    -- APEX  : Process "BA_OUT_REQS PRE-DELETE" (After Submit, DELETE)
    PROCEDURE PRE_DELETE (P_PAGE_PK          IN VARCHAR2,
                          P_CURR_PORT_CD     IN NUMBER,
                          SSO_APP_USER       IN VARCHAR2,
                          P_GLOBAL_V_WS_ID   IN VARCHAR2);

    -- Source: BA_OUT_REQS.POST-INSERT (the inserted request stays current)
    -- APEX  : Process "P0_PAGE_PK" (After Submit, CREATE, after the Process form)
    FUNCTION REQUEST_PAGE_PK (P_PORT_CD     IN NUMBER,
                              P_OUT_REQ_NBR IN NUMBER,
                              P_OUT_REQ_DT  IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- BLOCK BA_STRG_REQ_ITEMS  (the storage item of the out items, single record)
    -- =========================================================================
    -- Source: BA_STRG_REQ_ITEMS.PRE-QUERY (the item chosen by STRD_ITEM_SEQ.WHEN-VALIDATE-ITEM, :GLOBAL.EXEC_QUERY_NOW
    --         1; else the storage items with out items of the request: the first one is shown)
    -- APEX  : Process "BA_STRG_REQ_ITEMS PRE-QUERY" (Before Header) -> P4300_ITEM_ROW_ID
    FUNCTION BA_STRG_REQ_ITEMS_PRE_QUERY (P_PAGE_PK       IN VARCHAR2,
                                          P_STRG_REQ_NBR  IN NUMBER,
                                          P_STRG_REQ_DT   IN VARCHAR2,
                                          P_STRD_ITEM_SEQ IN NUMBER)
       RETURN VARCHAR2;

    -- Source: BA_STRG_REQ_ITEMS.POST-QUERY (CGFK$QRY_BA_STRG_REQ_ITEMS_SRI package type name; CGFK$QRY_BA_STRG_REQ_ITEMS_2
    --         container mark of BA_STRG_CNTNRS)
    -- APEX  : Process "BA_STRG_REQ_ITEMS POST-QUERY" (Before Header, item fetched)
    PROCEDURE BA_STRG_REQ_ITEMS_POST_QUERY (P_ITEM_ROW_ID           IN     VARCHAR2,
                                            P_STRD_PT_PKG_TYPE_DESC    OUT VARCHAR2,
                                            P_L_BSC_CNTNR_MRK          OUT VARCHAR2);

    -- Source: BA_STRG_REQ_ITEMS.STRG_REQ_NBR.WHEN-VALIDATE-ITEM / PU CALL_STRG_REQ_NBR_LOV (accepted storage request of the
    --         port else 18-305; STRG_REQ_DT > OUT_REQ_DT -> 18-380; transhipment purpose needs direction 4; goods origin
    --         1 / 2 against the out direction: inline alerts)
    -- APEX  : Validation-like DA "STRG_REQ_NBR WHEN-VALIDATE-ITEM" (FOS CHECK_ERROR); the date is the Additional Output
    FUNCTION STRG_REQ_NBR_VALIDATION (P_PAGE_PK      IN VARCHAR2,
                                      P_STRG_REQ_NBR IN NUMBER,
                                      P_STRG_REQ_DT  IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ.WHEN-VALIDATE-ITEM (item of the storage request else 18-193; a not
    --         repackaged item without balance taken by another out request, a repackaged item without result balance
    --         taken by another request -> 'هذا الصنف تم إخراجه في طلب إخراج آخر برقم ...')
    -- APEX  : DA "STRD_ITEM_SEQ WHEN-VALIDATE-ITEM" (FOS CHECK_ERROR, then Submit ITEM_QUERY)
    FUNCTION STRD_ITEM_SEQ_VALIDATION (P_PAGE_PK       IN VARCHAR2,
                                       P_STRG_REQ_NBR  IN NUMBER,
                                       P_STRG_REQ_DT   IN VARCHAR2,
                                       P_STRD_ITEM_SEQ IN NUMBER)
       RETURN VARCHAR2;

    -- Source: BA_OUT_ITEMS.OUT_PKGS_QTY.WHEN-NEW-ITEM-INSTANCE (first out item of the storage item in the request:
    --         OUT_PKGS_QTY / OUT_PKGS_WGT := PKGS_QTY_BALC / PKGS_WGT_BALC)
    -- APEX  : Process "OUT ITEM DEFAULTS" (Before Header) -> column defaults of OUT_PKGS_QTY / OUT_PKGS_WGT
    PROCEDURE OUT_ITEM_DEFAULTS (P_PAGE_PK         IN     VARCHAR2,
                                 P_ITEM_ROW_ID     IN     VARCHAR2,
                                 P_OUT_QTY_DEFAULT    OUT NUMBER,
                                 P_OUT_WGT_DEFAULT    OUT NUMBER);

    -- =========================================================================
    -- BLOCK BA_OUT_ITEMS  (out items of the storage item / its results)
    -- =========================================================================
    -- Source: SET_OUT_ORDER_STATUS (:GLOBAL.OUT_ITEMS_QUERY_ONLY) + BA_OUT_ITEMS.WHEN-NEW-RECORD-INSTANCE (BL of EDI_STA_CD
    --         4 -> query only; a delivery, transhipment or transit of the row -> no update / delete)
    -- APEX  : Read Only condition of the grid columns (per row)
    FUNCTION BA_OUT_ITEMS_READ_ONLY (P_PAGE_PK     IN VARCHAR2,
                                     P_ITEM_ROW_ID IN VARCHAR2,
                                     P_JOB_ID      IN NUMBER,
                                     P_USER_TYPE   IN NUMBER,
                                     ROW_ID        IN VARCHAR2)
       RETURN BOOLEAN;

    -- Source: relation CGFK$OTI_RRI_FK (an out item of a repackaged storage item belongs to one of its results; PRE-BLOCK
    --         :GLOBAL.QTY_ITEM) - APEX-only check of the result column
    -- APEX  : Grid validation "BA_OUT_ITEMS RSLTD_ITEM_SEQ VALIDATION"
    FUNCTION RSLTD_ITEM_SEQ_VALIDATION (P_ITEM_ROW_ID  IN VARCHAR2,
                                        RSLTD_ITEM_SEQ IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: BA_OUT_ITEMS.VSSL_ITEM_SEQ.WHEN-VALIDATE-ITEM (OUT_DIRECTION_CD 3 -> required: 'يجب أدخال صنف البوليصه ...')
    -- APEX  : Grid validation "BA_OUT_ITEMS VSSL_ITEM_SEQ VALIDATION"
    FUNCTION VSSL_ITEM_SEQ_VALIDATION (P_PAGE_PK     IN VARCHAR2,
                                       VSSL_ITEM_SEQ IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: BA_OUT_ITEMS.OUT_PKGS_QTY.WHEN-VALIDATE-ITEM (<= 0 -> 18-360; more than the balance -> 18-365; direction
    --         4 / 6 = the storage balance; direction 3 = ACTL_QTY of the BL item)
    -- APEX  : Grid validation "BA_OUT_ITEMS OUT_PKGS_QTY VALIDATION"
    FUNCTION OUT_PKGS_QTY_VALIDATION (P_PAGE_PK      IN VARCHAR2,
                                      P_ITEM_ROW_ID  IN VARCHAR2,
                                      ROW_ID         IN VARCHAR2,
                                      RSLTD_ITEM_SEQ IN VARCHAR2,
                                      VSSL_ITEM_SEQ  IN VARCHAR2,
                                      OUT_PKGS_QTY   IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: BA_OUT_ITEMS.OUT_PKGS_QTY.WHEN-VALIDATE-ITEM (the whole balance -> OUT_PKGS_WGT := the whole weight balance)
    -- APEX  : DA "BA_OUT_ITEMS OUT_PKGS_QTY WHEN-VALIDATE-ITEM" (grid column, native server code)
    PROCEDURE OUT_PKGS_QTY_VALIDATE_ITEM (P_PAGE_PK      IN     VARCHAR2,
                                          P_ITEM_ROW_ID  IN     VARCHAR2,
                                          ROW_ID         IN     VARCHAR2,
                                          RSLTD_ITEM_SEQ IN     NUMBER,
                                          VSSL_ITEM_SEQ  IN     NUMBER,
                                          OUT_PKGS_QTY   IN     NUMBER,
                                          OUT_PKGS_WGT   IN OUT NUMBER);

    -- Source: BA_OUT_ITEMS.OUT_PKGS_WGT.WHEN-VALIDATE-ITEM (<= 0 -> 18-370; more than the balance -> 18-375; the whole
    --         quantity needs the whole weight -> 18-8; direction 4 / 6 = the storage balance; direction 3 = ACTL_WGT)
    -- APEX  : Grid validation "BA_OUT_ITEMS OUT_PKGS_WGT VALIDATION"
    FUNCTION OUT_PKGS_WGT_VALIDATION (P_PAGE_PK      IN VARCHAR2,
                                      P_ITEM_ROW_ID  IN VARCHAR2,
                                      ROW_ID         IN VARCHAR2,
                                      RSLTD_ITEM_SEQ IN VARCHAR2,
                                      VSSL_ITEM_SEQ  IN VARCHAR2,
                                      OUT_PKGS_QTY   IN VARCHAR2,
                                      OUT_PKGS_WGT   IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: BA_OUT_ITEMS.PRE-INSERT (alerts 'يجب إدخال الكمية المخرجة' / 'يجب إدخال الوزن المخرج'; OUT_ITEM_SEQ MAX + 1
    --         of the request; keys copied from BA_OUT_REQS / the storage item / the result), WHEN-VALIDATE-RECORD (18-355
    --         repackaging request not accepted; the balance moves), WHEN-REMOVE-RECORD (the balance back),
    --         CGRI$CHK_BA_OUT_ITEMS (BL_ITEM_ENTRIES / SEA_DLVY_ITEMS -> MSG 5). A deleted row that an earlier delete of
    --         the same save removed already is skipped.
    -- APEX  : Interactive Grid DML BA_OUT_ITEMS (PL/SQL Code, one call per row)
    PROCEDURE BA_OUT_ITEMS_SAVE_ROW (APEX$ROW_STATUS IN VARCHAR2,
                                     ROW_ID          IN VARCHAR2,
                                     P_PAGE_PK       IN VARCHAR2,
                                     P_ITEM_ROW_ID   IN VARCHAR2,
                                     P_JOB_ID        IN NUMBER,
                                     P_USER_TYPE     IN NUMBER,
                                     RSLTD_ITEM_SEQ  IN NUMBER,
                                     VSSL_ITEM_SEQ   IN NUMBER,
                                     OUT_PKGS_QTY    IN NUMBER,
                                     OUT_PKGS_WGT    IN NUMBER,
                                     OUT_ITEM_RMRKS  IN VARCHAR2);

    -- Source: FORM.POST-DATABASE-COMMIT -> PU ADJUST_ITEM_QTY_WGT (balance = ACTL_QTY / ACTL_WGT of the item, or
    --         RSLTD_QTY / RSLTD_WGT of the results, minus the out items)
    -- APEX  : Process "ADJUST_ITEM_QTY_WGT" (After Submit, SAVE, after the grid save)
    PROCEDURE ADJUST_ITEM_QTY_WGT (P_ITEM_ROW_ID IN VARCHAR2);

    -- =========================================================================
    -- FUNCTIONS (side menu)
    -- =========================================================================
    -- Source: PU ADJ_FUNS (TMPLT.DISABLE_ALL_FUNS, then ENABLE_FUN by status, goods origin of the storage request,
    --         export declaration and delivery)
    -- APEX  : Process "ADJ_FUNS" (Before Header) -> P4300_ADJ_FUNS (Page Functions allow-list)
    FUNCTION ADJ_FUNS (P_PAGE_PK      IN VARCHAR2,
                       P_STRG_REQ_NBR IN NUMBER,
                       P_STRG_REQ_DT  IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: PU EXEC_FUNS / OUT_ALL_ITEMS_PROC / DEL_ALL_ITEMS_PROC / CHECK_MOVING_BL (ADJ_FUNS rules; 18-350 no out
    --         item for ACCEPT_REQ; the STR.DISPARBMSG(18, n, 'CONFIRM') texts 385, 395, 101, 102, 103 (+ 187 / 188),
    --         215)
    -- APEX  : DA "<CODE> EXECUTE-FUNCTION" (FOS) -> P4300_CONFIRM_TEXT
    PROCEDURE CHECK_FUNCTION (FUNCTION_CODE   IN     VARCHAR2,
                              P_PAGE_PK       IN     VARCHAR2,
                              P_STRG_REQ_NBR  IN     NUMBER,
                              P_STRG_REQ_DT   IN     VARCHAR2,
                              P_STRD_ITEM_SEQ IN     NUMBER,
                              P_CONFIRM_TEXT     OUT VARCHAR2);

    -- Source: TMPLT EXECUTE_FUNCTION: EXEC_FUNS of a data function (submit), CALL_FORM of a module (OPEN_OUT_ITEMS /
    --         OPEN_IN_ITEMS: P_PORT_CD, P_REQ_NBR, P_REQ_DT of the storage request), REP.Run_Product of the report
    --         (PRINT_REQ: P_PORT_CD, P_REQ_NBR, P_REQ_DT 'MI-MM-RRRR'); RELEAS_EXP_DCLT not converted (spec D6)
    -- APEX  : DA "FUNCTION CONFIRMED" (FOS) -> P4300_CALL_URL / P4300_CALL_TARGET (SUBMIT / REDIRECT / _blank / NONE)
    PROCEDURE CALL_FUNCTION (FUNCTION_CODE   IN     VARCHAR2,
                             P_PAGE_PK       IN     VARCHAR2,
                             P_STRG_REQ_NBR  IN     NUMBER,
                             P_STRG_REQ_DT   IN     VARCHAR2,
                             P_STRD_ITEM_SEQ IN     NUMBER,
                             P_MODULE_ID     IN     NUMBER,
                             P_CURR_PORT_CD  IN     NUMBER,
                             APP_ID          IN     NUMBER,
                             P_CALL_URL         OUT VARCHAR2,
                             P_CALL_TARGET      OUT VARCHAR2);

    -- Source: PU EXEC_FUNS (OUT_ALL -> OUT_ALL_ITEMS_PROC, OUT_SELECTED_ITEMS -> OUT_SELECTED_ITEMS_PROC (the item shown,
    --         spec D3), DEL_ALL -> DEL_ALL_ITEMS_PROC, TRNFR2REVIEW -> 2 / 18-11-4, REJECT_REQ -> 3 / 18-11-5,
    --         ACCEPT_REQ -> CHECK_MOVING_BL + 4 / 18-11-7, CRRCT_REQ -> UNCHECK_MOVING_BL + 2 / 18-11-8;
    --         DO_KEY('COMMIT_FORM') = the page commit)
    -- APEX  : Process "EXECUTE-FUNCTION" (After Submit, request EXECUTE_FUNCTION)
    PROCEDURE EXEC_FUNS (FUNCTION_CODE    IN     VARCHAR2,
                         P_PAGE_PK        IN     VARCHAR2,
                         P_STRG_REQ_NBR   IN     NUMBER,
                         P_STRG_REQ_DT    IN     VARCHAR2,
                         P_STRD_ITEM_SEQ  IN     NUMBER,
                         P_CURR_PORT_CD   IN     NUMBER,
                         SSO_APP_USER     IN     VARCHAR2,
                         P_GLOBAL_V_WS_ID IN     VARCHAR2,
                         P_MESSAGE           OUT VARCHAR2);

    -- =========================================================================
    -- UI LOGIC (comments only, see the body)
    -- =========================================================================
END SPSS4300;
/
SHOW ERRORS

CREATE OR REPLACE PUBLIC SYNONYM SPSS4300 FOR LIB_APX_USR.SPSS4300;
GRANT EXECUTE ON LIB_APX_USR.SPSS4300 TO LIB_USR;
GRANT EXECUTE ON LIB_APX_USR.SPSS4300 TO SECURITY_DEFAULT;
GRANT EXECUTE ON LIB_APX_USR.SPSS4300 TO SECURITY_PROD;
GRANT EXECUTE ON LIB_APX_USR.SPSS4300 TO CUSTOMS;
