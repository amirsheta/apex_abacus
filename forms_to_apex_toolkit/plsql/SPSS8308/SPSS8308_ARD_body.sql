-- =============================================================================
-- Package body: SPSS8308_ARD   (matches SPSS8308_ARD_spec.sql)   Version: 001
-- Layout of SPSS8308.rdf (right to left):
--   margin : port name, title P_MODULE_NAME, CF_1 (period), footer رقم التقرير / التاريخ + page
--   R_CG$G_STRG_REQS (storage request): طلب التخزين, تاريخ الطلب, المالك, جهة ورود البضاعة, الغرض من الإيداع
--   R_CG$G_VSSL_BLS (BL): رقم مانفيست الباخرة, الباخرة, التسلسل, البوليصة
--   R_CG$G_STRG_ITEMS (stored item): م, وصف الصنف, الكمية المخزنة, نوع الوحدة, الوزن المخزن, الكميات المغلفة, الكميات المخرجة, الكمية المتبقية
--   R_CG$G_REPKG_ITEMS (resulting item): م, وصف الصنف بعد التغليف, الكمية المغلفة, الكمية الناتجة, نوع التغليف, الوزن المغلف, الوزن الناتج, الكميات المخرجة, الكمية المتبقية
--   R_CG$G_OUT_REPKG_ITEMS1 / R_CG$G_OUT_ITEMS (out request, heading only when rows): طلب الأخراج, تاريخ الطلب, الكميات المخرجة, الوزن المخرج, اذن التسليم, تاريخه, نوع البيان, رقم البيان, تاريخه
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8308_ARD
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

    -- CG$CF_GOODS_ORIGIN من الـ RDF: وصف جهة ورود البضاعة
    FUNCTION CG$CF_GOODS_ORIGIN (P_GOODS_ORIGIN_CD NUMBER) RETURN VARCHAR2 IS
    CS_RETURN_VAR VARCHAR2 (255);
    BEGIN
     SELECT RV_MEANING INTO CS_RETURN_VAR FROM CG_REF_CODES
     WHERE RV_DOMAIN = 'BA_GDS_ORIGINS' AND RV_LOW_VALUE = P_GOODS_ORIGIN_CD;
     RETURN CS_RETURN_VAR;
    EXCEPTION
     WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
      RETURN NULL;
    END CG$CF_GOODS_ORIGIN;

    -- CG$CF_STRG_DIRECTION من الـ RDF: وصف الغرض من الإيداع
    FUNCTION CG$CF_STRG_DIRECTION (P_STRG_DIRECTION_CD NUMBER) RETURN VARCHAR2 IS
    CS_RETURN_VAR VARCHAR2 (255);
    BEGIN
     SELECT RV_MEANING INTO CS_RETURN_VAR FROM CG_REF_CODES
     WHERE RV_DOMAIN = 'BA_DIRECTION_TYPES' AND RV_LOW_VALUE = P_STRG_DIRECTION_CD;
     RETURN CS_RETURN_VAR;
    EXCEPTION
     WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
      RETURN NULL;
    END CG$CF_STRG_DIRECTION;

    -- CG$CF_RPKG_QTY_SUM من الـ RDF بالحرف: الكميات المغلفة من الصنف (طلبات تغليف معتمدة في الفترة; valueIfNull 0)
    FUNCTION CG$CF_RPKG_QTY_SUM (P_PORT_CD VARCHAR2, P_STRG_REQ_NBR NUMBER, P_STRG_REQ_DT DATE,
                                 P_STRD_ITEM_SEQ NUMBER, P_START_DT DATE, P_END_DT DATE) RETURN NUMBER IS
    CS_RETURN_VAR NUMBER;
    BEGIN
     SELECT SUM (RRI.RPKG_QTY) INTO CS_RETURN_VAR FROM BA_RPKG_RSLTD_ITEMS RRI
      WHERE RRI.PORT_CD = P_PORT_CD AND RRI.STRG_REQ_NBR = P_STRG_REQ_NBR AND RRI.STRG_REQ_DT = P_STRG_REQ_DT
        AND RRI.STRD_ITEM_SEQ = P_STRD_ITEM_SEQ
        AND EXISTS (SELECT 1 FROM BA_STRG_REQ_ITEMS T_STRG_ITEMS, BA_REPKG_REQS
                     WHERE T_STRG_ITEMS.PORT_CD = RRI.PORT_CD AND T_STRG_ITEMS.STRG_REQ_NBR = RRI.STRG_REQ_NBR
                       AND T_STRG_ITEMS.STRG_REQ_DT = RRI.STRG_REQ_DT AND T_STRG_ITEMS.STRD_ITEM_SEQ = RRI.STRD_ITEM_SEQ
                       AND T_STRG_ITEMS.PORT_CD = BA_REPKG_REQS.PORT_CD
                       AND T_STRG_ITEMS.REPKG_REQ_NBR = BA_REPKG_REQS.REPKG_REQ_NBR AND BA_REPKG_REQS.REQ_STA_CD = 4
                       AND (TO_CHAR (BA_REPKG_REQS.REPKG_REQ_DT, 'YYYY-MM-MI') >= TO_CHAR (P_START_DT, 'YYYY-MM-MI') OR P_START_DT IS NULL)
                       AND (TO_CHAR (BA_REPKG_REQS.REPKG_REQ_DT, 'YYYY-MM-MI') <= TO_CHAR (P_END_DT, 'YYYY-MM-MI') OR P_END_DT IS NULL));
     RETURN NVL (CS_RETURN_VAR, 0);
    END CG$CF_RPKG_QTY_SUM;

    -- CG$CF_OUT_PKGS_QTY_SUM من الـ RDF بالحرف: الكميات المخرجة من الصنف نفسه (من غير صنف ناتج; valueIfNull 0)
    FUNCTION CG$CF_OUT_PKGS_QTY_SUM (P_PORT_CD VARCHAR2, P_STRG_REQ_NBR NUMBER, P_STRG_REQ_DT DATE,
                                     P_STRD_ITEM_SEQ NUMBER, P_START_DT DATE, P_END_DT DATE) RETURN NUMBER IS
    CS_RETURN_VAR NUMBER;
    BEGIN
     SELECT SUM (OUT_PKGS_QTY) INTO CS_RETURN_VAR FROM BA_OUT_ITEMS OTI
      WHERE OTI.PORT_CD = P_PORT_CD AND OTI.STRG_REQ_NBR = P_STRG_REQ_NBR AND OTI.STRG_REQ_DT = P_STRG_REQ_DT
        AND OTI.STRD_ITEM_SEQ = P_STRD_ITEM_SEQ AND NVL (RSLTD_ITEM_SEQ, 0) = 0
        AND EXISTS (SELECT 1 FROM BA_OUT_REQS
                     WHERE BA_OUT_REQS.PORT_CD = OTI.PORT_CD AND BA_OUT_REQS.OUT_REQ_NBR = OTI.OUT_REQ_NBR
                       AND BA_OUT_REQS.OUT_REQ_DT = OTI.OUT_REQ_DT AND BA_OUT_REQS.REQ_STA_CD = 4
                       AND (TO_CHAR (BA_OUT_REQS.OUT_REQ_DT, 'YYYY-MM-MI') >= TO_CHAR (P_START_DT, 'YYYY-MM-MI') OR P_START_DT IS NULL)
                       AND (TO_CHAR (BA_OUT_REQS.OUT_REQ_DT, 'YYYY-MM-MI') <= TO_CHAR (P_END_DT, 'YYYY-MM-MI') OR P_END_DT IS NULL));
     RETURN NVL (CS_RETURN_VAR, 0);
    END CG$CF_OUT_PKGS_QTY_SUM;

    -- CG$CF_OUT_RPKG_SUM من الـ RDF بالحرف: الكميات المخرجة من الصنف الناتج (valueIfNull 0)
    FUNCTION CG$CF_OUT_RPKG_SUM (P_PORT_CD VARCHAR2, P_STRG_REQ_NBR NUMBER, P_STRG_REQ_DT DATE,
                                 P_STRD_ITEM_SEQ NUMBER, P_RSLTD_ITEM_SEQ NUMBER, P_START_DT DATE, P_END_DT DATE) RETURN NUMBER IS
    CS_RETURN_VAR NUMBER;
    BEGIN
     SELECT SUM (OTI.OUT_PKGS_QTY) INTO CS_RETURN_VAR FROM BA_OUT_ITEMS OTI
      WHERE OTI.PORT_CD = P_PORT_CD AND OTI.STRG_REQ_NBR = P_STRG_REQ_NBR AND OTI.STRG_REQ_DT = P_STRG_REQ_DT
        AND OTI.STRD_ITEM_SEQ = P_STRD_ITEM_SEQ AND OTI.RSLTD_ITEM_SEQ = P_RSLTD_ITEM_SEQ
        AND EXISTS (SELECT 1 FROM BA_OUT_REQS
                     WHERE BA_OUT_REQS.PORT_CD = OTI.PORT_CD AND BA_OUT_REQS.OUT_REQ_NBR = OTI.OUT_REQ_NBR
                       AND BA_OUT_REQS.OUT_REQ_DT = OTI.OUT_REQ_DT AND BA_OUT_REQS.REQ_STA_CD = 4
                       AND (TO_CHAR (BA_OUT_REQS.OUT_REQ_DT, 'YYYY-MM-MI') >= TO_CHAR (P_START_DT, 'YYYY-MM-MI') OR P_START_DT IS NULL)
                       AND (TO_CHAR (BA_OUT_REQS.OUT_REQ_DT, 'YYYY-MM-MI') <= TO_CHAR (P_END_DT, 'YYYY-MM-MI') OR P_END_DT IS NULL));
     RETURN NVL (CS_RETURN_VAR, 0);
    END CG$CF_OUT_RPKG_SUM;

    FUNCTION ARD_SPSS8308 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB
    IS
        retVal                 CLOB;
        v_start_dt             DATE := TO_DATE (P_PARAMETER1, 'YYYY-MM-MI');
        v_end_dt               DATE := TO_DATE (P_PARAMETER2, 'YYYY-MM-MI');
        v_goods_origin         VARCHAR2 (100) := TRIM (P_PARAMETER3);
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER4);
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER5;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER6;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_title                VARCHAR2 (1000);  -- CF_1
        v_prev_req             VARCHAR2 (4000);  -- CG$G_STRG_REQS اللي فات (break)
        v_prev_bl              VARCHAR2 (4000);  -- CG$G_VSSL_BLS اللي فات (break)
        v_rpkg_qty_sum         NUMBER;           -- CG$CF_RPKG_QTY_SUM
        v_out_qty_sum          NUMBER;           -- CG$CF_OUT_PKGS_QTY_SUM
        v_out_rpkg_sum         NUMBER;           -- CG$CF_OUT_RPKG_SUM
        v_rows                 PLS_INTEGER;      -- CS_CG$G_REPKG_ITEMS / CS_CG$G_OUT_ITEMS (heading only when rows)
        v_out_rows             PLS_INTEGER;      -- CS_CG$G_OUT_REPKG_ITEMS1 (heading only when rows)
    BEGIN
        DBMS_LOB.createtemporary (retVal, TRUE);

        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        -- CF_1Formula
        v_title := ' من تاريخ ' || TO_CHAR (v_start_dt, 'MI-MM-YYYY') || ' الى تاريخ ' || TO_CHAR (v_end_dt, 'MI-MM-YYYY');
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

        -- CG$Q_STRG_ITEMS من الـ RDF بالحرف (نفس الـ FROM / WHERE)
        FOR q IN (SELECT T0.STRG_REQ_NBR STRG_REQ_NBR1, T0.STRG_REQ_DT STRG_REQ_DT1, T6.OWNER_NAME L_BASR_OWNER_NAME,
                         T6.STRG_DIRECTION_CD L_BASR_STRG_DIRECTION_CD, T6.GOODS_ORIGIN_CD L_BASR_GOODS_ORIGIN_CD,
                         T0.MFST_NBR MFST_NBR, T4.VSSL_ARBC_NAME L_SHP_VSSL_ARBC_NAME, T0.BL_SEQ BL_SEQ,
                         T2.BL_NBR L_VB_BL_NBR, T0.STRD_ITEM_SEQ STRD_ITEM_SEQ1, T0.GDS_DESC GDS_DESC,
                         T0.ACTL_QTY ACTL_QTY, T5.PKG_TYPE_DESC L_PT_PKG_TYPE_DESC1, T0.ACTL_WGT ACTL_WGT,
                         T0.PORT_CD PORT_CD1, T0.MFST_TYPE MFST_TYPE, T0.MFST_DT MFST_DT
                    FROM BA_STRG_REQS T6,
                         PKG_TYPES T5,
                         SHIPS T4,
                         VSSL_MFSTS T3,
                         VSSL_BLS T2,
                         VSSL_BL_ITEMS T1,
                         BA_STRG_REQ_ITEMS T0
                   WHERE T0.PORT_CD = T1.PORT_CD (+) AND T0.MFST_TYPE = T1.MFST_TYPE (+) AND T0.MFST_NBR = T1.MFST_NBR (+) AND
                         T0.MFST_DT = T1.MFST_DT (+) AND T0.BL_SEQ = T1.BL_SEQ (+) AND T0.BL_ITEM_SEQ = T1.ITEM_SEQ (+) AND
                         T1.PORT_CD = T2.PORT_CD (+) AND T1.MFST_TYPE = T2.MFST_TYPE (+) AND T1.MFST_NBR = T2.MFST_NBR (+) AND
                         T1.MFST_DT = T2.MFST_DT (+) AND T1.BL_SEQ = T2.BL_SEQ (+) AND
                         T2.PORT_CD = T3.PORT_CD (+) AND T2.MFST_TYPE = T3.MFST_TYPE (+) AND T2.MFST_NBR = T3.MFST_NBR (+) AND
                         T2.MFST_DT = T3.MFST_DT (+) AND
                         T3.PORT_CD = T4.PORT_CD (+) AND T3.SHIP_CD = T4.SHIP_CD (+) AND
                         T0.PKG_TYPE_CD = T5.PKG_TYPE_CD AND
                         T6.GOODS_ORIGIN_CD = NVL (v_goods_origin, T6.GOODS_ORIGIN_CD) AND T6.REQ_STA_CD = 4 AND
                         (TO_CHAR (T6.STRG_REQ_DT, 'YYYY-MM-MI') >= TO_CHAR (v_start_dt, 'YYYY-MM-MI') OR v_start_dt IS NULL) AND
                         (TO_CHAR (T6.STRG_REQ_DT, 'YYYY-MM-MI') <= TO_CHAR (v_end_dt, 'YYYY-MM-MI') OR v_end_dt IS NULL) AND
                         T0.PORT_CD = T6.PORT_CD AND T0.STRG_REQ_NBR = T6.STRG_REQ_NBR AND T0.STRG_REQ_DT = T6.STRG_REQ_DT
                   ORDER BY T0.PORT_CD, T0.STRG_REQ_NBR, T0.STRG_REQ_DT, T0.MFST_NBR, T0.BL_SEQ, T0.STRD_ITEM_SEQ)
        LOOP
            -- R_CG$G_STRG_REQS: break on the storage request
            IF v_prev_req IS NULL OR v_prev_req <> q.PORT_CD1 || '|' || q.STRG_REQ_NBR1 || '|' || TO_CHAR (q.STRG_REQ_DT1, 'YYYYMMDDHH24MISS') THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_req := q.PORT_CD1 || '|' || q.STRG_REQ_NBR1 || '|' || TO_CHAR (q.STRG_REQ_DT1, 'YYYYMMDDHH24MISS');
                v_prev_bl := NULL;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:1px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('طلب التخزين :', q.STRG_REQ_NBR1) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ الطلب :', TO_CHAR (q.STRG_REQ_DT1, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('المالك :', q.L_BASR_OWNER_NAME) || '</td></tr><tr><td colspan="2">'
                                         || LABEL_VALUE ('جهة ورود البضاعة :', CG$CF_GOODS_ORIGIN (q.L_BASR_GOODS_ORIGIN_CD)) || '</td><td>'
                                         || LABEL_VALUE ('الغرض من الإيداع :', CG$CF_STRG_DIRECTION (q.L_BASR_STRG_DIRECTION_CD))
                                         || '</td></tr></tbody></table>');
            END IF;
            -- R_CG$G_VSSL_BLS: break on the manifest / BL
            IF v_prev_bl IS NULL OR v_prev_bl <> q.MFST_TYPE || '|' || q.MFST_NBR || '|' || TO_CHAR (q.MFST_DT, 'YYYYMMDD') || '|' || q.BL_SEQ THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_bl := q.MFST_TYPE || '|' || q.MFST_NBR || '|' || TO_CHAR (q.MFST_DT, 'YYYYMMDD') || '|' || q.BL_SEQ;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                         || LABEL_VALUE ('رقم مانفيست الباخرة :', q.MFST_NBR) || '</td><td>'
                                         || LABEL_VALUE ('الباخرة :', q.L_SHP_VSSL_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('التسلسل :', q.BL_SEQ) || '</td><td>'
                                         || LABEL_VALUE ('البوليصة :', q.L_VB_BL_NBR)
                                         || '</td></tr></tbody></table>');
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>م</th><th>وصف الصنف</th><th>الكمية المخزنة</th><th>نوع الوحدة</th><th>الوزن المخزن</th><th>الكميات المغلفة</th><th>الكميات المخرجة</th><th>الكمية المتبقية</th></tr></thead><tbody>');
            END IF;
            -- R_CG$G_STRG_ITEMS: one stored item + CG$CF_QTY_BALANCE
            v_rpkg_qty_sum := CG$CF_RPKG_QTY_SUM (q.PORT_CD1, q.STRG_REQ_NBR1, q.STRG_REQ_DT1, q.STRD_ITEM_SEQ1, v_start_dt, v_end_dt);
            v_out_qty_sum := CG$CF_OUT_PKGS_QTY_SUM (q.PORT_CD1, q.STRG_REQ_NBR1, q.STRG_REQ_DT1, q.STRD_ITEM_SEQ1, v_start_dt, v_end_dt);
            dbms_lob.append (retVal, '<tr style="font-weight:bold;">' || HTML_CELL (q.STRD_ITEM_SEQ1) || HTML_CELL (q.GDS_DESC, 'text-align:right;')
                                     || HTML_CELL (q.ACTL_QTY) || HTML_CELL (q.L_PT_PKG_TYPE_DESC1, 'text-align:right;')
                                     || HTML_CELL (q.ACTL_WGT) || HTML_CELL (v_rpkg_qty_sum) || HTML_CELL (v_out_qty_sum)
                                     || HTML_CELL (NVL (q.ACTL_QTY, 0) - (NVL (v_rpkg_qty_sum, 0) + NVL (v_out_qty_sum, 0))) || '</tr>');
            -- R_CG$G_REPKG_ITEMS: CG$Q_REPKG_ITEMS من الـ RDF (link على الصنف المخزن)
            v_rows := 0;
            FOR r IN (SELECT T7.RSLTD_ITEM_SEQ RSLTD_ITEM_SEQ1, T7.RSLTD_ITEM_DESC RSLTD_ITEM_DESC, T7.RPKG_QTY RPKG_QTY,
                             T7.RSLTD_QTY RSLTD_QTY, T10.PKG_TYPE_DESC L_PT_PKG_TYPE_DESC, T7.RPKG_WGT RPKG_WGT,
                             T7.RSLTD_WGT RSLTD_WGT, T7.PORT_CD PORT_CD2, T7.STRG_REQ_NBR STRG_REQ_NBR2,
                             T7.STRG_REQ_DT STRG_REQ_DT2, T7.STRD_ITEM_SEQ STRD_ITEM_SEQ2
                        FROM PKG_TYPES T10,
                             BA_REPKG_REQS T9,
                             BA_STRG_REQ_ITEMS T8,
                             BA_RPKG_RSLTD_ITEMS T7
                       WHERE q.PORT_CD1 = T7.PORT_CD AND q.STRG_REQ_NBR1 = T7.STRG_REQ_NBR AND
                             q.STRG_REQ_DT1 = T7.STRG_REQ_DT AND q.STRD_ITEM_SEQ1 = T7.STRD_ITEM_SEQ AND
                             T7.PORT_CD = T8.PORT_CD AND T7.STRG_REQ_NBR = T8.STRG_REQ_NBR AND
                             T7.STRG_REQ_DT = T8.STRG_REQ_DT AND T7.STRD_ITEM_SEQ = T8.STRD_ITEM_SEQ AND
                             T9.REQ_STA_CD = 4 AND
                             (TO_CHAR (T9.REPKG_REQ_DT, 'YYYY-MM-MI') >= TO_CHAR (v_start_dt, 'YYYY-MM-MI') OR v_start_dt IS NULL) AND
                             (TO_CHAR (T9.REPKG_REQ_DT, 'YYYY-MM-MI') <= TO_CHAR (v_end_dt, 'YYYY-MM-MI') OR v_end_dt IS NULL) AND
                             T8.PORT_CD = T9.PORT_CD (+) AND T8.REPKG_REQ_NBR = T9.REPKG_REQ_NBR (+) AND
                             T8.REPKG_REQ_DT = T9.REPKG_REQ_DT (+) AND
                             T7.PKG_TYPE_CD = T10.PKG_TYPE_CD
                       ORDER BY T7.RSLTD_ITEM_SEQ)
            LOOP
                IF v_rows = 0 THEN
                    dbms_lob.append (retVal, '<tr><td colspan="8" style="padding:2px 18px;"><table class="data" dir="rtl" style="background:#f6f7fb;"><thead><tr><th>م</th><th>وصف الصنف بعد التغليف</th><th>الكمية المغلفة</th><th>الكمية الناتجة</th><th>نوع التغليف</th><th>الوزن المغلف</th><th>الوزن الناتج</th><th>الكميات المخرجة</th><th>الكمية المتبقية</th></tr></thead><tbody>');
                END IF;
                v_rows := v_rows + 1;
                v_out_rpkg_sum := CG$CF_OUT_RPKG_SUM (r.PORT_CD2, r.STRG_REQ_NBR2, r.STRG_REQ_DT2, r.STRD_ITEM_SEQ2,
                                                      r.RSLTD_ITEM_SEQ1, v_start_dt, v_end_dt);
                dbms_lob.append (retVal, '<tr>' || HTML_CELL (r.RSLTD_ITEM_SEQ1) || HTML_CELL (r.RSLTD_ITEM_DESC, 'text-align:right;')
                                         || HTML_CELL (r.RPKG_QTY) || HTML_CELL (r.RSLTD_QTY)
                                         || HTML_CELL (r.L_PT_PKG_TYPE_DESC, 'text-align:right;')
                                         || HTML_CELL (r.RPKG_WGT) || HTML_CELL (r.RSLTD_WGT) || HTML_CELL (v_out_rpkg_sum)
                                         || HTML_CELL (NVL (r.RSLTD_QTY, 0) - NVL (v_out_rpkg_sum, 0)) || '</tr>');
                v_out_rows := 0;
                -- R_CG$G_OUT_REPKG_ITEMS1: Q_1 من الـ RDF (طلبات إخراج الصنف الناتج)
                FOR o IN (SELECT T11.OUT_REQ_NBR OUT_REQ_NBR1, T11.OUT_REQ_DT OUT_REQ_DT1, T13.DO_NBR DO_NBR1,
                                 T13.DO_ISS_DT DO_ISS_DT1, T16.TYPE_NAME L_DCLTNT_TYPE_NAME1, T15.DCLTN_NBR L_DCLTN_DCLTN_NBR1,
                                 T15.DCLTN_DT L_DCLTN_DCLTN_DT1, SUM (T11.OUT_PKGS_QTY) OUT_QTY_SUM1,
                                 SUM (T11.OUT_PKGS_WGT) OUT_WGT_SUM1
                            FROM BA_OUT_REQS T12,
                                 BA_OUT_ITEMS T11,
                                 DCLTN_TYPES T16,
                                 DECLARATIONS T15,
                                 SEA_DLVY_ORDERS T14,
                                 SEA_DLVY_ITEMS T13
                           WHERE r.PORT_CD2 = T11.PORT_CD AND r.STRG_REQ_NBR2 = T11.STRG_REQ_NBR AND
                                 r.STRG_REQ_DT2 = T11.STRG_REQ_DT AND r.STRD_ITEM_SEQ2 = T11.STRD_ITEM_SEQ AND
                                 r.RSLTD_ITEM_SEQ1 = T11.RSLTD_ITEM_SEQ AND
                                 T12.REQ_STA_CD = 4 AND
                                 (TO_CHAR (T12.OUT_REQ_DT, 'YYYY-MM-MI') >= TO_CHAR (v_start_dt, 'YYYY-MM-MI') OR v_start_dt IS NULL) AND
                                 (TO_CHAR (T12.OUT_REQ_DT, 'YYYY-MM-MI') <= TO_CHAR (v_end_dt, 'YYYY-MM-MI') OR v_end_dt IS NULL) AND
                                 T11.OUT_REQ_DT = T12.OUT_REQ_DT AND T11.PORT_CD = T12.PORT_CD AND T11.OUT_REQ_NBR = T12.OUT_REQ_NBR AND
                                 T11.PORT_CD = T13.PORT_CD (+) AND T11.OUT_REQ_NBR = T13.EXIT_REQ_NBR (+) AND
                                 T11.OUT_REQ_DT = T13.EXIT_REQ_DT (+) AND T11.OUT_ITEM_SEQ = T13.OUT_ITEM_SEQ (+) AND
                                 T13.PORT_CD = T14.PORT_CD (+) AND T13.SHPG_AGNT_NBR = T14.SHPG_AGNT_NBR (+) AND
                                 T13.DO_NBR = T14.DO_NBR (+) AND T13.DO_ISS_DT = T14.DO_ISS_DT (+) AND
                                 T14.PORT_CD = T15.PORT_CD (+) AND T14.DCLTN_ISN = T15.DCLTN_ISN (+) AND
                                 T15.DCLTN_TYPE_CD = T16.TYPE_ID (+)
                           GROUP BY T11.OUT_REQ_NBR, T11.OUT_REQ_DT, T11.PORT_CD, T11.RSLTD_ITEM_SEQ, T11.STRG_REQ_NBR,
                                    T11.STRG_REQ_DT, T11.STRD_ITEM_SEQ, T13.DO_NBR, T13.DO_ISS_DT, T16.TYPE_NAME,
                                    T15.DCLTN_NBR, T15.DCLTN_DT
                           ORDER BY T11.OUT_REQ_DT, T11.OUT_REQ_NBR)
                LOOP
                    IF v_out_rows = 0 THEN
                        dbms_lob.append (retVal, '<tr><td colspan="9" style="padding:2px 18px;"><table class="data" dir="rtl"><thead><tr><th>طلب الأخراج</th><th>تاريخ الطلب</th><th>الكميات المخرجة</th><th>الوزن المخرج</th><th>اذن التسليم</th><th>تاريخه</th><th>نوع البيان</th><th>رقم البيان</th><th>تاريخه</th></tr></thead><tbody>');
                    END IF;
                    v_out_rows := v_out_rows + 1;
                    dbms_lob.append (retVal, '<tr>' || HTML_CELL (o.OUT_REQ_NBR1) || HTML_CELL (TO_CHAR (o.OUT_REQ_DT1, 'MI-MM-YYYY'))
                                             || HTML_CELL (o.OUT_QTY_SUM1) || HTML_CELL (o.OUT_WGT_SUM1) || HTML_CELL (o.DO_NBR1)
                                             || HTML_CELL (TO_CHAR (o.DO_ISS_DT1, 'MI-MM-YYYY'))
                                             || HTML_CELL (o.L_DCLTNT_TYPE_NAME1, 'text-align:right;') || HTML_CELL (o.L_DCLTN_DCLTN_NBR1)
                                             || HTML_CELL (TO_CHAR (o.L_DCLTN_DCLTN_DT1, 'MI-MM-YYYY')) || '</tr>');
                END LOOP;
                IF v_out_rows > 0 THEN
                    dbms_lob.append (retVal, '</tbody></table></td></tr>');
                END IF;
            END LOOP;
            IF v_rows > 0 THEN
                dbms_lob.append (retVal, '</tbody></table></td></tr>');
            END IF;
            -- R_CG$G_OUT_ITEMS: Q_2 من الـ RDF (طلبات إخراج الصنف المخزن نفسه)، الرأس بس لو فيه صفوف (CS_CG$G_OUT_ITEMS)
            v_rows := 0;
            FOR o IN (SELECT T17.OUT_REQ_NBR OUT_REQ_NBR, T17.OUT_REQ_DT OUT_REQ_DT, T19.DO_NBR DO_NBR, T19.DO_ISS_DT DO_ISS_DT,
                             T22.TYPE_NAME L_DCLTNT_TYPE_NAME, T21.DCLTN_NBR L_DCLTN_DCLTN_NBR, T21.DCLTN_DT L_DCLTN_DCLTN_DT,
                             SUM (T17.OUT_PKGS_QTY) OUT_QTY_SUM, SUM (T17.OUT_PKGS_WGT) OUT_WGT_SUM
                        FROM BA_OUT_REQS T18,
                             BA_OUT_ITEMS T17,
                             DCLTN_TYPES T22,
                             DECLARATIONS T21,
                             SEA_DLVY_ORDERS T20,
                             SEA_DLVY_ITEMS T19
                       WHERE NVL (T17.RSLTD_ITEM_SEQ, 0) = 0 AND
                             q.PORT_CD1 = T17.PORT_CD AND q.STRG_REQ_NBR1 = T17.STRG_REQ_NBR AND
                             q.STRD_ITEM_SEQ1 = T17.STRD_ITEM_SEQ AND q.STRG_REQ_DT1 = T17.STRG_REQ_DT AND
                             T18.REQ_STA_CD = 4 AND
                             (TO_CHAR (T18.OUT_REQ_DT, 'YYYY-MM-MI') >= TO_CHAR (v_start_dt, 'YYYY-MM-MI') OR v_start_dt IS NULL) AND
                             (TO_CHAR (T18.OUT_REQ_DT, 'YYYY-MM-MI') <= TO_CHAR (v_end_dt, 'YYYY-MM-MI') OR v_end_dt IS NULL) AND
                             T17.OUT_REQ_DT = T18.OUT_REQ_DT AND T17.PORT_CD = T18.PORT_CD AND T17.OUT_REQ_NBR = T18.OUT_REQ_NBR AND
                             T17.PORT_CD = T19.PORT_CD (+) AND T17.OUT_REQ_NBR = T19.EXIT_REQ_NBR (+) AND
                             T17.OUT_REQ_DT = T19.EXIT_REQ_DT (+) AND T17.OUT_ITEM_SEQ = T19.OUT_ITEM_SEQ (+) AND
                             T19.PORT_CD = T20.PORT_CD (+) AND T19.SHPG_AGNT_NBR = T20.SHPG_AGNT_NBR (+) AND
                             T19.DO_NBR = T20.DO_NBR (+) AND T19.DO_ISS_DT = T20.DO_ISS_DT (+) AND
                             T20.PORT_CD = T21.PORT_CD (+) AND T20.DCLTN_ISN = T21.DCLTN_ISN (+) AND
                             T21.DCLTN_TYPE_CD = T22.TYPE_ID (+)
                       GROUP BY T17.OUT_REQ_NBR, T17.OUT_REQ_DT, T17.PORT_CD, T17.STRG_REQ_NBR, T17.STRD_ITEM_SEQ,
                                T17.STRG_REQ_DT, T19.DO_NBR, T19.DO_ISS_DT, T22.TYPE_NAME, T21.DCLTN_NBR, T21.DCLTN_DT
                       ORDER BY T17.OUT_REQ_DT, T17.OUT_REQ_NBR)
            LOOP
                IF v_rows = 0 THEN
                    dbms_lob.append (retVal, '<tr><td colspan="8" style="padding:2px 18px;"><table class="data" dir="rtl" style="background:#fbf7f2;"><thead><tr><th>طلب الأخراج</th><th>تاريخ الطلب</th><th>الكميات المخرجة</th><th>الوزن المخرج</th><th>اذن التسليم</th><th>تاريخه</th><th>نوع البيان</th><th>رقم البيان</th><th>تاريخه</th></tr></thead><tbody>');
                END IF;
                v_rows := v_rows + 1;
                dbms_lob.append (retVal, '<tr>' || HTML_CELL (o.OUT_REQ_NBR) || HTML_CELL (TO_CHAR (o.OUT_REQ_DT, 'MI-MM-YYYY'))
                                         || HTML_CELL (o.OUT_QTY_SUM) || HTML_CELL (o.OUT_WGT_SUM) || HTML_CELL (o.DO_NBR)
                                         || HTML_CELL (TO_CHAR (o.DO_ISS_DT, 'MI-MM-YYYY'))
                                         || HTML_CELL (o.L_DCLTNT_TYPE_NAME, 'text-align:right;') || HTML_CELL (o.L_DCLTN_DCLTN_NBR)
                                         || HTML_CELL (TO_CHAR (o.L_DCLTN_DCLTN_DT, 'MI-MM-YYYY')) || '</tr>');
            END LOOP;
            IF v_rows > 0 THEN
                dbms_lob.append (retVal, '</tbody></table></td></tr>');
            END IF;
        END LOOP;
        IF v_prev_bl IS NOT NULL THEN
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
    END ARD_SPSS8308;
END SPSS8308_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8308_ARD FOR LIB_APX_USR.SPSS8308_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8308_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8308_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8308_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8308_ARD TO CUSTOMS;
