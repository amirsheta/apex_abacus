-- =============================================================================
-- Package body: SPSS7507   (matches spss7507_spec.sql - f345 standard)
-- Source form : SPSS7507.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-12-09
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK, parameters named after their binds without
--        I_ / IO_ / O_; inside SQL every parameter is qualified with its member name; identifiers <= 30 bytes;
--        no BOOLEAN in SQL.
-- Layout: CONSTANTS -> HELPERS -> FORM LEVEL -> BLOCK CNTNR_INSPECT_RSNS -> VERSION -> UI LOGIC (comments only).
-- Status: NOT COMPILED.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS7507
AS
    -- Forms texts (verbatim)
    c_msg_inactive     CONSTANT VARCHAR2(200) := 'كود غير فعال رجاء اختيار السبب من القائمة';     -- RESON_CD.WHEN-VALIDATE-ITEM
    c_msg_wrong_code   CONSTANT VARCHAR2(200) := 'الرمز غير صحيح';                                -- RESON_CD.WHEN-VALIDATE-ITEM
    c_msg_sub_needed   CONSTANT VARCHAR2(200) := 'لابد من اختيار سبب فرعي';                       -- WHEN-VALIDATE-RECORD
    c_msg_rmrks_other  CONSTANT VARCHAR2(200) := 'لابد من ادخال ملاحظات عند اختيار اخري ';        -- WHEN-VALIDATE-RECORD
    c_msg_sub_register CONSTANT VARCHAR2(200) := 'لابد من تسجيل سبب فرعي لهذا السبب ';            -- PU CHK_PRE_COMMIT
    c_msg_rmrks_sub    CONSTANT VARCHAR2(200) := 'لابد من تسجيل ملاحظات عند اختيار السبب الفرعي اخري '; -- PU CHK_PRE_COMMIT
    c_msg_auto_delete  CONSTANT VARCHAR2(200) := 'لا يمكن الحذف السبب مضاف اليا من قبل القسم المختص ';  -- PRE-DELETE
    -- APEX text (Forms: block not insertable / updatable / deletable when P_PRIVILIGE_FLAG <> 1, toolbar disabled)
    c_msg_query_only   CONSTANT VARCHAR2(200) := 'لا يمكن التعديل: أسباب الفحص اليدوي للاستعلام فقط';
    c_auto_remark      CONSTANT VARCHAR2(20)  := 'اليا';                                          -- PU CHK_DCLTN_EXPLAIN
    c_explain_action   CONSTANT NUMBER        := 3;                                               -- DACTION_ID = 3
    c_sub_other        CONSTANT NUMBER        := 7;                                               -- SUB_RESON_CD 7 = other

    -- =========================================================================
    -- HELPERS
    -- =========================================================================
    FUNCTION open_container (p_row_id IN VARCHAR2)
       RETURN vssl_cntnrs%ROWTYPE
    IS
        v_row vssl_cntnrs%ROWTYPE;
    BEGIN
        IF p_row_id IS NOT NULL THEN
            SELECT vc.* INTO v_row FROM vssl_cntnrs vc WHERE vc.ROWID = CHARTOROWID(open_container.p_row_id);
        END IF;
        RETURN v_row;
    EXCEPTION
        WHEN NO_DATA_FOUND OR VALUE_ERROR OR SYS_INVALID_ROWID THEN
            RETURN v_row;
    END open_container;

    -- Forms: :PARAMETER.P_LCL_NSP_BY_DCLN_DT (WHEN-NEW-FORM-INSTANCE), mask 'YYYY-MM-MI' kept as Forms (spec D6)
    FUNCTION local_inspection_date
       RETURN DATE
    IS
    BEGIN
        RETURN TO_DATE(NVL(GNRL.GET_CUSTOMS_SETTING('LCL_NSP_BY_DCLN_DT', 18), '1450-01-01'), 'YYYY-MM-MI');
    END local_inspection_date;

    FUNCTION sub_reason_count (p_reson_cd IN NUMBER)
       RETURN NUMBER
    IS
        v_cnt NUMBER;
    BEGIN
        SELECT COUNT(*) INTO v_cnt FROM manual_insp_sub_rsns s WHERE s.reson_cd = sub_reason_count.p_reson_cd;
        RETURN v_cnt;
    END sub_reason_count;

    -- =========================================================================
    -- FORM LEVEL
    -- =========================================================================
    FUNCTION PARAMETERS_ENTRY (P_CNTNR_ROW_ID  IN VARCHAR2,
                               P_DCLTN_PORT_CD IN NUMBER,
                               P_DCLTN_ISN     IN NUMBER,
                               P_CURR_PORT_CD  IN NUMBER)
       RETURN VARCHAR2
    IS
        v_row_id     VARCHAR2(30) := FORMS_APX.ROWID_FROM_URL(P_CNTNR_ROW_ID);
        v_vc         vssl_cntnrs%ROWTYPE := open_container(v_row_id);
        v_sta_cd     NUMBER;
        v_recp_flag  NUMBER;
        v_dept_from  NUMBER;
        v_reson_cd   NUMBER;
        v_cnt        NUMBER;
        v_seq        NUMBER;
    BEGIN
        IF v_vc.port_cd IS NULL THEN
            RETURN NULL;                          -- Forms: no / wrong parameters -> the query finds nothing
        END IF;
        -- PU CHK_DCLTN_EXPLAIN (EXCEPTION WHEN OTHERS THEN NULL kept: never stops the opening)
        BEGIN
            SELECT d.dcltn_sta_cd, NVL(d.recp_flag, 0) INTO v_sta_cd, v_recp_flag
              FROM declarations d
             WHERE d.port_cd = PARAMETERS_ENTRY.P_DCLTN_PORT_CD AND d.dcltn_isn = PARAMETERS_ENTRY.P_DCLTN_ISN;
            IF v_sta_cd = 3 AND v_recp_flag <> 1 THEN
                SELECT dea.spcl_dept_id_from INTO v_dept_from
                  FROM dcltn_explain de, dcltn_explain_action dea
                 WHERE de.port_cd = PARAMETERS_ENTRY.P_DCLTN_PORT_CD AND de.dcltn_isn = PARAMETERS_ENTRY.P_DCLTN_ISN
                   AND de.port_cd = dea.port_cd AND de.explain_seq = dea.explain_seq AND dea.daction_id = c_explain_action;
                IF v_dept_from IS NOT NULL THEN
                    SELECT r.reson_cd INTO v_reson_cd FROM manual_inspct_resons r
                     WHERE r.status = 1 AND r.spcl_dept_id = v_dept_from;
                    SELECT COUNT(*) INTO v_cnt FROM cntnr_inspect_rsns x
                     WHERE x.port_cd = v_vc.port_cd AND x.mfst_type = v_vc.mfst_type AND x.mfst_nbr = v_vc.mfst_nbr
                       AND x.mfst_dt = v_vc.mfst_dt AND x.cntnr_seq = v_vc.cntnr_seq AND x.reson_cd = v_reson_cd
                       AND (x.dcltn_port_cd = PARAMETERS_ENTRY.P_DCLTN_PORT_CD OR x.dcltn_port_cd IS NULL)
                       AND (x.dcltn_isn = PARAMETERS_ENTRY.P_DCLTN_ISN OR x.dcltn_isn IS NULL)
                       AND x.auto_inserted = 1;
                    IF v_reson_cd IS NOT NULL AND v_cnt = 0 THEN
                        v_seq := GNRL.GET_SEQUENCE_VALUE(PARAMETERS_ENTRY.P_CURR_PORT_CD, 'INSP_RSN_SEQ');
                        INSERT INTO cntnr_inspect_rsns (port_cd, insp_rsn_seq, mfst_type, mfst_nbr, mfst_dt, cntnr_seq,
                                                        reson_cd, reson_rmrks, dcltn_port_cd, dcltn_isn, auto_inserted)
                        VALUES (v_vc.port_cd, v_seq, v_vc.mfst_type, v_vc.mfst_nbr, v_vc.mfst_dt, v_vc.cntnr_seq,
                                v_reson_cd, c_auto_remark, PARAMETERS_ENTRY.P_DCLTN_PORT_CD, PARAMETERS_ENTRY.P_DCLTN_ISN, 1);
                        -- Forms COMMIT here; APEX commits at the end of the page request (no COMMIT in the package)
                    END IF;
                END IF;
            END IF;
        EXCEPTION
            WHEN OTHERS THEN
                NULL;
        END;
        RETURN v_row_id;
    END PARAMETERS_ENTRY;

    PROCEDURE CONTAINER_INFO (P_CNTNR_ROW_ID  IN     VARCHAR2,
                              P_DCLTN_PORT_CD IN     NUMBER,
                              P_DCLTN_ISN     IN     NUMBER,
                              P_CNTNR_MRK        OUT VARCHAR2,
                              P_DCLTN_NBR        OUT VARCHAR2,
                              P_DCLTN_DT         OUT VARCHAR2)
    IS
        v_vc vssl_cntnrs%ROWTYPE := open_container(P_CNTNR_ROW_ID);
    BEGIN
        P_CNTNR_MRK := v_vc.cntnr_mrk;
        BEGIN
            SELECT TO_CHAR(d.dcltn_nbr), FORMS_APX.HIJRI_TEXT(d.dcltn_dt) INTO CONTAINER_INFO.P_DCLTN_NBR, CONTAINER_INFO.P_DCLTN_DT
              FROM declarations d
             WHERE d.port_cd = CONTAINER_INFO.P_DCLTN_PORT_CD AND d.dcltn_isn = CONTAINER_INFO.P_DCLTN_ISN;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                P_DCLTN_NBR := NULL;
                P_DCLTN_DT := NULL;
        END;
    END CONTAINER_INFO;

    -- =========================================================================
    -- BLOCK CNTNR_INSPECT_RSNS
    -- =========================================================================
    FUNCTION RESON_CD_VALIDATION (RESON_CD IN NUMBER)
       RETURN VARCHAR2
    IS
        v_reson_cd NUMBER := RESON_CD;
        v_status   NUMBER;
    BEGIN
        IF v_reson_cd IS NULL THEN
            RETURN c_msg_inactive;               -- second block of WHEN-VALIDATE-ITEM (code empty)
        END IF;
        SELECT r.status INTO v_status FROM manual_inspct_resons r WHERE r.reson_cd = v_reson_cd;
        IF v_status = 0 THEN
            RETURN c_msg_inactive;
        END IF;
        RETURN NULL;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN c_msg_wrong_code;
    END RESON_CD_VALIDATION;

    FUNCTION RECORD_VALIDATION (RESON_CD     IN NUMBER,
                                SUB_RESON_CD IN NUMBER,
                                RESON_RMRKS  IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_reson_cd NUMBER := RESON_CD;
        v_sub_cd   NUMBER := SUB_RESON_CD;
        v_rmrks    VARCHAR2(80) := RESON_RMRKS;
    BEGIN
        -- WHEN-VALIDATE-RECORD
        IF v_reson_cd = 1 AND v_sub_cd IS NULL THEN
            RETURN c_msg_sub_needed;
        END IF;
        IF v_reson_cd = 1 AND v_sub_cd = c_sub_other AND v_rmrks IS NULL THEN
            RETURN c_msg_rmrks_other;
        END IF;
        -- PU CHK_PRE_COMMIT (PRE-INSERT / PRE-UPDATE)
        IF sub_reason_count(v_reson_cd) > 0 AND v_sub_cd IS NULL THEN
            RETURN c_msg_sub_register;
        END IF;
        IF v_sub_cd = c_sub_other AND v_rmrks IS NULL THEN
            RETURN c_msg_rmrks_sub;
        END IF;
        RETURN NULL;
    END RECORD_VALIDATION;

    PROCEDURE CNTNR_INSPECT_RSNS_SAVE_ROW (APEX$ROW_STATUS  IN VARCHAR2,
                                           ROW_ID           IN VARCHAR2,
                                           P_CNTNR_ROW_ID   IN VARCHAR2,
                                           P_DCLTN_PORT_CD  IN NUMBER,
                                           P_DCLTN_ISN      IN NUMBER,
                                           P_PRIVILIGE_FLAG IN NUMBER,
                                           P_CURR_PORT_CD   IN NUMBER,
                                           RESON_CD         IN NUMBER,
                                           SUB_RESON_CD     IN NUMBER,
                                           RESON_RMRKS      IN VARCHAR2)
    IS
        v_vc       vssl_cntnrs%ROWTYPE := open_container(P_CNTNR_ROW_ID);
        v_row      VARCHAR2(30) := ROW_ID;
        v_reson_cd NUMBER := RESON_CD;
        v_sub_cd   NUMBER := SUB_RESON_CD;
        v_rmrks    VARCHAR2(80) := RESON_RMRKS;
        v_seq      NUMBER;
        v_dcltn_dt DATE;
        v_dc_port  NUMBER;
        v_dc_isn   NUMBER;
        v_auto     NUMBER;
        v_cnt      NUMBER;
    BEGIN
        IF NVL(P_PRIVILIGE_FLAG, 0) <> 1 THEN     -- WHEN-NEW-FORM-INSTANCE: only flag 1 opens insert / update / delete
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_query_only);
        END IF;
        IF APEX$ROW_STATUS = 'C' THEN
            -- PRE-INSERT (EXCEPTION WHEN OTHERS THEN NULL of the declaration lookup kept)
            v_seq := GNRL.GET_SEQUENCE_VALUE(P_CURR_PORT_CD, 'INSP_RSN_SEQ');
            BEGIN
                SELECT d.dcltn_dt INTO v_dcltn_dt FROM declarations d
                 WHERE d.port_cd = CNTNR_INSPECT_RSNS_SAVE_ROW.P_DCLTN_PORT_CD
                   AND d.dcltn_isn = CNTNR_INSPECT_RSNS_SAVE_ROW.P_DCLTN_ISN;
                IF v_dcltn_dt >= local_inspection_date THEN
                    v_dc_port := P_DCLTN_PORT_CD;
                    v_dc_isn := P_DCLTN_ISN;
                END IF;
            EXCEPTION
                WHEN OTHERS THEN
                    NULL;
            END;
            INSERT INTO cntnr_inspect_rsns (port_cd, insp_rsn_seq, mfst_type, mfst_nbr, mfst_dt, cntnr_seq, reson_cd,
                                            sub_reson_cd, reson_rmrks, dcltn_port_cd, dcltn_isn)
            VALUES (v_vc.port_cd, v_seq, v_vc.mfst_type, v_vc.mfst_nbr, v_vc.mfst_dt, v_vc.cntnr_seq, v_reson_cd,
                    v_sub_cd, v_rmrks, v_dc_port, v_dc_isn);
        ELSIF APEX$ROW_STATUS = 'U' THEN
            UPDATE cntnr_inspect_rsns x
               SET x.reson_cd = v_reson_cd, x.sub_reson_cd = v_sub_cd, x.reson_rmrks = v_rmrks
             WHERE x.ROWID = CHARTOROWID(v_row);
        ELSIF APEX$ROW_STATUS = 'D' THEN
            BEGIN
                SELECT x.auto_inserted INTO v_auto FROM cntnr_inspect_rsns x WHERE x.ROWID = CHARTOROWID(v_row);
            EXCEPTION
                WHEN NO_DATA_FOUND THEN
                    RETURN;                          -- already deleted
            END;
            IF v_auto = 1 THEN                       -- PRE-DELETE
                SELECT COUNT(*) INTO v_cnt
                  FROM dcltn_explain de, dcltn_explain_action dea
                 WHERE de.port_cd = CNTNR_INSPECT_RSNS_SAVE_ROW.P_DCLTN_PORT_CD
                   AND de.dcltn_isn = CNTNR_INSPECT_RSNS_SAVE_ROW.P_DCLTN_ISN
                   AND de.port_cd = dea.port_cd AND de.explain_seq = dea.explain_seq AND dea.daction_id = c_explain_action;
                IF v_cnt > 0 THEN
                    FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_auto_delete);
                END IF;
            END IF;
            DELETE FROM cntnr_inspect_rsns x WHERE x.ROWID = CHARTOROWID(v_row);
        END IF;
    END CNTNR_INSPECT_RSNS_SAVE_ROW;

    -- =========================================================================
    -- PACKAGE VERSION   (SELECT SPSS7507.PKG_VERSION FROM dual;)
    -- =========================================================================
    FUNCTION PKG_VERSION
       RETURN VARCHAR2
    IS
    BEGIN
        RETURN V_INFO;
    END PKG_VERSION;

    -- =========================================================================
    -- UI LOGIC (comments only)
    -- =========================================================================
    -- -- APEX-DA: RESON_CD.KEY-LISTVAL / REASON_LOV_BTN (LOV form LOV_MANUAL_INSP_RSN) -> Popup LOV column RESON_CD
    --    (LOV_APX.MANUAL_INSPECTION_REASONS), :GLOBAL.REASON_DESC = Additional Output REASON_DESC.
    -- -- APEX-DA: SUB_RESON_LOV_BTN (LOV form LOV_MANUAL_SUB_RSN, P_RESON_CD) -> Popup LOV column SUB_RESON_CD cascading
    --    on RESON_CD (LOV_APX.MANUAL_INSPECTION_SUB_REASONS); a new reason clears the sub-reason (WHEN-VALIDATE-ITEM).
    --    The message 'لا يوجد اسباب فرعية لهذا السبب' = the empty list.
    -- -- APEX-DA: CNTNR_INSPECT_RSNS.POST-QUERY descriptions -> scalar subqueries in the grid query.
    -- -- APEX-DA: P_PRIVILIGE_FLAG <> 1 -> grid columns read-only, SAVE button hidden (toolbar SAVE / CLEAR_ALL / REMOVE).
END SPSS7507;
/
SHOW ERRORS
