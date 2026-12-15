-- =============================================================================
-- Package body: SPSS8425   (matches spss8425_spec.sql - f345 standard)
-- Source form : SPSS8425.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-12-15   (see the spec history)
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK, no V('...'),
--        parameters named after their binds without I_ / IO_ / O_; inside SQL every parameter is qualified with its
--        member name; identifiers <= 30 bytes. Common helpers: FORMS_APX.
-- Layout: PRIVATE HELPERS -> VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS -> BLOCK TOOLBAR -> PROGRAM UNITS.
-- Status: NOT COMPILED. The report: SPSS8425_ARD (plsql/SPSS8425).
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8425
AS
    c_all_ports        CONSTANT VARCHAR2(2)  := '99';         -- P_CURR_PORT_CD 99 = head office (all ports)
    -- ARD server settings in SC_PORT_SETTING (user decision 2026-11-25): SYSOBJ_ID 999, PORT_CD 99
    c_settings_object  CONSTANT VARCHAR2(10) := '999';
    c_msg_ard_setting  CONSTANT VARCHAR2(200) := 'إعداد خادم التقارير غير موجود في SC_PORT_SETTING (SYSOBJ_ID 999، PORT_CD 99): ';
    c_ard_function     CONSTANT VARCHAR2(60) := 'LIB_APX_USR.SPSS8425_ARD.ARD_SPSS8425';
    c_ard_hijri_format CONSTANT VARCHAR2(20) := 'YYYY-MM-MI';  -- Hijri date text read by SPSS8425_ARD
    c_ard_greg_format  CONSTANT VARCHAR2(20) := 'YYYY-MM-DD';  -- Gregorian date text read by SPSS8425_ARD

    -- Forms texts (PU CHECK_VAL / PRINT_CHECK_VAL, P_PORT_CD.WHEN-VALIDATE-ITEM)
    c_msg_port         CONSTANT VARCHAR2(100) := 'يجب اختيار الجمرك ';
    c_msg_port_code    CONSTANT VARCHAR2(100) := 'رمز الجمرك غير صحيح';
    c_msg_date         CONSTANT VARCHAR2(100) := 'يجب إدخال التاريخ';
    c_msg_no_rows      CONSTANT VARCHAR2(100) := 'لا يوجد سجلات تحقق المطلوب';

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================

    -- a value of the page (LOV / list return): trimmed text, never TO_NUMBER (user rule 2026-12-09)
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

    -- Source: PU CHECK_VAL, the EXISTS before REP.Run_Product. Same FROM / WHERE as CG$Q_BL_ACTNS of the RDF (review
    -- D3) without the outer joins (BL_OWNERS, CG_REF_CODES: no row filter); the port is NVL(P_PORT_CD, ...) (review D2).
    FUNCTION bl_action_count (p_actn_cd  IN VARCHAR2,
                              p_port_cd  IN VARCHAR2,
                              p_start_dt IN DATE,
                              p_end_dt   IN DATE)
       RETURN NUMBER
    IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(1)
          INTO v_count
          FROM dual
         WHERE EXISTS (SELECT 1
                         FROM shpmts_trnfr_letrs stl, shpmts_trnfr_items sti, shpmts_trnfr_mfsts stm, sd_ports sdp,
                              sd_ports l_sdp, shpg_agnts l_shag, ships l_shp, vssl_mfsts vm, countries l_ctry,
                              foriegn_ports l_fp, vssl_bls vb, sea_bl_actns sba
                        WHERE sti.srce_port_cd = vb.port_cd
                          AND sti.mfst_type = vb.mfst_type
                          AND sti.vssl_mfst_nbr = vb.mfst_nbr
                          AND sti.vssl_mfst_dt = vb.mfst_dt
                          AND sti.bl_seq = vb.bl_seq
                          AND sti.srce_port_cd = stm.srce_port_cd
                          AND sti.vyg_mfst_nbr = stm.vyg_mfst_nbr
                          AND sti.vyg_mfst_dt = stm.vyg_mfst_dt
                          AND stm.srce_port_cd = stl.srce_port_cd
                          AND stm.vyg_nbr = stl.vyg_nbr
                          AND stm.vyg_dt = stl.vyg_dt
                          AND stl.srce_port_cd = l_sdp.port_cd
                          AND stl.dest_port_cd = sdp.port_cd
                          AND sba.actn_cd = bl_action_count.p_actn_cd
                          AND sba.actn_dt BETWEEN bl_action_count.p_start_dt AND bl_action_count.p_end_dt
                          AND vb.port_cd = bl_action_count.p_port_cd
                          AND vb.mfst_type = 1
                          AND vb.bl_sta_cd = 23
                          AND sba.mfst_port_cd = vb.port_cd
                          AND sba.mfst_type = vb.mfst_type
                          AND sba.mfst_nbr = vb.mfst_nbr
                          AND sba.mfst_dt = vb.mfst_dt
                          AND sba.bl_seq = vb.bl_seq
                          AND vb.ctry_cd = l_fp.ctry_cd
                          AND vb.frgn_port_cd = l_fp.port_cd
                          AND vb.frgn_port_type_cd = l_fp.port_type_cd
                          AND l_fp.ctry_cd = l_ctry.ctry_cd
                          AND vb.port_cd = vm.port_cd
                          AND vb.mfst_type = vm.mfst_type
                          AND vb.mfst_nbr = vm.mfst_nbr
                          AND vb.mfst_dt = vm.mfst_dt
                          AND vm.port_cd = l_shp.port_cd
                          AND vm.ship_cd = l_shp.ship_cd
                          AND vm.shpg_agnt_nbr = l_shag.shpg_agnt_nbr);
        RETURN v_count;
    END bl_action_count;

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
        P_PORT_CD := v_curr_port_cd;   -- hidden; Forms: NVL(:P_PORT_CD, P_CURR_PORT_CD2 = 30) - review D2
        SELECT p.port_name
          INTO WHEN_NEW_FORM_INSTANCE.P_CURR_PORT_NAME
          FROM sd_ports p
         WHERE p.port_cd = v_curr_port_cd;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            NULL;   -- unknown user port: no header name (Forms raised the unhandled NO_DATA_FOUND)
    END WHEN_NEW_FORM_INSTANCE;

    -- Source: WHEN-NEW-FORM-INSTANCE, branch P_CURR_PORT_CD != 99
    FUNCTION PORT_IS_VISIBLE (P_CURR_PORT_CD IN VARCHAR2)
       RETURN BOOLEAN
    IS
    BEGIN
        RETURN NVL(TRIM(P_CURR_PORT_CD), c_all_ports) = c_all_ports;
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
        IF v_port_cd IS NULL THEN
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

    -- Source: PU CHECK_VAL / PU PRINT_CHECK_VAL (see the spec, D1 - D3)
    PROCEDURE PRINT_CHECK_VAL (P_ACTN_CD        IN  VARCHAR2,
                               P_PORT_CD        IN  VARCHAR2,
                               P_START_DT       IN  VARCHAR2,
                               P_END_DT         IN  VARCHAR2,
                               P_REPORT_NO      IN  VARCHAR2,
                               P_HERO_TITLE     IN  VARCHAR2,
                               P_CURR_PORT_CD   IN  VARCHAR2,
                               P_REPORT_URL     OUT VARCHAR2)
    IS
        -- outside head office the port is the user port (hidden item - review D2)
        v_port_cd   VARCHAR2(100) := CASE WHEN PORT_IS_VISIBLE(P_CURR_PORT_CD => P_CURR_PORT_CD)
                                          THEN page_value(P_PORT_CD)
                                          ELSE page_value(P_CURR_PORT_CD) END;
        v_actn_cd   VARCHAR2(100) := page_value(P_ACTN_CD);
        v_start_dt  DATE;   -- Hijri
        v_end_dt    DATE;
        v_greg_start DATE;  -- HIJDATE.TO_GREG -> G_DATE / G_DATE2
        v_greg_end   DATE;
    BEGIN
        IF TRIM(P_START_DT) IS NULL OR TRIM(P_END_DT) IS NULL THEN
            FORMS_APX.CHECK_ERROR(c_msg_date);
        END IF;
        v_start_dt   := page_date(P_START_DT);
        v_end_dt     := page_date(P_END_DT);
        v_greg_start := HIJDATE_DB.TO_GREG(v_start_dt);
        v_greg_end   := HIJDATE_DB.TO_GREG(v_end_dt);
        IF v_port_cd IS NULL THEN
            FORMS_APX.CHECK_ERROR(c_msg_port);
        END IF;
        FORMS_APX.CHECK_ERROR(P_PORT_CD_VALIDATION(P_PORT_CD => v_port_cd));
        IF bl_action_count(v_actn_cd, v_port_cd, v_greg_start, v_greg_end) = 0 THEN
            FORMS_APX.CHECK_ERROR(c_msg_no_rows);
        END IF;
        P_REPORT_URL := PRINT_SPSS8425_ARD(p_curr_port_cd2 => v_port_cd,
                                           p_actn_cd      => v_actn_cd,
                                           p_start_dt     => TO_CHAR(v_greg_start, c_ard_greg_format),
                                           p_end_dt       => TO_CHAR(v_greg_end, c_ard_greg_format),
                                           p_hij_start_dt => TO_CHAR(v_start_dt, c_ard_hijri_format),
                                           p_hij_end_dt   => TO_CHAR(v_end_dt, c_ard_hijri_format),
                                           p_curr_port_cd => page_value(P_CURR_PORT_CD),
                                           p_module_name  => P_HERO_TITLE,
                                           p_report_no    => P_REPORT_NO);
    END PRINT_CHECK_VAL;

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================

    -- Source: REP.Run_Product(REPORTS, V_REPORT_FILE, SYNCHRONOUS, RUNTIME, FILESYSTEM, pl_id, NULL) - see the spec
    FUNCTION PRINT_SPSS8425_ARD (p_curr_port_cd2 IN VARCHAR2,
                                 p_actn_cd       IN VARCHAR2,
                                 p_start_dt      IN VARCHAR2,
                                 p_end_dt        IN VARCHAR2,
                                 p_hij_start_dt  IN VARCHAR2,
                                 p_hij_end_dt    IN VARCHAR2,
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
               || ard_parameter(1, p_curr_port_cd2)
               || ard_parameter(2, p_actn_cd)
               || ard_parameter(3, p_start_dt)
               || ard_parameter(4, p_end_dt)
               || ard_parameter(5, p_hij_start_dt)
               || ard_parameter(6, p_hij_end_dt)
               || ard_parameter(7, p_curr_port_cd)
               || ard_parameter(8, p_module_name)
               || ard_parameter(9, p_report_no)
               || CHR(38) || 'DsName=' || UTL_URL.ESCAPE(v_dsname, TRUE, 'UTF-8');
    END PRINT_SPSS8425_ARD;

END SPSS8425;
/
SHOW ERRORS
