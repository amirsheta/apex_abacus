-- =============================================================================
-- Package     : SPSS8417_ARD   (report SPSS8417.rdf "تقرير إحصائي عن البوالص المفتحات بالجمرك" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8415_MOSTAFA3.REP (missing) (Oracle Reports, data source PU CHECK_VAL of SPSS8417.fmb (VSSL_MFSTS, VSSL_BLS) grouped by shipping agent + SHPG_AGNTS (+))
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8417 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8417 through SPSS8417.PRINT_SPSS8417_ARD (ardpdf link; plsql/SPSS8417/spss8417_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-13      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8417_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8417_ARD';
   V_LAST_MODIFY_DT    VARCHAR2 (10) := '13-12-2026';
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
    --   P_PARAMETER1   P_CURR_PORT_CD     الجمرك (NVL(P_PORT_CD, P_CURR_PORT_CD) في الشاشة)
    --   P_PARAMETER2   START_DT           بداية الفترة هجري 'YYYY-MM-MI'
    --   P_PARAMETER3   END_DT             نهاية الفترة هجري 'YYYY-MM-MI'
    --   P_PARAMETER4   P_SHPG_AGNT_NBR    وكيل الشحن (اختياري)
    --   P_PARAMETER5   P_SHMNT_AGNT_NAME  اسم وكيل الشحن
    --   P_PARAMETER6   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER7   P_REPORT_NO        رقم التقرير
    -- ملف التقرير SPSS8415_MOSTAFA3.REP مش موجود في المستودع: التقرير مبني من استعلام العدّ في CHECK_VAL (نفس الـ FROM / WHERE) ومجمّع بالوكيل - spec D1 يحتاج قرار.
    -- الفترة على اليوم: TRUNC(BL_UNLD_DT) BETWEEN البداية والنهاية (spec D4).
    -- BeforeReport مش لازم: التواريخ بتتكتب بـ TO_CHAR صريح.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;

    FUNCTION ARD_SPSS8417 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER7   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8417_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8417_ARD FOR LIB_APX_USR.SPSS8417_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8417_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8417_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8417_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8417_ARD TO CUSTOMS;
