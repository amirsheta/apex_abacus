-- =============================================================================
-- Package body: SPSS8952_ARD   (matches SPSS8952_ARD_spec.sql)   Version: 001
-- Layout of SPSS8952.rdf (landscape, right to left):
--   margin : port name, title P_MODULE_NAME + V_DATE, footer
--   R_1 per declaration (G_USER_ID): رقم البيان، تاريخ البيان، نوع البيان، اسم المستورد، اسم المخلص، عدد الحاويات المفسوحة / الغير مفسوحة
--   R_CG$G_DET_G: م, رقم الحاوية, وصف البضاعة, تاريخ الفحص, وقت الفحص, العملية, نتيجة الفحص, حالة الفسح, اسم المشغل
--   M_1: إجمالي التقرير - المفسوحة / الغير مفسوحة، عدد البيانات
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8952_ARD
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

    -- CF_INSPCT_ACTIONFormula
    FUNCTION CF_INSPCT_ACTIONFormula (P_INSPCT_ACTN_CD NUMBER) RETURN VARCHAR2 IS
    V_NAME VARCHAR2(200);
    BEGIN
       SELECT ' '||RV_MEANING INTO V_NAME FROM CG_REF_CODES
        WHERE RV_LOW_VALUE = TO_CHAR(P_INSPCT_ACTN_CD) AND RV_DOMAIN = 'INSPCT_ACTNS';
       RETURN (V_NAME);
    EXCEPTION
       WHEN NO_DATA_FOUND THEN RETURN (NULL);
    END;

    -- GET_SEA_DLVY_ITEM_REMAINS (RDF program unit, verbatim)
    PROCEDURE GET_SEA_DLVY_ITEM_REMAINS (V_PORT_CD IN NUMBER, V_SHPG_AGNT_NBR IN NUMBER, V_DO_NBR IN NUMBER,
                                         V_DO_ISS_DT IN DATE, V_PRCSD_ITEM_SEQ IN NUMBER, V_WT OUT NUMBER, V_PKG OUT NUMBER) IS
        V_DCLTN_ISN NUMBER; V_CNT NUMBER; V_DGT_WT NUMBER; V_SDI_WT NUMBER; V_DGT_PKG NUMBER; V_SDI_PKG NUMBER;
    BEGIN
        V_WT := NULL; V_PKG := NULL;
        BEGIN
            SELECT DLVRD_WT, DLVRD_QTY INTO V_SDI_WT, V_SDI_PKG FROM SEA_DLVY_ITEMS
             WHERE PORT_CD = V_PORT_CD AND SHPG_AGNT_NBR = V_SHPG_AGNT_NBR AND DO_NBR = V_DO_NBR
               AND DO_ISS_DT = V_DO_ISS_DT AND PRCSD_ITEM_SEQ = V_PRCSD_ITEM_SEQ;
        EXCEPTION WHEN NO_DATA_FOUND THEN RETURN;
        END;
        V_SDI_WT := NVL(V_SDI_WT, 0); V_SDI_PKG := NVL(V_SDI_PKG, 0);
        BEGIN
            SELECT DCLTN_ISN INTO V_DCLTN_ISN FROM SEA_DLVY_ORDERS
             WHERE PORT_CD = V_PORT_CD AND SHPG_AGNT_NBR = V_SHPG_AGNT_NBR AND DO_NBR = V_DO_NBR AND DO_ISS_DT = V_DO_ISS_DT;
        EXCEPTION WHEN NO_DATA_FOUND THEN V_WT := V_SDI_WT; V_PKG := V_SDI_PKG; RETURN;
        END;
        SELECT COUNT(*) INTO V_CNT FROM DCLTN_GATE_TRANS WHERE PORT_CD = V_PORT_CD AND DCLTN_ISN = V_DCLTN_ISN AND DGT_TYPE = 1;
        IF NVL(V_CNT, 0) <> 0 THEN V_WT := 0; V_PKG := 0; RETURN; END IF;
        SELECT COUNT(*) INTO V_CNT FROM DCLTN_GATE_TRANS
         WHERE PORT_CD = V_PORT_CD AND SEA_SHPG_AGNT_NBR = V_SHPG_AGNT_NBR AND SEA_DLVY_NBR = V_DO_NBR
           AND SEA_DLVY_DT = V_DO_ISS_DT AND DGT_TYPE = 2;
        IF NVL(V_CNT, 0) <> 0 THEN V_WT := 0; V_PKG := 0; RETURN; END IF;
        SELECT SUM(CLRD_WT), SUM(CLRD_QTY) INTO V_DGT_WT, V_DGT_PKG FROM DCLTN_GATE_TRANS
         WHERE PORT_CD = V_PORT_CD AND SEA_SHPG_AGNT_NBR = V_SHPG_AGNT_NBR AND SEA_DLVY_NBR = V_DO_NBR
           AND SEA_DLVY_DT = V_DO_ISS_DT AND SEA_ITEM_SEQ = V_PRCSD_ITEM_SEQ AND DGT_TYPE IN (3, 5, 6);
        V_DGT_WT := NVL(V_DGT_WT, 0); V_DGT_PKG := NVL(V_DGT_PKG, 0);
        V_WT := GREATEST(V_SDI_WT - V_DGT_WT, 0);
        V_PKG := GREATEST(V_SDI_PKG - V_DGT_PKG, 0);
    END GET_SEA_DLVY_ITEM_REMAINS;

    -- CNTNR_HAS_REMAIN (RDF program unit): 1 = an item of the container still has weight to clear
    FUNCTION CNTNR_HAS_REMAIN (V_CNTNR_PORT_CD IN NUMBER, V_MFST_TYPE IN NUMBER, V_MFST_NBR IN NUMBER,
                               V_MFST_DT IN DATE, V_CNTNR_SEQ IN NUMBER) RETURN NUMBER IS
        V_PKG NUMBER; V_WT NUMBER;
    BEGIN
        FOR I IN (SELECT SDI.PORT_CD, SDI.SHPG_AGNT_NBR, SDI.DO_NBR, SDI.DO_ISS_DT, SDI.PRCSD_ITEM_SEQ
                    FROM SEA_DLVY_ITEMS SDI, VSSL_BL_ITEMS VBI
                   WHERE SDI.MFST_PORT_CD = VBI.PORT_CD AND SDI.MFST_TYPE = VBI.MFST_TYPE AND SDI.MFST_NBR = VBI.MFST_NBR
                     AND SDI.MFST_DT = VBI.MFST_DT AND SDI.BL_SEQ = VBI.BL_SEQ AND SDI.ITEM_SEQ = VBI.ITEM_SEQ
                     AND VBI.PORT_CD = V_CNTNR_PORT_CD AND VBI.MFST_TYPE = V_MFST_TYPE AND VBI.MFST_NBR = V_MFST_NBR
                     AND VBI.MFST_DT = V_MFST_DT AND VBI.CNTNR_SEQ = V_CNTNR_SEQ)
        LOOP
            GET_SEA_DLVY_ITEM_REMAINS (I.PORT_CD, I.SHPG_AGNT_NBR, I.DO_NBR, I.DO_ISS_DT, I.PRCSD_ITEM_SEQ, V_WT, V_PKG);
            V_WT := NVL(V_WT, 0);
            EXIT WHEN V_WT > 0;
        END LOOP;
        RETURN CASE WHEN V_WT > 0 THEN 1 ELSE 0 END;
    END CNTNR_HAS_REMAIN;

    FUNCTION ARD_SPSS8952 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER7   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER8   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB
    IS
        retVal                 CLOB;
        v_p_mfst_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER2);
        v_start_dt             DATE := TO_DATE (TRIM (P_PARAMETER3), 'YYYY-MM-MI');   -- Hijri, as the RDF START_DT
        v_end_dt               DATE := TO_DATE (TRIM (P_PARAMETER4), 'YYYY-MM-MI');
        v_p_dcltn_isn          VARCHAR2 (100) := TRIM (P_PARAMETER5);
        v_p_dcltn_type         VARCHAR2 (10) := NVL (TRIM (P_PARAMETER6), '1');
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER7;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER8;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_title                VARCHAR2 (500);   -- V_DATE
        v_prev_isn             VARCHAR2 (100);   -- G_USER_ID break
        v_grp_head             VARCHAR2 (4000);  -- M_CG$G_DET_G_HDR of the declaration
        v_grp_rows             CLOB;             -- R_CG$G_DET_G rows, written after the counts are known
        v_cs_count             NUMBER := 0;      -- CS_COUNT (reset per declaration)
        v_clrd                 NUMBER := 0;      -- CS_DCLTN_CNTNR_CLRD
        v_not_clrd             NUMBER := 0;      -- CS_DCLTN_CNTNR_NOT_CLRD
        v_rep_clrd             NUMBER := 0;      -- CS_REP_CNTNR_CLRD
        v_rep_not_clrd         NUMBER := 0;      -- CS_REP_CNTNR_NOT_CLRD
        v_dcltn_count          NUMBER := 0;      -- CS_DCLTN_DCLTN_NBR
        v_remain               NUMBER;
    BEGIN
        DBMS_LOB.createtemporary (retVal, TRUE);

        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        IF v_start_dt IS NOT NULL THEN   -- V_DATEFormula
            v_title := 'من تاريخ : ' || TO_CHAR (v_start_dt, 'MI-MM-YYYY') || '   إلى تاريخ : ' || TO_CHAR (v_end_dt, 'MI-MM-YYYY');
        END IF;
        dbms_lob.createtemporary (v_grp_rows, TRUE);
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
VCI.PORT_CD PORT_CD,
--VCI.MFST_TYPE MFST_TYPE,
--VCI.MFST_NBR MFST_NBR,
--VCI.MFST_DT MFST_DT,
VCI.CNTNR_SEQ CNTNR_SEQ,
VCI.INSPCT_ACTN_SEQ INSPCT_ACTN_SEQ,
--VCI.USER_ID USER_ID2,
VCI.INSPCT_ACTN_CD   INSPCT_ACTN_CD,
VCI.INSPCT_RESULT_CD INSPCT_RESULT_CD,
VCI.INSPCT_STA_CD INSPCT_STA_CD,

