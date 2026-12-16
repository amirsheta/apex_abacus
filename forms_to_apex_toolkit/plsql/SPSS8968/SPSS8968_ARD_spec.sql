-- =============================================================================
-- Package     : SPSS8968_ARD   (report SPSS8968.rdf "الحاويات المختارة للفحص بالأشعة" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8968.xml (Oracle Reports, data source Q_1 declared containers re-inspected by the X-ray (action 1, result 4, reason 2, last action) in the period)
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8968 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8968 through SPSS8968.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS8968/spss8968_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-16      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8968_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8968_ARD';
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
    -- معاملات التقرير بنفس أسماء الـ RDF
    --   P_PARAMETER1   P_CURR_PORT_CD     الجمرك (فلتر Vci.Port_Cd + اسم الجمرك في رأس التقرير)
    --   P_PARAMETER2   P_MFST_NBR         رقم المانفيست (اختياري)
    --   P_PARAMETER3   P_FROM_INSPCT_DATE من تاريخ فحص هجري 'YYYY-MM-MI'
    --   P_PARAMETER4   P_TO_INSPCT_DATE   إلى تاريخ فحص هجري 'YYYY-MM-MI'
    --   P_PARAMETER5   P_WS_ID            محطة العمل: محطات نفس مبنى جهاز الأشعة
    --   P_PARAMETER6   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER7   P_REPORT_NO        رقم التقرير
    -- Q_1 والـ formulas زي الـ RDF بالحرف (الـ binds بقت variables / parameters).
    -- سطر المعاملات (رقم المانفيست، من / إلى تاريخ فحص) فوق الجدول زي الـ RDF.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;
    FUNCTION CF_LAST_INSPCT_DTFormula (P_CURR_PORT_CD VARCHAR2, P_MFST_TYPE NUMBER, P_MFST_NBR NUMBER, P_MFST_DT DATE, P_CNTNR_SEQ NUMBER) RETURN DATE;
    FUNCTION CF_DCLTN_DTFormula (P_CURR_PORT_CD VARCHAR2, P_DCLTN_ISN NUMBER) RETURN DATE;
    FUNCTION CF_BL_NBRFormula (P_MFST_PORT_CD NUMBER, P_MFST_TYPE NUMBER, P_MFST_NBR NUMBER, P_MFST_DT DATE, P_BL_SEQ NUMBER) RETURN NUMBER;

    FUNCTION ARD_SPSS8968 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER7   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8968_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8968_ARD FOR LIB_APX_USR.SPSS8968_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8968_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8968_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8968_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8968_ARD TO CUSTOMS;
