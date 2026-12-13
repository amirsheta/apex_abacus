-- =============================================================================
-- Package body: SPSS8421   (matches spss8421_spec.sql - f345 standard)
-- Source form : SPSS8421.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-12-13   (see the spec history)
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK, no V('...'),
--        parameters named after their binds without I_ / IO_ / O_; inside SQL every parameter is qualified with its
--        member name; identifiers <= 30 bytes. Common helpers: FORMS_APX.
-- Layout: PRIVATE HELPERS -> VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS -> BLOCK TOOLBAR -> PROGRAM UNITS.
-- Status: NOT COMPILED. The report: SPSS8421_ARD (plsql/SPSS8421).
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8421
AS
    c_all_ports        CONSTANT VARCHAR2(2)  := '99';         -- P_CURR_PORT_CD 99 = head office (all ports)
    -- ARD server settings in SC_PORT_SETTING (user decision 2026-11-25): SYSOBJ_ID 999, PORT_CD 99
    c_settings_object  CONSTANT VARCHAR2(10) := '999';
    c_msg_ard_setting  CONSTANT VARCHAR2(200) := 'إعداد خادم التقارير غير موجود في SC_PORT_SETTING (SYSOBJ_ID 999، PORT_CD 99): ';
    c_ard_function     CONSTANT VARCHAR2(60) := 'LIB_APX_USR.SPSS8421_ARD.ARD_SPSS8421';
    c_ard_date_format  CONSTANT VARCHAR2(20) := 'YYYY-MM-MI';  -- Hijri date text read by SPSS8421_ARD

    -- Forms texts (PU CHECK_VAL; port texts as the other SPSS81xx report pages - spec D4)
    c_msg_port         CONSTANT VARCHAR2(100) := 'يجب اختيار الجمرك ';
    c_msg_port_code    CONSTANT VARCHAR2(100) := 'رمز الجمرك غير صحيح';
    c_msg_voyage       CONSTANT VARCHAR2(100) := 'يجب إدخال رقم وتاريخ الرحلة';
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

    -- Source: PU CHECK_VAL, the count before REP.Run_Product: the three count branches of the form (status 1 / 2 /
    --         else all, no ADD_WHERE) replaced by the FROM / WHERE of SPSS8421.rdf with P_STA_CD1 + P_ADD_WHERE of the
    --         chosen status, so count and report agree (spec D2, as SPSS8412 - user 2026-12-10). Same predicate as the
    --         ARD (SPSS8421_ARD): keep both in step.
    FUNCTION bl_count (p_port_cd     IN VARCHAR2,
                       p_sta_cd      IN VARCHAR2,
                       p_vyg_nbr     IN VARCHAR2,
                       p_vyg_dt      IN DATE)
       RETURN NUMBER
    IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(1)
          INTO v_count
          FROM dual
         WHERE EXISTS (SELECT 1
                         FROM shpmts_trnfr_letrs stl, shpmts_trnfr_mfsts stm, shpmts_trnfr_items sti,
                              vssl_bl_items vbi, vssl_bls vb, vssl_mfsts vm, ships l_shp, foriegn_ports l_fp,
                              countries l_ctry, sd_ports sdp, sd_ports l_sdp, cg_ref_codes cg12
                        WHERE sti.srce_port_cd = vbi.port_cd AND sti.mfst_type = vbi.mfst_type
                          AND sti.vssl_mfst_nbr = vbi.mfst_nbr AND sti.vssl_mfst_dt = vbi.mfst_dt
                          AND sti.bl_seq = vbi.bl_seq AND sti.bl_item_seq = vbi.item_seq
                          AND sti.srce_port_cd = stm.srce_port_cd AND sti.vyg_mfst_nbr = stm.vyg_mfst_nbr
                          AND sti.vyg_mfst_dt = stm.vyg_mfst_dt
                          AND stm.srce_port_cd = stl.srce_port_cd AND stm.vyg_nbr = stl.vyg_nbr AND stm.vyg_dt = stl.vyg_dt
                          AND stl.srce_port_cd = l_sdp.port_cd AND stl.dest_port_cd = sdp.port_cd
                          AND vb.port_cd = vbi.port_cd AND vb.mfst_type = vbi.mfst_type AND vb.mfst_nbr = vbi.mfst_nbr
                          AND vb.mfst_dt = vbi.mfst_dt AND vb.bl_seq = vbi.bl_seq
                          AND vb.port_cd = vm.port_cd AND vb.mfst_type = vm.mfst_type AND vb.mfst_nbr = vm.mfst_nbr
                          AND vb.mfst_dt = vm.mfst_dt
                          AND vb.ctry_cd = l_fp.ctry_cd AND vb.frgn_port_cd = l_fp.port_cd
                          AND vb.frgn_port_type_cd = l_fp.port_type_cd AND l_fp.ctry_cd = l_ctry.ctry_cd
                          AND vm.port_cd = l_shp.port_cd AND vm.ship_cd = l_shp.ship_cd
                          AND cg12.rv_domain = 'BL_STAGES' AND cg12.rv_low_value = vb.bl_stg_cd
                          AND stm.srce_port_cd = bl_count.p_port_cd
                          AND stm.vyg_nbr = bl_count.p_vyg_nbr
                          AND TO_CHAR(stm.vyg_dt, c_ard_date_format) = TO_CHAR(bl_count.p_vyg_dt, c_ard_date_format)
                          AND vb.mfst_type = 1
                          -- &P_STA_CD1 (TRAN_SELECT of PU CHECK_VAL)
                          AND (   (bl_count.p_sta_cd = '1' AND vb.bl_sta_cd IN (0, 1, 21, 24))
                               OR (bl_count.p_sta_cd = '2' AND vb.bl_sta_cd IN (2, 22))
                               OR (bl_count.p_sta_cd = '3' AND vb.bl_sta_cd IN (0, 1, 21, 24, 2, 22))
                               OR (bl_count.p_sta_cd = '4' AND vb.bl_sta_cd IN (0, 1, 21))
                               OR (bl_count.p_sta_cd IN ('5', '6') AND vb.bl_sta_cd = 24))
                          -- &P_ADD_WHERE (5: a delivery order without declaration; 6: a declaration not released (9))
                          AND (   bl_count.p_sta_cd NOT IN ('5', '6')
                               OR (bl_count.p_sta_cd = '5'
                                   AND EXISTS (SELECT 1
                                                 FROM sea_dlvy_items sdi, sea_dlvy_orders sdo
                                                WHERE sdi.mfst_port_cd = vb.port_cd AND sdi.mfst_type = vb.mfst_type
                                                  AND sdi.mfst_nbr = vb.mfst_nbr AND sdi.mfst_dt = vb.mfst_dt
                                                  AND sdi.bl_seq = vb.bl_seq
                                                  AND sdo.port_cd = sdi.port_cd AND sdo.shpg_agnt_nbr = sdi.shpg_agnt_nbr
                                                  AND sdo.do_nbr = sdi.do_nbr AND sdo.do_iss_dt = sdi.do_iss_dt
                                                  AND sdo.dcltn_isn IS NULL))
                               OR (bl_count.p_sta_cd = '6'
                                   AND EXISTS (SELECT 1
                                                 FROM sea_dlvy_items sdi, sea_dlvy_orders sdo, declarations dc
                                                WHERE sdi.mfst_port_cd = vb.port_cd AND sdi.mfst_type = vb.mfst_type
                                                  AND sdi.mfst_nbr = vb.mfst_nbr AND sdi.mfst_dt = vb.mfst_dt
                                                  AND sdi.bl_seq = vb.bl_seq
                                                  AND sdo.port_cd = sdi.port_cd AND sdo.shpg_agnt_nbr = sdi.shpg_agnt_nbr
                                                  AND sdo.do_nbr = sdi.do_nbr AND sdo.do_iss_dt = sdi.do_iss_dt
                                                  AND sdo.port_cd = dc.port_cd AND sdo.dcltn_isn = dc.dcltn_isn
                                                  AND dc.dcltn_sta_cd <> 9))));
        RETURN v_count;
    END bl_count;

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
        P_PORT_CD := TO_CHAR(v_curr_port_cd);   -- hidden; Forms used P_CURR_PORT_CD2 (fixed 30) here - spec D3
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
    PROCEDURE PRINT_CHECK_VAL (P_PORT_CD          IN  VARCHAR2,
                               P_STA_CD           IN  VARCHAR2,
                               P_VYG_NBR          IN  VARCHAR2,
                               P_VYG_DT           IN  VARCHAR2,
                               P_REPORT_NO        IN  VARCHAR2,
                               P_HERO_TITLE       IN  VARCHAR2,
                               P_CURR_PORT_CD     IN  VARCHAR2,
                               P_REPORT_URL       OUT VARCHAR2)
    IS
        -- Forms: NVL(:P_PORT_CD, :PARAMETER.P_CURR_PORT_CD2 = 30); here the user port outside head office (spec D3)
        v_port_cd     VARCHAR2(100) := CASE WHEN PORT_IS_VISIBLE(P_CURR_PORT_CD => P_CURR_PORT_CD)
                                     THEN page_value(P_PORT_CD)
                                     ELSE page_value(P_CURR_PORT_CD) END;
        v_sta_cd      VARCHAR2(100) := NVL(page_value(P_STA_CD), '1');   -- List Item, initial 1
        v_vyg_nbr     VARCHAR2(100) := page_value(P_VYG_NBR);
        v_vyg_dt      DATE;
    BEGIN
        IF v_vyg_nbr IS NULL OR TRIM(P_VYG_DT) IS NULL THEN
            FORMS_APX.CHECK_ERROR(c_msg_voyage);
        END IF;
        v_vyg_dt := page_date(P_VYG_DT);
        -- head office: Forms used port 30 when P_PORT_CD was empty; the page asks for it (spec D3 / D4)
        IF v_port_cd IS NULL THEN
            FORMS_APX.CHECK_ERROR(c_msg_port);
        END IF;
        FORMS_APX.CHECK_ERROR(P_PORT_CD_VALIDATION(P_PORT_CD => v_port_cd));
        IF bl_count(v_port_cd, v_sta_cd, v_vyg_nbr, v_vyg_dt) = 0 THEN
            FORMS_APX.CHECK_ERROR(c_msg_no_rows);
        END IF;
        P_REPORT_URL := PRINT_SPSS8421_ARD(p_curr_port_cd2    => v_port_cd,
                                           p_sta_cd           => v_sta_cd,
                                           p_vyg_nbr          => v_vyg_nbr,
                                           p_vyg_dt           => TO_CHAR(v_vyg_dt, c_ard_date_format),
                                           p_curr_port_cd     => page_value(P_CURR_PORT_CD),
                                           p_module_name      => P_HERO_TITLE,
                                           p_report_no        => P_REPORT_NO);
    END PRINT_CHECK_VAL;

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================

    -- Source: REP.Run_Product(REPORTS, V_REPORT_FILE, SYNCHRONOUS, RUNTIME, FILESYSTEM, pl_id, NULL) - see the spec
    FUNCTION PRINT_SPSS8421_ARD (p_curr_port_cd2      IN VARCHAR2,
                                 p_sta_cd             IN VARCHAR2,
                                 p_vyg_nbr            IN VARCHAR2,
                                 p_vyg_dt             IN VARCHAR2,
                                 p_curr_port_cd       IN VARCHAR2,
                                 p_module_name        IN VARCHAR2,
                                 p_report_no          IN VARCHAR2)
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
               || ard_parameter(3, p_vyg_nbr)
               || ard_parameter(4, p_vyg_dt)
               || ard_parameter(5, p_curr_port_cd)
               || ard_parameter(6, p_module_name)
               || ard_parameter(7, p_report_no)
               || CHR(38) || 'DsName=' || UTL_URL.ESCAPE(v_dsname, TRUE, 'UTF-8');
    END PRINT_SPSS8421_ARD;

END SPSS8421;
/
SHOW ERRORS