' '||USR.USR_ANAME USR_ANAME,
--USR.USER_ID USER_ID,

VCNTS.PORT_CD VCNTS_PORT_CD,
VCNTS.MFST_TYPE VCNTS_MFST_TYPE,
VCNTS.MFST_NBR VCNTS_MFST_NBR,
VCNTS.MFST_DT VCNTS_MFST_DT,
VCNTS.CNTNR_SEQ VCNTS_CNTNR_SEQ,
VCNTS.CNTNR_MRK CNTNR_MRK,

' '||IMP.ARBC_IMPR_NAME ARBC_IMPR_NAME,
--IMP.PORT_CD IMP_PORT_CD,
--IMP.IMPR_NBR IMP_IMPR_NBR,

DCLTN.DCLTN_NBR DCLTN_DCLTN_NBR,
DCLTN.DCLTN_DT DCLTN_DCLTN_DT,
DCLTN.PORT_CD DCLTN_PORT_CD,
--DCLTN.AGENT_NBR DCLTN_AGENT_NBR,
DCLTN.DCLTN_ISN DCLTN_ISN,
DT.TYPE_NAME,

--SDI.PORT_CD PORT_CD1,
--SDI.SHPG_AGNT_NBR SHPG_AGNT_NBR,
--SDI.DO_NBR DO_NBR2,
--SDI.DO_ISS_DT DO_ISS_DT2,
--SDI.PRCSD_ITEM_SEQ PRCSD_ITEM_SEQ,
--SDI.DLVRD_QTY DLVRD_QTY,
--SDI.MFST_PORT_CD MFST_PORT_CD,
--SDI.MFST_TYPE MFST_TYPE1,
--SDI.MFST_NBR MFST_NBR1,
--SDI.MFST_DT MFST_DT1,
--SDI.BL_SEQ BL_SEQ,
--SDI.ITEM_SEQ ITEM_SEQ2,
' '||VBI.ITEM_GDS_DESC ITEM_GDS_DESC,
/*
VBI.PORT_CD VBI_PORT_CD,
VBI.MFST_TYPE VBI_MFST_TYPE,
VBI.MFST_NBR VBI_MFST_NBR,
VBI.MFST_DT VBI_MFST_DT,
VBI.BL_SEQ VBI_BL_SEQ,
VBI.ITEM_SEQ ITEM_SEQ,

VBI.CNTNR_SEQ VBI_CNTNR_SEQ,

SDO.PORT_CD SDO_PORT_CD,
SDO.DO_NBR DO_NBR,
SDO.DO_ISS_DT DO_ISS_DT,
SDO.SHPG_AGNT_NBR SDO_SHPG_AGNT_NBR,
SDO.DCLTN_ISN SDO_DCLTN_ISN,
*/
BRKR_NAME

