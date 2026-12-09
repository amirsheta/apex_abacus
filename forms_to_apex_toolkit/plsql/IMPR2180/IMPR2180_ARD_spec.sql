-- =============================================================================
-- Package     : IMPR2180_ARD   (report IMPR2180.rdf "تقرير ازدواجية مهنتي الإستيراد والتخليص الجمركي" as an ARD report)
-- Source      : forms/IMPR/reports/IMPR2180.xml (Oracle Reports, data source CG$Q_BRKR_MSTR)
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_IMPR2180 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 2180 through IMPR2180.PRINT_IMPR2180_ARD (ardpdf link; plsql/IMPR2180/impr2180_body.sql).
-- Generated   : scripts/gen_ard_impr_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-11-25      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.IMPR2180_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'IMPR2180_ARD';
   V_LAST_MODIFY_DT    VARCHAR2 (10) := '25-11-2026';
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
    --   P_PARAMETER1   P_CURR_PORT_CD     الجمرك (لو المستخدم 99: P_PORT_CD أو فاضي = الكل، وإلا جمرك المستخدم)
    --   P_PARAMETER2   P_LIC_TYPE         نوع الرخصة (فاضي = الكل)
    --   P_PARAMETER3   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER4   P_REPORT_NO        رقم التقرير
    -- V_HEDFormula و PORT_NAMEFormula مش ظاهرين في الـ layout. P_WORK_PORT_TYPE (format triggers) مش بيتبعت
    -- فكل الأعمدة ظاهرة. إجمالي العدد (CS_3) = عدد المخلصين / المعقبين في النوع، والإجمالي الكلي (CS_2) للتقرير.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION C_LIC_TYPEFormula (P_LIC_TYPE VARCHAR2) RETURN VARCHAR2;
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;

    FUNCTION ARD_IMPR2180 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END IMPR2180_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM IMPR2180_ARD FOR LIB_APX_USR.IMPR2180_ARD;


GRANT EXECUTE ON LIB_APX_USR.IMPR2180_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.IMPR2180_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.IMPR2180_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.IMPR2180_ARD TO CUSTOMS;
