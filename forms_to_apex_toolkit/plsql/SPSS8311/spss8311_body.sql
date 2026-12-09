-- =============================================================================
-- Package body: SPSS8311   (matches spss8311_spec.sql - f345 standard)
-- Source form : SPSS8311.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-12-10   (see the spec history)
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK, no V('...'),
--        parameters named after their binds without I_ / IO_ / O_; inside SQL every parameter is qualified with its
--        member name; identifiers <= 30 bytes. Common helpers: FORMS_APX.
-- Layout: PRIVATE HELPERS -> VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS -> BLOCK TOOLBAR.
-- Status: NOT COMPILED. The report: SPSS8311_ARD (plsql/SPSS8311).
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8311
AS
    c_all_ports        CONSTANT VARCHAR2(2)  := '99';
    -- ARD server settings in SC_PORT_SETTING (user decision 2026-11-25): SYSOBJ_ID 999, PORT_CD 99
    c_settings_object  CONSTANT VARCHAR2(10) := '999';
    c_msg_ard_setting  CONSTANT VARCHAR2(200) := 'إعداد خادم التقارير غير موجود في SC_PORT_SETTING (SYSOBJ_ID 999، PORT_CD 99): ';
    c_ard_function     CONSTANT VARCHAR2(60) := 'LIB_APX_USR.SPSS8311_ARD.ARD_SPSS8311';
    c_ard_date_format  CONSTANT VARCHAR2(20) := 'YYYY-MM-MI';  -- date text read by SPSS8311_ARD

    -- Forms texts (CHPT_CODE / HRMNZD_CODE WHEN-VALIDATE-ITEM, STR.DISPALERT)
    c_msg_wrong_number CONSTANT VARCHAR2(100) := 'هذا الرقم غير صحيح';

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================

    -- a value of the page (LOV return / item): trimmed text, never TO_NUMBER (user rule 2026-12-09)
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

    -- Source: REP.Run_Product(REPORTS, :PARAMETER.P_REPORT_PATH || :PARAMETER.P_REPORT_FILE, ...): ardpdf link of
    -- SPSS8311_ARD.ARD_SPSS8311, parameters in the order of SPSS8311_ARD_spec.sql: 1 START_DT, 2 END_DT ('YYYY-MM-MI'),
    -- 3 P_FINAL_TARIFF_CD, 4 P_CHPT_CODE, 5 P_IMPR_NBR, 6 P_CURR_PORT_CD, 7 P_MODULE_NAME, 8 P_REPORT_NO.
    -- Not sent: DESTYPE, PARAMFORM, PRINTJOB, MAXIMIZE, ORACLE_SHUTDOWN (Reports options).
    FUNCTION ard_link (p_start_dt        IN VARCHAR2,
                       p_end_dt          IN VARCHAR2,
                       p_final_tariff_cd IN VARCHAR2,
                       p_chpt_code       IN VARCHAR2,
                       p_impr_nbr        IN VARCHAR2,
                       p_curr_port_cd    IN VARCHAR2,
                       p_module_name     IN VARCHAR2,
                       p_report_no       IN VARCHAR2)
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
               || ard_parameter(1, p_start_dt)
               || ard_parameter(2, p_end_dt)
               || ard_parameter(3, p_final_tariff_cd)
               || ard_parameter(4, p_chpt_code)
               || ard_parameter(5, p_impr_nbr)
               || ard_parameter(6, p_curr_port_cd)
               || ard_parameter(7, p_module_name)
               || ard_parameter(8, p_report_no)
               || CHR(38) || 'DsName=' || UTL_URL.ESCAPE(v_dsname, TRUE, 'UTF-8');
    END ard_link;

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
                                      P_CURR_PORT_NAME   OUT VARCHAR2,
                                      P_MODULE_ID        IN  VARCHAR2,
                                      P_CURR_PORT_CD     IN  VARCHAR2)
    IS
        v_curr_port_cd VARCHAR2(100) := page_value(P_CURR_PORT_CD);
    BEGIN
        P_REPORT_NO := FORMS_APX.REPORT_NUMBER(P_MODULE_ID => P_MODULE_ID);
        SELECT MAX(p.port_name)   -- SUGGESTION: Forms stopped with ORA-01403 on an unknown port; here the name stays empty
          INTO WHEN_NEW_FORM_INSTANCE.P_CURR_PORT_NAME
          FROM sd_ports p
         WHERE p.port_cd = v_curr_port_cd;
    END WHEN_NEW_FORM_INSTANCE;

    -- =========================================================================
    -- BLOCK CALLING_PARAMETERS
    -- =========================================================================

    -- Source: P_IMPR_NBR.WHEN-VALIDATE-ITEM (see the spec)
    FUNCTION IMPR_NBR_VALIDATION (P_IMPR_NBR       IN VARCHAR2,
                                  P_CURR_PORT_CD   IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_count        NUMBER;
        v_port_cd      VARCHAR2(100) := page_value(P_CURR_PORT_CD);
        v_impr_nbr     VARCHAR2(100) := page_value(P_IMPR_NBR);
    BEGIN
        IF v_impr_nbr IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(*)
          INTO v_count
          FROM importers i
         WHERE i.port_cd = v_port_cd
           AND i.impr_nbr = v_impr_nbr;
        IF v_count = 0 THEN   -- NO_DATA_FOUND (TOO_MANY_ROWS was not handled: one importer per port and number)
            RETURN FORMS_APX.ARABIC_MESSAGE(1, 130);
        END IF;
        RETURN NULL;
    END IMPR_NBR_VALIDATION;

    -- Source: CHPT_CODE.WHEN-VALIDATE-ITEM (see the spec)
    FUNCTION CHPT_CODE_VALIDATION (P_CHPT_CODE IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_count     NUMBER;
        v_chpt_code VARCHAR2(100) := page_value(P_CHPT_CODE);
    BEGIN
        IF v_chpt_code IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(*)
          INTO v_count
          FROM tariff_chapters tc
         WHERE tc.chpt_code = v_chpt_code;
        IF v_count <> 1 THEN   -- WHEN OTHERS (no row / more than one)
            RETURN c_msg_wrong_number;
        END IF;
        RETURN NULL;
    END CHPT_CODE_VALIDATION;

    -- Source: HRMNZD_CODE.WHEN-VALIDATE-ITEM (see the spec)
    FUNCTION HRMNZD_CODE_VALIDATION (P_HRMNZD_CODE IN VARCHAR2,
                                     P_CHPT_CODE   IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_count       NUMBER;
        v_hrmnzd_code VARCHAR2(100) := page_value(P_HRMNZD_CODE);
        v_chpt_code   VARCHAR2(100) := page_value(P_CHPT_CODE);
    BEGIN
        IF v_hrmnzd_code IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(*)
          INTO v_count
          FROM harmonized_tariff ht
         WHERE ht.hrmnzd_code = v_hrmnzd_code
           AND ht.chpt_code = NVL(v_chpt_code, ht.chpt_code);
        IF v_count <> 1 THEN   -- WHEN OTHERS (no row / more than one)
            RETURN c_msg_wrong_number;
        END IF;
        RETURN NULL;
    END HRMNZD_CODE_VALIDATION;

    -- =========================================================================
    -- BLOCK TOOLBAR
    -- =========================================================================

    -- Source: PU CHECK_VAL (see the spec, D1 / D2)
    PROCEDURE PRINT_CHECK_VAL (P_START_DT         IN  VARCHAR2,
                               P_END_DT           IN  VARCHAR2,
                               P_IMPR_NBR         IN  VARCHAR2,
                               P_CHPT_CODE        IN  VARCHAR2,
                               P_HRMNZD_CODE      IN  VARCHAR2,
                               P_REPORT_NO        IN  VARCHAR2,
                               P_HERO_TITLE       IN  VARCHAR2,
                               P_CURR_PORT_CD     IN  VARCHAR2,
                               P_REPORT_URL       OUT VARCHAR2)
    IS
        v_impr_nbr    VARCHAR2(100) := page_value(P_IMPR_NBR);
        v_chpt_code   VARCHAR2(100) := page_value(P_CHPT_CODE);
        v_hrmnzd_code VARCHAR2(100) := page_value(P_HRMNZD_CODE);
        v_start_dt    DATE;
        v_end_dt      DATE;
    BEGIN
        FORMS_APX.CHECK_ERROR(IMPR_NBR_VALIDATION(P_IMPR_NBR => v_impr_nbr, P_CURR_PORT_CD => P_CURR_PORT_CD));
        FORMS_APX.CHECK_ERROR(CHPT_CODE_VALIDATION(P_CHPT_CODE => v_chpt_code));
        FORMS_APX.CHECK_ERROR(HRMNZD_CODE_VALIDATION(P_HRMNZD_CODE => v_hrmnzd_code, P_CHPT_CODE => v_chpt_code));
        v_start_dt := page_date(P_START_DT);
        v_end_dt   := page_date(P_END_DT);
        P_REPORT_URL := ard_link(p_start_dt        => TO_CHAR(v_start_dt, c_ard_date_format),
                                 p_end_dt          => TO_CHAR(v_end_dt, c_ard_date_format),
                                 p_final_tariff_cd => v_hrmnzd_code,
                                 p_chpt_code       => v_chpt_code,
                                 p_impr_nbr        => v_impr_nbr,
                                 p_curr_port_cd    => page_value(P_CURR_PORT_CD),
                                 p_module_name     => P_HERO_TITLE,
                                 p_report_no       => P_REPORT_NO);
    END PRINT_CHECK_VAL;

END SPSS8311;
/
SHOW ERRORS
