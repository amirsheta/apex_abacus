-- =============================================================================
-- Package body: SPSS8811_ARD   (matches SPSS8811_ARD_spec.sql)   Version: 001
-- Layout of spss8811.rdf (main section portrait, right to left):
--   margin : port name, title P_MODULE_NAME + V_TIT (period) + CF_GRP (payment period), footer رقم التقرير / تاريخه هـ / م + page
--   R_CG$G_DET_G across-down: علامة الحاوية x 4 columns
--   totals: إجمالى عدد المعاملات (V_DCLTN_NBR), إجمالى عدد الحاويات (V_CNTNR_MRK)
-- =============================================================================
SET DEFINE OFF

CREATE OR REPLACE PACKAGE BODY LIB_APX_USR.SPSS8811_ARD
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

    FUNCTION ARD_SPSS8811 (P_PARAMETER1   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER2   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER3   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER4   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER5   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER6   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER7   IN VARCHAR2 DEFAULT NULL,
                           P_PARAMETER8   IN VARCHAR2 DEFAULT NULL)
        RETURN CLOB
    IS
        retVal                 CLOB;
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_start_dt             VARCHAR2 (10) := TRIM (P_PARAMETER2);   -- 'YYYY-MM-MI' text, compared as in Forms
        v_end_dt               VARCHAR2 (10) := TRIM (P_PARAMETER3);
        v_start_dt_coll_dt     VARCHAR2 (10) := TRIM (P_PARAMETER4);
        v_end_dt_coll_dt       VARCHAR2 (10) := TRIM (P_PARAMETER5);
        v_p_dcltn_sta_cd       VARCHAR2 (100) := TRIM (P_PARAMETER6);
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER7;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER8;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1 (GET_PORT_NAME)
        v_title                VARCHAR2 (500);   -- V_TIT + CF_GRP
        v_grp                  VARCHAR2 (500);   -- CF_GRP
        v_col                  PLS_INTEGER := 0;
        v_dcltn_count          NUMBER := 0;      -- V_DCLTN_NBR
        v_cntnr_count          NUMBER := 0;      -- V_CNTNR_MRK
        -- whereord of CHECK_VAL: IF :P_DCLTN_STA_CD <> 5 / ELSE (+ COLL_ORDERS when a payment date is given);
        -- text flags, not BOOLEAN: BOOLEAN inside SQL = ORA-00920 on 12.1
        v_branch               VARCHAR2 (1) := CASE WHEN TRIM (P_PARAMETER6) <> '5' THEN 'A'
                                                    WHEN TRIM (P_PARAMETER4) IS NOT NULL OR TRIM (P_PARAMETER5) IS NOT NULL THEN 'C'
                                                    ELSE 'B' END;
    BEGIN
        DBMS_LOB.createtemporary (retVal, TRUE);

        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        IF v_start_dt IS NOT NULL THEN   -- V_TITFormula
            v_title := 'خلال الفترة من تاريخ ' || TO_CHAR (TO_DATE (v_start_dt, 'YYYY-MM-MI'), 'MI-MM-YYYY')
                       || ' الى تاريخ  ' || TO_CHAR (TO_DATE (v_end_dt, 'YYYY-MM-MI'), 'MI-MM-YYYY');
        END IF;
        IF v_start_dt_coll_dt IS NOT NULL THEN   -- CF_1Formula (CF_GRP)
            v_grp := 'خلال الفترة من تاريخ التسديد  ' || TO_CHAR (TO_DATE (v_start_dt_coll_dt, 'YYYY-MM-MI'), 'MI-MM-YYYY')
                     || ' الى تاريخ  ' || TO_CHAR (TO_DATE (v_end_dt_coll_dt, 'YYYY-MM-MI'), 'MI-MM-YYYY');
            v_title := v_title || CASE WHEN v_title IS NOT NULL THEN ' - ' END || v_grp;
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

        -- CG$Q_SEA_DLVY_ITEMS + &whereord of PU CHECK_VAL; R_CG$G_DET_G across-down: 4 marks per line
        dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>علامة الحاوية</th><th>علامة الحاوية</th>'
                                 || '<th>علامة الحاوية</th><th>علامة الحاوية</th></tr></thead><tbody>');
        FOR q IN (SELECT dcltn.dcltn_nbr dcltn_dcltn_nbr, NVL (vc.cntnr_mrk, '----') cntnr_mrk
                    FROM vssl_cntnrs vc, vssl_bl_items vbi, brkr_mstr l_bkm, importers l_imp, dcltn_status dcltn_st,
                         declarations dcltn, sea_dlvy_orders sdo, sea_dlvy_items sdi
                   WHERE v_branch = 'A'
                     AND sdo.dcltn_isn IS NOT NULL
                     AND sdi.port_cd = sdo.port_cd AND sdi.shpg_agnt_nbr = sdo.shpg_agnt_nbr
                     AND sdi.do_nbr = sdo.do_nbr AND sdi.do_iss_dt = sdo.do_iss_dt
                     AND sdo.port_cd = dcltn.port_cd (+) AND sdo.dcltn_isn = dcltn.dcltn_isn (+)
                     AND dcltn.dcltn_type_cd = dcltn_st.dcltn_type_cd (+) AND dcltn.dcltn_sta_cd = dcltn_st.dcltn_sta_cd (+)
                     AND dcltn.port_cd = l_imp.port_cd (+) AND dcltn.agent_nbr = l_imp.impr_nbr (+)
                     AND dcltn.brkr_port_cd = l_bkm.port_cd (+) AND dcltn.lic_type = l_bkm.lic_type (+)
                     AND dcltn.lic_nbr = l_bkm.lic_nbr (+)
                     AND dcltn.dcltn_nbr IS NOT NULL
                     AND sdi.mfst_port_cd = vbi.port_cd (+) AND sdi.mfst_type = vbi.mfst_type (+) AND sdi.mfst_dt = vbi.mfst_dt (+)
                     AND sdi.mfst_nbr = vbi.mfst_nbr (+) AND sdi.bl_seq = vbi.bl_seq (+) AND sdi.item_seq = vbi.item_seq (+)
                     AND vbi.port_cd = vc.port_cd (+) AND vbi.mfst_type = vc.mfst_type (+) AND vbi.mfst_nbr = vc.mfst_nbr (+)
                     AND vbi.mfst_dt = vc.mfst_dt (+) AND vbi.cntnr_seq = vc.cntnr_seq (+)
                     AND vc.cntnr_mrk IS NOT NULL
                     AND (dcltn_st.dcltn_sta_cd = v_p_dcltn_sta_cd OR v_p_dcltn_sta_cd IS NULL)
                     AND (TO_CHAR (dcltn.dcltn_dt, 'YYYY-MM-MI') BETWEEN v_start_dt AND v_end_dt
                          OR (v_start_dt IS NULL AND v_end_dt IS NULL))
                  UNION ALL
                  SELECT dcltn.dcltn_nbr dcltn_dcltn_nbr, NVL (vc.cntnr_mrk, '----') cntnr_mrk
                    FROM vssl_cntnrs vc, vssl_bl_items vbi, brkr_mstr l_bkm, importers l_imp, dcltn_status dcltn_st,
                         declarations dcltn, sea_dlvy_orders sdo, sea_dlvy_items sdi
                   WHERE v_branch = 'B'
                     AND sdo.dcltn_isn IS NOT NULL
                     AND sdi.port_cd = sdo.port_cd AND sdi.shpg_agnt_nbr = sdo.shpg_agnt_nbr
                     AND sdi.do_nbr = sdo.do_nbr AND sdi.do_iss_dt = sdo.do_iss_dt
                     AND sdo.port_cd = dcltn.port_cd (+) AND sdo.dcltn_isn = dcltn.dcltn_isn (+)
                     AND dcltn.dcltn_type_cd = dcltn_st.dcltn_type_cd (+) AND dcltn.dcltn_sta_cd = dcltn_st.dcltn_sta_cd (+)
                     AND dcltn.port_cd = l_imp.port_cd (+) AND dcltn.agent_nbr = l_imp.impr_nbr (+)
                     AND dcltn.brkr_port_cd = l_bkm.port_cd (+) AND dcltn.lic_type = l_bkm.lic_type (+)
                     AND dcltn.lic_nbr = l_bkm.lic_nbr (+)
                     AND dcltn.dcltn_nbr IS NOT NULL
                     AND sdi.mfst_port_cd = vbi.port_cd (+) AND sdi.mfst_type = vbi.mfst_type (+) AND sdi.mfst_dt = vbi.mfst_dt (+)
                     AND sdi.mfst_nbr = vbi.mfst_nbr (+) AND sdi.bl_seq = vbi.bl_seq (+) AND sdi.item_seq = vbi.item_seq (+)
                     AND vbi.port_cd = vc.port_cd (+) AND vbi.mfst_type = vc.mfst_type (+) AND vbi.mfst_nbr = vc.mfst_nbr (+)
                     AND vbi.mfst_dt = vc.mfst_dt (+) AND vbi.cntnr_seq = vc.cntnr_seq (+)
                     AND vc.cntnr_mrk IS NOT NULL
                     AND (dcltn_st.dcltn_sta_cd = v_p_dcltn_sta_cd OR v_p_dcltn_sta_cd IS NULL)
                     AND (TO_CHAR (dcltn.dcltn_dt, 'YYYY-MM-MI') BETWEEN v_start_dt AND v_end_dt
                          OR (v_start_dt IS NULL AND v_end_dt IS NULL))
                     AND vc.cntnr_mrk NOT IN
                         (SELECT vc2.cntnr_mrk
                            FROM dcltn_gate_trans dgt, sea_dlvy_orders sdo2, sea_dlvy_items sdi2, vssl_bl_items vss, vssl_cntnrs vc2
                           WHERE sdo2.port_cd = dgt.port_cd AND sdo2.shpg_agnt_nbr = dgt.sea_shpg_agnt_nbr
                             AND sdo2.do_nbr = dgt.sea_dlvy_nbr AND sdo2.do_iss_dt = dgt.sea_dlvy_dt
                             AND sdo2.port_cd = sdi2.port_cd AND sdo2.shpg_agnt_nbr = sdi2.shpg_agnt_nbr
                             AND sdo2.do_nbr = sdi2.do_nbr AND sdo2.do_iss_dt = sdi2.do_iss_dt
                             AND vss.port_cd = sdi2.mfst_port_cd AND vss.mfst_type = sdi2.mfst_type
                             AND vss.mfst_nbr = sdi2.mfst_nbr AND vss.mfst_dt = sdi2.mfst_dt
                             AND vss.bl_seq = sdi2.bl_seq AND vss.item_seq = sdi2.item_seq
                             AND vc2.port_cd = vss.port_cd AND vc2.mfst_type = vss.mfst_type AND vc2.mfst_nbr = vss.mfst_nbr
                             AND vc2.mfst_dt = vss.mfst_dt AND vc2.cntnr_seq = vss.cntnr_seq
                             AND dgt.dgt_type = 2 AND dgt.dcltn_isn = dcltn.dcltn_isn
                          UNION
                          SELECT vc2.cntnr_mrk
                            FROM dcltn_gate_trans dgt, sea_dlvy_items sdi2, vssl_bl_items vss, vssl_cntnrs vc2
                           WHERE sdi2.port_cd = dgt.port_cd AND sdi2.shpg_agnt_nbr = dgt.sea_shpg_agnt_nbr
                             AND sdi2.do_nbr = dgt.sea_dlvy_nbr AND sdi2.do_iss_dt = dgt.sea_dlvy_dt
                             AND sdi2.prcsd_item_seq = dgt.sea_item_seq
                             AND vss.port_cd = sdi2.mfst_port_cd AND vss.mfst_type = sdi2.mfst_type
                             AND vss.mfst_nbr = sdi2.mfst_nbr AND vss.mfst_dt = sdi2.mfst_dt
                             AND vss.bl_seq = sdi2.bl_seq AND vss.item_seq = sdi2.item_seq
                             AND vc2.port_cd = vss.port_cd AND vc2.mfst_type = vss.mfst_type AND vc2.mfst_nbr = vss.mfst_nbr
                             AND vc2.mfst_dt = vss.mfst_dt AND vc2.cntnr_seq = vss.cntnr_seq
                             AND dgt.dgt_type = 3 AND dgt.dcltn_isn = dcltn.dcltn_isn)
                  UNION ALL
                  SELECT dcltn.dcltn_nbr dcltn_dcltn_nbr, NVL (vc.cntnr_mrk, '----') cntnr_mrk
                    FROM vssl_cntnrs vc, vssl_bl_items vbi, brkr_mstr l_bkm, importers l_imp, dcltn_status dcltn_st,
                         declarations dcltn, sea_dlvy_orders sdo, sea_dlvy_items sdi, coll_orders
                   WHERE v_branch = 'C'
                     AND coll_orders.coll_ordr_nbr = dcltn.dcltn_nbr AND coll_orders.coll_ordr_dt = dcltn.dcltn_dt
                     AND (TO_CHAR (coll_orders.coll_dt, 'YYYY-MM-MI') >= v_start_dt_coll_dt OR v_start_dt_coll_dt IS NULL)
                     AND (TO_CHAR (coll_orders.coll_dt, 'YYYY-MM-MI') <= v_end_dt_coll_dt OR v_end_dt_coll_dt IS NULL)
                     AND coll_orders.coll_ordr_ctgry = dcltn.dcltn_type_cd AND coll_orders.coll_ordr_sta = 2
                     AND sdo.dcltn_isn IS NOT NULL
                     AND sdi.port_cd = sdo.port_cd AND sdi.shpg_agnt_nbr = sdo.shpg_agnt_nbr
                     AND sdi.do_nbr = sdo.do_nbr AND sdi.do_iss_dt = sdo.do_iss_dt
                     AND sdo.port_cd = dcltn.port_cd (+) AND sdo.dcltn_isn = dcltn.dcltn_isn (+)
                     AND dcltn.dcltn_type_cd = dcltn_st.dcltn_type_cd (+) AND dcltn.dcltn_sta_cd = dcltn_st.dcltn_sta_cd (+)
                     AND dcltn.port_cd = l_imp.port_cd (+) AND dcltn.agent_nbr = l_imp.impr_nbr (+)
                     AND dcltn.brkr_port_cd = l_bkm.port_cd (+) AND dcltn.lic_type = l_bkm.lic_type (+)
                     AND dcltn.lic_nbr = l_bkm.lic_nbr (+)
                     AND dcltn.dcltn_nbr IS NOT NULL
                     AND sdi.mfst_port_cd = vbi.port_cd (+) AND sdi.mfst_type = vbi.mfst_type (+) AND sdi.mfst_dt = vbi.mfst_dt (+)
                     AND sdi.mfst_nbr = vbi.mfst_nbr (+) AND sdi.bl_seq = vbi.bl_seq (+) AND sdi.item_seq = vbi.item_seq (+)
                     AND vbi.port_cd = vc.port_cd (+) AND vbi.mfst_type = vc.mfst_type (+) AND vbi.mfst_nbr = vc.mfst_nbr (+)
                     AND vbi.mfst_dt = vc.mfst_dt (+) AND vbi.cntnr_seq = vc.cntnr_seq (+)
                     AND vc.cntnr_mrk IS NOT NULL
                     AND (dcltn_st.dcltn_sta_cd = v_p_dcltn_sta_cd OR v_p_dcltn_sta_cd IS NULL)
                     AND (TO_CHAR (dcltn.dcltn_dt, 'YYYY-MM-MI') BETWEEN v_start_dt AND v_end_dt
                          OR (v_start_dt IS NULL AND v_end_dt IS NULL))
                     AND vc.cntnr_mrk NOT IN
                         (SELECT vc2.cntnr_mrk
                            FROM dcltn_gate_trans dgt, sea_dlvy_orders sdo2, sea_dlvy_items sdi2, vssl_bl_items vss, vssl_cntnrs vc2
                           WHERE sdo2.port_cd = dgt.port_cd AND sdo2.shpg_agnt_nbr = dgt.sea_shpg_agnt_nbr
                             AND sdo2.do_nbr = dgt.sea_dlvy_nbr AND sdo2.do_iss_dt = dgt.sea_dlvy_dt
                             AND sdo2.port_cd = sdi2.port_cd AND sdo2.shpg_agnt_nbr = sdi2.shpg_agnt_nbr
                             AND sdo2.do_nbr = sdi2.do_nbr AND sdo2.do_iss_dt = sdi2.do_iss_dt
                             AND vss.port_cd = sdi2.mfst_port_cd AND vss.mfst_type = sdi2.mfst_type
                             AND vss.mfst_nbr = sdi2.mfst_nbr AND vss.mfst_dt = sdi2.mfst_dt
                             AND vss.bl_seq = sdi2.bl_seq AND vss.item_seq = sdi2.item_seq
                             AND vc2.port_cd = vss.port_cd AND vc2.mfst_type = vss.mfst_type AND vc2.mfst_nbr = vss.mfst_nbr
                             AND vc2.mfst_dt = vss.mfst_dt AND vc2.cntnr_seq = vss.cntnr_seq
                             AND dgt.dgt_type = 2 AND dgt.dcltn_isn = dcltn.dcltn_isn
                          UNION
                          SELECT vc2.cntnr_mrk
                            FROM dcltn_gate_trans dgt, sea_dlvy_items sdi2, vssl_bl_items vss, vssl_cntnrs vc2
                           WHERE sdi2.port_cd = dgt.port_cd AND sdi2.shpg_agnt_nbr = dgt.sea_shpg_agnt_nbr
                             AND sdi2.do_nbr = dgt.sea_dlvy_nbr AND sdi2.do_iss_dt = dgt.sea_dlvy_dt
                             AND sdi2.prcsd_item_seq = dgt.sea_item_seq
                             AND vss.port_cd = sdi2.mfst_port_cd AND vss.mfst_type = sdi2.mfst_type
                             AND vss.mfst_nbr = sdi2.mfst_nbr AND vss.mfst_dt = sdi2.mfst_dt
                             AND vss.bl_seq = sdi2.bl_seq AND vss.item_seq = sdi2.item_seq
                             AND vc2.port_cd = vss.port_cd AND vc2.mfst_type = vss.mfst_type AND vc2.mfst_nbr = vss.mfst_nbr
                             AND vc2.mfst_dt = vss.mfst_dt AND vc2.cntnr_seq = vss.cntnr_seq
                             AND dgt.dgt_type = 3 AND dgt.dcltn_isn = dcltn.dcltn_isn)
                   ORDER BY 2 DESC)
        LOOP
            IF v_col = 0 THEN
                dbms_lob.append (retVal, '<tr>');
            END IF;
            dbms_lob.append (retVal, HTML_CELL (q.cntnr_mrk));
            v_col := v_col + 1;
            IF v_col = 4 THEN
                dbms_lob.append (retVal, '</tr>');
                v_col := 0;
            END IF;
            IF q.dcltn_dcltn_nbr IS NOT NULL THEN
                v_dcltn_count := v_dcltn_count + 1;   -- count (DCLTN_DCLTN_NBR)
            END IF;
            v_cntnr_count := v_cntnr_count + 1;       -- count (CNTNR_MRK), never NULL (NVL '----')
        END LOOP;
        IF v_col > 0 THEN
            FOR i IN v_col + 1 .. 4 LOOP
                dbms_lob.append (retVal, '<td></td>');
            END LOOP;
            dbms_lob.append (retVal, '</tr>');
        END IF;
        dbms_lob.append (retVal, '</tbody></table>');
        -- B_1 / F_2 (V_DCLTN_NBR), B_2 / F_1 (V_CNTNR_MRK)
        dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                 || LABEL_VALUE ('إجمالى عدد  المعاملات', v_dcltn_count) || '</td><td>'
                                 || LABEL_VALUE ('إجمالى عدد  الحـاويـات', v_cntnr_count) || '</td></tr></tbody></table>');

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
    END ARD_SPSS8811;
END SPSS8811_ARD;
/
SHOW ERRORS


CREATE OR REPLACE PUBLIC SYNONYM SPSS8811_ARD FOR LIB_APX_USR.SPSS8811_ARD;


GRANT EXECUTE ON LIB_APX_USR.SPSS8811_ARD TO LIB_USR;

GRANT EXECUTE ON LIB_APX_USR.SPSS8811_ARD TO SECURITY_DEFAULT;

GRANT EXECUTE ON LIB_APX_USR.SPSS8811_ARD TO SECURITY_PROD;

GRANT EXECUTE ON LIB_APX_USR.SPSS8811_ARD TO CUSTOMS;
