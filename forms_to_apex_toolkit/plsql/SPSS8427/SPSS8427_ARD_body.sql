-- =============================================================================
-- Package body: SPSS8427_ARD   (matches SPSS8427_ARD_spec.sql)   Version: 001
-- Layout of SPSS8427.rdf (main section 13.5 in, right to left):
--   margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name, الرقم / التاريخ / المرفقات,
--            title P_MODULE_NAME, V_TIT (من تاريخ .. الى تاريخ), CF_1 (البوالص المطلوبة), CF_2 (نوع الارسالية),
--            footer رقم التقرير / تاريخه هـ / م + page
--   CG$G_DET_G (one line per item): رقم الحاوية, نوع البضاعة, عدد الطرود, الوزن, المالك, رقم البوليصة, مانفيست القطار, تاريخ المانفيست, مسلسل البوليصة, رحلة القطار, تاريخها, تاريخ التفريغ, اسم الوكيل, اذن التسليم, تاريخ الأذن, حالة البيان, رقم البيان, تاريخ البيان
--   trailer: المكرم أمين مستودع المتروكات ... / رئيس قسم المانفيست / رئيس مستودع المتروكات /
--            رئيس لجنة الجرد والتثمين / مدير عام + port name + V_PORT_MANAGER_NAME
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8427_ARD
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

    FUNCTION ARD_SPSS8427 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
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
        v_p_curr_port_cd2      VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_p_sta_cd             VARCHAR2 (100) := NVL (TRIM (P_PARAMETER2), '1');
        v_p_list_shpmt         VARCHAR2 (100) := TRIM (P_PARAMETER3);
        v_start_dt             VARCHAR2 (100) := TRIM (P_PARAMETER4);   -- 'YYYY-MM-MI' (Hijri, compared as text)
        v_end_dt               VARCHAR2 (100) := TRIM (P_PARAMETER5);
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER6);
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER7;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER8;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_tit                  VARCHAR2 (4000);  -- V_TIT + CF_1 + CF_2
        v_sta_text             VARCHAR2 (200);   -- CF_1
        v_shpmt_text           VARCHAR2 (200);   -- CF_2
        v_port_manager         VARCHAR2 (200);   -- V_PORT_MANAGER_NAME
        v_first                BOOLEAN := TRUE;
        v_stats_dcltn_isn      VARCHAR2 (100);
        v_do_nbr               VARCHAR2 (100);   -- placeholders of CF_CG$G_DET_G
        v_do_iss_dt            DATE;
        v_dcltn_isn            VARCHAR2 (100);
        v_lic_nbr              VARCHAR2 (100);
        v_dcltn_status         VARCHAR2 (4000);
        v_dcltn_dt             DATE;
        v_dcltn_nbr            VARCHAR2 (100);
    BEGIN
        DBMS_LOB.createtemporary (retVal, TRUE);

        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        -- V_TIT
        IF v_start_dt IS NOT NULL THEN
            v_tit := ' من تاريخ ' || TO_CHAR (TO_DATE (v_start_dt, 'YYYY-MM-MI'), 'MI-MM-YYYY') || ' الى تاريخ  '
                     || TO_CHAR (TO_DATE (v_end_dt, 'YYYY-MM-MI'), 'MI-MM-YYYY');
        END IF;
        -- CF_1
        v_sta_text := CASE v_p_sta_cd WHEN '1' THEN 'مفتحات' WHEN '2' THEN 'متروكات' WHEN '3' THEN 'مفتحات ومتروكات'
                                      WHEN '4' THEN 'مفتحات ليس لها إذن تسليم'
                                      WHEN '5' THEN 'مفتحات لها إذن تسليم بدون بيان'
                                      WHEN '6' THEN 'مفتحات لها بيان لم يفسح' END;
        -- CF_2 (review D4: meaning of CG_REF_CODES SHPMT_TYPE, the list of the screen)
        IF v_p_list_shpmt IS NOT NULL THEN
            BEGIN
                SELECT MAX (RV_MEANING) INTO v_shpmt_text
                  FROM CG_REF_CODES
                 WHERE RV_DOMAIN = 'SHPMT_TYPE' AND TO_CHAR (RV_LOW_VALUE) = v_p_list_shpmt;
            END;
        END IF;
        v_tit := v_tit || '  -  ' || v_sta_text || CASE WHEN v_shpmt_text IS NOT NULL THEN '  -  ' || v_shpmt_text END;
        -- V_PORT_MANAGER_NAME
        BEGIN
            SELECT VAR_VALUE INTO v_port_manager
              FROM SC_PORT_SETTING
             WHERE VAR_NAME LIKE 'PORT_MANAGER_NAME' AND SYSOBJ_ID = 999;
        EXCEPTION
            WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
                v_port_manager := NULL;
        END;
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

        -- CG$Q_DLVRD_ITEMS من الـ RDF، نفس الـ FROM / WHERE + &P_STA_CD1 / &P_ADD_WHERE كشروط على P_STA_CD
        FOR q IN (SELECT STL.VYG_NBR STL_VYG_NBR, STL.VYG_DT STL_VYG_DT, STL.VYG_UNLD_DT STL_VYG_UNLD_DT,
                         VB.MFST_NBR MFST_NBR22, VB.MFST_DT MFST_DT22, VB.BL_SEQ BL_SEQ22,
                         STI.VYG_MFST_NBR, STI.VYG_MFST_DT, VBI.ITEM_SEQ ITEM_SEQ2,
                         L_SHAG.AGNT_ARBC_NAME L_SHAG_AGNT_ARBC_NAME, VB.BL_NBR BL_NBR, BO.OWNER_NAME OWNER_NAME,
                         VBI.ITEM_GDS_DESC ITEM_GDS_DESC, VC.CNTNR_MRK CNTNR_MRK, VBI.ITEM_MARK ITEM_MARK,
                         VBI.ACTL_QTY ACTL_QTY, VBI.ACTL_WGT ACTL_WGT, VB.BL_STA_CD BL_STA_CD, SGT.MARK_REQ MARK_REQ
                    FROM SHPMTS_TRNFR_LETRS STL, SHPMTS_TRNFR_ITEMS STI, SHPMTS_TRNFR_MFSTS STM, PKG_TYPES L_PT,
                         BL_OWNERS BO, SHIPS L_SHP, SHPG_AGNTS L_SHAG, VSSL_MFSTS VM, VSSL_BLS VB, VSSL_CNTNRS VC,
                         VSSL_BL_ITEMS VBI, SEA_GOODS_TYPES SGT
                   WHERE STI.SRCE_PORT_CD = VBI.PORT_CD AND STI.MFST_TYPE = VBI.MFST_TYPE AND
                         STI.VSSL_MFST_NBR = VBI.MFST_NBR AND STI.VSSL_MFST_DT = VBI.MFST_DT AND
                         STI.BL_SEQ = VBI.BL_SEQ AND STI.BL_ITEM_SEQ = VBI.ITEM_SEQ AND
                         STI.SRCE_PORT_CD = STM.SRCE_PORT_CD AND STI.VYG_MFST_NBR = STM.VYG_MFST_NBR AND
                         STI.VYG_MFST_DT = STM.VYG_MFST_DT AND
                         STM.SRCE_PORT_CD = STL.SRCE_PORT_CD AND STM.VYG_NBR = STL.VYG_NBR AND STM.VYG_DT = STL.VYG_DT AND
                         VB.PORT_CD = VBI.PORT_CD AND VB.MFST_TYPE = VBI.MFST_TYPE AND VB.MFST_NBR = VBI.MFST_NBR AND
                         VB.MFST_DT = VBI.MFST_DT AND VB.BL_SEQ = VBI.BL_SEQ AND
                         VB.PORT_CD = VM.PORT_CD AND VB.MFST_TYPE = VM.MFST_TYPE AND VB.MFST_NBR = VM.MFST_NBR AND
                         VB.MFST_DT = VM.MFST_DT AND
                         VB.PORT_CD = BO.PORT_CD (+) AND VB.MFST_TYPE = BO.MFST_TYPE (+) AND VB.MFST_NBR = BO.MFST_NBR (+) AND
                         VB.MFST_DT = BO.MFST_DT (+) AND VB.OWNER_NBR = BO.OWNER_NBR (+) AND
                         VBI.PORT_CD = VC.PORT_CD (+) AND VBI.MFST_TYPE = VC.MFST_TYPE (+) AND VBI.MFST_NBR = VC.MFST_NBR (+) AND
                         VBI.MFST_DT = VC.MFST_DT (+) AND VBI.CNTNR_SEQ = VC.CNTNR_SEQ (+) AND
                         VBI.PKG_TYPE_CD = L_PT.PKG_TYPE_CD AND VBI.GDS_TYPE_CD = SGT.GDS_TYPE_CD AND
                         VM.SHPG_AGNT_NBR = L_SHAG.SHPG_AGNT_NBR (+) AND
                         VM.PORT_CD = L_SHP.PORT_CD AND VM.SHIP_CD = L_SHP.SHIP_CD AND
                         VB.PORT_CD = v_p_curr_port_cd2 AND   -- review D2 (RDF: condition commented, count: BETWEEN 1 AND 100)
                         (VB.SHPMT_TYPE_CD = v_p_list_shpmt OR v_p_list_shpmt IS NULL) AND
                         VB.MFST_TYPE = 1 AND
                         -- format trigger R_1 (period)
                         TO_CHAR (STL.VYG_UNLD_DT, 'RRRR-MM-MI') >= v_start_dt AND
                         TO_CHAR (STL.VYG_UNLD_DT, 'RRRR-MM-MI') <= v_end_dt AND
                         -- &P_STA_CD1
                         (   (v_p_sta_cd = '1' AND VB.BL_STA_CD IN (0, 1, 21, 24))
                          OR (v_p_sta_cd = '2' AND VB.BL_STA_CD IN (2, 22))
                          OR (v_p_sta_cd = '3' AND VB.BL_STA_CD IN (0, 1, 21, 24, 2, 22))
                          OR (v_p_sta_cd = '4' AND VB.BL_STA_CD IN (0, 1, 21))
                          OR (v_p_sta_cd IN ('5', '6') AND VB.BL_STA_CD = 24)) AND
                         -- &P_ADD_WHERE
                         (   v_p_sta_cd NOT IN ('5', '6')
                          OR (v_p_sta_cd = '5' AND EXISTS (SELECT 1 FROM SEA_DLVY_ITEMS SDI, SEA_DLVY_ORDERS SDO
                                                            WHERE SDI.MFST_PORT_CD = VB.PORT_CD AND SDI.MFST_TYPE = VB.MFST_TYPE
                                                              AND SDI.MFST_NBR = VB.MFST_NBR AND SDI.MFST_DT = VB.MFST_DT
                                                              AND SDI.BL_SEQ = VB.BL_SEQ AND SDO.PORT_CD = SDI.PORT_CD
                                                              AND SDO.SHPG_AGNT_NBR = SDI.SHPG_AGNT_NBR
                                                              AND SDO.DO_NBR = SDI.DO_NBR AND SDO.DO_ISS_DT = SDI.DO_ISS_DT
                                                              AND SDO.DCLTN_ISN IS NULL))
                          OR (v_p_sta_cd = '6' AND EXISTS (SELECT 1 FROM SEA_DLVY_ITEMS SDI, SEA_DLVY_ORDERS SDO, DECLARATIONS DC
                                                            WHERE SDI.MFST_PORT_CD = VB.PORT_CD AND SDI.MFST_TYPE = VB.MFST_TYPE
                                                              AND SDI.MFST_NBR = VB.MFST_NBR AND SDI.MFST_DT = VB.MFST_DT
                                                              AND SDI.BL_SEQ = VB.BL_SEQ AND SDO.PORT_CD = SDI.PORT_CD
                                                              AND SDO.SHPG_AGNT_NBR = SDI.SHPG_AGNT_NBR
                                                              AND SDO.DO_NBR = SDI.DO_NBR AND SDO.DO_ISS_DT = SDI.DO_ISS_DT
                                                              AND SDO.PORT_CD = DC.PORT_CD AND SDO.DCLTN_ISN = DC.DCLTN_ISN
                                                              AND DC.DCLTN_STA_CD <> 9)))
                   ORDER BY STL.VYG_UNLD_DT, VBI.ITEM_SEQ)
        LOOP
            IF v_first THEN
                v_first := FALSE;
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>رقم الحاوية</th><th>نوع البضاعة</th><th>عدد الطرود</th><th>الوزن</th><th>المالك</th><th>رقم البوليصة</th><th>مانفيست القطار</th><th>تاريخ المانفيست</th><th>مسلسل البوليصة</th><th>رحلة القطار</th><th>تاريخها</th><th>تاريخ التفريغ</th><th>اسم الوكيل</th><th>اذن التسليم</th><th>تاريخ الأذن</th><th>حالة البيان</th><th>رقم البيان</th><th>تاريخ البيان</th></tr></thead><tbody>');
            END IF;
            -- CF_CG$G_DET_G: delivery order / declaration of the item (BL_STA_CD 22 / 24)
            v_do_nbr := NULL; v_do_iss_dt := NULL; v_dcltn_isn := NULL; v_lic_nbr := NULL;
            v_dcltn_status := NULL; v_dcltn_dt := NULL; v_dcltn_nbr := NULL; v_stats_dcltn_isn := NULL;
            IF q.BL_STA_CD IN (22, 24) THEN
                BEGIN
                    IF v_p_sta_cd = '5' THEN
                        SELECT SEA_DLVY_ITEMS.DO_NBR, SEA_DLVY_ITEMS.DO_ISS_DT
                          INTO v_do_nbr, v_do_iss_dt
                          FROM SEA_DLVY_ITEMS, SEA_DLVY_ORDERS
                         WHERE SEA_DLVY_ITEMS.MFST_PORT_CD = v_p_curr_port_cd2 AND SEA_DLVY_ITEMS.MFST_TYPE = 1 AND
                               SEA_DLVY_ITEMS.MFST_NBR = q.MFST_NBR22 AND SEA_DLVY_ITEMS.MFST_DT = q.MFST_DT22 AND
                               SEA_DLVY_ITEMS.BL_SEQ = q.BL_SEQ22 AND SEA_DLVY_ITEMS.ITEM_SEQ = q.ITEM_SEQ2 AND
                               SEA_DLVY_ITEMS.PORT_CD = SEA_DLVY_ORDERS.PORT_CD AND
                               SEA_DLVY_ITEMS.SHPG_AGNT_NBR = SEA_DLVY_ORDERS.SHPG_AGNT_NBR AND
                               SEA_DLVY_ITEMS.DO_NBR = SEA_DLVY_ORDERS.DO_NBR AND
                               SEA_DLVY_ITEMS.DO_ISS_DT = SEA_DLVY_ORDERS.DO_ISS_DT;
                    ELSIF v_p_sta_cd = '6' THEN
                        SELECT SEA_DLVY_ITEMS.DO_NBR, SEA_DLVY_ITEMS.DO_ISS_DT, DECLARATIONS.DCLTN_ISN, LIC_NBR, DCLTN_STA_DESC, DECLARATIONS.DCLTN_DT, DECLARATIONS.DCLTN_NBR
                          INTO v_do_nbr, v_do_iss_dt, v_dcltn_isn, v_lic_nbr, v_dcltn_status, v_dcltn_dt, v_dcltn_nbr
                          FROM SEA_DLVY_ITEMS, SEA_DLVY_ORDERS, DECLARATIONS, DCLTN_STATUS
                         WHERE SEA_DLVY_ITEMS.MFST_PORT_CD = v_p_curr_port_cd2 AND SEA_DLVY_ITEMS.MFST_TYPE = 1 AND
                               SEA_DLVY_ITEMS.MFST_NBR = q.MFST_NBR22 AND SEA_DLVY_ITEMS.MFST_DT = q.MFST_DT22 AND
                               SEA_DLVY_ITEMS.BL_SEQ = q.BL_SEQ22 AND SEA_DLVY_ITEMS.ITEM_SEQ = q.ITEM_SEQ2 AND
                               SEA_DLVY_ITEMS.PORT_CD = SEA_DLVY_ORDERS.PORT_CD AND
                               SEA_DLVY_ITEMS.SHPG_AGNT_NBR = SEA_DLVY_ORDERS.SHPG_AGNT_NBR AND
                               SEA_DLVY_ITEMS.DO_NBR = SEA_DLVY_ORDERS.DO_NBR AND
                               SEA_DLVY_ITEMS.DO_ISS_DT = SEA_DLVY_ORDERS.DO_ISS_DT AND
                               SEA_DLVY_ORDERS.PORT_CD = DECLARATIONS.PORT_CD AND SEA_DLVY_ORDERS.DCLTN_ISN = DECLARATIONS.DCLTN_ISN AND
                               DECLARATIONS.DCLTN_TYPE_CD = DCLTN_STATUS.DCLTN_TYPE_CD AND DECLARATIONS.DCLTN_STA_CD = DCLTN_STATUS.DCLTN_STA_CD;
                    ELSE
                        SELECT SEA_DLVY_ORDERS.STATS_DCLTN_ISN, SEA_DLVY_ITEMS.DO_NBR, SEA_DLVY_ITEMS.DO_ISS_DT, DECLARATIONS.DCLTN_ISN, LIC_NBR, DCLTN_STA_DESC, DECLARATIONS.DCLTN_DT, DECLARATIONS.DCLTN_NBR
                          INTO v_stats_dcltn_isn, v_do_nbr, v_do_iss_dt, v_dcltn_isn, v_lic_nbr, v_dcltn_status, v_dcltn_dt, v_dcltn_nbr
                          FROM SEA_DLVY_ITEMS, SEA_DLVY_ORDERS, DECLARATIONS, DCLTN_STATUS
                         WHERE SEA_DLVY_ITEMS.MFST_PORT_CD = v_p_curr_port_cd2 AND SEA_DLVY_ITEMS.MFST_TYPE = 1 AND
                               SEA_DLVY_ITEMS.MFST_NBR = q.MFST_NBR22 AND SEA_DLVY_ITEMS.MFST_DT = q.MFST_DT22 AND
                               SEA_DLVY_ITEMS.BL_SEQ = q.BL_SEQ22 AND SEA_DLVY_ITEMS.ITEM_SEQ = q.ITEM_SEQ2 AND
                               SEA_DLVY_ITEMS.PORT_CD = SEA_DLVY_ORDERS.PORT_CD AND
                               SEA_DLVY_ITEMS.SHPG_AGNT_NBR = SEA_DLVY_ORDERS.SHPG_AGNT_NBR AND
                               SEA_DLVY_ITEMS.DO_NBR = SEA_DLVY_ORDERS.DO_NBR AND
                               SEA_DLVY_ITEMS.DO_ISS_DT = SEA_DLVY_ORDERS.DO_ISS_DT AND
                               SEA_DLVY_ORDERS.PORT_CD = DECLARATIONS.PORT_CD (+) AND SEA_DLVY_ORDERS.DCLTN_ISN = DECLARATIONS.DCLTN_ISN (+) AND
                               DECLARATIONS.DCLTN_TYPE_CD = DCLTN_STATUS.DCLTN_TYPE_CD (+) AND DECLARATIONS.DCLTN_STA_CD = DCLTN_STATUS.DCLTN_STA_CD (+);
                        IF v_stats_dcltn_isn IS NOT NULL THEN   -- statistical declaration (STATS_DCLTNS of the user port)
                            SELECT STATS_NBR, STATS_DT, STATS_ISN, LIC_NBR, STATS_STATUS
                              INTO v_dcltn_nbr, v_dcltn_dt, v_dcltn_isn, v_lic_nbr, v_dcltn_status
                              FROM STATS_DCLTNS
                             WHERE PORT_CD = v_p_curr_port_cd AND STATS_ISN = v_stats_dcltn_isn;
                            SELECT RV_MEANING
                              INTO v_dcltn_status
                              FROM CG_REF_CODES
                             WHERE RV_LOW_VALUE = v_dcltn_status AND RV_DOMAIN LIKE 'STATS_STATUS';
                        END IF;
                    END IF;
                EXCEPTION
                    WHEN OTHERS THEN   -- RDF: WHEN OTHERS THEN return(1) - the cells keep what was fetched
                        NULL;
                END;
            END IF;
            -- one item (F_CNTNR_MRK: ITEM_MARK when MARK_REQ = 1)
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (CASE WHEN q.MARK_REQ = 1 THEN q.ITEM_MARK ELSE q.CNTNR_MRK END)
                                     || HTML_CELL (q.ITEM_GDS_DESC, 'text-align:right;') || HTML_CELL (q.ACTL_QTY)
                                     || HTML_CELL (q.ACTL_WGT) || HTML_CELL (q.OWNER_NAME, 'text-align:right;')
                                     || HTML_CELL (q.BL_NBR) || HTML_CELL (q.VYG_MFST_NBR)
                                     || HTML_CELL (TO_CHAR (q.VYG_MFST_DT, 'MI-MM-RRRR')) || HTML_CELL (q.BL_SEQ22)
                                     || HTML_CELL (q.STL_VYG_NBR) || HTML_CELL (TO_CHAR (q.STL_VYG_DT, 'MI-MM-RRRR'))
                                     || HTML_CELL (TO_CHAR (q.STL_VYG_UNLD_DT, 'MI-MM-RRRR'))
                                     || HTML_CELL (q.L_SHAG_AGNT_ARBC_NAME, 'text-align:right;') || HTML_CELL (v_do_nbr)
                                     || HTML_CELL (TO_CHAR (v_do_iss_dt, 'MI-MM-RRRR'))
                                     || HTML_CELL (v_dcltn_status, 'text-align:right;') || HTML_CELL (v_dcltn_nbr)
                                     || HTML_CELL (TO_CHAR (v_dcltn_dt, 'MI-MM-RRRR')) || '</tr>');
        END LOOP;
        IF NOT v_first THEN
            dbms_lob.append (retVal, '</tbody></table>');
            -- signature block (B_23 .. B_54, V_PORT_NAME_SEC2, V_PORT_MANAGER_NAME)
            dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="margin-top:12px;"><tbody><tr>'
                                     || '<td>المكــرم أمـيـن مـسـتــودع المتــروكــات نــرفــع لكـم<br>بيــان المتــروكـات عـن الفـتـرة المـذكــورة أعـــلاه .'
                                     || '<br>رئـيــس قـســم الـمـانـفـيـســت :<br>التـوقـيــع :</td>'
                                     || '<td>تـم إستــلام ومـطـابـقــة الـتـقــريــر مـع الـوارد الفـعـلـي<br>وتــمــت إحــالـتــه لـلـجـنــة الـجـــرد والـتـثـمـيــن  .'
                                     || '<br>رئـيـس مـسـتــودع الـمـتــروكــات :<br>التـوقـيــع :</td>'
                                     || '<td>الـمـكــرم / رئـيــس لـجـنــة الـجــرد والـتـثـمـيــن<br>لإتــخــــــاذ الــلازم'
                                     || '<br>مــديـــــر عــــام ' || APEX_ESCAPE.HTML (v_port_name)
                                     || '<br>' || APEX_ESCAPE.HTML (v_port_manager) || '</td></tr></tbody></table>');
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
    END ARD_SPSS8427;
END SPSS8427_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8427_ARD FOR LIB_APX_USR.SPSS8427_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8427_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8427_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8427_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8427_ARD TO CUSTOMS;
