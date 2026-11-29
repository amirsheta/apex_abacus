-- =============================================================================
-- Package body: SPSS1100   (matches spss1100_spec.sql - f345 standard)
-- Source form : SPSS1100.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 002
-- Author      : Claude Code     Created: 2026-11-29   (see the spec history)
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK (APEX commits the page),
--        parameters named after their binds without I_ / IO_ / O_; page items P<page>_X -> P_X;
--        inside SQL every parameter is qualified with its member name; identifiers <= 30 bytes.
-- Common helpers: FORMS_APX (version 004), called as FORMS_APX.<NAME>.
-- Layout (docs/f345_reference_standard.md §10): PRIVATE HELPERS (top, used by the members below)
-- -> f345 HELPERS -> BLOCK SHIPS -> PROGRAM UNITS -> VERSION -> UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only).
-- Status: NOT COMPILED. External DB packages without source: GNRL, STR_DB (calls copied unchanged).
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS1100
AS
    -- ACTIVITY.ADD_ACTIVITY(18, 15, <type>, ...): system object 18, subject 15 (ship)
    c_activity_object    CONSTANT NUMBER := 18;
    c_activity_subject   CONSTANT NUMBER := 15;
    c_activity_insert    CONSTANT NUMBER := 1;      -- PRE-INSERT
    c_activity_update    CONSTANT NUMBER := 2;      -- PRE-UPDATE
    c_activity_delete    CONSTANT NUMBER := 3;      -- PRE-DELETE
    c_active_country     CONSTANT NUMBER := 1;      -- COUNTRIES.CTRY_STATUS = 1 (NTLY_CTRY_CD.WHEN-VALIDATE-ITEM, LOV_CTR STATUS)
    c_imo_country_group  CONSTANT NUMBER := 15;     -- CHECK_IMO: countries whose ships need an IMO number
    c_imo_length         CONSTANT NUMBER := 7;      -- IMO_CD.WHEN-VALIDATE-ITEM
    c_ship_sequence      CONSTANT VARCHAR2(30) := 'SEA_SHIP_CD';   -- PRE-INSERT GNRL.GET_SEQUENCE_VALUE

    -- Forms texts (literals of the triggers / program units)
    c_msg_imo_length     CONSTANT VARCHAR2(200) :=
        ' حقل رقم الباخرة"IMO" يجب ان يتألف من 7 ارقام.. يرجى ادخال الرقم الصحيح ';   -- IMO_CD.WHEN-VALIDATE-ITEM
    c_msg_imo_required   CONSTANT VARCHAR2(200) := 'يجب أدخال رقم الباخرة -  ' || 'IMO';  -- PU CHECK_IMO
    -- CGRI$CHK_SHIPS: Des$Form_errors.MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists', 'البواخر', 'مانفيست الباخرة')
    -- MsgGetText (library CIC_AMSG) does not use the default text: Des$Message.get_message -> mess_list('5') =
    -- 'لا يمكن حذف  %s طالما أن التابع %s موجود', the parameters fill the %s (split_string). Two spaces after حذف as in the library.
    -- PUSH(.., 'E') adds 'خطأ : ' in the Forms alert; the APEX error notification has no prefix (as the other forms).
    c_msg_manifest_exists CONSTANT VARCHAR2(200) := 'لا يمكن حذف  البواخر طالما أن التابع مانفيست الباخرة موجود';
    -- APEX texts (Forms shows no text / the built-in FRM-40200): to confirm, inventory 15 #3 / #4
    c_msg_update_refused  CONSTANT VARCHAR2(200) := 'لا يمكن تعديل بيانات الناقلة';
    c_msg_update_manifest CONSTANT VARCHAR2(200) := 'لا يمكن تعديل بيانات الناقلة لوجود مانفيست مسجل عليها';

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================

    -- ACTIVITY.ADD_ACTIVITY(18, 15, p_type, :SHIPS.PORT_CD || '!' || :SHIPS.SHIP_CD) of CIC_LIB.pld -> ACTIVITY_DB with
    -- the f345 items for :PARAMETER.P_CURR_PORT_CD / P_USER_ID / P_WS_ID (as IMPR1210 add_activity).
    -- Failure: RAISE FORM_TRIGGER_FAILURE -> FORMS_APX.FORM_TRIGGER_FAILURE(v_msg).
    PROCEDURE add_activity (p_type         IN NUMBER,
                            p_port_cd      IN NUMBER,
                            p_ship_cd      IN NUMBER,
                            p_curr_port_cd IN NUMBER,
                            p_user_id      IN VARCHAR2,
                            p_ws_id        IN VARCHAR2)
    IS
        v_msg VARCHAR2(2000);
    BEGIN
        IF activity_db.add_activity(c_activity_object, c_activity_subject, p_type,
                                    p_port_cd || '!' || p_ship_cd,
                                    p_curr_port_cd, p_user_id, p_ws_id, v_msg) = 0 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(v_msg);
        END IF;
    END add_activity;

    -- WHEN-NEW-RECORD-INSTANCE / CGRI$CHK_SHIPS: a vessel manifest (VSSL_MFSTS, FK VM_SHP_FK) exists for the ship
    FUNCTION manifest_exists (p_port_cd IN NUMBER,
                              p_ship_cd IN NUMBER) RETURN BOOLEAN
    IS
        v_cnt NUMBER;
    BEGIN
        SELECT COUNT(1)
          INTO v_cnt
          FROM dual
         WHERE EXISTS (SELECT 1
                         FROM vssl_mfsts v
                        WHERE v.port_cd = p_port_cd
                          AND v.ship_cd = p_ship_cd);
        RETURN v_cnt > 0;
    END manifest_exists;

    -- CGFK$QRY_SHIPS_SHP_SDP_FK / WHEN-CREATE-RECORD: name of the port (NULL when there is none)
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

    -- CGFK$QRY_SHIPS_SHP_CTRY_FK / NTLY_CTRY_CD.WHEN-VALIDATE-ITEM: Arabic name of the country; p_active_only = the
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
        P_PAGE_PK := FORMS_APX.ROWID_FROM_URL(P_PAGE_PK);   -- URL-safe ROWID of page 110001 -> ROWID
        SELECT COUNT(*)
          INTO v_cnt
          FROM ships s
         WHERE s.ROWID = CHARTOROWID(P0_PAGE_PK_CHECK.P_PAGE_PK);   -- block SHIPS has no WHERE clause
        IF v_cnt = 0 THEN
            P_PAGE_PK := NULL;
        END IF;
    EXCEPTION
        WHEN OTHERS THEN               -- ORA-01410 invalid ROWID ...: not a key of this page
            P_PAGE_PK := NULL;
    END P0_PAGE_PK_CHECK;

    -- =========================================================================
    -- BLOCK SHIPS
    -- =========================================================================

    -- ------------------------------------------------------------------ query
    -- Source: SHIPS.PRE-QUERY + SHIPS.SHIP_STATUS.WHEN-NEW-ITEM-INSTANCE
    -- Original Forms code:
    --   PRE-QUERY: IF :global.Exec_Query_Now = 1 THEN :SHIPS.SHIP_CD := :GLOBAL.SHIP_CD; END IF;
    --   SHIP_STATUS.WHEN-NEW-ITEM-INSTANCE:
    --     SELECT COUNT(*) INTO R_COUNT FROM SHIPS WHERE PORT_CD = :SHIPS.PORT_CD AND SHIP_CD = :SHIPS.SHIP_CD;
    --     IF R_COUNT > 0 THEN :GLOBAL.SHIP_CD := :SHIPS.SHIP_CD;
    --        IF :global.Exec_Query_Now = 1 THEN CLEAR_BLOCK(NO_VALIDATE); EXECUTE_QUERY; END IF;
    --     END IF;
    -- SHIP_CD.WHEN-VALIDATE-ITEM checked the ship in (PORT_CD, SHIP_CD); the query of Forms only filters on SHIP_CD
    -- (a ship with the same code in another port could come first). The APEX query opens the checked ship.
    FUNCTION PRE_QUERY (P_PORT_CD IN NUMBER,
                        P_SHIP_CD IN NUMBER) RETURN VARCHAR2
    IS
        v_rowid VARCHAR2(18);
    BEGIN
        SELECT ROWIDTOCHAR(s.ROWID)
          INTO v_rowid
          FROM ships s
         WHERE s.port_cd = PRE_QUERY.P_PORT_CD
           AND s.ship_cd = PRE_QUERY.P_SHIP_CD;
        RETURN v_rowid;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN NULL;
    END PRE_QUERY;

    -- Source: SHIPS.POST-QUERY
    -- Original Forms code (active part):
    --   IF :global.Exec_Query_Now = 1 THEN :global.Exec_Query_Now := 0; :GLOBAL.PORT_CD := NULL; :GLOBAL.SHIP_CD := NULL; END IF;
    --   SELECT CRTY_ARBC_NAME INTO :CRTY_ARBC_NAME FROM COUNTRIES WHERE CTRY_CD = :NTLY_CTRY_CD;
    --   EXCEPTION WHEN NO_DATA_FOUND THEN NULL;
    --   CGFK$QRY_SHIPS_SHP_SDP_FK(:PORT_NAME, :PORT_CD)  EXCEPTION NO_DATA_FOUND -> PUSH('جمرك غير صحيح', 'E')
    --   CGFK$QRY_SHIPS_SHP_CTRY_FK(:CRTY_ARBC_NAME, :NTLY_CTRY_CD) EXCEPTION -> PUSH('خطأ في رمز دولة الجنسية', 'E')
    -- The globals are the APEX request EXECUTE_QUERY (nothing to reset). The PUSH(.., 'E') messages do not stop the
    -- query (no RAISE_FAILURE): the names stay empty; the FKs SHP_SDP_FK / SHP_CTRY_FK make the rows exist.
    PROCEDURE POST_QUERY (P_PORT_CD        IN     NUMBER,
                          P_NTLY_CTRY_CD   IN     NUMBER,
                          P_PORT_NAME      IN OUT VARCHAR2,
                          P_CRTY_ARBC_NAME IN OUT VARCHAR2)
    IS
    BEGIN
        P_PORT_NAME := port_name(P_PORT_CD);
        P_CRTY_ARBC_NAME := country_name(P_NTLY_CTRY_CD, FALSE);
    END POST_QUERY;

    -- ------------------------------------------------------------------ record
    -- Source: SHIPS.WHEN-CREATE-RECORD
    -- Original Forms code:
    --   :SHIPS.PORT_CD := :PARAMETER.P_CURR_PORT_CD;
    --   set_item_property('port_cd', enabled, property_false);
    --   SELECT PORT_NAME INTO :PORT_NAME FROM SD_PORTS WHERE PORT_CD = :ships.PORT_CD;
    --   EXCEPTION WHEN NO_DATA_FOUND THEN NULL;
    --   :SHIPS.PORT_CD := :PARAMETER.P_CURR_PORT_CD;
    -- APEX-DA: set_item_property ENABLED false -> P1100_PORT_CD is a readonly Text Field (always: column usage SEL INS).
    PROCEDURE WHEN_CREATE_RECORD (P_CURR_PORT_CD IN     NUMBER,
                                  P_PORT_CD      IN OUT NUMBER,
                                  P_PORT_NAME    IN OUT VARCHAR2)
    IS
    BEGIN
        P_PORT_CD := P_CURR_PORT_CD;
        P_PORT_NAME := port_name(P_PORT_CD);
    END WHEN_CREATE_RECORD;

    -- Source: SHIPS.WHEN-NEW-RECORD-INSTANCE
    -- Original Forms code:
    --   SET_BLOCK_PROPERTY('SHIPS', UPDATE_ALLOWED, PROPERTY_TRUE);
    --   SELECT COUNT(1) INTO CNT FROM DUAL
    --    WHERE EXISTS (SELECT 1 FROM VSSL_MFSTS WHERE PORT_CD = :SHIPS.PORT_CD AND SHIP_CD = :SHIPS.SHIP_CD);
    --   IF CNT > 0 THEN SET_BLOCK_PROPERTY('SHIPS', UPDATE_ALLOWED, PROPERTY_FALSE); END IF;
    -- APEX-DA: [Source: SHIPS.WHEN-NEW-RECORD-INSTANCE] -> Read Only condition of the enterable items of SHIPS (spec §4).
    FUNCTION SHIPS_IS_READ_ONLY (P_PORT_CD IN NUMBER,
                                 P_SHIP_CD IN NUMBER) RETURN BOOLEAN
    IS
    BEGIN
        IF P_SHIP_CD IS NULL THEN
            RETURN FALSE;                                       -- new record
        END IF;
        RETURN manifest_exists(P_PORT_CD, P_SHIP_CD);
    END SHIPS_IS_READ_ONLY;

    -- ------------------------------------------------------------------ items
    -- Source: SHIPS.SHIP_CD.WHEN-VALIDATE-ITEM
    -- Original Forms code:
    --   SELECT COUNT(*) INTO X FROM SHIPS WHERE PORT_CD = :SHIPS.PORT_CD AND SHIP_CD = :SHIPS.SHIP_CD;
    --   IF :SHIPS.SHIP_CD IS NOT NULL AND X = 0 THEN
    --      STR.DISPARBMSG(18, 43, 'INFORMATION'); RAISE FORM_TRIGGER_FAILURE; CLEAR_BLOCK;
    --   ELSE
    --      IF :SHIPS.SHIP_CD IS NOT NULL THEN
    --         :global.PORT_CD := :SHIPS.PORT_CD; :global.SHIP_CD := :SHIPS.SHIP_CD; :global.Exec_Query_Now := 1;
    --      END IF;
    --   END IF;
    -- APEX-DA: the globals + Exec_Query_Now = Submit Page EXECUTE_QUERY after the check (process EXECUTE-QUERY).
    -- CLEAR_BLOCK after the RAISE is never reached.
    FUNCTION SHIP_CD_VALIDATION (P_PORT_CD IN NUMBER,
                                 P_SHIP_CD IN NUMBER) RETURN VARCHAR2
    IS
        v_count NUMBER;
    BEGIN
        IF P_SHIP_CD IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(*)
          INTO v_count
          FROM ships s
         WHERE s.port_cd = SHIP_CD_VALIDATION.P_PORT_CD
           AND s.ship_cd = SHIP_CD_VALIDATION.P_SHIP_CD;
        IF v_count = 0 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 43);
        END IF;
        RETURN NULL;
    END SHIP_CD_VALIDATION;

    -- Source: SHIPS.NTLY_CTRY_CD.WHEN-VALIDATE-ITEM (checks)
    -- Original Forms code:
    --   SELECT CRTY_ARBC_NAME INTO :CRTY_ARBC_NAME FROM COUNTRIES WHERE CTRY_CD = :NTLY_CTRY_CD AND CTRY_STATUS = 1;
    --   EXCEPTION WHEN NO_DATA_FOUND THEN STR.DISPARBMSG(1, 80, 'ERROR'); RAISE FORM_TRIGGER_FAILURE;
    --   CGFK$VALDIDATE_FK_OVF: CGFK$CHK_SHIPS_SHP_CTRY_FK(:CRTY_ARBC_NAME, :NTLY_CTRY_CD)
    --      EXCEPTION NO_DATA_FOUND -> PUSH('خطأ في رمز دولة الجنسية', 'E'); RAISE_FAILURE
    --   CGUV$CHK_KEYS_ON_VAL_FLD: CGUV$CHK_SHP_UK(...) -> dropped (never finds a row, inventory 14 #3)
    -- The CGFK check cannot fail after the first one (an active country exists), so only 1-80 is kept.
    FUNCTION NTLY_CTRY_CD_VALIDATION (P_NTLY_CTRY_CD IN NUMBER) RETURN VARCHAR2
    IS
    BEGIN
        IF P_NTLY_CTRY_CD IS NULL THEN
            RETURN NULL;                    -- Required: the item's Value Required check
        END IF;
        IF country_name(P_NTLY_CTRY_CD, TRUE) IS NULL THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(1, 80);
        END IF;
        RETURN NULL;
    END NTLY_CTRY_CD_VALIDATION;

    -- Source: SHIPS.NTLY_CTRY_CD.WHEN-VALIDATE-ITEM (CRTY_ARBC_NAME) - full name NTLY_CTRY_CD_WHEN_VALIDATE_ITEM
    PROCEDURE NTLY_CTRY_CD_VALIDATE_ITEM (P_NTLY_CTRY_CD   IN     NUMBER,
                                          P_CRTY_ARBC_NAME IN OUT VARCHAR2)
    IS
    BEGIN
        FORMS_APX.CHECK_ERROR(NTLY_CTRY_CD_VALIDATION(P_NTLY_CTRY_CD));
        P_CRTY_ARBC_NAME := country_name(P_NTLY_CTRY_CD, TRUE);
    END NTLY_CTRY_CD_VALIDATE_ITEM;

    -- Source: SHIPS.IMO_CD.WHEN-VALIDATE-ITEM
    -- Original Forms code:
    --   IF LENGTH(:IMO_CD) != 7 THEN
    --      STR.DISPALERT(' حقل رقم الباخرة"IMO" يجب ان يتألف من 7 ارقام.. يرجى ادخال الرقم الصحيح ', 'ERROR');
    --      RAISE FORM_TRIGGER_FAILURE;
    --   END IF;
    FUNCTION IMO_CD_VALIDATION (P_IMO_CD IN NUMBER) RETURN VARCHAR2
    IS
    BEGIN
        IF P_IMO_CD IS NOT NULL AND LENGTH(TO_CHAR(P_IMO_CD)) != c_imo_length THEN
            RETURN c_msg_imo_length;
        END IF;
        RETURN NULL;
    END IMO_CD_VALIDATION;

    -- ------------------------------------------------------------------ DML
    -- Source: SHIPS.PRE-INSERT
    -- Original Forms code:
    --   CHECK_IMO;
    --   :VSSL_STD_NAME := STR.STRFORMAT(:SHIPS.VSSL_ARBC_NAME);
    --   SELECT GNRL.GET_SEQUENCE_VALUE(:PARAMETER.P_CURR_PORT_CD, 'SEA_SHIP_CD') INTO :SHIPS.SHIP_CD FROM DUAL;
    --   actv_ret := activity.ADD_ACTIVITY(18, 15, 1, :SHIPS.PORT_CD||'!'||:SHIPS.SHIP_CD);
    --   IF actv_ret = FALSE THEN RAISE form_trigger_failure; END IF;
    -- STR.StrFormat(x) = STR_DB.StrFormat(x, 0) (CIC_LIB.pld, SRCH DEFAULT FALSE; as IMPR1110).
    -- GNRL is a DB package (MISSING SOURCE), called unchanged (ACTIVITY_DB calls it the same way).
    PROCEDURE PRE_INSERT (P_PORT_CD        IN     NUMBER,
                          P_NTLY_CTRY_CD   IN     NUMBER,
                          P_IMO_CD         IN     NUMBER,
                          P_VSSL_ARBC_NAME IN     VARCHAR2,
                          P_CURR_PORT_CD   IN     NUMBER,
                          SSO_APP_USER     IN     VARCHAR2,
                          P_GLOBAL_V_WS_ID IN     VARCHAR2,
                          P_VSSL_STD_NAME  IN OUT VARCHAR2,
                          P_SHIP_CD        IN OUT NUMBER)
    IS
    BEGIN
        CHECK_IMO(P_NTLY_CTRY_CD, P_IMO_CD);
        P_VSSL_STD_NAME := str_db.strformat(P_VSSL_ARBC_NAME, 0);
        P_SHIP_CD := gnrl.get_sequence_value(P_CURR_PORT_CD, c_ship_sequence);
        add_activity(c_activity_insert, P_PORT_CD, P_SHIP_CD, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
    END PRE_INSERT;

    -- Source: SHIPS.PRE-UPDATE
    -- Original Forms code:
    --   IF :PARAMETER.P_SHPG_AGNT_NBR IS NOT NULL THEN RAISE FORM_TRIGGER_FAILURE; END IF;
    --   actv_ret := activity.ADD_ACTIVITY(18, 15, 2, :SHIPS.PORT_CD||'!'||:SHIPS.SHIP_CD);
    --   IF actv_ret = FALSE THEN RAISE form_trigger_failure; END IF;
    --   CHECK_IMO;
    -- The first check is the update rule of WHEN-NEW-RECORD-INSTANCE (block Update Allowed = false) done on the server.
    -- Forms raises without a text: the APEX texts are to confirm (inventory 15 #3 / #4).
    -- SUGGESTION: recompute VSSL_STD_NAME here as in PRE-INSERT (inventory 14 #4); kept as Forms.
    PROCEDURE PRE_UPDATE (P_PORT_CD         IN NUMBER,
                          P_SHIP_CD         IN NUMBER,
                          P_NTLY_CTRY_CD    IN NUMBER,
                          P_IMO_CD          IN NUMBER,
                          P_SHPG_AGNT_NBR   IN VARCHAR2,
                          P_CURR_PORT_CD    IN NUMBER,
                          SSO_APP_USER      IN VARCHAR2,
                          P_GLOBAL_V_WS_ID  IN VARCHAR2)
    IS
    BEGIN
        IF SHIPS_IS_READ_ONLY(P_PORT_CD, P_SHIP_CD) THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_update_manifest);
        END IF;
        IF P_SHPG_AGNT_NBR IS NOT NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_update_refused);
        END IF;
        add_activity(c_activity_update, P_PORT_CD, P_SHIP_CD, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
        CHECK_IMO(P_NTLY_CTRY_CD, P_IMO_CD);
    END PRE_UPDATE;

    -- Source: SHIPS.KEY-DELREC + SHIPS.PRE-DELETE
    -- Original Forms code:
    --   KEY-DELREC: TMPLT.KEY_DELETE_RECORD;   (confirm 'هل أنت متأكد من عملية الحذف', DELETE_RECORD, COMMIT)
    --               CGRI$CHK_SHIPS(TRUE, :SHIPS.PORT_CD, :SHIPS.SHIP_CD);
    --                  -> VSSL_MFSTS row found: PUSH(MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists',
    --                     'البواخر', 'مانفيست الباخرة'), 'E'); RAISE_FAILURE
    --               delete_record; CG$CHK_PACKAGE_FAILURE;
    --   PRE-DELETE: actv_ret := activity.ADD_ACTIVITY(18, 15, 3, :SHIPS.PORT_CD||'!'||:SHIPS.SHIP_CD);
    --               IF actv_ret = FALSE THEN RAISE form_trigger_failure; END IF;
    -- APEX-DA: the confirmation is the f345 page 0 DELETE Confirm action (same text). The manifest check runs before the
    -- delete (in Forms the child row stops it through VM_SHP_FK either way; Text Message VM_SHP_FK, same text).
    PROCEDURE PRE_DELETE (P_PORT_CD        IN NUMBER,
                          P_SHIP_CD        IN NUMBER,
                          P_CURR_PORT_CD   IN NUMBER,
                          SSO_APP_USER     IN VARCHAR2,
                          P_GLOBAL_V_WS_ID IN VARCHAR2)
    IS
    BEGIN
        IF manifest_exists(P_PORT_CD, P_SHIP_CD) THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_manifest_exists);
        END IF;
        add_activity(c_activity_delete, P_PORT_CD, P_SHIP_CD, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
    END PRE_DELETE;

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================
    -- Source: PU CHECK_IMO
    -- Original Forms code:
    --   SELECT COUNT(*) INTO V_CNTRY_EXIST_G15
    --     FROM CTRY_GROUP_HEADERS CGH, CTRY_GROUP_DETAILS CGD
    --    WHERE CGH.CTRY_GRP_NBR = CGD.CTRY_GRP_NBR AND CGH.CTRY_GRP_NBR = 15 AND CGD.CTRY_CD = :SHIPS.NTLY_CTRY_CD;
    --   IF V_CNTRY_EXIST_G15 > 0 AND :SHIPS.IMO_CD IS NULL THEN
    --      STR.DISPALERT('يجب أدخال رقم الباخرة -  '||'IMO', 'ERROR'); RAISE FORM_TRIGGER_FAILURE;
    --   END IF;
    PROCEDURE CHECK_IMO (P_NTLY_CTRY_CD IN NUMBER,
                         P_IMO_CD       IN NUMBER)
    IS
        v_cntry_exist_g15 NUMBER;
    BEGIN
        SELECT COUNT(*)
          INTO v_cntry_exist_g15
          FROM ctry_group_headers cgh, ctry_group_details cgd
         WHERE cgh.ctry_grp_nbr = cgd.ctry_grp_nbr
           AND cgh.ctry_grp_nbr = c_imo_country_group
           AND cgd.ctry_cd = CHECK_IMO.P_NTLY_CTRY_CD;
        IF v_cntry_exist_g15 > 0 AND P_IMO_CD IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_imo_required);
        END IF;
    END CHECK_IMO;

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
    -- APEX-DA: [Source: SHIPS.SHIP_CD.WHEN-VALIDATE-ITEM + PRE-QUERY + SHIP_STATUS.WHEN-NEW-ITEM-INSTANCE]
    --          -> DA "SHIP_CD WHEN-VALIDATE-ITEM" (change, not null): FOS CHECK_ERROR(SHIP_CD_VALIDATION),
    --             then Submit Page EXECUTE_QUERY -> process EXECUTE-QUERY (:P0_PAGE_PK := PRE_QUERY(...)) -> branch.
    -- APEX-DA: [Source: SHIPS.NTLY_CTRY_CD.WHEN-VALIDATE-ITEM] -> DA "NTLY_CTRY_CD WHEN-VALIDATE-ITEM": FOS
    --             NTLY_CTRY_CD_VALIDATE_ITEM (returns CRTY_ARBC_NAME).
    -- APEX-DA: [Source: SHIPS.IMO_CD.WHEN-VALIDATE-ITEM] -> DA "IMO_CD WHEN-VALIDATE-ITEM": FOS CHECK_ERROR(IMO_CD_VALIDATION).
    -- APEX-DA: [Source: SHIPS.NTLY_CTRY_CD.KEY-LISTVAL -> PU LOV_CTR, button NTLY_CTRY_CD2]
    --             -> Popup LOV LOV_COUNTRIES (active countries, as LOV_CTR with STATUS = 1); the button is the Popup LOV button.
    -- APEX-DA: [Source: SHIPS.WHEN-CREATE-RECORD set_item_property('port_cd', enabled, false)] -> P1100_PORT_CD readonly.
    -- APEX-DA: [Source: SHIPS.WHEN-NEW-RECORD-INSTANCE UPDATE_ALLOWED] -> item Read Only conditions
    --             SPSS1100.SHIPS_IS_READ_ONLY(...) (no DA).
    -- APEX-DA: [Source: SHIPS.KEY-DELREC TMPLT.KEY_DELETE_RECORD confirm] -> page 0 DELETE Confirm action (f345).

END SPSS1100;
/
SHOW ERRORS
