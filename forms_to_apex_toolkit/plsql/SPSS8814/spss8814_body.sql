-- =============================================================================
-- Package body: SPSS8814   (matches spss8814_spec.sql - f345 standard)
-- Source form : SPSS8814.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-12-16   (see the spec history)
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK, no V('...'),
--        parameters named after their binds without I_ / IO_ / O_; inside SQL every parameter is qualified with its
--        member name; identifiers <= 30 bytes. Common helpers: FORMS_APX.
-- Layout: PRIVATE HELPERS -> VERSION -> FORM LEVEL -> BLOCK TOOLBAR -> PROGRAM UNITS.
-- Status: NOT COMPILED. The report: SPSS8814_ARD (plsql/SPSS8814).
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8814
AS
    c_all_ports        CONSTANT VARCHAR2(2)  := '99';         -- P_CURR_PORT_CD 99 = head office (all ports)
    -- ARD server settings in SC_PORT_SETTING (user decision 2026-11-25): SYSOBJ_ID 999, PORT_CD 99
    c_settings_object  CONSTANT VARCHAR2(10) := '999';
    c_msg_ard_setting  CONSTANT VARCHAR2(200) := 'إعداد خادم التقارير غير موجود في SC_PORT_SETTING (SYSOBJ_ID 999، PORT_CD 99): ';
    c_ard_function     CONSTANT VARCHAR2(60) := 'LIB_APX_USR.SPSS8814_ARD.ARD_SPSS8814';
    c_ard_date_format  CONSTANT VARCHAR2(20) := 'YYYY-MM-MI';  -- Hijri date text read by SPSS8814_ARD

    -- Forms texts (PU CHECK_VAL)
    c_msg_date         CONSTANT VARCHAR2(100) := 'الرجاء تحديد تاريخ البداية والنهاية أولاً';
    -- Forms ran nothing and said nothing when V_COUNT = 0 (spec D5); the page needs a message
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
                                      P_PORT             OUT VARCHAR2,
                                      P_PORT_NAME        OUT VARCHAR2,
                                      P_CURR_PORT_NAME   OUT VARCHAR2,
                                      P_MODULE_ID        IN  VARCHAR2,
                                      P_CURR_PORT_CD     IN  VARCHAR2)
    IS
        v_curr_port_cd VARCHAR2(100) := page_value(P_CURR_PORT_CD);
    BEGIN
        P_REPORT_NO      := FORMS_APX.REPORT_NUMBER(P_MODULE_ID => P_MODULE_ID);
        P_CURR_PORT_NAME := NULL;
        P_PORT_NAME      := NULL;
        P_PORT := TO_CHAR(v_curr_port_cd);   -- :port := TO_CHAR(:parameter.P_CURR_PORT_CD) (head office too)
        SELECT p.port_name
          INTO WHEN_NEW_FORM_INSTANCE.P_CURR_PORT_NAME
          FROM sd_ports p
         WHERE p.port_cd = v_curr_port_cd;
        P_PORT_NAME := P_CURR_PORT_NAME;   -- list text of the default element of PORT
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

    -- Source: PU CHECK_VAL / PU PRINT_CHECK_VAL (see the spec, D1)
    PROCEDURE PRINT_CHECK_VAL (P_PORT           IN  VARCHAR2,
                               P_START_DT       IN  VARCHAR2,
                               P_END_DT         IN  VARCHAR2,
                               P_REPORT_NO      IN  VARCHAR2,
                               P_HERO_TITLE     IN  VARCHAR2,
                               P_CURR_PORT_CD   IN  VARCHAR2,
                               P_REPORT_URL     OUT VARCHAR2)
    IS
        -- P_CURR_PORT_CD := :PORT; outside head office PORT is hidden and holds the user port (an emptied
        -- port at head office sends 99 as the default of :port - spec D2)
        v_port_cd   VARCHAR2(100) := CASE WHEN PORT_IS_VISIBLE(P_CURR_PORT_CD => P_CURR_PORT_CD)
                                   THEN NVL(page_value(P_PORT), NVL(page_value(P_CURR_PORT_CD), c_all_ports))
                                   ELSE page_value(P_CURR_PORT_CD) END;
        v_start_dt  DATE;
        v_end_dt    DATE;
        v_count     NUMBER;
    BEGIN
        -- PU CHECK_VAL: IF :START_DT IS NULL OR :END_DT IS NULL THEN MESSAGE('الرجاء تحديد تاريخ البداية والنهاية أولاً')
        IF TRIM(P_START_DT) IS NULL OR TRIM(P_END_DT) IS NULL THEN
            FORMS_APX.CHECK_ERROR(c_msg_date);
        END IF;
        v_start_dt := page_date(P_START_DT);
        v_end_dt   := page_date(P_END_DT);
        -- no end >= start check in the form (spec D3); the Hijri dates go to SPSS8814_ARD as YYYY-MM-MI text
        -- PU CHECK_VAL: SELECT COUNT(1) INTO V_COUNT FROM DUAL WHERE EXISTS (DCLTN_GATE_TRANS of :PORT in the period)
        SELECT COUNT(1)
          INTO v_count
          FROM dual
         WHERE EXISTS (SELECT 1
                         FROM dcltn_gate_trans dgt
                        WHERE dgt.port_cd = v_port_cd
                          AND dgt.clrnc_dt BETWEEN v_start_dt AND v_end_dt);
        IF v_count = 0 THEN
            FORMS_APX.CHECK_ERROR(c_msg_no_rows);
        END IF;
        P_REPORT_URL := PRINT_SPSS8814_ARD(p_port_cd      => v_port_cd,
                                           p_start_dt     => TO_CHAR(v_start_dt, c_ard_date_format),
                                           p_end_dt       => TO_CHAR(v_end_dt, c_ard_date_format),
                                           p_module_name  => P_HERO_TITLE,
                                           p_report_no    => P_REPORT_NO);
    END PRINT_CHECK_VAL;

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================

    -- Source: REP.Run_Product(REPORTS, V_REPORT_FILE, SYNCHRONOUS, RUNTIME, FILESYSTEM, pl_id, NULL) - see the spec
    FUNCTION PRINT_SPSS8814_ARD (p_port_cd        IN VARCHAR2,
                                 p_start_dt       IN VARCHAR2,
                                 p_end_dt         IN VARCHAR2,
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
               || ard_parameter(1, p_port_cd)
               || ard_parameter(2, p_start_dt)
               || ard_parameter(3, p_end_dt)
               || ard_parameter(4, p_module_name)
               || ard_parameter(5, p_report_no)
               || CHR(38) || 'DsName=' || UTL_URL.ESCAPE(v_dsname, TRUE, 'UTF-8');
    END PRINT_SPSS8814_ARD;

END SPSS8814;
/
SHOW ERRORS
