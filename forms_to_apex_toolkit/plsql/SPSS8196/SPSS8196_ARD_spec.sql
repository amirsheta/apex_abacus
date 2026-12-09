-- =============================================================================
-- Package     : SPSS8196_ARD   (report SPSS8196.rdf "شاشة تقرير بوالص الشحن التي تخص مالك محدد أو وكيل شحن محدد" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8196.xml (Oracle Reports, data source CG$Q_VSSL_BLS (VSSL_BLS, BL_OWNERS) - endorsed BLs (ENDORSEMENT = 1, ENDORSEMENT_DATE not null))
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8196 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8196 through SPSS8196.PRINT_SPSS8196_ARD (ardpdf link; plsql/SPSS8196/spss8196_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-09      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8196_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8196_ARD';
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
    --   P_PARAMETER1   P_CURR_PORT_CD     الجمرك (PORT في الشاشة - spec D2)
    --   P_PARAMETER2   START_DT           بداية فترة التجيير 'YYYY-MM-MI' (الفورم بيبعته 'MI-MM-RRRR')
    --   P_PARAMETER3   END_DT             نهاية فترة التجيير 'YYYY-MM-MI'
    --   P_PARAMETER4   P_MFST_TYPE        نوع المانفيست
    --   P_PARAMETER5   P_MFST_NBR         رقم المانفيست (لما الفترة فاضية)
    --   P_PARAMETER6   P_MFST_DT          تاريخ المانفيست 'YYYY-MM-MI'
    --   P_PARAMETER7   P_OWNER_NBR        رقم المالك (مع المانفيست)
    --   P_PARAMETER8   P_OWNER_NAME       اسم المالك (LIKE مع الفترة، وعنوان «للمالك»)
    --   P_PARAMETER9   P_SHIP_AGENT_NBR   رقم وكيل الشحن
    --   P_PARAMETER10  P_SHMNT_AGNT_NAME  اسم وكيل الشحن (العنوان)
    --   P_PARAMETER11  P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER12  P_REPORT_NO        رقم التقرير
    --   P_PARAMETER13  P_OWNERNAMEPART    جزء من اسم المالك (مُعرّف في الـ RDF ومش مستخدم في الـ query - spec D3)
    -- الفلتر زي الـ RDF بالحرف: فرعين - فترة التجيير (ENDORSEMENT_DATE بـ RRRR-MM-MI + النوع + اسم المالك LIKE) أو المانفيست (النوع / الرقم / TO_CHAR(MFST_DT,'MI-MM-RRRR') + رقم المالك)، ووكيل الشحن في الحالتين، و ENDORSEMENT = 1 و ENDORSEMENT_DATE IS NOT NULL؛ BL_OWNERS join داخلي.
    -- P_OWNERNAMEPART مستقبَل ومش مستخدم (زي الـ RDF؛ spec D3).
    -- م = SERIAL_NO (count على مستوى التقرير = عداد السطور)، والإجمالي «عدد البوالص المجيرة للفترة» = CS_1.
    -- OLD_OWNER_NAME في الـ RDF بيرجع NULL دايماً ومش في الـ layout فمش متنقل.
    -- BeforeReport (ALTER SESSION NLS_DATE_FORMAT) مش لازم: التواريخ بتتكتب بـ TO_CHAR صريح.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;
    FUNCTION CF_dateFormula (START_DT DATE, END_DT DATE) RETURN VARCHAR2;
    FUNCTION CF_1Formula (P_OWNER_NAME VARCHAR2, P_SHMNT_AGNT_NAME VARCHAR2) RETURN VARCHAR2;
    FUNCTION CF_title_shp_agFormula (P_OWNER_NAME VARCHAR2, P_SHMNT_AGNT_NAME VARCHAR2) RETURN VARCHAR2;

    FUNCTION ARD_SPSS8196 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER7   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER8   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER9   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER10  IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER11  IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER12  IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER13  IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8196_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8196_ARD FOR LIB_APX_USR.SPSS8196_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8196_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8196_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8196_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8196_ARD TO CUSTOMS;
