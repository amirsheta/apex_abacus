-- =============================================================================
-- Package     : SPSS9204_ARD   (report SPSS9204.rdf "تقرير مختصر عن البوالص المفتحات بالجمرك" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS9204.xml (Oracle Reports, data source CG$Q_DLVRD_ITEMS (VSSL_BL_ITEMS_JN journal of the BL items opened by a support letter), 3 break levels)
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS9204 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 9204 through SPSS9204.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS9204/spss9204_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-16      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS9204_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS9204_ARD';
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
    --   P_PARAMETER3   END_DT             إلى تاريخ خطاب هجري 'YYYY-MM-MI'
    --   P_PARAMETER4   P_SUP_PORT_CD      جمرك الخطاب
    --   P_PARAMETER5   P_SUPP_TITLE_CD    جهة الخطاب
    --   P_PARAMETER6   P_LETTER_NBR       رقم الخطاب
    --   P_PARAMETER7   P_LETTER_DT        تاريخ الخطاب هجري 'YYYY-MM-MI'
    --   P_PARAMETER8   P_USER_ID          رمز المستخدم
    --   P_PARAMETER9   MFST_TYPE          نوع المانفيست (كان P_ADD_WHERE)
    --   P_PARAMETER10  MFST_NBR           رقم المانفيست (كان P_ADD_WHERE)
    --   P_PARAMETER11  MFST_DT            تاريخ المانفيست هجري 'YYYY-MM-MI' (كان P_ADD_WHERE)
    --   P_PARAMETER12  BL_SEQ             مسلسل البوليصة (كان P_ADD_WHERE)
    --   P_PARAMETER13  ITEM_SEQ           مسلسل الصنف (كان P_ADD_WHERE)
    --   P_PARAMETER14  CNTNR_SEQ          مسلسل الحاوية (كان P_ADD_WHERE)
    --   P_PARAMETER15  ITEM_MARK          جزء من علامة الصنف / الشاسيه (كان P_ADD_WHERE)
    --   P_PARAMETER16  P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER17  P_REPORT_NO        رقم التقرير
    -- الـ query زي الـ RDF؛ الـ lexical &P_ADD_WHERE بقى 7 شروط ثابتة على MFST_TYPE / MFST_NBR / MFST_DT / BL_SEQ / ITEM_SEQ / CNTNR_SEQ / ITEM_MARK.
    -- مفيش فلتر على جمرك المانفيست في الـ RDF (P_CURR_PORT_CD لاسم الجمرك في الرأس بس) - زي الأصل.
    -- F_PERIOD: "في خلال الفترة من ... إلى ..." لو فيه تاريخ.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;

    FUNCTION ARD_SPSS9204 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER7   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER8   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER9   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER10  IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER11  IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER12  IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER13  IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER14  IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER15  IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER16  IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER17  IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS9204_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS9204_ARD FOR LIB_APX_USR.SPSS9204_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS9204_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS9204_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS9204_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS9204_ARD TO CUSTOMS;