FROM

VSSL_CNTNR_INSPCTS VCI,
SEA_DLVY_ITEMS SDI,
VSSL_CNTNRS VCNTS,
SC_USERS USR,
IMPORTERS IMP,
DECLARATIONS DCLTN,
SEA_DLVY_ORDERS SDO,
VSSL_BL_ITEMS VBI,
DCLTN_TYPES  DT,
BRKR_MSTR       BM

WHERE

(DCLTN.DCLTN_ISN = NVL(v_p_dcltn_isn,DCLTN.DCLTN_ISN) ) AND
--VCI.INSPCT_ACTN_CD    = 1 AND
(v_p_dcltn_type = 1) AND
((VCI.INSPCT_ACTN_DATE BETWEEN v_start_dt  AND v_end_dt) or v_p_dcltn_isn is not null) AND
(VCI.PORT_CD = v_p_mfst_port_cd OR v_p_mfst_port_cd IS NULL) AND

  VCI.INSPCT_ACTN_SEQ =
                                (SELECT MAX(vi2.INSPCT_ACTN_SEQ) FROM VSSL_CNTNR_INSPCTS VI2 WHERE
                                  VI2.PORT_CD                 =VCI.PORT_CD           AND
                                  VI2.MFST_TYPE             =VCI.MFST_TYPE       AND
                                  VI2.MFST_NBR               =VCI.MFST_NBR        AND
                                  VI2.MFST_DT                  =VCI.MFST_DT          AND
                                  VI2.CNTNR_SEQ             =VCI.CNTNR_SEQ)
