-- =============================================================================
-- Package body: SPSS8802_ARD   (matches SPSS8802_ARD_spec.sql)   Version: 001
-- Layout of SPSS8802.rdf (main section landscape, right to left):
--   margin : port name (V_PORT_NAME_SEC1), title MODULE_NAME + CF_date, footer رقم التقرير / التاريخ هـ / م + page
--   X_G_Cross: التاريخ | الوصف (TYPE_NAME across) SUM_ISN, المجموع CS_SUM_ISN
--   R_1 (per date): عدد الحاويات, عدد الحاويات النمطية, عدد البوالص, عدد الطرود, عدد السيارات, الوزن بالطن; المجموع CS_1..CS_6
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8802_ARD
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

    FUNCTION ARD_SPSS8802 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB
    IS
        retVal                 CLOB;
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_start_dt             DATE := TO_DATE (P_PARAMETER2, 'YYYY-MM-MI');
        v_end_dt               DATE := TO_DATE (P_PARAMETER3, 'YYYY-MM-MI');
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER4;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER5;
        v_end_last             DATE := TO_DATE (P_PARAMETER3, 'YYYY-MM-MI') + 1 - 1 / 86400;   -- spec D5
        v_port_name            VARCHAR2 (100);   -- PORT_NAME / V_PORT_NAME_SEC1
        v_title                VARCHAR2 (250);   -- CF_date
        TYPE t_text   IS TABLE OF VARCHAR2 (240) INDEX BY PLS_INTEGER;
        TYPE t_number IS TABLE OF NUMBER INDEX BY VARCHAR2 (10);
        v_type_ids             t_text;           -- G_TYPE_NAME (columns)
        v_type_names           t_text;
        v_cell                 t_number;         -- SUM_ISN of one date
        v_type_total           t_number;         -- CS_SUM_ISN
        v_cntnrs               NUMBER;           -- CS_11
        v_teu                  NUMBER;           -- CS_22
        v_bls                  NUMBER;           -- CS_33
        v_packages             NUMBER;           -- CS_44 (SUM_ISN44 of CF_1)
        v_cars                 NUMBER;           -- CS_55
        v_weight               NUMBER;           -- CS_66 (SUM_ISN66 of CF_1)
        v_wt1 NUMBER; v_wt2 NUMBER; v_wt3 NUMBER; v_wt4 NUMBER;
        v_qty1 NUMBER; v_qty2 NUMBER; v_qty3 NUMBER; v_qty4 NUMBER;
        v_tot_cntnrs           NUMBER := 0;      -- CS_1
        v_tot_teu              NUMBER := 0;      -- CS_2
        v_tot_bls              NUMBER := 0;      -- CS_3
        v_tot_packages         NUMBER := 0;      -- CS_4
        v_tot_cars             NUMBER := 0;      -- CS_5
        v_tot_weight           NUMBER := 0;      -- CS_6
    BEGIN
        DBMS_LOB.createtemporary (retVal, TRUE);

        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        IF v_start_dt <> v_end_dt THEN   -- CF_dateFormula
            v_title := ' خلال الفترة من : ' || TO_CHAR (v_start_dt, 'MI-MM-RRRR') || ' إلى: ' || TO_CHAR (v_end_dt, 'MI-MM-RRRR');
        ELSE
            v_title := ' بتاريخ ' || TO_CHAR (v_start_dt, 'MI-MM-RRRR');
        END IF;
        -- G_TYPE_NAME: the matrix columns (WHERE TYPE_ID IN ('1','2','3','4') of the RDF; order by code - spec D4)
        SELECT RV_LOW_VALUE, RV_MEANING BULK COLLECT INTO v_type_ids, v_type_names
          FROM CG_REF_CODES
         WHERE RV_DOMAIN = 'COLL_ORDR_CTGRY' AND RV_LOW_VALUE IN ('1', '2', '3', '4')
         ORDER BY RV_LOW_VALUE;
        FOR i IN 1 .. v_type_ids.COUNT LOOP
            v_type_total (v_type_ids (i)) := 0;   -- CS_SUM_ISN
        END LOOP;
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

        dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>التاريخ</th>');
        FOR i IN 1 .. v_type_ids.COUNT LOOP
            dbms_lob.append (retVal, '<th>' || APEX_ESCAPE.HTML (v_type_names (i)) || '</th>');
        END LOOP;
        dbms_lob.append (retVal, '<th>عدد الحاويات</th><th>عدد الحاويات النمطية</th><th>عدد البوالص</th><th>عدد الطرود</th><th>عدد السيارات</th><th>الوزن بالطن</th></tr></thead><tbody>');
        -- G_CLRNC_DT: the matrix rows = dates of CG$Q_DCLTN_GATE_TRAN
        FOR d IN (SELECT DISTINCT CLRNC_DT FROM (
                    SELECT
                    CLRNC_DT,
                    TYPE_ID,
                    TYPE_NAME,
                    SUM(SUM_ISN) SUM_ISN
                    FROM
                    (
                    (
                    SELECT
                    CLRNC_DT,
                    TYPE_ID,
                    TYPE_NAME,
                    COUNT(DISTINCT SUM_ISN) SUM_ISN
                    FROM
                    (
                    (
                    SELECT
                    DGT.CLRNC_DT CLRNC_DT,
                    (CGR.RV_LOW_VALUE) TYPE_ID,
                    CGR.RV_MEANING TYPE_NAME,
                    DCLTN.DCLTN_ISN SUM_ISN
                    FROM
                    DECLARATIONS DCLTN,
                    DCLTN_GATE_TRANS DGT,
                    CG_REF_CODES CGR
                    WHERE
                    DCLTN.PORT_CD =DGT.PORT_CD AND
                    DCLTN.DCLTN_ISN=DGT.DCLTN_ISN AND
                    DGT.PORT_CD=v_p_curr_port_cd AND
                    DGT.CLRNC_DT BETWEEN v_start_dt AND v_end_last AND
                    (
                    (DCLTN.DCLTN_TYPE_CD IN (1,2) AND DCLTN.DCLTN_STA_CD=9)
                    OR
                    (DCLTN.DCLTN_TYPE_CD IN (3,4,5,6) AND DCLTN.DCLTN_STA_CD IN(4,5))
                    )
                    AND
                    CGR.RV_LOW_VALUE=DCLTN.DCLTN_TYPE_CD AND
                    CGR.RV_DOMAIN ='COLL_ORDR_CTGRY'
                    )
                    UNION
                    (
                    SELECT
                    CO.COLL_DT CLRNC_DT,
                    (CGR.RV_LOW_VALUE) TYPE_ID,
                    CGR.RV_MEANING TYPE_NAME,
                    DCLTN.DCLTN_ISN SUM_ISN
                    FROM
                    DECLARATIONS DCLTN,
                    COLL_ORDERS CO,
                    CG_REF_CODES CGR
                    WHERE
                    DCLTN.PORT_CD=v_p_curr_port_cd AND
                    (DCLTN.DCLTN_TYPE_CD IN (3,4,5,6) AND DCLTN.DCLTN_STA_CD IN(4,5))
                    AND
                    CO.COLL_DT BETWEEN v_start_dt AND v_end_last
                    AND
                    CO.PORT_CD = DCLTN.PORT_CD AND
                    CO.COLL_ORDR_NBR = DCLTN.DCLTN_NBR AND
                    CO.COLL_ORDR_DT = DCLTN.DCLTN_DT AND
                    CO.COLL_ORDR_CTGRY = DCLTN.DCLTN_TYPE_CD AND
                    CO.COLL_ORDR_STA = 2
                    AND
                    CGR.RV_LOW_VALUE=DCLTN.DCLTN_TYPE_CD
                    AND
                    CGR.RV_DOMAIN='COLL_ORDR_CTGRY'
                    )
                    )
                    GROUP BY CLRNC_DT,TYPE_ID,TYPE_NAME
                    )
                    UNION
                    (
                    SELECT
                    DGT.CLRNC_DT CLRNC_DT,
                    (CGR.RV_LOW_VALUE) TYPE_ID,
                    CGR.RV_MEANING TYPE_NAME,
                    0
                    FROM
                    (
                    SELECT DISTINCT CLRNC_DT
                    FROM DCLTN_GATE_TRANS
                    WHERE
                    PORT_CD=v_p_curr_port_cd AND
                    CLRNC_DT BETWEEN v_start_dt AND v_end_last
                    ) DGT,
                    CG_REF_CODES CGR
                    WHERE
                    CGR.RV_DOMAIN='COLL_ORDR_CTGRY'
                    )
                    )
                    WHERE TYPE_ID IN ('1','2','3','4')
                    GROUP BY TYPE_ID,CLRNC_DT,TYPE_NAME
                  ) ORDER BY CLRNC_DT)
        LOOP
            v_cell.DELETE;
            -- CG$Q_DCLTN_GATE_TRAN, cells of the date (SUM_ISN)
            FOR c IN (SELECT TYPE_ID, SUM_ISN FROM (
                    SELECT
                    CLRNC_DT,
                    TYPE_ID,
                    TYPE_NAME,
                    SUM(SUM_ISN) SUM_ISN
                    FROM
                    (
                    (
                    SELECT
                    CLRNC_DT,
                    TYPE_ID,
                    TYPE_NAME,
                    COUNT(DISTINCT SUM_ISN) SUM_ISN
                    FROM
                    (
                    (
                    SELECT
                    DGT.CLRNC_DT CLRNC_DT,
                    (CGR.RV_LOW_VALUE) TYPE_ID,
                    CGR.RV_MEANING TYPE_NAME,
                    DCLTN.DCLTN_ISN SUM_ISN
                    FROM
                    DECLARATIONS DCLTN,
                    DCLTN_GATE_TRANS DGT,
                    CG_REF_CODES CGR
                    WHERE
                    DCLTN.PORT_CD =DGT.PORT_CD AND
                    DCLTN.DCLTN_ISN=DGT.DCLTN_ISN AND
                    DGT.PORT_CD=v_p_curr_port_cd AND
                    DGT.CLRNC_DT BETWEEN v_start_dt AND v_end_last AND
                    (
                    (DCLTN.DCLTN_TYPE_CD IN (1,2) AND DCLTN.DCLTN_STA_CD=9)
                    OR
                    (DCLTN.DCLTN_TYPE_CD IN (3,4,5,6) AND DCLTN.DCLTN_STA_CD IN(4,5))
                    )
                    AND
                    CGR.RV_LOW_VALUE=DCLTN.DCLTN_TYPE_CD AND
                    CGR.RV_DOMAIN ='COLL_ORDR_CTGRY'
                    )
                    UNION
                    (
                    SELECT
                    CO.COLL_DT CLRNC_DT,
                    (CGR.RV_LOW_VALUE) TYPE_ID,
                    CGR.RV_MEANING TYPE_NAME,
                    DCLTN.DCLTN_ISN SUM_ISN
                    FROM
                    DECLARATIONS DCLTN,
                    COLL_ORDERS CO,
                    CG_REF_CODES CGR
                    WHERE
                    DCLTN.PORT_CD=v_p_curr_port_cd AND
                    (DCLTN.DCLTN_TYPE_CD IN (3,4,5,6) AND DCLTN.DCLTN_STA_CD IN(4,5))
                    AND
                    CO.COLL_DT BETWEEN v_start_dt AND v_end_last
                    AND
                    CO.PORT_CD = DCLTN.PORT_CD AND
                    CO.COLL_ORDR_NBR = DCLTN.DCLTN_NBR AND
                    CO.COLL_ORDR_DT = DCLTN.DCLTN_DT AND
                    CO.COLL_ORDR_CTGRY = DCLTN.DCLTN_TYPE_CD AND
                    CO.COLL_ORDR_STA = 2
                    AND
                    CGR.RV_LOW_VALUE=DCLTN.DCLTN_TYPE_CD
                    AND
                    CGR.RV_DOMAIN='COLL_ORDR_CTGRY'
                    )
                    )
                    GROUP BY CLRNC_DT,TYPE_ID,TYPE_NAME
                    )
                    UNION
                    (
                    SELECT
                    DGT.CLRNC_DT CLRNC_DT,
                    (CGR.RV_LOW_VALUE) TYPE_ID,
                    CGR.RV_MEANING TYPE_NAME,
                    0
                    FROM
                    (
                    SELECT DISTINCT CLRNC_DT
                    FROM DCLTN_GATE_TRANS
                    WHERE
                    PORT_CD=v_p_curr_port_cd AND
                    CLRNC_DT BETWEEN v_start_dt AND v_end_last
                    ) DGT,
                    CG_REF_CODES CGR
                    WHERE
                    CGR.RV_DOMAIN='COLL_ORDR_CTGRY'
                    )
                    )
                    WHERE TYPE_ID IN ('1','2','3','4')
                    GROUP BY TYPE_ID,CLRNC_DT,TYPE_NAME
                      ) WHERE CLRNC_DT = d.CLRNC_DT)
            LOOP
                v_cell (c.TYPE_ID) := c.SUM_ISN;
            END LOOP;
            -- Q_3 (CS_11)
            SELECT SUM (SUM_ISN11) INTO v_cntnrs FROM (
                    SELECT
                    CLRNC_DT2 CLRNC_DT11,
                    COUNT( * ) SUM_ISN11
                    FROM
                    (
                    SELECT distinct
                    MIN (DGT.CLRNC_DT) CLRNC_DT2,
                    L_VBI.CNTNR_SEQ CNTNR,
                    L_VBI.PORT_CD, L_VBI.MFST_TYPE, L_VBI.MFST_NBR, L_VBI.MFST_DT, L_VBI.BL_SEQ, L_VBI.ITEM_SEQ
                    FROM
                    SEA_DLVY_ORDERS SDO,
                    VSSL_BL_ITEMS L_VBI,
                    SEA_DLVY_ITEMS SDI,
                    DECLARATIONS DCLTN,
                    DCLTN_GATE_TRANS DGT
                    WHERE
                    DGT.PORT_CD=v_p_curr_port_cd AND
                    DCLTN.PORT_CD =DGT.PORT_CD AND
                    DCLTN.DCLTN_ISN=DGT.DCLTN_ISN AND
                    SDO.PORT_CD = DCLTN.PORT_CD AND
                    SDO.DCLTN_ISN = DCLTN.DCLTN_ISN AND
                    SDI.PORT_CD = SDO.PORT_CD AND
                    SDI.SHPG_AGNT_NBR = SDO.SHPG_AGNT_NBR AND
                    SDI.DO_NBR = SDO.DO_NBR AND
                    SDI.DO_ISS_DT = SDO.DO_ISS_DT AND
                    L_VBI.PORT_CD = SDI.MFST_PORT_CD AND
                    L_VBI.MFST_TYPE = SDI.MFST_TYPE AND
                    L_VBI.MFST_DT = SDI.MFST_DT AND
                    L_VBI.MFST_NBR = SDI.MFST_NBR AND
                    L_VBI.BL_SEQ = SDI.BL_SEQ AND
                    L_VBI.ITEM_SEQ = SDI.ITEM_SEQ AND
                    L_VBI.CNTNR_SEQ IS NOT NULL AND
                    EXISTS
                    (
                    SELECT 1 FROM DCLTN_GATE_TRANS DGT1 WHERE
                    DGT1.CLRNC_DT =d.CLRNC_DT AND
                    (
                    (DGT1.DGT_TYPE =1 AND
                    DGT1.PORT_CD = dcltn.PORT_CD AND
                    DGT1.DCLTN_ISN =dcltn.DCLTN_ISN
                    )
                    OR
                    (
                    DGT1.PORT_CD = SDO.PORT_CD AND
                    DGT1.DCLTN_ISN =SDO.DCLTN_ISN AND
                    DGT1.SEA_SHPG_AGNT_NBR =SDO.SHPG_AGNT_NBR AND
                    DGT1.SEA_DLVY_NBR = SDO.DO_NBR AND
                    DGT1.SEA_DLVY_DT = SDO.DO_ISS_DT AND
                    DGT1.DGT_TYPE = 2
                    )
                    OR
                    (
                    DGT1.PORT_CD = SDO.PORT_CD AND
                    DGT1.DCLTN_ISN = SDO.DCLTN_ISN AND
                    DGT1.SEA_SHPG_AGNT_NBR= SDO.SHPG_AGNT_NBR AND
                    DGT1.SEA_DLVY_NBR = SDO.DO_NBR AND
                    DGT1.SEA_DLVY_DT = SDO.DO_ISS_DT AND
                    DGT1.DGT_TYPE = 3 AND
                    DGT1.SEA_ITEM_SEQ = SDI.PRCSD_ITEM_SEQ
                    )
                    )
                    )
                    GROUP BY L_VBI.CNTNR_SEQ ,
                    L_VBI.PORT_CD,
                    L_VBI.MFST_TYPE,
                    L_VBI.MFST_NBR,
                    L_VBI.MFST_DT,
                    L_VBI.BL_SEQ,
                    L_VBI.ITEM_SEQ
                    )
                    GROUP BY CLRNC_DT2
                   );
            -- Q_4 (CS_22)
            SELECT SUM (SUM_ISN22) INTO v_teu FROM (
                    SELECT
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
                    SEA_DLVY_ORDERS SDO,
                    VSSL_BL_ITEMS L_VBI,
                    VSSL_CNTNRS VC,
                    CNTNR_TYPES CT,
                    SEA_DLVY_ITEMS SDI,
                    DECLARATIONS DCLTN,
                    DCLTN_GATE_TRANS DGT
                    WHERE
                    DGT.PORT_CD=v_p_curr_port_cd AND
                    DCLTN.PORT_CD =DGT.PORT_CD AND
                    DCLTN.DCLTN_ISN=DGT.DCLTN_ISN AND
                    SDO.PORT_CD = DCLTN.PORT_CD AND
                    SDO.DCLTN_ISN = DCLTN.DCLTN_ISN AND
                    SDI.PORT_CD = SDO.PORT_CD AND
                    SDI.SHPG_AGNT_NBR = SDO.SHPG_AGNT_NBR AND
                    SDI.DO_NBR = SDO.DO_NBR AND
                    SDI.DO_ISS_DT = SDO.DO_ISS_DT AND
                    L_VBI.PORT_CD = SDI.MFST_PORT_CD AND
                    L_VBI.MFST_TYPE = SDI.MFST_TYPE AND
                    L_VBI.MFST_NBR = SDI.MFST_NBR AND
                    L_VBI.MFST_DT = SDI.MFST_DT AND
                    L_VBI.BL_SEQ = SDI.BL_SEQ AND
                    L_VBI.ITEM_SEQ = SDI.ITEM_SEQ AND
                    L_VBI.CNTNR_SEQ IS NOT NULL AND
                    VC.PORT_CD = L_VBI.PORT_CD AND
                    VC.MFST_TYPE = L_VBI.MFST_TYPE AND
                    VC.MFST_NBR = L_VBI.MFST_NBR AND
                    VC.MFST_DT = L_VBI.MFST_DT AND
                    VC.CNTNR_SEQ = L_VBI.CNTNR_SEQ AND
                    CT.CNTNR_TYPE_CD = VC.CNTNR_TYPE_CD AND
                    EXISTS
                    (
                    SELECT 1 FROM DCLTN_GATE_TRANS DGT1 WHERE
                    DGT1.CLRNC_DT =d.CLRNC_DT AND
                    (
                    (
                    DGT1.PORT_CD = dcltn.PORT_CD AND
                    DGT1.DCLTN_ISN =dcltn.DCLTN_ISN AND
                    DGT1.DGT_TYPE =1
                    )
                    OR
                    (
                    DGT1.PORT_CD = SDO.PORT_CD AND
                    DGT1.DCLTN_ISN =SDO.DCLTN_ISN AND
                    DGT1.SEA_SHPG_AGNT_NBR =SDO.SHPG_AGNT_NBR AND
                    DGT1.SEA_DLVY_NBR = SDO.DO_NBR AND
                    DGT1.SEA_DLVY_DT = SDO.DO_ISS_DT AND
                    DGT1.DGT_TYPE = 2
                    )
                    OR
                    (
                    DGT1.PORT_CD = SDO.PORT_CD AND
                    DGT1.DCLTN_ISN = SDO.DCLTN_ISN AND
                    DGT1.SEA_SHPG_AGNT_NBR = SDO.SHPG_AGNT_NBR AND
                    DGT1.SEA_DLVY_NBR = SDO.DO_NBR AND
                    DGT1.SEA_DLVY_DT = SDO.DO_ISS_DT AND
                    DGT1.DGT_TYPE =3 AND
                    DGT1.SEA_ITEM_SEQ = SDI.PRCSD_ITEM_SEQ
                    )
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
                    GROUP BY CLRNC_DT2
                   );
            -- Q_5 (CS_33)
            SELECT SUM (SUM_ISN33) INTO v_bls FROM (
                    SELECT
                    CLRNC_DT2 CLRNC_DT33,
                    COUNT( * ) SUM_ISN33
                    FROM
                    (
                    SELECT distinct
                    MIN(DGT.CLRNC_DT) CLRNC_DT2,
                    SDI.MFST_PORT_CD,SDI.MFST_TYPE , SDI.MFST_DT , SDI.MFST_NBR , SDI.BL_SEQ
                    FROM
                    SEA_DLVY_ORDERS SDO,
                    SEA_DLVY_ITEMS SDI,
                    DECLARATIONS DCLTN,
                    DCLTN_GATE_TRANS DGT
                    WHERE
                    DGT.PORT_CD=v_p_curr_port_cd AND
                    DCLTN.PORT_CD =DGT.PORT_CD AND
                    DCLTN.DCLTN_ISN=DGT.DCLTN_ISN AND
                    SDO.PORT_CD = DCLTN.PORT_CD AND
                    SDO.DCLTN_ISN = DCLTN.DCLTN_ISN AND
                    SDI.PORT_CD = SDO.PORT_CD AND
                    SDI.SHPG_AGNT_NBR = SDO.SHPG_AGNT_NBR AND
                    SDI.DO_NBR = SDO.DO_NBR AND
                    SDI.DO_ISS_DT = SDO.DO_ISS_DT AND
                    EXISTS
                    (
                    SELECT 1 FROM DCLTN_GATE_TRANS DGT1 WHERE
                    DGT1.CLRNC_DT =d.CLRNC_DT AND
                    (
                    (
                    DGT1.PORT_CD = dcltn.PORT_CD AND
                    DGT1.DCLTN_ISN =dcltn.DCLTN_ISN and
                    DGT1.DGT_TYPE =1
                    )
                    OR
                    (
                    DGT1.PORT_CD = SDO.PORT_CD AND
                    DGT1.DCLTN_ISN =SDO.DCLTN_ISN AND
                    DGT1.SEA_SHPG_AGNT_NBR =SDO.SHPG_AGNT_NBR AND
                    DGT1.SEA_DLVY_NBR = SDO.DO_NBR AND
                    DGT1.SEA_DLVY_DT = SDO.DO_ISS_DT AND
                    DGT1.DGT_TYPE = 2
                    )
                    OR
                    (
                    DGT1.PORT_CD = SDO.PORT_CD AND
                    DGT1.DCLTN_ISN = SDO.DCLTN_ISN AND
                    DGT1.SEA_SHPG_AGNT_NBR = SDO.SHPG_AGNT_NBR AND
                    DGT1.SEA_DLVY_NBR = SDO.DO_NBR AND
                    DGT1.SEA_DLVY_DT = SDO.DO_ISS_DT AND
                    DGT1.DGT_TYPE = 3 AND
                    DGT1.SEA_ITEM_SEQ = SDI.PRCSD_ITEM_SEQ
                    )
                    )
                    )
                    GROUP BY SDI.MFST_PORT_CD,SDI.MFST_TYPE , SDI.MFST_DT , SDI.MFST_NBR , SDI.BL_SEQ
                    )
                    GROUP BY CLRNC_DT2
                   );
            -- Q_7 (CS_55)
            SELECT SUM (SUM_ISN55) INTO v_cars FROM (
                    SELECT
                    CLRNC_DT2 CLRNC_DT55,
                    SUM(CAR_QTY) SUM_ISN55
                    FROM
                    (
                    SELECT
                    MIN(DGT.CLRNC_DT) CLRNC_DT2,
                    L_VBI.ACTL_QTY CAR_QTY,
                    L_VBI.PORT_CD, L_VBI.MFST_TYPE, L_VBI.MFST_NBR, L_VBI.MFST_DT, L_VBI.BL_SEQ, L_VBI.ITEM_SEQ
                    FROM
                    SEA_DLVY_ORDERS SDO,
                    VSSL_BL_ITEMS L_VBI,
                    SEA_DLVY_ITEMS SDI,
                    DECLARATIONS DCLTN,
                    DCLTN_GATE_TRANS DGT,
                    SEA_GOODS_TYPES SGT
                    WHERE
                    DGT.PORT_CD=v_p_curr_port_cd AND
                    DCLTN.PORT_CD =DGT.PORT_CD AND
                    DCLTN.DCLTN_ISN=DGT.DCLTN_ISN AND
                    SDO.PORT_CD = DCLTN.PORT_CD AND
                    SDO.DCLTN_ISN = DCLTN.DCLTN_ISN AND
                    SDI.PORT_CD = SDO.PORT_CD AND
                    SDI.SHPG_AGNT_NBR = SDO.SHPG_AGNT_NBR AND
                    SDI.DO_NBR = SDO.DO_NBR AND
                    SDI.DO_ISS_DT = SDO.DO_ISS_DT AND
                    ( SGT.MARK_REQ=1 AND
                    L_VBI.GDS_TYPE_CD =SGT.GDS_TYPE_CD
                    )AND
                    L_VBI.PORT_CD = SDI.MFST_PORT_CD AND
                    L_VBI.MFST_TYPE = SDI.MFST_TYPE AND
                    L_VBI.MFST_NBR = SDI.MFST_NBR AND
                    L_VBI.MFST_DT = SDI.MFST_DT AND
                    L_VBI.BL_SEQ = SDI.BL_SEQ AND
                    L_VBI.ITEM_SEQ = SDI.ITEM_SEQ AND
                    EXISTS
                    (
                    SELECT 1 FROM DCLTN_GATE_TRANS DGT1 WHERE
                    DGT1.CLRNC_DT =d.CLRNC_DT AND
                    (
                    (DGT1.DGT_TYPE =1 AND
                    DGT1.PORT_CD = dcltn.PORT_CD AND
                    DGT1.DCLTN_ISN =dcltn.DCLTN_ISN
                    )
                    OR
                    (
                    DGT1.PORT_CD = SDO.PORT_CD AND
                    DGT1.DCLTN_ISN =SDO.DCLTN_ISN AND
                    DGT1.SEA_SHPG_AGNT_NBR =SDO.SHPG_AGNT_NBR AND
                    DGT1.SEA_DLVY_NBR = SDO.DO_NBR AND
                    DGT1.SEA_DLVY_DT = SDO.DO_ISS_DT AND
                    DGT1.DGT_TYPE = 2
                    )
                    OR
                    (
                    DGT1.PORT_CD = SDO.PORT_CD AND
                    DGT1.DCLTN_ISN = SDO.DCLTN_ISN AND
                    DGT1.SEA_SHPG_AGNT_NBR = SDO.SHPG_AGNT_NBR AND
                    DGT1.SEA_DLVY_NBR = SDO.DO_NBR AND
                    DGT1.SEA_DLVY_DT = SDO.DO_ISS_DT AND
                    DGT1.DGT_TYPE =3 AND
                    DGT1.SEA_ITEM_SEQ = SDI.PRCSD_ITEM_SEQ
                    )
                    )
                    )
                    GROUP BY L_VBI.PORT_CD, L_VBI.MFST_TYPE, L_VBI.MFST_NBR, L_VBI.MFST_DT, L_VBI.BL_SEQ, L_VBI.ITEM_SEQ,L_VBI.ACTL_QTY
                    )
                    GROUP BY CLRNC_DT2
                   );
            -- Q_8 + CF_1Formula (SUM_ISN44 / SUM_ISN66), the same four sums
            SELECT SUM (DLVRD_WT), SUM (DLVRD_QTY) INTO v_wt1, v_qty1
              FROM SEA_DLVY_ITEMS SDI, SEA_DLVY_ORDERS SDO, DECLARATIONS DCLTN, DCLTN_GATE_TRANS DGT
             WHERE DGT.PORT_CD = v_p_curr_port_cd AND DGT.DGT_TYPE = 1
               AND DCLTN.DCLTN_TYPE_CD IN (1, 2) AND DCLTN.DCLTN_STA_CD = 9
               AND DCLTN.PORT_CD = DGT.PORT_CD AND DCLTN.DCLTN_ISN = DGT.DCLTN_ISN
               AND DGT.CLRNC_DT = d.CLRNC_DT
               AND SDI.PORT_CD = SDO.PORT_CD AND SDI.SHPG_AGNT_NBR = SDO.SHPG_AGNT_NBR
               AND SDI.DO_NBR = SDO.DO_NBR AND SDI.DO_ISS_DT = SDO.DO_ISS_DT
               AND SDO.PORT_CD = DCLTN.PORT_CD AND SDO.DCLTN_ISN = DCLTN.DCLTN_ISN
               AND (SDO.PORT_CD, SDO.SHPG_AGNT_NBR, SDO.DO_NBR, SDO.DO_ISS_DT) NOT IN
                   (SELECT T.PORT_CD, T.SEA_SHPG_AGNT_NBR, T.SEA_DLVY_NBR, T.SEA_DLVY_DT
                      FROM DCLTN_GATE_TRANS T
                     WHERE T.DGT_TYPE = 2 AND T.PORT_CD = DCLTN.PORT_CD AND T.DCLTN_ISN = DCLTN.DCLTN_ISN);
            SELECT SUM (T3.CLRD_WT), SUM (T3.CLRD_QTY) INTO v_wt2, v_qty2
              FROM DCLTN_GATE_TRANS T3
             WHERE T3.DGT_TYPE IN (3, 5, 6)
               AND (T3.PORT_CD, T3.DCLTN_ISN) IN
                   (SELECT T2.PORT_CD, T2.DCLTN_ISN
                      FROM DCLTN_GATE_TRANS T2, DECLARATIONS D2
                     WHERE T2.PORT_CD = v_p_curr_port_cd AND T2.DGT_TYPE = 1
                       AND D2.DCLTN_TYPE_CD IN (1, 2) AND D2.DCLTN_STA_CD = 9
                       AND D2.PORT_CD = T2.PORT_CD AND D2.DCLTN_ISN = T2.DCLTN_ISN
                       AND T2.CLRNC_DT = d.CLRNC_DT);
            SELECT SUM (DECODE (DGT.DGT_TYPE, 2, DLVRD_WT, 0) - NVL (DGT.CLRD_WT, 0)),
                   SUM (DECODE (DGT.DGT_TYPE, 2, DLVRD_QTY, 0) - NVL (DGT.CLRD_QTY, 0))
              INTO v_wt3, v_qty3
              FROM SEA_DLVY_ITEMS SDI, DECLARATIONS DCLTN, DCLTN_GATE_TRANS DGT
             WHERE DGT.PORT_CD = v_p_curr_port_cd AND DGT.DGT_TYPE IN (2, 3, 5, 6)
               AND DCLTN.DCLTN_TYPE_CD IN (1, 2) AND DCLTN.DCLTN_STA_CD = 9
               AND DCLTN.PORT_CD = DGT.PORT_CD AND DCLTN.DCLTN_ISN = DGT.DCLTN_ISN
               AND SDI.PORT_CD = DGT.PORT_CD AND SDI.SHPG_AGNT_NBR = DGT.SEA_SHPG_AGNT_NBR
               AND SDI.DO_NBR = DGT.SEA_DLVY_NBR AND SDI.DO_ISS_DT = DGT.SEA_DLVY_DT
               AND (SDI.PRCSD_ITEM_SEQ = DGT.SEA_ITEM_SEQ OR DGT.SEA_ITEM_SEQ IS NULL)
               AND (DGT.PORT_CD, DGT.SEA_SHPG_AGNT_NBR, DGT.SEA_DLVY_NBR, DGT.SEA_DLVY_DT) IN
                   (SELECT T.PORT_CD, T.SEA_SHPG_AGNT_NBR, T.SEA_DLVY_NBR, T.SEA_DLVY_DT
                      FROM DCLTN_GATE_TRANS T, DECLARATIONS D
                     WHERE T.PORT_CD = v_p_curr_port_cd AND T.DGT_TYPE = 2
                       AND D.DCLTN_TYPE_CD IN (1, 2) AND D.DCLTN_STA_CD = 9
                       AND D.PORT_CD = T.PORT_CD AND D.DCLTN_ISN = T.DCLTN_ISN
                       AND T.CLRNC_DT = d.CLRNC_DT);
            SELECT SUM (DGT.CLRD_WT), SUM (DGT.CLRD_QTY) INTO v_wt4, v_qty4
              FROM DECLARATIONS DCLTN, DCLTN_GATE_TRANS DGT
             WHERE DGT.PORT_CD = v_p_curr_port_cd AND DGT.DGT_TYPE IN (3, 5, 6)
               AND DCLTN.DCLTN_TYPE_CD IN (1, 2) AND DCLTN.DCLTN_STA_CD = 9
               AND DCLTN.PORT_CD = DGT.PORT_CD AND DCLTN.DCLTN_ISN = DGT.DCLTN_ISN
               AND DGT.CLRNC_DT = d.CLRNC_DT;
            v_weight   := ROUND ((v_wt1 - v_wt2 + v_wt3 + v_wt4) / 1000, 3);   -- SUM_ISN66 (spec D6)
            v_packages := v_qty1 - v_qty2 + v_qty3 + v_qty4;                  -- SUM_ISN44
            -- CS_11..CS_66 valueIfNull 0
            v_cntnrs := NVL (v_cntnrs, 0); v_teu := NVL (v_teu, 0); v_bls := NVL (v_bls, 0); v_cars := NVL (v_cars, 0);
            v_packages := NVL (v_packages, 0); v_weight := NVL (v_weight, 0);
            v_tot_cntnrs := v_tot_cntnrs + v_cntnrs; v_tot_teu := v_tot_teu + v_teu; v_tot_bls := v_tot_bls + v_bls;
            v_tot_packages := v_tot_packages + v_packages; v_tot_cars := v_tot_cars + v_cars;
            v_tot_weight := v_tot_weight + v_weight;
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (TO_CHAR (d.CLRNC_DT, 'MI-MM-YYYY')));
            FOR i IN 1 .. v_type_ids.COUNT LOOP
                IF v_cell.EXISTS (v_type_ids (i)) THEN
                    v_type_total (v_type_ids (i)) := v_type_total (v_type_ids (i)) + NVL (v_cell (v_type_ids (i)), 0);
                    dbms_lob.append (retVal, HTML_CELL (v_cell (v_type_ids (i))));
                ELSE
                    dbms_lob.append (retVal, HTML_CELL (NULL));
                END IF;
            END LOOP;
            dbms_lob.append (retVal, HTML_CELL (v_cntnrs) || HTML_CELL (v_teu) || HTML_CELL (v_bls)
                                     || HTML_CELL (v_packages) || HTML_CELL (v_cars) || HTML_CELL (v_weight) || '</tr>');
        END LOOP;
        -- المجموع: CS_SUM_ISN per type + CS_1..CS_6
        dbms_lob.append (retVal, '<tr style="font-weight:bold;"><td>الـمـجـمـــــوع</td>');
        FOR i IN 1 .. v_type_ids.COUNT LOOP
            dbms_lob.append (retVal, HTML_CELL (v_type_total (v_type_ids (i))));
        END LOOP;
        dbms_lob.append (retVal, HTML_CELL (v_tot_cntnrs) || HTML_CELL (v_tot_teu) || HTML_CELL (v_tot_bls)
                                 || HTML_CELL (v_tot_packages) || HTML_CELL (v_tot_cars) || HTML_CELL (v_tot_weight)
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
    END ARD_SPSS8802;
END SPSS8802_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8802_ARD FOR LIB_APX_USR.SPSS8802_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8802_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8802_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8802_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8802_ARD TO CUSTOMS;
