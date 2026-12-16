-- =============================================================================
-- Package     : SPSS8963_ARD   (report SPSS8963.rdf "تقرير بأعداد الحاويات التي تم فحصها بجهاز الأشعة" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8963.xml (Oracle Reports, data source Q_1 distinct X-ray inspection days (VSSL_CNTNR_INSPCTS action 1) of the period + CF_1 count per day, CS_ALL)
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8963 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8963 through SPSS8963.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS8963/spss8963_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-16      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8963_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8963_ARD';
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
    --   P_PARAMETER1   P_CURR_PORT_CD     الجمرك لاسم الجمرك في رأس التقرير بس (99 = من غير اسم؛ مفيش فلتر جمرك في الـ RDF)
    --   P_PARAMETER2   START_DT           من تاريخ هجري 'YYYY-MM-MI' (TO_GREG في BeforeReport)
    --   P_PARAMETER3   END_DT             إلى تاريخ هجري 'YYYY-MM-MI' (TO_GREG + 1، بحد أقصى SYSDATE - 1)
    --   P_PARAMETER4   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER5   P_REPORT_NO        رقم التقرير
    -- Q_1 والـ formulas وBeforeReport زي الـ RDF بالحرف (الـ binds بقت parameters، HIJDATE -> HIJDATE_DB).
    -- الأيام اللي CF_1 = 0 مش بتتطبع (R_G_SAMA_REVSFormatTrigger). صف المجموع = CS_ALL.
    -- Q_1 والعد مالهمش فلتر جمرك: كل الجمارك بتتعد (spec D1).

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;
    FUNCTION CF_1Formula (P_ORD VARCHAR2) RETURN NUMBER;
    FUNCTION CF_2Formula (P_ORD VARCHAR2) RETURN VARCHAR2;
    FUNCTION CF_END_DTFormula (P_END_DT DATE) RETURN DATE;
    FUNCTION V_NAMEFormula (P_START_DT DATE, P_CF_END_DT DATE) RETURN VARCHAR2;

    FUNCTION ARD_SPSS8963 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8963_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8963_ARD FOR LIB_APX_USR.SPSS8963_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8963_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8963_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8963_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8963_ARD TO CUSTOMS;
