-- =============================================================================
-- Package body: SPSS8805_ARD   (matches SPSS8805_ARD_spec.sql)   Version: 001
-- Layout of SPSS8805.rdf (main section, right to left):
--   margin : port name (V_PORT_NAME_SEC1), title MODULE_NAME + CF_date + CF_GRP_NAME, footer رقم التقرير / التاريخ هـ / م + page
--   G_CLRNC_DT5: التاريخ | الوارد حاويات (عدد البيانات / عدد / عدد الحاويات النمطية / الوزن) | الوارد بدون حاويات (عدد / الكمية / الوزن) | الوارد سيارات (عدد / الكمية / الوزن) | الوارد مواشي (عدد / الكمية / الوزن) | المجموع (عدد البيانات / الوزن); الـمـجـمـــــوع CS_*
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8805_ARD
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

    FUNCTION ARD_SPSS8805 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB
    IS
        retVal                 CLOB;
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_start_dt             DATE := TO_DATE (P_PARAMETER2, 'YYYY-MM-MI');
        v_end_dt               DATE := TO_DATE (P_PARAMETER3, 'YYYY-MM-MI');
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER4;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER5;
        v_p_group_id           VARCHAR2 (100) := TRIM (P_PARAMETER6);   -- text, never TO_NUMBER (LOV value)
        v_end_last             DATE := TO_DATE (P_PARAMETER3, 'YYYY-MM-MI') + 1 - 1 / 86400;   -- spec D5
        v_port_name            VARCHAR2 (100);   -- PORT_NAME / V_PORT_NAME_SEC1
        v_title                VARCHAR2 (250);   -- CF_date
        v_grp_name             VARCHAR2 (200);   -- CF_GRP_NAME
        v_c_dcltns NUMBER; v_c_cntnrs NUMBER; v_c_teu NUMBER; v_c_wt NUMBER;   -- Q_IMP_CNTNRS + CF_TYPICAL_CNTNR_CNT
        v_w_dcltns NUMBER; v_w_qty NUMBER; v_w_wt NUMBER;                        -- Q_IMP_WOUT_CNTNRS
        v_r_dcltns NUMBER; v_r_qty NUMBER; v_r_wt NUMBER;                        -- Q_IMP_CARS
        v_l_dcltns NUMBER; v_l_qty NUMBER; v_l_wt NUMBER;                        -- Q_IMP_LIVESTOCK
        v_day_dcltns NUMBER; v_day_wt NUMBER;   -- CF_DCLTN_COUNT_PER_DAY / CF_WT_ALL_PER_DAY
        s_c_dcltns NUMBER := 0; s_c_cntnrs NUMBER := 0; s_c_teu NUMBER := 0; s_c_wt NUMBER := 0;   -- CS_13 CS_12 CS_10 CS_11
        s_w_dcltns NUMBER := 0; s_w_qty NUMBER := 0; s_w_wt NUMBER := 0;   -- CS_7 CS_8 CS_9
        s_r_dcltns NUMBER := 0; s_r_qty NUMBER := 0; s_r_wt NUMBER := 0;   -- CS_4 CS_5 CS_6
        s_l_dcltns NUMBER := 0; s_l_qty NUMBER := 0; s_l_wt NUMBER := 0;   -- CS_1 CS_2 CS_3
        s_day_dcltns NUMBER := 0; s_day_wt NUMBER := 0;   -- CS_CF_DCLTN_COUNT_PER_DAY / CS_SUM_WT
    BEGIN
        DBMS_LOB.createtemporary (retVal, TRUE);

        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        IF v_start_dt <> v_end_dt THEN   -- CF_dateFormula
            v_title := ' خلال الفترة من : ' || TO_CHAR (v_start_dt, 'MI-MM-RRRR') || ' إلى: ' || TO_CHAR (v_end_dt, 'MI-MM-RRRR');
        ELSE
            v_title := ' بتاريخ ' || TO_CHAR (v_start_dt, 'MI-MM-RRRR');
        END IF;
        IF v_p_group_id IS NOT NULL THEN   -- CF_GRP_NAMEFormula
            BEGIN
                SELECT GRP_NAME INTO v_grp_name FROM DCLTN_GRPS
                 WHERE PORT_CD = v_p_curr_port_cd AND GRP_ID = v_p_group_id;
                v_title := v_title || ' - ' || v_grp_name;
            EXCEPTION
                WHEN NO_DATA_FOUND THEN
                    NULL;
            END;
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

        dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th rowspan="2">التاريخ</th>'
                                 || '<th colspan="4">الوارد حاويات</th><th colspan="3">الوارد بدون حاويات</th>'
                                 || '<th colspan="3">الوارد سيارات</th><th colspan="3">الوارد مواشي</th>'
                                 || '<th colspan="2">المجموع</th></tr><tr>'
                                 || '<th>عدد البيانات</th><th>عدد</th><th>عدد الحاويات النمطية</th><th>الوزن</th>'
                                 || '<th>عدد</th><th>الكمية</th><th>الوزن</th>'
                                 || '<th>عدد</th><th>الكمية</th><th>الوزن</th>'
                                 || '<th>عدد</th><th>الكمية</th><th>الوزن</th>'
                                 || '<th>عدد البيانات</th><th>الوزن</th></tr></thead><tbody>');
        -- G_CLRNC_DT5 = Q_CLRNCE_DT
        FOR d IN (SELECT DISTINCT DCLTN.CLRNC_DT CLRNC_DT0
                    FROM DECLARATIONS DCLTN
                   WHERE DCLTN.PORT_CD = v_p_curr_port_cd
                     AND DCLTN.CLRNC_DT BETWEEN v_start_dt AND v_end_last
                     AND (DCLTN.DCLTN_TYPE_CD IN (1, 2) AND DCLTN.CLRNC_DT IS NOT NULL)
                     AND (DCLTN.GROUP_ID = v_p_group_id OR v_p_group_id IS NULL)
                   ORDER BY DCLTN.CLRNC_DT)
        LOOP
            -- Q_IMP_CNTNRS
            SELECT ROUND (SUM (VC.GOODS_WT) / 1000, 2), COUNT (DISTINCT DCLTN.DCLTN_ISN),
                   COUNT (DISTINCT VC.PORT_CD || '-' || VC.MFST_TYPE || '-' || VC.MFST_NBR || '-'
                                   || TO_CHAR (VC.MFST_DT, 'RRRR-MM-MI') || '-' || VC.CNTNR_SEQ)
              INTO v_c_wt, v_c_dcltns, v_c_cntnrs
              FROM SEA_DLVY_ORDERS SDO, SEA_DLVY_ITEMS SDI, VSSL_BL_ITEMS L_VBI, DECLARATIONS DCLTN, VSSL_CNTNRS VC
             WHERE DCLTN.PORT_CD = v_p_curr_port_cd AND DCLTN.CLRNC_DT = d.CLRNC_DT0
                   AND (DCLTN.DCLTN_TYPE_CD IN (1, 2) AND DCLTN.CLRNC_DT IS NOT NULL)
               AND (DCLTN.GROUP_ID = v_p_group_id OR v_p_group_id IS NULL)
               AND SDO.PORT_CD = DCLTN.PORT_CD AND SDO.DCLTN_ISN = DCLTN.DCLTN_ISN
                   AND SDI.PORT_CD = SDO.PORT_CD AND SDI.SHPG_AGNT_NBR = SDO.SHPG_AGNT_NBR
                   AND SDI.DO_NBR = SDO.DO_NBR AND SDI.DO_ISS_DT = SDO.DO_ISS_DT
                   AND L_VBI.PORT_CD = SDI.MFST_PORT_CD AND L_VBI.MFST_TYPE = SDI.MFST_TYPE
                   AND L_VBI.MFST_DT = SDI.MFST_DT AND L_VBI.MFST_NBR = SDI.MFST_NBR
                   AND L_VBI.BL_SEQ = SDI.BL_SEQ AND L_VBI.ITEM_SEQ = SDI.ITEM_SEQ
               AND L_VBI.CNTNR_SEQ IS NOT NULL
               AND VC.PORT_CD = L_VBI.PORT_CD AND VC.MFST_TYPE = L_VBI.MFST_TYPE AND VC.MFST_NBR = L_VBI.MFST_NBR
                   AND VC.MFST_DT = L_VBI.MFST_DT AND VC.CNTNR_SEQ = L_VBI.CNTNR_SEQ;
            -- CF_TYPICAL_CNTNR_CNT (20 ft = 1, else 2; no group filter in the RDF - spec D3)
            SELECT SUM (DECODED) INTO v_c_teu FROM (
                SELECT DISTINCT L_VBI.PORT_CD, L_VBI.MFST_TYPE, L_VBI.MFST_NBR, L_VBI.MFST_DT, L_VBI.CNTNR_SEQ,
                       DECODE (CT.TYPE_SIZE, 20, 1, 2) DECODED
                  FROM SEA_DLVY_ORDERS SDO, SEA_DLVY_ITEMS SDI, VSSL_BL_ITEMS L_VBI, DECLARATIONS DCLTN, VSSL_CNTNRS VC, CNTNR_TYPES CT
                 WHERE DCLTN.PORT_CD = v_p_curr_port_cd AND DCLTN.CLRNC_DT = d.CLRNC_DT0
                   AND (DCLTN.DCLTN_TYPE_CD IN (1, 2) AND DCLTN.CLRNC_DT IS NOT NULL)
                   AND SDO.PORT_CD = DCLTN.PORT_CD AND SDO.DCLTN_ISN = DCLTN.DCLTN_ISN
                   AND SDI.PORT_CD = SDO.PORT_CD AND SDI.SHPG_AGNT_NBR = SDO.SHPG_AGNT_NBR
                   AND SDI.DO_NBR = SDO.DO_NBR AND SDI.DO_ISS_DT = SDO.DO_ISS_DT
                   AND L_VBI.PORT_CD = SDI.MFST_PORT_CD AND L_VBI.MFST_TYPE = SDI.MFST_TYPE
                   AND L_VBI.MFST_DT = SDI.MFST_DT AND L_VBI.MFST_NBR = SDI.MFST_NBR
                   AND L_VBI.BL_SEQ = SDI.BL_SEQ AND L_VBI.ITEM_SEQ = SDI.ITEM_SEQ
                   AND L_VBI.CNTNR_SEQ IS NOT NULL
                   AND VC.PORT_CD = L_VBI.PORT_CD AND VC.MFST_TYPE = L_VBI.MFST_TYPE AND VC.MFST_NBR = L_VBI.MFST_NBR
                   AND VC.MFST_DT = L_VBI.MFST_DT AND VC.CNTNR_SEQ = L_VBI.CNTNR_SEQ
                   AND CT.CNTNR_TYPE_CD = VC.CNTNR_TYPE_CD);
            -- Q_IMP_WOUT_CNTNRS (goods types MARK_REQ <> 1)
            SELECT COUNT (DISTINCT DCLTN.DCLTN_ISN), SUM (SDI.DLVRD_QTY), ROUND (SUM (SDI.DLVRD_WT) / 1000, 2)
              INTO v_w_dcltns, v_w_qty, v_w_wt
              FROM SEA_DLVY_ORDERS SDO, SEA_DLVY_ITEMS SDI, VSSL_BL_ITEMS L_VBI, DECLARATIONS DCLTN, SEA_GOODS_TYPES SGT
             WHERE DCLTN.PORT_CD = v_p_curr_port_cd AND DCLTN.CLRNC_DT = d.CLRNC_DT0
                   AND (DCLTN.DCLTN_TYPE_CD IN (1, 2) AND DCLTN.CLRNC_DT IS NOT NULL)
               AND (DCLTN.GROUP_ID = v_p_group_id OR v_p_group_id IS NULL)
               AND SDO.PORT_CD = DCLTN.PORT_CD AND SDO.DCLTN_ISN = DCLTN.DCLTN_ISN
                   AND SDI.PORT_CD = SDO.PORT_CD AND SDI.SHPG_AGNT_NBR = SDO.SHPG_AGNT_NBR
                   AND SDI.DO_NBR = SDO.DO_NBR AND SDI.DO_ISS_DT = SDO.DO_ISS_DT
                   AND L_VBI.PORT_CD = SDI.MFST_PORT_CD AND L_VBI.MFST_TYPE = SDI.MFST_TYPE
                   AND L_VBI.MFST_DT = SDI.MFST_DT AND L_VBI.MFST_NBR = SDI.MFST_NBR
                   AND L_VBI.BL_SEQ = SDI.BL_SEQ AND L_VBI.ITEM_SEQ = SDI.ITEM_SEQ
               AND L_VBI.CNTNR_SEQ IS NULL
               AND SGT.MARK_REQ <> 1 AND L_VBI.GDS_TYPE_CD = SGT.GDS_TYPE_CD;
            -- Q_IMP_CARS (goods types MARK_REQ = 1)
            SELECT COUNT (DISTINCT DCLTN.DCLTN_ISN), SUM (SDI.DLVRD_QTY), ROUND (SUM (SDI.DLVRD_WT) / 1000, 2)
              INTO v_r_dcltns, v_r_qty, v_r_wt
              FROM SEA_DLVY_ORDERS SDO, SEA_DLVY_ITEMS SDI, VSSL_BL_ITEMS L_VBI, DECLARATIONS DCLTN, SEA_GOODS_TYPES SGT
             WHERE DCLTN.PORT_CD = v_p_curr_port_cd AND DCLTN.CLRNC_DT = d.CLRNC_DT0
                   AND (DCLTN.DCLTN_TYPE_CD IN (1, 2) AND DCLTN.CLRNC_DT IS NOT NULL)
               AND (DCLTN.GROUP_ID = v_p_group_id OR v_p_group_id IS NULL)
               AND SDO.PORT_CD = DCLTN.PORT_CD AND SDO.DCLTN_ISN = DCLTN.DCLTN_ISN
                   AND SDI.PORT_CD = SDO.PORT_CD AND SDI.SHPG_AGNT_NBR = SDO.SHPG_AGNT_NBR
                   AND SDI.DO_NBR = SDO.DO_NBR AND SDI.DO_ISS_DT = SDO.DO_ISS_DT
                   AND L_VBI.PORT_CD = SDI.MFST_PORT_CD AND L_VBI.MFST_TYPE = SDI.MFST_TYPE
                   AND L_VBI.MFST_DT = SDI.MFST_DT AND L_VBI.MFST_NBR = SDI.MFST_NBR
                   AND L_VBI.BL_SEQ = SDI.BL_SEQ AND L_VBI.ITEM_SEQ = SDI.ITEM_SEQ
               AND L_VBI.CNTNR_SEQ IS NULL
               AND SGT.MARK_REQ = 1 AND L_VBI.GDS_TYPE_CD = SGT.GDS_TYPE_CD;
            -- Q_IMP_LIVESTOCK (tariff chapter 01)
            SELECT SUM (DI.NET_WT) / 1000, SUM (DI.INV_QTY), COUNT (DISTINCT DI.DCLTN_ISN)
              INTO v_l_wt, v_l_qty, v_l_dcltns
              FROM DECLARATIONS DCLTN, DCLTN_ITEMS DI
             WHERE DCLTN.PORT_CD = v_p_curr_port_cd AND DCLTN.CLRNC_DT = d.CLRNC_DT0
                   AND (DCLTN.DCLTN_TYPE_CD IN (1, 2) AND DCLTN.CLRNC_DT IS NOT NULL)
               AND (DCLTN.GROUP_ID = v_p_group_id OR v_p_group_id IS NULL)
               AND DCLTN.PORT_CD = DI.PORT_CD AND DCLTN.DCLTN_ISN = DI.DCLTN_ISN
               AND SUBSTR (DI.FINAL_TARIFF_CD, 1, 2) = '01';
            v_c_dcltns := NVL (v_c_dcltns, 0); v_c_cntnrs := NVL (v_c_cntnrs, 0); v_c_teu := NVL (v_c_teu, 0);
            v_c_wt := NVL (v_c_wt, 0); v_r_dcltns := NVL (v_r_dcltns, 0); v_r_qty := NVL (v_r_qty, 0);
            v_r_wt := NVL (v_r_wt, 0); v_l_dcltns := NVL (v_l_dcltns, 0); v_l_qty := NVL (v_l_qty, 0);
            v_l_wt := NVL (v_l_wt, 0);
            -- CF_WODCLTN_LS / CF_QTY_WCNTNR_LS / CF_WT_WCNTNR_LS: without containers minus livestock, never < 0
            v_w_dcltns := GREATEST (NVL (v_w_dcltns, 0) - v_l_dcltns, 0);
            v_w_qty := GREATEST (NVL (v_w_qty, 0) - v_l_qty, 0);
            v_w_wt := GREATEST (NVL (v_w_wt, 0) - v_l_wt, 0);
            -- CF_DCLTN_COUNT_PER_DAY / CF_WT_ALL_PER_DAY
            v_day_dcltns := v_l_dcltns + v_r_dcltns + v_w_dcltns + v_c_dcltns;
            v_day_wt := v_l_wt + v_r_wt + v_w_wt + v_c_wt;
            s_c_dcltns := s_c_dcltns + v_c_dcltns; s_c_cntnrs := s_c_cntnrs + v_c_cntnrs; s_c_teu := s_c_teu + v_c_teu;
            s_c_wt := s_c_wt + v_c_wt; s_w_dcltns := s_w_dcltns + v_w_dcltns; s_w_qty := s_w_qty + v_w_qty;
            s_w_wt := s_w_wt + v_w_wt; s_r_dcltns := s_r_dcltns + v_r_dcltns; s_r_qty := s_r_qty + v_r_qty;
            s_r_wt := s_r_wt + v_r_wt; s_l_dcltns := s_l_dcltns + v_l_dcltns; s_l_qty := s_l_qty + v_l_qty;
            s_l_wt := s_l_wt + v_l_wt; s_day_dcltns := s_day_dcltns + v_day_dcltns; s_day_wt := s_day_wt + v_day_wt;
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (TO_CHAR (d.CLRNC_DT0, 'MI-MM-RRRR'))
                                     || HTML_CELL (v_c_dcltns) || HTML_CELL (v_c_cntnrs) || HTML_CELL (v_c_teu)
                                     || HTML_CELL (TO_CHAR (v_c_wt, 'FM99999999999990D00'))
                                     || HTML_CELL (v_w_dcltns) || HTML_CELL (v_w_qty)
                                     || HTML_CELL (TO_CHAR (v_w_wt, 'FM99999999999990D00'))
                                     || HTML_CELL (v_r_dcltns) || HTML_CELL (v_r_qty)
                                     || HTML_CELL (TO_CHAR (v_r_wt, 'FM99999999999990D00'))
                                     || HTML_CELL (v_l_dcltns) || HTML_CELL (v_l_qty)
                                     || HTML_CELL (TO_CHAR (v_l_wt, 'FM99999999999990D00'))
                                     || HTML_CELL (v_day_dcltns)
                                     || HTML_CELL (TO_CHAR (v_day_wt, 'FM99999999999990D00')) || '</tr>');
        END LOOP;
        -- الـمـجـمـــــوع: CS_13 CS_12 CS_10 CS_11 | CS_7 CS_8 CS_9 | CS_4 CS_5 CS_6 | CS_1 CS_2 CS_3 | CS_CF_DCLTN_COUNT_PER_DAY CS_SUM_WT
        dbms_lob.append (retVal, '<tr style="font-weight:bold;"><td>الـمـجـمـــــوع</td>'
                                 || HTML_CELL (s_c_dcltns) || HTML_CELL (s_c_cntnrs) || HTML_CELL (s_c_teu)
                                 || HTML_CELL (TO_CHAR (s_c_wt, 'FM99999999999990D00'))
                                 || HTML_CELL (s_w_dcltns) || HTML_CELL (s_w_qty)
                                 || HTML_CELL (TO_CHAR (s_w_wt, 'FM99999999999990D00'))
                                 || HTML_CELL (s_r_dcltns) || HTML_CELL (s_r_qty)
                                 || HTML_CELL (TO_CHAR (s_r_wt, 'FM99999999999990D00'))
                                 || HTML_CELL (s_l_dcltns) || HTML_CELL (s_l_qty)
                                 || HTML_CELL (TO_CHAR (s_l_wt, 'FM99999999999990D00'))
                                 || HTML_CELL (s_day_dcltns)
                                 || HTML_CELL (TO_CHAR (s_day_wt, 'FM99999999999990D00'))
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
    END ARD_SPSS8805;
END SPSS8805_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8805_ARD FOR LIB_APX_USR.SPSS8805_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8805_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8805_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8805_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8805_ARD TO CUSTOMS;
