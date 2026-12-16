-- =============================================================================
-- Package body: SPSS8951   (matches spss8951_spec.sql - f345 standard)
-- Source form : SPSS8951.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-12-16   (see the spec history)
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK, no V('...'),
--        parameters named after their binds without I_ / IO_ / O_; inside SQL every parameter is qualified with its
--        member name; identifiers <= 30 bytes. Common helpers: FORMS_APX.
-- Layout: PRIVATE HELPERS -> VERSION -> FORM LEVEL -> BLOCK TOOLBAR -> PROGRAM UNITS.
-- Status: NOT COMPILED. The report: SPSS8951_ARD (plsql/SPSS8951).
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8951
AS
    c_all_ports        CONSTANT VARCHAR2(2)  := '99';         -- P_CURR_PORT_CD 99 = head office (all ports)
    -- ARD server settings in SC_PORT_SETTING (user decision 2026-11-25): SYSOBJ_ID 999, PORT_CD 99
    c_settings_object  CONSTANT VARCHAR2(10) := '999';
    c_msg_ard_setting  CONSTANT VARCHAR2(200) := 'إعداد خادم التقارير غير موجود في SC_PORT_SETTING (SYSOBJ_ID 999، PORT_CD 99): ';
    c_ard_function     CONSTANT VARCHAR2(60) := 'LIB_APX_USR.SPSS8951_ARD.ARD_SPSS8951';
    c_ard_date_format  CONSTANT VARCHAR2(20) := 'YYYY-MM-MI';  -- Hijri date text read by SPSS8951_ARD

    -- Forms texts (PU CHECK_VAL MESSAGE)
    c_msg_no_rows      CONSTANT VARCHAR2(100) := 'لا يوجد سجلات تحقق المطلوب';
    c_port_jeddah_new  CONSTANT VARCHAR2(2)   := '34';   -- PU CHECK_VAL: V_MFST_PORT_CD 34 -> 30
    c_port_jeddah      CONSTANT VARCHAR2(2)   := '30';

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

    -- PU CHECK_VAL: head office -> :P_PORT_CD (may be empty), else P_CURR_PORT_CD; 34 -> 30 (V_MFST_PORT_CD)
    FUNCTION inspection_port (p_port_cd IN VARCHAR2, p_curr_port_cd IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_port VARCHAR2(100) := CASE WHEN NVL(page_value(p_curr_port_cd), c_all_ports) = c_all_ports
                                     THEN page_value(p_port_cd) ELSE page_value(p_curr_port_cd) END;
    BEGIN
        RETURN CASE WHEN v_port = c_port_jeddah_new THEN c_port_jeddah ELSE v_port END;
    END inspection_port;

    -- Source: PU CHECK_VAL, the count before REP.Run_Product (spec D2): last inspection (INSPCT_ACTN_CD 1) of a
    --         container of the port in the period, (a) through the sea delivery order to its declaration, or
    --         (b) report 1 only, through the BL to its declaration (importer filter on AGENT_NBR as the Forms text -
    --         spec D4). Forms wrote EXISTS (a UNION SELECT COUNT(1) ...): always one row; here each branch is tested.
    FUNCTION inspection_count (p_mfst_port_cd   IN VARCHAR2,
                               p_impr_nbr       IN VARCHAR2,
                               p_lic_type       IN VARCHAR2,
                               p_lic_nbr        IN VARCHAR2,
                               p_rep_select     IN VARCHAR2,
                               p_start_dt       IN DATE,
                               p_end_dt         IN DATE)
       RETURN NUMBER
    IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(1)
          INTO v_count
          FROM dual
         WHERE EXISTS (SELECT 1
                         FROM vssl_cntnr_inspcts vci, vssl_cntnrs vcnts, vssl_bl_items vbi, sea_dlvy_items sdi,
                              sea_dlvy_orders sdo, declarations dcltn
                        WHERE vci.inspct_actn_cd = 1
                          AND (dcltn.impr_nbr = inspection_count.p_impr_nbr OR inspection_count.p_impr_nbr IS NULL)
                          AND (dcltn.lic_type = inspection_count.p_lic_type OR inspection_count.p_lic_type IS NULL)
                          AND (dcltn.lic_nbr = inspection_count.p_lic_nbr OR inspection_count.p_lic_nbr IS NULL)
                          AND TO_CHAR(vci.inspct_actn_date, 'YYYY-MM-MI')
                              BETWEEN TO_CHAR(inspection_count.p_start_dt, 'YYYY-MM-MI')
                                  AND TO_CHAR(inspection_count.p_end_dt, 'YYYY-MM-MI')
                          AND vci.port_cd = inspection_count.p_mfst_port_cd
                          AND vci.port_cd = vcnts.port_cd AND vci.mfst_type = vcnts.mfst_type
                          AND vci.mfst_nbr = vcnts.mfst_nbr AND vci.mfst_dt = vcnts.mfst_dt
                          AND vci.cntnr_seq = vcnts.cntnr_seq
                          AND vbi.port_cd = vcnts.port_cd AND vbi.mfst_type = vcnts.mfst_type
                          AND vbi.mfst_nbr = vcnts.mfst_nbr AND vbi.mfst_dt = vcnts.mfst_dt
                          AND vbi.cntnr_seq = vcnts.cntnr_seq
                          AND sdi.mfst_port_cd = vbi.port_cd AND sdi.mfst_type = vbi.mfst_type
                          AND sdi.mfst_dt = vbi.mfst_dt AND sdi.mfst_nbr = vbi.mfst_nbr
                          AND sdi.bl_seq = vbi.bl_seq AND sdi.item_seq = vbi.item_seq
                          AND sdi.port_cd = sdo.port_cd AND sdi.shpg_agnt_nbr = sdo.shpg_agnt_nbr
                          AND sdi.do_nbr = sdo.do_nbr AND sdi.do_iss_dt = sdo.do_iss_dt
                          AND sdo.port_cd = dcltn.port_cd AND sdo.dcltn_isn = dcltn.dcltn_isn
                          AND vci.inspct_actn_seq = (SELECT MAX(vi2.inspct_actn_seq) FROM vssl_cntnr_inspcts vi2
                                                      WHERE vi2.port_cd = vci.port_cd AND vi2.mfst_type = vci.mfst_type
                                                        AND vi2.mfst_nbr = vci.mfst_nbr AND vi2.mfst_dt = vci.mfst_dt
                                                        AND vi2.cntnr_seq = vci.cntnr_seq)
                       UNION ALL
                       SELECT 1
                         FROM vssl_bls vb, vssl_bl_items vbi, vssl_cntnrs vc, vssl_cntnr_inspcts vci, declarations dcltn
                        WHERE inspection_count.p_rep_select = '1'
                          AND vci.inspct_actn_cd = 1
                          AND (dcltn.agent_nbr = inspection_count.p_impr_nbr OR inspection_count.p_impr_nbr IS NULL)
                          AND (dcltn.lic_type = inspection_count.p_lic_type OR inspection_count.p_lic_type IS NULL)
                          AND (dcltn.lic_nbr = inspection_count.p_lic_nbr OR inspection_count.p_lic_nbr IS NULL)
                          AND vci.inspct_actn_date BETWEEN inspection_count.p_start_dt AND inspection_count.p_end_dt
                          AND vci.port_cd = inspection_count.p_mfst_port_cd
                          AND vb.port_cd = vbi.port_cd AND vb.mfst_type = vbi.mfst_type AND vb.mfst_nbr = vbi.mfst_nbr
                          AND vb.mfst_dt = vbi.mfst_dt AND vb.bl_seq = vbi.bl_seq
                          AND vc.port_cd = vbi.port_cd AND vc.mfst_type = vbi.mfst_type AND vc.mfst_nbr = vbi.mfst_nbr
                          AND vc.mfst_dt = vbi.mfst_dt AND vc.cntnr_seq = vbi.cntnr_seq
                          AND vc.port_cd = vci.port_cd AND vc.mfst_type = vci.mfst_type AND vc.mfst_nbr = vci.mfst_nbr
                          AND vc.mfst_dt = vci.mfst_dt AND vc.cntnr_seq = vci.cntnr_seq
                          AND dcltn.port_cd = vb.port_cd AND dcltn.dcltn_isn = vb.dcltn_isn
                          AND vci.inspct_actn_seq = (SELECT MAX(vi2.inspct_actn_seq) FROM vssl_cntnr_inspcts vi2
                                                      WHERE vi2.port_cd = vci.port_cd AND vi2.mfst_type = vci.mfst_type
                                                        AND vi2.mfst_nbr = vci.mfst_nbr AND vi2.mfst_dt = vci.mfst_dt
                                                        AND vi2.cntnr_seq = vci.cntnr_seq));
        RETURN v_count;
    END inspection_count;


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
            RETURN;   -- head office: :P_CURR_PORT_NAME := NULL, the port is chosen on the page
        END IF;
        P_PORT_CD := v_curr_port_cd;   -- hidden; Forms: NVL(:P_PORT_CD, P_CURR_PORT_CD) in PU CHECK_VAL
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

    -- Source: P_IMPR_NBR.WHEN-VALIDATE-ITEM (see the spec)
    FUNCTION IMPR_NBR_VALIDATION (P_PORT_CD        IN VARCHAR2,
                                  P_IMPR_NBR       IN VARCHAR2,
                                  P_LIC_TYPE       IN VARCHAR2,
                                  P_LIC_NBR        IN VARCHAR2,
                                  P_CURR_PORT_CD   IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_port_cd  VARCHAR2(100) := NVL(page_value(P_PORT_CD), page_value(P_CURR_PORT_CD));
        v_impr_nbr VARCHAR2(100) := page_value(P_IMPR_NBR);
        v_lic_type VARCHAR2(100) := page_value(P_LIC_TYPE);
        v_lic_nbr  VARCHAR2(100) := page_value(P_LIC_NBR);
        v_count    NUMBER;
    BEGIN
        IF v_impr_nbr IS NULL THEN
            RETURN NULL;   -- :P_IMPR_NAME := NULL (Additional Output target cleared by the page)
        END IF;
        IF v_lic_type IS NOT NULL AND v_lic_nbr IS NOT NULL THEN
            SELECT COUNT(1)
              INTO v_count
              FROM importers im
             WHERE im.impr_nbr IN (SELECT bi.impr_nbr
                                     FROM brkimps bi
                                    WHERE bi.port_cd = IMPR_NBR_VALIDATION.v_port_cd
                                      AND bi.impr_nbr = IMPR_NBR_VALIDATION.v_impr_nbr
                                      AND bi.lic_type = IMPR_NBR_VALIDATION.v_lic_type
                                      AND bi.lic_nbr = IMPR_NBR_VALIDATION.v_lic_nbr);
            IF v_count = 0 THEN
                RETURN FORMS_APX.ARABIC_MESSAGE(21, 965);
            END IF;
        ELSE
            SELECT COUNT(1)
              INTO v_count
              FROM importers im
             WHERE im.port_cd = IMPR_NBR_VALIDATION.v_port_cd
               AND im.impr_nbr = IMPR_NBR_VALIDATION.v_impr_nbr;
            IF v_count = 0 THEN
                RETURN FORMS_APX.ARABIC_MESSAGE(1, 130);
            END IF;
        END IF;
        RETURN NULL;
    END IMPR_NBR_VALIDATION;

    -- Source: P_LIC_NBR.WHEN-VALIDATE-ITEM (see the spec)
    FUNCTION LIC_NBR_VALIDATION (P_PORT_CD        IN VARCHAR2,
                                 P_IMPR_NBR       IN VARCHAR2,
                                 P_LIC_TYPE       IN VARCHAR2,
                                 P_LIC_NBR        IN VARCHAR2,
                                 P_CURR_PORT_CD   IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_port_cd  VARCHAR2(100) := NVL(page_value(P_PORT_CD), page_value(P_CURR_PORT_CD));
        v_impr_nbr VARCHAR2(100) := page_value(P_IMPR_NBR);
        v_lic_type VARCHAR2(100) := page_value(P_LIC_TYPE);
        v_lic_nbr  VARCHAR2(100) := page_value(P_LIC_NBR);
        v_count    NUMBER;
    BEGIN
        IF v_lic_type IS NULL OR v_lic_nbr IS NULL THEN
            RETURN NULL;   -- Forms: no type -> P_LIC_NBR := NULL (the page locks it); no number -> nothing to check
        END IF;
        SELECT COUNT(1)
          INTO v_count
          FROM brkr_mstr bm
         WHERE bm.port_cd = CASE LIC_NBR_VALIDATION.v_lic_type WHEN '1' THEN LIC_NBR_VALIDATION.v_port_cd
                                                                WHEN '2' THEN c_all_ports END
           AND bm.lic_type = LIC_NBR_VALIDATION.v_lic_type
           AND bm.lic_nbr = LIC_NBR_VALIDATION.v_lic_nbr;
        IF v_count = 0 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(25, 20);
        END IF;
        IF v_impr_nbr IS NOT NULL THEN
            SELECT COUNT(bi.lic_nbr)
              INTO v_count
              FROM brkimps bi
             WHERE bi.port_cd = LIC_NBR_VALIDATION.v_port_cd
               AND bi.impr_nbr = LIC_NBR_VALIDATION.v_impr_nbr
               AND bi.lic_type = LIC_NBR_VALIDATION.v_lic_type
               AND bi.lic_nbr = LIC_NBR_VALIDATION.v_lic_nbr;
            IF v_count = 0 THEN
                RETURN FORMS_APX.ARABIC_MESSAGE(21, 960);
            END IF;
        END IF;
        RETURN NULL;
    END LIC_NBR_VALIDATION;

    -- =========================================================================
    -- BLOCK TOOLBAR
    -- =========================================================================

    -- Source: PU CHECK_VAL (see the spec, D1 / D2)
    PROCEDURE PRINT_CHECK_VAL (P_PORT_CD        IN  VARCHAR2,
                               P_START_DT       IN  VARCHAR2,
                               P_END_DT         IN  VARCHAR2,
                               P_IMPR_NBR       IN  VARCHAR2,
                               P_LIC_TYPE       IN  VARCHAR2,
                               P_LIC_NBR        IN  VARCHAR2,
                               P_REP_SELECT     IN  VARCHAR2,
                               P_REPORT_NO      IN  VARCHAR2,
                               P_HERO_TITLE     IN  VARCHAR2,
                               P_CURR_PORT_CD   IN  VARCHAR2,
                               P_REPORT_URL     OUT VARCHAR2)
    IS
        v_mfst_port_cd VARCHAR2(100) := inspection_port(P_PORT_CD, P_CURR_PORT_CD);
        v_rep_select   VARCHAR2(10)  := NVL(page_value(P_REP_SELECT), '1');
        v_start_dt     DATE;
        v_end_dt       DATE;
    BEGIN
        -- IF :START_DT IS NOT NULL AND :END_DT IS NOT NULL THEN (END_DT < START_DT -> 1,50) ELSE 1,90
        IF TRIM(P_START_DT) IS NULL OR TRIM(P_END_DT) IS NULL THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(1, 90);
        END IF;
        v_start_dt := page_date(P_START_DT);
        v_end_dt   := page_date(P_END_DT);
        IF v_end_dt < v_start_dt THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(1, 50);
        END IF;
        IF inspection_count(v_mfst_port_cd, page_value(P_IMPR_NBR), page_value(P_LIC_TYPE), page_value(P_LIC_NBR),
                            v_rep_select, v_start_dt, v_end_dt) = 0 THEN
            FORMS_APX.CHECK_ERROR(c_msg_no_rows);
        END IF;
        P_REPORT_URL := PRINT_SPSS8951_ARD(p_mfst_port_cd => v_mfst_port_cd,
                                           p_curr_port_cd => NVL(page_value(P_PORT_CD), page_value(P_CURR_PORT_CD)),
                                           p_start_dt     => TO_CHAR(v_start_dt, c_ard_date_format),
                                           p_end_dt       => TO_CHAR(v_end_dt, c_ard_date_format),
                                           p_rep_select   => v_rep_select,
                                           p_impr_nbr     => page_value(P_IMPR_NBR),
                                           p_lic_type     => page_value(P_LIC_TYPE),
                                           p_lic_nbr      => page_value(P_LIC_NBR),
                                           p_module_name  => P_HERO_TITLE,
                                           p_report_no    => P_REPORT_NO);
    END PRINT_CHECK_VAL;

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================

    -- Source: REP.Run_Product(REPORTS, V_REPORT_FILE, SYNCHRONOUS, RUNTIME, FILESYSTEM, pl_id, NULL) - see the spec
    FUNCTION PRINT_SPSS8951_ARD (p_mfst_port_cd   IN VARCHAR2,
                                 p_curr_port_cd   IN VARCHAR2,
                                 p_start_dt       IN VARCHAR2,
                                 p_end_dt         IN VARCHAR2,
                                 p_rep_select     IN VARCHAR2,
                                 p_impr_nbr       IN VARCHAR2,
                                 p_lic_type       IN VARCHAR2,
                                 p_lic_nbr        IN VARCHAR2,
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
               || ard_parameter(1, p_mfst_port_cd)
               || ard_parameter(2, p_curr_port_cd)
               || ard_parameter(3, p_start_dt)
               || ard_parameter(4, p_end_dt)
               || ard_parameter(5, p_rep_select)
               || ard_parameter(6, p_impr_nbr)
               || ard_parameter(7, p_lic_type)
               || ard_parameter(8, p_lic_nbr)
               || ard_parameter(9, p_module_name)
               || ard_parameter(10, p_report_no)
               || CHR(38) || 'DsName=' || UTL_URL.ESCAPE(v_dsname, TRUE, 'UTF-8');
    END PRINT_SPSS8951_ARD;

END SPSS8951;
/
SHOW ERRORS
