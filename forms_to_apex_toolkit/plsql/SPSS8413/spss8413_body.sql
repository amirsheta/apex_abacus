-- =============================================================================
-- Package body: SPSS8413   (matches spss8413_spec.sql - f345 standard)
-- Source form : SPSS8413.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-12-10   (see the spec history)
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK, no V('...'),
--        parameters named after their binds without I_ / IO_ / O_; inside SQL every parameter is qualified with its
--        member name; identifiers <= 30 bytes. Common helpers: FORMS_APX.
-- Layout: PRIVATE HELPERS -> VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS -> BLOCK TOOLBAR -> PROGRAM UNITS.
-- Status: NOT COMPILED. The report: SPSS8413_ARD (plsql/SPSS8413).
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8413
AS
    c_all_ports        CONSTANT VARCHAR2(2)  := '99';         -- P_CURR_PORT_CD 99 = head office (all ports)
    -- ARD server settings in SC_PORT_SETTING (user decision 2026-11-25): SYSOBJ_ID 999, PORT_CD 99
    c_settings_object  CONSTANT VARCHAR2(10) := '999';
    c_msg_ard_setting  CONSTANT VARCHAR2(200) := 'إعداد خادم التقارير غير موجود في SC_PORT_SETTING (SYSOBJ_ID 999، PORT_CD 99): ';
    c_ard_function     CONSTANT VARCHAR2(60) := 'LIB_APX_USR.SPSS8413_ARD.ARD_SPSS8413';
    c_ard_date_format  CONSTANT VARCHAR2(20) := 'YYYY-MM-MI';  -- Hijri date text read by SPSS8413_ARD

    -- Forms texts (PU CHECK_VAL; port code text as the other SPSS81xx report pages)
    c_msg_manifest     CONSTANT VARCHAR2(100) := ' يجب إدخال رقم وتاريخ المانفيست ';
    c_msg_bl           CONSTANT VARCHAR2(100) := ' يجب إدخال مسلسل البوليصة ';
    c_msg_port         CONSTANT VARCHAR2(100) := ' يجب إدخال الجمرك ';
    c_msg_port_code    CONSTANT VARCHAR2(100) := 'رمز الجمرك غير صحيح';
    c_msg_no_rows      CONSTANT VARCHAR2(100) := 'لا يوجد سجلات تحقق المطلوب';
    c_port_34          CONSTANT VARCHAR2(2)  := '34';   -- WHEN-NEW-FORM-INSTANCE: user port 34 -> manifests of port 30
    c_port_30          CONSTANT VARCHAR2(2)  := '30';

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================

    -- a value of the page (LOV return / item): trimmed text, never TO_NUMBER - a LOV may return characters
    -- (user rule 2026-12-10); a NUMBER column compared with it converts the text side only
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

    -- Source: PU CHECK_VAL, the count before REP.Run_Product (VSSL_BLS only, as CHECK_VAL - spec D2).
    --         BL_SEQ is compared as text: the item accepts a typed value (Forms Text Item), never TO_NUMBER.
    FUNCTION bl_count (p_port_cd  IN VARCHAR2,
                       p_mfst_nbr IN VARCHAR2,
                       p_mfst_dt  IN DATE,
                       p_bl_seq   IN VARCHAR2)
       RETURN NUMBER
    IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(1)
          INTO v_count
          FROM dual
         WHERE EXISTS (SELECT 1
                         FROM vssl_bls vb
                        WHERE vb.port_cd = bl_count.p_port_cd
                          AND TO_CHAR(vb.bl_seq) = bl_count.p_bl_seq
                          AND vb.mfst_nbr = bl_count.p_mfst_nbr
                          AND TO_CHAR(vb.mfst_dt, c_ard_date_format) = TO_CHAR(bl_count.p_mfst_dt, c_ard_date_format)
                          AND vb.mfst_type = 1);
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
        IF PORT_IS_VISIBLE(P_CURR_PORT_CD => P_CURR_PORT_CD) THEN
            RETURN;   -- head office: :P_CURR_PORT_NAME := NULL, the port is chosen on the page
        END IF;
        P_PORT_CD := MANIFEST_PORT(P_CURR_PORT_CD => P_CURR_PORT_CD);   -- hidden (34 -> 30)
        SELECT p.port_name
          INTO WHEN_NEW_FORM_INSTANCE.P_CURR_PORT_NAME
          FROM sd_ports p
         WHERE p.port_cd = v_curr_port_cd;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            NULL;   -- SUGGESTION: Forms stopped with ORA-01403 on an unknown port; here the name stays empty
    END WHEN_NEW_FORM_INSTANCE;

    -- Source: WHEN-NEW-FORM-INSTANCE: IF :PARAMETER.P_CURR_PORT_CD = 34 THEN :P_PORT_CD := 30; ELSE P_CURR_PORT_CD
    FUNCTION MANIFEST_PORT (P_CURR_PORT_CD IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_curr_port_cd VARCHAR2(100) := page_value(P_CURR_PORT_CD);
    BEGIN
        RETURN CASE WHEN v_curr_port_cd = c_port_34 THEN c_port_30 ELSE v_curr_port_cd END;
    END MANIFEST_PORT;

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
                               P_MFST_NBR       IN  VARCHAR2,
                               P_START_DT       IN  VARCHAR2,
                               P_BL_SEQ         IN  VARCHAR2,
                               P_REPORT_NO      IN  VARCHAR2,
                               P_HERO_TITLE     IN  VARCHAR2,
                               P_CURR_PORT_CD   IN  VARCHAR2,
                               P_REPORT_URL     OUT VARCHAR2)
    IS
        -- outside head office the port item is hidden and holds MANIFEST_PORT; it is computed again here
        v_port_cd   VARCHAR2(100) := CASE WHEN PORT_IS_VISIBLE(P_CURR_PORT_CD => P_CURR_PORT_CD)
                                   THEN page_value(P_PORT_CD)
                                   ELSE MANIFEST_PORT(P_CURR_PORT_CD => P_CURR_PORT_CD) END;
        v_mfst_nbr  VARCHAR2(100) := page_value(P_MFST_NBR);
        v_bl_seq    VARCHAR2(100) := page_value(P_BL_SEQ);
        v_mfst_dt   DATE;
    BEGIN
        -- Forms order: manifest date, BL, port
        IF TRIM(P_START_DT) IS NULL OR v_mfst_nbr IS NULL THEN
            FORMS_APX.CHECK_ERROR(c_msg_manifest);
        END IF;
        IF v_bl_seq IS NULL THEN
            FORMS_APX.CHECK_ERROR(c_msg_bl);
        END IF;
        IF v_port_cd IS NULL THEN
            FORMS_APX.CHECK_ERROR(c_msg_port);
        END IF;
        FORMS_APX.CHECK_ERROR(P_PORT_CD_VALIDATION(P_PORT_CD => v_port_cd));
        v_mfst_dt := page_date(P_START_DT);
        IF bl_count(v_port_cd, v_mfst_nbr, v_mfst_dt, v_bl_seq) = 0 THEN
            FORMS_APX.CHECK_ERROR(c_msg_no_rows);
        END IF;
        P_REPORT_URL := PRINT_SPSS8413_ARD(p_curr_port_cd => page_value(P_CURR_PORT_CD),
                                           p_mfst_port_cd => v_port_cd,
                                           p_mfst_nbr     => v_mfst_nbr,
                                           p_mfst_dt      => TO_CHAR(v_mfst_dt, c_ard_date_format),
                                           p_bl_seq       => v_bl_seq,
                                           p_module_name  => P_HERO_TITLE,
                                           p_report_no    => P_REPORT_NO);
    END PRINT_CHECK_VAL;

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================

    -- Source: REP.Run_Product(REPORTS, V_REPORT_FILE, SYNCHRONOUS, RUNTIME, FILESYSTEM, pl_id, NULL) - see the spec
    FUNCTION PRINT_SPSS8413_ARD (p_curr_port_cd   IN VARCHAR2,
                                 p_mfst_port_cd   IN VARCHAR2,
                                 p_mfst_nbr       IN VARCHAR2,
                                 p_mfst_dt        IN VARCHAR2,
                                 p_bl_seq         IN VARCHAR2,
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
               || ard_parameter(2, p_mfst_port_cd)
               || ard_parameter(3, p_mfst_nbr)
               || ard_parameter(4, p_mfst_dt)
               || ard_parameter(5, p_bl_seq)
               || ard_parameter(6, p_module_name)
               || ard_parameter(7, p_report_no)
               || CHR(38) || 'DsName=' || UTL_URL.ESCAPE(v_dsname, TRUE, 'UTF-8');
    END PRINT_SPSS8413_ARD;

END SPSS8413;
/
SHOW ERRORS
