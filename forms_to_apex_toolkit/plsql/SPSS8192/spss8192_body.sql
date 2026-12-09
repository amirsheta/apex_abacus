-- =============================================================================
-- Package body: SPSS8192   (matches spss8192_spec.sql - f345 standard)
-- Source form : SPSS8192.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-12-09   (see the spec history)
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK, no V('...'),
--        parameters named after their binds without I_ / IO_ / O_; inside SQL every parameter is qualified with its
--        member name; identifiers <= 30 bytes. Common helpers: FORMS_APX.
-- Layout: PRIVATE HELPERS -> VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS -> BLOCK TOOLBAR -> PROGRAM UNITS.
-- Status: NOT COMPILED. The report: SPSS8192_ARD (plsql/SPSS8192).
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8192
AS
    c_all_ports        CONSTANT VARCHAR2(2)  := '99';         -- P_CURR_PORT_CD 99 = head office (all ports)
    -- ARD server settings in SC_PORT_SETTING (user decision 2026-11-25): SYSOBJ_ID 999, PORT_CD 99
    c_settings_object  CONSTANT VARCHAR2(10) := '999';
    c_msg_ard_setting  CONSTANT VARCHAR2(200) := 'إعداد خادم التقارير غير موجود في SC_PORT_SETTING (SYSOBJ_ID 999، PORT_CD 99): ';
    c_ard_function     CONSTANT VARCHAR2(60) := 'LIB_APX_USR.SPSS8192_ARD.ARD_SPSS8192';
    c_ard_date_format  CONSTANT VARCHAR2(20) := 'YYYY-MM-MI';  -- date text read by SPSS8192_ARD
    c_number_pattern   CONSTANT VARCHAR2(20) := '^[0-9]+$';

    c_mfst_type        CONSTANT NUMBER := 1;           -- PU CHECK_VAL / the RDF: MF.MFST_TYPE = 1
    -- Forms texts (PU CHECK_VAL)
    c_msg_port         CONSTANT VARCHAR2(100) := 'يجب اختيار الجمرك ';
    c_msg_no_rows      CONSTANT VARCHAR2(100) := 'لا توجد سجلات تحقق المطلوب';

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

    -- Source: PU CHECK_VAL, the count before REP.Run_Product (FROM / WHERE of the report query Q_1); dates compared
    -- on the day ('YYYY-MM-MI') as the other SPSS81xx reports (the day is held in the minutes)
    FUNCTION excess_count (p_port_cd    IN VARCHAR2,
                           p_start_dt   IN DATE,
                           p_end_dt     IN DATE,
                           p_mfst_nbr   IN VARCHAR2,
                           p_mfst_dt    IN DATE,
                           p_agent_nbr  IN VARCHAR2)
       RETURN NUMBER
    IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(1)
          INTO v_count
          FROM dual
         WHERE EXISTS (SELECT vm.port_cd
                         FROM ships l_shp, vssl_mfsts vm, shpg_agnts l_shag, mfst_frames mf
                        WHERE (   (    excess_count.p_start_dt IS NOT NULL AND excess_count.p_end_dt IS NOT NULL
                                   AND mf.port_cd = excess_count.p_port_cd AND mf.mfst_type = c_mfst_type
                                   AND mf.mfst_nbr > 0
                                   AND TO_CHAR(mf.mfst_dt, c_ard_date_format)
                                       BETWEEN TO_CHAR(excess_count.p_start_dt, c_ard_date_format)
                                           AND TO_CHAR(excess_count.p_end_dt, c_ard_date_format))
                               OR (    excess_count.p_start_dt IS NULL
                                   AND mf.port_cd = excess_count.p_port_cd AND mf.mfst_type = c_mfst_type
                                   AND mf.mfst_nbr = excess_count.p_mfst_nbr
                                   AND TO_CHAR(mf.mfst_dt, c_ard_date_format) = TO_CHAR(excess_count.p_mfst_dt, c_ard_date_format)))
                          AND mf.shpg_agnt_nbr = l_shag.shpg_agnt_nbr
                          AND mf.port_cd = vm.port_cd
                          AND mf.mfst_type = vm.mfst_type
                          AND mf.mfst_nbr = vm.mfst_nbr
                          AND mf.mfst_dt = vm.mfst_dt
                          AND mf.shpg_agnt_nbr = NVL(excess_count.p_agent_nbr, mf.shpg_agnt_nbr)
                          AND vm.port_cd = l_shp.port_cd
                          AND vm.ship_cd = l_shp.ship_cd
                          AND mf.excess_bls > 0);
        RETURN v_count;
    END excess_count;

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
                                      P_PORT             OUT VARCHAR2,
                                      P_CURR_PORT_NAME   OUT VARCHAR2,
                                      P_SHIP_AGENT_NBR   OUT VARCHAR2,
                                      P_SHMNT_AGNT_NAME  OUT VARCHAR2,
                                      P_MODULE_ID        IN  VARCHAR2,
                                      P_P_SHPG_AGNT_NBR  IN  VARCHAR2,
                                      P_CURR_PORT_CD     IN  VARCHAR2)
    IS
        v_curr_port_cd VARCHAR2(100) := page_value(P_CURR_PORT_CD);
        v_agent_nbr    VARCHAR2(100) := page_value(P_P_SHPG_AGNT_NBR);
    BEGIN
        P_REPORT_NO      := FORMS_APX.REPORT_NUMBER(P_MODULE_ID => P_MODULE_ID);
        P_PORT           := TO_CHAR(v_curr_port_cd);   -- :port := TO_CHAR(:parameter.P_CURR_PORT_CD) (also head office)
        SELECT MAX(p.port_name)   -- SUGGESTION: Forms stopped with ORA-01403 on an unknown port; here the name stays empty
          INTO WHEN_NEW_FORM_INSTANCE.P_CURR_PORT_NAME
          FROM sd_ports p
         WHERE p.port_cd = v_curr_port_cd;
        -- IF :PARAMETER.P_SHPG_AGNT_NBR IS NOT NULL THEN :SHIP_AGENT_NBR := ...; SELECT AGNT_ARBC_NAME ...
        P_SHIP_AGENT_NBR := TO_CHAR(v_agent_nbr);
        IF v_agent_nbr IS NOT NULL THEN
            SELECT MAX(sa.agnt_arbc_name)
              INTO WHEN_NEW_FORM_INSTANCE.P_SHMNT_AGNT_NAME
              FROM shpg_agnts sa
             WHERE sa.shpg_agnt_nbr = v_agent_nbr;
        END IF;
    END WHEN_NEW_FORM_INSTANCE;

    -- Source: WHEN-NEW-FORM-INSTANCE, branch P_CURR_PORT_CD <> 99
    FUNCTION PORT_IS_VISIBLE (P_CURR_PORT_CD IN VARCHAR2)
       RETURN BOOLEAN
    IS
    BEGIN
        RETURN NVL(P_CURR_PORT_CD, c_all_ports) = c_all_ports;
    END PORT_IS_VISIBLE;

    -- =========================================================================
    -- BLOCK TOOLBAR
    -- =========================================================================

    -- Source: PU CHECK_VAL / PRINT_CHECK_VAL (see the spec, D1)
    PROCEDURE PRINT_CHECK_VAL (P_PORT             IN  VARCHAR2,
                               P_START_DT         IN  VARCHAR2,
                               P_END_DT           IN  VARCHAR2,
                               P_MFST_NBR         IN  VARCHAR2,
                               P_MFST_DT          IN  VARCHAR2,
                               P_SHIP_AGENT_NBR   IN  VARCHAR2,
                               P_SHMNT_AGNT_NAME  IN  VARCHAR2,
                               P_REPORT_NO        IN  VARCHAR2,
                               P_HERO_TITLE       IN  VARCHAR2,
                               P_CURR_PORT_CD     IN  VARCHAR2,
                               P_REPORT_URL       OUT VARCHAR2)
    IS
        -- outside head office the port is hidden and holds the user's port (WHEN-NEW-FORM-INSTANCE)
        v_port_cd    VARCHAR2(100) := CASE WHEN PORT_IS_VISIBLE(P_CURR_PORT_CD => P_CURR_PORT_CD)
                                    THEN page_value(P_PORT)
                                    ELSE page_value(P_CURR_PORT_CD) END;
        v_agent_nbr  VARCHAR2(100) := page_value(P_SHIP_AGENT_NBR);
        v_start_dt   DATE;
        v_end_dt     DATE;
        v_mfst_nbr   VARCHAR2(100);
        v_mfst_dt    DATE;
    BEGIN
        IF v_port_cd IS NULL THEN
            FORMS_APX.CHECK_ERROR(c_msg_port);
        END IF;
        v_start_dt := page_date(P_START_DT);
        v_end_dt   := page_date(P_END_DT);
        -- IF :START_DT IS NOT NULL THEN IF :END_DT IS NULL ... ELSIF :END_DT IS NOT NULL: STR.DISPARBMSG(1, 110)
        IF (v_start_dt IS NULL) <> (v_end_dt IS NULL) THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(1, 110);
        END IF;
        IF v_start_dt IS NULL THEN
            -- one manifest (the count's second branch: START_DT IS NULL)
            v_mfst_nbr := page_value(P_MFST_NBR);
            v_mfst_dt  := page_date(P_MFST_DT);
        END IF;
        IF excess_count(v_port_cd, v_start_dt, v_end_dt, v_mfst_nbr, v_mfst_dt, v_agent_nbr) = 0 THEN
            FORMS_APX.CHECK_ERROR(c_msg_no_rows);
        END IF;
        P_REPORT_URL := PRINT_SPSS8192_ARD(p_curr_port_cd    => TO_CHAR(v_port_cd),
                                           p_start_dt        => TO_CHAR(v_start_dt, c_ard_date_format),
                                           p_end_dt          => TO_CHAR(v_end_dt, c_ard_date_format),
                                           p_mfst_nbr        => TO_CHAR(v_mfst_nbr),
                                           p_mfst_dt         => TO_CHAR(v_mfst_dt, c_ard_date_format),
                                           p_ship_agent_nbr  => TO_CHAR(v_agent_nbr),
                                           p_shmnt_agnt_name => CASE WHEN v_agent_nbr IS NOT NULL THEN P_SHMNT_AGNT_NAME END,
                                           p_module_name     => P_HERO_TITLE,
                                           p_report_no       => P_REPORT_NO);
    END PRINT_CHECK_VAL;

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================

    -- Source: REP.Run_Product(REPORTS, V_REPORT_FILE, SYNCHRONOUS, RUNTIME, FILESYSTEM, pl_id, NULL) - see the spec
    FUNCTION PRINT_SPSS8192_ARD (p_curr_port_cd     IN VARCHAR2,
                                 p_start_dt         IN VARCHAR2,
                                 p_end_dt           IN VARCHAR2,
                                 p_mfst_nbr         IN VARCHAR2,
                                 p_mfst_dt          IN VARCHAR2,
                                 p_ship_agent_nbr   IN VARCHAR2,
                                 p_shmnt_agnt_name  IN VARCHAR2,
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
               || ard_parameter(2, p_start_dt)
               || ard_parameter(3, p_end_dt)
               || ard_parameter(4, p_mfst_nbr)
               || ard_parameter(5, p_mfst_dt)
               || ard_parameter(6, p_ship_agent_nbr)
               || ard_parameter(7, p_shmnt_agnt_name)
               || ard_parameter(8, p_module_name)
               || ard_parameter(9, p_report_no)
               || CHR(38) || 'DsName=' || UTL_URL.ESCAPE(v_dsname, TRUE, 'UTF-8');
    END PRINT_SPSS8192_ARD;

END SPSS8192;
/
SHOW ERRORS
