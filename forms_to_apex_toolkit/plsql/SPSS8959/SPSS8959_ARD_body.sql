-- =============================================================================
-- Package body: SPSS8959_ARD   (matches SPSS8959_ARD_spec.sql)   Version: 001
-- Layout of SPSS8959.rdf (right to left):
--   margin : port name, title P_MODULE_NAME + CF_TIT, report number / date + page
--   G_DCLTN_NBR row: م, التاريخ, الحاويات الكلية, حاويات الفحص بالأشعة, حاويات التفريغ, نسبة حاويات الفحص للكل
--   المجموع: CS_1, CS_3, CS_2, CF_total_percent
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8959_ARD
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

    -- CF_IMP_TOTAL_CNTNRFORMULA (RDF formula, verbatim; :CLRNC_DT / :SELECT1 -> parameters)
    FUNCTION CF_IMP_TOTAL_CNTNRFORMULA (P_CLRNC_DT DATE, P_SELECT1 NUMBER) RETURN NUMBER IS
        V_COUNT    NUMBER;
    begin
        IF P_SELECT1 IN (0, 1) THEN
                SELECT COUNT(*)
                INTO V_COUNT
                FROM
                (
                SELECT DISTINCT VBI.PORT_CD, VBI.MFST_TYPE, VBI.MFST_NBR, VBI.MFST_DT, VBI.CNTNR_SEQ
                FROM VSSL_BL_ITEMS VBI,
                    (
                    (                                           
                    SELECT SDI.MFST_PORT_CD, SDI.MFST_TYPE, SDI.MFST_NBR, SDI.MFST_DT, SDI.BL_SEQ, SDI.ITEM_SEQ
                    FROM SEA_DLVY_ITEMS SDI, DCLTN_GATE_TRANS DGT
                    WHERE DGT.PORT_CD                        =   SDI.PORT_CD      
                    AND   DGT.SEA_SHPG_AGNT_NBR=  SDI.SHPG_AGNT_NBR
                    AND   DGT.SEA_DLVY_NBR             =  SDI.DO_NBR
                    AND   DGT.SEA_DLVY_DT                =  SDI.DO_ISS_DT
                    AND   DGT.SEA_ITEM_SEQ              =  SDI.PRCSD_ITEM_SEQ 
                    AND   DGT.DGT_TYPE                      =  3
                    AND   DGT.CLRNC_DT =P_CLRNC_DT
                    UNION
                    SELECT SDI.MFST_PORT_CD, SDI.MFST_TYPE, SDI.MFST_NBR, SDI.MFST_DT, SDI.BL_SEQ, SDI.ITEM_SEQ
                    FROM SEA_DLVY_ITEMS SDI, DCLTN_GATE_TRANS DGT
                    WHERE DGT.PORT_CD                        =   SDI.PORT_CD      
                    AND   DGT.SEA_SHPG_AGNT_NBR=  SDI.SHPG_AGNT_NBR
                    AND   DGT.SEA_DLVY_NBR             =  SDI.DO_NBR
                    AND   DGT.SEA_DLVY_DT                =  SDI.DO_ISS_DT
                    AND   DGT.DGT_TYPE                      =  2
                    AND   DGT.CLRNC_DT =P_CLRNC_DT
                    UNION
                    SELECT SDI.MFST_PORT_CD, SDI.MFST_TYPE, SDI.MFST_NBR, SDI.MFST_DT, SDI.BL_SEQ, SDI.ITEM_SEQ
                    FROM SEA_DLVY_ITEMS SDI, DCLTN_GATE_TRANS DGT, SEA_DLVY_ORDERS SDO
                    WHERE DGT.PORT_CD                        =   SDO.PORT_CD      
                    AND   DGT.DCLTN_ISN =  SDO.DCLTN_ISN
                    AND   DGT.DGT_TYPE                      =  1
                    AND   DGT.CLRNC_DT = P_CLRNC_DT
                    AND   SDO.PORT_CD                        =   SDI.PORT_CD      
                    AND   SDO.SHPG_AGNT_NBR =  SDI.SHPG_AGNT_NBR
                    AND   SDO.DO_NBR             =  SDI.DO_NBR
                    AND   SDO.DO_ISS_DT                =  SDI.DO_ISS_DT
                    )
                    MINUS
                    (
                    SELECT SDI.MFST_PORT_CD, SDI.MFST_TYPE, SDI.MFST_NBR, SDI.MFST_DT, SDI.BL_SEQ, SDI.ITEM_SEQ
                    FROM SEA_DLVY_ITEMS SDI, DCLTN_GATE_TRANS DGT
                    WHERE DGT.PORT_CD                        =   SDI.PORT_CD      
                    AND   DGT.SEA_SHPG_AGNT_NBR=  SDI.SHPG_AGNT_NBR
                    AND   DGT.SEA_DLVY_NBR             =  SDI.DO_NBR
                    AND   DGT.SEA_DLVY_DT                =  SDI.DO_ISS_DT
                    AND   DGT.SEA_ITEM_SEQ              =  SDI.PRCSD_ITEM_SEQ 
                    AND   DGT.DGT_TYPE                      =  3
                    AND   DGT.CLRNC_DT < P_CLRNC_DT
                    UNION
                    SELECT SDI.MFST_PORT_CD, SDI.MFST_TYPE, SDI.MFST_NBR, SDI.MFST_DT, SDI.BL_SEQ, SDI.ITEM_SEQ
                    FROM SEA_DLVY_ITEMS SDI, DCLTN_GATE_TRANS DGT
                    WHERE DGT.PORT_CD                        =   SDI.PORT_CD      
                    AND   DGT.SEA_SHPG_AGNT_NBR=  SDI.SHPG_AGNT_NBR
                    AND   DGT.SEA_DLVY_NBR             =  SDI.DO_NBR
                    AND   DGT.SEA_DLVY_DT                =  SDI.DO_ISS_DT
                    AND   DGT.DGT_TYPE                      =  2
                    AND   DGT.CLRNC_DT < P_CLRNC_DT
                    UNION
                    SELECT SDI.MFST_PORT_CD, SDI.MFST_TYPE, SDI.MFST_NBR, SDI.MFST_DT, SDI.BL_SEQ, SDI.ITEM_SEQ
                    FROM SEA_DLVY_ITEMS SDI, DCLTN_GATE_TRANS DGT, SEA_DLVY_ORDERS SDO
                    WHERE DGT.PORT_CD                        =   SDO.PORT_CD      
                    AND   DGT.DCLTN_ISN =  SDO.DCLTN_ISN
                    AND   DGT.DGT_TYPE                      =  1
                    AND   DGT.CLRNC_DT < P_CLRNC_DT
                    AND   SDO.PORT_CD                        =   SDI.PORT_CD      
                    AND   SDO.SHPG_AGNT_NBR =  SDI.SHPG_AGNT_NBR
                    AND   SDO.DO_NBR             =  SDI.DO_NBR
                    AND   SDO.DO_ISS_DT                =  SDI.DO_ISS_DT
                    )
                    ) SQ
                    WHERE VBI.PORT_CD = SQ.MFST_PORT_CD
                    AND   VBI.MFST_TYPE = SQ.MFST_TYPE
                    AND   VBI.MFST_NBR = SQ.MFST_NBR
                    AND   VBI.MFST_DT = SQ.MFST_DT
                    AND   VBI.BL_SEQ = SQ.BL_SEQ
                    AND   VBI.ITEM_SEQ = SQ.ITEM_SEQ
                    AND   VBI.CNTNR_SEQ IS NOT NULL
                    );
        END IF;
    
        RETURN NVL(V_COUNT, 0);
    END;

    -- CF_EXP_TOTAL_CNTNRFormula (RDF formula, verbatim; :CLRNC_DT / :SELECT1 -> parameters)
    FUNCTION CF_EXP_TOTAL_CNTNRFormula (P_CLRNC_DT DATE, P_SELECT1 NUMBER) RETURN NUMBER IS
    V_COUNT   NUMBER;
    begin
        IF P_SELECT1 IN (0, 2) THEN
              SELECT COUNT(*)
                    INTO V_COUNT
                    FROM
                    (    
                    SELECT * 
                    FROM  VSSL_BL_ITEMS VBI , vssl_cntnr_inspcts VCI ,DCLTN_GATE_TRANS DGT,VSSL_BLS VB , vssl_cntnrs VC
            WHERE DGT.PORT_CD   = VB.PORT_CD 
            AND   DGT.DCLTN_ISN = VB.DCLTN_ISN
            AND   DGT.DGT_TYPE  = 1 
            AND   DGT.CLRNC_DT  = P_CLRNC_DT
            
            AND   VB.PORT_CD    = VBI.PORT_CD 
            AND   VB.MFST_TYPE  = VBI.MFST_TYPE
            AND   VB.MFST_NBR   = VBI.MFST_NBR
            AND   VB.MFST_DT    = VBI.MFST_DT
            AND   VB.BL_SEQ     = VBI.BL_SEQ
            
            AND   VBI.PORT_CD   = VC.PORT_CD
            AND   VBI.MFST_TYPE = VC.MFST_TYPE
            AND   VBI.MFST_NBR  = VC.MFST_NBR 
                    AND   VBI.MFST_DT   = VC.MFST_DT  
                    AND   VBI.cntnr_seq = VC.cntnr_seq
                    
                                
                        );
        END IF;
        RETURN NVL(V_COUNT, 0);
    END;

    -- CF_IMP_XRAY_CNTNRFormula (RDF formula, verbatim; :CLRNC_DT / :SELECT1 -> parameters)
    FUNCTION CF_IMP_XRAY_CNTNRFormula (P_CLRNC_DT DATE, P_SELECT1 NUMBER) RETURN NUMBER IS
        V_COUNT    NUMBER;
    begin
    
        IF P_SELECT1 IN (0, 1) THEN
                    SELECT COUNT(*)
                    INTO V_COUNT
                    FROM
                    (
        SELECT DISTINCT VBI.PORT_CD, VBI.MFST_TYPE, VBI.MFST_NBR, VBI.MFST_DT, VBI.CNTNR_SEQ
                    FROM VSSL_BL_ITEMS VBI,vssl_cntnr_inspcts vci,
                    (
                    (
    SELECT SDI.MFST_PORT_CD, SDI.MFST_TYPE, SDI.MFST_NBR, SDI.MFST_DT, SDI.BL_SEQ, SDI.ITEM_SEQ
                    FROM SEA_DLVY_ITEMS SDI, DCLTN_GATE_TRANS DGT
                    WHERE DGT.PORT_CD                        =   SDI.PORT_CD      
                    AND   DGT.SEA_SHPG_AGNT_NBR=  SDI.SHPG_AGNT_NBR
                    AND   DGT.SEA_DLVY_NBR             =  SDI.DO_NBR
                    AND   DGT.SEA_DLVY_DT                =  SDI.DO_ISS_DT
                    AND   DGT.SEA_ITEM_SEQ              =  SDI.PRCSD_ITEM_SEQ 
                    AND   DGT.DGT_TYPE                      =  3
                    AND   DGT.CLRNC_DT BETWEEN TO_DATE('01-01-1430','MI-MM-YYYY') AND TO_DATE('01-01-1440','MI-MM-YYYY')
            UNION        
    SELECT SDI.MFST_PORT_CD, SDI.MFST_TYPE, SDI.MFST_NBR, SDI.MFST_DT, SDI.BL_SEQ, SDI.ITEM_SEQ
                    FROM SEA_DLVY_ITEMS SDI, DCLTN_GATE_TRANS DGT
                    WHERE DGT.PORT_CD                        =   SDI.PORT_CD      
                    AND   DGT.SEA_SHPG_AGNT_NBR=  SDI.SHPG_AGNT_NBR
                    AND   DGT.SEA_DLVY_NBR             =  SDI.DO_NBR
                    AND   DGT.SEA_DLVY_DT                =  SDI.DO_ISS_DT
                    AND   DGT.DGT_TYPE                      =  2
                    AND   DGT.CLRNC_DT BETWEEN TO_DATE('01-01-1430','MI-MM-YYYY') AND TO_DATE('01-01-1440','MI-MM-YYYY')
            UNION        
    SELECT SDI.MFST_PORT_CD, SDI.MFST_TYPE, SDI.MFST_NBR, SDI.MFST_DT, SDI.BL_SEQ, SDI.ITEM_SEQ
                    FROM SEA_DLVY_ITEMS SDI, DCLTN_GATE_TRANS DGT, SEA_DLVY_ORDERS SDO
                    WHERE DGT.PORT_CD                        =   SDO.PORT_CD      
                    AND   DGT.DCLTN_ISN =  SDO.DCLTN_ISN
                    AND   DGT.DGT_TYPE                      =  1
                    AND   DGT.CLRNC_DT BETWEEN TO_DATE('01-01-1430','MI-MM-YYYY') AND TO_DATE('01-01-1440','MI-MM-YYYY')
                    AND   SDO.PORT_CD                        =   SDI.PORT_CD      
                    AND   SDO.SHPG_AGNT_NBR =  SDI.SHPG_AGNT_NBR
                    AND   SDO.DO_NBR             =  SDI.DO_NBR
                    AND   SDO.DO_ISS_DT                =  SDI.DO_ISS_DT
            MINUS
    SELECT SDI.MFST_PORT_CD, SDI.MFST_TYPE, SDI.MFST_NBR, SDI.MFST_DT, SDI.BL_SEQ, SDI.ITEM_SEQ
                    FROM SEA_DLVY_ITEMS SDI, DCLTN_GATE_TRANS DGT
                    WHERE DGT.PORT_CD                        =   SDI.PORT_CD      
                    AND   DGT.SEA_SHPG_AGNT_NBR=  SDI.SHPG_AGNT_NBR
                    AND   DGT.SEA_DLVY_NBR             =  SDI.DO_NBR
                    AND   DGT.SEA_DLVY_DT                =  SDI.DO_ISS_DT
                    AND   DGT.SEA_ITEM_SEQ              =  SDI.PRCSD_ITEM_SEQ 
                    AND   DGT.DGT_TYPE                      =  3
                    AND   DGT.CLRNC_DT <  TO_DATE('01-01-1440','MI-MM-YYYY')
             UNION
    SELECT SDI.MFST_PORT_CD, SDI.MFST_TYPE, SDI.MFST_NBR, SDI.MFST_DT, SDI.BL_SEQ, SDI.ITEM_SEQ
                    FROM SEA_DLVY_ITEMS SDI, DCLTN_GATE_TRANS DGT
                    WHERE DGT.PORT_CD                        =   SDI.PORT_CD      
                    AND   DGT.SEA_SHPG_AGNT_NBR=  SDI.SHPG_AGNT_NBR
                    AND   DGT.SEA_DLVY_NBR             =  SDI.DO_NBR
                    AND   DGT.SEA_DLVY_DT                =  SDI.DO_ISS_DT
                    AND   DGT.DGT_TYPE                      =  2
                    AND   DGT.CLRNC_DT < TO_DATE('01-01-1440','MI-MM-YYYY')                
            UNION
    SELECT SDI.MFST_PORT_CD, SDI.MFST_TYPE, SDI.MFST_NBR, SDI.MFST_DT, SDI.BL_SEQ, SDI.ITEM_SEQ
                    FROM SEA_DLVY_ITEMS SDI, DCLTN_GATE_TRANS DGT, SEA_DLVY_ORDERS SDO
                    WHERE DGT.PORT_CD                        =   SDO.PORT_CD      
                    AND   DGT.DCLTN_ISN =  SDO.DCLTN_ISN
                    AND   DGT.DGT_TYPE                      =  1
                    AND   DGT.CLRNC_DT < TO_DATE('01-01-1440','MI-MM-YYYY')
                    AND   SDO.PORT_CD                        =   SDI.PORT_CD      
                    AND   SDO.SHPG_AGNT_NBR =  SDI.SHPG_AGNT_NBR
                    AND   SDO.DO_NBR             =  SDI.DO_NBR
                    AND   SDO.DO_ISS_DT                =  SDI.DO_ISS_DT
                   )
                    ) SQ
                    WHERE VBI.PORT_CD = SQ.MFST_PORT_CD
                    AND   VBI.MFST_TYPE = SQ.MFST_TYPE
                    AND   VBI.MFST_NBR = SQ.MFST_NBR
                    AND   VBI.MFST_DT = SQ.MFST_DT
                    AND   VBI.BL_SEQ = SQ.BL_SEQ
                    AND   VBI.ITEM_SEQ = SQ.ITEM_SEQ
                    AND   VBI.CNTNR_SEQ IS NOT NULL
                    AND   VCI.PORT_CD = SQ.MFST_PORT_CD
                    AND   VCI.MFST_TYPE = SQ.MFST_TYPE
                    AND   VCI.MFST_NBR = SQ.MFST_NBR
                    AND   VCI.MFST_DT = SQ.MFST_DT
                    AND   VBI.CNTNR_SEQ = VBI.CNTNR_SEQ
                    AND VCI.INSPCT_ACTN_CD=5 
                    )  ;
    
        END IF;
    
        RETURN NVL(V_COUNT, 0);
    END;

    -- CF_EXP_XRAY_CNTNR (RDF formula, verbatim; :CLRNC_DT / :SELECT1 -> parameters)
    FUNCTION CF_EXP_XRAY_CNTNR (P_CLRNC_DT DATE, P_SELECT1 NUMBER) RETURN NUMBER IS
    V_COUNT   NUMBER;
    begin
        IF P_SELECT1 IN (0, 2) THEN
              SELECT COUNT(*)
                    INTO V_COUNT
                    FROM
                    (    
                    SELECT * 
                    FROM  VSSL_BL_ITEMS VBI , vssl_cntnr_inspcts VCI ,DCLTN_GATE_TRANS DGT,VSSL_BLS VB , vssl_cntnrs VC
            WHERE DGT.PORT_CD   = VB.PORT_CD 
            AND   DGT.DCLTN_ISN = VB.DCLTN_ISN
            AND   DGT.DGT_TYPE  = 1 
            AND   DGT.CLRNC_DT  = P_CLRNC_DT
            
            AND   VB.PORT_CD    = VBI.PORT_CD 
            AND   VB.MFST_TYPE  = VBI.MFST_TYPE
            AND   VB.MFST_NBR   = VBI.MFST_NBR
            AND   VB.MFST_DT    = VBI.MFST_DT
            AND   VB.BL_SEQ     = VBI.BL_SEQ
            
            AND   VBI.PORT_CD   = VC.PORT_CD
            AND   VBI.MFST_TYPE = VC.MFST_TYPE
            AND   VBI.MFST_NBR  = VC.MFST_NBR 
                    AND   VBI.MFST_DT   = VC.MFST_DT  
                    AND   VBI.cntnr_seq = VC.cntnr_seq
                    
                    AND   VC.PORT_CD    = VCI.PORT_CD   
                  AND   VC.MFST_TYPE  = VCI.MFST_TYPE
                    AND   VC.MFST_NBR   = VCI.MFST_NBR 
                    AND   VC.MFST_DT    = VCI.MFST_DT  
                    AND   VC.cntnr_seq     = VCI.cntnr_seq        
                                        
                        );
        END IF;
        RETURN NVL(V_COUNT, 0);
    END;


    -- CF_TITFormula
    FUNCTION CF_TITFormula (P_SELECT1 NUMBER) RETURN VARCHAR2 IS
    V_RETURN VARCHAR2(300);
    BEGIN
      IF P_SELECT1 = 0 THEN
        V_RETURN :=  'جميع الحاويات';
      ELSIF P_SELECT1 = 1 THEN
        V_RETURN :=  'الوارد فقط';
      ELSIF P_SELECT1 = 2 THEN
        V_RETURN :=   'الصادر فقط ';
      END IF;
      RETURN (V_RETURN);
    END;

    -- CF_PERCENTFormula / CF_total_percentFormula (NUMBER(12,2))
    FUNCTION CF_PERCENTFormula (P_XRAY NUMBER, P_TOTAL NUMBER) RETURN NUMBER IS
    V_PERCENT NUMBER(12,2);
    BEGIN
      IF P_TOTAL <> 0 THEN
        V_PERCENT := P_XRAY * 100 / P_TOTAL;
        RETURN (V_PERCENT);
      ELSE
        RETURN(0);
      END IF;
    END;

    FUNCTION ARD_SPSS8959 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB
    IS
        retVal                 CLOB;
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_p_start_date         DATE := TO_DATE (TRIM (P_PARAMETER2), 'YYYY-MM-MI');   -- Hijri, as the RDF P_START_DATE
        v_p_end_date           DATE := TO_DATE (TRIM (P_PARAMETER3), 'YYYY-MM-MI');
        v_select1              NUMBER := NVL (TO_NUMBER (TRIM (P_PARAMETER4)), 0);
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER5;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER6;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1_SEC1
        v_title                VARCHAR2 (500);   -- CF_TIT
        v_cp_1                 NUMBER := 0;      -- CP_1
        v_total                NUMBER;           -- CF_TOTAL_CNTNR
        v_xray                 NUMBER;           -- CF_XRAY_CNTNR
        v_cs_1                 NUMBER := 0;      -- CS_1 sum CF_TOTAL_CNTNR
        v_cs_2                 NUMBER := 0;      -- CS_2 sum CF_OTHER_CNTNR
        v_cs_3                 NUMBER := 0;      -- CS_3 sum CF_XRAY_CNTNR
    BEGIN
        DBMS_LOB.createtemporary (retVal, TRUE);

        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        v_title := CF_TITFormula (v_select1);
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
      <p style="text-align:center;margin:2px;"><span style="color:#0e0f50;font-size:12px;">' || APEX_ESCAPE.HTML (v_title) || '</span></p>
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

        dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>م</th><th>التاريخ</th><th>الحاويات الكلية</th><th>حاويات الفحص بالأشعة</th><th>حاويات التفريغ</th><th>نسبة حاويات الفحص للكل</th></tr></thead><tbody>');
        FOR q IN (SELECT DISTINCT CLRNC_DT
FROM DCLTN_GATE_TRANS
WHERE CLRNC_DT>=v_p_start_date
AND CLRNC_DT <=v_p_end_date)
        LOOP
            v_cp_1  := v_cp_1 + 1;   -- CF_1Formula: :CP_1 := NVL(:CP_1, 0) + 1
            v_total := CF_IMP_TOTAL_CNTNRFORMULA (q.CLRNC_DT, v_select1) + CF_EXP_TOTAL_CNTNRFormula (q.CLRNC_DT, v_select1);
            v_xray  := CF_IMP_XRAY_CNTNRFormula (q.CLRNC_DT, v_select1) + CF_EXP_XRAY_CNTNR (q.CLRNC_DT, v_select1);
            v_cs_1  := v_cs_1 + v_total;
            v_cs_2  := v_cs_2 + (v_total - v_xray);
            v_cs_3  := v_cs_3 + v_xray;
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (TO_CHAR (v_cp_1)) || HTML_CELL (TO_CHAR (q.CLRNC_DT, 'MI-MM-YYYY'))
                || HTML_CELL (TO_CHAR (v_total)) || HTML_CELL (TO_CHAR (v_xray)) || HTML_CELL (TO_CHAR (v_total - v_xray))
                || HTML_CELL (TRIM (TO_CHAR (CF_PERCENTFormula (v_xray, v_total), '99999999990D00')) || '%') || '</tr>');
        END LOOP;
        dbms_lob.append (retVal, '<tr style="font-weight:bold;">' || HTML_CELL ('المجموع') || HTML_CELL (NULL)
            || HTML_CELL (TO_CHAR (v_cs_1)) || HTML_CELL (TO_CHAR (v_cs_3)) || HTML_CELL (TO_CHAR (v_cs_2))
            || HTML_CELL (TRIM (TO_CHAR (CF_PERCENTFormula (v_cs_3, v_cs_1), '99999999990D00')) || '%') || '</tr>');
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
    END ARD_SPSS8959;
END SPSS8959_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8959_ARD FOR LIB_APX_USR.SPSS8959_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8959_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8959_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8959_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8959_ARD TO CUSTOMS;
