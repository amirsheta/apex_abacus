-- =============================================================================
-- Package body: SPSS8198_ARD   (matches SPSS8198_ARD_spec.sql)   Version: 001
-- Layout of SPSS8198.rdf (Portrait, right to left):
--   margin : port name (DESNAME / V_PORT_NAME), title P_MODULE_NAME + V_TITLE (period), footer رقم التقرير + page
--   G_agnt_arbc_name (row): م, رقم إذن التسليم, تاريخ الإذن, اسم المالك, الوكيل الملاحي
--   total : CS_COUNT_ALL
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8198_ARD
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

    FUNCTION ARD_SPSS8198 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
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
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER4;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER5;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_title                VARCHAR2 (250);   -- V_TITLE
        v_counter              NUMBER := 0;      -- CS_COUNT_ALL
    BEGIN
        DBMS_LOB.createtemporary (retVal, TRUE);

        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        IF v_start_dt IS NOT NULL THEN   -- V_TITLEFormula
            v_title := ' خلال الفترة من : ' || TO_CHAR (v_start_dt, 'MI-MM-YYYY') || ' إلى : ' || TO_CHAR (v_end_dt, 'MI-MM-YYYY');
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

        dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>م</th><th>رقم إذن التسليم</th><th>تاريخ الإذن</th><th>اسم المالك</th><th>الوكيل الملاحي</th></tr></thead><tbody>');
        -- Q_1 من الـ RDF، نفس الـ FROM / WHERE / ORDER BY
        FOR q IN (SELECT DISTINCT SHPA.AGNT_ARBC_NAME AGNT_ARBC_NAME, SDO.DO_NBR DO_NBR, SDO.DO_ISS_DT DO_ISS_DT,
                         BO.OWNER_NAME OWNER_NAME
                    FROM VSSL_BLS VB, VSSL_MFSTS VM, BL_OWNERS BO, SHPG_AGNTS SHPA, SEA_DLVY_ORDERS SDO, SEA_DLVY_ITEMS SDI
                   WHERE VM.PORT_CD = VB.PORT_CD AND VM.MFST_TYPE = VB.MFST_TYPE AND VM.MFST_NBR = VB.MFST_NBR AND
                         VM.MFST_DT = VB.MFST_DT AND VM.PORT_CD = BO.PORT_CD AND VM.MFST_TYPE = BO.MFST_TYPE AND
                         VM.MFST_NBR = BO.MFST_NBR AND VM.MFST_DT = BO.MFST_DT AND BO.PORT_CD = VB.PORT_CD AND
                         BO.MFST_TYPE = VB.MFST_TYPE AND BO.MFST_NBR = VB.MFST_NBR AND BO.MFST_DT = VB.MFST_DT AND
                         BO.OWNER_NBR = VB.OWNER_NBR AND SHPA.SHPG_AGNT_NBR = VB.SHPG_AGNT_NBR AND
                         SHPA.SHPG_AGNT_NBR = VM.SHPG_AGNT_NBR AND VM.PORT_CD = SDO.MFST_PORT_CD AND
                         VM.MFST_TYPE = SDO.MFST_TYPE AND VM.MFST_NBR = SDO.MFST_NBR AND VM.MFST_DT = SDO.MFST_DT AND
                         BO.PORT_CD = SDO.MFST_PORT_CD AND BO.MFST_TYPE = SDO.MFST_TYPE AND BO.MFST_NBR = SDO.MFST_NBR AND
                         BO.MFST_DT = SDO.MFST_DT AND BO.OWNER_NBR = SDO.OWNER_NBR AND
                         SHPA.SHPG_AGNT_NBR = SDO.SHPG_AGNT_NBR AND
                         SDI.PORT_CD = SDO.MFST_PORT_CD AND SDI.MFST_TYPE = SDO.MFST_TYPE AND
                         SDI.MFST_NBR = SDO.MFST_NBR AND SDI.MFST_DT = SDO.MFST_DT AND
                         SDO.PORT_CD = v_p_curr_port_cd AND
                         TO_CHAR (SDO.DO_ISS_DT, 'YYYY-MM-MI') BETWEEN TO_CHAR (v_start_dt, 'YYYY-MM-MI')
                                                                   AND TO_CHAR (v_end_dt, 'YYYY-MM-MI') AND
                         SDO.DCLTN_ISN IS NULL AND SDO.STATS_DCLTN_ISN IS NULL AND SDO.DO_STA_CD IN (1, 2, 4)
                   ORDER BY SDO.DO_ISS_DT, SDO.DO_NBR)
        LOOP
            v_counter := v_counter + 1;
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (v_counter) || HTML_CELL (q.DO_NBR)
                                     || HTML_CELL (TO_CHAR (q.DO_ISS_DT, 'MI-MM-YYYY'))
                                     || HTML_CELL (q.OWNER_NAME, 'text-align:right;')
                                     || HTML_CELL (q.AGNT_ARBC_NAME, 'text-align:right;') || '</tr>');
        END LOOP;
        dbms_lob.append (retVal, '</tbody></table>');
        -- F_3 (CS_COUNT_ALL)
        dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                 || LABEL_VALUE ('الإجمالي:', v_counter) || '</td></tr></tbody></table>');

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
    END ARD_SPSS8198;
END SPSS8198_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8198_ARD FOR LIB_APX_USR.SPSS8198_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8198_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8198_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8198_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8198_ARD TO CUSTOMS;
