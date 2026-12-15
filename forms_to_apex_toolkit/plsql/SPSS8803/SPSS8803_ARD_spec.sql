-- =============================================================================
-- Package     : SPSS8803_ARD   (report SPSS8803.rdf "إحصائية بالمعاملات المفسوحة" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8803.xml (Oracle Reports, data source Q_CLRNCE_DT + Q_CNTNRS / Q_TYPICAL_CNTNRS / Q_2 / Q_IMP_CARS / Q_1 + CF_WT / CF_TOT_WT + CS_* + CF_date + PORT_NAME)
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8803 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8803 through SPSS8803.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS8803/spss8803_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-15      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8803_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8803_ARD';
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
    -- معاملات التقرير بنفس أسماء الـ RDF
    --   P_PARAMETER1   P_CURR_PORT_CD     الجمرك (:PORT في الفورم)
    --   P_PARAMETER2   START_DT           من تاريخ وصول 'YYYY-MM-MI' (إجباري)
    --   P_PARAMETER3   END_DT             إلى تاريخ وصول 'YYYY-MM-MI' (إجباري)
    --   P_PARAMETER4   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER5   P_REPORT_NO        رقم التقرير
    --   P_PARAMETER6   P_MFST_TYPE        نوع المانفيست 1..5
    -- الكويريز Q_CLRNCE_DT / Q_CNTNRS / Q_TYPICAL_CNTNRS / Q_2 / Q_IMP_CARS / Q_1 والـ CF_WT / CF_TOT_WT زي الـ RDF (الجمرك DECODE 34 -> 30 زي ما هو).
    -- CF_WT و CF_TOT_WT في الـ RDF ثابتين على MFST_TYPE = 1 مش P_MFST_TYPE (spec D3) - متنقلين زي ما هم.
    -- الفترة: BETWEEN START_DT AND END_DT في الـ RDF؛ هنا لآخر ثانية في يوم النهاية (spec D4).

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;

    FUNCTION ARD_SPSS8803 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8803_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8803_ARD FOR LIB_APX_USR.SPSS8803_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8803_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8803_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8803_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8803_ARD TO CUSTOMS;
