-- =============================================================================
-- Package     : SPSS8116_ARD   (report SPSS8116.rdf "تصريح سفر باخرة" as an ARD report)
-- Source      : forms/SPSS/reports/spss8116.xml (Oracle Reports, data source Q_1 (VSSL_MFSTS, SHIPS, COUNTRIES, SHPG_AGNTS))
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8116 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 2110 (SPSS2110) function PRINT_TRAVEL_PERMIT through SPSS2110.CALL_FUNCTION (ardpdf link; plsql/SPSS2110/spss2110_body.sql print_report). Also page 8116 (report screen SPSS8116) through SPSS8116.PRINT_SPSS8116_ARD (plsql/SPSS8116/spss8116_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-11-30      Version: 001
-- Status      : NOT COMPILED. Depends on HIJDATE_DB (no logo: the RDF margin has none).
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8116_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8116_ARD';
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
    -- الفلتر: TO_CHAR(VMF.MFST_DT,'RRRR-MM-MI') = TO_CHAR(:P_MFST_DT,'RRRR-MM-MI') زي الـ RDF.
    -- DPTR_DT بيتقرا في الكويري ومش بيطبع في الـ layout (زي الـ RDF).
    -- M_5FormatTrigger: إطار الأعداد كله بيتطبع بس لما نوع المانفيست مش 1 (وارد).

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION DPTR_ROTSFormula (P_PORT_CD VARCHAR2, P_MFST_TYPE VARCHAR2, PORT_CD NUMBER, MFST_NBR NUMBER,
                               MFST_DT DATE, MFST_TYPE NUMBER) RETURN VARCHAR2;
    FUNCTION CF_PORT_NAMEFormula (PORT_CD NUMBER) RETURN VARCHAR2;
    FUNCTION CF_1Formula (PORT_CD NUMBER, MFST_TYPE NUMBER, MFST_NBR NUMBER, MFST_DT DATE) RETURN NUMBER;
    FUNCTION CF_2Formula (PORT_CD NUMBER, MFST_TYPE NUMBER, MFST_NBR NUMBER, MFST_DT DATE) RETURN NUMBER;
    FUNCTION CF_2_40Formula (PORT_CD NUMBER, MFST_TYPE NUMBER, MFST_NBR NUMBER, MFST_DT DATE) RETURN NUMBER;
    FUNCTION CF_3Formula (PORT_CD NUMBER, MFST_TYPE NUMBER, MFST_NBR NUMBER, MFST_DT DATE) RETURN NUMBER;
    FUNCTION CF_4Formula (PORT_CD NUMBER, MFST_TYPE NUMBER, MFST_NBR NUMBER, MFST_DT DATE) RETURN NUMBER;
    FUNCTION CF_5Formula (PORT_CD NUMBER, MFST_TYPE NUMBER, MFST_NBR NUMBER, MFST_DT DATE) RETURN NUMBER;
    FUNCTION CF_6Formula (PORT_CD NUMBER, MFST_TYPE NUMBER, MFST_NBR NUMBER, MFST_DT DATE) RETURN NUMBER;

    FUNCTION ARD_SPSS8116 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER7   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8116_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8116_ARD FOR LIB_APX_USR.SPSS8116_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8116_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8116_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8116_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8116_ARD TO CUSTOMS;
