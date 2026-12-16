-- =============================================================================
-- Package body: SPSS8955   (matches spss8955_spec.sql - f345 standard)
-- Source form : SPSS8955.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-12-16   (see the spec history)
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK, no V('...'),
--        parameters named after their binds without I_ / IO_ / O_; inside SQL every parameter is qualified with its
--        member name; identifiers <= 30 bytes. Common helpers: FORMS_APX.
-- Layout: PRIVATE HELPERS -> VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS -> BLOCK TOOLBAR -> PROGRAM UNITS.
-- Status: NOT COMPILED. The report: SPSS8955_ARD (plsql/SPSS8955).
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8955
AS
    c_all_ports        CONSTANT VARCHAR2(2)  := '99';         -- P_CURR_PORT_CD 99 = head office (all ports)
    -- ARD server settings in SC_PORT_SETTING (user decision 2026-11-25): SYSOBJ_ID 999, PORT_CD 99
    c_settings_object  CONSTANT VARCHAR2(10) := '999';
    c_msg_ard_setting  CONSTANT VARCHAR2(200) := 'إعداد خادم التقارير غير موجود في SC_PORT_SETTING (SYSOBJ_ID 999، PORT_CD 99): ';
    c_ard_function     CONSTANT VARCHAR2(60) := 'LIB_APX_USR.SPSS8955_ARD.ARD_SPSS8955';

    c_import           CONSTANT VARCHAR2(1)  := '1';          -- DCLTN_TYPE 1 وارد (DCLTN_TYPE_CD IN (1, 2))
    c_export           CONSTANT VARCHAR2(1)  := '2';          -- DCLTN_TYPE 2 صادر (DCLTN_TYPE_CD NOT IN (1, 2))
    c_port_jeddah_new  CONSTANT VARCHAR2(2)  := '34';         -- PU CHECK_VAL: V_MFST_PORT_CD 34 -> 30
    c_port_jeddah      CONSTANT VARCHAR2(2)  := '30';
    c_msg_no_dcltn     CONSTANT VARCHAR2(200) := 'يجب إدخال رقم البيان ';   -- CHECK_VAL STR.DispALERT
    -- spec D2: VALIDATE_DCLTN_NBR opened LOV_DCLTN on TOO_MANY_ROWS; the Popup LOV is the list here
    c_msg_many         CONSTANT VARCHAR2(200) := 'اختر البيان من القائمة';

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

    -- PU CHECK_VAL: V_MFST_PORT_CD := :P_PORT_CD; 34 -> 30
    FUNCTION inspection_port (p_port_cd IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_port VARCHAR2(100) := page_value(p_port_cd);
    BEGIN
        RETURN CASE WHEN v_port = c_port_jeddah_new THEN c_port_jeddah ELSE v_port END;
    END inspection_port;

    -- PU VALIDATE_DCLTN_NBR: declarations of the port, number and direction (1 = types 1, 2; 2 = the others)
    FUNCTION declaration_count (p_port_cd IN VARCHAR2, p_dcltn_nbr IN VARCHAR2, p_dcltn_type IN VARCHAR2,
                                p_dcltn_isn IN VARCHAR2)
       RETURN NUMBER
    IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(d.dcltn_isn)
          INTO v_count
          FROM declarations d
         WHERE d.port_cd = declaration_count.p_port_cd
           AND d.dcltn_nbr = declaration_count.p_dcltn_nbr
           AND (d.dcltn_isn = declaration_count.p_dcltn_isn OR declaration_count.p_dcltn_isn IS NULL)
           AND (   (declaration_count.p_dcltn_type = c_import AND d.dcltn_type_cd IN (1, 2))
                OR (declaration_count.p_dcltn_type = c_export AND d.dcltn_type_cd NOT IN (1, 2)));
        RETURN v_count;
    END declaration_count;

    -- PU CHECK_VAL: an X-ray inspection (INSPCT_ACTN_CD 5) container of the declaration (SELECT COUNT(1) FROM dual
    -- WHERE EXISTS (import branch UNION export branch), as the form)
    FUNCTION xray_container_exists (p_port_cd IN VARCHAR2, p_mfst_port_cd IN VARCHAR2, p_dcltn_isn IN VARCHAR2,
                                    p_dcltn_type IN VARCHAR2)
       RETURN BOOLEAN
    IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(1)
          INTO v_count
          FROM dual
         WHERE EXISTS
                  (SELECT 1
                     FROM vssl_cntnrs vc, vssl_cntnr_inspcts vi, vssl_bl_items vbi, sea_dlvy_items sdi,
                          sea_dlvy_orders sdo, declarations d
                    WHERE xray_container_exists.p_dcltn_type = c_import AND d.dcltn_type_cd IN (1, 2)
                      AND vi.port_cd = vc.port_cd AND vi.mfst_type = vc.mfst_type AND vi.mfst_nbr = vc.mfst_nbr
                      AND vi.mfst_dt = vc.mfst_dt AND vi.cntnr_seq = vc.cntnr_seq
                      AND vbi.port_cd = vc.port_cd AND vbi.mfst_type = vc.mfst_type AND vbi.mfst_nbr = vc.mfst_nbr
                      AND vbi.mfst_dt = vc.mfst_dt AND vbi.cntnr_seq = vc.cntnr_seq
                      AND vbi.port_cd = sdi.mfst_port_cd AND vbi.mfst_type = sdi.mfst_type
                      AND vbi.mfst_dt = sdi.mfst_dt AND vbi.mfst_nbr = sdi.mfst_nbr
                      AND vbi.bl_seq = sdi.bl_seq AND vbi.item_seq = sdi.item_seq
                      AND sdi.port_cd = sdo.port_cd AND sdi.shpg_agnt_nbr = sdo.shpg_agnt_nbr
                      AND sdi.do_nbr = sdo.do_nbr AND sdi.do_iss_dt = sdo.do_iss_dt
                      AND sdo.port_cd = d.port_cd AND sdo.dcltn_isn = d.dcltn_isn
                      AND d.port_cd = xray_container_exists.p_port_cd
                      AND d.dcltn_isn = xray_container_exists.p_dcltn_isn
                      AND vbi.cntnr_seq IS NOT NULL
                      AND vi.inspct_actn_cd = 5
                   UNION
                   SELECT 1
                     FROM vssl_bls vb, vssl_bl_items vbi, vssl_cntnrs vc, vssl_cntnr_inspcts vci, declarations dcltn
                    WHERE xray_container_exists.p_dcltn_type = c_export AND dcltn.dcltn_type_cd NOT IN (1, 2)
                      AND vci.port_cd = xray_container_exists.p_mfst_port_cd
                      AND vb.port_cd = vbi.port_cd AND vb.mfst_type = vbi.mfst_type AND vb.mfst_nbr = vbi.mfst_nbr
                      AND vb.mfst_dt = vbi.mfst_dt AND vb.bl_seq = vbi.bl_seq
                      AND vc.port_cd = vbi.port_cd AND vc.mfst_type = vbi.mfst_type AND vc.mfst_nbr = vbi.mfst_nbr
                      AND vc.mfst_dt = vbi.mfst_dt AND vc.cntnr_seq = vbi.cntnr_seq
                      AND vc.port_cd = vci.port_cd AND vc.mfst_type = vci.mfst_type AND vc.mfst_nbr = vci.mfst_nbr
                      AND vc.mfst_dt = vci.mfst_dt AND vc.cntnr_seq = vci.cntnr_seq
                      AND dcltn.port_cd = vb.port_cd AND dcltn.dcltn_isn = vb.dcltn_isn
                      AND dcltn.port_cd = xray_container_exists.p_port_cd
                      AND dcltn.dcltn_isn = xray_container_exists.p_dcltn_isn
                      AND vbi.cntnr_seq IS NOT NULL
                      AND vci.inspct_actn_cd = 5);
        RETURN v_count > 0;
    END xray_container_exists;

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
            RETURN;   -- head office: :P_PORT_NAME := NULL, the port is chosen on the page
        END IF;
        P_PORT_CD := v_curr_port_cd;   -- hidden; :P_PORT_CD := :PARAMETER.P_CURR_PORT_CD
        SELECT p.port_name
          INTO WHEN_NEW_FORM_INSTANCE.P_CURR_PORT_NAME
          FROM sd_ports p
         WHERE p.port_cd = v_curr_port_cd;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            NULL;   -- SUGGESTION: Forms stopped with ORA-01403 on an unknown port; here the name stays empty
    END WHEN_NEW_FORM_INSTANCE;

    -- Source: WHEN-NEW-FORM-INSTANCE, branch P_CURR_PORT_CD != 99
    FUNCTION PORT_IS_VISIBLE (P_CURR_PORT_CD IN VARCHAR2)
       RETURN BOOLEAN
    IS
    BEGIN
        RETURN NVL(P_CURR_PORT_CD, c_all_ports) = c_all_ports;
    END PORT_IS_VISIBLE;

    -- =========================================================================
    -- BLOCK CALLING_PARAMETERS
    -- =========================================================================

    -- Source: DCLTN_NBR.WHEN-VALIDATE-ITEM -> PU VALIDATE_DCLTN_NBR (see the spec, D2)
    FUNCTION DCLTN_NBR_VALIDATION (P_PORT_CD      IN VARCHAR2,
                                   P_DCLTN_NBR    IN VARCHAR2,
                                   P_DCLTN_TYPE   IN VARCHAR2,
                                   P_DCLTN_ISN    IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_port  VARCHAR2(100) := page_value(P_PORT_CD);
        v_nbr   VARCHAR2(100) := page_value(P_DCLTN_NBR);
        v_type  VARCHAR2(10)  := page_value(P_DCLTN_TYPE);
        v_isn   VARCHAR2(100) := page_value(P_DCLTN_ISN);
    BEGIN
        IF v_nbr IS NULL THEN
            RETURN NULL;
        END IF;
        IF v_isn IS NOT NULL AND declaration_count(v_port, v_nbr, v_type, v_isn) = 1 THEN
            RETURN NULL;   -- the declaration picked in the Popup LOV
        END IF;
        IF declaration_count(v_port, v_nbr, v_type, NULL) = 0 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(21, 966);   -- NO_DATA_FOUND
        END IF;
        RETURN c_msg_many;   -- one or several: the declaration (ISN) comes from the list only
    END DCLTN_NBR_VALIDATION;

    -- =========================================================================
    -- BLOCK TOOLBAR
    -- =========================================================================

    -- Source: PU CHECK_VAL / PRINT_CHECK_VAL (see the spec)
    PROCEDURE PRINT_CHECK_VAL (P_PORT_CD        IN  VARCHAR2,
                               P_DCLTN_NBR      IN  VARCHAR2,
                               P_DCLTN_ISN      IN  VARCHAR2,
                               P_DCLTN_TYPE     IN  VARCHAR2,
                               P_REPORT_NO      IN  VARCHAR2,
                               P_HERO_TITLE     IN  VARCHAR2,
                               P_REPORT_URL     OUT VARCHAR2)
    IS
        v_port_cd    VARCHAR2(100) := page_value(P_PORT_CD);
        v_dcltn_isn  VARCHAR2(100) := page_value(P_DCLTN_ISN);
        v_dcltn_type VARCHAR2(10)  := NVL(page_value(P_DCLTN_TYPE), c_import);
    BEGIN
        IF page_value(P_DCLTN_NBR) IS NULL THEN
            FORMS_APX.CHECK_ERROR(c_msg_no_dcltn);
        END IF;
        FORMS_APX.CHECK_ERROR(DCLTN_NBR_VALIDATION(v_port_cd, P_DCLTN_NBR, v_dcltn_type, v_dcltn_isn));
        IF NOT xray_container_exists(v_port_cd, inspection_port(v_port_cd), v_dcltn_isn, v_dcltn_type) THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(1, 100);
        END IF;
        P_REPORT_URL := PRINT_SPSS8955_ARD(p_curr_port_cd => v_port_cd,
                                           p_dcltn_isn    => v_dcltn_isn,
                                           p_dcltn_mode   => v_dcltn_type,
                                           p_module_name  => P_HERO_TITLE,
                                           p_report_no    => P_REPORT_NO);
    END PRINT_CHECK_VAL;

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================

    -- Source: REP.Run_Product(REPORTS, V_REPORT_FILE, SYNCHRONOUS, RUNTIME, FILESYSTEM, pl_id, NULL) - see the spec
    FUNCTION PRINT_SPSS8955_ARD (p_curr_port_cd   IN VARCHAR2,
                                 p_dcltn_isn      IN VARCHAR2,
                                 p_dcltn_mode     IN VARCHAR2,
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
               || ard_parameter(2, p_dcltn_isn)
               || ard_parameter(3, p_dcltn_mode)
               || ard_parameter(4, p_module_name)
               || ard_parameter(5, p_report_no)
               || CHR(38) || 'DsName=' || UTL_URL.ESCAPE(v_dsname, TRUE, 'UTF-8');
    END PRINT_SPSS8955_ARD;

END SPSS8955;
/
SHOW ERRORS
