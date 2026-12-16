-- =============================================================================
-- Package body: SPSS8953_ARD   (matches SPSS8953_ARD_spec.sql)   Version: 001
-- Layout of SPSS8953.rdf (landscape, right to left):
--   margin : port name, title P_MODULE_NAME + V_DATE, report number, page x of y
--   R_1 per inspector (G_USER_ID): رمز المشغل، اسمه
--   R_CG$G_DET_G: م, تاريخ الفحص, الوقت, رقم البيان, تاريخ البيان, نوع البيان, اسم المستورد, اسم المخلص, رقم الحاوية, وصف البضاعة, نتيجة الفحص
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8953_ARD
AS

    FUNCTION PKG_VERSION RETURN VARCHAR2 IS
    BEGIN
        RETURN (V_PKG_VERSION);
    END PKG_VERSION;

    -- خلية جدول: القيمة escaped، والـ style اختياري
    FUNCTION HTML_CELL (P_VALUE VARCHAR2, P_STYLE VARCHAR2 DEFAULT NULL) RETURN VARCHAR2 IS
    BEGIN
        RETURN '<td' || CASE WHEN P_STYLE IS NOT NULL THEN ' style="' || P_STYLE || '"' END || '>'
               || APEX_ESCAPE.HTML (P_VALUE) || '</td>';
    END HTML_CELL;

    -- عنوان وقيمة (زي boilerplate + field في الـ RDF)
    FUNCTION LABEL_VALUE (P_LABEL VARCHAR2, P_VALUE VARCHAR2) RETURN VARCHAR2 IS
    BEGIN
        RETURN '<span class="lbl">' || P_LABEL || ' </span><span class="val">' || APEX_ESCAPE.HTML (P_VALUE) || '</span>';
    END LABEL_VALUE;

    -- V_PORT_NAME_SEC1FormatTrigger من الـ RDF: SRW.SET_FIELD_CHAR(0, V_NAME) -> بترجع الاسم؛ جمرك 99 من غير اسم
    FUNCTION V_PORT_NAME_SEC1FormatTrigger (P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2 IS
    V_NAME VARCHAR2(100);
    BEGIN
    	IF P_CURR_PORT_CD = '99' THEN
    	RETURN(NULL);
    	ELSE

      SELECT PORT_NAME
      INTO   V_NAME
      FROM   SD_PORTS
      WHERE  PORT_CD = P_CURR_PORT_CD ;
     	RETURN(V_NAME);
     END IF;
    EXCEPTION
    	WHEN NO_DATA_FOUND THEN
    	RETURN(NULL);
    END;

    -- V_INSPCT_RESULTSFormula
    FUNCTION V_INSPCT_RESULTSFormula (P_INSPCT_RESULT_CD NUMBER) RETURN VARCHAR2 IS
    V_NAME VARCHAR2(200);
    BEGIN
       SELECT ' '||RV_MEANING INTO V_NAME FROM CG_REF_CODES
        WHERE RV_LOW_VALUE = TO_CHAR(P_INSPCT_RESULT_CD) AND RV_DOMAIN = 'INSPCT_RESULTS';
       RETURN (V_NAME);
    EXCEPTION
       WHEN NO_DATA_FOUND THEN RETURN (NULL);
    END;

    -- CF_DCLTN_TYPE_DESCFormula
    FUNCTION CF_DCLTN_TYPE_DESCFormula (P_DCLTN_TYPE_CD NUMBER) RETURN VARCHAR2 IS
    V_DESC VARCHAR2(100);
    BEGIN
       SELECT TYPE_NAME INTO V_DESC FROM DCLTN_TYPES WHERE TYPE_ID = P_DCLTN_TYPE_CD;
       RETURN (V_DESC);
    EXCEPTION
       WHEN OTHERS THEN RETURN (NULL);
    END;

    -- CF_IMPRFormula
    FUNCTION CF_IMPRFormula (P_DEC_IMPR_NAME VARCHAR2, P_DO_IMPR_NAME VARCHAR2, P_OWNER_NAME VARCHAR2,
                             P_OWNER_ENG_NAME VARCHAR2) RETURN VARCHAR2 IS
    BEGIN
       IF P_DEC_IMPR_NAME IS NOT NULL THEN RETURN (P_DEC_IMPR_NAME);
       ELSIF P_DO_IMPR_NAME IS NOT NULL THEN RETURN (P_DO_IMPR_NAME);
       ELSIF P_OWNER_NAME IS NOT NULL AND LENGTH(LTRIM(RTRIM(P_OWNER_NAME))) > 2 THEN RETURN (P_OWNER_NAME);
       ELSIF P_OWNER_ENG_NAME IS NOT NULL THEN RETURN (P_OWNER_ENG_NAME);
       ELSE RETURN (' ');
       END IF;
    END;

    FUNCTION ARD_SPSS8953 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER7   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB
    IS
        retVal                 CLOB;
        v_p_mfst_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER2);
        v_start_dt             DATE := TO_DATE (TRIM (P_PARAMETER3), 'YYYY-MM-MI');   -- Hijri, as the RDF START_DT
        v_end_dt               DATE := TO_DATE (TRIM (P_PARAMETER4), 'YYYY-MM-MI');
        v_p_user_id            VARCHAR2 (100) := TRIM (P_PARAMETER5);
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER6;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER7;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_title                VARCHAR2 (500);   -- V_DATE
        v_prev_user            VARCHAR2 (100);   -- G_USER_ID break
        v_first                BOOLEAN := TRUE;
        v_cs_seq               NUMBER := 0;      -- CS_SEQ (reset = report)
    BEGIN
        DBMS_LOB.createtemporary (retVal, TRUE);

        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        IF v_start_dt IS NOT NULL THEN   -- V_DATEFormula
            v_title := 'من تاريخ : ' || TO_CHAR (v_start_dt, 'MI-MM-YYYY') || ' إلى تاريخ : ' || TO_CHAR (v_end_dt, 'MI-MM-YYYY');
        END IF;
        dbms_lob.append (retVal, '<head><style>
.MRD-Header{ display:none; }
.MRDFooter{ position: fixed; bottom: 0px; width: 100%; }
th{ text-align:center; }
.MRD-Body tr{ -fs-page-break-min-height:5mm; }
.ARDHeader{ width:100%; }
body, table, td, p { font-family: Somar; }
.grp{ width:100%; margin:12px 0 2px 0; page-break-inside: avoid; }
.grp td{ font-size:11px; padding:2px 4px; }
.data{ border-collapse:collapse; width:100%; table-layout:fixed; -fs-table-paginate: paginate; }
.data td{ border:1px solid #a5a5a5; padding:3px 6px; text-align:center; font-size:11px; color:#707070; }
.data th{ border:1px solid #a5a5a5; padding:4px 6px; font-size:11px; color:#ffffff; background:#0e0f50; font-weight:normal; }
.data tr{ page-break-inside: avoid; }
.lbl{ color:#0e0f50; font-size:11px; }
.val{ color:#707070; font-size:11px; }
@page {
   background: white;
   margin-top: 20px;
   margin-bottom: 40px;
   margin-left: 30px;
   margin-right: 30px;
   size: A4 landscape;
   @bottom-center { content: "صفحة " counter(page) " من " counter(pages); direction: rtl; font-family: Somar; font-size: 10px; color: #0e0f50; }
}
</style></head>');

        -- الهيدر بيتكرر في كل صفحة: اسم الجمرك يمين، اللوجو في النص، الرقم / التاريخ / المرفقات شمال، والعنوان تحت
        dbms_lob.append (retVal, '
<div class="MRD-BODYMaster" dir="rtl">
<div class="MRD-Header"><table border="0" cellpadding="1" cellspacing="1" style="width:100%;"><tbody><tr><td></td></tr></tbody></table></div>
<div class="MRD-Body">
<table class="main-table" style="width: 100%;">
<thead>
  <tr>
    <td><div class="ARDHeader">
      <table border="0" cellpadding="1" cellspacing="1" dir="rtl" style="width:100%;table-layout:fixed;">
        <tbody>
          <tr>
            <td style="width:25%;vertical-align:bottom;"><span style="color:#0e0f50;font-size:12px;font-weight:bold;">' || APEX_ESCAPE.HTML (v_port_name) || '</span></td>
            <td style="width:50%;text-align:center;">');
        dbms_lob.append (retVal, ARD_LOGO.IMG (85, 335, NULL, 'LOGO1.jpg'));   -- اللوجو Static File في الأبلكيشن (DEC-034)، في نص الصفحة
        dbms_lob.append (retVal, '</td>
            <td style="width:25%;text-align:left;vertical-align:top;">
              <p class="lbl" style="margin:2px;">الرقم :</p>
              <p class="lbl" style="margin:2px;">التاريخ :</p>
              <p class="lbl" style="margin:2px;">المرفقات :</p>
            </td>
          </tr>
        </tbody>
      </table>
      <p style="text-align:center;margin:2px;"><span style="color:#0e0f50;font-size:14px;font-weight:bold;">' || APEX_ESCAPE.HTML (v_p_module_name) || '</span></p>
      <p style="text-align:center;margin:2px;"><span style="color:#0e0f50;font-size:12px;">' || APEX_ESCAPE.HTML (v_title) || '</span></p>
    </div></td>
  </tr>
</thead>
<tfoot>
  <tr>
    <td><div class="MRDFooter">
      <table border="0" cellpadding="1" cellspacing="1" dir="rtl" style="width:100%;">
        <tbody>
          <tr>
            <td style="font-size:11px;color:#0e0f50;">رقم التقرير: <span style="color:#707070;">' || APEX_ESCAPE.HTML (v_p_report_no) || '</span></td>
            <td style="font-size:11px;color:#0e0f50;">تاريخه : <span style="color:#707070;">' || TO_CHAR (HIJDATE_DB.CUR_HIJ_DATE, 'MI-MM-YYYY') || '</span> هـ
               / <span style="color:#707070;">' || TO_CHAR (SYSDATE, 'DD-MM-YYYY') || '</span> م</td>
          </tr>
        </tbody>
      </table>
    </div></td>
  </tr>
</tfoot>
<tbody>
  <tr>
    <td>');

        FOR q IN (SELECT * FROM (
SELECT
VCI.INSPCT_ACTN_DATE INSPCT_ACTN_DATE,
VCI.INSPCT_ACTN_TIME INSPCT_ACTN_TIME,
VCI.CNTNR_SEQ CNTNR_SEQ,
VCI.INSPCT_ACTN_SEQ INSPCT_ACTN_SEQ,
VCI.USER_ID USER_ID2,
VCI.INSPCT_ACTN_CD  INSPCT_ACTN_CD,
VCI.INSPCT_RESULT_CD INSPCT_RESULT_CD,
VCI.INSPCT_STA_CD INSPCT_STA_CD,
USR.USR_ANAME USR_ANAME,
USR.USER_ID USER_ID,
' '||BRKR_NAME   BRKR_NAME,
VCNTS.CNTNR_MRK CNTNR_MRK,
' '||NVL(IMP.ARBC_IMPR_NAME ,NVL(IMP_DO.ARBC_IMPR_NAME,NVL(OWNER_NAME,OWNER_ENG_NAME))) ARBC_IMP_NAME,
DCLTN.DCLTN_NBR DCLTN_DCLTN_NBR,
DCLTN.DCLTN_DT DCLTN_DCLTN_DT,
DCLTN.DCLTN_TYPE_CD,
' '||VBI.ITEM_GDS_DESC ITEM_GDS_DESC
,IMP.ARBC_IMPR_NAME   DEC_IMPR_NAME ,IMP_DO.ARBC_IMPR_NAME DO_IMPR_NAME ,OWNER_NAME  ,OWNER_ENG_NAME
FROM
VSSL_CNTNR_INSPCTS VCI,
VSSL_CNTNRS VCNTS,
SEA_DLVY_ITEMS SDI,
VSSL_BL_ITEMS VBI,
VSSL_BLS VB,
BL_OWNERS BOWN,
SC_USERS USR,
IMPORTERS IMP,
IMPORTERS IMP_DO,
DECLARATIONS DCLTN,
SEA_DLVY_ORDERS SDO,
BRKR_MSTR       BM    
WHERE
(USR.USER_ID = v_p_user_id OR v_p_user_id IS NULL) AND
VCI.INSPCT_ACTN_CD    = 1 AND
VCI.MFST_TYPE=1 and
(VCI.INSPCT_ACTN_DATE BETWEEN v_start_dt AND v_end_dt ) AND
(VCI.PORT_CD = v_p_mfst_port_cd ) AND
VCI.PORT_CD                    =  VCNTS.PORT_CD AND
VCI.MFST_TYPE                =  VCNTS.MFST_TYPE AND
VCI.MFST_NBR                  =  VCNTS.MFST_NBR AND
VCI.MFST_DT                     =  VCNTS.MFST_DT AND
VCI.CNTNR_SEQ               = VCNTS.CNTNR_SEQ AND
--VCI.USER_PORT_CD                    = USR.PORT_CD AND
VCI.USER_ID                     = USR.USER_ID AND
VCNTS.PORT_CD        =  VBI.PORT_CD   AND
VCNTS.MFST_TYPE                =  VBI.MFST_TYPE   AND
VCNTS.MFST_NBR                 =  VBI.MFST_NBR   AND
VCNTS.MFST_DT                    =  VBI.MFST_DT   AND
VCNTS.CNTNR_SEQ                       =  VBI.CNTNR_SEQ   AND
VBI.PORT_CD                  =  VB.PORT_CD  AND
VBI.MFST_TYPE              =  VB.MFST_TYPE AND
VBI.MFST_NBR                =   VB.MFST_NBR  AND
VBI.MFST_DT                   =   VB.MFST_DT   AND
VBI.BL_SEQ             =   VB.BL_SEQ  AND
VB.PORT_CD                  =  BOWN.PORT_CD  AND
VB.MFST_TYPE              =  BOWN.MFST_TYPE AND
VB.MFST_NBR                =   BOWN.MFST_NBR  AND
VB.MFST_DT                   =   BOWN.MFST_DT   AND
VB.OWNER_NBR             =   BOWN.OWNER_NBR  AND
VBI.PORT_CD                  =  SDI.MFST_PORT_CD(+)  AND
VBI.MFST_TYPE              =  SDI.MFST_TYPE(+) AND
VBI.MFST_NBR                =   SDI.MFST_NBR(+)  AND
VBI.MFST_DT                   =   SDI.MFST_DT(+)   AND
VBI.BL_SEQ             =   SDI.BL_SEQ(+)  AND
VBI.ITEM_SEQ             =   SDI.ITEM_SEQ(+)  AND
SDI.PORT_CD                     = SDO.PORT_CD(+) AND
SDI.SHPG_AGNT_NBR      = SDO.SHPG_AGNT_NBR(+) AND
SDI.DO_NBR                       = SDO.DO_NBR(+) AND
SDI.DO_ISS_DT                  = SDO.DO_ISS_DT(+) AND
SDO.PORT_CD                = IMP_DO.PORT_CD  (+) AND
SDO.IMPR_NBR           = IMP_DO.IMPR_NBR (+)AND
SDO.PORT_CD                   = DCLTN.PORT_CD(+)  AND
SDO.DCLTN_ISN                = DCLTN.DCLTN_ISN(+)  AND
DCLTN.PORT_CD                = IMP.PORT_CD  (+) AND
DCLTN.AGENT_NBR           = IMP.IMPR_NBR (+)AND
DCLTN.LIC_TYPE         = BM.LIC_TYPE(+) AND      
DCLTN.LIC_NBR         = BM.LIC_NBR(+) 
--=================================
union 
SELECT
VCI.INSPCT_ACTN_DATE INSPCT_ACTN_DATE,
VCI.INSPCT_ACTN_TIME INSPCT_ACTN_TIME,
VCI.CNTNR_SEQ CNTNR_SEQ,
VCI.INSPCT_ACTN_SEQ INSPCT_ACTN_SEQ,
VCI.USER_ID USER_ID2,
VCI.INSPCT_ACTN_CD  INSPCT_ACTN_CD,
VCI.INSPCT_RESULT_CD INSPCT_RESULT_CD,
VCI.INSPCT_STA_CD INSPCT_STA_CD,
USR.USR_ANAME USR_ANAME,
USR.USER_ID USER_ID,
' '||BRKR_NAME   BRKR_NAME,
VCNTS.CNTNR_MRK CNTNR_MRK,
' '||NVL(IMP.ARBC_IMPR_NAME ,NVL(OWNER_NAME,OWNER_ENG_NAME)) ARBC_IMP_NAME,
DCLTN.DCLTN_NBR DCLTN_DCLTN_NBR,
DCLTN.DCLTN_DT DCLTN_DCLTN_DT,
DCLTN.DCLTN_TYPE_CD,
' '||VBI.ITEM_GDS_DESC ITEM_GDS_DESC
,IMP.ARBC_IMPR_NAME   DEC_IMPR_NAME ,IMP.ARBC_IMPR_NAME DO_IMPR_NAME ,OWNER_NAME  ,OWNER_ENG_NAME
FROM
VSSL_CNTNR_INSPCTS VCI,
VSSL_CNTNRS VCNTS,
VSSL_BL_ITEMS VBI,
VSSL_BLS VB,
BL_OWNERS BOWN,
SC_USERS USR,
IMPORTERS IMP,
DECLARATIONS DCLTN,
BRKR_MSTR       BM    
WHERE
(USR.USER_ID = v_p_user_id OR v_p_user_id IS NULL) AND
VCI.INSPCT_ACTN_CD    = 1 AND
(VCI.INSPCT_ACTN_DATE BETWEEN v_start_dt AND v_end_dt ) AND
(VCI.PORT_CD = v_p_mfst_port_cd ) AND
VCI.MFST_TYPE=2 and
VCI.PORT_CD                    =  VCNTS.PORT_CD AND
VCI.MFST_TYPE                =  VCNTS.MFST_TYPE AND
VCI.MFST_NBR                  =  VCNTS.MFST_NBR AND
VCI.MFST_DT                     =  VCNTS.MFST_DT AND
VCI.CNTNR_SEQ               = VCNTS.CNTNR_SEQ AND
--VCI.USER_PORT_CD                    = USR.PORT_CD AND
VCI.USER_ID                     = USR.USER_ID AND
VCNTS.PORT_CD        =  VBI.PORT_CD   AND
VCNTS.MFST_TYPE                =  VBI.MFST_TYPE   AND
VCNTS.MFST_NBR                 =  VBI.MFST_NBR   AND
VCNTS.MFST_DT                    =  VBI.MFST_DT   AND
VCNTS.CNTNR_SEQ                       =  VBI.CNTNR_SEQ   AND
VBI.PORT_CD                  =  VB.PORT_CD  AND
VBI.MFST_TYPE              =  VB.MFST_TYPE AND
VBI.MFST_NBR                =   VB.MFST_NBR  AND
VBI.MFST_DT                   =   VB.MFST_DT   AND
VBI.BL_SEQ             =   VB.BL_SEQ  AND
VB.PORT_CD                  =  BOWN.PORT_CD  AND
VB.MFST_TYPE              =  BOWN.MFST_TYPE AND
VB.MFST_NBR                =   BOWN.MFST_NBR  AND
VB.MFST_DT                   =   BOWN.MFST_DT   AND
VB.OWNER_NBR             =   BOWN.OWNER_NBR  AND
vb.PORT_CD                   = DCLTN.PORT_CD(+)  AND
vb.DCLTN_ISN                = DCLTN.DCLTN_ISN(+)  AND
DCLTN.PORT_CD                = IMP.PORT_CD  (+) AND
DCLTN.AGENT_NBR           = IMP.IMPR_NBR (+)AND
DCLTN.LIC_TYPE         = BM.LIC_TYPE(+) AND      
DCLTN.LIC_NBR         = BM.LIC_NBR(+) 
--=================================
)
ORDER BY USER_ID, USR_ANAME, INSPCT_ACTN_DATE, INSPCT_ACTN_TIME)
        LOOP
            IF v_first OR v_prev_user <> TO_CHAR (q.USER_ID) THEN
                IF NOT v_first THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_first := FALSE;
                v_prev_user := TO_CHAR (q.USER_ID);
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-top:1px solid #0e0f50;"><tbody><tr><td>'
                    || LABEL_VALUE ('رمز المشغل :', TO_CHAR (q.USER_ID)) || '</td><td>'
                    || LABEL_VALUE ('اسمه :', q.USR_ANAME) || '</td></tr></tbody></table>'
                    || '<table class="data" dir="rtl"><thead><tr><th>م</th><th>تاريخ الفحص</th><th>الوقت</th><th>رقم البيان</th><th>تاريخ البيان</th><th>نوع البيان</th><th>اسم المستورد</th><th>اسم المخلص</th><th>رقم الحاوية</th><th>وصف البضاعة</th><th>نتيجة الفحص</th></tr></thead><tbody>');
            END IF;
            v_cs_seq := v_cs_seq + 1;
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (TO_CHAR (v_cs_seq))
                || HTML_CELL (TO_CHAR (q.INSPCT_ACTN_DATE, 'MI-MM-YYYY')) || HTML_CELL (TO_CHAR (q.INSPCT_ACTN_TIME, 'HH24:MI'))
                || HTML_CELL (TO_CHAR (q.DCLTN_DCLTN_NBR)) || HTML_CELL (TO_CHAR (q.DCLTN_DCLTN_DT, 'MI-MM-YYYY'))
                || HTML_CELL (CF_DCLTN_TYPE_DESCFormula (q.DCLTN_TYPE_CD))
                || HTML_CELL (CF_IMPRFormula (q.DEC_IMPR_NAME, q.DO_IMPR_NAME, q.OWNER_NAME, q.OWNER_ENG_NAME), 'text-align:right;')
                || HTML_CELL (q.BRKR_NAME, 'text-align:right;') || HTML_CELL (q.CNTNR_MRK)
                || HTML_CELL (q.ITEM_GDS_DESC, 'text-align:right;') || HTML_CELL (V_INSPCT_RESULTSFormula (q.INSPCT_RESULT_CD))
                || '</tr>');
        END LOOP;
        IF NOT v_first THEN
            dbms_lob.append (retVal, '</tbody></table>');
        END IF;

        dbms_lob.append (retVal, '
    </td>
  </tr>
</tbody>
</table>
<div id="MRD-Footer"><table border="0" cellpadding="1" cellspacing="1" style="width:100%"><tbody><tr><td></td></tr></tbody></table></div>
</div>
</div>
');
        RETURN retVal;
    END ARD_SPSS8953;
END SPSS8953_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8953_ARD FOR LIB_APX_USR.SPSS8953_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8953_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8953_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8953_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8953_ARD TO CUSTOMS;
