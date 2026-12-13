-- =============================================================================
-- Package body: SPSS8416_ARD   (matches SPSS8416_ARD_spec.sql)   Version: 001
-- Layout of SPSS8416.rdf (main section landscape, right to left):
--   margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name, title P_MODULE_NAME,
--            subtitle V_TIT (من تاريخ .. الى تاريخ), footer رقم التقرير / تاريخه هـ / م + page
--   CG$G_MAS_G: رقم الحاوية, المالك, مانفيست الباخرة, تاريخ المانفيست, مسلسل البوليصة, رقم البوليصة, نوع البضاعة, رمز الوكيل, تاريخ التفريغ, اذن التسليم, تاريخ الأذن, رقم البيان, تاريخ البيان, حالة البيان
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8416_ARD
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

    FUNCTION ARD_SPSS8416 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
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
        v_tit                  VARCHAR2 (200);   -- V_TIT
        v_do_port_cd           VARCHAR2 (100);   -- placeholders of CF_CG$G_DET_G
        v_do_shpg_agnt_nbr     VARCHAR2 (100);
        v_do_nbr               VARCHAR2 (100);
        v_do_iss_dt            DATE;
        v_dcltn_isn            VARCHAR2 (100);
        v_lic_nbr              VARCHAR2 (100);
        v_dcltn_status         VARCHAR2 (4000);
        v_dcltn_dt             DATE;
    BEGIN
        DBMS_LOB.createtemporary (retVal, TRUE);

        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        -- V_TIT
        IF v_start_dt IS NOT NULL THEN
            v_tit := ' من تاريخ ' || TO_CHAR (v_start_dt, 'MI-MM-YYYY') || ' الى تاريخ ' || TO_CHAR (v_end_dt, 'MI-MM-YYYY');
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
      <p style="text-align:center;margin:2px;"><span style="color:#0e0f50;font-size:12px;">' || APEX_ESCAPE.HTML (v_tit) || '</span></p>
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

        dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>رقم الحاوية</th><th>المالك</th><th>مانفيست الباخرة</th><th>تاريخ المانفيست</th><th>مسلسل البوليصة</th><th>رقم البوليصة</th><th>نوع البضاعة</th><th>رمز الوكيل</th><th>تاريخ التفريغ</th><th>اذن التسليم</th><th>تاريخ الأذن</th><th>رقم البيان</th><th>تاريخ البيان</th><th>حالة البيان</th></tr></thead><tbody>');
        -- CG$Q_DLVRD_ITEMS من الـ RDF، نفس الـ FROM / WHERE والـ UNION ALL (الـ lexicals متعلّقة في الـ RDF)
        FOR q IN (SELECT VB.MFST_NBR MFST_NBR22, VB.MFST_DT MFST_DT22, L_SHAG.SHPG_AGNT_NBR SHPG_AGNT_NBR,
                         VM.UNLD_DT VM_UNLD_DT, VB.BL_SEQ BL_SEQ22, VB.BL_NBR BL_NBR, ' '||BO.OWNER_NAME OWNER_NAME,
                         VBI.ITEM_SEQ ITEM_SEQ2, ' '||VBI.ITEM_GDS_DESC ITEM_GDS_DESC, VC.CNTNR_MRK CNTNR_MRK,
                         VBI.ITEM_MARK ITEM_MARK, VB.BL_STA_CD BL_STA_CD, SGT.MARK_REQ MARK_REQ
                    FROM BL_OWNERS BO, PKG_TYPES L_PT, SHIPS L_SHP, SHPG_AGNTS L_SHAG, VSSL_MFSTS VM, VSSL_BLS VB,
                         VSSL_CNTNRS VC, VSSL_BL_ITEMS VBI, SEA_GOODS_TYPES SGT
                   WHERE VB.PORT_CD = v_p_curr_port_cd AND
                         VB.MFST_TYPE = 1 AND
                         TO_CHAR (VB.BL_UNLD_DT, 'RRRR-MM-MI') >= TO_CHAR (v_start_dt, 'RRRR-MM-MI') AND
                         TO_CHAR (VB.BL_UNLD_DT, 'RRRR-MM-MI') <= TO_CHAR (v_end_dt, 'RRRR-MM-MI') AND
                         VB.STRG_LOC_CD NOT IN (3, 4, 5) AND
                         (VB.MFST_NBR = v_p_mfst_nbr OR v_p_mfst_nbr IS NULL) AND
                         (TO_CHAR (VB.MFST_DT, 'YYYY-MM-MI') = TO_CHAR (v_p_mfst_dt, 'YYYY-MM-MI') OR v_p_mfst_dt IS NULL) AND
                         VB.PORT_CD = VBI.PORT_CD AND VB.MFST_TYPE = VBI.MFST_TYPE AND VB.MFST_NBR = VBI.MFST_NBR AND
                         VB.MFST_DT = VBI.MFST_DT AND VB.BL_SEQ = VBI.BL_SEQ AND
                         VB.PORT_CD = VM.PORT_CD AND VB.MFST_TYPE = VM.MFST_TYPE AND VB.MFST_NBR = VM.MFST_NBR AND
                         VB.MFST_DT = VM.MFST_DT AND
                         VB.PORT_CD = BO.PORT_CD (+) AND VB.MFST_TYPE = BO.MFST_TYPE (+) AND VB.MFST_NBR = BO.MFST_NBR (+) AND
                         VB.MFST_DT = BO.MFST_DT (+) AND VB.OWNER_NBR = BO.OWNER_NBR (+) AND
                         VBI.PORT_CD = VC.PORT_CD (+) AND VBI.MFST_TYPE = VC.MFST_TYPE (+) AND VBI.MFST_NBR = VC.MFST_NBR (+) AND
                         VBI.MFST_DT = VC.MFST_DT (+) AND VBI.CNTNR_SEQ = VC.CNTNR_SEQ (+) AND
                         VBI.PKG_TYPE_CD = L_PT.PKG_TYPE_CD AND
                         VBI.GDS_TYPE_CD = SGT.GDS_TYPE_CD AND
                         VM.SHPG_AGNT_NBR = L_SHAG.SHPG_AGNT_NBR AND
                         VM.PORT_CD = L_SHP.PORT_CD AND
                         VM.SHIP_CD = L_SHP.SHIP_CD AND
                         VB.BL_STA_CD IN (0, 1, 2)
                  UNION ALL
                  SELECT VB.MFST_NBR MFST_NBR22, VB.MFST_DT MFST_DT22, L_SHAG.SHPG_AGNT_NBR SHPG_AGNT_NBR,
                         VM.UNLD_DT VM_UNLD_DT, VB.BL_SEQ BL_SEQ22, VB.BL_NBR BL_NBR, ' '||BO.OWNER_NAME OWNER_NAME,
                         VBI.ITEM_SEQ ITEM_SEQ2, ' '||VBI.ITEM_GDS_DESC ITEM_GDS_DESC, VC.CNTNR_MRK CNTNR_MRK,
                         VBI.ITEM_MARK ITEM_MARK, VB.BL_STA_CD BL_STA_CD, SGT.MARK_REQ MARK_REQ
                    FROM BL_OWNERS BO, PKG_TYPES L_PT, SHIPS L_SHP, SHPG_AGNTS L_SHAG, VSSL_MFSTS VM, VSSL_BLS VB,
                         VSSL_CNTNRS VC, VSSL_BL_ITEMS VBI, SEA_GOODS_TYPES SGT, SEA_DLVY_ITEMS, SEA_DLVY_ORDERS
                   WHERE VB.PORT_CD = v_p_curr_port_cd AND
                         VB.MFST_TYPE = 1 AND
                         TO_CHAR (VB.BL_UNLD_DT, 'RRRR-MM-MI') >= TO_CHAR (v_start_dt, 'RRRR-MM-MI') AND
                         TO_CHAR (VB.BL_UNLD_DT, 'RRRR-MM-MI') <= TO_CHAR (v_end_dt, 'RRRR-MM-MI') AND
                         VB.STRG_LOC_CD NOT IN (3, 4, 5) AND
                         (VB.MFST_NBR = v_p_mfst_nbr OR v_p_mfst_nbr IS NULL) AND
                         (TO_CHAR (VB.MFST_DT, 'YYYY-MM-MI') = TO_CHAR (v_p_mfst_dt, 'YYYY-MM-MI') OR v_p_mfst_dt IS NULL) AND
                         VB.PORT_CD = VBI.PORT_CD AND VB.MFST_TYPE = VBI.MFST_TYPE AND VB.MFST_NBR = VBI.MFST_NBR AND
                         VB.MFST_DT = VBI.MFST_DT AND VB.BL_SEQ = VBI.BL_SEQ AND
                         VB.PORT_CD = VM.PORT_CD AND VB.MFST_TYPE = VM.MFST_TYPE AND VB.MFST_NBR = VM.MFST_NBR AND
                         VB.MFST_DT = VM.MFST_DT AND
                         VB.PORT_CD = BO.PORT_CD (+) AND VB.MFST_TYPE = BO.MFST_TYPE (+) AND VB.MFST_NBR = BO.MFST_NBR (+) AND
                         VB.MFST_DT = BO.MFST_DT (+) AND VB.OWNER_NBR = BO.OWNER_NBR (+) AND
                         VBI.PORT_CD = VC.PORT_CD (+) AND VBI.MFST_TYPE = VC.MFST_TYPE (+) AND VBI.MFST_NBR = VC.MFST_NBR (+) AND
                         VBI.MFST_DT = VC.MFST_DT (+) AND VBI.CNTNR_SEQ = VC.CNTNR_SEQ (+) AND
                         VBI.PKG_TYPE_CD = L_PT.PKG_TYPE_CD AND
                         VBI.GDS_TYPE_CD = SGT.GDS_TYPE_CD AND
                         VM.SHPG_AGNT_NBR = L_SHAG.SHPG_AGNT_NBR AND
                         VM.PORT_CD = L_SHP.PORT_CD AND
                         VM.SHIP_CD = L_SHP.SHIP_CD AND
                         SEA_DLVY_ITEMS.PORT_CD = SEA_DLVY_ORDERS.PORT_CD AND
                         SEA_DLVY_ITEMS.SHPG_AGNT_NBR = SEA_DLVY_ORDERS.SHPG_AGNT_NBR AND
                         SEA_DLVY_ITEMS.DO_NBR = SEA_DLVY_ORDERS.DO_NBR AND
                         SEA_DLVY_ITEMS.DO_ISS_DT = SEA_DLVY_ORDERS.DO_ISS_DT AND
                         SEA_DLVY_ITEMS.MFST_PORT_CD = VBI.PORT_CD AND
                         SEA_DLVY_ITEMS.MFST_TYPE = VBI.MFST_TYPE AND
                         SEA_DLVY_ITEMS.MFST_NBR = VBI.MFST_NBR AND
                         SEA_DLVY_ITEMS.MFST_DT = VBI.MFST_DT AND
                         SEA_DLVY_ITEMS.BL_SEQ = VBI.BL_SEQ AND
                         SEA_DLVY_ITEMS.ITEM_SEQ = VBI.ITEM_SEQ AND
                         SEA_DLVY_ORDERS.DCLTN_ISN NOT IN (SELECT DECLARATIONS.DCLTN_ISN FROM DECLARATIONS
                                                            WHERE DCLTN_STA_CD = 9 AND PORT_CD = v_p_curr_port_cd
                                                              AND DCLTN_TYPE_CD IN (1, 2)) AND   -- as the RDF (spec D3)
                         VB.BL_STA_CD IN (4)
                   ORDER BY 4, 1, 2, 5, 8)
        LOOP
            -- CF_CG$G_DET_G: delivery order / declaration of the item (BL_STA_CD 4 only)
            v_do_port_cd := NULL; v_do_shpg_agnt_nbr := NULL; v_do_nbr := NULL; v_do_iss_dt := NULL;
            v_dcltn_isn := NULL; v_lic_nbr := NULL; v_dcltn_status := NULL; v_dcltn_dt := NULL;
            IF q.BL_STA_CD = 4 THEN
                BEGIN
                    IF v_p_sta_cd = '5' THEN
                        SELECT SDI.PORT_CD, SDI.SHPG_AGNT_NBR, SDI.DO_NBR, SDI.DO_ISS_DT
                          INTO v_do_port_cd, v_do_shpg_agnt_nbr, v_do_nbr, v_do_iss_dt
                          FROM SEA_DLVY_ITEMS SDI, SEA_DLVY_ORDERS SDO
                         WHERE SDI.MFST_PORT_CD = v_p_curr_port_cd AND SDI.MFST_TYPE = 1
                           AND SDI.MFST_NBR = q.MFST_NBR22 AND SDI.MFST_DT = q.MFST_DT22
                           AND SDI.BL_SEQ = q.BL_SEQ22 AND SDI.ITEM_SEQ = q.ITEM_SEQ2
                           AND SDI.PORT_CD = SDO.PORT_CD AND SDI.SHPG_AGNT_NBR = SDO.SHPG_AGNT_NBR
                           AND SDI.DO_NBR = SDO.DO_NBR AND SDI.DO_ISS_DT = SDO.DO_ISS_DT;
                    ELSIF v_p_sta_cd = '6' THEN
                        SELECT SDI.PORT_CD, SDI.SHPG_AGNT_NBR, SDI.DO_NBR, SDI.DO_ISS_DT, DC.DCLTN_NBR, DC.LIC_NBR, DS.DCLTN_STA_DESC, DC.DCLTN_DT
                          INTO v_do_port_cd, v_do_shpg_agnt_nbr, v_do_nbr, v_do_iss_dt, v_dcltn_isn, v_lic_nbr, v_dcltn_status, v_dcltn_dt
                          FROM SEA_DLVY_ITEMS SDI, SEA_DLVY_ORDERS SDO, DECLARATIONS DC, DCLTN_STATUS DS
                         WHERE SDI.MFST_PORT_CD = v_p_curr_port_cd AND SDI.MFST_TYPE = 1
                           AND SDI.MFST_NBR = q.MFST_NBR22 AND SDI.MFST_DT = q.MFST_DT22
                           AND SDI.BL_SEQ = q.BL_SEQ22 AND SDI.ITEM_SEQ = q.ITEM_SEQ2
                           AND SDI.PORT_CD = SDO.PORT_CD AND SDI.SHPG_AGNT_NBR = SDO.SHPG_AGNT_NBR
                           AND SDI.DO_NBR = SDO.DO_NBR AND SDI.DO_ISS_DT = SDO.DO_ISS_DT
                           AND SDO.PORT_CD = DC.PORT_CD AND SDO.DCLTN_ISN = DC.DCLTN_ISN
                           AND DC.DCLTN_TYPE_CD = DS.DCLTN_TYPE_CD AND DC.DCLTN_STA_CD = DS.DCLTN_STA_CD;
                    ELSE
                        SELECT SDI.PORT_CD, SDI.SHPG_AGNT_NBR, SDI.DO_NBR, SDI.DO_ISS_DT, DC.DCLTN_NBR, DC.LIC_NBR, DS.DCLTN_STA_DESC, DC.DCLTN_DT
                          INTO v_do_port_cd, v_do_shpg_agnt_nbr, v_do_nbr, v_do_iss_dt, v_dcltn_isn, v_lic_nbr, v_dcltn_status, v_dcltn_dt
                          FROM SEA_DLVY_ITEMS SDI, SEA_DLVY_ORDERS SDO, DECLARATIONS DC, DCLTN_STATUS DS
                         WHERE SDI.MFST_PORT_CD = v_p_curr_port_cd AND SDI.MFST_TYPE = 1
                           AND SDI.MFST_NBR = q.MFST_NBR22 AND SDI.MFST_DT = q.MFST_DT22
                           AND SDI.BL_SEQ = q.BL_SEQ22 AND SDI.ITEM_SEQ = q.ITEM_SEQ2
                           AND SDI.PORT_CD = SDO.PORT_CD AND SDI.SHPG_AGNT_NBR = SDO.SHPG_AGNT_NBR
                           AND SDI.DO_NBR = SDO.DO_NBR AND SDI.DO_ISS_DT = SDO.DO_ISS_DT
                           AND SDO.PORT_CD = DC.PORT_CD (+) AND SDO.DCLTN_ISN = DC.DCLTN_ISN (+)
                           AND DC.DCLTN_TYPE_CD = DS.DCLTN_TYPE_CD (+) AND DC.DCLTN_STA_CD = DS.DCLTN_STA_CD (+);
                    END IF;
                EXCEPTION
                    WHEN OTHERS THEN   -- RDF: WHEN OTHERS THEN return(1) - the cells stay empty
                        v_do_port_cd := NULL; v_do_shpg_agnt_nbr := NULL; v_do_nbr := NULL; v_do_iss_dt := NULL;
                        v_dcltn_isn := NULL; v_lic_nbr := NULL; v_dcltn_status := NULL; v_dcltn_dt := NULL;
                END;
            END IF;
            -- CG$G_MAS_G: one item (F_CNTNR_MRK shows ITEM_MARK when MARK_REQ = 1)
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (CASE WHEN q.MARK_REQ = 1 THEN q.ITEM_MARK ELSE q.CNTNR_MRK END)
                                     || HTML_CELL (q.OWNER_NAME, 'text-align:right;') || HTML_CELL (q.MFST_NBR22)
                                     || HTML_CELL (TO_CHAR (q.MFST_DT22, 'MI-MM-YYYY')) || HTML_CELL (q.BL_SEQ22)
                                     || HTML_CELL (q.BL_NBR) || HTML_CELL (q.ITEM_GDS_DESC, 'text-align:right;')
                                     || HTML_CELL (q.SHPG_AGNT_NBR) || HTML_CELL (TO_CHAR (q.VM_UNLD_DT, 'MI-MM-YYYY'))
                                     || HTML_CELL (v_do_nbr) || HTML_CELL (TO_CHAR (v_do_iss_dt, 'MI-MM-YYYY'))
                                     || HTML_CELL (v_dcltn_isn) || HTML_CELL (TO_CHAR (v_dcltn_dt, 'MI-MM-YYYY'))
                                     || HTML_CELL (v_dcltn_status, 'text-align:right;') || '</tr>');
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
    END ARD_SPSS8416;
END SPSS8416_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8416_ARD FOR LIB_APX_USR.SPSS8416_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8416_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8416_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8416_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8416_ARD TO CUSTOMS;
