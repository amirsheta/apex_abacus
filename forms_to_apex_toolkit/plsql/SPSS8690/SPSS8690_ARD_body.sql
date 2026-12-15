-- =============================================================================
-- Package body: SPSS8690_ARD   (matches SPSS8690_ARD_spec.sql)   Version: 001
-- Layout of SPSS8690.rdf (Portrait, right to left):
--   margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name (V_PORT_NAME_SEC1),
--            title P_MODULE_NAME + V_NAME (period), footer رقم التقرير / تاريخه هـ / م + page
--   R_1 (G_L_SHAG_AGNT_ARBC_NAME): وكيل الشحن : name + number; مجموع الأرضيات المستحقة (only > 0)
--   R_CG$G_LOAD_PERMITS1 (row): التصريح, تاريخ التصريح, المتجهة الى, مانفيست, الباخرة, تاريخ الإبحار, حالة التصريح, قيمة الأرضيات
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8690_ARD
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

    FUNCTION ARD_SPSS8690 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER7   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB
    IS
        retVal                 CLOB;
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_start_dt             DATE := TO_DATE (P_PARAMETER2, 'YYYY-MM-MI');
        v_end_dt               DATE := TO_DATE (P_PARAMETER3, 'YYYY-MM-MI');
        v_p_shpg_agnt_nbr      VARCHAR2 (100) := TRIM (P_PARAMETER4);
        v_p_sta_cd             VARCHAR2 (10) := TRIM (P_PARAMETER5);
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER6;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER7;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_title                VARCHAR2 (250);   -- V_NAME
        v_status               VARCHAR2 (240);   -- CF_PAYMENT_STATUS
        v_fees                 NUMBER;           -- CF_TOTL_FEES
        v_agent_fees           NUMBER;           -- TOTAL_STRG_FEES (sum per agent)
        v_prev_agent           VARCHAR2 (100);
        v_open                 BOOLEAN := FALSE;
    BEGIN
        DBMS_LOB.createtemporary (retVal, TRUE);

        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        IF v_start_dt IS NOT NULL THEN   -- V_NAMEFormula
            v_title := ' خلال الفترة من تاريخ ' || TO_CHAR (v_start_dt, 'MI-MM-YYYY') || '  الى تاريخ ' || TO_CHAR (v_end_dt, 'MI-MM-YYYY');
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

        -- CG$Q_LOAD_PERMITS من الـ RDF، نفس الـ FROM / الربط / ORDER BY؛ &P_ADD_WHERE = binds الوكيل والحالة
        FOR q IN (SELECT LP.PERMIT_NBR PERMIT_NBR,
                         LP.PERMIT_DT PERMIT_DT,
                         L_CTRY.CRTY_ARBC_NAME L_CTRY_CRTY_ARBC_NAME,
                         L_SHAG.AGNT_ARBC_NAME L_SHAG_AGNT_ARBC_NAME,
                         LP.SHPG_AGNT_NBR SHPG_AGNT_NBR,
                         LP.MFST_NBR MFST_NBR,
                         L_SHP.VSSL_ARBC_NAME L_SHP_VSSL_ARBC_NAME,
                         L_VM2.DPTR_DT L_VM2_DPTR_DT,
                         LP.PYMT_STA_CD PYMT_STA_CD
                    FROM COUNTRIES L_CTRY,
                         FORIEGN_PORTS L_FP,
                         SHIPS L_SHP,
                         VSSL_MFSTS L_VM2,
                         SHPG_AGNTS L_SHAG,
                         LOAD_PERMITS LP
                   WHERE LP.PORT_CD = v_p_curr_port_cd AND
                         TO_CHAR (LP.PERMIT_DT, 'RRRR-MM-MI') >= TO_CHAR (v_start_dt, 'RRRR-MM-MI') AND
                         TO_CHAR (LP.PERMIT_DT, 'RRRR-MM-MI') <= TO_CHAR (v_end_dt, 'RRRR-MM-MI') AND
                         LP.SHPG_AGNT_NBR = L_SHAG.SHPG_AGNT_NBR AND
                         LP.PORT_CD = L_VM2.PORT_CD AND
                         LP.MFST_TYPE = L_VM2.MFST_TYPE AND
                         LP.MFST_NBR = L_VM2.MFST_NBR AND
                         LP.MFST_DT = L_VM2.MFST_DT AND
                         L_VM2.PORT_CD = L_SHP.PORT_CD AND
                         L_VM2.SHIP_CD = L_SHP.SHIP_CD AND
                         LP.CTRY_CD = L_FP.CTRY_CD AND
                         LP.FRGN_PORT_CD = L_FP.PORT_CD AND
                         LP.PORT_TYPE_CD = L_FP.PORT_TYPE_CD AND
                         L_FP.CTRY_CD = L_CTRY.CTRY_CD AND
                         NOT EXISTS (SELECT 1 FROM REV_COLL_DOC_INSES RCDI
                                      WHERE RCDI.PORT_CD = LP.PORT_CD AND RCDI.PERMIT_NBR = LP.PERMIT_NBR
                                        AND RCDI.PERMIT_DT = LP.PERMIT_DT) AND
                         -- &P_ADD_WHERE: ' AND LP.SHPG_AGNT_NBR = ' || :P_SHPG_AGNT_NBR
                         (v_p_shpg_agnt_nbr IS NULL OR LP.SHPG_AGNT_NBR = v_p_shpg_agnt_nbr) AND
                         -- &P_ADD_WHERE: the status condition of CHECK_VAL
                         (v_p_sta_cd = '5'
                          OR (v_p_sta_cd = '1' AND LP.PYMT_STA_CD = 0)
                          OR (v_p_sta_cd = '2' AND LP.PYMT_STA_CD = 1)
                          OR (v_p_sta_cd IN ('3', '4') AND LP.PYMT_STA_CD = 2
                              AND EXISTS (SELECT SUM (STRG_FEES) FROM BL_STRG_FEES
                                           WHERE BL_STRG_FEES.PORT_CD = LP.PORT_CD AND BL_STRG_FEES.PERMIT_NBR = LP.PERMIT_NBR
                                             AND BL_STRG_FEES.PERMIT_DT = LP.PERMIT_DT
                                          HAVING SUM (STRG_FEES) > 0))
                          OR (v_p_sta_cd = '4' AND LP.PYMT_STA_CD IN (0, 1)))
                   ORDER BY LP.SHPG_AGNT_NBR, LP.PERMIT_NBR)
        LOOP
            -- R_1 (G_L_SHAG_AGNT_ARBC_NAME): break on the agent
            IF v_prev_agent IS NULL OR v_prev_agent <> TO_CHAR (q.SHPG_AGNT_NBR) THEN
                IF v_open THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                    IF NVL (v_agent_fees, 0) <> 0 THEN   -- B_25 / F_TOTAL_FEES2 format triggers
                        dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                                 || LABEL_VALUE ('مجموع الأرضيات المستحقة', v_agent_fees) || '</td></tr></tbody></table>');
                    END IF;
                END IF;
                v_prev_agent := TO_CHAR (q.SHPG_AGNT_NBR);
                v_agent_fees := NULL;
                v_open := TRUE;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:1px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('وكيل الشحن :', q.L_SHAG_AGNT_ARBC_NAME) || '</td><td>'
                                         || APEX_ESCAPE.HTML (q.SHPG_AGNT_NBR) || '</td></tr></tbody></table>');
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>التصريح</th><th>تاريخ التصريح</th><th>المتجهة الى</th><th>مانفيست</th><th>الباخرة</th><th>تاريخ الإبحار</th><th>حالة التصريح</th><th>قيمة الأرضيات</th></tr></thead><tbody>');
            END IF;
            -- CF_PAYMENT_STATUSFormula
            BEGIN
                SELECT RV_MEANING INTO v_status FROM CG_REF_CODES
                 WHERE RV_DOMAIN = 'PYMT_STATUS' AND RV_LOW_VALUE = q.PYMT_STA_CD;
            EXCEPTION
                WHEN NO_DATA_FOUND THEN
                    v_status := NULL;
            END;
            -- CF_TOTL_FEESFormula
            SELECT SUM (STRG_FEES) INTO v_fees FROM BL_STRG_FEES
             WHERE PORT_CD = v_p_curr_port_cd AND PERMIT_NBR = q.PERMIT_NBR AND PERMIT_DT = q.PERMIT_DT
               AND NOT EXISTS (SELECT 1 FROM REV_COLL_DOC_INSES RCDI
                                WHERE RCDI.PORT_CD = v_p_curr_port_cd AND RCDI.PERMIT_NBR = q.PERMIT_NBR
                                  AND RCDI.PERMIT_DT = q.PERMIT_DT);
            IF v_fees IS NOT NULL THEN   -- TOTAL_STRG_FEES = sum of CF_TOTL_FEES
                v_agent_fees := NVL (v_agent_fees, 0) + v_fees;
            END IF;
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.PERMIT_NBR) || HTML_CELL (TO_CHAR (q.PERMIT_DT, 'MI-MM-YYYY'))
                                     || HTML_CELL (q.L_CTRY_CRTY_ARBC_NAME, 'text-align:right;')
                                     || HTML_CELL (q.MFST_NBR)
                                     || HTML_CELL (q.L_SHP_VSSL_ARBC_NAME, 'text-align:right;')
                                     || HTML_CELL (TO_CHAR (q.L_VM2_DPTR_DT, 'MI-MM-YYYY'))
                                     || HTML_CELL (v_status, 'text-align:right;')
                                     || HTML_CELL (v_fees) || '</tr>');
        END LOOP;
        IF v_open THEN
            dbms_lob.append (retVal, '</tbody></table>');
            IF NVL (v_agent_fees, 0) <> 0 THEN
                dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                         || LABEL_VALUE ('مجموع الأرضيات المستحقة', v_agent_fees) || '</td></tr></tbody></table>');
            END IF;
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
    END ARD_SPSS8690;
END SPSS8690_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8690_ARD FOR LIB_APX_USR.SPSS8690_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8690_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8690_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8690_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8690_ARD TO CUSTOMS;
