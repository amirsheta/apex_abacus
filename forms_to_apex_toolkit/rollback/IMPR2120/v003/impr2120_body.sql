-- =============================================================================
-- Package body: IMPR2120   (matches impr2120_spec.sql - f345 standard)
-- Source form : IMPR2120.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 003
-- Author      : Claude Code     Created: 2026-11-25   (see the spec history)
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK, no V('...'),
--        parameters named after their binds without I_ / IO_ / O_; page items P<page>_X -> P_X;
--        inside SQL every parameter is qualified with its member name; identifiers <= 30 bytes.
-- Common helpers: FORMS_APX (version 004), called as FORMS_APX.<NAME>.
-- Layout (docs/f345_reference_standard.md §10): PRIVATE HELPERS -> VERSION -> FORM LEVEL
-- -> BLOCK CALLING_PARAMETERS -> BLOCK TOOLBAR -> PROGRAM UNITS.
-- Status: NOT COMPILED. The report itself: IMPR2120_ARD (IMPR2120_ARD_spec.sql / _body.sql).
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.IMPR2120
AS
    c_all_ports        CONSTANT VARCHAR2(2)  := '99';         -- P_CURR_PORT_CD 99 = head office (all ports)
    c_ard_function     CONSTANT VARCHAR2(60) := 'LIB_APX_USR.IMPR2120_ARD.ARD_IMPR2120';
    -- ARD server settings in SC_PORT_SETTING (user decision 2026-11-25): SYSOBJ_ID 999, PORT_CD 99, VAR_NAME ARD_URL / ARD_DSNAME
    c_settings_object  CONSTANT VARCHAR2(10) := '999';
    c_msg_ard_setting  CONSTANT VARCHAR2(200) := 'إعداد خادم التقارير غير موجود في SC_PORT_SETTING (SYSOBJ_ID 999، PORT_CD 99): ';
    c_list_pattern     CONSTANT VARCHAR2(60) := '^[0-9]+(,[0-9]+)*$';

    -- P_TYPE values (Forms list item CALLING_PARAMETERS.P_TYPE)
    c_type_inactive    CONSTANT VARCHAR2(1) := '1';           -- غير ساري
    c_type_active      CONSTANT VARCHAR2(1) := '2';           -- ساري
    c_type_both        CONSTANT VARCHAR2(1) := '3';           -- ساري وغير ساري

    -- Forms texts
    c_msg_port         CONSTANT VARCHAR2(100) := 'رمز الجمرك غير صحيح';
    c_msg_no_rows      CONSTANT VARCHAR2(100) := 'لا يوجد سجلات تحقق المطلوب';
    c_msg_list         CONSTANT VARCHAR2(200) := 'أرقام المستوردين يجب أن تكون أرقاماً تفصل بينها فاصلة (,)';
    c_msg_type         CONSTANT VARCHAR2(100) := 'حالة التوقيف غير صحيحة';

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================

    -- LICE_NO without blanks and without a last comma ('1, 2,' -> '1,2'); the form of the list the
    -- report and the count query use.
    FUNCTION normalized_list (p_lice_no IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        RETURN RTRIM(REGEXP_REPLACE(p_lice_no, '\s', ''), ',');
    END normalized_list;

    -- A menu parameter of the module (:PARAMETER.<p_name> in Forms): SC_PORT_SETTING of the module (SYSOBJ_ID), the
    -- row of the user's port first, else PORT_CD 99, else p_default (the Forms ParameterInitializeValue). As IMPR2110.
    -- SUGGESTION: the same lookup exists in every converted report screen; a candidate for FORMS_APX.
    FUNCTION parameter_value (p_name         IN VARCHAR2,
                              p_module_id    IN VARCHAR2,
                              p_curr_port_cd IN VARCHAR2,
                              p_default      IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_value VARCHAR2(4000);
    BEGIN
        -- the row of the given port first, else the central row (PORT_CD 99, NALSALEH CENTRALIZED PROJECT), else any
        -- row of the module, as the menu BUTTON_LAST reads them (no port filter; user decision 2026-12-03)
        SELECT MAX(s.var_value) KEEP (DENSE_RANK FIRST ORDER BY CASE WHEN s.port_cd = p_curr_port_cd THEN 1
                                                                     WHEN s.port_cd = 99 THEN 2 ELSE 3 END)
          INTO v_value
          FROM sc_port_setting s
         WHERE s.sysobj_id = p_module_id
           AND s.var_name  = p_name;
        RETURN NVL(v_value, p_default);
    EXCEPTION
        WHEN OTHERS THEN               -- module id / port not numeric
            RETURN p_default;
    END parameter_value;

    -- Source: the count queries of CHECK_VAL / PRINT_CHECK_VAL (identical in both).
    -- Original Forms code (one of the 6 branches, the others differ only in port and importer filter):
    --   SELECT COUNT(IMP.IMPR_NBR) INTO V_COUNT FROM IMPORTERS IMP, IMPR_SUSPNS IS_1
    --    WHERE IS_1.IMPR_NBR = IMP.IMPR_NBR AND IS_1.PORT_CD = IMP.PORT_CD
    --      AND (((C_DATE BETWEEN SUSPN_STRT_DT AND SUSPN_END_DT) AND SUSPN_RLSE_DT IS NULL AND (:P_TYPE = 2 OR :P_TYPE = 3))
    --        OR (((C_DATE NOT BETWEEN SUSPN_STRT_DT AND SUSPN_END_DT) OR SUSPN_RLSE_DT IS NOT NULL) AND (:P_TYPE = 1 OR :P_TYPE = 3)))
    --      AND (IS_1.PORT_CD = :P_PORT_CD)            -- :PARAMETER.P_CURR_PORT_CD when :P_PORT_CD is null
    --      AND IMP.IMPR_NBR = :P_AGR_NBR;             -- loop over CTR_BLK, EXIT at the first count > 0
    --   C_DATE := HIJDATE.CUR_HIJ_DATE.
    --   Branches: LICE_NO and CTR_BLK records -> loop over CTR_BLK.P_AGR_NBR, stop at the first importer found;
    --   LICE_NO without records -> IMPR_NBR = :LICE_NO; no LICE_NO -> every suspension of the port. CTR_BLK holds
    --   exactly the numbers of LICE_NO, so all branches are "how many suspensions of the port match the status
    --   and the list (or any)" - only zero / not zero is used.
    FUNCTION suspensions_count (p_lice_no IN VARCHAR2, p_port_cd IN VARCHAR2, p_type IN VARCHAR2)
       RETURN NUMBER
    IS
        v_count  NUMBER;
        v_c_date DATE := FORMS_APX.CUR_HIJ_DATE;                -- C_DATE := HIJDATE.CUR_HIJ_DATE
    BEGIN
        SELECT COUNT(imp.impr_nbr)
          INTO v_count
          FROM importers imp, impr_suspns is_1
         WHERE is_1.impr_nbr = imp.impr_nbr
           AND is_1.port_cd  = imp.port_cd
           AND (   (    (v_c_date BETWEEN is_1.suspn_strt_dt AND is_1.suspn_end_dt)
                    AND is_1.suspn_rlse_dt IS NULL
                    AND p_type IN (c_type_active, c_type_both))
                OR (    (   (v_c_date NOT BETWEEN is_1.suspn_strt_dt AND is_1.suspn_end_dt)
                         OR is_1.suspn_rlse_dt IS NOT NULL)
                    AND p_type IN (c_type_inactive, c_type_both)))
           AND is_1.port_cd = p_port_cd
           AND (   p_lice_no IS NULL
                OR imp.impr_nbr IN (SELECT TO_NUMBER(REGEXP_SUBSTR(p_lice_no, '[^,]+', 1, LEVEL))
                                      FROM dual
                                   CONNECT BY REGEXP_SUBSTR(p_lice_no, '[^,]+', 1, LEVEL) IS NOT NULL));
        RETURN v_count;
    END suspensions_count;

    -- ardpdf parameter: &P_PARAMETER<n>=<value>, URL-escaped (UTF-8), as PRINT_IMPR2110_ARD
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

    -- Source: WHEN-NEW-FORM-INSTANCE
    -- Original Forms code (business part):
    --   :REPORT_NO := :PARAMETER.P_SYS_ID ||'-'||:PARAMETER.P_REP_NO ;
    --   IF :PARAMETER.P_CURR_PORT_CD != 99 THEN
    --      SELECT PORT_NAME INTO :P_CURR_PORT_NAME FROM SD_PORTS WHERE PORT_CD = :PARAMETER.P_CURR_PORT_CD;
    --      GO_ITEM('LICE_NO'); SET_ITEM_PROPERTY('P_LOV_PORT' / 'P_PORT_NAME' / 'P_PORT_CD', VISIBLE, FALSE);
    --   ELSE :P_CURR_PORT_NAME := NULL; END IF;
    --   EXCEPTION WHEN NO_DATA_FOUND THEN NULL;
    --   (:GLOBAL.CHPT_CODE / CHPT_ARB := NULL - LOV globals, not needed; window / title lines -> f345 shell)
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_REPORT_NO        OUT VARCHAR2,
                                      P_CURR_PORT_NAME   OUT VARCHAR2,
                                      P_MODULE_ID        IN  VARCHAR2,
                                      P_CURR_PORT_CD     IN  VARCHAR2)
    IS
    BEGIN
        -- BUTTON_LAST CALL_RUN_REPORT: P_SYS_ID = :GLOBAL.SYSTEM_OBJ, P_REP_NO = SEQ_NO of the module (not
        -- SC_PORT_SETTING, where neither exists: the number was '-'; user decision 2026-12-03)
        P_REPORT_NO := FORMS_APX.REPORT_NUMBER(P_MODULE_ID => P_MODULE_ID);
        P_CURR_PORT_NAME := NULL;
        IF P_CURR_PORT_CD <> c_all_ports THEN
            SELECT p.port_name
              INTO WHEN_NEW_FORM_INSTANCE.P_CURR_PORT_NAME
              FROM sd_ports p
             WHERE p.port_cd = WHEN_NEW_FORM_INSTANCE.P_CURR_PORT_CD;
        END IF;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            NULL;
    END WHEN_NEW_FORM_INSTANCE;

    -- =========================================================================
    -- BLOCK CALLING_PARAMETERS
    -- =========================================================================

    -- Source: WHEN-NEW-FORM-INSTANCE (SET_ITEM_PROPERTY VISIBLE FALSE when P_CURR_PORT_CD != 99)
    FUNCTION P_PORT_CD_IS_VISIBLE (P_CURR_PORT_CD IN VARCHAR2)
       RETURN BOOLEAN
    IS
    BEGIN
        RETURN NVL(P_CURR_PORT_CD, c_all_ports) = c_all_ports;
    END P_PORT_CD_IS_VISIBLE;

    -- Source: CALLING_PARAMETERS.P_PORT_CD.WHEN-VALIDATE-ITEM
    -- Original Forms code:
    --   IF :P_PORT_CD IS NOT NULL THEN SELECT PORT_NAME INTO :P_PORT_NAME FROM SD_PORTS WHERE PORT_CD = :P_PORT_CD; END IF;
    --   EXCEPTION WHEN NO_DATA_FOUND THEN MESSAGE('رمز الجمرك غير صحيح'); RAISE FORM_TRIGGER_FAILURE;
    FUNCTION P_PORT_CD_VALIDATION (P_PORT_CD IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_count NUMBER;
    BEGIN
        IF P_PORT_CD IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(*)
          INTO v_count
          FROM sd_ports p
         WHERE p.port_cd = P_PORT_CD_VALIDATION.P_PORT_CD;
        RETURN CASE WHEN v_count = 0 THEN c_msg_port END;
    EXCEPTION
        WHEN INVALID_NUMBER OR VALUE_ERROR THEN
            RETURN c_msg_port;
    END P_PORT_CD_VALIDATION;

    -- Source: CALLING_PARAMETERS.P_PORT_CD.WHEN-VALIDATE-ITEM (see P_PORT_CD_VALIDATION)
    PROCEDURE P_PORT_CD_WHEN_VALIDATE_ITEM (P_PORT_CD   IN  VARCHAR2,
                                            P_PORT_NAME OUT VARCHAR2)
    IS
    BEGIN
        P_PORT_NAME := NULL;
        FORMS_APX.CHECK_ERROR(P_PORT_CD_VALIDATION(P_PORT_CD => P_PORT_CD));
        IF P_PORT_CD IS NOT NULL THEN
            SELECT p.port_name
              INTO P_PORT_CD_WHEN_VALIDATE_ITEM.P_PORT_NAME
              FROM sd_ports p
             WHERE p.port_cd = P_PORT_CD_WHEN_VALIDATE_ITEM.P_PORT_CD;
        END IF;
    END P_PORT_CD_WHEN_VALIDATE_ITEM;

    -- Source: CALLING_PARAMETERS.LICE_NO (list format; see the spec)
    FUNCTION LICE_NO_VALIDATION (P_LICE_NO IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_list VARCHAR2(4000) := normalized_list(P_LICE_NO);
    BEGIN
        IF v_list IS NOT NULL AND NOT REGEXP_LIKE(v_list, c_list_pattern) THEN
            RETURN c_msg_list;
        END IF;
        RETURN NULL;
    END LICE_NO_VALIDATION;

    -- Source: CALLING_PARAMETERS.SECT_LOV.WHEN-BUTTON-PRESSED, LICE_NO.KEY-LISTVAL
    -- Original Forms code (business part):
    --   CALL_FORM('REP_LOV_IMPR.fmx', ..., P_CURR_PORT_CD = NVL(:P_PORT_CD, :PARAMETER.P_CURR_PORT_CD));
    --   IF :GLOBAL.CHPT_CODE IS NOT NULL THEN :LICE_NO := :GLOBAL.CHPT_CODE; :GLOBAL.SECT_ARB := :GLOBAL.CHPT_ARB; END IF;
    --   NEXT_BLOCK; GO_ITEM('P_AGR_NBR');   -> CTR_BLK refresh (DA)
    -- The LOV form (source not here) returns the picked importers as one comma list; the Popup LOV picks
    -- one importer at a time, so each pick is added to the list.
    PROCEDURE SECT_LOV_WHEN_BUTTON_PRESSED (P_SECT_LOV IN OUT VARCHAR2,
                                            P_LICE_NO  IN OUT VARCHAR2)
    IS
        v_list VARCHAR2(4000) := normalized_list(P_LICE_NO);
    BEGIN
        IF P_SECT_LOV IS NOT NULL
           AND INSTR(',' || v_list || ',', ',' || TRIM(P_SECT_LOV) || ',') = 0 THEN
            v_list := v_list || CASE WHEN v_list IS NOT NULL THEN ',' END || TRIM(P_SECT_LOV);
        END IF;
        P_LICE_NO  := v_list;
        P_SECT_LOV := NULL;
    END SECT_LOV_WHEN_BUTTON_PRESSED;

    -- Source: CALLING_PARAMETERS.P_TYPE (List Item 1 / 2 / 3; see the spec)
    FUNCTION P_TYPE_VALIDATION (P_TYPE IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        IF P_TYPE IS NULL OR P_TYPE NOT IN (c_type_inactive, c_type_active, c_type_both) THEN
            RETURN c_msg_type;
        END IF;
        RETURN NULL;
    END P_TYPE_VALIDATION;

    -- =========================================================================
    -- BLOCK TOOLBAR
    -- =========================================================================

    -- Source: PU PRINT_CHECK_VAL (PRINT, KEY-PRINT, KEY-F4) and PU CHECK_VAL (VIEW, KEY-F5) - same code:
    --   item checks again (the DAs may not have run), :parameter.TRAN_SELECT (importer list), the count
    --   (no rows -> 'لا يوجد سجلات تحقق المطلوب' + FTF), then REP.Run_Product -> the ardpdf link.
    --   Report parameters: P_TYPE, CG$P_IMPR_NBR, P_CURR_PORT_CD = NVL(:P_PORT_CD, :PARAMETER.P_CURR_PORT_CD),
    --   P_REPORT_NO, P_MODULE_NAME.
    PROCEDURE PRINT_CHECK_VAL (P_LICE_NO        IN  VARCHAR2,
                               P_PORT_CD        IN  VARCHAR2,
                               P_TYPE           IN  VARCHAR2,
                               P_REPORT_NO      IN  VARCHAR2,
                               P_HERO_TITLE     IN  VARCHAR2,
                               P_MODULE_ID      IN  VARCHAR2,
                               P_CURR_PORT_CD   IN  VARCHAR2,
                               P_REPORT_URL     OUT VARCHAR2)
    IS
        v_list VARCHAR2(4000);
        v_port VARCHAR2(30) := NVL(P_PORT_CD, P_CURR_PORT_CD);
    BEGIN
        FORMS_APX.CHECK_ERROR(P_PORT_CD_VALIDATION(P_PORT_CD => P_PORT_CD));
        FORMS_APX.CHECK_ERROR(LICE_NO_VALIDATION(P_LICE_NO => P_LICE_NO));
        FORMS_APX.CHECK_ERROR(P_TYPE_VALIDATION(P_TYPE => P_TYPE));
        v_list := normalized_list(P_LICE_NO);
        IF suspensions_count(v_list, v_port, P_TYPE) = 0 THEN
            FORMS_APX.CHECK_ERROR(c_msg_no_rows);
        END IF;
        P_REPORT_URL := PRINT_IMPR2120_ARD(p_impr_list    => v_list,
                                           p_curr_port_cd => v_port,
                                           p_type         => P_TYPE,
                                           p_module_name  => P_HERO_TITLE,
                                           p_report_no    => P_REPORT_NO);
    END PRINT_CHECK_VAL;

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================

    -- Source: REP.Run_Product(REPORTS, V_REPORT_FILE, SYNCHRONOUS, RUNTIME, FILESYSTEM, pl_id, NULL)
    -- Pattern: PRINT_<FORM>_ARD of the approved standard 13-b / 13-c (as PRINT_IMPR2110_ARD); no server link in the
    -- code: ARD_URL and ARD_DSNAME are settings (SC_PORT_SETTING, SYSOBJ_ID 999, PORT_CD 99 -
    -- migration/001_ard_settings.sql); a missing setting stops with a message.
    FUNCTION PRINT_IMPR2120_ARD (p_impr_list      IN VARCHAR2,
                                 p_curr_port_cd   IN VARCHAR2,
                                 p_type           IN VARCHAR2,
                                 p_module_name    IN VARCHAR2,
                                 p_report_no      IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_url    VARCHAR2(4000) := parameter_value('ARD_URL', c_settings_object, c_all_ports, NULL);
        v_dsname VARCHAR2(200)  := parameter_value('ARD_DSNAME', c_settings_object, c_all_ports, NULL);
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
               || ard_parameter(2, p_impr_list)
               || ard_parameter(3, p_type)
               || ard_parameter(4, p_module_name)
               || ard_parameter(5, p_report_no)
               || CHR(38) || 'DsName=' || UTL_URL.ESCAPE(v_dsname, TRUE, 'UTF-8');
    END PRINT_IMPR2120_ARD;

END IMPR2120;
/
SHOW ERRORS
