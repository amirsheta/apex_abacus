-- =============================================================================
-- Package     : SPSS8110_ARD   (report SPSS8110.rdf "بيانات البوالص والأصناف على المانفيست" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8110.xml (Oracle Reports, data source CG$Q_VSSL_BLS (VSSL_BLS, VSSL_MFSTS, BL_OWNERS, SHIPS, SHPG_AGNTS, FORIEGN_PORTS, COUNTRIES, CG_REF_CODES) + CG$Q_VSSL_BL_ITEMS (VSSL_BL_ITEMS, VSSL_CNTNRS, CNTNR_TYPES, PKG_TYPES))
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8110 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8110 through SPSS8110.PRINT_SPSS8110_ARD (ardpdf link; plsql/SPSS8110/spss8110_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-09      Version: 001
-- Status      : NOT COMPILED. Depends on HIJDATE_DB (no logo: the RDF margin has none).
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8110_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8110_ARD';
   V_LAST_MODIFY_DT    VARCHAR2 (10) := '09-12-2026';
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
    --   P_PARAMETER1   P_CURR_PORT_CD     جمرك المانفيست (P_PORT_CD في الشاشة؛ جمرك المستخدم لو مش 99)
    --   P_PARAMETER2   P_MFST_TYPE        نوع المانفيست
    --   P_PARAMETER3   P_MFST_NBR         رقم المانفيست
    --   P_PARAMETER4   P_MFST_DT          تاريخ المانفيست 'YYYY-MM-MI' (الفورم بيبعته 'MI-MM-RRRR')
    --   P_PARAMETER5   P_BL_SEQ           مسلسل البوليصة (فاضي = كل البوالص)
    --   P_PARAMETER6   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER7   P_REPORT_NO        رقم التقرير
    -- الفلتر زي الـ RDF بالحرف (VB.PORT_CD / VM.MFST_TYPE / VB.MFST_NBR / VM.MFST_DT، و BL_SEQ اختياري).
    -- الـ links بين CG$Q_VSSL_BLS و CG$Q_VSSL_BL_ITEMS (sqlClause where على PORT_CD / MFST_TYPE / MFST_NBR / MFST_DT /
    -- BL_SEQ) بقت شرط جوه كويري الأصناف. الأصناف مترتبة بـ ITEM_SEQ (الـ RDF من غير ORDER BY - spec D6).
    -- TOT_WIGHT = SUM(ACTL_WGT) لكل بوليصة (reset CG$G_VSSL_BLS). BeforeReport (ALTER SESSION NLS_DATE_FORMAT)
    -- مش لازم: التواريخ بتتكتب بـ TO_CHAR صريح. CF_CG$G_* / CS_CG$G_* (عدادات الـ template) مش ظاهرة في الـ layout.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION CF_1Formula (VM_MFST_TYPE NUMBER) RETURN VARCHAR2;

    FUNCTION ARD_SPSS8110 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER7   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8110_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8110_ARD FOR LIB_APX_USR.SPSS8110_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8110_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8110_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8110_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8110_ARD TO CUSTOMS;
