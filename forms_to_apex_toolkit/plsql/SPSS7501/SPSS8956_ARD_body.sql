-- =============================================================================
-- Package body: SPSS8956_ARD   (matches SPSS8956_ARD_spec.sql)   Version: 001
-- Layout of SPSS8956.rdf (portrait, right to left):
--   margin : port name, title P_MODULE_NAME, footer رقم التقرير / تاريخه هـ / م + page
--   R_IMPORT (G_IMPORT): رقم الحاوية / نتيجة الفحص (+ ختم B_20), نوع البيان / رقمه / تاريخه, رقم البوليصة,
--            اسم المستورد (CF_IMPR), اسم المخلص, وصف البضاعة, وكيل الشحن / رقم إذن التسليم / تاريخه,
--            احتساب الأرضية (CF_ULD_STRG_DT), مجموعة المعاينة, معاين البيان / معاين الفحص بالأشعة, ملاحظات
--   R_EXPORT (G_EXPORT): same block with اسم المصدر, وكيل الشحن + اسمه, no DO / storage lines
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8956_ARD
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

    -- CF_INSP_RESULTFormula / CF_INSP_RESULT_EFormula من الـ RDF (نفس الكود)
    FUNCTION CF_INSP_RESULTFormula (INSPCT_RESULT_CD NUMBER) RETURN VARCHAR2 IS
    V_NAME  VARCHAR2(200);
    begin
      SELECT RV_MEANING
      INTO   V_NAME
      FROM   CG_REF_CODES
      WHERE  RV_DOMAIN = 'INSPCT_RESULTS'
        AND  RV_LOW_VALUE = CF_INSP_RESULTFormula.INSPCT_RESULT_CD;
      RETURN(V_NAME);
    EXCEPTION
    	WHEN OTHERS THEN
    	RETURN(NULL);
    end;

    -- CF_USER_NAMEFormula / CF_INSPTR_NAMEFormula / CF_INSPTR_NAME_EFormula من الـ RDF (نفس الكود، الـ user بيتبعت)
    FUNCTION CF_USER_NAMEFormula (PORT_CD NUMBER, USER_ID VARCHAR2) RETURN VARCHAR2 IS
    V_NAME    VARCHAR2(150);
    begin
      SELECT USR_ANAME
      INTO   V_NAME
      FROM   SC_USERS
      WHERE  SC_USERS.PORT_CD = CF_USER_NAMEFormula.PORT_CD
        AND  SC_USERS.USER_ID = CF_USER_NAMEFormula.USER_ID;
      RETURN(V_NAME);
    EXCEPTION
    	WHEN OTHERS THEN
    	  RETURN(NULL);
    end;

    -- CF_USER_NAME_EFormula من الـ RDF (من غير شرط الجمرك، متعلّق في الأصل)
    FUNCTION CF_USER_NAME_EFormula (USER_ID VARCHAR2) RETURN VARCHAR2 IS
    V_NAME    VARCHAR2(150);
    begin
      SELECT USR_ANAME
      INTO   V_NAME
      FROM   SC_USERS
      WHERE  SC_USERS.USER_ID = CF_USER_NAME_EFormula.USER_ID;
      RETURN(V_NAME);
    EXCEPTION
    	WHEN OTHERS THEN
    	  RETURN(NULL);
    end;

    -- CF_TYPE_NAMEFormula / CF_TYPE_NAME_EFormula من الـ RDF
    FUNCTION CF_TYPE_NAMEFormula (DCLTN_TYPE_CD NUMBER) RETURN VARCHAR2 IS
    V_RET  VARCHAR2(100);
    begin
      SELECT TYPE_NAME
      INTO   V_RET
      FROM   DCLTN_TYPES
      WHERE  TYPE_ID = CF_TYPE_NAMEFormula.DCLTN_TYPE_CD;
      RETURN(V_RET);
    EXCEPTION
    	WHEN OTHERS THEN
    	  RETURN(NULL);
    end;

    -- CF_ULD_DTFormula من الـ RDF (HIJDATE -> HIJDATE_DB)
    FUNCTION CF_ULD_DTFormula (UNLD_DT DATE, VYG_UNLD_DT DATE, P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2 IS
    V_RET     VARCHAR(150);
    V_RET2    VARCHAR(150);
    V_UNLD_DT     DATE;
    V_VYG_UNLD_DT DATE;
    V_START_DT    DATE;
    V_END_DT			DATE;
    V_DAYS				NUMBER;
    V_TEMP				NUMBER ;
    vErrText			VARCHAR2(200);
    BEGIN
    	IF VYG_UNLD_DT IS NULL THEN
    		V_RET:=(' تاريخ التفريغ : '||TO_CHAR(UNLD_DT,'MI-MM-RRRR'));
    	ELSE
    	  V_RET:=(' تاريخ التفريغ  /  باخرة :'|| TO_CHAR(UNLD_DT,'MI-MM-RRRR')||'  /   قطار :'|| TO_CHAR(VYG_UNLD_DT,'MI-MM-RRRR'));
    	END IF;
    ---------------------------------------------------------------------
    V_START_DT := HIJDATE_DB.Add_Hij_Days (UNLD_DT , 1 );
    V_DAYS		 :=	13;
    LOOP
    	V_END_DT := HIJDATE_DB.Add_Hij_Days (V_START_DT , V_DAYS );
    	V_TEMP   := strg.GET_VACATION_DAYS( P_CURR_PORT_CD, V_START_DT, V_END_DT ,vErrText);
    	IF NVL (V_TEMP, 0) = 0 THEN   -- NVL: a NULL from GET_VACATION_DAYS would loop forever
    			EXIT;
    	END IF;
    	V_DAYS := V_DAYS + V_TEMP;
      V_START_DT := HIJDATE_DB.Add_Hij_Days (V_END_DT , 1 );
    END LOOP;
    ---------------------------------------------------------------------
     V_UNLD_DT:=HIJDATE_DB.ADD_HIJ_DAYS(UNLD_DT,V_DAYS+1);
     IF VYG_UNLD_DT IS NULL THEN
     	V_RET2:=(' تاريخ احتساب الأرضية : '||TO_CHAR(V_UNLD_DT,'MI-MM-RRRR'));
     ELSE
      V_VYG_UNLD_DT:=HIJDATE_DB.ADD_HIJ_DAYS(VYG_UNLD_DT,10);
    	V_RET2:=(' تاريخ احتساب الأرضية  /  باخرة :'|| TO_CHAR(V_UNLD_DT,'MI-MM-RRRR')||'  /   قطار :'|| TO_CHAR(V_VYG_UNLD_DT,'MI-MM-RRRR'));
     END IF;
     RETURN(V_RET||' - '||V_RET2);
    END;

    -- CF_IMPRFormula من الـ RDF
    FUNCTION CF_IMPRFormula (DEC_IMPR_NAME VARCHAR2, DO_IMPR_NAME VARCHAR2, OWNER_NAME VARCHAR2,
                             OWNER_ENG_NAME VARCHAR2) RETURN VARCHAR2 IS
    begin
      IF DEC_IMPR_NAME IS NOT NULL THEN
    		  RETURN(DEC_IMPR_NAME);
      ELSIF DO_IMPR_NAME IS NOT NULL THEN
    		  RETURN(DO_IMPR_NAME);
    	ELSIF OWNER_NAME IS NOT NULL  AND LENGTH(LTRIM(RTRIM(OWNER_NAME)))>2  THEN
    		  RETURN(OWNER_NAME);
    ELSIF OWNER_ENG_NAME IS NOT NULL THEN
    		  RETURN(OWNER_ENG_NAME);
    ELSE
    	RETURN(' ');
    END IF;
    end;

    -- ختم نتيجة الفحص بدل صور الـ RDF (spec D1): أخضر لما الـ format trigger بتاع B_20 / B_24، أحمر لـ B_21 / B_23
    FUNCTION RESULT_STAMP (P_TEXT VARCHAR2, P_SUSPECTED BOOLEAN) RETURN VARCHAR2 IS
        v_color VARCHAR2(10) := CASE WHEN P_SUSPECTED THEN '#b00020' ELSE '#1b7f3b' END;
    BEGIN
        RETURN '<span style="display:inline-block;border:3px double ' || v_color || ';color:' || v_color
               || ';border-radius:50%;padding:14px 10px;font-weight:bold;font-size:13px;">'
               || APEX_ESCAPE.HTML (NVL (P_TEXT, ' ')) || '</span>';
    END RESULT_STAMP;

    FUNCTION ARD_SPSS8956 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER7   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER8   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER9   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER10  IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER11  IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB
    IS
        retVal                 CLOB;
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_p_dcltn_isn          VARCHAR2 (100) := TRIM (P_PARAMETER2);
        v_p_cntnr_mrk          VARCHAR2 (100) := TRIM (P_PARAMETER3);
        v_p_mfst_type          VARCHAR2 (100) := TRIM (P_PARAMETER4);
        v_p_mfst_nbr           VARCHAR2 (100) := TRIM (P_PARAMETER5);
        v_p_mfst_dt            DATE := TO_DATE (TRIM (P_PARAMETER6), 'YYYY-MM-MI');
        v_p_cntnr_seq          VARCHAR2 (100) := TRIM (P_PARAMETER7);
        v_p_mfst_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER8);
        v_p_dcltn_mode         VARCHAR2 (100) := TRIM (P_PARAMETER9);
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER10;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER11;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1_SEC1
        v_result               VARCHAR2 (200);   -- CF_INSP_RESULT / CF_INSP_RESULT_E
    BEGIN
        DBMS_LOB.createtemporary (retVal, TRUE);

        v_p_curr_port_cd := v_p_mfst_port_cd;   -- BeforeReport: :P_CURR_PORT_CD := :P_MFST_PORT_CD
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
.permit{ width:100%; margin:4px 0; }
.permit td{ font-size:13px; padding:5px 6px; vertical-align:top; }
.permit td.lbl{ color:#0e0f50; width:22%; }
.permit td.val{ color:#000000; }
.letter{ font-size:14px; line-height:2.2; margin:18px 0 6px 0; }
.sign td{ font-size:13px; padding:10px 6px; color:#0e0f50; }
.insp{ width:100%; margin:6px 0 18px 0; border:1px solid #0e0f50; }
.insp td{ font-size:13px; padding:6px; vertical-align:top; }
@page {
   background: white;
   margin-top: 20px;
   margin-bottom: 40px;
   margin-left: 30px;
   margin-right: 30px;
   size: A4 portrait;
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

        -- Q_IMPORT من الـ RDF (R_IMPORT)
        FOR q IN (SELECT DISTINCT D.PORT_CD, D.DCLTN_NBR, D.DCLTN_DT, D.DCLTN_TYPE_CD, D.IMPR_NBR, IMP.ARBC_IMPR_NAME,
                         VC.CNTNR_MRK, VI.INSPCT_RESULT_CD, VI.INSPCT_RMRKS, VI.USER_ID, D.INSPTR_ID, VB.BL_NBR,
                         DG.GRP_NAME, ' ' || VBI.ITEM_GDS_DESC ITEM_GDS_DESC, BRKR_NAME, TRN_LTR.VYG_UNLD_DT,
                         VB.BL_UNLD_DT UNLD_DT, SDO.SHPG_AGNT_NBR, SDO.DO_NBR, SDO.DO_ISS_DT,
                         IMP.ARBC_IMPR_NAME DEC_IMPR_NAME, IMP_DO.ARBC_IMPR_NAME DO_IMPR_NAME, OWNER_NAME, OWNER_ENG_NAME
                    FROM VSSL_CNTNRS VC, VSSL_CNTNR_INSPCTS VI, VSSL_BLS VB, BL_OWNERS BOWN, VSSL_BL_ITEMS VBI,
                         SEA_DLVY_ITEMS SDI, SEA_DLVY_ORDERS SDO, DECLARATIONS D, IMPORTERS IMP, DCLTN_GRPS DG,
                         BRKR_MSTR BM, SHPMTS_TRNFR_LETRS TRN_LTR, SHPMTS_TRNFR_MFSTS TRN_MFST, IMPORTERS IMP_DO
                   WHERE VI.INSPCT_ACTN_CD IN (1) AND
                         VI.AUTO_SELECT_FLAG IS NULL AND
                         VI.INSPCT_ACTN_SEQ = (SELECT MAX (VI2.INSPCT_ACTN_SEQ) FROM VSSL_CNTNR_INSPCTS VI2
                                                WHERE VI2.PORT_CD = VI.PORT_CD AND VI2.MFST_TYPE = VI.MFST_TYPE AND
                                                      VI2.MFST_NBR = VI.MFST_NBR AND VI2.MFST_DT = VI.MFST_DT AND
                                                      VI2.CNTNR_SEQ = VI.CNTNR_SEQ AND VI2.INSPCT_ACTN_CD IN (1) AND
                                                      VI2.AUTO_SELECT_FLAG IS NULL) AND
                         VC.PORT_CD = v_p_mfst_port_cd AND VC.MFST_TYPE = v_p_mfst_type AND VC.MFST_NBR = v_p_mfst_nbr AND
                         VC.MFST_DT = v_p_mfst_dt AND VC.CNTNR_SEQ = v_p_cntnr_seq AND
                         VI.PORT_CD = VC.PORT_CD AND VI.MFST_TYPE = VC.MFST_TYPE AND VI.MFST_NBR = VC.MFST_NBR AND
                         VI.MFST_DT = VC.MFST_DT AND VI.CNTNR_SEQ = VC.CNTNR_SEQ AND
                         VBI.PORT_CD = VC.PORT_CD AND VBI.MFST_TYPE = VC.MFST_TYPE AND VBI.MFST_NBR = VC.MFST_NBR AND
                         VBI.MFST_DT = VC.MFST_DT AND VBI.CNTNR_SEQ = VC.CNTNR_SEQ AND
                         VBI.PORT_CD = VB.PORT_CD AND VBI.MFST_TYPE = VB.MFST_TYPE AND VBI.MFST_NBR = VB.MFST_NBR AND
                         VBI.MFST_DT = VB.MFST_DT AND VBI.BL_SEQ = VB.BL_SEQ AND
                         VB.PORT_CD = BOWN.PORT_CD AND VB.MFST_TYPE = BOWN.MFST_TYPE AND VB.MFST_NBR = BOWN.MFST_NBR AND
                         VB.MFST_DT = BOWN.MFST_DT AND VB.OWNER_NBR = BOWN.OWNER_NBR AND
                         VBI.PORT_CD = SDI.MFST_PORT_CD (+) AND VBI.MFST_TYPE = SDI.MFST_TYPE (+) AND
                         VBI.MFST_DT = SDI.MFST_DT (+) AND VBI.MFST_NBR = SDI.MFST_NBR (+) AND
                         VBI.BL_SEQ = SDI.BL_SEQ (+) AND VBI.ITEM_SEQ = SDI.ITEM_SEQ (+) AND
                         SDI.PORT_CD = SDO.PORT_CD (+) AND SDI.SHPG_AGNT_NBR = SDO.SHPG_AGNT_NBR (+) AND
                         SDI.DO_NBR = SDO.DO_NBR (+) AND SDI.DO_ISS_DT = SDO.DO_ISS_DT (+) AND
                         SDO.PORT_CD = D.PORT_CD (+) AND SDO.DCLTN_ISN = D.DCLTN_ISN (+) AND
                         SDO.PORT_CD = IMP_DO.PORT_CD (+) AND SDO.IMPR_NBR = IMP_DO.IMPR_NBR (+) AND
                         (D.PORT_CD = v_p_curr_port_cd OR D.PORT_CD IS NULL) AND
                         (D.DCLTN_ISN = v_p_dcltn_isn OR D.DCLTN_ISN IS NULL OR v_p_dcltn_isn IS NULL) AND
                         D.PORT_CD = IMP.PORT_CD (+) AND D.IMPR_NBR = IMP.IMPR_NBR (+) AND
                         DG.PORT_CD (+) = D.PORT_CD AND DG.GRP_ID (+) = D.GROUP_ID AND
                         TRN_MFST.SRCE_PORT_CD (+) = SDO.MFST_PORT_CD AND TRN_MFST.VYG_MFST_NBR (+) = SDO.VYG_MFST_NBR AND
                         TRN_MFST.VYG_MFST_DT (+) = SDO.VYG_MFST_DT AND
                         TRN_LTR.SRCE_PORT_CD (+) = TRN_MFST.SRCE_PORT_CD AND TRN_LTR.VYG_NBR (+) = TRN_MFST.VYG_NBR AND
                         TRN_LTR.VYG_DT (+) = TRN_MFST.VYG_DT AND
                         BM.LIC_TYPE (+) = D.LIC_TYPE AND BM.LIC_NBR (+) = D.LIC_NBR AND
                         (v_p_dcltn_mode IS NULL OR v_p_dcltn_mode <> '2'))
        LOOP
            v_result := CF_INSP_RESULTFormula (q.INSPCT_RESULT_CD);
            dbms_lob.append (retVal, '<table class="insp" dir="rtl"><tbody><tr><td style="width:40%;">'
                                     || LABEL_VALUE ('رقــــــم الحـــــاوية :', q.CNTNR_MRK) || '</td><td>'
                                     || LABEL_VALUE ('نتيجـــــة الـــــفحص :', v_result) || '</td><td rowspan="3" style="width:20%;text-align:center;">'
                                     || CASE WHEN q.INSPCT_RESULT_CD NOT IN (2, 4) THEN RESULT_STAMP (v_result, FALSE) END   -- B_20
                                     || '</td></tr><tr><td>'
                                     || LABEL_VALUE ('نـــــــــــوع البيــــــــان :', CF_TYPE_NAMEFormula (q.DCLTN_TYPE_CD)) || '</td><td>'
                                     || LABEL_VALUE ('رقمه :', q.DCLTN_NBR) || '&nbsp;&nbsp;'
                                     || LABEL_VALUE ('تاريخه :', TO_CHAR (q.DCLTN_DT, 'MI-MM-RRRR')) || '</td></tr><tr><td colspan="2">'
                                     || LABEL_VALUE ('رقـم البوليصة :', q.BL_NBR) || '</td></tr><tr><td colspan="3">'
                                     || LABEL_VALUE ('اســـــم المســـــــــتورد :', CF_IMPRFormula (q.DEC_IMPR_NAME, q.DO_IMPR_NAME, q.OWNER_NAME, q.OWNER_ENG_NAME)) || '</td></tr><tr><td colspan="3">'
                                     || LABEL_VALUE ('اســــــــم المخــــــــلص :', q.BRKR_NAME) || '</td></tr><tr><td colspan="3">'
                                     || LABEL_VALUE ('وصــــف البضـــــاعة :', q.ITEM_GDS_DESC) || '</td></tr><tr><td>'
                                     || LABEL_VALUE ('وكيـــــــل الشحــــــــن :', q.SHPG_AGNT_NBR) || '</td><td colspan="2">'
                                     || LABEL_VALUE ('رقم إذن التسليم :', q.DO_NBR) || '&nbsp;&nbsp;'
                                     || LABEL_VALUE ('تاريخه :', TO_CHAR (q.DO_ISS_DT, 'MI-MM-RRRR')) || '</td></tr><tr><td colspan="3">'
                                     || LABEL_VALUE ('احتســـــــاب الأرضية :', CF_ULD_DTFormula (q.UNLD_DT, q.VYG_UNLD_DT, v_p_curr_port_cd)) || '</td></tr><tr><td colspan="3">'
                                     || LABEL_VALUE ('مجمـــوعـــة المعاينـــة :', q.GRP_NAME) || '</td></tr><tr><td>'
                                     || LABEL_VALUE ('معاين البيان الجمركي :', CF_USER_NAMEFormula (q.PORT_CD, q.INSPTR_ID)) || '</td><td colspan="2">'
                                     || LABEL_VALUE ('معاين الفحص بالأشعة :', CF_USER_NAMEFormula (q.PORT_CD, q.USER_ID)) || '</td></tr><tr><td colspan="3">'
                                     || LABEL_VALUE ('مـــــــــلاحــظــــــــات :', q.INSPCT_RMRKS) || '</td></tr></tbody></table>');
        END LOOP;
        -- Q_EXPORT من الـ RDF (R_EXPORT)
        FOR q IN (SELECT DISTINCT D.PORT_CD, D.DCLTN_NBR, D.DCLTN_DT, D.DCLTN_TYPE_CD, D.IMPR_NBR, IMP.ARBC_IMPR_NAME,
                         VC.CNTNR_MRK, VI.INSPCT_RESULT_CD, VI.INSPCT_RMRKS, VI.USER_ID, D.INSPTR_ID, VB.BL_NBR,
                         DG.GRP_NAME, ' ' || VBI.ITEM_GDS_DESC ITEM_GDS_DESC, BRKR_NAME, VB.BL_UNLD_DT UNLD_DT,
                         VC.SHPG_AGNT_NBR, SAS.AGNT_ARBC_NAME
                    FROM VSSL_CNTNRS VC, VSSL_CNTNR_INSPCTS VI, VSSL_BLS VB, VSSL_BL_ITEMS VBI, DECLARATIONS D,
                         IMPORTERS IMP, DCLTN_GRPS DG, BRKR_MSTR BM, SHPG_AGNTS SAS
                   WHERE VB.PORT_CD = VBI.PORT_CD AND VB.MFST_TYPE = VBI.MFST_TYPE AND VB.MFST_NBR = VBI.MFST_NBR AND
                         VB.MFST_DT = VBI.MFST_DT AND VB.BL_SEQ = VBI.BL_SEQ AND
                         SAS.SHPG_AGNT_NBR = VC.SHPG_AGNT_NBR AND
                         VI.INSPCT_ACTN_CD IN (1) AND
                         VI.AUTO_SELECT_FLAG IS NULL AND
                         VI.INSPCT_ACTN_SEQ = (SELECT MAX (VI2.INSPCT_ACTN_SEQ) FROM VSSL_CNTNR_INSPCTS VI2
                                                WHERE VI2.PORT_CD = VI.PORT_CD AND VI2.MFST_TYPE = VI.MFST_TYPE AND
                                                      VI2.MFST_NBR = VI.MFST_NBR AND VI2.MFST_DT = VI.MFST_DT AND
                                                      VI2.CNTNR_SEQ = VI.CNTNR_SEQ AND VI2.INSPCT_ACTN_CD IN (1) AND
                                                      VI2.AUTO_SELECT_FLAG IS NULL) AND
                         VC.PORT_CD = v_p_mfst_port_cd AND VC.MFST_TYPE = v_p_mfst_type AND VC.MFST_NBR = v_p_mfst_nbr AND
                         VC.MFST_DT = v_p_mfst_dt AND VC.CNTNR_SEQ = v_p_cntnr_seq AND
                         VI.PORT_CD = VC.PORT_CD AND VI.MFST_TYPE = VC.MFST_TYPE AND VI.MFST_NBR = VC.MFST_NBR AND
                         VI.MFST_DT = VC.MFST_DT AND VI.CNTNR_SEQ = VC.CNTNR_SEQ AND
                         VBI.PORT_CD = VC.PORT_CD AND VBI.MFST_TYPE = VC.MFST_TYPE AND VBI.MFST_NBR = VC.MFST_NBR AND
                         VBI.MFST_DT = VC.MFST_DT AND VBI.CNTNR_SEQ = VC.CNTNR_SEQ AND
                         VB.PORT_CD = D.PORT_CD AND VB.DCLTN_ISN = D.DCLTN_ISN AND
                         D.PORT_CD = v_p_curr_port_cd AND D.DCLTN_ISN = v_p_dcltn_isn AND
                         IMP.PORT_CD (+) = D.PORT_CD AND IMP.IMPR_NBR (+) = D.IMPR_NBR AND
                         DG.PORT_CD (+) = D.PORT_CD AND DG.GRP_ID (+) = D.GROUP_ID AND
                         BM.LIC_TYPE (+) = D.LIC_TYPE AND BM.LIC_NBR (+) = D.LIC_NBR AND
                         v_p_dcltn_mode = '2')
        LOOP
            v_result := CF_INSP_RESULTFormula (q.INSPCT_RESULT_CD);
            dbms_lob.append (retVal, '<table class="insp" dir="rtl"><tbody><tr><td style="width:40%;">'
                                     || LABEL_VALUE ('رقــــــم الحـــــاوية :', q.CNTNR_MRK) || '</td><td>'
                                     || LABEL_VALUE ('نتيجـــــة الـــــفحص :', v_result) || '</td><td rowspan="3" style="width:20%;text-align:center;">'
                                     || RESULT_STAMP (v_result, q.INSPCT_RESULT_CD IN (2, 4))   -- B_24 always, B_21 / B_23 when 2 / 4
                                     || '</td></tr><tr><td>'
                                     || LABEL_VALUE ('نـــــــــــوع البيــــــــان :', CF_TYPE_NAMEFormula (q.DCLTN_TYPE_CD)) || '</td><td>'
                                     || LABEL_VALUE ('رقمه :', q.DCLTN_NBR) || '&nbsp;&nbsp;'
                                     || LABEL_VALUE ('تاريخه :', TO_CHAR (q.DCLTN_DT, 'MI-MM-RRRR')) || '</td></tr><tr><td colspan="2">'
                                     || LABEL_VALUE ('رقـم البوليصة :', q.BL_NBR) || '</td></tr><tr><td colspan="3">'
                                     || LABEL_VALUE ('اســـــم المصدر :', q.ARBC_IMPR_NAME) || '</td></tr><tr><td colspan="3">'
                                     || LABEL_VALUE ('اســــــــم المخــــــــلص :', q.BRKR_NAME) || '</td></tr><tr><td colspan="3">'
                                     || LABEL_VALUE ('وصــــف البضـــــاعة :', q.ITEM_GDS_DESC) || '</td></tr><tr><td>'
                                     || LABEL_VALUE ('وكيـــــــل الشحــــــــن :', q.SHPG_AGNT_NBR) || '</td><td colspan="2">'
                                     || LABEL_VALUE ('أسم وكيل الشحن  :', q.AGNT_ARBC_NAME) || '</td></tr><tr><td colspan="3">'
                                     || LABEL_VALUE ('مجمـــوعـــة المعاينـــة :', q.GRP_NAME) || '</td></tr><tr><td>'
                                     || LABEL_VALUE ('معاين البيان الجمركي :', CF_USER_NAMEFormula (q.PORT_CD, q.INSPTR_ID)) || '</td><td colspan="2">'
                                     || LABEL_VALUE ('معاين الفحص بالأشعة :', CF_USER_NAME_EFormula (q.USER_ID)) || '</td></tr><tr><td colspan="3">'
                                     || LABEL_VALUE ('مـــــــــلاحــظــــــــات :', q.INSPCT_RMRKS) || '</td></tr></tbody></table>');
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
    END ARD_SPSS8956;
END SPSS8956_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8956_ARD FOR LIB_APX_USR.SPSS8956_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8956_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8956_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8956_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8956_ARD TO CUSTOMS;
