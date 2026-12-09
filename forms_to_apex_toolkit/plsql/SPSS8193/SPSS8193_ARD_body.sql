-- =============================================================================
-- Package body: SPSS8193_ARD   (matches SPSS8193_ARD_spec.sql)   Version: 001
-- Layout of SPSS8193.rdf (right to left):
--   margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name, التاريخ / الرقم / المرفقات,
--            title P_MODULE_NAME, footer رقم التقرير / تاريخه + page
--   R_1 / R_14 (declaration): نوع البيان CF_TYPE_NAME, رقمه, تاريخه, مجموعة المعاينة GRP_NAME, اسم المستورد / المصدر,
--            اسم المخلص BRKR_NAME, رقم المخلص LIC_NBR
--   R_3 / R_13 (manifest): رقم المانفيست, تاريخ المانفيست, اسم الباخرة CF_SHIP_NAME, رقم البوليصة / أرقام البوالص (R_6 / R_10)
--   counts: عدد الحاويات - إجمالي حاويات البيان (CF_DCLTN_CNTNR_CNT), حاويات التفريغ (CS_CNTNR_UNLD_AREA_CNT)
--   R_8 / R_2: الحاويات المطلوبة للفحص اليدوي: CNTNR_MRK (across-down)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8193_ARD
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

    -- CF_TYPE_NAMEFormula / CF_TYPE_NAME_EFormula
    FUNCTION CF_TYPE_NAMEFormula (P_DCLTN_TYPE_CD VARCHAR2) RETURN VARCHAR2 IS
    V_RET VARCHAR2(100);
    BEGIN
      SELECT TYPE_NAME INTO V_RET FROM DCLTN_TYPES WHERE TYPE_ID = P_DCLTN_TYPE_CD;
      RETURN(V_RET);
    EXCEPTION
      WHEN OTHERS THEN RETURN(NULL);
    END;

    -- CF_SHIP_NAMEFormula / CF_1Formula (SHIPS of P_CURR_PORT_CD)
    FUNCTION CF_SHIP_NAMEFormula (P_CURR_PORT_CD VARCHAR2, P_SHIP_CD VARCHAR2) RETURN VARCHAR2 IS
    V_NAME VARCHAR2(100);
    BEGIN
      SELECT VSSL_ARBC_NAME INTO V_NAME FROM SHIPS WHERE PORT_CD = P_CURR_PORT_CD AND SHIP_CD = P_SHIP_CD;
      RETURN(V_NAME);
    EXCEPTION
      WHEN OTHERS THEN RETURN(NULL);
    END;

    -- CF_DCLTN_CNTNR_CNTFormula (import, delivery orders) / CF_DCLTN_CNTNR_CNT_EFormula (export, VSSL_BLS)
    FUNCTION CF_DCLTN_CNTNR_CNTFormula (P_CURR_PORT_CD VARCHAR2, P_DCLTN_ISN VARCHAR2, P_DCLTN_MODE VARCHAR2) RETURN NUMBER IS
    V_COUNT NUMBER(10);
    BEGIN
      IF P_DCLTN_MODE = '2' THEN
        SELECT COUNT(DISTINCT VC.CNTNR_MRK) INTO V_COUNT
          FROM VSSL_CNTNRS VC, VSSL_BL_ITEMS VBI, VSSL_BLS VB, DECLARATIONS D
         WHERE VBI.PORT_CD = VC.PORT_CD AND VBI.MFST_TYPE = VC.MFST_TYPE AND VBI.MFST_NBR = VC.MFST_NBR AND
               VBI.MFST_DT = VC.MFST_DT AND VBI.CNTNR_SEQ = VC.CNTNR_SEQ AND
               VBI.PORT_CD = VB.PORT_CD AND VBI.MFST_TYPE = VB.MFST_TYPE AND VBI.MFST_DT = VB.MFST_DT AND
               VBI.MFST_NBR = VB.MFST_NBR AND VBI.BL_SEQ = VB.BL_SEQ AND
               VB.PORT_CD = D.PORT_CD AND VB.DCLTN_ISN = D.DCLTN_ISN AND
               D.PORT_CD = P_CURR_PORT_CD AND D.DCLTN_ISN = P_DCLTN_ISN AND VBI.CNTNR_SEQ IS NOT NULL;
      ELSE
        SELECT COUNT(DISTINCT VC.CNTNR_MRK) INTO V_COUNT
          FROM VSSL_CNTNRS VC, VSSL_BL_ITEMS VBI, SEA_DLVY_ITEMS SDI, SEA_DLVY_ORDERS SDO, DECLARATIONS D
         WHERE VBI.PORT_CD = VC.PORT_CD AND VBI.MFST_TYPE = VC.MFST_TYPE AND VBI.MFST_NBR = VC.MFST_NBR AND
               VBI.MFST_DT = VC.MFST_DT AND VBI.CNTNR_SEQ = VC.CNTNR_SEQ AND
               VBI.PORT_CD = SDI.MFST_PORT_CD AND VBI.MFST_TYPE = SDI.MFST_TYPE AND VBI.MFST_DT = SDI.MFST_DT AND
               VBI.MFST_NBR = SDI.MFST_NBR AND VBI.BL_SEQ = SDI.BL_SEQ AND VBI.ITEM_SEQ = SDI.ITEM_SEQ AND
               SDI.PORT_CD = SDO.PORT_CD AND SDI.SHPG_AGNT_NBR = SDO.SHPG_AGNT_NBR AND SDI.DO_NBR = SDO.DO_NBR AND
               SDI.DO_ISS_DT = SDO.DO_ISS_DT AND
               SDO.PORT_CD = D.PORT_CD AND SDO.DCLTN_ISN = D.DCLTN_ISN AND
               D.PORT_CD = P_CURR_PORT_CD AND D.DCLTN_ISN = P_DCLTN_ISN AND VBI.CNTNR_SEQ IS NOT NULL;
      END IF;
      RETURN(V_COUNT);
    END;

    -- R_3 / R_13: one manifest + its BLs (R_6 / R_10; B_11 "رقم البوليصة" when CS_BILLS = 1, B_16 "أرقام البوالص" when more)
    FUNCTION MANIFEST_HTML (P_MFST_NBR NUMBER, P_MFST_DT DATE, P_SHIP_NAME VARCHAR2, P_BLS VARCHAR2, P_BL_COUNT NUMBER)
       RETURN VARCHAR2 IS
    BEGIN
        RETURN '<table class="grp" dir="rtl"><tbody><tr><td>'
               || LABEL_VALUE ('رقـــــم المــانفيست :', P_MFST_NBR) || '</td><td>'
               || LABEL_VALUE ('تاريخ المانفيست :', TO_CHAR (P_MFST_DT, 'MI-MM-YYYY')) || '</td></tr><tr><td colspan="2">'
               || LABEL_VALUE ('اســــــم البـــــاخــرة :', P_SHIP_NAME) || '</td></tr><tr><td colspan="2">'
               || LABEL_VALUE (CASE WHEN P_BL_COUNT > 1 THEN 'أرقـام البوالـــص :' ELSE 'رقــــــم البوليصــــة :' END, P_BLS)
               || '</td></tr></tbody></table>';
    END MANIFEST_HTML;

    FUNCTION ARD_SPSS8193 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB
    IS
        retVal                 CLOB;
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_p_dcltn_isn          VARCHAR2 (100) := TRIM (P_PARAMETER2);
        v_p_dcltn_mode         VARCHAR2 (100) := TRIM (P_PARAMETER3);
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER4;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER5;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_first                BOOLEAN := TRUE;  -- R_1 / R_14 printed
        v_prev_mfst            VARCHAR2 (100);   -- G_MFST_NBR break (number + date + ship)
        v_bls                  VARCHAR2 (32767); -- R_6 / R_10 BL numbers of the manifest
        v_bl_count             NUMBER := 0;      -- BLs of the manifest (B_11 / B_16)
        v_prev_bl              VARCHAR2 (100);
        v_cntnrs               VARCHAR2 (32767); -- R_8 / R_2 container marks
        v_cntnr_rows           NUMBER := 0;      -- CS_CNTNR_UNLD_AREA_CNT / CS_CNTNR_MRK1
        v_mfst_html            CLOB;             -- the manifests, written after the counts are known
        v_mfst_nbr             NUMBER;
        v_mfst_dt              DATE;
        v_ship_cd              NUMBER;
    BEGIN
        DBMS_LOB.createtemporary (retVal, TRUE);

        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        dbms_lob.createtemporary (v_mfst_html, TRUE);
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

        -- Q_1 (import) / Q_6 (export) من الـ RDF، كل جزء بشرط الـ mode بتاعه
        FOR q IN (SELECT * FROM (SELECT DISTINCT D.DCLTN_TYPE_CD, D.DCLTN_NBR, D.DCLTN_DT, D.GROUP_ID, D.IMPR_NBR, D.LIC_NBR,
                         IMP.ARBC_IMPR_NAME, DG.GRP_NAME, VC.CNTNR_MRK, VC.MFST_NBR, VC.MFST_DT, VM.SHIP_CD,
                         BM.BRKR_NAME, VB.BL_NBR
                    FROM VSSL_CNTNRS VC, VSSL_BL_ITEMS VBI, SEA_DLVY_ITEMS SDI, SEA_DLVY_ORDERS SDO, DECLARATIONS D,
                         VSSL_MFSTS VM, IMPORTERS IMP, DCLTN_GRPS DG, BRKR_MSTR BM, VSSL_BLS VB
                   WHERE NOT EXISTS (SELECT 1 FROM VSSL_CNTNR_INSPCTS VI
                                      WHERE VI.PORT_CD = VC.PORT_CD AND VI.MFST_TYPE = VC.MFST_TYPE AND VI.MFST_NBR = VC.MFST_NBR
                                        AND VI.MFST_DT = VC.MFST_DT AND VI.CNTNR_SEQ = VC.CNTNR_SEQ) AND
                         VBI.PORT_CD = VC.PORT_CD AND VBI.MFST_TYPE = VC.MFST_TYPE AND VBI.MFST_NBR = VC.MFST_NBR AND
                         VBI.MFST_DT = VC.MFST_DT AND VBI.CNTNR_SEQ = VC.CNTNR_SEQ AND
                         VBI.PORT_CD = SDI.MFST_PORT_CD AND VBI.MFST_TYPE = SDI.MFST_TYPE AND VBI.MFST_DT = SDI.MFST_DT AND
                         VBI.MFST_NBR = SDI.MFST_NBR AND VBI.BL_SEQ = SDI.BL_SEQ AND VBI.ITEM_SEQ = SDI.ITEM_SEQ AND
                         SDI.PORT_CD = SDO.PORT_CD AND SDI.SHPG_AGNT_NBR = SDO.SHPG_AGNT_NBR AND SDI.DO_NBR = SDO.DO_NBR AND
                         SDI.DO_ISS_DT = SDO.DO_ISS_DT AND
                         VM.PORT_CD (+) = SDO.PORT_CD AND VM.MFST_TYPE (+) = SDO.MFST_TYPE AND VM.MFST_NBR (+) = SDO.MFST_NBR AND
                         VM.MFST_DT (+) = SDO.MFST_DT AND
                         SDO.PORT_CD = D.PORT_CD AND SDO.DCLTN_ISN = D.DCLTN_ISN AND
                         (D.PORT_CD = v_p_curr_port_cd OR v_p_curr_port_cd IS NULL) AND
                         D.DCLTN_ISN = v_p_dcltn_isn AND
                         IMP.PORT_CD (+) = D.PORT_CD AND IMP.IMPR_NBR (+) = D.IMPR_NBR AND
                         BM.LIC_TYPE (+) = D.LIC_TYPE AND BM.LIC_NBR (+) = D.LIC_NBR AND
                         VBI.PORT_CD = VB.PORT_CD AND VBI.MFST_TYPE = VB.MFST_TYPE AND VBI.MFST_NBR = VB.MFST_NBR AND
                         VBI.MFST_DT = VB.MFST_DT AND VBI.BL_SEQ = VB.BL_SEQ AND
                         DG.PORT_CD (+) = D.PORT_CD AND DG.GRP_ID (+) = D.GROUP_ID AND
                         VBI.CNTNR_SEQ IS NOT NULL AND
                         (v_p_dcltn_mode IS NULL OR v_p_dcltn_mode <> '2')
                  UNION ALL
                  SELECT DISTINCT D.DCLTN_TYPE_CD, D.DCLTN_NBR, D.DCLTN_DT, D.GROUP_ID, D.IMPR_NBR, D.LIC_NBR,
                         IMP.ARBC_IMPR_NAME, DG.GRP_NAME, VC.CNTNR_MRK, VC.MFST_NBR, VC.MFST_DT, VM.SHIP_CD,
                         BM.BRKR_NAME, VB.BL_NBR
                    FROM VSSL_CNTNRS VC, VSSL_BL_ITEMS VBI, DECLARATIONS D, VSSL_MFSTS VM, IMPORTERS IMP, DCLTN_GRPS DG,
                         BRKR_MSTR BM, VSSL_BLS VB
                   WHERE NOT EXISTS (SELECT 1 FROM VSSL_CNTNR_INSPCTS VI
                                      WHERE VI.PORT_CD = VC.PORT_CD AND VI.MFST_TYPE = VC.MFST_TYPE AND VI.MFST_NBR = VC.MFST_NBR
                                        AND VI.MFST_DT = VC.MFST_DT AND VI.CNTNR_SEQ = VC.CNTNR_SEQ) AND
                         VBI.PORT_CD = VC.PORT_CD AND VBI.MFST_TYPE = VC.MFST_TYPE AND VBI.MFST_NBR = VC.MFST_NBR AND
                         VBI.MFST_DT = VC.MFST_DT AND VBI.CNTNR_SEQ = VC.CNTNR_SEQ AND
                         VBI.PORT_CD = VB.PORT_CD AND VBI.MFST_TYPE = VB.MFST_TYPE AND VBI.MFST_DT = VB.MFST_DT AND
                         VBI.MFST_NBR = VB.MFST_NBR AND VBI.BL_SEQ = VB.BL_SEQ AND
                         VM.PORT_CD (+) = VB.PORT_CD AND VM.MFST_TYPE (+) = VB.MFST_TYPE AND VM.MFST_NBR (+) = VB.MFST_NBR AND
                         VM.MFST_DT (+) = VB.MFST_DT AND
                         VB.PORT_CD = D.PORT_CD AND VB.DCLTN_ISN = D.DCLTN_ISN AND
                         (D.PORT_CD = v_p_curr_port_cd OR v_p_curr_port_cd IS NULL) AND
                         D.DCLTN_ISN = v_p_dcltn_isn AND
                         IMP.PORT_CD (+) = D.PORT_CD AND IMP.IMPR_NBR (+) = D.IMPR_NBR AND
                         BM.PORT_CD (+) = D.PORT_CD AND BM.LIC_TYPE (+) = D.LIC_TYPE AND BM.LIC_NBR (+) = D.LIC_NBR AND
                         DG.PORT_CD (+) = D.PORT_CD AND DG.GRP_ID (+) = D.GROUP_ID AND
                         VBI.CNTNR_SEQ IS NOT NULL AND
                         v_p_dcltn_mode = '2')
                   ORDER BY MFST_NBR, MFST_DT, SHIP_CD, BL_NBR, CNTNR_MRK)
        LOOP
            IF v_first THEN   -- R_1 / R_14: the declaration (one DCLTN_ISN)
                v_first := FALSE;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:1px solid #0e0f50;"><tbody><tr><td>'
                    || LABEL_VALUE ('نــــــوع البيــــــــان :', CF_TYPE_NAMEFormula (q.DCLTN_TYPE_CD)) || '</td><td>'
                    || LABEL_VALUE ('رقمــــه :', q.DCLTN_NBR) || '</td><td>'
                    || LABEL_VALUE ('تاريخه :', TO_CHAR (q.DCLTN_DT, 'MI-MM-YYYY')) || '</td></tr><tr><td colspan="3">'
                    || LABEL_VALUE ('مجمـوعــة المعاينة :', q.GRP_NAME) || '</td></tr><tr><td colspan="3">'
                    || LABEL_VALUE (CASE WHEN v_p_dcltn_mode = '2' THEN 'اســــــم المصدر :' ELSE 'اســــــم المســتورد :' END,
                                    q.ARBC_IMPR_NAME) || '</td></tr><tr><td colspan="2">'
                    || LABEL_VALUE ('اســـــــم المخلـــص :', q.BRKR_NAME) || '</td><td>'
                    || LABEL_VALUE ('رقم المخلص :', q.LIC_NBR) || '</td></tr></tbody></table>');
            END IF;
            -- G_MFST_NBR / G_MFST_NBR_E break
            IF v_prev_mfst IS NULL OR v_prev_mfst <> q.MFST_NBR || '|' || TO_CHAR (q.MFST_DT, 'YYYYMMDDHH24MISS') || '|' || q.SHIP_CD THEN
                IF v_prev_mfst IS NOT NULL THEN
                    dbms_lob.append (v_mfst_html, MANIFEST_HTML (v_mfst_nbr, v_mfst_dt, CF_SHIP_NAMEFormula (v_p_curr_port_cd, v_ship_cd), v_bls, v_bl_count));
                END IF;
                v_prev_mfst := q.MFST_NBR || '|' || TO_CHAR (q.MFST_DT, 'YYYYMMDDHH24MISS') || '|' || q.SHIP_CD;
                v_mfst_nbr := q.MFST_NBR;
                v_mfst_dt := q.MFST_DT;
                v_ship_cd := q.SHIP_CD;
                v_bls := NULL;
                v_bl_count := 0;
                v_prev_bl := NULL;
            END IF;
            IF v_prev_bl IS NULL OR v_prev_bl <> q.BL_NBR THEN   -- G_BL_NBR (CS_BILLS)
                v_prev_bl := q.BL_NBR;
                v_bl_count := v_bl_count + 1;
                v_bls := v_bls || CASE WHEN v_bls IS NOT NULL THEN ' ، ' END || q.BL_NBR;
            END IF;
            -- G_CONT_INSPTR / G_CNTNR_MRK_E: one container record
            v_cntnr_rows := v_cntnr_rows + 1;
            v_cntnrs := v_cntnrs || '<span style="display:inline-block;min-width:130px;">' || APEX_ESCAPE.HTML (q.CNTNR_MRK) || '</span>';
        END LOOP;
        IF v_prev_mfst IS NOT NULL THEN
            dbms_lob.append (v_mfst_html, MANIFEST_HTML (v_mfst_nbr, v_mfst_dt, CF_SHIP_NAMEFormula (v_p_curr_port_cd, v_ship_cd), v_bls, v_bl_count));
            dbms_lob.append (retVal, v_mfst_html);
            -- عدد الحاويات
            dbms_lob.append (retVal, '<table class="data" dir="rtl" style="width:60%;"><thead><tr><th colspan="2">عــــدد الحــــــــاويـــات</th></tr>'
                || '<tr><th>إجمالي حاويات البيـان</th><th>حاويات التفريغ</th></tr></thead><tbody><tr>'
                || HTML_CELL (CF_DCLTN_CNTNR_CNTFormula (v_p_curr_port_cd, v_p_dcltn_isn, NVL (v_p_dcltn_mode, 1)))
                || HTML_CELL (v_cntnr_rows) || '</tr></tbody></table>');
            IF v_cntnr_rows > 0 THEN   -- M_7 / M_1 (CS_CNTNR_MRK1 > 0)
                dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td><span class="lbl">الحاويات المطلوبة للفحص اليدوي:</span></td></tr>'
                    || '<tr><td class="val">' || v_cntnrs || '</td></tr></tbody></table>');
            END IF;
        END IF;
        dbms_lob.freetemporary (v_mfst_html);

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
    END ARD_SPSS8193;
END SPSS8193_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8193_ARD FOR LIB_APX_USR.SPSS8193_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8193_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8193_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8193_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8193_ARD TO CUSTOMS;
