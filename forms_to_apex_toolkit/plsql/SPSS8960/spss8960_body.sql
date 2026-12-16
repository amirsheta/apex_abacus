-- =============================================================================
-- Package body: SPSS8960   (matches spss8960_spec.sql - f345 standard)
-- Source form : SPSS8960.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-12-16   (see the spec history)
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK, no V('...'),
--        parameters named after their binds without I_ / IO_ / O_; inside SQL every parameter is qualified with its
--        member name; identifiers <= 30 bytes. Common helpers: FORMS_APX.
-- Layout: PRIVATE HELPERS -> VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS -> BLOCK TOOLBAR -> PROGRAM UNITS.
-- Status: NOT COMPILED. The report: SPSS8960_ARD (plsql/SPSS8960).
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8960
AS
    c_all_ports        CONSTANT VARCHAR2(2)  := '99';         -- PORT_CD 99 of the ARD settings
    -- ARD server settings in SC_PORT_SETTING (user decision 2026-11-25): SYSOBJ_ID 999, PORT_CD 99
    c_settings_object  CONSTANT VARCHAR2(10) := '999';
    c_msg_ard_setting  CONSTANT VARCHAR2(200) := 'إعداد خادم التقارير غير موجود في SC_PORT_SETTING (SYSOBJ_ID 999، PORT_CD 99): ';
    c_ard_function     CONSTANT VARCHAR2(60) := 'LIB_APX_USR.SPSS8960_ARD.ARD_SPSS8960';
    c_ard_date_format  CONSTANT VARCHAR2(20) := 'DD-MM-YYYY';  -- TO_CHAR(:START_DT,'DD-MM-YYYY') of CHECK_VAL
    c_msg_period       CONSTANT VARCHAR2(200) := 'لابد أن يكون تاريخ النهاية اكبر اويساوى تاريخ البداية';
    c_msg_year         CONSTANT VARCHAR2(200) := 'التاريخ الميلادي خارج المدي المسموح به - إتصل بالمساندة الفنية';
    c_msg_no_records   CONSTANT VARCHAR2(200) := 'لا يوجد سجلات تحقق المطلوب';   -- PU PRINT_CHECK_VAL MESSAGE
    c_title            CONSTANT VARCHAR2(200) := 'احصائيه باعداد المعاملات  المقدمة  والحاويات المفحوصة';   -- :PARAMETER.P_MODULE_NAME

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

    -- a Gregorian date text of the page (application format FORMS_APX.GREGORIAN_DATE_FORMAT) as a DATE; NULL if wrong
    FUNCTION page_date (p_text IN VARCHAR2)
       RETURN DATE
    IS
    BEGIN
        RETURN TO_DATE(TRIM(p_text), FORMS_APX.GREGORIAN_DATE_FORMAT);
    EXCEPTION
        WHEN OTHERS THEN
            RETURN NULL;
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

    -- Source: WHEN-NEW-FORM-INSTANCE (see the spec, D2)
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_REPORT_NO        OUT VARCHAR2,
                                      P_PORT_CD          OUT VARCHAR2,
                                      P_PORT_NAME        OUT VARCHAR2,
                                      P_CURR_PORT_NAME   OUT VARCHAR2,
                                      P_MODULE_ID        IN  VARCHAR2,
                                      P_CURR_PORT_CD     IN  VARCHAR2)
    IS
        v_curr_port_cd VARCHAR2(100) := page_value(P_CURR_PORT_CD);
    BEGIN
        P_REPORT_NO := FORMS_APX.REPORT_NUMBER(P_MODULE_ID => P_MODULE_ID);
        IF v_curr_port_cd <> c_all_ports THEN
            P_PORT_CD := v_curr_port_cd;
            SELECT p.port_name
              INTO WHEN_NEW_FORM_INSTANCE.P_CURR_PORT_NAME
              FROM sd_ports p
             WHERE p.port_cd = WHEN_NEW_FORM_INSTANCE.v_curr_port_cd;
            P_PORT_NAME := P_CURR_PORT_NAME;   -- SUGGESTION: Forms left P_PORT_NAME empty (spec D2)
        END IF;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            NULL;   -- Forms: unhandled ORA-01403 on an unknown port; the page opens without the name
    END WHEN_NEW_FORM_INSTANCE;

    -- =========================================================================
    -- BLOCK CALLING_PARAMETERS
    -- =========================================================================

    -- Source: CALLING_PARAMETERS.START_DT / END_DT.WHEN-VALIDATE-ITEM
    FUNCTION DATE_VALIDATION (P_DATE IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_date DATE;
    BEGIN
        IF TRIM(P_DATE) IS NULL THEN
            RETURN NULL;
        END IF;
        v_date := page_date(P_DATE);
        IF v_date IS NULL THEN
            RETURN FORMS_APX.DATE_FORMAT_MESSAGE;
        END IF;
        IF TO_NUMBER(TO_CHAR(v_date, 'YYYY')) < 1950 THEN
            RETURN c_msg_year;
        END IF;
        RETURN NULL;
    END DATE_VALIDATION;

    -- =========================================================================
    -- BLOCK TOOLBAR
    -- =========================================================================

    -- Source: PU CHECK_VAL / PRINT_CHECK_VAL (see the spec)
    PROCEDURE PRINT_CHECK_VAL (P_PORT_CD        IN  VARCHAR2,
                               P_START_DT       IN  VARCHAR2,
                               P_END_DT         IN  VARCHAR2,
                               P_MODULE_NAME    IN  VARCHAR2,
                               P_REPORT_NO      IN  VARCHAR2,
                               P_REPORT_URL     OUT VARCHAR2)
    IS
        v_start_dt  DATE := page_date(P_START_DT);
        v_end_dt    DATE := page_date(P_END_DT);
        v_count     NUMBER;
    BEGIN
        IF v_start_dt IS NOT NULL AND v_end_dt IS NOT NULL THEN
            IF v_end_dt < v_start_dt THEN
                FORMS_APX.CHECK_ERROR(c_msg_period);
            END IF;
        ELSE
            FORMS_APX.DISPLAY_ARABIC_ERROR(1, 90);   -- STR.DispArbMsg(1, 90, 'ERROR')
        END IF;
        SELECT COUNT(1)
          INTO v_count
          FROM DUAL
         WHERE EXISTS
               (SELECT 1
                  FROM activity_transactions act1
                 WHERE act1.sysobj_id = 21 AND act1.subj_code = 1 AND act1.actvy_type = 55
                   AND act1.actvy_date >= PRINT_CHECK_VAL.v_start_dt AND act1.actvy_date < PRINT_CHECK_VAL.v_end_dt + 1);
        IF v_count = 0 THEN
            FORMS_APX.CHECK_ERROR(c_msg_no_records);
        END IF;
        P_REPORT_URL := PRINT_SPSS8960_ARD(p_port        => page_value(P_PORT_CD),
                                           p_fm_date     => TO_CHAR(v_start_dt, c_ard_date_format),
                                           p_to_date     => TO_CHAR(v_end_dt, c_ard_date_format),
                                           p_module_name => NVL(P_MODULE_NAME, c_title),
                                           p_report_no   => P_REPORT_NO);
    END PRINT_CHECK_VAL;

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================

    -- Source: REP.Run_Product(REPORTS, V_REPORT_FILE, SYNCHRONOUS, RUNTIME, FILESYSTEM, pl_id, NULL) - see the spec
    FUNCTION PRINT_SPSS8960_ARD (p_port           IN VARCHAR2,
                                 p_fm_date        IN VARCHAR2,
                                 p_to_date        IN VARCHAR2,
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
               || ard_parameter(1, p_port)
               || ard_parameter(2, p_fm_date)
               || ard_parameter(3, p_to_date)
               || ard_parameter(4, p_module_name)
               || ard_parameter(5, p_report_no)
               || CHR(38) || 'DsName=' || UTL_URL.ESCAPE(v_dsname, TRUE, 'UTF-8');
    END PRINT_SPSS8960_ARD;

END SPSS8960;
/
SHOW ERRORS
