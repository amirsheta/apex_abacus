-- =============================================================================
-- Package body: SPSS8309_ARD   (matches SPSS8309_ARD_spec.sql)   Version: 001
-- Layout of SPSS8309.rdf (right to left):
--   margin : port name, title P_MODULE_NAME, footer رقم التقرير / التاريخ + page
--   R_CG$G_STRG_REQS (storage request): طلب التخزين, تاريخ الطلب, المالك, جهة ورود البضاعة, الغرض من الإيداع
--   R_CG$G_VSSL_BLS (BL): رقم مانفيست, الباخرة, التسلسل, البوليصة
--   R_CG$G_STRG_ITEMS (stored item): م.تغليف, وصف, الكمية المخزنة, نوع الوحدة, الوزن المخزن, رصيد الكمية, رصيد الوزن
--   R_CG$G_REPKG_ITEMS (resulting item): م.تخزين, وصف الصنف بعد التغليف, الكمية المغلفة, الوزن المغلف, الكمية الناتجة, نوع التغليف, الوزن الناتج, رصيد الكمية, رصيد الوزن
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8309_ARD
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
    CS_RETURN_VAR VARCHAR2 (200);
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

    FUNCTION ARD_SPSS8309 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB
    IS
        retVal                 CLOB;
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER2;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER3;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_prev_req             VARCHAR2 (4000);  -- CG$G_STRG_REQS اللي فات (break)
        v_prev_bl              VARCHAR2 (4000);  -- CG$G_VSSL_BLS اللي فات (break)
        v_prev_item            VARCHAR2 (4000);  -- CG$G_STRG_ITEMS اللي فات (break)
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

        -- Q_1 من الـ RDF (نفس الـ FROM / WHERE) + الجمرك (spec D2)
        FOR q IN (SELECT T0.STRG_REQ_NBR STRG_REQ_NBR1, T0.STRG_REQ_DT STRG_REQ_DT1, T2.OWNER_NAME L_BASR_OWNER_NAME,
                         T2.STRG_DIRECTION_CD L_BASR_STRG_DIRECTION_CD, T2.GOODS_ORIGIN_CD L_BASR_GOODS_ORIGIN_CD,
                         T0.MFST_NBR MFST_NBR, T6.VSSL_ARBC_NAME L_SHP_VSSL_ARBC_NAME, T0.BL_SEQ BL_SEQ,
                         T4.BL_NBR L_VB_BL_NBR, T0.STRD_ITEM_SEQ STRD_ITEM_SEQ1, T0.GDS_DESC GDS_DESC,
                         T0.ACTL_QTY ACTL_QTY, T1.PKG_TYPE_DESC L_PT_PKG_TYPE_DESC1, T0.ACTL_WGT ACTL_WGT,
                         T0.PKGS_QTY_BALC PKGS_QTY_BALC, T0.PKGS_WGT_BALC PKGS_WGT_BALC,
                         T0.PORT_CD PORT_CD1, T0.MFST_TYPE MFST_TYPE, T0.MFST_DT MFST_DT,
                         T7.RSLTD_ITEM_SEQ RSLTD_ITEM_SEQ, T7.RSLTD_ITEM_DESC RSLTD_ITEM_DESC, T7.RPKG_QTY RPKG_QTY,
                         T7.RPKG_WGT RPKG_WGT, T7.RSLTD_QTY RSLTD_QTY, T8.PKG_TYPE_DESC L_PT_PKG_TYPE_DESC,
                         T7.RSLTD_WGT RSLTD_WGT, T7.RSLTD_QTY_BALC RSLTD_QTY_BALC, T7.RSLTD_WGT_BALC RSLTD_WGT_BALC
                    FROM SHIPS T6,
                         VSSL_MFSTS T5,
                         VSSL_BLS T4,
                         VSSL_BL_ITEMS T3,
                         BA_STRG_REQS T2,
                         PKG_TYPES T1,
                         BA_STRG_REQ_ITEMS T0,
                         PKG_TYPES T8,
                         BA_RPKG_RSLTD_ITEMS T7
                   WHERE (T0.PKGS_QTY_BALC > 0 OR (T0.REPKG_REQ_NBR IS NOT NULL AND T0.REPKG_REQ_DT IS NOT NULL)) AND
                         T0.PORT_CD = v_p_curr_port_cd AND
                         T0.PKG_TYPE_CD = T1.PKG_TYPE_CD AND
                         T2.REQ_STA_CD = 4 AND
                         T0.PORT_CD = T2.PORT_CD AND T0.STRG_REQ_NBR = T2.STRG_REQ_NBR AND T0.STRG_REQ_DT = T2.STRG_REQ_DT AND
                         T0.PORT_CD = T3.PORT_CD (+) AND T0.MFST_TYPE = T3.MFST_TYPE (+) AND T0.MFST_NBR = T3.MFST_NBR (+) AND
                         T0.MFST_DT = T3.MFST_DT (+) AND T0.BL_SEQ = T3.BL_SEQ (+) AND T0.BL_ITEM_SEQ = T3.ITEM_SEQ (+) AND
                         T3.PORT_CD = T4.PORT_CD (+) AND T3.MFST_TYPE = T4.MFST_TYPE (+) AND T3.MFST_NBR = T4.MFST_NBR (+) AND
                         T3.MFST_DT = T4.MFST_DT (+) AND T3.BL_SEQ = T4.BL_SEQ (+) AND
                         T4.PORT_CD = T5.PORT_CD (+) AND T4.MFST_TYPE = T5.MFST_TYPE (+) AND T4.MFST_NBR = T5.MFST_NBR (+) AND
                         T4.MFST_DT = T5.MFST_DT (+) AND
                         T5.PORT_CD = T6.PORT_CD (+) AND T5.SHIP_CD = T6.SHIP_CD (+) AND
                         T7.RSLTD_QTY_BALC > 0 AND
                         T0.PORT_CD = T7.PORT_CD AND T0.STRG_REQ_NBR = T7.STRG_REQ_NBR AND T0.STRG_REQ_DT = T7.STRG_REQ_DT AND
                         T0.STRD_ITEM_SEQ = T7.STRD_ITEM_SEQ AND
                         T7.PKG_TYPE_CD = T8.PKG_TYPE_CD
                   ORDER BY T0.PORT_CD, T0.STRG_REQ_NBR, T0.STRG_REQ_DT, T0.MFST_TYPE, T0.MFST_NBR, T0.MFST_DT, T0.BL_SEQ,
                            T0.STRD_ITEM_SEQ, T7.RSLTD_ITEM_SEQ)
        LOOP
            -- R_CG$G_STRG_REQS: break on the storage request
            IF v_prev_req IS NULL OR v_prev_req <> q.PORT_CD1 || '|' || q.STRG_REQ_NBR1 || '|' || TO_CHAR (q.STRG_REQ_DT1, 'YYYYMMDDHH24MISS') THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table></td></tr></tbody></table>');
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
                    dbms_lob.append (retVal, '</tbody></table></td></tr></tbody></table>');
                END IF;
                v_prev_bl := q.MFST_TYPE || '|' || q.MFST_NBR || '|' || TO_CHAR (q.MFST_DT, 'YYYYMMDD') || '|' || q.BL_SEQ;
                v_prev_item := NULL;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                         || LABEL_VALUE ('رقم مانفيست :', q.MFST_NBR) || '</td><td>'
                                         || LABEL_VALUE ('الباخرة :', q.L_SHP_VSSL_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('التسلسل :', q.BL_SEQ) || '</td><td>'
                                         || LABEL_VALUE ('البوليصة :', q.L_VB_BL_NBR)
                                         || '</td></tr></tbody></table>');
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>م.تغليف</th><th>وصف</th><th>الكمية المخزنة</th><th>نوع الوحدة</th><th>الوزن المخزن</th><th>رصيد الكمية</th><th>رصيد الوزن</th></tr></thead><tbody>');
            END IF;
            -- R_CG$G_STRG_ITEMS: break on the stored item, then its resulting-items table
            IF v_prev_item IS NULL OR v_prev_item <> TO_CHAR (q.STRD_ITEM_SEQ1) THEN
                IF v_prev_item IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table></td></tr>');   -- resulting items of the previous item
                END IF;
                v_prev_item := TO_CHAR (q.STRD_ITEM_SEQ1);
                dbms_lob.append (retVal, '<tr style="font-weight:bold;">' || HTML_CELL (q.STRD_ITEM_SEQ1) || HTML_CELL (q.GDS_DESC, 'text-align:right;')
                                         || HTML_CELL (q.ACTL_QTY) || HTML_CELL (q.L_PT_PKG_TYPE_DESC1, 'text-align:right;')
                                         || HTML_CELL (q.ACTL_WGT) || HTML_CELL (q.PKGS_QTY_BALC) || HTML_CELL (q.PKGS_WGT_BALC) || '</tr>');
                dbms_lob.append (retVal, '<tr><td colspan="7" style="padding:2px 18px;"><table class="data" dir="rtl" style="background:#f6f7fb;"><thead><tr><th>م.تخزين</th><th>وصف الصنف بعد التغليف</th><th>الكمية المغلفة</th><th>الوزن المغلف</th><th>الكمية الناتجة</th><th>نوع التغليف</th><th>الوزن الناتج</th><th>رصيد الكمية</th><th>رصيد الوزن</th></tr></thead><tbody>');
            END IF;
            -- R_CG$G_REPKG_ITEMS: one resulting item
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.RSLTD_ITEM_SEQ) || HTML_CELL (q.RSLTD_ITEM_DESC, 'text-align:right;')
                                     || HTML_CELL (q.RPKG_QTY) || HTML_CELL (q.RPKG_WGT) || HTML_CELL (q.RSLTD_QTY)
                                     || HTML_CELL (q.L_PT_PKG_TYPE_DESC, 'text-align:right;') || HTML_CELL (q.RSLTD_WGT)
                                     || HTML_CELL (q.RSLTD_QTY_BALC) || HTML_CELL (q.RSLTD_WGT_BALC) || '</tr>');
        END LOOP;
        IF v_prev_bl IS NOT NULL THEN
            dbms_lob.append (retVal, '</tbody></table></td></tr></tbody></table>');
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
    END ARD_SPSS8309;
END SPSS8309_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8309_ARD FOR LIB_APX_USR.SPSS8309_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8309_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8309_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8309_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8309_ARD TO CUSTOMS;
