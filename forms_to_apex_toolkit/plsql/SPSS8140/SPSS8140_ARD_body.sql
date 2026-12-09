-- =============================================================================
-- Package body: SPSS8140_ARD   (matches SPSS8140_ARD_spec.sql)   Version: 001
-- Layout of SPSS8140.rdf (main section Landscape, right to left):
--   margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name (V_PORT_NAME_SEC1), التاريخ /
--            الموافق / الرقم, title P_MODULE_NAME, CF_date (الفترة), CF_title_owner (للمالك / لوكيل الشحن),
--            CF_title_shp_ag, footer رقم التقرير / تاريخه هـ / م + page
--   R_2 (G_VM_MFST_TYPE, per manifest + owner + manifest agent): نوع المانفيست, رقم المانفيست, السنة, تاريخها,
--            اسم الباخرة, جنسية الباخرة, رقم الرحلة, تاريخ الوصول, تاريخ التفريغ, تاريخ الأبحار, الوكيل الملاحي
--   R_1 (CG$G_VSSL_BLS, per BL): البوليصة, الرقم الأصلي, وكيل الشحن, المالك, بلد الشحن, ميناء الشحن
--   R_CG$G_VSSL_BL_ITEMS1: مسلسل الصنف, العدد, الوصف, العلامة المميزة/الشاسيه, الوزن, نوع التعبئه, مسلسل الحاوية, العلامة المميزة للحاويه, نوع الحاوية
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8140_ARD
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

    -- CF_MFST_TYPE_MEANFormula من الـ RDF: اسم نوع المانفيست (الـ bind :vm_mfst_type بقى parameter)
    function cf_mfst_type_meanFormula (VM_MFST_TYPE NUMBER) return VARCHAR2 is
    CH VARCHAR2(100);
    begin
      SELECT ' '||RV_MEANING INTO CH FROM CG_REF_CODES WHERE
      RV_DOMAIN='MFST_TYPES' AND RV_LOW_VALUE=cf_mfst_type_meanFormula.VM_MFST_TYPE;
      RETURN(CH);
    EXCEPTION
    	WHEN NO_DATA_FOUND THEN
    	RETURN(NULL);
    end;

    -- CF_dateFormula من الـ RDF: نص الفترة
    function CF_dateFormula (START_DT DATE, END_DT DATE) return VARCHAR2 is
    CH VARCHAR2(100);
    begin
        IF CF_dateFormula.START_DT IS NOT NULL AND CF_dateFormula.END_DT IS NOT NULL THEN
      	 CH:=CH||' خلال الفترة ' ||' من : '||
      	  TO_CHAR(CF_dateFormula.START_DT,'MI-MM-RRRR')||' إلى : '||TO_CHAR(CF_dateFormula.END_DT,'MI-MM-RRRR');
      END IF;
      	RETURN(CH);
    end;

    -- CF_1Formula من الـ RDF (العمود CF_title_owner): للمالك، وإلا لوكيل الشحن
    function CF_1Formula (P_OWNER_NAME VARCHAR2, P_SHMNT_AGNT_NAME VARCHAR2) return VARCHAR2 is
    begin
      IF CF_1Formula.P_OWNER_NAME IS NOT NULL THEN
      	RETURN('للمالك: '||CF_1Formula.P_OWNER_NAME);
      else
      	IF CF_1Formula.P_SHMNT_AGNT_NAME IS NOT NULL  THEN
      RETURN('لوكيل الشحن: '||CF_1Formula.P_SHMNT_AGNT_NAME);
     ELSE
     	RETURN(NULL);
     END IF;
      end if;
       EXCEPTION
     	WHEN OTHERS THEN
     	RETURN NULL;
    end;

    -- CF_title_shp_agFormula من الـ RDF: وكيل الشحن لما المالك كمان موجود
    function CF_title_shp_agFormula (P_OWNER_NAME VARCHAR2, P_SHMNT_AGNT_NAME VARCHAR2) return VARCHAR2 is
     begin
     IF CF_title_shp_agFormula.P_SHMNT_AGNT_NAME IS NOT NULL AND CF_title_shp_agFormula.P_OWNER_NAME IS NOT NULL THEN
      RETURN('لوكيل الشحن: '||CF_title_shp_agFormula.P_SHMNT_AGNT_NAME);
     ELSE
     	RETURN(NULL);
     END IF;
     EXCEPTION
     	WHEN OTHERS THEN
     	RETURN NULL;
     end;

    FUNCTION ARD_SPSS8140 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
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
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_start_dt             DATE := TO_DATE (P_PARAMETER2, 'YYYY-MM-MI');
        v_end_dt               DATE := TO_DATE (P_PARAMETER3, 'YYYY-MM-MI');
        v_p_mfst_type          VARCHAR2 (100) := TRIM (P_PARAMETER4);
        v_p_mfst_nbr           VARCHAR2 (100) := TRIM (P_PARAMETER5);
        v_p_mfst_dt            DATE := TO_DATE (P_PARAMETER6, 'YYYY-MM-MI');
        v_p_owner_nbr          VARCHAR2 (100) := TRIM (P_PARAMETER7);
        v_p_owner_name         VARCHAR2 (4000) := P_PARAMETER8;
        v_p_ship_agent_nbr     VARCHAR2 (100) := TRIM (P_PARAMETER9);
        v_p_shmnt_agnt_name    VARCHAR2 (4000) := P_PARAMETER10;
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER11;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER12;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_prev_mfst            VARCHAR2 (4000);  -- G_VM_MFST_TYPE اللي فات (break)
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
      <p style="text-align:center;margin:2px;"><span style="color:#0e0f50;font-size:12px;">' || APEX_ESCAPE.HTML (TRIM (CF_dateFormula (v_start_dt, v_end_dt) || ' ' || CF_1Formula (v_p_owner_name, v_p_shmnt_agnt_name) || ' ' || CF_title_shp_agFormula (v_p_owner_name, v_p_shmnt_agnt_name))) || '</span></p>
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

        -- CG$Q_VSSL_BLS من الـ RDF (الأعمدة اللي في الـ layout)، نفس الـ FROM / WHERE
        FOR q IN (SELECT VM.MFST_TYPE VM_MFST_TYPE,
                         VM.MFST_NBR MFST_NBR1,
                         VM.MFST_YEAR VM_MFST_YEAR,
                         VM.MFST_DT MFST_DT1,
                         VM.VYG_NBR VYG_NBR,
                         VM.ARRVL_DT ARRVL_DT,
                         VM.UNLD_DT UNLD_DT,
                         VM.DPTR_DT VM_DPTR_DT,
                         ' '||SHP.VSSL_ARBC_NAME VSSL_ARBC_NAME,
                         ' '||L_CTRY.CRTY_ARBC_NAME L_CTRY_CRTY_ARBC_NAME,
                         SHAG.SHPG_AGNT_NBR SHPG_AGNT_NBR,
                         ' '||SHAG.AGNT_ARBC_NAME AGNT_ARBC_NAME,
                         ' '||L_SHAG.AGNT_ARBC_NAME SHAG_AGNT_ARBC_NAME,
                         ' '||L_CTRY2.CRTY_ARBC_NAME L_CTRY2_CRTY_ARBC_NAME,
                         ' '||L_FP.PORT_ENG_NAME L_FP_PORT_ENG_NAME,
                         ' '||BO.OWNER_NAME OWNER_NAME,
                         VB.OWNER_NBR OWNER_NBR,
                         VB.PORT_CD PORT_CD1,
                         VB.MFST_TYPE MFST_TYPE1,
                         VB.MFST_NBR MFST_NBR2,
                         VB.MFST_DT MFST_DT2,
                         VB.BL_SEQ BL_SEQ1,
                         VB.BL_NBR BL_NBR
                    FROM BL_OWNERS BO,
                         SHPG_AGNTS L_SHAG,
                         COUNTRIES L_CTRY2,
                         FORIEGN_PORTS L_FP,
                         COUNTRIES L_CTRY,
                         SHIPS SHP,
                         SHPG_AGNTS SHAG,
                         VSSL_MFSTS VM,
                         VSSL_BLS VB
                   WHERE VB.PORT_CD = v_p_curr_port_cd AND
                         (   (    v_start_dt IS NOT NULL AND v_end_dt IS NOT NULL AND
                                  TO_CHAR (VB.MFST_DT, 'RRRR-MM-MI') >= TO_CHAR (v_start_dt, 'RRRR-MM-MI') AND
                                  TO_CHAR (VB.MFST_DT, 'RRRR-MM-MI') <= TO_CHAR (v_end_dt, 'RRRR-MM-MI') AND
                                  VB.MFST_TYPE = v_p_mfst_type AND
                                  (BO.OWNER_NAME LIKE '%' || v_p_owner_name || '%' OR v_p_owner_name IS NULL))
                          OR (    v_start_dt IS NULL AND v_end_dt IS NULL AND
                                  VB.MFST_TYPE = v_p_mfst_type AND
                                  VB.MFST_NBR = v_p_mfst_nbr AND
                                  TO_CHAR (VB.MFST_DT, 'MI-MM-RRRR') = TO_CHAR (v_p_mfst_dt, 'MI-MM-RRRR') AND
                                  (VB.OWNER_NBR = v_p_owner_nbr OR v_p_owner_nbr IS NULL))) AND
                         (VB.SHPG_AGNT_NBR = v_p_ship_agent_nbr OR v_p_ship_agent_nbr IS NULL) AND
                         VM.PORT_CD = VB.PORT_CD AND
                         VM.MFST_TYPE = VB.MFST_TYPE AND
                         VM.MFST_NBR = VB.MFST_NBR AND
                         VM.MFST_DT = VB.MFST_DT AND
                         VM.SHPG_AGNT_NBR = SHAG.SHPG_AGNT_NBR AND
                         VM.PORT_CD = SHP.PORT_CD AND
                         VM.SHIP_CD = SHP.SHIP_CD AND
                         SHP.NTLY_CTRY_CD = L_CTRY.CTRY_CD AND
                         VB.FRGN_PORT_CD = L_FP.PORT_CD AND
                         VB.CTRY_CD = L_FP.CTRY_CD AND
                         VB.FRGN_PORT_TYPE_CD = L_FP.PORT_TYPE_CD AND
                         L_FP.CTRY_CD = L_CTRY2.CTRY_CD AND
                         VB.SHPG_AGNT_NBR = L_SHAG.SHPG_AGNT_NBR AND
                         VB.PORT_CD = BO.PORT_CD (+) AND
                         VB.MFST_TYPE = BO.MFST_TYPE (+) AND
                         VB.MFST_NBR = BO.MFST_NBR (+) AND
                         VB.MFST_DT = BO.MFST_DT (+) AND
                         VB.OWNER_NBR = BO.OWNER_NBR (+)
                   ORDER BY VB.MFST_DT, VB.MFST_NBR, SHAG.SHPG_AGNT_NBR, VB.OWNER_NBR, VB.BL_SEQ)
        LOOP
            -- R_2 (G_VM_MFST_TYPE): break on the manifest (+ owner + manifest agent, the columns of the group)
            IF v_prev_mfst IS NULL OR v_prev_mfst <> q.VM_MFST_TYPE || '|' || q.MFST_NBR1 || '|' || TO_CHAR (q.MFST_DT1, 'YYYYMMDDHH24MISS')
                                                     || '|' || q.OWNER_NBR || '|' || q.SHPG_AGNT_NBR THEN
                v_prev_mfst := q.VM_MFST_TYPE || '|' || q.MFST_NBR1 || '|' || TO_CHAR (q.MFST_DT1, 'YYYYMMDDHH24MISS')
                               || '|' || q.OWNER_NBR || '|' || q.SHPG_AGNT_NBR;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:1px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('نوع المانفيست:', cf_mfst_type_meanFormula (q.VM_MFST_TYPE)) || '</td><td>'
                                         || LABEL_VALUE ('رقم المانفيست:', q.MFST_NBR1) || '</td><td>'
                                         || LABEL_VALUE ('السنة:', q.VM_MFST_YEAR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخها:', TO_CHAR (q.MFST_DT1, 'MI-MM-RRRR')) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('اسم الباخرة:', q.VSSL_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('جنسية الباخرة:', q.L_CTRY_CRTY_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('رقم الرحلة:', q.VYG_NBR) || '</td><td>'
                                         || LABEL_VALUE ('الوكيل الملاحي:', q.AGNT_ARBC_NAME) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('تاريخ الوصول:', TO_CHAR (q.ARRVL_DT, 'MI-MM-RRRR')) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ التفريغ:', TO_CHAR (q.UNLD_DT, 'MI-MM-RRRR')) || '</td><td colspan="2">'
                                         || LABEL_VALUE ('تاريخ الأبحار :', TO_CHAR (q.VM_DPTR_DT, 'MI-MM-RRRR'))
                                         || '</td></tr></tbody></table>');
            END IF;
            -- R_1 (CG$G_VSSL_BLS): one BL
            dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                     || LABEL_VALUE ('البوليصة:', q.BL_SEQ1) || '</td><td>'
                                     || LABEL_VALUE ('الرقم الأصلي:', q.BL_NBR) || '</td><td>'
                                     || LABEL_VALUE ('وكيل الشحن:', q.SHAG_AGNT_ARBC_NAME) || '</td></tr><tr><td>'
                                     || LABEL_VALUE ('المالك:', q.OWNER_NAME) || '</td><td>'
                                     || LABEL_VALUE ('بلد الشحن:', q.L_CTRY2_CRTY_ARBC_NAME) || '</td><td>'
                                     || LABEL_VALUE ('ميناء الشحن:', q.L_FP_PORT_ENG_NAME) || '</td></tr></tbody></table>');
            dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>مسلسل الصنف</th><th>العدد</th><th>الوصف</th><th>العلامة المميزة/الشاسيه</th><th>الوزن</th><th>نوع التعبئه</th><th>مسلسل الحاوية</th><th>العلامة المميزة للحاويه</th><th>نوع الحاوية</th></tr></thead><tbody>');
            -- CG$Q_VSSL_BL_ITEMS من الـ RDF + links الـ RDF (PORT_CD1, MFST_TYPE1, MFST_NBR2, MFST_DT2, BL_SEQ1)
            FOR i IN (SELECT VBI.ITEM_SEQ ITEM_SEQ,
                             ' '||VBI.ITEM_GDS_DESC ITEM_GDS_DESC,
                             VBI.ACTL_QTY ACTL_QTY,
                             VBI.ACTL_WGT ACTL_WGT,
                             ' '||L_PT.PKG_TYPE_DESC L_PT_PKG_TYPE_DESC,
                             VBI.ITEM_MARK ITEM_MARK,
                             VBI.CNTNR_SEQ CNTNR_SEQ,
                             VC.CNTNR_MRK CNTNR_MRK,
                             CNTT.CNTNR_TYPE CNTNR_TYPE
                        FROM CNTNR_TYPES CNTT,
                             VSSL_CNTNRS VC,
                             PKG_TYPES L_PT,
                             VSSL_BL_ITEMS VBI
                       WHERE VBI.PORT_CD = q.PORT_CD1 AND
                             VBI.MFST_TYPE = q.MFST_TYPE1 AND
                             VBI.MFST_NBR = q.MFST_NBR2 AND
                             VBI.MFST_DT = q.MFST_DT2 AND
                             VBI.BL_SEQ = q.BL_SEQ1 AND
                             VBI.PKG_TYPE_CD = L_PT.PKG_TYPE_CD AND
                             VBI.PORT_CD = VC.PORT_CD (+) AND
                             VBI.MFST_TYPE = VC.MFST_TYPE (+) AND
                             VBI.MFST_NBR = VC.MFST_NBR (+) AND
                             VBI.MFST_DT = VC.MFST_DT (+) AND
                             VBI.CNTNR_SEQ = VC.CNTNR_SEQ (+) AND
                             VC.CNTNR_TYPE_CD = CNTT.CNTNR_TYPE_CD (+) AND
                             VC.PORT_CD = v_p_curr_port_cd
                       ORDER BY VBI.ITEM_SEQ)
            LOOP
                dbms_lob.append (retVal, '<tr>' || HTML_CELL (i.ITEM_SEQ) || HTML_CELL (i.ACTL_QTY)
                                         || HTML_CELL (i.ITEM_GDS_DESC, 'text-align:right;') || HTML_CELL (i.ITEM_MARK)
                                         || HTML_CELL (i.ACTL_WGT) || HTML_CELL (i.L_PT_PKG_TYPE_DESC, 'text-align:right;')
                                         || HTML_CELL (i.CNTNR_SEQ) || HTML_CELL (i.CNTNR_MRK) || HTML_CELL (i.CNTNR_TYPE) || '</tr>');
            END LOOP;
            dbms_lob.append (retVal, '</tbody></table>');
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
    END ARD_SPSS8140;
END SPSS8140_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8140_ARD FOR LIB_APX_USR.SPSS8140_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8140_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8140_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8140_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8140_ARD TO CUSTOMS;
