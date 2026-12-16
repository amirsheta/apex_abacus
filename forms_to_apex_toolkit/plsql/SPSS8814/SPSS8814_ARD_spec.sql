-- =============================================================================
-- Package     : SPSS8814_ARD   (report SPSS8814.rdf "إحصائية بالمعاملات والبضائع المفسوحة" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8814.xml (Oracle Reports, data source Q_2 gate x clearance day -> linked Q_3 (container count) / Q_1 (weight) + CF_gate_name + CS_1 / CS_3 totals)
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8814 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8814 through SPSS8814.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS8814/spss8814_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-16      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8814_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8814_ARD';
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
    --   P_PARAMETER1   P_PORT_CD          الجمرك (PORT في الشاشة؛ جمرك المستخدم لو مش 99)
    --   P_PARAMETER2   START_DT           من تاريخ هجري 'YYYY-MM-MI' (CLRNC_DT متخزن هجري، المقارنة DATE زي الـ RDF)
    --   P_PARAMETER3   END_DT             حتى تاريخ هجري 'YYYY-MM-MI'
    --   P_PARAMETER4   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER5   P_REPORT_NO        رقم التقرير
    -- Q_2 / Q_3 / Q_1 زي الـ RDF بالحرف، والـ binds بقت متغيرات (:CLRNC_DT0 = يوم الصف، :P_PORT_CD = الجمرك).
    -- الـ links (GATE_NBR + CLRNC_DT) بقت WHERE على نتيجة كل كويري؛ عدد الحاويات الفاضي = 0 (valueIfNull)، الوزن الفاضي فاضي.
    -- R_1: البوابة الفاضية (GATE_NBR NULL) مش بتتطبع. CF_gate_name من CUSTOMS.PORT_GATES (NULL لو خطأ).
    -- BETWEEN على DATE زي الـ RDF. P_DCLTN_TYPE مش مستعمل. BeforeReport مش لازم.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;

    FUNCTION ARD_SPSS8814 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8814_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8814_ARD FOR LIB_APX_USR.SPSS8814_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8814_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8814_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8814_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8814_ARD TO CUSTOMS;
