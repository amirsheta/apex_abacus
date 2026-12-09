-- =============================================================================
-- Package     : SPSS8170_ARD   (report SPSS8170.rdf "تقرير البوالص الواردة من بلد أو ميناء شحن محدد" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8170.xml (Oracle Reports, data source Q_1 (VSSL_MFSTS, VSSL_BLS, VSSL_BL_ITEMS, VSSL_CNTNRS, CNTNR_TYPES, PKG_TYPES, BL_OWNERS, SHIPS, SHPG_AGNTS x2, FORIEGN_PORTS, COUNTRIES x2) + CF_1 / CF_2 / V_BILL_COUNT / V_CNTNR_COUNT)
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8170 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8170 through SPSS8170.PRINT_SPSS8170_ARD (ardpdf link; plsql/SPSS8170/spss8170_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-09      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8170_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8170_ARD';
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
    --   P_PARAMETER1   P_CURR_PORT_CD     جمرك المستخدم أو الجمرك المختار (اسم الجمرك في الهيدر بس)
    --   P_PARAMETER2   P_CTRY             بلد الشحن
    --   P_PARAMETER3   P_FRGN_PORT_CD     ميناء الشحن (اختياري)
    --   P_PARAMETER4   P_MFST_TYPE        نوع المانفيست
    --   P_PARAMETER5   P_MFST_NBR         رقم المانفيست (اختياري)
    --   P_PARAMETER6   START_DT           الفترة من 'YYYY-MM-MI'
    --   P_PARAMETER7   END_DT             الفترة إلى 'YYYY-MM-MI'
    --   P_PARAMETER8   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER9   P_REPORT_NO        رقم التقرير
    -- الفلتر زي الـ RDF بالحرف: البلد + الميناء + الرقم + النوع + الفترة؛ مفيش فلتر على الجمرك (الـ RDF مالوش، P_CURR_PORT_CD للهيدر بس - spec D3).
    -- شرط نهاية الفترة زي الـ RDF: (<= END_DT OR START_DT IS NULL)؛ من غير END_DT مع START_DT مفيش صفوف (spec D6).
    -- الـ RDF بيكسر المانفيست على MFST_NBR / MFST_DT بس؛ هنا الكسر بيضيف الجمرك عشان مانفيستين بنفس الرقم والتاريخ في جمركين ما يتدمجوش، والترتيب بيكمل بـ BL_SEQ / ITEM_SEQ (spec D7).
    -- V_BILL_COUNT / V_CNTNR_COUNT: عدد بوالص / حاويات المانفيست اللي بلدها P_CTRY زي الـ formulas.
    -- BeforeReport (ALTER SESSION NLS_DATE_FORMAT) مش لازم: التواريخ بتتكتب بـ TO_CHAR صريح.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;

    FUNCTION ARD_SPSS8170 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER7   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER8   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER9   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8170_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8170_ARD FOR LIB_APX_USR.SPSS8170_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8170_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8170_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8170_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8170_ARD TO CUSTOMS;
