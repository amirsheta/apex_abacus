-- =============================================================================
-- Package body: SPSS8270_ARD   (matches SPSS8270_ARD_spec.sql)   Version: 001
-- Layout of SPSS8270.rdf (Landscape, right to left):
--   margin : port name (V_PORT_NAME_SEC1), title P_MODULE_NAME, V_NAME (period), footer رقم التقرير + page
--   R_CG$G_G1 (row): رقم الرحلة, تاريخها, خطاب التحويل, التاريخ, تاريخ الوصول, تاريخ التفريغ, عدد المانفستات, عدد البوالص, عدد الحاويات, عدد المركبات
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8270_ARD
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

    -- CF_SUM_CONTANURFormula من الـ RDF: عدد الحاويات المميزة لرحلة النقل
    FUNCTION CF_SUM_CONTANURFormula (P_SRCE_PORT_CD NUMBER, P_VYG_NBR NUMBER, P_VYG_DT DATE) RETURN NUMBER IS
    TOT_CNTNRS NUMBER := 0;
    BEGIN
     SELECT COUNT(*) INTO TOT_CNTNRS FROM
     (SELECT DISTINCT VBI.PORT_CD,VBI.MFST_TYPE,VBI.MFST_NBR,VBI.MFST_DT,VBI.CNTNR_SEQ
      FROM VSSL_BL_ITEMS VBI,SHPMTS_TRNFR_ITEMS TI,SHPMTS_TRNFR_MFSTS TM
      WHERE TM.SRCE_PORT_CD = P_SRCE_PORT_CD
      AND  TM.VYG_NBR = P_VYG_NBR
      AND  TM.VYG_DT = P_VYG_DT
      AND TM.SRCE_PORT_CD = TI.SRCE_PORT_CD
      AND TM.VYG_MFST_NBR = TI.VYG_MFST_NBR
      AND TM.VYG_MFST_DT = TI.VYG_MFST_DT
      AND TI.SRCE_PORT_CD = VBI.PORT_CD
      AND TI.MFST_TYPE = VBI.MFST_TYPE
      AND TI.VSSL_MFST_NBR = VBI.MFST_NBR
      AND TI.VSSL_MFST_DT = VBI.MFST_DT
      AND TI.BL_SEQ = VBI.BL_SEQ
      AND TI.BL_ITEM_SEQ = VBI.ITEM_SEQ
      AND VBI.CNTNR_SEQ IS NOT NULL);
      RETURN TOT_CNTNRS;
    END CF_SUM_CONTANURFormula;

    FUNCTION ARD_SPSS8270 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB
    IS
        retVal                 CLOB;
        v_p_port_cd            VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_start_dt             DATE := TO_DATE (P_PARAMETER2, 'YYYY-MM-MI');
        v_end_dt               DATE := TO_DATE (P_PARAMETER3, 'YYYY-MM-MI');
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER4);
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER5;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER6;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_title                VARCHAR2 (1000);  -- V_NAME
    BEGIN
        DBMS_LOB.createtemporary (retVal, TRUE);

        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        -- V_NAMEFormula
        IF v_start_dt IS NOT NULL THEN
            v_title := ' خلال الفترة من تاريخ ' || TO_CHAR (v_start_dt, 'MI-MM-YYYY') || '  الى تاريخ '
                       || TO_CHAR (v_end_dt, 'MI-MM-YYYY');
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

        dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>رقم الرحلة</th><th>تاريخها</th><th>خطاب التحويل</th><th>التاريخ</th><th>تاريخ الوصول</th><th>تاريخ التفريغ</th><th>عدد المانفستات</th><th>عدد البوالص</th><th>عدد الحاويات</th><th>عدد المركبات</th></tr></thead><tbody>');
        -- CG$Q_TRNFR_ITEMS من الـ RDF (نفس الـ FROM / WHERE)، مجمّعة على CG$G_G1
        FOR q IN (SELECT SRCE_PORT_CD, VYG_NBR, VYG_DT, TRNF_LETR_NBR, LETR_SUB_NBR, TRNF_LETR_DT, VYG_ARVL_DT, VYG_UNLD_DT,
                         COUNT (DISTINCT CASE WHEN VYG_MFST_NBR IS NOT NULL
                                              THEN VYG_MFST_NBR || '/' || TO_CHAR (VYG_MFST_DT, 'YYYYMMDD') END) CS_COUNT_MFST,
                         COUNT (DISTINCT CASE WHEN BL_SEQ IS NOT NULL
                                              THEN VYG_MFST_NBR || '/' || TO_CHAR (VYG_MFST_DT, 'YYYYMMDD') || '/' || PORT_CD
                                                   || '/' || MFST_TYPE || '/' || MFST_NBR || '/' || TO_CHAR (MFST_DT, 'YYYYMMDD')
                                                   || '/' || BL_SEQ END) CS_SUM_BL_SEQ,
                         COUNT (DISTINCT CASE WHEN MARK_REQ = 1
                                              THEN VYG_MFST_NBR || '/' || TO_CHAR (VYG_MFST_DT, 'YYYYMMDD') || '/' || PORT_CD
                                                   || '/' || MFST_TYPE || '/' || MFST_NBR || '/' || TO_CHAR (MFST_DT, 'YYYYMMDD')
                                                   || '/' || BL_SEQ || '/' || ITEM_SEQ || '/' || CNTNR_SEQ END) CS_SUM_CAR_NUM
                    FROM (SELECT DISTINCT STL.SRCE_PORT_CD SRCE_PORT_CD, STL.VYG_NBR VYG_NBR, STL.VYG_DT VYG_DT,
                                 STL.TRNF_LETR_NBR TRNF_LETR_NBR, STL.LETR_SUB_NBR LETR_SUB_NBR, STL.TRNF_LETR_DT TRNF_LETR_DT,
                                 STL.VYG_ARVL_DT VYG_ARVL_DT, STL.VYG_UNLD_DT VYG_UNLD_DT, TM.VYG_MFST_NBR, TM.VYG_MFST_DT,
                                 VBI.PORT_CD, VBI.MFST_TYPE, VBI.MFST_NBR, VBI.MFST_DT, VBI.CNTNR_SEQ, TI.BL_SEQ,
                                 VBI.ITEM_SEQ, SGT.MARK_REQ
                            FROM SHPMTS_TRNFR_LETRS STL, SHPMTS_TRNFR_MFSTS TM, VSSL_BL_ITEMS VBI, SHPMTS_TRNFR_ITEMS TI,
                                 SEA_GOODS_TYPES SGT
                           WHERE STL.SRCE_PORT_CD = v_p_port_cd AND
                                 TO_CHAR (STL.VYG_DT, 'YYYY-MM-MI') >= TO_CHAR (v_start_dt, 'YYYY-MM-MI') AND
                                 TO_CHAR (STL.VYG_DT, 'YYYY-MM-MI') <= TO_CHAR (v_end_dt, 'YYYY-MM-MI')
                             AND STL.SRCE_PORT_CD = TM.SRCE_PORT_CD (+) AND STL.VYG_NBR = TM.VYG_NBR (+)
                             AND STL.VYG_DT = TM.VYG_DT (+)
                             AND TM.SRCE_PORT_CD = TI.SRCE_PORT_CD (+) AND TM.VYG_MFST_NBR = TI.VYG_MFST_NBR (+)
                             AND TM.VYG_MFST_DT = TI.VYG_MFST_DT (+)
                             AND TI.SRCE_PORT_CD = VBI.PORT_CD (+) AND TI.MFST_TYPE = VBI.MFST_TYPE (+)
                             AND TI.VSSL_MFST_NBR = VBI.MFST_NBR (+) AND TI.VSSL_MFST_DT = VBI.MFST_DT (+)
                             AND TI.BL_SEQ = VBI.BL_SEQ (+) AND TI.BL_ITEM_SEQ = VBI.ITEM_SEQ (+)
                             AND VBI.GDS_TYPE_CD = SGT.GDS_TYPE_CD (+))
                   GROUP BY SRCE_PORT_CD, VYG_NBR, VYG_DT, TRNF_LETR_NBR, LETR_SUB_NBR, TRNF_LETR_DT, VYG_ARVL_DT, VYG_UNLD_DT
                   ORDER BY SRCE_PORT_CD, VYG_NBR, VYG_DT, TRNF_LETR_NBR, LETR_SUB_NBR, TRNF_LETR_DT, VYG_ARVL_DT, VYG_UNLD_DT)
        LOOP
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.VYG_NBR)
                                     || HTML_CELL (TO_CHAR (q.VYG_DT, 'MI-MM-YYYY'))
                                     || HTML_CELL (q.TRNF_LETR_NBR || CASE WHEN q.LETR_SUB_NBR IS NOT NULL THEN ' / ' || q.LETR_SUB_NBR END)
                                     || HTML_CELL (TO_CHAR (q.TRNF_LETR_DT, 'MI-MM-YYYY'))
                                     || HTML_CELL (TO_CHAR (q.VYG_ARVL_DT, 'MI-MM-YYYY'))
                                     || HTML_CELL (TO_CHAR (q.VYG_UNLD_DT, 'MI-MM-YYYY'))
                                     || HTML_CELL (q.CS_COUNT_MFST)
                                     || HTML_CELL (q.CS_SUM_BL_SEQ)
                                     || HTML_CELL (CF_SUM_CONTANURFormula (q.SRCE_PORT_CD, q.VYG_NBR, q.VYG_DT))
                                     || HTML_CELL (q.CS_SUM_CAR_NUM) || '</tr>');
        END LOOP;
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
    END ARD_SPSS8270;
END SPSS8270_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8270_ARD FOR LIB_APX_USR.SPSS8270_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8270_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8270_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8270_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8270_ARD TO CUSTOMS;
