-- =============================================================================
-- Package     : SPSS8304_ARD   (report SPSS8304.rdf "تقرير بوالص مانفيست محالة الى منطقة الإيداع" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8304.xml (Oracle Reports, data source Q_1 (VSSL_MFSTS, VSSL_BLS, VSSL_BL_ITEMS, VSSL_CNTNRS, CNTNR_TYPES, PKG_TYPES, SHIPS, SHPG_AGNTS) + CF_1 (CG_REF_CODES) / STRG_NBR / STRG_DT (BA_STRG_REQ_ITEMS))
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8304 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8304 through SPSS8304.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS8304/spss8304_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-10      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8304_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8304_ARD';
   V_LAST_MODIFY_DT    VARCHAR2 (10) := '10-12-2026';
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
    --   P_PARAMETER1   P_PORT_CD          جمرك المانفيست (الفورم بيبعته باسم P_CURR_PORT_CD - spec D3)
    --   P_PARAMETER2   P_MFST_TYPE        نوع المانفيست
    --   P_PARAMETER3   P_MFST_NBR         رقم المانفيست
    --   P_PARAMETER4   P_MFST_DT          تاريخ المانفيست 'YYYY-MM-MI' (الفورم بيبعته 'MI-MM-RRRR')
    --   P_PARAMETER5   P_CURR_PORT_CD     جمرك المستخدم (اسم الجمرك في رأس التقرير)
    --   P_PARAMETER6   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER7   P_REPORT_NO        رقم التقرير
    -- الـ FROM / WHERE زي Q_1 بالحرف (VB.STRG_LOC_CD IN (1,2)، الحاوية ونوعها outer). الـ RDF بيفلتر بـ NVL على P_PORT_CD اللي الفورم مش بيبعته (بيبعت الجمرك باسم P_CURR_PORT_CD): هنا الجمرك فلتر زي عدّ الفورم (spec D3). التاريخ على اليوم YYYY-MM-MI زي باقي SPSS81xx.
    -- CF_1Formula بالكود الأصلي (RV_DOMAIN = SHPMT TYPE بمسافة - spec D5). STRG_NBRFormula / STRG_DTFormula بالكود الأصلي + TOO_MANY_ROWS -> NULL (الـ RDF كان بيقع؛ STRG_DT من غير فلتر تاريخ :MFST_DT = :MFST_DT - spec D6).
    -- الترتيب = ترتيب الـ break (المانفيست، BL_SEQ، ITEM_SEQ)؛ الـ RDF من غير ORDER BY. مانفيست في صفحة (maxRecordsPerPage 1) والبوليصة كمان في الـ RDF؛ هنا البوالص ورا بعض (spec D7).
    -- BeforeReport (ALTER SESSION NLS_DATE_FORMAT) مش لازم.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;
    FUNCTION CF_1Formula (P_SHPMT_TYPE_CD NUMBER) RETURN VARCHAR2;
    FUNCTION STRG_NBRFormula (P_MFST_DT DATE, P_MFST_NBR NUMBER, P_MFST_TYPE NUMBER, P_BL_SEQ NUMBER) RETURN VARCHAR2;
    FUNCTION STRG_DTFormula (P_MFST_DT DATE, P_MFST_NBR NUMBER, P_MFST_TYPE NUMBER, P_BL_SEQ NUMBER) RETURN DATE;

    FUNCTION ARD_SPSS8304 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER7   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8304_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8304_ARD FOR LIB_APX_USR.SPSS8304_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8304_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8304_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8304_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8304_ARD TO CUSTOMS;
