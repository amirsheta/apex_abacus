-- =============================================================================
-- Package body: SPSS8812_ARD   (matches SPSS8812_ARD_spec.sql)   Version: 001
-- Layout of SPSS8812.rdf (landscape, right to left):
--   margin : port name (V_PORT_NAME_SEC1), الرقم / التاريخ / الموافق, title MODULE_NAME + CF_date, footer
--            report number + dates + page
--   matrix X_G_Cross: heading التاريخ | TYPE_NAME x categories (الوصف); rows F_CLRNC_DT (MI-MM-RRRR) +
--            F_SUM_ISN per category; last row الـمـجـمـــــوع + F_2 (CS_SUM_ISN per category)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8812_ARD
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

    FUNCTION ARD_SPSS8812 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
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
        v_title                VARCHAR2 (500);   -- CF_date
        TYPE t_text IS TABLE OF VARCHAR2 (400) INDEX BY PLS_INTEGER;
        TYPE t_number IS TABLE OF NUMBER INDEX BY PLS_INTEGER;
        v_type_ids             t_text;           -- columns of R_G_TYPE_NAME
        v_type_names           t_text;
        v_cells                t_number;         -- cells of the current day
        v_totals               t_number;         -- CS_SUM_ISN per category
        v_day                  DATE;
        v_has_day              VARCHAR2 (1) := 'N';
        v_row                  VARCHAR2 (32767);
    BEGIN
        DBMS_LOB.createtemporary (retVal, TRUE);

        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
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

        -- matrix X_G_Cross: the columns (R_G_TYPE_NAME across) first
        FOR t IN (SELECT DISTINCT type_id, type_name FROM (SELECT clrnc_dt, type_id, type_name, SUM (sum_isn) sum_isn
                    FROM ((SELECT clrnc_dt, type_id, type_name, COUNT (DISTINCT sum_isn) sum_isn
                             FROM ((SELECT dgt.clrnc_dt clrnc_dt, cgr.rv_low_value type_id, cgr.rv_meaning type_name,
                                           dcltn.dcltn_isn sum_isn
                                      FROM declarations dcltn, dcltn_gate_trans dgt, cg_ref_codes cgr
                                     WHERE dcltn.port_cd = dgt.port_cd AND dcltn.dcltn_isn = dgt.dcltn_isn
                                       AND dgt.port_cd = v_p_curr_port_cd
                                       AND dgt.clrnc_dt BETWEEN v_start_dt AND v_end_dt
                                       AND ((dcltn.dcltn_type_cd IN (1, 2) AND dcltn.dcltn_sta_cd = 9)
                                            OR (dcltn.dcltn_type_cd IN (3, 4, 5, 6) AND dcltn.dcltn_sta_cd IN (4, 5)))
                                       AND cgr.rv_low_value = dcltn.dcltn_type_cd
                                       AND cgr.rv_domain = 'COLL_ORDR_CTGRY')
                                   UNION
                                   (SELECT co.coll_dt clrnc_dt, cgr.rv_low_value type_id, cgr.rv_meaning type_name,
                                           dcltn.dcltn_isn sum_isn
                                      FROM declarations dcltn, coll_orders co, cg_ref_codes cgr
                                     WHERE dcltn.port_cd = v_p_curr_port_cd
                                       AND (dcltn.dcltn_type_cd IN (3, 4, 5, 6) AND dcltn.dcltn_sta_cd IN (4, 5))
                                       AND co.coll_dt BETWEEN v_start_dt AND v_end_dt
                                       AND co.port_cd = dcltn.port_cd AND co.coll_ordr_nbr = dcltn.dcltn_nbr
                                       AND co.coll_ordr_dt = dcltn.dcltn_dt AND co.coll_ordr_ctgry = dcltn.dcltn_type_cd
                                       AND co.coll_ordr_sta = 2
                                       AND cgr.rv_low_value = dcltn.dcltn_type_cd
                                       AND cgr.rv_domain = 'COLL_ORDR_CTGRY'))
                           GROUP BY clrnc_dt, type_id, type_name)
                          UNION
                          (SELECT dgt.clrnc_dt clrnc_dt, cgr.rv_low_value type_id, cgr.rv_meaning type_name, 0
                             FROM (SELECT DISTINCT clrnc_dt
                                     FROM dcltn_gate_trans
                                    WHERE port_cd = v_p_curr_port_cd
                                      AND clrnc_dt BETWEEN v_start_dt AND v_end_dt) dgt,
                                  cg_ref_codes cgr
                            WHERE cgr.rv_domain = 'COLL_ORDR_CTGRY'))
                   WHERE type_id IN ('1', '2', '3', '4')
                GROUP BY type_id, clrnc_dt, type_name) ORDER BY type_name, type_id)
        LOOP
            v_type_ids (v_type_ids.COUNT + 1) := t.type_id;
            v_type_names (v_type_names.COUNT + 1) := t.type_name;
            v_totals (v_totals.COUNT + 1) := 0;
        END LOOP;
        v_row := '<th>التاريخ</th>';
        FOR i IN 1 .. v_type_ids.COUNT LOOP
            v_row := v_row || '<th>' || APEX_ESCAPE.HTML (v_type_names (i)) || '</th>';
        END LOOP;
        dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr>' || v_row || '</tr></thead><tbody>');
        -- rows R_G_CLRNC_DT (down), one per clearance day
        FOR q IN (SELECT clrnc_dt, type_id, type_name, SUM (sum_isn) sum_isn
                    FROM ((SELECT clrnc_dt, type_id, type_name, COUNT (DISTINCT sum_isn) sum_isn
                             FROM ((SELECT dgt.clrnc_dt clrnc_dt, cgr.rv_low_value type_id, cgr.rv_meaning type_name,
                                           dcltn.dcltn_isn sum_isn
                                      FROM declarations dcltn, dcltn_gate_trans dgt, cg_ref_codes cgr
                                     WHERE dcltn.port_cd = dgt.port_cd AND dcltn.dcltn_isn = dgt.dcltn_isn
                                       AND dgt.port_cd = v_p_curr_port_cd
                                       AND dgt.clrnc_dt BETWEEN v_start_dt AND v_end_dt
                                       AND ((dcltn.dcltn_type_cd IN (1, 2) AND dcltn.dcltn_sta_cd = 9)
                                            OR (dcltn.dcltn_type_cd IN (3, 4, 5, 6) AND dcltn.dcltn_sta_cd IN (4, 5)))
                                       AND cgr.rv_low_value = dcltn.dcltn_type_cd
                                       AND cgr.rv_domain = 'COLL_ORDR_CTGRY')
                                   UNION
                                   (SELECT co.coll_dt clrnc_dt, cgr.rv_low_value type_id, cgr.rv_meaning type_name,
                                           dcltn.dcltn_isn sum_isn
                                      FROM declarations dcltn, coll_orders co, cg_ref_codes cgr
                                     WHERE dcltn.port_cd = v_p_curr_port_cd
                                       AND (dcltn.dcltn_type_cd IN (3, 4, 5, 6) AND dcltn.dcltn_sta_cd IN (4, 5))
                                       AND co.coll_dt BETWEEN v_start_dt AND v_end_dt
                                       AND co.port_cd = dcltn.port_cd AND co.coll_ordr_nbr = dcltn.dcltn_nbr
                                       AND co.coll_ordr_dt = dcltn.dcltn_dt AND co.coll_ordr_ctgry = dcltn.dcltn_type_cd
                                       AND co.coll_ordr_sta = 2
                                       AND cgr.rv_low_value = dcltn.dcltn_type_cd
                                       AND cgr.rv_domain = 'COLL_ORDR_CTGRY'))
                           GROUP BY clrnc_dt, type_id, type_name)
                          UNION
                          (SELECT dgt.clrnc_dt clrnc_dt, cgr.rv_low_value type_id, cgr.rv_meaning type_name, 0
                             FROM (SELECT DISTINCT clrnc_dt
                                     FROM dcltn_gate_trans
                                    WHERE port_cd = v_p_curr_port_cd
                                      AND clrnc_dt BETWEEN v_start_dt AND v_end_dt) dgt,
                                  cg_ref_codes cgr
                            WHERE cgr.rv_domain = 'COLL_ORDR_CTGRY'))
                   WHERE type_id IN ('1', '2', '3', '4')
                GROUP BY type_id, clrnc_dt, type_name
                  ORDER BY clrnc_dt, type_name, type_id)
        LOOP
            IF v_has_day = 'N' OR q.clrnc_dt <> v_day THEN
                IF v_has_day = 'Y' THEN
                    v_row := HTML_CELL (TO_CHAR (v_day, 'MI-MM-RRRR'));
                    FOR i IN 1 .. v_type_ids.COUNT LOOP
                        v_row := v_row || CASE WHEN v_cells.EXISTS (i) THEN HTML_CELL (TO_CHAR (v_cells (i))) ELSE '<td></td>' END;
                    END LOOP;
                    dbms_lob.append (retVal, '<tr>' || v_row || '</tr>');
                END IF;
                v_cells.DELETE;
                v_day := q.clrnc_dt;
                v_has_day := 'Y';
            END IF;
            FOR i IN 1 .. v_type_ids.COUNT LOOP
                IF v_type_ids (i) = q.type_id AND v_type_names (i) = q.type_name THEN
                    v_cells (i) := q.sum_isn;
                    v_totals (i) := v_totals (i) + NVL (q.sum_isn, 0);   -- CS_SUM_ISN
                END IF;
            END LOOP;
        END LOOP;
        IF v_has_day = 'Y' THEN
            v_row := HTML_CELL (TO_CHAR (v_day, 'MI-MM-RRRR'));
            FOR i IN 1 .. v_type_ids.COUNT LOOP
                v_row := v_row || CASE WHEN v_cells.EXISTS (i) THEN HTML_CELL (TO_CHAR (v_cells (i))) ELSE '<td></td>' END;
            END LOOP;
            dbms_lob.append (retVal, '<tr>' || v_row || '</tr>');
        END IF;
        -- B_14 الـمـجـمـــــوع + F_2 (CS_SUM_ISN)
        v_row := HTML_CELL ('الـمـجـمـــــوع', 'color:#0e0f50;font-weight:bold;');
        FOR i IN 1 .. v_type_ids.COUNT LOOP
            v_row := v_row || HTML_CELL (TO_CHAR (v_totals (i)), 'font-weight:bold;');
        END LOOP;
        dbms_lob.append (retVal, '<tr>' || v_row || '</tr></tbody></table>');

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
    END ARD_SPSS8812;
END SPSS8812_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8812_ARD FOR LIB_APX_USR.SPSS8812_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8812_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8812_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8812_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8812_ARD TO CUSTOMS;
