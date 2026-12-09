-- =============================================================================
-- Package body: SPSS8280_ARD   (matches SPSS8280_ARD_spec.sql)   Version: 001
-- Layout of SPSS8280.rdf (right to left):
--   margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name, title P_MODULE_NAME, V_NAME,
--            footer رقم التقرير + page
--   G_VYG_NBR3 (voyage): رقم الرحلة, تاريخها, تاريخ الوصول, تاريخ التفريغ, نوع الحاوية (CF_1), نوع الإرسالية
--            (CF_SHPMT_TYPE)
--   G_CNTNR_MRK (containers): م (CS_1), رقم الحاوية
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8280_ARD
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

    -- V_NAMEFormula من الـ RDF: نص الفترة
    function V_NAMEFormula (START_DT DATE, END_DT DATE) return VARCHAR2 is
    begin
      IF V_NAMEFormula.START_DT IS NOT NULL THEN
      	RETURN (' خلال الفترة من تاريخ '||TO_CHAR(V_NAMEFormula.START_DT,'MI-MM-YYYY') || '  الى تاريخ '||TO_CHAR(V_NAMEFormula.END_DT,'MI-MM-YYYY'));
      ELSE
      	RETURN(NULL);
      END IF;
    end;

    -- CF_1Formula من الـ RDF: نوع الحاوية المختار
    function CF_1Formula (P_CNTNR_TYPE_CD VARCHAR2) return VARCHAR2 is
    V_TYPE VARCHAR2(1000);
    begin
      IF CF_1Formula.P_CNTNR_TYPE_CD = '1' THEN
      	V_TYPE:='حاوية عشرين قدم';
      ELSIF CF_1Formula.P_CNTNR_TYPE_CD = '2' THEN
      	V_TYPE:='حاوية أربعين قدم';
      ELSE
      	V_TYPE:='الجميع';
      END IF;
      RETURN(V_TYPE);
    end;

    -- CF_SHPMT_TYPEFormula من الـ RDF: معنى نوع الإرسالية
    function CF_SHPMT_TYPEFormula (P_SHPMT_TYPE_CD VARCHAR2) return VARCHAR2 is
    V_DESC VARCHAR2(170);
    begin
      IF CF_SHPMT_TYPEFormula.P_SHPMT_TYPE_CD IS NULL THEN
        RETURN(NULL);
      END IF;
      SELECT S.RV_MEANING
      INTO   V_DESC
      FROM   CG_REF_CODES S
      WHERE  S.RV_DOMAIN LIKE 'CNTNR_SHPMT_TYPE'
      AND    S.RV_LOW_VALUE = CF_SHPMT_TYPEFormula.P_SHPMT_TYPE_CD;
      RETURN (V_DESC);
    EXCEPTION
    	WHEN NO_DATA_FOUND THEN
    	RETURN(NULL);
    end;

    FUNCTION ARD_SPSS8280 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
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
                           P_PARAMETER12  IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB
    IS
        retVal                 CLOB;
        v_p_curr_port_cd2      VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_flag_dt              VARCHAR2 (10) := TRIM (P_PARAMETER2);
        v_start_dt             DATE := TO_DATE (P_PARAMETER3, 'YYYY-MM-MI');
        v_end_dt               DATE := TO_DATE (P_PARAMETER4, 'YYYY-MM-MI');
        v_p_vyg_dt             DATE := TO_DATE (P_PARAMETER5, 'YYYY-MM-MI');
        v_p_vyg_nbr            VARCHAR2 (100) := TRIM (P_PARAMETER6);
        v_p_shpg_agnt_nbr      VARCHAR2 (100) := TRIM (P_PARAMETER7);
        v_p_cntnr_type_cd      VARCHAR2 (10) := TRIM (P_PARAMETER8);
        v_p_shpmt_type_cd      VARCHAR2 (100) := TRIM (P_PARAMETER9);
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER10);
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER11;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER12;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_prev_vyg             VARCHAR2 (4000);  -- G_VYG_NBR3 اللي فات (break)
        v_key                  VARCHAR2 (4000);
        v_seq                  PLS_INTEGER := 0;  -- CS_1 (count reset G_VYG_NBR3)
        v_type_text            VARCHAR2 (1000);   -- CF_1
        v_shpmt_text           VARCHAR2 (170);    -- CF_SHPMT_TYPE
    BEGIN
        DBMS_LOB.createtemporary (retVal, TRUE);

        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        v_type_text := CF_1Formula (v_p_cntnr_type_cd);
        v_shpmt_text := CF_SHPMT_TYPEFormula (v_p_shpmt_type_cd);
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
      <p style="text-align:center;margin:2px;"><span style="color:#0e0f50;font-size:12px;">' || APEX_ESCAPE.HTML (V_NAMEFormula (v_start_dt, v_end_dt)) || '</span></p>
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

        -- Q_1 من الـ RDF (DISTINCT)، نفس الـ FROM / WHERE + &P_ADD_WHERE
        FOR q IN (SELECT DISTINCT STL.VYG_NBR VYG_NBR3, STL.VYG_DT VYG_DT2, VC.CNTNR_MRK CNTNR_MRK,
                         STL.VYG_ARVL_DT VYG_ARVL_DT, STL.VYG_UNLD_DT VYG_UNLD_DT
                    FROM CNTNR_TYPES CT, SHPMTS_TRNFR_LETRS STL, SHPMTS_TRNFR_MFSTS TVM, VSSL_CNTNRS VC,
                         VSSL_BL_ITEMS VBI, SHPMTS_TRNFR_ITEMS STI
                   WHERE STI.SRCE_PORT_CD = TVM.SRCE_PORT_CD AND STI.VYG_MFST_NBR = TVM.VYG_MFST_NBR AND
                         STI.VYG_MFST_DT = TVM.VYG_MFST_DT AND TVM.SRCE_PORT_CD = STL.SRCE_PORT_CD AND
                         TVM.VYG_NBR = STL.VYG_NBR AND TVM.VYG_DT = STL.VYG_DT AND
                         STI.SRCE_PORT_CD = VBI.PORT_CD AND STI.MFST_TYPE = VBI.MFST_TYPE AND
                         STI.VSSL_MFST_NBR = VBI.MFST_NBR AND STI.VSSL_MFST_DT = VBI.MFST_DT AND
                         STI.BL_SEQ = VBI.BL_SEQ AND STI.BL_ITEM_SEQ = VBI.ITEM_SEQ AND
                         VBI.PORT_CD = VC.PORT_CD AND VBI.MFST_TYPE = VC.MFST_TYPE AND VBI.MFST_NBR = VC.MFST_NBR AND
                         VBI.MFST_DT = VC.MFST_DT AND VBI.CNTNR_SEQ = VC.CNTNR_SEQ AND
                         CT.CNTNR_TYPE_CD = VC.CNTNR_TYPE_CD AND
                         (VC.SHPG_AGNT_NBR = v_p_shpg_agnt_nbr OR v_p_shpg_agnt_nbr IS NULL) AND
                         TVM.SRCE_PORT_CD = v_p_curr_port_cd2 AND
                         (TVM.VYG_NBR = v_p_vyg_nbr OR v_p_vyg_nbr IS NULL) AND
                         (VC.SHPMT_TYPE_CD = v_p_shpmt_type_cd OR v_p_shpmt_type_cd IS NULL) AND
                         (   (v_p_cntnr_type_cd = '1' AND VC.CNTNR_TYPE_CD IN (11, 14, 21, 22, 23, 24, 33))
                          OR (v_p_cntnr_type_cd = '2' AND VC.CNTNR_TYPE_CD IN (12, 15, 25, 26, 27, 28, 29, 30, 31))
                          OR v_p_cntnr_type_cd IS NULL) AND
                         -- &P_ADD_WHERE (CHECK_VAL)
                         (   (v_flag_dt = '1' AND TO_CHAR (TVM.VYG_DT, 'YYYY-MM-MI') = TO_CHAR (v_p_vyg_dt, 'YYYY-MM-MI'))
                          OR (v_flag_dt = '0' AND TO_CHAR (TVM.VYG_DT, 'YYYY-MM-MI') >= TO_CHAR (v_start_dt, 'YYYY-MM-MI')
                                              AND TO_CHAR (TVM.VYG_DT, 'YYYY-MM-MI') <= TO_CHAR (v_end_dt, 'YYYY-MM-MI')))
                   ORDER BY STL.VYG_DT, STL.VYG_NBR, STL.VYG_ARVL_DT, STL.VYG_UNLD_DT, VC.CNTNR_MRK)
        LOOP
            -- G_VYG_NBR3 (voyage)
            v_key := q.VYG_NBR3 || '|' || TO_CHAR (q.VYG_DT2, 'YYYYMMDDHH24MISS') || '|'
                     || TO_CHAR (q.VYG_ARVL_DT, 'YYYYMMDDHH24MISS') || '|' || TO_CHAR (q.VYG_UNLD_DT, 'YYYYMMDDHH24MISS');
            IF v_prev_vyg IS NULL OR v_prev_vyg <> v_key THEN
                IF v_prev_vyg IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_vyg := v_key;
                v_seq := 0;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:2px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('رقم الرحلة :', q.VYG_NBR3) || '</td><td>'
                                         || LABEL_VALUE ('تاريخها :', TO_CHAR (q.VYG_DT2, 'MI-MM-RRRR')) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ الوصول :', TO_CHAR (q.VYG_ARVL_DT, 'MI-MM-RRRR')) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ التفريغ :', TO_CHAR (q.VYG_UNLD_DT, 'MI-MM-RRRR')) || '</td></tr><tr><td colspan="2">'
                                         || LABEL_VALUE ('نوع الحاوية :', v_type_text) || '</td><td colspan="2">'
                                         || LABEL_VALUE ('نوع الإرسالية :', v_shpmt_text) || '</td></tr></tbody></table>');
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>م</th><th>رقم الحاوية</th></tr></thead><tbody>');
            END IF;
            -- G_CNTNR_MRK (one container)
            v_seq := v_seq + 1;
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (v_seq) || HTML_CELL (q.CNTNR_MRK) || '</tr>');
        END LOOP;
        IF v_prev_vyg IS NOT NULL THEN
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
    END ARD_SPSS8280;
END SPSS8280_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8280_ARD FOR LIB_APX_USR.SPSS8280_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8280_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8280_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8280_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8280_ARD TO CUSTOMS;
