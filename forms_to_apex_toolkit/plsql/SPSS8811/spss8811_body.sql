-- =============================================================================
-- Package body: SPSS8811   (matches spss8811_spec.sql - f345 standard)
-- Source form : SPSS8811.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-12-16   (see the spec history)
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK, no V('...'),
--        parameters named after their binds without I_ / IO_ / O_; inside SQL every parameter is qualified with its
--        member name; identifiers <= 30 bytes. Common helpers: FORMS_APX.
-- Layout: PRIVATE HELPERS -> VERSION -> FORM LEVEL -> BLOCK TOOLBAR -> PROGRAM UNITS.
-- Status: NOT COMPILED. The report: SPSS8811_ARD (plsql/SPSS8811).
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8811
AS
    c_all_ports        CONSTANT VARCHAR2(2)  := '99';         -- P_CURR_PORT_CD 99 = head office (all ports)
    -- ARD server settings in SC_PORT_SETTING (user decision 2026-11-25): SYSOBJ_ID 999, PORT_CD 99
    c_settings_object  CONSTANT VARCHAR2(10) := '999';
    c_msg_ard_setting  CONSTANT VARCHAR2(200) := 'إعداد خادم التقارير غير موجود في SC_PORT_SETTING (SYSOBJ_ID 999، PORT_CD 99): ';
    c_ard_function     CONSTANT VARCHAR2(60) := 'LIB_APX_USR.SPSS8811_ARD.ARD_SPSS8811';
    c_ard_date_format  CONSTANT VARCHAR2(20) := 'YYYY-MM-MI';  -- Hijri date text read by SPSS8811_ARD

    -- Forms texts (PU CHECK_VAL)
    c_msg_no_rows      CONSTANT VARCHAR2(100) := 'لا يوجد سجلات تحقق المطلوب';

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================

    -- a value of the page (LOV return / item): trimmed text, never TO_NUMBER - a LOV may return characters
    -- (user rule 2026-12-16); a NUMBER column compared with it converts the text side only
    FUNCTION page_value (p_value IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        RETURN TRIM(p_value);
    END page_value;

    -- a Hijri date text of the page as a DATE (NULL stays NULL; a wrong text stops with the FORMS_APX message)
    FUNCTION page_date (p_text IN VARCHAR2)
       RETURN DATE
    IS
    BEGIN
        IF p_text IS NULL THEN
            RETURN NULL;
        END IF;
        FORMS_APX.CHECK_ERROR(FORMS_APX.HIJRI_DATE_ERROR(p_text));
        RETURN FORMS_APX.HIJRI_TEXT_TO_DATE(p_text);
    END page_date;

    -- ardpdf parameter: &P_PARAMETER<n>=<value>, URL-escaped (UTF-8)
    FUNCTION ard_parameter (p_n IN PLS_INTEGER, p_value IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        RETURN CHR(38) || 'P_PARAMETER' || p_n || '=' || UTL_URL.ESCAPE(p_value, TRUE, 'UTF-8');
    END ard_parameter;

    -- Source: PU CHECK_VAL, the count before REP.Run_Product (dates are 'YYYY-MM-MI' texts, compared as in Forms):
    --         status <> 5 -> Q_1 joins only; empty / 5 -> + COLL_ORDERS (COLL_ORDR_STA 2, a payment date required:
    --         without one the count is 0 - spec D4) + containers not out of the gate. No port filter (spec D3).
    FUNCTION declaration_count (p_dcltn_sta_cd       IN VARCHAR2,
                                p_start_dt           IN VARCHAR2,
                                p_end_dt             IN VARCHAR2,
                                p_start_dt_coll_dt   IN VARCHAR2,
                                p_end_dt_coll_dt     IN VARCHAR2)
       RETURN NUMBER
    IS
        v_count NUMBER;
    BEGIN
        IF declaration_count.p_dcltn_sta_cd <> '5' THEN   -- if :P_DCLTN_STA_CD <> 5
            SELECT COUNT(1)
              INTO v_count
              FROM dual
             WHERE EXISTS (SELECT 1
                         FROM vssl_cntnrs vc, vssl_bl_items vbi, brkr_mstr l_bkm, importers l_imp,
                              dcltn_status dcltn_st, declarations dcltn, sea_dlvy_orders sdo, sea_dlvy_items sdi
                        WHERE 1 = 1
                          AND sdo.dcltn_isn IS NOT NULL
                          AND sdi.port_cd = sdo.port_cd AND sdi.shpg_agnt_nbr = sdo.shpg_agnt_nbr
                          AND sdi.do_nbr = sdo.do_nbr AND sdi.do_iss_dt = sdo.do_iss_dt
                          AND sdo.port_cd = dcltn.port_cd (+) AND sdo.dcltn_isn = dcltn.dcltn_isn (+)
                          AND dcltn.dcltn_type_cd = dcltn_st.dcltn_type_cd (+)
                          AND dcltn.dcltn_sta_cd = dcltn_st.dcltn_sta_cd (+)
                          AND dcltn.port_cd = l_imp.port_cd (+) AND dcltn.agent_nbr = l_imp.impr_nbr (+)
                          AND dcltn.brkr_port_cd = l_bkm.port_cd (+) AND dcltn.lic_type = l_bkm.lic_type (+)
                          AND dcltn.lic_nbr = l_bkm.lic_nbr (+)
                          AND dcltn.dcltn_nbr IS NOT NULL
                          AND sdi.mfst_port_cd = vbi.port_cd (+) AND sdi.mfst_type = vbi.mfst_type (+)
                          AND sdi.mfst_dt = vbi.mfst_dt (+) AND sdi.mfst_nbr = vbi.mfst_nbr (+)
                          AND sdi.bl_seq = vbi.bl_seq (+) AND sdi.item_seq = vbi.item_seq (+)
                          AND vbi.port_cd = vc.port_cd (+) AND vbi.mfst_type = vc.mfst_type (+)
                          AND vbi.mfst_nbr = vc.mfst_nbr (+) AND vbi.mfst_dt = vc.mfst_dt (+)
                          AND vbi.cntnr_seq = vc.cntnr_seq (+)
                          AND vc.cntnr_mrk IS NOT NULL
                          AND (dcltn_st.dcltn_sta_cd = declaration_count.p_dcltn_sta_cd
                               OR declaration_count.p_dcltn_sta_cd IS NULL)
                          AND (TO_CHAR(dcltn.dcltn_dt, 'YYYY-MM-MI') BETWEEN declaration_count.p_start_dt
                                                                         AND declaration_count.p_end_dt
                               OR (declaration_count.p_start_dt IS NULL AND declaration_count.p_end_dt IS NULL)));
        ELSE
            SELECT COUNT(1)
              INTO v_count
              FROM dual
             WHERE EXISTS (SELECT 1
                         FROM vssl_cntnrs vc, vssl_bl_items vbi, brkr_mstr l_bkm, importers l_imp,
                              dcltn_status dcltn_st, declarations dcltn, sea_dlvy_orders sdo, sea_dlvy_items sdi, coll_orders
                        WHERE coll_orders.coll_ordr_nbr = dcltn.dcltn_nbr
                          AND coll_orders.coll_ordr_dt = dcltn.dcltn_dt
                          AND (TO_CHAR(coll_orders.coll_dt, 'YYYY-MM-MI') >= declaration_count.p_start_dt_coll_dt
                               OR declaration_count.p_start_dt_coll_dt IS NULL)
                          AND (TO_CHAR(coll_orders.coll_dt, 'YYYY-MM-MI') <= declaration_count.p_end_dt_coll_dt
                               OR declaration_count.p_end_dt_coll_dt IS NULL)
                          AND coll_orders.coll_ordr_ctgry = dcltn.dcltn_type_cd
                          AND coll_orders.coll_ordr_sta = 2
                          AND (declaration_count.p_start_dt_coll_dt IS NOT NULL
                               OR declaration_count.p_end_dt_coll_dt IS NOT NULL)
                          AND sdo.dcltn_isn IS NOT NULL
                          AND sdi.port_cd = sdo.port_cd AND sdi.shpg_agnt_nbr = sdo.shpg_agnt_nbr
                          AND sdi.do_nbr = sdo.do_nbr AND sdi.do_iss_dt = sdo.do_iss_dt
                          AND sdo.port_cd = dcltn.port_cd (+) AND sdo.dcltn_isn = dcltn.dcltn_isn (+)
                          AND dcltn.dcltn_type_cd = dcltn_st.dcltn_type_cd (+)
                          AND dcltn.dcltn_sta_cd = dcltn_st.dcltn_sta_cd (+)
                          AND dcltn.port_cd = l_imp.port_cd (+) AND dcltn.agent_nbr = l_imp.impr_nbr (+)
                          AND dcltn.brkr_port_cd = l_bkm.port_cd (+) AND dcltn.lic_type = l_bkm.lic_type (+)
                          AND dcltn.lic_nbr = l_bkm.lic_nbr (+)
                          AND dcltn.dcltn_nbr IS NOT NULL
                          AND sdi.mfst_port_cd = vbi.port_cd (+) AND sdi.mfst_type = vbi.mfst_type (+)
                          AND sdi.mfst_dt = vbi.mfst_dt (+) AND sdi.mfst_nbr = vbi.mfst_nbr (+)
                          AND sdi.bl_seq = vbi.bl_seq (+) AND sdi.item_seq = vbi.item_seq (+)
                          AND vbi.port_cd = vc.port_cd (+) AND vbi.mfst_type = vc.mfst_type (+)
                          AND vbi.mfst_nbr = vc.mfst_nbr (+) AND vbi.mfst_dt = vc.mfst_dt (+)
                          AND vbi.cntnr_seq = vc.cntnr_seq (+)
                          AND vc.cntnr_mrk IS NOT NULL
                          AND (dcltn_st.dcltn_sta_cd = declaration_count.p_dcltn_sta_cd
                               OR declaration_count.p_dcltn_sta_cd IS NULL)
                          AND (TO_CHAR(dcltn.dcltn_dt, 'YYYY-MM-MI') BETWEEN declaration_count.p_start_dt
                                                                         AND declaration_count.p_end_dt
                               OR (declaration_count.p_start_dt IS NULL AND declaration_count.p_end_dt IS NULL))
                          AND vc.cntnr_mrk NOT IN
                              (SELECT vc2.cntnr_mrk
                                 FROM dcltn_gate_trans dgt, sea_dlvy_orders sdo2, sea_dlvy_items sdi2,
                                      vssl_bl_items vss, vssl_cntnrs vc2
                                WHERE sdo2.port_cd = dgt.port_cd AND sdo2.shpg_agnt_nbr = dgt.sea_shpg_agnt_nbr
                                  AND sdo2.do_nbr = dgt.sea_dlvy_nbr AND sdo2.do_iss_dt = dgt.sea_dlvy_dt
                                  AND sdo2.port_cd = sdi2.port_cd AND sdo2.shpg_agnt_nbr = sdi2.shpg_agnt_nbr
                                  AND sdo2.do_nbr = sdi2.do_nbr AND sdo2.do_iss_dt = sdi2.do_iss_dt
                                  AND vss.port_cd = sdi2.mfst_port_cd AND vss.mfst_type = sdi2.mfst_type
                                  AND vss.mfst_nbr = sdi2.mfst_nbr AND vss.mfst_dt = sdi2.mfst_dt
                                  AND vss.bl_seq = sdi2.bl_seq AND vss.item_seq = sdi2.item_seq
                                  AND vc2.port_cd = vss.port_cd AND vc2.mfst_type = vss.mfst_type
                                  AND vc2.mfst_nbr = vss.mfst_nbr AND vc2.mfst_dt = vss.mfst_dt
                                  AND vc2.cntnr_seq = vss.cntnr_seq
                                  AND dgt.dgt_type = 2 AND dgt.dcltn_isn = dcltn.dcltn_isn
                               UNION
                               SELECT vc2.cntnr_mrk
                                 FROM dcltn_gate_trans dgt, sea_dlvy_items sdi2, vssl_bl_items vss, vssl_cntnrs vc2
                                WHERE sdi2.port_cd = dgt.port_cd AND sdi2.shpg_agnt_nbr = dgt.sea_shpg_agnt_nbr
                                  AND sdi2.do_nbr = dgt.sea_dlvy_nbr AND sdi2.do_iss_dt = dgt.sea_dlvy_dt
                                  AND sdi2.prcsd_item_seq = dgt.sea_item_seq
                                  AND vss.port_cd = sdi2.mfst_port_cd AND vss.mfst_type = sdi2.mfst_type
                                  AND vss.mfst_nbr = sdi2.mfst_nbr AND vss.mfst_dt = sdi2.mfst_dt
                                  AND vss.bl_seq = sdi2.bl_seq AND vss.item_seq = sdi2.item_seq
                                  AND vc2.port_cd = vss.port_cd AND vc2.mfst_type = vss.mfst_type
                                  AND vc2.mfst_nbr = vss.mfst_nbr AND vc2.mfst_dt = vss.mfst_dt
                                  AND vc2.cntnr_seq = vss.cntnr_seq
                                  AND dgt.dgt_type = 3 AND dgt.dcltn_isn = dcltn.dcltn_isn));
        END IF;
        RETURN v_count;
    END declaration_count;

    -- a Hijri date text of the page as the 'YYYY-MM-MI' text read by Forms TO_CHAR and by SPSS8811_ARD
    FUNCTION ard_date (p_text IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        RETURN TO_CHAR(page_date(p_text), c_ard_date_format);
    END ard_date;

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

    -- Source: WHEN-NEW-FORM-INSTANCE (see the spec)
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_REPORT_NO        OUT VARCHAR2,
                                      P_PORT_CD          OUT VARCHAR2,
                                      P_CURR_PORT_NAME   OUT VARCHAR2,
                                      P_MODULE_ID        IN  VARCHAR2,
                                      P_CURR_PORT_CD     IN  VARCHAR2)
    IS
        v_curr_port_cd VARCHAR2(100) := page_value(P_CURR_PORT_CD);
    BEGIN
        P_REPORT_NO      := FORMS_APX.REPORT_NUMBER(P_MODULE_ID => P_MODULE_ID);
        P_PORT_CD        := NULL;
        P_CURR_PORT_NAME := NULL;
        IF PORT_IS_VISIBLE(P_CURR_PORT_CD => P_CURR_PORT_CD) THEN
            RETURN;   -- head office: :P_CURR_PORT_NAME := NULL, the port is chosen on the page
        END IF;
        P_PORT_CD := v_curr_port_cd;   -- hidden; Forms: NVL(:P_PORT_CD, P_CURR_PORT_CD) in PU CHECK_VAL
        SELECT p.port_name
          INTO WHEN_NEW_FORM_INSTANCE.P_CURR_PORT_NAME
          FROM sd_ports p
         WHERE p.port_cd = v_curr_port_cd;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            NULL;   -- SUGGESTION: Forms stopped with ORA-01403 on an unknown port; here the name stays empty
    END WHEN_NEW_FORM_INSTANCE;

    -- Source: WHEN-NEW-FORM-INSTANCE, branch P_CURR_PORT_CD != 99
    FUNCTION PORT_IS_VISIBLE (P_CURR_PORT_CD IN VARCHAR2)
       RETURN BOOLEAN
    IS
    BEGIN
        RETURN NVL(P_CURR_PORT_CD, c_all_ports) = c_all_ports;
    END PORT_IS_VISIBLE;

    -- =========================================================================
    -- BLOCK TOOLBAR
    -- =========================================================================

    -- Source: PU CHECK_VAL = PU PRINT_CHECK_VAL (see the spec, D1)
    PROCEDURE PRINT_CHECK_VAL (P_PORT_CD            IN  VARCHAR2,
                               P_DCLTN_STA_CD       IN  VARCHAR2,
                               P_START_DT_COLL_DT   IN  VARCHAR2,
                               P_END_DT_COLL_DT     IN  VARCHAR2,
                               P_START_DT           IN  VARCHAR2,
                               P_END_DT             IN  VARCHAR2,
                               P_REPORT_NO          IN  VARCHAR2,
                               P_HERO_TITLE         IN  VARCHAR2,
                               P_CURR_PORT_CD       IN  VARCHAR2,
                               P_REPORT_URL         OUT VARCHAR2)
    IS
        -- P_CURR_PORT_CD := NVL(:P_PORT_CD, :PARAMETER.P_CURR_PORT_CD) (heading of the report only - spec D3)
        v_port_cd        VARCHAR2(100) := NVL(page_value(P_PORT_CD), page_value(P_CURR_PORT_CD));
        v_status         VARCHAR2(100) := page_value(P_DCLTN_STA_CD);
        v_start_dt       VARCHAR2(10)  := ard_date(P_START_DT);
        v_end_dt         VARCHAR2(10)  := ard_date(P_END_DT);
        v_start_coll_dt  VARCHAR2(10);
        v_end_coll_dt    VARCHAR2(10);
    BEGIN
        IF v_status IS NULL OR v_status = '5' THEN   -- payment dates exist only for status 5 (WHEN-LIST-CHANGED)
            v_start_coll_dt := ard_date(P_START_DT_COLL_DT);
            v_end_coll_dt   := ard_date(P_END_DT_COLL_DT);
        END IF;
        IF declaration_count(v_status, v_start_dt, v_end_dt, v_start_coll_dt, v_end_coll_dt) = 0 THEN
            FORMS_APX.CHECK_ERROR(c_msg_no_rows);
        END IF;
        P_REPORT_URL := PRINT_SPSS8811_ARD(p_curr_port_cd     => v_port_cd,
                                           p_start_dt         => v_start_dt,
                                           p_end_dt           => v_end_dt,
                                           p_start_dt_coll_dt => v_start_coll_dt,
                                           p_end_dt_coll_dt   => v_end_coll_dt,
                                           p_dcltn_sta_cd     => v_status,
                                           p_module_name      => P_HERO_TITLE,
                                           p_report_no        => P_REPORT_NO);
    END PRINT_CHECK_VAL;

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================

    -- Source: REP.Run_Product(REPORTS, V_REPORT_FILE, SYNCHRONOUS, RUNTIME, FILESYSTEM, pl_id, NULL) - see the spec
    FUNCTION PRINT_SPSS8811_ARD (p_curr_port_cd       IN VARCHAR2,
                                 p_start_dt           IN VARCHAR2,
                                 p_end_dt             IN VARCHAR2,
                                 p_start_dt_coll_dt   IN VARCHAR2,
                                 p_end_dt_coll_dt     IN VARCHAR2,
                                 p_dcltn_sta_cd       IN VARCHAR2,
                                 p_module_name        IN VARCHAR2,
                                 p_report_no          IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_url    VARCHAR2(4000) := FORMS_APX.MODULE_PARAMETER('ARD_URL', c_settings_object, c_all_ports, NULL);
        v_dsname VARCHAR2(200)  := FORMS_APX.MODULE_PARAMETER('ARD_DSNAME', c_settings_object, c_all_ports, NULL);
    BEGIN
        IF v_url IS NULL THEN
            FORMS_APX.CHECK_ERROR(c_msg_ard_setting || 'ARD_URL');
        END IF;
        IF v_dsname IS NULL THEN
            FORMS_APX.CHECK_ERROR(c_msg_ard_setting || 'ARD_DSNAME');
        END IF;
        RETURN v_url || CASE WHEN INSTR(v_url, '?') > 0 THEN CHR(38) ELSE '?' END
               || 'func_name=' || c_ard_function
               || ard_parameter(1, p_curr_port_cd)
               || ard_parameter(2, p_start_dt)
               || ard_parameter(3, p_end_dt)
               || ard_parameter(4, p_start_dt_coll_dt)
               || ard_parameter(5, p_end_dt_coll_dt)
               || ard_parameter(6, p_dcltn_sta_cd)
               || ard_parameter(7, p_module_name)
               || ard_parameter(8, p_report_no)
               || CHR(38) || 'DsName=' || UTL_URL.ESCAPE(v_dsname, TRUE, 'UTF-8');
    END PRINT_SPSS8811_ARD;

END SPSS8811;
/
SHOW ERRORS
