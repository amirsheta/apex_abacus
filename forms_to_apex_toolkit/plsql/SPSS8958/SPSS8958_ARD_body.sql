-- =============================================================================
-- Package body: SPSS8958_ARD   (matches SPSS8958_ARD_spec.sql)   Version: 001
-- Layout of SPSS8958.rdf (landscape, right to left):
--   margin : port name, title P_MODULE_NAME + V_DATE, report number / date + page
--   G_USER_ID: رقم البيان، تاريخ البيان، اسم المستورد، نوع البيان، اسم المخلص، عدد حاويات البيان، فحص اشعة فقط، تفريغ، لم ينتهي فحصها، باب ثم اشعة، تفريغ ثم اشعة
--   G_INSPCT_ACTN_DATE: م, تاريخ الإختيار للفحص, رقم الحاوية, وصف البضاعة, اسم الموظف الذي قام بالإختيار
--   M_1: إجمالي التقرير (عدد البيانات، الحاويات، فحص اشعة فقط، تفريغ فقط، لم ينتهي فحصها، باب ثم اشعة، تفريغ ثم اشعة)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8958_ARD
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

    -- CF_CHOOSEN_CNTNRSFormula (RDF formula, binds -> parameters)
    FUNCTION CF_CHOOSEN_CNTNRSFormula (P_DCLTN_PORT_CD NUMBER, P_DCLTN_ISN NUMBER) RETURN NUMBER IS
    V_COUNT   NUMBER(10);
    begin
      SELECT COUNT(DISTINCT VC.CNTNR_MRK)

    INTO V_COUNT
    FROM
    VSSL_CNTNRS VC,

    VSSL_BL_ITEMS VBI,
    SEA_DLVY_ITEMS SDI,
    SEA_DLVY_ORDERS SDO,
    DECLARATIONS D

    WHERE

    VBI.PORT_CD     =VC.PORT_CD         AND
    VBI.MFST_TYPE =VC.MFST_TYPE     AND
    VBI.MFST_NBR   =VC.MFST_NBR      AND
    VBI.MFST_DT      =VC.MFST_DT        AND
    VBI.CNTNR_SEQ =VC.CNTNR_SEQ  AND

        VBI.PORT_CD      = SDI.MFST_PORT_CD  AND
        VBI.MFST_TYPE  = SDI.MFST_TYPE          AND
        VBI.MFST_DT      = SDI.MFST_DT               AND
        VBI.MFST_NBR   = SDI.MFST_NBR             AND
        VBI.BL_SEQ         = SDI.BL_SEQ                  AND
        VBI.ITEM_SEQ     = SDI.ITEM_SEQ             AND

        SDI.PORT_CD                =  SDO.PORT_CD               AND
        SDI.SHPG_AGNT_NBR =  SDO.SHPG_AGNT_NBR AND
        SDI.DO_NBR                  =  SDO.DO_NBR                 AND
        SDI.DO_ISS_DT             =  SDO.DO_ISS_DT            AND

        SDO.PORT_CD    = D.PORT_CD                   AND
        SDO.DCLTN_ISN = D.DCLTN_ISN                AND

        D.PORT_CD      = P_DCLTN_PORT_CD AND
        D.DCLTN_ISN    = P_DCLTN_ISN          AND
         VBI.CNTNR_SEQ IS NOT NULL
        ;

    RETURN(V_COUNT);

    end;

    -- CF_CHOOSEN_CNFormula (RDF formula, binds -> parameters)
    FUNCTION CF_CHOOSEN_CNFormula (P_P_CURR_PORT_CD NUMBER, P_DCLTN_ISN NUMBER) RETURN NUMBER IS
    V_CNT NUMBER(10);
    begin
    		select count(*)
    		INTO V_CNT
    		from
    (
    SELECT

    distinct
    VI.PORT_CD,VI.MFST_TYPE,VI.MFST_NBR,VI.MFST_DT,VI.CNTNR_SEQ



    --SELECT COUNT(DISTINCT (VI.PORT_CD,VI.MFST_TYPE,VI.MFST_NBR,VI.MFST_DT,VI.CNTNR_SEQ))
    --INTO V_CNT
    FROM
    VSSL_CNTNRS VC,
    VSSL_CNTNR_INSPCTS VI,
    VSSL_BL_ITEMS VBI,
    SEA_DLVY_ITEMS SDI,
    SEA_DLVY_ORDERS SDO,
    DECLARATIONS D
    WHERE

    VI.PORT_CD     =VC.PORT_CD         AND
    VI.MFST_TYPE =VC.MFST_TYPE     AND
    VI.MFST_NBR   =VC.MFST_NBR      AND
    VI.MFST_DT      =VC.MFST_DT        AND
    VI.CNTNR_SEQ =VC.CNTNR_SEQ  AND

    VBI.PORT_CD     =VC.PORT_CD         AND
    VBI.MFST_TYPE =VC.MFST_TYPE     AND
    VBI.MFST_NBR   =VC.MFST_NBR      AND
    VBI.MFST_DT      =VC.MFST_DT        AND
    VBI.CNTNR_SEQ =VC.CNTNR_SEQ  AND

        VBI.PORT_CD      = SDI.MFST_PORT_CD  AND
        VBI.MFST_TYPE  = SDI.MFST_TYPE          AND
        VBI.MFST_DT      = SDI.MFST_DT               AND
        VBI.MFST_NBR   = SDI.MFST_NBR             AND
        VBI.BL_SEQ         = SDI.BL_SEQ                  AND
        VBI.ITEM_SEQ     = SDI.ITEM_SEQ             AND

        SDI.PORT_CD                =  SDO.PORT_CD               AND
        SDI.SHPG_AGNT_NBR =  SDO.SHPG_AGNT_NBR AND
        SDI.DO_NBR                  =  SDO.DO_NBR                 AND
        SDI.DO_ISS_DT             =  SDO.DO_ISS_DT            AND

        SDO.PORT_CD    = D.PORT_CD                   AND
        SDO.DCLTN_ISN = D.DCLTN_ISN                AND

    (   D.PORT_CD       = P_P_CURR_PORT_CD ) AND
        D.DCLTN_ISN     = P_DCLTN_ISN          AND

        VBI.CNTNR_SEQ IS NOT NULL                  AND
          VI.INSPCT_ACTN_CD =5 AND VI.INSPCT_RESULT_CD=9  --ONLY X-RAY
          );
    RETURN(V_CNT);
    end;

    -- CF_UNLD_CNTRSFormula (RDF formula, binds -> parameters)
    FUNCTION CF_UNLD_CNTRSFormula (P_P_CURR_PORT_CD NUMBER, P_DCLTN_ISN NUMBER) RETURN NUMBER IS
    V_CNT NUMBER(10);
    begin
      SELECT
    COUNT(DISTINCT VC.CNTNR_MRK)
    INTO V_CNT
    FROM
    VSSL_CNTNRS VC,
    VSSL_BL_ITEMS   VBI,
    SEA_DLVY_ITEMS  SDI,
    SEA_DLVY_ORDERS SDO,
    DECLARATIONS    D

    WHERE

    VBI.PORT_CD   =VC.PORT_CD    AND
    VBI.MFST_TYPE =VC.MFST_TYPE  AND
    VBI.MFST_NBR  =VC.MFST_NBR   AND
    VBI.MFST_DT   =VC.MFST_DT    AND
    VBI.CNTNR_SEQ =VC.CNTNR_SEQ  AND

        VBI.PORT_CD    = SDI.MFST_PORT_CD  AND
        VBI.MFST_TYPE  = SDI.MFST_TYPE     AND
        VBI.MFST_DT    = SDI.MFST_DT       AND
        VBI.MFST_NBR   = SDI.MFST_NBR      AND
        VBI.BL_SEQ     = SDI.BL_SEQ        AND
        VBI.ITEM_SEQ   = SDI.ITEM_SEQ      AND

        SDI.PORT_CD       =  SDO.PORT_CD       AND
        SDI.SHPG_AGNT_NBR =  SDO.SHPG_AGNT_NBR AND
        SDI.DO_NBR        =  SDO.DO_NBR        AND
        SDI.DO_ISS_DT     =  SDO.DO_ISS_DT     AND

        SDO.PORT_CD   = D.PORT_CD              AND
        SDO.DCLTN_ISN = D.DCLTN_ISN            AND

        D.PORT_CD     = P_P_CURR_PORT_CD AND
        D.DCLTN_ISN   = P_DCLTN_ISN      AND
         VBI.CNTNR_SEQ IS NOT NULL
        AND
    (VC.PORT_CD,VC.MFST_TYPE,VC.MFST_NBR,VC.MFST_DT,VC.CNTNR_SEQ)
    NOT IN
    (

    SELECT
    DISTINCT
    VC.PORT_CD,VC.MFST_TYPE,VC.MFST_NBR,VC.MFST_DT,VC.CNTNR_SEQ

    FROM
    VSSL_CNTNRS VC,
    VSSL_CNTNR_INSPCTS VI,
    VSSL_BL_ITEMS VBI,
    SEA_DLVY_ITEMS SDI,
    SEA_DLVY_ORDERS SDO,
    DECLARATIONS D

    WHERE

    VI.PORT_CD     =VC.PORT_CD         AND
    VI.MFST_TYPE =VC.MFST_TYPE     AND
    VI.MFST_NBR   =VC.MFST_NBR      AND
    VI.MFST_DT      =VC.MFST_DT        AND
    VI.CNTNR_SEQ =VC.CNTNR_SEQ  AND

    VBI.PORT_CD     =VC.PORT_CD         AND
    VBI.MFST_TYPE =VC.MFST_TYPE     AND
    VBI.MFST_NBR   =VC.MFST_NBR      AND
    VBI.MFST_DT      =VC.MFST_DT        AND
    VBI.CNTNR_SEQ =VC.CNTNR_SEQ  AND

        VBI.PORT_CD      = SDI.MFST_PORT_CD  AND
        VBI.MFST_TYPE  = SDI.MFST_TYPE          AND
        VBI.MFST_DT      = SDI.MFST_DT               AND
        VBI.MFST_NBR   = SDI.MFST_NBR             AND
        VBI.BL_SEQ         = SDI.BL_SEQ                  AND
        VBI.ITEM_SEQ     = SDI.ITEM_SEQ             AND

        SDI.PORT_CD                =  SDO.PORT_CD               AND
        SDI.SHPG_AGNT_NBR =  SDO.SHPG_AGNT_NBR AND
        SDI.DO_NBR                  =  SDO.DO_NBR                 AND
        SDI.DO_ISS_DT             =  SDO.DO_ISS_DT            AND

        SDO.PORT_CD    = D.PORT_CD                   AND
        SDO.DCLTN_ISN = D.DCLTN_ISN                AND

        D.PORT_CD      = P_P_CURR_PORT_CD AND
        D.DCLTN_ISN   = P_DCLTN_ISN          AND
         VBI.CNTNR_SEQ IS NOT NULL                  AND
          VI.INSPCT_ACTN_CD =5
    );
    RETURN(V_CNT);
    end;

    -- CF_CHOOSEN_DOORFormula (RDF formula, binds -> parameters)
    FUNCTION CF_CHOOSEN_DOORFormula (P_P_CURR_PORT_CD NUMBER, P_DCLTN_ISN NUMBER) RETURN NUMBER IS
    V_CNT NUMBER(10);
    begin
    		select count(*)
    		INTO V_CNT
    		from
    (
    SELECT

    distinct
    VI.PORT_CD,VI.MFST_TYPE,VI.MFST_NBR,VI.MFST_DT,VI.CNTNR_SEQ



    --SELECT COUNT(DISTINCT (VI.PORT_CD,VI.MFST_TYPE,VI.MFST_NBR,VI.MFST_DT,VI.CNTNR_SEQ))
    --INTO V_CNT
    FROM
    VSSL_CNTNRS VC,
    VSSL_CNTNR_INSPCTS VI,
    VSSL_BL_ITEMS VBI,
    SEA_DLVY_ITEMS SDI,
    SEA_DLVY_ORDERS SDO,
    DECLARATIONS D
    WHERE

    VI.PORT_CD     =VC.PORT_CD         AND
    VI.MFST_TYPE =VC.MFST_TYPE     AND
    VI.MFST_NBR   =VC.MFST_NBR      AND
    VI.MFST_DT      =VC.MFST_DT        AND
    VI.CNTNR_SEQ =VC.CNTNR_SEQ  AND

    VBI.PORT_CD     =VC.PORT_CD         AND
    VBI.MFST_TYPE =VC.MFST_TYPE     AND
    VBI.MFST_NBR   =VC.MFST_NBR      AND
    VBI.MFST_DT      =VC.MFST_DT        AND
    VBI.CNTNR_SEQ =VC.CNTNR_SEQ  AND

        VBI.PORT_CD      = SDI.MFST_PORT_CD  AND
        VBI.MFST_TYPE  = SDI.MFST_TYPE          AND
        VBI.MFST_DT      = SDI.MFST_DT               AND
        VBI.MFST_NBR   = SDI.MFST_NBR             AND
        VBI.BL_SEQ         = SDI.BL_SEQ                  AND
        VBI.ITEM_SEQ     = SDI.ITEM_SEQ             AND

        SDI.PORT_CD                =  SDO.PORT_CD               AND
        SDI.SHPG_AGNT_NBR =  SDO.SHPG_AGNT_NBR AND
        SDI.DO_NBR                  =  SDO.DO_NBR                 AND
        SDI.DO_ISS_DT             =  SDO.DO_ISS_DT            AND

        SDO.PORT_CD    = D.PORT_CD                   AND
        SDO.DCLTN_ISN = D.DCLTN_ISN                AND

    (   D.PORT_CD       = P_P_CURR_PORT_CD ) AND
        D.DCLTN_ISN     = P_DCLTN_ISN          AND

        VBI.CNTNR_SEQ IS NOT NULL                  AND
          VI.INSPCT_ACTN_CD =5 AND VI.INSPCT_RESULT_CD=7 --DOOR AND X-RAY
          );
    RETURN(V_CNT);
    end;

    -- CF_CHOOSEN_MANUL_XRAYFormula (RDF formula, binds -> parameters)
    FUNCTION CF_CHOOSEN_MANUL_XRAYFormula (P_P_CURR_PORT_CD NUMBER, P_DCLTN_ISN NUMBER) RETURN NUMBER IS
    V_CNT NUMBER(10);
    begin
    		select count(*)
    		INTO V_CNT
    		from
    (
    SELECT

    distinct
    VI.PORT_CD,VI.MFST_TYPE,VI.MFST_NBR,VI.MFST_DT,VI.CNTNR_SEQ



    --SELECT COUNT(DISTINCT (VI.PORT_CD,VI.MFST_TYPE,VI.MFST_NBR,VI.MFST_DT,VI.CNTNR_SEQ))
    --INTO V_CNT
    FROM
    VSSL_CNTNRS VC,
    VSSL_CNTNR_INSPCTS VI,
    VSSL_BL_ITEMS VBI,
    SEA_DLVY_ITEMS SDI,
    SEA_DLVY_ORDERS SDO,
    DECLARATIONS D
    WHERE

    VI.PORT_CD     =VC.PORT_CD         AND
    VI.MFST_TYPE =VC.MFST_TYPE     AND
    VI.MFST_NBR   =VC.MFST_NBR      AND
    VI.MFST_DT      =VC.MFST_DT        AND
    VI.CNTNR_SEQ =VC.CNTNR_SEQ  AND

    VBI.PORT_CD     =VC.PORT_CD         AND
    VBI.MFST_TYPE =VC.MFST_TYPE     AND
    VBI.MFST_NBR   =VC.MFST_NBR      AND
    VBI.MFST_DT      =VC.MFST_DT        AND
    VBI.CNTNR_SEQ =VC.CNTNR_SEQ  AND

        VBI.PORT_CD      = SDI.MFST_PORT_CD  AND
        VBI.MFST_TYPE  = SDI.MFST_TYPE          AND
        VBI.MFST_DT      = SDI.MFST_DT               AND
        VBI.MFST_NBR   = SDI.MFST_NBR             AND
        VBI.BL_SEQ         = SDI.BL_SEQ                  AND
        VBI.ITEM_SEQ     = SDI.ITEM_SEQ             AND

        SDI.PORT_CD                =  SDO.PORT_CD               AND
        SDI.SHPG_AGNT_NBR =  SDO.SHPG_AGNT_NBR AND
        SDI.DO_NBR                  =  SDO.DO_NBR                 AND
        SDI.DO_ISS_DT             =  SDO.DO_ISS_DT            AND

        SDO.PORT_CD    = D.PORT_CD                   AND
        SDO.DCLTN_ISN = D.DCLTN_ISN                AND

    (   D.PORT_CD       = P_P_CURR_PORT_CD ) AND
        D.DCLTN_ISN     = P_DCLTN_ISN          AND

        VBI.CNTNR_SEQ IS NOT NULL                  AND
          VI.INSPCT_ACTN_CD =5 AND VI.INSPCT_RESULT_CD=8  --MANUAL AND X-RAY
          );
    RETURN(V_CNT);
    end;

    -- CF_2Formula (RDF formula, binds -> parameters)
    FUNCTION CF_2Formula (P_P_CURR_PORT_CD NUMBER, P_DCLTN_ISN NUMBER) RETURN NUMBER IS
    V_CNT NUMBER(10);
    begin
    		select count(*)
    		INTO V_CNT
    		from
    (
    SELECT

    distinct
    VI.PORT_CD,VI.MFST_TYPE,VI.MFST_NBR,VI.MFST_DT,VI.CNTNR_SEQ



    --SELECT COUNT(DISTINCT (VI.PORT_CD,VI.MFST_TYPE,VI.MFST_NBR,VI.MFST_DT,VI.CNTNR_SEQ))
    --INTO V_CNT
    FROM
    VSSL_CNTNRS VC,
    VSSL_CNTNR_INSPCTS VI,
    VSSL_BL_ITEMS VBI,
    SEA_DLVY_ITEMS SDI,
    SEA_DLVY_ORDERS SDO,
    DECLARATIONS D
    WHERE

    VI.PORT_CD     =VC.PORT_CD         AND
    VI.MFST_TYPE =VC.MFST_TYPE     AND
    VI.MFST_NBR   =VC.MFST_NBR      AND
    VI.MFST_DT      =VC.MFST_DT        AND
    VI.CNTNR_SEQ =VC.CNTNR_SEQ  AND

    VBI.PORT_CD     =VC.PORT_CD         AND
    VBI.MFST_TYPE =VC.MFST_TYPE     AND
    VBI.MFST_NBR   =VC.MFST_NBR      AND
    VBI.MFST_DT      =VC.MFST_DT        AND
    VBI.CNTNR_SEQ =VC.CNTNR_SEQ  AND

        VBI.PORT_CD      = SDI.MFST_PORT_CD  AND
        VBI.MFST_TYPE  = SDI.MFST_TYPE          AND
        VBI.MFST_DT      = SDI.MFST_DT               AND
        VBI.MFST_NBR   = SDI.MFST_NBR             AND
        VBI.BL_SEQ         = SDI.BL_SEQ                  AND
        VBI.ITEM_SEQ     = SDI.ITEM_SEQ             AND

        SDI.PORT_CD                =  SDO.PORT_CD               AND
        SDI.SHPG_AGNT_NBR =  SDO.SHPG_AGNT_NBR AND
        SDI.DO_NBR                  =  SDO.DO_NBR                 AND
        SDI.DO_ISS_DT             =  SDO.DO_ISS_DT            AND

        SDO.PORT_CD    = D.PORT_CD                   AND
        SDO.DCLTN_ISN = D.DCLTN_ISN                AND

    (   D.PORT_CD       = P_P_CURR_PORT_CD ) AND
        D.DCLTN_ISN     = P_DCLTN_ISN          AND

        VBI.CNTNR_SEQ IS NOT NULL                  AND
          VI.INSPCT_ACTN_CD =5

         AND  not exists (

    SELECT 1  FROM VSSL_CNTNR_INSPCTS VI2 WHERE
                                      VI2.PORT_CD                 =VI.PORT_CD           AND
                                      VI2.MFST_TYPE             =VI.MFST_TYPE       AND
                                      VI2.MFST_NBR               =VI.MFST_NBR        AND
                                      VI2.MFST_DT                  =VI.MFST_DT          AND
                                      VI2.CNTNR_SEQ             =VI.CNTNR_SEQ
                                      and VI2.INSPCT_ACTN_CD    NOT IN ( 5 ,0)
                                       ));
    RETURN(V_CNT);
    end;

    FUNCTION ARD_SPSS8958 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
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
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_start_dt             DATE := TO_DATE (TRIM (P_PARAMETER2), 'YYYY-MM-MI');   -- Hijri, as the RDF START_DT
        v_end_dt               DATE := TO_DATE (TRIM (P_PARAMETER3), 'YYYY-MM-MI');
        v_p_dcltn_isn          VARCHAR2 (100) := TRIM (P_PARAMETER4);
        v_p_lic_type           VARCHAR2 (100) := TRIM (P_PARAMETER5);
        v_p_lic_nbr            VARCHAR2 (100) := TRIM (P_PARAMETER6);
        v_p_dcltn_type         VARCHAR2 (10) := TRIM (P_PARAMETER7);
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER8;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER9;
        v_cs_count             NUMBER := 0;      -- CS_COUNT (reset per G_USER_ID)
        v_p_mfst_port_cd       VARCHAR2 (100);   -- RDF P_MFST_PORT_CD: not sent by the form (spec D3)
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_title                VARCHAR2 (500);   -- V_DATE
        v_prev_key             VARCHAR2 (4000);  -- G_USER_ID break
        v_dcltn_cntnrs         NUMBER;           -- CF_DCLTN_CNTNRS
        v_choosen_cntnrs       NUMBER;           -- CF_CHOOSEN_CNTNRS
        v_unld_cntrs           NUMBER;           -- CF_UNLD_CNTRS
        v_not_checked          NUMBER;           -- CF_2
        v_choosen_door         NUMBER;           -- CF_CHOOSEN_DOOR
        v_choosen_manual       NUMBER;           -- CF_CHOOSEN_MANUL_XRAY
        v_cs_total_cntnr       NUMBER := 0;      -- CS_TOTAL_CNTNR
        v_cs_choosen_cntnrs    NUMBER := 0;      -- CS_CF_CHOOSEN_CNTNRS
        v_cs_unld_cntrs        NUMBER := 0;      -- CS_CF_UNLD_CNTRS
        v_cs_1                 NUMBER := 0;      -- CS_1
        v_cs_choosen_door      NUMBER := 0;      -- CS_CF_CHOOSEN_DOOR
        v_cs_choosen_manual    NUMBER := 0;      -- CS_CF_CHOOSEN_MANUL_XRAY
        v_dcltn_count          NUMBER := 0;      -- CS_DCLTN_DCLTN_NBR / CS_DCLTN_COUNT
    BEGIN
        DBMS_LOB.createtemporary (retVal, TRUE);

        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        IF v_start_dt IS NOT NULL THEN   -- V_DATEFormula
            v_title := 'من تاريخ : ' || TO_CHAR (v_start_dt, 'MI-MM-YYYY') || '   إلى تاريخ : ' || TO_CHAR (v_end_dt, 'MI-MM-YYYY');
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

        FOR q IN (SELECT * FROM (
--====================================================================================
--====================================================================================
SELECT
distinct
VCI.INSPCT_ACTN_DATE INSPCT_ACTN_DATE,
VCI.MFST_TYPE MFST_TYPE,
VCI.MFST_NBR MFST_NBR,
VCI.MFST_DT MFST_DT,
VCI.CNTNR_SEQ CNTNR_SEQ,
VCI.INSPCT_ACTN_CD   INSPCT_ACTN_CD,
VCI.INSPCT_RESULT_CD INSPCT_RESULT_CD,
VCI.INSPCT_STA_CD INSPCT_STA_CD,

' '||USR.USR_ANAME USR_ANAME,
USR.USER_ID USER_ID,

VCNTS.PORT_CD VCNTS_PORT_CD,
VCNTS.CNTNR_SEQ VCNTS_CNTNR_SEQ,
VCNTS.CNTNR_MRK CNTNR_MRK,

' '||IMP.ARBC_IMPR_NAME ARBC_IMPR_NAME,

DCLTN.DCLTN_NBR DCLTN_DCLTN_NBR,
DCLTN.DCLTN_DT DCLTN_DCLTN_DT,
DCLTN.PORT_CD DCLTN_PORT_CD,
DCLTN.DCLTN_ISN DCLTN_ISN,
DT.TYPE_NAME,

' '||VBI.ITEM_GDS_DESC ITEM_GDS_DESC,

BRKR_NAME

FROM

VSSL_CNTNR_INSPCTS VCI,
SEA_DLVY_ITEMS SDI,
VSSL_CNTNRS VCNTS,
SC_USERS USR,
IMPORTERS IMP,
DECLARATIONS DCLTN,
SEA_DLVY_ORDERS SDO,
VSSL_BL_ITEMS VBI,
DCLTN_TYPES  DT,
BRKR_MSTR       BM

WHERE
NVL(TO_NUMBER (gnrl.get_customs_setting ('AUTO_CNTNR_INSPECT', 18)),0) <> 1 AND

 (v_p_mfst_port_cd IS NULL OR VCI.PORT_CD = v_p_mfst_port_cd) AND   -- &P_WHERE (AfterPForm) as binds
 (v_p_dcltn_isn IS NULL OR DCLTN.DCLTN_ISN = v_p_dcltn_isn) AND
 (v_p_lic_type IS NULL OR DCLTN.LIC_TYPE = v_p_lic_type) AND
 (v_p_lic_nbr IS NULL OR DCLTN.LIC_NBR = v_p_lic_nbr) AND
 (v_start_dt IS NULL OR (to_char(VCI.INSPCT_ACTN_DATE,'rrrr-mm-mi') >= to_char(v_start_dt,'rrrr-mm-mi') AND
                         to_char(VCI.INSPCT_ACTN_DATE,'rrrr-mm-mi') <= to_char(v_end_dt,'rrrr-mm-mi'))) AND

((v_p_dcltn_type = 1 AND DCLTN.DCLTN_TYPE_CD IN (1,2)) OR (v_p_dcltn_type IS NULL)) AND
VCI.INSPCT_ACTN_CD    = 5
AND

not exists (

SELECT 1  FROM VSSL_CNTNR_INSPCTS VI2 WHERE
            VI2.PORT_CD      =VCI.PORT_CD           AND
            VI2.MFST_TYPE  =VCI.MFST_TYPE       AND
            VI2.MFST_NBR    =VCI.MFST_NBR        AND
            VI2.MFST_DT       =VCI.MFST_DT          AND
            VI2.CNTNR_SEQ  =VCI.CNTNR_SEQ
           --and VI2.INSPCT_ACTN_CD    <> 5
            and VI2.INSPCT_ACTN_CD    NOT IN ( 5 ,0)
  )
and
VCI.PORT_CD         =  SDI.MFST_PORT_CD AND
VCI.MFST_TYPE     =  SDI.MFST_TYPE AND
VCI.MFST_NBR       =  SDI.MFST_NBR AND
VCI.MFST_DT          =  SDI.MFST_DT AND

VCI.PORT_CD           =  VCNTS.PORT_CD AND
VCI.MFST_TYPE       =  VCNTS.MFST_TYPE AND
VCI.MFST_NBR         =  VCNTS.MFST_NBR AND
VCI.MFST_DT           =  VCNTS.MFST_DT AND
VCI.CNTNR_SEQ      = VCNTS.CNTNR_SEQ AND

VCI.USER_PORT_CD         = USR.PORT_CD (+) AND
VCI.USER_ID          =  USR.USER_ID (+) AND

SDI.MFST_PORT_CD        =  VBI.PORT_CD   AND
SDI.MFST_TYPE     =  VBI.MFST_TYPE  AND
SDI.MFST_DT         =  VBI.MFST_DT  AND
SDI.MFST_NBR      =  VBI.MFST_NBR  AND
SDI.BL_SEQ            =  VBI.BL_SEQ  AND
SDI.ITEM_SEQ       =  VBI.ITEM_SEQ  AND

VBI.PORT_CD        = VCNTS.PORT_CD  AND
VBI.MFST_TYPE    = VCNTS.MFST_TYPE  AND
VBI.MFST_NBR      = VCNTS.MFST_NBR  AND
VBI.MFST_DT         = VCNTS.MFST_DT  AND
VBI.CNTNR_SEQ    = VCNTS.CNTNR_SEQ  AND

SDI.PORT_CD         = SDO.PORT_CD AND
SDI.SHPG_AGNT_NBR     = SDO.SHPG_AGNT_NBR AND
SDI.DO_NBR           = SDO.DO_NBR AND
SDI.DO_ISS_DT      = SDO.DO_ISS_DT AND

SDO.PORT_CD       = DCLTN.PORT_CD  AND
SDO.DCLTN_ISN    = DCLTN.DCLTN_ISN  AND

DCLTN.PORT_CD   = IMP.PORT_CD  (+) AND
DCLTN.AGENT_NBR         = IMP.IMPR_NBR  (+) AND

DT.TYPE_ID            = DCLTN.DCLTN_TYPE_CD AND

BM.LIC_TYPE(+)     = DCLTN.LIC_TYPE         AND
BM.LIC_NBR  (+)     = DCLTN.LIC_NBR

-----------------------======================================================================
UNION
SELECT
distinct
VCI.INSPCT_ACTN_DATE INSPCT_ACTN_DATE,
VCI.MFST_TYPE MFST_TYPE,
VCI.MFST_NBR MFST_NBR,
VCI.MFST_DT MFST_DT,
VCI.CNTNR_SEQ CNTNR_SEQ,
VCI.INSPCT_ACTN_CD   INSPCT_ACTN_CD,
VCI.INSPCT_RESULT_CD INSPCT_RESULT_CD,
VCI.INSPCT_STA_CD INSPCT_STA_CD,

' '||USR.USR_ANAME USR_ANAME,
USR.USER_ID USER_ID,

VC.PORT_CD VCNTS_PORT_CD,
VC.CNTNR_SEQ VCNTS_CNTNR_SEQ,
VC.CNTNR_MRK CNTNR_MRK,

' '||IMP.ARBC_IMPR_NAME ARBC_IMPR_NAME,
DCLTN.DCLTN_NBR DCLTN_DCLTN_NBR,
DCLTN.DCLTN_DT DCLTN_DCLTN_DT,
DCLTN.PORT_CD DCLTN_PORT_CD,
DCLTN.DCLTN_ISN DCLTN_ISN,
DT.TYPE_NAME,

' '||VBI.ITEM_GDS_DESC ITEM_GDS_DESC,

BRKR_NAME


 FROM vssl_bls vb,
       vssl_bl_items vbi,
       vssl_cntnrs vc,
       vssl_cntnr_inspcts vci,
       DECLARATIONS DCLTN,
       SC_USERS USR,
        IMPORTERS IMP,
        DCLTN_TYPES  DT,
        BRKR_MSTR       BM

 WHERE
NVL(TO_NUMBER (gnrl.get_customs_setting ('AUTO_CNTNR_INSPECT', 18)),0) <> 1 AND


 (v_p_mfst_port_cd IS NULL OR VCI.PORT_CD = v_p_mfst_port_cd) AND   -- &P_WHERE (AfterPForm) as binds
 (v_p_dcltn_isn IS NULL OR DCLTN.DCLTN_ISN = v_p_dcltn_isn) AND
 (v_p_lic_type IS NULL OR DCLTN.LIC_TYPE = v_p_lic_type) AND
 (v_p_lic_nbr IS NULL OR DCLTN.LIC_NBR = v_p_lic_nbr) AND
 (v_start_dt IS NULL OR (to_char(VCI.INSPCT_ACTN_DATE,'rrrr-mm-mi') >= to_char(v_start_dt,'rrrr-mm-mi') AND
                         to_char(VCI.INSPCT_ACTN_DATE,'rrrr-mm-mi') <= to_char(v_end_dt,'rrrr-mm-mi'))) AND

((v_p_dcltn_type = 2 AND DCLTN.DCLTN_TYPE_CD not IN (1,2)) OR (v_p_dcltn_type IS NULL)) AND
VCI.INSPCT_ACTN_CD    = 5
AND

not exists (

SELECT 1  FROM VSSL_CNTNR_INSPCTS VI2 WHERE
            VI2.PORT_CD      =VCI.PORT_CD           AND
            VI2.MFST_TYPE  =VCI.MFST_TYPE       AND
            VI2.MFST_NBR    =VCI.MFST_NBR        AND
            VI2.MFST_DT       =VCI.MFST_DT          AND
            VI2.CNTNR_SEQ  =VCI.CNTNR_SEQ
           --and VI2.INSPCT_ACTN_CD    <> 5
            and VI2.INSPCT_ACTN_CD    NOT IN ( 5 ,0)
  )

        AND ((vb.port_cd = vbi.port_cd)
        AND (vb.mfst_type = vbi.mfst_type)
        AND (vb.mfst_nbr = vbi.mfst_nbr)
        AND (vb.mfst_dt = vbi.mfst_dt)
        AND (vb.bl_seq = vbi.bl_seq)
        AND (vc.port_cd = vbi.port_cd)
        AND (vc.mfst_type = vbi.mfst_type)
        AND (vc.mfst_nbr = vbi.mfst_nbr)
        AND (vc.mfst_dt = vbi.mfst_dt)
        AND (vc.cntnr_seq = vbi.cntnr_seq)
        AND (vc.port_cd = vci.port_cd)
        AND (vc.mfst_type = vci.mfst_type)
        AND (vc.mfst_nbr = vci.mfst_nbr)
        AND (vc.mfst_dt = vci.mfst_dt)
        AND (vc.cntnr_seq = vci.cntnr_seq)
       )
       AND (dcltn.port_cd   = vb.port_cd)
       AND (dcltn.dcltn_isn = vb.dcltn_isn)
AND
VCI.USER_PORT_CD         = USR.PORT_CD AND
VCI.USER_ID          = USR.USER_ID AND

DCLTN.PORT_CD   = IMP.PORT_CD  AND
DCLTN.AGENT_NBR         = IMP.IMPR_NBR  AND

DT.TYPE_ID            = DCLTN.DCLTN_TYPE_CD AND

BM.LIC_TYPE(+)     = DCLTN.LIC_TYPE         AND
BM.LIC_NBR  (+)     = DCLTN.LIC_NBR
--====================================================================================
--====================================================================================
UNION
--====================================================================================
--====================================================================================
SELECT
distinct
VCI.INSPCT_ACTN_DATE INSPCT_ACTN_DATE,
VCI.MFST_TYPE MFST_TYPE,
VCI.MFST_NBR MFST_NBR,
VCI.MFST_DT MFST_DT,
VCI.CNTNR_SEQ CNTNR_SEQ,
VCI.INSPCT_ACTN_CD   INSPCT_ACTN_CD,
VCI.INSPCT_RESULT_CD INSPCT_RESULT_CD,
VCI.INSPCT_STA_CD INSPCT_STA_CD,

' '||USR.USR_ANAME USR_ANAME,
USR.USER_ID USER_ID,

VCNTS.PORT_CD VCNTS_PORT_CD,
VCNTS.CNTNR_SEQ VCNTS_CNTNR_SEQ,
VCNTS.CNTNR_MRK CNTNR_MRK,

' '||IMP.ARBC_IMPR_NAME ARBC_IMPR_NAME,

DCLTN.DCLTN_NBR DCLTN_DCLTN_NBR,
DCLTN.DCLTN_DT DCLTN_DCLTN_DT,
DCLTN.PORT_CD DCLTN_PORT_CD,
DCLTN.DCLTN_ISN DCLTN_ISN,
DT.TYPE_NAME,

' '||VBI.ITEM_GDS_DESC ITEM_GDS_DESC,

BRKR_NAME

FROM

VSSL_CNTNR_INSPCTS VCI,
SEA_DLVY_ITEMS SDI,
VSSL_CNTNRS VCNTS,
SC_USERS USR,
IMPORTERS IMP,
DECLARATIONS DCLTN,
SEA_DLVY_ORDERS SDO,
VSSL_BL_ITEMS VBI,
DCLTN_TYPES  DT,
BRKR_MSTR       BM

WHERE
NVL(TO_NUMBER (gnrl.get_customs_setting ('AUTO_CNTNR_INSPECT', 18)),0) = 1 AND

 (v_p_mfst_port_cd IS NULL OR VCI.PORT_CD = v_p_mfst_port_cd) AND   -- &P_WHERE (AfterPForm) as binds
 (v_p_dcltn_isn IS NULL OR DCLTN.DCLTN_ISN = v_p_dcltn_isn) AND
 (v_p_lic_type IS NULL OR DCLTN.LIC_TYPE = v_p_lic_type) AND
 (v_p_lic_nbr IS NULL OR DCLTN.LIC_NBR = v_p_lic_nbr) AND
 (v_start_dt IS NULL OR (to_char(VCI.INSPCT_ACTN_DATE,'rrrr-mm-mi') >= to_char(v_start_dt,'rrrr-mm-mi') AND
                         to_char(VCI.INSPCT_ACTN_DATE,'rrrr-mm-mi') <= to_char(v_end_dt,'rrrr-mm-mi'))) AND

((v_p_dcltn_type = 1 AND DCLTN.DCLTN_TYPE_CD IN (1,2)) OR (v_p_dcltn_type IS NULL)) AND
VCI.INSPCT_ACTN_CD    = 5
AND

not exists (

SELECT 1  FROM VSSL_CNTNR_INSPCTS VI2 WHERE
            VI2.PORT_CD      =VCI.PORT_CD           AND
            VI2.MFST_TYPE  =VCI.MFST_TYPE       AND
            VI2.MFST_NBR    =VCI.MFST_NBR        AND
            VI2.MFST_DT       =VCI.MFST_DT          AND
            VI2.CNTNR_SEQ  =VCI.CNTNR_SEQ
           --and VI2.INSPCT_ACTN_CD    <> 5
            and VI2.INSPCT_ACTN_CD    NOT IN ( 5 ,0)
  )
and
VCI.PORT_CD         =  SDI.MFST_PORT_CD AND
VCI.MFST_TYPE     =  SDI.MFST_TYPE AND
VCI.MFST_NBR       =  SDI.MFST_NBR AND
VCI.MFST_DT          =  SDI.MFST_DT AND

VCI.PORT_CD           =  VCNTS.PORT_CD AND
VCI.MFST_TYPE       =  VCNTS.MFST_TYPE AND
VCI.MFST_NBR         =  VCNTS.MFST_NBR AND
VCI.MFST_DT           =  VCNTS.MFST_DT AND
VCI.CNTNR_SEQ      = VCNTS.CNTNR_SEQ AND

VCI.USER_PORT_CD         = USR.PORT_CD (+) AND
VCI.USER_ID          =  USR.USER_ID (+) AND

SDI.MFST_PORT_CD        =  VBI.PORT_CD   AND
SDI.MFST_TYPE     =  VBI.MFST_TYPE  AND
SDI.MFST_DT         =  VBI.MFST_DT  AND
SDI.MFST_NBR      =  VBI.MFST_NBR  AND
SDI.BL_SEQ            =  VBI.BL_SEQ  AND
SDI.ITEM_SEQ       =  VBI.ITEM_SEQ  AND

VBI.PORT_CD        = VCNTS.PORT_CD  AND
VBI.MFST_TYPE    = VCNTS.MFST_TYPE  AND
VBI.MFST_NBR      = VCNTS.MFST_NBR  AND
VBI.MFST_DT         = VCNTS.MFST_DT  AND
VBI.CNTNR_SEQ    = VCNTS.CNTNR_SEQ  AND

SDI.PORT_CD         = SDO.PORT_CD AND
SDI.SHPG_AGNT_NBR     = SDO.SHPG_AGNT_NBR AND
SDI.DO_NBR           = SDO.DO_NBR AND
SDI.DO_ISS_DT      = SDO.DO_ISS_DT AND

SDO.PORT_CD       = DCLTN.PORT_CD  AND
SDO.DCLTN_ISN    = DCLTN.DCLTN_ISN  AND

DCLTN.PORT_CD   = IMP.PORT_CD  (+) AND
DCLTN.AGENT_NBR         = IMP.IMPR_NBR  (+) AND

DT.TYPE_ID            = DCLTN.DCLTN_TYPE_CD AND

BM.LIC_TYPE(+)     = DCLTN.LIC_TYPE         AND
BM.LIC_NBR  (+)     = DCLTN.LIC_NBR

-----------------------======================================================================
UNION
SELECT
distinct
VCI.INSPCT_ACTN_DATE INSPCT_ACTN_DATE,
VCI.MFST_TYPE MFST_TYPE,
VCI.MFST_NBR MFST_NBR,
VCI.MFST_DT MFST_DT,
VCI.CNTNR_SEQ CNTNR_SEQ,
VCI.INSPCT_ACTN_CD   INSPCT_ACTN_CD,
VCI.INSPCT_RESULT_CD INSPCT_RESULT_CD,
VCI.INSPCT_STA_CD INSPCT_STA_CD,

' '||USR.USR_ANAME USR_ANAME,
USR.USER_ID USER_ID,

VC.PORT_CD VCNTS_PORT_CD,
VC.CNTNR_SEQ VCNTS_CNTNR_SEQ,
VC.CNTNR_MRK CNTNR_MRK,

' '||IMP.ARBC_IMPR_NAME ARBC_IMPR_NAME,
DCLTN.DCLTN_NBR DCLTN_DCLTN_NBR,
DCLTN.DCLTN_DT DCLTN_DCLTN_DT,
DCLTN.PORT_CD DCLTN_PORT_CD,
DCLTN.DCLTN_ISN DCLTN_ISN,
DT.TYPE_NAME,

' '||VBI.ITEM_GDS_DESC ITEM_GDS_DESC,

BRKR_NAME


 FROM vssl_bls vb,
       vssl_bl_items vbi,
       vssl_cntnrs vc,
       vssl_cntnr_inspcts vci,
       DECLARATIONS DCLTN,
       SC_USERS USR,
        IMPORTERS IMP,
        DCLTN_TYPES  DT,
        BRKR_MSTR       BM

 WHERE
NVL(TO_NUMBER (gnrl.get_customs_setting ('AUTO_CNTNR_INSPECT', 18)),0) = 1 AND


 (v_p_mfst_port_cd IS NULL OR VCI.PORT_CD = v_p_mfst_port_cd) AND   -- &P_WHERE (AfterPForm) as binds
 (v_p_dcltn_isn IS NULL OR DCLTN.DCLTN_ISN = v_p_dcltn_isn) AND
 (v_p_lic_type IS NULL OR DCLTN.LIC_TYPE = v_p_lic_type) AND
 (v_p_lic_nbr IS NULL OR DCLTN.LIC_NBR = v_p_lic_nbr) AND
 (v_start_dt IS NULL OR (to_char(VCI.INSPCT_ACTN_DATE,'rrrr-mm-mi') >= to_char(v_start_dt,'rrrr-mm-mi') AND
                         to_char(VCI.INSPCT_ACTN_DATE,'rrrr-mm-mi') <= to_char(v_end_dt,'rrrr-mm-mi'))) AND

((v_p_dcltn_type = 2 AND DCLTN.DCLTN_TYPE_CD not IN (1,2)) OR (v_p_dcltn_type IS NULL)) AND
VCI.INSPCT_ACTN_CD    = 5
AND

not exists (

SELECT 1  FROM VSSL_CNTNR_INSPCTS VI2 WHERE
            VI2.PORT_CD      =VCI.PORT_CD           AND
            VI2.MFST_TYPE  =VCI.MFST_TYPE       AND
            VI2.MFST_NBR    =VCI.MFST_NBR        AND
            VI2.MFST_DT       =VCI.MFST_DT          AND
            VI2.CNTNR_SEQ  =VCI.CNTNR_SEQ
           --and VI2.INSPCT_ACTN_CD    <> 5
            and VI2.INSPCT_ACTN_CD    NOT IN ( 5 ,0)
  )

        AND ((vb.port_cd = vbi.port_cd)
        AND (vb.mfst_type = vbi.mfst_type)
        AND (vb.mfst_nbr = vbi.mfst_nbr)
        AND (vb.mfst_dt = vbi.mfst_dt)
        AND (vb.bl_seq = vbi.bl_seq)
        AND (vc.port_cd = vbi.port_cd)
        AND (vc.mfst_type = vbi.mfst_type)
        AND (vc.mfst_nbr = vbi.mfst_nbr)
        AND (vc.mfst_dt = vbi.mfst_dt)
        AND (vc.cntnr_seq = vbi.cntnr_seq)
        AND (vc.port_cd = vci.port_cd)
        AND (vc.mfst_type = vci.mfst_type)
        AND (vc.mfst_nbr = vci.mfst_nbr)
        AND (vc.mfst_dt = vci.mfst_dt)
        AND (vc.cntnr_seq = vci.cntnr_seq)
       )
       AND (dcltn.port_cd   = vb.port_cd)
       AND (dcltn.dcltn_isn = vb.dcltn_isn)
AND
VCI.USER_PORT_CD         = USR.PORT_CD AND
VCI.USER_ID          = USR.USER_ID AND

DCLTN.PORT_CD   = IMP.PORT_CD  AND
DCLTN.AGENT_NBR         = IMP.IMPR_NBR  AND

DT.TYPE_ID            = DCLTN.DCLTN_TYPE_CD AND

BM.LIC_TYPE(+)     = DCLTN.LIC_TYPE         AND
BM.LIC_NBR  (+)     = DCLTN.LIC_NBR
--====================================================================================
--====================================================================================
UNION
--====================================================================================
--====================================================================================
SELECT
distinct
VCI.INSPCT_ACTN_DATE INSPCT_ACTN_DATE,
VCI.MFST_TYPE MFST_TYPE,
VCI.MFST_NBR MFST_NBR,
VCI.MFST_DT MFST_DT,
VCI.CNTNR_SEQ CNTNR_SEQ,
VCI.INSPCT_ACTN_CD   INSPCT_ACTN_CD,
VCI.INSPCT_RESULT_CD INSPCT_RESULT_CD,
VCI.INSPCT_STA_CD INSPCT_STA_CD,

' '||USR.USR_ANAME USR_ANAME,
USR.USER_ID USER_ID,

VCNTS.PORT_CD VCNTS_PORT_CD,
VCNTS.CNTNR_SEQ VCNTS_CNTNR_SEQ,
VCNTS.CNTNR_MRK CNTNR_MRK,

' ' ARBC_IMPR_NAME,

0 DCLTN_DCLTN_NBR,
TO_DATE('01-01-1300','MI-MM-YYYY') DCLTN_DCLTN_DT,
0 DCLTN_PORT_CD,
0 DCLTN_ISN,
' ' TYPE_NAME,

' '||VBI.ITEM_GDS_DESC ITEM_GDS_DESC,

' ' BRKR_NAME

FROM

VSSL_CNTNR_INSPCTS VCI,
SEA_DLVY_ITEMS SDI,
VSSL_CNTNRS VCNTS,
SC_USERS USR,
SEA_DLVY_ORDERS SDO,
VSSL_BL_ITEMS VBI

WHERE
NVL(TO_NUMBER (gnrl.get_customs_setting ('AUTO_CNTNR_INSPECT', 18)),0) = 1 AND

(v_p_dcltn_type = 1 OR v_p_dcltn_type IS NULL) AND
VCI.INSPCT_ACTN_CD    = 5
AND

not exists (

SELECT 1  FROM VSSL_CNTNR_INSPCTS VI2 WHERE
            VI2.PORT_CD      =VCI.PORT_CD           AND
            VI2.MFST_TYPE  =VCI.MFST_TYPE       AND
            VI2.MFST_NBR    =VCI.MFST_NBR        AND
            VI2.MFST_DT       =VCI.MFST_DT          AND
            VI2.CNTNR_SEQ  =VCI.CNTNR_SEQ
            and VI2.INSPCT_ACTN_CD    NOT IN ( 5 ,0)
  )
and
VCI.PORT_CD         =  SDI.MFST_PORT_CD AND
VCI.MFST_TYPE     =  SDI.MFST_TYPE AND
VCI.MFST_NBR       =  SDI.MFST_NBR AND
VCI.MFST_DT          =  SDI.MFST_DT AND

VCI.PORT_CD           =  VCNTS.PORT_CD AND
VCI.MFST_TYPE       =  VCNTS.MFST_TYPE AND
VCI.MFST_NBR         =  VCNTS.MFST_NBR AND
VCI.MFST_DT           =  VCNTS.MFST_DT AND
VCI.CNTNR_SEQ      = VCNTS.CNTNR_SEQ AND

VCI.USER_PORT_CD         = USR.PORT_CD (+) AND
VCI.USER_ID          =  USR.USER_ID (+) AND

SDI.MFST_PORT_CD        =  VBI.PORT_CD   AND
SDI.MFST_TYPE     =  VBI.MFST_TYPE  AND
SDI.MFST_DT         =  VBI.MFST_DT  AND
SDI.MFST_NBR      =  VBI.MFST_NBR  AND
SDI.BL_SEQ            =  VBI.BL_SEQ  AND
SDI.ITEM_SEQ       =  VBI.ITEM_SEQ  AND

VBI.PORT_CD        = VCNTS.PORT_CD  AND
VBI.MFST_TYPE    = VCNTS.MFST_TYPE  AND
VBI.MFST_NBR      = VCNTS.MFST_NBR  AND
VBI.MFST_DT         = VCNTS.MFST_DT  AND
VBI.CNTNR_SEQ    = VCNTS.CNTNR_SEQ  AND

SDI.PORT_CD         = SDO.PORT_CD AND
SDI.SHPG_AGNT_NBR     = SDO.SHPG_AGNT_NBR AND
SDI.DO_NBR           = SDO.DO_NBR AND
SDI.DO_ISS_DT      = SDO.DO_ISS_DT AND


	(v_p_mfst_port_cd IS NULL OR VCI.PORT_CD = v_p_mfst_port_cd ) AND
	NVL(v_p_dcltn_isn,0)    = 0  AND
	(v_start_dt IS NULL OR
	(to_char(VCI.INSPCT_ACTN_DATE,'rrrr-mm-mi') >= to_char(v_start_dt,'rrrr-mm-mi') AND
	 to_char(VCI.INSPCT_ACTN_DATE,'rrrr-mm-mi') <= to_char(v_end_dt,'rrrr-mm-mi')))
AND
NVL(SDO.DCLTN_ISN,0)    = 0

-----------------------======================================================================
UNION
SELECT
distinct
VCI.INSPCT_ACTN_DATE INSPCT_ACTN_DATE,
VCI.MFST_TYPE MFST_TYPE,
VCI.MFST_NBR MFST_NBR,
VCI.MFST_DT MFST_DT,
VCI.CNTNR_SEQ CNTNR_SEQ,
VCI.INSPCT_ACTN_CD   INSPCT_ACTN_CD,
VCI.INSPCT_RESULT_CD INSPCT_RESULT_CD,
VCI.INSPCT_STA_CD INSPCT_STA_CD,

' '||USR.USR_ANAME USR_ANAME,
USR.USER_ID USER_ID,

VC.PORT_CD VCNTS_PORT_CD,
VC.CNTNR_SEQ VCNTS_CNTNR_SEQ,
VC.CNTNR_MRK CNTNR_MRK,

' ' ARBC_IMPR_NAME,

0 DCLTN_DCLTN_NBR,
TO_DATE('01-01-1300','MI-MM-YYYY') DCLTN_DCLTN_DT,
0 DCLTN_PORT_CD,
0 DCLTN_ISN,
' ' TYPE_NAME,

' '||VBI.ITEM_GDS_DESC ITEM_GDS_DESC,

' ' BRKR_NAME


 FROM vssl_bls vb,
       vssl_bl_items vbi,
       vssl_cntnrs vc,
       vssl_cntnr_inspcts vci,
       SC_USERS USR

 WHERE
NVL(TO_NUMBER (gnrl.get_customs_setting ('AUTO_CNTNR_INSPECT', 18)),0) = 1 AND


(v_p_dcltn_type = 2 OR v_p_dcltn_type IS NULL) AND
VCI.INSPCT_ACTN_CD    = 5
AND

not exists (

SELECT 1  FROM VSSL_CNTNR_INSPCTS VI2 WHERE
            VI2.PORT_CD      =VCI.PORT_CD           AND
            VI2.MFST_TYPE  =VCI.MFST_TYPE       AND
            VI2.MFST_NBR    =VCI.MFST_NBR        AND
            VI2.MFST_DT       =VCI.MFST_DT          AND
            VI2.CNTNR_SEQ  =VCI.CNTNR_SEQ
            and VI2.INSPCT_ACTN_CD    NOT IN ( 5 ,0)
  )

        AND (vb.port_cd = vbi.port_cd)
        AND (vb.mfst_type = vbi.mfst_type)
        AND (vb.mfst_nbr = vbi.mfst_nbr)
        AND (vb.mfst_dt = vbi.mfst_dt)
        AND (vb.bl_seq = vbi.bl_seq)
        AND (vc.port_cd = vbi.port_cd)
        AND (vc.mfst_type = vbi.mfst_type)
        AND (vc.mfst_nbr = vbi.mfst_nbr)
        AND (vc.mfst_dt = vbi.mfst_dt)
        AND (vc.cntnr_seq = vbi.cntnr_seq)
        AND (vc.port_cd = vci.port_cd)
        AND (vc.mfst_type = vci.mfst_type)
        AND (vc.mfst_nbr = vci.mfst_nbr)
        AND (vc.mfst_dt = vci.mfst_dt)
        AND (vc.cntnr_seq = vci.cntnr_seq)
AND
	(v_p_mfst_port_cd IS NULL OR VCI.PORT_CD = v_p_mfst_port_cd ) AND
	NVL(v_p_dcltn_isn,0)    = 0  AND
	(v_start_dt IS NULL OR
	(to_char(VCI.INSPCT_ACTN_DATE,'rrrr-mm-mi') >= to_char(v_start_dt,'rrrr-mm-mi') AND
	 to_char(VCI.INSPCT_ACTN_DATE,'rrrr-mm-mi') <= to_char(v_end_dt,'rrrr-mm-mi')))

      AND (NVL(vb.dcltn_isn,0) = 0)
AND
VCI.USER_PORT_CD         = USR.PORT_CD AND
VCI.USER_ID          = USR.USER_ID
--====================================================================================
--====================================================================================
) ORDER BY DCLTN_DCLTN_NBR, DCLTN_DCLTN_DT, ARBC_IMPR_NAME, DCLTN_ISN, TYPE_NAME, BRKR_NAME, ITEM_GDS_DESC, INSPCT_ACTN_DATE)
        LOOP
            IF v_prev_key IS NULL OR v_prev_key <> TO_CHAR (q.DCLTN_DCLTN_NBR) || '|' || TO_CHAR (q.DCLTN_DCLTN_DT, 'YYYYMMDD') || '|' || q.ARBC_IMPR_NAME || '|' || TO_CHAR (q.DCLTN_ISN) || '|' || q.TYPE_NAME || '|' || q.BRKR_NAME || '|' || q.ITEM_GDS_DESC THEN
                IF v_prev_key IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_key := TO_CHAR (q.DCLTN_DCLTN_NBR) || '|' || TO_CHAR (q.DCLTN_DCLTN_DT, 'YYYYMMDD') || '|' || q.ARBC_IMPR_NAME || '|' || TO_CHAR (q.DCLTN_ISN) || '|' || q.TYPE_NAME || '|' || q.BRKR_NAME || '|' || q.ITEM_GDS_DESC;
                v_cs_count := 0;
                v_dcltn_cntnrs   := CF_CHOOSEN_CNTNRSFormula (q.DCLTN_PORT_CD, q.DCLTN_ISN);
                v_choosen_cntnrs := CF_CHOOSEN_CNFormula (v_p_curr_port_cd, q.DCLTN_ISN);
                v_unld_cntrs     := CF_UNLD_CNTRSFormula (v_p_curr_port_cd, q.DCLTN_ISN);
                v_not_checked    := CF_2Formula (v_p_curr_port_cd, q.DCLTN_ISN);
                v_choosen_door   := CF_CHOOSEN_DOORFormula (v_p_curr_port_cd, q.DCLTN_ISN);
                v_choosen_manual := CF_CHOOSEN_MANUL_XRAYFormula (v_p_curr_port_cd, q.DCLTN_ISN);
                v_cs_total_cntnr    := v_cs_total_cntnr + NVL (v_dcltn_cntnrs, 0);
                v_cs_choosen_cntnrs := v_cs_choosen_cntnrs + NVL (v_choosen_cntnrs, 0);
                v_cs_unld_cntrs     := v_cs_unld_cntrs + NVL (v_unld_cntrs, 0);
                v_cs_1              := v_cs_1 + NVL (v_not_checked, 0);
                v_cs_choosen_door   := v_cs_choosen_door + NVL (v_choosen_door, 0);
                v_cs_choosen_manual := v_cs_choosen_manual + NVL (v_choosen_manual, 0);
                v_dcltn_count       := v_dcltn_count + 1;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-top:1px solid #0e0f50;"><tbody><tr><td>'
                    || LABEL_VALUE ('رقم البيان :', CASE WHEN NVL (q.DCLTN_DCLTN_NBR, 0) <> 0 THEN TO_CHAR (q.DCLTN_DCLTN_NBR) END) || '</td><td>'
                    || LABEL_VALUE ('تاريخ البيان :', CASE WHEN q.DCLTN_DCLTN_DT <> TO_DATE ('01-01-1300', 'MI-MM-YYYY') THEN TO_CHAR (q.DCLTN_DCLTN_DT, 'MI-MM-YYYY') END) || '</td><td colspan="2">'
                    || LABEL_VALUE ('اســــــــم المسـتورد :', q.ARBC_IMPR_NAME) || '</td></tr><tr><td>'
                    || LABEL_VALUE ('نــــــــوع البيـــــــان :', q.TYPE_NAME) || '</td><td colspan="3">'
                    || LABEL_VALUE ('اسم المخلص :', q.BRKR_NAME) || '</td></tr><tr><td>'
                    || LABEL_VALUE ('عدد حاويات البيان :', TO_CHAR (v_dcltn_cntnrs)) || '</td><td>'
                    || LABEL_VALUE ('فحص اشعة فقط :', TO_CHAR (v_choosen_cntnrs)) || '</td><td>'
                    || LABEL_VALUE ('تفريغ :', TO_CHAR (v_unld_cntrs)) || '</td><td></td></tr><tr><td>'
                    || LABEL_VALUE ('لم ينتهي فحصها :', TO_CHAR (v_not_checked)) || '</td><td>'
                    || LABEL_VALUE ('باب ثم اشعة :', TO_CHAR (v_choosen_door)) || '</td><td>'
                    || LABEL_VALUE ('تفريغ ثم اشعة :', TO_CHAR (v_choosen_manual)) || '</td><td></td></tr></tbody></table>'
                    || '<table class="data" dir="rtl"><thead><tr><th>م</th><th>تاريخ الإختيار للفحص</th><th>رقم الحاوية</th><th>وصف البضاعة</th><th>اسم الموظف الذي قام بالإختيار</th></tr></thead><tbody>');
            END IF;
            v_cs_count := v_cs_count + 1;
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (TO_CHAR (v_cs_count))
                || HTML_CELL (TO_CHAR (q.INSPCT_ACTN_DATE, 'MI-MM-YYYY')) || HTML_CELL (q.CNTNR_MRK)
                || HTML_CELL (q.ITEM_GDS_DESC, 'text-align:right;') || HTML_CELL (q.USR_ANAME, 'text-align:right;') || '</tr>');
        END LOOP;
        IF v_prev_key IS NOT NULL THEN
            dbms_lob.append (retVal, '</tbody></table>');
        END IF;
        -- M_1: إجمالي التقرير
        dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-top:2px solid #0e0f50;"><tbody><tr><td colspan="4">'
            || LABEL_VALUE ('إجـمـالـي الـتـقـريـر', NULL) || '</td></tr><tr><td>'
            || LABEL_VALUE ('اجمالى عدد البيانات :', TO_CHAR (v_dcltn_count)) || '</td><td>'
            || LABEL_VALUE ('اجمالى عدد الحاويات :', TO_CHAR (v_cs_total_cntnr)) || '</td><td>'
            || LABEL_VALUE ('فحص اشعة فقط :', TO_CHAR (v_cs_choosen_cntnrs)) || '</td><td>'
            || LABEL_VALUE ('تفريغ فقط :', TO_CHAR (v_cs_unld_cntrs)) || '</td></tr><tr><td>'
            || LABEL_VALUE ('لم ينتهي فحصها :', TO_CHAR (v_cs_1)) || '</td><td>'
            || LABEL_VALUE ('باب ثم اشعة :', TO_CHAR (v_cs_choosen_door)) || '</td><td>'
            || LABEL_VALUE ('تفريغ ثم اشعة :', TO_CHAR (v_cs_choosen_manual)) || '</td><td></td></tr></tbody></table>');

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
    END ARD_SPSS8958;
END SPSS8958_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8958_ARD FOR LIB_APX_USR.SPSS8958_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8958_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8958_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8958_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8958_ARD TO CUSTOMS;
