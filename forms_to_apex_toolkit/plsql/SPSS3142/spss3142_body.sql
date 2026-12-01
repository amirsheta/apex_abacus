-- =============================================================================
-- Package body: SPSS3142   (matches spss3142_spec.sql - f345 standard)
-- Source form : SPSS3142.fmb (module SPSS3142_CNTRL)   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-12-02   (see the spec history)
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK (APEX commits the page),
--        parameters named after their binds without I_ / IO_ / O_; page items P<page>_X -> P_X;
--        inside SQL every parameter is qualified with its member name; identifiers <= 30 bytes.
-- Common helpers: FORMS_APX (version 005), called as FORMS_APX.<NAME>.
-- Layout (docs/f345_reference_standard.md §10): PRIVATE HELPERS -> f345 HELPERS -> BLOCK CNTNRS_IN_OUT_REQUEST
-- -> PROGRAM UNITS -> VERSION -> UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only).
-- Status: NOT COMPILED.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS3142
AS
    -- PU CGUI$GET_NEXT_CNTNR_IN_OUT_REQ: GNRL.GET_SEQUENCE_VALUE(:PARAMETER.P_CURR_PORT_CD, 'CNTNR_IN_OUT_REQ_SEQ')
    c_request_sequence  CONSTANT VARCHAR2(30)  := 'CNTNR_IN_OUT_REQ_SEQ';
    -- block WHERE clause CNTNR_REQ_TYPE = 2 (طلب اخراج حاوية من الجمرك) AND PORT_CD = :PARAMETER.P_CURR_PORT_CD,
    -- CG_REF_CODES domain CNTNR_REQ_TYPE
    c_exit_request      CONSTANT NUMBER        := 2;
    -- CG_REF_CODES domain IN_OUT_CNTNR_STAT: 1 انتظار موافقة, 2 تمت الموافقة, 3 رفض الطلب
    c_status_waiting    CONSTANT NUMBER        := 1;
    c_status_approved   CONSTANT NUMBER        := 2;
    -- INS_CNTNRS_MOVMENTS: SEA_SHPMT.CNTNR_MOVMENT(..., 3, 9, ...) (movement codes of the Forms call, verbatim)
    c_movement_from     CONSTANT NUMBER        := 3;
    c_movement_to       CONSTANT NUMBER        := 9;
    -- PU CALL_PORTS_LOV: WHERE port_cd = P_CURR_PORT_CD AND PORT_TYPE = 1 AND PORT_STATUS = 1
    c_port_type_customs CONSTANT NUMBER        := 1;
    -- Des$Form_errors.MSGGETTEXT(13, 'This <p1> does not exist', 'رقم الجمرك') as CIC_AMSG shows it (mess_list 13)
    c_msg_port_unknown  CONSTANT VARCHAR2(200) := 'هذا رقم الجمرك غير موجود';
    -- PRE-INSERT: MSGGETTEXT(3, 'No row in table <p1>', 'SYS.DUAL') / MSGGETTEXT(24, 'More than one row in table <p1>')
    c_msg_no_sequence   CONSTANT VARCHAR2(200) := 'لا يوجد سجلات في الجدول SYS.DUAL';
    -- no Forms text: FRM-40200 (PRE-RECORD UPDATE_ALLOWED false) / FRM-41049 (Delete Allowed = false)
    c_msg_no_update     CONSTANT VARCHAR2(200) := 'لا يمكن تعديل الطلب بعد الموافقة عليه أو رفضه';
    c_msg_no_delete     CONSTANT VARCHAR2(200) := 'لا يمكن حذف طلب الحاوية';

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================

    -- the stored request of P0_PAGE_PK (NULL fields when the key is empty or no longer a row)
    PROCEDURE stored_request (p_page_pk        IN     VARCHAR2,
                              p_port_cd           OUT NUMBER,
                              p_cntnr_mrk         OUT VARCHAR2,
                              p_cntner_type_cd    OUT NUMBER,
                              p_cntnr_req_type    OUT NUMBER,
                              p_req_status        OUT NUMBER)
    IS
    BEGIN
        IF p_page_pk IS NULL THEN
            RETURN;
        END IF;
        SELECT cir.port_cd, cir.cntnr_mrk, cir.cntner_type_cd, cir.cntnr_req_type, cir.req_status
          INTO p_port_cd, p_cntnr_mrk, p_cntner_type_cd, p_cntnr_req_type, p_req_status
          FROM cntnrs_in_out_request cir
         WHERE cir.ROWID = CHARTOROWID(p_page_pk);
    EXCEPTION
        WHEN NO_DATA_FOUND OR SYS_INVALID_ROWID THEN
            NULL;
    END stored_request;

    -- =========================================================================
    -- f345 HELPERS
    -- =========================================================================
    PROCEDURE P0_PAGE_PK_CHECK (P_PAGE_PK      IN OUT VARCHAR2,
                                P_CURR_PORT_CD IN     NUMBER)
    IS
        v_cnt NUMBER;
    BEGIN
        IF P_PAGE_PK IS NULL THEN
            RETURN;
        END IF;
        P_PAGE_PK := FORMS_APX.ROWID_FROM_URL(P_PAGE_PK);   -- URL-safe ROWID of page 314201 -> ROWID
        SELECT COUNT(*)
          INTO v_cnt
          FROM cntnrs_in_out_request cir
         WHERE cir.ROWID = CHARTOROWID(P0_PAGE_PK_CHECK.P_PAGE_PK)
           AND cir.cntnr_req_type = c_exit_request            -- block WHERE clause
           AND cir.port_cd = P0_PAGE_PK_CHECK.P_CURR_PORT_CD;
        IF v_cnt = 0 THEN
            P_PAGE_PK := NULL;
        END IF;
    EXCEPTION
        WHEN OTHERS THEN               -- ORA-01410 invalid ROWID ...: not a key of this page
            P_PAGE_PK := NULL;
    END P0_PAGE_PK_CHECK;

    -- =========================================================================
    -- BLOCK CNTNRS_IN_OUT_REQUEST
    -- =========================================================================

    -- Source: CNTNRS_IN_OUT_REQUEST.POST-QUERY
    -- Original Forms code (three blocks, each EXCEPTION WHEN OTHERS THEN NULL):
    --   SELECT PORT_NAME INTO :DSP_PORT_NAME FROM SD_PORTS WHERE PORT_CD = :PORT_CD;
    --   SELECT REP_NAME INTO :DSP_REP_NAME FROM REPS WHERE PORT_CD = :PORT_CD AND REP_NBR = :REP_NBR;
    --   SELECT CNTNR_TYPE INTO :DSP_CNTNR_TYPE_NAME FROM CNTNR_TYPES WHERE CNTNR_TYPE_CD = :CNTNER_TYPE_CD;
    PROCEDURE POST_QUERY (P_PORT_CD             IN     NUMBER,
                          P_REP_NBR             IN     NUMBER,
                          P_CNTNER_TYPE_CD      IN     NUMBER,
                          P_DSP_PORT_NAME          OUT VARCHAR2,
                          P_DSP_REP_NAME           OUT VARCHAR2,
                          P_DSP_CNTNR_TYPE_NAME    OUT VARCHAR2)
    IS
    BEGIN
        CALL_PORTS_LOV(P_PORT_CD, P_DSP_PORT_NAME);
        CALL_REP_LOV(P_PORT_CD, P_REP_NBR, P_DSP_REP_NAME);
        CALL_CNTNR_TYPE_LOV(P_CNTNER_TYPE_CD, P_DSP_CNTNR_TYPE_NAME);
    END POST_QUERY;

    -- Source: CNTNRS_IN_OUT_REQUEST.PRE-RECORD
    -- Original Forms code:
    --   IF :cntnrs_in_out_request.req_status = 1 THEN  -- فى انتظار الموافقة
    --     set_block_property(blk_id, update_allowed, property_true);
    --   ELSE                                           -- قبول أو رفض
    --     set_block_property(blk_id, update_allowed, property_false);
    --   END IF;
    -- The stored status decides (Forms: the record as queried; a new record is never "update").
    FUNCTION REQ_STATUS_IS_READ_ONLY (P_PAGE_PK IN VARCHAR2)
       RETURN BOOLEAN
    IS
        v_port_cd        NUMBER;
        v_cntnr_mrk      VARCHAR2(25);
        v_cntner_type_cd NUMBER;
        v_cntnr_req_type NUMBER;
        v_req_status     NUMBER;
    BEGIN
        IF P_PAGE_PK IS NULL THEN
            RETURN FALSE;
        END IF;
        stored_request(P_PAGE_PK, v_port_cd, v_cntnr_mrk, v_cntner_type_cd, v_cntnr_req_type, v_req_status);
        RETURN v_port_cd IS NOT NULL AND NVL(v_req_status, 0) != c_status_waiting;
    END REQ_STATUS_IS_READ_ONLY;

    -- Source: PU CALL_PORTS_LOV (P_TAB_NAME SD_PORTS, P_WHR_STMNT
    --   'where port_cd = '||:parameter.P_CURR_PORT_CD||' and PORT_TYPE = 1 AND PORT_STATUS = 1 ORDER BY port_cd')
    -- The Forms list holds only the user's port; a typed code was not checked by Forms (no WHEN-VALIDATE-ITEM).
    -- SUGGESTION: spec D1 - confirm that a request may only be entered for the user's own port.
    FUNCTION PORT_CD_VALIDATION (P_PORT_CD      IN NUMBER,
                                 P_CURR_PORT_CD IN NUMBER)
       RETURN VARCHAR2
    IS
        v_cnt NUMBER;
    BEGIN
        IF P_PORT_CD IS NULL THEN
            RETURN NULL;                                      -- Value Required reports it
        END IF;
        SELECT COUNT(*)
          INTO v_cnt
          FROM sd_ports sdp
         WHERE sdp.port_cd = PORT_CD_VALIDATION.P_PORT_CD
           AND sdp.port_cd = PORT_CD_VALIDATION.P_CURR_PORT_CD
           AND sdp.port_type = c_port_type_customs
           AND sdp.port_status = 1;
        RETURN CASE WHEN v_cnt = 0 THEN c_msg_port_unknown END;
    END PORT_CD_VALIDATION;

    -- Source: PU CALL_PORTS_LOV (IF P_GLOB_COL_3 IS NOT NULL THEN :dsp_PORT_NAME := P_GLOB_COL_3)
    --         + POST-QUERY (PORT_NAME of SD_PORTS, WHEN OTHERS THEN NULL)
    PROCEDURE CALL_PORTS_LOV (P_PORT_CD       IN     NUMBER,
                              P_DSP_PORT_NAME    OUT VARCHAR2)
    IS
    BEGIN
        IF P_PORT_CD IS NULL THEN
            RETURN;
        END IF;
        SELECT sdp.port_name
          INTO CALL_PORTS_LOV.P_DSP_PORT_NAME
          FROM sd_ports sdp
         WHERE sdp.port_cd = CALL_PORTS_LOV.P_PORT_CD;
    EXCEPTION
        WHEN OTHERS THEN
            P_DSP_PORT_NAME := NULL;
    END CALL_PORTS_LOV;

    -- Source: PU CALL_REP_LOV (IF P_GLOB_COL_2 IS NOT NULL THEN :dsp_rep_NAME := P_GLOB_COL_2)
    --         + POST-QUERY (REP_NAME of REPS of the port, WHEN OTHERS THEN NULL)
    PROCEDURE CALL_REP_LOV (P_PORT_CD      IN     NUMBER,
                            P_REP_NBR      IN     NUMBER,
                            P_DSP_REP_NAME    OUT VARCHAR2)
    IS
    BEGIN
        IF P_REP_NBR IS NULL THEN
            RETURN;
        END IF;
        SELECT rep.rep_name
          INTO CALL_REP_LOV.P_DSP_REP_NAME
          FROM reps rep
         WHERE rep.port_cd = CALL_REP_LOV.P_PORT_CD
           AND rep.rep_nbr = CALL_REP_LOV.P_REP_NBR;
    EXCEPTION
        WHEN OTHERS THEN               -- no port yet / unknown representative: no name (FK COCUSTOMS_REP_FK on save)
            P_DSP_REP_NAME := NULL;
    END CALL_REP_LOV;

    -- Source: PU CALL_CNTNR_TYPE_LOV (IF P_GLOB_COL_2 IS NOT NULL THEN :dsp_CNTNR_TYPE_NAME := P_GLOB_COL_2)
    --         + POST-QUERY (CNTNR_TYPE of CNTNR_TYPES, WHEN OTHERS THEN NULL)
    PROCEDURE CALL_CNTNR_TYPE_LOV (P_CNTNER_TYPE_CD      IN     NUMBER,
                                   P_DSP_CNTNR_TYPE_NAME    OUT VARCHAR2)
    IS
    BEGIN
        IF P_CNTNER_TYPE_CD IS NULL THEN
            RETURN;
        END IF;
        SELECT cnt.cntnr_type
          INTO CALL_CNTNR_TYPE_LOV.P_DSP_CNTNR_TYPE_NAME
          FROM cntnr_types cnt
         WHERE cnt.cntnr_type_cd = CALL_CNTNR_TYPE_LOV.P_CNTNER_TYPE_CD;
    EXCEPTION
        WHEN OTHERS THEN
            P_DSP_CNTNR_TYPE_NAME := NULL;
    END CALL_CNTNR_TYPE_LOV;

    -- Source: CNTNRS_IN_OUT_REQUEST.PRE-INSERT (CGUI$GET_UNIQUE_ID) + PU CGUI$GET_NEXT_CNTNR_IN_OUT_REQ
    -- Original Forms code:
    --   IF (name_in('CNTNRS_IN_OUT_REQUEST.CNTNR_IN_OUT_REQ_ISN') IS NULL) THEN
    --     CGUI$GET_NEXT_CNTNR_IN_OUT_REQ(:CNTNRS_IN_OUT_REQUEST.CNTNR_IN_OUT_REQ_ISN);
    --     -- cursor SELECT GNRL.GET_SEQUENCE_VALUE(:PARAMETER.P_CURR_PORT_CD,'CNTNR_IN_OUT_REQ_SEQ') FROM SYS.DUAL
    --   EXCEPTION WHEN NO_DATA_FOUND -> MSGGETTEXT(3, ...) 'F' + RAISE_FAILURE
    -- APEX (user decision 2026-12-02, spec D3): the request type is always 2 here (Forms: default 1, enterable).
    PROCEDURE PRE_INSERT (P_CURR_PORT_CD         IN     NUMBER,
                          P_CNTNR_IN_OUT_REQ_ISN IN OUT NUMBER,
                          P_CNTNR_REQ_TYPE       IN OUT NUMBER)
    IS
    BEGIN
        P_CNTNR_REQ_TYPE := c_exit_request;                   -- block WHERE CNTNR_REQ_TYPE = 2
        IF P_CNTNR_IN_OUT_REQ_ISN IS NULL THEN
            P_CNTNR_IN_OUT_REQ_ISN := GNRL.GET_SEQUENCE_VALUE(P_CURR_PORT_CD, c_request_sequence);
            IF P_CNTNR_IN_OUT_REQ_ISN IS NULL THEN
                FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_sequence);
            END IF;
        END IF;
    END PRE_INSERT;

    -- Source: CNTNRS_IN_OUT_REQUEST.PRE-UPDATE (BEGIN ins_cntnrs_movments; END;) + PRE-RECORD (UPDATE_ALLOWED)
    PROCEDURE PRE_UPDATE (P_PAGE_PK    IN VARCHAR2,
                          P_REQ_STATUS IN NUMBER)
    IS
        v_port_cd        NUMBER;
        v_cntnr_mrk      VARCHAR2(25);
        v_cntner_type_cd NUMBER;
        v_cntnr_req_type NUMBER;
        v_req_status     NUMBER;
    BEGIN
        stored_request(P_PAGE_PK, v_port_cd, v_cntnr_mrk, v_cntner_type_cd, v_cntnr_req_type, v_req_status);
        IF v_port_cd IS NULL OR NVL(v_req_status, -1) = NVL(P_REQ_STATUS, -1) THEN
            RETURN;                    -- record not changed: Forms fires no PRE-UPDATE (and updates nothing)
        END IF;
        IF NVL(v_req_status, 0) != c_status_waiting THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_update);   -- PRE-RECORD: block not updatable
        END IF;
        -- the other columns cannot be updated (Update Allowed = false): the stored values are the record's values
        INS_CNTNRS_MOVMENTS(v_port_cd, v_cntnr_mrk, v_cntner_type_cd, v_cntnr_req_type, P_REQ_STATUS);
    END PRE_UPDATE;

    -- Source: block CNTNRS_IN_OUT_REQUEST Delete Allowed = false
    PROCEDURE PRE_DELETE
    IS
    BEGIN
        FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_delete);
    END PRE_DELETE;

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================

    -- Source: PU INS_CNTNRS_MOVMENTS
    -- Original Forms code:
    --   IF :cntnrs_in_out_request.req_status = 2 AND :cntnrs_in_out_request.cntnr_req_type = 2 THEN -- تمت الموافقة على طلب الاخراج
    --     sea_shpmt.cntnr_movment(:port_cd, :cntnr_mrk, :cntner_type_cd, 3, 9, p_message_code, p_message_desc);
    --   END IF;
    -- SUGGESTION: Forms ignores p_message_code / p_message_desc; a failed movement is not reported.
    PROCEDURE INS_CNTNRS_MOVMENTS (P_PORT_CD        IN NUMBER,
                                   P_CNTNR_MRK      IN VARCHAR2,
                                   P_CNTNER_TYPE_CD IN NUMBER,
                                   P_CNTNR_REQ_TYPE IN NUMBER,
                                   P_REQ_STATUS     IN NUMBER)
    IS
        v_message_code NUMBER;
        v_message_desc VARCHAR2(200);
    BEGIN
        IF P_REQ_STATUS = c_status_approved AND P_CNTNR_REQ_TYPE = c_exit_request THEN
            SEA_SHPMT.CNTNR_MOVMENT(P_PORT_CD, P_CNTNR_MRK, P_CNTNER_TYPE_CD, c_movement_from, c_movement_to,
                                    v_message_code, v_message_desc);
        END IF;
    END INS_CNTNRS_MOVMENTS;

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
    -- UI LOGIC FOR APEX DYNAMIC ACTIONS (no code here)
    -- =========================================================================
    -- APEX-DA: PORT_CD / REP_NBR / CNTNER_TYPE_CD KEY-NEXT-ITEM and BTN_*_LOV (open the list while the code is empty)
    --          -> the Popup LOV button of the item.
    -- APEX-DA: PORT_CD / REP_NBR / CNTNER_TYPE_CD KEY-LISTVAL (name of the chosen code) -> FOS CALL_*_LOV.
    -- APEX-DA: PRE-RECORD (block not updatable) -> Read Only conditions (P0_PAGE_PK / REQ_STATUS_IS_READ_ONLY).

END SPSS3142;
/
SHOW ERRORS
