-- =============================================================================
-- Package     : SPSS8160_ARD   (report SPSS8160.rdf "تقرير ملخص محتويات المنافست" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8160.xml (Oracle Reports, data source CG$Q_MFST_FRAMES (MFST_FRAMES, VSSL_MFSTS, SHIPS, COUNTRIES, SHPG_AGNTS x2) + CF_1 (CG_REF_CODES MFST_TYPES))
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8160 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8160 through SPSS8160.PRINT_SPSS8160_ARD (ardpdf link; plsql/SPSS8160/spss8160_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-09      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8160_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8160_ARD';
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
    --   P_PARAMETER1   P_CURR_PORT_CD     جمرك المانفيست (P_PORT_CD أو جمرك المستخدم)
    --   P_PARAMETER2   P_MFST_TYPE        نوع المانفيست
    --   P_PARAMETER3   P_MFST_NBR         رقم المانفيست
    --   P_PARAMETER4   P_MFST_DT          تاريخ المانفيست 'YYYY-MM-MI' (الفورم بيبعته 'MI-MM-RRRR')
    --   P_PARAMETER5   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER6   P_REPORT_NO        رقم التقرير
    -- الفلتر زي الـ RDF: الجمرك + النوع + الرقم + تاريخ المانفيست؛ التاريخ بيتقارن باليوم (YYYY-MM-MI) زي باقي تقارير SPSS81xx، لأن الـ RDF بيقارن VM.MFST_DT = :P_MFST_DT بعد قراءة الماسك MI-MM-RRRR (spec D4).
    -- عمود «رمز وكيل الشحن» في جدول الوكلاء بيعرض VM.SHPG_AGNT_NBR (الوكيل الملاحي) زي الـ layout بالحرف، مش MF.SHPG_AGNT_NBR (spec D7).
    -- كل الربط inner زي الـ RDF؛ ترتيب الصفوف من غير ORDER BY في الـ RDF: هنا MF.SHPG_AGNT_NBR (spec D8).
    -- BeforeReport (ALTER SESSION NLS_DATE_FORMAT) مش لازم: التواريخ بتتكتب بـ TO_CHAR صريح.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;

    FUNCTION ARD_SPSS8160 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8160_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8160_ARD FOR LIB_APX_USR.SPSS8160_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8160_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8160_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8160_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8160_ARD TO CUSTOMS;
