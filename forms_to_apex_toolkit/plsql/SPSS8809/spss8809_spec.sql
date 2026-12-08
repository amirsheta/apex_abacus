-- =============================================================================
-- Package     : SPSS8809             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS8809.fmb (Oracle Forms 12c) - report parameter form of SPSS8809.rdf
--               "إحصائية بالمعاملات المفسوحة" (cleared import transactions per day: containers, without containers,
--               cars, livestock)
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS) built from f345
--               page 8809 (SPSS8809) - report page: no search page, no DML
-- Author      : Claude Code
-- Created     : 2026-12-06
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS (items in navigation order)
--               -> BLOCK TOOLBAR (PRINT) -> PROGRAM UNITS (PRINT_SPSS8809_ARD).
--               First SPSS report screen; the model of the next SPSS report forms (analysis/SPSS8809).
-- Report      : SPSS8809.rdf is the ARD package SPSS8809_ARD (plsql/SPSS8809, standard 13-c,
--               scripts/gen_ard_spss_reports.py). REP.Run_Product becomes PRINT_SPSS8809_ARD, which returns the ardpdf
--               link; the page opens it in a new tab (standard 13-b). Report page buttons: PRINT, CLEAR, BACK only
--               (DEC-017 / DEC-018).
-- Decisions   : (spec D1) the page PRINT follows PU CHECK_VAL (VIEW: END_DT + 1, the report period ends with the whole
--               last day), not PU PRINT_CHECK_VAL (same code without the + 1: the last day was left out and the RDF
--               title CF_date showed the day before it). The member keeps the standard name PRINT_CHECK_VAL.
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P8809_<ITEM> -> P_<ITEM>; application items keep their name
--               (P_CURR_PORT_CD). Inside SQL a parameter is qualified with its member name. PRINT_SPSS8809_ARD is
--               called by this package only (public for tests): its parameters are p_<name> (internal style).
--               Hijri dates arrive as text in FORMS_APX.HIJRI_DATE_FORMAT (the f345 Hijri picker).
--               Rule: scripts/parameter_names.py.
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no COMMIT / ROLLBACK; no V('...').
-- Owner       : LIB_APX_USR; public synonym SPSS8809 + EXECUTE grants at the end of this file.
--               LIB_APX_USR needs direct grants: SELECT on SD_PORTS, SC_PORT_SETTING; EXECUTE on FORMS_APX.
-- Status      : NOT COMPILED.
-- History     : 2026-12-06 Claude Code 001 Initial migration (report as ARD package SPSS8809_ARD, ARD_URL / ARD_DSNAME
--                          from SC_PORT_SETTING 999 / 99, as the IMPR report screens)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8809 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8809';
   V_LAST_MODIFY_DT    VARCHAR2 (10) := '06-12-2026';
   V_MODIFIED_BY       VARCHAR2 (50) := 'Claude Code';
   V_INFO              VARCHAR2 (500)
      :=    'PACKAGE NAME :  '
         || V_PACKAGE_NAME
         || CHR (10)
         || CHR (13)
         || V_PKG_VERSION
         || CHR (10)
         || CHR (13)
         || 'MODIFIED DATE : '
         || V_LAST_MODIFY_DT
         || CHR (10)
         || CHR (13)
         || 'MODIFIED BY : '
         || V_MODIFIED_BY;

    -- =========================================================================
    -- FORM LEVEL                                   (Forms: form-level triggers)
    -- =========================================================================
    -- Source: WHEN-NEW-FORM-INSTANCE (business part)
    --   :REPORT_NO := :parameter.p_sys_id || '-' || :parameter.p_rep_no; :PARAMETER.P_REPORT_NO := :REPORT_NO;
    --   (SELECT port_name INTO :PORT_title ...; PORTS; :port := ... -> the same lines as
    --    CALLING_PARAMETERS.WHEN-CREATE-RECORD: PARAMETERS_WHEN_CREATE_RECORD)
    --   The menu parameters P_SYS_ID / P_REP_NO: FORMS_APX.REPORT_NUMBER, as BUTTON_LAST.CALL_RUN_REPORT passes them
    --   (P_SYS_ID = :GLOBAL.SYSTEM_OBJ = G_SYSTEM_OBJ, P_REP_NO = SEQ_NO of the module).
    -- APEX  : Process "WHEN-NEW-FORM-INSTANCE" (Before Header).
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_REPORT_NO    OUT VARCHAR2,
                                      P_MODULE_ID    IN  VARCHAR2);

    -- Source: WHEN-NEW-FORM-INSTANCE, branch :parameter.P_CURR_PORT_CD <> 99: SET_ITEM_PROPERTY('port', VISIBLE,
    --         PROPERTY_FALSE). TRUE = show the port list (head office, port 99).
    -- APEX  : server-side condition of P8809_PORT.
    FUNCTION PORT_IS_VISIBLE (P_CURR_PORT_CD IN VARCHAR2)
       RETURN BOOLEAN;

    -- =========================================================================
    -- BLOCK CALLING_PARAMETERS  (control block: report parameters)
    -- =========================================================================
    -- Source: CALLING_PARAMETERS.WHEN-CREATE-RECORD (full name CALLING_PARAMETERS_WHEN_CREATE_RECORD, 37 bytes:
    --         block part shortened) - the same three lines are in WHEN-NEW-FORM-INSTANCE:
    --   SELECT port_name INTO :PORT_title FROM SD_PORTS WHERE PORT_CD = :parameter.P_CURR_PORT_CD;
    --   PORTS;                                     -- list of the ports: Select List P8809_PORT (LOV_SD_PORT_NAMES)
    --   :port := TO_CHAR(:parameter.P_CURR_PORT_CD);
    -- An unknown port stopped Forms with ORA-01403; here the title stays empty.
    -- APEX  : Process "CALLING_PARAMETERS WHEN-CREATE-RECORD" (Before Header).
    PROCEDURE PARAMETERS_WHEN_CREATE_RECORD (P_PORT_TITLE     OUT VARCHAR2,
                                             P_PORT           OUT VARCHAR2,
                                             P_CURR_PORT_CD   IN  VARCHAR2);

    -- Source: CALLING_PARAMETERS.PORT (List Item, populated by PU PORTS from SD_PORTS; no trigger)
    -- Returns 'رمز الجمرك غير صحيح' (the IMPR / SPSS text of an unknown port) when the port is empty or not in
    -- SD_PORTS, NULL = OK. SUGGESTION: new check (a Forms list item holds only its elements; an APEX item can be
    -- posted with any value).
    FUNCTION PORT_VALIDATION (P_PORT IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: START_DT / END_DT WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE)
    -- APEX  : no member here (CLAUDE.md 4a rule 3): the DAs "<ITEM> WHEN-VALIDATE-ITEM" call
    --         FORMS_APX.CHECK_ERROR(FORMS_APX.HIJRI_DATE_ERROR(:P8809_<ITEM>)) directly, as IMPR3100;
    --         PRINT_CHECK_VAL checks the two dates again.

    -- =========================================================================
    -- BLOCK TOOLBAR  (PRINT -> page 0 button REPORT_PRINT; VIEW / KEY-F5 open the same PDF, DEC-018)
    -- =========================================================================
    -- Source: PU CHECK_VAL (VIEW, KEY-F5) - spec D1:
    --   HIJDATE.TO_greg(:START_DT, S_DT); HIJDATE.TO_greg(:END_DT, E_DT); E_DT := E_DT + 1;
    --   IF :START_DT IS NULL OR :END_DT IS NULL THEN MESSAGE('الرجاء تحديد تاريخ البداية والنهاية أولاً');
    --   ELSE REP.Run_Product(SPSS8809.rep) with P_MODULE_NAME, P_REPORT_NO, P_CURR_PORT_CD (= :PORT),
    --        P_DCLTN_TYPE (always 0), START_DT / END_DT (Gregorian 'DD-MM-YYYY').
    -- PU PRINT_CHECK_VAL (KEY-PRINT, KEY-F4) is the same code without E_DT + 1: not converted (spec D1).
    -- The port: P_CURR_PORT_CD outside head office (WHEN-NEW-FORM-INSTANCE hides PORT and sets it to the user's port),
    -- else the list item PORT.
    -- The dates go to SPSS8809_ARD as Hijri text 'YYYY-MM-MI' (the ARD convention); the TO_greg / + 1 of CHECK_VAL
    -- runs in SPSS8809_ARD (spec D2). P_DCLTN_TYPE is not sent: the RDF never reads it (spec D4).
    -- APEX  : DA "REPORT_PRINT" (custom event of page 0): FOS, Items to Return P8809_REPORT_URL.
    PROCEDURE PRINT_CHECK_VAL (P_PORT           IN  VARCHAR2,
                               P_START_DT       IN  VARCHAR2,
                               P_END_DT         IN  VARCHAR2,
                               P_REPORT_NO      IN  VARCHAR2,
                               P_HERO_TITLE     IN  VARCHAR2,
                               P_CURR_PORT_CD   IN  VARCHAR2,
                               P_REPORT_URL     OUT VARCHAR2);

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================
    -- Source: REP.Run_Product(REPORTS, :PARAMETER.P_REPORT_PATH || :PARAMETER.P_REPORT_FILE, SYNCHRONOUS, RUNTIME,
    --         FILESYSTEM, pl_id, NULL)
    -- Returns the ardpdf link of SPSS8809_ARD.ARD_SPSS8809 (standard 13-c), parameters in the order of
    -- SPSS8809_ARD_spec.sql: P_PARAMETER1 P_CURR_PORT_CD, P_PARAMETER2 START_DT, P_PARAMETER3 END_DT (Hijri text
    -- 'YYYY-MM-MI'), P_PARAMETER4 P_MODULE_NAME, P_PARAMETER5 P_REPORT_NO.
    --   ARD_URL / ARD_DSNAME: settings in SC_PORT_SETTING (SYSOBJ_ID 999, PORT_CD 99; migration/001_ard_settings.sql);
    --   missing -> error message. Not sent: DESTYPE, PARAMFORM, PRINTJOB, MAXIMIZE, ORACLE_SHUTDOWN (Reports Runtime
    --   options).
    FUNCTION PRINT_SPSS8809_ARD (p_curr_port_cd  IN VARCHAR2,
                                 p_start_dt      IN VARCHAR2,
                                 p_end_dt        IN VARCHAR2,
                                 p_module_name   IN VARCHAR2,
                                 p_report_no     IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only)
    -- =========================================================================
    -- APEX-DA: [Source: PU PORTS -> CREATE_GROUP_FROM_QUERY('GROUP_TYPE5', SELECT PORT_NAME, TO_CHAR(PORT_CD) FROM
    --          SD_PORTS) + POPULATE_LIST('PORT')] -> Select List P8809_PORT on the shared LOV LOV_SD_PORT_NAMES
    --          (LOV_APX 028).
    -- APEX-DA: [Source: START_DT / END_DT KEY-LISTVAL (intrface.Disp_Calendar), KEY-F4 (intrface.Disp_date_con)]
    --          -> f345 Hijri picker (class hijri-date-default). The :SYSTEM.MODE / INSERT_ALLOWED checks -> not needed.
    -- APEX-DA: [Source: KEY-F5 -> CHECK_VAL; KEY-PRINT / KEY-F4 -> PRINT_CHECK_VAL] -> page 0 REPORT_PRINT
    --          (REPORT_SHOW is Never, DEC-018): one PDF.
    -- APEX-DA: [Source: CALLING_PARAMETERS.P_DCLTN_TYPE (list وارد / صادر, Visible No)] -> not converted (spec D4).
    -- APEX-DA: [Source: WHEN-NEW-FORM-INSTANCE NEXT_ITEM, window state; PRE-FORM window title / icon / date format;
    --          WHEN-WINDOW-ACTIVATED] -> f345 shell.
    -- APEX-DA: [Source: TITLE block (user_name, SCREEN_NAME, SYSTEM_DATE, SYSTEM_G_DATE), LOAD_ZATCA_LOGOS, block
    --          ZATCA_LOGOS] -> hero region (module name, report number, port) and the f345 header.

END SPSS8809;
/
SHOW ERRORS

-- -----------------------------------------------------------------------------
-- Synonym and grants (run as a user allowed to create public synonyms / grant on LIB_APX_USR)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PUBLIC SYNONYM SPSS8809 FOR LIB_APX_USR.SPSS8809;

GRANT EXECUTE ON LIB_APX_USR.SPSS8809 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8809 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8809 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS8809 TO CUSTOMS;
