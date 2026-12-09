-- =============================================================================
-- Package     : SPSS8191_ARD   (report SPSS8191.rdf "تقرير بوالص المانفيست وأذونات التسليم والبيانات" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8191.xml (Oracle Reports, data source CG$Q_DLVRD_ITEMS (VSSL_MFSTS, VSSL_BLS, VSSL_BL_ITEMS, VSSL_CNTNRS, CNTNR_TYPES, BL_OWNERS, SHIPS, SHPG_AGNTS, FORIEGN_PORTS, COUNTRIES, CG_REF_CODES x3, SEA_DLVY_ITEMS, SEA_DLVY_ORDERS, DECLARATIONS, DCLTN_STATUS))
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8191 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8191 through SPSS8191.PRINT_SPSS8191_ARD (ardpdf link; plsql/SPSS8191/spss8191_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-09      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8191_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8191_ARD';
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
    --   P_PARAMETER1   P_CURR_PORT_CD     جمرك المانفيست (NVL(P_PORT_CD, P_CURR_PORT_CD) في الشاشة)
    --   P_PARAMETER2   P_MFST_NBR         رقم المانفيست
    --   P_PARAMETER3   P_MFST_DT          تاريخ المانفيست 'YYYY-MM-MI' (الفورم بيبعته 'MI-MM-YYYY')
    --   P_PARAMETER4   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER5   P_REPORT_NO        رقم التقرير
    -- الفلتر زي الـ RDF: الجمرك + الرقم + تاريخ المانفيست (باليوم YYYY-MM-MI زي باقي SPSS81xx) + VB.MFST_TYPE = 1 ثابت (spec D4). P_STA_CD / P_STA_CD1 / P_ADD_WHERE / P_COUNT_NUM / P_UNLD_DT موجودين في الـ RDF ومش مستخدمين في الاستعلام (spec D6).
    -- الربط زي الـ RDF: أذن التسليم والبيان وحالته والحاوية والمالك outer؛ الوكيل الملاحي والباخرة وميناء / بلد الشحن ومرحلة البوليصة inner.
    -- كسر البوليصة على BL_SEQ بس (الـ RDF بيحط ITEM_GDS_DESC في جروب البوليصة؛ هنا الوصف في سطر الصنف - spec D9)؛ الترتيب BL_SEQ ثم ITEM_SEQ ثم أذن التسليم (الـ RDF من غير ORDER BY).
    -- CF_CG$G_DET_G كله comment (بيرجع NULL)؛ V_TIT مش معروض في الـ layout؛ BeforeReport (NLS_DATE_FORMAT) مش لازم.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;

    FUNCTION ARD_SPSS8191 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8191_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8191_ARD FOR LIB_APX_USR.SPSS8191_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8191_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8191_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8191_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8191_ARD TO CUSTOMS;
