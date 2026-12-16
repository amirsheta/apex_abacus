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