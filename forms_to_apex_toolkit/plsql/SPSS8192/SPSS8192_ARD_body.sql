-- =============================================================================
-- Package body: SPSS8192_ARD   (matches SPSS8192_ARD_spec.sql)   Version: 001
-- Layout of SPSS8192.rdf (right to left):
--   margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name (V_PORT_NAME_SEC1), التاريخ /
--            الموافق / الرقم, title P_MODULE_NAME + CF_date + CF_title_shp_ag, footer رقم التقرير / تاريخه + page
--   G_SHPG_AGNT_NBR (agent): وكيل الشحن: SHPG_AGNT_NBR + L_SHAG_AGNT_ARBC_NAME
--   G_MFST_TYPE2 (manifest): رقم المانفيست, تاريخ المانفيست, رقم الرحلة, السفينـة, تاريخ الوصول, عدد البوالص الزيادة, البوالص العادية
--   agent footer: عدد المانفيستات الزيادة (CS_1), اجمالى البوالص الزيادة (CS_2)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8192_ARD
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

    FUNCTION ARD_SPSS8192 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER7   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER8   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER9   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB
    IS
        retVal                 CLOB;
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_start_dt             DATE := TO_DATE (P_PARAMETER2, 'YYYY-MM-MI');
        v_end_dt               DATE := TO_DATE (P_PARAMETER3, 'YYYY-MM-MI');
        v_p_mfst_nbr           VARCHAR2 (100) := TRIM (P_PARAMETER4);
        v_p_mfst_dt            DATE := TO_DATE (P_PARAMETER5, 'YYYY-MM-MI');
        v_p_ship_agent_nbr     VARCHAR2 (100) := TRIM (P_PARAMETER6);
        v_p_shmnt_agnt_name    VARCHAR2 (4000) := P_PARAMETER7;
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER8;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER9;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_cf_date              VARCHAR2 (300);   -- CF_date
        v_cf_title             VARCHAR2 (400);   -- CF_title_shp_ag
        v_prev_agent           NUMBER;           -- G_SHPG_AGNT_NBR اللي فات (break)
        v_cs_1                 NUMBER := 0;      -- CS_1 (sum CF_EXCESS_MFST)
        v_cs_2                 NUMBER := 0;      -- CS_2 (sum EXCESS_BLS)
    BEGIN
        DBMS_LOB.createtemporary (retVal, TRUE);

        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        -- CF_date
        IF v_start_dt IS NOT NULL AND v_end_dt IS NOT NULL THEN
            v_cf_date := 'مــــن تاريخ : ' || TO_CHAR (v_start_dt, 'MI-MM-YYYY') || ' إلـــى تاريخ : '
                         || TO_CHAR (v_end_dt, 'MI-MM-YYYY');
        END IF;
        -- CF_title_shp_ag
        IF v_p_shmnt_agnt_name IS NOT NULL THEN
            v_cf_title := 'لوكيل الشحن: ' || v_p_shmnt_agnt_name;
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
      <p style="text-align:center;margin:2px;"><span style="color:#0e0f50;font-size:12px;">' || APEX_ESCAPE.HTML (TRIM (v_cf_date || '   ' || v_cf_title)) || '</span></p>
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

        -- Q_1 من الـ RDF (أعمدة الـ layout)، نفس الـ FROM / WHERE
        FOR q IN (SELECT MF.SHPG_AGNT_NBR SHPG_AGNT_NBR,
                         L_SHAG.AGNT_ARBC_NAME L_SHAG_AGNT_ARBC_NAME,
                         MF.MFST_NBR MFST_NBR2,
                         MF.MFST_DT MFST_DT2,
                         VM.VYG_NBR VYG_NBR,
                         ' ' || L_SHP.VSSL_ARBC_NAME L_SHP_VSSL_ARBC_NAME,
                         VM.ARRVL_DT ARRVL_DT,
                         MF.EXCESS_BLS EXCESS_BLS,
                         MF.AGNT_TOT_BLS AGNT_TOT_BLS
                    FROM SHIPS L_SHP,
                         VSSL_MFSTS VM,
                         SHPG_AGNTS L_SHAG,
                         MFST_FRAMES MF
                   WHERE (   (    v_start_dt IS NOT NULL AND v_end_dt IS NOT NULL
                              AND MF.PORT_CD = v_p_curr_port_cd AND MF.MFST_TYPE = 1 AND MF.MFST_NBR > 0
                              AND TO_CHAR (MF.MFST_DT, 'YYYY-MM-MI') BETWEEN TO_CHAR (v_start_dt, 'YYYY-MM-MI')
                                                                         AND TO_CHAR (v_end_dt, 'YYYY-MM-MI'))
                          OR (    v_start_dt IS NULL
                              AND MF.PORT_CD = v_p_curr_port_cd AND MF.MFST_TYPE = 1 AND MF.MFST_NBR = v_p_mfst_nbr
                              AND TO_CHAR (MF.MFST_DT, 'YYYY-MM-MI') = TO_CHAR (v_p_mfst_dt, 'YYYY-MM-MI'))) AND
                         MF.SHPG_AGNT_NBR = L_SHAG.SHPG_AGNT_NBR AND
                         MF.PORT_CD = VM.PORT_CD AND
                         MF.MFST_TYPE = VM.MFST_TYPE AND
                         MF.MFST_NBR = VM.MFST_NBR AND
                         MF.MFST_DT = VM.MFST_DT AND
                         MF.SHPG_AGNT_NBR = NVL (v_p_ship_agent_nbr, MF.SHPG_AGNT_NBR) AND
                         VM.PORT_CD = L_SHP.PORT_CD AND
                         VM.SHIP_CD = L_SHP.SHIP_CD AND
                         MF.EXCESS_BLS > 0
                   ORDER BY MF.SHPG_AGNT_NBR, VM.MFST_DT, VM.MFST_NBR)
        LOOP
            -- G_SHPG_AGNT_NBR: break on the shipping agent
            IF v_prev_agent IS NULL OR v_prev_agent <> q.SHPG_AGNT_NBR THEN
                IF v_prev_agent IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table><table class="grp" dir="rtl"><tbody><tr><td>'
                                             || LABEL_VALUE ('عدد المانفيستات الزيادة:', v_cs_1) || '</td><td>'
                                             || LABEL_VALUE ('اجمالى البوالص الزيادة:', v_cs_2) || '</td></tr></tbody></table>');
                END IF;
                v_prev_agent := q.SHPG_AGNT_NBR;
                v_cs_1 := 0;
                v_cs_2 := 0;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:1px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('وكيل الشحن:', q.SHPG_AGNT_NBR || '  ' || q.L_SHAG_AGNT_ARBC_NAME)
                                         || '</td></tr></tbody></table>');
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>رقم المانفيست</th><th>تاريخ المانفيست</th><th>رقم الرحلة</th><th>السفينـة</th><th>تاريخ الوصول</th><th>عدد البوالص الزيادة</th><th>البوالص العادية</th></tr></thead><tbody>');
            END IF;
            -- G_MFST_TYPE2: one manifest of the agent
            v_cs_1 := v_cs_1 + CASE WHEN NVL (q.EXCESS_BLS, 0) = 0 THEN 0 ELSE 1 END;   -- CF_EXCESS_MFST
            v_cs_2 := v_cs_2 + NVL (q.EXCESS_BLS, 0);
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.MFST_NBR2) || HTML_CELL (TO_CHAR (q.MFST_DT2, 'MI-MM-YYYY'))
                                     || HTML_CELL (q.VYG_NBR) || HTML_CELL (q.L_SHP_VSSL_ARBC_NAME, 'text-align:right;')
                                     || HTML_CELL (TO_CHAR (q.ARRVL_DT, 'MI-MM-YYYY'))
                                     || HTML_CELL (q.EXCESS_BLS) || HTML_CELL (q.AGNT_TOT_BLS) || '</tr>');
        END LOOP;
        IF v_prev_agent IS NOT NULL THEN
            dbms_lob.append (retVal, '</tbody></table><table class="grp" dir="rtl"><tbody><tr><td>'
                                     || LABEL_VALUE ('عدد المانفيستات الزيادة:', v_cs_1) || '</td><td>'
                                     || LABEL_VALUE ('اجمالى البوالص الزيادة:', v_cs_2) || '</td></tr></tbody></table>');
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
    END ARD_SPSS8192;
END SPSS8192_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8192_ARD FOR LIB_APX_USR.SPSS8192_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8192_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8192_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8192_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8192_ARD TO CUSTOMS;
