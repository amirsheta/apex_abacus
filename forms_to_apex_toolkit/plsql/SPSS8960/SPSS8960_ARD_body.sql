-- =============================================================================
-- Package body: SPSS8960_ARD   (matches SPSS8960_ARD_spec.sql)   Version: 001
-- Layout of spss8960.rdf (right to left):
--   margin : port name, title P_MODULE_NAME + CF_INTERVAL, report number / date + page
--   G_DATE row: اليوم, اجمالى عدد الحاويات, حاويات اشعة, حاويات يدوى, عدد البيانات, نسبة حاويات الفحص
--   المجموع: CS_REP_TOT_COUNT, CS_REP_XRAY_COUNT, CS_REP_MANUL_COUNT, CS_REP_DCLTN_COUNT, CF_TOL_PER
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8960_ARD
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

    -- CF_COUNTFormula (RDF formula, verbatim; :P_PORT / :DCLTN_ISN -> parameters): X-ray chosen containers (action 5)
    FUNCTION CF_COUNTFormula (P_PORT VARCHAR2, P_DCLTN_ISN VARCHAR2) RETURN NUMBER IS
    V_COUNT			NUMBER;
    begin
      V_COUNT:=0;
      	SELECT COUNT(*)
    	INTO V_COUNT
    	FROM VSSL_CNTNR_INSPCTS VSCNIN
        	WHERE (VSCNIN.PORT_CD, VSCNIN.MFST_TYPE, VSCNIN.MFST_NBR, VSCNIN.MFST_DT, VSCNIN.CNTNR_SEQ,VSCNIN.INSPCT_ACTN_SEQ) IN
              (
                SELECT  /*+ INDEX (DECLARATIONS_IDX_012) */            
                 VCI.PORT_CD, VCI.MFST_TYPE, VCI.MFST_NBR, VCI.MFST_DT, VCI.CNTNR_SEQ , VCI.INSPCT_ACTN_SEQ
                   FROM SEA_DLVY_ORDERS      AD      ,
                        SEA_DLVY_ITEMS       SDI     ,
                        VSSL_BL_ITEMS        VSS     ,
                        VSSL_CNTNRS          VSS_CNT ,
                        VSSL_CNTNR_INSPCTS   VCI
                   WHERE (    
                   				(AD.PORT_CD        = P_PORT )
                          AND (AD.DCLTN_ISN  =  P_DCLTN_ISN         )
                          AND (AD.PORT_CD        = SDI.PORT_CD               )
                          AND (AD.SHPG_AGNT_NBR  = SDI.SHPG_AGNT_NBR         )
                          AND (AD.DO_NBR         = SDI.DO_NBR                )
                          AND (AD.DO_ISS_DT      = SDI.DO_ISS_DT             )
                          AND (VSS.PORT_CD       = SDI.MFST_PORT_CD          )
                          AND (VSS.MFST_TYPE     = SDI.MFST_TYPE             )
                          AND (VSS.MFST_NBR      = SDI.MFST_NBR              )
                          AND (VSS.MFST_DT       = SDI.MFST_DT               )
                          AND (VSS.BL_SEQ        = SDI.BL_SEQ                )
                          AND (VSS.ITEM_SEQ      = SDI.ITEM_SEQ              )
                          AND (VSS_CNT.PORT_CD   = VSS.PORT_CD               )
                          AND (VSS_CNT.MFST_TYPE = VSS.MFST_TYPE             )
                          AND (VSS_CNT.MFST_NBR  = VSS.MFST_NBR              )
                          AND (VSS_CNT.MFST_DT   = VSS.MFST_DT               )
                          AND (VSS_CNT.CNTNR_SEQ = VSS.CNTNR_SEQ             )
                          AND (VSS_CNT.PORT_CD   = VCI.PORT_CD               )
                          AND (VSS_CNT.MFST_TYPE = VCI.MFST_TYPE             )
                          AND (VSS_CNT.MFST_NBR  = VCI.MFST_NBR              )
                          AND (VSS_CNT.MFST_DT   = VCI.MFST_DT               )
                          AND (VSS_CNT.CNTNR_SEQ = VCI.CNTNR_SEQ             )
                          AND  (VCI.INSPCT_ACTN_CD= 5 				 ) -- إختيار حاوية--
                         )
    UNION
                SELECT          
                 VCI.PORT_CD, VCI.MFST_TYPE, VCI.MFST_NBR, VCI.MFST_DT, VCI.CNTNR_SEQ , VCI.INSPCT_ACTN_SEQ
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
    						       AND (vb.port_cd   = P_PORT)
    						       AND (vb.dcltn_isn = P_DCLTN_ISN)
    									 AND (VCI.INSPCT_ACTN_CD = 5) 
              );
    RETURN(V_COUNT);
    end;

    -- CF_TOT_CNTNR_COUNTFormula (RDF formula, verbatim; :P_PORT / :DCLTN_ISN -> parameters): containers of the declaration
    FUNCTION CF_TOT_CNTNR_COUNTFormula (P_PORT VARCHAR2, P_DCLTN_ISN VARCHAR2) RETURN NUMBER IS
    V_TOT_CNTNR_COUNT NUMBER;
    begin
    	V_TOT_CNTNR_COUNT:=0;
    			SELECT COUNT(*)
    		INTO V_TOT_CNTNR_COUNT
    		FROM VSSL_CNTNRS VSCN
        WHERE (VSCN.PORT_CD, VSCN.MFST_TYPE, VSCN.MFST_NBR, VSCN.MFST_DT, VSCN.CNTNR_SEQ) IN
              (
                   SELECT  /*+ INDEX (DECLARATIONS_IDX_012) */  
                 VSS_CNT.PORT_CD, VSS_CNT.MFST_TYPE, VSS_CNT.MFST_NBR, VSS_CNT.MFST_DT, VSS_CNT.CNTNR_SEQ
                   FROM SEA_DLVY_ORDERS      AD      ,
                        SEA_DLVY_ITEMS       SDI     ,
                        VSSL_BL_ITEMS        VSS     ,
                        VSSL_CNTNRS          VSS_CNT
                   WHERE (  
                            AD.PORT_CD        = P_PORT
                          AND AD.DCLTN_ISN      =  P_DCLTN_ISN         
                          AND (AD.PORT_CD        = SDI.PORT_CD               )
                          AND (AD.SHPG_AGNT_NBR  = SDI.SHPG_AGNT_NBR         )
                          AND (AD.DO_NBR         = SDI.DO_NBR                )
                          AND (AD.DO_ISS_DT      = SDI.DO_ISS_DT             )
                          AND (VSS.PORT_CD       = SDI.MFST_PORT_CD          )
                          AND (VSS.MFST_TYPE     = SDI.MFST_TYPE             )
                          AND (VSS.MFST_NBR      = SDI.MFST_NBR              )
                          AND (VSS.MFST_DT       = SDI.MFST_DT               )
                          AND (VSS.BL_SEQ        = SDI.BL_SEQ                )
                          AND (VSS.ITEM_SEQ      = SDI.ITEM_SEQ              )
                          AND (VSS_CNT.PORT_CD   = VSS.PORT_CD               )
                          AND (VSS_CNT.MFST_TYPE = VSS.MFST_TYPE             )
                          AND (VSS_CNT.MFST_NBR  = VSS.MFST_NBR              )
                          AND (VSS_CNT.MFST_DT   = VSS.MFST_DT               )
                          AND (VSS_CNT.CNTNR_SEQ = VSS.CNTNR_SEQ             )
                         )
    UNION
                SELECT          
                 vbi.PORT_CD, vbi.MFST_TYPE, vbi.MFST_NBR, vbi.MFST_DT, vbi.CNTNR_SEQ
    						  FROM vssl_bls vb,
    						       vssl_bl_items vbi,
    						       vssl_cntnrs vc
    						 WHERE
    					    	   (    (vb.port_cd   = vbi.port_cd)
    						        AND (vb.mfst_type = vbi.mfst_type)
    						        AND (vb.mfst_nbr  = vbi.mfst_nbr)
    						        AND (vb.mfst_dt   = vbi.mfst_dt)
    						        AND (vb.bl_seq    = vbi.bl_seq)
    						        AND (vc.port_cd   = vbi.port_cd)
    						        AND (vc.mfst_type = vbi.mfst_type)
    						        AND (vc.mfst_nbr  = vbi.mfst_nbr)
    						        AND (vc.mfst_dt   = vbi.mfst_dt)
    						        AND (vc.cntnr_seq = vbi.cntnr_seq)
    						       )
    						       AND (vb.port_cd   = P_PORT)
    						       AND (vb.dcltn_isn = P_DCLTN_ISN)
              );
    	RETURN(V_TOT_CNTNR_COUNT);
    end;

    -- CF_IS_IMPORT_DCLTNFormula (RDF formula, verbatim; :P_PORT / :DCLTN_ISN -> parameters)
    FUNCTION CF_IS_IMPORT_DCLTNFormula (P_PORT VARCHAR2, P_DCLTN_ISN VARCHAR2) RETURN NUMBER IS
    MYCOUNT NUMBER;
    begin
    	MYCOUNT:=0;
      SELECT /*+ INDEX (DCLTN_PK) */   
      COUNT(*) INTO MYCOUNT
      FROM DECLARATIONS WHERE
      PORT_CD       =P_PORT
      AND DCLTN_ISN = P_DCLTN_ISN
      --AND DCLTN_TYPE_CD < 3
      ;
      RETURN(MYCOUNT);
    end;

    -- CF_PERFormula / CF_TOL_PERFormula (RDF formulas: X-ray * 100 / total, 0 when the total is 0)
    FUNCTION CF_PERFormula (P_XRAY NUMBER, P_TOTAL NUMBER) RETURN NUMBER IS
    begin
      IF P_TOTAL<>0 THEN
      	RETURN(P_XRAY*100/P_TOTAL);
      ELSE 
      	RETURN(0);
      END IF;
    end;

    -- CF_INTERVALFormula (RDF formula; :P_FM_DATE / :Ps_fm_DATE / :Ps_TO_DATE -> parameters)
    FUNCTION CF_INTERVALFormula (P_FM_DATE VARCHAR2, P_TO_DATE VARCHAR2) RETURN VARCHAR2 is
    begin
     IF P_FM_DATE IS NULL THEN
     	RETURN('');
     ELSE
     	RETURN(' للفترة من ' || P_FM_DATE  || ' إلى تاريخ '|| P_TO_DATE  );
    END IF ;
    end;

    FUNCTION ARD_SPSS8960 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB
    IS
        retVal                 CLOB;
        v_p_port               VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_p_fm_date            VARCHAR2 (100) := TRIM (P_PARAMETER2);   -- PS_Fm_date -> P_FM_DATE (AfterPForm)
        v_p_to_date            VARCHAR2 (100) := TRIM (P_PARAMETER3);   -- ps_to_date -> P_TO_DATE (AfterPForm)
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER4;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER5;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_title                VARCHAR2 (500);   -- CF_INTERVAL
        v_day                  VARCHAR2 (20);    -- G_DATE break MYACT_DATE
        v_tot                  NUMBER;           -- CF_TOT_CNTNR_COUNT
        v_xray                 NUMBER;           -- CF_COUNT
        v_day_tot              NUMBER := 0;      -- CS_DAY_TOT_COUNT
        v_day_xray             NUMBER := 0;      -- CS_DAY_XRAY_COUNT
        v_day_manul            NUMBER := 0;      -- CS_DAY_MANUL
        v_day_dcltn            NUMBER := 0;      -- CS_DAY_DCLTN_COUNT
        v_rep_tot              NUMBER := 0;      -- CS_REP_TOT_COUNT
        v_rep_xray             NUMBER := 0;      -- CS_REP_XRAY_COUNT
        v_rep_manul            NUMBER := 0;      -- CS_REP_MANUL_COUNT
        v_rep_dcltn            NUMBER := 0;      -- CS_REP_DCLTN_COUNT
    BEGIN
        DBMS_LOB.createtemporary (retVal, TRUE);

        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_port);
        v_title := CF_INTERVALFormula (v_p_fm_date, v_p_to_date);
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
   size: A4 portrait;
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

        dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>اليوم</th><th>اجمالى عدد الحاويات</th><th>حاويات اشعة</th><th>حاويات يدوى</th><th>عدد البيانات</th><th>نسبة حاويات الفحص</th></tr></thead><tbody>');
        FOR q IN (SELECT /*+ INDEX (ACTIVITY_TRANSACTION_IDX_002) */  
ACTVY_ISN,SUBSTR(ACTVY_SUB_ID,4,10) DCLTN_ISN
,ACTVY_DATE
,TO_CHAR(ACTVY_DATE,'dd-MM-RRRR')  MYACT_DATE
,TO_CHAR(ACTVY_DATE,'RRRR-mm-dd')  MYACT_DATE_order
FROM ACTIVITY_TRANSACTIONS ACT1

 WHERE SYSOBJ_ID = 21 AND SUBJ_CODE = 1 AND ACTVY_TYPE = 55 AND  ACTVY_DATE >= 
to_date(v_p_fm_date,'dd-MM-RRRR') and 
ACTVY_DATE
< (to_date(v_p_to_date,'dd-MM-RRRR') +1)
and not EXISTS
(
SELECT /*+ INDEX (ACTIVITY_TRANSACTIONS_ASH_IDX) */ 1
FROM ACTIVITY_TRANSACTIONS 

 WHERE 
 SYSOBJ_ID = 21 AND SUBJ_CODE = 1 AND ACTVY_TYPE = 55 AND  
ACTVY_SUB_ID=ACT1.ACTVY_SUB_ID

AND ACTVY_DATE < ACT1.ACTVY_DATE
)
ORDER BY  MYACT_DATE_order)
        LOOP
            IF v_day IS NOT NULL AND v_day <> q.MYACT_DATE THEN   -- G_DATE row of the previous day
                dbms_lob.append (retVal, '<tr>' || HTML_CELL (v_day) || HTML_CELL (TO_CHAR (v_day_tot, 'FM999G999G999G990'))
                    || HTML_CELL (TO_CHAR (v_day_xray, 'FM999G999G999G990')) || HTML_CELL (TO_CHAR (v_day_manul, 'FM999G999G999G990'))
                    || HTML_CELL (TO_CHAR (v_day_dcltn, 'FM999G999G999G990'))
                    || HTML_CELL (TRIM (TO_CHAR (CF_PERFormula (v_day_xray, v_day_tot), '99999999990D00')) || '%') || '</tr>');
                v_day_tot := 0; v_day_xray := 0; v_day_manul := 0; v_day_dcltn := 0;
            END IF;
            v_day       := q.MYACT_DATE;
            v_tot       := CF_TOT_CNTNR_COUNTFormula (v_p_port, q.DCLTN_ISN);
            v_xray      := CF_COUNTFormula (v_p_port, q.DCLTN_ISN);
            v_day_tot   := v_day_tot + v_tot;
            v_day_xray  := v_day_xray + v_xray;
            v_day_manul := v_day_manul + (v_tot - v_xray);   -- CF_COUNT_DIFF
            v_day_dcltn := v_day_dcltn + CF_IS_IMPORT_DCLTNFormula (v_p_port, q.DCLTN_ISN);
            v_rep_tot   := v_rep_tot + v_tot;
            v_rep_xray  := v_rep_xray + v_xray;
            v_rep_manul := v_rep_manul + (v_tot - v_xray);
            v_rep_dcltn := v_rep_dcltn + CF_IS_IMPORT_DCLTNFormula (v_p_port, q.DCLTN_ISN);
        END LOOP;
        IF v_day IS NOT NULL THEN   -- last G_DATE row
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (v_day) || HTML_CELL (TO_CHAR (v_day_tot, 'FM999G999G999G990'))
                || HTML_CELL (TO_CHAR (v_day_xray, 'FM999G999G999G990')) || HTML_CELL (TO_CHAR (v_day_manul, 'FM999G999G999G990'))
                || HTML_CELL (TO_CHAR (v_day_dcltn, 'FM999G999G999G990'))
                || HTML_CELL (TRIM (TO_CHAR (CF_PERFormula (v_day_xray, v_day_tot), '99999999990D00')) || '%') || '</tr>');
        END IF;
        dbms_lob.append (retVal, '<tr style="font-weight:bold;">' || HTML_CELL ('المجموع')
            || HTML_CELL (TO_CHAR (v_rep_tot, 'FM999G999G999G990')) || HTML_CELL (TO_CHAR (v_rep_xray, 'FM999G999G999G990'))
            || HTML_CELL (TO_CHAR (v_rep_manul, 'FM999G999G999G990')) || HTML_CELL (TO_CHAR (v_rep_dcltn, 'FM999G999G999G990'))
            || HTML_CELL (TRIM (TO_CHAR (CF_PERFormula (v_rep_xray, v_rep_tot), '99999999990D00')) || '%') || '</tr>');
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
    END ARD_SPSS8960;
END SPSS8960_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8960_ARD FOR LIB_APX_USR.SPSS8960_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8960_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8960_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8960_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8960_ARD TO CUSTOMS;
