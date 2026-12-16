-- =============================================================================
-- Package body: SPSS8958   (matches spss8958_spec.sql - f345 standard)
-- Source form : SPSS8958.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-12-16   (see the spec history)
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK, no V('...'),
--        parameters named after their binds without I_ / IO_ / O_; inside SQL every parameter is qualified with its
--        member name; identifiers <= 30 bytes. Common helpers: FORMS_APX.
-- Layout: PRIVATE HELPERS -> VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS -> BLOCK TOOLBAR -> PROGRAM UNITS.
-- Status: NOT COMPILED. The reports: SPSS8958_ARD / SPSS8961_ARD (plsql/SPSS8958).
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8958
AS
    c_all_ports        CONSTANT VARCHAR2(2)  := '99';         -- P_CURR_PORT_CD 99 = head office (all ports)
    -- ARD server settings in SC_PORT_SETTING (user decision 2026-11-25): SYSOBJ_ID 999, PORT_CD 99
    c_settings_object  CONSTANT VARCHAR2(10) := '999';
    c_msg_ard_setting  CONSTANT VARCHAR2(200) := 'إعداد خادم التقارير غير موجود في SC_PORT_SETTING (SYSOBJ_ID 999، PORT_CD 99): ';
    c_ard_detailed     CONSTANT VARCHAR2(60) := 'LIB_APX_USR.SPSS8958_ARD.ARD_SPSS8958';   -- REPORT_TYPE 1
    c_ard_statistics   CONSTANT VARCHAR2(60) := 'LIB_APX_USR.SPSS8961_ARD.ARD_SPSS8961';   -- REPORT_TYPE 2
    c_ard_date_format  CONSTANT VARCHAR2(20) := 'YYYY-MM-MI';  -- Hijri date text read by the ARDs
    c_statistics       CONSTANT VARCHAR2(1)  := '2';          -- REPORT_TYPE 2 = SPSS8961

    c_import           CONSTANT VARCHAR2(1)  := '1';          -- DCLTN_TYPE 1 وارد (DCLTN_TYPE_CD IN (1, 2))
    c_lic_local        CONSTANT VARCHAR2(1)  := '1';          -- LIC_TYPE 1: broker of the port; 2: of port 99
    c_lic_general      CONSTANT VARCHAR2(1)  := '2';
    c_msg_no_records   CONSTANT VARCHAR2(200) := 'لا يوجد سجلات تحقق المطلوب';   -- PU CHECK_VAL MESSAGE
    c_title_detailed   CONSTANT VARCHAR2(200) := 'تقرير تفصيلى بالحاويات المختارة للفحص بالأشعة ولم يتم فحصها';
    c_title_statistics CONSTANT VARCHAR2(200) := 'تقرير أحصائى بالحاويات المختارة للفحص بالأشعة ولم يتم فحصها';
    -- spec D6: CHECK_LIST_VAL opened the LOV form filtered by the number; the Popup LOV is the list here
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

    -- DCLTN_NBR.WHEN-VALIDATE-ITEM: declarations of the number in the direction (1 = types 1, 2; 2 = the others)
    FUNCTION declaration_count (p_dcltn_nbr IN VARCHAR2, p_dcltn_type IN VARCHAR2, p_dcltn_isn IN VARCHAR2)
       RETURN NUMBER
    IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(d.dcltn_isn)
          INTO v_count
          FROM declarations d
         WHERE d.dcltn_nbr = declaration_count.p_dcltn_nbr
           AND (d.dcltn_isn = declaration_count.p_dcltn_isn OR declaration_count.p_dcltn_isn IS NULL)
           AND (   (declaration_count.p_dcltn_type = c_import AND d.dcltn_type_cd IN (1, 2))
                OR (declaration_count.p_dcltn_type = '2' AND d.dcltn_type_cd NOT IN (1, 2)));
        RETURN v_count;
    END declaration_count;

    -- PU CHECK_VAL: SELECT COUNT(1) ... WHERE EXISTS (...) - Forms text, binds -> parameters (spec D2: no port filter)
    FUNCTION records_exist (p_dcltn_type IN VARCHAR2, p_dcltn_isn IN VARCHAR2, p_start_dt IN DATE, p_end_dt IN DATE,
                            p_lic_type IN VARCHAR2, p_lic_nbr IN VARCHAR2)
       RETURN BOOLEAN
    IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(1) INTO v_count FROM DUAL WHERE EXISTS
        ( SELECT 1
        FROM
        VSSL_CNTNR_INSPCTS VCI, SEA_DLVY_ITEMS SDI, VSSL_CNTNRS VCNTS, DECLARATIONS DCLTN, SEA_DLVY_ORDERS SDO, VSSL_BL_ITEMS VBI
        WHERE
        ((records_exist.p_dcltn_type = 1 AND DCLTN.DCLTN_TYPE_CD IN (1,2)) OR (records_exist.p_dcltn_type IS NULL ) ) AND
        (DCLTN.DCLTN_ISN =nvl(records_exist.p_dcltn_isn,DCLTN.DCLTN_ISN) ) AND
        VCI.INSPCT_ACTN_CD in (0,5) AND
        (((to_char(VCI.INSPCT_ACTN_DATE,'rrrr-mm-mi') >=
        nvl(to_char(records_exist.p_start_dt,'rrrr-mm-mi'),to_char(VCI.INSPCT_ACTN_DATE,'rrrr-mm-mi'))) AND
        to_char(VCI.INSPCT_ACTN_DATE,'rrrr-mm-mi') <=
        nvl(to_char(records_exist.p_end_dt,'rrrr-mm-mi'),to_char(VCI.INSPCT_ACTN_DATE,'rrrr-mm-mi')))) AND
        ( (DCLTN.LIC_TYPE = nvl(records_exist.p_lic_type,DCLTN.LIC_TYPE) AND
        DCLTN.LIC_NBR = nvl(records_exist.p_lic_nbr,DCLTN.LIC_NBR) ) ) AND
        not exists ( SELECT 1 FROM VSSL_CNTNR_INSPCTS VI2 WHERE
        VI2.PORT_CD =VCI.PORT_CD AND
        VI2.MFST_TYPE =VCI.MFST_TYPE AND
        VI2.MFST_NBR =VCI.MFST_NBR AND
        VI2.MFST_DT =VCI.MFST_DT AND
        VI2.CNTNR_SEQ =VCI.CNTNR_SEQ and
        VI2.INSPCT_ACTN_CD not in(0, 5 ) ) and
        VCI.PORT_CD = SDI.MFST_PORT_CD AND
        VCI.MFST_TYPE = SDI.MFST_TYPE AND
        VCI.MFST_NBR = SDI.MFST_NBR AND
        VCI.MFST_DT = SDI.MFST_DT AND
        VCI.PORT_CD = VCNTS.PORT_CD AND
        VCI.MFST_TYPE = VCNTS.MFST_TYPE AND
        VCI.MFST_NBR = VCNTS.MFST_NBR AND
        VCI.MFST_DT = VCNTS.MFST_DT AND
        VCI.CNTNR_SEQ = VCNTS.CNTNR_SEQ AND
        SDI.MFST_PORT_CD = VBI.PORT_CD AND
        SDI.MFST_TYPE = VBI.MFST_TYPE AND
        SDI.MFST_DT = VBI.MFST_DT AND
        SDI.MFST_NBR = VBI.MFST_NBR AND
        SDI.BL_SEQ = VBI.BL_SEQ AND
        SDI.ITEM_SEQ = VBI.ITEM_SEQ AND
        VBI.PORT_CD = VCNTS.PORT_CD AND
        VBI.MFST_TYPE = VCNTS.MFST_TYPE AND
        VBI.MFST_NBR = VCNTS.MFST_NBR AND
        VBI.MFST_DT = VCNTS.MFST_DT AND
        VBI.CNTNR_SEQ = VCNTS.CNTNR_SEQ AND
        SDI.PORT_CD = SDO.PORT_CD AND
        SDI.SHPG_AGNT_NBR = SDO.SHPG_AGNT_NBR AND
        SDI.DO_NBR = SDO.DO_NBR AND
        SDI.DO_ISS_DT = SDO.DO_ISS_DT AND
        SDO.PORT_CD = DCLTN.PORT_CD AND
        SDO.DCLTN_ISN = DCLTN.DCLTN_ISN
        UNION
        SELECT 1
        FROM vssl_bls vb, vssl_bl_items vbi, vssl_cntnrs vc, vssl_cntnr_inspcts vci, DECLARATIONS DCLTN
        WHERE
        ((records_exist.p_dcltn_type = 2 AND DCLTN.DCLTN_TYPE_CD NOT IN (1,2)) OR (records_exist.p_dcltn_type IS NULL)) AND
        (DCLTN.DCLTN_ISN =nvl(records_exist.p_dcltn_isn,DCLTN.DCLTN_ISN) ) AND
        VCI.INSPCT_ACTN_CD in (0,5) AND
        (((to_char(VCI.INSPCT_ACTN_DATE,'rrrr-mm-mi') >=
        nvl(to_char(records_exist.p_start_dt,'rrrr-mm-mi'),to_char(VCI.INSPCT_ACTN_DATE,'rrrr-mm-mi'))) AND
        to_char(VCI.INSPCT_ACTN_DATE,'rrrr-mm-mi') <=
        nvl(to_char(records_exist.p_end_dt,'rrrr-mm-mi'),to_char(VCI.INSPCT_ACTN_DATE,'rrrr-mm-mi')))) AND
        ( (DCLTN.LIC_TYPE = nvl(records_exist.p_lic_type,DCLTN.LIC_TYPE) AND
        DCLTN.LIC_NBR = nvl(records_exist.p_lic_nbr,DCLTN.LIC_NBR) ) ) AND
        not exists ( SELECT 1 FROM VSSL_CNTNR_INSPCTS VI2 WHERE
        VI2.PORT_CD =VCI.PORT_CD AND
        VI2.MFST_TYPE =VCI.MFST_TYPE AND
        VI2.MFST_NBR =VCI.MFST_NBR AND
        VI2.MFST_DT =VCI.MFST_DT AND
        VI2.CNTNR_SEQ =VCI.CNTNR_SEQ and
        VI2.INSPCT_ACTN_CD not in(0, 5 ) ) AND ((vb.port_cd = vbi.port_cd) AND (vb.mfst_type = vbi.mfst_type) AND (vb.mfst_nbr = vbi.mfst_nbr) AND (vb.mfst_dt = vbi.mfst_dt) AND (vb.bl_seq = vbi.bl_seq) AND (vc.port_cd = vbi.port_cd) AND (vc.mfst_type = vbi.mfst_type) AND (vc.mfst_nbr = vbi.mfst_nbr) AND (vc.mfst_dt = vbi.mfst_dt) AND (vc.cntnr_seq = vbi.cntnr_seq) AND (vc.port_cd = vci.port_cd) AND (vc.mfst_type = vci.mfst_type) AND (vc.mfst_nbr = vci.mfst_nbr) AND (vc.mfst_dt = vci.mfst_dt) AND (vc.cntnr_seq = vci.cntnr_seq) ) AND (dcltn.port_cd = vb.port_cd) AND (dcltn.dcltn_isn = vb.dcltn_isn) AND
        VCI.INSPCT_ACTN_SEQ =
        (SELECT MAX(vi2.INSPCT_ACTN_SEQ) FROM VSSL_CNTNR_INSPCTS VI2 WHERE
        VI2.PORT_CD =VCI.PORT_CD AND
        VI2.MFST_TYPE =VCI.MFST_TYPE AND
        VI2.MFST_NBR =VCI.MFST_NBR AND
        VI2.MFST_DT =VCI.MFST_DT AND
        VI2.CNTNR_SEQ =VCI.CNTNR_SEQ) );
        RETURN v_count > 0;
    END records_exist;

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

    -- Source: DCLTN_NBR.WHEN-VALIDATE-ITEM (see the spec, D6)
    FUNCTION DCLTN_NBR_VALIDATION (P_DCLTN_NBR    IN VARCHAR2,
                                   P_DCLTN_TYPE   IN VARCHAR2,
                                   P_DCLTN_ISN    IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_nbr   VARCHAR2(100) := page_value(P_DCLTN_NBR);
        v_type  VARCHAR2(10)  := page_value(P_DCLTN_TYPE);
        v_isn   VARCHAR2(100) := page_value(P_DCLTN_ISN);
        v_count NUMBER;
    BEGIN
        IF v_nbr IS NULL THEN
            RETURN NULL;
        END IF;
        IF v_isn IS NOT NULL AND declaration_count(v_nbr, v_type, v_isn) = 1 THEN
            RETURN NULL;   -- the declaration picked in the Popup LOV
        END IF;
        v_count := declaration_count(v_nbr, v_type, NULL);
        IF v_count = 0 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(1, 120);
        END IF;
        RETURN c_msg_many;   -- one or several: the declaration (ISN) comes from the list only
    END DCLTN_NBR_VALIDATION;

    -- Source: P_LIC_NBR.WHEN-VALIDATE-ITEM (see the spec, D9)
    FUNCTION LIC_NBR_VALIDATION (P_PORT_CD        IN VARCHAR2,
                                 P_LIC_TYPE       IN VARCHAR2,
                                 P_LIC_NBR        IN VARCHAR2,
                                 P_CURR_PORT_CD   IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_port_cd  VARCHAR2(100) := NVL(page_value(P_PORT_CD), page_value(P_CURR_PORT_CD));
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
         WHERE bm.port_cd = CASE LIC_NBR_VALIDATION.v_lic_type WHEN c_lic_local THEN LIC_NBR_VALIDATION.v_port_cd
                                                                WHEN c_lic_general THEN c_all_ports END
           AND bm.lic_type = LIC_NBR_VALIDATION.v_lic_type
           AND bm.lic_nbr = LIC_NBR_VALIDATION.v_lic_nbr;
        IF v_count = 0 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(25, 20);
        END IF;
        RETURN NULL;
    END LIC_NBR_VALIDATION;

    -- =========================================================================
    -- BLOCK TOOLBAR
    -- =========================================================================

    -- Source: PU CHECK_VAL (see the spec, D2 / D6 / D7)
    PROCEDURE PRINT_CHECK_VAL (P_PORT_CD        IN  VARCHAR2,
                               P_START_DT       IN  VARCHAR2,
                               P_END_DT         IN  VARCHAR2,
                               P_DCLTN_NBR      IN  VARCHAR2,
                               P_DCLTN_ISN      IN  VARCHAR2,
                               P_DCLTN_TYPE     IN  VARCHAR2,
                               P_LIC_TYPE       IN  VARCHAR2,
                               P_LIC_NBR        IN  VARCHAR2,
                               P_REPORT_TYPE    IN  VARCHAR2,
                               P_REPORT_NO      IN  VARCHAR2,
                               P_CURR_PORT_CD   IN  VARCHAR2,
                               P_REPORT_URL     OUT VARCHAR2)
    IS
        v_dcltn_isn    VARCHAR2(100) := page_value(P_DCLTN_ISN);
        v_dcltn_type   VARCHAR2(10)  := NVL(page_value(P_DCLTN_TYPE), c_import);
        v_report_type  VARCHAR2(10)  := NVL(page_value(P_REPORT_TYPE), '1');
        v_lic_type     VARCHAR2(100) := page_value(P_LIC_TYPE);
        v_lic_nbr      VARCHAR2(100) := page_value(P_LIC_NBR);
        v_start_dt     DATE := page_date(P_START_DT);
        v_end_dt       DATE := page_date(P_END_DT);
    BEGIN
        IF v_start_dt IS NOT NULL AND v_end_dt IS NOT NULL AND v_end_dt < v_start_dt THEN
            FORMS_APX.DISPLAY_ARABIC_ERROR(1, 50);   -- spec D7 (Forms: RAISE FORM_TRIGGER_FAILURE, no text)
        END IF;
        IF page_value(P_DCLTN_NBR) IS NULL THEN
            v_dcltn_isn := NULL;
        ELSE
            FORMS_APX.CHECK_ERROR(DCLTN_NBR_VALIDATION(P_DCLTN_NBR, v_dcltn_type, v_dcltn_isn));
        END IF;
        IF v_lic_type IS NULL THEN
            v_lic_nbr := NULL;   -- P_LIC_NBR.WHEN-VALIDATE-ITEM: no type -> no number
        END IF;
        FORMS_APX.CHECK_ERROR(LIC_NBR_VALIDATION(P_PORT_CD, v_lic_type, v_lic_nbr, P_CURR_PORT_CD));
        IF NOT records_exist(v_dcltn_type, v_dcltn_isn, v_start_dt, v_end_dt, v_lic_type, v_lic_nbr) THEN
            FORMS_APX.CHECK_ERROR(c_msg_no_records);
        END IF;
        P_REPORT_URL := PRINT_SPSS8958_ARD(p_report_type  => v_report_type,
                                           p_curr_port_cd => page_value(P_PORT_CD),
                                           p_start_dt     => TO_CHAR(v_start_dt, c_ard_date_format),
                                           p_end_dt       => TO_CHAR(v_end_dt, c_ard_date_format),
                                           p_dcltn_isn    => v_dcltn_isn,
                                           p_lic_type     => v_lic_type,
                                           p_lic_nbr      => v_lic_nbr,
                                           p_dcltn_type   => v_dcltn_type,
                                           p_module_name  => CASE WHEN v_report_type = c_statistics
                                                                  THEN c_title_statistics ELSE c_title_detailed END,
                                           p_report_no    => P_REPORT_NO);
    END PRINT_CHECK_VAL;

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================

    -- Source: REP.Run_Product(REPORTS, V_REPORT_FILE, SYNCHRONOUS, RUNTIME, FILESYSTEM, pl_id, NULL) - see the spec
    FUNCTION PRINT_SPSS8958_ARD (p_report_type    IN VARCHAR2,
                                 p_curr_port_cd   IN VARCHAR2,
                                 p_start_dt       IN VARCHAR2,
                                 p_end_dt         IN VARCHAR2,
                                 p_dcltn_isn      IN VARCHAR2,
                                 p_lic_type       IN VARCHAR2,
                                 p_lic_nbr        IN VARCHAR2,
                                 p_dcltn_type     IN VARCHAR2,
                                 p_module_name    IN VARCHAR2,
                                 p_report_no      IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_url    VARCHAR2(4000) := FORMS_APX.MODULE_PARAMETER('ARD_URL', c_settings_object, c_all_ports, NULL);
        v_dsname VARCHAR2(200)  := FORMS_APX.MODULE_PARAMETER('ARD_DSNAME', c_settings_object, c_all_ports, NULL);
        v_link   VARCHAR2(4000);
    BEGIN
        IF v_url IS NULL THEN
            FORMS_APX.CHECK_ERROR(c_msg_ard_setting || 'ARD_URL');
        END IF;
        IF v_dsname IS NULL THEN
            FORMS_APX.CHECK_ERROR(c_msg_ard_setting || 'ARD_DSNAME');
        END IF;
        v_link := v_url || CASE WHEN INSTR(v_url, '?') > 0 THEN CHR(38) ELSE '?' END
                  || 'func_name=' || CASE WHEN p_report_type = c_statistics THEN c_ard_statistics ELSE c_ard_detailed END
                  || ard_parameter(1, p_curr_port_cd)
                  || ard_parameter(2, p_start_dt)
                  || ard_parameter(3, p_end_dt)
                  || ard_parameter(4, p_dcltn_isn)
                  || ard_parameter(5, p_lic_type)
                  || ard_parameter(6, p_lic_nbr);
        IF p_report_type = c_statistics THEN   -- SPSS8961.rdf has no P_DCLTN_TYPE
            v_link := v_link || ard_parameter(7, p_module_name) || ard_parameter(8, p_report_no);
        ELSE
            v_link := v_link || ard_parameter(7, p_dcltn_type) || ard_parameter(8, p_module_name)
                      || ard_parameter(9, p_report_no);
        END IF;
        RETURN v_link || CHR(38) || 'DsName=' || UTL_URL.ESCAPE(v_dsname, TRUE, 'UTF-8');
    END PRINT_SPSS8958_ARD;

END SPSS8958;
/
SHOW ERRORS
