-- =============================================================================
-- Package     : SPSS9202_ARD   (report SPSS9202.rdf "تقرير مختصر عن البوالص المفتحات بالجمرك" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS9202.xml (Oracle Reports, data source CG$Q_DLVRD_ITEMS (VSSL_BLS_JN journal of the BLs opened by a support letter) + Q_1 (BL_OWNERS_JN), 3 break levels)
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS9202 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 9202 through SPSS9202.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS9202/spss9202_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-16      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS9202_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS9202_ARD';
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
    --   P_PARAMETER1   P_CURR_PORT_CD     الجمرك لاسم الجمرك في رأس التقرير
    --   P_PARAMETER2   START_DT           من تاريخ خطاب هجري 'YYYY-MM-MI'
    --   P_PARAMETER3   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER4   P_REPORT_NO        رقم التقرير
    -- الـ query زي الـ RDF؛ الشاشة بتملا الجمرك وSTART_DT بس، باقي المعاملات NULL فشروطها اتشالت.
    -- &P_ADD_WHERE اتشال (MFST_TYPE مش موجود في الشاشة؛ في Forms كان بيدي NULL = مفيش سجلات) - كل الأنواع.
    -- Q_1 (تغيير مالك البوليصة BL_OWNERS_JN) جدول بعد كل بوليصة لو فيه صفوف.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;

    FUNCTION ARD_SPSS9202 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS9202_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS9202_ARD FOR LIB_APX_USR.SPSS9202_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS9202_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS9202_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS9202_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS9202_ARD TO CUSTOMS;
