-- =============================================================================
-- Package body: SPSS8304_ARD   (matches SPSS8304_ARD_spec.sql)   Version: 001
-- Layout of SPSS8304.rdf (Landscape, right to left):
--   margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name (V_PORT_NAME_SEC1),
--            title P_MODULE_NAME, footer رقم التقرير / تاريخه هـ / م + page
--   R_1 (G_PORT_CD1, manifest): رقم المنافيست, تاريخ المنافيست, الباخرة, الوكيل الملاحي, رقم الرحلة,
--            تاريخ الوصول, تاريخ انتهاء التفريغ
--   R_3 (G_L_VB_MFST_NBR, BL): مسلسل البوليصة, الرقم الأصلي, إجمالي الأصناف, الوزن, نوع الإرسالية (CF_1),
--            رقم الطلب (STRG_NBR), تاريخ الطلب (STRG_DT)
--   R_2 (G_MFST_NBR, item): مسلسل, وصف الصنف, العلامة المميزة / الشاسية, الكمية, نوع الطرد, الوزن, علامة الحاوية, نوع الحاوية
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8304_ARD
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

    -- CF_1Formula من الـ RDF: وصف نوع الإرسالية (الدومين مكتوب 'SHPMT TYPE' بمسافة زي الأصل - spec D5)
    FUNCTION CF_1Formula (P_SHPMT_TYPE_CD NUMBER) RETURN VARCHAR2 IS
    X VARCHAR2 (100);
    BEGIN
     SELECT RV_MEANING
     INTO X
     FROM CG_REF_CODES
     WHERE RV_DOMAIN='SHPMT TYPE'
     AND RV_LOW_VALUE = P_SHPMT_TYPE_CD;
     RETURN (X);
    EXCEPTION
     WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
      RETURN (NULL);
    END CF_1Formula;

    -- STRG_NBRFormula من الـ RDF: رقم طلب الإيداع للبوليصة
    FUNCTION STRG_NBRFormula (P_MFST_DT DATE, P_MFST_NBR NUMBER, P_MFST_TYPE NUMBER, P_BL_SEQ NUMBER) RETURN VARCHAR2 IS
    X VARCHAR2 (50);
    BEGIN
     SELECT DISTINCT (STRG_REQ_NBR) INTO X
     FROM BA_STRG_REQ_ITEMS
     WHERE TO_CHAR (MFST_DT, 'MI\MM\RRRR') = TO_CHAR (P_MFST_DT, 'MI\MM\RRRR')
     AND BA_STRG_REQ_ITEMS.MFST_NBR = P_MFST_NBR
     AND BA_STRG_REQ_ITEMS.MFST_TYPE = P_MFST_TYPE
     AND BA_STRG_REQ_ITEMS.BL_SEQ = P_BL_SEQ;
     RETURN (X);
    EXCEPTION
     WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN   -- TOO_MANY_ROWS: الـ RDF كان بيقع (spec D6)
      RETURN (NULL);
    END STRG_NBRFormula;

    -- STRG_DTFormula من الـ RDF: تاريخ طلب الإيداع (الأصل :MFST_DT = :MFST_DT يعني من غير فلتر تاريخ - spec D6)
    FUNCTION STRG_DTFormula (P_MFST_DT DATE, P_MFST_NBR NUMBER, P_MFST_TYPE NUMBER, P_BL_SEQ NUMBER) RETURN DATE IS
    X DATE;
    BEGIN
     SELECT DISTINCT (STRG_REQ_DT) INTO X
     FROM BA_STRG_REQ_ITEMS
     WHERE P_MFST_DT = P_MFST_DT
     AND BA_STRG_REQ_ITEMS.MFST_NBR = P_MFST_NBR
     AND BA_STRG_REQ_ITEMS.MFST_TYPE = P_MFST_TYPE
     AND BA_STRG_REQ_ITEMS.BL_SEQ = P_BL_SEQ;
     RETURN (X);
    EXCEPTION
     WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
      RETURN (NULL);
    END STRG_DTFormula;

    FUNCTION ARD_SPSS8304 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER7   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB
    IS
        retVal                 CLOB;
        v_p_port_cd            VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_p_mfst_type          VARCHAR2 (100) := TRIM (P_PARAMETER2);
        v_p_mfst_nbr           VARCHAR2 (100) := TRIM (P_PARAMETER3);
        v_p_mfst_dt            DATE := TO_DATE (P_PARAMETER4, 'YYYY-MM-MI');
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER5);
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER6;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER7;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_prev_mfst            VARCHAR2 (4000);  -- G_PORT_CD1 اللي فات (break)
        v_prev_bl              VARCHAR2 (4000);  -- G_L_VB_MFST_NBR اللي فات (break)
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

        -- Q_1 من الـ RDF (أعمدة الـ layout)، نفس الـ FROM / WHERE
        FOR q IN (SELECT VBI.MFST_NBR MFST_NBR,
                         VBI.MFST_DT MFST_DT,
                         VBI.MFST_TYPE MFST_TYPE,
                         ' '||L_SHP.VSSL_ARBC_NAME L_SHP_VSSL_ARBC_NAME,
                         ' '||L_SHAG.AGNT_ARBC_NAME L_SHAG_AGNT_ARBC_NAME,
                         VM.VYG_NBR VYG_NBR,
                         VM.ARRVL_DT ARRVL_DT,
                         VM.UNLD_DT VM_UNLD_DT,
                         VBI.BL_SEQ BL_SEQ,
                         VB.BL_NBR BL_NBR,
                         VB.BL_TOT_ITEMS BL_TOT_ITEMS,
                         VB.BL_TOT_KG_WGT BL_TOT_KG_WGT,
                         VB.SHPMT_TYPE_CD SHPMT_TYPE_CD,
                         VBI.ITEM_SEQ ITEM_SEQ,
                         ' '||VBI.ITEM_GDS_DESC ITEM_GDS_DESC,
                         ' '||VBI.ITEM_MARK ITEM_MARK,
                         VBI.ACTL_QTY ACTL_QTY,
                         ' '||L_PT.PKG_TYPE_DESC L_PT_PKG_TYPE_DESC,
                         VBI.ACTL_WGT ACTL_WGT,
                         VC.CNTNR_MRK CNTNR_MRK,
                         ' '||L_CNTT.CNTNR_TYPE L_CNTT_CNTNR_TYPE
                    FROM SHPG_AGNTS L_SHAG,
                         SHIPS L_SHP,
                         VSSL_MFSTS VM,
                         VSSL_BLS VB,
                         PKG_TYPES L_PT,
                         CNTNR_TYPES L_CNTT,
                         VSSL_CNTNRS VC,
                         VSSL_BL_ITEMS VBI
                   WHERE VM.PORT_CD = L_SHP.PORT_CD AND
                         VM.SHIP_CD = L_SHP.SHIP_CD AND
                         VM.SHPG_AGNT_NBR = L_SHAG.SHPG_AGNT_NBR AND
                         VB.STRG_LOC_CD IN (1,2) AND
                         VM.PORT_CD = VB.PORT_CD AND
                         VM.MFST_TYPE = VB.MFST_TYPE AND
                         VM.MFST_NBR = VB.MFST_NBR AND
                         VM.MFST_DT = VB.MFST_DT AND
                         VB.PORT_CD = VBI.PORT_CD AND
                         VB.MFST_TYPE = VBI.MFST_TYPE AND
                         VB.MFST_NBR = VBI.MFST_NBR AND
                         VB.MFST_DT = VBI.MFST_DT AND
                         VB.BL_SEQ = VBI.BL_SEQ AND
                         VBI.PORT_CD = VC.PORT_CD (+) AND
                         VBI.MFST_TYPE = VC.MFST_TYPE (+) AND
                         VBI.MFST_NBR = VC.MFST_NBR (+) AND
                         VBI.MFST_DT = VC.MFST_DT (+) AND
                         VBI.CNTNR_SEQ = VC.CNTNR_SEQ (+) AND
                         VC.CNTNR_TYPE_CD = L_CNTT.CNTNR_TYPE_CD (+) AND
                         VBI.PKG_TYPE_CD = L_PT.PKG_TYPE_CD AND
                         VM.MFST_TYPE = NVL (v_p_mfst_type, VM.MFST_TYPE) AND
                         VM.MFST_NBR = NVL (v_p_mfst_nbr, VM.MFST_NBR) AND
                         TO_CHAR (VM.MFST_DT, 'YYYY-MM-MI') = NVL (TO_CHAR (v_p_mfst_dt, 'YYYY-MM-MI'), TO_CHAR (VM.MFST_DT, 'YYYY-MM-MI')) AND
                         VM.PORT_CD = NVL (v_p_port_cd, VM.PORT_CD)
                   ORDER BY VBI.MFST_NBR, VBI.MFST_DT, VBI.BL_SEQ, VBI.ITEM_SEQ)
        LOOP
            -- R_1 (G_PORT_CD1): break on the manifest
            IF v_prev_mfst IS NULL OR v_prev_mfst <> q.MFST_NBR || '|' || TO_CHAR (q.MFST_DT, 'YYYY-MM-MI') THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_mfst := q.MFST_NBR || '|' || TO_CHAR (q.MFST_DT, 'YYYY-MM-MI');
                v_prev_bl := NULL;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:1px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('رقم المنافيست :', q.MFST_NBR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ المنافيست :', TO_CHAR (q.MFST_DT, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('رقم الرحلة :', q.VYG_NBR) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('الباخرة :', q.L_SHP_VSSL_ARBC_NAME) || '</td><td colspan="2">'
                                         || LABEL_VALUE ('الوكيل الملاحي :', q.L_SHAG_AGNT_ARBC_NAME) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('تاريخ الوصول :', TO_CHAR (q.ARRVL_DT, 'MI-MM-YYYY')) || '</td><td colspan="2">'
                                         || LABEL_VALUE ('تاريخ انتهاء التفريغ :', TO_CHAR (q.VM_UNLD_DT, 'MI-MM-YYYY'))
                                         || '</td></tr></tbody></table>');
            END IF;
            -- R_3 (G_L_VB_MFST_NBR): break on the BL
            IF v_prev_bl IS NULL OR v_prev_bl <> TO_CHAR (q.BL_SEQ) THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_bl := TO_CHAR (q.BL_SEQ);
                dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                         || LABEL_VALUE ('مسلسل البوليصة :', q.BL_SEQ) || '</td><td>'
                                         || LABEL_VALUE ('الرقم الأصلي البوليصة :', q.BL_NBR) || '</td><td>'
                                         || LABEL_VALUE ('نوع الإرسالية :', CF_1Formula (q.SHPMT_TYPE_CD)) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('إجمالي الأصناف بالبوليصة :', q.BL_TOT_ITEMS) || '</td><td>'
                                         || LABEL_VALUE ('الوزن :', q.BL_TOT_KG_WGT) || '</td><td></td></tr><tr><td>'
                                         || LABEL_VALUE ('رقم الطلب :', STRG_NBRFormula (q.MFST_DT, q.MFST_NBR, q.MFST_TYPE, q.BL_SEQ)) || '</td><td colspan="2">'
                                         || LABEL_VALUE ('تاريخ الطلب :', TO_CHAR (STRG_DTFormula (q.MFST_DT, q.MFST_NBR, q.MFST_TYPE, q.BL_SEQ), 'MI-MM-YYYY'))
                                         || '</td></tr></tbody></table>');
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>مسلسل</th><th>وصف الصنف</th><th>العلامة المميزة / الشاسية</th><th>الكمية</th><th>نوع الطرد</th><th>الوزن</th><th>علامة الحاوية</th><th>نوع الحاوية</th></tr></thead><tbody>');
            END IF;
            -- R_2 (G_MFST_NBR): one item row
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.ITEM_SEQ) || HTML_CELL (q.ITEM_GDS_DESC, 'text-align:right;')
                                     || HTML_CELL (q.ITEM_MARK, 'text-align:right;') || HTML_CELL (q.ACTL_QTY)
                                     || HTML_CELL (q.L_PT_PKG_TYPE_DESC, 'text-align:right;') || HTML_CELL (q.ACTL_WGT)
                                     || HTML_CELL (q.CNTNR_MRK) || HTML_CELL (q.L_CNTT_CNTNR_TYPE, 'text-align:right;') || '</tr>');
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
    END ARD_SPSS8304;
END SPSS8304_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8304_ARD FOR LIB_APX_USR.SPSS8304_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8304_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8304_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8304_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8304_ARD TO CUSTOMS;
