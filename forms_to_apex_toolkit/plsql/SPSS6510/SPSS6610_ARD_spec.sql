-- =============================================================================
-- Package     : SPSS6610_ARD   (report SPSS6610.rdf "تصريح خروج حاويات فارغة" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS6610.xml (Oracle Reports, data source Q_1 (EXIT_CNTNR_PERMITS, EXIT_CNTNR_DETAILS) + SHIP_NAME / DPTR_DT (VSSL_MFSTS) / CF_STATUS_CD (CG_REF_CODES))
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS6610 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 6510 (SPSS6510) function CD_PRINT through SPSS6510.CALL_FUNCTION (ardpdf link; plsql/SPSS6510/spss6510_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-10      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS6610_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS6610_ARD';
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
    --   P_PARAMETER1   P_PORT_CD          جمرك التصريح
    --   P_PARAMETER2   P_PERMIT_NBR       رقم التصريح
    --   P_PARAMETER3   P_PERMIT_DT        تاريخ التصريح 'YYYY-MM-MI' (الـ RDF: TO_DATE(:P_PERMIT_DT, 'MI-MM-YYYY'))
    --   P_PARAMETER4   P_CURR_PORT_CD     جمرك المستخدم (اسم الجمرك في رأس التقرير)
    --   P_PARAMETER5   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER6   P_REPORT_NO        رقم التقرير
    -- الكويري Q_1 زي الـ RDF بالحرف (inner join: تصريح من غير حاويات مش بيطبع خالص).
    -- SHIP_NAMEFormula في الـ RDF بيقارن MFST_DT بـ to_char(:MFST_DT,'yyyy-mm-mi') (تحويل ضمني)، هنا مقارنة تاريخ مباشرة زي DPTR_DTFormula؛ والاتنين بيشترطوا MFST_TYPE = 2 زي الأصل.
    -- نوع المانفيست: DECODE(MFST_TYPE, 2, 'مانفيست صادر بضائع', MFST_TYPE) زي الـ RDF.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;
    FUNCTION SHIP_NAMEFormula (P_PORT_CD NUMBER, P_MFST_NBR NUMBER, P_MFST_DT DATE) RETURN VARCHAR2;
    FUNCTION DPTR_DTFormula (P_PORT_CD NUMBER, P_MFST_NBR NUMBER, P_MFST_DT DATE) RETURN DATE;
    FUNCTION CF_STATUS_CDFormula (P_STA_CD NUMBER) RETURN VARCHAR2;

    FUNCTION ARD_SPSS6610 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS6610_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS6610_ARD FOR LIB_APX_USR.SPSS6610_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS6610_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS6610_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS6610_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS6610_ARD TO CUSTOMS;
