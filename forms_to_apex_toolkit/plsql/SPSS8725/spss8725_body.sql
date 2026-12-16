-- =============================================================================
-- Package body: SPSS8725   (matches spss8725_spec.sql - f345 standard)
-- Source form : SPSS8725.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-12-16   (see the spec history)
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK, no V('...'),
--        parameters named after their binds without I_ / IO_ / O_; inside SQL every parameter is qualified with its
--        member name; identifiers <= 30 bytes. Common helpers: FORMS_APX.
-- Status: NOT COMPILED.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8725
AS
    c_msg_search        CONSTANT VARCHAR2(100) := 'رقم الحاوية';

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
END SPSS8725;
/
SHOW ERRORS
