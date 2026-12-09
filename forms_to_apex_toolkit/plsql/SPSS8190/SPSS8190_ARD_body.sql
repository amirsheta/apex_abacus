-- =============================================================================
-- Package body: SPSS8190_ARD   (matches SPSS8190_ARD_spec.sql)   Version: 001
-- Layout of SPSS8190.rdf (Landscape, right to left):
--   margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name (V_PORT_NAME_SEC1), التاريخ /
--            المرفقات / الرقم, title B_31 + CF_TITLE, خلال الفترة من تاريخ / الموافق / إلى تاريخ / الموافق,
--            footer رقم التقرير / تاريخه هـ / م + page
--   G_PORT_CD1 (manifest): مسلسل, رقم الطريق, التاريخ, اسم البـاخرة, رقم الرحلة, تاريخ الوصول, تاريخ التفريع, نوع المنافيست, حالة المنافيست, الوكيل الملاحي, رسالة المطابقة
--   G_MFST_DT (agent): رمز وكيل شحن, اسم وكيل الشحن, اجمالي عدد بوالص, بوالص - زيادة, بوالص - نقص, بوالص مسجلة, إجمالي عدد الحاويات, حاويات مسجلة
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8190_ARD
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

    FUNCTION ARD_SPSS8190 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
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
        v_p_mfst_type          VARCHAR2 (100) := P_PARAMETER4;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER5;
        v_p_module_name        VARCHAR2 (4000) := 'تقرير المانفيستات المسجلة';   -- B_31 (عنوان ثابت في الـ RDF)
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_cf_title             VARCHAR2 (200);   -- CF_TITLE
        v_counter              NUMBER := 0;      -- CUONTER
        v_prev_mfst            VARCHAR2 (4000);  -- G_PORT_CD1 اللي فات (break)
    BEGIN
        DBMS_LOB.createtemporary (retVal, TRUE);

        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        -- CF_TITLE
        IF v_p_mfst_type IS NOT NULL THEN
            SELECT '[' || MAX (RV_MEANING) || ']' INTO v_cf_title FROM CG_REF_CODES
             WHERE RV_DOMAIN = 'MFST_TYPES' AND RV_LOW_VALUE = v_p_mfst_type;
        ELSE
            v_cf_title := '[جميع أنواع المانفيست]';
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
      <p style="text-align:center;margin:2px;"><span style="color:#0e0f50;font-size:12px;">' || APEX_ESCAPE.HTML (v_cf_title) || '</span></p>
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

        -- خلال الفترة: هجري + الموافق ميلادي (G_START_DT / G_END_DATE = HIJDATE.TO_GREG)
        dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                 || LABEL_VALUE ('خلال الفترة من تاريخ:', TO_CHAR (v_start_dt, 'MI-MM-YYYY')) || '</td><td>'
                                 || LABEL_VALUE ('الموافق/', TO_CHAR (HIJDATE_DB.TO_GREG (v_start_dt), 'DD-MM-YYYY')) || '</td><td>'
                                 || LABEL_VALUE ('إلى تاريخ:', TO_CHAR (v_end_dt, 'MI-MM-YYYY')) || '</td><td>'
                                 || LABEL_VALUE ('الموافق/', TO_CHAR (HIJDATE_DB.TO_GREG (v_end_dt), 'DD-MM-YYYY'))
                                 || '</td></tr></tbody></table>');
        dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>مسلسل</th><th>رقم الطريق</th><th>التاريخ</th><th>اسم البـاخرة</th><th>رقم الرحلة</th><th>تاريخ الوصول</th><th>تاريخ التفريع</th><th>نوع المنافيست</th><th>حالة المنافيست</th><th>الوكيل الملاحي</th><th>رسالة المطابقة</th></tr></thead><tbody>');
        -- Q_1 من الـ RDF (أعمدة الـ layout)، نفس الـ FROM / WHERE؛ الـ formulas scalar subqueries
        FOR q IN (SELECT VM.PORT_CD PORT_CD1,
                         VM.MFST_NBR MFST_NBR1,
                         VM.MFST_DT MFST_DT1,
                         VM.MFST_TYPE MFST_TYPE1,
                         '  ' || SHP.VSSL_ARBC_NAME VSSL_ARBC_NAME,
                         VM.VYG_NBR VYG_NBR,
                         VM.ARRVL_DT ARRVL_DT,
                         VM.UNLD_DT UNLD_DT,
                         '  ' || SHAG.AGNT_ARBC_NAME AGNT_ARBC_NAME,
                         (SELECT MAX (CG.RV_MEANING) FROM CG_REF_CODES CG
                           WHERE CG.RV_DOMAIN = 'MFST_STATUS' AND CG.RV_LOW_VALUE = TO_CHAR (VM.MFST_STG_CD)) MFST_STATUS,
                         (SELECT MAX (CG.RV_MEANING) FROM CG_REF_CODES CG
                           WHERE CG.RV_DOMAIN = 'MFST_TYPES' AND CG.RV_LOW_VALUE = TO_CHAR (MF.MFST_TYPE)) MFST_TYPE_MEAN,
                         MSG_HDRS.MSG_ID MSG_ID,
                         L_SHAG.SHPG_AGNT_NBR L_SHAG_SHPG_AGNT_NBR,
                         L_SHAG.AGNT_ARBC_NAME L_SHAG_AGNT_ARBC_NAME,
                         MF.AGNT_TOT_BLS AGNT_TOT_BLS,
                         MF.EXCESS_BLS EXCESS_BLS,
                         MF.SHORTAGE_BLS SHORTAGE_BLS,
                         MF.AGNT_TOT_CNTNRS AGNT_TOT_CNTNRS,
                         (SELECT COUNT (VB.BL_SEQ) FROM VSSL_BLS VB
                           WHERE VB.MFST_NBR = MF.MFST_NBR AND VB.MFST_TYPE = MF.MFST_TYPE AND VB.MFST_DT = VM.MFST_DT
                             AND VB.PORT_CD = MF.PORT_CD AND VB.SHPG_AGNT_NBR = L_SHAG.SHPG_AGNT_NBR) CF_ACTL_BLS,
                         (SELECT COUNT (VC.CNTNR_SEQ) FROM VSSL_CNTNRS VC
                           WHERE VC.MFST_NBR = MF.MFST_NBR AND VC.MFST_TYPE = MF.MFST_TYPE AND VC.MFST_DT = VM.MFST_DT
                             AND VC.PORT_CD = MF.PORT_CD AND VC.SHPG_AGNT_NBR = L_SHAG.SHPG_AGNT_NBR) CF_ACTL_CNTNRS
                    FROM SHIPS SHP,
                         SHPG_AGNTS SHAG,
                         VSSL_MFSTS VM,
                         SHPG_AGNTS L_SHAG,
                         MFST_FRAMES MF,
                         MSG_HDRS
                   WHERE VM.SHPG_AGNT_NBR = SHAG.SHPG_AGNT_NBR AND
                         VM.PORT_CD = SHP.PORT_CD AND
                         VM.SHIP_CD = SHP.SHIP_CD AND
                         VM.PORT_CD = MF.PORT_CD AND
                         VM.MFST_TYPE = MF.MFST_TYPE AND
                         VM.MFST_NBR = MF.MFST_NBR AND
                         VM.MFST_DT = MF.MFST_DT AND
                         MSG_HDRS.PORT_CD (+) = VM.PORT_CD AND
                         MSG_HDRS.MFST_TYPE (+) = VM.MFST_TYPE AND
                         MSG_HDRS.MFST_NBR (+) = VM.MFST_NBR AND
                         MSG_HDRS.MFST_DT (+) = VM.MFST_DT AND
                         MSG_HDRS.MSG_TYPE (+) = 'SEACRR' AND
                         MF.SHPG_AGNT_NBR = L_SHAG.SHPG_AGNT_NBR AND
                         TO_CHAR (VM.MFST_DT, 'YYYY-MM-MI') BETWEEN TO_CHAR (v_start_dt, 'YYYY-MM-MI')
                                                                AND TO_CHAR (v_end_dt, 'YYYY-MM-MI') AND
                         VM.MFST_TYPE = NVL (v_p_mfst_type, VM.MFST_TYPE)
                   ORDER BY VM.MFST_DT, VM.MFST_NBR, VM.PORT_CD, VM.MFST_TYPE, MSG_HDRS.MSG_ID, MF.SHPG_AGNT_NBR)
        LOOP
            -- G_PORT_CD1: break on the manifest (+ its SEACRR message)
            IF v_prev_mfst IS NULL OR v_prev_mfst <> q.PORT_CD1 || '|' || q.MFST_TYPE1 || '|' || q.MFST_NBR1 || '|'
                                                     || TO_CHAR (q.MFST_DT1, 'YYYYMMDDHH24MISS') || '|' || q.MSG_ID THEN
                IF v_prev_mfst IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table></td></tr>');
                END IF;
                v_prev_mfst := q.PORT_CD1 || '|' || q.MFST_TYPE1 || '|' || q.MFST_NBR1 || '|'
                               || TO_CHAR (q.MFST_DT1, 'YYYYMMDDHH24MISS') || '|' || q.MSG_ID;
                v_counter := v_counter + 1;
                dbms_lob.append (retVal, '<tr style="font-weight:bold;">' || HTML_CELL (v_counter) || HTML_CELL (q.MFST_NBR1)
                                         || HTML_CELL (TO_CHAR (q.MFST_DT1, 'MI-MM-YYYY'))
                                         || HTML_CELL (q.VSSL_ARBC_NAME, 'text-align:right;') || HTML_CELL (q.VYG_NBR)
                                         || HTML_CELL (TO_CHAR (q.ARRVL_DT, 'MI-MM-YYYY'))
                                         || HTML_CELL (TO_CHAR (q.UNLD_DT, 'MI-MM-YYYY'))
                                         || HTML_CELL (q.MFST_TYPE_MEAN) || HTML_CELL (q.MFST_STATUS)
                                         || HTML_CELL (q.AGNT_ARBC_NAME, 'text-align:right;') || HTML_CELL (q.MSG_ID) || '</tr>');
                dbms_lob.append (retVal, '<tr><td colspan="11"><table class="data" dir="rtl"><thead><tr><th>رمز وكيل شحن</th><th>اسم وكيل الشحن</th><th>اجمالي عدد بوالص</th><th>بوالص - زيادة</th><th>بوالص - نقص</th><th>بوالص مسجلة</th><th>إجمالي عدد الحاويات</th><th>حاويات مسجلة</th></tr></thead><tbody>');
            END IF;
            -- G_MFST_DT: one shipping agent of the manifest (MFST_FRAMES)
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.L_SHAG_SHPG_AGNT_NBR)
                                     || HTML_CELL (q.L_SHAG_AGNT_ARBC_NAME, 'text-align:right;')
                                     || HTML_CELL (q.AGNT_TOT_BLS) || HTML_CELL (q.EXCESS_BLS) || HTML_CELL (q.SHORTAGE_BLS)
                                     || HTML_CELL (q.CF_ACTL_BLS) || HTML_CELL (q.AGNT_TOT_CNTNRS)
                                     || HTML_CELL (q.CF_ACTL_CNTNRS) || '</tr>');
        END LOOP;
        IF v_prev_mfst IS NOT NULL THEN
            dbms_lob.append (retVal, '</tbody></table></td></tr>');
        END IF;
        dbms_lob.append (retVal, '</tbody></table>');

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
    END ARD_SPSS8190;
END SPSS8190_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8190_ARD FOR LIB_APX_USR.SPSS8190_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8190_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8190_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8190_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8190_ARD TO CUSTOMS;
