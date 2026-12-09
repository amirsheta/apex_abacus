-- =============================================================================
-- Package     : SPSS8809_ARD   (report SPSS8809.rdf "إحصائية بالمعاملات المفسوحة" as an ARD report)
-- Source      : forms/SPSS/reports/spss8809.xml (Oracle Reports, data source Q_CLRNCE_DT (ACTIVITY_TRANSACTIONS) + Q_IMP_CNTNRS / Q_IMP_WOUT_CNTNRS / Q_IMP_CARS / Q_IMP_LIVESTOCK)
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8809 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8809 through SPSS8809.PRINT_SPSS8809_ARD (ardpdf link; plsql/SPSS8809/spss8809_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-06      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8809_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8809_ARD';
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
    -- معاملات التقرير بنفس أسماء الـ RDF
    --   P_PARAMETER1   P_CURR_PORT_CD     الجمرك (PORT في الشاشة؛ جمرك المستخدم لو مش 99)
    --   P_PARAMETER2   START_DT           من تاريخ هجري 'YYYY-MM-MI' (التحويل للميلادي هنا، زي HIJDATE.TO_greg في CHECK_VAL)
    --   P_PARAMETER3   END_DT             حتى تاريخ هجري 'YYYY-MM-MI' (ميلادي + 1 هنا، زي E_DT := E_DT + 1 في CHECK_VAL)
    --   P_PARAMETER4   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER5   P_REPORT_NO        رقم التقرير
    -- الفورم كان بيحوّل التاريخين لميلادي ويبعتهم DD-MM-YYYY؛ هنا بيوصلوا هجري YYYY-MM-MI زي باقي التقارير والتحويل
    -- جوه الباكدج (نفس الكود: TO_GREG، والنهاية + 1). P_DCLTN_TYPE (دايماً 0) مش مستعمل في الـ RDF، اتشال.
    -- الـ links بين Q_CLRNCE_DT والكويريز الأربعة (sqlClause where) بقت شرط اليوم جوه كل كويري، والـ summaries
    -- اللي reset بتاعها G_CLRNC_DT5 بقت SUM على صفوف اليوم (valueIfNull 0 -> NVL).
    -- CS_CAR_WT_SUM في الـ RDF reset = report (مجموع تراكمي مش يومي) واتساب زي ما هو - SUGGESTION في spec D3.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;
    FUNCTION CF_ACTV_DT_HFormula (ACTVY_DATE_G DATE) RETURN DATE;
    FUNCTION CF_TYPICAL_CNTNR_CNTFormula (P_CURR_PORT_CD VARCHAR2, ACTVY_DATE_G DATE) RETURN NUMBER;
    FUNCTION CF_1Formula (CS_WCNTR_DCLTN_COUNT NUMBER, CS_LS_DCLTN_COUNT NUMBER) RETURN NUMBER;
    FUNCTION CF_1FORMULA0007 (CS_WCNTR_QTY_SUM NUMBER, CS_LS_QTY_SUM NUMBER) RETURN NUMBER;
    FUNCTION CF_WT_WCNTNR_LSFormula (CS_WCNTR_WT_SUM NUMBER, CS_LS_WT_SUM NUMBER) RETURN NUMBER;
    FUNCTION CF_DCLTN_COUNT_PER_DAYFormula (CS_LS_DCLTN_COUNT NUMBER, CS_CAR_DCLTN_COUNT NUMBER,
                                            CF_WODCLTN_LS NUMBER, CS_CNTNR_DCLTN_COUNT NUMBER) RETURN NUMBER;
    FUNCTION CF_1FORMULA0008 (CS_LS_WT_SUM NUMBER, CS_CAR_WT_SUM NUMBER, CF_WT_WCNTNR_LS NUMBER,
                              CS_CNTNR_WT_SUM NUMBER) RETURN NUMBER;
    FUNCTION CF_dateFormula (START_DT DATE, END_DT DATE) RETURN VARCHAR2;

    FUNCTION ARD_SPSS8809 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8809_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8809_ARD FOR LIB_APX_USR.SPSS8809_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8809_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8809_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8809_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8809_ARD TO CUSTOMS;