AND
VCI.PORT_CD                    =  SDI.MFST_PORT_CD AND
VCI.MFST_TYPE                =  SDI.MFST_TYPE AND
VCI.MFST_NBR                  =  SDI.MFST_NBR AND
VCI.MFST_DT                     =  SDI.MFST_DT AND

VCI.PORT_CD                      =  VCNTS.PORT_CD AND
VCI.MFST_TYPE                  =  VCNTS.MFST_TYPE AND
VCI.MFST_NBR                    =  VCNTS.MFST_NBR AND
VCI.MFST_DT                      =  VCNTS.MFST_DT AND
VCI.CNTNR_SEQ                 = VCNTS.CNTNR_SEQ AND

VCI.USER_PORT_CD        = USR.PORT_CD AND
VCI.USER_ID                     = USR.USER_ID AND

SDI.MFST_PORT_CD        =  VBI.PORT_CD   AND
SDI.MFST_TYPE                =  VBI.MFST_TYPE  AND
SDI.MFST_DT                    =  VBI.MFST_DT  AND
SDI.MFST_NBR                 =  VBI.MFST_NBR  AND
SDI.BL_SEQ                       =  VBI.BL_SEQ  AND
SDI.ITEM_SEQ                  =  VBI.ITEM_SEQ  AND

VBI.PORT_CD                   = VCNTS.PORT_CD  AND
VBI.MFST_TYPE               = VCNTS.MFST_TYPE  AND
VBI.MFST_NBR                 = VCNTS.MFST_NBR  AND
VBI.MFST_DT                    = VCNTS.MFST_DT  AND
VBI.CNTNR_SEQ               = VCNTS.CNTNR_SEQ  AND

SDI.PORT_CD                    = SDO.PORT_CD AND
SDI.SHPG_AGNT_NBR     = SDO.SHPG_AGNT_NBR AND
SDI.DO_NBR                      = SDO.DO_NBR AND
SDI.DO_ISS_DT                 = SDO.DO_ISS_DT AND

SDO.PORT_CD                  = DCLTN.PORT_CD  AND
SDO.DCLTN_ISN               = DCLTN.DCLTN_ISN  AND

