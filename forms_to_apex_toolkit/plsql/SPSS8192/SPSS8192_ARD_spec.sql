-- =============================================================================
-- Package     : SPSS8192_ARD   (report SPSS8192.rdf "تقرير البوالص الزيادة خلال فترة" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8192.xml (Oracle Reports, data source Q_1 (MFST_FRAMES, VSSL_MFSTS, SHIPS, SHPG_AGNTS) + CF_EXCESS_MFST / CS_1 / CS_2 / CF_date / CF_title_shp_ag)
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8192 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8192 through SPSS8192.PRINT_SPSS8192_ARD (ardpdf link; plsql/SPSS8192/spss8192_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-09      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8192_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8192_ARD';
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
    --   P_PARAMETER1   P_CURR_PORT_CD     الجمرك المختار أو جمرك المستخدم
    --   P_PARAMETER2   START_DT           الفترة من 'YYYY-MM-MI' (الفورم بيبعته 'MI-MM-RRRR')
    --   P_PARAMETER3   END_DT             الفترة إلى 'YYYY-MM-MI'
    --   P_PARAMETER4   P_MFST_NBR         رقم المانفيست (لو الفترة فاضية)
    --   P_PARAMETER5   P_MFST_DT          تاريخ المانفيست 'YYYY-MM-MI'
    --   P_PARAMETER6   P_SHIP_AGENT_NBR   وكيل الشحن (فاضي = كل الوكلاء)
    --   P_PARAMETER7   P_SHMNT_AGNT_NAME  اسم وكيل الشحن (CF_title_shp_ag)
    --   P_PARAMETER8   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER9   P_REPORT_NO        رقم التقرير
    -- الفلتر زي الـ RDF بالحرف: الفترة (START_DT و END_DT) أو مانفيست واحد (START_DT فاضي)، نوع المانفيست ثابت 1، MFST_NBR > 0 في الفترة، EXCESS_BLS > 0، الوكيل NVL. التواريخ بتتقارن على اليوم (YYYY-MM-MI) زي باقي تقارير SPSS81xx (الـ RDF بيقرا الماسك MI-MM-RRRR).
    -- P_MFST_TYPE اللي الفورم بيبعته (1) مش معامل: الـ RDF بيكتب MFST_TYPE = 1 ثابت.
    -- الترتيب: الوكيل (جروب G_SHPG_AGNT_NBR) ثم VM.MFST_DT, VM.MFST_NBR زي ORDER BY الـ RDF.
    -- CS_1 = عدد المانفيستات اللي فيها زيادة (CF_EXCESS_MFST) و CS_2 = مجموع EXCESS_BLS لكل وكيل؛ R_1 / M_1 (CS_2 = 0) و R_2 (EXCESS_BLS = 0) مش بيحصلوا لأن الـ WHERE فيه EXCESS_BLS > 0.
    -- BeforeReport (ALTER SESSION NLS_DATE_FORMAT) مش لازم: التواريخ بتتكتب بـ TO_CHAR صريح.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;

    FUNCTION ARD_SPSS8192 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER7   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER8   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER9   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8192_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8192_ARD FOR LIB_APX_USR.SPSS8192_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8192_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8192_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8192_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8192_ARD TO CUSTOMS;
