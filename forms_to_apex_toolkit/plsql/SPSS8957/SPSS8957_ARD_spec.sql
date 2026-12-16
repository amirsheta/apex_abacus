-- =============================================================================
-- Package     : SPSS8957_ARD   (report SPSS8957.rdf "تقرير إشعار فسح بضاعة" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8957.xml (Oracle Reports, data source Q_1 declarations (import branch through the DO / export branch through the BL) + Q_2 containers per declaration + CF_STA_TYPE_NAME / CF_DCLTN_TYPE_DESC / CF_DATE / CS_SERIAL)
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8957 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8957 through SPSS8957.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS8957/spss8957_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-16      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8957_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8957_ARD';
   V_LAST_MODIFY_DT    VARCHAR2 (10) := '16-12-2026';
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
    --   P_PARAMETER1   P_CURR_PORT_CD     الجمرك لاسم الجمرك في رأس التقرير (مفيش فلتر جمرك في الـ RDF)
    --   P_PARAMETER2   START_DT           من تاريخ بيان هجري 'YYYY-MM-MI' (فاضي = كل التواريخ)
    --   P_PARAMETER3   END_DT             إلى تاريخ بيان هجري 'YYYY-MM-MI'
    --   P_PARAMETER4   P_IMPR_NBR         رقم المستورد (فاضي = الكل)
    --   P_PARAMETER5   P_LIC_TYPE         نوع رخصة المخلص (فاضي = الكل)
    --   P_PARAMETER6   P_LIC_NBR          رقم الرخصة (فاضي = الكل)
    --   P_PARAMETER7   P_DCLTN_STA        حالة البيان (فاضي = الكل)
    --   P_PARAMETER8   P_DCLTN_TYPE       1 وارد / 2 صادر
    --   P_PARAMETER9   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER10  P_REPORT_NO        رقم التقرير
    -- Q_1 زي الـ RDF بالحرف (الـ binds بقت متغيرات). P_DCLTN_NBR و P_DCLTN_ISN parameters في الـ RDF والفورم مش بيبعتهم: P_DCLTN_NBR فاضي دايماً، P_DCLTN_ISN مش مستخدم.
    -- الفورم بيبعت كمان P_PORT_TYPE و P_MFST_PORT_CD: مش parameters في الـ RDF، مش مبعوتين.
    -- Q_2 (أرقام الحاويات) لكل بيان بالـ links بتوع الـ RDF (PORT_CD / DCLTN_ISN)، R_2 تحت بعض في خانة رقم الحاوية.
    -- CS_SERIAL = م (count من أول التقرير). CF_DATE تحت العنوان لو التاريخين موجودين. BeforeReport مش لازم.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;
    FUNCTION CF_STATS_TYPE_NAMEFormula (P_DCLTN_TYPE_CD NUMBER, P_DCLTN_STA_CD NUMBER) RETURN VARCHAR2;
    FUNCTION CF_DCLTN_TYPE_DESCFormula (P_DCLTN_TYPE_CD NUMBER) RETURN VARCHAR2;

    FUNCTION ARD_SPSS8957 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER7   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER8   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER9   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER10  IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8957_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8957_ARD FOR LIB_APX_USR.SPSS8957_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8957_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8957_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8957_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8957_ARD TO CUSTOMS;
