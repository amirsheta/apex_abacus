-- =============================================================================
-- Package body: SPSS8415   (matches spss8415_spec.sql - f345 standard)
-- Source form : SPSS8415.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-12-10   (see the spec history)
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK, no V('...'),
--        parameters named after their binds without I_ / IO_ / O_; inside SQL every parameter is qualified with its
--        member name; identifiers <= 30 bytes. Common helpers: FORMS_APX.
-- Layout: PRIVATE HELPERS -> VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS -> BLOCK TOOLBAR -> PROGRAM UNITS.
-- Status: NOT COMPILED. The report: SPSS8415_ARD (plsql/SPSS8415).
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8415
AS
    c_all_ports        CONSTANT VARCHAR2(2)  := '99';         -- P_CURR_PORT_CD 99 = head office (all ports)
    -- ARD server settings in SC_PORT_SETTING (user decision 2026-11-25): SYSOBJ_ID 999, PORT_CD 99
    c_settings_object  CONSTANT VARCHAR2(10) := '999';
    c_msg_ard_setting  CONSTANT VARCHAR2(200) := 'إعداد خادم التقارير غير موجود في SC_PORT_SETTING (SYSOBJ_ID 999، PORT_CD 99): ';
    c_ard_function     CONSTANT VARCHAR2(60) := 'LIB_APX_USR.SPSS8415_ARD.ARD_SPSS8415';
    c_ard_date_format  CONSTANT VARCHAR2(20) := 'YYYY-MM-MI';  -- Hijri date text read by SPSS8415_ARD

    -- Forms texts (PU CHECK_VAL; port texts as the other SPSS81xx report pages - spec D4)
    c_msg_port         CONSTANT VARCHAR2(100) := 'يجب اختيار الجمرك ';
    c_msg_port_code    CONSTANT VARCHAR2(100) := 'رمز الجمرك غير صحيح';
    c_msg_period       CONSTANT VARCHAR2(100) := 'يجب إدخال الفترة';
    c_msg_agent        CONSTANT VARCHAR2(100) := 'رقم الوكيل خاطئ';
    c_msg_contractor   CONSTANT VARCHAR2(100) := 'رقم شركة التفريغ خاطئ';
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

    -- Source: PU CHECK_VAL, the count before REP.Run_Product: the six P_STA_CD branches of the form written as one
    --         query on the FROM / WHERE of the RDF (both UNION ALL branches, storage location NOT IN (3, 4, 5),
    --         discharge contractor, items) so count and report agree (spec D2 / D3, as SPSS8412 - user 2026-12-10).
    FUNCTION bl_count (p_port_cd     IN VARCHAR2,
                       p_sta_cd      IN VARCHAR2,
                       p_start_dt    IN DATE,
                       p_end_dt      IN DATE,
                       p_mfst_nbr    IN VARCHAR2,
                       p_mfst_dt     IN DATE,
                       p_agent_nbr   IN VARCHAR2,
                       p_contractor  IN VARCHAR2)
       RETURN NUMBER
    IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(1)
          INTO v_count
          FROM dual
         WHERE EXISTS (SELECT 1
                         FROM vssl_bls vb, vssl_mfsts vm, vssl_bl_items vbi, pkg_types pt, sea_goods_types sgt,
                              shpg_agnts sa, ships sh
                        WHERE vb.port_cd = bl_count.p_port_cd
                          AND vb.mfst_type = 1
                          AND TO_CHAR(vb.bl_unld_dt, 'RRRR-MM-MI') >= TO_CHAR(bl_count.p_start_dt, 'RRRR-MM-MI')
                          AND TO_CHAR(vb.bl_unld_dt, 'RRRR-MM-MI') <= TO_CHAR(bl_count.p_end_dt, 'RRRR-MM-MI')
                          AND vb.strg_loc_cd NOT IN (3, 4, 5)   -- as the RDF (D2; the form counted NOT IN (3, 5))
                          AND (vb.mfst_nbr = bl_count.p_mfst_nbr OR bl_count.p_mfst_nbr IS NULL)
                          AND (TO_CHAR(vb.mfst_dt, c_ard_date_format) = TO_CHAR(bl_count.p_mfst_dt, c_ard_date_format)
                               OR bl_count.p_mfst_dt IS NULL)
                          AND (vb.shpg_agnt_nbr = bl_count.p_agent_nbr OR bl_count.p_agent_nbr IS NULL)
                          AND vm.port_cd = vb.port_cd AND vm.mfst_type = vb.mfst_type
                          AND vm.mfst_nbr = vb.mfst_nbr AND vm.mfst_dt = vb.mfst_dt
                          AND vbi.port_cd = vb.port_cd AND vbi.mfst_type = vb.mfst_type AND vbi.mfst_nbr = vb.mfst_nbr
                          AND vbi.mfst_dt = vb.mfst_dt AND vbi.bl_seq = vb.bl_seq
                          AND pt.pkg_type_cd = vbi.pkg_type_cd
                          AND sgt.gds_type_cd = vbi.gds_type_cd
                          AND sa.shpg_agnt_nbr = vm.shpg_agnt_nbr
                          AND sh.port_cd = vm.port_cd AND sh.ship_cd = vm.ship_cd
                          AND (bl_count.p_contractor IS NULL
                               OR EXISTS (SELECT 1
                                            FROM mfst_pcs mp
                                           WHERE mp.port_cd = vm.port_cd AND mp.mfst_type = vm.mfst_type
                                             AND mp.mfst_nbr = vm.mfst_nbr AND mp.mfst_dt = vm.mfst_dt
                                             AND mp.port_cntrctr_cd = bl_count.p_contractor))
                          AND (   (bl_count.p_sta_cd = '1' AND vb.bl_sta_cd IN (0, 1, 4))
                               OR (bl_count.p_sta_cd = '2' AND vb.bl_sta_cd = 2)
                               OR (bl_count.p_sta_cd = '3' AND vb.bl_sta_cd IN (0, 1, 2, 4))
                               OR (bl_count.p_sta_cd = '4' AND vb.bl_sta_cd IN (0, 1))
                               OR (bl_count.p_sta_cd = '5' AND vb.bl_sta_cd = 4
                                   AND EXISTS (SELECT 1
                                                 FROM sea_dlvy_items sdi, sea_dlvy_orders sdo
                                                WHERE sdi.mfst_port_cd = vb.port_cd AND sdi.mfst_type = vb.mfst_type
                                                  AND sdi.mfst_nbr = vb.mfst_nbr AND sdi.mfst_dt = vb.mfst_dt
                                                  AND sdi.bl_seq = vb.bl_seq AND sdo.port_cd = sdi.port_cd
                                                  AND sdo.shpg_agnt_nbr = sdi.shpg_agnt_nbr AND sdo.do_nbr = sdi.do_nbr
                                                  AND sdo.do_iss_dt = sdi.do_iss_dt AND sdo.dcltn_isn IS NULL))
                               OR (bl_count.p_sta_cd = '6' AND vb.bl_sta_cd = 4
                                   AND EXISTS (SELECT 1
                                                 FROM sea_dlvy_items sdi, sea_dlvy_orders sdo, declarations dc
                                                WHERE sdi.mfst_port_cd = vb.port_cd AND sdi.mfst_type = vb.mfst_type
                                                  AND sdi.mfst_nbr = vb.mfst_nbr AND sdi.mfst_dt = vb.mfst_dt
                                                  AND sdi.bl_seq = vb.bl_seq AND sdo.port_cd = sdi.port_cd
                                                  AND sdo.shpg_agnt_nbr = sdi.shpg_agnt_nbr AND sdo.do_nbr = sdi.do_nbr
                                                  AND sdo.do_iss_dt = sdi.do_iss_dt AND sdo.port_cd = dc.port_cd
                                                  AND sdo.dcltn_isn = dc.dcltn_isn AND dc.dcltn_sta_cd <> 9)))
                          -- the two UNION ALL branches of the RDF: status 0 / 1 / 2, or status 4 with a delivery
                          -- order item whose declaration is not cancelled (NOT IN: a DO without declaration is out - D3)
                          AND (   vb.bl_sta_cd IN (0, 1, 2)
                               OR (vb.bl_sta_cd = 4
                                   AND EXISTS (SELECT 1
                                                 FROM sea_dlvy_items sdi, sea_dlvy_orders sdo
                                                WHERE sdi.mfst_port_cd = vbi.port_cd AND sdi.mfst_type = vbi.mfst_type
                                                  AND sdi.mfst_nbr = vbi.mfst_nbr AND sdi.mfst_dt = vbi.mfst_dt
                                                  AND sdi.bl_seq = vbi.bl_seq AND sdi.item_seq = vbi.item_seq
                                                  AND sdo.port_cd = sdi.port_cd AND sdo.shpg_agnt_nbr = sdi.shpg_agnt_nbr
                                                  AND sdo.do_nbr = sdi.do_nbr AND sdo.do_iss_dt = sdi.do_iss_dt
                                                  AND sdo.dcltn_isn NOT IN (SELECT d9.dcltn_isn
                                                                              FROM declarations d9
                                                                             WHERE d9.dcltn_sta_cd = 9)))));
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

    -- Source: CALLING_PARAMETERS.SHIP_AGENT_NBR.WHEN-VALIDATE-ITEM (see the spec)
    FUNCTION SHIP_AGENT_NBR_VALIDATION (P_SHIP_AGENT_NBR IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_agent VARCHAR2(100) := page_value(P_SHIP_AGENT_NBR);
        v_count NUMBER;
    BEGIN
        IF v_agent IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(*)
          INTO v_count
          FROM shpg_agnts sa
         WHERE TO_CHAR(sa.shpg_agnt_nbr) = v_agent;
        RETURN CASE WHEN v_count = 0 THEN c_msg_agent END;
    END SHIP_AGENT_NBR_VALIDATION;

    -- Source: CALLING_PARAMETERS.PORT_CNTRCTR_CD.WHEN-VALIDATE-ITEM (see the spec)
    FUNCTION PORT_CNTRCTR_CD_VALIDATION (P_PORT_CNTRCTR_CD IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_contractor VARCHAR2(100) := page_value(P_PORT_CNTRCTR_CD);
        v_count      NUMBER;
    BEGIN
        IF v_contractor IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(*)
          INTO v_count
          FROM port_contractors pc
         WHERE TO_CHAR(pc.port_cntrctr_cd) = v_contractor;
        RETURN CASE WHEN v_count = 0 THEN c_msg_contractor END;
    END PORT_CNTRCTR_CD_VALIDATION;

    -- =========================================================================
    -- BLOCK TOOLBAR
    -- =========================================================================

    -- Source: PU CHECK_VAL / PU PRINT_CHECK_VAL (see the spec, D1)
    PROCEDURE PRINT_CHECK_VAL (P_PORT_CD          IN  VARCHAR2,
                               P_STA_CD           IN  VARCHAR2,
                               P_START_DT         IN  VARCHAR2,
                               P_END_DT           IN  VARCHAR2,
                               P_MFST_NBR         IN  VARCHAR2,
                               P_MFST_DT          IN  VARCHAR2,
                               P_SHIP_AGENT_NBR   IN  VARCHAR2,
                               P_PORT_CNTRCTR_CD  IN  VARCHAR2,
                               P_REPORT_NO        IN  VARCHAR2,
                               P_HERO_TITLE       IN  VARCHAR2,
                               P_CURR_PORT_CD     IN  VARCHAR2,
                               P_REPORT_URL       OUT VARCHAR2)
    IS
        -- P_CURR_PORT_CD := NVL(:P_PORT_CD, :PARAMETER.P_CURR_PORT_CD); outside head office the port is hidden
        v_port_cd     VARCHAR2(100) := CASE WHEN PORT_IS_VISIBLE(P_CURR_PORT_CD => P_CURR_PORT_CD)
                                     THEN page_value(P_PORT_CD)
                                     ELSE page_value(P_CURR_PORT_CD) END;
        v_sta_cd      VARCHAR2(100) := NVL(page_value(P_STA_CD), '1');   -- List Item, initial 1
        v_mfst_nbr    VARCHAR2(100) := page_value(P_MFST_NBR);
        v_agent       VARCHAR2(100) := page_value(P_SHIP_AGENT_NBR);
        v_contractor  VARCHAR2(100) := page_value(P_PORT_CNTRCTR_CD);
        v_start_dt    DATE;
        v_end_dt      DATE;
        v_mfst_dt     DATE;
    BEGIN
        IF TRIM(P_START_DT) IS NULL OR TRIM(P_END_DT) IS NULL THEN
            FORMS_APX.CHECK_ERROR(c_msg_period);
        END IF;
        v_start_dt := page_date(P_START_DT);
        v_end_dt   := page_date(P_END_DT);
        -- head office: Forms counted with port 99 (no rows) when P_PORT_CD was empty; the page asks for it (spec D4)
        IF v_port_cd IS NULL THEN
            FORMS_APX.CHECK_ERROR(c_msg_port);
        END IF;
        FORMS_APX.CHECK_ERROR(P_PORT_CD_VALIDATION(P_PORT_CD => v_port_cd));
        FORMS_APX.CHECK_ERROR(SHIP_AGENT_NBR_VALIDATION(P_SHIP_AGENT_NBR => v_agent));
        FORMS_APX.CHECK_ERROR(PORT_CNTRCTR_CD_VALIDATION(P_PORT_CNTRCTR_CD => v_contractor));
        v_mfst_dt := page_date(P_MFST_DT);
        IF bl_count(v_port_cd, v_sta_cd, v_start_dt, v_end_dt, v_mfst_nbr, v_mfst_dt, v_agent, v_contractor) = 0 THEN
            FORMS_APX.CHECK_ERROR(c_msg_no_rows);
        END IF;
        P_REPORT_URL := PRINT_SPSS8415_ARD(p_curr_port_cd     => v_port_cd,
                                           p_sta_cd           => v_sta_cd,
                                           p_start_dt         => TO_CHAR(v_start_dt, c_ard_date_format),
                                           p_end_dt           => TO_CHAR(v_end_dt, c_ard_date_format),
                                           p_mfst_nbr         => v_mfst_nbr,
                                           p_mfst_dt          => TO_CHAR(v_mfst_dt, c_ard_date_format),
                                           p_ship_agent_nbr   => v_agent,
                                           p_port_contractors => v_contractor,
                                           p_module_name      => P_HERO_TITLE,
                                           p_report_no        => P_REPORT_NO);
    END PRINT_CHECK_VAL;

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================

    -- Source: REP.Run_Product(REPORTS, V_REPORT_FILE, SYNCHRONOUS, RUNTIME, FILESYSTEM, pl_id, NULL) - see the spec
    FUNCTION PRINT_SPSS8415_ARD (p_curr_port_cd       IN VARCHAR2,
                                 p_sta_cd             IN VARCHAR2,
                                 p_start_dt           IN VARCHAR2,
                                 p_end_dt             IN VARCHAR2,
                                 p_mfst_nbr           IN VARCHAR2,
                                 p_mfst_dt            IN VARCHAR2,
                                 p_ship_agent_nbr     IN VARCHAR2,
                                 p_port_contractors   IN VARCHAR2,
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
               || ard_parameter(1, p_curr_port_cd)
               || ard_parameter(2, p_sta_cd)
               || ard_parameter(3, p_start_dt)
               || ard_parameter(4, p_end_dt)
               || ard_parameter(5, p_mfst_nbr)
               || ard_parameter(6, p_mfst_dt)
               || ard_parameter(7, p_ship_agent_nbr)
               || ard_parameter(8, p_port_contractors)
               || ard_parameter(9, p_module_name)
               || ard_parameter(10, p_report_no)
               || CHR(38) || 'DsName=' || UTL_URL.ESCAPE(v_dsname, TRUE, 'UTF-8');
    END PRINT_SPSS8415_ARD;

END SPSS8415;
/
SHOW ERRORS
