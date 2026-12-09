-- =============================================================================
-- Package body: SPSS8160_ARD   (matches SPSS8160_ARD_spec.sql)   Version: 001
-- Layout of SPSS8160.rdf (main section Portrait, right to left):
--   margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name (V_PORT_NAME_SEC1), التاريخ /
--            المرفقات / الرقم, title P_MODULE_NAME, footer رقم التقرير / تاريخه هـ / م + page
--   G_MFST_TYPE (manifest): نوع المانفيست (CF_1), رقم المانفيست, السنة, تاريخ المانفيست, اسم الباخرة,
--            جنسيتها, رمز الوكيل, اسم الوكيل, رقم الرحلة, تاريخ الوصول للميناء, تاريخ انتهاء التفريغ, تاريخ الأبحار
--   CG$G_MFST_FRAMES (per agent): رمز وكيل الشحن, اسم وكيل الشحن, اجمالي عدد بوالص, اجمالي عدد حاويات,
--            بوالص- زيادة, بوالص- نقص
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8160_ARD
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

    FUNCTION ARD_SPSS8160 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB
    IS
        retVal                 CLOB;
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_p_mfst_type          VARCHAR2 (100) := TRIM (P_PARAMETER2);
        v_p_mfst_nbr           VARCHAR2 (100) := TRIM (P_PARAMETER3);
        v_p_mfst_dt            DATE := TO_DATE (P_PARAMETER4, 'YYYY-MM-MI');
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER5;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER6;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_first                BOOLEAN := TRUE;  -- G_MFST_TYPE printed once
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

        -- CG$Q_MFST_FRAMES من الـ RDF (أعمدة الـ layout)، نفس الـ FROM / WHERE؛ CF_1 = معنى نوع المانفيست
        FOR q IN (SELECT VM.MFST_TYPE VM_MFST_TYPE,
                         (SELECT CG.RV_MEANING FROM CG_REF_CODES CG
                           WHERE CG.RV_DOMAIN = 'MFST_TYPES' AND CG.RV_LOW_VALUE = TO_CHAR (VM.MFST_TYPE)) CF_1,
                         VM.MFST_NBR MFST_NBR,
                         VM.MFST_YEAR VM_MFST_YEAR,
                         VM.MFST_DT MFST_DT,
                         ' '||L_SHP.VSSL_ARBC_NAME L_SHP_VSSL_ARBC_NAME,
                         ' '||L_CTRY.CRTY_ARBC_NAME L_CTRY_CRTY_ARBC_NAME,
                         VM.SHPG_AGNT_NBR VM_SHPG_AGNT_NBR,
                         ' '||L_SHAG2.AGNT_ARBC_NAME L_SHAG2_AGNT_ARBC_NAME,
                         VM.VYG_NBR VYG_NBR,
                         VM.ARRVL_DT ARRVL_DT,
                         VM.UNLD_DT VM_UNLD_DT,
                         VM.DPTR_DT VM_DPTR_DT,
                         ' '||L_SHAG.AGNT_ARBC_NAME L_SHAG_AGNT_ARBC_NAME,
                         MF.AGNT_TOT_BLS AGNT_TOT_BLS,
                         MF.AGNT_TOT_CNTNRS AGNT_TOT_CNTNRS,
                         MF.EXCESS_BLS EXCESS_BLS,
                         MF.SHORTAGE_BLS SHORTAGE_BLS
                    FROM SHPG_AGNTS L_SHAG,
                         COUNTRIES L_CTRY,
                         SHIPS L_SHP,
                         SHPG_AGNTS L_SHAG2,
                         VSSL_MFSTS VM,
                         MFST_FRAMES MF
                   WHERE MF.PORT_CD = VM.PORT_CD AND
                         MF.MFST_TYPE = VM.MFST_TYPE AND
                         MF.MFST_NBR = VM.MFST_NBR AND
                         MF.MFST_DT = VM.MFST_DT AND
                         VM.SHPG_AGNT_NBR = L_SHAG2.SHPG_AGNT_NBR AND
                         VM.PORT_CD = L_SHP.PORT_CD AND
                         VM.SHIP_CD = L_SHP.SHIP_CD AND
                         L_SHP.NTLY_CTRY_CD = L_CTRY.CTRY_CD AND
                         MF.SHPG_AGNT_NBR = L_SHAG.SHPG_AGNT_NBR AND
                         VM.PORT_CD = v_p_curr_port_cd AND
                         VM.MFST_TYPE = v_p_mfst_type AND
                         VM.MFST_NBR = v_p_mfst_nbr AND
                         TO_CHAR (VM.MFST_DT, 'YYYY-MM-MI') = TO_CHAR (v_p_mfst_dt, 'YYYY-MM-MI')
                   ORDER BY MF.SHPG_AGNT_NBR)
        LOOP
            IF v_first THEN
                v_first := FALSE;
                -- G_MFST_TYPE: the manifest (one per report: the key is fixed by the parameters)
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:1px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('نوع المانفيست:', ' ' || q.CF_1) || '</td><td>'
                                         || LABEL_VALUE ('رقم المانـفيست:', q.MFST_NBR) || '</td><td>'
                                         || LABEL_VALUE ('السـنـة:', q.VM_MFST_YEAR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ المانفيست:', TO_CHAR (q.MFST_DT, 'MI-MM-YYYY')) || '</td></tr><tr><td colspan="2">'
                                         || LABEL_VALUE ('اسم الباخرة :', q.L_SHP_VSSL_ARBC_NAME) || '</td><td colspan="2">'
                                         || LABEL_VALUE ('جــــنســيتهـــــا:', q.L_CTRY_CRTY_ARBC_NAME) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('رمز الوكيل:', q.VM_SHPG_AGNT_NBR) || '</td><td colspan="3">'
                                         || LABEL_VALUE ('اسم الوكيـل:', q.L_SHAG2_AGNT_ARBC_NAME) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('رقم الـرحلة:', q.VYG_NBR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ الوصول للميناء:', TO_CHAR (q.ARRVL_DT, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ انتهاء التفريغ:', TO_CHAR (q.VM_UNLD_DT, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ الأبحار:', TO_CHAR (q.VM_DPTR_DT, 'MI-MM-YYYY'))
                                         || '</td></tr></tbody></table>');
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>رمز وكيل الشحن</th><th>اسم وكيل الشحن</th><th>اجمالي عدد بوالص</th><th>اجمالي عدد حاويات</th><th>بوالص- زيادة</th><th>بوالص- نقص</th></tr></thead><tbody>');
            END IF;
            -- CG$G_MFST_FRAMES: one shipping agent (رمز وكيل الشحن = VM_SHPG_AGNT_NBR as the RDF field F_SHPG_AGNT_NBR)
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.VM_SHPG_AGNT_NBR)
                                     || HTML_CELL (q.L_SHAG_AGNT_ARBC_NAME, 'text-align:right;')
                                     || HTML_CELL (q.AGNT_TOT_BLS) || HTML_CELL (q.AGNT_TOT_CNTNRS)
                                     || HTML_CELL (q.EXCESS_BLS) || HTML_CELL (q.SHORTAGE_BLS) || '</tr>');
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
    END ARD_SPSS8160;
END SPSS8160_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8160_ARD FOR LIB_APX_USR.SPSS8160_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8160_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8160_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8160_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8160_ARD TO CUSTOMS;
