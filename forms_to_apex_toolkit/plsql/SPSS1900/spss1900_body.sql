-- =============================================================================
-- Package body: SPSS1900   (matches spss1900_spec.sql - f345 standard)
-- Source form : SPSS1900.fmb   Target: APEX 21.2 / DB 12.1.0.2   Version: 001
-- Author      : Claude Code     Created: 2026-11-29   (see the spec history)
-- Rules: no Forms built-ins (FORMS_APX instead), no COMMIT / ROLLBACK (APEX commits the page),
--        parameters named after their binds without I_ / IO_ / O_; page items P<page>_X -> P_X;
--        inside SQL every parameter is qualified with its member name; identifiers <= 30 bytes.
-- Common helpers: FORMS_APX (version 004), called as FORMS_APX.<NAME>.
-- Layout (docs/f345_reference_standard.md §10): PRIVATE HELPERS -> f345 HELPERS -> BLOCK SC_PORTS
-- -> BLOCK STRG_FEES_SETTINGS -> VERSION -> UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only).
-- Status: NOT COMPILED.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS1900
AS
    -- PRE-INSERT: GNRL.GET_SEQUENCE_VALUE(:PARAMETER.P_CURR_PORT_CD, 'STRG_FEE_STNG_SEQ')
    c_setting_sequence   CONSTANT VARCHAR2(30)  := 'STRG_FEE_STNG_SEQ';
    -- data types of CG_REF_CODES domain FIELD_DATATYPE (Forms list: 1 حروف, 2 أرقام, 3 تاريخ)
    c_type_number        CONSTANT NUMBER        := 2;
    c_type_date          CONSTANT NUMBER        := 3;
    -- texts of STR.DISPALERT in the form (verbatim)
    c_msg_english_name   CONSTANT VARCHAR2(200) := 'فضلا .. يجب إدخال اسم المتغير باللغة الانجليزية';
    c_msg_start_after_end CONSTANT VARCHAR2(200) := 'تاريخ البداية اكبر من تاريخ النهاية';
    c_msg_digits_only    CONSTANT VARCHAR2(200) := 'يسمح بإدخال الارقام فقط';
    c_msg_date_format    CONSTANT VARCHAR2(200) := 'صيغة إدخال التاريخ خاطئة';
    c_msg_day_range      CONSTANT VARCHAR2(200) := 'يوم خارج المدي';
    c_msg_month_range    CONSTANT VARCHAR2(200) := 'شهر خارج المدي';
    c_msg_started        CONSTANT VARCHAR2(200) :=
        'لا يمكن التعديل علي هذا المتغير...تاريخ البداية أقل من تاريخ اليوم ';      -- PRE-UPDATE, || ' ' || SETTING_NAME
    -- CGUV$CHK_KEYS_ON_VAL_FLD: Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>',
    -- 'START_DATE,PORT_CD,SETTING_NAME') as CIC_AMSG shows it (mess_list 6; the column names are English in Forms)
    c_msg_setting_exists CONSTANT VARCHAR2(200) := 'يوجد سجل بنفس القيمه START_DATE,PORT_CD,SETTING_NAME';

    -- =========================================================================
    -- PRIVATE HELPERS
    -- =========================================================================

    -- PU CGUV$CHK_OCO_4790756, first branch (record status INSERT): a setting with the name, port and start date
    FUNCTION setting_exists (p_setting_name IN VARCHAR2,
                             p_start_date   IN DATE,
                             p_port_cd      IN NUMBER) RETURN BOOLEAN
    IS
        v_cnt NUMBER;
    BEGIN
        SELECT COUNT(1)
          INTO v_cnt
          FROM dual
         WHERE EXISTS (SELECT 1
                         FROM strg_fees_settings sfs
                        WHERE sfs.start_date = p_start_date
                          AND sfs.port_cd = p_port_cd
                          AND sfs.setting_name = p_setting_name);
        RETURN v_cnt > 0;
    END setting_exists;

    -- CGUV$CHK_KEYS_ON_VAL_FLD of SETTING_NAME / START_DATE:
    --   CGUV$CHK_OCO_4790756(...); Des$Form_errors.PUSH(MSGGETTEXT(6, ...), 'W', 'OFG', 6);  -- a warning, no failure
    --   EXCEPTION WHEN NO_DATA_FOUND THEN NULL;
    -- The second branch of CGUV$CHK_OCO_4790756 (a queried record) asks PORT_CD = P_PORT_CD AND P_PORT_CD != PORT_CD
    -- and never finds a row: only a new record (P0_PAGE_PK empty) is checked.
    -- A PUSH without RAISE_FAILURE shows the message and goes on: FORMS_APX.MESSAGE (as IMPR1120).
    PROCEDURE warn_setting_exists (p_setting_name IN VARCHAR2,
                                   p_start_date   IN DATE,
                                   p_port_cd      IN NUMBER,
                                   p_page_pk      IN VARCHAR2)
    IS
    BEGIN
        IF p_page_pk IS NULL AND setting_exists(p_setting_name, p_start_date, p_port_cd) THEN
            FORMS_APX.MESSAGE(c_msg_setting_exists);
        END IF;
    END warn_setting_exists;

    -- SETTING_VALUE of data type 3: the stored form dd-mm-yyyy (written by SETTING_VALUE_VALIDATE_ITEM) back to the
    -- typed form ddmmyyyy, so that a saved value passes the Forms check again (inventory §15 #3); other text unchanged.
    FUNCTION typed_date_text (p_value IN VARCHAR2) RETURN VARCHAR2
    IS
    BEGIN
        IF REGEXP_LIKE(p_value, '^[0-9]{2}-[0-9]{2}-[0-9]{4}$') THEN
            RETURN REPLACE(p_value, '-');
        END IF;
        RETURN p_value;
    END typed_date_text;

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
        P_PAGE_PK := FORMS_APX.ROWID_FROM_URL(P_PAGE_PK);   -- URL-safe ROWID of page 190001 -> ROWID
        SELECT COUNT(*)
          INTO v_cnt
          FROM strg_fees_settings sfs
         WHERE sfs.ROWID = CHARTOROWID(P0_PAGE_PK_CHECK.P_PAGE_PK);   -- the WHERE clause is the port filter of 190001
        IF v_cnt = 0 THEN
            P_PAGE_PK := NULL;
        END IF;
    EXCEPTION
        WHEN OTHERS THEN               -- ORA-01410 invalid ROWID ...: not a key of this page
            P_PAGE_PK := NULL;
    END P0_PAGE_PK_CHECK;

    -- =========================================================================
    -- BLOCK SC_PORTS
    -- =========================================================================

    -- Source: SC_PORTS.PORT_CD.WHEN-VALIDATE-ITEM
    -- Original Forms code:
    --   IF :sc_ports.PORT_CD IS NOT NULL THEN
    --     SELECT PORT_NAME INTO :PORT_NAME FROM SD_PORTS WHERE PORT_CD = :sc_ports.PORT_CD;
    --   ELSE
    --     :PORT_NAME := NULL;
    --   END IF;
    --   EXCEPTION WHEN NO_DATA_FOUND THEN NULL;
    -- SUGGESTION: an unknown code keeps the old name (as Forms); emptying the name would be clearer.
    PROCEDURE PORT_CD_WHEN_VALIDATE_ITEM (P_PORT_CD   IN     NUMBER,
                                          P_PORT_NAME IN OUT VARCHAR2)
    IS
    BEGIN
        IF P_PORT_CD IS NOT NULL THEN
            SELECT sdp.port_name
              INTO PORT_CD_WHEN_VALIDATE_ITEM.P_PORT_NAME
              FROM sd_ports sdp
             WHERE sdp.port_cd = PORT_CD_WHEN_VALIDATE_ITEM.P_PORT_CD;
        ELSE
            P_PORT_NAME := NULL;
        END IF;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            NULL;
    END PORT_CD_WHEN_VALIDATE_ITEM;

    -- =========================================================================
    -- BLOCK STRG_FEES_SETTINGS
    -- =========================================================================

    -- ------------------------------------------------------------------ items
    -- Source: STRG_FEES_SETTINGS.SETTING_NAME.WHEN-VALIDATE-ITEM (first part)
    -- Original Forms code:
    --   IF :SETTING_NAME IS NOT NULL THEN
    --     SETTING_NAME_length := LENGTH(:SETTING_NAME);
    --     FOR I IN 1 .. SETTING_NAME_length LOOP
    --       V := SUBSTR(:SETTING_NAME,I,1);
    --       IF ( V BETWEEN '0' AND '9' ) OR ( V BETWEEN 'A' AND 'Z' ) OR ( V BETWEEN 'a' AND 'z' )
    --          OR ( V = ' ' ) OR (V = '_') OR (V = '-') THEN NULL;
    --       ELSE STR.DISPALERT ('فضلا .. يجب إدخال اسم المتغير باللغة الانجليزية','information');
    --            RAISE FORM_TRIGGER_FAILURE;
    --       END IF;
    --     END LOOP;
    --   END IF;
    FUNCTION SETTING_NAME_VALIDATION (P_SETTING_NAME IN VARCHAR2) RETURN VARCHAR2
    IS
        v_char VARCHAR2(1 CHAR);
    BEGIN
        FOR i IN 1 .. NVL(LENGTH(P_SETTING_NAME), 0) LOOP
            v_char := SUBSTR(P_SETTING_NAME, i, 1);
            IF NOT (   v_char BETWEEN '0' AND '9'
                    OR v_char BETWEEN 'A' AND 'Z'
                    OR v_char BETWEEN 'a' AND 'z'
                    OR v_char IN (' ', '_', '-')) THEN
                RETURN c_msg_english_name;
            END IF;
        END LOOP;
        RETURN NULL;
    END SETTING_NAME_VALIDATION;

    -- Source: STRG_FEES_SETTINGS.SETTING_NAME.WHEN-VALIDATE-ITEM
    -- Original Forms code: the check above, then
    --   :SETTING_NAME := UPPER(:SETTING_NAME);
    --   /* CGUV$CHK_KEYS_ON_VAL_FLD */ CGUV$CHK_OCO_4790756(:SETTING_NAME, :START_DATE, :STRG_FEE_STNG_ISN,
    --       :PORT_CD, :SYSTEM.RECORD_STATUS);  PUSH(MSGGETTEXT(6, ..., 'START_DATE,PORT_CD,SETTING_NAME'), 'W', ...);
    PROCEDURE SETTING_NAME_VALIDATE_ITEM (P_SETTING_NAME IN OUT VARCHAR2,
                                          P_START_DATE   IN     DATE,
                                          P_PORT_CD      IN     NUMBER,
                                          P_PAGE_PK      IN     VARCHAR2)
    IS
    BEGIN
        FORMS_APX.CHECK_ERROR(SETTING_NAME_VALIDATION(P_SETTING_NAME));
        P_SETTING_NAME := UPPER(P_SETTING_NAME);
        warn_setting_exists(P_SETTING_NAME, P_START_DATE, P_PORT_CD, P_PAGE_PK);
    END SETTING_NAME_VALIDATE_ITEM;

    -- Source: STRG_FEES_SETTINGS.START_DATE.WHEN-VALIDATE-ITEM (second part; the first part, the year >= 1950
    -- check, is commented out in Forms)
    -- Original Forms code:
    --   IF :END_DATE IS NOT NULL THEN
    --     IF :END_DATE < :START_DATE THEN
    --       STR.DISPALERT('تاريخ البداية اكبر من تاريخ النهاية','ERROR'); RAISE Form_Trigger_Failure;
    --     END IF;
    --   END IF;
    FUNCTION START_DATE_VALIDATION (P_START_DATE IN DATE,
                                    P_END_DATE   IN DATE) RETURN VARCHAR2
    IS
    BEGIN
        IF P_END_DATE IS NOT NULL AND P_END_DATE < P_START_DATE THEN
            RETURN c_msg_start_after_end;
        END IF;
        RETURN NULL;
    END START_DATE_VALIDATION;

    -- Source: STRG_FEES_SETTINGS.START_DATE.WHEN-VALIDATE-ITEM
    -- Original Forms code: the check above, then CGUV$CHK_KEYS_ON_VAL_FLD as SETTING_NAME (warning only).
    PROCEDURE START_DATE_WHEN_VALIDATE_ITEM (P_SETTING_NAME IN VARCHAR2,
                                             P_START_DATE   IN DATE,
                                             P_END_DATE     IN DATE,
                                             P_PORT_CD      IN NUMBER,
                                             P_PAGE_PK      IN VARCHAR2)
    IS
    BEGIN
        FORMS_APX.CHECK_ERROR(START_DATE_VALIDATION(P_START_DATE, P_END_DATE));
        warn_setting_exists(P_SETTING_NAME, P_START_DATE, P_PORT_CD, P_PAGE_PK);
    END START_DATE_WHEN_VALIDATE_ITEM;

    -- Source: STRG_FEES_SETTINGS.END_DATE.WHEN-VALIDATE-ITEM (second part; the year check is commented out)
    -- Original Forms code:
    --   IF :END_DATE < :START_DATE THEN
    --     STR.DISPALERT('تاريخ البداية اكبر من تاريخ النهاية','ERROR'); RAISE Form_Trigger_Failure;
    --   END IF;
    FUNCTION END_DATE_VALIDATION (P_START_DATE IN DATE,
                                  P_END_DATE   IN DATE) RETURN VARCHAR2
    IS
    BEGIN
        IF P_END_DATE < P_START_DATE THEN
            RETURN c_msg_start_after_end;
        END IF;
        RETURN NULL;
    END END_DATE_VALIDATION;

    -- Source: STRG_FEES_SETTINGS.SETTING_VALUE.WHEN-VALIDATE-ITEM (the checks)
    -- Original Forms code:
    --   IF :SETTING_DATATYPE = 2 THEN
    --     SELECT LTRIM(RTRIM(TRANSLATE(:SETTING_VALUE, '0123456789', '          '))) INTO V_LETTER FROM DUAL;
    --     IF V_LETTER IS NOT NULL THEN STR.DISPALERT('يسمح بإدخال الارقام فقط', 'ERROR'); RAISE FTF; END IF;
    --   ELSIF :SETTING_DATATYPE = 3 THEN
    --     :SETTING_VALUE := STR_db.RemoveRepeat(:SETTING_VALUE);          -- in SETTING_VALUE_VALIDATE_ITEM
    --     every character 0-9 or '-', else STR.DISPALERT('صيغة إدخال التاريخ خاطئة'); RAISE FTF;
    --     v_dd := SUBSTR(:SETTING_VALUE,1,2); v_MM := SUBSTR(:SETTING_VALUE,3,2); v_YYYY := SUBSTR(:SETTING_VALUE,5,4);
    --     IF (v_dd IS NULL OR v_mm IS NULL OR v_yyyy IS NULL) THEN 'صيغة إدخال التاريخ خاطئة'; RAISE FTF;
    --     IF (TO_NUMBER(v_dd) = 0 OR TO_NUMBER(v_dd) > 31) THEN 'يوم خارج المدي'; RAISE FTF;
    --     IF (TO_NUMBER(v_mm) = 0 OR TO_NUMBER(v_mm) > 12) THEN 'شهر خارج المدي'; RAISE FTF;
    --     :SETTING_VALUE := v_dd||'-'||v_mm||'-'||v_yyyy;                    -- in SETTING_VALUE_VALIDATE_ITEM
    --   END IF;
    -- Deviation (inventory §15 #3): the stored form dd-mm-yyyy is checked as its typed form ddmmyyyy.
    -- SUGGESTION: Forms raises an unhandled ORA-06502 for a part such as '1-' (TO_NUMBER); here it is the
    -- format message.
    FUNCTION SETTING_VALUE_VALIDATION (P_SETTING_DATATYPE IN NUMBER,
                                       P_SETTING_VALUE    IN VARCHAR2) RETURN VARCHAR2
    IS
        v_value  VARCHAR2(4000);
        v_letter VARCHAR2(4000);
        v_char   VARCHAR2(1 CHAR);
        v_dd     NUMBER;
        v_mm     NUMBER;
    BEGIN
        IF P_SETTING_VALUE IS NULL THEN
            RETURN NULL;                                  -- Required: Value Required of the item
        END IF;
        IF P_SETTING_DATATYPE = c_type_number THEN
            v_letter := LTRIM(RTRIM(TRANSLATE(P_SETTING_VALUE, '0123456789', '          ')));
            IF v_letter IS NOT NULL THEN
                RETURN c_msg_digits_only;
            END IF;
        ELSIF P_SETTING_DATATYPE = c_type_date THEN
            v_value := typed_date_text(P_SETTING_VALUE);
            FOR i IN 1 .. LENGTH(v_value) LOOP
                v_char := SUBSTR(v_value, i, 1);
                IF NOT (v_char BETWEEN '0' AND '9' OR v_char = '-') THEN
                    RETURN c_msg_date_format;
                END IF;
            END LOOP;
            IF SUBSTR(v_value, 1, 2) IS NULL OR SUBSTR(v_value, 3, 2) IS NULL OR SUBSTR(v_value, 5, 4) IS NULL THEN
                RETURN c_msg_date_format;
            END IF;
            BEGIN
                v_dd := TO_NUMBER(SUBSTR(v_value, 1, 2));
                v_mm := TO_NUMBER(SUBSTR(v_value, 3, 2));
            EXCEPTION
                WHEN VALUE_ERROR THEN
                    RETURN c_msg_date_format;
            END;
            IF v_dd = 0 OR v_dd > 31 THEN
                RETURN c_msg_day_range;
            END IF;
            IF v_mm = 0 OR v_mm > 12 THEN
                RETURN c_msg_month_range;
            END IF;
        END IF;
        RETURN NULL;
    END SETTING_VALUE_VALIDATION;

    -- Source: STRG_FEES_SETTINGS.SETTING_VALUE.WHEN-VALIDATE-ITEM
    -- Original Forms code: see SETTING_VALUE_VALIDATION; data type 3 also
    --   :SETTING_VALUE := STR_db.RemoveRepeat(:SETTING_VALUE);  (before the checks)
    --   :SETTING_VALUE := v_dd||'-'||v_mm||'-'||v_yyyy;          (after the checks)
    -- STR_DB is a DB package (MISSING SOURCE), called unchanged.
    PROCEDURE SETTING_VALUE_VALIDATE_ITEM (P_SETTING_DATATYPE IN     NUMBER,
                                           P_SETTING_VALUE    IN OUT VARCHAR2)
    IS
        v_value VARCHAR2(4000);
    BEGIN
        IF P_SETTING_DATATYPE = c_type_date AND P_SETTING_VALUE IS NOT NULL THEN
            P_SETTING_VALUE := str_db.removerepeat(P_SETTING_VALUE);
        END IF;
        FORMS_APX.CHECK_ERROR(SETTING_VALUE_VALIDATION(P_SETTING_DATATYPE, P_SETTING_VALUE));
        IF P_SETTING_DATATYPE = c_type_date AND P_SETTING_VALUE IS NOT NULL THEN
            v_value := typed_date_text(P_SETTING_VALUE);
            P_SETTING_VALUE := SUBSTR(v_value, 1, 2) || '-' || SUBSTR(v_value, 3, 2) || '-' || SUBSTR(v_value, 5, 4);
        END IF;
    END SETTING_VALUE_VALIDATE_ITEM;

    -- ------------------------------------------------------------------ DML
    -- Source: STRG_FEES_SETTINGS.PRE-INSERT + PU CGUI$GET_NEXT_STRG_FEE_STNG_SE
    -- Original Forms code:
    --   :STRG_FEES_SETTINGS.PORT_CD := :SC_PORTS.PORT_CD;
    --   SELECT GNRL.GET_SEQUENCE_VALUE(:PARAMETER.P_CURR_PORT_CD,'STRG_FEE_STNG_SEQ') INTO :STRG_FEE_STNG_ISN FROM DUAL;
    --   /* CGUI$GET_UNIQUE_ID */ IF STRG_FEE_STNG_ISN IS NULL THEN CGUI$GET_NEXT_STRG_FEE_STNG_SE(...) -- the same
    --   sequence call; never reached because the first statement filled the ISN.
    -- PORT_CD: APEX has one item P1900_PORT_CD for SC_PORTS.PORT_CD and the column, so the copy is not needed.
    -- GNRL is a DB package (MISSING SOURCE), called unchanged (SPSS1700 calls it the same way).
    PROCEDURE PRE_INSERT (P_CURR_PORT_CD      IN     NUMBER,
                          P_STRG_FEE_STNG_ISN IN OUT NUMBER)
    IS
    BEGIN
        P_STRG_FEE_STNG_ISN := gnrl.get_sequence_value(P_CURR_PORT_CD, c_setting_sequence);
    END PRE_INSERT;

    -- Source: STRG_FEES_SETTINGS.PRE-UPDATE
    -- Original Forms code:
    --   :STRG_FEES_SETTINGS.PORT_CD := :SC_PORTS.PORT_CD;
    --   IF :START_DATE < SYSDATE THEN
    --     STR.DISPALERT('لا يمكن التعديل علي هذا المتغير...تاريخ البداية أقل من تاريخ اليوم '||' '||:SETTING_NAME ,'ERROR');
    --     RAISE Form_Trigger_Failure;
    --   END IF;
    -- :START_DATE is the value on the screen (changed or not), as here.
    -- SUGGESTION: TRUNC(SYSDATE) - with SYSDATE a setting that starts today is already locked (inventory 14 #5).
    PROCEDURE PRE_UPDATE (P_START_DATE   IN DATE,
                          P_SETTING_NAME IN VARCHAR2)
    IS
    BEGIN
        IF P_START_DATE < SYSDATE THEN
            FORMS_APX.FORM_TRIGGER_FAILURE(c_msg_started || ' ' || P_SETTING_NAME);
        END IF;
    END PRE_UPDATE;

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
    -- APEX-DA: [Source: SC_PORTS.PORT_CD.WHEN-VALIDATE-ITEM, PU CALL_SD_PORTS_LOV] -> DA "PORT_CD WHEN-VALIDATE-ITEM"
    --             (Change of the Popup LOV LOV_SD_PORTS): FOS SPSS1900.PORT_CD_WHEN_VALIDATE_ITEM, returns PORT_NAME.
    -- APEX-DA: [Source: SETTING_NAME / START_DATE / END_DATE / SETTING_VALUE WHEN-VALIDATE-ITEM] -> DAs of the same
    --             names (Change, only when entered): FOS calls of the members above; the checks are also the
    --             validations SETTING_NAME VALIDATION, END_DATE VALIDATION, SETTING_VALUE VALIDATION at save.
    -- APEX-DA: [Source: SETTING_DATATYPE.WHEN-LIST-CHANGED :SETTING_VALUE := NULL] -> DA "SETTING_DATATYPE
    --             WHEN-LIST-CHANGED": native Clear of P1900_SETTING_VALUE.
    -- APEX-DA: [Source: SC_PORTS.PORT_CD.KEY-NEXT-ITEM + STRG_FEES_SETTINGS.WHEN-NEW-BLOCK-INSTANCE EXECUTE_QUERY] ->
    --             search page 190001: DA "PORT_CD KEY-NEXT-ITEM" refreshes the grid for the chosen port.
    -- APEX-DA: [Source: FORM.KEY-DELREC NIB.KEY_DELREC confirm] -> page 0 DELETE Confirm action (f345).

END SPSS1900;
/
SHOW ERRORS
