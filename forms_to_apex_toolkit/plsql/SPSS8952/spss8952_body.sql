-- =============================================================================
-- Package body: SPSS8952   (matches spss8952_spec.sql - f345 standard)
-- Source form : SPSS8952.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-12-16   (see the spec history)
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK, no V('...'),
--        parameters named after their binds without I_ / IO_ / O_; inside SQL every parameter is qualified with its
--        member name; identifiers <= 30 bytes. Common helpers: FORMS_APX.
-- Layout: PRIVATE HELPERS -> VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS -> BLOCK TOOLBAR -> PROGRAM UNITS.
-- Status: NOT COMPILED. The report: SPSS8952_ARD (plsql/SPSS8952).
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8952
AS
    c_all_ports        CONSTANT VARCHAR2(2)  := '99';         -- P_CURR_PORT_CD 99 = head office (all ports)
    -- ARD server settings in SC_PORT_SETTING (user decision 2026-11-25): SYSOBJ_ID 999, PORT_CD 99
    c_settings_object  CONSTANT VARCHAR2(10) := '999';
    c_msg_ard_setting  CONSTANT VARCHAR2(200) := 'إعداد خادم التقارير غير موجود في SC_PORT_SETTING (SYSOBJ_ID 999، PORT_CD 99): ';
    c_ard_function     CONSTANT VARCHAR2(60) := 'LIB_APX_USR.SPSS8952_ARD.ARD_SPSS8952';
    c_ard_date_format  CONSTANT VARCHAR2(20) := 'YYYY-MM-MI';  -- Hijri date text read by SPSS8952_ARD

    c_import           CONSTANT VARCHAR2(1)  := '1';          -- DCLTN_TYPE 1 وارد (DCLTN_TYPE_CD IN (1, 2))
    c_port_jeddah_new  CONSTANT VARCHAR2(2)  := '34';   -- PU CHECK_VAL: V_MFST_PORT_CD 34 -> 30
    c_port_jeddah      CONSTANT VARCHAR2(2)  := '30';
    -- spec D2: CHECK_LIST_VAL opened the LOV form filtered by the number; the Popup LOV is the list here
    c_msg_many         CONSTANT VARCHAR2(200) := 'اختر البيان من القائمة';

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

    -- DCLTN_NBR.WHEN-VALIDATE-ITEM: declarations of the number in the direction (1 = types 1, 2; 2 = the others)
    FUNCTION declaration_count (p_dcltn_nbr IN VARCHAR2, p_dcltn_type IN VARCHAR2, p_dcltn_isn IN VARCHAR2)
       RETURN NUMBER
    IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(d.dcltn_isn)
          INTO v_count
          FROM declarations d
         WHERE d.dcltn_nbr = declaration_count.p_dcltn_nbr
           AND (d.dcltn_isn = declaration_count.p_dcltn_isn OR declaration_count.p_dcltn_isn IS NULL)
           AND (   (declaration_count.p_dcltn_type = c_import AND d.dcltn_type_cd IN (1, 2))
                OR (declaration_count.p_dcltn_type = '2' AND d.dcltn_type_cd NOT IN (1, 2)));
        RETURN v_count;
    END declaration_count;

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

    -- Source: DCLTN_NBR.WHEN-VALIDATE-ITEM (see the spec, D2)
    FUNCTION DCLTN_NBR_VALIDATION (P_DCLTN_NBR    IN VARCHAR2,
                                   P_DCLTN_TYPE   IN VARCHAR2,
                                   P_DCLTN_ISN    IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_nbr   VARCHAR2(100) := page_value(P_DCLTN_NBR);
        v_type  VARCHAR2(10)  := page_value(P_DCLTN_TYPE);
        v_isn   VARCHAR2(100) := page_value(P_DCLTN_ISN);
        v_count NUMBER;
    BEGIN
        IF v_nbr IS NULL THEN
            RETURN NULL;
        END IF;
        IF v_isn IS NOT NULL AND declaration_count(v_nbr, v_type, v_isn) = 1 THEN
            RETURN NULL;   -- the declaration picked in the Popup LOV
        END IF;
        v_count := declaration_count(v_nbr, v_type, NULL);
        IF v_count = 0 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(1, 120);
        END IF;
        RETURN c_msg_many;   -- one or several: the declaration (ISN) comes from the list only
    END DCLTN_NBR_VALIDATION;

    -- =========================================================================
    -- BLOCK TOOLBAR
    -- =========================================================================

    -- Source: PU CHECK_VAL (see the spec, D2 / D3)
    PROCEDURE PRINT_CHECK_VAL (P_PORT_CD        IN  VARCHAR2,
                               P_START_DT       IN  VARCHAR2,
                               P_END_DT         IN  VARCHAR2,
                               P_DCLTN_NBR      IN  VARCHAR2,
                               P_DCLTN_ISN      IN  VARCHAR2,
                               P_DCLTN_TYPE     IN  VARCHAR2,
                               P_REPORT_NO      IN  VARCHAR2,
                               P_HERO_TITLE     IN  VARCHAR2,
                               P_CURR_PORT_CD   IN  VARCHAR2,
                               P_REPORT_URL     OUT VARCHAR2)
    IS
        v_mfst_port_cd VARCHAR2(100) := inspection_port(P_PORT_CD, P_CURR_PORT_CD);
        v_dcltn_isn    VARCHAR2(100) := page_value(P_DCLTN_ISN);
        v_start_dt     DATE := page_date(P_START_DT);
        v_end_dt       DATE := page_date(P_END_DT);
    BEGIN
        IF v_start_dt IS NOT NULL AND v_end_dt IS NOT NULL AND v_end_dt < v_start_dt THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(1, 50);   -- spec D3 (Forms: RAISE FORM_TRIGGER_FAILURE, no text)
        END IF;
        IF page_value(P_DCLTN_NBR) IS NULL THEN
            v_dcltn_isn := NULL;
        ELSE
            FORMS_APX.CHECK_ERROR(DCLTN_NBR_VALIDATION(P_DCLTN_NBR, P_DCLTN_TYPE, v_dcltn_isn));
        END IF;
        P_REPORT_URL := PRINT_SPSS8952_ARD(p_mfst_port_cd => v_mfst_port_cd,
                                           p_curr_port_cd => page_value(P_PORT_CD),
                                           p_start_dt     => TO_CHAR(v_start_dt, c_ard_date_format),
                                           p_end_dt       => TO_CHAR(v_end_dt, c_ard_date_format),
                                           p_dcltn_isn    => v_dcltn_isn,
                                           p_dcltn_type   => NVL(page_value(P_DCLTN_TYPE), c_import),
                                           p_module_name  => P_HERO_TITLE,
                                           p_report_no    => P_REPORT_NO);
    END PRINT_CHECK_VAL;

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================

    -- Source: REP.Run_Product(REPORTS, V_REPORT_FILE, SYNCHRONOUS, RUNTIME, FILESYSTEM, pl_id, NULL) - see the spec
    FUNCTION PRINT_SPSS8952_ARD (p_mfst_port_cd   IN VARCHAR2,
                                 p_curr_port_cd   IN VARCHAR2,
                                 p_start_dt       IN VARCHAR2,
                                 p_end_dt         IN VARCHAR2,
                                 p_dcltn_isn      IN VARCHAR2,
                                 p_dcltn_type     IN VARCHAR2,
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
               || ard_parameter(5, p_dcltn_isn)
               || ard_parameter(6, p_dcltn_type)
               || ard_parameter(7, p_module_name)
               || ard_parameter(8, p_report_no)
               || CHR(38) || 'DsName=' || UTL_URL.ESCAPE(v_dsname, TRUE, 'UTF-8');
    END PRINT_SPSS8952_ARD;

END SPSS8952;
/
SHOW ERRORS
