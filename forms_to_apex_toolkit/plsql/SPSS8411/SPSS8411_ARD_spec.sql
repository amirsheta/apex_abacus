-- =============================================================================
-- Package     : SPSS8411_ARD   (report SPSS8411.rdf "تقرير بوالص تخص وكيل الشحن / مالك على رحلة" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8411.xml (Oracle Reports, data source CG$Q_VSSL_BL_ITEMS (VSSL_BL_ITEMS, VSSL_BLS, VSSL_MFSTS, SHIPS, SHPG_AGNTS, BL_OWNERS (+), FORIEGN_PORTS, COUNTRIES, PKG_TYPES, VSSL_CNTNRS (+), CNTNR_TYPES (+), CG_REF_CODES (+) x2))
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8411 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8411 through SPSS8411.PRINT_SPSS8411_ARD (ardpdf link; plsql/SPSS8411/spss8411_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-10      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8411_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8411_ARD';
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
    --   P_PARAMETER2   P_STA_CD           البوالص المطلوبة: 1 مفتحات / 2 متروكات / 3 الاتنين
    --   P_PARAMETER3   P_OWNER_NAME       اسم المالك (LIKE زي ما اتكتب، من غير % زيادة)
    --   P_PARAMETER4   P_SHPG_AGNT_NBR    رقم وكيل الشحن (الوكيل الملاحي للمانفيست)
    --   P_PARAMETER5   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER6   P_REPORT_NO        رقم التقرير
    -- الفلتر زي الـ RDF بالحرف، ومعاه الشرط الثابت VB.MFST_TYPE = 1 AND VB.BL_STA_CD IN (0,1): اختيار «متروكات» (2) مش بيرجع حاجة و«الاتنين» (3) = «مفتحات» (spec D2، محتاج قرار).
    -- OWNER_NAME LIKE من غير % (مطابقة كاملة إلا لو المستخدم كتب %) - زي الـ RDF (spec D3).
    -- وكيل الشحن = L_SHAG (الوكيل الملاحي للمانفيست VM.SHPG_AGNT_NBR) زي الـ RDF، مش VB.SHPG_AGNT_NBR.
    -- الترتيب: الـ RDF ORDER BY ITEM_SEQ بس والمجموعات بتتكسر على المانفيست والبوليصة؛ هنا المانفيست ثم BL_SEQ ثم ITEM_SEQ (spec D6).
    -- BeforeReport (ALTER SESSION NLS_DATE_FORMAT) مش لازم: التواريخ بتتكتب بـ TO_CHAR صريح.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;

    FUNCTION ARD_SPSS8411 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8411_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8411_ARD FOR LIB_APX_USR.SPSS8411_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8411_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8411_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8411_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8411_ARD TO CUSTOMS;
