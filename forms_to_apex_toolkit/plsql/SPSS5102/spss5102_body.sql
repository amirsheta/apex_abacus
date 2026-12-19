-- =============================================================================
-- Package body: SPSS5102   (matches spss5102_spec.sql - f345 standard)
-- Source form : SPSS5102.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 002
-- Author      : Claude Code     Created: 2026-12-16
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK (the page commits; only ROLLBACK TO SAVEPOINT
--        of the Mawani call), parameters named after their binds without I_ / IO_ / O_; page items P<page>_X -> P_X;
--        inside SQL every parameter is qualified with its member name; identifiers <= 30 bytes; no BOOLEAN in SQL.
-- Layout: CONSTANTS -> PRIVATE HELPERS -> f345 HELPERS -> BLOCK DECLARATIONS -> BLOCK SEA_DLVY_ORDERS -> COMMIT
--         -> VERSION -> UI LOGIC (comments only).
-- Status: NOT COMPILED.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS5102
AS
    -- Forms texts (verbatim)
    c_msg_do_nbr        CONSTANT VARCHAR2(200) := 'يجب أن يتم البحث برقم أذن تسليم محدد';
    c_msg_mwani_ok      CONSTANT VARCHAR2(200) := 'تم إرسال البيانات الى مؤانى بنجاح';
    c_msg_mwani_error   CONSTANT VARCHAR2(200) := 'حدث خطأ اثناء إرسال البيانات إلي مؤاني';
    -- APEX-only texts (Forms: Required item / LOV form / FRM-40400 / no current record) - review at UAT
    c_msg_key_required  CONSTANT VARCHAR2(200) := 'يجب إدخال رقم البيان وتاريخه';
    c_msg_no_dcltn      CONSTANT VARCHAR2(200) := 'لا يوجد بيان بهذا الرقم والتاريخ - إستخدم القائمة للإختيار';
    c_msg_choose_order  CONSTANT VARCHAR2(200) := 'اختر إذن التسليم أولاً من قائمة أذونات التسليم';
    c_msg_attached      CONSTANT VARCHAR2(200) := 'إذن التسليم مرتبط بهذا البيان';
    c_msg_done          CONSTANT VARCHAR2(200) := 'تم ربط إذن التسليم بالبيان';

    -- Forms PRE-QUERY: DO_ISS_DT >= TO_DATE('01-01-1447', 'MI-MM-YYYY') (verbatim, spec D4)
    c_first_do_iss_dt   CONSTANT DATE := TO_DATE('01-01-1447', 'MI-MM-YYYY');

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================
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

    -- a delivery order by its ROWID (URL-safe); NULL row when none
    FUNCTION order_row (p_order_pk IN VARCHAR2) RETURN sea_dlvy_orders%ROWTYPE
    IS
        v_row sea_dlvy_orders%ROWTYPE;
    BEGIN
        IF p_order_pk IS NOT NULL THEN
            SELECT sdo.* INTO v_row FROM sea_dlvy_orders sdo
             WHERE sdo.ROWID = CHARTOROWID(FORMS_APX.ROWID_FROM_URL(p_order_pk));
        END IF;
        RETURN v_row;
    EXCEPTION
        WHEN NO_DATA_FOUND OR VALUE_ERROR OR SYS_INVALID_ROWID THEN
            RETURN v_row;
    END order_row;

    -- =========================================================================
    -- f345 HELPERS
    -- =========================================================================
    PROCEDURE P0_PAGE_PK_CHECK (P_PAGE_PK IN OUT VARCHAR2)
    IS
    BEGIN
        IF dcltn_row(P0_PAGE_PK_CHECK.P_PAGE_PK).dcltn_isn IS NULL THEN
            P_PAGE_PK := NULL;
        ELSE
            P_PAGE_PK := FORMS_APX.ROWID_FROM_URL(P0_PAGE_PK_CHECK.P_PAGE_PK);
        END IF;
    END P0_PAGE_PK_CHECK;

    PROCEDURE ORDER_PK_CHECK (P_PAGE_PK   IN     VARCHAR2,
                              P_ORDER_PK  IN OUT VARCHAR2)
    IS
        v_d   declarations%ROWTYPE    := dcltn_row(P_PAGE_PK);
        v_sdo sea_dlvy_orders%ROWTYPE := order_row(P_ORDER_PK);
    BEGIN
        IF v_d.dcltn_isn IS NULL OR v_sdo.do_nbr IS NULL OR NVL(v_sdo.dcltn_isn, v_d.dcltn_isn) <> v_d.dcltn_isn THEN
            P_ORDER_PK := NULL;
        ELSE
            P_ORDER_PK := FORMS_APX.ROWID_FROM_URL(ORDER_PK_CHECK.P_ORDER_PK);
        END IF;
    END ORDER_PK_CHECK;

    -- =========================================================================
    -- BLOCK DECLARATIONS
    -- =========================================================================
    FUNCTION DCLTN_DT_VALIDATION (P_DCLTN_DT IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        RETURN FORMS_APX.HIJRI_DATE_ERROR(P_DCLTN_DT);
    END DCLTN_DT_VALIDATION;

    FUNCTION DCLTN_NBR_VALIDATION (P_DCLTN_NBR IN VARCHAR2,
                                   P_DCLTN_DT  IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_count NUMBER;
    BEGIN
        IF TRIM(P_DCLTN_NBR) IS NULL OR P_DCLTN_DT IS NULL THEN
            RETURN NULL;                              -- Forms: DO_KEY('LIST_VALUES') when the date is missing
        END IF;
        IF FORMS_APX.HIJRI_DATE_ERROR(P_DCLTN_DT) IS NOT NULL THEN
            RETURN FORMS_APX.HIJRI_DATE_ERROR(P_DCLTN_DT);
        END IF;
        -- Forms: the DCLTN_GATE_TRANS count reads V_DCLTN_ISN that is never set = no check (spec D3)
        SELECT COUNT(*) INTO v_count FROM declarations d
         WHERE TO_CHAR(d.dcltn_nbr) = TRIM(DCLTN_NBR_VALIDATION.P_DCLTN_NBR)
           AND d.dcltn_dt = FORMS_APX.HIJRI_TEXT_TO_DATE(DCLTN_NBR_VALIDATION.P_DCLTN_DT);
        IF v_count <> 1 THEN
            RETURN c_msg_no_dcltn;
        END IF;
        RETURN NULL;
    END DCLTN_NBR_VALIDATION;

    PROCEDURE DCLTN_EXECUTE_QUERY (P_DCLTN_NBR  IN     VARCHAR2,
                                   P_DCLTN_DT   IN     VARCHAR2,
                                   P_PAGE_PK       OUT VARCHAR2,
                                   P_ORDER_PK      OUT VARCHAR2,
                                   P_DO_NBR        OUT VARCHAR2,
                                   P_DO_ISS_DT     OUT VARCHAR2)
    IS
    BEGIN
        P_PAGE_PK := NULL;
        P_ORDER_PK := NULL;                           -- another declaration: a new order query
        P_DO_NBR := NULL;
        P_DO_ISS_DT := NULL;
        IF TRIM(P_DCLTN_NBR) IS NULL OR P_DCLTN_DT IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_key_required);
        END IF;
        FORMS_APX.CHECK_ERROR(DCLTN_DT_VALIDATION(P_DCLTN_DT));
        FORMS_APX.CHECK_ERROR(DCLTN_NBR_VALIDATION(P_DCLTN_NBR, P_DCLTN_DT));
        -- POST-BLOCK: :GLOBAL.DCLTN_ISN of the declaration (one row, checked above)
        SELECT TRANSLATE(ROWIDTOCHAR(d.ROWID), '+/', '-_') INTO DCLTN_EXECUTE_QUERY.P_PAGE_PK FROM declarations d
         WHERE TO_CHAR(d.dcltn_nbr) = TRIM(DCLTN_EXECUTE_QUERY.P_DCLTN_NBR)
           AND d.dcltn_dt = FORMS_APX.HIJRI_TEXT_TO_DATE(DCLTN_EXECUTE_QUERY.P_DCLTN_DT);
    END DCLTN_EXECUTE_QUERY;

    PROCEDURE DECLARATIONS_POST_QUERY (P_PAGE_PK   IN     VARCHAR2,
                                       P_DCLTN_NBR    OUT VARCHAR2,
                                       P_DCLTN_DT     OUT VARCHAR2)
    IS
        v_d declarations%ROWTYPE := dcltn_row(P_PAGE_PK);
    BEGIN
        P_DCLTN_NBR := TO_CHAR(v_d.dcltn_nbr);
        P_DCLTN_DT := FORMS_APX.HIJRI_TEXT(v_d.dcltn_dt);
    END DECLARATIONS_POST_QUERY;

    -- =========================================================================
    -- BLOCK SEA_DLVY_ORDERS
    -- =========================================================================
    FUNCTION DO_NBR_VALIDATION (P_DO_NBR IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        IF TRIM(P_DO_NBR) IS NULL THEN
            RETURN c_msg_do_nbr;
        END IF;
        RETURN NULL;
    END DO_NBR_VALIDATION;

    PROCEDURE ORDERS_EXECUTE_QUERY (P_PAGE_PK    IN     VARCHAR2,
                                    P_DO_NBR     IN     VARCHAR2,
                                    P_DO_ISS_DT  IN     VARCHAR2,
                                    P_ORDER_PK      OUT VARCHAR2)
    IS
        v_d declarations%ROWTYPE := dcltn_row(P_PAGE_PK);
    BEGIN
        P_ORDER_PK := NULL;
        FORMS_APX.CHECK_ERROR(DO_NBR_VALIDATION(P_DO_NBR));
        FORMS_APX.CHECK_ERROR(DCLTN_DT_VALIDATION(P_DO_ISS_DT));
        -- the same rows as the grid SEA_DLVY_ORDERS; exactly one = the current order (Forms: first record)
        SELECT MIN(TRANSLATE(ROWIDTOCHAR(sdo.ROWID), '+/', '-_')) INTO ORDERS_EXECUTE_QUERY.P_ORDER_PK
          FROM sea_dlvy_orders sdo
         WHERE (sdo.dcltn_isn IS NULL OR sdo.dcltn_isn = v_d.dcltn_isn)
           AND TO_CHAR(sdo.do_nbr) = TRIM(ORDERS_EXECUTE_QUERY.P_DO_NBR)
           AND sdo.do_iss_dt >= c_first_do_iss_dt
           AND (ORDERS_EXECUTE_QUERY.P_DO_ISS_DT IS NULL
                OR sdo.do_iss_dt = FORMS_APX.HIJRI_TEXT_TO_DATE(ORDERS_EXECUTE_QUERY.P_DO_ISS_DT))
        HAVING COUNT(*) = 1;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            P_ORDER_PK := NULL;                       -- none or several: the user picks one in the grid
    END ORDERS_EXECUTE_QUERY;

    -- =========================================================================
    -- COMMIT (check box U_DO + TOOLBAR.SAVE labelled 'ربط')
    -- =========================================================================
    PROCEDURE ATTACH_DECLARATION (P_PAGE_PK       IN     VARCHAR2,
                                  P_ORDER_PK      IN     VARCHAR2,
                                  P_CURR_PORT_CD  IN     VARCHAR2,
                                  P_MESSAGE          OUT VARCHAR2)
    IS
        v_d   declarations%ROWTYPE    := dcltn_row(P_PAGE_PK);
        v_sdo sea_dlvy_orders%ROWTYPE := order_row(P_ORDER_PK);
    BEGIN
        IF v_d.dcltn_isn IS NULL OR v_sdo.do_nbr IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_choose_order);
        END IF;
        IF v_sdo.dcltn_isn = v_d.dcltn_isn THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_attached);
        END IF;
        -- U_DO.WHEN-CHECKBOX-CHANGED: COPY(:GLOBAL.DCLTN_ISN, 'SEA_DLVY_ORDERS.DCLTN_ISN') + the commit (a free order only)
        UPDATE sea_dlvy_orders sdo SET sdo.dcltn_isn = v_d.dcltn_isn
         WHERE sdo.ROWID = CHARTOROWID(FORMS_APX.ROWID_FROM_URL(ATTACH_DECLARATION.P_ORDER_PK))
           AND sdo.dcltn_isn IS NULL;
        IF SQL%ROWCOUNT = 0 THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_choose_order);
        END IF;
        add_message(P_MESSAGE, c_msg_done);
        -- FORM.POST-DATABASE-COMMIT: send the declaration to Mawani; an error is reported, the attach is kept (spec D7)
        IF NVL(GNRL.GET_CUSTOMS_SETTING(P_CURR_PORT_CD, 'MWANI_SEND_DATA', 21), 0) = 1 THEN
            SAVEPOINT spss5102_mwani;
            BEGIN
                LIB_USR.MWANI.INSERT_MWANI_DCLTN_TRANS_FRM(P_PORT_CD          => P_CURR_PORT_CD,
                                                           P_SEND_DATA_TYPE   => 1,
                                                           P_DCLTN_TRANS      => 1,
                                                           P_DCLTN_TRANS_ISN  => v_d.dcltn_isn);
                add_message(P_MESSAGE, c_msg_mwani_ok);
            EXCEPTION
                WHEN OTHERS THEN
                    ROLLBACK TO SAVEPOINT spss5102_mwani;
                    add_message(P_MESSAGE, c_msg_mwani_error);
            END;
        END IF;
    END ATTACH_DECLARATION;

    -- =========================================================================
    -- FUNCTIONS (side menu)
    -- =========================================================================
    FUNCTION ADJ_FUNS
       RETURN VARCHAR2
    IS
    BEGIN
        RETURN NULL;                                     -- TMPLT.DISABLE_ALL_FUNS: the screen has no function
    END ADJ_FUNS;

    -- =========================================================================
    -- PACKAGE VERSION   (SELECT SPSS5102.PKG_VERSION FROM dual;)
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
    -- -- APEX-DA: DCLTN_BUT / KEY-LISTVAL -> PU LOV_DCLTN (LOV form LOV_DCLTN) = Popup LOV on P5102_DCLTN_NBR,
    --    DCLTN_DT = Additional Output.
    -- -- APEX-DA: U_DO tick + TOOLBAR.SAVE ('ربط') -> button ATTACH with apex.message.confirm.
    -- -- APEX-DA: U_DO untick of an attached order ('يتم الفصل من خلال وظيفة أخرى لا يمكن الاستمرار') -> no untick on
    --    the page: detach is SPSS5101.
END SPSS5102;
/
SHOW ERRORS
