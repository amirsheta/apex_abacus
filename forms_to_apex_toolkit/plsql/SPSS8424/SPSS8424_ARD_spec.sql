-- =============================================================================
-- Package     : SPSS8424_ARD   (report SPSS8424.rdf "تقرير بوالص تخص وكيل الشحن / مالك على رحلة" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8424.xml (Oracle Reports, data source CG$Q_VSSL_BL_ITEMS (SHPMTS_TRNFR_LETRS, SHPMTS_TRNFR_ITEMS, SHPMTS_TRNFR_MFSTS, SD_PORTS x2, SHPG_AGNTS, SHIPS, VSSL_MFSTS, BL_OWNERS (+), COUNTRIES, FORIEGN_PORTS, VSSL_BLS, PKG_TYPES, CNTNR_TYPES (+), VSSL_CNTNRS (+), VSSL_BL_ITEMS) + CF_PORT_MANAGER)
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8424 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8424 through SPSS8424.PRINT_SPSS8424_ARD (ardpdf link; plsql/SPSS8424/spss8424_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-15      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8424_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8424_ARD';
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
    --   P_PARAMETER1   P_CURR_PORT_CD     جمرك المستخدم (اسم الجمرك في الهيدر وفي «مدير عام جمرك»)
    --   P_PARAMETER2   P_CURR_PORT_CD2    جمرك المصدر (P_PORT_CD في الشاشة أو جمرك المستخدم)
    --   P_PARAMETER3   P_VYG_NBR          رقم رحلة النقل
    --   P_PARAMETER4   P_VYG_DT           تاريخ الرحلة هجري YYYY-MM-MI
    --   P_PARAMETER5   P_VYG_MFST_NBR     رقم مانفيست القطار
    --   P_PARAMETER6   P_VYG_MFST_DT      تاريخ مانفيست القطار هجري YYYY-MM-MI
    --   P_PARAMETER7   P_BL_SEQ           مسلسل البوليصة
    --   P_PARAMETER8   P_OWNER_ADDRESS    عنوان المالك من الشاشة (F_OWNER_ADRS: لو مش فاضي بيحل محل OWNER_ADRS)
    --   P_PARAMETER9   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER10  P_REPORT_NO        رقم التقرير
    -- الـ FROM / WHERE زي CG$Q_VSSL_BL_ITEMS بالحرف؛ التواريخ بتتقارن باليوم الهجري (TO_CHAR MI-MM-RRRR في الـ RDF) والـ BL_SEQ كنص (TO_CHAR) عشان القيمة المكتوبة باليد. نفس الشروط في عدّ الشاشة (SPSS8424.bl_count).
    -- الخطاب: الهيدر وبيانات الرحلة ومانفيست النقل وبيانات البوليصة والأصناف والـ «المكرم / العنوان» والنص (المادة 167) والتوقيع (CF_PORT_MANAGER من SC_PORT_SETTING) والصور زي ترتيب الـ RDF.
    -- BeforeReport (ALTER SESSION NLS_DATE_FORMAT) مش لازم: التواريخ بتتكتب بـ TO_CHAR صريح.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;

    FUNCTION ARD_SPSS8424 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER7   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER8   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER9   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER10  IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8424_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8424_ARD FOR LIB_APX_USR.SPSS8424_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8424_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8424_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8424_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8424_ARD TO CUSTOMS;
