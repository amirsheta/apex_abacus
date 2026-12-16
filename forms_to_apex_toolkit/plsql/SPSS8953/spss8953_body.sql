-- =============================================================================
-- Package body: SPSS8953   (matches spss8953_spec.sql - f345 standard)
-- Source form : SPSS8953.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-12-16   (see the spec history)
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK, no V('...'),
--        parameters named after their binds without I_ / IO_ / O_; inside SQL every parameter is qualified with its
--        member name; identifiers <= 30 bytes. Common helpers: FORMS_APX.
-- Layout: PRIVATE HELPERS -> VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS -> BLOCK TOOLBAR -> PROGRAM UNITS.
-- Status: NOT COMPILED. The report: SPSS8953_ARD (plsql/SPSS8953).
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8953
AS
    c_all_ports        CONSTANT VARCHAR2(2)  := '99';         -- P_CURR_PORT_CD 99 = head office (all ports)
    -- ARD server settings in SC_PORT_SETTING (user decision 2026-11-25): SYSOBJ_ID 999, PORT_CD 99
    c_settings_object  CONSTANT VARCHAR2(10) := '999';
    c_msg_ard_setting  CONSTANT VARCHAR2(200) := 'إعداد خادم التقارير غير موجود في SC_PORT_SETTING (SYSOBJ_ID 999، PORT_CD 99): ';
    c_ard_function     CONSTANT VARCHAR2(60) := 'LIB_APX_USR.SPSS8953_ARD.ARD_SPSS8953';
    c_ard_date_format  CONSTANT VARCHAR2(20) := 'YYYY-MM-MI';  -- Hijri date text read by SPSS8953_ARD

    c_port_jeddah_new  CONSTANT VARCHAR2(2)  := '34';   -- PU CHECK_VAL: V_MFST_PORT_CD 34 -> 30
    c_port_jeddah      CONSTANT VARCHAR2(2)  := '30';
    c_msg_no_rows      CONSTANT VARCHAR2(200) := 'لا يوجد سجلات تحقق المطلوب';   -- CHECK_VAL V_COUNT = 0

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================

    -- a value of the page (LOV return / item): trimmed text, never TO_NUMBER - a LOV may return characters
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

    -- PU CHECK_VAL: head office -> :P_PORT_CD (may be empty), else P_CURR_PORT_CD; 34 -> 30 (V_MFST_PORT_CD)
    FUNCTION inspection_port (p_port_cd IN VARCHAR2, p_curr_port_cd IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_port VARCHAR2(100) := CASE WHEN NVL(page_value(p_curr_port_cd), c_all_ports) = c_all_ports
                                     THEN page_value(p_port_cd) ELSE page_value(p_curr_port_cd) END;
    BEGIN
        RETURN CASE WHEN v_port = c_port_jeddah_new THEN c_port_jeddah ELSE v_port END;
    END inspection_port;

    -- PU CHECK_VAL V_COUNT (spec D2): X-ray inspections of the inspector in the period (RDF Q_1 filters)
    FUNCTION inspection_count (p_user_id IN VARCHAR2, p_start_dt IN DATE, p_end_dt IN DATE, p_mfst_port_cd IN VARCHAR2)
       RETURN NUMBER
    IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(1)
          INTO v_count
          FROM DUAL
         WHERE EXISTS (SELECT 1
                         FROM vssl_cntnr_inspcts vci
                        WHERE vci.user_id = inspection_count.p_user_id
                          AND vci.inspct_actn_cd = 1
                          AND vci.mfst_type IN (1, 2)
                          AND vci.inspct_actn_date BETWEEN inspection_count.p_start_dt AND inspection_count.p_end_dt
                          AND vci.port_cd = inspection_count.p_mfst_port_cd);
        RETURN v_count;
    END inspection_count;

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
        P_PORT_CD := v_curr_port_cd;   -- hidden; :P_PORT_CD := :PARAMETER.P_CURR_PORT_CD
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
    -- BLOCK CALLING_PARAMETERS
    -- =========================================================================

    -- Source: P_USER_ID.WHEN-VALIDATE-ITEM (see the spec)
    FUNCTION USER_ID_VALIDATION (P_USER_ID IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_user  VARCHAR2(100) := page_value(P_USER_ID);
        v_count NUMBER;
    BEGIN
        IF v_user IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(1)
          INTO v_count
          FROM sc_users u
         WHERE u.user_id = v_user
           AND u.user_id IN (SELECT g.user_id FROM insptr_grps g WHERE g.user_id = v_user);
        IF v_count = 0 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(1, 120);
        END IF;
        RETURN NULL;
    END USER_ID_VALIDATION;

    -- =========================================================================
    -- BLOCK TOOLBAR
    -- =========================================================================

    -- Source: PU CHECK_VAL (see the spec, D2)
    PROCEDURE PRINT_CHECK_VAL (P_PORT_CD        IN  VARCHAR2,
                               P_START_DT       IN  VARCHAR2,
                               P_END_DT         IN  VARCHAR2,
                               P_USER_ID        IN  VARCHAR2,
                               P_REPORT_NO      IN  VARCHAR2,
                               P_HERO_TITLE     IN  VARCHAR2,
                               P_CURR_PORT_CD   IN  VARCHAR2,
                               P_REPORT_URL     OUT VARCHAR2)
    IS
        v_mfst_port_cd VARCHAR2(100) := inspection_port(P_PORT_CD, P_CURR_PORT_CD);
        v_user_id      VARCHAR2(100) := page_value(P_USER_ID);
        v_start_dt     DATE := page_date(P_START_DT);
        v_end_dt       DATE := page_date(P_END_DT);
    BEGIN
        IF v_start_dt IS NOT NULL AND v_end_dt IS NOT NULL AND v_end_dt < v_start_dt THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(1, 50);
        END IF;
        IF v_user_id IS NULL THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(1, 120);
        END IF;
        FORMS_APX.CHECK_ERROR(USER_ID_VALIDATION(v_user_id));
        IF inspection_count(v_user_id, v_start_dt, v_end_dt, v_mfst_port_cd) = 0 THEN
            FORMS_APX.CHECK_ERROR(c_msg_no_rows);
        END IF;
        P_REPORT_URL := PRINT_SPSS8953_ARD(p_mfst_port_cd => v_mfst_port_cd,
                                           p_curr_port_cd => page_value(P_PORT_CD),
                                           p_start_dt     => TO_CHAR(v_start_dt, c_ard_date_format),
                                           p_end_dt       => TO_CHAR(v_end_dt, c_ard_date_format),
                                           p_user_id      => v_user_id,
                                           p_module_name  => P_HERO_TITLE,
                                           p_report_no    => P_REPORT_NO);
    END PRINT_CHECK_VAL;

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================

    -- Source: REP.Run_Product(REPORTS, V_REPORT_FILE, SYNCHRONOUS, RUNTIME, FILESYSTEM, pl_id, NULL) - see the spec
    FUNCTION PRINT_SPSS8953_ARD (p_mfst_port_cd   IN VARCHAR2,
                                 p_curr_port_cd   IN VARCHAR2,
                                 p_start_dt       IN VARCHAR2,
                                 p_end_dt         IN VARCHAR2,
                                 p_user_id        IN VARCHAR2,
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
               || ard_parameter(1, p_mfst_port_cd)
               || ard_parameter(2, p_curr_port_cd)
               || ard_parameter(3, p_start_dt)
               || ard_parameter(4, p_end_dt)
               || ard_parameter(5, p_user_id)
               || ard_parameter(6, p_module_name)
               || ard_parameter(7, p_report_no)
               || CHR(38) || 'DsName=' || UTL_URL.ESCAPE(v_dsname, TRUE, 'UTF-8');
    END PRINT_SPSS8953_ARD;

END SPSS8953;
/
SHOW ERRORS
