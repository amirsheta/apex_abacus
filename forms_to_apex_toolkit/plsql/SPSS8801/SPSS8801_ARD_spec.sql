-- =============================================================================
-- Package     : SPSS8801_ARD   (report SPSS8801.rdf "تقرير البيانات الجمركية وحاوياتها" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8801.xml (Oracle Reports, data source Q_1 + &whereord (CHECK_VAL, status <> 5 / empty or 5 -> two cursors, binds) + V_TIT / CF_GRP / V_DCLTN_NBR / V_CNTNR_MRK)
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8801 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8801 through SPSS8801.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS8801/spss8801_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-15      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8801_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8801_ARD';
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
    --   P_PARAMETER1   P_CURR_PORT_CD     الجمرك (لاسم الجمرك في رأس التقرير بس؛ الاستعلام مش بيفلتر بالجمرك)
    --   P_PARAMETER2   START_DT           من تاريخ بيان 'YYYY-MM-MI' (إجباري)
    --   P_PARAMETER3   END_DT             إلى تاريخ بيان 'YYYY-MM-MI' (إجباري)
    --   P_PARAMETER4   P_DCLTN_STA_CD     حالة البيان (فاضي = الكل، ويمشي فرع الحالة 5)
    --   P_PARAMETER5   P_GRP_ID           مجموعة المعاينة (فاضي = الكل)
    --   P_PARAMETER6   P_LIC_TYPE         نوع رخصة المخلص (فاضي = الكل)
    --   P_PARAMETER7   P_LIC_NBR          رقم الرخصة (فاضي = الكل)
    --   P_PARAMETER8   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER9   P_REPORT_NO        رقم التقرير
    -- FROM / الربط زي الـ RDF و whereord بتاع CHECK_VAL (KEY-F5) بالحرف: حالة <> 5 = ربط داخلي، فاضي أو 5 = ربط خارجي + الحاويات اللي ما خرجتش من البوابة (DCLTN_GATE_TRANS نوع 2 / 3).
    -- ORDER BY DCLTN_DCLTN_DT DESC زي الـ RDF + DCLTN_ISN و CNTNR_MRK عشان حاويات البيان الواحد تفضل جنب بعض.
    -- V_DCLTN_NBR = عدد البيانات، V_CNTNR_MRK = عدد علامات الحاويات (مش فاضية) في آخر التقرير.
    -- CF_GRP = مجموعة المعاينة + المخلص (BRKR_MSTR بجمرك P_CURR_PORT_CD لو نوع الرخصة 1 وإلا 99).
    -- CF_CG$G_DET_G / CG$SuppressFrame مالهمش أثر. BeforeReport (ALTER SESSION) مش لازم.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;

    FUNCTION ARD_SPSS8801 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER7   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER8   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER9   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8801_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8801_ARD FOR LIB_APX_USR.SPSS8801_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8801_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8801_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8801_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8801_ARD TO CUSTOMS;
