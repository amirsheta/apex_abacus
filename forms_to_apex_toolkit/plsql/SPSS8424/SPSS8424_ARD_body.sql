-- =============================================================================
-- Package body: SPSS8424_ARD   (matches SPSS8424_ARD_spec.sql)   Version: 001
-- Layout of SPSS8424.rdf (main section, letter, right to left):
--   margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name (V_PORT_NAME_SEC1), الرقم /
--            التاريخ / المرفقات, title P_MODULE_NAME, footer رقم التقرير / تاريخه
--   CG$G_MAS_G: جمرك (V_PORT_NAME_SEC1_SEC1), (قسم المنافست), جمرك المصدر, جمرك الوصول, الرحلة, تاريخها,
--            خطاب التحويل / LETR_SUB_NBR, التاريخ, تاريخ الوصول, تاريخ التفريغ, مانفيست النقل, تاريخه
--   G_BL_NBR: (إخطار بمضي المدة النظاميه), إسم واسطة النقل, تاريخ الورود هـ, جهة الورود, ميناء, بوليصة الشحن رقم,
--            التاريخ (VM_UNLD_DT), رقم الطريق (MFST_NBR2 / MFST_YEAR / MFST_DT2), رقم الرحلة
--   G_BL_SEQ2: مسلسل البوليصة, الوكيل الملاحي, عدد الأصناف, عدد الحاويات (BL_CNTNRS_QTY)
--   CG$G_DET_G: مسلسل, وصف الصنف, م.الحاوية, علامة الحاوية, نوع الحاوية, نوع الطرد, الكمية, العلامة /الشاسيه
--   letter : المكرم OWNER_NAME, العنوان OWNER_ADRS (P_OWNER_ADDRESS), بعد التحيه, text, ولكم تحياتنا,
--            مدير عام جمرك (V_PORT_NAME_SEC1_SEC3) + CF_PORT_MANAGER, صورة للصادر العام / للمنافيست / لقسم المتروكات
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8424_ARD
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

    FUNCTION ARD_SPSS8424 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER7   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER8   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER9   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER10  IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB
    IS
        retVal                 CLOB;
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_p_curr_port_cd2      VARCHAR2 (100) := TRIM (P_PARAMETER2);
        v_p_vyg_nbr            VARCHAR2 (100) := TRIM (P_PARAMETER3);
        v_p_vyg_dt             DATE := TO_DATE (TRIM (P_PARAMETER4), 'YYYY-MM-MI');
        v_p_vyg_mfst_nbr       VARCHAR2 (100) := TRIM (P_PARAMETER5);
        v_p_vyg_mfst_dt        DATE := TO_DATE (TRIM (P_PARAMETER6), 'YYYY-MM-MI');
        v_p_bl_seq             VARCHAR2 (100) := TRIM (P_PARAMETER7);
        v_p_owner_address      VARCHAR2 (4000) := P_PARAMETER8;
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER9;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER10;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1 / _SEC1_SEC1
        v_director_port        VARCHAR2 (100);   -- V_PORT_NAME_SEC1_SEC3
        v_port_manager         VARCHAR2 (1000);  -- CF_PORT_MANAGER
        v_first                BOOLEAN := TRUE;
        v_owner_name           VARCHAR2 (4000);
        v_owner_adrs           VARCHAR2 (4000);
    BEGIN
        DBMS_LOB.createtemporary (retVal, TRUE);

        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        -- V_PORT_NAME_SEC1_SEC3FormatTrigger: port name of P_CURR_PORT_CD also at head office (NO_DATA_FOUND = empty)
        SELECT MAX (PORT_NAME) INTO v_director_port FROM SD_PORTS WHERE PORT_CD = v_p_curr_port_cd;
        -- CF_PORT_MANAGERFormula (WHEN OTHERS = NULL: more than one row gives no name, as the RDF)
        BEGIN
            SELECT VAR_VALUE INTO v_port_manager FROM SC_PORT_SETTING WHERE VAR_NAME = 'PORT_MANAGER_NAME';
        EXCEPTION
            WHEN OTHERS THEN v_port_manager := NULL;
        END;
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

        -- CG$Q_VSSL_BL_ITEMS من الـ RDF (أعمدة الـ layout)، نفس الـ FROM / WHERE
        FOR q IN (SELECT ' '||L_SDP.PORT_NAME SDP_PORT_NAME2,
                         ' '||SDP.PORT_NAME SDP_PORT_NAME,
                         STL.VYG_NBR VYG_NBR2,
                         STL.VYG_DT VYG_DT,
                         STL.TRNF_LETR_NBR TRNF_LETR_NBR,
                         STL.LETR_SUB_NBR LETR_SUB_NBR,
                         STL.TRNF_LETR_DT TRNF_LETR_DT,
                         STL.VYG_ARVL_DT VYG_ARVL_DT,
                         STL.VYG_UNLD_DT VYG_UNLD_DT,
                         ' '||L_SHP.VSSL_ARBC_NAME L_SHP_VSSL_ARBC_NAME,
                         VM.ARRVL_DT ARRVL_DT,
                         ' '||L_CTRY.CRTY_ARBC_NAME L_CTRY_CRTY_ARBC_NAME,
                         ' '||L_FP.PORT_ENG_NAME L_FP_PORT_ENG_NAME,
                         VB.BL_NBR BL_NBR,
                         VM.UNLD_DT VM_UNLD_DT,
                         VB.MFST_NBR MFST_NBR2,
                         VM.MFST_YEAR VM_MFST_YEAR,
                         VB.MFST_DT MFST_DT2,
                         VM.VYG_NBR VYG_NBR,
                         VB.BL_SEQ BL_SEQ2,
                         ' '||L_SHAG.AGNT_ARBC_NAME L_SHAG_AGNT_ARBC_NAME,
                         VB.BL_TOT_ITEMS BL_TOT_ITEMS,
                         VB.BL_CNTNRS_QTY BL_CNTNRS_QTY,
                         VBI.ITEM_SEQ ITEM_SEQ,
                         ' '||VBI.ITEM_GDS_DESC ITEM_GDS_DESC,
                         VBI.CNTNR_SEQ CNTNR_SEQ2,
                         VC.CNTNR_MRK CNTNR_MRK,
                         L_CNTT.CNTNR_TYPE L_CNTT_CNTNR_TYPE,
                         VBI.ACTL_QTY ACTL_QTY,
                         ' '||L_PT.PKG_TYPE_DESC L_PT_PKG_TYPE_DESC,
                         VBI.ITEM_MARK ITEM_MARK,
                         ' '||DECODE (BO.OWNER_NAME, NULL, BO.OWNER_ENG_NAME, BO.OWNER_NAME) OWNER_NAME,
                         ' '||BO.OWNER_ADRS OWNER_ADRS
                    FROM SHPMTS_TRNFR_LETRS STL,
                         SHPMTS_TRNFR_ITEMS STI,
                         SHPMTS_TRNFR_MFSTS STM,
                         SD_PORTS SDP,
                         SD_PORTS L_SDP,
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
                   WHERE STI.SRCE_PORT_CD = VBI.PORT_CD AND
                         STI.MFST_TYPE = VBI.MFST_TYPE AND
                         STI.VSSL_MFST_NBR = VBI.MFST_NBR AND
                         STI.VSSL_MFST_DT = VBI.MFST_DT AND
                         STI.BL_SEQ = VBI.BL_SEQ AND
                         STI.BL_ITEM_SEQ = VBI.ITEM_SEQ AND
                         STI.SRCE_PORT_CD = STM.SRCE_PORT_CD AND
                         STI.VYG_MFST_NBR = STM.VYG_MFST_NBR AND
                         STI.VYG_MFST_DT = STM.VYG_MFST_DT AND
                         STM.SRCE_PORT_CD = STL.SRCE_PORT_CD AND
                         STM.VYG_NBR = STL.VYG_NBR AND
                         STM.VYG_DT = STL.VYG_DT AND
                         STL.SRCE_PORT_CD = v_p_curr_port_cd2 AND
                         STL.VYG_NBR = v_p_vyg_nbr AND
                         TO_CHAR (STL.VYG_DT, 'YYYY-MM-MI') = TO_CHAR (v_p_vyg_dt, 'YYYY-MM-MI') AND
                         STM.VYG_MFST_NBR = v_p_vyg_mfst_nbr AND
                         TO_CHAR (STM.VYG_MFST_DT, 'YYYY-MM-MI') = TO_CHAR (v_p_vyg_mfst_dt, 'YYYY-MM-MI') AND
                         STL.SRCE_PORT_CD = L_SDP.PORT_CD AND
                         STL.DEST_PORT_CD = SDP.PORT_CD AND
                         TO_CHAR (VB.BL_SEQ) = v_p_bl_seq AND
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
                         VB.CTRY_CD = L_FP.CTRY_CD AND
                         VB.FRGN_PORT_CD = L_FP.PORT_CD AND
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
                         VM.SHPG_AGNT_NBR = L_SHAG.SHPG_AGNT_NBR
                   ORDER BY VBI.ITEM_SEQ)
        LOOP
            -- CG$G_MAS_G / G_BL_NBR / G_BL_SEQ2: one voyage, one transfer manifest, one BL (the filter is the whole
            -- key; a BL_SEQ found on two vessel manifests of the same transfer manifest prints the first head only)
            IF v_first THEN
                v_first := FALSE;
                v_owner_name := q.OWNER_NAME;
                v_owner_adrs := NVL (v_p_owner_address, q.OWNER_ADRS);   -- F_OWNER_ADRSFormatTrigger
                dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td colspan="4" style="text-align:center;">'
                                         || LABEL_VALUE ('جــمــرك :', v_port_name) || '   ( قــســم الـمـنــافـســت )</td></tr><tr><td>'
                                         || LABEL_VALUE ('جــمــرك الـمـصـــدر :', q.SDP_PORT_NAME2) || '</td><td>'
                                         || LABEL_VALUE ('جــمـــرك الــوصـول :', q.SDP_PORT_NAME) || '</td><td>'
                                         || LABEL_VALUE ('الرحلة :', q.VYG_NBR2) || '</td><td>'
                                         || LABEL_VALUE ('تاريخها :', TO_CHAR (q.VYG_DT, 'MI-MM-YYYY')) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('خطـاب التحويــل :', q.TRNF_LETR_NBR || ' / ' || q.LETR_SUB_NBR) || '</td><td>'
                                         || LABEL_VALUE ('التاريــخ :', TO_CHAR (q.TRNF_LETR_DT, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ الوصول :', TO_CHAR (q.VYG_ARVL_DT, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ التفريغ :', TO_CHAR (q.VYG_UNLD_DT, 'MI-MM-YYYY')) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('مانفيست النقل :', v_p_vyg_mfst_nbr) || '</td><td>'
                                         || LABEL_VALUE ('تاريخه :', TO_CHAR (v_p_vyg_mfst_dt, 'MI-MM-YYYY')) || '</td><td></td><td></td></tr>'
                                         || '<tr><td colspan="4" style="text-align:center;font-weight:bold;">( إخـطـار بـمـضـي الـمــدة الـنـظـامـيــه )</td></tr><tr><td>'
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
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>مسلسل</th><th>وصف الصنف</th><th>م.الحاوية</th><th>علامة الحاوية</th><th>نوع الحاوية</th><th>نوع الطرد</th><th>الكمية</th><th>العلامة /الشاسيه</th></tr></thead><tbody>');
            END IF;
            -- CG$G_DET_G: one item
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.ITEM_SEQ) || HTML_CELL (q.ITEM_GDS_DESC, 'text-align:right;')
                                     || HTML_CELL (q.CNTNR_SEQ2) || HTML_CELL (q.CNTNR_MRK) || HTML_CELL (q.L_CNTT_CNTNR_TYPE)
                                     || HTML_CELL (q.L_PT_PKG_TYPE_DESC, 'text-align:right;') || HTML_CELL (q.ACTL_QTY)
                                     || HTML_CELL (q.ITEM_MARK) || '</tr>');
        END LOOP;
        IF NOT v_first THEN
            dbms_lob.append (retVal, '</tbody></table>');
            -- the letter: addressee, fixed text, signature, copies
            dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                     || LABEL_VALUE ('الــمــكـــــرم :', v_owner_name) || '</td><td>'
                                     || LABEL_VALUE ('الـعـنــوان :', v_owner_adrs) || '</td></tr>'
                                     || '<tr><td colspan="2" style="font-weight:bold;">بعد التحيه :</td></tr>'
                                     || '<tr><td colspan="2" style="text-align:justify;line-height:1.8;">نظرا لمضي المدة النظامية على الرسالة الموضحة بعالية دون ان يتقدم أحد لإستلامها , نأمل مراجعة الجمرك لإتمام الإجراءات الجمركية عليها وإستلامها فى خلال خمسة عشر يوما من تاريخ هذا الإخطار وإلا سيضطر الجمرك الى البدء فى إجراءات بيعها بالمزاد العلني طبقا للمادة ( 167 ) من نظام الجمارك ...........................</td></tr>'
                                     || '<tr><td colspan="2" style="text-align:center;">ولــكـــم تــحــيــاتــنــــــا   ,,,   ,,,</td></tr>'
                                     || '<tr><td></td><td>' || LABEL_VALUE ('مـديــر عـــام جـمــرك :', v_director_port) || '</td></tr>'
                                     || '<tr><td></td><td>' || APEX_ESCAPE.HTML (v_port_manager) || '</td></tr>'
                                     || '<tr><td colspan="2">صورة :- للـصـادر الـعـــام</td></tr>'
                                     || '<tr><td colspan="2">صورة :- لـلـمـنـافــيـســـت</td></tr>'
                                     || '<tr><td colspan="2">صورة :- لقسم المتروكـات</td></tr></tbody></table>');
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
    END ARD_SPSS8424;
END SPSS8424_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8424_ARD FOR LIB_APX_USR.SPSS8424_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8424_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8424_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8424_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8424_ARD TO CUSTOMS;
