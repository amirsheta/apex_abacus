-- =============================================================================
-- Package body: SPSS8726_ARD   (matches SPSS8726_ARD_spec.sql)   Version: 001
-- Layout of SPSS8726.rdf (landscape, right to left):
--   margin : port name, title P_MODULE_NAME + V_TIT (period), footer report number / date + page
--   R_1 (CG$G_G1): رقم المانفيست, تاريخ المانفيست, اسم الباخرة, وكيل الشحن, نوع الحاوية, تاريخ المغادرة
--   R_CG$G_G1 (G_MFST_NBR): رقم البوليصة, وصف البضاعة بالبوليصة, رقم البيان, تاريخ البيان, رقم الحاوية
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8726_ARD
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

    -- CF_VSSL_ARBC_NAMEFormula (G1 formula; :PORT_CD / :MFST_TYPE of the G_MFST_NBR row - review D3)
    FUNCTION CF_VSSL_ARBC_NAMEFormula (P_CNTNR_MRK VARCHAR2, P_MFST_DT DATE, P_PORT_CD VARCHAR2, P_MFST_TYPE VARCHAR2,
                                       P_MFST_NBR VARCHAR2) RETURN VARCHAR2 IS
    V_VSSL_ARBC_NAME varchar2(500);
    BEGIN
        SELECT SH.VSSL_ARBC_NAME
          INTO V_VSSL_ARBC_NAME
          FROM VSSL_CNTNRS CNT, VSSL_MFSTS MFST, SHIPS SH
         WHERE CNT.PORT_CD = MFST.PORT_CD AND CNT.MFST_NBR = MFST.MFST_NBR AND CNT.MFST_TYPE = MFST.MFST_TYPE
           AND CNT.MFST_DT = MFST.MFST_DT AND MFST.SHIP_CD = SH.SHIP_CD AND MFST.PORT_CD = SH.PORT_CD
           AND CNT.CNTNR_MRK = P_CNTNR_MRK AND CNT.MFST_DT = P_MFST_DT AND CNT.PORT_CD = P_PORT_CD
           AND CNT.MFST_TYPE = P_MFST_TYPE AND CNT.MFST_NBR = P_MFST_NBR;
        RETURN V_VSSL_ARBC_NAME;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN RETURN NULL;
        WHEN TOO_MANY_ROWS THEN RETURN NULL;   -- review D5 (Reports stopped with ORA-01422)
    END;

    -- CF_AGNT_ARBC_NAMEFormula
    FUNCTION CF_AGNT_ARBC_NAMEFormula (P_CNTNR_MRK VARCHAR2, P_MFST_DT DATE, P_PORT_CD VARCHAR2, P_MFST_TYPE VARCHAR2,
                                       P_MFST_NBR VARCHAR2) RETURN VARCHAR2 IS
    v_AGNT_ARBC_NAME varchar2(1000);
    BEGIN
        SELECT AGNT.AGNT_ARBC_NAME
          INTO v_AGNT_ARBC_NAME
          FROM SHPG_AGNTS AGNT, VSSL_CNTNRS CNT
         WHERE AGNT.SHPG_AGNT_NBR = CNT.SHPG_AGNT_NBR
           AND CNT.CNTNR_MRK = P_CNTNR_MRK AND CNT.MFST_DT = P_MFST_DT AND CNT.PORT_CD = P_PORT_CD
           AND CNT.MFST_TYPE = P_MFST_TYPE AND CNT.MFST_NBR = P_MFST_NBR;
        RETURN v_AGNT_ARBC_NAME;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN RETURN NULL;
        WHEN TOO_MANY_ROWS THEN RETURN NULL;   -- review D5
    END;

    -- CF_CNTNR_TYPEFormula
    FUNCTION CF_CNTNR_TYPEFormula (P_CNTNR_TYPE_CD VARCHAR2) RETURN VARCHAR2 IS
    v_CNTNR_TYPE varchar2(1000);
    BEGIN
        SELECT CNTNR_TYPE INTO v_CNTNR_TYPE FROM CNTNR_TYPES WHERE CNTNR_TYPE_CD = P_CNTNR_TYPE_CD;
        RETURN v_CNTNR_TYPE;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN RETURN NULL;
    END;

    -- CF_DPTR_DTFormula (the RDF handler had no RETURN -> ORA-06503; here NULL - review D4)
    FUNCTION CF_DPTR_DTFormula (P_CNTNR_MRK VARCHAR2, P_MFST_DT DATE, P_PORT_CD VARCHAR2, P_MFST_TYPE VARCHAR2,
                                P_MFST_NBR VARCHAR2) RETURN DATE IS
    V_DPTR_DT DATE;
    BEGIN
        SELECT MFST.DPTR_DT
          INTO V_DPTR_DT
          FROM VSSL_CNTNRS CNT, VSSL_MFSTS MFST
         WHERE CNT.PORT_CD = MFST.PORT_CD AND CNT.MFST_NBR = MFST.MFST_NBR AND CNT.MFST_TYPE = MFST.MFST_TYPE
           AND CNT.MFST_DT = MFST.MFST_DT
           AND CNT.CNTNR_MRK = P_CNTNR_MRK AND CNT.MFST_DT = P_MFST_DT AND CNT.PORT_CD = P_PORT_CD
           AND CNT.MFST_TYPE = P_MFST_TYPE AND CNT.MFST_NBR = P_MFST_NBR;
        RETURN V_DPTR_DT;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN RETURN NULL;
        WHEN TOO_MANY_ROWS THEN RETURN NULL;   -- review D5
    END;

    -- CF_BL_NBRFormula + CF_BL_SHPMT_GNRL_DESCFormula + CF_DCLTN_NBRFormula + CF_DCLTN_DTFormula: the same BL row
    -- (VSSL_BL_ITEMS x VSSL_BLS) read once; the declaration from DECLARATIONS of the item port
    PROCEDURE CF_BL_DCLTNFormula (P_PORT_CD VARCHAR2, P_MFST_TYPE VARCHAR2, P_MFST_NBR1 VARCHAR2, P_MFST_DT1 DATE,
                                  P_BL_SEQ VARCHAR2, P_ITEM_SEQ VARCHAR2, P_BL_NBR OUT VARCHAR2,
                                  P_BL_DESC OUT VARCHAR2, P_DCLTN_NBR OUT VARCHAR2, P_DCLTN_DT OUT DATE) IS
    V_DCLTN_ISN NUMBER;
    BEGIN
        BEGIN
            SELECT bls.BL_NBR, SUBSTR(bls.BL_SHPMT_GNRL_DESC,1,30), BLS.DCLTN_ISN
              INTO P_BL_NBR, P_BL_DESC, V_DCLTN_ISN
              FROM VSSL_BL_ITEMS itms, VSSL_BLS bls
             WHERE itms.PORT_CD = bls.PORT_CD AND itms.MFST_TYPE = bls.MFST_TYPE AND itms.MFST_NBR = bls.MFST_NBR
               AND itms.MFST_DT = bls.MFST_DT AND itms.BL_SEQ = bls.BL_SEQ
               AND itms.PORT_CD = P_PORT_CD AND itms.MFST_TYPE = P_MFST_TYPE AND itms.MFST_NBR = P_MFST_NBR1
               AND itms.MFST_DT = P_MFST_DT1 AND itms.BL_SEQ = P_BL_SEQ AND itms.ITEM_SEQ = P_ITEM_SEQ;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN RETURN;
        END;
        IF V_DCLTN_ISN IS NOT NULL THEN
            SELECT TO_CHAR (DCLTN_NBR), DCLTN_DT
              INTO P_DCLTN_NBR, P_DCLTN_DT
              FROM DECLARATIONS
             WHERE PORT_CD = P_PORT_CD AND DCLTN_ISN = V_DCLTN_ISN;
        END IF;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN NULL;
    END;

    FUNCTION ARD_SPSS8726 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB
    IS
        retVal                 CLOB;
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_start_dt             DATE := TO_DATE (TRIM (P_PARAMETER2), 'YYYY-MM-MI');   -- Hijri, as the RDF START_DT
        v_end_dt               DATE := TO_DATE (TRIM (P_PARAMETER3), 'YYYY-MM-MI');
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER4;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER5;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1 (GET_PORT_NAME)
        v_title                VARCHAR2 (500);   -- V_TIT
        v_prev_key             VARCHAR2 (4000);
        v_key                  VARCHAR2 (4000);
        v_bl_nbr               VARCHAR2 (100);
        v_bl_desc              VARCHAR2 (1000);
        v_dcltn_nbr            VARCHAR2 (100);
        v_dcltn_dt             DATE;
        v_open                 VARCHAR2 (1) := 'N';
    BEGIN
        DBMS_LOB.createtemporary (retVal, TRUE);

        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        IF v_start_dt IS NOT NULL THEN   -- V_TITFormula
            v_title := ' فى خلال الفترة من تاريخ ' || TO_CHAR (v_start_dt, 'MI-MM-YYYY') || ' الى تاريخ  ' || TO_CHAR (v_end_dt, 'MI-MM-YYYY');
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

        -- Q_1 (verbatim) ordered by the G1 break columns
        FOR q IN (SELECT CNT.MFST_NBR,
                         CNT.MFST_DT,
                         ITMS.PORT_CD,
                         ITMS.MFST_TYPE,
                         ITMS.MFST_NBR MFST_NBR1,
                         ITMS.MFST_DT MFST_DT1,
                         ITMS.BL_SEQ,
                         ITMS.ITEM_SEQ,
                         CNT.CNTNR_MRK,
                         cnt.CNTNR_TYPE_CD,
                         bls.dcltn_isn,
                         CNT.CNTNR_MRK CNTNR_MRK1
                    FROM VSSL_CNTNRS CNT, VSSL_BL_ITEMS ITMS, VSSL_BLS bls
                   WHERE     itms.PORT_CD = bls.PORT_CD
                         AND itms.MFST_TYPE = bls.MFST_TYPE
                         AND itms.MFST_NBR = bls.MFST_NBR
                         AND itms.MFST_DT = bls.MFST_DT
                         AND itms.BL_SEQ = bls.BL_SEQ
                         AND ITMS.PORT_CD = CNT.PORT_CD
                         AND ITMS.MFST_NBR = CNT.MFST_NBR
                         AND ITMS.MFST_TYPE = CNT.MFST_TYPE
                         AND ITMS.MFST_DT = CNT.MFST_DT
                         AND ITMS.CNTNR_SEQ = CNT.CNTNR_SEQ
                         AND ITMS.MFST_TYPE = 2
                         AND ITMS.MFST_DT BETWEEN v_start_dt AND v_end_dt
                         and exists (select 1 from declarations where dcltn_isn= bls.dcltn_isn and port_cd=ITMS.PORT_CD and DCLTN_STA_CD=5 )
                ORDER BY CNT.MFST_NBR, CNT.MFST_DT, CNT.CNTNR_MRK, cnt.CNTNR_TYPE_CD)
        LOOP
            v_key := q.mfst_nbr || '|' || TO_CHAR (q.mfst_dt, 'YYYYMMDD') || '|' || q.cntnr_mrk || '|' || q.cntnr_type_cd;
            IF v_prev_key IS NULL OR v_prev_key <> v_key THEN
                IF v_open = 'Y' THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_key := v_key;
                v_open := 'Y';
                -- R_1 (CG$G_G1)
                dbms_lob.append (retVal, '<table class="data" dir="rtl" style="margin-top:8px;"><thead><tr>'
                    || '<th>رقم المانفيست</th><th>تاريخ المانفيست</th><th>اسم الباخرة</th><th>وكيل الشحن</th>'
                    || '<th>نوع الحاوية</th><th>تاريخ المغادرة</th></tr></thead><tbody><tr>'
                    || HTML_CELL (TO_CHAR (q.mfst_nbr)) || HTML_CELL (TO_CHAR (q.mfst_dt, 'MI-MM-YYYY'))
                    || HTML_CELL (CF_VSSL_ARBC_NAMEFormula (q.cntnr_mrk, q.mfst_dt, q.port_cd, q.mfst_type, q.mfst_nbr), 'text-align:right;')
                    || HTML_CELL (CF_AGNT_ARBC_NAMEFormula (q.cntnr_mrk, q.mfst_dt, q.port_cd, q.mfst_type, q.mfst_nbr), 'text-align:right;')
                    || HTML_CELL (CF_CNTNR_TYPEFormula (TO_CHAR (q.cntnr_type_cd)), 'text-align:right;')
                    || HTML_CELL (TO_CHAR (CF_DPTR_DTFormula (q.cntnr_mrk, q.mfst_dt, q.port_cd, q.mfst_type, q.mfst_nbr), 'MI-MM-YYYY'))
                    || '</tr></tbody></table>'
                    || '<table class="data" dir="rtl"><thead><tr><th>رقم البوليصة</th><th>وصف البضاعة بالبوليصة</th>'
                    || '<th>رقم البيان</th><th>تاريخ البيان</th><th>رقم الحاوية</th></tr></thead><tbody>');
            END IF;
            -- R_CG$G_G1 (G_MFST_NBR)
            v_bl_nbr := NULL; v_bl_desc := NULL; v_dcltn_nbr := NULL; v_dcltn_dt := NULL;
            CF_BL_DCLTNFormula (q.port_cd, TO_CHAR (q.mfst_type), TO_CHAR (q.mfst_nbr1), q.mfst_dt1, TO_CHAR (q.bl_seq),
                                TO_CHAR (q.item_seq), v_bl_nbr, v_bl_desc, v_dcltn_nbr, v_dcltn_dt);
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (v_bl_nbr) || HTML_CELL (v_bl_desc, 'text-align:right;')
                || HTML_CELL (v_dcltn_nbr) || HTML_CELL (TO_CHAR (v_dcltn_dt, 'MI-MM-YYYY'))
                || HTML_CELL (q.cntnr_mrk1) || '</tr>');
        END LOOP;
        IF v_open = 'Y' THEN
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
    END ARD_SPSS8726;
END SPSS8726_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8726_ARD FOR LIB_APX_USR.SPSS8726_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8726_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8726_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8726_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8726_ARD TO CUSTOMS;
