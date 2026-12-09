-- =============================================================================
-- Package     : SPSS8140_ARD   (report SPSS8140.rdf "شاشة تقرير بوالص الشحن التي تخص مالك محدد أو وكيل شحن محدد" as an ARD report)
-- Source      : forms/SPSS/reports/SPSS8140.xml (Oracle Reports, data source CG$Q_VSSL_BLS (VSSL_BLS, VSSL_MFSTS, SHIPS, SHPG_AGNTS x2, FORIEGN_PORTS, COUNTRIES x2, BL_OWNERS (+)) + CG$Q_VSSL_BL_ITEMS (VSSL_BL_ITEMS, PKG_TYPES, VSSL_CNTNRS (+), CNTNR_TYPES (+)) linked on the BL keys)
-- Pattern     : ARD reports (Forms_to_APEX standard 13-c, DEC-014 / DEC-024), as plsql/Shared/DCLN3300_ARD
--               and plsql/IMPR2110/IMPR2110_ARD: ARD_SPSS8140 returns the report as HTML, the ARD server (ardpdf)
--               turns it into PDF.
-- Called from : page 8140 through SPSS8140.PRINT_SPSS8140_ARD (ardpdf link; plsql/SPSS8140/spss8140_body.sql).
-- Generated   : scripts/gen_ard_spss_reports.py (a change goes there, then re-run)
-- Author      : Claude Code      Created: 2026-12-09      Version: 001
-- Status      : NOT COMPILED. Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE LIB_APX_USR.SPSS8140_ARD
AS
   V_PKG_VERSION       VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_QC    VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   V_PKG_VERSION_DEV   VARCHAR2 (100) := 'VERSION NO. IS:' || '001';
   FUNCTION PKG_VERSION
      RETURN VARCHAR2;
   V_PACKAGE_NAME      VARCHAR2 (50) := 'SPSS8140_ARD';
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
    --   P_PARAMETER1   P_CURR_PORT_CD     الجمرك (PORT في الشاشة)
    --   P_PARAMETER2   START_DT           بداية الفترة 'YYYY-MM-MI' (الفورم بيبعته 'MI-MM-RRRR')
    --   P_PARAMETER3   END_DT             نهاية الفترة 'YYYY-MM-MI'
    --   P_PARAMETER4   P_MFST_TYPE        نوع المانفيست
    --   P_PARAMETER5   P_MFST_NBR         رقم المانفيست (لما الفترة فاضية)
    --   P_PARAMETER6   P_MFST_DT          تاريخ المانفيست 'YYYY-MM-MI'
    --   P_PARAMETER7   P_OWNER_NBR        رقم المالك (مع المانفيست)
    --   P_PARAMETER8   P_OWNER_NAME       اسم المالك (LIKE مع الفترة، وعنوان «للمالك»)
    --   P_PARAMETER9   P_SHIP_AGENT_NBR   رقم وكيل الشحن
    --   P_PARAMETER10  P_SHMNT_AGNT_NAME  اسم وكيل الشحن (العنوان)
    --   P_PARAMETER11  P_MODULE_NAME      عنوان التقرير
    --   P_PARAMETER12  P_REPORT_NO        رقم التقرير
    -- الفلتر زي الـ RDF بالحرف: فرعين - الفترة (START_DT / END_DT بـ RRRR-MM-MI + النوع + اسم المالك LIKE) أو المانفيست (النوع / الرقم / TO_CHAR(MFST_DT,'MI-MM-RRRR') + رقم المالك)، ووكيل الشحن في الحالتين.
    -- الـ parameter SHIP_AGENT_NBR في الـ RDF مش مستخدم (الفلتر على P_SHIP_AGENT_NBR) فمش متبعت.
    -- الأصناف: CG$Q_VSSL_BL_ITEMS مربوطة بمفاتيح البوليصة (links الـ RDF)، وفيها VC.PORT_CD = :P_CURR_PORT_CD على join خارجي: الصنف اللي من غير حاوية مش بيطلع (زي الـ RDF، spec D7).
    -- الترتيب: الـ RDF MFST_DT2, MFST_NBR2, SHPG_AGNT_NBR؛ هنا اتزود BL_SEQ والأصناف بـ ITEM_SEQ (spec D8).
    -- BeforeReport (ALTER SESSION NLS_DATE_FORMAT) مش لازم: التواريخ بتتكتب بـ TO_CHAR صريح.

    -- الـ formula columns بتاعة الـ RDF بنفس الكود، بتتنادى من جوه الكويري أو اللوب زي الريفرنس
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;
    FUNCTION cf_mfst_type_meanFormula (VM_MFST_TYPE NUMBER) RETURN VARCHAR2;
    FUNCTION CF_dateFormula (START_DT DATE, END_DT DATE) RETURN VARCHAR2;
    FUNCTION CF_1Formula (P_OWNER_NAME VARCHAR2, P_SHMNT_AGNT_NAME VARCHAR2) RETURN VARCHAR2;
    FUNCTION CF_title_shp_agFormula (P_OWNER_NAME VARCHAR2, P_SHMNT_AGNT_NAME VARCHAR2) RETURN VARCHAR2;

    FUNCTION ARD_SPSS8140 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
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
                           P_PARAMETER12  IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB;
END SPSS8140_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8140_ARD FOR LIB_APX_USR.SPSS8140_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8140_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8140_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8140_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8140_ARD TO CUSTOMS;
