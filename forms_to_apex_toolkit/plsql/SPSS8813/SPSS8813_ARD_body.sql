-- =============================================================================
-- Package body: SPSS8813_ARD   (matches SPSS8813_ARD_spec.sql)   Version: 001
-- Layout of SPSS8813.rdf (landscape, right to left):
--   margin : port name, الرقم / التاريخ / الموافق, title MODULE_NAME + CF_date, footer report number + dates
--   table  : التاريخ | عدد الحاويات | عدد الحاويات النمطية | عدد البوالص | عدد الطرود | عدد السيارات | الوزن بالطن
--            one row per G_CLRNC_DT0 (F_2 MI-MM-RRRR, CS_11..CS_66); last row الـمـجـمـــــوع (CS_1..CS_6)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8813_ARD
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

    FUNCTION ARD_SPSS8813 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB
    IS
        retVal                 CLOB;
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_start_dt             DATE := TO_DATE (TRIM (P_PARAMETER2), 'YYYY-MM-MI');   -- Hijri, as the RDF START_DT
        v_end_dt               DATE := TO_DATE (TRIM (P_PARAMETER3), 'YYYY-MM-MI');
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER4;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER5;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1 (GET_PORT_NAME)
        v_title                VARCHAR2 (500);   -- CF_date
        v_day                  DATE;             -- CLRNC_DT0
        v_cs_11                NUMBER; v_cs_22 NUMBER; v_cs_33 NUMBER; v_cs_55 NUMBER;
        v_sum_isn44            NUMBER; v_sum_isn66 NUMBER;   -- CF_1 placeholders
        v_wt1 NUMBER; v_wt2 NUMBER; v_wt3 NUMBER; v_wt4 NUMBER;
        v_qty1 NUMBER; v_qty2 NUMBER; v_qty3 NUMBER; v_qty4 NUMBER;
        v_cs_1                 NUMBER := 0; v_cs_2 NUMBER := 0; v_cs_3 NUMBER := 0;
        v_cs_4                 NUMBER := 0; v_cs_5 NUMBER := 0; v_cs_6 NUMBER := 0;
    BEGIN
        DBMS_LOB.createtemporary (retVal, TRUE);

        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        IF v_start_dt <> v_end_dt THEN   -- CF_dateFormula
            v_title := ' خلال الفترة من : ' || TO_CHAR (v_start_dt, 'MI-MM-RRRR') || ' إلى: ' || TO_CHAR (v_end_dt, 'MI-MM-RRRR');
        ELSE
            v_title := ' بتاريخ ' || TO_CHAR (v_start_dt, 'MI-MM-RRRR');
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

        dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>التاريخ</th><th>عدد الحاويات</th>'
            || '<th>عدد الحاويات النمطية</th><th>عدد البوالص</th><th>عدد الطرود</th><th>عدد السيارات</th>'
            || '<th>الوزن بالطن</th></tr></thead><tbody>');
        -- G_CLRNC_DT0 (Q_2)
        FOR d IN (SELECT DISTINCT dgt.clrnc_dt clrnc_dt0
                    FROM dcltn_gate_trans dgt
                   WHERE dgt.port_cd = v_p_curr_port_cd AND dgt.clrnc_dt BETWEEN v_start_dt AND v_end_dt
                ORDER BY 1)
        LOOP
            v_day := d.clrnc_dt0;
            SELECT NVL (SUM (sum_isn11), 0) INTO v_cs_11 FROM ( select  CLRNC_DT2 CLRNC_DT11,
        COUNT( * ) SUM_ISN11
from
(
select distinct min(CLRNC_DT) CLRNC_DT2,PORT_CD,MFST_TYPE,MFST_NBR,MFST_DT,CNTNR_SEQ
from
(
select dcltn_gate_trans.CLRNC_DT,VSSL_CNTNRS.port_cd,VSSL_CNTNRS.MFST_TYPE,VSSL_CNTNRS.MFST_NBR,VSSL_CNTNRS.MFST_DT,VSSL_CNTNRS.CNTNR_SEQ
from dcltn_gate_trans,sea_dlvy_orders,sea_dlvy_ITEMS,VSSL_bl_items,VSSL_Cntnrs
 where  dcltn_gate_trans.PORT_CD =v_p_curr_port_cd
and dcltn_gate_trans.CLRNC_DT  BETWEEN v_start_dt AND v_end_dt
 and dcltn_gate_trans.DGT_TYPE=2
and dcltn_gate_trans.PORT_CD=sea_dlvy_orders.PORT_CD
and dcltn_gate_trans.SEA_SHPG_AGNT_NBR=sea_dlvy_orders.SHPG_AGNT_NBR
and dcltn_gate_trans.SEA_DLVY_NBR=sea_dlvy_orders.DO_NBR
and dcltn_gate_trans.SEA_DLVY_DT=sea_dlvy_orders.DO_ISS_DT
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
union all
select dcltn_gate_trans.CLRNC_DT,VSSL_CNTNRS.port_cd,VSSL_CNTNRS.MFST_TYPE,VSSL_CNTNRS.MFST_NBR,VSSL_CNTNRS.MFST_DT,VSSL_CNTNRS.CNTNR_SEQ
from dcltn_gate_trans,declarations,sea_dlvy_orders,sea_dlvy_ITEMS,VSSL_bl_items,VSSL_Cntnrs
 where  dcltn_gate_trans.PORT_CD =v_p_curr_port_cd
and dcltn_gate_trans.CLRNC_DT  BETWEEN v_start_dt AND v_end_dt
and dcltn_gate_trans.DGT_TYPE=1
and dcltn_gate_trans.PORT_CD=declarations.PORT_CD
and dcltn_gate_trans.DCLTN_ISN=declarations.DCLTN_ISN
and declarations.PORT_CD=sea_dlvy_orders.PORT_CD
and declarations.DCLTN_ISN=sea_dlvy_orders.DCLTN_ISN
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
union all
select dcltn_gate_trans.CLRNC_DT,VSSL_CNTNRS.port_cd,VSSL_CNTNRS.MFST_TYPE,VSSL_CNTNRS.MFST_NBR,VSSL_CNTNRS.MFST_DT,VSSL_CNTNRS.CNTNR_SEQ
from dcltn_gate_trans,sea_dlvy_ITEMS,VSSL_bl_items,VSSL_Cntnrs
 where  dcltn_gate_trans.PORT_CD =v_p_curr_port_cd
and dcltn_gate_trans.CLRNC_DT  BETWEEN v_start_dt AND v_end_dt
 and dcltn_gate_trans.DGT_TYPE=3
and dcltn_gate_trans.PORT_CD=sea_dlvy_ITEMS.PORT_CD
and dcltn_gate_trans.SEA_SHPG_AGNT_NBR=sea_dlvy_ITEMS.SHPG_AGNT_NBR
and dcltn_gate_trans.SEA_DLVY_NBR=sea_dlvy_ITEMS.DO_NBR
and dcltn_gate_trans.SEA_DLVY_DT=sea_dlvy_ITEMS.DO_ISS_DT
--and dcltn_gate_trans.SEA_ITEM_SEQ=sea_dlvy_ITEMS.ITEM_SEQ
and dcltn_gate_trans.SEA_ITEM_SEQ=sea_dlvy_ITEMS.PRCSD_ITEM_SEQ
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
)
group by PORT_CD,MFST_TYPE,MFST_NBR,MFST_DT,CNTNR_SEQ
)
where CLRNC_DT2 = v_day
group by CLRNC_DT2) WHERE clrnc_dt11 = v_day;
            SELECT NVL (SUM (sum_isn22), 0) INTO v_cs_22 FROM (SELECT
            CLRNC_DT2 CLRNC_DT22,
            SUM (DECODED) SUM_ISN22
FROM
   (
    SELECT distinct
        MIN(DGT.CLRNC_DT) CLRNC_DT2,
         L_VBI.CNTNR_SEQ CNTNR,
         L_VBI.PORT_CD,
         L_VBI.MFST_TYPE,
         L_VBI.MFST_NBR,
         L_VBI.MFST_DT,
         L_VBI.BL_SEQ,
         L_VBI.ITEM_SEQ,
         DECODE(CT.TYPE_SIZE,20,1,2) DECODED
FROM
----------
  SEA_DLVY_ORDERS SDO,
  --VSSL_BLS L_VB,
  VSSL_BL_ITEMS L_VBI,
  VSSL_CNTNRS   VC,
  CNTNR_TYPES CT,
  SEA_DLVY_ITEMS SDI,
  DECLARATIONS DCLTN,
  DCLTN_GATE_TRANS DGT
  ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
 WHERE
    DGT.PORT_CD=v_p_curr_port_cd  AND
    DCLTN.PORT_CD   =DGT.PORT_CD   AND
    DCLTN.DCLTN_ISN=DGT.DCLTN_ISN AND
   /*(
    (DCLTN.DCLTN_TYPE_CD IN (1,2) AND  DCLTN.DCLTN_STA_CD=9)
     OR
    (DCLTN.DCLTN_TYPE_CD IN (3,4,5,6) AND  DCLTN.DCLTN_STA_CD=5)
   ) AND
*/
    SDO.PORT_CD       = DCLTN.PORT_CD    AND
    SDO.DCLTN_ISN    = DCLTN.DCLTN_ISN AND
    SDI.PORT_CD                =  SDO.PORT_CD               AND
    SDI.SHPG_AGNT_NBR =  SDO.SHPG_AGNT_NBR AND
    SDI.DO_NBR                  =  SDO.DO_NBR                 AND
    SDI.DO_ISS_DT             =  SDO.DO_ISS_DT            AND
    L_VBI.PORT_CD      = SDI.MFST_PORT_CD  AND
    L_VBI.MFST_TYPE  = SDI.MFST_TYPE          AND
    L_VBI.MFST_NBR   = SDI.MFST_NBR             AND
    L_VBI.MFST_DT      = SDI.MFST_DT               AND
    L_VBI.BL_SEQ         = SDI.BL_SEQ                  AND
    L_VBI.ITEM_SEQ     = SDI.ITEM_SEQ             AND
    L_VBI.CNTNR_SEQ IS NOT NULL                  AND
    VC.PORT_CD     = L_VBI.PORT_CD        AND
    VC.MFST_TYPE = L_VBI.MFST_TYPE    AND
    VC.MFST_NBR   = L_VBI.MFST_NBR     AND
    VC.MFST_DT      = L_VBI.MFST_DT       AND
    VC.CNTNR_SEQ = L_VBI.CNTNR_SEQ AND
    CT.CNTNR_TYPE_CD = VC.CNTNR_TYPE_CD AND
EXISTS
(
 SELECT  1  FROM DCLTN_GATE_TRANS DGT1 WHERE
 DGT1.CLRNC_DT                      =v_day                             AND
(
   (
                                   DGT1.PORT_CD                        = dcltn.PORT_CD                          AND
                                   DGT1.DCLTN_ISN                     =dcltn.DCLTN_ISN                        AND
                                   DGT1.DGT_TYPE                      =1
  )
OR
  (
                                                      DGT1.PORT_CD                        = SDO.PORT_CD                     AND
                                                      DGT1.DCLTN_ISN                     =SDO.DCLTN_ISN                   AND
                                                      DGT1.SEA_SHPG_AGNT_NBR =SDO.SHPG_AGNT_NBR      AND
                                                      DGT1.SEA_DLVY_NBR             = SDO.DO_NBR                      AND
                                                      DGT1.SEA_DLVY_DT                = SDO.DO_ISS_DT                 AND
                                                      DGT1.DGT_TYPE                       = 2
  )
OR
  (
                                                     DGT1.PORT_CD                        =   SDO.PORT_CD                        AND
                                                    DGT1.DCLTN_ISN                     =   SDO.DCLTN_ISN                      AND
                                                    DGT1.SEA_SHPG_AGNT_NBR =  SDO.SHPG_AGNT_NBR          AND
                                                    DGT1.SEA_DLVY_NBR              =  SDO.DO_NBR                          AND
                                                    DGT1.SEA_DLVY_DT                 =  SDO.DO_ISS_DT                     AND
                                                    DGT1.DGT_TYPE                       =3                                                  AND
                                                    DGT1.SEA_ITEM_SEQ               =  SDI.PRCSD_ITEM_SEQ
  )
---------------------------------
)
 )
GROUP BY L_VBI.CNTNR_SEQ ,
                   L_VBI.PORT_CD,
                   L_VBI.MFST_TYPE,
                   L_VBI.MFST_NBR,
                   L_VBI.MFST_DT,
                   L_VBI.BL_SEQ,
                   L_VBI.ITEM_SEQ,
                    DECODE(CT.TYPE_SIZE,20,1,2)
        )
                                           GROUP BY CLRNC_DT2) WHERE clrnc_dt22 = v_day;
            SELECT NVL (SUM (sum_isn33), 0) INTO v_cs_33 FROM (SELECT
            CLRNC_DT2 CLRNC_DT33,
            COUNT( * ) SUM_ISN33
FROM
   (
    SELECT distinct
        MIN(DGT.CLRNC_DT) CLRNC_DT2,
        SDI.MFST_PORT_CD,SDI.MFST_TYPE          ,    SDI.MFST_DT             ,    SDI.MFST_NBR             ,    SDI.BL_SEQ
FROM
----------
    SEA_DLVY_ORDERS SDO,
    SEA_DLVY_ITEMS SDI,
    DECLARATIONS DCLTN,
    DCLTN_GATE_TRANS DGT
 WHERE
    DGT.PORT_CD=v_p_curr_port_cd  AND
    DCLTN.PORT_CD   =DGT.PORT_CD   AND
    DCLTN.DCLTN_ISN=DGT.DCLTN_ISN AND
/*    (
     (DCLTN.DCLTN_TYPE_CD IN (1,2) AND  DCLTN.DCLTN_STA_CD=9)
      OR
     (DCLTN.DCLTN_TYPE_CD IN (3,4,5,6) AND  DCLTN.DCLTN_STA_CD=5)
    ) AND*/
    SDO.PORT_CD       = DCLTN.PORT_CD    AND
    SDO.DCLTN_ISN    = DCLTN.DCLTN_ISN AND
    SDI.PORT_CD                =  SDO.PORT_CD               AND
    SDI.SHPG_AGNT_NBR =  SDO.SHPG_AGNT_NBR AND
    SDI.DO_NBR                  =  SDO.DO_NBR                 AND
    SDI.DO_ISS_DT             =  SDO.DO_ISS_DT            AND
EXISTS
(
 SELECT  1  FROM DCLTN_GATE_TRANS DGT1 WHERE
 DGT1.CLRNC_DT                      =v_day                             AND
(
   (
                                   DGT1.PORT_CD                        = dcltn.PORT_CD                         AND
                                   DGT1.DCLTN_ISN                     =dcltn.DCLTN_ISN                      and
                                   DGT1.DGT_TYPE                      =1
  )
OR
  (
                                        --              DGT1.CLRNC_DT BETWEEN v_start_dt AND v_end_dt          AND
                                                      DGT1.PORT_CD                        = SDO.PORT_CD                         AND
                                                      DGT1.DCLTN_ISN                     =SDO.DCLTN_ISN                       AND
                                                      DGT1.SEA_SHPG_AGNT_NBR =SDO.SHPG_AGNT_NBR           AND
                                                      DGT1.SEA_DLVY_NBR             = SDO.DO_NBR                           AND
                                                      DGT1.SEA_DLVY_DT                = SDO.DO_ISS_DT                      AND
                                                      DGT1.DGT_TYPE = 2
  )
OR
  (
                                           --        DGT1.CLRNC_DT BETWEEN v_start_dt AND v_end_dt         AND
                                                   DGT1.PORT_CD                        =   SDO.PORT_CD                      AND
                                                   DGT1.DCLTN_ISN                     =   SDO.DCLTN_ISN                   AND
                                                   DGT1.SEA_SHPG_AGNT_NBR =  SDO.SHPG_AGNT_NBR        AND
                                                   DGT1.SEA_DLVY_NBR              =  SDO.DO_NBR                        AND
                                                   DGT1.SEA_DLVY_DT                 =  SDO.DO_ISS_DT                   AND
                                                   DGT1.DGT_TYPE                       =  3                                              AND
                                                   DGT1.SEA_ITEM_SEQ               =  SDI.PRCSD_ITEM_SEQ
  )
	)
)
GROUP BY SDI.MFST_PORT_CD,SDI.MFST_TYPE          ,    SDI.MFST_DT             ,    SDI.MFST_NBR             ,    SDI.BL_SEQ
)
         GROUP BY CLRNC_DT2) WHERE clrnc_dt33 = v_day;
            SELECT NVL (SUM (sum_isn55), 0) INTO v_cs_55 FROM (SELECT
            CLRNC_DT2 CLRNC_DT55,
            SUM(CAR_QTY) SUM_ISN55
FROM
   (
    SELECT
        MIN(DGT.CLRNC_DT) CLRNC_DT2,
        L_VBI.ACTL_QTY CAR_QTY,
        L_VBI.PORT_CD, L_VBI.MFST_TYPE, L_VBI.MFST_NBR, L_VBI.MFST_DT, L_VBI.BL_SEQ, L_VBI.ITEM_SEQ
FROM
----------
  SEA_DLVY_ORDERS SDO,
  VSSL_BL_ITEMS L_VBI,
  SEA_DLVY_ITEMS SDI,
  DECLARATIONS DCLTN,
  DCLTN_GATE_TRANS DGT,
  SEA_GOODS_TYPES   SGT
 ---------------------------------------------------------------------------------------
 WHERE
    DGT.PORT_CD=v_p_curr_port_cd  AND
    DCLTN.PORT_CD   =DGT.PORT_CD   AND
    DCLTN.DCLTN_ISN=DGT.DCLTN_ISN AND
 /*  (
    (DCLTN.DCLTN_TYPE_CD IN (1,2) AND  DCLTN.DCLTN_STA_CD=9)
     OR
    (DCLTN.DCLTN_TYPE_CD IN (3,4,5,6) AND  DCLTN.DCLTN_STA_CD=5)
   ) AND
*/
    SDO.PORT_CD       = DCLTN.PORT_CD    AND
    SDO.DCLTN_ISN    = DCLTN.DCLTN_ISN AND
    SDI.PORT_CD                =  SDO.PORT_CD               AND
    SDI.SHPG_AGNT_NBR =  SDO.SHPG_AGNT_NBR AND
    SDI.DO_NBR                  =  SDO.DO_NBR                 AND
    SDI.DO_ISS_DT             =  SDO.DO_ISS_DT            AND
  (  SGT.MARK_REQ=1 AND
  L_VBI.GDS_TYPE_CD =SGT.GDS_TYPE_CD
   )AND
    L_VBI.PORT_CD          = SDI.MFST_PORT_CD AND
    L_VBI.MFST_TYPE      = SDI.MFST_TYPE         AND
    L_VBI.MFST_NBR       = SDI.MFST_NBR            AND
    L_VBI.MFST_DT          = SDI.MFST_DT              AND
    L_VBI.BL_SEQ             = SDI.BL_SEQ                 AND
    L_VBI.ITEM_SEQ         = SDI.ITEM_SEQ            AND
EXISTS
(
 SELECT  1  FROM DCLTN_GATE_TRANS DGT1 WHERE
 DGT1.CLRNC_DT                      =v_day                             AND
(
   (DGT1.DGT_TYPE =1  AND
                                   DGT1.PORT_CD                        = dcltn.PORT_CD                          AND
                                   DGT1.DCLTN_ISN                     =dcltn.DCLTN_ISN
  )
OR
  (
                               --                       DGT1.CLRNC_DT BETWEEN v_start_dt AND v_end_dt      AND
                                                      DGT1.PORT_CD                        = SDO.PORT_CD                     AND
                                                      DGT1.DCLTN_ISN                     =SDO.DCLTN_ISN                   AND
                                                      DGT1.SEA_SHPG_AGNT_NBR =SDO.SHPG_AGNT_NBR      AND
                                                      DGT1.SEA_DLVY_NBR             = SDO.DO_NBR                      AND
                                                      DGT1.SEA_DLVY_DT                = SDO.DO_ISS_DT               AND
                                                      DGT1.DGT_TYPE = 2
  )
OR
  (
                              --                      DGT1.CLRNC_DT BETWEEN v_start_dt AND v_end_dt           AND
                                                    DGT1.PORT_CD                        =   SDO.PORT_CD                        AND
                                                    DGT1.DCLTN_ISN                     =   SDO.DCLTN_ISN                      AND
                                                    DGT1.SEA_SHPG_AGNT_NBR =  SDO.SHPG_AGNT_NBR          AND
                                                    DGT1.SEA_DLVY_NBR              =  SDO.DO_NBR                          AND
                                                    DGT1.SEA_DLVY_DT                 =  SDO.DO_ISS_DT                     AND
                                                    DGT1.DGT_TYPE                        =3                                                 AND
                                                    DGT1.SEA_ITEM_SEQ               =  SDI.PRCSD_ITEM_SEQ
  )
)
---------------------------------
 )
GROUP BY L_VBI.PORT_CD, L_VBI.MFST_TYPE, L_VBI.MFST_NBR, L_VBI.MFST_DT, L_VBI.BL_SEQ, L_VBI.ITEM_SEQ,L_VBI.ACTL_QTY
        )
                                           GROUP BY CLRNC_DT2) WHERE clrnc_dt55 = v_day;
            -- Q_8 + CF_1Formula (verbatim)
            SELECT SUM(DLVRD_WT), SUM(DLVRD_QTY)
            INTO V_WT1, V_QTY1
            FROM SEA_DLVY_ITEMS SDI, SEA_DLVY_ORDERS SDO, DECLARATIONS DCLTN, DCLTN_GATE_TRANS DGT
            WHERE DGT.PORT_CD = v_p_curr_port_cd
            AND DGT.DGT_TYPE  = 1
            AND DCLTN.DCLTN_TYPE_CD IN (1,2)
            AND DCLTN.DCLTN_STA_CD=9
            AND DCLTN.PORT_CD=DGT.PORT_CD
            AND DCLTN.DCLTN_ISN=DGT.DCLTN_ISN
            AND DGT.CLRNC_DT = v_day
            AND SDI.PORT_CD = SDO.PORT_CD
            AND SDI.SHPG_AGNT_NBR = SDO.SHPG_AGNT_NBR
            AND SDI.DO_NBR = SDO.DO_NBR
            AND SDI.DO_ISS_DT = SDO.DO_ISS_DT
            AND SDO.PORT_CD=DCLTN.PORT_CD
            AND SDO.DCLTN_ISN=DCLTN.DCLTN_ISN
            AND (SDO.PORT_CD, SDO.SHPG_AGNT_NBR, SDO.DO_NBR, SDO.DO_ISS_DT) NOT IN
            (
            SELECT T.PORT_CD, T.SEA_SHPG_AGNT_NBR, T.SEA_DLVY_NBR, T.SEA_DLVY_DT
            FROM DCLTN_GATE_TRANS T
            WHERE T.DGT_TYPE  = 2
            AND T.PORT_CD=DCLTN.PORT_CD
            AND T.DCLTN_ISN=DCLTN.DCLTN_ISN
            )
            ;

            SELECT SUM(T3.CLRD_WT), SUM(T3.CLRD_QTY)
            INTO V_WT2, V_QTY2
            FROM DCLTN_GATE_TRANS T3
            WHERE T3.DGT_TYPE  IN (3, 5, 6)
            AND (T3.PORT_CD, T3.DCLTN_ISN) IN
            (
            SELECT T2.PORT_CD, T2.DCLTN_ISN
            FROM DCLTN_GATE_TRANS T2, DECLARATIONS D2
            WHERE T2.PORT_CD = v_p_curr_port_cd
            AND T2.DGT_TYPE  = 1
            AND D2.DCLTN_TYPE_CD IN (1,2)
            AND D2.DCLTN_STA_CD=9
            AND D2.PORT_CD=T2.PORT_CD
            AND D2.DCLTN_ISN=T2.DCLTN_ISN
            AND T2.CLRNC_DT = v_day
            )
            ;

            SELECT SUM(DECODE(DGT.DGT_TYPE, 2, DLVRD_WT, 0)- NVL(DGT.CLRD_WT, 0)),
            SUM(DECODE(DGT.DGT_TYPE, 2, DLVRD_QTY, 0)- NVL(DGT.CLRD_QTY, 0))
            INTO V_WT3, V_QTY3
            FROM SEA_DLVY_ITEMS SDI, DECLARATIONS DCLTN, DCLTN_GATE_TRANS DGT
            WHERE DGT.PORT_CD = v_p_curr_port_cd
            AND DGT.DGT_TYPE IN (2, 3, 5, 6)
            AND DCLTN.DCLTN_TYPE_CD IN (1,2)
            AND DCLTN.DCLTN_STA_CD=9
            AND DCLTN.PORT_CD=DGT.PORT_CD
            AND DCLTN.DCLTN_ISN=DGT.DCLTN_ISN
            AND SDI.PORT_CD = DGT.PORT_CD
            AND SDI.SHPG_AGNT_NBR = DGT.SEA_SHPG_AGNT_NBR
            AND SDI.DO_NBR = DGT.SEA_DLVY_NBR
            AND SDI.DO_ISS_DT = DGT.SEA_DLVY_DT
            AND (SDI.PRCSD_ITEM_SEQ = DGT.SEA_ITEM_SEQ OR DGT.SEA_ITEM_SEQ IS NULL)
            AND (DGT.PORT_CD, DGT.SEA_SHPG_AGNT_NBR, DGT.SEA_DLVY_NBR, DGT.SEA_DLVY_DT) IN
            (
            SELECT T.PORT_CD, T.SEA_SHPG_AGNT_NBR, T.SEA_DLVY_NBR, T.SEA_DLVY_DT
            FROM DCLTN_GATE_TRANS T, DECLARATIONS D
            WHERE T.PORT_CD = v_p_curr_port_cd
            AND T.DGT_TYPE  = 2
            AND D.DCLTN_TYPE_CD IN (1,2)
            AND D.DCLTN_STA_CD=9
            AND D.PORT_CD=T.PORT_CD
            AND D.DCLTN_ISN=T.DCLTN_ISN
            AND T.CLRNC_DT = v_day
            )
            ;

            SELECT SUM(DGT.CLRD_WT), SUM(DGT.CLRD_QTY)
            INTO V_WT4, V_QTY4
            FROM DECLARATIONS DCLTN, DCLTN_GATE_TRANS DGT
            WHERE DGT.PORT_CD = v_p_curr_port_cd
            AND DGT.DGT_TYPE IN (3, 5, 6)
            AND DCLTN.DCLTN_TYPE_CD IN (1,2)
            AND DCLTN.DCLTN_STA_CD=9
            AND DCLTN.PORT_CD=DGT.PORT_CD
            AND DCLTN.DCLTN_ISN=DGT.DCLTN_ISN
            AND DGT.CLRNC_DT = v_day
            ;

            v_sum_isn66 := V_WT1 - V_WT2 + V_WT3 + V_WT4;
            v_sum_isn66 := ROUND((v_sum_isn66/1000),3);

            v_sum_isn44 := V_QTY1 - V_QTY2 + V_QTY3 + V_QTY4;
            v_sum_isn44 := NVL (v_sum_isn44, 0);   -- CS_44 valueIfNull
            v_sum_isn66 := NVL (v_sum_isn66, 0);   -- CS_66 valueIfNull
            v_cs_1 := v_cs_1 + v_cs_11; v_cs_2 := v_cs_2 + v_cs_22; v_cs_3 := v_cs_3 + v_cs_33;
            v_cs_4 := v_cs_4 + v_sum_isn44; v_cs_5 := v_cs_5 + v_cs_55; v_cs_6 := v_cs_6 + v_sum_isn66;
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (TO_CHAR (v_day, 'MI-MM-RRRR')) || HTML_CELL (TO_CHAR (v_cs_11))
                || HTML_CELL (TO_CHAR (v_cs_22)) || HTML_CELL (TO_CHAR (v_cs_33)) || HTML_CELL (TO_CHAR (v_sum_isn44))
                || HTML_CELL (TO_CHAR (v_cs_55)) || HTML_CELL (TO_CHAR (v_sum_isn66)) || '</tr>');
        END LOOP;
        -- B_14 الـمـجـمـــــوع + CS_1..CS_6
        dbms_lob.append (retVal, '<tr>' || HTML_CELL ('الـمـجـمـــــوع', 'color:#0e0f50;font-weight:bold;')
            || HTML_CELL (TO_CHAR (v_cs_1), 'font-weight:bold;') || HTML_CELL (TO_CHAR (v_cs_2), 'font-weight:bold;')
            || HTML_CELL (TO_CHAR (v_cs_3), 'font-weight:bold;') || HTML_CELL (TO_CHAR (v_cs_4), 'font-weight:bold;')
            || HTML_CELL (TO_CHAR (v_cs_5), 'font-weight:bold;') || HTML_CELL (TO_CHAR (v_cs_6), 'font-weight:bold;')
            || '</tr></tbody></table>');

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
    END ARD_SPSS8813;
END SPSS8813_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8813_ARD FOR LIB_APX_USR.SPSS8813_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8813_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8813_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8813_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8813_ARD TO CUSTOMS;
