-- =============================================================================
-- Package     : SPSS4200             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS4200.fmb (Oracle Forms 12c, Designer module SPSS4200) - repackaging requests of the bonded (deposit)
--               area: the request BA_REPKG_REQS (single record, insert / update / delete, number from PRE-INSERT) on an
--               accepted storage request (BA_STRG_REQS, REQ_STA_CD 4), the storage item being repackaged
--               BA_STRG_REQ_ITEM2 (base table BA_STRG_REQ_ITEMS, single record, joined by REPKG_REQ_NBR / REPKG_REQ_DT)
--               and its resulting items BA_RPKG_RSLTD_ITEMS (3 rows, insert / update / delete; the storage item balances
--               PKGS_QTY_BALC / PKGS_WGT_BALC move with them). The side menu (PU EXEC_FUNS) moves the request through its
--               states (TRNFR2REVIEW, REJECT_REQ, ACCEPT_REQ, CRRCT_REQ), deletes all results of the item (DEL_ALL),
--               prints the request and opens the item modules of the storage request.
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS, built from f345)
--               page 4200 (Form region BA_REPKG_REQS i/u/d + Region Display Selector with the fetch-only Form region
--               BA_STRG_REQ_ITEM2 and the editable Interactive Grid BA_RPKG_RSLTD_ITEMS), search page 420001 (LOV form
--               LOV_BA_REPKG_REQS)
-- Author      : Claude Code
-- Created     : 2026-12-05
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> f345 HELPERS -> BLOCK BA_REPKG_REQS -> BLOCK BA_STRG_REQ_ITEM2 -> BLOCK BA_RPKG_RSLTD_ITEMS ->
--               FUNCTIONS (docs/f345_reference_standard.md §10). No UI state, no session-state reads: every value comes
--               in as a parameter. The open request is P0_PAGE_PK (ROWID of BA_REPKG_REQS), its storage item
--               P4200_ITEM_ROW_ID (ROWID of BA_STRG_REQ_ITEMS), a result row ROW_ID (ROWID of BA_RPKG_RSLTD_ITEMS).
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P4200_<ITEM> -> P_<ITEM>; grid columns keep their names (RPKG_QTY ...);
--               application items keep their names (P_JOB_ID; :PARAMETER.P_USER_TYPE = V_USR_TYPE -> P_USER_TYPE).
--               Inside SQL a parameter is qualified with its member name.
-- Dates       : REPKG_REQ_DT, STRG_REQ_DT are Hijri dates shown as text in FORMS_APX.HIJRI_DATE_FORMAT.
-- Messages    : STR.DISPARBMSG(18, n) = FORMS_APX.DISPLAY_ARABIC_ERROR / ARABIC_MESSAGE (CIC_AMSG table); Forms
--               literals verbatim.
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no qualified expressions (18c); no BOOLEAN in SQL;
--               no COMMIT / ROLLBACK (the page commits).
-- Owner       : LIB_APX_USR; public synonym SPSS4200 + EXECUTE grants at the end of this file.
-- Status      : NOT COMPILED. Needs SELECT on SD_PORTS, BA_STRG_REQS, BA_OUT_ITEMS, VSSL_BLS, PKG_TYPES,
--               SC_SYSTEM_OBJECTS, SC_PORT_SETTING, APEX_APPLICATION_PAGE_ITEMS / APEX_APPLICATION_PAGES; SELECT, INSERT,
--               UPDATE, DELETE on BA_REPKG_REQS, BA_RPKG_RSLTD_ITEMS; SELECT, UPDATE on BA_STRG_REQ_ITEMS; EXECUTE on
--               REVENUE, ACTIVITY_DB, FORMS_APX.
-- History     : 2026-12-05 Claude Code 001 Initial migration (steps 02 - 04)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS4200 AS
   -- 002 2026-12-15 Claude Code: links to other form pages send request CALLER_PARAMETERS (SCREEN ENTRY RESET
   --     keeps the caller parameters of the URL; scripts/screen_entry_reset.py)
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '002';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '002';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '002';

   FUNCTION PKG_VERSION
      RETURN VARCHAR2;

   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS4200';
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
    -- Source: f345 P0_PAGE_PK (key = ROWID of BA_REPKG_REQS; URL-safe ROWID of the search page 420001)
    -- APEX  : Process "P0_PAGE_PK CHECK" (Before Header)
    PROCEDURE P0_PAGE_PK_CHECK (P_PAGE_PK IN OUT VARCHAR2);

    -- =========================================================================
    -- BLOCK BA_REPKG_REQS  (repackaging request, single record)
    -- =========================================================================
    -- Source: BA_REPKG_REQS.WHEN-NEW-RECORD-INSTANCE (PORT_CD := :PARAMETER.P_CURR_PORT_CD + its name unless the port
    --         is NULL / 99) + REPKG_REQ_DT.WHEN-NEW-ITEM-INSTANCE (REPKG_REQ_DT := HIJDATE.CUR_HIJ_DATE)
    -- APEX  : Process "WHEN-CREATE-RECORD" (Before Header, no request open)
    PROCEDURE WHEN_CREATE_RECORD (P_CURR_PORT_CD    IN     NUMBER,
                                  P_PORT_CD            OUT NUMBER,
                                  P_REPKG_REQ_DT       OUT VARCHAR2,
                                  P_L_SDP_PORT_NAME    OUT VARCHAR2);

    -- Source: BA_REPKG_REQS.POST-QUERY (CGFK$QRY_BA_REPKG_REQS_REPRQ_S port name; CGFK$QRY_BA_REPKG_REQS_REPRQ_B owner,
    --         goods origin and purpose of the storage request; NO_DATA_FOUND -> the values stay empty). The list items
    --         GOODS_ORIGIN_CD / STRG_DIRECTION_CD are shown by their CG_REF_CODES meaning.
    -- APEX  : Process "POST-QUERY" (Before Header, request open)
    PROCEDURE POST_QUERY (P_PORT_CD           IN     NUMBER,
                          P_STRG_REQ_NBR      IN     NUMBER,
                          P_STRG_REQ_DT       IN     VARCHAR2,
                          P_L_SDP_PORT_NAME      OUT VARCHAR2,
                          P_OWNER_NAME           OUT VARCHAR2,
                          P_GOODS_ORIGIN         OUT VARCHAR2,
                          P_STRG_DIRECTION       OUT VARCHAR2);

    -- Source: PU SET_REPKG_ORDER_STATUS (queried request: REPKG_RMRKS and the results block editable only for
    --         REQ_STA_CD 1 / 3 with P_USER_TYPE 3 or JOB_ID 1 / 2, REQ_STA_CD 2 with JOB_ID 1 / 2; a new request is editable)
    -- APEX  : Read Only condition of P4200_REPKG_RMRKS, PRE-UPDATE / Process form conditions
    FUNCTION BA_REPKG_REQS_IS_READ_ONLY (P_PAGE_PK   IN VARCHAR2,
                                         P_JOB_ID    IN NUMBER,
                                         P_USER_TYPE IN NUMBER)
       RETURN BOOLEAN;

    -- Source: BA_REPKG_REQS.PORT_CD.WHEN-VALIDATE-ITEM (SD_PORTS PORT_STATUS 1 else STR.DISPARBMSG(18, 200);
    --         CGFK$CHK_BA_REPKG_REQS_REPRQ_S 'رمز الجمرك غير صحيح')
    -- APEX  : Validation "PORT_CD VALIDATION" (CREATE); the name is the Additional Output of the Popup LOV
    FUNCTION PORT_CD_VALIDATION (P_PORT_CD IN NUMBER)
       RETURN VARCHAR2;

    -- Source: BA_REPKG_REQS.REPKG_REQ_NBR.WHEN-VALIDATE-ITEM (no request of the port with this number ->
    --         STR.DISPARBMSG(18, 285))
    -- APEX  : Validation "REPKG_REQ_NBR VALIDATION" (EXECUTE_QUERY)
    FUNCTION REPKG_REQ_NBR_VALIDATION (P_PORT_CD       IN NUMBER,
                                       P_REPKG_REQ_NBR IN NUMBER)
       RETURN VARCHAR2;

    -- Source: REPKG_REQ_NBR.WHEN-VALIDATE-ITEM + REPKG_REQ_DT.WHEN-NEW-ITEM-INSTANCE (:GLOBAL.REPKG_REQ_COUNT 1 ->
    --         EXECUTE_QUERY, > 1 -> CALL_REPKG_REQ_NBR_LOV = search page 420001)
    -- APEX  : DA "REPKG_REQ_NBR WHEN-VALIDATE-ITEM" (FOS) -> P4200_REPKG_REQ_EXISTS (Y / M)
    PROCEDURE REPKG_REQ_NBR_VALIDATE_ITEM (P_PORT_CD          IN     NUMBER,
                                           P_REPKG_REQ_NBR    IN     NUMBER,
                                           P_REPKG_REQ_EXISTS    OUT VARCHAR2);

    -- Source: PRE-QUERY of the EXECUTE_QUERY of REPKG_REQ_DT.WHEN-NEW-ITEM-INSTANCE (newest request of the number)
    -- APEX  : Process "EXECUTE-QUERY" (After Submit, request EXECUTE_QUERY) -> P0_PAGE_PK
    FUNCTION PRE_QUERY (P_PORT_CD       IN NUMBER,
                        P_REPKG_REQ_NBR IN NUMBER)
       RETURN VARCHAR2;

    -- Source: BA_REPKG_REQS.REPKG_REQ_DT.WHEN-VALIDATE-ITEM (Hijri date; > today -> 18-290; STRG_REQ_DT > REPKG_REQ_DT
    --         -> 18-300)
    -- APEX  : Validation "REPKG_REQ_DT VALIDATION" (CREATE) + DA "REPKG_REQ_DT WHEN-VALIDATE-ITEM"
    FUNCTION REPKG_REQ_DT_VALIDATION (P_REPKG_REQ_DT IN VARCHAR2,
                                      P_STRG_REQ_DT  IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: BA_REPKG_REQS.STRG_REQ_NBR.WHEN-VALIDATE-ITEM / PU CALL_STRG_REQ_NBR_LOV (storage request of the port with
    --         REQ_STA_CD 4 else 18-305 / 18-310; STRG_REQ_DT > REPKG_REQ_DT -> 18-300; STRG_DIRECTION_CD 4 -> 'لا يمكن
    --         عمل طلب إعادة تغليف على طلب تخزين الغرض منه المسافنة')
    -- APEX  : Validation "STRG_REQ_NBR VALIDATION" (CREATE) + DA "STRG_REQ_NBR WHEN-VALIDATE-ITEM" (the values of the
    --         request are the Additional Outputs of the Popup LOV SPSS4200_STORAGE_REQUESTS)
    FUNCTION STRG_REQ_NBR_VALIDATION (P_PORT_CD       IN NUMBER,
                                      P_STRG_REQ_NBR  IN NUMBER,
                                      P_STRG_REQ_DT   IN VARCHAR2,
                                      P_REPKG_REQ_DT  IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: BA_REPKG_REQS.PRE-INSERT (REVENUE.GET_FISCAL_YEAR_START; REPKG_REQ_NBR := MAX + 1 of the user's port in the
    --         fiscal year; ACTIVITY.ADD_ACTIVITY(18, 10, 1))
    -- APEX  : Process "BA_REPKG_REQS PRE-INSERT" (After Submit, CREATE)
    PROCEDURE PRE_INSERT (P_PAGE_PK          IN     VARCHAR2,
                          P_PORT_CD          IN     NUMBER,
                          P_REPKG_REQ_DT     IN     VARCHAR2,
                          P_CURR_PORT_CD     IN     NUMBER,
                          SSO_APP_USER       IN     VARCHAR2,
                          P_GLOBAL_V_WS_ID   IN     VARCHAR2,
                          P_REPKG_REQ_NBR       OUT NUMBER);

    -- Source: BA_REPKG_REQS.PRE-UPDATE (:GLOBAL.FROM_EXEC_FUNS = 0 -> ACTIVITY.ADD_ACTIVITY(18, 10, 2))
    -- APEX  : Process "BA_REPKG_REQS PRE-UPDATE" (After Submit, SAVE)
    PROCEDURE PRE_UPDATE (P_PAGE_PK          IN VARCHAR2,
                          P_CURR_PORT_CD     IN NUMBER,
                          SSO_APP_USER       IN VARCHAR2,
                          P_GLOBAL_V_WS_ID   IN VARCHAR2);

    -- Source: BA_REPKG_REQS.KEY-DELREC (CGRI$CHK_BA_REPKG_REQS: BA_STRG_REQ_ITEMS of the request -> MSGGETTEXT 5;
    --         WHEN-NEW-RECORD-INSTANCE: BA_OUT_ITEMS of its items -> not deletable) + PRE-DELETE (ACTIVITY 18-10-3)
    -- APEX  : Process "BA_REPKG_REQS PRE-DELETE" (After Submit, DELETE)
    PROCEDURE PRE_DELETE (P_PAGE_PK          IN VARCHAR2,
                          P_CURR_PORT_CD     IN NUMBER,
                          SSO_APP_USER       IN VARCHAR2,
                          P_GLOBAL_V_WS_ID   IN VARCHAR2);

    -- Source: the request stays current after COMMIT_FORM (key of the inserted row)
    -- APEX  : Process "P0_PAGE_PK" (After Submit, CREATE)
    FUNCTION REQUEST_PAGE_PK (P_PORT_CD       IN NUMBER,
                              P_REPKG_REQ_NBR IN NUMBER,
                              P_REPKG_REQ_DT  IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- BLOCK BA_STRG_REQ_ITEM2  (storage item being repackaged, single record)
    -- =========================================================================
    -- Source: relation BA_STRG_REQ_ITEM2 (REPKG_REQ_NBR / REPKG_REQ_DT of the request) + PRE-QUERY of the item chosen by
    --         STRD_ITEM_SEQ (:GLOBAL.STRD_ITEM_SEQ, REPKG_REQ_NBR NULL). Returns the ROWID of the chosen item of the
    --         storage request (free or of this request), else of the first item attached to the request.
    -- APEX  : Process "BA_STRG_REQ_ITEM2 PRE-QUERY" (Before Header) -> P4200_ITEM_ROW_ID
    FUNCTION BA_STRG_REQ_ITEM2_PRE_QUERY (P_PAGE_PK       IN VARCHAR2,
                                          P_STRD_ITEM_SEQ IN NUMBER)
       RETURN VARCHAR2;

    -- Source: BA_STRG_REQ_ITEM2.POST-QUERY (CGFK$QRY_BA_STRG_REQ_ITEM2_SRI: package type description)
    -- APEX  : Process "BA_STRG_REQ_ITEM2 POST-QUERY" (Before Header)
    PROCEDURE BA_STRG_REQ_ITEM2_POST_QUERY (P_PKG_TYPE_CD      IN     NUMBER,
                                            P_PT_PKG_TYPE_DESC    OUT VARCHAR2);

    -- Source: BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ.WHEN-VALIDATE-ITEM (item of the storage request else 18-345) + POST-QUERY
    --         (item of another repackaging request -> 18-340)
    -- APEX  : DA "STRD_ITEM_SEQ WHEN-VALIDATE-ITEM" (FOS), then Submit ITEM_QUERY
    FUNCTION STRD_ITEM_SEQ_VALIDATION (P_PAGE_PK       IN VARCHAR2,
                                       P_STRD_ITEM_SEQ IN NUMBER)
       RETURN VARCHAR2;

    -- Source: BA_STRG_REQ_ITEM2.POST-QUERY (REPKG_REQ_NBR / DT := the request's) + PRE-UPDATE (no result -> NULL) +
    --         BA_RPKG_RSLTD_ITEMS.KEY-DELREC (item without results detached)
    -- APEX  : Process "BA_STRG_REQ_ITEM2 SAVE_ROW" (After Submit, SAVE, after the results grid)
    PROCEDURE BA_STRG_REQ_ITEM2_SAVE_ROW (P_PAGE_PK     IN VARCHAR2,
                                          P_ITEM_ROW_ID IN VARCHAR2);

    -- =========================================================================
    -- BLOCK BA_RPKG_RSLTD_ITEMS  (resulting items, 3 rows)
    -- =========================================================================
    -- Source: PU SET_REPKG_ORDER_STATUS (:GLOBAL.RSLTD_QUERY_ONLY) + WHEN-NEW-BLOCK-INSTANCE (BA_OUT_ITEMS of the item
    --         18-7; BL STRG_LOC_CD 3 / 5) + WHEN-NEW-RECORD-INSTANCE (BL EDI_STA_CD 4 query only; a result with
    --         BA_OUT_ITEMS not updatable / deletable). ROW_ID NULL = the grid test.
    -- APEX  : Read Only condition of the grid columns (per row)
    FUNCTION BA_RPKG_RSLTD_ITEMS_READ_ONLY (P_PAGE_PK     IN VARCHAR2,
                                            P_ITEM_ROW_ID IN VARCHAR2,
                                            P_JOB_ID      IN NUMBER,
                                            P_USER_TYPE   IN NUMBER,
                                            ROW_ID        IN VARCHAR2)
       RETURN BOOLEAN;

    -- Source: BA_RPKG_RSLTD_ITEMS.RPKG_QTY.WHEN-VALIDATE-ITEM (<= 0 -> 18-315; delta > PKGS_QTY_BALC -> 18-320)
    -- APEX  : Validation "BA_RPKG_RSLTD_ITEMS RPKG_QTY VALIDATION" (grid row)
    FUNCTION RPKG_QTY_VALIDATION (P_ITEM_ROW_ID IN VARCHAR2,
                                  ROW_ID        IN VARCHAR2,
                                  RPKG_QTY      IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: BA_RPKG_RSLTD_ITEMS.RPKG_QTY.WHEN-VALIDATE-ITEM (delta = PKGS_QTY_BALC -> RPKG_WGT := RPKG_WGT2 +
    --         PKGS_WGT_BALC)
    -- APEX  : DA "BA_RPKG_RSLTD_ITEMS RPKG_QTY WHEN-VALIDATE-ITEM" (grid column, native server code)
    PROCEDURE RPKG_QTY_WHEN_VALIDATE_ITEM (P_ITEM_ROW_ID IN     VARCHAR2,
                                           ROW_ID        IN     VARCHAR2,
                                           RPKG_QTY      IN     NUMBER,
                                           RPKG_WGT      IN OUT NUMBER);

    -- Source: BA_RPKG_RSLTD_ITEMS.PKG_TYPE_CD.WHEN-VALIDATE-ITEM (PKG_TYPES status 1 else 18-325; CGFK 'رمز غير صحيح')
    -- APEX  : Validation "BA_RPKG_RSLTD_ITEMS PKG_TYPE_CD VALIDATION" (grid row); the description is the Additional
    --         Output of the Popup LOV LOV_PKG_TYPES
    FUNCTION PKG_TYPE_CD_VALIDATION (PKG_TYPE_CD IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: BA_RPKG_RSLTD_ITEMS.RPKG_WGT.WHEN-VALIDATE-ITEM (<= 0 -> 18-330; delta > PKGS_WGT_BALC -> 18-335; the whole
    --         quantity balance repackaged and the weight delta <> PKGS_WGT_BALC -> 18-6)
    -- APEX  : Validation "BA_RPKG_RSLTD_ITEMS RPKG_WGT VALIDATION" (grid row)
    FUNCTION RPKG_WGT_VALIDATION (P_ITEM_ROW_ID IN VARCHAR2,
                                  ROW_ID        IN VARCHAR2,
                                  RPKG_QTY      IN VARCHAR2,
                                  RPKG_WGT      IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: block BA_RPKG_RSLTD_ITEMS DML: PRE-INSERT (RSLTD_ITEM_SEQ := MAX + 1, RSLTD_QTY_BALC / RSLTD_WGT_BALC :=
    --         RSLTD_QTY / RSLTD_WGT), WHEN-VALIDATE-RECORD / WHEN-REMOVE-RECORD (the item balances minus / plus the
    --         repackaged quantity and weight, posted with BA_STRG_REQ_ITEM2), KEY-DELREC (CGRI$CHK_BA_RPKG_RSLTD_ITEMS:
    --         BA_OUT_ITEMS -> MSGGETTEXT 5), the read-only rules of BA_RPKG_RSLTD_ITEMS_READ_ONLY.
    -- APEX  : Process "BA_RPKG_RSLTD_ITEMS - Save Interactive Grid Data" (PL/SQL Code, row by row)
    PROCEDURE BA_RPKG_RSLTD_ITEMS_SAVE_ROW (APEX$ROW_STATUS IN VARCHAR2,
                                            ROW_ID          IN VARCHAR2,
                                            P_PAGE_PK       IN VARCHAR2,
                                            P_ITEM_ROW_ID   IN VARCHAR2,
                                            P_JOB_ID        IN NUMBER,
                                            P_USER_TYPE     IN NUMBER,
                                            RSLTD_ITEM_DESC IN VARCHAR2,
                                            RPKG_QTY        IN NUMBER,
                                            RSLTD_QTY       IN NUMBER,
                                            PKG_TYPE_CD     IN NUMBER,
                                            RPKG_WGT        IN NUMBER,
                                            RSLTD_WGT       IN NUMBER);

    -- =========================================================================
    -- FUNCTIONS (side menu: PU ADJ_FUNS / EXEC_FUNS, TMPLT EXECUTE_FUNCTION)
    -- =========================================================================
    -- Source: PU ADJ_FUNS (queried request: OPEN_OUT_ITEMS for GOODS_ORIGIN_CD 1 else OPEN_IN_ITEMS; REQ_STA_CD 1 / 3
    --         TRNFR2REVIEW, DEL_ALL; 2 REJECT_REQ, ACCEPT_REQ; 4 CRRCT_REQ; PRINT_REQ not adjusted)
    -- APEX  : Process "ADJ_FUNS" (Before Header) -> P4200_ADJ_FUNS (allow-list of the f345 Page Functions)
    FUNCTION ADJ_FUNS (P_PAGE_PK IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: TMPLT EXECUTE_FUNCTION (function enabled) + the STR.DISPARBMSG(18, n, 'CONFIRM') of PU EXEC_FUNS / ACCEPT_REQ
    --         (101, 102, 103 [+ 270 when items keep a balance], 215); DEL_ALL needs the current item
    -- APEX  : DA "<code> EXECUTE-FUNCTION" (FOS) -> P4200_CONFIRM_TEXT, then apex.message.confirm
    PROCEDURE CHECK_FUNCTION (FUNCTION_CODE   IN     VARCHAR2,
                              P_PAGE_PK       IN     VARCHAR2,
                              P_STRD_ITEM_SEQ IN     NUMBER,
                              P_CONFIRM_TEXT     OUT VARCHAR2);

    -- Source: TMPLT EXECUTE_FUNCTION: EXEC_FUNS of a data function (page submit), CALL_FORM of a module (OPEN_OUT_ITEMS /
    --         OPEN_IN_ITEMS: P_PORT_CD, P_REQ_NBR = STRG_REQ_NBR, P_REQ_DT = STRG_REQ_DT), REP.Run_Product of the report
    --         (PRINT_REQ: P_PORT_CD, P_REQ_NBR = REPKG_REQ_NBR, P_REQ_DT 'MI-MM-RRRR')
    -- APEX  : DA "FUNCTION CONFIRMED" (FOS) -> P4200_CALL_URL / P4200_CALL_TARGET (SUBMIT / REDIRECT / _blank / NONE)
    PROCEDURE CALL_FUNCTION (FUNCTION_CODE   IN     VARCHAR2,
                             P_PAGE_PK       IN     VARCHAR2,
                             P_STRD_ITEM_SEQ IN     NUMBER,
                             P_MODULE_ID     IN     NUMBER,
                             P_CURR_PORT_CD  IN     NUMBER,
                             APP_ID          IN     NUMBER,
                             P_CALL_URL         OUT VARCHAR2,
                             P_CALL_TARGET      OUT VARCHAR2);

    -- Source: PU EXEC_FUNS (TRNFR2REVIEW -> REQ_STA_CD 2 / 18-10-4 (no result of the item -> 18-265), REJECT_REQ -> 3 /
    --         18-10-5, ACCEPT_REQ -> PU ACCEPT_REQ (the left balances become results) + 4 / 18-10-7, CRRCT_REQ -> 2 /
    --         18-10-8, DEL_ALL -> PU DEL_ALL_ITEMS_PROC; DO_KEY('COMMIT_FORM') = the page commit)
    -- APEX  : Process "EXECUTE-FUNCTION" (After Submit, request EXECUTE_FUNCTION)
    PROCEDURE EXEC_FUNS (FUNCTION_CODE    IN     VARCHAR2,
                         P_PAGE_PK        IN     VARCHAR2,
                         P_STRD_ITEM_SEQ  IN     NUMBER,
                         P_CURR_PORT_CD   IN     NUMBER,
                         SSO_APP_USER     IN     VARCHAR2,
                         P_GLOBAL_V_WS_ID IN     VARCHAR2,
                         P_MESSAGE           OUT VARCHAR2);

    -- =========================================================================
    -- UI LOGIC (comments only, see the body)
    -- =========================================================================
END SPSS4200;
/
SHOW ERRORS

CREATE OR REPLACE PUBLIC SYNONYM SPSS4200 FOR LIB_APX_USR.SPSS4200;
GRANT EXECUTE ON LIB_APX_USR.SPSS4200 TO LIB_USR;
GRANT EXECUTE ON LIB_APX_USR.SPSS4200 TO SECURITY_DEFAULT;
GRANT EXECUTE ON LIB_APX_USR.SPSS4200 TO SECURITY_PROD;
GRANT EXECUTE ON LIB_APX_USR.SPSS4200 TO CUSTOMS;
