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
