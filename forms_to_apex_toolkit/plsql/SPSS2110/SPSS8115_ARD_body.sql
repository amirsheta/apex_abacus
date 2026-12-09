-- =============================================================================
-- Package body: SPSS8115_ARD   (matches SPSS8115_ARD_spec.sql)   Version: 001
-- Layout of spss8115.rdf (Portrait, right to left):
--   margin : title P_MODULE_NAME, footer report number + dates + page
--   R_1 (G_PORT_CD, one manifest): label : value lines (ship, nationality, voyage, agent, جهة القدوم, berth, arrival date),
--   frame of the counts (BLs, standard / 40 ft containers, vehicles, bulk weight, empty containers,
--   livestock; a line prints only when its formula is > 0),
--   then "المكرم مدير إدارة <port>", "تم استكمال الإجراءات الجمركية ويسمح لها بالتفريغ" and the signature block.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8115_ARD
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

    -- DPTR_ROTSFormula من الـ RDF: دول مسار الرحلة (أول 10)، الـ binds :P_PORT_CD / :P_MFST_TYPE / :MFST_NBR / :MFST_DT
    FUNCTION DPTR_ROTSFormula (P_PORT_CD VARCHAR2, P_MFST_TYPE VARCHAR2, PORT_CD NUMBER, MFST_NBR NUMBER, MFST_DT DATE,
                               MFST_TYPE NUMBER) RETURN VARCHAR2 IS
    CURSOR C_M_R IS
    SELECT CN.CRTY_ARBC_NAME
    FROM MFST_ROUTES MR , COUNTRIES CN
    WHERE MR.PORT_CD = DPTR_ROTSFormula.P_PORT_CD AND MR.MFST_TYPE = DPTR_ROTSFormula.P_MFST_TYPE
    AND MR.MFST_NBR = DPTR_ROTSFormula.MFST_NBR AND MR.MFST_DT = DPTR_ROTSFormula.MFST_DT
    AND MR.CTRY_CD = CN.CTRY_CD
    AND MR.BL_SEQ IS NULL
    ORDER BY MR.PORT_CD , MR.MFST_TYPE , MR.MFST_DT  , MR.MFST_NBR, MR.ROUTE_ISN DESC  ;

    ROUTES VARCHAR2(200);
    RT_ROU_NM  VARCHAR2(300);
    CNT NUMBER := 0;
    BEGIN
    RT_ROU_NM := '  ' ;
    if PORT_CD is not null and MFST_NBR is not null and MFST_TYPE is not null and MFST_DT is not null then
      OPEN C_M_R;
      LOOP
        FETCH C_M_R INTO ROUTES;
       EXIT WHEN CNT = 10 ;
        EXIT WHEN C_M_R%NOTFOUND;
        IF CNT = 0 THEN
        	 RT_ROU_NM := RT_ROU_NM ||' '|| ROUTES ;
        ELSE
      		 RT_ROU_NM := RT_ROU_NM || ' ' ||'    ''    ' ||' '|| ROUTES ;
        END IF;
       CNT := CNT +1;
      END LOOP;
      CLOSE C_M_R;
      else
      rt_rou_nm := '';
      end if;
       RETURN RT_ROU_NM;
       EXCEPTION
         WHEN NO_DATA_FOUND THEN
          RETURN NULL;
         WHEN OTHERS THEN
           RAISE;
    END ;

    -- CF_PORT_NAMEFormula من الـ RDF: اسم الجمرك من غير أول 5 حروف (للسطر "المكرم مدير إدارة")
    FUNCTION CF_PORT_NAMEFormula (PORT_CD NUMBER) RETURN VARCHAR2 IS
    PORT_NM VARCHAR2(50);
    begin
      SELECT SUBSTR( PORT_NAME , 6, length(PORT_NAME ) ) INTO PORT_NM
      FROM SD_PORTS
      WHERE SD_PORTS.PORT_CD = CF_PORT_NAMEFormula.PORT_CD;
      RETURN PORT_NM ;
    EXCEPTION
    	WHEN NO_DATA_FOUND THEN
    	RETURN '';
    end;

    -- CF_1Formula من الـ RDF (الـ binds :PORT_CD / :MFST_TYPE / :MFST_NBR / :MFST_DT بقت parameters)
    FUNCTION CF_1Formula (PORT_CD NUMBER, MFST_TYPE NUMBER, MFST_NBR NUMBER, MFST_DT DATE) RETURN NUMBER IS
    V_COUNT NUMBER;
    begin
      SELECT COUNT (*)
      INTO   V_COUNT
      FROM   VSSL_BLS VB
      WHERE  VB.PORT_CD    = CF_1Formula.PORT_CD
      AND    VB.MFST_TYPE  = CF_1Formula.MFST_TYPE
      AND    VB.MFST_NBR   = CF_1Formula.MFST_NBR
      AND    VB.MFST_DT    = CF_1Formula.MFST_DT
      AND    VB.BL_STA_CD NOT IN (11, 32, 38);
      RETURN (V_COUNT);
    end;

    -- CF_2Formula من الـ RDF (الـ binds :PORT_CD / :MFST_TYPE / :MFST_NBR / :MFST_DT بقت parameters)
    FUNCTION CF_2Formula (PORT_CD NUMBER, MFST_TYPE NUMBER, MFST_NBR NUMBER, MFST_DT DATE) RETURN NUMBER IS
    V_COUNT NUMBER;
    begin
      SELECT COUNT (DISTINCT VC.CNTNR_SEQ) INTO V_COUNT
      FROM VSSL_CNTNRS VC, VSSL_BL_ITEMS VBI, CNTNR_TYPES CT
      WHERE VC.PORT_CD = CF_2Formula.PORT_CD
        AND VC.MFST_TYPE = CF_2Formula.MFST_TYPE
        AND VC.MFST_NBR = CF_2Formula.MFST_NBR
        AND VC.MFST_DT = CF_2Formula.MFST_DT
        AND VC.CNTNR_SEQ IS NOT NULL
        AND VC.SHPMT_TYPE_CD != 8
        AND NVL(VC.CNTNR_STA_CD,0) != 2
        AND VC.PORT_CD = VBI.PORT_CD
        AND VC.MFST_TYPE = VBI.MFST_TYPE
        AND VC.MFST_NBR = VBI.MFST_NBR
        AND VC.MFST_DT = VBI.MFST_DT
        AND VC.CNTNR_SEQ = VBI.CNTNR_SEQ
        AND VC.CNTNR_TYPE_CD = CT.CNTNR_TYPE_CD
        AND CT.TYPE_SIZE < 40;
      RETURN (V_COUNT);
    end;

    -- CF_2_40Formula من الـ RDF (الـ binds :PORT_CD / :MFST_TYPE / :MFST_NBR / :MFST_DT بقت parameters)
    FUNCTION CF_2_40Formula (PORT_CD NUMBER, MFST_TYPE NUMBER, MFST_NBR NUMBER, MFST_DT DATE) RETURN NUMBER IS
    V_COUNT NUMBER;
    begin
      SELECT COUNT (DISTINCT VC.CNTNR_SEQ) INTO V_COUNT
      FROM VSSL_CNTNRS VC, VSSL_BL_ITEMS VBI, CNTNR_TYPES CT
      WHERE VC.PORT_CD = CF_2_40Formula.PORT_CD
        AND VC.MFST_TYPE = CF_2_40Formula.MFST_TYPE
        AND VC.MFST_NBR = CF_2_40Formula.MFST_NBR
        AND VC.MFST_DT = CF_2_40Formula.MFST_DT
        AND VC.CNTNR_SEQ IS NOT NULL
        AND VC.SHPMT_TYPE_CD != 8
        AND NVL(VC.CNTNR_STA_CD,0) != 2
        AND VC.PORT_CD = VBI.PORT_CD
        AND VC.MFST_TYPE = VBI.MFST_TYPE
        AND VC.MFST_NBR = VBI.MFST_NBR
        AND VC.MFST_DT = VBI.MFST_DT
        AND VC.CNTNR_SEQ = VBI.CNTNR_SEQ
        AND VC.CNTNR_TYPE_CD = CT.CNTNR_TYPE_CD
        AND CT.TYPE_SIZE >= 40;
      RETURN (V_COUNT);
    end;

    -- CF_3Formula من الـ RDF (الـ binds :PORT_CD / :MFST_TYPE / :MFST_NBR / :MFST_DT بقت parameters)
    FUNCTION CF_3Formula (PORT_CD NUMBER, MFST_TYPE NUMBER, MFST_NBR NUMBER, MFST_DT DATE) RETURN NUMBER IS
    V_COUNT NUMBER;
    begin
      SELECT SUM(VBI.ACTL_QTY) INTO V_COUNT
      FROM VSSL_BLS VB, VSSL_BL_ITEMS VBI, SEA_GOODS_TYPES SGT
      WHERE VB.PORT_CD = CF_3Formula.PORT_CD
        AND VB.MFST_TYPE = CF_3Formula.MFST_TYPE
        AND VB.MFST_NBR = CF_3Formula.MFST_NBR
        AND VB.MFST_DT = CF_3Formula.MFST_DT
        AND VB.PORT_CD = VBI.PORT_CD
        AND VB.MFST_TYPE = VBI.MFST_TYPE
        AND VB.MFST_NBR = VBI.MFST_NBR
        AND VB.MFST_DT = VBI.MFST_DT
        AND VB.BL_SEQ = VBI.BL_SEQ
        AND SGT.MARK_REQ = 1
        AND VBI.GDS_TYPE_CD = SGT.GDS_TYPE_CD;
      RETURN (V_COUNT);
    end;

    -- CF_4Formula من الـ RDF (الـ binds :PORT_CD / :MFST_TYPE / :MFST_NBR / :MFST_DT بقت parameters)
    FUNCTION CF_4Formula (PORT_CD NUMBER, MFST_TYPE NUMBER, MFST_NBR NUMBER, MFST_DT DATE) RETURN NUMBER IS
    V_COUNT NUMBER;
    begin
      SELECT SUM(VBI.ACTL_WGT) INTO V_COUNT
      FROM VSSL_BLS VB, VSSL_BL_ITEMS VBI
      WHERE VB.PORT_CD = CF_4Formula.PORT_CD
        AND VB.MFST_TYPE = CF_4Formula.MFST_TYPE
        AND VB.MFST_NBR = CF_4Formula.MFST_NBR
        AND VB.MFST_DT = CF_4Formula.MFST_DT
        AND VB.PORT_CD = VBI.PORT_CD
        AND VB.MFST_TYPE = VBI.MFST_TYPE
        AND VB.MFST_NBR = VBI.MFST_NBR
        AND VB.MFST_DT = VBI.MFST_DT
        AND VB.BL_SEQ = VBI.BL_SEQ
        AND VB.SHPMT_TYPE_CD IN (4 , 9);
      RETURN (V_COUNT);
    end;

    -- CF_5Formula من الـ RDF (الـ binds :PORT_CD / :MFST_TYPE / :MFST_NBR / :MFST_DT بقت parameters)
    FUNCTION CF_5Formula (PORT_CD NUMBER, MFST_TYPE NUMBER, MFST_NBR NUMBER, MFST_DT DATE) RETURN NUMBER IS
    V_COUNT NUMBER;
    begin
      SELECT COUNT (DISTINCT VC.CNTNR_SEQ) INTO V_COUNT
      FROM VSSL_CNTNRS VC,VSSL_BL_ITEMS VBI
      WHERE VC.PORT_CD = CF_5Formula.PORT_CD
        AND VC.MFST_TYPE = CF_5Formula.MFST_TYPE
        AND VC.MFST_NBR = CF_5Formula.MFST_NBR
        AND VC.MFST_DT = CF_5Formula.MFST_DT
        AND VC.CNTNR_SEQ IS NOT NULL
        AND VC.SHPMT_TYPE_CD = 8
        AND NVL(VC.CNTNR_STA_CD,0) != 2
        AND VC.PORT_CD = VBI.PORT_CD
        AND VC.MFST_TYPE = VBI.MFST_TYPE
        AND VC.MFST_NBR = VBI.MFST_NBR
        AND VC.MFST_DT = VBI.MFST_DT
        AND VC.CNTNR_SEQ = VBI.CNTNR_SEQ;
      RETURN (V_COUNT);
    end;

    -- CF_6Formula من الـ RDF (الـ binds :PORT_CD / :MFST_TYPE / :MFST_NBR / :MFST_DT بقت parameters)
    FUNCTION CF_6Formula (PORT_CD NUMBER, MFST_TYPE NUMBER, MFST_NBR NUMBER, MFST_DT DATE) RETURN NUMBER IS
    V_COUNT NUMBER;
    begin
      SELECT SUM(VBI.ACTL_QTY) INTO V_COUNT
      FROM VSSL_BLS VB, VSSL_BL_ITEMS VBI
      WHERE VB.PORT_CD = CF_6Formula.PORT_CD
        AND VB.MFST_TYPE = CF_6Formula.MFST_TYPE
        AND VB.MFST_NBR = CF_6Formula.MFST_NBR
        AND VB.MFST_DT = CF_6Formula.MFST_DT
        AND VB.PORT_CD = VBI.PORT_CD
        AND VB.MFST_TYPE = VBI.MFST_TYPE
        AND VB.MFST_NBR = VBI.MFST_NBR
        AND VB.MFST_DT = VBI.MFST_DT
        AND VB.BL_SEQ = VBI.BL_SEQ
        AND VB.SHPMT_TYPE_CD = 10;
      RETURN (V_COUNT);
    end;

    FUNCTION ARD_SPSS8115 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER7   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB
    IS
        retVal                 CLOB;
        v_p_port_cd            VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_p_mfst_type          VARCHAR2 (100) := TRIM (P_PARAMETER2);
        v_p_mfst_nbr           VARCHAR2 (100) := TRIM (P_PARAMETER3);
        v_p_mfst_dt            DATE := TO_DATE (P_PARAMETER4, 'YYYY-MM-MI');
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER5);
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER6;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER7;
        v_cf_1                 NUMBER;
        v_cf_2                 NUMBER;
        v_cf_2_40              NUMBER;
        v_cf_3                 NUMBER;
        v_cf_4                 NUMBER;
        v_cf_5                 NUMBER;
        v_cf_6                 NUMBER;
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
.permit{ width:100%; margin:4px 0; }
.permit td{ font-size:13px; padding:5px 6px; vertical-align:top; }
.permit td.lbl{ color:#0e0f50; width:22%; }
.permit td.val{ color:#000000; }
.letter{ font-size:14px; line-height:2.2; margin:18px 0 6px 0; }
.sign td{ font-size:13px; padding:10px 6px; color:#0e0f50; }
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

        FOR q IN (SELECT VMF.PORT_CD            PORT_CD,
                         VMF.MFST_DT            MFST_DT,
                         VMF.MFST_TYPE          MFST_TYPE,
                         VMF.VYG_NBR            VYG_NBR,
                         VMF.ARRVL_DT          ARRVL_DT,
                             ' '                   RASHIF_NBR,
                         VMF.MFST_NBR           MFST_NBR,
                         SP.VSSL_ARBC_NAME      VSSL_ARBC_NAME,
                         CNT.CRTY_ARBC_NAME     CRTY_ARBC_NAME,
                         SPA.AGNT_ARBC_NAME     AGNT_ARBC_NAME
                    FROM VSSL_MFSTS VMF, SHIPS SP, COUNTRIES CNT, SHPG_AGNTS SPA
                   WHERE VMF.PORT_CD = SP.PORT_CD
                     AND VMF.SHIP_CD = SP.SHIP_CD
                     AND SP.NTLY_CTRY_CD = CNT.CTRY_CD
                     AND VMF.SHPG_AGNT_NBR = SPA.SHPG_AGNT_NBR
                     AND VMF.MFST_TYPE = v_p_mfst_type
                     AND VMF.PORT_CD = v_p_port_cd
                     AND VMF.MFST_NBR = v_p_mfst_nbr
                     AND VMF.MFST_DT = v_p_mfst_dt)
        LOOP
            -- R_1: formula columns of the group
            v_cf_1    := CF_1Formula (q.PORT_CD, q.MFST_TYPE, q.MFST_NBR, q.MFST_DT);
            v_cf_2    := CF_2Formula (q.PORT_CD, q.MFST_TYPE, q.MFST_NBR, q.MFST_DT);
            v_cf_2_40 := CF_2_40Formula (q.PORT_CD, q.MFST_TYPE, q.MFST_NBR, q.MFST_DT);
            v_cf_3    := CF_3Formula (q.PORT_CD, q.MFST_TYPE, q.MFST_NBR, q.MFST_DT);
            v_cf_4    := CF_4Formula (q.PORT_CD, q.MFST_TYPE, q.MFST_NBR, q.MFST_DT);
            v_cf_5    := CF_5Formula (q.PORT_CD, q.MFST_TYPE, q.MFST_NBR, q.MFST_DT);
            v_cf_6    := CF_6Formula (q.PORT_CD, q.MFST_TYPE, q.MFST_NBR, q.MFST_DT);
            dbms_lob.append (retVal, '<table class="permit" dir="rtl"><tbody>');
            dbms_lob.append (retVal, '<tr><td class="lbl">اسم الباخرة :</td>' || HTML_CELL (q.VSSL_ARBC_NAME, 'color:#000000;') || '<td></td><td></td></tr>');
            dbms_lob.append (retVal, '<tr><td class="lbl">جنسيتها :</td>' || HTML_CELL (q.CRTY_ARBC_NAME, 'color:#000000;') || '<td></td><td></td></tr>');
            dbms_lob.append (retVal, '<tr><td class="lbl">رقم الرحلة :</td>' || HTML_CELL (q.VYG_NBR, 'color:#000000;') || '<td></td><td></td></tr>');
            dbms_lob.append (retVal, '<tr><td class="lbl">الوكيل الملاحي :</td>' || HTML_CELL (q.AGNT_ARBC_NAME, 'color:#000000;') || '<td></td><td></td></tr>');
            dbms_lob.append (retVal, '<tr><td class="lbl">جهة القدوم :</td>' || HTML_CELL (DPTR_ROTSFormula (v_p_port_cd, v_p_mfst_type, q.PORT_CD, q.MFST_NBR, q.MFST_DT, q.MFST_TYPE), 'color:#000000;') || '<td></td><td></td></tr>');
            dbms_lob.append (retVal, '<tr><td class="lbl">رقم الرصيف :</td>' || HTML_CELL (q.RASHIF_NBR, 'color:#000000;') || '<td></td><td></td></tr>');
            dbms_lob.append (retVal, '<tr><td class="lbl">تاريخ الوصول :</td>' || HTML_CELL (TO_CHAR (q.ARRVL_DT, 'MI-MM-YYYY') || ' هــــ', 'color:#000000;') || '<td></td><td></td></tr>');
            dbms_lob.append (retVal, '</tbody></table><table class="permit" dir="rtl"><tbody>');
            dbms_lob.append (retVal, '<tr><td class="lbl">عدد البوالص :</td>' || HTML_CELL (NVL (v_cf_1, 0), 'color:#000000;') || '<td></td><td></td></tr>');
            dbms_lob.append (retVal, '<tr><td class="lbl">عدد الحاويات النمطية :</td>' || HTML_CELL (NVL (v_cf_2, 0), 'color:#000000;') || '<td class="lbl">عدد الحاويات 40 قدم :</td>' || HTML_CELL (NVL (v_cf_2_40, 0), 'color:#000000;') || '</tr>');
            IF NVL (v_cf_3, 0) > 0 THEN   -- M_2FormatTrigger
                dbms_lob.append (retVal, '<tr><td class="lbl">عدد المركبات :</td>' || HTML_CELL (NVL (v_cf_3, 0), 'color:#000000;') || '<td></td><td></td></tr>');
            END IF;
            IF NVL (v_cf_4, 0) > 0 THEN   -- M_3FormatTrigger
                dbms_lob.append (retVal, '<tr><td class="lbl">وزن السـايب :</td>' || HTML_CELL (NVL (v_cf_4, 0), 'color:#000000;') || '<td></td><td></td></tr>');
            END IF;
            IF NVL (v_cf_5, 0) > 0 THEN   -- M_4FormatTrigger
                dbms_lob.append (retVal, '<tr><td class="lbl">عدد الحاويات الفارغة :</td>' || HTML_CELL (NVL (v_cf_5, 0), 'color:#000000;') || '<td></td><td></td></tr>');
            END IF;
            IF NVL (v_cf_6, 0) > 0 THEN   -- M_5FormatTrigger
                dbms_lob.append (retVal, '<tr><td class="lbl">عدد المواشي :</td>' || HTML_CELL (NVL (v_cf_6, 0), 'color:#000000;') || '<td></td><td></td></tr>');
            END IF;
            dbms_lob.append (retVal, '</tbody></table>');
            dbms_lob.append (retVal, '<p class="letter" dir="rtl"><span class="lbl" style="font-size:14px;">المكرم مدير إدارة </span>'
                                     || APEX_ESCAPE.HTML (CF_PORT_NAMEFormula (q.PORT_CD)) || '</p>'
                                     || '<p class="letter" dir="rtl" style="text-align:center;">تم استكمال الإجراءات الجمركية ويسمح لها بالتفريغ</p>');
            dbms_lob.append (retVal, '<table class="sign" dir="rtl" style="width:100%;margin-top:20px;"><tbody>
<tr><td style="width:50%;">المراقب الجمركي</td><td style="width:50%;">مدير الأمن الجمركي</td></tr>
<tr><td>الاسم :</td><td></td></tr>
<tr><td>التوقيع :</td><td style="text-align:center;">الختم</td></tr>
</tbody></table>');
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
    END ARD_SPSS8115;
END SPSS8115_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8115_ARD FOR LIB_APX_USR.SPSS8115_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8115_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8115_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8115_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8115_ARD TO CUSTOMS;
