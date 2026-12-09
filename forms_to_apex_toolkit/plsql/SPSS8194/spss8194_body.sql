-- =============================================================================
-- Package body: SPSS8194   (matches spss8190_spec.sql - f345 standard)
-- Source form : SPSS8194.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-12-09   (see the spec history)
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK, no V('...'),
--        parameters named after their binds without I_ / IO_ / O_; inside SQL every parameter is qualified with its
--        member name; identifiers <= 30 bytes. Common helpers: FORMS_APX.
-- Layout: PRIVATE HELPERS -> VERSION -> FORM LEVEL -> BLOCK TOOLBAR -> PROGRAM UNITS.
-- Status: NOT COMPILED. The report: SPSS8194_ARD (plsql/SPSS8194).
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8194
AS
    c_all_ports        CONSTANT VARCHAR2(2)  := '99';         -- SC_PORT_SETTING PORT_CD of the ARD settings
    -- ARD server settings in SC_PORT_SETTING (user decision 2026-11-25): SYSOBJ_ID 999, PORT_CD 99
    c_settings_object  CONSTANT VARCHAR2(10) := '999';
    c_msg_ard_setting  CONSTANT VARCHAR2(200) := 'إعداد خادم التقارير غير موجود في SC_PORT_SETTING (SYSOBJ_ID 999، PORT_CD 99): ';
    c_ard_function     CONSTANT VARCHAR2(60) := 'LIB_APX_USR.SPSS8194_ARD.ARD_SPSS8194';
    c_ard_date_format  CONSTANT VARCHAR2(20) := 'YYYY-MM-MI';  -- date text read by SPSS8194_ARD (RDF 'RRRR-MM-MI')

    -- P_STA_CD values of the Forms List Item
    c_not_declared     CONSTANT VARCHAR2(1) := '1';   -- حاويات غير مرتبطة ببيان (BL item, no declaration)
    c_no_bill          CONSTANT VARCHAR2(1) := '2';   -- حاويات غير مرتبطة ببوليصة (no BL item)
    c_all_states       CONSTANT VARCHAR2(1) := '4';   -- الكل

    -- Forms text (PU CHECK_VAL: MESSAGE (' لا توجد سجلا ت تحقق المطلوب '), typo 'سجلا ت' fixed - spec D4)
    c_msg_no_rows      CONSTANT VARCHAR2(100) := 'لا توجد سجلات تحقق المطلوب';
    c_sta_cd_label     CONSTANT VARCHAR2(100) := 'مربوط بـ';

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

    -- Source: PU CHECK_VAL, the three EXISTS counts (same join as CG$Q_REPKG_ITEMS of the RDF):
    --   1 -> VBT.BL_SEQ IS NOT NULL AND DCL.DCLTN_ISN IS NULL; 2 -> VBT.BL_SEQ IS NULL AND DCL.DCLTN_ISN IS NULL;
    --   4 -> no link condition. Another value: Forms left V_COUNT NULL -> no rows message.
    FUNCTION container_count (p_sta_cd   IN VARCHAR2,
                              p_start_dt IN DATE,
                              p_end_dt   IN DATE)
       RETURN NUMBER
    IS
        v_count NUMBER;
    BEGIN
        IF container_count.p_sta_cd NOT IN (c_not_declared, c_no_bill, c_all_states) OR container_count.p_sta_cd IS NULL THEN
            RETURN 0;
        END IF;
        SELECT COUNT(1)
          INTO v_count
          FROM dual
         WHERE EXISTS (SELECT 1
                         FROM vssl_cntnrs vct, vssl_bl_items vbt, sea_dlvy_items sdt, sea_dlvy_orders sdo,
                              declarations dcl, shpg_agnts shpa
                        WHERE vct.port_cd = vbt.port_cd (+)
                          AND vct.mfst_type = vbt.mfst_type (+)
                          AND vct.mfst_nbr = vbt.mfst_nbr (+)
                          AND vct.mfst_dt = vbt.mfst_dt (+)
                          AND vct.cntnr_seq = vbt.cntnr_seq (+)
                          AND vbt.port_cd = sdt.mfst_port_cd (+)
                          AND vbt.mfst_type = sdt.mfst_type (+)
                          AND vbt.mfst_nbr = sdt.mfst_nbr (+)
                          AND vbt.mfst_dt = sdt.mfst_dt (+)
                          AND vbt.bl_seq = sdt.bl_seq (+)
                          AND vbt.item_seq = sdt.item_seq (+)
                          AND sdt.port_cd = sdo.port_cd (+)
                          AND sdt.shpg_agnt_nbr = sdo.shpg_agnt_nbr (+)
                          AND sdt.do_nbr = sdo.do_nbr (+)
                          AND sdt.do_iss_dt = sdo.do_iss_dt (+)
                          AND sdo.port_cd = dcl.port_cd (+)
                          AND sdo.dcltn_isn = dcl.dcltn_isn (+)
                          AND shpa.shpg_agnt_nbr = vct.shpg_agnt_nbr
                          AND NVL(vct.cntnr_sta_cd, 0) <> 1
                          AND (TO_CHAR(NVL(sdo.do_iss_dt, vct.mfst_dt), c_ard_date_format)
                                   >= TO_CHAR(container_count.p_start_dt, c_ard_date_format)
                               OR container_count.p_start_dt IS NULL)
                          AND (TO_CHAR(NVL(sdo.do_iss_dt, vct.mfst_dt), c_ard_date_format)
                                   <= TO_CHAR(container_count.p_end_dt, c_ard_date_format)
                               OR container_count.p_end_dt IS NULL)
                          AND vct.mfst_type = 1
                          AND (container_count.p_sta_cd = c_all_states
                               OR (container_count.p_sta_cd = c_not_declared AND vbt.bl_seq IS NOT NULL
                                   AND dcl.dcltn_isn IS NULL)
                               OR (container_count.p_sta_cd = c_no_bill AND vbt.bl_seq IS NULL
                                   AND dcl.dcltn_isn IS NULL)));
        RETURN v_count;
    END container_count;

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

    -- Source: PU CHECK_VAL / PU PRINT_CHECK_VAL (see the spec, D1)
    PROCEDURE PRINT_CHECK_VAL (P_STA_CD         IN  VARCHAR2,
                               P_START_DT       IN  VARCHAR2,
                               P_END_DT         IN  VARCHAR2,
                               P_REPORT_NO      IN  VARCHAR2,
                               P_HERO_TITLE     IN  VARCHAR2,
                               P_CURR_PORT_CD   IN  VARCHAR2,
                               P_REPORT_URL     OUT VARCHAR2)
    IS
        v_sta_cd    VARCHAR2(100) := page_value(P_STA_CD);
        v_le        VARCHAR2(1);
        v_start_dt  DATE;
        v_end_dt    DATE;
    BEGIN
        FORMS_APX.CHECK_ERROR(FORMS_APX.REQUIRED_VALIDATION(ITEM_VALUE => P_STA_CD, ITEM_LABEL => c_sta_cd_label));
        v_start_dt := page_date(P_START_DT);
        v_end_dt   := page_date(P_END_DT);
        IF container_count(v_sta_cd, v_start_dt, v_end_dt) = 0 THEN
            FORMS_APX.CHECK_ERROR(c_msg_no_rows);
        END IF;
        v_le := CASE WHEN v_sta_cd = c_all_states THEN '1' ELSE '2' END;   -- :PARAMETER.LE
        P_REPORT_URL := PRINT_SPSS8194_ARD(p_curr_port_cd => page_value(P_CURR_PORT_CD),
                                           p_start_dt     => TO_CHAR(v_start_dt, c_ard_date_format),
                                           p_end_dt       => TO_CHAR(v_end_dt, c_ard_date_format),
                                           p_sta_cd       => v_sta_cd,
                                           p_le           => v_le,
                                           p_module_name  => P_HERO_TITLE,
                                           p_report_no    => P_REPORT_NO);
    END PRINT_CHECK_VAL;

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================

    -- Source: REP.Run_Product(REPORTS, V_REPORT_FILE, SYNCHRONOUS, RUNTIME, FILESYSTEM, pl_id, NULL) - see the spec
    FUNCTION PRINT_SPSS8194_ARD (p_curr_port_cd  IN VARCHAR2,
                                 p_start_dt      IN VARCHAR2,
                                 p_end_dt        IN VARCHAR2,
                                 p_sta_cd        IN VARCHAR2,
                                 p_le            IN VARCHAR2,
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
               || ard_parameter(4, p_sta_cd)
               || ard_parameter(5, p_le)
               || ard_parameter(6, p_module_name)
               || ard_parameter(7, p_report_no)
               || CHR(38) || 'DsName=' || UTL_URL.ESCAPE(v_dsname, TRUE, 'UTF-8');
    END PRINT_SPSS8194_ARD;

END SPSS8194;
/
SHOW ERRORS
