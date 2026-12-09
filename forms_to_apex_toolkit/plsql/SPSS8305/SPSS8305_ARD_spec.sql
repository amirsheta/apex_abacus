-- =============================================================================
-- Package     : SPSS8305_ARD   (report SPSS8305.rdf "تقرير بجميع طلبات التخزين في الايداع خلال فترة" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8305.xml (Oracle Reports, data source CG$Q_STRG_ITEMS (BA_STRG_REQS, BA_STRG_REQ_ITEMS, PKG_TYPES, SHIPS, VSSL_MFSTS, VSSL_BLS, CNTNR_TYPES, VSSL_CNTNRS, VSSL_BL_ITEMS, SEA_GOODS_TYPES) + CG$CF_GOODS_ORIGIN / CG$CF_STRG_DIRECTION (CG_REF_CODES) / CF_1)
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8305 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8305 through SPSS8305.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS8305/spss8305_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-10      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8305_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8305_ARD';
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
    --   P_PARAMETER4   IMPR_NBR           رقم المستورد (كان جوه P_ADD_WHERE - spec D2)
    --   P_PARAMETER5   OWNER_NAME         جزء من اسم المالك (كان جوه P_ADD_WHERE - spec D2)
    --   P_PARAMETER6   P_CURR_PORT_CD     جمرك المستخدم (اسم الجمرك في رأس التقرير)
    --   P_PARAMETER7   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER8   P_REPORT_NO        رقم التقرير
    -- الـ FROM / WHERE زي CG$Q_STRG_ITEMS بالحرف؛ &P_ADD_WHERE (نص SQL فيه رقم المستورد أو اسم المالك متلزق) اتحول لشرطين bind (spec D2). من غير فلتر جمرك زي الأصل (spec D5).
    -- CG$CF_GOODS_ORIGIN / CG$CF_STRG_DIRECTION بالكود الأصلي + NO_DATA_FOUND -> NULL. CF_1 = عنوان الفترة.
    -- الترتيب = ترتيب الـ break (الطلب، البوليصة، الصنف)؛ الـ RDF من غير ORDER BY.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;
    FUNCTION CG$CF_GOODS_ORIGIN (P_GOODS_ORIGIN_CD NUMBER) RETURN VARCHAR2;
    FUNCTION CG$CF_STRG_DIRECTION (P_STRG_DIRECTION_CD NUMBER) RETURN VARCHAR2;

    FUNCTION ARD_SPSS8305 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER7   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER8   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8305_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8305_ARD FOR LIB_APX_USR.SPSS8305_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8305_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8305_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8305_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8305_ARD TO CUSTOMS;
