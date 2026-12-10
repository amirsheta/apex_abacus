-- =============================================================================
-- Package     : SPSS8312_ARD   (report SPSS8312.rdf "تفاصيل بيانات التصدير من منطقة الايداع" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8312.xml (Oracle Reports, data source Q_1 (DECLARATIONS, VSSL_BLS, VSSL_BL_ITEMS, BL_ITEM_ENTRIES, BA_OUT_ITEMS, BA_STRG_REQ_ITEMS) > Q_2 (DCLTN_ITEMS, HARMONIZED_TARIFF) + IMPR_NAME / GOODS_ORIGN / OWNER_NAME / CTRY_NAME / INV_MSR_NAME)
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8312 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8312 through SPSS8312.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS8312/spss8312_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-10      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8312_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8312_ARD';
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
    --   P_PARAMETER1   START_DT           من تاريخ هجري 'YYYY-MM-MI' (فاضي = مفيش صفوف زي BETWEEN في الـ RDF)
    --   P_PARAMETER2   END_DT             إلى تاريخ هجري 'YYYY-MM-MI'
    --   P_PARAMETER3   P_FINAL_TARIFF_CD  بند التعرفة (بداية البند LIKE، فاضي = الكل)
    --   P_PARAMETER4   P_CHPT_CODE        رقم الفصل (فاضي = الكل)
    --   P_PARAMETER5   P_IMPR_NBR         رقم المستورد (فاضي = الكل)
    --   P_PARAMETER6   P_CURR_PORT_CD     جمرك المستخدم (فلتر البيانات + اسم الجمرك في رأس التقرير)
    --   P_PARAMETER7   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER8   P_REPORT_NO        رقم التقرير
    -- Q_1 و Q_2 بالـ FROM / WHERE بتاعتهم من الـ RDF؛ الـ link (PORT_CD, DCLTN_ISN) بقى شرط في Q_2.
    -- الفترة: DCLTN_DT BETWEEN START_DT AND END_DT اتكتبت مقارنة نص YYYY-MM-MI (اليوم كله داخل - spec D4).
    -- السجل اللي مالوش أصناف ما بيتطبعش (CS_COUNT = 0 -> R_G_FINAL_TARIFF_CD1FormatTrig FALSE).
    -- الصيغ (IMPR_NAME, GOODS_ORIGN, OWNER_NAME, CTRY_NAME, INV_MSR_NAME) بالكود الأصلي + أي خطأ -> NULL.
    -- ترتيب Q_1 زي الـ RDF (DCLTN_TYPE_CD, رقم البيان, التاريخ)؛ Q_2 من غير ORDER BY في الـ RDF -> FINAL_TARIFF_CD.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;
    FUNCTION IMPR_NAMEFormula (P_IMPR_NBR VARCHAR2, P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;
    FUNCTION GOODS_ORIGNFormula (P_CURR_PORT_CD VARCHAR2, P_STRG_REQ_NBR NUMBER, P_STRG_REQ_DT DATE) RETURN VARCHAR2;
    FUNCTION OWNER_NAMEFormula (P_CURR_PORT_CD VARCHAR2, P_STRG_REQ_NBR NUMBER, P_STRG_REQ_DT DATE) RETURN VARCHAR2;
    FUNCTION CTRY_NAMEFormula (P_CTRY_CD VARCHAR2) RETURN VARCHAR2;
    FUNCTION INV_MSR_NAMEFormula (P_INV_MSR_UNIT VARCHAR2) RETURN VARCHAR2;

    FUNCTION ARD_SPSS8312 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER7   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER8   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8312_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8312_ARD FOR LIB_APX_USR.SPSS8312_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8312_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8312_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8312_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8312_ARD TO CUSTOMS;
