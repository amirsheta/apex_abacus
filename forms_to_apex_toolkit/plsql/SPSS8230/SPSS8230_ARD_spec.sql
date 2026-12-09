-- =============================================================================
-- Package     : SPSS8230_ARD   (report SPSS8230.rdf "تقرير الحاويات الموجودة على رحلة نقل" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8230.xml (Oracle Reports, data source CG$Q_TRNFR_ITEMS (SHPMTS_TRNFR_ITEMS, VSSL_BL_ITEMS, VSSL_BLS, BL_OWNERS (+), PKG_TYPES, VSSL_CNTNRS, SHPMTS_TRNFR_MFSTS, VSSL_MFSTS, SHIPS, SHPG_AGNTS, SHPMTS_TRNFR_LETRS, SD_PORTS x2, COUNTRIES, FORIEGN_PORTS, CG_REF_CODES (+)) + &P_ADD_WHERE)
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8230 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8230 (REPORT_TYPE 1 = تفصيلي) through SPSS8230.PRINT_SPSS8230_ARD (ardpdf link; plsql/SPSS8230/spss8230_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-09      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8230_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8230_ARD';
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
    --   P_PARAMETER1   P_CURR_PORT_CD2    جمرك المصدر (P_PORT_CD في الشاشة أو جمرك المستخدم)
    --   P_PARAMETER2   FLAG_DT            0 = فترة، 1 = يوم الرحلة
    --   P_PARAMETER3   START_DT           بداية الفترة 'YYYY-MM-MI'
    --   P_PARAMETER4   END_DT             نهاية الفترة 'YYYY-MM-MI'
    --   P_PARAMETER5   P_VYG_DT           تاريخ الرحلة 'YYYY-MM-MI'
    --   P_PARAMETER6   P_VYG_NBR          رقم الرحلة
    --   P_PARAMETER7   P_SHPG_AGNT_NBR    رقم وكيل الشحن
    --   P_PARAMETER8   P_CNTNR_TYPE_CD    1 = عشرين قدم، 2 = أربعين قدم، فاضي = الجميع
    --   P_PARAMETER9   P_SHPMT_TYPE_CD    نوع الإرسالية (CNTNR_SHPMT_TYPE)
    --   P_PARAMETER10  P_CURR_PORT_CD     جمرك المستخدم (اسم الجمرك في الهيدر بس)
    --   P_PARAMETER11  P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER12  P_REPORT_NO        رقم التقرير
    -- الـ WHERE زي CG$Q_TRNFR_ITEMS بالحرف؛ الـ lexical &P_ADD_WHERE (يوم الرحلة أو الفترة على TVM.VYG_DT) اتكتب شرط بالـ FLAG_DT والتواريخ.
    -- VSSL_CNTNRS / COUNTRIES / FORIEGN_PORTS join عادي (مش outer) زي الأصل: صنف من غير حاوية أو بوليصة من غير ميناء شحن معروف مش بيظهر.
    -- الترتيب: الـ RDF ORDER BY VYG_DT2 بس؛ هنا اتزود مفاتيح الجروبات عشان الـ breaks (زي SPSS8220_ARD).

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;
    FUNCTION V_NAMEFormula (START_DT DATE, END_DT DATE) RETURN VARCHAR2;

    FUNCTION ARD_SPSS8230 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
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
                           P_PARAMETER12  IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8230_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8230_ARD FOR LIB_APX_USR.SPSS8230_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8230_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8230_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8230_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8230_ARD TO CUSTOMS;
