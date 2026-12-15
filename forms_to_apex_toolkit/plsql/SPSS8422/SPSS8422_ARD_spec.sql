-- =============================================================================
-- Package     : SPSS8422_ARD   (report SPSS8422.rdf "تقرير بوالص تخص وكيل الشحن / مالك على رحلة" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8422.xml (Oracle Reports, data source CG$Q_VSSL_BL_ITEMS (SHPMTS_TRNFR_LETRS / _MFSTS / _ITEMS, SD_PORTS x2, VSSL_BL_ITEMS, VSSL_BLS, VSSL_MFSTS, SHIPS, SHPG_AGNTS, BL_OWNERS (+), FORIEGN_PORTS, COUNTRIES, PKG_TYPES, VSSL_CNTNRS (+), CNTNR_TYPES (+), CG_REF_CODES (+) x2))
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8422 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8422 through SPSS8422.PRINT_SPSS8422_ARD (ardpdf link; plsql/SPSS8422/spss8422_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-15      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8422_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8422_ARD';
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
    --   P_PARAMETER1   P_CURR_PORT_CD2    الجمرك (NVL(P_PORT_CD, جمرك المستخدم) في الشاشة)
    --   P_PARAMETER2   P_OWNER_NAME       اسم المالك بعد ما الشاشة تحطه بين % و % (زي CHECK_VAL)
    --   P_PARAMETER3   P_SHPG_AGNT_NBR    رقم وكيل الشحن (الوكيل الملاحي للمانفيست)
    --   P_PARAMETER4   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER5   P_REPORT_NO        رقم التقرير
    -- الفلتر زي الـ RDF بالحرف: VB.PORT_CD = P_CURR_PORT_CD2 و VB.MFST_TYPE = 1 و VB.BL_STA_CD IN (0,1,21) والوكيل / المالك اختياريين (الشاشة بتطلب واحد منهم على الأقل).
    -- مفيش فلتر على الرحلة: التقرير بيطلع كل رحلات التحويل اللي عليها أصناف البوالص دي (spec D2).
    -- الترتيب: الـ RDF ORDER BY STL.VYG_UNLD_DT, VM.UNLD_DT والمجموعات بتتكسر على الرحلة والمانفيست والبوليصة؛ هنا مرتب بمفاتيح الجروبات بعد تاريخ التفريغ (spec D4).
    -- BeforeReport (ALTER SESSION NLS_DATE_FORMAT) مش لازم: التواريخ بتتكتب بـ TO_CHAR صريح.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;

    FUNCTION ARD_SPSS8422 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8422_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8422_ARD FOR LIB_APX_USR.SPSS8422_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8422_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8422_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8422_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8422_ARD TO CUSTOMS;
