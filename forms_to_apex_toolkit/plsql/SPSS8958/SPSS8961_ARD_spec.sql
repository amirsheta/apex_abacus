-- =============================================================================
-- Package     : SPSS8961_ARD   (report SPSS8961.rdf "تقرير أحصائى بالحاويات المختارة للفحص بالأشعة ولم يتم فحصها" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8961.xml (Oracle Reports, data source Q_1 (import branch through the DO) grouped by declaration: one row of CF_* counts per declaration + report sums)
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8961 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8958 through SPSS8958.PRINT_CHECK_VAL, REPORT_TYPE 2 (ardpdf link; plsql/SPSS8958/spss8958_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-16      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8961_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8961_ARD';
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
    --   P_PARAMETER1   P_CURR_PORT_CD     الجمرك (الفورم بيبعت :P_PORT_CD) - اسم الجمرك وفلتر عدادات البيان
    --   P_PARAMETER2   START_DT           من تاريخ اختيار هجري 'YYYY-MM-MI'
    --   P_PARAMETER3   END_DT             إلى تاريخ اختيار هجري 'YYYY-MM-MI'
    --   P_PARAMETER4   P_DCLTN_ISN        الرقم المبدئي للبيان (فاضي = الكل)
    --   P_PARAMETER5   P_LIC_TYPE         نوع رخصة المخلص (فاضي = الكل)
    --   P_PARAMETER6   P_LIC_NBR          رقم الرخصة (فاضي = الكل)
    --   P_PARAMETER7   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER8   P_REPORT_NO        رقم التقرير
    -- Q_1 زي الـ RDF (الكود المتعلق كـ comment اتشال)؛ &P_WHERE (BeforePForm) بقى شروط binds بنفس المعنى.
    -- الـ RDF ده مفيهوش P_DCLTN_TYPE ولا فرع الصادر: الفورم بيبعت P_DCLTN_TYPE بس مش parameter هنا (spec D4).
    -- صف لكل مجموعة G_USER_ID (البيان + وصف البضاعة زي الـ RDF)؛ م = CS_DCLTN_COUNT بيتعد من أول التقرير.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;
    FUNCTION CF_CHOOSEN_CNTNRSFormula (P_DCLTN_PORT_CD NUMBER, P_DCLTN_ISN NUMBER) RETURN NUMBER;
    FUNCTION CF_CHOOSEN_CNFormula (P_P_CURR_PORT_CD NUMBER, P_DCLTN_ISN NUMBER) RETURN NUMBER;
    FUNCTION CF_UNLD_CNTRSFormula (P_P_CURR_PORT_CD NUMBER, P_DCLTN_ISN NUMBER) RETURN NUMBER;
    FUNCTION CF_CHOOSEN_DOORFormula (P_P_CURR_PORT_CD NUMBER, P_DCLTN_ISN NUMBER) RETURN NUMBER;
    FUNCTION CF_CHOOSEN_MANUL_XRAYFormula (P_P_CURR_PORT_CD NUMBER, P_DCLTN_ISN NUMBER) RETURN NUMBER;
    FUNCTION CF_2Formula (P_P_CURR_PORT_CD NUMBER, P_DCLTN_ISN NUMBER) RETURN NUMBER;

    FUNCTION ARD_SPSS8961 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER7   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER8   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8961_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8961_ARD FOR LIB_APX_USR.SPSS8961_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8961_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8961_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8961_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8961_ARD TO CUSTOMS;
