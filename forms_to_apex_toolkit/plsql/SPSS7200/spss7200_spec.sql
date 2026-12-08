-- =============================================================================
-- Package     : SPSS7200             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS7200.fmb (Oracle Forms 12c, Designer module) - load permits of transhipment (تصاريح تحميل
--               المسافنة): the permit LOAD_PERMITS on an export manifest (MFST_TYPE 2 / 5), the transhipped BL items
--               TRANSHP_ITEMS taken from inward manifests (MFST_TYPE 1 / 4), their storage fees BL_STRG_FEES, the
--               storage waiver TRNSHP_STRG_WVRS with the collection order / bank receipt, and the side menu (PU EXEC_FUNS:
--               approval, review, waiver, payment, container change, (dis)connect of BLs, prints).
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS, built from f345), page 7200
--               (editable Form region LOAD_PERMITS + Tabs Container CG_M_TAB_1 of the Forms tab canvas: tab 1 = add-BL
--               items + editable Interactive Grid TRANSHP_ITEMS, tab 2 = editable Interactive Grid BL_STRG_FEES, tab 3 =
--               Static region TRNSHP_STRG_WVRS), search page 720001 (LOV form LOV_SEA_LOAD_PERMITS).
-- Author      : Claude Code
-- Created     : 2026-12-08
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> f345 HELPERS -> BLOCK LOAD_PERMITS -> BLOCK TRANSHP_ITEMS -> BLOCK BL_STRG_FEES ->
--               BLOCK TRNSHP_STRG_WVRS -> FUNCTIONS. No UI state: every value comes in as a parameter.
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P7200_<ITEM> -> P_<ITEM>; grid columns and application items keep
--               their names; an application item P_X passed together with the page item P7200_X is APP_P_X.
--               Inside SQL a parameter is qualified with its member name.
-- Dates       : MFST_DT, PERMIT_DT and the other dates are Hijri dates shown as text in FORMS_APX.HIJRI_DATE_FORMAT.
-- Messages    : STR.DISPARBMSG(18, n) = FORMS_APX.ARABIC_MESSAGE / DISPLAY_ARABIC_ERROR; Forms literals verbatim.
-- Rules       : identifiers <= 30 bytes; no qualified expressions; no BOOLEAN in SQL; no COMMIT / ROLLBACK (the page
--               commits; Forms FORMS_DDL('COMMIT') / COMMIT inside a function = end of the APEX request).
-- Owner       : LIB_APX_USR; public synonym SPSS7200 + EXECUTE grants at the end of this file.
-- Status      : NOT COMPILED. Needs SELECT on VSSL_MFSTS, VSSL_BL_ITEMS, VSSL_CNTNRS, CNTNR_TYPES, SHIPS, SD_PORTS,
--               SHPG_AGNTS, COUNTRIES, FORIEGN_PORTS, BL_OWNERS, SEA_GOODS_TYPES, BA_STRG_REQ_ITEMS, COLL_ORDERS,
--               COLL_ORDER_DTLS, BANK_BRNCHS, DOC_INSES, SC_PORT_SETTING; SELECT, INSERT, UPDATE, DELETE on LOAD_PERMITS,
--               TRANSHP_ITEMS, BL_STRG_FEES, TRNSHP_STRG_WVRS; DELETE on BL_FEES_CALC; UPDATE on VSSL_BLS, VSSL_BL_ITEMS;
--               EXECUTE on ACTIVITY_DB, SEA_SHPMT, REVENUE, GNRL, HAWKMA, HIJDATE_DB, FORMS_APX.
-- History     : 2026-12-08 Claude Code 001 Initial migration (steps 02 - 04)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS7200 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';

   FUNCTION PKG_VERSION
      RETURN VARCHAR2;

   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS7200';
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
    -- APEX  : Process "P0_PAGE_PK CHECK" (Before Header): P0_PAGE_PK = ROWID of LOAD_PERMITS, else NULL
    PROCEDURE P0_PAGE_PK_CHECK (P_PAGE_PK IN OUT VARCHAR2);

    -- =========================================================================
    -- BLOCK LOAD_PERMITS
    -- =========================================================================
    -- Source: FORM.WHEN-NEW-FORM-INSTANCE (:PARAMETER.P_MFST_PORT_CD / P_MFST_TYPE / P_MFST_NBR / P_MFST_DT of the
    --         caller: the permits of that manifest are queried, the latest first - block ORDER BY PERMIT_DT DESC)
    -- APEX  : Process "WHEN-NEW-FORM-INSTANCE" (Before Header, only while P0_PAGE_PK is NULL and P_MFST_NBR is set)
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_MFST_PORT_CD IN     NUMBER,
                                      P_MFST_TYPE     IN     NUMBER,
                                      P_MFST_NBR      IN     NUMBER,
                                      P_MFST_DT       IN     VARCHAR2,
                                      P_PAGE_PK       IN OUT VARCHAR2);

    -- Source: LOAD_PERMITS.WHEN-NEW-RECORD-INSTANCE (new record: the caller's manifest, the user port, the agent of
    --         an agent user (P_USER_TYPE 3), PERMIT_DT today; MFST_TYPE initial value 5)
    -- APEX  : Process "WHEN-CREATE-RECORD" (Before Header, P0_PAGE_PK NULL)
    PROCEDURE WHEN_CREATE_RECORD (P_CURR_PORT_CD          IN     NUMBER,
                                  V_USR_TYPE              IN     NUMBER,
                                  APP_P_SHPG_AGNT_NBR     IN     NUMBER,
                                  P_MFST_PORT_CD          IN     NUMBER,
                                  APP_P_MFST_TYPE         IN     NUMBER,
                                  APP_P_MFST_NBR          IN     NUMBER,
                                  APP_P_MFST_DT           IN     VARCHAR2,
                                  P_PORT_CD               IN OUT NUMBER,
                                  P_SDP_PORT_NAME            OUT VARCHAR2,
                                  P_SHPG_AGNT_NBR         IN OUT NUMBER,
                                  P_AGNT_ARBC_NAME           OUT VARCHAR2,
                                  P_MFST_TYPE             IN OUT NUMBER,
                                  P_MFST_NBR              IN OUT NUMBER,
                                  P_MFST_DT               IN OUT VARCHAR2,
                                  P_SHIP_CD                  OUT NUMBER,
                                  P_L_SHP_VSSL_ARBC_NAME     OUT VARCHAR2,
                                  P_VM_ARRVL_DT              OUT VARCHAR2,
                                  P_VM_DPTR_DT               OUT VARCHAR2,
                                  P_PERMIT_DT             IN OUT VARCHAR2);

    -- Source: LOAD_PERMITS.POST-QUERY (CGFK names: manifest / ship, agent, port, country / foreign port) + PU
    --         DSP_TOT_CNTNRS_VHCLS (totals) + DOC_INSES (bond) + the storage fees total LP_STRG_FEES
    -- APEX  : Process "POST-QUERY" (Before Header, record open)
    PROCEDURE POST_QUERY (P_PAGE_PK              IN     VARCHAR2,
                          P_SDP_PORT_NAME           OUT VARCHAR2,
                          P_AGNT_ARBC_NAME          OUT VARCHAR2,
                          P_SHIP_CD                 OUT NUMBER,
                          P_L_SHP_VSSL_ARBC_NAME    OUT VARCHAR2,
                          P_VM_ARRVL_DT             OUT VARCHAR2,
                          P_VM_DPTR_DT              OUT VARCHAR2,
                          P_CRTY_ARBC_NAME          OUT VARCHAR2,
                          P_PORT_ENG_NAME           OUT VARCHAR2,
                          P_LP_TOT_BLS              OUT NUMBER,
                          P_LP_TOT_CNTNRS           OUT NUMBER,
                          P_LP_TOT_CARS             OUT NUMBER,
                          P_LP_STRG_FEES            OUT NUMBER,
                          P_DOC_INS_NBR             OUT VARCHAR2,
                          P_DOC_INS_DT              OUT VARCHAR2,
                          P_MANIFEST_ROW_ID         OUT VARCHAR2);

    -- Source: LOAD_PERMITS.WHEN-NEW-RECORD-INSTANCE (MAKE_BLOCK_QUERY_ONLY rules: payment status, collection order,
    --         agent user of another agent) + PU CLOSE_LP_FIELDS (header keys closed when BLs are attached, unless the
    --         function UPDT_PERMIT_HDR was chosen) + tab pages 2 / 3 visible (LP_STRG_FEES > 0, PYMT_STA_CD 3 / 4)
    -- APEX  : Process "RECORD STATE" (Before Header) -> P7200_QUERY_ONLY / P7200_HEADER_LOCKED ('Y' / 'N')
    PROCEDURE RECORD_STATE (P_PAGE_PK           IN     VARCHAR2,
                            APP_P_SHPG_AGNT_NBR IN     NUMBER,
                            V_USR_TYPE          IN     NUMBER,
                            P_UPDATE_HEADER     IN     VARCHAR2,
                            P_QUERY_ONLY           OUT VARCHAR2,
                            P_HEADER_LOCKED        OUT VARCHAR2);

    -- Source: LOAD_PERMITS.WHEN-NEW-RECORD-INSTANCE (:PARAMETER.P_CHK_BANK_RCPT 'Y' after POST-QUERY -> PU
    --         CHK_DSP_BANK_RCPT(FALSE): a paid collection order of the permit sets PYMT_STA_CD 4 and COMMITs)
    -- APEX  : Process "CHECK BANK RECEIPT" (Before Header, record open; spec D9)
    PROCEDURE CHECK_BANK_RECEIPT (P_PAGE_PK IN VARCHAR2);

    -- Source: CG$M_TAB_1_PAGE_2 / _PAGE_3 visibility (POST-QUERY, PU CALC_ITEMS_STRG)
    -- APEX  : display condition of the tabs BL_STRG_FEES / TRNSHP_STRG_WVRS
    FUNCTION STORAGE_TABS_VISIBLE (P_PAGE_PK IN VARCHAR2)
       RETURN BOOLEAN;

    -- Source: LOAD_PERMITS.PORT_CD.WHEN-VALIDATE-ITEM (SD_PORTS PORT_STATUS 1, 18-200)
    FUNCTION PORT_CD_VALIDATION (P_PORT_CD IN NUMBER)
       RETURN VARCHAR2;

    -- Source: LOAD_PERMITS.SHPG_AGNT_NBR.WHEN-VALIDATE-ITEM (SEA_SHPMT.CHK_AGNT_IS_ACTV; CGFK LP_SHAG_FK)
    FUNCTION SHPG_AGNT_NBR_VALIDATION (P_SHPG_AGNT_NBR IN NUMBER)
       RETURN VARCHAR2;

    -- Source: LOAD_PERMITS.MFST_NBR.WHEN-VALIDATE-ITEM (18-570; the export manifest of PORT_CD / MFST_TYPE 2 / 5)
    FUNCTION MFST_NBR_VALIDATION (P_PORT_CD   IN NUMBER,
                                  P_MFST_TYPE IN NUMBER,
                                  P_MFST_NBR  IN NUMBER,
                                  P_MFST_DT   IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: LOAD_PERMITS.MFST_NBR.WHEN-VALIDATE-ITEM (SHIP_CD of the manifest; the other values are the
    --         Additional Outputs of the Popup LOV)
    -- APEX  : DA "MFST_NBR WHEN-VALIDATE-ITEM" (FOS) -> P7200_SHIP_CD
    PROCEDURE MFST_NBR_WHEN_VALIDATE_ITEM (P_PORT_CD   IN     NUMBER,
                                           P_MFST_TYPE IN     NUMBER,
                                           P_MFST_NBR  IN     NUMBER,
                                           P_MFST_DT   IN     VARCHAR2,
                                           P_SHIP_CD      OUT NUMBER);

    -- Source: LOAD_PERMITS.CTRY_CD.WHEN-VALIDATE-ITEM (COUNTRIES CTRY_STATUS 1, 18-720)
    FUNCTION CTRY_CD_VALIDATION (P_CTRY_CD IN NUMBER)
       RETURN VARCHAR2;

    -- Source: LOAD_PERMITS.FRGN_PORT_CD.WHEN-VALIDATE-ITEM (FORIEGN_PORTS PORT_TYPE_CD 1, PORT_STATUS 1, 18-725)
    FUNCTION FRGN_PORT_CD_VALIDATION (P_CTRY_CD      IN NUMBER,
                                      P_FRGN_PORT_CD IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: LOAD_PERMITS.PRE-INSERT (open permits / unpaid storage of the agent, fiscal year, PERMIT_NBR = MAX + 1
    --         of the fiscal year of P_CURR_PORT_CD, ACTIVITY 18-14-1) + EDI ENABLE_MAFAME
    -- APEX  : Process "PRE-INSERT" (After Submit, request CREATE / SAVE of a new record, before the row processing)
    PROCEDURE PRE_INSERT (P_PORT_CD          IN     NUMBER,
                          P_SHPG_AGNT_NBR    IN     NUMBER,
                          P_PERMIT_DT        IN OUT VARCHAR2,
                          P_PERMIT_NBR          OUT NUMBER,
                          P_PORT_TYPE_CD     IN OUT NUMBER,
                          P_PYMT_STA_CD      IN OUT NUMBER,
                          P_CURR_PORT_CD     IN     NUMBER,
                          SSO_APP_USER       IN     VARCHAR2,
                          P_GLOBAL_V_WS_ID   IN     VARCHAR2);

    -- Source: LOAD_PERMITS.PRE-UPDATE (EDI ENABLE_MAFAME, ACTIVITY 18-14-2; function UPDT_PERMIT_HDR: ACTIVITY 18-14-14)
    -- APEX  : Process "PRE-UPDATE" (After Submit, request SAVE of an open record)
    PROCEDURE PRE_UPDATE (P_PAGE_PK           IN     VARCHAR2,
                          APP_P_SHPG_AGNT_NBR IN     NUMBER,
                          V_USR_TYPE          IN     NUMBER,
                          P_UPDATE_HEADER     IN OUT VARCHAR2,
                          P_CURR_PORT_CD      IN     NUMBER,
                          SSO_APP_USER        IN     VARCHAR2,
                          P_GLOBAL_V_WS_ID    IN     VARCHAR2);

    -- Source: LOAD_PERMITS.KEY-DELREC / PRE-DELETE (EDI ENABLE_MAFAME, ACTIVITY 18-14-3)
    -- APEX  : Process "PRE-DELETE" (After Submit, request DELETE)
    PROCEDURE PRE_DELETE (P_PAGE_PK           IN VARCHAR2,
                          APP_P_SHPG_AGNT_NBR IN NUMBER,
                          V_USR_TYPE          IN NUMBER,
                          P_CURR_PORT_CD      IN NUMBER,
                          SSO_APP_USER        IN VARCHAR2,
                          P_GLOBAL_V_WS_ID    IN VARCHAR2);

    -- Source: LOAD_PERMITS.POST-UPDATE / POST-DELETE, TRANSHP_ITEMS.POST-* (SEA_SHPMT.DISABLE_MAFAME)
    -- APEX  : Process "POST-DML" (After Submit, after the row processing)
    PROCEDURE POST_DML;

    -- Source: f345 key after the row processing (the ROWID of the new permit = P0_PAGE_PK)
    -- APEX  : Process "P0_PAGE_PK AFTER INSERT" (After Submit)
    FUNCTION PERMIT_ROW_ID (P_PORT_CD    IN NUMBER,
                            P_PERMIT_NBR IN NUMBER,
                            P_PERMIT_DT  IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- BLOCK TRANSHP_ITEMS
    -- =========================================================================
    -- Source: TRANSHP_ITEMS.MFST_NBR.WHEN-VALIDATE-ITEM (inward manifest of the port, MFST_TYPE 1 / 4, 18-570)
    FUNCTION IN_MFST_NBR_VALIDATION (P_PORT_CD      IN NUMBER,
                                     P_IN_MFST_TYPE IN NUMBER,
                                     P_IN_MFST_NBR  IN NUMBER,
                                     P_IN_MFST_DT   IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: TRANSHP_ITEMS.BL_SEQ.WHEN-VALIDATE-ITEM (HAWKMA, 18-143 / 151 / 413 / 152 / 153 / 735 / 154)
    FUNCTION IN_BL_SEQ_VALIDATION (P_PAGE_PK      IN VARCHAR2,
                                   P_IN_MFST_TYPE IN NUMBER,
                                   P_IN_MFST_NBR  IN NUMBER,
                                   P_IN_MFST_DT   IN VARCHAR2,
                                   P_IN_BL_SEQ    IN NUMBER)
       RETURN VARCHAR2;

    -- Source: TRANSHP_ITEMS.ON-INSERT (18-147, every free item of the BL in the transhipment area, 18-730) + PU
    --         SET_BL_STATUS + DSP_TOT_CNTNRS_VHCLS; EDI ENABLE / DISABLE_MAFAME
    -- APEX  : Process "TRANSHP_ITEMS ON-INSERT" (After Submit, request ADD_BL; spec D3)
    PROCEDURE TRANSHP_ITEMS_ON_INSERT (P_PAGE_PK           IN     VARCHAR2,
                                       P_IN_MFST_TYPE      IN     NUMBER,
                                       P_IN_MFST_NBR       IN     NUMBER,
                                       P_IN_MFST_DT        IN     VARCHAR2,
                                       P_IN_BL_SEQ         IN     NUMBER,
                                       APP_P_SHPG_AGNT_NBR IN     NUMBER,
                                       V_USR_TYPE          IN     NUMBER,
                                       P_CURR_PORT_CD      IN     NUMBER,
                                       SSO_APP_USER        IN     VARCHAR2,
                                       P_GLOBAL_V_WS_ID    IN     VARCHAR2,
                                       P_MESSAGE              OUT VARCHAR2);

    -- Source: TRANSHP_ITEMS.KEY-DELREC (18-112 button 2: the chosen items) / OUT_CNTNR_SEQ.WHEN-VALIDATE-ITEM (the
    --         replacement container, 18-740 / 750, ACTIVITY 18-14-13) / function CNCL_CNTNR_CHNG (an empty container)
    -- APEX  : Interactive Grid TRANSHP_ITEMS, Save Interactive Grid Data (PL/SQL code)
    PROCEDURE TRANSHP_ITEMS_SAVE_ROW (APEX$ROW_STATUS     IN VARCHAR2,
                                      ROW_ID              IN VARCHAR2,
                                      OUT_CNTNR_SEQ       IN NUMBER,
                                      P_PAGE_PK           IN VARCHAR2,
                                      APP_P_SHPG_AGNT_NBR IN NUMBER,
                                      V_USR_TYPE          IN NUMBER,
                                      P_CURR_PORT_CD      IN NUMBER,
                                      SSO_APP_USER        IN VARCHAR2,
                                      P_GLOBAL_V_WS_ID    IN VARCHAR2);

    -- =========================================================================
    -- BLOCK BL_STRG_FEES
    -- =========================================================================
    -- Source: BL_STRG_FEES.EXMTN_DAYS.WHEN-VALIDATE-ITEM (18-139) + POST-UPDATE (PU CALC_ITEMS_STRG); EXMTN_DAYS /
    --         EXMTN_REASON entrable only after the function STRG_EXMT
    -- APEX  : Interactive Grid BL_STRG_FEES, Save Interactive Grid Data (PL/SQL code)
    PROCEDURE BL_STRG_FEES_SAVE_ROW (APEX$ROW_STATUS     IN VARCHAR2,
                                     ROW_ID              IN VARCHAR2,
                                     EXMTN_DAYS          IN NUMBER,
                                     EXMTN_REASON        IN VARCHAR2,
                                     P_PAGE_PK           IN VARCHAR2,
                                     P_STORAGE_EXEMPTION IN VARCHAR2);

    -- =========================================================================
    -- BLOCK TRNSHP_STRG_WVRS
    -- =========================================================================
    -- Source: TRNSHP_STRG_WVRS.WHEN-NEW-RECORD-INSTANCE (collection order / receipt / bank of the permit) + the
    --         waiver row of the permit (relation TSW_LP_FK)
    -- APEX  : Process "TRNSHP_STRG_WVRS POST-QUERY" (Before Header, record open)
    PROCEDURE WAIVERS_POST_QUERY (P_PAGE_PK          IN     VARCHAR2,
                                  P_LP_COLL_ORD         OUT NUMBER,
                                  P_LP_CO_DT            OUT VARCHAR2,
                                  P_LP_RCPT_NBR         OUT NUMBER,
                                  P_LP_RCPT_DT          OUT VARCHAR2,
                                  P_LP_BNK_BRNCH        OUT NUMBER,
                                  P_LP_BNK_BRNCH_NM     OUT VARCHAR2,
                                  P_WVR_NBR             OUT NUMBER,
                                  P_WVR_DT              OUT VARCHAR2,
                                  P_WVR_STA_CD          OUT NUMBER);

    -- =========================================================================
    -- FUNCTIONS (side menu)
    -- =========================================================================
    -- Source: PU ADJ_FUNS (allow-list of the side menu)
    -- APEX  : Process "ADJ_FUNS" (Before Header) -> P7200_ADJ_FUNS
    FUNCTION ADJ_FUNS (P_PAGE_PK           IN VARCHAR2,
                       P_ITEM_ROW_ID       IN VARCHAR2,
                       P_FEE_ROW_ID        IN VARCHAR2,
                       P_IN_MFST_NBR       IN NUMBER,
                       APP_P_SHPG_AGNT_NBR IN NUMBER)
       RETURN VARCHAR2;

    -- Source: TMPLT EXECUTE_FUNCTION (allowed?) + the CONFIRM alert of PU EXEC_FUNS
    -- APEX  : DA "<CODE> EXECUTE-FUNCTION" (FOS) -> P7200_CONFIRM_TEXT
    PROCEDURE CHECK_FUNCTION (FUNCTION_CODE       IN     VARCHAR2,
                              P_PAGE_PK           IN     VARCHAR2,
                              P_ITEM_ROW_ID       IN     VARCHAR2,
                              P_FEE_ROW_ID        IN     VARCHAR2,
                              P_IN_MFST_NBR       IN     NUMBER,
                              APP_P_SHPG_AGNT_NBR IN     NUMBER,
                              P_CONFIRM_TEXT         OUT VARCHAR2);

    -- Source: TMPLT EXECUTE_FUNCTION: every function of this form runs EXEC_FUNS on the server (submit)
    -- APEX  : DA "FUNCTION CONFIRMED" (FOS) -> P7200_CALL_URL / P7200_CALL_TARGET (SUBMIT)
    PROCEDURE CALL_FUNCTION (FUNCTION_CODE       IN     VARCHAR2,
                             P_PAGE_PK           IN     VARCHAR2,
                             P_ITEM_ROW_ID       IN     VARCHAR2,
                             P_FEE_ROW_ID        IN     VARCHAR2,
                             P_IN_MFST_NBR       IN     NUMBER,
                             APP_P_SHPG_AGNT_NBR IN     NUMBER,
                             P_CALL_URL             OUT VARCHAR2,
                             P_CALL_TARGET          OUT VARCHAR2);

    -- Source: PU EXEC_FUNS (+ ISSUE_WAIVER, LOAD_ALL_BLS, DISCNCT_ALL_BLS, ACPTD_LP_DISCNCT_BL, DIS_CNCT_PAYED_ITEMS,
    --         CALC_ITEMS_STRG, CHK_DSP_BANK_RCPT, NO_INSTS)
    -- APEX  : Process "EXECUTE-FUNCTION" (After Submit, request EXECUTE_FUNCTION)
    PROCEDURE EXEC_FUNS (FUNCTION_CODE       IN     VARCHAR2,
                         P_PAGE_PK           IN     VARCHAR2,
                         P_ITEM_ROW_ID       IN     VARCHAR2,
                         P_FEE_ROW_ID        IN     VARCHAR2,
                         P_IN_MFST_TYPE      IN     NUMBER,
                         P_IN_MFST_NBR       IN     NUMBER,
                         P_IN_MFST_DT        IN     VARCHAR2,
                         APP_P_SHPG_AGNT_NBR IN     NUMBER,
                         P_STORAGE_EXEMPTION IN OUT VARCHAR2,
                         P_UPDATE_HEADER     IN OUT VARCHAR2,
                         P_CURR_PORT_CD      IN     NUMBER,
                         SSO_APP_USER        IN     VARCHAR2,
                         P_GLOBAL_V_WS_ID    IN     VARCHAR2,
                         P_MESSAGE              OUT VARCHAR2);
END SPSS7200;
/
SHOW ERRORS

CREATE OR REPLACE PUBLIC SYNONYM SPSS7200 FOR LIB_APX_USR.SPSS7200;
GRANT EXECUTE ON LIB_APX_USR.SPSS7200 TO LIB_USR;
GRANT EXECUTE ON LIB_APX_USR.SPSS7200 TO SECURITY_DEFAULT;
GRANT EXECUTE ON LIB_APX_USR.SPSS7200 TO SECURITY_PROD;
GRANT EXECUTE ON LIB_APX_USR.SPSS7200 TO CUSTOMS;
