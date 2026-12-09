-- =============================================================================
-- Package body: SPSS8196_ARD   (matches SPSS8196_ARD_spec.sql)   Version: 001
-- Layout of SPSS8196.rdf (main section Landscape, right to left):
--   margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name (V_PORT_NAME_SEC1), التاريخ /
--            الموافق / الرقم, title P_MODULE_NAME, CF_date (الفترة), CF_title_owner, CF_title_shp_ag,
--            footer رقم التقرير / تاريخه هـ / م + page
--   R_1 / R_2 (one line per endorsed BL): م, رقم المانفيست, تاريخه, الرقم الأصلي, مسلسل, الوصف, عدد الحاويات, الوزن, المالك الحالى, المالك الأول, تاريخ التجيير
--   total : عدد البوالص المجيرة للفترة: CS_1
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8196_ARD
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

    FUNCTION ARD_SPSS8196 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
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
                           P_PARAMETER12  IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER13  IN VARCHAR2 DEFAULT NULL)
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
        v_p_ownernamepart      VARCHAR2 (4000) := P_PARAMETER13;   -- not used by the RDF query (spec D3)
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_serial_no            PLS_INTEGER := 0; -- SERIAL_NO / CS_1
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

        dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>م</th><th>رقم المانفيست</th><th>تاريخه</th><th>الرقم الأصلي</th><th>مسلسل</th><th>الوصف</th><th>عدد الحاويات</th><th>الوزن</th><th>المالك الحالى</th><th>المالك الأول</th><th>تاريخ التجيير</th></tr></thead><tbody>');
        -- CG$Q_VSSL_BLS من الـ RDF، نفس الـ FROM / WHERE / ORDER BY
        FOR q IN (SELECT VB.MFST_NBR MFST_NBR2,
                         VB.MFST_DT MFST_DT2,
                         VB.BL_SEQ BL_SEQ1,
                         ' '||VB.BL_NBR||' ' BL_NBR,
                         ' '||BO.OWNER_NAME OWNER_NAME,
                         ' '||VB.BL_SHPMT_GNRL_DESC BL_SHPMT_GNRL_DESC,
                         VB.BL_CNTNRS_QTY BL_CNTNRS_QTY,
                         ' '||VB.FRIEST_OWNER_NAME FRIEST_OWNER_NAME,
                         ' '||VB.BL_TOT_KG_WGT BL_TOT_KG_WGT,
                         VB.ENDORSEMENT_DATE ENDORSEMENT_DATE
                    FROM BL_OWNERS BO,
                         VSSL_BLS VB
                   WHERE VB.PORT_CD = v_p_curr_port_cd AND
                         (   (    v_start_dt IS NOT NULL AND v_end_dt IS NOT NULL AND
                                  TO_CHAR (VB.ENDORSEMENT_DATE, 'RRRR-MM-MI') >= TO_CHAR (v_start_dt, 'RRRR-MM-MI') AND
                                  TO_CHAR (VB.ENDORSEMENT_DATE, 'RRRR-MM-MI') <= TO_CHAR (v_end_dt, 'RRRR-MM-MI') AND
                                  VB.MFST_TYPE = v_p_mfst_type AND
                                  (BO.OWNER_NAME LIKE '%' || v_p_owner_name || '%' OR v_p_owner_name IS NULL))
                          OR (    v_start_dt IS NULL AND v_end_dt IS NULL AND
                                  VB.MFST_TYPE = v_p_mfst_type AND
                                  VB.MFST_NBR = v_p_mfst_nbr AND
                                  TO_CHAR (VB.MFST_DT, 'MI-MM-RRRR') = TO_CHAR (v_p_mfst_dt, 'MI-MM-RRRR') AND
                                  (VB.OWNER_NBR = v_p_owner_nbr OR v_p_owner_nbr IS NULL))) AND
                         (VB.SHPG_AGNT_NBR = v_p_ship_agent_nbr OR v_p_ship_agent_nbr IS NULL) AND
                         VB.PORT_CD = BO.PORT_CD AND
                         VB.MFST_TYPE = BO.MFST_TYPE AND
                         VB.MFST_NBR = BO.MFST_NBR AND
                         VB.MFST_DT = BO.MFST_DT AND
                         VB.OWNER_NBR = BO.OWNER_NBR AND
                         VB.ENDORSEMENT = 1 AND
                         VB.ENDORSEMENT_DATE IS NOT NULL
                   ORDER BY VB.MFST_DT, VB.MFST_NBR, VB.BL_SEQ)
        LOOP
            v_serial_no := v_serial_no + 1;
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (v_serial_no) || HTML_CELL (q.MFST_NBR2)
                                     || HTML_CELL (TO_CHAR (q.MFST_DT2, 'MI-MM-RRRR')) || HTML_CELL (q.BL_NBR)
                                     || HTML_CELL (q.BL_SEQ1) || HTML_CELL (q.BL_SHPMT_GNRL_DESC, 'text-align:right;')
                                     || HTML_CELL (q.BL_CNTNRS_QTY) || HTML_CELL (q.BL_TOT_KG_WGT)
                                     || HTML_CELL (q.OWNER_NAME, 'text-align:right;')
                                     || HTML_CELL (q.FRIEST_OWNER_NAME, 'text-align:right;')
                                     || HTML_CELL (TO_CHAR (q.ENDORSEMENT_DATE, 'MI-MM-RRRR')) || '</tr>');
        END LOOP;
        dbms_lob.append (retVal, '</tbody></table>');
        -- B_9 / F_3 (CS_1)
        dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                 || LABEL_VALUE ('عدد البوالص المجيرة للفترة:', v_serial_no) || '</td></tr></tbody></table>');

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
    END ARD_SPSS8196;
END SPSS8196_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8196_ARD FOR LIB_APX_USR.SPSS8196_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8196_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8196_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8196_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8196_ARD TO CUSTOMS;
