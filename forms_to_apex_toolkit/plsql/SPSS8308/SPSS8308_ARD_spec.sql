-- =============================================================================
-- Package     : SPSS8308_ARD   (report SPSS8308.rdf "تقرير حركات التخزين والإخراج بمنطقة الإيداع خلال فترة" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8308.xml (Oracle Reports, data source CG$Q_STRG_ITEMS (BA_STRG_REQS, PKG_TYPES, SHIPS, VSSL_MFSTS, VSSL_BLS, VSSL_BL_ITEMS, BA_STRG_REQ_ITEMS) > CG$Q_REPKG_ITEMS (BA_RPKG_RSLTD_ITEMS, BA_STRG_REQ_ITEMS, BA_REPKG_REQS, PKG_TYPES) > Q_1; Q_2 (BA_OUT_REQS, BA_OUT_ITEMS, SEA_DLVY_ITEMS, SEA_DLVY_ORDERS, DECLARATIONS, DCLTN_TYPES) + CG$CF_* formulas / CF_1)
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8308 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8308 through SPSS8308.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS8308/spss8308_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-10      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8308_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8308_ARD';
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
    -- الـ 4 queries (CG$Q_STRG_ITEMS / CG$Q_REPKG_ITEMS / Q_1 / Q_2) بالـ FROM / WHERE بتاعتها والـ links كـ binds (الشروط المكررة في الأصل اتشالت مرة واحدة). الفترة بصيغة RRRR-MM-MI زي الأصل (spec D4)، على STRG_REQ_DT للطلب و REPKG_REQ_DT للتغليف و OUT_REQ_DT للإخراج. من غير فلتر جمرك زي الأصل (spec D5).
    -- CG$CF_* بالكود الأصلي (parameters بدل الـ binds) + NO_DATA_FOUND -> NULL. CF_1 = عنوان الفترة.
    -- الـ break على طلب التخزين بقى بالجمرك + الرقم + التاريخ (الأصل من غير الجمرك - spec D6).
    -- الترتيب = ترتيب الـ break (طلب التخزين، البوليصة، الصنف المخزن)؛ الـ RDF من غير ORDER BY.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;
    FUNCTION CG$CF_GOODS_ORIGIN (P_GOODS_ORIGIN_CD NUMBER) RETURN VARCHAR2;
    FUNCTION CG$CF_STRG_DIRECTION (P_STRG_DIRECTION_CD NUMBER) RETURN VARCHAR2;
    FUNCTION CG$CF_RPKG_QTY_SUM (P_PORT_CD VARCHAR2, P_STRG_REQ_NBR NUMBER, P_STRG_REQ_DT DATE, P_STRD_ITEM_SEQ NUMBER, P_START_DT DATE, P_END_DT DATE) RETURN NUMBER;
    FUNCTION CG$CF_OUT_PKGS_QTY_SUM (P_PORT_CD VARCHAR2, P_STRG_REQ_NBR NUMBER, P_STRG_REQ_DT DATE, P_STRD_ITEM_SEQ NUMBER, P_START_DT DATE, P_END_DT DATE) RETURN NUMBER;
    FUNCTION CG$CF_OUT_RPKG_SUM (P_PORT_CD VARCHAR2, P_STRG_REQ_NBR NUMBER, P_STRG_REQ_DT DATE, P_STRD_ITEM_SEQ NUMBER, P_RSLTD_ITEM_SEQ NUMBER, P_START_DT DATE, P_END_DT DATE) RETURN NUMBER;

    FUNCTION ARD_SPSS8308 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8308_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8308_ARD FOR LIB_APX_USR.SPSS8308_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8308_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8308_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8308_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8308_ARD TO CUSTOMS;
