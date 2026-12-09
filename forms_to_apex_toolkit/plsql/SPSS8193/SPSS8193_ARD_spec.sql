-- =============================================================================
-- Package     : SPSS8193_ARD   (report SPSS8193.rdf "تقرير الحاويات المختاره للتفريغ" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8193.xml (Oracle Reports, data source Q_1 (import, P_DCLTN_MODE <> 2) / Q_6 (export, = 2) + CF_TYPE_NAME / CF_SHIP_NAME / CF_DCLTN_CNTNR_CNT / CS_BILLS / CS_CNTNR_UNLD_AREA_CNT / CS_CNTNR_MRK1)
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8193 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8193 through SPSS8193.PRINT_SPSS8193_ARD (ardpdf link; plsql/SPSS8193/spss8193_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-09      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8193_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8193_ARD';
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
    --   P_PARAMETER1   P_CURR_PORT_CD     جمرك البيان (P_PORT_CD في الفورم)
    --   P_PARAMETER2   P_DCLTN_ISN        الرقم المبدئي للبيان (CHECK_VAL بيجيبه من الرقم والنوع والتاريخ)
    --   P_PARAMETER3   P_DCLTN_MODE       1 = وارد (نوع 1 / 2)، 2 = صادر (نوع 3 / 4)، فاضي = وارد
    --   P_PARAMETER4   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER5   P_REPORT_NO        رقم التقرير
    -- Q_1 و Q_6 من الـ RDF بنفس الـ FROM / WHERE في cursor واحد بـ UNION ALL، وكل جزء بشرط الـ mode بتاعه زي الـ RDF (P_DCLTN_MODE فاضي أو <> 2 = وارد، = 2 = صادر).
    -- Q_2..Q_5 و Q_7..Q_10 مالهمش repeating frame في الـ layout ولا summary معروضة: مش متنفذين.
    -- CS_CNTNR_UNLD_AREA_CNT = عدد سجلات الحاويات (G_CONT_INSPTR / G_CNTNR_MRK_E)، و CF_DCLTN_CNTNR_CNT = عدد الحاويات المميزة للبيان (من غير شرط الفحص). M_7 / M_1 (عنوان الحاويات المطلوبة) بيظهر لما CS_CNTNR_MRK1 > 0.
    -- B_11 / B_16: "رقم البوليصة" لما CS_BILLS = 1 و "أرقام البوالص" لما أكتر.
    -- BeforeReport (ALTER SESSION NLS_DATE_FORMAT) مش لازم: التواريخ بتتكتب بـ TO_CHAR صريح.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;

    FUNCTION ARD_SPSS8193 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8193_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8193_ARD FOR LIB_APX_USR.SPSS8193_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8193_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8193_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8193_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8193_ARD TO CUSTOMS;
