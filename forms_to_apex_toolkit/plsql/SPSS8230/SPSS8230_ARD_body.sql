-- =============================================================================
-- Package body: SPSS8230_ARD   (matches SPSS8230_ARD_spec.sql)   Version: 001
-- Layout of SPSS8230.rdf (right to left), the same frames as SPSS8220.rdf:
--   margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name, title P_MODULE_NAME, V_NAME,
--            footer رقم التقرير + page
--   CG$G_G2 (voyage): جمرك المصدر, جمرك الوصول, الرحلة, تاريخها, خطاب التحويل, تاريخه, تاريخ الوصول, تاريخ التفريغ
--   G_AGNT_ARBC_NAME (vessel manifest): الوكيل الملاحي, الباخرة, رقم رحلة الباخرة, مانفيست الباخرة, تاريخه,
--            تاريخ الوصول للميناء, مانفيست النقل, تاريخه, تاريخ تفريغ الباخرة
--   G_BL_SEQ2 (BL): مسلسل البوليصة, الرقم الأصلي, اسم مالك البوليصة, رقم وكيل الشحن, الارسالية, دولة الشحن, ميناء الشحن
--   CG$G_G1 (items): العلامة المميزة/الشاسيه, علامة الحاوية, وصف الصنف, الكمية المنقولة, نوع الطرد, الوزن المنقول
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8230_ARD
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

    -- V_NAMEFormula من الـ RDF: نص الفترة
    function V_NAMEFormula (START_DT DATE, END_DT DATE) return VARCHAR2 is
    begin
      IF V_NAMEFormula.START_DT IS NOT NULL THEN
      	RETURN (' خلال الفترة من تاريخ '||TO_CHAR(V_NAMEFormula.START_DT,'MI-MM-YYYY') || '  الى تاريخ '||TO_CHAR(V_NAMEFormula.END_DT,'MI-MM-YYYY'));
      ELSE
      	RETURN(NULL);
      END IF;
    end;

    FUNCTION ARD_SPSS8230 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER7   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER8   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER9   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER10  IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER11  IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER12  IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB
    IS
        retVal                 CLOB;
        v_p_curr_port_cd2      VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_flag_dt              VARCHAR2 (10) := TRIM (P_PARAMETER2);
        v_start_dt             DATE := TO_DATE (P_PARAMETER3, 'YYYY-MM-MI');
        v_end_dt               DATE := TO_DATE (P_PARAMETER4, 'YYYY-MM-MI');
        v_p_vyg_dt             DATE := TO_DATE (P_PARAMETER5, 'YYYY-MM-MI');
        v_p_vyg_nbr            VARCHAR2 (100) := TRIM (P_PARAMETER6);
        v_p_shpg_agnt_nbr      VARCHAR2 (100) := TRIM (P_PARAMETER7);
        v_p_cntnr_type_cd      VARCHAR2 (10) := TRIM (P_PARAMETER8);
        v_p_shpmt_type_cd      VARCHAR2 (100) := TRIM (P_PARAMETER9);
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER10);
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER11;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER12;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_prev_vyg             VARCHAR2 (4000);  -- CG$G_G2 اللي فات (break)
        v_prev_mfst            VARCHAR2 (4000);  -- G_AGNT_ARBC_NAME اللي فات
        v_prev_bl              VARCHAR2 (4000);  -- G_BL_SEQ2 اللي فات
        v_key                  VARCHAR2 (4000);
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
      <p style="text-align:center;margin:2px;"><span style="color:#0e0f50;font-size:12px;">' || APEX_ESCAPE.HTML (V_NAMEFormula (v_start_dt, v_end_dt)) || '</span></p>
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

        -- CG$Q_TRNFR_ITEMS من الـ RDF، نفس الـ FROM / WHERE + &P_ADD_WHERE
        FOR q IN (SELECT L_SDP.PORT_NAME SDP_PORT_NAME2, SDP.PORT_NAME SDP_PORT_NAME, STL.SRCE_PORT_CD SRCE_PORT_CD22,
                         STL.VYG_NBR VYG_NBR3, STL.VYG_DT VYG_DT2, STL.TRNF_LETR_NBR TRNF_LETR_NBR,
                         STL.LETR_SUB_NBR LETR_SUB_NBR, STL.TRNF_LETR_DT TRNF_LETR_DT, STL.VYG_ARVL_DT VYG_ARVL_DT,
                         STL.VYG_UNLD_DT VYG_UNLD_DT, TVM.VYG_MFST_NBR VYG_MFST_NBR2, TVM.VYG_MFST_DT VYG_MFST_DT2,
                         TVM.VSSL_MFST_NBR VSSL_MFST_NBR2, TVM.VSSL_MFST_DT VSSL_MFST_DT2, SHAG.AGNT_ARBC_NAME AGNT_ARBC_NAME,
                         SHP.VSSL_ARBC_NAME VSSL_ARBC_NAME2, VM.VYG_NBR VYG_NBR, VM.ARRVL_DT ARRVL_DT,
                         VM.UNLD_DT VM_UNLD_DT, STI.BL_SEQ BL_SEQ2, VB.BL_NBR BL_NBR, L_BO.OWNER_NAME L_BO_OWNER_NAME,
                         CG.RV_MEANING SHPMT_TYPE_CD2M, VB.SHPG_AGNT_NBR VB_SHPG_AGNT_NBR, STI.TRNFR_QTY TRNFR_QTY,
                         L_PT.PKG_TYPE_DESC L_PT_PKG_TYPE_DESC, STI.TRNFR_WT TRNFR_WT, VC.CNTNR_MRK CNTNR_MRK,
                         VBI.ITEM_MARK VBI_ITEM_MARK, '  ' || VBI.ITEM_GDS_DESC VBI_ITEM_GDS_DESC,
                         L_CTRY.CRTY_ARBC_NAME L_CTRY_CRTY_ARBC_NAME, L_FP.PORT_ENG_NAME L_FP_PORT_ENG_NAME
                    FROM CG_REF_CODES CG, SD_PORTS SDP, SD_PORTS L_SDP, SHPMTS_TRNFR_LETRS STL, SHPG_AGNTS SHAG,
                         SHIPS SHP, VSSL_MFSTS VM, SHPMTS_TRNFR_MFSTS TVM, VSSL_CNTNRS VC, PKG_TYPES L_PT,
                         BL_OWNERS L_BO, VSSL_BLS VB, VSSL_BL_ITEMS VBI, SHPMTS_TRNFR_ITEMS STI, COUNTRIES L_CTRY,
                         FORIEGN_PORTS L_FP
                   WHERE STI.SRCE_PORT_CD = VBI.PORT_CD AND STI.MFST_TYPE = VBI.MFST_TYPE AND
                         STI.VSSL_MFST_NBR = VBI.MFST_NBR AND STI.VSSL_MFST_DT = VBI.MFST_DT AND
                         STI.BL_SEQ = VBI.BL_SEQ AND STI.BL_ITEM_SEQ = VBI.ITEM_SEQ AND
                         VBI.PORT_CD = VB.PORT_CD AND VBI.MFST_TYPE = VB.MFST_TYPE AND VBI.MFST_NBR = VB.MFST_NBR AND
                         VBI.MFST_DT = VB.MFST_DT AND VBI.BL_SEQ = VB.BL_SEQ AND
                         VB.PORT_CD = L_BO.PORT_CD (+) AND VB.MFST_TYPE = L_BO.MFST_TYPE (+) AND
                         VB.MFST_NBR = L_BO.MFST_NBR (+) AND VB.MFST_DT = L_BO.MFST_DT (+) AND
                         VB.OWNER_NBR = L_BO.OWNER_NBR (+) AND
                         VB.CTRY_CD = L_FP.CTRY_CD AND VB.FRGN_PORT_CD = L_FP.PORT_CD AND
                         VB.FRGN_PORT_TYPE_CD = L_FP.PORT_TYPE_CD AND L_FP.CTRY_CD = L_CTRY.CTRY_CD AND
                         VBI.PKG_TYPE_CD = L_PT.PKG_TYPE_CD AND
                         VBI.PORT_CD = VC.PORT_CD AND VBI.MFST_TYPE = VC.MFST_TYPE AND VBI.MFST_NBR = VC.MFST_NBR AND
                         VBI.MFST_DT = VC.MFST_DT AND VBI.CNTNR_SEQ = VC.CNTNR_SEQ AND
                         STI.SRCE_PORT_CD = TVM.SRCE_PORT_CD AND STI.VYG_MFST_NBR = TVM.VYG_MFST_NBR AND
                         STI.VYG_MFST_DT = TVM.VYG_MFST_DT AND
                         VB.PORT_CD = VM.PORT_CD AND VB.MFST_TYPE = VM.MFST_TYPE AND VB.MFST_NBR = VM.MFST_NBR AND
                         VB.MFST_DT = VM.MFST_DT AND VM.PORT_CD = SHP.PORT_CD AND VM.SHIP_CD = SHP.SHIP_CD AND
                         VM.SHPG_AGNT_NBR = SHAG.SHPG_AGNT_NBR AND TVM.SRCE_PORT_CD = STL.SRCE_PORT_CD AND
                         TVM.VYG_NBR = STL.VYG_NBR AND TVM.VYG_DT = STL.VYG_DT AND
                         STL.SRCE_PORT_CD = L_SDP.PORT_CD AND STL.DEST_PORT_CD = SDP.PORT_CD AND
                         CG.RV_DOMAIN (+) = 'SHPMT_TYPE' AND CG.RV_LOW_VALUE (+) = VB.SHPMT_TYPE_CD AND
                         (VB.SHPG_AGNT_NBR = v_p_shpg_agnt_nbr OR v_p_shpg_agnt_nbr IS NULL) AND
                         TVM.SRCE_PORT_CD = v_p_curr_port_cd2 AND
                         (TVM.VYG_NBR = v_p_vyg_nbr OR v_p_vyg_nbr IS NULL) AND
                         (VC.SHPMT_TYPE_CD = v_p_shpmt_type_cd OR v_p_shpmt_type_cd IS NULL) AND
                         (   (v_p_cntnr_type_cd = '1' AND VC.CNTNR_TYPE_CD IN (11, 14, 21, 22, 23, 24, 33))
                          OR (v_p_cntnr_type_cd = '2' AND VC.CNTNR_TYPE_CD IN (12, 15, 25, 26, 27, 28, 29, 30, 31))
                          OR v_p_cntnr_type_cd IS NULL) AND
                         -- &P_ADD_WHERE (CHECK_VAL)
                         (   (v_flag_dt = '1' AND TO_CHAR (TVM.VYG_DT, 'YYYY-MM-MI') = TO_CHAR (v_p_vyg_dt, 'YYYY-MM-MI'))
                          OR (v_flag_dt = '0' AND TO_CHAR (TVM.VYG_DT, 'YYYY-MM-MI') >= TO_CHAR (v_start_dt, 'YYYY-MM-MI')
                                              AND TO_CHAR (TVM.VYG_DT, 'YYYY-MM-MI') <= TO_CHAR (v_end_dt, 'YYYY-MM-MI')))
                   ORDER BY STL.VYG_DT, STL.SRCE_PORT_CD, STL.VYG_NBR, TVM.VYG_MFST_NBR, TVM.VYG_MFST_DT, STI.MFST_TYPE,
                            TVM.VSSL_MFST_NBR, TVM.VSSL_MFST_DT, STI.BL_SEQ, STI.BL_ITEM_SEQ)
        LOOP
            -- CG$G_G2 (voyage)
            v_key := q.SRCE_PORT_CD22 || '|' || q.VYG_NBR3 || '|' || TO_CHAR (q.VYG_DT2, 'YYYYMMDDHH24MISS');
            IF v_prev_vyg IS NULL OR v_prev_vyg <> v_key THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_vyg := v_key;
                v_prev_mfst := NULL;
                v_prev_bl := NULL;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:2px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('جمرك المصدر :', q.SDP_PORT_NAME2) || '</td><td>'
                                         || LABEL_VALUE ('جمرك الوصول :', q.SDP_PORT_NAME) || '</td><td>'
                                         || LABEL_VALUE ('الرحلة :', q.VYG_NBR3) || '</td><td>'
                                         || LABEL_VALUE ('تاريخها :', TO_CHAR (q.VYG_DT2, 'MI-MM-RRRR')) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('خطاب التحويل :', q.TRNF_LETR_NBR || '/' || q.LETR_SUB_NBR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخه :', TO_CHAR (q.TRNF_LETR_DT, 'MI-MM-RRRR')) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ الوصول :', TO_CHAR (q.VYG_ARVL_DT, 'MI-MM-RRRR')) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ التفريغ :', TO_CHAR (q.VYG_UNLD_DT, 'MI-MM-RRRR'))
                                         || '</td></tr></tbody></table>');
            END IF;
            -- G_AGNT_ARBC_NAME (vessel manifest of the transfer manifest)
            v_key := v_prev_vyg || '|' || q.VYG_MFST_NBR2 || '|' || TO_CHAR (q.VYG_MFST_DT2, 'YYYYMMDDHH24MISS')
                     || '|' || q.VSSL_MFST_NBR2 || '|' || TO_CHAR (q.VSSL_MFST_DT2, 'YYYYMMDDHH24MISS');
            IF v_prev_mfst IS NULL OR v_prev_mfst <> v_key THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_mfst := v_key;
                v_prev_bl := NULL;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:1px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('الوكيل الملاحي :', q.AGNT_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('الباخرة :', q.VSSL_ARBC_NAME2) || '</td><td>'
                                         || LABEL_VALUE ('رقم رحلة الباخرة :', q.VYG_NBR) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('مانفيست الباخرة :', q.VSSL_MFST_NBR2) || '</td><td>'
                                         || LABEL_VALUE ('تاريخه :', TO_CHAR (q.VSSL_MFST_DT2, 'MI-MM-RRRR')) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ الوصول للميناء :', TO_CHAR (q.ARRVL_DT, 'MI-MM-RRRR')) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('مانفيست النقل :', q.VYG_MFST_NBR2) || '</td><td>'
                                         || LABEL_VALUE ('تاريخه :', TO_CHAR (q.VYG_MFST_DT2, 'MI-MM-RRRR')) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ تفريغ الباخرة :', TO_CHAR (q.VM_UNLD_DT, 'MI-MM-RRRR'))
                                         || '</td></tr></tbody></table>');
            END IF;
            -- G_BL_SEQ2 (BL) + header of the items table
            v_key := v_prev_mfst || '|' || q.BL_SEQ2;
            IF v_prev_bl IS NULL OR v_prev_bl <> v_key THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_bl := v_key;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                         || LABEL_VALUE ('مسلسل البوليصة :', q.BL_SEQ2) || '</td><td>'
                                         || LABEL_VALUE ('الرقم الأصلي للبوليصة :', q.BL_NBR) || '</td><td>'
                                         || LABEL_VALUE ('اسم مالك البوليصة :', q.L_BO_OWNER_NAME) || '</td><td>'
                                         || LABEL_VALUE ('رقم وكيل الشحن :', q.VB_SHPG_AGNT_NBR) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('الارسالية :', q.SHPMT_TYPE_CD2M) || '</td><td>'
                                         || LABEL_VALUE ('دولة الشحن :', q.L_CTRY_CRTY_ARBC_NAME) || '</td><td colspan="2">'
                                         || LABEL_VALUE ('ميناء الشحن :', q.L_FP_PORT_ENG_NAME) || '</td></tr></tbody></table>');
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>العلامة المميزة/الشاسيه</th><th>علامة الحاوية</th><th>وصف الصنف</th><th>الكمية المنقولة</th><th>نوع الطرد</th><th>الوزن المنقول</th></tr></thead><tbody>');
            END IF;
            -- CG$G_G1 (one transferred item)
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.VBI_ITEM_MARK) || HTML_CELL (q.CNTNR_MRK)
                                     || HTML_CELL (q.VBI_ITEM_GDS_DESC, 'text-align:right;') || HTML_CELL (q.TRNFR_QTY)
                                     || HTML_CELL (q.L_PT_PKG_TYPE_DESC, 'text-align:right;') || HTML_CELL (q.TRNFR_WT) || '</tr>');
        END LOOP;
        IF v_prev_bl IS NOT NULL THEN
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
    END ARD_SPSS8230;
END SPSS8230_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8230_ARD FOR LIB_APX_USR.SPSS8230_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8230_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8230_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8230_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8230_ARD TO CUSTOMS;
