-- =============================================================================
-- Package body: SPSS8968_ARD   (matches SPSS8968_ARD_spec.sql)   Version: 001
-- Layout of SPSS8968.rdf (right to left):
--   margin : port name, title P_MODULE_NAME, report number / date + page
--   M_1 : رقم المانفيست P_MFST_NBR, من تاريخ فحص P_FROM_INSPCT_DATE, إلى تاريخ فحص P_TO_INSPCT_DATE
--   R_1 (G_Mfst_Port_Cd): رقم الحاوية, رقم المانفيست, تاريخ المانفيست, رقم البيان, تاريخ البيان, تاريخ آخر فحص, رقم البوليصة
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8968_ARD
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

    -- CF_LAST_INSPCT_DTFormula (RDF formula, verbatim; binds -> parameters)
    FUNCTION CF_LAST_INSPCT_DTFormula (P_CURR_PORT_CD VARCHAR2, P_MFST_TYPE NUMBER, P_MFST_NBR NUMBER, P_MFST_DT DATE, P_CNTNR_SEQ NUMBER) RETURN DATE IS
      V_INSPCT_DT    DATE;
    BEGIN
      SELECT MAX(Inspct_Actn_Date)
        INTO V_INSPCT_DT
        FROM VSSL_CNTNR_INSPCTS
       WHERE Port_Cd       = P_CURR_PORT_CD
         AND Mfst_Type     = P_MFST_TYPE
         AND Mfst_Nbr      = P_MFST_NBR
         AND Mfst_Dt       = P_MFST_DT
         AND Cntnr_Seq     = P_CNTNR_SEQ
         AND Inspct_Actn_Cd   = 1
         AND Inspct_Result_Cd = 4;
      RETURN V_INSPCT_DT;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
      RETURN NULL;
    END;

    -- CF_DCLTN_DTFormula (RDF formula, verbatim; binds -> parameters)
    FUNCTION CF_DCLTN_DTFormula (P_CURR_PORT_CD VARCHAR2, P_DCLTN_ISN NUMBER) RETURN DATE IS
      V_DCLTN_DT   DATE;
    BEGIN
      SELECT DCLTN_DT
        INTO V_DCLTN_DT
        FROM DECLARATIONS
       WHERE PORT_CD   = P_CURR_PORT_CD
         AND Dcltn_Isn = P_DCLTN_ISN;
      RETURN V_DCLTN_DT;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
      RETURN NULL;
    END;

    -- CF_BL_NBRFormula (RDF formula, verbatim; binds -> parameters)
    FUNCTION CF_BL_NBRFormula (P_MFST_PORT_CD NUMBER, P_MFST_TYPE NUMBER, P_MFST_NBR NUMBER, P_MFST_DT DATE, P_BL_SEQ NUMBER) RETURN NUMBER IS
      V_BL_NBR    NUMBER;
    BEGIN
      SELECT BL_NBR
        INTO V_BL_NBR
        FROM Vssl_Bls
       WHERE Port_Cd       = P_MFST_PORT_CD
         AND Mfst_Type     = P_MFST_TYPE
         AND Mfst_Nbr      = P_MFST_NBR
         AND Mfst_Dt       = P_MFST_DT
         AND Bl_Seq        = P_BL_SEQ;
      RETURN V_BL_NBR;
    EXCEPTION
      WHEN OTHERS THEN
      RETURN NULL;
    END;

    FUNCTION ARD_SPSS8968 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER7   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB
    IS
        retVal                 CLOB;
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_p_mfst_nbr           VARCHAR2 (100) := TRIM (P_PARAMETER2);
        v_p_from_inspct_date   DATE := TO_DATE (TRIM (P_PARAMETER3), 'YYYY-MM-MI');   -- Hijri
        v_p_to_inspct_date     DATE := TO_DATE (TRIM (P_PARAMETER4), 'YYYY-MM-MI');   -- Hijri
        v_p_ws_id              VARCHAR2 (100) := TRIM (P_PARAMETER5);
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER6;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER7;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1_SEC1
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

        -- M_1: parameter line
        dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                 || LABEL_VALUE ('رقم المانفيست', v_p_mfst_nbr)
                                 || '&nbsp;&nbsp;' || LABEL_VALUE ('من تاريخ فحص', TO_CHAR (v_p_from_inspct_date, 'DD-MM-YYYY'))
                                 || '&nbsp;&nbsp;' || LABEL_VALUE ('إلى تاريخ فحص', TO_CHAR (v_p_to_inspct_date, 'DD-MM-YYYY'))
                                 || '</td></tr></tbody></table>');
        dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>رقم الحاوية</th><th>رقم المانفيست</th><th>تاريخ المانفيست</th><th>رقم البيان</th><th>تاريخ البيان</th><th>تاريخ آخر فحص</th><th>رقم البوليصة</th></tr></thead><tbody>');
        FOR q IN (SELECT C.MFST_NBR, C.MFST_DT, C.Mfst_Port_Cd,  C.Mfst_Type, A.Cntnr_Seq, A.Cntnr_Mrk,  D.Dcltn_Isn, B.BL_SEQ
    FROM Vssl_Cntnr_Inspcts Vci,
         Vssl_Cntnrs     A,
         Vssl_Bl_Items   B,
         Sea_Dlvy_Items  C,
         Sea_Dlvy_Orders D,
         Xray_Cntnr_Inspcts E
   WHERE A.Port_Cd       = B.Port_Cd
     AND A.Mfst_Type     = B.Mfst_Type
     AND A.Mfst_Nbr      = B.Mfst_Nbr
     AND A.Mfst_Dt       = B.Mfst_Dt
     AND A.Cntnr_Seq     = B.Cntnr_Seq
     AND B.Port_Cd       = C.Mfst_Port_Cd
     AND B.Mfst_Type     = C.Mfst_Type
     AND B.Mfst_Nbr      = C.Mfst_Nbr
     AND B.Mfst_Dt       = C.Mfst_Dt
     AND B.Bl_Seq        = C.Bl_Seq
     AND B.Item_Seq      = C.Item_Seq
     AND C.Port_Cd       = D.Port_Cd
     AND C.Shpg_Agnt_Nbr = D.Shpg_Agnt_Nbr
     AND C.Do_Nbr        = D.Do_Nbr
     AND C.Do_Iss_Dt     = D.Do_Iss_Dt
     AND A.Port_Cd       = Vci.Port_Cd
     AND A.Mfst_Type     = Vci.Mfst_Type
     AND A.Mfst_Nbr      = Vci.Mfst_Nbr
     AND A.Mfst_Dt       = Vci.Mfst_Dt
     AND A.Cntnr_Seq     = Vci.Cntnr_Seq
     And Vci.Port_Cd      = E.Port_Cd
     And Vci.Mfst_Type    = E.Mfst_Type
     And Vci.Mfst_Nbr     = E.Mfst_Nbr
     And Vci.Mfst_Dt      = E.Mfst_Dt
     And Vci.Cntnr_Seq    = E.Cntnr_Seq
     And v_p_ws_id In (Select X.Cstms_Ws_Id From Xray_Customs_Stations X
                       Where Exists (Select Distinct 1
                                       From Xray_Customs_Stations Y
                                      Where X.Xray_Building_Host = Y.Xray_Building_Host
                                        And Y.Cstms_Ws_Id        = E.Cstms_Ws_Id))
     AND D.Dcltn_Isn     IS NOT NULL
     AND Inspct_Actn_Cd   = 1
     AND Inspct_Result_Cd = 4
     AND Reinspct_Rsns    = 2
     AND Vci.Port_Cd      = v_p_curr_port_cd
     AND Inspct_Actn_Date BETWEEN v_p_from_inspct_date AND v_p_to_inspct_date
   And Inspct_Actn_Seq = (Select Max (Inspct_Actn_Seq) From Vssl_Cntnr_Inspcts X
                           Where X.Port_Cd   = Vci.Port_Cd
                             And X.Mfst_Type = Vci.Mfst_Type
                             And X.Mfst_Nbr  = Vci.Mfst_Nbr
                             And X.Mfst_Dt   = Vci.Mfst_Dt
                             And X.Cntnr_Seq = Vci.Cntnr_Seq)
     AND Vci.MFST_NBR     = NVL(v_p_mfst_nbr, Vci.MFST_NBR))
        LOOP
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.CNTNR_MRK) || HTML_CELL (TO_CHAR (q.MFST_NBR))
                || HTML_CELL (TO_CHAR (q.MFST_DT, 'DD-MM-YYYY'))
                || HTML_CELL (TO_CHAR (q.DCLTN_ISN))
                || HTML_CELL (TO_CHAR (CF_DCLTN_DTFormula (v_p_curr_port_cd, q.DCLTN_ISN), 'DD-MM-YYYY'))
                || HTML_CELL (TO_CHAR (CF_LAST_INSPCT_DTFormula (v_p_curr_port_cd, q.MFST_TYPE, q.MFST_NBR, q.MFST_DT, q.CNTNR_SEQ), 'DD-MM-YYYY'))
                || HTML_CELL (TO_CHAR (CF_BL_NBRFormula (q.MFST_PORT_CD, q.MFST_TYPE, q.MFST_NBR, q.MFST_DT, q.BL_SEQ))) || '</tr>');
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
    END ARD_SPSS8968;
END SPSS8968_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8968_ARD FOR LIB_APX_USR.SPSS8968_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8968_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8968_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8968_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8968_ARD TO CUSTOMS;