DCLTN.PORT_CD              = IMP.PORT_CD  AND
DCLTN.AGENT_NBR         = IMP.IMPR_NBR  AND

DT.TYPE_ID                       = DCLTN.DCLTN_TYPE_CD AND

BM.LIC_TYPE(+)                = DCLTN.LIC_TYPE         AND
BM.LIC_NBR  (+)                = DCLTN.LIC_NBR

-----------------------======================================================================
UNION

SELECT
VCI.INSPCT_ACTN_DATE INSPCT_ACTN_DATE,
VCI.INSPCT_ACTN_TIME INSPCT_ACTN_TIME,
VCI.PORT_CD PORT_CD,
--VCI.MFST_TYPE MFST_TYPE,
--VCI.MFST_NBR MFST_NBR,
--VCI.MFST_DT MFST_DT,
VCI.CNTNR_SEQ CNTNR_SEQ,
VCI.INSPCT_ACTN_SEQ INSPCT_ACTN_SEQ,
--VCI.USER_ID USER_ID2,
VCI.INSPCT_ACTN_CD   INSPCT_ACTN_CD,
VCI.INSPCT_RESULT_CD INSPCT_RESULT_CD,
VCI.INSPCT_STA_CD INSPCT_STA_CD,

' '||USR.USR_ANAME USR_ANAME,
--USR.USER_ID USER_ID,

VC.PORT_CD VCNTS_PORT_CD,
VC.MFST_TYPE VCNTS_MFST_TYPE,
VC.MFST_NBR VCNTS_MFST_NBR,
VC.MFST_DT VCNTS_MFST_DT,
VC.CNTNR_SEQ VCNTS_CNTNR_SEQ,
VC.CNTNR_MRK CNTNR_MRK,

' '||IMP.ARBC_IMPR_NAME ARBC_IMPR_NAME,
--IMP.PORT_CD IMP_PORT_CD,
--IMP.IMPR_NBR IMP_IMPR_NBR,

DCLTN.DCLTN_NBR DCLTN_DCLTN_NBR,
DCLTN.DCLTN_DT DCLTN_DCLTN_DT,
DCLTN.PORT_CD DCLTN_PORT_CD,
--DCLTN.AGENT_NBR DCLTN_AGENT_NBR,
DCLTN.DCLTN_ISN DCLTN_ISN,
DT.TYPE_NAME,

--SDI.PORT_CD PORT_CD1,
--SDI.SHPG_AGNT_NBR SHPG_AGNT_NBR,
--SDI.DO_NBR DO_NBR2,
--SDI.DO_ISS_DT DO_ISS_DT2,
--SDI.PRCSD_ITEM_SEQ PRCSD_ITEM_SEQ,
--SDI.DLVRD_QTY DLVRD_QTY,
--SDI.MFST_PORT_CD MFST_PORT_CD,
--SDI.MFST_TYPE MFST_TYPE1,
--SDI.MFST_NBR MFST_NBR1,
--SDI.MFST_DT MFST_DT1,
--SDI.BL_SEQ BL_SEQ,
--SDI.ITEM_SEQ ITEM_SEQ2,
' '||VBI.ITEM_GDS_DESC ITEM_GDS_DESC,
/*
VBI.PORT_CD VBI_PORT_CD,
VBI.MFST_TYPE VBI_MFST_TYPE,
VBI.MFST_NBR VBI_MFST_NBR,
VBI.MFST_DT VBI_MFST_DT,
VBI.BL_SEQ VBI_BL_SEQ,
VBI.ITEM_SEQ ITEM_SEQ,

VBI.CNTNR_SEQ VBI_CNTNR_SEQ,

SDO.PORT_CD SDO_PORT_CD,
SDO.DO_NBR DO_NBR,
SDO.DO_ISS_DT DO_ISS_DT,
SDO.SHPG_AGNT_NBR SDO_SHPG_AGNT_NBR,
SDO.DCLTN_ISN SDO_DCLTN_ISN,
*/
BRKR_NAME


 FROM vssl_bls vb,
       vssl_bl_items vbi,
       vssl_cntnrs vc,
       vssl_cntnr_inspcts vci,
       DECLARATIONS DCLTN,
       SC_USERS USR,
        IMPORTERS IMP,
        DCLTN_TYPES  DT,
        BRKR_MSTR       BM

 WHERE


