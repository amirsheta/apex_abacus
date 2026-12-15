-- =============================================================================
-- Package body: SPSS8427   (matches spss8427_spec.sql - f345 standard)
-- Source form : SPSS8427.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-12-15   (see the spec history)
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK, no V('...'),
--        parameters named after their binds without I_ / IO_ / O_; inside SQL every parameter is qualified with its
--        member name; identifiers <= 30 bytes. Common helpers: FORMS_APX.
-- Layout: PRIVATE HELPERS -> VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS -> BLOCK TOOLBAR -> PROGRAM UNITS.
-- Status: NOT COMPILED. The report: SPSS8427_ARD (plsql/SPSS8427).
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8427
AS
    c_all_ports        CONSTANT VARCHAR2(2)  := '99';         -- P_CURR_PORT_CD 99 = head office (all ports)
    -- ARD server settings in SC_PORT_SETTING (user decision 2026-11-25): SYSOBJ_ID 999, PORT_CD 99
    c_settings_object  CONSTANT VARCHAR2(10) := '999';
    c_msg_ard_setting  CONSTANT VARCHAR2(200) := 'إعداد خادم التقارير غير موجود في SC_PORT_SETTING (SYSOBJ_ID 999، PORT_CD 99): ';
    c_ard_function     CONSTANT VARCHAR2(60) := 'LIB_APX_USR.SPSS8427_ARD.ARD_SPSS8427';
    c_ard_hijri_format CONSTANT VARCHAR2(20) := 'YYYY-MM-MI';  -- Hijri date text read by SPSS8427_ARD

    -- Forms texts (PU CHECK_VAL / PRINT_CHECK_VAL, P_PORT_CD.WHEN-VALIDATE-ITEM)
    c_msg_port         CONSTANT VARCHAR2(100) := 'يجب اختيار الجمرك ';
    c_msg_port_code    CONSTANT VARCHAR2(100) := 'رمز الجمرك غير صحيح';
    c_msg_date         CONSTANT VARCHAR2(100) := 'يجب إدخال الفترة';
    c_msg_no_rows      CONSTANT VARCHAR2(100) := 'لا يوجد سجلات تحقق المطلوب';

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================

    -- a value of the page (LOV / list return): trimmed text, never TO_NUMBER (user rule 2026-12-09)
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

    -- Source: PU CHECK_VAL, the EXISTS before REP.Run_Product. Same FROM / WHERE / status predicate as CG$Q_DLVRD_ITEMS
    -- of SPSS8427_ARD (review D3: Forms counted statuses 4 / 5 / 6 as 3 and without the EXISTS of P_ADD_WHERE); the
    -- port is VB.PORT_CD = the chosen port (review D2: Forms VB.PORT_CD BETWEEN 1 AND 100). Period: TO_CHAR of
    -- VYG_UNLD_DT 'RRRR-MM-MI' compared as text, as the form and format trigger R_1.
    FUNCTION item_count (p_port_cd    IN VARCHAR2,
                         p_sta_cd     IN VARCHAR2,
                         p_list_shpmt IN VARCHAR2,
                         p_start_dt   IN VARCHAR2,
                         p_end_dt     IN VARCHAR2)
       RETURN NUMBER
    IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(1)
          INTO v_count
          FROM dual
         WHERE EXISTS (SELECT 1
                         FROM shpmts_trnfr_letrs stl, shpmts_trnfr_items sti, shpmts_trnfr_mfsts stm, pkg_types l_pt,
                              ships l_shp, vssl_mfsts vm, vssl_bls vb, vssl_bl_items vbi, sea_goods_types sgt
                        WHERE sti.srce_port_cd = vbi.port_cd
                          AND sti.mfst_type = vbi.mfst_type
                          AND sti.vssl_mfst_nbr = vbi.mfst_nbr
                          AND sti.vssl_mfst_dt = vbi.mfst_dt
                          AND sti.bl_seq = vbi.bl_seq
                          AND sti.bl_item_seq = vbi.item_seq
                          AND sti.srce_port_cd = stm.srce_port_cd
                          AND sti.vyg_mfst_nbr = stm.vyg_mfst_nbr
                          AND sti.vyg_mfst_dt = stm.vyg_mfst_dt
                          AND stm.srce_port_cd = stl.srce_port_cd
                          AND stm.vyg_nbr = stl.vyg_nbr
                          AND stm.vyg_dt = stl.vyg_dt
                          AND vb.port_cd = vbi.port_cd
                          AND vb.mfst_type = vbi.mfst_type
                          AND vb.mfst_nbr = vbi.mfst_nbr
                          AND vb.mfst_dt = vbi.mfst_dt
                          AND vb.bl_seq = vbi.bl_seq
                          AND vb.port_cd = vm.port_cd
                          AND vb.mfst_type = vm.mfst_type
                          AND vb.mfst_nbr = vm.mfst_nbr
                          AND vb.mfst_dt = vm.mfst_dt
                          AND vbi.pkg_type_cd = l_pt.pkg_type_cd
                          AND vbi.gds_type_cd = sgt.gds_type_cd
                          AND vm.port_cd = l_shp.port_cd
                          AND vm.ship_cd = l_shp.ship_cd
                          AND vb.port_cd = item_count.p_port_cd
                          AND (vb.shpmt_type_cd = item_count.p_list_shpmt OR item_count.p_list_shpmt IS NULL)
                          AND vb.mfst_type = 1
                          AND TO_CHAR(stl.vyg_unld_dt, 'RRRR-MM-MI') >= item_count.p_start_dt
                          AND TO_CHAR(stl.vyg_unld_dt, 'RRRR-MM-MI') <= item_count.p_end_dt
                          AND (   (item_count.p_sta_cd = '1' AND vb.bl_sta_cd IN (0, 1, 21, 24))
                               OR (item_count.p_sta_cd = '2' AND vb.bl_sta_cd IN (2, 22))
                               OR (item_count.p_sta_cd = '3' AND vb.bl_sta_cd IN (0, 1, 21, 24, 2, 22))
                               OR (item_count.p_sta_cd = '4' AND vb.bl_sta_cd IN (0, 1, 21))
                               OR (item_count.p_sta_cd IN ('5', '6') AND vb.bl_sta_cd = 24))
                          AND (   item_count.p_sta_cd NOT IN ('5', '6')
                               OR (item_count.p_sta_cd = '5'
                                   AND EXISTS (SELECT 1
                                                 FROM sea_dlvy_items sdi, sea_dlvy_orders sdo
                                                WHERE sdi.mfst_port_cd = vb.port_cd AND sdi.mfst_type = vb.mfst_type
                                                  AND sdi.mfst_nbr = vb.mfst_nbr AND sdi.mfst_dt = vb.mfst_dt
                                                  AND sdi.bl_seq = vb.bl_seq AND sdo.port_cd = sdi.port_cd
                                                  AND sdo.shpg_agnt_nbr = sdi.shpg_agnt_nbr
                                                  AND sdo.do_nbr = sdi.do_nbr AND sdo.do_iss_dt = sdi.do_iss_dt
                                                  AND sdo.dcltn_isn IS NULL))
                               OR (item_count.p_sta_cd = '6'
                                   AND EXISTS (SELECT 1
                                                 FROM sea_dlvy_items sdi, sea_dlvy_orders sdo, declarations dc
                                                WHERE sdi.mfst_port_cd = vb.port_cd AND sdi.mfst_type = vb.mfst_type
                                                  AND sdi.mfst_nbr = vb.mfst_nbr AND sdi.mfst_dt = vb.mfst_dt
                                                  AND sdi.bl_seq = vb.bl_seq AND sdo.port_cd = sdi.port_cd
                                                  AND sdo.shpg_agnt_nbr = sdi.shpg_agnt_nbr
                                                  AND sdo.do_nbr = sdi.do_nbr AND sdo.do_iss_dt = sdi.do_iss_dt
                                                  AND sdo.port_cd = dc.port_cd AND sdo.dcltn_isn = dc.dcltn_isn
                                                  AND dc.dcltn_sta_cd <> 9))));
        RETURN v_count;
    END item_count;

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
        P_PORT_CD := v_curr_port_cd;   -- hidden; Forms: NVL(:P_PORT_CD, P_CURR_PORT_CD2 = 30) - review D2
        SELECT p.port_name
          INTO WHEN_NEW_FORM_INSTANCE.P_CURR_PORT_NAME
          FROM sd_ports p
         WHERE p.port_cd = v_curr_port_cd;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            NULL;   -- unknown user port: no header name (Forms raised the unhandled NO_DATA_FOUND)
    END WHEN_NEW_FORM_INSTANCE;

    -- Source: WHEN-NEW-FORM-INSTANCE, branch P_CURR_PORT_CD != 99
    FUNCTION PORT_IS_VISIBLE (P_CURR_PORT_CD IN VARCHAR2)
       RETURN BOOLEAN
    IS
    BEGIN
        RETURN NVL(TRIM(P_CURR_PORT_CD), c_all_ports) = c_all_ports;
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
        IF v_port_cd IS NULL THEN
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

    -- Source: PU CHECK_VAL / PU PRINT_CHECK_VAL (see the spec, D1 - D3)
    PROCEDURE PRINT_CHECK_VAL (P_PORT_CD        IN  VARCHAR2,
                               P_STA_CD         IN  VARCHAR2,
                               P_LIST_SHPMT     IN  VARCHAR2,
                               P_START_DT       IN  VARCHAR2,
                               P_END_DT         IN  VARCHAR2,
                               P_REPORT_NO      IN  VARCHAR2,
                               P_HERO_TITLE     IN  VARCHAR2,
                               P_CURR_PORT_CD   IN  VARCHAR2,
                               P_REPORT_URL     OUT VARCHAR2)
    IS
        -- outside head office the port is the user port (hidden item - review D2)
        v_port_cd    VARCHAR2(100) := CASE WHEN PORT_IS_VISIBLE(P_CURR_PORT_CD => P_CURR_PORT_CD)
                                           THEN page_value(P_PORT_CD)
                                           ELSE page_value(P_CURR_PORT_CD) END;
        v_sta_cd     VARCHAR2(100) := NVL(page_value(P_STA_CD), '1');   -- required list, initial 1
        v_list_shpmt VARCHAR2(100) := page_value(P_LIST_SHPMT);
        v_start_txt  VARCHAR2(20);   -- Hijri 'YYYY-MM-MI' (TO_CHAR(:START_DT, 'RRRR-MM-MI') of the form)
        v_end_txt    VARCHAR2(20);
    BEGIN
        IF TRIM(P_START_DT) IS NULL OR TRIM(P_END_DT) IS NULL THEN
            FORMS_APX.CHECK_ERROR(c_msg_date);
        END IF;
        v_start_txt := TO_CHAR(page_date(P_START_DT), c_ard_hijri_format);
        v_end_txt   := TO_CHAR(page_date(P_END_DT), c_ard_hijri_format);
        IF v_port_cd IS NULL THEN
            FORMS_APX.CHECK_ERROR(c_msg_port);
        END IF;
        FORMS_APX.CHECK_ERROR(P_PORT_CD_VALIDATION(P_PORT_CD => v_port_cd));
        IF item_count(v_port_cd, v_sta_cd, v_list_shpmt, v_start_txt, v_end_txt) = 0 THEN
            FORMS_APX.CHECK_ERROR(c_msg_no_rows);
        END IF;
        P_REPORT_URL := PRINT_SPSS8427_ARD(p_curr_port_cd2 => v_port_cd,
                                           p_sta_cd        => v_sta_cd,
                                           p_list_shpmt    => v_list_shpmt,
                                           p_start_dt      => v_start_txt,
                                           p_end_dt        => v_end_txt,
                                           p_curr_port_cd  => page_value(P_CURR_PORT_CD),
                                           p_module_name   => P_HERO_TITLE,
                                           p_report_no     => P_REPORT_NO);
    END PRINT_CHECK_VAL;

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================

    -- Source: REP.Run_Product(REPORTS, V_REPORT_FILE, SYNCHRONOUS, RUNTIME, FILESYSTEM, pl_id, NULL) - see the spec
    FUNCTION PRINT_SPSS8427_ARD (p_curr_port_cd2 IN VARCHAR2,
                                 p_sta_cd        IN VARCHAR2,
                                 p_list_shpmt    IN VARCHAR2,
                                 p_start_dt      IN VARCHAR2,
                                 p_end_dt        IN VARCHAR2,
                                 p_curr_port_cd  IN VARCHAR2,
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
               || ard_parameter(1, p_curr_port_cd2)
               || ard_parameter(2, p_sta_cd)
               || ard_parameter(3, p_list_shpmt)
               || ard_parameter(4, p_start_dt)
               || ard_parameter(5, p_end_dt)
               || ard_parameter(6, p_curr_port_cd)
               || ard_parameter(7, p_module_name)
               || ard_parameter(8, p_report_no)
               || CHR(38) || 'DsName=' || UTL_URL.ESCAPE(v_dsname, TRUE, 'UTF-8');
    END PRINT_SPSS8427_ARD;

END SPSS8427;
/
SHOW ERRORS
