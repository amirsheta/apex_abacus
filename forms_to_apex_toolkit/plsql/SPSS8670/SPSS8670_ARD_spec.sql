-- =============================================================================
-- Package     : SPSS8670_ARD   (report SPSS8670.rdf "تقرير بوالص تخص وكيل الشحن / مالك على رحلة" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8670.xml (Oracle Reports, data source CG$Q_DLVRD_ITEMS (VSSL_MFSTS, VSSL_BLS, VSSL_BL_ITEMS, VSSL_CNTNRS, CNTNR_TYPES, BL_OWNERS, SHIPS, SHPG_AGNTS, FORIEGN_PORTS, COUNTRIES, CG_REF_CODES x3) + &P_ADD_WHERE + V_TIT)
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8670 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8670 through SPSS8670.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS8670/spss8670_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-15      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8670_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8670_ARD';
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
    --   P_PARAMETER1   P_CURR_PORT_CD     الجمرك (الفورم بيبعته باسم 'P_CURR_PORT_CD ' بمسافة)
    --   P_PARAMETER2   P_MFST_TYPE        نوع المانفيست (1 أو 4؛ مع رقم المانفيست بس)
    --   P_PARAMETER3   P_MFST_NBR         رقم المانفيست (فاضي = الفترة)
    --   P_PARAMETER4   P_MFST_DT          تاريخ المانفيست 'YYYY-MM-MI'
    --   P_PARAMETER5   START_DT           من تاريخ مانفيست 'YYYY-MM-MI' (اختياري)
    --   P_PARAMETER6   END_DT             إلى تاريخ مانفيست 'YYYY-MM-MI' (اختياري)
    --   P_PARAMETER7   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER8   P_REPORT_NO        رقم التقرير
    -- الـ FROM / WHERE زي CG$Q_DLVRD_ITEMS بالحرف (CG12 BL_STAGES inner، المالك / الحاوية / CG / CG1 outer). &P_ADD_WHERE (نص SQL من CHECK_VAL) اتحول لـ binds: مانفيست (نوع + رقم + يوم التاريخ) أو MFST_TYPE IN (1,4) + كل طرف من الفترة باليوم YYYY-MM-MI.
    -- V_TIT = الفترة تحت العنوان؛ الـ RDF بيطبعها دايماً حتى من غير تواريخ، هنا بس لو في تاريخ (spec D6).
    -- الترتيب = ترتيب الـ break (المانفيست، BL_SEQ، ITEM_SEQ)؛ الـ RDF من غير ORDER BY. ITEM_GDS_DESC في جروب البوليصة في الـ RDF بس مطبوع في سطر الصنف: هنا في سطر الصنف (spec D7).
    -- CF_CG$G_MAS_G (return 1) و CG$SuppressFrame مالهمش أثر. BeforeReport (ALTER SESSION) مش لازم.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;

    FUNCTION ARD_SPSS8670 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER7   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER8   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8670_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8670_ARD FOR LIB_APX_USR.SPSS8670_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8670_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8670_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8670_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8670_ARD TO CUSTOMS;
