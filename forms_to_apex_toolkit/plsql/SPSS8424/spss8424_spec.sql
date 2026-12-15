-- =============================================================================
-- Package     : SPSS8424             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS8424.fmb (Oracle Forms 12c) - report parameter form of SPSS8424.rdf
--               (the notice «إخطار بمضي المدة النظامية» to the owner of one BL moved on a transfer voyage / transfer
--               manifest, with its items)
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS) built from f345
--               page 8424 (SPSS8424) - report page: no search page, no DML
-- Author      : Claude Code
-- Created     : 2026-12-15
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS (items in navigation order)
--               -> BLOCK TOOLBAR (PRINT) -> PROGRAM UNITS (PRINT_SPSS8424_ARD).
-- Report      : SPSS8424.rdf is the ARD package SPSS8424_ARD (plsql/SPSS8424, standard 13-c,
--               scripts/gen_ard_spss_reports.py). REP.Run_Product becomes PRINT_SPSS8424_ARD, which returns the ardpdf
--               link; the page opens it in a new tab (standard 13-b). Report page buttons: PRINT, CLEAR, BACK only.
-- Decisions   : (review D1) KEY-F5 -> PU CHECK_VAL (SCREEN), KEY-F4 -> PU PRINT_CHECK_VAL (PRINTER): one page PRINT
--               that follows CHECK_VAL, member named PRINT_CHECK_VAL as the report pages.
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P8424_<ITEM> -> P_<ITEM>; application items keep their name
--               (P_CURR_PORT_CD). Inside SQL a parameter is qualified with its member name.
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no COMMIT / ROLLBACK; no V('...'); LOV values stay text.
-- Owner       : LIB_APX_USR; public synonym SPSS8424 + EXECUTE grants at the end of this file.
--               LIB_APX_USR needs direct grants: SELECT on SD_PORTS, VSSL_BLS, BL_OWNERS, VSSL_BL_ITEMS, VSSL_MFSTS,
--               VSSL_CNTNRS, SHPMTS_TRNFR_LETRS, SHPMTS_TRNFR_ITEMS, SHPMTS_TRNFR_MFSTS, SHIPS, SHPG_AGNTS, COUNTRIES,
--               FORIEGN_PORTS, PKG_TYPES, SC_PORT_SETTING; EXECUTE on FORMS_APX, HIJDATE_DB.
-- Status      : NOT COMPILED.
-- History     : 2026-12-15 Claude Code 001 Initial migration (report = new ARD package SPSS8424_ARD 001,
--                          ARD_URL / ARD_DSNAME from SC_PORT_SETTING 999 / 99, as SPSS8413)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8424 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8424';
   V_LAST_MODIFY_DT    VARCHAR2 (10) := '15-12-2026';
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
    --   Outside head office the hidden P_PORT_CD gets the user port (Forms: P_CURR_PORT_CD2, default 30 - review D2).
    -- APEX  : Process "WHEN-NEW-FORM-INSTANCE" (Before Header).
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_REPORT_NO        OUT VARCHAR2,
                                      P_PORT_CD          OUT VARCHAR2,
                                      P_CURR_PORT_NAME   OUT VARCHAR2,
                                      P_MODULE_ID        IN  VARCHAR2,
                                      P_CURR_PORT_CD     IN  VARCHAR2);

    -- Source: WHEN-NEW-FORM-INSTANCE: P_CURR_PORT_CD != 99 -> P_PORT_CD / P_PORT_NAME / P_LOV_PORT invisible
    -- APEX  : page-load DA "PORT HIDE" (server condition) of P8424_P_PORT_CD / P8424_P_PORT_NAME.
    FUNCTION PORT_IS_VISIBLE (P_CURR_PORT_CD IN VARCHAR2)
       RETURN BOOLEAN;

    -- =========================================================================
    -- BLOCK CALLING_PARAMETERS  (control block: report parameters)
    -- =========================================================================
    -- Source: VYG_NBR.KEY-LISTVAL / LOV_VYG_NBR -> LOV form LOV_SEA_TRNFR_VYGS -> :GLOBAL.VYG_NBR / VYG_DT.
    --         APEX: Popup LOV SPSS8424_TRANSFER_VOYAGES (LOV_APX.LOV_SEA_TRANSFER_VOYAGES), VYG_DT = Additional Output;
    --         no member.

    -- Source: P_PORT_CD.KEY-LISTVAL / P_LOV_PORT -> REP_LOV_SD_PORTS (:GLOBAL.PORT_CD / PORT_NAME);
    --         P_PORT_CD.WHEN-VALIDATE-ITEM: SELECT PORT_NAME INTO :P_PORT_NAME FROM SD_PORTS (ORA-01403 when unknown).
    --         The name is the Additional Output of the Popup LOV (rule 3j); this returns the check only:
    --         'رمز الجمرك غير صحيح' for an unknown port, NULL = OK.
    FUNCTION P_PORT_CD_VALIDATION (P_PORT_CD IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: P_VYG_MFST_NBR.KEY-LISTVAL / LOV_MFST_NBR -> LOV form LOV_SEA_TRNFR_MFSTS (P_VYG_NBR, P_VYG_DT,
    --         P_SRCE_PORT_CD) -> :GLOBAL.VYG_MFST_NBR / VYG_MFST_DT; LOV_MFST_NBR also selects VSSL_MFST_NBR /
    --         VSSL_MFST_DT from SHPMTS_TRNFR_MFSTS. APEX: Popup LOV SPSS8424_TRANSFER_MANIFESTS
    --         (LOV_APX.LOV_SEA_TRANSFER_MANIFESTS, version 050), the three values = Additional Outputs; no member.
    -- Source: LOV_BL_SEQ -> LOV form LOV_VSSL_BLS (P_MFST_TYPE 1, VSSL_MFST_NBR / VSSL_MFST_DT, port) -> :GLOBAL.BL_SEQ.
    --         APEX: Popup LOV SPSS8424_MANIFEST_BLS (LOV_APX.LOV_MANIFEST_BLS), typed value allowed; no member.

    -- Source: P_BL_SEQ.WHEN-VALIDATE-ITEM
    --   SELECT BO.OWNER_NBR, DECODE(OWNER_NAME, NULL, OWNER_ENG_NAME, OWNER_NAME), OWNER_ADRS
    --   INTO :OWNER_NBR, :OWNER_NAME, :OWNER_ADDRESS FROM BL_OWNERS BO, VSSL_BLS VB
    --   WHERE VB.PORT_CD = NVL(:P_PORT_CD, P_CURR_PORT_CD2) AND VB.MFST_TYPE = 1 AND VB.MFST_NBR = :VSSL_MFST_NBR
    --   AND VB.MFST_DT = :VSSL_MFST_DT AND VB.BL_SEQ = :P_BL_SEQ AND <owner join>; EXCEPTION WHEN OTHERS THEN NULL.
    -- APEX  : DA "P_BL_SEQ WHEN-VALIDATE-ITEM" (FOS, Items to Return the three owner items). Not found = empty.
    PROCEDURE P_BL_SEQ_VALIDATION (P_PORT_CD        IN  VARCHAR2,
                                   P_VSSL_MFST_NBR  IN  VARCHAR2,
                                   P_VSSL_MFST_DT   IN  VARCHAR2,
                                   P_BL_SEQ         IN  VARCHAR2,
                                   P_OWNER_NBR      OUT VARCHAR2,
                                   P_OWNER_NAME     OUT VARCHAR2,
                                   P_OWNER_ADDRESS  OUT VARCHAR2,
                                   P_CURR_PORT_CD   IN  VARCHAR2);

    -- =========================================================================
    -- BLOCK TOOLBAR  (PRINT -> page 0 button REPORT_PRINT)
    -- =========================================================================
    -- Source: PU CHECK_VAL (KEY-F5) / PRINT_CHECK_VAL (KEY-F4) - review D1:
    --   'أدخل رقم الرحلة' / 'أدخل تاريخ الرحلة' / 'أدخل رقم مانفيست القطار' / 'أدخل تاريخ مانفيست القطار' /
    --   ' يجب إدخال مسلسل البوليصة ' when empty; P_CURR_PORT_CD := NVL(:P_PORT_CD, :PARAMETER.P_CURR_PORT_CD2);
    --   SELECT COUNT(1) FROM DUAL WHERE EXISTS (voyage / transfer manifest / BL); 0 -> 'لا يوجد سجلات تحقق المطلوب';
    --   else REP.Run_Product(SPSS8424) with P_VYG_NBR, P_VYG_DT, P_VYG_MFST_NBR, P_VYG_MFST_DT, P_BL_SEQ,
    --   P_CURR_PORT_CD (user port), P_CURR_PORT_CD2 (source port), P_OWNER_ADDRESS, P_MODULE_NAME, P_REPORT_NO.
    --   The count here uses the joins of the report query (items, packages, foreign port ...) - review D3.
    -- APEX  : DA "REPORT_PRINT" (custom event of page 0): FOS, Items to Return P8424_REPORT_URL.
    PROCEDURE PRINT_CHECK_VAL (P_PORT_CD        IN  VARCHAR2,
                               P_VYG_NBR        IN  VARCHAR2,
                               P_VYG_DT         IN  VARCHAR2,
                               P_VYG_MFST_NBR   IN  VARCHAR2,
                               P_START_DT       IN  VARCHAR2,
                               P_BL_SEQ         IN  VARCHAR2,
                               P_OWNER_ADDRESS  IN  VARCHAR2,
                               P_REPORT_NO      IN  VARCHAR2,
                               P_HERO_TITLE     IN  VARCHAR2,
                               P_CURR_PORT_CD   IN  VARCHAR2,
                               P_REPORT_URL     OUT VARCHAR2);

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================
    -- Source: REP.Run_Product(REPORTS, :PARAMETER.P_REPORT_PATH || :PARAMETER.P_REPORT_FILE, ...)
    -- Returns the ardpdf link of SPSS8424_ARD.ARD_SPSS8424 (standard 13-c), parameters in the order of
    -- plsql/SPSS8424/SPSS8424_ARD_spec.sql: 1 P_CURR_PORT_CD (user port), 2 P_CURR_PORT_CD2 (source port), 3 P_VYG_NBR,
    -- 4 P_VYG_DT (YYYY-MM-MI), 5 P_VYG_MFST_NBR, 6 P_VYG_MFST_DT (YYYY-MM-MI), 7 P_BL_SEQ, 8 P_OWNER_ADDRESS,
    -- 9 P_MODULE_NAME, 10 P_REPORT_NO.
    -- ARD_URL / ARD_DSNAME: SC_PORT_SETTING (SYSOBJ_ID 999, PORT_CD 99); missing -> error message.
    -- Not sent: DESTYPE, PARAMFORM, PRINTJOB, MAXIMIZE, ORACLE_SHUTDOWN (Reports options).
    FUNCTION PRINT_SPSS8424_ARD (p_curr_port_cd   IN VARCHAR2,
                                 p_curr_port_cd2  IN VARCHAR2,
                                 p_vyg_nbr        IN VARCHAR2,
                                 p_vyg_dt         IN VARCHAR2,
                                 p_vyg_mfst_nbr   IN VARCHAR2,
                                 p_vyg_mfst_dt    IN VARCHAR2,
                                 p_bl_seq         IN VARCHAR2,
                                 p_owner_address  IN VARCHAR2,
                                 p_module_name    IN VARCHAR2,
                                 p_report_no      IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only)
    -- =========================================================================
    -- APEX-DA: [Source: P_LOV_PORT -> REP_LOV_SD_PORTS (:GLOBAL.PORT_CD / PORT_NAME)] -> Popup LOV P8424_P_PORT_CD.
    -- APEX-DA: [Source: OWNER_NBR.KEY-LISTVAL / WHEN-VALIDATE-ITEM = copies of P_PORT_CD triggers on a not-enabled
    --           item] -> not reachable, not converted (review D5).
    -- APEX-DA: [Source: KEY-PRINT = NULL; PU V_MFST_TYPE (item P_MFST_TYPE absent)] -> no member.
    -- APEX-DA: [Source: WHEN-WINDOW-ACTIVATED, PRE-FORM, LOAD_ZATCA_LOGOS, block ZATCA_LOGOS] -> f345 shell.

END SPSS8424;
/
SHOW ERRORS

-- -----------------------------------------------------------------------------
-- Synonym and grants (run as a user allowed to create public synonyms / grant on LIB_APX_USR)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PUBLIC SYNONYM SPSS8424 FOR LIB_APX_USR.SPSS8424;

GRANT EXECUTE ON LIB_APX_USR.SPSS8424 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8424 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8424 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS8424 TO CUSTOMS;
