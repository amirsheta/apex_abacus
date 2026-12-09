-- =============================================================================
-- Package body: SPSS8116   (matches spss8116_spec.sql - f345 standard)
-- Source form : SPSS8116.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-12-09   (see the spec history)
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK, no V('...'),
--        parameters named after their binds without I_ / IO_ / O_; inside SQL every parameter is qualified with its
--        member name; identifiers <= 30 bytes. Common helpers: FORMS_APX.
-- Layout: PRIVATE HELPERS -> VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS -> BLOCK TOOLBAR -> PROGRAM UNITS.
-- Status: NOT COMPILED. The report: SPSS8116_ARD (plsql/SPSS2110).
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8116
AS
    c_all_ports        CONSTANT VARCHAR2(2)  := '99';         -- P_CURR_PORT_CD 99 = head office (all ports)
    -- ARD server settings in SC_PORT_SETTING (user decision 2026-11-25): SYSOBJ_ID 999, PORT_CD 99
    c_settings_object  CONSTANT VARCHAR2(10) := '999';
    c_msg_ard_setting  CONSTANT VARCHAR2(200) := 'إعداد خادم التقارير غير موجود في SC_PORT_SETTING (SYSOBJ_ID 999، PORT_CD 99): ';
    c_ard_function     CONSTANT VARCHAR2(60) := 'LIB_APX_USR.SPSS8116_ARD.ARD_SPSS8116';
    c_ard_date_format  CONSTANT VARCHAR2(20) := 'YYYY-MM-MI';  -- date text read by SPSS8116_ARD
    c_number_pattern   CONSTANT VARCHAR2(20) := '^[0-9]+$';

    -- Forms texts (PU CHECK_VAL / CALL_LOV_VSSL_MFSTS)
    c_msg_port         CONSTANT VARCHAR2(100) := 'يجب اختيار الجمرك ';
    c_msg_port_code    CONSTANT VARCHAR2(100) := 'رمز الجمرك غير صحيح';
    c_msg_mfst_type    CONSTANT VARCHAR2(100) := 'يجب اختيار نوع المنفست من القائمة ';
    c_msg_mfst_dt      CONSTANT VARCHAR2(100) := ' يجب إدخال رقم وتاريخ المانفيست ';
    c_msg_no_rows      CONSTANT VARCHAR2(100) := 'لا يوجد سجلات تحقق المطلوب';

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================

    -- a typed number: the number, or NULL when it is empty or not digits only
    FUNCTION number_or_null (p_value IN VARCHAR2)
       RETURN NUMBER
    IS
    BEGIN
        RETURN CASE WHEN REGEXP_LIKE(TRIM(p_value), c_number_pattern) THEN TO_NUMBER(TRIM(p_value)) END;
    END number_or_null;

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

    -- Source: PU CHECK_VAL, the count before REP.Run_Product (as in Forms: the joins of the report query Q_1)
    FUNCTION manifest_count (p_port_cd   IN NUMBER,
                             p_mfst_type IN NUMBER,
                             p_mfst_nbr  IN NUMBER,
                             p_mfst_dt   IN DATE)
       RETURN NUMBER
    IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(1)
          INTO v_count
          FROM dual
         WHERE EXISTS (SELECT vmf.mfst_dt
                         FROM vssl_mfsts vmf, ships sp, countries cnt, shpg_agnts spa
                        WHERE vmf.port_cd = sp.port_cd
                          AND vmf.ship_cd = sp.ship_cd
                          AND sp.ntly_ctry_cd = cnt.ctry_cd
                          AND vmf.shpg_agnt_nbr = spa.shpg_agnt_nbr
                          AND vmf.mfst_type = manifest_count.p_mfst_type
                          AND vmf.port_cd = manifest_count.p_port_cd
                          AND vmf.mfst_nbr = manifest_count.p_mfst_nbr
                          AND vmf.mfst_dt = manifest_count.p_mfst_dt);
        RETURN v_count;
    END manifest_count;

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
        v_curr_port_cd NUMBER := number_or_null(P_CURR_PORT_CD);
    BEGIN
        P_REPORT_NO      := FORMS_APX.REPORT_NUMBER(P_MODULE_ID => P_MODULE_ID);
        P_CURR_PORT_NAME := NULL;
        SELECT p.port_name
          INTO WHEN_NEW_FORM_INSTANCE.P_CURR_PORT_NAME
          FROM sd_ports p
         WHERE p.port_cd = v_curr_port_cd;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            NULL;   -- SUGGESTION: Forms stopped with ORA-01403 on an unknown port; here the name stays empty
    END WHEN_NEW_FORM_INSTANCE;

    -- =========================================================================
    -- BLOCK CALLING_PARAMETERS
    -- =========================================================================

    -- Source: CALLING_PARAMETERS.P_PORT_CD.WHEN-VALIDATE-ITEM (see the spec)
    FUNCTION P_PORT_CD_VALIDATION (P_PORT_CD IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_port_cd NUMBER := number_or_null(P_PORT_CD);
        v_count   NUMBER;
    BEGIN
        IF TRIM(P_PORT_CD) IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(*)
          INTO v_count
          FROM sd_ports p
         WHERE p.port_cd = v_port_cd;
        RETURN CASE WHEN v_count = 0 THEN c_msg_port_code END;
    END P_PORT_CD_VALIDATION;

    -- =========================================================================
    -- BLOCK TOOLBAR
    -- =========================================================================

    -- Source: PU CHECK_VAL (see the spec, D1)
    PROCEDURE PRINT_CHECK_VAL (P_PORT_CD        IN  VARCHAR2,
                               P_MFST_TYPE      IN  VARCHAR2,
                               P_MFST_NBR       IN  VARCHAR2,
                               P_START_DT       IN  VARCHAR2,
                               P_REPORT_NO      IN  VARCHAR2,
                               P_HERO_TITLE     IN  VARCHAR2,
                               P_CURR_PORT_CD   IN  VARCHAR2,
                               P_REPORT_URL     OUT VARCHAR2)
    IS
        v_start_dt  DATE;
    BEGIN
        IF P_START_DT IS NULL OR number_or_null(P_MFST_NBR) IS NULL THEN
            FORMS_APX.CHECK_ERROR(c_msg_mfst_dt);
        END IF;
        -- Forms counts with :P_PORT_CD (empty port -> no rows); the page asks for it (spec D3)
        IF TRIM(P_PORT_CD) IS NULL THEN
            FORMS_APX.CHECK_ERROR(c_msg_port);
        END IF;
        FORMS_APX.CHECK_ERROR(P_PORT_CD_VALIDATION(P_PORT_CD => P_PORT_CD));
        IF number_or_null(P_MFST_TYPE) IS NULL THEN
            FORMS_APX.CHECK_ERROR(c_msg_mfst_type);
        END IF;
        v_start_dt := page_date(P_START_DT);
        IF manifest_count(number_or_null(P_PORT_CD), number_or_null(P_MFST_TYPE), number_or_null(P_MFST_NBR),
                          v_start_dt) = 0 THEN
            FORMS_APX.CHECK_ERROR(c_msg_no_rows);
        END IF;
        -- P_CURR_PORT_CD := NVL(:P_PORT_CD, :PARAMETER.P_CURR_PORT_CD): the port is required here, so = P_PORT_CD
        P_REPORT_URL := PRINT_SPSS8116_ARD(p_port_cd      => TO_CHAR(number_or_null(P_PORT_CD)),
                                           p_mfst_type    => TO_CHAR(number_or_null(P_MFST_TYPE)),
                                           p_mfst_nbr     => TO_CHAR(number_or_null(P_MFST_NBR)),
                                           p_mfst_dt      => TO_CHAR(v_start_dt, c_ard_date_format),
                                           p_curr_port_cd => TO_CHAR(NVL(number_or_null(P_PORT_CD),
                                                                         number_or_null(P_CURR_PORT_CD))),
                                           p_module_name  => P_HERO_TITLE,
                                           p_report_no    => P_REPORT_NO);
    END PRINT_CHECK_VAL;

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================

    -- Source: REP.Run_Product(REPORTS, V_REPORT_FILE, SYNCHRONOUS, RUNTIME, FILESYSTEM, pl_id, NULL) - see the spec
    FUNCTION PRINT_SPSS8116_ARD (p_port_cd       IN VARCHAR2,
                                 p_mfst_type     IN VARCHAR2,
                                 p_mfst_nbr      IN VARCHAR2,
                                 p_mfst_dt       IN VARCHAR2,
                                 p_curr_port_cd  IN VARCHAR2,
                                 p_module_name   IN VARCHAR2,
                                 p_report_no     IN VARCHAR2)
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
               || ard_parameter(2, p_mfst_type)
               || ard_parameter(3, p_mfst_nbr)
               || ard_parameter(4, p_mfst_dt)
               || ard_parameter(5, p_curr_port_cd)
               || ard_parameter(6, p_module_name)
               || ard_parameter(7, p_report_no)
               || CHR(38) || 'DsName=' || UTL_URL.ESCAPE(v_dsname, TRUE, 'UTF-8');
    END PRINT_SPSS8116_ARD;

END SPSS8116;
/
SHOW ERRORS
