-- =============================================================================
-- Package     : SPSS8808_ARD   (report SPSS8808.rdf "إحصائية يومية بالمانيفستات والحاويات والأوزان" as an ARD report)
-- Source      : forms/SPSS/reports/spss8808.xml (Oracle Reports, data source Q_MFST_COUNT_TYPE1/4/2/5 + Q_CNTNR_COUNT_TYPE1/4/2/5 + Q_ITEM_SUM_TYPE1/4/2/5 + Q_WGT_SUM_TYPE1/4/2/5 + CS_* + V_NAME + R_1..R_16 FormatTrigger + V_PORT_NAME_SEC1)
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8808 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8808 through SPSS8808.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS8808/spss8808_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-15      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8808_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8808_ARD';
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
    --   P_PARAMETER1   P_CURR_PORT_CD     الجمرك (الفورم بيبعته باسم 'P_CURR_PORT_CD ' بمسافة؛ للعنوان بس - spec D2)
    --   P_PARAMETER2   START_DT           من تاريخ 'YYYY-MM-MI' (إجباري)
    --   P_PARAMETER3   END_DT             إلى تاريخ 'YYYY-MM-MI' (إجباري)
    --   P_PARAMETER4   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER5   P_REPORT_NO        رقم التقرير
    -- الـ 16 كويري زي الـ RDF (الجزء t2 المجمّع باليوم)؛ قايمة الأيام t1 (ADD_HIJ_DAYS من START_DT لحد END_DT) = لوب الصفوف، وكل قيمة بتتقري من v_val باليوم (spec D3).
    -- الـ RDF مافيهوش فلتر جمرك: كل الجمارك، واسم الجمرك في العنوان بس (spec D2).
    -- الفترة BETWEEN START_DT AND END_DT زي الـ RDF (spec D4). Q_MFST_COUNT_TYPE5 بيفلتر بـ ARRVL_DT ويجمّع بـ DPTR_DT زي الـ RDF (spec D5).
    -- R_1..R_16 FormatTrigger: يوم 30 مش بيظهر لو الشهر 29 يوم. V_NAME = الفترة تحت العنوان. CS_* = سطر المجموع.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;
    FUNCTION R_1FormatTrigger (P_DAY DATE) RETURN BOOLEAN;

    FUNCTION ARD_SPSS8808 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8808_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8808_ARD FOR LIB_APX_USR.SPSS8808_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8808_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8808_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8808_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8808_ARD TO CUSTOMS;
