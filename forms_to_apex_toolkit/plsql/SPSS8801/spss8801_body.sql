-- =============================================================================
-- Package body: SPSS8801   (matches spss8801_spec.sql - f345 standard)
-- Source form : SPSS8801.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-12-15   (see the spec history)
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK, no V('...'),
--        parameters named after their binds without I_ / IO_ / O_; inside SQL every parameter is qualified with its
--        member name; identifiers <= 30 bytes. Common helpers: FORMS_APX.
-- Layout: PRIVATE HELPERS -> VERSION -> FORM LEVEL -> BLOCK TOOLBAR -> PROGRAM UNITS.
-- Status: NOT COMPILED. The report: SPSS8801_ARD (plsql/SPSS8801).
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8801
AS
    c_all_ports        CONSTANT VARCHAR2(2)  := '99';         -- P_CURR_PORT_CD 99 = head office (all ports)
    -- ARD server settings in SC_PORT_SETTING (user decision 2026-11-25): SYSOBJ_ID 999, PORT_CD 99
    c_settings_object  CONSTANT VARCHAR2(10) := '999';
    c_msg_ard_setting  CONSTANT VARCHAR2(200) := 'إعداد خادم التقارير غير موجود في SC_PORT_SETTING (SYSOBJ_ID 999، PORT_CD 99): ';
    c_ard_function     CONSTANT VARCHAR2(60) := 'LIB_APX_USR.SPSS8801_ARD.ARD_SPSS8801';
    c_ard_date_format  CONSTANT VARCHAR2(20) := 'YYYY-MM-MI';  -- Hijri date text read by SPSS8801_ARD

    -- Forms texts (PU CHECK_VAL)
    c_msg_no_rows      CONSTANT VARCHAR2(100) := 'لا يوجد سجلات تحقق المطلوب';
    c_msg_date         CONSTANT VARCHAR2(100) := 'يجب إدخال تاريخ البداية والنهاية';

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================

    -- a value of the page (LOV return / item): trimmed text, never TO_NUMBER - a LOV may return characters
    -- (user rule 2026-12-15); a NUMBER column compared with it converts the text side only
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

    -- Source: PU CHECK_VAL, the count before REP.Run_Product (spec D1: CHECK_VAL, not PRINT_CHECK_VAL): declarations
    --         with a sea delivery order, DCLTN_NBR not null, group / status / licence = NVL(:item, column) (a NULL
    --         column never matches, as in Forms), DCLTN_DT BETWEEN the two dates; no port filter (spec D3).
    FUNCTION declaration_count (p_dcltn_sta_cd   IN VARCHAR2,
                                p_grp_id         IN VARCHAR2,
                                p_lic_type       IN VARCHAR2,
                                p_lic_nbr        IN VARCHAR2,
                                p_start_dt       IN DATE,
                                p_end_dt         IN DATE)
       RETURN NUMBER
    IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(1)
          INTO v_count
          FROM dual
         WHERE EXISTS (SELECT 1
                         FROM declarations dcltn, sea_dlvy_orders sdo
                        WHERE sdo.port_cd = dcltn.port_cd
                          AND sdo.dcltn_isn = dcltn.dcltn_isn
                          AND dcltn.dcltn_nbr IS NOT NULL
                          AND dcltn.group_id = NVL(declaration_count.p_grp_id, dcltn.group_id)
                          AND dcltn.dcltn_sta_cd = NVL(declaration_count.p_dcltn_sta_cd, dcltn.dcltn_sta_cd)
                          AND dcltn.dcltn_dt BETWEEN declaration_count.p_start_dt AND declaration_count.p_end_dt
                          AND dcltn.lic_type = NVL(declaration_count.p_lic_type, dcltn.lic_type)
                          AND dcltn.lic_nbr = NVL(declaration_count.p_lic_nbr, dcltn.lic_nbr));
        RETURN v_count;
    END declaration_count;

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

    -- Source: PU CHECK_VAL (see the spec, D1)
    PROCEDURE PRINT_CHECK_VAL (P_PORT_CD        IN  VARCHAR2,
                               P_DCLTN_STA_CD   IN  VARCHAR2,
                               P_START_DT       IN  VARCHAR2,
                               P_END_DT         IN  VARCHAR2,
                               P_GRP_ID         IN  VARCHAR2,
                               P_LIC_TYPE       IN  VARCHAR2,
                               P_LIC_NBR        IN  VARCHAR2,
                               P_REPORT_NO      IN  VARCHAR2,
                               P_HERO_TITLE     IN  VARCHAR2,
                               P_CURR_PORT_CD   IN  VARCHAR2,
                               P_REPORT_URL     OUT VARCHAR2)
    IS
        -- P_CURR_PORT_CD := NVL(:P_PORT_CD, :PARAMETER.P_CURR_PORT_CD) (heading of the report only - spec D3)
        v_port_cd   VARCHAR2(100) := NVL(page_value(P_PORT_CD), page_value(P_CURR_PORT_CD));
        v_start_dt  DATE;
        v_end_dt    DATE;
    BEGIN
        -- PU CHECK_VAL: IF :START_DT IS NULL OR :END_DT IS NULL THEN STR.DISPALERT(...)
        IF TRIM(P_START_DT) IS NULL OR TRIM(P_END_DT) IS NULL THEN
            FORMS_APX.CHECK_ERROR(c_msg_date);
        END IF;
        v_start_dt := page_date(P_START_DT);
        v_end_dt   := page_date(P_END_DT);
        IF declaration_count(page_value(P_DCLTN_STA_CD), page_value(P_GRP_ID), page_value(P_LIC_TYPE),
                             page_value(P_LIC_NBR), v_start_dt, v_end_dt) = 0 THEN
            FORMS_APX.CHECK_ERROR(c_msg_no_rows);
        END IF;
        P_REPORT_URL := PRINT_SPSS8801_ARD(p_curr_port_cd => v_port_cd,
                                           p_start_dt     => TO_CHAR(v_start_dt, c_ard_date_format),
                                           p_end_dt       => TO_CHAR(v_end_dt, c_ard_date_format),
                                           p_dcltn_sta_cd => page_value(P_DCLTN_STA_CD),
                                           p_grp_id       => page_value(P_GRP_ID),
                                           p_lic_type     => page_value(P_LIC_TYPE),
                                           p_lic_nbr      => page_value(P_LIC_NBR),
                                           p_module_name  => P_HERO_TITLE,
                                           p_report_no    => P_REPORT_NO);
    END PRINT_CHECK_VAL;

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================

    -- Source: REP.Run_Product(REPORTS, V_REPORT_FILE, SYNCHRONOUS, RUNTIME, FILESYSTEM, pl_id, NULL) - see the spec
    FUNCTION PRINT_SPSS8801_ARD (p_curr_port_cd   IN VARCHAR2,
                                 p_start_dt       IN VARCHAR2,
                                 p_end_dt         IN VARCHAR2,
                                 p_dcltn_sta_cd   IN VARCHAR2,
                                 p_grp_id         IN VARCHAR2,
                                 p_lic_type       IN VARCHAR2,
                                 p_lic_nbr        IN VARCHAR2,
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
               || ard_parameter(2, p_start_dt)
               || ard_parameter(3, p_end_dt)
               || ard_parameter(4, p_dcltn_sta_cd)
               || ard_parameter(5, p_grp_id)
               || ard_parameter(6, p_lic_type)
               || ard_parameter(7, p_lic_nbr)
               || ard_parameter(8, p_module_name)
               || ard_parameter(9, p_report_no)
               || CHR(38) || 'DsName=' || UTL_URL.ESCAPE(v_dsname, TRUE, 'UTF-8');
    END PRINT_SPSS8801_ARD;

END SPSS8801;
/
SHOW ERRORS
