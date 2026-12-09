-- =============================================================================
-- Package body: SPSS8230   (matches spss8230_spec.sql - f345 standard)
-- Source form : SPSS8230.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-12-09   (see the spec history)
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK, no V('...'),
--        parameters named after their binds without I_ / IO_ / O_; inside SQL every parameter is qualified with its
--        member name; identifiers <= 30 bytes. Common helpers: FORMS_APX.
-- Layout: PRIVATE HELPERS -> VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS -> BLOCK TOOLBAR -> PROGRAM UNITS.
-- Status: NOT COMPILED. The reports: SPSS8230_ARD / SPSS8280_ARD (plsql/SPSS8230).
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8230
AS
    c_all_ports        CONSTANT VARCHAR2(2)  := '99';
    -- ARD server settings in SC_PORT_SETTING (user decision 2026-11-25): SYSOBJ_ID 999, PORT_CD 99
    c_settings_object  CONSTANT VARCHAR2(10) := '999';
    c_msg_ard_setting  CONSTANT VARCHAR2(200) := 'إعداد خادم التقارير غير موجود في SC_PORT_SETTING (SYSOBJ_ID 999، PORT_CD 99): ';
    c_ard_detail       CONSTANT VARCHAR2(60) := 'LIB_APX_USR.SPSS8230_ARD.ARD_SPSS8230';  -- REPORT_TYPE 1
    c_ard_summary      CONSTANT VARCHAR2(60) := 'LIB_APX_USR.SPSS8280_ARD.ARD_SPSS8280';  -- REPORT_TYPE 2
    c_ard_date_format  CONSTANT VARCHAR2(20) := 'YYYY-MM-MI';  -- date text read by SPSS8230_ARD / SPSS8280_ARD; Forms compares with it

    -- Forms texts (P_PORT_CD / VYG_NBR WHEN-VALIDATE-ITEM, PU CHECK_VAL)
    c_msg_port         CONSTANT VARCHAR2(100) := ' يجب تحديد جمرك المصدر ';
    c_msg_both         CONSTANT VARCHAR2(100) := ' لا يمكن تحديد الفترة والرحلة معا ';
    c_msg_no_criteria  CONSTANT VARCHAR2(100) := ' يجب إدخال الفترة أو الرحلة ';
    c_msg_end_dt       CONSTANT VARCHAR2(100) := 'يجب إدخال نهاية الفترة';
    c_msg_vyg_dt       CONSTANT VARCHAR2(100) := 'يجب إدخال تاريخ الرحلة';
    c_msg_no_rows      CONSTANT VARCHAR2(100) := 'لا يوجد سجلات تحقق المطلوب';
    c_msg_report_type  CONSTANT VARCHAR2(100) := 'يجب تحديد نوع التقرير ';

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

    -- the radio group P_CNTNR_TYPE_CD: 1 = 20 feet, 2 = 40 feet, anything else (page value 0 'الجميع') = NULL (spec D3)
    FUNCTION container_type (p_value IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        RETURN CASE WHEN TRIM(p_value) IN ('1', '2') THEN TRIM(p_value) END;
    END container_type;

    -- Source: PU CHECK_VAL, the two COUNT branches (FLAG_DT 1 voyage day / FLAG_DT 0 period) as one query
    FUNCTION container_count (p_port_cd       IN VARCHAR2,
                              p_flag_dt       IN NUMBER,
                              p_start_dt      IN DATE,
                              p_end_dt        IN DATE,
                              p_vyg_nbr       IN VARCHAR2,
                              p_vyg_dt        IN DATE,
                              p_agent_nbr     IN VARCHAR2,
                              p_cntnr_type_cd IN VARCHAR2,
                              p_shpmt_type_cd IN VARCHAR2)
       RETURN NUMBER
    IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(1)
          INTO v_count
          FROM dual
         WHERE EXISTS (SELECT 1
                         FROM shpmts_trnfr_mfsts tvm, vssl_bls vb, vssl_cntnrs vc, vssl_bl_items vbi,
                              shpmts_trnfr_items sti
                        WHERE vbi.port_cd = vc.port_cd
                          AND vbi.mfst_type = vc.mfst_type
                          AND vbi.mfst_nbr = vc.mfst_nbr
                          AND vbi.mfst_dt = vc.mfst_dt
                          AND vbi.cntnr_seq = vc.cntnr_seq
                          AND sti.srce_port_cd = vbi.port_cd
                          AND sti.mfst_type = vbi.mfst_type
                          AND sti.vssl_mfst_nbr = vbi.mfst_nbr
                          AND sti.vssl_mfst_dt = vbi.mfst_dt
                          AND sti.bl_seq = vbi.bl_seq
                          AND sti.bl_item_seq = vbi.item_seq
                          AND vbi.port_cd = vb.port_cd
                          AND vbi.mfst_type = vb.mfst_type
                          AND vbi.mfst_nbr = vb.mfst_nbr
                          AND vbi.mfst_dt = vb.mfst_dt
                          AND vbi.bl_seq = vb.bl_seq
                          AND sti.srce_port_cd = tvm.srce_port_cd
                          AND sti.vyg_mfst_nbr = tvm.vyg_mfst_nbr
                          AND sti.vyg_mfst_dt = tvm.vyg_mfst_dt
                          AND tvm.srce_port_cd = container_count.p_port_cd
                          AND (tvm.vyg_nbr = container_count.p_vyg_nbr OR container_count.p_vyg_nbr IS NULL)
                          AND (   (    container_count.p_flag_dt = 1
                                   AND TO_CHAR(tvm.vyg_dt, c_ard_date_format) = TO_CHAR(container_count.p_vyg_dt, c_ard_date_format))
                               OR (    container_count.p_flag_dt = 0
                                   AND TO_CHAR(tvm.vyg_dt, c_ard_date_format) >= TO_CHAR(container_count.p_start_dt, c_ard_date_format)
                                   AND TO_CHAR(tvm.vyg_dt, c_ard_date_format) <= TO_CHAR(container_count.p_end_dt, c_ard_date_format)))
                          AND (vb.shpg_agnt_nbr = container_count.p_agent_nbr OR container_count.p_agent_nbr IS NULL)
                          AND (   (container_count.p_cntnr_type_cd = '1' AND vc.cntnr_type_cd IN (11, 14, 21, 22, 23, 24, 33))
                               OR (container_count.p_cntnr_type_cd = '2' AND vc.cntnr_type_cd IN (12, 15, 25, 26, 27, 28, 29, 30, 31))
                               OR container_count.p_cntnr_type_cd IS NULL)
                          AND (vc.shpmt_type_cd = container_count.p_shpmt_type_cd OR container_count.p_shpmt_type_cd IS NULL)
                          AND vbi.cntnr_seq IS NOT NULL);
        RETURN v_count;
    END container_count;

    -- ardpdf link of one ARD function with the 12 parameters of SPSS8230_ARD / SPSS8280_ARD
    FUNCTION ard_link (p_function        IN VARCHAR2,
                       p_curr_port_cd2   IN VARCHAR2,
                       p_flag_dt         IN VARCHAR2,
                       p_start_dt        IN VARCHAR2,
                       p_end_dt          IN VARCHAR2,
                       p_vyg_dt          IN VARCHAR2,
                       p_vyg_nbr         IN VARCHAR2,
                       p_shpg_agnt_nbr   IN VARCHAR2,
                       p_cntnr_type_cd   IN VARCHAR2,
                       p_shpmt_type_cd   IN VARCHAR2,
                       p_curr_port_cd    IN VARCHAR2,
                       p_module_name     IN VARCHAR2,
                       p_report_no       IN VARCHAR2)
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
               || 'func_name=' || p_function
               || ard_parameter(1, p_curr_port_cd2)
               || ard_parameter(2, p_flag_dt)
               || ard_parameter(3, p_start_dt)
               || ard_parameter(4, p_end_dt)
               || ard_parameter(5, p_vyg_dt)
               || ard_parameter(6, p_vyg_nbr)
               || ard_parameter(7, p_shpg_agnt_nbr)
               || ard_parameter(8, p_cntnr_type_cd)
               || ard_parameter(9, p_shpmt_type_cd)
               || ard_parameter(10, p_curr_port_cd)
               || ard_parameter(11, p_module_name)
               || ard_parameter(12, p_report_no)
               || CHR(38) || 'DsName=' || UTL_URL.ESCAPE(v_dsname, TRUE, 'UTF-8');
    END ard_link;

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
                                      P_PORT_NAME        OUT VARCHAR2,
                                      P_CURR_PORT_NAME   OUT VARCHAR2,
                                      P_MODULE_ID        IN  VARCHAR2,
                                      P_CURR_PORT_CD     IN  VARCHAR2)
    IS
        v_curr_port_cd VARCHAR2(100) := page_value(P_CURR_PORT_CD);
    BEGIN
        P_REPORT_NO := FORMS_APX.REPORT_NUMBER(P_MODULE_ID => P_MODULE_ID);
        SELECT MAX(p.port_name)   -- SUGGESTION: Forms stopped with ORA-01403 on an unknown port; here the name stays empty
          INTO WHEN_NEW_FORM_INSTANCE.P_CURR_PORT_NAME
          FROM sd_ports p
         WHERE p.port_cd = v_curr_port_cd;
        -- spec D2: the source port starts with the user port (CHECK_VAL used it when P_PORT_CD was empty)
        P_PORT_CD   := v_curr_port_cd;
        P_PORT_NAME := P_CURR_PORT_NAME;
    END WHEN_NEW_FORM_INSTANCE;

    -- =========================================================================
    -- BLOCK CALLING_PARAMETERS
    -- =========================================================================

    -- Source: P_PORT_CD.WHEN-VALIDATE-ITEM
    FUNCTION P_PORT_CD_VALIDATION (P_PORT_CD IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        IF page_value(P_PORT_CD) IS NULL THEN
            RETURN c_msg_port;
        END IF;
        RETURN NULL;
    END P_PORT_CD_VALIDATION;

    -- Source: VYG_NBR.WHEN-VALIDATE-ITEM
    FUNCTION VYG_NBR_VALIDATION (P_START_DT IN VARCHAR2,
                                 P_VYG_NBR  IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        IF TRIM(P_START_DT) IS NOT NULL AND page_value(P_VYG_NBR) IS NOT NULL THEN
            RETURN c_msg_both;
        END IF;
        RETURN NULL;
    END VYG_NBR_VALIDATION;

    -- =========================================================================
    -- BLOCK TOOLBAR
    -- =========================================================================

    -- Source: PU CHECK_VAL (see the spec, D1)
    PROCEDURE PRINT_CHECK_VAL (P_PORT_CD          IN  VARCHAR2,
                               P_START_DT         IN  VARCHAR2,
                               P_END_DT           IN  VARCHAR2,
                               P_VYG_NBR          IN  VARCHAR2,
                               P_VYG_DT           IN  VARCHAR2,
                               P_SHIP_AGENT_NBR   IN  VARCHAR2,
                               P_CNTNR_TYPE_CD    IN  VARCHAR2,
                               P_REPORT_TYPE      IN  VARCHAR2,
                               P_SHPMT_TYPE_CD    IN  VARCHAR2,
                               P_REPORT_NO        IN  VARCHAR2,
                               P_HERO_TITLE       IN  VARCHAR2,
                               P_CURR_PORT_CD     IN  VARCHAR2,
                               P_REPORT_URL       OUT VARCHAR2)
    IS
        -- IF :P_PORT_CD IS NULL THEN P_CURR_PORT_CD := :PARAMETER.P_CURR_PORT_CD2
        v_port_cd     VARCHAR2(100) := NVL(page_value(P_PORT_CD), page_value(P_CURR_PORT_CD));
        v_vyg_nbr     VARCHAR2(100) := page_value(P_VYG_NBR);
        v_agent_nbr   VARCHAR2(100) := page_value(P_SHIP_AGENT_NBR);
        v_cntnr_type  VARCHAR2(10)  := container_type(P_CNTNR_TYPE_CD);
        v_shpmt_type  VARCHAR2(100) := page_value(P_SHPMT_TYPE_CD);
        v_report_type VARCHAR2(10)  := page_value(P_REPORT_TYPE);
        v_start_dt    DATE;
        v_end_dt      DATE;
        v_vyg_dt      DATE;
        v_flag_dt     NUMBER;
        v_function    VARCHAR2(60);
    BEGIN
        v_start_dt := page_date(P_START_DT);
        v_end_dt   := page_date(P_END_DT);
        v_vyg_dt   := page_date(P_VYG_DT);
        IF v_start_dt IS NULL AND v_vyg_nbr IS NULL THEN
            FORMS_APX.CHECK_ERROR(c_msg_no_criteria);
        END IF;
        FORMS_APX.CHECK_ERROR(VYG_NBR_VALIDATION(P_START_DT => P_START_DT, P_VYG_NBR => v_vyg_nbr));
        v_flag_dt := CASE WHEN v_start_dt IS NULL THEN 1 ELSE 0 END;
        IF v_flag_dt = 0 AND v_end_dt IS NULL THEN
            FORMS_APX.CHECK_ERROR(c_msg_end_dt);
        END IF;
        IF v_flag_dt = 1 AND v_vyg_dt IS NULL THEN
            FORMS_APX.CHECK_ERROR(c_msg_vyg_dt);
        END IF;
        IF container_count(v_port_cd, v_flag_dt, v_start_dt, v_end_dt, v_vyg_nbr, v_vyg_dt, v_agent_nbr,
                           v_cntnr_type, v_shpmt_type) = 0 THEN
            FORMS_APX.CHECK_ERROR(c_msg_no_rows);
        END IF;
        IF v_report_type = '1' THEN
            v_function := c_ard_detail;
        ELSIF v_report_type = '2' THEN
            v_function := c_ard_summary;
        ELSE
            FORMS_APX.CHECK_ERROR(c_msg_report_type);
        END IF;
        P_REPORT_URL := ard_link(p_function      => v_function,
                                 p_curr_port_cd2 => v_port_cd,
                                 p_flag_dt       => TO_CHAR(v_flag_dt),
                                 p_start_dt      => TO_CHAR(v_start_dt, c_ard_date_format),
                                 p_end_dt        => TO_CHAR(v_end_dt, c_ard_date_format),
                                 p_vyg_dt        => TO_CHAR(v_vyg_dt, c_ard_date_format),
                                 p_vyg_nbr       => v_vyg_nbr,
                                 p_shpg_agnt_nbr => v_agent_nbr,
                                 p_cntnr_type_cd => v_cntnr_type,
                                 p_shpmt_type_cd => v_shpmt_type,
                                 p_curr_port_cd  => page_value(P_CURR_PORT_CD),
                                 p_module_name   => P_HERO_TITLE,
                                 p_report_no     => P_REPORT_NO);
    END PRINT_CHECK_VAL;

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================

    -- Source: REP.Run_Product(REPORTS, V_REPORT_FILE, SYNCHRONOUS, RUNTIME, FILESYSTEM, pl_id, NULL) - see the spec
    FUNCTION PRINT_SPSS8230_ARD (p_curr_port_cd2   IN VARCHAR2,
                                 p_flag_dt         IN VARCHAR2,
                                 p_start_dt        IN VARCHAR2,
                                 p_end_dt          IN VARCHAR2,
                                 p_vyg_dt          IN VARCHAR2,
                                 p_vyg_nbr         IN VARCHAR2,
                                 p_shpg_agnt_nbr   IN VARCHAR2,
                                 p_cntnr_type_cd   IN VARCHAR2,
                                 p_shpmt_type_cd   IN VARCHAR2,
                                 p_curr_port_cd    IN VARCHAR2,
                                 p_module_name     IN VARCHAR2,
                                 p_report_no       IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        RETURN ard_link(c_ard_detail, p_curr_port_cd2, p_flag_dt, p_start_dt, p_end_dt, p_vyg_dt, p_vyg_nbr, p_shpg_agnt_nbr,
                        p_cntnr_type_cd, p_shpmt_type_cd, p_curr_port_cd, p_module_name, p_report_no);
    END PRINT_SPSS8230_ARD;

    -- Source: REP.Run_Product(REPORTS, V_REPORT_FILE, SYNCHRONOUS, RUNTIME, FILESYSTEM, pl_id, NULL) - see the spec
    FUNCTION PRINT_SPSS8280_ARD (p_curr_port_cd2   IN VARCHAR2,
                                 p_flag_dt         IN VARCHAR2,
                                 p_start_dt        IN VARCHAR2,
                                 p_end_dt          IN VARCHAR2,
                                 p_vyg_dt          IN VARCHAR2,
                                 p_vyg_nbr         IN VARCHAR2,
                                 p_shpg_agnt_nbr   IN VARCHAR2,
                                 p_cntnr_type_cd   IN VARCHAR2,
                                 p_shpmt_type_cd   IN VARCHAR2,
                                 p_curr_port_cd    IN VARCHAR2,
                                 p_module_name     IN VARCHAR2,
                                 p_report_no       IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        RETURN ard_link(c_ard_summary, p_curr_port_cd2, p_flag_dt, p_start_dt, p_end_dt, p_vyg_dt, p_vyg_nbr, p_shpg_agnt_nbr,
                        p_cntnr_type_cd, p_shpmt_type_cd, p_curr_port_cd, p_module_name, p_report_no);
    END PRINT_SPSS8280_ARD;

END SPSS8230;
/
SHOW ERRORS
