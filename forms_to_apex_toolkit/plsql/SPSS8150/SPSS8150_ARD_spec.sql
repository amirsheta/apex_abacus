-- =============================================================================
-- Package     : SPSS8150_ARD   (report SPSS8150.rdf "تقرير بوالص تخص وكيل الشحن / مالك على رحلة" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8150.xml (Oracle Reports, data source CG$Q_VSSL_BL_ITEMS (VSSL_MFSTS, VSSL_BLS, VSSL_BL_ITEMS, VSSL_CNTNRS, CNTNR_TYPES, SEA_GOODS_TYPES, BL_OWNERS, SHIPS, SHPG_AGNTS, FORIEGN_PORTS, COUNTRIES, CG_REF_CODES))
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8150 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8150 through SPSS8150.PRINT_SPSS8150_ARD (ardpdf link; plsql/SPSS8150/spss8150_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-09      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8150_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8150_ARD';
   V_LAST_MODIFY_DT    VARCHAR2 (10) := '09-12-2026';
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
    --   P_PARAMETER1   P_CURR_PORT_CD     جمرك المانفيست (NVL(P_PORT_CD, P_CURR_PORT_CD) في الشاشة)
    --   P_PARAMETER2   P_MFST_NBR         رقم المانفيست
    --   P_PARAMETER3   P_MFST_DT          تاريخ المانفيست 'YYYY-MM-MI' (الفورم بيبعته 'MI-MM-YYYY')
    --   P_PARAMETER4   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER5   P_REPORT_NO        رقم التقرير
    -- الفلتر زي الـ RDF بالحرف: رقم المانفيست + اليوم (YYYY-MM-MI) + الجمرك، من غير نوع المانفيست (الـ RDF مالوش P_MFST_TYPE والفورم بيبعته وبيعد بيه؛ spec D7) ومن غير P_SHPG_AGNT_NBR.
    -- كل الربط inner زي الـ RDF: البوليصة اللي مالهاش مالك في BL_OWNERS أو صنف من غير حاوية مش بيظهر (spec D8).
    -- الحاويات: SELECT DISTINCT على أعمدة الـ layout (الـ RDF بيجمعها في G_CNTNR_SEQ)؛ الترتيب: نوع المانفيست تنازلي (breakOrder الـ RDF) ثم BL_SEQ ثم CNTNR_SEQ (spec D5).
    -- BeforeReport (ALTER SESSION NLS_DATE_FORMAT) مش لازم: التواريخ بتتكتب بـ TO_CHAR صريح.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;

    FUNCTION ARD_SPSS8150 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8150_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8150_ARD FOR LIB_APX_USR.SPSS8150_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8150_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8150_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8150_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8150_ARD TO CUSTOMS;
