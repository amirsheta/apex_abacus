-- =============================================================================
-- Package     : SPSS8195_ARD   (report SPSS8195.rdf "تقرير مانفيستات باخرة (حسب الاسم أو رقم IMO)" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8195.xml (Oracle Reports, data source Q_1 (SHIPS_CD, VSSL_MFSTS_CD, SD_PORTS) + CF_MFST_TYPE_DESC / CF_SHIP_CTRY_NM / CF_SHIP_TYPE_NAME)
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8195 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8195 through SPSS8195.PRINT_SPSS8195_ARD (ardpdf link; plsql/SPSS8195/spss8195_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-09      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8195_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8195_ARD';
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
    --   P_PARAMETER1   P_CURR_PORT_CD     الجمرك (اسم الجمرك في الهيدر بس: الـ RDF مالوش فلتر جمرك - spec D3)
    --   P_PARAMETER2   P_STD_NAME         اسم الباخرة الموحّد بين % (LIKE)، فاضي = الكل
    --   P_PARAMETER3   P_NTLY_CTRY_CD     جنسية الباخرة (فاضي = الكل)
    --   P_PARAMETER4   P_IMO              رقم IMO (فاضي = الكل)
    --   P_PARAMETER5   P_START_DT         من تاريخ هجري 'YYYY-MM-MI'
    --   P_PARAMETER6   P_END_DT           إلى تاريخ هجري 'YYYY-MM-MI'
    --   P_PARAMETER7   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER8   P_REPORT_NO        رقم التقرير
    -- الفلتر زي Q_1 بالحرف: (ARRVL_DT أو DPTR_DT BETWEEN الفترة)، VSSL_STD_NAME LIKE، IMO_CD، NTLY_CTRY_CD اختيارية.
    -- الترتيب: أعمدة break الـ G_L_SHP وبعدين ORDER BY VM.ARRVL_DT بتاع الكويري.
    -- عمود «تاريخ المغادرة» في الـ RDF بيطبع VM_UNLD_DT (تاريخ التفريغ) مش DPTR_DT: سبته زي الأصل - spec D5.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;
    FUNCTION CF_MFST_TYPE_DESCFormula (MFST_TYPE VARCHAR2) RETURN VARCHAR2;
    FUNCTION CF_SHIP_CTRY_NMFormula (NTLY_CTRY_CD VARCHAR2) RETURN VARCHAR2;
    FUNCTION CF_SHIP_TYPE_NAMEFormula (SHIP_TYPE_CD VARCHAR2) RETURN VARCHAR2;

    FUNCTION ARD_SPSS8195 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER7   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER8   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8195_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8195_ARD FOR LIB_APX_USR.SPSS8195_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8195_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8195_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8195_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8195_ARD TO CUSTOMS;
