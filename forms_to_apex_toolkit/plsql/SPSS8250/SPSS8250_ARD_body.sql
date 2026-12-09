-- =============================================================================
-- Package body: SPSS8250_ARD   (matches SPSS8250_ARD_spec.sql)   Version: 001
-- Layout of SPSS8250.rdf (pre-printed letter, right to left):
--   margin : رقم التقرير, تاريخه (Hijri + Gregorian)
--   CG$G_MAS_G (letter): سعادة مدير عام جمرك الميناء الجاف بالرياض, DO_NBR2, DO_ISS_DT2, L_BO_OWNER_NAME, L_VB_BL_NBR,
--            IMPR_NBR, L_SHP_VSSL_ARBC_NAME, LVM_VYG_NBR, V_FORGIEN, MFST_NBR3, MFST_DT3, VYG_MFST_NBR, TVM_VYG_NBR,
--            VYG_ARVL_DT (+ G_DATE Gregorian), VYG_UNLD_DT
--   CG$G_DET_G (items): الكمية المسلمة, نوع الطرد, وصف الصنف, الوزن المسلم, العلامة / الوزن الفارغ, رقم الحاوية, حجم الحاوية
--   totals : V_CONTNR_COUNT / V_SUM_DLVRY_QTY, V_SUM_GDS
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8250_ARD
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

    -- the end of a CG$G_MAS_G letter: B_2 / F_CONTNR_COUNT / B_3 (containers) or F_SUM_QTY / B_6 (vehicles), B_4 / F_SUM_QTY1
    PROCEDURE LETTER_TOTALS (TARGET IN OUT NOCOPY CLOB, CONTNR_COUNT NUMBER, SUM_QTY NUMBER, SUM_GDS NUMBER,
                             GDS_TYPE_CD NUMBER) is
    begin
      dbms_lob.append (LETTER_TOTALS.TARGET, '</tbody></table><table class="grp" dir="rtl"><tbody><tr><td>'
                       || CASE WHEN NVL (LETTER_TOTALS.CONTNR_COUNT, 0) <> 0
                               THEN APEX_ESCAPE.HTML (LETTER_TOTALS.CONTNR_COUNT || ' حاوية تحتوي على ' || LETTER_TOTALS.SUM_QTY || ' طرد .')
                               ELSE APEX_ESCAPE.HTML (LETTER_TOTALS.SUM_QTY || ' سيارة .') END
                       || '</td><td>'
                       || CASE WHEN NVL (LETTER_TOTALS.GDS_TYPE_CD, 0) <> 1 AND LETTER_TOTALS.SUM_GDS IS NOT NULL
                               THEN LABEL_VALUE ('إجمالي الوزن الفارغ :', LETTER_TOTALS.SUM_GDS) END
                       || '</td></tr></tbody></table>');
    end;

    FUNCTION ARD_SPSS8250 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB
    IS
        retVal                 CLOB;
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_p_do_agnt_nbr        VARCHAR2 (100) := TRIM (P_PARAMETER2);
        v_p_do_nbr             VARCHAR2 (100) := TRIM (P_PARAMETER3);
        v_p_do_iss_dt          DATE := TO_DATE (P_PARAMETER4, 'YYYY-MM-MI');
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER5;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER6;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_contnr_count         NUMBER;           -- V_CONTNR_COUNT
        v_prev                 VARCHAR2 (4000);  -- CG$G_MAS_G اللي فات (break)
        v_key                  VARCHAR2 (4000);
        v_gds_type_cd          NUMBER;           -- V_GDS_TYPE_CD of the open letter
        v_sum_qty              NUMBER;           -- V_SUM_DLVRY_QTY
        v_sum_gds              NUMBER;           -- V_SUM_GDS
        v_foreign              VARCHAR2 (200);   -- V_FORGIEN
        v_counter_type         NUMBER;           -- V_COUNTER_TYPE
        v_greg                 DATE;             -- G_DATE
    BEGIN
        DBMS_LOB.createtemporary (retVal, TRUE);

        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        -- V_CONTNR_COUNTFormula
        SELECT COUNT (DISTINCT VBI.CNTNR_SEQ)
          INTO v_contnr_count
          FROM SEA_DLVY_ITEMS SDI, VSSL_BL_ITEMS VBI
         WHERE SDI.PORT_CD = v_p_curr_port_cd AND SDI.SHPG_AGNT_NBR = v_p_do_agnt_nbr AND SDI.DO_NBR = v_p_do_nbr AND
               TO_CHAR (SDI.DO_ISS_DT, 'YYYY-MM-MI') = TO_CHAR (v_p_do_iss_dt, 'YYYY-MM-MI') AND
               SDI.MFST_PORT_CD = VBI.PORT_CD (+) AND SDI.MFST_TYPE = VBI.MFST_TYPE (+) AND SDI.MFST_DT = VBI.MFST_DT (+) AND
               SDI.MFST_NBR = VBI.MFST_NBR (+) AND SDI.BL_SEQ = VBI.BL_SEQ (+) AND SDI.ITEM_SEQ = VBI.ITEM_SEQ (+) AND
               VBI.CNTNR_SEQ IS NOT NULL;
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
      <p style="text-align:center;margin:2px;"><span style="color:#0e0f50;font-size:12px;">' || APEX_ESCAPE.HTML ('( ' || v_p_do_agnt_nbr || ' )') || '</span></p>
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

        -- CG$Q_SEA_DLVY_ITEMS من الـ RDF، نفس الـ FROM / WHERE
        FOR q IN (SELECT VBI.GDS_TYPE_CD GDS_TYPE_CD, SDO.DO_NBR DO_NBR2, SDO.DO_ISS_DT DO_ISS_DT2, L_VM.VYG_NBR LVM_VYG_NBR,
                         L_VC.CNTNR_TYPE_CD CNTNR_TYPE_CD, L_BO.OWNER_NAME L_BO_OWNER_NAME, L_VB.BL_NBR L_VB_BL_NBR,
                         L_VB.CTRY_CD CTRY_CD, L_VB.FRGN_PORT_CD FRGN_PORT_CD, L_VB.FRGN_PORT_TYPE_CD FRGN_PORT_TYPE_CD,
                         SDO.IMPR_NBR IMPR_NBR, L_SHP.VSSL_ARBC_NAME L_SHP_VSSL_ARBC_NAME, STL.VYG_ARVL_DT VYG_ARVL_DT,
                         SDO.MFST_NBR MFST_NBR3, SDO.VYG_MFST_NBR VYG_MFST_NBR, SDO.MFST_DT MFST_DT3, TVM.VYG_NBR TVM_VYG_NBR,
                         SDI.DLVRD_QTY DLVRD_QTY, L_PT.PKG_TYPE_DESC L_PT_PKG_TYPE_DESC, VBI.ITEM_GDS_DESC ITEM_GDS_DESC,
                         SDI.DLVRD_WT DLVRD_WT, L_VC.CNTNR_MRK L_VC_CNTNR_MRK, L_VC.ACTL_TARE_WT ACTL_TARE_WT,
                         VBI.ITEM_MARK ITEM_MARK, SDO.SHPG_AGNT_NBR SHPG_AGNT_NBR, STL.VYG_UNLD_DT VYG_UNLD_DT
                    FROM BL_OWNERS L_BO, SHPMTS_TRNFR_LETRS STL, SHIPS L_SHP, VSSL_MFSTS L_VM, SHPMTS_TRNFR_MFSTS TVM,
                         SEA_DLVY_ORDERS SDO, VSSL_BLS L_VB, VSSL_CNTNRS L_VC, PKG_TYPES L_PT, VSSL_BL_ITEMS VBI,
                         SEA_DLVY_ITEMS SDI
                   WHERE SDO.PORT_CD = v_p_curr_port_cd AND SDO.SHPG_AGNT_NBR = v_p_do_agnt_nbr AND
                         SDO.DO_NBR = v_p_do_nbr AND
                         TO_CHAR (SDO.DO_ISS_DT, 'YYYY-MM-MI') = TO_CHAR (v_p_do_iss_dt, 'YYYY-MM-MI') AND
                         SDI.MFST_PORT_CD = VBI.PORT_CD (+) AND SDI.MFST_TYPE = VBI.MFST_TYPE (+) AND
                         SDI.MFST_DT = VBI.MFST_DT (+) AND SDI.MFST_NBR = VBI.MFST_NBR (+) AND SDI.BL_SEQ = VBI.BL_SEQ (+) AND
                         SDI.ITEM_SEQ = VBI.ITEM_SEQ (+) AND VBI.PKG_TYPE_CD = L_PT.PKG_TYPE_CD (+) AND
                         VBI.PORT_CD = L_VC.PORT_CD (+) AND VBI.MFST_TYPE = L_VC.MFST_TYPE (+) AND
                         VBI.MFST_NBR = L_VC.MFST_NBR (+) AND VBI.MFST_DT = L_VC.MFST_DT (+) AND
                         VBI.CNTNR_SEQ = L_VC.CNTNR_SEQ (+) AND VBI.PORT_CD = L_VB.PORT_CD (+) AND
                         VBI.MFST_TYPE = L_VB.MFST_TYPE (+) AND VBI.MFST_NBR = L_VB.MFST_NBR (+) AND
                         VBI.MFST_DT = L_VB.MFST_DT (+) AND VBI.BL_SEQ = L_VB.BL_SEQ (+) AND
                         SDI.PORT_CD = SDO.PORT_CD AND SDI.SHPG_AGNT_NBR = SDO.SHPG_AGNT_NBR AND SDI.DO_NBR = SDO.DO_NBR AND
                         SDI.DO_ISS_DT = SDO.DO_ISS_DT AND SDO.MFST_PORT_CD = TVM.SRCE_PORT_CD (+) AND
                         SDO.VYG_MFST_NBR = TVM.VYG_MFST_NBR (+) AND SDO.VYG_MFST_DT = TVM.VYG_MFST_DT (+) AND
                         TVM.SRCE_PORT_CD = L_VM.PORT_CD (+) AND TVM.VSSL_MFST_TYPE = L_VM.MFST_TYPE (+) AND
                         TVM.VSSL_MFST_NBR = L_VM.MFST_NBR (+) AND TVM.VSSL_MFST_DT = L_VM.MFST_DT (+) AND
                         L_VM.PORT_CD = L_SHP.PORT_CD (+) AND L_VM.SHIP_CD = L_SHP.SHIP_CD (+) AND
                         TVM.SRCE_PORT_CD = STL.SRCE_PORT_CD (+) AND TVM.VYG_NBR = STL.VYG_NBR (+) AND
                         TVM.VYG_DT = STL.VYG_DT (+) AND SDO.MFST_PORT_CD = L_BO.PORT_CD AND SDO.MFST_TYPE = L_BO.MFST_TYPE AND
                         SDO.MFST_NBR = L_BO.MFST_NBR AND SDO.MFST_DT = L_BO.MFST_DT AND SDO.OWNER_NBR = L_BO.OWNER_NBR
                   ORDER BY SDO.DO_NBR, SDO.DO_ISS_DT, L_VB.BL_NBR, VBI.GDS_TYPE_CD, SDO.VYG_MFST_NBR, TVM.VYG_NBR,
                            SDI.BL_SEQ, SDI.ITEM_SEQ)
        LOOP
            -- CG$G_MAS_G (one letter)
            v_key := q.DO_NBR2 || '|' || TO_CHAR (q.DO_ISS_DT2, 'YYYYMMDDHH24MISS') || '|' || q.L_VB_BL_NBR || '|'
                     || q.GDS_TYPE_CD || '|' || q.VYG_MFST_NBR || '|' || q.TVM_VYG_NBR || '|' || q.LVM_VYG_NBR || '|'
                     || q.MFST_NBR3 || '|' || TO_CHAR (q.MFST_DT3, 'YYYYMMDDHH24MISS') || '|' || q.L_BO_OWNER_NAME;
            IF v_prev IS NULL OR v_prev <> v_key THEN
                IF v_prev IS NOT NULL THEN
                    LETTER_TOTALS (retVal, v_contnr_count, v_sum_qty, v_sum_gds, v_gds_type_cd);
                END IF;
                v_prev := v_key;
                v_sum_qty := NULL;
                v_sum_gds := NULL;
                -- V_GDS_TYPE_CDFormula / V_FORGIENFormula / G_DATEFormula
                SELECT MAX (GDS_TYPE_CD) INTO v_gds_type_cd FROM SEA_GOODS_TYPES WHERE GDS_TYPE_CD = q.GDS_TYPE_CD;
                SELECT MAX (PORT_ENG_NAME) INTO v_foreign FROM FORIEGN_PORTS
                 WHERE CTRY_CD = q.CTRY_CD AND PORT_CD = q.FRGN_PORT_CD AND PORT_TYPE_CD = q.FRGN_PORT_TYPE_CD;
                BEGIN
                    v_greg := HIJDATE_DB.TO_GREG (q.VYG_ARVL_DT);
                EXCEPTION
                    WHEN OTHERS THEN
                        v_greg := NULL;
                END;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-top:2px solid #0e0f50;"><tbody><tr><td colspan="3">'
                                         || '<b>سعادة مدير عام جمرك الميناء الجاف بالرياض</b></td></tr><tr><td>'
                                         || LABEL_VALUE ('إذن التسليم :', q.DO_NBR2) || '</td><td>'
                                         || LABEL_VALUE ('تاريخه :', TO_CHAR (q.DO_ISS_DT2, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('المستورد :', q.IMPR_NBR) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('اسم المالك :', q.L_BO_OWNER_NAME) || '</td><td>'
                                         || LABEL_VALUE ('رقم البوليصة :', q.L_VB_BL_NBR) || '</td><td>'
                                         || LABEL_VALUE ('ميناء الشحن :', v_foreign) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('الباخرة :', q.L_SHP_VSSL_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('رحلة الباخرة :', q.LVM_VYG_NBR) || '</td><td>'
                                         || LABEL_VALUE ('رحلة النقل :', q.TVM_VYG_NBR) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('المانفيست :', q.MFST_NBR3) || '</td><td>'
                                         || LABEL_VALUE ('تاريخه :', TO_CHAR (q.MFST_DT3, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('مانفيست النقل :', q.VYG_MFST_NBR) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('تاريخ الوصول :', TO_CHAR (q.VYG_ARVL_DT, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('الموافق :', TO_CHAR (v_greg, 'DD-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ التفريغ :', TO_CHAR (q.VYG_UNLD_DT, 'MI-MM-YYYY'))
                                         || '</td></tr></tbody></table>');
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>الكمية المسلمة</th><th>نوع الطرد</th><th>وصف الصنف</th><th>الوزن المسلم</th><th>العلامة / الوزن الفارغ</th><th>رقم الحاوية</th><th>حجم الحاوية</th></tr></thead><tbody>');
            END IF;
            -- CG$G_DET_G (one delivered item); V_COUNTER_TYPEFormula
            SELECT MAX (TYPE_SIZE) INTO v_counter_type FROM CNTNR_TYPES WHERE CNTNR_TYPE_CD = q.CNTNR_TYPE_CD;
            v_sum_qty := CASE WHEN q.DLVRD_QTY IS NULL THEN v_sum_qty ELSE NVL (v_sum_qty, 0) + q.DLVRD_QTY END;
            v_sum_gds := CASE WHEN q.ACTL_TARE_WT IS NULL THEN v_sum_gds ELSE NVL (v_sum_gds, 0) + q.ACTL_TARE_WT END;
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.DLVRD_QTY) || HTML_CELL (q.L_PT_PKG_TYPE_DESC, 'text-align:right;')
                                     || HTML_CELL (q.ITEM_GDS_DESC, 'text-align:right;') || HTML_CELL (q.DLVRD_WT)
                                     || HTML_CELL (CASE WHEN v_gds_type_cd = 1 THEN q.ITEM_MARK ELSE TO_CHAR (q.ACTL_TARE_WT) END)
                                     || HTML_CELL (q.L_VC_CNTNR_MRK)
                                     || HTML_CELL (CASE WHEN v_counter_type IS NOT NULL THEN v_counter_type || ' قدم' END) || '</tr>');
        END LOOP;
        IF v_prev IS NOT NULL THEN
            LETTER_TOTALS (retVal, v_contnr_count, v_sum_qty, v_sum_gds, v_gds_type_cd);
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
    END ARD_SPSS8250;
END SPSS8250_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8250_ARD FOR LIB_APX_USR.SPSS8250_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8250_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8250_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8250_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8250_ARD TO CUSTOMS;
