-- =============================================================================
-- Package     : SPSS4130             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS4130.fmb (Oracle Forms 12c, Designer module SPSS4130) - containers and items of a bonded-area
--               storage request whose goods come from inside the Kingdom / another customs: the header BA_STRG_REQS
--               (single record; Update / Delete Allowed = false, every item Insert / Update Allowed = false - a
--               query-only selector of the request), and on the tab canvas CG$M_TAB_1 the detail blocks BA_STRG_CNTNRS
--               (insert / delete) and BA_STRG_REQ_ITEMS (insert / update / delete)
-- Caller      : SPSS4120 function OPEN_IN_ITEMS (SPSS4120.CALL_FUNCTION -> page 4130 with P4130_MODULE_ID,
--               P4130_P_PORT_CD, P4130_P_REQ_NBR, P4130_P_REQ_DT)
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS, built from f345)
--               page 4130 (SPSS4130: header Form region + Tabs Container with the editable grids BA_STRG_CNTNRS and
--               BA_STRG_REQ_ITEMS); no search page
-- Author      : Claude Code
-- Created     : 2026-12-02
-- Version     : 001 (2026-12-02) initial migration
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> FORM LEVEL -> BLOCK BA_STRG_REQS -> BLOCK BA_STRG_CNTNRS -> BLOCK BA_STRG_REQ_ITEMS
--               (docs/f345_reference_standard.md §10). No UI state, no session-state reads: every value comes in as a
--               parameter. The open request is P0_PAGE_PK (ROWID of BA_STRG_REQS).
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P4130_<ITEM> -> P_<ITEM>, P4130_P_<X> -> P_<X>; IG columns and
--               application items keep their names. Inside SQL a parameter is qualified with its member name.
-- Dates       : STRG_REQ_DT is a Hijri date (CGSO$HDATE_ARB_DO); SPSS4120 passes it as FORMS_APX.HIJRI_TEXT (the Forms
--               caller passed TO_CHAR(STRG_REQ_DT, 'mi-mm-yyyy')). The activity key keeps the Forms text of the date
--               (NLS_DATE_FORMAT 'YYYY/MM/DD HH24:MI:SS' of PRE-FORM).
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no qualified expressions (18c); no BOOLEAN in SQL;
--               no COMMIT / ROLLBACK (the page commits).
-- Owner       : LIB_APX_USR; public synonym SPSS4130 + EXECUTE grants at the end of this file.
-- Status      : NOT COMPILED. Needs SELECT on BA_STRG_REQS, SD_PORTS, CNTNR_TYPES, SEA_GOODS_TYPES, PKG_TYPES;
--               SELECT / INSERT / DELETE on BA_STRG_CNTNRS; SELECT / INSERT / UPDATE / DELETE on BA_STRG_REQ_ITEMS;
--               EXECUTE on ACTIVITY_DB, STR_DB (FORMS_APX.ARABIC_MESSAGE).
-- History     : 2026-12-02 Claude Code 001 Initial migration (steps 02 - 04)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS4130 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';

   FUNCTION PKG_VERSION
      RETURN VARCHAR2;

   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS4130';
   V_LAST_MODIFY_DT    VARCHAR2 (10) := '02-12-2026';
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
    -- Source: FORM.WHEN-NEW-FORM-INSTANCE (EXECUTE_QUERY) with BA_STRG_REQS.PRE-QUERY: PORT_CD / STRG_REQ_NBR /
    --         STRG_REQ_DT := :PARAMETER.P_PORT_CD / P_REQ_NBR / P_REQ_DT (else the :GLOBAL of the LOV form, NULL at
    --         start - INIT_FORM). Returns the ROWID of the request (the new P0_PAGE_PK); NULL without parameters or
    --         without the request (Forms: the query finds no row) - a P0_PAGE_PK left by another page is never used.
    -- APEX  : Process "PARAMETERS ENTRY" (Before Header, page 4130).
    FUNCTION PARAMETERS_ENTRY (P_PORT_CD IN NUMBER,
                               P_REQ_NBR IN NUMBER,
                               P_REQ_DT  IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- BLOCK BA_STRG_REQS  (header, query only)
    -- =========================================================================
    -- Source: BA_STRG_REQS.POST-QUERY (CGFK$QRY_BA_STRG_REQS_BASR_SDP: port name; NO_DATA_FOUND -> 'رمز الجمرك غير صحيح'
    --         pushed without failure: the name stays empty).
    -- APEX  : Process "POST-QUERY" (Before Header, page 4130, request open).
    PROCEDURE POST_QUERY (P_PORT_CD         IN     NUMBER,
                          P_L_SDP_PORT_NAME    OUT VARCHAR2);

    -- Source: BA_STRG_REQS - every item Insert Allowed = false / WHEN-CREATE-RECORD (a new request cannot be saved here;
    --         the requests are entered in SPSS4120).
    -- APEX  : Process "PRE-INSERT" (After Submit, request CREATE): page 0 CREATE is refused.
    PROCEDURE PRE_INSERT;

    -- Source: BA_STRG_REQS Delete Allowed = false (FORM.KEY-DELREC NIB.KEY_DELREC on the header).
    -- APEX  : Process "PRE-DELETE" (After Submit, request DELETE): page 0 DELETE is refused (rows of the grids are
    --         deleted with the grid row action and SAVE).
    PROCEDURE PRE_DELETE;

    -- Source: BA_STRG_CNTNRS / BA_STRG_REQ_ITEMS.WHEN-NEW-RECORD-INSTANCE: REQ_STA_CD 4 (accepted) or 6 (bound to a
    --         delivery permit) -> INTRFACE.Make_Block_Query_Only, else Make_Block_Full_Operation.
    -- APEX  : read-only condition of the grid columns (PL/SQL expression, one test for the grid); the row saves
    --         refuse the change as well.
    FUNCTION BA_STRG_CNTNRS_IS_READ_ONLY (P_REQ_STA_CD IN NUMBER)
       RETURN BOOLEAN;

    FUNCTION BA_STRG_REQ_ITEMS_IS_READ_ONLY (P_REQ_STA_CD IN NUMBER)
       RETURN BOOLEAN;

    -- =========================================================================
    -- BLOCK BA_STRG_CNTNRS  (tab page 1, insert / delete)
    -- =========================================================================
    -- Source: BA_STRG_CNTNRS.STRD_CNTNR_MRK.WHEN-VALIDATE-ITEM: 4 letters A-Z, a space, then at least 4 digits ->
    --         else STR.DISPALERT('رقم الحاوية غير صحيح', 'CFG_ERROR').
    -- APEX  : Validation "BA_STRG_CNTNRS STRD_CNTNR_MRK VALIDATION" (grid row).
    FUNCTION STRD_CNTNR_MRK_VALIDATION (STRD_CNTNR_MRK IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD.WHEN-VALIDATE-ITEM (CNTNR_TYPES: TYPE_STATUS 1 else STR.DISPARBMSG(18, 64);
    --         CGFK$CHK_BA_STRG_CNTNRS_BSC_CT: 'رمز غير صحيح') + range -99 .. 99.
    -- APEX  : Validation "BA_STRG_CNTNRS STRD_CNTNR_TYPE_CD VALIDATION" (grid row).
    FUNCTION STRD_CNTNR_TYPE_CD_VALIDATION (STRD_CNTNR_TYPE_CD IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD.WHEN-VALIDATE-ITEM side effects: STRD_CNTNR_TARE_WGT := MIN_TARE_WGT,
    --         :GLOBAL.MIN_TARE_WGT := MIN_TARE_WGT; STRD_CNTNR_TYPE := CNTNR_TYPE (CGFK$CHK_BA_STRG_CNTNRS_BSC_CT).
    --         Full name STRD_CNTNR_TYPE_CD_WHEN_VALIDATE_ITEM (> 30 bytes: WHEN_ and STRD_ dropped).
    -- APEX  : DA "BA_STRG_CNTNRS STRD_CNTNR_TYPE_CD WHEN-VALIDATE-ITEM" (grid column, native server code).
    PROCEDURE CNTNR_TYPE_CD_VALIDATE_ITEM (STRD_CNTNR_TYPE_CD  IN     NUMBER,
                                           STRD_CNTNR_TYPE        OUT VARCHAR2,
                                           STRD_CNTNR_TARE_WGT IN OUT NUMBER);

    -- Source: BA_STRG_CNTNRS.STRD_CNTNR_TARE_WGT.WHEN-VALIDATE-ITEM (< :GLOBAL.MIN_TARE_WGT = MIN_TARE_WGT of the type ->
    --         'يجب ان تكون القيمة أكبر من أو يساوى ' || MIN_TARE_WGT) + range +/-999999999999.9999.
    -- APEX  : Validation "BA_STRG_CNTNRS STRD_CNTNR_TARE_WGT VALIDATION" (grid row).
    FUNCTION STRD_CNTNR_TARE_WGT_VALIDATION (STRD_CNTNR_TYPE_CD  IN NUMBER,
                                             STRD_CNTNR_TARE_WGT IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: BA_STRG_CNTNRS.STRD_CNTNR_GDS_WGT.WHEN-VALIDATE-ITEM (<= 0 -> STR.DISPARBMSG(18, 62); < SUM(ACTL_WGT) of the
    --         items of the container -> STR.DISPARBMSG(18, 63)) + range +/-999999999999.9999.
    -- APEX  : Validation "BA_STRG_CNTNRS STRD_CNTNR_GDS_WGT VALIDATION" (grid row).
    FUNCTION STRD_CNTNR_GDS_WGT_VALIDATION (P_PAGE_PK          IN VARCHAR2,
                                            STRD_CNTNR_SEQ     IN NUMBER,
                                            STRD_CNTNR_GDS_WGT IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: block BA_STRG_CNTNRS DML (Update Allowed = false on every item; Delete with TMPLT.KEY_DELETE_RECORD),
    --         BA_STRG_CNTNRS.PRE-INSERT (STRD_CNTNR_SEQ := NVL(MAX + 1, 1) of the request; the key columns are copied from
    --         BA_STRG_REQS), WHEN-NEW-RECORD-INSTANCE (query only for REQ_STA_CD 4 / 6).
    -- APEX  : Process "BA_STRG_CNTNRS - Save Interactive Grid Data" (PL/SQL Code, row by row).
    PROCEDURE BA_STRG_CNTNRS_SAVE_ROW (APEX$ROW_STATUS     IN VARCHAR2,
                                       ROW_ID              IN VARCHAR2,
                                       P_PAGE_PK           IN VARCHAR2,
                                       STRD_CNTNR_MRK      IN VARCHAR2,
                                       STRD_CNTNR_TYPE_CD  IN NUMBER,
                                       STRD_CNTNR_TARE_WGT IN NUMBER,
                                       STRD_CNTNR_GDS_WGT  IN NUMBER,
                                       STRD_SEAL_NBR       IN VARCHAR2,
                                       STRD_CNTNR_RMRKS    IN VARCHAR2);

    -- =========================================================================
    -- BLOCK BA_STRG_REQ_ITEMS  (tab page 2, insert / update / delete)
    -- =========================================================================
    -- Source: BA_STRG_REQ_ITEMS.GDS_TYPE_CD.WHEN-VALIDATE-ITEM (SEA_GOODS_TYPES: GDS_TYPE_STAT <> 1 -> STR.DISPARBMSG(18, 202);
    --         CGFK$CHK_BA_STRG_REQ_ITEMS_SRI: MSGGETTEXT(13) 'هذا نوع البضاعة غير موجود') + range -99 .. 99.
    -- APEX  : Validation "BA_STRG_REQ_ITEMS GDS_TYPE_CD VALIDATION" (grid row).
    FUNCTION GDS_TYPE_CD_VALIDATION (GDS_TYPE_CD IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: BA_STRG_REQ_ITEMS.GDS_TYPE_CD.WHEN-VALIDATE-ITEM side effects: STRG_GDS_TYPE_DESC, L_SGT_MARK_REQ; MARK_REQ = 1
    --         -> PKG_TYPE_CD := 2, STRG_PKG_TYPE_DESC := 'وحدة', ACTL_QTY := 1 (both then not entrable, STRD_ITEM_MARK
    --         required); MARK_REQ = 0 -> PKG_TYPE_CD / ACTL_QTY entrable, STRD_ITEM_MARK optional.
    -- APEX  : DA "BA_STRG_REQ_ITEMS GDS_TYPE_CD WHEN-VALIDATE-ITEM" (grid column, native server code); the lock is
    --         enforced by BA_STRG_REQ_ITEMS_SAVE_ROW (MARK_REQ = 1 keeps 2 / 1) and the mark by STRD_ITEM_MARK_VALIDATION.
    PROCEDURE GDS_TYPE_CD_WHEN_VALIDATE_ITEM (GDS_TYPE_CD        IN     NUMBER,
                                              STRG_GDS_TYPE_DESC    OUT VARCHAR2,
                                              L_SGT_MARK_REQ        OUT NUMBER,
                                              PKG_TYPE_CD        IN OUT NUMBER,
                                              STRG_PKG_TYPE_DESC IN OUT VARCHAR2,
                                              ACTL_QTY           IN OUT NUMBER);

    -- Source: BA_STRG_REQ_ITEMS.GDS_TYPE_CD.WHEN-VALIDATE-ITEM SET_ITEM_PROPERTY(STRD_ITEM_MARK, REQUIRED, MARK_REQ = 1).
    -- APEX  : Validation "BA_STRG_REQ_ITEMS STRD_ITEM_MARK REQUIRED" (grid row).
    FUNCTION STRD_ITEM_MARK_VALIDATION (GDS_TYPE_CD    IN NUMBER,
                                        STRD_ITEM_MARK IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: BA_STRG_REQ_ITEMS.PKG_TYPE_CD.WHEN-VALIDATE-ITEM (PKG_TYPES: PKG_TYPE_STATUS <> 1 -> STR.DISPARBMSG(18, 201);
    --         CGFK$CHK_BA_STRG_REQ_ITEMS_3: MSGGETTEXT(13) 'هذا نـــــــوع الطـــرد غير موجود') + range -999 .. 999.
    -- APEX  : Validation "BA_STRG_REQ_ITEMS PKG_TYPE_CD VALIDATION" (grid row).
    FUNCTION PKG_TYPE_CD_VALIDATION (PKG_TYPE_CD IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: BA_STRG_REQ_ITEMS.PKG_TYPE_CD.WHEN-VALIDATE-ITEM side effect (CGFK$CHK_BA_STRG_REQ_ITEMS_3: STRG_PKG_TYPE_DESC).
    -- APEX  : DA "BA_STRG_REQ_ITEMS PKG_TYPE_CD WHEN-VALIDATE-ITEM" (grid column, native server code).
    PROCEDURE PKG_TYPE_CD_WHEN_VALIDATE_ITEM (PKG_TYPE_CD        IN     NUMBER,
                                              STRG_PKG_TYPE_DESC    OUT VARCHAR2);

    -- Source: BA_STRG_REQ_ITEMS.STRD_CNTNR_SEQ.WHEN-VALIDATE-ITEM (CGFK$CHK_BA_STRG_REQ_ITEMS_4: L_BSC_CNTNR_MRK; not found ->
    --         'مسلسل حاوية غير موجود' as a warning, no failure). Full name STRD_CNTNR_SEQ_WHEN_VALIDATE_ITEM (> 30 bytes).
    -- APEX  : DA "BA_STRG_REQ_ITEMS STRD_CNTNR_SEQ WHEN-VALIDATE-ITEM" (grid column, native server code); the FK
    --         SRI_BSC_FK refuses an unknown container at SAVE (Text Message SRI_BSC_FK_02291).
    PROCEDURE STRD_CNTNR_SEQ_VALIDATE_ITEM (P_PAGE_PK       IN     VARCHAR2,
                                            STRD_CNTNR_SEQ  IN     NUMBER,
                                            L_BSC_CNTNR_MRK    OUT VARCHAR2);

    -- Source: ACTL_QTY / ACTL_WGT (CGSO$NUMBER_MD: LowestAllowedValue -999999999999.9999, HighestAllowedValue
    --         999999999999.9999).
    -- APEX  : Validations "BA_STRG_REQ_ITEMS ACTL_QTY VALIDATION" / "... ACTL_WGT VALIDATION" (grid row).
    FUNCTION ACTL_QTY_VALIDATION (ACTL_QTY IN VARCHAR2)
       RETURN VARCHAR2;

    FUNCTION ACTL_WGT_VALIDATION (ACTL_WGT IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: block BA_STRG_REQ_ITEMS DML: PRE-INSERT (GOODS_ORIGIN_CD 2 / 3: PKGS_QTY_BALC := ACTL_QTY, PKGS_WGT_BALC :=
    --         ACTL_WGT, STRD_ITEM_SEQ := NVL(MAX + 1, 1); activity.ADD_ACTIVITY(18, 9, 1)), PRE-UPDATE (activity 2),
    --         PRE-DELETE (activity 3), WHEN-NEW-RECORD-INSTANCE (query only for REQ_STA_CD 4 / 6), GDS_TYPE_CD
    --         MARK_REQ = 1 (PKG_TYPE_CD 2 / ACTL_QTY 1 not entrable).
    -- APEX  : Process "BA_STRG_REQ_ITEMS - Save Interactive Grid Data" (PL/SQL Code, row by row).
    PROCEDURE BA_STRG_REQ_ITEMS_SAVE_ROW (APEX$ROW_STATUS  IN VARCHAR2,
                                          ROW_ID           IN VARCHAR2,
                                          P_PAGE_PK        IN VARCHAR2,
                                          GDS_TYPE_CD      IN NUMBER,
                                          GDS_DESC         IN VARCHAR2,
                                          STRD_ITEM_MARK   IN VARCHAR2,
                                          PKG_TYPE_CD      IN NUMBER,
                                          ACTL_QTY         IN NUMBER,
                                          ACTL_WGT         IN NUMBER,
                                          STRD_CNTNR_SEQ   IN NUMBER,
                                          STRD_ITEM_RMRKS  IN VARCHAR2,
                                          P_CURR_PORT_CD   IN NUMBER,
                                          SSO_APP_USER     IN VARCHAR2,
                                          P_GLOBAL_V_WS_ID IN VARCHAR2);

    -- =========================================================================
    -- UI LOGIC (comments only, see the body)
    -- =========================================================================
END SPSS4130;
/
SHOW ERRORS

CREATE OR REPLACE PUBLIC SYNONYM SPSS4130 FOR LIB_APX_USR.SPSS4130;
GRANT EXECUTE ON LIB_APX_USR.SPSS4130 TO LIB_USR;
GRANT EXECUTE ON LIB_APX_USR.SPSS4130 TO SECURITY_DEFAULT;
GRANT EXECUTE ON LIB_APX_USR.SPSS4130 TO SECURITY_PROD;
GRANT EXECUTE ON LIB_APX_USR.SPSS4130 TO CUSTOMS;
