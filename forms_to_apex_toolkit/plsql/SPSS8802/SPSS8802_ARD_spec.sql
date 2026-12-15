-- =============================================================================
-- Package     : SPSS8802_ARD   (report SPSS8802.rdf "إحصائية بالمعاملات المفسوحة" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8802.xml (Oracle Reports, data source CG$Q_DCLTN_GATE_TRAN (matrix) + Q_2 / Q_3 / Q_4 / Q_5 / Q_7 / Q_8 + CF_1 + CS_* + CF_date + PORT_NAME)
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8802 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8802 through SPSS8802.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS8802/spss8802_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-15      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8802_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8802_ARD';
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
    --   P_PARAMETER1   P_CURR_PORT_CD     الجمرك (:PORT في الفورم)
    --   P_PARAMETER2   START_DT           من تاريخ فسح 'YYYY-MM-MI' (إجباري)
    --   P_PARAMETER3   END_DT             إلى تاريخ فسح 'YYYY-MM-MI' (إجباري)
    --   P_PARAMETER4   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER5   P_REPORT_NO        رقم التقرير
    -- الكويريز CG$Q_DCLTN_GATE_TRAN / Q_3 / Q_4 / Q_5 / Q_7 والـ CF_1 زي الـ RDF بالحرف (من غير التعليقات).
    -- صفوف المصفوفة = تواريخ CG$Q_DCLTN_GATE_TRAN (فيها كل تواريخ Q_2 من الفرع الثالث)، الأعمدة = أنواع COLL_ORDR_CTGRY 1..4 مرتبة بالكود (spec D4).
    -- الفترة: BETWEEN START_DT AND END_DT في الـ RDF؛ هنا لآخر ثانية في يوم النهاية عشان اليوم يدخل كامل (spec D5).
    -- CF_1: SUM_ISN44 / SUM_ISN66 بنفس الحساب (أي جزء NULL يخلي الخلية فاضية زي الـ RDF - spec D6). P_DCLTN_TYPE مش مستخدم في الـ RDF.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;

    FUNCTION ARD_SPSS8802 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8802_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8802_ARD FOR LIB_APX_USR.SPSS8802_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8802_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8802_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8802_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8802_ARD TO CUSTOMS;
