-- =============================================================================
-- Package body: SPSS8680_ARD   (matches SPSS8680_ARD_spec.sql)   Version: 001
-- Layout of spss8680.rdf (Portrait, right to left):
--   margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name (DESNAME =
--            V_PORT_NAME_SEC1FormatTrigger), الرقم / التاريخ / المرفقات, title P_MODULE_NAME, footer report
--            number + dates + page - here the IMPR ARD margin (logo in the middle, as IMPR2110_ARD)
--   R_CG$G_G1 (per outgoing manifest): رقم المانفيست الصادر / تاريخ مانفيست الصادر / باخرة صادر,
--            الرحلة صادر / تاريخ الابحار
--   R_CG$G_G3 (items, printDirection acrossDown = two items per line): وصف الصنف, رقم الحاوية,
--            العلامة /الشاسيه (the headings twice). Frames print only when there are rows.
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8680_ARD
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

    FUNCTION ARD_SPSS8680 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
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
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_prev_key             VARCHAR2 (4000);  -- CG$G_G1 اللي فات (break)
        v_col                  PLS_INTEGER := 0; -- acrossDown: العمود الحالي (0 / 1)
    BEGIN
        DBMS_LOB.createtemporary (retVal, TRUE);

        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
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

        FOR q IN (SELECT VBI.ITEM_GDS_DESC    ITEM_GDS_DESC,
                         VC.CNTNR_MRK         CNTNR_MRK,
                         VBI.ITEM_MARK        ITEM_MARK,
                         L_SHP.VSSL_ARBC_NAME L_SHP_VSSL_ARBC_NAME,
                         L_VM.VYG_NBR         L_VM_VYG_NBR,
                         LP.MFST_DT           MFST_DT2,
                         LP.MFST_NBR          MFST_NBR2,
                         L_VM.DPTR_DT         VM_DPTR_DT
                    FROM VSSL_BLS VB, VSSL_CNTNRS VC, VSSL_BL_ITEMS VBI, SHIPS L_SHP, VSSL_MFSTS L_VM,
                         LOAD_PERMITS LP, TRANSHP_ITEMS TRI
                   WHERE LP.PORT_CD = v_p_port_cd
                     AND LP.MFST_TYPE = v_p_mfst_type
                     AND LP.MFST_NBR = v_p_mfst_nbr
                     AND TO_CHAR (LP.MFST_DT, 'RRRR-MM-MI') = TO_CHAR (v_p_mfst_dt, 'RRRR-MM-MI')
                     AND TRI.PORT_CD = LP.PORT_CD
                     AND TRI.PERMIT_NBR = LP.PERMIT_NBR
                     AND TRI.PERMIT_DT = LP.PERMIT_DT
                     AND LP.PORT_CD = L_VM.PORT_CD
                     AND LP.MFST_TYPE = L_VM.MFST_TYPE
                     AND LP.MFST_NBR = L_VM.MFST_NBR
                     AND LP.MFST_DT = L_VM.MFST_DT
                     AND L_VM.PORT_CD = L_SHP.PORT_CD
                     AND L_VM.SHIP_CD = L_SHP.SHIP_CD
                     AND VBI.STRG_LOC_CD IN (3, 5)
                     AND TRI.PORT_CD = VBI.PORT_CD
                     AND TRI.MFST_TYPE = VBI.MFST_TYPE
                     AND TRI.MFST_NBR = VBI.MFST_NBR
                     AND TRI.MFST_DT = VBI.MFST_DT
                     AND TRI.BL_SEQ = VBI.BL_SEQ
                     AND TRI.ITEM_SEQ = VBI.ITEM_SEQ
                     AND VBI.PORT_CD = VC.PORT_CD (+)
                     AND VBI.MFST_TYPE = VC.MFST_TYPE (+)
                     AND VBI.MFST_NBR = VC.MFST_NBR (+)
                     AND VBI.MFST_DT = VC.MFST_DT (+)
                     AND VBI.CNTNR_SEQ = VC.CNTNR_SEQ (+)
                     AND VB.STRG_LOC_CD IN (3, 5)
                     AND VBI.PORT_CD = VB.PORT_CD
                     AND VBI.MFST_TYPE = VB.MFST_TYPE
                     AND VBI.MFST_NBR = VB.MFST_NBR
                     AND VBI.MFST_DT = VB.MFST_DT
                     AND VBI.BL_SEQ = VB.BL_SEQ
                   ORDER BY LP.PERMIT_NBR, LP.PERMIT_DT, TRI.PRCSD_ITEM_SEQ)
        LOOP
            -- R_CG$G_G1: break on the outgoing manifest
            IF v_prev_key IS NULL OR v_prev_key <> q.MFST_NBR2 || '|' || TO_CHAR (q.MFST_DT2, 'YYYYMMDD') || '|'
                                                   || q.L_SHP_VSSL_ARBC_NAME || '|' || q.L_VM_VYG_NBR THEN
                IF v_prev_key IS NOT NULL THEN
                    IF v_col = 1 THEN
                        dbms_lob.append (retVal, '<td></td><td></td><td></td></tr>');
                    END IF;
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_key := q.MFST_NBR2 || '|' || TO_CHAR (q.MFST_DT2, 'YYYYMMDD') || '|' || q.L_SHP_VSSL_ARBC_NAME || '|'
                              || q.L_VM_VYG_NBR;
                v_col := 0;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                         || LABEL_VALUE ('رقم المانفيست الصادر :', q.MFST_NBR2) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ مانفيست الصادر :', TO_CHAR (q.MFST_DT2, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('باخرة صادر :', q.L_SHP_VSSL_ARBC_NAME) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('الرحلة صادر :', q.L_VM_VYG_NBR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ الابحار :', TO_CHAR (q.VM_DPTR_DT, 'MI-MM-RRRR'))
                                         || '</td><td></td></tr></tbody></table>');
                -- M_CG$G_G3_HDR / HDR1: the headings of the two columns
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr>'
                                         || '<th>وصف الصنف</th><th>رقم الحاوية</th><th>العلامة /الشاسيه</th>'
                                         || '<th>وصف الصنف</th><th>رقم الحاوية</th><th>العلامة /الشاسيه</th>'
                                         || '</tr></thead><tbody>');
            END IF;

            -- R_CG$G_G3 (acrossDown): two items per line
            IF v_col = 0 THEN
                dbms_lob.append (retVal, '<tr>');
            END IF;
            dbms_lob.append (retVal, HTML_CELL (q.ITEM_GDS_DESC) || HTML_CELL (q.CNTNR_MRK) || HTML_CELL (q.ITEM_MARK));
            IF v_col = 1 THEN
                dbms_lob.append (retVal, '</tr>');
                v_col := 0;
            ELSE
                v_col := 1;
            END IF;
        END LOOP;
        IF v_prev_key IS NOT NULL THEN
            IF v_col = 1 THEN
                dbms_lob.append (retVal, '<td></td><td></td><td></td></tr>');
            END IF;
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
    END ARD_SPSS8680;
END SPSS8680_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8680_ARD FOR LIB_APX_USR.SPSS8680_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8680_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8680_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8680_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8680_ARD TO CUSTOMS;
