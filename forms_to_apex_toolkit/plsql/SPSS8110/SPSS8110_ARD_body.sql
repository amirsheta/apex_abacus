-- =============================================================================
-- Package body: SPSS8110_ARD   (matches SPSS8110_ARD_spec.sql)   Version: 001
-- Layout of SPSS8110.rdf (Portrait, right to left):
--   margin : title F_1 = P_MODULE_NAME, footer رقم التقرير / تاريخه هـ / م, page X of Y (no logo, no port
--            name: the RDF margin has none)
--   R_2 (G_MFST_TYPE1, per manifest): نوع المانفيست (CF_1), رقم المانفيست, السنة, تاريخ, اسم البـاخرة,
--            جنسية الباخرة, الوكيل الملاحي للباخرة
--   R_3 (CG$G_VSSL_BLS, per BL): البوليصة, الرقم الأصلي, وكيل الشحن, المالك, بلد الشحن, ميناء الشحن
--            (L_FP_PORT_CD), then R_1 (CG$G_VSSL_BL_ITEMS): مسلسل الصنف, وصف الصنف, الكمية, الوزن, نوع التعبئه,
--            علامة الشاسية, مسلسل الحاوية, علامة الحاوية, نوع لحاوية; after the items الوزن : TOT_WIGHT
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8110_ARD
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

    -- CF_1Formula من الـ RDF: اسم نوع المانفيست (الـ bind :VM_MFST_TYPE بقى parameter)
    function CF_1Formula (VM_MFST_TYPE NUMBER) return VARCHAR2 is

     V_MEANING CG_REF_CODES.RV_MEANING%TYPE;

    begin
      SELECT CG.RV_MEANING
      INTO V_MEANING
      FROM CG_REF_CODES CG
      WHERE CG.RV_DOMAIN = 'MFST_TYPES' AND
          CG.RV_LOW_VALUE = CF_1Formula.VM_MFST_TYPE;
          RETURN(V_MEANING);
    -- الـ RDF من غير exception: نوع مش موجود في CG_REF_CODES كان بيوقف التقرير؛ هنا بيطبع فاضي
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN (NULL);
    end;

    FUNCTION ARD_SPSS8110 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER7   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB
    IS
        retVal                 CLOB;
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_p_mfst_type          VARCHAR2 (100) := TRIM (P_PARAMETER2);
        v_p_mfst_nbr           VARCHAR2 (100) := TRIM (P_PARAMETER3);
        v_p_mfst_dt            DATE := TO_DATE (P_PARAMETER4, 'YYYY-MM-MI');
        v_p_bl_seq             VARCHAR2 (100) := TRIM (P_PARAMETER5);
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER6;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER7;
        v_prev_key             VARCHAR2 (4000);  -- G_MFST_TYPE1 اللي فات (break)
        v_tot_wight            NUMBER;           -- TOT_WIGHT (sum of ACTL_WGT, reset CG$G_VSSL_BLS)
    BEGIN
        DBMS_LOB.createtemporary (retVal, TRUE);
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
   size: A4 portrait;
   @bottom-center { content: "صفحة " counter(page) " من " counter(pages); direction: rtl; font-family: Somar; font-size: 10px; color: #0e0f50; }
}
</style></head>');

        -- الهامش في الـ RDF: العنوان P_MODULE_NAME بس، وتحت رقم التقرير والتاريخين ورقم الصفحة (مفيش لوجو ولا اسم جمرك)
        dbms_lob.append (retVal, '
<div class="MRD-BODYMaster" dir="rtl">
<div class="MRD-Header"><table border="0" cellpadding="1" cellspacing="1" style="width:100%;"><tbody><tr><td></td></tr></tbody></table></div>
<div class="MRD-Body">
<table class="main-table" style="width: 100%;">
<thead>
  <tr>
    <td><div class="ARDHeader">
      <p style="text-align:center;margin:60px 2px 20px 2px;"><span style="color:#0e0f50;font-size:16px;font-weight:bold;">' || APEX_ESCAPE.HTML (v_p_module_name) || '</span></p>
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

        -- CG$Q_VSSL_BLS من الـ RDF (الأعمدة اللي في الـ layout + مفاتيح الـ links)، نفس الـ FROM / WHERE / ORDER BY
        FOR q IN (SELECT VB.MFST_NBR MFST_NBR2,
                         VM.MFST_YEAR VM_MFST_YEAR,
                         VB.MFST_DT MFST_DT2,
                         SHP.VSSL_ARBC_NAME VSSL_ARBC_NAME,
                         L_CTRY.CRTY_ARBC_NAME L_CTRY_CRTY_ARBC_NAME,
                         SHAG.AGNT_ARBC_NAME AGNT_ARBC_NAME,
                         VB.BL_SEQ BL_SEQ1,
                         VB.BL_NBR BL_NBR,
                         L_CTRY2.CRTY_ARBC_NAME L_CTRY2_CRTY_ARBC_NAME,
                         L_FP.PORT_CD L_FP_PORT_CD,
                         L_SHAG.AGNT_ARBC_NAME SHAG_AGNT_ARBC_NAME,
                         BO.OWNER_NAME OWNER_NAME,
                         VM.MFST_TYPE VM_MFST_TYPE,
                         SHAG.SHPG_AGNT_NBR SHPG_AGNT_NBR,
                         VB.PORT_CD PORT_CD1,
                         VB.MFST_TYPE MFST_TYPE1
                    FROM CG_REF_CODES CG,
                         COUNTRIES L_CTRY2,
                         FORIEGN_PORTS L_FP,
                         SHPG_AGNTS L_SHAG,
                         COUNTRIES L_CTRY,
                         SHIPS SHP,
                         SHPG_AGNTS SHAG,
                         VSSL_MFSTS VM,
                         BL_OWNERS BO,
                         VSSL_BLS VB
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
                         VB.SHPG_AGNT_NBR = L_SHAG.SHPG_AGNT_NBR AND
                         VB.FRGN_PORT_CD = L_FP.PORT_CD AND
                         VB.CTRY_CD = L_FP.CTRY_CD AND
                         VB.FRGN_PORT_TYPE_CD = L_FP.PORT_TYPE_CD AND
                         L_FP.CTRY_CD = L_CTRY2.CTRY_CD AND
                         CG.RV_DOMAIN(+) = 'STRG_LOC' AND CG.RV_LOW_VALUE(+) = VB.STRG_LOC_CD AND
                         VB.PORT_CD = v_p_curr_port_cd AND
                         VM.MFST_TYPE = v_p_mfst_type AND
                         VB.MFST_NBR = v_p_mfst_nbr AND
                         VM.MFST_DT = v_p_mfst_dt AND
                         (v_p_bl_seq IS NULL OR VB.BL_SEQ = v_p_bl_seq)
                   ORDER BY MFST_NBR2, BL_SEQ1, SHPG_AGNT_NBR)
        LOOP
            -- R_2 (G_MFST_TYPE1): break on the manifest
            IF v_prev_key IS NULL OR v_prev_key <> q.MFST_TYPE1 || '|' || q.MFST_NBR2 || '|' || TO_CHAR (q.MFST_DT2, 'YYYYMMDD') THEN
                v_prev_key := q.MFST_TYPE1 || '|' || q.MFST_NBR2 || '|' || TO_CHAR (q.MFST_DT2, 'YYYYMMDD');
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:1px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('نوع المانفيست :', CF_1Formula (q.VM_MFST_TYPE)) || '</td><td>'
                                         || LABEL_VALUE ('رقم المانفيست :', q.MFST_NBR2) || '</td><td>'
                                         || LABEL_VALUE ('السنة :', q.VM_MFST_YEAR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ :', TO_CHAR (q.MFST_DT2, 'MI-MM-RRRR')) || '</td></tr><tr><td colspan="2">'
                                         || LABEL_VALUE ('اسم البـاخرة  :', q.VSSL_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('جنسية الباخرة :', q.L_CTRY_CRTY_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('الوكيل الملاحي للباخرة :', q.AGNT_ARBC_NAME)
                                         || '</td></tr></tbody></table>');
            END IF;

            -- R_3 (CG$G_VSSL_BLS): one BL
            dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                     || LABEL_VALUE ('البوليصة:', q.BL_SEQ1) || '</td><td>'
                                     || LABEL_VALUE ('الرقم الأصلي :', q.BL_NBR) || '</td><td>'
                                     || LABEL_VALUE ('وكيل الشحن :', q.SHAG_AGNT_ARBC_NAME) || '</td></tr><tr><td>'
                                     || LABEL_VALUE ('المالك :', q.OWNER_NAME) || '</td><td>'
                                     || LABEL_VALUE ('بلد الشحن :', q.L_CTRY2_CRTY_ARBC_NAME) || '</td><td>'
                                     || LABEL_VALUE ('ميناء الشحن :', q.L_FP_PORT_CD) || '</td></tr></tbody></table>');
            dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr>'
                                     || '<th style="width:7%;">مسلسل الصنف</th><th style="width:20%;">وصف الصنف</th>'
                                     || '<th>الكمية</th><th>الوزن</th><th>نوع التعبئه</th><th>علامة الشاسية</th><th>مسلسل الحاوية</th><th>علامة الحاوية</th><th>نوع لحاوية</th>'
                                     || '</tr></thead><tbody>');
            v_tot_wight := NULL;
            -- R_1: CG$Q_VSSL_BL_ITEMS من الـ RDF + شروط الـ links (sqlClause where) على البوليصة الحالية
            FOR i IN (SELECT VBI.ITEM_SEQ ITEM_SEQ,
                             VBI.ITEM_GDS_DESC ITEM_GDS_DESC,
                             VBI.ACTL_QTY ACTL_QTY,
                             VBI.ACTL_WGT ACTL_WGT,
                             L_PT.PKG_TYPE_DESC L_PT_PKG_TYPE_DESC,
                             VBI.ITEM_MARK ITEM_MARK,
                             VBI.CNTNR_SEQ CNTNR_SEQ,
                             VC.CNTNR_MRK CNTNR_MRK,
                             CNTT.CNTNR_TYPE CNTNR_TYPE
                        FROM PKG_TYPES L_PT,
                             CNTNR_TYPES CNTT,
                             VSSL_CNTNRS VC,
                             VSSL_BL_ITEMS VBI
                       WHERE VBI.PORT_CD = VC.PORT_CD (+) AND
                             VBI.MFST_TYPE = VC.MFST_TYPE (+) AND
                             VBI.MFST_NBR = VC.MFST_NBR (+) AND
                             VBI.MFST_DT = VC.MFST_DT (+) AND
                             VBI.CNTNR_SEQ = VC.CNTNR_SEQ (+) AND
                             VC.CNTNR_TYPE_CD = CNTT.CNTNR_TYPE_CD (+) AND
                             VBI.PKG_TYPE_CD = L_PT.PKG_TYPE_CD AND
                             VBI.PORT_CD = q.PORT_CD1 AND
                             VBI.MFST_TYPE = q.MFST_TYPE1 AND
                             VBI.MFST_NBR = q.MFST_NBR2 AND
                             VBI.MFST_DT = q.MFST_DT2 AND
                             VBI.BL_SEQ = q.BL_SEQ1
                       ORDER BY VBI.ITEM_SEQ)
            LOOP
                dbms_lob.append (retVal, '<tr>' || HTML_CELL (i.ITEM_SEQ) || HTML_CELL (i.ITEM_GDS_DESC, 'text-align:right;')
                                         || HTML_CELL (i.ACTL_QTY) || HTML_CELL (i.ACTL_WGT) || HTML_CELL (i.L_PT_PKG_TYPE_DESC)
                                         || HTML_CELL (i.ITEM_MARK) || HTML_CELL (i.CNTNR_SEQ) || HTML_CELL (i.CNTNR_MRK)
                                         || HTML_CELL (i.CNTNR_TYPE) || '</tr>');
                IF i.ACTL_WGT IS NOT NULL THEN
                    v_tot_wight := NVL (v_tot_wight, 0) + i.ACTL_WGT;
                END IF;
            END LOOP;
            dbms_lob.append (retVal, '</tbody></table><table class="grp" dir="rtl"><tbody><tr><td>'
                                     || LABEL_VALUE ('الوزن :', v_tot_wight) || '</td></tr></tbody></table>');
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
    END ARD_SPSS8110;
END SPSS8110_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8110_ARD FOR LIB_APX_USR.SPSS8110_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8110_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8110_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8110_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8110_ARD TO CUSTOMS;
