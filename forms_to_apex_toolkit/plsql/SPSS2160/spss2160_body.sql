-- =============================================================================
-- Package body: SPSS2160 - bill of lading endorsement requests (طلبات تجيير البوالص)
-- Source form : SPSS2160.fmb, block BILL_TRANSFORM_RQSTS
-- Author      : Claude Code
-- Created     : 2026-12-16
-- Version     : 001 (see the spec for the history)
-- Status      : NOT COMPILED.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS2160 AS

    c_under_review CONSTANT NUMBER := 1;   -- CG_REF_CODES TRANSFORM_REQ_STAT: قيد المراجعه
    c_approved     CONSTANT NUMBER := 2;   -- تمت الموافقة
    c_rejected     CONSTANT NUMBER := 3;   -- الطلب مرفوض
    c_head_office  CONSTANT NUMBER := 99;

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================
    -- Source: V_CURR_PORT_CD := TO_NUMBER(NVL(gnrl.get_customs_setting('PORT_CD', 999), 0)) of every trigger
    FUNCTION current_port RETURN NUMBER
    IS
    BEGIN
        RETURN TO_NUMBER(NVL(gnrl.get_customs_setting('PORT_CD', 999), 0));
    END current_port;

    FUNCTION request (p_page_pk IN VARCHAR2) RETURN bill_transform_rqsts%ROWTYPE
    IS
        v_row bill_transform_rqsts%ROWTYPE;
    BEGIN
        IF p_page_pk IS NOT NULL THEN
            SELECT * INTO v_row FROM bill_transform_rqsts btr WHERE btr.ROWID = CHARTOROWID(p_page_pk);
        END IF;
        RETURN v_row;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN v_row;
    END request;

    FUNCTION user_name (p_user_id IN VARCHAR2, p_port_cd IN VARCHAR2) RETURN VARCHAR2
    IS
        v_name sc_users.usr_aname%TYPE;
    BEGIN
        SELECT su.usr_aname INTO v_name FROM sc_users su WHERE su.user_id = p_user_id AND su.port_cd = p_port_cd;
        RETURN v_name;
    EXCEPTION
        WHEN OTHERS THEN   -- Forms: EXCEPTION WHEN OTHERS THEN NULL
            RETURN NULL;
    END user_name;

    FUNCTION decided (p_decision IN NUMBER) RETURN BOOLEAN
    IS
    BEGIN
        RETURN NVL(p_decision, 0) IN (c_approved, c_rejected);
    END decided;

    -- Source: POST-QUERY role branches (+ PU DISABLE_*_REGION). Returns the stage the user may decide
    -- (SEC_EMP / SEC_MGR / FIN_EMP / FIN_MGR), ALL (no role branch ran: DISABLE_FULL_BLOCK(0)) or NONE,
    -- and the STR.DISPALERT text of the branch. The later branch wins, as in Forms.
    PROCEDURE open_stage (p_row          IN     bill_transform_rqsts%ROWTYPE,
                          p_user_id      IN     VARCHAR2,
                          p_stage           OUT VARCHAR2,
                          p_message         OUT VARCHAR2)
    IS
    BEGIN
        p_stage := 'ALL';
        IF current_port <> c_head_office OR NVL(p_row.trnsform_req_status, 0) <> c_under_review THEN
            p_stage := 'NONE';   -- WHEN-NEW-FORM-INSTANCE / POST-QUERY DISABLE_FULL_BLOCK(1)
            RETURN;
        END IF;
        IF USER_ROLE('SEC_EMP', p_user_id) = 1 THEN
            p_stage := CASE WHEN decided(p_row.security_decision_emp) THEN 'NONE' ELSE 'SEC_EMP' END;
        END IF;
        IF USER_ROLE('SEC_MGR', p_user_id) = 1 THEN
            IF decided(p_row.security_decision_mngr) THEN
                p_stage := 'NONE';
            ELSIF NOT decided(p_row.security_decision_emp) THEN
                p_stage := 'NONE';
                p_message := 'المعاملة في انتظار قرار موظف قسم المنافيست';
            ELSE
                p_stage := 'SEC_MGR';
            END IF;
        END IF;
        IF USER_ROLE('FIN_EMP', p_user_id) = 1 THEN
            IF decided(p_row.financial_decision_emp) THEN
                p_stage := 'NONE';
            ELSIF NOT decided(p_row.security_decision_mngr) THEN
                p_stage := 'NONE';
                p_message := 'المعاملة في انتظار رد قسم المنافيست';
            ELSE
                p_stage := 'FIN_EMP';
            END IF;
        END IF;
        IF USER_ROLE('FIN_MGR', p_user_id) = 1 THEN
            IF decided(p_row.financial_decision_mngr) THEN
                p_stage := 'NONE';
            ELSIF NOT decided(p_row.security_decision_mngr) THEN
                p_stage := 'NONE';
                p_message := 'المعاملة في انتظار رد قسم المنافيست';
            ELSIF NOT decided(p_row.financial_decision_emp) THEN
                p_stage := 'NONE';
                p_message := 'المعاملة في انتظار رد موظف ادارة المالية';
            ELSE
                p_stage := 'FIN_MGR';
            END IF;
        END IF;
    END open_stage;

    -- =========================================================================
    -- f345 HELPERS
    -- =========================================================================
    PROCEDURE P0_PAGE_PK_CHECK (P_PAGE_PK IN OUT VARCHAR2)
    IS
        v_count NUMBER;
    BEGIN
        IF P_PAGE_PK IS NULL THEN
            RETURN;
        END IF;
        P_PAGE_PK := FORMS_APX.ROWID_FROM_URL(P_PAGE_PK);   -- URL-safe ROWID of page 216001 -> ROWID
        SELECT COUNT(*) INTO v_count FROM bill_transform_rqsts btr WHERE btr.ROWID = CHARTOROWID(P0_PAGE_PK_CHECK.P_PAGE_PK);
        IF v_count = 0 THEN
            P_PAGE_PK := NULL;
        END IF;
    EXCEPTION
        WHEN OTHERS THEN   -- not a ROWID (ORA-01410)
            P_PAGE_PK := NULL;
    END P0_PAGE_PK_CHECK;

    -- =========================================================================
    -- FORM LEVEL
    -- =========================================================================
    FUNCTION USER_ROLE (P_ROLE       IN VARCHAR2,
                        SSO_APP_USER IN VARCHAR2)
       RETURN NUMBER
    IS
        v_count NUMBER;
        v_port  NUMBER := current_port;
    BEGIN
        SELECT COUNT(*)
          INTO v_count
          FROM sc_users su
         WHERE UPPER(su.user_id) = UPPER(USER_ROLE.SSO_APP_USER)
           AND su.port_cd = v_port
           AND (   (USER_ROLE.P_ROLE = 'SEC_MGR' AND su.class_cd = 28 AND su.job_id = 1)
                OR (USER_ROLE.P_ROLE = 'SEC_EMP' AND su.class_cd = 28 AND su.job_id = 2)
                OR (USER_ROLE.P_ROLE = 'FIN_EMP' AND su.class_cd = 14 AND su.job_id = 2)
                OR (USER_ROLE.P_ROLE = 'FIN_MGR' AND su.class_cd = 14 AND su.job_id IN (1, 13)));
        -- Forms: IF V_x = 1 THEN :GLOBAL.x := 1 (exactly one row)
        RETURN CASE WHEN v_count = 1 THEN 1 ELSE 0 END;
    END USER_ROLE;

    PROCEDURE WHEN_NEW_FORM_INSTANCE (SSO_APP_USER IN     VARCHAR2,
                                      P_PORT_NAME     OUT VARCHAR2)
    IS
        v_port      NUMBER := current_port;
        v_emp_allow NUMBER;
    BEGIN
        BEGIN
            SELECT sp.port_name INTO WHEN_NEW_FORM_INSTANCE.P_PORT_NAME FROM sd_ports sp WHERE sp.port_cd = v_port;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                P_PORT_NAME := NULL;
        END;
        -- :GLOBAL.NEW_EMP_ALLOW (users COC%) is computed in Forms but never read: not converted.
        SELECT COUNT(*)
          INTO v_emp_allow
          FROM sc_users su
         WHERE su.user_id = WHEN_NEW_FORM_INSTANCE.SSO_APP_USER
           AND su.port_cd = v_port
           AND ((su.class_cd = 28 AND su.job_id IN (1, 2)) OR (su.class_cd = 14 AND su.job_id IN (1, 2, 13)));
        IF v_emp_allow = 0 THEN
            FORMS_APX.CHECK_ERROR('لا يمكن العمل علي الشاشة الا من خلال المسئولين في قسم المنافسيت او المسئولين الماليين');
        END IF;
    END WHEN_NEW_FORM_INSTANCE;

    -- =========================================================================
    -- BLOCK BILL_TRANSFORM_RQSTS
    -- =========================================================================
    PROCEDURE POST_QUERY (P_PAGE_PK                     IN     VARCHAR2,
                          P_CURR_PORT_CD                IN     VARCHAR2,
                          SSO_APP_USER                  IN     VARCHAR2,
                          P_PORT_NAME                      OUT VARCHAR2,
                          P_MFST_TYPE_NAME                 OUT VARCHAR2,
                          P_MFST_DT                        OUT VARCHAR2,
                          P_SALES_IMPR_NAME                OUT VARCHAR2,
                          P_SALLER_CR                      OUT VARCHAR2,
                          P_BUYER_IMPR_NAME                OUT VARCHAR2,
                          P_BUYER_CR                       OUT VARCHAR2,
                          P_BL_NBR                         OUT VARCHAR2,
                          P_SECURITY_EMP                IN OUT VARCHAR2,
                          P_SECURITY_MNGR               IN OUT VARCHAR2,
                          P_FINANCIAL_EMP               IN OUT VARCHAR2,
                          P_FINANCIAL_MNGR              IN OUT VARCHAR2,
                          P_SECURITY_EMP_NAME              OUT VARCHAR2,
                          P_SECURITY_MNGR_NAME             OUT VARCHAR2,
                          P_FINANCIAL_EMP_NAME             OUT VARCHAR2,
                          P_FINANCIAL_MGR_NAME             OUT VARCHAR2,
                          P_REJECT_REASON_SECURITY    OUT VARCHAR2,
                          P_REJECT_REASON_FINANCE     OUT VARCHAR2,
                          P_WAITING_MESSAGE                OUT VARCHAR2)
    IS
        v_row   bill_transform_rqsts%ROWTYPE := request(P_PAGE_PK);
        v_stage VARCHAR2(10);
    BEGIN
        IF v_row.port_cd IS NULL THEN
            RETURN;
        END IF;
        P_MFST_DT := FORMS_APX.HIJRI_TEXT(v_row.mfst_dt);
        BEGIN   -- Forms: one block with EXCEPTION WHEN OTHERS THEN NULL
            SELECT sp.port_name INTO POST_QUERY.P_PORT_NAME FROM sd_ports sp WHERE sp.port_cd = v_row.port_cd;
            IF v_row.mfst_type IS NOT NULL THEN
                SELECT crc.rv_meaning INTO POST_QUERY.P_MFST_TYPE_NAME
                  FROM cg_ref_codes crc
                 WHERE crc.rv_domain = 'MFST_TYPES' AND crc.rv_low_value = TO_CHAR(v_row.mfst_type);
            END IF;
            IF v_row.saller_impr_nbr IS NOT NULL THEN
                SELECT imp.arbc_impr_name, imp.bus_id INTO POST_QUERY.P_SALES_IMPR_NAME, POST_QUERY.P_SALLER_CR
                  FROM importers imp
                 WHERE imp.port_cd = v_row.port_cd AND imp.impr_nbr = v_row.saller_impr_nbr;
            END IF;
            IF v_row.buyer_impr_nbr IS NOT NULL THEN
                SELECT imp.arbc_impr_name, imp.bus_id INTO POST_QUERY.P_BUYER_IMPR_NAME, POST_QUERY.P_BUYER_CR
                  FROM importers imp
                 WHERE imp.port_cd = v_row.port_cd AND imp.impr_nbr = v_row.buyer_impr_nbr;
            END IF;
            IF v_row.mfst_nbr IS NOT NULL THEN
                SELECT vb.bl_nbr INTO POST_QUERY.P_BL_NBR
                  FROM vssl_bls vb
                 WHERE vb.port_cd = v_row.port_cd AND vb.mfst_type = v_row.mfst_type AND vb.mfst_nbr = v_row.mfst_nbr
                   AND vb.mfst_dt = v_row.mfst_dt AND vb.bl_seq = v_row.bl_seq;
            END IF;
        EXCEPTION
            WHEN OTHERS THEN
                NULL;
        END;
        open_stage(v_row, SSO_APP_USER, v_stage, P_WAITING_MESSAGE);
        -- the current user fills the empty user of the stages (Forms: SECURITY_EMP / SECURITY_MNGR always,
        -- FINANCIAL_EMP / FINANCIAL_MNGR only in the branch that opens the stage)
        P_SECURITY_EMP   := NVL(P_SECURITY_EMP, SSO_APP_USER);
        P_SECURITY_MNGR  := NVL(P_SECURITY_MNGR, SSO_APP_USER);
        IF v_stage = 'FIN_EMP' THEN
            P_FINANCIAL_EMP := NVL(P_FINANCIAL_EMP, SSO_APP_USER);
        ELSIF v_stage = 'FIN_MGR' THEN
            P_FINANCIAL_MNGR := NVL(P_FINANCIAL_MNGR, SSO_APP_USER);
        END IF;
        IF (v_row.security_decision_mngr = c_rejected OR v_row.security_decision_emp = c_rejected)
           AND v_row.reject_description IS NOT NULL THEN
            P_REJECT_REASON_SECURITY := v_row.reject_description;
        END IF;
        IF (v_row.financial_decision_mngr = c_rejected OR v_row.financial_decision_emp = c_rejected)
           AND v_row.reject_description IS NOT NULL THEN
            P_REJECT_REASON_FINANCE := v_row.reject_description;
        END IF;
        P_SECURITY_MNGR_NAME := user_name(P_SECURITY_MNGR, P_CURR_PORT_CD);
        P_SECURITY_EMP_NAME  := user_name(P_SECURITY_EMP, P_CURR_PORT_CD);
        P_FINANCIAL_EMP_NAME := user_name(P_FINANCIAL_EMP, P_CURR_PORT_CD);
        P_FINANCIAL_MGR_NAME := user_name(P_FINANCIAL_MNGR, P_CURR_PORT_CD);
    END POST_QUERY;

    FUNCTION STAGE_IS_READ_ONLY (P_STAGE      IN VARCHAR2,
                                 P_PAGE_PK    IN VARCHAR2,
                                 SSO_APP_USER IN VARCHAR2)
       RETURN BOOLEAN
    IS
        v_stage   VARCHAR2(10);
        v_message VARCHAR2(200);
    BEGIN
        IF P_PAGE_PK IS NULL THEN
            RETURN TRUE;
        END IF;
        open_stage(request(P_PAGE_PK), SSO_APP_USER, v_stage, v_message);
        IF v_stage = 'ALL' THEN
            RETURN FALSE;
        ELSIF P_STAGE = 'SECURITY' THEN        -- REJECT_DESCRIPTION_SECURITY (both manifest section stages)
            RETURN v_stage NOT IN ('SEC_EMP', 'SEC_MGR');
        ELSIF P_STAGE = 'FINANCE' THEN         -- REJECT_DESCRIPTION_FINANCE (both central operations stages)
            RETURN v_stage NOT IN ('FIN_EMP', 'FIN_MGR');
        END IF;
        RETURN v_stage <> P_STAGE;
    END STAGE_IS_READ_ONLY;

    PROCEDURE PRE_UPDATE (P_PAGE_PK                     IN VARCHAR2,
                          SSO_APP_USER                  IN VARCHAR2,
                          P_SECURITY_DECISION_EMP       IN VARCHAR2,
                          P_SECURITY_DECISION_MNGR      IN VARCHAR2,
                          P_FINANCIAL_DECISION_EMP      IN VARCHAR2,
                          P_FINANCIAL_DECISION_MNGR     IN VARCHAR2,
                          P_REJECT_REASON_SECURITY IN VARCHAR2,
                          P_REJECT_REASON_FINANCE  IN VARCHAR2)
    IS
        v_old     bill_transform_rqsts%ROWTYPE := request(P_PAGE_PK);
        v_new     bill_transform_rqsts%ROWTYPE;
        v_stage   VARCHAR2(10);
        v_message VARCHAR2(200);
        v_sec_mgr NUMBER := USER_ROLE('SEC_MGR', SSO_APP_USER);
        v_sec_emp NUMBER := USER_ROLE('SEC_EMP', SSO_APP_USER);
        v_fin_emp NUMBER := USER_ROLE('FIN_EMP', SSO_APP_USER);
        v_fin_mgr NUMBER := USER_ROLE('FIN_MGR', SSO_APP_USER);
        v_rej_sec VARCHAR2(200);
        v_rej_fin VARCHAR2(200);
        c_review_text CONSTANT VARCHAR2(100) := 'لا يمكن الحفظ .....الحالة المختارة قيد المراجعة';
        c_reason_text CONSTANT VARCHAR2(100) := 'اكتب ملاحظة لسبب الرفض';
    BEGIN
        IF v_old.port_cd IS NULL THEN
            RETURN;
        END IF;
        open_stage(v_old, SSO_APP_USER, v_stage, v_message);
        IF v_stage = 'NONE' THEN   -- DISABLE_FULL_BLOCK(1): Update Allowed = false
            FORMS_APX.CHECK_ERROR('ليس لديك صلاحية التعديل');
        END IF;
        v_new := v_old;
        -- a read-only stage is not submitted: its stored decision is kept
        IF v_stage IN ('ALL', 'SEC_EMP') THEN v_new.security_decision_emp   := P_SECURITY_DECISION_EMP;      END IF;
        IF v_stage IN ('ALL', 'SEC_MGR') THEN v_new.security_decision_mngr  := P_SECURITY_DECISION_MNGR;     END IF;
        IF v_stage IN ('ALL', 'FIN_EMP') THEN v_new.financial_decision_emp  := P_FINANCIAL_DECISION_EMP;     END IF;
        IF v_stage IN ('ALL', 'FIN_MGR') THEN v_new.financial_decision_mngr := P_FINANCIAL_DECISION_MNGR;    END IF;
        IF v_stage IN ('ALL', 'SEC_EMP', 'SEC_MGR') THEN v_rej_sec := P_REJECT_REASON_SECURITY; END IF;
        IF v_stage IN ('ALL', 'FIN_EMP', 'FIN_MGR') THEN v_rej_fin := P_REJECT_REASON_FINANCE;  END IF;
        -- Source: PRE-UPDATE - a rejection needs its reason
        IF (v_new.security_decision_mngr = c_rejected AND v_sec_mgr = 1 AND v_rej_sec IS NULL)
        OR (v_new.security_decision_emp = c_rejected AND v_sec_emp = 1 AND v_rej_sec IS NULL)
        OR (v_new.financial_decision_emp = c_rejected AND v_fin_emp = 1 AND v_rej_fin IS NULL)
        OR (v_new.financial_decision_mngr = c_rejected AND v_fin_mgr = 1 AND v_rej_fin IS NULL) THEN
            FORMS_APX.CHECK_ERROR(c_reason_text);
        END IF;
        IF v_new.security_decision_emp = c_rejected AND v_sec_emp = 1 THEN
            v_new.reject_description := v_rej_sec;
        END IF;
        IF (v_new.financial_decision_emp = c_rejected AND v_fin_emp = 1)
        OR (v_new.financial_decision_mngr = c_rejected AND v_fin_mgr = 1) THEN
            v_new.reject_description := v_rej_fin;
        END IF;
        -- Source: PRE-UPDATE - "under review" cannot be saved
        IF (v_sec_mgr = 1 AND v_new.security_decision_mngr = c_under_review)
        OR (v_sec_emp = 1 AND v_new.security_decision_emp = c_under_review)
        OR (v_fin_emp = 1 AND v_new.financial_decision_emp = c_under_review)
        OR (v_fin_mgr = 1 AND v_new.financial_decision_mngr = c_under_review) THEN
            FORMS_APX.CHECK_ERROR(c_review_text);
        END IF;
        -- Source: PU DECISION_STAGING (called once, first role in the Forms ELSIF order)
        IF v_sec_mgr = 1 THEN
            IF v_new.security_decision_mngr = c_approved THEN
                IF v_new.security_decision_emp = c_rejected THEN
                    v_new.trnsform_req_status := c_rejected;
                    v_new.reject_description  := v_rej_sec;
                ELSIF v_new.security_decision_emp = c_approved THEN
                    v_new.reject_description  := NULL;
                END IF;
            ELSIF v_new.security_decision_mngr = c_rejected THEN
                IF v_new.security_decision_emp IN (c_approved, c_rejected) THEN
                    v_new.security_decision_emp := c_under_review;   -- back to the employee
                END IF;
                v_new.reject_description := v_rej_sec;
            END IF;
        ELSIF v_sec_emp = 1 THEN
            IF v_new.security_decision_emp IN (c_approved, c_rejected) AND v_new.security_decision_mngr <> c_under_review THEN
                v_new.security_decision_mngr := c_under_review;
            END IF;
        ELSIF v_fin_mgr = 1 THEN
            IF v_new.financial_decision_mngr = c_approved THEN
                IF v_new.financial_decision_emp = c_rejected THEN
                    v_new.trnsform_req_status := c_rejected;
                    v_new.reject_description  := v_rej_fin;
                ELSIF v_new.security_decision_emp = c_approved THEN   -- Forms tests SECURITY_DECISION_EMP here (spec D5)
                    v_new.reject_description  := NULL;
                    v_new.trnsform_req_status := c_approved;
                END IF;
            ELSIF v_new.financial_decision_mngr = c_rejected THEN
                IF v_new.financial_decision_emp IN (c_approved, c_rejected) THEN
                    v_new.financial_decision_emp := c_under_review;
                END IF;
                v_new.reject_description := v_rej_fin;
            END IF;
        ELSIF v_fin_emp = 1 THEN
            IF v_new.financial_decision_emp IN (c_approved, c_rejected) AND v_new.financial_decision_mngr <> c_under_review THEN
                v_new.financial_decision_mngr := c_under_review;
            END IF;
        END IF;
        -- Source: SECURITY_DECISION_EMP / _MNGR, FINANCIAL_DECISION_EMP / _MNGR.WHEN-LIST-CHANGED (decision date)
        IF (NVL(v_new.security_decision_emp, 0) <> NVL(v_old.security_decision_emp, 0) AND v_new.security_decision_emp <> c_under_review)
        OR (NVL(v_new.security_decision_mngr, 0) <> NVL(v_old.security_decision_mngr, 0) AND v_new.security_decision_mngr <> c_under_review) THEN
            v_new.security_decision_mgr_date := SYSDATE;
        END IF;
        IF (NVL(v_new.financial_decision_emp, 0) <> NVL(v_old.financial_decision_emp, 0) AND v_new.financial_decision_emp <> c_under_review)
        OR (NVL(v_new.financial_decision_mngr, 0) <> NVL(v_old.financial_decision_mngr, 0) AND v_new.financial_decision_mngr <> c_under_review) THEN
            v_new.financial_decision_mgr_date := SYSDATE;
        END IF;
        -- Source: POST-QUERY - the current user fills the empty user of the stages
        v_new.security_emp  := NVL(v_new.security_emp, SSO_APP_USER);
        v_new.security_mngr := NVL(v_new.security_mngr, SSO_APP_USER);
        IF v_stage = 'FIN_EMP' THEN
            v_new.financial_emp := NVL(v_new.financial_emp, SSO_APP_USER);
        ELSIF v_stage = 'FIN_MGR' THEN
            v_new.financial_mngr := NVL(v_new.financial_mngr, SSO_APP_USER);
        END IF;
        -- the Forms update of the record (COMMIT_FORM); the page commits
        UPDATE bill_transform_rqsts btr
           SET btr.security_emp                = v_new.security_emp,
               btr.security_decision_emp       = v_new.security_decision_emp,
               btr.security_mngr               = v_new.security_mngr,
               btr.security_decision_mngr      = v_new.security_decision_mngr,
               btr.security_decision_mgr_date  = v_new.security_decision_mgr_date,
               btr.financial_emp               = v_new.financial_emp,
               btr.financial_decision_emp      = v_new.financial_decision_emp,
               btr.financial_mngr              = v_new.financial_mngr,
               btr.financial_decision_mngr     = v_new.financial_decision_mngr,
               btr.financial_decision_mgr_date = v_new.financial_decision_mgr_date,
               btr.reject_description          = v_new.reject_description,
               btr.trnsform_req_status         = v_new.trnsform_req_status
         WHERE btr.ROWID = CHARTOROWID(PRE_UPDATE.P_PAGE_PK);
    END PRE_UPDATE;

    PROCEDURE REFUSE_INSERT_DELETE (P_REQUEST IN VARCHAR2)
    IS
    BEGIN
        -- Source: ON-ERROR FRM-40508 / FRM-40510 texts; DISABLE_FULL_BLOCK: Insert / Delete Allowed = false
        IF P_REQUEST = 'CREATE' THEN
            FORMS_APX.CHECK_ERROR('ليس لديك صلاحية الادخال ');
        ELSIF P_REQUEST = 'DELETE' THEN
            FORMS_APX.CHECK_ERROR('ليس لديك صلاحية الحذف');
        END IF;
    END REFUSE_INSERT_DELETE;

    -- =========================================================================
    -- UI LOGIC (comments only)
    -- =========================================================================
    -- APEX-DA: SECURITY_DECISION_EMP / SECURITY_DECISION_MNGR WHEN-LIST-CHANGED: value 3 -> unlock + focus
    --          REJECT_DESCRIPTION_SECURITY, else lock it (FINANCIAL_* -> REJECT_DESCRIPTION_FINANCE).
    -- APEX-DA: GO_ITEM / KEY-* / DUPLICATE_RECORD of the template: page 0 toolbar.

    FUNCTION PKG_VERSION
       RETURN VARCHAR2
    IS
    BEGIN
        RETURN V_INFO;
    END PKG_VERSION;
END SPSS2160;
/
SHOW ERRORS
