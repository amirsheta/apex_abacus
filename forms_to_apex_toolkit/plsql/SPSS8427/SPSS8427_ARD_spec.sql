-- =============================================================================
-- Package     : SPSS8427_ARD   (report SPSS8427.rdf "تقرير مختصر عن البوالص المفتحات بالجمرك" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8427.xml (Oracle Reports, data source CG$Q_DLVRD_ITEMS (SHPMTS_TRNFR_LETRS, SHPMTS_TRNFR_ITEMS, SHPMTS_TRNFR_MFSTS, PKG_TYPES, BL_OWNERS (+), SHIPS, SHPG_AGNTS (+), VSSL_MFSTS, VSSL_BLS, VSSL_CNTNRS (+), VSSL_BL_ITEMS, SEA_GOODS_TYPES) + &P_STA_CD1 / &P_ADD_WHERE + CF_CG$G_DET_G + R_1 (period))
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8427 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8427 through SPSS8427.PRINT_SPSS8427_ARD (ardpdf link; plsql/SPSS8427/spss8427_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-15      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8427_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8427_ARD';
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
    --   P_PARAMETER1   P_CURR_PORT_CD2    جمرك المانفيست (P_PORT_CD في الشاشة أو جمرك المستخدم - review D2)
    --   P_PARAMETER2   P_STA_CD           البوالص المطلوبة 1..6 (بديل &P_STA_CD1 و &P_ADD_WHERE)
    --   P_PARAMETER3   P_LIST_SHPMT       نوع الإرسالية (CG_REF_CODES SHPMT_TYPE، فاضي = الكل)
    --   P_PARAMETER4   START_DT           بداية الفترة هجري 'YYYY-MM-MI'
    --   P_PARAMETER5   END_DT             نهاية الفترة هجري 'YYYY-MM-MI'
    --   P_PARAMETER6   P_CURR_PORT_CD     جمرك المستخدم (اسم الجمرك في الهيدر، STATS_DCLTNS في CF_CG$G_DET_G)
    --   P_PARAMETER7   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER8   P_REPORT_NO        رقم التقرير
    -- &P_STA_CD1 و &P_ADD_WHERE (نص SQL بيتبني في CHECK_VAL) اتكتبوا شروط بـ bind على P_STA_CD بنفس القيم: 1 (0,1,21,24) / 2 (2,22) / 3 (الكل) / 4 (0,1,21) / 5 و 6 حالة 24 + EXISTS إذن تسليم بدون بيان / ببيان مش 9.
    -- الفترة: الـ RDF بيخفي السطر في format trigger R_1 لما TO_CHAR(VYG_UNLD_DT, RRRR-MM-MI) برة الفترة؛ هنا نفس المقارنة في الـ WHERE (نفس شرط العدّ في الشاشة).
    -- الجمرك: الشرط STM.SRCE_PORT_CD = :P_CURR_PORT_CD2 متعلّق في الـ RDF والعدّ في الشاشة VB.PORT_CD BETWEEN 1 AND 100؛ هنا VB.PORT_CD = P_CURR_PORT_CD2 في الاتنين لأن CF_CG$G_DET_G بيدوّر إذن التسليم بالجمرك ده - review D2.
    -- CF_CG$G_DET_G (إذن التسليم / البيان لما BL_STA_CD في 22 أو 24، الفرع حسب P_STA_CD، وبيان الإحصاء STATS_DCLTNS بجمرك المستخدم) اتنفذ جوه اللوب بنفس الـ SELECT والـ EXCEPTION WHEN OTHERS.
    -- F_CNTNR_MRK: لما SEA_GOODS_TYPES.MARK_REQ = 1 بيتطبع ITEM_MARK مكان رقم الحاوية.
    -- CF_2 (نوع الإرسالية في العنوان): الـ RDF ثابت 1..9 ومش متطابق مع أكواد CG_REF_CODES SHPMT_TYPE اللي في القائمة؛ هنا RV_MEANING من CG_REF_CODES - review D4.
    -- الترتيب: ORDER BY STL_VYG_UNLD_DT, ITEM_SEQ2 زي الـ RDF.
    -- BeforeReport (ALTER SESSION NLS_DATE_FORMAT) مش لازم: التواريخ بتتكتب بـ TO_CHAR صريح.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;

    FUNCTION ARD_SPSS8427 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER7   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER8   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8427_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8427_ARD FOR LIB_APX_USR.SPSS8427_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8427_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8427_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8427_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8427_ARD TO CUSTOMS;
