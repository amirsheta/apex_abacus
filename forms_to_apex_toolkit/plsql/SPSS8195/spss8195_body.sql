-- =============================================================================
-- Package body: SPSS8195   (matches spss8195_spec.sql - f345 standard)
-- Source form : SPSS8195.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-12-09   (see the spec history)
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK, no V('...'),
--        parameters named after their binds without I_ / IO_ / O_; inside SQL every parameter is qualified with its
--        member name; identifiers <= 30 bytes. Common helpers: FORMS_APX.
-- Layout: PRIVATE HELPERS -> VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS -> BLOCK TOOLBAR -> PROGRAM UNITS.
-- Status: NOT COMPILED. The report: SPSS8195_ARD (plsql/SPSS8195).
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8195
AS
    c_all_ports        CONSTANT VARCHAR2(2)  := '99';         -- P_CURR_PORT_CD 99 = head office (all ports)
    c_settings_object  CONSTANT VARCHAR2(10) := '999';
    c_msg_ard_setting  CONSTANT VARCHAR2(200) := 'إعداد خادم التقارير غير موجود في SC_PORT_SETTING (SYSOBJ_ID 999، PORT_CD 99): ';
    c_ard_function     CONSTANT VARCHAR2(60) := 'LIB_APX_USR.SPSS8195_ARD.ARD_SPSS8195';
    c_ard_date_format  CONSTANT VARCHAR2(20) := 'YYYY-MM-MI';  -- date text read by SPSS8195_ARD

    -- Forms texts (WHEN-VALIDATE-ITEM triggers, PU CHECK_VALUE)
    c_msg_port_code    CONSTANT VARCHAR2(100) := 'رمز الجمرك غير صحيح';
    c_msg_vessel_name  CONSTANT VARCHAR2(200) := 'اسم الباخرة المدخل غير موجود. أدخل الاسم الصحيح أو استخدم القائمة المرفقة';
    c_msg_country      CONSTANT VARCHAR2(200) := 'رمز الدولة المدخل غير صحيح. أدخل الرمز الصحيح أو استخدم القائمة المرفقة';
    c_msg_imo          CONSTANT VARCHAR2(200) := 'رقم IMO الباخرة المدخل غير موجود. أدخل الرقم الصحيح أو استخدم القائمة المرفقة';
    c_msg_no_rows      CONSTANT VARCHAR2(100) := 'لا يوجد سجلات تحقق المطلوب';
    c_active_country   CONSTANT NUMBER := 1;          -- COUNTRIES.CTRY_STATUS

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================

    -- a value of the page (LOV return, item): trimmed text, never TO_NUMBER (user rule 2026-12-09)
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

    -- Source: V_STD := '%' || STR.STRFORMAT(:VSSL_ARBC_NAME) || '%'  (STR.StrFormat(x) = STR_DB.StrFormat(x, 0),
    --         CIC_LIB.pld, as SPSS1100 / IMPR1110); NULL name -> NULL (no filter)
    FUNCTION standard_name_pattern (p_name IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        IF TRIM(p_name) IS NULL THEN
            RETURN NULL;
        END IF;
        RETURN '%' || STR_DB.STRFORMAT(p_name, 0) || '%';
    END standard_name_pattern;

    -- ardpdf parameter: &P_PARAMETER<n>=<value>, URL-escaped (UTF-8)
    FUNCTION ard_parameter (p_n IN PLS_INTEGER, p_value IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        RETURN CHR(38) || 'P_PARAMETER' || p_n || '=' || UTL_URL.ESCAPE(p_value, TRUE, 'UTF-8');
    END ard_parameter;

    -- Source: PU CHECK_VALUE, SELECT count(1) ... WHERE EXISTS (Q_1 of the RDF, same filter)
    FUNCTION manifests_exist (p_std_name     IN VARCHAR2,
                              p_ntly_ctry_cd IN VARCHAR2,
                              p_imo          IN VARCHAR2,
                              p_from         IN DATE,
                              p_to           IN DATE)
       RETURN BOOLEAN
    IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(1)
          INTO v_count
          FROM dual
         WHERE EXISTS (SELECT 1
                         FROM vssl_mfsts_cd vm, ships_cd shp
                        WHERE shp.port_cd = vm.port_cd
                          AND shp.ship_cd = vm.ship_cd
                          AND (   manifests_exist.p_from IS NULL
                               OR vm.arrvl_dt BETWEEN manifests_exist.p_from AND manifests_exist.p_to
                               OR vm.dptr_dt BETWEEN manifests_exist.p_from AND manifests_exist.p_to)
                          AND (manifests_exist.p_std_name IS NULL OR shp.vssl_std_name LIKE manifests_exist.p_std_name)
                          AND (manifests_exist.p_ntly_ctry_cd IS NULL OR shp.ntly_ctry_cd = manifests_exist.p_ntly_ctry_cd)
                          AND (manifests_exist.p_imo IS NULL OR shp.imo_cd = manifests_exist.p_imo));
        RETURN v_count > 0;
    END manifests_exist;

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

    -- Source: WHEN-NEW-FORM-INSTANCE + WHEN-CREATE-RECORD + P_PORT_CD.POST-CHANGE (see the spec)
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_REPORT_NO        OUT VARCHAR2,
                                      P_PORT_CD          OUT VARCHAR2,
                                      P_PORT_NAME        OUT VARCHAR2,
                                      P_MODULE_ID        IN  VARCHAR2,
                                      P_CURR_PORT_CD     IN  VARCHAR2)
    IS
    BEGIN
        P_REPORT_NO := FORMS_APX.REPORT_NUMBER(P_MODULE_ID => P_MODULE_ID);
        P_PORT_CD   := page_value(P_CURR_PORT_CD);
        P_PORT_NAME := NULL;
        SELECT p.port_name
          INTO WHEN_NEW_FORM_INSTANCE.P_PORT_NAME
          FROM sd_ports p
         WHERE p.port_cd = WHEN_NEW_FORM_INSTANCE.P_PORT_CD;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            NULL;   -- POST-CHANGE: NO_DATA_FOUND -> NULL
    END WHEN_NEW_FORM_INSTANCE;

    FUNCTION PORT_IS_CHANGEABLE (P_CURR_PORT_CD IN VARCHAR2)
       RETURN BOOLEAN
    IS
    BEGIN
        RETURN NVL(page_value(P_CURR_PORT_CD), c_all_ports) = c_all_ports;
    END PORT_IS_CHANGEABLE;

    -- =========================================================================
    -- BLOCK CALLING_PARAMETERS
    -- =========================================================================

    FUNCTION P_PORT_CD_VALIDATION (P_PORT_CD IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_port_cd VARCHAR2(20) := page_value(P_PORT_CD);
        v_count   NUMBER;
    BEGIN
        IF v_port_cd IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(*) INTO v_count FROM sd_ports p WHERE p.port_cd = v_port_cd;
        RETURN CASE WHEN v_count = 0 THEN c_msg_port_code END;
    END P_PORT_CD_VALIDATION;

    FUNCTION VSSL_ARBC_NAME_VALIDATION (P_VSSL_ARBC_NAME IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_pattern VARCHAR2(800) := standard_name_pattern(P_VSSL_ARBC_NAME);
        v_count   NUMBER;
    BEGIN
        IF v_pattern IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(1) INTO v_count FROM ships_cd s WHERE s.vssl_std_name LIKE v_pattern;
        RETURN CASE WHEN v_count = 0 THEN c_msg_vessel_name END;
    END VSSL_ARBC_NAME_VALIDATION;

    FUNCTION NTLY_CTRY_CD_VALIDATION (P_NTLY_CTRY_CD IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_ctry_cd VARCHAR2(20) := page_value(P_NTLY_CTRY_CD);
        v_count   NUMBER;
    BEGIN
        IF v_ctry_cd IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(*) INTO v_count FROM countries c
         WHERE c.ctry_cd = v_ctry_cd AND c.ctry_status = c_active_country;
        RETURN CASE WHEN v_count = 0 THEN c_msg_country END;
    END NTLY_CTRY_CD_VALIDATION;

    FUNCTION IMO_VALIDATION (P_IMO IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_imo   VARCHAR2(40) := page_value(P_IMO);
        v_count NUMBER;
    BEGIN
        IF v_imo IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(1) INTO v_count FROM ships_cd s WHERE s.imo_cd = v_imo;
        RETURN CASE WHEN v_count = 0 THEN c_msg_imo END;
    END IMO_VALIDATION;

    -- =========================================================================
    -- BLOCK TOOLBAR
    -- =========================================================================

    -- Source: PU CHECK_VALUE (see the spec, D1)
    PROCEDURE PRINT_CHECK_VAL (P_PORT_CD        IN  VARCHAR2,
                               P_VSSL_ARBC_NAME IN  VARCHAR2,
                               P_NTLY_CTRY_CD   IN  VARCHAR2,
                               P_IMO            IN  VARCHAR2,
                               P_FROM           IN  VARCHAR2,
                               P_TO             IN  VARCHAR2,
                               P_REPORT_NO      IN  VARCHAR2,
                               P_HERO_TITLE     IN  VARCHAR2,
                               P_CURR_PORT_CD   IN  VARCHAR2,
                               P_REPORT_URL     OUT VARCHAR2)
    IS
        v_port_cd  VARCHAR2(20) := CASE WHEN PORT_IS_CHANGEABLE(P_CURR_PORT_CD => P_CURR_PORT_CD)
                                        THEN NVL(page_value(P_PORT_CD), page_value(P_CURR_PORT_CD))
                                        ELSE page_value(P_CURR_PORT_CD) END;
        v_std_name VARCHAR2(800) := standard_name_pattern(P_VSSL_ARBC_NAME);
        v_from     DATE;
        v_to       DATE;
    BEGIN
        -- IF :P_FROM IS NULL OR :P_TO IS NULL THEN RET := STR.DISPARBMSG(1,90,'ERROR'); RAISE FORM_TRIGGER_FAILURE;
        IF TRIM(P_FROM) IS NULL OR TRIM(P_TO) IS NULL THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(1, 90);
        END IF;
        v_from := page_date(P_FROM);
        v_to   := page_date(P_TO);
        -- IF :P_FROM > :P_TO THEN RET := STR.DISPARBMSG(1,50,'ERROR'); RAISE FORM_TRIGGER_FAILURE;
        IF v_from > v_to THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(1, 50);
        END IF;
        FORMS_APX.CHECK_ERROR(P_PORT_CD_VALIDATION(P_PORT_CD => v_port_cd));
        FORMS_APX.CHECK_ERROR(VSSL_ARBC_NAME_VALIDATION(P_VSSL_ARBC_NAME => P_VSSL_ARBC_NAME));
        FORMS_APX.CHECK_ERROR(NTLY_CTRY_CD_VALIDATION(P_NTLY_CTRY_CD => P_NTLY_CTRY_CD));
        FORMS_APX.CHECK_ERROR(IMO_VALIDATION(P_IMO => P_IMO));
        IF NOT manifests_exist(v_std_name, page_value(P_NTLY_CTRY_CD), page_value(P_IMO), v_from, v_to) THEN
            FORMS_APX.CHECK_ERROR(c_msg_no_rows);
        END IF;
        P_REPORT_URL := PRINT_SPSS8195_ARD(p_curr_port_cd => v_port_cd,
                                           p_std_name     => v_std_name,
                                           p_ntly_ctry_cd => page_value(P_NTLY_CTRY_CD),
                                           p_imo          => page_value(P_IMO),
                                           p_start_dt     => TO_CHAR(v_from, c_ard_date_format),
                                           p_end_dt       => TO_CHAR(v_to, c_ard_date_format),
                                           p_module_name  => P_HERO_TITLE,
                                           p_report_no    => P_REPORT_NO);
    END PRINT_CHECK_VAL;

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================

    FUNCTION PRINT_SPSS8195_ARD (p_curr_port_cd  IN VARCHAR2,
                                 p_std_name      IN VARCHAR2,
                                 p_ntly_ctry_cd  IN VARCHAR2,
                                 p_imo           IN VARCHAR2,
                                 p_start_dt      IN VARCHAR2,
                                 p_end_dt        IN VARCHAR2,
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
               || ard_parameter(1, p_curr_port_cd)
               || ard_parameter(2, p_std_name)
               || ard_parameter(3, p_ntly_ctry_cd)
               || ard_parameter(4, p_imo)
               || ard_parameter(5, p_start_dt)
               || ard_parameter(6, p_end_dt)
               || ard_parameter(7, p_module_name)
               || ard_parameter(8, p_report_no)
               || CHR(38) || 'DsName=' || UTL_URL.ESCAPE(v_dsname, TRUE, 'UTF-8');
    END PRINT_SPSS8195_ARD;

END SPSS8195;
/
SHOW ERRORS
