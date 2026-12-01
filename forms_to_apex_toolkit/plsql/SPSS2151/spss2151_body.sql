-- =============================================================================
-- Package body: SPSS2151   (matches spss2151_spec.sql - f345 standard)
-- Source form : SPSS2151.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-11-30
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK (APEX commits the page),
--        identifiers <= 30 bytes; no BOOLEAN in SQL.
-- Layout: BLOCK CNTNRS_MOVMENTS -> VERSION -> UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only).
-- Status: NOT COMPILED.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS2151
AS
    -- APEX-only texts (Forms: FRM messages of a query-only block) - review at UAT
    c_msg_no_insert CONSTANT VARCHAR2(200) := 'لا يمكن إضافة حركة حاوية في هذه الشاشة';   -- FRM-41050 (Insert Allowed = false)
    c_msg_no_update CONSTANT VARCHAR2(200) := 'لا يمكن تعديل حركة الحاوية';               -- FRM-40200 (Update Allowed = false)
    c_msg_no_delete CONSTANT VARCHAR2(200) := 'لا يمكن حذف حركة الحاوية';                 -- FRM-41049 (Delete Allowed = false)

    -- =========================================================================
    -- BLOCK CNTNRS_MOVMENTS  (10 rows, query only)
    -- =========================================================================
    -- Source: block CNTNRS_MOVMENTS Insert Allowed = false.
    PROCEDURE PRE_INSERT
    IS
    BEGIN
        FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_insert);
    END PRE_INSERT;

    -- Source: block CNTNRS_MOVMENTS Update Allowed = false.
    PROCEDURE PRE_UPDATE
    IS
    BEGIN
        FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_update);
    END PRE_UPDATE;

    -- Source: block CNTNRS_MOVMENTS Delete Allowed = false (FORM.KEY-DELREC).
    PROCEDURE PRE_DELETE
    IS
    BEGIN
        FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_no_delete);
    END PRE_DELETE;

    -- =========================================================================
    -- PACKAGE VERSION   (SELECT SPSS2151.PKG_VERSION FROM dual;)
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
    -- -- APEX-DA: CNTNRS_MOVMENTS.POST-QUERY (SELECT PORT_NAME INTO :DSP_PORT_NAME FROM SD_PORTS, WHEN OTHERS NULL) -
    --    LEFT JOIN SD_PORTS in the grid query (column DSP_PORT_NAME), no member.
    -- -- APEX-DA: FORM.KEY-ENTQRY / KEY-EXEQRY (query by example on every item of the block) - the grid toolbar
    --    search and column filters (Requires Filter: no row before a filter, as Forms opens without a query).
    -- -- APEX-DA: PORT_CD.KEY-LISTVAL / BTN_PORTS_LOV / KEY-NEXT-ITEM (CALL_PORTS_LOV in ENTER-QUERY) - column filter
    --    of PORT_CD (or the toolbar search on DSP_PORT_NAME).
    -- -- APEX-DA: CNTNR_TYPE_CD (LOV CGFK$CNTNRS_MOVMENTS_CNTNR_TYP) - column filter of CNTNR_TYPE_CD.
    -- -- APEX-DA: MOVING_TIME.KEY-LISTVAL / KEY-F4 (INTRFACE.DISP_CALENDAR 'G') - date filter of the DATE column.
    -- -- APEX-DA: MOVING_TIME.WHEN-VALIDATE-ITEM - commented out in Forms (body NULL): not converted.
END SPSS2151;
/
SHOW ERRORS
