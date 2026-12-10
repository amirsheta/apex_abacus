-- =============================================================================
-- Package     : SPSS8415             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS8415.fmb (Oracle Forms 12c) - report parameter form of SPSS8415.rdf
--               (تقرير مختصر عن البوالص المفتحات بالجمرك: the items of the BLs of manifest type 1 unloaded in a Hijri
--               period, by BL status, agent and discharge contractor, with delivery order / declaration of each item)
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS) built from f345
--               page 8415 (SPSS8415) - report page: no search page, no DML
-- Author      : Claude Code
-- Created     : 2026-12-10
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS (items in navigation order)
--               -> BLOCK TOOLBAR (PRINT) -> PROGRAM UNITS (PRINT_SPSS8415_ARD).
-- Report      : SPSS8415.rdf is the ARD package SPSS8415_ARD (plsql/SPSS8415, standard 13-c,
--               scripts/gen_ard_spss_reports.py). REP.Run_Product becomes PRINT_SPSS8415_ARD, which returns the ardpdf
--               link; the page opens it in a new tab (standard 13-b). Report page buttons: PRINT, CLEAR, BACK only.
-- Decisions   : (spec D1) KEY-F4 / KEY-F5 -> PU CHECK_VAL (SCREEN); PU PRINT_CHECK_VAL (PRINTER) is never called and
--               has the same checks and count: one page PRINT, member named PRINT_CHECK_VAL as the report pages.
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P8415_<ITEM> -> P_<ITEM>; application items keep their name
--               (P_CURR_PORT_CD). Inside SQL a parameter is qualified with its member name.
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no COMMIT / ROLLBACK; no V('...').
-- Owner       : LIB_APX_USR; public synonym SPSS8415 + EXECUTE grants at the end of this file.
--               LIB_APX_USR needs direct grants: SELECT on SD_PORTS, VSSL_BLS, VSSL_MFSTS, VSSL_BL_ITEMS, PKG_TYPES,
--               SEA_GOODS_TYPES, SHPG_AGNTS, SHIPS, SEA_DLVY_ITEMS, SEA_DLVY_ORDERS, DECLARATIONS, PORT_CONTRACTORS,
--               MFST_PCS, SC_PORT_SETTING; EXECUTE on FORMS_APX.
-- Status      : NOT COMPILED.
-- History     : 2026-12-10 Claude Code 001 Initial migration (report = new ARD package SPSS8415_ARD 001,
--                          ARD_URL / ARD_DSNAME from SC_PORT_SETTING 999 / 99, as SPSS8110)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8415 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8415';
   V_LAST_MODIFY_DT    VARCHAR2 (10) := '10-12-2026';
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
    -- FORM LEVEL
    -- =========================================================================
    -- Source: WHEN-NEW-FORM-INSTANCE (business part)
    --   :REPORT_NO := :parameter.p_sys_id || '-' || :parameter.p_rep_no;   -> FORMS_APX.REPORT_NUMBER
    --   IF :PARAMETER.P_CURR_PORT_CD != 99 THEN SELECT PORT_NAME INTO :P_CURR_PORT_NAME ...;
    --      P_LOV_PORT / P_PORT_NAME / P_PORT_CD invisible; ELSE :P_CURR_PORT_NAME := NULL; END IF;
    --   window / title / LOAD_ZATCA_LOGOS -> f345 shell.
    -- APEX  : Process "WHEN-NEW-FORM-INSTANCE" (Before Header). Outside head office P_PORT_CD gets the user port
    --         (Forms left it empty and PU CHECK_VAL used P_CURR_PORT_CD: same port).
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_REPORT_NO        OUT VARCHAR2,
                                      P_PORT_CD          OUT VARCHAR2,
                                      P_CURR_PORT_NAME   OUT VARCHAR2,
                                      P_MODULE_ID        IN  VARCHAR2,
                                      P_CURR_PORT_CD     IN  VARCHAR2);

    -- Source: WHEN-NEW-FORM-INSTANCE: P_CURR_PORT_CD != 99 -> P_PORT_CD / P_PORT_NAME / P_LOV_PORT invisible
    -- APEX  : page-load DA "PORT HIDE" (server condition) of P8415_P_PORT_CD / P8415_P_PORT_NAME.
    FUNCTION PORT_IS_VISIBLE (P_CURR_PORT_CD IN VARCHAR2)
       RETURN BOOLEAN;

    -- =========================================================================
    -- BLOCK CALLING_PARAMETERS  (control block: report parameters)
    -- =========================================================================
    -- Source: P_PORT_CD.KEY-LISTVAL / P_LOV_PORT -> REP_LOV_SD_PORTS (:GLOBAL.PORT_CD / PORT_NAME);
    --         P_PORT_CD.WHEN-VALIDATE-ITEM: SELECT PORT_NAME INTO :P_PORT_NAME FROM SD_PORTS (ORA-01403 when unknown).
    --         The name is the Additional Output of the Popup LOV (rule 3j); this returns the check only:
    --         'رمز الجمرك غير صحيح' for an unknown port, NULL = OK.
    FUNCTION P_PORT_CD_VALIDATION (P_PORT_CD IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: P_STA_CD (List Item 1 مفتحات / 4 / 5 / 6 / 2 متروكات / 3 مفتحات ومتروكات, initial 1) -> static Select List.
    -- Source: START_DT / END_DT (Datetime10, Hijri calendar, HIJDATE.VALID_HIJ_DATE) -> Hijri text items (rule 3m),
    --         check by FORMS_APX.HIJRI_DATE_ERROR; required in PRINT_CHECK_VAL.
    -- Source: P_MFST_NBR.KEY-LISTVAL / LOV_MFST_NBR -> LOV form LOV_VSSL_MFSTS (P_MFST_TYPE 1, P_PORT_CD) ->
    --         :GLOBAL.MFST_NBR / MFST_DT. APEX: Popup LOV SPSS8415_MANIFESTS (LOV_APX.LOV_MANIFEST_NUMBERS), MFST_DT =
    --         Additional Output to P8415_P_MFST_DT; no member.
    -- Source: SHIP_AGENT_NBR.WHEN-VALIDATE-ITEM: SELECT AGNT_ARBC_NAME INTO :SHMNT_AGNT_NAME FROM SHPG_AGNTS;
    --         WHEN OTHERS -> MESSAGE('رقم الوكيل خاطئ'), item cleared, LOV form LOV_SHPG_AGNTS opened.
    --         APEX: Popup LOV LOV_SHPG_AGNTS (name = Additional Output, rule 3j); this returns the check only.
    FUNCTION SHIP_AGENT_NBR_VALIDATION (P_SHIP_AGENT_NBR IN VARCHAR2)
       RETURN VARCHAR2;
    -- Source: PORT_CNTRCTR_CD.KEY-LISTVAL / P_LOV_PORT_CON -> LOV form LOV_PORT_CONTR; WHEN-VALIDATE-ITEM:
    --         SELECT PORT_CNTRCTR_ANAME FROM PORT_CONTRACTORS; WHEN OTHERS -> MESSAGE('رقم شركة التفريغ خاطئ'), cleared.
    --         APEX: Popup LOV SPSS8415_PORT_CONTRACTORS (LOV_APX.LOV_ALL_PORT_CONTRACTORS); this returns the check only.
    FUNCTION PORT_CNTRCTR_CD_VALIDATION (P_PORT_CNTRCTR_CD IN VARCHAR2)
       RETURN VARCHAR2;
    -- =========================================================================
    -- BLOCK TOOLBAR  (PRINT -> page 0 button REPORT_PRINT)
    -- =========================================================================
    -- Source: PU CHECK_VAL (KEY-F4 / KEY-F5, DESTYPE SCREEN) - spec D1 (PU PRINT_CHECK_VAL = PRINTER, never called,
    --         and it does not send P_PORT_CONTRACTORS):
    --   IF :START_DT IS NULL OR :END_DT IS NULL THEN MESSAGE('يجب إدخال الفترة'); FTF;
    --   P_STA_CD -> TRAN_SELECT (BL_STA_CD list) + ADD_WHERE (5: DO without declaration, 6: declaration not 9);
    --   P_CURR_PORT_CD := NVL(:P_PORT_CD, :PARAMETER.P_CURR_PORT_CD);
    --   SELECT COUNT(1) FROM DUAL WHERE EXISTS (VSSL_BLS ... per P_STA_CD); 0 -> 'لا يوجد سجلات تحقق المطلوب';
    --   else REP.Run_Product(SPSS8415) with P_STA_CD1, P_ADD_WHERE, P_CURR_PORT_CD, P_MFST_NBR, P_MFST_DT, START_DT,
    --   END_DT, P_SHIP_AGENT_NBR, P_SHMNT_AGNT_NAME, P_PORT_CONTRACTORS, P_STA_CD, P_MODULE_NAME, P_REPORT_NO.
    --   The count follows the RDF query (storage location, contractor, items, DO branch - spec D2 / D3) so count and
    --   report agree, as decided for SPSS8412 (user 2026-12-10).
    -- APEX  : DA "REPORT_PRINT" (custom event of page 0): FOS, Items to Return P8415_REPORT_URL.
    PROCEDURE PRINT_CHECK_VAL (P_PORT_CD          IN  VARCHAR2,
                               P_STA_CD           IN  VARCHAR2,
                               P_START_DT         IN  VARCHAR2,
                               P_END_DT           IN  VARCHAR2,
                               P_MFST_NBR         IN  VARCHAR2,
                               P_MFST_DT          IN  VARCHAR2,
                               P_SHIP_AGENT_NBR   IN  VARCHAR2,
                               P_PORT_CNTRCTR_CD  IN  VARCHAR2,
                               P_REPORT_NO        IN  VARCHAR2,
                               P_HERO_TITLE       IN  VARCHAR2,
                               P_CURR_PORT_CD     IN  VARCHAR2,
                               P_REPORT_URL       OUT VARCHAR2);
    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================
    -- Source: REP.Run_Product(REPORTS, :PARAMETER.P_REPORT_PATH || :PARAMETER.P_REPORT_FILE, ...)
    -- Returns the ardpdf link of SPSS8415_ARD.ARD_SPSS8415 (standard 13-c), parameters in the order of
    -- plsql/SPSS8415/SPSS8415_ARD_spec.sql: 1 P_CURR_PORT_CD, 2 P_STA_CD, 3 START_DT, 4 END_DT (YYYY-MM-MI),
    -- 5 P_MFST_NBR, 6 P_MFST_DT (YYYY-MM-MI), 7 P_SHIP_AGENT_NBR, 8 P_PORT_CONTRACTORS, 9 P_MODULE_NAME, 10 P_REPORT_NO.
    -- ARD_URL / ARD_DSNAME: SC_PORT_SETTING (SYSOBJ_ID 999, PORT_CD 99); missing -> error message.
    -- Not sent: DESTYPE, PARAMFORM, PRINTJOB, MAXIMIZE, ORACLE_SHUTDOWN (Reports options), P_STA_CD1 / P_ADD_WHERE
    -- (lexicals: rebuilt from P_STA_CD in the ARD), P_SHMNT_AGNT_NAME (no RDF field shows it).
    FUNCTION PRINT_SPSS8415_ARD (p_curr_port_cd       IN VARCHAR2,
                                 p_sta_cd             IN VARCHAR2,
                                 p_start_dt           IN VARCHAR2,
                                 p_end_dt             IN VARCHAR2,
                                 p_mfst_nbr           IN VARCHAR2,
                                 p_mfst_dt            IN VARCHAR2,
                                 p_ship_agent_nbr     IN VARCHAR2,
                                 p_port_contractors   IN VARCHAR2,
                                 p_module_name        IN VARCHAR2,
                                 p_report_no          IN VARCHAR2)
       RETURN VARCHAR2;
    -- =========================================================================
    -- UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only)
    -- =========================================================================
    -- APEX-DA: [Source: P_LOV_PORT -> REP_LOV_SD_PORTS (:GLOBAL.PORT_CD / PORT_NAME)] -> Popup LOV P8415_P_PORT_CD.
    -- APEX-DA: [Source: KEY-PRINT = NULL] -> no member.
    -- APEX-DA: [Source: LOV_SPMT_AGNT / P_LOV_PORT_CON buttons (port required first at head office)] -> Popup LOVs
    --          P8415_SHIP_AGENT_NBR / P8415_PORT_CNTRCTR_CD (the lists do not depend on the port - spec D6).
    -- APEX-DA: [Source: WHEN-WINDOW-ACTIVATED, PRE-FORM, LOAD_ZATCA_LOGOS, block ZATCA_LOGOS] -> f345 shell.

END SPSS8415;
/
SHOW ERRORS

-- -----------------------------------------------------------------------------
-- Synonym and grants (run as a user allowed to create public synonyms / grant on LIB_APX_USR)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PUBLIC SYNONYM SPSS8415 FOR LIB_APX_USR.SPSS8415;

GRANT EXECUTE ON LIB_APX_USR.SPSS8415 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8415 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8415 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS8415 TO CUSTOMS;
