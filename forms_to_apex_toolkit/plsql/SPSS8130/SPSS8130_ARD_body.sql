-- =============================================================================
-- Package body: SPSS8130_ARD   (matches SPSS8130_ARD_spec.sql)   Version: 001
-- Layout of SPSS8130.rdf (main section Landscape, right to left):
--   margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name (V_PORT_NAME_SEC1), التاريخ /
--            الموافق / الرقم, title P_MODULE_NAME, footer رقم التقرير / تاريخه هـ / م + page
--   R_1 (G_MFST_TYPE, per manifest): نوع المانفيست, رقم المانفيست, السنة, تاريخها, اسم الباخرة, جنسية الباخرة,
--            رقم الرحلة, تاريخ الوصول, تاريخ التفريغ, تاريخ الأبحار, الوكيل الملاحي
--   R_2 (G_BL_SEQ2, per BL): البوليصة, الرقم الأصلي, وكيل الشحن, المالك, بلد الشحن, ميناء الشحن
--   R_CG$G_VSSL_BL_ITEMS: مسلسل الصنف, نوع المركبة, الوصف, العلامة المميزة/الشاسيه
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8130_ARD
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

    -- vm_mfst_type_meanFormula من الـ RDF: اسم نوع المانفيست (الـ bind :vm_mfst_type بقى parameter)
    function vm_mfst_type_meanFormula (VM_MFST_TYPE NUMBER) return VARCHAR2 is
    CH VARCHAR2(100);
    begin
      SELECT ' '||RV_MEANING INTO CH FROM CG_REF_CODES WHERE
      RV_DOMAIN='MFST_TYPES' AND RV_LOW_VALUE=vm_mfst_type_meanFormula.VM_MFST_TYPE;
      RETURN(CH);
    EXCEPTION
    	WHEN NO_DATA_FOUND THEN
    	RETURN(NULL);
    end;

    FUNCTION ARD_SPSS8130 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB
    IS
        retVal                 CLOB;
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_p_mfst_type          VARCHAR2 (100) := TRIM (P_PARAMETER2);
        v_p_mfst_nbr           VARCHAR2 (100) := TRIM (P_PARAMETER3);
        v_p_mfst_dt            DATE := TO_DATE (P_PARAMETER4, 'YYYY-MM-MI');
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER5;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER6;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_prev_mfst            VARCHAR2 (4000);  -- G_MFST_TYPE اللي فات (break)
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

        -- CG$Q_VSSL_BL_ITEMS من الـ RDF (الأعمدة اللي في الـ layout)، نفس الـ FROM / WHERE
        FOR q IN (SELECT VM.MFST_TYPE VM_MFST_TYPE,
                         VM.MFST_NBR MFST_NBR,
                         VM.MFST_YEAR VM_MFST_YEAR,
                         VM.MFST_DT MFST_DT,
                         VM.VYG_NBR VYG_NBR,
                         VM.ARRVL_DT ARRVL_DT,
                         VM.UNLD_DT VM_UNLD_DT,
                         VM.DPTR_DT VM_DPTR_DT,
                         ' '||L_CTRY2.CRTY_ARBC_NAME L_CTRY_CRTY_ARBC_NAME2,
                         ' '||L_CTRY.CRTY_ARBC_NAME L_CTRY_CRTY_ARBC_NAME,
                         ' '||L_SHAG.AGNT_ARBC_NAME L_SHAG_AGNT_ARBC_NAME,
                         ' '||L_SHAG2.AGNT_ARBC_NAME L_SHAG2_AGNT_ARBC_NAME,
                         ' '||L_FP.PORT_ENG_NAME L_FP_PORT_ENG_NAME,
                         ' '||L_BO.OWNER_NAME L_BO_OWNER_NAME,
                         ' '||L_SHP.VSSL_ARBC_NAME L_SHP_VSSL_ARBC_NAME,
                         VB.BL_NBR BL_NBR,
                         VB.BL_SEQ BL_SEQ,
                         VBI.ITEM_SEQ ITEM_SEQ,
                         ' '||VBI.ITEM_GDS_DESC ITEM_GDS_DESC,
                         VBI.ITEM_MARK ITEM_MARK,
                         ' '||SGT.GDS_TYPE_DESC SGT_GDS_TYPE_DESC
                    FROM BL_OWNERS L_BO,
                         COUNTRIES L_CTRY2,
                         COUNTRIES L_CTRY,
                         SHIPS L_SHP,
                         SHPG_AGNTS L_SHAG,
                         VSSL_MFSTS VM,
                         SD_PORTS L_SDP,
                         SHPG_AGNTS L_SHAG2,
                         FORIEGN_PORTS L_FP,
                         VSSL_BLS VB,
                         SEA_GOODS_TYPES SGT,
                         VSSL_BL_ITEMS VBI
                   WHERE SGT.MARK_REQ = 1 AND
                         VBI.GDS_TYPE_CD = SGT.GDS_TYPE_CD AND
                         VBI.PORT_CD = VB.PORT_CD AND
                         VBI.MFST_TYPE = VB.MFST_TYPE AND
                         VBI.MFST_NBR = VB.MFST_NBR AND
                         VBI.MFST_DT = VB.MFST_DT AND
                         VBI.BL_SEQ = VB.BL_SEQ AND
                         VB.FRGN_PORT_CD = L_FP.PORT_CD AND
                         VB.CTRY_CD = L_FP.CTRY_CD AND
                         VB.FRGN_PORT_TYPE_CD = L_FP.PORT_TYPE_CD AND
                         VB.SHPG_AGNT_NBR = L_SHAG2.SHPG_AGNT_NBR AND
                         VB.DLVRY_PORT_CD = L_SDP.PORT_CD (+) AND
                         VB.PORT_CD = VM.PORT_CD AND
                         VB.MFST_TYPE = VM.MFST_TYPE AND
                         VB.MFST_NBR = VM.MFST_NBR AND
                         VB.MFST_DT = VM.MFST_DT AND
                         VB.PORT_CD = L_BO.PORT_CD (+) AND
                         VB.MFST_TYPE = L_BO.MFST_TYPE (+) AND
                         VB.MFST_NBR = L_BO.MFST_NBR (+) AND
                         VB.MFST_DT = L_BO.MFST_DT (+) AND
                         VB.OWNER_NBR = L_BO.OWNER_NBR (+) AND
                         L_FP.CTRY_CD = L_CTRY2.CTRY_CD AND
                         VM.SHPG_AGNT_NBR = L_SHAG.SHPG_AGNT_NBR AND
                         VM.PORT_CD = L_SHP.PORT_CD AND
                         VM.SHIP_CD = L_SHP.SHIP_CD AND
                         L_SHP.NTLY_CTRY_CD = L_CTRY.CTRY_CD AND
                         VM.PORT_CD = v_p_curr_port_cd AND
                         VM.MFST_TYPE = v_p_mfst_type AND
                         VM.MFST_NBR = v_p_mfst_nbr AND
                         TO_CHAR (VM.MFST_DT, 'MI-MM-RRRR') = TO_CHAR (v_p_mfst_dt, 'MI-MM-RRRR')
                   ORDER BY VM.MFST_DT, VB.BL_SEQ, VBI.ITEM_SEQ)
        LOOP
            -- R_1 (G_MFST_TYPE): break on the manifest
            IF v_prev_mfst IS NULL OR v_prev_mfst <> q.VM_MFST_TYPE || '|' || q.MFST_NBR || '|' || TO_CHAR (q.MFST_DT, 'YYYYMMDDHH24MISS') THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_mfst := q.VM_MFST_TYPE || '|' || q.MFST_NBR || '|' || TO_CHAR (q.MFST_DT, 'YYYYMMDDHH24MISS');
                v_prev_bl := NULL;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:1px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('نوع المانفيست :', vm_mfst_type_meanFormula (q.VM_MFST_TYPE)) || '</td><td>'
                                         || LABEL_VALUE ('رقم المانفيست :', q.MFST_NBR) || '</td><td>'
                                         || LABEL_VALUE ('السنة :', q.VM_MFST_YEAR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخها :', TO_CHAR (q.MFST_DT, 'MI-MM-RRRR')) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('اسم الباخرة :', q.L_SHP_VSSL_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('جنسية الباخرة :', q.L_CTRY_CRTY_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('رقم الرحلة :', q.VYG_NBR) || '</td><td>'
                                         || LABEL_VALUE ('الوكيل الملاحي :', q.L_SHAG_AGNT_ARBC_NAME) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('تاريخ الوصول :', TO_CHAR (q.ARRVL_DT, 'MI-MM-RRRR')) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ التفريغ :', TO_CHAR (q.VM_UNLD_DT, 'MI-MM-RRRR')) || '</td><td colspan="2">'
                                         || LABEL_VALUE ('تاريخ الأبحار :', TO_CHAR (q.VM_DPTR_DT, 'MI-MM-RRRR'))
                                         || '</td></tr></tbody></table>');
            END IF;
            -- R_2 (G_BL_SEQ2): break on the BL
            IF v_prev_bl IS NULL OR v_prev_bl <> TO_CHAR (q.BL_SEQ) THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_bl := TO_CHAR (q.BL_SEQ);
                dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                         || LABEL_VALUE ('البوليصة :', q.BL_SEQ) || '</td><td>'
                                         || LABEL_VALUE ('الرقم الأصلي:', q.BL_NBR) || '</td><td>'
                                         || LABEL_VALUE ('وكيل الشحن :', q.L_SHAG2_AGNT_ARBC_NAME) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('المالك :', q.L_BO_OWNER_NAME) || '</td><td>'
                                         || LABEL_VALUE ('بلد الشحن:', q.L_CTRY_CRTY_ARBC_NAME2) || '</td><td>'
                                         || LABEL_VALUE ('ميناء الشحن :', q.L_FP_PORT_ENG_NAME) || '</td></tr></tbody></table>');
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th style="width:10%;">مسلسل الصنف</th><th>نوع المركبة</th><th>الوصف</th><th>العلامة المميزة/الشاسيه</th></tr></thead><tbody>');
            END IF;
            -- R_CG$G_VSSL_BL_ITEMS: one vehicle
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.ITEM_SEQ) || HTML_CELL (q.SGT_GDS_TYPE_DESC, 'text-align:right;')
                                     || HTML_CELL (q.ITEM_GDS_DESC, 'text-align:right;') || HTML_CELL (q.ITEM_MARK) || '</tr>');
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
    END ARD_SPSS8130;
END SPSS8130_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8130_ARD FOR LIB_APX_USR.SPSS8130_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8130_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8130_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8130_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8130_ARD TO CUSTOMS;
