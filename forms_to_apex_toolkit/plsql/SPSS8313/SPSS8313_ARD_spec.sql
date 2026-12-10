-- =============================================================================
-- Package     : SPSS8313_ARD   (report SPSS8313.rdf "مفتحات منطقة الايداع" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8313.xml (Oracle Reports, data source Q_1 (BA_STRG_REQS, BA_STRG_REQ_ITEMS, BA_OUT_ITEMS) + GOODS_ORIGN / MARKING / IMPR_NAME / V_NAME / CS_1)
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8313 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8313 through SPSS8313.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS8313/spss8313_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-10      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8313_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8313_ARD';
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
    --   P_PARAMETER1   START_DT           من تاريخ هجري 'YYYY-MM-MI' (فاضي = من 01-01-1420 زي الـ RDF)
    --   P_PARAMETER2   END_DT             حتى تاريخ هجري 'YYYY-MM-MI'
    --   P_PARAMETER3   P_DETAILS          0 = الأصناف بس (الشاشة بتبعت 0)، غير كده = الأصناف + طلبات الإخراج
    --   P_PARAMETER4   P_OWNER_NAME       جزء من اسم المالك (الشاشة بتبعته فاضي - spec D4)
    --   P_PARAMETER5   P_CURR_PORT_CD     جمرك المستخدم (فلتر + اسم الجمرك في رأس التقرير)
    --   P_PARAMETER6   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER7   P_REPORT_NO        رقم التقرير
    -- Q_1 بالـ FROM / WHERE / ORDER BY من الـ RDF بالحرف (OWNER_NAME LIKE بيستبعد المالك الفاضي زي الأصل - spec D4).
    -- GOODS_ORIGN / MARKING / IMPR_NAME بالكود الأصلي (parameters بدل الـ binds)، V_NAME = عنوان الفترة.
    -- الـ break على الطلب + التاريخ + مسلسل الصنف؛ CS_1 = عدد طلبات الإخراج للصنف.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;
    FUNCTION GOODS_ORIGNFormula (P_CURR_PORT_CD VARCHAR2, P_STRG_REQ_NBR NUMBER, P_STRG_REQ_DT DATE) RETURN VARCHAR2;
    FUNCTION MARKINGFormula (P_CURR_PORT_CD VARCHAR2, P_STRG_REQ_NBR NUMBER, P_STRG_REQ_DT DATE, P_MARK VARCHAR2) RETURN VARCHAR2;
    FUNCTION IMPR_NAMEFormula (P_CURR_PORT_CD VARCHAR2, P_OUT_REQ_NBR NUMBER, P_OUT_REQ_DT DATE) RETURN VARCHAR2;

    FUNCTION ARD_SPSS8313 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER7   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8313_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8313_ARD FOR LIB_APX_USR.SPSS8313_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8313_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8313_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8313_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8313_ARD TO CUSTOMS;
