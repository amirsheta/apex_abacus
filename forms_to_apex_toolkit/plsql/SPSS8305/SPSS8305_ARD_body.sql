-- =============================================================================
-- Package body: SPSS8305_ARD   (matches SPSS8305_ARD_spec.sql)   Version: 001
-- Layout of SPSS8305.rdf (right to left):
--   margin : port name, title P_MODULE_NAME, CF_1 (period), footer رقم التقرير / التاريخ + page
--   R_CG$G_STRG_REQS (request): طلب التخزين, تاريخ الطلب, المالك, الغرض من الايداع, جهة ورود البضاعة
--   R_CG$G_VSSL_BLS (BL): رقم مانفيست الباخرة, الباخرة, التسلسل, البوليصة
--   R_CG$G_STRG_ITEMS (item): م, وصف الصنف, الكمية المخزنة, نوع الوحدة, الوزن المخزن, علامة الحاوية, نوع الحاوية
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8305_ARD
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

    FUNCTION ARD_SPSS8305 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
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
        v_start_dt             DATE := TO_DATE (P_PARAMETER1, 'YYYY-MM-MI');
        v_end_dt               DATE := TO_DATE (P_PARAMETER2, 'YYYY-MM-MI');
        v_goods_origin         VARCHAR2 (100) := TRIM (P_PARAMETER3);
        v_impr_nbr             VARCHAR2 (100) := TRIM (P_PARAMETER4);
        v_owner_name           VARCHAR2 (100) := TRIM (P_PARAMETER5);
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER6);
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER7;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER8;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_title                VARCHAR2 (1000);  -- CF_1
        v_prev_req             VARCHAR2 (4000);  -- CG$G_STRG_REQS اللي فات (break)
        v_prev_bl              VARCHAR2 (4000);  -- CG$G_VSSL_BLS اللي فات (break)
    BEGIN
        DBMS_LOB.createtemporary (retVal, TRUE);

        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        -- CF_1Formula
        v_title := '  من تاريخ ' || TO_CHAR (v_start_dt, 'MI-MM-YYYY') || '  الى تاريخ ' || TO_CHAR (v_end_dt, 'MI-MM-YYYY');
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

        -- CG$Q_STRG_ITEMS من الـ RDF (أعمدة الـ layout)، نفس الـ FROM / WHERE؛ P_ADD_WHERE = شرطين bind (spec D2)
        FOR q IN (SELECT SRI.PORT_CD PORT_CD, SRI.STRG_REQ_NBR STRG_REQ_NBR, SRI.STRG_REQ_DT STRG_REQ_DT,
                         L_BASR.OWNER_NAME L_BASR_OWNER_NAME, L_BASR.STRG_DIRECTION_CD L_BASR_STRG_DIRECTION_CD,
                         L_BASR.GOODS_ORIGIN_CD L_BASR_GOODS_ORIGIN_CD, SRI.MFST_TYPE MFST_TYPE, SRI.MFST_NBR MFST_NBR,
                         SRI.MFST_DT MFST_DT, L_SHP.VSSL_ARBC_NAME L_SHP_VSSL_ARBC_NAME, SRI.BL_SEQ BL_SEQ,
                         L_VB.BL_NBR L_VB_BL_NBR, SRI.STRD_ITEM_SEQ STRD_ITEM_SEQ, SRI.GDS_DESC GDS_DESC,
                         SRI.ACTL_QTY ACTL_QTY, L_PT.PKG_TYPE_DESC L_PT_PKG_TYPE_DESC, SRI.ACTL_WGT ACTL_WGT,
                         L_VC.CNTNR_MRK L_VC_CNTNR_MRK, L_CNTT.CNTNR_TYPE L_CNTT_CNTNR_TYPE
                    FROM BA_STRG_REQS L_BASR,
                         PKG_TYPES L_PT,
                         SHIPS L_SHP,
                         VSSL_MFSTS L_VM,
                         VSSL_BLS L_VB,
                         CNTNR_TYPES L_CNTT,
                         VSSL_CNTNRS L_VC,
                         VSSL_BL_ITEMS L_VBI,
                         SEA_GOODS_TYPES L_SGT,
                         BA_STRG_REQ_ITEMS SRI
                   WHERE SRI.GDS_TYPE_CD = L_SGT.GDS_TYPE_CD AND
                         SRI.PORT_CD = L_VBI.PORT_CD (+) AND SRI.MFST_TYPE = L_VBI.MFST_TYPE (+) AND
                         SRI.MFST_NBR = L_VBI.MFST_NBR (+) AND SRI.MFST_DT = L_VBI.MFST_DT (+) AND
                         SRI.BL_SEQ = L_VBI.BL_SEQ (+) AND SRI.BL_ITEM_SEQ = L_VBI.ITEM_SEQ (+) AND
                         L_VBI.PORT_CD = L_VC.PORT_CD (+) AND L_VBI.MFST_TYPE = L_VC.MFST_TYPE (+) AND
                         L_VBI.MFST_NBR = L_VC.MFST_NBR (+) AND L_VBI.MFST_DT = L_VC.MFST_DT (+) AND
                         L_VBI.CNTNR_SEQ = L_VC.CNTNR_SEQ (+) AND
                         L_VC.CNTNR_TYPE_CD = L_CNTT.CNTNR_TYPE_CD (+) AND
                         L_VBI.PORT_CD = L_VB.PORT_CD (+) AND L_VBI.MFST_TYPE = L_VB.MFST_TYPE (+) AND
                         L_VBI.MFST_NBR = L_VB.MFST_NBR (+) AND L_VBI.MFST_DT = L_VB.MFST_DT (+) AND
                         L_VBI.BL_SEQ = L_VB.BL_SEQ (+) AND
                         L_VB.PORT_CD = L_VM.PORT_CD (+) AND L_VB.MFST_TYPE = L_VM.MFST_TYPE (+) AND
                         L_VB.MFST_NBR = L_VM.MFST_NBR (+) AND L_VB.MFST_DT = L_VM.MFST_DT (+) AND
                         L_VM.PORT_CD = L_SHP.PORT_CD (+) AND L_VM.SHIP_CD = L_SHP.SHIP_CD (+) AND
                         SRI.PKG_TYPE_CD = L_PT.PKG_TYPE_CD AND
                         L_BASR.GOODS_ORIGIN_CD = NVL (v_goods_origin, L_BASR.GOODS_ORIGIN_CD) AND
                         L_BASR.REQ_STA_CD = 4 AND
                         (TO_CHAR (L_BASR.STRG_REQ_DT, 'YYYY-MM-MI') >= TO_CHAR (v_start_dt, 'YYYY-MM-MI') OR v_start_dt IS NULL) AND
                         (TO_CHAR (L_BASR.STRG_REQ_DT, 'YYYY-MM-MI') <= TO_CHAR (v_end_dt, 'YYYY-MM-MI') OR v_end_dt IS NULL) AND
                         SRI.PORT_CD = L_BASR.PORT_CD AND
                         SRI.STRG_REQ_NBR = L_BASR.STRG_REQ_NBR AND
                         SRI.STRG_REQ_DT = L_BASR.STRG_REQ_DT AND
                         (v_impr_nbr IS NULL OR
                          EXISTS (SELECT NULL FROM BA_OWNERSHIPS
                                   WHERE PORT_CD = L_BASR.PORT_CD AND STRG_REQ_NBR = L_BASR.STRG_REQ_NBR
                                     AND STRG_REQ_DT = L_BASR.STRG_REQ_DT AND IMPR_NBR = v_impr_nbr)) AND
                         (v_owner_name IS NULL OR L_BASR.OWNER_NAME LIKE '%' || v_owner_name || '%')
                   ORDER BY SRI.STRG_REQ_NBR, SRI.STRG_REQ_DT, SRI.PORT_CD, SRI.MFST_NBR, SRI.MFST_DT, SRI.BL_SEQ,
                            SRI.STRD_ITEM_SEQ)
        LOOP
            -- R_CG$G_STRG_REQS: break on the request
            IF v_prev_req IS NULL OR v_prev_req <> q.PORT_CD || '|' || q.STRG_REQ_NBR || '|' || TO_CHAR (q.STRG_REQ_DT, 'YYYYMMDD') THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_req := q.PORT_CD || '|' || q.STRG_REQ_NBR || '|' || TO_CHAR (q.STRG_REQ_DT, 'YYYYMMDD');
                v_prev_bl := NULL;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:1px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('طلب التخزين :', q.STRG_REQ_NBR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ الطلب :', TO_CHAR (q.STRG_REQ_DT, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('جهة ورود البضاعة :', CG$CF_GOODS_ORIGIN (q.L_BASR_GOODS_ORIGIN_CD)) || '</td></tr><tr><td colspan="2">'
                                         || LABEL_VALUE ('المالك :', q.L_BASR_OWNER_NAME) || '</td><td>'
                                         || LABEL_VALUE ('الغرض من الايداع :', CG$CF_STRG_DIRECTION (q.L_BASR_STRG_DIRECTION_CD))
                                         || '</td></tr></tbody></table>');
            END IF;
            -- R_CG$G_VSSL_BLS: break on the BL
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
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>م</th><th>وصف الصنف</th><th>الكمية المخزنة</th><th>نوع الوحدة</th><th>الوزن المخزن</th><th>علامة الحاوية</th><th>نوع الحاوية</th></tr></thead><tbody>');
            END IF;
            -- R_CG$G_STRG_ITEMS: one stored item row
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.STRD_ITEM_SEQ) || HTML_CELL (q.GDS_DESC, 'text-align:right;')
                                     || HTML_CELL (q.ACTL_QTY) || HTML_CELL (q.L_PT_PKG_TYPE_DESC, 'text-align:right;')
                                     || HTML_CELL (q.ACTL_WGT) || HTML_CELL (q.L_VC_CNTNR_MRK)
                                     || HTML_CELL (q.L_CNTT_CNTNR_TYPE, 'text-align:right;') || '</tr>');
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
    END ARD_SPSS8305;
END SPSS8305_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8305_ARD FOR LIB_APX_USR.SPSS8305_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8305_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8305_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8305_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8305_ARD TO CUSTOMS;
