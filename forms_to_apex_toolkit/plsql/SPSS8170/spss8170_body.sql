-- =============================================================================
-- Package body: SPSS8170   (matches spss8170_spec.sql - f345 standard)
-- Source form : SPSS8170.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-12-09   (see the spec history)
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK, no V('...'),
--        parameters named after their binds without I_ / IO_ / O_; inside SQL every parameter is qualified with its
--        member name; identifiers <= 30 bytes. Common helpers: FORMS_APX.
-- Layout: PRIVATE HELPERS -> VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS -> BLOCK TOOLBAR -> PROGRAM UNITS.
-- Status: NOT COMPILED. The report: SPSS8170_ARD (plsql/SPSS8170).
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8170
AS
    c_all_ports        CONSTANT VARCHAR2(2)  := '99';         -- P_CURR_PORT_CD 99 = head office (all ports)
    -- ARD server settings in SC_PORT_SETTING (user decision 2026-11-25): SYSOBJ_ID 999, PORT_CD 99
    c_settings_object  CONSTANT VARCHAR2(10) := '999';
    c_msg_ard_setting  CONSTANT VARCHAR2(200) := 'إعداد خادم التقارير غير موجود في SC_PORT_SETTING (SYSOBJ_ID 999، PORT_CD 99): ';
    c_ard_function     CONSTANT VARCHAR2(60) := 'LIB_APX_USR.SPSS8170_ARD.ARD_SPSS8170';
    c_ard_date_format  CONSTANT VARCHAR2(20) := 'YYYY-MM-MI';  -- date text read by SPSS8170_ARD

    -- Forms texts (PU CHECK_VAL, WHEN-VALIDATE-ITEM triggers)
    c_msg_port_code    CONSTANT VARCHAR2(100) := 'رمز الجمرك غير صحيح';
    c_msg_country      CONSTANT VARCHAR2(100) := 'أدخل رمز بلد الشحن';
    c_msg_country_code CONSTANT VARCHAR2(100) := ' لا توجد دولة بهذا الرقم';
    c_msg_foreign_port CONSTANT VARCHAR2(100) := ' لا يوجد ميناء بهذا الرمز';
    c_msg_mfst_type    CONSTANT VARCHAR2(100) := 'يجب إختيار نوع المنافيست';
    c_sea_port_type    CONSTANT NUMBER := 1;        -- FORIEGN_PORTS.PORT_TYPE_CD of a sea port
    c_msg_no_rows      CONSTANT VARCHAR2(100) := 'لا يوجد سجلات تحقق المطلوب';

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================

    -- a value of the page (LOV return, item): trimmed text, never TO_NUMBER - a LOV may return characters
    --         (user rule 2026-12-09); a NUMBER column compared with it converts the text side only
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

    -- Source: PU CHECK_VAL / PRINT_CHECK_VAL, the count before REP.Run_Product: the RDF join of Q_1 without the
    --         item tables (VSSL_BL_ITEMS rows only matter through EXISTS) and the period test of the RDF (spec D6)
    FUNCTION bl_count (p_ctry         IN VARCHAR2,
                       p_frgn_port_cd IN VARCHAR2,   -- FORIEGN_PORTS.PORT_CD is a code text
                       p_mfst_type    IN VARCHAR2,
                       p_mfst_nbr     IN VARCHAR2,
                       p_start_dt     IN DATE,
                       p_end_dt       IN DATE)
       RETURN NUMBER
    IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(1)
          INTO v_count
          FROM dual
         WHERE EXISTS (SELECT 1
                         FROM vssl_bls vb, vssl_mfsts vm, foriegn_ports fp, shpg_agnts shag, shpg_agnts l_shag,
                              ships shp, countries l_ctry, vssl_bl_items vbi, pkg_types pt
                        WHERE vb.port_cd = vm.port_cd
                          AND vb.mfst_type = vm.mfst_type
                          AND vb.mfst_nbr = vm.mfst_nbr
                          AND vb.mfst_dt = vm.mfst_dt
                          AND vm.shpg_agnt_nbr = shag.shpg_agnt_nbr
                          AND vm.port_cd = shp.port_cd
                          AND vm.ship_cd = shp.ship_cd
                          AND shp.ntly_ctry_cd = l_ctry.ctry_cd
                          AND vb.frgn_port_cd = fp.port_cd
                          AND vb.ctry_cd = fp.ctry_cd
                          AND vb.frgn_port_type_cd = fp.port_type_cd
                          AND vb.shpg_agnt_nbr = l_shag.shpg_agnt_nbr
                          AND vbi.port_cd = vb.port_cd
                          AND vbi.mfst_type = vb.mfst_type
                          AND vbi.mfst_nbr = vb.mfst_nbr
                          AND vbi.mfst_dt = vb.mfst_dt
                          AND vbi.bl_seq = vb.bl_seq
                          AND vbi.pkg_type_cd = pt.pkg_type_cd
                          AND fp.ctry_cd = bl_count.p_ctry
                          AND vb.frgn_port_cd = NVL(bl_count.p_frgn_port_cd, vb.frgn_port_cd)
                          AND vb.mfst_nbr = NVL(bl_count.p_mfst_nbr, vb.mfst_nbr)
                          AND vm.mfst_type = NVL(bl_count.p_mfst_type, vm.mfst_type)
                          AND (   TO_CHAR(vb.mfst_dt, c_ard_date_format) >= TO_CHAR(bl_count.p_start_dt, c_ard_date_format)
                               OR bl_count.p_start_dt IS NULL)
                          AND (   TO_CHAR(vb.mfst_dt, c_ard_date_format) <= TO_CHAR(bl_count.p_end_dt, c_ard_date_format)
                               OR bl_count.p_start_dt IS NULL));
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
        v_curr_port_cd VARCHAR2(20) := page_value(P_CURR_PORT_CD);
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
    -- BLOCK CALLING_PARAMETERS
    -- =========================================================================

    -- Source: CALLING_PARAMETERS.P_PORT_CD.WHEN-VALIDATE-ITEM (see the spec)
    FUNCTION P_PORT_CD_VALIDATION (P_PORT_CD IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_port_cd VARCHAR2(20) := page_value(P_PORT_CD);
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

    -- Source: CALLING_PARAMETERS.TXT_CTRY_NBR.WHEN-VALIDATE-ITEM (see the spec)
    FUNCTION TXT_CTRY_NBR_VALIDATION (P_TXT_CTRY_NBR IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_ctry_cd VARCHAR2(20) := page_value(P_TXT_CTRY_NBR);
        v_count   NUMBER;
    BEGIN
        IF TRIM(P_TXT_CTRY_NBR) IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(*)
          INTO v_count
          FROM countries c
         WHERE c.ctry_cd = v_ctry_cd;
        RETURN CASE WHEN v_count = 0 THEN c_msg_country_code END;
    END TXT_CTRY_NBR_VALIDATION;

    -- Source: CALLING_PARAMETERS.TXT_FRGN_NBR.WHEN-VALIDATE-ITEM (see the spec)
    FUNCTION TXT_FRGN_NBR_VALIDATION (P_TXT_CTRY_NBR IN VARCHAR2,
                                      P_TXT_FRGN_NBR IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_ctry_cd VARCHAR2(20) := page_value(P_TXT_CTRY_NBR);
        v_port_cd VARCHAR2(20) := page_value(P_TXT_FRGN_NBR);   -- code text (e.g. JED)
        v_count   NUMBER;
    BEGIN
        IF TRIM(P_TXT_FRGN_NBR) IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(*)
          INTO v_count
          FROM foriegn_ports fp
         WHERE fp.ctry_cd = v_ctry_cd
           AND fp.port_cd = v_port_cd
           AND fp.port_type_cd = c_sea_port_type;
        RETURN CASE WHEN v_count = 0 THEN c_msg_foreign_port END;
    END TXT_FRGN_NBR_VALIDATION;

    -- =========================================================================
    -- BLOCK TOOLBAR
    -- =========================================================================

    -- Source: PU CHECK_VAL / PU PRINT_CHECK_VAL (see the spec, D1)
    PROCEDURE PRINT_CHECK_VAL (P_PORT_CD        IN  VARCHAR2,
                               P_MFST_TYPE      IN  VARCHAR2,
                               P_TXT_CTRY_NBR   IN  VARCHAR2,
                               P_TXT_FRGN_NBR   IN  VARCHAR2,
                               P_START_DT       IN  VARCHAR2,
                               P_END_DT         IN  VARCHAR2,
                               P_MFST_NBR       IN  VARCHAR2,
                               P_REPORT_NO      IN  VARCHAR2,
                               P_HERO_TITLE     IN  VARCHAR2,
                               P_CURR_PORT_CD   IN  VARCHAR2,
                               P_REPORT_URL     OUT VARCHAR2)
    IS
        -- report P_CURR_PORT_CD := NVL(:P_PORT_CD, :PARAMETER.P_CURR_PORT_CD) (header port name only - spec D3)
        v_port_cd   VARCHAR2(20) := CASE WHEN PORT_IS_VISIBLE(P_CURR_PORT_CD => P_CURR_PORT_CD)
                                         THEN NVL(page_value(P_PORT_CD), page_value(P_CURR_PORT_CD))
                                         ELSE page_value(P_CURR_PORT_CD) END;
        v_ctry      VARCHAR2(20) := page_value(P_TXT_CTRY_NBR);
        v_frgn      VARCHAR2(20) := page_value(P_TXT_FRGN_NBR);
        v_mfst_type VARCHAR2(20) := page_value(P_MFST_TYPE);
        v_mfst_nbr  VARCHAR2(20) := page_value(P_MFST_NBR);
        v_start_dt  DATE;
        v_end_dt    DATE;
    BEGIN
        IF v_ctry IS NULL THEN
            FORMS_APX.CHECK_ERROR(c_msg_country);
        END IF;
        FORMS_APX.CHECK_ERROR(TXT_CTRY_NBR_VALIDATION(P_TXT_CTRY_NBR => P_TXT_CTRY_NBR));
        FORMS_APX.CHECK_ERROR(TXT_FRGN_NBR_VALIDATION(P_TXT_CTRY_NBR => P_TXT_CTRY_NBR, P_TXT_FRGN_NBR => P_TXT_FRGN_NBR));
        IF v_mfst_type IS NULL THEN
            FORMS_APX.CHECK_ERROR(c_msg_mfst_type);
        END IF;
        v_start_dt := page_date(P_START_DT);
        v_end_dt   := page_date(P_END_DT);
        IF bl_count(v_ctry, v_frgn, v_mfst_type, v_mfst_nbr, v_start_dt, v_end_dt) = 0 THEN
            FORMS_APX.CHECK_ERROR(c_msg_no_rows);
        END IF;
        P_REPORT_URL := PRINT_SPSS8170_ARD(p_curr_port_cd => v_port_cd,
                                           p_ctry         => v_ctry,
                                           p_frgn_port_cd => v_frgn,
                                           p_mfst_type    => v_mfst_type,
                                           p_mfst_nbr     => v_mfst_nbr,
                                           p_start_dt     => TO_CHAR(v_start_dt, c_ard_date_format),
                                           p_end_dt       => TO_CHAR(v_end_dt, c_ard_date_format),
                                           p_module_name  => P_HERO_TITLE,
                                           p_report_no    => P_REPORT_NO);
    END PRINT_CHECK_VAL;

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================

    -- Source: REP.Run_Product(REPORTS, V_REPORT_FILE, SYNCHRONOUS, RUNTIME, FILESYSTEM, pl_id, NULL) - see the spec
    FUNCTION PRINT_SPSS8170_ARD (p_curr_port_cd  IN VARCHAR2,
                                 p_ctry          IN VARCHAR2,
                                 p_frgn_port_cd  IN VARCHAR2,
                                 p_mfst_type     IN VARCHAR2,
                                 p_mfst_nbr      IN VARCHAR2,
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
               || ard_parameter(2, p_ctry)
               || ard_parameter(3, p_frgn_port_cd)
               || ard_parameter(4, p_mfst_type)
               || ard_parameter(5, p_mfst_nbr)
               || ard_parameter(6, p_start_dt)
               || ard_parameter(7, p_end_dt)
               || ard_parameter(8, p_module_name)
               || ard_parameter(9, p_report_no)
               || CHR(38) || 'DsName=' || UTL_URL.ESCAPE(v_dsname, TRUE, 'UTF-8');
    END PRINT_SPSS8170_ARD;

END SPSS8170;
/
SHOW ERRORS
