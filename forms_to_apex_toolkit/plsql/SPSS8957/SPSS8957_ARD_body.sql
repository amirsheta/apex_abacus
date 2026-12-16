-- =============================================================================
-- Package body: SPSS8957_ARD   (matches SPSS8957_ARD_spec.sql)   Version: 001
-- Layout of SPSS8957.rdf (landscape, right to left):
--   margin : port name, title P_MODULE_NAME + CF_DATE, report number / date + page
--   R_1 (G_DCLTN_NBR): م, رقم البيان, تاريخ البيان, نوع البيان, حالة البيان, اسم المســـــــتورد, اســم المخلـص, رقم الحاويه (R_2 = G_CNTNR_MRK down)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8957_ARD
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

    -- CF_STA_TYPE_NAME (CF_STATS_TYPE_NAMEFormula)
    FUNCTION CF_STATS_TYPE_NAMEFormula (P_DCLTN_TYPE_CD NUMBER, P_DCLTN_STA_CD NUMBER) RETURN VARCHAR2 IS
    V_NAME   VARCHAR2(100);
    BEGIN
      SELECT ' '||DCLTN_STA_DESC
      INTO   V_NAME
      FROM   DCLTN_STATUS
      WHERE  DCLTN_TYPE_CD = P_DCLTN_TYPE_CD
        AND  DCLTN_STA_CD  = P_DCLTN_STA_CD;
      RETURN(V_NAME);
    EXCEPTION
    	WHEN OTHERS THEN
    	RETURN(NULL);
    END;

    -- CF_DCLTN_TYPE_DESCFormula
    FUNCTION CF_DCLTN_TYPE_DESCFormula (P_DCLTN_TYPE_CD NUMBER) RETURN VARCHAR2 IS
    V_DESC VARCHAR2(100);
    BEGIN
      SELECT TYPE_NAME INTO V_DESC FROM DCLTN_TYPES WHERE TYPE_ID = P_DCLTN_TYPE_CD;
      RETURN(V_DESC);
    EXCEPTION
      WHEN OTHERS THEN RETURN(NULL);
    END;

    FUNCTION ARD_SPSS8957 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER7   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER8   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER9   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER10  IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB
    IS
        retVal                 CLOB;
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_start_dt             DATE := TO_DATE (TRIM (P_PARAMETER2), 'YYYY-MM-MI');   -- Hijri, as the RDF START_DT
        v_end_dt               DATE := TO_DATE (TRIM (P_PARAMETER3), 'YYYY-MM-MI');
        v_p_impr_nbr           VARCHAR2 (100) := TRIM (P_PARAMETER4);
        v_p_lic_type           VARCHAR2 (100) := TRIM (P_PARAMETER5);
        v_p_lic_nbr            VARCHAR2 (100) := TRIM (P_PARAMETER6);
        v_p_dcltn_sta          VARCHAR2 (100) := TRIM (P_PARAMETER7);
        v_p_dcltn_type         VARCHAR2 (10) := TRIM (P_PARAMETER8);
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER9;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER10;
        v_p_dcltn_nbr          VARCHAR2 (100);   -- RDF P_DCLTN_NBR: not sent by the form
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1_SEC1
        v_title                VARCHAR2 (500);   -- CF_DATE
        v_cntnrs               VARCHAR2 (32767); -- R_2 (Q_2)
        v_cs_serial            NUMBER := 0;      -- CS_SERIAL
    BEGIN
        DBMS_LOB.createtemporary (retVal, TRUE);

        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        IF v_start_dt IS NOT NULL AND v_end_dt IS NOT NULL THEN   -- CF_DATEFormula
            v_title := 'خلال الفترة من : ' || TO_CHAR (v_start_dt, 'MI-MM-RRRR') || ' إلى : ' || TO_CHAR (v_end_dt, 'MI-MM-RRRR');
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

        -- R_1: G_DCLTN_NBR (Q_1), R_2: G_CNTNR_MRK (Q_2 by PORT_CD / DCLTN_ISN)
        dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>م</th><th>رقم البيان</th><th>تاريخ البيان</th><th>نوع البيان</th><th>حالة البيان</th><th>اسم المســـــــتورد</th><th>اســم المخلـص</th><th>رقم الحاويه</th></tr></thead><tbody>');
        FOR q IN (SELECT 
DISTINCT
D.DCLTN_NBR, 
D.DCLTN_DT,
D.DCLTN_TYPE_CD,
D.DCLTN_STA_CD,
D.IMPR_NBR,
' '||IMP.ARBC_IMPR_NAME IMP_ARBC_IMPR_NAME,
' '||BRKR_NAME BRKR_NAME,
D.DCLTN_ISN,
D.PORT_CD
----------------------------------------------
FROM
DECLARATIONS D,
IMPORTERS       IMP,
BRKR_MSTR       BM
WHERE
 ((v_p_dcltn_type    = '1' AND D.DCLTN_TYPE_CD IN (1,2)) OR (v_p_dcltn_type IS NULL ) ) AND
(
(
TO_CHAR(D.DCLTN_DT,'RRRR-MM-MI') BETWEEN TO_CHAR(v_start_dt,'RRRR-MM-MI') AND TO_CHAR(v_end_dt,'RRRR-MM-MI') 
AND 
v_start_dt IS NOT NULL
)
OR 
v_start_dt IS NULL
) AND
(D.IMPR_NBR         =v_p_impr_nbr    OR v_p_impr_nbr   IS NULL) AND
(D.LIC_TYPE           =v_p_lic_type      OR v_p_lic_type     IS NULL) AND 
(D.LIC_NBR             =v_p_lic_nbr       OR v_p_lic_nbr       IS NULL) AND 
(D.DCLTN_STA_CD=v_p_dcltn_sta OR v_p_dcltn_sta IS NULL) AND 
(D.DCLTN_NBR      =v_p_dcltn_nbr OR v_p_dcltn_nbr IS NULL) AND 

EXISTS
(
SELECT 1 FROM 
VSSL_CNTNRS VC,
VSSL_CNTNR_INSPCTS VI,
VSSL_BL_ITEMS VBI,
SEA_DLVY_ITEMS SDI,
SEA_DLVY_ORDERS SDO

WHERE 
  SDO.PORT_CD    = D.PORT_CD                   AND
  SDO.DCLTN_ISN = D.DCLTN_ISN                AND
  VI.PORT_CD     =VC.PORT_CD         AND
  VI.MFST_TYPE =VC.MFST_TYPE     AND
  VI.MFST_NBR   =VC.MFST_NBR      AND
  VI.MFST_DT      =VC.MFST_DT        AND
  VI.CNTNR_SEQ =VC.CNTNR_SEQ  AND

  VBI.PORT_CD     =VC.PORT_CD         AND
  VBI.MFST_TYPE =VC.MFST_TYPE     AND
  VBI.MFST_NBR   =VC.MFST_NBR      AND
  VBI.MFST_DT      =VC.MFST_DT        AND
  VBI.CNTNR_SEQ =VC.CNTNR_SEQ  AND

    VBI.PORT_CD      = SDI.MFST_PORT_CD  AND
    VBI.MFST_TYPE  = SDI.MFST_TYPE          AND
    VBI.MFST_DT      = SDI.MFST_DT               AND
    VBI.MFST_NBR   = SDI.MFST_NBR             AND
    VBI.BL_SEQ         = SDI.BL_SEQ                  AND
    VBI.ITEM_SEQ     = SDI.ITEM_SEQ             AND

    SDI.PORT_CD                =  SDO.PORT_CD               AND
    SDI.SHPG_AGNT_NBR =  SDO.SHPG_AGNT_NBR AND
    SDI.DO_NBR                  =  SDO.DO_NBR                 AND
    SDI.DO_ISS_DT             =  SDO.DO_ISS_DT            AND
     VI.INSPCT_ACTN_CD =5  AND

   VI.INSPCT_ACTN_SEQ = 
                                (SELECT MAX(vi2.INSPCT_ACTN_SEQ) FROM VSSL_CNTNR_INSPCTS VI2 WHERE 
                                  VI2.PORT_CD                 =VI.PORT_CD           AND
                                  VI2.MFST_TYPE             =VI.MFST_TYPE       AND
                                  VI2.MFST_NBR               =VI.MFST_NBR        AND
                                  VI2.MFST_DT                  =VI.MFST_DT          AND
                                  VI2.CNTNR_SEQ             =VI.CNTNR_SEQ    AND
                                   ((VI2.INSPCT_ACTN_CD   IN ( 0)  AND VI2.INSPCT_STA_CD NOT IN(2)) OR
                                 ( VI2.INSPCT_ACTN_CD   IN ( 5)  AND VI2.INSPCT_STA_CD  IN(1))) ) 
/*AND  EXISTS 
                                (SELECT MAX(vi3.INSPCT_ACTN_SEQ) FROM VSSL_CNTNR_INSPCTS VI3  WHERE 
                                  VI3.PORT_CD                 =VI.PORT_CD           AND
                                  VI3.MFST_TYPE             =VI.MFST_TYPE       AND
                                  VI3.MFST_NBR               =VI.MFST_NBR        AND
                                  VI3.MFST_DT                  =VI.MFST_DT          AND
                                  VI3.CNTNR_SEQ             =VI.CNTNR_SEQ    AND
                                  ((VI3.INSPCT_ACTN_CD   IN ( 0)  AND VI3.INSPCT_STA_CD NOT IN(2)) OR
                                 ( VI3.INSPCT_ACTN_CD   IN ( 5)  AND VI3.INSPCT_STA_CD NOT IN(1)))) */
AND not exists (

SELECT 1  FROM VSSL_CNTNR_INSPCTS VI2 WHERE 
                                  VI2.PORT_CD                 =VI.PORT_CD           AND
                                  VI2.MFST_TYPE             =VI.MFST_TYPE       AND
                                  VI2.MFST_NBR               =VI.MFST_NBR        AND
                                  VI2.MFST_DT                  =VI.MFST_DT          AND
                                  VI2.CNTNR_SEQ             =VI.CNTNR_SEQ   
                                 --and VI2.INSPCT_ACTN_CD    <> 5 
                                  and VI2.INSPCT_ACTN_CD    NOT IN ( 5 ,0)
                                   )
) AND
     IMP.PORT_CD  (+)= D.PORT_CD           AND
    IMP.IMPR_NBR(+)= D.IMPR_NBR         AND

    BM.LIC_TYPE(+) = D.LIC_TYPE         AND
    BM.LIC_NBR  (+) = D.LIC_NBR          
--== == == == = == == == == == == == == == == == == == == == == == == == == == == == == == == == == == == == == == == == == == == == == == ==
UNION
SELECT 
DISTINCT
D.DCLTN_NBR, 
D.DCLTN_DT,
D.DCLTN_TYPE_CD,
D.DCLTN_STA_CD,
--D.GROUP_ID,
D.IMPR_NBR,
' '||IMP.ARBC_IMPR_NAME IMP_ARBC_IMPR_NAME,
' '||BRKR_NAME BRKR_NAME,
D.DCLTN_ISN,
D.PORT_CD
FROM
DECLARATIONS D,
IMPORTERS       IMP,
BRKR_MSTR       BM
------------------------------------------------
WHERE
 ((v_p_dcltn_type    = '2' AND D.DCLTN_TYPE_CD NOT IN (1,2)) OR (v_p_dcltn_type IS NULL ) ) AND
(
(
TO_CHAR(D.DCLTN_DT,'RRRR-MM-MI') BETWEEN TO_CHAR(v_start_dt,'RRRR-MM-MI') AND TO_CHAR(v_end_dt,'RRRR-MM-MI') 
AND 
v_start_dt IS NOT NULL
)
OR 
v_start_dt IS NULL
) AND
(D.IMPR_NBR         =v_p_impr_nbr    OR v_p_impr_nbr   IS NULL) AND
(D.LIC_TYPE           =v_p_lic_type      OR v_p_lic_type     IS NULL) AND 
(D.LIC_NBR             =v_p_lic_nbr       OR v_p_lic_nbr       IS NULL) AND 
(D.DCLTN_STA_CD=v_p_dcltn_sta OR v_p_dcltn_sta IS NULL) AND 
(D.DCLTN_NBR      =v_p_dcltn_nbr OR v_p_dcltn_nbr IS NULL) AND 

EXISTS
(
SELECT 1  
						  FROM vssl_bls vb,
						       vssl_bl_items vbi,
						       vssl_cntnrs vc,
						       vssl_cntnr_inspcts vci
						 WHERE
					    	   (    (vb.port_cd        = vbi.port_cd)
						        AND (vb.mfst_type = vbi.mfst_type)
						        AND (vb.mfst_nbr  = vbi.mfst_nbr)
						        AND (vb.mfst_dt   = vbi.mfst_dt)
						        AND (vb.bl_seq    = vbi.bl_seq)
						        AND (vc.port_cd   = vbi.port_cd)
						        AND (vc.mfst_type = vbi.mfst_type)
						        AND (vc.mfst_nbr  = vbi.mfst_nbr)
						        AND (vc.mfst_dt   = vbi.mfst_dt)
						        AND (vc.cntnr_seq = vbi.cntnr_seq)
						        AND (vc.port_cd   = vci.port_cd)
						        AND (vc.mfst_type = vci.mfst_type)
						        AND (vc.mfst_nbr  = vci.mfst_nbr)
						        AND (vc.mfst_dt   = vci.mfst_dt)
						        AND (vc.cntnr_seq = vci.cntnr_seq)
						       )
    AND VCI.INSPCT_ACTN_CD =5 
AND not exists (
		  SELECT 1  FROM VSSL_CNTNR_INSPCTS VI2 WHERE 
                                  VI2.PORT_CD        = VCI.PORT_CD     AND
                                  VI2.MFST_TYPE      = VCI.MFST_TYPE   AND
                                  VI2.MFST_NBR       = VCI.MFST_NBR    AND
                                  VI2.MFST_DT        = VCI.MFST_DT     AND
                                  VI2.CNTNR_SEQ      = VCI.CNTNR_SEQ   
                                 --and VI2.INSPCT_ACTN_CD    <> 5 
                                  and VI2.INSPCT_ACTN_CD    NOT IN ( 5 ,0)
                                   )     
)

 AND
     IMP.PORT_CD  (+)= D.PORT_CD           AND
    IMP.IMPR_NBR(+)= D.AGENT_NBR         AND

    BM.LIC_TYPE(+) = D.LIC_TYPE         AND
    BM.LIC_NBR  (+) = D.LIC_NBR)
        LOOP
            v_cs_serial := v_cs_serial + 1;
            v_cntnrs := NULL;
            FOR c IN (SELECT VSSL_CNTNRS.CNTNR_MRK,sea_dlvy_orders.PORT_CD,sea_dlvy_orders.DCLTN_ISN
      	FROM  sea_dlvy_orders ,sea_dlvy_items , vssl_bl_items , VSSL_CNTNRS
      	WHERE sea_dlvy_orders.PORT_CD         = sea_dlvy_ITEMS.PORT_CD
      	AND   sea_dlvy_orders.SHPG_AGNT_NBR   = sea_dlvy_ITEMS.SHPG_AGNT_NBR
      	AND   sea_dlvy_orders.DO_NBR          = sea_dlvy_ITEMS.DO_NBR
      	AND   sea_dlvy_orders.DO_ISS_DT       = sea_dlvy_ITEMS.DO_ISS_DT
      	AND   sea_dlvy_ITEMS.MFST_PORT_CD     = VSSL_bl_items.PORT_CD
      	AND   sea_dlvy_ITEMS.MFST_TYPE        = VSSL_bl_items.MFST_TYPE
      	AND   sea_dlvy_ITEMS.MFST_NBR         = VSSL_bl_items.MFST_NBR
      	AND   sea_dlvy_ITEMS.MFST_DT          = VSSL_bl_items.MFST_DT
      	AND   sea_dlvy_ITEMS.BL_SEQ           = VSSL_bl_items.BL_SEQ
      	AND   sea_dlvy_ITEMS.ITEM_SEQ         = VSSL_bl_items.ITEM_SEQ
      	AND   VSSL_bl_items.PORT_CD           = VSSL_Cntnrs.PORT_CD
      	AND   VSSL_bl_items.MFST_TYPE         = VSSL_Cntnrs.MFST_TYPE
      	AND   VSSL_bl_items.MFST_NBR          = VSSL_Cntnrs.MFST_NBR
      	AND   VSSL_bl_items.MFST_DT           = VSSL_Cntnrs.MFST_DT
      	AND   VSSL_bl_items.CNTNR_SEQ         = VSSL_Cntnrs.CNTNR_SEQ
      	AND   sea_dlvy_orders.PORT_CD         = q.PORT_CD     -- link G_DCLTN_NBR.PORT_CD = PORT_CD1
      	AND   sea_dlvy_orders.DCLTN_ISN       = q.DCLTN_ISN)  -- link G_DCLTN_NBR.DCLTN_ISN = DCLTN_ISN1
            LOOP
                v_cntnrs := v_cntnrs || CASE WHEN v_cntnrs IS NOT NULL THEN '<br>' END || APEX_ESCAPE.HTML (c.CNTNR_MRK);
            END LOOP;
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (TO_CHAR (v_cs_serial))
                || HTML_CELL (TO_CHAR (q.DCLTN_NBR)) || HTML_CELL (TO_CHAR (q.DCLTN_DT, 'MI-MM-YYYY'))
                || HTML_CELL (CF_DCLTN_TYPE_DESCFormula (q.DCLTN_TYPE_CD))
                || HTML_CELL (CF_STATS_TYPE_NAMEFormula (q.DCLTN_TYPE_CD, q.DCLTN_STA_CD))
                || HTML_CELL (q.IMP_ARBC_IMPR_NAME, 'text-align:right;') || HTML_CELL (q.BRKR_NAME, 'text-align:right;')
                || '<td>' || v_cntnrs || '</td></tr>');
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
    END ARD_SPSS8957;
END SPSS8957_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8957_ARD FOR LIB_APX_USR.SPSS8957_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8957_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8957_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8957_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8957_ARD TO CUSTOMS;
