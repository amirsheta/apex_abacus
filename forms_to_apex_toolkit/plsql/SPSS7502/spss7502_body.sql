-- =============================================================================
-- Package body: SPSS7502   (matches spss7502_spec.sql - f345 standard)
-- Source form : SPSS7502.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-12-09
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK (the page commits),
--        parameters named after their binds without I_ / IO_ / O_; page items P<page>_X -> P_X;
--        inside SQL every parameter is qualified with its member name; identifiers <= 30 bytes; no BOOLEAN in SQL.
-- Layout: CONSTANTS -> PRIVATE HELPERS -> f345 HELPERS -> FORM LEVEL -> BLOCK DCLTN -> CONTAINER
--         -> BLOCK VC_INSPCTS -> FUNCTIONS -> VERSION -> UI LOGIC (comments only).
-- Status: NOT COMPILED.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS7502
AS
    -- ACTIVITY.ADD_ACTIVITY(18, 5, <type>, <container key>)
    c_activity_object  CONSTANT NUMBER := 18;
    c_subject_cntnr    CONSTANT NUMBER := 5;
    c_key_date_format  CONSTANT VARCHAR2(30) := 'YYYY/MM/DD HH24:MI:SS';   -- FORM.PRE-FORM NLS_DATE_FORMAT

    -- Forms texts (verbatim)
    c_msg_port_required CONSTANT VARCHAR2(200) := 'رمز الجمرك يجب إدخاله';     -- MSGGETTEXT 78 (CIC_AMSG)
    c_msg_status_fk     CONSTANT VARCHAR2(200) := 'هذا Dcltn Sta Desc,Type Name غير موجود';   -- MSGGETTEXT 13 (CIC_AMSG)
    c_msg_export_type   CONSTANT VARCHAR2(200) := 'يجب أن يكون نوع البيان 3 صادر أو 4 أعادة تصدير';
    c_msg_port_error    CONSTANT VARCHAR2(200) := 'خطأ في رمز الجمرك';
    c_msg_agent_error   CONSTANT VARCHAR2(200) := 'خطأ في بيانات الشركة الوسيطة - إستخدم القائمة للإختيار';
    c_msg_no_entry_5    CONSTANT VARCHAR2(200) := 'البيانات لا تسمح بادخال نتيجة الفحص اليدوي للحاوية ';
    c_msg_no_entry_6    CONSTANT VARCHAR2(200) := 'البيانات لا تسمح بادخال نتيجة جديدة للفحص اليدوي للحاوية ';
    c_msg_not_confirmed CONSTANT VARCHAR2(200) := 'لم يتم تأكيد نتيجة الفحص ';
    c_msg_unknown_mode  CONSTANT VARCHAR2(200) := 'لم يمكن التعرف على نوع العملية المطلوبة..راجع المساندة الفنية';
    c_msg_not_waiting   CONSTANT VARCHAR2(200) := 'بيان الحاوية ليس في انتظار المعاينة ..يجب رفض دخول الحاوية';
    c_msg_no_dcltn      CONSTANT VARCHAR2(200) := 'لا يوجد بيان للحاوية في انتظار المعاينة ..يجب رفض دخول الحاوية ';
    c_msg_result_error  CONSTANT VARCHAR2(200) := 'خطأ في بيانات نتيجة الفحص..رجاء مراجعة النتيجة';
    c_msg_xray_send     CONSTANT VARCHAR2(200) := 'خطأ أثناء ارسال البيانات الى نظام الفحص بالأشعة..برجاء الاتصال بالمساندة الفنية';
    c_msg_xray_tech     CONSTANT VARCHAR2(200) := 'يوجد خطأ فني لا يمكن لنظام الفحص قبول حاوية جديدة .... راجع المساندة الفنية';
    c_msg_no_host       CONSTANT VARCHAR2(200) := 'لا يمكن التعرف على مبنى الفحص بالأشعة لهذا الجهاز..رجاء مراجعة المساندة الفنية';
    -- APEX-only texts (Forms: FRM-40301, the LOV form LOV_DCLTN, a silent FORM_TRIGGER_FAILURE) - review at UAT
    c_msg_no_record     CONSTANT VARCHAR2(200) := 'لا يوجد بيان بهذه البيانات';
    c_msg_many_dcltns   CONSTANT VARCHAR2(200) := 'يوجد أكثر من بيان بهذا الرقم، أدخل تاريخ البيان أو الرقم المبدئي';
    c_msg_key_required  CONSTANT VARCHAR2(200) := 'يجب إدخال الرقم المبدئي أو نوع ورقم البيان';
    c_msg_no_cntnr      CONSTANT VARCHAR2(200) := 'اختر الحاوية أولاً من أصناف البيان';
    c_msg_not_converted CONSTANT VARCHAR2(200) := 'هذه الوظيفة تفتح شاشة لم تحول بعد إلى APEX';
    c_msg_unknown_fun   CONSTANT VARCHAR2(200) := 'خطأ داخلي في أكواد الوظائف - إتصل بالمساندة الفنية';
    c_msg_saved         CONSTANT VARCHAR2(200) := 'تم حفظ إجراء الفحص';

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================

    -- ACTIVITY.ADD_ACTIVITY of CIC_LIB.pld -> ACTIVITY_DB with the f345 items (as SPSS7501)
    PROCEDURE add_activity (p_type         IN NUMBER,
                            p_key          IN VARCHAR2,
                            p_curr_port_cd IN NUMBER,
                            p_user_id      IN VARCHAR2,
                            p_ws_id        IN VARCHAR2)
    IS
        v_msg VARCHAR2(2000);
    BEGIN
        IF activity_db.add_activity(c_activity_object, c_subject_cntnr, p_type, p_key,
                                    p_curr_port_cd, p_user_id, p_ws_id, v_msg) = 0 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(v_msg);
        END IF;
    END add_activity;

    -- a new line in an information text
    PROCEDURE add_message (p_message IN OUT VARCHAR2, p_text IN VARCHAR2)
    IS
    BEGIN
        IF p_text IS NOT NULL THEN
            p_message := SUBSTR(CASE WHEN p_message IS NOT NULL THEN p_message || '<br>' END
                                || APEX_ESCAPE.HTML(p_text), 1, 4000);
        END IF;
    END add_message;

    -- the declaration shown (P0_PAGE_PK = ROWID of DECLARATIONS); NULL row when none
    FUNCTION dcltn_row (p_page_pk IN VARCHAR2) RETURN declarations%ROWTYPE
    IS
        v_row declarations%ROWTYPE;
    BEGIN
        IF p_page_pk IS NOT NULL THEN
            SELECT d.* INTO v_row FROM declarations d WHERE d.ROWID = CHARTOROWID(FORMS_APX.ROWID_FROM_URL(p_page_pk));
        END IF;
        RETURN v_row;
    EXCEPTION
        WHEN NO_DATA_FOUND OR VALUE_ERROR OR SYS_INVALID_ROWID THEN
            RETURN v_row;
    END dcltn_row;

    -- the chosen container (P7502_CNTNR_PK = URL-safe ROWID of VSSL_CNTNRS); NULL row when none
    FUNCTION cntnr_row (p_cntnr_pk IN VARCHAR2) RETURN vssl_cntnrs%ROWTYPE
    IS
        v_row vssl_cntnrs%ROWTYPE;
    BEGIN
        IF p_cntnr_pk IS NOT NULL THEN
            SELECT vc.* INTO v_row FROM vssl_cntnrs vc WHERE vc.ROWID = CHARTOROWID(FORMS_APX.ROWID_FROM_URL(p_cntnr_pk));
        END IF;
        RETURN v_row;
    EXCEPTION
        WHEN NO_DATA_FOUND OR VALUE_ERROR OR SYS_INVALID_ROWID THEN
            RETURN v_row;
    END cntnr_row;

    -- the container, or the message of a missing one
    FUNCTION open_cntnr (p_cntnr_pk IN VARCHAR2) RETURN vssl_cntnrs%ROWTYPE
    IS
        v_row vssl_cntnrs%ROWTYPE := cntnr_row(p_cntnr_pk);
    BEGIN
        IF v_row.cntnr_seq IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_cntnr);
        END IF;
        RETURN v_row;
    END open_cntnr;

    -- the ACTIVITY key PORT!TYPE!NBR!DT!SEQ of PRE-INSERT
    FUNCTION cntnr_key (p_vc IN vssl_cntnrs%ROWTYPE) RETURN VARCHAR2
    IS
    BEGIN
        RETURN p_vc.port_cd || '!' || p_vc.mfst_type || '!' || p_vc.mfst_nbr || '!'
               || TO_CHAR(p_vc.mfst_dt, c_key_date_format) || '!' || p_vc.cntnr_seq;
    END cntnr_key;

    -- the X-ray flags of PU GET_XRAY_VAR (:GLOBAL.XRAY_*)
    FUNCTION xray_flag (p_name IN VARCHAR2, p_default IN VARCHAR2) RETURN VARCHAR2
    IS
    BEGIN
        RETURN NVL(gnrl.get_customs_setting(p_name, 18), p_default);
    END xray_flag;

    -- PU GET_WS_HOST (Forms: MESSAGE and RETURN NULL; the call then fails in the WHEN OTHERS of PRE-INSERT)
    FUNCTION ws_host (p_ws_id IN VARCHAR2) RETURN VARCHAR2
    IS
        v_host VARCHAR2(100);
    BEGIN
        SELECT xcs.xray_building_host INTO v_host FROM xray_customs_stations xcs WHERE xcs.cstms_ws_id = p_ws_id;
        RETURN v_host;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_host);
            RETURN NULL;
    END ws_host;

    -- the last action of the container (count, code, result, status; -1 when none)
    PROCEDURE last_action (p_vc          IN  vssl_cntnrs%ROWTYPE,
                           p_count       OUT NUMBER,
                           p_last_actn   OUT NUMBER,
                           p_last_result OUT NUMBER,
                           p_last_status OUT NUMBER)
    IS
    BEGIN
        p_last_actn := -1; p_last_result := -1; p_last_status := -1;
        SELECT COUNT(ci.inspct_actn_seq) INTO p_count FROM vssl_cntnr_inspcts ci
         WHERE ci.port_cd = p_vc.port_cd AND ci.mfst_type = p_vc.mfst_type AND ci.mfst_nbr = p_vc.mfst_nbr
           AND ci.mfst_dt = p_vc.mfst_dt AND ci.cntnr_seq = p_vc.cntnr_seq;
        IF p_count > 0 THEN
            SELECT ci.inspct_actn_cd, ci.inspct_result_cd, ci.inspct_sta_cd
              INTO p_last_actn, p_last_result, p_last_status
              FROM vssl_cntnr_inspcts ci
             WHERE ci.port_cd = p_vc.port_cd AND ci.mfst_type = p_vc.mfst_type AND ci.mfst_nbr = p_vc.mfst_nbr
               AND ci.mfst_dt = p_vc.mfst_dt AND ci.cntnr_seq = p_vc.cntnr_seq
               AND ci.inspct_actn_seq = (SELECT MAX(c2.inspct_actn_seq) FROM vssl_cntnr_inspcts c2
                                          WHERE c2.port_cd = p_vc.port_cd AND c2.mfst_type = p_vc.mfst_type
                                            AND c2.mfst_nbr = p_vc.mfst_nbr AND c2.mfst_dt = p_vc.mfst_dt
                                            AND c2.cntnr_seq = p_vc.cntnr_seq);
        END IF;
    END last_action;

    -- the stage checks of VC_INSPCTS.WHEN-CREATE-RECORD: 'Y' = a new record may be inserted; texts in p_message;
    -- p_failure = the declaration check of the last block (RAISE FORM_TRIGGER_FAILURE)
    FUNCTION inspection_allowed (p_dcltn      IN     declarations%ROWTYPE,
                                 p_vc         IN     vssl_cntnrs%ROWTYPE,
                                 p_oprtn_mode IN     NUMBER,
                                 p_dcltn_mode IN     NUMBER,
                                 p_message    IN OUT VARCHAR2) RETURN VARCHAR2
    IS
        v_count   NUMBER;
        v_actn    NUMBER;
        v_result  NUMBER;
        v_status  NUMBER;
        v_allowed VARCHAR2(1) := 'Y';
        v_sta_cd  NUMBER := GET_ORG_DCLTN_STATUS(p_dcltn.port_cd, p_dcltn.dcltn_isn);   -- DCLTN.DCLTN_STA_CD (POST-QUERY)
    BEGIN
        last_action(p_vc, v_count, v_actn, v_result, v_status);
        IF p_oprtn_mode = 5 THEN
            IF xray_flag('XRAY_CNFRM_USR_EXIST', 'N') = 'N' THEN
                -- first check of the Forms code
                IF NOT (v_count > 0 AND v_actn = 1 AND v_result IN (2, 3) AND v_status = 1) THEN
                    add_message(p_message, c_msg_no_entry_5);
                    v_allowed := 'N';
                ELSE
                    v_allowed := 'Y';
                END IF;
                -- second check: CHK_CONFRM_RSLT is always 1 while XRAY_CNFRM_USR_EXIST = 'N', so the ELSIF decides
                -- (Forms: the second check overrides the first one - spec D6)
                IF v_count > 0 AND v_actn = 3 AND v_result IN (2, 3) AND v_status = 1 THEN
                    v_allowed := 'Y';
                ELSE
                    add_message(p_message, FORMS_APX.ARABIC_MESSAGE(18, 295));
                    v_allowed := 'N';
                END IF;
            END IF;
            -- XRAY_CNFRM_USR_EXIST = 'Y': Forms checks nothing here (spec D6)
        ELSIF p_oprtn_mode = 6 THEN
            IF NOT (v_count > 0 AND v_actn = 2 AND v_status = 1) THEN
                add_message(p_message, c_msg_no_entry_6);
                v_allowed := 'N';
            END IF;
        ELSE
            add_message(p_message, c_msg_unknown_mode);
            RETURN 'N';
        END IF;
        -- the declaration of the container must wait for the inspection
        IF p_dcltn.dcltn_isn IS NULL THEN
            add_message(p_message, c_msg_no_dcltn);
            RETURN 'N';
        ELSIF (NVL(p_dcltn_mode, 1) = 2 AND NVL(v_sta_cd, -1) NOT IN (2, 4, 8))
           OR (NVL(p_dcltn_mode, 1) <> 2 AND NVL(v_sta_cd, -1) NOT IN (3, 4, 5, 6)) THEN
            add_message(p_message, c_msg_not_waiting);
            RETURN 'N';
        END IF;
        RETURN v_allowed;
    END inspection_allowed;

    -- =========================================================================
    -- f345 HELPERS
    -- =========================================================================
    PROCEDURE P0_PAGE_PK_CHECK (P_PAGE_PK IN OUT VARCHAR2)
    IS
    BEGIN
        IF dcltn_row(P0_PAGE_PK_CHECK.P_PAGE_PK).dcltn_isn IS NULL THEN
            P_PAGE_PK := NULL;
        ELSE
            P_PAGE_PK := FORMS_APX.ROWID_FROM_URL(P0_PAGE_PK_CHECK.P_PAGE_PK);   -- the ROWID of the Form region fetch
        END IF;
    END P0_PAGE_PK_CHECK;

    PROCEDURE CNTNR_PK_CHECK (P_PAGE_PK     IN     VARCHAR2,
                              P_DCLTN_MODE  IN     NUMBER,
                              P_CNTNR_PK    IN OUT VARCHAR2)
    IS
        v_d     declarations%ROWTYPE := dcltn_row(P_PAGE_PK);
        v_vc    vssl_cntnrs%ROWTYPE  := cntnr_row(P_CNTNR_PK);
        v_count NUMBER := 0;
    BEGIN
        IF v_d.dcltn_isn IS NULL OR v_vc.cntnr_seq IS NULL THEN
            P_CNTNR_PK := NULL;
            RETURN;
        END IF;
        IF NVL(CNTNR_PK_CHECK.P_DCLTN_MODE, 1) = 2 THEN
            SELECT COUNT(*) INTO v_count FROM vssl_bls vb, vssl_bl_items vbi
             WHERE vb.port_cd = v_d.port_cd AND vb.dcltn_isn = v_d.dcltn_isn
               AND vbi.port_cd = vb.port_cd AND vbi.mfst_type = vb.mfst_type AND vbi.mfst_nbr = vb.mfst_nbr
               AND vbi.mfst_dt = vb.mfst_dt AND vbi.bl_seq = vb.bl_seq
               AND vbi.port_cd = v_vc.port_cd AND vbi.mfst_type = v_vc.mfst_type AND vbi.mfst_nbr = v_vc.mfst_nbr
               AND vbi.mfst_dt = v_vc.mfst_dt AND vbi.cntnr_seq = v_vc.cntnr_seq;
        ELSE
            SELECT COUNT(*) INTO v_count FROM sea_dlvy_orders sdo, sea_dlvy_items sdi, vssl_bl_items vbi
             WHERE sdo.port_cd = v_d.port_cd AND sdo.dcltn_isn = v_d.dcltn_isn
               AND sdi.port_cd = sdo.port_cd AND sdi.shpg_agnt_nbr = sdo.shpg_agnt_nbr AND sdi.do_nbr = sdo.do_nbr
               AND sdi.do_iss_dt = sdo.do_iss_dt
               AND vbi.port_cd = sdi.mfst_port_cd AND vbi.mfst_type = sdi.mfst_type AND vbi.mfst_nbr = sdi.mfst_nbr
               AND vbi.mfst_dt = sdi.mfst_dt AND vbi.bl_seq = sdi.bl_seq AND vbi.item_seq = sdi.item_seq
               AND vbi.port_cd = v_vc.port_cd AND vbi.mfst_type = v_vc.mfst_type AND vbi.mfst_nbr = v_vc.mfst_nbr
               AND vbi.mfst_dt = v_vc.mfst_dt AND vbi.cntnr_seq = v_vc.cntnr_seq;
        END IF;
        IF v_count = 0 THEN
            P_CNTNR_PK := NULL;
        ELSE
            P_CNTNR_PK := FORMS_APX.ROWID_FROM_URL(CNTNR_PK_CHECK.P_CNTNR_PK);    -- the ROWID read by the grid SQL
        END IF;
    END CNTNR_PK_CHECK;

    -- =========================================================================
    -- FORM LEVEL
    -- =========================================================================
    PROCEDURE PARAMETERS_ENTRY (P_DCLTN_ISN     IN     NUMBER,
                                P_CURR_PORT_CD  IN     NUMBER,
                                P_PAGE_PK          OUT VARCHAR2,
                                P_CNTNR_PK         OUT VARCHAR2)
    IS
    BEGIN
        P_CNTNR_PK := NULL;
        SELECT TRANSLATE(ROWIDTOCHAR(d.ROWID), '+/', '-_') INTO PARAMETERS_ENTRY.P_PAGE_PK
          FROM declarations d
         WHERE d.port_cd = PARAMETERS_ENTRY.P_CURR_PORT_CD AND d.dcltn_isn = PARAMETERS_ENTRY.P_DCLTN_ISN;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            P_PAGE_PK := NULL;
    END PARAMETERS_ENTRY;

    -- =========================================================================
    -- BLOCK DCLTN
    -- =========================================================================
    FUNCTION PORT_CD4_VALIDATION (P_PORT_CD4 IN NUMBER)
       RETURN VARCHAR2
    IS
        v_count NUMBER;
    BEGIN
        IF P_PORT_CD4 IS NULL THEN
            RETURN NULL;
        END IF;
        SELECT COUNT(sp.port_cd) INTO v_count FROM sd_ports sp
         WHERE sp.port_cd = PORT_CD4_VALIDATION.P_PORT_CD4 AND sp.port_status = 1;
        IF v_count = 0 THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 200);
        END IF;
        RETURN NULL;
    END PORT_CD4_VALIDATION;

    FUNCTION DCLTN_TYPE_CD_VALIDATION (P_DCLTN_MODE    IN NUMBER,
                                       P_DCLTN_TYPE_CD IN NUMBER)
       RETURN VARCHAR2
    IS
    BEGIN
        IF P_DCLTN_MODE = 2 AND P_DCLTN_TYPE_CD IS NOT NULL AND P_DCLTN_TYPE_CD NOT IN (3, 4) THEN
            RETURN c_msg_export_type;
        END IF;
        RETURN NULL;
    END DCLTN_TYPE_CD_VALIDATION;

    FUNCTION DCLTN_DT_VALIDATION (P_DCLTN_DT IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        RETURN FORMS_APX.HIJRI_DATE_ERROR(P_DCLTN_DT);
    END DCLTN_DT_VALIDATION;

    PROCEDURE DCLTN_EXECUTE_QUERY (P_PORT_CD4      IN     NUMBER,
                                   P_DCLTN_ISN2    IN     NUMBER,
                                   P_DCLTN_TYPE_CD IN     NUMBER,
                                   P_DCLTN_NBR     IN     NUMBER,
                                   P_DCLTN_DT      IN     VARCHAR2,
                                   P_DCLTN_MODE    IN     NUMBER,
                                   P_PAGE_PK          OUT VARCHAR2,
                                   P_CNTNR_PK         OUT VARCHAR2)
    IS
        v_dt    DATE := FORMS_APX.HIJRI_TEXT_TO_DATE(P_DCLTN_DT);
        v_count NUMBER;
    BEGIN
        P_PAGE_PK := NULL;
        P_CNTNR_PK := NULL;                                 -- a new declaration: no container chosen yet
        IF P_PORT_CD4 IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_port_required);
        END IF;
        FORMS_APX.CHECK_ERROR(PORT_CD4_VALIDATION(P_PORT_CD4));
        FORMS_APX.CHECK_ERROR(DCLTN_TYPE_CD_VALIDATION(P_DCLTN_MODE, P_DCLTN_TYPE_CD));
        IF P_DCLTN_ISN2 IS NULL AND (P_DCLTN_TYPE_CD IS NULL OR P_DCLTN_NBR IS NULL) THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_key_required);
        END IF;
        -- DCLTN_NBR.WHEN-VALIDATE-ITEM: more than one declaration of the number -> PU DECLTN_LOV (LOV_DCLTN.fmx); here
        -- the date narrows them (spec D2)
        SELECT COUNT(*) INTO v_count FROM declarations d
         WHERE d.port_cd = DCLTN_EXECUTE_QUERY.P_PORT_CD4
           AND (DCLTN_EXECUTE_QUERY.P_DCLTN_ISN2 IS NOT NULL AND d.dcltn_isn = DCLTN_EXECUTE_QUERY.P_DCLTN_ISN2
                OR DCLTN_EXECUTE_QUERY.P_DCLTN_ISN2 IS NULL AND d.dcltn_type_cd = DCLTN_EXECUTE_QUERY.P_DCLTN_TYPE_CD
                   AND d.dcltn_nbr = DCLTN_EXECUTE_QUERY.P_DCLTN_NBR)
           AND (v_dt IS NULL OR TRUNC(d.dcltn_dt) = TRUNC(v_dt));
        IF v_count = 0 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_record);
        ELSIF v_count > 1 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_many_dcltns);
        END IF;
        -- DCLTN block ORDER BY DCLTN_DT DESC: the one row found
        SELECT TRANSLATE(ROWIDTOCHAR(d.ROWID), '+/', '-_') INTO DCLTN_EXECUTE_QUERY.P_PAGE_PK FROM declarations d
         WHERE d.port_cd = DCLTN_EXECUTE_QUERY.P_PORT_CD4
           AND (DCLTN_EXECUTE_QUERY.P_DCLTN_ISN2 IS NOT NULL AND d.dcltn_isn = DCLTN_EXECUTE_QUERY.P_DCLTN_ISN2
                OR DCLTN_EXECUTE_QUERY.P_DCLTN_ISN2 IS NULL AND d.dcltn_type_cd = DCLTN_EXECUTE_QUERY.P_DCLTN_TYPE_CD
                   AND d.dcltn_nbr = DCLTN_EXECUTE_QUERY.P_DCLTN_NBR)
           AND (v_dt IS NULL OR TRUNC(d.dcltn_dt) = TRUNC(v_dt));
    END DCLTN_EXECUTE_QUERY;

    PROCEDURE DCLTN_POST_QUERY (P_PAGE_PK                    IN     VARCHAR2,
                                P_L_SDP_PORT_NAME               OUT VARCHAR2,
                                P_DCLTN_STA_CD                  OUT NUMBER,
                                P_L_DCLTNT_TYPE_NAME            OUT VARCHAR2,
                                P_L_DCLTN_STA_DESC              OUT VARCHAR2,
                                P_L_IMP_ARBC_IMPR_NAME          OUT VARCHAR2,
                                P_MESSAGE                    IN OUT VARCHAR2)
    IS
        v_d declarations%ROWTYPE := dcltn_row(P_PAGE_PK);
    BEGIN
        IF v_d.dcltn_isn IS NULL THEN
            RETURN;
        END IF;
        BEGIN
            SELECT sp.port_name INTO DCLTN_POST_QUERY.P_L_SDP_PORT_NAME FROM sd_ports sp WHERE sp.port_cd = v_d.port_cd;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN NULL;
        END;
        P_DCLTN_STA_CD := GET_ORG_DCLTN_STATUS(v_d.port_cd, v_d.dcltn_isn);
        BEGIN   -- CGFK$QRY_DCLTN_DCLTN_STATUS_FK
            SELECT ds.dcltn_sta_desc, dt.type_name INTO DCLTN_POST_QUERY.P_L_DCLTN_STA_DESC,
                   DCLTN_POST_QUERY.P_L_DCLTNT_TYPE_NAME
              FROM dcltn_status ds, dcltn_types dt
             WHERE ds.dcltn_sta_cd = DCLTN_POST_QUERY.P_DCLTN_STA_CD AND ds.dcltn_type_cd = v_d.dcltn_type_cd
               AND dt.type_id = ds.dcltn_type_cd;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                add_message(P_MESSAGE, c_msg_status_fk);
        END;
        BEGIN   -- CGFK$QRY_DCLTN_DCLTN_AGNT_IMPR
            SELECT imp.arbc_impr_name INTO DCLTN_POST_QUERY.P_L_IMP_ARBC_IMPR_NAME FROM importers imp
             WHERE imp.port_cd = v_d.port_cd AND imp.impr_nbr = v_d.agent_nbr;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                IF v_d.agent_nbr IS NOT NULL THEN
                    add_message(P_MESSAGE, c_msg_agent_error);
                END IF;
        END;
    END DCLTN_POST_QUERY;

    FUNCTION GET_ORG_DCLTN_STATUS (P_PORT_CD   IN NUMBER,
                                   P_DCLTN_ISN IN NUMBER)
       RETURN NUMBER
    IS
        v_sta_cd  NUMBER;
        v_type_cd NUMBER;
        v_org     NUMBER;
    BEGIN
        BEGIN
            SELECT d.dcltn_sta_cd, d.dcltn_type_cd INTO v_sta_cd, v_type_cd FROM declarations d
             WHERE d.port_cd = GET_ORG_DCLTN_STATUS.P_PORT_CD AND d.dcltn_isn = GET_ORG_DCLTN_STATUS.P_DCLTN_ISN;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                RETURN v_org;
        END;
        IF NOT (v_type_cd IN (1, 2) AND v_sta_cd = 6) AND NOT (v_type_cd IN (3, 4, 5, 6) AND v_sta_cd = 8) THEN
            v_org := v_sta_cd;
        ELSE
            BEGIN
                -- Forms: ROWNUM = 1 ... ORDER BY SUSPN_SEQ DESC (the ORDER BY runs after ROWNUM, kept as is)
                SELECT s.dcltn_sta_cd INTO v_org FROM dcltn_suspns s
                 WHERE s.port_cd = GET_ORG_DCLTN_STATUS.P_PORT_CD AND s.dcltn_isn = GET_ORG_DCLTN_STATUS.P_DCLTN_ISN
                   AND ROWNUM = 1;
            EXCEPTION
                WHEN NO_DATA_FOUND THEN NULL;
            END;
        END IF;
        RETURN v_org;
    END GET_ORG_DCLTN_STATUS;

    -- =========================================================================
    -- CONTAINER
    -- =========================================================================
    PROCEDURE CONTAINER_POST_QUERY (P_CNTNR_PK        IN     VARCHAR2,
                                    P_CNTNR_MRK          OUT VARCHAR2,
                                    P_CNTNR_SEQ          OUT NUMBER,
                                    P_L_CNTT_CNTNR_TYPE  OUT VARCHAR2)
    IS
        v_vc vssl_cntnrs%ROWTYPE := cntnr_row(P_CNTNR_PK);
    BEGIN
        P_CNTNR_MRK := v_vc.cntnr_mrk;
        P_CNTNR_SEQ := v_vc.cntnr_seq;
        BEGIN
            SELECT ct.cntnr_type INTO CONTAINER_POST_QUERY.P_L_CNTT_CNTNR_TYPE FROM cntnr_types ct WHERE ct.cntnr_type_cd = v_vc.cntnr_type_cd;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN NULL;
        END;
    END CONTAINER_POST_QUERY;

    -- =========================================================================
    -- BLOCK VC_INSPCTS
    -- =========================================================================
    PROCEDURE VC_INSPCTS_WHEN_CREATE_RECORD (P_PAGE_PK              IN     VARCHAR2,
                                             P_CNTNR_PK             IN     VARCHAR2,
                                             P_OPRTN_MODE           IN     NUMBER,
                                             P_DCLTN_MODE           IN     NUMBER,
                                             SSO_APP_USER           IN     VARCHAR2,
                                             P_INSPCT_ACTN_SEQ         OUT NUMBER,
                                             P_INSPCT_ACTN_CD          OUT NUMBER,
                                             P_INSPCT_RESULT_CD        OUT NUMBER,
                                             P_INSPCT_STA_CD           OUT NUMBER,
                                             P_INSPCT_USER_ID          OUT VARCHAR2,
                                             P_INSPECTION_ALLOWED      OUT VARCHAR2,
                                             P_RESULT_ENTERABLE        OUT VARCHAR2,
                                             P_MESSAGE              IN OUT VARCHAR2)
    IS
        v_d  declarations%ROWTYPE := dcltn_row(P_PAGE_PK);
        v_vc vssl_cntnrs%ROWTYPE  := cntnr_row(P_CNTNR_PK);
    BEGIN
        P_INSPECTION_ALLOWED := 'N';
        P_RESULT_ENTERABLE := 'N';
        IF v_d.dcltn_isn IS NULL OR v_vc.cntnr_seq IS NULL THEN
            RETURN;
        END IF;
        P_INSPCT_USER_ID := SSO_APP_USER;
        P_INSPCT_STA_CD := CASE WHEN P_OPRTN_MODE = 2 THEN 2 ELSE 1 END;
        IF P_OPRTN_MODE IN (1, 2) THEN
            P_INSPCT_ACTN_CD := 0; P_INSPCT_RESULT_CD := 0;
        ELSIF P_OPRTN_MODE IN (3, 4) THEN
            P_INSPCT_ACTN_CD := 1; P_INSPCT_RESULT_CD := 2;
        ELSIF P_OPRTN_MODE = 5 THEN
            P_INSPCT_ACTN_CD := 2; P_INSPCT_RESULT_CD := 2;
        ELSIF P_OPRTN_MODE = 6 THEN
            P_INSPCT_ACTN_CD := 4; P_INSPCT_RESULT_CD := 2;
        END IF;
        SELECT NVL(MAX(ci.inspct_actn_seq) + 1, 1) INTO VC_INSPCTS_WHEN_CREATE_RECORD.P_INSPCT_ACTN_SEQ FROM vssl_cntnr_inspcts ci
         WHERE ci.port_cd = v_vc.port_cd AND ci.mfst_type = v_vc.mfst_type AND ci.mfst_nbr = v_vc.mfst_nbr
           AND ci.mfst_dt = v_vc.mfst_dt AND ci.cntnr_seq = v_vc.cntnr_seq;
        P_INSPECTION_ALLOWED := inspection_allowed(v_d, v_vc, P_OPRTN_MODE, P_DCLTN_MODE, P_MESSAGE);
        -- Make_Field_Entrable('INSPCT_RESULT_CD', TRUE) in the modes 5 / 6 when the record is allowed
        P_RESULT_ENTERABLE := P_INSPECTION_ALLOWED;
    END VC_INSPCTS_WHEN_CREATE_RECORD;

    FUNCTION INSPCT_RESULT_CD_VALIDATION (P_INSPCT_RESULT_CD IN NUMBER)
       RETURN VARCHAR2
    IS
    BEGIN
        IF NVL(P_INSPCT_RESULT_CD, -1) NOT IN (1, 3, 4, 5) THEN
            RETURN c_msg_result_error;
        END IF;
        RETURN NULL;
    END INSPCT_RESULT_CD_VALIDATION;

    PROCEDURE VC_INSPCTS_PRE_INSERT (P_PAGE_PK           IN     VARCHAR2,
                                     P_CNTNR_PK          IN     VARCHAR2,
                                     P_OPRTN_MODE        IN     NUMBER,
                                     P_DCLTN_MODE        IN     NUMBER,
                                     P_INSPCT_RESULT_CD  IN     NUMBER,
                                     P_INSPCT_RMRKS      IN     VARCHAR2,
                                     P_INSPCT_ACTN_SEQ      OUT NUMBER,
                                     P_CURR_PORT_CD      IN     NUMBER,
                                     SSO_APP_USER        IN     VARCHAR2,
                                     P_GLOBAL_V_WS_ID    IN     VARCHAR2)
    IS
        v_d       declarations%ROWTYPE := dcltn_row(P_PAGE_PK);
        v_vc      vssl_cntnrs%ROWTYPE  := open_cntnr(P_CNTNR_PK);
        v_text    VARCHAR2(4000);
        v_type    NUMBER;
        v_host    VARCHAR2(100);
        v_isclear VARCHAR2(20);
        v_return  VARCHAR2(500);
        v_scan_id VARCHAR2(100);              -- VC_INSPCTS.XRAY_SCAN_ID of the new record: not set by the form (spec D5)
    BEGIN
        -- the page may be old: the stage checks of WHEN-CREATE-RECORD again
        IF inspection_allowed(v_d, v_vc, P_OPRTN_MODE, P_DCLTN_MODE, v_text) = 'N' THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(REPLACE(v_text, '<br>', ' - '));
        END IF;
        FORMS_APX.CHECK_ERROR(INSPCT_RESULT_CD_VALIDATION(P_INSPCT_RESULT_CD));
        v_type := CASE P_OPRTN_MODE WHEN 1 THEN 7 WHEN 2 THEN 8 WHEN 3 THEN 9 WHEN 4 THEN 10 WHEN 5 THEN 11
                                    WHEN 6 THEN 12 END;
        add_activity(v_type, cntnr_key(v_vc), P_CURR_PORT_CD, SSO_APP_USER, P_GLOBAL_V_WS_ID);
        SELECT NVL(MAX(ci.inspct_actn_seq) + 1, 1) INTO VC_INSPCTS_PRE_INSERT.P_INSPCT_ACTN_SEQ FROM vssl_cntnr_inspcts ci
         WHERE ci.port_cd = v_vc.port_cd AND ci.mfst_type = v_vc.mfst_type AND ci.mfst_nbr = v_vc.mfst_nbr
           AND ci.mfst_dt = v_vc.mfst_dt AND ci.cntnr_seq = v_vc.cntnr_seq;
        -- X-ray system: setEWSResult (the container is clear unless the result is 5)
        BEGIN
            v_host := ws_host(P_GLOBAL_V_WS_ID);
            v_isclear := CASE WHEN P_INSPCT_RESULT_CD <> 5 THEN 'TRUE' ELSE 'FALSE' END;
            IF xray_flag('XRAY_SETEWRSULT_FLAG', 'Y') = 'Y' THEN
                -- TODO: signature of XRAYHOST.setEWSResultCall in the database (Forms passes 4 arguments)
                v_return := xrayhost.setewsresultcall(v_scan_id, v_isclear, P_INSPCT_RMRKS, v_host);
                IF v_return IN ('NOSUCHCASEEXCEPTION', 'XCASEAREAOVERFLOWEXCEPTION') THEN
                    FORMS_APX.DISPLAY_ARABIC_ERROR(18, 357);
                ELSIF v_return = 'RMIEXCEPTION' THEN
                    FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_xray_send);
                ELSIF v_return = 'INVALIDEWSDDECISION' THEN
                    FORMS_APX.DISPLAY_ARABIC_ERROR(18, 359);
                ELSIF v_return = 'NORELEASABLEEXCEPTION' THEN
                    FORMS_APX.DISPLAY_ARABIC_ERROR(18, 361);
                END IF;
            END IF;
        EXCEPTION
            WHEN OTHERS THEN
                -- Forms: WHEN OTHERS -> MESSAGE + RAISE FORM_TRIGGER_FAILURE (hides the text of the error above)
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_xray_tech);
        END;
    END VC_INSPCTS_PRE_INSERT;

    PROCEDURE VC_INSPCTS_INSERT (P_CNTNR_PK          IN     VARCHAR2,
                                 P_INSPCT_ACTN_SEQ   IN     NUMBER,
                                 P_INSPCT_ACTN_CD    IN     NUMBER,
                                 P_INSPCT_RESULT_CD  IN     NUMBER,
                                 P_INSPCT_RMRKS      IN     VARCHAR2,
                                 P_INSPCT_STA_CD     IN     NUMBER,
                                 SSO_APP_USER        IN     VARCHAR2,
                                 P_MESSAGE              OUT VARCHAR2)
    IS
        v_vc vssl_cntnrs%ROWTYPE := open_cntnr(P_CNTNR_PK);
    BEGIN
        INSERT INTO vssl_cntnr_inspcts (port_cd, mfst_type, mfst_nbr, mfst_dt, cntnr_seq, inspct_actn_seq,
                                        inspct_actn_date, inspct_actn_time, inspct_actn_cd, inspct_result_cd,
                                        inspct_rmrks, inspct_sta_cd, user_id, user_port_cd)
        VALUES (v_vc.port_cd, v_vc.mfst_type, v_vc.mfst_nbr, v_vc.mfst_dt, v_vc.cntnr_seq,
                VC_INSPCTS_INSERT.P_INSPCT_ACTN_SEQ, FORMS_APX.CUR_HIJ_DATE, SYSDATE,
                VC_INSPCTS_INSERT.P_INSPCT_ACTN_CD, VC_INSPCTS_INSERT.P_INSPCT_RESULT_CD,
                VC_INSPCTS_INSERT.P_INSPCT_RMRKS, VC_INSPCTS_INSERT.P_INSPCT_STA_CD,
                VC_INSPCTS_INSERT.SSO_APP_USER, v_vc.port_cd);
        P_MESSAGE := c_msg_saved;
    END VC_INSPCTS_INSERT;

    -- =========================================================================
    -- FUNCTIONS
    -- =========================================================================
    PROCEDURE CHECK_FUNCTION (FUNCTION_CODE IN VARCHAR2,
                              P_CNTNR_PK    IN VARCHAR2)
    IS
    BEGIN
        IF UPPER(TRIM(FUNCTION_CODE)) = 'DSP_CNTNR_XRAY_IMG' THEN
            IF cntnr_row(P_CNTNR_PK).cntnr_seq IS NULL THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_cntnr);
            END IF;
            -- TMPLT_MOD_CALL with P_MFST_TYPE / P_CNTNR_SEQ / P_MFST_DT / P_MFST_NBR: the image form is not converted
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_not_converted);
        ELSE
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_unknown_fun);
        END IF;
    END CHECK_FUNCTION;

    -- =========================================================================
    -- PACKAGE VERSION   (SELECT SPSS7502.PKG_VERSION FROM dual;)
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
    -- -- APEX-DA: PRE-FORM SET_TAB_PAGE_PROPERTY CG$M_TAB_1_PAGE_1 / 2 -> server-side conditions on P7502_P_DCLTN_MODE.
    -- -- APEX-DA: WHEN-NEW-FORM-INSTANCE DCLTN_TYPE_CD := 3 in export mode -> default of P7502_DCLTN_TYPE_CD.
    -- -- APEX-DA: SET_COLOR / CNTNR_RESULT_COLOR (VA_GREEN / RED ...) -> the result text in the grids (spec D7).
    -- -- APEX-DA: Rstrct_List_Values -> static LOV LOV_MANUAL_INSPECTION_RESULTS (results 0 - 5 of the modes 5 / 6).
    -- -- APEX-DA: MAKE_BLOCK_QUERY_ONLY / MAKE_BLOCK_FULL_OPERATION -> region VC_INSPCTS_NEW shown when
    --    P7502_INSPECTION_ALLOWED = 'Y'.
END SPSS7502;
/
SHOW ERRORS
