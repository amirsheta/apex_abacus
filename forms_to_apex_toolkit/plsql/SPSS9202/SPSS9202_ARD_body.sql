-- =============================================================================
-- Package body: SPSS9202_ARD   (matches SPSS9202_ARD_spec.sql)   Version: 001
-- Layout of SPSS9202.rdf (landscape, right to left):
--   margin : port name, title P_MODULE_NAME, F_PERIOD, report number, page x of y
--   R_2 per BL (G_PORT_CD): رقم المانفيست، تاريخ المانفيست، نوع المانفيست، مسلسل البوليصة
--   R_4 per letter (G_PORT_NAME): المستخدم, جهة الخطاب, تاريخ الخطاب, جمرك الخطاب, رقم الخطاب
--   R_1 rows (CG$G_MAS_G): الرقم الأصلي للبوليصة, وصف البضاعة, مالك البوليصة, تاريخ التفريغ, وزن البضاعة
--   R_5 / R_3 owner changes (Q_1): المستخدم, جهة الخطاب, تاريخ الخطاب, جمرك الخطاب, رقم الخطاب, مالك البوليصة
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS9202_ARD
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

    FUNCTION ARD_SPSS9202 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB
    IS
        retVal                 CLOB;
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_start_dt             DATE := TO_DATE (TRIM (P_PARAMETER2), 'YYYY-MM-MI');   -- Hijri, as the RDF START_DT
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER3;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER4;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_title                VARCHAR2 (1000);  -- F_PERIOD
        v_prev_bl              VARCHAR2 (200);   -- G_PORT_CD break
        v_prev_letter          VARCHAR2 (2000);  -- G_PORT_NAME break
        v_prev_bl_port         VARCHAR2 (100);
        v_prev_bl_type         VARCHAR2 (100);
        v_prev_bl_nbr          VARCHAR2 (100);
        v_prev_bl_dt           DATE;
        v_prev_bl_seq          VARCHAR2 (100);
        v_open                 BOOLEAN := FALSE;
        v_owner_open           BOOLEAN := FALSE;
        CURSOR c_owners (p_port VARCHAR2, p_type VARCHAR2, p_nbr VARCHAR2, p_dt DATE, p_seq VARCHAR2) IS   -- Q_1
            SELECT DISTINCT VSSL_BLS_JN.BL_SEQ OWNER_BL_SEQ, BL_OWNERS_JN.OWNER_NAME OWNER_OWNER_NAME,
                   BL_OWNERS_JN.JN_ORACLE_USER OWNER_JN_ORACLE_USER, SC_USERS.USR_ANAME OWNER_USR_ANAME,
                   BL_OWNERS_JN.JN_DATETIME OWNER_JN_DATETIME, SD_PORTS.PORT_NAME OWNER_PORT_NAME,
                   SUPP_TITLES.SUPP_TITLE_NM OWNER_SUPP_TITLE_NM, BL_OWNERS_JN.SUPP_LETR_NO OWNER_SUPP_LETR_NO,
                   BL_OWNERS_JN.SUPP_LETR_DT OWNER_SUPP_LETR_DT, BL_OWNERS_JN.JN_OPERATION
              FROM VSSL_BLS_JN, BL_OWNERS_JN, SD_PORTS, SC_USERS, SUPP_TITLES
             WHERE VSSL_BLS_JN.PORT_CD = p_port AND VSSL_BLS_JN.MFST_TYPE = p_type AND VSSL_BLS_JN.MFST_NBR = p_nbr
               AND VSSL_BLS_JN.MFST_DT = p_dt AND VSSL_BLS_JN.BL_SEQ = p_seq
               AND VSSL_BLS_JN.PORT_CD = BL_OWNERS_JN.PORT_CD
               AND VSSL_BLS_JN.MFST_TYPE = BL_OWNERS_JN.MFST_TYPE
               AND VSSL_BLS_JN.MFST_NBR = BL_OWNERS_JN.MFST_NBR
               AND VSSL_BLS_JN.MFST_DT = BL_OWNERS_JN.MFST_DT
               AND VSSL_BLS_JN.OWNER_NBR = BL_OWNERS_JN.OWNER_NBR
               AND SC_USERS.USER_ID = BL_OWNERS_JN.JN_ORACLE_USER
               AND SD_PORTS.PORT_CD = BL_OWNERS_JN.SUPP_SRCE_CD
               AND SUPP_TITLES.SUPP_TITLE_CD = BL_OWNERS_JN.SUPP_TITLE_CD
             ORDER BY BL_OWNERS_JN.JN_DATETIME DESC, BL_OWNERS_JN.SUPP_LETR_DT DESC, BL_OWNERS_JN.JN_OPERATION;
    BEGIN
        DBMS_LOB.createtemporary (retVal, TRUE);

        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        IF v_start_dt IS NOT NULL THEN   -- F_PERIOD1FormatTrigger
            v_title := 'في خلال الفترة من ' || TO_CHAR (v_start_dt, 'MI-MM-RRRR');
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
VSSL_BLS_JN.PORT_CD BL_PORT_CD,
VSSL_BLS_JN.MFST_TYPE MFST_TYPE,
CG1.RV_MEANING MFST_TYPE_NAME,
VSSL_BLS_JN.MFST_NBR MFST_NBR,
VSSL_BLS_JN.MFST_DT MFST_DT,
VSSL_BLS_JN.BL_SEQ BL_SEQ,
VSSL_BLS_JN.OWNER_NBR OWNER_NBR,
BL_OWNERS.OWNER_NAME OWNER_NAME,
VSSL_BLS_JN.BL_NBR BL_NBR,
VSSL_BLS_JN.BL_SHPMT_GNRL_DESC BL_SHPMT_GNRL_DESC,
VSSL_BLS_JN.BL_UNLD_DT BL_UNLD_DT,
VSSL_BLS_JN.BL_TOT_KG_WGT BL_TOT_KG_WGT,
JN_ORACLE_USER JN_ORACLE_USER,
SC_USERS.USR_ANAME USR_ANAME,
JN_DATETIME JN_DATETIME,
SD_PORTS.PORT_NAME PORT_NAME,
SUPP_TITLES.SUPP_TITLE_NM SUPP_TITLE_NM,
SUPP_LETR_NO SUPP_LETR_NO,
SUPP_LETR_DT SUPP_LETR_DT
FROM
VSSL_BLS_JN,
BL_OWNERS,
CG_REF_CODES CG1,
CG_REF_CODES CG2,
SC_USERS,
SD_PORTS,
SUPP_TITLES
WHERE
TO_CHAR(VSSL_BLS_JN.SUPP_LETR_DT,'RRRR-MM-MI') >= TO_CHAR(NVL(v_start_dt,VSSL_BLS_JN.SUPP_LETR_DT),'RRRR-MM-MI') AND
CG1.RV_DOMAIN = 'MFST_TYPES'
AND CG1.RV_LOW_VALUE = TO_CHAR(VSSL_BLS_JN.MFST_TYPE)
AND CG2.RV_DOMAIN = 'SHPMT_TYPE'
AND CG2.RV_LOW_VALUE = TO_CHAR(VSSL_BLS_JN.SHPMT_TYPE_CD)
AND VSSL_BLS_JN.PORT_CD = BL_OWNERS.PORT_CD (+)
AND VSSL_BLS_JN.MFST_TYPE = BL_OWNERS.MFST_TYPE (+)
AND VSSL_BLS_JN.MFST_NBR = BL_OWNERS.MFST_NBR (+)
AND VSSL_BLS_JN.MFST_DT = BL_OWNERS.MFST_DT (+)
AND VSSL_BLS_JN.OWNER_NBR = BL_OWNERS.OWNER_NBR (+)
AND SC_USERS.USER_ID = JN_ORACLE_USER
AND SD_PORTS.PORT_CD = SUPP_SRCE_CD
AND SUPP_TITLES.SUPP_TITLE_CD = VSSL_BLS_JN.SUPP_TITLE_CD
ORDER BY MFST_DT DESC,MFST_NBR,BL_SEQ,JN_DATETIME DESC,SUPP_LETR_DT DESC,JN_OPERATION)
        LOOP
            IF v_prev_bl IS NULL OR v_prev_bl <> q.BL_PORT_CD || '|' || q.MFST_TYPE || '|' || q.MFST_NBR || '|' || TO_CHAR (q.MFST_DT, 'YYYYMMDD') || '|' || q.BL_SEQ THEN
                IF v_prev_bl IS NOT NULL THEN
            FOR o IN c_owners (v_prev_bl_port, v_prev_bl_type, v_prev_bl_nbr, v_prev_bl_dt, v_prev_bl_seq)
            LOOP
                IF NOT v_owner_open THEN
                    IF v_open THEN dbms_lob.append (retVal, '</tbody></table>'); v_open := FALSE; END IF;
                    dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>المستخدم</th><th>جهة الخطاب</th><th>تاريخ الخطاب</th><th>جمرك الخطاب</th><th>رقم الخطاب</th><th>مالك البوليصة</th></tr></thead><tbody>');
                    v_owner_open := TRUE;
                END IF;
                dbms_lob.append (retVal, '<tr>' || HTML_CELL (o.OWNER_USR_ANAME, 'text-align:right;')
                    || HTML_CELL (o.OWNER_SUPP_TITLE_NM, 'text-align:right;') || HTML_CELL (TO_CHAR (o.OWNER_SUPP_LETR_DT, 'MI-MM-RRRR'))
                    || HTML_CELL (o.OWNER_PORT_NAME, 'text-align:right;') || HTML_CELL (o.OWNER_SUPP_LETR_NO)
                    || HTML_CELL (o.OWNER_OWNER_NAME, 'text-align:right;') || '</tr>');
            END LOOP;
            IF v_owner_open THEN dbms_lob.append (retVal, '</tbody></table>'); v_owner_open := FALSE; END IF;
                END IF;
                IF v_open THEN dbms_lob.append (retVal, '</tbody></table>'); v_open := FALSE; END IF;
                v_prev_bl := q.BL_PORT_CD || '|' || q.MFST_TYPE || '|' || q.MFST_NBR || '|' || TO_CHAR (q.MFST_DT, 'YYYYMMDD') || '|' || q.BL_SEQ;
                v_prev_bl_port := q.BL_PORT_CD; v_prev_bl_type := q.MFST_TYPE; v_prev_bl_nbr := q.MFST_NBR;
                v_prev_bl_dt := q.MFST_DT; v_prev_bl_seq := q.BL_SEQ;
                v_prev_letter := NULL;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-top:1px solid #0e0f50;"><tbody><tr><td>'
                    || LABEL_VALUE ('رقــم المانفيست :', TO_CHAR (q.MFST_NBR)) || '</td><td>'
                    || LABEL_VALUE ('تاريخ المانفيست :', TO_CHAR (q.MFST_DT, 'MI-MM-RRRR')) || '</td><td>'
                    || LABEL_VALUE ('نوع المانفيست :', q.MFST_TYPE_NAME) || '</td><td>'
                    || LABEL_VALUE ('مسلسل البوليصة :', TO_CHAR (q.BL_SEQ)) || '</td></tr></tbody></table>');
            END IF;
            IF v_prev_letter IS NULL OR v_prev_letter <> TO_CHAR (q.SUPP_LETR_DT, 'YYYYMMDD') || '|' || q.PORT_NAME || '|' || q.SUPP_TITLE_NM || '|' || q.SUPP_LETR_NO || '|' || q.JN_ORACLE_USER THEN
                IF v_open THEN dbms_lob.append (retVal, '</tbody></table>'); v_open := FALSE; END IF;
                v_prev_letter := TO_CHAR (q.SUPP_LETR_DT, 'YYYYMMDD') || '|' || q.PORT_NAME || '|' || q.SUPP_TITLE_NM || '|' || q.SUPP_LETR_NO || '|' || q.JN_ORACLE_USER;
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>المستخدم</th><th>جهة الخطاب</th><th>تاريخ الخطاب</th><th>جمرك الخطاب</th><th>رقم الخطاب</th></tr></thead><tbody><tr>'
                    || HTML_CELL (q.USR_ANAME, 'text-align:right;') || HTML_CELL (q.SUPP_TITLE_NM, 'text-align:right;')
                    || HTML_CELL (TO_CHAR (q.SUPP_LETR_DT, 'MI-MM-RRRR')) || HTML_CELL (q.PORT_NAME, 'text-align:right;')
                    || HTML_CELL (q.SUPP_LETR_NO) || '</tr></tbody></table>'
                    || '<table class="data" dir="rtl"><thead><tr><th>الرقم الأصلي للبوليصة</th><th>وصف البضاعة</th><th>مالك البوليصة</th><th>تاريخ التفريغ</th><th>وزن البضاعة</th></tr></thead><tbody>');
                v_open := TRUE;
            END IF;
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.BL_NBR) || HTML_CELL (q.BL_SHPMT_GNRL_DESC, 'text-align:right;')
                || HTML_CELL (q.OWNER_NAME, 'text-align:right;') || HTML_CELL (TO_CHAR (q.BL_UNLD_DT, 'MI-MM-RRRR'))
                || HTML_CELL (TO_CHAR (q.BL_TOT_KG_WGT, 'FM999,999,999,990.000')) || '</tr>');
        END LOOP;
        IF v_prev_bl IS NOT NULL THEN
            FOR o IN c_owners (v_prev_bl_port, v_prev_bl_type, v_prev_bl_nbr, v_prev_bl_dt, v_prev_bl_seq)
            LOOP
                IF NOT v_owner_open THEN
                    IF v_open THEN dbms_lob.append (retVal, '</tbody></table>'); v_open := FALSE; END IF;
                    dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>المستخدم</th><th>جهة الخطاب</th><th>تاريخ الخطاب</th><th>جمرك الخطاب</th><th>رقم الخطاب</th><th>مالك البوليصة</th></tr></thead><tbody>');
                    v_owner_open := TRUE;
                END IF;
                dbms_lob.append (retVal, '<tr>' || HTML_CELL (o.OWNER_USR_ANAME, 'text-align:right;')
                    || HTML_CELL (o.OWNER_SUPP_TITLE_NM, 'text-align:right;') || HTML_CELL (TO_CHAR (o.OWNER_SUPP_LETR_DT, 'MI-MM-RRRR'))
                    || HTML_CELL (o.OWNER_PORT_NAME, 'text-align:right;') || HTML_CELL (o.OWNER_SUPP_LETR_NO)
                    || HTML_CELL (o.OWNER_OWNER_NAME, 'text-align:right;') || '</tr>');
            END LOOP;
            IF v_owner_open THEN dbms_lob.append (retVal, '</tbody></table>'); v_owner_open := FALSE; END IF;
        END IF;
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
    END ARD_SPSS9202;
END SPSS9202_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS9202_ARD FOR LIB_APX_USR.SPSS9202_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS9202_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS9202_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS9202_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS9202_ARD TO CUSTOMS;
