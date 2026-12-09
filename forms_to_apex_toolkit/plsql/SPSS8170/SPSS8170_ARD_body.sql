-- =============================================================================
-- Package body: SPSS8170_ARD   (matches SPSS8170_ARD_spec.sql)   Version: 001
-- Layout of SPSS8170.rdf (right to left):
--   margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name (V_PORT_NAME_SEC1), التاريخ /
--            المرفقات / الرقم, title P_MODULE_NAME + CF_2 (بلد الشحن / ميناء الشحن / الفترة), footer رقم التقرير
--   G_PORT_CD1 (manifest): رقم المنافيست, تاريخ المنافيست, اسم الباخرة, الوكيل الملاحي, نوع المنافيست (CF_1),
--            السنة, جنسية الباخرة, اجمالي البوالص (V_BILL_COUNT), اجمالي الحاويات (V_CNTNR_COUNT)
--   G_L_VB_MFST_NBR (BL): م/البوليصة, الرقم, وكيل الشحن, المالك, ميناء الشحن
--   G_MFST_NBR (item): مسلسل الصنف, وصف الصنف, نوع التعبئة, الكمية, الوزن, العلامة المميزة / الشاسية, مسلسل الحاوية, علامـــة الحـــاوية, نوع الحاوية
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8170_ARD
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

    FUNCTION ARD_SPSS8170 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER7   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER8   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER9   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB
    IS
        retVal                 CLOB;
        -- LOV values stay text (never TO_NUMBER: a LOV may return characters - user rule 2026-12-09)
        v_p_curr_port_cd       VARCHAR2 (20) := P_PARAMETER1;
        v_p_ctry               VARCHAR2 (20) := P_PARAMETER2;
        v_p_frgn_port_cd       VARCHAR2 (20) := P_PARAMETER3;
        v_p_mfst_type          VARCHAR2 (20) := P_PARAMETER4;
        v_p_mfst_nbr           VARCHAR2 (20) := P_PARAMETER5;
        v_start_dt             DATE := TO_DATE (P_PARAMETER6, 'YYYY-MM-MI');
        v_end_dt               DATE := TO_DATE (P_PARAMETER7, 'YYYY-MM-MI');
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER8;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER9;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_ctry_name            VARCHAR2 (100);   -- CF_2
        v_frgn_name            VARCHAR2 (100);   -- CF_2
        v_bill_count           NUMBER;           -- V_BILL_COUNT
        v_cntnr_count          NUMBER;           -- V_CNTNR_COUNT
        v_prev_mfst            VARCHAR2 (4000);  -- G_PORT_CD1 اللي فات (break)
        v_prev_bl              VARCHAR2 (4000);  -- G_L_VB_MFST_NBR اللي فات (break)
    BEGIN
        DBMS_LOB.createtemporary (retVal, TRUE);

        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        -- CF_2: بلد الشحن / ميناء الشحن / الفترة تحت العنوان
        BEGIN
            SELECT CRTY_ARBC_NAME INTO v_ctry_name FROM COUNTRIES WHERE CTRY_CD = v_p_ctry;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN NULL;
        END;
        IF v_p_frgn_port_cd IS NOT NULL THEN
            BEGIN
                SELECT MAX (PORT_ENG_NAME) INTO v_frgn_name FROM FORIEGN_PORTS
                 WHERE CTRY_CD = v_p_ctry AND PORT_CD = v_p_frgn_port_cd AND PORT_TYPE_CD = 1;
            END;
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

        dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                 || LABEL_VALUE ('بلد الشحن:', ' ' || v_ctry_name)
                                 || CASE WHEN v_frgn_name IS NOT NULL THEN '</td><td>' || LABEL_VALUE ('ميناء الشحن:', ' ' || v_frgn_name) END
                                 || CASE WHEN v_start_dt IS NOT NULL AND v_end_dt IS NOT NULL
                                         THEN '</td><td>' || LABEL_VALUE ('الفترة من:', TO_CHAR (v_start_dt, 'DD-MM-YYYY'))
                                              || '</td><td>' || LABEL_VALUE ('إلى:', TO_CHAR (v_end_dt, 'DD-MM-YYYY')) END
                                 || '</td></tr></tbody></table>');
        -- Q_1 من الـ RDF (أعمدة الـ layout)، نفس الـ FROM / WHERE
        FOR q IN (SELECT VB.PORT_CD PORT_CD1,
                         VB.MFST_TYPE MFST_TYPE1,
                         (SELECT CG.RV_MEANING FROM CG_REF_CODES CG
                           WHERE CG.RV_DOMAIN = 'MFST_TYPES' AND CG.RV_LOW_VALUE = TO_CHAR (VB.MFST_TYPE)) CF_1,
                         VBI.MFST_NBR MFST_NBR,
                         VBI.MFST_DT MFST_DT,
                         VM.MFST_YEAR VM_MFST_YEAR,
                         ' '||SHP.VSSL_ARBC_NAME VSSL_ARBC_NAME,
                         ' '||L_CTRY.CRTY_ARBC_NAME L_CTRY_CRTY_ARBC_NAME,
                         ' '||SHAG.AGNT_ARBC_NAME AGNT_ARBC_NAME,
                         VB.CTRY_CD CTRY_CD,
                         VBI.BL_SEQ BL_SEQ,
                         VB.BL_NBR BL_NBR,
                         ' '||L_SHAG.AGNT_ARBC_NAME SHAG_AGNT_ARBC_NAME,
                         ' '||BO.OWNER_NAME OWNER_NAME,
                         ' '||L_FP.PORT_ENG_NAME L_FP_PORT_ENG_NAME,
                         VBI.ITEM_SEQ ITEM_SEQ,
                         VBI.ITEM_GDS_DESC ITEM_GDS_DESC,
                         L_PT.PKG_TYPE_DESC L_PT_PKG_TYPE_DESC,
                         VBI.ACTL_QTY ACTL_QTY,
                         VBI.ACTL_WGT ACTL_WGT,
                         VBI.ITEM_MARK ITEM_MARK,
                         VBI.CNTNR_SEQ CNTNR_SEQ,
                         VC.CNTNR_MRK CNTNR_MRK,
                         CNTT.CNTNR_TYPE CNTNR_TYPE
                    FROM SHPG_AGNTS L_SHAG,
                         COUNTRIES L_CTRY2,
                         FORIEGN_PORTS L_FP,
                         COUNTRIES L_CTRY,
                         SHIPS SHP,
                         SHPG_AGNTS SHAG,
                         VSSL_MFSTS VM,
                         BL_OWNERS BO,
                         VSSL_BLS VB,
                         CNTNR_TYPES CNTT,
                         VSSL_CNTNRS VC,
                         PKG_TYPES L_PT,
                         VSSL_BL_ITEMS VBI
                   WHERE VB.PORT_CD = BO.PORT_CD (+) AND
                         VB.MFST_TYPE = BO.MFST_TYPE (+) AND
                         VB.MFST_NBR = BO.MFST_NBR (+) AND
                         VB.MFST_DT = BO.MFST_DT (+) AND
                         VB.OWNER_NBR = BO.OWNER_NBR (+) AND
                         VB.PORT_CD = VM.PORT_CD AND
                         VB.MFST_TYPE = VM.MFST_TYPE AND
                         VB.MFST_NBR = VM.MFST_NBR AND
                         VB.MFST_DT = VM.MFST_DT AND
                         VM.SHPG_AGNT_NBR = SHAG.SHPG_AGNT_NBR AND
                         VM.PORT_CD = SHP.PORT_CD AND
                         VM.SHIP_CD = SHP.SHIP_CD AND
                         SHP.NTLY_CTRY_CD = L_CTRY.CTRY_CD AND
                         VB.FRGN_PORT_CD = L_FP.PORT_CD AND
                         VB.CTRY_CD = L_FP.CTRY_CD AND
                         VB.FRGN_PORT_TYPE_CD = L_FP.PORT_TYPE_CD AND
                         L_FP.CTRY_CD = L_CTRY2.CTRY_CD AND
                         VB.SHPG_AGNT_NBR = L_SHAG.SHPG_AGNT_NBR AND
                         VB.PORT_CD = VBI.PORT_CD AND
                         VB.MFST_TYPE = VBI.MFST_TYPE AND
                         VB.MFST_NBR = VBI.MFST_NBR AND
                         VB.MFST_DT = VBI.MFST_DT AND
                         VB.BL_SEQ = VBI.BL_SEQ AND
                         VBI.PKG_TYPE_CD = L_PT.PKG_TYPE_CD AND
                         VBI.PORT_CD = VC.PORT_CD (+) AND
                         VBI.MFST_TYPE = VC.MFST_TYPE (+) AND
                         VBI.MFST_NBR = VC.MFST_NBR (+) AND
                         VBI.MFST_DT = VC.MFST_DT (+) AND
                         VBI.CNTNR_SEQ = VC.CNTNR_SEQ (+) AND
                         VC.CNTNR_TYPE_CD = CNTT.CNTNR_TYPE_CD (+) AND
                         L_CTRY2.CTRY_CD = v_p_ctry AND
                         VB.FRGN_PORT_CD = NVL (v_p_frgn_port_cd, VB.FRGN_PORT_CD) AND
                         VB.MFST_NBR = NVL (v_p_mfst_nbr, VB.MFST_NBR) AND
                         VM.MFST_TYPE = NVL (v_p_mfst_type, VM.MFST_TYPE) AND
                         (TO_CHAR (VB.MFST_DT, 'YYYY-MM-MI') >= TO_CHAR (v_start_dt, 'YYYY-MM-MI') OR v_start_dt IS NULL) AND
                         (TO_CHAR (VB.MFST_DT, 'YYYY-MM-MI') <= TO_CHAR (v_end_dt, 'YYYY-MM-MI') OR v_start_dt IS NULL)
                   ORDER BY VBI.MFST_NBR, VBI.MFST_DT, VB.PORT_CD, VBI.BL_SEQ, VBI.ITEM_SEQ)
        LOOP
            -- G_PORT_CD1: break on the manifest
            IF v_prev_mfst IS NULL OR v_prev_mfst <> q.PORT_CD1 || '|' || q.MFST_NBR || '|' || TO_CHAR (q.MFST_DT, 'YYYYMMDDHH24MISS') THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_mfst := q.PORT_CD1 || '|' || q.MFST_NBR || '|' || TO_CHAR (q.MFST_DT, 'YYYYMMDDHH24MISS');
                v_prev_bl := NULL;
                -- V_BILL_COUNT / V_CNTNR_COUNT formulas (BLs / containers of the manifest from the country)
                SELECT COUNT (*) INTO v_bill_count FROM VSSL_BLS
                 WHERE PORT_CD = q.PORT_CD1 AND MFST_TYPE = q.MFST_TYPE1 AND MFST_NBR = q.MFST_NBR
                   AND MFST_DT = q.MFST_DT AND CTRY_CD = q.CTRY_CD;
                SELECT COUNT (DISTINCT VBI2.CNTNR_SEQ) INTO v_cntnr_count FROM VSSL_BLS VB2, VSSL_BL_ITEMS VBI2
                 WHERE VB2.PORT_CD = q.PORT_CD1 AND VB2.MFST_TYPE = q.MFST_TYPE1 AND VB2.MFST_NBR = q.MFST_NBR
                   AND VB2.MFST_DT = q.MFST_DT AND VB2.CTRY_CD = q.CTRY_CD
                   AND VB2.PORT_CD = VBI2.PORT_CD AND VB2.MFST_TYPE = VBI2.MFST_TYPE AND VB2.MFST_NBR = VBI2.MFST_NBR
                   AND VB2.MFST_DT = VBI2.MFST_DT AND VB2.BL_SEQ = VBI2.BL_SEQ AND VBI2.CNTNR_SEQ IS NOT NULL;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:1px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('رقــــم المنافيست:', q.MFST_NBR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ المنافيست:', TO_CHAR (q.MFST_DT, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('نوع المنافيست:', ' ' || q.CF_1) || '</td><td>'
                                         || LABEL_VALUE ('السنة:', q.VM_MFST_YEAR) || '</td></tr><tr><td colspan="2">'
                                         || LABEL_VALUE ('اســــم البــــــاخرة:', q.VSSL_ARBC_NAME) || '</td><td colspan="2">'
                                         || LABEL_VALUE ('جنسية البـاخرة:', q.L_CTRY_CRTY_ARBC_NAME) || '</td></tr><tr><td colspan="2">'
                                         || LABEL_VALUE ('الوكيل المــلاحي:', q.AGNT_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('اجمالي البوالص :', v_bill_count) || '</td><td>'
                                         || LABEL_VALUE ('اجمالي الحاويات :', v_cntnr_count)
                                         || '</td></tr></tbody></table>');
            END IF;
            -- G_L_VB_MFST_NBR: break on the BL
            IF v_prev_bl IS NULL OR v_prev_bl <> TO_CHAR (q.BL_SEQ) THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_bl := TO_CHAR (q.BL_SEQ);
                dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                         || LABEL_VALUE ('م/البوليصة:', q.BL_SEQ) || '</td><td>'
                                         || LABEL_VALUE ('الرقم:', q.BL_NBR) || '</td><td>'
                                         || LABEL_VALUE ('ميناء الشحن:', q.L_FP_PORT_ENG_NAME) || '</td></tr><tr><td colspan="2">'
                                         || LABEL_VALUE ('وكيل الشحن:', q.SHAG_AGNT_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('المالك:', q.OWNER_NAME) || '</td></tr></tbody></table>');
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>مسلسل الصنف</th><th>وصف الصنف</th><th>نوع التعبئة</th><th>الكمية</th><th>الوزن</th><th>العلامة المميزة / الشاسية</th><th>مسلسل الحاوية</th><th>علامـــة الحـــاوية</th><th>نوع الحاوية</th></tr></thead><tbody>');
            END IF;
            -- G_MFST_NBR: one item
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.ITEM_SEQ)
                                     || HTML_CELL (q.ITEM_GDS_DESC, 'text-align:right;')
                                     || HTML_CELL (q.L_PT_PKG_TYPE_DESC, 'text-align:right;')
                                     || HTML_CELL (q.ACTL_QTY) || HTML_CELL (q.ACTL_WGT)
                                     || HTML_CELL (q.ITEM_MARK, 'text-align:right;')
                                     || HTML_CELL (q.CNTNR_SEQ) || HTML_CELL (q.CNTNR_MRK)
                                     || HTML_CELL (q.CNTNR_TYPE, 'text-align:right;') || '</tr>');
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
    END ARD_SPSS8170;
END SPSS8170_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8170_ARD FOR LIB_APX_USR.SPSS8170_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8170_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8170_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8170_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8170_ARD TO CUSTOMS;
