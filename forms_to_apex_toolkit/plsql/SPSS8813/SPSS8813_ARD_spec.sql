-- =============================================================================
-- Package     : SPSS8813_ARD   (report SPSS8813.rdf "إحصائية بالمعاملات المفسوحة" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8813.xml (Oracle Reports, data source Q_2 clearance days -> linked Q_3 (containers) / Q_4 (typical containers) / Q_5 (BLs) / Q_7 (cars) / Q_8 + CF_1 (packages, weight in tons) per day + CS_1..CS_6 totals)
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8813 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8813 through SPSS8813.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS8813/spss8813_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-16      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8813_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8813_ARD';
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
    --   P_PARAMETER1   P_CURR_PORT_CD     الجمرك (PORT في الشاشة؛ جمرك المستخدم لو مش 99)
    --   P_PARAMETER2   START_DT           من تاريخ هجري 'YYYY-MM-MI' (CLRNC_DT متخزن هجري، المقارنة DATE زي الـ RDF)
    --   P_PARAMETER3   END_DT             حتى تاريخ هجري 'YYYY-MM-MI'
    --   P_PARAMETER4   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER5   P_REPORT_NO        رقم التقرير
    -- Q_2 / Q_3 / Q_4 / Q_5 / Q_7 زي الـ RDF بالحرف، والـ binds بقت متغيرات (:CLRNC_DT0 = يوم الصف).
    -- الـ link (CLRNC_DTnn = CLRNC_DT0) بقى WHERE على نتيجة كل كويري، والفاضي = 0 (valueIfNull).
    -- CF_1 بالحرف: الطرود SUM_ISN44 والوزن بالطن SUM_ISN66 (لو جزء منه NULL النتيجة NULL وبتطبع 0 زي الـ RDF - spec D5).
    -- BETWEEN على DATE زي الـ RDF (spec D4). P_DCLTN_TYPE مش مستعمل. BeforeReport مش لازم.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;

    FUNCTION ARD_SPSS8813 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8813_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8813_ARD FOR LIB_APX_USR.SPSS8813_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8813_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8813_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8813_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8813_ARD TO CUSTOMS;
