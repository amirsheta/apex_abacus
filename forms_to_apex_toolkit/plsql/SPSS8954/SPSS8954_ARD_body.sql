-- =============================================================================
-- Package body: SPSS8954_ARD   (matches SPSS8954_ARD_spec.sql)   Version: 001
-- Layout of SPSS8954.rdf (landscape, right to left):
--   margin : port name, title P_MODULE_NAME + V_DATE, report number, page x of y
--   heading: نتيجة الفحص : V_DESC
--   R_G_INSPCT_ACTN_DATE: تاريخ الفحص, الوقت, رقم البيان, تاريخ البيان, نوع البيان, اسم المستورد, اسم المخلص, رقم الحاوية, وصف البضاعة, اسم المشغل
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8954_ARD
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

    -- V_DESCFormula (result meaning of P_INSPCT_RESULT_CD, heading)
    FUNCTION V_DESCFormula (P_INSPCT_RESULT_CD VARCHAR2) RETURN VARCHAR2 IS
    V_NAME VARCHAR2(200);
    BEGIN
       SELECT RV_MEANING INTO V_NAME FROM CG_REF_CODES
        WHERE RV_LOW_VALUE = P_INSPCT_RESULT_CD AND RV_DOMAIN LIKE 'INSPCT_RESULTS';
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

    FUNCTION ARD_SPSS8954 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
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
        v_p_inspct_result_cd   VARCHAR2 (100) := TRIM (P_PARAMETER5);
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER6;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER7;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_title                VARCHAR2 (500);   -- V_DATE
    BEGIN
        DBMS_LOB.createtemporary (retVal, TRUE);

        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        IF v_start_dt IS NOT NULL THEN   -- V_DATEFormula
            v_title := 'من تاريخ : ' || TO_CHAR (v_start_dt, 'MI-MM-YYYY') || '  إلى تاريخ : ' || TO_CHAR (v_end_dt, 'MI-MM-YYYY');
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

        dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
            || LABEL_VALUE ('نتيجة الفحص :', V_DESCFormula (v_p_inspct_result_cd)) || '</td></tr></tbody></table>'
            || '<table class="data" dir="rtl"><thead><tr><th>تاريخ الفحص</th><th>الوقت</th><th>رقم البيان</th><th>تاريخ البيان</th><th>نوع البيان</th><th>اسم المستورد</th><th>اسم المخلص</th><th>رقم الحاوية</th><th>وصف البضاعة</th><th>اسم المشغل</th></tr></thead><tbody>');
        FOR q IN (SELECT * FROM
(
SELECT

VCI.INSPCT_ACTN_DATE INSPCT_ACTN_DATE,
VCI.INSPCT_ACTN_TIME INSPCT_ACTN_TIME,
VCI.INSPCT_RESULT_CD INSPCT_RESULT_CD,

' '||USR.USR_ANAME USR_ANAME,

VCNTS.CNTNR_MRK CNTNR_MRK,

' '||IMP.ARBC_IMPR_NAME ARBC_IMPR_NAME,


DCLTN.DCLTN_NBR DCLTN_DCLTN_NBR,
DCLTN.DCLTN_DT DCLTN_DCLTN_DT,
DCLTN.DCLTN_TYPE_CD,

' '||VBI.ITEM_GDS_DESC ITEM_GDS_DESC,
--VBI.CNTNR_SEQ VBI_CNTNR_SEQ,
/*
SDO.PORT_CD SDO_PORT_CD,
SDO.DO_NBR DO_NBR,
SDO.DO_ISS_DT DO_ISS_DT,
SDO.SHPG_AGNT_NBR SDO_SHPG_AGNT_NBR,
SDO.DCLTN_ISN SDO_DCLTN_ISN,
*/
' '||BRKR_NAME BRKR_NAME

FROM
--  INSPCT_ACTN_CD

VSSL_CNTNR_INSPCTS VCI,
SEA_DLVY_ITEMS SDI,
VSSL_CNTNRS VCNTS,
SC_USERS USR,
IMPORTERS IMP,
DECLARATIONS DCLTN,
SEA_DLVY_ORDERS SDO,
VSSL_BL_ITEMS VBI,
BRKR_MSTR       BM

WHERE
(VCI.INSPCT_RESULT_CD= v_p_inspct_result_cd  ) AND
VCI.INSPCT_ACTN_CD    = 1 AND
(
(VCI.INSPCT_ACTN_DATE BETWEEN v_start_dt AND v_end_dt AND v_start_dt IS NOT NULL  )
OR
( v_start_dt IS NULL)
)
AND
(VCI.PORT_CD = v_p_mfst_port_cd ) AND


VCI.PORT_CD                    =  VCNTS.PORT_CD AND
VCI.MFST_TYPE                =  VCNTS.MFST_TYPE AND
VCI.MFST_NBR                  =  VCNTS.MFST_NBR AND
VCI.MFST_DT                     =  VCNTS.MFST_DT AND
VCI.CNTNR_SEQ               = VCNTS.CNTNR_SEQ AND

VCI.USER_PORT_CD                    = USR.PORT_CD AND
VCI.USER_ID                     = USR.USER_ID AND

SDI.MFST_PORT_CD        =  VBI.PORT_CD  AND
SDI.MFST_TYPE                =  VBI.MFST_TYPE  AND
SDI.MFST_NBR                 =  VBI.MFST_NBR   AND
SDI.MFST_DT                    =  VBI.MFST_DT  AND
SDI.BL_SEQ                       =  VBI.BL_SEQ  AND
SDI.ITEM_SEQ                  =  VBI.ITEM_SEQ   AND

VBI.PORT_CD                                   = VCNTS.PORT_CD   AND
VBI.MFST_TYPE                               = VCNTS.MFST_TYPE   AND
VBI.MFST_NBR                                 = VCNTS.MFST_NBR   AND
VBI.MFST_DT                                   = VCNTS.MFST_DT    AND
VBI.CNTNR_SEQ                            = VCNTS.CNTNR_SEQ    AND

SDI.PORT_CD                                  = SDO.PORT_CD AND
SDI.SHPG_AGNT_NBR                    = SDO.SHPG_AGNT_NBR AND
SDI.DO_NBR                                      = SDO.DO_NBR AND
SDI.DO_ISS_DT                                  = SDO.DO_ISS_DT AND

SDO.PORT_CD                                      = DCLTN.PORT_CD    AND
SDO.DCLTN_ISN                                        = DCLTN.DCLTN_ISN    AND

DCLTN.PORT_CD                                            = IMP.PORT_CD   (+)   AND
DCLTN.AGENT_NBR                                       = IMP.IMPR_NBR   (+)  AND
DCLTN.LIC_TYPE =  BM.LIC_TYPE   (+)      AND
DCLTN.LIC_NBR    =   BM.LIC_NBR  (+)
--=================================
UNION
SELECT

VCI.INSPCT_ACTN_DATE INSPCT_ACTN_DATE,
VCI.INSPCT_ACTN_TIME INSPCT_ACTN_TIME,
VCI.INSPCT_RESULT_CD INSPCT_RESULT_CD,

' '||USR.USR_ANAME USR_ANAME,

VC.CNTNR_MRK CNTNR_MRK,

' '||IMP.ARBC_IMPR_NAME ARBC_IMPR_NAME,


DCLTN.DCLTN_NBR DCLTN_DCLTN_NBR,
DCLTN.DCLTN_DT DCLTN_DCLTN_DT,
DCLTN.DCLTN_TYPE_CD,

' '||VBI.ITEM_GDS_DESC ITEM_GDS_DESC,
--VBI.CNTNR_SEQ VBI_CNTNR_SEQ,
/*
SDO.PORT_CD SDO_PORT_CD,
SDO.DO_NBR DO_NBR,
SDO.DO_ISS_DT DO_ISS_DT,
SDO.SHPG_AGNT_NBR SDO_SHPG_AGNT_NBR,
SDO.DCLTN_ISN SDO_DCLTN_ISN,
*/
' '||BRKR_NAME BRKR_NAME

  FROM vssl_bls vb,
       vssl_bl_items vbi,
       vssl_cntnrs vc,
       vssl_cntnr_inspcts vci,
       SC_USERS USR,
       DECLARATIONS DCLTN,
       IMPORTERS IMP,
BRKR_MSTR       BM

 WHERE
 (VCI.INSPCT_RESULT_CD= v_p_inspct_result_cd  ) AND
VCI.INSPCT_ACTN_CD    = 1 AND
(
(VCI.INSPCT_ACTN_DATE BETWEEN v_start_dt AND v_end_dt AND v_start_dt IS NOT NULL  )
OR
( v_start_dt IS NULL)
)
AND
(VCI.PORT_CD = v_p_mfst_port_cd ) AND
  (    (vb.port_cd = vbi.port_cd)
        AND (vb.mfst_type = vbi.mfst_type)
        AND (vb.mfst_nbr = vbi.mfst_nbr)
        AND (vb.mfst_dt = vbi.mfst_dt)
        AND (vb.bl_seq = vbi.bl_seq)
        AND (vc.port_cd = vbi.port_cd)
        AND (vc.mfst_type = vbi.mfst_type)
        AND (vc.mfst_nbr = vbi.mfst_nbr)
        AND (vc.mfst_dt = vbi.mfst_dt)
        AND (vc.cntnr_seq = vbi.cntnr_seq)
        AND (vc.port_cd = vci.port_cd)
        AND (vc.mfst_type = vci.mfst_type)
        AND (vc.mfst_nbr = vci.mfst_nbr)
        AND (vc.mfst_dt = vci.mfst_dt)
        AND (vc.cntnr_seq = vci.cntnr_seq)
       )
       AND DCLTN.PORT_CD    = IMP.PORT_CD
       AND DCLTN.AGENT_NBR  = IMP.IMPR_NBR
       AND VCI.USER_PORT_CD = USR.PORT_CD
       AND VCI.USER_ID      = USR.USER_ID
       AND (dcltn.port_cd   = vb.port_cd)
       AND (dcltn.dcltn_isn = vb.dcltn_isn)
      AND  DCLTN.LIC_TYPE =  BM.LIC_TYPE   (+)
      AND  DCLTN.LIC_NBR    =   BM.LIC_NBR  (+)
)

ORDER BY
INSPCT_ACTN_DATE ,INSPCT_ACTN_TIME)
        LOOP
            dbms_lob.append (retVal, '<tr>'
                || HTML_CELL (TO_CHAR (q.INSPCT_ACTN_DATE, 'MI-MM-YYYY')) || HTML_CELL (TO_CHAR (q.INSPCT_ACTN_TIME, 'HH24:MI'))
                || HTML_CELL (TO_CHAR (q.DCLTN_DCLTN_NBR)) || HTML_CELL (TO_CHAR (q.DCLTN_DCLTN_DT, 'MI-MM-YYYY'))
                || HTML_CELL (CF_DCLTN_TYPE_DESCFormula (q.DCLTN_TYPE_CD))
                || HTML_CELL (q.ARBC_IMPR_NAME, 'text-align:right;') || HTML_CELL (q.BRKR_NAME, 'text-align:right;')
                || HTML_CELL (q.CNTNR_MRK) || HTML_CELL (q.ITEM_GDS_DESC, 'text-align:right;')
                || HTML_CELL (q.USR_ANAME, 'text-align:right;')
                || '</tr>');
        END LOOP;
        dbms_lob.append (retVal, '</tbody></table>');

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
    END ARD_SPSS8954;
END SPSS8954_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8954_ARD FOR LIB_APX_USR.SPSS8954_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8954_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8954_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8954_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8954_ARD TO CUSTOMS;
