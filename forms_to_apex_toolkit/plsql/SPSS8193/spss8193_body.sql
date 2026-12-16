-- =============================================================================
-- Package body: SPSS8193   (matches spss8193_spec.sql - f345 standard)
-- Source form : SPSS8193.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 002
-- Author      : Claude Code     Created: 2026-12-09   (see the spec history)
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK, no V('...'),
--        parameters named after their binds without I_ / IO_ / O_; inside SQL every parameter is qualified with its
--        member name; identifiers <= 30 bytes. Common helpers: FORMS_APX.
-- Layout: PRIVATE HELPERS -> VERSION -> FORM LEVEL -> BLOCK TOOLBAR -> PROGRAM UNITS.
-- Status: NOT COMPILED. The report: SPSS8193_ARD (plsql/SPSS8193).
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8193
AS
    c_all_ports        CONSTANT VARCHAR2(2)  := '99';         -- P_CURR_PORT_CD 99 = head office (all ports)
    -- ARD server settings in SC_PORT_SETTING (user decision 2026-11-25): SYSOBJ_ID 999, PORT_CD 99
    c_settings_object  CONSTANT VARCHAR2(10) := '999';
    c_msg_ard_setting  CONSTANT VARCHAR2(200) := 'إعداد خادم التقارير غير موجود في SC_PORT_SETTING (SYSOBJ_ID 999، PORT_CD 99): ';
    c_ard_function     CONSTANT VARCHAR2(60) := 'LIB_APX_USR.SPSS8193_ARD.ARD_SPSS8193';
    c_ard_date_format  CONSTANT VARCHAR2(20) := 'YYYY-MM-MI';  -- day compare of the SPSS81xx pages
    c_number_pattern   CONSTANT VARCHAR2(20) := '^[0-9]+$';
    c_default_type     CONSTANT VARCHAR2(1)  := '1';           -- PA.WHEN-NEW-RECORD-INSTANCE :DCLTN_TYPE := 1
    c_export_mode      CONSTANT NUMBER := 2;                   -- DCLTN_TYPE 3 / 4
    -- Forms texts (PU CHECK_VAL)
    c_msg_number       CONSTANT VARCHAR2(100) := 'يجب ادخال رقم البيان اولا';
    c_msg_type         CONSTANT VARCHAR2(100) := 'يجب اختيار نوع البيان اولا';
    c_msg_date         CONSTANT VARCHAR2(100) := 'يجب اختيار تاريخ البيان اولا';
    c_msg_no_dcltn     CONSTANT VARCHAR2(100) := 'لا يوجد بيان بهذه البيانات ';
    c_msg_no_rows      CONSTANT VARCHAR2(100) := 'هذا البيان لا توجد به حاويات موجهه للتفريغ فقط';

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================

    -- a value of the page (LOV return / item): trimmed text, never TO_NUMBER - a LOV may return characters
    -- (user rule 2026-12-09); a NUMBER column compared with it converts the text side only
    FUNCTION page_value (p_value IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        RETURN TRIM(p_value);
    END page_value;

    -- a key that must be a number (the DCLTN_ISN Additional Output): NULL when empty or not digits, no ORA-01722
    FUNCTION number_or_null (p_value IN VARCHAR2)
       RETURN NUMBER
    IS
    BEGIN
        IF REGEXP_LIKE(TRIM(p_value), c_number_pattern) THEN
            RETURN TO_NUMBER(TRIM(p_value));
        END IF;
        RETURN NULL;
    END number_or_null;

    -- ardpdf parameter: &P_PARAMETER<n>=<value>, URL-escaped (UTF-8)
    FUNCTION ard_parameter (p_n IN PLS_INTEGER, p_value IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        RETURN CHR(38) || 'P_PARAMETER' || p_n || '=' || UTL_URL.ESCAPE(p_value, TRUE, 'UTF-8');
    END ard_parameter;

    -- Source: PU CHECK_VAL, the count before REP.Run_Product: containers of the declaration without a
    -- VSSL_CNTNR_INSPCTS row (export mode: through VSSL_BLS; else: through the delivery orders). Only the joins that
    -- decide the rows are kept: the Forms outer joins (VSSL_MFSTS, IMPORTERS, DCLTN_GRPS, BRKR_MSTR) never remove one.
    FUNCTION unloading_count (p_port_cd    IN VARCHAR2,
                              p_dcltn_isn  IN NUMBER,
                              p_dcltn_mode IN NUMBER)
       RETURN NUMBER
    IS
        v_count NUMBER;
    BEGIN
        IF p_dcltn_mode = c_export_mode THEN
            SELECT COUNT(1)
              INTO v_count
              FROM dual
             WHERE EXISTS (SELECT 1
                             FROM vssl_cntnrs vc, vssl_bl_items vbi, declarations d, vssl_bls vb
                            WHERE NOT EXISTS (SELECT 1
                                                FROM vssl_cntnr_inspcts vi
                                               WHERE vi.port_cd = vc.port_cd AND vi.mfst_type = vc.mfst_type
                                                 AND vi.mfst_nbr = vc.mfst_nbr AND vi.mfst_dt = vc.mfst_dt
                                                 AND vi.cntnr_seq = vc.cntnr_seq)
                              AND vbi.port_cd = vc.port_cd AND vbi.mfst_type = vc.mfst_type
                              AND vbi.mfst_nbr = vc.mfst_nbr AND vbi.mfst_dt = vc.mfst_dt
                              AND vbi.cntnr_seq = vc.cntnr_seq
                              AND vbi.port_cd = vb.port_cd AND vbi.mfst_type = vb.mfst_type
                              AND vbi.mfst_dt = vb.mfst_dt AND vbi.mfst_nbr = vb.mfst_nbr AND vbi.bl_seq = vb.bl_seq
                              AND vb.port_cd = d.port_cd AND vb.dcltn_isn = d.dcltn_isn
                              AND (d.port_cd = unloading_count.p_port_cd OR unloading_count.p_port_cd IS NULL)
                              AND d.dcltn_isn = unloading_count.p_dcltn_isn
                              AND vbi.cntnr_seq IS NOT NULL);
        ELSE
            SELECT COUNT(1)
              INTO v_count
              FROM dual
             WHERE EXISTS (SELECT 1
                             FROM vssl_cntnrs vc, vssl_bl_items vbi, sea_dlvy_items sdi, sea_dlvy_orders sdo,
                                  declarations d, vssl_bls vb
                            WHERE NOT EXISTS (SELECT 1
                                                FROM vssl_cntnr_inspcts vi
                                               WHERE vi.port_cd = vc.port_cd AND vi.mfst_type = vc.mfst_type
                                                 AND vi.mfst_nbr = vc.mfst_nbr AND vi.mfst_dt = vc.mfst_dt
                                                 AND vi.cntnr_seq = vc.cntnr_seq)
                              AND vbi.port_cd = vc.port_cd AND vbi.mfst_type = vc.mfst_type
                              AND vbi.mfst_nbr = vc.mfst_nbr AND vbi.mfst_dt = vc.mfst_dt
                              AND vbi.cntnr_seq = vc.cntnr_seq
                              AND vbi.port_cd = sdi.mfst_port_cd AND vbi.mfst_type = sdi.mfst_type
                              AND vbi.mfst_dt = sdi.mfst_dt AND vbi.mfst_nbr = sdi.mfst_nbr
                              AND vbi.bl_seq = sdi.bl_seq AND vbi.item_seq = sdi.item_seq
                              AND sdi.port_cd = sdo.port_cd AND sdi.shpg_agnt_nbr = sdo.shpg_agnt_nbr
                              AND sdi.do_nbr = sdo.do_nbr AND sdi.do_iss_dt = sdo.do_iss_dt
                              AND sdo.port_cd = d.port_cd AND sdo.dcltn_isn = d.dcltn_isn
                              AND (d.port_cd = unloading_count.p_port_cd OR unloading_count.p_port_cd IS NULL)
                              AND d.dcltn_isn = unloading_count.p_dcltn_isn
                              AND vbi.port_cd = vb.port_cd AND vbi.mfst_type = vb.mfst_type
                              AND vbi.mfst_nbr = vb.mfst_nbr AND vbi.mfst_dt = vb.mfst_dt AND vbi.bl_seq = vb.bl_seq
                              AND vbi.cntnr_seq IS NOT NULL);
        END IF;
        RETURN v_count;
    END unloading_count;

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

    -- Source: WHEN-NEW-FORM-INSTANCE + PA.WHEN-NEW-RECORD-INSTANCE (see the spec)
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_REPORT_NO        OUT VARCHAR2,
                                      P_PORT_CD          OUT VARCHAR2,
                                      P_CURR_PORT_NAME   OUT VARCHAR2,
                                      P_DCLTN_TYPE       OUT VARCHAR2,
                                      P_MODULE_ID        IN  VARCHAR2,
                                      P_CURR_PORT_CD     IN  VARCHAR2)
    IS
        v_curr_port_cd VARCHAR2(100) := page_value(P_CURR_PORT_CD);
    BEGIN
        P_REPORT_NO := FORMS_APX.REPORT_NUMBER(P_MODULE_ID => P_MODULE_ID);
        IF NOT PORT_IS_VISIBLE(P_CURR_PORT_CD => P_CURR_PORT_CD) THEN
            -- SUGGESTION: Forms stopped with ORA-01403 on an unknown port; here the name stays empty
            SELECT MAX(p.port_name)
              INTO WHEN_NEW_FORM_INSTANCE.P_CURR_PORT_NAME
              FROM sd_ports p
             WHERE p.port_cd = v_curr_port_cd;
            P_PORT_CD    := TO_CHAR(v_curr_port_cd);
            P_DCLTN_TYPE := c_default_type;
        END IF;
    END WHEN_NEW_FORM_INSTANCE;

    -- Source: WHEN-NEW-FORM-INSTANCE, branch P_CURR_PORT_CD != 99
    FUNCTION PORT_IS_VISIBLE (P_CURR_PORT_CD IN VARCHAR2)
       RETURN BOOLEAN
    IS
    BEGIN
        RETURN NVL(P_CURR_PORT_CD, c_all_ports) = c_all_ports;
    END PORT_IS_VISIBLE;

    -- =========================================================================
    -- BLOCK TOOLBAR
    -- =========================================================================

    -- Source: PU CHECK_VAL (see the spec, D1 / D3)
    PROCEDURE PRINT_CHECK_VAL (P_PORT_CD          IN  VARCHAR2,
                               P_DCLTN_TYPE       IN  VARCHAR2,
                               P_D_DCLTN_NBR      IN  VARCHAR2,
                               P_P_DCLTN_ISN      IN  VARCHAR2,
                               P_START_DT         IN  VARCHAR2,
                               P_REPORT_NO        IN  VARCHAR2,
                               P_HERO_TITLE       IN  VARCHAR2,
                               P_CURR_PORT_CD     IN  VARCHAR2,
                               P_REPORT_URL       OUT VARCHAR2)
    IS
        -- outside head office the port is hidden and holds the user's port (WHEN-NEW-FORM-INSTANCE)
        v_port_cd     VARCHAR2(100) := CASE WHEN PORT_IS_VISIBLE(P_CURR_PORT_CD => P_CURR_PORT_CD)
                                     THEN page_value(P_PORT_CD)
                                     ELSE page_value(P_CURR_PORT_CD) END;
        v_dcltn_type  VARCHAR2(100) := page_value(P_DCLTN_TYPE);
        v_dcltn_nbr   VARCHAR2(100) := page_value(P_D_DCLTN_NBR);
        v_dcltn_dt    DATE;
        v_dcltn_mode  NUMBER;
        v_dcltn_isn   NUMBER := number_or_null(P_P_DCLTN_ISN);
        v_found       NUMBER;
    BEGIN
        IF v_dcltn_nbr IS NULL THEN
            FORMS_APX.CHECK_ERROR(c_msg_number);
        END IF;
        IF v_dcltn_type IS NULL THEN
            FORMS_APX.CHECK_ERROR(c_msg_type);
        END IF;
        IF P_START_DT IS NULL THEN
            FORMS_APX.CHECK_ERROR(c_msg_date);
        END IF;
        FORMS_APX.CHECK_ERROR(FORMS_APX.HIJRI_DATE_ERROR(P_START_DT));
        v_dcltn_dt := FORMS_APX.HIJRI_TEXT_TO_DATE(P_START_DT);
        -- if :DCLTN_TYPE in (1,2) then v_dcltn_mode := 1; if in (3,4) then 2 (other types: NULL = import branch)
        v_dcltn_mode := CASE WHEN v_dcltn_type IN ('1', '2') THEN 1 WHEN v_dcltn_type IN ('3', '4') THEN 2 END;
        -- the declaration chosen in the Popup LOV (R = DCLTN_ISN); it must still match the page values (spec D3)
        SELECT COUNT(1)
          INTO v_found
          FROM declarations d
         WHERE d.dcltn_isn = v_dcltn_isn
           AND d.dcltn_nbr = v_dcltn_nbr
           AND d.dcltn_type_cd = v_dcltn_type
           AND TO_CHAR(d.dcltn_dt, c_ard_date_format) = TO_CHAR(v_dcltn_dt, c_ard_date_format)
           AND (d.port_cd = v_port_cd OR v_port_cd IS NULL);
        IF v_found = 0 THEN
            FORMS_APX.CHECK_ERROR(c_msg_no_dcltn);
        END IF;
        IF unloading_count(v_port_cd, v_dcltn_isn, v_dcltn_mode) = 0 THEN
            FORMS_APX.CHECK_ERROR(c_msg_no_rows);
        END IF;
        P_REPORT_URL := PRINT_SPSS8193_ARD(p_curr_port_cd => TO_CHAR(v_port_cd),
                                           p_dcltn_isn    => TO_CHAR(v_dcltn_isn),
                                           p_dcltn_mode   => TO_CHAR(v_dcltn_mode),
                                           p_module_name  => P_HERO_TITLE,
                                           p_report_no    => P_REPORT_NO);
    END PRINT_CHECK_VAL;

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================

    -- Source: REP.Run_Product(REPORTS, V_REPORT_FILE, SYNCHRONOUS, RUNTIME, FILESYSTEM, PL_ID, NULL) - see the spec
    FUNCTION PRINT_SPSS8193_ARD (p_curr_port_cd     IN VARCHAR2,
                                 p_dcltn_isn        IN VARCHAR2,
                                 p_dcltn_mode       IN VARCHAR2,
                                 p_module_name      IN VARCHAR2,
                                 p_report_no        IN VARCHAR2)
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
               || ard_parameter(2, p_dcltn_isn)
               || ard_parameter(3, p_dcltn_mode)
               || ard_parameter(4, p_module_name)
               || ard_parameter(5, p_report_no)
               || CHR(38) || 'DsName=' || UTL_URL.ESCAPE(v_dsname, TRUE, 'UTF-8');
    END PRINT_SPSS8193_ARD;

END SPSS8193;
/
SHOW ERRORS
