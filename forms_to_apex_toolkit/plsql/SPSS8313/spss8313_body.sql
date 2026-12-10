-- =============================================================================
-- Package body: SPSS8313   (matches spss8313_spec.sql - f345 standard)
-- Source form : SPSS8313.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-12-10   (see the spec history)
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK, no V('...'),
--        parameters named after their binds without I_ / IO_ / O_; inside SQL every parameter is qualified with its
--        member name; identifiers <= 30 bytes. Common helpers: FORMS_APX.
-- Layout: PRIVATE HELPERS -> VERSION -> FORM LEVEL -> BLOCK TOOLBAR.
-- Status: NOT COMPILED. The report: SPSS8313_ARD (plsql/SPSS8313).
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8313
AS
    c_all_ports        CONSTANT VARCHAR2(2)  := '99';
    -- ARD server settings in SC_PORT_SETTING (user decision 2026-11-25): SYSOBJ_ID 999, PORT_CD 99
    c_settings_object  CONSTANT VARCHAR2(10) := '999';
    c_msg_ard_setting  CONSTANT VARCHAR2(200) := 'إعداد خادم التقارير غير موجود في SC_PORT_SETTING (SYSOBJ_ID 999، PORT_CD 99): ';
    c_ard_function     CONSTANT VARCHAR2(60) := 'LIB_APX_USR.SPSS8313_ARD.ARD_SPSS8313';
    c_ard_date_format  CONSTANT VARCHAR2(20) := 'YYYY-MM-MI';  -- date text read by SPSS8313_ARD

    c_msg_end_dt       CONSTANT VARCHAR2(100) := 'يجب إدخال تاريخ النهاية';
    c_no_details       CONSTANT VARCHAR2(1)   := '0';   -- :P_DETAILS of CHECK_VAL (no item; RDF initial 0 - spec D4)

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
    -- SPSS8313_ARD.ARD_SPSS8313, parameters in the order of SPSS8313_ARD_spec.sql: 1 START_DT, 2 END_DT ('YYYY-MM-MI'),
    -- 3 P_DETAILS, 4 P_OWNER_NAME, 5 P_CURR_PORT_CD, 6 P_MODULE_NAME, 7 P_REPORT_NO. Not sent: DESTYPE, PARAMFORM,
    -- PRINTJOB, MAXIMIZE, ORACLE_SHUTDOWN (Reports options), P_FINAL_TARIFF_CD / P_CHPT_CODE / P_IMPR_NBR (not in Q_1).
    -- ARD_URL / ARD_DSNAME: SC_PORT_SETTING (SYSOBJ_ID 999, PORT_CD 99).
    FUNCTION ard_link (p_start_dt        IN VARCHAR2,
                       p_end_dt          IN VARCHAR2,
                       p_details         IN VARCHAR2,
                       p_owner_name      IN VARCHAR2,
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
               || ard_parameter(3, p_details)
               || ard_parameter(4, p_owner_name)
               || ard_parameter(5, p_curr_port_cd)
               || ard_parameter(6, p_module_name)
               || ard_parameter(7, p_report_no)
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
    -- BLOCK TOOLBAR
    -- =========================================================================

    -- Source: PU CHECK_VAL (see the spec, D1 / D2 / D4)
    PROCEDURE PRINT_CHECK_VAL (P_USE_START_DT     IN  VARCHAR2,
                               P_START_DT         IN  VARCHAR2,
                               P_END_DT           IN  VARCHAR2,
                               P_REPORT_NO        IN  VARCHAR2,
                               P_HERO_TITLE       IN  VARCHAR2,
                               P_CURR_PORT_CD     IN  VARCHAR2,
                               P_REPORT_URL       OUT VARCHAR2)
    IS
        v_start_dt        DATE;
        v_end_dt          DATE;
    BEGIN
        IF page_value(P_USE_START_DT) = '1' THEN   -- CHECK_BOX475 = 0 cleared START_DT
            v_start_dt := page_date(P_START_DT);
        END IF;
        v_end_dt := page_date(P_END_DT);
        IF v_end_dt IS NULL THEN
            FORMS_APX.CHECK_ERROR(c_msg_end_dt);
        END IF;
        P_REPORT_URL := ard_link(p_start_dt        => TO_CHAR(v_start_dt, c_ard_date_format),
                                 p_end_dt          => TO_CHAR(v_end_dt, c_ard_date_format),
                                 p_details         => c_no_details,
                                 p_owner_name      => NULL,
                                 p_curr_port_cd    => page_value(P_CURR_PORT_CD),
                                 p_module_name     => P_HERO_TITLE,
                                 p_report_no       => P_REPORT_NO);
    END PRINT_CHECK_VAL;

END SPSS8313;
/
SHOW ERRORS
