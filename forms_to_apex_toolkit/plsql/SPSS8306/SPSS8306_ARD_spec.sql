-- =============================================================================
-- Package     : SPSS8306_ARD   (report SPSS8306.rdf "تقرير بجميع طلبات إعادة التغليف بمنطقة الايداع خلال فترة" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8306.xml (Oracle Reports, data source CG$Q_REPKG_ITEMS (BA_REPKG_REQS, BA_STRG_REQS, BA_STRG_REQ_ITEMS, BA_RPKG_RSLTD_ITEMS, PKG_TYPES x2, SHIPS, VSSL_MFSTS, VSSL_BLS, CNTNR_TYPES, VSSL_CNTNRS, VSSL_BL_ITEMS) + CG$CF_GOODS_ORIGIN / CG$CF_STRG_DIRECTION (CG_REF_CODES) / CF_1)
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8306 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8306 through SPSS8306.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS8306/spss8306_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-10      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8306_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8306_ARD';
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
    --   P_PARAMETER1   CG$P_START_DATE    من تاريخ هجري 'YYYY-MM-MI' (اختياري)
    --   P_PARAMETER2   CG$P_END_DATE      إلى تاريخ هجري 'YYYY-MM-MI' (اختياري)
    --   P_PARAMETER3   CG$P_GOODS_ORIGIN  جهة ورود البضاعة (فاضي = الكل)
    --   P_PARAMETER4   P_CURR_PORT_CD     جمرك المستخدم (اسم الجمرك في رأس التقرير)
    --   P_PARAMETER5   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER6   P_REPORT_NO        رقم التقرير
    -- الـ FROM / WHERE زي CG$Q_REPKG_ITEMS بالحرف (الفترة على REPKG_REQ_DT بصيغة RRRR-MM-MI زي الأصل - spec D4). من غير فلتر جمرك زي الأصل (spec D5).
    -- CG$CF_GOODS_ORIGIN / CG$CF_STRG_DIRECTION بالكود الأصلي + NO_DATA_FOUND -> NULL. CF_1 = عنوان الفترة.
    -- الترتيب = ترتيب الـ break (طلب إعادة التغليف، البوليصة، الصنف المخزن، الصنف الناتج)؛ الـ RDF من غير ORDER BY.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;
    FUNCTION CG$CF_GOODS_ORIGIN (P_GOODS_ORIGIN_CD NUMBER) RETURN VARCHAR2;
    FUNCTION CG$CF_STRG_DIRECTION (P_STRG_DIRECTION_CD NUMBER) RETURN VARCHAR2;

    FUNCTION ARD_SPSS8306 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8306_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8306_ARD FOR LIB_APX_USR.SPSS8306_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8306_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8306_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8306_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8306_ARD TO CUSTOMS;
