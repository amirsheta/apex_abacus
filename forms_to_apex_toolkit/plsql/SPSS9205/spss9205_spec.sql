-- =============================================================================
-- Package     : SPSS9205             (upper-case form name, no prefix - f345 standard)
-- Source form : SPSS9205.fmb (Oracle Forms 12c) - report parameter form of SPSS9205.rdf
--               (delivery orders SEA_DLVY_ORDERS_JN whose key was changed by a support letter, filtered by letter
--               port / title / number / date or period / user, manifest type / number / date and shipping agent /
--               DO number / DO date, new key or old key JN_OLDKEY)
-- Target      : Oracle APEX 21.2 / Oracle Database 12.1.0.2, application 203530 (SPSS) built from f345
--               page 9205 (SPSS9205) - report page: no search page, no DML
-- Author      : Claude Code
-- Created     : 2026-12-16
-- Version     : 001
-- Purpose     : Business logic of the form, organised like the form itself:
--               VERSION -> FORM LEVEL -> BLOCK CALLING_PARAMETERS (items in navigation order)
--               -> BLOCK TOOLBAR (PRINT) -> PROGRAM UNITS (PRINT_SPSS9205_ARD).
-- Report      : SPSS9205.rdf is the ARD package SPSS9205_ARD (plsql/SPSS9205, standard 13-c,
--               scripts/gen_ard_spss_reports.py). REP.Run_Product becomes PRINT_SPSS9205_ARD, which returns the ardpdf
--               link; the page opens it in a new tab (standard 13-b). Report page buttons: PRINT, CLEAR, BACK only.
-- Decisions   : CHECK_VAL (SCREEN) and PRINT_CHECK_VAL (PRINTER) are identical except DESTYPE: one member
--               PRINT_CHECK_VAL. P_ADD_WHERE (dynamic text MFST_TYPE / MFST_NBR / MFST_DT and the agent / DO /
--               DO date or JN_OLDKEY LIKE condition) becomes six ARD parameters with static SQL (no lexical text).
-- Parameters  : no I_ / IO_ / O_ prefix. Page item P9205_<ITEM> -> P_<ITEM>; application items keep their name
--               (P_CURR_PORT_CD). Inside SQL a parameter is qualified with its member name.
-- Rules       : every identifier <= 30 bytes (DB 12.1.0.2); no COMMIT / ROLLBACK; no V('...').
-- Owner       : LIB_APX_USR; public synonym SPSS9205 + EXECUTE grants at the end of this file.
--               LIB_APX_USR needs direct grants: SELECT on SD_PORTS, SC_USERS, VSSL_MFSTS, SHPG_AGNTS,
--               SEA_DLVY_ORDERS, SEA_DLVY_ORDERS_JN;
--               EXECUTE on FORMS_APX, SEA_SHPMT (CHK_AGNT_IS_ACTV).
-- Status      : NOT COMPILED.
-- History     : 2026-12-16 Claude Code 001 Initial migration (report = new ARD package SPSS9205_ARD 001)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS9205 AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS9205';
   V_LAST_MODIFY_DT    VARCHAR2 (10) := '16-12-2026';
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
    -- Source: WHEN-NEW-FORM-INSTANCE (business part): REPORT_NO = P_SYS_ID - P_REP_NO; P_CURR_PORT_CD != 99 ->
    --   P_CURR_PORT_NAME, :P_PORT_CD := P_CURR_PORT_CD, port items invisible; MFST_TYPE list from CG_REF_CODES
    --   (shared LOV LOV_MFST_TYPES). CALLING_PARAMETERS.WHEN-NEW-RECORD-INSTANCE: same :P_PORT_CD.
    -- APEX  : Process "WHEN-NEW-FORM-INSTANCE" (Before Header).
    PROCEDURE WHEN_NEW_FORM_INSTANCE (P_REPORT_NO        OUT VARCHAR2,
                                      P_PORT_CD          OUT VARCHAR2,
                                      P_CURR_PORT_NAME   OUT VARCHAR2,
                                      P_MODULE_ID        IN  VARCHAR2,
                                      P_CURR_PORT_CD     IN  VARCHAR2);

    -- Source: WHEN-NEW-FORM-INSTANCE: P_CURR_PORT_CD != 99 -> P_PORT_CD / P_PORT_NAME / P_LOV_PORT invisible
    -- APEX  : page-load DA "PORT HIDE" (server condition).
    FUNCTION PORT_IS_VISIBLE (P_CURR_PORT_CD IN VARCHAR2)
       RETURN BOOLEAN;

    -- =========================================================================
    -- BLOCK CALLING_PARAMETERS
    -- =========================================================================
    -- Source: P_PORT_CD / SUP_PORT_CD KEY-LISTVAL -> REP_LOV_SD_PORTS; SUPP_TITLE_CD -> LOV_SUPP_TITLES;
    --         WHEN-VALIDATE-ITEM name lookups -> Popup LOVs with Additional Outputs (rule 3j); no member.
    -- Source: USER_ID.WHEN-VALIDATE-ITEM
    --   SELECT USR_ANAME FROM SC_USERS WHERE PORT_CD = :P_PORT_CD AND USER_ID = :USER_ID; NO_DATA_FOUND ->
    --   DispArbMsg(1,80). Only the check is kept (name = Additional Output). NULL = valid.
    FUNCTION USER_ID_VALIDATION (P_PORT_CD        IN VARCHAR2,
                                 P_USER_ID        IN VARCHAR2,
                                 P_CURR_PORT_CD   IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: MFST_NBR.WHEN-VALIDATE-ITEM
    --   COUNT(*) FROM VSSL_MFSTS WHERE PORT_CD = :P_PORT_CD AND MFST_TYPE = :MFST_TYPE AND MFST_NBR = :MFST_NBR;
    --   0 -> DispArbMsg(18,710); 1 -> MFST_DT; several -> SHOW_MNFST_LOV. Here only the check (MFST_DT = Additional
    --   Output of the Popup LOV). NULL = valid.
    FUNCTION MANIFEST_VALIDATION (P_PORT_CD        IN VARCHAR2,
                                  P_MFST_TYPE      IN VARCHAR2,
                                  P_MFST_NBR       IN VARCHAR2,
                                  P_CURR_PORT_CD   IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: SHPG_AGNT_NBR.WHEN-VALIDATE-ITEM
    --   SEA_SHPMT.CHK_AGNT_IS_ACTV(:SHPG_AGNT_NBR, TXT, ERR) = 0 -> MESSAGE(TXT); SELECT AGNT_ARBC_NAME FROM SHPG_AGNTS
    --   (NO_DATA_FOUND -> stop without message). Here only the check (name = Additional Output). NULL = valid.
    FUNCTION AGENT_VALIDATION (P_SHPG_AGNT_NBR IN VARCHAR2)
       RETURN VARCHAR2;

    -- Source: DO_NBR.WHEN-VALIDATE-ITEM (only when DO_NBR and SHPG_AGNT_NBR are given)
    --   COUNT(DO_NBR) FROM SEA_DLVY_ORDERS WHERE PORT_CD = :P_PORT_CD AND DO_NBR AND SHPG_AGNT_NBR;
    --   0 -> DispArbMsg(18,171); 1 -> DO_ISS_DT; several -> CALL_DO_LOV. Here only the check (DO_ISS_DT = Additional
    --   Output of the Popup LOV, which is the list itself). NULL = valid.
    FUNCTION DO_NBR_VALIDATION (P_PORT_CD        IN VARCHAR2,
                                P_SHPG_AGNT_NBR  IN VARCHAR2,
                                P_DO_NBR         IN VARCHAR2,
                                P_CURR_PORT_CD   IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- BLOCK TOOLBAR  (PRINT -> page 0 button REPORT_PRINT)
    -- =========================================================================
    -- Source: PU CHECK_VAL / PRINT_CHECK_VAL:
    --   LETTER_DT with START_DT or END_DT -> 'يجب إدخال تاريخ الخطاب أو الفترة وليس كليهما';
    --   END_DT < START_DT -> 'تاريخ النهاية يجب أن يكون أكبر من تاريخ البداية';
    --   V_COUNT (SEA_DLVY_ORDERS_JN with the CHECK_VAL filters) = 0 -> 'لا يوجد سجلات تحقق المطلوب';
    --   REP.Run_Product(SPSS9205) with P_CURR_PORT_CD (:P_PORT_CD), START_DT, END_DT, P_SUP_PORT_CD,
    --   P_SUPP_TITLE_CD, P_LETTER_NBR, P_LETTER_DT, P_USER_ID, P_ADD_WHERE (MFST_TYPE / NBR / DT, agent / DO / DO date or JN_OLDKEY), P_REPORT_NO.
    -- APEX  : DA "REPORT_PRINT" (custom event of page 0): FOS, Items to Return P9205_REPORT_URL.
    PROCEDURE PRINT_CHECK_VAL (P_PORT_CD        IN  VARCHAR2,
                               P_START_DT       IN  VARCHAR2,
                               P_END_DT         IN  VARCHAR2,
                               P_SUP_PORT_CD    IN  VARCHAR2,
                               P_SUPP_TITLE_CD  IN  VARCHAR2,
                               P_LETTER_NBR     IN  VARCHAR2,
                               P_LETTER_DT      IN  VARCHAR2,
                               P_USER_ID        IN  VARCHAR2,
                               P_MFST_TYPE      IN  VARCHAR2,
                               P_MFST_NBR       IN  VARCHAR2,
                               P_MFST_DT        IN  VARCHAR2,
                               P_SHPG_AGNT_NBR  IN  VARCHAR2,
                               P_DO_NBR         IN  VARCHAR2,
                               P_DO_ISS_DT      IN  VARCHAR2,
                               P_REPORT_NO      IN  VARCHAR2,
                               P_HERO_TITLE     IN  VARCHAR2,
                               P_CURR_PORT_CD   IN  VARCHAR2,
                               P_REPORT_URL     OUT VARCHAR2);

    -- =========================================================================
    -- PROGRAM UNITS
    -- =========================================================================
    -- Source: REP.Run_Product - ardpdf link of SPSS9205_ARD.ARD_SPSS9205 (standard 13-c), parameters in the order
    -- of SPSS9205_ARD_spec.sql: 1 P_CURR_PORT_CD, 2 START_DT, 3 END_DT, 4 P_SUP_PORT_CD, 5 P_SUPP_TITLE_CD,
    -- 6 P_LETTER_NBR, 7 P_LETTER_DT, 8 P_USER_ID, 9 MFST_TYPE, 10 MFST_NBR, 11 MFST_DT (dates YYYY-MM-MI),
    -- 12 SHPG_AGNT_NBR, 13 DO_NBR, 14 DO_ISS_DT (YYYY-MM-MI), 15 P_MODULE_NAME, 16 P_REPORT_NO. ARD_URL / ARD_DSNAME: SC_PORT_SETTING (SYSOBJ_ID 999, PORT_CD 99).
    FUNCTION PRINT_SPSS9205_ARD (p_curr_port_cd   IN VARCHAR2,
                                 p_start_dt       IN VARCHAR2,
                                 p_end_dt         IN VARCHAR2,
                                 p_sup_port_cd    IN VARCHAR2,
                                 p_supp_title_cd  IN VARCHAR2,
                                 p_letter_nbr     IN VARCHAR2,
                                 p_letter_dt      IN VARCHAR2,
                                 p_user_id        IN VARCHAR2,
                                 p_mfst_type      IN VARCHAR2,
                                 p_mfst_nbr       IN VARCHAR2,
                                 p_mfst_dt        IN VARCHAR2,
                                 p_shpg_agnt_nbr  IN VARCHAR2,
                                 p_do_nbr         IN VARCHAR2,
                                 p_do_iss_dt      IN VARCHAR2,
                                 p_module_name    IN VARCHAR2,
                                 p_report_no      IN VARCHAR2)
       RETURN VARCHAR2;

    -- =========================================================================
    -- UI LOGIC FOR APEX DYNAMIC ACTIONS (comments only)
    -- =========================================================================
    -- APEX-DA: [Source: P_LOV_PORT, SUPP_PORT_CD_LOV, P_LOV_SUPP_TITLES, BUT1, MFST_LOV_BUT,
    --          SHPG_AGNT_NBR2, DO_LOV_BUT] -> Popup LOV buttons.
    -- APEX-DA: [Source: START_DT / END_DT / MFST_DT / DO_ISS_DT KEY-LISTVAL / KEY-F4 intrface.Disp_Calendar] -> Hijri items.
    -- APEX-DA: [Source: WHEN-WINDOW-ACTIVATED, PRE-FORM, block ZATCA_LOGOS] -> f345 shell.

END SPSS9205;
/
SHOW ERRORS

CREATE OR REPLACE PUBLIC SYNONYM SPSS9205 FOR LIB_APX_USR.SPSS9205;

GRANT EXECUTE ON LIB_APX_USR.SPSS9205 TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS9205 TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS9205 TO SECURITY_PROD;

-- CUSTOMS = parsing schema of the APEX application (APEX needs a direct grant, not a role)
GRANT EXECUTE ON LIB_APX_USR.SPSS9205 TO CUSTOMS;
