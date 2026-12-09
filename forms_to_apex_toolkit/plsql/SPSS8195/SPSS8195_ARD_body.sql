-- =============================================================================
-- Package body: SPSS8195_ARD   (matches SPSS8195_ARD_spec.sql)   Version: 001
-- Layout of SPSS8195.rdf (Landscape, right to left):
--   margin : IMPR ARD margin (port name V_PORT_NAME_SEC1, logo, التاريخ / الرقم), title P_MODULE_NAME + V_TIT
--   G_L_SHP (vessel): رقم السفينة, اسم السفينة (عربي), اسم السفينة (إنجليزي), جنسيتها, نوعها, رقم IMO
--   g_vm (manifest line): نوعه, تاريخه, رقم المانفيست, تاريخ المغادرة, تاريخ الوصول, جمرك المانفيست
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8195_ARD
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

    -- CF_MFST_TYPE_DESCFormula من الـ RDF (WHEN OTHERS -> NULL)
    function CF_MFST_TYPE_DESCFormula (MFST_TYPE VARCHAR2) return VARCHAR2 is
        V_MFST_TYPE_DESC CG_REF_CODES.RV_MEANING%TYPE;
    begin
        SELECT RV_MEANING INTO V_MFST_TYPE_DESC FROM CG_REF_CODES
         WHERE RV_DOMAIN = 'MFST_TYPES' AND RV_LOW_VALUE = CF_MFST_TYPE_DESCFormula.MFST_TYPE;
        RETURN (V_MFST_TYPE_DESC);
    EXCEPTION
        WHEN OTHERS THEN
            RETURN (NULL);
    end;

    -- CF_SHIP_CTRY_NMFormula من الـ RDF (من غير exception في الأصل: دولة مش موجودة كانت بتوقف التقرير؛ هنا فاضي)
    function CF_SHIP_CTRY_NMFormula (NTLY_CTRY_CD VARCHAR2) return VARCHAR2 is
        V_CRTY_ARBC_NAME COUNTRIES.CRTY_ARBC_NAME%TYPE;
    begin
        SELECT CRTY_ARBC_NAME INTO V_CRTY_ARBC_NAME FROM COUNTRIES
         WHERE CTRY_CD = CF_SHIP_CTRY_NMFormula.NTLY_CTRY_CD;
        RETURN (V_CRTY_ARBC_NAME);
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN (NULL);
    end;

    -- CF_SHIP_TYPE_NAMEFormula من الـ RDF (WHEN OTHERS -> NULL)
    function CF_SHIP_TYPE_NAMEFormula (SHIP_TYPE_CD VARCHAR2) return VARCHAR2 is
        V_DESC CG_REF_CODES.RV_MEANING%TYPE;
    begin
        SELECT RV_MEANING INTO V_DESC FROM CG_REF_CODES
         WHERE RV_DOMAIN = 'SHIP_TYPE' AND RV_LOW_VALUE = CF_SHIP_TYPE_NAMEFormula.SHIP_TYPE_CD;
        RETURN (V_DESC);
    EXCEPTION
        WHEN OTHERS THEN
            RETURN (NULL);
    end;

    FUNCTION ARD_SPSS8195 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER7   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER8   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB
    IS
        retVal                 CLOB;
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_p_std_name           VARCHAR2 (400) := P_PARAMETER2;
        v_p_ntly_ctry_cd       VARCHAR2 (100) := TRIM (P_PARAMETER3);
        v_p_imo                VARCHAR2 (100) := TRIM (P_PARAMETER4);
        v_start_dt             DATE := TO_DATE (P_PARAMETER5, 'YYYY-MM-MI');
        v_end_dt               DATE := TO_DATE (P_PARAMETER6, 'YYYY-MM-MI');
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER7;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER8;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_prev_key             VARCHAR2 (4000);  -- G_L_SHP اللي فات (break)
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
      <p style="text-align:center;margin:2px;"><span style="color:#0e0f50;font-size:12px;">' || APEX_ESCAPE.HTML (CASE WHEN v_start_dt IS NOT NULL THEN 'خلال الفترة من تاريخ ' || TO_CHAR (v_start_dt, 'MI-MM-YYYY') || ' الى تاريخ  ' || TO_CHAR (v_end_dt, 'MI-MM-YYYY') END) || '</span></p>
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

        -- Q_1 من الـ RDF، نفس الـ FROM / WHERE؛ الترتيب = أعمدة break الـ G_L_SHP ثم VM.ARRVL_DT
        FOR q IN (SELECT VM.DPTR_DT VM_DPTR_DT,
                         VM.PORT_CD VM_PORT_CD,
                         VM.MFST_TYPE VM_MFST_TYPE,
                         VM.MFST_NBR VM_MFST_NBR,
                         VM.MFST_DT VM_MFST_DT,
                         L_SHP.SHIP_CD L_SHP_SHIP_CD,
                         L_SHP.SHIP_TYPE_CD L_SHP_SHIP_TYPE_CD,
                         L_SHP.VSSL_ENG_NAME L_SHP_VSSL_ENG_NAME,
                         L_SHP.IMO_CD L_SHP_IMO_CD,
                         L_SHP.VSSL_ARBC_NAME L_SHP_VSSL_ARBC_NAME,
                         L_SHP.NTLY_CTRY_CD L_SHP_NTLY_CTRY_CD,
                         VM.ARRVL_DT ARRVL_DT,
                         VM.UNLD_DT VM_UNLD_DT,
                         ' ' || SDP.PORT_NAME VM_PORT_NAME
                    FROM SHIPS_CD L_SHP,
                         VSSL_MFSTS_CD VM,
                         SD_PORTS SDP
                   WHERE VM.PORT_CD = L_SHP.PORT_CD AND
                         VM.SHIP_CD = L_SHP.SHIP_CD AND
                         VM.PORT_CD = SDP.PORT_CD AND
                         (v_start_dt IS NULL OR ((VM.ARRVL_DT BETWEEN v_start_dt AND v_end_dt) OR
                                                 (VM.DPTR_DT BETWEEN v_start_dt AND v_end_dt))) AND
                         (v_p_std_name IS NULL OR L_SHP.VSSL_STD_NAME LIKE v_p_std_name) AND
                         (v_p_imo IS NULL OR L_SHP.IMO_CD = v_p_imo) AND
                         (v_p_ntly_ctry_cd IS NULL OR L_SHP.NTLY_CTRY_CD = v_p_ntly_ctry_cd)
                   ORDER BY L_SHP_SHIP_CD, L_SHP_SHIP_TYPE_CD, L_SHP_VSSL_ENG_NAME, L_SHP_IMO_CD, L_SHP_VSSL_ARBC_NAME,
                            L_SHP_NTLY_CTRY_CD, ARRVL_DT)
        LOOP
            -- G_L_SHP: break on the vessel
            IF v_prev_key IS NULL OR v_prev_key <> q.L_SHP_SHIP_CD || '|' || q.L_SHP_IMO_CD || '|' || q.L_SHP_VSSL_ARBC_NAME
                                                   || '|' || q.L_SHP_NTLY_CTRY_CD || '|' || q.L_SHP_SHIP_TYPE_CD THEN
                IF v_prev_key IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_key := q.L_SHP_SHIP_CD || '|' || q.L_SHP_IMO_CD || '|' || q.L_SHP_VSSL_ARBC_NAME
                              || '|' || q.L_SHP_NTLY_CTRY_CD || '|' || q.L_SHP_SHIP_TYPE_CD;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:1px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('رقم السفينة :', q.L_SHP_SHIP_CD) || '</td><td>'
                                         || LABEL_VALUE ('اسم السفينة (عربي) :', q.L_SHP_VSSL_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('اسم السفينة (إنجليزي) :', q.L_SHP_VSSL_ENG_NAME) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('جنسيتها :', CF_SHIP_CTRY_NMFormula (q.L_SHP_NTLY_CTRY_CD)) || '</td><td>'
                                         || LABEL_VALUE ('نوعها :', CF_SHIP_TYPE_NAMEFormula (q.L_SHP_SHIP_TYPE_CD)) || '</td><td>'
                                         || LABEL_VALUE ('رقم IMO :', q.L_SHP_IMO_CD)
                                         || '</td></tr></tbody></table>');
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>نوعه</th><th>تاريخه</th><th>رقم المانفيست</th><th>تاريخ المغادرة</th><th>تاريخ الوصول</th><th>جمرك المانفيست</th></tr></thead><tbody>');
            END IF;
            -- g_vm: one manifest (column order of the RDF, right to left)
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (CF_MFST_TYPE_DESCFormula (q.VM_MFST_TYPE))
                                     || HTML_CELL (TO_CHAR (q.VM_MFST_DT, 'MI-MM-RRRR')) || HTML_CELL (q.VM_MFST_NBR)
                                     || HTML_CELL (TO_CHAR (q.VM_UNLD_DT, 'MI-MM-RRRR'))
                                     || HTML_CELL (TO_CHAR (q.ARRVL_DT, 'MI-MM-RRRR'))
                                     || HTML_CELL (q.VM_PORT_NAME, 'text-align:right;') || '</tr>');
        END LOOP;
        IF v_prev_key IS NOT NULL THEN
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
    END ARD_SPSS8195;
END SPSS8195_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8195_ARD FOR LIB_APX_USR.SPSS8195_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8195_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8195_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8195_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8195_ARD TO CUSTOMS;
