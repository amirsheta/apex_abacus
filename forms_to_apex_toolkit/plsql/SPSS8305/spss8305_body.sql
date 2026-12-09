-- =============================================================================
-- Package body: SPSS8305   (matches spss8305_spec.sql - f345 standard)
-- Source form : SPSS8305.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-12-10   (see the spec history)
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK, no V('...'),
--        parameters named after their binds without I_ / IO_ / O_; inside SQL every parameter is qualified with its
--        member name; identifiers <= 30 bytes. Common helpers: FORMS_APX.
-- Layout: PRIVATE HELPERS -> VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS -> BLOCK TOOLBAR.
-- Status: NOT COMPILED. The report: SPSS8305_ARD (plsql/SPSS8305).
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8305
AS
    c_all_ports        CONSTANT VARCHAR2(2)  := '99';
    -- ARD server settings in SC_PORT_SETTING (user decision 2026-11-25): SYSOBJ_ID 999, PORT_CD 99
    c_settings_object  CONSTANT VARCHAR2(10) := '999';
    c_msg_ard_setting  CONSTANT VARCHAR2(200) := 'إعداد خادم التقارير غير موجود في SC_PORT_SETTING (SYSOBJ_ID 999، PORT_CD 99): ';
    c_ard_function     CONSTANT VARCHAR2(60) := 'LIB_APX_USR.SPSS8305_ARD.ARD_SPSS8305';
    c_ard_date_format  CONSTANT VARCHAR2(20) := 'YYYY-MM-MI';  -- period compare + date text read by SPSS8305_ARD (spec D3)

    -- Forms texts (PU CHECK_VAL)
    c_msg_both         CONSTANT VARCHAR2(100) := 'أدخل رقم المستورد أو اسم المالك وليس كليهما';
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

    -- Source: PU CHECK_VAL, COUNT (EXISTS) on BA_STRG_REQS / BA_STRG_REQ_ITEMS (+ BA_OWNERSHIPS for the importer);
    -- the owner filter is applied (spec D3: the form compared its local variable with itself)
    FUNCTION storage_request_count (p_goods_origin_cd IN VARCHAR2,
                                    p_impr_nbr        IN VARCHAR2,
                                    p_owner_name      IN VARCHAR2,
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
                         FROM ba_strg_reqs basr, ba_strg_req_items sri
                        WHERE basr.goods_origin_cd = NVL(storage_request_count.p_goods_origin_cd, basr.goods_origin_cd)
                          AND basr.req_sta_cd = c_request_approved
                          AND (TO_CHAR(basr.strg_req_dt, c_ard_date_format) >= TO_CHAR(storage_request_count.p_start_dt, c_ard_date_format)
                               OR storage_request_count.p_start_dt IS NULL)
                          AND (TO_CHAR(basr.strg_req_dt, c_ard_date_format) <= TO_CHAR(storage_request_count.p_end_dt, c_ard_date_format)
                               OR storage_request_count.p_end_dt IS NULL)
                          AND sri.port_cd = basr.port_cd AND sri.strg_req_nbr = basr.strg_req_nbr
                          AND sri.strg_req_dt = basr.strg_req_dt
                          AND (storage_request_count.p_impr_nbr IS NULL
                               OR EXISTS (SELECT NULL
                                            FROM ba_ownerships bo
                                           WHERE bo.port_cd = basr.port_cd AND bo.strg_req_nbr = basr.strg_req_nbr
                                             AND bo.strg_req_dt = basr.strg_req_dt
                                             AND bo.impr_nbr = storage_request_count.p_impr_nbr))
                          AND (storage_request_count.p_owner_name IS NULL
                               OR basr.owner_name LIKE '%' || storage_request_count.p_owner_name || '%'));
        RETURN v_count;
    END storage_request_count;

    -- Source: REP.Run_Product(REPORTS, :PARAMETER.P_REPORT_PATH || :PARAMETER.P_REPORT_FILE, ...): ardpdf link of
    -- SPSS8305_ARD.ARD_SPSS8305, parameters in the order of SPSS8305_ARD_spec.sql: 1 CG$P_START_DATE, 2 CG$P_END_DATE
    -- ('YYYY-MM-MI'), 3 CG$P_GOODS_ORIGIN, 4 IMPR_NBR, 5 OWNER_NAME (P_ADD_WHERE, spec D2), 6 P_CURR_PORT_CD (header),
    -- 7 P_MODULE_NAME, 8 P_REPORT_NO. Not sent: DESTYPE, PARAMFORM, PRINTJOB, MAXIMIZE, ORACLE_SHUTDOWN (Reports
    -- options). ARD_URL / ARD_DSNAME: SC_PORT_SETTING (SYSOBJ_ID 999, PORT_CD 99).
    FUNCTION ard_link (p_start_dt        IN VARCHAR2,
                       p_end_dt          IN VARCHAR2,
                       p_goods_origin_cd IN VARCHAR2,
                       p_impr_nbr        IN VARCHAR2,
                       p_owner_name      IN VARCHAR2,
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
               || ard_parameter(4, p_impr_nbr)
               || ard_parameter(5, p_owner_name)
               || ard_parameter(6, p_curr_port_cd)
               || ard_parameter(7, p_module_name)
               || ard_parameter(8, p_report_no)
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
    -- BLOCK CALLING_PARAMETERS
    -- =========================================================================

    -- Source: IMPR_NBR.WHEN-VALIDATE-ITEM (see the spec)
    FUNCTION IMPR_NBR_VALIDATION (P_IMPR_NBR       IN VARCHAR2,
                                  P_CURR_PORT_CD   IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_count        NUMBER;
        v_port_cd      VARCHAR2(100) := page_value(P_CURR_PORT_CD);
        v_impr_nbr     VARCHAR2(100) := page_value(P_IMPR_NBR);
    BEGIN
        IF v_impr_nbr IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(*)
          INTO v_count
          FROM importers i
         WHERE i.port_cd = v_port_cd
           AND i.impr_nbr = v_impr_nbr;
        IF v_count <> 1 THEN   -- NO_DATA_FOUND OR TOO_MANY_ROWS
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 220);
        END IF;
        RETURN NULL;
    END IMPR_NBR_VALIDATION;

    -- =========================================================================
    -- BLOCK TOOLBAR
    -- =========================================================================

    -- Source: PU CHECK_VAL (see the spec, D1 / D2 / D3)
    PROCEDURE PRINT_CHECK_VAL (P_GOODS_ORIGIN_CD  IN  VARCHAR2,
                               P_IMPR_NBR         IN  VARCHAR2,
                               P_OWNER_NAME       IN  VARCHAR2,
                               P_START_DT         IN  VARCHAR2,
                               P_END_DT           IN  VARCHAR2,
                               P_REPORT_NO        IN  VARCHAR2,
                               P_HERO_TITLE       IN  VARCHAR2,
                               P_CURR_PORT_CD     IN  VARCHAR2,
                               P_REPORT_URL       OUT VARCHAR2)
    IS
        v_goods_origin_cd VARCHAR2(100) := page_value(P_GOODS_ORIGIN_CD);
        v_impr_nbr        VARCHAR2(100) := page_value(P_IMPR_NBR);
        v_owner_name      VARCHAR2(100) := page_value(P_OWNER_NAME);
        v_start_dt        DATE;
        v_end_dt          DATE;
    BEGIN
        IF v_impr_nbr IS NOT NULL AND v_owner_name IS NOT NULL THEN
            FORMS_APX.CHECK_ERROR(c_msg_both);
        END IF;
        FORMS_APX.CHECK_ERROR(IMPR_NBR_VALIDATION(P_IMPR_NBR => v_impr_nbr, P_CURR_PORT_CD => P_CURR_PORT_CD));
        v_start_dt := page_date(P_START_DT);
        v_end_dt   := page_date(P_END_DT);
        IF storage_request_count(v_goods_origin_cd, v_impr_nbr, v_owner_name, v_start_dt, v_end_dt) = 0 THEN
            FORMS_APX.CHECK_ERROR(c_msg_no_rows);
        END IF;
        P_REPORT_URL := ard_link(p_start_dt        => TO_CHAR(v_start_dt, c_ard_date_format),
                                 p_end_dt          => TO_CHAR(v_end_dt, c_ard_date_format),
                                 p_goods_origin_cd => v_goods_origin_cd,
                                 p_impr_nbr        => v_impr_nbr,
                                 p_owner_name      => v_owner_name,
                                 p_curr_port_cd    => page_value(P_CURR_PORT_CD),
                                 p_module_name     => P_HERO_TITLE,
                                 p_report_no       => P_REPORT_NO);
    END PRINT_CHECK_VAL;

END SPSS8305;
/
SHOW ERRORS
