-- =============================================================================
-- Package body: SPSS8424   (matches spss8424_spec.sql - f345 standard)
-- Source form : SPSS8424.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-12-15   (see the spec history)
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK, no V('...'),
--        parameters named after their binds without I_ / IO_ / O_; inside SQL every parameter is qualified with its
--        member name; identifiers <= 30 bytes. Common helpers: FORMS_APX.
-- Layout: PRIVATE HELPERS -> VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS -> BLOCK TOOLBAR -> PROGRAM UNITS.
-- Status: NOT COMPILED. The report: SPSS8424_ARD (plsql/SPSS8424).
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8424
AS
    c_all_ports        CONSTANT VARCHAR2(2)  := '99';         -- P_CURR_PORT_CD 99 = head office (all ports)
    -- ARD server settings in SC_PORT_SETTING (user decision 2026-11-25): SYSOBJ_ID 999, PORT_CD 99
    c_settings_object  CONSTANT VARCHAR2(10) := '999';
    c_msg_ard_setting  CONSTANT VARCHAR2(200) := 'إعداد خادم التقارير غير موجود في SC_PORT_SETTING (SYSOBJ_ID 999، PORT_CD 99): ';
    c_ard_function     CONSTANT VARCHAR2(60) := 'LIB_APX_USR.SPSS8424_ARD.ARD_SPSS8424';
    c_ard_date_format  CONSTANT VARCHAR2(20) := 'YYYY-MM-MI';  -- Hijri date text read by SPSS8424_ARD

    -- Forms texts (PU CHECK_VAL; port texts as the other SPSS84xx report pages)
    c_msg_voyage       CONSTANT VARCHAR2(100) := 'أدخل رقم الرحلة';
    c_msg_voyage_date  CONSTANT VARCHAR2(100) := 'أدخل تاريخ الرحلة';
    c_msg_manifest     CONSTANT VARCHAR2(100) := 'أدخل رقم مانفيست القطار';
    c_msg_manifest_dt  CONSTANT VARCHAR2(100) := 'أدخل تاريخ مانفيست القطار';
    c_msg_bl           CONSTANT VARCHAR2(100) := ' يجب إدخال مسلسل البوليصة ';
    c_msg_port         CONSTANT VARCHAR2(100) := ' يجب إدخال الجمرك ';
    c_msg_port_code    CONSTANT VARCHAR2(100) := 'رمز الجمرك غير صحيح';
    c_msg_no_rows      CONSTANT VARCHAR2(100) := 'لا يوجد سجلات تحقق المطلوب';

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================

    -- a value of the page (LOV return / item): trimmed text, never TO_NUMBER - a LOV may return characters
    -- (user rule 2026-12-10); a NUMBER column compared with it converts the text side only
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

    -- the source port: the page item at head office, the user port elsewhere (item hidden - review D2)
    FUNCTION source_port (p_port_cd IN VARCHAR2, p_curr_port_cd IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        RETURN CASE WHEN PORT_IS_VISIBLE(P_CURR_PORT_CD => p_curr_port_cd)
                    THEN page_value(p_port_cd)
                    ELSE page_value(p_curr_port_cd) END;
    END source_port;

    -- Source: PU CHECK_VAL, the count before REP.Run_Product. Same FROM / WHERE as the report query
    --         CG$Q_VSSL_BL_ITEMS (SPSS8424_ARD) so the count and the report agree (review D3). Dates compared by the
    --         Hijri day (TO_CHAR MI-MM-RRRR in Forms); BL_SEQ compared as text (typed value allowed).
    FUNCTION bl_count (p_port_cd      IN VARCHAR2,
                       p_vyg_nbr      IN VARCHAR2,
                       p_vyg_dt       IN DATE,
                       p_vyg_mfst_nbr IN VARCHAR2,
                       p_vyg_mfst_dt  IN DATE,
                       p_bl_seq       IN VARCHAR2)
       RETURN NUMBER
    IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(1)
          INTO v_count
          FROM dual
         WHERE EXISTS (SELECT 1
                         FROM shpmts_trnfr_letrs stl, shpmts_trnfr_items sti, shpmts_trnfr_mfsts stm,
                              sd_ports sdp, sd_ports l_sdp, shpg_agnts l_shag, ships l_shp, vssl_mfsts vm,
                              countries l_ctry, foriegn_ports l_fp, vssl_bls vb, pkg_types l_pt, vssl_bl_items vbi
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
                          AND stl.srce_port_cd = bl_count.p_port_cd
                          AND stl.vyg_nbr = bl_count.p_vyg_nbr
                          AND TO_CHAR(stl.vyg_dt, c_ard_date_format) = TO_CHAR(bl_count.p_vyg_dt, c_ard_date_format)
                          AND stm.vyg_mfst_nbr = bl_count.p_vyg_mfst_nbr
                          AND TO_CHAR(stm.vyg_mfst_dt, c_ard_date_format) = TO_CHAR(bl_count.p_vyg_mfst_dt, c_ard_date_format)
                          AND stl.srce_port_cd = l_sdp.port_cd
                          AND stl.dest_port_cd = sdp.port_cd
                          AND TO_CHAR(vb.bl_seq) = bl_count.p_bl_seq
                          AND vbi.pkg_type_cd = l_pt.pkg_type_cd
                          AND vbi.port_cd = vb.port_cd
                          AND vbi.mfst_type = vb.mfst_type
                          AND vbi.mfst_nbr = vb.mfst_nbr
                          AND vbi.mfst_dt = vb.mfst_dt
                          AND vbi.bl_seq = vb.bl_seq
                          AND vb.ctry_cd = l_fp.ctry_cd
                          AND vb.frgn_port_cd = l_fp.port_cd
                          AND vb.frgn_port_type_cd = l_fp.port_type_cd
                          AND l_fp.ctry_cd = l_ctry.ctry_cd
                          AND vb.port_cd = vm.port_cd
                          AND vb.mfst_type = vm.mfst_type
                          AND vb.mfst_nbr = vm.mfst_nbr
                          AND vb.mfst_dt = vm.mfst_dt
                          AND vm.port_cd = l_shp.port_cd
                          AND vm.ship_cd = l_shp.ship_cd
                          AND vm.shpg_agnt_nbr = l_shag.shpg_agnt_nbr);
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
        P_PORT_CD := v_curr_port_cd;   -- hidden; Forms: NVL(:P_PORT_CD, P_CURR_PORT_CD2) - review D2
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

    -- Source: CALLING_PARAMETERS.P_BL_SEQ.WHEN-VALIDATE-ITEM (see the spec)
    PROCEDURE P_BL_SEQ_VALIDATION (P_PORT_CD        IN  VARCHAR2,
                                   P_VSSL_MFST_NBR  IN  VARCHAR2,
                                   P_VSSL_MFST_DT   IN  VARCHAR2,
                                   P_BL_SEQ         IN  VARCHAR2,
                                   P_OWNER_NBR      OUT VARCHAR2,
                                   P_OWNER_NAME     OUT VARCHAR2,
                                   P_OWNER_ADDRESS  OUT VARCHAR2,
                                   P_CURR_PORT_CD   IN  VARCHAR2)
    IS
        v_port_cd   VARCHAR2(100) := source_port(P_PORT_CD, P_CURR_PORT_CD);
        v_mfst_nbr  VARCHAR2(100) := page_value(P_VSSL_MFST_NBR);
        v_bl_seq    VARCHAR2(100) := page_value(P_BL_SEQ);
        v_mfst_dt   DATE;
    BEGIN
        P_OWNER_NBR     := NULL;
        P_OWNER_NAME    := NULL;
        P_OWNER_ADDRESS := NULL;
        IF v_bl_seq IS NULL OR v_mfst_nbr IS NULL OR TRIM(P_VSSL_MFST_DT) IS NULL THEN
            RETURN;
        END IF;
        v_mfst_dt := FORMS_APX.HIJRI_TEXT_TO_DATE(P_VSSL_MFST_DT);
        SELECT bo.owner_nbr, DECODE(bo.owner_name, NULL, bo.owner_eng_name, bo.owner_name), bo.owner_adrs
          INTO P_BL_SEQ_VALIDATION.P_OWNER_NBR, P_BL_SEQ_VALIDATION.P_OWNER_NAME, P_BL_SEQ_VALIDATION.P_OWNER_ADDRESS
          FROM bl_owners bo, vssl_bls vb
         WHERE vb.port_cd = v_port_cd
           AND vb.mfst_type = 1
           AND vb.mfst_nbr = v_mfst_nbr
           AND vb.mfst_dt = v_mfst_dt
           AND TO_CHAR(vb.bl_seq) = v_bl_seq
           AND vb.port_cd = bo.port_cd
           AND vb.mfst_type = bo.mfst_type
           AND vb.mfst_nbr = bo.mfst_nbr
           AND vb.mfst_dt = bo.mfst_dt
           AND vb.owner_nbr = bo.owner_nbr;
    EXCEPTION
        WHEN OTHERS THEN   -- Forms: EXCEPTION WHEN OTHERS THEN NULL (the owner items stay empty)
            P_OWNER_NBR     := NULL;
            P_OWNER_NAME    := NULL;
            P_OWNER_ADDRESS := NULL;
    END P_BL_SEQ_VALIDATION;

    -- =========================================================================
    -- BLOCK TOOLBAR
    -- =========================================================================

    -- Source: PU CHECK_VAL / PRINT_CHECK_VAL (see the spec, D1)
    PROCEDURE PRINT_CHECK_VAL (P_PORT_CD        IN  VARCHAR2,
                               P_VYG_NBR        IN  VARCHAR2,
                               P_VYG_DT         IN  VARCHAR2,
                               P_VYG_MFST_NBR   IN  VARCHAR2,
                               P_START_DT       IN  VARCHAR2,
                               P_BL_SEQ         IN  VARCHAR2,
                               P_OWNER_ADDRESS  IN  VARCHAR2,
                               P_REPORT_NO      IN  VARCHAR2,
                               P_HERO_TITLE     IN  VARCHAR2,
                               P_CURR_PORT_CD   IN  VARCHAR2,
                               P_REPORT_URL     OUT VARCHAR2)
    IS
        v_port_cd      VARCHAR2(100) := source_port(P_PORT_CD, P_CURR_PORT_CD);
        v_vyg_nbr      VARCHAR2(100) := page_value(P_VYG_NBR);
        v_vyg_mfst_nbr VARCHAR2(100) := page_value(P_VYG_MFST_NBR);
        v_bl_seq       VARCHAR2(100) := page_value(P_BL_SEQ);
        v_vyg_dt       DATE;
        v_vyg_mfst_dt  DATE;
    BEGIN
        -- Forms order: voyage, voyage date, manifest, manifest date, BL; then the port (head office)
        IF v_vyg_nbr IS NULL THEN
            FORMS_APX.CHECK_ERROR(c_msg_voyage);
        END IF;
        IF TRIM(P_VYG_DT) IS NULL THEN
            FORMS_APX.CHECK_ERROR(c_msg_voyage_date);
        END IF;
        IF v_vyg_mfst_nbr IS NULL THEN
            FORMS_APX.CHECK_ERROR(c_msg_manifest);
        END IF;
        IF TRIM(P_START_DT) IS NULL THEN
            FORMS_APX.CHECK_ERROR(c_msg_manifest_dt);
        END IF;
        IF v_bl_seq IS NULL THEN
            FORMS_APX.CHECK_ERROR(c_msg_bl);
        END IF;
        IF v_port_cd IS NULL THEN
            FORMS_APX.CHECK_ERROR(c_msg_port);
        END IF;
        FORMS_APX.CHECK_ERROR(P_PORT_CD_VALIDATION(P_PORT_CD => v_port_cd));
        v_vyg_dt      := page_date(P_VYG_DT);
        v_vyg_mfst_dt := page_date(P_START_DT);
        IF bl_count(v_port_cd, v_vyg_nbr, v_vyg_dt, v_vyg_mfst_nbr, v_vyg_mfst_dt, v_bl_seq) = 0 THEN
            FORMS_APX.CHECK_ERROR(c_msg_no_rows);
        END IF;
        P_REPORT_URL := PRINT_SPSS8424_ARD(p_curr_port_cd  => page_value(P_CURR_PORT_CD),
                                           p_curr_port_cd2 => v_port_cd,
                                           p_vyg_nbr       => v_vyg_nbr,
                                           p_vyg_dt        => TO_CHAR(v_vyg_dt, c_ard_date_format),
                                           p_vyg_mfst_nbr  => v_vyg_mfst_nbr,
                                           p_vyg_mfst_dt   => TO_CHAR(v_vyg_mfst_dt, c_ard_date_format),
                                           p_bl_seq        => v_bl_seq,
                                           p_owner_address => P_OWNER_ADDRESS,
                                           p_module_name   => P_HERO_TITLE,
                                           p_report_no     => P_REPORT_NO);
    END PRINT_CHECK_VAL;

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================

    -- Source: REP.Run_Product(REPORTS, V_REPORT_FILE, SYNCHRONOUS, RUNTIME, FILESYSTEM, pl_id, NULL) - see the spec
    FUNCTION PRINT_SPSS8424_ARD (p_curr_port_cd   IN VARCHAR2,
                                 p_curr_port_cd2  IN VARCHAR2,
                                 p_vyg_nbr        IN VARCHAR2,
                                 p_vyg_dt         IN VARCHAR2,
                                 p_vyg_mfst_nbr   IN VARCHAR2,
                                 p_vyg_mfst_dt    IN VARCHAR2,
                                 p_bl_seq         IN VARCHAR2,
                                 p_owner_address  IN VARCHAR2,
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
               || ard_parameter(2, p_curr_port_cd2)
               || ard_parameter(3, p_vyg_nbr)
               || ard_parameter(4, p_vyg_dt)
               || ard_parameter(5, p_vyg_mfst_nbr)
               || ard_parameter(6, p_vyg_mfst_dt)
               || ard_parameter(7, p_bl_seq)
               || ard_parameter(8, p_owner_address)
               || ard_parameter(9, p_module_name)
               || ard_parameter(10, p_report_no)
               || CHR(38) || 'DsName=' || UTL_URL.ESCAPE(v_dsname, TRUE, 'UTF-8');
    END PRINT_SPSS8424_ARD;

END SPSS8424;
/
SHOW ERRORS
