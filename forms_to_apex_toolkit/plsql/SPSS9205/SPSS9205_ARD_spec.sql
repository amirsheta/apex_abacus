-- =============================================================================
-- Package     : SPSS9205_ARD   (report SPSS9205.rdf "تقرير مختصر عن البوالص المفتحات بالجمرك" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS9205.xml (Oracle Reports, data source Q_1 (SEA_DLVY_ORDERS_JN journal of the delivery orders whose key a support letter changed), 2 break levels)
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS9205 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 9205 through SPSS9205.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS9205/spss9205_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-16      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS9205_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS9205_ARD';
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
    --   P_PARAMETER12  SHPG_AGNT_NBR      وكيل الشحن (كان P_ADD_WHERE)
    --   P_PARAMETER13  DO_NBR             رقم إذن التسليم (كان P_ADD_WHERE)
    --   P_PARAMETER14  DO_ISS_DT          تاريخ إذن التسليم هجري 'YYYY-MM-MI' (كان P_ADD_WHERE)
    --   P_PARAMETER15  P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER16  P_REPORT_NO        رقم التقرير
    -- الـ query زي الـ RDF؛ الـ lexical &P_ADD_WHERE بقى شروط ثابتة على MFST_TYPE / MFST_NBR / MFST_DT والوكيل / الإذن / تاريخه أو JN_OLDKEY LIKE.
    -- تاريخ الإذن في JN_OLDKEY بيتقارن بصيغة 'YYYY/MM/DD HH24:MI:SS' (صيغة F_OLD_DT1 في الـ RDF)؛ الشاشة كانت بتستخدم TO_CHAR من غير صيغة.
    -- مفيش فلتر على جمرك المانفيست في الـ RDF (P_CURR_PORT_CD لاسم الجمرك في الرأس بس) - زي الأصل.
    -- F_PERIOD: "في خلال الفترة من ... إلى ..." لو فيه تاريخ.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;

    FUNCTION ARD_SPSS9205 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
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
                           P_PARAMETER16  IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS9205_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS9205_ARD FOR LIB_APX_USR.SPSS9205_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS9205_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS9205_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS9205_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS9205_ARD TO CUSTOMS;
