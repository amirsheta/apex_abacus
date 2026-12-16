-- =============================================================================
-- Package     : SPSS8951_ARD   (report SPSS8951.rdf "تقرير بجميع الحاويات التي تم فحصها بجهاز الأشعة" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8951.xml (Oracle Reports, data source Q_1 detail (P_REP_SELECT 1, 3 UNION branches) / Q_2 count per inspection day (P_REP_SELECT 2) + formulas)
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8951 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8951 through SPSS8951.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS8951/spss8951_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-16      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8951_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8951_ARD';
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
    --   P_PARAMETER5   P_REP_SELECT       1 تفصيلي / 2 إحصائي
    --   P_PARAMETER6   P_IMPR_NBR         رقم المستورد (فاضي = الكل)
    --   P_PARAMETER7   P_LIC_TYPE         نوع رخصة المخلص (فاضي = الكل)
    --   P_PARAMETER8   P_LIC_NBR          رقم الرخصة (فاضي = الكل)
    --   P_PARAMETER9   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER10  P_REPORT_NO        رقم التقرير
    -- Q_1 و Q_2 زي الـ RDF بالحرف (الـ binds بقت متغيرات)، شاملة أوامر التسليم من غير بيان (SDO.DCLTN_ISN IS NULL).
    -- الفرع التالت في Q_2 مكتوب :P_REP_SELECT = 1 في الـ RDF فمش بيشتغل في الإحصائي (اتساب زي ما هو - D5).
    -- M_CG$G_MAS_G_GRPFR يظهر للتفصيلي بس و M_1 للإحصائي بس (format triggers). CS_COUNT = م، CS_ALL = الإجمالي.
    -- B_5 / F_4 اسم المستورد لو فيه مستورد، B_6 / F_6 اسم المخلص لو فيه نوع ورقم رخصة. BeforeReport مش لازم.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;
    FUNCTION V_INSPCT_RESULTSFormula (P_INSPCT_RESULT_CD NUMBER) RETURN VARCHAR2;
    FUNCTION CF_DCLTN_TYPE_DESCFormula (P_DCLTN_TYPE_CD NUMBER) RETURN VARCHAR2;
    FUNCTION CF_IMPR_BRKRFormula (P_IMPR_NBR VARCHAR2) RETURN VARCHAR2;
    FUNCTION CF_BRKRFormula (P_LIC_TYPE VARCHAR2, P_LIC_NBR VARCHAR2) RETURN VARCHAR2;

    FUNCTION ARD_SPSS8951 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER7   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER8   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER9   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER10  IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8951_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8951_ARD FOR LIB_APX_USR.SPSS8951_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8951_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8951_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8951_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8951_ARD TO CUSTOMS;
