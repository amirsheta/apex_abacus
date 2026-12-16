-- =============================================================================
-- Package body: SPSS8720   (matches spss8720_spec.sql - f345 standard)
-- Source form : SPSS8720.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-12-16   (see the spec history)
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK, no V('...'),
--        parameters named after their binds without I_ / IO_ / O_; inside SQL every parameter is qualified with its
--        member name; identifiers <= 30 bytes. Common helpers: FORMS_APX.
-- Status: NOT COMPILED.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8720
AS
    c_fun_container     CONSTANT VARCHAR2(30)  := 'ADD_CNTNR_INST';
    c_fun_declaration   CONSTANT VARCHAR2(30)  := 'ADD_DCLTN_INST';
    c_inst_container    CONSTANT NUMBER        := 8;    -- ADD_INSTRUCTION(8)
    c_inst_declaration  CONSTANT NUMBER        := 9;    -- ADD_INSTRUCTION(9)
    c_activity_inst     CONSTANT NUMBER        := 25;   -- ACTIVITY.ADD_ACTIVITY(25, 1, 1, port!inst_isn)
    c_activity_dcltn    CONSTANT NUMBER        := 21;   -- ACTIVITY.ADD_ACTIVITY(21, 1, 42, port!dcltn_isn)
    c_inst_source       CONSTANT VARCHAR2(30)  := 'التفتيش المعاكس';
    c_msg_search        CONSTANT VARCHAR2(100) := 'رقم الحاوية';
    c_msg_confirm_cntnr CONSTANT VARCHAR2(200) := 'سوف يتم اضافة تعليمات على الحاوية لايقاف أي بيان يرتبط بها..هل تريد الاستمرار؟';
    c_msg_confirm_dcltn CONSTANT VARCHAR2(200) := 'سوف يتم اضافة تعليمات على البيان و ايقافه..هل تريد الاستمرار؟';
    c_msg_second_inst   CONSTANT VARCHAR2(200) := 'لا يمكن اضافة تعليمات للمرة الثانية على نفس الحاوية.. يوجد تعليمة سابقة سارية ';
    c_msg_bad_status    CONSTANT VARCHAR2(200) := 'لا يمكن اضافة تعليمات على بيان استيراد في الحالة المعروضة';
    c_msg_done          CONSTANT VARCHAR2(200) := 'تم اضافة التعليمات بنجاح';
    c_msg_no_container  CONSTANT VARCHAR2(200) := 'اختر الحاوية أولا';           -- APEX only (Forms: current record)
    c_msg_no_dlvy_item  CONSTANT VARCHAR2(200) := 'اختر صنف اذن التسليم أولا';   -- APEX only (Forms: current record)

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================
    -- ACTIVITY.ADD_ACTIVITY of CIC_LIB.pld -> ACTIVITY_DB with the f345 items (as SPSS7200)
    PROCEDURE add_activity (p_object       IN NUMBER,
                            p_subject      IN NUMBER,
                            p_type         IN NUMBER,
                            p_key          IN VARCHAR2,
                            p_curr_port_cd IN VARCHAR2,
                            p_user_id      IN VARCHAR2,
                            p_ws_id        IN VARCHAR2)
    IS
        v_msg VARCHAR2(2000);
    BEGIN
        IF activity_db.add_activity(p_object, p_subject, p_type, p_key,
                                    p_curr_port_cd, p_user_id, p_ws_id, v_msg) = 0 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(v_msg);
        END IF;
    END add_activity;

    -- current record of VC (selected row of the grid VC)
    FUNCTION container_mark (p_vc_row_id IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_mark vssl_cntnrs.cntnr_mrk%TYPE;
    BEGIN
        SELECT vc.cntnr_mrk
          INTO v_mark
          FROM vssl_cntnrs vc
         WHERE vc.ROWID = CHARTOROWID(container_mark.p_vc_row_id);
        RETURN v_mark;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN NULL;
    END container_mark;

    -- current record of SEA_DLVY_ITEMS: declaration of its delivery order (CGFK$QRY_SEA_DLVY_ITEMS_SDI_SD)
    PROCEDURE delivery_declaration (p_sdi_row_id   IN  VARCHAR2,
                                    p_dcltn_isn    OUT NUMBER,
                                    p_dcltn_sta_cd OUT NUMBER,
                                    p_dcltn_type   OUT NUMBER)
    IS
    BEGIN
        SELECT sdo.dcltn_isn, dc.dcltn_sta_cd, dc.dcltn_type_cd
          INTO p_dcltn_isn, p_dcltn_sta_cd, p_dcltn_type
          FROM sea_dlvy_items sdi, sea_dlvy_orders sdo, declarations dc
         WHERE sdi.ROWID = CHARTOROWID(delivery_declaration.p_sdi_row_id)
           AND sdo.port_cd = sdi.port_cd AND sdo.shpg_agnt_nbr = sdi.shpg_agnt_nbr
           AND sdo.do_nbr = sdi.do_nbr AND sdo.do_iss_dt = sdi.do_iss_dt
           AND dc.port_cd (+) = sdo.port_cd AND dc.dcltn_isn (+) = sdo.dcltn_isn;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            p_dcltn_isn := NULL;
            p_dcltn_sta_cd := NULL;
            p_dcltn_type := NULL;
    END delivery_declaration;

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
    -- BLOCK SEARCH_BLK
    -- =========================================================================
    PROCEDURE SEARCH_CHECK (P_SEARCH_CNTNR IN VARCHAR2)
    IS
    BEGIN
        FORMS_APX.CHECK_ERROR(FORMS_APX.REQUIRED_VALIDATION(ITEM_VALUE => P_SEARCH_CNTNR, ITEM_LABEL => c_msg_search));
    END SEARCH_CHECK;

    -- =========================================================================
    -- FUNCTIONS
    -- =========================================================================
    PROCEDURE CHECK_FUNCTION (FUNCTION_CODE   IN     VARCHAR2,
                              P_VC_ROW_ID     IN     VARCHAR2,
                              P_SDI_ROW_ID    IN     VARCHAR2,
                              P_CONFIRM_TEXT     OUT VARCHAR2)
    IS
    BEGIN
        IF FUNCTION_CODE = c_fun_container THEN
            IF container_mark(P_VC_ROW_ID) IS NULL THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_container);
            END IF;
            P_CONFIRM_TEXT := c_msg_confirm_cntnr;
        ELSIF FUNCTION_CODE = c_fun_declaration THEN
            IF P_SDI_ROW_ID IS NULL THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_dlvy_item);
            END IF;
            P_CONFIRM_TEXT := c_msg_confirm_dcltn;
        END IF;
    END CHECK_FUNCTION;

    -- Source: PU ADD_INSTRUCTION (checks after the CONFIRM, as in Forms)
    PROCEDURE EXEC_FUNS (FUNCTION_CODE      IN     VARCHAR2,
                         P_VC_ROW_ID        IN     VARCHAR2,
                         P_SDI_ROW_ID       IN     VARCHAR2,
                         P_CURR_PORT_CD     IN     VARCHAR2,
                         SSO_APP_USER       IN     VARCHAR2,
                         P_GLOBAL_V_WS_ID   IN     VARCHAR2,
                         P_MESSAGE             OUT VARCHAR2)
    IS
        v_inst_type    NUMBER;
        v_inst_isn     NUMBER;
        v_today        DATE := FORMS_APX.CUR_HIJ_DATE;
        v_stop_sta_cd  NUMBER;
        v_dcltn_isn    NUMBER;
        v_dcltn_sta_cd NUMBER;
        v_dcltn_type   NUMBER;
        v_cntnr_mrk    VARCHAR2(30);
        v_suspn_seq    NUMBER;
        v_prev_inst    NUMBER;
    BEGIN
        IF FUNCTION_CODE = c_fun_container THEN
            v_inst_type := c_inst_container;
        ELSIF FUNCTION_CODE = c_fun_declaration THEN
            v_inst_type := c_inst_declaration;
        ELSE
            RETURN;
        END IF;
        IF v_inst_type = c_inst_container THEN
            v_cntnr_mrk := container_mark(P_VC_ROW_ID);
            v_stop_sta_cd := 3;
            SELECT COUNT(1)
              INTO v_prev_inst
              FROM cstms_insts ci
             WHERE ci.sea_cntnr_mrk = v_cntnr_mrk AND ci.inst_status = 1;
            IF v_prev_inst > 0 THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_second_inst);
            END IF;
        ELSE
            delivery_declaration(P_SDI_ROW_ID, v_dcltn_isn, v_dcltn_sta_cd, v_dcltn_type);
            IF v_dcltn_sta_cd = 5 THEN
                v_stop_sta_cd := 2;
            ELSIF v_dcltn_sta_cd IN (6, 9, 12, 14) THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_bad_status);
            ELSE
                v_stop_sta_cd := 3;
            END IF;
        END IF;
        v_inst_isn := gnrl.get_sequence_value(P_CURR_PORT_CD, 'INST_SEQ');
        INSERT INTO cstms_insts (port_cd, inst_isn, inst_dt, inst_status, inst_source, inst_type,
                                 sea_cntnr_mrk, dcltn_isn, user_id, for_export, stop_sta_cd)
        VALUES (EXEC_FUNS.P_CURR_PORT_CD, v_inst_isn, v_today, 1, c_inst_source, v_inst_type,
                v_cntnr_mrk, v_dcltn_isn, EXEC_FUNS.SSO_APP_USER, 0, v_stop_sta_cd);
        add_activity(c_activity_inst, 1, 1, P_CURR_PORT_CD || '!' || v_inst_isn, P_CURR_PORT_CD, SSO_APP_USER,
                     P_GLOBAL_V_WS_ID);
        IF v_inst_type = c_inst_declaration THEN
            SELECT NVL(MAX(s.suspn_seq), 0) + 1
              INTO v_suspn_seq
              FROM dcltn_suspns s
             WHERE s.port_cd = EXEC_FUNS.P_CURR_PORT_CD AND s.dcltn_isn = v_dcltn_isn;
            INSERT INTO dcltn_suspns (port_cd, dcltn_isn, suspn_seq, inst_isn, suspn_dt, dcltn_type_cd, dcltn_sta_cd)
            VALUES (EXEC_FUNS.P_CURR_PORT_CD, v_dcltn_isn, v_suspn_seq, v_inst_isn, v_today, v_dcltn_type, v_dcltn_sta_cd);
            UPDATE declarations d
               SET d.dcltn_sta_cd = 6
             WHERE d.port_cd = EXEC_FUNS.P_CURR_PORT_CD AND d.dcltn_isn = v_dcltn_isn;
            add_activity(c_activity_dcltn, 1, 42, P_CURR_PORT_CD || '!' || v_dcltn_isn, P_CURR_PORT_CD, SSO_APP_USER,
                         P_GLOBAL_V_WS_ID);
        END IF;
        P_MESSAGE := c_msg_done;   -- Forms FORMS_DDL('COMMIT') + DISPALERT INFORMATION; the APEX request commits
    END EXEC_FUNS;
END SPSS8720;
/
SHOW ERRORS
