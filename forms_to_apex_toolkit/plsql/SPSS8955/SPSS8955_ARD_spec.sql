-- =============================================================================
-- Package     : SPSS8955_ARD   (report SPSS8955.rdf "الحاويات المختارة للفحص بالأشعة" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8955.xml (Oracle Reports, data source Q_1 (import, P_DCLTN_MODE <> 2) / Q_6 (export, = 2) + Q_MANUAL / Q_XRAY / Q_MANUAL_XRAY5_8 / Q_5 / Q_ISD / Q_7 / Q_8 / Q_9 / Q_10 + CF_TYPE_NAME / CF_SHIP_NAME / CF_DCLTN_CNTNR_CNT / CF_PORT_CONTRACTOR / CS_*)
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8955 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8955 through SPSS8955.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS8955/spss8955_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-16      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8955_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8955_ARD';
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
    --   P_PARAMETER1   P_CURR_PORT_CD     جمرك البيان (P_PORT_CD في الفورم)
    --   P_PARAMETER2   P_DCLTN_ISN        الرقم المبدئي للبيان
    --   P_PARAMETER3   P_DCLTN_MODE       1 = وارد، 2 = صادر (DCLTN_TYPE في الفورم)
    --   P_PARAMETER4   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER5   P_REPORT_NO        رقم التقرير
    -- Q_1 و Q_6 من الـ RDF بنفس الـ FROM / WHERE في cursor واحد بـ UNION ALL، كل جزء بشرط الـ mode بتاعه (R_1 / R_14).
    -- الفورم بيبعت كمان P_PORT_TYPE و P_MFST_PORT_CD: مش parameters في الـ RDF، مش مبعوتين.
    -- العدادات: CF_DCLTN_CNTNR_CNT، CS_CNTNR_UNLD_AREA_CNT (Q_MANUAL / Q_7)، CS_DIRCT_X_RAY (Q_XRAY / Q_8)، CS_MNUAL_DRCT_X_RAY (Q_MANUAL_XRAY5_8 / Q_9)، CS_DOOR_DRCT_X_RAY (Q_5 / Q_10). القوايم بنفس الـ queries.
    -- Q_ISD (وسائل رقابية) للوارد بس زي الـ RDF. CF_PORT_CONTRACTOR (شركة المناولة) تحت بيانات البيان.
    -- B_11 / B_16: "رقم البوليصة" لما CS_BILLS = 1 و "أرقام البوالص" لما أكتر. BeforeReport مش لازم.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;

    FUNCTION ARD_SPSS8955 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8955_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8955_ARD FOR LIB_APX_USR.SPSS8955_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8955_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8955_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8955_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8955_ARD TO CUSTOMS;
