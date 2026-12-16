-- =============================================================================
-- Package body: SPSS9204_ARD   (matches SPSS9204_ARD_spec.sql)   Version: 001
-- Layout of SPSS9204.rdf (landscape, right to left):
--   margin : port name, title P_MODULE_NAME, F_PERIOD, report number, page x of y
--   R_2 per manifest BL item (G_PORT_CD): رقم المانفيست، تاريخ المانفيست، نوع المانفيست، مسلسل البوليصة، مسلسل الصنف
--   R_3 per letter (G_PORT_NAME): المستخدم, جهة الخطاب, تاريخ الخطاب, جمرك الخطاب, رقم الخطاب
--   R_1 rows (CG$G_MAS_G): رقم الحاوية, نوع البضاعة, نوع الطرد, وصف البضاعة, الكمية, الوزن, علامة الشاسيه
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS9204_ARD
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

    FUNCTION ARD_SPSS9204 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER7   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER8   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER9   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER10  IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER11  IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER12  IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER13  IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER14  IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER15  IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER16  IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER17  IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB
    IS
        retVal                 CLOB;
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_start_dt             DATE := TO_DATE (TRIM (P_PARAMETER2), 'YYYY-MM-MI');   -- Hijri, as the RDF START_DT
        v_end_dt               DATE := TO_DATE (TRIM (P_PARAMETER3), 'YYYY-MM-MI');
        v_p_sup_port_cd        VARCHAR2 (100) := TRIM (P_PARAMETER4);
        v_p_supp_title_cd      VARCHAR2 (100) := TRIM (P_PARAMETER5);
        v_p_letter_nbr         VARCHAR2 (100) := TRIM (P_PARAMETER6);
        v_p_letter_dt          DATE := TO_DATE (TRIM (P_PARAMETER7), 'YYYY-MM-MI');
        v_p_user_id            VARCHAR2 (240) := TRIM (P_PARAMETER8);
        v_mfst_type            VARCHAR2 (100) := TRIM (P_PARAMETER9);
        v_mfst_nbr             VARCHAR2 (100) := TRIM (P_PARAMETER10);
        v_mfst_dt              DATE := TO_DATE (TRIM (P_PARAMETER11), 'YYYY-MM-MI');
        v_bl_seq               VARCHAR2 (100) := TRIM (P_PARAMETER12);
        v_item_seq             VARCHAR2 (100) := TRIM (P_PARAMETER13);
        v_cntnr_seq            VARCHAR2 (100) := TRIM (P_PARAMETER14);
        v_item_mark            VARCHAR2 (100) := TRIM (P_PARAMETER15);
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER16;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER17;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_title                VARCHAR2 (1000);  -- F_PERIOD
        v_prev_mfst            VARCHAR2 (200);   -- G_PORT_CD break
        v_prev_letter          VARCHAR2 (2000);  -- G_PORT_NAME break
        v_open                 BOOLEAN := FALSE;
    BEGIN
        DBMS_LOB.createtemporary (retVal, TRUE);

        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        IF v_start_dt IS NOT NULL OR v_end_dt IS NOT NULL THEN   -- F_PERIOD1FormatTrigger
            v_title := 'في خلال الفترة';
            IF v_start_dt IS NOT NULL THEN v_title := v_title || ' من ' || TO_CHAR (v_start_dt, 'MI-MM-RRRR'); END IF;
            IF v_end_dt IS NOT NULL THEN v_title := v_title || ' إلى ' || TO_CHAR (v_end_dt, 'MI-MM-RRRR'); END IF;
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

        FOR q IN (SELECT
VSSL_BL_ITEMS_JN.PORT_CD ITEM_PORT_CD,
VSSL_BL_ITEMS_JN.MFST_TYPE MFST_TYPE,
CG1.RV_MEANING MFST_TYPE_NAME,
VSSL_BL_ITEMS_JN.MFST_NBR MFST_NBR,
VSSL_BL_ITEMS_JN.MFST_DT MFST_DT,
VSSL_BL_ITEMS_JN.CNTNR_SEQ CNTNR_SEQ,
VSSL_CNTNRS.CNTNR_MRK CNTNR_MRK,
VSSL_BL_ITEMS_JN.BL_SEQ BL_SEQ,
VSSL_BL_ITEMS_JN.ITEM_SEQ ITEM_SEQ,
VSSL_BL_ITEMS_JN.GDS_TYPE_CD GDS_TYPE_CD,
SEA_GOODS_TYPES.GDS_TYPE_DESC GDS_TYPE_DESC,
VSSL_BL_ITEMS_JN.PKG_TYPE_CD PKG_TYPE_CD,
PKG_TYPES.PKG_TYPE_DESC PKG_TYPE_DESC,
VSSL_BL_ITEMS_JN.ITEM_GDS_DESC ITEM_GDS_DESC,
VSSL_BL_ITEMS_JN.ACTL_QTY ACTL_QTY,
VSSL_BL_ITEMS_JN.ACTL_WGT ACTL_WGT,
VSSL_BL_ITEMS_JN.ITEM_MARK ITEM_MARK,
JN_ORACLE_USER JN_ORACLE_USER,
SC_USERS.USR_ANAME USR_ANAME,
JN_DATETIME JN_DATETIME,
SD_PORTS.PORT_NAME PORT_NAME,
SUPP_TITLES.SUPP_TITLE_NM SUPP_TITLE_NM,
SUPP_LETR_NO SUPP_LETR_NO,
SUPP_LETR_DT SUPP_LETR_DT
FROM
VSSL_BL_ITEMS_JN,
SEA_GOODS_TYPES,
PKG_TYPES,
VSSL_CNTNRS,
CG_REF_CODES CG1,
SC_USERS,
SD_PORTS,
SUPP_TITLES
WHERE
VSSL_BL_ITEMS_JN.SUPP_SRCE_CD = NVL(v_p_sup_port_cd,VSSL_BL_ITEMS_JN.SUPP_SRCE_CD) AND
VSSL_BL_ITEMS_JN.SUPP_TITLE_CD = NVL(v_p_supp_title_cd,VSSL_BL_ITEMS_JN.SUPP_TITLE_CD) AND
VSSL_BL_ITEMS_JN.SUPP_LETR_NO = NVL(v_p_letter_nbr,VSSL_BL_ITEMS_JN.SUPP_LETR_NO) AND
VSSL_BL_ITEMS_JN.JN_ORACLE_USER = NVL(v_p_user_id,VSSL_BL_ITEMS_JN.JN_ORACLE_USER) AND
TO_CHAR(VSSL_BL_ITEMS_JN.SUPP_LETR_DT,'RRRR-MM-MI') = TO_CHAR(NVL(v_p_letter_dt,VSSL_BL_ITEMS_JN.SUPP_LETR_DT),'RRRR-MM-MI') AND
TO_CHAR(VSSL_BL_ITEMS_JN.SUPP_LETR_DT,'RRRR-MM-MI') >= TO_CHAR(NVL(v_start_dt,VSSL_BL_ITEMS_JN.SUPP_LETR_DT),'RRRR-MM-MI') AND
TO_CHAR(VSSL_BL_ITEMS_JN.SUPP_LETR_DT,'RRRR-MM-MI') <= TO_CHAR(NVL(v_end_dt,VSSL_BL_ITEMS_JN.SUPP_LETR_DT),'RRRR-MM-MI') AND
VSSL_BL_ITEMS_JN.MFST_TYPE = v_mfst_type AND
(v_mfst_nbr IS NULL OR VSSL_BL_ITEMS_JN.MFST_NBR = v_mfst_nbr) AND
(v_mfst_dt IS NULL OR TO_CHAR(VSSL_BL_ITEMS_JN.MFST_DT,'MI-MM-RRRR') = TO_CHAR(v_mfst_dt,'MI-MM-RRRR')) AND
(v_bl_seq IS NULL OR VSSL_BL_ITEMS_JN.BL_SEQ = v_bl_seq) AND
(v_item_seq IS NULL OR VSSL_BL_ITEMS_JN.ITEM_SEQ = v_item_seq) AND
(v_cntnr_seq IS NULL OR VSSL_BL_ITEMS_JN.CNTNR_SEQ = v_cntnr_seq) AND
(v_item_mark IS NULL OR VSSL_BL_ITEMS_JN.ITEM_MARK LIKE '%' || v_item_mark || '%') AND
SEA_GOODS_TYPES.GDS_TYPE_CD = VSSL_BL_ITEMS_JN.GDS_TYPE_CD
AND PKG_TYPES.PKG_TYPE_CD = VSSL_BL_ITEMS_JN.PKG_TYPE_CD
AND CG1.RV_DOMAIN = 'MFST_TYPES'
AND VSSL_CNTNRS.PORT_CD (+) = VSSL_BL_ITEMS_JN.PORT_CD
AND VSSL_CNTNRS.MFST_TYPE (+) = VSSL_BL_ITEMS_JN.MFST_TYPE
AND VSSL_CNTNRS.MFST_NBR (+) = VSSL_BL_ITEMS_JN.MFST_NBR
AND VSSL_CNTNRS.MFST_DT (+) = VSSL_BL_ITEMS_JN.MFST_DT
AND VSSL_CNTNRS.CNTNR_SEQ (+) = VSSL_BL_ITEMS_JN.CNTNR_SEQ
AND CG1.RV_LOW_VALUE = TO_CHAR(VSSL_BL_ITEMS_JN.MFST_TYPE)
AND SC_USERS.USER_ID = JN_ORACLE_USER
AND SD_PORTS.PORT_CD = SUPP_SRCE_CD
AND SUPP_TITLES.SUPP_TITLE_CD = VSSL_BL_ITEMS_JN.SUPP_TITLE_CD
ORDER BY MFST_DT DESC,MFST_NBR,BL_SEQ,ITEM_SEQ,JN_DATETIME DESC,SUPP_LETR_DT DESC,JN_OPERATION)
        LOOP
            IF v_prev_mfst IS NULL OR v_prev_mfst <> q.ITEM_PORT_CD || '|' || q.MFST_TYPE || '|' || q.MFST_NBR || '|' || TO_CHAR (q.MFST_DT, 'YYYYMMDD') || '|' || q.BL_SEQ || '|' || q.ITEM_SEQ THEN
                IF v_open THEN dbms_lob.append (retVal, '</tbody></table>'); v_open := FALSE; END IF;
                v_prev_mfst := q.ITEM_PORT_CD || '|' || q.MFST_TYPE || '|' || q.MFST_NBR || '|' || TO_CHAR (q.MFST_DT, 'YYYYMMDD') || '|' || q.BL_SEQ || '|' || q.ITEM_SEQ;
                v_prev_letter := NULL;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-top:1px solid #0e0f50;"><tbody><tr><td>'
                    || LABEL_VALUE ('رقــم المانفيست :', TO_CHAR (q.MFST_NBR)) || '</td><td>'
                    || LABEL_VALUE ('تاريخ المانفيست :', TO_CHAR (q.MFST_DT, 'MI-MM-RRRR')) || '</td><td>'
                    || LABEL_VALUE ('نوع المانفيست :', q.MFST_TYPE_NAME) || '</td><td>'
                    || LABEL_VALUE ('مسلسل البوليصة :', TO_CHAR (q.BL_SEQ)) || '</td><td>'
                    || LABEL_VALUE ('مسلسل الصنف :', TO_CHAR (q.ITEM_SEQ)) || '</td></tr></tbody></table>');
            END IF;
            IF v_prev_letter IS NULL OR v_prev_letter <> TO_CHAR (q.SUPP_LETR_DT, 'YYYYMMDD') || '|' || q.PORT_NAME || '|' || q.SUPP_TITLE_NM || '|' || q.SUPP_LETR_NO || '|' || q.JN_ORACLE_USER THEN
                IF v_open THEN dbms_lob.append (retVal, '</tbody></table>'); v_open := FALSE; END IF;
                v_prev_letter := TO_CHAR (q.SUPP_LETR_DT, 'YYYYMMDD') || '|' || q.PORT_NAME || '|' || q.SUPP_TITLE_NM || '|' || q.SUPP_LETR_NO || '|' || q.JN_ORACLE_USER;
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>المستخدم</th><th>جهة الخطاب</th><th>تاريخ الخطاب</th><th>جمرك الخطاب</th><th>رقم الخطاب</th></tr></thead><tbody><tr>'
                    || HTML_CELL (q.USR_ANAME, 'text-align:right;') || HTML_CELL (q.SUPP_TITLE_NM, 'text-align:right;')
                    || HTML_CELL (TO_CHAR (q.SUPP_LETR_DT, 'MI-MM-RRRR')) || HTML_CELL (q.PORT_NAME, 'text-align:right;')
                    || HTML_CELL (q.SUPP_LETR_NO) || '</tr></tbody></table>'
                    || '<table class="data" dir="rtl"><thead><tr><th>رقم الحاوية</th><th>نوع البضاعة</th><th>نوع الطرد</th><th>وصف البضاعة</th><th>الكمية</th><th>الوزن</th><th>علامة الشاسيه</th></tr></thead><tbody>');
                v_open := TRUE;
            END IF;
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.CNTNR_MRK) || HTML_CELL (q.GDS_TYPE_DESC, 'text-align:right;')
                || HTML_CELL (q.PKG_TYPE_DESC, 'text-align:right;') || HTML_CELL (q.ITEM_GDS_DESC, 'text-align:right;')
                || HTML_CELL (TO_CHAR (q.ACTL_QTY)) || HTML_CELL (TO_CHAR (q.ACTL_WGT)) || HTML_CELL (q.ITEM_MARK)
                || '</tr>');
        END LOOP;
        IF v_open THEN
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
    END ARD_SPSS9204;
END SPSS9204_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS9204_ARD FOR LIB_APX_USR.SPSS9204_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS9204_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS9204_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS9204_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS9204_ARD TO CUSTOMS;
