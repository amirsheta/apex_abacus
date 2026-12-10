-- =============================================================================
-- Package body: SPSS6610_ARD   (matches SPSS6610_ARD_spec.sql)   Version: 001
-- Layout of SPSS6610.rdf (Portrait, right to left):
--   R_G_PORT_CD (permit): رقم التصريح / تاريخ التصريح / وكيل الشحن / الحالة / نوع المنافيست / رقم المنافيست /
--            تاريخ المنافيست / اسم الباخرة / تاريخ المغادرة / عدد الحاويات
--   R_1 (G_CNTNR_MRK): الحاويات :- then one container mark per line
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS6610_ARD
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

    -- SHIP_NAMEFormula من الـ RDF
    FUNCTION SHIP_NAMEFormula (P_PORT_CD NUMBER, P_MFST_NBR NUMBER, P_MFST_DT DATE) RETURN VARCHAR2 IS
    X VARCHAR2(200);
    BEGIN
      SELECT VSSL_ARBC_NAME INTO X FROM VSSL_MFSTS
       WHERE PORT_CD = P_PORT_CD AND MFST_NBR = P_MFST_NBR AND MFST_TYPE = 2 AND MFST_DT = P_MFST_DT;
      RETURN X;
    EXCEPTION WHEN NO_DATA_FOUND THEN RETURN NULL;
    END SHIP_NAMEFormula;

    -- DPTR_DTFormula من الـ RDF
    FUNCTION DPTR_DTFormula (P_PORT_CD NUMBER, P_MFST_NBR NUMBER, P_MFST_DT DATE) RETURN DATE IS
    X DATE;
    BEGIN
      SELECT DPTR_DT INTO X FROM VSSL_MFSTS
       WHERE PORT_CD = P_PORT_CD AND MFST_NBR = P_MFST_NBR AND MFST_TYPE = 2 AND MFST_DT = P_MFST_DT;
      RETURN X;
    EXCEPTION WHEN NO_DATA_FOUND THEN RETURN NULL;
    END DPTR_DTFormula;

    -- CF_STATUS_CDFormula من الـ RDF
    FUNCTION CF_STATUS_CDFormula (P_STA_CD NUMBER) RETURN VARCHAR2 IS
    MY_STATUS VARCHAR2(50);
    BEGIN
      SELECT RV_MEANING INTO MY_STATUS FROM CG_REF_CODES
       WHERE RV_DOMAIN = 'EXIT_CNTNR_PERMIT_STATUS' AND RV_LOW_VALUE = P_STA_CD;
      RETURN MY_STATUS;
    EXCEPTION WHEN OTHERS THEN RETURN TO_CHAR (P_STA_CD);
    END CF_STATUS_CDFormula;

    FUNCTION ARD_SPSS6610 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB
    IS
        retVal                 CLOB;
        v_p_port_cd            VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_p_permit_nbr         VARCHAR2 (100) := TRIM (P_PARAMETER2);
        v_p_permit_dt          DATE := TO_DATE (P_PARAMETER3, 'YYYY-MM-MI');
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER4);
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER5;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER6;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_first                BOOLEAN := TRUE;  -- G_PORT_CD printed once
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
.permit{ width:100%; margin:4px 0; }
.permit td{ font-size:13px; padding:5px 6px; vertical-align:top; }
.permit td.lbl{ color:#0e0f50; width:22%; }
.permit td.val{ color:#000000; }
.letter{ font-size:14px; line-height:2.2; margin:18px 0 6px 0; }
.sign td{ font-size:13px; padding:10px 6px; color:#0e0f50; }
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

        FOR q IN (SELECT ALL EXIT_CNTNR_PERMITS.PORT_CD, EXIT_CNTNR_PERMITS.PERMIT_NBR, EXIT_CNTNR_PERMITS.PERMIT_DT,
                         EXIT_CNTNR_PERMITS.SHPG_AGNT_NBR, EXIT_CNTNR_PERMITS.STA_CD,
                         DECODE (EXIT_CNTNR_PERMITS.MFST_TYPE, 2, 'مانفيست صادر بضائع', EXIT_CNTNR_PERMITS.MFST_TYPE) MFST_TYPE,
                         EXIT_CNTNR_PERMITS.MFST_NBR, EXIT_CNTNR_PERMITS.MFST_DT,
                         EXIT_CNTNR_PERMITS.CNTNR_COUNTS, CNTNR_MRK, CNTNR_TYPE_CD
                    FROM EXIT_CNTNR_PERMITS, EXIT_CNTNR_DETAILS
                   WHERE EXIT_CNTNR_PERMITS.PORT_CD = EXIT_CNTNR_DETAILS.PORT_CD
                     AND EXIT_CNTNR_PERMITS.PERMIT_NBR = EXIT_CNTNR_DETAILS.PERMIT_NBR
                     AND EXIT_CNTNR_PERMITS.PERMIT_DT = EXIT_CNTNR_DETAILS.PERMIT_DT
                     AND EXIT_CNTNR_PERMITS.PORT_CD = v_p_port_cd
                     AND EXIT_CNTNR_PERMITS.PERMIT_NBR = v_p_permit_nbr
                     AND EXIT_CNTNR_PERMITS.PERMIT_DT = v_p_permit_dt)
        LOOP
            IF v_first THEN
                v_first := FALSE;
                dbms_lob.append (retVal, '<table class="permit" dir="rtl"><tbody>');
                dbms_lob.append (retVal, '<tr><td class="lbl">رقم التصريح :</td>' || HTML_CELL (q.PERMIT_NBR, 'color:#000000;') || '<td class="lbl">تاريخ التصريح :</td>' || HTML_CELL (TO_CHAR (q.PERMIT_DT, 'MI-MM-YYYY'), 'color:#000000;') || '</tr>');
                dbms_lob.append (retVal, '<tr><td class="lbl">وكيل الشحن :</td>' || HTML_CELL (q.SHPG_AGNT_NBR, 'color:#000000;') || '<td class="lbl">الحالة :</td>' || HTML_CELL (CF_STATUS_CDFormula (q.STA_CD), 'color:#000000;') || '</tr>');
                dbms_lob.append (retVal, '<tr><td class="lbl">نوع المنافيست :</td>' || HTML_CELL (q.MFST_TYPE, 'color:#000000;') || '<td class="lbl">رقم المنافيست :</td>' || HTML_CELL (q.MFST_NBR, 'color:#000000;') || '</tr>');
                dbms_lob.append (retVal, '<tr><td class="lbl">تاريخ المنافيست :</td>' || HTML_CELL (TO_CHAR (q.MFST_DT, 'MI-MM-YYYY'), 'color:#000000;') || '<td class="lbl">اسم الباخرة :</td>' || HTML_CELL (SHIP_NAMEFormula (q.PORT_CD, q.MFST_NBR, q.MFST_DT), 'color:#000000;') || '</tr>');
                dbms_lob.append (retVal, '<tr><td class="lbl">تاريخ المغادرة :</td>' || HTML_CELL (TO_CHAR (DPTR_DTFormula (q.PORT_CD, q.MFST_NBR, q.MFST_DT), 'MI-MM-YYYY'), 'color:#000000;') || '<td class="lbl">عدد الحاويات :</td>' || HTML_CELL (q.CNTNR_COUNTS, 'color:#000000;') || '</tr>');
                dbms_lob.append (retVal, '</tbody></table><table class="data" dir="rtl"><thead><tr><th>الحاويات :-</th></tr></thead><tbody>');
            END IF;
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.CNTNR_MRK) || '</tr>');
        END LOOP;
        IF NOT v_first THEN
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
    END ARD_SPSS6610;
END SPSS6610_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS6610_ARD FOR LIB_APX_USR.SPSS6610_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS6610_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS6610_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS6610_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS6610_ARD TO CUSTOMS;
