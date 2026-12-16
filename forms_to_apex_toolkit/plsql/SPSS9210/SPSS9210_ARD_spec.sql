-- =============================================================================
-- Package     : SPSS9210_ARD   (report SPSS9210.rdf "تقرير الحاويات اشتباه أشعة وتم معاينتها تحري وضبط" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS9210.xml (Oracle Reports, data source Q_1 suspected X-ray containers (action 1 result 2) also checked by live means (8) and investigation (7), declarations of the period)
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS9210 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 9210 through SPSS9210.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS9210/spss9210_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-16      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS9210_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS9210_ARD';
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
    -- Q_1 والـ formulas نسخة SPSS9206 بالحرف (الـ RDF نسخة منه).
    -- عنوان التقرير ثابت V_TIT زي الـ RDF (F_1 source V_TIT)، مش P_MODULE_NAME.
    -- الشاشة بتدخّل تاريخ ميلادي وبتبعته هجري (HIJDATE.TO_HIJRI) زي Forms.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;
    FUNCTION CF_MFST_TYPE_NAME (P_MFST_TYPE VARCHAR2) RETURN VARCHAR2;
    FUNCTION CF_DOGS_RSLT (P_CNTNR_MRK VARCHAR2, P_PORT_CD NUMBER, P_MFST_TYPE NUMBER, P_MFST_NBR NUMBER, P_MFST_DT DATE, P_CNTNR_SEQ NUMBER) RETURN VARCHAR2;
    FUNCTION CF_INSPCT_RSLT (P_CNTNR_MRK VARCHAR2, P_PORT_CD NUMBER, P_MFST_TYPE NUMBER, P_MFST_NBR NUMBER, P_MFST_DT DATE, P_CNTNR_SEQ NUMBER) RETURN VARCHAR2;
    FUNCTION CF_TAHARI_RSLT (P_CNTNR_MRK VARCHAR2, P_PORT_CD NUMBER, P_MFST_TYPE NUMBER, P_MFST_NBR NUMBER, P_MFST_DT DATE, P_CNTNR_SEQ NUMBER) RETURN VARCHAR2;
    FUNCTION CF_DOGS_RMRKS (P_CNTNR_MRK VARCHAR2, P_PORT_CD NUMBER, P_MFST_TYPE NUMBER, P_MFST_NBR NUMBER, P_MFST_DT DATE, P_CNTNR_SEQ NUMBER) RETURN VARCHAR2;

    FUNCTION ARD_SPSS9210 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS9210_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS9210_ARD FOR LIB_APX_USR.SPSS9210_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS9210_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS9210_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS9210_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS9210_ARD TO CUSTOMS;
