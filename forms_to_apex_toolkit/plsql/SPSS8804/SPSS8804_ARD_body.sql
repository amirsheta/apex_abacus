-- =============================================================================
-- Package body: SPSS8804_ARD   (matches SPSS8804_ARD_spec.sql)   Version: 001
-- Layout of SPSS8804.rdf (main section, right to left):
--   margin : port name (V_PORT_NAME_SEC1), title MODULE_NAME + CF_date, footer رقم التقرير / التاريخ هـ / م + page
--   G_CLRNC_DT5: التاريخ | عدد الحاويات | عدد الحاويات النمطية | عدد السيارات | وزن البضائع العامة بالطن | عدد البوالص | الوزن الإجمالي بالطن; الـمـجـمـــــوع CS_1..CS_6
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8804_ARD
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

    FUNCTION ARD_SPSS8804 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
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
        v_end_last             DATE := TO_DATE (P_PARAMETER3, 'YYYY-MM-MI') + 1 - 1 / 86400;   -- spec D4
        v_port_name            VARCHAR2 (100);   -- PORT_NAME / V_PORT_NAME_SEC1
        v_title                VARCHAR2 (250);   -- CF_date
        v_cntnrs               NUMBER;           -- CS_CNTNR_CNT (Q_CNTNRS)
        v_teu                  NUMBER;           -- CS_TYPICAL_CNTNR (Q_TYPICAL_CNTNRS)
        v_cars                 NUMBER;           -- CS_CARS (Q_IMP_CARS)
        v_gc_weight            NUMBER;           -- CF_WT
        v_bls                  NUMBER;           -- CS_BLS (Q_BLS_CNT)
        v_tot_weight           NUMBER;           -- CF_TOT_WT
        v_sum_cntnrs           NUMBER := 0;      -- CS_1
        v_sum_teu              NUMBER := 0;      -- CS_2
        v_sum_cars             NUMBER := 0;      -- CS_3
        v_sum_gc_weight        NUMBER := 0;      -- CS_4
        v_sum_bls              NUMBER := 0;      -- CS_5
        v_sum_tot_weight       NUMBER := 0;      -- CS_6
    BEGIN
        DBMS_LOB.createtemporary (retVal, TRUE);

        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        IF v_start_dt <> v_end_dt THEN   -- CF_dateFormula
            v_title := ' خلال الفترة من : ' || TO_CHAR (v_start_dt, 'MI-MM-RRRR') || ' إلى: ' || TO_CHAR (v_end_dt, 'MI-MM-RRRR');
        ELSE
            v_title := ' بتاريخ ' || TO_CHAR (v_start_dt, 'MI-MM-RRRR');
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

        dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>التاريخ</th><th>عدد الحاويات</th>'
                                 || '<th>عدد الحاويات النمطية</th><th>عدد السيارات</th>'
                                 || '<th>وزن البضائع العامة بالطن</th><th>عدد البوالص</th><th>الوزن الإجمالي بالطن</th>'
                                 || '</tr></thead><tbody>');
        -- G_CLRNC_DT5 = Q_CLRNCE_DT (no port filter in the RDF - spec D3)
        FOR d IN (SELECT DISTINCT STL.VYG_ARVL_DT ARRVL_DT0
                    FROM SHPMTS_TRNFR_LETRS STL
                   WHERE STL.VYG_ARVL_DT BETWEEN v_start_dt AND v_end_last
                   ORDER BY STL.VYG_ARVL_DT)
        LOOP
            -- Q_CNTNRS (CNTNR_COUNT1)
            SELECT COUNT (*) INTO v_cntnrs FROM (
                SELECT DISTINCT VC.PORT_CD, VC.MFST_TYPE, VC.MFST_NBR, VC.MFST_DT, VC.CNTNR_SEQ
                  FROM VSSL_BL_ITEMS L_VBI, SHPMTS_TRNFR_ITEMS STI, SHPMTS_TRNFR_MFSTS STM, SHPMTS_TRNFR_LETRS STL, VSSL_CNTNRS VC
                 WHERE L_VBI.CNTNR_SEQ IS NOT NULL
                   AND VC.PORT_CD = L_VBI.PORT_CD AND VC.MFST_TYPE = L_VBI.MFST_TYPE AND VC.MFST_NBR = L_VBI.MFST_NBR
                   AND VC.MFST_DT = L_VBI.MFST_DT AND VC.CNTNR_SEQ = L_VBI.CNTNR_SEQ
                   AND L_VBI.PORT_CD = STI.SRCE_PORT_CD AND L_VBI.MFST_TYPE = STI.MFST_TYPE
                   AND L_VBI.MFST_NBR = STI.VSSL_MFST_NBR AND L_VBI.MFST_DT = STI.VSSL_MFST_DT
                   AND L_VBI.BL_SEQ = STI.BL_SEQ AND L_VBI.ITEM_SEQ = STI.BL_ITEM_SEQ
                   AND STM.SRCE_PORT_CD = STI.SRCE_PORT_CD AND STM.VYG_MFST_NBR = STI.VYG_MFST_NBR
                   AND STM.VYG_MFST_DT = STI.VYG_MFST_DT
                   AND STL.SRCE_PORT_CD = STM.SRCE_PORT_CD AND STL.VYG_NBR = STM.VYG_NBR AND STL.VYG_DT = STM.VYG_DT
                   AND STL.VYG_ARVL_DT = d.ARRVL_DT0);
            -- Q_TYPICAL_CNTNRS (CNTNR_COUNT2: 20 ft = 1, else 2)
            SELECT SUM (DECODED) INTO v_teu FROM (
                SELECT DISTINCT VC.PORT_CD, VC.MFST_TYPE, VC.MFST_NBR, VC.MFST_DT, VC.CNTNR_SEQ,
                       DECODE (CT.TYPE_SIZE, 20, 1, 2) DECODED
                  FROM VSSL_BL_ITEMS L_VBI, SHPMTS_TRNFR_ITEMS STI, SHPMTS_TRNFR_MFSTS STM, SHPMTS_TRNFR_LETRS STL, VSSL_CNTNRS VC, CNTNR_TYPES CT
                 WHERE L_VBI.CNTNR_SEQ IS NOT NULL AND CT.CNTNR_TYPE_CD = VC.CNTNR_TYPE_CD
                   AND VC.PORT_CD = L_VBI.PORT_CD AND VC.MFST_TYPE = L_VBI.MFST_TYPE AND VC.MFST_NBR = L_VBI.MFST_NBR
                   AND VC.MFST_DT = L_VBI.MFST_DT AND VC.CNTNR_SEQ = L_VBI.CNTNR_SEQ
                   AND L_VBI.PORT_CD = STI.SRCE_PORT_CD AND L_VBI.MFST_TYPE = STI.MFST_TYPE
                   AND L_VBI.MFST_NBR = STI.VSSL_MFST_NBR AND L_VBI.MFST_DT = STI.VSSL_MFST_DT
                   AND L_VBI.BL_SEQ = STI.BL_SEQ AND L_VBI.ITEM_SEQ = STI.BL_ITEM_SEQ
                   AND STM.SRCE_PORT_CD = STI.SRCE_PORT_CD AND STM.VYG_MFST_NBR = STI.VYG_MFST_NBR
                   AND STM.VYG_MFST_DT = STI.VYG_MFST_DT
                   AND STL.SRCE_PORT_CD = STM.SRCE_PORT_CD AND STL.VYG_NBR = STM.VYG_NBR AND STL.VYG_DT = STM.VYG_DT
                   AND STL.VYG_ARVL_DT = d.ARRVL_DT0);
            -- Q_IMP_CARS (CNTNR_COUNT3: SUM ACTL_QTY of goods types with MARK_REQ = 1)
            SELECT SUM (L_VBI.ACTL_QTY) INTO v_cars
              FROM VSSL_BL_ITEMS L_VBI, SHPMTS_TRNFR_ITEMS STI, SHPMTS_TRNFR_MFSTS STM, SHPMTS_TRNFR_LETRS STL, SEA_GOODS_TYPES SGT
             WHERE SGT.MARK_REQ = 1 AND L_VBI.GDS_TYPE_CD = SGT.GDS_TYPE_CD
                   AND L_VBI.PORT_CD = STI.SRCE_PORT_CD AND L_VBI.MFST_TYPE = STI.MFST_TYPE
                   AND L_VBI.MFST_NBR = STI.VSSL_MFST_NBR AND L_VBI.MFST_DT = STI.VSSL_MFST_DT
                   AND L_VBI.BL_SEQ = STI.BL_SEQ AND L_VBI.ITEM_SEQ = STI.BL_ITEM_SEQ
                   AND STM.SRCE_PORT_CD = STI.SRCE_PORT_CD AND STM.VYG_MFST_NBR = STI.VYG_MFST_NBR
                   AND STM.VYG_MFST_DT = STI.VYG_MFST_DT
                   AND STL.SRCE_PORT_CD = STM.SRCE_PORT_CD AND STL.VYG_NBR = STM.VYG_NBR AND STL.VYG_DT = STM.VYG_DT
                   AND STL.VYG_ARVL_DT = d.ARRVL_DT0;
            -- CF_Formula (CF_WT): general cargo weight in tons
            BEGIN
                SELECT SUM (L_VBI.ACTL_WGT) / 1000 INTO v_gc_weight
                  FROM VSSL_BL_ITEMS L_VBI, SHPMTS_TRNFR_ITEMS STI, SHPMTS_TRNFR_MFSTS STM, SHPMTS_TRNFR_LETRS STL, SEA_GOODS_TYPES SGT
                 WHERE L_VBI.CNTNR_SEQ IS NULL AND SGT.MARK_REQ <> 1 AND L_VBI.GDS_TYPE_CD = SGT.GDS_TYPE_CD
                   AND L_VBI.PORT_CD = STI.SRCE_PORT_CD AND L_VBI.MFST_TYPE = STI.MFST_TYPE
                   AND L_VBI.MFST_NBR = STI.VSSL_MFST_NBR AND L_VBI.MFST_DT = STI.VSSL_MFST_DT
                   AND L_VBI.BL_SEQ = STI.BL_SEQ AND L_VBI.ITEM_SEQ = STI.BL_ITEM_SEQ
                   AND STM.SRCE_PORT_CD = STI.SRCE_PORT_CD AND STM.VYG_MFST_NBR = STI.VYG_MFST_NBR
                   AND STM.VYG_MFST_DT = STI.VYG_MFST_DT
                   AND STL.SRCE_PORT_CD = STM.SRCE_PORT_CD AND STL.VYG_NBR = STM.VYG_NBR AND STL.VYG_DT = STM.VYG_DT
                   AND STL.VYG_ARVL_DT = d.ARRVL_DT0;
            EXCEPTION
                WHEN OTHERS THEN
                    v_gc_weight := 0;
            END;
            -- Q_BLS_CNT (CNTNR_COUNT5: BLs)
            SELECT COUNT (*) INTO v_bls FROM (
                SELECT DISTINCT VB.PORT_CD, VB.MFST_TYPE, VB.MFST_NBR, VB.MFST_DT, VB.BL_SEQ
                  FROM VSSL_BLS VB, VSSL_BL_ITEMS L_VBI, SHPMTS_TRNFR_ITEMS STI, SHPMTS_TRNFR_MFSTS STM, SHPMTS_TRNFR_LETRS STL
                 WHERE VB.PORT_CD = L_VBI.PORT_CD AND VB.MFST_TYPE = L_VBI.MFST_TYPE AND VB.MFST_NBR = L_VBI.MFST_NBR
                   AND VB.MFST_DT = L_VBI.MFST_DT AND VB.BL_SEQ = L_VBI.BL_SEQ
                   AND L_VBI.PORT_CD = STI.SRCE_PORT_CD AND L_VBI.MFST_TYPE = STI.MFST_TYPE
                   AND L_VBI.MFST_NBR = STI.VSSL_MFST_NBR AND L_VBI.MFST_DT = STI.VSSL_MFST_DT
                   AND L_VBI.BL_SEQ = STI.BL_SEQ AND L_VBI.ITEM_SEQ = STI.BL_ITEM_SEQ
                   AND STM.SRCE_PORT_CD = STI.SRCE_PORT_CD AND STM.VYG_MFST_NBR = STI.VYG_MFST_NBR
                   AND STM.VYG_MFST_DT = STI.VYG_MFST_DT
                   AND STL.SRCE_PORT_CD = STM.SRCE_PORT_CD AND STL.VYG_NBR = STM.VYG_NBR AND STL.VYG_DT = STM.VYG_DT
                   AND STL.VYG_ARVL_DT = d.ARRVL_DT0);
            -- CF_TOT_WTFormula (CF_TOT_WT): SUM BL_TOT_KG_WGT per BL item row as the RDF (spec D5)
            BEGIN
                SELECT SUM (VB.BL_TOT_KG_WGT) / 1000 INTO v_tot_weight
                  FROM VSSL_BLS VB, VSSL_BL_ITEMS L_VBI, SHPMTS_TRNFR_ITEMS STI, SHPMTS_TRNFR_MFSTS STM, SHPMTS_TRNFR_LETRS STL
                 WHERE VB.PORT_CD = L_VBI.PORT_CD AND VB.MFST_TYPE = L_VBI.MFST_TYPE AND VB.MFST_NBR = L_VBI.MFST_NBR
                   AND VB.MFST_DT = L_VBI.MFST_DT AND VB.BL_SEQ = L_VBI.BL_SEQ
                   AND L_VBI.PORT_CD = STI.SRCE_PORT_CD AND L_VBI.MFST_TYPE = STI.MFST_TYPE
                   AND L_VBI.MFST_NBR = STI.VSSL_MFST_NBR AND L_VBI.MFST_DT = STI.VSSL_MFST_DT
                   AND L_VBI.BL_SEQ = STI.BL_SEQ AND L_VBI.ITEM_SEQ = STI.BL_ITEM_SEQ
                   AND STM.SRCE_PORT_CD = STI.SRCE_PORT_CD AND STM.VYG_MFST_NBR = STI.VYG_MFST_NBR
                   AND STM.VYG_MFST_DT = STI.VYG_MFST_DT
                   AND STL.SRCE_PORT_CD = STM.SRCE_PORT_CD AND STL.VYG_NBR = STM.VYG_NBR AND STL.VYG_DT = STM.VYG_DT
                   AND STL.VYG_ARVL_DT = d.ARRVL_DT0;
            EXCEPTION
                WHEN OTHERS THEN
                    v_tot_weight := 0;
            END;
            v_cntnrs := NVL (v_cntnrs, 0); v_teu := NVL (v_teu, 0); v_cars := NVL (v_cars, 0); v_bls := NVL (v_bls, 0);
            v_sum_cntnrs := v_sum_cntnrs + v_cntnrs; v_sum_teu := v_sum_teu + v_teu; v_sum_cars := v_sum_cars + v_cars;
            v_sum_gc_weight := v_sum_gc_weight + NVL (v_gc_weight, 0); v_sum_bls := v_sum_bls + v_bls;
            v_sum_tot_weight := v_sum_tot_weight + NVL (v_tot_weight, 0);
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (TO_CHAR (d.ARRVL_DT0, 'MI-MM-RRRR'))
                                     || HTML_CELL (v_cntnrs) || HTML_CELL (v_teu) || HTML_CELL (v_cars)
                                     || HTML_CELL (TO_CHAR (v_gc_weight, 'FM99999999999990D000'))
                                     || HTML_CELL (v_bls)
                                     || HTML_CELL (TO_CHAR (v_tot_weight, 'FM99999999999990D000')) || '</tr>');
        END LOOP;
        -- الـمـجـمـــــوع: CS_1, CS_2, CS_3, CS_4, CS_5, CS_6
        dbms_lob.append (retVal, '<tr style="font-weight:bold;"><td>الـمـجـمـــــوع</td>'
                                 || HTML_CELL (v_sum_cntnrs) || HTML_CELL (v_sum_teu) || HTML_CELL (v_sum_cars)
                                 || HTML_CELL (TO_CHAR (v_sum_gc_weight, 'FM99999999999990D000'))
                                 || HTML_CELL (v_sum_bls)
                                 || HTML_CELL (TO_CHAR (v_sum_tot_weight, 'FM99999999999990D000'))
                                 || '</tr></tbody></table>');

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
    END ARD_SPSS8804;
END SPSS8804_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8804_ARD FOR LIB_APX_USR.SPSS8804_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8804_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8804_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8804_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8804_ARD TO CUSTOMS;
