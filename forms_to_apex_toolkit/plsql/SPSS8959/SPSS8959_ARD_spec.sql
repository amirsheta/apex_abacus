-- =============================================================================
-- Package     : SPSS8959_ARD   (report SPSS8959.rdf "تقرير حاويات الفحص" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8959.xml (Oracle Reports, data source Q_1 clearance dates (DCLTN_GATE_TRANS) of the period + CF_IMP/EXP_TOTAL/XRAY_CNTNR per date, sums CS_1..CS_3)
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8959 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8959 through SPSS8959.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS8959/spss8959_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-16      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8959_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8959_ARD';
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
    --   P_PARAMETER1   P_CURR_PORT_CD     الجمرك لاسم الجمرك في رأس التقرير (99 = من غير اسم؛ مفيش فلتر جمرك في الـ RDF)
    --   P_PARAMETER2   P_START_DATE       من تاريخ فسح هجري 'YYYY-MM-MI'
    --   P_PARAMETER3   P_END_DATE         إلى تاريخ فسح هجري 'YYYY-MM-MI'
    --   P_PARAMETER4   SELECT1            0 جميع الحاويات / 1 الوارد فقط / 2 الصادر فقط
    --   P_PARAMETER5   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER6   P_REPORT_NO        رقم التقرير
    -- Q_1 والـ formulas زي الـ RDF بالحرف (الـ binds بقت parameters). CF_IMP_XRAY_CNTNR بيعد في فترة ثابتة 1430..1440 مش في تاريخ الصف زي الـ RDF (spec D2).
    -- RDF parameters START_DT / END_DT / P_DCLTN_ISN / P_IMPR_NBR / P_LIC_TYPE / P_LIC_NBR / P_DCLTN_STA مش مستخدمة والفورم مش بيبعتهم.
    -- م = CP_1 (عداد من أول التقرير). صف المجموع = CS_1 / CS_3 / CS_2 / CF_total_percent.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;
    FUNCTION CF_IMP_TOTAL_CNTNRFORMULA (P_CLRNC_DT DATE, P_SELECT1 NUMBER) RETURN NUMBER;
    FUNCTION CF_EXP_TOTAL_CNTNRFormula (P_CLRNC_DT DATE, P_SELECT1 NUMBER) RETURN NUMBER;
    FUNCTION CF_IMP_XRAY_CNTNRFormula (P_CLRNC_DT DATE, P_SELECT1 NUMBER) RETURN NUMBER;
    FUNCTION CF_EXP_XRAY_CNTNR (P_CLRNC_DT DATE, P_SELECT1 NUMBER) RETURN NUMBER;
    FUNCTION CF_TITFormula (P_SELECT1 NUMBER) RETURN VARCHAR2;
    FUNCTION CF_PERCENTFormula (P_XRAY NUMBER, P_TOTAL NUMBER) RETURN NUMBER;

    FUNCTION ARD_SPSS8959 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8959_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8959_ARD FOR LIB_APX_USR.SPSS8959_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8959_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8959_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8959_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8959_ARD TO CUSTOMS;
