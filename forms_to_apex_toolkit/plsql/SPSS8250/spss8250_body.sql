-- =============================================================================
-- Package body: SPSS8250   (matches spss8250_spec.sql - f345 standard)
-- Source form : SPSS8250.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-12-10   (see the spec history)
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK, no V('...'),
--        parameters named after their binds without I_ / IO_ / O_; inside SQL every parameter is qualified with its
--        member name; identifiers <= 30 bytes. Common helpers: FORMS_APX.
-- Layout: PRIVATE HELPERS -> VERSION -> FORM LEVEL -> BLOCK TOOLBAR.
-- Status: NOT COMPILED. The report: SPSS8250_ARD (plsql/SPSS8250).
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8250
AS
    c_all_ports        CONSTANT VARCHAR2(2)  := '99';
    -- ARD server settings in SC_PORT_SETTING (user decision 2026-11-25): SYSOBJ_ID 999, PORT_CD 99
    c_settings_object  CONSTANT VARCHAR2(10) := '999';
    c_msg_ard_setting  CONSTANT VARCHAR2(200) := 'إعداد خادم التقارير غير موجود في SC_PORT_SETTING (SYSOBJ_ID 999، PORT_CD 99): ';
    c_ard_function     CONSTANT VARCHAR2(60) := 'LIB_APX_USR.SPSS8250_ARD.ARD_SPSS8250';
    c_ard_date_format  CONSTANT VARCHAR2(20) := 'YYYY-MM-MI';  -- date text read by SPSS8250_ARD (spec D3)

    -- Forms text (PU CHECK_VAL)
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

    -- Source: PU CHECK_VAL, COUNT (EXISTS) of CG$Q_SEA_DLVY_ITEMS. Only SEA_DLVY_ORDERS, SEA_DLVY_ITEMS and BL_OWNERS are
    -- inner joins in the Forms / RDF query (every other table is (+)), so they decide whether a row exists.
    FUNCTION delivery_order_count (p_port_cd    IN VARCHAR2,
                                   p_agent_nbr  IN VARCHAR2,
                                   p_do_nbr     IN VARCHAR2,
                                   p_do_iss_dt  IN DATE)
       RETURN NUMBER
    IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(1)
          INTO v_count
          FROM dual
         WHERE EXISTS (SELECT 1
                         FROM sea_dlvy_orders sdo, sea_dlvy_items sdi, bl_owners l_bo
                        WHERE sdo.port_cd = delivery_order_count.p_port_cd
                          AND sdo.do_nbr = delivery_order_count.p_do_nbr
                          AND sdo.shpg_agnt_nbr = delivery_order_count.p_agent_nbr
                          AND TO_CHAR(sdo.do_iss_dt, c_ard_date_format) = TO_CHAR(delivery_order_count.p_do_iss_dt, c_ard_date_format)
                          AND sdi.port_cd = sdo.port_cd
                          AND sdi.shpg_agnt_nbr = sdo.shpg_agnt_nbr
                          AND sdi.do_nbr = sdo.do_nbr
                          AND sdi.do_iss_dt = sdo.do_iss_dt
                          AND sdo.mfst_port_cd = l_bo.port_cd
                          AND sdo.mfst_type = l_bo.mfst_type
                          AND sdo.mfst_nbr = l_bo.mfst_nbr
                          AND sdo.mfst_dt = l_bo.mfst_dt
                          AND sdo.owner_nbr = l_bo.owner_nbr);
        RETURN v_count;
    END delivery_order_count;

    -- Source: REP.Run_Product(REPORTS, :PARAMETER.P_REPORT_PATH || :PARAMETER.P_REPORT_FILE, ...): ardpdf link of
    -- SPSS8250_ARD.ARD_SPSS8250, parameters in the order of SPSS8250_ARD_spec.sql: 1 P_CURR_PORT_CD, 2 P_DO_AGNT_NBR,
    -- 3 P_DO_NBR, 4 P_DO_ISS_DT ('YYYY-MM-MI'), 5 P_MODULE_NAME, 6 P_REPORT_NO. Not sent: DESTYPE, PARAMFORM, PRINTJOB,
    -- MAXIMIZE, ORACLE_SHUTDOWN (Reports options). ARD_URL / ARD_DSNAME: SC_PORT_SETTING (SYSOBJ_ID 999, PORT_CD 99).
    FUNCTION ard_link (p_curr_port_cd  IN VARCHAR2,
                       p_do_agnt_nbr   IN VARCHAR2,
                       p_do_nbr        IN VARCHAR2,
                       p_do_iss_dt     IN VARCHAR2,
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
               || ard_parameter(2, p_do_agnt_nbr)
               || ard_parameter(3, p_do_nbr)
               || ard_parameter(4, p_do_iss_dt)
               || ard_parameter(5, p_module_name)
               || ard_parameter(6, p_report_no)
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
        -- spec D2: the port starts with the user port (CHECK_VAL and the DO LOV used it when P_PORT_CD was empty)
        P_PORT_CD   := v_curr_port_cd;
        P_PORT_NAME := P_CURR_PORT_NAME;
    END WHEN_NEW_FORM_INSTANCE;

    -- =========================================================================
    -- BLOCK TOOLBAR
    -- =========================================================================

    -- Source: PU CHECK_VAL (see the spec, D1)
    PROCEDURE PRINT_CHECK_VAL (P_PORT_CD          IN  VARCHAR2,
                               P_SHIP_AGENT_NBR   IN  VARCHAR2,
                               P_DO_NBR           IN  VARCHAR2,
                               P_DO_ISS_DT        IN  VARCHAR2,
                               P_REPORT_NO        IN  VARCHAR2,
                               P_HERO_TITLE       IN  VARCHAR2,
                               P_CURR_PORT_CD     IN  VARCHAR2,
                               P_REPORT_URL       OUT VARCHAR2)
    IS
        -- IF :P_PORT_CD IS NULL THEN P_CURR_PORT_CD := :PARAMETER.P_CURR_PORT_CD
        v_port_cd     VARCHAR2(100) := NVL(page_value(P_PORT_CD), page_value(P_CURR_PORT_CD));
        v_agent_nbr   VARCHAR2(100) := page_value(P_SHIP_AGENT_NBR);
        v_do_nbr      VARCHAR2(100) := page_value(P_DO_NBR);
        v_do_iss_dt   DATE;
    BEGIN
        v_do_iss_dt := page_date(P_DO_ISS_DT);
        IF delivery_order_count(v_port_cd, v_agent_nbr, v_do_nbr, v_do_iss_dt) = 0 THEN
            FORMS_APX.CHECK_ERROR(c_msg_no_rows);
        END IF;
        P_REPORT_URL := ard_link(p_curr_port_cd => v_port_cd,
                                 p_do_agnt_nbr  => v_agent_nbr,
                                 p_do_nbr       => v_do_nbr,
                                 p_do_iss_dt    => TO_CHAR(v_do_iss_dt, c_ard_date_format),
                                 p_module_name  => P_HERO_TITLE,
                                 p_report_no    => P_REPORT_NO);
    END PRINT_CHECK_VAL;

END SPSS8250;
/
SHOW ERRORS
