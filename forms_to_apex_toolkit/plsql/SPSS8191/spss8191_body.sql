-- =============================================================================
-- Package body: SPSS8191   (matches spss8191_spec.sql - f345 standard)
-- Source form : SPSS8191.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-12-09   (see the spec history)
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK, no V('...'),
--        parameters named after their binds without I_ / IO_ / O_; inside SQL every parameter is qualified with its
--        member name; identifiers <= 30 bytes. Common helpers: FORMS_APX.
-- Layout: PRIVATE HELPERS -> VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS -> BLOCK TOOLBAR -> PROGRAM UNITS.
-- Status: NOT COMPILED. The report: SPSS8191_ARD (plsql/SPSS8191).
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8191
AS
    c_all_ports        CONSTANT VARCHAR2(2)  := '99';         -- P_CURR_PORT_CD 99 = head office (all ports)
    -- ARD server settings in SC_PORT_SETTING (user decision 2026-11-25): SYSOBJ_ID 999, PORT_CD 99
    c_settings_object  CONSTANT VARCHAR2(10) := '999';
    c_msg_ard_setting  CONSTANT VARCHAR2(200) := 'إعداد خادم التقارير غير موجود في SC_PORT_SETTING (SYSOBJ_ID 999، PORT_CD 99): ';
    c_ard_function     CONSTANT VARCHAR2(60) := 'LIB_APX_USR.SPSS8191_ARD.ARD_SPSS8191';
    c_ard_date_format  CONSTANT VARCHAR2(20) := 'YYYY-MM-MI';  -- date text read by SPSS8191_ARD
    c_number_pattern   CONSTANT VARCHAR2(20) := '^[0-9]+$';
    c_mfst_type        CONSTANT NUMBER       := 1;            -- VB.MFST_TYPE = 1 in PU CHECK_VAL and the RDF (spec D4)

    -- Forms texts (PU CHECK_VAL; port / type texts as the other SPSS81xx report pages - spec D5)
    c_msg_port         CONSTANT VARCHAR2(100) := 'يجب اختيار الجمرك ';
    c_msg_port_code    CONSTANT VARCHAR2(100) := 'رمز الجمرك غير صحيح';
    c_msg_mfst_type    CONSTANT VARCHAR2(100) := 'يجب اختيار نوع المنفست من القائمة ';
    c_msg_mfst_dt      CONSTANT VARCHAR2(100) := ' يجب إدخال رقم وتاريخ المانفيست ';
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

    -- Source: PU CHECK_VAL, the count before REP.Run_Product (the joins of the report query CG$Q_DLVRD_ITEMS, type 1
    --         fixed as in the form and the RDF - spec D4)
    FUNCTION bl_item_count (p_port_cd   IN VARCHAR2,
                            p_mfst_nbr  IN VARCHAR2,
                            p_mfst_dt   IN DATE)
       RETURN NUMBER
    IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(1)
          INTO v_count
          FROM dual
         WHERE EXISTS (SELECT vb.mfst_nbr
                         FROM cg_ref_codes cg12, cg_ref_codes cg1, cg_ref_codes cg, countries l_ctry,
                              foriegn_ports l_fp, bl_owners bo, ships l_shp, shpg_agnts l_shag, vssl_mfsts vm,
                              vssl_bls vb, cntnr_types l_cntt, vssl_cntnrs vc, vssl_bl_items vbi, declarations dcl,
                              dcltn_status dcs, sea_dlvy_items sdi, sea_dlvy_orders sdo
                        WHERE vbi.port_cd = sdi.port_cd (+)
                          AND vbi.mfst_type = sdi.mfst_type (+)
                          AND vbi.mfst_nbr = sdi.mfst_nbr (+)
                          AND vbi.mfst_dt = sdi.mfst_dt (+)
                          AND vbi.bl_seq = sdi.bl_seq (+)
                          AND vbi.item_seq = sdi.item_seq (+)
                          AND sdi.port_cd = sdo.port_cd (+)
                          AND sdi.shpg_agnt_nbr = sdo.shpg_agnt_nbr (+)
                          AND sdi.do_nbr = sdo.do_nbr (+)
                          AND sdi.do_iss_dt = sdo.do_iss_dt (+)
                          AND sdo.port_cd = dcl.port_cd (+)
                          AND sdo.dcltn_isn = dcl.dcltn_isn (+)
                          AND dcl.dcltn_type_cd = dcs.dcltn_type_cd (+)
                          AND dcl.dcltn_sta_cd = dcs.dcltn_sta_cd (+)
                          AND vb.port_cd = bl_item_count.p_port_cd
                          AND vb.mfst_nbr = bl_item_count.p_mfst_nbr
                          AND TO_CHAR(vb.mfst_dt, c_ard_date_format) = TO_CHAR(bl_item_count.p_mfst_dt, c_ard_date_format)
                          AND vb.mfst_type = c_mfst_type
                          AND vb.port_cd = vbi.port_cd
                          AND vb.mfst_type = vbi.mfst_type
                          AND vb.mfst_nbr = vbi.mfst_nbr
                          AND vb.mfst_dt = vbi.mfst_dt
                          AND vb.bl_seq = vbi.bl_seq
                          AND vb.port_cd = vm.port_cd
                          AND vb.mfst_type = vm.mfst_type
                          AND vb.mfst_nbr = vm.mfst_nbr
                          AND vb.mfst_dt = vm.mfst_dt
                          AND vb.port_cd = bo.port_cd (+)
                          AND vb.mfst_type = bo.mfst_type (+)
                          AND vb.mfst_nbr = bo.mfst_nbr (+)
                          AND vb.mfst_dt = bo.mfst_dt (+)
                          AND vb.owner_nbr = bo.owner_nbr (+)
                          AND vb.ctry_cd = l_fp.ctry_cd
                          AND vb.frgn_port_cd = l_fp.port_cd
                          AND vb.frgn_port_type_cd = l_fp.port_type_cd
                          AND vbi.port_cd = vc.port_cd (+)
                          AND vbi.mfst_type = vc.mfst_type (+)
                          AND vbi.mfst_nbr = vc.mfst_nbr (+)
                          AND vbi.mfst_dt = vc.mfst_dt (+)
                          AND vbi.cntnr_seq = vc.cntnr_seq (+)
                          AND vc.cntnr_type_cd = l_cntt.cntnr_type_cd (+)
                          AND vm.shpg_agnt_nbr = l_shag.shpg_agnt_nbr
                          AND vm.port_cd = l_shp.port_cd
                          AND vm.ship_cd = l_shp.ship_cd
                          AND l_fp.ctry_cd = l_ctry.ctry_cd
                          AND cg.rv_domain (+) = 'STRG_LOC'
                          AND cg.rv_low_value (+) = vbi.strg_loc_cd
                          AND cg1.rv_domain (+) = 'SHPMT_TYPE'
                          AND cg1.rv_low_value (+) = vb.shpmt_type_cd
                          AND cg12.rv_domain = 'BL_STAGES'
                          AND cg12.rv_low_value = vb.bl_stg_cd);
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
        IF NOT PORT_IS_VISIBLE(P_CURR_PORT_CD => P_CURR_PORT_CD) THEN
            P_PORT_CD := TO_CHAR(v_curr_port_cd);   -- hidden; Forms: NVL(:P_PORT_CD, P_CURR_PORT_CD) in PU CHECK_VAL
        END IF;
        -- SPSS8191 reads the user port name always (also at head office, unlike SPSS8150)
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
                               P_MFST_TYPE      IN  VARCHAR2,
                               P_MFST_NBR       IN  VARCHAR2,
                               P_START_DT       IN  VARCHAR2,
                               P_REPORT_NO      IN  VARCHAR2,
                               P_HERO_TITLE     IN  VARCHAR2,
                               P_CURR_PORT_CD   IN  VARCHAR2,
                               P_REPORT_URL     OUT VARCHAR2)
    IS
        -- P_CURR_PORT_CD := NVL(:P_PORT_CD, :PARAMETER.P_CURR_PORT_CD); outside head office the port is hidden
        v_port_cd   VARCHAR2(100) := CASE WHEN PORT_IS_VISIBLE(P_CURR_PORT_CD => P_CURR_PORT_CD)
                                   THEN page_value(P_PORT_CD)
                                   ELSE page_value(P_CURR_PORT_CD) END;
        v_start_dt  DATE;
    BEGIN
        IF P_START_DT IS NULL OR page_value(P_MFST_NBR) IS NULL THEN
            FORMS_APX.CHECK_ERROR(c_msg_mfst_dt);
        END IF;
        -- head office: Forms counted with port 99 (no rows) when P_PORT_CD was empty; the page asks for it (spec D3)
        IF v_port_cd IS NULL THEN
            FORMS_APX.CHECK_ERROR(c_msg_port);
        END IF;
        FORMS_APX.CHECK_ERROR(P_PORT_CD_VALIDATION(P_PORT_CD => TO_CHAR(v_port_cd)));
        IF page_value(P_MFST_TYPE) IS NULL THEN
            FORMS_APX.CHECK_ERROR(c_msg_mfst_type);
        END IF;
        v_start_dt := page_date(P_START_DT);
        IF bl_item_count(v_port_cd, page_value(P_MFST_NBR), v_start_dt) = 0 THEN
            FORMS_APX.CHECK_ERROR(c_msg_no_rows);
        END IF;
        P_REPORT_URL := PRINT_SPSS8191_ARD(p_curr_port_cd => TO_CHAR(v_port_cd),
                                           p_mfst_nbr     => page_value(P_MFST_NBR),
                                           p_mfst_dt      => TO_CHAR(v_start_dt, c_ard_date_format),
                                           p_module_name  => P_HERO_TITLE,
                                           p_report_no    => P_REPORT_NO);
    END PRINT_CHECK_VAL;

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================

    -- Source: REP.Run_Product(REPORTS, V_REPORT_FILE, SYNCHRONOUS, RUNTIME, FILESYSTEM, pl_id, NULL) - see the spec
    FUNCTION PRINT_SPSS8191_ARD (p_curr_port_cd  IN VARCHAR2,
                                 p_mfst_nbr      IN VARCHAR2,
                                 p_mfst_dt       IN VARCHAR2,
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
               || ard_parameter(2, p_mfst_nbr)
               || ard_parameter(3, p_mfst_dt)
               || ard_parameter(4, p_module_name)
               || ard_parameter(5, p_report_no)
               || CHR(38) || 'DsName=' || UTL_URL.ESCAPE(v_dsname, TRUE, 'UTF-8');
    END PRINT_SPSS8191_ARD;

END SPSS8191;
/
SHOW ERRORS
