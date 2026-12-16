-- =============================================================================
-- Package body: SPSS8120_ARD   (matches SPSS8120_ARD_spec.sql)   Version: 001
-- Layout of SPSS8120.rdf (main section Landscape, right to left):
--   margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name (V_PORT_NAME_SEC1), التاريخ /
--            الموافق / الرقم, title P_MODULE_NAME + CF_TITLE + من تاريخ / الى تاريخ, footer report number +
--            dates + page - here the IMPR ARD margin (logo in the middle, as IMPR2110_ARD / SPSS8809_ARD)
--   R_2 (G_PORT_CD, per vessel + manifest type): IMO, رمز الباخرة, اسم البـاخرة, جنسية الباخرة, نوع المانفيست (CF_1)
--   R_3 (G_L_CTRY_CTRY_CD, one line per manifest): رقم المانفيست, تاريخ المنافست, رقم الوكيل الملاحي,
--            اسم الوكيل الملاحـي, رقم الرحلة, تاريخ الوصول, تاريخ التفريغ, تاريخ الإبحار (dates MI-MM-RRRR)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8120_ARD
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

    -- CF_1Formula من الـ RDF: اسم نوع المانفيست (الـ bind :MFST_TYPE بقى parameter)
    function CF_1Formula (MFST_TYPE NUMBER) return VARCHAR2 is
     V_MEANING CG_REF_CODES.RV_MEANING%TYPE;
    begin
      SELECT CG.RV_MEANING
      INTO V_MEANING
      FROM CG_REF_CODES CG
      WHERE CG.RV_DOMAIN = 'MFST_TYPES' AND
          CG.RV_LOW_VALUE = CF_1Formula.MFST_TYPE;
           RETURN(V_MEANING);
    -- الـ RDF من غير exception: نوع مش موجود في CG_REF_CODES كان بيوقف التقرير؛ هنا بيطبع فاضي
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN (NULL);
    end;

    -- CF_TITLEFormula من الـ RDF: [نوع المانفيست] أو [جميع أنواع المانفيست]
    function CF_TITLEFormula (P_MFST_TYPE VARCHAR2) return VARCHAR2 is
    X  VARCHAR2(100);
    begin
    	IF CF_TITLEFormula.P_MFST_TYPE IS NOT NULL THEN
        SELECT RV_MEANING INTO X
        FROM CG_REF_CODES
        WHERE RV_DOMAIN='MFST_TYPES' AND
        RV_LOW_VALUE = CF_TITLEFormula.P_MFST_TYPE;
        X:= '['||X||']';
        RETURN (X);
    	ELSE
    		X:= '[جميع أنواع المانفيست]';
    		RETURN (X);
    		END IF;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN (NULL);
    end;

    FUNCTION ARD_SPSS8120 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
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
        v_p_ship_cd            VARCHAR2 (100) := TRIM (P_PARAMETER2);
        v_p_imo_cd             VARCHAR2 (100) := TRIM (P_PARAMETER3);
        v_p_mfst_type          VARCHAR2 (100) := TRIM (P_PARAMETER4);
        v_start_dt             DATE := TO_DATE (P_PARAMETER5, 'YYYY-MM-MI');
        v_end_dt               DATE := TO_DATE (P_PARAMETER6, 'YYYY-MM-MI');
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER7;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER8;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_prev_key             VARCHAR2 (4000);  -- G_PORT_CD اللي فات (break)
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
      <p style="text-align:center;margin:2px;"><span style="color:#0e0f50;font-size:12px;">' || APEX_ESCAPE.HTML (CF_TITLEFormula (v_p_mfst_type) || '  من تاريخ : ' || TO_CHAR (v_start_dt, 'MI-MM-RRRR') || '  الى تاريخ: ' || TO_CHAR (v_end_dt, 'MI-MM-RRRR')) || '</span></p>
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

        -- Q_1 من الـ RDF، نفس الـ FROM / WHERE؛ الترتيب = أعمدة break الـ G_PORT_CD ثم MFST_TYPE, MFST_NBR
        FOR q IN (SELECT L_CTRY.CTRY_CD L_CTRY_CTRY_CD,
                         VM.SHIP_CD SHIP_CD2,
                         SHP.VSSL_ARBC_NAME VSSL_ARBC_NAME,
                         L_CTRY.CRTY_ARBC_NAME L_CTRY_CRTY_ARBC_NAME,
                         VM.PORT_CD PORT_CD,
                         VM.MFST_TYPE MFST_TYPE,
                         VM.MFST_NBR MFST_NBR,
                         VM.MFST_YEAR MFST_YEAR,
                         VM.MFST_DT MFST_DT,
                         VM.SHPG_AGNT_NBR SHPG_AGNT_NBR2,
                         SHAG.SHPG_AGNT_NBR SHPG_AGNT_NBR,
                         '  '|| SHAG.AGNT_ARBC_NAME AGNT_ARBC_NAME,
                         VM.VYG_NBR VYG_NBR,
                         VM.ARRVL_DT ARRVL_DT,
                         SHP.SHIP_CD SHIP_CD,
                         VM.UNLD_DT UNLD_DT,
                         VM.DPTR_DT DPTR_DT,
                         SHP.IMO_CD IMO_CD
                    FROM COUNTRIES L_CTRY,
                         SHIPS SHP,
                         SHPG_AGNTS SHAG,
                         VSSL_MFSTS VM
                   WHERE VM.SHPG_AGNT_NBR = SHAG.SHPG_AGNT_NBR AND
                         VM.PORT_CD = SHP.PORT_CD AND
                         VM.SHIP_CD = SHP.SHIP_CD AND
                         SHP.NTLY_CTRY_CD = L_CTRY.CTRY_CD AND
                         VM.PORT_CD = v_p_curr_port_cd AND
                         (v_p_ship_cd IS NULL OR SHP.SHIP_CD = v_p_ship_cd) AND
                         (v_p_mfst_type IS NULL OR VM.MFST_TYPE = v_p_mfst_type) AND
                         (v_p_imo_cd IS NULL OR SHP.IMO_CD = v_p_imo_cd) AND
                         VM.MFST_DT BETWEEN v_start_dt AND v_end_dt
                   ORDER BY SHIP_CD2, MFST_TYPE, L_CTRY_CTRY_CD, IMO_CD, VSSL_ARBC_NAME, PORT_CD, MFST_NBR)
        LOOP
            -- R_2 (G_PORT_CD): break on the vessel + manifest type
            IF v_prev_key IS NULL OR v_prev_key <> q.SHIP_CD2 || '|' || q.MFST_TYPE || '|' || q.PORT_CD THEN
                IF v_prev_key IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_key := q.SHIP_CD2 || '|' || q.MFST_TYPE || '|' || q.PORT_CD;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:1px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('IMO :', q.IMO_CD) || '</td><td>'
                                         || LABEL_VALUE ('رمز الباخرة :', q.SHIP_CD2) || '</td><td>'
                                         || LABEL_VALUE ('اسم البـاخرة :', q.VSSL_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('جنسية الباخرة:', q.L_CTRY_CRTY_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('نوع المانفيست:', CF_1Formula (q.MFST_TYPE))
                                         || '</td></tr></tbody></table>');
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>رقم المانفيست</th><th>تاريخ المنافست</th><th>رقم الوكيل الملاحي</th><th>اسم الوكيل الملاحـي</th><th>رقم الرحلة</th><th>تاريخ الوصول</th><th>تاريخ التفريغ</th><th>تاريخ الإبحار</th></tr></thead><tbody>');
            END IF;
            -- R_3 (G_L_CTRY_CTRY_CD): one manifest
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.MFST_NBR) || HTML_CELL (TO_CHAR (q.MFST_DT, 'MI-MM-RRRR'))
                                     || HTML_CELL (q.SHPG_AGNT_NBR2) || HTML_CELL (q.AGNT_ARBC_NAME, 'text-align:right;')
                                     || HTML_CELL (q.VYG_NBR) || HTML_CELL (TO_CHAR (q.ARRVL_DT, 'MI-MM-RRRR'))
                                     || HTML_CELL (TO_CHAR (q.UNLD_DT, 'MI-MM-RRRR'))
                                     || HTML_CELL (TO_CHAR (q.DPTR_DT, 'MI-MM-RRRR')) || '</tr>');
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
    END ARD_SPSS8120;
END SPSS8120_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8120_ARD FOR LIB_APX_USR.SPSS8120_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8120_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8120_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8120_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8120_ARD TO CUSTOMS;
