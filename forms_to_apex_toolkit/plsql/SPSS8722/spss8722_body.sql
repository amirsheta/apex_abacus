-- =============================================================================
-- Package body: SPSS8722   (matches spss8722_spec.sql - f345 standard)
-- Source form : SPSS8722.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-12-16   (see the spec history)
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK, no V('...'),
--        parameters named after their binds without I_ / IO_ / O_; inside SQL every parameter is qualified with its
--        member name; identifiers <= 30 bytes. Common helpers: FORMS_APX.
-- Status: NOT COMPILED.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8722
AS
    c_fun_declaration   CONSTANT VARCHAR2(30)  := 'SPSS2141';
    c_fun_container     CONSTANT VARCHAR2(30)  := 'SPSS2143';
    c_default_port      CONSTANT NUMBER        := 30;   -- NVL(GNRL.GET_CUSTOMS_SETTING('PORT_CD', 999), 30)
    c_msg_from_dt       CONSTANT VARCHAR2(100) := 'من تاريخ';
    c_msg_to_dt         CONSTANT VARCHAR2(100) := 'الي تاريخ';
    c_msg_to_before     CONSTANT VARCHAR2(200) := 'قيمة التاريخ اقل من التاريخ السابق ';   -- TO_DT WHEN-VALIDATE-ITEM
    c_msg_unknown_fun   CONSTANT VARCHAR2(200) := 'خطأ داخلي في أكواد الوظائف - إتصل بالمساندة الفنية';   -- EXECUTE_FUNCTION
    c_msg_module_unknown CONSTANT VARCHAR2(200) := 'الشاشة المطلوبة غير معرفة داخل نظام الأمن او انها غير فعالة';
    c_msg_not_converted CONSTANT VARCHAR2(200) := ' لم تحول إلى APEX بعد';                -- APEX only
    c_msg_no_container  CONSTANT VARCHAR2(200) := 'اختر الحاوية أولا';                     -- APEX only (Forms: current record)

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================
    -- a Gregorian date text of the page (application format FORMS_APX.GREGORIAN_DATE_FORMAT) as a DATE; NULL if wrong
    FUNCTION page_date (p_text IN VARCHAR2)
       RETURN DATE
    IS
    BEGIN
        RETURN TO_DATE(TRIM(p_text), FORMS_APX.GREGORIAN_DATE_FORMAT);
    EXCEPTION
        WHEN OTHERS THEN
            RETURN NULL;
    END page_date;

    -- TMPLT EXECUTE_FUNCTION: the module of the function (SC_SYSTEM_OBJECTS.FUN_MODULE, SYS_TYPE 5 form / 6 report)
    -- (as SPSS2400.called_module)
    PROCEDURE called_module (p_code IN VARCHAR2, p_module_id IN NUMBER, p_file OUT VARCHAR2, p_name OUT VARCHAR2,
                             p_sysobj_id OUT NUMBER)
    IS
    BEGIN
        SELECT UPPER(REGEXP_REPLACE(TRIM(t.sys_os_file_name), '\..*$', '')), t.sys_aname, t.sysobj_id
          INTO p_file, p_name, p_sysobj_id
          FROM sc_system_objects f, sc_system_objects t
         WHERE UPPER(TRIM(f.sys_os_file_name)) = called_module.p_code AND f.mainsysobj_id = called_module.p_module_id
           AND f.sys_status = 1 AND t.sysobj_id = f.fun_module AND t.sys_type = 5 AND t.sys_status = 1 AND ROWNUM = 1;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_module_unknown);
    END called_module;

    -- APEX_PAGE.GET_URL of a page with the page items P<page>_<name> that exist on that page (as SPSS2400.page_url)
    FUNCTION page_url (p_app_id IN NUMBER, p_page IN NUMBER, p_names IN apex_t_varchar2, p_values IN apex_t_varchar2)
       RETURN VARCHAR2
    IS
        v_items  VARCHAR2(4000);
        v_values VARCHAR2(4000);
        v_cnt    NUMBER;
    BEGIN
        FOR i IN 1 .. p_names.COUNT LOOP
            SELECT COUNT(*) INTO v_cnt FROM apex_application_page_items api
             WHERE api.application_id = page_url.p_app_id AND api.page_id = page_url.p_page
               AND api.item_name = 'P' || page_url.p_page || '_' || p_names(i);
            IF v_cnt > 0 AND p_values(i) IS NOT NULL THEN
                v_items  := v_items || CASE WHEN v_items IS NOT NULL THEN ',' END || 'P' || p_page || '_' || p_names(i);
                v_values := v_values || CASE WHEN v_values IS NOT NULL THEN ',' END || REPLACE(p_values(i), ',', '');
            END IF;
        END LOOP;
        RETURN APEX_PAGE.GET_URL(p_application => p_app_id, p_page => p_page, p_request => 'CALLER_PARAMETERS',
                                 p_clear_cache => TO_CHAR(p_page), p_items => v_items, p_values => v_values,
                                 p_triggering_element => 'apex.jQuery(document)');
    END page_url;

    FUNCTION PKG_VERSION
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN V_INFO;
    END PKG_VERSION;

    -- =========================================================================
    -- BLOCK SRCH_BLK
    -- =========================================================================
    FUNCTION TO_DT_VALIDATION (P_FROM_DT IN VARCHAR2, P_TO_DT IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_from DATE := page_date(P_FROM_DT);
        v_to   DATE := page_date(P_TO_DT);
    BEGIN
        IF TRIM(P_TO_DT) IS NOT NULL AND v_to IS NULL THEN
            RETURN FORMS_APX.DATE_FORMAT_MESSAGE;
        END IF;
        IF v_to < v_from THEN
            RETURN c_msg_to_before;
        END IF;
        RETURN NULL;
    END TO_DT_VALIDATION;

    PROCEDURE SEARCH_CHECK (P_FROM_DT     IN     VARCHAR2,
                            P_TO_DT       IN     VARCHAR2,
                            P_PORT_CD        OUT VARCHAR2,
                            P_PORT_NAME      OUT VARCHAR2)
    IS
    BEGIN
        FORMS_APX.CHECK_ERROR(FORMS_APX.REQUIRED_VALIDATION(ITEM_VALUE => P_FROM_DT, ITEM_LABEL => c_msg_from_dt));
        FORMS_APX.CHECK_ERROR(FORMS_APX.REQUIRED_VALIDATION(ITEM_VALUE => P_TO_DT, ITEM_LABEL => c_msg_to_dt));
        IF page_date(P_FROM_DT) IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(FORMS_APX.DATE_FORMAT_MESSAGE);
        END IF;
        FORMS_APX.CHECK_ERROR(TO_DT_VALIDATION(P_FROM_DT, P_TO_DT));
        -- SRCH_BTN: :PARAMETER.PORT_CD := TO_NUMBER(NVL(gnrl.get_customs_setting('PORT_CD', 999), 30))
        P_PORT_CD := TO_CHAR(TO_NUMBER(NVL(gnrl.get_customs_setting('PORT_CD', 999), c_default_port)));
        -- VSSL_CNTNRS.POST-QUERY: SELECT PORT_NAME INTO :PORT_NAME FROM SD_PORTS WHERE PORT_CD = :PARAMETER.PORT_CD
        BEGIN
            SELECT p.port_name INTO SEARCH_CHECK.P_PORT_NAME FROM sd_ports p WHERE p.port_cd = SEARCH_CHECK.P_PORT_CD;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                P_PORT_NAME := NULL;
        END;
    END SEARCH_CHECK;

    FUNCTION HIJRI_DATE (P_DATE IN VARCHAR2)
       RETURN DATE
    IS
    BEGIN
        RETURN hijdate_db.to_hijri(page_date(P_DATE));
    END HIJRI_DATE;

    -- =========================================================================
    -- FUNCTIONS
    -- =========================================================================
    PROCEDURE CALL_FUNCTION (FUNCTION_CODE   IN     VARCHAR2,
                             P_VC_ROW_ID     IN     VARCHAR2,
                             P_MODULE_ID     IN     NUMBER,
                             APP_ID          IN     NUMBER,
                             P_CALL_URL         OUT VARCHAR2,
                             P_CALL_TARGET      OUT VARCHAR2)
    IS
        v_code   VARCHAR2(50) := UPPER(TRIM(FUNCTION_CODE));
        v_vc     vssl_cntnrs%ROWTYPE;
        v_dcltn  NUMBER;
        v_file   VARCHAR2(200);
        v_name   sc_system_objects.sys_aname%TYPE;
        v_obj    NUMBER;
        v_page   NUMBER;
    BEGIN
        P_CALL_TARGET := 'NONE';
        IF v_code NOT IN (c_fun_declaration, c_fun_container) THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_unknown_fun);   -- PU EXEC_FUNS: other codes do nothing
        END IF;
        IF TRIM(P_VC_ROW_ID) IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_container);
        END IF;
        SELECT * INTO v_vc FROM vssl_cntnrs vc WHERE vc.ROWID = CHARTOROWID(CALL_FUNCTION.P_VC_ROW_ID);
        -- DCLTN_ISN2 of the current record (VSSL_CNTNRS.POST-QUERY, first declaration; as the grid column)
        SELECT MIN(sdo.dcltn_isn)
          INTO v_dcltn
          FROM sea_dlvy_orders sdo, sea_dlvy_items sdi, vssl_bl_items vbi
         WHERE vbi.port_cd = v_vc.port_cd AND vbi.mfst_type = v_vc.mfst_type AND vbi.mfst_nbr = v_vc.mfst_nbr
           AND vbi.mfst_dt = v_vc.mfst_dt AND vbi.cntnr_seq = v_vc.cntnr_seq
           AND sdi.mfst_port_cd = vbi.port_cd AND sdi.mfst_type = vbi.mfst_type AND sdi.mfst_nbr = vbi.mfst_nbr
           AND sdi.mfst_dt = vbi.mfst_dt AND sdi.bl_seq = vbi.bl_seq AND sdi.item_seq = vbi.item_seq
           AND sdo.port_cd = sdi.port_cd AND sdo.shpg_agnt_nbr = sdi.shpg_agnt_nbr AND sdo.do_nbr = sdi.do_nbr
           AND sdo.do_iss_dt = sdi.do_iss_dt AND sdo.port_cd = v_vc.port_cd;
        called_module(v_code, P_MODULE_ID, v_file, v_name, v_obj);
        SELECT MIN(ap.page_id) INTO v_page FROM apex_application_pages ap
         WHERE ap.application_id = CALL_FUNCTION.APP_ID AND ap.page_name = v_file;
        IF v_page IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE('الشاشة «' || v_name || '»' || c_msg_not_converted);
        END IF;
        IF v_code = c_fun_declaration THEN
            -- EXEC_SPSS2141: P_DCLTN_ISN := :DCLTN_ISN2, P_PORT_CD := :PORT_CD
            P_CALL_URL := page_url(APP_ID, v_page, apex_t_varchar2('MODULE_ID', 'P_DCLTN_ISN', 'P_PORT_CD'),
                                   apex_t_varchar2(TO_CHAR(v_obj), TO_CHAR(v_dcltn), TO_CHAR(v_vc.port_cd)));
        ELSE
            -- EXEC_SPSS2143: container key + DCLTN_ISN2 + P_LIST 1 (P_CNTNR_MFST_DT 'MI-MM-YYYY' -> application Hijri text)
            P_CALL_URL := page_url(APP_ID, v_page,
                                   apex_t_varchar2('MODULE_ID', 'P_PORT_CD', 'P_CNTNR_MFST_PORT_CD', 'P_CNTNR_MFST_TYPE',
                                                   'P_CNTNR_MFST_NBR', 'P_CNTNR_MFST_DT', 'P_CNTNR_SEQ', 'P_CNTNR_MRK',
                                                   'P_DCLTN_ISN', 'P_LIST'),
                                   apex_t_varchar2(TO_CHAR(v_obj), TO_CHAR(v_vc.port_cd), TO_CHAR(v_vc.port_cd),
                                                   TO_CHAR(v_vc.mfst_type), TO_CHAR(v_vc.mfst_nbr),
                                                   FORMS_APX.HIJRI_TEXT(v_vc.mfst_dt), TO_CHAR(v_vc.cntnr_seq),
                                                   v_vc.cntnr_mrk, TO_CHAR(v_dcltn), '1'));
        END IF;
        P_CALL_TARGET := 'REDIRECT';
    END CALL_FUNCTION;
END SPSS8722;
/
SHOW ERRORS

CREATE OR REPLACE PUBLIC SYNONYM SPSS8722 FOR LIB_APX_USR.SPSS8722;

GRANT EXECUTE ON LIB_APX_USR.SPSS8722 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8722 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8722 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS8722 TO CUSTOMS;
