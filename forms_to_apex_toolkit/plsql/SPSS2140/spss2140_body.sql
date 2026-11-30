-- =============================================================================
-- Package body: SPSS2140   (matches spss2140_spec.sql - f345 standard)
-- Source form : SPSS2140.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-11-30
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK (APEX commits the page),
--        parameters named after their binds without I_ / IO_ / O_; page items P<page>_X -> P_X;
--        inside SQL every parameter is qualified with its member name; identifiers <= 30 bytes; no BOOLEAN in SQL.
-- Layout: PRIVATE HELPERS -> FORM LEVEL -> BLOCK CNTNR_SEALS -> VERSION -> UI LOGIC FOR APEX DYNAMIC ACTIONS (comments).
-- Status: NOT COMPILED.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS2140
AS
    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================
    -- Source: CNTNR_SEALS.SEAL_NO_DISP.WHEN-VALIDATE-ITEM
    --         :CNTNR_SEALS.PORT_CD   := :PARAMETER.P_PORT_CD;   :CNTNR_SEALS.MFST_TYPE := :PARAMETER.P_MFST_TYPE;
    --         :CNTNR_SEALS.MFST_NBR  := :PARAMETER.P_MFST_NBR;
    --         :CNTNR_SEALS.MFST_DT   := TO_DATE(:PARAMETER.P_MFST_DT, 'MI-MM-YYYY');
    --         :CNTNR_SEALS.CNTNR_SEQ := :PARAMETER.P_CNTNR_SEQ; :CNTNR_SEALS.SEAL_NO   := :CNTNR_SEALS.SEAL_NO_DISP;
    -- APEX  : the keys of a new seal row, taken when the row is inserted (CNTNR_SEALS_SAVE_ROW, status C). The values
    --         are the CONTROLS items (= the parameters copied by WHEN-NEW-FORM-INSTANCE).
    -- SUGGESTION: Forms took the :PARAMETER values even when the user had changed CONTROLS; APEX takes CONTROLS, the
    --         container whose seals the grid shows (spec section 13, deviation D2).
    -- (seal_no_disp_validate_item = SEAL_NO_DISP WHEN-VALIDATE-ITEM; WHEN_ dropped: 31 bytes > 30)
    PROCEDURE seal_no_disp_validate_item (p_port_cd      IN  NUMBER,
                                          p_mfst_type    IN  NUMBER,
                                          p_mfst_nbr     IN  NUMBER,
                                          p_mfst_dt      IN  VARCHAR2,
                                          p_cntnr_seq    IN  NUMBER,
                                          p_seal_no_disp IN  VARCHAR2,
                                          p_row          OUT cntnr_seals%ROWTYPE)
    IS
    BEGIN
        p_row.port_cd   := p_port_cd;
        p_row.mfst_type := p_mfst_type;
        p_row.mfst_nbr  := p_mfst_nbr;
        p_row.mfst_dt   := FORMS_APX.HIJRI_TEXT_TO_DATE(p_mfst_dt);   -- Forms TO_DATE(.., 'MI-MM-YYYY')
        p_row.cntnr_seq := p_cntnr_seq;
        p_row.seal_no   := p_seal_no_disp;
    END seal_no_disp_validate_item;

    -- =========================================================================
    -- FORM LEVEL
    -- =========================================================================
    PROCEDURE PARAMETERS_ENTRY (APP_P_PORT_CD   IN OUT NUMBER,
                                APP_P_MFST_TYPE IN     NUMBER,
                                APP_P_MFST_NBR  IN OUT NUMBER,
                                APP_P_MFST_DT   IN OUT VARCHAR2,
                                APP_P_CNTNR_SEQ IN OUT NUMBER,
                                P_PORT_CD          OUT NUMBER,
                                P_MFST_TYPE        OUT NUMBER,
                                P_MFST_NBR         OUT NUMBER,
                                P_MFST_DT          OUT VARCHAR2,
                                P_CNTNR_SEQ        OUT NUMBER)
    IS
    BEGIN
        -- Source: FORM.WHEN-NEW-FORM-INSTANCE (after NIB.WHEN_NEW_FORM_INSTANCE = f345 template and
        -- CG$WHEN_NEW_FORM_INSTANCE = CGDV$POPULATE_DYNAMIC_LISTS = the shared LOVs of the page)
        P_PORT_CD   := APP_P_PORT_CD;
        P_MFST_TYPE := NVL(APP_P_MFST_TYPE, 1);     -- :PARAMETER.P_MFST_TYPE (default 1)
        P_MFST_NBR  := APP_P_MFST_NBR;
        P_MFST_DT   := APP_P_MFST_DT;               -- Hijri text in FORMS_APX.HIJRI_DATE_FORMAT (Forms 'MI-MM-YYYY')
        P_CNTNR_SEQ := APP_P_CNTNR_SEQ;
        -- the caller parameters are used once (a later visit of the page opens without them)
        APP_P_PORT_CD   := NULL;
        APP_P_MFST_NBR  := NULL;
        APP_P_MFST_DT   := NULL;
        APP_P_CNTNR_SEQ := NULL;
    END PARAMETERS_ENTRY;

    -- =========================================================================
    -- BLOCK CNTNR_SEALS
    -- =========================================================================
    PROCEDURE CNTNR_SEALS_SAVE_ROW (APEX$ROW_STATUS IN     VARCHAR2,
                                    ROW_ID          IN OUT VARCHAR2,
                                    P_PORT_CD       IN     NUMBER,
                                    P_MFST_TYPE     IN     NUMBER,
                                    P_MFST_NBR      IN     NUMBER,
                                    P_MFST_DT       IN     VARCHAR2,
                                    P_CNTNR_SEQ     IN     NUMBER,
                                    SEAL_NO_DISP    IN     VARCHAR2,
                                    STATUS          IN     NUMBER,
                                    SEAL_BY         IN     NUMBER,
                                    NOTE            IN     VARCHAR2)
    IS
        v_row   cntnr_seals%ROWTYPE;
        v_rowid ROWID;
    BEGIN
        IF APEX$ROW_STATUS = 'C' THEN
            -- Source: CNTNR_SEALS.SEAL_NO_DISP.WHEN-VALIDATE-ITEM + block INSERT (keys, SEAL_NO, STATUS, SEAL_BY, NOTE)
            seal_no_disp_validate_item(P_PORT_CD, P_MFST_TYPE, P_MFST_NBR, P_MFST_DT, P_CNTNR_SEQ, SEAL_NO_DISP, v_row);
            INSERT INTO cntnr_seals (port_cd, mfst_type, mfst_nbr, mfst_dt, cntnr_seq, seal_no, status, seal_by, note)
            VALUES (v_row.port_cd, v_row.mfst_type, v_row.mfst_nbr, v_row.mfst_dt, v_row.cntnr_seq, v_row.seal_no,
                    CNTNR_SEALS_SAVE_ROW.STATUS, CNTNR_SEALS_SAVE_ROW.SEAL_BY, CNTNR_SEALS_SAVE_ROW.NOTE)
            RETURNING ROWID INTO v_rowid;
            ROW_ID := ROWIDTOCHAR(v_rowid);
        ELSIF APEX$ROW_STATUS = 'U' THEN
            -- Source: block UPDATE (TABLE USAGES: only STATUS, SEAL_BY, NOTE are updatable; SEAL_NO and the keys are not)
            UPDATE cntnr_seals cs
               SET cs.status  = CNTNR_SEALS_SAVE_ROW.STATUS,
                   cs.seal_by = CNTNR_SEALS_SAVE_ROW.SEAL_BY,
                   cs.note    = CNTNR_SEALS_SAVE_ROW.NOTE
             WHERE cs.ROWID = CHARTOROWID(CNTNR_SEALS_SAVE_ROW.ROW_ID);
        ELSIF APEX$ROW_STATUS = 'D' THEN
            -- Source: KEY-DELREC (NIB.KEY_DELREC) + block DELETE
            DELETE FROM cntnr_seals cs
             WHERE cs.ROWID = CHARTOROWID(CNTNR_SEALS_SAVE_ROW.ROW_ID);
        END IF;
        -- constraint errors (CNTNR_SEALS.ON-ERROR / CGTE$CHECK_CONSTRAINT_VIO): FORMS_APX.apex_error_handler shows the
        -- Text Messages CNTNR_SEALS_PK (ORA-00001), CNTNR_SEALS_FK / CNTNR_SEAL_USR_FK (ORA-02291)
    END CNTNR_SEALS_SAVE_ROW;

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
    -- UI LOGIC FOR APEX DYNAMIC ACTIONS  (comments only, no executable code)
    -- =========================================================================
    -- APEX-DA: [Source: FORM.KEY-EXEQRY (NIB.KEY_EXEQRY = EXECUTE_QUERY of CNTNR_SEALS)] -> DA "CONTROLS KEY-EXEQRY"
    --             (change of P2140_PORT_CD / MFST_TYPE / MFST_NBR / MFST_DT / CNTNR_SEQ): Refresh of the grid CNTNR_SEALS,
    --             whose query is filtered by those items (SUGGESTION: Forms had no WHERE clause - spec 13, deviation D1).
    -- APEX-DA: [Source: CNTNR_SEALS.MFST_DT.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE)] -> DA "MFST_DT WHEN-VALIDATE-ITEM"
    --             on the header item P2140_MFST_DT: FOS FORMS_APX.CHECK_ERROR(FORMS_APX.HIJRI_DATE_ERROR(...)); validation
    --             "MFST_DT VALIDATION" on CREATE / SAVE.
    -- APEX-DA: [Source: CONTROLS.* Required = true] -> validations "<ITEM> REQUIRED" (FORMS_APX.REQUIRED_VALIDATION) on
    --             CREATE / SAVE.
    -- APEX-DA: [Source: CNTNR_SEALS.SEAL_NO_DISP / STATUS / SEAL_BY Required = true] -> grid column Value Required +
    --             row validations "CNTNR_SEALS <COLUMN> REQUIRED".
    -- APEX-DA: [Source: SEAL_NO (key column, Update Allowed = false)] -> SEAL_NO_DISP read only on stored rows
    --             (:ROW_ID IS NOT NULL).
    -- APEX-DA: [Source: KEY-DELREC] -> the IG row action Delete, saved with the page 0 CREATE / SAVE button.

END SPSS2140;
/
SHOW ERRORS
