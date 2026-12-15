-- =============================================================================
-- Package body: SPSS8660_ARD   (matches SPSS8660_ARD_spec.sql)   Version: 001
-- Layout of SPSS8660.rdf (main section landscape, right to left):
--   margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name (V_PORT_NAME_SEC1),
--            title P_MODULE_NAME + V_NAME (period), footer رقم التقرير / تاريخه هـ / م + page
--   R_CG$G_LOAD_PERMITS (row): التصريح, تاريخ التصريح, المتجهة الى دولة, وكيل الشحن, مانفيست صادر, الباخرة, تاريخ الشحن, رقم الرحلة, تاريخ الوصول, البوالص, الحاويات, المركبات, الطرود
--   M_1: المجموع: V_TOT_BLS, V_TOT_CNTNRS, V_TOT_VEHICLS, V_TOT_OTHERS
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8660_ARD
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

    FUNCTION ARD_SPSS8660 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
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
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_title                VARCHAR2 (250);   -- V_NAME
        v_bls                  NUMBER;           -- V_BLS_COUNT
        v_cntnrs               NUMBER;           -- V_CNTNER_COUNT
        v_vehicles             NUMBER;           -- V_VEHICLS
        v_others               NUMBER;           -- V_OTHER_UNITES
        v_tot_bls              NUMBER := 0;      -- V_TOT_BLS
        v_tot_cntnrs           NUMBER := 0;      -- V_TOT_CNTNRS
        v_tot_vehicles         NUMBER := 0;      -- V_TOT_VEHICLS
        v_tot_others           NUMBER := 0;      -- V_TOT_OTHERS
    BEGIN
        DBMS_LOB.createtemporary (retVal, TRUE);

        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        IF v_start_dt IS NOT NULL THEN   -- V_NAMEFormula
            v_title := ' فى خلال الفترة من تاريخ ' || TO_CHAR (v_start_dt, 'MI-MM-YYYY') || '  الى تاريخ ' || TO_CHAR (v_end_dt, 'MI-MM-YYYY');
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

        dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>التصريح</th><th>تاريخ التصريح</th><th>المتجهة الى دولة</th><th>وكيل الشحن</th><th>مانفيست صادر</th><th>الباخرة</th><th>تاريخ الشحن</th><th>رقم الرحلة</th><th>تاريخ الوصول</th><th>البوالص</th><th>الحاويات</th><th>المركبات</th><th>الطرود</th></tr></thead><tbody>');
        -- CG$Q_LOAD_PERMITS من الـ RDF، نفس الـ FROM / الربط / ORDER BY
        FOR q IN (SELECT LP.PERMIT_NBR PERMIT_NBR,
                         LP.PERMIT_DT PERMIT_DT,
                         L_CTRY.CRTY_ARBC_NAME L_CTRY_CRTY_ARBC_NAME,
                         L_SHAG.AGNT_ARBC_NAME L_SHAG_AGNT_ARBC_NAME,
                         LP.MFST_NBR MFST_NBR,
                         L_SHP.VSSL_ARBC_NAME L_SHP_VSSL_ARBC_NAME,
                         L_VM2.DPTR_DT L_VM2_DPTR_DT,
                         L_VM2.VYG_NBR L_VM2_VYG_NBR,
                         L_VM2.ARRVL_DT L_VM2_ARRVL_DT,
                         LP.PORT_CD PORT_CD
                    FROM COUNTRIES L_CTRY,
                         FORIEGN_PORTS L_FP,
                         SHIPS L_SHP,
                         VSSL_MFSTS L_VM2,
                         SHPG_AGNTS L_SHAG,
                         LOAD_PERMITS LP
                   WHERE (LP.PORT_CD = v_p_curr_port_cd) AND
                         -- LP.PERMIT_DT BETWEEN :START_DT AND :END_DT, by day as CHECK_VAL (spec D4)
                         TO_CHAR (LP.PERMIT_DT, 'YYYY-MM-MI') >= TO_CHAR (v_start_dt, 'YYYY-MM-MI') AND
                         TO_CHAR (LP.PERMIT_DT, 'YYYY-MM-MI') <= TO_CHAR (v_end_dt, 'YYYY-MM-MI') AND
                         LP.SHPG_AGNT_NBR = L_SHAG.SHPG_AGNT_NBR AND
                         LP.PORT_CD = L_VM2.PORT_CD AND
                         LP.MFST_TYPE = L_VM2.MFST_TYPE AND
                         LP.MFST_NBR = L_VM2.MFST_NBR AND
                         LP.MFST_DT = L_VM2.MFST_DT AND
                         L_VM2.PORT_CD = L_SHP.PORT_CD AND
                         L_VM2.SHIP_CD = L_SHP.SHIP_CD AND
                         LP.CTRY_CD = L_FP.CTRY_CD AND
                         LP.FRGN_PORT_CD = L_FP.PORT_CD AND
                         LP.PORT_TYPE_CD = L_FP.PORT_TYPE_CD AND
                         L_FP.CTRY_CD = L_CTRY.CTRY_CD
                   ORDER BY LP.PERMIT_NBR)
        LOOP
            -- V_BLS_COUNTFormula
            SELECT COUNT (DISTINCT BL_SEQ) INTO v_bls FROM TRANSHP_ITEMS
             WHERE PORT_CD = q.PORT_CD AND PERMIT_NBR = q.PERMIT_NBR AND PERMIT_DT = q.PERMIT_DT;
            -- V_CNTNER_COUNTFormula
            SELECT COUNT (*) INTO v_cntnrs
              FROM (SELECT DISTINCT VBI.PORT_CD, VBI.MFST_TYPE, VBI.MFST_NBR, VBI.MFST_DT, VBI.CNTNR_SEQ
                      FROM TRANSHP_ITEMS TI, VSSL_BL_ITEMS VBI
                     WHERE TI.PORT_CD = q.PORT_CD AND TI.PERMIT_NBR = q.PERMIT_NBR AND TI.PERMIT_DT = q.PERMIT_DT
                       AND VBI.PORT_CD = TI.PORT_CD AND VBI.MFST_TYPE = TI.MFST_TYPE AND VBI.MFST_NBR = TI.MFST_NBR
                       AND VBI.MFST_DT = TI.MFST_DT AND VBI.BL_SEQ = TI.BL_SEQ AND VBI.ITEM_SEQ = TI.ITEM_SEQ
                       AND VBI.CNTNR_SEQ IS NOT NULL);
            -- V_VEHICLSFormula
            SELECT COUNT (*) INTO v_vehicles FROM TRANSHP_ITEMS TI
             WHERE TI.PORT_CD = q.PORT_CD AND TI.PERMIT_NBR = q.PERMIT_NBR AND TI.PERMIT_DT = q.PERMIT_DT
               AND EXISTS (SELECT NULL FROM VSSL_BL_ITEMS VBI, SEA_GOODS_TYPES SGT
                            WHERE VBI.PORT_CD = TI.PORT_CD AND VBI.MFST_TYPE = TI.MFST_TYPE AND VBI.MFST_NBR = TI.MFST_NBR
                              AND VBI.MFST_DT = TI.MFST_DT AND VBI.BL_SEQ = TI.BL_SEQ AND VBI.ITEM_SEQ = TI.ITEM_SEQ
                              AND VBI.GDS_TYPE_CD = SGT.GDS_TYPE_CD AND SGT.MARK_REQ = 1);
            -- V_OTHER_UNITESFormula
            SELECT SUM (VBI.ACTL_QTY) INTO v_others
              FROM VSSL_BL_ITEMS VBI, SEA_GOODS_TYPES SGT, TRANSHP_ITEMS TI
             WHERE TI.PORT_CD = q.PORT_CD AND TI.PERMIT_NBR = q.PERMIT_NBR AND TI.PERMIT_DT = q.PERMIT_DT
               AND VBI.PORT_CD = TI.PORT_CD AND VBI.MFST_TYPE = TI.MFST_TYPE AND VBI.MFST_NBR = TI.MFST_NBR
               AND VBI.MFST_DT = TI.MFST_DT AND VBI.BL_SEQ = TI.BL_SEQ AND VBI.ITEM_SEQ = TI.ITEM_SEQ
               AND VBI.CNTNR_SEQ IS NULL AND VBI.GDS_TYPE_CD = SGT.GDS_TYPE_CD AND SGT.MARK_REQ <> 1;
            v_tot_bls      := v_tot_bls + NVL (v_bls, 0);
            v_tot_cntnrs   := v_tot_cntnrs + NVL (v_cntnrs, 0);
            v_tot_vehicles := v_tot_vehicles + NVL (v_vehicles, 0);
            v_tot_others   := v_tot_others + NVL (v_others, 0);
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.PERMIT_NBR) || HTML_CELL (TO_CHAR (q.PERMIT_DT, 'MI-MM-YYYY'))
                                     || HTML_CELL (q.L_CTRY_CRTY_ARBC_NAME, 'text-align:right;')
                                     || HTML_CELL (q.L_SHAG_AGNT_ARBC_NAME, 'text-align:right;')
                                     || HTML_CELL (q.MFST_NBR)
                                     || HTML_CELL (q.L_SHP_VSSL_ARBC_NAME, 'text-align:right;')
                                     || HTML_CELL (TO_CHAR (q.L_VM2_DPTR_DT, 'MI-MM-YYYY'))
                                     || HTML_CELL (q.L_VM2_VYG_NBR)
                                     || HTML_CELL (TO_CHAR (q.L_VM2_ARRVL_DT, 'MI-MM-YYYY'))
                                     || HTML_CELL (v_bls) || HTML_CELL (v_cntnrs)
                                     || HTML_CELL (v_vehicles) || HTML_CELL (v_others) || '</tr>');
        END LOOP;
        -- M_1: المجموع: V_TOT_BLS / V_TOT_CNTNRS / V_TOT_VEHICLS / V_TOT_OTHERS (valueIfNull 0)
        dbms_lob.append (retVal, '<tr><td colspan="9" style="text-align:left;font-weight:bold;">المجموع:</td>'
                                 || HTML_CELL (v_tot_bls) || HTML_CELL (v_tot_cntnrs)
                                 || HTML_CELL (v_tot_vehicles) || HTML_CELL (v_tot_others) || '</tr>');
        dbms_lob.append (retVal, '</tbody></table>');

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
    END ARD_SPSS8660;
END SPSS8660_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8660_ARD FOR LIB_APX_USR.SPSS8660_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8660_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8660_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8660_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8660_ARD TO CUSTOMS;