(DCLTN.DCLTN_ISN = NVL(v_p_dcltn_isn,DCLTN.DCLTN_ISN) ) AND
((VCI.INSPCT_ACTN_DATE BETWEEN v_start_dt  AND v_end_dt) or v_p_dcltn_isn is not null) AND
(VCI.PORT_CD = v_p_mfst_port_cd OR v_p_mfst_port_cd IS NULL) AND
 VCI.INSPCT_ACTN_SEQ =
                                (SELECT MAX(vi2.INSPCT_ACTN_SEQ) FROM VSSL_CNTNR_INSPCTS VI2 WHERE
                                  VI2.PORT_CD                 =VCI.PORT_CD           AND
                                  VI2.MFST_TYPE             =VCI.MFST_TYPE       AND
                                  VI2.MFST_NBR               =VCI.MFST_NBR        AND
                                  VI2.MFST_DT                  =VCI.MFST_DT          AND
                                  VI2.CNTNR_SEQ             =VCI.CNTNR_SEQ)
        AND (v_p_dcltn_type    = 2 )
        AND ((VCI.INSPCT_ACTN_DATE BETWEEN NVL(v_start_dt,VCI.INSPCT_ACTN_DATE) AND NVL(v_end_dt,VCI.INSPCT_ACTN_DATE)) )

 ---       AND (VCI.PORT_CD = V_MFST_PORT_CD)
