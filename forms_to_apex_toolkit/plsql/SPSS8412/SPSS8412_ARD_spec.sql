-- =============================================================================
-- Package     : SPSS8412_ARD   (report SPSS8412.rdf "تقرير البوالص التي مر على تفريغها أكثر من عدد أيام" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8412.xml (Oracle Reports, data source CG$Q_DLVRD_ITEMS (VSSL_BL_ITEMS, VSSL_BLS, VSSL_MFSTS, SHIPS, SHPG_AGNTS, BL_OWNERS (+), FORIEGN_PORTS, COUNTRIES, VSSL_CNTNRS (+), CNTNR_TYPES (+), CG_REF_CODES x3) + CF_CG$G_DET_G (SEA_DLVY_ITEMS, SEA_DLVY_ORDERS, DECLARATIONS, DCLTN_STATUS))
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8412 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8412 through SPSS8412.PRINT_SPSS8412_ARD (ardpdf link; plsql/SPSS8412/spss8412_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-10      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8412_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8412_ARD';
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
    --   P_PARAMETER1   P_CURR_PORT_CD     الجمرك (NVL(P_PORT_CD, P_CURR_PORT_CD) في الشاشة)
    --   P_PARAMETER2   P_STA_CD           البوالص المطلوبة 1..6 (بدل الـ lexicals P_STA_CD1 / P_ADD_WHERE)
    --   P_PARAMETER3   P_COUNT_NUM        عدد الأيام (للعنوان الفرعي V_TIT)
    --   P_PARAMETER4   P_MFST_NBR         رقم المانفيست (اختياري)
    --   P_PARAMETER5   P_MFST_DT          تاريخ المانفيست هجري YYYY-MM-MI (اختياري)
    --   P_PARAMETER6   P_UNLD_DT          تاريخ اليوم الهجري ناقص عدد الأيام YYYY-MM-MI
    --   P_PARAMETER7   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER8   P_REPORT_NO        رقم التقرير
    -- الـ lexical &P_STA_CD1 و &P_ADD_WHERE اتحولوا لفروع P_STA_CD بـ binds (من غير SQL ديناميكي)، نفس الشروط اللي كانت الشاشة بتبعتها.
    -- فلتر التاريخ والموقع زي الـ RDF بالحرف: TO_CHAR(BL_UNLD_DT) <= TO_CHAR(P_UNLD_DT) و STRG_LOC_CD NOT IN (3,4,5)؛ العدّ في الشاشة اتوحّد عليه (spec D2 / D3، قرار 2026-12-10).
    -- CF_CG$G_DET_G (إذن التسليم / البيان لكل صنف لما BL_STA_CD = 4) اتنفذ جوه اللوب بنفس الـ SELECT والـ EXCEPTION WHEN OTHERS (صنف ليه أكتر من إذن = خانات فاضية زي الـ RDF).
    -- الترتيب: الـ RDF من غير ORDER BY؛ هنا المانفيست ثم BL_SEQ ثم ITEM_SEQ (spec D6).
    -- BeforeReport (ALTER SESSION NLS_DATE_FORMAT) مش لازم: التواريخ بتتكتب بـ TO_CHAR صريح.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;

    FUNCTION ARD_SPSS8412 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER7   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER8   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8412_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8412_ARD FOR LIB_APX_USR.SPSS8412_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8412_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8412_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8412_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8412_ARD TO CUSTOMS;
