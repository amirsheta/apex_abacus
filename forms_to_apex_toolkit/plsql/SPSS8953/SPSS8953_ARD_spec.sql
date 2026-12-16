-- =============================================================================
-- Package     : SPSS8953_ARD   (report SPSS8953.rdf "تقرير بجميع الحاويات التي تم فحصها بالأشعة بواسطة معاين محدد" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8953.xml (Oracle Reports, data source Q_1 (import branch through the DO / export branch through the BL) grouped by inspector + formulas)
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8953 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8953 through SPSS8953.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS8953/spss8953_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-16      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8953_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8953_ARD';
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
    --   P_PARAMETER1   P_MFST_PORT_CD     جمرك الفحص (34 بيتحول 30 زي CHECK_VAL)
    --   P_PARAMETER2   P_CURR_PORT_CD     الجمرك لاسم الجمرك في رأس التقرير
    --   P_PARAMETER3   START_DT           من تاريخ فحص هجري 'YYYY-MM-MI'
    --   P_PARAMETER4   END_DT             إلى تاريخ فحص هجري 'YYYY-MM-MI'
    --   P_PARAMETER5   P_USER_ID          رمز المعاين (المشغل)
    --   P_PARAMETER6   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER7   P_REPORT_NO        رقم التقرير
    -- Q_1 زي الـ RDF بالحرف (الـ binds بقت متغيرات) ومترتب بالمشغل ثم تاريخ ووقت الفحص علشان الـ break G_USER_ID.
    -- CS_SEQ (م) عدّاد على مستوى التقرير كله (reset=report) زي الـ RDF.
    -- CF_IMPR / CF_DCLTN_TYPE_DESC / V_INSPCT_RESULTS formulas زي الـ RDF. BeforeReport (NLS_DATE_FORMAT) مش لازم.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;
    FUNCTION V_INSPCT_RESULTSFormula (P_INSPCT_RESULT_CD NUMBER) RETURN VARCHAR2;
    FUNCTION CF_DCLTN_TYPE_DESCFormula (P_DCLTN_TYPE_CD NUMBER) RETURN VARCHAR2;
    FUNCTION CF_IMPRFormula (P_DEC_IMPR_NAME VARCHAR2, P_DO_IMPR_NAME VARCHAR2, P_OWNER_NAME VARCHAR2,
                             P_OWNER_ENG_NAME VARCHAR2) RETURN VARCHAR2;

    FUNCTION ARD_SPSS8953 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER7   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8953_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8953_ARD FOR LIB_APX_USR.SPSS8953_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8953_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8953_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8953_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8953_ARD TO CUSTOMS;