AND
  VCI.INSPCT_ACTN_SEQ =
                                (SELECT MAX(vi2.INSPCT_ACTN_SEQ) FROM VSSL_CNTNR_INSPCTS VI2 WHERE
                                  VI2.PORT_CD                 =VCI.PORT_CD           AND
                                  VI2.MFST_TYPE             =VCI.MFST_TYPE       AND
                                  VI2.MFST_NBR               =VCI.MFST_NBR        AND
                                  VI2.MFST_DT                  =VCI.MFST_DT          AND
                                  VI2.CNTNR_SEQ             =VCI.CNTNR_SEQ)

        AND ((vb.port_cd = vbi.port_cd)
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
       AND (dcltn.port_cd   = vb.port_cd)
       AND (dcltn.dcltn_isn = vb.dcltn_isn)
AND
VCI.USER_PORT_CD                    = USR.PORT_CD AND
VCI.USER_ID                     = USR.USER_ID AND

DCLTN.PORT_CD              = IMP.PORT_CD  AND
DCLTN.AGENT_NBR         = IMP.IMPR_NBR  AND

DT.TYPE_ID                       = DCLTN.DCLTN_TYPE_CD AND

BM.LIC_TYPE(+)                = DCLTN.LIC_TYPE         AND
BM.LIC_NBR  (+)                = DCLTN.LIC_NBR
)
ORDER BY DCLTN_DCLTN_NBR, DCLTN_DCLTN_DT, DCLTN_ISN, INSPCT_ACTN_DATE, INSPCT_ACTN_TIME)
        LOOP
            IF v_prev_isn IS NULL OR v_prev_isn <> TO_CHAR (q.DCLTN_ISN) THEN
                IF v_prev_isn IS NOT NULL THEN
                    dbms_lob.append (retVal, REPLACE (REPLACE (v_grp_head, '#C#', TO_CHAR (v_clrd)), '#N#', TO_CHAR (v_not_clrd)));
                    dbms_lob.append (retVal, v_grp_rows);
                    dbms_lob.append (retVal, '</tbody></table>');
                    dbms_lob.trim (v_grp_rows, 0);
                END IF;
                v_prev_isn := TO_CHAR (q.DCLTN_ISN);
                v_cs_count := 0; v_clrd := 0; v_not_clrd := 0;
                v_dcltn_count := v_dcltn_count + 1;   -- CS_DCLTN_DCLTN_NBR: one per G_USER_ID record
                v_grp_head := '<table class="grp" dir="rtl" style="border-top:1px solid #0e0f50;"><tbody><tr><td>'
                    || LABEL_VALUE ('رقم البيان :', TO_CHAR (q.DCLTN_DCLTN_NBR)) || '</td><td>'
                    || LABEL_VALUE ('تاريخ البيان :', TO_CHAR (q.DCLTN_DCLTN_DT, 'MI-MM-YYYY')) || '</td><td>'
                    || LABEL_VALUE ('نــوع البيـــان :', q.TYPE_NAME) || '</td></tr><tr><td colspan="2">'
                    || LABEL_VALUE ('اسم المستورد :', q.ARBC_IMPR_NAME) || '</td><td>'
                    || LABEL_VALUE ('اسم المخلص :', q.BRKR_NAME) || '</td></tr><tr><td>'
                    || LABEL_VALUE ('عدد الحاويات المفسوحة :', '#C#') || '</td><td>'
                    || LABEL_VALUE ('عدد الحاويات الغير مفسوحة :', '#N#') || '</td><td></td></tr></tbody></table>'
                    || '<table class="data" dir="rtl"><thead><tr><th>م</th><th>رقم الحاوية</th><th>وصف البضاعة</th><th>تاريخ الفحص</th><th>وقت الفحص</th><th>العملية</th><th>نتيجة الفحص</th><th>حالة الفسح</th><th>اسم المشغل</th></tr></thead><tbody>';
            END IF;
            v_cs_count := v_cs_count + 1;
            v_remain := CNTNR_HAS_REMAIN (q.VCNTS_PORT_CD, q.VCNTS_MFST_TYPE, q.VCNTS_MFST_NBR, q.VCNTS_MFST_DT, q.VCNTS_CNTNR_SEQ);
            IF v_remain = 0 THEN
                v_clrd := v_clrd + 1; v_rep_clrd := v_rep_clrd + 1;
            ELSE
                v_not_clrd := v_not_clrd + 1; v_rep_not_clrd := v_rep_not_clrd + 1;
            END IF;
            dbms_lob.append (v_grp_rows, '<tr>' || HTML_CELL (TO_CHAR (v_cs_count)) || HTML_CELL (q.CNTNR_MRK)
                || HTML_CELL (q.ITEM_GDS_DESC, 'text-align:right;')
                || HTML_CELL (TO_CHAR (q.INSPCT_ACTN_DATE, 'MI-MM-YYYY')) || HTML_CELL (TO_CHAR (q.INSPCT_ACTN_TIME, 'HH24:MI'))
                || HTML_CELL (CF_INSPCT_ACTIONFormula (q.INSPCT_ACTN_CD)) || HTML_CELL (V_INSPCT_RESULTSFormula (q.INSPCT_RESULT_CD))
                || HTML_CELL (CASE WHEN v_remain = 0 THEN 'مفسوحة' ELSE 'غير مفسوحة' END)
                || HTML_CELL (q.USR_ANAME, 'text-align:right;') || '</tr>');
        END LOOP;
        IF v_prev_isn IS NOT NULL THEN
            dbms_lob.append (retVal, REPLACE (REPLACE (v_grp_head, '#C#', TO_CHAR (v_clrd)), '#N#', TO_CHAR (v_not_clrd)));
            dbms_lob.append (retVal, v_grp_rows);
            dbms_lob.append (retVal, '</tbody></table>');
        END IF;
        dbms_lob.freetemporary (v_grp_rows);
        -- M_1: إجمالي التقرير
        dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-top:2px solid #0e0f50;"><tbody><tr><td>'
            || LABEL_VALUE ('إجمالي التقرير :', NULL) || '</td><td>'
            || LABEL_VALUE ('عدد الحاويات المفسوحة :', TO_CHAR (v_rep_clrd)) || '</td><td>'
            || LABEL_VALUE ('عدد الحاويات الغير مفسوحة :', TO_CHAR (v_rep_not_clrd)) || '</td><td>'
            || LABEL_VALUE ('عدد البيانات :', TO_CHAR (v_dcltn_count)) || '</td></tr></tbody></table>');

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
    END ARD_SPSS8952;
END SPSS8952_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8952_ARD FOR LIB_APX_USR.SPSS8952_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8952_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8952_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8952_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8952_ARD TO CUSTOMS;
