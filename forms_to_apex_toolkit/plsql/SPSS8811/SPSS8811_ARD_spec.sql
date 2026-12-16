-- =============================================================================
-- Package     : SPSS8811_ARD   (report SPSS8811.rdf "تقرير علامات حاويات البيانات الجمركية" as an ARD report)
-- Source      : forms/SPSS/reports/spss8811.xml (Oracle Reports, data source CG$Q_SEA_DLVY_ITEMS + &whereord (CHECK_VAL: status <> 5 / empty or 5 with or without COLL_ORDERS -> three cursors joined by UNION ALL, binds) + V_TIT / CF_GRP / V_DCLTN_NBR / V_CNTNR_MRK)
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8811 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8811 through SPSS8811.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS8811/spss8811_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-16      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8811_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8811_ARD';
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
    --   P_PARAMETER1   P_CURR_PORT_CD     الجمرك (لاسم الجمرك في رأس التقرير بس؛ الاستعلام مش بيفلتر بالجمرك)
    --   P_PARAMETER2   START_DT           من تاريخ بيان 'YYYY-MM-MI' (اختياري)
    --   P_PARAMETER3   END_DT             إلى تاريخ بيان 'YYYY-MM-MI' (اختياري)
    --   P_PARAMETER4   START_DT_COLL_DT   من تاريخ التسديد 'YYYY-MM-MI' (حالة 5 بس)
    --   P_PARAMETER5   END_DT_COLL_DT     إلى تاريخ التسديد 'YYYY-MM-MI' (حالة 5 بس)
    --   P_PARAMETER6   P_DCLTN_STA_CD     حالة البيان 5 / 4 (فاضي = الكل، ويمشي فرع الحالة 5)
    --   P_PARAMETER7   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER8   P_REPORT_NO        رقم التقرير
    -- FROM / الربط زي الـ RDF و whereord بتاع CHECK_VAL بالحرف: حالة <> 5 = ربط خارجي بس، فاضي أو 5 = + COLL_ORDERS (لو فيه تاريخ تسديد) + الحاويات اللي ما خرجتش من البوابة (DCLTN_GATE_TRANS نوع 2 / 3).
    -- مقارنة التواريخ نص YYYY-MM-MI زي Forms بالظبط.
    -- من غير DISTINCT زي الـ RDF؛ ORDER BY CNTNR_MRK DESC.
    -- V_DCLTN_NBR / V_CNTNR_MRK = عدد السطور (count) زي الـ RDF.
    -- CF_GRP = فترة التسديد. CF_CG$G_DET_G / CG$SuppressFrame مالهمش أثر. BeforeReport (ALTER SESSION) مش لازم.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;

    FUNCTION ARD_SPSS8811 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER7   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER8   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8811_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8811_ARD FOR LIB_APX_USR.SPSS8811_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8811_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8811_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8811_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8811_ARD TO CUSTOMS;
