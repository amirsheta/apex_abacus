-- =============================================================================
-- Package body: SPSS8313_ARD   (matches SPSS8313_ARD_spec.sql)   Version: 001
-- Layout of SPSS8313.rdf (right to left):
--   margin : port name, title P_MODULE_NAME, V_NAME (period), footer رقم التقرير / التاريخ + page
--   R_G_FINAL_TARIFF_CD (stored item): اسم المالك, وصف البضاعة, الكمية, الوزن, الكمية المتبقية, الوزن المتبقى, مصدر البضاعة, طلب التخزين, تاريخ  التخزين, رقم الحاوية/ رقم الشاسيه, مسلسل
--   R_G_FINAL_TARIFF_CD1 (out item, P_DETAILS <> 0): طلب الأخراج, تاريخ  الأخراج, الكمية المخرجة, الوزن المخرج, اسم المستفيد
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8313_ARD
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

    -- GOODS_ORIGNFormula من الـ RDF: جهة ورود البضاعة لطلب التخزين
    FUNCTION GOODS_ORIGNFormula (P_CURR_PORT_CD VARCHAR2, P_STRG_REQ_NBR NUMBER, P_STRG_REQ_DT DATE) RETURN VARCHAR2 IS
    X VARCHAR2 (255);
    BEGIN
     SELECT RV_MEANING INTO X
     FROM CG_REF_CODES
     WHERE RV_DOMAIN = 'BA_GDS_ORIGINS' AND
     RV_LOW_VALUE = (SELECT GOODS_ORIGIN_CD FROM BA_STRG_REQS
      WHERE PORT_CD = P_CURR_PORT_CD AND STRG_REQ_NBR = P_STRG_REQ_NBR AND STRG_REQ_DT = P_STRG_REQ_DT);
     RETURN (X);
    EXCEPTION
     WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
      RETURN NULL;
    END GOODS_ORIGNFormula;

    -- MARKINGFormula من الـ RDF: علامة الحاوية المخزنة، وإلا الـ MARK نفسه
    FUNCTION MARKINGFormula (P_CURR_PORT_CD VARCHAR2, P_STRG_REQ_NBR NUMBER, P_STRG_REQ_DT DATE, P_MARK VARCHAR2) RETURN VARCHAR2 IS
    X VARCHAR2 (200);
    BEGIN
     SELECT CNTNR_MRK INTO X FROM BA_STRG_CNTNRS
     WHERE PORT_CD = P_CURR_PORT_CD AND STRG_REQ_NBR = P_STRG_REQ_NBR AND STRG_REQ_DT = P_STRG_REQ_DT
       AND STRD_CNTNR_SEQ = P_MARK;
     RETURN X;
    EXCEPTION WHEN OTHERS THEN
     RETURN P_MARK;
    END MARKINGFormula;

    -- IMPR_NAMEFormula من الـ RDF: اسم المستفيد (مستورد طلب الإخراج)
    FUNCTION IMPR_NAMEFormula (P_CURR_PORT_CD VARCHAR2, P_OUT_REQ_NBR NUMBER, P_OUT_REQ_DT DATE) RETURN VARCHAR2 IS
    X VARCHAR2 (200);
    BEGIN
     SELECT ARBC_IMPR_NAME INTO X FROM IMPORTERS WHERE IMPR_NBR = (SELECT IMPR_NBR FROM BA_OUT_REQS
      WHERE OUT_REQ_NBR = P_OUT_REQ_NBR AND OUT_REQ_DT = P_OUT_REQ_DT AND PORT_CD = P_CURR_PORT_CD) AND PORT_CD = P_CURR_PORT_CD;
     RETURN X;
    EXCEPTION WHEN OTHERS THEN
     RETURN NULL;
    END IMPR_NAMEFormula;

    FUNCTION ARD_SPSS8313 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER7   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB
    IS
        retVal                 CLOB;
        v_start_dt             DATE := TO_DATE (P_PARAMETER1, 'YYYY-MM-MI');
        v_end_dt               DATE := TO_DATE (P_PARAMETER2, 'YYYY-MM-MI');
        v_details              VARCHAR2 (100) := NVL (TRIM (P_PARAMETER3), '0');
        v_owner_name           VARCHAR2 (100) := TRIM (P_PARAMETER4);
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER5);
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER6;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER7;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_title                VARCHAR2 (1000);  -- V_NAME
        v_prev_item            VARCHAR2 (4000);  -- G_STRG_REQ_NBR اللي فات (break)
        v_open_out             BOOLEAN := FALSE; -- جدول طلبات الإخراج مفتوح
        v_open_items           BOOLEAN := FALSE; -- جدول الأصناف مفتوح
    BEGIN
        DBMS_LOB.createtemporary (retVal, TRUE);

        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        -- V_NAMEFormula
        IF v_start_dt IS NULL THEN
            v_title := ' البوالص المفتحة حتى تاريخ ' || TO_CHAR (v_end_dt, 'MI-MM-YYYY');
        ELSE
            v_title := ' من تاريخ ' || TO_CHAR (v_start_dt, 'MI-MM-YYYY') || ' الى تاريخ ' || TO_CHAR (v_end_dt, 'MI-MM-YYYY');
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

        -- Q_1 من الـ RDF (نفس الـ FROM / WHERE / ORDER BY) + CS_1 (عدد طلبات الإخراج للصنف)
        FOR q IN (SELECT SR.OWNER_NAME, SRI.STRD_ITEM_SEQ, SRI.GDS_DESC GDS_DESC, SRI.STRG_REQ_NBR STRG_REQ_NBR,
                         SRI.STRG_REQ_DT STRG_REQ_DT, SRI.ACTL_QTY ACTL_QTY, SRI.ACTL_WGT ACTL_WGT,
                         SRI.PKGS_QTY_BALC, SRI.PKGS_WGT_BALC,
                         OTI.OUT_REQ_NBR OUT_REQ_NBR, OTI.OUT_REQ_DT OUT_REQ_DT, OTI.OUT_PKGS_QTY, OTI.OUT_PKGS_WGT,
                         NVL (TO_CHAR (STRD_CNTNR_SEQ), DECODE (GDS_TYPE_CD, 1, ITEM_MARK, NULL)) MARK,
                         COUNT (OTI.OUT_REQ_NBR) OVER (PARTITION BY SRI.STRG_REQ_NBR, SRI.STRG_REQ_DT, SRI.STRD_ITEM_SEQ) CS_1
                    FROM BA_STRG_REQS SR,
                         BA_STRG_REQ_ITEMS SRI,
                         BA_OUT_ITEMS OTI
                   WHERE SRI.PORT_CD = v_p_curr_port_cd
                     AND SRI.STRG_REQ_DT BETWEEN NVL (v_start_dt, TO_DATE ('01-01-1420', 'MI-MM-YYYY')) AND v_end_dt AND
                         SR.PORT_CD = SRI.PORT_CD AND
                         SR.STRG_REQ_NBR = SRI.STRG_REQ_NBR AND
                         SR.STRG_REQ_DT = SRI.STRG_REQ_DT AND
                         SRI.PORT_CD = OTI.PORT_CD (+) AND
                         SRI.STRG_REQ_NBR = OTI.STRG_REQ_NBR (+) AND
                         SRI.STRG_REQ_DT = OTI.STRG_REQ_DT (+) AND
                         SRI.STRD_ITEM_SEQ = OTI.STRD_ITEM_SEQ (+) AND
                         SR.OWNER_NAME LIKE '%' || v_owner_name || '%' AND
                         (SRI.PKGS_QTY_BALC > 0 OR SRI.PKGS_WGT_BALC > 0)
                   ORDER BY SRI.STRG_REQ_DT, SRI.STRG_REQ_NBR, SRI.STRD_ITEM_SEQ, OTI.OUT_REQ_DT, OTI.OUT_REQ_NBR)
        LOOP
            -- R_G_FINAL_TARIFF_CD: break on the stored item
            IF v_prev_item IS NULL OR v_prev_item <> TO_CHAR (q.STRG_REQ_DT, 'YYYYMMDD') || '|' || q.STRG_REQ_NBR || '|' || q.STRD_ITEM_SEQ THEN
                IF v_open_out THEN
                    dbms_lob.append (retVal, '</tbody></table></td></tr>');
                    v_open_out := FALSE;
                END IF;
                IF NOT v_open_items THEN
                    dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>اسم المالك</th><th>وصف البضاعة</th><th>الكمية</th><th>الوزن</th><th>الكمية المتبقية</th><th>الوزن المتبقى</th><th>مصدر البضاعة</th><th>طلب التخزين</th><th>تاريخ  التخزين</th><th>رقم الحاوية/ رقم الشاسيه</th><th>مسلسل</th></tr></thead><tbody>');
                    v_open_items := TRUE;
                END IF;
                v_prev_item := TO_CHAR (q.STRG_REQ_DT, 'YYYYMMDD') || '|' || q.STRG_REQ_NBR || '|' || q.STRD_ITEM_SEQ;
                dbms_lob.append (retVal, '<tr' || CASE WHEN v_details <> '0' THEN ' style="font-weight:bold;"' END || '>'
                                         || HTML_CELL (q.OWNER_NAME, 'text-align:right;') || HTML_CELL (q.GDS_DESC, 'text-align:right;')
                                         || HTML_CELL (q.ACTL_QTY) || HTML_CELL (q.ACTL_WGT)
                                         || HTML_CELL (q.PKGS_QTY_BALC) || HTML_CELL (q.PKGS_WGT_BALC)
                                         || HTML_CELL (GOODS_ORIGNFormula (v_p_curr_port_cd, q.STRG_REQ_NBR, q.STRG_REQ_DT), 'text-align:right;')
                                         || HTML_CELL (q.STRG_REQ_NBR) || HTML_CELL (TO_CHAR (q.STRG_REQ_DT, 'MI-MM-YYYY'))
                                         || HTML_CELL (MARKINGFormula (v_p_curr_port_cd, q.STRG_REQ_NBR, q.STRG_REQ_DT, q.MARK))
                                         || HTML_CELL (q.STRD_ITEM_SEQ) || '</tr>');
                -- M_G_FINAL_TARIFF_CD_GRPFR1: out items only with P_DETAILS <> 0 and CS_1 <> 0
                IF v_details <> '0' AND q.CS_1 > 0 THEN
                    dbms_lob.append (retVal, '<tr><td colspan="11" style="padding:2px 18px;"><table class="data" dir="rtl" style="background:#f6f7fb;"><thead><tr><th>طلب الأخراج</th><th>تاريخ  الأخراج</th><th>الكمية المخرجة</th><th>الوزن المخرج</th><th>اسم المستفيد</th></tr></thead><tbody>');
                    v_open_out := TRUE;
                END IF;
            END IF;
            -- R_G_FINAL_TARIFF_CD1: one out item
            IF v_open_out AND q.OUT_REQ_NBR IS NOT NULL THEN
                dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.OUT_REQ_NBR) || HTML_CELL (TO_CHAR (q.OUT_REQ_DT, 'MI-MM-YYYY'))
                                         || HTML_CELL (q.OUT_PKGS_QTY) || HTML_CELL (q.OUT_PKGS_WGT)
                                         || HTML_CELL (IMPR_NAMEFormula (v_p_curr_port_cd, q.OUT_REQ_NBR, q.OUT_REQ_DT), 'text-align:right;')
                                         || '</tr>');
            END IF;
        END LOOP;
        IF v_open_out THEN
            dbms_lob.append (retVal, '</tbody></table></td></tr>');
        END IF;
        IF v_open_items THEN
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
    END ARD_SPSS8313;
END SPSS8313_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8313_ARD FOR LIB_APX_USR.SPSS8313_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8313_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8313_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8313_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8313_ARD TO CUSTOMS;
