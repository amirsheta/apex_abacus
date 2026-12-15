-- =============================================================================
-- Package     : SPSS8620_ARD   (report SPSS8620.rdf "تقرير بالبوالص المسافنة على مانفيستات الصادر" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8620.xml (Oracle Reports, data source CG$Q_TRNSHPMT_ITEMS (TRANSHP_ITEMS, LOAD_PERMITS, VSSL_MFSTS x2, SHIPS x2, VSSL_BLS, VSSL_BL_ITEMS, VSSL_CNTNRS, BL_OWNERS, CG_REF_CODES) + &P_ADD_WHERE)
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8620 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8620 through SPSS8620.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS8620/spss8620_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-15      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8620_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8620_ARD';
   V_LAST_MODIFY_DT    VARCHAR2 (10) := '15-12-2026';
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
    --   P_PARAMETER1   P_CURR_PORT_CD     الجمرك (الفورم بيبعته باسم 'P_CURR_PORT_CD ' بمسافة - spec D5)
    --   P_PARAMETER2   P_MFST_TYPE        نوع مانفيست الصادر (2 أو 5) - مع رقم المانفيست بس
    --   P_PARAMETER3   P_MFST_NBR         رقم مانفيست الصادر (فاضي = الفترة)
    --   P_PARAMETER4   P_MFST_DT          تاريخ المانفيست 'YYYY-MM-MI'
    --   P_PARAMETER5   START_DT           من تاريخ مانفيست 'YYYY-MM-MI' (اختياري)
    --   P_PARAMETER6   END_DT             إلى تاريخ مانفيست 'YYYY-MM-MI' (اختياري)
    --   P_PARAMETER7   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER8   P_REPORT_NO        رقم التقرير
    -- الـ FROM / WHERE زي CG$Q_TRNSHPMT_ITEMS بالحرف؛ الـ lexical P_ADD_WHERE بقى binds: مع المانفيست LP.MFST_TYPE / MFST_NBR / MFST_DT، من غيره LP.MFST_TYPE IN (2,5) + الفترة على LP.MFST_DT (spec D8).
    -- الترتيب = ترتيب الـ break (مانفيست الصادر، مانفيست الوارد + BL_SEQ، PRCSD_ITEM_SEQ)؛ الـ RDF من غير ORDER BY (spec D9).
    -- CF_CG$G_G1 / CF_CG$G_G3 (return 1) و CG$SuppressFrame مالهمش أثر على البيانات. BeforeReport (ALTER SESSION) مش لازم.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;

    FUNCTION ARD_SPSS8620 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER7   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER8   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8620_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8620_ARD FOR LIB_APX_USR.SPSS8620_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8620_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8620_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8620_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8620_ARD TO CUSTOMS;
