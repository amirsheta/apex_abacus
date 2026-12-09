-- =============================================================================
-- Package     : SPSS8190_ARD   (report SPSS8190.rdf "تقرير المانفيستات المسجلة" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8190.xml (Oracle Reports, data source Q_1 (VSSL_MFSTS, MFST_FRAMES, SHIPS, SHPG_AGNTS x2, MSG_HDRS (+) SEACRR) + MFST_STATUS / MFST_TYPE_MEAN / CF_ACTL_BLS / CF_ACTL_CNTNRS / CF_TITLE / G_START_DT / G_END_DATE)
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8190 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8190 through SPSS8190.PRINT_SPSS8190_ARD (ardpdf link; plsql/SPSS8190/spss8190_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-09      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8190_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8190_ARD';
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
    --   P_PARAMETER2   START_DT           الفترة من 'YYYY-MM-MI' (الفورم بيبعته 'MI-MM-YYYY')
    --   P_PARAMETER3   END_DT             الفترة إلى 'YYYY-MM-MI'
    --   P_PARAMETER4   P_MFST_TYPE        نوع المانفيست (فاضي = كل الأنواع)
    --   P_PARAMETER5   P_REPORT_NO        رقم التقرير
    -- الفلتر زي الـ RDF بالحرف: الفترة (BETWEEN) + النوع NVL؛ مفيش فلتر على الجمرك (الـ RDF مالوش، P_CURR_PORT_CD للهيدر بس - spec D3). التاريخ بيتقارن على اليوم (YYYY-MM-MI) زي باقي تقارير SPSS81xx.
    -- العنوان ثابت زي الـ RDF (B_31 «تقرير المانفيستات المسجلة») وتحته CF_TITLE [نوع المانفيست]؛ P_MODULE_NAME مش بيتطبع في الـ RDF فمش معامل هنا.
    -- MSG_HDRS (+) بنوع SEACRR: مانفيست ليه أكتر من رسالة بيتكرر مرة لكل رسالة زي الـ RDF (MSG_ID في جروب المانفيست - spec D7).
    -- MFST_STATUS / MFST_TYPE_MEAN بـ scalar subquery: كود مش موجود في CG_REF_CODES = خانة فاضية بدل خطأ الـ formula (SELECT INTO).
    -- مسلسل = CUONTER (count على مستوى التقرير = رقم المانفيست في الترتيب).
    -- BeforeReport (ALTER SESSION NLS_DATE_FORMAT) مش لازم: التواريخ بتتكتب بـ TO_CHAR صريح.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;

    FUNCTION ARD_SPSS8190 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8190_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8190_ARD FOR LIB_APX_USR.SPSS8190_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8190_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8190_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8190_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8190_ARD TO CUSTOMS;
