-- =============================================================================
-- Package body: SPSS8198   (matches spss8198_spec.sql - f345 standard)
-- Source form : SPSS8198.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-12-09   (see the spec history)
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK, no V('...'),
--        parameters named after their binds without I_ / IO_ / O_; inside SQL every parameter is qualified with its
--        member name; identifiers <= 30 bytes. Common helpers: FORMS_APX.
-- Layout: PRIVATE HELPERS -> VERSION -> FORM LEVEL -> BLOCK TOOLBAR -> PROGRAM UNITS.
-- Status: NOT COMPILED. The report: SPSS8198_ARD (plsql/SPSS8198).
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8198
AS
    c_all_ports        CONSTANT VARCHAR2(2)  := '99';         -- SC_PORT_SETTING PORT_CD of the ARD settings
    -- ARD server settings in SC_PORT_SETTING (user decision 2026-11-25): SYSOBJ_ID 999, PORT_CD 99
    c_settings_object  CONSTANT VARCHAR2(10) := '999';
    c_msg_ard_setting  CONSTANT VARCHAR2(200) := 'إعداد خادم التقارير غير موجود في SC_PORT_SETTING (SYSOBJ_ID 999، PORT_CD 99): ';
    c_ard_function     CONSTANT VARCHAR2(60) := 'LIB_APX_USR.SPSS8198_ARD.ARD_SPSS8198';
    c_ard_date_format  CONSTANT VARCHAR2(20) := 'YYYY-MM-MI';  -- date text read by SPSS8198_ARD (RDF 'RRRR-MM-MI')

    -- Forms texts (PU CHECK_VALUE: STR.DISPALERT)
    c_msg_no_dates     CONSTANT VARCHAR2(100) := 'يجب اختيار تاريخ البداية والنهاية';
    c_msg_no_rows      CONSTANT VARCHAR2(100) := 'لا يوجد سجلات تحقق المطلوب';

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================

    -- a value of the page (LOV return / item): trimmed text, never TO_NUMBER (user rule 2026-12-09)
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
        IF TRIM(p_text) IS NULL THEN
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

    -- Source: PU CHECK_VALUE, SELECT 1 ... ROWNUM = 1 - with the RDF filter of Q_1 (SEA_DLVY_ITEMS join,
    -- STATS_DCLTN_ISN IS NULL, DO_STA_CD IN (1, 2, 4)) so a found row is a printed row - spec D2.
    -- Period on the issue day (YYYY-MM-MI text), as the dates sent to the report - spec D3.
    FUNCTION order_exists (p_curr_port_cd IN VARCHAR2,
                           p_start_dt     IN DATE,
                           p_end_dt       IN DATE)
       RETURN BOOLEAN
    IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(1)
          INTO v_count
          FROM dual
         WHERE EXISTS (SELECT 1
                         FROM vssl_bls vb, vssl_mfsts vm, bl_owners bo, shpg_agnts shpa, sea_dlvy_orders sdo,
                              sea_dlvy_items sdi
                        WHERE vm.port_cd = vb.port_cd AND vm.mfst_type = vb.mfst_type
                          AND vm.mfst_nbr = vb.mfst_nbr AND vm.mfst_dt = vb.mfst_dt
                          AND vm.port_cd = bo.port_cd AND vm.mfst_type = bo.mfst_type
                          AND vm.mfst_nbr = bo.mfst_nbr AND vm.mfst_dt = bo.mfst_dt
                          AND bo.port_cd = vb.port_cd AND bo.mfst_type = vb.mfst_type
                          AND bo.mfst_nbr = vb.mfst_nbr AND bo.mfst_dt = vb.mfst_dt
                          AND bo.owner_nbr = vb.owner_nbr
                          AND shpa.shpg_agnt_nbr = vb.shpg_agnt_nbr AND shpa.shpg_agnt_nbr = vm.shpg_agnt_nbr
                          AND vm.port_cd = sdo.mfst_port_cd AND vm.mfst_type = sdo.mfst_type
                          AND vm.mfst_nbr = sdo.mfst_nbr AND vm.mfst_dt = sdo.mfst_dt
                          AND bo.port_cd = sdo.mfst_port_cd AND bo.mfst_type = sdo.mfst_type
                          AND bo.mfst_nbr = sdo.mfst_nbr AND bo.mfst_dt = sdo.mfst_dt
                          AND bo.owner_nbr = sdo.owner_nbr AND shpa.shpg_agnt_nbr = sdo.shpg_agnt_nbr
                          AND sdi.port_cd = sdo.mfst_port_cd AND sdi.mfst_type = sdo.mfst_type
                          AND sdi.mfst_nbr = sdo.mfst_nbr AND sdi.mfst_dt = sdo.mfst_dt
                          AND sdo.port_cd = order_exists.p_curr_port_cd
                          AND TO_CHAR(sdo.do_iss_dt, c_ard_date_format)
                                  BETWEEN TO_CHAR(order_exists.p_start_dt, c_ard_date_format)
                                      AND TO_CHAR(order_exists.p_end_dt, c_ard_date_format)
                          AND sdo.dcltn_isn IS NULL
                          AND sdo.stats_dcltn_isn IS NULL
                          AND sdo.do_sta_cd IN (1, 2, 4));
        RETURN v_count > 0;
    END order_exists;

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
        v_curr_port_cd VARCHAR2(100) := page_value(P_CURR_PORT_CD);
    BEGIN
        P_REPORT_NO      := FORMS_APX.REPORT_NUMBER(P_MODULE_ID => P_MODULE_ID);
        P_CURR_PORT_NAME := NULL;
        SELECT p.port_name
          INTO WHEN_NEW_FORM_INSTANCE.P_CURR_PORT_NAME
          FROM sd_ports p
         WHERE p.port_cd = v_curr_port_cd;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            NULL;   -- Forms raised NO_DATA_FOUND here; the page shows no port name instead
    END WHEN_NEW_FORM_INSTANCE;

    -- =========================================================================
    -- BLOCK TOOLBAR
    -- =========================================================================

    -- Source: PU CHECK_VALUE / PU PRINT_CHECK_VALUE (see the spec, D1)
    PROCEDURE PRINT_CHECK_VAL (P_START_DT       IN OUT VARCHAR2,
                               P_END_DT         IN OUT VARCHAR2,
                               P_REPORT_NO      IN  VARCHAR2,
                               P_HERO_TITLE     IN  VARCHAR2,
                               P_CURR_PORT_CD   IN  VARCHAR2,
                               P_REPORT_URL     OUT VARCHAR2)
    IS
        v_start_dt  DATE;
        v_end_dt    DATE;
    BEGIN
        IF TRIM(P_START_DT) IS NULL AND TRIM(P_END_DT) IS NULL THEN
            FORMS_APX.CHECK_ERROR(c_msg_no_dates);
        ELSIF TRIM(P_END_DT) IS NULL THEN
            P_END_DT := P_START_DT;
        ELSIF TRIM(P_START_DT) IS NULL THEN
            P_START_DT := P_END_DT;
        END IF;
        v_start_dt := page_date(P_START_DT);
        v_end_dt   := page_date(P_END_DT);
        IF NOT order_exists(page_value(P_CURR_PORT_CD), v_start_dt, v_end_dt) THEN
            FORMS_APX.CHECK_ERROR(c_msg_no_rows);
        END IF;
        P_REPORT_URL := PRINT_SPSS8198_ARD(p_curr_port_cd => page_value(P_CURR_PORT_CD),
                                           p_start_dt     => TO_CHAR(v_start_dt, c_ard_date_format),
                                           p_end_dt       => TO_CHAR(v_end_dt, c_ard_date_format),
                                           p_module_name  => P_HERO_TITLE,
                                           p_report_no    => P_REPORT_NO);
    END PRINT_CHECK_VAL;

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================

    -- Source: REP.Run_Product(REPORTS, V_REPORT_FILE, SYNCHRONOUS, RUNTIME, FILESYSTEM, pl_id, NULL) - see the spec
    FUNCTION PRINT_SPSS8198_ARD (p_curr_port_cd  IN VARCHAR2,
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
               || ard_parameter(2, p_start_dt)
               || ard_parameter(3, p_end_dt)
               || ard_parameter(4, p_module_name)
               || ard_parameter(5, p_report_no)
               || CHR(38) || 'DsName=' || UTL_URL.ESCAPE(v_dsname, TRUE, 'UTF-8');
    END PRINT_SPSS8198_ARD;

END SPSS8198;
/
SHOW ERRORS
