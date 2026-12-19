-- =============================================================================
-- Package body: SPSS8700   (matches spss8700_spec.sql - f345 standard)
-- Source form : SPSS8700.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 002
-- Author      : Claude Code     Created: 2026-12-16   (see the spec history)
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK, no V('...'),
--        parameters named after their binds without I_ / IO_ / O_; inside SQL every parameter is qualified with its
--        member name; identifiers <= 30 bytes. Common helpers: FORMS_APX.
-- Status: NOT COMPILED.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8700
AS
    c_all_ports         CONSTANT VARCHAR2(2)   := '99';   -- P_CURR_PORT_CD 99 = head office
    c_port_jeddah_north CONSTANT VARCHAR2(2)   := '34';   -- WHEN-NEW-RECORD-INSTANCE: port 34 works as port 30
    c_port_jeddah       CONSTANT VARCHAR2(2)   := '30';
    c_msg_port          CONSTANT VARCHAR2(100) := 'رمز الجمرك';
    c_msg_mfst_type     CONSTANT VARCHAR2(100) := 'نوع المانفيست';

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================
    FUNCTION page_value (p_value IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        RETURN TRIM(p_value);   -- LOV value: text, never TO_NUMBER
    END page_value;

    -- =========================================================================
    -- FUNCTIONS (side menu)
    -- =========================================================================
    FUNCTION ADJ_FUNS (P_CURRENT_TAB IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        RETURN CASE UPPER(P_CURRENT_TAB)
                   WHEN 'VSSL_BLS' THEN 'DSP_BL_CNTNRS'
                   WHEN 'VSSL_CNTNRS' THEN 'DSP_CNTNR_BLS'
               END;                                      -- other tabs: both disabled (Forms DISABLE_FUN x 2)
    END ADJ_FUNS;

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
    -- FORM LEVEL
    -- =========================================================================
    -- Source: SEARCH_PERIOD.WHEN-NEW-RECORD-INSTANCE
    PROCEDURE WHEN_NEW_RECORD_INSTANCE (P_PORT_CD        IN OUT VARCHAR2,
                                        P_PORT_NAME      IN OUT VARCHAR2,
                                        P_CURR_PORT_CD   IN     VARCHAR2)
    IS
        v_curr_port_cd VARCHAR2(100) := page_value(P_CURR_PORT_CD);
    BEGIN
        IF NVL(v_curr_port_cd, c_all_ports) = c_all_ports OR P_PORT_CD IS NOT NULL THEN
            RETURN;   -- head office: the user enters the port (GO_ITEM PORT_CD)
        END IF;
        P_PORT_CD := CASE WHEN v_curr_port_cd = c_port_jeddah_north THEN c_port_jeddah ELSE v_curr_port_cd END;
        SELECT p.port_name
          INTO WHEN_NEW_RECORD_INSTANCE.P_PORT_NAME
          FROM sd_ports p
         WHERE p.port_cd = WHEN_NEW_RECORD_INSTANCE.P_PORT_CD;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            P_PORT_NAME := NULL;   -- SUGGESTION: Forms stopped with ORA-01403 on an unknown port
    END WHEN_NEW_RECORD_INSTANCE;

    FUNCTION STORAGE_TABS_VISIBLE (P_CURR_PORT_CD IN VARCHAR2)
       RETURN BOOLEAN
    IS
    BEGIN
        RETURN NVL(page_value(P_CURR_PORT_CD), c_all_ports) <> c_port_jeddah_north;
    END STORAGE_TABS_VISIBLE;

    -- =========================================================================
    -- BLOCK SEARCH_PERIOD
    -- =========================================================================
    -- Source: PORT_CD / MFST_TYPE Required, PORT_CD.WHEN-VALIDATE-ITEM (DISPARBMSG 18/200), PERIOD_*.WHEN-VALIDATE-ITEM
    PROCEDURE SEARCH_CHECK (P_PORT_CD       IN VARCHAR2,
                            P_MFST_TYPE     IN VARCHAR2,
                            P_PERIOD_STRT   IN VARCHAR2,
                            P_PERIOD_END    IN VARCHAR2)
    IS
        v_count   NUMBER;
        v_port_cd VARCHAR2(100) := page_value(P_PORT_CD);
    BEGIN
        FORMS_APX.CHECK_ERROR(FORMS_APX.REQUIRED_VALIDATION(ITEM_VALUE => P_PORT_CD, ITEM_LABEL => c_msg_port));
        FORMS_APX.CHECK_ERROR(FORMS_APX.REQUIRED_VALIDATION(ITEM_VALUE => P_MFST_TYPE, ITEM_LABEL => c_msg_mfst_type));
        SELECT COUNT(1)
          INTO v_count
          FROM sd_ports p
         WHERE p.port_cd = v_port_cd;
        IF v_count = 0 THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(18, 200);
        END IF;
        FORMS_APX.CHECK_ERROR(FORMS_APX.HIJRI_DATE_ERROR(P_PERIOD_STRT));
        FORMS_APX.CHECK_ERROR(FORMS_APX.HIJRI_DATE_ERROR(P_PERIOD_END));
    END SEARCH_CHECK;

    -- =========================================================================
    -- BLOCK VSSL_BLS - BL details (POST-QUERY program units)
    -- =========================================================================
    -- Source: PU FILL_STRG_REQ, FILL_VYG, FILL_LOAD_PERMIT, FILL_DLVY_ORDER, FILL_DCLTN (called in this order)
    PROCEDURE BL_DETAILS (P_BL_ROW_ID             IN  VARCHAR2,
                          P_PORT_CD               IN  VARCHAR2,
                          P_MFST_TYPE             IN  VARCHAR2,
                          P_CURR_PORT_CD          IN  VARCHAR2,
                          P_VYG_NBR               OUT VARCHAR2,
                          P_VYG_DT                OUT VARCHAR2,
                          P_VYG_MFST_NBR          OUT VARCHAR2,
                          P_VYG_MFST_DT           OUT VARCHAR2,
                          P_DO_NBR                OUT VARCHAR2,
                          P_DO_ISS_DT             OUT VARCHAR2,
                          P_DLVY_SHPG_AGNT_NBR    OUT VARCHAR2,
                          P_DLVY_SHPG_AGNT_NAME   OUT VARCHAR2,
                          P_DCLTN_NBR             OUT VARCHAR2,
                          P_DCLTN_DT              OUT VARCHAR2,
                          P_DCLTN_TYPE_NAME       OUT VARCHAR2,
                          P_DCLTN_STA             OUT VARCHAR2,
                          P_STRG_REQ_NBR          OUT VARCHAR2,
                          P_STRG_REQ_DT           OUT VARCHAR2,
                          P_PERMIT_NBR            OUT VARCHAR2,
                          P_PERMIT_DT             OUT VARCHAR2)
    IS
        v_bl          vssl_bls%ROWTYPE;
        v_port_cd     VARCHAR2(100) := page_value(P_PORT_CD);
        v_mfst_type   VARCHAR2(100) := page_value(P_MFST_TYPE);
        v_curr_port   VARCHAR2(100) := page_value(P_CURR_PORT_CD);
        v_date        DATE;
        v_do_dt       DATE;
        v_type_cd     VARCHAR2(100);
        v_stats_sta   VARCHAR2(100);
        v_dcltn_isn   NUMBER;
        v_stats_isn   NUMBER;
    BEGIN
        IF P_BL_ROW_ID IS NULL THEN
            RETURN;
        END IF;
        SELECT *
          INTO v_bl
          FROM vssl_bls b
         WHERE b.ROWID = CHARTOROWID(BL_DETAILS.P_BL_ROW_ID);
        -- FILL_STRG_REQ
        BEGIN
            SELECT i.strg_req_nbr, i.strg_req_dt
              INTO BL_DETAILS.P_STRG_REQ_NBR, v_date
              FROM ba_strg_req_items i
             WHERE i.port_cd = v_port_cd AND i.mfst_type = v_mfst_type AND i.mfst_nbr = v_bl.mfst_nbr
               AND i.mfst_dt = v_bl.mfst_dt AND i.bl_seq = v_bl.bl_seq AND ROWNUM < 2;
            P_STRG_REQ_DT := FORMS_APX.HIJRI_TEXT(v_date);
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                NULL;
        END;
        -- FILL_VYG
        BEGIN
            SELECT m.vyg_nbr, m.vyg_dt, m.vyg_mfst_nbr, m.vyg_mfst_dt
              INTO BL_DETAILS.P_VYG_NBR, v_date, BL_DETAILS.P_VYG_MFST_NBR, v_do_dt
              FROM shpmts_trnfr_mfsts m
             WHERE EXISTS (SELECT 1
                             FROM shpmts_trnfr_items t
                            WHERE m.srce_port_cd = t.srce_port_cd AND m.vyg_mfst_nbr = t.vyg_mfst_nbr
                              AND m.vyg_mfst_dt = t.vyg_mfst_dt AND t.srce_port_cd = v_port_cd
                              AND t.mfst_type = v_mfst_type AND t.vssl_mfst_nbr = v_bl.mfst_nbr
                              AND t.vssl_mfst_dt = v_bl.mfst_dt AND t.bl_seq = v_bl.bl_seq)
               AND ROWNUM < 2;
            P_VYG_DT := FORMS_APX.HIJRI_TEXT(v_date);
            P_VYG_MFST_DT := FORMS_APX.HIJRI_TEXT(v_do_dt);
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                NULL;
        END;
        -- FILL_LOAD_PERMIT
        BEGIN
            SELECT t.permit_nbr, t.permit_dt
              INTO BL_DETAILS.P_PERMIT_NBR, v_date
              FROM transhp_items t
             WHERE t.port_cd = v_port_cd AND t.mfst_type = v_mfst_type AND t.mfst_nbr = v_bl.mfst_nbr
               AND t.mfst_dt = v_bl.mfst_dt AND t.bl_seq = v_bl.bl_seq AND ROWNUM < 2;
            P_PERMIT_DT := FORMS_APX.HIJRI_TEXT(v_date);
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                NULL;
        END;
        -- FILL_DLVY_ORDER
        BEGIN
            SELECT a.shpg_agnt_nbr, d.do_nbr, d.do_iss_dt, a.agnt_arbc_name
              INTO BL_DETAILS.P_DLVY_SHPG_AGNT_NBR, BL_DETAILS.P_DO_NBR, v_do_dt, BL_DETAILS.P_DLVY_SHPG_AGNT_NAME
              FROM sea_dlvy_items d, shpg_agnts a
             WHERE d.shpg_agnt_nbr = a.shpg_agnt_nbr AND d.mfst_port_cd = v_port_cd AND d.mfst_type = v_mfst_type
               AND d.mfst_nbr = v_bl.mfst_nbr AND d.mfst_dt = v_bl.mfst_dt AND d.bl_seq = v_bl.bl_seq AND ROWNUM < 2;
            P_DO_ISS_DT := FORMS_APX.HIJRI_TEXT(v_do_dt);
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                NULL;
        END;
        -- FILL_DCLTN (export manifests 2 / 3: declaration of the BL; else by the delivery order)
        BEGIN
            IF v_bl.mfst_type IN (2, 3) THEN
                v_dcltn_isn := v_bl.dcltn_isn;
                v_stats_isn := v_bl.stats_dcltn_isn;
                IF v_dcltn_isn IS NOT NULL THEN
                    SELECT dc.dcltn_nbr, dc.dcltn_dt, dt.type_name, ds.dcltn_sta_desc
                      INTO BL_DETAILS.P_DCLTN_NBR, v_date, BL_DETAILS.P_DCLTN_TYPE_NAME, BL_DETAILS.P_DCLTN_STA
                      FROM declarations dc, dcltn_types dt, dcltn_status ds
                     WHERE dc.port_cd = v_bl.port_cd AND dc.dcltn_isn = v_dcltn_isn AND dt.type_id = dc.dcltn_type_cd
                       AND ds.dcltn_type_cd = dc.dcltn_type_cd AND ds.dcltn_sta_cd = dc.dcltn_sta_cd;
                ELSIF v_stats_isn IS NOT NULL THEN
                    SELECT s.stats_nbr, s.stats_dt, s.stats_type_cd, s.stats_status
                      INTO BL_DETAILS.P_DCLTN_NBR, v_date, v_type_cd, v_stats_sta
                      FROM stats_dcltns s
                     WHERE s.port_cd = v_bl.port_cd AND s.stats_isn = v_stats_isn;
                END IF;
            ELSIF P_DO_NBR IS NOT NULL THEN
                -- Forms: with a storage request the DO of the BL, else the DO found by FILL_DLVY_ORDER (same row)
                BEGIN
                    SELECT dc.dcltn_nbr, dc.dcltn_dt, dt.type_name, ds.dcltn_sta_desc
                      INTO BL_DETAILS.P_DCLTN_NBR, v_date, BL_DETAILS.P_DCLTN_TYPE_NAME, BL_DETAILS.P_DCLTN_STA
                      FROM declarations dc, dcltn_types dt, dcltn_status ds
                     WHERE EXISTS (SELECT 1
                                     FROM sea_dlvy_orders o
                                    WHERE o.port_cd = v_curr_port AND o.shpg_agnt_nbr = BL_DETAILS.P_DLVY_SHPG_AGNT_NBR
                                      AND o.do_nbr = BL_DETAILS.P_DO_NBR AND o.do_iss_dt = v_do_dt
                                      AND o.port_cd = dc.port_cd AND o.dcltn_isn = dc.dcltn_isn)
                       AND dt.type_id = dc.dcltn_type_cd AND ds.dcltn_type_cd = dc.dcltn_type_cd
                       AND ds.dcltn_sta_cd = dc.dcltn_sta_cd AND ROWNUM < 2;
                EXCEPTION
                    WHEN NO_DATA_FOUND THEN
                        SELECT s.stats_nbr, s.stats_dt, s.stats_type_cd, s.stats_status
                          INTO BL_DETAILS.P_DCLTN_NBR, v_date, v_type_cd, v_stats_sta
                          FROM stats_dcltns s
                         WHERE EXISTS (SELECT 1
                                         FROM sea_dlvy_orders o
                                        WHERE o.port_cd = v_curr_port AND o.shpg_agnt_nbr = BL_DETAILS.P_DLVY_SHPG_AGNT_NBR
                                          AND o.do_nbr = BL_DETAILS.P_DO_NBR AND o.do_iss_dt = v_do_dt
                                          AND o.port_cd = s.port_cd AND o.stats_dcltn_isn = s.stats_isn)
                           AND ROWNUM < 2;
                END;
            END IF;
            IF v_type_cd IS NOT NULL THEN
                SELECT MAX(r.rv_meaning) INTO BL_DETAILS.P_DCLTN_TYPE_NAME
                  FROM cg_ref_codes r WHERE r.rv_domain = 'STATS_TYPE' AND r.rv_low_value = v_type_cd;
                SELECT MAX(r.rv_meaning) INTO BL_DETAILS.P_DCLTN_STA
                  FROM cg_ref_codes r WHERE r.rv_domain = 'STATS_STATUS' AND r.rv_low_value = v_stats_sta;
            END IF;
            P_DCLTN_DT := FORMS_APX.HIJRI_TEXT(v_date);
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                P_DCLTN_NBR := NULL;
                P_DCLTN_DT := NULL;
                P_DCLTN_TYPE_NAME := NULL;
        END;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            NULL;   -- the BL row is gone: the detail items stay empty
    END BL_DETAILS;
END SPSS8700;
/
SHOW ERRORS
