-- =============================================================================
-- Package     : SPSS8726_ARD   (report SPSS8726.rdf "إحصائية بالمعاملات المفسوحة" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8726.xml (Oracle Reports, data source Q_1 (VSSL_CNTNRS x VSSL_BL_ITEMS x VSSL_BLS, MFST_TYPE 2, MFST_DT in the period, declaration status 5) -> G1 container (manifest, vessel, agent, type, departure) / G_MFST_NBR BL items (BL, goods, declaration))
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8726 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8726 through SPSS8726.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS8726/spss8726_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-16      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8726_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8726_ARD';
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
    --   P_PARAMETER1   P_CURR_PORT_CD     جمرك المستخدم (لاسم الجمرك في رأس التقرير بس؛ الاستعلام مش بيفلتر بالجمرك - review D2)
    --   P_PARAMETER2   START_DT           من تاريخ مانفيست هجري 'YYYY-MM-MI' (إجباري)
    --   P_PARAMETER3   END_DT             حتى تاريخ مانفيست هجري 'YYYY-MM-MI' (إجباري)
    --   P_PARAMETER4   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER5   P_REPORT_NO        رقم التقرير
    -- Q_1 بالحرف (الكويري الثاني غير المعلق) و :START_DT / :END_DT بقوا متغيرات DATE.
    -- G1 بيتكسر على MFST_NBR, MFST_DT, CNTNR_MRK, CNTNR_TYPE_CD (ترتيب تصاعدي زي الـ Reports break order).
    -- فورمولات G1 بتستعمل :PORT_CD / :MFST_TYPE من أول صف في المجموعة (review D3).
    -- CF_DCLTN_STATUS و CF_BRKR_MSTR مش ظاهرين في الـ layout: مش متحولين. CG$SuppressFrame / BeforeReport مش لازمين.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;
    FUNCTION CF_VSSL_ARBC_NAMEFormula (P_CNTNR_MRK VARCHAR2, P_MFST_DT DATE, P_PORT_CD VARCHAR2, P_MFST_TYPE VARCHAR2, P_MFST_NBR VARCHAR2) RETURN VARCHAR2;
    FUNCTION CF_AGNT_ARBC_NAMEFormula (P_CNTNR_MRK VARCHAR2, P_MFST_DT DATE, P_PORT_CD VARCHAR2, P_MFST_TYPE VARCHAR2, P_MFST_NBR VARCHAR2) RETURN VARCHAR2;
    FUNCTION CF_CNTNR_TYPEFormula (P_CNTNR_TYPE_CD VARCHAR2) RETURN VARCHAR2;
    FUNCTION CF_DPTR_DTFormula (P_CNTNR_MRK VARCHAR2, P_MFST_DT DATE, P_PORT_CD VARCHAR2, P_MFST_TYPE VARCHAR2, P_MFST_NBR VARCHAR2) RETURN DATE;
    PROCEDURE CF_BL_DCLTNFormula (P_PORT_CD VARCHAR2, P_MFST_TYPE VARCHAR2, P_MFST_NBR1 VARCHAR2, P_MFST_DT1 DATE, P_BL_SEQ VARCHAR2, P_ITEM_SEQ VARCHAR2, P_BL_NBR OUT VARCHAR2, P_BL_DESC OUT VARCHAR2, P_DCLTN_NBR OUT VARCHAR2, P_DCLTN_DT OUT DATE);

    FUNCTION ARD_SPSS8726 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8726_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8726_ARD FOR LIB_APX_USR.SPSS8726_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8726_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8726_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8726_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8726_ARD TO CUSTOMS;
