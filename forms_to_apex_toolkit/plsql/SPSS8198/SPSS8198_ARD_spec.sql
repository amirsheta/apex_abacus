-- =============================================================================
-- Package     : SPSS8198_ARD   (report SPSS8198.rdf "تقرير اذون التسليم عن فترة محددة" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8198.xml (Oracle Reports, data source Q_1 (VSSL_BLS, VSSL_MFSTS, BL_OWNERS, SHPG_AGNTS, SEA_DLVY_ORDERS, SEA_DLVY_ITEMS) + V_TITLE / CS_COUNT_ALL)
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8198 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8198 through SPSS8198.PRINT_SPSS8198_ARD (ardpdf link; plsql/SPSS8198/spss8198_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-09      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8198_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8198_ARD';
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
    --   P_PARAMETER1   P_CURR_PORT_CD     جمرك المستخدم (SDO.PORT_CD)
    --   P_PARAMETER2   START_DT           من تاريخ هجري 'YYYY-MM-MI'
    --   P_PARAMETER3   END_DT             إلى تاريخ هجري 'YYYY-MM-MI'
    --   P_PARAMETER4   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER5   P_REPORT_NO        رقم التقرير
    -- الفلتر زي Q_1 بالحرف: SDO.PORT_CD = الجمرك، DO_ISS_DT في الفترة (باليوم YYYY-MM-MI - spec D3)، DCLTN_ISN و STATS_DCLTN_ISN فاضيين، DO_STA_CD IN (1, 2, 4)؛ DISTINCT و ORDER BY DO_ISS_DT, DO_NBR زي الأصل.
    -- م = عداد السطور؛ الإجمالي = CS_COUNT_ALL (count DO_NBR على مستوى التقرير). V_TITLE = الفترة تحت العنوان.
    -- نصوص الـ boilerplate في الـ XML بايظة (encoding): العناوين من أسماء الأعمدة - spec D5.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;

    FUNCTION ARD_SPSS8198 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8198_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8198_ARD FOR LIB_APX_USR.SPSS8198_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8198_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8198_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8198_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8198_ARD TO CUSTOMS;
