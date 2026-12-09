-- =============================================================================
-- Package body: SPSS8180_ARD   (matches SPSS8180_ARD_spec.sql)   Version: 001
-- Layout of SPSS8180.rdf (right to left):
--   margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name (V_PORT_NAME_SEC1), التاريخ /
--            المرفقات / الرقم, title P_MODULE_NAME, footer رقم التقرير / تاريخه / page m of n
--   CG$G_MAS_G (manifest): رقم المانفيست, السنة, تاريخ المانفيست, اسم الباخرة, جنسية الباخرة, الوكيل الملاحي,
--            رقم الرحلة, تاريخ الوصول, تاريخ انتهاء التفريغ
--   G_BL_SEQ2 (BL): مسلسل البوليصة, رقم البوليصة, جمرك التسليم, وكيل شحن, بلد الشحن, ميناء الشحن, مالك البوليصة,
--            وصف بضائع البوليصة, تصنيف الشحنة, عدد الأصناف, عدد الحاويات, موقع التخزين, حالة النقص أو الزيادة
--   CG$G_DET_G (item): مسلسل, وصف الصنف, نوع التعبئه, الكمية, الوزن, العلامة المميزة/الشاسيه, مسلسل الحاوية, العلامة المميزة للحاويه, نوع الحاوية
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8180_ARD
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

    FUNCTION ARD_SPSS8180 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB
    IS
        retVal                 CLOB;
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_p_mfst_nbr           VARCHAR2 (100) := TRIM (P_PARAMETER2);
        v_p_mfst_dt            DATE := TO_DATE (P_PARAMETER3, 'YYYY-MM-MI');
        v_p_mfst_type          VARCHAR2 (100) := TRIM (P_PARAMETER4);
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER5;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER6;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_prev_mfst            VARCHAR2 (4000);  -- CG$G_MAS_G اللي فات (break)
        v_prev_bl              VARCHAR2 (4000);  -- G_BL_SEQ2 اللي فات (break)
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

        -- CG$Q من الـ RDF (أعمدة الـ layout)، نفس الـ FROM / WHERE
        FOR q IN (SELECT VB.PORT_CD PORT_CD2,
                         VB.MFST_NBR MFST_NBR2,
                         VB.MFST_DT MFST_DT2,
                         VM.MFST_YEAR VM_MFST_YEAR,
                         ' '||SHP.VSSL_ARBC_NAME VSSL_ARBC_NAME,
                         ' '||L_CTRY.CRTY_ARBC_NAME L_CTRY_CRTY_ARBC_NAME,
                         ' '||SHAG.AGNT_ARBC_NAME AGNT_ARBC_NAME,
                         VM.VYG_NBR VYG_NBR,
                         VM.ARRVL_DT ARRVL_DT,
                         VM.UNLD_DT UNLD_DT,
                         VB.BL_SEQ BL_SEQ2,
                         VB.BL_NBR BL_NBR,
                         ' '||L_SDP.PORT_NAME L_SDP_PORT_NAME,
                         ' '||L_SHAG.AGNT_ARBC_NAME SHAG_AGNT_ARBC_NAME,
                         ' '||L_CTRY2.CRTY_ARBC_NAME L_CTRY2_CRTY_ARBC_NAME,
                         ' '||L_FP.PORT_ENG_NAME L_FP_PORT_ENG_NAME,
                         ' '||BO.OWNER_NAME OWNER_NAME,
                         ' '||VB.BL_SHPMT_GNRL_DESC BL_SHPMT_GNRL_DESC,
                         ' '||CG.RV_MEANING SHPMT_TYPE_CDM,
                         VB.BL_TOT_ITEMS BL_TOT_ITEMS,
                         VB.BL_CNTNRS_QTY BL_CNTNRS_QTY,
                         ' '||CG1.RV_MEANING STRG_LOC_CD2M,
                         ' '||CG12.RV_MEANING PNLTY_STAM,
                         VBI.ITEM_SEQ ITEM_SEQ,
                         VBI.ITEM_GDS_DESC ITEM_GDS_DESC,
                         L_PT.PKG_TYPE_DESC L_PT_PKG_TYPE_DESC,
                         VBI.ACTL_QTY ACTL_QTY,
                         VBI.ACTL_WGT ACTL_WGT,
                         VBI.ITEM_MARK ITEM_MARK,
                         VBI.CNTNR_SEQ CNTNR_SEQ,
                         VC.CNTNR_MRK CNTNR_MRK,
                         CNTT.CNTNR_TYPE CNTNR_TYPE
                    FROM CG_REF_CODES CG12,
                         CG_REF_CODES CG1,
                         CG_REF_CODES CG,
                         CNTNR_TYPES CNTT,
                         VSSL_CNTNRS VC,
                         PKG_TYPES L_PT,
                         COUNTRIES L_CTRY,
                         SHIPS SHP,
                         SHPG_AGNTS SHAG,
                         VSSL_MFSTS VM,
                         SD_PORTS L_SDP,
                         SHPG_AGNTS L_SHAG,
                         BL_OWNERS BO,
                         COUNTRIES L_CTRY2,
                         FORIEGN_PORTS L_FP,
                         VSSL_BLS VB,
                         VSSL_BL_ITEMS VBI
                   WHERE VB.MFST_NBR = v_p_mfst_nbr AND
                         TO_CHAR (VB.MFST_DT, 'YYYY-MM-MI') = TO_CHAR (v_p_mfst_dt, 'YYYY-MM-MI') AND
                         VB.DLVRY_PORT_CD = v_p_curr_port_cd AND
                         VB.MFST_TYPE = v_p_mfst_type AND
                         VBI.PORT_CD = VB.PORT_CD AND
                         VBI.MFST_TYPE = VB.MFST_TYPE AND
                         VBI.MFST_NBR = VB.MFST_NBR AND
                         VBI.MFST_DT = VB.MFST_DT AND
                         VBI.BL_SEQ = VB.BL_SEQ AND
                         VB.FRGN_PORT_CD = L_FP.PORT_CD AND
                         VB.CTRY_CD = L_FP.CTRY_CD AND
                         VB.FRGN_PORT_TYPE_CD = L_FP.PORT_TYPE_CD AND
                         L_FP.CTRY_CD = L_CTRY2.CTRY_CD AND
                         VB.PORT_CD = BO.PORT_CD (+) AND
                         VB.MFST_TYPE = BO.MFST_TYPE (+) AND
                         VB.MFST_NBR = BO.MFST_NBR (+) AND
                         VB.MFST_DT = BO.MFST_DT (+) AND
                         VB.OWNER_NBR = BO.OWNER_NBR (+) AND
                         VB.SHPG_AGNT_NBR = L_SHAG.SHPG_AGNT_NBR AND
                         VB.DLVRY_PORT_CD = L_SDP.PORT_CD (+) AND
                         VB.PORT_CD = VM.PORT_CD AND
                         VB.MFST_TYPE = VM.MFST_TYPE AND
                         VB.MFST_NBR = VM.MFST_NBR AND
                         VB.MFST_DT = VM.MFST_DT AND
                         VM.SHPG_AGNT_NBR = SHAG.SHPG_AGNT_NBR AND
                         VM.PORT_CD = SHP.PORT_CD AND
                         VM.SHIP_CD = SHP.SHIP_CD AND
                         SHP.NTLY_CTRY_CD = L_CTRY.CTRY_CD AND
                         VBI.PKG_TYPE_CD = L_PT.PKG_TYPE_CD AND
                         VBI.PORT_CD = VC.PORT_CD (+) AND
                         VBI.MFST_TYPE = VC.MFST_TYPE (+) AND
                         VBI.MFST_NBR = VC.MFST_NBR (+) AND
                         VBI.MFST_DT = VC.MFST_DT (+) AND
                         VBI.CNTNR_SEQ = VC.CNTNR_SEQ (+) AND
                         VC.CNTNR_TYPE_CD = CNTT.CNTNR_TYPE_CD (+) AND
                         CG.RV_DOMAIN (+) = 'SHPMT_TYPE' AND CG.RV_LOW_VALUE (+) = VB.SHPMT_TYPE_CD AND
                         CG1.RV_DOMAIN (+) = 'STRG_LOC' AND CG1.RV_LOW_VALUE (+) = VB.STRG_LOC_CD AND
                         CG12.RV_DOMAIN (+) = 'PNLTY_STATUS' AND CG12.RV_LOW_VALUE (+) = VB.PNLTY_STA
                   ORDER BY VM.SHPG_AGNT_NBR, VB.PORT_CD, VB.BL_SEQ, VBI.ITEM_SEQ)
        LOOP
            -- CG$G_MAS_G: break on the manifest
            IF v_prev_mfst IS NULL OR v_prev_mfst <> q.PORT_CD2 || '|' || q.MFST_NBR2 || '|' || TO_CHAR (q.MFST_DT2, 'YYYYMMDDHH24MISS') THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_mfst := q.PORT_CD2 || '|' || q.MFST_NBR2 || '|' || TO_CHAR (q.MFST_DT2, 'YYYYMMDDHH24MISS');
                v_prev_bl := NULL;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:1px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('رقم المانفيست :', q.MFST_NBR2) || '</td><td>'
                                         || LABEL_VALUE ('السنة :', q.VM_MFST_YEAR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ المانفيست :', TO_CHAR (q.MFST_DT2, 'MI-MM-YYYY')) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('اسم الباخرة :', q.VSSL_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('جنسية الباخرة :', q.L_CTRY_CRTY_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('الوكيل الملاحي :', q.AGNT_ARBC_NAME) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('رقم الرحلة :', q.VYG_NBR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ الوصول :', TO_CHAR (q.ARRVL_DT, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ انتهاء التفريغ :', TO_CHAR (q.UNLD_DT, 'MI-MM-YYYY'))
                                         || '</td></tr></tbody></table>');
            END IF;
            -- G_BL_SEQ2: break on the BL
            IF v_prev_bl IS NULL OR v_prev_bl <> TO_CHAR (q.BL_SEQ2) THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_bl := TO_CHAR (q.BL_SEQ2);
                dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                         || LABEL_VALUE ('مسلسل البوليصة :', q.BL_SEQ2) || '</td><td>'
                                         || LABEL_VALUE ('رقم البوليصة :', q.BL_NBR) || '</td><td>'
                                         || LABEL_VALUE ('جمرك التسليم :', q.L_SDP_PORT_NAME) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('وكيل شحن :', q.SHAG_AGNT_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('بلد الشحن :', q.L_CTRY2_CRTY_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('ميناء الشحن :', q.L_FP_PORT_ENG_NAME) || '</td></tr><tr><td colspan="2">'
                                         || LABEL_VALUE ('مالك البوليصة :', q.OWNER_NAME) || '</td><td>'
                                         || LABEL_VALUE ('تصنيف الشحنة :', q.SHPMT_TYPE_CDM) || '</td></tr><tr><td colspan="3">'
                                         || LABEL_VALUE ('وصف بضائع البوليصة :', q.BL_SHPMT_GNRL_DESC) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('عدد الأصناف :', q.BL_TOT_ITEMS) || '</td><td>'
                                         || LABEL_VALUE ('عدد الحاويات :', q.BL_CNTNRS_QTY) || '</td><td>'
                                         || LABEL_VALUE ('موقع التخزين :', q.STRG_LOC_CD2M) || '</td></tr><tr><td colspan="3">'
                                         || LABEL_VALUE ('حالة النقص أو الزيادة :', q.PNLTY_STAM) || '</td></tr></tbody></table>');
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>مسلسل</th><th>وصف الصنف</th><th>نوع التعبئه</th><th>الكمية</th><th>الوزن</th><th>العلامة المميزة/الشاسيه</th><th>مسلسل الحاوية</th><th>العلامة المميزة للحاويه</th><th>نوع الحاوية</th></tr></thead><tbody>');
            END IF;
            -- CG$G_DET_G: one item
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.ITEM_SEQ)
                                     || HTML_CELL (q.ITEM_GDS_DESC, 'text-align:right;')
                                     || HTML_CELL (q.L_PT_PKG_TYPE_DESC, 'text-align:right;')
                                     || HTML_CELL (q.ACTL_QTY) || HTML_CELL (q.ACTL_WGT)
                                     || HTML_CELL (q.ITEM_MARK, 'text-align:right;')
                                     || HTML_CELL (q.CNTNR_SEQ) || HTML_CELL (q.CNTNR_MRK)
                                     || HTML_CELL (q.CNTNR_TYPE, 'text-align:right;') || '</tr>');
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
    END ARD_SPSS8180;
END SPSS8180_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8180_ARD FOR LIB_APX_USR.SPSS8180_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8180_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8180_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8180_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8180_ARD TO CUSTOMS;
