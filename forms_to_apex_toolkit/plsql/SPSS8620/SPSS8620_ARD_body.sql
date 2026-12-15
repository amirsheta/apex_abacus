-- =============================================================================
-- Package body: SPSS8620_ARD   (matches SPSS8620_ARD_spec.sql)   Version: 001
-- Layout of SPSS8620.rdf (Landscape, right to left):
--   margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name (V_PORT_NAME_SEC1),
--            title P_MODULE_NAME, footer رقم التقرير / تاريخه هـ / م + page
--   R_CG$G_G1 (export manifest): رقم المانفيست الصادر, تاريخ مانفيست الصادر, نوع المانفيست الصادر, باخرة صادر, الرحلة صادر
--   R_1 (G_BL_NBR): رقم المانفيست, تاريخ المانفيست, تاريخ الوصول, الباخرة وارد, الرحلة وارد, تاريخ التفريغ,
--                   رقم البوليصة, مسلسل البوليصة, مالك البوليصة
--   R_CG$G_G3 (item): مسلسل, وصف الصنف, رقم الحاوية, العلامة /الشاسيه, تاريخ التصريح, رقم التصريح, الكمية, الوزن, تاريخ الابحار
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8620_ARD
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

    FUNCTION ARD_SPSS8620 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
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
        v_p_mfst_type          VARCHAR2 (100) := TRIM (P_PARAMETER2);
        v_p_mfst_nbr           VARCHAR2 (100) := TRIM (P_PARAMETER3);
        v_p_mfst_dt            DATE := TO_DATE (P_PARAMETER4, 'YYYY-MM-MI');
        v_start_dt             DATE := TO_DATE (P_PARAMETER5, 'YYYY-MM-MI');
        v_end_dt               DATE := TO_DATE (P_PARAMETER6, 'YYYY-MM-MI');
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER7;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER8;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_prev_mfst            VARCHAR2 (4000);  -- CG$G_G1 اللي فات (break)
        v_prev_bl              VARCHAR2 (4000);  -- G_BL_NBR اللي فات (break)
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

        -- CG$Q_TRNSHPMT_ITEMS من الـ RDF، نفس الـ FROM / WHERE، &P_ADD_WHERE = binds
        FOR q IN (SELECT TRI.MFST_NBR MFST_NBR,
                         TRI.MFST_DT MFST_DT,
                         VM.ARRVL_DT ARRVL_DT,
                         ' '||L_SHP2.VSSL_ARBC_NAME L_SHP_VSSL_ARBC_NAME2,
                         VM.VYG_NBR VYG_NBR,
                         VM.UNLD_DT VM_UNLD_DT,
                         VB.BL_NBR BL_NBR,
                         TRI.BL_SEQ BL_SEQ,
                         ' '||L_BO.OWNER_NAME L_BO_OWNER_NAME,
                         TRI.PRCSD_ITEM_SEQ PRCSD_ITEM_SEQ,
                         ' '||VBI.ITEM_GDS_DESC ITEM_GDS_DESC,
                         VC.CNTNR_MRK CNTNR_MRK,
                         ' '||VBI.ITEM_MARK ITEM_MARK,
                         ' '||L_SHP.VSSL_ARBC_NAME L_SHP_VSSL_ARBC_NAME,
                         L_VM.VYG_NBR L_VM_VYG_NBR,
                         LP.MFST_DT MFST_DT2,
                         LP.MFST_NBR MFST_NBR2,
                         TRI.PERMIT_DT PERMIT_DT,
                         TRI.PERMIT_NBR PERMIT_NBR,
                         VBI.ACTL_QTY VBI_ACTL_QTY,
                         VBI.ACTL_WGT VBI_ACTL_WGT,
                         L_VM.DPTR_DT VM_DPTR_DT,
                         ' '||CG1.RV_MEANING MFST_TYPE_DESC
                    FROM SHIPS L_SHP2,
                         VSSL_MFSTS VM,
                         BL_OWNERS L_BO,
                         VSSL_BLS VB,
                         VSSL_CNTNRS VC,
                         VSSL_BL_ITEMS VBI,
                         SHIPS L_SHP,
                         VSSL_MFSTS L_VM,
                         LOAD_PERMITS LP,
                         TRANSHP_ITEMS TRI,
                         CG_REF_CODES CG1
                   WHERE LP.PORT_CD = v_p_curr_port_cd AND
                         -- &P_ADD_WHERE (PU CHECK_VAL)
                         (   (v_p_mfst_nbr IS NOT NULL AND
                              LP.MFST_TYPE = v_p_mfst_type AND
                              LP.MFST_NBR = v_p_mfst_nbr AND
                              TO_CHAR (LP.MFST_DT, 'YYYY-MM-MI') = TO_CHAR (v_p_mfst_dt, 'YYYY-MM-MI'))
                          OR (v_p_mfst_nbr IS NULL AND
                              LP.MFST_TYPE IN (2,5) AND
                              (v_start_dt IS NULL OR TO_CHAR (LP.MFST_DT, 'YYYY-MM-MI') >= TO_CHAR (v_start_dt, 'YYYY-MM-MI')) AND
                              (v_end_dt IS NULL OR TO_CHAR (LP.MFST_DT, 'YYYY-MM-MI') <= TO_CHAR (v_end_dt, 'YYYY-MM-MI')))) AND
                         TRI.PORT_CD = LP.PORT_CD AND
                         TRI.PERMIT_NBR = LP.PERMIT_NBR AND
                         TRI.PERMIT_DT = LP.PERMIT_DT AND
                         LP.PORT_CD = L_VM.PORT_CD AND
                         LP.MFST_TYPE = L_VM.MFST_TYPE AND
                         LP.MFST_NBR = L_VM.MFST_NBR AND
                         LP.MFST_DT = L_VM.MFST_DT AND
                         L_VM.PORT_CD = L_SHP.PORT_CD AND
                         L_VM.SHIP_CD = L_SHP.SHIP_CD AND
                         VBI.STRG_LOC_CD IN (3,5) AND
                         TRI.PORT_CD = VBI.PORT_CD AND
                         TRI.MFST_TYPE = VBI.MFST_TYPE AND
                         TRI.MFST_NBR = VBI.MFST_NBR AND
                         TRI.MFST_DT = VBI.MFST_DT AND
                         TRI.BL_SEQ = VBI.BL_SEQ AND
                         TRI.ITEM_SEQ = VBI.ITEM_SEQ AND
                         VBI.PORT_CD = VC.PORT_CD (+) AND
                         VBI.MFST_TYPE = VC.MFST_TYPE (+) AND
                         VBI.MFST_NBR = VC.MFST_NBR (+) AND
                         VBI.MFST_DT = VC.MFST_DT (+) AND
                         VBI.CNTNR_SEQ = VC.CNTNR_SEQ (+) AND
                         VB.STRG_LOC_CD IN (3,5) AND
                         VBI.PORT_CD = VB.PORT_CD AND
                         VBI.MFST_TYPE = VB.MFST_TYPE AND
                         VBI.MFST_NBR = VB.MFST_NBR AND
                         VBI.MFST_DT = VB.MFST_DT AND
                         VBI.BL_SEQ = VB.BL_SEQ AND
                         VB.PORT_CD = L_BO.PORT_CD (+) AND
                         VB.MFST_TYPE = L_BO.MFST_TYPE (+) AND
                         VB.MFST_NBR = L_BO.MFST_NBR (+) AND
                         VB.MFST_DT = L_BO.MFST_DT (+) AND
                         VB.OWNER_NBR = L_BO.OWNER_NBR (+) AND
                         VB.PORT_CD = VM.PORT_CD AND
                         VB.MFST_TYPE = VM.MFST_TYPE AND
                         VB.MFST_NBR = VM.MFST_NBR AND
                         VB.MFST_DT = VM.MFST_DT AND
                         VM.PORT_CD = L_SHP2.PORT_CD AND
                         VM.SHIP_CD = L_SHP2.SHIP_CD AND
                         CG1.RV_DOMAIN = 'MFST_TYPES' AND CG1.RV_LOW_VALUE = LP.MFST_TYPE
                   ORDER BY LP.MFST_DT, LP.MFST_NBR, TRI.MFST_DT, TRI.MFST_NBR, TRI.BL_SEQ, TRI.PRCSD_ITEM_SEQ, TRI.ITEM_SEQ)
        LOOP
            -- R_CG$G_G1: break on the export manifest
            IF v_prev_mfst IS NULL OR v_prev_mfst <> q.MFST_NBR2 || '|' || TO_CHAR (q.MFST_DT2, 'YYYY-MM-MI') THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_mfst := q.MFST_NBR2 || '|' || TO_CHAR (q.MFST_DT2, 'YYYY-MM-MI');
                v_prev_bl := NULL;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:1px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('رقم المانفيست الصادر :', q.MFST_NBR2) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ مانفيست الصادر :', TO_CHAR (q.MFST_DT2, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('نوع المانفيست الصادر :', q.MFST_TYPE_DESC) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('باخرة صادر :', q.L_SHP_VSSL_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('الرحلة صادر :', q.L_VM_VYG_NBR) || '</td><td>'
                                         || '</td></tr></tbody></table>');
            END IF;
            -- R_1 (G_BL_NBR): break on the incoming manifest + BL
            IF v_prev_bl IS NULL OR v_prev_bl <> q.MFST_NBR || '|' || TO_CHAR (q.MFST_DT, 'YYYY-MM-MI') || '|' || q.BL_SEQ THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_bl := q.MFST_NBR || '|' || TO_CHAR (q.MFST_DT, 'YYYY-MM-MI') || '|' || q.BL_SEQ;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                         || LABEL_VALUE ('رقــم المانفيست :', q.MFST_NBR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ المانفيست :', TO_CHAR (q.MFST_DT, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ الوصول :', TO_CHAR (q.ARRVL_DT, 'MI-MM-YYYY')) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('الباخرة وارد :', q.L_SHP_VSSL_ARBC_NAME2) || '</td><td>'
                                         || LABEL_VALUE ('الرحلة وارد :', q.VYG_NBR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ التفريغ :', TO_CHAR (q.VM_UNLD_DT, 'MI-MM-YYYY')) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('رقــم البوليصة :', q.BL_NBR) || '</td><td>'
                                         || LABEL_VALUE ('مسلسل البوليصة :', q.BL_SEQ) || '</td><td>'
                                         || LABEL_VALUE ('مالك البوليصة :', q.L_BO_OWNER_NAME)
                                         || '</td></tr></tbody></table>');
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>مسلسل</th><th>وصف الصنف</th><th>رقم الحاوية</th><th>العلامة /الشاسيه</th><th>تاريخ التصريح</th><th>رقم التصريح</th><th>الكمية</th><th>الوزن</th><th>تاريخ الابحار</th></tr></thead><tbody>');
            END IF;
            -- R_CG$G_G3: one transshipped item row
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.PRCSD_ITEM_SEQ) || HTML_CELL (q.ITEM_GDS_DESC, 'text-align:right;')
                                     || HTML_CELL (q.CNTNR_MRK) || HTML_CELL (q.ITEM_MARK, 'text-align:right;')
                                     || HTML_CELL (TO_CHAR (q.PERMIT_DT, 'MI-MM-YYYY')) || HTML_CELL (q.PERMIT_NBR)
                                     || HTML_CELL (q.VBI_ACTL_QTY) || HTML_CELL (q.VBI_ACTL_WGT)
                                     || HTML_CELL (TO_CHAR (q.VM_DPTR_DT, 'MI-MM-YYYY')) || '</tr>');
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
    END ARD_SPSS8620;
END SPSS8620_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8620_ARD FOR LIB_APX_USR.SPSS8620_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8620_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8620_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8620_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8620_ARD TO CUSTOMS;
