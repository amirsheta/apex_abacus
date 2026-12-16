-- =============================================================================
-- Package body: SPSS9204   (matches spss9204_spec.sql - f345 standard)
-- Source form : SPSS9204.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-12-16   (see the spec history)
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK, no V('...'),
--        parameters named after their binds without I_ / IO_ / O_; inside SQL every parameter is qualified with its
--        member name; identifiers <= 30 bytes. Common helpers: FORMS_APX.
-- Status: NOT COMPILED. The report: SPSS9204_ARD (plsql/SPSS9204).
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS9204
AS
    c_all_ports        CONSTANT VARCHAR2(2)  := '99';         -- P_CURR_PORT_CD 99 = head office (all ports)
    c_settings_object  CONSTANT VARCHAR2(10) := '999';        -- ARD server settings: SC_PORT_SETTING 999 / 99
    c_msg_ard_setting  CONSTANT VARCHAR2(200) := 'إعداد خادم التقارير غير موجود في SC_PORT_SETTING (SYSOBJ_ID 999، PORT_CD 99): ';
    c_ard_function     CONSTANT VARCHAR2(60) := 'LIB_APX_USR.SPSS9204_ARD.ARD_SPSS9204';
    c_ard_date_format  CONSTANT VARCHAR2(20) := 'YYYY-MM-MI';  -- Hijri date text read by SPSS9204_ARD
    c_compare_format   CONSTANT VARCHAR2(20) := 'RRRR-MM-MI';  -- CHECK_VAL date comparison

    c_msg_letter_or_period CONSTANT VARCHAR2(200) := 'يجب إدخال تاريخ الخطاب أو الفترة وليس كليهما';
    c_msg_end_before_start CONSTANT VARCHAR2(200) := 'تاريخ النهاية يجب أن يكون أكبر من تاريخ البداية';
    c_msg_seq_and_mark     CONSTANT VARCHAR2(200) := 'لا يمكن إدخال كل من مسلسل الصنف ورقم الشاسيه';
    c_msg_no_rows          CONSTANT VARCHAR2(200) := 'لا يوجد سجلات تحقق المطلوب';

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================

    -- a value of the page (LOV return / item): trimmed text, never TO_NUMBER - a LOV may return characters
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

    -- head office -> the port item, else the user port (:P_PORT_CD := P_CURR_PORT_CD)
    FUNCTION form_port (p_port_cd IN VARCHAR2, p_curr_port_cd IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        RETURN CASE WHEN NVL(page_value(p_curr_port_cd), c_all_ports) = c_all_ports
                    THEN page_value(p_port_cd) ELSE page_value(p_curr_port_cd) END;
    END form_port;

    -- PU CHECK_VAL V_COUNT: rows of VSSL_BL_ITEMS_JN with the filters of the RDF query (CHECK_VAL text kept)
    FUNCTION journal_count (p_mfst_type IN VARCHAR2, p_mfst_nbr IN VARCHAR2, p_mfst_dt IN DATE,
                            p_bl_seq IN VARCHAR2, p_item_seq IN VARCHAR2,
                            p_cntnr_seq IN VARCHAR2, p_item_mark IN VARCHAR2,
                            p_sup_port_cd IN VARCHAR2, p_supp_title_cd IN VARCHAR2, p_letter_nbr IN VARCHAR2,
                            p_user_id IN VARCHAR2, p_letter_dt IN DATE, p_start_dt IN DATE, p_end_dt IN DATE)
       RETURN NUMBER
    IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(1)
          INTO v_count
          FROM DUAL
         WHERE EXISTS (SELECT 1
                         FROM vssl_bl_items_jn j
                        WHERE j.mfst_type = journal_count.p_mfst_type
                          AND j.mfst_nbr = NVL(journal_count.p_mfst_nbr, j.mfst_nbr)
                          AND j.mfst_dt = NVL(journal_count.p_mfst_dt, j.mfst_dt)
                          AND j.bl_seq = NVL(journal_count.p_bl_seq, j.bl_seq)
                          AND j.item_seq = NVL(journal_count.p_item_seq, j.item_seq)
                          AND (j.cntnr_seq = NVL(journal_count.p_cntnr_seq, j.cntnr_seq)
                               OR journal_count.p_cntnr_seq IS NULL)
                          AND (j.item_mark LIKE NVL('%' || journal_count.p_item_mark || '%', j.item_mark)
                               OR journal_count.p_item_mark IS NULL)
                          AND j.supp_srce_cd = NVL(journal_count.p_sup_port_cd, j.supp_srce_cd)
                          AND j.supp_title_cd = NVL(journal_count.p_supp_title_cd, j.supp_title_cd)
                          AND j.supp_letr_no = NVL(journal_count.p_letter_nbr, j.supp_letr_no)
                          AND j.jn_oracle_user = NVL(journal_count.p_user_id, j.jn_oracle_user)
                          AND TO_CHAR(j.supp_letr_dt, c_compare_format)
                              = TO_CHAR(NVL(journal_count.p_letter_dt, j.supp_letr_dt), c_compare_format)
                          AND TO_CHAR(j.supp_letr_dt, c_compare_format)
                              >= TO_CHAR(NVL(journal_count.p_start_dt, j.supp_letr_dt), c_compare_format)
                          AND TO_CHAR(j.supp_letr_dt, c_compare_format)
                              <= TO_CHAR(NVL(journal_count.p_end_dt, j.supp_letr_dt), c_compare_format));
        RETURN v_count;
    END journal_count;

    -- ardpdf parameter: &P_PARAMETER<n>=<value>, URL-escaped (UTF-8)
    FUNCTION ard_parameter (p_n IN PLS_INTEGER, p_value IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        RETURN CHR(38) || 'P_PARAMETER' || p_n || '=' || UTL_URL.ESCAPE(p_value, TRUE, 'UTF-8');
    END ard_parameter;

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
            RETURN;
        END IF;
        P_PORT_CD := v_curr_port_cd;
        SELECT p.port_name
          INTO WHEN_NEW_FORM_INSTANCE.P_CURR_PORT_NAME
          FROM sd_ports p
         WHERE p.port_cd = v_curr_port_cd;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            NULL;   -- SUGGESTION: Forms stopped with ORA-01403 on an unknown port; here the name stays empty
    END WHEN_NEW_FORM_INSTANCE;

    FUNCTION PORT_IS_VISIBLE (P_CURR_PORT_CD IN VARCHAR2)
       RETURN BOOLEAN
    IS
    BEGIN
        RETURN NVL(P_CURR_PORT_CD, c_all_ports) = c_all_ports;
    END PORT_IS_VISIBLE;

    -- =========================================================================
    -- BLOCK CALLING_PARAMETERS
    -- =========================================================================

    FUNCTION USER_ID_VALIDATION (P_PORT_CD        IN VARCHAR2,
                                 P_USER_ID        IN VARCHAR2,
                                 P_CURR_PORT_CD   IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_user  VARCHAR2(240) := page_value(P_USER_ID);
        v_port  VARCHAR2(100) := form_port(P_PORT_CD, P_CURR_PORT_CD);
        v_count NUMBER;
    BEGIN
        IF v_user IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(1)
          INTO v_count
          FROM sc_users u
         WHERE u.port_cd = v_port
           AND u.user_id = v_user;
        IF v_count = 0 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(1, 80);
        END IF;
        RETURN NULL;
    END USER_ID_VALIDATION;

    FUNCTION MANIFEST_VALIDATION (P_PORT_CD        IN VARCHAR2,
                                  P_MFST_TYPE      IN VARCHAR2,
                                  P_MFST_NBR       IN VARCHAR2,
                                  P_CURR_PORT_CD   IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_nbr   VARCHAR2(100) := page_value(P_MFST_NBR);
        v_port  VARCHAR2(100) := form_port(P_PORT_CD, P_CURR_PORT_CD);
        v_type  VARCHAR2(100) := page_value(P_MFST_TYPE);
        v_count NUMBER;
    BEGIN
        IF v_nbr IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(1)
          INTO v_count
          FROM vssl_mfsts m
         WHERE m.port_cd = v_port
           AND m.mfst_type = v_type
           AND m.mfst_nbr = v_nbr;
        IF v_count = 0 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 710);
        END IF;
        RETURN NULL;
    END MANIFEST_VALIDATION;

    FUNCTION BL_VALIDATION (P_PORT_CD        IN VARCHAR2,
                            P_MFST_TYPE      IN VARCHAR2,
                            P_MFST_NBR       IN VARCHAR2,
                            P_MFST_DT        IN VARCHAR2,
                            P_BL_SEQ         IN VARCHAR2,
                            P_CURR_PORT_CD   IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_nbr   VARCHAR2(100) := page_value(P_MFST_NBR);
        v_seq   VARCHAR2(100) := page_value(P_BL_SEQ);
        v_port  VARCHAR2(100) := form_port(P_PORT_CD, P_CURR_PORT_CD);
        v_type  VARCHAR2(100) := page_value(P_MFST_TYPE);
        v_dt    DATE;
        v_count NUMBER;
    BEGIN
        IF v_nbr IS NULL OR P_MFST_DT IS NULL OR v_seq IS NULL THEN
            RETURN NULL;
        END IF;
        v_dt := page_date(P_MFST_DT);
        SELECT COUNT(1)
          INTO v_count
          FROM vssl_bls b
         WHERE b.port_cd = v_port
           AND b.mfst_type = v_type
           AND b.mfst_nbr = v_nbr
           AND b.mfst_dt = v_dt
           AND b.bl_seq = v_seq;
        IF v_count = 0 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 255);
        END IF;
        RETURN NULL;
    END BL_VALIDATION;

    FUNCTION ITEM_VALIDATION (P_PORT_CD        IN VARCHAR2,
                              P_MFST_TYPE      IN VARCHAR2,
                              P_MFST_NBR       IN VARCHAR2,
                              P_MFST_DT        IN VARCHAR2,
                              P_BL_SEQ         IN VARCHAR2,
                              P_ITEM_SEQ       IN VARCHAR2,
                              P_CURR_PORT_CD   IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_nbr   VARCHAR2(100) := page_value(P_MFST_NBR);
        v_bl    VARCHAR2(100) := page_value(P_BL_SEQ);
        v_seq   VARCHAR2(100) := page_value(P_ITEM_SEQ);
        v_port  VARCHAR2(100) := form_port(P_PORT_CD, P_CURR_PORT_CD);
        v_type  VARCHAR2(100) := page_value(P_MFST_TYPE);
        v_dt    DATE;
        v_count NUMBER;
    BEGIN
        IF v_nbr IS NULL OR P_MFST_DT IS NULL OR v_bl IS NULL OR v_seq IS NULL THEN
            RETURN NULL;
        END IF;
        v_dt := page_date(P_MFST_DT);
        SELECT COUNT(1)
          INTO v_count
          FROM vssl_bl_items i
         WHERE i.port_cd = v_port
           AND i.mfst_type = v_type
           AND i.mfst_nbr = v_nbr
           AND i.mfst_dt = v_dt
           AND i.bl_seq = v_bl
           AND i.item_seq = v_seq;
        IF v_count = 0 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 83);
        END IF;
        RETURN NULL;
    END ITEM_VALIDATION;

    FUNCTION CONTAINER_VALIDATION (P_PORT_CD        IN VARCHAR2,
                                   P_MFST_TYPE      IN VARCHAR2,
                                   P_MFST_NBR       IN VARCHAR2,
                                   P_MFST_DT        IN VARCHAR2,
                                   P_CNTNR_SEQ      IN VARCHAR2,
                                   P_CURR_PORT_CD   IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_nbr   VARCHAR2(100) := page_value(P_MFST_NBR);
        v_seq   VARCHAR2(100) := page_value(P_CNTNR_SEQ);
        v_port  VARCHAR2(100) := form_port(P_PORT_CD, P_CURR_PORT_CD);
        v_type  VARCHAR2(100) := page_value(P_MFST_TYPE);
        v_dt    DATE;
        v_count NUMBER;
    BEGIN
        IF v_nbr IS NULL OR P_MFST_DT IS NULL OR v_seq IS NULL THEN
            RETURN NULL;
        END IF;
        v_dt := page_date(P_MFST_DT);
        SELECT COUNT(1)
          INTO v_count
          FROM vssl_cntnrs c
         WHERE c.port_cd = v_port
           AND c.mfst_type = v_type
           AND c.mfst_nbr = v_nbr
           AND c.mfst_dt = v_dt
           AND c.cntnr_seq = v_seq;
        IF v_count = 0 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 740);
        END IF;
        RETURN NULL;
    END CONTAINER_VALIDATION;

    -- =========================================================================
    -- BLOCK TOOLBAR
    -- =========================================================================

    PROCEDURE PRINT_CHECK_VAL (P_PORT_CD        IN  VARCHAR2,
                               P_START_DT       IN  VARCHAR2,
                               P_END_DT         IN  VARCHAR2,
                               P_SUP_PORT_CD    IN  VARCHAR2,
                               P_SUPP_TITLE_CD  IN  VARCHAR2,
                               P_LETTER_NBR     IN  VARCHAR2,
                               P_LETTER_DT      IN  VARCHAR2,
                               P_USER_ID        IN  VARCHAR2,
                               P_MFST_TYPE      IN  VARCHAR2,
                               P_MFST_NBR       IN  VARCHAR2,
                               P_MFST_DT        IN  VARCHAR2,
                               P_BL_SEQ         IN  VARCHAR2,
                               P_ITEM_SEQ       IN  VARCHAR2,
                               P_CNTNR_SEQ      IN  VARCHAR2,
                               P_ITEM_MARK      IN  VARCHAR2,
                               P_REPORT_NO      IN  VARCHAR2,
                               P_HERO_TITLE     IN  VARCHAR2,
                               P_CURR_PORT_CD   IN  VARCHAR2,
                               P_REPORT_URL     OUT VARCHAR2)
    IS
        v_start_dt  DATE := page_date(P_START_DT);
        v_end_dt    DATE := page_date(P_END_DT);
        v_letter_dt DATE := page_date(P_LETTER_DT);
        v_mfst_dt   DATE := page_date(P_MFST_DT);
    BEGIN
        IF v_letter_dt IS NOT NULL AND (v_start_dt IS NOT NULL OR v_end_dt IS NOT NULL) THEN
            FORMS_APX.CHECK_ERROR(c_msg_letter_or_period);
        END IF;
        IF v_start_dt IS NOT NULL AND v_end_dt IS NOT NULL
           AND TO_CHAR(v_end_dt, c_compare_format) < TO_CHAR(v_start_dt, c_compare_format) THEN
            FORMS_APX.CHECK_ERROR(c_msg_end_before_start);
        END IF;
        IF page_value(P_ITEM_SEQ) IS NOT NULL AND page_value(P_ITEM_MARK) IS NOT NULL THEN
            FORMS_APX.CHECK_ERROR(c_msg_seq_and_mark);
        END IF;
        IF journal_count(page_value(P_MFST_TYPE), page_value(P_MFST_NBR), v_mfst_dt,
                         page_value(P_BL_SEQ), page_value(P_ITEM_SEQ),
                         page_value(P_CNTNR_SEQ), page_value(P_ITEM_MARK), page_value(P_SUP_PORT_CD),
                         page_value(P_SUPP_TITLE_CD), page_value(P_LETTER_NBR), page_value(P_USER_ID), v_letter_dt,
                         v_start_dt, v_end_dt) = 0 THEN
            FORMS_APX.CHECK_ERROR(c_msg_no_rows);
        END IF;
        P_REPORT_URL := PRINT_SPSS9204_ARD(p_curr_port_cd  => form_port(P_PORT_CD, P_CURR_PORT_CD),
                                           p_start_dt      => TO_CHAR(v_start_dt, c_ard_date_format),
                                           p_end_dt        => TO_CHAR(v_end_dt, c_ard_date_format),
                                           p_sup_port_cd   => page_value(P_SUP_PORT_CD),
                                           p_supp_title_cd => page_value(P_SUPP_TITLE_CD),
                                           p_letter_nbr    => page_value(P_LETTER_NBR),
                                           p_letter_dt     => TO_CHAR(v_letter_dt, c_ard_date_format),
                                           p_user_id       => page_value(P_USER_ID),
                                           p_mfst_type     => page_value(P_MFST_TYPE),
                                           p_mfst_nbr      => page_value(P_MFST_NBR),
                                           p_mfst_dt       => TO_CHAR(v_mfst_dt, c_ard_date_format),
                                           p_bl_seq        => page_value(P_BL_SEQ),
                                           p_item_seq      => page_value(P_ITEM_SEQ),
                                           p_cntnr_seq     => page_value(P_CNTNR_SEQ),
                                           p_item_mark     => page_value(P_ITEM_MARK),
                                           p_module_name   => P_HERO_TITLE,
                                           p_report_no     => P_REPORT_NO);
    END PRINT_CHECK_VAL;

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================

    FUNCTION PRINT_SPSS9204_ARD (p_curr_port_cd   IN VARCHAR2,
                                 p_start_dt       IN VARCHAR2,
                                 p_end_dt         IN VARCHAR2,
                                 p_sup_port_cd    IN VARCHAR2,
                                 p_supp_title_cd  IN VARCHAR2,
                                 p_letter_nbr     IN VARCHAR2,
                                 p_letter_dt      IN VARCHAR2,
                                 p_user_id        IN VARCHAR2,
                                 p_mfst_type      IN VARCHAR2,
                                 p_mfst_nbr       IN VARCHAR2,
                                 p_mfst_dt        IN VARCHAR2,
                                 p_bl_seq         IN VARCHAR2,
                                 p_item_seq       IN VARCHAR2,
                                 p_cntnr_seq      IN VARCHAR2,
                                 p_item_mark      IN VARCHAR2,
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
               || ard_parameter(2, p_start_dt)
               || ard_parameter(3, p_end_dt)
               || ard_parameter(4, p_sup_port_cd)
               || ard_parameter(5, p_supp_title_cd)
               || ard_parameter(6, p_letter_nbr)
               || ard_parameter(7, p_letter_dt)
               || ard_parameter(8, p_user_id)
               || ard_parameter(9, p_mfst_type)
               || ard_parameter(10, p_mfst_nbr)
               || ard_parameter(11, p_mfst_dt)
               || ard_parameter(12, p_bl_seq)
               || ard_parameter(13, p_item_seq)
               || ard_parameter(14, p_cntnr_seq)
               || ard_parameter(15, p_item_mark)
               || ard_parameter(16, p_module_name)
               || ard_parameter(17, p_report_no)
               || CHR(38) || 'DsName=' || UTL_URL.ESCAPE(v_dsname, TRUE, 'UTF-8');
    END PRINT_SPSS9204_ARD;

END SPSS9204;
/
SHOW ERRORS
