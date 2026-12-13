-- =============================================================================
-- Package body: SPSS8417_ARD   (matches SPSS8417_ARD_spec.sql)   Version: 001
-- Layout (no RDF - spec D1), landscape, right to left:
--   margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name, title P_MODULE_NAME,
--            subtitle V_TIT (من تاريخ .. الى تاريخ [ - الوكيل])
--   body   : م, رمز الوكيل, اسم الوكيل, مفتحة (0 / 1 / 2), لها إذن تسليم (4), أخرى (21 / 22 / 24), إجمالي البوالص; الإجمالي
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8417_ARD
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

    FUNCTION ARD_SPSS8417 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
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
        v_start_dt             DATE := TO_DATE (TRIM (P_PARAMETER2), 'YYYY-MM-MI');
        v_end_dt               DATE := TO_DATE (TRIM (P_PARAMETER3), 'YYYY-MM-MI');
        v_p_shpg_agnt_nbr      VARCHAR2 (100) := TRIM (P_PARAMETER4);
        v_p_shmnt_agnt_name    VARCHAR2 (4000) := P_PARAMETER5;
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER6;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER7;
        v_port_name            VARCHAR2 (100);
        v_tit                  VARCHAR2 (400);
        v_serial               PLS_INTEGER := 0;
        v_total_open           NUMBER := 0;
        v_total_do             NUMBER := 0;
        v_total_other          NUMBER := 0;
        v_total_all            NUMBER := 0;
    BEGIN
        DBMS_LOB.createtemporary (retVal, TRUE);

        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        IF v_start_dt IS NOT NULL THEN
            v_tit := ' من تاريخ ' || TO_CHAR (v_start_dt, 'MI-MM-YYYY') || ' الى تاريخ ' || TO_CHAR (v_end_dt, 'MI-MM-YYYY');
        END IF;
        IF v_p_shpg_agnt_nbr IS NOT NULL THEN
            v_tit := v_tit || ' - الوكيل ' || v_p_shpg_agnt_nbr || ' ' || v_p_shmnt_agnt_name;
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
      <p style="text-align:center;margin:2px;"><span style="color:#0e0f50;font-size:12px;">' || APEX_ESCAPE.HTML (v_tit) || '</span></p>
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

        dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>م</th><th>رمز الوكيل</th><th>اسم الوكيل</th><th>مفتحة (0 / 1 / 2)</th><th>لها إذن تسليم (4)</th><th>أخرى (21 / 22 / 24)</th><th>إجمالي البوالص</th></tr></thead><tbody>');
        -- PU CHECK_VAL (same FROM / WHERE), grouped by shipping agent
        FOR q IN (SELECT VB.SHPG_AGNT_NBR SHPG_AGNT_NBR, MAX (SA.AGNT_ARBC_NAME) AGNT_ARBC_NAME,
                         SUM (CASE WHEN VB.BL_STA_CD IN (0, 1, 2) THEN 1 ELSE 0 END) OPEN_COUNT,
                         SUM (CASE WHEN VB.BL_STA_CD = 4 THEN 1 ELSE 0 END) DO_COUNT,
                         SUM (CASE WHEN VB.BL_STA_CD IN (21, 22, 24) THEN 1 ELSE 0 END) OTHER_COUNT,
                         COUNT (VB.BL_NBR) BL_COUNT
                    FROM VSSL_MFSTS VM, VSSL_BLS VB, SHPG_AGNTS SA
                   WHERE VB.PORT_CD = v_p_curr_port_cd AND
                         VB.MFST_TYPE = 1 AND
                         TRUNC (VB.BL_UNLD_DT) BETWEEN v_start_dt AND v_end_dt AND
                         VB.STRG_LOC_CD NOT IN (3, 4, 5) AND
                         VB.BL_STA_CD IN (0, 1, 2, 4, 21, 22, 24) AND
                         VB.PORT_CD = VM.PORT_CD AND
                         VB.MFST_TYPE = VM.MFST_TYPE AND
                         VB.MFST_NBR = VM.MFST_NBR AND
                         VB.MFST_DT = VM.MFST_DT AND
                         (TO_CHAR (VB.SHPG_AGNT_NBR) = v_p_shpg_agnt_nbr OR v_p_shpg_agnt_nbr IS NULL) AND
                         VB.SHPG_AGNT_NBR = SA.SHPG_AGNT_NBR (+)
                   GROUP BY VB.SHPG_AGNT_NBR
                   ORDER BY VB.SHPG_AGNT_NBR)
        LOOP
            v_serial := v_serial + 1;
            v_total_open := v_total_open + q.OPEN_COUNT;
            v_total_do := v_total_do + q.DO_COUNT;
            v_total_other := v_total_other + q.OTHER_COUNT;
            v_total_all := v_total_all + q.BL_COUNT;
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (v_serial) || HTML_CELL (q.SHPG_AGNT_NBR)
                                     || HTML_CELL (q.AGNT_ARBC_NAME, 'text-align:right;') || HTML_CELL (q.OPEN_COUNT)
                                     || HTML_CELL (q.DO_COUNT) || HTML_CELL (q.OTHER_COUNT) || HTML_CELL (q.BL_COUNT)
                                     || '</tr>');
        END LOOP;
        dbms_lob.append (retVal, '<tr style="font-weight:bold;">' || HTML_CELL ('') || HTML_CELL ('')
                                 || HTML_CELL ('الإجمالي', 'text-align:right;') || HTML_CELL (v_total_open)
                                 || HTML_CELL (v_total_do) || HTML_CELL (v_total_other) || HTML_CELL (v_total_all)
                                 || '</tr>');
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
    END ARD_SPSS8417;
END SPSS8417_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8417_ARD FOR LIB_APX_USR.SPSS8417_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8417_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8417_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8417_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8417_ARD TO CUSTOMS;
