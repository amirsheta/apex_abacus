-- =============================================================================
-- Package     : SPSS8812_ARD   (report SPSS8812.rdf "إحصائية بالمعاملات المفسوحة" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8812.xml (Oracle Reports, data source CG$Q_DCLTN_GATE_TRAN (gate clearances UNION paid collection orders, COUNT DISTINCT DCLTN_ISN per day and category, UNION zero rows) -> matrix X_G_Cross (day x category) + CS_SUM_ISN)
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8812 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8812 through SPSS8812.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS8812/spss8812_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-16      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8812_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8812_ARD';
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
    --   P_PARAMETER2   START_DT           من تاريخ هجري 'YYYY-MM-MI' (CLRNC_DT / COLL_DT متخزنين هجري، المقارنة DATE زي الـ RDF)
    --   P_PARAMETER3   END_DT             حتى تاريخ هجري 'YYYY-MM-MI'
    --   P_PARAMETER4   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER5   P_REPORT_NO        رقم التقرير
    -- الكويري زي CG$Q_DCLTN_GATE_TRAN بالحرف، والـ binds بقت متغيرات. P_DCLTN_TYPE (دايماً 0) مش مستعمل في الـ RDF، اتشال.
    -- الـ matrix: الأعمدة = الفئات الموجودة في النتيجة مرتبة بالاسم (G_TYPE_NAME)، الصفوف = الأيام تصاعدي، الخانة
    -- الفاضية فاضية زي الـ matrix. صف الـمـجـمـــــوع = CS_SUM_ISN لكل فئة.
    -- BETWEEN على DATE زي الـ RDF (لو CLRNC_DT فيه وقت، آخر يوم بيتقطع عند 00:00 - spec D4).
    -- CF_date / MODULE_NAME / PORT_NAME من الـ RDF. BeforeReport (ALTER SESSION) مش لازم.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;

    FUNCTION ARD_SPSS8812 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8812_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8812_ARD FOR LIB_APX_USR.SPSS8812_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8812_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8812_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8812_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8812_ARD TO CUSTOMS;
