-- =============================================================================
-- Package     : SPSS8270_ARD   (report SPSS8270.rdf "تقرير رحلات نقل إرساليات إلى جمرك آخر (القطار) خلال فترة" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8270.xml (Oracle Reports, data source CG$Q_TRNFR_ITEMS (SHPMTS_TRNFR_LETRS, SHPMTS_TRNFR_MFSTS, SHPMTS_TRNFR_ITEMS, VSSL_BL_ITEMS, SEA_GOODS_TYPES) + CS_COUNT_MFST / CS_SUM_BL_SEQ / CF_SUM_CONTANUR / CS_SUM_CAR_NUM (CF_CAR_NUM) / V_NAME)
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8270 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8270 through SPSS8270.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS8270/spss8270_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-10      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8270_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8270_ARD';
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
    --   P_PARAMETER1   P_PORT_CD          جمرك المصدر (STL.SRCE_PORT_CD)
    --   P_PARAMETER2   START_DT           من تاريخ هجري 'YYYY-MM-MI'
    --   P_PARAMETER3   END_DT             إلى تاريخ هجري 'YYYY-MM-MI'
    --   P_PARAMETER4   P_CURR_PORT_CD     جمرك المستخدم (اسم الجمرك في رأس التقرير)
    --   P_PARAMETER5   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER6   P_REPORT_NO        رقم التقرير
    -- الـ FROM / WHERE زي CG$Q_TRNFR_ITEMS بالحرف (outer joins)، الفترة بـ RRRR-MM-MI زي الأصل (spec D3).
    -- الـ break groups اتحولت لـ GROUP BY على أعمدة CG$G_G1: المانفستات = COUNT(DISTINCT) مانفيست النقل، البوالص = COUNT(DISTINCT) مفتاح البوليصة تحت المانفيست، المركبات = COUNT(DISTINCT) سطور الصنف اللي MARK_REQ = 1 (CF_CAR_NUM)، الحاويات = CF_SUM_CONTANURFormula بنفس الكود.
    -- الترتيب = ترتيب الـ break الافتراضي (تصاعدي على أعمدة CG$G_G1).

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;
    FUNCTION CF_SUM_CONTANURFormula (P_SRCE_PORT_CD NUMBER, P_VYG_NBR NUMBER, P_VYG_DT DATE) RETURN NUMBER;

    FUNCTION ARD_SPSS8270 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8270_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8270_ARD FOR LIB_APX_USR.SPSS8270_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8270_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8270_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8270_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8270_ARD TO CUSTOMS;
