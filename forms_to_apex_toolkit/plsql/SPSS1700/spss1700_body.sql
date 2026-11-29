-- =============================================================================
-- Package body: SPSS1700   (matches spss1700_spec.sql - f345 standard)
-- Source form : SPSS1700.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-11-29   (see the spec history)
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK (APEX commits the page),
--        parameters named after their binds without I_ / IO_ / O_; page items P<page>_X -> P_X;
--        inside SQL every parameter is qualified with its member name; identifiers <= 30 bytes.
-- Common helpers: FORMS_APX (version 004), called as FORMS_APX.<NAME>.
-- Layout (docs/f345_reference_standard.md §10): PRIVATE HELPERS (top, used by the members below)
-- -> f345 HELPERS -> BLOCK OIL_BUYERS -> VERSION -> UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only).
-- Status: NOT COMPILED. External DB package without source: GNRL (call copied unchanged).
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS1700
AS
    -- ACTIVITY.ADD_ACTIVITY(18, 16, <type>, ...): system object 18, subject 16 (oil buyer)
    c_activity_object    CONSTANT NUMBER := 18;
    c_activity_subject   CONSTANT NUMBER := 16;
    c_activity_insert    CONSTANT NUMBER := 1;      -- PRE-INSERT
    c_activity_update    CONSTANT NUMBER := 2;      -- PRE-UPDATE
    c_activity_delete    CONSTANT NUMBER := 3;      -- PRE-DELETE
    c_active_country     CONSTANT NUMBER := 1;      -- COUNTRIES.CTRY_STATUS = 1 (CTRY_CD2.WHEN-VALIDATE-ITEM, LOV_CTR STATUS)
    c_buyer_sequence     CONSTANT VARCHAR2(30) := 'SEA_OIL_BUYER_NBR';   -- PRE-INSERT GNRL.GET_SEQUENCE_VALUE

    -- CGRI$CHK_OIL_BUYERS: Des$Form_errors.MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists',
    -- 'مشتري البترول', 'بوليصة الشحن البحري'). MsgGetText (library CIC_AMSG) does not use the default text:
    -- Des$Message.get_message -> mess_list('5') = 'لا يمكن حذف  %s طالما أن التابع %s موجود', the parameters fill the %s.
    -- Two spaces after حذف as in the library. PUSH(.., 'E') adds 'خطأ : ' in the Forms alert; the APEX error
    -- notification has no prefix (as the other forms).
    c_msg_bill_exists    CONSTANT VARCHAR2(200) := 'لا يمكن حذف  مشتري البترول طالما أن التابع بوليصة الشحن البحري موجود';

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================

    -- ACTIVITY.ADD_ACTIVITY(18, 16, p_type, :OIL_BUYERS.PORT_CD || '!' || :OIL_BUYERS.BUYER_NBR) of CIC_LIB.pld ->
    -- ACTIVITY_DB with the f345 items for :PARAMETER.P_CURR_PORT_CD / P_USER_ID / P_WS_ID (as SPSS1100 add_activity).
    -- Failure: RAISE FORM_TRIGGER_FAILURE -> FORMS_APX.FORM_TRIGGER_FAILURE(v_msg).
    PROCEDURE add_activity (p_type         IN NUMBER,
                            p_port_cd      IN NUMBER,
                            p_buyer_nbr    IN NUMBER,
                            p_curr_port_cd IN NUMBER,
                            p_user_id      IN VARCHAR2,
                            p_ws_id        IN VARCHAR2)
    IS
        v_msg VARCHAR2(2000);
    BEGIN
        IF activity_db.add_activity(c_activity_object, c_activity_subject, p_type,
                                    p_port_cd || '!' || p_buyer_nbr,
                                    p_curr_port_cd, p_user_id, p_ws_id, v_msg) = 0 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(v_msg);
        END IF;
    END add_activity;

    -- PRE-INSERT / PRE-UPDATE: SELECT COUNT(*) FROM OIL_BUYERS WHERE PORT_CD = :PORT_CD AND BUYER_EXT_NBR = :BUYER_EXT_NBR;
    -- IF :BUYER_EXT_NBR IS NOT NULL AND X <> 0 THEN STR.DISPARBMSG(18, 417, 'INFORMATION'); RAISE FORM_TRIGGER_FAILURE;
    PROCEDURE check_buyer_ext_nbr (p_port_cd       IN NUMBER,
                                   p_buyer_ext_nbr IN NUMBER)
    IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(*)
          INTO v_count
          FROM oil_buyers b
         WHERE b.port_cd = p_port_cd
           AND b.buyer_ext_nbr = p_buyer_ext_nbr;
        IF p_buyer_ext_nbr IS NOT NULL AND v_count <> 0 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(FORMS_APX.ARABIC_MESSAGE(18, 417));
        END IF;
    END check_buyer_ext_nbr;

    -- CGRI$CHK_OIL_BUYERS: a sea bill of lading (VSSL_BLS, FK VB_OBYR_FK) uses the buyer
    -- (Designer cursor: VB.BUYER_NBR = P_BUYER_NBR OR both NULL; the buyer number of a saved row is never NULL)
    FUNCTION bill_of_lading_exists (p_port_cd   IN NUMBER,
                                    p_buyer_nbr IN NUMBER) RETURN BOOLEAN
    IS
        v_cnt NUMBER;
    BEGIN
        SELECT COUNT(1)
          INTO v_cnt
          FROM dual
         WHERE EXISTS (SELECT 1
                         FROM vssl_bls vb
                        WHERE (vb.buyer_nbr = p_buyer_nbr OR (vb.buyer_nbr IS NULL AND p_buyer_nbr IS NULL))
                          AND vb.port_cd = p_port_cd);
        RETURN v_cnt > 0;
    END bill_of_lading_exists;

    -- CGFK$QRY_OIL_BUYERS_OBYR_SDP_F / WHEN-CREATE-RECORD: name of the port (NULL when there is none)
    FUNCTION port_name (p_port_cd IN NUMBER) RETURN VARCHAR2
    IS
        v_name sd_ports.port_name%TYPE;
    BEGIN
        SELECT p.port_name
          INTO v_name
          FROM sd_ports p
         WHERE p.port_cd = p_port_cd;
        RETURN v_name;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN NULL;
    END port_name;

    -- CGFK$QRY_OIL_BUYERS_OBYR_CTRY_ / CTRY_CD2.WHEN-VALIDATE-ITEM: Arabic name of the country; p_active_only = the
    -- CTRY_STATUS = 1 condition of the WHEN-VALIDATE-ITEM select. NULL when there is none.
    FUNCTION country_name (p_ctry_cd     IN NUMBER,
                           p_active_only IN BOOLEAN) RETURN VARCHAR2
    IS
        v_name countries.crty_arbc_name%TYPE;
    BEGIN
        IF p_active_only THEN
            SELECT c.crty_arbc_name
              INTO v_name
              FROM countries c
             WHERE c.ctry_cd = p_ctry_cd
               AND c.ctry_status = c_active_country;
        ELSE
            SELECT c.crty_arbc_name
              INTO v_name
              FROM countries c
             WHERE c.ctry_cd = p_ctry_cd;
        END IF;
        RETURN v_name;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN NULL;
    END country_name;

    -- =========================================================================
    -- f345 HELPERS
    -- =========================================================================
    PROCEDURE P0_PAGE_PK_CHECK (P_PAGE_PK IN OUT VARCHAR2)
    IS
        v_cnt NUMBER;
    BEGIN
        IF P_PAGE_PK IS NULL THEN
            RETURN;
        END IF;
        P_PAGE_PK := FORMS_APX.ROWID_FROM_URL(P_PAGE_PK);   -- URL-safe ROWID of page 170001 -> ROWID
        SELECT COUNT(*)
          INTO v_cnt
          FROM oil_buyers b
         WHERE b.ROWID = CHARTOROWID(P0_PAGE_PK_CHECK.P_PAGE_PK);   -- block OIL_BUYERS has no WHERE clause
        IF v_cnt = 0 THEN
            P_PAGE_PK := NULL;
        END IF;
    EXCEPTION
        WHEN OTHERS THEN               -- ORA-01410 invalid ROWID ...: not a key of this page
            P_PAGE_PK := NULL;
    END P0_PAGE_PK_CHECK;

    -- =========================================================================
    -- BLOCK OIL_BUYERS
    -- =========================================================================

    -- ------------------------------------------------------------------ query
    -- Source: OIL_BUYERS.PRE-QUERY + OIL_BUYERS.BUYER_ARBC_NAME.WHEN-NEW-ITEM-INSTANCE
    -- Original Forms code:
    --   PRE-QUERY: IF :global.Exec_Query_Now = 1 THEN :OIL_BUYERS.BUYER_NBR := :GLOBAL.BUYER_NBR; END IF;
    --   BUYER_ARBC_NAME.WHEN-NEW-ITEM-INSTANCE:
    --     SELECT COUNT(*) INTO R_COUNT FROM OIL_BUYERS WHERE PORT_CD = :OIL_BUYERS.PORT_CD AND BUYER_NBR = :OIL_BUYERS.BUYER_NBR;
    --     IF R_COUNT > 0 THEN :GLOBAL.BUYER_NBR := :OIL_BUYERS.BUYER_NBR;
    --        IF :global.Exec_Query_Now = 1 THEN CLEAR_BLOCK(NO_VALIDATE); EXECUTE_QUERY; END IF;
    --     ELSIF R_COUNT = 0 THEN NULL; END IF;
    -- BUYER_NBR.WHEN-VALIDATE-ITEM checked the buyer in (PORT_CD, BUYER_NBR); the query of Forms only filters on
    -- BUYER_NBR (a buyer with the same number in another port could come first). The APEX query opens the checked buyer.
    FUNCTION PRE_QUERY (P_PORT_CD   IN NUMBER,
                        P_BUYER_NBR IN NUMBER) RETURN VARCHAR2
    IS
        v_rowid VARCHAR2(18);
    BEGIN
        SELECT ROWIDTOCHAR(b.ROWID)
          INTO v_rowid
          FROM oil_buyers b
         WHERE b.port_cd = PRE_QUERY.P_PORT_CD
           AND b.buyer_nbr = PRE_QUERY.P_BUYER_NBR;
        RETURN v_rowid;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN NULL;
    END PRE_QUERY;

    -- Source: OIL_BUYERS.POST-QUERY
    -- Original Forms code (active part):
    --   IF :global.Exec_Query_Now = 1 THEN :global.Exec_Query_Now := 0; :GLOBAL.PORT_CD := NULL; :GLOBAL.BUYER_NBR := NULL; END IF;
    --   SELECT CRTY_ARBC_NAME INTO :CRTY_ARBC_NAME FROM COUNTRIES WHERE CTRY_CD = :CTRY_CD2;
    --   EXCEPTION WHEN NO_DATA_FOUND THEN NULL;
    --   CGFK$QRY_OIL_BUYERS_OBYR_SDP_F(:PORT_NAME, :PORT_CD)     EXCEPTION NO_DATA_FOUND -> PUSH('رمز الجمرك غير صحيح', 'E')
    --   CGFK$QRY_OIL_BUYERS_OBYR_CTRY_(:CRTY_ARBC_NAME, :CTRY_CD2) EXCEPTION NO_DATA_FOUND -> PUSH('رمز الدولة غير صحيح', 'E')
    -- The globals are the APEX request EXECUTE_QUERY (nothing to reset). The PUSH(.., 'E') messages do not stop the
    -- query (no RAISE_FAILURE): the names stay empty; the FKs OBYR_SDP_FK / OBYR_CTRY_FK make the rows exist.
    PROCEDURE POST_QUERY (P_PORT_CD        IN     NUMBER,
                          P_CTRY_CD2       IN     NUMBER,
                          P_PORT_NAME      IN OUT VARCHAR2,
                          P_CRTY_ARBC_NAME IN OUT VARCHAR2)
    IS
    BEGIN
        P_PORT_NAME := port_name(P_PORT_CD);
        P_CRTY_ARBC_NAME := country_name(P_CTRY_CD2, FALSE);
    END POST_QUERY;

    -- ------------------------------------------------------------------ record
    -- Source: OIL_BUYERS.WHEN-CREATE-RECORD
    -- Original Forms code:
    --   :OIL_BUYERS.PORT_CD := :PARAMETER.P_CURR_PORT_CD;
    --   set_item_property('OIL_BUYERS.PORT_CD', enabled, property_false);
    --   SELECT PORT_NAME INTO :PORT_NAME FROM SD_PORTS WHERE PORT_CD = :OIL_BUYERS.PORT_CD;
    --   EXCEPTION WHEN NO_DATA_FOUND THEN NULL;
    --   :OIL_BUYERS.PORT_CD := :PARAMETER.P_CURR_PORT_CD;
    -- APEX-DA: set_item_property ENABLED false -> P1700_PORT_CD is a readonly Text Field (always: column usage SEL INS).
    PROCEDURE WHEN_CREATE_RECORD (P_CURR_PORT_CD IN     NUMBER,
                                  P_PORT_CD      IN OUT NUMBER,
                                  P_PORT_NAME    IN OUT VARCHAR2)
    IS
    BEGIN
        P_PORT_CD := P_CURR_PORT_CD;
        P_PORT_NAME := port_name(P_PORT_CD);
    END WHEN_CREATE_RECORD;

    -- ------------------------------------------------------------------ items
    -- Source: OIL_BUYERS.BUYER_NBR.WHEN-VALIDATE-ITEM
    -- Original Forms code:
    --   SELECT COUNT(*) INTO X FROM OIL_BUYERS WHERE PORT_CD = :OIL_BUYERS.PORT_CD AND BUYER_NBR = :OIL_BUYERS.BUYER_NBR;
    --   IF :OIL_BUYERS.BUYER_NBR IS NOT NULL AND X = 0 THEN
    --      STR.DISPARBMSG(18, 20, 'INFORMATION'); RAISE FORM_TRIGGER_FAILURE; CLEAR_BLOCK;
    --   ELSE
    --      IF :OIL_BUYERS.BUYER_NBR IS NOT NULL THEN
    --         :global.PORT_CD := :OIL_BUYERS.PORT_CD; :global.BUYER_NBR := :OIL_BUYERS.BUYER_NBR; :global.Exec_Query_Now := 1;
    --      END IF;
    --   END IF;
    -- APEX-DA: the globals + Exec_Query_Now = Submit Page EXECUTE_QUERY after the check (process EXECUTE-QUERY).
    -- CLEAR_BLOCK after the RAISE is never reached.
    FUNCTION BUYER_NBR_VALIDATION (P_PORT_CD   IN NUMBER,
                                   P_BUYER_NBR IN NUMBER) RETURN VARCHAR2
    IS
        v_count NUMBER;
    BEGIN
        IF P_BUYER_NBR IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(*)
          INTO v_count
          FROM oil_buyers b
         WHERE b.port_cd = BUYER_NBR_VALIDATION.P_PORT_CD
           AND b.buyer_nbr = BUYER_NBR_VALIDATION.P_BUYER_NBR;
        IF v_count = 0 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 20);
        END IF;
        RETURN NULL;
    END BUYER_NBR_VALIDATION;

    -- Source: OIL_BUYERS.CTRY_CD2.WHEN-VALIDATE-ITEM (checks)
    -- Original Forms code:
    --   IF :CTRY_CD2 IS NOT NULL THEN
    --      SELECT CRTY_ARBC_NAME INTO :CRTY_ARBC_NAME FROM COUNTRIES WHERE CTRY_CD = :CTRY_CD2 AND CTRY_STATUS = 1;
    --   END IF;
    --   EXCEPTION WHEN NO_DATA_FOUND THEN STR.DISPARBMSG(1, 80, 'ERROR'); RAISE FORM_TRIGGER_FAILURE;
    --   CGFK$VALDIDATE_FK_OVF: CGFK$CHK_OIL_BUYERS_OBYR_CTRY_(:CRTY_ARBC_NAME, :CTRY_CD2)
    --      EXCEPTION NO_DATA_FOUND -> PUSH('رمز الدولة غير صحيح', 'E'); RAISE_FAILURE
    -- The CGFK check cannot fail after the first one (an active country exists), so only 1-80 is kept.
    FUNCTION CTRY_CD2_VALIDATION (P_CTRY_CD2 IN NUMBER) RETURN VARCHAR2
    IS
    BEGIN
        IF P_CTRY_CD2 IS NULL THEN
            RETURN NULL;                    -- the nationality is optional (column CTRY_CD NUL)
        END IF;
        IF country_name(P_CTRY_CD2, TRUE) IS NULL THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(1, 80);
        END IF;
        RETURN NULL;
    END CTRY_CD2_VALIDATION;

    -- Source: OIL_BUYERS.CTRY_CD2.WHEN-VALIDATE-ITEM (CRTY_ARBC_NAME) + CGFK$WVI_CLR_DEPS_OVF
    -- Original Forms code (clear part):
    --   IF name_in('OIL_BUYERS.CTRY_CD2') IS NULL THEN
    --      IF :SYSTEM.RECORD_STATUS = 'NEW' THEN RETURN; END IF;
    --      CGSF$CLRLU_OIL_BUYERS_OBYR_CTR;     (:CTRY_CD2 := NULL; :CRTY_ARBC_NAME := NULL)
    --   END IF;
    -- On a new record the name is empty already, so an empty code always gives an empty name.
    PROCEDURE CTRY_CD2_WHEN_VALIDATE_ITEM (P_CTRY_CD2       IN     NUMBER,
                                           P_CRTY_ARBC_NAME IN OUT VARCHAR2)
    IS
    BEGIN
        FORMS_APX.CHECK_ERROR(CTRY_CD2_VALIDATION(P_CTRY_CD2));
        IF P_CTRY_CD2 IS NULL THEN
            P_CRTY_ARBC_NAME := NULL;
        ELSE
            P_CRTY_ARBC_NAME := country_name(P_CTRY_CD2, TRUE);
        END IF;
    END CTRY_CD2_WHEN_VALIDATE_ITEM;

    -- ------------------------------------------------------------------ DML
    -- Source: OIL_BUYERS.PRE-INSERT
    -- Original Forms code:
    --   SELECT COUNT(*) INTO X FROM OIL_BUYERS WHERE PORT_CD = :OIL_BUYERS.PORT_CD AND BUYER_EXT_NBR = :OIL_BUYERS.BUYER_EXT_NBR;
    --   IF :OIL_BUYERS.BUYER_EXT_NBR IS NOT NULL AND X <> 0 THEN STR.DISPARBMSG(18, 417, 'INFORMATION'); RAISE FORM_TRIGGER_FAILURE; END IF;
    --   SELECT GNRL.GET_SEQUENCE_VALUE(:PARAMETER.P_CURR_PORT_CD, 'SEA_OIL_BUYER_NBR') INTO :OIL_BUYERS.BUYER_NBR FROM DUAL;
    --   :OIL_BUYERS.STD_NAME := :OIL_BUYERS.BUYER_ARBC_NAME;
    --   actv_ret := activity.ADD_ACTIVITY(18, 16, 1, :OIL_BUYERS.PORT_CD||'!'||:OIL_BUYERS.BUYER_NBR);
    --   IF actv_ret = FALSE THEN RAISE form_trigger_failure; END IF;
    -- GNRL is a DB package (MISSING SOURCE), called unchanged (ACTIVITY_DB calls it the same way).
    PROCEDURE PRE_INSERT (P_PORT_CD         IN     NUMBER,
                          P_BUYER_EXT_NBR   IN     NUMBER,
                          P_BUYER_ARBC_NAME IN     VARCHAR2,
                          P_CURR_PORT_CD    IN     NUMBER,
                          SSO_APP_USER      IN     VARCHAR2,
                          P_GLOBAL_V_WS_ID  IN     VARCHAR2,
                          P_STD_NAME        IN OUT VARCHAR2,
                          P_BUYER_NBR       IN OUT NUMBER)
    IS
    BEGIN
        check_buyer_ext_nbr(P_PORT_CD, P_BUYER_EXT_NBR);
        P_BUYER_NBR := gnrl.get_sequence_value(P_CURR_PORT_CD, c_buyer_sequence);
        P_STD_NAME := P_BUYER_ARBC_NAME;
        add_activity(c_activity_insert, P_PORT_CD, P_BUYER_NBR, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
    END PRE_INSERT;

    -- Source: OIL_BUYERS.PRE-UPDATE
    -- Original Forms code:
    --   IF GET_ITEM_PROPERTY('OIL_BUYERS.BUYER_EXT_NBR', DATABASE_VALUE) <> :OIL_BUYERS.BUYER_EXT_NBR THEN
    --      SELECT COUNT(*) INTO X FROM OIL_BUYERS WHERE PORT_CD = :OIL_BUYERS.PORT_CD AND BUYER_EXT_NBR = :OIL_BUYERS.BUYER_EXT_NBR;
    --      IF :OIL_BUYERS.BUYER_EXT_NBR IS NOT NULL AND X <> 0 THEN STR.DISPARBMSG(18, 417, 'INFORMATION'); RAISE FORM_TRIGGER_FAILURE; END IF;
    --   END IF;
    --   actv_ret := activity.ADD_ACTIVITY(18, 16, 2, :OIL_BUYERS.PORT_CD||'!'||:OIL_BUYERS.BUYER_NBR);
    --   IF actv_ret = FALSE THEN RAISE form_trigger_failure; END IF;
    -- GET_ITEM_PROPERTY(DATABASE_VALUE) = the value of the row before the update (read here). As in Forms, a NULL
    -- database value makes the comparison unknown and skips the check.
    -- SUGGESTION: copy BUYER_ARBC_NAME into STD_NAME here as in PRE-INSERT (inventory 14 #5); kept as Forms.
    PROCEDURE PRE_UPDATE (P_PORT_CD        IN NUMBER,
                          P_BUYER_NBR      IN NUMBER,
                          P_BUYER_EXT_NBR  IN NUMBER,
                          P_CURR_PORT_CD   IN NUMBER,
                          SSO_APP_USER     IN VARCHAR2,
                          P_GLOBAL_V_WS_ID IN VARCHAR2)
    IS
        v_database_value oil_buyers.buyer_ext_nbr%TYPE;
    BEGIN
        BEGIN
            SELECT b.buyer_ext_nbr
              INTO v_database_value
              FROM oil_buyers b
             WHERE b.port_cd = PRE_UPDATE.P_PORT_CD
               AND b.buyer_nbr = PRE_UPDATE.P_BUYER_NBR;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                v_database_value := NULL;   -- the Form DML reports the missing row
        END;
        IF v_database_value <> P_BUYER_EXT_NBR THEN
            check_buyer_ext_nbr(P_PORT_CD, P_BUYER_EXT_NBR);
        END IF;
        add_activity(c_activity_update, P_PORT_CD, P_BUYER_NBR, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
    END PRE_UPDATE;

    -- Source: OIL_BUYERS.KEY-DELREC + OIL_BUYERS.PRE-DELETE
    -- Original Forms code:
    --   KEY-DELREC: CGRI$CHK_OIL_BUYERS(TRUE, :OIL_BUYERS.BUYER_NBR, :OIL_BUYERS.PORT_CD);
    --                  -> VSSL_BLS row found: PUSH(MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists',
    --                     'مشتري البترول', 'بوليصة الشحن البحري'), 'E'); RAISE_FAILURE
    --               TMPLT.KEY_DELETE_RECORD;   (confirm 'هل أنت متأكد من عملية الحذف', DELETE_RECORD, COMMIT)
    --   PRE-DELETE: actv_ret := activity.ADD_ACTIVITY(18, 16, 3, :OIL_BUYERS.PORT_CD||'!'||:OIL_BUYERS.BUYER_NBR);
    --               IF actv_ret = FALSE THEN RAISE form_trigger_failure; END IF;
    -- APEX-DA: the confirmation is the f345 page 0 DELETE Confirm action (same text); in Forms the check came before
    -- it, in APEX it runs after it on the server. A bill added meanwhile is stopped by VB_OBYR_FK (same Text Message).
    PROCEDURE PRE_DELETE (P_PORT_CD        IN NUMBER,
                          P_BUYER_NBR      IN NUMBER,
                          P_CURR_PORT_CD   IN NUMBER,
                          SSO_APP_USER     IN VARCHAR2,
                          P_GLOBAL_V_WS_ID IN VARCHAR2)
    IS
    BEGIN
        IF bill_of_lading_exists(P_PORT_CD, P_BUYER_NBR) THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_bill_exists);
        END IF;
        add_activity(c_activity_delete, P_PORT_CD, P_BUYER_NBR, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
    END PRE_DELETE;

    -- =========================================================================
    -- VERSION
    -- =========================================================================
    FUNCTION PKG_VERSION
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN V_INFO;
    END PKG_VERSION;

    -- =========================================================================
    -- UI LOGIC FOR APEX DYNAMIC ACTIONS  (comments only, no executable code)
    -- =========================================================================
    -- APEX-DA: [Source: OIL_BUYERS.BUYER_NBR.WHEN-VALIDATE-ITEM + PRE-QUERY + BUYER_ARBC_NAME.WHEN-NEW-ITEM-INSTANCE]
    --          -> DA "BUYER_NBR WHEN-VALIDATE-ITEM" (change, not null): FOS CHECK_ERROR(BUYER_NBR_VALIDATION),
    --             then Submit Page EXECUTE_QUERY -> process EXECUTE-QUERY (:P0_PAGE_PK := PRE_QUERY(...)) -> branch.
    -- APEX-DA: [Source: OIL_BUYERS.CTRY_CD2.WHEN-VALIDATE-ITEM] -> DA "CTRY_CD2 WHEN-VALIDATE-ITEM": FOS
    --             CTRY_CD2_WHEN_VALIDATE_ITEM (returns CRTY_ARBC_NAME; empty for an empty code).
    -- APEX-DA: [Source: OIL_BUYERS.CTRY_CD2.KEY-LISTVAL -> PU LOV_CTR, button CTRY_CD22]
    --             -> Popup LOV LOV_COUNTRIES (active countries, as LOV_CTR with STATUS = 1); the button is the Popup LOV button.
    -- APEX-DA: [Source: OIL_BUYERS.WHEN-CREATE-RECORD set_item_property('OIL_BUYERS.PORT_CD', enabled, false)]
    --             -> P1700_PORT_CD readonly.
    -- APEX-DA: [Source: OIL_BUYERS.BUYER_NBR Update Allowed = false] -> Read Only condition :P0_PAGE_PK IS NOT NULL.
    -- APEX-DA: [Source: OIL_BUYERS.KEY-DELREC TMPLT.KEY_DELETE_RECORD confirm] -> page 0 DELETE Confirm action (f345).

END SPSS1700;
/
SHOW ERRORS
