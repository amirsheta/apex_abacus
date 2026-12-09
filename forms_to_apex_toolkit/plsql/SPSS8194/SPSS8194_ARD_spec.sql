-- =============================================================================
-- Package     : SPSS8194_ARD   (report SPSS8194.rdf "تقرير بالحاويات الواردة بالجمرك ولم تفسح" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8194.xml (Oracle Reports, data source CG$Q_REPKG_ITEMS (VSSL_CNTNRS, VSSL_BL_ITEMS (+), SEA_DLVY_ITEMS (+), SEA_DLVY_ORDERS (+), DECLARATIONS (+), SHPG_AGNTS) + CF_1 / CS_1)
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8194 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8194 through SPSS8194.PRINT_SPSS8194_ARD (ardpdf link; plsql/SPSS8194/spss8194_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-09      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8194_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8194_ARD';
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
    --   P_PARAMETER1   P_CURR_PORT_CD     جمرك المستخدم (اسم الجمرك في الهيدر بس: الـ RDF مالوش فلتر جمرك - spec D3)
    --   P_PARAMETER2   CG$P_START_DATE    الفترة من 'YYYY-MM-MI' (فاضي = من غير حد)
    --   P_PARAMETER3   CG$P_END_DATE      الفترة إلى 'YYYY-MM-MI' (فاضي = من غير حد)
    --   P_PARAMETER4   P_STA_CD           مربوط بـ: 1 = غير مرتبطة ببيان، 2 = غير مرتبطة ببوليصة، 4 = الكل
    --   P_PARAMETER5   LE                 مكان الحرف في الكود (2 للحالة 1 / 2، 1 للحالة 4 - PU CHECK_VAL)
    --   P_PARAMETER6   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER7   P_REPORT_NO        رقم التقرير
    -- الفلتر زي الـ RDF بالحرف: SUBSTR(NVL2(BL_SEQ, NVL2(DCLTN_ISN, 43, 41), 42), LE, 1) = P_STA_CD؛ مانفيست وارد (MFST_TYPE 1)، الحاوية مش مفسوحة (CNTNR_STA_CD <> 1)، الفترة على NVL(DO_ISS_DT, MFST_DT) باليوم (YYYY-MM-MI).
    -- مفيش فلتر جمرك (AND VCT.PORT_CD = :P_CURR_PORT_CD متعلّق في الـ RDF): التقرير لكل الجمارك زي الأصل - spec D3.
    -- م = CS_1 (count على مستوى التقرير). CF_1 = الفترة تحت العنوان.
    -- نصوص عناوين الأعمدة فاضية في الـ XML: العناوين من أسماء الأعمدة - spec D5.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;

    FUNCTION ARD_SPSS8194 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER7   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8194_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8194_ARD FOR LIB_APX_USR.SPSS8194_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8194_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8194_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8194_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8194_ARD TO CUSTOMS;
