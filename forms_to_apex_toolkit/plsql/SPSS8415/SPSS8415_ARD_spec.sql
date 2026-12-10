-- =============================================================================
-- Package     : SPSS8415_ARD   (report SPSS8415.rdf "تقرير مختصر عن البوالص المفتحات بالجمرك" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8415.xml (Oracle Reports, data source Q_1 (VSSL_BL_ITEMS, VSSL_BLS, VSSL_MFSTS, SHIPS, SHPG_AGNTS, BL_OWNERS (+), PKG_TYPES, SEA_GOODS_TYPES, VSSL_CNTNRS (+); UNION ALL branch BL_STA_CD 4 with SEA_DLVY_ITEMS / SEA_DLVY_ORDERS) + CF_CG$G_DET_G, CF_PORT_CNTRCTR_NM, CF_MAF_PORT_CNTRCTR_NM, CF_SHIP_CTRY_NM)
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8415 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8415 through SPSS8415.PRINT_SPSS8415_ARD (ardpdf link; plsql/SPSS8415/spss8415_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-10      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8415_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8415_ARD';
   V_LAST_MODIFY_DT    VARCHAR2 (10) := '10-12-2026';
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
    --   P_PARAMETER2   P_STA_CD           البوالص المطلوبة 1..6 (بدل الـ lexicals P_STA_CD1 / P_ADD_WHERE)
    --   P_PARAMETER3   START_DT           بداية الفترة هجري 'YYYY-MM-MI'
    --   P_PARAMETER4   END_DT             نهاية الفترة هجري 'YYYY-MM-MI'
    --   P_PARAMETER5   P_MFST_NBR         رقم المانفيست (اختياري)
    --   P_PARAMETER6   P_MFST_DT          تاريخ المانفيست هجري 'YYYY-MM-MI' (اختياري)
    --   P_PARAMETER7   P_SHIP_AGENT_NBR   وكيل الشحن (اختياري)
    --   P_PARAMETER8   P_PORT_CONTRACTORS شركة التفريغ (اختياري)
    --   P_PARAMETER9   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER10  P_REPORT_NO        رقم التقرير
    -- الـ lexical &P_STA_CD1 و &P_ADD_WHERE اتحولوا لفروع P_STA_CD بـ binds (من غير SQL ديناميكي)، نفس الشروط اللي كانت الشاشة بتبعتها؛ الـ UNION ALL بتاع الـ RDF زي ما هو (فرع BL_STA_CD 0/1/2 + فرع 4 مع أذونات التسليم).
    -- فرع 4 في الـ RDF: SEA_DLVY_ORDERS.DCLTN_ISN NOT IN (...) يستبعد الأذن اللي من غير بيان (NULL)، فاختيار 5 مبيطلعش سطور؛ متساب زي الـ RDF والعدّ في الشاشة متوحّد عليه (spec D3 محتاج قرار).
    -- CF_CG$G_DET_G (إذن التسليم / البيان لكل صنف لما BL_STA_CD = 4) و CF_PORT_CNTRCTR_NM اتنفذوا جوه اللوب بنفس الـ SELECT والـ EXCEPTION WHEN OTHERS؛ CF_MAF_PORT_CNTRCTR_NM و CF_SHIP_CTRY_NM مرة لكل مانفيست.
    -- F_CNTNR_MRK: لما MARK_REQ = 1 بيتكتب ITEM_MARK بدل علامة الحاوية (format trigger).
    -- الترتيب: الـ RDF ORDER BY BL_SEQ22, VM_UNLD_DT, ITEM_SEQ2 مع break على المانفيست؛ هنا المانفيست أولاً.
    -- BeforeReport (ALTER SESSION NLS_DATE_FORMAT) مش لازم: التواريخ بتتكتب بـ TO_CHAR صريح.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;

    FUNCTION ARD_SPSS8415 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER7   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER8   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER9   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER10  IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8415_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8415_ARD FOR LIB_APX_USR.SPSS8415_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8415_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8415_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8415_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8415_ARD TO CUSTOMS;
