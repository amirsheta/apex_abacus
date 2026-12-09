-- =============================================================================
-- Package body: SPSS8194_ARD   (matches SPSS8194_ARD_spec.sql)   Version: 001
-- Layout of SPSS8194.rdf (Landscape, right to left):
--   margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name (V_PORT_NAME_SEC1), التاريخ /
--            المرفقات / الرقم, title P_MODULE_NAME + CF_1 (period), footer رقم التقرير / تاريخه + page
--   G_PORT_CD (container row): م, رقم المانفيست, تاريخ المانفيست, رقم البيان, رقم البوليصة, تاريخ البيان, م.الحاوية, علامة الحاوية, رقم إذن التسليم, تاريخ الإذن, الوكيل الملاحي
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8194_ARD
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

    FUNCTION ARD_SPSS8194 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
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
        v_start_dt             DATE := TO_DATE (P_PARAMETER2, 'YYYY-MM-MI');
        v_end_dt               DATE := TO_DATE (P_PARAMETER3, 'YYYY-MM-MI');
        v_p_sta_cd             VARCHAR2 (100) := TRIM (P_PARAMETER4);
        v_le                   VARCHAR2 (10) := NVL (TRIM (P_PARAMETER5), '1');   -- text (LOV-rule), SUBSTR position
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER6;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER7;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_cf_1                 VARCHAR2 (200);   -- CF_1 (period)
        v_counter              NUMBER := 0;      -- CS_1
    BEGIN
        DBMS_LOB.createtemporary (retVal, TRUE);

        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        v_cf_1 := '    ' || TO_CHAR (v_start_dt, 'MI-MM-YYYY') || '    ' || TO_CHAR (v_end_dt, 'MI-MM-YYYY');   -- CF_1Formula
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
      <p style="text-align:center;margin:2px;"><span style="color:#0e0f50;font-size:12px;">' || APEX_ESCAPE.HTML (v_cf_1) || '</span></p>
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

        dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>م</th><th>رقم المانفيست</th><th>تاريخ المانفيست</th><th>رقم البيان</th><th>رقم البوليصة</th><th>تاريخ البيان</th><th>م.الحاوية</th><th>علامة الحاوية</th><th>رقم إذن التسليم</th><th>تاريخ الإذن</th><th>الوكيل الملاحي</th></tr></thead><tbody>');
        -- CG$Q_REPKG_ITEMS من الـ RDF، نفس الـ FROM / WHERE / ORDER BY
        FOR q IN (SELECT VCT.PORT_CD PORT_CD, VCT.MFST_NBR MFST_NBR, VCT.MFST_DT MFST_DT, VCT.CNTNR_SEQ CNTNR_SEQ,
                         VCT.CNTNR_MRK CNTNR_MRK, VBT.BL_SEQ BL_SEQ, DCL.DCLTN_NBR DCLTN_NBR, DCL.DCLTN_DT DCLTN_DT,
                         SDO.DO_NBR DO_NBR, SDO.DO_ISS_DT DO_ISS_DT, SHPA.AGNT_ARBC_NAME AGNT_ARBC_NAME
                    FROM VSSL_CNTNRS VCT, VSSL_BL_ITEMS VBT, SEA_DLVY_ITEMS SDT, SEA_DLVY_ORDERS SDO, DECLARATIONS DCL,
                         SHPG_AGNTS SHPA
                   WHERE VCT.PORT_CD = VBT.PORT_CD (+) AND VCT.MFST_TYPE = VBT.MFST_TYPE (+) AND
                         VCT.MFST_NBR = VBT.MFST_NBR (+) AND VCT.MFST_DT = VBT.MFST_DT (+) AND
                         VCT.CNTNR_SEQ = VBT.CNTNR_SEQ (+) AND
                         VBT.PORT_CD = SDT.MFST_PORT_CD (+) AND VBT.MFST_TYPE = SDT.MFST_TYPE (+) AND
                         VBT.MFST_NBR = SDT.MFST_NBR (+) AND VBT.MFST_DT = SDT.MFST_DT (+) AND
                         VBT.BL_SEQ = SDT.BL_SEQ (+) AND VBT.ITEM_SEQ = SDT.ITEM_SEQ (+) AND
                         SDT.PORT_CD = SDO.PORT_CD (+) AND SDT.SHPG_AGNT_NBR = SDO.SHPG_AGNT_NBR (+) AND
                         SDT.DO_NBR = SDO.DO_NBR (+) AND SDT.DO_ISS_DT = SDO.DO_ISS_DT (+) AND
                         SDO.PORT_CD = DCL.PORT_CD (+) AND SDO.DCLTN_ISN = DCL.DCLTN_ISN (+) AND
                         SHPA.SHPG_AGNT_NBR = VCT.SHPG_AGNT_NBR AND
                         NVL (VCT.CNTNR_STA_CD, 0) <> 1 AND
                         (TO_CHAR (NVL (SDO.DO_ISS_DT, VCT.MFST_DT), 'YYYY-MM-MI') >= TO_CHAR (v_start_dt, 'YYYY-MM-MI')
                          OR v_start_dt IS NULL) AND
                         (TO_CHAR (NVL (SDO.DO_ISS_DT, VCT.MFST_DT), 'YYYY-MM-MI') <= TO_CHAR (v_end_dt, 'YYYY-MM-MI')
                          OR v_end_dt IS NULL) AND
                         VCT.MFST_TYPE = 1 AND
                         SUBSTR (NVL2 (VBT.BL_SEQ, NVL2 (DCL.DCLTN_ISN, '43', '41'), '42'), v_le, 1) = v_p_sta_cd
                   ORDER BY VCT.CNTNR_MRK, VCT.MFST_NBR, VBT.BL_SEQ, DCL.DCLTN_NBR)
        LOOP
            v_counter := v_counter + 1;
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (v_counter) || HTML_CELL (q.MFST_NBR)
                                     || HTML_CELL (TO_CHAR (q.MFST_DT, 'MI-MM-YYYY')) || HTML_CELL (q.DCLTN_NBR)
                                     || HTML_CELL (q.BL_SEQ) || HTML_CELL (TO_CHAR (q.DCLTN_DT, 'MI-MM-YYYY'))
                                     || HTML_CELL (q.CNTNR_SEQ) || HTML_CELL (q.CNTNR_MRK) || HTML_CELL (q.DO_NBR)
                                     || HTML_CELL (TO_CHAR (q.DO_ISS_DT, 'MI-MM-YYYY'))
                                     || HTML_CELL (q.AGNT_ARBC_NAME, 'text-align:right;') || '</tr>');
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
    END ARD_SPSS8194;
END SPSS8194_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8194_ARD FOR LIB_APX_USR.SPSS8194_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8194_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8194_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8194_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8194_ARD TO CUSTOMS;
