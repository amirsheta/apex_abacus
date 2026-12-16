-- =============================================================================
-- Package     : SPSS8952_ARD   (report SPSS8952.rdf "تقرير بنتائج فحص الأشعة لجميع حاويات بيان استيراد" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8952.xml (Oracle Reports, data source Q_1 (import branch through the DO / export branch through the BL) grouped by declaration + formulas)
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8952 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8952 through SPSS8952.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS8952/spss8952_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-16      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8952_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8952_ARD';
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
    --   P_PARAMETER5   P_DCLTN_ISN        الرقم المبدئي للبيان (فاضي = كل البيانات في الفترة)
    --   P_PARAMETER6   P_DCLTN_TYPE       1 وارد / 2 صادر
    --   P_PARAMETER7   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER8   P_REPORT_NO        رقم التقرير
    -- Q_1 زي الـ RDF بالحرف (الـ binds بقت متغيرات) ومترتب بالبيان علشان الـ break G_USER_ID.
    -- الفرع التاني (صادر) فلتر التاريخ فيه NVL: من غير تواريخ ولا بيان بيطلع كل الحاويات المصدرة (spec D5).
    -- CF_CNTNR_CLRD = CNTNR_HAS_REMAIN: مفسوحة / غير مفسوحة؛ CS_DCLTN_* لكل بيان، CS_REP_* و CS_DCLTN_DCLTN_NBR للتقرير.
    -- CS_COUNT (م) بيتعد من أول لكل بيان. BeforeReport (NLS_DATE_FORMAT) مش لازم.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;
    FUNCTION V_INSPCT_RESULTSFormula (P_INSPCT_RESULT_CD NUMBER) RETURN VARCHAR2;
    FUNCTION CF_INSPCT_ACTIONFormula (P_INSPCT_ACTN_CD NUMBER) RETURN VARCHAR2;
    PROCEDURE GET_SEA_DLVY_ITEM_REMAINS (V_PORT_CD IN NUMBER, V_SHPG_AGNT_NBR IN NUMBER, V_DO_NBR IN NUMBER,
                                         V_DO_ISS_DT IN DATE, V_PRCSD_ITEM_SEQ IN NUMBER, V_WT OUT NUMBER, V_PKG OUT NUMBER);
    FUNCTION CNTNR_HAS_REMAIN (V_CNTNR_PORT_CD IN NUMBER, V_MFST_TYPE IN NUMBER, V_MFST_NBR IN NUMBER,
                               V_MFST_DT IN DATE, V_CNTNR_SEQ IN NUMBER) RETURN NUMBER;

    FUNCTION ARD_SPSS8952 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER7   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER8   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8952_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8952_ARD FOR LIB_APX_USR.SPSS8952_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8952_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8952_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8952_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8952_ARD TO CUSTOMS;
