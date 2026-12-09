-- =============================================================================
-- Package     : SPSS8680_ARD   (report SPSS8680.rdf "بيانات أصناف المسافنة على المانفيست الصادر" as an ARD report)
-- Source      : forms/SPSS/reports/spss8680.xml (Oracle Reports, data source CG$Q_TRNSHPMT_ITEMS (LOAD_PERMITS, TRANSHP_ITEMS, VSSL_BL_ITEMS, VSSL_BLS, VSSL_CNTNRS, VSSL_MFSTS, SHIPS))
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8680 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 2110 (SPSS2110) function PRINT_MNFST_DTLS through SPSS2110.CALL_FUNCTION (ardpdf link; plsql/SPSS2110/spss2110_body.sql print_report).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-11-30      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8680_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8680_ARD';
   V_LAST_MODIFY_DT    VARCHAR2 (10) := '30-11-2026';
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
    --   P_PARAMETER1   P_PORT_CD          جمرك المانفيست
    --   P_PARAMETER2   P_MFST_TYPE        نوع المانفيست
    --   P_PARAMETER3   P_MFST_NBR         رقم المانفيست
    --   P_PARAMETER4   P_MFST_DT          تاريخ المانفيست 'YYYY-MM-MI' (الفورم بيبعته 'MI-MM-RRRR')
    --   P_PARAMETER5   P_CURR_PORT_CD     جمرك المستخدم
    --   P_PARAMETER6   P_MODULE_NAME      عنوان التقرير (SYS_ANAME)
    --   P_PARAMETER7   P_REPORT_NO        رقم التقرير (:GLOBAL.SYSTEM_OBJ - SEQ_NO)
    -- الفلتر زي الـ RDF: LP.PORT_CD = :P_PORT_CD (الفورم بيبعت P_PORT_CD)، والتاريخ TO_CHAR 'RRRR-MM-MI'.
    -- P_ADD_WHERE و START_DT / END_DT / P_SHPG_AGNT_NBR مش مستعملين في الكويري، اتشالوا.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;

    FUNCTION ARD_SPSS8680 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER7   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8680_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8680_ARD FOR LIB_APX_USR.SPSS8680_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8680_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8680_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8680_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8680_ARD TO CUSTOMS;
