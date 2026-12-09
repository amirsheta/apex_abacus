-- =============================================================================
-- Package     : IMPR2170_ARD   (report IMPR2170.rdf "تقرير حالة مستورد" as an ARD report)
-- Source      : forms/IMPR/reports/IMPR2170.xml (Oracle Reports, data source CG$Q_IMPR_SUSPNS, Q_2)
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_IMPR2170 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 2170 through IMPR2170.PRINT_IMPR2170_ARD (ardpdf link; plsql/IMPR2170/impr2170_body.sql). SHOW_USER = 1 ran IMPR2170n.rep, which is not in forms/IMPR/reports (not converted).
-- Generated   : scripts/gen_ard_impr_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-11-25      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB, IMPR_UTILITIES (get_main_szr_rsn / get_sub_szr_rsn).
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.IMPR2170_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'IMPR2170_ARD';
   V_LAST_MODIFY_DT    VARCHAR2 (10) := '25-11-2026';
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
    --   P_PARAMETER1   P_CURR_PORT_CD     جمرك المستخدم (فاضي = 99 زي BeforeReport)
    --   P_PARAMETER2   PPORT_CD           جمرك المستورد (P_PORT_CD في الشاشة)
    --   P_PARAMETER3   PSELECT1           1 = مستورد في جمرك، 2 = الرقم الموحد
    --   P_PARAMETER4   PIMPR_NBR          رقم المستورد (PSELECT1 = 1)
    --   P_PARAMETER5   PHQ_IMPR_NBR       الرقم الموحد (PSELECT1 = 2)
    --   P_PARAMETER6   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER7   P_REPORT_NO        رقم التقرير
    -- BeforeReport بالحرف: P_BUS_ID من IMPORTERS بالمستورد أو الرقم الموحد (ROWNUM <= 1)؛ لو مفيش -> من غير سطور.
    -- TITFormula و CF_1Formula مش ظاهرين في الـ layout. المسلسل # (CS_1) بيتعد في كل جدول (G_PORT_F0).

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION CF_CURR_DTFormula RETURN DATE;
    FUNCTION CF_X1Formula (P_PORT_CD_F1 VARCHAR2) RETURN VARCHAR2;
    FUNCTION CF_IMPR_NBR_XFormula (P_IMPR_NBR_F1 VARCHAR2) RETURN VARCHAR2;
    FUNCTION impr_name_dumFormula (P_PORT_F0 VARCHAR2, P_BUS_ID VARCHAR2, P_PORT_CD_F1 VARCHAR2, P_IMPR_NBR_F1 VARCHAR2) RETURN VARCHAR2;
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;

    FUNCTION ARD_IMPR2170 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER7   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END IMPR2170_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM IMPR2170_ARD FOR LIB_APX_USR.IMPR2170_ARD;


GRANT EXECUTE ON LIB_APX_USR.IMPR2170_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.IMPR2170_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.IMPR2170_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.IMPR2170_ARD TO CUSTOMS;
