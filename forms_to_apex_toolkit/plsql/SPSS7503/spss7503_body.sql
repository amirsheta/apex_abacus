-- =============================================================================
-- Package body: SPSS7503   (matches spss7503_spec.sql - f345 standard)
-- Source form : SPSS7503.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-12-09
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK (the page commits),
--        parameters named after their binds without I_ / IO_ / O_; inside SQL qualified with the member name;
--        identifiers <= 30 bytes; no BOOLEAN in SQL.
-- Layout: CONSTANTS -> PRIVATE HELPERS -> f345 HELPERS -> BLOCK XRAY_CUSTOMS_STATIONS -> VERSION -> UI LOGIC.
-- Status: NOT COMPILED.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS7503
AS
    -- Des$Form_errors.MSGGETTEXT texts (CIC_AMSG, scripts/cic_amsg.py)
    c_msg_no_host         CONSTANT VARCHAR2(200) := 'هذا رمز مبنى الفحص لهدا الجهاز غير موجود';          -- 13 (CS_XR_SYS_INF_FK)
    c_msg_bill_inspcts    CONSTANT VARCHAR2(200) :=
        'لا يمكن حذف  Xray Customs S طالما أن التابع صور عملية فحص البوالص موجود';                 -- 5 (XBI_XCST_FK)
    c_msg_cntnr_inspcts   CONSTANT VARCHAR2(200) :=
        'لا يمكن حذف  Xray Customs Stat طالما أن التابع Xray Cntnr Inspcts موجود';                -- 5 (CINSPS_XCS_FK)
    -- APEX-only text (Forms: PORT_CD Update Allowed = false, FRM-40200) - review at UAT
    c_msg_port_changed    CONSTANT VARCHAR2(200) :=
        'لا يمكن تغيير الجمرك لمحطة محفوظة - اختر رمز مبنى فحص من نفس الجمرك';

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================

    -- the open station (P0_PAGE_PK); NULL row when none
    FUNCTION station_row (p_page_pk IN VARCHAR2) RETURN xray_customs_stations%ROWTYPE
    IS
        v_row xray_customs_stations%ROWTYPE;
    BEGIN
        IF p_page_pk IS NOT NULL THEN
            SELECT xcs.* INTO v_row FROM xray_customs_stations xcs
             WHERE xcs.ROWID = CHARTOROWID(FORMS_APX.ROWID_FROM_URL(p_page_pk));
        END IF;
        RETURN v_row;
    EXCEPTION
        WHEN NO_DATA_FOUND OR VALUE_ERROR OR SYS_INVALID_ROWID THEN
            RETURN v_row;
    END station_row;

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
        P_PAGE_PK := FORMS_APX.ROWID_FROM_URL(P_PAGE_PK);   -- URL-safe ROWID of page 750301 -> ROWID
        SELECT COUNT(*)
          INTO v_cnt
          FROM xray_customs_stations xcs
         WHERE xcs.ROWID = CHARTOROWID(P0_PAGE_PK_CHECK.P_PAGE_PK);   -- the block has no WHERE clause
        IF v_cnt = 0 THEN
            P_PAGE_PK := NULL;
        END IF;
    EXCEPTION
        WHEN OTHERS THEN               -- ORA-01410 invalid ROWID ...: not a key of this page
            P_PAGE_PK := NULL;
    END P0_PAGE_PK_CHECK;

    FUNCTION STATION_PAGE_PK (P_PORT_CD      IN NUMBER,
                              P_XRAY_WS_ID   IN VARCHAR2,
                              P_CSTMS_WS_ID  IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_rowid VARCHAR2(30);
    BEGIN
        SELECT ROWIDTOCHAR(xcs.ROWID)
          INTO v_rowid
          FROM xray_customs_stations xcs
         WHERE xcs.port_cd = STATION_PAGE_PK.P_PORT_CD
           AND xcs.xray_ws_id = STATION_PAGE_PK.P_XRAY_WS_ID
           AND xcs.cstms_ws_id = STATION_PAGE_PK.P_CSTMS_WS_ID;
        RETURN v_rowid;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN NULL;
    END STATION_PAGE_PK;

    -- =========================================================================
    -- BLOCK XRAY_CUSTOMS_STATIONS
    -- =========================================================================
    -- Source: XRAY_BUILDING_HOST.WHEN-VALIDATE-ITEM
    --   IF XRAY_BUILDING_HOST IS NOT NULL AND PORT_CD IS NOT NULL THEN
    --     CGFK$CHK_XRAY_CUSTOMS_STATIONS(:XRAY_BUILDING_HOST, :PORT_CD);   -- SELECT '1' FROM XRAY_SYSTEMS_INFO
    --   EXCEPTION WHEN NO_DATA_FOUND THEN PUSH(MSGGETTEXT(13, ..., 'رمز مبنى الفحص لهدا الجهاز'), 'W' ...)
    -- PORT_CD (Update Allowed = false): a saved station keeps its port (spec D2).
    FUNCTION XRAY_BUILDING_HOST_VALIDATION (P_PAGE_PK             IN VARCHAR2,
                                            P_XRAY_BUILDING_HOST  IN VARCHAR2,
                                            P_PORT_CD             IN NUMBER)
       RETURN VARCHAR2
    IS
        v_cnt NUMBER;
        v_row xray_customs_stations%ROWTYPE := station_row(P_PAGE_PK);
    BEGIN
        IF P_XRAY_BUILDING_HOST IS NULL THEN
            RETURN NULL;                         -- REQUIRED validation reports it
        END IF;
        IF v_row.port_cd IS NOT NULL AND (P_PORT_CD IS NULL OR P_PORT_CD <> v_row.port_cd) THEN
            RETURN c_msg_port_changed;
        END IF;
        SELECT COUNT(*)
          INTO v_cnt
          FROM xray_systems_info xsi
         WHERE xsi.port_cd = XRAY_BUILDING_HOST_VALIDATION.P_PORT_CD
           AND xsi.xray_building_host = XRAY_BUILDING_HOST_VALIDATION.P_XRAY_BUILDING_HOST;
        IF v_cnt = 0 THEN
            RETURN c_msg_no_host;                -- also when PORT_CD is empty (typed host, spec D1)
        END IF;
        RETURN NULL;
    END XRAY_BUILDING_HOST_VALIDATION;

    -- Source: XRAY_CUSTOMS_STATIONS.KEY-DELREC -> PU CGRI$CHK_XRAY_CUSTOMS_STATIONS(TRUE, PORT_CD, XRAY_WS_ID,
    --         CSTMS_WS_ID): XRAY_BILL_INSPCTS (XBI_XCST_FK), then XRAY_CNTNR_INSPCTS (CINSPS_XCS_FK); then DELETE_RECORD.
    --         The Forms cursor of XRAY_CNTNR_INSPCTS reads "<=>" (Designer null-safe equal): here plain "=" (key
    --         columns are NOT NULL).
    PROCEDURE PRE_DELETE (P_PAGE_PK IN VARCHAR2)
    IS
        v_row xray_customs_stations%ROWTYPE := station_row(P_PAGE_PK);
        v_cnt NUMBER;
    BEGIN
        IF v_row.port_cd IS NULL THEN
            RETURN;                              -- nothing open: Process form reports it
        END IF;
        SELECT COUNT(1) INTO v_cnt FROM dual
         WHERE EXISTS (SELECT 1 FROM xray_bill_inspcts xbi
                        WHERE xbi.port_cd = v_row.port_cd AND xbi.xray_ws_id = v_row.xray_ws_id
                          AND xbi.cstms_ws_id = v_row.cstms_ws_id);
        IF v_cnt > 0 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_bill_inspcts);
        END IF;
        SELECT COUNT(1) INTO v_cnt FROM dual
         WHERE EXISTS (SELECT 1 FROM xray_cntnr_inspcts cinsps
                        WHERE cinsps.xray_ws_id = v_row.xray_ws_id AND cinsps.cstms_ws_id = v_row.cstms_ws_id
                          AND cinsps.port_cd = v_row.port_cd);
        IF v_cnt > 0 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_cntnr_inspcts);
        END IF;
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
    -- UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only)
    -- =========================================================================
    -- -- APEX-DA: XRAY_BUILDING_HOST KEY-LISTVAL / XRAY_BUILDING_HOST2 (LOV CGFK$XRAY_CUSTOMS_STATIONS_XRA) -> Popup LOV
    --    LOV_XRAY_BUILDING_HOSTS, PORT_CD = Additional Output (no DA).
    -- -- APEX-DA: XRAY_WS_ID / CSTMS_WS_ID Update Allowed = false -> Read Only :P0_PAGE_PK IS NOT NULL (no DA).
    -- -- APEX-DA: FORM.KEY-DELREC confirm -> page 0 DELETE Confirm action (f345).
END SPSS7503;
/
SHOW ERRORS
