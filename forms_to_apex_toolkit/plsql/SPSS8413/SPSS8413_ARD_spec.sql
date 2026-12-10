-- =============================================================================
-- Package     : SPSS8413_ARD   (report SPSS8413.rdf "طباعة إشعار لمالك بوليصة مفتحة بالجمرك" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8413.xml (Oracle Reports, data source CG$Q_VSSL_BL_ITEMS (VSSL_BL_ITEMS, VSSL_BLS, VSSL_MFSTS, SHIPS, SHPG_AGNTS, BL_OWNERS (+), FORIEGN_PORTS, COUNTRIES, PKG_TYPES, VSSL_CNTNRS (+), CNTNR_TYPES (+), CG_REF_CODES (+) x2))
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8413 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8413 through SPSS8413.PRINT_SPSS8413_ARD (ardpdf link; plsql/SPSS8413/spss8413_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-10      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8413_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8413_ARD';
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
    --   P_PARAMETER1   P_CURR_PORT_CD     جمرك المستخدم (اسم الجمرك في الهيدر وفي «مدير عام جمرك»)
    --   P_PARAMETER2   P_MFST_PORT_CD     جمرك المانفيست (P_PORT_CD في الشاشة)
    --   P_PARAMETER3   P_MFST_NBR         رقم المانفيست
    --   P_PARAMETER4   P_MFST_DT          تاريخ المانفيست هجري YYYY-MM-MI
    --   P_PARAMETER5   P_BL_SEQ           مسلسل البوليصة
    --   P_PARAMETER6   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER7   P_REPORT_NO        رقم التقرير
    -- الـ FROM / WHERE زي CG$Q_VSSL_BL_ITEMS بالحرف (VB.MFST_TYPE = 1 ثابت، P_MFST_TYPE متعلق في الـ RDF)؛ تاريخ المانفيست بيتقارن باليوم والـ BL_SEQ كنص (TO_CHAR) عشان القيمة المكتوبة باليد.
    -- الخطاب: الهيدر والبيانات والأصناف والـ «المكرم / العنوان» والنص ثابت والتوقيع والصور زي ترتيب الـ RDF؛ عمود «ملاحظات» فاضي زي الـ RDF.
    -- BeforeReport (ALTER SESSION NLS_DATE_FORMAT) مش لازم: التواريخ بتتكتب بـ TO_CHAR صريح.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;

    FUNCTION ARD_SPSS8413 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER7   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8413_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8413_ARD FOR LIB_APX_USR.SPSS8413_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8413_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8413_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8413_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8413_ARD TO CUSTOMS;
