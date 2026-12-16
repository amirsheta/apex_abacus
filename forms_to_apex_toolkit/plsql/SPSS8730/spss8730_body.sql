-- =============================================================================
-- Package body: SPSS8730   (matches spss8725_spec.sql - f345 standard)
-- Source form : SPSS8730.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-12-16   (see the spec history)
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK, no V('...'),
--        parameters named after their binds without I_ / IO_ / O_; inside SQL every parameter is qualified with its
--        member name; identifiers <= 30 bytes. Common helpers: FORMS_APX.
-- Status: NOT COMPILED.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8730
AS
    c_msg_port          CONSTANT VARCHAR2(100) := 'رمز الجمرك';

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
    -- BLOCK DCLTN
    -- =========================================================================
    FUNCTION port_name (P_PORT_CD IN VARCHAR2, P_ACTIVE IN VARCHAR2)
       RETURN VARCHAR2
    IS
        v_name sd_ports.port_name%TYPE;
    BEGIN
        SELECT MAX(p.port_name) INTO v_name FROM sd_ports p
         WHERE p.port_cd = port_name.P_PORT_CD
           AND (port_name.P_ACTIVE = 'N' OR p.port_status = 1);
        RETURN v_name;
    END port_name;

    PROCEDURE WHEN_CREATE_RECORD (P_PORT_CD4          IN OUT VARCHAR2,
                                  P_L_SDP_PORT_NAME   IN OUT VARCHAR2,
                                  P_CURR_PORT_CD      IN     VARCHAR2)
    IS
    BEGIN
        IF P_PORT_CD4 IS NULL THEN
            P_PORT_CD4 := P_CURR_PORT_CD;
            P_L_SDP_PORT_NAME := port_name(P_PORT_CD4, 'N');   -- NO_DATA_FOUND -> NULL as in Forms
        END IF;
    END WHEN_CREATE_RECORD;

    FUNCTION PORT_CD4_VALIDATION (P_PORT_CD4 IN VARCHAR2)
       RETURN VARCHAR2
    IS
    BEGIN
        IF P_PORT_CD4 IS NOT NULL AND port_name(P_PORT_CD4, 'Y') IS NULL THEN
            RETURN FORMS_APX.ARABIC_MESSAGE(18, 200);   -- STR.DISPARBMSG(18, 200, 'ERROR') + FTF
        END IF;
        RETURN NULL;
    END PORT_CD4_VALIDATION;

    PROCEDURE SEARCH_CHECK (P_PORT_CD4 IN VARCHAR2, P_DCLTN_DT IN VARCHAR2)
    IS
    BEGIN
        FORMS_APX.CHECK_ERROR(FORMS_APX.REQUIRED_VALIDATION(ITEM_VALUE => P_PORT_CD4, ITEM_LABEL => c_msg_port));
        FORMS_APX.CHECK_ERROR(PORT_CD4_VALIDATION(P_PORT_CD4));
        FORMS_APX.CHECK_ERROR(FORMS_APX.HIJRI_DATE_ERROR(P_DCLTN_DT));
    END SEARCH_CHECK;
END SPSS8730;
/
SHOW ERRORS
