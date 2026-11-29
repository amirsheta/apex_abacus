-- =============================================================================
-- Package body: SPSS1600   (matches spss1600_spec.sql - f345 standard)
-- Source form : SPSS1600.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-11-29   (see the spec history)
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK (APEX commits the page),
--        parameters named after their binds without I_ / IO_ / O_; page items P<page>_X -> P_X;
--        inside SQL every parameter is qualified with its member name; identifiers <= 30 bytes.
-- Common helpers: FORMS_APX (version 004), called as FORMS_APX.<NAME>.
-- Layout (docs/f345_reference_standard.md §10): PRIVATE HELPERS (top, used by the members below)
-- -> f345 HELPERS -> BLOCK BA_BUILDINGS -> BLOCK BA_WAREHOUSES -> VERSION
-- -> UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only).
-- Status: NOT COMPILED.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS1600
AS
    -- ACTIVITY.ADD_ACTIVITY(18, <subject>, <type>, ...): system object 18, subject 17 (building) / 18 (warehouse)
    c_activity_object    CONSTANT NUMBER := 18;
    c_subject_building   CONSTANT NUMBER := 17;     -- BA_BUILDINGS.PRE-INSERT / PRE-UPDATE / PRE-DELETE
    c_subject_warehouse  CONSTANT NUMBER := 18;     -- BA_WAREHOUSES.PRE-INSERT / PRE-UPDATE / PRE-DELETE
    c_activity_insert    CONSTANT NUMBER := 1;
    c_activity_update    CONSTANT NUMBER := 2;
    c_activity_delete    CONSTANT NUMBER := 3;

    -- Forms texts. MSGGETTEXT(n, ...) = CIC_AMSG mess_list n with the parameters in the %s places (scripts/cic_amsg.py);
    -- two spaces after حذف as in the library.
    -- CGRI$CHK_BA_BUILDINGS: MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists', 'BA_BUILDINGS','BA_WAREHOUSES')
    c_msg_warehouses_exist CONSTANT VARCHAR2(200) := 'لا يمكن حذف  BA_BUILDINGS طالما أن التابع BA_WAREHOUSES موجود';
    -- CGRI$CHK_BA_WAREHOUSES: MSGGETTEXT(5, ..., 'BA_WAREHOUSES','BA_OWNERSHIPS')
    c_msg_ownerships_exist CONSTANT VARCHAR2(200) := 'لا يمكن حذف  BA_WAREHOUSES طالما أن التابع BA_OWNERSHIPS موجود';
    -- WHSE_CD.WHEN-VALIDATE-ITEM: MSGGETTEXT(6, 'Row exists already with same <p1>', 'الرمز,رمز الجمرك للمستورد')
    c_msg_warehouse_exists CONSTANT VARCHAR2(200) := 'يوجد سجل بنفس القيمه الرمز,رمز الجمرك للمستورد';
    -- IMPR_NBR.WHEN-VALIDATE-ITEM (CGFK$VALDIDATE_FK_OVF) and BA_WAREHOUSES.ON-ERROR BW_IMP_FK
    c_msg_no_importer      CONSTANT VARCHAR2(200) := 'لا يوجد مستورد بهذا الرقم';

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================

    -- ACTIVITY.ADD_ACTIVITY(18, p_subject, p_type, p_key) of CIC_LIB.pld -> ACTIVITY_DB with the f345 items for
    -- :PARAMETER.P_CURR_PORT_CD / P_USER_ID / P_WS_ID (as SPSS1100 add_activity).
    -- Failure: RAISE FORM_TRIGGER_FAILURE -> FORMS_APX.FORM_TRIGGER_FAILURE(v_msg).
    PROCEDURE add_activity (p_subject      IN NUMBER,
                            p_type         IN NUMBER,
                            p_key          IN VARCHAR2,
                            p_curr_port_cd IN NUMBER,
                            p_user_id      IN VARCHAR2,
                            p_ws_id        IN VARCHAR2)
    IS
        v_msg VARCHAR2(2000);
    BEGIN
        IF activity_db.add_activity(c_activity_object, p_subject, p_type, p_key,
                                    p_curr_port_cd, p_user_id, p_ws_id, v_msg) = 0 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(v_msg);
        END IF;
    END add_activity;

    -- CGFK$QRY_BA_BUILDINGS_BB_SDP_F / WHEN-CREATE-RECORD: name of the port (NULL when there is none)
    FUNCTION port_name (p_port_cd IN NUMBER) RETURN VARCHAR2
    IS
        v_name sd_ports.port_name%TYPE;
    BEGIN
        SELECT l_sdp.port_name
          INTO v_name
          FROM sd_ports l_sdp
         WHERE l_sdp.port_cd = p_port_cd;
        RETURN v_name;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN NULL;
    END port_name;

    -- CGFK$CHK_BA_WAREHOUSES_BW_IMP_: Arabic name of the importer of the port (NULL when there is none)
    FUNCTION importer_name (p_port_cd  IN NUMBER,
                            p_impr_nbr IN NUMBER) RETURN VARCHAR2
    IS
        v_name importers.arbc_impr_name%TYPE;
    BEGIN
        SELECT l_imp.arbc_impr_name
          INTO v_name
          FROM importers l_imp
         WHERE l_imp.impr_nbr = p_impr_nbr
           AND l_imp.port_cd = p_port_cd;
        RETURN v_name;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN NULL;
    END importer_name;

    -- CGRI$CHK_BA_BUILDINGS cursor: a warehouse of the building exists (FK BW_BB_FK)
    FUNCTION warehouses_exist (p_port_cd IN NUMBER,
                               p_bldg_cd IN VARCHAR2) RETURN BOOLEAN
    IS
        v_cnt NUMBER;
    BEGIN
        SELECT COUNT(1)
          INTO v_cnt
          FROM dual
         WHERE EXISTS (SELECT 1
                         FROM ba_warehouses bw
                        WHERE bw.bldg_cd = p_bldg_cd
                          AND bw.port_cd = p_port_cd);
        RETURN v_cnt > 0;
    END warehouses_exist;

    -- CGRI$CHK_BA_WAREHOUSES cursor: an ownership of the warehouse exists (BA_OWNERSHIPS, FK BOW_BW_FK)
    FUNCTION ownerships_exist (p_port_cd IN NUMBER,
                               p_whse_cd IN VARCHAR2) RETURN BOOLEAN
    IS
        v_cnt NUMBER;
    BEGIN
        SELECT COUNT(1)
          INTO v_cnt
          FROM dual
         WHERE EXISTS (SELECT 1
                         FROM ba_ownerships bow
                        WHERE bow.whse_cd = p_whse_cd
                          AND bow.port_cd = p_port_cd);
        RETURN v_cnt > 0;
    END ownerships_exist;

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
        P_PAGE_PK := FORMS_APX.ROWID_FROM_URL(P_PAGE_PK);   -- URL-safe ROWID of page 160001 -> ROWID
        SELECT COUNT(*)
          INTO v_cnt
          FROM ba_buildings bb
         WHERE bb.ROWID = CHARTOROWID(P0_PAGE_PK_CHECK.P_PAGE_PK);   -- block BA_BUILDINGS has no WHERE clause
        IF v_cnt = 0 THEN
            P_PAGE_PK := NULL;
        END IF;
    EXCEPTION
        WHEN OTHERS THEN               -- ORA-01410 invalid ROWID ...: not a key of this page
            P_PAGE_PK := NULL;
    END P0_PAGE_PK_CHECK;

    -- =========================================================================
    -- BLOCK BA_BUILDINGS
    -- =========================================================================

    -- ------------------------------------------------------------------ query
    -- Source: BA_BUILDINGS.PRE-QUERY + BLDG_NAME.WHEN-NEW-ITEM-INSTANCE
    -- Original Forms code:
    --   PRE-QUERY: IF :global.Exec_Query_Now = 1 THEN
    --                 :BA_BUILDINGS.PORT_CD := :GLOBAL.PORT_CD; :BA_BUILDINGS.BLDG_CD := :GLOBAL.BLDG_CD; END IF;
    --              CGFK$DEFAULT_WHERE: L_SDP_PORT_NAME criteria -> PORT_CD IN (SELECT PORT_CD FROM SD_PORTS WHERE ...)
    --   BLDG_NAME.WHEN-NEW-ITEM-INSTANCE: IF :global.Exec_Query_Now = 1 THEN CLEAR_BLOCK(NO_VALIDATE); EXECUTE_QUERY;
    -- The query by port name of Enter-Query is the search page 160001 (search text over every column).
    FUNCTION PRE_QUERY (P_PORT_CD IN NUMBER,
                        P_BLDG_CD IN VARCHAR2) RETURN VARCHAR2
    IS
        v_rowid VARCHAR2(18);
    BEGIN
        SELECT ROWIDTOCHAR(bb.ROWID)
          INTO v_rowid
          FROM ba_buildings bb
         WHERE bb.port_cd = PRE_QUERY.P_PORT_CD
           AND bb.bldg_cd = PRE_QUERY.P_BLDG_CD;
        RETURN v_rowid;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN NULL;
    END PRE_QUERY;

    -- Source: BA_BUILDINGS.POST-QUERY
    -- Original Forms code (active part):
    --   IF :global.Exec_Query_Now = 1 THEN :global.Exec_Query_Now := 0; :GLOBAL.PORT_CD := NULL; :GLOBAL.BLDG_CD := NULL; END IF;
    --   CGFK$QRY_BA_BUILDINGS_BB_SDP_F(:L_SDP_PORT_NAME, :PORT_CD)  EXCEPTION NO_DATA_FOUND -> PUSH('رمز الجمرك غير صحيح', 'E')
    --   CGFK$RESET_BLOCK_WHERE_CLAUSE (block DEFAULT_WHERE back to the design value)
    -- The globals are the APEX request EXECUTE_QUERY (nothing to reset). The PUSH(.., 'E') does not stop the query
    -- (no RAISE_FAILURE): the name stays empty.
    PROCEDURE POST_QUERY (P_PORT_CD         IN     NUMBER,
                          P_L_SDP_PORT_NAME IN OUT VARCHAR2)
    IS
    BEGIN
        P_L_SDP_PORT_NAME := port_name(P_PORT_CD);
    END POST_QUERY;

    -- ------------------------------------------------------------------ record
    -- Source: BA_BUILDINGS.WHEN-CREATE-RECORD
    -- Original Forms code:
    --   :BA_BUILDINGS.PORT_CD := :PARAMETER.P_CURR_PORT_CD;
    --   set_item_property('BA_BUILDINGS.port_cd', enabled, property_false);
    --   SELECT PORT_NAME INTO :L_SDP_PORT_NAME FROM SD_PORTS WHERE PORT_CD = :BA_BUILDINGS.PORT_CD;
    --   EXCEPTION WHEN NO_DATA_FOUND THEN NULL;
    --   :BA_BUILDINGS.PORT_CD := :PARAMETER.P_CURR_PORT_CD;
    -- APEX-DA: set_item_property ENABLED false -> P1600_PORT_CD is a readonly Text Field (column usage SEL INS).
    PROCEDURE WHEN_CREATE_RECORD (P_CURR_PORT_CD    IN     NUMBER,
                                  P_PORT_CD         IN OUT NUMBER,
                                  P_L_SDP_PORT_NAME IN OUT VARCHAR2)
    IS
    BEGIN
        P_PORT_CD := P_CURR_PORT_CD;
        P_L_SDP_PORT_NAME := port_name(P_PORT_CD);
    END WHEN_CREATE_RECORD;

    -- ------------------------------------------------------------------ items
    -- Source: BA_BUILDINGS.BLDG_CD.WHEN-VALIDATE-ITEM + BA_BUILDINGS.BLDG_NAME.WHEN-NEW-ITEM-INSTANCE
    -- Original Forms code:
    --   BLDG_CD.WHEN-VALIDATE-ITEM:
    --     IF :BA_BUILDINGS.BLDG_CD IS NOT NULL THEN
    --        :global.PORT_CD := :BA_BUILDINGS.PORT_CD; :global.BLDG_CD := :BA_BUILDINGS.BLDG_CD; :global.Exec_Query_Now := 1;
    --     END IF;
    --   BLDG_NAME.WHEN-NEW-ITEM-INSTANCE:
    --     SELECT COUNT(*) INTO R_COUNT FROM BA_BUILDINGS WHERE PORT_CD = :PORT_CD AND BLDG_CD = :BLDG_CD;
    --     IF R_COUNT > 0 THEN :GLOBAL.SHIP_CD := :BLDG_CD;
    --        IF :global.Exec_Query_Now = 1 THEN CLEAR_BLOCK(NO_VALIDATE); EXECUTE_QUERY; END IF;
    --     ELSIF R_COUNT = 0 THEN NULL; END IF;
    -- APEX-DA: an existing building -> 'Y' -> Submit Page EXECUTE_QUERY (process EXECUTE-QUERY); a new code -> 'N',
    --          the clerk goes on entering the new building. :GLOBAL.SHIP_CD (copied from SPSS1100) is not read: dropped.
    PROCEDURE BLDG_CD_WHEN_VALIDATE_ITEM (P_PORT_CD     IN     NUMBER,
                                          P_BLDG_CD     IN     VARCHAR2,
                                          P_BLDG_EXISTS IN OUT VARCHAR2)
    IS
    BEGIN
        P_BLDG_EXISTS := 'N';
        IF P_BLDG_CD IS NOT NULL AND PRE_QUERY(P_PORT_CD, P_BLDG_CD) IS NOT NULL THEN
            P_BLDG_EXISTS := 'Y';
        END IF;
    END BLDG_CD_WHEN_VALIDATE_ITEM;

    -- ------------------------------------------------------------------ DML
    -- Source: BA_BUILDINGS.PRE-INSERT
    -- Original Forms code:
    --   actv_ret := activity.ADD_ACTIVITY(18, 17, 1, :BA_BUILDINGS.PORT_CD||'!'||:BA_BUILDINGS.BLDG_CD);
    --   IF actv_ret = FALSE THEN RAISE form_trigger_failure; END IF;
    PROCEDURE PRE_INSERT (P_PORT_CD        IN NUMBER,
                          P_BLDG_CD        IN VARCHAR2,
                          P_CURR_PORT_CD   IN NUMBER,
                          SSO_APP_USER     IN VARCHAR2,
                          P_GLOBAL_V_WS_ID IN VARCHAR2)
    IS
    BEGIN
        add_activity(c_subject_building, c_activity_insert, P_PORT_CD || '!' || P_BLDG_CD,
                     P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
    END PRE_INSERT;

    -- Source: BA_BUILDINGS.PRE-UPDATE
    -- Original Forms code:
    --   actv_ret := activity.ADD_ACTIVITY(18, 17, 2, :BA_BUILDINGS.PORT_CD||'!'||:BA_BUILDINGS.BLDG_CD);
    --   IF actv_ret = FALSE THEN RAISE form_trigger_failure; END IF;
    -- Forms posts (and fires PRE-UPDATE for) a changed record only; the page saves the master on every SAVE, so the
    -- activity is written only when an updatable column (BLDG_NAME, BLDG_RMRKS) differs from the stored row.
    PROCEDURE PRE_UPDATE (P_PORT_CD        IN NUMBER,
                          P_BLDG_CD        IN VARCHAR2,
                          P_BLDG_NAME      IN VARCHAR2,
                          P_BLDG_RMRKS     IN VARCHAR2,
                          P_CURR_PORT_CD   IN NUMBER,
                          SSO_APP_USER     IN VARCHAR2,
                          P_GLOBAL_V_WS_ID IN VARCHAR2)
    IS
        v_changed NUMBER;
    BEGIN
        SELECT COUNT(*)
          INTO v_changed
          FROM ba_buildings bb
         WHERE bb.port_cd = PRE_UPDATE.P_PORT_CD
           AND bb.bldg_cd = PRE_UPDATE.P_BLDG_CD
           AND (   DECODE(bb.bldg_name, PRE_UPDATE.P_BLDG_NAME, 0, 1) = 1
                OR DECODE(bb.bldg_rmrks, PRE_UPDATE.P_BLDG_RMRKS, 0, 1) = 1);
        IF v_changed > 0 THEN
            add_activity(c_subject_building, c_activity_update, P_PORT_CD || '!' || P_BLDG_CD,
                         P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
        END IF;
    END PRE_UPDATE;

    -- Source: BA_BUILDINGS.KEY-DELREC + PU CGRI$CHK_BA_BUILDINGS + BA_BUILDINGS.PRE-DELETE
    -- Original Forms code:
    --   KEY-DELREC: CGRI$CHK_BA_BUILDINGS(TRUE, :BA_BUILDINGS.BLDG_CD, :BA_BUILDINGS.PORT_CD);
    --                  -> BA_WAREHOUSES row found: PUSH(MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists',
    --                     'BA_BUILDINGS','BA_WAREHOUSES'), 'E'); RAISE_FAILURE
    --               TMPLT.KEY_DELETE_RECORD;   (confirm 'هل أنت متأكد من عملية الحذف', DELETE_RECORD, COMMIT)
    --   PRE-DELETE: actv_ret := activity.ADD_ACTIVITY(18, 17, 3, :BA_BUILDINGS.PORT_CD||'!'||:BA_BUILDINGS.BLDG_CD);
    --               IF actv_ret = FALSE THEN RAISE form_trigger_failure; END IF;
    -- APEX-DA: the confirmation is the f345 page 0 DELETE Confirm action (same text).
    PROCEDURE PRE_DELETE (P_PORT_CD        IN NUMBER,
                          P_BLDG_CD        IN VARCHAR2,
                          P_CURR_PORT_CD   IN NUMBER,
                          SSO_APP_USER     IN VARCHAR2,
                          P_GLOBAL_V_WS_ID IN VARCHAR2)
    IS
    BEGIN
        IF warehouses_exist(P_PORT_CD, P_BLDG_CD) THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_warehouses_exist);
        END IF;
        add_activity(c_subject_building, c_activity_delete, P_PORT_CD || '!' || P_BLDG_CD,
                     P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
    END PRE_DELETE;

    -- =========================================================================
    -- BLOCK BA_WAREHOUSES  (detail)
    -- =========================================================================

    -- ------------------------------------------------------------------ items
    -- Source: BA_WAREHOUSES.WHSE_CD.WHEN-VALIDATE-ITEM + PU CGUV$CHK_BW_PK
    -- Original Forms code:
    --   IF WHSE_CD IS NOT NULL OR PORT_CD IS NOT NULL THEN
    --      CGUV$CHK_BW_PK(:PORT_CD, :WHSE_CD);   -- SELECT '1' FROM BA_WAREHOUSES WHERE WHSE_CD = P_WHSE_CD AND PORT_CD = P_PORT_CD
    --      PUSH(MSGGETTEXT(6, 'Row exists already with same <p1>', 'الرمز,رمز الجمرك للمستورد'), 'E'); RAISE_FAILURE;
    --      EXCEPTION WHEN NO_DATA_FOUND THEN NULL;
    --   ELSE PUSH(MSGGETTEXT(78, '<p1> must be entered', 'الرمز'), 'E'); RAISE_FAILURE;
    -- The ELSE branch cannot run (PORT_CD comes from the building); WHSE_CD is Required in the grid.
    -- The warehouse code is unique in the port (key BW_PK = PORT_CD, WHSE_CD), not only in the building.
    FUNCTION WHSE_CD_VALIDATION (PORT_CD IN NUMBER,
                                 WHSE_CD IN VARCHAR2) RETURN VARCHAR2
    IS
        v_cnt NUMBER;
    BEGIN
        IF WHSE_CD IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(1)
          INTO v_cnt
          FROM dual
         WHERE EXISTS (SELECT 1
                         FROM ba_warehouses bw
                        WHERE bw.whse_cd = WHSE_CD_VALIDATION.WHSE_CD
                          AND bw.port_cd = WHSE_CD_VALIDATION.PORT_CD);
        IF v_cnt > 0 THEN
            RETURN c_msg_warehouse_exists;
        END IF;
        RETURN NULL;
    END WHSE_CD_VALIDATION;

    -- Source: BA_WAREHOUSES.IMPR_NBR.WHEN-VALIDATE-ITEM (CGFK$VALDIDATE_FK_OVF) + PU CGFK$CHK_BA_WAREHOUSES_BW_IMP_
    -- Original Forms code:
    --   IF IMPR_NBR IS NOT NULL AND PORT_CD IS NOT NULL THEN
    --      CGFK$CHK_BA_WAREHOUSES_BW_IMP_(:L_IMP_ARBC_IMPR_NAME2, :PORT_CD, :IMPR_NBR);
    --      EXCEPTION WHEN NO_DATA_FOUND THEN PUSH('لا يوجد مستورد بهذا الرقم', 'W');
    -- Forms only warns ('W', no RAISE_FAILURE); the save is then refused by FK BW_IMP_FK with the same text
    -- (BA_WAREHOUSES.ON-ERROR). APEX: the DA shows the text at once, the row validation refuses the save before the DML.
    FUNCTION IMPR_NBR_VALIDATION (PORT_CD  IN NUMBER,
                                  IMPR_NBR IN NUMBER) RETURN VARCHAR2
    IS
    BEGIN
        IF IMPR_NBR IS NULL OR PORT_CD IS NULL THEN
            RETURN NULL;
        END IF;
        IF importer_name(PORT_CD, IMPR_NBR) IS NULL THEN
            RETURN c_msg_no_importer;
        END IF;
        RETURN NULL;
    END IMPR_NBR_VALIDATION;

    -- Source: BA_WAREHOUSES.IMPR_NBR.WHEN-VALIDATE-ITEM (CGFK$WVI_CLR_DEPS_OVF + CGFK$VALDIDATE_FK_OVF name part)
    -- Original Forms code:
    --   IF IMPR_NBR IS NULL AND PORT_CD IS NULL THEN ... CGSF$CLRLU_BA_WAREHOUSES_BW_IM;  (clears IMPR_NBR, the name)
    --   CGFK$CHK_BA_WAREHOUSES_BW_IMP_(:L_IMP_ARBC_IMPR_NAME2, ...)  -> the importer's ARBC_IMPR_NAME
    -- An empty IMPR_NBR clears the name (the Forms clear runs only when PORT_CD is empty too, which never happens; the
    -- name of a removed importer would stay on the screen there).
    PROCEDURE IMPR_NBR_WHEN_VALIDATE_ITEM (PORT_CD               IN     NUMBER,
                                           IMPR_NBR              IN     NUMBER,
                                           L_IMP_ARBC_IMPR_NAME2 IN OUT VARCHAR2)
    IS
    BEGIN
        L_IMP_ARBC_IMPR_NAME2 := importer_name(PORT_CD, IMPR_NBR);
    END IMPR_NBR_WHEN_VALIDATE_ITEM;

    -- ------------------------------------------------------------------ DML
    -- Source: BA_WAREHOUSES.PRE-INSERT + PU CGSP$DERIVE_BA_WAREHOUSES_WHSE
    -- Original Forms code:
    --   actv_ret := activity.ADD_ACTIVITY(18, 18, 1, :BA_WAREHOUSES.PORT_CD||'!'||:BA_WAREHOUSES.WHSE_CD);
    --   IF actv_ret = FALSE THEN RAISE form_trigger_failure; END IF;
    --   CGFK$CLR_FK_ON_INS: IF IMPR_NBR IS NULL AND PORT_CD IS NULL THEN CGSF$CLRLU_...; (never: PORT_CD is set)
    --   CGSP$DERIVE_SEQ: SELECT nvl(max(WHSE_NBR),0) + 1 INTO :WHSE_NBR FROM BA_WAREHOUSES
    --                     WHERE nvl(BLDG_CD, '1') = nvl(P_BLDG_CD, '1') AND nvl(PORT_CD, 1) = nvl(P_PORT_CD, 1);
    PROCEDURE BA_WAREHOUSES_PRE_INSERT (PORT_CD          IN     NUMBER,
                                        BLDG_CD          IN     VARCHAR2,
                                        WHSE_CD          IN     VARCHAR2,
                                        P_CURR_PORT_CD   IN     NUMBER,
                                        SSO_APP_USER     IN     VARCHAR2,
                                        P_GLOBAL_V_WS_ID IN     VARCHAR2,
                                        WHSE_NBR         IN OUT NUMBER)
    IS
        v_whse_nbr NUMBER;
    BEGIN
        add_activity(c_subject_warehouse, c_activity_insert, PORT_CD || '!' || WHSE_CD,
                     P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
        SELECT NVL(MAX(bw.whse_nbr), 0) + 1
          INTO v_whse_nbr
          FROM ba_warehouses bw
         WHERE NVL(bw.bldg_cd, '1') = NVL(BA_WAREHOUSES_PRE_INSERT.BLDG_CD, '1')
           AND NVL(bw.port_cd, 1) = NVL(BA_WAREHOUSES_PRE_INSERT.PORT_CD, 1);
        WHSE_NBR := v_whse_nbr;
    END BA_WAREHOUSES_PRE_INSERT;

    -- Source: BA_WAREHOUSES.PRE-UPDATE
    -- Original Forms code:
    --   actv_ret := activity.ADD_ACTIVITY(18, 18, 2, :BA_WAREHOUSES.PORT_CD||'!'||:BA_WAREHOUSES.WHSE_CD);
    --   IF actv_ret = FALSE THEN RAISE form_trigger_failure; END IF;
    --   CGFK$CLR_FK_ON_UPD: never runs (PORT_CD is set)
    PROCEDURE BA_WAREHOUSES_PRE_UPDATE (PORT_CD          IN NUMBER,
                                        WHSE_CD          IN VARCHAR2,
                                        P_CURR_PORT_CD   IN NUMBER,
                                        SSO_APP_USER     IN VARCHAR2,
                                        P_GLOBAL_V_WS_ID IN VARCHAR2)
    IS
    BEGIN
        add_activity(c_subject_warehouse, c_activity_update, PORT_CD || '!' || WHSE_CD,
                     P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
    END BA_WAREHOUSES_PRE_UPDATE;

    -- Source: BA_WAREHOUSES.KEY-DELREC + PU CGRI$CHK_BA_WAREHOUSES + BA_WAREHOUSES.PRE-DELETE
    -- Original Forms code:
    --   KEY-DELREC: CGRI$CHK_BA_WAREHOUSES(TRUE, :WHSE_CD, :PORT_CD);
    --                  -> BA_OWNERSHIPS row found: PUSH(MSGGETTEXT(5, ..., 'BA_WAREHOUSES','BA_OWNERSHIPS'), 'E'); RAISE_FAILURE
    --               TMPLT.KEY_DELETE_RECORD;
    --   PRE-DELETE: actv_ret := activity.ADD_ACTIVITY(18, 18, 3, :PORT_CD||'!'||:WHSE_CD); ...
    -- APEX: the grid row is deleted in the browser; the check runs when the grid is saved.
    PROCEDURE BA_WAREHOUSES_PRE_DELETE (PORT_CD          IN NUMBER,
                                        WHSE_CD          IN VARCHAR2,
                                        P_CURR_PORT_CD   IN NUMBER,
                                        SSO_APP_USER     IN VARCHAR2,
                                        P_GLOBAL_V_WS_ID IN VARCHAR2)
    IS
    BEGIN
        IF ownerships_exist(PORT_CD, WHSE_CD) THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_ownerships_exist);
        END IF;
        add_activity(c_subject_warehouse, c_activity_delete, PORT_CD || '!' || WHSE_CD,
                     P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
    END BA_WAREHOUSES_PRE_DELETE;

    -- Source: block BA_WAREHOUSES row DML (Forms: PRE-<op> trigger, then INSERT / UPDATE / DELETE of the base table).
    -- Column usage: WHSE_CD SEL INS, PORT_CD SEL INS, WHSE_NBR set by PRE-INSERT; BLDG_CD (SEL INS UPD) is the
    -- master key copied from the building and never changes on the page, so the UPDATE writes WHSE_NAME, IMPR_NBR,
    -- WHSE_RMRKS only.
    PROCEDURE BA_WAREHOUSES_SAVE_ROW (APEX$ROW_STATUS  IN     VARCHAR2,
                                      ROW_ID           IN OUT VARCHAR2,
                                      PORT_CD          IN     NUMBER,
                                      BLDG_CD          IN     VARCHAR2,
                                      WHSE_CD          IN     VARCHAR2,
                                      WHSE_NAME        IN     VARCHAR2,
                                      IMPR_NBR         IN     NUMBER,
                                      WHSE_RMRKS       IN     VARCHAR2,
                                      P_CURR_PORT_CD   IN     NUMBER,
                                      SSO_APP_USER     IN     VARCHAR2,
                                      P_GLOBAL_V_WS_ID IN     VARCHAR2,
                                      WHSE_NBR         IN OUT NUMBER)
    IS
        v_rowid ROWID;
    BEGIN
        IF APEX$ROW_STATUS = 'C' THEN
            BA_WAREHOUSES_PRE_INSERT(PORT_CD, BLDG_CD, WHSE_CD, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID, WHSE_NBR);
            INSERT INTO ba_warehouses (whse_cd, whse_name, whse_nbr, impr_nbr, whse_rmrks, bldg_cd, port_cd)
            VALUES (BA_WAREHOUSES_SAVE_ROW.WHSE_CD, BA_WAREHOUSES_SAVE_ROW.WHSE_NAME, BA_WAREHOUSES_SAVE_ROW.WHSE_NBR,
                    BA_WAREHOUSES_SAVE_ROW.IMPR_NBR, BA_WAREHOUSES_SAVE_ROW.WHSE_RMRKS, BA_WAREHOUSES_SAVE_ROW.BLDG_CD,
                    BA_WAREHOUSES_SAVE_ROW.PORT_CD)
            RETURNING ROWID INTO v_rowid;
            ROW_ID := ROWIDTOCHAR(v_rowid);
        ELSIF APEX$ROW_STATUS = 'U' THEN
            BA_WAREHOUSES_PRE_UPDATE(PORT_CD, WHSE_CD, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
            UPDATE ba_warehouses bw
               SET bw.whse_name  = BA_WAREHOUSES_SAVE_ROW.WHSE_NAME,
                   bw.impr_nbr   = BA_WAREHOUSES_SAVE_ROW.IMPR_NBR,
                   bw.whse_rmrks = BA_WAREHOUSES_SAVE_ROW.WHSE_RMRKS
             WHERE bw.ROWID = CHARTOROWID(BA_WAREHOUSES_SAVE_ROW.ROW_ID);
        ELSIF APEX$ROW_STATUS = 'D' THEN
            BA_WAREHOUSES_PRE_DELETE(PORT_CD, WHSE_CD, P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
            DELETE FROM ba_warehouses bw
             WHERE bw.ROWID = CHARTOROWID(BA_WAREHOUSES_SAVE_ROW.ROW_ID);
        END IF;
    END BA_WAREHOUSES_SAVE_ROW;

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
    -- APEX-DA: [Source: BA_BUILDINGS.BLDG_CD.WHEN-VALIDATE-ITEM + BLDG_NAME.WHEN-NEW-ITEM-INSTANCE + PRE-QUERY]
    --          -> DA "BLDG_CD WHEN-VALIDATE-ITEM" (change, not null): FOS BLDG_CD_WHEN_VALIDATE_ITEM (returns
    --             P1600_BLDG_EXISTS), then Submit Page EXECUTE_QUERY when P1600_BLDG_EXISTS = 'Y'
    --             -> process EXECUTE-QUERY (:P0_PAGE_PK := PRE_QUERY(...)) -> branch to the page.
    -- APEX-DA: [Source: BA_BUILDINGS.WHEN-CREATE-RECORD set_item_property('port_cd', enabled, false)] -> readonly P1600_PORT_CD.
    -- APEX-DA: [Source: BA_BUILDINGS.BLDG_CD Update Allowed = false] -> Read Only condition :P0_PAGE_PK IS NOT NULL.
    -- APEX-DA: [Source: BA_WAREHOUSES.WHSE_CD.WHEN-VALIDATE-ITEM] -> DA "BA_WAREHOUSES WHSE_CD WHEN-VALIDATE-ITEM":
    --             FOS CHECK_ERROR(WHSE_CD_VALIDATION); WHSE_CD read only on stored rows (Update Allowed = false).
    -- APEX-DA: [Source: BA_WAREHOUSES.IMPR_NBR.WHEN-VALIDATE-ITEM, KEY-LISTVAL / LOV_BUT -> PU LOV_IMPR]
    --             -> Popup LOV column IMPR_NBR (LOV_IMPR) + DA "BA_WAREHOUSES IMPR_NBR WHEN-VALIDATE-ITEM": FOS
    --             IMPR_NBR_WHEN_VALIDATE_ITEM (returns L_IMP_ARBC_IMPR_NAME2), FOS CHECK_ERROR(IMPR_NBR_VALIDATION).
    -- APEX-DA: [Source: KEY-DELREC TMPLT.KEY_DELETE_RECORD confirm] -> page 0 DELETE Confirm action (f345); grid rows:
    --             the IG row Delete action, saved with SAVE.

END SPSS1600;
/
SHOW ERRORS
