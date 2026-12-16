-- =============================================================================
-- Package     : SPSS8960_ARD   (report SPSS8960.rdf "احصائيه باعداد المعاملات  المقدمة  والحاويات المفحوصة" as an ARD report)
-- Source      : forms/SPSS/reports/spss8960.xml (Oracle Reports, data source Q_1 first activity 55 of each declaration in the period, grouped per day + CF_* counts per declaration)
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8960 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8960 through SPSS8960.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS8960/spss8960_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-16      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8960_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8960_ARD';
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
    --   P_PARAMETER1   P_PORT             الجمرك: بيستخدم في عد الحاويات والبيانات بس (Q_1 من غير فلتر جمرك) واسم الجمرك في الرأس
    --   P_PARAMETER2   PS_FM_DATE         من تاريخ ميلادي 'DD-MM-YYYY'
    --   P_PARAMETER3   PS_TO_DATE         إلى تاريخ ميلادي 'DD-MM-YYYY'
    --   P_PARAMETER4   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER5   P_REPORT_NO        رقم التقرير
    -- Q_1 والـ formulas زي الـ RDF بالحرف (الـ binds بقت parameters). Q_1 مالوش فلتر جمرك: كل المعاملات بتتعد، لكن الحاويات وعدد البيانات بتتعد في جمرك P_PORT بس (spec D1).
    -- G_DATE = MYACT_DATE: صف لكل يوم بمجاميع CF_TOT_CNTNR_COUNT / CF_COUNT / CF_COUNT_DIFF / CF_IS_IMPORT_DCLTN.
    -- RDF P_REPort_title مش بيتطبع في الـ layout (PF_* في parameter form بس). صف المجموع = CS_REP_* / CF_TOL_PER.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;
    FUNCTION CF_COUNTFormula (P_PORT VARCHAR2, P_DCLTN_ISN VARCHAR2) RETURN NUMBER;
    FUNCTION CF_TOT_CNTNR_COUNTFormula (P_PORT VARCHAR2, P_DCLTN_ISN VARCHAR2) RETURN NUMBER;
    FUNCTION CF_IS_IMPORT_DCLTNFormula (P_PORT VARCHAR2, P_DCLTN_ISN VARCHAR2) RETURN NUMBER;
    FUNCTION CF_PERFormula (P_XRAY NUMBER, P_TOTAL NUMBER) RETURN NUMBER;
    FUNCTION CF_INTERVALFormula (P_FM_DATE VARCHAR2, P_TO_DATE VARCHAR2) RETURN VARCHAR2;

    FUNCTION ARD_SPSS8960 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8960_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8960_ARD FOR LIB_APX_USR.SPSS8960_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8960_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8960_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8960_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8960_ARD TO CUSTOMS;
