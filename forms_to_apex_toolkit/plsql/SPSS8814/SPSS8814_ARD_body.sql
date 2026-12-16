-- =============================================================================
-- Package body: SPSS8814_ARD   (matches SPSS8814_ARD_spec.sql)   Version: 001
-- Layout of SPSS8814.rdf (landscape, right to left):
--   margin : port name, الرقم / التاريخ / الموافق, title MODULE_NAME + CF_date, footer report number + dates
--   table  : البوابة | التاريخ | عدد الحاويات | الوزن
--            one row per G_GATE_NBR x G_CLRNC_DT0 (F_1 gate name, F_2 MI-MM-RRRR, CS_11, CS_2); last row الإجمالي (CS_1, CS_3)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8814_ARD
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

    FUNCTION ARD_SPSS8814 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB
    IS
        retVal                 CLOB;
        v_p_port_cd            VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_start_dt             DATE := TO_DATE (TRIM (P_PARAMETER2), 'YYYY-MM-MI');   -- Hijri, as the RDF START_DT
        v_end_dt               DATE := TO_DATE (TRIM (P_PARAMETER3), 'YYYY-MM-MI');
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER4;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER5;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1 (GET_PORT_NAME)
        v_title                VARCHAR2 (500);   -- CF_date
        v_day                  DATE;             -- CLRNC_DT0
        v_gate_nbr             NUMBER;           -- GATE_NBR
        v_gate_name            VARCHAR2 (200);   -- CF_gate_name
        v_cs_11                NUMBER; v_cs_2 NUMBER;
        v_cs_1                 NUMBER := 0; v_cs_3 NUMBER;
    BEGIN
        DBMS_LOB.createtemporary (retVal, TRUE);

        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_port_cd);
        IF v_start_dt <> v_end_dt THEN   -- CF_dateFormula
            v_title := ' خلال الفترة من : ' || TO_CHAR (v_start_dt, 'MI-MM-RRRR') || ' إلى: ' || TO_CHAR (v_end_dt, 'MI-MM-RRRR');
        ELSE
            v_title := ' بتاريخ ' || TO_CHAR (v_start_dt, 'MI-MM-RRRR');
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

        dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>البوابة</th><th>التاريخ</th>'
            || '<th>عدد الحاويات</th><th>الوزن</th></tr></thead><tbody>');
        -- G_GATE_NBR > G_CLRNC_DT0 (Q_2)
        FOR d IN (SELECT DISTINCT dgt.clrnc_dt clrnc_dt0, gate_nbr
                    FROM dcltn_gate_trans dgt
                   WHERE dgt.port_cd = v_p_port_cd AND dgt.clrnc_dt BETWEEN v_start_dt AND v_end_dt
                ORDER BY gate_nbr, clrnc_dt0)
        LOOP
            v_day := d.clrnc_dt0;
            v_gate_nbr := d.gate_nbr;
            SELECT NVL (SUM (sum_isn11), 0) INTO v_cs_11 FROM (--=====================================================الحاويات=============================================================
 SELECT

            GATE_NBR,--CLRNC_DT2 CLRNC_DT11
            CLRNC_DT2 CLRNC_DT11 ,
            COUNT( * ) SUM_ISN11--,
--sum(CLRD_WT) sum_CLRD_WT
FROM
   (
    SELECT distinct
                    MIN (DGT.CLRNC_DT) CLRNC_DT2,
                   L_VBI.CNTNR_SEQ CNTNR,
                   L_VBI.PORT_CD, L_VBI.MFST_TYPE, L_VBI.MFST_NBR, L_VBI.MFST_DT, L_VBI.BL_SEQ, L_VBI.ITEM_SEQ,
                   DGT.GATE_NBR --,
--DGT.CLRD_WT

FROM
----------
  SEA_DLVY_ORDERS SDO,
  VSSL_BL_ITEMS L_VBI,
  SEA_DLVY_ITEMS SDI,
  DECLARATIONS DCLTN,
   DCLTN_GATE_TRANS DGT
  ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
 WHERE
    DGT.PORT_CD=v_p_port_cd  AND
 --   GATE_NBR in (6,3) and 
    DCLTN.PORT_CD   =DGT.PORT_CD   AND

    DCLTN.DCLTN_ISN=DGT.DCLTN_ISN AND
 

    SDO.PORT_CD       = DCLTN.PORT_CD    AND
    SDO.DCLTN_ISN    = DCLTN.DCLTN_ISN AND

    SDI.PORT_CD                =  SDO.PORT_CD               AND
    SDI.SHPG_AGNT_NBR =  SDO.SHPG_AGNT_NBR AND
    SDI.DO_NBR                  =  SDO.DO_NBR                 AND
    SDI.DO_ISS_DT             =  SDO.DO_ISS_DT            AND

    L_VBI.PORT_CD      = SDI.MFST_PORT_CD  AND
    L_VBI.MFST_TYPE  = SDI.MFST_TYPE          AND
    L_VBI.MFST_DT      = SDI.MFST_DT               AND
    L_VBI.MFST_NBR   = SDI.MFST_NBR             AND
    L_VBI.BL_SEQ         = SDI.BL_SEQ                  AND
    L_VBI.ITEM_SEQ     = SDI.ITEM_SEQ             AND
    L_VBI.CNTNR_SEQ IS NOT NULL                  AND

EXISTS
(
 SELECT  1  FROM DCLTN_GATE_TRANS DGT1 WHERE
 DGT1.CLRNC_DT                      =v_day                             AND
(
   (DGT1.DGT_TYPE =1  AND  
                                   DGT1.PORT_CD                        = dcltn.PORT_CD                          AND
                                   DGT1.DCLTN_ISN                     =dcltn.DCLTN_ISN                 --       AND
                        --           DGT1.CLRNC_DT BETWEEN :START_DT AND :END_DT 
  )

OR 
  (
        
                                        --              DGT1.CLRNC_DT BETWEEN :START_DT AND :END_DT      AND
                                                      DGT1.PORT_CD                        = SDO.PORT_CD                     AND
                                                      DGT1.DCLTN_ISN                     =SDO.DCLTN_ISN                   AND
                                                      DGT1.SEA_SHPG_AGNT_NBR =SDO.SHPG_AGNT_NBR      AND   
                                                      DGT1.SEA_DLVY_NBR             = SDO.DO_NBR                      AND
                                                      DGT1.SEA_DLVY_DT                = SDO.DO_ISS_DT                  AND    
                                                      DGT1.DGT_TYPE = 2
  )
OR
  (
    
                               --                     DGT1.CLRNC_DT BETWEEN :START_DT AND :END_DT          AND
                                                    DGT1.PORT_CD                        =   SDO.PORT_CD                       AND      
                                                    DGT1.DCLTN_ISN                     =   SDO.DCLTN_ISN                    AND          
                                                    DGT1.SEA_SHPG_AGNT_NBR=  SDO.SHPG_AGNT_NBR         AND
                                                    DGT1.SEA_DLVY_NBR             =  SDO.DO_NBR                         AND
                                                    DGT1.SEA_DLVY_DT                =  SDO.DO_ISS_DT                    AND
                                                    DGT1.DGT_TYPE                      =  3                                               AND
                                                    DGT1.SEA_ITEM_SEQ              =  SDI.PRCSD_ITEM_SEQ
  )
---------------------------------
)
)
GROUP BY DGT.gate_nbr,L_VBI.CNTNR_SEQ ,
                   L_VBI.PORT_CD, 
                   L_VBI.MFST_TYPE, 
                   L_VBI.MFST_NBR, 
                   L_VBI.MFST_DT, 
                   L_VBI.BL_SEQ, 
                   L_VBI.ITEM_SEQ  --,DGT.CLRD_WT

        )                   
                                           GROUP BY GATE_NBR, CLRNC_DT2) WHERE gate_nbr = v_gate_nbr AND clrnc_dt11 = v_day;
            SELECT SUM (sum_clrd_wt) INTO v_cs_2 FROM (--=====================================================الحاويات=============================================================
 SELECT

            GATE_NBR,
            CLRNC_DT2 CLRNC_DT11 ,
            sum(CLRD_WT) sum_CLRD_WT
FROM
   (



   SELECT distinct
                    DGT.CLRNC_DT CLRNC_DT2,
                   DGT.GATE_NBR ,
                   DGT.CLRD_WT CLRD_WT

FROM
----------
  SEA_DLVY_ORDERS SDO,
  VSSL_BL_ITEMS L_VBI,
  SEA_DLVY_ITEMS SDI,
  DECLARATIONS DCLTN,
   DCLTN_GATE_TRANS DGT
  ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
 WHERE
    DGT.PORT_CD=v_p_port_cd  AND
--    GATE_NBR in (6,3) and 
    DCLTN.PORT_CD   =DGT.PORT_CD   AND

    DCLTN.DCLTN_ISN=DGT.DCLTN_ISN AND
  
    SDO.PORT_CD       = DCLTN.PORT_CD    AND
    SDO.DCLTN_ISN    = DCLTN.DCLTN_ISN AND

    SDI.PORT_CD                =  SDO.PORT_CD               AND
    SDI.SHPG_AGNT_NBR =  SDO.SHPG_AGNT_NBR AND
    SDI.DO_NBR                  =  SDO.DO_NBR                 AND
    SDI.DO_ISS_DT             =  SDO.DO_ISS_DT            AND

    L_VBI.PORT_CD      = SDI.MFST_PORT_CD  AND
    L_VBI.MFST_TYPE  = SDI.MFST_TYPE          AND
    L_VBI.MFST_DT      = SDI.MFST_DT               AND
    L_VBI.MFST_NBR   = SDI.MFST_NBR             AND
    L_VBI.BL_SEQ         = SDI.BL_SEQ                  AND
    L_VBI.ITEM_SEQ     = SDI.ITEM_SEQ             AND
    L_VBI.CNTNR_SEQ IS NOT NULL                  AND

EXISTS
(
 SELECT  1  FROM DCLTN_GATE_TRANS DGT1 WHERE
 DGT1.CLRNC_DT                      =v_day                             AND

                                                    DGT1.PORT_CD                        =   SDO.PORT_CD                       AND      
                                                    DGT1.DCLTN_ISN                     =   SDO.DCLTN_ISN                    AND          
                                                    DGT1.SEA_SHPG_AGNT_NBR=  SDO.SHPG_AGNT_NBR         AND
                                                    DGT1.SEA_DLVY_NBR             =  SDO.DO_NBR                         AND
                                                    DGT1.SEA_DLVY_DT                =  SDO.DO_ISS_DT                    AND
                                                    DGT1.DGT_TYPE                      =  3                                               AND
                                                    DGT1.SEA_ITEM_SEQ              =  SDI.PRCSD_ITEM_SEQ
)
---------------------------------------------------------------------------------------------------------------------------------------------------------------------------

UNION


   SELECT distinct
                   DGT.CLRNC_DT CLRNC_DT2,
                   DGT.GATE_NBR ,
                   SDI.DLVRD_WT DLVRD_WT

FROM
----------
  SEA_DLVY_ORDERS SDO,
  VSSL_BL_ITEMS L_VBI,
  SEA_DLVY_ITEMS SDI,
  DECLARATIONS DCLTN,
   DCLTN_GATE_TRANS DGT
-----------
 WHERE
    DGT.PORT_CD=v_p_port_cd  AND
 --   GATE_NBR in (6,3) and 
    DCLTN.PORT_CD   =DGT.PORT_CD   AND

    DCLTN.DCLTN_ISN=DGT.DCLTN_ISN AND
  
    SDO.PORT_CD       = DCLTN.PORT_CD    AND
    SDO.DCLTN_ISN    = DCLTN.DCLTN_ISN AND

    SDI.PORT_CD                =  SDO.PORT_CD               AND
    SDI.SHPG_AGNT_NBR =  SDO.SHPG_AGNT_NBR AND
    SDI.DO_NBR                  =  SDO.DO_NBR                 AND
    SDI.DO_ISS_DT             =  SDO.DO_ISS_DT            AND

    L_VBI.PORT_CD      = SDI.MFST_PORT_CD  AND
    L_VBI.MFST_TYPE  = SDI.MFST_TYPE          AND
    L_VBI.MFST_DT      = SDI.MFST_DT               AND
    L_VBI.MFST_NBR   = SDI.MFST_NBR             AND
    L_VBI.BL_SEQ         = SDI.BL_SEQ                  AND
    L_VBI.ITEM_SEQ     = SDI.ITEM_SEQ             AND
    L_VBI.CNTNR_SEQ IS NOT NULL                  AND

EXISTS
(
 SELECT  1  FROM DCLTN_GATE_TRANS DGT1 WHERE
 DGT1.CLRNC_DT                      =v_day                             AND
(
   (
      DGT1.DGT_TYPE =1  AND  
      DGT1.PORT_CD                        = dcltn.PORT_CD                          AND
      DGT1.DCLTN_ISN                     =dcltn.DCLTN_ISN                
  )

OR 
  (
        
                                                      DGT1.PORT_CD                        = SDO.PORT_CD                     AND
                                                      DGT1.DCLTN_ISN                     =SDO.DCLTN_ISN                   AND
                                                      DGT1.SEA_SHPG_AGNT_NBR =SDO.SHPG_AGNT_NBR      AND   
                                                      DGT1.SEA_DLVY_NBR             = SDO.DO_NBR                      AND
                                                      DGT1.SEA_DLVY_DT                = SDO.DO_ISS_DT                  AND    
                                                      DGT1.DGT_TYPE = 2
  )



)
)

---------------------------------------------------------------------------------------------------------------------------------------------------------------------------








        )                   
                                           GROUP BY GATE_NBR, CLRNC_DT2) WHERE gate_nbr = v_gate_nbr AND clrnc_dt11 = v_day;
            v_cs_1 := v_cs_1 + v_cs_11;
            IF v_cs_2 IS NOT NULL THEN v_cs_3 := NVL (v_cs_3, 0) + v_cs_2; END IF;
            IF v_gate_nbr IS NOT NULL THEN   -- R_1FormatTrigger
                BEGIN   -- CF_gate_nameFormula
                    SELECT gate_name INTO v_gate_name FROM customs.port_gates
                     WHERE port_cd = v_p_port_cd AND gate_nbr = v_gate_nbr;
                EXCEPTION
                    WHEN OTHERS THEN v_gate_name := NULL;
                END;
                dbms_lob.append (retVal, '<tr>' || HTML_CELL (v_gate_name) || HTML_CELL (TO_CHAR (v_day, 'MI-MM-RRRR'))
                    || HTML_CELL (TO_CHAR (v_cs_11)) || HTML_CELL (TO_CHAR (v_cs_2)) || '</tr>');
            END IF;
        END LOOP;
        -- الإجمالي + CS_1 / CS_3
        dbms_lob.append (retVal, '<tr>' || HTML_CELL ('الإجمالي', 'color:#0e0f50;font-weight:bold;') || HTML_CELL (NULL)
            || HTML_CELL (TO_CHAR (v_cs_1), 'font-weight:bold;') || HTML_CELL (TO_CHAR (v_cs_3), 'font-weight:bold;')
            || '</tr></tbody></table>');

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
    END ARD_SPSS8814;
END SPSS8814_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8814_ARD FOR LIB_APX_USR.SPSS8814_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8814_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8814_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8814_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8814_ARD TO CUSTOMS;
