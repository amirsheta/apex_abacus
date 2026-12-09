-- =============================================================================
-- Package     : SPSS8120_ARD   (report SPSS8120.rdf "استعلام وطباعة مانفيستات باخرة معينة" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8120.xml (Oracle Reports, data source Q_1 (VSSL_MFSTS, SHIPS, SHPG_AGNTS, COUNTRIES))
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8120 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8120 through SPSS8120.PRINT_SPSS8120_ARD (ardpdf link; plsql/SPSS8120/spss8120_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-09      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8120_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8120_ARD';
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
    --   P_PARAMETER1   P_CURR_PORT_CD     الجمرك (P_PORT_CD في الشاشة؛ جمرك المستخدم لو مش 99)
    --   P_PARAMETER2   P_SHIP_CD          رمز الباخرة (فاضي = كل البواخر)
    --   P_PARAMETER3   P_IMO_CD           رقم IMO (فاضي = الكل)
    --   P_PARAMETER4   P_MFST_TYPE        نوع المانفيست (فاضي = كل الأنواع)
    --   P_PARAMETER5   START_DT           من تاريخ هجري 'YYYY-MM-MI'
    --   P_PARAMETER6   END_DT             حتى تاريخ هجري 'YYYY-MM-MI'
    --   P_PARAMETER7   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER8   P_REPORT_NO        رقم التقرير
    -- الفلتر زي Q_1 بالحرف (VM.PORT_CD، SHIP_CD / MFST_TYPE / IMO_CD اختيارية، MFST_DT BETWEEN START_DT AND END_DT).
    -- الترتيب: أعمدة الـ break بتاعة G_PORT_CD (ascending) وبعدين ORDER BY MFST_TYPE, MFST_NBR بتاع الكويري.
    -- BeforeReport (ALTER SESSION NLS_DATE_FORMAT) مش لازم: التواريخ بتتكتب بـ TO_CHAR صريح.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;
    FUNCTION CF_1Formula (MFST_TYPE NUMBER) RETURN VARCHAR2;
    FUNCTION CF_TITLEFormula (P_MFST_TYPE VARCHAR2) RETURN VARCHAR2;

    FUNCTION ARD_SPSS8120 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER7   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER8   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8120_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8120_ARD FOR LIB_APX_USR.SPSS8120_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8120_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8120_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8120_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8120_ARD TO CUSTOMS;
