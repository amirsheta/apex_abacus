-- =============================================================================
-- Package     : SPSS8806_ARD   (report SPSS8806.rdf "إحصائية بالمعاملات المفسوحة" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8806.xml (Oracle Reports, data source Q_CLRNCE_DT + Q_IMP_CNTNRS_AREA_NODCLTN / Q_IMP_CNTNRS_DEPOSIT_NODCLTN / Q_IMP_CNTNRS_TRANSHIP_NODCLTN / Q_IMP_CNTNRS_UNCLEARD + CF_DCLTN_STA_DESC + CS_* / CP_* / CF_CS_SUM1 / CF_ALL_CNTNRS + MODULE_NAME + CF_date + PORT_NAME)
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8806 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8806 through SPSS8806.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS8806/spss8806_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-15      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8806_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8806_ARD';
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
    --   P_PARAMETER2   START_DT           من تاريخ التفريغ 'YYYY-MM-MI' (لـ P_DATE_SELECT = 2 بس)
    --   P_PARAMETER3   END_DT             إلى تاريخ التفريغ 'YYYY-MM-MI' (إجباري)
    --   P_PARAMETER4   P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER5   P_REPORT_NO        رقم التقرير
    --   P_PARAMETER6   P_DATE_SELECT      1 = حتى تاريخ END_DT / 2 = خلال الفترة START_DT .. END_DT
    --   P_PARAMETER7   P_PORT_TYPE        نوع الجمرك (بارامتر الموديول؛ 2 = بيانات جمرك 30 - AfterPForm)
    -- الكويريز Q_CLRNCE_DT / Q_IMP_CNTNRS_AREA_NODCLTN / Q_IMP_CNTNRS_DEPOSIT_NODCLTN / Q_IMP_CNTNRS_TRANSHIP_NODCLTN / Q_IMP_CNTNRS_UNCLEARD زي الـ RDF (أيام التفريغ VSSL_MFSTS.UNLD_DT للمانيفستات الواردة MFST_TYPE 1).
    -- AfterPForm: P_PORT_TYPE = 2 -> البيانات من جمرك 30 واسم الجمرك المختار في العنوان (spec D3).
    -- أعمدة الحالات = DECODE (DCLTN_STA_CD, 1,3,4,5,6,7 / 999) من DCLTN_STATUS نوع 1، و 999 (أخرى) دايماً (spec D4).
    -- الفترة: لآخر ثانية في يوم النهاية (spec D5).

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;

    FUNCTION ARD_SPSS8806 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER7   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8806_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8806_ARD FOR LIB_APX_USR.SPSS8806_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8806_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8806_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8806_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8806_ARD TO CUSTOMS;
