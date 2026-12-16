-- =============================================================================
-- Package body: SPSS9210_ARD   (matches SPSS9210_ARD_spec.sql)   Version: 001
-- Layout of SPSS9210.rdf (landscape, right to left):
--   margin : port name (المنفذ), title V_TIT, report number / date + page
--   M_1 : الفترة من START_DT, الفترة الى END_DT
--   R_1 (G_PORT_CD): رقم المانفيست, نوع المانفيست, تاريخ المانفيست, رقم الحاوية, معلومات الاشتباه, تاريخ الاشتباه, نتيجة الوسائل الحية, نتيجة معاينة يدوية, نتيجة التحري والضبط, ملاحظات التحري, رقم البيان, نوع البيان, تاريخ البيان
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS9210_ARD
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

    -- CF_MFST_TYPE_NAME (RDF formula, verbatim; binds -> parameters)
    FUNCTION CF_MFST_TYPE_NAME (P_MFST_TYPE VARCHAR2) RETURN VARCHAR2 IS
      V_MFST_TYPE   VARCHAR2(1000);
    BEGIN
      SELECT RV_MEANING
        INTO V_MFST_TYPE
        FROM CUSTOMS.CG_REF_CODES
       WHERE RV_DOMAIN = 'MFST_TYPES'
         AND RV_LOW_VALUE = P_MFST_TYPE;
      RETURN V_MFST_TYPE;
    EXCEPTION
      WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
      RETURN NULL;
    END;

    -- CF_DOGS_RSLT (RDF formula, verbatim; binds -> parameters)
    FUNCTION CF_DOGS_RSLT (P_CNTNR_MRK VARCHAR2, P_PORT_CD NUMBER, P_MFST_TYPE NUMBER, P_MFST_NBR NUMBER, P_MFST_DT DATE, P_CNTNR_SEQ NUMBER) RETURN VARCHAR2 IS
      V_RESULT   VARCHAR2(2000);
    BEGIN
      SELECT CG.RV_MEANING
        INTO V_RESULT
        FROM vssl_cntnrs VC, vssl_cntnr_inspcts VCI, CG_REF_CODES CG
       WHERE VC.port_cd   = VCI.port_cd
         AND VC.mfst_type = VCI.mfst_type
         AND VC.mfst_nbr  = VCI.mfst_nbr
         AND VC.mfst_dt   = VCI.mfst_dt
         AND VC.cntnr_seq = VCI.cntnr_seq
         AND VC.CNTNR_MRK = P_CNTNR_MRK
         AND VC.port_cd   = P_PORT_CD
         AND VC.mfst_type = P_MFST_TYPE
         AND VC.mfst_nbr  = P_MFST_NBR
         AND VC.mfst_dt   = P_MFST_DT
         AND VC.cntnr_seq = P_CNTNR_SEQ
         AND VCI.INSPCT_ACTN_CD = 8
         AND CG.RV_DOMAIN = 'INSPCT_RESULTS'
         AND CG.RV_LOW_VALUE = VCI.INSPCT_RESULT_CD
         AND VCI.INSPCT_ACTN_SEQ = (SELECT MAX (vci1.inspct_actn_seq)
                                      FROM vssl_cntnr_inspcts vci1
                                     WHERE vci1.port_cd   = VCI.port_cd
                                       AND vci1.mfst_type = VCI.mfst_type
                                       AND vci1.mfst_nbr  = VCI.mfst_nbr
                                       AND vci1.mfst_dt   = VCI.mfst_dt
                                       AND vci1.cntnr_seq = VCI.cntnr_seq
                                       AND VCI1.INSPCT_ACTN_CD = 8);
      RETURN V_RESULT;
    EXCEPTION
      WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
      RETURN NULL;
    END;

    -- CF_INSPCT_RSLT (RDF formula, verbatim; binds -> parameters)
    FUNCTION CF_INSPCT_RSLT (P_CNTNR_MRK VARCHAR2, P_PORT_CD NUMBER, P_MFST_TYPE NUMBER, P_MFST_NBR NUMBER, P_MFST_DT DATE, P_CNTNR_SEQ NUMBER) RETURN VARCHAR2 IS
      V_RESULT   VARCHAR2(2000);
    BEGIN
      SELECT CG.RV_MEANING
        INTO V_RESULT
        FROM vssl_cntnrs VC, vssl_cntnr_inspcts VCI, CG_REF_CODES CG
       WHERE VC.port_cd   = VCI.port_cd
         AND VC.mfst_type = VCI.mfst_type
         AND VC.mfst_nbr  = VCI.mfst_nbr
         AND VC.mfst_dt   = VCI.mfst_dt
         AND VC.cntnr_seq = VCI.cntnr_seq
         AND VC.CNTNR_MRK = P_CNTNR_MRK
         AND VC.port_cd   = P_PORT_CD
         AND VC.mfst_type = P_MFST_TYPE
         AND VC.mfst_nbr  = P_MFST_NBR
         AND VC.mfst_dt   = P_MFST_DT
         AND VC.cntnr_seq = P_CNTNR_SEQ
         AND VCI.INSPCT_ACTN_CD = 2
         AND CG.RV_DOMAIN = 'INSPCT_RESULTS'
         AND CG.RV_LOW_VALUE = VCI.INSPCT_RESULT_CD
         AND VCI.INSPCT_ACTN_SEQ = (SELECT MAX (vci1.inspct_actn_seq)
                                      FROM vssl_cntnr_inspcts vci1
                                     WHERE vci1.port_cd   = VCI.port_cd
                                       AND vci1.mfst_type = VCI.mfst_type
                                       AND vci1.mfst_nbr  = VCI.mfst_nbr
                                       AND vci1.mfst_dt   = VCI.mfst_dt
                                       AND vci1.cntnr_seq = VCI.cntnr_seq
                                       AND VCI1.INSPCT_ACTN_CD = 2);
      RETURN V_RESULT;
    EXCEPTION
      WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
      RETURN NULL;
    END;

    -- CF_TAHARI_RSLT (RDF formula, verbatim; binds -> parameters)
    FUNCTION CF_TAHARI_RSLT (P_CNTNR_MRK VARCHAR2, P_PORT_CD NUMBER, P_MFST_TYPE NUMBER, P_MFST_NBR NUMBER, P_MFST_DT DATE, P_CNTNR_SEQ NUMBER) RETURN VARCHAR2 IS
      V_RESULT   VARCHAR2(2000);
    BEGIN
      SELECT CG.RV_MEANING
        INTO V_RESULT
        FROM vssl_cntnrs VC, vssl_cntnr_inspcts VCI, CG_REF_CODES CG
       WHERE VC.port_cd   = VCI.port_cd
         AND VC.mfst_type = VCI.mfst_type
         AND VC.mfst_nbr  = VCI.mfst_nbr
         AND VC.mfst_dt   = VCI.mfst_dt
         AND VC.cntnr_seq = VCI.cntnr_seq
         AND VC.CNTNR_MRK = P_CNTNR_MRK
         AND VC.port_cd   = P_PORT_CD
         AND VC.mfst_type = P_MFST_TYPE
         AND VC.mfst_nbr  = P_MFST_NBR
         AND VC.mfst_dt   = P_MFST_DT
         AND VC.cntnr_seq = P_CNTNR_SEQ
         AND VCI.INSPCT_ACTN_CD = 7
         AND CG.RV_DOMAIN = 'INSPCT_RESULTS'
         AND CG.RV_LOW_VALUE = VCI.INSPCT_RESULT_CD
         AND VCI.INSPCT_ACTN_SEQ = (SELECT MAX (vci1.inspct_actn_seq)
                                      FROM vssl_cntnr_inspcts vci1
                                     WHERE vci1.port_cd   = VCI.port_cd
                                       AND vci1.mfst_type = VCI.mfst_type
                                       AND vci1.mfst_nbr  = VCI.mfst_nbr
                                       AND vci1.mfst_dt   = VCI.mfst_dt
                                       AND vci1.cntnr_seq = VCI.cntnr_seq
                                       AND VCI1.INSPCT_ACTN_CD = 7);
      RETURN V_RESULT;
    EXCEPTION
      WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
      RETURN NULL;
    END;

    -- CF_DOGS_RMRKS (RDF formula, verbatim; binds -> parameters)
    FUNCTION CF_DOGS_RMRKS (P_CNTNR_MRK VARCHAR2, P_PORT_CD NUMBER, P_MFST_TYPE NUMBER, P_MFST_NBR NUMBER, P_MFST_DT DATE, P_CNTNR_SEQ NUMBER) RETURN VARCHAR2 IS
      V_RESULT   VARCHAR2(2000);
    BEGIN
      SELECT VCI.INSPCT_RMRKS
        INTO V_RESULT
        FROM vssl_cntnrs VC, vssl_cntnr_inspcts VCI
       WHERE VC.port_cd   = VCI.port_cd
         AND VC.mfst_type = VCI.mfst_type
         AND VC.mfst_nbr  = VCI.mfst_nbr
         AND VC.mfst_dt   = VCI.mfst_dt
         AND VC.cntnr_seq = VCI.cntnr_seq
         AND VC.CNTNR_MRK = P_CNTNR_MRK
         AND VC.port_cd   = P_PORT_CD
         AND VC.mfst_type = P_MFST_TYPE
         AND VC.mfst_nbr  = P_MFST_NBR
         AND VC.mfst_dt   = P_MFST_DT
         AND VC.cntnr_seq = P_CNTNR_SEQ
         AND VCI.INSPCT_ACTN_CD = 8
         AND VCI.INSPCT_ACTN_SEQ = (SELECT MAX (vci1.inspct_actn_seq)
                                      FROM vssl_cntnr_inspcts vci1
                                     WHERE vci1.port_cd   = VCI.port_cd
                                       AND vci1.mfst_type = VCI.mfst_type
                                       AND vci1.mfst_nbr  = VCI.mfst_nbr
                                       AND vci1.mfst_dt   = VCI.mfst_dt
                                       AND vci1.cntnr_seq = VCI.cntnr_seq
                                       AND VCI1.INSPCT_ACTN_CD = 8);
      RETURN V_RESULT;
    EXCEPTION
      WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
      RETURN NULL;
    END;

    FUNCTION ARD_SPSS9210 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB
    IS
        retVal                 CLOB;
        v_p_curr_port_cd   VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_start_dt         DATE := TO_DATE (TRIM (P_PARAMETER2), 'YYYY-MM-MI');   -- Hijri (TO_HIJRI of START_G_DT)
        v_end_dt           DATE := TO_DATE (TRIM (P_PARAMETER3), 'YYYY-MM-MI');   -- Hijri (TO_HIJRI of END_G_DT)
        v_p_module_name    VARCHAR2 (4000) := P_PARAMETER4;
        v_p_report_no      VARCHAR2 (4000) := P_PARAMETER5;
        v_port_name        VARCHAR2 (100);   -- CF_GET_PORT_NAME
    BEGIN
        DBMS_LOB.createtemporary (retVal, TRUE);

        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        v_p_module_name := 'تقرير الحاويات اشتباه أشعة وتم معاينتها تحري وضبط';   -- RDF F_1 source V_TIT (V_TITFormula)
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

        -- M_1: period line (RDF prints the Hijri START_DT / END_DT)
        dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                 || LABEL_VALUE ('الفترة من :', TO_CHAR (v_start_dt, 'MI-MM-YYYY'))
                                 || '&nbsp;&nbsp;' || LABEL_VALUE ('الفترة الى :', TO_CHAR (v_end_dt, 'MI-MM-YYYY'))
                                 || '</td></tr></tbody></table>');
        dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>رقم المانفيست</th><th>نوع المانفيست</th><th>تاريخ المانفيست</th><th>رقم الحاوية</th><th>معلومات الاشتباه</th><th>تاريخ الاشتباه</th><th>نتيجة الوسائل الحية</th><th>نتيجة معاينة يدوية</th><th>نتيجة التحري والضبط</th><th>ملاحظات التحري</th><th>رقم البيان</th><th>نوع البيان</th><th>تاريخ البيان</th></tr></thead><tbody>');
        FOR q IN (SELECT VC.PORT_CD,
         VC.CNTNR_MRK,
         VC.MFST_TYPE,
         VC.MFST_DT,
         VC.MFST_NBR,
         DC.DCLTN_ISN,
         DC.DCLTN_DT,
         DC.DCLTN_NBR,
         DC.DCLTN_TYPE_CD,
         DT.TYPE_NAME      ,
         VCI.INSPCT_RMRKS,
         VCI.INSPCT_ACTN_DATE,
         VC.CNTNR_SEQ
    FROM DECLARATIONS     DC,
         sea_dlvy_orders  SDO,
         sea_dlvy_items   SDI,
         vssl_bl_items    VBI,
         vssl_cntnrs      VC,
         vssl_cntnr_inspcts VCI,
         DCLTN_TYPES       DT
   WHERE     SDO.port_cd = v_p_curr_port_cd
         AND DC.DCLTN_DT BETWEEN v_start_dt AND v_end_dt
         AND TO_NUMBER (
                NVL (gnrl.get_customs_setting ('CNFRM_SSPCT_XRAY', 21), 0)) = 1
         AND DC.DCLTN_DT >
                TO_DATE (
                   NVL (GNRL.GET_CUSTOMS_SETTING ('CNFRM_SSPCT_XRAY_DT', 21),
                        '01-01-1450'),
                   'MI-MM-YYYY')
         AND SDO.PORT_CD = DC.PORT_CD
         AND SDO.DCLTN_ISN = DC.DCLTN_ISN
         AND SDO.port_cd = SDI.port_cd
         AND SDO.shpg_agnt_nbr = SDI.shpg_agnt_nbr
         AND SDO.do_nbr = SDI.do_nbr
         AND SDO.do_iss_dt = SDI.do_iss_dt
         AND SDI.mfst_port_cd = VBI.port_cd
         AND SDI.mfst_type = VBI.mfst_type
         AND SDI.mfst_nbr = VBI.mfst_nbr
         AND SDI.mfst_dt = VBI.mfst_dt
         AND SDI.bl_seq = VBI.bl_seq
         AND SDI.item_seq = VBI.item_seq
         AND VBI.port_cd = VC.port_cd
         AND VBI.mfst_type = VC.mfst_type
         AND VBI.mfst_nbr = VC.mfst_nbr
         AND VBI.mfst_dt = VC.mfst_dt
         AND VBI.cntnr_seq = VC.cntnr_seq
         AND VC.port_cd = VCI.port_cd
         AND VC.mfst_type = VCI.mfst_type
         AND VC.mfst_nbr = VCI.mfst_nbr
         AND VC.mfst_dt = VCI.mfst_dt
         AND VC.cntnr_seq = VCI.cntnr_seq
         AND DT.TYPE_ID = DC.DCLTN_TYPE_CD
         AND (VCI.INSPCT_ACTN_CD = 1 AND VCI.INSPCT_RESULT_CD = 2)
         AND EXISTS
                (SELECT *
                   FROM vssl_cntnrs VC1, vssl_cntnr_inspcts VCI1
                  WHERE     VC1.port_cd = VCI1.port_cd
                        AND VC1.mfst_type = VCI1.mfst_type
                        AND VC1.mfst_nbr = VCI1.mfst_nbr
                        AND VC1.mfst_dt = VCI1.mfst_dt
                        AND VC1.cntnr_seq = VCI1.cntnr_seq
                        AND VC.port_cd = VC1.port_cd
                        AND VC.mfst_type = VC1.mfst_type
                        AND VC.mfst_nbr = VC1.mfst_nbr
                        AND VC.mfst_dt = VC1.mfst_dt
                        AND VC.cntnr_seq = VC1.cntnr_seq
                        AND VCI1.INSPCT_ACTN_CD = 8)
         AND EXISTS
                (SELECT *
                   FROM vssl_cntnrs VC1, vssl_cntnr_inspcts VCI1
                  WHERE     VC1.port_cd = VCI1.port_cd
                        AND VC1.mfst_type = VCI1.mfst_type
                        AND VC1.mfst_nbr = VCI1.mfst_nbr
                        AND VC1.mfst_dt = VCI1.mfst_dt
                        AND VC1.cntnr_seq = VCI1.cntnr_seq
                        AND VC.port_cd = VC1.port_cd
                        AND VC.mfst_type = VC1.mfst_type
                        AND VC.mfst_nbr = VC1.mfst_nbr
                        AND VC.mfst_dt = VC1.mfst_dt
                        AND VC.cntnr_seq = VC1.cntnr_seq
                        AND VCI1.INSPCT_ACTN_CD = 7)
ORDER BY 6)
        LOOP
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (TO_CHAR (q.MFST_NBR))
                || HTML_CELL (CF_MFST_TYPE_NAME (q.MFST_TYPE))
                || HTML_CELL (TO_CHAR (q.MFST_DT, 'DD-MM-YYYY'))
                || HTML_CELL (q.CNTNR_MRK)
                || HTML_CELL (q.INSPCT_RMRKS)
                || HTML_CELL (TO_CHAR (q.INSPCT_ACTN_DATE, 'DD-MM-YYYY'))
                || HTML_CELL (CF_DOGS_RSLT (q.CNTNR_MRK, q.PORT_CD, q.MFST_TYPE, q.MFST_NBR, q.MFST_DT, q.CNTNR_SEQ))
                || HTML_CELL (CF_INSPCT_RSLT (q.CNTNR_MRK, q.PORT_CD, q.MFST_TYPE, q.MFST_NBR, q.MFST_DT, q.CNTNR_SEQ))
                || HTML_CELL (CF_TAHARI_RSLT (q.CNTNR_MRK, q.PORT_CD, q.MFST_TYPE, q.MFST_NBR, q.MFST_DT, q.CNTNR_SEQ))
                || HTML_CELL (CF_DOGS_RMRKS (q.CNTNR_MRK, q.PORT_CD, q.MFST_TYPE, q.MFST_NBR, q.MFST_DT, q.CNTNR_SEQ))
                || HTML_CELL (TO_CHAR (q.DCLTN_NBR))
                || HTML_CELL (q.TYPE_NAME)
                || HTML_CELL (TO_CHAR (q.DCLTN_DT, 'DD-MM-YYYY')) || '</tr>');
        END LOOP;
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
    END ARD_SPSS9210;
END SPSS9210_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS9210_ARD FOR LIB_APX_USR.SPSS9210_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS9210_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS9210_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS9210_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS9210_ARD TO CUSTOMS;
