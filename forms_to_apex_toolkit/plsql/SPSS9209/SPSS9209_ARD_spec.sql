-- =============================================================================
-- Package     : SPSS9209_ARD   (report SPSS9209.rdf "تقرير الحاويات اشتباه أشعة وتم معاينتها وسائل حية" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS9209.xml (Oracle Reports, data source Q_1 suspected X-ray containers (action 1 result 2) also investigated (action 7), declarations of the period)
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS9209 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 9209 through SPSS9209.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS9209/spss9209_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-16      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS9209_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS9209_ARD';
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
    --   P_PARAMETER1   P_CURR_PORT_CD     الجمرك (فلتر SDO.port_cd + اسم الجمرك في رأس التقرير)
    --   P_PARAMETER2   P_START_DT         من تاريخ هجري 'YYYY-MM-MI' (تاريخ البيان؛ الصفحة بتحوّل الميلادي)
    --   P_PARAMETER3   P_END_DT           إلى تاريخ هجري 'YYYY-MM-MI' (تاريخ البيان)
    --   P_PARAMETER4   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER5   P_REPORT_NO        رقم التقرير
    -- Q_1 والـ formulas زي الـ RDF بالحرف (الـ binds بقت variables / parameters).
    -- الشاشة بتدخّل تاريخ ميلادي وبتبعته هجري (HIJDATE.TO_HIJRI) زي Forms.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;
    FUNCTION CF_MFST_TYPE_NAME (P_MFST_TYPE VARCHAR2) RETURN VARCHAR2;
    FUNCTION CF_DOGS_RSLT (P_CNTNR_MRK VARCHAR2, P_PORT_CD NUMBER, P_MFST_TYPE NUMBER, P_MFST_NBR NUMBER, P_MFST_DT DATE, P_CNTNR_SEQ NUMBER) RETURN VARCHAR2;
    FUNCTION CF_DOGS_RMRKS (P_CNTNR_MRK VARCHAR2, P_PORT_CD NUMBER, P_MFST_TYPE NUMBER, P_MFST_NBR NUMBER, P_MFST_DT DATE, P_CNTNR_SEQ NUMBER) RETURN VARCHAR2;
    FUNCTION CF_DOGS_DATE (P_CNTNR_MRK VARCHAR2, P_PORT_CD NUMBER, P_MFST_TYPE NUMBER, P_MFST_NBR NUMBER, P_MFST_DT DATE, P_CNTNR_SEQ NUMBER) RETURN DATE;

    FUNCTION ARD_SPSS9209 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS9209_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS9209_ARD FOR LIB_APX_USR.SPSS9209_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS9209_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS9209_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS9209_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS9209_ARD TO CUSTOMS;
