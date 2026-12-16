-- =============================================================================
-- Package body: SPSS8959   (matches spss8959_spec.sql - f345 standard)
-- Source form : SPSS8959.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-12-16   (see the spec history)
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK, no V('...'),
--        parameters named after their binds without I_ / IO_ / O_; inside SQL every parameter is qualified with its
--        member name; identifiers <= 30 bytes. Common helpers: FORMS_APX.
-- Layout: PRIVATE HELPERS -> VERSION -> FORM LEVEL -> BLOCK TOOLBAR -> PROGRAM UNITS.
-- Status: NOT COMPILED. The report: SPSS8959_ARD (plsql/SPSS8959).
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8959
AS
    c_all_ports        CONSTANT VARCHAR2(2)  := '99';         -- PORT_CD 99 of the ARD settings
    c_user_class_port  CONSTANT VARCHAR2(2)  := '98';         -- P_CURR_PORT_CD 98: name = user class (WHEN-NEW-FORM-INSTANCE)
    -- ARD server settings in SC_PORT_SETTING (user decision 2026-11-25): SYSOBJ_ID 999, PORT_CD 99
    c_settings_object  CONSTANT VARCHAR2(10) := '999';
    c_msg_ard_setting  CONSTANT VARCHAR2(200) := 'إعداد خادم التقارير غير موجود في SC_PORT_SETTING (SYSOBJ_ID 999، PORT_CD 99): ';
    c_ard_function     CONSTANT VARCHAR2(60) := 'LIB_APX_USR.SPSS8959_ARD.ARD_SPSS8959';
    c_ard_date_format  CONSTANT VARCHAR2(20) := 'YYYY-MM-MI';  -- Hijri date text read by the ARD
    c_msg_no_records   CONSTANT VARCHAR2(200) := 'لا يوجد سجلات تحقق المطلوب';   -- PU PRINT_CHECK_VAL MESSAGE
    c_title            CONSTANT VARCHAR2(200) := 'تقرير حاويات الفحص';            -- :PARAMETER.P_MODULE_NAME

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================

    -- a value of the page: trimmed text, never TO_NUMBER outside SQL comparisons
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

    -- PU PRINT_CHECK_VAL, SELECT1 IN (0, 1): import containers cleared in the period (Forms text, binds -> parameters)
    FUNCTION import_exists (p_start_dt IN DATE, p_end_dt IN DATE)
       RETURN BOOLEAN
    IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(1)
        INTO v_count
        FROM DUAL
        WHERE EXISTS
        ( SELECT SDO.PORT_CD
        FROM vssl_cntnrs, vssl_bl_items vbi, sea_dlvy_items sdi, sea_dlvy_orders sdo, declarations dc
        WHERE vssl_cntnrs.port_cd = vbi.port_cd AND vssl_cntnrs.mfst_type = vbi.mfst_type AND vssl_cntnrs.mfst_nbr = vbi.mfst_nbr AND vssl_cntnrs.mfst_dt = vbi.mfst_dt AND vssl_cntnrs.cntnr_seq = vbi.cntnr_seq AND vbi.port_cd = sdi.mfst_port_cd AND vbi.mfst_type = sdi.mfst_type AND vbi.mfst_nbr = sdi.mfst_nbr AND vbi.mfst_dt = sdi.mfst_dt AND vbi.bl_seq = sdi.bl_seq AND vbi.item_seq = sdi.item_seq AND sdo.port_cd = sdi.port_cd AND sdo.shpg_agnt_nbr = sdi.shpg_agnt_nbr AND sdo.do_nbr = sdi.do_nbr AND sdo.do_iss_dt = sdi.do_iss_dt AND dc.port_cd = sdo.port_cd AND dc.dcltn_isn = sdo.dcltn_isn AND DC.CLRNC_DT>=import_exists.p_start_dt AND DC.CLRNC_DT<=import_exists.p_end_dt );
        RETURN v_count > 0;
    END import_exists;

    -- PU PRINT_CHECK_VAL, SELECT1 = 2 (or 0 without import): export containers cleared at the gate in the period
    FUNCTION export_exists (p_start_dt IN DATE, p_end_dt IN DATE)
       RETURN BOOLEAN
    IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(1)
        INTO v_count
        FROM DUAL
        WHERE EXISTS
        ( SELECT VB.PORT_CD
        FROM
        vssl_cntnrs vc, vssl_cntnr_inspcts vss, vssl_bls vb, vssl_bl_items vbi, dcltn_gate_trans dgt
        WHERE vc.port_cd = vss.port_cd AND vc.mfst_type = vss.mfst_type AND vc.mfst_nbr = vss.mfst_nbr AND vc.mfst_dt = vss.mfst_dt AND vc.cntnr_seq = vss.cntnr_seq AND vc.port_cd = vbi.port_cd AND vc.mfst_type = vbi.mfst_type AND vc.mfst_nbr = vbi.mfst_nbr AND vc.mfst_dt = vbi.mfst_dt AND vc.cntnr_seq = vbi.cntnr_seq AND vb.port_cd = vbi.port_cd AND vb.mfst_type = vbi.mfst_type AND vb.mfst_nbr = vbi.mfst_nbr AND vb.mfst_dt = vbi.mfst_dt AND vb.bl_seq = vbi.bl_seq AND vb.port_cd = dgt.port_cd AND vb.dcltn_isn = dgt.dcltn_isn AND DGT.DGT_TYPE = 1 AND DGT.CLRNC_DT>=export_exists.p_start_dt AND DGT.CLRNC_DT<=export_exists.p_end_dt );
        RETURN v_count > 0;
    END export_exists;

    -- ardpdf parameter: &P_PARAMETER<n>=<value>, URL-escaped (UTF-8)
    FUNCTION ard_parameter (p_n IN PLS_INTEGER, p_value IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        RETURN CHR(38) || 'P_PARAMETER' || p_n || '=' || UTL_URL.ESCAPE(p_value, TRUE, 'UTF-8');
    END ard_parameter;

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

    -- Source: WHEN-NEW-FORM-INSTANCE (see the spec, D5)
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_REPORT_NO        OUT VARCHAR2,
                                      P_CURR_PORT_NAME   OUT VARCHAR2,
                                      P_MODULE_ID        IN  VARCHAR2,
                                      P_CURR_PORT_CD     IN  VARCHAR2,
                                      P_CLASS_CD         IN  VARCHAR2)
    IS
        v_curr_port_cd VARCHAR2(100) := page_value(P_CURR_PORT_CD);
        v_class_cd     VARCHAR2(100) := page_value(P_CLASS_CD);
    BEGIN
        P_REPORT_NO      := FORMS_APX.REPORT_NUMBER(P_MODULE_ID => P_MODULE_ID);
        P_CURR_PORT_NAME := NULL;
        IF v_curr_port_cd = c_user_class_port THEN
            SELECT MIN(uc.class_aname)   -- Forms also filtered USR_TYPE_CD = P_USER_TYPE (no application item, D5)
              INTO WHEN_NEW_FORM_INSTANCE.P_CURR_PORT_NAME
              FROM sc_user_class uc
             WHERE uc.class_cd = WHEN_NEW_FORM_INSTANCE.v_class_cd;
        ELSE
            SELECT p.port_name
              INTO WHEN_NEW_FORM_INSTANCE.P_CURR_PORT_NAME
              FROM sd_ports p
             WHERE p.port_cd = WHEN_NEW_FORM_INSTANCE.v_curr_port_cd;
        END IF;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            NULL;   -- Forms: NO_DATA_FOUND -> NULL
    END WHEN_NEW_FORM_INSTANCE;

    -- =========================================================================
    -- BLOCK TOOLBAR
    -- =========================================================================

    -- Source: PU PRINT_CHECK_VAL / CHECK_VALUE4013 (see the spec, D3 / D4)
    PROCEDURE PRINT_CHECK_VAL (P_START_DT       IN  VARCHAR2,
                               P_END_DT         IN  VARCHAR2,
                               P_SELECT1        IN  VARCHAR2,
                               P_MODULE_NAME    IN  VARCHAR2,
                               P_REPORT_NO      IN  VARCHAR2,
                               P_CURR_PORT_CD   IN  VARCHAR2,
                               P_REPORT_URL     OUT VARCHAR2)
    IS
        v_select1   VARCHAR2(10) := NVL(page_value(P_SELECT1), '0');
        v_start_dt  DATE := page_date(P_START_DT);
        v_end_dt    DATE := page_date(P_END_DT);
        v_found     BOOLEAN := FALSE;
    BEGIN
        IF v_select1 IN ('0', '1') THEN
            v_found := import_exists(v_start_dt, v_end_dt);
        END IF;
        IF v_select1 = '2' OR (v_select1 = '0' AND NOT v_found) THEN
            v_found := export_exists(v_start_dt, v_end_dt);
        END IF;
        IF NOT v_found THEN
            FORMS_APX.CHECK_ERROR(c_msg_no_records);   -- MESSAGE / STR.DISPALERT on NO_DATA_FOUND
        END IF;
        P_REPORT_URL := PRINT_SPSS8959_ARD(p_curr_port_cd => page_value(P_CURR_PORT_CD),
                                           p_start_date   => TO_CHAR(v_start_dt, c_ard_date_format),
                                           p_end_date     => TO_CHAR(v_end_dt, c_ard_date_format),
                                           p_select1      => v_select1,
                                           p_module_name  => NVL(P_MODULE_NAME, c_title),
                                           p_report_no    => P_REPORT_NO);
    END PRINT_CHECK_VAL;

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================

    -- Source: REP.Run_Product(REPORTS, V_REPORT_FILE, SYNCHRONOUS, RUNTIME, FILESYSTEM, pl_id, NULL) - see the spec
    FUNCTION PRINT_SPSS8959_ARD (p_curr_port_cd   IN VARCHAR2,
                                 p_start_date     IN VARCHAR2,
                                 p_end_date       IN VARCHAR2,
                                 p_select1        IN VARCHAR2,
                                 p_module_name    IN VARCHAR2,
                                 p_report_no      IN VARCHAR2)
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
               || ard_parameter(2, p_start_date)
               || ard_parameter(3, p_end_date)
               || ard_parameter(4, p_select1)
               || ard_parameter(5, p_module_name)
               || ard_parameter(6, p_report_no)
               || CHR(38) || 'DsName=' || UTL_URL.ESCAPE(v_dsname, TRUE, 'UTF-8');
    END PRINT_SPSS8959_ARD;

END SPSS8959;
/
SHOW ERRORS
