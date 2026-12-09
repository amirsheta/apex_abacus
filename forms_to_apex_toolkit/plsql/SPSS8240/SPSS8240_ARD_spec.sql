-- =============================================================================
-- Package     : SPSS8240_ARD   (report SPSS8240.rdf "تقرير المركبات الموجودة على رحلة نقل" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8240.xml (Oracle Reports, data source CG$Q_TRNFR_ITEMS (SHPMTS_TRNFR_ITEMS, VSSL_BL_ITEMS, VSSL_BLS, BL_OWNERS (+), PKG_TYPES, SEA_GOODS_TYPES, SHPMTS_TRNFR_MFSTS, VSSL_MFSTS, SHIPS, SHPG_AGNTS, SHPMTS_TRNFR_LETRS, SD_PORTS x2, COUNTRIES, FORIEGN_PORTS, CG_REF_CODES (+)) + &P_ADD_WHERE)
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8240 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8240 through SPSS8240.PRINT_SPSS8240_ARD (ardpdf link; plsql/SPSS8240/spss8240_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-10      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8240_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8240_ARD';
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
    --   P_PARAMETER1   P_CURR_PORT_CD2    جمرك المصدر (P_PORT_CD في الشاشة أو جمرك المستخدم)
    --   P_PARAMETER2   FLAG_DT            0 = فترة، 1 = يوم الرحلة
    --   P_PARAMETER3   START_DT           بداية الفترة 'YYYY-MM-MI'
    --   P_PARAMETER4   END_DT             نهاية الفترة 'YYYY-MM-MI'
    --   P_PARAMETER5   P_VYG_DT           تاريخ الرحلة 'YYYY-MM-MI'
    --   P_PARAMETER6   P_VYG_NBR          رقم الرحلة
    --   P_PARAMETER7   P_SHPG_AGNT_NBR    رقم وكيل الشحن
    --   P_PARAMETER8   P_CURR_PORT_CD     جمرك المستخدم (اسم الجمرك في الهيدر بس)
    --   P_PARAMETER9   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER10  P_REPORT_NO        رقم التقرير
    -- الـ WHERE زي CG$Q_TRNFR_ITEMS بالحرف؛ الـ lexical &P_ADD_WHERE (يوم الرحلة أو الفترة على TVM.VYG_DT) اتكتب شرط بالـ FLAG_DT والتواريخ.
    -- المركبات = أصناف من غير حاوية (VBI.CNTNR_SEQ IS NULL) ونوع بضاعتها بيطلب علامة (SEA_GOODS_TYPES.MARK_REQ = 1).
    -- COUNTRIES / FORIEGN_PORTS join عادي (مش outer) زي الأصل: بوليصة من غير ميناء شحن معروف مش بتظهر.
    -- الترتيب: الـ RDF ORDER BY VYG_DT2 بس؛ هنا اتزود مفاتيح الجروبات عشان الـ breaks (زي SPSS8230_ARD).

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;
    FUNCTION V_TITFormula (START_DT DATE, END_DT DATE) RETURN VARCHAR2;

    FUNCTION ARD_SPSS8240 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER7   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER8   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER9   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER10  IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8240_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8240_ARD FOR LIB_APX_USR.SPSS8240_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8240_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8240_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8240_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8240_ARD TO CUSTOMS;
