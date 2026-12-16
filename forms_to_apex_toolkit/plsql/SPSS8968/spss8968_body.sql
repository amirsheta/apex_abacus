-- =============================================================================
-- Package body: SPSS8968   (matches spss8968_spec.sql - f345 standard)
-- Source form : SPSS8968.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-12-16   (see the spec history)
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK, no V('...'),
--        parameters named after their binds without I_ / IO_ / O_; inside SQL every parameter is qualified with its
--        member name; identifiers <= 30 bytes. Common helpers: FORMS_APX.
-- Layout: PRIVATE HELPERS -> VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS -> BLOCK TOOLBAR -> PROGRAM UNITS.
-- Status: NOT COMPILED. The report: SPSS8968_ARD (plsql/SPSS8968).
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8968
AS
    c_all_ports        CONSTANT VARCHAR2(2)  := '99';         -- PORT_CD 99 of the ARD settings
    -- ARD server settings in SC_PORT_SETTING (user decision 2026-11-25): SYSOBJ_ID 999, PORT_CD 99
    c_settings_object  CONSTANT VARCHAR2(10) := '999';
    c_msg_ard_setting  CONSTANT VARCHAR2(200) := 'إعداد خادم التقارير غير موجود في SC_PORT_SETTING (SYSOBJ_ID 999، PORT_CD 99): ';
    c_ard_function     CONSTANT VARCHAR2(60) := 'LIB_APX_USR.SPSS8968_ARD.ARD_SPSS8968';
    c_ard_date_format  CONSTANT VARCHAR2(20) := 'YYYY-MM-MI';  -- Hijri date text read by the ARD
    c_msg_period       CONSTANT VARCHAR2(200) := 'لابد أن يكون تاريخ النهاية اكبر اويساوى تاريخ البداية';
    c_title            CONSTANT VARCHAR2(200) := 'الحاويات المختارة للفحص بالأشعة';   -- RDF P_MODULE_NAME initial value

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
        IF TRIM(p_text) IS NULL THEN
            RETURN NULL;
        END IF;
        FORMS_APX.CHECK_ERROR(FORMS_APX.HIJRI_DATE_ERROR(TRIM(p_text)));
        RETURN FORMS_APX.HIJRI_TEXT_TO_DATE(TRIM(p_text));
    END page_date;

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

    -- Source: WHEN-NEW-FORM-INSTANCE (see the spec)
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_REPORT_NO          OUT    VARCHAR2,
                                      P_FROM_INSPCT_DATE   IN OUT VARCHAR2,
                                      P_TO_INSPCT_DATE     IN OUT VARCHAR2,
                                      P_CURR_PORT_NAME     OUT    VARCHAR2,
                                      P_MODULE_ID          IN     VARCHAR2,
                                      P_CURR_PORT_CD       IN     VARCHAR2)
    IS
        v_curr_port_cd VARCHAR2(100) := page_value(P_CURR_PORT_CD);
    BEGIN
        P_REPORT_NO := FORMS_APX.REPORT_NUMBER(P_MODULE_ID => P_MODULE_ID);
        IF TRIM(P_FROM_INSPCT_DATE) IS NULL THEN
            P_FROM_INSPCT_DATE := FORMS_APX.HIJRI_TEXT(HIJDATE_DB.ADD_HIJ_DAYS(HIJDATE_DB.CUR_HIJ_DATE, -30));
        END IF;
        IF TRIM(P_TO_INSPCT_DATE) IS NULL THEN
            P_TO_INSPCT_DATE := FORMS_APX.HIJRI_TEXT(HIJDATE_DB.CUR_HIJ_DATE);
        END IF;
        SELECT p.port_name
          INTO WHEN_NEW_FORM_INSTANCE.P_CURR_PORT_NAME
          FROM sd_ports p
         WHERE p.port_cd = WHEN_NEW_FORM_INSTANCE.v_curr_port_cd;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            NULL;   -- Forms: unhandled ORA-01403 on an unknown port; the page opens without the name
    END WHEN_NEW_FORM_INSTANCE;

    -- =========================================================================
    -- BLOCK CALLING_PARAMETERS
    -- =========================================================================

    -- Source: CALLING_PARAMETERS.FROM_INSPCT_DATE / TO_INSPCT_DATE (Date items; period check added, spec D4)
    FUNCTION DATE_VALIDATION (P_DATE IN VARCHAR2, P_START_DT IN VARCHAR2, P_END_DT IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_error VARCHAR2(4000);
    BEGIN
        IF TRIM(P_DATE) IS NULL THEN
            RETURN NULL;
        END IF;
        v_error := FORMS_APX.HIJRI_DATE_ERROR(TRIM(P_DATE));
        IF v_error IS NOT NULL THEN
            RETURN v_error;
        END IF;
        IF TRIM(P_START_DT) IS NOT NULL AND TRIM(P_END_DT) IS NOT NULL
           AND FORMS_APX.HIJRI_DATE_ERROR(TRIM(P_START_DT)) IS NULL AND FORMS_APX.HIJRI_DATE_ERROR(TRIM(P_END_DT)) IS NULL
           AND FORMS_APX.HIJRI_TEXT_TO_DATE(TRIM(P_END_DT)) < FORMS_APX.HIJRI_TEXT_TO_DATE(TRIM(P_START_DT)) THEN
            RETURN c_msg_period;   -- STR.DispArbMsg(1, 50)
        END IF;
        RETURN NULL;
    END DATE_VALIDATION;

    -- =========================================================================
    -- BLOCK TOOLBAR
    -- =========================================================================

    -- Source: PU CHECK_VAL / PRINT_CHECK_VAL (see the spec)
    PROCEDURE PRINT_CHECK_VAL (P_MFST_NBR          IN  VARCHAR2,
                               P_FROM_INSPCT_DATE  IN  VARCHAR2,
                               P_TO_INSPCT_DATE    IN  VARCHAR2,
                               P_CURR_PORT_CD      IN  VARCHAR2,
                               P_GLOBAL_V_WS_ID    IN  VARCHAR2,
                               P_MODULE_NAME       IN  VARCHAR2,
                               P_REPORT_NO         IN  VARCHAR2,
                               P_REPORT_URL        OUT VARCHAR2)
    IS
        v_start_dt  DATE := page_date(P_FROM_INSPCT_DATE);
        v_end_dt    DATE := page_date(P_TO_INSPCT_DATE);
        v_mfst_nbr  VARCHAR2(100) := page_value(P_MFST_NBR);
        v_port_cd   VARCHAR2(100) := page_value(P_CURR_PORT_CD);
        v_ws_id     VARCHAR2(100) := page_value(P_GLOBAL_V_WS_ID);
        v_count     NUMBER;
    BEGIN
        IF v_start_dt IS NULL OR v_end_dt IS NULL THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(1, 90);   -- Required = Yes (Forms: FRM-40202)
        END IF;
        IF v_end_dt < v_start_dt THEN
            FORMS_APX.CHECK_ERROR(c_msg_period);
        END IF;
        -- the Forms COUNT, verbatim (binds -> qualified variables)
        SELECT COUNT(1)
          INTO v_count
          FROM vssl_cntnr_inspcts vci, vssl_cntnrs a, vssl_bl_items b, sea_dlvy_items c, sea_dlvy_orders d,
               xray_cntnr_inspcts e
         WHERE a.port_cd = b.port_cd AND a.mfst_type = b.mfst_type AND a.mfst_nbr = b.mfst_nbr AND a.mfst_dt = b.mfst_dt
           AND a.cntnr_seq = b.cntnr_seq AND b.port_cd = c.mfst_port_cd AND b.mfst_type = c.mfst_type
           AND b.mfst_nbr = c.mfst_nbr AND b.mfst_dt = c.mfst_dt AND b.bl_seq = c.bl_seq AND b.item_seq = c.item_seq
           AND c.port_cd = d.port_cd AND c.shpg_agnt_nbr = d.shpg_agnt_nbr AND c.do_nbr = d.do_nbr
           AND c.do_iss_dt = d.do_iss_dt AND a.port_cd = vci.port_cd AND a.mfst_type = vci.mfst_type
           AND a.mfst_nbr = vci.mfst_nbr AND a.mfst_dt = vci.mfst_dt AND a.cntnr_seq = vci.cntnr_seq
           AND vci.port_cd = e.port_cd AND vci.mfst_type = e.mfst_type AND vci.mfst_nbr = e.mfst_nbr
           AND vci.mfst_dt = e.mfst_dt AND vci.cntnr_seq = e.cntnr_seq
           AND PRINT_CHECK_VAL.v_ws_id IN (SELECT x.cstms_ws_id
                                             FROM xray_customs_stations x
                                            WHERE EXISTS (SELECT DISTINCT 1
                                                            FROM xray_customs_stations y
                                                           WHERE x.xray_building_host = y.xray_building_host
                                                             AND y.cstms_ws_id = e.cstms_ws_id))
           AND d.dcltn_isn IS NOT NULL
           AND vci.inspct_actn_cd = 1 AND vci.inspct_result_cd = 4 AND vci.reinspct_rsns = 2
           AND vci.port_cd = PRINT_CHECK_VAL.v_port_cd
           AND vci.inspct_actn_date BETWEEN PRINT_CHECK_VAL.v_start_dt AND PRINT_CHECK_VAL.v_end_dt
           AND vci.mfst_nbr = NVL(PRINT_CHECK_VAL.v_mfst_nbr, vci.mfst_nbr);
        IF v_count = 0 THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(1, 100);   -- STR.DispArbMsg(1, 100, 'ERROR')
        END IF;
        P_REPORT_URL := PRINT_SPSS8968_ARD(p_curr_port_cd     => v_port_cd,
                                           p_mfst_nbr         => v_mfst_nbr,
                                           p_from_inspct_date => TO_CHAR(v_start_dt, c_ard_date_format),
                                           p_to_inspct_date   => TO_CHAR(v_end_dt, c_ard_date_format),
                                           p_ws_id            => v_ws_id,
                                           p_module_name      => NVL(P_MODULE_NAME, c_title),
                                           p_report_no        => P_REPORT_NO);
    END PRINT_CHECK_VAL;

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================

    -- Source: REP.Run_Product(REPORTS, V_REPORT_FILE, SYNCHRONOUS, RUNTIME, FILESYSTEM, pl_id, NULL) - see the spec
    FUNCTION PRINT_SPSS8968_ARD (p_curr_port_cd       IN VARCHAR2,
                                 p_mfst_nbr           IN VARCHAR2,
                                 p_from_inspct_date   IN VARCHAR2,
                                 p_to_inspct_date     IN VARCHAR2,
                                 p_ws_id              IN VARCHAR2,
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
               || ard_parameter(2, p_mfst_nbr)
               || ard_parameter(3, p_from_inspct_date)
               || ard_parameter(4, p_to_inspct_date)
               || ard_parameter(5, p_ws_id)
               || ard_parameter(6, p_module_name)
               || ard_parameter(7, p_report_no)
               || CHR(38) || 'DsName=' || UTL_URL.ESCAPE(v_dsname, TRUE, 'UTF-8');
    END PRINT_SPSS8968_ARD;

END SPSS8968;
/
SHOW ERRORS
