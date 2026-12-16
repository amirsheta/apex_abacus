-- =============================================================================
-- Package body: SPSS8965   (matches spss8965_spec.sql - f345 standard)
-- Source form : SPSS8965.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-12-16   (see the spec history)
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK, no V('...'),
--        parameters named after their binds without I_ / IO_ / O_; inside SQL every parameter is qualified with its
--        member name; identifiers <= 30 bytes. Common helpers: FORMS_APX.
-- Layout: PRIVATE HELPERS -> VERSION -> FORM LEVEL -> BLOCK TOOLBAR -> PROGRAM UNITS.
-- Status: NOT COMPILED. The report: SPSS8965_ARD (plsql/SPSS8965).
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8965
AS
    c_all_ports        CONSTANT VARCHAR2(2)  := '99';         -- P_CURR_PORT_CD 99 = head office (all ports)
    -- ARD server settings in SC_PORT_SETTING (user decision 2026-11-25): SYSOBJ_ID 999, PORT_CD 99
    c_settings_object  CONSTANT VARCHAR2(10) := '999';
    c_msg_ard_setting  CONSTANT VARCHAR2(200) := 'إعداد خادم التقارير غير موجود في SC_PORT_SETTING (SYSOBJ_ID 999، PORT_CD 99): ';
    c_ard_function     CONSTANT VARCHAR2(60) := 'LIB_APX_USR.SPSS8965_ARD.ARD_SPSS8965';
    c_ard_date_format  CONSTANT VARCHAR2(20) := 'YYYY-MM-MI';  -- Hijri date text read by SPSS8965_ARD
    c_msg_contractor   CONSTANT VARCHAR2(100) := 'رقم شركة المناولة غير صحيح';   -- PORT_CNTRCTR_CD.WHEN-VALIDATE-ITEM


    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================

    -- a value of the page (LOV return / item): trimmed text, never TO_NUMBER - a LOV may return characters
    -- (user rule 2026-12-16); a NUMBER column compared with it converts the text side only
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

    -- the Forms count (PU CHECK_VAL), the WHERE text of Forms with the binds as parameters (no handling company)
    FUNCTION release_count (p_port       IN VARCHAR2,
                            p_start_dt   IN DATE,
                            p_end_dt     IN DATE,
                            p_dcltn_nbr  IN VARCHAR2,
                            p_dcltn_type IN VARCHAR2,
                            p_grp_id     IN VARCHAR2,
                            p_dcltn_sta  IN VARCHAR2,
                            p_act_5_9    IN VARCHAR2,
                            p_act_0_0    IN VARCHAR2,
                            p_act_1_4    IN VARCHAR2)
       RETURN NUMBER
    IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(1)
          INTO v_count
          FROM dual
         WHERE EXISTS (SELECT 1
                         FROM declarations d, sea_dlvy_orders sdo, sea_dlvy_items sdi, vssl_bl_items vbi, vssl_cntnrs vc,
                              importers im, vssl_cntnr_inspcts vci1, brkr_mstr bm
                        WHERE ((release_count.p_dcltn_type = '1' AND d.dcltn_type_cd IN (1, 2))
                               OR (release_count.p_dcltn_type IS NULL))
                          AND (d.dcltn_nbr = release_count.p_dcltn_nbr OR release_count.p_dcltn_nbr IS NULL)
                          AND d.port_cd = release_count.p_port
                          AND (d.group_id = release_count.p_grp_id OR release_count.p_grp_id IS NULL)
                          AND ((release_count.p_dcltn_sta IS NULL AND d.dcltn_sta_cd IN (3, 7, 15, 17))
                               OR (d.dcltn_sta_cd = release_count.p_dcltn_sta))
                          AND TO_CHAR(d.dcltn_dt, 'RRRR-MM-MI') BETWEEN TO_CHAR(release_count.p_start_dt, 'RRRR-MM-MI')
                                                                    AND TO_CHAR(release_count.p_end_dt, 'RRRR-MM-MI')
                          AND recp_flag = 1
                          AND port_cntrctr_cd IN (SELECT dcg.port_cntrctr_cd FROM dcltn_contractor_grp dcg)
                          AND d.port_cd = sdo.port_cd AND d.dcltn_isn = sdo.dcltn_isn
                          AND d.port_cd = im.port_cd AND d.impr_nbr = im.impr_nbr
                          AND sdo.port_cd = sdi.port_cd AND sdo.shpg_agnt_nbr = sdi.shpg_agnt_nbr
                          AND sdo.do_nbr = sdi.do_nbr AND sdo.do_iss_dt = sdi.do_iss_dt
                          AND sdi.mfst_port_cd = vbi.port_cd AND sdi.mfst_type = vbi.mfst_type
                          AND sdi.mfst_nbr = vbi.mfst_nbr AND sdi.mfst_dt = vbi.mfst_dt
                          AND sdi.bl_seq = vbi.bl_seq AND sdi.item_seq = vbi.item_seq
                          AND vbi.port_cd = vc.port_cd AND vbi.mfst_type = vc.mfst_type
                          AND vbi.mfst_nbr = vc.mfst_nbr AND vbi.mfst_dt = vc.mfst_dt AND vbi.cntnr_seq = vc.cntnr_seq
                          AND vc.port_cd = vci1.port_cd AND vc.mfst_type = vci1.mfst_type
                          AND vc.mfst_nbr = vci1.mfst_nbr AND vc.mfst_dt = vci1.mfst_dt AND vc.cntnr_seq = vci1.cntnr_seq
                          AND bm.lic_type(+) = d.lic_type AND bm.lic_nbr(+) = d.lic_nbr
                          AND ( ( (vci1.inspct_actn_cd = 5 AND vci1.inspct_result_cd = 9 AND release_count.p_act_5_9 = '1')
                                  OR (vci1.inspct_actn_cd = 0 AND vci1.inspct_result_cd = 0 AND release_count.p_act_0_0 = '1')
                                  OR (vci1.inspct_actn_cd = 1 AND vci1.inspct_result_cd = 4 AND release_count.p_act_1_4 = '1') )
                                AND (release_count.p_act_5_9 = '1' OR release_count.p_act_0_0 = '1'
                                     OR release_count.p_act_1_4 = '1')
                                OR ( (vci1.inspct_actn_cd = 5 AND vci1.inspct_result_cd = 9)
                                     OR (vci1.inspct_actn_cd = 0 AND vci1.inspct_result_cd = 0)
                                     OR (vci1.inspct_actn_cd = 1 AND vci1.inspct_result_cd = 4) )
                                AND (release_count.p_act_5_9 = '0' AND release_count.p_act_0_0 = '0'
                                     AND release_count.p_act_1_4 = '0') )
                          AND vci1.inspct_actn_seq = (SELECT MAX(vci2.inspct_actn_seq)
                                                        FROM vssl_cntnr_inspcts vci2
                                                       WHERE vc.port_cd = vci2.port_cd AND vc.mfst_type = vci2.mfst_type
                                                         AND vc.mfst_nbr = vci2.mfst_nbr AND vc.mfst_dt = vci2.mfst_dt
                                                         AND vc.cntnr_seq = vci2.cntnr_seq)
                          AND EXISTS (SELECT sdo2.dcltn_isn
                                        FROM sea_dlvy_orders sdo2, sea_dlvy_items sdi2, vssl_bl_items vbi2, vssl_cntnrs vc2
                                       WHERE sdo2.port_cd = d.port_cd AND sdo2.dcltn_isn = d.dcltn_isn
                                         AND sdo2.port_cd = sdi2.port_cd AND sdo2.shpg_agnt_nbr = sdi2.shpg_agnt_nbr
                                         AND sdo2.do_nbr = sdi2.do_nbr AND sdo2.do_iss_dt = sdi2.do_iss_dt
                                         AND sdi2.mfst_port_cd = vbi2.port_cd AND sdi2.mfst_type = vbi2.mfst_type
                                         AND sdi2.mfst_nbr = vbi2.mfst_nbr AND sdi2.mfst_dt = vbi2.mfst_dt
                                         AND sdi2.bl_seq = vbi2.bl_seq AND sdi2.item_seq = vbi2.item_seq
                                         AND vbi2.port_cd = vc2.port_cd AND vbi2.mfst_type = vc2.mfst_type
                                         AND vbi2.mfst_nbr = vc2.mfst_nbr AND vbi2.mfst_dt = vc2.mfst_dt
                                         AND vbi2.cntnr_seq = vc2.cntnr_seq
                                       GROUP BY sdo2.dcltn_isn
                                      HAVING COUNT(DISTINCT vc2.port_cd || vc2.mfst_type || vc2.mfst_nbr
                                                            || vc2.mfst_dt || vc2.cntnr_seq) > 1));
        RETURN v_count;
    END release_count;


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
                                      P_PORT             OUT VARCHAR2,
                                      P_CURR_PORT_NAME   OUT VARCHAR2,
                                      P_MODULE_ID        IN  VARCHAR2,
                                      P_CURR_PORT_CD     IN  VARCHAR2)
    IS
        v_curr_port_cd VARCHAR2(100) := page_value(P_CURR_PORT_CD);
    BEGIN
        P_REPORT_NO      := FORMS_APX.REPORT_NUMBER(P_MODULE_ID => P_MODULE_ID);
        P_PORT           := v_curr_port_cd;   -- :port := TO_CHAR(:parameter.P_CURR_PORT_CD) (also at head office)
        P_CURR_PORT_NAME := NULL;
        SELECT p.port_name
          INTO WHEN_NEW_FORM_INSTANCE.P_CURR_PORT_NAME
          FROM sd_ports p
         WHERE p.port_cd = v_curr_port_cd;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            NULL;   -- SUGGESTION: Forms stopped with ORA-01403 on an unknown port; here the name stays empty
    END WHEN_NEW_FORM_INSTANCE;

    -- Source: WHEN-NEW-FORM-INSTANCE, branch P_CURR_PORT_CD <> 99
    FUNCTION PORT_IS_VISIBLE (P_CURR_PORT_CD IN VARCHAR2)
       RETURN BOOLEAN
    IS
    BEGIN
        RETURN NVL(P_CURR_PORT_CD, c_all_ports) = c_all_ports;
    END PORT_IS_VISIBLE;

    -- =========================================================================
    -- BLOCK CALLING_PARAMETERS
    -- =========================================================================

    -- Source: P_GRP_ID.WHEN-VALIDATE-ITEM (see the spec, D6)
    PROCEDURE P_GRP_ID_VALIDATION (P_GRP_ID         IN  VARCHAR2,
                                   P_CURR_PORT_CD   IN  VARCHAR2,
                                   P_GRP_NAME       OUT VARCHAR2)
    IS
        v_grp_id  VARCHAR2(100) := page_value(P_GRP_ID);
        v_port_cd VARCHAR2(100) := page_value(P_CURR_PORT_CD);
    BEGIN
        P_GRP_NAME := NULL;
        IF v_grp_id IS NULL THEN
            RETURN;
        END IF;
        SELECT dg.grp_name
          INTO P_GRP_ID_VALIDATION.P_GRP_NAME
          FROM dcltn_grps dg
         WHERE dg.port_cd = P_GRP_ID_VALIDATION.v_port_cd
           AND dg.grp_id = P_GRP_ID_VALIDATION.v_grp_id;
    EXCEPTION
        WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
            P_GRP_NAME := NULL;   -- Forms: NO_DATA_FOUND -> NULL (no message)
    END P_GRP_ID_VALIDATION;

    -- Source: PORT_CNTRCTR_CD.WHEN-VALIDATE-ITEM (see the spec)
    FUNCTION PORT_CNTRCTR_CD_VALIDATION (P_PORT_CNTRCTR_CD IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_contractor VARCHAR2(100) := page_value(P_PORT_CNTRCTR_CD);
        v_count      NUMBER;
    BEGIN
        IF v_contractor IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(1)
          INTO v_count
          FROM port_contractors p1, dcltn_contractor_grp p2
         WHERE p1.port_cntrctr_cd = p2.port_cntrctr_cd
           AND p1.port_cntrctr_cd = PORT_CNTRCTR_CD_VALIDATION.v_contractor;
        -- Forms SELECT INTO: 0 rows or more than one row -> WHEN OTHERS -> message
        RETURN CASE WHEN v_count <> 1 THEN c_msg_contractor END;
    END PORT_CNTRCTR_CD_VALIDATION;

    -- =========================================================================
    -- BLOCK TOOLBAR
    -- =========================================================================

    -- Source: PU CHECK_VAL / PU PRINT_CHECK_VAL (see the spec, D1)
    PROCEDURE PRINT_CHECK_VAL (P_PORT              IN  VARCHAR2,
                               P_START_DT          IN  VARCHAR2,
                               P_END_DT            IN  VARCHAR2,
                               P_DCLTN_NBR         IN  VARCHAR2,
                               P_DCLTN_TYPE        IN  VARCHAR2,
                               P_GRP_ID            IN  VARCHAR2,
                               P_DCLTN_STA         IN  VARCHAR2,
                               P_ACT_5_9           IN  VARCHAR2,
                               P_ACT_0_0           IN  VARCHAR2,
                               P_ACT_1_4           IN  VARCHAR2,
                               P_PORT_CNTRCTR_CD   IN  VARCHAR2,
                               P_REPORT_NO         IN  VARCHAR2,
                               P_HERO_TITLE        IN  VARCHAR2,
                               P_CURR_PORT_CD      IN  VARCHAR2,
                               P_REPORT_URL        OUT VARCHAR2)
    IS
        v_start_dt DATE := page_date(P_START_DT);   -- optional in Forms (spec D3)
        v_end_dt   DATE := page_date(P_END_DT);
        v_port     VARCHAR2(100) := NVL(page_value(P_PORT), page_value(P_CURR_PORT_CD));
        v_act_5_9  VARCHAR2(1) := NVL(page_value(P_ACT_5_9), '0');
        v_act_0_0  VARCHAR2(1) := NVL(page_value(P_ACT_0_0), '0');
        v_act_1_4  VARCHAR2(1) := NVL(page_value(P_ACT_1_4), '0');
    BEGIN
        IF release_count(v_port, v_start_dt, v_end_dt, page_value(P_DCLTN_NBR), page_value(P_DCLTN_TYPE),
                         page_value(P_GRP_ID), page_value(P_DCLTN_STA), v_act_5_9, v_act_0_0, v_act_1_4) = 0 THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(1, 100);
        END IF;
        P_REPORT_URL := PRINT_SPSS8965_ARD(p_curr_port_cd    => v_port,
                                           p_start_dt        => TO_CHAR(v_start_dt, c_ard_date_format),
                                           p_end_dt          => TO_CHAR(v_end_dt, c_ard_date_format),
                                           p_dcltn_nbr       => page_value(P_DCLTN_NBR),
                                           p_dcltn_type      => page_value(P_DCLTN_TYPE),
                                           p_grp_id          => page_value(P_GRP_ID),
                                           p_dcltn_sta       => page_value(P_DCLTN_STA),
                                           p_act_5_9         => v_act_5_9,
                                           p_act_0_0         => v_act_0_0,
                                           p_act_1_4         => v_act_1_4,
                                           p_port_cntrctr_cd => page_value(P_PORT_CNTRCTR_CD),
                                           p_module_name     => P_HERO_TITLE,
                                           p_report_no       => P_REPORT_NO);
    END PRINT_CHECK_VAL;

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================

    -- Source: REP.Run_Product(REPORTS, V_REPORT_FILE, SYNCHRONOUS, RUNTIME, FILESYSTEM, pl_id, NULL) - see the spec
    FUNCTION PRINT_SPSS8965_ARD (p_curr_port_cd      IN VARCHAR2,
                                 p_start_dt          IN VARCHAR2,
                                 p_end_dt            IN VARCHAR2,
                                 p_dcltn_nbr         IN VARCHAR2,
                                 p_dcltn_type        IN VARCHAR2,
                                 p_grp_id            IN VARCHAR2,
                                 p_dcltn_sta         IN VARCHAR2,
                                 p_act_5_9           IN VARCHAR2,
                                 p_act_0_0           IN VARCHAR2,
                                 p_act_1_4           IN VARCHAR2,
                                 p_port_cntrctr_cd   IN VARCHAR2,
                                 p_module_name       IN VARCHAR2,
                                 p_report_no         IN VARCHAR2)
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
               || ard_parameter(4, p_dcltn_nbr)
               || ard_parameter(5, p_dcltn_type)
               || ard_parameter(6, p_grp_id)
               || ard_parameter(7, p_dcltn_sta)
               || ard_parameter(8, p_act_5_9)
               || ard_parameter(9, p_act_0_0)
               || ard_parameter(10, p_act_1_4)
               || ard_parameter(11, p_port_cntrctr_cd)
               || ard_parameter(12, p_module_name)
               || ard_parameter(13, p_report_no)
               || CHR(38) || 'DsName=' || UTL_URL.ESCAPE(v_dsname, TRUE, 'UTF-8');
    END PRINT_SPSS8965_ARD;

END SPSS8965;
/
SHOW ERRORS
