-- =============================================================================
-- Package     : SPSS4120             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS4120.fmb (Oracle Forms 12c, Designer module SPSS4120) - storage requests of the bonded (deposit)
--               area: the request BA_STRG_REQS (base table BA_STRG_REQS, single record, insert / update / delete), its
--               ownership BA_OWNERSHIPS (tab page «ملكية الطلب», single record, newest OWN_SEQ first; a new ownership is
--               added by the function CHANGE_OWNER) and the transfer from another customs EXT_TRNFR_SHPMTS (tab page
--               «احالة من جمرك آخر», shown for GOODS_ORIGIN_CD 3). The side menu (PU EXEC_FUNS) moves the request through
--               its states (TRNFR2REVIEW, REJECT_REQ, ACCEPT_REQ, CRRCT_REQ) and opens the item modules / the print.
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS, built from f345)
--               page 4120 (SPSS4120: Form region BA_STRG_REQS i/u/d + Tabs Container with the fetch-only Form regions
--               BA_OWNERSHIPS and EXT_TRNFR_SHPMTS, saved by BA_OWNERSHIPS_SAVE_ROW / EXT_TRNFR_SHPMTS_SAVE_ROW),
--               search page 412001 (LOV form LOV_BA_STRG_REQS)
-- Author      : Claude Code
-- Created     : 2026-12-02
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> f345 HELPERS -> BLOCK BA_STRG_REQS -> BLOCK BA_OWNERSHIPS -> BLOCK EXT_TRNFR_SHPMTS ->
--               FUNCTIONS (docs/f345_reference_standard.md §10). No UI state, no session-state reads: every value comes
--               in as a parameter. The open request is P0_PAGE_PK (ROWID of BA_STRG_REQS), its ownership
--               P4120_OWN_ROW_ID, its transfer P4120_SHPMT_ROW_ID (ROWIDs); the Forms :GLOBAL.OWNERSHIP (change of owner
--               in progress) is the page item P4120_OWNERSHIP (Y / N).
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P4120_<ITEM> -> P_<ITEM>; the items of a name used by two blocks
--               carry the block (P4120_OWNERSHIPS_OWNER_NAME -> P_OWNERSHIPS_OWNER_NAME, P4120_TRNFR_SHPMTS_OWNER_NAME ->
--               P_TRNFR_SHPMTS_OWNER_NAME); application items keep their names. Inside SQL a parameter is qualified
--               with its member name.
-- Dates       : STRG_REQ_DT, OWN_DT, OWN_TRNFR_REF_DT, ORIGINAL_MFST_DT are Hijri dates shown as text in
--               FORMS_APX.HIJRI_DATE_FORMAT.
-- Messages    : STR.DISPARBMSG(18, n) = FORMS_APX.DISPLAY_ARABIC_ERROR / ARABIC_MESSAGE (CIC_AMSG table); Forms
--               literals verbatim.
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no qualified expressions (18c); no BOOLEAN in SQL;
--               no COMMIT / ROLLBACK (the page commits).
-- Owner       : LIB_APX_USR; public synonym SPSS4120 + EXECUTE grants at the end of this file.
-- Status      : NOT COMPILED. Needs SELECT on SD_PORTS, COUNTRIES, IMPORTERS, BUS_ID_TYPES, BA_BUILDINGS,
--               BA_WAREHOUSES, BA_STRG_REQ_ITEMS, VSSL_BLS, BA_REPKG_REQS, BA_OUT_REQS, BA_STRG_CNTNRS,
--               SC_SYSTEM_OBJECTS, SC_PORT_SETTING; SELECT, INSERT, UPDATE, DELETE on BA_STRG_REQS, BA_OWNERSHIPS,
--               EXT_TRNFR_SHPMTS; EXECUTE on GNRL, REVENUE, STR_DB, ACTIVITY_DB, FORMS_APX; SELECT on
--               APEX_APPLICATION_PAGE_ITEMS / APEX_APPLICATION_PAGES.
-- History     : 2026-12-02 Claude Code 001 Initial migration (steps 02 - 04)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS4120 AS
   -- 002 2026-12-15 Claude Code: links to other form pages send request CALLER_PARAMETERS (SCREEN ENTRY RESET
   --     keeps the caller parameters of the URL; scripts/screen_entry_reset.py)
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '002';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '002';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '002';

   FUNCTION PKG_VERSION
      RETURN VARCHAR2;

   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS4120';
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
    -- Source: f345 P0_PAGE_PK (key = ROWID of BA_STRG_REQS; URL-safe ROWID of the search page 412001)
    -- APEX  : Process "P0_PAGE_PK CHECK" (Before Header)
    PROCEDURE P0_PAGE_PK_CHECK (P_PAGE_PK IN OUT VARCHAR2);

    -- =========================================================================
    -- BLOCK BA_STRG_REQS  (storage request, single record)
    -- =========================================================================
    -- Source: BA_STRG_REQS.WHEN-NEW-RECORD-INSTANCE -> PU INIT_REQ_REC (new request: PORT_CD = P_CURR_PORT_CD,
    --         STRG_REQ_DT = HIJDATE.CUR_HIJ_DATE, L_SDP_PORT_NAME from SD_PORTS)
    -- APEX  : Process "WHEN-CREATE-RECORD" (Before Header, no request open)
    PROCEDURE WHEN_CREATE_RECORD (P_CURR_PORT_CD    IN     NUMBER,
                                  P_PORT_CD            OUT NUMBER,
                                  P_STRG_REQ_DT        OUT VARCHAR2,
                                  P_L_SDP_PORT_NAME    OUT VARCHAR2);

    -- Source: BA_STRG_REQS.POST-QUERY (CGFK$QRY_BA_STRG_REQS_BASR_SDP: port name)
    -- APEX  : Process "POST-QUERY" (Before Header, a request open)
    PROCEDURE POST_QUERY (P_PORT_CD         IN     NUMBER,
                          P_L_SDP_PORT_NAME    OUT VARCHAR2);

    -- Source: BA_STRG_REQS.WHEN-NEW-RECORD-INSTANCE (REQ_STA_CD 4 / 6: Make_Block_Full_Operation('BA_STRG_REQS',
    --         TRUE, FALSE, FALSE) - no update; EXEC_FUNS CHANGE_OWNER: update allowed while :GLOBAL.OWNERSHIP = 1)
    -- APEX  : Read Only condition of the request items + condition of "BA_STRG_REQS PRE-UPDATE" / "Process form"
    FUNCTION BA_STRG_REQS_IS_READ_ONLY (P_PAGE_PK   IN VARCHAR2,
                                        P_OWNERSHIP IN VARCHAR2)
       RETURN BOOLEAN;

    -- Source: BA_STRG_REQS.STRG_REQ_NBR.KEY-NEXT-ITEM (requests of the port with that number: 0 -> 18-225; 1 ->
    --         :GLOBAL key + EXECUTE_QUERY; > 1 -> LIST_VALUES = LOV form LOV_BA_STRG_REQS = search page 412001)
    --         (STRG_REQ_NBR_WHEN_VALIDATE_ITEM > 30 bytes)
    -- APEX  : Validation "STRG_REQ_NBR VALIDATION" + DA "STRG_REQ_NBR WHEN-VALIDATE-ITEM" (P_STRG_REQ_EXISTS Y / M / N)
    FUNCTION STRG_REQ_NBR_VALIDATION (P_PORT_CD      IN NUMBER,
                                      P_STRG_REQ_NBR IN NUMBER)
       RETURN VARCHAR2;

    PROCEDURE STRG_REQ_NBR_VALIDATE_ITEM (P_PORT_CD          IN     NUMBER,
                                          P_STRG_REQ_NBR     IN     NUMBER,
                                          P_STRG_REQ_EXISTS     OUT VARCHAR2);

    -- Source: BA_STRG_REQS.PRE-QUERY (the :GLOBAL key of STRG_REQ_NBR.KEY-NEXT-ITEM -> query criteria; ORDER BY
    --         STRG_REQ_DT DESC, STRG_REQ_NBR DESC: the newest request of that number)
    -- APEX  : Process "EXECUTE-QUERY" (After Submit, request EXECUTE_QUERY) -> P0_PAGE_PK
    FUNCTION PRE_QUERY (P_PORT_CD      IN NUMBER,
                        P_STRG_REQ_NBR IN NUMBER)
       RETURN VARCHAR2;

    -- Source: BA_STRG_REQS.PRE-INSERT (the ownership owner name and purpose are required and copied into OWNER_NAME /
    --         STRG_DIRECTION_CD; STRG_REQ_NBR = MAX + 1 of the port in the fiscal year (REVENUE.GET_FISCAL_YEAR_START);
    --         ACTIVITY 18-8-1)
    -- APEX  : Process "BA_STRG_REQS PRE-INSERT" (After Submit, request CREATE)
    PROCEDURE PRE_INSERT (P_PAGE_PK                IN     VARCHAR2,
                          P_PORT_CD                IN     NUMBER,
                          P_STRG_REQ_DT            IN     VARCHAR2,
                          P_OWNERSHIPS_OWNER_NAME  IN     VARCHAR2,
                          P_DIRECTION_CD           IN     NUMBER,
                          P_CURR_PORT_CD           IN     NUMBER,
                          SSO_APP_USER             IN     VARCHAR2,
                          P_GLOBAL_V_WS_ID         IN     VARCHAR2,
                          P_STRG_REQ_NBR              OUT NUMBER,
                          P_OWNER_NAME                OUT VARCHAR2,
                          P_STRG_DIRECTION_CD         OUT NUMBER);

    -- Source: BA_STRG_REQS.PRE-UPDATE (ACTIVITY 18-8-2) + BA_OWNERSHIPS.PRE-UPDATE / IMPR_NBR.WHEN-VALIDATE-ITEM /
    --         DIRECTION_CD.WHEN-VALIDATE-ITEM (OWNER_NAME / STRG_DIRECTION_CD of the request = those of the ownership)
    -- APEX  : Process "BA_STRG_REQS PRE-UPDATE" (After Submit, request SAVE, request updatable)
    PROCEDURE PRE_UPDATE (P_PAGE_PK                IN     VARCHAR2,
                          P_OWNERSHIPS_OWNER_NAME  IN     VARCHAR2,
                          P_DIRECTION_CD           IN     NUMBER,
                          P_CURR_PORT_CD           IN     NUMBER,
                          SSO_APP_USER             IN     VARCHAR2,
                          P_GLOBAL_V_WS_ID         IN     VARCHAR2,
                          P_OWNER_NAME             IN OUT VARCHAR2,
                          P_STRG_DIRECTION_CD      IN OUT NUMBER);

    -- Source: BA_STRG_REQS.KEY-DELREC (TMPLT.KEY_DELETE_RECORD; Delete Allowed false for REQ_STA_CD 4 / 6) +
    --         CGRI$CHK_BA_STRG_REQS (dependent BA_REPKG_REQS, BA_OUT_REQS, BA_STRG_REQ_ITEMS, BA_STRG_CNTNRS) + the
    --         ownership / transfer of the request (KEY-DELREC of BA_OWNERSHIPS / EXT_TRNFR_SHPMTS, CGRI$CHK_EXT_TRNFR_SHPMTS,
    --         D3) + BA_STRG_REQS.PRE-DELETE (ACTIVITY 18-8-3)
    -- APEX  : Process "BA_STRG_REQS PRE-DELETE" (After Submit, request DELETE, before Process form)
    PROCEDURE PRE_DELETE (P_PAGE_PK          IN VARCHAR2,
                          P_CURR_PORT_CD     IN NUMBER,
                          SSO_APP_USER       IN VARCHAR2,
                          P_GLOBAL_V_WS_ID   IN VARCHAR2);

    -- Source: f345 P0_PAGE_PK after COMMIT_FORM of a new request (the inserted row stays the current record)
    -- APEX  : Process "P0_PAGE_PK" (After Submit, request CREATE, after Process form) -> P0_PAGE_PK
    FUNCTION REQUEST_PAGE_PK (P_PORT_CD      IN NUMBER,
                              P_STRG_REQ_NBR IN NUMBER,
                              P_STRG_REQ_DT  IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- BLOCK BA_OWNERSHIPS  (ownership of the request, tab page 1, single record)
    -- =========================================================================
    -- Source: relation CGFK$BOW_BASR_FK + BA_OWNERSHIPS ORDER BY OWN_SEQ DESC, OWN_DT DESC (the first record shown =
    --         the newest ownership); EXEC_FUNS CHANGE_OWNER (CREATE_RECORD: a new ownership while P_OWNERSHIP = Y)
    -- APEX  : Process "BA_OWNERSHIPS PRE-QUERY" (Before Header) -> P4120_OWN_ROW_ID (NULL = new ownership)
    FUNCTION BA_OWNERSHIPS_PRE_QUERY (P_PAGE_PK   IN VARCHAR2,
                                      P_OWNERSHIP IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: BA_OWNERSHIPS.POST-QUERY (CGFK$QRY_BA_OWNERSHIPS_BOW_CTR / _BOW_BIT / _BOW_BW_: country, business id type,
    --         warehouse and building names; the importer look-up only fills hidden items)
    -- APEX  : Process "BA_OWNERSHIPS POST-QUERY" (Before Header, an ownership open)
    PROCEDURE BA_OWNERSHIPS_POST_QUERY (P_PORT_CD                IN     NUMBER,
                                        P_NTLY_CTRY_CD           IN     NUMBER,
                                        P_BUS_ID_TYPE_CD         IN     NUMBER,
                                        P_WHSE_CD2               IN     VARCHAR2,
                                        P_L_CTRY_CRTY_ARBC_NAME     OUT VARCHAR2,
                                        P_L_BIT_BUS_ID_TYPE_NAME    OUT VARCHAR2,
                                        P_BLDG_NAME                 OUT VARCHAR2,
                                        P_WHSE_NAME                 OUT VARCHAR2);

    -- Source: BA_OWNERSHIPS.WHEN-CREATE-RECORD -> PU INIT_OWNER_REC (OWN_DT = HIJDATE.CUR_HIJ_DATE, NTLY_CTRY_CD = 100)
    --         (BA_OWNERSHIPS_WHEN_CREATE_RECORD > 30 bytes)
    -- APEX  : Process "BA_OWNERSHIPS WHEN-CREATE-RECORD" (Before Header, no ownership open)
    PROCEDURE BA_OWNERSHIPS_CREATE_RECORD (P_OWN_DT                  OUT VARCHAR2,
                                           P_NTLY_CTRY_CD            OUT NUMBER,
                                           P_L_CTRY_CRTY_ARBC_NAME   OUT VARCHAR2);

    -- Source: PU INIT_OWNER_REC (items of the request in BA_STRG_REQ_ITEMS -> query only, or insert only while
    --         :GLOBAL.OWNERSHIP = 1) and BA_STRG_REQS.WHEN-NEW-RECORD-INSTANCE (REQ_STA_CD 4 / 6 -> no insert / update /
    --         delete of BA_OWNERSHIPS)
    -- APEX  : Read Only condition of the ownership items + condition of the ownership validations
    FUNCTION BA_OWNERSHIPS_IS_READ_ONLY (P_PAGE_PK    IN VARCHAR2,
                                         P_OWN_ROW_ID IN VARCHAR2,
                                         P_OWNERSHIP  IN VARCHAR2)
       RETURN BOOLEAN;

    -- Source: BA_OWNERSHIPS.DIRECTION_CD.WHEN-VALIDATE-ITEM (purpose against GOODS_ORIGIN_CD; transhipment (4) when the
    --         request holds transhipment BLs - VSSL_BLS.STRG_LOC_CD 3 / 5)
    -- APEX  : Validation "DIRECTION_CD VALIDATION" + DA "DIRECTION_CD WHEN-VALIDATE-ITEM"
    FUNCTION DIRECTION_CD_VALIDATION (P_PAGE_PK         IN VARCHAR2,
                                      P_GOODS_ORIGIN_CD IN NUMBER,
                                      P_DIRECTION_CD    IN NUMBER)
       RETURN VARCHAR2;

    -- Source: BA_OWNERSHIPS.NTLY_CTRY_CD.WHEN-VALIDATE-ITEM (COUNTRIES CTRY_STATUS 1 -> 18-204; L_CTRY_CRTY_ARBC_NAME;
    --         100 -> IMPR_NBR entrable = DA lock) (NTLY_CTRY_CD_WHEN_VALIDATE_ITEM > 30 bytes)
    -- APEX  : Validation "NTLY_CTRY_CD VALIDATION" + DA "NTLY_CTRY_CD WHEN-VALIDATE-ITEM"
    FUNCTION NTLY_CTRY_CD_VALIDATION (P_NTLY_CTRY_CD IN NUMBER)
       RETURN VARCHAR2;

    PROCEDURE NTLY_CTRY_CD_VALIDATE_ITEM (P_NTLY_CTRY_CD          IN     NUMBER,
                                          P_L_CTRY_CRTY_ARBC_NAME    OUT VARCHAR2);

    -- Source: BA_OWNERSHIPS.IMPR_NBR.WHEN-VALIDATE-ITEM (importer of the request port -> 18-220; OWNER_NAME, BUS_ID_TYPE_CD,
    --         ID_NBR, ID_SUB, OWNER_TEL from IMPORTERS; OWNER_NAME entrable only without importer = DA lock)
    -- APEX  : Validation "IMPR_NBR VALIDATION" + DA "IMPR_NBR WHEN-VALIDATE-ITEM"
    FUNCTION IMPR_NBR_VALIDATION (P_PORT_CD  IN NUMBER,
                                  P_IMPR_NBR IN NUMBER)
       RETURN VARCHAR2;

    PROCEDURE IMPR_NBR_WHEN_VALIDATE_ITEM (P_PORT_CD                IN     NUMBER,
                                           P_IMPR_NBR               IN     NUMBER,
                                           P_OWNERSHIPS_OWNER_NAME     OUT VARCHAR2,
                                           P_BUS_ID_TYPE_CD            OUT NUMBER,
                                           P_ID_NBR                    OUT VARCHAR2,
                                           P_ID_SUB                    OUT VARCHAR2,
                                           P_OWNER_TEL                 OUT VARCHAR2,
                                           P_L_BIT_BUS_ID_TYPE_NAME    OUT VARCHAR2);

    -- Source: BA_OWNERSHIPS.BUS_ID_TYPE_CD.WHEN-VALIDATE-ITEM (BUS_ID_TYPES BUS_ID_TYPE_STATUS 1; CGFK 'رمز غير صحيح')
    --         (BUS_ID_TYPE_CD_WHEN_VALIDATE_ITEM > 30 bytes)
    -- APEX  : Validation "BUS_ID_TYPE_CD VALIDATION" + DA "BUS_ID_TYPE_CD WHEN-VALIDATE-ITEM"
    FUNCTION BUS_ID_TYPE_CD_VALIDATION (P_BUS_ID_TYPE_CD IN NUMBER)
       RETURN VARCHAR2;

    PROCEDURE BUS_ID_TYPE_CD_VALIDATE_ITEM (P_BUS_ID_TYPE_CD          IN     NUMBER,
                                            P_L_BIT_BUS_ID_TYPE_NAME     OUT VARCHAR2);

    -- Source: BA_OWNERSHIPS.BLUID_CD.WHEN-VALIDATE-ITEM (BA_BUILDINGS of the port -> BLDG_NAME; ORA-01403 unhandled, D7)
    -- APEX  : Validation "BLUID_CD VALIDATION" + DA "BLUID_CD WHEN-VALIDATE-ITEM"
    FUNCTION BLUID_CD_VALIDATION (P_PORT_CD  IN NUMBER,
                                  P_BLUID_CD IN VARCHAR2)
       RETURN VARCHAR2;

    PROCEDURE BLUID_CD_WHEN_VALIDATE_ITEM (P_PORT_CD   IN     NUMBER,
                                           P_BLUID_CD  IN     VARCHAR2,
                                           P_BLDG_NAME    OUT VARCHAR2);

    -- Source: BA_OWNERSHIPS.WHSE_CD2.WHEN-VALIDATE-ITEM (BA_WAREHOUSES of the request port -> WHSE_NAME; CGFK
    --         'رمز مستودع غير صحيح')
    -- APEX  : Validation "WHSE_CD2 VALIDATION" + DA "WHSE_CD2 WHEN-VALIDATE-ITEM"
    FUNCTION WHSE_CD2_VALIDATION (P_PORT_CD  IN NUMBER,
                                  P_WHSE_CD2 IN VARCHAR2)
       RETURN VARCHAR2;

    PROCEDURE WHSE_CD2_WHEN_VALIDATE_ITEM (P_PORT_CD   IN     NUMBER,
                                           P_WHSE_CD2  IN     VARCHAR2,
                                           P_WHSE_NAME    OUT VARCHAR2);

    -- Source: BA_OWNERSHIPS.PRE-INSERT (OWN_SEQ = MAX + 1 of the request, OWNER_STD_NAME = STR.StrFormat(OWNER_NAME),
    --         ACTIVITY 18-8-4 of a change of owner, :GLOBAL.OWNERSHIP := 0), PRE-UPDATE, and the default INSERT / UPDATE
    --         of the Designer table usage (OWNER_NAME insert only)
    -- APEX  : Process "BA_OWNERSHIPS SAVE_ROW" (After Submit, requests CREATE / SAVE, after the request is saved)
    PROCEDURE BA_OWNERSHIPS_SAVE_ROW (P_PAGE_PK               IN     VARCHAR2,
                                      P_OWN_ROW_ID            IN OUT VARCHAR2,
                                      P_OWNERSHIP             IN OUT VARCHAR2,
                                      P_DIRECTION_CD          IN     NUMBER,
                                      P_OWN_DT                IN     VARCHAR2,
                                      P_NTLY_CTRY_CD          IN     NUMBER,
                                      P_IMPR_NBR              IN     NUMBER,
                                      P_OWNERSHIPS_OWNER_NAME IN     VARCHAR2,
                                      P_BUS_ID_TYPE_CD        IN     NUMBER,
                                      P_ID_NBR                IN     VARCHAR2,
                                      P_ID_SUB                IN     VARCHAR2,
                                      P_OWNER_ADDRESS         IN     VARCHAR2,
                                      P_OWNER_TEL             IN     VARCHAR2,
                                      P_WHSE_CD2              IN     VARCHAR2,
                                      P_OWN_TRNFR_REF_NBR     IN     VARCHAR2,
                                      P_OWN_TRNFR_REF_DT      IN     VARCHAR2,
                                      P_OWN_TRNFR_RMRKS       IN     VARCHAR2,
                                      P_CURR_PORT_CD          IN     NUMBER,
                                      SSO_APP_USER            IN     VARCHAR2,
                                      P_GLOBAL_V_WS_ID        IN     VARCHAR2);

    -- =========================================================================
    -- BLOCK EXT_TRNFR_SHPMTS  (transfer from another customs, tab page 2, single record)
    -- =========================================================================
    -- Source: relation CGFK$TS_BASR_FK (EXT_TRNFR_SHPMTS.BA_PORT_CD / BA_STRG_REQ_DT / BA_STRG_REQ_NBR of the request)
    -- APEX  : Process "EXT_TRNFR_SHPMTS PRE-QUERY" (Before Header) -> P4120_SHPMT_ROW_ID (NULL = none)
    FUNCTION EXT_TRNFR_SHPMTS_PRE_QUERY (P_PAGE_PK IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: EXT_TRNFR_SHPMTS.POST-QUERY (CGFK$QRY_EXT_TRNFR_SHPMTS_TS_S: source port name)
    -- APEX  : Process "EXT_TRNFR_SHPMTS POST-QUERY" (Before Header, a transfer open)
    PROCEDURE EXT_TRNFR_SHPMTS_POST_QUERY (P_SRCE_SAUDI_PORT_CD IN     NUMBER,
                                           P_SDP_PORT_NAME2        OUT VARCHAR2);

    -- Source: EXT_TRNFR_SHPMTS.SRCE_SAUDI_PORT_CD.WHEN-VALIDATE-ITEM (SD_PORTS PORT_STATUS 1 -> SDP_PORT_NAME2; CGFK
    --         'رمز جمرك المصدر غير صحيح') (SRCE_SAUDI_PORT_CD_WHEN_VALIDATE_ITEM > 30 bytes: SRCE_SAUDI_PORT_VALIDATE_ITEM)
    -- APEX  : Validation "SRCE_SAUDI_PORT_CD VALIDATION" + DA "SRCE_SAUDI_PORT_CD WHEN-VALIDATE-ITEM"
    FUNCTION SRCE_SAUDI_PORT_CD_VALIDATION (P_SRCE_SAUDI_PORT_CD IN NUMBER)
       RETURN VARCHAR2;

    PROCEDURE SRCE_SAUDI_PORT_VALIDATE_ITEM (P_SRCE_SAUDI_PORT_CD IN     NUMBER,
                                             P_SDP_PORT_NAME2        OUT VARCHAR2);

    -- Source: EXT_TRNFR_SHPMTS.PRE-INSERT (GNRL.GET_SEQUENCE_VALUE(P_CURR_PORT_CD, 'SEA_EXTRNL_PORT_SHPMT') then
    --         CGSP$DERIVE_EXT_TRNFR_SHPMTS_S: SHPMT_SEQ = MAX + 1 of the source port; DEST_SAUDI_PORT_CD = P_CURR_PORT_CD;
    --         SHPMT_STA_CD 1) and the default INSERT / UPDATE (used only for GOODS_ORIGIN_CD 3 - tab page 2)
    -- APEX  : Process "EXT_TRNFR_SHPMTS SAVE_ROW" (After Submit, requests CREATE / SAVE, after the request is saved)
    PROCEDURE EXT_TRNFR_SHPMTS_SAVE_ROW (P_PAGE_PK                 IN     VARCHAR2,
                                         P_GOODS_ORIGIN_CD         IN     NUMBER,
                                         P_SHPMT_ROW_ID            IN OUT VARCHAR2,
                                         P_SRCE_SAUDI_PORT_CD      IN     NUMBER,
                                         P_TRNFR_REASON_CD         IN     NUMBER,
                                         P_ORGINAL_MFST_NBR        IN     NUMBER,
                                         P_ORIGINAL_MFST_DT        IN     VARCHAR2,
                                         P_ORGINAL_BL_NBR          IN     VARCHAR2,
                                         P_TRNFR_SHPMTS_OWNER_NAME IN     VARCHAR2,
                                         P_SHPMT_GNRL_DESCRPTN     IN     VARCHAR2,
                                         P_REMARKS                 IN     VARCHAR2,
                                         P_CURR_PORT_CD            IN     NUMBER);

    -- =========================================================================
    -- FUNCTIONS (side menu: PU ADJ_FUNS / EXEC_FUNS, TMPLT EXECUTE_FUNCTION)
    -- =========================================================================
    -- Source: PU ADJ_FUNS (enabled functions by REQ_STA_CD, GOODS_ORIGIN_CD, STRG_REQ_NBR and the items of the request)
    -- APEX  : Process "ADJ_FUNS" (Before Header) -> P4120_ADJ_FUNS (allow-list of the f345 Page Functions)
    FUNCTION ADJ_FUNS (P_PAGE_PK IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: TMPLT EXECUTE_FUNCTION (function enabled) + the STR.DISPARBMSG(18, n, 'CONFIRM') of PU EXEC_FUNS
    --         (CHANGE_OWNER: REQ_STA_CD <> 4 -> 18-9)
    -- APEX  : DA "<code> EXECUTE-FUNCTION" (FOS) -> P4120_CONFIRM_TEXT, then apex.message.confirm
    PROCEDURE CHECK_FUNCTION (FUNCTION_CODE  IN     VARCHAR2,
                              P_PAGE_PK      IN     VARCHAR2,
                              P_CONFIRM_TEXT    OUT VARCHAR2);

    -- Source: TMPLT EXECUTE_FUNCTION: EXEC_FUNS of a data function (page submit), CALL_FORM of a module, REP.Run_Product
    --         of a report (OPEN_IN_ITEMS / OPEN_OUT_ITEMS / PRINT_REQ: Add_Parameter P_PORT_CD, P_REQ_NBR, P_REQ_DT;
    --         UPT_ITEMS_Q_WT: P_PORT_CD, p_port_name, p_REQ_STA_CD, p_STRG_REQ_NBR, p_STRG_REQ_DT, p_GOODS_ORIGIN_CD,
    --         p_STRG_REQ_RMRKS)
    -- APEX  : DA "FUNCTION CONFIRMED" (FOS) -> P4120_CALL_URL / P4120_CALL_TARGET (SUBMIT / REDIRECT / _blank / NONE)
    PROCEDURE CALL_FUNCTION (FUNCTION_CODE  IN     VARCHAR2,
                             P_PAGE_PK      IN     VARCHAR2,
                             P_MODULE_ID    IN     NUMBER,
                             P_CURR_PORT_CD IN     NUMBER,
                             APP_ID         IN     NUMBER,
                             P_CALL_URL        OUT VARCHAR2,
                             P_CALL_TARGET     OUT VARCHAR2);

    -- Source: PU EXEC_FUNS (TRNFR2REVIEW -> REQ_STA_CD 2 / 18-8-5, REJECT_REQ -> 3 / 18-8-6, ACCEPT_REQ -> 4 / 18-8-7,
    --         CRRCT_REQ -> 5 / 18-8-8, CHANGE_OWNER -> :GLOBAL.OWNERSHIP 1 + CREATE_RECORD of BA_OWNERSHIPS;
    --         DO_KEY('COMMIT_FORM') = the page commit)
    -- APEX  : Process "EXECUTE-FUNCTION" (After Submit, request EXECUTE_FUNCTION)
    PROCEDURE EXEC_FUNS (FUNCTION_CODE    IN     VARCHAR2,
                         P_PAGE_PK        IN     VARCHAR2,
                         P_CURR_PORT_CD   IN     NUMBER,
                         SSO_APP_USER     IN     VARCHAR2,
                         P_GLOBAL_V_WS_ID IN     VARCHAR2,
                         P_OWNERSHIP         OUT VARCHAR2,
                         P_MESSAGE           OUT VARCHAR2);

    -- =========================================================================
    -- UI LOGIC (comments only, see the body)
    -- =========================================================================
END SPSS4120;
/
SHOW ERRORS

CREATE OR REPLACE PUBLIC SYNONYM SPSS4120 FOR LIB_APX_USR.SPSS4120;
GRANT EXECUTE ON LIB_APX_USR.SPSS4120 TO LIB_USR;
GRANT EXECUTE ON LIB_APX_USR.SPSS4120 TO SECURITY_DEFAULT;
GRANT EXECUTE ON LIB_APX_USR.SPSS4120 TO SECURITY_PROD;
GRANT EXECUTE ON LIB_APX_USR.SPSS4120 TO CUSTOMS;
