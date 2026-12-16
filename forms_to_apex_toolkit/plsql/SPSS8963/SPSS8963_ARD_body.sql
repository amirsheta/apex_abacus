-- =============================================================================
-- Package body: SPSS8963_ARD   (matches SPSS8963_ARD_spec.sql)   Version: 001
-- Layout of SPSS8963.rdf (right to left):
--   margin : port name, title P_MODULE_NAME + V_NAME, report number / date + page
--   G_SAMA_REVS row: CF_2 (اليوم), CF_1 (عدد الحاويات); rows with CF_1 = 0 hidden
--   إجمالي عدد الحاويات التي تم فحصها بالأشعة : CS_ALL
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8963_ARD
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

    -- CF_1Formula (RDF formula, verbatim; :ORD -> parameter)
    FUNCTION CF_1Formula (P_ORD VARCHAR2) RETURN NUMBER IS
    XBUF NUMBER := 0;
    begin
    SELECT COUNT(*) INTO XBUF 
    FROM  VSSL_CNTNR_INSPCTS
    WHERE
    INSPCT_ACTN_CD = 1 AND
    INSPCT_ACTN_TIME BETWEEN TO_DATE(P_ORD||' 06','YYYY-MM-DD HH24') AND TO_DATE(P_ORD||' 06','YYYY-MM-DD HH24') + 1;
      RETURN (XBUF);
    EXCEPTION
    	WHEN OTHERS THEN RETURN (0);
    end;

    -- CF_2Formula (RDF formula; HIJDATE.TO_HIJRI -> HIJDATE_DB.TO_HIJRI of the Gregorian day)
    FUNCTION CF_2Formula (P_ORD VARCHAR2) RETURN VARCHAR2 IS
    XBUF VARCHAR2(2000) := ' ';
    HIJ_DT DATE;
    begin
    HIJ_DT := HIJDATE_DB.TO_HIJRI (TO_DATE (P_ORD, 'YYYY-MM-DD'));
    XBUF := TO_CHAR(HIJ_DT,'MI-MM-YYYY');
      RETURN (XBUF);
    EXCEPTION
    	WHEN OTHERS THEN RETURN (P_ORD);
    end;

    -- CF_END_DTFormula (RDF formula, verbatim; :END_DT -> parameter)
    FUNCTION CF_END_DTFormula (P_END_DT DATE) RETURN DATE IS
    XBUF DATE;
    begin
    XBUF := HIJDATE_DB.ADD_HIJ_DAYS(P_END_DT , 1) ;
    IF  XBUF >  HIJDATE_DB.Cur_Hij_Date THEN
    		XBUF := HIJDATE_DB.Cur_Hij_Date;
    END IF;
      RETURN(XBUF); 
    end;

    -- V_NAMEFormula (RDF formula, verbatim; :START_DT / :CF_END_DT -> parameters)
    FUNCTION V_NAMEFormula (P_START_DT DATE, P_CF_END_DT DATE) RETURN VARCHAR2 IS
    begin
      IF P_START_DT IS NOT NULL THEN
      	RETURN ('من الساعة السادسة صباحاً بتاريخ : ' ||TO_CHAR(P_START_DT,'MI-MM-YYYY') ||
      	       ' إلى الساعة السادسة صباحاً بتاريخ : '||TO_CHAR(P_CF_END_DT,'MI-MM-YYYY'));
      ELSE
      	RETURN(NULL);
      END IF ;
    end;

    FUNCTION ARD_SPSS8963 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB
    IS
        retVal                 CLOB;
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_start_dt             DATE := TO_DATE (TRIM (P_PARAMETER2), 'YYYY-MM-MI');   -- Hijri START_DT
        v_end_dt               DATE := TO_DATE (TRIM (P_PARAMETER3), 'YYYY-MM-MI');   -- Hijri END_DT
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER4;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER5;
        v_start_dt_g           DATE;             -- START_DT_G (BeforeReport)
        v_end_dt_g             DATE;             -- END_DT_G (BeforeReport)
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_title                VARCHAR2 (500);   -- V_NAME
        v_cf_1                 NUMBER;           -- CF_1
        v_cs_all               NUMBER := 0;      -- CS_ALL sum CF_1
    BEGIN
        DBMS_LOB.createtemporary (retVal, TRUE);

        -- BeforeReport (verbatim; HIJDATE.TO_GREG -> HIJDATE_DB.TO_GREG)
        v_end_dt_g := HIJDATE_DB.TO_GREG (v_end_dt);
        v_end_dt_g := v_end_dt_g + 1;
        IF TO_CHAR (v_end_dt_g, 'YYYYMMDD') >= TO_CHAR (SYSDATE, 'YYYYMMDD') THEN
            v_end_dt_g := SYSDATE - 1;
        END IF;
        v_start_dt_g := HIJDATE_DB.TO_GREG (v_start_dt);
        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        v_title := V_NAMEFormula (v_start_dt, CF_END_DTFormula (v_end_dt));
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
   size: A4 portrait;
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

        dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>اليوم</th><th>عدد الحاويات</th></tr></thead><tbody>');
        FOR q IN (SELECT 	DISTINCT TO_CHAR(VCI.INSPCT_ACTN_TIME,'YYYY-MM-DD')  ORD
FROM  	VSSL_CNTNR_INSPCTS VCI
WHERE 	VCI.INSPCT_ACTN_CD = 1 AND
	VCI.INSPCT_ACTN_TIME BETWEEN v_start_dt_g AND v_end_dt_g
ORDER BY TO_CHAR(VCI.INSPCT_ACTN_TIME,'YYYY-MM-DD'))
        LOOP
            v_cf_1   := CF_1Formula (q.ORD);
            v_cs_all := v_cs_all + NVL (v_cf_1, 0);
            IF NVL (v_cf_1, 0) > 0 THEN   -- R_G_SAMA_REVSFormatTrigger
                dbms_lob.append (retVal, '<tr>' || HTML_CELL (CF_2Formula (q.ORD))
                    || HTML_CELL (TO_CHAR (v_cf_1, 'FM999G999G999G990')) || '</tr>');
            END IF;
        END LOOP;
        dbms_lob.append (retVal, '<tr style="font-weight:bold;">' || HTML_CELL ('إجمالي عدد الحاويات التي تم فحصها بالأشعة :')
            || HTML_CELL (TO_CHAR (v_cs_all, 'FM999G999G999G990')) || '</tr>');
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
    END ARD_SPSS8963;
END SPSS8963_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8963_ARD FOR LIB_APX_USR.SPSS8963_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8963_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8963_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8963_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8963_ARD TO CUSTOMS;
