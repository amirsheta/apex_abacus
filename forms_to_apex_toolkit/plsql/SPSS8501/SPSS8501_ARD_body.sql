-- =============================================================================
-- Package body: SPSS8501_ARD   (matches SPSS8501_ARD_spec.sql)   Version: 001
-- Layout of SPSS8501.rdf (main section landscape, right to left):
--   margin : port name, title P_MODULE_NAME, subtitle V_TIT (خلال الفترة من تاريخ ... إلى تاريخ ...),
--            footer رقم التقرير / تاريخه هـ / م + page
--   CG$G_MAS_G (per manifest): رقم المانفيست, لسنة, تاريخ المانفيست, الباخرة, رقم الرحلة, الوكيل الملاحي,
--            تاريخ الوصول, تاريخ الإبحار
--   G_OWNER_NBR (per BL): مسلسل بوليصة, الرقم الأصلي, المالك, عدد الأصناف, عدد الحاويات, وزن البوليصة,
--            بلد التفريغ, ميناء التفريغ, مرحلة البوليصة
--   CG$G_DET_G: م, وصف الصنف, م.الحاوية, علامة الحاوية, نوع الحاوية, رقم البيان, رخصة المخلص, حالة البيان, تاريخ البيان, العلامة /الشاسيه
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8501_ARD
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

    FUNCTION ARD_SPSS8501 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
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
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_p_sta_cd             VARCHAR2 (100) := NVL (TRIM (P_PARAMETER2), '1');
        v_start_dt             DATE := TO_DATE (TRIM (P_PARAMETER3), 'YYYY-MM-MI');
        v_end_dt               DATE := TO_DATE (TRIM (P_PARAMETER4), 'YYYY-MM-MI');
        v_p_mfst_nbr           VARCHAR2 (100) := TRIM (P_PARAMETER5);
        v_p_mfst_dt            DATE := TO_DATE (TRIM (P_PARAMETER6), 'YYYY-MM-MI');
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER7;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER8;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_prev_mfst            VARCHAR2 (4000);  -- CG$G_MAS_G اللي فات (break)
        v_prev_bl              VARCHAR2 (4000);  -- G_OWNER_NBR اللي فات (break)
        v_dcltn_nbr            VARCHAR2 (100);   -- placeholders of CF_CG$G_DET_G
        v_lic_nbr              VARCHAR2 (100);
        v_dcltn_status         VARCHAR2 (4000);
        v_dcltn_dt             DATE;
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
      <p style="text-align:center;margin:2px;"><span style="color:#0e0f50;font-size:12px;">' || APEX_ESCAPE.HTML ('خلال الفترة من تاريخ : ' || TO_CHAR (v_start_dt, 'MI-MM-RRRR') || '  إلى تاريخ : ' || TO_CHAR (v_end_dt, 'MI-MM-RRRR')) || '</span></p>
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

        -- Q_1 من الـ RDF، نفس الـ FROM / WHERE؛ &P_MFST_QRY = v_p_mfst_nbr / v_p_mfst_dt، &P_ADD_WHERE = فروع v_p_sta_cd
        FOR q IN (SELECT VB.MFST_NBR MFST_NBR22,
                         VM.MFST_YEAR VM_MFST_YEAR,
                         VB.MFST_DT MFST_DT22,
                         ' '||L_SHP.VSSL_ARBC_NAME L_SHP_VSSL_ARBC_NAME,
                         ' '||L_SHAG.AGNT_ARBC_NAME L_SHAG_AGNT_ARBC_NAME,
                         VM.VYG_NBR VYG_NBR,
                         VM.ARRVL_DT ARRVL_DT,
                         VM.DPTR_DT VM_DPTR_DT,
                         VB.BL_SEQ BL_SEQ22,
                         VB.BL_NBR BL_NBR,
                         ' '||BO.OWNER_NAME OWNER_NAME,
                         VB.BL_TOT_ITEMS BL_TOT_ITEMS,
                         VB.BL_CNTNRS_QTY BL_CNTNRS_QTY,
                         VB.BL_TOT_KG_WGT BL_TOT_KG_WGT,
                         ' '||L_CTRY.CRTY_ARBC_NAME L_CTRY_CRTY_ARBC_NAME,
                         ' '||L_FP.PORT_ENG_NAME L_FP_PORT_ENG_NAME,
                         ' '||CG12.RV_MEANING BL_STG_CDM,
                         VBI.ITEM_SEQ ITEM_SEQ2,
                         ' '||VBI.ITEM_GDS_DESC ITEM_GDS_DESC,
                         VBI.CNTNR_SEQ CNTNR_SEQ2,
                         VC.CNTNR_MRK CNTNR_MRK,
                         L_CNTT.CNTNR_TYPE L_CNTT_CNTNR_TYPE,
                         VBI.ITEM_MARK ITEM_MARK,
                         VB.BL_STA_CD BL_STA_CD,
                         VB.DCLTN_ISN VB_DCLTN_ISN
                    FROM CG_REF_CODES CG12,
                         COUNTRIES L_CTRY,
                         FORIEGN_PORTS L_FP,
                         BL_OWNERS BO,
                         SHIPS L_SHP,
                         SHPG_AGNTS L_SHAG,
                         VSSL_MFSTS VM,
                         VSSL_BLS VB,
                         CNTNR_TYPES L_CNTT,
                         VSSL_CNTNRS VC,
                         VSSL_BL_ITEMS VBI
                   WHERE VM.PORT_CD = v_p_curr_port_cd AND
                         VM.MFST_TYPE = 2 AND
                         (VM.MFST_NBR = v_p_mfst_nbr OR v_p_mfst_nbr IS NULL) AND
                         (TO_CHAR (VM.MFST_DT, 'RRRR-MM-MI') = TO_CHAR (v_p_mfst_dt, 'RRRR-MM-MI') OR v_p_mfst_nbr IS NULL) AND
                         TO_CHAR (VM.DPTR_DT, 'RRRR-MM-MI') BETWEEN TO_CHAR (v_start_dt, 'RRRR-MM-MI') AND
                                                                  TO_CHAR (v_end_dt, 'RRRR-MM-MI') AND
                         VB.BL_STA_CD = 1 AND
                         VB.PORT_CD = VBI.PORT_CD AND
                         VB.MFST_TYPE = VBI.MFST_TYPE AND
                         VB.MFST_NBR = VBI.MFST_NBR AND
                         VB.MFST_DT = VBI.MFST_DT AND
                         VB.BL_SEQ = VBI.BL_SEQ AND
                         VB.PORT_CD = VM.PORT_CD AND
                         VB.MFST_TYPE = VM.MFST_TYPE AND
                         VB.MFST_NBR = VM.MFST_NBR AND
                         VB.MFST_DT = VM.MFST_DT AND
                         VB.PORT_CD = BO.PORT_CD (+) AND
                         VB.MFST_TYPE = BO.MFST_TYPE (+) AND
                         VB.MFST_NBR = BO.MFST_NBR (+) AND
                         VB.MFST_DT = BO.MFST_DT (+) AND
                         VB.OWNER_NBR = BO.OWNER_NBR (+) AND
                         VB.CTRY_CD = L_FP.CTRY_CD AND
                         VB.FRGN_PORT_CD = L_FP.PORT_CD AND
                         VB.FRGN_PORT_TYPE_CD = L_FP.PORT_TYPE_CD AND
                         VBI.PORT_CD = VC.PORT_CD (+) AND
                         VBI.MFST_TYPE = VC.MFST_TYPE (+) AND
                         VBI.MFST_NBR = VC.MFST_NBR (+) AND
                         VBI.MFST_DT = VC.MFST_DT (+) AND
                         VBI.CNTNR_SEQ = VC.CNTNR_SEQ (+) AND
                         VC.CNTNR_TYPE_CD = L_CNTT.CNTNR_TYPE_CD (+) AND
                         VM.SHPG_AGNT_NBR = L_SHAG.SHPG_AGNT_NBR AND
                         VM.PORT_CD = L_SHP.PORT_CD AND
                         VM.SHIP_CD = L_SHP.SHIP_CD AND
                         L_FP.CTRY_CD = L_CTRY.CTRY_CD AND
                         CG12.RV_DOMAIN = 'BL_STAGES' AND CG12.RV_LOW_VALUE = VB.BL_STG_CD AND
                         (   v_p_sta_cd = '1'
                          OR (v_p_sta_cd = '2' AND VB.DCLTN_ISN IS NULL)
                          OR (v_p_sta_cd = '3'
                              AND EXISTS (SELECT 1 FROM DECLARATIONS DC
                                           WHERE VB.PORT_CD = DC.PORT_CD AND VB.DCLTN_ISN = DC.DCLTN_ISN
                                             AND DC.DCLTN_STA_CD <> 5))
                          OR (v_p_sta_cd = '4' AND VB.DCLTN_ISN IS NULL
                              AND EXISTS (SELECT 1 FROM BL_ITEM_ENTRIES BIE
                                           WHERE VB.PORT_CD = BIE.PORT_CD AND VB.MFST_TYPE = BIE.MFST_TYPE
                                             AND VB.MFST_NBR = BIE.MFST_NBR AND VB.MFST_DT = BIE.MFST_DT
                                             AND VB.BL_SEQ = BIE.BL_SEQ)))
                   ORDER BY VB.MFST_DT, VB.MFST_NBR, VB.BL_SEQ, VBI.ITEM_SEQ)
        LOOP
            -- CG$G_MAS_G: break on the manifest
            IF v_prev_mfst IS NULL OR v_prev_mfst <> q.MFST_NBR22 || '|' || TO_CHAR (q.MFST_DT22, 'YYYYMMDDHH24MISS') THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_mfst := q.MFST_NBR22 || '|' || TO_CHAR (q.MFST_DT22, 'YYYYMMDDHH24MISS');
                v_prev_bl := NULL;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:1px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('رقم المانفيست :', q.MFST_NBR22) || '</td><td>'
                                         || LABEL_VALUE ('لسنة :', q.VM_MFST_YEAR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ المانفيست :', TO_CHAR (q.MFST_DT22, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('الباخرة :', q.L_SHP_VSSL_ARBC_NAME) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('رقــم الـرحـلـــة:', q.VYG_NBR) || '</td><td>'
                                         || LABEL_VALUE ('الوكيل الملاحي :', q.L_SHAG_AGNT_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ الوصول :', TO_CHAR (q.ARRVL_DT, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('تـاريـخ الإبحار :', TO_CHAR (q.VM_DPTR_DT, 'MI-MM-YYYY'))
                                         || '</td></tr></tbody></table>');
            END IF;
            -- G_OWNER_NBR: break on the BL
            IF v_prev_bl IS NULL OR v_prev_bl <> TO_CHAR (q.BL_SEQ22) THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_bl := TO_CHAR (q.BL_SEQ22);
                dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                         || LABEL_VALUE ('مسلسل بوليصة :', q.BL_SEQ22) || '</td><td>'
                                         || LABEL_VALUE ('الـرقـم الأصـلي :', q.BL_NBR) || '</td><td colspan="2">'
                                         || LABEL_VALUE ('المالك :', q.OWNER_NAME) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('عدد الأصناف :', q.BL_TOT_ITEMS) || '</td><td>'
                                         || LABEL_VALUE ('عدد الحاويات :', q.BL_CNTNRS_QTY) || '</td><td colspan="2">'
                                         || LABEL_VALUE ('وزن البوليصة :', q.BL_TOT_KG_WGT) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('بلد التفريغ :', q.L_CTRY_CRTY_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('ميناء التفريغ :', q.L_FP_PORT_ENG_NAME) || '</td><td colspan="2">'
                                         || LABEL_VALUE ('مرحلة البوليصة :', q.BL_STG_CDM) || '</td></tr></tbody></table>');
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>م</th><th>وصف الصنف</th><th>م.الحاوية</th><th>علامة الحاوية</th><th>نوع الحاوية</th><th>رقم البيان</th><th>رخصة المخلص</th><th>حالة البيان</th><th>تاريخ البيان</th><th>العلامة /الشاسيه</th></tr></thead><tbody>');
            END IF;
            -- CF_CG$G_DET_G: declaration of the BL
            v_dcltn_nbr := NULL; v_lic_nbr := NULL; v_dcltn_status := NULL; v_dcltn_dt := NULL;
            IF q.VB_DCLTN_ISN IS NOT NULL THEN
                BEGIN
                    SELECT DECLARATIONS.DCLTN_NBR, DECLARATIONS.LIC_NBR, DCLTN_STATUS.DCLTN_STA_DESC, DECLARATIONS.DCLTN_DT
                      INTO v_dcltn_nbr, v_lic_nbr, v_dcltn_status, v_dcltn_dt
                      FROM DECLARATIONS, DCLTN_STATUS
                     WHERE DECLARATIONS.PORT_CD = v_p_curr_port_cd
                       AND DECLARATIONS.DCLTN_ISN = q.VB_DCLTN_ISN
                       AND DECLARATIONS.DCLTN_TYPE_CD = DCLTN_STATUS.DCLTN_TYPE_CD
                       AND DECLARATIONS.DCLTN_STA_CD = DCLTN_STATUS.DCLTN_STA_CD;
                EXCEPTION
                    WHEN OTHERS THEN   -- RDF: WHEN OTHERS THEN return(1) - the cells stay empty
                        v_dcltn_nbr := NULL; v_lic_nbr := NULL; v_dcltn_status := NULL; v_dcltn_dt := NULL;
                END;
            END IF;
            -- CG$G_DET_G: one item
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.ITEM_SEQ2) || HTML_CELL (q.ITEM_GDS_DESC, 'text-align:right;')
                                     || HTML_CELL (q.CNTNR_SEQ2) || HTML_CELL (q.CNTNR_MRK) || HTML_CELL (q.L_CNTT_CNTNR_TYPE)
                                     || HTML_CELL (v_dcltn_nbr) || HTML_CELL (v_lic_nbr)
                                     || HTML_CELL (v_dcltn_status, 'text-align:right;')
                                     || HTML_CELL (TO_CHAR (v_dcltn_dt, 'MI-MM-YYYY'))
                                     || HTML_CELL (q.ITEM_MARK) || '</tr>');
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
    END ARD_SPSS8501;
END SPSS8501_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8501_ARD FOR LIB_APX_USR.SPSS8501_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8501_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8501_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8501_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8501_ARD TO CUSTOMS;
