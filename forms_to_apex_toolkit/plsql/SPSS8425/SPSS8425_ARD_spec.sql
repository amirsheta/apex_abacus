-- =============================================================================
-- Package     : SPSS8425_ARD   (report SPSS8425.rdf "تقرير البوالص المتروكة و المسددة بطريقة محددة" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8425.xml (Oracle Reports, data source CG$Q_BL_ACTNS (SEA_BL_ACTNS, VSSL_BLS, SHPMTS_TRNFR_ITEMS / MFSTS / LETRS, SD_PORTS x2, VSSL_MFSTS, SHIPS, SHPG_AGNTS, FORIEGN_PORTS, COUNTRIES, BL_OWNERS (+), CG_REF_CODES (+) SHPMT_TYPE) + V_TIT)
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8425 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8425 through SPSS8425.PRINT_SPSS8425_ARD (ardpdf link; plsql/SPSS8425/spss8425_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-15      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8425_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8425_ARD';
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
    --   P_PARAMETER1   P_CURR_PORT_CD2    جمرك المانفيست (P_PORT_CD في الشاشة أو جمرك المستخدم - review D2)
    --   P_PARAMETER2   P_ACTN_CD          طريقة السداد (SEA_BL_ACTNS.ACTN_CD)
    --   P_PARAMETER3   START_DT           بداية الفترة ميلادي 'YYYY-MM-DD' (HIJDATE.TO_GREG في الفورم)
    --   P_PARAMETER4   END_DT             نهاية الفترة ميلادي 'YYYY-MM-DD'
    --   P_PARAMETER5   HIJ_START_DT       بداية الفترة هجري 'YYYY-MM-MI' (V_TIT)
    --   P_PARAMETER6   HIJ_END_DT         نهاية الفترة هجري 'YYYY-MM-MI' (V_TIT)
    --   P_PARAMETER7   P_CURR_PORT_CD     جمرك المستخدم (اسم الجمرك في الهيدر بس، 99 = فاضي)
    --   P_PARAMETER8   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER9   P_REPORT_NO        رقم التقرير
    -- الـ FROM / WHERE زي CG$Q_BL_ACTNS بالحرف (SELECT DISTINCT)؛ ACTN_DT BETWEEN تاريخين ميلادي من غير وقت زي الـ RDF (review D4).
    -- CG$G_G1 = رحلة النقل (جمرك المصدر / الوصول، الرحلة، خطاب التحويل، الوصول، التفريغ)، G_MFST_NBR = المانفيست، CG$G_G2 = البوالص (رقم الوثيقة RPT_NBR / تاريخها RPT_DT من SEA_BL_ACTNS).
    -- الترتيب: الـ RDF من غير ORDER BY؛ هنا مرتب بمفاتيح الجروبات عشان الـ breaks.
    -- BeforeReport (ALTER SESSION NLS_DATE_FORMAT) مش لازم: التواريخ بتتكتب بـ TO_CHAR صريح.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;

    FUNCTION ARD_SPSS8425 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER7   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER8   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER9   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8425_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8425_ARD FOR LIB_APX_USR.SPSS8425_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8425_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8425_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8425_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8425_ARD TO CUSTOMS;
