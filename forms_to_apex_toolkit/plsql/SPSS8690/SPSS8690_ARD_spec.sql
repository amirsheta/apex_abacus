-- =============================================================================
-- Package     : SPSS8690_ARD   (report SPSS8690.rdf "تقرير حالة تصاريح تحميل المسافنة" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8690.xml (Oracle Reports, data source CG$Q_LOAD_PERMITS + &P_ADD_WHERE (binds) + CF_PAYMENT_STATUS / CF_TOTL_FEES / TOTAL_STRG_FEES + V_NAME)
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8690 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8690 through SPSS8690.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS8690/spss8690_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-15      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8690_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8690_ARD';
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
    --   P_PARAMETER2   START_DT           من تاريخ تصريح 'YYYY-MM-MI' (إجباري)
    --   P_PARAMETER3   END_DT             إلى تاريخ تصريح 'YYYY-MM-MI' (إجباري)
    --   P_PARAMETER4   P_SHPG_AGNT_NBR    وكيل الشحن (فاضي = كل الوكلاء؛ نص، من غير TO_NUMBER)
    --   P_PARAMETER5   P_STA_CD           حالة التصريح 1..5 (P_ADD_WHERE في الـ RDF)
    --   P_PARAMETER6   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER7   P_REPORT_NO        رقم التقرير
    -- الـ FROM / الربط / NOT EXISTS REV_COLL_DOC_INSES / ORDER BY LP.SHPG_AGNT_NBR, LP.PERMIT_NBR زي الـ RDF بالحرف.
    -- &P_ADD_WHERE (نص SQL من CHECK_VAL) اتحول لـ binds: الوكيل + الحالة (1 = PYMT_STA_CD 0، 2 = 1، 3 = 2 وأرضيات > 0، 4 = 0/1 أو 2 وأرضيات > 0، 5 = كله).
    -- CF_PAYMENT_STATUS = RV_MEANING من CG_REF_CODES (PYMT_STATUS)، CF_TOTL_FEES = مجموع BL_STRG_FEES للتصريح، مجموع الوكيل (TOTAL_STRG_FEES) بيظهر بس لو أكبر من صفر زي الـ format triggers.
    -- CF_CG$G_LOAD_PERMITS و CG$SuppressFrame مالهمش أثر. BeforeReport (ALTER SESSION) مش لازم.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;

    FUNCTION ARD_SPSS8690 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER7   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8690_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8690_ARD FOR LIB_APX_USR.SPSS8690_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8690_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8690_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8690_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8690_ARD TO CUSTOMS;
