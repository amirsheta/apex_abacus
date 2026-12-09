-- =============================================================================
-- Package body: SPSS8307_ARD   (matches SPSS8307_ARD_spec.sql)   Version: 001
-- Layout of SPSS8307.rdf (right to left):
--   margin : port name, title P_MODULE_NAME, CF_1 (period), footer رقم التقرير / التاريخ + page
--   R_CG$G_BA_OUT_REQS (request): طلب الأخراج, تاريخه, سبب الإخراج, المالك, رقم المستورد, طلب التخزين, تاريخه, الغرض من الإيداع, جهة ورود البضاعة
--   R_CG$G_BA_OUT_ITEMS (out item): م, رقم المانفيست, تاريخه, مسلسل البوليصة, وصف الصنف, علامة الحاوية, نوع الحاوية, الكمية المخرجة, الوزن المخرج
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8307_ARD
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

    -- CG$CF_OUT_DIRECTION / CG$CF_STRG_DIRECTION من الـ RDF (نفس الدومين BA_DIRECTION_TYPES): سبب الإخراج / الغرض من الإيداع
    FUNCTION CG$CF_DIRECTION (P_DIRECTION_CD NUMBER) RETURN VARCHAR2 IS
    CS_RETURN_VAR VARCHAR2 (255);
    BEGIN
     SELECT RV_MEANING INTO CS_RETURN_VAR FROM CG_REF_CODES
     WHERE RV_DOMAIN = 'BA_DIRECTION_TYPES' AND RV_LOW_VALUE = P_DIRECTION_CD;
     RETURN CS_RETURN_VAR;
    EXCEPTION
     WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
      RETURN NULL;
    END CG$CF_DIRECTION;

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

    FUNCTION ARD_SPSS8307 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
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
        v_prev_req             VARCHAR2 (4000);  -- CG$G_BA_OUT_REQS اللي فات (break)
    BEGIN
        DBMS_LOB.createtemporary (retVal, TRUE);

        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        -- CF_1Formula
        v_title := 'من تاريخ ' || TO_CHAR (v_start_dt, 'MI-MM-YYYY') || '  الى تاريخ ' || TO_CHAR (v_end_dt, 'MI-MM-YYYY');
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

        -- CG$Q_BA_OUT_REQS من الـ RDF بالحرف (نفس الـ FROM / WHERE)
        FOR q IN (SELECT L_BASR.PORT_CD L_BASR_PORT_CD, L_BASR.STRG_REQ_NBR L_BASR_STRG_REQ_NBR,
                         L_BASR.STRG_REQ_DT L_BASR_STRG_REQ_DT, OTRQ.PORT_CD PORT_CD1, OTRQ.OUT_REQ_NBR OUT_REQ_NBR1,
                         OTRQ.OUT_REQ_DT OUT_REQ_DT1, OTRQ.OUT_DIRECTION_CD OUT_DIRECTION_CD, OTRQ.OUT_OWNR_NM OUT_OWNR_NM,
                         OTRQ.IMPR_NBR IMPR_NBR, L_BASR.GOODS_ORIGIN_CD L_BASR_GOODS_ORIGIN_CD,
                         L_BASR.STRG_DIRECTION_CD L_BASR_STRG_DIRECTION_CD,
                         OTI.OUT_ITEM_SEQ OUT_ITEM_SEQ, L_SRI.MFST_NBR L_SRI_MFST_NBR, L_SRI.MFST_DT L_SRI_MFST_DT,
                         L_SRI.BL_SEQ L_SRI_BL_SEQ, L_SRI.GDS_DESC L_SRI_GDS_DESC, L_BSC.CNTNR_MRK L_BSC_CNTNR_MRK,
                         L_CNTT.CNTNR_TYPE L_CNTT_CNTNR_TYPE, OTI.OUT_PKGS_QTY OUT_PKGS_QTY, OTI.OUT_PKGS_WGT OUT_PKGS_WGT
                    FROM BA_STRG_REQS L_BASR,
                         IMPORTERS L_IMP,
                         BA_OUT_REQS OTRQ,
                         CNTNR_TYPES L_CNTT,
                         BA_STRG_CNTNRS L_BSC,
                         BA_STRG_REQ_ITEMS L_SRI,
                         BA_OUT_ITEMS OTI
                   WHERE OTRQ.REQ_STA_CD = 4 AND
                         (TO_CHAR (OTRQ.OUT_REQ_DT, 'YYYY-MM-MI') >= TO_CHAR (v_start_dt, 'YYYY-MM-MI') OR v_start_dt IS NULL) AND
                         (TO_CHAR (OTRQ.OUT_REQ_DT, 'YYYY-MM-MI') <= TO_CHAR (v_end_dt, 'YYYY-MM-MI') OR v_end_dt IS NULL) AND
                         OTRQ.PORT_CD = L_IMP.PORT_CD (+) AND OTRQ.IMPR_NBR = L_IMP.IMPR_NBR (+) AND
                         L_BASR.GOODS_ORIGIN_CD = NVL (v_goods_origin, L_BASR.GOODS_ORIGIN_CD) AND
                         L_SRI.PORT_CD = L_BASR.PORT_CD AND L_SRI.STRG_REQ_NBR = L_BASR.STRG_REQ_NBR AND
                         L_SRI.STRG_REQ_DT = L_BASR.STRG_REQ_DT AND
                         OTRQ.OUT_REQ_DT = OTI.OUT_REQ_DT AND OTRQ.PORT_CD = OTI.PORT_CD AND
                         OTRQ.OUT_REQ_NBR = OTI.OUT_REQ_NBR AND
                         OTI.PORT_CD = L_SRI.PORT_CD AND OTI.STRG_REQ_NBR = L_SRI.STRG_REQ_NBR AND
                         OTI.STRD_ITEM_SEQ = L_SRI.STRD_ITEM_SEQ AND OTI.STRG_REQ_DT = L_SRI.STRG_REQ_DT AND
                         L_SRI.PORT_CD = L_BSC.PORT_CD (+) AND L_SRI.STRG_REQ_NBR = L_BSC.STRG_REQ_NBR (+) AND
                         L_SRI.STRG_REQ_DT = L_BSC.STRG_REQ_DT (+) AND L_SRI.STRD_CNTNR_SEQ = L_BSC.STRD_CNTNR_SEQ (+) AND
                         L_BSC.CNTNR_TYPE_CD = L_CNTT.CNTNR_TYPE_CD (+)
                   ORDER BY OTRQ.PORT_CD, OTRQ.OUT_REQ_NBR, OTRQ.OUT_REQ_DT, L_BASR.STRG_REQ_NBR, L_BASR.STRG_REQ_DT,
                            OTI.OUT_ITEM_SEQ)
        LOOP
            -- R_CG$G_BA_OUT_REQS: break on the out request (+ its storage request)
            IF v_prev_req IS NULL OR v_prev_req <> q.PORT_CD1 || '|' || q.OUT_REQ_NBR1 || '|' || TO_CHAR (q.OUT_REQ_DT1, 'YYYYMMDDHH24MISS')
                                                    || '|' || q.L_BASR_STRG_REQ_NBR || '|' || TO_CHAR (q.L_BASR_STRG_REQ_DT, 'YYYYMMDDHH24MISS') THEN
                IF v_prev_req IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_req := q.PORT_CD1 || '|' || q.OUT_REQ_NBR1 || '|' || TO_CHAR (q.OUT_REQ_DT1, 'YYYYMMDDHH24MISS')
                              || '|' || q.L_BASR_STRG_REQ_NBR || '|' || TO_CHAR (q.L_BASR_STRG_REQ_DT, 'YYYYMMDDHH24MISS');
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:1px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('طلب الأخراج :', q.OUT_REQ_NBR1) || '</td><td>'
                                         || LABEL_VALUE ('تاريخه :', TO_CHAR (q.OUT_REQ_DT1, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('سبب الإخراج :', CG$CF_DIRECTION (q.OUT_DIRECTION_CD)) || '</td></tr><tr><td colspan="2">'
                                         || LABEL_VALUE ('المالك :', q.OUT_OWNR_NM) || '</td><td>'
                                         || LABEL_VALUE ('رقم المستورد:', q.IMPR_NBR) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('طلب التخزين :', q.L_BASR_STRG_REQ_NBR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخه :', TO_CHAR (q.L_BASR_STRG_REQ_DT, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('الغرض من الإيداع :', CG$CF_DIRECTION (q.L_BASR_STRG_DIRECTION_CD)) || '</td></tr><tr><td colspan="3">'
                                         || LABEL_VALUE ('جهة ورود البضاعة:', CG$CF_GOODS_ORIGIN (q.L_BASR_GOODS_ORIGIN_CD))
                                         || '</td></tr></tbody></table>');
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>م</th><th>رقم المانفيست</th><th>تاريخه</th><th>مسلسل البوليصة</th><th>وصف الصنف</th><th>علامة الحاوية</th><th>نوع الحاوية</th><th>الكمية المخرجة</th><th>الوزن المخرج</th></tr></thead><tbody>');
            END IF;
            -- R_CG$G_BA_OUT_ITEMS: one out item
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.OUT_ITEM_SEQ) || HTML_CELL (q.L_SRI_MFST_NBR)
                                     || HTML_CELL (TO_CHAR (q.L_SRI_MFST_DT, 'MI-MM-YYYY')) || HTML_CELL (q.L_SRI_BL_SEQ)
                                     || HTML_CELL (q.L_SRI_GDS_DESC, 'text-align:right;') || HTML_CELL (q.L_BSC_CNTNR_MRK)
                                     || HTML_CELL (q.L_CNTT_CNTNR_TYPE, 'text-align:right;')
                                     || HTML_CELL (q.OUT_PKGS_QTY) || HTML_CELL (q.OUT_PKGS_WGT) || '</tr>');
        END LOOP;
        IF v_prev_req IS NOT NULL THEN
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
    END ARD_SPSS8307;
END SPSS8307_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8307_ARD FOR LIB_APX_USR.SPSS8307_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8307_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8307_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8307_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8307_ARD TO CUSTOMS;
