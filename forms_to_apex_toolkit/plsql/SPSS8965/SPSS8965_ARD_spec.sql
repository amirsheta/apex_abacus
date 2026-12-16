-- =============================================================================
-- Package     : SPSS8965_ARD   (report SPSS8965.rdf "تقرير إشعار فسح بضاعة" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8965.xml (Oracle Reports, data source Q_1 declarations with more than one container whose last inspection action / result is 5/9, 0/0 or 1/4 (check boxes) + CONTRACTOR_NAME / CF_STA_TYPE_NAME / CF_DCLTN_TYPE_DESC / CF_INSPCT_ACT_RSLT / CF_DATE / CS_SERIAL)
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8965 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8965 through SPSS8965.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS8965/spss8965_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-16      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8965_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8965_ARD';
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
    --   P_PARAMETER1   P_CURR_PORT_CD     الجمرك (فلتر declarations.port_cd واسم الجمرك في رأس التقرير)
    --   P_PARAMETER2   START_DT           من تاريخ بيان هجري 'YYYY-MM-MI'
    --   P_PARAMETER3   END_DT             إلى تاريخ بيان هجري 'YYYY-MM-MI'
    --   P_PARAMETER4   P_DCLTN_NBR        رقم البيان (فاضي = الكل)
    --   P_PARAMETER5   P_DCLTN_TYPE       1 وارد (2 = مفيش بيانات في الـ RDF)
    --   P_PARAMETER6   P_GRP_ID           المجموعة (فاضي = الكل)
    --   P_PARAMETER7   P_DCLTN_STA        حالة البيان (فاضي = 3 / 7 / 15 / 17)
    --   P_PARAMETER8   P_ACT_5_9          1 / 0 إختيار للفحص بالأشعة - تحال للفحص
    --   P_PARAMETER9   P_ACT_0_0          1 / 0 ادخال الحاوية - دخلت للفحص
    --   P_PARAMETER10  P_ACT_1_4          1 / 0 فحص بالأشعة - لم يتم الفحص (الثلاثة 0 = الثلاث حالات)
    --   P_PARAMETER11  P_PORT_CNTRCTR_CD  شركة المناولة (فاضي = الكل)
    --   P_PARAMETER12  P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER13  P_REPORT_NO        رقم التقرير
    -- Q_1 زي الـ RDF بالحرف (الـ binds بقت متغيرات، aliases للأعمدة المكررة). P_DCLTN_ISN و P_PORT_CD parameters في الـ RDF مش مستخدمين ومش مبعوتين.
    -- الفورم بيبعت كمان P_PORT_TYPE و P_MFST_PORT_CD: مش parameters في الـ RDF، مش مبعوتين.
    -- R_3 = شركة المناولة (CONTRACTOR_NAME)، R_1 = البيان (م = CS_SERIAL count من أول التقرير)، R_2 = الحاويات. breakOrder none: الجروب يبدأ لما القيمة تتغير بترتيب Q_1 (رقم البيان).
    -- CF_INSPCT_ACT_RSLT و CONTRACTOR_NAME من غير exception في الـ RDF: هنا NULL لو الكود مش موجود.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;
    FUNCTION CF_STATS_TYPE_NAMEFormula (P_DCLTN_TYPE_CD NUMBER, P_DCLTN_STA_CD NUMBER) RETURN VARCHAR2;
    FUNCTION CF_DCLTN_TYPE_DESCFormula (P_DCLTN_TYPE_CD NUMBER) RETURN VARCHAR2;
    FUNCTION CF_INSPCT_ACT_RSLTFormula (P_INSPCT_ACTN_CD NUMBER, P_INSPCT_RESULT_CD NUMBER) RETURN VARCHAR2;
    FUNCTION CONTRACTOR_NAMEFormula (P_PORT_CNTRCTR_CD VARCHAR2) RETURN VARCHAR2;

    FUNCTION ARD_SPSS8965 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER7   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER8   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER9   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER10  IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER11  IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER12  IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER13  IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8965_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8965_ARD FOR LIB_APX_USR.SPSS8965_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8965_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8965_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8965_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8965_ARD TO CUSTOMS;
