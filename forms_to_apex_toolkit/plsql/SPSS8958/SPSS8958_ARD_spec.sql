-- =============================================================================
-- Package     : SPSS8958_ARD   (report SPSS8958.rdf "تقرير تفصيلى بالحاويات المختارة للفحص بالأشعة ولم يتم فحصها" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8958.xml (Oracle Reports, data source Q_1 (import branch through the DO / export branch through the BL / containers without declaration when AUTO_CNTNR_INSPECT = 1) grouped by declaration + CF_* counts per declaration + report sums)
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8958 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8958 through SPSS8958.PRINT_CHECK_VAL, REPORT_TYPE 1 (ardpdf link; plsql/SPSS8958/spss8958_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-16      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8958_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8958_ARD';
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
    --   P_PARAMETER1   P_CURR_PORT_CD     الجمرك (الفورم بيبعت :P_PORT_CD) - اسم الجمرك وفلتر عدادات البيان
    --   P_PARAMETER2   START_DT           من تاريخ اختيار هجري 'YYYY-MM-MI'
    --   P_PARAMETER3   END_DT             إلى تاريخ اختيار هجري 'YYYY-MM-MI'
    --   P_PARAMETER4   P_DCLTN_ISN        الرقم المبدئي للبيان (فاضي = الكل)
    --   P_PARAMETER5   P_LIC_TYPE         نوع رخصة المخلص (فاضي = الكل)
    --   P_PARAMETER6   P_LIC_NBR          رقم الرخصة (فاضي = الكل)
    --   P_PARAMETER7   P_DCLTN_TYPE       1 وارد / 2 صادر
    --   P_PARAMETER8   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER9   P_REPORT_NO        رقم التقرير
    -- Q_1 زي الـ RDF بالحرف؛ &P_WHERE (AfterPForm) بقى شروط binds بنفس المعنى (فلتر التاريخ لما START_DT موجود بس).
    -- P_MFST_PORT_CD parameter في الـ RDF والفورم مش بيبعته: فاضي دايماً (spec D3).
    -- عدادات البيان CF_* بـ D.PORT_CD = P_CURR_PORT_CD (CF_DCLTN_CNTNRS بـ DCLTN_PORT_CD) زي الـ RDF.
    -- الـ break G_USER_ID فيه ITEM_GDS_DESC: بيان ليه أكتر من وصف بضاعة بيطلع أكتر من مجموعة (زي الـ RDF، spec D5).
    -- رقم / تاريخ البيان مخفيين لو 0 / 01-01-1300 (فروع الحاويات من غير بيان). CS_COUNT (م) بيتعد لكل مجموعة.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;
    FUNCTION CF_CHOOSEN_CNTNRSFormula (P_DCLTN_PORT_CD NUMBER, P_DCLTN_ISN NUMBER) RETURN NUMBER;
    FUNCTION CF_CHOOSEN_CNFormula (P_P_CURR_PORT_CD NUMBER, P_DCLTN_ISN NUMBER) RETURN NUMBER;
    FUNCTION CF_UNLD_CNTRSFormula (P_P_CURR_PORT_CD NUMBER, P_DCLTN_ISN NUMBER) RETURN NUMBER;
    FUNCTION CF_CHOOSEN_DOORFormula (P_P_CURR_PORT_CD NUMBER, P_DCLTN_ISN NUMBER) RETURN NUMBER;
    FUNCTION CF_CHOOSEN_MANUL_XRAYFormula (P_P_CURR_PORT_CD NUMBER, P_DCLTN_ISN NUMBER) RETURN NUMBER;
    FUNCTION CF_2Formula (P_P_CURR_PORT_CD NUMBER, P_DCLTN_ISN NUMBER) RETURN NUMBER;

    FUNCTION ARD_SPSS8958 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER7   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER8   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER9   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8958_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8958_ARD FOR LIB_APX_USR.SPSS8958_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8958_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8958_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8958_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8958_ARD TO CUSTOMS;
