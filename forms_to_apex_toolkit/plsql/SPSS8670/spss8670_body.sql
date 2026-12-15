-- =============================================================================
-- Package body: SPSS8670   (matches spss8670_spec.sql - f345 standard)
-- Source form : SPSS8670.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-12-15   (see the spec history)
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK, no V('...'),
--        parameters named after their binds without I_ / IO_ / O_; inside SQL every parameter is qualified with its
--        member name; identifiers <= 30 bytes. Common helpers: FORMS_APX.
-- Layout: PRIVATE HELPERS -> VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS -> BLOCK TOOLBAR -> PROGRAM UNITS.
-- Status: NOT COMPILED. The report: SPSS8670_ARD (plsql/SPSS8670).
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8670
AS
    c_all_ports        CONSTANT VARCHAR2(2)  := '99';         -- P_CURR_PORT_CD 99 = head office (all ports)
    -- ARD server settings in SC_PORT_SETTING (user decision 2026-11-25): SYSOBJ_ID 999, PORT_CD 99
    c_settings_object  CONSTANT VARCHAR2(10) := '999';
    c_msg_ard_setting  CONSTANT VARCHAR2(200) := 'إعداد خادم التقارير غير موجود في SC_PORT_SETTING (SYSOBJ_ID 999، PORT_CD 99): ';
    c_ard_function     CONSTANT VARCHAR2(60) := 'LIB_APX_USR.SPSS8670_ARD.ARD_SPSS8670';
    c_ard_date_format  CONSTANT VARCHAR2(20) := 'YYYY-MM-MI';  -- date text read by SPSS8670_ARD

    -- Forms texts (PU CHECK_VAL, P_PORT_CD.WHEN-VALIDATE-ITEM; port / type texts as the other report pages - spec D4)
    c_msg_port         CONSTANT VARCHAR2(100) := 'يجب اختيار الجمرك ';
    c_msg_port_code    CONSTANT VARCHAR2(100) := 'رمز الجمرك غير موجود';
    c_msg_mfst_type    CONSTANT VARCHAR2(100) := 'يجب اختيار نوع المنفست من القائمة ';
    c_msg_mfst_dt      CONSTANT VARCHAR2(100) := 'أدخل رقم وتاريخ المانفيست';
    c_msg_period_mfst  CONSTANT VARCHAR2(100) := 'أدخل الفترة أو المانفيست وليس كليهما';
    c_msg_no_rows      CONSTANT VARCHAR2(100) := 'لا يوجد سجلات تحقق المطلوب';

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

    -- Source: PU CHECK_VAL, the count before REP.Run_Product (VSSL_BLS of the port in BL status 0 / 1 and storage
    --         location 3 / 5; the manifest - type, number, day of MFST_DT - or the type 1 / 4 manifests of the period
    --         by day). The form's query, not the RDF's joins - spec D8.
    FUNCTION bl_count (p_port_cd    IN VARCHAR2,
                       p_mfst_type  IN VARCHAR2,
                       p_mfst_nbr   IN VARCHAR2,
                       p_mfst_dt    IN DATE,
                       p_start_dt   IN DATE,
                       p_end_dt     IN DATE)
       RETURN NUMBER
    IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(1)
          INTO v_count
          FROM dual
         WHERE EXISTS (SELECT vb.mfst_nbr
                         FROM vssl_bls vb
                        WHERE vb.port_cd = bl_count.p_port_cd
                          AND vb.bl_sta_cd IN (0, 1)
                          AND vb.strg_loc_cd IN (3, 5)
                          AND ((bl_count.p_mfst_nbr IS NOT NULL
                                AND vb.mfst_type = bl_count.p_mfst_type
                                AND vb.mfst_nbr = bl_count.p_mfst_nbr
                                AND TO_CHAR(vb.mfst_dt, c_ard_date_format) = TO_CHAR(bl_count.p_mfst_dt, c_ard_date_format))
                               OR
                               (bl_count.p_mfst_nbr IS NULL
                                AND vb.mfst_type IN (1, 4)
                                AND (bl_count.p_start_dt IS NULL
                                     OR TO_CHAR(vb.mfst_dt, c_ard_date_format) >= TO_CHAR(bl_count.p_start_dt, c_ard_date_format))
                                AND (bl_count.p_end_dt IS NULL
                                     OR TO_CHAR(vb.mfst_dt, c_ard_date_format) <= TO_CHAR(bl_count.p_end_dt, c_ard_date_format)))));
        RETURN v_count;
    END bl_count;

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
        IF NOT PORT_IS_VISIBLE(P_CURR_PORT_CD => P_CURR_PORT_CD) THEN
            P_PORT_CD := TO_CHAR(v_curr_port_cd);   -- hidden; Forms: NVL(:P_PORT_CD, P_CURR_PORT_CD) in PU CHECK_VAL
        END IF;
        -- WHEN-NEW-FORM-INSTANCE reads the user port name only outside head office (99 -> NULL)
        IF PORT_IS_VISIBLE(P_CURR_PORT_CD => P_CURR_PORT_CD) THEN
            RETURN;
        END IF;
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

    -- Source: CALLING_PARAMETERS.P_PORT_CD.WHEN-VALIDATE-ITEM (see the spec)
    FUNCTION P_PORT_CD_VALIDATION (P_PORT_CD IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_port_cd VARCHAR2(100) := page_value(P_PORT_CD);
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
                               P_MFST_DT        IN  VARCHAR2,
                               P_START_DT       IN  VARCHAR2,
                               P_END_DT         IN  VARCHAR2,
                               P_REPORT_NO      IN  VARCHAR2,
                               P_HERO_TITLE     IN  VARCHAR2,
                               P_CURR_PORT_CD   IN  VARCHAR2,
                               P_REPORT_URL     OUT VARCHAR2)
    IS
        -- P_CURR_PORT_CD := NVL(:P_PORT_CD, :PARAMETER.P_CURR_PORT_CD); outside head office the port is hidden
        v_port_cd   VARCHAR2(100) := CASE WHEN PORT_IS_VISIBLE(P_CURR_PORT_CD => P_CURR_PORT_CD)
                                   THEN page_value(P_PORT_CD)
                                   ELSE page_value(P_CURR_PORT_CD) END;
        v_mfst_nbr  VARCHAR2(100) := page_value(P_MFST_NBR);
        v_mfst_dt   DATE;
        v_start_dt  DATE;
        v_end_dt    DATE;
    BEGIN
        IF (P_START_DT IS NOT NULL OR P_END_DT IS NOT NULL) AND v_mfst_nbr IS NOT NULL THEN
            FORMS_APX.CHECK_ERROR(c_msg_period_mfst);
        END IF;
        IF v_mfst_nbr IS NOT NULL AND P_MFST_DT IS NULL THEN
            FORMS_APX.CHECK_ERROR(c_msg_mfst_dt);
        END IF;
        -- head office: Forms counted with port 99 (no rows) when P_PORT_CD was empty; the page asks for it (spec D4)
        IF v_port_cd IS NULL THEN
            FORMS_APX.CHECK_ERROR(c_msg_port);
        END IF;
        FORMS_APX.CHECK_ERROR(P_PORT_CD_VALIDATION(P_PORT_CD => v_port_cd));
        IF v_mfst_nbr IS NOT NULL AND page_value(P_MFST_TYPE) IS NULL THEN
            FORMS_APX.CHECK_ERROR(c_msg_mfst_type);
        END IF;
        v_mfst_dt  := page_date(P_MFST_DT);
        v_start_dt := page_date(P_START_DT);
        v_end_dt   := page_date(P_END_DT);
        IF bl_count(v_port_cd, page_value(P_MFST_TYPE), v_mfst_nbr, v_mfst_dt, v_start_dt, v_end_dt) = 0 THEN
            FORMS_APX.CHECK_ERROR(c_msg_no_rows);
        END IF;
        P_REPORT_URL := PRINT_SPSS8670_ARD(p_curr_port_cd => v_port_cd,
                                           p_mfst_type    => CASE WHEN v_mfst_nbr IS NOT NULL THEN page_value(P_MFST_TYPE) END,
                                           p_mfst_nbr     => v_mfst_nbr,
                                           p_mfst_dt      => TO_CHAR(v_mfst_dt, c_ard_date_format),
                                           p_start_dt     => TO_CHAR(v_start_dt, c_ard_date_format),
                                           p_end_dt       => TO_CHAR(v_end_dt, c_ard_date_format),
                                           p_module_name  => P_HERO_TITLE,
                                           p_report_no    => P_REPORT_NO);
    END PRINT_CHECK_VAL;

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================

    -- Source: REP.Run_Product(REPORTS, V_REPORT_FILE, SYNCHRONOUS, RUNTIME, FILESYSTEM, pl_id, NULL) - see the spec
    FUNCTION PRINT_SPSS8670_ARD (p_curr_port_cd  IN VARCHAR2,
                                 p_mfst_type     IN VARCHAR2,
                                 p_mfst_nbr      IN VARCHAR2,
                                 p_mfst_dt       IN VARCHAR2,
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
               || ard_parameter(2, p_mfst_type)
               || ard_parameter(3, p_mfst_nbr)
               || ard_parameter(4, p_mfst_dt)
               || ard_parameter(5, p_start_dt)
               || ard_parameter(6, p_end_dt)
               || ard_parameter(7, p_module_name)
               || ard_parameter(8, p_report_no)
               || CHR(38) || 'DsName=' || UTL_URL.ESCAPE(v_dsname, TRUE, 'UTF-8');
    END PRINT_SPSS8670_ARD;

END SPSS8670;
/
SHOW ERRORS
