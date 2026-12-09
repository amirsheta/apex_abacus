-- =============================================================================
-- Package     : SPSS8130_ARD   (report SPSS8130.rdf "تقرير المركبات بمنافست محدد" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8130.xml (Oracle Reports, data source CG$Q_VSSL_BL_ITEMS (VSSL_MFSTS, VSSL_BLS, VSSL_BL_ITEMS, SEA_GOODS_TYPES MARK_REQ = 1, BL_OWNERS, SHIPS, SHPG_AGNTS, SD_PORTS, FORIEGN_PORTS, COUNTRIES))
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8130 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8130 through SPSS8130.PRINT_SPSS8130_ARD (ardpdf link; plsql/SPSS8130/spss8130_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-09      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8130_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8130_ARD';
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
    --   P_PARAMETER1   P_CURR_PORT_CD     جمرك المانفيست (PORT في الشاشة)
    --   P_PARAMETER2   P_MFST_TYPE        نوع المانفيست
    --   P_PARAMETER3   P_MFST_NBR         رقم المانفيست
    --   P_PARAMETER4   P_MFST_DT          تاريخ المانفيست 'YYYY-MM-MI' (الفورم بيبعته 'MI-MM-RRRR')
    --   P_PARAMETER5   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER6   P_REPORT_NO        رقم التقرير
    -- الفلتر زي الـ RDF بالحرف: الأصناف اللي نوع بضاعتها MARK_REQ = 1 (مركبات) على المانفيست المحدد.
    -- مقارنة التاريخ زي الـ RDF: TO_CHAR(VM.MFST_DT,'MI-MM-RRRR') = TO_CHAR(:P_MFST_DT,'MI-MM-RRRR').
    -- الترتيب: الـ RDF من غير ORDER BY؛ هنا BL_SEQ ثم ITEM_SEQ (spec D5). CF_CG$G_* / CS_CG$G_* مش ظاهرة.
    -- BeforeReport (ALTER SESSION NLS_DATE_FORMAT) مش لازم: التواريخ بتتكتب بـ TO_CHAR صريح.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;
    FUNCTION vm_mfst_type_meanFormula (VM_MFST_TYPE NUMBER) RETURN VARCHAR2;

    FUNCTION ARD_SPSS8130 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8130_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8130_ARD FOR LIB_APX_USR.SPSS8130_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8130_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8130_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8130_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8130_ARD TO CUSTOMS;
