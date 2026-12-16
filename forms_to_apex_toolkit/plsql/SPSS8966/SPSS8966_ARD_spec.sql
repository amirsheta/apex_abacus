-- =============================================================================
-- Package     : SPSS8966_ARD   (report SPSS8966.rdf "تقرير إشعار فسح بضاعة" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8966.xml (Oracle Reports, data source Q_1 import manifest containers unloaded in the period whose last inspection action / result is 5/9, 0/0 or 1/4 (check boxes) + CONTRACTOR_NAME / CF_MFST_TYPE / CF_COUNT_CNTNR / CF_INSPCT_ACT_RSLT / CF_REINSPCT_RSNS / CF_USER_NAME / CF_DATE / CS_count_cntnr)
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8966 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8966 through SPSS8966.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS8966/spss8966_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-16      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8966_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8966_ARD';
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
    --   P_PARAMETER1   P_CURR_PORT_CD     الجمرك (فلتر vssl_mfsts.port_cd واسم الجمرك في رأس التقرير)
    --   P_PARAMETER2   START_DT           من تاريخ تفريغ هجري 'YYYY-MM-MI'
    --   P_PARAMETER3   END_DT             إلى تاريخ تفريغ هجري 'YYYY-MM-MI'
    --   P_PARAMETER4   P_MFST_NBR         رقم المانفيست (فاضي = الكل)
    --   P_PARAMETER5   P_ACT_5_9          1 / 0 إختيار للفحص بالأشعة - تحال للفحص
    --   P_PARAMETER6   P_ACT_0_0          1 / 0 ادخال الحاوية - دخلت للفحص
    --   P_PARAMETER7   P_ACT_1_4          1 / 0 فحص بالأشعة - لم يتم الفحص (الثلاثة 0 = الثلاث حالات)
    --   P_PARAMETER8   P_PORT_CNTRCTR_CD  شركة المناولة (فاضي = الكل)
    --   P_PARAMETER9   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER10  P_REPORT_NO        رقم التقرير
    -- Q_1 زي الـ RDF بالحرف (الـ binds بقت متغيرات) ومتغلف بترتيب الجروبات (الـ break columns ascending - default Reports). P_DCLTN_ISN, P_IMPR_NBR, P_LIC_TYPE, P_LIC_NBR, P_DCLTN_STA, P_DCLTN_TYPE, P_GRP_ID, P_PORT_CD parameters في الـ RDF مش مستخدمين ومش مبعوتين.
    -- الفورم بيبعت كمان P_PORT_TYPE و P_MFST_PORT_CD: مش parameters في الـ RDF، مش مبعوتين.
    -- R_3 = شركة المناولة، R_1 = المانفيست (رقم / تاريخ / نوعه / عدد الحاويات)، R_2 = الحاويات؛ العدد الأجمالي للحاويات = CS_count_cntnr في الآخر. CS_SERIAL مش معروض في الـ RDF.
    -- CF_INSPCT_ACT_RSLT / CF_REINSPCT_RSNS / CF_MFST_TYPE / CF_USER_NAME / CONTRACTOR_NAME من غير exception في الـ RDF: هنا NULL لو الكود مش موجود.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;
    FUNCTION CF_INSPCT_ACT_RSLTFormula (P_INSPCT_ACTN_CD NUMBER, P_INSPCT_RESULT_CD NUMBER) RETURN VARCHAR2;
    FUNCTION CF_REINSPCT_RSNSFormula (P_REINSPCT_RSNS NUMBER) RETURN VARCHAR2;
    FUNCTION CF_COUNT_CNTNRFormula (P_PORT_CD NUMBER, P_MFST_TYPE NUMBER, P_MFST_NBR NUMBER, P_MFST_DT DATE) RETURN NUMBER;
    FUNCTION CF_MFST_TYPEFormula (P_MFST_TYPE NUMBER) RETURN VARCHAR2;
    FUNCTION CF_USER_NAMEFormula (P_USER_ID VARCHAR2, P_PORT_CD NUMBER) RETURN VARCHAR2;
    FUNCTION CONTRACTOR_NAMEFormula (P_PORT_CNTRCTR_CD VARCHAR2) RETURN VARCHAR2;

    FUNCTION ARD_SPSS8966 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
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
END SPSS8966_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8966_ARD FOR LIB_APX_USR.SPSS8966_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8966_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8966_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8966_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8966_ARD TO CUSTOMS;
