-- =============================================================================
-- Package body: SPSS8965_ARD   (matches SPSS8965_ARD_spec.sql)   Version: 001
-- Layout of SPSS8965.rdf (landscape, right to left):
--   margin : port name, title P_MODULE_NAME + CF_DATE, report number / date + page
--   R_3 (G_port_cntrctr_cd): شركة المناولة : CONTRACTOR_NAME
--   R_1 (G_DCLTN_ISN) / R_2 (G_CNTNR_MRK2): م, رقم البيان, تاريخ البيان, نوع البيان, حالة البيان, رقم الحاويه, رقم المنافست, م.الحاويه, تاريخ التفريغ, حالة الحاويه
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8965_ARD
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

    -- CF_INSPCT_ACT_RSLTFormula (RDF has no exception handler: a missing code raised ORA-01403 - here NULL, spec D7)
    FUNCTION CF_INSPCT_ACT_RSLTFormula (P_INSPCT_ACTN_CD NUMBER, P_INSPCT_RESULT_CD NUMBER) RETURN VARCHAR2 IS
    V_INSPCT_ACTNS_MEAN VARCHAR2(100);
    V_INSPCT_RESULTS_MEAN VARCHAR2(100);
    BEGIN
      BEGIN
        SELECT RV_MEANING INTO V_INSPCT_ACTNS_MEAN FROM CG_REF_CODES
        WHERE  RV_DOMAIN = 'INSPCT_ACTNS'
        AND    RV_LOW_VALUE = P_INSPCT_ACTN_CD;
      EXCEPTION WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN NULL;
      END;
      BEGIN
        SELECT RV_MEANING INTO V_INSPCT_RESULTS_MEAN FROM CG_REF_CODES
        WHERE  RV_DOMAIN = 'INSPCT_RESULTS'
        AND    RV_LOW_VALUE = P_INSPCT_RESULT_CD;
      EXCEPTION WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN NULL;
      END;
      RETURN V_INSPCT_ACTNS_MEAN||' / '||V_INSPCT_RESULTS_MEAN;
    END;

    -- CONTRACTOR_NAMEFormula (no exception handler in the RDF - here NULL, spec D7)
    FUNCTION CONTRACTOR_NAMEFormula (P_PORT_CNTRCTR_CD VARCHAR2) RETURN VARCHAR2 IS
    X VARCHAR2(200);
    BEGIN
      SELECT PORT_CNTRCTR_ANAME INTO X FROM PORT_CONTRACTORS
      WHERE PORT_CNTRCTR_CD = P_PORT_CNTRCTR_CD;
      RETURN X;
    EXCEPTION WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN RETURN NULL;
    END;

    FUNCTION ARD_SPSS8965 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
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
        RETURN CLOB
    IS
        retVal                 CLOB;
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_start_dt             DATE := TO_DATE (TRIM (P_PARAMETER2), 'YYYY-MM-MI');   -- Hijri, as the RDF START_DT
        v_end_dt               DATE := TO_DATE (TRIM (P_PARAMETER3), 'YYYY-MM-MI');
        v_p_dcltn_nbr          VARCHAR2 (100) := TRIM (P_PARAMETER4);
        v_p_dcltn_type         VARCHAR2 (10) := TRIM (P_PARAMETER5);
        v_p_grp_id             VARCHAR2 (100) := TRIM (P_PARAMETER6);
        v_p_dcltn_sta          VARCHAR2 (100) := TRIM (P_PARAMETER7);
        v_p_act_5_9            VARCHAR2 (10) := NVL (TRIM (P_PARAMETER8), '0');
        v_p_act_0_0            VARCHAR2 (10) := NVL (TRIM (P_PARAMETER9), '0');
        v_p_act_1_4            VARCHAR2 (10) := NVL (TRIM (P_PARAMETER10), '0');
        v_p_port_cntrctr_cd    VARCHAR2 (100) := TRIM (P_PARAMETER11);
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER12;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER13;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1_SEC1
        v_title                VARCHAR2 (500);   -- CF_DATE
        v_cs_serial            NUMBER := 0;      -- CS_SERIAL
        v_contractor           VARCHAR2 (100);   -- G_port_cntrctr_cd break
        v_dcltn_isn            NUMBER;           -- G_DCLTN_ISN break
        v_first                BOOLEAN := TRUE;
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

        -- R_3: G_port_cntrctr_cd, R_1: G_DCLTN_ISN, R_2: G_CNTNR_MRK2 (one Q_1 row each); a group starts when its value changes
        FOR q IN (SELECT  distinct port_cntrctr_cd,
declarations.PORT_CD,
declarations.dcltn_nbr,
declarations.dcltn_isn ,
declarations.dcltn_dt,
declarations.DCLTN_TYPE_CD,
declarations.DCLTN_STA_CD,
VSSL_CNTNRS.CNTNR_MRK,
vci1.INSPCT_ACTN_SEQ ,
vci1.INSPCT_ACTN_CD ,
vci1.INSPCT_RESULT_CD,
VSSL_CNTNRS.PORT_CD PORT_CD1,
VSSL_CNTNRS.MFST_TYPE,
VSSL_CNTNRS.MFST_NBR,
VSSL_CNTNRS.MFST_DT,
VSSL_CNTNRS.CNTNR_SEQ  ,
declarations.IMPR_NBR,
' '||importers.ARBC_IMPR_NAME importers_ARBC_IMPR_NAME,
' '||BRKR_NAME BRKR_NAME1,
vm.UNLD_DT

FROM declarations, sea_dlvy_orders ,sea_dlvy_items , vssl_bl_items , VSSL_CNTNRS ,importers,VSSL_CNTNR_INSPCTS  vci1,BRKR_MSTR  BM,VSSL_MFSTS vm

      WHERE 
        ((v_p_dcltn_type    = 1 AND declarations.DCLTN_TYPE_CD IN (1,2)) OR (v_p_dcltn_type IS NULL ) ) 
       and (declarations.DCLTN_NBR      =v_p_dcltn_nbr OR v_p_dcltn_nbr IS NULL)
       and declarations.port_cd=v_p_curr_port_cd
       and  (declarations.GROUP_ID      =v_p_grp_id OR v_p_grp_id IS NULL)
       and ((v_p_dcltn_sta  is null AND declarations.DCLTN_STA_CD IN (3,7,15,17)) OR (declarations.DCLTN_STA_CD = v_p_dcltn_sta ) ) 
       and TO_CHAR(declarations.DCLTN_DT,'RRRR-MM-MI') BETWEEN TO_CHAR(v_start_dt,'RRRR-MM-MI') AND TO_CHAR(v_end_dt,'RRRR-MM-MI') 
       and RECP_FLAG=1 
       AND port_cntrctr_cd IN (SELECT port_cntrctr_cd
                             FROM dcltn_contractor_grp)
      AND  (PORT_CNTRCTR_CD=v_p_port_cntrctr_cd OR v_p_port_cntrctr_cd IS NULL)
and declarations.port_cd=sea_dlvy_orders.port_cd              
AND declarations.DCLTN_ISN=sea_dlvy_orders.DCLTN_ISN                     
AND declarations.port_cd=importers.port_cd
AND declarations.impr_nbr=importers.impr_nbr      
and sea_dlvy_orders.PORT_CD=sea_dlvy_ITEMS.PORT_CD
and sea_dlvy_orders.SHPG_AGNT_NBR=sea_dlvy_ITEMS.SHPG_AGNT_NBR
and sea_dlvy_orders.DO_NBR=sea_dlvy_ITEMS.DO_NBR
and sea_dlvy_orders.DO_ISS_DT=sea_dlvy_ITEMS.DO_ISS_DT
and sea_dlvy_ITEMS.MFST_PORT_CD=VSSL_bl_items.PORT_CD
and sea_dlvy_ITEMS.MFST_TYPE=VSSL_bl_items.MFST_TYPE
and sea_dlvy_ITEMS.MFST_NBR=VSSL_bl_items.MFST_NBR
and sea_dlvy_ITEMS.MFST_DT=VSSL_bl_items.MFST_DT
and sea_dlvy_ITEMS.BL_SEQ=VSSL_bl_items.BL_SEQ
and sea_dlvy_ITEMS.ITEM_SEQ=VSSL_bl_items.ITEM_SEQ
and VSSL_bl_items.PORT_CD=VSSL_Cntnrs.PORT_CD
and VSSL_bl_items.MFST_TYPE=VSSL_Cntnrs.MFST_TYPE
and VSSL_bl_items.MFST_NBR=VSSL_Cntnrs.MFST_NBR
and VSSL_bl_items.MFST_DT=VSSL_Cntnrs.MFST_DT
and VSSL_bl_items.CNTNR_SEQ=VSSL_Cntnrs.CNTNR_SEQ
and VSSL_Cntnrs.PORT_CD=vci1.PORT_CD
AND VSSL_Cntnrs.MFST_TYPE=vci1.MFST_TYPE
AND VSSL_Cntnrs.MFST_NBR =vci1.MFST_NBR
AND VSSL_Cntnrs.MFST_DT =vci1.MFST_DT
AND VSSL_Cntnrs.CNTNR_SEQ=vci1.CNTNR_SEQ 
and   BM.LIC_TYPE(+) = declarations.LIC_TYPE
and   BM.LIC_NBR  (+) = declarations.LIC_NBR          
and VSSL_Cntnrs.PORT_CD=vm.PORT_CD
AND VSSL_Cntnrs.MFST_TYPE=vm.MFST_TYPE
AND VSSL_Cntnrs.MFST_NBR =vm.MFST_NBR
AND VSSL_Cntnrs.MFST_DT =vm.MFST_DT

and (
( 
        ( 
        vci1.INSPCT_ACTN_CD=5
        AND vci1.INSPCT_RESULT_CD=9 
        AND v_p_act_5_9 = 1 
        )

    or
        (
        vci1.INSPCT_ACTN_CD=0
        AND vci1.INSPCT_RESULT_CD=0
        AND v_p_act_0_0 = 1
        )
 
    or
        (
        vci1.INSPCT_ACTN_CD=1
        AND vci1.INSPCT_RESULT_CD=4
        AND v_p_act_1_4 = 1
        )
 )
        and (v_p_act_5_9 = 1 or v_p_act_0_0 = 1 or v_p_act_1_4 = 1)
or 
( 
       ( 
        vci1.INSPCT_ACTN_CD=5
        AND vci1.INSPCT_RESULT_CD=9 
        )

    or
        (
        vci1.INSPCT_ACTN_CD=0
        AND vci1.INSPCT_RESULT_CD=0
        )
 
    or
        (
        vci1.INSPCT_ACTN_CD=1
        AND vci1.INSPCT_RESULT_CD=4
        )
 )
        and (v_p_act_5_9 = 0 and v_p_act_0_0 = 0 and v_p_act_1_4 =0)
)
 and vci1.INSPCT_ACTN_SEQ =( select max(vci2.INSPCT_ACTN_SEQ) from VSSL_CNTNR_INSPCTS  vci2 WHERE
                                VSSL_Cntnrs.PORT_CD=vci2.PORT_CD
                                AND VSSL_Cntnrs.MFST_TYPE=vci2.MFST_TYPE
                                AND VSSL_Cntnrs.MFST_NBR =vci2.MFST_NBR
                                AND VSSL_Cntnrs.MFST_DT =vci2.MFST_DT
                                AND VSSL_Cntnrs.CNTNR_SEQ=vci2.CNTNR_SEQ
                            )    
and   exists   
(
SELECT   sea_dlvy_orders.DCLTN_ISN ,COUNT ( distinct   VSSL_CNTNRS.PORT_CD    || VSSL_CNTNRS.MFST_TYPE || VSSL_CNTNRS.MFST_NBR
     || VSSL_CNTNRS.MFST_DT   || VSSL_CNTNRS.CNTNR_SEQ ) cntnr_count  
      FROM sea_dlvy_orders ,sea_dlvy_items , vssl_bl_items , VSSL_CNTNRS
      WHERE
      sea_dlvy_orders.port_cd                        = declarations.port_cd
      AND sea_dlvy_orders.DCLTN_ISN                        =  declarations.DCLTN_ISN

and sea_dlvy_orders.PORT_CD=sea_dlvy_ITEMS.PORT_CD
and sea_dlvy_orders.SHPG_AGNT_NBR=sea_dlvy_ITEMS.SHPG_AGNT_NBR
and sea_dlvy_orders.DO_NBR=sea_dlvy_ITEMS.DO_NBR
and sea_dlvy_orders.DO_ISS_DT=sea_dlvy_ITEMS.DO_ISS_DT

and sea_dlvy_ITEMS.MFST_PORT_CD=VSSL_bl_items.PORT_CD
and sea_dlvy_ITEMS.MFST_TYPE=VSSL_bl_items.MFST_TYPE
and sea_dlvy_ITEMS.MFST_NBR=VSSL_bl_items.MFST_NBR
and sea_dlvy_ITEMS.MFST_DT=VSSL_bl_items.MFST_DT
and sea_dlvy_ITEMS.BL_SEQ=VSSL_bl_items.BL_SEQ
and sea_dlvy_ITEMS.ITEM_SEQ=VSSL_bl_items.ITEM_SEQ
and VSSL_bl_items.PORT_CD=VSSL_Cntnrs.PORT_CD
and VSSL_bl_items.MFST_TYPE=VSSL_Cntnrs.MFST_TYPE
and VSSL_bl_items.MFST_NBR=VSSL_Cntnrs.MFST_NBR
and VSSL_bl_items.MFST_DT=VSSL_Cntnrs.MFST_DT
and VSSL_bl_items.CNTNR_SEQ=VSSL_Cntnrs.CNTNR_SEQ
group by sea_dlvy_orders.DCLTN_ISN
having  COUNT ( distinct   VSSL_CNTNRS.PORT_CD    || VSSL_CNTNRS.MFST_TYPE || VSSL_CNTNRS.MFST_NBR
     || VSSL_CNTNRS.MFST_DT   || VSSL_CNTNRS.CNTNR_SEQ )>1

)
order by declarations.dcltn_nbr)
        LOOP
            IF v_first OR NVL (q.PORT_CNTRCTR_CD, '~') <> NVL (v_contractor, '~') THEN
                IF NOT v_first THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_first := FALSE;
                v_contractor := q.PORT_CNTRCTR_CD;
                v_dcltn_isn := NULL;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                         || LABEL_VALUE ('شركة المناولة :', CONTRACTOR_NAMEFormula (q.PORT_CNTRCTR_CD))
                                         || '</td></tr></tbody></table>');
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>م</th><th>رقم البيان</th><th>تاريخ البيان</th><th>نوع البيان</th><th>حالة البيان</th><th>رقم الحاويه</th><th>رقم المنافست</th><th>م.الحاويه</th><th>تاريخ التفريغ</th><th>حالة الحاويه</th></tr></thead><tbody>');
            END IF;
            IF v_dcltn_isn IS NULL OR q.DCLTN_ISN <> v_dcltn_isn THEN
                v_dcltn_isn := q.DCLTN_ISN;
                v_cs_serial := v_cs_serial + 1;
                dbms_lob.append (retVal, '<tr>' || HTML_CELL (TO_CHAR (v_cs_serial))
                    || HTML_CELL (TO_CHAR (q.DCLTN_NBR)) || HTML_CELL (TO_CHAR (q.DCLTN_DT, 'MI-MM-YYYY'))
                    || HTML_CELL (CF_DCLTN_TYPE_DESCFormula (q.DCLTN_TYPE_CD))
                    || HTML_CELL (CF_STATS_TYPE_NAMEFormula (q.DCLTN_TYPE_CD, q.DCLTN_STA_CD)));
            ELSE
                dbms_lob.append (retVal, '<tr><td></td><td></td><td></td><td></td><td></td>');
            END IF;
            dbms_lob.append (retVal, HTML_CELL (q.CNTNR_MRK) || HTML_CELL (TO_CHAR (q.MFST_NBR))
                || HTML_CELL (TO_CHAR (q.CNTNR_SEQ)) || HTML_CELL (TO_CHAR (q.UNLD_DT, 'MI-MM-YYYY'))
                || HTML_CELL (CF_INSPCT_ACT_RSLTFormula (q.INSPCT_ACTN_CD, q.INSPCT_RESULT_CD)) || '</tr>');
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
    END ARD_SPSS8965;
END SPSS8965_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8965_ARD FOR LIB_APX_USR.SPSS8965_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8965_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8965_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8965_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8965_ARD TO CUSTOMS;
