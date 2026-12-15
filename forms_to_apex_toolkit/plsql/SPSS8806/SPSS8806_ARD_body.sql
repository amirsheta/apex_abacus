-- =============================================================================
-- Package body: SPSS8806_ARD   (matches SPSS8806_ARD_spec.sql)   Version: 001
-- Layout of SPSS8806.rdf (main section, right to left):
--   margin : port name (V_PORT_NAME_SEC1), title MODULE_NAME + CF_date, footer رقم التقرير / التاريخ هـ / م + page
--   G_CLRNC_DT5: التاريخ | عدد الحاويات النمطية التي لم يطبع لها بيان (الساحة / الإيداع / مسافنة) | عدد الحاويات النمطية المطبوع لها بيان استيراد ولم تفسح (وارد: عمود لكل حالة CF_DCLTN_STA_DESC, across)
--   الـمـجـمـــــوع CS_1..CS_3 + CP_*; إجمالي لكل نوع CF_CS_SUM1 / CS_TOTAL_CPS; إجمالي كلي للحاويات بالجمرك CF_ALL_CNTNRS
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8806_ARD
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

    FUNCTION ARD_SPSS8806 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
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
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER4;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER5;
        v_p_date_select        VARCHAR2 (10) := NVL (TRIM (P_PARAMETER6), '1');
        v_p_port_type          VARCHAR2 (10) := TRIM (P_PARAMETER7);
        v_end_last             DATE := TO_DATE (P_PARAMETER3, 'YYYY-MM-MI') + 1 - 1 / 86400;   -- spec D5
        v_data_port_cd         VARCHAR2 (100);   -- AfterPForm: P_PORT_TYPE 2 -> 30
        v_port_name            VARCHAR2 (100);   -- PORT_NAME / V_PORT_NAME_SEC1
        v_title                VARCHAR2 (250);   -- CF_date
        TYPE t_num IS TABLE OF NUMBER INDEX BY PLS_INTEGER;
        TYPE t_txt IS TABLE OF VARCHAR2 (200) INDEX BY PLS_INTEGER;
        v_codes                t_num;   -- columns of G_TYPE_NAME (DCLTN_STA_CD4)
        v_descs                t_txt;   -- CF_DCLTN_STA_DESC
        v_cp                   t_num;   -- CP_1 / CP_3..CP_7 / CP_999 by position
        v_day                  t_num;   -- CNTNR_COUNT4 of the day by position
        v_area NUMBER; v_deposit NUMBER; v_tranship NUMBER;   -- CS_IMP_CNTNRS_AREA / DEPOSIT / TRANSHIP
        s_area NUMBER := 0; s_deposit NUMBER := 0; s_tranship NUMBER := 0;   -- CS_1 CS_2 CS_3
        s_total_cps NUMBER := 0;   -- CS_TOTAL_CPS
        v_row                  VARCHAR2 (32767);
    BEGIN
        DBMS_LOB.createtemporary (retVal, TRUE);

        -- AfterPForm
        v_data_port_cd := CASE WHEN v_p_port_type = '2' THEN '30' ELSE v_p_curr_port_cd END;
        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        IF v_p_date_select = '1' THEN
            v_start_dt := NULL;   -- START_DT invisible in the form
        END IF;
        -- MODULE_NAMEFormula: START_DT <> END_DT -> name; else name || ' بتاريخ ' || START_DT (NULL compare -> else)
        IF NOT (v_start_dt <> v_end_dt) OR v_start_dt IS NULL THEN
            v_p_module_name := v_p_module_name || ' بتاريخ ' || TO_CHAR (v_start_dt, 'MI-MM-RRRR');
        END IF;
        IF v_p_date_select = '2' THEN   -- CF_dateFormula
            v_title := ' خلال الفترة من : ' || TO_CHAR (v_start_dt, 'MI-MM-RRRR') || ' إلى: ' || TO_CHAR (v_end_dt, 'MI-MM-RRRR');
        ELSE
            v_title := ' حتى تاريخ : ' || TO_CHAR (v_end_dt, 'MI-MM-RRRR');
        END IF;
        -- G_TYPE_NAME columns: the DCLTN_STATUS rows of the UNION in Q_IMP_CNTNRS_UNCLEARD (+ 999 أخرى - spec D4)
        FOR c IN (SELECT DISTINCT DECODE (DS.DCLTN_STA_CD, 1, 1, 3, 3, 4, 4, 5, 5, 6, 6, 7, 7, 999) DCLTN_STA_CD4
                    FROM DCLTN_STATUS DS
                   WHERE DS.DCLTN_TYPE_CD = 1
                  UNION
                  SELECT 999 FROM DUAL
                   ORDER BY 1)
        LOOP
            v_codes (v_codes.COUNT + 1) := c.DCLTN_STA_CD4;
            v_cp (v_codes.COUNT) := 0;
            BEGIN   -- CF_DCLTN_STA_DESCFormula
                SELECT DCLTN_STA_DESC INTO v_descs (v_codes.COUNT)
                  FROM DCLTN_STATUS
                 WHERE DCLTN_TYPE_CD = 1 AND DCLTN_STA_CD = c.DCLTN_STA_CD4;
            EXCEPTION
                WHEN OTHERS THEN
                    v_descs (v_codes.COUNT) := 'أخرى';
            END;
        END LOOP;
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

        v_row := '<table class="data" dir="rtl"><thead><tr><th rowspan="3">التاريخ</th>'
                 || '<th colspan="3" rowspan="2">عدد الحاويات النمطية التي لم يطبع لها بيان</th>'
                 || '<th colspan="' || v_codes.COUNT || '">عدد الحاويات النمطية المطبوع لها بيان استيراد ولم تفسح</th></tr>'
                 || '<tr><th colspan="' || v_codes.COUNT || '">وارد</th></tr>'
                 || '<tr><th>الساحة</th><th>الإيداع</th><th>مسافنة</th>';
        FOR i IN 1 .. v_codes.COUNT LOOP
            v_row := v_row || '<th>' || APEX_ESCAPE.HTML (v_descs (i)) || '</th>';
        END LOOP;
        dbms_lob.append (retVal, v_row || '</tr></thead><tbody>');
        -- G_CLRNC_DT5 = Q_CLRNCE_DT
        FOR d IN (SELECT DISTINCT VM.UNLD_DT UNLD_DT0
                    FROM VSSL_MFSTS VM
                   WHERE VM.PORT_CD = v_data_port_cd
                     AND ((VM.UNLD_DT <= v_end_last AND v_p_date_select = '1')
                          OR (VM.UNLD_DT BETWEEN v_start_dt AND v_end_last AND v_p_date_select = '2'))
                     AND VM.MFST_TYPE = 1
                   ORDER BY VM.UNLD_DT)
        LOOP
            -- Q_IMP_CNTNRS_AREA_NODCLTN (yard 0 without a printed declaration, transshipment area 4 without TRNST_SHPMNTS)
            SELECT SUM (DECODED) INTO v_area FROM (
                SELECT DISTINCT VC.PORT_CD, VC.MFST_TYPE, VC.MFST_NBR, VC.MFST_DT, VC.CNTNR_SEQ,
                       DECODE (CT.TYPE_SIZE, 20, 1, 2) DECODED
                  FROM VSSL_BL_ITEMS L_VBI, VSSL_CNTNRS VC, CNTNR_TYPES CT, VSSL_MFSTS VM
                 WHERE L_VBI.CNTNR_SEQ IS NOT NULL
                   AND VC.PORT_CD = L_VBI.PORT_CD AND VC.MFST_TYPE = L_VBI.MFST_TYPE AND VC.MFST_NBR = L_VBI.MFST_NBR
                   AND VC.MFST_DT = L_VBI.MFST_DT AND VC.CNTNR_SEQ = L_VBI.CNTNR_SEQ
                   AND CT.CNTNR_TYPE_CD = VC.CNTNR_TYPE_CD
                   AND VM.PORT_CD = v_data_port_cd AND VM.UNLD_DT = d.UNLD_DT0 AND VM.MFST_TYPE = 1
                   AND VM.PORT_CD = VC.PORT_CD AND VM.MFST_TYPE = VC.MFST_TYPE AND VM.MFST_NBR = VC.MFST_NBR
                   AND VM.MFST_DT = VC.MFST_DT
                   AND VC.STRG_LOC_CD IN (0, 4)
                   AND ((VC.STRG_LOC_CD = 0 AND (NOT EXISTS (SELECT 1 FROM SEA_DLVY_ORDERS SDO, SEA_DLVY_ITEMS SDI
                                  WHERE L_VBI.PORT_CD = SDI.MFST_PORT_CD AND L_VBI.MFST_TYPE = SDI.MFST_TYPE AND L_VBI.MFST_DT = SDI.MFST_DT
                                    AND L_VBI.MFST_NBR = SDI.MFST_NBR AND L_VBI.BL_SEQ = SDI.BL_SEQ
                                    AND L_VBI.ITEM_SEQ = SDI.ITEM_SEQ
                                    AND SDI.PORT_CD = SDO.PORT_CD AND SDI.SHPG_AGNT_NBR = SDO.SHPG_AGNT_NBR
                                    AND SDI.DO_NBR = SDO.DO_NBR AND SDI.DO_ISS_DT = SDO.DO_ISS_DT)
                     OR EXISTS (SELECT 1 FROM SEA_DLVY_ORDERS SDO, SEA_DLVY_ITEMS SDI
                                 WHERE SDO.DCLTN_ISN IS NULL AND SDO.STATS_DCLTN_ISN IS NULL
                                    AND L_VBI.PORT_CD = SDI.MFST_PORT_CD AND L_VBI.MFST_TYPE = SDI.MFST_TYPE AND L_VBI.MFST_DT = SDI.MFST_DT
                                    AND L_VBI.MFST_NBR = SDI.MFST_NBR AND L_VBI.BL_SEQ = SDI.BL_SEQ
                                    AND L_VBI.ITEM_SEQ = SDI.ITEM_SEQ
                                    AND SDI.PORT_CD = SDO.PORT_CD AND SDI.SHPG_AGNT_NBR = SDO.SHPG_AGNT_NBR
                                    AND SDI.DO_NBR = SDO.DO_NBR AND SDI.DO_ISS_DT = SDO.DO_ISS_DT)))
                        OR (VC.STRG_LOC_CD = 4
                            AND NOT EXISTS (SELECT 1 FROM TRNST_SHPMNTS TS
                                             WHERE TS.SDP_PORT_CD = L_VBI.PORT_CD AND TS.VSSL_MFST_TYPE = L_VBI.MFST_TYPE
                                               AND TS.VSSL_MFST_NBR = L_VBI.MFST_NBR AND TS.VSSL_MFST_DT = L_VBI.MFST_DT
                                               AND TS.VSSL_BL_SEQ = L_VBI.BL_SEQ AND TS.VSSL_ITEM_SEQ = L_VBI.ITEM_SEQ))));
            -- Q_IMP_CNTNRS_DEPOSIT_NODCLTN (deposit 1 / 2 without a printed declaration)
            SELECT SUM (DECODED) INTO v_deposit FROM (
                SELECT DISTINCT VC.PORT_CD, VC.MFST_TYPE, VC.MFST_NBR, VC.MFST_DT, VC.CNTNR_SEQ,
                       DECODE (CT.TYPE_SIZE, 20, 1, 2) DECODED
                  FROM VSSL_BL_ITEMS L_VBI, VSSL_CNTNRS VC, CNTNR_TYPES CT, VSSL_MFSTS VM
                 WHERE L_VBI.CNTNR_SEQ IS NOT NULL
                   AND VC.PORT_CD = L_VBI.PORT_CD AND VC.MFST_TYPE = L_VBI.MFST_TYPE AND VC.MFST_NBR = L_VBI.MFST_NBR
                   AND VC.MFST_DT = L_VBI.MFST_DT AND VC.CNTNR_SEQ = L_VBI.CNTNR_SEQ
                   AND CT.CNTNR_TYPE_CD = VC.CNTNR_TYPE_CD
                   AND VM.PORT_CD = v_data_port_cd AND VM.UNLD_DT = d.UNLD_DT0 AND VM.MFST_TYPE = 1
                   AND VM.PORT_CD = VC.PORT_CD AND VM.MFST_TYPE = VC.MFST_TYPE AND VM.MFST_NBR = VC.MFST_NBR
                   AND VM.MFST_DT = VC.MFST_DT
                   AND VC.STRG_LOC_CD IN (1, 2)
                   AND (NOT EXISTS (SELECT 1 FROM SEA_DLVY_ORDERS SDO, SEA_DLVY_ITEMS SDI
                                  WHERE L_VBI.PORT_CD = SDI.MFST_PORT_CD AND L_VBI.MFST_TYPE = SDI.MFST_TYPE AND L_VBI.MFST_DT = SDI.MFST_DT
                                    AND L_VBI.MFST_NBR = SDI.MFST_NBR AND L_VBI.BL_SEQ = SDI.BL_SEQ
                                    AND L_VBI.ITEM_SEQ = SDI.ITEM_SEQ
                                    AND SDI.PORT_CD = SDO.PORT_CD AND SDI.SHPG_AGNT_NBR = SDO.SHPG_AGNT_NBR
                                    AND SDI.DO_NBR = SDO.DO_NBR AND SDI.DO_ISS_DT = SDO.DO_ISS_DT)
                     OR EXISTS (SELECT 1 FROM SEA_DLVY_ORDERS SDO, SEA_DLVY_ITEMS SDI
                                 WHERE SDO.DCLTN_ISN IS NULL AND SDO.STATS_DCLTN_ISN IS NULL
                                    AND L_VBI.PORT_CD = SDI.MFST_PORT_CD AND L_VBI.MFST_TYPE = SDI.MFST_TYPE AND L_VBI.MFST_DT = SDI.MFST_DT
                                    AND L_VBI.MFST_NBR = SDI.MFST_NBR AND L_VBI.BL_SEQ = SDI.BL_SEQ
                                    AND L_VBI.ITEM_SEQ = SDI.ITEM_SEQ
                                    AND SDI.PORT_CD = SDO.PORT_CD AND SDI.SHPG_AGNT_NBR = SDO.SHPG_AGNT_NBR
                                    AND SDI.DO_NBR = SDO.DO_NBR AND SDI.DO_ISS_DT = SDO.DO_ISS_DT)));
            -- Q_IMP_CNTNRS_TRANSHIP_NODCLTN (3 / 5 without TRANSHP_ITEMS)
            SELECT SUM (DECODED) INTO v_tranship FROM (
                SELECT DISTINCT VC.PORT_CD, VC.MFST_TYPE, VC.MFST_NBR, VC.MFST_DT, VC.CNTNR_SEQ,
                       DECODE (CT.TYPE_SIZE, 20, 1, 2) DECODED
                  FROM VSSL_BL_ITEMS L_VBI, VSSL_CNTNRS VC, CNTNR_TYPES CT, VSSL_MFSTS VM
                 WHERE L_VBI.CNTNR_SEQ IS NOT NULL
                   AND VC.PORT_CD = L_VBI.PORT_CD AND VC.MFST_TYPE = L_VBI.MFST_TYPE AND VC.MFST_NBR = L_VBI.MFST_NBR
                   AND VC.MFST_DT = L_VBI.MFST_DT AND VC.CNTNR_SEQ = L_VBI.CNTNR_SEQ
                   AND CT.CNTNR_TYPE_CD = VC.CNTNR_TYPE_CD
                   AND VM.PORT_CD = v_data_port_cd AND VM.UNLD_DT = d.UNLD_DT0 AND VM.MFST_TYPE = 1
                   AND VM.PORT_CD = VC.PORT_CD AND VM.MFST_TYPE = VC.MFST_TYPE AND VM.MFST_NBR = VC.MFST_NBR
                   AND VM.MFST_DT = VC.MFST_DT
                   AND VC.STRG_LOC_CD IN (3, 5)
                   AND NOT EXISTS (SELECT 1 FROM TRANSHP_ITEMS TI
                                    WHERE TI.PORT_CD = L_VBI.PORT_CD AND TI.MFST_TYPE = L_VBI.MFST_TYPE
                                      AND TI.MFST_NBR = L_VBI.MFST_NBR AND TI.MFST_DT = L_VBI.MFST_DT
                                      AND TI.BL_SEQ = L_VBI.BL_SEQ AND TI.ITEM_SEQ = L_VBI.ITEM_SEQ));
            v_area := NVL (v_area, 0); v_deposit := NVL (v_deposit, 0); v_tranship := NVL (v_tranship, 0);
            s_area := s_area + v_area; s_deposit := s_deposit + v_deposit; s_tranship := s_tranship + v_tranship;
            FOR i IN 1 .. v_codes.COUNT LOOP
                v_day (i) := 0;
            END LOOP;
            -- Q_IMP_CNTNRS_UNCLEARD (printed declaration DCLTN_TYPE_CD 1 / 2, not cleared, status not 9 / 12)
            FOR u IN (SELECT DECODE (DCLTN_STA_CD4, 1, 1, 3, 3, 4, 4, 5, 5, 6, 6, 7, 7, 999) DCLTN_STA_CD4,
                             SUM (DECODED) CNTNR_COUNT4
                        FROM (SELECT DISTINCT DCLTN.DCLTN_STA_CD DCLTN_STA_CD4, VC.PORT_CD, VC.MFST_TYPE, VC.MFST_NBR,
                                     VC.MFST_DT, VC.CNTNR_SEQ, DECODE (CT.TYPE_SIZE, 20, 1, 2) DECODED
                                FROM SEA_DLVY_ORDERS SDO, SEA_DLVY_ITEMS SDI, VSSL_BL_ITEMS L_VBI, VSSL_CNTNRS VC,
                                     DECLARATIONS DCLTN, CNTNR_TYPES CT, VSSL_MFSTS VM
                               WHERE VM.PORT_CD = v_data_port_cd AND VM.UNLD_DT = d.UNLD_DT0 AND VM.MFST_TYPE = 1
                   AND VM.PORT_CD = VC.PORT_CD AND VM.MFST_TYPE = VC.MFST_TYPE AND VM.MFST_NBR = VC.MFST_NBR
                   AND VM.MFST_DT = VC.MFST_DT
                                 AND DCLTN.DCLTN_STA_CD NOT IN (9, 12)
                                 AND (DCLTN.DCLTN_TYPE_CD IN (1, 2) AND DCLTN.CLRNC_DT IS NULL)
                                 AND SDO.PORT_CD = DCLTN.PORT_CD AND SDO.DCLTN_ISN = DCLTN.DCLTN_ISN
                                 AND L_VBI.PORT_CD = SDI.MFST_PORT_CD AND L_VBI.MFST_TYPE = SDI.MFST_TYPE AND L_VBI.MFST_DT = SDI.MFST_DT
                                    AND L_VBI.MFST_NBR = SDI.MFST_NBR AND L_VBI.BL_SEQ = SDI.BL_SEQ
                                    AND L_VBI.ITEM_SEQ = SDI.ITEM_SEQ
                                    AND SDI.PORT_CD = SDO.PORT_CD AND SDI.SHPG_AGNT_NBR = SDO.SHPG_AGNT_NBR
                                    AND SDI.DO_NBR = SDO.DO_NBR AND SDI.DO_ISS_DT = SDO.DO_ISS_DT
                                 AND L_VBI.CNTNR_SEQ IS NOT NULL
                   AND VC.PORT_CD = L_VBI.PORT_CD AND VC.MFST_TYPE = L_VBI.MFST_TYPE AND VC.MFST_NBR = L_VBI.MFST_NBR
                   AND VC.MFST_DT = L_VBI.MFST_DT AND VC.CNTNR_SEQ = L_VBI.CNTNR_SEQ
                   AND CT.CNTNR_TYPE_CD = VC.CNTNR_TYPE_CD)
                       GROUP BY DECODE (DCLTN_STA_CD4, 1, 1, 3, 3, 4, 4, 5, 5, 6, 6, 7, 7, 999))
            LOOP
                FOR i IN 1 .. v_codes.COUNT LOOP
                    IF v_codes (i) = u.DCLTN_STA_CD4 THEN
                        v_day (i) := v_day (i) + NVL (u.CNTNR_COUNT4, 0);
                    END IF;
                END LOOP;
            END LOOP;
            v_row := '<tr>' || HTML_CELL (TO_CHAR (d.UNLD_DT0, 'MI-MM-RRRR'))
                     || HTML_CELL (v_area) || HTML_CELL (v_deposit) || HTML_CELL (v_tranship);
            FOR i IN 1 .. v_codes.COUNT LOOP   -- CF_1: CP_<status> += CNTNR_COUNT4
                v_cp (i) := v_cp (i) + v_day (i);
                s_total_cps := s_total_cps + v_day (i);
                v_row := v_row || HTML_CELL (v_day (i));
            END LOOP;
            dbms_lob.append (retVal, v_row || '</tr>');
        END LOOP;
        -- الـمـجـمـــــوع: CS_1 CS_2 CS_3 | CP_*
        v_row := '<tr style="font-weight:bold;"><td>الـمـجـمـــــوع</td>'
                 || HTML_CELL (s_area) || HTML_CELL (s_deposit) || HTML_CELL (s_tranship);
        FOR i IN 1 .. v_codes.COUNT LOOP
            v_row := v_row || HTML_CELL (v_cp (i));
        END LOOP;
        dbms_lob.append (retVal, v_row || '</tr>'
                                 -- إجمالي لكل نوع: CF_CS_SUM1 = CS_1 + CS_2 + CS_3 | CS_TOTAL_CPS
                                 || '<tr style="font-weight:bold;"><td>إجمالي لكل نوع</td>'
                                 || '<td colspan="3">' || APEX_ESCAPE.HTML (s_area + s_deposit + s_tranship) || '</td>'
                                 || '<td colspan="' || v_codes.COUNT || '">' || APEX_ESCAPE.HTML (s_total_cps) || '</td></tr>'
                                 -- إجمالي كلي للحاويات بالجمرك: CF_ALL_CNTNRS
                                 || '<tr style="font-weight:bold;"><td>إجمالي كلي للحاويات بالجمرك</td>'
                                 || '<td colspan="' || (3 + v_codes.COUNT) || '">'
                                 || APEX_ESCAPE.HTML (s_area + s_deposit + s_tranship + s_total_cps) || '</td></tr>'
                                 || '</tbody></table>');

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
    END ARD_SPSS8806;
END SPSS8806_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8806_ARD FOR LIB_APX_USR.SPSS8806_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8806_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8806_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8806_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8806_ARD TO CUSTOMS;
