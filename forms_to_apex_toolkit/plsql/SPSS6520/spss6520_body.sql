-- =============================================================================
-- Package body: SPSS6520   (matches spss6520_spec.sql - f345 standard)
-- Source form : SPSS6520.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-12-08
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK (the page commits),
--        parameters named after their binds without I_ / IO_ / O_; page items P<page>_X -> P_X;
--        inside SQL every parameter is qualified with its member name; identifiers <= 30 bytes; no BOOLEAN in SQL.
-- Layout: CONSTANTS -> PRIVATE HELPERS -> f345 HELPERS -> BLOCK CNTNR_REGS -> BLOCK CNTNR_REG_DETAILS
--         -> VERSION -> UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only).
-- Status: NOT COMPILED.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS6520
AS
    -- Forms texts (verbatim)
    c_msg_fiscal_year   CONSTANT VARCHAR2(200) := 'خطأ في احتساب بداية السنة المالية';
    c_msg_cntnr_mark    CONSTANT VARCHAR2(200) := 'رقم الحاوية غير صحيح';
    c_msg_coll_order    CONSTANT VARCHAR2(200) := 'رقم وتاريخ أمر القبض المدخل غير صحيح';
    -- Des$Form_errors.MSGGETTEXT texts (CIC_AMSG, scripts/cic_amsg.py)
    c_msg_no_agent      CONSTANT VARCHAR2(200) := 'هذا وكيل الشحن غير موجود';                  -- 13 (CR_SHAG_FK)
    c_msg_no_cntnr_type CONSTANT VARCHAR2(200) := 'هذا نوع الحاوية غير موجود';                 -- 13 (CRD_CNTT_FK)
    -- APEX-only texts (Forms: a silent FORM_TRIGGER_FAILURE) - review at UAT
    c_msg_no_record     CONSTANT VARCHAR2(200) := 'لا يوجد تسجيل مفتوح، اختر التسجيل أولاً';
    c_msg_record_open   CONSTANT VARCHAR2(200) := 'التسجيل محفوظ بالفعل - استخدم مسح لإدخال تسجيل جديد';

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================

    -- the open registration (P0_PAGE_PK); NULL row when none
    FUNCTION registration_row (p_page_pk IN VARCHAR2) RETURN cntnr_regs%ROWTYPE
    IS
        v_row cntnr_regs%ROWTYPE;
    BEGIN
        IF p_page_pk IS NOT NULL THEN
            SELECT cr.* INTO v_row FROM cntnr_regs cr
             WHERE cr.ROWID = CHARTOROWID(FORMS_APX.ROWID_FROM_URL(p_page_pk));
        END IF;
        RETURN v_row;
    EXCEPTION
        WHEN NO_DATA_FOUND OR VALUE_ERROR OR SYS_INVALID_ROWID THEN
            RETURN v_row;
    END registration_row;

    -- the open registration, refused when none (grid DML)
    FUNCTION open_registration (p_page_pk IN VARCHAR2) RETURN cntnr_regs%ROWTYPE
    IS
        v_row cntnr_regs%ROWTYPE := registration_row(p_page_pk);
    BEGIN
        IF v_row.reg_nbr IS NULL THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_record);
        END IF;
        RETURN v_row;
    END open_registration;

    -- PRE-INSERT / PRE-UPDATE: OWNER_NAME := NVL(:SHPG_AGNT_NAME, :ARBC_IMPR_NAME); the names are read again from
    -- their tables (the POST-QUERY / LOV values of the Forms items)
    FUNCTION owner_name (p_shpg_agnt_nbr IN NUMBER, p_hq_impr_nbr IN NUMBER) RETURN VARCHAR2
    IS
        v_agent    shpg_agnts.agnt_arbc_name%TYPE;
        v_importer single_importers.arbc_impr_name%TYPE;
    BEGIN
        SELECT MAX(shag.agnt_arbc_name) INTO v_agent FROM shpg_agnts shag WHERE shag.shpg_agnt_nbr = p_shpg_agnt_nbr;
        SELECT MAX(si.arbc_impr_name) INTO v_importer FROM single_importers si WHERE si.hq_impr_nbr = p_hq_impr_nbr;
        RETURN NVL(v_agent, v_importer);
    END owner_name;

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
        P_PAGE_PK := FORMS_APX.ROWID_FROM_URL(P_PAGE_PK);   -- URL-safe ROWID of page 652001 -> ROWID
        SELECT COUNT(*) INTO v_cnt FROM cntnr_regs cr WHERE cr.ROWID = CHARTOROWID(P0_PAGE_PK_CHECK.P_PAGE_PK);
        IF v_cnt = 0 THEN
            P_PAGE_PK := NULL;
        END IF;
    EXCEPTION
        WHEN OTHERS THEN   -- not a ROWID (ORA-01410)
            P_PAGE_PK := NULL;
    END P0_PAGE_PK_CHECK;

    -- =========================================================================
    -- BLOCK CNTNR_REGS
    -- =========================================================================
    PROCEDURE WHEN_CREATE_RECORD (P_CURR_PORT_CD IN     NUMBER,
                                  P_PORT_CD         OUT NUMBER,
                                  P_PORT_NAME       OUT VARCHAR2,
                                  P_REG_DT          OUT VARCHAR2)
    IS
    BEGIN
        P_REG_DT := FORMS_APX.HIJRI_TEXT(FORMS_APX.CUR_HIJ_DATE);
        -- SELECT PORT_CD, PORT_NAME ... WHERE PORT_CD = :PARAMETER.P_CURR_PORT_CD (no row = both stay NULL)
        SELECT sdp.port_cd, sdp.port_name INTO WHEN_CREATE_RECORD.P_PORT_CD, WHEN_CREATE_RECORD.P_PORT_NAME
          FROM sd_ports sdp WHERE sdp.port_cd = WHEN_CREATE_RECORD.P_CURR_PORT_CD;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            P_PORT_CD := NULL;
            P_PORT_NAME := NULL;
    END WHEN_CREATE_RECORD;

    PROCEDURE POST_QUERY (P_PAGE_PK         IN     VARCHAR2,
                          P_PORT_NAME          OUT VARCHAR2,
                          P_COLL_PORT_NAME     OUT VARCHAR2,
                          P_SHPG_AGNT_NAME     OUT VARCHAR2,
                          P_ARBC_IMPR_NAME     OUT VARCHAR2)
    IS
        v_cr cntnr_regs%ROWTYPE := registration_row(P_PAGE_PK);
    BEGIN
        -- SUGGESTION: Forms SELECT ... INTO raises NO_DATA_FOUND for a missing row; here the name stays empty
        SELECT MAX(sdp.port_name) INTO POST_QUERY.P_PORT_NAME FROM sd_ports sdp WHERE sdp.port_cd = v_cr.port_cd;
        SELECT MAX(sdp.port_name) INTO POST_QUERY.P_COLL_PORT_NAME FROM sd_ports sdp
         WHERE sdp.port_cd = v_cr.coll_port_cd;
        SELECT MAX(shag.agnt_arbc_name) INTO POST_QUERY.P_SHPG_AGNT_NAME FROM shpg_agnts shag
         WHERE shag.shpg_agnt_nbr = v_cr.shpg_agnt_nbr;
        SELECT MAX(si.arbc_impr_name) INTO POST_QUERY.P_ARBC_IMPR_NAME FROM single_importers si
         WHERE si.hq_impr_nbr = v_cr.hq_impr_nbr;
    END POST_QUERY;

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

    FUNCTION COLL_ORDER_VALIDATION (P_COLL_PORT_CD    IN VARCHAR2,
                                    P_COLL_ORDR_CTGRY IN VARCHAR2,
                                    P_COLL_ORDR_NBR   IN VARCHAR2,
                                    P_COLL_ORDR_DT    IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_cnt NUMBER;
        v_dt  DATE;
    BEGIN
        -- IF :COLL_PORT_CD || :COLL_ORDR_CTGRY || :COLL_ORDR_NBR || :COLL_ORDR_DT IS NOT NULL (any of them entered)
        IF P_COLL_PORT_CD || P_COLL_ORDR_CTGRY || P_COLL_ORDR_NBR || P_COLL_ORDR_DT IS NULL THEN
            RETURN NULL;
        END IF;
        IF FORMS_APX.HIJRI_DATE_ERROR(P_COLL_ORDR_DT) IS NOT NULL THEN
            RETURN NULL;                                   -- the date error comes from COLL_ORDR_DT VALIDATION
        END IF;
        v_dt := FORMS_APX.HIJRI_TEXT_TO_DATE(P_COLL_ORDR_DT);
        SELECT COUNT(*) INTO v_cnt FROM coll_orders co
         WHERE co.port_cd = COLL_ORDER_VALIDATION.P_COLL_PORT_CD
           AND co.coll_ordr_ctgry = COLL_ORDER_VALIDATION.P_COLL_ORDR_CTGRY
           AND co.coll_ordr_nbr = COLL_ORDER_VALIDATION.P_COLL_ORDR_NBR
           AND co.coll_ordr_dt = v_dt;
        RETURN CASE WHEN v_cnt = 0 THEN c_msg_coll_order END;
    END COLL_ORDER_VALIDATION;

    PROCEDURE PRE_INSERT (P_PAGE_PK       IN     VARCHAR2,
                          P_SHPG_AGNT_NBR IN     NUMBER,
                          P_HQ_IMPR_NBR   IN     NUMBER,
                          P_REG_NBR          OUT NUMBER,
                          P_OWNER_NAME       OUT VARCHAR2)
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
        --             (kept verbatim; two ports share one sequence - spec D6)
        SELECT NVL(MAX(cr.reg_nbr), 0) + 1 INTO PRE_INSERT.P_REG_NBR FROM cntnr_regs cr
         WHERE TO_CHAR(cr.reg_dt, 'YYYY-MM-MI') >= TO_CHAR(v_year_dt, 'YYYY-MM-MI');
        P_OWNER_NAME := owner_name(P_SHPG_AGNT_NBR, P_HQ_IMPR_NBR);
    END PRE_INSERT;

    PROCEDURE PRE_UPDATE (P_SHPG_AGNT_NBR IN     NUMBER,
                          P_HQ_IMPR_NBR   IN     NUMBER,
                          P_OWNER_NAME       OUT VARCHAR2)
    IS
    BEGIN
        P_OWNER_NAME := owner_name(P_SHPG_AGNT_NBR, P_HQ_IMPR_NBR);
    END PRE_UPDATE;

    FUNCTION REGISTRATION_PAGE_PK (P_PORT_CD IN NUMBER,
                                   P_REG_NBR IN NUMBER,
                                   P_REG_DT  IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_rowid VARCHAR2(30);
        v_dt    DATE := FORMS_APX.HIJRI_TEXT_TO_DATE(P_REG_DT);
    BEGIN
        SELECT MAX(ROWIDTOCHAR(cr.ROWID)) INTO v_rowid FROM cntnr_regs cr
         WHERE cr.port_cd = REGISTRATION_PAGE_PK.P_PORT_CD AND cr.reg_nbr = REGISTRATION_PAGE_PK.P_REG_NBR
           AND cr.reg_dt = v_dt;
        RETURN v_rowid;
    END REGISTRATION_PAGE_PK;

    -- =========================================================================
    -- BLOCK CNTNR_REG_DETAILS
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

    PROCEDURE CNTNR_REG_DETAILS_SAVE_ROW (APEX$ROW_STATUS IN VARCHAR2,
                                          ROW_ID          IN VARCHAR2,
                                          P_PAGE_PK       IN VARCHAR2,
                                          CNTNR_MRK       IN VARCHAR2,
                                          CNTNR_TYPE_CD   IN NUMBER,
                                          ACTL_TARE_WT    IN NUMBER)
    IS
        v_cr    cntnr_regs%ROWTYPE := open_registration(P_PAGE_PK);
        v_row   VARCHAR2(30) := ROW_ID;
        v_mrk   VARCHAR2(25) := CNTNR_MRK;
        v_type  NUMBER := CNTNR_TYPE_CD;
        v_wt    NUMBER := ACTL_TARE_WT;
        v_seq   NUMBER;
    BEGIN
        IF APEX$ROW_STATUS = 'C' THEN
            -- PRE-INSERT: CNTNR_SEQ := MAX + 1 of the registration (PORT_CD / REG_NBR / REG_DT)
            SELECT NVL(MAX(crd.cntnr_seq), 0) + 1 INTO v_seq FROM cntnr_reg_details crd
             WHERE crd.port_cd = v_cr.port_cd AND crd.reg_nbr = v_cr.reg_nbr AND crd.reg_dt = v_cr.reg_dt;
            INSERT INTO cntnr_reg_details (port_cd, reg_nbr, reg_dt, cntnr_seq, cntnr_mrk, cntnr_type_cd, actl_tare_wt)
            VALUES (v_cr.port_cd, v_cr.reg_nbr, v_cr.reg_dt, v_seq, v_mrk, v_type, v_wt);
        ELSIF APEX$ROW_STATUS = 'U' THEN
            UPDATE cntnr_reg_details crd
               SET crd.cntnr_mrk = v_mrk, crd.cntnr_type_cd = v_type, crd.actl_tare_wt = v_wt
             WHERE crd.ROWID = CHARTOROWID(v_row);
        ELSIF APEX$ROW_STATUS = 'D' THEN
            DELETE FROM cntnr_reg_details crd WHERE crd.ROWID = CHARTOROWID(v_row);
        END IF;
    END CNTNR_REG_DETAILS_SAVE_ROW;

    -- =========================================================================
    -- PACKAGE VERSION   (SELECT SPSS6520.PKG_VERSION FROM dual;)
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
    -- -- APEX-DA: OWNER_TYPE.WHEN-LIST-CHANGED -> DA "OWNER_TYPE WHEN-LIST-CHANGED" clears the importer (1) or the agent
    --    (else); DA "OWNER_TYPE LOCK" (also on page load) locks the side not used (WHEN-NEW-FORM-INSTANCE disables
    --    HQ_IMPR_NBR). OWNER_TYPE.KEY-NEXT-ITEM (GO_ITEM agent / importer) is navigation only.
    -- -- APEX-DA: OWN_PROVE.WHEN-LIST-CHANGED -> DA "OWN_PROVE WHEN-LIST-CHANGED" clears COLL_PORT_CD / NAME / ORDR_NBR /
    --    ORDR_DT for 4 (COLL_ORDR_CTGRY kept, as Forms); DA "OWN_PROVE LOCK" locks the four COLL_* items for 4.
    -- -- APEX-DA: SHPG_AGNT_NBR.KEY-LISTVAL / SHPG_AGNT_NBR2 (LOV form LOV_SHPG_AGNTS, P_AGENT_TYPE 9, P_AGENT_STATUS 2)
    --    -> Popup LOV LOV_SHPG_AGNTS, AGNT_ARBC_NAME = Additional Output.
    -- -- APEX-DA: HQ_IMPR_NBR.KEY-LISTVAL / IMP_BUT (LOV form LOV_HQ_IMP) -> Popup LOV LOV_HQ_IMP, ARBC_IMPR_NAME =
    --    Additional Output.
    -- -- APEX-DA: COLL_PORT_BUT (LOV form LOV_SD_PORTS) -> Popup LOV LOV_SD_PORTS on COLL_PORT_CD, PORT_NAME = output.
    -- -- APEX-DA: CNTNR_TYPE_CD.KEY-LISTVAL / CNTNR_TYPE_CD2 (LOV form LOV_CNTNR_TYPES) -> Popup LOV column
    --    CNTNR_TYPE_CD (LOV_CNTNR_TYPES), CNTNR_TYPE = Additional Output.
    -- -- APEX-DA: REG_DT / COLL_ORDR_DT KEY-LISTVAL / KEY-F4 (Hijri calendar) -> Hijri text items.
END SPSS6520;
/
SHOW ERRORS
