-- =============================================================================
-- Package body: SPSS6510   (matches spss6510_spec.sql - f345 standard)
-- Source form : SPSS6510.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 002
-- Author      : Claude Code     Created: 2026-12-08
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK (the page commits),
--        parameters named after their binds without I_ / IO_ / O_; page items P<page>_X -> P_X;
--        inside SQL every parameter is qualified with its member name; identifiers <= 30 bytes; no BOOLEAN in SQL.
-- Layout: CONSTANTS -> PRIVATE HELPERS -> f345 HELPERS -> BLOCK EXIT_CNTNR_PERMITS -> BLOCK EXIT_CNTNR_DETAILS
--         -> FUNCTIONS -> VERSION -> UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only).
-- Status: NOT COMPILED.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS6510
AS
    c_export_manifest   CONSTANT NUMBER := 2;    -- MFST_TYPE of the BLs / containers released by CD_ACCEPT
    c_bl_released       CONSTANT NUMBER := 42;   -- VSSL_BLS.BL_STA_CD set by CD_ACCEPT
    c_cntnr_released    CONSTANT NUMBER := 1;    -- VSSL_CNTNRS.CNTNR_STA_CD set by CD_ACCEPT

    -- Forms texts (verbatim)
    c_msg_fiscal_year   CONSTANT VARCHAR2(200) := 'خطأ في احتساب بداية السنة المالية';
    c_msg_cntnr_mark    CONSTANT VARCHAR2(200) := 'رقم الحاوية غير صحيح';
    c_msg_count_short   CONSTANT VARCHAR2(200) := 'عدد الحاويات لم يكتمل';
    c_msg_bl_cntnrs     CONSTANT VARCHAR2(200) := 'عدد الحاويات بالبوليصة ';
    c_msg_unknown_fun   CONSTANT VARCHAR2(200) := 'خطأ داخلي في أكواد الوظائف - إتصل بالمساندة الفنية';   -- EXECUTE_FUNCTION
    c_msg_module_unknown CONSTANT VARCHAR2(200) := 'الشاشة المطلوبة غير معرفة داخل نظام الأمن او انها غير فعالة';
    -- Des$Form_errors.MSGGETTEXT texts (CIC_AMSG, scripts/cic_amsg.py)
    c_msg_no_port       CONSTANT VARCHAR2(200) := 'هذا رمز الجمرك غير موجود';                  -- 13
    c_msg_no_agent      CONSTANT VARCHAR2(200) := 'هذا وكيل الشحن غير موجود';                  -- 13
    c_msg_no_manifest   CONSTANT VARCHAR2(200) := 'هذا رقم المانفيست غير موجود';               -- 13 (EC_VMFSTS_FK)
    c_msg_no_cntnr_type CONSTANT VARCHAR2(200) := 'هذا نوع الحاوية غير موجود';                 -- 13 (CD_CNTT_FK)
    c_msg_has_details   CONSTANT VARCHAR2(200)
        := 'لا يمكن حذف  Exit Cntnr Permit طالما أن التابع Exit Cntnr Details موجود';            -- 5 (CD_EC_FK)
    -- APEX-only texts (Forms: a silent FORM_TRIGGER_FAILURE, a disabled function or the commit message) - review at UAT
    c_msg_no_record     CONSTANT VARCHAR2(200) := 'لا يوجد تصريح مفتوح، اختر التصريح أولاً';
    c_msg_record_open   CONSTANT VARCHAR2(200) := 'التصريح محفوظ بالفعل - استخدم مسح لإدخال تصريح جديد';
    c_msg_fun_disabled  CONSTANT VARCHAR2(200) := 'هذه الوظيفة غير متاحة للسجل الحالي';                      -- ADJ_FUNS
    c_msg_ard_setting   CONSTANT VARCHAR2(200) := 'إعداد التقارير غير معرف: ';
    c_msg_saved         CONSTANT VARCHAR2(200) := 'تم الحفظ بنجاح';

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================

    -- the open permit (P0_PAGE_PK); NULL row when none
    FUNCTION permit_row (p_page_pk IN VARCHAR2) RETURN exit_cntnr_permits%ROWTYPE
    IS
        v_row exit_cntnr_permits%ROWTYPE;
    BEGIN
        IF p_page_pk IS NOT NULL THEN
            SELECT ec.* INTO v_row FROM exit_cntnr_permits ec
             WHERE ec.ROWID = CHARTOROWID(FORMS_APX.ROWID_FROM_URL(p_page_pk));
        END IF;
        RETURN v_row;
    EXCEPTION
        WHEN NO_DATA_FOUND OR VALUE_ERROR OR SYS_INVALID_ROWID THEN
            RETURN v_row;
    END permit_row;

    -- the open permit, refused when none (functions, DML)
    FUNCTION open_permit (p_page_pk IN VARCHAR2) RETURN exit_cntnr_permits%ROWTYPE
    IS
        v_row exit_cntnr_permits%ROWTYPE := permit_row(p_page_pk);
    BEGIN
        IF v_row.permit_nbr IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_record);
        END IF;
        RETURN v_row;
    END open_permit;

    -- comma list membership (ADJ_FUNS allow-list)
    FUNCTION in_list (p_list IN VARCHAR2, p_code IN VARCHAR2) RETURN BOOLEAN
    IS
    BEGIN
        RETURN INSTR(',' || p_list || ',', ',' || p_code || ',') > 0;
    END in_list;

    -- PU ADJ_FUNS (TMPLT.DISABLE_ALL_FUNS, then ENABLE_FUN by STA_CD) -> comma list
    FUNCTION allowed_functions (p_permit IN exit_cntnr_permits%ROWTYPE) RETURN VARCHAR2
    IS
        v_list VARCHAR2(1000);
        PROCEDURE enable (p_code IN VARCHAR2) IS
        BEGIN
            v_list := v_list || CASE WHEN v_list IS NOT NULL THEN ',' END || p_code;
        END enable;
    BEGIN
        IF p_permit.permit_nbr IS NULL THEN       -- a new record: every function disabled except by NVL(PERMIT_NBR, 0)
            RETURN NULL;
        END IF;
        IF p_permit.sta_cd IN (1, 2) THEN
            enable('CD_ACCEPT');
        END IF;
        IF p_permit.sta_cd = 2 THEN
            enable('CD_REJECT');
        END IF;
        IF p_permit.sta_cd IN (3, 4) THEN
            enable('CD_TRNFR2REVIEW');
        END IF;
        IF p_permit.sta_cd = 4 THEN
            enable('CD_CANCEL ACCEPTANCE');
        END IF;
        IF NVL(p_permit.permit_nbr, 0) > 0 THEN
            enable('CD_PRINT');
        END IF;
        RETURN v_list;
    END allowed_functions;

    -- the report module of a function (FUN_MODULE of SC_SYSTEM_OBJECTS, as SPSS4200.called_module)
    PROCEDURE called_module (p_code IN VARCHAR2, p_module_id IN NUMBER, p_file OUT VARCHAR2, p_name OUT VARCHAR2,
                             p_sysobj_id OUT NUMBER)
    IS
    BEGIN
        SELECT UPPER(REGEXP_REPLACE(TRIM(t.sys_os_file_name), '\..*$', '')), t.sys_aname, t.sysobj_id
          INTO p_file, p_name, p_sysobj_id
          FROM sc_system_objects f, sc_system_objects t
         WHERE UPPER(TRIM(f.sys_os_file_name)) = p_code AND f.mainsysobj_id = p_module_id AND f.sys_status = 1
           AND t.sysobj_id = f.fun_module AND t.sys_type IN (5, 6) AND t.sys_status = 1 AND ROWNUM = 1;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_module_unknown);
    END called_module;

    -- REP.Run_Product of TMPLT EXECUTE_FUNCTION -> ardpdf link of <REPORT>_ARD.ARD_<REPORT> (as SPSS4200.ard_link)
    FUNCTION ard_link (p_report IN VARCHAR2, p_values IN apex_t_varchar2) RETURN VARCHAR2
    IS
        v_url VARCHAR2(4000);
        FUNCTION setting (p_name IN VARCHAR2) RETURN VARCHAR2 IS
            v_value sc_port_setting.var_value%TYPE;
        BEGIN
            SELECT MAX(s.var_value) INTO v_value FROM sc_port_setting s
             WHERE s.port_cd = 99 AND s.sysobj_id = 999 AND s.var_name = p_name;
            IF v_value IS NULL THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_ard_setting || p_name);
            END IF;
            RETURN v_value;
        END setting;
    BEGIN
        v_url := setting('ARD_URL');
        v_url := v_url || CASE WHEN INSTR(v_url, '?') > 0 THEN CHR(38) ELSE '?' END
                 || 'func_name=LIB_APX_USR.' || p_report || '_ARD.ARD_' || p_report;
        FOR i IN 1 .. p_values.COUNT LOOP
            v_url := v_url || CHR(38) || 'P_PARAMETER' || i || '=' || UTL_URL.ESCAPE(p_values(i), TRUE, 'UTF-8');
        END LOOP;
        RETURN v_url || CHR(38) || 'DsName=' || UTL_URL.ESCAPE(setting('ARD_DSNAME'), TRUE, 'UTF-8');
    END ard_link;

    -- =========================================================================
    -- f345 HELPERS
    -- =========================================================================
    PROCEDURE P0_PAGE_PK_CHECK (P_PAGE_PK IN OUT VARCHAR2)
    IS
        v_cnt NUMBER;
    BEGIN
        IF P_PAGE_PK IS NULL THEN
            RETURN;
        END IF;
        P_PAGE_PK := FORMS_APX.ROWID_FROM_URL(P_PAGE_PK);   -- URL-safe ROWID of page 651001 -> ROWID
        SELECT COUNT(*) INTO v_cnt FROM exit_cntnr_permits ec WHERE ec.ROWID = CHARTOROWID(P0_PAGE_PK_CHECK.P_PAGE_PK);
        IF v_cnt = 0 THEN
            P_PAGE_PK := NULL;
        END IF;
    EXCEPTION
        WHEN OTHERS THEN   -- not a ROWID (ORA-01410)
            P_PAGE_PK := NULL;
    END P0_PAGE_PK_CHECK;

    -- =========================================================================
    -- BLOCK EXIT_CNTNR_PERMITS
    -- =========================================================================
    PROCEDURE WHEN_CREATE_RECORD (P_CURR_PORT_CD IN     NUMBER,
                                  P_PORT_CD         OUT NUMBER,
                                  P_PORT_NAME       OUT VARCHAR2,
                                  P_PERMIT_DT       OUT VARCHAR2)
    IS
    BEGIN
        P_PERMIT_DT := FORMS_APX.HIJRI_TEXT(FORMS_APX.CUR_HIJ_DATE);
        -- SELECT PORT_CD, PORT_NAME ... WHERE PORT_CD = :PARAMETER.P_CURR_PORT_CD (no row = both stay NULL)
        SELECT sdp.port_cd, sdp.port_name INTO WHEN_CREATE_RECORD.P_PORT_CD, WHEN_CREATE_RECORD.P_PORT_NAME
          FROM sd_ports sdp WHERE sdp.port_cd = WHEN_CREATE_RECORD.P_CURR_PORT_CD;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            P_PORT_CD := NULL;
            P_PORT_NAME := NULL;
    END WHEN_CREATE_RECORD;

    PROCEDURE POST_QUERY (P_PAGE_PK            IN     VARCHAR2,
                          P_PORT_NAME             OUT VARCHAR2,
                          P_SHPG_AGNT_NAME        OUT VARCHAR2,
                          P_SHIP_NAME             OUT VARCHAR2,
                          P_DPTR_DT               OUT VARCHAR2,
                          P_BL_SHPMT_GNRL_DESC    OUT VARCHAR2)
    IS
        v_ec exit_cntnr_permits%ROWTYPE := permit_row(P_PAGE_PK);
        v_dt DATE;
    BEGIN
        -- SUGGESTION: Forms SELECT ... INTO raises NO_DATA_FOUND for a missing row; here the name stays empty
        SELECT MAX(vb.bl_shpmt_gnrl_desc) INTO POST_QUERY.P_BL_SHPMT_GNRL_DESC FROM vssl_bls vb
         WHERE vb.port_cd = v_ec.port_cd AND vb.mfst_nbr = v_ec.mfst_nbr AND vb.mfst_type = v_ec.mfst_type
           AND vb.mfst_dt = v_ec.mfst_dt AND vb.bl_seq = v_ec.bl_seq;
        SELECT MAX(sdp.port_name) INTO POST_QUERY.P_PORT_NAME FROM sd_ports sdp WHERE sdp.port_cd = v_ec.port_cd;
        SELECT MAX(shag.agnt_arbc_name) INTO POST_QUERY.P_SHPG_AGNT_NAME FROM shpg_agnts shag
         WHERE shag.shpg_agnt_nbr = v_ec.shpg_agnt_nbr;
        SELECT MAX(vm.dptr_dt), MAX(vm.vssl_arbc_name) INTO v_dt, POST_QUERY.P_SHIP_NAME FROM vssl_mfsts vm
         WHERE vm.port_cd = v_ec.port_cd AND vm.mfst_nbr = v_ec.mfst_nbr AND vm.mfst_type = v_ec.mfst_type
           AND vm.mfst_dt = v_ec.mfst_dt;
        P_DPTR_DT := FORMS_APX.HIJRI_TEXT(v_dt);
    END POST_QUERY;

    FUNCTION PORT_CD_VALIDATION (P_PORT_CD IN NUMBER)
       RETURN VARCHAR2
    IS
        v_cnt NUMBER;
    BEGIN
        IF P_PORT_CD IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(*) INTO v_cnt FROM sd_ports sdp WHERE sdp.port_cd = PORT_CD_VALIDATION.P_PORT_CD;
        RETURN CASE WHEN v_cnt = 0 THEN c_msg_no_port END;
    END PORT_CD_VALIDATION;

    FUNCTION SHPG_AGNT_NBR_VALIDATION (P_SHPG_AGNT_NBR IN NUMBER)
       RETURN VARCHAR2
    IS
        v_cnt NUMBER;
    BEGIN
        IF P_SHPG_AGNT_NBR IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(*) INTO v_cnt FROM shpg_agnts shag
         WHERE shag.shpg_agnt_nbr = SHPG_AGNT_NBR_VALIDATION.P_SHPG_AGNT_NBR;
        RETURN CASE WHEN v_cnt = 0 THEN c_msg_no_agent END;
    END SHPG_AGNT_NBR_VALIDATION;

    FUNCTION MFST_NBR_VALIDATION (P_PORT_CD   IN NUMBER,
                                  P_MFST_TYPE IN NUMBER,
                                  P_MFST_NBR  IN NUMBER,
                                  P_MFST_DT   IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_cnt NUMBER;
        v_dt  DATE := FORMS_APX.HIJRI_TEXT_TO_DATE(P_MFST_DT);
    BEGIN
        IF P_MFST_NBR IS NULL THEN
            RETURN NULL;
        END IF;
        -- KEY-NEXT-ITEM: no manifest of the port / type with this number -> STR.DISPARBMSG(18, 570)
        SELECT COUNT(*) INTO v_cnt FROM vssl_mfsts vm
         WHERE vm.port_cd = MFST_NBR_VALIDATION.P_PORT_CD AND vm.mfst_nbr = MFST_NBR_VALIDATION.P_MFST_NBR
           AND vm.mfst_type = MFST_NBR_VALIDATION.P_MFST_TYPE;
        IF v_cnt = 0 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 570);
        END IF;
        -- CGFK$CHK_EXIT_CNTNR_PERMITS_EC (only when the four keys are set)
        IF P_PORT_CD IS NOT NULL AND P_MFST_TYPE IS NOT NULL AND v_dt IS NOT NULL THEN
            SELECT COUNT(*) INTO v_cnt FROM vssl_mfsts vm
             WHERE vm.port_cd = MFST_NBR_VALIDATION.P_PORT_CD AND vm.mfst_nbr = MFST_NBR_VALIDATION.P_MFST_NBR
               AND vm.mfst_type = MFST_NBR_VALIDATION.P_MFST_TYPE AND vm.mfst_dt = v_dt;
            IF v_cnt = 0 THEN
                RETURN c_msg_no_manifest;
            END IF;
        END IF;
        RETURN NULL;
    END MFST_NBR_VALIDATION;

    PROCEDURE PRE_INSERT (P_PAGE_PK    IN     VARCHAR2,
                          P_PERMIT_NBR    OUT NUMBER)
    IS
        v_year_dt DATE;
        v_error   VARCHAR2(1000);
    BEGIN
        IF P_PAGE_PK IS NOT NULL THEN                       -- page 0 CREATE is shown only without an open record
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_record_open);
        END IF;
        v_year_dt := revenue.get_fiscal_year_start(FORMS_APX.CUR_HIJ_DATE, v_error);   -- TODO: MISSING SOURCE REVENUE (DB package)
        IF v_year_dt IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(NVL(v_error, c_msg_fiscal_year));
        END IF;
        -- SUGGESTION: Forms numbers over every port (no PORT_CD filter) and compares the dates as 'YYYY-MM-MI' text
        --             (kept verbatim; two ports share one sequence - spec D5)
        SELECT NVL(MAX(ec.permit_nbr), 0) + 1 INTO PRE_INSERT.P_PERMIT_NBR FROM exit_cntnr_permits ec
         WHERE TO_CHAR(ec.permit_dt, 'YYYY-MM-MI') >= TO_CHAR(v_year_dt, 'YYYY-MM-MI');
    END PRE_INSERT;

    PROCEDURE PRE_DELETE (P_PAGE_PK IN VARCHAR2)
    IS
        v_ec  exit_cntnr_permits%ROWTYPE := open_permit(P_PAGE_PK);
        v_cnt NUMBER;
    BEGIN
        -- CGRI$CHK_EXIT_CNTNR_PERMITS (CD_EC_FK)
        SELECT COUNT(*) INTO v_cnt FROM exit_cntnr_details cd
         WHERE cd.permit_dt = v_ec.permit_dt AND cd.port_cd = v_ec.port_cd AND cd.permit_nbr = v_ec.permit_nbr
           AND ROWNUM = 1;
        IF v_cnt > 0 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_has_details);
        END IF;
    END PRE_DELETE;

    FUNCTION PERMIT_PAGE_PK (P_PORT_CD    IN NUMBER,
                             P_PERMIT_NBR IN NUMBER,
                             P_PERMIT_DT  IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_rowid VARCHAR2(30);
        v_dt    DATE := FORMS_APX.HIJRI_TEXT_TO_DATE(P_PERMIT_DT);
    BEGIN
        SELECT MAX(ROWIDTOCHAR(ec.ROWID)) INTO v_rowid FROM exit_cntnr_permits ec
         WHERE ec.port_cd = PERMIT_PAGE_PK.P_PORT_CD AND ec.permit_nbr = PERMIT_PAGE_PK.P_PERMIT_NBR
           AND ec.permit_dt = v_dt;
        RETURN v_rowid;
    END PERMIT_PAGE_PK;

    PROCEDURE BL_SEQ_CONTAINERS (P_PAGE_PK IN     VARCHAR2,
                                 P_MESSAGE    OUT VARCHAR2)
    IS
        v_ec  exit_cntnr_permits%ROWTYPE := open_permit(P_PAGE_PK);
        v_qty NUMBER;
        v_seq NUMBER;
    BEGIN
        IF v_ec.bl_seq IS NULL THEN
            RETURN;
        END IF;
        -- :GLOBAL.BL_CNTNRS_QTY of the LOV form LOV_VSSL_BLS -> Str.DispAlert('عدد الحاويات بالبوليصة ' || qty)
        SELECT MAX(vb.bl_cntnrs_qty) INTO v_qty FROM vssl_bls vb
         WHERE vb.port_cd = v_ec.port_cd AND vb.mfst_type = v_ec.mfst_type AND vb.mfst_nbr = v_ec.mfst_nbr
           AND vb.mfst_dt = v_ec.mfst_dt AND vb.bl_seq = v_ec.bl_seq;
        P_MESSAGE := c_msg_bl_cntnrs || v_qty;
        SELECT NVL(MAX(cd.prcsd_item_seq), 0) INTO v_seq FROM exit_cntnr_details cd
         WHERE cd.permit_nbr = v_ec.permit_nbr AND cd.permit_dt = v_ec.permit_dt;
        -- cursor S of PU CALL_LOV_BL_SEQ (containers of the BL items, ORDER BY CNTNR_SEQ); Forms writes them into the
        -- rows of the block from the first one - here only the containers not yet in the permit are added (spec D3)
        FOR rec IN (SELECT vc.cntnr_seq, vc.cntnr_type_cd, vc.cntnr_mrk
                      FROM vssl_cntnrs vc, vssl_bl_items vb
                     WHERE vc.port_cd = vb.port_cd AND vc.mfst_type = vb.mfst_type AND vc.mfst_nbr = vb.mfst_nbr
                       AND vc.mfst_dt = vb.mfst_dt AND vc.cntnr_seq = vb.cntnr_seq
                       AND vc.port_cd = v_ec.port_cd AND vc.mfst_nbr = v_ec.mfst_nbr AND vc.mfst_type = v_ec.mfst_type
                       AND vc.mfst_dt = v_ec.mfst_dt AND vb.bl_seq = v_ec.bl_seq
                       AND NOT EXISTS (SELECT 1 FROM exit_cntnr_details cd
                                        WHERE cd.port_cd = v_ec.port_cd AND cd.permit_nbr = v_ec.permit_nbr
                                          AND cd.permit_dt = v_ec.permit_dt AND cd.cntnr_mrk = vc.cntnr_mrk)
                     ORDER BY vc.cntnr_seq) LOOP
            v_seq := v_seq + 1;
            INSERT INTO exit_cntnr_details (port_cd, permit_nbr, permit_dt, prcsd_item_seq, cntnr_mrk, cntnr_type_cd,
                                            out_cntnr_seq)
            VALUES (v_ec.port_cd, v_ec.permit_nbr, v_ec.permit_dt, v_seq, rec.cntnr_mrk, rec.cntnr_type_cd, rec.cntnr_seq);
        END LOOP;
    END BL_SEQ_CONTAINERS;

    -- =========================================================================
    -- BLOCK EXIT_CNTNR_DETAILS
    -- =========================================================================
    FUNCTION CNTNR_MRK_VALIDATION (CNTNR_MRK IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_txt VARCHAR2(50) := CNTNR_MRK;
        v_bad BOOLEAN := FALSE;
    BEGIN
        IF v_txt IS NULL THEN
            RETURN NULL;
        END IF;
        FOR i IN 1 .. 4 LOOP                                   -- owner code: 4 capital letters
            IF NVL(INSTR('ABCDEFGHIJKLMNOPQRSTUVWXYZ', SUBSTR(v_txt, i, 1)), 0) = 0 THEN
                v_bad := TRUE;
            END IF;
        END LOOP;
        IF NVL(SUBSTR(v_txt, 5, 1), 'x') <> ' ' THEN            -- then one blank
            v_bad := TRUE;
        END IF;
        IF NVL(LENGTH(SUBSTR(v_txt, 6)), 0) >= 4 THEN           -- then at least 4 digits
            FOR i IN 6 .. LENGTH(v_txt) LOOP
                IF NVL(INSTR('0123456789', SUBSTR(v_txt, i, 1)), 0) = 0 THEN
                    v_bad := TRUE;
                END IF;
            END LOOP;
        ELSE
            v_bad := TRUE;
        END IF;
        RETURN CASE WHEN v_bad THEN c_msg_cntnr_mark END;
    END CNTNR_MRK_VALIDATION;

    FUNCTION CNTNR_TYPE_CD_VALIDATION (CNTNR_TYPE_CD IN NUMBER)
       RETURN VARCHAR2
    IS
        v_cnt NUMBER;
    BEGIN
        IF CNTNR_TYPE_CD IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(*) INTO v_cnt FROM cntnr_types ct WHERE ct.cntnr_type_cd = CNTNR_TYPE_CD_VALIDATION.CNTNR_TYPE_CD;
        RETURN CASE WHEN v_cnt = 0 THEN c_msg_no_cntnr_type END;
    END CNTNR_TYPE_CD_VALIDATION;

    FUNCTION ENTRY_DT_VALIDATION (ENTRY_DT IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        RETURN FORMS_APX.HIJRI_DATE_ERROR(ENTRY_DT);
    END ENTRY_DT_VALIDATION;

    PROCEDURE EXIT_CNTNR_DETAILS_SAVE_ROW (APEX$ROW_STATUS IN VARCHAR2,
                                           ROW_ID          IN VARCHAR2,
                                           P_PAGE_PK       IN VARCHAR2,
                                           CNTNR_MRK       IN VARCHAR2,
                                           CNTNR_TYPE_CD   IN NUMBER,
                                           OUT_CNTNR_SEQ   IN NUMBER,
                                           ENTRY_PORT_CD   IN NUMBER,
                                           ENTRY_DT        IN VARCHAR2)
    IS
        v_ec    exit_cntnr_permits%ROWTYPE := open_permit(P_PAGE_PK);
        v_row   VARCHAR2(30) := ROW_ID;
        v_mrk   VARCHAR2(25) := CNTNR_MRK;
        v_type  NUMBER := CNTNR_TYPE_CD;
        v_out   NUMBER := OUT_CNTNR_SEQ;
        v_port  NUMBER := ENTRY_PORT_CD;
        v_dt    DATE := FORMS_APX.HIJRI_TEXT_TO_DATE(ENTRY_DT);
        v_seq   NUMBER;
    BEGIN
        IF APEX$ROW_STATUS = 'C' THEN
            -- PRE-INSERT: PRCSD_ITEM_SEQ := MAX + 1 of the permit (PERMIT_NBR / PERMIT_DT, as Forms)
            SELECT NVL(MAX(cd.prcsd_item_seq), 0) + 1 INTO v_seq FROM exit_cntnr_details cd
             WHERE cd.permit_nbr = v_ec.permit_nbr AND cd.permit_dt = v_ec.permit_dt;
            INSERT INTO exit_cntnr_details (port_cd, permit_nbr, permit_dt, prcsd_item_seq, cntnr_mrk, cntnr_type_cd,
                                            out_cntnr_seq, entry_port_cd, entry_dt)
            VALUES (v_ec.port_cd, v_ec.permit_nbr, v_ec.permit_dt, v_seq, v_mrk, v_type, v_out, v_port, v_dt);
        ELSIF APEX$ROW_STATUS = 'U' THEN
            UPDATE exit_cntnr_details cd
               SET cd.cntnr_mrk = v_mrk, cd.cntnr_type_cd = v_type, cd.entry_port_cd = v_port, cd.entry_dt = v_dt
             WHERE cd.ROWID = CHARTOROWID(v_row);
        ELSIF APEX$ROW_STATUS = 'D' THEN
            DELETE FROM exit_cntnr_details cd WHERE cd.ROWID = CHARTOROWID(v_row);
        END IF;
    END EXIT_CNTNR_DETAILS_SAVE_ROW;

    -- =========================================================================
    -- FUNCTIONS (side menu)
    -- =========================================================================
    FUNCTION ADJ_FUNS (P_PAGE_PK IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        RETURN allowed_functions(permit_row(P_PAGE_PK));
    END ADJ_FUNS;

    PROCEDURE CHECK_FUNCTION (FUNCTION_CODE  IN     VARCHAR2,
                              P_PAGE_PK      IN     VARCHAR2,
                              P_CONFIRM_TEXT    OUT VARCHAR2)
    IS
        v_code VARCHAR2(50) := UPPER(TRIM(FUNCTION_CODE));
    BEGIN
        IF NOT in_list(allowed_functions(permit_row(P_PAGE_PK)), v_code) THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_fun_disabled);
        END IF;
        P_CONFIRM_TEXT := NULL;                                 -- PU EXEC_FUNS asks no confirm
    END CHECK_FUNCTION;

    PROCEDURE CALL_FUNCTION (FUNCTION_CODE  IN     VARCHAR2,
                             P_PAGE_PK      IN     VARCHAR2,
                             P_MODULE_ID    IN     NUMBER,
                             P_CURR_PORT_CD IN     NUMBER,
                             P_CALL_URL        OUT VARCHAR2,
                             P_CALL_TARGET     OUT VARCHAR2)
    IS
        v_code    VARCHAR2(50) := UPPER(TRIM(FUNCTION_CODE));
        v_ec      exit_cntnr_permits%ROWTYPE := permit_row(P_PAGE_PK);
        v_confirm VARCHAR2(4000);
        v_file    VARCHAR2(200);
        v_name    sc_system_objects.sys_aname%TYPE;
        v_report  NUMBER;
    BEGIN
        CHECK_FUNCTION(v_code, P_PAGE_PK, v_confirm);
        P_CALL_TARGET := 'NONE';
        IF v_code IN ('CD_TRNFR2REVIEW', 'CD_REJECT', 'CD_ACCEPT', 'CD_CANCEL ACCEPTANCE') THEN
            P_CALL_TARGET := 'SUBMIT';                          -- EXEC_FUNS on submit (request EXECUTE_FUNCTION)
        ELSIF v_code = 'CD_PRINT' THEN
            -- PU CALL_REP: P_PORT_CD, P_PERMIT_NBR, P_PERMIT_DT of report SPSS6610 (FUN_MODULE 8682) ->
            -- SPSS6610_ARD.ARD_SPSS6610 (plsql/SPSS6510/SPSS6610_ARD_*.sql; dates 'YYYY-MM-MI' as every ARD package,
            -- the RDF had TO_DATE(:P_PERMIT_DT, 'MI-MM-YYYY')); report number = FORMS_APX.REPORT_NUMBER (version 002)
            called_module(v_code, P_MODULE_ID, v_file, v_name, v_report);
            P_CALL_URL := ard_link(v_file, apex_t_varchar2(TO_CHAR(v_ec.port_cd), TO_CHAR(v_ec.permit_nbr),
                                                           TO_CHAR(v_ec.permit_dt, 'YYYY-MM-MI'),
                                                           TO_CHAR(P_CURR_PORT_CD), v_name,
                                                           FORMS_APX.REPORT_NUMBER(TO_CHAR(v_report))));
            P_CALL_TARGET := '_blank';
        ELSE
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_unknown_fun);  -- TMPLT EXECUTE_FUNCTION: code not found
        END IF;
    END CALL_FUNCTION;

    PROCEDURE EXEC_FUNS (FUNCTION_CODE IN     VARCHAR2,
                         P_PAGE_PK     IN     VARCHAR2,
                         P_MESSAGE        OUT VARCHAR2)
    IS
        v_code    VARCHAR2(50) := UPPER(TRIM(FUNCTION_CODE));
        v_ec      exit_cntnr_permits%ROWTYPE := open_permit(P_PAGE_PK);
        v_confirm VARCHAR2(4000);
        v_cnt     NUMBER;
        v_msg_cd  NUMBER;
        v_msg     VARCHAR2(200);
        PROCEDURE set_status (p_status IN NUMBER) IS
        BEGIN
            -- :STA_CD := p_status; COMMIT (the block update of the permit)
            UPDATE exit_cntnr_permits ec SET ec.sta_cd = p_status
             WHERE ec.ROWID = CHARTOROWID(FORMS_APX.ROWID_FROM_URL(EXEC_FUNS.P_PAGE_PK));
        END set_status;
    BEGIN
        CHECK_FUNCTION(v_code, P_PAGE_PK, v_confirm);
        P_MESSAGE := c_msg_saved;
        IF v_code = 'CD_TRNFR2REVIEW' THEN
            set_status(2);
        ELSIF v_code = 'CD_REJECT' THEN
            set_status(3);
        ELSIF v_code = 'CD_ACCEPT' THEN
            SELECT COUNT(*) INTO v_cnt FROM exit_cntnr_details cd
             WHERE cd.port_cd = v_ec.port_cd AND cd.permit_nbr = v_ec.permit_nbr AND cd.permit_dt = v_ec.permit_dt;
            IF NOT (v_cnt = v_ec.cntnr_counts) THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_count_short);
            END IF;
            -- the export BLs that hold a container of the permit -> BL_STA_CD 42
            UPDATE vssl_bls vb SET vb.bl_sta_cd = c_bl_released
             WHERE vb.mfst_type = c_export_manifest
               AND EXISTS (SELECT 1 FROM vssl_cntnrs vc, vssl_bl_items vbi, exit_cntnr_details cd
                            WHERE vc.port_cd = vbi.port_cd AND vc.mfst_type = vbi.mfst_type AND vc.mfst_nbr = vbi.mfst_nbr
                              AND vc.mfst_dt = vbi.mfst_dt AND vc.cntnr_seq = vbi.cntnr_seq
                              AND vbi.port_cd = vb.port_cd AND vbi.mfst_type = vb.mfst_type AND vbi.mfst_nbr = vb.mfst_nbr
                              AND vbi.mfst_dt = vb.mfst_dt AND vbi.bl_seq = vb.bl_seq
                              AND vc.port_cd = v_ec.port_cd AND vc.mfst_type = v_ec.mfst_type
                              AND vc.mfst_nbr = v_ec.mfst_nbr AND vc.mfst_dt = v_ec.mfst_dt
                              AND cd.port_cd = v_ec.port_cd AND cd.permit_nbr = v_ec.permit_nbr
                              AND cd.permit_dt = v_ec.permit_dt AND cd.cntnr_mrk = vc.cntnr_mrk);
            -- the export containers of the permit -> CNTNR_STA_CD 1
            UPDATE vssl_cntnrs vc SET vc.cntnr_sta_cd = c_cntnr_released
             WHERE vc.mfst_type = c_export_manifest
               AND vc.port_cd = v_ec.port_cd AND vc.mfst_type = v_ec.mfst_type AND vc.mfst_nbr = v_ec.mfst_nbr
               AND vc.mfst_dt = v_ec.mfst_dt
               AND EXISTS (SELECT 1 FROM exit_cntnr_details cd
                            WHERE cd.port_cd = v_ec.port_cd AND cd.permit_nbr = v_ec.permit_nbr
                              AND cd.permit_dt = v_ec.permit_dt AND cd.cntnr_mrk = vc.cntnr_mrk);
            IF NVL(gnrl.get_customs_setting('CNTNR_MOVMENT_DM364', 18), 0) = 1 THEN
                FOR i IN (SELECT DISTINCT vc.cntnr_mrk, vc.cntnr_type_cd
                            FROM vssl_cntnrs vc, exit_cntnr_details cd
                           WHERE vc.mfst_type = c_export_manifest
                             AND vc.port_cd = v_ec.port_cd AND vc.mfst_type = v_ec.mfst_type
                             AND vc.mfst_nbr = v_ec.mfst_nbr AND vc.mfst_dt = v_ec.mfst_dt
                             AND cd.port_cd = v_ec.port_cd AND cd.permit_nbr = v_ec.permit_nbr
                             AND cd.permit_dt = v_ec.permit_dt AND cd.cntnr_mrk = vc.cntnr_mrk) LOOP
                    -- SUGGESTION: Forms commits after every movement (forms_ddl('commit')); here one page commit
                    sea_shpmt.cntnr_movment(v_ec.port_cd, i.cntnr_mrk, i.cntnr_type_cd, 4, 6, v_msg_cd, v_msg);
                END LOOP;
            END IF;
            set_status(4);
        ELSIF v_code = 'CD_CANCEL ACCEPTANCE' THEN
            -- SUGGESTION: Forms does not undo BL_STA_CD 42 / CNTNR_STA_CD 1 / the container movements here
            set_status(2);
        ELSE
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_unknown_fun);
        END IF;
    END EXEC_FUNS;

    -- =========================================================================
    -- PACKAGE VERSION   (SELECT SPSS6510.PKG_VERSION FROM dual;)
    -- =========================================================================
    FUNCTION PKG_VERSION
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN V_INFO;
    END PKG_VERSION;

    -- =========================================================================
    -- UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only)
    -- =========================================================================
    -- -- APEX-DA: PORT_CD (CGFK LOV on VSSL_MFSTS, PORT_CD2 button) -> Popup LOV LOV_SD_PORTS, read only on an open
    --    permit or for a port user; the manifest keys come from the manifest Popup LOV (spec D2).
    -- -- APEX-DA: SHPG_AGNT_NBR.KEY-LISTVAL / LOV_BUT_SHP (LOV form LOV_SHPG_AGNTS, P_AGENT_TYPE 9, P_AGENT_STATUS 2)
    --    -> Popup LOV LOV_SHPG_AGNTS, AGNT_ARBC_NAME = Additional Output.
    -- -- APEX-DA: MFST_NBR.KEY-LISTVAL / LOV_MFST_BUT / KEY-NEXT-ITEM (LOV form LOV_VSSL_MFSTS) -> Popup LOV
    --    SPSS6510_MANIFEST_NUMBERS (cascade PORT_CD / MFST_TYPE), MFST_DT / vessel / DPTR_DT = Additional Outputs;
    --    DA "MFST_NBR WHEN-VALIDATE-ITEM" = MFST_NBR_VALIDATION.
    -- -- APEX-DA: BL_SEQ.KEY-LISTVAL / LOV_BL_SEQ_BUT (LOV form LOV_VSSL_BLS, P_SHPG_AGNT_NBR) -> Popup LOV
    --    SPSS6510_MANIFEST_BLS, BL_SHPMT_GNRL_DESC = Additional Output; the containers of the BL = BL_SEQ_CONTAINERS.
    -- -- APEX-DA: CNTNR_TYPE / CNTNR_TYPE_BUT (LOV form LOV_CNTNR_TYPES) + CNTNR_TYPE.KEY-NEXT-ITEM -> Popup LOV column
    --    CNTNR_TYPE_CD (LOV_CNTNR_TYPES), CNTNR_TYPE = Additional Output.
    -- -- APEX-DA: ENTRY_PORT_CD / LOV_PORT_BUT (LOV form LOV_SD_PORTS, STATUS 1) -> Popup LOV column ENTRY_PORT_CD,
    --    ENTRY_PORT_NAME = Additional Output (ENTRY_PORT_NAME.WHEN-VALIDATE-ITEM clearing = Popup LOV clear).
    -- -- APEX-DA: PERMIT_DT / MFST_DT / ENTRY_DT KEY-LISTVAL / KEY-F4 (Hijri calendar) -> Hijri text items.
END SPSS6510;
/
SHOW ERRORS
