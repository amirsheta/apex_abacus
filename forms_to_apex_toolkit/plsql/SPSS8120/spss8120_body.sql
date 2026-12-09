-- =============================================================================
-- Package body: SPSS8120   (matches spss8120_spec.sql - f345 standard)
-- Source form : SPSS8120.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-12-09   (see the spec history)
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK, no V('...'),
--        parameters named after their binds without I_ / IO_ / O_; inside SQL every parameter is qualified with its
--        member name; identifiers <= 30 bytes. Common helpers: FORMS_APX.
-- Layout: PRIVATE HELPERS -> VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS -> BLOCK TOOLBAR -> PROGRAM UNITS.
-- Status: NOT COMPILED. The report: SPSS8120_ARD (plsql/SPSS8120).
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8120
AS
    c_all_ports        CONSTANT VARCHAR2(2)  := '99';         -- P_CURR_PORT_CD 99 = head office (all ports)
    -- ARD server settings in SC_PORT_SETTING (user decision 2026-11-25): SYSOBJ_ID 999, PORT_CD 99
    c_settings_object  CONSTANT VARCHAR2(10) := '999';
    c_msg_ard_setting  CONSTANT VARCHAR2(200) := 'إعداد خادم التقارير غير موجود في SC_PORT_SETTING (SYSOBJ_ID 999، PORT_CD 99): ';
    c_ard_function     CONSTANT VARCHAR2(60) := 'LIB_APX_USR.SPSS8120_ARD.ARD_SPSS8120';
    c_ard_date_format  CONSTANT VARCHAR2(20) := 'YYYY-MM-MI';  -- date text read by SPSS8120_ARD
    c_number_pattern   CONSTANT VARCHAR2(20) := '^[0-9]+$';

    -- Forms texts (PU CHECK_VALUE / CHECK_LIST_VAL, SHIP_CD.WHEN-VALIDATE-ITEM)
    c_msg_port         CONSTANT VARCHAR2(100) := 'يجب اختيار الجمرك ';
    c_msg_port_code    CONSTANT VARCHAR2(100) := 'رمز الجمرك غير صحيح';
    c_msg_no_rows      CONSTANT VARCHAR2(100) := 'لا يوجد سجلات تحقق المطلوب';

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

    -- the port of the report: the user's port outside head office (P_PORT_CD hidden and set to it), else the item
    FUNCTION report_port (p_port_cd IN VARCHAR2, p_curr_port_cd IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        RETURN CASE WHEN NVL(p_curr_port_cd, c_all_ports) <> c_all_ports THEN p_curr_port_cd
                    ELSE TRIM(p_port_cd) END;
    END report_port;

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

    -- Source: PU CHECK_VALUE, the count before REP.Run_Product (both Forms branches: the port is report_port)
    --   SELECT count(*) into v_count FROM COUNTRIES L_CTRY, SHIPS SHP, SHPG_AGNTS SHAG, VSSL_MFSTS VM WHERE ...
    FUNCTION manifests_count (p_port_cd   IN VARCHAR2,
                              p_ship_cd   IN VARCHAR2,
                              p_imo_cd    IN VARCHAR2,
                              p_mfst_type IN VARCHAR2,
                              p_from      IN DATE,
                              p_to        IN DATE)
       RETURN NUMBER
    IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(*)
          INTO v_count
          FROM countries l_ctry, ships shp, shpg_agnts shag, vssl_mfsts vm
         WHERE vm.shpg_agnt_nbr = shag.shpg_agnt_nbr
           AND vm.port_cd = shp.port_cd
           AND vm.ship_cd = shp.ship_cd
           AND shp.ntly_ctry_cd = l_ctry.ctry_cd
           AND vm.port_cd = manifests_count.p_port_cd
           AND (manifests_count.p_ship_cd IS NULL OR shp.ship_cd = manifests_count.p_ship_cd)
           AND (manifests_count.p_mfst_type IS NULL OR vm.mfst_type = manifests_count.p_mfst_type)
           AND (manifests_count.p_imo_cd IS NULL OR shp.imo_cd = manifests_count.p_imo_cd)
           AND vm.mfst_dt BETWEEN manifests_count.p_from AND manifests_count.p_to;
        RETURN v_count;
    END manifests_count;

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
    BEGIN
        P_REPORT_NO      := FORMS_APX.REPORT_NUMBER(P_MODULE_ID => P_MODULE_ID);
        P_PORT_CD        := NULL;
        P_CURR_PORT_NAME := NULL;
        IF NVL(P_CURR_PORT_CD, c_all_ports) <> c_all_ports THEN
            P_PORT_CD := P_CURR_PORT_CD;
            SELECT p.port_name
              INTO WHEN_NEW_FORM_INSTANCE.P_CURR_PORT_NAME
              FROM sd_ports p
             WHERE p.port_cd = WHEN_NEW_FORM_INSTANCE.P_CURR_PORT_CD;
        END IF;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            NULL;   -- SUGGESTION: Forms stopped with ORA-01403 on an unknown port; here the name stays empty
    END WHEN_NEW_FORM_INSTANCE;

    -- Source: WHEN-NEW-FORM-INSTANCE, branch P_CURR_PORT_CD != 99
    FUNCTION P_PORT_CD_IS_VISIBLE (P_CURR_PORT_CD IN VARCHAR2)
       RETURN BOOLEAN
    IS
    BEGIN
        RETURN NVL(P_CURR_PORT_CD, c_all_ports) = c_all_ports;
    END P_PORT_CD_IS_VISIBLE;

    -- =========================================================================
    -- BLOCK CALLING_PARAMETERS
    -- =========================================================================

    -- Source: CALLING_PARAMETERS.P_PORT_CD.POST-CHANGE (see the spec)
    FUNCTION P_PORT_CD_VALIDATION (P_PORT_CD IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_port_cd VARCHAR2(100) := page_value(P_PORT_CD);
        v_count   NUMBER;
    BEGIN
        IF TRIM(P_PORT_CD) IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(*)
          INTO v_count
          FROM sd_ports p
         WHERE p.port_cd = v_port_cd;
        RETURN CASE WHEN v_count = 0 THEN c_msg_port_code END;
    END P_PORT_CD_VALIDATION;

    -- Source: CALLING_PARAMETERS.SHIP_CD.WHEN-VALIDATE-ITEM (see the spec)
    PROCEDURE SHIP_CD_WHEN_VALIDATE_ITEM (P_PORT_CD                IN  VARCHAR2,
                                          P_SHIP_CD                IN  VARCHAR2,
                                          P_CURR_PORT_CD           IN  VARCHAR2,
                                          P_L_CTRY_CRTY_ARBC_NAME  OUT VARCHAR2)
    IS
        v_port_cd VARCHAR2(100) := page_value(report_port(P_PORT_CD, P_CURR_PORT_CD));
        v_ship_cd VARCHAR2(100) := page_value(P_SHIP_CD);
    BEGIN
        P_L_CTRY_CRTY_ARBC_NAME := NULL;
        IF TRIM(P_SHIP_CD) IS NULL THEN
            RETURN;
        END IF;
        IF v_port_cd IS NULL THEN
            FORMS_APX.CHECK_ERROR(c_msg_port);
        END IF;
        SELECT l_ctry.crty_arbc_name
          INTO SHIP_CD_WHEN_VALIDATE_ITEM.P_L_CTRY_CRTY_ARBC_NAME
          FROM ships shp, countries l_ctry
         WHERE shp.ntly_ctry_cd = l_ctry.ctry_cd
           AND shp.ship_cd = v_ship_cd
           AND shp.port_cd = v_port_cd;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            P_L_CTRY_CRTY_ARBC_NAME := NULL;
    END SHIP_CD_WHEN_VALIDATE_ITEM;

    -- =========================================================================
    -- BLOCK TOOLBAR
    -- =========================================================================

    -- Source: PU CHECK_VALUE / PRINT_CHECK_VAL (see the spec, D1)
    PROCEDURE PRINT_CHECK_VAL (P_PORT_CD        IN  VARCHAR2,
                               P_SHIP_CD        IN  VARCHAR2,
                               P_IMO_CD         IN  VARCHAR2,
                               P_MFST_TYPE      IN  VARCHAR2,
                               P_FROM           IN  VARCHAR2,
                               P_TO             IN  VARCHAR2,
                               P_REPORT_NO      IN  VARCHAR2,
                               P_HERO_TITLE     IN  VARCHAR2,
                               P_CURR_PORT_CD   IN  VARCHAR2,
                               P_REPORT_URL     OUT VARCHAR2)
    IS
        v_port_cd   VARCHAR2(30) := report_port(P_PORT_CD, P_CURR_PORT_CD);
        v_from      DATE;
        v_to        DATE;
    BEGIN
        -- IF GET_ITEM_PROPERTY('P_PORT_CD',VISIBLE)='TRUE' THEN IF :P_PORT_CD IS NULL THEN MESSAGE(...); FTF;
        IF v_port_cd IS NULL THEN
            FORMS_APX.CHECK_ERROR(c_msg_port);
        END IF;
        FORMS_APX.CHECK_ERROR(P_PORT_CD_VALIDATION(P_PORT_CD => v_port_cd));
        -- IF :P_FROM IS NULL OR :P_TO IS NULL THEN RET:=STR.DISPARBMSG(1,90,'ERROR'); RAISE FORM_TRIGGER_FAILURE;
        IF P_FROM IS NULL OR P_TO IS NULL THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(1, 90);
        END IF;
        v_from := page_date(P_FROM);
        v_to   := page_date(P_TO);
        -- IF :P_FROM > :P_TO THEN RET:=STR.DISPARBMSG(1,50,'ERROR'); RAISE FORM_TRIGGER_FAILURE;
        IF v_from > v_to THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(1, 50);
        END IF;
        IF manifests_count(page_value(v_port_cd), page_value(P_SHIP_CD), page_value(P_IMO_CD),
                           page_value(P_MFST_TYPE), v_from, v_to) = 0 THEN
            FORMS_APX.CHECK_ERROR(c_msg_no_rows);
        END IF;
        P_REPORT_URL := PRINT_SPSS8120_ARD(p_curr_port_cd => v_port_cd,
                                           p_ship_cd      => page_value(P_SHIP_CD),
                                           p_imo_cd       => page_value(P_IMO_CD),
                                           p_mfst_type    => page_value(P_MFST_TYPE),
                                           p_start_dt     => TO_CHAR(v_from, c_ard_date_format),
                                           p_end_dt       => TO_CHAR(v_to, c_ard_date_format),
                                           p_module_name  => P_HERO_TITLE,
                                           p_report_no    => P_REPORT_NO);
    END PRINT_CHECK_VAL;

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================

    -- Source: REP.Run_Product(REPORTS, V_REPORT_FILE, SYNCHRONOUS, RUNTIME, FILESYSTEM, pl_id, NULL) - see the spec
    FUNCTION PRINT_SPSS8120_ARD (p_curr_port_cd  IN VARCHAR2,
                                 p_ship_cd       IN VARCHAR2,
                                 p_imo_cd        IN VARCHAR2,
                                 p_mfst_type     IN VARCHAR2,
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
               || ard_parameter(2, p_ship_cd)
               || ard_parameter(3, p_imo_cd)
               || ard_parameter(4, p_mfst_type)
               || ard_parameter(5, p_start_dt)
               || ard_parameter(6, p_end_dt)
               || ard_parameter(7, p_module_name)
               || ard_parameter(8, p_report_no)
               || CHR(38) || 'DsName=' || UTL_URL.ESCAPE(v_dsname, TRUE, 'UTF-8');
    END PRINT_SPSS8120_ARD;

END SPSS8120;
/
SHOW ERRORS
