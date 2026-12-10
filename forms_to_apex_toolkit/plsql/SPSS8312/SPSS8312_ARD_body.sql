-- =============================================================================
-- Package body: SPSS8312_ARD   (matches SPSS8312_ARD_spec.sql)   Version: 001
-- Layout of SPSS8312.rdf (right to left):
--   margin : port name, title P_MODULE_NAME, footer رقم التقرير / التاريخ + page
--   R_G_FINAL_TARIFF_CD1 (Q_1 row): رقم البيان, تاريخ البيان, اسم المستورد, رقم طلب (الإخراج), تاريخ طلب الأخراج, رقم طلب التخزين, تاريخ طلب التخزين, مصدر البضاعة, مالك
--   R_G_FINAL_TARIFF_CD (declaration item): بند التعرفة, وصف البضاعة, بلد المنشأ, الكمية, الوزن, الوحدة, قيمة البضاعة
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8312_ARD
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

    -- IMPR_NAMEFormula من الـ RDF: اسم المستورد في جمرك المستخدم
    FUNCTION IMPR_NAMEFormula (P_IMPR_NBR VARCHAR2, P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2 IS
    X VARCHAR2 (200);
    BEGIN
     SELECT ARBC_IMPR_NAME INTO X FROM IMPORTERS WHERE IMPR_NBR = P_IMPR_NBR AND PORT_CD = P_CURR_PORT_CD;
     RETURN X;
    EXCEPTION WHEN OTHERS THEN RETURN NULL;
    END IMPR_NAMEFormula;

    -- GOODS_ORIGNFormula من الـ RDF: مصدر البضاعة لطلب التخزين
    FUNCTION GOODS_ORIGNFormula (P_CURR_PORT_CD VARCHAR2, P_STRG_REQ_NBR NUMBER, P_STRG_REQ_DT DATE) RETURN VARCHAR2 IS
    X VARCHAR2 (50);
    BEGIN
     SELECT RV_MEANING INTO X
     FROM CG_REF_CODES
     WHERE RV_DOMAIN = 'BA_GDS_ORIGINS' AND
     RV_LOW_VALUE = (SELECT GOODS_ORIGIN_CD FROM BA_STRG_REQS
      WHERE PORT_CD = P_CURR_PORT_CD AND STRG_REQ_NBR = P_STRG_REQ_NBR AND STRG_REQ_DT = P_STRG_REQ_DT);
     RETURN X;
    EXCEPTION WHEN OTHERS THEN RETURN NULL;
    END GOODS_ORIGNFormula;

    -- OWNER_NAMEFormula من الـ RDF: مالك طلب التخزين
    FUNCTION OWNER_NAMEFormula (P_CURR_PORT_CD VARCHAR2, P_STRG_REQ_NBR NUMBER, P_STRG_REQ_DT DATE) RETURN VARCHAR2 IS
    X VARCHAR2 (200);
    BEGIN
     SELECT OWNER_NAME INTO X FROM BA_STRG_REQS
      WHERE PORT_CD = P_CURR_PORT_CD AND STRG_REQ_NBR = P_STRG_REQ_NBR AND STRG_REQ_DT = P_STRG_REQ_DT;
     RETURN X;
    EXCEPTION WHEN OTHERS THEN RETURN NULL;
    END OWNER_NAMEFormula;

    -- CTRY_NAMEFormula من الـ RDF: بلد المنشأ
    FUNCTION CTRY_NAMEFormula (P_CTRY_CD VARCHAR2) RETURN VARCHAR2 IS
    X VARCHAR2 (200);
    BEGIN
     SELECT CRTY_ARBC_NAME INTO X FROM COUNTRIES WHERE CTRY_CD = P_CTRY_CD;
     RETURN X;
    EXCEPTION WHEN OTHERS THEN RETURN NULL;
    END CTRY_NAMEFormula;

    -- INV_MSR_NAMEFormula من الـ RDF: الوحدة
    FUNCTION INV_MSR_NAMEFormula (P_INV_MSR_UNIT VARCHAR2) RETURN VARCHAR2 IS
    X VARCHAR2 (200);
    BEGIN
     SELECT MSR_ARBC_NAME INTO X FROM MEASURE_UNITS WHERE MSR_UNIT = P_INV_MSR_UNIT;
     RETURN X;
    EXCEPTION WHEN OTHERS THEN RETURN NULL;
    END INV_MSR_NAMEFormula;

    FUNCTION ARD_SPSS8312 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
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
        v_start_dt             DATE := TO_DATE (P_PARAMETER1, 'YYYY-MM-MI');
        v_end_dt               DATE := TO_DATE (P_PARAMETER2, 'YYYY-MM-MI');
        v_final_tariff_cd      VARCHAR2 (100) := TRIM (P_PARAMETER3);
        v_chpt_code            VARCHAR2 (100) := TRIM (P_PARAMETER4);
        v_impr_nbr             VARCHAR2 (100) := TRIM (P_PARAMETER5);
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER6);
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER7;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER8;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_items                CLOB;             -- G_ITEM rows of the current Q_1 record
        v_item_count           PLS_INTEGER;      -- CS_COUNT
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

        -- Q_1 من الـ RDF (نفس الـ FROM / WHERE / ORDER BY)؛ الفترة نص YYYY-MM-MI (spec D4)
        FOR q IN (SELECT DCLTN.PORT_CD PORT_CD2, DCLTN.IMPR_NBR IMPR_NBR, DCLTN.DCLTN_ISN DCLTN_ISN2,
                         DCLTN.DCLTN_DT DCLTN_DCLTN_DT, DCLTN.DCLTN_NBR DCLTN_DCLTN_NBR,
                         OTI.OUT_REQ_NBR OUT_REQ_NBR, OTI.OUT_REQ_DT OUT_REQ_DT,
                         OTI.STRG_REQ_NBR STRG_REQ_NBR, OTI.STRG_REQ_DT STRG_REQ_DT
                    FROM DECLARATIONS DCLTN,
                         VSSL_BLS VBS,
                         VSSL_BL_ITEMS VBI,
                         BL_ITEM_ENTRIES BIE,
                         BA_OUT_ITEMS OTI,
                         BA_STRG_REQ_ITEMS SRI
                   WHERE DCLTN.PORT_CD = v_p_curr_port_cd AND
                         TO_CHAR (DCLTN.DCLTN_DT, 'YYYY-MM-MI') BETWEEN TO_CHAR (v_start_dt, 'YYYY-MM-MI') AND TO_CHAR (v_end_dt, 'YYYY-MM-MI') AND
                         (DCLTN.IMPR_NBR = v_impr_nbr OR v_impr_nbr IS NULL) AND
                         DCLTN.PORT_CD = VBS.PORT_CD AND DCLTN.DCLTN_ISN = VBS.DCLTN_ISN AND
                         VBS.PORT_CD = VBI.PORT_CD AND VBS.MFST_TYPE = VBI.MFST_TYPE AND
                         VBS.MFST_NBR = VBI.MFST_NBR AND VBS.MFST_DT = VBI.MFST_DT AND VBS.BL_SEQ = VBI.BL_SEQ AND
                         VBI.PORT_CD = BIE.PORT_CD AND VBI.MFST_TYPE = BIE.MFST_TYPE AND
                         VBI.MFST_NBR = BIE.MFST_NBR AND VBI.MFST_DT = BIE.MFST_DT AND VBI.BL_SEQ = BIE.BL_SEQ AND
                         BIE.PORT_CD = OTI.PORT_CD AND BIE.EXIT_REQ_NBR = OTI.OUT_REQ_NBR AND
                         BIE.EXIT_REQ_DT = OTI.OUT_REQ_DT AND BIE.OUT_ITEM_SEQ = OTI.OUT_ITEM_SEQ AND
                         OTI.PORT_CD = SRI.PORT_CD AND OTI.STRG_REQ_NBR = SRI.STRG_REQ_NBR AND
                         OTI.STRG_REQ_DT = SRI.STRG_REQ_DT AND OTI.STRD_ITEM_SEQ = SRI.STRD_ITEM_SEQ
                   ORDER BY DCLTN.DCLTN_TYPE_CD, DCLTN_DCLTN_NBR, DCLTN_DCLTN_DT)
        LOOP
            -- Q_2 (G_ITEM) of the declaration: link PORT_CD / DCLTN_ISN + tariff item / chapter filter of the RDF
            v_items := NULL;
            v_item_count := 0;
            FOR i IN (SELECT DCLTN_ITEMS.CTRY_CD, DCLTN_ITEMS.FINAL_TARIFF_CD, DCLTN_ITEMS.ITEM_DESC,
                             DCLTN_ITEMS.INV_MSR_UNIT, DCLTN_ITEMS.INV_QTY, DCLTN_ITEMS.INV_COST, DCLTN_ITEMS.GROSS_WT
                        FROM DCLTN_ITEMS
                       WHERE DCLTN_ITEMS.PORT_CD = q.PORT_CD2 AND DCLTN_ITEMS.DCLTN_ISN = q.DCLTN_ISN2 AND
                             (DCLTN_ITEMS.FINAL_TARIFF_CD LIKE v_final_tariff_cd || '%' OR v_final_tariff_cd IS NULL) AND
                             DCLTN_ITEMS.FINAL_TARIFF_CD IN (SELECT HRMNZD_CODE FROM HARMONIZED_TARIFF
                                                              WHERE HARMONIZED_TARIFF.CHPT_CODE = NVL (v_chpt_code, HARMONIZED_TARIFF.CHPT_CODE))
                       ORDER BY DCLTN_ITEMS.FINAL_TARIFF_CD)
            LOOP
                v_item_count := v_item_count + 1;
                v_items := v_items || '<tr>' || HTML_CELL (i.FINAL_TARIFF_CD) || HTML_CELL (i.ITEM_DESC, 'text-align:right;')
                           || HTML_CELL (CTRY_NAMEFormula (i.CTRY_CD), 'text-align:right;') || HTML_CELL (i.INV_QTY)
                           || HTML_CELL (i.GROSS_WT) || HTML_CELL (INV_MSR_NAMEFormula (i.INV_MSR_UNIT), 'text-align:right;')
                           || HTML_CELL (i.INV_COST) || '</tr>';
            END LOOP;
            -- R_G_FINAL_TARIFF_CD1FormatTrig: CS_COUNT = 0 -> the record is not printed
            IF v_item_count > 0 THEN
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:1px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('رقم البيان :', q.DCLTN_DCLTN_NBR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ البيان :', TO_CHAR (q.DCLTN_DCLTN_DT, 'MI-MM-YYYY')) || '</td><td colspan="2">'
                                         || LABEL_VALUE ('اسم المستورد :', IMPR_NAMEFormula (q.IMPR_NBR, v_p_curr_port_cd)) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('رقم طلب الإخراج :', q.OUT_REQ_NBR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ طلب الأخراج :', TO_CHAR (q.OUT_REQ_DT, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('رقم طلب التخزين :', q.STRG_REQ_NBR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ طلب التخزين :', TO_CHAR (q.STRG_REQ_DT, 'MI-MM-YYYY')) || '</td></tr><tr><td colspan="2">'
                                         || LABEL_VALUE ('مصدر البضاعة :', GOODS_ORIGNFormula (v_p_curr_port_cd, q.STRG_REQ_NBR, q.STRG_REQ_DT)) || '</td><td colspan="2">'
                                         || LABEL_VALUE ('مالك :', OWNER_NAMEFormula (v_p_curr_port_cd, q.STRG_REQ_NBR, q.STRG_REQ_DT))
                                         || '</td></tr></tbody></table>');
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>بند التعرفة</th><th>وصف البضاعة</th><th>بلد المنشأ</th><th>الكمية</th><th>الوزن</th><th>الوحدة</th><th>قيمة البضاعة</th></tr></thead><tbody>');
                dbms_lob.append (retVal, v_items);
                dbms_lob.append (retVal, '</tbody></table>');
            END IF;
        END LOOP;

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
    END ARD_SPSS8312;
END SPSS8312_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8312_ARD FOR LIB_APX_USR.SPSS8312_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8312_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8312_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8312_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8312_ARD TO CUSTOMS;
