-- =============================================================================
-- Package     : SPSS8416_ARD   (report SPSS8416.rdf "تقرير مختصر عن البوالص المفتحات بالجمرك" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8416.xml (Oracle Reports, data source CG$Q_DLVRD_ITEMS (VSSL_BL_ITEMS, VSSL_BLS, VSSL_MFSTS, SHIPS, SHPG_AGNTS, BL_OWNERS (+), PKG_TYPES, SEA_GOODS_TYPES, VSSL_CNTNRS (+); UNION ALL branch BL_STA_CD 4 with SEA_DLVY_ITEMS / SEA_DLVY_ORDERS) + CF_CG$G_DET_G)
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8416 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8416 through SPSS8416.PRINT_SPSS8416_ARD (ardpdf link; plsql/SPSS8416/spss8416_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-13      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8416_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8416_ARD';
   V_LAST_MODIFY_DT    VARCHAR2 (10) := '13-12-2026';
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
    --   P_PARAMETER1   P_CURR_PORT_CD     الجمرك (NVL(P_PORT_CD, P_CURR_PORT_CD) في الشاشة)
    --   P_PARAMETER2   P_STA_CD           البوالص المطلوبة 1..6 (بيأثر على إذن التسليم / البيان بس - CF_CG$G_DET_G)
    --   P_PARAMETER3   START_DT           بداية الفترة هجري 'YYYY-MM-MI'
    --   P_PARAMETER4   END_DT             نهاية الفترة هجري 'YYYY-MM-MI'
    --   P_PARAMETER5   P_MFST_NBR         رقم المانفيست (اختياري)
    --   P_PARAMETER6   P_MFST_DT          تاريخ المانفيست هجري 'YYYY-MM-MI' (اختياري)
    --   P_PARAMETER7   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER8   P_REPORT_NO        رقم التقرير
    -- الـ lexical &P_STA_CD1 و &P_ADD_WHERE متعلّقين (comment) في الـ RDF: الحالة مش بتفلتر السطور، الـ UNION ALL زي ما هو (فرع BL_STA_CD 0/1/2 + فرع 4 مع أذونات التسليم) - spec D2.
    -- فرع 4: SEA_DLVY_ORDERS.DCLTN_ISN NOT IN (بيانات ملغاة 9 للجمرك، نوع 1/2) يستبعد الأذن اللي من غير بيان (NULL)؛ متساب زي الـ RDF والعدّ في الشاشة متوحّد عليه (spec D3).
    -- CF_CG$G_DET_G (إذن التسليم / البيان لكل صنف لما BL_STA_CD = 4، الفرع حسب P_STA_CD) اتنفذ جوه اللوب بنفس الـ SELECT والـ EXCEPTION WHEN OTHERS.
    -- F_CNTNR_MRK: لما MARK_REQ = 1 بيتكتب ITEM_MARK بدل علامة الحاوية (format trigger).
    -- الترتيب: الـ ORDER BY متعلّق في الـ RDF؛ هنا مرتب بتاريخ التفريغ ثم المانفيست والبوليصة والصنف (spec D6).
    -- BeforeReport (ALTER SESSION NLS_DATE_FORMAT) مش لازم: التواريخ بتتكتب بـ TO_CHAR صريح.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;

    FUNCTION ARD_SPSS8416 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER7   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER8   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8416_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8416_ARD FOR LIB_APX_USR.SPSS8416_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8416_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8416_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8416_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8416_ARD TO CUSTOMS;
