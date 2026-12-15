-- =============================================================================
-- Package     : SPSS8423_ARD   (report SPSS8423.rdf "تقرير بوالص رحلات النقل التي مر على تفريغها أكثر من عدد أيام" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8423.xml (Oracle Reports, data source CG$Q_DLVRD_ITEMS (SHPMTS_TRNFR_LETRS, SHPMTS_TRNFR_ITEMS, SHPMTS_TRNFR_MFSTS, SD_PORTS x2, CG_REF_CODES x3, COUNTRIES, FORIEGN_PORTS, BL_OWNERS (+), SHIPS, SHPG_AGNTS (+), VSSL_MFSTS, VSSL_BLS, CNTNR_TYPES (+), VSSL_CNTNRS (+), VSSL_BL_ITEMS) + &P_STA_CD1 / &P_ADD_WHERE + CF_CG$G_DET_G)
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8423 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8423 through SPSS8423.PRINT_SPSS8423_ARD (ardpdf link; plsql/SPSS8423/spss8423_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-15      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8423_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8423_ARD';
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
    --   P_PARAMETER1   P_CURR_PORT_CD2    جمرك المصدر (P_PORT_CD في الشاشة أو جمرك المستخدم)
    --   P_PARAMETER2   P_STA_CD           البوالص المطلوبة 1..6 (بديل &P_STA_CD1 و &P_ADD_WHERE)
    --   P_PARAMETER3   P_COUNT_NUM        عدد الأيام (العنوان الفرعي V_TIT)
    --   P_PARAMETER4   P_UNLD_DT          تاريخ اليوم الهجري ناقص عدد الأيام 'YYYY-MM-MI'
    --   P_PARAMETER5   P_CURR_PORT_CD     جمرك المستخدم (اسم الجمرك في الهيدر بس، 99 = فاضي)
    --   P_PARAMETER6   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER7   P_REPORT_NO        رقم التقرير
    -- &P_STA_CD1 و &P_ADD_WHERE (نص SQL بيتبني في CHECK_VAL) اتكتبوا شروط بـ bind على P_STA_CD بنفس القيم: 1 (0,1,21,24) / 2 (2,22) / 3 (الكل) / 4 (0,1,21) / 5 و 6 حالة 24 + EXISTS إذن تسليم بدون بيان / ببيان مش 9.
    -- شرط التاريخ: الـ RDF بيخفي الرحلة في format trigger R_CG$G_MAS_G1 لما VYG_UNLD_DT مش أقل من P_UNLD_DT؛ هنا الشرط STL.VYG_UNLD_DT < P_UNLD_DT في الكويري نفسه (نفس نتيجة العدّ في الشاشة).
    -- الجمرك: الكويري في الـ RDF من غير شرط جمرك (VB.PORT_CD = :P_CURR_PORT_CD2 متعلّق) والعدّ في الشاشة VB.PORT_CD BETWEEN 1 AND 100؛ هنا VB.PORT_CD = P_CURR_PORT_CD2 في الاتنين لأن CF_CG$G_DET_G بيدوّر إذن التسليم بالجمرك ده - spec D2.
    -- CF_CG$G_DET_G (إذن التسليم / البيان لكل صنف لما BL_STA_CD = 24، الفرع حسب P_STA_CD) اتنفذ جوه اللوب بنفس الـ SELECT والـ EXCEPTION WHEN OTHERS.
    -- الترتيب: الـ ORDER BY متعلّق في الـ RDF؛ هنا مرتب بمفاتيح الجروبات (الرحلة، المانفيست، البوليصة، الصنف) عشان الـ breaks.
    -- BeforeReport (ALTER SESSION NLS_DATE_FORMAT) مش لازم: التواريخ بتتكتب بـ TO_CHAR صريح.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;

    FUNCTION ARD_SPSS8423 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER7   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8423_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8423_ARD FOR LIB_APX_USR.SPSS8423_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8423_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8423_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8423_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8423_ARD TO CUSTOMS;
