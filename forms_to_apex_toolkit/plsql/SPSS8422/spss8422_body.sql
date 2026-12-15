-- =============================================================================
-- Package body: SPSS8422   (matches spss8422_spec.sql - f345 standard)
-- Source form : SPSS8422.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-12-15   (see the spec history)
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK, no V('...'),
--        parameters named after their binds without I_ / IO_ / O_; inside SQL every parameter is qualified with its
--        member name; identifiers <= 30 bytes. Common helpers: FORMS_APX.
-- Layout: PRIVATE HELPERS -> VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS -> BLOCK TOOLBAR -> PROGRAM UNITS.
-- Status: NOT COMPILED. The report: SPSS8422_ARD (plsql/SPSS8422).
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8422
AS
    c_all_ports        CONSTANT VARCHAR2(2)  := '99';         -- P_CURR_PORT_CD 99 = head office (all ports)
    -- ARD server settings in SC_PORT_SETTING (user decision 2026-11-25): SYSOBJ_ID 999, PORT_CD 99
    c_settings_object  CONSTANT VARCHAR2(10) := '999';
    c_msg_ard_setting  CONSTANT VARCHAR2(200) := 'إعداد خادم التقارير غير موجود في SC_PORT_SETTING (SYSOBJ_ID 999، PORT_CD 99): ';
    c_ard_function     CONSTANT VARCHAR2(60) := 'LIB_APX_USR.SPSS8422_ARD.ARD_SPSS8422';

    -- Forms texts (PU CHECK_VAL; port texts as the other SPSS81xx report pages - spec D4)
    c_msg_port         CONSTANT VARCHAR2(100) := 'يجب اختيار الجمرك ';
    c_msg_port_code    CONSTANT VARCHAR2(100) := 'رمز الجمرك غير صحيح';
    c_msg_owner_agent  CONSTANT VARCHAR2(100) := ' يجب إدخال المالك أو وكيل الشحن ';
    c_msg_no_rows      CONSTANT VARCHAR2(100) := 'لا يوجد سجلات تحقق المطلوب';

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================

    -- a value of the page (LOV return / item): trimmed text, never TO_NUMBER - a LOV may return characters
    -- (user rule 2026-12-15); a NUMBER column compared with it converts the text side only
    FUNCTION page_value (p_value IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        RETURN TRIM(p_value);
    END page_value;

    -- ardpdf parameter: &P_PARAMETER<n>=<value>, URL-escaped (UTF-8)
    FUNCTION ard_parameter (p_n IN PLS_INTEGER, p_value IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        RETURN CHR(38) || 'P_PARAMETER' || p_n || '=' || UTL_URL.ESCAPE(p_value, TRUE, 'UTF-8');
    END ard_parameter;

    -- Source: PU CHECK_VAL, the count before REP.Run_Product (FROM / WHERE of the report query CG$Q_VSSL_BL_ITEMS,
    --         plus the transfer-voyage join of the report: the Forms count had none and could open an empty report - spec D2)
    FUNCTION bl_item_count (p_port_cd       IN VARCHAR2,
                            p_owner_name    IN VARCHAR2,
                            p_shpg_agnt_nbr IN VARCHAR2)
       RETURN NUMBER
    IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(1)
          INTO v_count
          FROM dual
         WHERE EXISTS (SELECT 1
                         FROM vssl_mfsts vm, bl_owners bo, shpg_agnts l_shag, vssl_bls vb
                        WHERE vb.port_cd = bl_item_count.p_port_cd
                          AND vb.mfst_type = 1
                          AND vb.bl_sta_cd IN (0, 1, 21)
                          AND (l_shag.shpg_agnt_nbr = bl_item_count.p_shpg_agnt_nbr OR bl_item_count.p_shpg_agnt_nbr IS NULL)
                          AND (bo.owner_name LIKE bl_item_count.p_owner_name OR bl_item_count.p_owner_name IS NULL)
                          AND vb.port_cd = bo.port_cd (+)
                          AND vb.mfst_type = bo.mfst_type (+)
                          AND vb.mfst_nbr = bo.mfst_nbr (+)
                          AND vb.mfst_dt = bo.mfst_dt (+)
                          AND vb.owner_nbr = bo.owner_nbr (+)
                          AND vb.port_cd = vm.port_cd
                          AND vb.mfst_type = vm.mfst_type
                          AND vb.mfst_nbr = vm.mfst_nbr
                          AND vb.mfst_dt = vm.mfst_dt
                          AND vm.shpg_agnt_nbr = l_shag.shpg_agnt_nbr
                          -- SUGGESTION (spec D2): the transfer-voyage join of the report, so the count finds what it prints
                          AND EXISTS (SELECT 1
                                        FROM shpmts_trnfr_items sti, shpmts_trnfr_mfsts stm, shpmts_trnfr_letrs stl
                                       WHERE sti.srce_port_cd = vb.port_cd
                                         AND sti.mfst_type = vb.mfst_type
                                         AND sti.vssl_mfst_nbr = vb.mfst_nbr
                                         AND sti.vssl_mfst_dt = vb.mfst_dt
                                         AND sti.bl_seq = vb.bl_seq
                                         AND sti.srce_port_cd = stm.srce_port_cd
                                         AND sti.vyg_mfst_nbr = stm.vyg_mfst_nbr
                                         AND sti.vyg_mfst_dt = stm.vyg_mfst_dt
                                         AND stm.srce_port_cd = stl.srce_port_cd
                                         AND stm.vyg_nbr = stl.vyg_nbr
                                         AND stm.vyg_dt = stl.vyg_dt));
        RETURN v_count;
    END bl_item_count;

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
            RETURN;   -- head office: :P_CURR_PORT_NAME := NULL, the port is chosen on the page
        END IF;
        P_PORT_CD := TO_CHAR(v_curr_port_cd);   -- hidden; Forms: NVL(:P_PORT_CD, P_CURR_PORT_CD) in PU CHECK_VAL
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

    -- Source: CALLING_PARAMETERS.P_PORT_CD.WHEN-VALIDATE-ITEM (see the spec)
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

    -- =========================================================================
    -- BLOCK TOOLBAR
    -- =========================================================================

    -- Source: PU CHECK_VAL / PU PRINT_CHECK_VAL (see the spec, D1)
    PROCEDURE PRINT_CHECK_VAL (P_PORT_CD        IN  VARCHAR2,
                               P_OWNER_NAME     IN  VARCHAR2,
                               P_SHPG_AGNT_NBR  IN  VARCHAR2,
                               P_REPORT_NO      IN  VARCHAR2,
                               P_HERO_TITLE     IN  VARCHAR2,
                               P_CURR_PORT_CD   IN  VARCHAR2,
                               P_REPORT_URL     OUT VARCHAR2)
    IS
        -- P_CURR_PORT_CD := NVL(:P_PORT_CD, :PARAMETER.P_CURR_PORT_CD); outside head office the port is hidden
        v_port_cd    VARCHAR2(100) := CASE WHEN PORT_IS_VISIBLE(P_CURR_PORT_CD => P_CURR_PORT_CD)
                                    THEN page_value(P_PORT_CD)
                                    ELSE page_value(P_CURR_PORT_CD) END;
        v_owner_name VARCHAR2(4000) := CASE WHEN P_OWNER_NAME IS NOT NULL THEN '%' || P_OWNER_NAME || '%' END;   -- CHECK_VAL
        v_agent_nbr  VARCHAR2(100) := page_value(P_SHPG_AGNT_NBR);
    BEGIN
        IF v_owner_name IS NULL AND v_agent_nbr IS NULL THEN
            FORMS_APX.CHECK_ERROR(c_msg_owner_agent);
        END IF;
        -- head office: Forms counted with port 99 (no rows) when P_PORT_CD was empty; the page asks for it (spec D4)
        IF v_port_cd IS NULL THEN
            FORMS_APX.CHECK_ERROR(c_msg_port);
        END IF;
        FORMS_APX.CHECK_ERROR(P_PORT_CD_VALIDATION(P_PORT_CD => TO_CHAR(v_port_cd)));
        IF bl_item_count(v_port_cd, v_owner_name, v_agent_nbr) = 0 THEN
            FORMS_APX.CHECK_ERROR(c_msg_no_rows);
        END IF;
        P_REPORT_URL := PRINT_SPSS8422_ARD(p_curr_port_cd2 => v_port_cd,
                                           p_owner_name    => v_owner_name,
                                           p_shpg_agnt_nbr => v_agent_nbr,
                                           p_module_name   => P_HERO_TITLE,
                                           p_report_no     => P_REPORT_NO);
    END PRINT_CHECK_VAL;

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================

    -- Source: REP.Run_Product(REPORTS, V_REPORT_FILE, SYNCHRONOUS, RUNTIME, FILESYSTEM, pl_id, NULL) - see the spec
    FUNCTION PRINT_SPSS8422_ARD (p_curr_port_cd2   IN VARCHAR2,
                                 p_owner_name     IN VARCHAR2,
                                 p_shpg_agnt_nbr  IN VARCHAR2,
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
               || ard_parameter(1, p_curr_port_cd2)
               || ard_parameter(2, p_owner_name)
               || ard_parameter(3, p_shpg_agnt_nbr)
               || ard_parameter(4, p_module_name)
               || ard_parameter(5, p_report_no)
               || CHR(38) || 'DsName=' || UTL_URL.ESCAPE(v_dsname, TRUE, 'UTF-8');
    END PRINT_SPSS8422_ARD;

END SPSS8422;
/
SHOW ERRORS
