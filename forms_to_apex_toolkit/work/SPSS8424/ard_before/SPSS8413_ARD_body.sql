-- =============================================================================
-- Package body: SPSS8413_ARD   (matches SPSS8413_ARD_spec.sql)   Version: 001
-- Layout of SPSS8413.rdf (main section, letter, right to left):
--   margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name (V_PORT_NAME_SEC1), الرقم /
--            التاريخ / المرفقات, (قسم المنافست) (إخطار بمضي المدة النظامية), title P_MODULE_NAME, footer
--   CG$G_MAS_G: إسم واسطة النقل, تاريخ الورود هـ, جهة الورود, ميناء / بوليصة الشحن رقم, التاريخ (VM_UNLD_DT),
--            رقم الطريق (MFST_NBR2 / MFST_YEAR / MFST_DT2), رقم الرحلة
--   G_BL_SEQ2: مسلسل البوليصة, الوكيل الملاحي, عدد الأصناف, عدد الحاويات (BL_CNTNRS_QTY)
--   CG$G_DET_G: مسلسل, وصف الصنف, م.الحاوية, علامة الحاوية, نوع الحاوية, الكمية, نوع الطرد, العلامة /الشاسيه, ملاحظات
--   letter : المكرم OWNER_NAME, العنوان OWNER_ADRS, بعد التحيه, text, ولكم تحياتنا, مدير عام جمرك
--            (V_PORT_NAME_SEC1_SEC3), صورة لصادر العام / لقسم المتروكات / للمنافيست
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8413_ARD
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

    FUNCTION ARD_SPSS8413 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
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
        v_p_mfst_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER2);
        v_p_mfst_nbr           VARCHAR2 (100) := TRIM (P_PARAMETER3);
        v_p_mfst_dt            DATE := TO_DATE (P_PARAMETER4, 'YYYY-MM-MI');
        v_p_bl_seq             VARCHAR2 (100) := TRIM (P_PARAMETER5);
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER6;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER7;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_director_port        VARCHAR2 (100);   -- V_PORT_NAME_SEC1_SEC3
        v_first                BOOLEAN := TRUE;
        v_owner_name           VARCHAR2 (4000);
        v_owner_adrs           VARCHAR2 (4000);
    BEGIN
        DBMS_LOB.createtemporary (retVal, TRUE);

        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        -- V_PORT_NAME_SEC1_SEC3FormatTrigger: port name of P_CURR_PORT_CD also at head office (NO_DATA_FOUND = empty)
        SELECT MAX (PORT_NAME) INTO v_director_port FROM SD_PORTS WHERE PORT_CD = v_p_curr_port_cd;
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
      <p style="text-align:center;margin:2px;"><span style="color:#0e0f50;font-size:12px;">' || APEX_ESCAPE.HTML ('( قسم المنافست )   ( إخطار بمضي المدة النظامية )') || '</span></p>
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

        -- CG$Q_VSSL_BL_ITEMS من الـ RDF (أعمدة الـ layout)، نفس الـ FROM / WHERE
        FOR q IN (SELECT VB.MFST_NBR MFST_NBR2,
                         VM.MFST_YEAR VM_MFST_YEAR,
                         VB.MFST_DT MFST_DT2,
                         ' '||L_SHP.VSSL_ARBC_NAME L_SHP_VSSL_ARBC_NAME,
                         VM.VYG_NBR VYG_NBR,
                         ' '||L_SHAG.AGNT_ARBC_NAME L_SHAG_AGNT_ARBC_NAME,
                         VM.ARRVL_DT ARRVL_DT,
                         VM.UNLD_DT VM_UNLD_DT,
                         VB.BL_SEQ BL_SEQ2,
                         VB.BL_NBR BL_NBR,
                         ' '||BO.OWNER_NAME OWNER_NAME,
                         ' '||BO.OWNER_ADRS OWNER_ADRS,
                         VB.BL_TOT_ITEMS BL_TOT_ITEMS,
                         VB.BL_CNTNRS_QTY BL_CNTNRS_QTY,
                         ' '||L_CTRY.CRTY_ARBC_NAME L_CTRY_CRTY_ARBC_NAME,
                         ' '||L_FP.PORT_ENG_NAME L_FP_PORT_ENG_NAME,
                         VBI.ITEM_SEQ ITEM_SEQ,
                         ' '||VBI.ITEM_GDS_DESC ITEM_GDS_DESC,
                         VC.CNTNR_SEQ CNTNR_SEQ,
                         VC.CNTNR_MRK CNTNR_MRK,
                         L_CNTT.CNTNR_TYPE L_CNTT_CNTNR_TYPE,
                         ' '||L_PT.PKG_TYPE_DESC L_PT_PKG_TYPE_DESC,
                         VBI.ACTL_QTY ACTL_QTY,
                         VBI.ITEM_MARK ITEM_MARK
                    FROM CG_REF_CODES CG1,
                         CG_REF_CODES CG,
                         SHPG_AGNTS L_SHAG,
                         SHIPS L_SHP,
                         VSSL_MFSTS VM,
                         BL_OWNERS BO,
                         COUNTRIES L_CTRY,
                         FORIEGN_PORTS L_FP,
                         VSSL_BLS VB,
                         PKG_TYPES L_PT,
                         CNTNR_TYPES L_CNTT,
                         VSSL_CNTNRS VC,
                         VSSL_BL_ITEMS VBI
                   WHERE (VB.PORT_CD = v_p_mfst_port_cd) AND
                         (TO_CHAR (VB.BL_SEQ) = v_p_bl_seq) AND
                         (VB.MFST_NBR = v_p_mfst_nbr) AND
                         (TO_CHAR (VB.MFST_DT, 'YYYY-MM-MI') = TO_CHAR (v_p_mfst_dt, 'YYYY-MM-MI')) AND
                         VB.MFST_TYPE = 1 AND
                         VBI.PORT_CD = VC.PORT_CD (+) AND
                         VBI.MFST_TYPE = VC.MFST_TYPE (+) AND
                         VBI.MFST_NBR = VC.MFST_NBR (+) AND
                         VBI.MFST_DT = VC.MFST_DT (+) AND
                         VBI.CNTNR_SEQ = VC.CNTNR_SEQ (+) AND
                         VC.CNTNR_TYPE_CD = L_CNTT.CNTNR_TYPE_CD (+) AND
                         VBI.PKG_TYPE_CD = L_PT.PKG_TYPE_CD AND
                         VBI.PORT_CD = VB.PORT_CD AND
                         VBI.MFST_TYPE = VB.MFST_TYPE AND
                         VBI.MFST_NBR = VB.MFST_NBR AND
                         VBI.MFST_DT = VB.MFST_DT AND
                         VBI.BL_SEQ = VB.BL_SEQ AND
                         VB.FRGN_PORT_CD = L_FP.PORT_CD AND
                         VB.CTRY_CD = L_FP.CTRY_CD AND
                         VB.FRGN_PORT_TYPE_CD = L_FP.PORT_TYPE_CD AND
                         L_FP.CTRY_CD = L_CTRY.CTRY_CD AND
                         VB.PORT_CD = BO.PORT_CD (+) AND
                         VB.MFST_TYPE = BO.MFST_TYPE (+) AND
                         VB.MFST_NBR = BO.MFST_NBR (+) AND
                         VB.MFST_DT = BO.MFST_DT (+) AND
                         VB.OWNER_NBR = BO.OWNER_NBR (+) AND
                         VB.PORT_CD = VM.PORT_CD AND
                         VB.MFST_TYPE = VM.MFST_TYPE AND
                         VB.MFST_NBR = VM.MFST_NBR AND
                         VB.MFST_DT = VM.MFST_DT AND
                         VM.PORT_CD = L_SHP.PORT_CD AND
                         VM.SHIP_CD = L_SHP.SHIP_CD AND
                         VM.SHPG_AGNT_NBR = L_SHAG.SHPG_AGNT_NBR AND
                         CG.RV_DOMAIN (+) = 'SHPMT_TYPE' AND CG.RV_LOW_VALUE (+) = VB.SHPMT_TYPE_CD AND
                         CG1.RV_DOMAIN (+) = 'STRG_LOC' AND CG1.RV_LOW_VALUE (+) = VBI.STRG_LOC_CD
                   ORDER BY VBI.ITEM_SEQ)
        LOOP
            -- CG$G_MAS_G / G_BL_SEQ2: one manifest and one BL (the filter is the whole key) = the letter head
            IF v_first THEN
                v_first := FALSE;
                v_owner_name := q.OWNER_NAME;
                v_owner_adrs := q.OWNER_ADRS;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                         || LABEL_VALUE ('إســم واسـطــة الـنـقــل :', q.L_SHP_VSSL_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('تـاريـخ الــورود :', TO_CHAR (q.ARRVL_DT, 'MI-MM-YYYY') || ' هــ') || '</td><td>'
                                         || LABEL_VALUE ('جـهــة الــورود :', q.L_CTRY_CRTY_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('ميناء :', q.L_FP_PORT_ENG_NAME) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('بـولـيصة الشحـن رقـم :', q.BL_NBR) || '</td><td>'
                                         || LABEL_VALUE ('الــتـــاريـــــــــخ :', TO_CHAR (q.VM_UNLD_DT, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('رقــم الـطـريــق :', q.MFST_NBR2 || ' / ' || q.VM_MFST_YEAR || '   '
                                                         || TO_CHAR (q.MFST_DT2, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('رقـــم الـرحـلـة :', q.VYG_NBR) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('مسلسل البوليصة :', q.BL_SEQ2) || '</td><td>'
                                         || LABEL_VALUE ('الوكيل الملاحي :', q.L_SHAG_AGNT_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('عـدد الأصنـاف :', q.BL_TOT_ITEMS) || '</td><td>'
                                         || LABEL_VALUE ('عدد الحاويات :', q.BL_CNTNRS_QTY) || '</td></tr></tbody></table>');
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>مسلسل</th><th>وصف الصنف</th><th>م.الحاوية</th><th>علامة الحاوية</th><th>نوع الحاوية</th><th>الكمية</th><th>نوع الطرد</th><th>العلامة /الشاسيه</th><th>ملاحظات</th></tr></thead><tbody>');
            END IF;
            -- CG$G_DET_G: one item (ملاحظات فاضي زي الـ RDF)
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.ITEM_SEQ) || HTML_CELL (q.ITEM_GDS_DESC, 'text-align:right;')
                                     || HTML_CELL (q.CNTNR_SEQ) || HTML_CELL (q.CNTNR_MRK) || HTML_CELL (q.L_CNTT_CNTNR_TYPE)
                                     || HTML_CELL (q.ACTL_QTY) || HTML_CELL (q.L_PT_PKG_TYPE_DESC, 'text-align:right;')
                                     || HTML_CELL (q.ITEM_MARK) || HTML_CELL (NULL) || '</tr>');
        END LOOP;
        IF NOT v_first THEN
            dbms_lob.append (retVal, '</tbody></table>');
            -- the letter: addressee, fixed text, signature, copies (B_MFST_NBR2 .. B_MFST_NBR17)
            dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                     || LABEL_VALUE ('الــمــكـــــرم :', v_owner_name) || '</td><td>'
                                     || LABEL_VALUE ('الـعـنــوان :', v_owner_adrs) || '</td></tr>'
                                     || '<tr><td colspan="2" style="font-weight:bold;">بعد التحيه :</td></tr>'
                                     || '<tr><td colspan="2" style="text-align:justify;line-height:1.8;">نظرا لمضي المدة النظامية على الرسالة الموضحة بعالية دون ان يتقدم أحد لإستلامها , نأمل مراجعة الجمرك لإتمام الإجراءات الجمركية عليها وإستلامها فى خلال خمسة عشر يوما من تاريخ هذا الإخطار وإلا سيضطر الجمرك الى البدء فى إجراءات بيعها بالمزاد العلني طبقا للمادة ( 135 ) من نظام الجمارك ...........................</td></tr>'
                                     || '<tr><td colspan="2" style="text-align:center;">ولــكـــم تــحــيــاتــنــــــا   ,,,</td></tr>'
                                     || '<tr><td></td><td>' || LABEL_VALUE ('مـديــر عـــام جـمــرك :', v_director_port) || '</td></tr>'
                                     || '<tr><td colspan="2">صورة :- لـصـادر الـعـــام</td></tr>'
                                     || '<tr><td colspan="2">صورة :- لقسم المتروكات</td></tr>'
                                     || '<tr><td colspan="2">صورة :- لـلـمـنـافــيـســـت</td></tr></tbody></table>');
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
    END ARD_SPSS8413;
END SPSS8413_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8413_ARD FOR LIB_APX_USR.SPSS8413_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8413_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8413_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8413_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8413_ARD TO CUSTOMS;
