-- =============================================================================
-- Package body: SPSS8809_ARD   (matches SPSS8809_ARD_spec.sql)   Version: 001
-- Layout of spss8809.rdf (Landscape, right to left):
--   margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name (V_PORT_NAME_SEC1), الرقم /
--            التاريخ / الموافق, title MODULE_NAME (= P_MODULE_NAME) + CF_date, footer report number + dates +
--            page - here the IMPR ARD margin (logo in the middle, as IMPR2110_ARD)
--   M_3 headings: التاريخ | الوارد حاويات (عدد البيانات, عدد الحاويات, عدد الحاويات النمطية, الوزن بالطن) |
--            الوارد بدون حاويات (عدد البيانات, عدد الطرود, الوزن بالطن) | الوارد سيارات (عدد البيانات, الكمية,
--            الوزن بالطن) | الوارد مواشي (عدد البيانات, الكمية, الوزن بالطن) | المجموع (عدد البيانات, الوزن بالطن)
--   R_1 (G_CLRNC_DT5, one line per day, ascending): F_CLRNC_DT (CF_ACTV_DT_H MI-MM-RRRR), F_2..F_5, F_6 / F_28
--            / F_29, F_9..F_11, F_12..F_14, F_7 / F_30; masks NNNNNNNNNNN0D00 on F_11 / F_28 (99999999990.00)
--   M_1 (once): الـمـجـمـــــوع + the report summaries CS_13, CS_12, CS_10, CS_11, CS_7, CS_8, CS_9, CS_4, CS_5,
--            CS_6, CS_1, CS_2, CS_3, CS_CF_DCLTN_COUNT_PER_DAY, CS_SUM_WT (masks on F_20 / F_24)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8809_ARD
AS

    c_two_decimals CONSTANT VARCHAR2 (20) := 'FM99999999990.00';   -- RDF mask NNNNNNNNNNN0D00

    -- رقم كنص زي عرض الـ RDF (من غير mask: الرقم كما هو بصفر قبل العلامة العشرية)
    FUNCTION NUMBER_TEXT (P_VALUE NUMBER, P_MASK VARCHAR2 DEFAULT NULL) RETURN VARCHAR2 IS
    BEGIN
        IF P_MASK IS NOT NULL THEN
            RETURN TO_CHAR (P_VALUE, P_MASK);
        END IF;
        RETURN RTRIM (TO_CHAR (P_VALUE, 'FM99999999999999990.99999999'), '.');
    END NUMBER_TEXT;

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

    -- CF_ACTV_DT_HFormula من الـ RDF: تاريخ اليوم هجري (HIJDATE.TO_HIJRI -> HIJDATE_DB.TO_HIJRI)
    FUNCTION CF_ACTV_DT_HFormula (ACTVY_DATE_G DATE) RETURN DATE IS
    HDATE DATE;
    begin
    	HDATE := HIJDATE_DB.TO_HIJRI (ACTVY_DATE_G);
      RETURN(HDATE);
    end;

    -- CF_TYPICAL_CNTNR_CNTFormula من الـ RDF: الحاويات النمطية لليوم (20 قدم = 1، غير كده = 2)؛
    -- الـ binds :p_curr_port_cd / :actvy_date_g بقت parameters
    FUNCTION CF_TYPICAL_CNTNR_CNTFormula (P_CURR_PORT_CD VARCHAR2, ACTVY_DATE_G DATE) RETURN NUMBER IS
    	V_RET  NUMBER;
    begin
    SELECT SUM (decoded) sum_isn1
      INTO v_ret
    FROM   (SELECT DISTINCT l_vbi.port_cd, l_vbi.mfst_type, l_vbi.mfst_nbr,
                            l_vbi.mfst_dt, l_vbi.cntnr_seq,
                            DECODE (ct.type_size, 20, 1, 2) decoded
                       FROM sea_dlvy_orders sdo,
                            vssl_bl_items l_vbi,
                            vssl_cntnrs vc,
                            cntnr_types ct,
                            sea_dlvy_items sdi,
                            declarations dcltn,
                            activity_transactions at1
            WHERE           at1.port_cd = CF_TYPICAL_CNTNR_CNTFormula.P_CURR_PORT_CD
                        AND at1.actvy_date between CF_TYPICAL_CNTNR_CNTFormula.ACTVY_DATE_G
                            and TO_DATE(TO_CHAR(CF_TYPICAL_CNTNR_CNTFormula.ACTVY_DATE_G,'DD-MM-RRRR') || ' 23:59:59', 'DD-MM-RRRR HH24:MI:SS')
                        AND at1.sysobj_id = 21
                        AND at1.subj_code = 1
                        AND at1.actvy_type IN (17,92)
                        AND SUBSTR (at1.actvy_sub_id, 0, 2) = dcltn.port_cd
                        AND SUBSTR (at1.actvy_sub_id, 4) = dcltn.dcltn_isn
                        AND sdo.port_cd = dcltn.port_cd
                        AND sdo.dcltn_isn = dcltn.dcltn_isn
                        AND sdi.port_cd = sdo.port_cd
                        AND sdi.shpg_agnt_nbr = sdo.shpg_agnt_nbr
                        AND sdi.do_nbr = sdo.do_nbr
                        AND sdi.do_iss_dt = sdo.do_iss_dt
                        AND l_vbi.port_cd = sdi.mfst_port_cd
                        AND l_vbi.mfst_type = sdi.mfst_type
                        AND l_vbi.mfst_nbr = sdi.mfst_nbr
                        AND l_vbi.mfst_dt = sdi.mfst_dt
                        AND l_vbi.bl_seq = sdi.bl_seq
                        AND l_vbi.item_seq = sdi.item_seq
                        AND l_vbi.cntnr_seq IS NOT NULL
                        AND vc.port_cd = l_vbi.port_cd
                        AND vc.mfst_type = l_vbi.mfst_type
                        AND vc.mfst_nbr = l_vbi.mfst_nbr
                        AND vc.mfst_dt = l_vbi.mfst_dt
                        AND vc.cntnr_seq = l_vbi.cntnr_seq
                        AND ct.cntnr_type_cd = vc.cntnr_type_cd);
    RETURN(V_RET);
    end;

    -- CF_1Formula من الـ RDF (CF_WODCLTN_LS): بيانات بدون حاويات من غير المواشي، مش أقل من صفر
    FUNCTION CF_1Formula (CS_WCNTR_DCLTN_COUNT NUMBER, CS_LS_DCLTN_COUNT NUMBER) RETURN NUMBER IS
    V_RET NUMBER(20);
    begin
    	V_RET:=CS_WCNTR_DCLTN_COUNT-CS_LS_DCLTN_COUNT;
    	IF V_RET <0 THEN
    		V_RET:=0;
    	END IF;
      return(V_RET);
    end;

    -- CF_1FORMULA0007 من الـ RDF (CF_QTY_WCNTNR_LS)
    FUNCTION CF_1FORMULA0007 (CS_WCNTR_QTY_SUM NUMBER, CS_LS_QTY_SUM NUMBER) RETURN NUMBER IS
    V_RET NUMBER(20);
    begin
    	V_RET:=CS_WCNTR_QTY_SUM-CS_LS_QTY_SUM;
    	IF V_RET <0 THEN
    		V_RET:=0;
    	END IF;
      return(V_RET);
    end;

    -- CF_WT_WCNTNR_LSFormula من الـ RDF (V_RET NUMBER(20): الوزن بيتقرّب لعدد صحيح زي الـ RDF)
    FUNCTION CF_WT_WCNTNR_LSFormula (CS_WCNTR_WT_SUM NUMBER, CS_LS_WT_SUM NUMBER) RETURN NUMBER IS
    V_RET NUMBER(20);
    begin
    	V_RET:=CS_WCNTR_WT_SUM-CS_LS_WT_SUM;
    	IF V_RET <0 THEN
    		V_RET:=0;
    	END IF;
      return(V_RET);
    end;

    -- CF_DCLTN_COUNT_PER_DAYFormula من الـ RDF
    FUNCTION CF_DCLTN_COUNT_PER_DAYFormula (CS_LS_DCLTN_COUNT NUMBER, CS_CAR_DCLTN_COUNT NUMBER,
                                            CF_WODCLTN_LS NUMBER, CS_CNTNR_DCLTN_COUNT NUMBER) RETURN NUMBER IS
    begin
      RETURN(CS_LS_DCLTN_COUNT+CS_CAR_DCLTN_COUNT+CF_WODCLTN_LS+CS_CNTNR_DCLTN_COUNT);
    end;

    -- CF_1FORMULA0008 من الـ RDF (CF_WT_ALL_PER_DAY)
    FUNCTION CF_1FORMULA0008 (CS_LS_WT_SUM NUMBER, CS_CAR_WT_SUM NUMBER, CF_WT_WCNTNR_LS NUMBER,
                              CS_CNTNR_WT_SUM NUMBER) RETURN NUMBER IS
    begin
       RETURN(CS_LS_WT_SUM+CS_CAR_WT_SUM+CF_WT_WCNTNR_LS+CS_CNTNR_WT_SUM);
    end;

    -- CF_dateFormula من الـ RDF: الفترة تحت العنوان (END_DT جاي + 1، فـ END_DT - 1 هو آخر يوم)
    FUNCTION CF_dateFormula (START_DT DATE, END_DT DATE) RETURN VARCHAR2 IS
    S_DT DATE;
    E_DT DATE;
    END_DT2 DATE;
     begin
    	END_DT2 := END_DT -1;
    	S_DT := HIJDATE_DB.TO_HIJRI (START_DT);
    	E_DT := HIJDATE_DB.TO_HIJRI (END_DT2);
      IF START_DT<>END_DT2 THEN
      	return(' خلال الفترة من : '||TO_CHAR(S_DT,'MI-MM-RRRR')||' إلى: '||TO_CHAR(E_DT,'MI-MM-RRRR'));
      ELSE
        RETURN(' بتاريخ '||TO_CHAR(S_DT,'MI-MM-RRRR'));
      END IF;
    end;

    FUNCTION ARD_SPSS8809 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB
    IS
        retVal                 CLOB;
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        -- CHECK_VAL: HIJDATE.TO_greg(:START_DT, S_DT); HIJDATE.TO_greg(:END_DT, E_DT); E_DT := E_DT + 1
        v_start_dt             DATE := HIJDATE_DB.TO_GREG (TO_DATE (P_PARAMETER2, 'YYYY-MM-MI'));
        v_end_dt               DATE := HIJDATE_DB.TO_GREG (TO_DATE (P_PARAMETER3, 'YYYY-MM-MI')) + 1;
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER4;   -- MODULE_NAMEFormula = P_MODULE_NAME في الحالتين
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER5;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        -- summaries of G_CLRNC_DT5 (reset per day, valueIfNull 0)
        v_cs_cntnr_wt_sum      NUMBER;
        v_cs_cntnr_count       NUMBER;
        v_cs_cntnr_dcltn_count NUMBER;
        v_cs_wcntr_dcltn_count NUMBER;
        v_cs_wcntr_qty_sum     NUMBER;
        v_cs_wcntr_wt_sum      NUMBER;
        v_cs_car_dcltn_count   NUMBER;
        v_cs_car_qty_sum       NUMBER;
        v_car_wt_day           NUMBER;
        v_cs_car_wt_sum        NUMBER := 0;   -- reset = report في الـ RDF: مجموع تراكمي (spec D3)
        v_cs_ls_dcltn_count    NUMBER;
        v_cs_ls_qty_sum        NUMBER;
        v_cs_ls_wt_sum         NUMBER;
        -- formula columns of G_CLRNC_DT5
        v_cf_typical_cntnr_cnt NUMBER;
        v_cf_wodcltn_ls        NUMBER;
        v_cf_qty_wcntnr_ls     NUMBER;
        v_cf_wt_wcntnr_ls      NUMBER;
        v_cf_dcltn_count_day   NUMBER;   -- CF_DCLTN_COUNT_PER_DAY
        v_cf_wt_all_per_day    NUMBER;
        -- report summaries (M_1)
        v_cs_1  NUMBER := 0;  v_cs_2  NUMBER := 0;  v_cs_3  NUMBER := 0;  v_cs_4  NUMBER := 0;  v_cs_5  NUMBER := 0;
        v_cs_6  NUMBER := 0;  v_cs_7  NUMBER := 0;  v_cs_8  NUMBER := 0;  v_cs_9  NUMBER := 0;  v_cs_10 NUMBER := 0;
        v_cs_11 NUMBER := 0;  v_cs_12 NUMBER := 0;  v_cs_13 NUMBER := 0;
        v_cs_cf_dcltn_count    NUMBER := 0;   -- CS_CF_DCLTN_COUNT_PER_DAY
        v_cs_sum_wt            NUMBER := 0;
    BEGIN
        DBMS_LOB.createtemporary (retVal, TRUE);

        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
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
      <p style="text-align:center;margin:2px;"><span style="color:#0e0f50;font-size:12px;">' || APEX_ESCAPE.HTML (CF_dateFormula (v_start_dt, v_end_dt)) || '</span></p>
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

        -- M_3: الهيدر بيتكرر في كل صفحة (thead)
        dbms_lob.append (retVal, '
              <table class="data" dir="rtl"><thead>
              <tr><th rowspan="2" style="width:8%;">التاريخ</th><th colspan="4">الوارد حاويات</th>
                  <th colspan="3">الوارد بدون حاويات</th><th colspan="3">الوارد سيارات</th>
                  <th colspan="3">الوارد مواشي</th><th colspan="2">المجموع</th></tr>
              <tr><th>عدد البيانات</th><th>عدد الحاويات</th><th>عدد الحاويات النمطية</th><th>الوزن بالطن</th>
                  <th>عدد البيانات</th><th>عدد الطرود</th><th>الوزن بالطن</th>
                  <th>عدد البيانات</th><th>الكمية</th><th>الوزن بالطن</th>
                  <th>عدد البيانات</th><th>الكمية</th><th>الوزن بالطن</th>
                  <th>عدد البيانات</th><th>الوزن بالطن</th></tr>
              </thead><tbody>');

        -- Q_CLRNCE_DT بالحرف من الـ RDF (الأيام اللي فيها فسح)، ترتيب G_CLRNC_DT5 تصاعدي
        FOR q IN (SELECT DISTINCT
                         TO_DATE (TO_CHAR (ACTVY_DATE, 'DD-MM-RRRR') || ' 00:00:00', 'DD-MM-RRRR HH24:MI:SS') ACTVY_DATE_G
                    FROM ACTIVITY_TRANSACTIONS
                   WHERE PORT_CD = v_p_curr_port_cd
                     AND ACTVY_DATE BETWEEN v_start_dt AND v_end_dt
                     AND SYSOBJ_ID = 21
                     AND SUBJ_CODE = 1
                     AND ACTVY_TYPE IN (17, 92)
                   ORDER BY 1)
        LOOP
            -- Q_IMP_CNTNRS (link ACTVY_DATE4 = ACTVY_DATE_G) -> CS_CNTNR_WT_SUM / CS_CNTNR_COUNT / CS_CNTNR_DCLTN_COUNT
            SELECT NVL (SUM (CNTNR_WT_SUM), 0), NVL (SUM (CNTNR_COUNT), 0), NVL (SUM (CNTNR_DCLTN_COUNT), 0)
              INTO v_cs_cntnr_wt_sum, v_cs_cntnr_count, v_cs_cntnr_dcltn_count
              FROM (SELECT ROUND ((SUM (VC.GOODS_WT) / 1000), 2) CNTNR_WT_SUM,
                           COUNT (DISTINCT DCLTN.DCLTN_ISN) CNTNR_DCLTN_COUNT,
                           COUNT (DISTINCT VC.PORT_CD || '-' || VC.MFST_TYPE || '-' || VC.MFST_NBR || '-'
                                           || TO_CHAR (VC.MFST_DT, 'MI-MM-RRRR') || '-' || VC.CNTNR_SEQ) CNTNR_COUNT
                      FROM declarations dcltn,
                           (SELECT   MAX (ac.actvy_isn) actvy_isn, actvy_date,
                                           ac.actvy_sub_id
                                      FROM activity_transactions ac
                                     WHERE ac.port_cd = v_p_curr_port_cd
                                       AND actvy_date BETWEEN v_start_dt AND v_end_dt
                                       AND ac.sysobj_id = 21
                                       AND ac.subj_code = 1
                                       AND ac.actvy_type IN (17, 92)
                                  GROUP BY ac.actvy_date, ac.actvy_sub_id) act,
                           SEA_DLVY_ORDERS SDO,
                           SEA_DLVY_ITEMS SDI,
                           VSSL_BL_ITEMS L_VBI,
                           VSSL_CNTNRS VC
                     WHERE SUBSTR (act.actvy_sub_id, 0, 2) = dcltn.port_cd
                             AND SUBSTR (act.actvy_sub_id, 4) = dcltn.dcltn_isn
                             AND dcltn.dcltn_type_cd IN (1, 2)
                       AND SDO.PORT_CD = DCLTN.PORT_CD
                       AND SDO.DCLTN_ISN = DCLTN.DCLTN_ISN
                       AND SDI.PORT_CD = SDO.PORT_CD
                       AND SDI.SHPG_AGNT_NBR = SDO.SHPG_AGNT_NBR
                       AND SDI.DO_NBR = SDO.DO_NBR
                       AND SDI.DO_ISS_DT = SDO.DO_ISS_DT
                       AND L_VBI.PORT_CD = SDI.MFST_PORT_CD
                       AND L_VBI.MFST_TYPE = SDI.MFST_TYPE
                       AND L_VBI.MFST_NBR = SDI.MFST_NBR
                       AND L_VBI.MFST_DT = SDI.MFST_DT
                       AND L_VBI.BL_SEQ = SDI.BL_SEQ
                       AND L_VBI.ITEM_SEQ = SDI.ITEM_SEQ
                       AND L_VBI.CNTNR_SEQ IS NOT NULL
                       AND VC.PORT_CD = L_VBI.PORT_CD
                       AND VC.MFST_TYPE = L_VBI.MFST_TYPE
                       AND VC.MFST_NBR = L_VBI.MFST_NBR
                       AND VC.MFST_DT = L_VBI.MFST_DT
                       AND VC.CNTNR_SEQ = L_VBI.CNTNR_SEQ
                       AND TO_DATE (TO_CHAR (actvy_date, 'DD-MM-RRRR') || ' 00:00:00', 'DD-MM-RRRR HH24:MI:SS') = q.ACTVY_DATE_G
                     GROUP BY ACTVY_DATE);

            -- Q_IMP_WOUT_CNTNRS (link ACTVY_DATE1) -> CS_WCNTR_DCLTN_COUNT / CS_WCNTR_QTY_SUM / CS_WCNTR_WT_SUM
            SELECT NVL (SUM (wcntr_dcltn_count), 0), NVL (SUM (wcntr_qty_sum), 0), NVL (SUM (wcntr_wt_sum), 0)
              INTO v_cs_wcntr_dcltn_count, v_cs_wcntr_qty_sum, v_cs_wcntr_wt_sum
              FROM (SELECT COUNT (*) wcntr_dcltn_count, SUM (sdi.dlvrd_qty) wcntr_qty_sum,
                           ROUND ((SUM (sdi.dlvrd_wt) / 1000), 2) wcntr_wt_sum
                      FROM declarations dcltn,
                           (SELECT   MAX (ac.actvy_isn) actvy_isn, actvy_date,
                                           ac.actvy_sub_id
                                      FROM activity_transactions ac
                                     WHERE ac.port_cd = v_p_curr_port_cd
                                       AND actvy_date BETWEEN v_start_dt AND v_end_dt
                                       AND ac.sysobj_id = 21
                                       AND ac.subj_code = 1
                                       AND ac.actvy_type IN (17, 92)
                                  GROUP BY ac.actvy_date, ac.actvy_sub_id) act,
                           sea_dlvy_orders sdo,
                           vssl_bl_items l_vbi,
                           sea_dlvy_items sdi,
                           sea_goods_types sgt
                     WHERE SUBSTR (act.actvy_sub_id, 0, 2) = dcltn.port_cd
                             AND SUBSTR (act.actvy_sub_id, 4) = dcltn.dcltn_isn
                             AND dcltn.dcltn_type_cd IN (1, 2)
                       AND sdo.port_cd = dcltn.port_cd
                       AND sdo.dcltn_isn = dcltn.dcltn_isn
                       AND sdi.port_cd = sdo.port_cd
                       AND sdi.shpg_agnt_nbr = sdo.shpg_agnt_nbr
                       AND sdi.do_nbr = sdo.do_nbr
                       AND sdi.do_iss_dt = sdo.do_iss_dt
                       AND l_vbi.port_cd = sdi.mfst_port_cd
                       AND l_vbi.mfst_type = sdi.mfst_type
                       AND l_vbi.mfst_nbr = sdi.mfst_nbr
                       AND l_vbi.mfst_dt = sdi.mfst_dt
                       AND l_vbi.bl_seq = sdi.bl_seq
                       AND l_vbi.item_seq = sdi.item_seq
                       AND l_vbi.cntnr_seq IS NULL
                       AND sgt.mark_req <> 1
                       AND l_vbi.gds_type_cd = sgt.gds_type_cd
                       AND TO_DATE (TO_CHAR (actvy_date, 'DD-MM-RRRR') || ' 00:00:00', 'DD-MM-RRRR HH24:MI:SS') = q.ACTVY_DATE_G
                     GROUP BY actvy_date);

            -- Q_IMP_CARS (link ACTVY_DATE2) -> CS_CAR_DCLTN_COUNT / CS_CAR_QTY_SUM / CS_CAR_WT_SUM
            SELECT NVL (SUM (car_dcltn_count), 0), NVL (SUM (car_qty_sum), 0), NVL (SUM (car_wt_sum), 0)
              INTO v_cs_car_dcltn_count, v_cs_car_qty_sum, v_car_wt_day
              FROM (SELECT (SUM (di.net_wt) / 1000) car_wt_sum, SUM (di.inv_qty) car_qty_sum,
                           COUNT (DISTINCT di.dcltn_isn) car_dcltn_count
                      FROM declarations dcltn,
                           dcltn_items di,
                           (SELECT   MAX (ac.actvy_isn) actvy_isn, actvy_date,
                                           ac.actvy_sub_id
                                      FROM activity_transactions ac
                                     WHERE ac.port_cd = v_p_curr_port_cd
                                       AND actvy_date BETWEEN v_start_dt AND v_end_dt
                                       AND ac.sysobj_id = 21
                                       AND ac.subj_code = 1
                                       AND ac.actvy_type IN (17, 92)
                                  GROUP BY ac.actvy_date, ac.actvy_sub_id) act
                     WHERE SUBSTR (act.actvy_sub_id, 0, 2) = dcltn.port_cd
                             AND SUBSTR (act.actvy_sub_id, 4) = dcltn.dcltn_isn
                             AND dcltn.dcltn_type_cd IN (1, 2)
                       AND dcltn.port_cd = di.port_cd
                       AND dcltn.dcltn_isn = di.dcltn_isn
                       AND SUBSTR (di.final_tariff_cd, 1, 4) IN
                              ('8426', '8427', '8429', '8430', '8433', '8701', '8702', '8703',
                               '8704', '8705', '8706', '8711')
                       AND TO_DATE (TO_CHAR (actvy_date, 'DD-MM-RRRR') || ' 00:00:00', 'DD-MM-RRRR HH24:MI:SS') = q.ACTVY_DATE_G
                     GROUP BY actvy_date);
            v_cs_car_wt_sum := v_cs_car_wt_sum + v_car_wt_day;   -- reset = report (spec D3)

            -- Q_IMP_LIVESTOCK (link ACTVY_DATE3) -> CS_LS_DCLTN_COUNT / CS_LS_QTY_SUM / CS_LS_WT_SUM
            SELECT NVL (SUM (ls_dcltn_count), 0), NVL (SUM (ls_qty_sum), 0), NVL (SUM (ls_wt_sum), 0)
              INTO v_cs_ls_dcltn_count, v_cs_ls_qty_sum, v_cs_ls_wt_sum
              FROM (SELECT (SUM (di.net_wt) / 1000) ls_wt_sum, SUM (di.inv_qty) ls_qty_sum,
                           COUNT (DISTINCT di.dcltn_isn) ls_dcltn_count
                      FROM declarations dcltn,
                           dcltn_items di,
                           (SELECT   MAX (ac.actvy_isn) actvy_isn, actvy_date,
                                           ac.actvy_sub_id
                                      FROM activity_transactions ac
                                     WHERE ac.port_cd = v_p_curr_port_cd
                                       AND actvy_date BETWEEN v_start_dt AND v_end_dt
                                       AND ac.sysobj_id = 21
                                       AND ac.subj_code = 1
                                       AND ac.actvy_type IN (17, 92)
                                  GROUP BY ac.actvy_date, ac.actvy_sub_id) act
                     WHERE SUBSTR (act.actvy_sub_id, 0, 2) = dcltn.port_cd
                             AND SUBSTR (act.actvy_sub_id, 4) = dcltn.dcltn_isn
                             AND dcltn.dcltn_type_cd IN (1, 2)
                       AND dcltn.port_cd = di.port_cd
                       AND dcltn.dcltn_isn = di.dcltn_isn
                       AND SUBSTR (di.final_tariff_cd, 1, 2) = '01'
                       AND TO_DATE (TO_CHAR (actvy_date, 'DD-MM-RRRR') || ' 00:00:00', 'DD-MM-RRRR HH24:MI:SS') = q.ACTVY_DATE_G
                     GROUP BY actvy_date);

            -- formula columns of G_CLRNC_DT5
            v_cf_typical_cntnr_cnt := NVL (CF_TYPICAL_CNTNR_CNTFormula (v_p_curr_port_cd, q.ACTVY_DATE_G), 0);
            v_cf_wodcltn_ls        := NVL (CF_1Formula (v_cs_wcntr_dcltn_count, v_cs_ls_dcltn_count), 0);
            v_cf_qty_wcntnr_ls     := CF_1FORMULA0007 (v_cs_wcntr_qty_sum, v_cs_ls_qty_sum);
            v_cf_wt_wcntnr_ls      := CF_WT_WCNTNR_LSFormula (v_cs_wcntr_wt_sum, v_cs_ls_wt_sum);
            v_cf_dcltn_count_day   := CF_DCLTN_COUNT_PER_DAYFormula (v_cs_ls_dcltn_count, v_cs_car_dcltn_count,
                                                                     v_cf_wodcltn_ls, v_cs_cntnr_dcltn_count);
            v_cf_wt_all_per_day    := CF_1FORMULA0008 (v_cs_ls_wt_sum, v_cs_car_wt_sum, v_cf_wt_wcntnr_ls,
                                                       v_cs_cntnr_wt_sum);

            -- R_1: one line per day
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (TO_CHAR (CF_ACTV_DT_HFormula (q.ACTVY_DATE_G), 'MI-MM-RRRR'))
                                     || HTML_CELL (NUMBER_TEXT (v_cs_cntnr_dcltn_count)) || HTML_CELL (NUMBER_TEXT (v_cs_cntnr_count))
                                     || HTML_CELL (NUMBER_TEXT (v_cf_typical_cntnr_cnt)) || HTML_CELL (NUMBER_TEXT (v_cs_cntnr_wt_sum))
                                     || HTML_CELL (NUMBER_TEXT (v_cf_wodcltn_ls)) || HTML_CELL (NUMBER_TEXT (v_cf_qty_wcntnr_ls, c_two_decimals))
                                     || HTML_CELL (NUMBER_TEXT (v_cf_wt_wcntnr_ls))
                                     || HTML_CELL (NUMBER_TEXT (v_cs_car_dcltn_count)) || HTML_CELL (NUMBER_TEXT (v_cs_car_qty_sum))
                                     || HTML_CELL (NUMBER_TEXT (v_cs_car_wt_sum, c_two_decimals))
                                     || HTML_CELL (NUMBER_TEXT (v_cs_ls_dcltn_count)) || HTML_CELL (NUMBER_TEXT (v_cs_ls_qty_sum))
                                     || HTML_CELL (NUMBER_TEXT (v_cs_ls_wt_sum))
                                     || HTML_CELL (NUMBER_TEXT (v_cf_dcltn_count_day)) || HTML_CELL (NUMBER_TEXT (v_cf_wt_all_per_day))
                                     || '</tr>');

            -- report summaries CS_1 .. CS_13, CS_CF_DCLTN_COUNT_PER_DAY, CS_SUM_WT (sum of the day values)
            v_cs_1  := v_cs_1  + v_cs_ls_dcltn_count;
            v_cs_2  := v_cs_2  + v_cs_ls_qty_sum;
            v_cs_3  := v_cs_3  + v_cs_ls_wt_sum;
            v_cs_4  := v_cs_4  + v_cs_car_dcltn_count;
            v_cs_5  := v_cs_5  + v_cs_car_qty_sum;
            v_cs_6  := v_cs_6  + v_cs_car_wt_sum;
            v_cs_7  := v_cs_7  + v_cf_wodcltn_ls;
            v_cs_8  := v_cs_8  + NVL (v_cf_qty_wcntnr_ls, 0);
            v_cs_9  := v_cs_9  + NVL (v_cf_wt_wcntnr_ls, 0);
            v_cs_10 := v_cs_10 + v_cf_typical_cntnr_cnt;
            v_cs_11 := v_cs_11 + v_cs_cntnr_wt_sum;
            v_cs_12 := v_cs_12 + v_cs_cntnr_count;
            v_cs_13 := v_cs_13 + v_cs_cntnr_dcltn_count;
            v_cs_cf_dcltn_count := v_cs_cf_dcltn_count + NVL (v_cf_dcltn_count_day, 0);
            v_cs_sum_wt         := v_cs_sum_wt + NVL (v_cf_wt_all_per_day, 0);
        END LOOP;

        -- M_1: الـمـجـمـــــوع
        dbms_lob.append (retVal, '<tr>' || HTML_CELL ('الـمـجـمـــــوع', 'color:#0e0f50;font-weight:bold;')
                                 || HTML_CELL (NUMBER_TEXT (v_cs_13)) || HTML_CELL (NUMBER_TEXT (v_cs_12))
                                 || HTML_CELL (NUMBER_TEXT (v_cs_10)) || HTML_CELL (NUMBER_TEXT (v_cs_11))
                                 || HTML_CELL (NUMBER_TEXT (v_cs_7)) || HTML_CELL (NUMBER_TEXT (v_cs_8, c_two_decimals))
                                 || HTML_CELL (NUMBER_TEXT (v_cs_9))
                                 || HTML_CELL (NUMBER_TEXT (v_cs_4)) || HTML_CELL (NUMBER_TEXT (v_cs_5))
                                 || HTML_CELL (NUMBER_TEXT (v_cs_6, c_two_decimals))
                                 || HTML_CELL (NUMBER_TEXT (v_cs_1)) || HTML_CELL (NUMBER_TEXT (v_cs_2)) || HTML_CELL (NUMBER_TEXT (v_cs_3))
                                 || HTML_CELL (NUMBER_TEXT (v_cs_cf_dcltn_count)) || HTML_CELL (NUMBER_TEXT (v_cs_sum_wt))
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
    END ARD_SPSS8809;
END SPSS8809_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8809_ARD FOR LIB_APX_USR.SPSS8809_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8809_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8809_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8809_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8809_ARD TO CUSTOMS;
