-- =============================================================================
-- Package     : SPSS8650_ARD   (report SPSS8650.rdf "تقرير تعهدات إعفاء رسوم أرضية المسافنة" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8650.xml (Oracle Reports, data source CG$Q (SHPG_AGNTS, LOAD_PERMITS, TRNSHP_STRG_WVRS, BL_STRG_FEES) + &P_ADD_WHERE + V_TIT)
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8650 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8650 through SPSS8650.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS8650/spss8650_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-15      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8650_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8650_ARD';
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
    --   P_PARAMETER1   P_CURR_PORT_CD     الجمرك (الفورم بيبعته باسم 'P_CURR_PORT_CD ' بمسافة)
    --   P_PARAMETER2   START_DT           من تاريخ تصريح 'YYYY-MM-MI' (اختياري)
    --   P_PARAMETER3   END_DT             إلى تاريخ تصريح 'YYYY-MM-MI' (اختياري)
    --   P_PARAMETER4   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER5   P_REPORT_NO        رقم التقرير
    -- الـ FROM / الربط زي الـ RDF بالحرف؛ LP.PORT_CD = الجمرك و TSW.WVR_STA_CD = 1 كانوا comment في الـ RDF ومطبقين هنا زي عدّ CHECK_VAL (spec D4).
    -- الفترة: الـ RDF عنده TSW.PERMIT_DT BETWEEN START_DT AND END_DT (أو الاتنين فاضيين) + P_ADD_WHERE على LP.PERMIT_DT باليوم؛ هنا كل طرف لوحده باليوم (تاريخ واحد كان بيرجع صفر سطور في الـ RDF - spec D5).
    -- V_TIT = الفترة تحت العنوان. CF_* (return 1) و CG$SuppressFrame مالهمش أثر. BeforeReport (ALTER SESSION) مش لازم.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;

    FUNCTION ARD_SPSS8650 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8650_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8650_ARD FOR LIB_APX_USR.SPSS8650_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8650_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8650_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8650_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8650_ARD TO CUSTOMS;
