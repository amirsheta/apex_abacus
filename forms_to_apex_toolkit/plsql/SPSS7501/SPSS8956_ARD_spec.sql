-- =============================================================================
-- Package     : SPSS8956_ARD   (report SPSS8956.rdf "نتيجة فحص الحاوية بالأشعة" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8956.xml (Oracle Reports, data source Q_IMPORT (VSSL_CNTNRS, VSSL_CNTNR_INSPCTS, VSSL_BLS, BL_OWNERS, VSSL_BL_ITEMS, SEA_DLVY_ITEMS (+), SEA_DLVY_ORDERS (+), DECLARATIONS (+), IMPORTERS x2 (+), DCLTN_GRPS (+), BRKR_MSTR (+), SHPMTS_TRNFR_* (+)) / Q_EXPORT (VSSL_CNTNRS, VSSL_CNTNR_INSPCTS, VSSL_BLS, VSSL_BL_ITEMS, DECLARATIONS, IMPORTERS (+), DCLTN_GRPS (+), BRKR_MSTR (+), SHPG_AGNTS))
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8956 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 7501 (SPSS7501) after SAVE_INSPECTION and function PRINT_INSPCT_RESULT through SPSS7501.PRINT_INSPECTION_RESULT (ardpdf link; plsql/SPSS7501/spss7501_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-13      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB, STRG.GET_VACATION_DAYS (CF_ULD_DTFormula).
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8956_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8956_ARD';
   V_LAST_MODIFY_DT    VARCHAR2 (10) := '13-12-2026';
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
    --   P_PARAMETER1   P_CURR_PORT_CD     جمرك المستخدم (BeforeReport بيبدّله بـ P_MFST_PORT_CD)
    --   P_PARAMETER2   P_DCLTN_ISN        رقم البيان الداخلي (L_VB_DCLTN_ISN في الصادر / SDO_DCLTN_ISN في الوارد)
    --   P_PARAMETER3   P_CNTNR_MRK        علامة الحاوية (مش مستخدمة في الكويري زي الـ RDF)
    --   P_PARAMETER4   P_MFST_TYPE        نوع المانفيست
    --   P_PARAMETER5   P_MFST_NBR         رقم المانفيست
    --   P_PARAMETER6   P_MFST_DT          تاريخ المانفيست هجري 'YYYY-MM-MI' (الفورم بيبعته 'MI-MM-RRRR')
    --   P_PARAMETER7   P_CNTNR_SEQ        مسلسل الحاوية
    --   P_PARAMETER8   P_MFST_PORT_CD     جمرك المانفيست
    --   P_PARAMETER9   P_DCLTN_MODE       2 = صادر (Q_EXPORT)، غير كده وارد (Q_IMPORT)
    --   P_PARAMETER10  P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER11  P_REPORT_NO        رقم التقرير
    -- BeforeReport: :P_CURR_PORT_CD := :P_MFST_PORT_CD (اتنفذ في المتغيرات)؛ الـ ALTER SESSION مش لازم (TO_CHAR صريح).
    -- AfterPForm: :COPIES من SC_PORT_SETTING X-RAY-PRINT-RESULT - الـ ARD بيطلع PDF واحد والمستخدم يحدد النسخ في الطباعة (spec D2).
    -- الصور B_20 / B_24 / B_21 / B_23 (أختام بصيغة Oracle Reports الداخلية، مش قابلة للاستخراج) اتكتبت ختم نصي بنتيجة الفحص بنفس الـ format triggers (spec D1)؛ B_15 / B_40 الـ trigger بتاعهم FALSE دايماً فمش منقولين.
    -- الكويريين زي الـ RDF بالحرف (DISTINCT)؛ P_MFST_DT بيتقارن DATE زي الـ bind.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;
    FUNCTION CF_INSP_RESULTFormula (INSPCT_RESULT_CD NUMBER) RETURN VARCHAR2;
    FUNCTION CF_USER_NAMEFormula (PORT_CD NUMBER, USER_ID VARCHAR2) RETURN VARCHAR2;
    FUNCTION CF_USER_NAME_EFormula (USER_ID VARCHAR2) RETURN VARCHAR2;
    FUNCTION CF_TYPE_NAMEFormula (DCLTN_TYPE_CD NUMBER) RETURN VARCHAR2;
    FUNCTION CF_ULD_DTFormula (UNLD_DT DATE, VYG_UNLD_DT DATE, P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;
    FUNCTION CF_IMPRFormula (DEC_IMPR_NAME VARCHAR2, DO_IMPR_NAME VARCHAR2, OWNER_NAME VARCHAR2,
                             OWNER_ENG_NAME VARCHAR2) RETURN VARCHAR2;

    FUNCTION ARD_SPSS8956 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER7   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER8   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER9   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER10  IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER11  IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8956_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8956_ARD FOR LIB_APX_USR.SPSS8956_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8956_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8956_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8956_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8956_ARD TO CUSTOMS;
