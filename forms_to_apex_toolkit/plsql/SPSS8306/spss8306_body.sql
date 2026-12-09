-- =============================================================================
-- Package body: SPSS8306   (matches spss8306_spec.sql - f345 standard)
-- Source form : SPSS8306.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-12-10   (see the spec history)
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK, no V('...'),
--        parameters named after their binds without I_ / IO_ / O_; inside SQL every parameter is qualified with its
--        member name; identifiers <= 30 bytes. Common helpers: FORMS_APX.
-- Layout: PRIVATE HELPERS -> VERSION -> FORM LEVEL -> BLOCK TOOLBAR.
-- Status: NOT COMPILED. The report: SPSS8306_ARD (plsql/SPSS8306).
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8306
AS
    c_all_ports        CONSTANT VARCHAR2(2)  := '99';
    -- ARD server settings in SC_PORT_SETTING (user decision 2026-11-25): SYSOBJ_ID 999, PORT_CD 99
    c_settings_object  CONSTANT VARCHAR2(10) := '999';
    c_msg_ard_setting  CONSTANT VARCHAR2(200) := 'إعداد خادم التقارير غير موجود في SC_PORT_SETTING (SYSOBJ_ID 999، PORT_CD 99): ';
    c_ard_function     CONSTANT VARCHAR2(60) := 'LIB_APX_USR.SPSS8306_ARD.ARD_SPSS8306';
    c_ard_date_format  CONSTANT VARCHAR2(20) := 'YYYY-MM-MI';  -- period compare + date text read by SPSS8306_ARD (spec D4)

    -- Forms texts (PU CHECK_VAL)
    c_msg_no_rows      CONSTANT VARCHAR2(100) := ' لا توجد سجلا ت تحقق المطلوب ';
    c_request_approved CONSTANT NUMBER        := 4;   -- REQ_STA_CD of CHECK_VAL / the RDF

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

    -- Source: PU CHECK_VAL, COUNT (EXISTS) on BA_REPKG_REQS / BA_STRG_REQ_ITEMS / BA_STRG_REQS; GOODS_ORIGIN_CD of
    -- BA_STRG_REQS (spec D2) and a resulting item required as in the RDF (spec D3)
    FUNCTION repackaging_request_count (p_goods_origin_cd IN VARCHAR2,
                                        p_start_dt        IN DATE,
                                        p_end_dt          IN DATE)
       RETURN NUMBER
    IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(1)
          INTO v_count
          FROM dual
         WHERE EXISTS (SELECT 1
                         FROM ba_repkg_reqs brr, ba_strg_req_items sri, ba_strg_reqs basr
                        WHERE basr.goods_origin_cd = NVL(repackaging_request_count.p_goods_origin_cd, basr.goods_origin_cd)
                          AND brr.req_sta_cd = c_request_approved
                          AND (TO_CHAR(brr.repkg_req_dt, c_ard_date_format) >= TO_CHAR(repackaging_request_count.p_start_dt, c_ard_date_format)
                               OR repackaging_request_count.p_start_dt IS NULL)
                          AND (TO_CHAR(brr.repkg_req_dt, c_ard_date_format) <= TO_CHAR(repackaging_request_count.p_end_dt, c_ard_date_format)
                               OR repackaging_request_count.p_end_dt IS NULL)
                          AND brr.port_cd = sri.port_cd AND brr.repkg_req_nbr = sri.repkg_req_nbr
                          AND brr.repkg_req_dt = sri.repkg_req_dt
                          AND basr.port_cd = sri.port_cd AND basr.strg_req_nbr = sri.strg_req_nbr
                          AND basr.strg_req_dt = sri.strg_req_dt
                          AND EXISTS (SELECT NULL
                                        FROM ba_rpkg_rsltd_items rri
                                       WHERE rri.port_cd = sri.port_cd AND rri.strg_req_nbr = sri.strg_req_nbr
                                         AND rri.strg_req_dt = sri.strg_req_dt AND rri.strd_item_seq = sri.strd_item_seq));
        RETURN v_count;
    END repackaging_request_count;

    -- Source: REP.Run_Product(REPORTS, :PARAMETER.P_REPORT_PATH || :PARAMETER.P_REPORT_FILE, ...): ardpdf link of
    -- SPSS8306_ARD.ARD_SPSS8306, parameters in the order of SPSS8306_ARD_spec.sql: 1 CG$P_START_DATE, 2 CG$P_END_DATE
    -- ('YYYY-MM-MI'), 3 CG$P_GOODS_ORIGIN, 4 P_CURR_PORT_CD (header), 5 P_MODULE_NAME,
    -- 6 P_REPORT_NO. Not sent: DESTYPE, PARAMFORM, PRINTJOB, MAXIMIZE, ORACLE_SHUTDOWN (Reports
    -- options). ARD_URL / ARD_DSNAME: SC_PORT_SETTING (SYSOBJ_ID 999, PORT_CD 99).
    FUNCTION ard_link (p_start_dt        IN VARCHAR2,
                       p_end_dt          IN VARCHAR2,
                       p_goods_origin_cd IN VARCHAR2,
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
               || 'func_name=' || c_ard_function
               || ard_parameter(1, p_start_dt)
               || ard_parameter(2, p_end_dt)
               || ard_parameter(3, p_goods_origin_cd)
               || ard_parameter(4, p_curr_port_cd)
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
    END WHEN_NEW_FORM_INSTANCE;

    -- =========================================================================
    -- BLOCK TOOLBAR
    -- =========================================================================

    -- Source: PU CHECK_VAL (see the spec, D1 / D2 / D3)
    PROCEDURE PRINT_CHECK_VAL (P_GOODS_ORIGIN_CD  IN  VARCHAR2,
                               P_START_DT         IN  VARCHAR2,
                               P_END_DT           IN  VARCHAR2,
                               P_REPORT_NO        IN  VARCHAR2,
                               P_HERO_TITLE       IN  VARCHAR2,
                               P_CURR_PORT_CD     IN  VARCHAR2,
                               P_REPORT_URL       OUT VARCHAR2)
    IS
        v_goods_origin_cd VARCHAR2(100) := page_value(P_GOODS_ORIGIN_CD);
        v_start_dt        DATE;
        v_end_dt          DATE;
    BEGIN
        v_start_dt := page_date(P_START_DT);
        v_end_dt   := page_date(P_END_DT);
        IF repackaging_request_count(v_goods_origin_cd, v_start_dt, v_end_dt) = 0 THEN
            FORMS_APX.CHECK_ERROR(c_msg_no_rows);
        END IF;
        P_REPORT_URL := ard_link(p_start_dt        => TO_CHAR(v_start_dt, c_ard_date_format),
                                 p_end_dt          => TO_CHAR(v_end_dt, c_ard_date_format),
                                 p_goods_origin_cd => v_goods_origin_cd,
                                 p_curr_port_cd    => page_value(P_CURR_PORT_CD),
                                 p_module_name     => P_HERO_TITLE,
                                 p_report_no       => P_REPORT_NO);
    END PRINT_CHECK_VAL;

END SPSS8306;
/
SHOW ERRORS
