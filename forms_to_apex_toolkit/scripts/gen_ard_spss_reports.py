# -*- coding: utf-8 -*-
"""
gen_ard_spss_reports.py - the SPSS Oracle Reports called by SPSS2110 (forms/SPSS/reports/*.xml) as ARD packages.

Pattern : as scripts/gen_ard_impr_reports.py (user decision 2026-11-25, Forms_to_APEX standard 13-c): ARD_<REPORT>
          (P_PARAMETER1..n) RETURN CLOB builds the report as HTML, the ARD server (ardpdf) makes the PDF. The shared
          pieces (spec header, styles, IMPR margin, grants) are imported from gen_ard_impr_reports.py; each report is
          written below by hand from its RDF (data model, formulas, layout). RDF formula columns keep their names and
          code (bind variables become parameters). Date parameters are text 'YYYY-MM-MI' (as DCLN3300_ARD).
Reports : (a) called by the SPSS2110 functions through SPSS2110.CALL_FUNCTION (print_report: the report module of the
          function, SC_SYSTEM_OBJECTS.FUN_MODULE). The function -> report pairs come from the report contents (the SC
          data is not in the repository) - confirm them at UAT:
            PRINT_UNLOAD_PERMIT -> spss8115 (تصريح تفريغ: "ويسمح لها بالتفريغ", arrival date)
            PRINT_TRAVEL_PERMIT -> spss8116 (تصريح سفر: "ويسمح لها بالسفر", departure ports)
            PRINT_MNFST_DTLS    -> spss8680 (transshipped items of the load permits: the ADJ_FUNS condition)
          Parameters of the three (SPSS2110.CALL_FUNCTION sends them in this order): P_PORT_CD, P_MFST_TYPE, P_MFST_NBR,
          P_MFST_DT 'YYYY-MM-MI', P_CURR_PORT_CD, P_MODULE_NAME, P_REPORT_NO.
          (b) SPSS report screens (report parameter forms, one page each, model gen_apex_spss8809.py): the RDF of the
          form SPSS<n> is the entry SPSS<n> here, called by SPSS<n>.PRINT_SPSS<n>_ARD (ardpdf link). First: SPSS8809
          (2026-12-06). Next report form: copy the SPSS8809 block below (params, layout, formulas, vars, data), set
          date= to the day of the change, add it to REPORTS and run "python3 -I scripts/gen_ard_spss_reports.py SPSS<n>";
          the other reports must stay byte-identical (run without arguments and compare).
Writes  : plsql/<folder>/<REPORT>_ARD_spec.sql / <REPORT>_ARD_body.sql (folder = the form that calls the report:
          SPSS2110 for (a), SPSS<n> for a report screen)

Usage (from forms_to_apex_toolkit):  python3 -I scripts/gen_ard_spss_reports.py [SPSS8115 ...]
"""
import os, sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen_ard_impr_reports as impr   # noqa: E402

ROOT = impr.ROOT
DATE, DATE_DMY, VERSION = '2026-11-30', '30-11-2026', '001'
CALLER = ('page 2110 (SPSS2110) function %s through SPSS2110.CALL_FUNCTION (ardpdf link; '
          'plsql/SPSS2110/spss2110_body.sql print_report).')
PARAMS = [('P_PORT_CD', 'جمرك المانفيست'),
          ('P_MFST_TYPE', 'نوع المانفيست'),
          ('P_MFST_NBR', 'رقم المانفيست'),
          ('P_MFST_DT', "تاريخ المانفيست 'YYYY-MM-MI' (الفورم بيبعته 'MI-MM-RRRR')"),
          ('P_CURR_PORT_CD', 'جمرك المستخدم'),
          ('P_MODULE_NAME', 'عنوان التقرير (SYS_ANAME)'),
          ('P_REPORT_NO', 'رقم التقرير (:GLOBAL.SYSTEM_OBJ - SEQ_NO)')]
VARS = r"""        v_p_port_cd            VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_p_mfst_type          VARCHAR2 (100) := TRIM (P_PARAMETER2);
        v_p_mfst_nbr           VARCHAR2 (100) := TRIM (P_PARAMETER3);
        v_p_mfst_dt            DATE := TO_DATE (P_PARAMETER4, 'YYYY-MM-MI');
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER5);
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER6;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER7;
"""

# ----------------------------------------------------------------------------- the two permits (spss8115 / spss8116)
PERMIT_CSS = ('.permit{ width:100%; margin:4px 0; }\n'
              '.permit td{ font-size:13px; padding:5px 6px; vertical-align:top; }\n'
              '.permit td.lbl{ color:#0e0f50; width:22%; }\n'
              '.permit td.val{ color:#000000; }\n'
              '.letter{ font-size:14px; line-height:2.2; margin:18px 0 6px 0; }\n'
              '.sign td{ font-size:13px; padding:10px 6px; color:#0e0f50; }\n')


def permit_header():
    """margin of the permits: title P_MODULE_NAME (F_1_SEC1) + footer report number / dates / page (no logo, no port
    name: the RDF margin has none - the permit is printed on the letterhead)"""
    return r"""
        -- الهامش في الـ RDF: العنوان P_MODULE_NAME بس، وتحت رقم التقرير والتاريخين ورقم الصفحة (مفيش لوجو ولا اسم جمرك)
        dbms_lob.append (retVal, '
<div class="MRD-BODYMaster" dir="rtl">
<div class="MRD-Header"><table border="0" cellpadding="1" cellspacing="1" style="width:100%;"><tbody><tr><td></td></tr></tbody></table></div>
<div class="MRD-Body">
<table class="main-table" style="width: 100%;">
<thead>
  <tr>
    <td><div class="ARDHeader">
      <p style="text-align:center;margin:60px 2px 20px 2px;"><span style="color:#0e0f50;font-size:16px;font-weight:bold;">' || APEX_ESCAPE.HTML (v_p_module_name) || '</span></p>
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
"""


def cf_count(name, sql):
    """RDF formula column returning a number (valueIfNull 0 in the RDF -> NVL in the caller)"""
    return ('\n    -- %sFormula من الـ RDF (الـ binds :PORT_CD / :MFST_TYPE / :MFST_NBR / :MFST_DT بقت parameters)\n'
            '    FUNCTION %sFormula (PORT_CD NUMBER, MFST_TYPE NUMBER, MFST_NBR NUMBER, MFST_DT DATE) RETURN NUMBER IS\n'
            '    V_COUNT NUMBER;\n    begin\n%s\n      RETURN (V_COUNT);\n    end;\n') % (name, name, sql)


COUNT_FORMULAS = {
    'CF_1': r"""      SELECT COUNT (*)
      INTO   V_COUNT
      FROM   VSSL_BLS VB
      WHERE  VB.PORT_CD    = CF_1Formula.PORT_CD
      AND    VB.MFST_TYPE  = CF_1Formula.MFST_TYPE
      AND    VB.MFST_NBR   = CF_1Formula.MFST_NBR
      AND    VB.MFST_DT    = CF_1Formula.MFST_DT
      AND    VB.BL_STA_CD NOT IN (11, 32, 38);""",
    'CF_2': r"""      SELECT COUNT (DISTINCT VC.CNTNR_SEQ) INTO V_COUNT
      FROM VSSL_CNTNRS VC, VSSL_BL_ITEMS VBI, CNTNR_TYPES CT
      WHERE VC.PORT_CD = CF_2Formula.PORT_CD
        AND VC.MFST_TYPE = CF_2Formula.MFST_TYPE
        AND VC.MFST_NBR = CF_2Formula.MFST_NBR
        AND VC.MFST_DT = CF_2Formula.MFST_DT
        AND VC.CNTNR_SEQ IS NOT NULL
        AND VC.SHPMT_TYPE_CD != 8
        AND NVL(VC.CNTNR_STA_CD,0) != 2
        AND VC.PORT_CD = VBI.PORT_CD
        AND VC.MFST_TYPE = VBI.MFST_TYPE
        AND VC.MFST_NBR = VBI.MFST_NBR
        AND VC.MFST_DT = VBI.MFST_DT
        AND VC.CNTNR_SEQ = VBI.CNTNR_SEQ
        AND VC.CNTNR_TYPE_CD = CT.CNTNR_TYPE_CD
        AND CT.TYPE_SIZE < 40;""",
    'CF_2_40': r"""      SELECT COUNT (DISTINCT VC.CNTNR_SEQ) INTO V_COUNT
      FROM VSSL_CNTNRS VC, VSSL_BL_ITEMS VBI, CNTNR_TYPES CT
      WHERE VC.PORT_CD = CF_2_40Formula.PORT_CD
        AND VC.MFST_TYPE = CF_2_40Formula.MFST_TYPE
        AND VC.MFST_NBR = CF_2_40Formula.MFST_NBR
        AND VC.MFST_DT = CF_2_40Formula.MFST_DT
        AND VC.CNTNR_SEQ IS NOT NULL
        AND VC.SHPMT_TYPE_CD != 8
        AND NVL(VC.CNTNR_STA_CD,0) != 2
        AND VC.PORT_CD = VBI.PORT_CD
        AND VC.MFST_TYPE = VBI.MFST_TYPE
        AND VC.MFST_NBR = VBI.MFST_NBR
        AND VC.MFST_DT = VBI.MFST_DT
        AND VC.CNTNR_SEQ = VBI.CNTNR_SEQ
        AND VC.CNTNR_TYPE_CD = CT.CNTNR_TYPE_CD
        AND CT.TYPE_SIZE >= 40;""",
    'CF_3': r"""      SELECT SUM(VBI.ACTL_QTY) INTO V_COUNT
      FROM VSSL_BLS VB, VSSL_BL_ITEMS VBI, SEA_GOODS_TYPES SGT
      WHERE VB.PORT_CD = CF_3Formula.PORT_CD
        AND VB.MFST_TYPE = CF_3Formula.MFST_TYPE
        AND VB.MFST_NBR = CF_3Formula.MFST_NBR
        AND VB.MFST_DT = CF_3Formula.MFST_DT
        AND VB.PORT_CD = VBI.PORT_CD
        AND VB.MFST_TYPE = VBI.MFST_TYPE
        AND VB.MFST_NBR = VBI.MFST_NBR
        AND VB.MFST_DT = VBI.MFST_DT
        AND VB.BL_SEQ = VBI.BL_SEQ
        AND SGT.MARK_REQ = 1
        AND VBI.GDS_TYPE_CD = SGT.GDS_TYPE_CD;""",
    'CF_4': r"""      SELECT SUM(VBI.ACTL_WGT) INTO V_COUNT
      FROM VSSL_BLS VB, VSSL_BL_ITEMS VBI
      WHERE VB.PORT_CD = CF_4Formula.PORT_CD
        AND VB.MFST_TYPE = CF_4Formula.MFST_TYPE
        AND VB.MFST_NBR = CF_4Formula.MFST_NBR
        AND VB.MFST_DT = CF_4Formula.MFST_DT
        AND VB.PORT_CD = VBI.PORT_CD
        AND VB.MFST_TYPE = VBI.MFST_TYPE
        AND VB.MFST_NBR = VBI.MFST_NBR
        AND VB.MFST_DT = VBI.MFST_DT
        AND VB.BL_SEQ = VBI.BL_SEQ
        AND VB.SHPMT_TYPE_CD IN (4 , 9);""",
    'CF_5': r"""      SELECT COUNT (DISTINCT VC.CNTNR_SEQ) INTO V_COUNT
      FROM VSSL_CNTNRS VC,VSSL_BL_ITEMS VBI
      WHERE VC.PORT_CD = CF_5Formula.PORT_CD
        AND VC.MFST_TYPE = CF_5Formula.MFST_TYPE
        AND VC.MFST_NBR = CF_5Formula.MFST_NBR
        AND VC.MFST_DT = CF_5Formula.MFST_DT
        AND VC.CNTNR_SEQ IS NOT NULL
        AND VC.SHPMT_TYPE_CD = 8
        AND NVL(VC.CNTNR_STA_CD,0) != 2
        AND VC.PORT_CD = VBI.PORT_CD
        AND VC.MFST_TYPE = VBI.MFST_TYPE
        AND VC.MFST_NBR = VBI.MFST_NBR
        AND VC.MFST_DT = VBI.MFST_DT
        AND VC.CNTNR_SEQ = VBI.CNTNR_SEQ;""",
    'CF_6': r"""      SELECT SUM(VBI.ACTL_QTY) INTO V_COUNT
      FROM VSSL_BLS VB, VSSL_BL_ITEMS VBI
      WHERE VB.PORT_CD = CF_6Formula.PORT_CD
        AND VB.MFST_TYPE = CF_6Formula.MFST_TYPE
        AND VB.MFST_NBR = CF_6Formula.MFST_NBR
        AND VB.MFST_DT = CF_6Formula.MFST_DT
        AND VB.PORT_CD = VBI.PORT_CD
        AND VB.MFST_TYPE = VBI.MFST_TYPE
        AND VB.MFST_NBR = VBI.MFST_NBR
        AND VB.MFST_DT = VBI.MFST_DT
        AND VB.BL_SEQ = VBI.BL_SEQ
        AND VB.SHPMT_TYPE_CD = 10;""",
}

PERMIT_FORMULAS = r"""
    -- DPTR_ROTSFormula من الـ RDF: دول مسار الرحلة (أول 10)، الـ binds :P_PORT_CD / :P_MFST_TYPE / :MFST_NBR / :MFST_DT
    FUNCTION DPTR_ROTSFormula (P_PORT_CD VARCHAR2, P_MFST_TYPE VARCHAR2, PORT_CD NUMBER, MFST_NBR NUMBER, MFST_DT DATE,
                               MFST_TYPE NUMBER) RETURN VARCHAR2 IS
    CURSOR C_M_R IS
    SELECT CN.CRTY_ARBC_NAME
    FROM MFST_ROUTES MR , COUNTRIES CN
    WHERE MR.PORT_CD = DPTR_ROTSFormula.P_PORT_CD AND MR.MFST_TYPE = DPTR_ROTSFormula.P_MFST_TYPE
    AND MR.MFST_NBR = DPTR_ROTSFormula.MFST_NBR AND MR.MFST_DT = DPTR_ROTSFormula.MFST_DT
    AND MR.CTRY_CD = CN.CTRY_CD
    AND MR.BL_SEQ IS NULL
    ORDER BY MR.PORT_CD , MR.MFST_TYPE , MR.MFST_DT  , MR.MFST_NBR, MR.ROUTE_ISN DESC  ;

    ROUTES VARCHAR2(200);
    RT_ROU_NM  VARCHAR2(300);
    CNT NUMBER := 0;
    BEGIN
    RT_ROU_NM := '  ' ;
    if PORT_CD is not null and MFST_NBR is not null and MFST_TYPE is not null and MFST_DT is not null then
      OPEN C_M_R;
      LOOP
        FETCH C_M_R INTO ROUTES;
       EXIT WHEN CNT = 10 ;
        EXIT WHEN C_M_R%NOTFOUND;
        IF CNT = 0 THEN
        	 RT_ROU_NM := RT_ROU_NM ||' '|| ROUTES ;
        ELSE
      		 RT_ROU_NM := RT_ROU_NM || ' ' ||'    ''    ' ||' '|| ROUTES ;
        END IF;
       CNT := CNT +1;
      END LOOP;
      CLOSE C_M_R;
      else
      rt_rou_nm := '';
      end if;
       RETURN RT_ROU_NM;
       EXCEPTION
         WHEN NO_DATA_FOUND THEN
          RETURN NULL;
         WHEN OTHERS THEN
           RAISE;
    END ;

    -- CF_PORT_NAMEFormula من الـ RDF: اسم الجمرك من غير أول 5 حروف (للسطر "المكرم مدير إدارة")
    FUNCTION CF_PORT_NAMEFormula (PORT_CD NUMBER) RETURN VARCHAR2 IS
    PORT_NM VARCHAR2(50);
    begin
      SELECT SUBSTR( PORT_NAME , 6, length(PORT_NAME ) ) INTO PORT_NM
      FROM SD_PORTS
      WHERE SD_PORTS.PORT_CD = CF_PORT_NAMEFormula.PORT_CD;
      RETURN PORT_NM ;
    EXCEPTION
    	WHEN NO_DATA_FOUND THEN
    	RETURN '';
    end;
""" + ''.join(cf_count(n, COUNT_FORMULAS[n]) for n in ('CF_1', 'CF_2', 'CF_2_40', 'CF_3', 'CF_4', 'CF_5', 'CF_6'))

PERMIT_DECLS = ("    FUNCTION DPTR_ROTSFormula (P_PORT_CD VARCHAR2, P_MFST_TYPE VARCHAR2, PORT_CD NUMBER, MFST_NBR NUMBER,\n"
                "                               MFST_DT DATE, MFST_TYPE NUMBER) RETURN VARCHAR2;\n"
                "    FUNCTION CF_PORT_NAMEFormula (PORT_CD NUMBER) RETURN VARCHAR2;\n"
                + ''.join('    FUNCTION %sFormula (PORT_CD NUMBER, MFST_TYPE NUMBER, MFST_NBR NUMBER, MFST_DT DATE) RETURN NUMBER;\n' % n
                          for n in ('CF_1', 'CF_2', 'CF_2_40', 'CF_3', 'CF_4', 'CF_5', 'CF_6')))


def row(label, value, left_label=None, left_value=None):
    """one line of the permit: label : value (+ the second column of the RDF, عدد الحاويات 40 قدم)"""
    right = "'<tr><td class=\"lbl\">%s</td>' || HTML_CELL (%s, 'color:#000000;')" % (label, value)
    if left_label:
        left = " || '<td class=\"lbl\">%s</td>' || HTML_CELL (%s, 'color:#000000;') || '</tr>'" % (left_label, left_value)
    else:
        left = " || '<td></td><td></td></tr>'"
    return right + left


def count_rows(cond_frame):
    """frames M_x of the counts: a line prints only when its formula is > 0 (M_xFormatTrigger)"""
    lines = []
    lines.append("                dbms_lob.append (retVal, %s);" %
                 row('عدد البوالص :', 'NVL (v_cf_1, 0)'))
    lines.append("                dbms_lob.append (retVal, %s);" %
                 row('عدد الحاويات النمطية :', 'NVL (v_cf_2, 0)', 'عدد الحاويات 40 قدم :', 'NVL (v_cf_2_40, 0)'))
    for frame, cf, label in cond_frame:
        lines.append("                IF NVL (v_%s, 0) > 0 THEN   -- %sFormatTrigger\n"
                     "                    dbms_lob.append (retVal, %s);\n                END IF;"
                     % (cf.lower(), frame, row(label, 'NVL (v_%s, 0)' % cf.lower())))
    return '\n'.join(lines) + '\n'


def permit_report(name, file_, title, origin_label, allowed_text, date_row, frames, counts_condition, notes, caller):
    counts = count_rows(frames)
    if counts_condition:
        counts = ("                IF %s THEN\n" % counts_condition[0]
                  + '\n'.join('    ' + l if l.strip() else l for l in counts.rstrip('\n').split('\n'))
                  + "\n                END IF;\n")
    date_sql = ("VMF.MFST_DT = v_p_mfst_dt" if name == 'SPSS8115'
                else "TO_CHAR (VMF.MFST_DT, 'RRRR-MM-MI') = TO_CHAR (v_p_mfst_dt, 'RRRR-MM-MI')")
    extra_col = ("VMF.ARRVL_DT          ARRVL_DT,\n                             ' '                   RASHIF_NBR"
                 if name == 'SPSS8115' else "VMF.DPTR_DT           DPTR_DT")
    return dict(
        name=name, folder='SPSS2110', file=file_, query='Q_1 (VSSL_MFSTS, SHIPS, COUNTRIES, SHPG_AGNTS)', title=title,
        caller=caller, params=PARAMS, notes=notes, decls=PERMIT_DECLS, logo=False,
        layout=['Layout of %s.rdf (Portrait, right to left):' % file_.split('.')[0],
                '  margin : title P_MODULE_NAME, footer report number + dates + page',
                '  R_1 (G_PORT_CD, one manifest): label : value lines (ship, nationality, voyage, agent, %s%s),' % (
                    origin_label.strip(' :'), ', berth, arrival date' if name == 'SPSS8115' else ''),
                '  frame of the counts (BLs, standard / 40 ft containers, vehicles, bulk weight, empty containers,',
                '  livestock; a line prints only when its formula is > 0)%s,' % (
                    ' - the whole frame only for an export manifest (M_5FormatTrigger: P_MFST_TYPE <> 1)'
                    if counts_condition else ''),
                '  then "المكرم مدير إدارة <port>", "%s" and the signature block.' % allowed_text],
        formulas=PERMIT_FORMULAS, vars=VARS + r"""        v_cf_1                 NUMBER;
        v_cf_2                 NUMBER;
        v_cf_2_40              NUMBER;
        v_cf_3                 NUMBER;
        v_cf_4                 NUMBER;
        v_cf_5                 NUMBER;
        v_cf_6                 NUMBER;
""", init='', size='A4 portrait', css=PERMIT_CSS, header=permit_header(),
        data=r"""
        FOR q IN (SELECT VMF.PORT_CD            PORT_CD,
                         VMF.MFST_DT            MFST_DT,
                         VMF.MFST_TYPE          MFST_TYPE,
                         VMF.VYG_NBR            VYG_NBR,
                         """ + extra_col + r""",
                         VMF.MFST_NBR           MFST_NBR,
                         SP.VSSL_ARBC_NAME      VSSL_ARBC_NAME,
                         CNT.CRTY_ARBC_NAME     CRTY_ARBC_NAME,
                         SPA.AGNT_ARBC_NAME     AGNT_ARBC_NAME
                    FROM VSSL_MFSTS VMF, SHIPS SP, COUNTRIES CNT, SHPG_AGNTS SPA
                   WHERE VMF.PORT_CD = SP.PORT_CD
                     AND VMF.SHIP_CD = SP.SHIP_CD
                     AND SP.NTLY_CTRY_CD = CNT.CTRY_CD
                     AND VMF.SHPG_AGNT_NBR = SPA.SHPG_AGNT_NBR
                     AND VMF.MFST_TYPE = v_p_mfst_type
                     AND VMF.PORT_CD = v_p_port_cd
                     AND VMF.MFST_NBR = v_p_mfst_nbr
                     AND """ + date_sql + r""")
        LOOP
            -- R_1: formula columns of the group
            v_cf_1    := CF_1Formula (q.PORT_CD, q.MFST_TYPE, q.MFST_NBR, q.MFST_DT);
            v_cf_2    := CF_2Formula (q.PORT_CD, q.MFST_TYPE, q.MFST_NBR, q.MFST_DT);
            v_cf_2_40 := CF_2_40Formula (q.PORT_CD, q.MFST_TYPE, q.MFST_NBR, q.MFST_DT);
            v_cf_3    := CF_3Formula (q.PORT_CD, q.MFST_TYPE, q.MFST_NBR, q.MFST_DT);
            v_cf_4    := CF_4Formula (q.PORT_CD, q.MFST_TYPE, q.MFST_NBR, q.MFST_DT);
            v_cf_5    := CF_5Formula (q.PORT_CD, q.MFST_TYPE, q.MFST_NBR, q.MFST_DT);
            v_cf_6    := CF_6Formula (q.PORT_CD, q.MFST_TYPE, q.MFST_NBR, q.MFST_DT);
            dbms_lob.append (retVal, '<table class="permit" dir="rtl"><tbody>');
            dbms_lob.append (retVal, """ + row('اسم الباخرة :', 'q.VSSL_ARBC_NAME') + r""");
            dbms_lob.append (retVal, """ + row('جنسيتها :', 'q.CRTY_ARBC_NAME') + r""");
            dbms_lob.append (retVal, """ + row('رقم الرحلة :', 'q.VYG_NBR') + r""");
            dbms_lob.append (retVal, """ + row('الوكيل الملاحي :', 'q.AGNT_ARBC_NAME') + r""");
            dbms_lob.append (retVal, """ + row(origin_label, 'DPTR_ROTSFormula (v_p_port_cd, v_p_mfst_type, q.PORT_CD, q.MFST_NBR, q.MFST_DT, q.MFST_TYPE)') + r""");
""" + date_row + r"""            dbms_lob.append (retVal, '</tbody></table><table class="permit" dir="rtl"><tbody>');
""" + counts.replace('                ', '            ', 1).replace('\n                ', '\n            ') + r"""            dbms_lob.append (retVal, '</tbody></table>');
            dbms_lob.append (retVal, '<p class="letter" dir="rtl"><span class="lbl" style="font-size:14px;">المكرم مدير إدارة </span>'
                                     || APEX_ESCAPE.HTML (CF_PORT_NAMEFormula (q.PORT_CD)) || '</p>'
                                     || '<p class="letter" dir="rtl" style="text-align:center;">""" + allowed_text + r"""</p>');
            dbms_lob.append (retVal, '<table class="sign" dir="rtl" style="width:100%;margin-top:20px;"><tbody>
<tr><td style="width:50%;">المراقب الجمركي</td><td style="width:50%;">مدير الأمن الجمركي</td></tr>
<tr><td>الاسم :</td><td></td></tr>
<tr><td>التوقيع :</td><td style="text-align:center;">الختم</td></tr>
</tbody></table>');
        END LOOP;
""")


SPSS8115 = permit_report(
    'SPSS8115', 'spss8115.xml', 'تصريح تفريغ باخرة', 'جهة القدوم :', 'تم استكمال الإجراءات الجمركية ويسمح لها بالتفريغ',
    r"""            dbms_lob.append (retVal, """ + row('رقم الرصيف :', 'q.RASHIF_NBR') + r""");
            dbms_lob.append (retVal, """ + row('تاريخ الوصول :', "TO_CHAR (q.ARRVL_DT, 'MI-MM-YYYY') || ' هــــ'") + r""");
""",
    [('M_2', 'CF_3', 'عدد المركبات :'), ('M_3', 'CF_4', 'وزن السـايب :'), ('M_4', 'CF_5', 'عدد الحاويات الفارغة :'),
     ('M_5', 'CF_6', 'عدد المواشي :')],
    None,
    ['الفلتر: VMF.MFST_DT = TO_DATE(:P_MFST_DT, \'MI-MM-RRRR\') في الـ RDF؛ هنا التاريخ بيوصل \'YYYY-MM-MI\'.',
     'رقم الرصيف (RASHIF_NBR) في الـ RDF قيمته \' \' ثابتة، اتسابت زي ما هي.'],
    CALLER % 'PRINT_UNLOAD_PERMIT' + ' Also page 8115 (report screen SPSS8115) through SPSS8115.PRINT_SPSS8115_ARD (plsql/SPSS8115/spss8115_body.sql).')

SPSS8116 = permit_report(
    'SPSS8116', 'spss8116.xml', 'تصريح سفر باخرة', 'جهة المغادرة :', 'تم استكمال الإجراءات الجمركية ويسمح لها بالسفر',
    '',
    [('M_4', 'CF_3', 'عدد المركبات :'), ('M_3', 'CF_4', 'وزن السـايب :'), ('M_2', 'CF_5', 'عدد الحاويات الفارغة :'),
     ('M_1', 'CF_6', 'عدد المواشي :')],
    ('v_p_mfst_type <> 1',),
    ['الفلتر: TO_CHAR(VMF.MFST_DT,\'RRRR-MM-MI\') = TO_CHAR(:P_MFST_DT,\'RRRR-MM-MI\') زي الـ RDF.',
     'DPTR_DT بيتقرا في الكويري ومش بيطبع في الـ layout (زي الـ RDF).',
     'M_5FormatTrigger: إطار الأعداد كله بيتطبع بس لما نوع المانفيست مش 1 (وارد).'],
    CALLER % 'PRINT_TRAVEL_PERMIT' + ' Also page 8116 (report screen SPSS8116) through SPSS8116.PRINT_SPSS8116_ARD (plsql/SPSS8116/spss8116_body.sql).')

# ----------------------------------------------------------------------------- spss8680 (transshipped items)
SPSS8680 = dict(
    name='SPSS8680', folder='SPSS2110', file='spss8680.xml',
    query='CG$Q_TRNSHPMT_ITEMS (LOAD_PERMITS, TRANSHP_ITEMS, VSSL_BL_ITEMS, VSSL_BLS, VSSL_CNTNRS, VSSL_MFSTS, SHIPS)',
    title='بيانات أصناف المسافنة على المانفيست الصادر', caller=CALLER % 'PRINT_MNFST_DTLS', params=PARAMS,
    notes=['الفلتر زي الـ RDF: LP.PORT_CD = :P_PORT_CD (الفورم بيبعت P_PORT_CD)، والتاريخ TO_CHAR \'RRRR-MM-MI\'.',
           'P_ADD_WHERE و START_DT / END_DT / P_SHPG_AGNT_NBR مش مستعملين في الكويري، اتشالوا.'],
    decls=impr.PORT_NAME_TRIGGER_DECL,
    layout=['Layout of spss8680.rdf (Portrait, right to left):',
            '  margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name (DESNAME =',
            '           V_PORT_NAME_SEC1FormatTrigger), الرقم / التاريخ / المرفقات, title P_MODULE_NAME, footer report',
            '           number + dates + page - here the IMPR ARD margin (logo in the middle, as IMPR2110_ARD)',
            '  R_CG$G_G1 (per outgoing manifest): رقم المانفيست الصادر / تاريخ مانفيست الصادر / باخرة صادر,',
            '           الرحلة صادر / تاريخ الابحار',
            '  R_CG$G_G3 (items, printDirection acrossDown = two items per line): وصف الصنف, رقم الحاوية,',
            '           العلامة /الشاسيه (the headings twice). Frames print only when there are rows.'],
    formulas=impr.PORT_NAME_TRIGGER,
    vars=VARS + r"""        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_prev_key             VARCHAR2 (4000);  -- CG$G_G1 اللي فات (break)
        v_col                  PLS_INTEGER := 0; -- acrossDown: العمود الحالي (0 / 1)
""",
    init=r"""
        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
""",
    size='A4 portrait',
    data=r"""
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
""")

# ----------------------------------------------------------------------------- spss8809 (report screen SPSS8809)
# Model entry of a report screen (b): copy it for the next SPSS report form.
SPSS8809_LINK = "TO_DATE (TO_CHAR (actvy_date, 'DD-MM-RRRR') || ' 00:00:00', 'DD-MM-RRRR HH24:MI:SS') = q.ACTVY_DATE_G"
SPSS8809_ACT = r"""(SELECT   MAX (ac.actvy_isn) actvy_isn, actvy_date,
                                           ac.actvy_sub_id
                                      FROM activity_transactions ac
                                     WHERE ac.port_cd = v_p_curr_port_cd
                                       AND actvy_date BETWEEN v_start_dt AND v_end_dt
                                       AND ac.sysobj_id = 21
                                       AND ac.subj_code = 1
                                       AND ac.actvy_type IN (17, 92)
                                  GROUP BY ac.actvy_date, ac.actvy_sub_id) act"""
SPSS8809_DCLTN = r"""SUBSTR (act.actvy_sub_id, 0, 2) = dcltn.port_cd
                             AND SUBSTR (act.actvy_sub_id, 4) = dcltn.dcltn_isn
                             AND dcltn.dcltn_type_cd IN (1, 2)"""
SPSS8809 = dict(
    name='SPSS8809', folder='SPSS8809', file='spss8809.xml', date='2026-12-06',
    query='Q_CLRNCE_DT (ACTIVITY_TRANSACTIONS) + Q_IMP_CNTNRS / Q_IMP_WOUT_CNTNRS / Q_IMP_CARS / Q_IMP_LIVESTOCK',
    title='إحصائية بالمعاملات المفسوحة',
    caller='page 8809 through SPSS8809.PRINT_SPSS8809_ARD (ardpdf link; plsql/SPSS8809/spss8809_body.sql).',
    params=[('P_CURR_PORT_CD', 'الجمرك (PORT في الشاشة؛ جمرك المستخدم لو مش 99)'),
            ('START_DT', "من تاريخ هجري 'YYYY-MM-MI' (التحويل للميلادي هنا، زي HIJDATE.TO_greg في CHECK_VAL)"),
            ('END_DT', "حتى تاريخ هجري 'YYYY-MM-MI' (ميلادي + 1 هنا، زي E_DT := E_DT + 1 في CHECK_VAL)"),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير')],
    notes=['الفورم كان بيحوّل التاريخين لميلادي ويبعتهم DD-MM-YYYY؛ هنا بيوصلوا هجري YYYY-MM-MI زي باقي التقارير والتحويل',
           'جوه الباكدج (نفس الكود: TO_GREG، والنهاية + 1). P_DCLTN_TYPE (دايماً 0) مش مستعمل في الـ RDF، اتشال.',
           'الـ links بين Q_CLRNCE_DT والكويريز الأربعة (sqlClause where) بقت شرط اليوم جوه كل كويري، والـ summaries',
           'اللي reset بتاعها G_CLRNC_DT5 بقت SUM على صفوف اليوم (valueIfNull 0 -> NVL).',
           'CS_CAR_WT_SUM في الـ RDF reset = report (مجموع تراكمي مش يومي) واتساب زي ما هو - SUGGESTION في spec D3.'],
    decls=(impr.PORT_NAME_TRIGGER_DECL
           + "    FUNCTION CF_ACTV_DT_HFormula (ACTVY_DATE_G DATE) RETURN DATE;\n"
             "    FUNCTION CF_TYPICAL_CNTNR_CNTFormula (P_CURR_PORT_CD VARCHAR2, ACTVY_DATE_G DATE) RETURN NUMBER;\n"
             "    FUNCTION CF_1Formula (CS_WCNTR_DCLTN_COUNT NUMBER, CS_LS_DCLTN_COUNT NUMBER) RETURN NUMBER;\n"
             "    FUNCTION CF_1FORMULA0007 (CS_WCNTR_QTY_SUM NUMBER, CS_LS_QTY_SUM NUMBER) RETURN NUMBER;\n"
             "    FUNCTION CF_WT_WCNTNR_LSFormula (CS_WCNTR_WT_SUM NUMBER, CS_LS_WT_SUM NUMBER) RETURN NUMBER;\n"
             "    FUNCTION CF_DCLTN_COUNT_PER_DAYFormula (CS_LS_DCLTN_COUNT NUMBER, CS_CAR_DCLTN_COUNT NUMBER,\n"
             "                                            CF_WODCLTN_LS NUMBER, CS_CNTNR_DCLTN_COUNT NUMBER) RETURN NUMBER;\n"
             "    FUNCTION CF_1FORMULA0008 (CS_LS_WT_SUM NUMBER, CS_CAR_WT_SUM NUMBER, CF_WT_WCNTNR_LS NUMBER,\n"
             "                              CS_CNTNR_WT_SUM NUMBER) RETURN NUMBER;\n"
             "    FUNCTION CF_dateFormula (START_DT DATE, END_DT DATE) RETURN VARCHAR2;\n"),
    layout=['Layout of spss8809.rdf (Landscape, right to left):',
            '  margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name (V_PORT_NAME_SEC1), الرقم /',
            '           التاريخ / الموافق, title MODULE_NAME (= P_MODULE_NAME) + CF_date, footer report number + dates +',
            '           page - here the IMPR ARD margin (logo in the middle, as IMPR2110_ARD)',
            '  M_3 headings: التاريخ | الوارد حاويات (عدد البيانات, عدد الحاويات, عدد الحاويات النمطية, الوزن بالطن) |',
            '           الوارد بدون حاويات (عدد البيانات, عدد الطرود, الوزن بالطن) | الوارد سيارات (عدد البيانات, الكمية,',
            '           الوزن بالطن) | الوارد مواشي (عدد البيانات, الكمية, الوزن بالطن) | المجموع (عدد البيانات, الوزن بالطن)',
            '  R_1 (G_CLRNC_DT5, one line per day, ascending): F_CLRNC_DT (CF_ACTV_DT_H MI-MM-RRRR), F_2..F_5, F_6 / F_28',
            '           / F_29, F_9..F_11, F_12..F_14, F_7 / F_30; masks NNNNNNNNNNN0D00 on F_11 / F_28 (99999999990.00)',
            '  M_1 (once): الـمـجـمـــــوع + the report summaries CS_13, CS_12, CS_10, CS_11, CS_7, CS_8, CS_9, CS_4, CS_5,',
            '           CS_6, CS_1, CS_2, CS_3, CS_CF_DCLTN_COUNT_PER_DAY, CS_SUM_WT (masks on F_20 / F_24)'],
    globals=r"""
    c_two_decimals CONSTANT VARCHAR2 (20) := 'FM99999999990.00';   -- RDF mask NNNNNNNNNNN0D00

    -- رقم كنص زي عرض الـ RDF (من غير mask: الرقم كما هو بصفر قبل العلامة العشرية)
    FUNCTION NUMBER_TEXT (P_VALUE NUMBER, P_MASK VARCHAR2 DEFAULT NULL) RETURN VARCHAR2 IS
    BEGIN
        IF P_MASK IS NOT NULL THEN
            RETURN TO_CHAR (P_VALUE, P_MASK);
        END IF;
        RETURN RTRIM (TO_CHAR (P_VALUE, 'FM99999999999999990.99999999'), '.');
    END NUMBER_TEXT;
""",
    formulas=impr.PORT_NAME_TRIGGER + r"""
    -- CF_ACTV_DT_HFormula من الـ RDF: تاريخ اليوم هجري (HIJDATE.TO_HIJRI -> HIJDATE_DB.TO_HIJRI)
    FUNCTION CF_ACTV_DT_HFormula (ACTVY_DATE_G DATE) RETURN DATE IS
    HDATE DATE;
    begin
    	HDATE := HIJDATE_DB.TO_HIJRI (ACTVY_DATE_G);
      RETURN(HDATE);
    end;

    -- CF_TYPICAL_CNTNR_CNTFormula من الـ RDF: الحاويات النمطية لليوم (20 قدم = 1، غير كده = 2)؛
    -- الـ binds :p_curr_port_cd / :actvy_date_g بقت parameters
    FUNCTION CF_TYPICAL_CNTNR_CNTFormula (P_CURR_PORT_CD VARCHAR2, ACTVY_DATE_G DATE) RETURN NUMBER IS
    	V_RET  NUMBER;
    begin
    SELECT SUM (decoded) sum_isn1
      INTO v_ret
    FROM   (SELECT DISTINCT l_vbi.port_cd, l_vbi.mfst_type, l_vbi.mfst_nbr,
                            l_vbi.mfst_dt, l_vbi.cntnr_seq,
                            DECODE (ct.type_size, 20, 1, 2) decoded
                       FROM sea_dlvy_orders sdo,
                            vssl_bl_items l_vbi,
                            vssl_cntnrs vc,
                            cntnr_types ct,
                            sea_dlvy_items sdi,
                            declarations dcltn,
                            activity_transactions at1
            WHERE           at1.port_cd = CF_TYPICAL_CNTNR_CNTFormula.P_CURR_PORT_CD
                        AND at1.actvy_date between CF_TYPICAL_CNTNR_CNTFormula.ACTVY_DATE_G
                            and TO_DATE(TO_CHAR(CF_TYPICAL_CNTNR_CNTFormula.ACTVY_DATE_G,'DD-MM-RRRR') || ' 23:59:59', 'DD-MM-RRRR HH24:MI:SS')
                        AND at1.sysobj_id = 21
                        AND at1.subj_code = 1
                        AND at1.actvy_type IN (17,92)
                        AND SUBSTR (at1.actvy_sub_id, 0, 2) = dcltn.port_cd
                        AND SUBSTR (at1.actvy_sub_id, 4) = dcltn.dcltn_isn
                        AND sdo.port_cd = dcltn.port_cd
                        AND sdo.dcltn_isn = dcltn.dcltn_isn
                        AND sdi.port_cd = sdo.port_cd
                        AND sdi.shpg_agnt_nbr = sdo.shpg_agnt_nbr
                        AND sdi.do_nbr = sdo.do_nbr
                        AND sdi.do_iss_dt = sdo.do_iss_dt
                        AND l_vbi.port_cd = sdi.mfst_port_cd
                        AND l_vbi.mfst_type = sdi.mfst_type
                        AND l_vbi.mfst_nbr = sdi.mfst_nbr
                        AND l_vbi.mfst_dt = sdi.mfst_dt
                        AND l_vbi.bl_seq = sdi.bl_seq
                        AND l_vbi.item_seq = sdi.item_seq
                        AND l_vbi.cntnr_seq IS NOT NULL
                        AND vc.port_cd = l_vbi.port_cd
                        AND vc.mfst_type = l_vbi.mfst_type
                        AND vc.mfst_nbr = l_vbi.mfst_nbr
                        AND vc.mfst_dt = l_vbi.mfst_dt
                        AND vc.cntnr_seq = l_vbi.cntnr_seq
                        AND ct.cntnr_type_cd = vc.cntnr_type_cd);
    RETURN(V_RET);
    end;

    -- CF_1Formula من الـ RDF (CF_WODCLTN_LS): بيانات بدون حاويات من غير المواشي، مش أقل من صفر
    FUNCTION CF_1Formula (CS_WCNTR_DCLTN_COUNT NUMBER, CS_LS_DCLTN_COUNT NUMBER) RETURN NUMBER IS
    V_RET NUMBER(20);
    begin
    	V_RET:=CS_WCNTR_DCLTN_COUNT-CS_LS_DCLTN_COUNT;
    	IF V_RET <0 THEN
    		V_RET:=0;
    	END IF;
      return(V_RET);
    end;

    -- CF_1FORMULA0007 من الـ RDF (CF_QTY_WCNTNR_LS)
    FUNCTION CF_1FORMULA0007 (CS_WCNTR_QTY_SUM NUMBER, CS_LS_QTY_SUM NUMBER) RETURN NUMBER IS
    V_RET NUMBER(20);
    begin
    	V_RET:=CS_WCNTR_QTY_SUM-CS_LS_QTY_SUM;
    	IF V_RET <0 THEN
    		V_RET:=0;
    	END IF;
      return(V_RET);
    end;

    -- CF_WT_WCNTNR_LSFormula من الـ RDF (V_RET NUMBER(20): الوزن بيتقرّب لعدد صحيح زي الـ RDF)
    FUNCTION CF_WT_WCNTNR_LSFormula (CS_WCNTR_WT_SUM NUMBER, CS_LS_WT_SUM NUMBER) RETURN NUMBER IS
    V_RET NUMBER(20);
    begin
    	V_RET:=CS_WCNTR_WT_SUM-CS_LS_WT_SUM;
    	IF V_RET <0 THEN
    		V_RET:=0;
    	END IF;
      return(V_RET);
    end;

    -- CF_DCLTN_COUNT_PER_DAYFormula من الـ RDF
    FUNCTION CF_DCLTN_COUNT_PER_DAYFormula (CS_LS_DCLTN_COUNT NUMBER, CS_CAR_DCLTN_COUNT NUMBER,
                                            CF_WODCLTN_LS NUMBER, CS_CNTNR_DCLTN_COUNT NUMBER) RETURN NUMBER IS
    begin
      RETURN(CS_LS_DCLTN_COUNT+CS_CAR_DCLTN_COUNT+CF_WODCLTN_LS+CS_CNTNR_DCLTN_COUNT);
    end;

    -- CF_1FORMULA0008 من الـ RDF (CF_WT_ALL_PER_DAY)
    FUNCTION CF_1FORMULA0008 (CS_LS_WT_SUM NUMBER, CS_CAR_WT_SUM NUMBER, CF_WT_WCNTNR_LS NUMBER,
                              CS_CNTNR_WT_SUM NUMBER) RETURN NUMBER IS
    begin
       RETURN(CS_LS_WT_SUM+CS_CAR_WT_SUM+CF_WT_WCNTNR_LS+CS_CNTNR_WT_SUM);
    end;

    -- CF_dateFormula من الـ RDF: الفترة تحت العنوان (END_DT جاي + 1، فـ END_DT - 1 هو آخر يوم)
    FUNCTION CF_dateFormula (START_DT DATE, END_DT DATE) RETURN VARCHAR2 IS
    S_DT DATE;
    E_DT DATE;
    END_DT2 DATE;
     begin
    	END_DT2 := END_DT -1;
    	S_DT := HIJDATE_DB.TO_HIJRI (START_DT);
    	E_DT := HIJDATE_DB.TO_HIJRI (END_DT2);
      IF START_DT<>END_DT2 THEN
      	return(' خلال الفترة من : '||TO_CHAR(S_DT,'MI-MM-RRRR')||' إلى: '||TO_CHAR(E_DT,'MI-MM-RRRR'));
      ELSE
        RETURN(' بتاريخ '||TO_CHAR(S_DT,'MI-MM-RRRR'));
      END IF;
    end;
""",
    vars=r"""        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        -- CHECK_VAL: HIJDATE.TO_greg(:START_DT, S_DT); HIJDATE.TO_greg(:END_DT, E_DT); E_DT := E_DT + 1
        v_start_dt             DATE := HIJDATE_DB.TO_GREG (TO_DATE (P_PARAMETER2, 'YYYY-MM-MI'));
        v_end_dt               DATE := HIJDATE_DB.TO_GREG (TO_DATE (P_PARAMETER3, 'YYYY-MM-MI')) + 1;
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER4;   -- MODULE_NAMEFormula = P_MODULE_NAME في الحالتين
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER5;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        -- summaries of G_CLRNC_DT5 (reset per day, valueIfNull 0)
        v_cs_cntnr_wt_sum      NUMBER;
        v_cs_cntnr_count       NUMBER;
        v_cs_cntnr_dcltn_count NUMBER;
        v_cs_wcntr_dcltn_count NUMBER;
        v_cs_wcntr_qty_sum     NUMBER;
        v_cs_wcntr_wt_sum      NUMBER;
        v_cs_car_dcltn_count   NUMBER;
        v_cs_car_qty_sum       NUMBER;
        v_car_wt_day           NUMBER;
        v_cs_car_wt_sum        NUMBER := 0;   -- reset = report في الـ RDF: مجموع تراكمي (spec D3)
        v_cs_ls_dcltn_count    NUMBER;
        v_cs_ls_qty_sum        NUMBER;
        v_cs_ls_wt_sum         NUMBER;
        -- formula columns of G_CLRNC_DT5
        v_cf_typical_cntnr_cnt NUMBER;
        v_cf_wodcltn_ls        NUMBER;
        v_cf_qty_wcntnr_ls     NUMBER;
        v_cf_wt_wcntnr_ls      NUMBER;
        v_cf_dcltn_count_day   NUMBER;   -- CF_DCLTN_COUNT_PER_DAY
        v_cf_wt_all_per_day    NUMBER;
        -- report summaries (M_1)
        v_cs_1  NUMBER := 0;  v_cs_2  NUMBER := 0;  v_cs_3  NUMBER := 0;  v_cs_4  NUMBER := 0;  v_cs_5  NUMBER := 0;
        v_cs_6  NUMBER := 0;  v_cs_7  NUMBER := 0;  v_cs_8  NUMBER := 0;  v_cs_9  NUMBER := 0;  v_cs_10 NUMBER := 0;
        v_cs_11 NUMBER := 0;  v_cs_12 NUMBER := 0;  v_cs_13 NUMBER := 0;
        v_cs_cf_dcltn_count    NUMBER := 0;   -- CS_CF_DCLTN_COUNT_PER_DAY
        v_cs_sum_wt            NUMBER := 0;
""",
    init="\n        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);\n",
    header=impr.standard_header('CF_dateFormula (v_start_dt, v_end_dt)'),
    data=r"""
        -- M_3: الهيدر بيتكرر في كل صفحة (thead)
        dbms_lob.append (retVal, '
              <table class="data" dir="rtl"><thead>
              <tr><th rowspan="2" style="width:8%;">التاريخ</th><th colspan="4">الوارد حاويات</th>
                  <th colspan="3">الوارد بدون حاويات</th><th colspan="3">الوارد سيارات</th>
                  <th colspan="3">الوارد مواشي</th><th colspan="2">المجموع</th></tr>
              <tr><th>عدد البيانات</th><th>عدد الحاويات</th><th>عدد الحاويات النمطية</th><th>الوزن بالطن</th>
                  <th>عدد البيانات</th><th>عدد الطرود</th><th>الوزن بالطن</th>
                  <th>عدد البيانات</th><th>الكمية</th><th>الوزن بالطن</th>
                  <th>عدد البيانات</th><th>الكمية</th><th>الوزن بالطن</th>
                  <th>عدد البيانات</th><th>الوزن بالطن</th></tr>
              </thead><tbody>');

        -- Q_CLRNCE_DT بالحرف من الـ RDF (الأيام اللي فيها فسح)، ترتيب G_CLRNC_DT5 تصاعدي
        FOR q IN (SELECT DISTINCT
                         TO_DATE (TO_CHAR (ACTVY_DATE, 'DD-MM-RRRR') || ' 00:00:00', 'DD-MM-RRRR HH24:MI:SS') ACTVY_DATE_G
                    FROM ACTIVITY_TRANSACTIONS
                   WHERE PORT_CD = v_p_curr_port_cd
                     AND ACTVY_DATE BETWEEN v_start_dt AND v_end_dt
                     AND SYSOBJ_ID = 21
                     AND SUBJ_CODE = 1
                     AND ACTVY_TYPE IN (17, 92)
                   ORDER BY 1)
        LOOP
            -- Q_IMP_CNTNRS (link ACTVY_DATE4 = ACTVY_DATE_G) -> CS_CNTNR_WT_SUM / CS_CNTNR_COUNT / CS_CNTNR_DCLTN_COUNT
            SELECT NVL (SUM (CNTNR_WT_SUM), 0), NVL (SUM (CNTNR_COUNT), 0), NVL (SUM (CNTNR_DCLTN_COUNT), 0)
              INTO v_cs_cntnr_wt_sum, v_cs_cntnr_count, v_cs_cntnr_dcltn_count
              FROM (SELECT ROUND ((SUM (VC.GOODS_WT) / 1000), 2) CNTNR_WT_SUM,
                           COUNT (DISTINCT DCLTN.DCLTN_ISN) CNTNR_DCLTN_COUNT,
                           COUNT (DISTINCT VC.PORT_CD || '-' || VC.MFST_TYPE || '-' || VC.MFST_NBR || '-'
                                           || TO_CHAR (VC.MFST_DT, 'MI-MM-RRRR') || '-' || VC.CNTNR_SEQ) CNTNR_COUNT
                      FROM declarations dcltn,
                           """ + SPSS8809_ACT + r""",
                           SEA_DLVY_ORDERS SDO,
                           SEA_DLVY_ITEMS SDI,
                           VSSL_BL_ITEMS L_VBI,
                           VSSL_CNTNRS VC
                     WHERE """ + SPSS8809_DCLTN + r"""
                       AND SDO.PORT_CD = DCLTN.PORT_CD
                       AND SDO.DCLTN_ISN = DCLTN.DCLTN_ISN
                       AND SDI.PORT_CD = SDO.PORT_CD
                       AND SDI.SHPG_AGNT_NBR = SDO.SHPG_AGNT_NBR
                       AND SDI.DO_NBR = SDO.DO_NBR
                       AND SDI.DO_ISS_DT = SDO.DO_ISS_DT
                       AND L_VBI.PORT_CD = SDI.MFST_PORT_CD
                       AND L_VBI.MFST_TYPE = SDI.MFST_TYPE
                       AND L_VBI.MFST_NBR = SDI.MFST_NBR
                       AND L_VBI.MFST_DT = SDI.MFST_DT
                       AND L_VBI.BL_SEQ = SDI.BL_SEQ
                       AND L_VBI.ITEM_SEQ = SDI.ITEM_SEQ
                       AND L_VBI.CNTNR_SEQ IS NOT NULL
                       AND VC.PORT_CD = L_VBI.PORT_CD
                       AND VC.MFST_TYPE = L_VBI.MFST_TYPE
                       AND VC.MFST_NBR = L_VBI.MFST_NBR
                       AND VC.MFST_DT = L_VBI.MFST_DT
                       AND VC.CNTNR_SEQ = L_VBI.CNTNR_SEQ
                       AND """ + SPSS8809_LINK + r"""
                     GROUP BY ACTVY_DATE);

            -- Q_IMP_WOUT_CNTNRS (link ACTVY_DATE1) -> CS_WCNTR_DCLTN_COUNT / CS_WCNTR_QTY_SUM / CS_WCNTR_WT_SUM
            SELECT NVL (SUM (wcntr_dcltn_count), 0), NVL (SUM (wcntr_qty_sum), 0), NVL (SUM (wcntr_wt_sum), 0)
              INTO v_cs_wcntr_dcltn_count, v_cs_wcntr_qty_sum, v_cs_wcntr_wt_sum
              FROM (SELECT COUNT (*) wcntr_dcltn_count, SUM (sdi.dlvrd_qty) wcntr_qty_sum,
                           ROUND ((SUM (sdi.dlvrd_wt) / 1000), 2) wcntr_wt_sum
                      FROM declarations dcltn,
                           """ + SPSS8809_ACT + r""",
                           sea_dlvy_orders sdo,
                           vssl_bl_items l_vbi,
                           sea_dlvy_items sdi,
                           sea_goods_types sgt
                     WHERE """ + SPSS8809_DCLTN + r"""
                       AND sdo.port_cd = dcltn.port_cd
                       AND sdo.dcltn_isn = dcltn.dcltn_isn
                       AND sdi.port_cd = sdo.port_cd
                       AND sdi.shpg_agnt_nbr = sdo.shpg_agnt_nbr
                       AND sdi.do_nbr = sdo.do_nbr
                       AND sdi.do_iss_dt = sdo.do_iss_dt
                       AND l_vbi.port_cd = sdi.mfst_port_cd
                       AND l_vbi.mfst_type = sdi.mfst_type
                       AND l_vbi.mfst_nbr = sdi.mfst_nbr
                       AND l_vbi.mfst_dt = sdi.mfst_dt
                       AND l_vbi.bl_seq = sdi.bl_seq
                       AND l_vbi.item_seq = sdi.item_seq
                       AND l_vbi.cntnr_seq IS NULL
                       AND sgt.mark_req <> 1
                       AND l_vbi.gds_type_cd = sgt.gds_type_cd
                       AND """ + SPSS8809_LINK + r"""
                     GROUP BY actvy_date);

            -- Q_IMP_CARS (link ACTVY_DATE2) -> CS_CAR_DCLTN_COUNT / CS_CAR_QTY_SUM / CS_CAR_WT_SUM
            SELECT NVL (SUM (car_dcltn_count), 0), NVL (SUM (car_qty_sum), 0), NVL (SUM (car_wt_sum), 0)
              INTO v_cs_car_dcltn_count, v_cs_car_qty_sum, v_car_wt_day
              FROM (SELECT (SUM (di.net_wt) / 1000) car_wt_sum, SUM (di.inv_qty) car_qty_sum,
                           COUNT (DISTINCT di.dcltn_isn) car_dcltn_count
                      FROM declarations dcltn,
                           dcltn_items di,
                           """ + SPSS8809_ACT + r"""
                     WHERE """ + SPSS8809_DCLTN + r"""
                       AND dcltn.port_cd = di.port_cd
                       AND dcltn.dcltn_isn = di.dcltn_isn
                       AND SUBSTR (di.final_tariff_cd, 1, 4) IN
                              ('8426', '8427', '8429', '8430', '8433', '8701', '8702', '8703',
                               '8704', '8705', '8706', '8711')
                       AND """ + SPSS8809_LINK + r"""
                     GROUP BY actvy_date);
            v_cs_car_wt_sum := v_cs_car_wt_sum + v_car_wt_day;   -- reset = report (spec D3)

            -- Q_IMP_LIVESTOCK (link ACTVY_DATE3) -> CS_LS_DCLTN_COUNT / CS_LS_QTY_SUM / CS_LS_WT_SUM
            SELECT NVL (SUM (ls_dcltn_count), 0), NVL (SUM (ls_qty_sum), 0), NVL (SUM (ls_wt_sum), 0)
              INTO v_cs_ls_dcltn_count, v_cs_ls_qty_sum, v_cs_ls_wt_sum
              FROM (SELECT (SUM (di.net_wt) / 1000) ls_wt_sum, SUM (di.inv_qty) ls_qty_sum,
                           COUNT (DISTINCT di.dcltn_isn) ls_dcltn_count
                      FROM declarations dcltn,
                           dcltn_items di,
                           """ + SPSS8809_ACT + r"""
                     WHERE """ + SPSS8809_DCLTN + r"""
                       AND dcltn.port_cd = di.port_cd
                       AND dcltn.dcltn_isn = di.dcltn_isn
                       AND SUBSTR (di.final_tariff_cd, 1, 2) = '01'
                       AND """ + SPSS8809_LINK + r"""
                     GROUP BY actvy_date);

            -- formula columns of G_CLRNC_DT5
            v_cf_typical_cntnr_cnt := NVL (CF_TYPICAL_CNTNR_CNTFormula (v_p_curr_port_cd, q.ACTVY_DATE_G), 0);
            v_cf_wodcltn_ls        := NVL (CF_1Formula (v_cs_wcntr_dcltn_count, v_cs_ls_dcltn_count), 0);
            v_cf_qty_wcntnr_ls     := CF_1FORMULA0007 (v_cs_wcntr_qty_sum, v_cs_ls_qty_sum);
            v_cf_wt_wcntnr_ls      := CF_WT_WCNTNR_LSFormula (v_cs_wcntr_wt_sum, v_cs_ls_wt_sum);
            v_cf_dcltn_count_day   := CF_DCLTN_COUNT_PER_DAYFormula (v_cs_ls_dcltn_count, v_cs_car_dcltn_count,
                                                                     v_cf_wodcltn_ls, v_cs_cntnr_dcltn_count);
            v_cf_wt_all_per_day    := CF_1FORMULA0008 (v_cs_ls_wt_sum, v_cs_car_wt_sum, v_cf_wt_wcntnr_ls,
                                                       v_cs_cntnr_wt_sum);

            -- R_1: one line per day
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (TO_CHAR (CF_ACTV_DT_HFormula (q.ACTVY_DATE_G), 'MI-MM-RRRR'))
                                     || HTML_CELL (NUMBER_TEXT (v_cs_cntnr_dcltn_count)) || HTML_CELL (NUMBER_TEXT (v_cs_cntnr_count))
                                     || HTML_CELL (NUMBER_TEXT (v_cf_typical_cntnr_cnt)) || HTML_CELL (NUMBER_TEXT (v_cs_cntnr_wt_sum))
                                     || HTML_CELL (NUMBER_TEXT (v_cf_wodcltn_ls)) || HTML_CELL (NUMBER_TEXT (v_cf_qty_wcntnr_ls, c_two_decimals))
                                     || HTML_CELL (NUMBER_TEXT (v_cf_wt_wcntnr_ls))
                                     || HTML_CELL (NUMBER_TEXT (v_cs_car_dcltn_count)) || HTML_CELL (NUMBER_TEXT (v_cs_car_qty_sum))
                                     || HTML_CELL (NUMBER_TEXT (v_cs_car_wt_sum, c_two_decimals))
                                     || HTML_CELL (NUMBER_TEXT (v_cs_ls_dcltn_count)) || HTML_CELL (NUMBER_TEXT (v_cs_ls_qty_sum))
                                     || HTML_CELL (NUMBER_TEXT (v_cs_ls_wt_sum))
                                     || HTML_CELL (NUMBER_TEXT (v_cf_dcltn_count_day)) || HTML_CELL (NUMBER_TEXT (v_cf_wt_all_per_day))
                                     || '</tr>');

            -- report summaries CS_1 .. CS_13, CS_CF_DCLTN_COUNT_PER_DAY, CS_SUM_WT (sum of the day values)
            v_cs_1  := v_cs_1  + v_cs_ls_dcltn_count;
            v_cs_2  := v_cs_2  + v_cs_ls_qty_sum;
            v_cs_3  := v_cs_3  + v_cs_ls_wt_sum;
            v_cs_4  := v_cs_4  + v_cs_car_dcltn_count;
            v_cs_5  := v_cs_5  + v_cs_car_qty_sum;
            v_cs_6  := v_cs_6  + v_cs_car_wt_sum;
            v_cs_7  := v_cs_7  + v_cf_wodcltn_ls;
            v_cs_8  := v_cs_8  + NVL (v_cf_qty_wcntnr_ls, 0);
            v_cs_9  := v_cs_9  + NVL (v_cf_wt_wcntnr_ls, 0);
            v_cs_10 := v_cs_10 + v_cf_typical_cntnr_cnt;
            v_cs_11 := v_cs_11 + v_cs_cntnr_wt_sum;
            v_cs_12 := v_cs_12 + v_cs_cntnr_count;
            v_cs_13 := v_cs_13 + v_cs_cntnr_dcltn_count;
            v_cs_cf_dcltn_count := v_cs_cf_dcltn_count + NVL (v_cf_dcltn_count_day, 0);
            v_cs_sum_wt         := v_cs_sum_wt + NVL (v_cf_wt_all_per_day, 0);
        END LOOP;

        -- M_1: الـمـجـمـــــوع
        dbms_lob.append (retVal, '<tr>' || HTML_CELL ('الـمـجـمـــــوع', 'color:#0e0f50;font-weight:bold;')
                                 || HTML_CELL (NUMBER_TEXT (v_cs_13)) || HTML_CELL (NUMBER_TEXT (v_cs_12))
                                 || HTML_CELL (NUMBER_TEXT (v_cs_10)) || HTML_CELL (NUMBER_TEXT (v_cs_11))
                                 || HTML_CELL (NUMBER_TEXT (v_cs_7)) || HTML_CELL (NUMBER_TEXT (v_cs_8, c_two_decimals))
                                 || HTML_CELL (NUMBER_TEXT (v_cs_9))
                                 || HTML_CELL (NUMBER_TEXT (v_cs_4)) || HTML_CELL (NUMBER_TEXT (v_cs_5))
                                 || HTML_CELL (NUMBER_TEXT (v_cs_6, c_two_decimals))
                                 || HTML_CELL (NUMBER_TEXT (v_cs_1)) || HTML_CELL (NUMBER_TEXT (v_cs_2)) || HTML_CELL (NUMBER_TEXT (v_cs_3))
                                 || HTML_CELL (NUMBER_TEXT (v_cs_cf_dcltn_count)) || HTML_CELL (NUMBER_TEXT (v_cs_sum_wt))
                                 || '</tr></tbody></table>');
""")

# ----------------------------------------------------------------------------- spss8110 (report screen SPSS8110)
# Copy of the SPSS8809 entry (b), shape of SPSS8680 (group header + data table): manifest -> BL -> items.
SPSS8110_ITEM_HEADINGS = ('مسلسل الصنف', 'وصف الصنف', 'الكمية', 'الوزن', 'نوع التعبئه', 'علامة الشاسية',
                          'مسلسل الحاوية', 'علامة الحاوية', 'نوع لحاوية')
SPSS8110 = dict(
    name='SPSS8110', folder='SPSS8110', file='SPSS8110.xml', date='2026-12-09', logo=False,
    query='CG$Q_VSSL_BLS (VSSL_BLS, VSSL_MFSTS, BL_OWNERS, SHIPS, SHPG_AGNTS, FORIEGN_PORTS, COUNTRIES, CG_REF_CODES) '
          '+ CG$Q_VSSL_BL_ITEMS (VSSL_BL_ITEMS, VSSL_CNTNRS, CNTNR_TYPES, PKG_TYPES)',
    title='بيانات البوالص والأصناف على المانفيست',
    caller='page 8110 through SPSS8110.PRINT_SPSS8110_ARD (ardpdf link; plsql/SPSS8110/spss8110_body.sql).',
    params=[('P_CURR_PORT_CD', 'جمرك المانفيست (P_PORT_CD في الشاشة؛ جمرك المستخدم لو مش 99)'),
            ('P_MFST_TYPE', 'نوع المانفيست'),
            ('P_MFST_NBR', 'رقم المانفيست'),
            ('P_MFST_DT', "تاريخ المانفيست 'YYYY-MM-MI' (الفورم بيبعته 'MI-MM-RRRR')"),
            ('P_BL_SEQ', 'مسلسل البوليصة (فاضي = كل البوالص)'),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير')],
    notes=['الفلتر زي الـ RDF بالحرف (VB.PORT_CD / VM.MFST_TYPE / VB.MFST_NBR / VM.MFST_DT، و BL_SEQ اختياري).',
           'الـ links بين CG$Q_VSSL_BLS و CG$Q_VSSL_BL_ITEMS (sqlClause where على PORT_CD / MFST_TYPE / MFST_NBR / MFST_DT /',
           'BL_SEQ) بقت شرط جوه كويري الأصناف. الأصناف مترتبة بـ ITEM_SEQ (الـ RDF من غير ORDER BY - spec D6).',
           'TOT_WIGHT = SUM(ACTL_WGT) لكل بوليصة (reset CG$G_VSSL_BLS). BeforeReport (ALTER SESSION NLS_DATE_FORMAT)',
           'مش لازم: التواريخ بتتكتب بـ TO_CHAR صريح. CF_CG$G_* / CS_CG$G_* (عدادات الـ template) مش ظاهرة في الـ layout.'],
    decls="    FUNCTION CF_1Formula (VM_MFST_TYPE NUMBER) RETURN VARCHAR2;\n",
    layout=['Layout of SPSS8110.rdf (Portrait, right to left):',
            '  margin : title F_1 = P_MODULE_NAME, footer رقم التقرير / تاريخه هـ / م, page X of Y (no logo, no port',
            '           name: the RDF margin has none)',
            '  R_2 (G_MFST_TYPE1, per manifest): نوع المانفيست (CF_1), رقم المانفيست, السنة, تاريخ, اسم البـاخرة,',
            '           جنسية الباخرة, الوكيل الملاحي للباخرة',
            '  R_3 (CG$G_VSSL_BLS, per BL): البوليصة, الرقم الأصلي, وكيل الشحن, المالك, بلد الشحن, ميناء الشحن',
            '           (L_FP_PORT_CD), then R_1 (CG$G_VSSL_BL_ITEMS): مسلسل الصنف, وصف الصنف, الكمية, الوزن, نوع التعبئه,',
            '           علامة الشاسية, مسلسل الحاوية, علامة الحاوية, نوع لحاوية; after the items الوزن : TOT_WIGHT'],
    formulas=r"""
    -- CF_1Formula من الـ RDF: اسم نوع المانفيست (الـ bind :VM_MFST_TYPE بقى parameter)
    function CF_1Formula (VM_MFST_TYPE NUMBER) return VARCHAR2 is

     V_MEANING CG_REF_CODES.RV_MEANING%TYPE;

    begin
      SELECT CG.RV_MEANING
      INTO V_MEANING
      FROM CG_REF_CODES CG
      WHERE CG.RV_DOMAIN = 'MFST_TYPES' AND
          CG.RV_LOW_VALUE = CF_1Formula.VM_MFST_TYPE;
          RETURN(V_MEANING);
    -- الـ RDF من غير exception: نوع مش موجود في CG_REF_CODES كان بيوقف التقرير؛ هنا بيطبع فاضي
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN (NULL);
    end;
""",
    vars=r"""        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_p_mfst_type          VARCHAR2 (100) := TRIM (P_PARAMETER2);
        v_p_mfst_nbr           VARCHAR2 (100) := TRIM (P_PARAMETER3);
        v_p_mfst_dt            DATE := TO_DATE (P_PARAMETER4, 'YYYY-MM-MI');
        v_p_bl_seq             VARCHAR2 (100) := TRIM (P_PARAMETER5);
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER6;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER7;
        v_prev_key             VARCHAR2 (4000);  -- G_MFST_TYPE1 اللي فات (break)
        v_tot_wight            NUMBER;           -- TOT_WIGHT (sum of ACTL_WGT, reset CG$G_VSSL_BLS)
""",
    init='',
    size='A4 portrait',
    header=permit_header(),
    data=r"""
        -- CG$Q_VSSL_BLS من الـ RDF (الأعمدة اللي في الـ layout + مفاتيح الـ links)، نفس الـ FROM / WHERE / ORDER BY
        FOR q IN (SELECT VB.MFST_NBR MFST_NBR2,
                         VM.MFST_YEAR VM_MFST_YEAR,
                         VB.MFST_DT MFST_DT2,
                         SHP.VSSL_ARBC_NAME VSSL_ARBC_NAME,
                         L_CTRY.CRTY_ARBC_NAME L_CTRY_CRTY_ARBC_NAME,
                         SHAG.AGNT_ARBC_NAME AGNT_ARBC_NAME,
                         VB.BL_SEQ BL_SEQ1,
                         VB.BL_NBR BL_NBR,
                         L_CTRY2.CRTY_ARBC_NAME L_CTRY2_CRTY_ARBC_NAME,
                         L_FP.PORT_CD L_FP_PORT_CD,
                         L_SHAG.AGNT_ARBC_NAME SHAG_AGNT_ARBC_NAME,
                         BO.OWNER_NAME OWNER_NAME,
                         VM.MFST_TYPE VM_MFST_TYPE,
                         SHAG.SHPG_AGNT_NBR SHPG_AGNT_NBR,
                         VB.PORT_CD PORT_CD1,
                         VB.MFST_TYPE MFST_TYPE1
                    FROM CG_REF_CODES CG,
                         COUNTRIES L_CTRY2,
                         FORIEGN_PORTS L_FP,
                         SHPG_AGNTS L_SHAG,
                         COUNTRIES L_CTRY,
                         SHIPS SHP,
                         SHPG_AGNTS SHAG,
                         VSSL_MFSTS VM,
                         BL_OWNERS BO,
                         VSSL_BLS VB
                   WHERE VB.PORT_CD = BO.PORT_CD (+) AND
                         VB.MFST_TYPE = BO.MFST_TYPE (+) AND
                         VB.MFST_NBR = BO.MFST_NBR (+) AND
                         VB.MFST_DT = BO.MFST_DT (+) AND
                         VB.OWNER_NBR = BO.OWNER_NBR (+) AND
                         VB.PORT_CD = VM.PORT_CD AND
                         VB.MFST_TYPE = VM.MFST_TYPE AND
                         VB.MFST_NBR = VM.MFST_NBR AND
                         VB.MFST_DT = VM.MFST_DT AND
                         VM.SHPG_AGNT_NBR = SHAG.SHPG_AGNT_NBR AND
                         VM.PORT_CD = SHP.PORT_CD AND
                         VM.SHIP_CD = SHP.SHIP_CD AND
                         SHP.NTLY_CTRY_CD = L_CTRY.CTRY_CD AND
                         VB.SHPG_AGNT_NBR = L_SHAG.SHPG_AGNT_NBR AND
                         VB.FRGN_PORT_CD = L_FP.PORT_CD AND
                         VB.CTRY_CD = L_FP.CTRY_CD AND
                         VB.FRGN_PORT_TYPE_CD = L_FP.PORT_TYPE_CD AND
                         L_FP.CTRY_CD = L_CTRY2.CTRY_CD AND
                         CG.RV_DOMAIN(+) = 'STRG_LOC' AND CG.RV_LOW_VALUE(+) = VB.STRG_LOC_CD AND
                         VB.PORT_CD = v_p_curr_port_cd AND
                         VM.MFST_TYPE = v_p_mfst_type AND
                         VB.MFST_NBR = v_p_mfst_nbr AND
                         VM.MFST_DT = v_p_mfst_dt AND
                         (v_p_bl_seq IS NULL OR VB.BL_SEQ = v_p_bl_seq)
                   ORDER BY MFST_NBR2, BL_SEQ1, SHPG_AGNT_NBR)
        LOOP
            -- R_2 (G_MFST_TYPE1): break on the manifest
            IF v_prev_key IS NULL OR v_prev_key <> q.MFST_TYPE1 || '|' || q.MFST_NBR2 || '|' || TO_CHAR (q.MFST_DT2, 'YYYYMMDD') THEN
                v_prev_key := q.MFST_TYPE1 || '|' || q.MFST_NBR2 || '|' || TO_CHAR (q.MFST_DT2, 'YYYYMMDD');
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:1px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('نوع المانفيست :', CF_1Formula (q.VM_MFST_TYPE)) || '</td><td>'
                                         || LABEL_VALUE ('رقم المانفيست :', q.MFST_NBR2) || '</td><td>'
                                         || LABEL_VALUE ('السنة :', q.VM_MFST_YEAR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ :', TO_CHAR (q.MFST_DT2, 'MI-MM-RRRR')) || '</td></tr><tr><td colspan="2">'
                                         || LABEL_VALUE ('اسم البـاخرة  :', q.VSSL_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('جنسية الباخرة :', q.L_CTRY_CRTY_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('الوكيل الملاحي للباخرة :', q.AGNT_ARBC_NAME)
                                         || '</td></tr></tbody></table>');
            END IF;

            -- R_3 (CG$G_VSSL_BLS): one BL
            dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                     || LABEL_VALUE ('البوليصة:', q.BL_SEQ1) || '</td><td>'
                                     || LABEL_VALUE ('الرقم الأصلي :', q.BL_NBR) || '</td><td>'
                                     || LABEL_VALUE ('وكيل الشحن :', q.SHAG_AGNT_ARBC_NAME) || '</td></tr><tr><td>'
                                     || LABEL_VALUE ('المالك :', q.OWNER_NAME) || '</td><td>'
                                     || LABEL_VALUE ('بلد الشحن :', q.L_CTRY2_CRTY_ARBC_NAME) || '</td><td>'
                                     || LABEL_VALUE ('ميناء الشحن :', q.L_FP_PORT_CD) || '</td></tr></tbody></table>');
            dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr>'
                                     || '<th style="width:7%;">""" + SPSS8110_ITEM_HEADINGS[0] + r"""</th><th style="width:20%;">""" + SPSS8110_ITEM_HEADINGS[1] + r"""</th>'
                                     || '<th>""" + '</th><th>'.join(SPSS8110_ITEM_HEADINGS[2:]) + r"""</th>'
                                     || '</tr></thead><tbody>');
            v_tot_wight := NULL;
            -- R_1: CG$Q_VSSL_BL_ITEMS من الـ RDF + شروط الـ links (sqlClause where) على البوليصة الحالية
            FOR i IN (SELECT VBI.ITEM_SEQ ITEM_SEQ,
                             VBI.ITEM_GDS_DESC ITEM_GDS_DESC,
                             VBI.ACTL_QTY ACTL_QTY,
                             VBI.ACTL_WGT ACTL_WGT,
                             L_PT.PKG_TYPE_DESC L_PT_PKG_TYPE_DESC,
                             VBI.ITEM_MARK ITEM_MARK,
                             VBI.CNTNR_SEQ CNTNR_SEQ,
                             VC.CNTNR_MRK CNTNR_MRK,
                             CNTT.CNTNR_TYPE CNTNR_TYPE
                        FROM PKG_TYPES L_PT,
                             CNTNR_TYPES CNTT,
                             VSSL_CNTNRS VC,
                             VSSL_BL_ITEMS VBI
                       WHERE VBI.PORT_CD = VC.PORT_CD (+) AND
                             VBI.MFST_TYPE = VC.MFST_TYPE (+) AND
                             VBI.MFST_NBR = VC.MFST_NBR (+) AND
                             VBI.MFST_DT = VC.MFST_DT (+) AND
                             VBI.CNTNR_SEQ = VC.CNTNR_SEQ (+) AND
                             VC.CNTNR_TYPE_CD = CNTT.CNTNR_TYPE_CD (+) AND
                             VBI.PKG_TYPE_CD = L_PT.PKG_TYPE_CD AND
                             VBI.PORT_CD = q.PORT_CD1 AND
                             VBI.MFST_TYPE = q.MFST_TYPE1 AND
                             VBI.MFST_NBR = q.MFST_NBR2 AND
                             VBI.MFST_DT = q.MFST_DT2 AND
                             VBI.BL_SEQ = q.BL_SEQ1
                       ORDER BY VBI.ITEM_SEQ)
            LOOP
                dbms_lob.append (retVal, '<tr>' || HTML_CELL (i.ITEM_SEQ) || HTML_CELL (i.ITEM_GDS_DESC, 'text-align:right;')
                                         || HTML_CELL (i.ACTL_QTY) || HTML_CELL (i.ACTL_WGT) || HTML_CELL (i.L_PT_PKG_TYPE_DESC)
                                         || HTML_CELL (i.ITEM_MARK) || HTML_CELL (i.CNTNR_SEQ) || HTML_CELL (i.CNTNR_MRK)
                                         || HTML_CELL (i.CNTNR_TYPE) || '</tr>');
                IF i.ACTL_WGT IS NOT NULL THEN
                    v_tot_wight := NVL (v_tot_wight, 0) + i.ACTL_WGT;
                END IF;
            END LOOP;
            dbms_lob.append (retVal, '</tbody></table><table class="grp" dir="rtl"><tbody><tr><td>'
                                     || LABEL_VALUE ('الوزن :', v_tot_wight) || '</td></tr></tbody></table>');
        END LOOP;
""")

SPSS8120_HEADINGS = ('رقم المانفيست', 'تاريخ المنافست', 'رقم الوكيل الملاحي', 'اسم الوكيل الملاحـي', 'رقم الرحلة',
                     'تاريخ الوصول', 'تاريخ التفريغ', 'تاريخ الإبحار')
SPSS8120 = dict(
    name='SPSS8120', folder='SPSS8120', file='SPSS8120.xml', date='2026-12-09',
    query='Q_1 (VSSL_MFSTS, SHIPS, SHPG_AGNTS, COUNTRIES)',
    title='استعلام وطباعة مانفيستات باخرة معينة',
    caller='page 8120 through SPSS8120.PRINT_SPSS8120_ARD (ardpdf link; plsql/SPSS8120/spss8120_body.sql).',
    params=[('P_CURR_PORT_CD', 'الجمرك (P_PORT_CD في الشاشة؛ جمرك المستخدم لو مش 99)'),
            ('P_SHIP_CD', 'رمز الباخرة (فاضي = كل البواخر)'),
            ('P_IMO_CD', 'رقم IMO (فاضي = الكل)'),
            ('P_MFST_TYPE', 'نوع المانفيست (فاضي = كل الأنواع)'),
            ('START_DT', "من تاريخ هجري 'YYYY-MM-MI'"),
            ('END_DT', "حتى تاريخ هجري 'YYYY-MM-MI'"),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير')],
    notes=['الفلتر زي Q_1 بالحرف (VM.PORT_CD، SHIP_CD / MFST_TYPE / IMO_CD اختيارية، MFST_DT BETWEEN START_DT AND END_DT).',
           'الترتيب: أعمدة الـ break بتاعة G_PORT_CD (ascending) وبعدين ORDER BY MFST_TYPE, MFST_NBR بتاع الكويري.',
           'BeforeReport (ALTER SESSION NLS_DATE_FORMAT) مش لازم: التواريخ بتتكتب بـ TO_CHAR صريح.'],
    decls=(impr.PORT_NAME_TRIGGER_DECL
           + "    FUNCTION CF_1Formula (MFST_TYPE NUMBER) RETURN VARCHAR2;\n"
             "    FUNCTION CF_TITLEFormula (P_MFST_TYPE VARCHAR2) RETURN VARCHAR2;\n"),
    layout=['Layout of SPSS8120.rdf (main section Landscape, right to left):',
            '  margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name (V_PORT_NAME_SEC1), التاريخ /',
            '           الموافق / الرقم, title P_MODULE_NAME + CF_TITLE + من تاريخ / الى تاريخ, footer report number +',
            '           dates + page - here the IMPR ARD margin (logo in the middle, as IMPR2110_ARD / SPSS8809_ARD)',
            '  R_2 (G_PORT_CD, per vessel + manifest type): IMO, رمز الباخرة, اسم البـاخرة, جنسية الباخرة, نوع المانفيست (CF_1)',
            '  R_3 (G_L_CTRY_CTRY_CD, one line per manifest): رقم المانفيست, تاريخ المنافست, رقم الوكيل الملاحي,',
            '           اسم الوكيل الملاحـي, رقم الرحلة, تاريخ الوصول, تاريخ التفريغ, تاريخ الإبحار (dates MI-MM-RRRR)'],
    formulas=impr.PORT_NAME_TRIGGER + r"""
    -- CF_1Formula من الـ RDF: اسم نوع المانفيست (الـ bind :MFST_TYPE بقى parameter)
    function CF_1Formula (MFST_TYPE NUMBER) return VARCHAR2 is
     V_MEANING CG_REF_CODES.RV_MEANING%TYPE;
    begin
      SELECT CG.RV_MEANING
      INTO V_MEANING
      FROM CG_REF_CODES CG
      WHERE CG.RV_DOMAIN = 'MFST_TYPES' AND
          CG.RV_LOW_VALUE = CF_1Formula.MFST_TYPE;
           RETURN(V_MEANING);
    -- الـ RDF من غير exception: نوع مش موجود في CG_REF_CODES كان بيوقف التقرير؛ هنا بيطبع فاضي
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN (NULL);
    end;

    -- CF_TITLEFormula من الـ RDF: [نوع المانفيست] أو [جميع أنواع المانفيست]
    function CF_TITLEFormula (P_MFST_TYPE NUMBER) return VARCHAR2 is
    X  VARCHAR2(100);
    begin
    	IF CF_TITLEFormula.P_MFST_TYPE IS NOT NULL THEN
        SELECT RV_MEANING INTO X
        FROM CG_REF_CODES
        WHERE RV_DOMAIN='MFST_TYPES' AND
        RV_LOW_VALUE = CF_TITLEFormula.P_MFST_TYPE;
        X:= '['||X||']';
        RETURN (X);
    	ELSE
    		X:= '[جميع أنواع المانفيست]';
    		RETURN (X);
    		END IF;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN (NULL);
    end;
""",
    vars=r"""        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_p_ship_cd            VARCHAR2 (100) := TRIM (P_PARAMETER2);
        v_p_imo_cd             VARCHAR2 (100) := TRIM (P_PARAMETER3);
        v_p_mfst_type          VARCHAR2 (100) := TRIM (P_PARAMETER4);
        v_start_dt             DATE := TO_DATE (P_PARAMETER5, 'YYYY-MM-MI');
        v_end_dt               DATE := TO_DATE (P_PARAMETER6, 'YYYY-MM-MI');
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER7;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER8;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_prev_key             VARCHAR2 (4000);  -- G_PORT_CD اللي فات (break)
""",
    init="\n        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);\n",
    header=impr.standard_header("CF_TITLEFormula (v_p_mfst_type) || '  من تاريخ : ' || TO_CHAR (v_start_dt, 'MI-MM-RRRR') "
                                "|| '  الى تاريخ: ' || TO_CHAR (v_end_dt, 'MI-MM-RRRR')"),
    data=r"""
        -- Q_1 من الـ RDF، نفس الـ FROM / WHERE؛ الترتيب = أعمدة break الـ G_PORT_CD ثم MFST_TYPE, MFST_NBR
        FOR q IN (SELECT L_CTRY.CTRY_CD L_CTRY_CTRY_CD,
                         VM.SHIP_CD SHIP_CD2,
                         SHP.VSSL_ARBC_NAME VSSL_ARBC_NAME,
                         L_CTRY.CRTY_ARBC_NAME L_CTRY_CRTY_ARBC_NAME,
                         VM.PORT_CD PORT_CD,
                         VM.MFST_TYPE MFST_TYPE,
                         VM.MFST_NBR MFST_NBR,
                         VM.MFST_YEAR MFST_YEAR,
                         VM.MFST_DT MFST_DT,
                         VM.SHPG_AGNT_NBR SHPG_AGNT_NBR2,
                         SHAG.SHPG_AGNT_NBR SHPG_AGNT_NBR,
                         '  '|| SHAG.AGNT_ARBC_NAME AGNT_ARBC_NAME,
                         VM.VYG_NBR VYG_NBR,
                         VM.ARRVL_DT ARRVL_DT,
                         SHP.SHIP_CD SHIP_CD,
                         VM.UNLD_DT UNLD_DT,
                         VM.DPTR_DT DPTR_DT,
                         SHP.IMO_CD IMO_CD
                    FROM COUNTRIES L_CTRY,
                         SHIPS SHP,
                         SHPG_AGNTS SHAG,
                         VSSL_MFSTS VM
                   WHERE VM.SHPG_AGNT_NBR = SHAG.SHPG_AGNT_NBR AND
                         VM.PORT_CD = SHP.PORT_CD AND
                         VM.SHIP_CD = SHP.SHIP_CD AND
                         SHP.NTLY_CTRY_CD = L_CTRY.CTRY_CD AND
                         VM.PORT_CD = v_p_curr_port_cd AND
                         (v_p_ship_cd IS NULL OR SHP.SHIP_CD = v_p_ship_cd) AND
                         (v_p_mfst_type IS NULL OR VM.MFST_TYPE = v_p_mfst_type) AND
                         (v_p_imo_cd IS NULL OR SHP.IMO_CD = v_p_imo_cd) AND
                         VM.MFST_DT BETWEEN v_start_dt AND v_end_dt
                   ORDER BY SHIP_CD2, MFST_TYPE, L_CTRY_CTRY_CD, IMO_CD, VSSL_ARBC_NAME, PORT_CD, MFST_NBR)
        LOOP
            -- R_2 (G_PORT_CD): break on the vessel + manifest type
            IF v_prev_key IS NULL OR v_prev_key <> q.SHIP_CD2 || '|' || q.MFST_TYPE || '|' || q.PORT_CD THEN
                IF v_prev_key IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_key := q.SHIP_CD2 || '|' || q.MFST_TYPE || '|' || q.PORT_CD;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:1px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('IMO :', q.IMO_CD) || '</td><td>'
                                         || LABEL_VALUE ('رمز الباخرة :', q.SHIP_CD2) || '</td><td>'
                                         || LABEL_VALUE ('اسم البـاخرة :', q.VSSL_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('جنسية الباخرة:', q.L_CTRY_CRTY_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('نوع المانفيست:', CF_1Formula (q.MFST_TYPE))
                                         || '</td></tr></tbody></table>');
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>""" + '</th><th>'.join(SPSS8120_HEADINGS) + r"""</th></tr></thead><tbody>');
            END IF;
            -- R_3 (G_L_CTRY_CTRY_CD): one manifest
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.MFST_NBR) || HTML_CELL (TO_CHAR (q.MFST_DT, 'MI-MM-RRRR'))
                                     || HTML_CELL (q.SHPG_AGNT_NBR2) || HTML_CELL (q.AGNT_ARBC_NAME, 'text-align:right;')
                                     || HTML_CELL (q.VYG_NBR) || HTML_CELL (TO_CHAR (q.ARRVL_DT, 'MI-MM-RRRR'))
                                     || HTML_CELL (TO_CHAR (q.UNLD_DT, 'MI-MM-RRRR'))
                                     || HTML_CELL (TO_CHAR (q.DPTR_DT, 'MI-MM-RRRR')) || '</tr>');
        END LOOP;
        IF v_prev_key IS NOT NULL THEN
            dbms_lob.append (retVal, '</tbody></table>');
        END IF;
""")

# ----------------------------------------------------------------------------- spss8130 (report screen SPSS8130)
# Shape of SPSS8110 (manifest -> BL -> items) with the IMPR margin of SPSS8120 (port name + logo).
SPSS8130_ITEM_HEADINGS = ('مسلسل الصنف', 'نوع المركبة', 'الوصف', 'العلامة المميزة/الشاسيه')
SPSS8130 = dict(
    name='SPSS8130', folder='SPSS8130', file='SPSS8130.xml', date='2026-12-09',
    query='CG$Q_VSSL_BL_ITEMS (VSSL_MFSTS, VSSL_BLS, VSSL_BL_ITEMS, SEA_GOODS_TYPES MARK_REQ = 1, BL_OWNERS, SHIPS, '
          'SHPG_AGNTS, SD_PORTS, FORIEGN_PORTS, COUNTRIES)',
    title='تقرير المركبات بمنافست محدد',
    caller='page 8130 through SPSS8130.PRINT_SPSS8130_ARD (ardpdf link; plsql/SPSS8130/spss8130_body.sql).',
    params=[('P_CURR_PORT_CD', 'جمرك المانفيست (PORT في الشاشة)'),
            ('P_MFST_TYPE', 'نوع المانفيست'),
            ('P_MFST_NBR', 'رقم المانفيست'),
            ('P_MFST_DT', "تاريخ المانفيست 'YYYY-MM-MI' (الفورم بيبعته 'MI-MM-RRRR')"),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير')],
    notes=['الفلتر زي الـ RDF بالحرف: الأصناف اللي نوع بضاعتها MARK_REQ = 1 (مركبات) على المانفيست المحدد.',
           "مقارنة التاريخ زي الـ RDF: TO_CHAR(VM.MFST_DT,'MI-MM-RRRR') = TO_CHAR(:P_MFST_DT,'MI-MM-RRRR').",
           'الترتيب: الـ RDF من غير ORDER BY؛ هنا BL_SEQ ثم ITEM_SEQ (spec D5). CF_CG$G_* / CS_CG$G_* مش ظاهرة.',
           'BeforeReport (ALTER SESSION NLS_DATE_FORMAT) مش لازم: التواريخ بتتكتب بـ TO_CHAR صريح.'],
    decls=(impr.PORT_NAME_TRIGGER_DECL
           + "    FUNCTION vm_mfst_type_meanFormula (VM_MFST_TYPE NUMBER) RETURN VARCHAR2;\n"),
    layout=['Layout of SPSS8130.rdf (main section Landscape, right to left):',
            '  margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name (V_PORT_NAME_SEC1), التاريخ /',
            '           الموافق / الرقم, title P_MODULE_NAME, footer رقم التقرير / تاريخه هـ / م + page',
            '  R_1 (G_MFST_TYPE, per manifest): نوع المانفيست, رقم المانفيست, السنة, تاريخها, اسم الباخرة, جنسية الباخرة,',
            '           رقم الرحلة, تاريخ الوصول, تاريخ التفريغ, تاريخ الأبحار, الوكيل الملاحي',
            '  R_2 (G_BL_SEQ2, per BL): البوليصة, الرقم الأصلي, وكيل الشحن, المالك, بلد الشحن, ميناء الشحن',
            '  R_CG$G_VSSL_BL_ITEMS: مسلسل الصنف, نوع المركبة, الوصف, العلامة المميزة/الشاسيه'],
    formulas=impr.PORT_NAME_TRIGGER + r"""
    -- vm_mfst_type_meanFormula من الـ RDF: اسم نوع المانفيست (الـ bind :vm_mfst_type بقى parameter)
    function vm_mfst_type_meanFormula (VM_MFST_TYPE NUMBER) return VARCHAR2 is
    CH VARCHAR2(100);
    begin
      SELECT ' '||RV_MEANING INTO CH FROM CG_REF_CODES WHERE
      RV_DOMAIN='MFST_TYPES' AND RV_LOW_VALUE=vm_mfst_type_meanFormula.VM_MFST_TYPE;
      RETURN(CH);
    EXCEPTION
    	WHEN NO_DATA_FOUND THEN
    	RETURN(NULL);
    end;
""",
    vars=r"""        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_p_mfst_type          VARCHAR2 (100) := TRIM (P_PARAMETER2);
        v_p_mfst_nbr           VARCHAR2 (100) := TRIM (P_PARAMETER3);
        v_p_mfst_dt            DATE := TO_DATE (P_PARAMETER4, 'YYYY-MM-MI');
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER5;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER6;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_prev_mfst            VARCHAR2 (4000);  -- G_MFST_TYPE اللي فات (break)
        v_prev_bl              VARCHAR2 (4000);  -- G_BL_SEQ2 اللي فات (break)
""",
    init="\n        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);\n",
    header=impr.standard_header(),
    data=r"""
        -- CG$Q_VSSL_BL_ITEMS من الـ RDF (الأعمدة اللي في الـ layout)، نفس الـ FROM / WHERE
        FOR q IN (SELECT VM.MFST_TYPE VM_MFST_TYPE,
                         VM.MFST_NBR MFST_NBR,
                         VM.MFST_YEAR VM_MFST_YEAR,
                         VM.MFST_DT MFST_DT,
                         VM.VYG_NBR VYG_NBR,
                         VM.ARRVL_DT ARRVL_DT,
                         VM.UNLD_DT VM_UNLD_DT,
                         VM.DPTR_DT VM_DPTR_DT,
                         ' '||L_CTRY2.CRTY_ARBC_NAME L_CTRY_CRTY_ARBC_NAME2,
                         ' '||L_CTRY.CRTY_ARBC_NAME L_CTRY_CRTY_ARBC_NAME,
                         ' '||L_SHAG.AGNT_ARBC_NAME L_SHAG_AGNT_ARBC_NAME,
                         ' '||L_SHAG2.AGNT_ARBC_NAME L_SHAG2_AGNT_ARBC_NAME,
                         ' '||L_FP.PORT_ENG_NAME L_FP_PORT_ENG_NAME,
                         ' '||L_BO.OWNER_NAME L_BO_OWNER_NAME,
                         ' '||L_SHP.VSSL_ARBC_NAME L_SHP_VSSL_ARBC_NAME,
                         VB.BL_NBR BL_NBR,
                         VB.BL_SEQ BL_SEQ,
                         VBI.ITEM_SEQ ITEM_SEQ,
                         ' '||VBI.ITEM_GDS_DESC ITEM_GDS_DESC,
                         VBI.ITEM_MARK ITEM_MARK,
                         ' '||SGT.GDS_TYPE_DESC SGT_GDS_TYPE_DESC
                    FROM BL_OWNERS L_BO,
                         COUNTRIES L_CTRY2,
                         COUNTRIES L_CTRY,
                         SHIPS L_SHP,
                         SHPG_AGNTS L_SHAG,
                         VSSL_MFSTS VM,
                         SD_PORTS L_SDP,
                         SHPG_AGNTS L_SHAG2,
                         FORIEGN_PORTS L_FP,
                         VSSL_BLS VB,
                         SEA_GOODS_TYPES SGT,
                         VSSL_BL_ITEMS VBI
                   WHERE SGT.MARK_REQ = 1 AND
                         VBI.GDS_TYPE_CD = SGT.GDS_TYPE_CD AND
                         VBI.PORT_CD = VB.PORT_CD AND
                         VBI.MFST_TYPE = VB.MFST_TYPE AND
                         VBI.MFST_NBR = VB.MFST_NBR AND
                         VBI.MFST_DT = VB.MFST_DT AND
                         VBI.BL_SEQ = VB.BL_SEQ AND
                         VB.FRGN_PORT_CD = L_FP.PORT_CD AND
                         VB.CTRY_CD = L_FP.CTRY_CD AND
                         VB.FRGN_PORT_TYPE_CD = L_FP.PORT_TYPE_CD AND
                         VB.SHPG_AGNT_NBR = L_SHAG2.SHPG_AGNT_NBR AND
                         VB.DLVRY_PORT_CD = L_SDP.PORT_CD (+) AND
                         VB.PORT_CD = VM.PORT_CD AND
                         VB.MFST_TYPE = VM.MFST_TYPE AND
                         VB.MFST_NBR = VM.MFST_NBR AND
                         VB.MFST_DT = VM.MFST_DT AND
                         VB.PORT_CD = L_BO.PORT_CD (+) AND
                         VB.MFST_TYPE = L_BO.MFST_TYPE (+) AND
                         VB.MFST_NBR = L_BO.MFST_NBR (+) AND
                         VB.MFST_DT = L_BO.MFST_DT (+) AND
                         VB.OWNER_NBR = L_BO.OWNER_NBR (+) AND
                         L_FP.CTRY_CD = L_CTRY2.CTRY_CD AND
                         VM.SHPG_AGNT_NBR = L_SHAG.SHPG_AGNT_NBR AND
                         VM.PORT_CD = L_SHP.PORT_CD AND
                         VM.SHIP_CD = L_SHP.SHIP_CD AND
                         L_SHP.NTLY_CTRY_CD = L_CTRY.CTRY_CD AND
                         VM.PORT_CD = v_p_curr_port_cd AND
                         VM.MFST_TYPE = v_p_mfst_type AND
                         VM.MFST_NBR = v_p_mfst_nbr AND
                         TO_CHAR (VM.MFST_DT, 'MI-MM-RRRR') = TO_CHAR (v_p_mfst_dt, 'MI-MM-RRRR')
                   ORDER BY VM.MFST_DT, VB.BL_SEQ, VBI.ITEM_SEQ)
        LOOP
            -- R_1 (G_MFST_TYPE): break on the manifest
            IF v_prev_mfst IS NULL OR v_prev_mfst <> q.VM_MFST_TYPE || '|' || q.MFST_NBR || '|' || TO_CHAR (q.MFST_DT, 'YYYYMMDDHH24MISS') THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_mfst := q.VM_MFST_TYPE || '|' || q.MFST_NBR || '|' || TO_CHAR (q.MFST_DT, 'YYYYMMDDHH24MISS');
                v_prev_bl := NULL;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:1px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('نوع المانفيست :', vm_mfst_type_meanFormula (q.VM_MFST_TYPE)) || '</td><td>'
                                         || LABEL_VALUE ('رقم المانفيست :', q.MFST_NBR) || '</td><td>'
                                         || LABEL_VALUE ('السنة :', q.VM_MFST_YEAR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخها :', TO_CHAR (q.MFST_DT, 'MI-MM-RRRR')) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('اسم الباخرة :', q.L_SHP_VSSL_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('جنسية الباخرة :', q.L_CTRY_CRTY_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('رقم الرحلة :', q.VYG_NBR) || '</td><td>'
                                         || LABEL_VALUE ('الوكيل الملاحي :', q.L_SHAG_AGNT_ARBC_NAME) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('تاريخ الوصول :', TO_CHAR (q.ARRVL_DT, 'MI-MM-RRRR')) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ التفريغ :', TO_CHAR (q.VM_UNLD_DT, 'MI-MM-RRRR')) || '</td><td colspan="2">'
                                         || LABEL_VALUE ('تاريخ الأبحار :', TO_CHAR (q.VM_DPTR_DT, 'MI-MM-RRRR'))
                                         || '</td></tr></tbody></table>');
            END IF;
            -- R_2 (G_BL_SEQ2): break on the BL
            IF v_prev_bl IS NULL OR v_prev_bl <> TO_CHAR (q.BL_SEQ) THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_bl := TO_CHAR (q.BL_SEQ);
                dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                         || LABEL_VALUE ('البوليصة :', q.BL_SEQ) || '</td><td>'
                                         || LABEL_VALUE ('الرقم الأصلي:', q.BL_NBR) || '</td><td>'
                                         || LABEL_VALUE ('وكيل الشحن :', q.L_SHAG2_AGNT_ARBC_NAME) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('المالك :', q.L_BO_OWNER_NAME) || '</td><td>'
                                         || LABEL_VALUE ('بلد الشحن:', q.L_CTRY_CRTY_ARBC_NAME2) || '</td><td>'
                                         || LABEL_VALUE ('ميناء الشحن :', q.L_FP_PORT_ENG_NAME) || '</td></tr></tbody></table>');
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th style="width:10%;">""" + SPSS8130_ITEM_HEADINGS[0] + r"""</th><th>""" + '</th><th>'.join(SPSS8130_ITEM_HEADINGS[1:]) + r"""</th></tr></thead><tbody>');
            END IF;
            -- R_CG$G_VSSL_BL_ITEMS: one vehicle
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.ITEM_SEQ) || HTML_CELL (q.SGT_GDS_TYPE_DESC, 'text-align:right;')
                                     || HTML_CELL (q.ITEM_GDS_DESC, 'text-align:right;') || HTML_CELL (q.ITEM_MARK) || '</tr>');
        END LOOP;
        IF v_prev_bl IS NOT NULL THEN
            dbms_lob.append (retVal, '</tbody></table>');
        END IF;
""")

# ----------------------------------------------------------------------------- spss8140 (report screen SPSS8140)
# BLs (and their items) of an owner or a shipping agent, in one manifest or in a period; IMPR margin as SPSS8130.
SPSS8140_ITEM_HEADINGS = ('مسلسل الصنف', 'العدد', 'الوصف', 'العلامة المميزة/الشاسيه', 'الوزن', 'نوع التعبئه',
                          'مسلسل الحاوية', 'العلامة المميزة للحاويه', 'نوع الحاوية')
SPSS8140 = dict(
    name='SPSS8140', folder='SPSS8140', file='SPSS8140.xml', date='2026-12-09',
    query='CG$Q_VSSL_BLS (VSSL_BLS, VSSL_MFSTS, SHIPS, SHPG_AGNTS x2, FORIEGN_PORTS, COUNTRIES x2, BL_OWNERS (+)) + '
          'CG$Q_VSSL_BL_ITEMS (VSSL_BL_ITEMS, PKG_TYPES, VSSL_CNTNRS (+), CNTNR_TYPES (+)) linked on the BL keys',
    title='شاشة تقرير بوالص الشحن التي تخص مالك محدد أو وكيل شحن محدد',
    caller='page 8140 through SPSS8140.PRINT_SPSS8140_ARD (ardpdf link; plsql/SPSS8140/spss8140_body.sql).',
    params=[('P_CURR_PORT_CD', 'الجمرك (PORT في الشاشة)'),
            ('START_DT', "بداية الفترة 'YYYY-MM-MI' (الفورم بيبعته 'MI-MM-RRRR')"),
            ('END_DT', "نهاية الفترة 'YYYY-MM-MI'"),
            ('P_MFST_TYPE', 'نوع المانفيست'),
            ('P_MFST_NBR', 'رقم المانفيست (لما الفترة فاضية)'),
            ('P_MFST_DT', "تاريخ المانفيست 'YYYY-MM-MI'"),
            ('P_OWNER_NBR', 'رقم المالك (مع المانفيست)'),
            ('P_OWNER_NAME', 'اسم المالك (LIKE مع الفترة، وعنوان «للمالك»)'),
            ('P_SHIP_AGENT_NBR', 'رقم وكيل الشحن'),
            ('P_SHMNT_AGNT_NAME', 'اسم وكيل الشحن (العنوان)'),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير')],
    notes=['الفلتر زي الـ RDF بالحرف: فرعين - الفترة (START_DT / END_DT بـ RRRR-MM-MI + النوع + اسم المالك LIKE) أو '
           "المانفيست (النوع / الرقم / TO_CHAR(MFST_DT,'MI-MM-RRRR') + رقم المالك)، ووكيل الشحن في الحالتين.",
           'الـ parameter SHIP_AGENT_NBR في الـ RDF مش مستخدم (الفلتر على P_SHIP_AGENT_NBR) فمش متبعت.',
           'الأصناف: CG$Q_VSSL_BL_ITEMS مربوطة بمفاتيح البوليصة (links الـ RDF)، وفيها VC.PORT_CD = :P_CURR_PORT_CD على '
           'join خارجي: الصنف اللي من غير حاوية مش بيطلع (زي الـ RDF، spec D7).',
           'الترتيب: الـ RDF MFST_DT2, MFST_NBR2, SHPG_AGNT_NBR؛ هنا اتزود BL_SEQ والأصناف بـ ITEM_SEQ (spec D8).',
           'BeforeReport (ALTER SESSION NLS_DATE_FORMAT) مش لازم: التواريخ بتتكتب بـ TO_CHAR صريح.'],
    decls=(impr.PORT_NAME_TRIGGER_DECL
           + "    FUNCTION cf_mfst_type_meanFormula (VM_MFST_TYPE NUMBER) RETURN VARCHAR2;\n"
           + "    FUNCTION CF_dateFormula (START_DT DATE, END_DT DATE) RETURN VARCHAR2;\n"
           + "    FUNCTION CF_1Formula (P_OWNER_NAME VARCHAR2, P_SHMNT_AGNT_NAME VARCHAR2) RETURN VARCHAR2;\n"
           + "    FUNCTION CF_title_shp_agFormula (P_OWNER_NAME VARCHAR2, P_SHMNT_AGNT_NAME VARCHAR2) RETURN VARCHAR2;\n"),
    layout=['Layout of SPSS8140.rdf (main section Landscape, right to left):',
            '  margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name (V_PORT_NAME_SEC1), التاريخ /',
            '           الموافق / الرقم, title P_MODULE_NAME, CF_date (الفترة), CF_title_owner (للمالك / لوكيل الشحن),',
            '           CF_title_shp_ag, footer رقم التقرير / تاريخه هـ / م + page',
            '  R_2 (G_VM_MFST_TYPE, per manifest + owner + manifest agent): نوع المانفيست, رقم المانفيست, السنة, تاريخها,',
            '           اسم الباخرة, جنسية الباخرة, رقم الرحلة, تاريخ الوصول, تاريخ التفريغ, تاريخ الأبحار, الوكيل الملاحي',
            '  R_1 (CG$G_VSSL_BLS, per BL): البوليصة, الرقم الأصلي, وكيل الشحن, المالك, بلد الشحن, ميناء الشحن',
            '  R_CG$G_VSSL_BL_ITEMS1: ' + ', '.join(SPSS8140_ITEM_HEADINGS)],
    formulas=impr.PORT_NAME_TRIGGER + r"""
    -- CF_MFST_TYPE_MEANFormula من الـ RDF: اسم نوع المانفيست (الـ bind :vm_mfst_type بقى parameter)
    function cf_mfst_type_meanFormula (VM_MFST_TYPE NUMBER) return VARCHAR2 is
    CH VARCHAR2(100);
    begin
      SELECT ' '||RV_MEANING INTO CH FROM CG_REF_CODES WHERE
      RV_DOMAIN='MFST_TYPES' AND RV_LOW_VALUE=cf_mfst_type_meanFormula.VM_MFST_TYPE;
      RETURN(CH);
    EXCEPTION
    	WHEN NO_DATA_FOUND THEN
    	RETURN(NULL);
    end;

    -- CF_dateFormula من الـ RDF: نص الفترة
    function CF_dateFormula (START_DT DATE, END_DT DATE) return VARCHAR2 is
    CH VARCHAR2(100);
    begin
        IF CF_dateFormula.START_DT IS NOT NULL AND CF_dateFormula.END_DT IS NOT NULL THEN
      	 CH:=CH||' خلال الفترة ' ||' من : '||
      	  TO_CHAR(CF_dateFormula.START_DT,'MI-MM-RRRR')||' إلى : '||TO_CHAR(CF_dateFormula.END_DT,'MI-MM-RRRR');
      END IF;
      	RETURN(CH);
    end;

    -- CF_1Formula من الـ RDF (العمود CF_title_owner): للمالك، وإلا لوكيل الشحن
    function CF_1Formula (P_OWNER_NAME VARCHAR2, P_SHMNT_AGNT_NAME VARCHAR2) return VARCHAR2 is
    begin
      IF CF_1Formula.P_OWNER_NAME IS NOT NULL THEN
      	RETURN('للمالك: '||CF_1Formula.P_OWNER_NAME);
      else
      	IF CF_1Formula.P_SHMNT_AGNT_NAME IS NOT NULL  THEN
      RETURN('لوكيل الشحن: '||CF_1Formula.P_SHMNT_AGNT_NAME);
     ELSE
     	RETURN(NULL);
     END IF;
      end if;
       EXCEPTION
     	WHEN OTHERS THEN
     	RETURN NULL;
    end;

    -- CF_title_shp_agFormula من الـ RDF: وكيل الشحن لما المالك كمان موجود
    function CF_title_shp_agFormula (P_OWNER_NAME VARCHAR2, P_SHMNT_AGNT_NAME VARCHAR2) return VARCHAR2 is
     begin
     IF CF_title_shp_agFormula.P_SHMNT_AGNT_NAME IS NOT NULL AND CF_title_shp_agFormula.P_OWNER_NAME IS NOT NULL THEN
      RETURN('لوكيل الشحن: '||CF_title_shp_agFormula.P_SHMNT_AGNT_NAME);
     ELSE
     	RETURN(NULL);
     END IF;
     EXCEPTION
     	WHEN OTHERS THEN
     	RETURN NULL;
     end;
""",
    vars=r"""        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_start_dt             DATE := TO_DATE (P_PARAMETER2, 'YYYY-MM-MI');
        v_end_dt               DATE := TO_DATE (P_PARAMETER3, 'YYYY-MM-MI');
        v_p_mfst_type          VARCHAR2 (100) := TRIM (P_PARAMETER4);
        v_p_mfst_nbr           VARCHAR2 (100) := TRIM (P_PARAMETER5);
        v_p_mfst_dt            DATE := TO_DATE (P_PARAMETER6, 'YYYY-MM-MI');
        v_p_owner_nbr          VARCHAR2 (100) := TRIM (P_PARAMETER7);
        v_p_owner_name         VARCHAR2 (4000) := P_PARAMETER8;
        v_p_ship_agent_nbr     VARCHAR2 (100) := TRIM (P_PARAMETER9);
        v_p_shmnt_agnt_name    VARCHAR2 (4000) := P_PARAMETER10;
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER11;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER12;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_prev_mfst            VARCHAR2 (4000);  -- G_VM_MFST_TYPE اللي فات (break)
""",
    init="\n        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);\n",
    header=impr.standard_header(
        subtitle="TRIM (CF_dateFormula (v_start_dt, v_end_dt) || ' ' || CF_1Formula (v_p_owner_name, v_p_shmnt_agnt_name)"
                 " || ' ' || CF_title_shp_agFormula (v_p_owner_name, v_p_shmnt_agnt_name))"),
    data=r"""
        -- CG$Q_VSSL_BLS من الـ RDF (الأعمدة اللي في الـ layout)، نفس الـ FROM / WHERE
        FOR q IN (SELECT VM.MFST_TYPE VM_MFST_TYPE,
                         VM.MFST_NBR MFST_NBR1,
                         VM.MFST_YEAR VM_MFST_YEAR,
                         VM.MFST_DT MFST_DT1,
                         VM.VYG_NBR VYG_NBR,
                         VM.ARRVL_DT ARRVL_DT,
                         VM.UNLD_DT UNLD_DT,
                         VM.DPTR_DT VM_DPTR_DT,
                         ' '||SHP.VSSL_ARBC_NAME VSSL_ARBC_NAME,
                         ' '||L_CTRY.CRTY_ARBC_NAME L_CTRY_CRTY_ARBC_NAME,
                         SHAG.SHPG_AGNT_NBR SHPG_AGNT_NBR,
                         ' '||SHAG.AGNT_ARBC_NAME AGNT_ARBC_NAME,
                         ' '||L_SHAG.AGNT_ARBC_NAME SHAG_AGNT_ARBC_NAME,
                         ' '||L_CTRY2.CRTY_ARBC_NAME L_CTRY2_CRTY_ARBC_NAME,
                         ' '||L_FP.PORT_ENG_NAME L_FP_PORT_ENG_NAME,
                         ' '||BO.OWNER_NAME OWNER_NAME,
                         VB.OWNER_NBR OWNER_NBR,
                         VB.PORT_CD PORT_CD1,
                         VB.MFST_TYPE MFST_TYPE1,
                         VB.MFST_NBR MFST_NBR2,
                         VB.MFST_DT MFST_DT2,
                         VB.BL_SEQ BL_SEQ1,
                         VB.BL_NBR BL_NBR
                    FROM BL_OWNERS BO,
                         SHPG_AGNTS L_SHAG,
                         COUNTRIES L_CTRY2,
                         FORIEGN_PORTS L_FP,
                         COUNTRIES L_CTRY,
                         SHIPS SHP,
                         SHPG_AGNTS SHAG,
                         VSSL_MFSTS VM,
                         VSSL_BLS VB
                   WHERE VB.PORT_CD = v_p_curr_port_cd AND
                         (   (    v_start_dt IS NOT NULL AND v_end_dt IS NOT NULL AND
                                  TO_CHAR (VB.MFST_DT, 'RRRR-MM-MI') >= TO_CHAR (v_start_dt, 'RRRR-MM-MI') AND
                                  TO_CHAR (VB.MFST_DT, 'RRRR-MM-MI') <= TO_CHAR (v_end_dt, 'RRRR-MM-MI') AND
                                  VB.MFST_TYPE = v_p_mfst_type AND
                                  (BO.OWNER_NAME LIKE '%' || v_p_owner_name || '%' OR v_p_owner_name IS NULL))
                          OR (    v_start_dt IS NULL AND v_end_dt IS NULL AND
                                  VB.MFST_TYPE = v_p_mfst_type AND
                                  VB.MFST_NBR = v_p_mfst_nbr AND
                                  TO_CHAR (VB.MFST_DT, 'MI-MM-RRRR') = TO_CHAR (v_p_mfst_dt, 'MI-MM-RRRR') AND
                                  (VB.OWNER_NBR = v_p_owner_nbr OR v_p_owner_nbr IS NULL))) AND
                         (VB.SHPG_AGNT_NBR = v_p_ship_agent_nbr OR v_p_ship_agent_nbr IS NULL) AND
                         VM.PORT_CD = VB.PORT_CD AND
                         VM.MFST_TYPE = VB.MFST_TYPE AND
                         VM.MFST_NBR = VB.MFST_NBR AND
                         VM.MFST_DT = VB.MFST_DT AND
                         VM.SHPG_AGNT_NBR = SHAG.SHPG_AGNT_NBR AND
                         VM.PORT_CD = SHP.PORT_CD AND
                         VM.SHIP_CD = SHP.SHIP_CD AND
                         SHP.NTLY_CTRY_CD = L_CTRY.CTRY_CD AND
                         VB.FRGN_PORT_CD = L_FP.PORT_CD AND
                         VB.CTRY_CD = L_FP.CTRY_CD AND
                         VB.FRGN_PORT_TYPE_CD = L_FP.PORT_TYPE_CD AND
                         L_FP.CTRY_CD = L_CTRY2.CTRY_CD AND
                         VB.SHPG_AGNT_NBR = L_SHAG.SHPG_AGNT_NBR AND
                         VB.PORT_CD = BO.PORT_CD (+) AND
                         VB.MFST_TYPE = BO.MFST_TYPE (+) AND
                         VB.MFST_NBR = BO.MFST_NBR (+) AND
                         VB.MFST_DT = BO.MFST_DT (+) AND
                         VB.OWNER_NBR = BO.OWNER_NBR (+)
                   ORDER BY VB.MFST_DT, VB.MFST_NBR, SHAG.SHPG_AGNT_NBR, VB.OWNER_NBR, VB.BL_SEQ)
        LOOP
            -- R_2 (G_VM_MFST_TYPE): break on the manifest (+ owner + manifest agent, the columns of the group)
            IF v_prev_mfst IS NULL OR v_prev_mfst <> q.VM_MFST_TYPE || '|' || q.MFST_NBR1 || '|' || TO_CHAR (q.MFST_DT1, 'YYYYMMDDHH24MISS')
                                                     || '|' || q.OWNER_NBR || '|' || q.SHPG_AGNT_NBR THEN
                v_prev_mfst := q.VM_MFST_TYPE || '|' || q.MFST_NBR1 || '|' || TO_CHAR (q.MFST_DT1, 'YYYYMMDDHH24MISS')
                               || '|' || q.OWNER_NBR || '|' || q.SHPG_AGNT_NBR;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:1px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('نوع المانفيست:', cf_mfst_type_meanFormula (q.VM_MFST_TYPE)) || '</td><td>'
                                         || LABEL_VALUE ('رقم المانفيست:', q.MFST_NBR1) || '</td><td>'
                                         || LABEL_VALUE ('السنة:', q.VM_MFST_YEAR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخها:', TO_CHAR (q.MFST_DT1, 'MI-MM-RRRR')) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('اسم الباخرة:', q.VSSL_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('جنسية الباخرة:', q.L_CTRY_CRTY_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('رقم الرحلة:', q.VYG_NBR) || '</td><td>'
                                         || LABEL_VALUE ('الوكيل الملاحي:', q.AGNT_ARBC_NAME) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('تاريخ الوصول:', TO_CHAR (q.ARRVL_DT, 'MI-MM-RRRR')) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ التفريغ:', TO_CHAR (q.UNLD_DT, 'MI-MM-RRRR')) || '</td><td colspan="2">'
                                         || LABEL_VALUE ('تاريخ الأبحار :', TO_CHAR (q.VM_DPTR_DT, 'MI-MM-RRRR'))
                                         || '</td></tr></tbody></table>');
            END IF;
            -- R_1 (CG$G_VSSL_BLS): one BL
            dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                     || LABEL_VALUE ('البوليصة:', q.BL_SEQ1) || '</td><td>'
                                     || LABEL_VALUE ('الرقم الأصلي:', q.BL_NBR) || '</td><td>'
                                     || LABEL_VALUE ('وكيل الشحن:', q.SHAG_AGNT_ARBC_NAME) || '</td></tr><tr><td>'
                                     || LABEL_VALUE ('المالك:', q.OWNER_NAME) || '</td><td>'
                                     || LABEL_VALUE ('بلد الشحن:', q.L_CTRY2_CRTY_ARBC_NAME) || '</td><td>'
                                     || LABEL_VALUE ('ميناء الشحن:', q.L_FP_PORT_ENG_NAME) || '</td></tr></tbody></table>');
            dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>""" + '</th><th>'.join(SPSS8140_ITEM_HEADINGS) + r"""</th></tr></thead><tbody>');
            -- CG$Q_VSSL_BL_ITEMS من الـ RDF + links الـ RDF (PORT_CD1, MFST_TYPE1, MFST_NBR2, MFST_DT2, BL_SEQ1)
            FOR i IN (SELECT VBI.ITEM_SEQ ITEM_SEQ,
                             ' '||VBI.ITEM_GDS_DESC ITEM_GDS_DESC,
                             VBI.ACTL_QTY ACTL_QTY,
                             VBI.ACTL_WGT ACTL_WGT,
                             ' '||L_PT.PKG_TYPE_DESC L_PT_PKG_TYPE_DESC,
                             VBI.ITEM_MARK ITEM_MARK,
                             VBI.CNTNR_SEQ CNTNR_SEQ,
                             VC.CNTNR_MRK CNTNR_MRK,
                             CNTT.CNTNR_TYPE CNTNR_TYPE
                        FROM CNTNR_TYPES CNTT,
                             VSSL_CNTNRS VC,
                             PKG_TYPES L_PT,
                             VSSL_BL_ITEMS VBI
                       WHERE VBI.PORT_CD = q.PORT_CD1 AND
                             VBI.MFST_TYPE = q.MFST_TYPE1 AND
                             VBI.MFST_NBR = q.MFST_NBR2 AND
                             VBI.MFST_DT = q.MFST_DT2 AND
                             VBI.BL_SEQ = q.BL_SEQ1 AND
                             VBI.PKG_TYPE_CD = L_PT.PKG_TYPE_CD AND
                             VBI.PORT_CD = VC.PORT_CD (+) AND
                             VBI.MFST_TYPE = VC.MFST_TYPE (+) AND
                             VBI.MFST_NBR = VC.MFST_NBR (+) AND
                             VBI.MFST_DT = VC.MFST_DT (+) AND
                             VBI.CNTNR_SEQ = VC.CNTNR_SEQ (+) AND
                             VC.CNTNR_TYPE_CD = CNTT.CNTNR_TYPE_CD (+) AND
                             VC.PORT_CD = v_p_curr_port_cd
                       ORDER BY VBI.ITEM_SEQ)
            LOOP
                dbms_lob.append (retVal, '<tr>' || HTML_CELL (i.ITEM_SEQ) || HTML_CELL (i.ACTL_QTY)
                                         || HTML_CELL (i.ITEM_GDS_DESC, 'text-align:right;') || HTML_CELL (i.ITEM_MARK)
                                         || HTML_CELL (i.ACTL_WGT) || HTML_CELL (i.L_PT_PKG_TYPE_DESC, 'text-align:right;')
                                         || HTML_CELL (i.CNTNR_SEQ) || HTML_CELL (i.CNTNR_MRK) || HTML_CELL (i.CNTNR_TYPE) || '</tr>');
            END LOOP;
            dbms_lob.append (retVal, '</tbody></table>');
        END LOOP;
""")

# ----------------------------------------------------------------------------- spss8150 (report screen SPSS8150)
# Manifest -> BL -> containers of one voyage (RDF groups CG$G_MAS_G / G_BL_SEQ2 / G_CNTNR_SEQ); IMPR margin as SPSS8130.
SPSS8150_CNTNR_HEADINGS = ('مسلسل الحاوية', 'العلامة المميزة للحاوية', 'نوع الحاوية')
SPSS8150 = dict(
    name='SPSS8150', folder='SPSS8150', file='SPSS8150.xml', date='2026-12-09',
    query='CG$Q_VSSL_BL_ITEMS (VSSL_MFSTS, VSSL_BLS, VSSL_BL_ITEMS, VSSL_CNTNRS, CNTNR_TYPES, SEA_GOODS_TYPES, '
          'BL_OWNERS, SHIPS, SHPG_AGNTS, FORIEGN_PORTS, COUNTRIES, CG_REF_CODES)',
    title='تقرير بوالص تخص وكيل الشحن / مالك على رحلة',
    caller='page 8150 through SPSS8150.PRINT_SPSS8150_ARD (ardpdf link; plsql/SPSS8150/spss8150_body.sql).',
    params=[('P_CURR_PORT_CD', 'جمرك المانفيست (NVL(P_PORT_CD, P_CURR_PORT_CD) في الشاشة)'),
            ('P_MFST_NBR', 'رقم المانفيست'),
            ('P_MFST_DT', "تاريخ المانفيست 'YYYY-MM-MI' (الفورم بيبعته 'MI-MM-YYYY')"),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير')],
    notes=['الفلتر زي الـ RDF بالحرف: رقم المانفيست + اليوم (YYYY-MM-MI) + الجمرك، من غير نوع المانفيست '
           '(الـ RDF مالوش P_MFST_TYPE والفورم بيبعته وبيعد بيه؛ spec D7) ومن غير P_SHPG_AGNT_NBR.',
           'كل الربط inner زي الـ RDF: البوليصة اللي مالهاش مالك في BL_OWNERS أو صنف من غير حاوية مش بيظهر (spec D8).',
           'الحاويات: SELECT DISTINCT على أعمدة الـ layout (الـ RDF بيجمعها في G_CNTNR_SEQ)؛ الترتيب: نوع المانفيست '
           'تنازلي (breakOrder الـ RDF) ثم BL_SEQ ثم CNTNR_SEQ (spec D5).',
           'BeforeReport (ALTER SESSION NLS_DATE_FORMAT) مش لازم: التواريخ بتتكتب بـ TO_CHAR صريح.'],
    decls=impr.PORT_NAME_TRIGGER_DECL,
    layout=['Layout of SPSS8150.rdf (main section Landscape, right to left):',
            '  margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name (V_PORT_NAME_SEC1), التاريخ /',
            '           المرفقات / الرقم, title P_MODULE_NAME, footer رقم التقرير / تاريخه هـ / م + page',
            '  R_CG$G_MAS_G (per manifest type): نوع المانفيست, رقم المانفيست, السنة, تاريخ المانفيست, الباخرة,',
            '           جنسية الباخرة, الوكيل الملاحي, رقم الرحلة, تاريخ الوصول, تاريخ التفريغ, تاريخ الأبحار',
            '  R_1 (G_BL_SEQ2, per BL): م . البوليصة, نوع الأرسالية, الرقم الأصلي للبوليصة, مالك البوليصة, بلد الشحن,',
            '           ميناء الشحن, وكيل شحن البوليصة, وصف البوليصة',
            '  R_CG$G_DET_G (G_CNTNR_SEQ): مسلسل الحاوية, العلامة المميزة للحاوية, نوع الحاوية'],
    formulas=impr.PORT_NAME_TRIGGER,
    vars=r"""        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_p_mfst_nbr           VARCHAR2 (100) := TRIM (P_PARAMETER2);
        v_p_mfst_dt            DATE := TO_DATE (P_PARAMETER3, 'YYYY-MM-MI');
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER4;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER5;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_prev_mfst            VARCHAR2 (4000);  -- CG$G_MAS_G اللي فات (break)
        v_prev_bl              VARCHAR2 (4000);  -- G_BL_SEQ2 اللي فات (break)
""",
    init="\n        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);\n",
    header=impr.standard_header(),
    data=r"""
        -- CG$Q_VSSL_BL_ITEMS من الـ RDF (أعمدة الـ layout بس، DISTINCT = الحاوية مرة واحدة)، نفس الـ FROM / WHERE
        FOR q IN (SELECT DISTINCT
                         VBI.MFST_TYPE MFST_TYPE,
                         CG.RV_MEANING MFST_TYPEM,
                         VBI.MFST_NBR MFST_NBR2,
                         VM.MFST_YEAR VM_MFST_YEAR,
                         VBI.MFST_DT MFST_DT2,
                         ' '||L_SHP.VSSL_ARBC_NAME L_SHP_VSSL_ARBC_NAME,
                         ' '||L_CTRY.CRTY_ARBC_NAME L_CTRY_CRTY_ARBC_NAME,
                         ' '||L_SHAG.AGNT_ARBC_NAME L_SHAG_AGNT_ARBC_NAME,
                         VM.VYG_NBR VYG_NBR,
                         VM.ARRVL_DT ARRVL_DT,
                         VM.UNLD_DT VM_UNLD_DT,
                         VM.DPTR_DT VM_DPTR_DT,
                         VBI.BL_SEQ BL_SEQ2,
                         L_VC.SHPMT_TYPE_CD L_VC_SHPMT_TYPE_CD,
                         ' '||CG1.RV_MEANING L_VC_SHPMT_TYPE_CDM,
                         ' '||VB.BL_SHPMT_GNRL_DESC BL_SHPMT_GNRL_DESC,
                         VB.BL_NBR BL_NBR,
                         ' '||L_BO.OWNER_NAME L_BO_OWNER_NAME,
                         ' '||L_CTRY2.CRTY_ARBC_NAME L_CTRY_CRTY_ARBC_NAME2,
                         ' '||L_FP.PORT_ENG_NAME L_FP_PORT_ENG_NAME,
                         ' '||L_SHAG2.AGNT_ARBC_NAME L_SHAG2_AGNT_ARBC_NAME,
                         VBI.CNTNR_SEQ CNTNR_SEQ,
                         L_VC.CNTNR_MRK L_VC_CNTNR_MRK,
                         ' '||L_CNTT.CNTNR_TYPE L_CNTT_CNTNR_TYPE
                    FROM CG_REF_CODES CG1,
                         CG_REF_CODES CG,
                         COUNTRIES L_CTRY2,
                         FORIEGN_PORTS L_FP,
                         SHPG_AGNTS L_SHAG2,
                         BL_OWNERS L_BO,
                         VSSL_BLS VB,
                         SEA_GOODS_TYPES SGT,
                         COUNTRIES L_CTRY,
                         SHIPS L_SHP,
                         SHPG_AGNTS L_SHAG,
                         VSSL_MFSTS VM,
                         CNTNR_TYPES L_CNTT,
                         VSSL_CNTNRS L_VC,
                         VSSL_BL_ITEMS VBI
                   WHERE (VB.MFST_NBR = v_p_mfst_nbr) AND
                         (TO_CHAR (VB.MFST_DT, 'YYYY-MM-MI') = TO_CHAR (v_p_mfst_dt, 'YYYY-MM-MI')) AND
                         (VB.PORT_CD = v_p_curr_port_cd) AND
                         (VBI.MFST_NBR IS NOT NULL) AND
                         VBI.PORT_CD = L_VC.PORT_CD AND
                         VBI.MFST_TYPE = L_VC.MFST_TYPE AND
                         VBI.MFST_NBR = L_VC.MFST_NBR AND
                         VBI.MFST_DT = L_VC.MFST_DT AND
                         VBI.CNTNR_SEQ = L_VC.CNTNR_SEQ AND
                         L_VC.CNTNR_TYPE_CD = L_CNTT.CNTNR_TYPE_CD AND
                         L_VC.PORT_CD = VM.PORT_CD AND
                         L_VC.MFST_TYPE = VM.MFST_TYPE AND
                         L_VC.MFST_NBR = VM.MFST_NBR AND
                         L_VC.MFST_DT = VM.MFST_DT AND
                         VM.SHPG_AGNT_NBR = L_SHAG.SHPG_AGNT_NBR AND
                         VM.PORT_CD = L_SHP.PORT_CD AND
                         VM.SHIP_CD = L_SHP.SHIP_CD AND
                         L_SHP.NTLY_CTRY_CD = L_CTRY.CTRY_CD AND
                         VBI.GDS_TYPE_CD = SGT.GDS_TYPE_CD AND
                         VBI.PORT_CD = VB.PORT_CD AND
                         VBI.MFST_TYPE = VB.MFST_TYPE AND
                         VBI.MFST_NBR = VB.MFST_NBR AND
                         VBI.MFST_DT = VB.MFST_DT AND
                         VBI.BL_SEQ = VB.BL_SEQ AND
                         VB.PORT_CD = L_BO.PORT_CD AND
                         VB.MFST_TYPE = L_BO.MFST_TYPE AND
                         VB.MFST_NBR = L_BO.MFST_NBR AND
                         VB.MFST_DT = L_BO.MFST_DT AND
                         VB.OWNER_NBR = L_BO.OWNER_NBR AND
                         VB.SHPG_AGNT_NBR = L_SHAG2.SHPG_AGNT_NBR AND
                         VB.FRGN_PORT_CD = L_FP.PORT_CD AND
                         VB.CTRY_CD = L_FP.CTRY_CD AND
                         VB.FRGN_PORT_TYPE_CD = L_FP.PORT_TYPE_CD AND
                         L_FP.CTRY_CD = L_CTRY2.CTRY_CD AND
                         CG.RV_DOMAIN = 'MFST_TYPES' AND CG.RV_LOW_VALUE = VBI.MFST_TYPE AND
                         CG1.RV_DOMAIN (+) = 'CNTNR_SHPMT_TYPE' AND CG1.RV_LOW_VALUE (+) = L_VC.SHPMT_TYPE_CD
                   ORDER BY MFST_TYPEM DESC, MFST_TYPE, BL_SEQ2, L_VC_SHPMT_TYPE_CD, CNTNR_SEQ)
        LOOP
            -- R_CG$G_MAS_G: break on the manifest type
            IF v_prev_mfst IS NULL OR v_prev_mfst <> q.MFST_TYPEM || '|' || q.MFST_TYPE THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_mfst := q.MFST_TYPEM || '|' || q.MFST_TYPE;
                v_prev_bl := NULL;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:1px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('نوع المانفيست :', ' ' || q.MFST_TYPEM) || '</td><td>'
                                         || LABEL_VALUE ('رقم المانفيست :', q.MFST_NBR2) || '</td><td>'
                                         || LABEL_VALUE ('السنة :', q.VM_MFST_YEAR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ المانفيست :', TO_CHAR (q.MFST_DT2, 'MI-MM-YYYY')) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('الباخرة :', q.L_SHP_VSSL_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('جنسية الباخرة :', q.L_CTRY_CRTY_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('الوكيل الملاحي :', q.L_SHAG_AGNT_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('رقم الرحلة :', q.VYG_NBR) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('تاريخ الوصول :', TO_CHAR (q.ARRVL_DT, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ التفريغ :', TO_CHAR (q.VM_UNLD_DT, 'MI-MM-YYYY')) || '</td><td colspan="2">'
                                         || LABEL_VALUE ('تاريخ الأبحار :', TO_CHAR (q.VM_DPTR_DT, 'MI-MM-YYYY'))
                                         || '</td></tr></tbody></table>');
            END IF;
            -- R_1 (G_BL_SEQ2): break on the BL (and its shipment type, a break column of the RDF group)
            IF v_prev_bl IS NULL OR v_prev_bl <> q.BL_SEQ2 || '|' || q.L_VC_SHPMT_TYPE_CD THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_bl := q.BL_SEQ2 || '|' || q.L_VC_SHPMT_TYPE_CD;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                         || LABEL_VALUE ('م . البوليصة:', q.BL_SEQ2) || '</td><td>'
                                         || LABEL_VALUE ('نوع الأرسالية :', q.L_VC_SHPMT_TYPE_CDM) || '</td><td>'
                                         || LABEL_VALUE ('الرقم الأصلي للبوليصة :', q.BL_NBR) || '</td><td>'
                                         || LABEL_VALUE ('مالك البوليصة :', q.L_BO_OWNER_NAME) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('بلد الشحن:', q.L_CTRY_CRTY_ARBC_NAME2) || '</td><td>'
                                         || LABEL_VALUE ('ميناء الشحن :', q.L_FP_PORT_ENG_NAME) || '</td><td colspan="2">'
                                         || LABEL_VALUE ('وكيل شحن البوليصة :', q.L_SHAG2_AGNT_ARBC_NAME) || '</td></tr><tr><td colspan="4">'
                                         || LABEL_VALUE ('وصف البوليصة :', q.BL_SHPMT_GNRL_DESC) || '</td></tr></tbody></table>');
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th style="width:15%;">""" + SPSS8150_CNTNR_HEADINGS[0] + r"""</th><th>""" + '</th><th>'.join(SPSS8150_CNTNR_HEADINGS[1:]) + r"""</th></tr></thead><tbody>');
            END IF;
            -- R_CG$G_DET_G (G_CNTNR_SEQ): one container
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.CNTNR_SEQ) || HTML_CELL (q.L_VC_CNTNR_MRK)
                                     || HTML_CELL (q.L_CNTT_CNTNR_TYPE, 'text-align:right;') || '</tr>');
        END LOOP;
        IF v_prev_bl IS NOT NULL THEN
            dbms_lob.append (retVal, '</tbody></table>');
        END IF;
""")

# ----------------------------------------------------------------------------- spss8160 (report screen SPSS8160)
# One manifest (G_MFST_TYPE) -> its MFST_FRAMES rows per shipping agent (CG$G_MFST_FRAMES); margin as SPSS8150.
SPSS8160_HEADINGS = ('رمز وكيل الشحن', 'اسم وكيل الشحن', 'اجمالي عدد بوالص', 'اجمالي عدد حاويات', 'بوالص- زيادة',
                     'بوالص- نقص')
SPSS8160 = dict(
    name='SPSS8160', folder='SPSS8160', file='SPSS8160.xml', date='2026-12-09',
    query='CG$Q_MFST_FRAMES (MFST_FRAMES, VSSL_MFSTS, SHIPS, COUNTRIES, SHPG_AGNTS x2) + CF_1 (CG_REF_CODES MFST_TYPES)',
    title='تقرير ملخص محتويات المنافست',
    caller='page 8160 through SPSS8160.PRINT_SPSS8160_ARD (ardpdf link; plsql/SPSS8160/spss8160_body.sql).',
    params=[('P_CURR_PORT_CD', 'جمرك المانفيست (P_PORT_CD أو جمرك المستخدم)'),
            ('P_MFST_TYPE', 'نوع المانفيست'),
            ('P_MFST_NBR', 'رقم المانفيست'),
            ('P_MFST_DT', "تاريخ المانفيست 'YYYY-MM-MI' (الفورم بيبعته 'MI-MM-RRRR')"),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير')],
    notes=['الفلتر زي الـ RDF: الجمرك + النوع + الرقم + تاريخ المانفيست؛ التاريخ بيتقارن باليوم (YYYY-MM-MI) زي '
           'باقي تقارير SPSS81xx، لأن الـ RDF بيقارن VM.MFST_DT = :P_MFST_DT بعد قراءة الماسك MI-MM-RRRR (spec D4).',
           'عمود «رمز وكيل الشحن» في جدول الوكلاء بيعرض VM.SHPG_AGNT_NBR (الوكيل الملاحي) زي الـ layout بالحرف، '
           'مش MF.SHPG_AGNT_NBR (spec D7).',
           'كل الربط inner زي الـ RDF؛ ترتيب الصفوف من غير ORDER BY في الـ RDF: هنا MF.SHPG_AGNT_NBR (spec D8).',
           'BeforeReport (ALTER SESSION NLS_DATE_FORMAT) مش لازم: التواريخ بتتكتب بـ TO_CHAR صريح.'],
    decls=impr.PORT_NAME_TRIGGER_DECL,
    layout=['Layout of SPSS8160.rdf (main section Portrait, right to left):',
            '  margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name (V_PORT_NAME_SEC1), التاريخ /',
            '           المرفقات / الرقم, title P_MODULE_NAME, footer رقم التقرير / تاريخه هـ / م + page',
            '  G_MFST_TYPE (manifest): نوع المانفيست (CF_1), رقم المانفيست, السنة, تاريخ المانفيست, اسم الباخرة,',
            '           جنسيتها, رمز الوكيل, اسم الوكيل, رقم الرحلة, تاريخ الوصول للميناء, تاريخ انتهاء التفريغ, تاريخ الأبحار',
            '  CG$G_MFST_FRAMES (per agent): رمز وكيل الشحن, اسم وكيل الشحن, اجمالي عدد بوالص, اجمالي عدد حاويات,',
            '           بوالص- زيادة, بوالص- نقص'],
    formulas=impr.PORT_NAME_TRIGGER,
    vars=r"""        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_p_mfst_type          VARCHAR2 (100) := TRIM (P_PARAMETER2);
        v_p_mfst_nbr           VARCHAR2 (100) := TRIM (P_PARAMETER3);
        v_p_mfst_dt            DATE := TO_DATE (P_PARAMETER4, 'YYYY-MM-MI');
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER5;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER6;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_first                BOOLEAN := TRUE;  -- G_MFST_TYPE printed once
""",
    init="\n        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);\n",
    header=impr.standard_header(),
    data=r"""
        -- CG$Q_MFST_FRAMES من الـ RDF (أعمدة الـ layout)، نفس الـ FROM / WHERE؛ CF_1 = معنى نوع المانفيست
        FOR q IN (SELECT VM.MFST_TYPE VM_MFST_TYPE,
                         (SELECT CG.RV_MEANING FROM CG_REF_CODES CG
                           WHERE CG.RV_DOMAIN = 'MFST_TYPES' AND CG.RV_LOW_VALUE = TO_CHAR (VM.MFST_TYPE)) CF_1,
                         VM.MFST_NBR MFST_NBR,
                         VM.MFST_YEAR VM_MFST_YEAR,
                         VM.MFST_DT MFST_DT,
                         ' '||L_SHP.VSSL_ARBC_NAME L_SHP_VSSL_ARBC_NAME,
                         ' '||L_CTRY.CRTY_ARBC_NAME L_CTRY_CRTY_ARBC_NAME,
                         VM.SHPG_AGNT_NBR VM_SHPG_AGNT_NBR,
                         ' '||L_SHAG2.AGNT_ARBC_NAME L_SHAG2_AGNT_ARBC_NAME,
                         VM.VYG_NBR VYG_NBR,
                         VM.ARRVL_DT ARRVL_DT,
                         VM.UNLD_DT VM_UNLD_DT,
                         VM.DPTR_DT VM_DPTR_DT,
                         ' '||L_SHAG.AGNT_ARBC_NAME L_SHAG_AGNT_ARBC_NAME,
                         MF.AGNT_TOT_BLS AGNT_TOT_BLS,
                         MF.AGNT_TOT_CNTNRS AGNT_TOT_CNTNRS,
                         MF.EXCESS_BLS EXCESS_BLS,
                         MF.SHORTAGE_BLS SHORTAGE_BLS
                    FROM SHPG_AGNTS L_SHAG,
                         COUNTRIES L_CTRY,
                         SHIPS L_SHP,
                         SHPG_AGNTS L_SHAG2,
                         VSSL_MFSTS VM,
                         MFST_FRAMES MF
                   WHERE MF.PORT_CD = VM.PORT_CD AND
                         MF.MFST_TYPE = VM.MFST_TYPE AND
                         MF.MFST_NBR = VM.MFST_NBR AND
                         MF.MFST_DT = VM.MFST_DT AND
                         VM.SHPG_AGNT_NBR = L_SHAG2.SHPG_AGNT_NBR AND
                         VM.PORT_CD = L_SHP.PORT_CD AND
                         VM.SHIP_CD = L_SHP.SHIP_CD AND
                         L_SHP.NTLY_CTRY_CD = L_CTRY.CTRY_CD AND
                         MF.SHPG_AGNT_NBR = L_SHAG.SHPG_AGNT_NBR AND
                         VM.PORT_CD = v_p_curr_port_cd AND
                         VM.MFST_TYPE = v_p_mfst_type AND
                         VM.MFST_NBR = v_p_mfst_nbr AND
                         TO_CHAR (VM.MFST_DT, 'YYYY-MM-MI') = TO_CHAR (v_p_mfst_dt, 'YYYY-MM-MI')
                   ORDER BY MF.SHPG_AGNT_NBR)
        LOOP
            IF v_first THEN
                v_first := FALSE;
                -- G_MFST_TYPE: the manifest (one per report: the key is fixed by the parameters)
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:1px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('نوع المانفيست:', ' ' || q.CF_1) || '</td><td>'
                                         || LABEL_VALUE ('رقم المانـفيست:', q.MFST_NBR) || '</td><td>'
                                         || LABEL_VALUE ('السـنـة:', q.VM_MFST_YEAR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ المانفيست:', TO_CHAR (q.MFST_DT, 'MI-MM-YYYY')) || '</td></tr><tr><td colspan="2">'
                                         || LABEL_VALUE ('اسم الباخرة :', q.L_SHP_VSSL_ARBC_NAME) || '</td><td colspan="2">'
                                         || LABEL_VALUE ('جــــنســيتهـــــا:', q.L_CTRY_CRTY_ARBC_NAME) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('رمز الوكيل:', q.VM_SHPG_AGNT_NBR) || '</td><td colspan="3">'
                                         || LABEL_VALUE ('اسم الوكيـل:', q.L_SHAG2_AGNT_ARBC_NAME) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('رقم الـرحلة:', q.VYG_NBR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ الوصول للميناء:', TO_CHAR (q.ARRVL_DT, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ انتهاء التفريغ:', TO_CHAR (q.VM_UNLD_DT, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ الأبحار:', TO_CHAR (q.VM_DPTR_DT, 'MI-MM-YYYY'))
                                         || '</td></tr></tbody></table>');
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>""" + '</th><th>'.join(SPSS8160_HEADINGS) + r"""</th></tr></thead><tbody>');
            END IF;
            -- CG$G_MFST_FRAMES: one shipping agent (رمز وكيل الشحن = VM_SHPG_AGNT_NBR as the RDF field F_SHPG_AGNT_NBR)
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.VM_SHPG_AGNT_NBR)
                                     || HTML_CELL (q.L_SHAG_AGNT_ARBC_NAME, 'text-align:right;')
                                     || HTML_CELL (q.AGNT_TOT_BLS) || HTML_CELL (q.AGNT_TOT_CNTNRS)
                                     || HTML_CELL (q.EXCESS_BLS) || HTML_CELL (q.SHORTAGE_BLS) || '</tr>');
        END LOOP;
        IF NOT v_first THEN
            dbms_lob.append (retVal, '</tbody></table>');
        END IF;
""")

# ----------------------------------------------------------------------------- spss8170 (report screen SPSS8170)
# BLs + items of the manifests loaded in one country / foreign port (Q_1); groups G_PORT_CD1 (manifest) ->
# G_L_VB_MFST_NBR (BL) -> G_MFST_NBR (item); margin as SPSS8160.
SPSS8170_HEADINGS = ('مسلسل الصنف', 'وصف الصنف', 'نوع التعبئة', 'الكمية', 'الوزن', 'العلامة المميزة / الشاسية', 'مسلسل الحاوية', 'علامـــة الحـــاوية', 'نوع الحاوية')
# port name trigger with a VARCHAR2 port (LOV value stays text, no TO_NUMBER - user rule 2026-12-09)
SPSS8170_PORT_NAME_DECL = impr.PORT_NAME_TRIGGER_DECL.replace('P_CURR_PORT_CD NUMBER', 'P_CURR_PORT_CD VARCHAR2')
SPSS8170_PORT_NAME = (impr.PORT_NAME_TRIGGER.replace('P_CURR_PORT_CD NUMBER', 'P_CURR_PORT_CD VARCHAR2')
                      .replace("IF P_CURR_PORT_CD = '99' THEN", "IF P_CURR_PORT_CD = '99' THEN"))
SPSS8170 = dict(
    name='SPSS8170', folder='SPSS8170', file='SPSS8170.xml', date='2026-12-09',
    query='Q_1 (VSSL_MFSTS, VSSL_BLS, VSSL_BL_ITEMS, VSSL_CNTNRS, CNTNR_TYPES, PKG_TYPES, BL_OWNERS, SHIPS, '
          'SHPG_AGNTS x2, FORIEGN_PORTS, COUNTRIES x2) + CF_1 / CF_2 / V_BILL_COUNT / V_CNTNR_COUNT',
    title='تقرير البوالص الواردة من بلد أو ميناء شحن محدد',
    caller='page 8170 through SPSS8170.PRINT_SPSS8170_ARD (ardpdf link; plsql/SPSS8170/spss8170_body.sql).',
    params=[('P_CURR_PORT_CD', 'جمرك المستخدم أو الجمرك المختار (اسم الجمرك في الهيدر بس)'),
            ('P_CTRY', 'بلد الشحن'),
            ('P_FRGN_PORT_CD', 'ميناء الشحن (اختياري)'),
            ('P_MFST_TYPE', 'نوع المانفيست'),
            ('P_MFST_NBR', 'رقم المانفيست (اختياري)'),
            ('START_DT', "الفترة من 'YYYY-MM-MI'"),
            ('END_DT', "الفترة إلى 'YYYY-MM-MI'"),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير')],
    notes=['الفلتر زي الـ RDF بالحرف: البلد + الميناء + الرقم + النوع + الفترة؛ مفيش فلتر على الجمرك (الـ RDF '
           'مالوش، P_CURR_PORT_CD للهيدر بس - spec D3).',
           'شرط نهاية الفترة زي الـ RDF: (<= END_DT OR START_DT IS NULL)؛ من غير END_DT مع START_DT مفيش صفوف (spec D6).',
           'الـ RDF بيكسر المانفيست على MFST_NBR / MFST_DT بس؛ هنا الكسر بيضيف الجمرك عشان مانفيستين بنفس الرقم '
           'والتاريخ في جمركين ما يتدمجوش، والترتيب بيكمل بـ BL_SEQ / ITEM_SEQ (spec D7).',
           'V_BILL_COUNT / V_CNTNR_COUNT: عدد بوالص / حاويات المانفيست اللي بلدها P_CTRY زي الـ formulas.',
           'BeforeReport (ALTER SESSION NLS_DATE_FORMAT) مش لازم: التواريخ بتتكتب بـ TO_CHAR صريح.'],
    decls=SPSS8170_PORT_NAME_DECL,
    layout=['Layout of SPSS8170.rdf (right to left):',
            '  margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name (V_PORT_NAME_SEC1), التاريخ /',
            '           المرفقات / الرقم, title P_MODULE_NAME + CF_2 (بلد الشحن / ميناء الشحن / الفترة), footer رقم التقرير',
            '  G_PORT_CD1 (manifest): رقم المنافيست, تاريخ المنافيست, اسم الباخرة, الوكيل الملاحي, نوع المنافيست (CF_1),',
            '           السنة, جنسية الباخرة, اجمالي البوالص (V_BILL_COUNT), اجمالي الحاويات (V_CNTNR_COUNT)',
            '  G_L_VB_MFST_NBR (BL): م/البوليصة, الرقم, وكيل الشحن, المالك, ميناء الشحن',
            '  G_MFST_NBR (item): ' + ', '.join(SPSS8170_HEADINGS)],
    formulas=SPSS8170_PORT_NAME,
    vars=r"""        -- LOV values stay text (never TO_NUMBER: a LOV may return characters - user rule 2026-12-09)
        v_p_curr_port_cd       VARCHAR2 (20) := P_PARAMETER1;
        v_p_ctry               VARCHAR2 (20) := P_PARAMETER2;
        v_p_frgn_port_cd       VARCHAR2 (20) := P_PARAMETER3;
        v_p_mfst_type          VARCHAR2 (20) := P_PARAMETER4;
        v_p_mfst_nbr           VARCHAR2 (20) := P_PARAMETER5;
        v_start_dt             DATE := TO_DATE (P_PARAMETER6, 'YYYY-MM-MI');
        v_end_dt               DATE := TO_DATE (P_PARAMETER7, 'YYYY-MM-MI');
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER8;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER9;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_ctry_name            VARCHAR2 (100);   -- CF_2
        v_frgn_name            VARCHAR2 (100);   -- CF_2
        v_bill_count           NUMBER;           -- V_BILL_COUNT
        v_cntnr_count          NUMBER;           -- V_CNTNR_COUNT
        v_prev_mfst            VARCHAR2 (4000);  -- G_PORT_CD1 اللي فات (break)
        v_prev_bl              VARCHAR2 (4000);  -- G_L_VB_MFST_NBR اللي فات (break)
""",
    init=r"""
        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        -- CF_2: بلد الشحن / ميناء الشحن / الفترة تحت العنوان
        BEGIN
            SELECT CRTY_ARBC_NAME INTO v_ctry_name FROM COUNTRIES WHERE CTRY_CD = v_p_ctry;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN NULL;
        END;
        IF v_p_frgn_port_cd IS NOT NULL THEN
            BEGIN
                SELECT MAX (PORT_ENG_NAME) INTO v_frgn_name FROM FORIEGN_PORTS
                 WHERE CTRY_CD = v_p_ctry AND PORT_CD = v_p_frgn_port_cd AND PORT_TYPE_CD = 1;
            END;
        END IF;
""",
    header=impr.standard_header(),
    data=r"""
        dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                 || LABEL_VALUE ('بلد الشحن:', ' ' || v_ctry_name)
                                 || CASE WHEN v_frgn_name IS NOT NULL THEN '</td><td>' || LABEL_VALUE ('ميناء الشحن:', ' ' || v_frgn_name) END
                                 || CASE WHEN v_start_dt IS NOT NULL AND v_end_dt IS NOT NULL
                                         THEN '</td><td>' || LABEL_VALUE ('الفترة من:', TO_CHAR (v_start_dt, 'DD-MM-YYYY'))
                                              || '</td><td>' || LABEL_VALUE ('إلى:', TO_CHAR (v_end_dt, 'DD-MM-YYYY')) END
                                 || '</td></tr></tbody></table>');
        -- Q_1 من الـ RDF (أعمدة الـ layout)، نفس الـ FROM / WHERE
        FOR q IN (SELECT VB.PORT_CD PORT_CD1,
                         VB.MFST_TYPE MFST_TYPE1,
                         (SELECT CG.RV_MEANING FROM CG_REF_CODES CG
                           WHERE CG.RV_DOMAIN = 'MFST_TYPES' AND CG.RV_LOW_VALUE = TO_CHAR (VB.MFST_TYPE)) CF_1,
                         VBI.MFST_NBR MFST_NBR,
                         VBI.MFST_DT MFST_DT,
                         VM.MFST_YEAR VM_MFST_YEAR,
                         ' '||SHP.VSSL_ARBC_NAME VSSL_ARBC_NAME,
                         ' '||L_CTRY.CRTY_ARBC_NAME L_CTRY_CRTY_ARBC_NAME,
                         ' '||SHAG.AGNT_ARBC_NAME AGNT_ARBC_NAME,
                         VB.CTRY_CD CTRY_CD,
                         VBI.BL_SEQ BL_SEQ,
                         VB.BL_NBR BL_NBR,
                         ' '||L_SHAG.AGNT_ARBC_NAME SHAG_AGNT_ARBC_NAME,
                         ' '||BO.OWNER_NAME OWNER_NAME,
                         ' '||L_FP.PORT_ENG_NAME L_FP_PORT_ENG_NAME,
                         VBI.ITEM_SEQ ITEM_SEQ,
                         VBI.ITEM_GDS_DESC ITEM_GDS_DESC,
                         L_PT.PKG_TYPE_DESC L_PT_PKG_TYPE_DESC,
                         VBI.ACTL_QTY ACTL_QTY,
                         VBI.ACTL_WGT ACTL_WGT,
                         VBI.ITEM_MARK ITEM_MARK,
                         VBI.CNTNR_SEQ CNTNR_SEQ,
                         VC.CNTNR_MRK CNTNR_MRK,
                         CNTT.CNTNR_TYPE CNTNR_TYPE
                    FROM SHPG_AGNTS L_SHAG,
                         COUNTRIES L_CTRY2,
                         FORIEGN_PORTS L_FP,
                         COUNTRIES L_CTRY,
                         SHIPS SHP,
                         SHPG_AGNTS SHAG,
                         VSSL_MFSTS VM,
                         BL_OWNERS BO,
                         VSSL_BLS VB,
                         CNTNR_TYPES CNTT,
                         VSSL_CNTNRS VC,
                         PKG_TYPES L_PT,
                         VSSL_BL_ITEMS VBI
                   WHERE VB.PORT_CD = BO.PORT_CD (+) AND
                         VB.MFST_TYPE = BO.MFST_TYPE (+) AND
                         VB.MFST_NBR = BO.MFST_NBR (+) AND
                         VB.MFST_DT = BO.MFST_DT (+) AND
                         VB.OWNER_NBR = BO.OWNER_NBR (+) AND
                         VB.PORT_CD = VM.PORT_CD AND
                         VB.MFST_TYPE = VM.MFST_TYPE AND
                         VB.MFST_NBR = VM.MFST_NBR AND
                         VB.MFST_DT = VM.MFST_DT AND
                         VM.SHPG_AGNT_NBR = SHAG.SHPG_AGNT_NBR AND
                         VM.PORT_CD = SHP.PORT_CD AND
                         VM.SHIP_CD = SHP.SHIP_CD AND
                         SHP.NTLY_CTRY_CD = L_CTRY.CTRY_CD AND
                         VB.FRGN_PORT_CD = L_FP.PORT_CD AND
                         VB.CTRY_CD = L_FP.CTRY_CD AND
                         VB.FRGN_PORT_TYPE_CD = L_FP.PORT_TYPE_CD AND
                         L_FP.CTRY_CD = L_CTRY2.CTRY_CD AND
                         VB.SHPG_AGNT_NBR = L_SHAG.SHPG_AGNT_NBR AND
                         VB.PORT_CD = VBI.PORT_CD AND
                         VB.MFST_TYPE = VBI.MFST_TYPE AND
                         VB.MFST_NBR = VBI.MFST_NBR AND
                         VB.MFST_DT = VBI.MFST_DT AND
                         VB.BL_SEQ = VBI.BL_SEQ AND
                         VBI.PKG_TYPE_CD = L_PT.PKG_TYPE_CD AND
                         VBI.PORT_CD = VC.PORT_CD (+) AND
                         VBI.MFST_TYPE = VC.MFST_TYPE (+) AND
                         VBI.MFST_NBR = VC.MFST_NBR (+) AND
                         VBI.MFST_DT = VC.MFST_DT (+) AND
                         VBI.CNTNR_SEQ = VC.CNTNR_SEQ (+) AND
                         VC.CNTNR_TYPE_CD = CNTT.CNTNR_TYPE_CD (+) AND
                         L_CTRY2.CTRY_CD = v_p_ctry AND
                         VB.FRGN_PORT_CD = NVL (v_p_frgn_port_cd, VB.FRGN_PORT_CD) AND
                         VB.MFST_NBR = NVL (v_p_mfst_nbr, VB.MFST_NBR) AND
                         VM.MFST_TYPE = NVL (v_p_mfst_type, VM.MFST_TYPE) AND
                         (TO_CHAR (VB.MFST_DT, 'YYYY-MM-MI') >= TO_CHAR (v_start_dt, 'YYYY-MM-MI') OR v_start_dt IS NULL) AND
                         (TO_CHAR (VB.MFST_DT, 'YYYY-MM-MI') <= TO_CHAR (v_end_dt, 'YYYY-MM-MI') OR v_start_dt IS NULL)
                   ORDER BY VBI.MFST_NBR, VBI.MFST_DT, VB.PORT_CD, VBI.BL_SEQ, VBI.ITEM_SEQ)
        LOOP
            -- G_PORT_CD1: break on the manifest
            IF v_prev_mfst IS NULL OR v_prev_mfst <> q.PORT_CD1 || '|' || q.MFST_NBR || '|' || TO_CHAR (q.MFST_DT, 'YYYYMMDDHH24MISS') THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_mfst := q.PORT_CD1 || '|' || q.MFST_NBR || '|' || TO_CHAR (q.MFST_DT, 'YYYYMMDDHH24MISS');
                v_prev_bl := NULL;
                -- V_BILL_COUNT / V_CNTNR_COUNT formulas (BLs / containers of the manifest from the country)
                SELECT COUNT (*) INTO v_bill_count FROM VSSL_BLS
                 WHERE PORT_CD = q.PORT_CD1 AND MFST_TYPE = q.MFST_TYPE1 AND MFST_NBR = q.MFST_NBR
                   AND MFST_DT = q.MFST_DT AND CTRY_CD = q.CTRY_CD;
                SELECT COUNT (DISTINCT VBI2.CNTNR_SEQ) INTO v_cntnr_count FROM VSSL_BLS VB2, VSSL_BL_ITEMS VBI2
                 WHERE VB2.PORT_CD = q.PORT_CD1 AND VB2.MFST_TYPE = q.MFST_TYPE1 AND VB2.MFST_NBR = q.MFST_NBR
                   AND VB2.MFST_DT = q.MFST_DT AND VB2.CTRY_CD = q.CTRY_CD
                   AND VB2.PORT_CD = VBI2.PORT_CD AND VB2.MFST_TYPE = VBI2.MFST_TYPE AND VB2.MFST_NBR = VBI2.MFST_NBR
                   AND VB2.MFST_DT = VBI2.MFST_DT AND VB2.BL_SEQ = VBI2.BL_SEQ AND VBI2.CNTNR_SEQ IS NOT NULL;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:1px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('رقــــم المنافيست:', q.MFST_NBR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ المنافيست:', TO_CHAR (q.MFST_DT, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('نوع المنافيست:', ' ' || q.CF_1) || '</td><td>'
                                         || LABEL_VALUE ('السنة:', q.VM_MFST_YEAR) || '</td></tr><tr><td colspan="2">'
                                         || LABEL_VALUE ('اســــم البــــــاخرة:', q.VSSL_ARBC_NAME) || '</td><td colspan="2">'
                                         || LABEL_VALUE ('جنسية البـاخرة:', q.L_CTRY_CRTY_ARBC_NAME) || '</td></tr><tr><td colspan="2">'
                                         || LABEL_VALUE ('الوكيل المــلاحي:', q.AGNT_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('اجمالي البوالص :', v_bill_count) || '</td><td>'
                                         || LABEL_VALUE ('اجمالي الحاويات :', v_cntnr_count)
                                         || '</td></tr></tbody></table>');
            END IF;
            -- G_L_VB_MFST_NBR: break on the BL
            IF v_prev_bl IS NULL OR v_prev_bl <> TO_CHAR (q.BL_SEQ) THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_bl := TO_CHAR (q.BL_SEQ);
                dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                         || LABEL_VALUE ('م/البوليصة:', q.BL_SEQ) || '</td><td>'
                                         || LABEL_VALUE ('الرقم:', q.BL_NBR) || '</td><td>'
                                         || LABEL_VALUE ('ميناء الشحن:', q.L_FP_PORT_ENG_NAME) || '</td></tr><tr><td colspan="2">'
                                         || LABEL_VALUE ('وكيل الشحن:', q.SHAG_AGNT_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('المالك:', q.OWNER_NAME) || '</td></tr></tbody></table>');
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>""" + '</th><th>'.join(SPSS8170_HEADINGS) + r"""</th></tr></thead><tbody>');
            END IF;
            -- G_MFST_NBR: one item
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.ITEM_SEQ)
                                     || HTML_CELL (q.ITEM_GDS_DESC, 'text-align:right;')
                                     || HTML_CELL (q.L_PT_PKG_TYPE_DESC, 'text-align:right;')
                                     || HTML_CELL (q.ACTL_QTY) || HTML_CELL (q.ACTL_WGT)
                                     || HTML_CELL (q.ITEM_MARK, 'text-align:right;')
                                     || HTML_CELL (q.CNTNR_SEQ) || HTML_CELL (q.CNTNR_MRK)
                                     || HTML_CELL (q.CNTNR_TYPE, 'text-align:right;') || '</tr>');
        END LOOP;
        IF v_prev_bl IS NOT NULL THEN
            dbms_lob.append (retVal, '</tbody></table>');
        END IF;
""")

# ----------------------------------------------------------------------------- spss8180 (report screen SPSS8180)
# BLs + items of one manifest delivered to a port (CG$Q); groups CG$G_MAS_G (manifest) -> G_BL_SEQ2 (BL) ->
# CG$G_DET_G (item); margin as SPSS8170.
SPSS8180_HEADINGS = ('مسلسل', 'وصف الصنف', 'نوع التعبئه', 'الكمية', 'الوزن', 'العلامة المميزة/الشاسيه', 'مسلسل الحاوية', 'العلامة المميزة للحاويه', 'نوع الحاوية')
SPSS8180 = dict(
    name='SPSS8180', folder='SPSS8180', file='SPSS8180.xml', date='2026-12-09',
    query='CG$Q (VSSL_MFSTS, VSSL_BLS, VSSL_BL_ITEMS, VSSL_CNTNRS, CNTNR_TYPES, PKG_TYPES, BL_OWNERS, SHIPS, '
          'SHPG_AGNTS x2, SD_PORTS, FORIEGN_PORTS, COUNTRIES x2, CG_REF_CODES x3)',
    title='تقرير بوالص تخص وكيل الشحن / مالك على رحلة',
    caller='page 8180 through SPSS8180.PRINT_SPSS8180_ARD (ardpdf link; plsql/SPSS8180/spss8180_body.sql).',
    params=[('P_CURR_PORT_CD', 'جمرك التسليم (الجمرك المختار أو جمرك المستخدم)'),
            ('P_MFST_NBR', 'رقم المانفيست'),
            ('P_MFST_DT', "تاريخ المانفيست 'YYYY-MM-MI' (الفورم بيبعته 'MI-MM-YYYY')"),
            ('P_MFST_TYPE', 'نوع المانفيست'),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير')],
    notes=['الفلتر زي الـ RDF: رقم المانفيست + التاريخ + النوع + جمرك التسليم VB.DLVRY_PORT_CD (مش جمرك المانفيست؛ '
           'spec D2). التاريخ بيتقارن على اليوم (YYYY-MM-MI) زي عدّ الفورم.',
           'الـ RDF بيكسر المانفيست على أعمدته بس؛ هنا الكسر بيضيف جمرك المانفيست VB.PORT_CD عشان مانفيستين بنفس '
           'الرقم والتاريخ في جمركين ما يتدمجوش (spec D7).',
           'الترتيب: الوكيل الملاحي (ORDER BY SHPG_AGNT_NBR الـ RDF) ثم الجمرك ثم BL_SEQ ثم ITEM_SEQ.',
           'BeforeReport (ALTER SESSION NLS_DATE_FORMAT) مش لازم: التواريخ بتتكتب بـ TO_CHAR صريح.'],
    decls=impr.PORT_NAME_TRIGGER_DECL,
    layout=['Layout of SPSS8180.rdf (right to left):',
            '  margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name (V_PORT_NAME_SEC1), التاريخ /',
            '           المرفقات / الرقم, title P_MODULE_NAME, footer رقم التقرير / تاريخه / page m of n',
            '  CG$G_MAS_G (manifest): رقم المانفيست, السنة, تاريخ المانفيست, اسم الباخرة, جنسية الباخرة, الوكيل الملاحي,',
            '           رقم الرحلة, تاريخ الوصول, تاريخ انتهاء التفريغ',
            '  G_BL_SEQ2 (BL): مسلسل البوليصة, رقم البوليصة, جمرك التسليم, وكيل شحن, بلد الشحن, ميناء الشحن, مالك البوليصة,',
            '           وصف بضائع البوليصة, تصنيف الشحنة, عدد الأصناف, عدد الحاويات, موقع التخزين, حالة النقص أو الزيادة',
            '  CG$G_DET_G (item): ' + ', '.join(SPSS8180_HEADINGS)],
    formulas=impr.PORT_NAME_TRIGGER,
    vars=r"""        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_p_mfst_nbr           VARCHAR2 (100) := TRIM (P_PARAMETER2);
        v_p_mfst_dt            DATE := TO_DATE (P_PARAMETER3, 'YYYY-MM-MI');
        v_p_mfst_type          VARCHAR2 (100) := TRIM (P_PARAMETER4);
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER5;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER6;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_prev_mfst            VARCHAR2 (4000);  -- CG$G_MAS_G اللي فات (break)
        v_prev_bl              VARCHAR2 (4000);  -- G_BL_SEQ2 اللي فات (break)
""",
    init=r"""
        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
""",
    header=impr.standard_header(),
    data=r"""
        -- CG$Q من الـ RDF (أعمدة الـ layout)، نفس الـ FROM / WHERE
        FOR q IN (SELECT VB.PORT_CD PORT_CD2,
                         VB.MFST_NBR MFST_NBR2,
                         VB.MFST_DT MFST_DT2,
                         VM.MFST_YEAR VM_MFST_YEAR,
                         ' '||SHP.VSSL_ARBC_NAME VSSL_ARBC_NAME,
                         ' '||L_CTRY.CRTY_ARBC_NAME L_CTRY_CRTY_ARBC_NAME,
                         ' '||SHAG.AGNT_ARBC_NAME AGNT_ARBC_NAME,
                         VM.VYG_NBR VYG_NBR,
                         VM.ARRVL_DT ARRVL_DT,
                         VM.UNLD_DT UNLD_DT,
                         VB.BL_SEQ BL_SEQ2,
                         VB.BL_NBR BL_NBR,
                         ' '||L_SDP.PORT_NAME L_SDP_PORT_NAME,
                         ' '||L_SHAG.AGNT_ARBC_NAME SHAG_AGNT_ARBC_NAME,
                         ' '||L_CTRY2.CRTY_ARBC_NAME L_CTRY2_CRTY_ARBC_NAME,
                         ' '||L_FP.PORT_ENG_NAME L_FP_PORT_ENG_NAME,
                         ' '||BO.OWNER_NAME OWNER_NAME,
                         ' '||VB.BL_SHPMT_GNRL_DESC BL_SHPMT_GNRL_DESC,
                         ' '||CG.RV_MEANING SHPMT_TYPE_CDM,
                         VB.BL_TOT_ITEMS BL_TOT_ITEMS,
                         VB.BL_CNTNRS_QTY BL_CNTNRS_QTY,
                         ' '||CG1.RV_MEANING STRG_LOC_CD2M,
                         ' '||CG12.RV_MEANING PNLTY_STAM,
                         VBI.ITEM_SEQ ITEM_SEQ,
                         VBI.ITEM_GDS_DESC ITEM_GDS_DESC,
                         L_PT.PKG_TYPE_DESC L_PT_PKG_TYPE_DESC,
                         VBI.ACTL_QTY ACTL_QTY,
                         VBI.ACTL_WGT ACTL_WGT,
                         VBI.ITEM_MARK ITEM_MARK,
                         VBI.CNTNR_SEQ CNTNR_SEQ,
                         VC.CNTNR_MRK CNTNR_MRK,
                         CNTT.CNTNR_TYPE CNTNR_TYPE
                    FROM CG_REF_CODES CG12,
                         CG_REF_CODES CG1,
                         CG_REF_CODES CG,
                         CNTNR_TYPES CNTT,
                         VSSL_CNTNRS VC,
                         PKG_TYPES L_PT,
                         COUNTRIES L_CTRY,
                         SHIPS SHP,
                         SHPG_AGNTS SHAG,
                         VSSL_MFSTS VM,
                         SD_PORTS L_SDP,
                         SHPG_AGNTS L_SHAG,
                         BL_OWNERS BO,
                         COUNTRIES L_CTRY2,
                         FORIEGN_PORTS L_FP,
                         VSSL_BLS VB,
                         VSSL_BL_ITEMS VBI
                   WHERE VB.MFST_NBR = v_p_mfst_nbr AND
                         TO_CHAR (VB.MFST_DT, 'YYYY-MM-MI') = TO_CHAR (v_p_mfst_dt, 'YYYY-MM-MI') AND
                         VB.DLVRY_PORT_CD = v_p_curr_port_cd AND
                         VB.MFST_TYPE = v_p_mfst_type AND
                         VBI.PORT_CD = VB.PORT_CD AND
                         VBI.MFST_TYPE = VB.MFST_TYPE AND
                         VBI.MFST_NBR = VB.MFST_NBR AND
                         VBI.MFST_DT = VB.MFST_DT AND
                         VBI.BL_SEQ = VB.BL_SEQ AND
                         VB.FRGN_PORT_CD = L_FP.PORT_CD AND
                         VB.CTRY_CD = L_FP.CTRY_CD AND
                         VB.FRGN_PORT_TYPE_CD = L_FP.PORT_TYPE_CD AND
                         L_FP.CTRY_CD = L_CTRY2.CTRY_CD AND
                         VB.PORT_CD = BO.PORT_CD (+) AND
                         VB.MFST_TYPE = BO.MFST_TYPE (+) AND
                         VB.MFST_NBR = BO.MFST_NBR (+) AND
                         VB.MFST_DT = BO.MFST_DT (+) AND
                         VB.OWNER_NBR = BO.OWNER_NBR (+) AND
                         VB.SHPG_AGNT_NBR = L_SHAG.SHPG_AGNT_NBR AND
                         VB.DLVRY_PORT_CD = L_SDP.PORT_CD (+) AND
                         VB.PORT_CD = VM.PORT_CD AND
                         VB.MFST_TYPE = VM.MFST_TYPE AND
                         VB.MFST_NBR = VM.MFST_NBR AND
                         VB.MFST_DT = VM.MFST_DT AND
                         VM.SHPG_AGNT_NBR = SHAG.SHPG_AGNT_NBR AND
                         VM.PORT_CD = SHP.PORT_CD AND
                         VM.SHIP_CD = SHP.SHIP_CD AND
                         SHP.NTLY_CTRY_CD = L_CTRY.CTRY_CD AND
                         VBI.PKG_TYPE_CD = L_PT.PKG_TYPE_CD AND
                         VBI.PORT_CD = VC.PORT_CD (+) AND
                         VBI.MFST_TYPE = VC.MFST_TYPE (+) AND
                         VBI.MFST_NBR = VC.MFST_NBR (+) AND
                         VBI.MFST_DT = VC.MFST_DT (+) AND
                         VBI.CNTNR_SEQ = VC.CNTNR_SEQ (+) AND
                         VC.CNTNR_TYPE_CD = CNTT.CNTNR_TYPE_CD (+) AND
                         CG.RV_DOMAIN (+) = 'SHPMT_TYPE' AND CG.RV_LOW_VALUE (+) = VB.SHPMT_TYPE_CD AND
                         CG1.RV_DOMAIN (+) = 'STRG_LOC' AND CG1.RV_LOW_VALUE (+) = VB.STRG_LOC_CD AND
                         CG12.RV_DOMAIN (+) = 'PNLTY_STATUS' AND CG12.RV_LOW_VALUE (+) = VB.PNLTY_STA
                   ORDER BY VM.SHPG_AGNT_NBR, VB.PORT_CD, VB.BL_SEQ, VBI.ITEM_SEQ)
        LOOP
            -- CG$G_MAS_G: break on the manifest
            IF v_prev_mfst IS NULL OR v_prev_mfst <> q.PORT_CD2 || '|' || q.MFST_NBR2 || '|' || TO_CHAR (q.MFST_DT2, 'YYYYMMDDHH24MISS') THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_mfst := q.PORT_CD2 || '|' || q.MFST_NBR2 || '|' || TO_CHAR (q.MFST_DT2, 'YYYYMMDDHH24MISS');
                v_prev_bl := NULL;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:1px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('رقم المانفيست :', q.MFST_NBR2) || '</td><td>'
                                         || LABEL_VALUE ('السنة :', q.VM_MFST_YEAR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ المانفيست :', TO_CHAR (q.MFST_DT2, 'MI-MM-YYYY')) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('اسم الباخرة :', q.VSSL_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('جنسية الباخرة :', q.L_CTRY_CRTY_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('الوكيل الملاحي :', q.AGNT_ARBC_NAME) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('رقم الرحلة :', q.VYG_NBR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ الوصول :', TO_CHAR (q.ARRVL_DT, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ انتهاء التفريغ :', TO_CHAR (q.UNLD_DT, 'MI-MM-YYYY'))
                                         || '</td></tr></tbody></table>');
            END IF;
            -- G_BL_SEQ2: break on the BL
            IF v_prev_bl IS NULL OR v_prev_bl <> TO_CHAR (q.BL_SEQ2) THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_bl := TO_CHAR (q.BL_SEQ2);
                dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                         || LABEL_VALUE ('مسلسل البوليصة :', q.BL_SEQ2) || '</td><td>'
                                         || LABEL_VALUE ('رقم البوليصة :', q.BL_NBR) || '</td><td>'
                                         || LABEL_VALUE ('جمرك التسليم :', q.L_SDP_PORT_NAME) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('وكيل شحن :', q.SHAG_AGNT_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('بلد الشحن :', q.L_CTRY2_CRTY_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('ميناء الشحن :', q.L_FP_PORT_ENG_NAME) || '</td></tr><tr><td colspan="2">'
                                         || LABEL_VALUE ('مالك البوليصة :', q.OWNER_NAME) || '</td><td>'
                                         || LABEL_VALUE ('تصنيف الشحنة :', q.SHPMT_TYPE_CDM) || '</td></tr><tr><td colspan="3">'
                                         || LABEL_VALUE ('وصف بضائع البوليصة :', q.BL_SHPMT_GNRL_DESC) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('عدد الأصناف :', q.BL_TOT_ITEMS) || '</td><td>'
                                         || LABEL_VALUE ('عدد الحاويات :', q.BL_CNTNRS_QTY) || '</td><td>'
                                         || LABEL_VALUE ('موقع التخزين :', q.STRG_LOC_CD2M) || '</td></tr><tr><td colspan="3">'
                                         || LABEL_VALUE ('حالة النقص أو الزيادة :', q.PNLTY_STAM) || '</td></tr></tbody></table>');
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>""" + '</th><th>'.join(SPSS8180_HEADINGS) + r"""</th></tr></thead><tbody>');
            END IF;
            -- CG$G_DET_G: one item
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.ITEM_SEQ)
                                     || HTML_CELL (q.ITEM_GDS_DESC, 'text-align:right;')
                                     || HTML_CELL (q.L_PT_PKG_TYPE_DESC, 'text-align:right;')
                                     || HTML_CELL (q.ACTL_QTY) || HTML_CELL (q.ACTL_WGT)
                                     || HTML_CELL (q.ITEM_MARK, 'text-align:right;')
                                     || HTML_CELL (q.CNTNR_SEQ) || HTML_CELL (q.CNTNR_MRK)
                                     || HTML_CELL (q.CNTNR_TYPE, 'text-align:right;') || '</tr>');
        END LOOP;
        IF v_prev_bl IS NOT NULL THEN
            dbms_lob.append (retVal, '</tbody></table>');
        END IF;
""")

# ----------------------------------------------------------------------------- spss8190 (report screen SPSS8190)
# Manifests of a period (Q_1: VSSL_MFSTS + MFST_FRAMES + MSG_HDRS SEACRR); groups G_PORT_CD1 (manifest, one table row)
# -> G_MFST_DT (MFST_FRAMES per shipping agent, nested table); margin as SPSS8160, Landscape.
SPSS8190_MFST_HEADINGS = ('مسلسل', 'رقم الطريق', 'التاريخ', 'اسم البـاخرة', 'رقم الرحلة', 'تاريخ الوصول', 'تاريخ التفريع',
                          'نوع المنافيست', 'حالة المنافيست', 'الوكيل الملاحي', 'رسالة المطابقة')
SPSS8190_AGENT_HEADINGS = ('رمز وكيل شحن', 'اسم وكيل الشحن', 'اجمالي عدد بوالص', 'بوالص - زيادة', 'بوالص - نقص',
                           'بوالص مسجلة', 'إجمالي عدد الحاويات', 'حاويات مسجلة')
SPSS8190 = dict(
    name='SPSS8190', folder='SPSS8190', file='SPSS8190.xml', date='2026-12-09',
    query='Q_1 (VSSL_MFSTS, MFST_FRAMES, SHIPS, SHPG_AGNTS x2, MSG_HDRS (+) SEACRR) + MFST_STATUS / MFST_TYPE_MEAN / '
          'CF_ACTL_BLS / CF_ACTL_CNTNRS / CF_TITLE / G_START_DT / G_END_DATE',
    title='تقرير المانفيستات المسجلة',
    caller='page 8190 through SPSS8190.PRINT_SPSS8190_ARD (ardpdf link; plsql/SPSS8190/spss8190_body.sql).',
    params=[('P_CURR_PORT_CD', 'جمرك المستخدم أو الجمرك المختار (اسم الجمرك في الهيدر بس)'),
            ('START_DT', "الفترة من 'YYYY-MM-MI' (الفورم بيبعته 'MI-MM-YYYY')"),
            ('END_DT', "الفترة إلى 'YYYY-MM-MI'"),
            ('P_MFST_TYPE', 'نوع المانفيست (فاضي = كل الأنواع)'),
            ('P_REPORT_NO', 'رقم التقرير')],
    notes=['الفلتر زي الـ RDF بالحرف: الفترة (BETWEEN) + النوع NVL؛ مفيش فلتر على الجمرك (الـ RDF مالوش، P_CURR_PORT_CD '
           'للهيدر بس - spec D3). التاريخ بيتقارن على اليوم (YYYY-MM-MI) زي باقي تقارير SPSS81xx.',
           'العنوان ثابت زي الـ RDF (B_31 «تقرير المانفيستات المسجلة») وتحته CF_TITLE [نوع المانفيست]؛ P_MODULE_NAME مش '
           'بيتطبع في الـ RDF فمش معامل هنا.',
           'MSG_HDRS (+) بنوع SEACRR: مانفيست ليه أكتر من رسالة بيتكرر مرة لكل رسالة زي الـ RDF (MSG_ID في جروب المانفيست - spec D7).',
           'MFST_STATUS / MFST_TYPE_MEAN بـ scalar subquery: كود مش موجود في CG_REF_CODES = خانة فاضية بدل خطأ الـ formula (SELECT INTO).',
           'مسلسل = CUONTER (count على مستوى التقرير = رقم المانفيست في الترتيب).',
           'BeforeReport (ALTER SESSION NLS_DATE_FORMAT) مش لازم: التواريخ بتتكتب بـ TO_CHAR صريح.'],
    decls=impr.PORT_NAME_TRIGGER_DECL,
    layout=['Layout of SPSS8190.rdf (Landscape, right to left):',
            '  margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name (V_PORT_NAME_SEC1), التاريخ /',
            '           المرفقات / الرقم, title B_31 + CF_TITLE, خلال الفترة من تاريخ / الموافق / إلى تاريخ / الموافق,',
            '           footer رقم التقرير / تاريخه هـ / م + page',
            '  G_PORT_CD1 (manifest): ' + ', '.join(SPSS8190_MFST_HEADINGS),
            '  G_MFST_DT (agent): ' + ', '.join(SPSS8190_AGENT_HEADINGS)],
    formulas=impr.PORT_NAME_TRIGGER,
    vars=r"""        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_start_dt             DATE := TO_DATE (P_PARAMETER2, 'YYYY-MM-MI');
        v_end_dt               DATE := TO_DATE (P_PARAMETER3, 'YYYY-MM-MI');
        v_p_mfst_type          VARCHAR2 (100) := P_PARAMETER4;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER5;
        v_p_module_name        VARCHAR2 (4000) := 'تقرير المانفيستات المسجلة';   -- B_31 (عنوان ثابت في الـ RDF)
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_cf_title             VARCHAR2 (200);   -- CF_TITLE
        v_counter              NUMBER := 0;      -- CUONTER
        v_prev_mfst            VARCHAR2 (4000);  -- G_PORT_CD1 اللي فات (break)
""",
    init=r"""
        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        -- CF_TITLE
        IF v_p_mfst_type IS NOT NULL THEN
            SELECT '[' || MAX (RV_MEANING) || ']' INTO v_cf_title FROM CG_REF_CODES
             WHERE RV_DOMAIN = 'MFST_TYPES' AND RV_LOW_VALUE = v_p_mfst_type;
        ELSE
            v_cf_title := '[جميع أنواع المانفيست]';
        END IF;
""",
    header=impr.standard_header(subtitle='v_cf_title'),
    data=r"""
        -- خلال الفترة: هجري + الموافق ميلادي (G_START_DT / G_END_DATE = HIJDATE.TO_GREG)
        dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                 || LABEL_VALUE ('خلال الفترة من تاريخ:', TO_CHAR (v_start_dt, 'MI-MM-YYYY')) || '</td><td>'
                                 || LABEL_VALUE ('الموافق/', TO_CHAR (HIJDATE_DB.TO_GREG (v_start_dt), 'DD-MM-YYYY')) || '</td><td>'
                                 || LABEL_VALUE ('إلى تاريخ:', TO_CHAR (v_end_dt, 'MI-MM-YYYY')) || '</td><td>'
                                 || LABEL_VALUE ('الموافق/', TO_CHAR (HIJDATE_DB.TO_GREG (v_end_dt), 'DD-MM-YYYY'))
                                 || '</td></tr></tbody></table>');
        dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>""" + '</th><th>'.join(SPSS8190_MFST_HEADINGS) + r"""</th></tr></thead><tbody>');
        -- Q_1 من الـ RDF (أعمدة الـ layout)، نفس الـ FROM / WHERE؛ الـ formulas scalar subqueries
        FOR q IN (SELECT VM.PORT_CD PORT_CD1,
                         VM.MFST_NBR MFST_NBR1,
                         VM.MFST_DT MFST_DT1,
                         VM.MFST_TYPE MFST_TYPE1,
                         '  ' || SHP.VSSL_ARBC_NAME VSSL_ARBC_NAME,
                         VM.VYG_NBR VYG_NBR,
                         VM.ARRVL_DT ARRVL_DT,
                         VM.UNLD_DT UNLD_DT,
                         '  ' || SHAG.AGNT_ARBC_NAME AGNT_ARBC_NAME,
                         (SELECT MAX (CG.RV_MEANING) FROM CG_REF_CODES CG
                           WHERE CG.RV_DOMAIN = 'MFST_STATUS' AND CG.RV_LOW_VALUE = TO_CHAR (VM.MFST_STG_CD)) MFST_STATUS,
                         (SELECT MAX (CG.RV_MEANING) FROM CG_REF_CODES CG
                           WHERE CG.RV_DOMAIN = 'MFST_TYPES' AND CG.RV_LOW_VALUE = TO_CHAR (MF.MFST_TYPE)) MFST_TYPE_MEAN,
                         MSG_HDRS.MSG_ID MSG_ID,
                         L_SHAG.SHPG_AGNT_NBR L_SHAG_SHPG_AGNT_NBR,
                         L_SHAG.AGNT_ARBC_NAME L_SHAG_AGNT_ARBC_NAME,
                         MF.AGNT_TOT_BLS AGNT_TOT_BLS,
                         MF.EXCESS_BLS EXCESS_BLS,
                         MF.SHORTAGE_BLS SHORTAGE_BLS,
                         MF.AGNT_TOT_CNTNRS AGNT_TOT_CNTNRS,
                         (SELECT COUNT (VB.BL_SEQ) FROM VSSL_BLS VB
                           WHERE VB.MFST_NBR = MF.MFST_NBR AND VB.MFST_TYPE = MF.MFST_TYPE AND VB.MFST_DT = VM.MFST_DT
                             AND VB.PORT_CD = MF.PORT_CD AND VB.SHPG_AGNT_NBR = L_SHAG.SHPG_AGNT_NBR) CF_ACTL_BLS,
                         (SELECT COUNT (VC.CNTNR_SEQ) FROM VSSL_CNTNRS VC
                           WHERE VC.MFST_NBR = MF.MFST_NBR AND VC.MFST_TYPE = MF.MFST_TYPE AND VC.MFST_DT = VM.MFST_DT
                             AND VC.PORT_CD = MF.PORT_CD AND VC.SHPG_AGNT_NBR = L_SHAG.SHPG_AGNT_NBR) CF_ACTL_CNTNRS
                    FROM SHIPS SHP,
                         SHPG_AGNTS SHAG,
                         VSSL_MFSTS VM,
                         SHPG_AGNTS L_SHAG,
                         MFST_FRAMES MF,
                         MSG_HDRS
                   WHERE VM.SHPG_AGNT_NBR = SHAG.SHPG_AGNT_NBR AND
                         VM.PORT_CD = SHP.PORT_CD AND
                         VM.SHIP_CD = SHP.SHIP_CD AND
                         VM.PORT_CD = MF.PORT_CD AND
                         VM.MFST_TYPE = MF.MFST_TYPE AND
                         VM.MFST_NBR = MF.MFST_NBR AND
                         VM.MFST_DT = MF.MFST_DT AND
                         MSG_HDRS.PORT_CD (+) = VM.PORT_CD AND
                         MSG_HDRS.MFST_TYPE (+) = VM.MFST_TYPE AND
                         MSG_HDRS.MFST_NBR (+) = VM.MFST_NBR AND
                         MSG_HDRS.MFST_DT (+) = VM.MFST_DT AND
                         MSG_HDRS.MSG_TYPE (+) = 'SEACRR' AND
                         MF.SHPG_AGNT_NBR = L_SHAG.SHPG_AGNT_NBR AND
                         TO_CHAR (VM.MFST_DT, 'YYYY-MM-MI') BETWEEN TO_CHAR (v_start_dt, 'YYYY-MM-MI')
                                                                AND TO_CHAR (v_end_dt, 'YYYY-MM-MI') AND
                         VM.MFST_TYPE = NVL (v_p_mfst_type, VM.MFST_TYPE)
                   ORDER BY VM.MFST_DT, VM.MFST_NBR, VM.PORT_CD, VM.MFST_TYPE, MSG_HDRS.MSG_ID, MF.SHPG_AGNT_NBR)
        LOOP
            -- G_PORT_CD1: break on the manifest (+ its SEACRR message)
            IF v_prev_mfst IS NULL OR v_prev_mfst <> q.PORT_CD1 || '|' || q.MFST_TYPE1 || '|' || q.MFST_NBR1 || '|'
                                                     || TO_CHAR (q.MFST_DT1, 'YYYYMMDDHH24MISS') || '|' || q.MSG_ID THEN
                IF v_prev_mfst IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table></td></tr>');
                END IF;
                v_prev_mfst := q.PORT_CD1 || '|' || q.MFST_TYPE1 || '|' || q.MFST_NBR1 || '|'
                               || TO_CHAR (q.MFST_DT1, 'YYYYMMDDHH24MISS') || '|' || q.MSG_ID;
                v_counter := v_counter + 1;
                dbms_lob.append (retVal, '<tr style="font-weight:bold;">' || HTML_CELL (v_counter) || HTML_CELL (q.MFST_NBR1)
                                         || HTML_CELL (TO_CHAR (q.MFST_DT1, 'MI-MM-YYYY'))
                                         || HTML_CELL (q.VSSL_ARBC_NAME, 'text-align:right;') || HTML_CELL (q.VYG_NBR)
                                         || HTML_CELL (TO_CHAR (q.ARRVL_DT, 'MI-MM-YYYY'))
                                         || HTML_CELL (TO_CHAR (q.UNLD_DT, 'MI-MM-YYYY'))
                                         || HTML_CELL (q.MFST_TYPE_MEAN) || HTML_CELL (q.MFST_STATUS)
                                         || HTML_CELL (q.AGNT_ARBC_NAME, 'text-align:right;') || HTML_CELL (q.MSG_ID) || '</tr>');
                dbms_lob.append (retVal, '<tr><td colspan="11"><table class="data" dir="rtl"><thead><tr><th>""" + '</th><th>'.join(SPSS8190_AGENT_HEADINGS) + r"""</th></tr></thead><tbody>');
            END IF;
            -- G_MFST_DT: one shipping agent of the manifest (MFST_FRAMES)
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.L_SHAG_SHPG_AGNT_NBR)
                                     || HTML_CELL (q.L_SHAG_AGNT_ARBC_NAME, 'text-align:right;')
                                     || HTML_CELL (q.AGNT_TOT_BLS) || HTML_CELL (q.EXCESS_BLS) || HTML_CELL (q.SHORTAGE_BLS)
                                     || HTML_CELL (q.CF_ACTL_BLS) || HTML_CELL (q.AGNT_TOT_CNTNRS)
                                     || HTML_CELL (q.CF_ACTL_CNTNRS) || '</tr>');
        END LOOP;
        IF v_prev_mfst IS NOT NULL THEN
            dbms_lob.append (retVal, '</tbody></table></td></tr>');
        END IF;
        dbms_lob.append (retVal, '</tbody></table>');
""")

# ----------------------------------------------------------------------------- spss8191 (report screen SPSS8191)
# One manifest (type 1) -> BL (G_OWNER_NBR) -> item rows with container, delivery order, declaration (CG$G_DET_G).
SPSS8191_ITEM_HEADINGS = ('م', 'وصف الصنف', 'م.الحاوية', 'علامة الحاوية', 'نوع الحاوية', 'اذن التسليم', 'تاريخ الأذن',
                          'رقم البيان', 'تاريخ البيان', 'رخصة المخلص', 'حالة البيان', 'موقع التخزين', 'العلامة /الشاسيه')
SPSS8191 = dict(
    name='SPSS8191', folder='SPSS8191', file='SPSS8191.xml', date='2026-12-09',
    query='CG$Q_DLVRD_ITEMS (VSSL_MFSTS, VSSL_BLS, VSSL_BL_ITEMS, VSSL_CNTNRS, CNTNR_TYPES, BL_OWNERS, SHIPS, SHPG_AGNTS, '
          'FORIEGN_PORTS, COUNTRIES, CG_REF_CODES x3, SEA_DLVY_ITEMS, SEA_DLVY_ORDERS, DECLARATIONS, DCLTN_STATUS)',
    title='تقرير بوالص المانفيست وأذونات التسليم والبيانات',
    caller='page 8191 through SPSS8191.PRINT_SPSS8191_ARD (ardpdf link; plsql/SPSS8191/spss8191_body.sql).',
    params=[('P_CURR_PORT_CD', 'جمرك المانفيست (NVL(P_PORT_CD, P_CURR_PORT_CD) في الشاشة)'),
            ('P_MFST_NBR', 'رقم المانفيست'),
            ('P_MFST_DT', "تاريخ المانفيست 'YYYY-MM-MI' (الفورم بيبعته 'MI-MM-YYYY')"),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير')],
    notes=['الفلتر زي الـ RDF: الجمرك + الرقم + تاريخ المانفيست (باليوم YYYY-MM-MI زي باقي SPSS81xx) + VB.MFST_TYPE = 1 ثابت '
           '(spec D4). P_STA_CD / P_STA_CD1 / P_ADD_WHERE / P_COUNT_NUM / P_UNLD_DT موجودين في الـ RDF ومش مستخدمين في '
           'الاستعلام (spec D6).',
           'الربط زي الـ RDF: أذن التسليم والبيان وحالته والحاوية والمالك outer؛ الوكيل الملاحي والباخرة وميناء / بلد الشحن '
           'ومرحلة البوليصة inner.',
           'كسر البوليصة على BL_SEQ بس (الـ RDF بيحط ITEM_GDS_DESC في جروب البوليصة؛ هنا الوصف في سطر الصنف - spec D9)؛ '
           'الترتيب BL_SEQ ثم ITEM_SEQ ثم أذن التسليم (الـ RDF من غير ORDER BY).',
           'CF_CG$G_DET_G كله comment (بيرجع NULL)؛ V_TIT مش معروض في الـ layout؛ BeforeReport (NLS_DATE_FORMAT) مش لازم.'],
    decls=impr.PORT_NAME_TRIGGER_DECL,
    layout=['Layout of SPSS8191.rdf (right to left):',
            '  margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name (V_PORT_NAME_SEC1), التاريخ /',
            '           المرفقات / الرقم, title P_MODULE_NAME, footer رقم التقرير / تاريخه هـ / م + page',
            '  R_CG$G_MAS_G1 (manifest): رقم المانفيست, السنة, تاريخ المانفيست, الباخرة, رقم الرحلة, الوكيل الملاحي,',
            '           تاريخ الوصول, تاريخ التفريغ',
            '  R_1 (G_OWNER_NBR, per BL): مسلسل بوليصة, الرقم الأصلي, المالك, تصنيف الشحنة, بلد الشحن, ميناء الشحن,',
            '           عدد الأصناف, عدد الحاويات, وزن البوليصة, مرحلة البوليصة',
            '  R_CG$G_DET_G1 (item): ' + ', '.join(SPSS8191_ITEM_HEADINGS)],
    formulas=impr.PORT_NAME_TRIGGER,
    vars=r"""        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_p_mfst_nbr           VARCHAR2 (100) := TRIM (P_PARAMETER2);
        v_p_mfst_dt            DATE := TO_DATE (P_PARAMETER3, 'YYYY-MM-MI');
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER4;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER5;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_prev_mfst            VARCHAR2 (4000);  -- CG$G_MAS_G اللي فات (break)
        v_prev_bl              VARCHAR2 (4000);  -- G_OWNER_NBR اللي فات (break)
""",
    init="\n        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);\n",
    header=impr.standard_header(),
    data=r"""
        -- CG$Q_DLVRD_ITEMS من الـ RDF (أعمدة الـ layout)، نفس الـ FROM / WHERE
        FOR q IN (SELECT VB.MFST_NBR MFST_NBR22,
                         VM.MFST_YEAR VM_MFST_YEAR,
                         VB.MFST_DT MFST_DT22,
                         ' '||L_SHP.VSSL_ARBC_NAME L_SHP_VSSL_ARBC_NAME,
                         ' '||L_SHAG.AGNT_ARBC_NAME L_SHAG_AGNT_ARBC_NAME,
                         VM.VYG_NBR VYG_NBR,
                         VM.ARRVL_DT ARRVL_DT,
                         VM.UNLD_DT VM_UNLD_DT,
                         VB.BL_SEQ BL_SEQ22,
                         VB.BL_NBR BL_NBR,
                         ' '||BO.OWNER_NAME OWNER_NAME,
                         VB.BL_TOT_ITEMS BL_TOT_ITEMS,
                         VB.BL_CNTNRS_QTY BL_CNTNRS_QTY,
                         VB.BL_TOT_KG_WGT BL_TOT_KG_WGT,
                         ' '||CG1.RV_MEANING SHPMT_TYPE_CDM,
                         ' '||L_CTRY.CRTY_ARBC_NAME L_CTRY_CRTY_ARBC_NAME,
                         ' '||L_FP.PORT_ENG_NAME L_FP_PORT_ENG_NAME,
                         ' '||CG12.RV_MEANING BL_STG_CDM,
                         VBI.ITEM_SEQ ITEM_SEQ2,
                         ' '||VBI.ITEM_GDS_DESC ITEM_GDS_DESC,
                         VBI.CNTNR_SEQ CNTNR_SEQ2,
                         VC.CNTNR_MRK CNTNR_MRK,
                         ' '||L_CNTT.CNTNR_TYPE L_CNTT_CNTNR_TYPE,
                         ' '||CG.RV_MEANING STRG_LOC_CDM,
                         ' '||VBI.ITEM_MARK ITEM_MARK,
                         SDI.DO_NBR DO_NBR,
                         SDI.DO_ISS_DT DO_ISS_DT,
                         DCL.LIC_NBR LIC_NBR,
                         ' '||DCS.DCLTN_STA_DESC DCLTN_STA_DESC,
                         DCL.DCLTN_DT DCLTN_DT,
                         DCL.DCLTN_NBR DCLTN_NBR
                    FROM CG_REF_CODES CG12,
                         CG_REF_CODES CG1,
                         CG_REF_CODES CG,
                         COUNTRIES L_CTRY,
                         FORIEGN_PORTS L_FP,
                         BL_OWNERS BO,
                         SHIPS L_SHP,
                         SHPG_AGNTS L_SHAG,
                         VSSL_MFSTS VM,
                         VSSL_BLS VB,
                         CNTNR_TYPES L_CNTT,
                         VSSL_CNTNRS VC,
                         VSSL_BL_ITEMS VBI,
                         DECLARATIONS DCL,
                         DCLTN_STATUS DCS,
                         SEA_DLVY_ITEMS SDI,
                         SEA_DLVY_ORDERS SDO
                   WHERE VBI.PORT_CD = SDI.PORT_CD (+) AND
                         VBI.MFST_TYPE = SDI.MFST_TYPE (+) AND
                         VBI.MFST_NBR = SDI.MFST_NBR (+) AND
                         VBI.MFST_DT = SDI.MFST_DT (+) AND
                         VBI.BL_SEQ = SDI.BL_SEQ (+) AND
                         VBI.ITEM_SEQ = SDI.ITEM_SEQ (+) AND
                         SDI.PORT_CD = SDO.PORT_CD (+) AND
                         SDI.SHPG_AGNT_NBR = SDO.SHPG_AGNT_NBR (+) AND
                         SDI.DO_NBR = SDO.DO_NBR (+) AND
                         SDI.DO_ISS_DT = SDO.DO_ISS_DT (+) AND
                         SDO.PORT_CD = DCL.PORT_CD (+) AND
                         SDO.DCLTN_ISN = DCL.DCLTN_ISN (+) AND
                         DCL.DCLTN_TYPE_CD = DCS.DCLTN_TYPE_CD (+) AND
                         DCL.DCLTN_STA_CD = DCS.DCLTN_STA_CD (+) AND
                         VB.PORT_CD = v_p_curr_port_cd AND
                         VB.MFST_NBR = v_p_mfst_nbr AND
                         TO_CHAR (VB.MFST_DT, 'YYYY-MM-MI') = TO_CHAR (v_p_mfst_dt, 'YYYY-MM-MI') AND
                         VB.MFST_TYPE = 1 AND
                         VB.PORT_CD = VBI.PORT_CD AND
                         VB.MFST_TYPE = VBI.MFST_TYPE AND
                         VB.MFST_NBR = VBI.MFST_NBR AND
                         VB.MFST_DT = VBI.MFST_DT AND
                         VB.BL_SEQ = VBI.BL_SEQ AND
                         VB.PORT_CD = VM.PORT_CD AND
                         VB.MFST_TYPE = VM.MFST_TYPE AND
                         VB.MFST_NBR = VM.MFST_NBR AND
                         VB.MFST_DT = VM.MFST_DT AND
                         VB.PORT_CD = BO.PORT_CD (+) AND
                         VB.MFST_TYPE = BO.MFST_TYPE (+) AND
                         VB.MFST_NBR = BO.MFST_NBR (+) AND
                         VB.MFST_DT = BO.MFST_DT (+) AND
                         VB.OWNER_NBR = BO.OWNER_NBR (+) AND
                         VB.CTRY_CD = L_FP.CTRY_CD AND
                         VB.FRGN_PORT_CD = L_FP.PORT_CD AND
                         VB.FRGN_PORT_TYPE_CD = L_FP.PORT_TYPE_CD AND
                         VBI.PORT_CD = VC.PORT_CD (+) AND
                         VBI.MFST_TYPE = VC.MFST_TYPE (+) AND
                         VBI.MFST_NBR = VC.MFST_NBR (+) AND
                         VBI.MFST_DT = VC.MFST_DT (+) AND
                         VBI.CNTNR_SEQ = VC.CNTNR_SEQ (+) AND
                         VC.CNTNR_TYPE_CD = L_CNTT.CNTNR_TYPE_CD (+) AND
                         VM.SHPG_AGNT_NBR = L_SHAG.SHPG_AGNT_NBR AND
                         VM.PORT_CD = L_SHP.PORT_CD AND
                         VM.SHIP_CD = L_SHP.SHIP_CD AND
                         L_FP.CTRY_CD = L_CTRY.CTRY_CD AND
                         CG.RV_DOMAIN (+) = 'STRG_LOC' AND CG.RV_LOW_VALUE (+) = VBI.STRG_LOC_CD AND
                         CG1.RV_DOMAIN (+) = 'SHPMT_TYPE' AND CG1.RV_LOW_VALUE (+) = VB.SHPMT_TYPE_CD AND
                         CG12.RV_DOMAIN = 'BL_STAGES' AND CG12.RV_LOW_VALUE = VB.BL_STG_CD
                   ORDER BY MFST_NBR22, MFST_DT22, BL_SEQ22, ITEM_SEQ2, DO_NBR)
        LOOP
            -- R_CG$G_MAS_G1: break on the manifest
            IF v_prev_mfst IS NULL OR v_prev_mfst <> q.MFST_NBR22 || '|' || TO_CHAR (q.MFST_DT22, 'YYYY-MM-MI') THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_mfst := q.MFST_NBR22 || '|' || TO_CHAR (q.MFST_DT22, 'YYYY-MM-MI');
                v_prev_bl := NULL;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:1px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('رقم المانفيست :', q.MFST_NBR22) || '</td><td>'
                                         || LABEL_VALUE ('السنة :', q.VM_MFST_YEAR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ المانفيست :', TO_CHAR (q.MFST_DT22, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('رقم الرحلة :', q.VYG_NBR) || '</td></tr><tr><td colspan="2">'
                                         || LABEL_VALUE ('الباخرة :', q.L_SHP_VSSL_ARBC_NAME) || '</td><td colspan="2">'
                                         || LABEL_VALUE ('الوكيل الملاحي :', q.L_SHAG_AGNT_ARBC_NAME) || '</td></tr><tr><td colspan="2">'
                                         || LABEL_VALUE ('تاريخ الوصول :', TO_CHAR (q.ARRVL_DT, 'MI-MM-YYYY')) || '</td><td colspan="2">'
                                         || LABEL_VALUE ('تاريخ التفريغ :', TO_CHAR (q.VM_UNLD_DT, 'MI-MM-YYYY'))
                                         || '</td></tr></tbody></table>');
            END IF;
            -- R_1 (G_OWNER_NBR): break on the BL (spec D9)
            IF v_prev_bl IS NULL OR v_prev_bl <> TO_CHAR (q.BL_SEQ22) THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_bl := TO_CHAR (q.BL_SEQ22);
                dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                         || LABEL_VALUE ('مسلسل بوليصة :', q.BL_SEQ22) || '</td><td>'
                                         || LABEL_VALUE ('الرقم الأصلي :', q.BL_NBR) || '</td><td colspan="2">'
                                         || LABEL_VALUE ('المالك :', q.OWNER_NAME) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('تصنيف الشحنة :', q.SHPMT_TYPE_CDM) || '</td><td>'
                                         || LABEL_VALUE ('بلد الشحن :', q.L_CTRY_CRTY_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('ميناء الشحن :', q.L_FP_PORT_ENG_NAME) || '</td><td>'
                                         || LABEL_VALUE ('مرحلة البوليصة :', q.BL_STG_CDM) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('عدد الأصناف :', q.BL_TOT_ITEMS) || '</td><td>'
                                         || LABEL_VALUE ('عدد الحاويات :', q.BL_CNTNRS_QTY) || '</td><td colspan="2">'
                                         || LABEL_VALUE ('وزن البوليصة :', q.BL_TOT_KG_WGT) || '</td></tr></tbody></table>');
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>""" + '</th><th>'.join(SPSS8191_ITEM_HEADINGS) + r"""</th></tr></thead><tbody>');
            END IF;
            -- R_CG$G_DET_G1: one item row
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.ITEM_SEQ2) || HTML_CELL (q.ITEM_GDS_DESC, 'text-align:right;')
                                     || HTML_CELL (q.CNTNR_SEQ2) || HTML_CELL (q.CNTNR_MRK)
                                     || HTML_CELL (q.L_CNTT_CNTNR_TYPE, 'text-align:right;') || HTML_CELL (q.DO_NBR)
                                     || HTML_CELL (TO_CHAR (q.DO_ISS_DT, 'MI-MM-YYYY')) || HTML_CELL (q.DCLTN_NBR)
                                     || HTML_CELL (TO_CHAR (q.DCLTN_DT, 'MI-MM-YYYY')) || HTML_CELL (q.LIC_NBR)
                                     || HTML_CELL (q.DCLTN_STA_DESC, 'text-align:right;')
                                     || HTML_CELL (q.STRG_LOC_CDM, 'text-align:right;')
                                     || HTML_CELL (q.ITEM_MARK, 'text-align:right;') || '</tr>');
        END LOOP;
        IF v_prev_bl IS NOT NULL THEN
            dbms_lob.append (retVal, '</tbody></table>');
        END IF;
""")

# ----------------------------------------------------------------------------- spss8192 (report screen SPSS8192)
# Excess BLs of a period or one manifest (type 1, MFST_FRAMES.EXCESS_BLS > 0): G_SHPG_AGNT_NBR (agent) -> G_MFST_TYPE2
# (manifest) + CS_1 / CS_2 per agent; margin as SPSS8160.
SPSS8192_HEADINGS = ('رقم المانفيست', 'تاريخ المانفيست', 'رقم الرحلة', 'السفينـة', 'تاريخ الوصول', 'عدد البوالص الزيادة',
                     'البوالص العادية')
SPSS8192 = dict(
    name='SPSS8192', folder='SPSS8192', file='SPSS8192.xml', date='2026-12-09',
    query='Q_1 (MFST_FRAMES, VSSL_MFSTS, SHIPS, SHPG_AGNTS) + CF_EXCESS_MFST / CS_1 / CS_2 / CF_date / CF_title_shp_ag',
    title='تقرير البوالص الزيادة خلال فترة',
    caller='page 8192 through SPSS8192.PRINT_SPSS8192_ARD (ardpdf link; plsql/SPSS8192/spss8192_body.sql).',
    params=[('P_CURR_PORT_CD', 'الجمرك المختار أو جمرك المستخدم'),
            ('START_DT', "الفترة من 'YYYY-MM-MI' (الفورم بيبعته 'MI-MM-RRRR')"),
            ('END_DT', "الفترة إلى 'YYYY-MM-MI'"),
            ('P_MFST_NBR', 'رقم المانفيست (لو الفترة فاضية)'),
            ('P_MFST_DT', "تاريخ المانفيست 'YYYY-MM-MI'"),
            ('P_SHIP_AGENT_NBR', 'وكيل الشحن (فاضي = كل الوكلاء)'),
            ('P_SHMNT_AGNT_NAME', 'اسم وكيل الشحن (CF_title_shp_ag)'),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير')],
    notes=['الفلتر زي الـ RDF بالحرف: الفترة (START_DT و END_DT) أو مانفيست واحد (START_DT فاضي)، نوع المانفيست ثابت 1، '
           'MFST_NBR > 0 في الفترة، EXCESS_BLS > 0، الوكيل NVL. التواريخ بتتقارن على اليوم (YYYY-MM-MI) زي باقي تقارير '
           'SPSS81xx (الـ RDF بيقرا الماسك MI-MM-RRRR).',
           'P_MFST_TYPE اللي الفورم بيبعته (1) مش معامل: الـ RDF بيكتب MFST_TYPE = 1 ثابت.',
           'الترتيب: الوكيل (جروب G_SHPG_AGNT_NBR) ثم VM.MFST_DT, VM.MFST_NBR زي ORDER BY الـ RDF.',
           'CS_1 = عدد المانفيستات اللي فيها زيادة (CF_EXCESS_MFST) و CS_2 = مجموع EXCESS_BLS لكل وكيل؛ R_1 / M_1 '
           '(CS_2 = 0) و R_2 (EXCESS_BLS = 0) مش بيحصلوا لأن الـ WHERE فيه EXCESS_BLS > 0.',
           'BeforeReport (ALTER SESSION NLS_DATE_FORMAT) مش لازم: التواريخ بتتكتب بـ TO_CHAR صريح.'],
    decls=impr.PORT_NAME_TRIGGER_DECL,
    layout=['Layout of SPSS8192.rdf (right to left):',
            '  margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name (V_PORT_NAME_SEC1), التاريخ /',
            '           الموافق / الرقم, title P_MODULE_NAME + CF_date + CF_title_shp_ag, footer رقم التقرير / تاريخه + page',
            '  G_SHPG_AGNT_NBR (agent): وكيل الشحن: SHPG_AGNT_NBR + L_SHAG_AGNT_ARBC_NAME',
            '  G_MFST_TYPE2 (manifest): ' + ', '.join(SPSS8192_HEADINGS),
            '  agent footer: عدد المانفيستات الزيادة (CS_1), اجمالى البوالص الزيادة (CS_2)'],
    formulas=impr.PORT_NAME_TRIGGER,
    vars=r"""        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_start_dt             DATE := TO_DATE (P_PARAMETER2, 'YYYY-MM-MI');
        v_end_dt               DATE := TO_DATE (P_PARAMETER3, 'YYYY-MM-MI');
        v_p_mfst_nbr           VARCHAR2 (100) := TRIM (P_PARAMETER4);
        v_p_mfst_dt            DATE := TO_DATE (P_PARAMETER5, 'YYYY-MM-MI');
        v_p_ship_agent_nbr     VARCHAR2 (100) := TRIM (P_PARAMETER6);
        v_p_shmnt_agnt_name    VARCHAR2 (4000) := P_PARAMETER7;
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER8;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER9;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_cf_date              VARCHAR2 (300);   -- CF_date
        v_cf_title             VARCHAR2 (400);   -- CF_title_shp_ag
        v_prev_agent           NUMBER;           -- G_SHPG_AGNT_NBR اللي فات (break)
        v_cs_1                 NUMBER := 0;      -- CS_1 (sum CF_EXCESS_MFST)
        v_cs_2                 NUMBER := 0;      -- CS_2 (sum EXCESS_BLS)
""",
    init=r"""
        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        -- CF_date
        IF v_start_dt IS NOT NULL AND v_end_dt IS NOT NULL THEN
            v_cf_date := 'مــــن تاريخ : ' || TO_CHAR (v_start_dt, 'MI-MM-YYYY') || ' إلـــى تاريخ : '
                         || TO_CHAR (v_end_dt, 'MI-MM-YYYY');
        END IF;
        -- CF_title_shp_ag
        IF v_p_shmnt_agnt_name IS NOT NULL THEN
            v_cf_title := 'لوكيل الشحن: ' || v_p_shmnt_agnt_name;
        END IF;
""",
    header=impr.standard_header(subtitle="TRIM (v_cf_date || '   ' || v_cf_title)"),
    data=r"""
        -- Q_1 من الـ RDF (أعمدة الـ layout)، نفس الـ FROM / WHERE
        FOR q IN (SELECT MF.SHPG_AGNT_NBR SHPG_AGNT_NBR,
                         L_SHAG.AGNT_ARBC_NAME L_SHAG_AGNT_ARBC_NAME,
                         MF.MFST_NBR MFST_NBR2,
                         MF.MFST_DT MFST_DT2,
                         VM.VYG_NBR VYG_NBR,
                         ' ' || L_SHP.VSSL_ARBC_NAME L_SHP_VSSL_ARBC_NAME,
                         VM.ARRVL_DT ARRVL_DT,
                         MF.EXCESS_BLS EXCESS_BLS,
                         MF.AGNT_TOT_BLS AGNT_TOT_BLS
                    FROM SHIPS L_SHP,
                         VSSL_MFSTS VM,
                         SHPG_AGNTS L_SHAG,
                         MFST_FRAMES MF
                   WHERE (   (    v_start_dt IS NOT NULL AND v_end_dt IS NOT NULL
                              AND MF.PORT_CD = v_p_curr_port_cd AND MF.MFST_TYPE = 1 AND MF.MFST_NBR > 0
                              AND TO_CHAR (MF.MFST_DT, 'YYYY-MM-MI') BETWEEN TO_CHAR (v_start_dt, 'YYYY-MM-MI')
                                                                         AND TO_CHAR (v_end_dt, 'YYYY-MM-MI'))
                          OR (    v_start_dt IS NULL
                              AND MF.PORT_CD = v_p_curr_port_cd AND MF.MFST_TYPE = 1 AND MF.MFST_NBR = v_p_mfst_nbr
                              AND TO_CHAR (MF.MFST_DT, 'YYYY-MM-MI') = TO_CHAR (v_p_mfst_dt, 'YYYY-MM-MI'))) AND
                         MF.SHPG_AGNT_NBR = L_SHAG.SHPG_AGNT_NBR AND
                         MF.PORT_CD = VM.PORT_CD AND
                         MF.MFST_TYPE = VM.MFST_TYPE AND
                         MF.MFST_NBR = VM.MFST_NBR AND
                         MF.MFST_DT = VM.MFST_DT AND
                         MF.SHPG_AGNT_NBR = NVL (v_p_ship_agent_nbr, MF.SHPG_AGNT_NBR) AND
                         VM.PORT_CD = L_SHP.PORT_CD AND
                         VM.SHIP_CD = L_SHP.SHIP_CD AND
                         MF.EXCESS_BLS > 0
                   ORDER BY MF.SHPG_AGNT_NBR, VM.MFST_DT, VM.MFST_NBR)
        LOOP
            -- G_SHPG_AGNT_NBR: break on the shipping agent
            IF v_prev_agent IS NULL OR v_prev_agent <> q.SHPG_AGNT_NBR THEN
                IF v_prev_agent IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table><table class="grp" dir="rtl"><tbody><tr><td>'
                                             || LABEL_VALUE ('عدد المانفيستات الزيادة:', v_cs_1) || '</td><td>'
                                             || LABEL_VALUE ('اجمالى البوالص الزيادة:', v_cs_2) || '</td></tr></tbody></table>');
                END IF;
                v_prev_agent := q.SHPG_AGNT_NBR;
                v_cs_1 := 0;
                v_cs_2 := 0;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:1px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('وكيل الشحن:', q.SHPG_AGNT_NBR || '  ' || q.L_SHAG_AGNT_ARBC_NAME)
                                         || '</td></tr></tbody></table>');
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>""" + '</th><th>'.join(SPSS8192_HEADINGS) + r"""</th></tr></thead><tbody>');
            END IF;
            -- G_MFST_TYPE2: one manifest of the agent
            v_cs_1 := v_cs_1 + CASE WHEN NVL (q.EXCESS_BLS, 0) = 0 THEN 0 ELSE 1 END;   -- CF_EXCESS_MFST
            v_cs_2 := v_cs_2 + NVL (q.EXCESS_BLS, 0);
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.MFST_NBR2) || HTML_CELL (TO_CHAR (q.MFST_DT2, 'MI-MM-YYYY'))
                                     || HTML_CELL (q.VYG_NBR) || HTML_CELL (q.L_SHP_VSSL_ARBC_NAME, 'text-align:right;')
                                     || HTML_CELL (TO_CHAR (q.ARRVL_DT, 'MI-MM-YYYY'))
                                     || HTML_CELL (q.EXCESS_BLS) || HTML_CELL (q.AGNT_TOT_BLS) || '</tr>');
        END LOOP;
        IF v_prev_agent IS NOT NULL THEN
            dbms_lob.append (retVal, '</tbody></table><table class="grp" dir="rtl"><tbody><tr><td>'
                                     || LABEL_VALUE ('عدد المانفيستات الزيادة:', v_cs_1) || '</td><td>'
                                     || LABEL_VALUE ('اجمالى البوالص الزيادة:', v_cs_2) || '</td></tr></tbody></table>');
        END IF;
""")

# ----------------------------------------------------------------------------- spss8193 (report screen SPSS8193)
# Containers of one declaration sent to unloading (no VSSL_CNTNR_INSPCTS row): import mode (P_DCLTN_MODE <> '2', Q_1
# through the delivery orders) or export mode (2, Q_6 through VSSL_BLS). Frames: declaration (R_1 / R_14) -> manifest
# (R_3 / R_13) + BLs (R_6 / R_10) -> container marks (R_8 / R_2). Q_2..Q_5 / Q_7..Q_10 have no repeating frame.
SPSS8193_FROM_IMPORT = r"""
                    FROM VSSL_CNTNRS VC, VSSL_BL_ITEMS VBI, SEA_DLVY_ITEMS SDI, SEA_DLVY_ORDERS SDO, DECLARATIONS D,
                         VSSL_MFSTS VM, IMPORTERS IMP, DCLTN_GRPS DG, BRKR_MSTR BM, VSSL_BLS VB
                   WHERE NOT EXISTS (SELECT 1 FROM VSSL_CNTNR_INSPCTS VI
                                      WHERE VI.PORT_CD = VC.PORT_CD AND VI.MFST_TYPE = VC.MFST_TYPE AND VI.MFST_NBR = VC.MFST_NBR
                                        AND VI.MFST_DT = VC.MFST_DT AND VI.CNTNR_SEQ = VC.CNTNR_SEQ) AND
                         VBI.PORT_CD = VC.PORT_CD AND VBI.MFST_TYPE = VC.MFST_TYPE AND VBI.MFST_NBR = VC.MFST_NBR AND
                         VBI.MFST_DT = VC.MFST_DT AND VBI.CNTNR_SEQ = VC.CNTNR_SEQ AND
                         VBI.PORT_CD = SDI.MFST_PORT_CD AND VBI.MFST_TYPE = SDI.MFST_TYPE AND VBI.MFST_DT = SDI.MFST_DT AND
                         VBI.MFST_NBR = SDI.MFST_NBR AND VBI.BL_SEQ = SDI.BL_SEQ AND VBI.ITEM_SEQ = SDI.ITEM_SEQ AND
                         SDI.PORT_CD = SDO.PORT_CD AND SDI.SHPG_AGNT_NBR = SDO.SHPG_AGNT_NBR AND SDI.DO_NBR = SDO.DO_NBR AND
                         SDI.DO_ISS_DT = SDO.DO_ISS_DT AND
                         VM.PORT_CD (+) = SDO.PORT_CD AND VM.MFST_TYPE (+) = SDO.MFST_TYPE AND VM.MFST_NBR (+) = SDO.MFST_NBR AND
                         VM.MFST_DT (+) = SDO.MFST_DT AND
                         SDO.PORT_CD = D.PORT_CD AND SDO.DCLTN_ISN = D.DCLTN_ISN AND
                         (D.PORT_CD = v_p_curr_port_cd OR v_p_curr_port_cd IS NULL) AND
                         D.DCLTN_ISN = v_p_dcltn_isn AND
                         IMP.PORT_CD (+) = D.PORT_CD AND IMP.IMPR_NBR (+) = D.IMPR_NBR AND
                         BM.LIC_TYPE (+) = D.LIC_TYPE AND BM.LIC_NBR (+) = D.LIC_NBR AND
                         VBI.PORT_CD = VB.PORT_CD AND VBI.MFST_TYPE = VB.MFST_TYPE AND VBI.MFST_NBR = VB.MFST_NBR AND
                         VBI.MFST_DT = VB.MFST_DT AND VBI.BL_SEQ = VB.BL_SEQ AND
                         DG.PORT_CD (+) = D.PORT_CD AND DG.GRP_ID (+) = D.GROUP_ID AND
                         VBI.CNTNR_SEQ IS NOT NULL AND
                         (v_p_dcltn_mode IS NULL OR v_p_dcltn_mode <> '2')"""
SPSS8193_FROM_EXPORT = r"""
                    FROM VSSL_CNTNRS VC, VSSL_BL_ITEMS VBI, DECLARATIONS D, VSSL_MFSTS VM, IMPORTERS IMP, DCLTN_GRPS DG,
                         BRKR_MSTR BM, VSSL_BLS VB
                   WHERE NOT EXISTS (SELECT 1 FROM VSSL_CNTNR_INSPCTS VI
                                      WHERE VI.PORT_CD = VC.PORT_CD AND VI.MFST_TYPE = VC.MFST_TYPE AND VI.MFST_NBR = VC.MFST_NBR
                                        AND VI.MFST_DT = VC.MFST_DT AND VI.CNTNR_SEQ = VC.CNTNR_SEQ) AND
                         VBI.PORT_CD = VC.PORT_CD AND VBI.MFST_TYPE = VC.MFST_TYPE AND VBI.MFST_NBR = VC.MFST_NBR AND
                         VBI.MFST_DT = VC.MFST_DT AND VBI.CNTNR_SEQ = VC.CNTNR_SEQ AND
                         VBI.PORT_CD = VB.PORT_CD AND VBI.MFST_TYPE = VB.MFST_TYPE AND VBI.MFST_DT = VB.MFST_DT AND
                         VBI.MFST_NBR = VB.MFST_NBR AND VBI.BL_SEQ = VB.BL_SEQ AND
                         VM.PORT_CD (+) = VB.PORT_CD AND VM.MFST_TYPE (+) = VB.MFST_TYPE AND VM.MFST_NBR (+) = VB.MFST_NBR AND
                         VM.MFST_DT (+) = VB.MFST_DT AND
                         VB.PORT_CD = D.PORT_CD AND VB.DCLTN_ISN = D.DCLTN_ISN AND
                         (D.PORT_CD = v_p_curr_port_cd OR v_p_curr_port_cd IS NULL) AND
                         D.DCLTN_ISN = v_p_dcltn_isn AND
                         IMP.PORT_CD (+) = D.PORT_CD AND IMP.IMPR_NBR (+) = D.IMPR_NBR AND
                         BM.PORT_CD (+) = D.PORT_CD AND BM.LIC_TYPE (+) = D.LIC_TYPE AND BM.LIC_NBR (+) = D.LIC_NBR AND
                         DG.PORT_CD (+) = D.PORT_CD AND DG.GRP_ID (+) = D.GROUP_ID AND
                         VBI.CNTNR_SEQ IS NOT NULL AND
                         v_p_dcltn_mode = '2'"""
SPSS8193_COLUMNS = r"""SELECT DISTINCT D.DCLTN_TYPE_CD, D.DCLTN_NBR, D.DCLTN_DT, D.GROUP_ID, D.IMPR_NBR, D.LIC_NBR,
                         IMP.ARBC_IMPR_NAME, DG.GRP_NAME, VC.CNTNR_MRK, VC.MFST_NBR, VC.MFST_DT, VM.SHIP_CD,
                         BM.BRKR_NAME, VB.BL_NBR"""
SPSS8193 = dict(
    name='SPSS8193', folder='SPSS8193', file='SPSS8193.xml', date='2026-12-09',
    query='Q_1 (import, P_DCLTN_MODE <> 2) / Q_6 (export, = 2) + CF_TYPE_NAME / CF_SHIP_NAME / CF_DCLTN_CNTNR_CNT / '
          'CS_BILLS / CS_CNTNR_UNLD_AREA_CNT / CS_CNTNR_MRK1',
    title='تقرير الحاويات المختاره للتفريغ',
    caller='page 8193 through SPSS8193.PRINT_SPSS8193_ARD (ardpdf link; plsql/SPSS8193/spss8193_body.sql).',
    params=[('P_CURR_PORT_CD', 'جمرك البيان (P_PORT_CD في الفورم)'),
            ('P_DCLTN_ISN', 'الرقم المبدئي للبيان (CHECK_VAL بيجيبه من الرقم والنوع والتاريخ)'),
            ('P_DCLTN_MODE', '1 = وارد (نوع 1 / 2)، 2 = صادر (نوع 3 / 4)، فاضي = وارد'),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير')],
    notes=['Q_1 و Q_6 من الـ RDF بنفس الـ FROM / WHERE في cursor واحد بـ UNION ALL، وكل جزء بشرط الـ mode بتاعه زي الـ RDF '
           '(P_DCLTN_MODE فاضي أو <> 2 = وارد، = 2 = صادر).',
           'Q_2..Q_5 و Q_7..Q_10 مالهمش repeating frame في الـ layout ولا summary معروضة: مش متنفذين.',
           'CS_CNTNR_UNLD_AREA_CNT = عدد سجلات الحاويات (G_CONT_INSPTR / G_CNTNR_MRK_E)، و CF_DCLTN_CNTNR_CNT = عدد الحاويات '
           'المميزة للبيان (من غير شرط الفحص). M_7 / M_1 (عنوان الحاويات المطلوبة) بيظهر لما CS_CNTNR_MRK1 > 0.',
           'B_11 / B_16: "رقم البوليصة" لما CS_BILLS = 1 و "أرقام البوالص" لما أكتر.',
           'BeforeReport (ALTER SESSION NLS_DATE_FORMAT) مش لازم: التواريخ بتتكتب بـ TO_CHAR صريح.'],
    decls=impr.PORT_NAME_TRIGGER_DECL,
    layout=['Layout of SPSS8193.rdf (right to left):',
            '  margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name, التاريخ / الرقم / المرفقات,',
            '           title P_MODULE_NAME, footer رقم التقرير / تاريخه + page',
            '  R_1 / R_14 (declaration): نوع البيان CF_TYPE_NAME, رقمه, تاريخه, مجموعة المعاينة GRP_NAME, اسم المستورد / المصدر,',
            '           اسم المخلص BRKR_NAME, رقم المخلص LIC_NBR',
            '  R_3 / R_13 (manifest): رقم المانفيست, تاريخ المانفيست, اسم الباخرة CF_SHIP_NAME, رقم البوليصة / أرقام البوالص (R_6 / R_10)',
            '  counts: عدد الحاويات - إجمالي حاويات البيان (CF_DCLTN_CNTNR_CNT), حاويات التفريغ (CS_CNTNR_UNLD_AREA_CNT)',
            '  R_8 / R_2: الحاويات المطلوبة للفحص اليدوي: CNTNR_MRK (across-down)'],
    formulas=impr.PORT_NAME_TRIGGER + r"""
    -- CF_TYPE_NAMEFormula / CF_TYPE_NAME_EFormula
    FUNCTION CF_TYPE_NAMEFormula (P_DCLTN_TYPE_CD VARCHAR2) RETURN VARCHAR2 IS
    V_RET VARCHAR2(100);
    BEGIN
      SELECT TYPE_NAME INTO V_RET FROM DCLTN_TYPES WHERE TYPE_ID = P_DCLTN_TYPE_CD;
      RETURN(V_RET);
    EXCEPTION
      WHEN OTHERS THEN RETURN(NULL);
    END;

    -- CF_SHIP_NAMEFormula / CF_1Formula (SHIPS of P_CURR_PORT_CD)
    FUNCTION CF_SHIP_NAMEFormula (P_CURR_PORT_CD VARCHAR2, P_SHIP_CD VARCHAR2) RETURN VARCHAR2 IS
    V_NAME VARCHAR2(100);
    BEGIN
      SELECT VSSL_ARBC_NAME INTO V_NAME FROM SHIPS WHERE PORT_CD = P_CURR_PORT_CD AND SHIP_CD = P_SHIP_CD;
      RETURN(V_NAME);
    EXCEPTION
      WHEN OTHERS THEN RETURN(NULL);
    END;

    -- CF_DCLTN_CNTNR_CNTFormula (import, delivery orders) / CF_DCLTN_CNTNR_CNT_EFormula (export, VSSL_BLS)
    FUNCTION CF_DCLTN_CNTNR_CNTFormula (P_CURR_PORT_CD VARCHAR2, P_DCLTN_ISN VARCHAR2, P_DCLTN_MODE VARCHAR2) RETURN NUMBER IS
    V_COUNT NUMBER(10);
    BEGIN
      IF P_DCLTN_MODE = '2' THEN
        SELECT COUNT(DISTINCT VC.CNTNR_MRK) INTO V_COUNT
          FROM VSSL_CNTNRS VC, VSSL_BL_ITEMS VBI, VSSL_BLS VB, DECLARATIONS D
         WHERE VBI.PORT_CD = VC.PORT_CD AND VBI.MFST_TYPE = VC.MFST_TYPE AND VBI.MFST_NBR = VC.MFST_NBR AND
               VBI.MFST_DT = VC.MFST_DT AND VBI.CNTNR_SEQ = VC.CNTNR_SEQ AND
               VBI.PORT_CD = VB.PORT_CD AND VBI.MFST_TYPE = VB.MFST_TYPE AND VBI.MFST_DT = VB.MFST_DT AND
               VBI.MFST_NBR = VB.MFST_NBR AND VBI.BL_SEQ = VB.BL_SEQ AND
               VB.PORT_CD = D.PORT_CD AND VB.DCLTN_ISN = D.DCLTN_ISN AND
               D.PORT_CD = P_CURR_PORT_CD AND D.DCLTN_ISN = P_DCLTN_ISN AND VBI.CNTNR_SEQ IS NOT NULL;
      ELSE
        SELECT COUNT(DISTINCT VC.CNTNR_MRK) INTO V_COUNT
          FROM VSSL_CNTNRS VC, VSSL_BL_ITEMS VBI, SEA_DLVY_ITEMS SDI, SEA_DLVY_ORDERS SDO, DECLARATIONS D
         WHERE VBI.PORT_CD = VC.PORT_CD AND VBI.MFST_TYPE = VC.MFST_TYPE AND VBI.MFST_NBR = VC.MFST_NBR AND
               VBI.MFST_DT = VC.MFST_DT AND VBI.CNTNR_SEQ = VC.CNTNR_SEQ AND
               VBI.PORT_CD = SDI.MFST_PORT_CD AND VBI.MFST_TYPE = SDI.MFST_TYPE AND VBI.MFST_DT = SDI.MFST_DT AND
               VBI.MFST_NBR = SDI.MFST_NBR AND VBI.BL_SEQ = SDI.BL_SEQ AND VBI.ITEM_SEQ = SDI.ITEM_SEQ AND
               SDI.PORT_CD = SDO.PORT_CD AND SDI.SHPG_AGNT_NBR = SDO.SHPG_AGNT_NBR AND SDI.DO_NBR = SDO.DO_NBR AND
               SDI.DO_ISS_DT = SDO.DO_ISS_DT AND
               SDO.PORT_CD = D.PORT_CD AND SDO.DCLTN_ISN = D.DCLTN_ISN AND
               D.PORT_CD = P_CURR_PORT_CD AND D.DCLTN_ISN = P_DCLTN_ISN AND VBI.CNTNR_SEQ IS NOT NULL;
      END IF;
      RETURN(V_COUNT);
    END;

    -- R_3 / R_13: one manifest + its BLs (R_6 / R_10; B_11 "رقم البوليصة" when CS_BILLS = 1, B_16 "أرقام البوالص" when more)
    FUNCTION MANIFEST_HTML (P_MFST_NBR NUMBER, P_MFST_DT DATE, P_SHIP_NAME VARCHAR2, P_BLS VARCHAR2, P_BL_COUNT NUMBER)
       RETURN VARCHAR2 IS
    BEGIN
        RETURN '<table class="grp" dir="rtl"><tbody><tr><td>'
               || LABEL_VALUE ('رقـــــم المــانفيست :', P_MFST_NBR) || '</td><td>'
               || LABEL_VALUE ('تاريخ المانفيست :', TO_CHAR (P_MFST_DT, 'MI-MM-YYYY')) || '</td></tr><tr><td colspan="2">'
               || LABEL_VALUE ('اســــــم البـــــاخــرة :', P_SHIP_NAME) || '</td></tr><tr><td colspan="2">'
               || LABEL_VALUE (CASE WHEN P_BL_COUNT > 1 THEN 'أرقـام البوالـــص :' ELSE 'رقــــــم البوليصــــة :' END, P_BLS)
               || '</td></tr></tbody></table>';
    END MANIFEST_HTML;
""",
    vars=r"""        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_p_dcltn_isn          VARCHAR2 (100) := TRIM (P_PARAMETER2);
        v_p_dcltn_mode         VARCHAR2 (100) := TRIM (P_PARAMETER3);
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER4;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER5;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_first                BOOLEAN := TRUE;  -- R_1 / R_14 printed
        v_prev_mfst            VARCHAR2 (100);   -- G_MFST_NBR break (number + date + ship)
        v_bls                  VARCHAR2 (32767); -- R_6 / R_10 BL numbers of the manifest
        v_bl_count             NUMBER := 0;      -- BLs of the manifest (B_11 / B_16)
        v_prev_bl              VARCHAR2 (100);
        v_cntnrs               VARCHAR2 (32767); -- R_8 / R_2 container marks
        v_cntnr_rows           NUMBER := 0;      -- CS_CNTNR_UNLD_AREA_CNT / CS_CNTNR_MRK1
        v_mfst_html            CLOB;             -- the manifests, written after the counts are known
        v_mfst_nbr             NUMBER;
        v_mfst_dt              DATE;
        v_ship_cd              NUMBER;
""",
    init=r"""
        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        dbms_lob.createtemporary (v_mfst_html, TRUE);
""",
    header=impr.standard_header(),
    data=r"""
        -- Q_1 (import) / Q_6 (export) من الـ RDF، كل جزء بشرط الـ mode بتاعه
        FOR q IN (SELECT * FROM (""" + SPSS8193_COLUMNS + SPSS8193_FROM_IMPORT + r"""
                  UNION ALL
                  """ + SPSS8193_COLUMNS + SPSS8193_FROM_EXPORT + r""")
                   ORDER BY MFST_NBR, MFST_DT, SHIP_CD, BL_NBR, CNTNR_MRK)
        LOOP
            IF v_first THEN   -- R_1 / R_14: the declaration (one DCLTN_ISN)
                v_first := FALSE;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:1px solid #0e0f50;"><tbody><tr><td>'
                    || LABEL_VALUE ('نــــــوع البيــــــــان :', CF_TYPE_NAMEFormula (q.DCLTN_TYPE_CD)) || '</td><td>'
                    || LABEL_VALUE ('رقمــــه :', q.DCLTN_NBR) || '</td><td>'
                    || LABEL_VALUE ('تاريخه :', TO_CHAR (q.DCLTN_DT, 'MI-MM-YYYY')) || '</td></tr><tr><td colspan="3">'
                    || LABEL_VALUE ('مجمـوعــة المعاينة :', q.GRP_NAME) || '</td></tr><tr><td colspan="3">'
                    || LABEL_VALUE (CASE WHEN v_p_dcltn_mode = '2' THEN 'اســــــم المصدر :' ELSE 'اســــــم المســتورد :' END,
                                    q.ARBC_IMPR_NAME) || '</td></tr><tr><td colspan="2">'
                    || LABEL_VALUE ('اســـــــم المخلـــص :', q.BRKR_NAME) || '</td><td>'
                    || LABEL_VALUE ('رقم المخلص :', q.LIC_NBR) || '</td></tr></tbody></table>');
            END IF;
            -- G_MFST_NBR / G_MFST_NBR_E break
            IF v_prev_mfst IS NULL OR v_prev_mfst <> q.MFST_NBR || '|' || TO_CHAR (q.MFST_DT, 'YYYYMMDDHH24MISS') || '|' || q.SHIP_CD THEN
                IF v_prev_mfst IS NOT NULL THEN
                    dbms_lob.append (v_mfst_html, MANIFEST_HTML (v_mfst_nbr, v_mfst_dt, CF_SHIP_NAMEFormula (v_p_curr_port_cd, v_ship_cd), v_bls, v_bl_count));
                END IF;
                v_prev_mfst := q.MFST_NBR || '|' || TO_CHAR (q.MFST_DT, 'YYYYMMDDHH24MISS') || '|' || q.SHIP_CD;
                v_mfst_nbr := q.MFST_NBR;
                v_mfst_dt := q.MFST_DT;
                v_ship_cd := q.SHIP_CD;
                v_bls := NULL;
                v_bl_count := 0;
                v_prev_bl := NULL;
            END IF;
            IF v_prev_bl IS NULL OR v_prev_bl <> q.BL_NBR THEN   -- G_BL_NBR (CS_BILLS)
                v_prev_bl := q.BL_NBR;
                v_bl_count := v_bl_count + 1;
                v_bls := v_bls || CASE WHEN v_bls IS NOT NULL THEN ' ، ' END || q.BL_NBR;
            END IF;
            -- G_CONT_INSPTR / G_CNTNR_MRK_E: one container record
            v_cntnr_rows := v_cntnr_rows + 1;
            v_cntnrs := v_cntnrs || '<span style="display:inline-block;min-width:130px;">' || APEX_ESCAPE.HTML (q.CNTNR_MRK) || '</span>';
        END LOOP;
        IF v_prev_mfst IS NOT NULL THEN
            dbms_lob.append (v_mfst_html, MANIFEST_HTML (v_mfst_nbr, v_mfst_dt, CF_SHIP_NAMEFormula (v_p_curr_port_cd, v_ship_cd), v_bls, v_bl_count));
            dbms_lob.append (retVal, v_mfst_html);
            -- عدد الحاويات
            dbms_lob.append (retVal, '<table class="data" dir="rtl" style="width:60%;"><thead><tr><th colspan="2">عــــدد الحــــــــاويـــات</th></tr>'
                || '<tr><th>إجمالي حاويات البيـان</th><th>حاويات التفريغ</th></tr></thead><tbody><tr>'
                || HTML_CELL (CF_DCLTN_CNTNR_CNTFormula (v_p_curr_port_cd, v_p_dcltn_isn, NVL (v_p_dcltn_mode, 1)))
                || HTML_CELL (v_cntnr_rows) || '</tr></tbody></table>');
            IF v_cntnr_rows > 0 THEN   -- M_7 / M_1 (CS_CNTNR_MRK1 > 0)
                dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td><span class="lbl">الحاويات المطلوبة للفحص اليدوي:</span></td></tr>'
                    || '<tr><td class="val">' || v_cntnrs || '</td></tr></tbody></table>');
            END IF;
        END IF;
        dbms_lob.freetemporary (v_mfst_html);
""")

# ----------------------------------------------------------------------------- spss8194 (report screen SPSS8194)
# Containers of import manifests not cleared (CG$Q_REPKG_ITEMS: VSSL_CNTNRS + BL items + delivery orders + declarations),
# one flat table (G_PORT_CD), Landscape. The text boilerplate of the layout is empty in the XML export: headings from
# the column names (spec D5).
SPSS8194_HEADINGS = ('م', 'رقم المانفيست', 'تاريخ المانفيست', 'رقم البيان', 'رقم البوليصة', 'تاريخ البيان',
                     'م.الحاوية', 'علامة الحاوية', 'رقم إذن التسليم', 'تاريخ الإذن', 'الوكيل الملاحي')
SPSS8194 = dict(
    name='SPSS8194', folder='SPSS8194', file='SPSS8194.xml', date='2026-12-09',
    query='CG$Q_REPKG_ITEMS (VSSL_CNTNRS, VSSL_BL_ITEMS (+), SEA_DLVY_ITEMS (+), SEA_DLVY_ORDERS (+), DECLARATIONS (+), '
          'SHPG_AGNTS) + CF_1 / CS_1',
    title='تقرير بالحاويات الواردة بالجمرك ولم تفسح',
    caller='page 8194 through SPSS8194.PRINT_SPSS8194_ARD (ardpdf link; plsql/SPSS8194/spss8194_body.sql).',
    params=[('P_CURR_PORT_CD', 'جمرك المستخدم (اسم الجمرك في الهيدر بس: الـ RDF مالوش فلتر جمرك - spec D3)'),
            ('CG$P_START_DATE', "الفترة من 'YYYY-MM-MI' (فاضي = من غير حد)"),
            ('CG$P_END_DATE', "الفترة إلى 'YYYY-MM-MI' (فاضي = من غير حد)"),
            ('P_STA_CD', 'مربوط بـ: 1 = غير مرتبطة ببيان، 2 = غير مرتبطة ببوليصة، 4 = الكل'),
            ('LE', 'مكان الحرف في الكود (2 للحالة 1 / 2، 1 للحالة 4 - PU CHECK_VAL)'),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير')],
    notes=['الفلتر زي الـ RDF بالحرف: SUBSTR(NVL2(BL_SEQ, NVL2(DCLTN_ISN, 43, 41), 42), LE, 1) = P_STA_CD؛ مانفيست وارد '
           '(MFST_TYPE 1)، الحاوية مش مفسوحة (CNTNR_STA_CD <> 1)، الفترة على NVL(DO_ISS_DT, MFST_DT) باليوم (YYYY-MM-MI).',
           'مفيش فلتر جمرك (AND VCT.PORT_CD = :P_CURR_PORT_CD متعلّق في الـ RDF): التقرير لكل الجمارك زي الأصل - spec D3.',
           'م = CS_1 (count على مستوى التقرير). CF_1 = الفترة تحت العنوان.',
           'نصوص عناوين الأعمدة فاضية في الـ XML: العناوين من أسماء الأعمدة - spec D5.'],
    decls=impr.PORT_NAME_TRIGGER_DECL,
    layout=['Layout of SPSS8194.rdf (Landscape, right to left):',
            '  margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name (V_PORT_NAME_SEC1), التاريخ /',
            '           المرفقات / الرقم, title P_MODULE_NAME + CF_1 (period), footer رقم التقرير / تاريخه + page',
            '  G_PORT_CD (container row): ' + ', '.join(SPSS8194_HEADINGS)],
    formulas=impr.PORT_NAME_TRIGGER,
    vars=r"""        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_start_dt             DATE := TO_DATE (P_PARAMETER2, 'YYYY-MM-MI');
        v_end_dt               DATE := TO_DATE (P_PARAMETER3, 'YYYY-MM-MI');
        v_p_sta_cd             VARCHAR2 (100) := TRIM (P_PARAMETER4);
        v_le                   VARCHAR2 (10) := NVL (TRIM (P_PARAMETER5), '1');   -- text (LOV-rule), SUBSTR position
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER6;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER7;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_cf_1                 VARCHAR2 (200);   -- CF_1 (period)
        v_counter              NUMBER := 0;      -- CS_1
""",
    init=r"""
        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        v_cf_1 := '    ' || TO_CHAR (v_start_dt, 'MI-MM-YYYY') || '    ' || TO_CHAR (v_end_dt, 'MI-MM-YYYY');   -- CF_1Formula
""",
    header=impr.standard_header(subtitle='v_cf_1'),
    data=r"""
        dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>""" + '</th><th>'.join(SPSS8194_HEADINGS) + r"""</th></tr></thead><tbody>');
        -- CG$Q_REPKG_ITEMS من الـ RDF، نفس الـ FROM / WHERE / ORDER BY
        FOR q IN (SELECT VCT.PORT_CD PORT_CD, VCT.MFST_NBR MFST_NBR, VCT.MFST_DT MFST_DT, VCT.CNTNR_SEQ CNTNR_SEQ,
                         VCT.CNTNR_MRK CNTNR_MRK, VBT.BL_SEQ BL_SEQ, DCL.DCLTN_NBR DCLTN_NBR, DCL.DCLTN_DT DCLTN_DT,
                         SDO.DO_NBR DO_NBR, SDO.DO_ISS_DT DO_ISS_DT, SHPA.AGNT_ARBC_NAME AGNT_ARBC_NAME
                    FROM VSSL_CNTNRS VCT, VSSL_BL_ITEMS VBT, SEA_DLVY_ITEMS SDT, SEA_DLVY_ORDERS SDO, DECLARATIONS DCL,
                         SHPG_AGNTS SHPA
                   WHERE VCT.PORT_CD = VBT.PORT_CD (+) AND VCT.MFST_TYPE = VBT.MFST_TYPE (+) AND
                         VCT.MFST_NBR = VBT.MFST_NBR (+) AND VCT.MFST_DT = VBT.MFST_DT (+) AND
                         VCT.CNTNR_SEQ = VBT.CNTNR_SEQ (+) AND
                         VBT.PORT_CD = SDT.MFST_PORT_CD (+) AND VBT.MFST_TYPE = SDT.MFST_TYPE (+) AND
                         VBT.MFST_NBR = SDT.MFST_NBR (+) AND VBT.MFST_DT = SDT.MFST_DT (+) AND
                         VBT.BL_SEQ = SDT.BL_SEQ (+) AND VBT.ITEM_SEQ = SDT.ITEM_SEQ (+) AND
                         SDT.PORT_CD = SDO.PORT_CD (+) AND SDT.SHPG_AGNT_NBR = SDO.SHPG_AGNT_NBR (+) AND
                         SDT.DO_NBR = SDO.DO_NBR (+) AND SDT.DO_ISS_DT = SDO.DO_ISS_DT (+) AND
                         SDO.PORT_CD = DCL.PORT_CD (+) AND SDO.DCLTN_ISN = DCL.DCLTN_ISN (+) AND
                         SHPA.SHPG_AGNT_NBR = VCT.SHPG_AGNT_NBR AND
                         NVL (VCT.CNTNR_STA_CD, 0) <> 1 AND
                         (TO_CHAR (NVL (SDO.DO_ISS_DT, VCT.MFST_DT), 'YYYY-MM-MI') >= TO_CHAR (v_start_dt, 'YYYY-MM-MI')
                          OR v_start_dt IS NULL) AND
                         (TO_CHAR (NVL (SDO.DO_ISS_DT, VCT.MFST_DT), 'YYYY-MM-MI') <= TO_CHAR (v_end_dt, 'YYYY-MM-MI')
                          OR v_end_dt IS NULL) AND
                         VCT.MFST_TYPE = 1 AND
                         SUBSTR (NVL2 (VBT.BL_SEQ, NVL2 (DCL.DCLTN_ISN, '43', '41'), '42'), v_le, 1) = v_p_sta_cd
                   ORDER BY VCT.CNTNR_MRK, VCT.MFST_NBR, VBT.BL_SEQ, DCL.DCLTN_NBR)
        LOOP
            v_counter := v_counter + 1;
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (v_counter) || HTML_CELL (q.MFST_NBR)
                                     || HTML_CELL (TO_CHAR (q.MFST_DT, 'MI-MM-YYYY')) || HTML_CELL (q.DCLTN_NBR)
                                     || HTML_CELL (q.BL_SEQ) || HTML_CELL (TO_CHAR (q.DCLTN_DT, 'MI-MM-YYYY'))
                                     || HTML_CELL (q.CNTNR_SEQ) || HTML_CELL (q.CNTNR_MRK) || HTML_CELL (q.DO_NBR)
                                     || HTML_CELL (TO_CHAR (q.DO_ISS_DT, 'MI-MM-YYYY'))
                                     || HTML_CELL (q.AGNT_ARBC_NAME, 'text-align:right;') || '</tr>');
        END LOOP;
        dbms_lob.append (retVal, '</tbody></table>');
""")

# ----------------------------------------------------------------------------- spss8195 (report screen SPSS8195)
# Shape of SPSS8120 (vessel group -> manifest lines) with the IMPR margin.
SPSS8195_HEADINGS = ('نوعه', 'تاريخه', 'رقم المانفيست', 'تاريخ المغادرة', 'تاريخ الوصول', 'جمرك المانفيست')
SPSS8195 = dict(
    name='SPSS8195', folder='SPSS8195', file='SPSS8195.xml', date='2026-12-09',
    query='Q_1 (SHIPS_CD, VSSL_MFSTS_CD, SD_PORTS) + CF_MFST_TYPE_DESC / CF_SHIP_CTRY_NM / CF_SHIP_TYPE_NAME',
    title='تقرير مانفيستات باخرة (حسب الاسم أو رقم IMO)',
    caller='page 8195 through SPSS8195.PRINT_SPSS8195_ARD (ardpdf link; plsql/SPSS8195/spss8195_body.sql).',
    params=[('P_CURR_PORT_CD', 'الجمرك (اسم الجمرك في الهيدر بس: الـ RDF مالوش فلتر جمرك - spec D3)'),
            ('P_STD_NAME', "اسم الباخرة الموحّد بين % (LIKE)، فاضي = الكل"),
            ('P_NTLY_CTRY_CD', 'جنسية الباخرة (فاضي = الكل)'),
            ('P_IMO', 'رقم IMO (فاضي = الكل)'),
            ('P_START_DT', "من تاريخ هجري 'YYYY-MM-MI'"),
            ('P_END_DT', "إلى تاريخ هجري 'YYYY-MM-MI'"),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير')],
    notes=['الفلتر زي Q_1 بالحرف: (ARRVL_DT أو DPTR_DT BETWEEN الفترة)، VSSL_STD_NAME LIKE، IMO_CD، NTLY_CTRY_CD اختيارية.',
           'الترتيب: أعمدة break الـ G_L_SHP وبعدين ORDER BY VM.ARRVL_DT بتاع الكويري.',
           'عمود «تاريخ المغادرة» في الـ RDF بيطبع VM_UNLD_DT (تاريخ التفريغ) مش DPTR_DT: سبته زي الأصل - spec D5.'],
    decls=(impr.PORT_NAME_TRIGGER_DECL
           + "    FUNCTION CF_MFST_TYPE_DESCFormula (MFST_TYPE VARCHAR2) RETURN VARCHAR2;\n"
             "    FUNCTION CF_SHIP_CTRY_NMFormula (NTLY_CTRY_CD VARCHAR2) RETURN VARCHAR2;\n"
             "    FUNCTION CF_SHIP_TYPE_NAMEFormula (SHIP_TYPE_CD VARCHAR2) RETURN VARCHAR2;\n"),
    layout=['Layout of SPSS8195.rdf (Landscape, right to left):',
            '  margin : IMPR ARD margin (port name V_PORT_NAME_SEC1, logo, التاريخ / الرقم), title P_MODULE_NAME + V_TIT',
            '  G_L_SHP (vessel): رقم السفينة, اسم السفينة (عربي), اسم السفينة (إنجليزي), جنسيتها, نوعها, رقم IMO',
            '  g_vm (manifest line): ' + ', '.join(SPSS8195_HEADINGS)],
    formulas=impr.PORT_NAME_TRIGGER + r"""
    -- CF_MFST_TYPE_DESCFormula من الـ RDF (WHEN OTHERS -> NULL)
    function CF_MFST_TYPE_DESCFormula (MFST_TYPE VARCHAR2) return VARCHAR2 is
        V_MFST_TYPE_DESC CG_REF_CODES.RV_MEANING%TYPE;
    begin
        SELECT RV_MEANING INTO V_MFST_TYPE_DESC FROM CG_REF_CODES
         WHERE RV_DOMAIN = 'MFST_TYPES' AND RV_LOW_VALUE = CF_MFST_TYPE_DESCFormula.MFST_TYPE;
        RETURN (V_MFST_TYPE_DESC);
    EXCEPTION
        WHEN OTHERS THEN
            RETURN (NULL);
    end;

    -- CF_SHIP_CTRY_NMFormula من الـ RDF (من غير exception في الأصل: دولة مش موجودة كانت بتوقف التقرير؛ هنا فاضي)
    function CF_SHIP_CTRY_NMFormula (NTLY_CTRY_CD VARCHAR2) return VARCHAR2 is
        V_CRTY_ARBC_NAME COUNTRIES.CRTY_ARBC_NAME%TYPE;
    begin
        SELECT CRTY_ARBC_NAME INTO V_CRTY_ARBC_NAME FROM COUNTRIES
         WHERE CTRY_CD = CF_SHIP_CTRY_NMFormula.NTLY_CTRY_CD;
        RETURN (V_CRTY_ARBC_NAME);
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN (NULL);
    end;

    -- CF_SHIP_TYPE_NAMEFormula من الـ RDF (WHEN OTHERS -> NULL)
    function CF_SHIP_TYPE_NAMEFormula (SHIP_TYPE_CD VARCHAR2) return VARCHAR2 is
        V_DESC CG_REF_CODES.RV_MEANING%TYPE;
    begin
        SELECT RV_MEANING INTO V_DESC FROM CG_REF_CODES
         WHERE RV_DOMAIN = 'SHIP_TYPE' AND RV_LOW_VALUE = CF_SHIP_TYPE_NAMEFormula.SHIP_TYPE_CD;
        RETURN (V_DESC);
    EXCEPTION
        WHEN OTHERS THEN
            RETURN (NULL);
    end;
""",
    vars=r"""        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_p_std_name           VARCHAR2 (400) := P_PARAMETER2;
        v_p_ntly_ctry_cd       VARCHAR2 (100) := TRIM (P_PARAMETER3);
        v_p_imo                VARCHAR2 (100) := TRIM (P_PARAMETER4);
        v_start_dt             DATE := TO_DATE (P_PARAMETER5, 'YYYY-MM-MI');
        v_end_dt               DATE := TO_DATE (P_PARAMETER6, 'YYYY-MM-MI');
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER7;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER8;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_prev_key             VARCHAR2 (4000);  -- G_L_SHP اللي فات (break)
""",
    init="\n        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);\n",
    header=impr.standard_header("CASE WHEN v_start_dt IS NOT NULL THEN 'خلال الفترة من تاريخ ' || TO_CHAR (v_start_dt, 'MI-MM-YYYY') "
                                "|| ' الى تاريخ  ' || TO_CHAR (v_end_dt, 'MI-MM-YYYY') END"),
    data=r"""
        -- Q_1 من الـ RDF، نفس الـ FROM / WHERE؛ الترتيب = أعمدة break الـ G_L_SHP ثم VM.ARRVL_DT
        FOR q IN (SELECT VM.DPTR_DT VM_DPTR_DT,
                         VM.PORT_CD VM_PORT_CD,
                         VM.MFST_TYPE VM_MFST_TYPE,
                         VM.MFST_NBR VM_MFST_NBR,
                         VM.MFST_DT VM_MFST_DT,
                         L_SHP.SHIP_CD L_SHP_SHIP_CD,
                         L_SHP.SHIP_TYPE_CD L_SHP_SHIP_TYPE_CD,
                         L_SHP.VSSL_ENG_NAME L_SHP_VSSL_ENG_NAME,
                         L_SHP.IMO_CD L_SHP_IMO_CD,
                         L_SHP.VSSL_ARBC_NAME L_SHP_VSSL_ARBC_NAME,
                         L_SHP.NTLY_CTRY_CD L_SHP_NTLY_CTRY_CD,
                         VM.ARRVL_DT ARRVL_DT,
                         VM.UNLD_DT VM_UNLD_DT,
                         ' ' || SDP.PORT_NAME VM_PORT_NAME
                    FROM SHIPS_CD L_SHP,
                         VSSL_MFSTS_CD VM,
                         SD_PORTS SDP
                   WHERE VM.PORT_CD = L_SHP.PORT_CD AND
                         VM.SHIP_CD = L_SHP.SHIP_CD AND
                         VM.PORT_CD = SDP.PORT_CD AND
                         (v_start_dt IS NULL OR ((VM.ARRVL_DT BETWEEN v_start_dt AND v_end_dt) OR
                                                 (VM.DPTR_DT BETWEEN v_start_dt AND v_end_dt))) AND
                         (v_p_std_name IS NULL OR L_SHP.VSSL_STD_NAME LIKE v_p_std_name) AND
                         (v_p_imo IS NULL OR L_SHP.IMO_CD = v_p_imo) AND
                         (v_p_ntly_ctry_cd IS NULL OR L_SHP.NTLY_CTRY_CD = v_p_ntly_ctry_cd)
                   ORDER BY L_SHP_SHIP_CD, L_SHP_SHIP_TYPE_CD, L_SHP_VSSL_ENG_NAME, L_SHP_IMO_CD, L_SHP_VSSL_ARBC_NAME,
                            L_SHP_NTLY_CTRY_CD, ARRVL_DT)
        LOOP
            -- G_L_SHP: break on the vessel
            IF v_prev_key IS NULL OR v_prev_key <> q.L_SHP_SHIP_CD || '|' || q.L_SHP_IMO_CD || '|' || q.L_SHP_VSSL_ARBC_NAME
                                                   || '|' || q.L_SHP_NTLY_CTRY_CD || '|' || q.L_SHP_SHIP_TYPE_CD THEN
                IF v_prev_key IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_key := q.L_SHP_SHIP_CD || '|' || q.L_SHP_IMO_CD || '|' || q.L_SHP_VSSL_ARBC_NAME
                              || '|' || q.L_SHP_NTLY_CTRY_CD || '|' || q.L_SHP_SHIP_TYPE_CD;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:1px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('رقم السفينة :', q.L_SHP_SHIP_CD) || '</td><td>'
                                         || LABEL_VALUE ('اسم السفينة (عربي) :', q.L_SHP_VSSL_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('اسم السفينة (إنجليزي) :', q.L_SHP_VSSL_ENG_NAME) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('جنسيتها :', CF_SHIP_CTRY_NMFormula (q.L_SHP_NTLY_CTRY_CD)) || '</td><td>'
                                         || LABEL_VALUE ('نوعها :', CF_SHIP_TYPE_NAMEFormula (q.L_SHP_SHIP_TYPE_CD)) || '</td><td>'
                                         || LABEL_VALUE ('رقم IMO :', q.L_SHP_IMO_CD)
                                         || '</td></tr></tbody></table>');
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>""" + '</th><th>'.join(SPSS8195_HEADINGS) + r"""</th></tr></thead><tbody>');
            END IF;
            -- g_vm: one manifest (column order of the RDF, right to left)
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (CF_MFST_TYPE_DESCFormula (q.VM_MFST_TYPE))
                                     || HTML_CELL (TO_CHAR (q.VM_MFST_DT, 'MI-MM-RRRR')) || HTML_CELL (q.VM_MFST_NBR)
                                     || HTML_CELL (TO_CHAR (q.VM_UNLD_DT, 'MI-MM-RRRR'))
                                     || HTML_CELL (TO_CHAR (q.ARRVL_DT, 'MI-MM-RRRR'))
                                     || HTML_CELL (q.VM_PORT_NAME, 'text-align:right;') || '</tr>');
        END LOOP;
        IF v_prev_key IS NOT NULL THEN
            dbms_lob.append (retVal, '</tbody></table>');
        END IF;
""")

# ----------------------------------------------------------------------------- spss8196 (report screen SPSS8196)
# Endorsed BLs (VSSL_BLS.ENDORSEMENT = 1) of an owner or a shipping agent, in one manifest or an endorsement-date period.
SPSS8196_HEADINGS = ('م', 'رقم المانفيست', 'تاريخه', 'الرقم الأصلي', 'مسلسل', 'الوصف', 'عدد الحاويات', 'الوزن',
                     'المالك الحالى', 'المالك الأول', 'تاريخ التجيير')
SPSS8196 = dict(
    name='SPSS8196', folder='SPSS8196', file='SPSS8196.xml', date='2026-12-09',
    query='CG$Q_VSSL_BLS (VSSL_BLS, BL_OWNERS) - endorsed BLs (ENDORSEMENT = 1, ENDORSEMENT_DATE not null)',
    title='شاشة تقرير بوالص الشحن التي تخص مالك محدد أو وكيل شحن محدد',
    caller='page 8196 through SPSS8196.PRINT_SPSS8196_ARD (ardpdf link; plsql/SPSS8196/spss8196_body.sql).',
    params=[('P_CURR_PORT_CD', 'الجمرك (PORT في الشاشة - spec D2)'),
            ('START_DT', "بداية فترة التجيير 'YYYY-MM-MI' (الفورم بيبعته 'MI-MM-RRRR')"),
            ('END_DT', "نهاية فترة التجيير 'YYYY-MM-MI'"),
            ('P_MFST_TYPE', 'نوع المانفيست'),
            ('P_MFST_NBR', 'رقم المانفيست (لما الفترة فاضية)'),
            ('P_MFST_DT', "تاريخ المانفيست 'YYYY-MM-MI'"),
            ('P_OWNER_NBR', 'رقم المالك (مع المانفيست)'),
            ('P_OWNER_NAME', 'اسم المالك (LIKE مع الفترة، وعنوان «للمالك»)'),
            ('P_SHIP_AGENT_NBR', 'رقم وكيل الشحن'),
            ('P_SHMNT_AGNT_NAME', 'اسم وكيل الشحن (العنوان)'),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير'),
            ('P_OWNERNAMEPART', 'جزء من اسم المالك (مُعرّف في الـ RDF ومش مستخدم في الـ query - spec D3)')],
    notes=['الفلتر زي الـ RDF بالحرف: فرعين - فترة التجيير (ENDORSEMENT_DATE بـ RRRR-MM-MI + النوع + اسم المالك LIKE) أو '
           "المانفيست (النوع / الرقم / TO_CHAR(MFST_DT,'MI-MM-RRRR') + رقم المالك)، ووكيل الشحن في الحالتين، "
           'و ENDORSEMENT = 1 و ENDORSEMENT_DATE IS NOT NULL؛ BL_OWNERS join داخلي.',
           'P_OWNERNAMEPART مستقبَل ومش مستخدم (زي الـ RDF؛ spec D3).',
           'م = SERIAL_NO (count على مستوى التقرير = عداد السطور)، والإجمالي «عدد البوالص المجيرة للفترة» = CS_1.',
           'OLD_OWNER_NAME في الـ RDF بيرجع NULL دايماً ومش في الـ layout فمش متنقل.',
           'BeforeReport (ALTER SESSION NLS_DATE_FORMAT) مش لازم: التواريخ بتتكتب بـ TO_CHAR صريح.'],
    decls=(impr.PORT_NAME_TRIGGER_DECL
           + "    FUNCTION CF_dateFormula (START_DT DATE, END_DT DATE) RETURN VARCHAR2;\n"
           + "    FUNCTION CF_1Formula (P_OWNER_NAME VARCHAR2, P_SHMNT_AGNT_NAME VARCHAR2) RETURN VARCHAR2;\n"
           + "    FUNCTION CF_title_shp_agFormula (P_OWNER_NAME VARCHAR2, P_SHMNT_AGNT_NAME VARCHAR2) RETURN VARCHAR2;\n"),
    layout=['Layout of SPSS8196.rdf (main section Landscape, right to left):',
            '  margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name (V_PORT_NAME_SEC1), التاريخ /',
            '           الموافق / الرقم, title P_MODULE_NAME, CF_date (الفترة), CF_title_owner, CF_title_shp_ag,',
            '           footer رقم التقرير / تاريخه هـ / م + page',
            '  R_1 / R_2 (one line per endorsed BL): ' + ', '.join(SPSS8196_HEADINGS),
            '  total : عدد البوالص المجيرة للفترة: CS_1'],
    formulas=impr.PORT_NAME_TRIGGER + r"""
    -- CF_dateFormula من الـ RDF: نص الفترة
    function CF_dateFormula (START_DT DATE, END_DT DATE) return VARCHAR2 is
    CH VARCHAR2(100);
    begin
        IF CF_dateFormula.START_DT IS NOT NULL AND CF_dateFormula.END_DT IS NOT NULL THEN
      	 CH:=CH||' خلال الفترة ' ||' من : '||
      	  TO_CHAR(CF_dateFormula.START_DT,'MI-MM-RRRR')||' إلى : '||TO_CHAR(CF_dateFormula.END_DT,'MI-MM-RRRR');
      END IF;
      	RETURN(CH);
    end;

    -- CF_1Formula من الـ RDF (العمود CF_title_owner): للمالك، وإلا لوكيل الشحن
    function CF_1Formula (P_OWNER_NAME VARCHAR2, P_SHMNT_AGNT_NAME VARCHAR2) return VARCHAR2 is
    begin
      IF CF_1Formula.P_OWNER_NAME IS NOT NULL THEN
      	RETURN('للمالك: '||CF_1Formula.P_OWNER_NAME);
      else
      	IF CF_1Formula.P_SHMNT_AGNT_NAME IS NOT NULL  THEN
      RETURN('لوكيل الشحن: '||CF_1Formula.P_SHMNT_AGNT_NAME);
     ELSE
     	RETURN(NULL);
     END IF;
      end if;
       EXCEPTION
     	WHEN OTHERS THEN
     	RETURN NULL;
    end;

    -- CF_title_shp_agFormula من الـ RDF: وكيل الشحن لما المالك كمان موجود
    function CF_title_shp_agFormula (P_OWNER_NAME VARCHAR2, P_SHMNT_AGNT_NAME VARCHAR2) return VARCHAR2 is
     begin
     IF CF_title_shp_agFormula.P_SHMNT_AGNT_NAME IS NOT NULL AND CF_title_shp_agFormula.P_OWNER_NAME IS NOT NULL THEN
      RETURN('لوكيل الشحن: '||CF_title_shp_agFormula.P_SHMNT_AGNT_NAME);
     ELSE
     	RETURN(NULL);
     END IF;
     EXCEPTION
     	WHEN OTHERS THEN
     	RETURN NULL;
     end;
""",
    vars=r"""        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_start_dt             DATE := TO_DATE (P_PARAMETER2, 'YYYY-MM-MI');
        v_end_dt               DATE := TO_DATE (P_PARAMETER3, 'YYYY-MM-MI');
        v_p_mfst_type          VARCHAR2 (100) := TRIM (P_PARAMETER4);
        v_p_mfst_nbr           VARCHAR2 (100) := TRIM (P_PARAMETER5);
        v_p_mfst_dt            DATE := TO_DATE (P_PARAMETER6, 'YYYY-MM-MI');
        v_p_owner_nbr          VARCHAR2 (100) := TRIM (P_PARAMETER7);
        v_p_owner_name         VARCHAR2 (4000) := P_PARAMETER8;
        v_p_ship_agent_nbr     VARCHAR2 (100) := TRIM (P_PARAMETER9);
        v_p_shmnt_agnt_name    VARCHAR2 (4000) := P_PARAMETER10;
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER11;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER12;
        v_p_ownernamepart      VARCHAR2 (4000) := P_PARAMETER13;   -- not used by the RDF query (spec D3)
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_serial_no            PLS_INTEGER := 0; -- SERIAL_NO / CS_1
""",
    init="\n        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);\n",
    header=impr.standard_header(
        subtitle="TRIM (CF_dateFormula (v_start_dt, v_end_dt) || ' ' || CF_1Formula (v_p_owner_name, v_p_shmnt_agnt_name)"
                 " || ' ' || CF_title_shp_agFormula (v_p_owner_name, v_p_shmnt_agnt_name))"),
    data=r"""
        dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>""" + '</th><th>'.join(SPSS8196_HEADINGS) + r"""</th></tr></thead><tbody>');
        -- CG$Q_VSSL_BLS من الـ RDF، نفس الـ FROM / WHERE / ORDER BY
        FOR q IN (SELECT VB.MFST_NBR MFST_NBR2,
                         VB.MFST_DT MFST_DT2,
                         VB.BL_SEQ BL_SEQ1,
                         ' '||VB.BL_NBR||' ' BL_NBR,
                         ' '||BO.OWNER_NAME OWNER_NAME,
                         ' '||VB.BL_SHPMT_GNRL_DESC BL_SHPMT_GNRL_DESC,
                         VB.BL_CNTNRS_QTY BL_CNTNRS_QTY,
                         ' '||VB.FRIEST_OWNER_NAME FRIEST_OWNER_NAME,
                         ' '||VB.BL_TOT_KG_WGT BL_TOT_KG_WGT,
                         VB.ENDORSEMENT_DATE ENDORSEMENT_DATE
                    FROM BL_OWNERS BO,
                         VSSL_BLS VB
                   WHERE VB.PORT_CD = v_p_curr_port_cd AND
                         (   (    v_start_dt IS NOT NULL AND v_end_dt IS NOT NULL AND
                                  TO_CHAR (VB.ENDORSEMENT_DATE, 'RRRR-MM-MI') >= TO_CHAR (v_start_dt, 'RRRR-MM-MI') AND
                                  TO_CHAR (VB.ENDORSEMENT_DATE, 'RRRR-MM-MI') <= TO_CHAR (v_end_dt, 'RRRR-MM-MI') AND
                                  VB.MFST_TYPE = v_p_mfst_type AND
                                  (BO.OWNER_NAME LIKE '%' || v_p_owner_name || '%' OR v_p_owner_name IS NULL))
                          OR (    v_start_dt IS NULL AND v_end_dt IS NULL AND
                                  VB.MFST_TYPE = v_p_mfst_type AND
                                  VB.MFST_NBR = v_p_mfst_nbr AND
                                  TO_CHAR (VB.MFST_DT, 'MI-MM-RRRR') = TO_CHAR (v_p_mfst_dt, 'MI-MM-RRRR') AND
                                  (VB.OWNER_NBR = v_p_owner_nbr OR v_p_owner_nbr IS NULL))) AND
                         (VB.SHPG_AGNT_NBR = v_p_ship_agent_nbr OR v_p_ship_agent_nbr IS NULL) AND
                         VB.PORT_CD = BO.PORT_CD AND
                         VB.MFST_TYPE = BO.MFST_TYPE AND
                         VB.MFST_NBR = BO.MFST_NBR AND
                         VB.MFST_DT = BO.MFST_DT AND
                         VB.OWNER_NBR = BO.OWNER_NBR AND
                         VB.ENDORSEMENT = 1 AND
                         VB.ENDORSEMENT_DATE IS NOT NULL
                   ORDER BY VB.MFST_DT, VB.MFST_NBR, VB.BL_SEQ)
        LOOP
            v_serial_no := v_serial_no + 1;
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (v_serial_no) || HTML_CELL (q.MFST_NBR2)
                                     || HTML_CELL (TO_CHAR (q.MFST_DT2, 'MI-MM-RRRR')) || HTML_CELL (q.BL_NBR)
                                     || HTML_CELL (q.BL_SEQ1) || HTML_CELL (q.BL_SHPMT_GNRL_DESC, 'text-align:right;')
                                     || HTML_CELL (q.BL_CNTNRS_QTY) || HTML_CELL (q.BL_TOT_KG_WGT)
                                     || HTML_CELL (q.OWNER_NAME, 'text-align:right;')
                                     || HTML_CELL (q.FRIEST_OWNER_NAME, 'text-align:right;')
                                     || HTML_CELL (TO_CHAR (q.ENDORSEMENT_DATE, 'MI-MM-RRRR')) || '</tr>');
        END LOOP;
        dbms_lob.append (retVal, '</tbody></table>');
        -- B_9 / F_3 (CS_1)
        dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                 || LABEL_VALUE ('عدد البوالص المجيرة للفترة:', v_serial_no) || '</td></tr></tbody></table>');
""")

# ----------------------------------------------------------------------------- spss8198 (report screen SPSS8198)
# Delivery orders of the user port issued in a period and not declared (Q_1, DISTINCT agent / DO / date / owner), one
# flat table (G_agnt_arbc_name), Portrait. The Arabic boilerplate of the XML export is lost (encoding): headings from
# the column names (spec D5).
SPSS8198_HEADINGS = ('م', 'رقم إذن التسليم', 'تاريخ الإذن', 'اسم المالك', 'الوكيل الملاحي')
SPSS8198 = dict(
    name='SPSS8198', folder='SPSS8198', file='SPSS8198.xml', date='2026-12-09',
    query='Q_1 (VSSL_BLS, VSSL_MFSTS, BL_OWNERS, SHPG_AGNTS, SEA_DLVY_ORDERS, SEA_DLVY_ITEMS) + V_TITLE / CS_COUNT_ALL',
    title='تقرير اذون التسليم عن فترة محددة',
    caller='page 8198 through SPSS8198.PRINT_SPSS8198_ARD (ardpdf link; plsql/SPSS8198/spss8198_body.sql).',
    params=[('P_CURR_PORT_CD', 'جمرك المستخدم (SDO.PORT_CD)'),
            ('START_DT', "من تاريخ هجري 'YYYY-MM-MI'"),
            ('END_DT', "إلى تاريخ هجري 'YYYY-MM-MI'"),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير')],
    notes=['الفلتر زي Q_1 بالحرف: SDO.PORT_CD = الجمرك، DO_ISS_DT في الفترة (باليوم YYYY-MM-MI - spec D3)، DCLTN_ISN و '
           'STATS_DCLTN_ISN فاضيين، DO_STA_CD IN (1, 2, 4)؛ DISTINCT و ORDER BY DO_ISS_DT, DO_NBR زي الأصل.',
           'م = عداد السطور؛ الإجمالي = CS_COUNT_ALL (count DO_NBR على مستوى التقرير). V_TITLE = الفترة تحت العنوان.',
           'نصوص الـ boilerplate في الـ XML بايظة (encoding): العناوين من أسماء الأعمدة - spec D5.'],
    decls=impr.PORT_NAME_TRIGGER_DECL,
    layout=['Layout of SPSS8198.rdf (Portrait, right to left):',
            '  margin : port name (DESNAME / V_PORT_NAME), title P_MODULE_NAME + V_TITLE (period), footer رقم التقرير + page',
            '  G_agnt_arbc_name (row): ' + ', '.join(SPSS8198_HEADINGS),
            '  total : CS_COUNT_ALL'],
    formulas=impr.PORT_NAME_TRIGGER,
    vars=r"""        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_start_dt             DATE := TO_DATE (P_PARAMETER2, 'YYYY-MM-MI');
        v_end_dt               DATE := TO_DATE (P_PARAMETER3, 'YYYY-MM-MI');
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER4;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER5;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_title                VARCHAR2 (250);   -- V_TITLE
        v_counter              NUMBER := 0;      -- CS_COUNT_ALL
""",
    init=r"""
        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        IF v_start_dt IS NOT NULL THEN   -- V_TITLEFormula
            v_title := ' خلال الفترة من : ' || TO_CHAR (v_start_dt, 'MI-MM-YYYY') || ' إلى : ' || TO_CHAR (v_end_dt, 'MI-MM-YYYY');
        END IF;
""",
    header=impr.standard_header(subtitle='v_title'),
    data=r"""
        dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>""" + '</th><th>'.join(SPSS8198_HEADINGS) + r"""</th></tr></thead><tbody>');
        -- Q_1 من الـ RDF، نفس الـ FROM / WHERE / ORDER BY
        FOR q IN (SELECT DISTINCT SHPA.AGNT_ARBC_NAME AGNT_ARBC_NAME, SDO.DO_NBR DO_NBR, SDO.DO_ISS_DT DO_ISS_DT,
                         BO.OWNER_NAME OWNER_NAME
                    FROM VSSL_BLS VB, VSSL_MFSTS VM, BL_OWNERS BO, SHPG_AGNTS SHPA, SEA_DLVY_ORDERS SDO, SEA_DLVY_ITEMS SDI
                   WHERE VM.PORT_CD = VB.PORT_CD AND VM.MFST_TYPE = VB.MFST_TYPE AND VM.MFST_NBR = VB.MFST_NBR AND
                         VM.MFST_DT = VB.MFST_DT AND VM.PORT_CD = BO.PORT_CD AND VM.MFST_TYPE = BO.MFST_TYPE AND
                         VM.MFST_NBR = BO.MFST_NBR AND VM.MFST_DT = BO.MFST_DT AND BO.PORT_CD = VB.PORT_CD AND
                         BO.MFST_TYPE = VB.MFST_TYPE AND BO.MFST_NBR = VB.MFST_NBR AND BO.MFST_DT = VB.MFST_DT AND
                         BO.OWNER_NBR = VB.OWNER_NBR AND SHPA.SHPG_AGNT_NBR = VB.SHPG_AGNT_NBR AND
                         SHPA.SHPG_AGNT_NBR = VM.SHPG_AGNT_NBR AND VM.PORT_CD = SDO.MFST_PORT_CD AND
                         VM.MFST_TYPE = SDO.MFST_TYPE AND VM.MFST_NBR = SDO.MFST_NBR AND VM.MFST_DT = SDO.MFST_DT AND
                         BO.PORT_CD = SDO.MFST_PORT_CD AND BO.MFST_TYPE = SDO.MFST_TYPE AND BO.MFST_NBR = SDO.MFST_NBR AND
                         BO.MFST_DT = SDO.MFST_DT AND BO.OWNER_NBR = SDO.OWNER_NBR AND
                         SHPA.SHPG_AGNT_NBR = SDO.SHPG_AGNT_NBR AND
                         SDI.PORT_CD = SDO.MFST_PORT_CD AND SDI.MFST_TYPE = SDO.MFST_TYPE AND
                         SDI.MFST_NBR = SDO.MFST_NBR AND SDI.MFST_DT = SDO.MFST_DT AND
                         SDO.PORT_CD = v_p_curr_port_cd AND
                         TO_CHAR (SDO.DO_ISS_DT, 'YYYY-MM-MI') BETWEEN TO_CHAR (v_start_dt, 'YYYY-MM-MI')
                                                                   AND TO_CHAR (v_end_dt, 'YYYY-MM-MI') AND
                         SDO.DCLTN_ISN IS NULL AND SDO.STATS_DCLTN_ISN IS NULL AND SDO.DO_STA_CD IN (1, 2, 4)
                   ORDER BY SDO.DO_ISS_DT, SDO.DO_NBR)
        LOOP
            v_counter := v_counter + 1;
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (v_counter) || HTML_CELL (q.DO_NBR)
                                     || HTML_CELL (TO_CHAR (q.DO_ISS_DT, 'MI-MM-YYYY'))
                                     || HTML_CELL (q.OWNER_NAME, 'text-align:right;')
                                     || HTML_CELL (q.AGNT_ARBC_NAME, 'text-align:right;') || '</tr>');
        END LOOP;
        dbms_lob.append (retVal, '</tbody></table>');
        -- F_3 (CS_COUNT_ALL)
        dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                 || LABEL_VALUE ('الإجمالي:', v_counter) || '</td></tr></tbody></table>');
""")

# ----------------------------------------------------------------------------- spss8220 (report screen SPSS8220)
# Transferred BL items of a shipping agent / owner on transfer voyages (CG$Q_TRNFR_ITEMS), groups voyage (CG$G_G2) ->
# vessel manifest (G_AGNT_ARBC_NAME) -> BL (G_BL_SEQ2) -> items (CG$G_G1). The period / voyage day / source port filter
# of the RDF is the format trigger R_CG$G_G2 (voyage frame suppressed): here it is in the WHERE. Labels read from the
# XML as WINDOWS-1256.
SPSS8220_ITEM_HEADINGS = ('العلامة المميزة/الشاسيه', 'علامة الحاوية', 'وصف الصنف', 'الكمية المنقولة', 'نوع الطرد',
                          'الوزن المنقول')
SPSS8220 = dict(
    name='SPSS8220', folder='SPSS8220', file='SPSS8220.xml', date='2026-12-09',
    query='CG$Q_TRNFR_ITEMS (SHPMTS_TRNFR_ITEMS, VSSL_BL_ITEMS, VSSL_BLS, BL_OWNERS (+), PKG_TYPES, VSSL_CNTNRS (+), '
          'SHPMTS_TRNFR_MFSTS, VSSL_MFSTS, SHIPS, SHPG_AGNTS, SHPMTS_TRNFR_LETRS, SD_PORTS x2, CG_REF_CODES (+))',
    title='تقرير بوالص وكيل شحن أو مالك محدد على رحلة نقل',
    caller='page 8220 through SPSS8220.PRINT_SPSS8220_ARD (ardpdf link; plsql/SPSS8220/spss8220_body.sql).',
    params=[('P_CURR_PORT_CD', 'جمرك المصدر (P_PORT_CD في الشاشة)'),
            ('FLAG_DT', '0 = فترة، 1 = يوم الرحلة'),
            ('START_DT', "بداية الفترة 'YYYY-MM-MI'"),
            ('END_DT', "نهاية الفترة 'YYYY-MM-MI'"),
            ('P_VYG_DT', "تاريخ الرحلة 'YYYY-MM-MI'"),
            ('P_VYG_NBR', 'رقم الرحلة'),
            ('P_OWNER_NAME', "اسم المالك '%name%' (LIKE)"),
            ('P_SHPG_AGNT_NBR', 'رقم وكيل الشحن'),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير')],
    notes=['الـ WHERE زي CG$Q_TRNFR_ITEMS بالحرف (رقم الرحلة، وكيل الشحن، OWNER_NAME LIKE)؛ فلتر التاريخ في الـ query '
           'متعلق (commented) والـ RDF بيخفي frame الرحلة بالـ format trigger R_CG$G_G2 (جمرك المصدر <> P_CURR_PORT_CD، '
           'FLAG_DT 1 يوم الرحلة، FLAG_DT 0 الفترة): هنا نفس الشروط في الـ WHERE.',
           "P_OWNER_NAME بييجي '%name%' زي الفورم: لو المالك فاضي '%%' بيستبعد البوالص اللي من غير مالك (زي الأصل).",
           'الترتيب: الـ RDF ORDER BY VYG_DT2 بس؛ هنا اتزود مفاتيح الجروبات (الرحلة، مانفيست النقل، البوليصة، الصنف) '
           'عشان الـ breaks - spec D6.',
           'V_PORT_NAME (ميناء الشحن بالعربي من FORIEGN_PORTS) معروض تحت «دوله الشحن» زي الـ layout.'],
    decls=impr.PORT_NAME_TRIGGER_DECL
          + "    FUNCTION V_DATEFormula (START_DT DATE, END_DT DATE) RETURN VARCHAR2;\n"
          + "    FUNCTION V_PORT_NAMEFormula (VB_FRGN_PORT_CD VARCHAR2, VB_CTRY_CD VARCHAR2, FRGN_PORT_TYPE_CD VARCHAR2) RETURN VARCHAR2;\n",
    layout=['Layout of SPSS8220.rdf (right to left):',
            '  margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name, title P_MODULE_NAME, V_DATE,',
            '           footer رقم التقرير + page',
            '  CG$G_G2 (voyage): جمرك المصدر, جمرك الوصول, الرحلة, تاريخها, خطاب التحويل, تاريخه, تاريخ الوصول, تاريخ التفريغ',
            '  G_AGNT_ARBC_NAME (vessel manifest): الوكيل الملاحي, مانفيست الباخرة, تاريخه, مانفيست النقل, تاريخه, الباخرة,',
            '           رقم رحلة الباخرة, تاريخ الوصول للميناء, تاريخ تفريغ الباخرة',
            '  G_BL_SEQ2 (BL): مسلسل البوليصة, الرقم الأصلي, مالك البوليصة, رقم وكيل الشحن, الارسالية, دوله الشحن, ميناء الشحن',
            '  CG$G_G1 (items): ' + ', '.join(SPSS8220_ITEM_HEADINGS)],
    formulas=impr.PORT_NAME_TRIGGER + r"""
    -- V_DATEFormula من الـ RDF: نص الفترة
    function V_DATEFormula (START_DT DATE, END_DT DATE) return VARCHAR2 is
    CH VARCHAR2(100);
    begin
        IF V_DATEFormula.START_DT IS NOT NULL AND V_DATEFormula.END_DT IS NOT NULL THEN
      	 CH:=CH||' خلال الفترة ' ||' من : '||
      	  TO_CHAR(V_DATEFormula.START_DT,'MI-MM-RRRR')||' إلى : '||TO_CHAR(V_DATEFormula.END_DT,'MI-MM-RRRR');
      END IF;
      	RETURN(CH);
    end;

    -- V_PORT_NAMEFormula من الـ RDF: اسم ميناء الشحن بالعربي
    function V_PORT_NAMEFormula (VB_FRGN_PORT_CD VARCHAR2, VB_CTRY_CD VARCHAR2, FRGN_PORT_TYPE_CD VARCHAR2) return VARCHAR2 is
    V_NAME VARCHAR2(200);
    begin
      SELECT PORT_ARBC_NAME
      INTO   V_NAME
      FROM   FORIEGN_PORTS
      WHERE  PORT_CD      = V_PORT_NAMEFormula.VB_FRGN_PORT_CD
      AND    CTRY_CD      = V_PORT_NAMEFormula.VB_CTRY_CD
      AND    PORT_TYPE_CD = V_PORT_NAMEFormula.FRGN_PORT_TYPE_CD;
      RETURN (V_NAME);
    EXCEPTION
    	WHEN NO_DATA_FOUND THEN
    	RETURN (NULL);
    end;
""",
    vars=r"""        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_flag_dt              VARCHAR2 (10) := TRIM (P_PARAMETER2);
        v_start_dt             DATE := TO_DATE (P_PARAMETER3, 'YYYY-MM-MI');
        v_end_dt               DATE := TO_DATE (P_PARAMETER4, 'YYYY-MM-MI');
        v_p_vyg_dt             DATE := TO_DATE (P_PARAMETER5, 'YYYY-MM-MI');
        v_p_vyg_nbr            VARCHAR2 (100) := TRIM (P_PARAMETER6);
        v_p_owner_name         VARCHAR2 (4000) := P_PARAMETER7;
        v_p_shpg_agnt_nbr      VARCHAR2 (100) := TRIM (P_PARAMETER8);
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER9;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER10;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_prev_vyg             VARCHAR2 (4000);  -- CG$G_G2 اللي فات (break)
        v_prev_mfst            VARCHAR2 (4000);  -- G_AGNT_ARBC_NAME اللي فات
        v_prev_bl              VARCHAR2 (4000);  -- G_BL_SEQ2 اللي فات
        v_key                  VARCHAR2 (4000);
""",
    init="\n        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);\n",
    header=impr.standard_header(subtitle='V_DATEFormula (v_start_dt, v_end_dt)'),
    data=r"""
        -- CG$Q_TRNFR_ITEMS من الـ RDF، نفس الـ FROM / WHERE + شروط الـ format trigger R_CG$G_G2
        FOR q IN (SELECT L_SDP.PORT_NAME SDP_PORT_NAME2, SDP.PORT_NAME SDP_PORT_NAME, STL.VYG_NBR VYG_NBR3,
                         STL.VYG_DT VYG_DT2, STL.TRNF_LETR_NBR TRNF_LETR_NBR, STL.LETR_SUB_NBR LETR_SUB_NBR,
                         STL.TRNF_LETR_DT TRNF_LETR_DT, STL.VYG_ARVL_DT VYG_ARVL_DT, STL.VYG_UNLD_DT VYG_UNLD_DT,
                         TVM.VYG_MFST_NBR VYG_MFST_NBR2, TVM.VYG_MFST_DT VYG_MFST_DT2, TVM.VSSL_MFST_NBR VSSL_MFST_NBR2,
                         TVM.VSSL_MFST_DT VSSL_MFST_DT2, SHAG.AGNT_ARBC_NAME AGNT_ARBC_NAME,
                         SHP.VSSL_ARBC_NAME VSSL_ARBC_NAME2, VM.VYG_NBR VYG_NBR, VM.ARRVL_DT ARRVL_DT,
                         VM.UNLD_DT VM_UNLD_DT, STI.BL_SEQ BL_SEQ2, VB.BL_NBR BL_NBR, L_BO.OWNER_NAME L_BO_OWNER_NAME,
                         CG.RV_MEANING SHPMT_TYPE_CD2M, VB.SHPG_AGNT_NBR VB_SHPG_AGNT_NBR, STI.TRNFR_QTY TRNFR_QTY,
                         L_PT.PKG_TYPE_DESC L_PT_PKG_TYPE_DESC, STI.TRNFR_WT TRNFR_WT, VC.CNTNR_MRK CNTNR_MRK,
                         VBI.ITEM_MARK VBI_ITEM_MARK, VBI.ITEM_GDS_DESC VBI_ITEM_GDS_DESC,
                         VB.FRGN_PORT_CD VB_FRGN_PORT_CD, VB.CTRY_CD VB_CTRY_CD, VB.FRGN_PORT_TYPE_CD FRGN_PORT_TYPE_CD
                    FROM CG_REF_CODES CG, SD_PORTS SDP, SD_PORTS L_SDP, SHPMTS_TRNFR_LETRS STL, SHPG_AGNTS SHAG,
                         SHIPS SHP, VSSL_MFSTS VM, SHPMTS_TRNFR_MFSTS TVM, VSSL_CNTNRS VC, PKG_TYPES L_PT,
                         BL_OWNERS L_BO, VSSL_BLS VB, VSSL_BL_ITEMS VBI, SHPMTS_TRNFR_ITEMS STI
                   WHERE STI.SRCE_PORT_CD = VBI.PORT_CD AND STI.MFST_TYPE = VBI.MFST_TYPE AND
                         STI.VSSL_MFST_NBR = VBI.MFST_NBR AND STI.VSSL_MFST_DT = VBI.MFST_DT AND
                         STI.BL_SEQ = VBI.BL_SEQ AND STI.BL_ITEM_SEQ = VBI.ITEM_SEQ AND
                         VBI.PORT_CD = VB.PORT_CD AND VBI.MFST_TYPE = VB.MFST_TYPE AND VBI.MFST_NBR = VB.MFST_NBR AND
                         VBI.MFST_DT = VB.MFST_DT AND VBI.BL_SEQ = VB.BL_SEQ AND
                         VB.PORT_CD = L_BO.PORT_CD (+) AND VB.MFST_TYPE = L_BO.MFST_TYPE (+) AND
                         VB.MFST_NBR = L_BO.MFST_NBR (+) AND VB.MFST_DT = L_BO.MFST_DT (+) AND
                         VB.OWNER_NBR = L_BO.OWNER_NBR (+) AND
                         VBI.PKG_TYPE_CD = L_PT.PKG_TYPE_CD AND
                         VBI.PORT_CD = VC.PORT_CD (+) AND VBI.MFST_TYPE = VC.MFST_TYPE (+) AND
                         VBI.MFST_NBR = VC.MFST_NBR (+) AND VBI.MFST_DT = VC.MFST_DT (+) AND
                         VBI.CNTNR_SEQ = VC.CNTNR_SEQ (+) AND
                         STI.SRCE_PORT_CD = TVM.SRCE_PORT_CD AND STI.VYG_MFST_NBR = TVM.VYG_MFST_NBR AND
                         STI.VYG_MFST_DT = TVM.VYG_MFST_DT AND
                         TVM.SRCE_PORT_CD = VM.PORT_CD AND TVM.VSSL_MFST_TYPE = VM.MFST_TYPE AND
                         TVM.VSSL_MFST_NBR = VM.MFST_NBR AND TVM.VSSL_MFST_DT = VM.MFST_DT AND
                         VM.PORT_CD = SHP.PORT_CD AND VM.SHIP_CD = SHP.SHIP_CD AND
                         VM.SHPG_AGNT_NBR = SHAG.SHPG_AGNT_NBR AND TVM.SRCE_PORT_CD = STL.SRCE_PORT_CD AND
                         TVM.VYG_NBR = STL.VYG_NBR AND TVM.VYG_DT = STL.VYG_DT AND
                         STL.SRCE_PORT_CD = L_SDP.PORT_CD AND STL.DEST_PORT_CD = SDP.PORT_CD AND
                         CG.RV_DOMAIN (+) = 'SHPMT_TYPE' AND CG.RV_LOW_VALUE (+) = VB.SHPMT_TYPE_CD AND
                         (STL.VYG_NBR = v_p_vyg_nbr OR v_p_vyg_nbr IS NULL) AND
                         (VB.SHPG_AGNT_NBR = v_p_shpg_agnt_nbr OR v_p_shpg_agnt_nbr IS NULL) AND
                         (L_BO.OWNER_NAME LIKE v_p_owner_name OR v_p_owner_name IS NULL) AND
                         -- R_CG$G_G2FormatTrigger
                         (STL.SRCE_PORT_CD = v_p_curr_port_cd OR v_p_curr_port_cd IS NULL) AND
                         (   (v_flag_dt = '1' AND TO_CHAR (STL.VYG_DT, 'YYYY-MM-MI') = TO_CHAR (v_p_vyg_dt, 'YYYY-MM-MI'))
                          OR (v_flag_dt = '0' AND TO_CHAR (STL.VYG_DT, 'YYYY-MM-MI') BETWEEN TO_CHAR (v_start_dt, 'YYYY-MM-MI')
                                                                                      AND TO_CHAR (v_end_dt, 'YYYY-MM-MI'))
                          OR (v_flag_dt IS NULL OR v_flag_dt NOT IN ('0', '1')))
                   ORDER BY STL.VYG_DT, STL.VYG_NBR, TVM.VYG_MFST_NBR, TVM.VYG_MFST_DT, STI.MFST_TYPE, TVM.VSSL_MFST_NBR,
                            TVM.VSSL_MFST_DT, STI.BL_SEQ, STI.BL_ITEM_SEQ)
        LOOP
            -- CG$G_G2 (voyage)
            v_key := q.VYG_NBR3 || '|' || TO_CHAR (q.VYG_DT2, 'YYYYMMDDHH24MISS');
            IF v_prev_vyg IS NULL OR v_prev_vyg <> v_key THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_vyg := v_key;
                v_prev_mfst := NULL;
                v_prev_bl := NULL;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:2px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('جمرك المصدر :', q.SDP_PORT_NAME2) || '</td><td>'
                                         || LABEL_VALUE ('جمرك الوصول :', q.SDP_PORT_NAME) || '</td><td>'
                                         || LABEL_VALUE ('الرحلة :', q.VYG_NBR3) || '</td><td>'
                                         || LABEL_VALUE ('تاريخها :', TO_CHAR (q.VYG_DT2, 'MI-MM-RRRR')) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('خطاب التحويل :', q.TRNF_LETR_NBR || '/' || q.LETR_SUB_NBR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخه :', TO_CHAR (q.TRNF_LETR_DT, 'MI-MM-RRRR')) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ الوصول :', TO_CHAR (q.VYG_ARVL_DT, 'MI-MM-RRRR')) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ التفريغ :', TO_CHAR (q.VYG_UNLD_DT, 'MI-MM-RRRR'))
                                         || '</td></tr></tbody></table>');
            END IF;
            -- G_AGNT_ARBC_NAME (vessel manifest of the transfer manifest)
            v_key := v_prev_vyg || '|' || q.VYG_MFST_NBR2 || '|' || TO_CHAR (q.VYG_MFST_DT2, 'YYYYMMDDHH24MISS')
                     || '|' || q.VSSL_MFST_NBR2 || '|' || TO_CHAR (q.VSSL_MFST_DT2, 'YYYYMMDDHH24MISS');
            IF v_prev_mfst IS NULL OR v_prev_mfst <> v_key THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_mfst := v_key;
                v_prev_bl := NULL;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:1px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('الوكيل الملاحي :', q.AGNT_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('الباخرة :', q.VSSL_ARBC_NAME2) || '</td><td>'
                                         || LABEL_VALUE ('رقم رحلة الباخرة :', q.VYG_NBR) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('مانفيست الباخرة :', q.VSSL_MFST_NBR2) || '</td><td>'
                                         || LABEL_VALUE ('تاريخه :', TO_CHAR (q.VSSL_MFST_DT2, 'MI-MM-RRRR')) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ الوصول للميناء :', TO_CHAR (q.ARRVL_DT, 'MI-MM-RRRR')) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('مانفيست النقل :', q.VYG_MFST_NBR2) || '</td><td>'
                                         || LABEL_VALUE ('تاريخه :', TO_CHAR (q.VYG_MFST_DT2, 'MI-MM-RRRR')) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ تفريغ الباخرة :', TO_CHAR (q.VM_UNLD_DT, 'MI-MM-RRRR'))
                                         || '</td></tr></tbody></table>');
            END IF;
            -- G_BL_SEQ2 (BL) + header of the items table
            v_key := v_prev_mfst || '|' || q.BL_SEQ2;
            IF v_prev_bl IS NULL OR v_prev_bl <> v_key THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_bl := v_key;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                         || LABEL_VALUE ('مسلسل البوليصة :', q.BL_SEQ2) || '</td><td>'
                                         || LABEL_VALUE ('الرقم الأصلي للبوليصة :', q.BL_NBR) || '</td><td>'
                                         || LABEL_VALUE ('مالك البوليصة :', q.L_BO_OWNER_NAME) || '</td><td>'
                                         || LABEL_VALUE ('رقم وكيل الشحن :', q.VB_SHPG_AGNT_NBR) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('الارسالية :', q.SHPMT_TYPE_CD2M) || '</td><td>'
                                         || LABEL_VALUE ('دوله الشحن :', V_PORT_NAMEFormula (q.VB_FRGN_PORT_CD, q.VB_CTRY_CD, q.FRGN_PORT_TYPE_CD)) || '</td><td colspan="2">'
                                         || LABEL_VALUE ('ميناء الشحن :', q.VB_FRGN_PORT_CD) || '</td></tr></tbody></table>');
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>""" + '</th><th>'.join(SPSS8220_ITEM_HEADINGS) + r"""</th></tr></thead><tbody>');
            END IF;
            -- CG$G_G1 (one transferred item)
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.VBI_ITEM_MARK) || HTML_CELL (q.CNTNR_MRK)
                                     || HTML_CELL (q.VBI_ITEM_GDS_DESC, 'text-align:right;') || HTML_CELL (q.TRNFR_QTY)
                                     || HTML_CELL (q.L_PT_PKG_TYPE_DESC, 'text-align:right;') || HTML_CELL (q.TRNFR_WT) || '</tr>');
        END LOOP;
        IF v_prev_bl IS NOT NULL THEN
            dbms_lob.append (retVal, '</tbody></table>');
        END IF;
""")

# ----------------------------------------------------------------------------- SPSS8230 / SPSS8280 (report screen SPSS8230)
# Form SPSS8230 runs SPSS8230.rdf (REPORT_TYPE 1, detailed) or SPSS8280.rdf (REPORT_TYPE 2, summary) with the same
# parameters. The lexical P_ADD_WHERE (voyage day or period on TVM.VYG_DT) is written here as FLAG_DT / dates in the
# WHERE. Both packages take the same 12 parameters (SPSS8230.PRINT_SPSS8230_ARD / PRINT_SPSS8280_ARD).
SPSS8230_PARAMS = [('P_CURR_PORT_CD2', 'جمرك المصدر (P_PORT_CD في الشاشة أو جمرك المستخدم)'),
                   ('FLAG_DT', '0 = فترة، 1 = يوم الرحلة'),
                   ('START_DT', "بداية الفترة 'YYYY-MM-MI'"),
                   ('END_DT', "نهاية الفترة 'YYYY-MM-MI'"),
                   ('P_VYG_DT', "تاريخ الرحلة 'YYYY-MM-MI'"),
                   ('P_VYG_NBR', 'رقم الرحلة'),
                   ('P_SHPG_AGNT_NBR', 'رقم وكيل الشحن'),
                   ('P_CNTNR_TYPE_CD', '1 = عشرين قدم، 2 = أربعين قدم، فاضي = الجميع'),
                   ('P_SHPMT_TYPE_CD', 'نوع الإرسالية (CNTNR_SHPMT_TYPE)'),
                   ('P_CURR_PORT_CD', 'جمرك المستخدم (اسم الجمرك في الهيدر بس)'),
                   ('P_MODULE_NAME', 'عنوان التقرير'),
                   ('P_REPORT_NO', 'رقم التقرير')]
SPSS8230_VARS = r"""        v_p_curr_port_cd2      VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_flag_dt              VARCHAR2 (10) := TRIM (P_PARAMETER2);
        v_start_dt             DATE := TO_DATE (P_PARAMETER3, 'YYYY-MM-MI');
        v_end_dt               DATE := TO_DATE (P_PARAMETER4, 'YYYY-MM-MI');
        v_p_vyg_dt             DATE := TO_DATE (P_PARAMETER5, 'YYYY-MM-MI');
        v_p_vyg_nbr            VARCHAR2 (100) := TRIM (P_PARAMETER6);
        v_p_shpg_agnt_nbr      VARCHAR2 (100) := TRIM (P_PARAMETER7);
        v_p_cntnr_type_cd      VARCHAR2 (10) := TRIM (P_PARAMETER8);
        v_p_shpmt_type_cd      VARCHAR2 (100) := TRIM (P_PARAMETER9);
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER10);
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER11;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER12;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
"""
SPSS8230_V_NAME = r"""
    -- V_NAMEFormula من الـ RDF: نص الفترة
    function V_NAMEFormula (START_DT DATE, END_DT DATE) return VARCHAR2 is
    begin
      IF V_NAMEFormula.START_DT IS NOT NULL THEN
      	RETURN (' خلال الفترة من تاريخ '||TO_CHAR(V_NAMEFormula.START_DT,'MI-MM-YYYY') || '  الى تاريخ '||TO_CHAR(V_NAMEFormula.END_DT,'MI-MM-YYYY'));
      ELSE
      	RETURN(NULL);
      END IF;
    end;
"""
SPSS8230_V_NAME_DECL = "    FUNCTION V_NAMEFormula (START_DT DATE, END_DT DATE) RETURN VARCHAR2;\n"
# &P_ADD_WHERE + port / voyage / agent / container type / shipment type of the RDF WHERE
SPSS8230_FILTERS = r"""TVM.SRCE_PORT_CD = v_p_curr_port_cd2 AND
                         (TVM.VYG_NBR = v_p_vyg_nbr OR v_p_vyg_nbr IS NULL) AND
                         (VC.SHPMT_TYPE_CD = v_p_shpmt_type_cd OR v_p_shpmt_type_cd IS NULL) AND
                         (   (v_p_cntnr_type_cd = '1' AND VC.CNTNR_TYPE_CD IN (11, 14, 21, 22, 23, 24, 33))
                          OR (v_p_cntnr_type_cd = '2' AND VC.CNTNR_TYPE_CD IN (12, 15, 25, 26, 27, 28, 29, 30, 31))
                          OR v_p_cntnr_type_cd IS NULL) AND
                         -- &P_ADD_WHERE (CHECK_VAL)
                         (   (v_flag_dt = '1' AND TO_CHAR (TVM.VYG_DT, 'YYYY-MM-MI') = TO_CHAR (v_p_vyg_dt, 'YYYY-MM-MI'))
                          OR (v_flag_dt = '0' AND TO_CHAR (TVM.VYG_DT, 'YYYY-MM-MI') >= TO_CHAR (v_start_dt, 'YYYY-MM-MI')
                                              AND TO_CHAR (TVM.VYG_DT, 'YYYY-MM-MI') <= TO_CHAR (v_end_dt, 'YYYY-MM-MI')))"""
SPSS8230_ITEM_HEADINGS = ('العلامة المميزة/الشاسيه', 'علامة الحاوية', 'وصف الصنف', 'الكمية المنقولة', 'نوع الطرد',
                          'الوزن المنقول')
SPSS8230 = dict(
    name='SPSS8230', folder='SPSS8230', file='SPSS8230.xml', date='2026-12-09',
    query='CG$Q_TRNFR_ITEMS (SHPMTS_TRNFR_ITEMS, VSSL_BL_ITEMS, VSSL_BLS, BL_OWNERS (+), PKG_TYPES, VSSL_CNTNRS, '
          'SHPMTS_TRNFR_MFSTS, VSSL_MFSTS, SHIPS, SHPG_AGNTS, SHPMTS_TRNFR_LETRS, SD_PORTS x2, COUNTRIES, FORIEGN_PORTS, '
          'CG_REF_CODES (+)) + &P_ADD_WHERE',
    title='تقرير الحاويات الموجودة على رحلة نقل',
    caller='page 8230 (REPORT_TYPE 1 = تفصيلي) through SPSS8230.PRINT_SPSS8230_ARD (ardpdf link; '
           'plsql/SPSS8230/spss8230_body.sql).',
    params=SPSS8230_PARAMS,
    notes=['الـ WHERE زي CG$Q_TRNFR_ITEMS بالحرف؛ الـ lexical &P_ADD_WHERE (يوم الرحلة أو الفترة على TVM.VYG_DT) '
           'اتكتب شرط بالـ FLAG_DT والتواريخ.',
           'VSSL_CNTNRS / COUNTRIES / FORIEGN_PORTS join عادي (مش outer) زي الأصل: صنف من غير حاوية أو بوليصة من غير '
           'ميناء شحن معروف مش بيظهر.',
           'الترتيب: الـ RDF ORDER BY VYG_DT2 بس؛ هنا اتزود مفاتيح الجروبات عشان الـ breaks (زي SPSS8220_ARD).'],
    decls=SPSS8170_PORT_NAME_DECL + SPSS8230_V_NAME_DECL,
    layout=['Layout of SPSS8230.rdf (right to left), the same frames as SPSS8220.rdf:',
            '  margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name, title P_MODULE_NAME, V_NAME,',
            '           footer رقم التقرير + page',
            '  CG$G_G2 (voyage): جمرك المصدر, جمرك الوصول, الرحلة, تاريخها, خطاب التحويل, تاريخه, تاريخ الوصول, تاريخ التفريغ',
            '  G_AGNT_ARBC_NAME (vessel manifest): الوكيل الملاحي, الباخرة, رقم رحلة الباخرة, مانفيست الباخرة, تاريخه,',
            '           تاريخ الوصول للميناء, مانفيست النقل, تاريخه, تاريخ تفريغ الباخرة',
            '  G_BL_SEQ2 (BL): مسلسل البوليصة, الرقم الأصلي, اسم مالك البوليصة, رقم وكيل الشحن, الارسالية, دولة الشحن, ميناء الشحن',
            '  CG$G_G1 (items): ' + ', '.join(SPSS8230_ITEM_HEADINGS)],
    formulas=SPSS8170_PORT_NAME + SPSS8230_V_NAME,
    vars=SPSS8230_VARS + r"""        v_prev_vyg             VARCHAR2 (4000);  -- CG$G_G2 اللي فات (break)
        v_prev_mfst            VARCHAR2 (4000);  -- G_AGNT_ARBC_NAME اللي فات
        v_prev_bl              VARCHAR2 (4000);  -- G_BL_SEQ2 اللي فات
        v_key                  VARCHAR2 (4000);
""",
    init="\n        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);\n",
    header=impr.standard_header(subtitle='V_NAMEFormula (v_start_dt, v_end_dt)'),
    data=r"""
        -- CG$Q_TRNFR_ITEMS من الـ RDF، نفس الـ FROM / WHERE + &P_ADD_WHERE
        FOR q IN (SELECT L_SDP.PORT_NAME SDP_PORT_NAME2, SDP.PORT_NAME SDP_PORT_NAME, STL.SRCE_PORT_CD SRCE_PORT_CD22,
                         STL.VYG_NBR VYG_NBR3, STL.VYG_DT VYG_DT2, STL.TRNF_LETR_NBR TRNF_LETR_NBR,
                         STL.LETR_SUB_NBR LETR_SUB_NBR, STL.TRNF_LETR_DT TRNF_LETR_DT, STL.VYG_ARVL_DT VYG_ARVL_DT,
                         STL.VYG_UNLD_DT VYG_UNLD_DT, TVM.VYG_MFST_NBR VYG_MFST_NBR2, TVM.VYG_MFST_DT VYG_MFST_DT2,
                         TVM.VSSL_MFST_NBR VSSL_MFST_NBR2, TVM.VSSL_MFST_DT VSSL_MFST_DT2, SHAG.AGNT_ARBC_NAME AGNT_ARBC_NAME,
                         SHP.VSSL_ARBC_NAME VSSL_ARBC_NAME2, VM.VYG_NBR VYG_NBR, VM.ARRVL_DT ARRVL_DT,
                         VM.UNLD_DT VM_UNLD_DT, STI.BL_SEQ BL_SEQ2, VB.BL_NBR BL_NBR, L_BO.OWNER_NAME L_BO_OWNER_NAME,
                         CG.RV_MEANING SHPMT_TYPE_CD2M, VB.SHPG_AGNT_NBR VB_SHPG_AGNT_NBR, STI.TRNFR_QTY TRNFR_QTY,
                         L_PT.PKG_TYPE_DESC L_PT_PKG_TYPE_DESC, STI.TRNFR_WT TRNFR_WT, VC.CNTNR_MRK CNTNR_MRK,
                         VBI.ITEM_MARK VBI_ITEM_MARK, '  ' || VBI.ITEM_GDS_DESC VBI_ITEM_GDS_DESC,
                         L_CTRY.CRTY_ARBC_NAME L_CTRY_CRTY_ARBC_NAME, L_FP.PORT_ENG_NAME L_FP_PORT_ENG_NAME
                    FROM CG_REF_CODES CG, SD_PORTS SDP, SD_PORTS L_SDP, SHPMTS_TRNFR_LETRS STL, SHPG_AGNTS SHAG,
                         SHIPS SHP, VSSL_MFSTS VM, SHPMTS_TRNFR_MFSTS TVM, VSSL_CNTNRS VC, PKG_TYPES L_PT,
                         BL_OWNERS L_BO, VSSL_BLS VB, VSSL_BL_ITEMS VBI, SHPMTS_TRNFR_ITEMS STI, COUNTRIES L_CTRY,
                         FORIEGN_PORTS L_FP
                   WHERE STI.SRCE_PORT_CD = VBI.PORT_CD AND STI.MFST_TYPE = VBI.MFST_TYPE AND
                         STI.VSSL_MFST_NBR = VBI.MFST_NBR AND STI.VSSL_MFST_DT = VBI.MFST_DT AND
                         STI.BL_SEQ = VBI.BL_SEQ AND STI.BL_ITEM_SEQ = VBI.ITEM_SEQ AND
                         VBI.PORT_CD = VB.PORT_CD AND VBI.MFST_TYPE = VB.MFST_TYPE AND VBI.MFST_NBR = VB.MFST_NBR AND
                         VBI.MFST_DT = VB.MFST_DT AND VBI.BL_SEQ = VB.BL_SEQ AND
                         VB.PORT_CD = L_BO.PORT_CD (+) AND VB.MFST_TYPE = L_BO.MFST_TYPE (+) AND
                         VB.MFST_NBR = L_BO.MFST_NBR (+) AND VB.MFST_DT = L_BO.MFST_DT (+) AND
                         VB.OWNER_NBR = L_BO.OWNER_NBR (+) AND
                         VB.CTRY_CD = L_FP.CTRY_CD AND VB.FRGN_PORT_CD = L_FP.PORT_CD AND
                         VB.FRGN_PORT_TYPE_CD = L_FP.PORT_TYPE_CD AND L_FP.CTRY_CD = L_CTRY.CTRY_CD AND
                         VBI.PKG_TYPE_CD = L_PT.PKG_TYPE_CD AND
                         VBI.PORT_CD = VC.PORT_CD AND VBI.MFST_TYPE = VC.MFST_TYPE AND VBI.MFST_NBR = VC.MFST_NBR AND
                         VBI.MFST_DT = VC.MFST_DT AND VBI.CNTNR_SEQ = VC.CNTNR_SEQ AND
                         STI.SRCE_PORT_CD = TVM.SRCE_PORT_CD AND STI.VYG_MFST_NBR = TVM.VYG_MFST_NBR AND
                         STI.VYG_MFST_DT = TVM.VYG_MFST_DT AND
                         VB.PORT_CD = VM.PORT_CD AND VB.MFST_TYPE = VM.MFST_TYPE AND VB.MFST_NBR = VM.MFST_NBR AND
                         VB.MFST_DT = VM.MFST_DT AND VM.PORT_CD = SHP.PORT_CD AND VM.SHIP_CD = SHP.SHIP_CD AND
                         VM.SHPG_AGNT_NBR = SHAG.SHPG_AGNT_NBR AND TVM.SRCE_PORT_CD = STL.SRCE_PORT_CD AND
                         TVM.VYG_NBR = STL.VYG_NBR AND TVM.VYG_DT = STL.VYG_DT AND
                         STL.SRCE_PORT_CD = L_SDP.PORT_CD AND STL.DEST_PORT_CD = SDP.PORT_CD AND
                         CG.RV_DOMAIN (+) = 'SHPMT_TYPE' AND CG.RV_LOW_VALUE (+) = VB.SHPMT_TYPE_CD AND
                         (VB.SHPG_AGNT_NBR = v_p_shpg_agnt_nbr OR v_p_shpg_agnt_nbr IS NULL) AND
                         """ + SPSS8230_FILTERS + r"""
                   ORDER BY STL.VYG_DT, STL.SRCE_PORT_CD, STL.VYG_NBR, TVM.VYG_MFST_NBR, TVM.VYG_MFST_DT, STI.MFST_TYPE,
                            TVM.VSSL_MFST_NBR, TVM.VSSL_MFST_DT, STI.BL_SEQ, STI.BL_ITEM_SEQ)
        LOOP
            -- CG$G_G2 (voyage)
            v_key := q.SRCE_PORT_CD22 || '|' || q.VYG_NBR3 || '|' || TO_CHAR (q.VYG_DT2, 'YYYYMMDDHH24MISS');
            IF v_prev_vyg IS NULL OR v_prev_vyg <> v_key THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_vyg := v_key;
                v_prev_mfst := NULL;
                v_prev_bl := NULL;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:2px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('جمرك المصدر :', q.SDP_PORT_NAME2) || '</td><td>'
                                         || LABEL_VALUE ('جمرك الوصول :', q.SDP_PORT_NAME) || '</td><td>'
                                         || LABEL_VALUE ('الرحلة :', q.VYG_NBR3) || '</td><td>'
                                         || LABEL_VALUE ('تاريخها :', TO_CHAR (q.VYG_DT2, 'MI-MM-RRRR')) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('خطاب التحويل :', q.TRNF_LETR_NBR || '/' || q.LETR_SUB_NBR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخه :', TO_CHAR (q.TRNF_LETR_DT, 'MI-MM-RRRR')) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ الوصول :', TO_CHAR (q.VYG_ARVL_DT, 'MI-MM-RRRR')) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ التفريغ :', TO_CHAR (q.VYG_UNLD_DT, 'MI-MM-RRRR'))
                                         || '</td></tr></tbody></table>');
            END IF;
            -- G_AGNT_ARBC_NAME (vessel manifest of the transfer manifest)
            v_key := v_prev_vyg || '|' || q.VYG_MFST_NBR2 || '|' || TO_CHAR (q.VYG_MFST_DT2, 'YYYYMMDDHH24MISS')
                     || '|' || q.VSSL_MFST_NBR2 || '|' || TO_CHAR (q.VSSL_MFST_DT2, 'YYYYMMDDHH24MISS');
            IF v_prev_mfst IS NULL OR v_prev_mfst <> v_key THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_mfst := v_key;
                v_prev_bl := NULL;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:1px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('الوكيل الملاحي :', q.AGNT_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('الباخرة :', q.VSSL_ARBC_NAME2) || '</td><td>'
                                         || LABEL_VALUE ('رقم رحلة الباخرة :', q.VYG_NBR) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('مانفيست الباخرة :', q.VSSL_MFST_NBR2) || '</td><td>'
                                         || LABEL_VALUE ('تاريخه :', TO_CHAR (q.VSSL_MFST_DT2, 'MI-MM-RRRR')) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ الوصول للميناء :', TO_CHAR (q.ARRVL_DT, 'MI-MM-RRRR')) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('مانفيست النقل :', q.VYG_MFST_NBR2) || '</td><td>'
                                         || LABEL_VALUE ('تاريخه :', TO_CHAR (q.VYG_MFST_DT2, 'MI-MM-RRRR')) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ تفريغ الباخرة :', TO_CHAR (q.VM_UNLD_DT, 'MI-MM-RRRR'))
                                         || '</td></tr></tbody></table>');
            END IF;
            -- G_BL_SEQ2 (BL) + header of the items table
            v_key := v_prev_mfst || '|' || q.BL_SEQ2;
            IF v_prev_bl IS NULL OR v_prev_bl <> v_key THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_bl := v_key;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                         || LABEL_VALUE ('مسلسل البوليصة :', q.BL_SEQ2) || '</td><td>'
                                         || LABEL_VALUE ('الرقم الأصلي للبوليصة :', q.BL_NBR) || '</td><td>'
                                         || LABEL_VALUE ('اسم مالك البوليصة :', q.L_BO_OWNER_NAME) || '</td><td>'
                                         || LABEL_VALUE ('رقم وكيل الشحن :', q.VB_SHPG_AGNT_NBR) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('الارسالية :', q.SHPMT_TYPE_CD2M) || '</td><td>'
                                         || LABEL_VALUE ('دولة الشحن :', q.L_CTRY_CRTY_ARBC_NAME) || '</td><td colspan="2">'
                                         || LABEL_VALUE ('ميناء الشحن :', q.L_FP_PORT_ENG_NAME) || '</td></tr></tbody></table>');
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>""" + '</th><th>'.join(SPSS8230_ITEM_HEADINGS) + r"""</th></tr></thead><tbody>');
            END IF;
            -- CG$G_G1 (one transferred item)
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.VBI_ITEM_MARK) || HTML_CELL (q.CNTNR_MRK)
                                     || HTML_CELL (q.VBI_ITEM_GDS_DESC, 'text-align:right;') || HTML_CELL (q.TRNFR_QTY)
                                     || HTML_CELL (q.L_PT_PKG_TYPE_DESC, 'text-align:right;') || HTML_CELL (q.TRNFR_WT) || '</tr>');
        END LOOP;
        IF v_prev_bl IS NOT NULL THEN
            dbms_lob.append (retVal, '</tbody></table>');
        END IF;
""")

# SPSS8280.rdf (summary, REPORT_TYPE 2): DISTINCT containers of each voyage, numbered per voyage (CS_1)
SPSS8280 = dict(
    name='SPSS8280', folder='SPSS8230', file='SPSS8280.xml', date='2026-12-09',
    query='Q_1 DISTINCT (CNTNR_TYPES, SHPMTS_TRNFR_LETRS, SHPMTS_TRNFR_MFSTS, VSSL_CNTNRS, VSSL_BL_ITEMS, '
          'SHPMTS_TRNFR_ITEMS) + &P_ADD_WHERE + CF_1 / CF_SHPMT_TYPE / V_NAME',
    title='تقرير الحاويات الموجودة على رحلة نقل - ملخص',
    caller='page 8230 (REPORT_TYPE 2 = ملخص) through SPSS8230.PRINT_SPSS8280_ARD (ardpdf link; '
           'plsql/SPSS8230/spss8230_body.sql).',
    params=SPSS8230_PARAMS,
    notes=['الـ WHERE زي Q_1 بالحرف؛ &P_ADD_WHERE اتكتب شرط بالـ FLAG_DT والتواريخ؛ AND :P_REPORT_TYPE = 2 مش محتاجه '
           '(الصفحة بتنادي الـ ARD ده للنوع 2 بس).',
           'وكيل الشحن هنا على VC.SHPG_AGNT_NBR (وكيل الحاوية) زي الـ RDF، مش VB.SHPG_AGNT_NBR زي الـ count والتقرير '
           'التفصيلي - spec D6.',
           'الـ RDF من غير ORDER BY: هنا ORDER BY مفاتيح الجروب + علامة الحاوية عشان الـ break والترقيم.'],
    decls=SPSS8170_PORT_NAME_DECL + SPSS8230_V_NAME_DECL
          + "    FUNCTION CF_1Formula (P_CNTNR_TYPE_CD VARCHAR2) RETURN VARCHAR2;\n"
          + "    FUNCTION CF_SHPMT_TYPEFormula (P_SHPMT_TYPE_CD VARCHAR2) RETURN VARCHAR2;\n",
    layout=['Layout of SPSS8280.rdf (right to left):',
            '  margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name, title P_MODULE_NAME, V_NAME,',
            '           footer رقم التقرير + page',
            '  G_VYG_NBR3 (voyage): رقم الرحلة, تاريخها, تاريخ الوصول, تاريخ التفريغ, نوع الحاوية (CF_1), نوع الإرسالية',
            '           (CF_SHPMT_TYPE)',
            '  G_CNTNR_MRK (containers): م (CS_1), رقم الحاوية'],
    formulas=SPSS8170_PORT_NAME + SPSS8230_V_NAME + r"""
    -- CF_1Formula من الـ RDF: نوع الحاوية المختار
    function CF_1Formula (P_CNTNR_TYPE_CD VARCHAR2) return VARCHAR2 is
    V_TYPE VARCHAR2(1000);
    begin
      IF CF_1Formula.P_CNTNR_TYPE_CD = '1' THEN
      	V_TYPE:='حاوية عشرين قدم';
      ELSIF CF_1Formula.P_CNTNR_TYPE_CD = '2' THEN
      	V_TYPE:='حاوية أربعين قدم';
      ELSE
      	V_TYPE:='الجميع';
      END IF;
      RETURN(V_TYPE);
    end;

    -- CF_SHPMT_TYPEFormula من الـ RDF: معنى نوع الإرسالية
    function CF_SHPMT_TYPEFormula (P_SHPMT_TYPE_CD VARCHAR2) return VARCHAR2 is
    V_DESC VARCHAR2(170);
    begin
      IF CF_SHPMT_TYPEFormula.P_SHPMT_TYPE_CD IS NULL THEN
        RETURN(NULL);
      END IF;
      SELECT S.RV_MEANING
      INTO   V_DESC
      FROM   CG_REF_CODES S
      WHERE  S.RV_DOMAIN LIKE 'CNTNR_SHPMT_TYPE'
      AND    S.RV_LOW_VALUE = CF_SHPMT_TYPEFormula.P_SHPMT_TYPE_CD;
      RETURN (V_DESC);
    EXCEPTION
    	WHEN NO_DATA_FOUND THEN
    	RETURN(NULL);
    end;
""",
    vars=SPSS8230_VARS + r"""        v_prev_vyg             VARCHAR2 (4000);  -- G_VYG_NBR3 اللي فات (break)
        v_key                  VARCHAR2 (4000);
        v_seq                  PLS_INTEGER := 0;  -- CS_1 (count reset G_VYG_NBR3)
        v_type_text            VARCHAR2 (1000);   -- CF_1
        v_shpmt_text           VARCHAR2 (170);    -- CF_SHPMT_TYPE
""",
    init="\n        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);"
         "\n        v_type_text := CF_1Formula (v_p_cntnr_type_cd);"
         "\n        v_shpmt_text := CF_SHPMT_TYPEFormula (v_p_shpmt_type_cd);\n",
    header=impr.standard_header(subtitle='V_NAMEFormula (v_start_dt, v_end_dt)'),
    data=r"""
        -- Q_1 من الـ RDF (DISTINCT)، نفس الـ FROM / WHERE + &P_ADD_WHERE
        FOR q IN (SELECT DISTINCT STL.VYG_NBR VYG_NBR3, STL.VYG_DT VYG_DT2, VC.CNTNR_MRK CNTNR_MRK,
                         STL.VYG_ARVL_DT VYG_ARVL_DT, STL.VYG_UNLD_DT VYG_UNLD_DT
                    FROM CNTNR_TYPES CT, SHPMTS_TRNFR_LETRS STL, SHPMTS_TRNFR_MFSTS TVM, VSSL_CNTNRS VC,
                         VSSL_BL_ITEMS VBI, SHPMTS_TRNFR_ITEMS STI
                   WHERE STI.SRCE_PORT_CD = TVM.SRCE_PORT_CD AND STI.VYG_MFST_NBR = TVM.VYG_MFST_NBR AND
                         STI.VYG_MFST_DT = TVM.VYG_MFST_DT AND TVM.SRCE_PORT_CD = STL.SRCE_PORT_CD AND
                         TVM.VYG_NBR = STL.VYG_NBR AND TVM.VYG_DT = STL.VYG_DT AND
                         STI.SRCE_PORT_CD = VBI.PORT_CD AND STI.MFST_TYPE = VBI.MFST_TYPE AND
                         STI.VSSL_MFST_NBR = VBI.MFST_NBR AND STI.VSSL_MFST_DT = VBI.MFST_DT AND
                         STI.BL_SEQ = VBI.BL_SEQ AND STI.BL_ITEM_SEQ = VBI.ITEM_SEQ AND
                         VBI.PORT_CD = VC.PORT_CD AND VBI.MFST_TYPE = VC.MFST_TYPE AND VBI.MFST_NBR = VC.MFST_NBR AND
                         VBI.MFST_DT = VC.MFST_DT AND VBI.CNTNR_SEQ = VC.CNTNR_SEQ AND
                         CT.CNTNR_TYPE_CD = VC.CNTNR_TYPE_CD AND
                         (VC.SHPG_AGNT_NBR = v_p_shpg_agnt_nbr OR v_p_shpg_agnt_nbr IS NULL) AND
                         """ + SPSS8230_FILTERS + r"""
                   ORDER BY STL.VYG_DT, STL.VYG_NBR, STL.VYG_ARVL_DT, STL.VYG_UNLD_DT, VC.CNTNR_MRK)
        LOOP
            -- G_VYG_NBR3 (voyage)
            v_key := q.VYG_NBR3 || '|' || TO_CHAR (q.VYG_DT2, 'YYYYMMDDHH24MISS') || '|'
                     || TO_CHAR (q.VYG_ARVL_DT, 'YYYYMMDDHH24MISS') || '|' || TO_CHAR (q.VYG_UNLD_DT, 'YYYYMMDDHH24MISS');
            IF v_prev_vyg IS NULL OR v_prev_vyg <> v_key THEN
                IF v_prev_vyg IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_vyg := v_key;
                v_seq := 0;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:2px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('رقم الرحلة :', q.VYG_NBR3) || '</td><td>'
                                         || LABEL_VALUE ('تاريخها :', TO_CHAR (q.VYG_DT2, 'MI-MM-RRRR')) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ الوصول :', TO_CHAR (q.VYG_ARVL_DT, 'MI-MM-RRRR')) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ التفريغ :', TO_CHAR (q.VYG_UNLD_DT, 'MI-MM-RRRR')) || '</td></tr><tr><td colspan="2">'
                                         || LABEL_VALUE ('نوع الحاوية :', v_type_text) || '</td><td colspan="2">'
                                         || LABEL_VALUE ('نوع الإرسالية :', v_shpmt_text) || '</td></tr></tbody></table>');
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>م</th><th>رقم الحاوية</th></tr></thead><tbody>');
            END IF;
            -- G_CNTNR_MRK (one container)
            v_seq := v_seq + 1;
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (v_seq) || HTML_CELL (q.CNTNR_MRK) || '</tr>');
        END LOOP;
        IF v_prev_vyg IS NOT NULL THEN
            dbms_lob.append (retVal, '</tbody></table>');
        END IF;
""")

# ----------------------------------------------------------------------------- SPSS8240 (report screen SPSS8240)
# Form SPSS8240 runs SPSS8240.rdf: the vehicles (items without a container whose goods type needs a mark) transferred on a
# transfer voyage or on the voyages of a period. Same frames as SPSS8230.rdf without the container. The lexical
# P_ADD_WHERE is written here as FLAG_DT / dates in the WHERE. 10 parameters (SPSS8240.PRINT_SPSS8240_ARD).
SPSS8240_PARAMS = [('P_CURR_PORT_CD2', 'جمرك المصدر (P_PORT_CD في الشاشة أو جمرك المستخدم)'),
                   ('FLAG_DT', '0 = فترة، 1 = يوم الرحلة'),
                   ('START_DT', "بداية الفترة 'YYYY-MM-MI'"),
                   ('END_DT', "نهاية الفترة 'YYYY-MM-MI'"),
                   ('P_VYG_DT', "تاريخ الرحلة 'YYYY-MM-MI'"),
                   ('P_VYG_NBR', 'رقم الرحلة'),
                   ('P_SHPG_AGNT_NBR', 'رقم وكيل الشحن'),
                   ('P_CURR_PORT_CD', 'جمرك المستخدم (اسم الجمرك في الهيدر بس)'),
                   ('P_MODULE_NAME', 'عنوان التقرير'),
                   ('P_REPORT_NO', 'رقم التقرير')]
SPSS8240_VARS = r"""        v_p_curr_port_cd2      VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_flag_dt              VARCHAR2 (10) := TRIM (P_PARAMETER2);
        v_start_dt             DATE := TO_DATE (P_PARAMETER3, 'YYYY-MM-MI');
        v_end_dt               DATE := TO_DATE (P_PARAMETER4, 'YYYY-MM-MI');
        v_p_vyg_dt             DATE := TO_DATE (P_PARAMETER5, 'YYYY-MM-MI');
        v_p_vyg_nbr            VARCHAR2 (100) := TRIM (P_PARAMETER6);
        v_p_shpg_agnt_nbr      VARCHAR2 (100) := TRIM (P_PARAMETER7);
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER8);
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER9;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER10;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
"""
SPSS8240_V_TIT = r"""
    -- V_TITFormula من الـ RDF: نص الفترة (الـ RDF مكانش بيرجع حاجة لما START_DT فاضي)
    function V_TITFormula (START_DT DATE, END_DT DATE) return VARCHAR2 is
    begin
      IF V_TITFormula.START_DT IS NOT NULL THEN
        RETURN (' خلال الفترة من تاريخ' || TO_CHAR (V_TITFormula.START_DT, 'MI-MM-RRRR') || ' إلى تاريخ ' || TO_CHAR (V_TITFormula.END_DT, 'MI-MM-RRRR'));
      END IF;
      RETURN (NULL);
    end;
"""
SPSS8240_V_TIT_DECL = "    FUNCTION V_TITFormula (START_DT DATE, END_DT DATE) RETURN VARCHAR2;\n"
# &P_ADD_WHERE + port / voyage of the RDF WHERE (the agent is in the query)
SPSS8240_FILTERS = r"""TVM.SRCE_PORT_CD = v_p_curr_port_cd2 AND
                         (TVM.VYG_NBR = v_p_vyg_nbr OR v_p_vyg_nbr IS NULL) AND
                         -- &P_ADD_WHERE (CHECK_VAL)
                         (   (v_flag_dt = '1' AND TO_CHAR (TVM.VYG_DT, 'YYYY-MM-MI') = TO_CHAR (v_p_vyg_dt, 'YYYY-MM-MI'))
                          OR (v_flag_dt = '0' AND TO_CHAR (TVM.VYG_DT, 'YYYY-MM-MI') >= TO_CHAR (v_start_dt, 'YYYY-MM-MI')
                                              AND TO_CHAR (TVM.VYG_DT, 'YYYY-MM-MI') <= TO_CHAR (v_end_dt, 'YYYY-MM-MI')))"""
SPSS8240_ITEM_HEADINGS = ('العلامة المميزة/الشاسيه', 'وصف الصنف', 'الكمية المنقولة', 'نوع الطرد', 'الوزن المنقول')
SPSS8240 = dict(
    name='SPSS8240', folder='SPSS8240', file='SPSS8240.xml', date='2026-12-10',
    query='CG$Q_TRNFR_ITEMS (SHPMTS_TRNFR_ITEMS, VSSL_BL_ITEMS, VSSL_BLS, BL_OWNERS (+), PKG_TYPES, SEA_GOODS_TYPES, '
          'SHPMTS_TRNFR_MFSTS, VSSL_MFSTS, SHIPS, SHPG_AGNTS, SHPMTS_TRNFR_LETRS, SD_PORTS x2, COUNTRIES, FORIEGN_PORTS, '
          'CG_REF_CODES (+)) + &P_ADD_WHERE',
    title='تقرير المركبات الموجودة على رحلة نقل',
    caller='page 8240 through SPSS8240.PRINT_SPSS8240_ARD (ardpdf link; plsql/SPSS8240/spss8240_body.sql).',
    params=SPSS8240_PARAMS,
    notes=['الـ WHERE زي CG$Q_TRNFR_ITEMS بالحرف؛ الـ lexical &P_ADD_WHERE (يوم الرحلة أو الفترة على TVM.VYG_DT) '
           'اتكتب شرط بالـ FLAG_DT والتواريخ.',
           'المركبات = أصناف من غير حاوية (VBI.CNTNR_SEQ IS NULL) ونوع بضاعتها بيطلب علامة (SEA_GOODS_TYPES.MARK_REQ = 1).',
           'COUNTRIES / FORIEGN_PORTS join عادي (مش outer) زي الأصل: بوليصة من غير ميناء شحن معروف مش بتظهر.',
           'الترتيب: الـ RDF ORDER BY VYG_DT2 بس؛ هنا اتزود مفاتيح الجروبات عشان الـ breaks (زي SPSS8230_ARD).'],
    decls=SPSS8170_PORT_NAME_DECL + SPSS8240_V_TIT_DECL,
    layout=['Layout of SPSS8240.rdf (right to left), the frames of SPSS8230.rdf without the container mark:',
            '  margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name, title P_MODULE_NAME, V_TIT,',
            '           footer رقم التقرير + page',
            '  CG$G_G2 (voyage): جمرك المصدر, جمرك الوصول, الرحلة, تاريخها, خطاب التحويل, تاريخه, تاريخ الوصول, تاريخ التفريغ',
            '  G_AGNT_ARBC_NAME (vessel manifest): الوكيل الملاحي, الباخرة, رقم رحلة الباخرة, مانفيست الباخرة, تاريخه,',
            '           تاريخ الوصول للميناء, مانفيست النقل, تاريخه, تاريخ تفريغ الباخرة',
            '  G_BL_SEQ2 (BL): مسلسل البوليصة, الرقم الأصلي, اسم مالك البوليصة, رقم وكيل الشحن, الارسالية, دولة الشحن, ميناء الشحن',
            '  CG$G_G1 (items): ' + ', '.join(SPSS8240_ITEM_HEADINGS)],
    formulas=SPSS8170_PORT_NAME + SPSS8240_V_TIT,
    vars=SPSS8240_VARS + r"""        v_prev_vyg             VARCHAR2 (4000);  -- CG$G_G2 اللي فات (break)
        v_prev_mfst            VARCHAR2 (4000);  -- G_AGNT_ARBC_NAME اللي فات
        v_prev_bl              VARCHAR2 (4000);  -- G_BL_SEQ2 اللي فات
        v_key                  VARCHAR2 (4000);
""",
    init="\n        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);\n",
    header=impr.standard_header(subtitle='V_TITFormula (v_start_dt, v_end_dt)'),
    data=r"""
        -- CG$Q_TRNFR_ITEMS من الـ RDF، نفس الـ FROM / WHERE + &P_ADD_WHERE
        FOR q IN (SELECT L_SDP.PORT_NAME SDP_PORT_NAME2, SDP.PORT_NAME SDP_PORT_NAME, STL.SRCE_PORT_CD SRCE_PORT_CD22,
                         STL.VYG_NBR VYG_NBR3, STL.VYG_DT VYG_DT2, STL.TRNF_LETR_NBR TRNF_LETR_NBR,
                         STL.LETR_SUB_NBR LETR_SUB_NBR, STL.TRNF_LETR_DT TRNF_LETR_DT, STL.VYG_ARVL_DT VYG_ARVL_DT,
                         STL.VYG_UNLD_DT VYG_UNLD_DT, TVM.VYG_MFST_NBR VYG_MFST_NBR2, TVM.VYG_MFST_DT VYG_MFST_DT2,
                         TVM.VSSL_MFST_NBR VSSL_MFST_NBR2, TVM.VSSL_MFST_DT VSSL_MFST_DT2, SHAG.AGNT_ARBC_NAME AGNT_ARBC_NAME,
                         SHP.VSSL_ARBC_NAME VSSL_ARBC_NAME2, VM.VYG_NBR VYG_NBR, VM.ARRVL_DT ARRVL_DT,
                         VM.UNLD_DT VM_UNLD_DT, STI.BL_SEQ BL_SEQ2, VB.BL_NBR BL_NBR, L_BO.OWNER_NAME L_BO_OWNER_NAME,
                         CG.RV_MEANING SHPMT_TYPE_CD2M, VB.SHPG_AGNT_NBR VB_SHPG_AGNT_NBR, STI.TRNFR_QTY TRNFR_QTY,
                         L_PT.PKG_TYPE_DESC L_PT_PKG_TYPE_DESC, STI.TRNFR_WT TRNFR_WT,
                         VBI.ITEM_MARK VBI_ITEM_MARK, '  ' || VBI.ITEM_GDS_DESC VBI_ITEM_GDS_DESC,
                         L_CTRY.CRTY_ARBC_NAME L_CTRY_CRTY_ARBC_NAME, L_FP.PORT_ENG_NAME L_FP_PORT_ENG_NAME
                    FROM CG_REF_CODES CG, SD_PORTS SDP, SD_PORTS L_SDP, SHPMTS_TRNFR_LETRS STL, SHPG_AGNTS SHAG,
                         SHIPS SHP, VSSL_MFSTS VM, SHPMTS_TRNFR_MFSTS TVM, PKG_TYPES L_PT, SEA_GOODS_TYPES SGT,
                         BL_OWNERS L_BO, VSSL_BLS VB, VSSL_BL_ITEMS VBI, SHPMTS_TRNFR_ITEMS STI, COUNTRIES L_CTRY,
                         FORIEGN_PORTS L_FP
                   WHERE STI.SRCE_PORT_CD = VBI.PORT_CD AND STI.MFST_TYPE = VBI.MFST_TYPE AND
                         STI.VSSL_MFST_NBR = VBI.MFST_NBR AND STI.VSSL_MFST_DT = VBI.MFST_DT AND
                         STI.BL_SEQ = VBI.BL_SEQ AND STI.BL_ITEM_SEQ = VBI.ITEM_SEQ AND
                         VBI.PORT_CD = VB.PORT_CD AND VBI.MFST_TYPE = VB.MFST_TYPE AND VBI.MFST_NBR = VB.MFST_NBR AND
                         VBI.MFST_DT = VB.MFST_DT AND VBI.BL_SEQ = VB.BL_SEQ AND
                         VB.PORT_CD = L_BO.PORT_CD (+) AND VB.MFST_TYPE = L_BO.MFST_TYPE (+) AND
                         VB.MFST_NBR = L_BO.MFST_NBR (+) AND VB.MFST_DT = L_BO.MFST_DT (+) AND
                         VB.OWNER_NBR = L_BO.OWNER_NBR (+) AND
                         VB.CTRY_CD = L_FP.CTRY_CD AND VB.FRGN_PORT_CD = L_FP.PORT_CD AND
                         VB.FRGN_PORT_TYPE_CD = L_FP.PORT_TYPE_CD AND L_FP.CTRY_CD = L_CTRY.CTRY_CD AND
                         VBI.PKG_TYPE_CD = L_PT.PKG_TYPE_CD AND
                         VBI.CNTNR_SEQ IS NULL AND VBI.GDS_TYPE_CD = SGT.GDS_TYPE_CD AND SGT.MARK_REQ = 1 AND
                         STI.SRCE_PORT_CD = TVM.SRCE_PORT_CD AND STI.VYG_MFST_NBR = TVM.VYG_MFST_NBR AND
                         STI.VYG_MFST_DT = TVM.VYG_MFST_DT AND
                         VB.PORT_CD = VM.PORT_CD AND VB.MFST_TYPE = VM.MFST_TYPE AND VB.MFST_NBR = VM.MFST_NBR AND
                         VB.MFST_DT = VM.MFST_DT AND VM.PORT_CD = SHP.PORT_CD AND VM.SHIP_CD = SHP.SHIP_CD AND
                         VM.SHPG_AGNT_NBR = SHAG.SHPG_AGNT_NBR AND TVM.SRCE_PORT_CD = STL.SRCE_PORT_CD AND
                         TVM.VYG_NBR = STL.VYG_NBR AND TVM.VYG_DT = STL.VYG_DT AND
                         STL.SRCE_PORT_CD = L_SDP.PORT_CD AND STL.DEST_PORT_CD = SDP.PORT_CD AND
                         CG.RV_DOMAIN (+) = 'SHPMT_TYPE' AND CG.RV_LOW_VALUE (+) = VB.SHPMT_TYPE_CD AND
                         (VB.SHPG_AGNT_NBR = v_p_shpg_agnt_nbr OR v_p_shpg_agnt_nbr IS NULL) AND
                         """ + SPSS8240_FILTERS + r"""
                   ORDER BY STL.VYG_DT, STL.SRCE_PORT_CD, STL.VYG_NBR, TVM.VYG_MFST_NBR, TVM.VYG_MFST_DT, STI.MFST_TYPE,
                            TVM.VSSL_MFST_NBR, TVM.VSSL_MFST_DT, STI.BL_SEQ, STI.BL_ITEM_SEQ)
        LOOP
            -- CG$G_G2 (voyage)
            v_key := q.SRCE_PORT_CD22 || '|' || q.VYG_NBR3 || '|' || TO_CHAR (q.VYG_DT2, 'YYYYMMDDHH24MISS');
            IF v_prev_vyg IS NULL OR v_prev_vyg <> v_key THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_vyg := v_key;
                v_prev_mfst := NULL;
                v_prev_bl := NULL;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:2px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('جمرك المصدر :', q.SDP_PORT_NAME2) || '</td><td>'
                                         || LABEL_VALUE ('جمرك الوصول :', q.SDP_PORT_NAME) || '</td><td>'
                                         || LABEL_VALUE ('الرحلة :', q.VYG_NBR3) || '</td><td>'
                                         || LABEL_VALUE ('تاريخها :', TO_CHAR (q.VYG_DT2, 'MI-MM-RRRR')) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('خطاب التحويل :', q.TRNF_LETR_NBR || '/' || q.LETR_SUB_NBR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخه :', TO_CHAR (q.TRNF_LETR_DT, 'MI-MM-RRRR')) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ الوصول :', TO_CHAR (q.VYG_ARVL_DT, 'MI-MM-RRRR')) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ التفريغ :', TO_CHAR (q.VYG_UNLD_DT, 'MI-MM-RRRR'))
                                         || '</td></tr></tbody></table>');
            END IF;
            -- G_AGNT_ARBC_NAME (vessel manifest of the transfer manifest)
            v_key := v_prev_vyg || '|' || q.VYG_MFST_NBR2 || '|' || TO_CHAR (q.VYG_MFST_DT2, 'YYYYMMDDHH24MISS')
                     || '|' || q.VSSL_MFST_NBR2 || '|' || TO_CHAR (q.VSSL_MFST_DT2, 'YYYYMMDDHH24MISS');
            IF v_prev_mfst IS NULL OR v_prev_mfst <> v_key THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_mfst := v_key;
                v_prev_bl := NULL;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:1px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('الوكيل الملاحي :', q.AGNT_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('الباخرة :', q.VSSL_ARBC_NAME2) || '</td><td>'
                                         || LABEL_VALUE ('رقم رحلة الباخرة :', q.VYG_NBR) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('مانفيست الباخرة :', q.VSSL_MFST_NBR2) || '</td><td>'
                                         || LABEL_VALUE ('تاريخه :', TO_CHAR (q.VSSL_MFST_DT2, 'MI-MM-RRRR')) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ الوصول للميناء :', TO_CHAR (q.ARRVL_DT, 'MI-MM-RRRR')) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('مانفيست النقل :', q.VYG_MFST_NBR2) || '</td><td>'
                                         || LABEL_VALUE ('تاريخه :', TO_CHAR (q.VYG_MFST_DT2, 'MI-MM-RRRR')) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ تفريغ الباخرة :', TO_CHAR (q.VM_UNLD_DT, 'MI-MM-RRRR'))
                                         || '</td></tr></tbody></table>');
            END IF;
            -- G_BL_SEQ2 (BL) + header of the items table
            v_key := v_prev_mfst || '|' || q.BL_SEQ2;
            IF v_prev_bl IS NULL OR v_prev_bl <> v_key THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_bl := v_key;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                         || LABEL_VALUE ('مسلسل البوليصة :', q.BL_SEQ2) || '</td><td>'
                                         || LABEL_VALUE ('الرقم الأصلي للبوليصة :', q.BL_NBR) || '</td><td>'
                                         || LABEL_VALUE ('اسم مالك البوليصة :', q.L_BO_OWNER_NAME) || '</td><td>'
                                         || LABEL_VALUE ('رقم وكيل الشحن :', q.VB_SHPG_AGNT_NBR) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('الارسالية :', q.SHPMT_TYPE_CD2M) || '</td><td>'
                                         || LABEL_VALUE ('دولة الشحن :', q.L_CTRY_CRTY_ARBC_NAME) || '</td><td colspan="2">'
                                         || LABEL_VALUE ('ميناء الشحن :', q.L_FP_PORT_ENG_NAME) || '</td></tr></tbody></table>');
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>""" + '</th><th>'.join(SPSS8240_ITEM_HEADINGS) + r"""</th></tr></thead><tbody>');
            END IF;
            -- CG$G_G1 (one transferred item)
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.VBI_ITEM_MARK)
                                     || HTML_CELL (q.VBI_ITEM_GDS_DESC, 'text-align:right;') || HTML_CELL (q.TRNFR_QTY)
                                     || HTML_CELL (q.L_PT_PKG_TYPE_DESC, 'text-align:right;') || HTML_CELL (q.TRNFR_WT) || '</tr>');
        END LOOP;
        IF v_prev_bl IS NOT NULL THEN
            dbms_lob.append (retVal, '</tbody></table>');
        END IF;
""")

SPSS8250_LETTER_TOTALS_DECL = ("    PROCEDURE LETTER_TOTALS (TARGET IN OUT NOCOPY CLOB, CONTNR_COUNT NUMBER, SUM_QTY NUMBER, SUM_GDS NUMBER,\n"
                               "                             GDS_TYPE_CD NUMBER);\n")
SPSS8250_LETTER_TOTALS = r"""
    -- the end of a CG$G_MAS_G letter: B_2 / F_CONTNR_COUNT / B_3 (containers) or F_SUM_QTY / B_6 (vehicles), B_4 / F_SUM_QTY1
    PROCEDURE LETTER_TOTALS (TARGET IN OUT NOCOPY CLOB, CONTNR_COUNT NUMBER, SUM_QTY NUMBER, SUM_GDS NUMBER,
                             GDS_TYPE_CD NUMBER) is
    begin
      dbms_lob.append (LETTER_TOTALS.TARGET, '</tbody></table><table class="grp" dir="rtl"><tbody><tr><td>'
                       || CASE WHEN NVL (LETTER_TOTALS.CONTNR_COUNT, 0) <> 0
                               THEN APEX_ESCAPE.HTML (LETTER_TOTALS.CONTNR_COUNT || ' حاوية تحتوي على ' || LETTER_TOTALS.SUM_QTY || ' طرد .')
                               ELSE APEX_ESCAPE.HTML (LETTER_TOTALS.SUM_QTY || ' سيارة .') END
                       || '</td><td>'
                       || CASE WHEN NVL (LETTER_TOTALS.GDS_TYPE_CD, 0) <> 1 AND LETTER_TOTALS.SUM_GDS IS NOT NULL
                               THEN LABEL_VALUE ('إجمالي الوزن الفارغ :', LETTER_TOTALS.SUM_GDS) END
                       || '</td></tr></tbody></table>');
    end;
"""

# ----------------------------------------------------------------------------- SPSS8250 (report screen SPSS8250)
# Form SPSS8250 runs SPSS8250.rdf: the letter of one sea delivery order (DO) transferred to the dry port
# (CG$Q_SEA_DLVY_ITEMS), master group CG$G_MAS_G (DO / BL / transfer voyage) -> items CG$G_DET_G. The RDF prints on a
# pre-printed letter: only the fields have a place, the labels are the paper's (spec D4: labels written here).
SPSS8250_ITEM_HEADINGS = ('الكمية المسلمة', 'نوع الطرد', 'وصف الصنف', 'الوزن المسلم', 'العلامة / الوزن الفارغ',
                          'رقم الحاوية', 'حجم الحاوية')
SPSS8250 = dict(
    name='SPSS8250', folder='SPSS8250', file='SPSS8250.xml', date='2026-12-10',
    query='CG$Q_SEA_DLVY_ITEMS (SEA_DLVY_ORDERS, SEA_DLVY_ITEMS, VSSL_BL_ITEMS (+), PKG_TYPES (+), VSSL_CNTNRS (+), '
          'VSSL_BLS (+), SHPMTS_TRNFR_MFSTS (+), VSSL_MFSTS (+), SHIPS (+), SHPMTS_TRNFR_LETRS (+), BL_OWNERS)',
    title='خطاب إذن التسليم المحول للميناء الجاف',
    caller='page 8250 through SPSS8250.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS8250/spss8250_body.sql).',
    params=[('P_CURR_PORT_CD', 'جمرك إذن التسليم (P_PORT_CD في الشاشة أو جمرك المستخدم)'),
            ('P_DO_AGNT_NBR', 'رقم وكيل الشحن'),
            ('P_DO_NBR', 'رقم إذن التسليم'),
            ('P_DO_ISS_DT', "تاريخ الإذن 'YYYY-MM-MI'"),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير')],
    notes=['الـ FROM / WHERE زي CG$Q_SEA_DLVY_ITEMS بالحرف؛ تاريخ الإذن بيتقارن باليوم (YYYY-MM-MI) مش بالـ DATE كله '
           '(الصفحة بتبعت نص هجري من غير وقت) - spec D3.',
           'جروب CG$G_MAS_G بيتقسم على كل أعمدته (إذن، بوليصة، مانفيست، رحلة النقل، نوع البضاعة)، الترتيب اتزود للـ breaks.',
           'V_CONTNR_COUNT (عدد الحاويات المميزة للإذن كله) <> 0: "حاوية تحتوي على N طرد"، = 0: "N سيارة" (B_2 / B_3 / B_6).',
           'V_GDS_TYPE_CD = 1: عمود العلامة = ITEM_MARK، غير كده ACTL_TARE_WT؛ V_SUM_GDS (إجمالي الوزن الفارغ) لما مش 1 ومش فاضي.',
           'الورقة مطبوعة مسبقاً: العناوين جنب الحقول اتكتبت هنا - spec D4.'],
    decls=impr.PORT_NAME_TRIGGER_DECL + SPSS8250_LETTER_TOTALS_DECL,
    layout=['Layout of SPSS8250.rdf (pre-printed letter, right to left):',
            '  margin : رقم التقرير, تاريخه (Hijri + Gregorian)',
            '  CG$G_MAS_G (letter): سعادة مدير عام جمرك الميناء الجاف بالرياض, DO_NBR2, DO_ISS_DT2, L_BO_OWNER_NAME, L_VB_BL_NBR,',
            '           IMPR_NBR, L_SHP_VSSL_ARBC_NAME, LVM_VYG_NBR, V_FORGIEN, MFST_NBR3, MFST_DT3, VYG_MFST_NBR, TVM_VYG_NBR,',
            '           VYG_ARVL_DT (+ G_DATE Gregorian), VYG_UNLD_DT',
            '  CG$G_DET_G (items): ' + ', '.join(SPSS8250_ITEM_HEADINGS),
            '  totals : V_CONTNR_COUNT / V_SUM_DLVRY_QTY, V_SUM_GDS'],
    formulas=impr.PORT_NAME_TRIGGER + SPSS8250_LETTER_TOTALS,
    vars=r"""        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_p_do_agnt_nbr        VARCHAR2 (100) := TRIM (P_PARAMETER2);
        v_p_do_nbr             VARCHAR2 (100) := TRIM (P_PARAMETER3);
        v_p_do_iss_dt          DATE := TO_DATE (P_PARAMETER4, 'YYYY-MM-MI');
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER5;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER6;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_contnr_count         NUMBER;           -- V_CONTNR_COUNT
        v_prev                 VARCHAR2 (4000);  -- CG$G_MAS_G اللي فات (break)
        v_key                  VARCHAR2 (4000);
        v_gds_type_cd          NUMBER;           -- V_GDS_TYPE_CD of the open letter
        v_sum_qty              NUMBER;           -- V_SUM_DLVRY_QTY
        v_sum_gds              NUMBER;           -- V_SUM_GDS
        v_foreign              VARCHAR2 (200);   -- V_FORGIEN
        v_counter_type         NUMBER;           -- V_COUNTER_TYPE
        v_greg                 DATE;             -- G_DATE
""",
    init=r"""
        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        -- V_CONTNR_COUNTFormula
        SELECT COUNT (DISTINCT VBI.CNTNR_SEQ)
          INTO v_contnr_count
          FROM SEA_DLVY_ITEMS SDI, VSSL_BL_ITEMS VBI
         WHERE SDI.PORT_CD = v_p_curr_port_cd AND SDI.SHPG_AGNT_NBR = v_p_do_agnt_nbr AND SDI.DO_NBR = v_p_do_nbr AND
               TO_CHAR (SDI.DO_ISS_DT, 'YYYY-MM-MI') = TO_CHAR (v_p_do_iss_dt, 'YYYY-MM-MI') AND
               SDI.MFST_PORT_CD = VBI.PORT_CD (+) AND SDI.MFST_TYPE = VBI.MFST_TYPE (+) AND SDI.MFST_DT = VBI.MFST_DT (+) AND
               SDI.MFST_NBR = VBI.MFST_NBR (+) AND SDI.BL_SEQ = VBI.BL_SEQ (+) AND SDI.ITEM_SEQ = VBI.ITEM_SEQ (+) AND
               VBI.CNTNR_SEQ IS NOT NULL;
""",
    header=impr.standard_header(subtitle="'( ' || v_p_do_agnt_nbr || ' )'"),
    data=r"""
        -- CG$Q_SEA_DLVY_ITEMS من الـ RDF، نفس الـ FROM / WHERE
        FOR q IN (SELECT VBI.GDS_TYPE_CD GDS_TYPE_CD, SDO.DO_NBR DO_NBR2, SDO.DO_ISS_DT DO_ISS_DT2, L_VM.VYG_NBR LVM_VYG_NBR,
                         L_VC.CNTNR_TYPE_CD CNTNR_TYPE_CD, L_BO.OWNER_NAME L_BO_OWNER_NAME, L_VB.BL_NBR L_VB_BL_NBR,
                         L_VB.CTRY_CD CTRY_CD, L_VB.FRGN_PORT_CD FRGN_PORT_CD, L_VB.FRGN_PORT_TYPE_CD FRGN_PORT_TYPE_CD,
                         SDO.IMPR_NBR IMPR_NBR, L_SHP.VSSL_ARBC_NAME L_SHP_VSSL_ARBC_NAME, STL.VYG_ARVL_DT VYG_ARVL_DT,
                         SDO.MFST_NBR MFST_NBR3, SDO.VYG_MFST_NBR VYG_MFST_NBR, SDO.MFST_DT MFST_DT3, TVM.VYG_NBR TVM_VYG_NBR,
                         SDI.DLVRD_QTY DLVRD_QTY, L_PT.PKG_TYPE_DESC L_PT_PKG_TYPE_DESC, VBI.ITEM_GDS_DESC ITEM_GDS_DESC,
                         SDI.DLVRD_WT DLVRD_WT, L_VC.CNTNR_MRK L_VC_CNTNR_MRK, L_VC.ACTL_TARE_WT ACTL_TARE_WT,
                         VBI.ITEM_MARK ITEM_MARK, SDO.SHPG_AGNT_NBR SHPG_AGNT_NBR, STL.VYG_UNLD_DT VYG_UNLD_DT
                    FROM BL_OWNERS L_BO, SHPMTS_TRNFR_LETRS STL, SHIPS L_SHP, VSSL_MFSTS L_VM, SHPMTS_TRNFR_MFSTS TVM,
                         SEA_DLVY_ORDERS SDO, VSSL_BLS L_VB, VSSL_CNTNRS L_VC, PKG_TYPES L_PT, VSSL_BL_ITEMS VBI,
                         SEA_DLVY_ITEMS SDI
                   WHERE SDO.PORT_CD = v_p_curr_port_cd AND SDO.SHPG_AGNT_NBR = v_p_do_agnt_nbr AND
                         SDO.DO_NBR = v_p_do_nbr AND
                         TO_CHAR (SDO.DO_ISS_DT, 'YYYY-MM-MI') = TO_CHAR (v_p_do_iss_dt, 'YYYY-MM-MI') AND
                         SDI.MFST_PORT_CD = VBI.PORT_CD (+) AND SDI.MFST_TYPE = VBI.MFST_TYPE (+) AND
                         SDI.MFST_DT = VBI.MFST_DT (+) AND SDI.MFST_NBR = VBI.MFST_NBR (+) AND SDI.BL_SEQ = VBI.BL_SEQ (+) AND
                         SDI.ITEM_SEQ = VBI.ITEM_SEQ (+) AND VBI.PKG_TYPE_CD = L_PT.PKG_TYPE_CD (+) AND
                         VBI.PORT_CD = L_VC.PORT_CD (+) AND VBI.MFST_TYPE = L_VC.MFST_TYPE (+) AND
                         VBI.MFST_NBR = L_VC.MFST_NBR (+) AND VBI.MFST_DT = L_VC.MFST_DT (+) AND
                         VBI.CNTNR_SEQ = L_VC.CNTNR_SEQ (+) AND VBI.PORT_CD = L_VB.PORT_CD (+) AND
                         VBI.MFST_TYPE = L_VB.MFST_TYPE (+) AND VBI.MFST_NBR = L_VB.MFST_NBR (+) AND
                         VBI.MFST_DT = L_VB.MFST_DT (+) AND VBI.BL_SEQ = L_VB.BL_SEQ (+) AND
                         SDI.PORT_CD = SDO.PORT_CD AND SDI.SHPG_AGNT_NBR = SDO.SHPG_AGNT_NBR AND SDI.DO_NBR = SDO.DO_NBR AND
                         SDI.DO_ISS_DT = SDO.DO_ISS_DT AND SDO.MFST_PORT_CD = TVM.SRCE_PORT_CD (+) AND
                         SDO.VYG_MFST_NBR = TVM.VYG_MFST_NBR (+) AND SDO.VYG_MFST_DT = TVM.VYG_MFST_DT (+) AND
                         TVM.SRCE_PORT_CD = L_VM.PORT_CD (+) AND TVM.VSSL_MFST_TYPE = L_VM.MFST_TYPE (+) AND
                         TVM.VSSL_MFST_NBR = L_VM.MFST_NBR (+) AND TVM.VSSL_MFST_DT = L_VM.MFST_DT (+) AND
                         L_VM.PORT_CD = L_SHP.PORT_CD (+) AND L_VM.SHIP_CD = L_SHP.SHIP_CD (+) AND
                         TVM.SRCE_PORT_CD = STL.SRCE_PORT_CD (+) AND TVM.VYG_NBR = STL.VYG_NBR (+) AND
                         TVM.VYG_DT = STL.VYG_DT (+) AND SDO.MFST_PORT_CD = L_BO.PORT_CD AND SDO.MFST_TYPE = L_BO.MFST_TYPE AND
                         SDO.MFST_NBR = L_BO.MFST_NBR AND SDO.MFST_DT = L_BO.MFST_DT AND SDO.OWNER_NBR = L_BO.OWNER_NBR
                   ORDER BY SDO.DO_NBR, SDO.DO_ISS_DT, L_VB.BL_NBR, VBI.GDS_TYPE_CD, SDO.VYG_MFST_NBR, TVM.VYG_NBR,
                            SDI.BL_SEQ, SDI.ITEM_SEQ)
        LOOP
            -- CG$G_MAS_G (one letter)
            v_key := q.DO_NBR2 || '|' || TO_CHAR (q.DO_ISS_DT2, 'YYYYMMDDHH24MISS') || '|' || q.L_VB_BL_NBR || '|'
                     || q.GDS_TYPE_CD || '|' || q.VYG_MFST_NBR || '|' || q.TVM_VYG_NBR || '|' || q.LVM_VYG_NBR || '|'
                     || q.MFST_NBR3 || '|' || TO_CHAR (q.MFST_DT3, 'YYYYMMDDHH24MISS') || '|' || q.L_BO_OWNER_NAME;
            IF v_prev IS NULL OR v_prev <> v_key THEN
                IF v_prev IS NOT NULL THEN
                    LETTER_TOTALS (retVal, v_contnr_count, v_sum_qty, v_sum_gds, v_gds_type_cd);
                END IF;
                v_prev := v_key;
                v_sum_qty := NULL;
                v_sum_gds := NULL;
                -- V_GDS_TYPE_CDFormula / V_FORGIENFormula / G_DATEFormula
                SELECT MAX (GDS_TYPE_CD) INTO v_gds_type_cd FROM SEA_GOODS_TYPES WHERE GDS_TYPE_CD = q.GDS_TYPE_CD;
                SELECT MAX (PORT_ENG_NAME) INTO v_foreign FROM FORIEGN_PORTS
                 WHERE CTRY_CD = q.CTRY_CD AND PORT_CD = q.FRGN_PORT_CD AND PORT_TYPE_CD = q.FRGN_PORT_TYPE_CD;
                BEGIN
                    v_greg := HIJDATE_DB.TO_GREG (q.VYG_ARVL_DT);
                EXCEPTION
                    WHEN OTHERS THEN
                        v_greg := NULL;
                END;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-top:2px solid #0e0f50;"><tbody><tr><td colspan="3">'
                                         || '<b>سعادة مدير عام جمرك الميناء الجاف بالرياض</b></td></tr><tr><td>'
                                         || LABEL_VALUE ('إذن التسليم :', q.DO_NBR2) || '</td><td>'
                                         || LABEL_VALUE ('تاريخه :', TO_CHAR (q.DO_ISS_DT2, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('المستورد :', q.IMPR_NBR) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('اسم المالك :', q.L_BO_OWNER_NAME) || '</td><td>'
                                         || LABEL_VALUE ('رقم البوليصة :', q.L_VB_BL_NBR) || '</td><td>'
                                         || LABEL_VALUE ('ميناء الشحن :', v_foreign) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('الباخرة :', q.L_SHP_VSSL_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('رحلة الباخرة :', q.LVM_VYG_NBR) || '</td><td>'
                                         || LABEL_VALUE ('رحلة النقل :', q.TVM_VYG_NBR) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('المانفيست :', q.MFST_NBR3) || '</td><td>'
                                         || LABEL_VALUE ('تاريخه :', TO_CHAR (q.MFST_DT3, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('مانفيست النقل :', q.VYG_MFST_NBR) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('تاريخ الوصول :', TO_CHAR (q.VYG_ARVL_DT, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('الموافق :', TO_CHAR (v_greg, 'DD-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ التفريغ :', TO_CHAR (q.VYG_UNLD_DT, 'MI-MM-YYYY'))
                                         || '</td></tr></tbody></table>');
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>""" + '</th><th>'.join(SPSS8250_ITEM_HEADINGS) + r"""</th></tr></thead><tbody>');
            END IF;
            -- CG$G_DET_G (one delivered item); V_COUNTER_TYPEFormula
            SELECT MAX (TYPE_SIZE) INTO v_counter_type FROM CNTNR_TYPES WHERE CNTNR_TYPE_CD = q.CNTNR_TYPE_CD;
            v_sum_qty := CASE WHEN q.DLVRD_QTY IS NULL THEN v_sum_qty ELSE NVL (v_sum_qty, 0) + q.DLVRD_QTY END;
            v_sum_gds := CASE WHEN q.ACTL_TARE_WT IS NULL THEN v_sum_gds ELSE NVL (v_sum_gds, 0) + q.ACTL_TARE_WT END;
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.DLVRD_QTY) || HTML_CELL (q.L_PT_PKG_TYPE_DESC, 'text-align:right;')
                                     || HTML_CELL (q.ITEM_GDS_DESC, 'text-align:right;') || HTML_CELL (q.DLVRD_WT)
                                     || HTML_CELL (CASE WHEN v_gds_type_cd = 1 THEN q.ITEM_MARK ELSE TO_CHAR (q.ACTL_TARE_WT) END)
                                     || HTML_CELL (q.L_VC_CNTNR_MRK)
                                     || HTML_CELL (CASE WHEN v_counter_type IS NOT NULL THEN v_counter_type || ' قدم' END) || '</tr>');
        END LOOP;
        IF v_prev IS NOT NULL THEN
            LETTER_TOTALS (retVal, v_contnr_count, v_sum_qty, v_sum_gds, v_gds_type_cd);
        END IF;
""")


# ----------------------------------------------------------------------------- SPSS8260 (report screen SPSS8260)
# Delivery orders of one shipping agent issued in a period at a port (CG$Q_SEA_DLVY_ORDERS: DO, status, owner, vessel,
# transfer voyage / manifest), one flat table CG$G_SEA_DLVY_ORDERS1, Portrait. Labels read from the XML as WINDOWS-1256.
SPSS8260_HEADINGS = ('م', 'إذن التسليم', 'تاريخه', 'حالته', 'المالك', 'الباخرة', 'رحلة القطار', 'تاريخها',
                     'مانفيست النقل', 'تاريخه')
SPSS8260 = dict(
    name='SPSS8260', folder='SPSS8260', file='SPSS8260.xml', date='2026-12-10',
    query='CG$Q_SEA_DLVY_ORDERS (CG_REF_CODES, BL_OWNERS, SHIPS, VSSL_MFSTS, SHPMTS_TRNFR_MFSTS, SEA_DLVY_ORDERS) + '
          'CF_SHPG_AGNT_NAME / CS_CG$G_MAS_G',
    title='أذون التسليم الخاصة بوكيل شحن محدد لفترة محددة',
    caller='page 8260 through SPSS8260.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS8260/spss8260_body.sql).',
    params=[('P_CURR_PORT_CD', 'جمرك الإذن (P_PORT_CD في الشاشة أو جمرك المستخدم)'),
            ('P_SHPG_AGNT_NBR', 'رقم وكيل الشحن'),
            ('START_DT', "من تاريخ هجري 'YYYY-MM-MI'"),
            ('END_DT', "إلى تاريخ هجري 'YYYY-MM-MI'"),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير')],
    notes=['الـ FROM / WHERE / ORDER BY زي CG$Q_SEA_DLVY_ORDERS بالحرف (كل الـ joins عادية)، الفترة بـ RRRR-MM-MI زي الأصل '
           '(spec D3)؛ SDO.DO_NBR اتزود للترتيب بعد DO_ISS_DT عشان الثبات.',
           'م = عداد السطور (مش موجود في الـ RDF)؛ الإجمالي = CS_CG$G_MAS_G (count DO_NBR على مستوى التقرير) - spec D6.',
           'العنوان الفرعي: أذون التسليم لوكيل الشحن CF_SHPG_AGNT_NAME خلال الفترة من START_DT إلى END_DT (MI-MM-RRRR).'],
    decls=impr.PORT_NAME_TRIGGER_DECL,
    layout=['Layout of SPSS8260.rdf (Portrait, right to left):',
            '  margin : port name (V_PORT_NAME_SEC1), title P_MODULE_NAME, footer رقم التقرير + page',
            '  header : أذون التسليم لوكيل الشحن F_SHPG_AGNT_NAME خلال الفترة من F_START_DT إلى F_END_DT',
            '  CG$G_SEA_DLVY_ORDERS1 (row): ' + ', '.join(SPSS8260_HEADINGS),
            '  total : CS_CG$G_MAS_G'],
    formulas=impr.PORT_NAME_TRIGGER,
    vars=r"""        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_p_shpg_agnt_nbr      VARCHAR2 (100) := TRIM (P_PARAMETER2);
        v_start_dt             DATE := TO_DATE (P_PARAMETER3, 'YYYY-MM-MI');
        v_end_dt               DATE := TO_DATE (P_PARAMETER4, 'YYYY-MM-MI');
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER5;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER6;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_agent_name           VARCHAR2 (300);   -- CF_SHPG_AGNT_NAME
        v_title                VARCHAR2 (1000);  -- B_21 / B_22 / B_23 + fields
        v_counter              NUMBER := 0;      -- CS_CG$G_MAS_G
""",
    init=r"""
        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        -- CF_SHPG_AGNT_NAMEFormula (MAX: no ORA-01403 on an unknown agent)
        SELECT MAX (AGNT_ARBC_NAME) INTO v_agent_name FROM SHPG_AGNTS WHERE SHPG_AGNT_NBR = v_p_shpg_agnt_nbr;
        v_title := 'أذون التسليم لوكيل الشحن ' || v_agent_name || ' خلال الفترة من ' || TO_CHAR (v_start_dt, 'MI-MM-YYYY')
                   || ' إلى ' || TO_CHAR (v_end_dt, 'MI-MM-YYYY');
""",
    header=impr.standard_header(subtitle='v_title'),
    data=r"""
        dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>""" + '</th><th>'.join(SPSS8260_HEADINGS) + r"""</th></tr></thead><tbody>');
        -- CG$Q_SEA_DLVY_ORDERS من الـ RDF، نفس الـ FROM / WHERE
        FOR q IN (SELECT SDO.DO_NBR DO_NBR, SDO.DO_ISS_DT DO_ISS_DT, CG.RV_MEANING DO_STA_CDM,
                         L_BO.OWNER_NAME L_BO_OWNER_NAME, L_SHP.VSSL_ARBC_NAME L_SHP_VSSL_ARBC_NAME,
                         L_TVM.VYG_DT L_TVM_VYG_DT, L_TVM.VYG_NBR L_TVM_VYG_NBR, SDO.VYG_MFST_NBR VYG_MFST_NBR,
                         SDO.VYG_MFST_DT VYG_MFST_DT
                    FROM CG_REF_CODES CG, BL_OWNERS L_BO, SHIPS L_SHP, VSSL_MFSTS L_VM2, SHPMTS_TRNFR_MFSTS L_TVM,
                         SEA_DLVY_ORDERS SDO
                   WHERE SDO.PORT_CD = v_p_curr_port_cd AND SDO.SHPG_AGNT_NBR = v_p_shpg_agnt_nbr AND
                         TO_CHAR (SDO.DO_ISS_DT, 'YYYY-MM-MI') >= TO_CHAR (v_start_dt, 'YYYY-MM-MI') AND
                         TO_CHAR (SDO.DO_ISS_DT, 'YYYY-MM-MI') <= TO_CHAR (v_end_dt, 'YYYY-MM-MI') AND
                         SDO.MFST_PORT_CD = L_TVM.SRCE_PORT_CD AND SDO.VYG_MFST_NBR = L_TVM.VYG_MFST_NBR AND
                         SDO.VYG_MFST_DT = L_TVM.VYG_MFST_DT AND L_TVM.SRCE_PORT_CD = L_VM2.PORT_CD AND
                         L_TVM.VSSL_MFST_TYPE = L_VM2.MFST_TYPE AND L_TVM.VSSL_MFST_NBR = L_VM2.MFST_NBR AND
                         L_TVM.VSSL_MFST_DT = L_VM2.MFST_DT AND L_VM2.PORT_CD = L_SHP.PORT_CD AND
                         L_VM2.SHIP_CD = L_SHP.SHIP_CD AND SDO.MFST_PORT_CD = L_BO.PORT_CD AND
                         SDO.MFST_TYPE = L_BO.MFST_TYPE AND SDO.MFST_NBR = L_BO.MFST_NBR AND SDO.MFST_DT = L_BO.MFST_DT AND
                         SDO.OWNER_NBR = L_BO.OWNER_NBR AND
                         CG.RV_DOMAIN = 'DLVY_ORDER_STATUS' AND CG.RV_LOW_VALUE = SDO.DO_STA_CD
                   ORDER BY SDO.DO_ISS_DT, SDO.DO_NBR)
        LOOP
            v_counter := v_counter + 1;
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (v_counter) || HTML_CELL (q.DO_NBR)
                                     || HTML_CELL (TO_CHAR (q.DO_ISS_DT, 'MI-MM-YYYY'))
                                     || HTML_CELL (q.DO_STA_CDM, 'text-align:right;')
                                     || HTML_CELL (q.L_BO_OWNER_NAME, 'text-align:right;')
                                     || HTML_CELL (q.L_SHP_VSSL_ARBC_NAME, 'text-align:right;')
                                     || HTML_CELL (q.L_TVM_VYG_NBR)
                                     || HTML_CELL (TO_CHAR (q.L_TVM_VYG_DT, 'MI-MM-YYYY'))
                                     || HTML_CELL (q.VYG_MFST_NBR)
                                     || HTML_CELL (TO_CHAR (q.VYG_MFST_DT, 'MI-MM-YYYY')) || '</tr>');
        END LOOP;
        dbms_lob.append (retVal, '</tbody></table>');
        -- CS_CG$G_MAS_G
        dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                 || LABEL_VALUE ('الإجمالي:', v_counter) || '</td></tr></tbody></table>');
""")


# ----------------------------------------------------------------------------- SPSS8270 (report screen SPSS8270)
# Transfer voyages (train) from one source port in a period: CG$Q_TRNFR_ITEMS (SELECT DISTINCT, outer joins) with
# break groups CG$G_G1 (voyage + letter) > G_VYG_MFST_NBR > G_MFST_NBR (BL) > G_PORT_CD (item); the layout repeats
# CG$G_G1 only: one row per voyage with CS_COUNT_MFST, CS_SUM_BL_SEQ, CF_SUM_CONTANUR, CS_SUM_CAR_NUM. Landscape.
SPSS8270_HEADINGS = ('رقم الرحلة', 'تاريخها', 'خطاب التحويل', 'التاريخ', 'تاريخ الوصول', 'تاريخ التفريغ',
                     'عدد المانفستات', 'عدد البوالص', 'عدد الحاويات', 'عدد المركبات')
SPSS8270 = dict(
    name='SPSS8270', folder='SPSS8270', file='SPSS8270.xml', date='2026-12-10',
    query='CG$Q_TRNFR_ITEMS (SHPMTS_TRNFR_LETRS, SHPMTS_TRNFR_MFSTS, SHPMTS_TRNFR_ITEMS, VSSL_BL_ITEMS, SEA_GOODS_TYPES) + '
          'CS_COUNT_MFST / CS_SUM_BL_SEQ / CF_SUM_CONTANUR / CS_SUM_CAR_NUM (CF_CAR_NUM) / V_NAME',
    title='تقرير رحلات نقل إرساليات إلى جمرك آخر (القطار) خلال فترة',
    caller='page 8270 through SPSS8270.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS8270/spss8270_body.sql).',
    params=[('P_PORT_CD', 'جمرك المصدر (STL.SRCE_PORT_CD)'),
            ('START_DT', "من تاريخ هجري 'YYYY-MM-MI'"),
            ('END_DT', "إلى تاريخ هجري 'YYYY-MM-MI'"),
            ('P_CURR_PORT_CD', 'جمرك المستخدم (اسم الجمرك في رأس التقرير)'),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير')],
    notes=['الـ FROM / WHERE زي CG$Q_TRNFR_ITEMS بالحرف (outer joins)، الفترة بـ RRRR-MM-MI زي الأصل (spec D3).',
           'الـ break groups اتحولت لـ GROUP BY على أعمدة CG$G_G1: المانفستات = COUNT(DISTINCT) مانفيست النقل، البوالص = '
           'COUNT(DISTINCT) مفتاح البوليصة تحت المانفيست، المركبات = COUNT(DISTINCT) سطور الصنف اللي MARK_REQ = 1 '
           '(CF_CAR_NUM)، الحاويات = CF_SUM_CONTANURFormula بنفس الكود.',
           'الترتيب = ترتيب الـ break الافتراضي (تصاعدي على أعمدة CG$G_G1).'],
    decls=impr.PORT_NAME_TRIGGER_DECL
          + "    FUNCTION CF_SUM_CONTANURFormula (P_SRCE_PORT_CD NUMBER, P_VYG_NBR NUMBER, P_VYG_DT DATE) RETURN NUMBER;\n",
    layout=['Layout of SPSS8270.rdf (Landscape, right to left):',
            '  margin : port name (V_PORT_NAME_SEC1), title P_MODULE_NAME, V_NAME (period), footer رقم التقرير + page',
            '  R_CG$G_G1 (row): ' + ', '.join(SPSS8270_HEADINGS)],
    formulas=impr.PORT_NAME_TRIGGER + r"""
    -- CF_SUM_CONTANURFormula من الـ RDF: عدد الحاويات المميزة لرحلة النقل
    FUNCTION CF_SUM_CONTANURFormula (P_SRCE_PORT_CD NUMBER, P_VYG_NBR NUMBER, P_VYG_DT DATE) RETURN NUMBER IS
    TOT_CNTNRS NUMBER := 0;
    BEGIN
     SELECT COUNT(*) INTO TOT_CNTNRS FROM
     (SELECT DISTINCT VBI.PORT_CD,VBI.MFST_TYPE,VBI.MFST_NBR,VBI.MFST_DT,VBI.CNTNR_SEQ
      FROM VSSL_BL_ITEMS VBI,SHPMTS_TRNFR_ITEMS TI,SHPMTS_TRNFR_MFSTS TM
      WHERE TM.SRCE_PORT_CD = P_SRCE_PORT_CD
      AND  TM.VYG_NBR = P_VYG_NBR
      AND  TM.VYG_DT = P_VYG_DT
      AND TM.SRCE_PORT_CD = TI.SRCE_PORT_CD
      AND TM.VYG_MFST_NBR = TI.VYG_MFST_NBR
      AND TM.VYG_MFST_DT = TI.VYG_MFST_DT
      AND TI.SRCE_PORT_CD = VBI.PORT_CD
      AND TI.MFST_TYPE = VBI.MFST_TYPE
      AND TI.VSSL_MFST_NBR = VBI.MFST_NBR
      AND TI.VSSL_MFST_DT = VBI.MFST_DT
      AND TI.BL_SEQ = VBI.BL_SEQ
      AND TI.BL_ITEM_SEQ = VBI.ITEM_SEQ
      AND VBI.CNTNR_SEQ IS NOT NULL);
      RETURN TOT_CNTNRS;
    END CF_SUM_CONTANURFormula;
""",
    vars=r"""        v_p_port_cd            VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_start_dt             DATE := TO_DATE (P_PARAMETER2, 'YYYY-MM-MI');
        v_end_dt               DATE := TO_DATE (P_PARAMETER3, 'YYYY-MM-MI');
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER4);
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER5;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER6;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_title                VARCHAR2 (1000);  -- V_NAME
""",
    init=r"""
        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        -- V_NAMEFormula
        IF v_start_dt IS NOT NULL THEN
            v_title := ' خلال الفترة من تاريخ ' || TO_CHAR (v_start_dt, 'MI-MM-YYYY') || '  الى تاريخ '
                       || TO_CHAR (v_end_dt, 'MI-MM-YYYY');
        END IF;
""",
    header=impr.standard_header(subtitle='v_title'),
    data=r"""
        dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>""" + '</th><th>'.join(SPSS8270_HEADINGS) + r"""</th></tr></thead><tbody>');
        -- CG$Q_TRNFR_ITEMS من الـ RDF (نفس الـ FROM / WHERE)، مجمّعة على CG$G_G1
        FOR q IN (SELECT SRCE_PORT_CD, VYG_NBR, VYG_DT, TRNF_LETR_NBR, LETR_SUB_NBR, TRNF_LETR_DT, VYG_ARVL_DT, VYG_UNLD_DT,
                         COUNT (DISTINCT CASE WHEN VYG_MFST_NBR IS NOT NULL
                                              THEN VYG_MFST_NBR || '/' || TO_CHAR (VYG_MFST_DT, 'YYYYMMDD') END) CS_COUNT_MFST,
                         COUNT (DISTINCT CASE WHEN BL_SEQ IS NOT NULL
                                              THEN VYG_MFST_NBR || '/' || TO_CHAR (VYG_MFST_DT, 'YYYYMMDD') || '/' || PORT_CD
                                                   || '/' || MFST_TYPE || '/' || MFST_NBR || '/' || TO_CHAR (MFST_DT, 'YYYYMMDD')
                                                   || '/' || BL_SEQ END) CS_SUM_BL_SEQ,
                         COUNT (DISTINCT CASE WHEN MARK_REQ = 1
                                              THEN VYG_MFST_NBR || '/' || TO_CHAR (VYG_MFST_DT, 'YYYYMMDD') || '/' || PORT_CD
                                                   || '/' || MFST_TYPE || '/' || MFST_NBR || '/' || TO_CHAR (MFST_DT, 'YYYYMMDD')
                                                   || '/' || BL_SEQ || '/' || ITEM_SEQ || '/' || CNTNR_SEQ END) CS_SUM_CAR_NUM
                    FROM (SELECT DISTINCT STL.SRCE_PORT_CD SRCE_PORT_CD, STL.VYG_NBR VYG_NBR, STL.VYG_DT VYG_DT,
                                 STL.TRNF_LETR_NBR TRNF_LETR_NBR, STL.LETR_SUB_NBR LETR_SUB_NBR, STL.TRNF_LETR_DT TRNF_LETR_DT,
                                 STL.VYG_ARVL_DT VYG_ARVL_DT, STL.VYG_UNLD_DT VYG_UNLD_DT, TM.VYG_MFST_NBR, TM.VYG_MFST_DT,
                                 VBI.PORT_CD, VBI.MFST_TYPE, VBI.MFST_NBR, VBI.MFST_DT, VBI.CNTNR_SEQ, TI.BL_SEQ,
                                 VBI.ITEM_SEQ, SGT.MARK_REQ
                            FROM SHPMTS_TRNFR_LETRS STL, SHPMTS_TRNFR_MFSTS TM, VSSL_BL_ITEMS VBI, SHPMTS_TRNFR_ITEMS TI,
                                 SEA_GOODS_TYPES SGT
                           WHERE STL.SRCE_PORT_CD = v_p_port_cd AND
                                 TO_CHAR (STL.VYG_DT, 'YYYY-MM-MI') >= TO_CHAR (v_start_dt, 'YYYY-MM-MI') AND
                                 TO_CHAR (STL.VYG_DT, 'YYYY-MM-MI') <= TO_CHAR (v_end_dt, 'YYYY-MM-MI')
                             AND STL.SRCE_PORT_CD = TM.SRCE_PORT_CD (+) AND STL.VYG_NBR = TM.VYG_NBR (+)
                             AND STL.VYG_DT = TM.VYG_DT (+)
                             AND TM.SRCE_PORT_CD = TI.SRCE_PORT_CD (+) AND TM.VYG_MFST_NBR = TI.VYG_MFST_NBR (+)
                             AND TM.VYG_MFST_DT = TI.VYG_MFST_DT (+)
                             AND TI.SRCE_PORT_CD = VBI.PORT_CD (+) AND TI.MFST_TYPE = VBI.MFST_TYPE (+)
                             AND TI.VSSL_MFST_NBR = VBI.MFST_NBR (+) AND TI.VSSL_MFST_DT = VBI.MFST_DT (+)
                             AND TI.BL_SEQ = VBI.BL_SEQ (+) AND TI.BL_ITEM_SEQ = VBI.ITEM_SEQ (+)
                             AND VBI.GDS_TYPE_CD = SGT.GDS_TYPE_CD (+))
                   GROUP BY SRCE_PORT_CD, VYG_NBR, VYG_DT, TRNF_LETR_NBR, LETR_SUB_NBR, TRNF_LETR_DT, VYG_ARVL_DT, VYG_UNLD_DT
                   ORDER BY SRCE_PORT_CD, VYG_NBR, VYG_DT, TRNF_LETR_NBR, LETR_SUB_NBR, TRNF_LETR_DT, VYG_ARVL_DT, VYG_UNLD_DT)
        LOOP
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.VYG_NBR)
                                     || HTML_CELL (TO_CHAR (q.VYG_DT, 'MI-MM-YYYY'))
                                     || HTML_CELL (q.TRNF_LETR_NBR || CASE WHEN q.LETR_SUB_NBR IS NOT NULL THEN ' / ' || q.LETR_SUB_NBR END)
                                     || HTML_CELL (TO_CHAR (q.TRNF_LETR_DT, 'MI-MM-YYYY'))
                                     || HTML_CELL (TO_CHAR (q.VYG_ARVL_DT, 'MI-MM-YYYY'))
                                     || HTML_CELL (TO_CHAR (q.VYG_UNLD_DT, 'MI-MM-YYYY'))
                                     || HTML_CELL (q.CS_COUNT_MFST)
                                     || HTML_CELL (q.CS_SUM_BL_SEQ)
                                     || HTML_CELL (CF_SUM_CONTANURFormula (q.SRCE_PORT_CD, q.VYG_NBR, q.VYG_DT))
                                     || HTML_CELL (q.CS_SUM_CAR_NUM) || '</tr>');
        END LOOP;
        dbms_lob.append (retVal, '</tbody></table>');
""")


# ----------------------------------------------------------------------------- SPSS8304 (report screen SPSS8304)
# BLs of one manifest referred to the storage area (VB.STRG_LOC_CD IN (1,2)): Q_1 with groups G_PORT_CD1 (manifest)
# > G_L_VB_MFST_NBR (BL + CF_1 / STRG_NBR / STRG_DT) > G_MFST_NBR (item row). Landscape.
SPSS8304_ITEM_HEADINGS = ('مسلسل', 'وصف الصنف', 'العلامة المميزة / الشاسية', 'الكمية', 'نوع الطرد', 'الوزن',
                          'علامة الحاوية', 'نوع الحاوية')
SPSS8304 = dict(
    name='SPSS8304', folder='SPSS8304', file='SPSS8304.xml', date='2026-12-10',
    query='Q_1 (VSSL_MFSTS, VSSL_BLS, VSSL_BL_ITEMS, VSSL_CNTNRS, CNTNR_TYPES, PKG_TYPES, SHIPS, SHPG_AGNTS) + '
          'CF_1 (CG_REF_CODES) / STRG_NBR / STRG_DT (BA_STRG_REQ_ITEMS)',
    title='تقرير بوالص مانفيست محالة الى منطقة الإيداع',
    caller='page 8304 through SPSS8304.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS8304/spss8304_body.sql).',
    params=[('P_PORT_CD', 'جمرك المانفيست (الفورم بيبعته باسم P_CURR_PORT_CD - spec D3)'),
            ('P_MFST_TYPE', 'نوع المانفيست'),
            ('P_MFST_NBR', 'رقم المانفيست'),
            ('P_MFST_DT', "تاريخ المانفيست 'YYYY-MM-MI' (الفورم بيبعته 'MI-MM-RRRR')"),
            ('P_CURR_PORT_CD', 'جمرك المستخدم (اسم الجمرك في رأس التقرير)'),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير')],
    notes=['الـ FROM / WHERE زي Q_1 بالحرف (VB.STRG_LOC_CD IN (1,2)، الحاوية ونوعها outer). الـ RDF بيفلتر بـ NVL على '
           'P_PORT_CD اللي الفورم مش بيبعته (بيبعت الجمرك باسم P_CURR_PORT_CD): هنا الجمرك فلتر زي عدّ الفورم (spec D3). '
           'التاريخ على اليوم YYYY-MM-MI زي باقي SPSS81xx.',
           'CF_1Formula بالكود الأصلي (RV_DOMAIN = ''SHPMT TYPE'' بمسافة - spec D5). STRG_NBRFormula / STRG_DTFormula '
           'بالكود الأصلي + TOO_MANY_ROWS -> NULL (الـ RDF كان بيقع؛ STRG_DT من غير فلتر تاريخ :MFST_DT = :MFST_DT - spec D6).',
           'الترتيب = ترتيب الـ break (المانفيست، BL_SEQ، ITEM_SEQ)؛ الـ RDF من غير ORDER BY. مانفيست في صفحة '
           '(maxRecordsPerPage 1) والبوليصة كمان في الـ RDF؛ هنا البوالص ورا بعض (spec D7).',
           'BeforeReport (ALTER SESSION NLS_DATE_FORMAT) مش لازم.'],
    decls=impr.PORT_NAME_TRIGGER_DECL
          + "    FUNCTION CF_1Formula (P_SHPMT_TYPE_CD NUMBER) RETURN VARCHAR2;\n"
          + "    FUNCTION STRG_NBRFormula (P_MFST_DT DATE, P_MFST_NBR NUMBER, P_MFST_TYPE NUMBER, P_BL_SEQ NUMBER) RETURN VARCHAR2;\n"
          + "    FUNCTION STRG_DTFormula (P_MFST_DT DATE, P_MFST_NBR NUMBER, P_MFST_TYPE NUMBER, P_BL_SEQ NUMBER) RETURN DATE;\n",
    layout=['Layout of SPSS8304.rdf (Landscape, right to left):',
            '  margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name (V_PORT_NAME_SEC1),',
            '           title P_MODULE_NAME, footer رقم التقرير / تاريخه هـ / م + page',
            '  R_1 (G_PORT_CD1, manifest): رقم المنافيست, تاريخ المنافيست, الباخرة, الوكيل الملاحي, رقم الرحلة,',
            '           تاريخ الوصول, تاريخ انتهاء التفريغ',
            '  R_3 (G_L_VB_MFST_NBR, BL): مسلسل البوليصة, الرقم الأصلي, إجمالي الأصناف, الوزن, نوع الإرسالية (CF_1),',
            '           رقم الطلب (STRG_NBR), تاريخ الطلب (STRG_DT)',
            '  R_2 (G_MFST_NBR, item): ' + ', '.join(SPSS8304_ITEM_HEADINGS)],
    formulas=impr.PORT_NAME_TRIGGER + r"""
    -- CF_1Formula من الـ RDF: وصف نوع الإرسالية (الدومين مكتوب 'SHPMT TYPE' بمسافة زي الأصل - spec D5)
    FUNCTION CF_1Formula (P_SHPMT_TYPE_CD NUMBER) RETURN VARCHAR2 IS
    X VARCHAR2 (100);
    BEGIN
     SELECT RV_MEANING
     INTO X
     FROM CG_REF_CODES
     WHERE RV_DOMAIN='SHPMT TYPE'
     AND RV_LOW_VALUE = P_SHPMT_TYPE_CD;
     RETURN (X);
    EXCEPTION
     WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
      RETURN (NULL);
    END CF_1Formula;

    -- STRG_NBRFormula من الـ RDF: رقم طلب الإيداع للبوليصة
    FUNCTION STRG_NBRFormula (P_MFST_DT DATE, P_MFST_NBR NUMBER, P_MFST_TYPE NUMBER, P_BL_SEQ NUMBER) RETURN VARCHAR2 IS
    X VARCHAR2 (50);
    BEGIN
     SELECT DISTINCT (STRG_REQ_NBR) INTO X
     FROM BA_STRG_REQ_ITEMS
     WHERE TO_CHAR (MFST_DT, 'MI\MM\RRRR') = TO_CHAR (P_MFST_DT, 'MI\MM\RRRR')
     AND BA_STRG_REQ_ITEMS.MFST_NBR = P_MFST_NBR
     AND BA_STRG_REQ_ITEMS.MFST_TYPE = P_MFST_TYPE
     AND BA_STRG_REQ_ITEMS.BL_SEQ = P_BL_SEQ;
     RETURN (X);
    EXCEPTION
     WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN   -- TOO_MANY_ROWS: الـ RDF كان بيقع (spec D6)
      RETURN (NULL);
    END STRG_NBRFormula;

    -- STRG_DTFormula من الـ RDF: تاريخ طلب الإيداع (الأصل :MFST_DT = :MFST_DT يعني من غير فلتر تاريخ - spec D6)
    FUNCTION STRG_DTFormula (P_MFST_DT DATE, P_MFST_NBR NUMBER, P_MFST_TYPE NUMBER, P_BL_SEQ NUMBER) RETURN DATE IS
    X DATE;
    BEGIN
     SELECT DISTINCT (STRG_REQ_DT) INTO X
     FROM BA_STRG_REQ_ITEMS
     WHERE P_MFST_DT = P_MFST_DT
     AND BA_STRG_REQ_ITEMS.MFST_NBR = P_MFST_NBR
     AND BA_STRG_REQ_ITEMS.MFST_TYPE = P_MFST_TYPE
     AND BA_STRG_REQ_ITEMS.BL_SEQ = P_BL_SEQ;
     RETURN (X);
    EXCEPTION
     WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
      RETURN (NULL);
    END STRG_DTFormula;
""",
    vars=r"""        v_p_port_cd            VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_p_mfst_type          VARCHAR2 (100) := TRIM (P_PARAMETER2);
        v_p_mfst_nbr           VARCHAR2 (100) := TRIM (P_PARAMETER3);
        v_p_mfst_dt            DATE := TO_DATE (P_PARAMETER4, 'YYYY-MM-MI');
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER5);
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER6;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER7;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_prev_mfst            VARCHAR2 (4000);  -- G_PORT_CD1 اللي فات (break)
        v_prev_bl              VARCHAR2 (4000);  -- G_L_VB_MFST_NBR اللي فات (break)
""",
    init="\n        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);\n",
    header=impr.standard_header(),
    data=r"""
        -- Q_1 من الـ RDF (أعمدة الـ layout)، نفس الـ FROM / WHERE
        FOR q IN (SELECT VBI.MFST_NBR MFST_NBR,
                         VBI.MFST_DT MFST_DT,
                         VBI.MFST_TYPE MFST_TYPE,
                         ' '||L_SHP.VSSL_ARBC_NAME L_SHP_VSSL_ARBC_NAME,
                         ' '||L_SHAG.AGNT_ARBC_NAME L_SHAG_AGNT_ARBC_NAME,
                         VM.VYG_NBR VYG_NBR,
                         VM.ARRVL_DT ARRVL_DT,
                         VM.UNLD_DT VM_UNLD_DT,
                         VBI.BL_SEQ BL_SEQ,
                         VB.BL_NBR BL_NBR,
                         VB.BL_TOT_ITEMS BL_TOT_ITEMS,
                         VB.BL_TOT_KG_WGT BL_TOT_KG_WGT,
                         VB.SHPMT_TYPE_CD SHPMT_TYPE_CD,
                         VBI.ITEM_SEQ ITEM_SEQ,
                         ' '||VBI.ITEM_GDS_DESC ITEM_GDS_DESC,
                         ' '||VBI.ITEM_MARK ITEM_MARK,
                         VBI.ACTL_QTY ACTL_QTY,
                         ' '||L_PT.PKG_TYPE_DESC L_PT_PKG_TYPE_DESC,
                         VBI.ACTL_WGT ACTL_WGT,
                         VC.CNTNR_MRK CNTNR_MRK,
                         ' '||L_CNTT.CNTNR_TYPE L_CNTT_CNTNR_TYPE
                    FROM SHPG_AGNTS L_SHAG,
                         SHIPS L_SHP,
                         VSSL_MFSTS VM,
                         VSSL_BLS VB,
                         PKG_TYPES L_PT,
                         CNTNR_TYPES L_CNTT,
                         VSSL_CNTNRS VC,
                         VSSL_BL_ITEMS VBI
                   WHERE VM.PORT_CD = L_SHP.PORT_CD AND
                         VM.SHIP_CD = L_SHP.SHIP_CD AND
                         VM.SHPG_AGNT_NBR = L_SHAG.SHPG_AGNT_NBR AND
                         VB.STRG_LOC_CD IN (1,2) AND
                         VM.PORT_CD = VB.PORT_CD AND
                         VM.MFST_TYPE = VB.MFST_TYPE AND
                         VM.MFST_NBR = VB.MFST_NBR AND
                         VM.MFST_DT = VB.MFST_DT AND
                         VB.PORT_CD = VBI.PORT_CD AND
                         VB.MFST_TYPE = VBI.MFST_TYPE AND
                         VB.MFST_NBR = VBI.MFST_NBR AND
                         VB.MFST_DT = VBI.MFST_DT AND
                         VB.BL_SEQ = VBI.BL_SEQ AND
                         VBI.PORT_CD = VC.PORT_CD (+) AND
                         VBI.MFST_TYPE = VC.MFST_TYPE (+) AND
                         VBI.MFST_NBR = VC.MFST_NBR (+) AND
                         VBI.MFST_DT = VC.MFST_DT (+) AND
                         VBI.CNTNR_SEQ = VC.CNTNR_SEQ (+) AND
                         VC.CNTNR_TYPE_CD = L_CNTT.CNTNR_TYPE_CD (+) AND
                         VBI.PKG_TYPE_CD = L_PT.PKG_TYPE_CD AND
                         VM.MFST_TYPE = NVL (v_p_mfst_type, VM.MFST_TYPE) AND
                         VM.MFST_NBR = NVL (v_p_mfst_nbr, VM.MFST_NBR) AND
                         TO_CHAR (VM.MFST_DT, 'YYYY-MM-MI') = NVL (TO_CHAR (v_p_mfst_dt, 'YYYY-MM-MI'), TO_CHAR (VM.MFST_DT, 'YYYY-MM-MI')) AND
                         VM.PORT_CD = NVL (v_p_port_cd, VM.PORT_CD)
                   ORDER BY VBI.MFST_NBR, VBI.MFST_DT, VBI.BL_SEQ, VBI.ITEM_SEQ)
        LOOP
            -- R_1 (G_PORT_CD1): break on the manifest
            IF v_prev_mfst IS NULL OR v_prev_mfst <> q.MFST_NBR || '|' || TO_CHAR (q.MFST_DT, 'YYYY-MM-MI') THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_mfst := q.MFST_NBR || '|' || TO_CHAR (q.MFST_DT, 'YYYY-MM-MI');
                v_prev_bl := NULL;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:1px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('رقم المنافيست :', q.MFST_NBR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ المنافيست :', TO_CHAR (q.MFST_DT, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('رقم الرحلة :', q.VYG_NBR) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('الباخرة :', q.L_SHP_VSSL_ARBC_NAME) || '</td><td colspan="2">'
                                         || LABEL_VALUE ('الوكيل الملاحي :', q.L_SHAG_AGNT_ARBC_NAME) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('تاريخ الوصول :', TO_CHAR (q.ARRVL_DT, 'MI-MM-YYYY')) || '</td><td colspan="2">'
                                         || LABEL_VALUE ('تاريخ انتهاء التفريغ :', TO_CHAR (q.VM_UNLD_DT, 'MI-MM-YYYY'))
                                         || '</td></tr></tbody></table>');
            END IF;
            -- R_3 (G_L_VB_MFST_NBR): break on the BL
            IF v_prev_bl IS NULL OR v_prev_bl <> TO_CHAR (q.BL_SEQ) THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_bl := TO_CHAR (q.BL_SEQ);
                dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                         || LABEL_VALUE ('مسلسل البوليصة :', q.BL_SEQ) || '</td><td>'
                                         || LABEL_VALUE ('الرقم الأصلي البوليصة :', q.BL_NBR) || '</td><td>'
                                         || LABEL_VALUE ('نوع الإرسالية :', CF_1Formula (q.SHPMT_TYPE_CD)) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('إجمالي الأصناف بالبوليصة :', q.BL_TOT_ITEMS) || '</td><td>'
                                         || LABEL_VALUE ('الوزن :', q.BL_TOT_KG_WGT) || '</td><td></td></tr><tr><td>'
                                         || LABEL_VALUE ('رقم الطلب :', STRG_NBRFormula (q.MFST_DT, q.MFST_NBR, q.MFST_TYPE, q.BL_SEQ)) || '</td><td colspan="2">'
                                         || LABEL_VALUE ('تاريخ الطلب :', TO_CHAR (STRG_DTFormula (q.MFST_DT, q.MFST_NBR, q.MFST_TYPE, q.BL_SEQ), 'MI-MM-YYYY'))
                                         || '</td></tr></tbody></table>');
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>""" + '</th><th>'.join(SPSS8304_ITEM_HEADINGS) + r"""</th></tr></thead><tbody>');
            END IF;
            -- R_2 (G_MFST_NBR): one item row
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.ITEM_SEQ) || HTML_CELL (q.ITEM_GDS_DESC, 'text-align:right;')
                                     || HTML_CELL (q.ITEM_MARK, 'text-align:right;') || HTML_CELL (q.ACTL_QTY)
                                     || HTML_CELL (q.L_PT_PKG_TYPE_DESC, 'text-align:right;') || HTML_CELL (q.ACTL_WGT)
                                     || HTML_CELL (q.CNTNR_MRK) || HTML_CELL (q.L_CNTT_CNTNR_TYPE, 'text-align:right;') || '</tr>');
        END LOOP;
        IF v_prev_bl IS NOT NULL THEN
            dbms_lob.append (retVal, '</tbody></table>');
        END IF;
""")


# ----------------------------------------------------------------------------- SPSS8305 (report screen SPSS8305)
# All approved storage requests (REQ_STA_CD 4) in a period: CG$Q_STRG_ITEMS with groups CG$G_STRG_REQS (request +
# CG$CF_GOODS_ORIGIN / CG$CF_STRG_DIRECTION) > CG$G_VSSL_BLS (manifest, ship, BL) > CG$G_STRG_ITEMS (stored item row).
SPSS8305_ITEM_HEADINGS = ('م', 'وصف الصنف', 'الكمية المخزنة', 'نوع الوحدة', 'الوزن المخزن', 'علامة الحاوية',
                          'نوع الحاوية')
SPSS8305 = dict(
    name='SPSS8305', folder='SPSS8305', file='SPSS8305.xml', date='2026-12-10',
    query='CG$Q_STRG_ITEMS (BA_STRG_REQS, BA_STRG_REQ_ITEMS, PKG_TYPES, SHIPS, VSSL_MFSTS, VSSL_BLS, CNTNR_TYPES, '
          'VSSL_CNTNRS, VSSL_BL_ITEMS, SEA_GOODS_TYPES) + CG$CF_GOODS_ORIGIN / CG$CF_STRG_DIRECTION (CG_REF_CODES) / CF_1',
    title='تقرير بجميع طلبات التخزين في الايداع خلال فترة',
    caller='page 8305 through SPSS8305.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS8305/spss8305_body.sql).',
    params=[('CG$P_START_DATE', "من تاريخ هجري 'YYYY-MM-MI' (اختياري)"),
            ('CG$P_END_DATE', "إلى تاريخ هجري 'YYYY-MM-MI' (اختياري)"),
            ('CG$P_GOODS_ORIGIN', 'جهة ورود البضاعة (فاضي = الكل)'),
            ('IMPR_NBR', 'رقم المستورد (كان جوه P_ADD_WHERE - spec D2)'),
            ('OWNER_NAME', 'جزء من اسم المالك (كان جوه P_ADD_WHERE - spec D2)'),
            ('P_CURR_PORT_CD', 'جمرك المستخدم (اسم الجمرك في رأس التقرير)'),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير')],
    notes=['الـ FROM / WHERE زي CG$Q_STRG_ITEMS بالحرف؛ &P_ADD_WHERE (نص SQL فيه رقم المستورد أو اسم المالك متلزق) '
           'اتحول لشرطين bind (spec D2). من غير فلتر جمرك زي الأصل (spec D5).',
           'CG$CF_GOODS_ORIGIN / CG$CF_STRG_DIRECTION بالكود الأصلي + NO_DATA_FOUND -> NULL. CF_1 = عنوان الفترة.',
           'الترتيب = ترتيب الـ break (الطلب، البوليصة، الصنف)؛ الـ RDF من غير ORDER BY.'],
    decls=impr.PORT_NAME_TRIGGER_DECL
          + "    FUNCTION CG$CF_GOODS_ORIGIN (P_GOODS_ORIGIN_CD NUMBER) RETURN VARCHAR2;\n"
          + "    FUNCTION CG$CF_STRG_DIRECTION (P_STRG_DIRECTION_CD NUMBER) RETURN VARCHAR2;\n",
    layout=['Layout of SPSS8305.rdf (right to left):',
            '  margin : port name, title P_MODULE_NAME, CF_1 (period), footer رقم التقرير / التاريخ + page',
            '  R_CG$G_STRG_REQS (request): طلب التخزين, تاريخ الطلب, المالك, الغرض من الايداع, جهة ورود البضاعة',
            '  R_CG$G_VSSL_BLS (BL): رقم مانفيست الباخرة, الباخرة, التسلسل, البوليصة',
            '  R_CG$G_STRG_ITEMS (item): ' + ', '.join(SPSS8305_ITEM_HEADINGS)],
    formulas=impr.PORT_NAME_TRIGGER + r"""
    -- CG$CF_GOODS_ORIGIN من الـ RDF: وصف جهة ورود البضاعة
    FUNCTION CG$CF_GOODS_ORIGIN (P_GOODS_ORIGIN_CD NUMBER) RETURN VARCHAR2 IS
    CS_RETURN_VAR VARCHAR2 (255);
    BEGIN
     SELECT RV_MEANING INTO CS_RETURN_VAR FROM CG_REF_CODES
     WHERE RV_DOMAIN = 'BA_GDS_ORIGINS' AND RV_LOW_VALUE = P_GOODS_ORIGIN_CD;
     RETURN CS_RETURN_VAR;
    EXCEPTION
     WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
      RETURN NULL;
    END CG$CF_GOODS_ORIGIN;

    -- CG$CF_STRG_DIRECTION من الـ RDF: وصف الغرض من الإيداع
    FUNCTION CG$CF_STRG_DIRECTION (P_STRG_DIRECTION_CD NUMBER) RETURN VARCHAR2 IS
    CS_RETURN_VAR VARCHAR2 (255);
    BEGIN
     SELECT RV_MEANING INTO CS_RETURN_VAR FROM CG_REF_CODES
     WHERE RV_DOMAIN = 'BA_DIRECTION_TYPES' AND RV_LOW_VALUE = P_STRG_DIRECTION_CD;
     RETURN CS_RETURN_VAR;
    EXCEPTION
     WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
      RETURN NULL;
    END CG$CF_STRG_DIRECTION;
""",
    vars=r"""        v_start_dt             DATE := TO_DATE (P_PARAMETER1, 'YYYY-MM-MI');
        v_end_dt               DATE := TO_DATE (P_PARAMETER2, 'YYYY-MM-MI');
        v_goods_origin         VARCHAR2 (100) := TRIM (P_PARAMETER3);
        v_impr_nbr             VARCHAR2 (100) := TRIM (P_PARAMETER4);
        v_owner_name           VARCHAR2 (100) := TRIM (P_PARAMETER5);
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER6);
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER7;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER8;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_title                VARCHAR2 (1000);  -- CF_1
        v_prev_req             VARCHAR2 (4000);  -- CG$G_STRG_REQS اللي فات (break)
        v_prev_bl              VARCHAR2 (4000);  -- CG$G_VSSL_BLS اللي فات (break)
""",
    init=r"""
        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        -- CF_1Formula
        v_title := '  من تاريخ ' || TO_CHAR (v_start_dt, 'MI-MM-YYYY') || '  الى تاريخ ' || TO_CHAR (v_end_dt, 'MI-MM-YYYY');
""",
    header=impr.standard_header(subtitle='v_title'),
    data=r"""
        -- CG$Q_STRG_ITEMS من الـ RDF (أعمدة الـ layout)، نفس الـ FROM / WHERE؛ P_ADD_WHERE = شرطين bind (spec D2)
        FOR q IN (SELECT SRI.PORT_CD PORT_CD, SRI.STRG_REQ_NBR STRG_REQ_NBR, SRI.STRG_REQ_DT STRG_REQ_DT,
                         L_BASR.OWNER_NAME L_BASR_OWNER_NAME, L_BASR.STRG_DIRECTION_CD L_BASR_STRG_DIRECTION_CD,
                         L_BASR.GOODS_ORIGIN_CD L_BASR_GOODS_ORIGIN_CD, SRI.MFST_TYPE MFST_TYPE, SRI.MFST_NBR MFST_NBR,
                         SRI.MFST_DT MFST_DT, L_SHP.VSSL_ARBC_NAME L_SHP_VSSL_ARBC_NAME, SRI.BL_SEQ BL_SEQ,
                         L_VB.BL_NBR L_VB_BL_NBR, SRI.STRD_ITEM_SEQ STRD_ITEM_SEQ, SRI.GDS_DESC GDS_DESC,
                         SRI.ACTL_QTY ACTL_QTY, L_PT.PKG_TYPE_DESC L_PT_PKG_TYPE_DESC, SRI.ACTL_WGT ACTL_WGT,
                         L_VC.CNTNR_MRK L_VC_CNTNR_MRK, L_CNTT.CNTNR_TYPE L_CNTT_CNTNR_TYPE
                    FROM BA_STRG_REQS L_BASR,
                         PKG_TYPES L_PT,
                         SHIPS L_SHP,
                         VSSL_MFSTS L_VM,
                         VSSL_BLS L_VB,
                         CNTNR_TYPES L_CNTT,
                         VSSL_CNTNRS L_VC,
                         VSSL_BL_ITEMS L_VBI,
                         SEA_GOODS_TYPES L_SGT,
                         BA_STRG_REQ_ITEMS SRI
                   WHERE SRI.GDS_TYPE_CD = L_SGT.GDS_TYPE_CD AND
                         SRI.PORT_CD = L_VBI.PORT_CD (+) AND SRI.MFST_TYPE = L_VBI.MFST_TYPE (+) AND
                         SRI.MFST_NBR = L_VBI.MFST_NBR (+) AND SRI.MFST_DT = L_VBI.MFST_DT (+) AND
                         SRI.BL_SEQ = L_VBI.BL_SEQ (+) AND SRI.BL_ITEM_SEQ = L_VBI.ITEM_SEQ (+) AND
                         L_VBI.PORT_CD = L_VC.PORT_CD (+) AND L_VBI.MFST_TYPE = L_VC.MFST_TYPE (+) AND
                         L_VBI.MFST_NBR = L_VC.MFST_NBR (+) AND L_VBI.MFST_DT = L_VC.MFST_DT (+) AND
                         L_VBI.CNTNR_SEQ = L_VC.CNTNR_SEQ (+) AND
                         L_VC.CNTNR_TYPE_CD = L_CNTT.CNTNR_TYPE_CD (+) AND
                         L_VBI.PORT_CD = L_VB.PORT_CD (+) AND L_VBI.MFST_TYPE = L_VB.MFST_TYPE (+) AND
                         L_VBI.MFST_NBR = L_VB.MFST_NBR (+) AND L_VBI.MFST_DT = L_VB.MFST_DT (+) AND
                         L_VBI.BL_SEQ = L_VB.BL_SEQ (+) AND
                         L_VB.PORT_CD = L_VM.PORT_CD (+) AND L_VB.MFST_TYPE = L_VM.MFST_TYPE (+) AND
                         L_VB.MFST_NBR = L_VM.MFST_NBR (+) AND L_VB.MFST_DT = L_VM.MFST_DT (+) AND
                         L_VM.PORT_CD = L_SHP.PORT_CD (+) AND L_VM.SHIP_CD = L_SHP.SHIP_CD (+) AND
                         SRI.PKG_TYPE_CD = L_PT.PKG_TYPE_CD AND
                         L_BASR.GOODS_ORIGIN_CD = NVL (v_goods_origin, L_BASR.GOODS_ORIGIN_CD) AND
                         L_BASR.REQ_STA_CD = 4 AND
                         (TO_CHAR (L_BASR.STRG_REQ_DT, 'YYYY-MM-MI') >= TO_CHAR (v_start_dt, 'YYYY-MM-MI') OR v_start_dt IS NULL) AND
                         (TO_CHAR (L_BASR.STRG_REQ_DT, 'YYYY-MM-MI') <= TO_CHAR (v_end_dt, 'YYYY-MM-MI') OR v_end_dt IS NULL) AND
                         SRI.PORT_CD = L_BASR.PORT_CD AND
                         SRI.STRG_REQ_NBR = L_BASR.STRG_REQ_NBR AND
                         SRI.STRG_REQ_DT = L_BASR.STRG_REQ_DT AND
                         (v_impr_nbr IS NULL OR
                          EXISTS (SELECT NULL FROM BA_OWNERSHIPS
                                   WHERE PORT_CD = L_BASR.PORT_CD AND STRG_REQ_NBR = L_BASR.STRG_REQ_NBR
                                     AND STRG_REQ_DT = L_BASR.STRG_REQ_DT AND IMPR_NBR = v_impr_nbr)) AND
                         (v_owner_name IS NULL OR L_BASR.OWNER_NAME LIKE '%' || v_owner_name || '%')
                   ORDER BY SRI.STRG_REQ_NBR, SRI.STRG_REQ_DT, SRI.PORT_CD, SRI.MFST_NBR, SRI.MFST_DT, SRI.BL_SEQ,
                            SRI.STRD_ITEM_SEQ)
        LOOP
            -- R_CG$G_STRG_REQS: break on the request
            IF v_prev_req IS NULL OR v_prev_req <> q.PORT_CD || '|' || q.STRG_REQ_NBR || '|' || TO_CHAR (q.STRG_REQ_DT, 'YYYYMMDD') THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_req := q.PORT_CD || '|' || q.STRG_REQ_NBR || '|' || TO_CHAR (q.STRG_REQ_DT, 'YYYYMMDD');
                v_prev_bl := NULL;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:1px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('طلب التخزين :', q.STRG_REQ_NBR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ الطلب :', TO_CHAR (q.STRG_REQ_DT, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('جهة ورود البضاعة :', CG$CF_GOODS_ORIGIN (q.L_BASR_GOODS_ORIGIN_CD)) || '</td></tr><tr><td colspan="2">'
                                         || LABEL_VALUE ('المالك :', q.L_BASR_OWNER_NAME) || '</td><td>'
                                         || LABEL_VALUE ('الغرض من الايداع :', CG$CF_STRG_DIRECTION (q.L_BASR_STRG_DIRECTION_CD))
                                         || '</td></tr></tbody></table>');
            END IF;
            -- R_CG$G_VSSL_BLS: break on the BL
            IF v_prev_bl IS NULL OR v_prev_bl <> q.MFST_TYPE || '|' || q.MFST_NBR || '|' || TO_CHAR (q.MFST_DT, 'YYYYMMDD') || '|' || q.BL_SEQ THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_bl := q.MFST_TYPE || '|' || q.MFST_NBR || '|' || TO_CHAR (q.MFST_DT, 'YYYYMMDD') || '|' || q.BL_SEQ;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                         || LABEL_VALUE ('رقم مانفيست الباخرة :', q.MFST_NBR) || '</td><td>'
                                         || LABEL_VALUE ('الباخرة :', q.L_SHP_VSSL_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('التسلسل :', q.BL_SEQ) || '</td><td>'
                                         || LABEL_VALUE ('البوليصة :', q.L_VB_BL_NBR)
                                         || '</td></tr></tbody></table>');
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>""" + '</th><th>'.join(SPSS8305_ITEM_HEADINGS) + r"""</th></tr></thead><tbody>');
            END IF;
            -- R_CG$G_STRG_ITEMS: one stored item row
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.STRD_ITEM_SEQ) || HTML_CELL (q.GDS_DESC, 'text-align:right;')
                                     || HTML_CELL (q.ACTL_QTY) || HTML_CELL (q.L_PT_PKG_TYPE_DESC, 'text-align:right;')
                                     || HTML_CELL (q.ACTL_WGT) || HTML_CELL (q.L_VC_CNTNR_MRK)
                                     || HTML_CELL (q.L_CNTT_CNTNR_TYPE, 'text-align:right;') || '</tr>');
        END LOOP;
        IF v_prev_bl IS NOT NULL THEN
            dbms_lob.append (retVal, '</tbody></table>');
        END IF;
""")


# ----------------------------------------------------------------------------- SPSS8306 (report screen SPSS8306)
# All approved repackaging requests (REQ_STA_CD 4) in a period: CG$Q_REPKG_ITEMS with groups CG$G_REPKG_REQS
# (repackaging + storage request, CG$CF_GOODS_ORIGIN / CG$CF_STRG_DIRECTION) > CG$G_VSSL_BLS (manifest, ship, BL) >
# CG$G_STRG_ITEMS (stored item row) > G_RSLTD_ITEM_SEQ (resulting items of the repackaging).
SPSS8306_ITEM_HEADINGS = ('م', 'وصف الصنف', 'الكمية المخزنة', 'نوع الوحدة', 'الوزن المخزن', 'علامة الحاوية',
                          'نوع الحاوية')
SPSS8306_RESULT_HEADINGS = ('م', 'وصف صنف التغليف', 'الكمية الأصلية', 'الكمية الناتجة', 'وحدة التغليف', 'الوزن الأصلي',
                            'الوزن الناتج')
SPSS8306 = dict(
    name='SPSS8306', folder='SPSS8306', file='SPSS8306.xml', date='2026-12-10',
    query='CG$Q_REPKG_ITEMS (BA_REPKG_REQS, BA_STRG_REQS, BA_STRG_REQ_ITEMS, BA_RPKG_RSLTD_ITEMS, PKG_TYPES x2, SHIPS, '
          'VSSL_MFSTS, VSSL_BLS, CNTNR_TYPES, VSSL_CNTNRS, VSSL_BL_ITEMS) + CG$CF_GOODS_ORIGIN / CG$CF_STRG_DIRECTION (CG_REF_CODES) / CF_1',
    title='تقرير بجميع طلبات إعادة التغليف بمنطقة الايداع خلال فترة',
    caller='page 8306 through SPSS8306.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS8306/spss8306_body.sql).',
    params=[('CG$P_START_DATE', "من تاريخ هجري 'YYYY-MM-MI' (اختياري)"),
            ('CG$P_END_DATE', "إلى تاريخ هجري 'YYYY-MM-MI' (اختياري)"),
            ('CG$P_GOODS_ORIGIN', 'جهة ورود البضاعة (فاضي = الكل)'),
            ('P_CURR_PORT_CD', 'جمرك المستخدم (اسم الجمرك في رأس التقرير)'),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير')],
    notes=['الـ FROM / WHERE زي CG$Q_REPKG_ITEMS بالحرف (الفترة على REPKG_REQ_DT بصيغة RRRR-MM-MI زي الأصل - spec D4). '
           'من غير فلتر جمرك زي الأصل (spec D5).',
           'CG$CF_GOODS_ORIGIN / CG$CF_STRG_DIRECTION بالكود الأصلي + NO_DATA_FOUND -> NULL. CF_1 = عنوان الفترة.',
           'الترتيب = ترتيب الـ break (طلب إعادة التغليف، البوليصة، الصنف المخزن، الصنف الناتج)؛ الـ RDF من غير ORDER BY.'],
    decls=impr.PORT_NAME_TRIGGER_DECL
          + "    FUNCTION CG$CF_GOODS_ORIGIN (P_GOODS_ORIGIN_CD NUMBER) RETURN VARCHAR2;\n"
          + "    FUNCTION CG$CF_STRG_DIRECTION (P_STRG_DIRECTION_CD NUMBER) RETURN VARCHAR2;\n",
    layout=['Layout of SPSS8306.rdf (right to left):',
            '  margin : port name, title P_MODULE_NAME, CF_1 (period), footer رقم التقرير / التاريخ + page',
            '  R_CG$G_REPKG_REQS (request): طلب إعادة التغليف, تاريخ الطلب, طلب التخزين, تاريخ الطلب, المالك, الغرض من الإيداع, '
            'جهة ورود البضاعة',
            '  R_CG$G_VSSL_BLS (BL): رقم مانفيست الباخرة, الباخرة, التسلسل, البوليصة',
            '  R_CG$G_STRG_ITEMS (stored item): ' + ', '.join(SPSS8306_ITEM_HEADINGS),
            '  R_G_RSLTD_ITEM_SEQ (resulting item): ' + ', '.join(SPSS8306_RESULT_HEADINGS)],
    formulas=impr.PORT_NAME_TRIGGER + r"""
    -- CG$CF_GOODS_ORIGIN من الـ RDF: وصف جهة ورود البضاعة
    FUNCTION CG$CF_GOODS_ORIGIN (P_GOODS_ORIGIN_CD NUMBER) RETURN VARCHAR2 IS
    CS_RETURN_VAR VARCHAR2 (255);
    BEGIN
     SELECT RV_MEANING INTO CS_RETURN_VAR FROM CG_REF_CODES
     WHERE RV_DOMAIN = 'BA_GDS_ORIGINS' AND RV_LOW_VALUE = P_GOODS_ORIGIN_CD;
     RETURN CS_RETURN_VAR;
    EXCEPTION
     WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
      RETURN NULL;
    END CG$CF_GOODS_ORIGIN;

    -- CG$CF_STRG_DIRECTION من الـ RDF: وصف الغرض من الإيداع
    FUNCTION CG$CF_STRG_DIRECTION (P_STRG_DIRECTION_CD NUMBER) RETURN VARCHAR2 IS
    CS_RETURN_VAR VARCHAR2 (255);
    BEGIN
     SELECT RV_MEANING INTO CS_RETURN_VAR FROM CG_REF_CODES
     WHERE RV_DOMAIN = 'BA_DIRECTION_TYPES' AND RV_LOW_VALUE = P_STRG_DIRECTION_CD;
     RETURN CS_RETURN_VAR;
    EXCEPTION
     WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
      RETURN NULL;
    END CG$CF_STRG_DIRECTION;
""",
    vars=r"""        v_start_dt             DATE := TO_DATE (P_PARAMETER1, 'YYYY-MM-MI');
        v_end_dt               DATE := TO_DATE (P_PARAMETER2, 'YYYY-MM-MI');
        v_goods_origin         VARCHAR2 (100) := TRIM (P_PARAMETER3);
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER4);
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER5;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER6;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_title                VARCHAR2 (1000);  -- CF_1
        v_prev_req             VARCHAR2 (4000);  -- CG$G_REPKG_REQS اللي فات (break)
        v_prev_bl              VARCHAR2 (4000);  -- CG$G_VSSL_BLS اللي فات (break)
        v_prev_item            VARCHAR2 (4000);  -- CG$G_STRG_ITEMS اللي فات (break)
""",
    init=r"""
        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        -- CF_1Formula
        v_title := '  من تاريخ ' || TO_CHAR (v_start_dt, 'MI-MM-YYYY') || '  الى تاريخ ' || TO_CHAR (v_end_dt, 'MI-MM-YYYY');
""",
    header=impr.standard_header(subtitle='v_title'),
    data=r"""
        -- CG$Q_REPKG_ITEMS من الـ RDF بالحرف (نفس الـ FROM / WHERE)
        FOR q IN (SELECT L_SRI.PORT_CD PORT_CD, L_SRI.REPKG_REQ_NBR L_SRI_REPKG_REQ_NBR, L_SRI.REPKG_REQ_DT L_SRI_REPKG_REQ_DT,
                         L_SRI.STRG_REQ_NBR L_SRI_STRG_REQ_NBR, L_SRI.STRG_REQ_DT L_SRI_STRG_REQ_DT,
                         L_BASR.OWNER_NAME L_BASR_OWNER_NAME, L_VB.MFST_TYPE L_VB_MFST_TYPE, L_VB.MFST_DT L_VB_MFST_DT,
                         L_VB.MFST_NBR L_VB_MFST_NBR, L_SHP.VSSL_ARBC_NAME L_SHP_VSSL_ARBC_NAME, L_VB.BL_SEQ L_VB_BL_SEQ,
                         L_VB.BL_NBR L_VB_BL_NBR, L_SRI.STRD_ITEM_SEQ L_SRI_STRD_ITEM_SEQ, L_SRI.GDS_DESC L_SRI_GDS_DESC,
                         L_SRI.ACTL_QTY L_SRI_ACTL_QTY, L_PT.PKG_TYPE_DESC L_PT_PKG_TYPE_DESC, L_SRI.ACTL_WGT L_SRI_ACTL_WGT,
                         L_VC.CNTNR_MRK L_VC_CNTNR_MRK, L_CNTT.CNTNR_TYPE L_CNTT_CNTNR_TYPE,
                         RRI.RSLTD_ITEM_SEQ RSLTD_ITEM_SEQ, RRI.RSLTD_ITEM_DESC RSLTD_ITEM_DESC, RRI.RPKG_QTY RPKG_QTY,
                         RRI.RSLTD_QTY RSLTD_QTY, L_PT2.PKG_TYPE_DESC L_PT2_PKG_TYPE_DESC, RRI.RPKG_WGT RPKG_WGT,
                         RRI.RSLTD_WGT RSLTD_WGT, L_BASR.STRG_DIRECTION_CD L_BASR_STRG_DIRECTION_CD,
                         L_BASR.GOODS_ORIGIN_CD L_BASR_GOODS_ORIGIN_CD
                    FROM SHIPS L_SHP,
                         VSSL_MFSTS L_VM,
                         VSSL_BLS L_VB,
                         CNTNR_TYPES L_CNTT,
                         VSSL_CNTNRS L_VC,
                         VSSL_BL_ITEMS L_VBI,
                         PKG_TYPES L_PT,
                         BA_STRG_REQS L_BASR,
                         BA_REPKG_REQS L_REPRQ,
                         BA_STRG_REQ_ITEMS L_SRI,
                         PKG_TYPES L_PT2,
                         BA_RPKG_RSLTD_ITEMS RRI
                   WHERE RRI.PKG_TYPE_CD = L_PT2.PKG_TYPE_CD AND
                         RRI.PORT_CD = L_SRI.PORT_CD AND RRI.STRG_REQ_NBR = L_SRI.STRG_REQ_NBR AND
                         RRI.STRG_REQ_DT = L_SRI.STRG_REQ_DT AND RRI.STRD_ITEM_SEQ = L_SRI.STRD_ITEM_SEQ AND
                         L_REPRQ.REQ_STA_CD = 4 AND
                         (TO_CHAR (L_REPRQ.REPKG_REQ_DT, 'YYYY-MM-MI') >= TO_CHAR (v_start_dt, 'YYYY-MM-MI') OR v_start_dt IS NULL) AND
                         (TO_CHAR (L_REPRQ.REPKG_REQ_DT, 'YYYY-MM-MI') <= TO_CHAR (v_end_dt, 'YYYY-MM-MI') OR v_end_dt IS NULL) AND
                         L_SRI.PORT_CD = L_REPRQ.PORT_CD (+) AND L_SRI.REPKG_REQ_NBR = L_REPRQ.REPKG_REQ_NBR (+) AND
                         L_SRI.REPKG_REQ_DT = L_REPRQ.REPKG_REQ_DT (+) AND
                         L_BASR.GOODS_ORIGIN_CD = NVL (v_goods_origin, L_BASR.GOODS_ORIGIN_CD) AND
                         L_SRI.PORT_CD = L_BASR.PORT_CD AND L_SRI.STRG_REQ_NBR = L_BASR.STRG_REQ_NBR AND
                         L_SRI.STRG_REQ_DT = L_BASR.STRG_REQ_DT AND
                         L_SRI.PKG_TYPE_CD = L_PT.PKG_TYPE_CD AND
                         L_SRI.PORT_CD = L_VBI.PORT_CD (+) AND L_SRI.MFST_TYPE = L_VBI.MFST_TYPE (+) AND
                         L_SRI.MFST_NBR = L_VBI.MFST_NBR (+) AND L_SRI.MFST_DT = L_VBI.MFST_DT (+) AND
                         L_SRI.BL_SEQ = L_VBI.BL_SEQ (+) AND L_SRI.BL_ITEM_SEQ = L_VBI.ITEM_SEQ (+) AND
                         L_VBI.PORT_CD = L_VC.PORT_CD (+) AND L_VBI.MFST_TYPE = L_VC.MFST_TYPE (+) AND
                         L_VBI.MFST_NBR = L_VC.MFST_NBR (+) AND L_VBI.MFST_DT = L_VC.MFST_DT (+) AND
                         L_VBI.CNTNR_SEQ = L_VC.CNTNR_SEQ (+) AND
                         L_VC.CNTNR_TYPE_CD = L_CNTT.CNTNR_TYPE_CD (+) AND
                         L_VBI.PORT_CD = L_VB.PORT_CD (+) AND L_VBI.MFST_TYPE = L_VB.MFST_TYPE (+) AND
                         L_VBI.MFST_NBR = L_VB.MFST_NBR (+) AND L_VBI.MFST_DT = L_VB.MFST_DT (+) AND
                         L_VBI.BL_SEQ = L_VB.BL_SEQ (+) AND
                         L_VB.PORT_CD = L_VM.PORT_CD (+) AND L_VB.MFST_TYPE = L_VM.MFST_TYPE (+) AND
                         L_VB.MFST_NBR = L_VM.MFST_NBR (+) AND L_VB.MFST_DT = L_VM.MFST_DT (+) AND
                         L_VM.PORT_CD = L_SHP.PORT_CD (+) AND L_VM.SHIP_CD = L_SHP.SHIP_CD (+)
                   ORDER BY L_SRI.PORT_CD, L_SRI.REPKG_REQ_NBR, L_SRI.REPKG_REQ_DT, L_SRI.STRG_REQ_NBR, L_SRI.STRG_REQ_DT,
                            L_VB.MFST_NBR, L_VB.MFST_DT, L_VB.BL_SEQ, L_SRI.STRD_ITEM_SEQ, RRI.RSLTD_ITEM_SEQ)
        LOOP
            -- R_CG$G_REPKG_REQS: break on the repackaging request (+ its storage request)
            IF v_prev_req IS NULL OR v_prev_req <> q.PORT_CD || '|' || q.L_SRI_REPKG_REQ_NBR || '|' || TO_CHAR (q.L_SRI_REPKG_REQ_DT, 'YYYYMMDD')
                                                    || '|' || q.L_SRI_STRG_REQ_NBR || '|' || TO_CHAR (q.L_SRI_STRG_REQ_DT, 'YYYYMMDD') THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_req := q.PORT_CD || '|' || q.L_SRI_REPKG_REQ_NBR || '|' || TO_CHAR (q.L_SRI_REPKG_REQ_DT, 'YYYYMMDD')
                              || '|' || q.L_SRI_STRG_REQ_NBR || '|' || TO_CHAR (q.L_SRI_STRG_REQ_DT, 'YYYYMMDD');
                v_prev_bl := NULL;
                v_prev_item := NULL;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:1px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('طلب إعادة التغليف :', q.L_SRI_REPKG_REQ_NBR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ الطلب :', TO_CHAR (q.L_SRI_REPKG_REQ_DT, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('طلب التخزين :', q.L_SRI_STRG_REQ_NBR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ الطلب:', TO_CHAR (q.L_SRI_STRG_REQ_DT, 'MI-MM-YYYY')) || '</td></tr><tr><td colspan="2">'
                                         || LABEL_VALUE ('المالك :', q.L_BASR_OWNER_NAME) || '</td><td>'
                                         || LABEL_VALUE ('الغرض من الإيداع :', CG$CF_STRG_DIRECTION (q.L_BASR_STRG_DIRECTION_CD)) || '</td><td>'
                                         || LABEL_VALUE ('جهة ورود البضاعة :', CG$CF_GOODS_ORIGIN (q.L_BASR_GOODS_ORIGIN_CD))
                                         || '</td></tr></tbody></table>');
            END IF;
            -- R_CG$G_VSSL_BLS: break on the BL
            IF v_prev_bl IS NULL OR v_prev_bl <> q.L_VB_MFST_TYPE || '|' || q.L_VB_MFST_NBR || '|' || TO_CHAR (q.L_VB_MFST_DT, 'YYYYMMDD') || '|' || q.L_VB_BL_SEQ THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_bl := q.L_VB_MFST_TYPE || '|' || q.L_VB_MFST_NBR || '|' || TO_CHAR (q.L_VB_MFST_DT, 'YYYYMMDD') || '|' || q.L_VB_BL_SEQ;
                v_prev_item := NULL;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                         || LABEL_VALUE ('رقم مانفيست الباخرة :', q.L_VB_MFST_NBR) || '</td><td>'
                                         || LABEL_VALUE ('الباخرة :', q.L_SHP_VSSL_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('التسلسل :', q.L_VB_BL_SEQ) || '</td><td>'
                                         || LABEL_VALUE ('البوليصة :', q.L_VB_BL_NBR)
                                         || '</td></tr></tbody></table>');
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>""" + '</th><th>'.join(SPSS8306_ITEM_HEADINGS) + r"""</th></tr></thead><tbody>');
            END IF;
            -- R_CG$G_STRG_ITEMS: one stored item row, then the heading of its resulting items
            IF v_prev_item IS NULL OR v_prev_item <> TO_CHAR (q.L_SRI_STRD_ITEM_SEQ) THEN
                v_prev_item := TO_CHAR (q.L_SRI_STRD_ITEM_SEQ);
                dbms_lob.append (retVal, '<tr style="font-weight:bold;">' || HTML_CELL (q.L_SRI_STRD_ITEM_SEQ) || HTML_CELL (q.L_SRI_GDS_DESC, 'text-align:right;')
                                         || HTML_CELL (q.L_SRI_ACTL_QTY) || HTML_CELL (q.L_PT_PKG_TYPE_DESC, 'text-align:right;')
                                         || HTML_CELL (q.L_SRI_ACTL_WGT) || HTML_CELL (q.L_VC_CNTNR_MRK)
                                         || HTML_CELL (q.L_CNTT_CNTNR_TYPE, 'text-align:right;') || '</tr>');
                dbms_lob.append (retVal, '<tr style="background:#eef0f7;"><th>""" + '</th><th>'.join(SPSS8306_RESULT_HEADINGS) + r"""</th></tr>');
            END IF;
            -- R_G_RSLTD_ITEM_SEQ: one resulting item of the repackaging
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.RSLTD_ITEM_SEQ) || HTML_CELL (q.RSLTD_ITEM_DESC, 'text-align:right;')
                                     || HTML_CELL (q.RPKG_QTY) || HTML_CELL (q.RSLTD_QTY)
                                     || HTML_CELL (q.L_PT2_PKG_TYPE_DESC, 'text-align:right;')
                                     || HTML_CELL (q.RPKG_WGT) || HTML_CELL (q.RSLTD_WGT) || '</tr>');
        END LOOP;
        IF v_prev_bl IS NOT NULL THEN
            dbms_lob.append (retVal, '</tbody></table>');
        END IF;
""")


# ----------------------------------------------------------------------------- SPSS8307 (report screen SPSS8307)
# All approved out requests (REQ_STA_CD 4) of the storage area in a period: CG$Q_BA_OUT_REQS with groups
# CG$G_BA_OUT_REQS (out request + storage request, CG$CF_OUT_DIRECTION / CG$CF_STRG_DIRECTION / CG$CF_GOODS_ORIGIN) >
# CG$G_BA_OUT_ITEMS (one out item row).
SPSS8307_ITEM_HEADINGS = ('م', 'رقم المانفيست', 'تاريخه', 'مسلسل البوليصة', 'وصف الصنف', 'علامة الحاوية', 'نوع الحاوية',
                          'الكمية المخرجة', 'الوزن المخرج')
SPSS8307 = dict(
    name='SPSS8307', folder='SPSS8307', file='SPSS8307.xml', date='2026-12-10',
    query='CG$Q_BA_OUT_REQS (BA_STRG_REQS, IMPORTERS, BA_OUT_REQS, CNTNR_TYPES, BA_STRG_CNTNRS, BA_STRG_REQ_ITEMS, '
          'BA_OUT_ITEMS) + CG$CF_OUT_DIRECTION / CG$CF_STRG_DIRECTION / CG$CF_GOODS_ORIGIN (CG_REF_CODES) / CF_1',
    title='تقرير بجميع طلبات الإخراج من الإيداع خلال فترة',
    caller='page 8307 through SPSS8307.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS8307/spss8307_body.sql).',
    params=[('CG$P_START_DATE', "من تاريخ هجري 'YYYY-MM-MI' (اختياري)"),
            ('CG$P_END_DATE', "إلى تاريخ هجري 'YYYY-MM-MI' (اختياري)"),
            ('CG$P_GOODS_ORIGIN', 'جهة ورود البضاعة (فاضي = الكل)'),
            ('P_CURR_PORT_CD', 'جمرك المستخدم (اسم الجمرك في رأس التقرير)'),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير')],
    notes=['الـ FROM / WHERE زي CG$Q_BA_OUT_REQS بالحرف (الشروط المكررة على OTRQ / OTI اتشالت مرة واحدة؛ الفترة على '
           'OUT_REQ_DT بصيغة RRRR-MM-MI زي الأصل - spec D4). من غير فلتر جمرك زي الأصل (spec D5).',
           'CG$CF_* بالكود الأصلي + NO_DATA_FOUND -> NULL. CF_1 = عنوان الفترة.',
           'حقل "رقم المستورد" في الـ RDF مصدره IMPR_NBR (مش الاسم L_IMP_ARBC_IMPR_NAME) - متساب زي الأصل (spec D6).',
           'الترتيب = ترتيب الـ break (طلب الإخراج + طلب التخزين، ثم الصنف المخرج)؛ الـ RDF من غير ORDER BY.'],
    decls=impr.PORT_NAME_TRIGGER_DECL
          + "    FUNCTION CG$CF_DIRECTION (P_DIRECTION_CD NUMBER) RETURN VARCHAR2;\n"
          + "    FUNCTION CG$CF_GOODS_ORIGIN (P_GOODS_ORIGIN_CD NUMBER) RETURN VARCHAR2;\n",
    layout=['Layout of SPSS8307.rdf (right to left):',
            '  margin : port name, title P_MODULE_NAME, CF_1 (period), footer رقم التقرير / التاريخ + page',
            '  R_CG$G_BA_OUT_REQS (request): طلب الأخراج, تاريخه, سبب الإخراج, المالك, رقم المستورد, طلب التخزين, تاريخه, '
            'الغرض من الإيداع, جهة ورود البضاعة',
            '  R_CG$G_BA_OUT_ITEMS (out item): ' + ', '.join(SPSS8307_ITEM_HEADINGS)],
    formulas=impr.PORT_NAME_TRIGGER + r"""
    -- CG$CF_OUT_DIRECTION / CG$CF_STRG_DIRECTION من الـ RDF (نفس الدومين BA_DIRECTION_TYPES): سبب الإخراج / الغرض من الإيداع
    FUNCTION CG$CF_DIRECTION (P_DIRECTION_CD NUMBER) RETURN VARCHAR2 IS
    CS_RETURN_VAR VARCHAR2 (255);
    BEGIN
     SELECT RV_MEANING INTO CS_RETURN_VAR FROM CG_REF_CODES
     WHERE RV_DOMAIN = 'BA_DIRECTION_TYPES' AND RV_LOW_VALUE = P_DIRECTION_CD;
     RETURN CS_RETURN_VAR;
    EXCEPTION
     WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
      RETURN NULL;
    END CG$CF_DIRECTION;

    -- CG$CF_GOODS_ORIGIN من الـ RDF: وصف جهة ورود البضاعة
    FUNCTION CG$CF_GOODS_ORIGIN (P_GOODS_ORIGIN_CD NUMBER) RETURN VARCHAR2 IS
    CS_RETURN_VAR VARCHAR2 (255);
    BEGIN
     SELECT RV_MEANING INTO CS_RETURN_VAR FROM CG_REF_CODES
     WHERE RV_DOMAIN = 'BA_GDS_ORIGINS' AND RV_LOW_VALUE = P_GOODS_ORIGIN_CD;
     RETURN CS_RETURN_VAR;
    EXCEPTION
     WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
      RETURN NULL;
    END CG$CF_GOODS_ORIGIN;
""",
    vars=r"""        v_start_dt             DATE := TO_DATE (P_PARAMETER1, 'YYYY-MM-MI');
        v_end_dt               DATE := TO_DATE (P_PARAMETER2, 'YYYY-MM-MI');
        v_goods_origin         VARCHAR2 (100) := TRIM (P_PARAMETER3);
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER4);
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER5;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER6;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_title                VARCHAR2 (1000);  -- CF_1
        v_prev_req             VARCHAR2 (4000);  -- CG$G_BA_OUT_REQS اللي فات (break)
""",
    init=r"""
        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        -- CF_1Formula
        v_title := 'من تاريخ ' || TO_CHAR (v_start_dt, 'MI-MM-YYYY') || '  الى تاريخ ' || TO_CHAR (v_end_dt, 'MI-MM-YYYY');
""",
    header=impr.standard_header(subtitle='v_title'),
    data=r"""
        -- CG$Q_BA_OUT_REQS من الـ RDF بالحرف (نفس الـ FROM / WHERE)
        FOR q IN (SELECT L_BASR.PORT_CD L_BASR_PORT_CD, L_BASR.STRG_REQ_NBR L_BASR_STRG_REQ_NBR,
                         L_BASR.STRG_REQ_DT L_BASR_STRG_REQ_DT, OTRQ.PORT_CD PORT_CD1, OTRQ.OUT_REQ_NBR OUT_REQ_NBR1,
                         OTRQ.OUT_REQ_DT OUT_REQ_DT1, OTRQ.OUT_DIRECTION_CD OUT_DIRECTION_CD, OTRQ.OUT_OWNR_NM OUT_OWNR_NM,
                         OTRQ.IMPR_NBR IMPR_NBR, L_BASR.GOODS_ORIGIN_CD L_BASR_GOODS_ORIGIN_CD,
                         L_BASR.STRG_DIRECTION_CD L_BASR_STRG_DIRECTION_CD,
                         OTI.OUT_ITEM_SEQ OUT_ITEM_SEQ, L_SRI.MFST_NBR L_SRI_MFST_NBR, L_SRI.MFST_DT L_SRI_MFST_DT,
                         L_SRI.BL_SEQ L_SRI_BL_SEQ, L_SRI.GDS_DESC L_SRI_GDS_DESC, L_BSC.CNTNR_MRK L_BSC_CNTNR_MRK,
                         L_CNTT.CNTNR_TYPE L_CNTT_CNTNR_TYPE, OTI.OUT_PKGS_QTY OUT_PKGS_QTY, OTI.OUT_PKGS_WGT OUT_PKGS_WGT
                    FROM BA_STRG_REQS L_BASR,
                         IMPORTERS L_IMP,
                         BA_OUT_REQS OTRQ,
                         CNTNR_TYPES L_CNTT,
                         BA_STRG_CNTNRS L_BSC,
                         BA_STRG_REQ_ITEMS L_SRI,
                         BA_OUT_ITEMS OTI
                   WHERE OTRQ.REQ_STA_CD = 4 AND
                         (TO_CHAR (OTRQ.OUT_REQ_DT, 'YYYY-MM-MI') >= TO_CHAR (v_start_dt, 'YYYY-MM-MI') OR v_start_dt IS NULL) AND
                         (TO_CHAR (OTRQ.OUT_REQ_DT, 'YYYY-MM-MI') <= TO_CHAR (v_end_dt, 'YYYY-MM-MI') OR v_end_dt IS NULL) AND
                         OTRQ.PORT_CD = L_IMP.PORT_CD (+) AND OTRQ.IMPR_NBR = L_IMP.IMPR_NBR (+) AND
                         L_BASR.GOODS_ORIGIN_CD = NVL (v_goods_origin, L_BASR.GOODS_ORIGIN_CD) AND
                         L_SRI.PORT_CD = L_BASR.PORT_CD AND L_SRI.STRG_REQ_NBR = L_BASR.STRG_REQ_NBR AND
                         L_SRI.STRG_REQ_DT = L_BASR.STRG_REQ_DT AND
                         OTRQ.OUT_REQ_DT = OTI.OUT_REQ_DT AND OTRQ.PORT_CD = OTI.PORT_CD AND
                         OTRQ.OUT_REQ_NBR = OTI.OUT_REQ_NBR AND
                         OTI.PORT_CD = L_SRI.PORT_CD AND OTI.STRG_REQ_NBR = L_SRI.STRG_REQ_NBR AND
                         OTI.STRD_ITEM_SEQ = L_SRI.STRD_ITEM_SEQ AND OTI.STRG_REQ_DT = L_SRI.STRG_REQ_DT AND
                         L_SRI.PORT_CD = L_BSC.PORT_CD (+) AND L_SRI.STRG_REQ_NBR = L_BSC.STRG_REQ_NBR (+) AND
                         L_SRI.STRG_REQ_DT = L_BSC.STRG_REQ_DT (+) AND L_SRI.STRD_CNTNR_SEQ = L_BSC.STRD_CNTNR_SEQ (+) AND
                         L_BSC.CNTNR_TYPE_CD = L_CNTT.CNTNR_TYPE_CD (+)
                   ORDER BY OTRQ.PORT_CD, OTRQ.OUT_REQ_NBR, OTRQ.OUT_REQ_DT, L_BASR.STRG_REQ_NBR, L_BASR.STRG_REQ_DT,
                            OTI.OUT_ITEM_SEQ)
        LOOP
            -- R_CG$G_BA_OUT_REQS: break on the out request (+ its storage request)
            IF v_prev_req IS NULL OR v_prev_req <> q.PORT_CD1 || '|' || q.OUT_REQ_NBR1 || '|' || TO_CHAR (q.OUT_REQ_DT1, 'YYYYMMDDHH24MISS')
                                                    || '|' || q.L_BASR_STRG_REQ_NBR || '|' || TO_CHAR (q.L_BASR_STRG_REQ_DT, 'YYYYMMDDHH24MISS') THEN
                IF v_prev_req IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_req := q.PORT_CD1 || '|' || q.OUT_REQ_NBR1 || '|' || TO_CHAR (q.OUT_REQ_DT1, 'YYYYMMDDHH24MISS')
                              || '|' || q.L_BASR_STRG_REQ_NBR || '|' || TO_CHAR (q.L_BASR_STRG_REQ_DT, 'YYYYMMDDHH24MISS');
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:1px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('طلب الأخراج :', q.OUT_REQ_NBR1) || '</td><td>'
                                         || LABEL_VALUE ('تاريخه :', TO_CHAR (q.OUT_REQ_DT1, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('سبب الإخراج :', CG$CF_DIRECTION (q.OUT_DIRECTION_CD)) || '</td></tr><tr><td colspan="2">'
                                         || LABEL_VALUE ('المالك :', q.OUT_OWNR_NM) || '</td><td>'
                                         || LABEL_VALUE ('رقم المستورد:', q.IMPR_NBR) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('طلب التخزين :', q.L_BASR_STRG_REQ_NBR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخه :', TO_CHAR (q.L_BASR_STRG_REQ_DT, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('الغرض من الإيداع :', CG$CF_DIRECTION (q.L_BASR_STRG_DIRECTION_CD)) || '</td></tr><tr><td colspan="3">'
                                         || LABEL_VALUE ('جهة ورود البضاعة:', CG$CF_GOODS_ORIGIN (q.L_BASR_GOODS_ORIGIN_CD))
                                         || '</td></tr></tbody></table>');
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>""" + '</th><th>'.join(SPSS8307_ITEM_HEADINGS) + r"""</th></tr></thead><tbody>');
            END IF;
            -- R_CG$G_BA_OUT_ITEMS: one out item
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.OUT_ITEM_SEQ) || HTML_CELL (q.L_SRI_MFST_NBR)
                                     || HTML_CELL (TO_CHAR (q.L_SRI_MFST_DT, 'MI-MM-YYYY')) || HTML_CELL (q.L_SRI_BL_SEQ)
                                     || HTML_CELL (q.L_SRI_GDS_DESC, 'text-align:right;') || HTML_CELL (q.L_BSC_CNTNR_MRK)
                                     || HTML_CELL (q.L_CNTT_CNTNR_TYPE, 'text-align:right;')
                                     || HTML_CELL (q.OUT_PKGS_QTY) || HTML_CELL (q.OUT_PKGS_WGT) || '</tr>');
        END LOOP;
        IF v_prev_req IS NOT NULL THEN
            dbms_lob.append (retVal, '</tbody></table>');
        END IF;
""")


# ----------------------------------------------------------------------------- SPSS8308 (report screen SPSS8308)
# Storage, repackaging and out movements of the storage area in a period: CG$Q_STRG_ITEMS with groups
# CG$G_STRG_REQS (storage request) > CG$G_VSSL_BLS (manifest, ship, BL) > CG$G_STRG_ITEMS (stored item +
# CG$CF_RPKG_QTY_SUM / CG$CF_OUT_PKGS_QTY_SUM / CG$CF_QTY_BALANCE) > CG$Q_REPKG_ITEMS (resulting items +
# CG$CF_OUT_RPKG_SUM / CG$CF_REPKG_BALANCE) > Q_1 (their out requests); Q_2 (out requests of the stored item itself).
SPSS8308_ITEM_HEADINGS = ('م', 'وصف الصنف', 'الكمية المخزنة', 'نوع الوحدة', 'الوزن المخزن', 'الكميات المغلفة',
                          'الكميات المخرجة', 'الكمية المتبقية')
SPSS8308_REPKG_HEADINGS = ('م', 'وصف الصنف بعد التغليف', 'الكمية المغلفة', 'الكمية الناتجة', 'نوع التغليف', 'الوزن المغلف',
                           'الوزن الناتج', 'الكميات المخرجة', 'الكمية المتبقية')
SPSS8308_OUT_HEADINGS = ('طلب الأخراج', 'تاريخ الطلب', 'الكميات المخرجة', 'الوزن المخرج', 'اذن التسليم', 'تاريخه',
                         'نوع البيان', 'رقم البيان', 'تاريخه')


def _sub_table(headings, style):
    return ('<tr><td colspan="%d" style="padding:2px 18px;"><table class="data" dir="rtl" style="%s"><thead><tr><th>'
            % (len(SPSS8308_ITEM_HEADINGS), style) + '</th><th>'.join(headings) + '</th></tr></thead><tbody>')


SPSS8308 = dict(
    name='SPSS8308', folder='SPSS8308', file='SPSS8308.xml', date='2026-12-10',
    query='CG$Q_STRG_ITEMS (BA_STRG_REQS, PKG_TYPES, SHIPS, VSSL_MFSTS, VSSL_BLS, VSSL_BL_ITEMS, BA_STRG_REQ_ITEMS) > '
          'CG$Q_REPKG_ITEMS (BA_RPKG_RSLTD_ITEMS, BA_STRG_REQ_ITEMS, BA_REPKG_REQS, PKG_TYPES) > Q_1; Q_2 (BA_OUT_REQS, '
          'BA_OUT_ITEMS, SEA_DLVY_ITEMS, SEA_DLVY_ORDERS, DECLARATIONS, DCLTN_TYPES) + CG$CF_* formulas / CF_1',
    title='تقرير حركات التخزين والإخراج بمنطقة الإيداع خلال فترة',
    caller='page 8308 through SPSS8308.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS8308/spss8308_body.sql).',
    params=[('CG$P_START_DATE', "من تاريخ هجري 'YYYY-MM-MI' (اختياري)"),
            ('CG$P_END_DATE', "إلى تاريخ هجري 'YYYY-MM-MI' (اختياري)"),
            ('CG$P_GOODS_ORIGIN', 'جهة ورود البضاعة (فاضي = الكل)'),
            ('P_CURR_PORT_CD', 'جمرك المستخدم (اسم الجمرك في رأس التقرير)'),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير')],
    notes=['الـ 4 queries (CG$Q_STRG_ITEMS / CG$Q_REPKG_ITEMS / Q_1 / Q_2) بالـ FROM / WHERE بتاعتها والـ links كـ binds '
           '(الشروط المكررة في الأصل اتشالت مرة واحدة). الفترة بصيغة RRRR-MM-MI زي الأصل (spec D4)، على STRG_REQ_DT '
           'للطلب و REPKG_REQ_DT للتغليف و OUT_REQ_DT للإخراج. من غير فلتر جمرك زي الأصل (spec D5).',
           'CG$CF_* بالكود الأصلي (parameters بدل الـ binds) + NO_DATA_FOUND -> NULL. CF_1 = عنوان الفترة.',
           'الـ break على طلب التخزين بقى بالجمرك + الرقم + التاريخ (الأصل من غير الجمرك - spec D6).',
           'الترتيب = ترتيب الـ break (طلب التخزين، البوليصة، الصنف المخزن)؛ الـ RDF من غير ORDER BY.'],
    decls=impr.PORT_NAME_TRIGGER_DECL
          + "    FUNCTION CG$CF_GOODS_ORIGIN (P_GOODS_ORIGIN_CD NUMBER) RETURN VARCHAR2;\n"
          + "    FUNCTION CG$CF_STRG_DIRECTION (P_STRG_DIRECTION_CD NUMBER) RETURN VARCHAR2;\n"
          + "    FUNCTION CG$CF_RPKG_QTY_SUM (P_PORT_CD VARCHAR2, P_STRG_REQ_NBR NUMBER, P_STRG_REQ_DT DATE, "
            "P_STRD_ITEM_SEQ NUMBER, P_START_DT DATE, P_END_DT DATE) RETURN NUMBER;\n"
          + "    FUNCTION CG$CF_OUT_PKGS_QTY_SUM (P_PORT_CD VARCHAR2, P_STRG_REQ_NBR NUMBER, P_STRG_REQ_DT DATE, "
            "P_STRD_ITEM_SEQ NUMBER, P_START_DT DATE, P_END_DT DATE) RETURN NUMBER;\n"
          + "    FUNCTION CG$CF_OUT_RPKG_SUM (P_PORT_CD VARCHAR2, P_STRG_REQ_NBR NUMBER, P_STRG_REQ_DT DATE, "
            "P_STRD_ITEM_SEQ NUMBER, P_RSLTD_ITEM_SEQ NUMBER, P_START_DT DATE, P_END_DT DATE) RETURN NUMBER;\n",
    layout=['Layout of SPSS8308.rdf (right to left):',
            '  margin : port name, title P_MODULE_NAME, CF_1 (period), footer رقم التقرير / التاريخ + page',
            '  R_CG$G_STRG_REQS (storage request): طلب التخزين, تاريخ الطلب, المالك, جهة ورود البضاعة, الغرض من الإيداع',
            '  R_CG$G_VSSL_BLS (BL): رقم مانفيست الباخرة, الباخرة, التسلسل, البوليصة',
            '  R_CG$G_STRG_ITEMS (stored item): ' + ', '.join(SPSS8308_ITEM_HEADINGS),
            '  R_CG$G_REPKG_ITEMS (resulting item): ' + ', '.join(SPSS8308_REPKG_HEADINGS),
            '  R_CG$G_OUT_REPKG_ITEMS1 / R_CG$G_OUT_ITEMS (out request, heading only when rows): '
            + ', '.join(SPSS8308_OUT_HEADINGS)],
    formulas=impr.PORT_NAME_TRIGGER + r"""
    -- CG$CF_GOODS_ORIGIN من الـ RDF: وصف جهة ورود البضاعة
    FUNCTION CG$CF_GOODS_ORIGIN (P_GOODS_ORIGIN_CD NUMBER) RETURN VARCHAR2 IS
    CS_RETURN_VAR VARCHAR2 (255);
    BEGIN
     SELECT RV_MEANING INTO CS_RETURN_VAR FROM CG_REF_CODES
     WHERE RV_DOMAIN = 'BA_GDS_ORIGINS' AND RV_LOW_VALUE = P_GOODS_ORIGIN_CD;
     RETURN CS_RETURN_VAR;
    EXCEPTION
     WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
      RETURN NULL;
    END CG$CF_GOODS_ORIGIN;

    -- CG$CF_STRG_DIRECTION من الـ RDF: وصف الغرض من الإيداع
    FUNCTION CG$CF_STRG_DIRECTION (P_STRG_DIRECTION_CD NUMBER) RETURN VARCHAR2 IS
    CS_RETURN_VAR VARCHAR2 (255);
    BEGIN
     SELECT RV_MEANING INTO CS_RETURN_VAR FROM CG_REF_CODES
     WHERE RV_DOMAIN = 'BA_DIRECTION_TYPES' AND RV_LOW_VALUE = P_STRG_DIRECTION_CD;
     RETURN CS_RETURN_VAR;
    EXCEPTION
     WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
      RETURN NULL;
    END CG$CF_STRG_DIRECTION;

    -- CG$CF_RPKG_QTY_SUM من الـ RDF بالحرف: الكميات المغلفة من الصنف (طلبات تغليف معتمدة في الفترة; valueIfNull 0)
    FUNCTION CG$CF_RPKG_QTY_SUM (P_PORT_CD VARCHAR2, P_STRG_REQ_NBR NUMBER, P_STRG_REQ_DT DATE,
                                 P_STRD_ITEM_SEQ NUMBER, P_START_DT DATE, P_END_DT DATE) RETURN NUMBER IS
    CS_RETURN_VAR NUMBER;
    BEGIN
     SELECT SUM (RRI.RPKG_QTY) INTO CS_RETURN_VAR FROM BA_RPKG_RSLTD_ITEMS RRI
      WHERE RRI.PORT_CD = P_PORT_CD AND RRI.STRG_REQ_NBR = P_STRG_REQ_NBR AND RRI.STRG_REQ_DT = P_STRG_REQ_DT
        AND RRI.STRD_ITEM_SEQ = P_STRD_ITEM_SEQ
        AND EXISTS (SELECT 1 FROM BA_STRG_REQ_ITEMS T_STRG_ITEMS, BA_REPKG_REQS
                     WHERE T_STRG_ITEMS.PORT_CD = RRI.PORT_CD AND T_STRG_ITEMS.STRG_REQ_NBR = RRI.STRG_REQ_NBR
                       AND T_STRG_ITEMS.STRG_REQ_DT = RRI.STRG_REQ_DT AND T_STRG_ITEMS.STRD_ITEM_SEQ = RRI.STRD_ITEM_SEQ
                       AND T_STRG_ITEMS.PORT_CD = BA_REPKG_REQS.PORT_CD
                       AND T_STRG_ITEMS.REPKG_REQ_NBR = BA_REPKG_REQS.REPKG_REQ_NBR AND BA_REPKG_REQS.REQ_STA_CD = 4
                       AND (TO_CHAR (BA_REPKG_REQS.REPKG_REQ_DT, 'YYYY-MM-MI') >= TO_CHAR (P_START_DT, 'YYYY-MM-MI') OR P_START_DT IS NULL)
                       AND (TO_CHAR (BA_REPKG_REQS.REPKG_REQ_DT, 'YYYY-MM-MI') <= TO_CHAR (P_END_DT, 'YYYY-MM-MI') OR P_END_DT IS NULL));
     RETURN NVL (CS_RETURN_VAR, 0);
    END CG$CF_RPKG_QTY_SUM;

    -- CG$CF_OUT_PKGS_QTY_SUM من الـ RDF بالحرف: الكميات المخرجة من الصنف نفسه (من غير صنف ناتج; valueIfNull 0)
    FUNCTION CG$CF_OUT_PKGS_QTY_SUM (P_PORT_CD VARCHAR2, P_STRG_REQ_NBR NUMBER, P_STRG_REQ_DT DATE,
                                     P_STRD_ITEM_SEQ NUMBER, P_START_DT DATE, P_END_DT DATE) RETURN NUMBER IS
    CS_RETURN_VAR NUMBER;
    BEGIN
     SELECT SUM (OUT_PKGS_QTY) INTO CS_RETURN_VAR FROM BA_OUT_ITEMS OTI
      WHERE OTI.PORT_CD = P_PORT_CD AND OTI.STRG_REQ_NBR = P_STRG_REQ_NBR AND OTI.STRG_REQ_DT = P_STRG_REQ_DT
        AND OTI.STRD_ITEM_SEQ = P_STRD_ITEM_SEQ AND NVL (RSLTD_ITEM_SEQ, 0) = 0
        AND EXISTS (SELECT 1 FROM BA_OUT_REQS
                     WHERE BA_OUT_REQS.PORT_CD = OTI.PORT_CD AND BA_OUT_REQS.OUT_REQ_NBR = OTI.OUT_REQ_NBR
                       AND BA_OUT_REQS.OUT_REQ_DT = OTI.OUT_REQ_DT AND BA_OUT_REQS.REQ_STA_CD = 4
                       AND (TO_CHAR (BA_OUT_REQS.OUT_REQ_DT, 'YYYY-MM-MI') >= TO_CHAR (P_START_DT, 'YYYY-MM-MI') OR P_START_DT IS NULL)
                       AND (TO_CHAR (BA_OUT_REQS.OUT_REQ_DT, 'YYYY-MM-MI') <= TO_CHAR (P_END_DT, 'YYYY-MM-MI') OR P_END_DT IS NULL));
     RETURN NVL (CS_RETURN_VAR, 0);
    END CG$CF_OUT_PKGS_QTY_SUM;

    -- CG$CF_OUT_RPKG_SUM من الـ RDF بالحرف: الكميات المخرجة من الصنف الناتج (valueIfNull 0)
    FUNCTION CG$CF_OUT_RPKG_SUM (P_PORT_CD VARCHAR2, P_STRG_REQ_NBR NUMBER, P_STRG_REQ_DT DATE,
                                 P_STRD_ITEM_SEQ NUMBER, P_RSLTD_ITEM_SEQ NUMBER, P_START_DT DATE, P_END_DT DATE) RETURN NUMBER IS
    CS_RETURN_VAR NUMBER;
    BEGIN
     SELECT SUM (OTI.OUT_PKGS_QTY) INTO CS_RETURN_VAR FROM BA_OUT_ITEMS OTI
      WHERE OTI.PORT_CD = P_PORT_CD AND OTI.STRG_REQ_NBR = P_STRG_REQ_NBR AND OTI.STRG_REQ_DT = P_STRG_REQ_DT
        AND OTI.STRD_ITEM_SEQ = P_STRD_ITEM_SEQ AND OTI.RSLTD_ITEM_SEQ = P_RSLTD_ITEM_SEQ
        AND EXISTS (SELECT 1 FROM BA_OUT_REQS
                     WHERE BA_OUT_REQS.PORT_CD = OTI.PORT_CD AND BA_OUT_REQS.OUT_REQ_NBR = OTI.OUT_REQ_NBR
                       AND BA_OUT_REQS.OUT_REQ_DT = OTI.OUT_REQ_DT AND BA_OUT_REQS.REQ_STA_CD = 4
                       AND (TO_CHAR (BA_OUT_REQS.OUT_REQ_DT, 'YYYY-MM-MI') >= TO_CHAR (P_START_DT, 'YYYY-MM-MI') OR P_START_DT IS NULL)
                       AND (TO_CHAR (BA_OUT_REQS.OUT_REQ_DT, 'YYYY-MM-MI') <= TO_CHAR (P_END_DT, 'YYYY-MM-MI') OR P_END_DT IS NULL));
     RETURN NVL (CS_RETURN_VAR, 0);
    END CG$CF_OUT_RPKG_SUM;
""",
    vars=r"""        v_start_dt             DATE := TO_DATE (P_PARAMETER1, 'YYYY-MM-MI');
        v_end_dt               DATE := TO_DATE (P_PARAMETER2, 'YYYY-MM-MI');
        v_goods_origin         VARCHAR2 (100) := TRIM (P_PARAMETER3);
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER4);
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER5;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER6;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_title                VARCHAR2 (1000);  -- CF_1
        v_prev_req             VARCHAR2 (4000);  -- CG$G_STRG_REQS اللي فات (break)
        v_prev_bl              VARCHAR2 (4000);  -- CG$G_VSSL_BLS اللي فات (break)
        v_rpkg_qty_sum         NUMBER;           -- CG$CF_RPKG_QTY_SUM
        v_out_qty_sum          NUMBER;           -- CG$CF_OUT_PKGS_QTY_SUM
        v_out_rpkg_sum         NUMBER;           -- CG$CF_OUT_RPKG_SUM
        v_rows                 PLS_INTEGER;      -- CS_CG$G_REPKG_ITEMS / CS_CG$G_OUT_ITEMS (heading only when rows)
        v_out_rows             PLS_INTEGER;      -- CS_CG$G_OUT_REPKG_ITEMS1 (heading only when rows)
""",
    init=r"""
        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        -- CF_1Formula
        v_title := ' من تاريخ ' || TO_CHAR (v_start_dt, 'MI-MM-YYYY') || ' الى تاريخ ' || TO_CHAR (v_end_dt, 'MI-MM-YYYY');
""",
    header=impr.standard_header(subtitle='v_title'),
    data=r"""
        -- CG$Q_STRG_ITEMS من الـ RDF بالحرف (نفس الـ FROM / WHERE)
        FOR q IN (SELECT T0.STRG_REQ_NBR STRG_REQ_NBR1, T0.STRG_REQ_DT STRG_REQ_DT1, T6.OWNER_NAME L_BASR_OWNER_NAME,
                         T6.STRG_DIRECTION_CD L_BASR_STRG_DIRECTION_CD, T6.GOODS_ORIGIN_CD L_BASR_GOODS_ORIGIN_CD,
                         T0.MFST_NBR MFST_NBR, T4.VSSL_ARBC_NAME L_SHP_VSSL_ARBC_NAME, T0.BL_SEQ BL_SEQ,
                         T2.BL_NBR L_VB_BL_NBR, T0.STRD_ITEM_SEQ STRD_ITEM_SEQ1, T0.GDS_DESC GDS_DESC,
                         T0.ACTL_QTY ACTL_QTY, T5.PKG_TYPE_DESC L_PT_PKG_TYPE_DESC1, T0.ACTL_WGT ACTL_WGT,
                         T0.PORT_CD PORT_CD1, T0.MFST_TYPE MFST_TYPE, T0.MFST_DT MFST_DT
                    FROM BA_STRG_REQS T6,
                         PKG_TYPES T5,
                         SHIPS T4,
                         VSSL_MFSTS T3,
                         VSSL_BLS T2,
                         VSSL_BL_ITEMS T1,
                         BA_STRG_REQ_ITEMS T0
                   WHERE T0.PORT_CD = T1.PORT_CD (+) AND T0.MFST_TYPE = T1.MFST_TYPE (+) AND T0.MFST_NBR = T1.MFST_NBR (+) AND
                         T0.MFST_DT = T1.MFST_DT (+) AND T0.BL_SEQ = T1.BL_SEQ (+) AND T0.BL_ITEM_SEQ = T1.ITEM_SEQ (+) AND
                         T1.PORT_CD = T2.PORT_CD (+) AND T1.MFST_TYPE = T2.MFST_TYPE (+) AND T1.MFST_NBR = T2.MFST_NBR (+) AND
                         T1.MFST_DT = T2.MFST_DT (+) AND T1.BL_SEQ = T2.BL_SEQ (+) AND
                         T2.PORT_CD = T3.PORT_CD (+) AND T2.MFST_TYPE = T3.MFST_TYPE (+) AND T2.MFST_NBR = T3.MFST_NBR (+) AND
                         T2.MFST_DT = T3.MFST_DT (+) AND
                         T3.PORT_CD = T4.PORT_CD (+) AND T3.SHIP_CD = T4.SHIP_CD (+) AND
                         T0.PKG_TYPE_CD = T5.PKG_TYPE_CD AND
                         T6.GOODS_ORIGIN_CD = NVL (v_goods_origin, T6.GOODS_ORIGIN_CD) AND T6.REQ_STA_CD = 4 AND
                         (TO_CHAR (T6.STRG_REQ_DT, 'YYYY-MM-MI') >= TO_CHAR (v_start_dt, 'YYYY-MM-MI') OR v_start_dt IS NULL) AND
                         (TO_CHAR (T6.STRG_REQ_DT, 'YYYY-MM-MI') <= TO_CHAR (v_end_dt, 'YYYY-MM-MI') OR v_end_dt IS NULL) AND
                         T0.PORT_CD = T6.PORT_CD AND T0.STRG_REQ_NBR = T6.STRG_REQ_NBR AND T0.STRG_REQ_DT = T6.STRG_REQ_DT
                   ORDER BY T0.PORT_CD, T0.STRG_REQ_NBR, T0.STRG_REQ_DT, T0.MFST_NBR, T0.BL_SEQ, T0.STRD_ITEM_SEQ)
        LOOP
            -- R_CG$G_STRG_REQS: break on the storage request
            IF v_prev_req IS NULL OR v_prev_req <> q.PORT_CD1 || '|' || q.STRG_REQ_NBR1 || '|' || TO_CHAR (q.STRG_REQ_DT1, 'YYYYMMDDHH24MISS') THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_req := q.PORT_CD1 || '|' || q.STRG_REQ_NBR1 || '|' || TO_CHAR (q.STRG_REQ_DT1, 'YYYYMMDDHH24MISS');
                v_prev_bl := NULL;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:1px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('طلب التخزين :', q.STRG_REQ_NBR1) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ الطلب :', TO_CHAR (q.STRG_REQ_DT1, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('المالك :', q.L_BASR_OWNER_NAME) || '</td></tr><tr><td colspan="2">'
                                         || LABEL_VALUE ('جهة ورود البضاعة :', CG$CF_GOODS_ORIGIN (q.L_BASR_GOODS_ORIGIN_CD)) || '</td><td>'
                                         || LABEL_VALUE ('الغرض من الإيداع :', CG$CF_STRG_DIRECTION (q.L_BASR_STRG_DIRECTION_CD))
                                         || '</td></tr></tbody></table>');
            END IF;
            -- R_CG$G_VSSL_BLS: break on the manifest / BL
            IF v_prev_bl IS NULL OR v_prev_bl <> q.MFST_TYPE || '|' || q.MFST_NBR || '|' || TO_CHAR (q.MFST_DT, 'YYYYMMDD') || '|' || q.BL_SEQ THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_bl := q.MFST_TYPE || '|' || q.MFST_NBR || '|' || TO_CHAR (q.MFST_DT, 'YYYYMMDD') || '|' || q.BL_SEQ;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                         || LABEL_VALUE ('رقم مانفيست الباخرة :', q.MFST_NBR) || '</td><td>'
                                         || LABEL_VALUE ('الباخرة :', q.L_SHP_VSSL_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('التسلسل :', q.BL_SEQ) || '</td><td>'
                                         || LABEL_VALUE ('البوليصة :', q.L_VB_BL_NBR)
                                         || '</td></tr></tbody></table>');
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>""" + '</th><th>'.join(SPSS8308_ITEM_HEADINGS) + r"""</th></tr></thead><tbody>');
            END IF;
            -- R_CG$G_STRG_ITEMS: one stored item + CG$CF_QTY_BALANCE
            v_rpkg_qty_sum := CG$CF_RPKG_QTY_SUM (q.PORT_CD1, q.STRG_REQ_NBR1, q.STRG_REQ_DT1, q.STRD_ITEM_SEQ1, v_start_dt, v_end_dt);
            v_out_qty_sum := CG$CF_OUT_PKGS_QTY_SUM (q.PORT_CD1, q.STRG_REQ_NBR1, q.STRG_REQ_DT1, q.STRD_ITEM_SEQ1, v_start_dt, v_end_dt);
            dbms_lob.append (retVal, '<tr style="font-weight:bold;">' || HTML_CELL (q.STRD_ITEM_SEQ1) || HTML_CELL (q.GDS_DESC, 'text-align:right;')
                                     || HTML_CELL (q.ACTL_QTY) || HTML_CELL (q.L_PT_PKG_TYPE_DESC1, 'text-align:right;')
                                     || HTML_CELL (q.ACTL_WGT) || HTML_CELL (v_rpkg_qty_sum) || HTML_CELL (v_out_qty_sum)
                                     || HTML_CELL (NVL (q.ACTL_QTY, 0) - (NVL (v_rpkg_qty_sum, 0) + NVL (v_out_qty_sum, 0))) || '</tr>');
            -- R_CG$G_REPKG_ITEMS: CG$Q_REPKG_ITEMS من الـ RDF (link على الصنف المخزن)
            v_rows := 0;
            FOR r IN (SELECT T7.RSLTD_ITEM_SEQ RSLTD_ITEM_SEQ1, T7.RSLTD_ITEM_DESC RSLTD_ITEM_DESC, T7.RPKG_QTY RPKG_QTY,
                             T7.RSLTD_QTY RSLTD_QTY, T10.PKG_TYPE_DESC L_PT_PKG_TYPE_DESC, T7.RPKG_WGT RPKG_WGT,
                             T7.RSLTD_WGT RSLTD_WGT, T7.PORT_CD PORT_CD2, T7.STRG_REQ_NBR STRG_REQ_NBR2,
                             T7.STRG_REQ_DT STRG_REQ_DT2, T7.STRD_ITEM_SEQ STRD_ITEM_SEQ2
                        FROM PKG_TYPES T10,
                             BA_REPKG_REQS T9,
                             BA_STRG_REQ_ITEMS T8,
                             BA_RPKG_RSLTD_ITEMS T7
                       WHERE q.PORT_CD1 = T7.PORT_CD AND q.STRG_REQ_NBR1 = T7.STRG_REQ_NBR AND
                             q.STRG_REQ_DT1 = T7.STRG_REQ_DT AND q.STRD_ITEM_SEQ1 = T7.STRD_ITEM_SEQ AND
                             T7.PORT_CD = T8.PORT_CD AND T7.STRG_REQ_NBR = T8.STRG_REQ_NBR AND
                             T7.STRG_REQ_DT = T8.STRG_REQ_DT AND T7.STRD_ITEM_SEQ = T8.STRD_ITEM_SEQ AND
                             T9.REQ_STA_CD = 4 AND
                             (TO_CHAR (T9.REPKG_REQ_DT, 'YYYY-MM-MI') >= TO_CHAR (v_start_dt, 'YYYY-MM-MI') OR v_start_dt IS NULL) AND
                             (TO_CHAR (T9.REPKG_REQ_DT, 'YYYY-MM-MI') <= TO_CHAR (v_end_dt, 'YYYY-MM-MI') OR v_end_dt IS NULL) AND
                             T8.PORT_CD = T9.PORT_CD (+) AND T8.REPKG_REQ_NBR = T9.REPKG_REQ_NBR (+) AND
                             T8.REPKG_REQ_DT = T9.REPKG_REQ_DT (+) AND
                             T7.PKG_TYPE_CD = T10.PKG_TYPE_CD
                       ORDER BY T7.RSLTD_ITEM_SEQ)
            LOOP
                IF v_rows = 0 THEN
                    dbms_lob.append (retVal, '""" + _sub_table(SPSS8308_REPKG_HEADINGS, 'background:#f6f7fb;') + r"""');
                END IF;
                v_rows := v_rows + 1;
                v_out_rpkg_sum := CG$CF_OUT_RPKG_SUM (r.PORT_CD2, r.STRG_REQ_NBR2, r.STRG_REQ_DT2, r.STRD_ITEM_SEQ2,
                                                      r.RSLTD_ITEM_SEQ1, v_start_dt, v_end_dt);
                dbms_lob.append (retVal, '<tr>' || HTML_CELL (r.RSLTD_ITEM_SEQ1) || HTML_CELL (r.RSLTD_ITEM_DESC, 'text-align:right;')
                                         || HTML_CELL (r.RPKG_QTY) || HTML_CELL (r.RSLTD_QTY)
                                         || HTML_CELL (r.L_PT_PKG_TYPE_DESC, 'text-align:right;')
                                         || HTML_CELL (r.RPKG_WGT) || HTML_CELL (r.RSLTD_WGT) || HTML_CELL (v_out_rpkg_sum)
                                         || HTML_CELL (NVL (r.RSLTD_QTY, 0) - NVL (v_out_rpkg_sum, 0)) || '</tr>');
                v_out_rows := 0;
                -- R_CG$G_OUT_REPKG_ITEMS1: Q_1 من الـ RDF (طلبات إخراج الصنف الناتج)
                FOR o IN (SELECT T11.OUT_REQ_NBR OUT_REQ_NBR1, T11.OUT_REQ_DT OUT_REQ_DT1, T13.DO_NBR DO_NBR1,
                                 T13.DO_ISS_DT DO_ISS_DT1, T16.TYPE_NAME L_DCLTNT_TYPE_NAME1, T15.DCLTN_NBR L_DCLTN_DCLTN_NBR1,
                                 T15.DCLTN_DT L_DCLTN_DCLTN_DT1, SUM (T11.OUT_PKGS_QTY) OUT_QTY_SUM1,
                                 SUM (T11.OUT_PKGS_WGT) OUT_WGT_SUM1
                            FROM BA_OUT_REQS T12,
                                 BA_OUT_ITEMS T11,
                                 DCLTN_TYPES T16,
                                 DECLARATIONS T15,
                                 SEA_DLVY_ORDERS T14,
                                 SEA_DLVY_ITEMS T13
                           WHERE r.PORT_CD2 = T11.PORT_CD AND r.STRG_REQ_NBR2 = T11.STRG_REQ_NBR AND
                                 r.STRG_REQ_DT2 = T11.STRG_REQ_DT AND r.STRD_ITEM_SEQ2 = T11.STRD_ITEM_SEQ AND
                                 r.RSLTD_ITEM_SEQ1 = T11.RSLTD_ITEM_SEQ AND
                                 T12.REQ_STA_CD = 4 AND
                                 (TO_CHAR (T12.OUT_REQ_DT, 'YYYY-MM-MI') >= TO_CHAR (v_start_dt, 'YYYY-MM-MI') OR v_start_dt IS NULL) AND
                                 (TO_CHAR (T12.OUT_REQ_DT, 'YYYY-MM-MI') <= TO_CHAR (v_end_dt, 'YYYY-MM-MI') OR v_end_dt IS NULL) AND
                                 T11.OUT_REQ_DT = T12.OUT_REQ_DT AND T11.PORT_CD = T12.PORT_CD AND T11.OUT_REQ_NBR = T12.OUT_REQ_NBR AND
                                 T11.PORT_CD = T13.PORT_CD (+) AND T11.OUT_REQ_NBR = T13.EXIT_REQ_NBR (+) AND
                                 T11.OUT_REQ_DT = T13.EXIT_REQ_DT (+) AND T11.OUT_ITEM_SEQ = T13.OUT_ITEM_SEQ (+) AND
                                 T13.PORT_CD = T14.PORT_CD (+) AND T13.SHPG_AGNT_NBR = T14.SHPG_AGNT_NBR (+) AND
                                 T13.DO_NBR = T14.DO_NBR (+) AND T13.DO_ISS_DT = T14.DO_ISS_DT (+) AND
                                 T14.PORT_CD = T15.PORT_CD (+) AND T14.DCLTN_ISN = T15.DCLTN_ISN (+) AND
                                 T15.DCLTN_TYPE_CD = T16.TYPE_ID (+)
                           GROUP BY T11.OUT_REQ_NBR, T11.OUT_REQ_DT, T11.PORT_CD, T11.RSLTD_ITEM_SEQ, T11.STRG_REQ_NBR,
                                    T11.STRG_REQ_DT, T11.STRD_ITEM_SEQ, T13.DO_NBR, T13.DO_ISS_DT, T16.TYPE_NAME,
                                    T15.DCLTN_NBR, T15.DCLTN_DT
                           ORDER BY T11.OUT_REQ_DT, T11.OUT_REQ_NBR)
                LOOP
                    IF v_out_rows = 0 THEN
                        dbms_lob.append (retVal, '<tr><td colspan="9" style="padding:2px 18px;"><table class="data" dir="rtl"><thead><tr><th>""" + '</th><th>'.join(SPSS8308_OUT_HEADINGS) + r"""</th></tr></thead><tbody>');
                    END IF;
                    v_out_rows := v_out_rows + 1;
                    dbms_lob.append (retVal, '<tr>' || HTML_CELL (o.OUT_REQ_NBR1) || HTML_CELL (TO_CHAR (o.OUT_REQ_DT1, 'MI-MM-YYYY'))
                                             || HTML_CELL (o.OUT_QTY_SUM1) || HTML_CELL (o.OUT_WGT_SUM1) || HTML_CELL (o.DO_NBR1)
                                             || HTML_CELL (TO_CHAR (o.DO_ISS_DT1, 'MI-MM-YYYY'))
                                             || HTML_CELL (o.L_DCLTNT_TYPE_NAME1, 'text-align:right;') || HTML_CELL (o.L_DCLTN_DCLTN_NBR1)
                                             || HTML_CELL (TO_CHAR (o.L_DCLTN_DCLTN_DT1, 'MI-MM-YYYY')) || '</tr>');
                END LOOP;
                IF v_out_rows > 0 THEN
                    dbms_lob.append (retVal, '</tbody></table></td></tr>');
                END IF;
            END LOOP;
            IF v_rows > 0 THEN
                dbms_lob.append (retVal, '</tbody></table></td></tr>');
            END IF;
            -- R_CG$G_OUT_ITEMS: Q_2 من الـ RDF (طلبات إخراج الصنف المخزن نفسه)، الرأس بس لو فيه صفوف (CS_CG$G_OUT_ITEMS)
            v_rows := 0;
            FOR o IN (SELECT T17.OUT_REQ_NBR OUT_REQ_NBR, T17.OUT_REQ_DT OUT_REQ_DT, T19.DO_NBR DO_NBR, T19.DO_ISS_DT DO_ISS_DT,
                             T22.TYPE_NAME L_DCLTNT_TYPE_NAME, T21.DCLTN_NBR L_DCLTN_DCLTN_NBR, T21.DCLTN_DT L_DCLTN_DCLTN_DT,
                             SUM (T17.OUT_PKGS_QTY) OUT_QTY_SUM, SUM (T17.OUT_PKGS_WGT) OUT_WGT_SUM
                        FROM BA_OUT_REQS T18,
                             BA_OUT_ITEMS T17,
                             DCLTN_TYPES T22,
                             DECLARATIONS T21,
                             SEA_DLVY_ORDERS T20,
                             SEA_DLVY_ITEMS T19
                       WHERE NVL (T17.RSLTD_ITEM_SEQ, 0) = 0 AND
                             q.PORT_CD1 = T17.PORT_CD AND q.STRG_REQ_NBR1 = T17.STRG_REQ_NBR AND
                             q.STRD_ITEM_SEQ1 = T17.STRD_ITEM_SEQ AND q.STRG_REQ_DT1 = T17.STRG_REQ_DT AND
                             T18.REQ_STA_CD = 4 AND
                             (TO_CHAR (T18.OUT_REQ_DT, 'YYYY-MM-MI') >= TO_CHAR (v_start_dt, 'YYYY-MM-MI') OR v_start_dt IS NULL) AND
                             (TO_CHAR (T18.OUT_REQ_DT, 'YYYY-MM-MI') <= TO_CHAR (v_end_dt, 'YYYY-MM-MI') OR v_end_dt IS NULL) AND
                             T17.OUT_REQ_DT = T18.OUT_REQ_DT AND T17.PORT_CD = T18.PORT_CD AND T17.OUT_REQ_NBR = T18.OUT_REQ_NBR AND
                             T17.PORT_CD = T19.PORT_CD (+) AND T17.OUT_REQ_NBR = T19.EXIT_REQ_NBR (+) AND
                             T17.OUT_REQ_DT = T19.EXIT_REQ_DT (+) AND T17.OUT_ITEM_SEQ = T19.OUT_ITEM_SEQ (+) AND
                             T19.PORT_CD = T20.PORT_CD (+) AND T19.SHPG_AGNT_NBR = T20.SHPG_AGNT_NBR (+) AND
                             T19.DO_NBR = T20.DO_NBR (+) AND T19.DO_ISS_DT = T20.DO_ISS_DT (+) AND
                             T20.PORT_CD = T21.PORT_CD (+) AND T20.DCLTN_ISN = T21.DCLTN_ISN (+) AND
                             T21.DCLTN_TYPE_CD = T22.TYPE_ID (+)
                       GROUP BY T17.OUT_REQ_NBR, T17.OUT_REQ_DT, T17.PORT_CD, T17.STRG_REQ_NBR, T17.STRD_ITEM_SEQ,
                                T17.STRG_REQ_DT, T19.DO_NBR, T19.DO_ISS_DT, T22.TYPE_NAME, T21.DCLTN_NBR, T21.DCLTN_DT
                       ORDER BY T17.OUT_REQ_DT, T17.OUT_REQ_NBR)
            LOOP
                IF v_rows = 0 THEN
                    dbms_lob.append (retVal, '""" + _sub_table(SPSS8308_OUT_HEADINGS, 'background:#fbf7f2;') + r"""');
                END IF;
                v_rows := v_rows + 1;
                dbms_lob.append (retVal, '<tr>' || HTML_CELL (o.OUT_REQ_NBR) || HTML_CELL (TO_CHAR (o.OUT_REQ_DT, 'MI-MM-YYYY'))
                                         || HTML_CELL (o.OUT_QTY_SUM) || HTML_CELL (o.OUT_WGT_SUM) || HTML_CELL (o.DO_NBR)
                                         || HTML_CELL (TO_CHAR (o.DO_ISS_DT, 'MI-MM-YYYY'))
                                         || HTML_CELL (o.L_DCLTNT_TYPE_NAME, 'text-align:right;') || HTML_CELL (o.L_DCLTN_DCLTN_NBR)
                                         || HTML_CELL (TO_CHAR (o.L_DCLTN_DCLTN_DT, 'MI-MM-YYYY')) || '</tr>');
            END LOOP;
            IF v_rows > 0 THEN
                dbms_lob.append (retVal, '</tbody></table></td></tr>');
            END IF;
        END LOOP;
        IF v_prev_bl IS NOT NULL THEN
            dbms_lob.append (retVal, '</tbody></table>');
        END IF;
""")

# ----------------------------------------------------------------------------- SPSS8309 (report screen SPSS8309)
# Remaining goods in the storage area: one query (BA_STRG_REQ_ITEMS x BA_STRG_REQS x BA_RPKG_RSLTD_ITEMS x PKG_TYPES,
# outer VSSL_BL_ITEMS / VSSL_BLS / VSSL_MFSTS / SHIPS) with groups CG$G_STRG_REQS > CG$G_VSSL_BLS > CG$G_STRG_ITEMS >
# CG$G_REPKG_ITEMS. Labels as the RDF (م.تغليف on the stored item, م.تخزين on the resulting item - spec D4).
SPSS8309_ITEM_HEADINGS = ('م.تغليف', 'وصف', 'الكمية المخزنة', 'نوع الوحدة', 'الوزن المخزن', 'رصيد الكمية', 'رصيد الوزن')
SPSS8309_REPKG_HEADINGS = ('م.تخزين', 'وصف الصنف بعد التغليف', 'الكمية المغلفة', 'الوزن المغلف', 'الكمية الناتجة',
                           'نوع التغليف', 'الوزن الناتج', 'رصيد الكمية', 'رصيد الوزن')

SPSS8309 = dict(
    name='SPSS8309', folder='SPSS8309', file='SPSS8309.xml', date='2026-12-10',
    query='Q_1 (SHIPS, VSSL_MFSTS, VSSL_BLS, VSSL_BL_ITEMS, BA_STRG_REQS, PKG_TYPES, BA_STRG_REQ_ITEMS, PKG_TYPES, '
          'BA_RPKG_RSLTD_ITEMS) + CG$CF_GOODS_ORIGIN / CG$CF_STRG_DIRECTION',
    title='تقرير متابعة البضائع المتبقيه بمخازن منطقة الإيداع',
    caller='page 8309 through SPSS8309.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS8309/spss8309_body.sql).',
    params=[('P_CURR_PORT_CD', 'الجمرك (فلتر + اسم الجمرك في رأس التقرير - spec D2)'),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير')],
    notes=['الـ query بالـ FROM / WHERE بتاعتها من الـ RDF + شرط الجمرك T0.PORT_CD = P_CURR_PORT_CD زي عدّاد الشاشة '
           '(الـ RDF من غير فلتر جمرك - spec D2). الـ link المكرر على BA_RPKG_RSLTD_ITEMS اتكتب مرة واحدة.',
           'CG$CF_* بالكود الأصلي (parameters بدل الـ binds) + NO_DATA_FOUND -> NULL.',
           'الـ break على طلب التخزين بالجمرك + الرقم + التاريخ، والبوليصة بالمانفيست + التسلسل، والصنف بالتسلسل.',
           'الترتيب = ترتيب الـ break؛ الـ RDF من غير ORDER BY.'],
    decls=impr.PORT_NAME_TRIGGER_DECL
          + "    FUNCTION CG$CF_GOODS_ORIGIN (P_GOODS_ORIGIN_CD NUMBER) RETURN VARCHAR2;\n"
          + "    FUNCTION CG$CF_STRG_DIRECTION (P_STRG_DIRECTION_CD NUMBER) RETURN VARCHAR2;\n",
    layout=['Layout of SPSS8309.rdf (right to left):',
            '  margin : port name, title P_MODULE_NAME, footer رقم التقرير / التاريخ + page',
            '  R_CG$G_STRG_REQS (storage request): طلب التخزين, تاريخ الطلب, المالك, جهة ورود البضاعة, الغرض من الإيداع',
            '  R_CG$G_VSSL_BLS (BL): رقم مانفيست, الباخرة, التسلسل, البوليصة',
            '  R_CG$G_STRG_ITEMS (stored item): ' + ', '.join(SPSS8309_ITEM_HEADINGS),
            '  R_CG$G_REPKG_ITEMS (resulting item): ' + ', '.join(SPSS8309_REPKG_HEADINGS)],
    formulas=impr.PORT_NAME_TRIGGER + r"""
    -- CG$CF_GOODS_ORIGIN من الـ RDF: وصف جهة ورود البضاعة
    FUNCTION CG$CF_GOODS_ORIGIN (P_GOODS_ORIGIN_CD NUMBER) RETURN VARCHAR2 IS
    CS_RETURN_VAR VARCHAR2 (200);
    BEGIN
     SELECT RV_MEANING INTO CS_RETURN_VAR FROM CG_REF_CODES
     WHERE RV_DOMAIN = 'BA_GDS_ORIGINS' AND RV_LOW_VALUE = P_GOODS_ORIGIN_CD;
     RETURN CS_RETURN_VAR;
    EXCEPTION
     WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
      RETURN NULL;
    END CG$CF_GOODS_ORIGIN;

    -- CG$CF_STRG_DIRECTION من الـ RDF: وصف الغرض من الإيداع
    FUNCTION CG$CF_STRG_DIRECTION (P_STRG_DIRECTION_CD NUMBER) RETURN VARCHAR2 IS
    CS_RETURN_VAR VARCHAR2 (255);
    BEGIN
     SELECT RV_MEANING INTO CS_RETURN_VAR FROM CG_REF_CODES
     WHERE RV_DOMAIN = 'BA_DIRECTION_TYPES' AND RV_LOW_VALUE = P_STRG_DIRECTION_CD;
     RETURN CS_RETURN_VAR;
    EXCEPTION
     WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
      RETURN NULL;
    END CG$CF_STRG_DIRECTION;
""",
    vars=r"""        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER2;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER3;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_prev_req             VARCHAR2 (4000);  -- CG$G_STRG_REQS اللي فات (break)
        v_prev_bl              VARCHAR2 (4000);  -- CG$G_VSSL_BLS اللي فات (break)
        v_prev_item            VARCHAR2 (4000);  -- CG$G_STRG_ITEMS اللي فات (break)
""",
    init=r"""
        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
""",
    header=impr.standard_header(),
    data=r"""
        -- Q_1 من الـ RDF (نفس الـ FROM / WHERE) + الجمرك (spec D2)
        FOR q IN (SELECT T0.STRG_REQ_NBR STRG_REQ_NBR1, T0.STRG_REQ_DT STRG_REQ_DT1, T2.OWNER_NAME L_BASR_OWNER_NAME,
                         T2.STRG_DIRECTION_CD L_BASR_STRG_DIRECTION_CD, T2.GOODS_ORIGIN_CD L_BASR_GOODS_ORIGIN_CD,
                         T0.MFST_NBR MFST_NBR, T6.VSSL_ARBC_NAME L_SHP_VSSL_ARBC_NAME, T0.BL_SEQ BL_SEQ,
                         T4.BL_NBR L_VB_BL_NBR, T0.STRD_ITEM_SEQ STRD_ITEM_SEQ1, T0.GDS_DESC GDS_DESC,
                         T0.ACTL_QTY ACTL_QTY, T1.PKG_TYPE_DESC L_PT_PKG_TYPE_DESC1, T0.ACTL_WGT ACTL_WGT,
                         T0.PKGS_QTY_BALC PKGS_QTY_BALC, T0.PKGS_WGT_BALC PKGS_WGT_BALC,
                         T0.PORT_CD PORT_CD1, T0.MFST_TYPE MFST_TYPE, T0.MFST_DT MFST_DT,
                         T7.RSLTD_ITEM_SEQ RSLTD_ITEM_SEQ, T7.RSLTD_ITEM_DESC RSLTD_ITEM_DESC, T7.RPKG_QTY RPKG_QTY,
                         T7.RPKG_WGT RPKG_WGT, T7.RSLTD_QTY RSLTD_QTY, T8.PKG_TYPE_DESC L_PT_PKG_TYPE_DESC,
                         T7.RSLTD_WGT RSLTD_WGT, T7.RSLTD_QTY_BALC RSLTD_QTY_BALC, T7.RSLTD_WGT_BALC RSLTD_WGT_BALC
                    FROM SHIPS T6,
                         VSSL_MFSTS T5,
                         VSSL_BLS T4,
                         VSSL_BL_ITEMS T3,
                         BA_STRG_REQS T2,
                         PKG_TYPES T1,
                         BA_STRG_REQ_ITEMS T0,
                         PKG_TYPES T8,
                         BA_RPKG_RSLTD_ITEMS T7
                   WHERE (T0.PKGS_QTY_BALC > 0 OR (T0.REPKG_REQ_NBR IS NOT NULL AND T0.REPKG_REQ_DT IS NOT NULL)) AND
                         T0.PORT_CD = v_p_curr_port_cd AND
                         T0.PKG_TYPE_CD = T1.PKG_TYPE_CD AND
                         T2.REQ_STA_CD = 4 AND
                         T0.PORT_CD = T2.PORT_CD AND T0.STRG_REQ_NBR = T2.STRG_REQ_NBR AND T0.STRG_REQ_DT = T2.STRG_REQ_DT AND
                         T0.PORT_CD = T3.PORT_CD (+) AND T0.MFST_TYPE = T3.MFST_TYPE (+) AND T0.MFST_NBR = T3.MFST_NBR (+) AND
                         T0.MFST_DT = T3.MFST_DT (+) AND T0.BL_SEQ = T3.BL_SEQ (+) AND T0.BL_ITEM_SEQ = T3.ITEM_SEQ (+) AND
                         T3.PORT_CD = T4.PORT_CD (+) AND T3.MFST_TYPE = T4.MFST_TYPE (+) AND T3.MFST_NBR = T4.MFST_NBR (+) AND
                         T3.MFST_DT = T4.MFST_DT (+) AND T3.BL_SEQ = T4.BL_SEQ (+) AND
                         T4.PORT_CD = T5.PORT_CD (+) AND T4.MFST_TYPE = T5.MFST_TYPE (+) AND T4.MFST_NBR = T5.MFST_NBR (+) AND
                         T4.MFST_DT = T5.MFST_DT (+) AND
                         T5.PORT_CD = T6.PORT_CD (+) AND T5.SHIP_CD = T6.SHIP_CD (+) AND
                         T7.RSLTD_QTY_BALC > 0 AND
                         T0.PORT_CD = T7.PORT_CD AND T0.STRG_REQ_NBR = T7.STRG_REQ_NBR AND T0.STRG_REQ_DT = T7.STRG_REQ_DT AND
                         T0.STRD_ITEM_SEQ = T7.STRD_ITEM_SEQ AND
                         T7.PKG_TYPE_CD = T8.PKG_TYPE_CD
                   ORDER BY T0.PORT_CD, T0.STRG_REQ_NBR, T0.STRG_REQ_DT, T0.MFST_TYPE, T0.MFST_NBR, T0.MFST_DT, T0.BL_SEQ,
                            T0.STRD_ITEM_SEQ, T7.RSLTD_ITEM_SEQ)
        LOOP
            -- R_CG$G_STRG_REQS: break on the storage request
            IF v_prev_req IS NULL OR v_prev_req <> q.PORT_CD1 || '|' || q.STRG_REQ_NBR1 || '|' || TO_CHAR (q.STRG_REQ_DT1, 'YYYYMMDDHH24MISS') THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table></td></tr></tbody></table>');
                END IF;
                v_prev_req := q.PORT_CD1 || '|' || q.STRG_REQ_NBR1 || '|' || TO_CHAR (q.STRG_REQ_DT1, 'YYYYMMDDHH24MISS');
                v_prev_bl := NULL;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:1px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('طلب التخزين :', q.STRG_REQ_NBR1) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ الطلب :', TO_CHAR (q.STRG_REQ_DT1, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('المالك :', q.L_BASR_OWNER_NAME) || '</td></tr><tr><td colspan="2">'
                                         || LABEL_VALUE ('جهة ورود البضاعة :', CG$CF_GOODS_ORIGIN (q.L_BASR_GOODS_ORIGIN_CD)) || '</td><td>'
                                         || LABEL_VALUE ('الغرض من الإيداع :', CG$CF_STRG_DIRECTION (q.L_BASR_STRG_DIRECTION_CD))
                                         || '</td></tr></tbody></table>');
            END IF;
            -- R_CG$G_VSSL_BLS: break on the manifest / BL
            IF v_prev_bl IS NULL OR v_prev_bl <> q.MFST_TYPE || '|' || q.MFST_NBR || '|' || TO_CHAR (q.MFST_DT, 'YYYYMMDD') || '|' || q.BL_SEQ THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table></td></tr></tbody></table>');
                END IF;
                v_prev_bl := q.MFST_TYPE || '|' || q.MFST_NBR || '|' || TO_CHAR (q.MFST_DT, 'YYYYMMDD') || '|' || q.BL_SEQ;
                v_prev_item := NULL;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                         || LABEL_VALUE ('رقم مانفيست :', q.MFST_NBR) || '</td><td>'
                                         || LABEL_VALUE ('الباخرة :', q.L_SHP_VSSL_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('التسلسل :', q.BL_SEQ) || '</td><td>'
                                         || LABEL_VALUE ('البوليصة :', q.L_VB_BL_NBR)
                                         || '</td></tr></tbody></table>');
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>""" + '</th><th>'.join(SPSS8309_ITEM_HEADINGS) + r"""</th></tr></thead><tbody>');
            END IF;
            -- R_CG$G_STRG_ITEMS: break on the stored item, then its resulting-items table
            IF v_prev_item IS NULL OR v_prev_item <> TO_CHAR (q.STRD_ITEM_SEQ1) THEN
                IF v_prev_item IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table></td></tr>');   -- resulting items of the previous item
                END IF;
                v_prev_item := TO_CHAR (q.STRD_ITEM_SEQ1);
                dbms_lob.append (retVal, '<tr style="font-weight:bold;">' || HTML_CELL (q.STRD_ITEM_SEQ1) || HTML_CELL (q.GDS_DESC, 'text-align:right;')
                                         || HTML_CELL (q.ACTL_QTY) || HTML_CELL (q.L_PT_PKG_TYPE_DESC1, 'text-align:right;')
                                         || HTML_CELL (q.ACTL_WGT) || HTML_CELL (q.PKGS_QTY_BALC) || HTML_CELL (q.PKGS_WGT_BALC) || '</tr>');
                dbms_lob.append (retVal, '<tr><td colspan="7" style="padding:2px 18px;"><table class="data" dir="rtl" style="background:#f6f7fb;"><thead><tr><th>""" + '</th><th>'.join(SPSS8309_REPKG_HEADINGS) + r"""</th></tr></thead><tbody>');
            END IF;
            -- R_CG$G_REPKG_ITEMS: one resulting item
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.RSLTD_ITEM_SEQ) || HTML_CELL (q.RSLTD_ITEM_DESC, 'text-align:right;')
                                     || HTML_CELL (q.RPKG_QTY) || HTML_CELL (q.RPKG_WGT) || HTML_CELL (q.RSLTD_QTY)
                                     || HTML_CELL (q.L_PT_PKG_TYPE_DESC, 'text-align:right;') || HTML_CELL (q.RSLTD_WGT)
                                     || HTML_CELL (q.RSLTD_QTY_BALC) || HTML_CELL (q.RSLTD_WGT_BALC) || '</tr>');
        END LOOP;
        IF v_prev_bl IS NOT NULL THEN
            dbms_lob.append (retVal, '</tbody></table></td></tr></tbody></table>');
        END IF;
""")


# ----------------------------------------------------------------------------- SPSS8311 (report screen SPSS8311)
# Import declarations of the user port in a period whose goods left the storage area: Q_1 (DECLARATIONS, SEA_DLVY_ORDERS,
# SEA_DLVY_ITEMS, BA_OUT_ITEMS, BA_STRG_REQ_ITEMS) group G_DCLTN_ISN1 (one record per row) > Q_2 G_ITEM (DCLTN_ITEMS of the
# declaration, tariff item / chapter filter); a record without items is not printed (R_G_FINAL_TARIFF_CD1FormatTrig).
SPSS8311_ITEM_HEADINGS = ('بند التعرفة', 'وصف البضاعة', 'بلد المنشأ', 'الكمية', 'الوزن', 'الوحدة', 'قيمة البضاعة')
SPSS8311 = dict(
    name='SPSS8311', folder='SPSS8311', file='SPSS8311.xml', date='2026-12-10',
    query='Q_1 (DECLARATIONS, SEA_DLVY_ORDERS, SEA_DLVY_ITEMS, BA_OUT_ITEMS, BA_STRG_REQ_ITEMS) > Q_2 (DCLTN_ITEMS, '
          'HARMONIZED_TARIFF) + IMPR_NAME / GOODS_ORIGN / OWNER_NAME / CTRY_NAME / INV_MSR_NAME',
    title='تفاصيل بيانات الاستيراد من منطقة الايداع',
    caller='page 8311 through SPSS8311.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS8311/spss8311_body.sql).',
    params=[('START_DT', "من تاريخ هجري 'YYYY-MM-MI' (فاضي = مفيش صفوف زي BETWEEN في الـ RDF)"),
            ('END_DT', "إلى تاريخ هجري 'YYYY-MM-MI'"),
            ('P_FINAL_TARIFF_CD', 'بند التعرفة (بداية البند LIKE، فاضي = الكل)'),
            ('P_CHPT_CODE', 'رقم الفصل (فاضي = الكل)'),
            ('P_IMPR_NBR', 'رقم المستورد (فاضي = الكل)'),
            ('P_CURR_PORT_CD', 'جمرك المستخدم (فلتر البيانات + اسم الجمرك في رأس التقرير)'),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير')],
    notes=['Q_1 و Q_2 بالـ FROM / WHERE بتاعتهم من الـ RDF؛ الـ link (PORT_CD, DCLTN_ISN) بقى شرط في Q_2.',
           'الفترة: DCLTN_DT BETWEEN START_DT AND END_DT اتكتبت مقارنة نص YYYY-MM-MI (اليوم كله داخل - spec D4).',
           'السجل اللي مالوش أصناف ما بيتطبعش (CS_COUNT = 0 -> R_G_FINAL_TARIFF_CD1FormatTrig FALSE).',
           'الصيغ (IMPR_NAME, GOODS_ORIGN, OWNER_NAME, CTRY_NAME, INV_MSR_NAME) بالكود الأصلي + أي خطأ -> NULL.',
           'ترتيب Q_1 زي الـ RDF (DCLTN_TYPE_CD, رقم البيان, التاريخ)؛ Q_2 من غير ORDER BY في الـ RDF -> FINAL_TARIFF_CD.'],
    decls=impr.PORT_NAME_TRIGGER_DECL
          + "    FUNCTION IMPR_NAMEFormula (P_IMPR_NBR VARCHAR2, P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;\n"
          + "    FUNCTION GOODS_ORIGNFormula (P_CURR_PORT_CD VARCHAR2, P_STRG_REQ_NBR NUMBER, P_STRG_REQ_DT DATE) RETURN VARCHAR2;\n"
          + "    FUNCTION OWNER_NAMEFormula (P_CURR_PORT_CD VARCHAR2, P_STRG_REQ_NBR NUMBER, P_STRG_REQ_DT DATE) RETURN VARCHAR2;\n"
          + "    FUNCTION CTRY_NAMEFormula (P_CTRY_CD VARCHAR2) RETURN VARCHAR2;\n"
          + "    FUNCTION INV_MSR_NAMEFormula (P_INV_MSR_UNIT VARCHAR2) RETURN VARCHAR2;\n",
    layout=['Layout of SPSS8311.rdf (right to left):',
            '  margin : port name, title P_MODULE_NAME, footer رقم التقرير / التاريخ + page',
            '  R_G_FINAL_TARIFF_CD1 (Q_1 row): رقم البيان, تاريخ البيان, اسم المستورد, رقم طلب (الإخراج), تاريخ طلب الأخراج, '
            'رقم طلب التخزين, تاريخ طلب التخزين, مصدر البضاعة, مالك',
            '  R_G_FINAL_TARIFF_CD (declaration item): ' + ', '.join(SPSS8311_ITEM_HEADINGS)],
    formulas=impr.PORT_NAME_TRIGGER + r"""
    -- IMPR_NAMEFormula من الـ RDF: اسم المستورد في جمرك المستخدم
    FUNCTION IMPR_NAMEFormula (P_IMPR_NBR VARCHAR2, P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2 IS
    X VARCHAR2 (200);
    BEGIN
     SELECT ARBC_IMPR_NAME INTO X FROM IMPORTERS WHERE IMPR_NBR = P_IMPR_NBR AND PORT_CD = P_CURR_PORT_CD;
     RETURN X;
    EXCEPTION WHEN OTHERS THEN RETURN NULL;
    END IMPR_NAMEFormula;

    -- GOODS_ORIGNFormula من الـ RDF: مصدر البضاعة لطلب التخزين
    FUNCTION GOODS_ORIGNFormula (P_CURR_PORT_CD VARCHAR2, P_STRG_REQ_NBR NUMBER, P_STRG_REQ_DT DATE) RETURN VARCHAR2 IS
    X VARCHAR2 (50);
    BEGIN
     SELECT RV_MEANING INTO X
     FROM CG_REF_CODES
     WHERE RV_DOMAIN = 'BA_GDS_ORIGINS' AND
     RV_LOW_VALUE = (SELECT GOODS_ORIGIN_CD FROM BA_STRG_REQS
      WHERE PORT_CD = P_CURR_PORT_CD AND STRG_REQ_NBR = P_STRG_REQ_NBR AND STRG_REQ_DT = P_STRG_REQ_DT);
     RETURN X;
    EXCEPTION WHEN OTHERS THEN RETURN NULL;
    END GOODS_ORIGNFormula;

    -- OWNER_NAMEFormula من الـ RDF: مالك طلب التخزين
    FUNCTION OWNER_NAMEFormula (P_CURR_PORT_CD VARCHAR2, P_STRG_REQ_NBR NUMBER, P_STRG_REQ_DT DATE) RETURN VARCHAR2 IS
    X VARCHAR2 (200);
    BEGIN
     SELECT OWNER_NAME INTO X FROM BA_STRG_REQS
      WHERE PORT_CD = P_CURR_PORT_CD AND STRG_REQ_NBR = P_STRG_REQ_NBR AND STRG_REQ_DT = P_STRG_REQ_DT;
     RETURN X;
    EXCEPTION WHEN OTHERS THEN RETURN NULL;
    END OWNER_NAMEFormula;

    -- CTRY_NAMEFormula من الـ RDF: بلد المنشأ
    FUNCTION CTRY_NAMEFormula (P_CTRY_CD VARCHAR2) RETURN VARCHAR2 IS
    X VARCHAR2 (200);
    BEGIN
     SELECT CRTY_ARBC_NAME INTO X FROM COUNTRIES WHERE CTRY_CD = P_CTRY_CD;
     RETURN X;
    EXCEPTION WHEN OTHERS THEN RETURN NULL;
    END CTRY_NAMEFormula;

    -- INV_MSR_NAMEFormula من الـ RDF: الوحدة
    FUNCTION INV_MSR_NAMEFormula (P_INV_MSR_UNIT VARCHAR2) RETURN VARCHAR2 IS
    X VARCHAR2 (200);
    BEGIN
     SELECT MSR_ARBC_NAME INTO X FROM MEASURE_UNITS WHERE MSR_UNIT = P_INV_MSR_UNIT;
     RETURN X;
    EXCEPTION WHEN OTHERS THEN RETURN NULL;
    END INV_MSR_NAMEFormula;
""",
    vars=r"""        v_start_dt             DATE := TO_DATE (P_PARAMETER1, 'YYYY-MM-MI');
        v_end_dt               DATE := TO_DATE (P_PARAMETER2, 'YYYY-MM-MI');
        v_final_tariff_cd      VARCHAR2 (100) := TRIM (P_PARAMETER3);
        v_chpt_code            VARCHAR2 (100) := TRIM (P_PARAMETER4);
        v_impr_nbr             VARCHAR2 (100) := TRIM (P_PARAMETER5);
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER6);
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER7;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER8;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_items                CLOB;             -- G_ITEM rows of the current Q_1 record
        v_item_count           PLS_INTEGER;      -- CS_COUNT
""",
    init=r"""
        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
""",
    header=impr.standard_header(),
    data=r"""
        -- Q_1 من الـ RDF (نفس الـ FROM / WHERE / ORDER BY)؛ الفترة نص YYYY-MM-MI (spec D4)
        FOR q IN (SELECT DCLTN.PORT_CD PORT_CD2, DCLTN.IMPR_NBR IMPR_NBR, DCLTN.DCLTN_ISN DCLTN_ISN2,
                         DCLTN.DCLTN_DT DCLTN_DCLTN_DT, DCLTN.DCLTN_NBR DCLTN_DCLTN_NBR,
                         OTI.OUT_REQ_NBR OUT_REQ_NBR, OTI.OUT_REQ_DT OUT_REQ_DT,
                         OTI.STRG_REQ_NBR STRG_REQ_NBR, OTI.STRG_REQ_DT STRG_REQ_DT
                    FROM DECLARATIONS DCLTN,
                         SEA_DLVY_ORDERS SDO,
                         SEA_DLVY_ITEMS SDI,
                         BA_OUT_ITEMS OTI,
                         BA_STRG_REQ_ITEMS SRI
                   WHERE DCLTN.PORT_CD = v_p_curr_port_cd AND
                         TO_CHAR (DCLTN.DCLTN_DT, 'YYYY-MM-MI') BETWEEN TO_CHAR (v_start_dt, 'YYYY-MM-MI') AND TO_CHAR (v_end_dt, 'YYYY-MM-MI') AND
                         (DCLTN.IMPR_NBR = v_impr_nbr OR v_impr_nbr IS NULL) AND
                         DCLTN.PORT_CD = SDO.PORT_CD AND DCLTN.DCLTN_ISN = SDO.DCLTN_ISN AND
                         SDO.PORT_CD = SDI.PORT_CD AND SDO.SHPG_AGNT_NBR = SDI.SHPG_AGNT_NBR AND
                         SDO.DO_NBR = SDI.DO_NBR AND SDO.DO_ISS_DT = SDI.DO_ISS_DT AND
                         SDI.PORT_CD = OTI.PORT_CD AND SDI.EXIT_REQ_NBR = OTI.OUT_REQ_NBR AND
                         SDI.EXIT_REQ_DT = OTI.OUT_REQ_DT AND SDI.OUT_ITEM_SEQ = OTI.OUT_ITEM_SEQ AND
                         OTI.PORT_CD = SRI.PORT_CD AND OTI.STRG_REQ_NBR = SRI.STRG_REQ_NBR AND
                         OTI.STRG_REQ_DT = SRI.STRG_REQ_DT AND OTI.STRD_ITEM_SEQ = SRI.STRD_ITEM_SEQ
                   ORDER BY DCLTN.DCLTN_TYPE_CD, DCLTN_DCLTN_NBR, DCLTN_DCLTN_DT)
        LOOP
            -- Q_2 (G_ITEM) of the declaration: link PORT_CD / DCLTN_ISN + tariff item / chapter filter of the RDF
            v_items := NULL;
            v_item_count := 0;
            FOR i IN (SELECT DCLTN_ITEMS.CTRY_CD, DCLTN_ITEMS.FINAL_TARIFF_CD, DCLTN_ITEMS.ITEM_DESC,
                             DCLTN_ITEMS.INV_MSR_UNIT, DCLTN_ITEMS.INV_QTY, DCLTN_ITEMS.INV_COST, DCLTN_ITEMS.GROSS_WT
                        FROM DCLTN_ITEMS
                       WHERE DCLTN_ITEMS.PORT_CD = q.PORT_CD2 AND DCLTN_ITEMS.DCLTN_ISN = q.DCLTN_ISN2 AND
                             (DCLTN_ITEMS.FINAL_TARIFF_CD LIKE v_final_tariff_cd || '%' OR v_final_tariff_cd IS NULL) AND
                             DCLTN_ITEMS.FINAL_TARIFF_CD IN (SELECT HRMNZD_CODE FROM HARMONIZED_TARIFF
                                                              WHERE HARMONIZED_TARIFF.CHPT_CODE = NVL (v_chpt_code, HARMONIZED_TARIFF.CHPT_CODE))
                       ORDER BY DCLTN_ITEMS.FINAL_TARIFF_CD)
            LOOP
                v_item_count := v_item_count + 1;
                v_items := v_items || '<tr>' || HTML_CELL (i.FINAL_TARIFF_CD) || HTML_CELL (i.ITEM_DESC, 'text-align:right;')
                           || HTML_CELL (CTRY_NAMEFormula (i.CTRY_CD), 'text-align:right;') || HTML_CELL (i.INV_QTY)
                           || HTML_CELL (i.GROSS_WT) || HTML_CELL (INV_MSR_NAMEFormula (i.INV_MSR_UNIT), 'text-align:right;')
                           || HTML_CELL (i.INV_COST) || '</tr>';
            END LOOP;
            -- R_G_FINAL_TARIFF_CD1FormatTrig: CS_COUNT = 0 -> the record is not printed
            IF v_item_count > 0 THEN
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:1px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('رقم البيان :', q.DCLTN_DCLTN_NBR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ البيان :', TO_CHAR (q.DCLTN_DCLTN_DT, 'MI-MM-YYYY')) || '</td><td colspan="2">'
                                         || LABEL_VALUE ('اسم المستورد :', IMPR_NAMEFormula (q.IMPR_NBR, v_p_curr_port_cd)) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('رقم طلب الإخراج :', q.OUT_REQ_NBR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ طلب الأخراج :', TO_CHAR (q.OUT_REQ_DT, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('رقم طلب التخزين :', q.STRG_REQ_NBR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ طلب التخزين :', TO_CHAR (q.STRG_REQ_DT, 'MI-MM-YYYY')) || '</td></tr><tr><td colspan="2">'
                                         || LABEL_VALUE ('مصدر البضاعة :', GOODS_ORIGNFormula (v_p_curr_port_cd, q.STRG_REQ_NBR, q.STRG_REQ_DT)) || '</td><td colspan="2">'
                                         || LABEL_VALUE ('مالك :', OWNER_NAMEFormula (v_p_curr_port_cd, q.STRG_REQ_NBR, q.STRG_REQ_DT))
                                         || '</td></tr></tbody></table>');
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>""" + '</th><th>'.join(SPSS8311_ITEM_HEADINGS) + r"""</th></tr></thead><tbody>');
                dbms_lob.append (retVal, v_items);
                dbms_lob.append (retVal, '</tbody></table>');
            END IF;
        END LOOP;
""")


# ----------------------------------------------------------------------------- SPSS8312 (report screen SPSS8312)
# Declarations of the user port (SPSS8311 clone, route through the BL entries) in a period whose goods left the storage area: Q_1 (DECLARATIONS, VSSL_BLS,
# VSSL_BL_ITEMS, BL_ITEM_ENTRIES, BA_OUT_ITEMS, BA_STRG_REQ_ITEMS) group G_DCLTN_ISN1 (one record per row) > Q_2 G_ITEM (DCLTN_ITEMS of the
# declaration, tariff item / chapter filter); a record without items is not printed (R_G_FINAL_TARIFF_CD1FormatTrig).
SPSS8312_ITEM_HEADINGS = SPSS8311_ITEM_HEADINGS  # same layout
SPSS8312 = dict(
    name='SPSS8312', folder='SPSS8312', file='SPSS8312.xml', date='2026-12-10',
    query='Q_1 (DECLARATIONS, VSSL_BLS, VSSL_BL_ITEMS, BL_ITEM_ENTRIES, BA_OUT_ITEMS, BA_STRG_REQ_ITEMS) > Q_2 (DCLTN_ITEMS, '
          'HARMONIZED_TARIFF) + IMPR_NAME / GOODS_ORIGN / OWNER_NAME / CTRY_NAME / INV_MSR_NAME',
    title='تفاصيل بيانات التصدير من منطقة الايداع',
    caller='page 8312 through SPSS8312.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS8312/spss8312_body.sql).',
    params=[('START_DT', "من تاريخ هجري 'YYYY-MM-MI' (فاضي = مفيش صفوف زي BETWEEN في الـ RDF)"),
            ('END_DT', "إلى تاريخ هجري 'YYYY-MM-MI'"),
            ('P_FINAL_TARIFF_CD', 'بند التعرفة (بداية البند LIKE، فاضي = الكل)'),
            ('P_CHPT_CODE', 'رقم الفصل (فاضي = الكل)'),
            ('P_IMPR_NBR', 'رقم المستورد (فاضي = الكل)'),
            ('P_CURR_PORT_CD', 'جمرك المستخدم (فلتر البيانات + اسم الجمرك في رأس التقرير)'),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير')],
    notes=['Q_1 و Q_2 بالـ FROM / WHERE بتاعتهم من الـ RDF؛ الـ link (PORT_CD, DCLTN_ISN) بقى شرط في Q_2.',
           'الفترة: DCLTN_DT BETWEEN START_DT AND END_DT اتكتبت مقارنة نص YYYY-MM-MI (اليوم كله داخل - spec D4).',
           'السجل اللي مالوش أصناف ما بيتطبعش (CS_COUNT = 0 -> R_G_FINAL_TARIFF_CD1FormatTrig FALSE).',
           'الصيغ (IMPR_NAME, GOODS_ORIGN, OWNER_NAME, CTRY_NAME, INV_MSR_NAME) بالكود الأصلي + أي خطأ -> NULL.',
           'ترتيب Q_1 زي الـ RDF (DCLTN_TYPE_CD, رقم البيان, التاريخ)؛ Q_2 من غير ORDER BY في الـ RDF -> FINAL_TARIFF_CD.'],
    decls=impr.PORT_NAME_TRIGGER_DECL
          + "    FUNCTION IMPR_NAMEFormula (P_IMPR_NBR VARCHAR2, P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;\n"
          + "    FUNCTION GOODS_ORIGNFormula (P_CURR_PORT_CD VARCHAR2, P_STRG_REQ_NBR NUMBER, P_STRG_REQ_DT DATE) RETURN VARCHAR2;\n"
          + "    FUNCTION OWNER_NAMEFormula (P_CURR_PORT_CD VARCHAR2, P_STRG_REQ_NBR NUMBER, P_STRG_REQ_DT DATE) RETURN VARCHAR2;\n"
          + "    FUNCTION CTRY_NAMEFormula (P_CTRY_CD VARCHAR2) RETURN VARCHAR2;\n"
          + "    FUNCTION INV_MSR_NAMEFormula (P_INV_MSR_UNIT VARCHAR2) RETURN VARCHAR2;\n",
    layout=['Layout of SPSS8312.rdf (right to left):',
            '  margin : port name, title P_MODULE_NAME, footer رقم التقرير / التاريخ + page',
            '  R_G_FINAL_TARIFF_CD1 (Q_1 row): رقم البيان, تاريخ البيان, اسم المستورد, رقم طلب (الإخراج), تاريخ طلب الأخراج, '
            'رقم طلب التخزين, تاريخ طلب التخزين, مصدر البضاعة, مالك',
            '  R_G_FINAL_TARIFF_CD (declaration item): ' + ', '.join(SPSS8312_ITEM_HEADINGS)],
    formulas=impr.PORT_NAME_TRIGGER + r"""
    -- IMPR_NAMEFormula من الـ RDF: اسم المستورد في جمرك المستخدم
    FUNCTION IMPR_NAMEFormula (P_IMPR_NBR VARCHAR2, P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2 IS
    X VARCHAR2 (200);
    BEGIN
     SELECT ARBC_IMPR_NAME INTO X FROM IMPORTERS WHERE IMPR_NBR = P_IMPR_NBR AND PORT_CD = P_CURR_PORT_CD;
     RETURN X;
    EXCEPTION WHEN OTHERS THEN RETURN NULL;
    END IMPR_NAMEFormula;

    -- GOODS_ORIGNFormula من الـ RDF: مصدر البضاعة لطلب التخزين
    FUNCTION GOODS_ORIGNFormula (P_CURR_PORT_CD VARCHAR2, P_STRG_REQ_NBR NUMBER, P_STRG_REQ_DT DATE) RETURN VARCHAR2 IS
    X VARCHAR2 (50);
    BEGIN
     SELECT RV_MEANING INTO X
     FROM CG_REF_CODES
     WHERE RV_DOMAIN = 'BA_GDS_ORIGINS' AND
     RV_LOW_VALUE = (SELECT GOODS_ORIGIN_CD FROM BA_STRG_REQS
      WHERE PORT_CD = P_CURR_PORT_CD AND STRG_REQ_NBR = P_STRG_REQ_NBR AND STRG_REQ_DT = P_STRG_REQ_DT);
     RETURN X;
    EXCEPTION WHEN OTHERS THEN RETURN NULL;
    END GOODS_ORIGNFormula;

    -- OWNER_NAMEFormula من الـ RDF: مالك طلب التخزين
    FUNCTION OWNER_NAMEFormula (P_CURR_PORT_CD VARCHAR2, P_STRG_REQ_NBR NUMBER, P_STRG_REQ_DT DATE) RETURN VARCHAR2 IS
    X VARCHAR2 (200);
    BEGIN
     SELECT OWNER_NAME INTO X FROM BA_STRG_REQS
      WHERE PORT_CD = P_CURR_PORT_CD AND STRG_REQ_NBR = P_STRG_REQ_NBR AND STRG_REQ_DT = P_STRG_REQ_DT;
     RETURN X;
    EXCEPTION WHEN OTHERS THEN RETURN NULL;
    END OWNER_NAMEFormula;

    -- CTRY_NAMEFormula من الـ RDF: بلد المنشأ
    FUNCTION CTRY_NAMEFormula (P_CTRY_CD VARCHAR2) RETURN VARCHAR2 IS
    X VARCHAR2 (200);
    BEGIN
     SELECT CRTY_ARBC_NAME INTO X FROM COUNTRIES WHERE CTRY_CD = P_CTRY_CD;
     RETURN X;
    EXCEPTION WHEN OTHERS THEN RETURN NULL;
    END CTRY_NAMEFormula;

    -- INV_MSR_NAMEFormula من الـ RDF: الوحدة
    FUNCTION INV_MSR_NAMEFormula (P_INV_MSR_UNIT VARCHAR2) RETURN VARCHAR2 IS
    X VARCHAR2 (200);
    BEGIN
     SELECT MSR_ARBC_NAME INTO X FROM MEASURE_UNITS WHERE MSR_UNIT = P_INV_MSR_UNIT;
     RETURN X;
    EXCEPTION WHEN OTHERS THEN RETURN NULL;
    END INV_MSR_NAMEFormula;
""",
    vars=r"""        v_start_dt             DATE := TO_DATE (P_PARAMETER1, 'YYYY-MM-MI');
        v_end_dt               DATE := TO_DATE (P_PARAMETER2, 'YYYY-MM-MI');
        v_final_tariff_cd      VARCHAR2 (100) := TRIM (P_PARAMETER3);
        v_chpt_code            VARCHAR2 (100) := TRIM (P_PARAMETER4);
        v_impr_nbr             VARCHAR2 (100) := TRIM (P_PARAMETER5);
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER6);
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER7;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER8;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_items                CLOB;             -- G_ITEM rows of the current Q_1 record
        v_item_count           PLS_INTEGER;      -- CS_COUNT
""",
    init=r"""
        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
""",
    header=impr.standard_header(),
    data=r"""
        -- Q_1 من الـ RDF (نفس الـ FROM / WHERE / ORDER BY)؛ الفترة نص YYYY-MM-MI (spec D4)
        FOR q IN (SELECT DCLTN.PORT_CD PORT_CD2, DCLTN.IMPR_NBR IMPR_NBR, DCLTN.DCLTN_ISN DCLTN_ISN2,
                         DCLTN.DCLTN_DT DCLTN_DCLTN_DT, DCLTN.DCLTN_NBR DCLTN_DCLTN_NBR,
                         OTI.OUT_REQ_NBR OUT_REQ_NBR, OTI.OUT_REQ_DT OUT_REQ_DT,
                         OTI.STRG_REQ_NBR STRG_REQ_NBR, OTI.STRG_REQ_DT STRG_REQ_DT
                    FROM DECLARATIONS DCLTN,
                         VSSL_BLS VBS,
                         VSSL_BL_ITEMS VBI,
                         BL_ITEM_ENTRIES BIE,
                         BA_OUT_ITEMS OTI,
                         BA_STRG_REQ_ITEMS SRI
                   WHERE DCLTN.PORT_CD = v_p_curr_port_cd AND
                         TO_CHAR (DCLTN.DCLTN_DT, 'YYYY-MM-MI') BETWEEN TO_CHAR (v_start_dt, 'YYYY-MM-MI') AND TO_CHAR (v_end_dt, 'YYYY-MM-MI') AND
                         (DCLTN.IMPR_NBR = v_impr_nbr OR v_impr_nbr IS NULL) AND
                         DCLTN.PORT_CD = VBS.PORT_CD AND DCLTN.DCLTN_ISN = VBS.DCLTN_ISN AND
                         VBS.PORT_CD = VBI.PORT_CD AND VBS.MFST_TYPE = VBI.MFST_TYPE AND
                         VBS.MFST_NBR = VBI.MFST_NBR AND VBS.MFST_DT = VBI.MFST_DT AND VBS.BL_SEQ = VBI.BL_SEQ AND
                         VBI.PORT_CD = BIE.PORT_CD AND VBI.MFST_TYPE = BIE.MFST_TYPE AND
                         VBI.MFST_NBR = BIE.MFST_NBR AND VBI.MFST_DT = BIE.MFST_DT AND VBI.BL_SEQ = BIE.BL_SEQ AND
                         BIE.PORT_CD = OTI.PORT_CD AND BIE.EXIT_REQ_NBR = OTI.OUT_REQ_NBR AND
                         BIE.EXIT_REQ_DT = OTI.OUT_REQ_DT AND BIE.OUT_ITEM_SEQ = OTI.OUT_ITEM_SEQ AND
                         OTI.PORT_CD = SRI.PORT_CD AND OTI.STRG_REQ_NBR = SRI.STRG_REQ_NBR AND
                         OTI.STRG_REQ_DT = SRI.STRG_REQ_DT AND OTI.STRD_ITEM_SEQ = SRI.STRD_ITEM_SEQ
                   ORDER BY DCLTN.DCLTN_TYPE_CD, DCLTN_DCLTN_NBR, DCLTN_DCLTN_DT)
        LOOP
            -- Q_2 (G_ITEM) of the declaration: link PORT_CD / DCLTN_ISN + tariff item / chapter filter of the RDF
            v_items := NULL;
            v_item_count := 0;
            FOR i IN (SELECT DCLTN_ITEMS.CTRY_CD, DCLTN_ITEMS.FINAL_TARIFF_CD, DCLTN_ITEMS.ITEM_DESC,
                             DCLTN_ITEMS.INV_MSR_UNIT, DCLTN_ITEMS.INV_QTY, DCLTN_ITEMS.INV_COST, DCLTN_ITEMS.GROSS_WT
                        FROM DCLTN_ITEMS
                       WHERE DCLTN_ITEMS.PORT_CD = q.PORT_CD2 AND DCLTN_ITEMS.DCLTN_ISN = q.DCLTN_ISN2 AND
                             (DCLTN_ITEMS.FINAL_TARIFF_CD LIKE v_final_tariff_cd || '%' OR v_final_tariff_cd IS NULL) AND
                             DCLTN_ITEMS.FINAL_TARIFF_CD IN (SELECT HRMNZD_CODE FROM HARMONIZED_TARIFF
                                                              WHERE HARMONIZED_TARIFF.CHPT_CODE = NVL (v_chpt_code, HARMONIZED_TARIFF.CHPT_CODE))
                       ORDER BY DCLTN_ITEMS.FINAL_TARIFF_CD)
            LOOP
                v_item_count := v_item_count + 1;
                v_items := v_items || '<tr>' || HTML_CELL (i.FINAL_TARIFF_CD) || HTML_CELL (i.ITEM_DESC, 'text-align:right;')
                           || HTML_CELL (CTRY_NAMEFormula (i.CTRY_CD), 'text-align:right;') || HTML_CELL (i.INV_QTY)
                           || HTML_CELL (i.GROSS_WT) || HTML_CELL (INV_MSR_NAMEFormula (i.INV_MSR_UNIT), 'text-align:right;')
                           || HTML_CELL (i.INV_COST) || '</tr>';
            END LOOP;
            -- R_G_FINAL_TARIFF_CD1FormatTrig: CS_COUNT = 0 -> the record is not printed
            IF v_item_count > 0 THEN
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:1px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('رقم البيان :', q.DCLTN_DCLTN_NBR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ البيان :', TO_CHAR (q.DCLTN_DCLTN_DT, 'MI-MM-YYYY')) || '</td><td colspan="2">'
                                         || LABEL_VALUE ('اسم المستورد :', IMPR_NAMEFormula (q.IMPR_NBR, v_p_curr_port_cd)) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('رقم طلب الإخراج :', q.OUT_REQ_NBR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ طلب الأخراج :', TO_CHAR (q.OUT_REQ_DT, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('رقم طلب التخزين :', q.STRG_REQ_NBR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ طلب التخزين :', TO_CHAR (q.STRG_REQ_DT, 'MI-MM-YYYY')) || '</td></tr><tr><td colspan="2">'
                                         || LABEL_VALUE ('مصدر البضاعة :', GOODS_ORIGNFormula (v_p_curr_port_cd, q.STRG_REQ_NBR, q.STRG_REQ_DT)) || '</td><td colspan="2">'
                                         || LABEL_VALUE ('مالك :', OWNER_NAMEFormula (v_p_curr_port_cd, q.STRG_REQ_NBR, q.STRG_REQ_DT))
                                         || '</td></tr></tbody></table>');
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>""" + '</th><th>'.join(SPSS8312_ITEM_HEADINGS) + r"""</th></tr></thead><tbody>');
                dbms_lob.append (retVal, v_items);
                dbms_lob.append (retVal, '</tbody></table>');
            END IF;
        END LOOP;
""")

# ----------------------------------------------------------------------------- SPSS8313 (report screen SPSS8313)
# Stored items with a remaining balance up to a date: Q_1 (BA_STRG_REQS x BA_STRG_REQ_ITEMS, outer BA_OUT_ITEMS) with
# groups G_STRG_REQ_NBR (stored item row + GOODS_ORIGN / MARKING) > G_DCLTN_ISN1 (out item + IMPR_NAME, CS_1 count).
# P_DETAILS = 0: item table only (M_G_FINAL_TARIFF_CD_GRPFR); else item rows + out items when CS_1 > 0 (GRPFR2 / GRPFR1).
SPSS8313_ITEM_HEADINGS = ('اسم المالك', 'وصف البضاعة', 'الكمية', 'الوزن', 'الكمية المتبقية', 'الوزن المتبقى',
                          'مصدر البضاعة', 'طلب التخزين', 'تاريخ  التخزين', 'رقم الحاوية/ رقم الشاسيه', 'مسلسل')
SPSS8313_OUT_HEADINGS = ('طلب الأخراج', 'تاريخ  الأخراج', 'الكمية المخرجة', 'الوزن المخرج', 'اسم المستفيد')
SPSS8313 = dict(
    name='SPSS8313', folder='SPSS8313', file='SPSS8313.xml', date='2026-12-10',
    query='Q_1 (BA_STRG_REQS, BA_STRG_REQ_ITEMS, BA_OUT_ITEMS) + GOODS_ORIGN / MARKING / IMPR_NAME / V_NAME / CS_1',
    title='مفتحات منطقة الايداع',
    caller='page 8313 through SPSS8313.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS8313/spss8313_body.sql).',
    params=[('START_DT', "من تاريخ هجري 'YYYY-MM-MI' (فاضي = من 01-01-1420 زي الـ RDF)"),
            ('END_DT', "حتى تاريخ هجري 'YYYY-MM-MI'"),
            ('P_DETAILS', "0 = الأصناف بس (الشاشة بتبعت 0)، غير كده = الأصناف + طلبات الإخراج"),
            ('P_OWNER_NAME', 'جزء من اسم المالك (الشاشة بتبعته فاضي - spec D4)'),
            ('P_CURR_PORT_CD', 'جمرك المستخدم (فلتر + اسم الجمرك في رأس التقرير)'),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير')],
    notes=['Q_1 بالـ FROM / WHERE / ORDER BY من الـ RDF بالحرف (OWNER_NAME LIKE بيستبعد المالك الفاضي زي الأصل - spec D4).',
           'GOODS_ORIGN / MARKING / IMPR_NAME بالكود الأصلي (parameters بدل الـ binds)، V_NAME = عنوان الفترة.',
           'الـ break على الطلب + التاريخ + مسلسل الصنف؛ CS_1 = عدد طلبات الإخراج للصنف.'],
    decls=impr.PORT_NAME_TRIGGER_DECL
          + "    FUNCTION GOODS_ORIGNFormula (P_CURR_PORT_CD VARCHAR2, P_STRG_REQ_NBR NUMBER, P_STRG_REQ_DT DATE) RETURN VARCHAR2;\n"
          + "    FUNCTION MARKINGFormula (P_CURR_PORT_CD VARCHAR2, P_STRG_REQ_NBR NUMBER, P_STRG_REQ_DT DATE, P_MARK VARCHAR2) RETURN VARCHAR2;\n"
          + "    FUNCTION IMPR_NAMEFormula (P_CURR_PORT_CD VARCHAR2, P_OUT_REQ_NBR NUMBER, P_OUT_REQ_DT DATE) RETURN VARCHAR2;\n",
    layout=['Layout of SPSS8313.rdf (right to left):',
            '  margin : port name, title P_MODULE_NAME, V_NAME (period), footer رقم التقرير / التاريخ + page',
            '  R_G_FINAL_TARIFF_CD (stored item): ' + ', '.join(SPSS8313_ITEM_HEADINGS),
            '  R_G_FINAL_TARIFF_CD1 (out item, P_DETAILS <> 0): ' + ', '.join(SPSS8313_OUT_HEADINGS)],
    formulas=impr.PORT_NAME_TRIGGER + r"""
    -- GOODS_ORIGNFormula من الـ RDF: جهة ورود البضاعة لطلب التخزين
    FUNCTION GOODS_ORIGNFormula (P_CURR_PORT_CD VARCHAR2, P_STRG_REQ_NBR NUMBER, P_STRG_REQ_DT DATE) RETURN VARCHAR2 IS
    X VARCHAR2 (255);
    BEGIN
     SELECT RV_MEANING INTO X
     FROM CG_REF_CODES
     WHERE RV_DOMAIN = 'BA_GDS_ORIGINS' AND
     RV_LOW_VALUE = (SELECT GOODS_ORIGIN_CD FROM BA_STRG_REQS
      WHERE PORT_CD = P_CURR_PORT_CD AND STRG_REQ_NBR = P_STRG_REQ_NBR AND STRG_REQ_DT = P_STRG_REQ_DT);
     RETURN (X);
    EXCEPTION
     WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
      RETURN NULL;
    END GOODS_ORIGNFormula;

    -- MARKINGFormula من الـ RDF: علامة الحاوية المخزنة، وإلا الـ MARK نفسه
    FUNCTION MARKINGFormula (P_CURR_PORT_CD VARCHAR2, P_STRG_REQ_NBR NUMBER, P_STRG_REQ_DT DATE, P_MARK VARCHAR2) RETURN VARCHAR2 IS
    X VARCHAR2 (200);
    BEGIN
     SELECT CNTNR_MRK INTO X FROM BA_STRG_CNTNRS
     WHERE PORT_CD = P_CURR_PORT_CD AND STRG_REQ_NBR = P_STRG_REQ_NBR AND STRG_REQ_DT = P_STRG_REQ_DT
       AND STRD_CNTNR_SEQ = P_MARK;
     RETURN X;
    EXCEPTION WHEN OTHERS THEN
     RETURN P_MARK;
    END MARKINGFormula;

    -- IMPR_NAMEFormula من الـ RDF: اسم المستفيد (مستورد طلب الإخراج)
    FUNCTION IMPR_NAMEFormula (P_CURR_PORT_CD VARCHAR2, P_OUT_REQ_NBR NUMBER, P_OUT_REQ_DT DATE) RETURN VARCHAR2 IS
    X VARCHAR2 (200);
    BEGIN
     SELECT ARBC_IMPR_NAME INTO X FROM IMPORTERS WHERE IMPR_NBR = (SELECT IMPR_NBR FROM BA_OUT_REQS
      WHERE OUT_REQ_NBR = P_OUT_REQ_NBR AND OUT_REQ_DT = P_OUT_REQ_DT AND PORT_CD = P_CURR_PORT_CD) AND PORT_CD = P_CURR_PORT_CD;
     RETURN X;
    EXCEPTION WHEN OTHERS THEN
     RETURN NULL;
    END IMPR_NAMEFormula;
""",
    vars=r"""        v_start_dt             DATE := TO_DATE (P_PARAMETER1, 'YYYY-MM-MI');
        v_end_dt               DATE := TO_DATE (P_PARAMETER2, 'YYYY-MM-MI');
        v_details              VARCHAR2 (100) := NVL (TRIM (P_PARAMETER3), '0');
        v_owner_name           VARCHAR2 (100) := TRIM (P_PARAMETER4);
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER5);
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER6;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER7;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_title                VARCHAR2 (1000);  -- V_NAME
        v_prev_item            VARCHAR2 (4000);  -- G_STRG_REQ_NBR اللي فات (break)
        v_open_out             BOOLEAN := FALSE; -- جدول طلبات الإخراج مفتوح
        v_open_items           BOOLEAN := FALSE; -- جدول الأصناف مفتوح
""",
    init=r"""
        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        -- V_NAMEFormula
        IF v_start_dt IS NULL THEN
            v_title := ' البوالص المفتحة حتى تاريخ ' || TO_CHAR (v_end_dt, 'MI-MM-YYYY');
        ELSE
            v_title := ' من تاريخ ' || TO_CHAR (v_start_dt, 'MI-MM-YYYY') || ' الى تاريخ ' || TO_CHAR (v_end_dt, 'MI-MM-YYYY');
        END IF;
""",
    header=impr.standard_header(subtitle='v_title'),
    data=r"""
        -- Q_1 من الـ RDF (نفس الـ FROM / WHERE / ORDER BY) + CS_1 (عدد طلبات الإخراج للصنف)
        FOR q IN (SELECT SR.OWNER_NAME, SRI.STRD_ITEM_SEQ, SRI.GDS_DESC GDS_DESC, SRI.STRG_REQ_NBR STRG_REQ_NBR,
                         SRI.STRG_REQ_DT STRG_REQ_DT, SRI.ACTL_QTY ACTL_QTY, SRI.ACTL_WGT ACTL_WGT,
                         SRI.PKGS_QTY_BALC, SRI.PKGS_WGT_BALC,
                         OTI.OUT_REQ_NBR OUT_REQ_NBR, OTI.OUT_REQ_DT OUT_REQ_DT, OTI.OUT_PKGS_QTY, OTI.OUT_PKGS_WGT,
                         NVL (TO_CHAR (STRD_CNTNR_SEQ), DECODE (GDS_TYPE_CD, 1, ITEM_MARK, NULL)) MARK,
                         COUNT (OTI.OUT_REQ_NBR) OVER (PARTITION BY SRI.STRG_REQ_NBR, SRI.STRG_REQ_DT, SRI.STRD_ITEM_SEQ) CS_1
                    FROM BA_STRG_REQS SR,
                         BA_STRG_REQ_ITEMS SRI,
                         BA_OUT_ITEMS OTI
                   WHERE SRI.PORT_CD = v_p_curr_port_cd
                     AND SRI.STRG_REQ_DT BETWEEN NVL (v_start_dt, TO_DATE ('01-01-1420', 'MI-MM-YYYY')) AND v_end_dt AND
                         SR.PORT_CD = SRI.PORT_CD AND
                         SR.STRG_REQ_NBR = SRI.STRG_REQ_NBR AND
                         SR.STRG_REQ_DT = SRI.STRG_REQ_DT AND
                         SRI.PORT_CD = OTI.PORT_CD (+) AND
                         SRI.STRG_REQ_NBR = OTI.STRG_REQ_NBR (+) AND
                         SRI.STRG_REQ_DT = OTI.STRG_REQ_DT (+) AND
                         SRI.STRD_ITEM_SEQ = OTI.STRD_ITEM_SEQ (+) AND
                         SR.OWNER_NAME LIKE '%' || v_owner_name || '%' AND
                         (SRI.PKGS_QTY_BALC > 0 OR SRI.PKGS_WGT_BALC > 0)
                   ORDER BY SRI.STRG_REQ_DT, SRI.STRG_REQ_NBR, SRI.STRD_ITEM_SEQ, OTI.OUT_REQ_DT, OTI.OUT_REQ_NBR)
        LOOP
            -- R_G_FINAL_TARIFF_CD: break on the stored item
            IF v_prev_item IS NULL OR v_prev_item <> TO_CHAR (q.STRG_REQ_DT, 'YYYYMMDD') || '|' || q.STRG_REQ_NBR || '|' || q.STRD_ITEM_SEQ THEN
                IF v_open_out THEN
                    dbms_lob.append (retVal, '</tbody></table></td></tr>');
                    v_open_out := FALSE;
                END IF;
                IF NOT v_open_items THEN
                    dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>""" + '</th><th>'.join(SPSS8313_ITEM_HEADINGS) + r"""</th></tr></thead><tbody>');
                    v_open_items := TRUE;
                END IF;
                v_prev_item := TO_CHAR (q.STRG_REQ_DT, 'YYYYMMDD') || '|' || q.STRG_REQ_NBR || '|' || q.STRD_ITEM_SEQ;
                dbms_lob.append (retVal, '<tr' || CASE WHEN v_details <> '0' THEN ' style="font-weight:bold;"' END || '>'
                                         || HTML_CELL (q.OWNER_NAME, 'text-align:right;') || HTML_CELL (q.GDS_DESC, 'text-align:right;')
                                         || HTML_CELL (q.ACTL_QTY) || HTML_CELL (q.ACTL_WGT)
                                         || HTML_CELL (q.PKGS_QTY_BALC) || HTML_CELL (q.PKGS_WGT_BALC)
                                         || HTML_CELL (GOODS_ORIGNFormula (v_p_curr_port_cd, q.STRG_REQ_NBR, q.STRG_REQ_DT), 'text-align:right;')
                                         || HTML_CELL (q.STRG_REQ_NBR) || HTML_CELL (TO_CHAR (q.STRG_REQ_DT, 'MI-MM-YYYY'))
                                         || HTML_CELL (MARKINGFormula (v_p_curr_port_cd, q.STRG_REQ_NBR, q.STRG_REQ_DT, q.MARK))
                                         || HTML_CELL (q.STRD_ITEM_SEQ) || '</tr>');
                -- M_G_FINAL_TARIFF_CD_GRPFR1: out items only with P_DETAILS <> 0 and CS_1 <> 0
                IF v_details <> '0' AND q.CS_1 > 0 THEN
                    dbms_lob.append (retVal, '<tr><td colspan="11" style="padding:2px 18px;"><table class="data" dir="rtl" style="background:#f6f7fb;"><thead><tr><th>""" + '</th><th>'.join(SPSS8313_OUT_HEADINGS) + r"""</th></tr></thead><tbody>');
                    v_open_out := TRUE;
                END IF;
            END IF;
            -- R_G_FINAL_TARIFF_CD1: one out item
            IF v_open_out AND q.OUT_REQ_NBR IS NOT NULL THEN
                dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.OUT_REQ_NBR) || HTML_CELL (TO_CHAR (q.OUT_REQ_DT, 'MI-MM-YYYY'))
                                         || HTML_CELL (q.OUT_PKGS_QTY) || HTML_CELL (q.OUT_PKGS_WGT)
                                         || HTML_CELL (IMPR_NAMEFormula (v_p_curr_port_cd, q.OUT_REQ_NBR, q.OUT_REQ_DT), 'text-align:right;')
                                         || '</tr>');
            END IF;
        END LOOP;
        IF v_open_out THEN
            dbms_lob.append (retVal, '</tbody></table></td></tr>');
        END IF;
        IF v_open_items THEN
            dbms_lob.append (retVal, '</tbody></table>');
        END IF;
""")


# ----------------------------------------------------------------------------- SPSS6610 (exit permit of empty containers)
# Called by SPSS6510 function CD_PRINT (FUN_MODULE 8682) through SPSS6510.CALL_FUNCTION. Q_1 (EXIT_CNTNR_PERMITS joined
# to EXIT_CNTNR_DETAILS) with groups G_PORT_CD (permit, label / value frame) > G_CNTNR_MRK (container marks).
SPSS6610 = dict(
    name='SPSS6610', folder='SPSS6510', file='SPSS6610.xml', date='2026-12-10',
    query='Q_1 (EXIT_CNTNR_PERMITS, EXIT_CNTNR_DETAILS) + SHIP_NAME / DPTR_DT (VSSL_MFSTS) / CF_STATUS_CD (CG_REF_CODES)',
    title='تصريح خروج حاويات فارغة',
    caller='page 6510 (SPSS6510) function CD_PRINT through SPSS6510.CALL_FUNCTION (ardpdf link; plsql/SPSS6510/spss6510_body.sql).',
    params=[('P_PORT_CD', 'جمرك التصريح'),
            ('P_PERMIT_NBR', 'رقم التصريح'),
            ('P_PERMIT_DT', "تاريخ التصريح 'YYYY-MM-MI' (الـ RDF: TO_DATE(:P_PERMIT_DT, 'MI-MM-YYYY'))"),
            ('P_CURR_PORT_CD', 'جمرك المستخدم (اسم الجمرك في رأس التقرير)'),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير')],
    notes=['الكويري Q_1 زي الـ RDF بالحرف (inner join: تصريح من غير حاويات مش بيطبع خالص).',
           'SHIP_NAMEFormula في الـ RDF بيقارن MFST_DT بـ to_char(:MFST_DT,\'yyyy-mm-mi\') (تحويل ضمني)، هنا مقارنة تاريخ '
           'مباشرة زي DPTR_DTFormula؛ والاتنين بيشترطوا MFST_TYPE = 2 زي الأصل.',
           'نوع المانفيست: DECODE(MFST_TYPE, 2, \'مانفيست صادر بضائع\', MFST_TYPE) زي الـ RDF.'],
    decls=impr.PORT_NAME_TRIGGER_DECL
          + "    FUNCTION SHIP_NAMEFormula (P_PORT_CD NUMBER, P_MFST_NBR NUMBER, P_MFST_DT DATE) RETURN VARCHAR2;\n"
          + "    FUNCTION DPTR_DTFormula (P_PORT_CD NUMBER, P_MFST_NBR NUMBER, P_MFST_DT DATE) RETURN DATE;\n"
          + "    FUNCTION CF_STATUS_CDFormula (P_STA_CD NUMBER) RETURN VARCHAR2;\n",
    layout=['Layout of SPSS6610.rdf (Portrait, right to left):',
            '  R_G_PORT_CD (permit): رقم التصريح / تاريخ التصريح / وكيل الشحن / الحالة / نوع المنافيست / رقم المنافيست /',
            '           تاريخ المنافيست / اسم الباخرة / تاريخ المغادرة / عدد الحاويات',
            '  R_1 (G_CNTNR_MRK): الحاويات :- then one container mark per line'],
    formulas=impr.PORT_NAME_TRIGGER + r"""
    -- SHIP_NAMEFormula من الـ RDF
    FUNCTION SHIP_NAMEFormula (P_PORT_CD NUMBER, P_MFST_NBR NUMBER, P_MFST_DT DATE) RETURN VARCHAR2 IS
    X VARCHAR2(200);
    BEGIN
      SELECT VSSL_ARBC_NAME INTO X FROM VSSL_MFSTS
       WHERE PORT_CD = P_PORT_CD AND MFST_NBR = P_MFST_NBR AND MFST_TYPE = 2 AND MFST_DT = P_MFST_DT;
      RETURN X;
    EXCEPTION WHEN NO_DATA_FOUND THEN RETURN NULL;
    END SHIP_NAMEFormula;

    -- DPTR_DTFormula من الـ RDF
    FUNCTION DPTR_DTFormula (P_PORT_CD NUMBER, P_MFST_NBR NUMBER, P_MFST_DT DATE) RETURN DATE IS
    X DATE;
    BEGIN
      SELECT DPTR_DT INTO X FROM VSSL_MFSTS
       WHERE PORT_CD = P_PORT_CD AND MFST_NBR = P_MFST_NBR AND MFST_TYPE = 2 AND MFST_DT = P_MFST_DT;
      RETURN X;
    EXCEPTION WHEN NO_DATA_FOUND THEN RETURN NULL;
    END DPTR_DTFormula;

    -- CF_STATUS_CDFormula من الـ RDF
    FUNCTION CF_STATUS_CDFormula (P_STA_CD NUMBER) RETURN VARCHAR2 IS
    MY_STATUS VARCHAR2(50);
    BEGIN
      SELECT RV_MEANING INTO MY_STATUS FROM CG_REF_CODES
       WHERE RV_DOMAIN = 'EXIT_CNTNR_PERMIT_STATUS' AND RV_LOW_VALUE = P_STA_CD;
      RETURN MY_STATUS;
    EXCEPTION WHEN OTHERS THEN RETURN TO_CHAR (P_STA_CD);
    END CF_STATUS_CDFormula;
""",
    vars=r"""        v_p_port_cd            VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_p_permit_nbr         VARCHAR2 (100) := TRIM (P_PARAMETER2);
        v_p_permit_dt          DATE := TO_DATE (P_PARAMETER3, 'YYYY-MM-MI');
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER4);
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER5;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER6;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_first                BOOLEAN := TRUE;  -- G_PORT_CD printed once
""",
    init=r"""
        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
""",
    size='A4 portrait',
    css=PERMIT_CSS,
    header=impr.standard_header(),
    data=r"""
        FOR q IN (SELECT ALL EXIT_CNTNR_PERMITS.PORT_CD, EXIT_CNTNR_PERMITS.PERMIT_NBR, EXIT_CNTNR_PERMITS.PERMIT_DT,
                         EXIT_CNTNR_PERMITS.SHPG_AGNT_NBR, EXIT_CNTNR_PERMITS.STA_CD,
                         DECODE (EXIT_CNTNR_PERMITS.MFST_TYPE, 2, 'مانفيست صادر بضائع', EXIT_CNTNR_PERMITS.MFST_TYPE) MFST_TYPE,
                         EXIT_CNTNR_PERMITS.MFST_NBR, EXIT_CNTNR_PERMITS.MFST_DT,
                         EXIT_CNTNR_PERMITS.CNTNR_COUNTS, CNTNR_MRK, CNTNR_TYPE_CD
                    FROM EXIT_CNTNR_PERMITS, EXIT_CNTNR_DETAILS
                   WHERE EXIT_CNTNR_PERMITS.PORT_CD = EXIT_CNTNR_DETAILS.PORT_CD
                     AND EXIT_CNTNR_PERMITS.PERMIT_NBR = EXIT_CNTNR_DETAILS.PERMIT_NBR
                     AND EXIT_CNTNR_PERMITS.PERMIT_DT = EXIT_CNTNR_DETAILS.PERMIT_DT
                     AND EXIT_CNTNR_PERMITS.PORT_CD = v_p_port_cd
                     AND EXIT_CNTNR_PERMITS.PERMIT_NBR = v_p_permit_nbr
                     AND EXIT_CNTNR_PERMITS.PERMIT_DT = v_p_permit_dt)
        LOOP
            IF v_first THEN
                v_first := FALSE;
                dbms_lob.append (retVal, '<table class="permit" dir="rtl"><tbody>');
                dbms_lob.append (retVal, """ + row('رقم التصريح :', 'q.PERMIT_NBR', 'تاريخ التصريح :', "TO_CHAR (q.PERMIT_DT, 'MI-MM-YYYY')") + r""");
                dbms_lob.append (retVal, """ + row('وكيل الشحن :', 'q.SHPG_AGNT_NBR', 'الحالة :', 'CF_STATUS_CDFormula (q.STA_CD)') + r""");
                dbms_lob.append (retVal, """ + row('نوع المنافيست :', 'q.MFST_TYPE', 'رقم المنافيست :', 'q.MFST_NBR') + r""");
                dbms_lob.append (retVal, """ + row('تاريخ المنافيست :', "TO_CHAR (q.MFST_DT, 'MI-MM-YYYY')", 'اسم الباخرة :', 'SHIP_NAMEFormula (q.PORT_CD, q.MFST_NBR, q.MFST_DT)') + r""");
                dbms_lob.append (retVal, """ + row('تاريخ المغادرة :', "TO_CHAR (DPTR_DTFormula (q.PORT_CD, q.MFST_NBR, q.MFST_DT), 'MI-MM-YYYY')", 'عدد الحاويات :', 'q.CNTNR_COUNTS') + r""");
                dbms_lob.append (retVal, '</tbody></table><table class="data" dir="rtl"><thead><tr><th>الحاويات :-</th></tr></thead><tbody>');
            END IF;
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.CNTNR_MRK) || '</tr>');
        END LOOP;
        IF NOT v_first THEN
            dbms_lob.append (retVal, '</tbody></table>');
        END IF;
""")


# ----------------------------------------------------------------------------- spss8411 (report screen SPSS8411)
# Manifest -> BL -> items of an owner / shipping agent by BL status (RDF groups CG$G_MAS_G / G_BL_SEQ2 / CG$G_DET_G).
SPSS8411_ITEM_HEADINGS = ('مسلسل', 'وصف الصنف', 'م.الحاوية', 'علامة الحاوية', 'نوع الحاوية', 'نوع الطرد', 'الكمية',
                          'الوزن', 'موقع التخزين', 'العلامة /الشاسيه')
SPSS8411 = dict(
    name='SPSS8411', folder='SPSS8411', file='SPSS8411.xml', date='2026-12-10',
    query='CG$Q_VSSL_BL_ITEMS (VSSL_BL_ITEMS, VSSL_BLS, VSSL_MFSTS, SHIPS, SHPG_AGNTS, BL_OWNERS (+), FORIEGN_PORTS, '
          'COUNTRIES, PKG_TYPES, VSSL_CNTNRS (+), CNTNR_TYPES (+), CG_REF_CODES (+) x2)',
    title='تقرير بوالص تخص وكيل الشحن / مالك على رحلة',
    caller='page 8411 through SPSS8411.PRINT_SPSS8411_ARD (ardpdf link; plsql/SPSS8411/spss8411_body.sql).',
    params=[('P_CURR_PORT_CD', 'الجمرك (NVL(P_PORT_CD, P_CURR_PORT_CD) في الشاشة)'),
            ('P_STA_CD', 'البوالص المطلوبة: 1 مفتحات / 2 متروكات / 3 الاتنين'),
            ('P_OWNER_NAME', 'اسم المالك (LIKE زي ما اتكتب، من غير % زيادة)'),
            ('P_SHPG_AGNT_NBR', 'رقم وكيل الشحن (الوكيل الملاحي للمانفيست)'),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير')],
    notes=['الفلتر زي الـ RDF بالحرف، ومعاه الشرط الثابت VB.MFST_TYPE = 1 AND VB.BL_STA_CD IN (0,1): اختيار «متروكات» '
           '(2) مش بيرجع حاجة و«الاتنين» (3) = «مفتحات» (spec D2، محتاج قرار).',
           'OWNER_NAME LIKE من غير % (مطابقة كاملة إلا لو المستخدم كتب %) - زي الـ RDF (spec D3).',
           'وكيل الشحن = L_SHAG (الوكيل الملاحي للمانفيست VM.SHPG_AGNT_NBR) زي الـ RDF، مش VB.SHPG_AGNT_NBR.',
           'الترتيب: الـ RDF ORDER BY ITEM_SEQ بس والمجموعات بتتكسر على المانفيست والبوليصة؛ هنا المانفيست ثم BL_SEQ '
           'ثم ITEM_SEQ (spec D6).',
           'BeforeReport (ALTER SESSION NLS_DATE_FORMAT) مش لازم: التواريخ بتتكتب بـ TO_CHAR صريح.'],
    decls=impr.PORT_NAME_TRIGGER_DECL,
    layout=['Layout of SPSS8411.rdf (main section, right to left):',
            '  margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name (V_PORT_NAME_SEC1), التاريخ /',
            '           المرفقات / الرقم, title P_MODULE_NAME, footer رقم التقرير / تاريخه هـ / م + page',
            '  CG$G_MAS_G (per manifest): رقم المانفيست, لسنة, تاريخ المانفيست, الباخرة, رقم الرحلة, الوكيل الملاحي,',
            '           تاريخ الوصول للميناء, تاريخ انتهاء التفريغ',
            '  G_BL_SEQ2 (per BL): مسلسل البوليصة, رقم البوليصة, اسم مالك البوليصة, العنوان, عدد الأصناف, الوزن الأجمالي,',
            '           تصنيف الشحنة, بلد الشحن, الميناء',
            '  CG$G_DET_G: ' + ', '.join(SPSS8411_ITEM_HEADINGS)],
    formulas=impr.PORT_NAME_TRIGGER,
    vars=r"""        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_p_sta_cd             VARCHAR2 (100) := TRIM (P_PARAMETER2);
        v_p_owner_name         VARCHAR2 (4000) := P_PARAMETER3;
        v_p_shpg_agnt_nbr      VARCHAR2 (100) := TRIM (P_PARAMETER4);
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER5;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER6;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_prev_mfst            VARCHAR2 (4000);  -- CG$G_MAS_G اللي فات (break)
        v_prev_bl              VARCHAR2 (4000);  -- G_BL_SEQ2 اللي فات (break)
""",
    init="\n        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);\n",
    header=impr.standard_header(),
    data=r"""
        -- CG$Q_VSSL_BL_ITEMS من الـ RDF (أعمدة الـ layout)، نفس الـ FROM / WHERE
        FOR q IN (SELECT VB.MFST_NBR MFST_NBR2,
                         VM.MFST_YEAR VM_MFST_YEAR,
                         VB.MFST_DT MFST_DT2,
                         VB.PORT_CD PORT_CD2,
                         VB.MFST_TYPE MFST_TYPE2,
                         ' '||L_SHP.VSSL_ARBC_NAME L_SHP_VSSL_ARBC_NAME,
                         VM.VYG_NBR VYG_NBR,
                         ' '||L_SHAG.AGNT_ARBC_NAME L_SHAG_AGNT_ARBC_NAME,
                         VM.ARRVL_DT ARRVL_DT,
                         VM.UNLD_DT VM_UNLD_DT,
                         VB.BL_SEQ BL_SEQ2,
                         VB.BL_NBR BL_NBR,
                         ' '||BO.OWNER_NAME OWNER_NAME,
                         ' '||BO.OWNER_ADRS OWNER_ADRS,
                         VB.BL_TOT_ITEMS BL_TOT_ITEMS,
                         VB.BL_TOT_KG_WGT BL_TOT_KG_WGT,
                         ' '||CG.RV_MEANING SHPMT_TYPE_CDM,
                         ' '||L_CTRY.CRTY_ARBC_NAME L_CTRY_CRTY_ARBC_NAME,
                         ' '||L_FP.PORT_ENG_NAME L_FP_PORT_ENG_NAME,
                         VBI.ITEM_SEQ ITEM_SEQ,
                         ' '||VBI.ITEM_GDS_DESC ITEM_GDS_DESC,
                         VC.CNTNR_SEQ CNTNR_SEQ,
                         VC.CNTNR_MRK CNTNR_MRK,
                         L_CNTT.CNTNR_TYPE L_CNTT_CNTNR_TYPE,
                         ' '||L_PT.PKG_TYPE_DESC L_PT_PKG_TYPE_DESC,
                         VBI.ACTL_QTY ACTL_QTY,
                         VBI.ACTL_WGT ACTL_WGT,
                         ' '||CG1.RV_MEANING STRG_LOC_CDM,
                         VBI.ITEM_MARK ITEM_MARK
                    FROM CG_REF_CODES CG1,
                         CG_REF_CODES CG,
                         SHPG_AGNTS L_SHAG,
                         SHIPS L_SHP,
                         VSSL_MFSTS VM,
                         BL_OWNERS BO,
                         COUNTRIES L_CTRY,
                         FORIEGN_PORTS L_FP,
                         VSSL_BLS VB,
                         PKG_TYPES L_PT,
                         CNTNR_TYPES L_CNTT,
                         VSSL_CNTNRS VC,
                         VSSL_BL_ITEMS VBI
                   WHERE (VBI.PORT_CD = v_p_curr_port_cd OR v_p_curr_port_cd IS NULL) AND
                         (L_SHAG.SHPG_AGNT_NBR = v_p_shpg_agnt_nbr OR v_p_shpg_agnt_nbr IS NULL) AND
                         (BO.OWNER_NAME LIKE v_p_owner_name OR v_p_owner_name IS NULL) AND
                         (   (v_p_sta_cd = '1' AND VB.BL_STA_CD IN (0, 1))
                          OR (v_p_sta_cd = '2' AND VB.BL_STA_CD = 2)
                          OR (v_p_sta_cd = '3' AND VB.BL_STA_CD IN (0, 1, 2))) AND
                         VBI.PORT_CD = VC.PORT_CD (+) AND
                         VBI.MFST_TYPE = VC.MFST_TYPE (+) AND
                         VBI.MFST_NBR = VC.MFST_NBR (+) AND
                         VBI.MFST_DT = VC.MFST_DT (+) AND
                         VBI.CNTNR_SEQ = VC.CNTNR_SEQ (+) AND
                         VC.CNTNR_TYPE_CD = L_CNTT.CNTNR_TYPE_CD (+) AND
                         VBI.PKG_TYPE_CD = L_PT.PKG_TYPE_CD AND
                         VB.MFST_TYPE = 1 AND VB.BL_STA_CD IN (0, 1) AND
                         VBI.PORT_CD = VB.PORT_CD AND
                         VBI.MFST_TYPE = VB.MFST_TYPE AND
                         VBI.MFST_NBR = VB.MFST_NBR AND
                         VBI.MFST_DT = VB.MFST_DT AND
                         VBI.BL_SEQ = VB.BL_SEQ AND
                         VB.FRGN_PORT_CD = L_FP.PORT_CD AND
                         VB.CTRY_CD = L_FP.CTRY_CD AND
                         VB.FRGN_PORT_TYPE_CD = L_FP.PORT_TYPE_CD AND
                         L_FP.CTRY_CD = L_CTRY.CTRY_CD AND
                         VB.PORT_CD = BO.PORT_CD (+) AND
                         VB.MFST_TYPE = BO.MFST_TYPE (+) AND
                         VB.MFST_NBR = BO.MFST_NBR (+) AND
                         VB.MFST_DT = BO.MFST_DT (+) AND
                         VB.OWNER_NBR = BO.OWNER_NBR (+) AND
                         VB.PORT_CD = VM.PORT_CD AND
                         VB.MFST_TYPE = VM.MFST_TYPE AND
                         VB.MFST_NBR = VM.MFST_NBR AND
                         VB.MFST_DT = VM.MFST_DT AND
                         VM.PORT_CD = L_SHP.PORT_CD AND
                         VM.SHIP_CD = L_SHP.SHIP_CD AND
                         VM.SHPG_AGNT_NBR = L_SHAG.SHPG_AGNT_NBR AND
                         CG.RV_DOMAIN (+) = 'SHPMT_TYPE' AND CG.RV_LOW_VALUE (+) = VB.SHPMT_TYPE_CD AND
                         CG1.RV_DOMAIN (+) = 'STRG_LOC' AND CG1.RV_LOW_VALUE (+) = VBI.STRG_LOC_CD
                   ORDER BY VB.PORT_CD, VB.MFST_DT, VB.MFST_NBR, VB.BL_SEQ, VBI.ITEM_SEQ)
        LOOP
            -- CG$G_MAS_G: break on the manifest
            IF v_prev_mfst IS NULL OR v_prev_mfst <> q.PORT_CD2 || '|' || q.MFST_TYPE2 || '|' || q.MFST_NBR2 || '|'
                                                     || TO_CHAR (q.MFST_DT2, 'YYYYMMDDHH24MISS') THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_mfst := q.PORT_CD2 || '|' || q.MFST_TYPE2 || '|' || q.MFST_NBR2 || '|'
                               || TO_CHAR (q.MFST_DT2, 'YYYYMMDDHH24MISS');
                v_prev_bl := NULL;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:1px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('رقم المانفيست :', q.MFST_NBR2) || '</td><td>'
                                         || LABEL_VALUE ('لسنة :', q.VM_MFST_YEAR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ المانفيست :', TO_CHAR (q.MFST_DT2, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('الباخرة :', q.L_SHP_VSSL_ARBC_NAME) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('رقـــم الـرحـلـة :', q.VYG_NBR) || '</td><td>'
                                         || LABEL_VALUE ('الوكيل الملاحي :', q.L_SHAG_AGNT_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ الوصول للميناء :', TO_CHAR (q.ARRVL_DT, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ انتهاء التفريغ :', TO_CHAR (q.VM_UNLD_DT, 'MI-MM-YYYY'))
                                         || '</td></tr></tbody></table>');
            END IF;
            -- G_BL_SEQ2: break on the BL
            IF v_prev_bl IS NULL OR v_prev_bl <> TO_CHAR (q.BL_SEQ2) THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_bl := TO_CHAR (q.BL_SEQ2);
                dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                         || LABEL_VALUE ('مسلسل البوليصة :', q.BL_SEQ2) || '</td><td>'
                                         || LABEL_VALUE ('رقم البوليصة :', q.BL_NBR) || '</td><td>'
                                         || LABEL_VALUE ('اسم مالك البوليصة :', q.OWNER_NAME) || '</td></tr><tr><td colspan="3">'
                                         || LABEL_VALUE ('الـعـنــوان :', q.OWNER_ADRS) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('عـــدد الأصـنـــاف :', q.BL_TOT_ITEMS) || '</td><td>'
                                         || LABEL_VALUE ('الوزن الأجمالي :', q.BL_TOT_KG_WGT) || '</td><td>'
                                         || LABEL_VALUE ('تـصـنـيـف الـشـحنـة :', q.SHPMT_TYPE_CDM) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('بلد الشحن :', q.L_CTRY_CRTY_ARBC_NAME) || '</td><td colspan="2">'
                                         || LABEL_VALUE ('الميناء :', q.L_FP_PORT_ENG_NAME) || '</td></tr></tbody></table>');
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>""" + '</th><th>'.join(SPSS8411_ITEM_HEADINGS) + r"""</th></tr></thead><tbody>');
            END IF;
            -- CG$G_DET_G: one item
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.ITEM_SEQ) || HTML_CELL (q.ITEM_GDS_DESC, 'text-align:right;')
                                     || HTML_CELL (q.CNTNR_SEQ) || HTML_CELL (q.CNTNR_MRK) || HTML_CELL (q.L_CNTT_CNTNR_TYPE)
                                     || HTML_CELL (q.L_PT_PKG_TYPE_DESC, 'text-align:right;') || HTML_CELL (q.ACTL_QTY)
                                     || HTML_CELL (q.ACTL_WGT) || HTML_CELL (q.STRG_LOC_CDM, 'text-align:right;')
                                     || HTML_CELL (q.ITEM_MARK) || '</tr>');
        END LOOP;
        IF v_prev_bl IS NOT NULL THEN
            dbms_lob.append (retVal, '</tbody></table>');
        END IF;
""")

# ----------------------------------------------------------------------------- spss8412 (report screen SPSS8412)
# Manifest -> BL -> items of BLs unloaded more than N days ago (RDF groups CG$G_MAS_G / G_OWNER_NBR / CG$G_DET_G) with the
# delivery order / declaration of each item (formula CF_CG$G_DET_G, placeholders DO_NBR .. DCLTN_DT).
SPSS8412_ITEM_HEADINGS = ('م', 'وصف الصنف', 'م.الحاوية', 'علامة الحاوية', 'نوع الحاوية', 'اذن التسليم', 'تاريخ الأذن',
                          'رقم البيان', 'رخصة المخلص', 'حالة البيان', 'تاريخ البيان', 'موقع التخزين', 'العلامة /الشاسيه')
SPSS8412 = dict(
    name='SPSS8412', folder='SPSS8412', file='SPSS8412.xml', date='2026-12-10',
    query='CG$Q_DLVRD_ITEMS (VSSL_BL_ITEMS, VSSL_BLS, VSSL_MFSTS, SHIPS, SHPG_AGNTS, BL_OWNERS (+), FORIEGN_PORTS, '
          'COUNTRIES, VSSL_CNTNRS (+), CNTNR_TYPES (+), CG_REF_CODES x3) + CF_CG$G_DET_G (SEA_DLVY_ITEMS, '
          'SEA_DLVY_ORDERS, DECLARATIONS, DCLTN_STATUS)',
    title='تقرير البوالص التي مر على تفريغها أكثر من عدد أيام',
    caller='page 8412 through SPSS8412.PRINT_SPSS8412_ARD (ardpdf link; plsql/SPSS8412/spss8412_body.sql).',
    params=[('P_CURR_PORT_CD', 'الجمرك (NVL(P_PORT_CD, P_CURR_PORT_CD) في الشاشة)'),
            ('P_STA_CD', 'البوالص المطلوبة 1..6 (بدل الـ lexicals P_STA_CD1 / P_ADD_WHERE)'),
            ('P_COUNT_NUM', 'عدد الأيام (للعنوان الفرعي V_TIT)'),
            ('P_MFST_NBR', 'رقم المانفيست (اختياري)'),
            ('P_MFST_DT', 'تاريخ المانفيست هجري YYYY-MM-MI (اختياري)'),
            ('P_UNLD_DT', 'تاريخ اليوم الهجري ناقص عدد الأيام YYYY-MM-MI'),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير')],
    notes=['الـ lexical &P_STA_CD1 و &P_ADD_WHERE اتحولوا لفروع P_STA_CD بـ binds (من غير SQL ديناميكي)، نفس الشروط اللي '
           'كانت الشاشة بتبعتها.',
           'فلتر التاريخ والموقع زي الـ RDF بالحرف: TO_CHAR(BL_UNLD_DT) <= TO_CHAR(P_UNLD_DT) و STRG_LOC_CD NOT IN (3,4,5)؛ '
           'العدّ في الشاشة اتوحّد عليه (spec D2 / D3، قرار 2026-12-10).',
           'CF_CG$G_DET_G (إذن التسليم / البيان لكل صنف لما BL_STA_CD = 4) اتنفذ جوه اللوب بنفس الـ SELECT والـ '
           'EXCEPTION WHEN OTHERS (صنف ليه أكتر من إذن = خانات فاضية زي الـ RDF).',
           'الترتيب: الـ RDF من غير ORDER BY؛ هنا المانفيست ثم BL_SEQ ثم ITEM_SEQ (spec D6).',
           'BeforeReport (ALTER SESSION NLS_DATE_FORMAT) مش لازم: التواريخ بتتكتب بـ TO_CHAR صريح.'],
    decls=impr.PORT_NAME_TRIGGER_DECL,
    layout=['Layout of SPSS8412.rdf (main section landscape, right to left):',
            '  margin : port name, title P_MODULE_NAME, subtitle V_TIT (التي مر على تفريغها أكثر من N يوم),',
            '           footer رقم التقرير / تاريخه هـ / م + page',
            '  CG$G_MAS_G (per manifest): رقم المانفيست, لسنة, تاريخ المانفيست, الباخرة, رقم الرحلة, الوكيل الملاحي,',
            '           تاريخ الوصول, تاريخ التفريغ',
            '  G_OWNER_NBR (per BL): مسلسل بوليصة, الرقم الأصلي, المالك, عدد الأصناف, عدد الحاويات, وزن البوليصة,',
            '           تصنيف الشحنة, بلد الشحن, ميناء الشحن, مرحلة البوليصة',
            '  CG$G_DET_G: ' + ', '.join(SPSS8412_ITEM_HEADINGS)],
    formulas=impr.PORT_NAME_TRIGGER,
    vars=r"""        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_p_sta_cd             VARCHAR2 (100) := NVL (TRIM (P_PARAMETER2), '1');
        v_p_count_num          VARCHAR2 (100) := TRIM (P_PARAMETER3);
        v_p_mfst_nbr           VARCHAR2 (100) := TRIM (P_PARAMETER4);
        v_p_mfst_dt            DATE := TO_DATE (TRIM (P_PARAMETER5), 'YYYY-MM-MI');
        v_p_unld_dt            DATE := TO_DATE (TRIM (P_PARAMETER6), 'YYYY-MM-MI');
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER7;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER8;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_prev_mfst            VARCHAR2 (4000);  -- CG$G_MAS_G اللي فات (break)
        v_prev_bl              VARCHAR2 (4000);  -- G_OWNER_NBR اللي فات (break)
        v_do_nbr               VARCHAR2 (100);   -- placeholders of CF_CG$G_DET_G
        v_do_iss_dt            DATE;
        v_dcltn_isn            VARCHAR2 (100);
        v_lic_nbr              VARCHAR2 (100);
        v_dcltn_status         VARCHAR2 (4000);
        v_dcltn_dt             DATE;
""",
    init="\n        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);\n",
    header=impr.standard_header(subtitle="' التي مر على تفريغها أكثر من ' || v_p_count_num || '  يوم '"),
    data=r"""
        -- CG$Q_DLVRD_ITEMS من الـ RDF، نفس الـ FROM / WHERE؛ &P_STA_CD1 / &P_ADD_WHERE = فروع v_p_sta_cd
        FOR q IN (SELECT VB.MFST_NBR MFST_NBR22,
                         VM.MFST_YEAR VM_MFST_YEAR,
                         VB.MFST_DT MFST_DT22,
                         VB.PORT_CD PORT_CD22,
                         ' '||L_SHP.VSSL_ARBC_NAME L_SHP_VSSL_ARBC_NAME,
                         ' '||L_SHAG.AGNT_ARBC_NAME L_SHAG_AGNT_ARBC_NAME,
                         VM.VYG_NBR VYG_NBR,
                         VM.ARRVL_DT ARRVL_DT,
                         VM.UNLD_DT VM_UNLD_DT,
                         VB.BL_SEQ BL_SEQ22,
                         VB.BL_NBR BL_NBR,
                         ' '||BO.OWNER_NAME OWNER_NAME,
                         VB.BL_TOT_ITEMS BL_TOT_ITEMS,
                         VB.BL_CNTNRS_QTY BL_CNTNRS_QTY,
                         VB.BL_TOT_KG_WGT BL_TOT_KG_WGT,
                         ' '||CG1.RV_MEANING SHPMT_TYPE_CDM,
                         ' '||L_CTRY.CRTY_ARBC_NAME L_CTRY_CRTY_ARBC_NAME,
                         ' '||L_FP.PORT_ENG_NAME L_FP_PORT_ENG_NAME,
                         ' '||CG12.RV_MEANING BL_STG_CDM,
                         VBI.ITEM_SEQ ITEM_SEQ2,
                         ' '||VBI.ITEM_GDS_DESC ITEM_GDS_DESC,
                         VBI.CNTNR_SEQ CNTNR_SEQ2,
                         VC.CNTNR_MRK CNTNR_MRK,
                         L_CNTT.CNTNR_TYPE L_CNTT_CNTNR_TYPE,
                         ' '||CG.RV_MEANING STRG_LOC_CDM,
                         VBI.ITEM_MARK ITEM_MARK,
                         VB.BL_STA_CD BL_STA_CD
                    FROM CG_REF_CODES CG12,
                         CG_REF_CODES CG1,
                         CG_REF_CODES CG,
                         COUNTRIES L_CTRY,
                         FORIEGN_PORTS L_FP,
                         BL_OWNERS BO,
                         SHIPS L_SHP,
                         SHPG_AGNTS L_SHAG,
                         VSSL_MFSTS VM,
                         VSSL_BLS VB,
                         CNTNR_TYPES L_CNTT,
                         VSSL_CNTNRS VC,
                         VSSL_BL_ITEMS VBI
                   WHERE VB.PORT_CD = v_p_curr_port_cd AND
                         VB.MFST_TYPE = 1 AND
                         TO_CHAR (VB.BL_UNLD_DT, 'RRRR-MM-MI') <= TO_CHAR (v_p_unld_dt, 'RRRR-MM-MI') AND
                         VB.STRG_LOC_CD NOT IN (3, 4, 5) AND
                         (   (v_p_sta_cd = '1' AND VB.BL_STA_CD IN (0, 1, 4))
                          OR (v_p_sta_cd = '2' AND VB.BL_STA_CD = 2)
                          OR (v_p_sta_cd = '3' AND VB.BL_STA_CD IN (0, 1, 2, 4))
                          OR (v_p_sta_cd = '4' AND VB.BL_STA_CD IN (0, 1))
                          OR (v_p_sta_cd = '5' AND VB.BL_STA_CD = 4
                              AND EXISTS (SELECT 1 FROM SEA_DLVY_ITEMS SDI, SEA_DLVY_ORDERS SDO
                                           WHERE SDI.MFST_PORT_CD = VB.PORT_CD AND SDI.MFST_TYPE = VB.MFST_TYPE
                                             AND SDI.MFST_NBR = VB.MFST_NBR AND SDI.MFST_DT = VB.MFST_DT
                                             AND SDI.BL_SEQ = VB.BL_SEQ AND SDO.PORT_CD = SDI.PORT_CD
                                             AND SDO.SHPG_AGNT_NBR = SDI.SHPG_AGNT_NBR AND SDO.DO_NBR = SDI.DO_NBR
                                             AND SDO.DO_ISS_DT = SDI.DO_ISS_DT AND SDO.DCLTN_ISN IS NULL))
                          OR (v_p_sta_cd = '6' AND VB.BL_STA_CD = 4
                              AND EXISTS (SELECT 1 FROM SEA_DLVY_ITEMS SDI, SEA_DLVY_ORDERS SDO, DECLARATIONS DC
                                           WHERE SDI.MFST_PORT_CD = VB.PORT_CD AND SDI.MFST_TYPE = VB.MFST_TYPE
                                             AND SDI.MFST_NBR = VB.MFST_NBR AND SDI.MFST_DT = VB.MFST_DT
                                             AND SDI.BL_SEQ = VB.BL_SEQ AND SDO.PORT_CD = SDI.PORT_CD
                                             AND SDO.SHPG_AGNT_NBR = SDI.SHPG_AGNT_NBR AND SDO.DO_NBR = SDI.DO_NBR
                                             AND SDO.DO_ISS_DT = SDI.DO_ISS_DT AND SDO.PORT_CD = DC.PORT_CD
                                             AND SDO.DCLTN_ISN = DC.DCLTN_ISN AND DC.DCLTN_STA_CD <> 9))) AND
                         (VB.MFST_NBR = v_p_mfst_nbr OR v_p_mfst_nbr IS NULL) AND
                         (TO_CHAR (VB.MFST_DT, 'YYYY-MM-MI') = TO_CHAR (v_p_mfst_dt, 'YYYY-MM-MI') OR v_p_mfst_dt IS NULL) AND
                         VB.PORT_CD = VBI.PORT_CD AND
                         VB.MFST_TYPE = VBI.MFST_TYPE AND
                         VB.MFST_NBR = VBI.MFST_NBR AND
                         VB.MFST_DT = VBI.MFST_DT AND
                         VB.BL_SEQ = VBI.BL_SEQ AND
                         VB.PORT_CD = VM.PORT_CD AND
                         VB.MFST_TYPE = VM.MFST_TYPE AND
                         VB.MFST_NBR = VM.MFST_NBR AND
                         VB.MFST_DT = VM.MFST_DT AND
                         VB.PORT_CD = BO.PORT_CD (+) AND
                         VB.MFST_TYPE = BO.MFST_TYPE (+) AND
                         VB.MFST_NBR = BO.MFST_NBR (+) AND
                         VB.MFST_DT = BO.MFST_DT (+) AND
                         VB.OWNER_NBR = BO.OWNER_NBR (+) AND
                         VB.CTRY_CD = L_FP.CTRY_CD AND
                         VB.FRGN_PORT_CD = L_FP.PORT_CD AND
                         VB.FRGN_PORT_TYPE_CD = L_FP.PORT_TYPE_CD AND
                         VBI.PORT_CD = VC.PORT_CD (+) AND
                         VBI.MFST_TYPE = VC.MFST_TYPE (+) AND
                         VBI.MFST_NBR = VC.MFST_NBR (+) AND
                         VBI.MFST_DT = VC.MFST_DT (+) AND
                         VBI.CNTNR_SEQ = VC.CNTNR_SEQ (+) AND
                         VC.CNTNR_TYPE_CD = L_CNTT.CNTNR_TYPE_CD (+) AND
                         VM.SHPG_AGNT_NBR = L_SHAG.SHPG_AGNT_NBR AND
                         VM.PORT_CD = L_SHP.PORT_CD AND
                         VM.SHIP_CD = L_SHP.SHIP_CD AND
                         L_FP.CTRY_CD = L_CTRY.CTRY_CD AND
                         CG.RV_DOMAIN (+) = 'STRG_LOC' AND CG.RV_LOW_VALUE (+) = VBI.STRG_LOC_CD AND
                         CG1.RV_DOMAIN (+) = 'SHPMT_TYPE' AND CG1.RV_LOW_VALUE (+) = VB.SHPMT_TYPE_CD AND
                         CG12.RV_DOMAIN = 'BL_STAGES' AND CG12.RV_LOW_VALUE = VB.BL_STG_CD
                   ORDER BY VB.MFST_DT, VB.MFST_NBR, VB.BL_SEQ, VBI.ITEM_SEQ)
        LOOP
            -- CG$G_MAS_G: break on the manifest
            IF v_prev_mfst IS NULL OR v_prev_mfst <> q.MFST_NBR22 || '|' || TO_CHAR (q.MFST_DT22, 'YYYYMMDDHH24MISS') THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_mfst := q.MFST_NBR22 || '|' || TO_CHAR (q.MFST_DT22, 'YYYYMMDDHH24MISS');
                v_prev_bl := NULL;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:1px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('رقم المانفيست :', q.MFST_NBR22) || '</td><td>'
                                         || LABEL_VALUE ('لسنة :', q.VM_MFST_YEAR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ المانفيست :', TO_CHAR (q.MFST_DT22, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('الباخرة :', q.L_SHP_VSSL_ARBC_NAME) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('رقــم الـرحـلـــة:', q.VYG_NBR) || '</td><td>'
                                         || LABEL_VALUE ('الوكيل الملاحي :', q.L_SHAG_AGNT_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ الوصول :', TO_CHAR (q.ARRVL_DT, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('تـاريـخ الـتـفـريـغ :', TO_CHAR (q.VM_UNLD_DT, 'MI-MM-YYYY'))
                                         || '</td></tr></tbody></table>');
            END IF;
            -- G_OWNER_NBR: break on the BL
            IF v_prev_bl IS NULL OR v_prev_bl <> TO_CHAR (q.BL_SEQ22) THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_bl := TO_CHAR (q.BL_SEQ22);
                dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                         || LABEL_VALUE ('مسلسل بوليصة :', q.BL_SEQ22) || '</td><td>'
                                         || LABEL_VALUE ('الـرقـم الأصـلي :', q.BL_NBR) || '</td><td colspan="2">'
                                         || LABEL_VALUE ('المالك :', q.OWNER_NAME) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('عدد الأصناف :', q.BL_TOT_ITEMS) || '</td><td>'
                                         || LABEL_VALUE ('عدد الحاويات :', q.BL_CNTNRS_QTY) || '</td><td>'
                                         || LABEL_VALUE ('وزن البوليصة :', q.BL_TOT_KG_WGT) || '</td><td>'
                                         || LABEL_VALUE ('تصنيف الشحنـة:', q.SHPMT_TYPE_CDM) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('بلد الشحن :', q.L_CTRY_CRTY_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('ميناء الشحن :', q.L_FP_PORT_ENG_NAME) || '</td><td colspan="2">'
                                         || LABEL_VALUE ('مرحلة البوليصة :', q.BL_STG_CDM) || '</td></tr></tbody></table>');
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>""" + '</th><th>'.join(SPSS8412_ITEM_HEADINGS) + r"""</th></tr></thead><tbody>');
            END IF;
            -- CF_CG$G_DET_G: delivery order / declaration of the item (BL_STA_CD 4 only)
            v_do_nbr := NULL; v_do_iss_dt := NULL; v_dcltn_isn := NULL;
            v_lic_nbr := NULL; v_dcltn_status := NULL; v_dcltn_dt := NULL;
            IF q.BL_STA_CD = 4 THEN
                BEGIN
                    IF v_p_sta_cd = '5' THEN
                        SELECT SDI.DO_NBR, SDI.DO_ISS_DT
                          INTO v_do_nbr, v_do_iss_dt
                          FROM SEA_DLVY_ITEMS SDI, SEA_DLVY_ORDERS SDO
                         WHERE SDI.MFST_PORT_CD = v_p_curr_port_cd AND SDI.MFST_TYPE = 1
                           AND SDI.MFST_NBR = q.MFST_NBR22 AND SDI.MFST_DT = q.MFST_DT22
                           AND SDI.BL_SEQ = q.BL_SEQ22 AND SDI.ITEM_SEQ = q.ITEM_SEQ2
                           AND SDI.PORT_CD = SDO.PORT_CD AND SDI.SHPG_AGNT_NBR = SDO.SHPG_AGNT_NBR
                           AND SDI.DO_NBR = SDO.DO_NBR AND SDI.DO_ISS_DT = SDO.DO_ISS_DT;
                    ELSIF v_p_sta_cd = '6' THEN
                        SELECT SDI.DO_NBR, SDI.DO_ISS_DT, DC.DCLTN_ISN, DC.LIC_NBR, DS.DCLTN_STA_DESC, DC.DCLTN_DT
                          INTO v_do_nbr, v_do_iss_dt, v_dcltn_isn, v_lic_nbr, v_dcltn_status, v_dcltn_dt
                          FROM SEA_DLVY_ITEMS SDI, SEA_DLVY_ORDERS SDO, DECLARATIONS DC, DCLTN_STATUS DS
                         WHERE SDI.MFST_PORT_CD = v_p_curr_port_cd AND SDI.MFST_TYPE = 1
                           AND SDI.MFST_NBR = q.MFST_NBR22 AND SDI.MFST_DT = q.MFST_DT22
                           AND SDI.BL_SEQ = q.BL_SEQ22 AND SDI.ITEM_SEQ = q.ITEM_SEQ2
                           AND SDI.PORT_CD = SDO.PORT_CD AND SDI.SHPG_AGNT_NBR = SDO.SHPG_AGNT_NBR
                           AND SDI.DO_NBR = SDO.DO_NBR AND SDI.DO_ISS_DT = SDO.DO_ISS_DT
                           AND SDO.PORT_CD = DC.PORT_CD AND SDO.DCLTN_ISN = DC.DCLTN_ISN
                           AND DC.DCLTN_TYPE_CD = DS.DCLTN_TYPE_CD AND DC.DCLTN_STA_CD = DS.DCLTN_STA_CD;
                    ELSE
                        SELECT SDI.DO_NBR, SDI.DO_ISS_DT, DC.DCLTN_ISN, DC.LIC_NBR, DS.DCLTN_STA_DESC, DC.DCLTN_DT
                          INTO v_do_nbr, v_do_iss_dt, v_dcltn_isn, v_lic_nbr, v_dcltn_status, v_dcltn_dt
                          FROM SEA_DLVY_ITEMS SDI, SEA_DLVY_ORDERS SDO, DECLARATIONS DC, DCLTN_STATUS DS
                         WHERE SDI.MFST_PORT_CD = v_p_curr_port_cd AND SDI.MFST_TYPE = 1
                           AND SDI.MFST_NBR = q.MFST_NBR22 AND SDI.MFST_DT = q.MFST_DT22
                           AND SDI.BL_SEQ = q.BL_SEQ22 AND SDI.ITEM_SEQ = q.ITEM_SEQ2
                           AND SDI.PORT_CD = SDO.PORT_CD AND SDI.SHPG_AGNT_NBR = SDO.SHPG_AGNT_NBR
                           AND SDI.DO_NBR = SDO.DO_NBR AND SDI.DO_ISS_DT = SDO.DO_ISS_DT
                           AND SDO.PORT_CD = DC.PORT_CD (+) AND SDO.DCLTN_ISN = DC.DCLTN_ISN (+)
                           AND DC.DCLTN_TYPE_CD = DS.DCLTN_TYPE_CD (+) AND DC.DCLTN_STA_CD = DS.DCLTN_STA_CD (+);
                    END IF;
                EXCEPTION
                    WHEN OTHERS THEN   -- RDF: WHEN OTHERS THEN return(1) - the cells stay empty
                        v_do_nbr := NULL; v_do_iss_dt := NULL; v_dcltn_isn := NULL;
                        v_lic_nbr := NULL; v_dcltn_status := NULL; v_dcltn_dt := NULL;
                END;
            END IF;
            -- CG$G_DET_G: one item
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.ITEM_SEQ2) || HTML_CELL (q.ITEM_GDS_DESC, 'text-align:right;')
                                     || HTML_CELL (q.CNTNR_SEQ2) || HTML_CELL (q.CNTNR_MRK) || HTML_CELL (q.L_CNTT_CNTNR_TYPE)
                                     || HTML_CELL (v_do_nbr) || HTML_CELL (TO_CHAR (v_do_iss_dt, 'MI-MM-YYYY'))
                                     || HTML_CELL (v_dcltn_isn) || HTML_CELL (v_lic_nbr)
                                     || HTML_CELL (v_dcltn_status, 'text-align:right;')
                                     || HTML_CELL (TO_CHAR (v_dcltn_dt, 'MI-MM-YYYY'))
                                     || HTML_CELL (q.STRG_LOC_CDM, 'text-align:right;') || HTML_CELL (q.ITEM_MARK) || '</tr>');
        END LOOP;
        IF v_prev_bl IS NOT NULL THEN
            dbms_lob.append (retVal, '</tbody></table>');
        END IF;
""")


# ----------------------------------------------------------------------------- spss8413 (report screen SPSS8413)
# Notice to the owner of one unclaimed BL (إخطار بمضي المدة النظامية): RDF groups CG$G_MAS_G (manifest + BL letter
# head) / G_BL_SEQ2 / CG$G_DET_G (items), letter text, signature of the customs director, copies.
SPSS8413_ITEM_HEADINGS = ('مسلسل', 'وصف الصنف', 'م.الحاوية', 'علامة الحاوية', 'نوع الحاوية', 'الكمية', 'نوع الطرد',
                          'العلامة /الشاسيه', 'ملاحظات')
SPSS8413_LETTER_TEXT = ('نظرا لمضي المدة النظامية على الرسالة الموضحة بعالية دون ان يتقدم أحد لإستلامها , نأمل مراجعة '
                        'الجمرك لإتمام الإجراءات الجمركية عليها وإستلامها فى خلال خمسة عشر يوما من تاريخ هذا الإخطار '
                        'وإلا سيضطر الجمرك الى البدء فى إجراءات بيعها بالمزاد العلني طبقا للمادة ( 135 ) من نظام الجمارك '
                        '...........................')
SPSS8413 = dict(
    name='SPSS8413', folder='SPSS8413', file='SPSS8413.xml', date='2026-12-10',
    query='CG$Q_VSSL_BL_ITEMS (VSSL_BL_ITEMS, VSSL_BLS, VSSL_MFSTS, SHIPS, SHPG_AGNTS, BL_OWNERS (+), FORIEGN_PORTS, '
          'COUNTRIES, PKG_TYPES, VSSL_CNTNRS (+), CNTNR_TYPES (+), CG_REF_CODES (+) x2)',
    title='طباعة إشعار لمالك بوليصة مفتحة بالجمرك',
    caller='page 8413 through SPSS8413.PRINT_SPSS8413_ARD (ardpdf link; plsql/SPSS8413/spss8413_body.sql).',
    params=[('P_CURR_PORT_CD', 'جمرك المستخدم (اسم الجمرك في الهيدر وفي «مدير عام جمرك»)'),
            ('P_MFST_PORT_CD', 'جمرك المانفيست (P_PORT_CD في الشاشة)'),
            ('P_MFST_NBR', 'رقم المانفيست'),
            ('P_MFST_DT', 'تاريخ المانفيست هجري YYYY-MM-MI'),
            ('P_BL_SEQ', 'مسلسل البوليصة'),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير')],
    notes=['الـ FROM / WHERE زي CG$Q_VSSL_BL_ITEMS بالحرف (VB.MFST_TYPE = 1 ثابت، P_MFST_TYPE متعلق في الـ RDF)؛ '
           'تاريخ المانفيست بيتقارن باليوم والـ BL_SEQ كنص (TO_CHAR) عشان القيمة المكتوبة باليد.',
           'الخطاب: الهيدر والبيانات والأصناف والـ «المكرم / العنوان» والنص ثابت والتوقيع والصور زي ترتيب الـ RDF؛ '
           'عمود «ملاحظات» فاضي زي الـ RDF.',
           'BeforeReport (ALTER SESSION NLS_DATE_FORMAT) مش لازم: التواريخ بتتكتب بـ TO_CHAR صريح.'],
    decls=impr.PORT_NAME_TRIGGER_DECL,
    layout=['Layout of SPSS8413.rdf (main section, letter, right to left):',
            '  margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name (V_PORT_NAME_SEC1), الرقم /',
            '           التاريخ / المرفقات, (قسم المنافست) (إخطار بمضي المدة النظامية), title P_MODULE_NAME, footer',
            '  CG$G_MAS_G: إسم واسطة النقل, تاريخ الورود هـ, جهة الورود, ميناء / بوليصة الشحن رقم, التاريخ (VM_UNLD_DT),',
            '           رقم الطريق (MFST_NBR2 / MFST_YEAR / MFST_DT2), رقم الرحلة',
            '  G_BL_SEQ2: مسلسل البوليصة, الوكيل الملاحي, عدد الأصناف, عدد الحاويات (BL_CNTNRS_QTY)',
            '  CG$G_DET_G: ' + ', '.join(SPSS8413_ITEM_HEADINGS),
            '  letter : المكرم OWNER_NAME, العنوان OWNER_ADRS, بعد التحيه, text, ولكم تحياتنا, مدير عام جمرك',
            '           (V_PORT_NAME_SEC1_SEC3), صورة لصادر العام / لقسم المتروكات / للمنافيست'],
    formulas=impr.PORT_NAME_TRIGGER,
    vars=r"""        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_p_mfst_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER2);
        v_p_mfst_nbr           VARCHAR2 (100) := TRIM (P_PARAMETER3);
        v_p_mfst_dt            DATE := TO_DATE (P_PARAMETER4, 'YYYY-MM-MI');
        v_p_bl_seq             VARCHAR2 (100) := TRIM (P_PARAMETER5);
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER6;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER7;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_director_port        VARCHAR2 (100);   -- V_PORT_NAME_SEC1_SEC3
        v_first                BOOLEAN := TRUE;
        v_owner_name           VARCHAR2 (4000);
        v_owner_adrs           VARCHAR2 (4000);
""",
    init=r"""
        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        -- V_PORT_NAME_SEC1_SEC3FormatTrigger: port name of P_CURR_PORT_CD also at head office (NO_DATA_FOUND = empty)
        SELECT MAX (PORT_NAME) INTO v_director_port FROM SD_PORTS WHERE PORT_CD = v_p_curr_port_cd;
""",
    header=impr.standard_header(subtitle="'( قسم المنافست )   ( إخطار بمضي المدة النظامية )'"),
    data=r"""
        -- CG$Q_VSSL_BL_ITEMS من الـ RDF (أعمدة الـ layout)، نفس الـ FROM / WHERE
        FOR q IN (SELECT VB.MFST_NBR MFST_NBR2,
                         VM.MFST_YEAR VM_MFST_YEAR,
                         VB.MFST_DT MFST_DT2,
                         ' '||L_SHP.VSSL_ARBC_NAME L_SHP_VSSL_ARBC_NAME,
                         VM.VYG_NBR VYG_NBR,
                         ' '||L_SHAG.AGNT_ARBC_NAME L_SHAG_AGNT_ARBC_NAME,
                         VM.ARRVL_DT ARRVL_DT,
                         VM.UNLD_DT VM_UNLD_DT,
                         VB.BL_SEQ BL_SEQ2,
                         VB.BL_NBR BL_NBR,
                         ' '||BO.OWNER_NAME OWNER_NAME,
                         ' '||BO.OWNER_ADRS OWNER_ADRS,
                         VB.BL_TOT_ITEMS BL_TOT_ITEMS,
                         VB.BL_CNTNRS_QTY BL_CNTNRS_QTY,
                         ' '||L_CTRY.CRTY_ARBC_NAME L_CTRY_CRTY_ARBC_NAME,
                         ' '||L_FP.PORT_ENG_NAME L_FP_PORT_ENG_NAME,
                         VBI.ITEM_SEQ ITEM_SEQ,
                         ' '||VBI.ITEM_GDS_DESC ITEM_GDS_DESC,
                         VC.CNTNR_SEQ CNTNR_SEQ,
                         VC.CNTNR_MRK CNTNR_MRK,
                         L_CNTT.CNTNR_TYPE L_CNTT_CNTNR_TYPE,
                         ' '||L_PT.PKG_TYPE_DESC L_PT_PKG_TYPE_DESC,
                         VBI.ACTL_QTY ACTL_QTY,
                         VBI.ITEM_MARK ITEM_MARK
                    FROM CG_REF_CODES CG1,
                         CG_REF_CODES CG,
                         SHPG_AGNTS L_SHAG,
                         SHIPS L_SHP,
                         VSSL_MFSTS VM,
                         BL_OWNERS BO,
                         COUNTRIES L_CTRY,
                         FORIEGN_PORTS L_FP,
                         VSSL_BLS VB,
                         PKG_TYPES L_PT,
                         CNTNR_TYPES L_CNTT,
                         VSSL_CNTNRS VC,
                         VSSL_BL_ITEMS VBI
                   WHERE (VB.PORT_CD = v_p_mfst_port_cd) AND
                         (TO_CHAR (VB.BL_SEQ) = v_p_bl_seq) AND
                         (VB.MFST_NBR = v_p_mfst_nbr) AND
                         (TO_CHAR (VB.MFST_DT, 'YYYY-MM-MI') = TO_CHAR (v_p_mfst_dt, 'YYYY-MM-MI')) AND
                         VB.MFST_TYPE = 1 AND
                         VBI.PORT_CD = VC.PORT_CD (+) AND
                         VBI.MFST_TYPE = VC.MFST_TYPE (+) AND
                         VBI.MFST_NBR = VC.MFST_NBR (+) AND
                         VBI.MFST_DT = VC.MFST_DT (+) AND
                         VBI.CNTNR_SEQ = VC.CNTNR_SEQ (+) AND
                         VC.CNTNR_TYPE_CD = L_CNTT.CNTNR_TYPE_CD (+) AND
                         VBI.PKG_TYPE_CD = L_PT.PKG_TYPE_CD AND
                         VBI.PORT_CD = VB.PORT_CD AND
                         VBI.MFST_TYPE = VB.MFST_TYPE AND
                         VBI.MFST_NBR = VB.MFST_NBR AND
                         VBI.MFST_DT = VB.MFST_DT AND
                         VBI.BL_SEQ = VB.BL_SEQ AND
                         VB.FRGN_PORT_CD = L_FP.PORT_CD AND
                         VB.CTRY_CD = L_FP.CTRY_CD AND
                         VB.FRGN_PORT_TYPE_CD = L_FP.PORT_TYPE_CD AND
                         L_FP.CTRY_CD = L_CTRY.CTRY_CD AND
                         VB.PORT_CD = BO.PORT_CD (+) AND
                         VB.MFST_TYPE = BO.MFST_TYPE (+) AND
                         VB.MFST_NBR = BO.MFST_NBR (+) AND
                         VB.MFST_DT = BO.MFST_DT (+) AND
                         VB.OWNER_NBR = BO.OWNER_NBR (+) AND
                         VB.PORT_CD = VM.PORT_CD AND
                         VB.MFST_TYPE = VM.MFST_TYPE AND
                         VB.MFST_NBR = VM.MFST_NBR AND
                         VB.MFST_DT = VM.MFST_DT AND
                         VM.PORT_CD = L_SHP.PORT_CD AND
                         VM.SHIP_CD = L_SHP.SHIP_CD AND
                         VM.SHPG_AGNT_NBR = L_SHAG.SHPG_AGNT_NBR AND
                         CG.RV_DOMAIN (+) = 'SHPMT_TYPE' AND CG.RV_LOW_VALUE (+) = VB.SHPMT_TYPE_CD AND
                         CG1.RV_DOMAIN (+) = 'STRG_LOC' AND CG1.RV_LOW_VALUE (+) = VBI.STRG_LOC_CD
                   ORDER BY VBI.ITEM_SEQ)
        LOOP
            -- CG$G_MAS_G / G_BL_SEQ2: one manifest and one BL (the filter is the whole key) = the letter head
            IF v_first THEN
                v_first := FALSE;
                v_owner_name := q.OWNER_NAME;
                v_owner_adrs := q.OWNER_ADRS;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                         || LABEL_VALUE ('إســم واسـطــة الـنـقــل :', q.L_SHP_VSSL_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('تـاريـخ الــورود :', TO_CHAR (q.ARRVL_DT, 'MI-MM-YYYY') || ' هــ') || '</td><td>'
                                         || LABEL_VALUE ('جـهــة الــورود :', q.L_CTRY_CRTY_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('ميناء :', q.L_FP_PORT_ENG_NAME) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('بـولـيصة الشحـن رقـم :', q.BL_NBR) || '</td><td>'
                                         || LABEL_VALUE ('الــتـــاريـــــــــخ :', TO_CHAR (q.VM_UNLD_DT, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('رقــم الـطـريــق :', q.MFST_NBR2 || ' / ' || q.VM_MFST_YEAR || '   '
                                                         || TO_CHAR (q.MFST_DT2, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('رقـــم الـرحـلـة :', q.VYG_NBR) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('مسلسل البوليصة :', q.BL_SEQ2) || '</td><td>'
                                         || LABEL_VALUE ('الوكيل الملاحي :', q.L_SHAG_AGNT_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('عـدد الأصنـاف :', q.BL_TOT_ITEMS) || '</td><td>'
                                         || LABEL_VALUE ('عدد الحاويات :', q.BL_CNTNRS_QTY) || '</td></tr></tbody></table>');
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>""" + '</th><th>'.join(SPSS8413_ITEM_HEADINGS) + r"""</th></tr></thead><tbody>');
            END IF;
            -- CG$G_DET_G: one item (ملاحظات فاضي زي الـ RDF)
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.ITEM_SEQ) || HTML_CELL (q.ITEM_GDS_DESC, 'text-align:right;')
                                     || HTML_CELL (q.CNTNR_SEQ) || HTML_CELL (q.CNTNR_MRK) || HTML_CELL (q.L_CNTT_CNTNR_TYPE)
                                     || HTML_CELL (q.ACTL_QTY) || HTML_CELL (q.L_PT_PKG_TYPE_DESC, 'text-align:right;')
                                     || HTML_CELL (q.ITEM_MARK) || HTML_CELL (NULL) || '</tr>');
        END LOOP;
        IF NOT v_first THEN
            dbms_lob.append (retVal, '</tbody></table>');
            -- the letter: addressee, fixed text, signature, copies (B_MFST_NBR2 .. B_MFST_NBR17)
            dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                     || LABEL_VALUE ('الــمــكـــــرم :', v_owner_name) || '</td><td>'
                                     || LABEL_VALUE ('الـعـنــوان :', v_owner_adrs) || '</td></tr>'
                                     || '<tr><td colspan="2" style="font-weight:bold;">بعد التحيه :</td></tr>'
                                     || '<tr><td colspan="2" style="text-align:justify;line-height:1.8;">"""
         + SPSS8413_LETTER_TEXT + r"""</td></tr>'
                                     || '<tr><td colspan="2" style="text-align:center;">ولــكـــم تــحــيــاتــنــــــا   ,,,</td></tr>'
                                     || '<tr><td></td><td>' || LABEL_VALUE ('مـديــر عـــام جـمــرك :', v_director_port) || '</td></tr>'
                                     || '<tr><td colspan="2">صورة :- لـصـادر الـعـــام</td></tr>'
                                     || '<tr><td colspan="2">صورة :- لقسم المتروكات</td></tr>'
                                     || '<tr><td colspan="2">صورة :- لـلـمـنـافــيـســـت</td></tr></tbody></table>');
        END IF;
""")


# ----------------------------------------------------------------------------- spss8414 (report screen SPSS8414)
# Unclaimed import BLs closed by one action in a period: CG$Q_BL_ACTNS, groups CG$G_G1 (manifest, label block) ->
# CG$G_G2 (BL rows), CS_BL_CNT (BL count of the report), title P_MODULE_NAME + V_TIT, Landscape.
SPSS8414_BL_HEADINGS = ('م.البوليصة', 'الرقم الأصلي', 'المالك', 'عدد الأصناف', 'عدد الحاويات', 'وزن البوليصة',
                        'تصنيف الشحنة', 'بلد الشحن', 'ميناء الشحن')
SPSS8414 = dict(
    name='SPSS8414', folder='SPSS8414', file='SPSS8414.xml', date='2026-12-10',
    query='CG$Q_BL_ACTNS (SEA_BL_ACTNS, VSSL_BLS, VSSL_MFSTS, SHIPS, SHPG_AGNTS, FORIEGN_PORTS, COUNTRIES, '
          'BL_OWNERS (+), CG_REF_CODES (+) SHPMT_TYPE) + V_TIT / CS_BL_CNT',
    title='تقرير البوالص المتروكة و المسددة بطريقة محددة خلال فترة',
    caller='page 8414 through SPSS8414.PRINT_SPSS8414_ARD (ardpdf link; plsql/SPSS8414/spss8414_body.sql).',
    params=[('P_CURR_PORT_CD', 'الجمرك (P_PORT_CD في الشاشة؛ فاضي = كل الجمارك - spec D3)'),
            ('P_ACTN_CD', 'طريقة السداد (SEA_BL_ACTNS.ACTN_CD)'),
            ('START_DT', "بداية الفترة ميلادي 'YYYY-MM-DD' (HIJDATE.TO_GREG في الفورم)"),
            ('END_DT', "نهاية الفترة ميلادي 'YYYY-MM-DD'"),
            ('HIJ_START_DT', "بداية الفترة هجري 'YYYY-MM-MI' (V_TIT)"),
            ('HIJ_END_DT', "نهاية الفترة هجري 'YYYY-MM-MI' (V_TIT)"),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير')],
    notes=['الـ FROM / WHERE زي CG$Q_BL_ACTNS بالحرف، إلا الجمرك: فاضي = كل الجمارك زي عدّاد الفورم (الـ RDF كان هيرجع '
           'صفر سطور - spec D3). ACTN_DT BETWEEN تاريخين ميلادي من غير وقت زي الـ RDF (spec D5).',
           'CG$G_G1 = المانفيست (break على PORT_CD / MFST_TYPE / MFST_NBR / MFST_DT)، CG$G_G2 = البوالص؛ '
           'CS_BL_CNT = عدد البوالص في آخر التقرير (عــدد البــــوالـــص).',
           'BeforeReport (ALTER SESSION NLS_DATE_FORMAT) مش لازم: التواريخ بتتكتب بـ TO_CHAR صريح.'],
    decls=impr.PORT_NAME_TRIGGER_DECL,
    layout=['Layout of SPSS8414.rdf (Landscape, right to left):',
            '  margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name (V_PORT_NAME_SEC1), الرقم /',
            '           التاريخ / المرفقات, title P_MODULE_NAME + V_TIT (من تاريخ .. الى تاريخ), footer رقم التقرير / تاريخه',
            '  CG$G_G1 (manifest): رقم المانفيست / لسنة / تاريخ المانفيست / الباخرة / رقم الرحلة / الوكيل الملاحي /',
            '           تاريخ الوصول للميناء / تاريخ انتهاء التفريغ',
            '  CG$G_G2 (BL): ' + ', '.join(SPSS8414_BL_HEADINGS),
            '  end    : عــدد البــــوالـــص : CS_BL_CNT'],
    formulas=impr.PORT_NAME_TRIGGER,
    vars=r"""        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_p_actn_cd            VARCHAR2 (100) := TRIM (P_PARAMETER2);
        v_start_dt             DATE := TO_DATE (P_PARAMETER3, 'YYYY-MM-DD');
        v_end_dt               DATE := TO_DATE (P_PARAMETER4, 'YYYY-MM-DD');
        v_hij_start_dt         DATE := TO_DATE (P_PARAMETER5, 'YYYY-MM-MI');
        v_hij_end_dt           DATE := TO_DATE (P_PARAMETER6, 'YYYY-MM-MI');
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER7;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER8;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_tit                  VARCHAR2 (200);   -- V_TIT
        v_bl_cnt               NUMBER := 0;      -- CS_BL_CNT
        v_prev_mfst            VARCHAR2 (4000);  -- CG$G_G1 اللي فات (break)
""",
    init=r"""
        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        -- V_TIT
        IF v_start_dt IS NOT NULL THEN
            v_tit := ' من تاريخ ' || TO_CHAR (v_hij_start_dt, 'MI-MM-YYYY') || ' الى تاريخ  ' || TO_CHAR (v_hij_end_dt, 'MI-MM-YYYY');
        END IF;
""",
    header=impr.standard_header(subtitle='v_tit'),
    data=r"""
        -- CG$Q_BL_ACTNS من الـ RDF (أعمدة الـ layout)، نفس الـ FROM / WHERE
        FOR q IN (SELECT SBA.PORT_CD PORT_CD,
                         SBA.MFST_TYPE MFST_TYPE,
                         SBA.MFST_NBR MFST_NBR,
                         VM.MFST_YEAR VM_MFST_YEAR,
                         SBA.MFST_DT MFST_DT,
                         ' ' || L_SHP.VSSL_ARBC_NAME L_SHP_VSSL_ARBC_NAME,
                         VM.VYG_NBR VYG_NBR,
                         ' ' || L_SHAG.AGNT_ARBC_NAME L_SHAG_AGNT_ARBC_NAME,
                         VM.ARRVL_DT ARRVL_DT,
                         VM.UNLD_DT VM_UNLD_DT,
                         SBA.BL_SEQ BL_SEQ,
                         VB.BL_NBR BL_NBR,
                         ' ' || BO.OWNER_NAME OWNER_NAME,
                         VB.BL_TOT_ITEMS BL_TOT_ITEMS,
                         VB.BL_CNTNRS_QTY BL_CNTNRS_QTY,
                         VB.BL_TOT_KG_WGT BL_TOT_KG_WGT,
                         CG.RV_MEANING SHPMT_TYPE_CDM,
                         ' ' || L_CTRY.CRTY_ARBC_NAME L_CTRY_CRTY_ARBC_NAME,
                         ' ' || L_FP.PORT_ENG_NAME L_FP_PORT_ENG_NAME
                    FROM CG_REF_CODES CG,
                         SHPG_AGNTS L_SHAG,
                         SHIPS L_SHP,
                         VSSL_MFSTS VM,
                         COUNTRIES L_CTRY,
                         FORIEGN_PORTS L_FP,
                         BL_OWNERS BO,
                         VSSL_BLS VB,
                         SEA_BL_ACTNS SBA
                   WHERE SBA.ACTN_CD = v_p_actn_cd AND
                         (SBA.ACTN_DT BETWEEN v_start_dt AND v_end_dt) AND
                         (v_p_curr_port_cd IS NULL OR SBA.PORT_CD = v_p_curr_port_cd) AND
                         VB.MFST_TYPE = 1 AND VB.BL_STA_CD = 3 AND
                         SBA.PORT_CD = VB.PORT_CD AND
                         SBA.MFST_TYPE = VB.MFST_TYPE AND
                         SBA.MFST_NBR = VB.MFST_NBR AND
                         SBA.MFST_DT = VB.MFST_DT AND
                         SBA.BL_SEQ = VB.BL_SEQ AND
                         VB.PORT_CD = BO.PORT_CD (+) AND
                         VB.MFST_TYPE = BO.MFST_TYPE (+) AND
                         VB.MFST_NBR = BO.MFST_NBR (+) AND
                         VB.MFST_DT = BO.MFST_DT (+) AND
                         VB.OWNER_NBR = BO.OWNER_NBR (+) AND
                         VB.FRGN_PORT_CD = L_FP.PORT_CD AND
                         VB.CTRY_CD = L_FP.CTRY_CD AND
                         VB.FRGN_PORT_TYPE_CD = L_FP.PORT_TYPE_CD AND
                         L_FP.CTRY_CD = L_CTRY.CTRY_CD AND
                         VB.PORT_CD = VM.PORT_CD AND
                         VB.MFST_TYPE = VM.MFST_TYPE AND
                         VB.MFST_NBR = VM.MFST_NBR AND
                         VB.MFST_DT = VM.MFST_DT AND
                         VM.PORT_CD = L_SHP.PORT_CD AND
                         VM.SHIP_CD = L_SHP.SHIP_CD AND
                         VM.SHPG_AGNT_NBR = L_SHAG.SHPG_AGNT_NBR AND
                         CG.RV_DOMAIN (+) = 'SHPMT_TYPE' AND CG.RV_LOW_VALUE (+) = VB.SHPMT_TYPE_CD
                   ORDER BY SBA.MFST_NBR, SBA.PORT_CD, SBA.MFST_TYPE, SBA.MFST_DT, SBA.BL_SEQ)
        LOOP
            -- CG$G_G1: break on the manifest
            IF v_prev_mfst IS NULL OR v_prev_mfst <> q.PORT_CD || '|' || q.MFST_TYPE || '|' || q.MFST_NBR || '|'
                                                     || TO_CHAR (q.MFST_DT, 'YYYYMMDDHH24MISS') THEN
                IF v_prev_mfst IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_mfst := q.PORT_CD || '|' || q.MFST_TYPE || '|' || q.MFST_NBR || '|' || TO_CHAR (q.MFST_DT, 'YYYYMMDDHH24MISS');
                dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                         || LABEL_VALUE ('رقم المانفيست :', q.MFST_NBR) || '</td><td>'
                                         || LABEL_VALUE ('لسنة :', q.VM_MFST_YEAR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ المانفيست :', TO_CHAR (q.MFST_DT, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('الباخرة :', q.L_SHP_VSSL_ARBC_NAME) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('رقـم الــرحـلــة :', q.VYG_NBR) || '</td><td>'
                                         || LABEL_VALUE ('الوكيل الملاحي :', q.L_SHAG_AGNT_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ الوصول للميناء :', TO_CHAR (q.ARRVL_DT, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ انتهاء التفريغ :', TO_CHAR (q.VM_UNLD_DT, 'MI-MM-YYYY'))
                                         || '</td></tr></tbody></table>');
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>""" + '</th><th>'.join(SPSS8414_BL_HEADINGS) + r"""</th></tr></thead><tbody>');
            END IF;
            -- CG$G_G2: one BL
            v_bl_cnt := v_bl_cnt + 1;
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.BL_SEQ) || HTML_CELL (q.BL_NBR)
                                     || HTML_CELL (q.OWNER_NAME, 'text-align:right;') || HTML_CELL (q.BL_TOT_ITEMS)
                                     || HTML_CELL (q.BL_CNTNRS_QTY) || HTML_CELL (q.BL_TOT_KG_WGT)
                                     || HTML_CELL (q.SHPMT_TYPE_CDM) || HTML_CELL (q.L_CTRY_CRTY_ARBC_NAME, 'text-align:right;')
                                     || HTML_CELL (q.L_FP_PORT_ENG_NAME) || '</tr>');
        END LOOP;
        IF v_prev_mfst IS NOT NULL THEN
            dbms_lob.append (retVal, '</tbody></table>');
        END IF;
        -- B_4 / F_1: CS_BL_CNT
        dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                 || LABEL_VALUE ('عــدد البــــوالـــص :', v_bl_cnt) || '</td></tr></tbody></table>');
""")

# ----------------------------------------------------------------------------- spss8415 (report screen SPSS8415)
# Short report of the open BLs at customs in a period: RDF groups G_L_SHP_VSSL_ARBC_NAME (manifest) / CG$G_MAS_G
# (one line per item, with the delivery order / declaration of formula CF_CG$G_DET_G and the contractor of the DO).
SPSS8415_ITEM_HEADINGS = ('رقم الحاوية', 'نوع البضاعة', 'عدد الطرود', 'نوع الطرد', 'المالك', 'الوزن', 'رقم البوليصة',
                          'اسم الوكيل', 'اذن التسليم', 'تاريخ الأذن', 'رقم البيان', 'تاريخ البيان', 'حالة البيان',
                          'شركة التفريغ')
SPSS8415_STA_FILTER = r"""(   (v_p_sta_cd = '1' AND VB.BL_STA_CD IN (0, 1, 4))
                          OR (v_p_sta_cd = '2' AND VB.BL_STA_CD = 2)
                          OR (v_p_sta_cd = '3' AND VB.BL_STA_CD IN (0, 1, 2, 4))
                          OR (v_p_sta_cd = '4' AND VB.BL_STA_CD IN (0, 1))
                          OR (v_p_sta_cd = '5' AND VB.BL_STA_CD = 4
                              AND EXISTS (SELECT 1 FROM SEA_DLVY_ITEMS SDI, SEA_DLVY_ORDERS SDO
                                           WHERE SDI.MFST_PORT_CD = VB.PORT_CD AND SDI.MFST_TYPE = VB.MFST_TYPE
                                             AND SDI.MFST_NBR = VB.MFST_NBR AND SDI.MFST_DT = VB.MFST_DT
                                             AND SDI.BL_SEQ = VB.BL_SEQ AND SDO.PORT_CD = SDI.PORT_CD
                                             AND SDO.SHPG_AGNT_NBR = SDI.SHPG_AGNT_NBR AND SDO.DO_NBR = SDI.DO_NBR
                                             AND SDO.DO_ISS_DT = SDI.DO_ISS_DT AND SDO.DCLTN_ISN IS NULL))
                          OR (v_p_sta_cd = '6' AND VB.BL_STA_CD = 4
                              AND EXISTS (SELECT 1 FROM SEA_DLVY_ITEMS SDI, SEA_DLVY_ORDERS SDO, DECLARATIONS DC
                                           WHERE SDI.MFST_PORT_CD = VB.PORT_CD AND SDI.MFST_TYPE = VB.MFST_TYPE
                                             AND SDI.MFST_NBR = VB.MFST_NBR AND SDI.MFST_DT = VB.MFST_DT
                                             AND SDI.BL_SEQ = VB.BL_SEQ AND SDO.PORT_CD = SDI.PORT_CD
                                             AND SDO.SHPG_AGNT_NBR = SDI.SHPG_AGNT_NBR AND SDO.DO_NBR = SDI.DO_NBR
                                             AND SDO.DO_ISS_DT = SDI.DO_ISS_DT AND SDO.PORT_CD = DC.PORT_CD
                                             AND SDO.DCLTN_ISN = DC.DCLTN_ISN AND DC.DCLTN_STA_CD <> 9)))"""
SPSS8415_COMMON_WHERE = r"""VB.PORT_CD = v_p_curr_port_cd AND
                         VB.MFST_TYPE = 1 AND
                         TO_CHAR (VB.BL_UNLD_DT, 'RRRR-MM-MI') >= TO_CHAR (v_start_dt, 'RRRR-MM-MI') AND
                         TO_CHAR (VB.BL_UNLD_DT, 'RRRR-MM-MI') <= TO_CHAR (v_end_dt, 'RRRR-MM-MI') AND
                         VB.STRG_LOC_CD NOT IN (3, 4, 5) AND
                         (v_p_port_contractors IS NULL OR
                          EXISTS (SELECT 1 FROM PORT_CONTRACTORS PC, MFST_PCS
                                   WHERE MFST_PCS.PORT_CD = VM.PORT_CD AND PC.PORT_CNTRCTR_CD = v_p_port_contractors
                                     AND MFST_PCS.MFST_TYPE = VM.MFST_TYPE AND MFST_PCS.MFST_NBR = VM.MFST_NBR
                                     AND MFST_PCS.MFST_DT = VM.MFST_DT AND PC.PORT_CNTRCTR_CD = MFST_PCS.PORT_CNTRCTR_CD)) AND
                         """ + SPSS8415_STA_FILTER + r""" AND
                         (VB.MFST_NBR = v_p_mfst_nbr OR v_p_mfst_nbr IS NULL) AND
                         (TO_CHAR (VB.MFST_DT, 'YYYY-MM-MI') = TO_CHAR (v_p_mfst_dt, 'YYYY-MM-MI') OR v_p_mfst_dt IS NULL) AND
                         (VB.SHPG_AGNT_NBR = v_p_ship_agent_nbr OR v_p_ship_agent_nbr IS NULL) AND
                         VB.PORT_CD = VBI.PORT_CD AND VB.MFST_TYPE = VBI.MFST_TYPE AND VB.MFST_NBR = VBI.MFST_NBR AND
                         VB.MFST_DT = VBI.MFST_DT AND VB.BL_SEQ = VBI.BL_SEQ AND
                         VB.PORT_CD = VM.PORT_CD AND VB.MFST_TYPE = VM.MFST_TYPE AND VB.MFST_NBR = VM.MFST_NBR AND
                         VB.MFST_DT = VM.MFST_DT AND
                         VB.PORT_CD = BO.PORT_CD (+) AND VB.MFST_TYPE = BO.MFST_TYPE (+) AND VB.MFST_NBR = BO.MFST_NBR (+) AND
                         VB.MFST_DT = BO.MFST_DT (+) AND VB.OWNER_NBR = BO.OWNER_NBR (+) AND
                         VBI.PORT_CD = VC.PORT_CD (+) AND VBI.MFST_TYPE = VC.MFST_TYPE (+) AND VBI.MFST_NBR = VC.MFST_NBR (+) AND
                         VBI.MFST_DT = VC.MFST_DT (+) AND VBI.CNTNR_SEQ = VC.CNTNR_SEQ (+) AND
                         VBI.PKG_TYPE_CD = L_PT.PKG_TYPE_CD AND
                         VBI.GDS_TYPE_CD = SGT.GDS_TYPE_CD AND
                         VM.SHPG_AGNT_NBR = L_SHAG.SHPG_AGNT_NBR AND
                         VM.PORT_CD = L_SHP.PORT_CD AND
                         VM.SHIP_CD = L_SHP.SHIP_CD"""
SPSS8415_COLUMNS = r"""VM.PORT_CD VM_PORT_CD, VM.MFST_TYPE VM_MFST_TYPE, VM.MFST_NBR VM_MFST_NBR, VM.MFST_DT VM_MFST_DT,
                         VB.BL_SEQ BL_SEQ22, VB.BL_NBR BL_NBR, VB.BL_STA_CD BL_STA_CD,
                         ' '||L_SHP.VSSL_ARBC_NAME L_SHP_VSSL_ARBC_NAME, L_SHP.NTLY_CTRY_CD NTLY_CTRY_CD,
                         ' '||L_SHAG.AGNT_ARBC_NAME L_SHAG_AGNT_ARBC_NAME, ' '||L_PT.PKG_TYPE_DESC L_PT_PKG_TYPE_DESC,
                         VC.CNTNR_MRK CNTNR_MRK, SGT.MARK_REQ MARK_REQ, VM.VYG_NBR VYG_NBR, VM.ARRVL_DT ARRVL_DT,
                         VM.UNLD_DT VM_UNLD_DT, ' '||BO.OWNER_NAME OWNER_NAME, VBI.ITEM_SEQ ITEM_SEQ2,
                         ' '||VBI.ITEM_GDS_DESC ITEM_GDS_DESC, VBI.ITEM_MARK ITEM_MARK, VBI.ACTL_QTY ACTL_QTY,
                         VBI.ACTL_WGT ACTL_WGT"""
SPSS8415_FROM = r"""BL_OWNERS BO, PKG_TYPES L_PT, SHIPS L_SHP, SHPG_AGNTS L_SHAG, VSSL_MFSTS VM, VSSL_BLS VB,
                         VSSL_CNTNRS VC, VSSL_BL_ITEMS VBI, SEA_GOODS_TYPES SGT"""
SPSS8415_DO_SELECT = r"""
                        SELECT SDI.PORT_CD, SDI.SHPG_AGNT_NBR, SDI.DO_NBR, SDI.DO_ISS_DT%s
                          INTO v_do_port_cd, v_do_shpg_agnt_nbr, v_do_nbr, v_do_iss_dt%s
                          FROM SEA_DLVY_ITEMS SDI, SEA_DLVY_ORDERS SDO%s
                         WHERE SDI.MFST_PORT_CD = v_p_curr_port_cd AND SDI.MFST_TYPE = 1
                           AND SDI.MFST_NBR = q.VM_MFST_NBR AND SDI.MFST_DT = q.VM_MFST_DT
                           AND SDI.BL_SEQ = q.BL_SEQ22 AND SDI.ITEM_SEQ = q.ITEM_SEQ2
                           AND SDI.PORT_CD = SDO.PORT_CD AND SDI.SHPG_AGNT_NBR = SDO.SHPG_AGNT_NBR
                           AND SDI.DO_NBR = SDO.DO_NBR AND SDI.DO_ISS_DT = SDO.DO_ISS_DT%s;"""
SPSS8415_DCLTN_COLS = (', DC.DCLTN_NBR, DC.LIC_NBR, DS.DCLTN_STA_DESC, DC.DCLTN_DT',
                       ', v_dcltn_isn, v_lic_nbr, v_dcltn_status, v_dcltn_dt', ', DECLARATIONS DC, DCLTN_STATUS DS')
SPSS8415 = dict(
    name='SPSS8415', folder='SPSS8415', file='SPSS8415.xml', date='2026-12-10',
    query='Q_1 (VSSL_BL_ITEMS, VSSL_BLS, VSSL_MFSTS, SHIPS, SHPG_AGNTS, BL_OWNERS (+), PKG_TYPES, SEA_GOODS_TYPES, '
          'VSSL_CNTNRS (+); UNION ALL branch BL_STA_CD 4 with SEA_DLVY_ITEMS / SEA_DLVY_ORDERS) + CF_CG$G_DET_G, '
          'CF_PORT_CNTRCTR_NM, CF_MAF_PORT_CNTRCTR_NM, CF_SHIP_CTRY_NM',
    title='تقرير مختصر عن البوالص المفتحات بالجمرك',
    caller='page 8415 through SPSS8415.PRINT_SPSS8415_ARD (ardpdf link; plsql/SPSS8415/spss8415_body.sql).',
    params=[('P_CURR_PORT_CD', 'الجمرك (NVL(P_PORT_CD, P_CURR_PORT_CD) في الشاشة)'),
            ('P_STA_CD', 'البوالص المطلوبة 1..6 (بدل الـ lexicals P_STA_CD1 / P_ADD_WHERE)'),
            ('START_DT', "بداية الفترة هجري 'YYYY-MM-MI'"),
            ('END_DT', "نهاية الفترة هجري 'YYYY-MM-MI'"),
            ('P_MFST_NBR', 'رقم المانفيست (اختياري)'),
            ('P_MFST_DT', "تاريخ المانفيست هجري 'YYYY-MM-MI' (اختياري)"),
            ('P_SHIP_AGENT_NBR', 'وكيل الشحن (اختياري)'),
            ('P_PORT_CONTRACTORS', 'شركة التفريغ (اختياري)'),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير')],
    notes=['الـ lexical &P_STA_CD1 و &P_ADD_WHERE اتحولوا لفروع P_STA_CD بـ binds (من غير SQL ديناميكي)، نفس الشروط اللي '
           'كانت الشاشة بتبعتها؛ الـ UNION ALL بتاع الـ RDF زي ما هو (فرع BL_STA_CD 0/1/2 + فرع 4 مع أذونات التسليم).',
           'فرع 4 في الـ RDF: SEA_DLVY_ORDERS.DCLTN_ISN NOT IN (...) يستبعد الأذن اللي من غير بيان (NULL)، فاختيار 5 '
           'مبيطلعش سطور؛ متساب زي الـ RDF والعدّ في الشاشة متوحّد عليه (spec D3 محتاج قرار).',
           'CF_CG$G_DET_G (إذن التسليم / البيان لكل صنف لما BL_STA_CD = 4) و CF_PORT_CNTRCTR_NM اتنفذوا جوه اللوب بنفس '
           'الـ SELECT والـ EXCEPTION WHEN OTHERS؛ CF_MAF_PORT_CNTRCTR_NM و CF_SHIP_CTRY_NM مرة لكل مانفيست.',
           'F_CNTNR_MRK: لما MARK_REQ = 1 بيتكتب ITEM_MARK بدل علامة الحاوية (format trigger).',
           'الترتيب: الـ RDF ORDER BY BL_SEQ22, VM_UNLD_DT, ITEM_SEQ2 مع break على المانفيست؛ هنا المانفيست أولاً.',
           'BeforeReport (ALTER SESSION NLS_DATE_FORMAT) مش لازم: التواريخ بتتكتب بـ TO_CHAR صريح.'],
    decls=impr.PORT_NAME_TRIGGER_DECL,
    layout=['Layout of SPSS8415.rdf (main section landscape, right to left):',
            '  margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name, title P_MODULE_NAME,',
            '           subtitle V_TIT (فى خلال الفترة من تاريخ .. الى تاريخ), footer رقم التقرير / تاريخه هـ / م + page',
            '  G_L_SHP_VSSL_ARBC_NAME (manifest): رقم المانفيست, تاريخها, جنسية الباخرة, تاريخ الوصول, تاريخ التفريغ,',
            '           اسم الباخرة, رقم الرحلة, الوكيل الملاحي, متعهد التفريغ',
            '  CG$G_MAS_G: ' + ', '.join(SPSS8415_ITEM_HEADINGS)],
    formulas=impr.PORT_NAME_TRIGGER,
    vars=r"""        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_p_sta_cd             VARCHAR2 (100) := NVL (TRIM (P_PARAMETER2), '1');
        v_start_dt             DATE := TO_DATE (TRIM (P_PARAMETER3), 'YYYY-MM-MI');
        v_end_dt               DATE := TO_DATE (TRIM (P_PARAMETER4), 'YYYY-MM-MI');
        v_p_mfst_nbr           VARCHAR2 (100) := TRIM (P_PARAMETER5);
        v_p_mfst_dt            DATE := TO_DATE (TRIM (P_PARAMETER6), 'YYYY-MM-MI');
        v_p_ship_agent_nbr     VARCHAR2 (100) := TRIM (P_PARAMETER7);
        v_p_port_contractors   VARCHAR2 (100) := TRIM (P_PARAMETER8);
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER9;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER10;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_tit                  VARCHAR2 (200);   -- V_TIT
        v_prev_mfst            VARCHAR2 (4000);  -- G_L_SHP_VSSL_ARBC_NAME اللي فات (break)
        v_ctry_name            VARCHAR2 (100);   -- CF_SHIP_CTRY_NM
        v_mfst_contractors     VARCHAR2 (2000);  -- CF_MAF_PORT_CNTRCTR_NM
        v_do_port_cd           VARCHAR2 (100);   -- placeholders of CF_CG$G_DET_G
        v_do_shpg_agnt_nbr     VARCHAR2 (100);
        v_do_nbr               VARCHAR2 (100);
        v_do_iss_dt            DATE;
        v_dcltn_isn            VARCHAR2 (100);
        v_lic_nbr              VARCHAR2 (100);
        v_dcltn_status         VARCHAR2 (4000);
        v_dcltn_dt             DATE;
        v_do_contractor        VARCHAR2 (100);   -- CF_PORT_CNTRCTR_NM
""",
    init=r"""
        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        -- V_TIT
        IF v_start_dt IS NOT NULL THEN
            v_tit := ' فى خلال الفترة من تاريخ ' || TO_CHAR (v_start_dt, 'MI-MM-YYYY') || ' الى تاريخ ' || TO_CHAR (v_end_dt, 'MI-MM-YYYY');
        END IF;
""",
    header=impr.standard_header(subtitle='v_tit'),
    data=r"""
        -- Q_1 من الـ RDF، نفس الـ FROM / WHERE والـ UNION ALL؛ &P_STA_CD1 / &P_ADD_WHERE = فروع v_p_sta_cd
        FOR q IN (SELECT """ + SPSS8415_COLUMNS + r"""
                    FROM """ + SPSS8415_FROM + r"""
                   WHERE VB.BL_STA_CD IN (0, 1, 2) AND
                         """ + SPSS8415_COMMON_WHERE + r"""
                  UNION ALL
                  SELECT """ + SPSS8415_COLUMNS + r"""
                    FROM """ + SPSS8415_FROM + r""", SEA_DLVY_ITEMS, SEA_DLVY_ORDERS
                   WHERE """ + SPSS8415_COMMON_WHERE + r""" AND
                         SEA_DLVY_ITEMS.PORT_CD = SEA_DLVY_ORDERS.PORT_CD AND
                         SEA_DLVY_ITEMS.SHPG_AGNT_NBR = SEA_DLVY_ORDERS.SHPG_AGNT_NBR AND
                         SEA_DLVY_ITEMS.DO_NBR = SEA_DLVY_ORDERS.DO_NBR AND
                         SEA_DLVY_ITEMS.DO_ISS_DT = SEA_DLVY_ORDERS.DO_ISS_DT AND
                         SEA_DLVY_ITEMS.MFST_PORT_CD = VBI.PORT_CD AND
                         SEA_DLVY_ITEMS.MFST_TYPE = VBI.MFST_TYPE AND
                         SEA_DLVY_ITEMS.MFST_NBR = VBI.MFST_NBR AND
                         SEA_DLVY_ITEMS.MFST_DT = VBI.MFST_DT AND
                         SEA_DLVY_ITEMS.BL_SEQ = VBI.BL_SEQ AND
                         SEA_DLVY_ITEMS.ITEM_SEQ = VBI.ITEM_SEQ AND
                         SEA_DLVY_ORDERS.DCLTN_ISN NOT IN (SELECT DECLARATIONS.DCLTN_ISN FROM DECLARATIONS
                                                            WHERE DCLTN_STA_CD = 9) AND   -- as the RDF (spec D3)
                         VB.BL_STA_CD IN (4)
                   ORDER BY 4, 3, 5, 18)
        LOOP
            -- G_L_SHP_VSSL_ARBC_NAME: break on the manifest
            IF v_prev_mfst IS NULL OR v_prev_mfst <> q.VM_MFST_NBR || '|' || TO_CHAR (q.VM_MFST_DT, 'YYYYMMDDHH24MISS') THEN
                IF v_prev_mfst IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_mfst := q.VM_MFST_NBR || '|' || TO_CHAR (q.VM_MFST_DT, 'YYYYMMDDHH24MISS');
                -- CF_SHIP_CTRY_NM
                BEGIN
                    SELECT CRTY_ARBC_NAME INTO v_ctry_name FROM COUNTRIES WHERE CTRY_CD = q.NTLY_CTRY_CD;
                EXCEPTION
                    WHEN OTHERS THEN v_ctry_name := NULL;
                END;
                -- CF_MAF_PORT_CNTRCTR_NM: contractors of the manifest joined by '- '
                v_mfst_contractors := NULL;
                FOR c IN (SELECT PC.PORT_CNTRCTR_ANAME
                            FROM PORT_CONTRACTORS PC, MFST_PCS
                           WHERE MFST_PCS.PORT_CD = q.VM_PORT_CD AND MFST_PCS.MFST_TYPE = q.VM_MFST_TYPE
                             AND MFST_PCS.MFST_NBR = q.VM_MFST_NBR AND MFST_PCS.MFST_DT = q.VM_MFST_DT
                             AND PC.PORT_CNTRCTR_CD = MFST_PCS.PORT_CNTRCTR_CD)
                LOOP
                    v_mfst_contractors := CASE WHEN v_mfst_contractors IS NULL THEN c.PORT_CNTRCTR_ANAME
                                               ELSE v_mfst_contractors || '- ' || c.PORT_CNTRCTR_ANAME END;
                END LOOP;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:1px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('رقم المانفيست :', q.VM_MFST_NBR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخها :', TO_CHAR (q.VM_MFST_DT, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('جنسية الباخرة :', v_ctry_name) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ الوصول :', TO_CHAR (q.ARRVL_DT, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ التفريغ :', TO_CHAR (q.VM_UNLD_DT, 'MI-MM-YYYY')) || '</td></tr><tr><td colspan="2">'
                                         || LABEL_VALUE ('اسم الباخرة :', q.L_SHP_VSSL_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('رقم الرحلة :', q.VYG_NBR) || '</td><td>'
                                         || LABEL_VALUE ('الوكيل الملاحي :', q.L_SHAG_AGNT_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('متعهد التفريغ :', v_mfst_contractors)
                                         || '</td></tr></tbody></table>');
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>""" + '</th><th>'.join(SPSS8415_ITEM_HEADINGS) + r"""</th></tr></thead><tbody>');
            END IF;
            -- CF_CG$G_DET_G: delivery order / declaration of the item (BL_STA_CD 4 only)
            v_do_port_cd := NULL; v_do_shpg_agnt_nbr := NULL; v_do_nbr := NULL; v_do_iss_dt := NULL;
            v_dcltn_isn := NULL; v_lic_nbr := NULL; v_dcltn_status := NULL; v_dcltn_dt := NULL;
            IF q.BL_STA_CD = 4 THEN
                BEGIN
                    IF v_p_sta_cd = '5' THEN""" + SPSS8415_DO_SELECT % ('', '', '', '') + r"""
                    ELSIF v_p_sta_cd = '6' THEN""" + SPSS8415_DO_SELECT % (SPSS8415_DCLTN_COLS + (
        '\n                           AND SDO.PORT_CD = DC.PORT_CD AND SDO.DCLTN_ISN = DC.DCLTN_ISN'
        '\n                           AND DC.DCLTN_TYPE_CD = DS.DCLTN_TYPE_CD AND DC.DCLTN_STA_CD = DS.DCLTN_STA_CD',)) + r"""
                    ELSE""" + SPSS8415_DO_SELECT % (SPSS8415_DCLTN_COLS + (
        '\n                           AND SDO.PORT_CD = DC.PORT_CD (+) AND SDO.DCLTN_ISN = DC.DCLTN_ISN (+)'
        '\n                           AND DC.DCLTN_TYPE_CD = DS.DCLTN_TYPE_CD (+) AND DC.DCLTN_STA_CD = DS.DCLTN_STA_CD (+)',)) + r"""
                    END IF;
                EXCEPTION
                    WHEN OTHERS THEN   -- RDF: WHEN OTHERS THEN return(1) - the cells stay empty
                        v_do_port_cd := NULL; v_do_shpg_agnt_nbr := NULL; v_do_nbr := NULL; v_do_iss_dt := NULL;
                        v_dcltn_isn := NULL; v_lic_nbr := NULL; v_dcltn_status := NULL; v_dcltn_dt := NULL;
                END;
            END IF;
            -- CF_PORT_CNTRCTR_NM: contractor of the delivery order
            v_do_contractor := NULL;
            IF v_do_nbr IS NOT NULL THEN
                BEGIN
                    SELECT PC.PORT_CNTRCTR_ANAME
                      INTO v_do_contractor
                      FROM PORT_CONTRACTORS PC, SEA_DLVY_ORDERS SDO
                     WHERE SDO.PORT_CD = v_do_port_cd AND SDO.SHPG_AGNT_NBR = v_do_shpg_agnt_nbr
                       AND SDO.DO_NBR = v_do_nbr AND SDO.DO_ISS_DT = v_do_iss_dt
                       AND PC.PORT_CNTRCTR_CD = SDO.PORT_CNTRCTR_CD;
                EXCEPTION
                    WHEN NO_DATA_FOUND THEN v_do_contractor := NULL;
                END;
            END IF;
            -- CG$G_MAS_G: one item (F_CNTNR_MRK shows ITEM_MARK when MARK_REQ = 1)
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (CASE WHEN q.MARK_REQ = 1 THEN q.ITEM_MARK ELSE q.CNTNR_MRK END)
                                     || HTML_CELL (q.ITEM_GDS_DESC, 'text-align:right;') || HTML_CELL (q.ACTL_QTY)
                                     || HTML_CELL (q.L_PT_PKG_TYPE_DESC, 'text-align:right;')
                                     || HTML_CELL (q.OWNER_NAME, 'text-align:right;') || HTML_CELL (q.ACTL_WGT)
                                     || HTML_CELL (q.BL_NBR) || HTML_CELL (q.L_SHAG_AGNT_ARBC_NAME, 'text-align:right;')
                                     || HTML_CELL (v_do_nbr) || HTML_CELL (TO_CHAR (v_do_iss_dt, 'MI-MM-YYYY'))
                                     || HTML_CELL (v_dcltn_isn) || HTML_CELL (TO_CHAR (v_dcltn_dt, 'MI-MM-YYYY'))
                                     || HTML_CELL (v_dcltn_status, 'text-align:right;')
                                     || HTML_CELL (v_do_contractor, 'text-align:right;') || '</tr>');
        END LOOP;
        IF v_prev_mfst IS NOT NULL THEN
            dbms_lob.append (retVal, '</tbody></table>');
        END IF;
""")

# ----------------------------------------------------------------------------- spss8416 (report screen SPSS8416)
# Short report of the open BLs at customs (one flat table, group CG$G_MAS_G = one line per item, with the delivery
# order / declaration of formula CF_CG$G_DET_G). The RDF lexicals &P_STA_CD1 / &P_ADD_WHERE are commented out: the
# status list of the screen reaches only CF_CG$G_DET_G (spec D2). No manifest / contractor / agent filter.
SPSS8416_ITEM_HEADINGS = ('رقم الحاوية', 'المالك', 'مانفيست الباخرة', 'تاريخ المانفيست', 'مسلسل البوليصة',
                          'رقم البوليصة', 'نوع البضاعة', 'رمز الوكيل', 'تاريخ التفريغ', 'اذن التسليم', 'تاريخ الأذن',
                          'رقم البيان', 'تاريخ البيان', 'حالة البيان')
SPSS8416_COMMON_WHERE = r"""VB.PORT_CD = v_p_curr_port_cd AND
                         VB.MFST_TYPE = 1 AND
                         TO_CHAR (VB.BL_UNLD_DT, 'RRRR-MM-MI') >= TO_CHAR (v_start_dt, 'RRRR-MM-MI') AND
                         TO_CHAR (VB.BL_UNLD_DT, 'RRRR-MM-MI') <= TO_CHAR (v_end_dt, 'RRRR-MM-MI') AND
                         VB.STRG_LOC_CD NOT IN (3, 4, 5) AND
                         (VB.MFST_NBR = v_p_mfst_nbr OR v_p_mfst_nbr IS NULL) AND
                         (TO_CHAR (VB.MFST_DT, 'YYYY-MM-MI') = TO_CHAR (v_p_mfst_dt, 'YYYY-MM-MI') OR v_p_mfst_dt IS NULL) AND
                         VB.PORT_CD = VBI.PORT_CD AND VB.MFST_TYPE = VBI.MFST_TYPE AND VB.MFST_NBR = VBI.MFST_NBR AND
                         VB.MFST_DT = VBI.MFST_DT AND VB.BL_SEQ = VBI.BL_SEQ AND
                         VB.PORT_CD = VM.PORT_CD AND VB.MFST_TYPE = VM.MFST_TYPE AND VB.MFST_NBR = VM.MFST_NBR AND
                         VB.MFST_DT = VM.MFST_DT AND
                         VB.PORT_CD = BO.PORT_CD (+) AND VB.MFST_TYPE = BO.MFST_TYPE (+) AND VB.MFST_NBR = BO.MFST_NBR (+) AND
                         VB.MFST_DT = BO.MFST_DT (+) AND VB.OWNER_NBR = BO.OWNER_NBR (+) AND
                         VBI.PORT_CD = VC.PORT_CD (+) AND VBI.MFST_TYPE = VC.MFST_TYPE (+) AND VBI.MFST_NBR = VC.MFST_NBR (+) AND
                         VBI.MFST_DT = VC.MFST_DT (+) AND VBI.CNTNR_SEQ = VC.CNTNR_SEQ (+) AND
                         VBI.PKG_TYPE_CD = L_PT.PKG_TYPE_CD AND
                         VBI.GDS_TYPE_CD = SGT.GDS_TYPE_CD AND
                         VM.SHPG_AGNT_NBR = L_SHAG.SHPG_AGNT_NBR AND
                         VM.PORT_CD = L_SHP.PORT_CD AND
                         VM.SHIP_CD = L_SHP.SHIP_CD"""
SPSS8416_COLUMNS = r"""VB.MFST_NBR MFST_NBR22, VB.MFST_DT MFST_DT22, L_SHAG.SHPG_AGNT_NBR SHPG_AGNT_NBR,
                         VM.UNLD_DT VM_UNLD_DT, VB.BL_SEQ BL_SEQ22, VB.BL_NBR BL_NBR, ' '||BO.OWNER_NAME OWNER_NAME,
                         VBI.ITEM_SEQ ITEM_SEQ2, ' '||VBI.ITEM_GDS_DESC ITEM_GDS_DESC, VC.CNTNR_MRK CNTNR_MRK,
                         VBI.ITEM_MARK ITEM_MARK, VB.BL_STA_CD BL_STA_CD, SGT.MARK_REQ MARK_REQ"""
SPSS8416_DO_SELECT = SPSS8415_DO_SELECT.replace('q.VM_MFST_NBR', 'q.MFST_NBR22').replace('q.VM_MFST_DT', 'q.MFST_DT22')
SPSS8416 = dict(
    name='SPSS8416', folder='SPSS8416', file='SPSS8416.xml', date='2026-12-13',
    query='CG$Q_DLVRD_ITEMS (VSSL_BL_ITEMS, VSSL_BLS, VSSL_MFSTS, SHIPS, SHPG_AGNTS, BL_OWNERS (+), PKG_TYPES, '
          'SEA_GOODS_TYPES, VSSL_CNTNRS (+); UNION ALL branch BL_STA_CD 4 with SEA_DLVY_ITEMS / SEA_DLVY_ORDERS) + '
          'CF_CG$G_DET_G',
    title='تقرير مختصر عن البوالص المفتحات بالجمرك',
    caller='page 8416 through SPSS8416.PRINT_SPSS8416_ARD (ardpdf link; plsql/SPSS8416/spss8416_body.sql).',
    params=[('P_CURR_PORT_CD', 'الجمرك (NVL(P_PORT_CD, P_CURR_PORT_CD) في الشاشة)'),
            ('P_STA_CD', 'البوالص المطلوبة 1..6 (بيأثر على إذن التسليم / البيان بس - CF_CG$G_DET_G)'),
            ('START_DT', "بداية الفترة هجري 'YYYY-MM-MI'"),
            ('END_DT', "نهاية الفترة هجري 'YYYY-MM-MI'"),
            ('P_MFST_NBR', 'رقم المانفيست (اختياري)'),
            ('P_MFST_DT', "تاريخ المانفيست هجري 'YYYY-MM-MI' (اختياري)"),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير')],
    notes=['الـ lexical &P_STA_CD1 و &P_ADD_WHERE متعلّقين (comment) في الـ RDF: الحالة مش بتفلتر السطور، الـ UNION ALL '
           'زي ما هو (فرع BL_STA_CD 0/1/2 + فرع 4 مع أذونات التسليم) - spec D2.',
           'فرع 4: SEA_DLVY_ORDERS.DCLTN_ISN NOT IN (بيانات ملغاة 9 للجمرك، نوع 1/2) يستبعد الأذن اللي من غير بيان '
           '(NULL)؛ متساب زي الـ RDF والعدّ في الشاشة متوحّد عليه (spec D3).',
           'CF_CG$G_DET_G (إذن التسليم / البيان لكل صنف لما BL_STA_CD = 4، الفرع حسب P_STA_CD) اتنفذ جوه اللوب بنفس '
           'الـ SELECT والـ EXCEPTION WHEN OTHERS.',
           'F_CNTNR_MRK: لما MARK_REQ = 1 بيتكتب ITEM_MARK بدل علامة الحاوية (format trigger).',
           'الترتيب: الـ ORDER BY متعلّق في الـ RDF؛ هنا مرتب بتاريخ التفريغ ثم المانفيست والبوليصة والصنف (spec D6).',
           'BeforeReport (ALTER SESSION NLS_DATE_FORMAT) مش لازم: التواريخ بتتكتب بـ TO_CHAR صريح.'],
    decls=impr.PORT_NAME_TRIGGER_DECL,
    layout=['Layout of SPSS8416.rdf (main section landscape, right to left):',
            '  margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name, title P_MODULE_NAME,',
            '           subtitle V_TIT (من تاريخ .. الى تاريخ), footer رقم التقرير / تاريخه هـ / م + page',
            '  CG$G_MAS_G: ' + ', '.join(SPSS8416_ITEM_HEADINGS)],
    formulas=impr.PORT_NAME_TRIGGER,
    vars=r"""        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_p_sta_cd             VARCHAR2 (100) := NVL (TRIM (P_PARAMETER2), '1');
        v_start_dt             DATE := TO_DATE (TRIM (P_PARAMETER3), 'YYYY-MM-MI');
        v_end_dt               DATE := TO_DATE (TRIM (P_PARAMETER4), 'YYYY-MM-MI');
        v_p_mfst_nbr           VARCHAR2 (100) := TRIM (P_PARAMETER5);
        v_p_mfst_dt            DATE := TO_DATE (TRIM (P_PARAMETER6), 'YYYY-MM-MI');
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER7;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER8;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_tit                  VARCHAR2 (200);   -- V_TIT
        v_do_port_cd           VARCHAR2 (100);   -- placeholders of CF_CG$G_DET_G
        v_do_shpg_agnt_nbr     VARCHAR2 (100);
        v_do_nbr               VARCHAR2 (100);
        v_do_iss_dt            DATE;
        v_dcltn_isn            VARCHAR2 (100);
        v_lic_nbr              VARCHAR2 (100);
        v_dcltn_status         VARCHAR2 (4000);
        v_dcltn_dt             DATE;
""",
    init=r"""
        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        -- V_TIT
        IF v_start_dt IS NOT NULL THEN
            v_tit := ' من تاريخ ' || TO_CHAR (v_start_dt, 'MI-MM-YYYY') || ' الى تاريخ ' || TO_CHAR (v_end_dt, 'MI-MM-YYYY');
        END IF;
""",
    header=impr.standard_header(subtitle='v_tit'),
    data=r"""
        dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>""" + '</th><th>'.join(SPSS8416_ITEM_HEADINGS) + r"""</th></tr></thead><tbody>');
        -- CG$Q_DLVRD_ITEMS من الـ RDF، نفس الـ FROM / WHERE والـ UNION ALL (الـ lexicals متعلّقة في الـ RDF)
        FOR q IN (SELECT """ + SPSS8416_COLUMNS + r"""
                    FROM """ + SPSS8415_FROM + r"""
                   WHERE """ + SPSS8416_COMMON_WHERE + r""" AND
                         VB.BL_STA_CD IN (0, 1, 2)
                  UNION ALL
                  SELECT """ + SPSS8416_COLUMNS + r"""
                    FROM """ + SPSS8415_FROM + r""", SEA_DLVY_ITEMS, SEA_DLVY_ORDERS
                   WHERE """ + SPSS8416_COMMON_WHERE + r""" AND
                         SEA_DLVY_ITEMS.PORT_CD = SEA_DLVY_ORDERS.PORT_CD AND
                         SEA_DLVY_ITEMS.SHPG_AGNT_NBR = SEA_DLVY_ORDERS.SHPG_AGNT_NBR AND
                         SEA_DLVY_ITEMS.DO_NBR = SEA_DLVY_ORDERS.DO_NBR AND
                         SEA_DLVY_ITEMS.DO_ISS_DT = SEA_DLVY_ORDERS.DO_ISS_DT AND
                         SEA_DLVY_ITEMS.MFST_PORT_CD = VBI.PORT_CD AND
                         SEA_DLVY_ITEMS.MFST_TYPE = VBI.MFST_TYPE AND
                         SEA_DLVY_ITEMS.MFST_NBR = VBI.MFST_NBR AND
                         SEA_DLVY_ITEMS.MFST_DT = VBI.MFST_DT AND
                         SEA_DLVY_ITEMS.BL_SEQ = VBI.BL_SEQ AND
                         SEA_DLVY_ITEMS.ITEM_SEQ = VBI.ITEM_SEQ AND
                         SEA_DLVY_ORDERS.DCLTN_ISN NOT IN (SELECT DECLARATIONS.DCLTN_ISN FROM DECLARATIONS
                                                            WHERE DCLTN_STA_CD = 9 AND PORT_CD = v_p_curr_port_cd
                                                              AND DCLTN_TYPE_CD IN (1, 2)) AND   -- as the RDF (spec D3)
                         VB.BL_STA_CD IN (4)
                   ORDER BY 4, 1, 2, 5, 8)
        LOOP
            -- CF_CG$G_DET_G: delivery order / declaration of the item (BL_STA_CD 4 only)
            v_do_port_cd := NULL; v_do_shpg_agnt_nbr := NULL; v_do_nbr := NULL; v_do_iss_dt := NULL;
            v_dcltn_isn := NULL; v_lic_nbr := NULL; v_dcltn_status := NULL; v_dcltn_dt := NULL;
            IF q.BL_STA_CD = 4 THEN
                BEGIN
                    IF v_p_sta_cd = '5' THEN""" + SPSS8416_DO_SELECT % ('', '', '', '') + r"""
                    ELSIF v_p_sta_cd = '6' THEN""" + SPSS8416_DO_SELECT % (SPSS8415_DCLTN_COLS + (
        '\n                           AND SDO.PORT_CD = DC.PORT_CD AND SDO.DCLTN_ISN = DC.DCLTN_ISN'
        '\n                           AND DC.DCLTN_TYPE_CD = DS.DCLTN_TYPE_CD AND DC.DCLTN_STA_CD = DS.DCLTN_STA_CD',)) + r"""
                    ELSE""" + SPSS8416_DO_SELECT % (SPSS8415_DCLTN_COLS + (
        '\n                           AND SDO.PORT_CD = DC.PORT_CD (+) AND SDO.DCLTN_ISN = DC.DCLTN_ISN (+)'
        '\n                           AND DC.DCLTN_TYPE_CD = DS.DCLTN_TYPE_CD (+) AND DC.DCLTN_STA_CD = DS.DCLTN_STA_CD (+)',)) + r"""
                    END IF;
                EXCEPTION
                    WHEN OTHERS THEN   -- RDF: WHEN OTHERS THEN return(1) - the cells stay empty
                        v_do_port_cd := NULL; v_do_shpg_agnt_nbr := NULL; v_do_nbr := NULL; v_do_iss_dt := NULL;
                        v_dcltn_isn := NULL; v_lic_nbr := NULL; v_dcltn_status := NULL; v_dcltn_dt := NULL;
                END;
            END IF;
            -- CG$G_MAS_G: one item (F_CNTNR_MRK shows ITEM_MARK when MARK_REQ = 1)
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (CASE WHEN q.MARK_REQ = 1 THEN q.ITEM_MARK ELSE q.CNTNR_MRK END)
                                     || HTML_CELL (q.OWNER_NAME, 'text-align:right;') || HTML_CELL (q.MFST_NBR22)
                                     || HTML_CELL (TO_CHAR (q.MFST_DT22, 'MI-MM-YYYY')) || HTML_CELL (q.BL_SEQ22)
                                     || HTML_CELL (q.BL_NBR) || HTML_CELL (q.ITEM_GDS_DESC, 'text-align:right;')
                                     || HTML_CELL (q.SHPG_AGNT_NBR) || HTML_CELL (TO_CHAR (q.VM_UNLD_DT, 'MI-MM-YYYY'))
                                     || HTML_CELL (v_do_nbr) || HTML_CELL (TO_CHAR (v_do_iss_dt, 'MI-MM-YYYY'))
                                     || HTML_CELL (v_dcltn_isn) || HTML_CELL (TO_CHAR (v_dcltn_dt, 'MI-MM-YYYY'))
                                     || HTML_CELL (v_dcltn_status, 'text-align:right;') || '</tr>');
        END LOOP;
        dbms_lob.append (retVal, '</tbody></table>');
""")

# ----------------------------------------------------------------------------- spss8417 (report screen SPSS8417)
# Statistical report of the open BLs at customs. The form calls SPSS8415_MOSTAFA3.REP, which is not in the repository
# (spec D1): rebuilt from the count query of PU CHECK_VAL - one line per shipping agent with the number of BLs per
# status group and the total, grand total at the end.
SPSS8417_HEADINGS = ('م', 'رمز الوكيل', 'اسم الوكيل', 'مفتحة (0 / 1 / 2)', 'لها إذن تسليم (4)', 'أخرى (21 / 22 / 24)',
                     'إجمالي البوالص')
SPSS8417 = dict(
    name='SPSS8417', folder='SPSS8417', file='SPSS8415_MOSTAFA3.REP (missing)', date='2026-12-13',
    query='PU CHECK_VAL of SPSS8417.fmb (VSSL_MFSTS, VSSL_BLS) grouped by shipping agent + SHPG_AGNTS (+)',
    title='تقرير إحصائي عن البوالص المفتحات بالجمرك',
    caller='page 8417 through SPSS8417.PRINT_SPSS8417_ARD (ardpdf link; plsql/SPSS8417/spss8417_body.sql).',
    params=[('P_CURR_PORT_CD', 'الجمرك (NVL(P_PORT_CD, P_CURR_PORT_CD) في الشاشة)'),
            ('START_DT', "بداية الفترة هجري 'YYYY-MM-MI'"),
            ('END_DT', "نهاية الفترة هجري 'YYYY-MM-MI'"),
            ('P_SHPG_AGNT_NBR', 'وكيل الشحن (اختياري)'),
            ('P_SHMNT_AGNT_NAME', 'اسم وكيل الشحن'),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير')],
    notes=['ملف التقرير SPSS8415_MOSTAFA3.REP مش موجود في المستودع: التقرير مبني من استعلام العدّ في CHECK_VAL '
           '(نفس الـ FROM / WHERE) ومجمّع بالوكيل - spec D1 يحتاج قرار.',
           'الفترة على اليوم: TRUNC(BL_UNLD_DT) BETWEEN البداية والنهاية (spec D4).',
           'BeforeReport مش لازم: التواريخ بتتكتب بـ TO_CHAR صريح.'],
    decls=impr.PORT_NAME_TRIGGER_DECL,
    layout=['Layout (no RDF - spec D1), landscape, right to left:',
            '  margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name, title P_MODULE_NAME,',
            '           subtitle V_TIT (من تاريخ .. الى تاريخ [ - الوكيل])',
            '  body   : ' + ', '.join(SPSS8417_HEADINGS) + '; الإجمالي'],
    formulas=impr.PORT_NAME_TRIGGER,
    vars=r"""        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_start_dt             DATE := TO_DATE (TRIM (P_PARAMETER2), 'YYYY-MM-MI');
        v_end_dt               DATE := TO_DATE (TRIM (P_PARAMETER3), 'YYYY-MM-MI');
        v_p_shpg_agnt_nbr      VARCHAR2 (100) := TRIM (P_PARAMETER4);
        v_p_shmnt_agnt_name    VARCHAR2 (4000) := P_PARAMETER5;
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER6;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER7;
        v_port_name            VARCHAR2 (100);
        v_tit                  VARCHAR2 (400);
        v_serial               PLS_INTEGER := 0;
        v_total_open           NUMBER := 0;
        v_total_do             NUMBER := 0;
        v_total_other          NUMBER := 0;
        v_total_all            NUMBER := 0;
""",
    init=r"""
        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        IF v_start_dt IS NOT NULL THEN
            v_tit := ' من تاريخ ' || TO_CHAR (v_start_dt, 'MI-MM-YYYY') || ' الى تاريخ ' || TO_CHAR (v_end_dt, 'MI-MM-YYYY');
        END IF;
        IF v_p_shpg_agnt_nbr IS NOT NULL THEN
            v_tit := v_tit || ' - الوكيل ' || v_p_shpg_agnt_nbr || ' ' || v_p_shmnt_agnt_name;
        END IF;
""",
    header=impr.standard_header(subtitle='v_tit'),
    data=r"""
        dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>""" + '</th><th>'.join(SPSS8417_HEADINGS) + r"""</th></tr></thead><tbody>');
        -- PU CHECK_VAL (same FROM / WHERE), grouped by shipping agent
        FOR q IN (SELECT VB.SHPG_AGNT_NBR SHPG_AGNT_NBR, MAX (SA.AGNT_ARBC_NAME) AGNT_ARBC_NAME,
                         SUM (CASE WHEN VB.BL_STA_CD IN (0, 1, 2) THEN 1 ELSE 0 END) OPEN_COUNT,
                         SUM (CASE WHEN VB.BL_STA_CD = 4 THEN 1 ELSE 0 END) DO_COUNT,
                         SUM (CASE WHEN VB.BL_STA_CD IN (21, 22, 24) THEN 1 ELSE 0 END) OTHER_COUNT,
                         COUNT (VB.BL_NBR) BL_COUNT
                    FROM VSSL_MFSTS VM, VSSL_BLS VB, SHPG_AGNTS SA
                   WHERE VB.PORT_CD = v_p_curr_port_cd AND
                         VB.MFST_TYPE = 1 AND
                         TRUNC (VB.BL_UNLD_DT) BETWEEN v_start_dt AND v_end_dt AND
                         VB.STRG_LOC_CD NOT IN (3, 4, 5) AND
                         VB.BL_STA_CD IN (0, 1, 2, 4, 21, 22, 24) AND
                         VB.PORT_CD = VM.PORT_CD AND
                         VB.MFST_TYPE = VM.MFST_TYPE AND
                         VB.MFST_NBR = VM.MFST_NBR AND
                         VB.MFST_DT = VM.MFST_DT AND
                         (TO_CHAR (VB.SHPG_AGNT_NBR) = v_p_shpg_agnt_nbr OR v_p_shpg_agnt_nbr IS NULL) AND
                         VB.SHPG_AGNT_NBR = SA.SHPG_AGNT_NBR (+)
                   GROUP BY VB.SHPG_AGNT_NBR
                   ORDER BY VB.SHPG_AGNT_NBR)
        LOOP
            v_serial := v_serial + 1;
            v_total_open := v_total_open + q.OPEN_COUNT;
            v_total_do := v_total_do + q.DO_COUNT;
            v_total_other := v_total_other + q.OTHER_COUNT;
            v_total_all := v_total_all + q.BL_COUNT;
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (v_serial) || HTML_CELL (q.SHPG_AGNT_NBR)
                                     || HTML_CELL (q.AGNT_ARBC_NAME, 'text-align:right;') || HTML_CELL (q.OPEN_COUNT)
                                     || HTML_CELL (q.DO_COUNT) || HTML_CELL (q.OTHER_COUNT) || HTML_CELL (q.BL_COUNT)
                                     || '</tr>');
        END LOOP;
        dbms_lob.append (retVal, '<tr style="font-weight:bold;">' || HTML_CELL ('') || HTML_CELL ('')
                                 || HTML_CELL ('الإجمالي', 'text-align:right;') || HTML_CELL (v_total_open)
                                 || HTML_CELL (v_total_do) || HTML_CELL (v_total_other) || HTML_CELL (v_total_all)
                                 || '</tr>');
        dbms_lob.append (retVal, '</tbody></table>');
""")


# ----------------------------------------------------------------------------- spss8421 (report screen SPSS8421)
# BLs of one transfer voyage by BL status: groups CG$G_MAS_G (voyage letter) -> G_MFST_NBR22 (vessel manifest) ->
# G_OWNER_NBR (BL) -> CG$G_DET_G (items, with the delivery order / declaration of formula CF_CG$G_DET_G). The lexicals
# &P_STA_CD1 / &P_ADD_WHERE built by PU CHECK_VAL are written as bind conditions on P_STA_CD (same predicate as
# SPSS8421.bl_count). Labels read from the XML as WINDOWS-1256.
SPSS8421_ITEM_HEADINGS = ('م', 'وصف الصنف', 'م.الحاوية', 'علامة الحاوية', 'نوع الحاوية', 'اذن التسليم', 'تاريخ الأذن',
                          'حالة البيان', 'رقم البيان', 'تاريخ البيان', 'رخصة المخلص', 'موقع التخزين', 'العلامة /الشاسيه')
SPSS8421_DET_SELECT = r"""
                        SELECT SEA_DLVY_ITEMS.DO_NBR, SEA_DLVY_ITEMS.DO_ISS_DT%s
                          INTO v_do_nbr, v_do_iss_dt%s
                          FROM SEA_DLVY_ITEMS, SEA_DLVY_ORDERS%s
                         WHERE SEA_DLVY_ITEMS.MFST_PORT_CD = v_p_curr_port_cd2 AND SEA_DLVY_ITEMS.MFST_TYPE = 1 AND
                               SEA_DLVY_ITEMS.MFST_NBR = q.MFST_NBR22 AND SEA_DLVY_ITEMS.MFST_DT = q.MFST_DT22 AND
                               SEA_DLVY_ITEMS.BL_SEQ = q.BL_SEQ22 AND SEA_DLVY_ITEMS.ITEM_SEQ = q.ITEM_SEQ2 AND
                               SEA_DLVY_ITEMS.PORT_CD = SEA_DLVY_ORDERS.PORT_CD AND
                               SEA_DLVY_ITEMS.SHPG_AGNT_NBR = SEA_DLVY_ORDERS.SHPG_AGNT_NBR AND
                               SEA_DLVY_ITEMS.DO_NBR = SEA_DLVY_ORDERS.DO_NBR AND
                               SEA_DLVY_ITEMS.DO_ISS_DT = SEA_DLVY_ORDERS.DO_ISS_DT%s;"""
SPSS8421_DCLTN = (', DECLARATIONS.DCLTN_ISN, LIC_NBR, DCLTN_STA_DESC, DECLARATIONS.DCLTN_DT',
                  ', v_dcltn_isn, v_lic_nbr, v_dcltn_status, v_dcltn_dt', ', DECLARATIONS, DCLTN_STATUS')
SPSS8421 = dict(
    name='SPSS8421', folder='SPSS8421', file='SPSS8421.xml', date='2026-12-13',
    query='Q_1 (SHPMTS_TRNFR_LETRS, SHPMTS_TRNFR_ITEMS, SHPMTS_TRNFR_MFSTS, SD_PORTS x2, CG_REF_CODES x3, COUNTRIES, '
          'FORIEGN_PORTS, BL_OWNERS (+), SHIPS, SHPG_AGNTS (+), VSSL_MFSTS, VSSL_BLS, CNTNR_TYPES (+), VSSL_CNTNRS (+), '
          'VSSL_BL_ITEMS) + &P_STA_CD1 / &P_ADD_WHERE + CF_CG$G_DET_G',
    title='تقرير بوالص تخص وكيل الشحن / مالك على رحلة',
    caller='page 8421 through SPSS8421.PRINT_SPSS8421_ARD (ardpdf link; plsql/SPSS8421/spss8421_body.sql).',
    params=[('P_CURR_PORT_CD2', 'جمرك المصدر للرحلة (P_PORT_CD في الشاشة أو جمرك المستخدم)'),
            ('P_STA_CD', 'البوالص المطلوبة 1..6 (بديل &P_STA_CD1 و &P_ADD_WHERE)'),
            ('P_VYG_NBR', 'رقم الرحلة'),
            ('P_VYG_DT', "تاريخ الرحلة هجري 'YYYY-MM-MI'"),
            ('P_CURR_PORT_CD', 'جمرك المستخدم (اسم الجمرك في الهيدر بس، 99 = فاضي)'),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير')],
    notes=['&P_STA_CD1 و &P_ADD_WHERE (نص SQL بيتبني في CHECK_VAL) اتكتبوا شروط بـ bind على P_STA_CD بنفس القيم: '
           '1 (0,1,21,24) / 2 (2,22) / 3 (الكل) / 4 (0,1,21) / 5 و 6 حالة 24 + EXISTS إذن تسليم بدون بيان / ببيان مش 9.',
           'STM.VYG_DT = :P_VYG_DT اتقارن بـ TO_CHAR (YYYY-MM-MI) زي باقي تقارير الرحلات.',
           'CF_CG$G_DET_G (إذن التسليم / البيان لكل صنف لما BL_STA_CD = 24، الفرع حسب P_STA_CD) اتنفذ جوه اللوب بنفس '
           'الـ SELECT والـ EXCEPTION WHEN OTHERS.',
           'الترتيب: الـ ORDER BY متعلّق في الـ RDF؛ هنا مرتب بمفاتيح الجروبات (الرحلة، المانفيست، البوليصة، الصنف) '
           'عشان الـ breaks - spec D6.',
           'BeforeReport (ALTER SESSION NLS_DATE_FORMAT) مش لازم: التواريخ بتتكتب بـ TO_CHAR صريح.'],
    decls=impr.PORT_NAME_TRIGGER_DECL,
    layout=['Layout of SPSS8421.rdf (landscape, right to left):',
            '  margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name, title P_MODULE_NAME,',
            '           footer رقم التقرير / تاريخه هـ / م + page',
            '  CG$G_MAS_G (voyage): جمرك المصدر, جمرك الوصول, رقم الرحلة, تاريخها, خطاب التحويل, تاريخه, تاريخ الوصول, تاريخ التفريغ',
            '  G_MFST_NBR22 (manifest): رقم المانفيست, لسنة, تاريخ المانفيست, الباخرة, الوكيل الملاحي, رقم الرحلة,',
            '           تاريخ الوصول, تاريخ التفريغ, مانفيست النقل, تاريخ مانفيست النقل',
            '  G_OWNER_NBR (BL): مسلسل بوليصة, الرقم الأصلي, المالك, عدد الأصناف, عدد الحاويات, وزن البوليصة,',
            '           تصنيف الشحنة, بلد الشحن, ميناء الشحن, مرحلة البوليصة',
            '  CG$G_DET_G (items): ' + ', '.join(SPSS8421_ITEM_HEADINGS)],
    formulas=impr.PORT_NAME_TRIGGER,
    vars=r"""        v_p_curr_port_cd2      VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_p_sta_cd             VARCHAR2 (100) := NVL (TRIM (P_PARAMETER2), '1');
        v_p_vyg_nbr            VARCHAR2 (100) := TRIM (P_PARAMETER3);
        v_p_vyg_dt             DATE := TO_DATE (TRIM (P_PARAMETER4), 'YYYY-MM-MI');
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER5);
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER6;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER7;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_prev_vyg             VARCHAR2 (4000);  -- CG$G_MAS_G اللي فات (break)
        v_prev_mfst            VARCHAR2 (4000);  -- G_MFST_NBR22 اللي فات
        v_prev_bl              VARCHAR2 (4000);  -- G_OWNER_NBR اللي فات
        v_key                  VARCHAR2 (4000);
        v_do_nbr               VARCHAR2 (100);   -- placeholders of CF_CG$G_DET_G
        v_do_iss_dt            DATE;
        v_dcltn_isn            VARCHAR2 (100);
        v_lic_nbr              VARCHAR2 (100);
        v_dcltn_status         VARCHAR2 (4000);
        v_dcltn_dt             DATE;
""",
    init="\n        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);\n",
    header=impr.standard_header(),
    data=r"""
        -- Q_1 من الـ RDF، نفس الـ FROM / WHERE + &P_STA_CD1 / &P_ADD_WHERE كشروط على P_STA_CD
        FOR q IN (SELECT STL.VYG_NBR VYG_NBR2, STL.VYG_DT VYG_DT, STL.TRNF_LETR_NBR, STL.LETR_SUB_NBR, STL.TRNF_LETR_DT,
                         STL.VYG_ARVL_DT, STL.VYG_UNLD_DT, STM.VYG_MFST_NBR VYG_MFST_NBR, STM.VYG_MFST_DT VYG_MFST_DT,
                         SDP.PORT_NAME SDP_PORT_NAME, L_SDP.PORT_NAME SDP_PORT_NAME2, VB.MFST_NBR MFST_NBR22,
                         VM.MFST_YEAR VM_MFST_YEAR, VM.VYG_NBR VYG_NBR, L_SHAG.AGNT_ARBC_NAME L_SHAG_AGNT_ARBC_NAME,
                         L_SHP.VSSL_ARBC_NAME L_SHP_VSSL_ARBC_NAME, VB.MFST_DT MFST_DT22, VM.ARRVL_DT ARRVL_DT,
                         VM.UNLD_DT VM_UNLD_DT, VB.BL_SEQ BL_SEQ22, CG1.RV_MEANING SHPMT_TYPE_CDM, VB.BL_NBR BL_NBR,
                         L_CTRY.CRTY_ARBC_NAME L_CTRY_CRTY_ARBC_NAME, L_FP.PORT_ENG_NAME L_FP_PORT_ENG_NAME,
                         CG12.RV_MEANING BL_STG_CDM, BO.OWNER_NAME OWNER_NAME, VB.BL_CNTNRS_QTY BL_CNTNRS_QTY,
                         VB.BL_TOT_KG_WGT BL_TOT_KG_WGT, VBI.ITEM_SEQ ITEM_SEQ2, VBI.ITEM_GDS_DESC ITEM_GDS_DESC,
                         VBI.CNTNR_SEQ CNTNR_SEQ2, VC.CNTNR_MRK CNTNR_MRK, L_CNTT.CNTNR_TYPE L_CNTT_CNTNR_TYPE,
                         CG.RV_MEANING STRG_LOC_CDM, VBI.ITEM_MARK ITEM_MARK, VB.BL_TOT_ITEMS BL_TOT_ITEMS,
                         VB.BL_STA_CD BL_STA_CD
                    FROM SHPMTS_TRNFR_LETRS STL, SHPMTS_TRNFR_ITEMS STI, SHPMTS_TRNFR_MFSTS STM, SD_PORTS SDP,
                         SD_PORTS L_SDP, CG_REF_CODES CG12, CG_REF_CODES CG1, CG_REF_CODES CG, COUNTRIES L_CTRY,
                         FORIEGN_PORTS L_FP, BL_OWNERS BO, SHIPS L_SHP, SHPG_AGNTS L_SHAG, VSSL_MFSTS VM, VSSL_BLS VB,
                         CNTNR_TYPES L_CNTT, VSSL_CNTNRS VC, VSSL_BL_ITEMS VBI
                   WHERE STI.SRCE_PORT_CD = VBI.PORT_CD AND STI.MFST_TYPE = VBI.MFST_TYPE AND
                         STI.VSSL_MFST_NBR = VBI.MFST_NBR AND STI.VSSL_MFST_DT = VBI.MFST_DT AND
                         STI.BL_SEQ = VBI.BL_SEQ AND STI.BL_ITEM_SEQ = VBI.ITEM_SEQ AND
                         STI.SRCE_PORT_CD = STM.SRCE_PORT_CD AND STI.VYG_MFST_NBR = STM.VYG_MFST_NBR AND
                         STI.VYG_MFST_DT = STM.VYG_MFST_DT AND
                         STM.SRCE_PORT_CD = STL.SRCE_PORT_CD AND STM.VYG_NBR = STL.VYG_NBR AND STM.VYG_DT = STL.VYG_DT AND
                         STL.SRCE_PORT_CD = L_SDP.PORT_CD AND STL.DEST_PORT_CD = SDP.PORT_CD AND
                         VB.PORT_CD = VBI.PORT_CD AND VB.MFST_TYPE = VBI.MFST_TYPE AND VB.MFST_NBR = VBI.MFST_NBR AND
                         VB.MFST_DT = VBI.MFST_DT AND VB.BL_SEQ = VBI.BL_SEQ AND
                         VB.PORT_CD = VM.PORT_CD AND VB.MFST_TYPE = VM.MFST_TYPE AND VB.MFST_NBR = VM.MFST_NBR AND
                         VB.MFST_DT = VM.MFST_DT AND
                         VB.PORT_CD = BO.PORT_CD (+) AND VB.MFST_TYPE = BO.MFST_TYPE (+) AND VB.MFST_NBR = BO.MFST_NBR (+) AND
                         VB.MFST_DT = BO.MFST_DT (+) AND VB.OWNER_NBR = BO.OWNER_NBR (+) AND
                         VB.CTRY_CD = L_FP.CTRY_CD AND VB.FRGN_PORT_CD = L_FP.PORT_CD AND
                         VB.FRGN_PORT_TYPE_CD = L_FP.PORT_TYPE_CD AND
                         VBI.PORT_CD = VC.PORT_CD (+) AND VBI.MFST_TYPE = VC.MFST_TYPE (+) AND VBI.MFST_NBR = VC.MFST_NBR (+) AND
                         VBI.MFST_DT = VC.MFST_DT (+) AND VBI.CNTNR_SEQ = VC.CNTNR_SEQ (+) AND
                         VC.CNTNR_TYPE_CD = L_CNTT.CNTNR_TYPE_CD (+) AND
                         VM.SHPG_AGNT_NBR = L_SHAG.SHPG_AGNT_NBR (+) AND
                         VM.PORT_CD = L_SHP.PORT_CD AND VM.SHIP_CD = L_SHP.SHIP_CD AND
                         L_FP.CTRY_CD = L_CTRY.CTRY_CD AND
                         CG.RV_DOMAIN (+) = 'STRG_LOC' AND CG.RV_LOW_VALUE (+) = VBI.STRG_LOC_CD AND
                         CG1.RV_DOMAIN (+) = 'SHPMT_TYPE' AND CG1.RV_LOW_VALUE (+) = VB.SHPMT_TYPE_CD AND
                         CG12.RV_DOMAIN = 'BL_STAGES' AND CG12.RV_LOW_VALUE = VB.BL_STG_CD AND
                         STM.SRCE_PORT_CD = v_p_curr_port_cd2 AND
                         STM.VYG_NBR = v_p_vyg_nbr AND
                         TO_CHAR (STM.VYG_DT, 'YYYY-MM-MI') = TO_CHAR (v_p_vyg_dt, 'YYYY-MM-MI') AND
                         VB.MFST_TYPE = 1 AND
                         -- &P_STA_CD1
                         (   (v_p_sta_cd = '1' AND VB.BL_STA_CD IN (0, 1, 21, 24))
                          OR (v_p_sta_cd = '2' AND VB.BL_STA_CD IN (2, 22))
                          OR (v_p_sta_cd = '3' AND VB.BL_STA_CD IN (0, 1, 21, 24, 2, 22))
                          OR (v_p_sta_cd = '4' AND VB.BL_STA_CD IN (0, 1, 21))
                          OR (v_p_sta_cd IN ('5', '6') AND VB.BL_STA_CD = 24)) AND
                         -- &P_ADD_WHERE
                         (   v_p_sta_cd NOT IN ('5', '6')
                          OR (v_p_sta_cd = '5' AND EXISTS (SELECT 1 FROM SEA_DLVY_ITEMS SDI, SEA_DLVY_ORDERS SDO
                                                            WHERE SDI.MFST_PORT_CD = VB.PORT_CD AND SDI.MFST_TYPE = VB.MFST_TYPE
                                                              AND SDI.MFST_NBR = VB.MFST_NBR AND SDI.MFST_DT = VB.MFST_DT
                                                              AND SDI.BL_SEQ = VB.BL_SEQ AND SDO.PORT_CD = SDI.PORT_CD
                                                              AND SDO.SHPG_AGNT_NBR = SDI.SHPG_AGNT_NBR
                                                              AND SDO.DO_NBR = SDI.DO_NBR AND SDO.DO_ISS_DT = SDI.DO_ISS_DT
                                                              AND SDO.DCLTN_ISN IS NULL))
                          OR (v_p_sta_cd = '6' AND EXISTS (SELECT 1 FROM SEA_DLVY_ITEMS SDI, SEA_DLVY_ORDERS SDO, DECLARATIONS DC
                                                            WHERE SDI.MFST_PORT_CD = VB.PORT_CD AND SDI.MFST_TYPE = VB.MFST_TYPE
                                                              AND SDI.MFST_NBR = VB.MFST_NBR AND SDI.MFST_DT = VB.MFST_DT
                                                              AND SDI.BL_SEQ = VB.BL_SEQ AND SDO.PORT_CD = SDI.PORT_CD
                                                              AND SDO.SHPG_AGNT_NBR = SDI.SHPG_AGNT_NBR
                                                              AND SDO.DO_NBR = SDI.DO_NBR AND SDO.DO_ISS_DT = SDI.DO_ISS_DT
                                                              AND SDO.PORT_CD = DC.PORT_CD AND SDO.DCLTN_ISN = DC.DCLTN_ISN
                                                              AND DC.DCLTN_STA_CD <> 9)))
                   ORDER BY STL.VYG_DT, STL.VYG_NBR, STL.TRNF_LETR_NBR, STL.LETR_SUB_NBR, VB.MFST_NBR, VB.MFST_DT,
                            STM.VYG_MFST_NBR, VB.BL_SEQ, VBI.ITEM_SEQ)
        LOOP
            -- CG$G_MAS_G (voyage / transfer letter)
            v_key := q.VYG_NBR2 || '|' || TO_CHAR (q.VYG_DT, 'YYYYMMDDHH24MISS') || '|' || q.TRNF_LETR_NBR || '|' || q.LETR_SUB_NBR;
            IF v_prev_vyg IS NULL OR v_prev_vyg <> v_key THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_vyg := v_key;
                v_prev_mfst := NULL;
                v_prev_bl := NULL;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:2px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('جمرك المصدر :', q.SDP_PORT_NAME2) || '</td><td colspan="3">'
                                         || LABEL_VALUE ('جمرك الوصول :', q.SDP_PORT_NAME) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('رقم الرحلة :', q.VYG_NBR2) || '</td><td>'
                                         || LABEL_VALUE ('تاريخها :', TO_CHAR (q.VYG_DT, 'MI-MM-RRRR')) || '</td><td>'
                                         || LABEL_VALUE ('خطاب التحويل :', q.TRNF_LETR_NBR || '/' || q.LETR_SUB_NBR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخه :', TO_CHAR (q.TRNF_LETR_DT, 'MI-MM-RRRR')) || '</td></tr><tr><td colspan="2">'
                                         || LABEL_VALUE ('تاريخ الوصول :', TO_CHAR (q.VYG_ARVL_DT, 'MI-MM-RRRR')) || '</td><td colspan="2">'
                                         || LABEL_VALUE ('تاريخ التفريغ :', TO_CHAR (q.VYG_UNLD_DT, 'MI-MM-RRRR'))
                                         || '</td></tr></tbody></table>');
            END IF;
            -- G_MFST_NBR22 (vessel manifest)
            v_key := v_prev_vyg || '|' || q.MFST_NBR22 || '|' || TO_CHAR (q.MFST_DT22, 'YYYYMMDDHH24MISS')
                     || '|' || q.VYG_MFST_NBR || '|' || TO_CHAR (q.VYG_MFST_DT, 'YYYYMMDDHH24MISS');
            IF v_prev_mfst IS NULL OR v_prev_mfst <> v_key THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_mfst := v_key;
                v_prev_bl := NULL;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:1px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('رقم المانفيست :', q.MFST_NBR22) || '</td><td>'
                                         || LABEL_VALUE ('لسنة :', q.VM_MFST_YEAR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ المانفيست :', TO_CHAR (q.MFST_DT22, 'MI-MM-RRRR')) || '</td><td>'
                                         || LABEL_VALUE ('الباخرة :', q.L_SHP_VSSL_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('الوكيل الملاحي :', q.L_SHAG_AGNT_ARBC_NAME) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('رقم الرحلة :', q.VYG_NBR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ الوصول :', TO_CHAR (q.ARRVL_DT, 'MI-MM-RRRR')) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ التفريغ :', TO_CHAR (q.VM_UNLD_DT, 'MI-MM-RRRR')) || '</td><td>'
                                         || LABEL_VALUE ('مانفيست النقل :', q.VYG_MFST_NBR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ مانفيست النقل :', TO_CHAR (q.VYG_MFST_DT, 'MI-MM-RRRR'))
                                         || '</td></tr></tbody></table>');
            END IF;
            -- G_OWNER_NBR (BL) + header of the items table
            v_key := v_prev_mfst || '|' || q.BL_SEQ22;
            IF v_prev_bl IS NULL OR v_prev_bl <> v_key THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_bl := v_key;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                         || LABEL_VALUE ('مسلسل بوليصة :', q.BL_SEQ22) || '</td><td>'
                                         || LABEL_VALUE ('الرقم الأصلي :', q.BL_NBR) || '</td><td>'
                                         || LABEL_VALUE ('المالك :', q.OWNER_NAME) || '</td><td>'
                                         || LABEL_VALUE ('عدد الأصناف :', q.BL_TOT_ITEMS) || '</td><td>'
                                         || LABEL_VALUE ('عدد الحاويات :', q.BL_CNTNRS_QTY) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('وزن البوليصة :', q.BL_TOT_KG_WGT) || '</td><td>'
                                         || LABEL_VALUE ('تصنيف الشحنة :', q.SHPMT_TYPE_CDM) || '</td><td>'
                                         || LABEL_VALUE ('بلد الشحن :', q.L_CTRY_CRTY_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('ميناء الشحن :', q.L_FP_PORT_ENG_NAME) || '</td><td>'
                                         || LABEL_VALUE ('مرحلة البوليصة :', q.BL_STG_CDM) || '</td></tr></tbody></table>');
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>""" + '</th><th>'.join(SPSS8421_ITEM_HEADINGS) + r"""</th></tr></thead><tbody>');
            END IF;
            -- CF_CG$G_DET_G: delivery order / declaration of the item (BL_STA_CD 24 only)
            v_do_nbr := NULL; v_do_iss_dt := NULL; v_dcltn_isn := NULL; v_lic_nbr := NULL;
            v_dcltn_status := NULL; v_dcltn_dt := NULL;
            IF q.BL_STA_CD = 24 THEN
                BEGIN
                    IF v_p_sta_cd = '5' THEN""" + SPSS8421_DET_SELECT % ('', '', '', '') + r"""
                    ELSIF v_p_sta_cd = '6' THEN""" + SPSS8421_DET_SELECT % (SPSS8421_DCLTN + (
        ' AND\n                               SEA_DLVY_ORDERS.PORT_CD = DECLARATIONS.PORT_CD AND SEA_DLVY_ORDERS.DCLTN_ISN = DECLARATIONS.DCLTN_ISN AND'
        '\n                               DECLARATIONS.DCLTN_TYPE_CD = DCLTN_STATUS.DCLTN_TYPE_CD AND DECLARATIONS.DCLTN_STA_CD = DCLTN_STATUS.DCLTN_STA_CD',)) + r"""
                    ELSE""" + SPSS8421_DET_SELECT % (SPSS8421_DCLTN + (
        ' AND\n                               SEA_DLVY_ORDERS.PORT_CD = DECLARATIONS.PORT_CD (+) AND SEA_DLVY_ORDERS.DCLTN_ISN = DECLARATIONS.DCLTN_ISN (+) AND'
        '\n                               DECLARATIONS.DCLTN_TYPE_CD = DCLTN_STATUS.DCLTN_TYPE_CD (+) AND DECLARATIONS.DCLTN_STA_CD = DCLTN_STATUS.DCLTN_STA_CD (+)',)) + r"""
                    END IF;
                EXCEPTION
                    WHEN OTHERS THEN   -- RDF: WHEN OTHERS THEN return(1) - the cells stay empty
                        v_do_nbr := NULL; v_do_iss_dt := NULL; v_dcltn_isn := NULL; v_lic_nbr := NULL;
                        v_dcltn_status := NULL; v_dcltn_dt := NULL;
                END;
            END IF;
            -- CG$G_DET_G (one item)
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.ITEM_SEQ2) || HTML_CELL (q.ITEM_GDS_DESC, 'text-align:right;')
                                     || HTML_CELL (q.CNTNR_SEQ2) || HTML_CELL (q.CNTNR_MRK)
                                     || HTML_CELL (q.L_CNTT_CNTNR_TYPE) || HTML_CELL (v_do_nbr)
                                     || HTML_CELL (TO_CHAR (v_do_iss_dt, 'MI-MM-RRRR'))
                                     || HTML_CELL (v_dcltn_status, 'text-align:right;') || HTML_CELL (v_dcltn_isn)
                                     || HTML_CELL (TO_CHAR (v_dcltn_dt, 'MI-MM-RRRR')) || HTML_CELL (v_lic_nbr)
                                     || HTML_CELL (q.STRG_LOC_CDM, 'text-align:right;') || HTML_CELL (q.ITEM_MARK) || '</tr>');
        END LOOP;
        IF v_prev_bl IS NOT NULL THEN
            dbms_lob.append (retVal, '</tbody></table>');
        END IF;
""")


# ----------------------------------------------------------------------------- SPSS8956 (X-ray inspection result)
# Called by SPSS7501 (no report screen): FORM.POST-DATABASE-COMMIT after a saved inspection and function
# PRINT_INSPCT_RESULT, through SPSS7501.PRINT_INSPECTION_RESULT (ardpdf link). Two queries, one printed per call:
# Q_IMPORT (G_IMPORT, :P_DCLTN_MODE <> 2) and Q_EXPORT (G_EXPORT, :P_DCLTN_MODE = 2); one label / value block per row.
SPSS8956 = dict(
    name='SPSS8956', folder='SPSS7501', file='SPSS8956.xml', date='2026-12-13',
    query='Q_IMPORT (VSSL_CNTNRS, VSSL_CNTNR_INSPCTS, VSSL_BLS, BL_OWNERS, VSSL_BL_ITEMS, SEA_DLVY_ITEMS (+), '
          'SEA_DLVY_ORDERS (+), DECLARATIONS (+), IMPORTERS x2 (+), DCLTN_GRPS (+), BRKR_MSTR (+), SHPMTS_TRNFR_* (+)) / '
          'Q_EXPORT (VSSL_CNTNRS, VSSL_CNTNR_INSPCTS, VSSL_BLS, VSSL_BL_ITEMS, DECLARATIONS, IMPORTERS (+), DCLTN_GRPS (+), '
          'BRKR_MSTR (+), SHPG_AGNTS)',
    title='نتيجة فحص الحاوية بالأشعة',
    deps=', STRG.GET_VACATION_DAYS (CF_ULD_DTFormula)',
    caller='page 7501 (SPSS7501) after SAVE_INSPECTION and function PRINT_INSPCT_RESULT through '
           'SPSS7501.PRINT_INSPECTION_RESULT (ardpdf link; plsql/SPSS7501/spss7501_body.sql).',
    params=[('P_CURR_PORT_CD', 'جمرك المستخدم (BeforeReport بيبدّله بـ P_MFST_PORT_CD)'),
            ('P_DCLTN_ISN', 'رقم البيان الداخلي (L_VB_DCLTN_ISN في الصادر / SDO_DCLTN_ISN في الوارد)'),
            ('P_CNTNR_MRK', 'علامة الحاوية (مش مستخدمة في الكويري زي الـ RDF)'),
            ('P_MFST_TYPE', 'نوع المانفيست'),
            ('P_MFST_NBR', 'رقم المانفيست'),
            ('P_MFST_DT', "تاريخ المانفيست هجري 'YYYY-MM-MI' (الفورم بيبعته 'MI-MM-RRRR')"),
            ('P_CNTNR_SEQ', 'مسلسل الحاوية'),
            ('P_MFST_PORT_CD', 'جمرك المانفيست'),
            ('P_DCLTN_MODE', '2 = صادر (Q_EXPORT)، غير كده وارد (Q_IMPORT)'),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير')],
    notes=['BeforeReport: :P_CURR_PORT_CD := :P_MFST_PORT_CD (اتنفذ في المتغيرات)؛ الـ ALTER SESSION مش لازم (TO_CHAR صريح).',
           'AfterPForm: :COPIES من SC_PORT_SETTING X-RAY-PRINT-RESULT - الـ ARD بيطلع PDF واحد والمستخدم يحدد النسخ '
           'في الطباعة (spec D2).',
           'الصور B_20 / B_24 / B_21 / B_23 (أختام بصيغة Oracle Reports الداخلية، مش قابلة للاستخراج) اتكتبت ختم نصي '
           'بنتيجة الفحص بنفس الـ format triggers (spec D1)؛ B_15 / B_40 الـ trigger بتاعهم FALSE دايماً فمش منقولين.',
           'الكويريين زي الـ RDF بالحرف (DISTINCT)؛ P_MFST_DT بيتقارن DATE زي الـ bind.'],
    decls=impr.PORT_NAME_TRIGGER_DECL
          + "    FUNCTION CF_INSP_RESULTFormula (INSPCT_RESULT_CD NUMBER) RETURN VARCHAR2;\n"
          + "    FUNCTION CF_USER_NAMEFormula (PORT_CD NUMBER, USER_ID VARCHAR2) RETURN VARCHAR2;\n"
          + "    FUNCTION CF_USER_NAME_EFormula (USER_ID VARCHAR2) RETURN VARCHAR2;\n"
          + "    FUNCTION CF_TYPE_NAMEFormula (DCLTN_TYPE_CD NUMBER) RETURN VARCHAR2;\n"
          + "    FUNCTION CF_ULD_DTFormula (UNLD_DT DATE, VYG_UNLD_DT DATE, P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2;\n"
          + "    FUNCTION CF_IMPRFormula (DEC_IMPR_NAME VARCHAR2, DO_IMPR_NAME VARCHAR2, OWNER_NAME VARCHAR2,\n"
          + "                             OWNER_ENG_NAME VARCHAR2) RETURN VARCHAR2;\n",
    layout=['Layout of SPSS8956.rdf (portrait, right to left):',
            '  margin : port name, title P_MODULE_NAME, footer رقم التقرير / تاريخه هـ / م + page',
            '  R_IMPORT (G_IMPORT): رقم الحاوية / نتيجة الفحص (+ ختم B_20), نوع البيان / رقمه / تاريخه, رقم البوليصة,',
            '           اسم المستورد (CF_IMPR), اسم المخلص, وصف البضاعة, وكيل الشحن / رقم إذن التسليم / تاريخه,',
            '           احتساب الأرضية (CF_ULD_STRG_DT), مجموعة المعاينة, معاين البيان / معاين الفحص بالأشعة, ملاحظات',
            '  R_EXPORT (G_EXPORT): same block with اسم المصدر, وكيل الشحن + اسمه, no DO / storage lines'],
    formulas=impr.PORT_NAME_TRIGGER + r"""
    -- CF_INSP_RESULTFormula / CF_INSP_RESULT_EFormula من الـ RDF (نفس الكود)
    FUNCTION CF_INSP_RESULTFormula (INSPCT_RESULT_CD NUMBER) RETURN VARCHAR2 IS
    V_NAME  VARCHAR2(200);
    begin
      SELECT RV_MEANING
      INTO   V_NAME
      FROM   CG_REF_CODES
      WHERE  RV_DOMAIN = 'INSPCT_RESULTS'
        AND  RV_LOW_VALUE = CF_INSP_RESULTFormula.INSPCT_RESULT_CD;
      RETURN(V_NAME);
    EXCEPTION
    	WHEN OTHERS THEN
    	RETURN(NULL);
    end;

    -- CF_USER_NAMEFormula / CF_INSPTR_NAMEFormula / CF_INSPTR_NAME_EFormula من الـ RDF (نفس الكود، الـ user بيتبعت)
    FUNCTION CF_USER_NAMEFormula (PORT_CD NUMBER, USER_ID VARCHAR2) RETURN VARCHAR2 IS
    V_NAME    VARCHAR2(150);
    begin
      SELECT USR_ANAME
      INTO   V_NAME
      FROM   SC_USERS
      WHERE  SC_USERS.PORT_CD = CF_USER_NAMEFormula.PORT_CD
        AND  SC_USERS.USER_ID = CF_USER_NAMEFormula.USER_ID;
      RETURN(V_NAME);
    EXCEPTION
    	WHEN OTHERS THEN
    	  RETURN(NULL);
    end;

    -- CF_USER_NAME_EFormula من الـ RDF (من غير شرط الجمرك، متعلّق في الأصل)
    FUNCTION CF_USER_NAME_EFormula (USER_ID VARCHAR2) RETURN VARCHAR2 IS
    V_NAME    VARCHAR2(150);
    begin
      SELECT USR_ANAME
      INTO   V_NAME
      FROM   SC_USERS
      WHERE  SC_USERS.USER_ID = CF_USER_NAME_EFormula.USER_ID;
      RETURN(V_NAME);
    EXCEPTION
    	WHEN OTHERS THEN
    	  RETURN(NULL);
    end;

    -- CF_TYPE_NAMEFormula / CF_TYPE_NAME_EFormula من الـ RDF
    FUNCTION CF_TYPE_NAMEFormula (DCLTN_TYPE_CD NUMBER) RETURN VARCHAR2 IS
    V_RET  VARCHAR2(100);
    begin
      SELECT TYPE_NAME
      INTO   V_RET
      FROM   DCLTN_TYPES
      WHERE  TYPE_ID = CF_TYPE_NAMEFormula.DCLTN_TYPE_CD;
      RETURN(V_RET);
    EXCEPTION
    	WHEN OTHERS THEN
    	  RETURN(NULL);
    end;

    -- CF_ULD_DTFormula من الـ RDF (HIJDATE -> HIJDATE_DB)
    FUNCTION CF_ULD_DTFormula (UNLD_DT DATE, VYG_UNLD_DT DATE, P_CURR_PORT_CD VARCHAR2) RETURN VARCHAR2 IS
    V_RET     VARCHAR(150);
    V_RET2    VARCHAR(150);
    V_UNLD_DT     DATE;
    V_VYG_UNLD_DT DATE;
    V_START_DT    DATE;
    V_END_DT			DATE;
    V_DAYS				NUMBER;
    V_TEMP				NUMBER ;
    vErrText			VARCHAR2(200);
    BEGIN
    	IF VYG_UNLD_DT IS NULL THEN
    		V_RET:=(' تاريخ التفريغ : '||TO_CHAR(UNLD_DT,'MI-MM-RRRR'));
    	ELSE
    	  V_RET:=(' تاريخ التفريغ  /  باخرة :'|| TO_CHAR(UNLD_DT,'MI-MM-RRRR')||'  /   قطار :'|| TO_CHAR(VYG_UNLD_DT,'MI-MM-RRRR'));
    	END IF;
    ---------------------------------------------------------------------
    V_START_DT := HIJDATE_DB.Add_Hij_Days (UNLD_DT , 1 );
    V_DAYS		 :=	13;
    LOOP
    	V_END_DT := HIJDATE_DB.Add_Hij_Days (V_START_DT , V_DAYS );
    	V_TEMP   := strg.GET_VACATION_DAYS( P_CURR_PORT_CD, V_START_DT, V_END_DT ,vErrText);
    	IF NVL (V_TEMP, 0) = 0 THEN   -- NVL: a NULL from GET_VACATION_DAYS would loop forever
    			EXIT;
    	END IF;
    	V_DAYS := V_DAYS + V_TEMP;
      V_START_DT := HIJDATE_DB.Add_Hij_Days (V_END_DT , 1 );
    END LOOP;
    ---------------------------------------------------------------------
     V_UNLD_DT:=HIJDATE_DB.ADD_HIJ_DAYS(UNLD_DT,V_DAYS+1);
     IF VYG_UNLD_DT IS NULL THEN
     	V_RET2:=(' تاريخ احتساب الأرضية : '||TO_CHAR(V_UNLD_DT,'MI-MM-RRRR'));
     ELSE
      V_VYG_UNLD_DT:=HIJDATE_DB.ADD_HIJ_DAYS(VYG_UNLD_DT,10);
    	V_RET2:=(' تاريخ احتساب الأرضية  /  باخرة :'|| TO_CHAR(V_UNLD_DT,'MI-MM-RRRR')||'  /   قطار :'|| TO_CHAR(V_VYG_UNLD_DT,'MI-MM-RRRR'));
     END IF;
     RETURN(V_RET||' - '||V_RET2);
    END;

    -- CF_IMPRFormula من الـ RDF
    FUNCTION CF_IMPRFormula (DEC_IMPR_NAME VARCHAR2, DO_IMPR_NAME VARCHAR2, OWNER_NAME VARCHAR2,
                             OWNER_ENG_NAME VARCHAR2) RETURN VARCHAR2 IS
    begin
      IF DEC_IMPR_NAME IS NOT NULL THEN
    		  RETURN(DEC_IMPR_NAME);
      ELSIF DO_IMPR_NAME IS NOT NULL THEN
    		  RETURN(DO_IMPR_NAME);
    	ELSIF OWNER_NAME IS NOT NULL  AND LENGTH(LTRIM(RTRIM(OWNER_NAME)))>2  THEN
    		  RETURN(OWNER_NAME);
    ELSIF OWNER_ENG_NAME IS NOT NULL THEN
    		  RETURN(OWNER_ENG_NAME);
    ELSE
    	RETURN(' ');
    END IF;
    end;

    -- ختم نتيجة الفحص بدل صور الـ RDF (spec D1): أخضر لما الـ format trigger بتاع B_20 / B_24، أحمر لـ B_21 / B_23
    FUNCTION RESULT_STAMP (P_TEXT VARCHAR2, P_SUSPECTED BOOLEAN) RETURN VARCHAR2 IS
        v_color VARCHAR2(10) := CASE WHEN P_SUSPECTED THEN '#b00020' ELSE '#1b7f3b' END;
    BEGIN
        RETURN '<span style="display:inline-block;border:3px double ' || v_color || ';color:' || v_color
               || ';border-radius:50%;padding:14px 10px;font-weight:bold;font-size:13px;">'
               || APEX_ESCAPE.HTML (NVL (P_TEXT, ' ')) || '</span>';
    END RESULT_STAMP;
""",
    vars=r"""        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_p_dcltn_isn          VARCHAR2 (100) := TRIM (P_PARAMETER2);
        v_p_cntnr_mrk          VARCHAR2 (100) := TRIM (P_PARAMETER3);
        v_p_mfst_type          VARCHAR2 (100) := TRIM (P_PARAMETER4);
        v_p_mfst_nbr           VARCHAR2 (100) := TRIM (P_PARAMETER5);
        v_p_mfst_dt            DATE := TO_DATE (TRIM (P_PARAMETER6), 'YYYY-MM-MI');
        v_p_cntnr_seq          VARCHAR2 (100) := TRIM (P_PARAMETER7);
        v_p_mfst_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER8);
        v_p_dcltn_mode         VARCHAR2 (100) := TRIM (P_PARAMETER9);
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER10;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER11;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1_SEC1
        v_result               VARCHAR2 (200);   -- CF_INSP_RESULT / CF_INSP_RESULT_E
""",
    init=r"""
        v_p_curr_port_cd := v_p_mfst_port_cd;   -- BeforeReport: :P_CURR_PORT_CD := :P_MFST_PORT_CD
        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
""",
    size='A4 portrait',
    css=PERMIT_CSS + '.insp{ width:100%; margin:6px 0 18px 0; border:1px solid #0e0f50; }\n'
                     '.insp td{ font-size:13px; padding:6px; vertical-align:top; }\n',
    header=impr.standard_header(),
    data=r"""
        -- Q_IMPORT من الـ RDF (R_IMPORT)
        FOR q IN (SELECT DISTINCT D.PORT_CD, D.DCLTN_NBR, D.DCLTN_DT, D.DCLTN_TYPE_CD, D.IMPR_NBR, IMP.ARBC_IMPR_NAME,
                         VC.CNTNR_MRK, VI.INSPCT_RESULT_CD, VI.INSPCT_RMRKS, VI.USER_ID, D.INSPTR_ID, VB.BL_NBR,
                         DG.GRP_NAME, ' ' || VBI.ITEM_GDS_DESC ITEM_GDS_DESC, BRKR_NAME, TRN_LTR.VYG_UNLD_DT,
                         VB.BL_UNLD_DT UNLD_DT, SDO.SHPG_AGNT_NBR, SDO.DO_NBR, SDO.DO_ISS_DT,
                         IMP.ARBC_IMPR_NAME DEC_IMPR_NAME, IMP_DO.ARBC_IMPR_NAME DO_IMPR_NAME, OWNER_NAME, OWNER_ENG_NAME
                    FROM VSSL_CNTNRS VC, VSSL_CNTNR_INSPCTS VI, VSSL_BLS VB, BL_OWNERS BOWN, VSSL_BL_ITEMS VBI,
                         SEA_DLVY_ITEMS SDI, SEA_DLVY_ORDERS SDO, DECLARATIONS D, IMPORTERS IMP, DCLTN_GRPS DG,
                         BRKR_MSTR BM, SHPMTS_TRNFR_LETRS TRN_LTR, SHPMTS_TRNFR_MFSTS TRN_MFST, IMPORTERS IMP_DO
                   WHERE VI.INSPCT_ACTN_CD IN (1) AND
                         VI.AUTO_SELECT_FLAG IS NULL AND
                         VI.INSPCT_ACTN_SEQ = (SELECT MAX (VI2.INSPCT_ACTN_SEQ) FROM VSSL_CNTNR_INSPCTS VI2
                                                WHERE VI2.PORT_CD = VI.PORT_CD AND VI2.MFST_TYPE = VI.MFST_TYPE AND
                                                      VI2.MFST_NBR = VI.MFST_NBR AND VI2.MFST_DT = VI.MFST_DT AND
                                                      VI2.CNTNR_SEQ = VI.CNTNR_SEQ AND VI2.INSPCT_ACTN_CD IN (1) AND
                                                      VI2.AUTO_SELECT_FLAG IS NULL) AND
                         VC.PORT_CD = v_p_mfst_port_cd AND VC.MFST_TYPE = v_p_mfst_type AND VC.MFST_NBR = v_p_mfst_nbr AND
                         VC.MFST_DT = v_p_mfst_dt AND VC.CNTNR_SEQ = v_p_cntnr_seq AND
                         VI.PORT_CD = VC.PORT_CD AND VI.MFST_TYPE = VC.MFST_TYPE AND VI.MFST_NBR = VC.MFST_NBR AND
                         VI.MFST_DT = VC.MFST_DT AND VI.CNTNR_SEQ = VC.CNTNR_SEQ AND
                         VBI.PORT_CD = VC.PORT_CD AND VBI.MFST_TYPE = VC.MFST_TYPE AND VBI.MFST_NBR = VC.MFST_NBR AND
                         VBI.MFST_DT = VC.MFST_DT AND VBI.CNTNR_SEQ = VC.CNTNR_SEQ AND
                         VBI.PORT_CD = VB.PORT_CD AND VBI.MFST_TYPE = VB.MFST_TYPE AND VBI.MFST_NBR = VB.MFST_NBR AND
                         VBI.MFST_DT = VB.MFST_DT AND VBI.BL_SEQ = VB.BL_SEQ AND
                         VB.PORT_CD = BOWN.PORT_CD AND VB.MFST_TYPE = BOWN.MFST_TYPE AND VB.MFST_NBR = BOWN.MFST_NBR AND
                         VB.MFST_DT = BOWN.MFST_DT AND VB.OWNER_NBR = BOWN.OWNER_NBR AND
                         VBI.PORT_CD = SDI.MFST_PORT_CD (+) AND VBI.MFST_TYPE = SDI.MFST_TYPE (+) AND
                         VBI.MFST_DT = SDI.MFST_DT (+) AND VBI.MFST_NBR = SDI.MFST_NBR (+) AND
                         VBI.BL_SEQ = SDI.BL_SEQ (+) AND VBI.ITEM_SEQ = SDI.ITEM_SEQ (+) AND
                         SDI.PORT_CD = SDO.PORT_CD (+) AND SDI.SHPG_AGNT_NBR = SDO.SHPG_AGNT_NBR (+) AND
                         SDI.DO_NBR = SDO.DO_NBR (+) AND SDI.DO_ISS_DT = SDO.DO_ISS_DT (+) AND
                         SDO.PORT_CD = D.PORT_CD (+) AND SDO.DCLTN_ISN = D.DCLTN_ISN (+) AND
                         SDO.PORT_CD = IMP_DO.PORT_CD (+) AND SDO.IMPR_NBR = IMP_DO.IMPR_NBR (+) AND
                         (D.PORT_CD = v_p_curr_port_cd OR D.PORT_CD IS NULL) AND
                         (D.DCLTN_ISN = v_p_dcltn_isn OR D.DCLTN_ISN IS NULL OR v_p_dcltn_isn IS NULL) AND
                         D.PORT_CD = IMP.PORT_CD (+) AND D.IMPR_NBR = IMP.IMPR_NBR (+) AND
                         DG.PORT_CD (+) = D.PORT_CD AND DG.GRP_ID (+) = D.GROUP_ID AND
                         TRN_MFST.SRCE_PORT_CD (+) = SDO.MFST_PORT_CD AND TRN_MFST.VYG_MFST_NBR (+) = SDO.VYG_MFST_NBR AND
                         TRN_MFST.VYG_MFST_DT (+) = SDO.VYG_MFST_DT AND
                         TRN_LTR.SRCE_PORT_CD (+) = TRN_MFST.SRCE_PORT_CD AND TRN_LTR.VYG_NBR (+) = TRN_MFST.VYG_NBR AND
                         TRN_LTR.VYG_DT (+) = TRN_MFST.VYG_DT AND
                         BM.LIC_TYPE (+) = D.LIC_TYPE AND BM.LIC_NBR (+) = D.LIC_NBR AND
                         (v_p_dcltn_mode IS NULL OR v_p_dcltn_mode <> '2'))
        LOOP
            v_result := CF_INSP_RESULTFormula (q.INSPCT_RESULT_CD);
            dbms_lob.append (retVal, '<table class="insp" dir="rtl"><tbody><tr><td style="width:40%;">'
                                     || LABEL_VALUE ('رقــــــم الحـــــاوية :', q.CNTNR_MRK) || '</td><td>'
                                     || LABEL_VALUE ('نتيجـــــة الـــــفحص :', v_result) || '</td><td rowspan="3" style="width:20%;text-align:center;">'
                                     || CASE WHEN q.INSPCT_RESULT_CD NOT IN (2, 4) THEN RESULT_STAMP (v_result, FALSE) END   -- B_20
                                     || '</td></tr><tr><td>'
                                     || LABEL_VALUE ('نـــــــــــوع البيــــــــان :', CF_TYPE_NAMEFormula (q.DCLTN_TYPE_CD)) || '</td><td>'
                                     || LABEL_VALUE ('رقمه :', q.DCLTN_NBR) || '&nbsp;&nbsp;'
                                     || LABEL_VALUE ('تاريخه :', TO_CHAR (q.DCLTN_DT, 'MI-MM-RRRR')) || '</td></tr><tr><td colspan="2">'
                                     || LABEL_VALUE ('رقـم البوليصة :', q.BL_NBR) || '</td></tr><tr><td colspan="3">'
                                     || LABEL_VALUE ('اســـــم المســـــــــتورد :', CF_IMPRFormula (q.DEC_IMPR_NAME, q.DO_IMPR_NAME, q.OWNER_NAME, q.OWNER_ENG_NAME)) || '</td></tr><tr><td colspan="3">'
                                     || LABEL_VALUE ('اســــــــم المخــــــــلص :', q.BRKR_NAME) || '</td></tr><tr><td colspan="3">'
                                     || LABEL_VALUE ('وصــــف البضـــــاعة :', q.ITEM_GDS_DESC) || '</td></tr><tr><td>'
                                     || LABEL_VALUE ('وكيـــــــل الشحــــــــن :', q.SHPG_AGNT_NBR) || '</td><td colspan="2">'
                                     || LABEL_VALUE ('رقم إذن التسليم :', q.DO_NBR) || '&nbsp;&nbsp;'
                                     || LABEL_VALUE ('تاريخه :', TO_CHAR (q.DO_ISS_DT, 'MI-MM-RRRR')) || '</td></tr><tr><td colspan="3">'
                                     || LABEL_VALUE ('احتســـــــاب الأرضية :', CF_ULD_DTFormula (q.UNLD_DT, q.VYG_UNLD_DT, v_p_curr_port_cd)) || '</td></tr><tr><td colspan="3">'
                                     || LABEL_VALUE ('مجمـــوعـــة المعاينـــة :', q.GRP_NAME) || '</td></tr><tr><td>'
                                     || LABEL_VALUE ('معاين البيان الجمركي :', CF_USER_NAMEFormula (q.PORT_CD, q.INSPTR_ID)) || '</td><td colspan="2">'
                                     || LABEL_VALUE ('معاين الفحص بالأشعة :', CF_USER_NAMEFormula (q.PORT_CD, q.USER_ID)) || '</td></tr><tr><td colspan="3">'
                                     || LABEL_VALUE ('مـــــــــلاحــظــــــــات :', q.INSPCT_RMRKS) || '</td></tr></tbody></table>');
        END LOOP;
        -- Q_EXPORT من الـ RDF (R_EXPORT)
        FOR q IN (SELECT DISTINCT D.PORT_CD, D.DCLTN_NBR, D.DCLTN_DT, D.DCLTN_TYPE_CD, D.IMPR_NBR, IMP.ARBC_IMPR_NAME,
                         VC.CNTNR_MRK, VI.INSPCT_RESULT_CD, VI.INSPCT_RMRKS, VI.USER_ID, D.INSPTR_ID, VB.BL_NBR,
                         DG.GRP_NAME, ' ' || VBI.ITEM_GDS_DESC ITEM_GDS_DESC, BRKR_NAME, VB.BL_UNLD_DT UNLD_DT,
                         VC.SHPG_AGNT_NBR, SAS.AGNT_ARBC_NAME
                    FROM VSSL_CNTNRS VC, VSSL_CNTNR_INSPCTS VI, VSSL_BLS VB, VSSL_BL_ITEMS VBI, DECLARATIONS D,
                         IMPORTERS IMP, DCLTN_GRPS DG, BRKR_MSTR BM, SHPG_AGNTS SAS
                   WHERE VB.PORT_CD = VBI.PORT_CD AND VB.MFST_TYPE = VBI.MFST_TYPE AND VB.MFST_NBR = VBI.MFST_NBR AND
                         VB.MFST_DT = VBI.MFST_DT AND VB.BL_SEQ = VBI.BL_SEQ AND
                         SAS.SHPG_AGNT_NBR = VC.SHPG_AGNT_NBR AND
                         VI.INSPCT_ACTN_CD IN (1) AND
                         VI.AUTO_SELECT_FLAG IS NULL AND
                         VI.INSPCT_ACTN_SEQ = (SELECT MAX (VI2.INSPCT_ACTN_SEQ) FROM VSSL_CNTNR_INSPCTS VI2
                                                WHERE VI2.PORT_CD = VI.PORT_CD AND VI2.MFST_TYPE = VI.MFST_TYPE AND
                                                      VI2.MFST_NBR = VI.MFST_NBR AND VI2.MFST_DT = VI.MFST_DT AND
                                                      VI2.CNTNR_SEQ = VI.CNTNR_SEQ AND VI2.INSPCT_ACTN_CD IN (1) AND
                                                      VI2.AUTO_SELECT_FLAG IS NULL) AND
                         VC.PORT_CD = v_p_mfst_port_cd AND VC.MFST_TYPE = v_p_mfst_type AND VC.MFST_NBR = v_p_mfst_nbr AND
                         VC.MFST_DT = v_p_mfst_dt AND VC.CNTNR_SEQ = v_p_cntnr_seq AND
                         VI.PORT_CD = VC.PORT_CD AND VI.MFST_TYPE = VC.MFST_TYPE AND VI.MFST_NBR = VC.MFST_NBR AND
                         VI.MFST_DT = VC.MFST_DT AND VI.CNTNR_SEQ = VC.CNTNR_SEQ AND
                         VBI.PORT_CD = VC.PORT_CD AND VBI.MFST_TYPE = VC.MFST_TYPE AND VBI.MFST_NBR = VC.MFST_NBR AND
                         VBI.MFST_DT = VC.MFST_DT AND VBI.CNTNR_SEQ = VC.CNTNR_SEQ AND
                         VB.PORT_CD = D.PORT_CD AND VB.DCLTN_ISN = D.DCLTN_ISN AND
                         D.PORT_CD = v_p_curr_port_cd AND D.DCLTN_ISN = v_p_dcltn_isn AND
                         IMP.PORT_CD (+) = D.PORT_CD AND IMP.IMPR_NBR (+) = D.IMPR_NBR AND
                         DG.PORT_CD (+) = D.PORT_CD AND DG.GRP_ID (+) = D.GROUP_ID AND
                         BM.LIC_TYPE (+) = D.LIC_TYPE AND BM.LIC_NBR (+) = D.LIC_NBR AND
                         v_p_dcltn_mode = '2')
        LOOP
            v_result := CF_INSP_RESULTFormula (q.INSPCT_RESULT_CD);
            dbms_lob.append (retVal, '<table class="insp" dir="rtl"><tbody><tr><td style="width:40%;">'
                                     || LABEL_VALUE ('رقــــــم الحـــــاوية :', q.CNTNR_MRK) || '</td><td>'
                                     || LABEL_VALUE ('نتيجـــــة الـــــفحص :', v_result) || '</td><td rowspan="3" style="width:20%;text-align:center;">'
                                     || RESULT_STAMP (v_result, q.INSPCT_RESULT_CD IN (2, 4))   -- B_24 always, B_21 / B_23 when 2 / 4
                                     || '</td></tr><tr><td>'
                                     || LABEL_VALUE ('نـــــــــــوع البيــــــــان :', CF_TYPE_NAMEFormula (q.DCLTN_TYPE_CD)) || '</td><td>'
                                     || LABEL_VALUE ('رقمه :', q.DCLTN_NBR) || '&nbsp;&nbsp;'
                                     || LABEL_VALUE ('تاريخه :', TO_CHAR (q.DCLTN_DT, 'MI-MM-RRRR')) || '</td></tr><tr><td colspan="2">'
                                     || LABEL_VALUE ('رقـم البوليصة :', q.BL_NBR) || '</td></tr><tr><td colspan="3">'
                                     || LABEL_VALUE ('اســـــم المصدر :', q.ARBC_IMPR_NAME) || '</td></tr><tr><td colspan="3">'
                                     || LABEL_VALUE ('اســــــــم المخــــــــلص :', q.BRKR_NAME) || '</td></tr><tr><td colspan="3">'
                                     || LABEL_VALUE ('وصــــف البضـــــاعة :', q.ITEM_GDS_DESC) || '</td></tr><tr><td>'
                                     || LABEL_VALUE ('وكيـــــــل الشحــــــــن :', q.SHPG_AGNT_NBR) || '</td><td colspan="2">'
                                     || LABEL_VALUE ('أسم وكيل الشحن  :', q.AGNT_ARBC_NAME) || '</td></tr><tr><td colspan="3">'
                                     || LABEL_VALUE ('مجمـــوعـــة المعاينـــة :', q.GRP_NAME) || '</td></tr><tr><td>'
                                     || LABEL_VALUE ('معاين البيان الجمركي :', CF_USER_NAMEFormula (q.PORT_CD, q.INSPTR_ID)) || '</td><td colspan="2">'
                                     || LABEL_VALUE ('معاين الفحص بالأشعة :', CF_USER_NAME_EFormula (q.USER_ID)) || '</td></tr><tr><td colspan="3">'
                                     || LABEL_VALUE ('مـــــــــلاحــظــــــــات :', q.INSPCT_RMRKS) || '</td></tr></tbody></table>');
        END LOOP;
""")

# ----------------------------------------------------------------------------- spss8422 (report screen SPSS8422)
# Transfer voyage -> manifest -> BL -> items of an owner / shipping agent (RDF groups CG$G_MAS_G / G_MFST_NBR2 /
# G_BL_SEQ2 / CG$G_DET_G). Same filter as SPSS8411 with the fixed status BL_STA_CD IN (0,1,21) and the transfer letter
# tables SHPMTS_TRNFR_LETRS / _MFSTS / _ITEMS. Labels read from the XML as WINDOWS-1256.
SPSS8422 = dict(
    name='SPSS8422', folder='SPSS8422', file='SPSS8422.xml', date='2026-12-15',
    query='CG$Q_VSSL_BL_ITEMS (SHPMTS_TRNFR_LETRS / _MFSTS / _ITEMS, SD_PORTS x2, VSSL_BL_ITEMS, VSSL_BLS, VSSL_MFSTS, '
          'SHIPS, SHPG_AGNTS, BL_OWNERS (+), FORIEGN_PORTS, COUNTRIES, PKG_TYPES, VSSL_CNTNRS (+), CNTNR_TYPES (+), '
          'CG_REF_CODES (+) x2)',
    title='تقرير بوالص تخص وكيل الشحن / مالك على رحلة',
    caller='page 8422 through SPSS8422.PRINT_SPSS8422_ARD (ardpdf link; plsql/SPSS8422/spss8422_body.sql).',
    params=[('P_CURR_PORT_CD2', 'الجمرك (NVL(P_PORT_CD, جمرك المستخدم) في الشاشة)'),
            ('P_OWNER_NAME', 'اسم المالك بعد ما الشاشة تحطه بين % و % (زي CHECK_VAL)'),
            ('P_SHPG_AGNT_NBR', 'رقم وكيل الشحن (الوكيل الملاحي للمانفيست)'),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير')],
    notes=['الفلتر زي الـ RDF بالحرف: VB.PORT_CD = P_CURR_PORT_CD2 و VB.MFST_TYPE = 1 و VB.BL_STA_CD IN (0,1,21) '
           'والوكيل / المالك اختياريين (الشاشة بتطلب واحد منهم على الأقل).',
           'مفيش فلتر على الرحلة: التقرير بيطلع كل رحلات التحويل اللي عليها أصناف البوالص دي (spec D2).',
           'الترتيب: الـ RDF ORDER BY STL.VYG_UNLD_DT, VM.UNLD_DT والمجموعات بتتكسر على الرحلة والمانفيست والبوليصة؛ '
           'هنا مرتب بمفاتيح الجروبات بعد تاريخ التفريغ (spec D4).',
           'BeforeReport (ALTER SESSION NLS_DATE_FORMAT) مش لازم: التواريخ بتتكتب بـ TO_CHAR صريح.'],
    decls=impr.PORT_NAME_TRIGGER_DECL,
    layout=['Layout of SPSS8422.rdf (main section, right to left):',
            '  margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name (V_PORT_NAME_SEC1), التاريخ /',
            '           المرفقات / الرقم, title P_MODULE_NAME, footer رقم التقرير / تاريخه هـ / م + page',
            '  CG$G_MAS_G (per voyage): جمرك المصدر, جمرك الوصول, رقم الرحلة, تاريخها, خطاب التحويل, تاريخه,',
            '           تاريخ الوصول, تاريخ التفريغ',
            '  G_MFST_NBR2 (per manifest): رقم المانفيست, لسنة, تاريخ المانفيست, الباخرة, رقم الرحلة, الوكيل الملاحي,',
            '           تاريخ الوصول للميناء, تاريخ انتهاء التفريغ',
            '  G_BL_SEQ2 (per BL): مسلسل البوليصة, رقم البوليصة, مالك البوليصة, العنوان, عدد الأصناف, الوزن الأجمالي,',
            '           تصنيف الشحنة, بلد الشحن, الميناء',
            '  CG$G_DET_G: ' + ', '.join(SPSS8411_ITEM_HEADINGS)],
    formulas=impr.PORT_NAME_TRIGGER,
    vars=r"""        v_p_curr_port_cd2      VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_p_owner_name         VARCHAR2 (4000) := P_PARAMETER2;
        v_p_shpg_agnt_nbr      VARCHAR2 (100) := TRIM (P_PARAMETER3);
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER4;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER5;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_key                  VARCHAR2 (4000);
        v_prev_vyg             VARCHAR2 (4000);  -- CG$G_MAS_G اللي فات (break)
        v_prev_mfst            VARCHAR2 (4000);  -- G_MFST_NBR2 اللي فات
        v_prev_bl              VARCHAR2 (4000);  -- G_BL_SEQ2 اللي فات
""",
    init="\n        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd2);\n",
    header=impr.standard_header(),
    data=r"""
        -- CG$Q_VSSL_BL_ITEMS من الـ RDF (أعمدة الـ layout)، نفس الـ FROM / WHERE
        FOR q IN (SELECT L_SDP.PORT_NAME SDP_PORT_NAME2,
                         SDP.PORT_NAME SDP_PORT_NAME,
                         STL.VYG_NBR VYG_NBR2,
                         STL.VYG_DT,
                         STL.TRNF_LETR_NBR,
                         STL.LETR_SUB_NBR,
                         STL.TRNF_LETR_DT,
                         STL.VYG_ARVL_DT,
                         STL.VYG_UNLD_DT,
                         VB.MFST_NBR MFST_NBR2,
                         VM.MFST_YEAR VM_MFST_YEAR,
                         VB.MFST_DT MFST_DT2,
                         ' '||L_SHP.VSSL_ARBC_NAME L_SHP_VSSL_ARBC_NAME,
                         ' '||L_SHAG.AGNT_ARBC_NAME L_SHAG_AGNT_ARBC_NAME,
                         VM.VYG_NBR VYG_NBR,
                         VM.ARRVL_DT ARRVL_DT,
                         VM.UNLD_DT VM_UNLD_DT,
                         VB.BL_SEQ BL_SEQ2,
                         VB.BL_NBR BL_NBR,
                         ' '||BO.OWNER_NAME OWNER_NAME,
                         ' '||BO.OWNER_ADRS OWNER_ADRS,
                         VB.BL_TOT_ITEMS BL_TOT_ITEMS,
                         VB.BL_TOT_KG_WGT BL_TOT_KG_WGT,
                         ' '||CG.RV_MEANING SHPMT_TYPE_CDM,
                         ' '||L_CTRY.CRTY_ARBC_NAME L_CTRY_CRTY_ARBC_NAME,
                         ' '||L_FP.PORT_ENG_NAME L_FP_PORT_ENG_NAME,
                         VBI.ITEM_SEQ ITEM_SEQ,
                         ' '||VBI.ITEM_GDS_DESC ITEM_GDS_DESC,
                         VC.CNTNR_SEQ CNTNR_SEQ,
                         VC.CNTNR_MRK CNTNR_MRK,
                         L_CNTT.CNTNR_TYPE L_CNTT_CNTNR_TYPE,
                         ' '||L_PT.PKG_TYPE_DESC L_PT_PKG_TYPE_DESC,
                         VBI.ACTL_QTY ACTL_QTY,
                         VBI.ACTL_WGT ACTL_WGT,
                         ' '||CG1.RV_MEANING STRG_LOC_CDM,
                         VBI.ITEM_MARK ITEM_MARK
                    FROM CG_REF_CODES CG1,
                         CG_REF_CODES CG,
                         SHPMTS_TRNFR_LETRS STL,
                         SHPMTS_TRNFR_ITEMS STI,
                         SHPMTS_TRNFR_MFSTS STM,
                         SD_PORTS SDP,
                         SD_PORTS L_SDP,
                         SHPG_AGNTS L_SHAG,
                         SHIPS L_SHP,
                         VSSL_MFSTS VM,
                         BL_OWNERS BO,
                         COUNTRIES L_CTRY,
                         FORIEGN_PORTS L_FP,
                         VSSL_BLS VB,
                         PKG_TYPES L_PT,
                         CNTNR_TYPES L_CNTT,
                         VSSL_CNTNRS VC,
                         VSSL_BL_ITEMS VBI
                   WHERE STI.SRCE_PORT_CD = VBI.PORT_CD AND
                         STI.MFST_TYPE = VBI.MFST_TYPE AND
                         STI.VSSL_MFST_NBR = VBI.MFST_NBR AND
                         STI.VSSL_MFST_DT = VBI.MFST_DT AND
                         STI.BL_SEQ = VBI.BL_SEQ AND
                         STI.BL_ITEM_SEQ = VBI.ITEM_SEQ AND
                         STI.SRCE_PORT_CD = STM.SRCE_PORT_CD AND
                         STI.VYG_MFST_NBR = STM.VYG_MFST_NBR AND
                         STI.VYG_MFST_DT = STM.VYG_MFST_DT AND
                         STM.SRCE_PORT_CD = STL.SRCE_PORT_CD AND
                         STM.VYG_NBR = STL.VYG_NBR AND
                         STM.VYG_DT = STL.VYG_DT AND
                         STL.SRCE_PORT_CD = L_SDP.PORT_CD AND
                         STL.DEST_PORT_CD = SDP.PORT_CD AND
                         VB.PORT_CD = v_p_curr_port_cd2 AND
                         VB.MFST_TYPE = 1 AND
                         VB.BL_STA_CD IN (0, 1, 21) AND
                         (L_SHAG.SHPG_AGNT_NBR = v_p_shpg_agnt_nbr OR v_p_shpg_agnt_nbr IS NULL) AND
                         (BO.OWNER_NAME LIKE v_p_owner_name OR v_p_owner_name IS NULL) AND
                         VBI.PORT_CD = VC.PORT_CD (+) AND
                         VBI.MFST_TYPE = VC.MFST_TYPE (+) AND
                         VBI.MFST_NBR = VC.MFST_NBR (+) AND
                         VBI.MFST_DT = VC.MFST_DT (+) AND
                         VBI.CNTNR_SEQ = VC.CNTNR_SEQ (+) AND
                         VC.CNTNR_TYPE_CD = L_CNTT.CNTNR_TYPE_CD (+) AND
                         VBI.PKG_TYPE_CD = L_PT.PKG_TYPE_CD AND
                         VBI.PORT_CD = VB.PORT_CD AND
                         VBI.MFST_TYPE = VB.MFST_TYPE AND
                         VBI.MFST_NBR = VB.MFST_NBR AND
                         VBI.MFST_DT = VB.MFST_DT AND
                         VBI.BL_SEQ = VB.BL_SEQ AND
                         VB.CTRY_CD = L_FP.CTRY_CD AND
                         VB.FRGN_PORT_CD = L_FP.PORT_CD AND
                         VB.FRGN_PORT_TYPE_CD = L_FP.PORT_TYPE_CD AND
                         L_FP.CTRY_CD = L_CTRY.CTRY_CD AND
                         VB.PORT_CD = BO.PORT_CD (+) AND
                         VB.MFST_TYPE = BO.MFST_TYPE (+) AND
                         VB.MFST_NBR = BO.MFST_NBR (+) AND
                         VB.MFST_DT = BO.MFST_DT (+) AND
                         VB.OWNER_NBR = BO.OWNER_NBR (+) AND
                         VB.PORT_CD = VM.PORT_CD AND
                         VB.MFST_TYPE = VM.MFST_TYPE AND
                         VB.MFST_NBR = VM.MFST_NBR AND
                         VB.MFST_DT = VM.MFST_DT AND
                         VM.PORT_CD = L_SHP.PORT_CD AND
                         VM.SHIP_CD = L_SHP.SHIP_CD AND
                         VM.SHPG_AGNT_NBR = L_SHAG.SHPG_AGNT_NBR AND
                         CG.RV_DOMAIN (+) = 'SHPMT_TYPE' AND CG.RV_LOW_VALUE (+) = VB.SHPMT_TYPE_CD AND
                         CG1.RV_DOMAIN (+) = 'STRG_LOC' AND CG1.RV_LOW_VALUE (+) = VBI.STRG_LOC_CD
                   ORDER BY STL.VYG_UNLD_DT, STL.VYG_DT, STL.VYG_NBR, STL.TRNF_LETR_NBR, STL.LETR_SUB_NBR, VM.UNLD_DT,
                            VB.MFST_DT, VB.MFST_NBR, VB.BL_SEQ, VBI.ITEM_SEQ)
        LOOP
            -- CG$G_MAS_G (voyage / transfer letter)
            v_key := q.VYG_NBR2 || '|' || TO_CHAR (q.VYG_DT, 'YYYYMMDDHH24MISS') || '|' || q.TRNF_LETR_NBR || '|' || q.LETR_SUB_NBR;
            IF v_prev_vyg IS NULL OR v_prev_vyg <> v_key THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_vyg := v_key;
                v_prev_mfst := NULL;
                v_prev_bl := NULL;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:2px solid #0e0f50;"><tbody><tr><td colspan="2">'
                                         || LABEL_VALUE ('جمرك المصدر :', q.SDP_PORT_NAME2) || '</td><td colspan="2">'
                                         || LABEL_VALUE ('جمرك الوصول :', q.SDP_PORT_NAME) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('رقم الرحلة :', q.VYG_NBR2) || '</td><td>'
                                         || LABEL_VALUE ('تاريخها :', TO_CHAR (q.VYG_DT, 'MI-MM-RRRR')) || '</td><td>'
                                         || LABEL_VALUE ('خطاب التحويل :', q.TRNF_LETR_NBR || '/' || q.LETR_SUB_NBR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخه :', TO_CHAR (q.TRNF_LETR_DT, 'MI-MM-RRRR')) || '</td></tr><tr><td colspan="2">'
                                         || LABEL_VALUE ('تاريخ الوصول :', TO_CHAR (q.VYG_ARVL_DT, 'MI-MM-RRRR')) || '</td><td colspan="2">'
                                         || LABEL_VALUE ('تاريخ التفريغ :', TO_CHAR (q.VYG_UNLD_DT, 'MI-MM-RRRR'))
                                         || '</td></tr></tbody></table>');
            END IF;
            -- G_MFST_NBR2 (vessel manifest)
            v_key := v_prev_vyg || '|' || q.MFST_NBR2 || '|' || TO_CHAR (q.MFST_DT2, 'YYYYMMDDHH24MISS');
            IF v_prev_mfst IS NULL OR v_prev_mfst <> v_key THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_mfst := v_key;
                v_prev_bl := NULL;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:1px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('رقم المانفيست :', q.MFST_NBR2) || '</td><td>'
                                         || LABEL_VALUE ('لسنة :', q.VM_MFST_YEAR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ المانفيست :', TO_CHAR (q.MFST_DT2, 'MI-MM-RRRR')) || '</td><td>'
                                         || LABEL_VALUE ('الباخرة :', q.L_SHP_VSSL_ARBC_NAME) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('رقـــم الـرحـلـة :', q.VYG_NBR) || '</td><td>'
                                         || LABEL_VALUE ('الوكيل الملاحي :', q.L_SHAG_AGNT_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ الوصول للميناء :', TO_CHAR (q.ARRVL_DT, 'MI-MM-RRRR')) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ انتهاء التفريغ :', TO_CHAR (q.VM_UNLD_DT, 'MI-MM-RRRR'))
                                         || '</td></tr></tbody></table>');
            END IF;
            -- G_BL_SEQ2: break on the BL
            v_key := v_prev_mfst || '|' || q.BL_SEQ2;
            IF v_prev_bl IS NULL OR v_prev_bl <> v_key THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_bl := v_key;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                         || LABEL_VALUE ('مسلسل البوليصة :', q.BL_SEQ2) || '</td><td>'
                                         || LABEL_VALUE ('رقم البوليصة :', q.BL_NBR) || '</td><td>'
                                         || LABEL_VALUE ('مالك البوليصة :', q.OWNER_NAME) || '</td></tr><tr><td colspan="3">'
                                         || LABEL_VALUE ('الـعـنــوان :', q.OWNER_ADRS) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('عـــدد الأصـنـــاف :', q.BL_TOT_ITEMS) || '</td><td>'
                                         || LABEL_VALUE ('الوزن الأجمالي :', q.BL_TOT_KG_WGT) || '</td><td>'
                                         || LABEL_VALUE ('تـصـنـيـف الـشـحنـة :', q.SHPMT_TYPE_CDM) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('بلد الشحن :', q.L_CTRY_CRTY_ARBC_NAME) || '</td><td colspan="2">'
                                         || LABEL_VALUE ('الميناء :', q.L_FP_PORT_ENG_NAME) || '</td></tr></tbody></table>');
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>""" + '</th><th>'.join(SPSS8411_ITEM_HEADINGS) + r"""</th></tr></thead><tbody>');
            END IF;
            -- CG$G_DET_G: one item
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.ITEM_SEQ) || HTML_CELL (q.ITEM_GDS_DESC, 'text-align:right;')
                                     || HTML_CELL (q.CNTNR_SEQ) || HTML_CELL (q.CNTNR_MRK) || HTML_CELL (q.L_CNTT_CNTNR_TYPE)
                                     || HTML_CELL (q.L_PT_PKG_TYPE_DESC, 'text-align:right;') || HTML_CELL (q.ACTL_QTY)
                                     || HTML_CELL (q.ACTL_WGT) || HTML_CELL (q.STRG_LOC_CDM, 'text-align:right;')
                                     || HTML_CELL (q.ITEM_MARK) || '</tr>');
        END LOOP;
        IF v_prev_bl IS NOT NULL THEN
            dbms_lob.append (retVal, '</tbody></table>');
        END IF;
""")

# ----------------------------------------------------------------------------- spss8423 (report screen SPSS8423)
# Transfer voyage -> manifest -> BL -> items of BLs whose transfer voyage was unloaded more than N days ago, by BL status
# (same RDF query as SPSS8421; headings / CF_CG$G_DET_G constants of SPSS8421 reused).
SPSS8423 = dict(
    name='SPSS8423', folder='SPSS8423', file='SPSS8423.xml', date='2026-12-15',
    query='CG$Q_DLVRD_ITEMS (SHPMTS_TRNFR_LETRS, SHPMTS_TRNFR_ITEMS, SHPMTS_TRNFR_MFSTS, SD_PORTS x2, CG_REF_CODES x3, COUNTRIES, '
          'FORIEGN_PORTS, BL_OWNERS (+), SHIPS, SHPG_AGNTS (+), VSSL_MFSTS, VSSL_BLS, CNTNR_TYPES (+), VSSL_CNTNRS (+), '
          'VSSL_BL_ITEMS) + &P_STA_CD1 / &P_ADD_WHERE + CF_CG$G_DET_G',
    title='تقرير بوالص رحلات النقل التي مر على تفريغها أكثر من عدد أيام',   # XML P_MODULE_NAME = SPSS8422 text (spec D7)
    caller='page 8423 through SPSS8423.PRINT_SPSS8423_ARD (ardpdf link; plsql/SPSS8423/spss8423_body.sql).',
    params=[('P_CURR_PORT_CD2', 'جمرك المصدر (P_PORT_CD في الشاشة أو جمرك المستخدم)'),
            ('P_STA_CD', 'البوالص المطلوبة 1..6 (بديل &P_STA_CD1 و &P_ADD_WHERE)'),
            ('P_COUNT_NUM', 'عدد الأيام (العنوان الفرعي V_TIT)'),
            ('P_UNLD_DT', "تاريخ اليوم الهجري ناقص عدد الأيام 'YYYY-MM-MI'"),
            ('P_CURR_PORT_CD', 'جمرك المستخدم (اسم الجمرك في الهيدر بس، 99 = فاضي)'),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير')],
    notes=['&P_STA_CD1 و &P_ADD_WHERE (نص SQL بيتبني في CHECK_VAL) اتكتبوا شروط بـ bind على P_STA_CD بنفس القيم: '
           '1 (0,1,21,24) / 2 (2,22) / 3 (الكل) / 4 (0,1,21) / 5 و 6 حالة 24 + EXISTS إذن تسليم بدون بيان / ببيان مش 9.',
           'شرط التاريخ: الـ RDF بيخفي الرحلة في format trigger R_CG$G_MAS_G1 لما VYG_UNLD_DT مش أقل من P_UNLD_DT؛ هنا '
           'الشرط STL.VYG_UNLD_DT < P_UNLD_DT في الكويري نفسه (نفس نتيجة العدّ في الشاشة).',
           'الجمرك: الكويري في الـ RDF من غير شرط جمرك (VB.PORT_CD = :P_CURR_PORT_CD2 متعلّق) والعدّ في الشاشة '
           'VB.PORT_CD BETWEEN 1 AND 100؛ هنا VB.PORT_CD = P_CURR_PORT_CD2 في الاتنين لأن CF_CG$G_DET_G بيدوّر إذن التسليم '
           'بالجمرك ده - spec D2.',
           'CF_CG$G_DET_G (إذن التسليم / البيان لكل صنف لما BL_STA_CD = 24، الفرع حسب P_STA_CD) اتنفذ جوه اللوب بنفس '
           'الـ SELECT والـ EXCEPTION WHEN OTHERS.',
           'الترتيب: الـ ORDER BY متعلّق في الـ RDF؛ هنا مرتب بمفاتيح الجروبات (الرحلة، المانفيست، البوليصة، الصنف) '
           'عشان الـ breaks.',
           'BeforeReport (ALTER SESSION NLS_DATE_FORMAT) مش لازم: التواريخ بتتكتب بـ TO_CHAR صريح.'],
    decls=impr.PORT_NAME_TRIGGER_DECL,
    layout=['Layout of SPSS8423.rdf (landscape, right to left):',
            '  margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name, title P_MODULE_NAME, subtitle V_TIT (التي مر على تفريغها أكثر من N يوم),',
            '           footer رقم التقرير / تاريخه هـ / م + page',
            '  CG$G_MAS_G (voyage): جمرك المصدر, جمرك الوصول, رقم الرحلة, تاريخها, خطاب التحويل, تاريخه, تاريخ الوصول, تاريخ التفريغ',
            '  G_MFST_NBR22 (manifest): رقم المانفيست, لسنة, تاريخ المانفيست, الباخرة, الوكيل الملاحي, رقم الرحلة,',
            '           تاريخ الوصول, تاريخ التفريغ, مانفيست النقل, تاريخ مانفيست النقل',
            '  G_OWNER_NBR (BL): مسلسل بوليصة, الرقم الأصلي, المالك, عدد الأصناف, عدد الحاويات, وزن البوليصة,',
            '           تصنيف الشحنة, بلد الشحن, ميناء الشحن, مرحلة البوليصة',
            '  CG$G_DET_G (items): ' + ', '.join(SPSS8421_ITEM_HEADINGS)],
    formulas=impr.PORT_NAME_TRIGGER,
    vars=r"""        v_p_curr_port_cd2      VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_p_sta_cd             VARCHAR2 (100) := NVL (TRIM (P_PARAMETER2), '1');
        v_p_count_num          VARCHAR2 (100) := TRIM (P_PARAMETER3);
        v_p_unld_dt            DATE := TO_DATE (TRIM (P_PARAMETER4), 'YYYY-MM-MI');
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER5);
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER6;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER7;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_prev_vyg             VARCHAR2 (4000);  -- CG$G_MAS_G اللي فات (break)
        v_prev_mfst            VARCHAR2 (4000);  -- G_MFST_NBR22 اللي فات
        v_prev_bl              VARCHAR2 (4000);  -- G_OWNER_NBR اللي فات
        v_key                  VARCHAR2 (4000);
        v_do_nbr               VARCHAR2 (100);   -- placeholders of CF_CG$G_DET_G
        v_do_iss_dt            DATE;
        v_dcltn_isn            VARCHAR2 (100);
        v_lic_nbr              VARCHAR2 (100);
        v_dcltn_status         VARCHAR2 (4000);
        v_dcltn_dt             DATE;
""",
    init="\n        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);\n",
    header=impr.standard_header(subtitle="' التي مر على تفريغها أكثر من ' || v_p_count_num || '  يوم '"),
    data=r"""
        -- CG$Q_DLVRD_ITEMS من الـ RDF، نفس الـ FROM / WHERE + &P_STA_CD1 / &P_ADD_WHERE كشروط على P_STA_CD
        FOR q IN (SELECT STL.VYG_NBR VYG_NBR2, STL.VYG_DT VYG_DT, STL.TRNF_LETR_NBR, STL.LETR_SUB_NBR, STL.TRNF_LETR_DT,
                         STL.VYG_ARVL_DT, STL.VYG_UNLD_DT, STM.VYG_MFST_NBR VYG_MFST_NBR, STM.VYG_MFST_DT VYG_MFST_DT,
                         SDP.PORT_NAME SDP_PORT_NAME, L_SDP.PORT_NAME SDP_PORT_NAME2, VB.MFST_NBR MFST_NBR22,
                         VM.MFST_YEAR VM_MFST_YEAR, VM.VYG_NBR VYG_NBR, L_SHAG.AGNT_ARBC_NAME L_SHAG_AGNT_ARBC_NAME,
                         L_SHP.VSSL_ARBC_NAME L_SHP_VSSL_ARBC_NAME, VB.MFST_DT MFST_DT22, VM.ARRVL_DT ARRVL_DT,
                         VM.UNLD_DT VM_UNLD_DT, VB.BL_SEQ BL_SEQ22, CG1.RV_MEANING SHPMT_TYPE_CDM, VB.BL_NBR BL_NBR,
                         L_CTRY.CRTY_ARBC_NAME L_CTRY_CRTY_ARBC_NAME, L_FP.PORT_ENG_NAME L_FP_PORT_ENG_NAME,
                         CG12.RV_MEANING BL_STG_CDM, BO.OWNER_NAME OWNER_NAME, VB.BL_CNTNRS_QTY BL_CNTNRS_QTY,
                         VB.BL_TOT_KG_WGT BL_TOT_KG_WGT, VBI.ITEM_SEQ ITEM_SEQ2, VBI.ITEM_GDS_DESC ITEM_GDS_DESC,
                         VBI.CNTNR_SEQ CNTNR_SEQ2, VC.CNTNR_MRK CNTNR_MRK, L_CNTT.CNTNR_TYPE L_CNTT_CNTNR_TYPE,
                         CG.RV_MEANING STRG_LOC_CDM, VBI.ITEM_MARK ITEM_MARK, VB.BL_TOT_ITEMS BL_TOT_ITEMS,
                         VB.BL_STA_CD BL_STA_CD
                    FROM SHPMTS_TRNFR_LETRS STL, SHPMTS_TRNFR_ITEMS STI, SHPMTS_TRNFR_MFSTS STM, SD_PORTS SDP,
                         SD_PORTS L_SDP, CG_REF_CODES CG12, CG_REF_CODES CG1, CG_REF_CODES CG, COUNTRIES L_CTRY,
                         FORIEGN_PORTS L_FP, BL_OWNERS BO, SHIPS L_SHP, SHPG_AGNTS L_SHAG, VSSL_MFSTS VM, VSSL_BLS VB,
                         CNTNR_TYPES L_CNTT, VSSL_CNTNRS VC, VSSL_BL_ITEMS VBI
                   WHERE STI.SRCE_PORT_CD = VBI.PORT_CD AND STI.MFST_TYPE = VBI.MFST_TYPE AND
                         STI.VSSL_MFST_NBR = VBI.MFST_NBR AND STI.VSSL_MFST_DT = VBI.MFST_DT AND
                         STI.BL_SEQ = VBI.BL_SEQ AND STI.BL_ITEM_SEQ = VBI.ITEM_SEQ AND
                         STI.SRCE_PORT_CD = STM.SRCE_PORT_CD AND STI.VYG_MFST_NBR = STM.VYG_MFST_NBR AND
                         STI.VYG_MFST_DT = STM.VYG_MFST_DT AND
                         STM.SRCE_PORT_CD = STL.SRCE_PORT_CD AND STM.VYG_NBR = STL.VYG_NBR AND STM.VYG_DT = STL.VYG_DT AND
                         STL.SRCE_PORT_CD = L_SDP.PORT_CD AND STL.DEST_PORT_CD = SDP.PORT_CD AND
                         VB.PORT_CD = VBI.PORT_CD AND VB.MFST_TYPE = VBI.MFST_TYPE AND VB.MFST_NBR = VBI.MFST_NBR AND
                         VB.MFST_DT = VBI.MFST_DT AND VB.BL_SEQ = VBI.BL_SEQ AND
                         VB.PORT_CD = VM.PORT_CD AND VB.MFST_TYPE = VM.MFST_TYPE AND VB.MFST_NBR = VM.MFST_NBR AND
                         VB.MFST_DT = VM.MFST_DT AND
                         VB.PORT_CD = BO.PORT_CD (+) AND VB.MFST_TYPE = BO.MFST_TYPE (+) AND VB.MFST_NBR = BO.MFST_NBR (+) AND
                         VB.MFST_DT = BO.MFST_DT (+) AND VB.OWNER_NBR = BO.OWNER_NBR (+) AND
                         VB.CTRY_CD = L_FP.CTRY_CD AND VB.FRGN_PORT_CD = L_FP.PORT_CD AND
                         VB.FRGN_PORT_TYPE_CD = L_FP.PORT_TYPE_CD AND
                         VBI.PORT_CD = VC.PORT_CD (+) AND VBI.MFST_TYPE = VC.MFST_TYPE (+) AND VBI.MFST_NBR = VC.MFST_NBR (+) AND
                         VBI.MFST_DT = VC.MFST_DT (+) AND VBI.CNTNR_SEQ = VC.CNTNR_SEQ (+) AND
                         VC.CNTNR_TYPE_CD = L_CNTT.CNTNR_TYPE_CD (+) AND
                         VM.SHPG_AGNT_NBR = L_SHAG.SHPG_AGNT_NBR (+) AND
                         VM.PORT_CD = L_SHP.PORT_CD AND VM.SHIP_CD = L_SHP.SHIP_CD AND
                         L_FP.CTRY_CD = L_CTRY.CTRY_CD AND
                         CG.RV_DOMAIN (+) = 'STRG_LOC' AND CG.RV_LOW_VALUE (+) = VBI.STRG_LOC_CD AND
                         CG1.RV_DOMAIN (+) = 'SHPMT_TYPE' AND CG1.RV_LOW_VALUE (+) = VB.SHPMT_TYPE_CD AND
                         CG12.RV_DOMAIN = 'BL_STAGES' AND CG12.RV_LOW_VALUE = VB.BL_STG_CD AND
                         VB.PORT_CD = v_p_curr_port_cd2 AND   -- spec D2 (RDF: no port, count: BETWEEN 1 AND 100)
                         STL.VYG_UNLD_DT < v_p_unld_dt AND   -- format trigger R_CG$G_MAS_G1 / CHECK_VAL count
                         VB.MFST_TYPE = 1 AND
                         -- &P_STA_CD1
                         (   (v_p_sta_cd = '1' AND VB.BL_STA_CD IN (0, 1, 21, 24))
                          OR (v_p_sta_cd = '2' AND VB.BL_STA_CD IN (2, 22))
                          OR (v_p_sta_cd = '3' AND VB.BL_STA_CD IN (0, 1, 21, 24, 2, 22))
                          OR (v_p_sta_cd = '4' AND VB.BL_STA_CD IN (0, 1, 21))
                          OR (v_p_sta_cd IN ('5', '6') AND VB.BL_STA_CD = 24)) AND
                         -- &P_ADD_WHERE
                         (   v_p_sta_cd NOT IN ('5', '6')
                          OR (v_p_sta_cd = '5' AND EXISTS (SELECT 1 FROM SEA_DLVY_ITEMS SDI, SEA_DLVY_ORDERS SDO
                                                            WHERE SDI.MFST_PORT_CD = VB.PORT_CD AND SDI.MFST_TYPE = VB.MFST_TYPE
                                                              AND SDI.MFST_NBR = VB.MFST_NBR AND SDI.MFST_DT = VB.MFST_DT
                                                              AND SDI.BL_SEQ = VB.BL_SEQ AND SDO.PORT_CD = SDI.PORT_CD
                                                              AND SDO.SHPG_AGNT_NBR = SDI.SHPG_AGNT_NBR
                                                              AND SDO.DO_NBR = SDI.DO_NBR AND SDO.DO_ISS_DT = SDI.DO_ISS_DT
                                                              AND SDO.DCLTN_ISN IS NULL))
                          OR (v_p_sta_cd = '6' AND EXISTS (SELECT 1 FROM SEA_DLVY_ITEMS SDI, SEA_DLVY_ORDERS SDO, DECLARATIONS DC
                                                            WHERE SDI.MFST_PORT_CD = VB.PORT_CD AND SDI.MFST_TYPE = VB.MFST_TYPE
                                                              AND SDI.MFST_NBR = VB.MFST_NBR AND SDI.MFST_DT = VB.MFST_DT
                                                              AND SDI.BL_SEQ = VB.BL_SEQ AND SDO.PORT_CD = SDI.PORT_CD
                                                              AND SDO.SHPG_AGNT_NBR = SDI.SHPG_AGNT_NBR
                                                              AND SDO.DO_NBR = SDI.DO_NBR AND SDO.DO_ISS_DT = SDI.DO_ISS_DT
                                                              AND SDO.PORT_CD = DC.PORT_CD AND SDO.DCLTN_ISN = DC.DCLTN_ISN
                                                              AND DC.DCLTN_STA_CD <> 9)))
                   ORDER BY STL.VYG_DT, STL.VYG_NBR, STL.TRNF_LETR_NBR, STL.LETR_SUB_NBR, VB.MFST_NBR, VB.MFST_DT,
                            STM.VYG_MFST_NBR, VB.BL_SEQ, VBI.ITEM_SEQ)
        LOOP
            -- CG$G_MAS_G (voyage / transfer letter)
            v_key := q.VYG_NBR2 || '|' || TO_CHAR (q.VYG_DT, 'YYYYMMDDHH24MISS') || '|' || q.TRNF_LETR_NBR || '|' || q.LETR_SUB_NBR;
            IF v_prev_vyg IS NULL OR v_prev_vyg <> v_key THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_vyg := v_key;
                v_prev_mfst := NULL;
                v_prev_bl := NULL;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:2px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('جمرك المصدر :', q.SDP_PORT_NAME2) || '</td><td colspan="3">'
                                         || LABEL_VALUE ('جمرك الوصول :', q.SDP_PORT_NAME) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('رقم الرحلة :', q.VYG_NBR2) || '</td><td>'
                                         || LABEL_VALUE ('تاريخها :', TO_CHAR (q.VYG_DT, 'MI-MM-RRRR')) || '</td><td>'
                                         || LABEL_VALUE ('خطاب التحويل :', q.TRNF_LETR_NBR || '/' || q.LETR_SUB_NBR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخه :', TO_CHAR (q.TRNF_LETR_DT, 'MI-MM-RRRR')) || '</td></tr><tr><td colspan="2">'
                                         || LABEL_VALUE ('تاريخ الوصول :', TO_CHAR (q.VYG_ARVL_DT, 'MI-MM-RRRR')) || '</td><td colspan="2">'
                                         || LABEL_VALUE ('تاريخ التفريغ :', TO_CHAR (q.VYG_UNLD_DT, 'MI-MM-RRRR'))
                                         || '</td></tr></tbody></table>');
            END IF;
            -- G_MFST_NBR22 (vessel manifest)
            v_key := v_prev_vyg || '|' || q.MFST_NBR22 || '|' || TO_CHAR (q.MFST_DT22, 'YYYYMMDDHH24MISS')
                     || '|' || q.VYG_MFST_NBR || '|' || TO_CHAR (q.VYG_MFST_DT, 'YYYYMMDDHH24MISS');
            IF v_prev_mfst IS NULL OR v_prev_mfst <> v_key THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_mfst := v_key;
                v_prev_bl := NULL;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:1px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('رقم المانفيست :', q.MFST_NBR22) || '</td><td>'
                                         || LABEL_VALUE ('لسنة :', q.VM_MFST_YEAR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ المانفيست :', TO_CHAR (q.MFST_DT22, 'MI-MM-RRRR')) || '</td><td>'
                                         || LABEL_VALUE ('الباخرة :', q.L_SHP_VSSL_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('الوكيل الملاحي :', q.L_SHAG_AGNT_ARBC_NAME) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('رقم الرحلة :', q.VYG_NBR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ الوصول :', TO_CHAR (q.ARRVL_DT, 'MI-MM-RRRR')) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ التفريغ :', TO_CHAR (q.VM_UNLD_DT, 'MI-MM-RRRR')) || '</td><td>'
                                         || LABEL_VALUE ('مانفيست النقل :', q.VYG_MFST_NBR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ مانفيست النقل :', TO_CHAR (q.VYG_MFST_DT, 'MI-MM-RRRR'))
                                         || '</td></tr></tbody></table>');
            END IF;
            -- G_OWNER_NBR (BL) + header of the items table
            v_key := v_prev_mfst || '|' || q.BL_SEQ22;
            IF v_prev_bl IS NULL OR v_prev_bl <> v_key THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_bl := v_key;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                         || LABEL_VALUE ('مسلسل بوليصة :', q.BL_SEQ22) || '</td><td>'
                                         || LABEL_VALUE ('الرقم الأصلي :', q.BL_NBR) || '</td><td>'
                                         || LABEL_VALUE ('المالك :', q.OWNER_NAME) || '</td><td>'
                                         || LABEL_VALUE ('عدد الأصناف :', q.BL_TOT_ITEMS) || '</td><td>'
                                         || LABEL_VALUE ('عدد الحاويات :', q.BL_CNTNRS_QTY) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('وزن البوليصة :', q.BL_TOT_KG_WGT) || '</td><td>'
                                         || LABEL_VALUE ('تصنيف الشحنة :', q.SHPMT_TYPE_CDM) || '</td><td>'
                                         || LABEL_VALUE ('بلد الشحن :', q.L_CTRY_CRTY_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('ميناء الشحن :', q.L_FP_PORT_ENG_NAME) || '</td><td>'
                                         || LABEL_VALUE ('مرحلة البوليصة :', q.BL_STG_CDM) || '</td></tr></tbody></table>');
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>""" + '</th><th>'.join(SPSS8421_ITEM_HEADINGS) + r"""</th></tr></thead><tbody>');
            END IF;
            -- CF_CG$G_DET_G: delivery order / declaration of the item (BL_STA_CD 24 only)
            v_do_nbr := NULL; v_do_iss_dt := NULL; v_dcltn_isn := NULL; v_lic_nbr := NULL;
            v_dcltn_status := NULL; v_dcltn_dt := NULL;
            IF q.BL_STA_CD = 24 THEN
                BEGIN
                    IF v_p_sta_cd = '5' THEN""" + SPSS8421_DET_SELECT % ('', '', '', '') + r"""
                    ELSIF v_p_sta_cd = '6' THEN""" + SPSS8421_DET_SELECT % (SPSS8421_DCLTN + (
        ' AND\n                               SEA_DLVY_ORDERS.PORT_CD = DECLARATIONS.PORT_CD AND SEA_DLVY_ORDERS.DCLTN_ISN = DECLARATIONS.DCLTN_ISN AND'
        '\n                               DECLARATIONS.DCLTN_TYPE_CD = DCLTN_STATUS.DCLTN_TYPE_CD AND DECLARATIONS.DCLTN_STA_CD = DCLTN_STATUS.DCLTN_STA_CD',)) + r"""
                    ELSE""" + SPSS8421_DET_SELECT % (SPSS8421_DCLTN + (
        ' AND\n                               SEA_DLVY_ORDERS.PORT_CD = DECLARATIONS.PORT_CD (+) AND SEA_DLVY_ORDERS.DCLTN_ISN = DECLARATIONS.DCLTN_ISN (+) AND'
        '\n                               DECLARATIONS.DCLTN_TYPE_CD = DCLTN_STATUS.DCLTN_TYPE_CD (+) AND DECLARATIONS.DCLTN_STA_CD = DCLTN_STATUS.DCLTN_STA_CD (+)',)) + r"""
                    END IF;
                EXCEPTION
                    WHEN OTHERS THEN   -- RDF: WHEN OTHERS THEN return(1) - the cells stay empty
                        v_do_nbr := NULL; v_do_iss_dt := NULL; v_dcltn_isn := NULL; v_lic_nbr := NULL;
                        v_dcltn_status := NULL; v_dcltn_dt := NULL;
                END;
            END IF;
            -- CG$G_DET_G (one item)
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.ITEM_SEQ2) || HTML_CELL (q.ITEM_GDS_DESC, 'text-align:right;')
                                     || HTML_CELL (q.CNTNR_SEQ2) || HTML_CELL (q.CNTNR_MRK)
                                     || HTML_CELL (q.L_CNTT_CNTNR_TYPE) || HTML_CELL (v_do_nbr)
                                     || HTML_CELL (TO_CHAR (v_do_iss_dt, 'MI-MM-RRRR'))
                                     || HTML_CELL (v_dcltn_status, 'text-align:right;') || HTML_CELL (v_dcltn_isn)
                                     || HTML_CELL (TO_CHAR (v_dcltn_dt, 'MI-MM-RRRR')) || HTML_CELL (v_lic_nbr)
                                     || HTML_CELL (q.STRG_LOC_CDM, 'text-align:right;') || HTML_CELL (q.ITEM_MARK) || '</tr>');
        END LOOP;
        IF v_prev_bl IS NOT NULL THEN
            dbms_lob.append (retVal, '</tbody></table>');
        END IF;
""")


# ----------------------------------------------------------------------------- spss8424 (report screen SPSS8424)
# Notice to the owner of one BL moved on a transfer voyage (إخطار بمضي المدة النظامية): RDF groups CG$G_MAS_G (transfer
# voyage + transfer manifest) / G_BL_NBR (vessel manifest + BL letter head) / G_BL_SEQ2 / CG$G_DET_G (items), letter
# text (article 167), signature of the customs director + CF_PORT_MANAGER, copies.
SPSS8424_LETTER_TEXT = ('نظرا لمضي المدة النظامية على الرسالة الموضحة بعالية دون ان يتقدم أحد لإستلامها , نأمل مراجعة '
                        'الجمرك لإتمام الإجراءات الجمركية عليها وإستلامها فى خلال خمسة عشر يوما من تاريخ هذا الإخطار '
                        'وإلا سيضطر الجمرك الى البدء فى إجراءات بيعها بالمزاد العلني طبقا للمادة ( 167 ) من نظام الجمارك '
                        '...........................')
SPSS8424_ITEM_HEADINGS = ('مسلسل', 'وصف الصنف', 'م.الحاوية', 'علامة الحاوية', 'نوع الحاوية', 'نوع الطرد', 'الكمية',
                          'العلامة /الشاسيه')
SPSS8424 = dict(
    name='SPSS8424', folder='SPSS8424', file='SPSS8424.xml', date='2026-12-15',
    query='CG$Q_VSSL_BL_ITEMS (SHPMTS_TRNFR_LETRS, SHPMTS_TRNFR_ITEMS, SHPMTS_TRNFR_MFSTS, SD_PORTS x2, SHPG_AGNTS, SHIPS, '
          'VSSL_MFSTS, BL_OWNERS (+), COUNTRIES, FORIEGN_PORTS, VSSL_BLS, PKG_TYPES, CNTNR_TYPES (+), VSSL_CNTNRS (+), '
          'VSSL_BL_ITEMS) + CF_PORT_MANAGER',
    title='تقرير بوالص تخص وكيل الشحن / مالك على رحلة',   # XML P_MODULE_NAME = SPSS8422 text (review D6)
    caller='page 8424 through SPSS8424.PRINT_SPSS8424_ARD (ardpdf link; plsql/SPSS8424/spss8424_body.sql).',
    params=[('P_CURR_PORT_CD', 'جمرك المستخدم (اسم الجمرك في الهيدر وفي «مدير عام جمرك»)'),
            ('P_CURR_PORT_CD2', 'جمرك المصدر (P_PORT_CD في الشاشة أو جمرك المستخدم)'),
            ('P_VYG_NBR', 'رقم رحلة النقل'),
            ('P_VYG_DT', 'تاريخ الرحلة هجري YYYY-MM-MI'),
            ('P_VYG_MFST_NBR', 'رقم مانفيست القطار'),
            ('P_VYG_MFST_DT', 'تاريخ مانفيست القطار هجري YYYY-MM-MI'),
            ('P_BL_SEQ', 'مسلسل البوليصة'),
            ('P_OWNER_ADDRESS', 'عنوان المالك من الشاشة (F_OWNER_ADRS: لو مش فاضي بيحل محل OWNER_ADRS)'),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير')],
    notes=['الـ FROM / WHERE زي CG$Q_VSSL_BL_ITEMS بالحرف؛ التواريخ بتتقارن باليوم الهجري (TO_CHAR MI-MM-RRRR في '
           'الـ RDF) والـ BL_SEQ كنص (TO_CHAR) عشان القيمة المكتوبة باليد. نفس الشروط في عدّ الشاشة (SPSS8424.bl_count).',
           'الخطاب: الهيدر وبيانات الرحلة ومانفيست النقل وبيانات البوليصة والأصناف والـ «المكرم / العنوان» والنص (المادة 167) '
           'والتوقيع (CF_PORT_MANAGER من SC_PORT_SETTING) والصور زي ترتيب الـ RDF.',
           'BeforeReport (ALTER SESSION NLS_DATE_FORMAT) مش لازم: التواريخ بتتكتب بـ TO_CHAR صريح.'],
    decls=impr.PORT_NAME_TRIGGER_DECL,
    layout=['Layout of SPSS8424.rdf (main section, letter, right to left):',
            '  margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name (V_PORT_NAME_SEC1), الرقم /',
            '           التاريخ / المرفقات, title P_MODULE_NAME, footer رقم التقرير / تاريخه',
            '  CG$G_MAS_G: جمرك (V_PORT_NAME_SEC1_SEC1), (قسم المنافست), جمرك المصدر, جمرك الوصول, الرحلة, تاريخها,',
            '           خطاب التحويل / LETR_SUB_NBR, التاريخ, تاريخ الوصول, تاريخ التفريغ, مانفيست النقل, تاريخه',
            '  G_BL_NBR: (إخطار بمضي المدة النظاميه), إسم واسطة النقل, تاريخ الورود هـ, جهة الورود, ميناء, بوليصة الشحن رقم,',
            '           التاريخ (VM_UNLD_DT), رقم الطريق (MFST_NBR2 / MFST_YEAR / MFST_DT2), رقم الرحلة',
            '  G_BL_SEQ2: مسلسل البوليصة, الوكيل الملاحي, عدد الأصناف, عدد الحاويات (BL_CNTNRS_QTY)',
            '  CG$G_DET_G: ' + ', '.join(SPSS8424_ITEM_HEADINGS),
            '  letter : المكرم OWNER_NAME, العنوان OWNER_ADRS (P_OWNER_ADDRESS), بعد التحيه, text, ولكم تحياتنا,',
            '           مدير عام جمرك (V_PORT_NAME_SEC1_SEC3) + CF_PORT_MANAGER, صورة للصادر العام / للمنافيست / لقسم المتروكات'],
    formulas=impr.PORT_NAME_TRIGGER,
    vars=r"""        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_p_curr_port_cd2      VARCHAR2 (100) := TRIM (P_PARAMETER2);
        v_p_vyg_nbr            VARCHAR2 (100) := TRIM (P_PARAMETER3);
        v_p_vyg_dt             DATE := TO_DATE (TRIM (P_PARAMETER4), 'YYYY-MM-MI');
        v_p_vyg_mfst_nbr       VARCHAR2 (100) := TRIM (P_PARAMETER5);
        v_p_vyg_mfst_dt        DATE := TO_DATE (TRIM (P_PARAMETER6), 'YYYY-MM-MI');
        v_p_bl_seq             VARCHAR2 (100) := TRIM (P_PARAMETER7);
        v_p_owner_address      VARCHAR2 (4000) := P_PARAMETER8;
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER9;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER10;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1 / _SEC1_SEC1
        v_director_port        VARCHAR2 (100);   -- V_PORT_NAME_SEC1_SEC3
        v_port_manager         VARCHAR2 (1000);  -- CF_PORT_MANAGER
        v_first                BOOLEAN := TRUE;
        v_owner_name           VARCHAR2 (4000);
        v_owner_adrs           VARCHAR2 (4000);
""",
    init=r"""
        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        -- V_PORT_NAME_SEC1_SEC3FormatTrigger: port name of P_CURR_PORT_CD also at head office (NO_DATA_FOUND = empty)
        SELECT MAX (PORT_NAME) INTO v_director_port FROM SD_PORTS WHERE PORT_CD = v_p_curr_port_cd;
        -- CF_PORT_MANAGERFormula (WHEN OTHERS = NULL: more than one row gives no name, as the RDF)
        BEGIN
            SELECT VAR_VALUE INTO v_port_manager FROM SC_PORT_SETTING WHERE VAR_NAME = 'PORT_MANAGER_NAME';
        EXCEPTION
            WHEN OTHERS THEN v_port_manager := NULL;
        END;
""",
    header=impr.standard_header(),
    data=r"""
        -- CG$Q_VSSL_BL_ITEMS من الـ RDF (أعمدة الـ layout)، نفس الـ FROM / WHERE
        FOR q IN (SELECT ' '||L_SDP.PORT_NAME SDP_PORT_NAME2,
                         ' '||SDP.PORT_NAME SDP_PORT_NAME,
                         STL.VYG_NBR VYG_NBR2,
                         STL.VYG_DT VYG_DT,
                         STL.TRNF_LETR_NBR TRNF_LETR_NBR,
                         STL.LETR_SUB_NBR LETR_SUB_NBR,
                         STL.TRNF_LETR_DT TRNF_LETR_DT,
                         STL.VYG_ARVL_DT VYG_ARVL_DT,
                         STL.VYG_UNLD_DT VYG_UNLD_DT,
                         ' '||L_SHP.VSSL_ARBC_NAME L_SHP_VSSL_ARBC_NAME,
                         VM.ARRVL_DT ARRVL_DT,
                         ' '||L_CTRY.CRTY_ARBC_NAME L_CTRY_CRTY_ARBC_NAME,
                         ' '||L_FP.PORT_ENG_NAME L_FP_PORT_ENG_NAME,
                         VB.BL_NBR BL_NBR,
                         VM.UNLD_DT VM_UNLD_DT,
                         VB.MFST_NBR MFST_NBR2,
                         VM.MFST_YEAR VM_MFST_YEAR,
                         VB.MFST_DT MFST_DT2,
                         VM.VYG_NBR VYG_NBR,
                         VB.BL_SEQ BL_SEQ2,
                         ' '||L_SHAG.AGNT_ARBC_NAME L_SHAG_AGNT_ARBC_NAME,
                         VB.BL_TOT_ITEMS BL_TOT_ITEMS,
                         VB.BL_CNTNRS_QTY BL_CNTNRS_QTY,
                         VBI.ITEM_SEQ ITEM_SEQ,
                         ' '||VBI.ITEM_GDS_DESC ITEM_GDS_DESC,
                         VBI.CNTNR_SEQ CNTNR_SEQ2,
                         VC.CNTNR_MRK CNTNR_MRK,
                         L_CNTT.CNTNR_TYPE L_CNTT_CNTNR_TYPE,
                         VBI.ACTL_QTY ACTL_QTY,
                         ' '||L_PT.PKG_TYPE_DESC L_PT_PKG_TYPE_DESC,
                         VBI.ITEM_MARK ITEM_MARK,
                         ' '||DECODE (BO.OWNER_NAME, NULL, BO.OWNER_ENG_NAME, BO.OWNER_NAME) OWNER_NAME,
                         ' '||BO.OWNER_ADRS OWNER_ADRS
                    FROM SHPMTS_TRNFR_LETRS STL,
                         SHPMTS_TRNFR_ITEMS STI,
                         SHPMTS_TRNFR_MFSTS STM,
                         SD_PORTS SDP,
                         SD_PORTS L_SDP,
                         SHPG_AGNTS L_SHAG,
                         SHIPS L_SHP,
                         VSSL_MFSTS VM,
                         BL_OWNERS BO,
                         COUNTRIES L_CTRY,
                         FORIEGN_PORTS L_FP,
                         VSSL_BLS VB,
                         PKG_TYPES L_PT,
                         CNTNR_TYPES L_CNTT,
                         VSSL_CNTNRS VC,
                         VSSL_BL_ITEMS VBI
                   WHERE STI.SRCE_PORT_CD = VBI.PORT_CD AND
                         STI.MFST_TYPE = VBI.MFST_TYPE AND
                         STI.VSSL_MFST_NBR = VBI.MFST_NBR AND
                         STI.VSSL_MFST_DT = VBI.MFST_DT AND
                         STI.BL_SEQ = VBI.BL_SEQ AND
                         STI.BL_ITEM_SEQ = VBI.ITEM_SEQ AND
                         STI.SRCE_PORT_CD = STM.SRCE_PORT_CD AND
                         STI.VYG_MFST_NBR = STM.VYG_MFST_NBR AND
                         STI.VYG_MFST_DT = STM.VYG_MFST_DT AND
                         STM.SRCE_PORT_CD = STL.SRCE_PORT_CD AND
                         STM.VYG_NBR = STL.VYG_NBR AND
                         STM.VYG_DT = STL.VYG_DT AND
                         STL.SRCE_PORT_CD = v_p_curr_port_cd2 AND
                         STL.VYG_NBR = v_p_vyg_nbr AND
                         TO_CHAR (STL.VYG_DT, 'YYYY-MM-MI') = TO_CHAR (v_p_vyg_dt, 'YYYY-MM-MI') AND
                         STM.VYG_MFST_NBR = v_p_vyg_mfst_nbr AND
                         TO_CHAR (STM.VYG_MFST_DT, 'YYYY-MM-MI') = TO_CHAR (v_p_vyg_mfst_dt, 'YYYY-MM-MI') AND
                         STL.SRCE_PORT_CD = L_SDP.PORT_CD AND
                         STL.DEST_PORT_CD = SDP.PORT_CD AND
                         TO_CHAR (VB.BL_SEQ) = v_p_bl_seq AND
                         VBI.PORT_CD = VC.PORT_CD (+) AND
                         VBI.MFST_TYPE = VC.MFST_TYPE (+) AND
                         VBI.MFST_NBR = VC.MFST_NBR (+) AND
                         VBI.MFST_DT = VC.MFST_DT (+) AND
                         VBI.CNTNR_SEQ = VC.CNTNR_SEQ (+) AND
                         VC.CNTNR_TYPE_CD = L_CNTT.CNTNR_TYPE_CD (+) AND
                         VBI.PKG_TYPE_CD = L_PT.PKG_TYPE_CD AND
                         VBI.PORT_CD = VB.PORT_CD AND
                         VBI.MFST_TYPE = VB.MFST_TYPE AND
                         VBI.MFST_NBR = VB.MFST_NBR AND
                         VBI.MFST_DT = VB.MFST_DT AND
                         VBI.BL_SEQ = VB.BL_SEQ AND
                         VB.CTRY_CD = L_FP.CTRY_CD AND
                         VB.FRGN_PORT_CD = L_FP.PORT_CD AND
                         VB.FRGN_PORT_TYPE_CD = L_FP.PORT_TYPE_CD AND
                         L_FP.CTRY_CD = L_CTRY.CTRY_CD AND
                         VB.PORT_CD = BO.PORT_CD (+) AND
                         VB.MFST_TYPE = BO.MFST_TYPE (+) AND
                         VB.MFST_NBR = BO.MFST_NBR (+) AND
                         VB.MFST_DT = BO.MFST_DT (+) AND
                         VB.OWNER_NBR = BO.OWNER_NBR (+) AND
                         VB.PORT_CD = VM.PORT_CD AND
                         VB.MFST_TYPE = VM.MFST_TYPE AND
                         VB.MFST_NBR = VM.MFST_NBR AND
                         VB.MFST_DT = VM.MFST_DT AND
                         VM.PORT_CD = L_SHP.PORT_CD AND
                         VM.SHIP_CD = L_SHP.SHIP_CD AND
                         VM.SHPG_AGNT_NBR = L_SHAG.SHPG_AGNT_NBR
                   ORDER BY VBI.ITEM_SEQ)
        LOOP
            -- CG$G_MAS_G / G_BL_NBR / G_BL_SEQ2: one voyage, one transfer manifest, one BL (the filter is the whole
            -- key; a BL_SEQ found on two vessel manifests of the same transfer manifest prints the first head only)
            IF v_first THEN
                v_first := FALSE;
                v_owner_name := q.OWNER_NAME;
                v_owner_adrs := NVL (v_p_owner_address, q.OWNER_ADRS);   -- F_OWNER_ADRSFormatTrigger
                dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td colspan="4" style="text-align:center;">'
                                         || LABEL_VALUE ('جــمــرك :', v_port_name) || '   ( قــســم الـمـنــافـســت )</td></tr><tr><td>'
                                         || LABEL_VALUE ('جــمــرك الـمـصـــدر :', q.SDP_PORT_NAME2) || '</td><td>'
                                         || LABEL_VALUE ('جــمـــرك الــوصـول :', q.SDP_PORT_NAME) || '</td><td>'
                                         || LABEL_VALUE ('الرحلة :', q.VYG_NBR2) || '</td><td>'
                                         || LABEL_VALUE ('تاريخها :', TO_CHAR (q.VYG_DT, 'MI-MM-YYYY')) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('خطـاب التحويــل :', q.TRNF_LETR_NBR || ' / ' || q.LETR_SUB_NBR) || '</td><td>'
                                         || LABEL_VALUE ('التاريــخ :', TO_CHAR (q.TRNF_LETR_DT, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ الوصول :', TO_CHAR (q.VYG_ARVL_DT, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ التفريغ :', TO_CHAR (q.VYG_UNLD_DT, 'MI-MM-YYYY')) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('مانفيست النقل :', v_p_vyg_mfst_nbr) || '</td><td>'
                                         || LABEL_VALUE ('تاريخه :', TO_CHAR (v_p_vyg_mfst_dt, 'MI-MM-YYYY')) || '</td><td></td><td></td></tr>'
                                         || '<tr><td colspan="4" style="text-align:center;font-weight:bold;">( إخـطـار بـمـضـي الـمــدة الـنـظـامـيــه )</td></tr><tr><td>'
                                         || LABEL_VALUE ('إســم واسـطــة الـنـقــل :', q.L_SHP_VSSL_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('تـاريـخ الــورود :', TO_CHAR (q.ARRVL_DT, 'MI-MM-YYYY') || ' هــ') || '</td><td>'
                                         || LABEL_VALUE ('جـهــة الــورود :', q.L_CTRY_CRTY_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('ميناء :', q.L_FP_PORT_ENG_NAME) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('بـولـيصة الشحـن رقـم :', q.BL_NBR) || '</td><td>'
                                         || LABEL_VALUE ('الــتـــاريـــــــــخ :', TO_CHAR (q.VM_UNLD_DT, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('رقــم الـطـريــق :', q.MFST_NBR2 || ' / ' || q.VM_MFST_YEAR || '   '
                                                         || TO_CHAR (q.MFST_DT2, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('رقـــم الـرحـلـة :', q.VYG_NBR) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('مسلسل البوليصة :', q.BL_SEQ2) || '</td><td>'
                                         || LABEL_VALUE ('الوكيل الملاحي :', q.L_SHAG_AGNT_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('عـدد الأصنـاف :', q.BL_TOT_ITEMS) || '</td><td>'
                                         || LABEL_VALUE ('عدد الحاويات :', q.BL_CNTNRS_QTY) || '</td></tr></tbody></table>');
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>""" + '</th><th>'.join(SPSS8424_ITEM_HEADINGS) + r"""</th></tr></thead><tbody>');
            END IF;
            -- CG$G_DET_G: one item
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.ITEM_SEQ) || HTML_CELL (q.ITEM_GDS_DESC, 'text-align:right;')
                                     || HTML_CELL (q.CNTNR_SEQ2) || HTML_CELL (q.CNTNR_MRK) || HTML_CELL (q.L_CNTT_CNTNR_TYPE)
                                     || HTML_CELL (q.L_PT_PKG_TYPE_DESC, 'text-align:right;') || HTML_CELL (q.ACTL_QTY)
                                     || HTML_CELL (q.ITEM_MARK) || '</tr>');
        END LOOP;
        IF NOT v_first THEN
            dbms_lob.append (retVal, '</tbody></table>');
            -- the letter: addressee, fixed text, signature, copies
            dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                     || LABEL_VALUE ('الــمــكـــــرم :', v_owner_name) || '</td><td>'
                                     || LABEL_VALUE ('الـعـنــوان :', v_owner_adrs) || '</td></tr>'
                                     || '<tr><td colspan="2" style="font-weight:bold;">بعد التحيه :</td></tr>'
                                     || '<tr><td colspan="2" style="text-align:justify;line-height:1.8;">"""
         + SPSS8424_LETTER_TEXT + r"""</td></tr>'
                                     || '<tr><td colspan="2" style="text-align:center;">ولــكـــم تــحــيــاتــنــــــا   ,,,   ,,,</td></tr>'
                                     || '<tr><td></td><td>' || LABEL_VALUE ('مـديــر عـــام جـمــرك :', v_director_port) || '</td></tr>'
                                     || '<tr><td></td><td>' || APEX_ESCAPE.HTML (v_port_manager) || '</td></tr>'
                                     || '<tr><td colspan="2">صورة :- للـصـادر الـعـــام</td></tr>'
                                     || '<tr><td colspan="2">صورة :- لـلـمـنـافــيـســـت</td></tr>'
                                     || '<tr><td colspan="2">صورة :- لقسم المتروكـات</td></tr></tbody></table>');
        END IF;
""")


# ----------------------------------------------------------------------------- spss8425 (report screen SPSS8425)
# Transit-transfer BLs (VSSL_BLS type 1, status 23) closed by one action in a period, on transfer voyages:
# CG$Q_BL_ACTNS, groups CG$G_G1 (transfer voyage) -> G_MFST_NBR (vessel manifest) -> CG$G_G2 (BL rows),
# title P_MODULE_NAME + V_TIT, Landscape. No count summary in the layout (CS_CG$G_G1 only suppresses the frame).
SPSS8425_BL_HEADINGS = ('م البوليصة', 'الرقم الأصلي', 'المالك', 'رقم الوثيقة', 'تاريخها', 'وزن البوليصة',
                        'تصنيف الشحنة', 'بلد الشحن', 'ميناء الشحن')
SPSS8425 = dict(
    name='SPSS8425', folder='SPSS8425', file='SPSS8425.xml', date='2026-12-15',
    query='CG$Q_BL_ACTNS (SEA_BL_ACTNS, VSSL_BLS, SHPMTS_TRNFR_ITEMS / MFSTS / LETRS, SD_PORTS x2, VSSL_MFSTS, SHIPS, '
          'SHPG_AGNTS, FORIEGN_PORTS, COUNTRIES, BL_OWNERS (+), CG_REF_CODES (+) SHPMT_TYPE) + V_TIT',
    title='تقرير البوالص المتروكة و المسددة بطريقة محددة',   # SC_SYSTEM_OBJECTS 4154 (XML P_MODULE_NAME = SPSS8422 text - review D6)
    caller='page 8425 through SPSS8425.PRINT_SPSS8425_ARD (ardpdf link; plsql/SPSS8425/spss8425_body.sql).',
    params=[('P_CURR_PORT_CD2', 'جمرك المانفيست (P_PORT_CD في الشاشة أو جمرك المستخدم - review D2)'),
            ('P_ACTN_CD', 'طريقة السداد (SEA_BL_ACTNS.ACTN_CD)'),
            ('START_DT', "بداية الفترة ميلادي 'YYYY-MM-DD' (HIJDATE.TO_GREG في الفورم)"),
            ('END_DT', "نهاية الفترة ميلادي 'YYYY-MM-DD'"),
            ('HIJ_START_DT', "بداية الفترة هجري 'YYYY-MM-MI' (V_TIT)"),
            ('HIJ_END_DT', "نهاية الفترة هجري 'YYYY-MM-MI' (V_TIT)"),
            ('P_CURR_PORT_CD', 'جمرك المستخدم (اسم الجمرك في الهيدر بس، 99 = فاضي)'),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير')],
    notes=['الـ FROM / WHERE زي CG$Q_BL_ACTNS بالحرف (SELECT DISTINCT)؛ ACTN_DT BETWEEN تاريخين ميلادي من غير وقت '
           'زي الـ RDF (review D4).',
           'CG$G_G1 = رحلة النقل (جمرك المصدر / الوصول، الرحلة، خطاب التحويل، الوصول، التفريغ)، G_MFST_NBR = المانفيست، '
           'CG$G_G2 = البوالص (رقم الوثيقة RPT_NBR / تاريخها RPT_DT من SEA_BL_ACTNS).',
           'الترتيب: الـ RDF من غير ORDER BY؛ هنا مرتب بمفاتيح الجروبات عشان الـ breaks.',
           'BeforeReport (ALTER SESSION NLS_DATE_FORMAT) مش لازم: التواريخ بتتكتب بـ TO_CHAR صريح.'],
    decls=impr.PORT_NAME_TRIGGER_DECL,
    layout=['Layout of SPSS8425.rdf (Landscape, right to left):',
            '  margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name (V_PORT_NAME_SEC1), الرقم /',
            '           التاريخ / المرفقات, title P_MODULE_NAME + V_TIT (من تاريخ .. الى تاريخ), footer رقم التقرير / تاريخه',
            '  CG$G_G1 (transfer voyage): جمرك المصدر / جمرك الوصول / الرحلة / تاريخها / خطاب التحويل / تاريخها /',
            '           تاريخ الوصول / تاريخ التفريغ',
            '  G_MFST_NBR (manifest): رقم المانفيست / لسنة / تاريخ المانفيست / الباخرة / رقم الرحلة / الوكيل الملاحي /',
            '           تاريخ الوصول للميناء / تاريخ انتهاء التفريغ',
            '  CG$G_G2 (BL): ' + ', '.join(SPSS8425_BL_HEADINGS)],
    formulas=impr.PORT_NAME_TRIGGER,
    vars=r"""        v_p_curr_port_cd2      VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_p_actn_cd            VARCHAR2 (100) := TRIM (P_PARAMETER2);
        v_start_dt             DATE := TO_DATE (P_PARAMETER3, 'YYYY-MM-DD');
        v_end_dt               DATE := TO_DATE (P_PARAMETER4, 'YYYY-MM-DD');
        v_hij_start_dt         DATE := TO_DATE (P_PARAMETER5, 'YYYY-MM-MI');
        v_hij_end_dt           DATE := TO_DATE (P_PARAMETER6, 'YYYY-MM-MI');
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER7);
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER8;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER9;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_tit                  VARCHAR2 (200);   -- V_TIT
        v_prev_vyg             VARCHAR2 (4000);  -- CG$G_G1 اللي فات (break)
        v_prev_mfst            VARCHAR2 (4000);  -- G_MFST_NBR اللي فات
        v_key                  VARCHAR2 (4000);
""",
    init=r"""
        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        -- V_TIT
        IF v_start_dt IS NOT NULL THEN
            v_tit := ' من تاريخ ' || TO_CHAR (v_hij_start_dt, 'MI-MM-YYYY') || ' الى تاريخ  ' || TO_CHAR (v_hij_end_dt, 'MI-MM-YYYY');
        END IF;
""",
    header=impr.standard_header(subtitle='v_tit'),
    data=r"""
        -- CG$Q_BL_ACTNS من الـ RDF، نفس الـ FROM / WHERE
        FOR q IN (SELECT DISTINCT
                         ' ' || L_SDP.PORT_NAME SDP_PORT_NAME2,
                         ' ' || SDP.PORT_NAME SDP_PORT_NAME,
                         STL.SRCE_PORT_CD SRCE_PORT_CD,
                         STL.VYG_NBR VYG_NBR1,
                         STL.VYG_DT VYG_DT,
                         STL.TRNF_LETR_NBR TRNF_LETR_NBR,
                         STL.LETR_SUB_NBR LETR_SUB_NBR,
                         STL.TRNF_LETR_DT TRNF_LETR_DT,
                         STL.VYG_ARVL_DT VYG_ARVL_DT,
                         STL.VYG_UNLD_DT VYG_UNLD_DT,
                         SBA.MFST_NBR MFST_NBR,
                         VM.MFST_YEAR VM_MFST_YEAR,
                         SBA.MFST_DT MFST_DT,
                         ' ' || L_SHP.VSSL_ARBC_NAME L_SHP_VSSL_ARBC_NAME,
                         ' ' || L_SHAG.AGNT_ARBC_NAME L_SHAG_AGNT_ARBC_NAME,
                         VM.VYG_NBR VYG_NBR,
                         VM.ARRVL_DT ARRVL_DT,
                         VM.UNLD_DT VM_UNLD_DT,
                         SBA.BL_SEQ BL_SEQ,
                         VB.BL_NBR BL_NBR,
                         ' ' || BO.OWNER_NAME OWNER_NAME,
                         VB.BL_TOT_KG_WGT BL_TOT_KG_WGT,
                         CG.RV_MEANING SHPMT_TYPE_CDM,
                         ' ' || L_CTRY.CRTY_ARBC_NAME L_CTRY_CRTY_ARBC_NAME,
                         ' ' || L_FP.PORT_ENG_NAME L_FP_PORT_ENG_NAME,
                         SBA.RPT_NBR RPT_NBR,
                         SBA.RPT_DT RPT_DT
                    FROM SHPMTS_TRNFR_LETRS STL,
                         SHPMTS_TRNFR_ITEMS STI,
                         SHPMTS_TRNFR_MFSTS STM,
                         SD_PORTS SDP,
                         SD_PORTS L_SDP,
                         CG_REF_CODES CG,
                         SHPG_AGNTS L_SHAG,
                         SHIPS L_SHP,
                         VSSL_MFSTS VM,
                         COUNTRIES L_CTRY,
                         FORIEGN_PORTS L_FP,
                         BL_OWNERS BO,
                         VSSL_BLS VB,
                         SEA_BL_ACTNS SBA
                   WHERE STI.SRCE_PORT_CD = VB.PORT_CD AND
                         STI.MFST_TYPE = VB.MFST_TYPE AND
                         STI.VSSL_MFST_NBR = VB.MFST_NBR AND
                         STI.VSSL_MFST_DT = VB.MFST_DT AND
                         STI.BL_SEQ = VB.BL_SEQ AND
                         STI.SRCE_PORT_CD = STM.SRCE_PORT_CD AND
                         STI.VYG_MFST_NBR = STM.VYG_MFST_NBR AND
                         STI.VYG_MFST_DT = STM.VYG_MFST_DT AND
                         STM.SRCE_PORT_CD = STL.SRCE_PORT_CD AND
                         STM.VYG_NBR = STL.VYG_NBR AND
                         STM.VYG_DT = STL.VYG_DT AND
                         STL.SRCE_PORT_CD = L_SDP.PORT_CD AND
                         STL.DEST_PORT_CD = SDP.PORT_CD AND
                         SBA.ACTN_CD = v_p_actn_cd AND
                         SBA.ACTN_DT BETWEEN v_start_dt AND v_end_dt AND
                         VB.PORT_CD = v_p_curr_port_cd2 AND
                         VB.MFST_TYPE = 1 AND
                         VB.BL_STA_CD = 23 AND
                         SBA.MFST_PORT_CD = VB.PORT_CD AND
                         SBA.MFST_TYPE = VB.MFST_TYPE AND
                         SBA.MFST_NBR = VB.MFST_NBR AND
                         SBA.MFST_DT = VB.MFST_DT AND
                         SBA.BL_SEQ = VB.BL_SEQ AND
                         VB.PORT_CD = BO.PORT_CD (+) AND
                         VB.MFST_TYPE = BO.MFST_TYPE (+) AND
                         VB.MFST_NBR = BO.MFST_NBR (+) AND
                         VB.MFST_DT = BO.MFST_DT (+) AND
                         VB.OWNER_NBR = BO.OWNER_NBR (+) AND
                         VB.CTRY_CD = L_FP.CTRY_CD AND
                         VB.FRGN_PORT_CD = L_FP.PORT_CD AND
                         VB.FRGN_PORT_TYPE_CD = L_FP.PORT_TYPE_CD AND
                         L_FP.CTRY_CD = L_CTRY.CTRY_CD AND
                         VB.PORT_CD = VM.PORT_CD AND
                         VB.MFST_TYPE = VM.MFST_TYPE AND
                         VB.MFST_NBR = VM.MFST_NBR AND
                         VB.MFST_DT = VM.MFST_DT AND
                         VM.PORT_CD = L_SHP.PORT_CD AND
                         VM.SHIP_CD = L_SHP.SHIP_CD AND
                         VM.SHPG_AGNT_NBR = L_SHAG.SHPG_AGNT_NBR AND
                         CG.RV_DOMAIN (+) = 'SHPMT_TYPE' AND CG.RV_LOW_VALUE (+) = VB.SHPMT_TYPE_CD
                   ORDER BY 3, 5, 4, 11, 13, 19)
        LOOP
            -- CG$G_G1: break on the transfer voyage
            v_key := q.SRCE_PORT_CD || '|' || q.VYG_NBR1 || '|' || TO_CHAR (q.VYG_DT, 'YYYYMMDDHH24MISS');
            IF v_prev_vyg IS NULL OR v_prev_vyg <> v_key THEN
                IF v_prev_mfst IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_vyg := v_key;
                v_prev_mfst := NULL;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:2px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('جمرك المصدر :', q.SDP_PORT_NAME2) || '</td><td>'
                                         || LABEL_VALUE ('جمرك الوصول :', q.SDP_PORT_NAME) || '</td><td>'
                                         || LABEL_VALUE ('الرحلة :', q.VYG_NBR1) || '</td><td>'
                                         || LABEL_VALUE ('تاريخها :', TO_CHAR (q.VYG_DT, 'MI-MM-YYYY')) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('خطاب التحويل :', q.TRNF_LETR_NBR || '/' || q.LETR_SUB_NBR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخها :', TO_CHAR (q.TRNF_LETR_DT, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ الوصول :', TO_CHAR (q.VYG_ARVL_DT, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ التفريغ :', TO_CHAR (q.VYG_UNLD_DT, 'MI-MM-YYYY'))
                                         || '</td></tr></tbody></table>');
            END IF;
            -- G_MFST_NBR: break on the vessel manifest
            v_key := v_prev_vyg || '|' || q.MFST_NBR || '|' || TO_CHAR (q.MFST_DT, 'YYYYMMDDHH24MISS');
            IF v_prev_mfst IS NULL OR v_prev_mfst <> v_key THEN
                IF v_prev_mfst IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_mfst := v_key;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                         || LABEL_VALUE ('رقم المانفيست :', q.MFST_NBR) || '</td><td>'
                                         || LABEL_VALUE ('لسنة :', q.VM_MFST_YEAR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ المانفيست :', TO_CHAR (q.MFST_DT, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('الباخرة :', q.L_SHP_VSSL_ARBC_NAME) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('رقـم الــرحـلــة :', q.VYG_NBR) || '</td><td>'
                                         || LABEL_VALUE ('الوكيل الملاحي :', q.L_SHAG_AGNT_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ الوصول للميناء :', TO_CHAR (q.ARRVL_DT, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ انتهاء التفريغ :', TO_CHAR (q.VM_UNLD_DT, 'MI-MM-YYYY'))
                                         || '</td></tr></tbody></table>');
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>""" + '</th><th>'.join(SPSS8425_BL_HEADINGS) + r"""</th></tr></thead><tbody>');
            END IF;
            -- CG$G_G2: one BL
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.BL_SEQ) || HTML_CELL (q.BL_NBR)
                                     || HTML_CELL (q.OWNER_NAME, 'text-align:right;') || HTML_CELL (q.RPT_NBR)
                                     || HTML_CELL (TO_CHAR (q.RPT_DT, 'MI-MM-YYYY')) || HTML_CELL (q.BL_TOT_KG_WGT)
                                     || HTML_CELL (q.SHPMT_TYPE_CDM) || HTML_CELL (q.L_CTRY_CRTY_ARBC_NAME, 'text-align:right;')
                                     || HTML_CELL (q.L_FP_PORT_ENG_NAME) || '</tr>');
        END LOOP;
        IF v_prev_mfst IS NOT NULL THEN
            dbms_lob.append (retVal, '</tbody></table>');
        END IF;
""")

# ----------------------------------------------------------------------------- spss8426 (report screen SPSS8426)
# Transfer BLs (VSSL_BLS type 1, status 22) with a SEA_BL_ACTNS action 1 / 9 in a period, on transfer voyages:
# CG$Q_BL_ACTNS, groups CG$G_G1 (transfer voyage) -> G_MFST_NBR (vessel manifest) -> CG$G_G2 (BL rows),
# title P_MODULE_NAME + V_TIT, Landscape. No count summary in the layout (CS_CG$G_G1 only suppresses the frame).
SPSS8426_BL_HEADINGS = ('م البوليصة', 'الرقم الأصلي', 'المالك', 'عدد الأصناف', 'عدد الحاويات', 'وزن البوليصة',
                        'تصنيف الشحنة', 'بلد الشحن', 'ميناء الشحن')
SPSS8426 = dict(
    name='SPSS8426', folder='SPSS8426', file='SPSS8426.xml', date='2026-12-15',
    query='CG$Q_BL_ACTNS (SEA_BL_ACTNS, VSSL_BLS, SHPMTS_TRNFR_ITEMS / MFSTS / LETRS, SD_PORTS x2, VSSL_MFSTS, SHIPS, '
          'SHPG_AGNTS, FORIEGN_PORTS, COUNTRIES, BL_OWNERS (+), CG_REF_CODES (+) SHPMT_TYPE) + V_TIT',
    title='تقرير المتروكات خلال فترة',   # P_MODULE_NAME of the XML (SC_SYSTEM_OBJECTS 4565 text differs - review D5)
    caller='page 8426 through SPSS8426.PRINT_SPSS8426_ARD (ardpdf link; plsql/SPSS8426/spss8426_body.sql).',
    params=[('P_CURR_PORT_CD2', 'جمرك المانفيست (P_PORT_CD في الشاشة أو جمرك المستخدم - review D2)'),
            ('START_DT', "بداية الفترة ميلادي 'YYYY-MM-DD' (HIJDATE.TO_GREG في الفورم)"),
            ('END_DT', "نهاية الفترة ميلادي 'YYYY-MM-DD'"),
            ('HIJ_START_DT', "بداية الفترة هجري 'YYYY-MM-MI' (V_TIT)"),
            ('HIJ_END_DT', "نهاية الفترة هجري 'YYYY-MM-MI' (V_TIT)"),
            ('P_CURR_PORT_CD', 'جمرك المستخدم (اسم الجمرك في الهيدر بس، 99 = فاضي)'),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير')],
    notes=['الـ FROM / WHERE زي CG$Q_BL_ACTNS بالحرف (SELECT DISTINCT)؛ ACTN_DT BETWEEN تاريخين ميلادي من غير وقت '
           'زي الـ RDF (review D4).',
           'CG$G_G1 = رحلة النقل (جمرك المصدر / الوصول، الرحلة، خطاب التحويل، الوصول، التفريغ)، G_MFST_NBR = المانفيست، '
           'CG$G_G2 = البوالص (عدد الأصناف / عدد الحاويات / الوزن).',
           'الترتيب: الـ RDF من غير ORDER BY؛ هنا مرتب بمفاتيح الجروبات عشان الـ breaks.',
           'BeforeReport (ALTER SESSION NLS_DATE_FORMAT) مش لازم: التواريخ بتتكتب بـ TO_CHAR صريح.'],
    decls=impr.PORT_NAME_TRIGGER_DECL,
    layout=['Layout of SPSS8426.rdf (Landscape, right to left):',
            '  margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name (V_PORT_NAME_SEC1), الرقم /',
            '           التاريخ / المرفقات, title P_MODULE_NAME + V_TIT (من تاريخ .. الى تاريخ), footer رقم التقرير / تاريخه',
            '  CG$G_G1 (transfer voyage): جمرك المصدر / جمرك الوصول / الرحلة / تاريخها / خطاب التحويل / تاريخها /',
            '           تاريخ الوصول / تاريخ التفريغ',
            '  G_MFST_NBR (manifest): رقم المانفيست / لسنة / تاريخ المانفيست / الباخرة / رقم الرحلة / الوكيل الملاحي /',
            '           تاريخ الوصول للميناء / تاريخ انتهاء التفريغ',
            '  CG$G_G2 (BL): ' + ', '.join(SPSS8426_BL_HEADINGS)],
    formulas=impr.PORT_NAME_TRIGGER,
    vars=r"""        v_p_curr_port_cd2      VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_start_dt             DATE := TO_DATE (P_PARAMETER2, 'YYYY-MM-DD');
        v_end_dt               DATE := TO_DATE (P_PARAMETER3, 'YYYY-MM-DD');
        v_hij_start_dt         DATE := TO_DATE (P_PARAMETER4, 'YYYY-MM-MI');
        v_hij_end_dt           DATE := TO_DATE (P_PARAMETER5, 'YYYY-MM-MI');
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER6);
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER7;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER8;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_tit                  VARCHAR2 (200);   -- V_TIT
        v_prev_vyg             VARCHAR2 (4000);  -- CG$G_G1 اللي فات (break)
        v_prev_mfst            VARCHAR2 (4000);  -- G_MFST_NBR اللي فات
        v_key                  VARCHAR2 (4000);
""",
    init=r"""
        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        -- V_TIT
        IF v_start_dt IS NOT NULL THEN
            v_tit := ' من تاريخ ' || TO_CHAR (v_hij_start_dt, 'MI-MM-YYYY') || ' الى تاريخ  ' || TO_CHAR (v_hij_end_dt, 'MI-MM-YYYY');
        END IF;
""",
    header=impr.standard_header(subtitle='v_tit'),
    data=r"""
        -- CG$Q_BL_ACTNS من الـ RDF، نفس الـ FROM / WHERE
        FOR q IN (SELECT DISTINCT
                         ' ' || L_SDP.PORT_NAME SDP_PORT_NAME2,
                         ' ' || SDP.PORT_NAME SDP_PORT_NAME,
                         STL.SRCE_PORT_CD SRCE_PORT_CD,
                         STL.VYG_NBR VYG_NBR1,
                         STL.VYG_DT VYG_DT,
                         STL.TRNF_LETR_NBR TRNF_LETR_NBR,
                         STL.LETR_SUB_NBR LETR_SUB_NBR,
                         STL.TRNF_LETR_DT TRNF_LETR_DT,
                         STL.VYG_ARVL_DT VYG_ARVL_DT,
                         STL.VYG_UNLD_DT VYG_UNLD_DT,
                         SBA.MFST_NBR MFST_NBR,
                         VM.MFST_YEAR VM_MFST_YEAR,
                         SBA.MFST_DT MFST_DT,
                         ' ' || L_SHP.VSSL_ARBC_NAME L_SHP_VSSL_ARBC_NAME,
                         ' ' || L_SHAG.AGNT_ARBC_NAME L_SHAG_AGNT_ARBC_NAME,
                         VM.VYG_NBR VYG_NBR,
                         VM.ARRVL_DT ARRVL_DT,
                         VM.UNLD_DT VM_UNLD_DT,
                         SBA.BL_SEQ BL_SEQ,
                         VB.BL_NBR BL_NBR,
                         ' ' || BO.OWNER_NAME OWNER_NAME,
                         VB.BL_TOT_ITEMS BL_TOT_ITEMS,
                         VB.BL_CNTNRS_QTY BL_CNTNRS_QTY,
                         VB.BL_TOT_KG_WGT BL_TOT_KG_WGT,
                         CG.RV_MEANING SHPMT_TYPE_CDM,
                         ' ' || L_CTRY.CRTY_ARBC_NAME L_CTRY_CRTY_ARBC_NAME,
                         ' ' || L_FP.PORT_ENG_NAME L_FP_PORT_ENG_NAME
                    FROM SHPMTS_TRNFR_LETRS STL,
                         SHPMTS_TRNFR_ITEMS STI,
                         SHPMTS_TRNFR_MFSTS STM,
                         SD_PORTS SDP,
                         SD_PORTS L_SDP,
                         CG_REF_CODES CG,
                         SHPG_AGNTS L_SHAG,
                         SHIPS L_SHP,
                         VSSL_MFSTS VM,
                         COUNTRIES L_CTRY,
                         FORIEGN_PORTS L_FP,
                         BL_OWNERS BO,
                         VSSL_BLS VB,
                         SEA_BL_ACTNS SBA
                   WHERE STI.SRCE_PORT_CD = VB.PORT_CD AND
                         STI.MFST_TYPE = VB.MFST_TYPE AND
                         STI.VSSL_MFST_NBR = VB.MFST_NBR AND
                         STI.VSSL_MFST_DT = VB.MFST_DT AND
                         STI.BL_SEQ = VB.BL_SEQ AND
                         STI.SRCE_PORT_CD = STM.SRCE_PORT_CD AND
                         STI.VYG_MFST_NBR = STM.VYG_MFST_NBR AND
                         STI.VYG_MFST_DT = STM.VYG_MFST_DT AND
                         STM.SRCE_PORT_CD = STL.SRCE_PORT_CD AND
                         STM.VYG_NBR = STL.VYG_NBR AND
                         STM.VYG_DT = STL.VYG_DT AND
                         STL.SRCE_PORT_CD = L_SDP.PORT_CD AND
                         STL.DEST_PORT_CD = SDP.PORT_CD AND
                         SBA.ACTN_CD IN (1, 9) AND
                         SBA.ACTN_DT BETWEEN v_start_dt AND v_end_dt AND
                         VB.PORT_CD = v_p_curr_port_cd2 AND
                         VB.MFST_TYPE = 1 AND
                         VB.BL_STA_CD = 22 AND
                         SBA.MFST_PORT_CD = VB.PORT_CD AND
                         SBA.MFST_TYPE = VB.MFST_TYPE AND
                         SBA.MFST_NBR = VB.MFST_NBR AND
                         SBA.MFST_DT = VB.MFST_DT AND
                         SBA.BL_SEQ = VB.BL_SEQ AND
                         VB.PORT_CD = BO.PORT_CD (+) AND
                         VB.MFST_TYPE = BO.MFST_TYPE (+) AND
                         VB.MFST_NBR = BO.MFST_NBR (+) AND
                         VB.MFST_DT = BO.MFST_DT (+) AND
                         VB.OWNER_NBR = BO.OWNER_NBR (+) AND
                         VB.CTRY_CD = L_FP.CTRY_CD AND
                         VB.FRGN_PORT_CD = L_FP.PORT_CD AND
                         VB.FRGN_PORT_TYPE_CD = L_FP.PORT_TYPE_CD AND
                         L_FP.CTRY_CD = L_CTRY.CTRY_CD AND
                         VB.PORT_CD = VM.PORT_CD AND
                         VB.MFST_TYPE = VM.MFST_TYPE AND
                         VB.MFST_NBR = VM.MFST_NBR AND
                         VB.MFST_DT = VM.MFST_DT AND
                         VM.PORT_CD = L_SHP.PORT_CD AND
                         VM.SHIP_CD = L_SHP.SHIP_CD AND
                         VM.SHPG_AGNT_NBR = L_SHAG.SHPG_AGNT_NBR AND
                         CG.RV_DOMAIN (+) = 'SHPMT_TYPE' AND CG.RV_LOW_VALUE (+) = VB.SHPMT_TYPE_CD
                   ORDER BY 3, 5, 4, 11, 13, 19)
        LOOP
            -- CG$G_G1: break on the transfer voyage
            v_key := q.SRCE_PORT_CD || '|' || q.VYG_NBR1 || '|' || TO_CHAR (q.VYG_DT, 'YYYYMMDDHH24MISS');
            IF v_prev_vyg IS NULL OR v_prev_vyg <> v_key THEN
                IF v_prev_mfst IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_vyg := v_key;
                v_prev_mfst := NULL;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:2px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('جمرك المصدر :', q.SDP_PORT_NAME2) || '</td><td>'
                                         || LABEL_VALUE ('جمرك الوصول :', q.SDP_PORT_NAME) || '</td><td>'
                                         || LABEL_VALUE ('الرحلة :', q.VYG_NBR1) || '</td><td>'
                                         || LABEL_VALUE ('تاريخها :', TO_CHAR (q.VYG_DT, 'MI-MM-YYYY')) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('خطاب التحويل :', q.TRNF_LETR_NBR || '/' || q.LETR_SUB_NBR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخها :', TO_CHAR (q.TRNF_LETR_DT, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ الوصول :', TO_CHAR (q.VYG_ARVL_DT, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ التفريغ :', TO_CHAR (q.VYG_UNLD_DT, 'MI-MM-YYYY'))
                                         || '</td></tr></tbody></table>');
            END IF;
            -- G_MFST_NBR: break on the vessel manifest
            v_key := v_prev_vyg || '|' || q.MFST_NBR || '|' || TO_CHAR (q.MFST_DT, 'YYYYMMDDHH24MISS');
            IF v_prev_mfst IS NULL OR v_prev_mfst <> v_key THEN
                IF v_prev_mfst IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_mfst := v_key;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                         || LABEL_VALUE ('رقم المانفيست :', q.MFST_NBR) || '</td><td>'
                                         || LABEL_VALUE ('لسنة :', q.VM_MFST_YEAR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ المانفيست :', TO_CHAR (q.MFST_DT, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('الباخرة :', q.L_SHP_VSSL_ARBC_NAME) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('رقـم الــرحـلــة :', q.VYG_NBR) || '</td><td>'
                                         || LABEL_VALUE ('الوكيل الملاحي :', q.L_SHAG_AGNT_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ الوصول للميناء :', TO_CHAR (q.ARRVL_DT, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ انتهاء التفريغ :', TO_CHAR (q.VM_UNLD_DT, 'MI-MM-YYYY'))
                                         || '</td></tr></tbody></table>');
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>""" + '</th><th>'.join(SPSS8426_BL_HEADINGS) + r"""</th></tr></thead><tbody>');
            END IF;
            -- CG$G_G2: one BL
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.BL_SEQ) || HTML_CELL (q.BL_NBR)
                                     || HTML_CELL (q.OWNER_NAME, 'text-align:right;') || HTML_CELL (q.BL_TOT_ITEMS)
                                     || HTML_CELL (q.BL_CNTNRS_QTY) || HTML_CELL (q.BL_TOT_KG_WGT)
                                     || HTML_CELL (q.SHPMT_TYPE_CDM) || HTML_CELL (q.L_CTRY_CRTY_ARBC_NAME, 'text-align:right;')
                                     || HTML_CELL (q.L_FP_PORT_ENG_NAME) || '</tr>');
        END LOOP;
        IF v_prev_mfst IS NOT NULL THEN
            dbms_lob.append (retVal, '</tbody></table>');
        END IF;
""")

# ----------------------------------------------------------------------------- spss8427 (report screen SPSS8427)
# Items of the transfer-voyage BLs (open / abandoned by P_STA_CD, shipment type P_LIST_SHPMT) whose transfer voyage was
# unloaded in a Hijri period: CG$Q_DLVRD_ITEMS, one flat row per item (CG$G_MAS_G / CG$G_DET_G print as one line) with
# the delivery order / declaration of formula CF_CG$G_DET_G, then the signature block of the abandoned-goods store.
# Lexicals &P_STA_CD1 / &P_ADD_WHERE -> bind conditions on P_STA_CD (same predicate as SPSS8427.item_count); the period
# of format trigger R_1 is a WHERE condition. Labels read from the XML as WINDOWS-1256 (x = 0 is the right edge).
SPSS8427_ITEM_HEADINGS = ('رقم الحاوية', 'نوع البضاعة', 'عدد الطرود', 'الوزن', 'المالك', 'رقم البوليصة', 'مانفيست القطار',
                          'تاريخ المانفيست', 'مسلسل البوليصة', 'رحلة القطار', 'تاريخها', 'تاريخ التفريغ', 'اسم الوكيل',
                          'اذن التسليم', 'تاريخ الأذن', 'حالة البيان', 'رقم البيان', 'تاريخ البيان')
SPSS8427_DET_SELECT = r"""
                        SELECT %sSEA_DLVY_ITEMS.DO_NBR, SEA_DLVY_ITEMS.DO_ISS_DT%s
                          INTO %sv_do_nbr, v_do_iss_dt%s
                          FROM SEA_DLVY_ITEMS, SEA_DLVY_ORDERS%s
                         WHERE SEA_DLVY_ITEMS.MFST_PORT_CD = v_p_curr_port_cd2 AND SEA_DLVY_ITEMS.MFST_TYPE = 1 AND
                               SEA_DLVY_ITEMS.MFST_NBR = q.MFST_NBR22 AND SEA_DLVY_ITEMS.MFST_DT = q.MFST_DT22 AND
                               SEA_DLVY_ITEMS.BL_SEQ = q.BL_SEQ22 AND SEA_DLVY_ITEMS.ITEM_SEQ = q.ITEM_SEQ2 AND
                               SEA_DLVY_ITEMS.PORT_CD = SEA_DLVY_ORDERS.PORT_CD AND
                               SEA_DLVY_ITEMS.SHPG_AGNT_NBR = SEA_DLVY_ORDERS.SHPG_AGNT_NBR AND
                               SEA_DLVY_ITEMS.DO_NBR = SEA_DLVY_ORDERS.DO_NBR AND
                               SEA_DLVY_ITEMS.DO_ISS_DT = SEA_DLVY_ORDERS.DO_ISS_DT%s;"""
SPSS8427_DCLTN = (', DECLARATIONS.DCLTN_ISN, LIC_NBR, DCLTN_STA_DESC, DECLARATIONS.DCLTN_DT, DECLARATIONS.DCLTN_NBR',
                  ', v_dcltn_isn, v_lic_nbr, v_dcltn_status, v_dcltn_dt, v_dcltn_nbr', ', DECLARATIONS, DCLTN_STATUS')
SPSS8427 = dict(
    name='SPSS8427', folder='SPSS8427', file='SPSS8427.xml', date='2026-12-15',
    query='CG$Q_DLVRD_ITEMS (SHPMTS_TRNFR_LETRS, SHPMTS_TRNFR_ITEMS, SHPMTS_TRNFR_MFSTS, PKG_TYPES, BL_OWNERS (+), SHIPS, '
          'SHPG_AGNTS (+), VSSL_MFSTS, VSSL_BLS, VSSL_CNTNRS (+), VSSL_BL_ITEMS, SEA_GOODS_TYPES) + &P_STA_CD1 / '
          '&P_ADD_WHERE + CF_CG$G_DET_G + R_1 (period)',
    title='تقرير مختصر عن البوالص المفتحات بالجمرك',   # P_MODULE_NAME of the XML (review D6)
    caller='page 8427 through SPSS8427.PRINT_SPSS8427_ARD (ardpdf link; plsql/SPSS8427/spss8427_body.sql).',
    params=[('P_CURR_PORT_CD2', 'جمرك المانفيست (P_PORT_CD في الشاشة أو جمرك المستخدم - review D2)'),
            ('P_STA_CD', 'البوالص المطلوبة 1..6 (بديل &P_STA_CD1 و &P_ADD_WHERE)'),
            ('P_LIST_SHPMT', 'نوع الإرسالية (CG_REF_CODES SHPMT_TYPE، فاضي = الكل)'),
            ('START_DT', "بداية الفترة هجري 'YYYY-MM-MI'"),
            ('END_DT', "نهاية الفترة هجري 'YYYY-MM-MI'"),
            ('P_CURR_PORT_CD', 'جمرك المستخدم (اسم الجمرك في الهيدر، STATS_DCLTNS في CF_CG$G_DET_G)'),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير')],
    notes=['&P_STA_CD1 و &P_ADD_WHERE (نص SQL بيتبني في CHECK_VAL) اتكتبوا شروط بـ bind على P_STA_CD بنفس القيم: '
           '1 (0,1,21,24) / 2 (2,22) / 3 (الكل) / 4 (0,1,21) / 5 و 6 حالة 24 + EXISTS إذن تسليم بدون بيان / ببيان مش 9.',
           'الفترة: الـ RDF بيخفي السطر في format trigger R_1 لما TO_CHAR(VYG_UNLD_DT, RRRR-MM-MI) برة الفترة؛ هنا '
           'نفس المقارنة في الـ WHERE (نفس شرط العدّ في الشاشة).',
           'الجمرك: الشرط STM.SRCE_PORT_CD = :P_CURR_PORT_CD2 متعلّق في الـ RDF والعدّ في الشاشة VB.PORT_CD BETWEEN 1 AND 100؛ '
           'هنا VB.PORT_CD = P_CURR_PORT_CD2 في الاتنين لأن CF_CG$G_DET_G بيدوّر إذن التسليم بالجمرك ده - review D2.',
           'CF_CG$G_DET_G (إذن التسليم / البيان لما BL_STA_CD في 22 أو 24، الفرع حسب P_STA_CD، وبيان الإحصاء '
           'STATS_DCLTNS بجمرك المستخدم) اتنفذ جوه اللوب بنفس الـ SELECT والـ EXCEPTION WHEN OTHERS.',
           'F_CNTNR_MRK: لما SEA_GOODS_TYPES.MARK_REQ = 1 بيتطبع ITEM_MARK مكان رقم الحاوية.',
           'CF_2 (نوع الإرسالية في العنوان): الـ RDF ثابت 1..9 ومش متطابق مع أكواد CG_REF_CODES SHPMT_TYPE اللي في القائمة؛ '
           'هنا RV_MEANING من CG_REF_CODES - review D4.',
           'الترتيب: ORDER BY STL_VYG_UNLD_DT, ITEM_SEQ2 زي الـ RDF.',
           'BeforeReport (ALTER SESSION NLS_DATE_FORMAT) مش لازم: التواريخ بتتكتب بـ TO_CHAR صريح.'],
    decls=impr.PORT_NAME_TRIGGER_DECL,
    layout=['Layout of SPSS8427.rdf (main section 13.5 in, right to left):',
            '  margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name, الرقم / التاريخ / المرفقات,',
            '           title P_MODULE_NAME, V_TIT (من تاريخ .. الى تاريخ), CF_1 (البوالص المطلوبة), CF_2 (نوع الارسالية),',
            '           footer رقم التقرير / تاريخه هـ / م + page',
            '  CG$G_DET_G (one line per item): ' + ', '.join(SPSS8427_ITEM_HEADINGS),
            '  trailer: المكرم أمين مستودع المتروكات ... / رئيس قسم المانفيست / رئيس مستودع المتروكات /',
            '           رئيس لجنة الجرد والتثمين / مدير عام + port name + V_PORT_MANAGER_NAME'],
    formulas=impr.PORT_NAME_TRIGGER,
    vars=r"""        v_p_curr_port_cd2      VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_p_sta_cd             VARCHAR2 (100) := NVL (TRIM (P_PARAMETER2), '1');
        v_p_list_shpmt         VARCHAR2 (100) := TRIM (P_PARAMETER3);
        v_start_dt             VARCHAR2 (100) := TRIM (P_PARAMETER4);   -- 'YYYY-MM-MI' (Hijri, compared as text)
        v_end_dt               VARCHAR2 (100) := TRIM (P_PARAMETER5);
        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER6);
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER7;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER8;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_tit                  VARCHAR2 (4000);  -- V_TIT + CF_1 + CF_2
        v_sta_text             VARCHAR2 (200);   -- CF_1
        v_shpmt_text           VARCHAR2 (200);   -- CF_2
        v_port_manager         VARCHAR2 (200);   -- V_PORT_MANAGER_NAME
        v_first                BOOLEAN := TRUE;
        v_stats_dcltn_isn      VARCHAR2 (100);
        v_do_nbr               VARCHAR2 (100);   -- placeholders of CF_CG$G_DET_G
        v_do_iss_dt            DATE;
        v_dcltn_isn            VARCHAR2 (100);
        v_lic_nbr              VARCHAR2 (100);
        v_dcltn_status         VARCHAR2 (4000);
        v_dcltn_dt             DATE;
        v_dcltn_nbr            VARCHAR2 (100);
""",
    init=r"""
        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        -- V_TIT
        IF v_start_dt IS NOT NULL THEN
            v_tit := ' من تاريخ ' || TO_CHAR (TO_DATE (v_start_dt, 'YYYY-MM-MI'), 'MI-MM-YYYY') || ' الى تاريخ  '
                     || TO_CHAR (TO_DATE (v_end_dt, 'YYYY-MM-MI'), 'MI-MM-YYYY');
        END IF;
        -- CF_1
        v_sta_text := CASE v_p_sta_cd WHEN '1' THEN 'مفتحات' WHEN '2' THEN 'متروكات' WHEN '3' THEN 'مفتحات ومتروكات'
                                      WHEN '4' THEN 'مفتحات ليس لها إذن تسليم'
                                      WHEN '5' THEN 'مفتحات لها إذن تسليم بدون بيان'
                                      WHEN '6' THEN 'مفتحات لها بيان لم يفسح' END;
        -- CF_2 (review D4: meaning of CG_REF_CODES SHPMT_TYPE, the list of the screen)
        IF v_p_list_shpmt IS NOT NULL THEN
            BEGIN
                SELECT MAX (RV_MEANING) INTO v_shpmt_text
                  FROM CG_REF_CODES
                 WHERE RV_DOMAIN = 'SHPMT_TYPE' AND TO_CHAR (RV_LOW_VALUE) = v_p_list_shpmt;
            END;
        END IF;
        v_tit := v_tit || '  -  ' || v_sta_text || CASE WHEN v_shpmt_text IS NOT NULL THEN '  -  ' || v_shpmt_text END;
        -- V_PORT_MANAGER_NAME
        BEGIN
            SELECT VAR_VALUE INTO v_port_manager
              FROM SC_PORT_SETTING
             WHERE VAR_NAME LIKE 'PORT_MANAGER_NAME' AND SYSOBJ_ID = 999;
        EXCEPTION
            WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
                v_port_manager := NULL;
        END;
""",
    header=impr.standard_header(subtitle='v_tit'),
    data=r"""
        -- CG$Q_DLVRD_ITEMS من الـ RDF، نفس الـ FROM / WHERE + &P_STA_CD1 / &P_ADD_WHERE كشروط على P_STA_CD
        FOR q IN (SELECT STL.VYG_NBR STL_VYG_NBR, STL.VYG_DT STL_VYG_DT, STL.VYG_UNLD_DT STL_VYG_UNLD_DT,
                         VB.MFST_NBR MFST_NBR22, VB.MFST_DT MFST_DT22, VB.BL_SEQ BL_SEQ22,
                         STI.VYG_MFST_NBR, STI.VYG_MFST_DT, VBI.ITEM_SEQ ITEM_SEQ2,
                         L_SHAG.AGNT_ARBC_NAME L_SHAG_AGNT_ARBC_NAME, VB.BL_NBR BL_NBR, BO.OWNER_NAME OWNER_NAME,
                         VBI.ITEM_GDS_DESC ITEM_GDS_DESC, VC.CNTNR_MRK CNTNR_MRK, VBI.ITEM_MARK ITEM_MARK,
                         VBI.ACTL_QTY ACTL_QTY, VBI.ACTL_WGT ACTL_WGT, VB.BL_STA_CD BL_STA_CD, SGT.MARK_REQ MARK_REQ
                    FROM SHPMTS_TRNFR_LETRS STL, SHPMTS_TRNFR_ITEMS STI, SHPMTS_TRNFR_MFSTS STM, PKG_TYPES L_PT,
                         BL_OWNERS BO, SHIPS L_SHP, SHPG_AGNTS L_SHAG, VSSL_MFSTS VM, VSSL_BLS VB, VSSL_CNTNRS VC,
                         VSSL_BL_ITEMS VBI, SEA_GOODS_TYPES SGT
                   WHERE STI.SRCE_PORT_CD = VBI.PORT_CD AND STI.MFST_TYPE = VBI.MFST_TYPE AND
                         STI.VSSL_MFST_NBR = VBI.MFST_NBR AND STI.VSSL_MFST_DT = VBI.MFST_DT AND
                         STI.BL_SEQ = VBI.BL_SEQ AND STI.BL_ITEM_SEQ = VBI.ITEM_SEQ AND
                         STI.SRCE_PORT_CD = STM.SRCE_PORT_CD AND STI.VYG_MFST_NBR = STM.VYG_MFST_NBR AND
                         STI.VYG_MFST_DT = STM.VYG_MFST_DT AND
                         STM.SRCE_PORT_CD = STL.SRCE_PORT_CD AND STM.VYG_NBR = STL.VYG_NBR AND STM.VYG_DT = STL.VYG_DT AND
                         VB.PORT_CD = VBI.PORT_CD AND VB.MFST_TYPE = VBI.MFST_TYPE AND VB.MFST_NBR = VBI.MFST_NBR AND
                         VB.MFST_DT = VBI.MFST_DT AND VB.BL_SEQ = VBI.BL_SEQ AND
                         VB.PORT_CD = VM.PORT_CD AND VB.MFST_TYPE = VM.MFST_TYPE AND VB.MFST_NBR = VM.MFST_NBR AND
                         VB.MFST_DT = VM.MFST_DT AND
                         VB.PORT_CD = BO.PORT_CD (+) AND VB.MFST_TYPE = BO.MFST_TYPE (+) AND VB.MFST_NBR = BO.MFST_NBR (+) AND
                         VB.MFST_DT = BO.MFST_DT (+) AND VB.OWNER_NBR = BO.OWNER_NBR (+) AND
                         VBI.PORT_CD = VC.PORT_CD (+) AND VBI.MFST_TYPE = VC.MFST_TYPE (+) AND VBI.MFST_NBR = VC.MFST_NBR (+) AND
                         VBI.MFST_DT = VC.MFST_DT (+) AND VBI.CNTNR_SEQ = VC.CNTNR_SEQ (+) AND
                         VBI.PKG_TYPE_CD = L_PT.PKG_TYPE_CD AND VBI.GDS_TYPE_CD = SGT.GDS_TYPE_CD AND
                         VM.SHPG_AGNT_NBR = L_SHAG.SHPG_AGNT_NBR (+) AND
                         VM.PORT_CD = L_SHP.PORT_CD AND VM.SHIP_CD = L_SHP.SHIP_CD AND
                         VB.PORT_CD = v_p_curr_port_cd2 AND   -- review D2 (RDF: condition commented, count: BETWEEN 1 AND 100)
                         (VB.SHPMT_TYPE_CD = v_p_list_shpmt OR v_p_list_shpmt IS NULL) AND
                         VB.MFST_TYPE = 1 AND
                         -- format trigger R_1 (period)
                         TO_CHAR (STL.VYG_UNLD_DT, 'RRRR-MM-MI') >= v_start_dt AND
                         TO_CHAR (STL.VYG_UNLD_DT, 'RRRR-MM-MI') <= v_end_dt AND
                         -- &P_STA_CD1
                         (   (v_p_sta_cd = '1' AND VB.BL_STA_CD IN (0, 1, 21, 24))
                          OR (v_p_sta_cd = '2' AND VB.BL_STA_CD IN (2, 22))
                          OR (v_p_sta_cd = '3' AND VB.BL_STA_CD IN (0, 1, 21, 24, 2, 22))
                          OR (v_p_sta_cd = '4' AND VB.BL_STA_CD IN (0, 1, 21))
                          OR (v_p_sta_cd IN ('5', '6') AND VB.BL_STA_CD = 24)) AND
                         -- &P_ADD_WHERE
                         (   v_p_sta_cd NOT IN ('5', '6')
                          OR (v_p_sta_cd = '5' AND EXISTS (SELECT 1 FROM SEA_DLVY_ITEMS SDI, SEA_DLVY_ORDERS SDO
                                                            WHERE SDI.MFST_PORT_CD = VB.PORT_CD AND SDI.MFST_TYPE = VB.MFST_TYPE
                                                              AND SDI.MFST_NBR = VB.MFST_NBR AND SDI.MFST_DT = VB.MFST_DT
                                                              AND SDI.BL_SEQ = VB.BL_SEQ AND SDO.PORT_CD = SDI.PORT_CD
                                                              AND SDO.SHPG_AGNT_NBR = SDI.SHPG_AGNT_NBR
                                                              AND SDO.DO_NBR = SDI.DO_NBR AND SDO.DO_ISS_DT = SDI.DO_ISS_DT
                                                              AND SDO.DCLTN_ISN IS NULL))
                          OR (v_p_sta_cd = '6' AND EXISTS (SELECT 1 FROM SEA_DLVY_ITEMS SDI, SEA_DLVY_ORDERS SDO, DECLARATIONS DC
                                                            WHERE SDI.MFST_PORT_CD = VB.PORT_CD AND SDI.MFST_TYPE = VB.MFST_TYPE
                                                              AND SDI.MFST_NBR = VB.MFST_NBR AND SDI.MFST_DT = VB.MFST_DT
                                                              AND SDI.BL_SEQ = VB.BL_SEQ AND SDO.PORT_CD = SDI.PORT_CD
                                                              AND SDO.SHPG_AGNT_NBR = SDI.SHPG_AGNT_NBR
                                                              AND SDO.DO_NBR = SDI.DO_NBR AND SDO.DO_ISS_DT = SDI.DO_ISS_DT
                                                              AND SDO.PORT_CD = DC.PORT_CD AND SDO.DCLTN_ISN = DC.DCLTN_ISN
                                                              AND DC.DCLTN_STA_CD <> 9)))
                   ORDER BY STL.VYG_UNLD_DT, VBI.ITEM_SEQ)
        LOOP
            IF v_first THEN
                v_first := FALSE;
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>""" + '</th><th>'.join(SPSS8427_ITEM_HEADINGS) + r"""</th></tr></thead><tbody>');
            END IF;
            -- CF_CG$G_DET_G: delivery order / declaration of the item (BL_STA_CD 22 / 24)
            v_do_nbr := NULL; v_do_iss_dt := NULL; v_dcltn_isn := NULL; v_lic_nbr := NULL;
            v_dcltn_status := NULL; v_dcltn_dt := NULL; v_dcltn_nbr := NULL; v_stats_dcltn_isn := NULL;
            IF q.BL_STA_CD IN (22, 24) THEN
                BEGIN
                    IF v_p_sta_cd = '5' THEN""" + SPSS8427_DET_SELECT % ('', '', '', '', '', '') + r"""
                    ELSIF v_p_sta_cd = '6' THEN""" + SPSS8427_DET_SELECT % (('',) + SPSS8427_DCLTN[:1] + ('',) + SPSS8427_DCLTN[1:] + (
        ' AND\n                               SEA_DLVY_ORDERS.PORT_CD = DECLARATIONS.PORT_CD AND SEA_DLVY_ORDERS.DCLTN_ISN = DECLARATIONS.DCLTN_ISN AND'
        '\n                               DECLARATIONS.DCLTN_TYPE_CD = DCLTN_STATUS.DCLTN_TYPE_CD AND DECLARATIONS.DCLTN_STA_CD = DCLTN_STATUS.DCLTN_STA_CD',)) + r"""
                    ELSE""" + SPSS8427_DET_SELECT % (('SEA_DLVY_ORDERS.STATS_DCLTN_ISN, ',) + SPSS8427_DCLTN[:1] + ('v_stats_dcltn_isn, ',) + SPSS8427_DCLTN[1:] + (
        ' AND\n                               SEA_DLVY_ORDERS.PORT_CD = DECLARATIONS.PORT_CD (+) AND SEA_DLVY_ORDERS.DCLTN_ISN = DECLARATIONS.DCLTN_ISN (+) AND'
        '\n                               DECLARATIONS.DCLTN_TYPE_CD = DCLTN_STATUS.DCLTN_TYPE_CD (+) AND DECLARATIONS.DCLTN_STA_CD = DCLTN_STATUS.DCLTN_STA_CD (+)',)) + r"""
                        IF v_stats_dcltn_isn IS NOT NULL THEN   -- statistical declaration (STATS_DCLTNS of the user port)
                            SELECT STATS_NBR, STATS_DT, STATS_ISN, LIC_NBR, STATS_STATUS
                              INTO v_dcltn_nbr, v_dcltn_dt, v_dcltn_isn, v_lic_nbr, v_dcltn_status
                              FROM STATS_DCLTNS
                             WHERE PORT_CD = v_p_curr_port_cd AND STATS_ISN = v_stats_dcltn_isn;
                            SELECT RV_MEANING
                              INTO v_dcltn_status
                              FROM CG_REF_CODES
                             WHERE RV_LOW_VALUE = v_dcltn_status AND RV_DOMAIN LIKE 'STATS_STATUS';
                        END IF;
                    END IF;
                EXCEPTION
                    WHEN OTHERS THEN   -- RDF: WHEN OTHERS THEN return(1) - the cells keep what was fetched
                        NULL;
                END;
            END IF;
            -- one item (F_CNTNR_MRK: ITEM_MARK when MARK_REQ = 1)
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (CASE WHEN q.MARK_REQ = 1 THEN q.ITEM_MARK ELSE q.CNTNR_MRK END)
                                     || HTML_CELL (q.ITEM_GDS_DESC, 'text-align:right;') || HTML_CELL (q.ACTL_QTY)
                                     || HTML_CELL (q.ACTL_WGT) || HTML_CELL (q.OWNER_NAME, 'text-align:right;')
                                     || HTML_CELL (q.BL_NBR) || HTML_CELL (q.VYG_MFST_NBR)
                                     || HTML_CELL (TO_CHAR (q.VYG_MFST_DT, 'MI-MM-RRRR')) || HTML_CELL (q.BL_SEQ22)
                                     || HTML_CELL (q.STL_VYG_NBR) || HTML_CELL (TO_CHAR (q.STL_VYG_DT, 'MI-MM-RRRR'))
                                     || HTML_CELL (TO_CHAR (q.STL_VYG_UNLD_DT, 'MI-MM-RRRR'))
                                     || HTML_CELL (q.L_SHAG_AGNT_ARBC_NAME, 'text-align:right;') || HTML_CELL (v_do_nbr)
                                     || HTML_CELL (TO_CHAR (v_do_iss_dt, 'MI-MM-RRRR'))
                                     || HTML_CELL (v_dcltn_status, 'text-align:right;') || HTML_CELL (v_dcltn_nbr)
                                     || HTML_CELL (TO_CHAR (v_dcltn_dt, 'MI-MM-RRRR')) || '</tr>');
        END LOOP;
        IF NOT v_first THEN
            dbms_lob.append (retVal, '</tbody></table>');
            -- signature block (B_23 .. B_54, V_PORT_NAME_SEC2, V_PORT_MANAGER_NAME)
            dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="margin-top:12px;"><tbody><tr>'
                                     || '<td>المكــرم أمـيـن مـسـتــودع المتــروكــات نــرفــع لكـم<br>بيــان المتــروكـات عـن الفـتـرة المـذكــورة أعـــلاه .'
                                     || '<br>رئـيــس قـســم الـمـانـفـيـســت :<br>التـوقـيــع :</td>'
                                     || '<td>تـم إستــلام ومـطـابـقــة الـتـقــريــر مـع الـوارد الفـعـلـي<br>وتــمــت إحــالـتــه لـلـجـنــة الـجـــرد والـتـثـمـيــن  .'
                                     || '<br>رئـيـس مـسـتــودع الـمـتــروكــات :<br>التـوقـيــع :</td>'
                                     || '<td>الـمـكــرم / رئـيــس لـجـنــة الـجــرد والـتـثـمـيــن<br>لإتــخــــــاذ الــلازم'
                                     || '<br>مــديـــــر عــــام ' || APEX_ESCAPE.HTML (v_port_name)
                                     || '<br>' || APEX_ESCAPE.HTML (v_port_manager) || '</td></tr></tbody></table>');
        END IF;
""")


# ----------------------------------------------------------------------------- spss8501 (report screen SPSS8501)
# Open BLs (BL_STA_CD 1) of export manifests (type 2) whose vessel sailed in a Hijri period: CG$G_MAS_G (manifest) /
# G_OWNER_NBR (BL) / CG$G_DET_G (items) + CF_CG$G_DET_G (declaration of the BL).
SPSS8501_ITEM_HEADINGS = ('م', 'وصف الصنف', 'م.الحاوية', 'علامة الحاوية', 'نوع الحاوية', 'رقم البيان', 'رخصة المخلص',
                          'حالة البيان', 'تاريخ البيان', 'العلامة /الشاسيه')
SPSS8501 = dict(
    name='SPSS8501', folder='SPSS8501', file='SPSS8501.xml', date='2026-12-15',
    query='Q_1 (VSSL_BL_ITEMS, VSSL_BLS, VSSL_MFSTS, SHIPS, SHPG_AGNTS, BL_OWNERS (+), FORIEGN_PORTS, COUNTRIES, '
          'VSSL_CNTNRS (+), CNTNR_TYPES (+), CG_REF_CODES BL_STAGES) + CF_CG$G_DET_G (DECLARATIONS, DCLTN_STATUS)',
    title='تقرير البوالص المفتحة على مانفيستات الصادر خلال فترة إبحار',
    caller='page 8501 through SPSS8501.PRINT_SPSS8501_ARD (ardpdf link; plsql/SPSS8501/spss8501_body.sql).',
    params=[('P_CURR_PORT_CD', 'الجمرك (NVL(P_PORT_CD, P_CURR_PORT_CD) في الشاشة)'),
            ('P_STA_CD', 'البوالص المطلوبة 1..4 (بدل الـ lexical P_ADD_WHERE)'),
            ('START_DT', 'من تاريخ إبحار هجري YYYY-MM-MI'),
            ('END_DT', 'إلى تاريخ إبحار هجري YYYY-MM-MI'),
            ('P_MFST_NBR', 'رقم المانفيست (اختياري، بدل الـ lexical P_MFST_QRY)'),
            ('P_MFST_DT', 'تاريخ المانفيست هجري YYYY-MM-MI (مع الرقم)'),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير')],
    notes=['الـ lexical &P_MFST_QRY و &P_ADD_WHERE اتحولوا لـ binds وفروع P_STA_CD (من غير SQL ديناميكي)، نفس الشروط '
           'اللي كانت الشاشة بتبعتها.',
           'CF_CG$G_DET_G (رقم البيان / رخصة المخلص / الحالة / التاريخ لما VB.DCLTN_ISN موجود) اتنفذ جوه اللوب بنفس الـ '
           'SELECT والـ EXCEPTION WHEN OTHERS.',
           'الترتيب: الـ RDF ORDER BY VBI.ITEM_SEQ بس؛ هنا المانفيست ثم BL_SEQ ثم ITEM_SEQ عشان الـ break (spec D6).',
           'BeforeReport (ALTER SESSION NLS_DATE_FORMAT) مش لازم: التواريخ بتتكتب بـ TO_CHAR صريح.'],
    decls=impr.PORT_NAME_TRIGGER_DECL,
    layout=['Layout of SPSS8501.rdf (main section landscape, right to left):',
            '  margin : port name, title P_MODULE_NAME, subtitle V_TIT (خلال الفترة من تاريخ ... إلى تاريخ ...),',
            '           footer رقم التقرير / تاريخه هـ / م + page',
            '  CG$G_MAS_G (per manifest): رقم المانفيست, لسنة, تاريخ المانفيست, الباخرة, رقم الرحلة, الوكيل الملاحي,',
            '           تاريخ الوصول, تاريخ الإبحار',
            '  G_OWNER_NBR (per BL): مسلسل بوليصة, الرقم الأصلي, المالك, عدد الأصناف, عدد الحاويات, وزن البوليصة,',
            '           بلد التفريغ, ميناء التفريغ, مرحلة البوليصة',
            '  CG$G_DET_G: ' + ', '.join(SPSS8501_ITEM_HEADINGS)],
    formulas=impr.PORT_NAME_TRIGGER,
    vars=r"""        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_p_sta_cd             VARCHAR2 (100) := NVL (TRIM (P_PARAMETER2), '1');
        v_start_dt             DATE := TO_DATE (TRIM (P_PARAMETER3), 'YYYY-MM-MI');
        v_end_dt               DATE := TO_DATE (TRIM (P_PARAMETER4), 'YYYY-MM-MI');
        v_p_mfst_nbr           VARCHAR2 (100) := TRIM (P_PARAMETER5);
        v_p_mfst_dt            DATE := TO_DATE (TRIM (P_PARAMETER6), 'YYYY-MM-MI');
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER7;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER8;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_prev_mfst            VARCHAR2 (4000);  -- CG$G_MAS_G اللي فات (break)
        v_prev_bl              VARCHAR2 (4000);  -- G_OWNER_NBR اللي فات (break)
        v_dcltn_nbr            VARCHAR2 (100);   -- placeholders of CF_CG$G_DET_G
        v_lic_nbr              VARCHAR2 (100);
        v_dcltn_status         VARCHAR2 (4000);
        v_dcltn_dt             DATE;
""",
    init="\n        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);\n",
    header=impr.standard_header(subtitle="'خلال الفترة من تاريخ : ' || TO_CHAR (v_start_dt, 'MI-MM-RRRR') || "
                                         "'  إلى تاريخ : ' || TO_CHAR (v_end_dt, 'MI-MM-RRRR')"),
    data=r"""
        -- Q_1 من الـ RDF، نفس الـ FROM / WHERE؛ &P_MFST_QRY = v_p_mfst_nbr / v_p_mfst_dt، &P_ADD_WHERE = فروع v_p_sta_cd
        FOR q IN (SELECT VB.MFST_NBR MFST_NBR22,
                         VM.MFST_YEAR VM_MFST_YEAR,
                         VB.MFST_DT MFST_DT22,
                         ' '||L_SHP.VSSL_ARBC_NAME L_SHP_VSSL_ARBC_NAME,
                         ' '||L_SHAG.AGNT_ARBC_NAME L_SHAG_AGNT_ARBC_NAME,
                         VM.VYG_NBR VYG_NBR,
                         VM.ARRVL_DT ARRVL_DT,
                         VM.DPTR_DT VM_DPTR_DT,
                         VB.BL_SEQ BL_SEQ22,
                         VB.BL_NBR BL_NBR,
                         ' '||BO.OWNER_NAME OWNER_NAME,
                         VB.BL_TOT_ITEMS BL_TOT_ITEMS,
                         VB.BL_CNTNRS_QTY BL_CNTNRS_QTY,
                         VB.BL_TOT_KG_WGT BL_TOT_KG_WGT,
                         ' '||L_CTRY.CRTY_ARBC_NAME L_CTRY_CRTY_ARBC_NAME,
                         ' '||L_FP.PORT_ENG_NAME L_FP_PORT_ENG_NAME,
                         ' '||CG12.RV_MEANING BL_STG_CDM,
                         VBI.ITEM_SEQ ITEM_SEQ2,
                         ' '||VBI.ITEM_GDS_DESC ITEM_GDS_DESC,
                         VBI.CNTNR_SEQ CNTNR_SEQ2,
                         VC.CNTNR_MRK CNTNR_MRK,
                         L_CNTT.CNTNR_TYPE L_CNTT_CNTNR_TYPE,
                         VBI.ITEM_MARK ITEM_MARK,
                         VB.BL_STA_CD BL_STA_CD,
                         VB.DCLTN_ISN VB_DCLTN_ISN
                    FROM CG_REF_CODES CG12,
                         COUNTRIES L_CTRY,
                         FORIEGN_PORTS L_FP,
                         BL_OWNERS BO,
                         SHIPS L_SHP,
                         SHPG_AGNTS L_SHAG,
                         VSSL_MFSTS VM,
                         VSSL_BLS VB,
                         CNTNR_TYPES L_CNTT,
                         VSSL_CNTNRS VC,
                         VSSL_BL_ITEMS VBI
                   WHERE VM.PORT_CD = v_p_curr_port_cd AND
                         VM.MFST_TYPE = 2 AND
                         (VM.MFST_NBR = v_p_mfst_nbr OR v_p_mfst_nbr IS NULL) AND
                         (TO_CHAR (VM.MFST_DT, 'RRRR-MM-MI') = TO_CHAR (v_p_mfst_dt, 'RRRR-MM-MI') OR v_p_mfst_nbr IS NULL) AND
                         TO_CHAR (VM.DPTR_DT, 'RRRR-MM-MI') BETWEEN TO_CHAR (v_start_dt, 'RRRR-MM-MI') AND
                                                                  TO_CHAR (v_end_dt, 'RRRR-MM-MI') AND
                         VB.BL_STA_CD = 1 AND
                         VB.PORT_CD = VBI.PORT_CD AND
                         VB.MFST_TYPE = VBI.MFST_TYPE AND
                         VB.MFST_NBR = VBI.MFST_NBR AND
                         VB.MFST_DT = VBI.MFST_DT AND
                         VB.BL_SEQ = VBI.BL_SEQ AND
                         VB.PORT_CD = VM.PORT_CD AND
                         VB.MFST_TYPE = VM.MFST_TYPE AND
                         VB.MFST_NBR = VM.MFST_NBR AND
                         VB.MFST_DT = VM.MFST_DT AND
                         VB.PORT_CD = BO.PORT_CD (+) AND
                         VB.MFST_TYPE = BO.MFST_TYPE (+) AND
                         VB.MFST_NBR = BO.MFST_NBR (+) AND
                         VB.MFST_DT = BO.MFST_DT (+) AND
                         VB.OWNER_NBR = BO.OWNER_NBR (+) AND
                         VB.CTRY_CD = L_FP.CTRY_CD AND
                         VB.FRGN_PORT_CD = L_FP.PORT_CD AND
                         VB.FRGN_PORT_TYPE_CD = L_FP.PORT_TYPE_CD AND
                         VBI.PORT_CD = VC.PORT_CD (+) AND
                         VBI.MFST_TYPE = VC.MFST_TYPE (+) AND
                         VBI.MFST_NBR = VC.MFST_NBR (+) AND
                         VBI.MFST_DT = VC.MFST_DT (+) AND
                         VBI.CNTNR_SEQ = VC.CNTNR_SEQ (+) AND
                         VC.CNTNR_TYPE_CD = L_CNTT.CNTNR_TYPE_CD (+) AND
                         VM.SHPG_AGNT_NBR = L_SHAG.SHPG_AGNT_NBR AND
                         VM.PORT_CD = L_SHP.PORT_CD AND
                         VM.SHIP_CD = L_SHP.SHIP_CD AND
                         L_FP.CTRY_CD = L_CTRY.CTRY_CD AND
                         CG12.RV_DOMAIN = 'BL_STAGES' AND CG12.RV_LOW_VALUE = VB.BL_STG_CD AND
                         (   v_p_sta_cd = '1'
                          OR (v_p_sta_cd = '2' AND VB.DCLTN_ISN IS NULL)
                          OR (v_p_sta_cd = '3'
                              AND EXISTS (SELECT 1 FROM DECLARATIONS DC
                                           WHERE VB.PORT_CD = DC.PORT_CD AND VB.DCLTN_ISN = DC.DCLTN_ISN
                                             AND DC.DCLTN_STA_CD <> 5))
                          OR (v_p_sta_cd = '4' AND VB.DCLTN_ISN IS NULL
                              AND EXISTS (SELECT 1 FROM BL_ITEM_ENTRIES BIE
                                           WHERE VB.PORT_CD = BIE.PORT_CD AND VB.MFST_TYPE = BIE.MFST_TYPE
                                             AND VB.MFST_NBR = BIE.MFST_NBR AND VB.MFST_DT = BIE.MFST_DT
                                             AND VB.BL_SEQ = BIE.BL_SEQ)))
                   ORDER BY VB.MFST_DT, VB.MFST_NBR, VB.BL_SEQ, VBI.ITEM_SEQ)
        LOOP
            -- CG$G_MAS_G: break on the manifest
            IF v_prev_mfst IS NULL OR v_prev_mfst <> q.MFST_NBR22 || '|' || TO_CHAR (q.MFST_DT22, 'YYYYMMDDHH24MISS') THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_mfst := q.MFST_NBR22 || '|' || TO_CHAR (q.MFST_DT22, 'YYYYMMDDHH24MISS');
                v_prev_bl := NULL;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:1px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('رقم المانفيست :', q.MFST_NBR22) || '</td><td>'
                                         || LABEL_VALUE ('لسنة :', q.VM_MFST_YEAR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ المانفيست :', TO_CHAR (q.MFST_DT22, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('الباخرة :', q.L_SHP_VSSL_ARBC_NAME) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('رقــم الـرحـلـــة:', q.VYG_NBR) || '</td><td>'
                                         || LABEL_VALUE ('الوكيل الملاحي :', q.L_SHAG_AGNT_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ الوصول :', TO_CHAR (q.ARRVL_DT, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('تـاريـخ الإبحار :', TO_CHAR (q.VM_DPTR_DT, 'MI-MM-YYYY'))
                                         || '</td></tr></tbody></table>');
            END IF;
            -- G_OWNER_NBR: break on the BL
            IF v_prev_bl IS NULL OR v_prev_bl <> TO_CHAR (q.BL_SEQ22) THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_bl := TO_CHAR (q.BL_SEQ22);
                dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                         || LABEL_VALUE ('مسلسل بوليصة :', q.BL_SEQ22) || '</td><td>'
                                         || LABEL_VALUE ('الـرقـم الأصـلي :', q.BL_NBR) || '</td><td colspan="2">'
                                         || LABEL_VALUE ('المالك :', q.OWNER_NAME) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('عدد الأصناف :', q.BL_TOT_ITEMS) || '</td><td>'
                                         || LABEL_VALUE ('عدد الحاويات :', q.BL_CNTNRS_QTY) || '</td><td colspan="2">'
                                         || LABEL_VALUE ('وزن البوليصة :', q.BL_TOT_KG_WGT) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('بلد التفريغ :', q.L_CTRY_CRTY_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('ميناء التفريغ :', q.L_FP_PORT_ENG_NAME) || '</td><td colspan="2">'
                                         || LABEL_VALUE ('مرحلة البوليصة :', q.BL_STG_CDM) || '</td></tr></tbody></table>');
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>""" + '</th><th>'.join(SPSS8501_ITEM_HEADINGS) + r"""</th></tr></thead><tbody>');
            END IF;
            -- CF_CG$G_DET_G: declaration of the BL
            v_dcltn_nbr := NULL; v_lic_nbr := NULL; v_dcltn_status := NULL; v_dcltn_dt := NULL;
            IF q.VB_DCLTN_ISN IS NOT NULL THEN
                BEGIN
                    SELECT DECLARATIONS.DCLTN_NBR, DECLARATIONS.LIC_NBR, DCLTN_STATUS.DCLTN_STA_DESC, DECLARATIONS.DCLTN_DT
                      INTO v_dcltn_nbr, v_lic_nbr, v_dcltn_status, v_dcltn_dt
                      FROM DECLARATIONS, DCLTN_STATUS
                     WHERE DECLARATIONS.PORT_CD = v_p_curr_port_cd
                       AND DECLARATIONS.DCLTN_ISN = q.VB_DCLTN_ISN
                       AND DECLARATIONS.DCLTN_TYPE_CD = DCLTN_STATUS.DCLTN_TYPE_CD
                       AND DECLARATIONS.DCLTN_STA_CD = DCLTN_STATUS.DCLTN_STA_CD;
                EXCEPTION
                    WHEN OTHERS THEN   -- RDF: WHEN OTHERS THEN return(1) - the cells stay empty
                        v_dcltn_nbr := NULL; v_lic_nbr := NULL; v_dcltn_status := NULL; v_dcltn_dt := NULL;
                END;
            END IF;
            -- CG$G_DET_G: one item
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.ITEM_SEQ2) || HTML_CELL (q.ITEM_GDS_DESC, 'text-align:right;')
                                     || HTML_CELL (q.CNTNR_SEQ2) || HTML_CELL (q.CNTNR_MRK) || HTML_CELL (q.L_CNTT_CNTNR_TYPE)
                                     || HTML_CELL (v_dcltn_nbr) || HTML_CELL (v_lic_nbr)
                                     || HTML_CELL (v_dcltn_status, 'text-align:right;')
                                     || HTML_CELL (TO_CHAR (v_dcltn_dt, 'MI-MM-YYYY'))
                                     || HTML_CELL (q.ITEM_MARK) || '</tr>');
        END LOOP;
        IF v_prev_bl IS NOT NULL THEN
            dbms_lob.append (retVal, '</tbody></table>');
        END IF;
""")


# ----------------------------------------------------------------------------- SPSS8610 (report screen SPSS8610)
# Transshipped BL items of one incoming manifest: CG$Q_TRNSHPMT_ITEMS with groups CG$G_G1 (manifest + incoming vessel)
# > G_BL_NBR (BL + owner) > CG$G_G3 (transshipped item row with load permit, export manifest / vessel). Landscape.
SPSS8610_ITEM_HEADINGS = ('مسلسل', 'وصف الصنف', 'رقم الحاوية', 'العلامة /الشاسيه', 'باخرة صادر', 'الرحلة',
                          'تاريخ مانفيست', 'رقم المانفيست', 'تاريخ التصريح', 'رقم التصريح', 'الكمية', 'الوزن',
                          'تاريخ الابحار')
SPSS8610 = dict(
    name='SPSS8610', folder='SPSS8610', file='SPSS8610.xml', date='2026-12-15',
    query='CG$Q_TRNSHPMT_ITEMS (TRANSHP_ITEMS, LOAD_PERMITS, VSSL_MFSTS x2, SHIPS x2, VSSL_BLS, VSSL_BL_ITEMS, '
          'VSSL_CNTNRS, BL_OWNERS)',
    title='تقرير بالبوالص المسافنة الواردة على مانفيست محدد',
    caller='page 8610 through SPSS8610.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS8610/spss8610_body.sql).',
    params=[('P_CURR_PORT_CD', 'جمرك المانفيست (الفورم بيبعته باسم \'P_CURR_PORT_CD \' بمسافة - spec D5)'),
            ('P_MFST_TYPE', 'نوع المانفيست (1 أو 4)'),
            ('P_MFST_NBR', 'رقم المانفيست'),
            ('P_MFST_DT', "تاريخ المانفيست 'YYYY-MM-MI' (الفورم بيبعته 'MI-MM-YYYY')"),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير')],
    notes=['الـ FROM / WHERE زي CG$Q_TRNSHPMT_ITEMS بالحرف (LP -> L_VM -> L_SHP و VM -> L_SHP2 inner، الحاوية والمالك '
           'outer)؛ عدّ الفورم ما بيربطش L_VM / L_SHP / VM / L_SHP2 (spec D8). التاريخ على اليوم YYYY-MM-MI (spec D10).',
           'الترتيب = ترتيب الـ break (المانفيست، BL_SEQ، PRCSD_ITEM_SEQ، ITEM_SEQ)؛ الـ RDF من غير ORDER BY (spec D9).',
           'CF_CG$G_G1 / CF_CG$G_G3 (return 1) و CG$SuppressFrame مالهمش أثر على البيانات. BeforeReport (ALTER SESSION) مش لازم.'],
    decls=impr.PORT_NAME_TRIGGER_DECL,
    layout=['Layout of SPSS8610.rdf (Landscape, right to left):',
            '  margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name (V_PORT_NAME_SEC1),',
            '           title P_MODULE_NAME, footer رقم التقرير / تاريخه هـ / م + page',
            '  R_CG$G_G1 (manifest): رقم المانفيست, تاريخ المانفيست, تاريخ الوصول, الباخرة وارد, الرحلة وارد, تاريخ التفريغ',
            '  R_1 (G_BL_NBR, BL): رقم البوليصة, مسلسل البوليصة, مالك البوليصة',
            '  R_CG$G_G3 (item): ' + ', '.join(SPSS8610_ITEM_HEADINGS)],
    formulas=impr.PORT_NAME_TRIGGER,
    vars=r"""        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_p_mfst_type          VARCHAR2 (100) := TRIM (P_PARAMETER2);
        v_p_mfst_nbr           VARCHAR2 (100) := TRIM (P_PARAMETER3);
        v_p_mfst_dt            DATE := TO_DATE (P_PARAMETER4, 'YYYY-MM-MI');
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER5;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER6;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_prev_mfst            VARCHAR2 (4000);  -- CG$G_G1 اللي فات (break)
        v_prev_bl              VARCHAR2 (4000);  -- G_BL_NBR اللي فات (break)
""",
    init="\n        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);\n",
    header=impr.standard_header(),
    data=r"""
        -- CG$Q_TRNSHPMT_ITEMS من الـ RDF (أعمدة الـ layout)، نفس الـ FROM / WHERE
        FOR q IN (SELECT TRI.MFST_NBR MFST_NBR,
                         TRI.MFST_DT MFST_DT,
                         VM.ARRVL_DT ARRVL_DT,
                         ' '||L_SHP2.VSSL_ARBC_NAME L_SHP_VSSL_ARBC_NAME2,
                         VM.VYG_NBR VYG_NBR,
                         VM.UNLD_DT VM_UNLD_DT,
                         VB.BL_NBR BL_NBR,
                         TRI.BL_SEQ BL_SEQ,
                         ' '||L_BO.OWNER_NAME L_BO_OWNER_NAME,
                         TRI.PRCSD_ITEM_SEQ PRCSD_ITEM_SEQ,
                         ' '||VBI.ITEM_GDS_DESC ITEM_GDS_DESC,
                         VC.CNTNR_MRK CNTNR_MRK,
                         ' '||VBI.ITEM_MARK ITEM_MARK,
                         ' '||L_SHP.VSSL_ARBC_NAME L_SHP_VSSL_ARBC_NAME,
                         L_VM.VYG_NBR L_VM_VYG_NBR,
                         LP.MFST_DT MFST_DT2,
                         LP.MFST_NBR MFST_NBR2,
                         TRI.PERMIT_DT PERMIT_DT,
                         TRI.PERMIT_NBR PERMIT_NBR,
                         VBI.ACTL_QTY VBI_ACTL_QTY,
                         VBI.ACTL_WGT VBI_ACTL_WGT,
                         L_VM.DPTR_DT VM_DPTR_DT
                    FROM SHIPS L_SHP2,
                         VSSL_MFSTS VM,
                         BL_OWNERS L_BO,
                         VSSL_BLS VB,
                         VSSL_CNTNRS VC,
                         VSSL_BL_ITEMS VBI,
                         SHIPS L_SHP,
                         VSSL_MFSTS L_VM,
                         LOAD_PERMITS LP,
                         TRANSHP_ITEMS TRI
                   WHERE TRI.PORT_CD = v_p_curr_port_cd AND
                         TRI.MFST_TYPE = v_p_mfst_type AND
                         TRI.MFST_NBR = v_p_mfst_nbr AND
                         TO_CHAR (TRI.MFST_DT, 'YYYY-MM-MI') = TO_CHAR (v_p_mfst_dt, 'YYYY-MM-MI') AND
                         TRI.PORT_CD = LP.PORT_CD AND
                         TRI.PERMIT_NBR = LP.PERMIT_NBR AND
                         TRI.PERMIT_DT = LP.PERMIT_DT AND
                         LP.PORT_CD = L_VM.PORT_CD AND
                         LP.MFST_TYPE = L_VM.MFST_TYPE AND
                         LP.MFST_NBR = L_VM.MFST_NBR AND
                         LP.MFST_DT = L_VM.MFST_DT AND
                         L_VM.PORT_CD = L_SHP.PORT_CD AND
                         L_VM.SHIP_CD = L_SHP.SHIP_CD AND
                         VBI.STRG_LOC_CD IN (3,5) AND
                         TRI.PORT_CD = VBI.PORT_CD AND
                         TRI.MFST_TYPE = VBI.MFST_TYPE AND
                         TRI.MFST_NBR = VBI.MFST_NBR AND
                         TRI.MFST_DT = VBI.MFST_DT AND
                         TRI.BL_SEQ = VBI.BL_SEQ AND
                         TRI.ITEM_SEQ = VBI.ITEM_SEQ AND
                         VBI.PORT_CD = VC.PORT_CD (+) AND
                         VBI.MFST_TYPE = VC.MFST_TYPE (+) AND
                         VBI.MFST_NBR = VC.MFST_NBR (+) AND
                         VBI.MFST_DT = VC.MFST_DT (+) AND
                         VBI.CNTNR_SEQ = VC.CNTNR_SEQ (+) AND
                         VB.STRG_LOC_CD IN (3,5) AND
                         VBI.PORT_CD = VB.PORT_CD AND
                         VBI.MFST_TYPE = VB.MFST_TYPE AND
                         VBI.MFST_NBR = VB.MFST_NBR AND
                         VBI.MFST_DT = VB.MFST_DT AND
                         VBI.BL_SEQ = VB.BL_SEQ AND
                         VB.PORT_CD = L_BO.PORT_CD (+) AND
                         VB.MFST_TYPE = L_BO.MFST_TYPE (+) AND
                         VB.MFST_NBR = L_BO.MFST_NBR (+) AND
                         VB.MFST_DT = L_BO.MFST_DT (+) AND
                         VB.OWNER_NBR = L_BO.OWNER_NBR (+) AND
                         VB.PORT_CD = VM.PORT_CD AND
                         VB.MFST_TYPE = VM.MFST_TYPE AND
                         VB.MFST_NBR = VM.MFST_NBR AND
                         VB.MFST_DT = VM.MFST_DT AND
                         VM.PORT_CD = L_SHP2.PORT_CD AND
                         VM.SHIP_CD = L_SHP2.SHIP_CD
                   ORDER BY TRI.MFST_NBR, TRI.MFST_DT, TRI.BL_SEQ, TRI.PRCSD_ITEM_SEQ, TRI.ITEM_SEQ)
        LOOP
            -- R_CG$G_G1: break on the manifest
            IF v_prev_mfst IS NULL OR v_prev_mfst <> q.MFST_NBR || '|' || TO_CHAR (q.MFST_DT, 'YYYY-MM-MI') THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_mfst := q.MFST_NBR || '|' || TO_CHAR (q.MFST_DT, 'YYYY-MM-MI');
                v_prev_bl := NULL;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:1px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('رقــم المانفيست :', q.MFST_NBR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ المانفيست :', TO_CHAR (q.MFST_DT, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ الوصول :', TO_CHAR (q.ARRVL_DT, 'MI-MM-YYYY')) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('الباخرة وارد :', q.L_SHP_VSSL_ARBC_NAME2) || '</td><td>'
                                         || LABEL_VALUE ('الرحلة وارد :', q.VYG_NBR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ التفريغ :', TO_CHAR (q.VM_UNLD_DT, 'MI-MM-YYYY'))
                                         || '</td></tr></tbody></table>');
            END IF;
            -- R_1 (G_BL_NBR): break on the BL
            IF v_prev_bl IS NULL OR v_prev_bl <> TO_CHAR (q.BL_SEQ) THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_bl := TO_CHAR (q.BL_SEQ);
                dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                         || LABEL_VALUE ('رقــم البوليصة :', q.BL_NBR) || '</td><td>'
                                         || LABEL_VALUE ('مسلسل البوليصة :', q.BL_SEQ) || '</td><td>'
                                         || LABEL_VALUE ('مالك البوليصة :', q.L_BO_OWNER_NAME)
                                         || '</td></tr></tbody></table>');
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>""" + '</th><th>'.join(SPSS8610_ITEM_HEADINGS) + r"""</th></tr></thead><tbody>');
            END IF;
            -- R_CG$G_G3: one transshipped item row
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.PRCSD_ITEM_SEQ) || HTML_CELL (q.ITEM_GDS_DESC, 'text-align:right;')
                                     || HTML_CELL (q.CNTNR_MRK) || HTML_CELL (q.ITEM_MARK, 'text-align:right;')
                                     || HTML_CELL (q.L_SHP_VSSL_ARBC_NAME, 'text-align:right;') || HTML_CELL (q.L_VM_VYG_NBR)
                                     || HTML_CELL (TO_CHAR (q.MFST_DT2, 'MI-MM-YYYY')) || HTML_CELL (q.MFST_NBR2)
                                     || HTML_CELL (TO_CHAR (q.PERMIT_DT, 'MI-MM-YYYY')) || HTML_CELL (q.PERMIT_NBR)
                                     || HTML_CELL (q.VBI_ACTL_QTY) || HTML_CELL (q.VBI_ACTL_WGT)
                                     || HTML_CELL (TO_CHAR (q.VM_DPTR_DT, 'MI-MM-YYYY')) || '</tr>');
        END LOOP;
        IF v_prev_bl IS NOT NULL THEN
            dbms_lob.append (retVal, '</tbody></table>');
        END IF;
""")


# ----------------------------------------------------------------------------- SPSS8620 (report screen SPSS8620)
# Transshipped BL items loaded on export manifests: CG$Q_TRNSHPMT_ITEMS (same query as SPSS8610) + lexical P_ADD_WHERE
# on LOAD_PERMITS, groups CG$G_G1 (export manifest + vessel + type) > G_BL_NBR (incoming manifest + BL + owner)
# > CG$G_G3 (transshipped item row). Landscape.
SPSS8620_ITEM_HEADINGS = ('مسلسل', 'وصف الصنف', 'رقم الحاوية', 'العلامة /الشاسيه', 'تاريخ التصريح', 'رقم التصريح',
                          'الكمية', 'الوزن', 'تاريخ الابحار')
SPSS8620 = dict(
    name='SPSS8620', folder='SPSS8620', file='SPSS8620.xml', date='2026-12-15',
    query='CG$Q_TRNSHPMT_ITEMS (TRANSHP_ITEMS, LOAD_PERMITS, VSSL_MFSTS x2, SHIPS x2, VSSL_BLS, VSSL_BL_ITEMS, '
          'VSSL_CNTNRS, BL_OWNERS, CG_REF_CODES) + &P_ADD_WHERE',
    title='تقرير بالبوالص المسافنة على مانفيستات الصادر',
    caller='page 8620 through SPSS8620.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS8620/spss8620_body.sql).',
    params=[('P_CURR_PORT_CD', 'الجمرك (الفورم بيبعته باسم \'P_CURR_PORT_CD \' بمسافة - spec D5)'),
            ('P_MFST_TYPE', 'نوع مانفيست الصادر (2 أو 5) - مع رقم المانفيست بس'),
            ('P_MFST_NBR', 'رقم مانفيست الصادر (فاضي = الفترة)'),
            ('P_MFST_DT', "تاريخ المانفيست 'YYYY-MM-MI'"),
            ('START_DT', "من تاريخ مانفيست 'YYYY-MM-MI' (اختياري)"),
            ('END_DT', "إلى تاريخ مانفيست 'YYYY-MM-MI' (اختياري)"),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير')],
    notes=['الـ FROM / WHERE زي CG$Q_TRNSHPMT_ITEMS بالحرف؛ الـ lexical P_ADD_WHERE بقى binds: مع المانفيست '
           'LP.MFST_TYPE / MFST_NBR / MFST_DT، من غيره LP.MFST_TYPE IN (2,5) + الفترة على LP.MFST_DT (spec D8).',
           'الترتيب = ترتيب الـ break (مانفيست الصادر، مانفيست الوارد + BL_SEQ، PRCSD_ITEM_SEQ)؛ الـ RDF من غير ORDER BY (spec D9).',
           'CF_CG$G_G1 / CF_CG$G_G3 (return 1) و CG$SuppressFrame مالهمش أثر على البيانات. BeforeReport (ALTER SESSION) مش لازم.'],
    decls=impr.PORT_NAME_TRIGGER_DECL,
    layout=['Layout of SPSS8620.rdf (Landscape, right to left):',
            '  margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name (V_PORT_NAME_SEC1),',
            '           title P_MODULE_NAME, footer رقم التقرير / تاريخه هـ / م + page',
            '  R_CG$G_G1 (export manifest): رقم المانفيست الصادر, تاريخ مانفيست الصادر, نوع المانفيست الصادر, باخرة صادر, الرحلة صادر',
            '  R_1 (G_BL_NBR): رقم المانفيست, تاريخ المانفيست, تاريخ الوصول, الباخرة وارد, الرحلة وارد, تاريخ التفريغ,',
            '                  رقم البوليصة, مسلسل البوليصة, مالك البوليصة',
            '  R_CG$G_G3 (item): ' + ', '.join(SPSS8620_ITEM_HEADINGS)],
    formulas=impr.PORT_NAME_TRIGGER,
    vars=r"""        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_p_mfst_type          VARCHAR2 (100) := TRIM (P_PARAMETER2);
        v_p_mfst_nbr           VARCHAR2 (100) := TRIM (P_PARAMETER3);
        v_p_mfst_dt            DATE := TO_DATE (P_PARAMETER4, 'YYYY-MM-MI');
        v_start_dt             DATE := TO_DATE (P_PARAMETER5, 'YYYY-MM-MI');
        v_end_dt               DATE := TO_DATE (P_PARAMETER6, 'YYYY-MM-MI');
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER7;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER8;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_prev_mfst            VARCHAR2 (4000);  -- CG$G_G1 اللي فات (break)
        v_prev_bl              VARCHAR2 (4000);  -- G_BL_NBR اللي فات (break)
""",
    init="\n        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);\n",
    header=impr.standard_header(),
    data=r"""
        -- CG$Q_TRNSHPMT_ITEMS من الـ RDF، نفس الـ FROM / WHERE، &P_ADD_WHERE = binds
        FOR q IN (SELECT TRI.MFST_NBR MFST_NBR,
                         TRI.MFST_DT MFST_DT,
                         VM.ARRVL_DT ARRVL_DT,
                         ' '||L_SHP2.VSSL_ARBC_NAME L_SHP_VSSL_ARBC_NAME2,
                         VM.VYG_NBR VYG_NBR,
                         VM.UNLD_DT VM_UNLD_DT,
                         VB.BL_NBR BL_NBR,
                         TRI.BL_SEQ BL_SEQ,
                         ' '||L_BO.OWNER_NAME L_BO_OWNER_NAME,
                         TRI.PRCSD_ITEM_SEQ PRCSD_ITEM_SEQ,
                         ' '||VBI.ITEM_GDS_DESC ITEM_GDS_DESC,
                         VC.CNTNR_MRK CNTNR_MRK,
                         ' '||VBI.ITEM_MARK ITEM_MARK,
                         ' '||L_SHP.VSSL_ARBC_NAME L_SHP_VSSL_ARBC_NAME,
                         L_VM.VYG_NBR L_VM_VYG_NBR,
                         LP.MFST_DT MFST_DT2,
                         LP.MFST_NBR MFST_NBR2,
                         TRI.PERMIT_DT PERMIT_DT,
                         TRI.PERMIT_NBR PERMIT_NBR,
                         VBI.ACTL_QTY VBI_ACTL_QTY,
                         VBI.ACTL_WGT VBI_ACTL_WGT,
                         L_VM.DPTR_DT VM_DPTR_DT,
                         ' '||CG1.RV_MEANING MFST_TYPE_DESC
                    FROM SHIPS L_SHP2,
                         VSSL_MFSTS VM,
                         BL_OWNERS L_BO,
                         VSSL_BLS VB,
                         VSSL_CNTNRS VC,
                         VSSL_BL_ITEMS VBI,
                         SHIPS L_SHP,
                         VSSL_MFSTS L_VM,
                         LOAD_PERMITS LP,
                         TRANSHP_ITEMS TRI,
                         CG_REF_CODES CG1
                   WHERE LP.PORT_CD = v_p_curr_port_cd AND
                         -- &P_ADD_WHERE (PU CHECK_VAL)
                         (   (v_p_mfst_nbr IS NOT NULL AND
                              LP.MFST_TYPE = v_p_mfst_type AND
                              LP.MFST_NBR = v_p_mfst_nbr AND
                              TO_CHAR (LP.MFST_DT, 'YYYY-MM-MI') = TO_CHAR (v_p_mfst_dt, 'YYYY-MM-MI'))
                          OR (v_p_mfst_nbr IS NULL AND
                              LP.MFST_TYPE IN (2,5) AND
                              (v_start_dt IS NULL OR TO_CHAR (LP.MFST_DT, 'YYYY-MM-MI') >= TO_CHAR (v_start_dt, 'YYYY-MM-MI')) AND
                              (v_end_dt IS NULL OR TO_CHAR (LP.MFST_DT, 'YYYY-MM-MI') <= TO_CHAR (v_end_dt, 'YYYY-MM-MI')))) AND
                         TRI.PORT_CD = LP.PORT_CD AND
                         TRI.PERMIT_NBR = LP.PERMIT_NBR AND
                         TRI.PERMIT_DT = LP.PERMIT_DT AND
                         LP.PORT_CD = L_VM.PORT_CD AND
                         LP.MFST_TYPE = L_VM.MFST_TYPE AND
                         LP.MFST_NBR = L_VM.MFST_NBR AND
                         LP.MFST_DT = L_VM.MFST_DT AND
                         L_VM.PORT_CD = L_SHP.PORT_CD AND
                         L_VM.SHIP_CD = L_SHP.SHIP_CD AND
                         VBI.STRG_LOC_CD IN (3,5) AND
                         TRI.PORT_CD = VBI.PORT_CD AND
                         TRI.MFST_TYPE = VBI.MFST_TYPE AND
                         TRI.MFST_NBR = VBI.MFST_NBR AND
                         TRI.MFST_DT = VBI.MFST_DT AND
                         TRI.BL_SEQ = VBI.BL_SEQ AND
                         TRI.ITEM_SEQ = VBI.ITEM_SEQ AND
                         VBI.PORT_CD = VC.PORT_CD (+) AND
                         VBI.MFST_TYPE = VC.MFST_TYPE (+) AND
                         VBI.MFST_NBR = VC.MFST_NBR (+) AND
                         VBI.MFST_DT = VC.MFST_DT (+) AND
                         VBI.CNTNR_SEQ = VC.CNTNR_SEQ (+) AND
                         VB.STRG_LOC_CD IN (3,5) AND
                         VBI.PORT_CD = VB.PORT_CD AND
                         VBI.MFST_TYPE = VB.MFST_TYPE AND
                         VBI.MFST_NBR = VB.MFST_NBR AND
                         VBI.MFST_DT = VB.MFST_DT AND
                         VBI.BL_SEQ = VB.BL_SEQ AND
                         VB.PORT_CD = L_BO.PORT_CD (+) AND
                         VB.MFST_TYPE = L_BO.MFST_TYPE (+) AND
                         VB.MFST_NBR = L_BO.MFST_NBR (+) AND
                         VB.MFST_DT = L_BO.MFST_DT (+) AND
                         VB.OWNER_NBR = L_BO.OWNER_NBR (+) AND
                         VB.PORT_CD = VM.PORT_CD AND
                         VB.MFST_TYPE = VM.MFST_TYPE AND
                         VB.MFST_NBR = VM.MFST_NBR AND
                         VB.MFST_DT = VM.MFST_DT AND
                         VM.PORT_CD = L_SHP2.PORT_CD AND
                         VM.SHIP_CD = L_SHP2.SHIP_CD AND
                         CG1.RV_DOMAIN = 'MFST_TYPES' AND CG1.RV_LOW_VALUE = LP.MFST_TYPE
                   ORDER BY LP.MFST_DT, LP.MFST_NBR, TRI.MFST_DT, TRI.MFST_NBR, TRI.BL_SEQ, TRI.PRCSD_ITEM_SEQ, TRI.ITEM_SEQ)
        LOOP
            -- R_CG$G_G1: break on the export manifest
            IF v_prev_mfst IS NULL OR v_prev_mfst <> q.MFST_NBR2 || '|' || TO_CHAR (q.MFST_DT2, 'YYYY-MM-MI') THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_mfst := q.MFST_NBR2 || '|' || TO_CHAR (q.MFST_DT2, 'YYYY-MM-MI');
                v_prev_bl := NULL;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:1px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('رقم المانفيست الصادر :', q.MFST_NBR2) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ مانفيست الصادر :', TO_CHAR (q.MFST_DT2, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('نوع المانفيست الصادر :', q.MFST_TYPE_DESC) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('باخرة صادر :', q.L_SHP_VSSL_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('الرحلة صادر :', q.L_VM_VYG_NBR) || '</td><td>'
                                         || '</td></tr></tbody></table>');
            END IF;
            -- R_1 (G_BL_NBR): break on the incoming manifest + BL
            IF v_prev_bl IS NULL OR v_prev_bl <> q.MFST_NBR || '|' || TO_CHAR (q.MFST_DT, 'YYYY-MM-MI') || '|' || q.BL_SEQ THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_bl := q.MFST_NBR || '|' || TO_CHAR (q.MFST_DT, 'YYYY-MM-MI') || '|' || q.BL_SEQ;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                         || LABEL_VALUE ('رقــم المانفيست :', q.MFST_NBR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ المانفيست :', TO_CHAR (q.MFST_DT, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ الوصول :', TO_CHAR (q.ARRVL_DT, 'MI-MM-YYYY')) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('الباخرة وارد :', q.L_SHP_VSSL_ARBC_NAME2) || '</td><td>'
                                         || LABEL_VALUE ('الرحلة وارد :', q.VYG_NBR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ التفريغ :', TO_CHAR (q.VM_UNLD_DT, 'MI-MM-YYYY')) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('رقــم البوليصة :', q.BL_NBR) || '</td><td>'
                                         || LABEL_VALUE ('مسلسل البوليصة :', q.BL_SEQ) || '</td><td>'
                                         || LABEL_VALUE ('مالك البوليصة :', q.L_BO_OWNER_NAME)
                                         || '</td></tr></tbody></table>');
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>""" + '</th><th>'.join(SPSS8620_ITEM_HEADINGS) + r"""</th></tr></thead><tbody>');
            END IF;
            -- R_CG$G_G3: one transshipped item row
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.PRCSD_ITEM_SEQ) || HTML_CELL (q.ITEM_GDS_DESC, 'text-align:right;')
                                     || HTML_CELL (q.CNTNR_MRK) || HTML_CELL (q.ITEM_MARK, 'text-align:right;')
                                     || HTML_CELL (TO_CHAR (q.PERMIT_DT, 'MI-MM-YYYY')) || HTML_CELL (q.PERMIT_NBR)
                                     || HTML_CELL (q.VBI_ACTL_QTY) || HTML_CELL (q.VBI_ACTL_WGT)
                                     || HTML_CELL (TO_CHAR (q.VM_DPTR_DT, 'MI-MM-YYYY')) || '</tr>');
        END LOOP;
        IF v_prev_bl IS NOT NULL THEN
            dbms_lob.append (retVal, '</tbody></table>');
        END IF;
""")

# ----------------------------------------------------------------------------- SPSS8650 (report screen SPSS8650)
# Transshipment storage-fee waivers: CG$Q (LOAD_PERMITS, TRNSHP_STRG_WVRS, BL_STRG_FEES, SHPG_AGNTS) + lexical
# P_ADD_WHERE (period on LP.PERMIT_DT), one repeating frame R_CG$G_BL_STRG_FEES ordered by agent. Portrait.
SPSS8650_HEADINGS = ('رقم تصريح', 'تاريخ التصريح', 'رقم التعهد', 'تاريخ التعهد', 'وكيل الشحن', 'رسوم الأرضية')
SPSS8650 = dict(
    name='SPSS8650', folder='SPSS8650', file='SPSS8650.xml', date='2026-12-15',
    query='CG$Q (SHPG_AGNTS, LOAD_PERMITS, TRNSHP_STRG_WVRS, BL_STRG_FEES) + &P_ADD_WHERE + V_TIT',
    title='تقرير تعهدات إعفاء رسوم أرضية المسافنة',
    caller='page 8650 through SPSS8650.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS8650/spss8650_body.sql).',
    params=[('P_CURR_PORT_CD', 'الجمرك (الفورم بيبعته باسم \'P_CURR_PORT_CD \' بمسافة)'),
            ('START_DT', "من تاريخ تصريح 'YYYY-MM-MI' (اختياري)"),
            ('END_DT', "إلى تاريخ تصريح 'YYYY-MM-MI' (اختياري)"),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير')],
    notes=['الـ FROM / الربط زي الـ RDF بالحرف؛ LP.PORT_CD = الجمرك و TSW.WVR_STA_CD = 1 كانوا comment في الـ RDF '
           'ومطبقين هنا زي عدّ CHECK_VAL (spec D4).',
           'الفترة: الـ RDF عنده TSW.PERMIT_DT BETWEEN START_DT AND END_DT (أو الاتنين فاضيين) + P_ADD_WHERE على '
           'LP.PERMIT_DT باليوم؛ هنا كل طرف لوحده باليوم (تاريخ واحد كان بيرجع صفر سطور في الـ RDF - spec D5).',
           'V_TIT = الفترة تحت العنوان. CF_* (return 1) و CG$SuppressFrame مالهمش أثر. BeforeReport (ALTER SESSION) مش لازم.'],
    decls=impr.PORT_NAME_TRIGGER_DECL,
    layout=['Layout of SPSS8650.rdf (Portrait, right to left):',
            '  margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name (V_PORT_NAME_SEC1),',
            '           title P_MODULE_NAME + V_TIT (period), footer رقم التقرير / تاريخه هـ / م + page',
            '  R_CG$G_BL_STRG_FEES (row): ' + ', '.join(SPSS8650_HEADINGS)],
    formulas=impr.PORT_NAME_TRIGGER,
    vars=r"""        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_start_dt             DATE := TO_DATE (P_PARAMETER2, 'YYYY-MM-MI');
        v_end_dt               DATE := TO_DATE (P_PARAMETER3, 'YYYY-MM-MI');
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER4;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER5;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_title                VARCHAR2 (250);   -- V_TIT
""",
    init=r"""
        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        IF v_start_dt IS NOT NULL THEN   -- V_TITFormula
            v_title := ' فى خلال الفترة من تاريخ ' || TO_CHAR (v_start_dt, 'MI-MM-YYYY') || ' إلي تاريخ ' || TO_CHAR (v_end_dt, 'MI-MM-YYYY');
        END IF;
""",
    header=impr.standard_header(subtitle='v_title'),
    data=r"""
        dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>""" + '</th><th>'.join(SPSS8650_HEADINGS) + r"""</th></tr></thead><tbody>');
        -- CG$Q من الـ RDF، نفس الـ FROM / الربط / ORDER BY؛ &P_ADD_WHERE = binds
        FOR q IN (SELECT LP.PERMIT_NBR LP_PERMIT_NBR,
                         LP.PERMIT_DT LP_PERMIT_DT,
                         TSW.WVR_NBR WVR_NBR,
                         TSW.WVR_DT WVR_DT,
                         ' '||SHAG.AGNT_ARBC_NAME AGNT_ARBC_NAME,
                         OBS.STRG_FEES STRG_FEES
                    FROM SHPG_AGNTS SHAG,
                         LOAD_PERMITS LP,
                         TRNSHP_STRG_WVRS TSW,
                         BL_STRG_FEES OBS
                   WHERE LP.PORT_CD = v_p_curr_port_cd AND
                         TSW.WVR_STA_CD = 1 AND
                         TSW.PORT_CD = LP.PORT_CD AND
                         TSW.PERMIT_NBR = LP.PERMIT_NBR AND
                         TSW.PERMIT_DT = LP.PERMIT_DT AND
                         LP.SHPG_AGNT_NBR = SHAG.SHPG_AGNT_NBR AND
                         TSW.PORT_CD = OBS.PORT_CD AND
                         TSW.PERMIT_NBR = OBS.PERMIT_NBR AND
                         TSW.PERMIT_DT = OBS.PERMIT_DT AND
                         -- BETWEEN :START_DT AND :END_DT + &P_ADD_WHERE (CHECK_VAL)
                         (v_start_dt IS NULL OR TO_CHAR (LP.PERMIT_DT, 'YYYY-MM-MI') >= TO_CHAR (v_start_dt, 'YYYY-MM-MI')) AND
                         (v_end_dt IS NULL OR TO_CHAR (LP.PERMIT_DT, 'YYYY-MM-MI') <= TO_CHAR (v_end_dt, 'YYYY-MM-MI'))
                   ORDER BY SHAG.AGNT_ARBC_NAME)
        LOOP
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.LP_PERMIT_NBR) || HTML_CELL (TO_CHAR (q.LP_PERMIT_DT, 'MI-MM-YYYY'))
                                     || HTML_CELL (q.WVR_NBR) || HTML_CELL (TO_CHAR (q.WVR_DT, 'MI-MM-YYYY'))
                                     || HTML_CELL (q.AGNT_ARBC_NAME, 'text-align:right;')
                                     || HTML_CELL (q.STRG_FEES) || '</tr>');
        END LOOP;
        dbms_lob.append (retVal, '</tbody></table>');
""")

# ----------------------------------------------------------------------------- SPSS8660 (report screen SPSS8660)
# Transshipment load permits of a period: CG$Q_LOAD_PERMITS (COUNTRIES, FORIEGN_PORTS, SHIPS, VSSL_MFSTS, SHPG_AGNTS,
# LOAD_PERMITS) ordered by permit number, per-permit formulas V_BLS_COUNT / V_CNTNER_COUNT / V_VEHICLS /
# V_OTHER_UNITES and their report totals. Landscape.
SPSS8660_HEADINGS = ('التصريح', 'تاريخ التصريح', 'المتجهة الى دولة', 'وكيل الشحن', 'مانفيست صادر', 'الباخرة',
                     'تاريخ الشحن', 'رقم الرحلة', 'تاريخ الوصول', 'البوالص', 'الحاويات', 'المركبات', 'الطرود')
SPSS8660 = dict(
    name='SPSS8660', folder='SPSS8660', file='SPSS8660.xml', date='2026-12-15',
    query='CG$Q_LOAD_PERMITS + V_BLS_COUNT / V_CNTNER_COUNT / V_VEHICLS / V_OTHER_UNITES + V_TOT_* + V_NAME',
    title='تقرير تصاريح تحميل المسافنة',
    caller='page 8660 through SPSS8660.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS8660/spss8660_body.sql).',
    params=[('P_CURR_PORT_CD', 'الجمرك (الفورم بيبعته باسم \'P_CURR_PORT_CD \' بمسافة)'),
            ('START_DT', "من تاريخ تصريح 'YYYY-MM-MI' (إجباري)"),
            ('END_DT', "إلى تاريخ تصريح 'YYYY-MM-MI' (إجباري)"),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير')],
    notes=['الـ FROM / الربط / ORDER BY LP.PERMIT_NBR زي الـ RDF بالحرف.',
           'الفترة: الـ RDF عنده LP.PERMIT_DT BETWEEN START_DT AND END_DT (بالوقت)، والعدّ في CHECK_VAL باليوم '
           "('YYYY-MM-MI')؛ هنا باليوم زي العدّ عشان يوم النهاية يدخل كامل (spec D4).",
           'V_NAME = الفترة تحت العنوان. الأعمدة الأربعة الأخيرة = الـ formulas لكل تصريح، وسطر المجموع = V_TOT_*.',
           'CF_* و CG$SuppressFrame مالهمش أثر. BeforeReport (ALTER SESSION) مش لازم.'],
    decls=impr.PORT_NAME_TRIGGER_DECL,
    layout=['Layout of SPSS8660.rdf (main section landscape, right to left):',
            '  margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name (V_PORT_NAME_SEC1),',
            '           title P_MODULE_NAME + V_NAME (period), footer رقم التقرير / تاريخه هـ / م + page',
            '  R_CG$G_LOAD_PERMITS (row): ' + ', '.join(SPSS8660_HEADINGS),
            '  M_1: المجموع: V_TOT_BLS, V_TOT_CNTNRS, V_TOT_VEHICLS, V_TOT_OTHERS'],
    formulas=impr.PORT_NAME_TRIGGER,
    vars=r"""        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_start_dt             DATE := TO_DATE (P_PARAMETER2, 'YYYY-MM-MI');
        v_end_dt               DATE := TO_DATE (P_PARAMETER3, 'YYYY-MM-MI');
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER4;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER5;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_title                VARCHAR2 (250);   -- V_NAME
        v_bls                  NUMBER;           -- V_BLS_COUNT
        v_cntnrs               NUMBER;           -- V_CNTNER_COUNT
        v_vehicles             NUMBER;           -- V_VEHICLS
        v_others               NUMBER;           -- V_OTHER_UNITES
        v_tot_bls              NUMBER := 0;      -- V_TOT_BLS
        v_tot_cntnrs           NUMBER := 0;      -- V_TOT_CNTNRS
        v_tot_vehicles         NUMBER := 0;      -- V_TOT_VEHICLS
        v_tot_others           NUMBER := 0;      -- V_TOT_OTHERS
""",
    init=r"""
        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        IF v_start_dt IS NOT NULL THEN   -- V_NAMEFormula
            v_title := ' فى خلال الفترة من تاريخ ' || TO_CHAR (v_start_dt, 'MI-MM-YYYY') || '  الى تاريخ ' || TO_CHAR (v_end_dt, 'MI-MM-YYYY');
        END IF;
""",
    header=impr.standard_header(subtitle='v_title'),
    data=r"""
        dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>""" + '</th><th>'.join(SPSS8660_HEADINGS) + r"""</th></tr></thead><tbody>');
        -- CG$Q_LOAD_PERMITS من الـ RDF، نفس الـ FROM / الربط / ORDER BY
        FOR q IN (SELECT LP.PERMIT_NBR PERMIT_NBR,
                         LP.PERMIT_DT PERMIT_DT,
                         L_CTRY.CRTY_ARBC_NAME L_CTRY_CRTY_ARBC_NAME,
                         L_SHAG.AGNT_ARBC_NAME L_SHAG_AGNT_ARBC_NAME,
                         LP.MFST_NBR MFST_NBR,
                         L_SHP.VSSL_ARBC_NAME L_SHP_VSSL_ARBC_NAME,
                         L_VM2.DPTR_DT L_VM2_DPTR_DT,
                         L_VM2.VYG_NBR L_VM2_VYG_NBR,
                         L_VM2.ARRVL_DT L_VM2_ARRVL_DT,
                         LP.PORT_CD PORT_CD
                    FROM COUNTRIES L_CTRY,
                         FORIEGN_PORTS L_FP,
                         SHIPS L_SHP,
                         VSSL_MFSTS L_VM2,
                         SHPG_AGNTS L_SHAG,
                         LOAD_PERMITS LP
                   WHERE (LP.PORT_CD = v_p_curr_port_cd) AND
                         -- LP.PERMIT_DT BETWEEN :START_DT AND :END_DT, by day as CHECK_VAL (spec D4)
                         TO_CHAR (LP.PERMIT_DT, 'YYYY-MM-MI') >= TO_CHAR (v_start_dt, 'YYYY-MM-MI') AND
                         TO_CHAR (LP.PERMIT_DT, 'YYYY-MM-MI') <= TO_CHAR (v_end_dt, 'YYYY-MM-MI') AND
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
                         L_FP.CTRY_CD = L_CTRY.CTRY_CD
                   ORDER BY LP.PERMIT_NBR)
        LOOP
            -- V_BLS_COUNTFormula
            SELECT COUNT (DISTINCT BL_SEQ) INTO v_bls FROM TRANSHP_ITEMS
             WHERE PORT_CD = q.PORT_CD AND PERMIT_NBR = q.PERMIT_NBR AND PERMIT_DT = q.PERMIT_DT;
            -- V_CNTNER_COUNTFormula
            SELECT COUNT (*) INTO v_cntnrs
              FROM (SELECT DISTINCT VBI.PORT_CD, VBI.MFST_TYPE, VBI.MFST_NBR, VBI.MFST_DT, VBI.CNTNR_SEQ
                      FROM TRANSHP_ITEMS TI, VSSL_BL_ITEMS VBI
                     WHERE TI.PORT_CD = q.PORT_CD AND TI.PERMIT_NBR = q.PERMIT_NBR AND TI.PERMIT_DT = q.PERMIT_DT
                       AND VBI.PORT_CD = TI.PORT_CD AND VBI.MFST_TYPE = TI.MFST_TYPE AND VBI.MFST_NBR = TI.MFST_NBR
                       AND VBI.MFST_DT = TI.MFST_DT AND VBI.BL_SEQ = TI.BL_SEQ AND VBI.ITEM_SEQ = TI.ITEM_SEQ
                       AND VBI.CNTNR_SEQ IS NOT NULL);
            -- V_VEHICLSFormula
            SELECT COUNT (*) INTO v_vehicles FROM TRANSHP_ITEMS TI
             WHERE TI.PORT_CD = q.PORT_CD AND TI.PERMIT_NBR = q.PERMIT_NBR AND TI.PERMIT_DT = q.PERMIT_DT
               AND EXISTS (SELECT NULL FROM VSSL_BL_ITEMS VBI, SEA_GOODS_TYPES SGT
                            WHERE VBI.PORT_CD = TI.PORT_CD AND VBI.MFST_TYPE = TI.MFST_TYPE AND VBI.MFST_NBR = TI.MFST_NBR
                              AND VBI.MFST_DT = TI.MFST_DT AND VBI.BL_SEQ = TI.BL_SEQ AND VBI.ITEM_SEQ = TI.ITEM_SEQ
                              AND VBI.GDS_TYPE_CD = SGT.GDS_TYPE_CD AND SGT.MARK_REQ = 1);
            -- V_OTHER_UNITESFormula
            SELECT SUM (VBI.ACTL_QTY) INTO v_others
              FROM VSSL_BL_ITEMS VBI, SEA_GOODS_TYPES SGT, TRANSHP_ITEMS TI
             WHERE TI.PORT_CD = q.PORT_CD AND TI.PERMIT_NBR = q.PERMIT_NBR AND TI.PERMIT_DT = q.PERMIT_DT
               AND VBI.PORT_CD = TI.PORT_CD AND VBI.MFST_TYPE = TI.MFST_TYPE AND VBI.MFST_NBR = TI.MFST_NBR
               AND VBI.MFST_DT = TI.MFST_DT AND VBI.BL_SEQ = TI.BL_SEQ AND VBI.ITEM_SEQ = TI.ITEM_SEQ
               AND VBI.CNTNR_SEQ IS NULL AND VBI.GDS_TYPE_CD = SGT.GDS_TYPE_CD AND SGT.MARK_REQ <> 1;
            v_tot_bls      := v_tot_bls + NVL (v_bls, 0);
            v_tot_cntnrs   := v_tot_cntnrs + NVL (v_cntnrs, 0);
            v_tot_vehicles := v_tot_vehicles + NVL (v_vehicles, 0);
            v_tot_others   := v_tot_others + NVL (v_others, 0);
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.PERMIT_NBR) || HTML_CELL (TO_CHAR (q.PERMIT_DT, 'MI-MM-YYYY'))
                                     || HTML_CELL (q.L_CTRY_CRTY_ARBC_NAME, 'text-align:right;')
                                     || HTML_CELL (q.L_SHAG_AGNT_ARBC_NAME, 'text-align:right;')
                                     || HTML_CELL (q.MFST_NBR)
                                     || HTML_CELL (q.L_SHP_VSSL_ARBC_NAME, 'text-align:right;')
                                     || HTML_CELL (TO_CHAR (q.L_VM2_DPTR_DT, 'MI-MM-YYYY'))
                                     || HTML_CELL (q.L_VM2_VYG_NBR)
                                     || HTML_CELL (TO_CHAR (q.L_VM2_ARRVL_DT, 'MI-MM-YYYY'))
                                     || HTML_CELL (v_bls) || HTML_CELL (v_cntnrs)
                                     || HTML_CELL (v_vehicles) || HTML_CELL (v_others) || '</tr>');
        END LOOP;
        -- M_1: المجموع: V_TOT_BLS / V_TOT_CNTNRS / V_TOT_VEHICLS / V_TOT_OTHERS (valueIfNull 0)
        dbms_lob.append (retVal, '<tr><td colspan="9" style="text-align:left;font-weight:bold;">المجموع:</td>'
                                 || HTML_CELL (v_tot_bls) || HTML_CELL (v_tot_cntnrs)
                                 || HTML_CELL (v_tot_vehicles) || HTML_CELL (v_tot_others) || '</tr>');
        dbms_lob.append (retVal, '</tbody></table>');
""")


# ----------------------------------------------------------------------------- SPSS8670 (report screen SPSS8670)
# BLs in storage location 3 / 5 (BL status 0 / 1) of one incoming manifest or of a Hijri period: CG$Q_DLVRD_ITEMS with
# groups CG$G_MAS_G (manifest + vessel / agent) > G_OWNER_NBR (BL) > CG$G_DET_G (item row) + V_TIT. Landscape.
SPSS8670_ITEM_HEADINGS = ('م', 'وصف الصنف', 'م.الحاوية', 'علامة الحاوية', 'نوع الحاوية', 'العلامة /الشاسيه',
                          'الكمية', 'الوزن')
SPSS8670 = dict(
    name='SPSS8670', folder='SPSS8670', file='SPSS8670.xml', date='2026-12-15',
    query='CG$Q_DLVRD_ITEMS (VSSL_MFSTS, VSSL_BLS, VSSL_BL_ITEMS, VSSL_CNTNRS, CNTNR_TYPES, BL_OWNERS, SHIPS, '
          'SHPG_AGNTS, FORIEGN_PORTS, COUNTRIES, CG_REF_CODES x3) + &P_ADD_WHERE + V_TIT',
    title='تقرير بوالص تخص وكيل الشحن / مالك على رحلة',
    caller='page 8670 through SPSS8670.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS8670/spss8670_body.sql).',
    params=[('P_CURR_PORT_CD', 'الجمرك (الفورم بيبعته باسم \'P_CURR_PORT_CD \' بمسافة)'),
            ('P_MFST_TYPE', 'نوع المانفيست (1 أو 4؛ مع رقم المانفيست بس)'),
            ('P_MFST_NBR', 'رقم المانفيست (فاضي = الفترة)'),
            ('P_MFST_DT', "تاريخ المانفيست 'YYYY-MM-MI'"),
            ('START_DT', "من تاريخ مانفيست 'YYYY-MM-MI' (اختياري)"),
            ('END_DT', "إلى تاريخ مانفيست 'YYYY-MM-MI' (اختياري)"),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير')],
    notes=['الـ FROM / WHERE زي CG$Q_DLVRD_ITEMS بالحرف (CG12 BL_STAGES inner، المالك / الحاوية / CG / CG1 outer). '
           '&P_ADD_WHERE (نص SQL من CHECK_VAL) اتحول لـ binds: مانفيست (نوع + رقم + يوم التاريخ) أو MFST_TYPE IN (1,4) + '
           'كل طرف من الفترة باليوم YYYY-MM-MI.',
           'V_TIT = الفترة تحت العنوان؛ الـ RDF بيطبعها دايماً حتى من غير تواريخ، هنا بس لو في تاريخ (spec D6).',
           'الترتيب = ترتيب الـ break (المانفيست، BL_SEQ، ITEM_SEQ)؛ الـ RDF من غير ORDER BY. ITEM_GDS_DESC في جروب '
           'البوليصة في الـ RDF بس مطبوع في سطر الصنف: هنا في سطر الصنف (spec D7).',
           'CF_CG$G_MAS_G (return 1) و CG$SuppressFrame مالهمش أثر. BeforeReport (ALTER SESSION) مش لازم.'],
    decls=impr.PORT_NAME_TRIGGER_DECL,
    layout=['Layout of SPSS8670.rdf (Landscape, right to left):',
            '  margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name (V_PORT_NAME_SEC1),',
            '           title P_MODULE_NAME + V_TIT (period), footer رقم التقرير / تاريخه هـ / م + page',
            '  R_CG$G_MAS_G1 (manifest): رقم المانفيست, لسنة, تاريخ المانفيست, الباخرة, رقم الرحلة, الوكيل الملاحي,',
            '           تاريخ الوصول, تاريخ التفريغ',
            '  BL frame: مسلسل بوليصة, الرقم الأصلي, المالك, ميناء الشحن, بلد الشحن, عدد الأصناف, عدد الحاويات,',
            '           وزن البوليصة, تصنيف الشحنة, مرحلة البوليصة',
            '  item frame: ' + ', '.join(SPSS8670_ITEM_HEADINGS)],
    formulas=impr.PORT_NAME_TRIGGER,
    vars=r"""        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_p_mfst_type          VARCHAR2 (100) := TRIM (P_PARAMETER2);
        v_p_mfst_nbr           VARCHAR2 (100) := TRIM (P_PARAMETER3);
        v_p_mfst_dt            DATE := TO_DATE (P_PARAMETER4, 'YYYY-MM-MI');
        v_start_dt             DATE := TO_DATE (P_PARAMETER5, 'YYYY-MM-MI');
        v_end_dt               DATE := TO_DATE (P_PARAMETER6, 'YYYY-MM-MI');
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER7;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER8;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_title                VARCHAR2 (250);   -- V_TIT
        v_prev_mfst            VARCHAR2 (4000);  -- CG$G_MAS_G اللي فات (break)
        v_prev_bl              VARCHAR2 (4000);  -- G_OWNER_NBR اللي فات (break)
""",
    init=r"""
        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        IF v_p_mfst_nbr IS NULL AND (v_start_dt IS NOT NULL OR v_end_dt IS NOT NULL) THEN   -- V_TITFormula (spec D6)
            v_title := ' خلال الفترة من تاريخ' || TO_CHAR (v_start_dt, 'MI-MM-YYYY') || ' إلى تاريخ ' || TO_CHAR (v_end_dt, 'MI-MM-YYYY');
        END IF;
""",
    header=impr.standard_header(subtitle='v_title'),
    data=r"""
        -- CG$Q_DLVRD_ITEMS من الـ RDF (أعمدة الـ layout)، نفس الـ FROM / WHERE؛ &P_ADD_WHERE = binds
        FOR q IN (SELECT VB.MFST_TYPE MFST_TYPE,
                         VB.MFST_NBR MFST_NBR22,
                         VM.MFST_YEAR VM_MFST_YEAR,
                         VB.MFST_DT MFST_DT22,
                         ' '||L_SHP.VSSL_ARBC_NAME L_SHP_VSSL_ARBC_NAME,
                         ' '||L_SHAG.AGNT_ARBC_NAME L_SHAG_AGNT_ARBC_NAME,
                         VM.VYG_NBR VYG_NBR,
                         VM.ARRVL_DT ARRVL_DT,
                         VM.UNLD_DT VM_UNLD_DT,
                         VB.BL_SEQ BL_SEQ22,
                         VB.BL_NBR BL_NBR,
                         ' '||BO.OWNER_NAME OWNER_NAME,
                         VB.BL_TOT_ITEMS BL_TOT_ITEMS,
                         VB.BL_CNTNRS_QTY BL_CNTNRS_QTY,
                         VB.BL_TOT_KG_WGT BL_TOT_KG_WGT,
                         ' '||CG1.RV_MEANING SHPMT_TYPE_CDM,
                         ' '||L_CTRY.CRTY_ARBC_NAME L_CTRY_CRTY_ARBC_NAME,
                         L_FP.PORT_ENG_NAME L_FP_PORT_ENG_NAME,
                         ' '||CG12.RV_MEANING BL_STG_CDM,
                         VBI.ITEM_SEQ ITEM_SEQ2,
                         ' '||VBI.ITEM_GDS_DESC ITEM_GDS_DESC,
                         VBI.CNTNR_SEQ CNTNR_SEQ2,
                         VC.CNTNR_MRK CNTNR_MRK,
                         ' '||L_CNTT.CNTNR_TYPE L_CNTT_CNTNR_TYPE,
                         ' '||VBI.ITEM_MARK ITEM_MARK,
                         VBI.ACTL_QTY VBI_ACTL_QTY,
                         VBI.ACTL_WGT VBI_ACTL_WGT
                    FROM CG_REF_CODES CG12,
                         CG_REF_CODES CG1,
                         CG_REF_CODES CG,
                         COUNTRIES L_CTRY,
                         FORIEGN_PORTS L_FP,
                         BL_OWNERS BO,
                         SHIPS L_SHP,
                         SHPG_AGNTS L_SHAG,
                         VSSL_MFSTS VM,
                         VSSL_BLS VB,
                         CNTNR_TYPES L_CNTT,
                         VSSL_CNTNRS VC,
                         VSSL_BL_ITEMS VBI
                   WHERE VB.PORT_CD = v_p_curr_port_cd AND
                         -- &P_ADD_WHERE (CHECK_VAL): the manifest, or MFST_TYPE IN (1,4) + the period by day
                         ((v_p_mfst_nbr IS NOT NULL AND
                           VB.MFST_TYPE = v_p_mfst_type AND
                           VB.MFST_NBR = v_p_mfst_nbr AND
                           TO_CHAR (VB.MFST_DT, 'YYYY-MM-MI') = TO_CHAR (v_p_mfst_dt, 'YYYY-MM-MI'))
                          OR
                          (v_p_mfst_nbr IS NULL AND
                           VB.MFST_TYPE IN (1,4) AND
                           (v_start_dt IS NULL OR TO_CHAR (VB.MFST_DT, 'YYYY-MM-MI') >= TO_CHAR (v_start_dt, 'YYYY-MM-MI')) AND
                           (v_end_dt IS NULL OR TO_CHAR (VB.MFST_DT, 'YYYY-MM-MI') <= TO_CHAR (v_end_dt, 'YYYY-MM-MI')))) AND
                         VB.BL_STA_CD IN (0,1) AND
                         VB.STRG_LOC_CD IN (3,5) AND
                         VB.PORT_CD = VBI.PORT_CD AND
                         VB.MFST_TYPE = VBI.MFST_TYPE AND
                         VB.MFST_NBR = VBI.MFST_NBR AND
                         VB.MFST_DT = VBI.MFST_DT AND
                         VB.BL_SEQ = VBI.BL_SEQ AND
                         VBI.STRG_LOC_CD IN (3,5) AND
                         VB.PORT_CD = VM.PORT_CD AND
                         VB.MFST_TYPE = VM.MFST_TYPE AND
                         VB.MFST_NBR = VM.MFST_NBR AND
                         VB.MFST_DT = VM.MFST_DT AND
                         VB.PORT_CD = BO.PORT_CD (+) AND
                         VB.MFST_TYPE = BO.MFST_TYPE (+) AND
                         VB.MFST_NBR = BO.MFST_NBR (+) AND
                         VB.MFST_DT = BO.MFST_DT (+) AND
                         VB.OWNER_NBR = BO.OWNER_NBR (+) AND
                         VB.CTRY_CD = L_FP.CTRY_CD AND
                         VB.FRGN_PORT_CD = L_FP.PORT_CD AND
                         VB.FRGN_PORT_TYPE_CD = L_FP.PORT_TYPE_CD AND
                         VBI.PORT_CD = VC.PORT_CD (+) AND
                         VBI.MFST_TYPE = VC.MFST_TYPE (+) AND
                         VBI.MFST_NBR = VC.MFST_NBR (+) AND
                         VBI.MFST_DT = VC.MFST_DT (+) AND
                         VBI.CNTNR_SEQ = VC.CNTNR_SEQ (+) AND
                         VC.CNTNR_TYPE_CD = L_CNTT.CNTNR_TYPE_CD (+) AND
                         VM.SHPG_AGNT_NBR = L_SHAG.SHPG_AGNT_NBR AND
                         VM.PORT_CD = L_SHP.PORT_CD AND
                         VM.SHIP_CD = L_SHP.SHIP_CD AND
                         L_FP.CTRY_CD = L_CTRY.CTRY_CD AND
                         CG.RV_DOMAIN (+) = 'STRG_LOC' AND CG.RV_LOW_VALUE (+) = VBI.STRG_LOC_CD AND
                         CG1.RV_DOMAIN (+) = 'SHPMT_TYPE' AND CG1.RV_LOW_VALUE (+) = VB.SHPMT_TYPE_CD AND
                         CG12.RV_DOMAIN = 'BL_STAGES' AND CG12.RV_LOW_VALUE = VB.BL_STG_CD
                   ORDER BY VB.MFST_DT, VB.MFST_TYPE, VB.MFST_NBR, VB.BL_SEQ, VBI.ITEM_SEQ)
        LOOP
            -- R_CG$G_MAS_G1: break on the manifest
            IF v_prev_mfst IS NULL OR v_prev_mfst <> q.MFST_TYPE || '|' || q.MFST_NBR22 || '|' || TO_CHAR (q.MFST_DT22, 'YYYY-MM-MI') THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_mfst := q.MFST_TYPE || '|' || q.MFST_NBR22 || '|' || TO_CHAR (q.MFST_DT22, 'YYYY-MM-MI');
                v_prev_bl := NULL;
                dbms_lob.append (retVal, '<table class="grp" dir="rtl" style="border-bottom:1px solid #0e0f50;"><tbody><tr><td>'
                                         || LABEL_VALUE ('رقم المانفيست :', q.MFST_NBR22) || '</td><td>'
                                         || LABEL_VALUE ('لسنة :', q.VM_MFST_YEAR) || '</td><td>'
                                         || LABEL_VALUE ('تاريخ المانفيست :', TO_CHAR (q.MFST_DT22, 'MI-MM-YYYY')) || '</td><td>'
                                         || LABEL_VALUE ('رقــم الـرحـلـــة:', q.VYG_NBR) || '</td></tr><tr><td colspan="2">'
                                         || LABEL_VALUE ('الباخرة :', q.L_SHP_VSSL_ARBC_NAME) || '</td><td colspan="2">'
                                         || LABEL_VALUE ('الوكيل الملاحي :', q.L_SHAG_AGNT_ARBC_NAME) || '</td></tr><tr><td colspan="2">'
                                         || LABEL_VALUE ('تاريخ الوصول :', TO_CHAR (q.ARRVL_DT, 'MI-MM-YYYY')) || '</td><td colspan="2">'
                                         || LABEL_VALUE ('تـاريـخ الـتـفـريـغ :', TO_CHAR (q.VM_UNLD_DT, 'MI-MM-YYYY'))
                                         || '</td></tr></tbody></table>');
            END IF;
            -- G_OWNER_NBR: break on the BL
            IF v_prev_bl IS NULL OR v_prev_bl <> TO_CHAR (q.BL_SEQ22) THEN
                IF v_prev_bl IS NOT NULL THEN
                    dbms_lob.append (retVal, '</tbody></table>');
                END IF;
                v_prev_bl := TO_CHAR (q.BL_SEQ22);
                dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                         || LABEL_VALUE ('مسلسل بوليصة :', q.BL_SEQ22) || '</td><td>'
                                         || LABEL_VALUE ('الـرقـم الأصـلي :', q.BL_NBR) || '</td><td colspan="2">'
                                         || LABEL_VALUE ('المالك :', q.OWNER_NAME) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('ميناء الشحن :', q.L_FP_PORT_ENG_NAME) || '</td><td>'
                                         || LABEL_VALUE ('بلد الشحن :', q.L_CTRY_CRTY_ARBC_NAME) || '</td><td>'
                                         || LABEL_VALUE ('تصنيف الشحنـة:', q.SHPMT_TYPE_CDM) || '</td><td>'
                                         || LABEL_VALUE ('مرحلة البوليصة :', q.BL_STG_CDM) || '</td></tr><tr><td>'
                                         || LABEL_VALUE ('عدد الأصناف :', q.BL_TOT_ITEMS) || '</td><td>'
                                         || LABEL_VALUE ('عدد الحاويات :', q.BL_CNTNRS_QTY) || '</td><td colspan="2">'
                                         || LABEL_VALUE ('وزن البوليصة :', q.BL_TOT_KG_WGT)
                                         || '</td></tr></tbody></table>');
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>""" + '</th><th>'.join(SPSS8670_ITEM_HEADINGS) + r"""</th></tr></thead><tbody>');
            END IF;
            -- CG$G_DET_G: one item row
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (q.ITEM_SEQ2) || HTML_CELL (q.ITEM_GDS_DESC, 'text-align:right;')
                                     || HTML_CELL (q.CNTNR_SEQ2) || HTML_CELL (q.CNTNR_MRK)
                                     || HTML_CELL (q.L_CNTT_CNTNR_TYPE, 'text-align:right;')
                                     || HTML_CELL (q.ITEM_MARK, 'text-align:right;')
                                     || HTML_CELL (q.VBI_ACTL_QTY) || HTML_CELL (q.VBI_ACTL_WGT) || '</tr>');
        END LOOP;
        IF v_prev_bl IS NOT NULL THEN
            dbms_lob.append (retVal, '</tbody></table>');
        END IF;
""")



# ----------------------------------------------------------------------------- SPSS8690 (report screen SPSS8690)
# Transshipment load permits of a period by payment status, grouped by shipping agent: CG$Q_LOAD_PERMITS (COUNTRIES,
# FORIEGN_PORTS, SHIPS, VSSL_MFSTS, SHPG_AGNTS, LOAD_PERMITS, NOT EXISTS REV_COLL_DOC_INSES) + &P_ADD_WHERE (agent /
# status) ordered by agent, permit; group G_L_SHAG_AGNT_ARBC_NAME (agent + TOTAL_STRG_FEES), CF_PAYMENT_STATUS,
# CF_TOTL_FEES, V_NAME. Portrait.
SPSS8690_HEADINGS = ('التصريح', 'تاريخ التصريح', 'المتجهة الى', 'مانفيست', 'الباخرة', 'تاريخ الإبحار',
                     'حالة التصريح', 'قيمة الأرضيات')
SPSS8690 = dict(
    name='SPSS8690', folder='SPSS8690', file='SPSS8690.xml', date='2026-12-15', size='A4 portrait',
    query='CG$Q_LOAD_PERMITS + &P_ADD_WHERE (binds) + CF_PAYMENT_STATUS / CF_TOTL_FEES / TOTAL_STRG_FEES + V_NAME',
    title='تقرير حالة تصاريح تحميل المسافنة',
    caller='page 8690 through SPSS8690.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS8690/spss8690_body.sql).',
    params=[('P_CURR_PORT_CD', 'الجمرك (الفورم بيبعته باسم \'P_CURR_PORT_CD \' بمسافة)'),
            ('START_DT', "من تاريخ تصريح 'YYYY-MM-MI' (إجباري)"),
            ('END_DT', "إلى تاريخ تصريح 'YYYY-MM-MI' (إجباري)"),
            ('P_SHPG_AGNT_NBR', 'وكيل الشحن (فاضي = كل الوكلاء؛ نص، من غير TO_NUMBER)'),
            ('P_STA_CD', 'حالة التصريح 1..5 (P_ADD_WHERE في الـ RDF)'),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير')],
    notes=['الـ FROM / الربط / NOT EXISTS REV_COLL_DOC_INSES / ORDER BY LP.SHPG_AGNT_NBR, LP.PERMIT_NBR زي الـ RDF بالحرف.',
           '&P_ADD_WHERE (نص SQL من CHECK_VAL) اتحول لـ binds: الوكيل + الحالة (1 = PYMT_STA_CD 0، 2 = 1، 3 = 2 وأرضيات > 0، '
           '4 = 0/1 أو 2 وأرضيات > 0، 5 = كله).',
           'CF_PAYMENT_STATUS = RV_MEANING من CG_REF_CODES (PYMT_STATUS)، CF_TOTL_FEES = مجموع BL_STRG_FEES للتصريح، '
           'مجموع الوكيل (TOTAL_STRG_FEES) بيظهر بس لو أكبر من صفر زي الـ format triggers.',
           'CF_CG$G_LOAD_PERMITS و CG$SuppressFrame مالهمش أثر. BeforeReport (ALTER SESSION) مش لازم.'],
    decls=impr.PORT_NAME_TRIGGER_DECL,
    layout=['Layout of SPSS8690.rdf (Portrait, right to left):',
            '  margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name (V_PORT_NAME_SEC1),',
            '           title P_MODULE_NAME + V_NAME (period), footer رقم التقرير / تاريخه هـ / م + page',
            '  R_1 (G_L_SHAG_AGNT_ARBC_NAME): وكيل الشحن : name + number; مجموع الأرضيات المستحقة (only > 0)',
            '  R_CG$G_LOAD_PERMITS1 (row): ' + ', '.join(SPSS8690_HEADINGS)],
    formulas=impr.PORT_NAME_TRIGGER,
    vars=r"""        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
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
""",
    init=r"""
        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        IF v_start_dt IS NOT NULL THEN   -- V_NAMEFormula
            v_title := ' خلال الفترة من تاريخ ' || TO_CHAR (v_start_dt, 'MI-MM-YYYY') || '  الى تاريخ ' || TO_CHAR (v_end_dt, 'MI-MM-YYYY');
        END IF;
""",
    header=impr.standard_header(subtitle='v_title'),
    data=r"""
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
                dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>""" + '</th><th>'.join(SPSS8690_HEADINGS) + r"""</th></tr></thead><tbody>');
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
""")

# ----------------------------------------------------------------------------- SPSS8801 (report screen SPSS8801)
# Declarations with a sea delivery order of a period and their container marks: Q_1 (SEA_DLVY_ITEMS, SEA_DLVY_ORDERS,
# DECLARATIONS, DCLTN_STATUS, IMPORTERS, BRKR_MSTR, VSSL_BL_ITEMS, VSSL_CNTNRS) + &whereord (CHECK_VAL: status <> 5 =
# inner joins; empty / 5 = outer joins + containers not out of the gate); group G_DCLTN_DCLTN_NBR, detail CG$G_DET_G
# (CNTNR_MRK), totals V_DCLTN_NBR / V_CNTNR_MRK, V_TIT, CF_GRP. Landscape.
SPSS8801_HEADINGS = ('رقم البيان', 'تاريخ البيان', 'حالة البيان', 'اسم المستورد', 'اسم المخلص', 'علامة الحاوية')
SPSS8801_FILTERS = r"""
                     AND sdo.dcltn_isn IS NOT NULL
                     AND sdi.port_cd = sdo.port_cd AND sdi.shpg_agnt_nbr = sdo.shpg_agnt_nbr
                     AND sdi.do_nbr = sdo.do_nbr AND sdi.do_iss_dt = sdo.do_iss_dt
                     AND dcltn.dcltn_nbr IS NOT NULL
                     AND dcltn.group_id = NVL (v_p_grp_id, dcltn.group_id)
                     AND dcltn.dcltn_sta_cd = NVL (v_p_dcltn_sta_cd, dcltn.dcltn_sta_cd)
                     AND dcltn.dcltn_dt BETWEEN v_start_dt AND v_end_dt
                     AND dcltn.lic_type = NVL (v_p_lic_type, dcltn.lic_type)
                     AND dcltn.lic_nbr = NVL (v_p_lic_nbr, dcltn.lic_nbr)"""
SPSS8801_GATE = r"""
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
                             AND dgt.dgt_type = 3 AND dgt.dcltn_isn = dcltn.dcltn_isn)"""
SPSS8801_SELECT = r"""SELECT DISTINCT dcltn.dcltn_nbr dcltn_dcltn_nbr, dcltn.dcltn_dt dcltn_dcltn_dt, dcltn.dcltn_isn dcltn_dcltn_isn,
                         ' ' || dcltn_st.dcltn_sta_desc dcltn_sta_desc, ' ' || l_imp.arbc_impr_name l_imp_arbc_impr_name,
                         ' ' || l_bkm.brkr_name l_bkm_brkr_name, vc.cntnr_mrk cntnr_mrk
                    FROM vssl_cntnrs vc, vssl_bl_items vbi, brkr_mstr l_bkm, importers l_imp, dcltn_status dcltn_st,
                         declarations dcltn, sea_dlvy_orders sdo, sea_dlvy_items sdi"""
SPSS8801 = dict(
    name='SPSS8801', folder='SPSS8801', file='SPSS8801.xml', date='2026-12-15', size='A4 landscape',
    query='Q_1 + &whereord (CHECK_VAL, status <> 5 / empty or 5 -> two cursors, binds) + V_TIT / CF_GRP / V_DCLTN_NBR / V_CNTNR_MRK',
    title='تقرير البيانات الجمركية وحاوياتها',
    caller='page 8801 through SPSS8801.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS8801/spss8801_body.sql).',
    params=[('P_CURR_PORT_CD', 'الجمرك (لاسم الجمرك في رأس التقرير بس؛ الاستعلام مش بيفلتر بالجمرك)'),
            ('START_DT', "من تاريخ بيان 'YYYY-MM-MI' (إجباري)"),
            ('END_DT', "إلى تاريخ بيان 'YYYY-MM-MI' (إجباري)"),
            ('P_DCLTN_STA_CD', 'حالة البيان (فاضي = الكل، ويمشي فرع الحالة 5)'),
            ('P_GRP_ID', 'مجموعة المعاينة (فاضي = الكل)'),
            ('P_LIC_TYPE', 'نوع رخصة المخلص (فاضي = الكل)'),
            ('P_LIC_NBR', 'رقم الرخصة (فاضي = الكل)'),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير')],
    notes=['FROM / الربط زي الـ RDF و whereord بتاع CHECK_VAL (KEY-F5) بالحرف: حالة <> 5 = ربط داخلي، فاضي أو 5 = ربط '
           'خارجي + الحاويات اللي ما خرجتش من البوابة (DCLTN_GATE_TRANS نوع 2 / 3).',
           'ORDER BY DCLTN_DCLTN_DT DESC زي الـ RDF + DCLTN_ISN و CNTNR_MRK عشان حاويات البيان الواحد تفضل جنب بعض.',
           'V_DCLTN_NBR = عدد البيانات، V_CNTNR_MRK = عدد علامات الحاويات (مش فاضية) في آخر التقرير.',
           'CF_GRP = مجموعة المعاينة + المخلص (BRKR_MSTR بجمرك P_CURR_PORT_CD لو نوع الرخصة 1 وإلا 99).',
           'CF_CG$G_DET_G / CG$SuppressFrame مالهمش أثر. BeforeReport (ALTER SESSION) مش لازم.'],
    decls=impr.PORT_NAME_TRIGGER_DECL,
    layout=['Layout of SPSS8801.rdf (main section landscape, right to left):',
            '  margin : port name, title P_MODULE_NAME + V_TIT (period) + CF_GRP, footer رقم التقرير / تاريخه هـ / م + page',
            '  R_1 (G_DCLTN_DCLTN_NBR): ' + ', '.join(SPSS8801_HEADINGS[:5]) + '; R_CG$G_DET_G: علامة الحاوية',
            '  totals: إجمالى عدد المعاملات (V_DCLTN_NBR), إجمالى عدد الحاويات (V_CNTNR_MRK)'],
    formulas=impr.PORT_NAME_TRIGGER,
    vars=r"""        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_start_dt             DATE := TO_DATE (P_PARAMETER2, 'YYYY-MM-MI');
        v_end_dt               DATE := TO_DATE (P_PARAMETER3, 'YYYY-MM-MI');
        v_p_dcltn_sta_cd       VARCHAR2 (100) := TRIM (P_PARAMETER4);
        v_p_grp_id             VARCHAR2 (100) := TRIM (P_PARAMETER5);
        v_p_lic_type           VARCHAR2 (100) := TRIM (P_PARAMETER6);
        v_p_lic_nbr            VARCHAR2 (100) := TRIM (P_PARAMETER7);
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER8;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER9;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1 (GET_PORT_NAME)
        v_title                VARCHAR2 (500);   -- V_TIT + CF_GRP
        v_grp_name             VARCHAR2 (500);   -- CF_GRP
        v_brkr_name            VARCHAR2 (500);
        v_brkr_port_cd         VARCHAR2 (100);
        v_prev_isn             VARCHAR2 (100);
        v_marks                VARCHAR2 (32767);
        v_row                  VARCHAR2 (32767);
        v_dcltn_count          NUMBER := 0;      -- V_DCLTN_NBR
        v_cntnr_count          NUMBER := 0;      -- V_CNTNR_MRK
        -- whereord of CHECK_VAL: IF :P_DCLTN_STA_CD <> 5 (inner joins) ELSE (empty or 5: outer joins + gate);
        -- a text flag, not a BOOLEAN: BOOLEAN inside SQL = ORA-00920 on 12.1
        v_inner                VARCHAR2 (1) := CASE WHEN TRIM (P_PARAMETER4) <> '5' THEN 'Y' ELSE 'N' END;
""",
    init=r"""
        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        IF v_start_dt IS NOT NULL THEN   -- V_TITFormula
            v_title := 'خلال الفترة من تاريخ ' || TO_CHAR (v_start_dt, 'MI-MM-YYYY') || ' الى تاريخ  ' || TO_CHAR (v_end_dt, 'MI-MM-YYYY');
        END IF;
        -- CF_1Formula (CF_GRP)
        BEGIN
            IF v_p_grp_id IS NOT NULL THEN
                SELECT MAX (grp_name) INTO v_grp_name FROM dcltn_grps WHERE grp_id = v_p_grp_id;
                IF v_grp_name IS NOT NULL THEN
                    v_grp_name := 'مجموعة المعاينة : ' || v_grp_name;
                END IF;
            END IF;
            IF v_p_lic_type IS NOT NULL THEN
                v_brkr_port_cd := CASE WHEN v_p_lic_type = '1' THEN v_p_curr_port_cd ELSE '99' END;
                SELECT brkr_name INTO v_brkr_name FROM brkr_mstr
                 WHERE port_cd = v_brkr_port_cd AND lic_type = v_p_lic_type AND lic_nbr = v_p_lic_nbr;
                IF v_grp_name IS NOT NULL THEN
                    v_grp_name := v_grp_name || '  - مخلص رقم ' || v_p_lic_nbr || '  ' || v_brkr_name;
                ELSE
                    v_grp_name := ' مخلص رقم ' || v_p_lic_nbr || '  ' || v_brkr_name;
                END IF;
            END IF;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                NULL;
        END;
        IF v_grp_name IS NOT NULL THEN
            v_title := v_title || ' - ' || v_grp_name;
        END IF;
""",
    header=impr.standard_header(subtitle='v_title'),
    data=r"""
        -- Q_1 + &whereord of PU CHECK_VAL; one row per declaration, its container marks in the last cell
        dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>""" + '</th><th>'.join(SPSS8801_HEADINGS) + r"""</th></tr></thead><tbody>');
        FOR q IN (""" + SPSS8801_SELECT + r"""
                   WHERE v_inner = 'Y'
                     AND sdo.port_cd = dcltn.port_cd AND sdo.dcltn_isn = dcltn.dcltn_isn
                     AND dcltn.dcltn_type_cd = dcltn_st.dcltn_type_cd AND dcltn.dcltn_sta_cd = dcltn_st.dcltn_sta_cd
                     AND dcltn.port_cd = l_imp.port_cd AND dcltn.agent_nbr = l_imp.impr_nbr
                     AND dcltn.brkr_port_cd = l_bkm.port_cd (+) AND dcltn.lic_type = l_bkm.lic_type (+)
                     AND dcltn.lic_nbr = l_bkm.lic_nbr (+)
                     AND sdi.mfst_port_cd = vbi.port_cd AND sdi.mfst_type = vbi.mfst_type AND sdi.mfst_dt = vbi.mfst_dt
                     AND sdi.mfst_nbr = vbi.mfst_nbr AND sdi.bl_seq = vbi.bl_seq AND sdi.item_seq = vbi.item_seq
                     AND vbi.port_cd = vc.port_cd AND vbi.mfst_type = vc.mfst_type AND vbi.mfst_nbr = vc.mfst_nbr
                     AND vbi.mfst_dt = vc.mfst_dt AND vbi.cntnr_seq = vc.cntnr_seq""" + SPSS8801_FILTERS + r"""
                  UNION
                  """ + SPSS8801_SELECT + r"""
                   WHERE v_inner = 'N'
                     AND sdo.port_cd = dcltn.port_cd (+) AND sdo.dcltn_isn = dcltn.dcltn_isn (+)
                     AND dcltn.dcltn_type_cd = dcltn_st.dcltn_type_cd (+) AND dcltn.dcltn_sta_cd = dcltn_st.dcltn_sta_cd (+)
                     AND dcltn.port_cd = l_imp.port_cd (+) AND dcltn.agent_nbr = l_imp.impr_nbr (+)
                     AND dcltn.brkr_port_cd = l_bkm.port_cd (+) AND dcltn.lic_type = l_bkm.lic_type (+)
                     AND dcltn.lic_nbr = l_bkm.lic_nbr (+)
                     AND sdi.mfst_port_cd = vbi.port_cd (+) AND sdi.mfst_type = vbi.mfst_type (+) AND sdi.mfst_dt = vbi.mfst_dt (+)
                     AND sdi.mfst_nbr = vbi.mfst_nbr (+) AND sdi.bl_seq = vbi.bl_seq (+) AND sdi.item_seq = vbi.item_seq (+)
                     AND vbi.port_cd = vc.port_cd (+) AND vbi.mfst_type = vc.mfst_type (+) AND vbi.mfst_nbr = vc.mfst_nbr (+)
                     AND vbi.mfst_dt = vc.mfst_dt (+) AND vbi.cntnr_seq = vc.cntnr_seq (+)""" + SPSS8801_FILTERS + SPSS8801_GATE + r"""
                   ORDER BY 2 DESC, 3, 7)
        LOOP
            -- R_1 (G_DCLTN_DCLTN_NBR): break on the declaration
            IF v_prev_isn IS NULL OR v_prev_isn <> TO_CHAR (q.dcltn_dcltn_isn) THEN
                IF v_prev_isn IS NOT NULL THEN
                    dbms_lob.append (retVal, v_row || HTML_CELL (v_marks) || '</tr>');
                END IF;
                v_prev_isn := TO_CHAR (q.dcltn_dcltn_isn);
                v_dcltn_count := v_dcltn_count + 1;
                v_marks := NULL;
                v_row := '<tr>' || HTML_CELL (q.dcltn_dcltn_nbr) || HTML_CELL (TO_CHAR (q.dcltn_dcltn_dt, 'MI-MM-YYYY'))
                         || HTML_CELL (q.dcltn_sta_desc, 'text-align:right;')
                         || HTML_CELL (q.l_imp_arbc_impr_name, 'text-align:right;')
                         || HTML_CELL (q.l_bkm_brkr_name, 'text-align:right;');
            END IF;
            -- R_CG$G_DET_G (CNTNR_MRK)
            IF q.cntnr_mrk IS NOT NULL THEN
                v_cntnr_count := v_cntnr_count + 1;
                v_marks := v_marks || CASE WHEN v_marks IS NOT NULL THEN ' - ' END || q.cntnr_mrk;
            END IF;
        END LOOP;
        IF v_prev_isn IS NOT NULL THEN
            dbms_lob.append (retVal, v_row || HTML_CELL (v_marks) || '</tr>');
        END IF;
        dbms_lob.append (retVal, '</tbody></table>');
        -- B_1 / F_2 (V_DCLTN_NBR), B_2 / F_1 (V_CNTNR_MRK)
        dbms_lob.append (retVal, '<table class="grp" dir="rtl"><tbody><tr><td>'
                                 || LABEL_VALUE ('إجمالى عدد  المعاملات', v_dcltn_count) || '</td><td>'
                                 || LABEL_VALUE ('إجمالى عدد  الحـاويـات', v_cntnr_count) || '</td></tr></tbody></table>');
""")

# ----------------------------------------------------------------------------- SPSS8802 (report screen SPSS8802)
# Cleared declarations statistics per clearance day: matrix X_G_Cross of CG$Q_DCLTN_GATE_TRAN (rows CLRNC_DT, columns
# TYPE_NAME of CG_REF_CODES COLL_ORDR_CTGRY 1..4, cell SUM_ISN, column totals CS_SUM_ISN) + R_1 per date Q_2:
# containers Q_3 (CS_11), TEU Q_4 (CS_22), BLs Q_5 (CS_33), packages / weight CF_1 of Q_8 (CS_44 / CS_66), cars Q_7
# (CS_55), report totals CS_1..CS_6. Landscape.
SPSS8802_METRICS = ('عدد الحاويات', 'عدد الحاويات النمطية', 'عدد البوالص', 'عدد الطرود', 'عدد السيارات', 'الوزن بالطن')
SPSS8802_Q1 = r"""                    SELECT
                    CLRNC_DT,
                    TYPE_ID,
                    TYPE_NAME,
                    SUM(SUM_ISN) SUM_ISN
                    FROM
                    (
                    (
                    SELECT
                    CLRNC_DT,
                    TYPE_ID,
                    TYPE_NAME,
                    COUNT(DISTINCT SUM_ISN) SUM_ISN
                    FROM
                    (
                    (
                    SELECT
                    DGT.CLRNC_DT CLRNC_DT,
                    (CGR.RV_LOW_VALUE) TYPE_ID,
                    CGR.RV_MEANING TYPE_NAME,
                    DCLTN.DCLTN_ISN SUM_ISN
                    FROM
                    DECLARATIONS DCLTN,
                    DCLTN_GATE_TRANS DGT,
                    CG_REF_CODES CGR
                    WHERE
                    DCLTN.PORT_CD =DGT.PORT_CD AND
                    DCLTN.DCLTN_ISN=DGT.DCLTN_ISN AND
                    DGT.PORT_CD=v_p_curr_port_cd AND
                    DGT.CLRNC_DT BETWEEN v_start_dt AND v_end_last AND
                    (
                    (DCLTN.DCLTN_TYPE_CD IN (1,2) AND DCLTN.DCLTN_STA_CD=9)
                    OR
                    (DCLTN.DCLTN_TYPE_CD IN (3,4,5,6) AND DCLTN.DCLTN_STA_CD IN(4,5))
                    )
                    AND
                    CGR.RV_LOW_VALUE=DCLTN.DCLTN_TYPE_CD AND
                    CGR.RV_DOMAIN ='COLL_ORDR_CTGRY'
                    )
                    UNION
                    (
                    SELECT
                    CO.COLL_DT CLRNC_DT,
                    (CGR.RV_LOW_VALUE) TYPE_ID,
                    CGR.RV_MEANING TYPE_NAME,
                    DCLTN.DCLTN_ISN SUM_ISN
                    FROM
                    DECLARATIONS DCLTN,
                    COLL_ORDERS CO,
                    CG_REF_CODES CGR
                    WHERE
                    DCLTN.PORT_CD=v_p_curr_port_cd AND
                    (DCLTN.DCLTN_TYPE_CD IN (3,4,5,6) AND DCLTN.DCLTN_STA_CD IN(4,5))
                    AND
                    CO.COLL_DT BETWEEN v_start_dt AND v_end_last
                    AND
                    CO.PORT_CD = DCLTN.PORT_CD AND
                    CO.COLL_ORDR_NBR = DCLTN.DCLTN_NBR AND
                    CO.COLL_ORDR_DT = DCLTN.DCLTN_DT AND
                    CO.COLL_ORDR_CTGRY = DCLTN.DCLTN_TYPE_CD AND
                    CO.COLL_ORDR_STA = 2
                    AND
                    CGR.RV_LOW_VALUE=DCLTN.DCLTN_TYPE_CD
                    AND
                    CGR.RV_DOMAIN='COLL_ORDR_CTGRY'
                    )
                    )
                    GROUP BY CLRNC_DT,TYPE_ID,TYPE_NAME
                    )
                    UNION
                    (
                    SELECT
                    DGT.CLRNC_DT CLRNC_DT,
                    (CGR.RV_LOW_VALUE) TYPE_ID,
                    CGR.RV_MEANING TYPE_NAME,
                    0
                    FROM
                    (
                    SELECT DISTINCT CLRNC_DT
                    FROM DCLTN_GATE_TRANS
                    WHERE
                    PORT_CD=v_p_curr_port_cd AND
                    CLRNC_DT BETWEEN v_start_dt AND v_end_last
                    ) DGT,
                    CG_REF_CODES CGR
                    WHERE
                    CGR.RV_DOMAIN='COLL_ORDR_CTGRY'
                    )
                    )
                    WHERE TYPE_ID IN ('1','2','3','4')
                    GROUP BY TYPE_ID,CLRNC_DT,TYPE_NAME"""
SPSS8802_Q3 = r"""                    SELECT
                    CLRNC_DT2 CLRNC_DT11,
                    COUNT( * ) SUM_ISN11
                    FROM
                    (
                    SELECT distinct
                    MIN (DGT.CLRNC_DT) CLRNC_DT2,
                    L_VBI.CNTNR_SEQ CNTNR,
                    L_VBI.PORT_CD, L_VBI.MFST_TYPE, L_VBI.MFST_NBR, L_VBI.MFST_DT, L_VBI.BL_SEQ, L_VBI.ITEM_SEQ
                    FROM
                    SEA_DLVY_ORDERS SDO,
                    VSSL_BL_ITEMS L_VBI,
                    SEA_DLVY_ITEMS SDI,
                    DECLARATIONS DCLTN,
                    DCLTN_GATE_TRANS DGT
                    WHERE
                    DGT.PORT_CD=v_p_curr_port_cd AND
                    DCLTN.PORT_CD =DGT.PORT_CD AND
                    DCLTN.DCLTN_ISN=DGT.DCLTN_ISN AND
                    SDO.PORT_CD = DCLTN.PORT_CD AND
                    SDO.DCLTN_ISN = DCLTN.DCLTN_ISN AND
                    SDI.PORT_CD = SDO.PORT_CD AND
                    SDI.SHPG_AGNT_NBR = SDO.SHPG_AGNT_NBR AND
                    SDI.DO_NBR = SDO.DO_NBR AND
                    SDI.DO_ISS_DT = SDO.DO_ISS_DT AND
                    L_VBI.PORT_CD = SDI.MFST_PORT_CD AND
                    L_VBI.MFST_TYPE = SDI.MFST_TYPE AND
                    L_VBI.MFST_DT = SDI.MFST_DT AND
                    L_VBI.MFST_NBR = SDI.MFST_NBR AND
                    L_VBI.BL_SEQ = SDI.BL_SEQ AND
                    L_VBI.ITEM_SEQ = SDI.ITEM_SEQ AND
                    L_VBI.CNTNR_SEQ IS NOT NULL AND
                    EXISTS
                    (
                    SELECT 1 FROM DCLTN_GATE_TRANS DGT1 WHERE
                    DGT1.CLRNC_DT =d.CLRNC_DT AND
                    (
                    (DGT1.DGT_TYPE =1 AND
                    DGT1.PORT_CD = dcltn.PORT_CD AND
                    DGT1.DCLTN_ISN =dcltn.DCLTN_ISN
                    )
                    OR
                    (
                    DGT1.PORT_CD = SDO.PORT_CD AND
                    DGT1.DCLTN_ISN =SDO.DCLTN_ISN AND
                    DGT1.SEA_SHPG_AGNT_NBR =SDO.SHPG_AGNT_NBR AND
                    DGT1.SEA_DLVY_NBR = SDO.DO_NBR AND
                    DGT1.SEA_DLVY_DT = SDO.DO_ISS_DT AND
                    DGT1.DGT_TYPE = 2
                    )
                    OR
                    (
                    DGT1.PORT_CD = SDO.PORT_CD AND
                    DGT1.DCLTN_ISN = SDO.DCLTN_ISN AND
                    DGT1.SEA_SHPG_AGNT_NBR= SDO.SHPG_AGNT_NBR AND
                    DGT1.SEA_DLVY_NBR = SDO.DO_NBR AND
                    DGT1.SEA_DLVY_DT = SDO.DO_ISS_DT AND
                    DGT1.DGT_TYPE = 3 AND
                    DGT1.SEA_ITEM_SEQ = SDI.PRCSD_ITEM_SEQ
                    )
                    )
                    )
                    GROUP BY L_VBI.CNTNR_SEQ ,
                    L_VBI.PORT_CD,
                    L_VBI.MFST_TYPE,
                    L_VBI.MFST_NBR,
                    L_VBI.MFST_DT,
                    L_VBI.BL_SEQ,
                    L_VBI.ITEM_SEQ
                    )
                    GROUP BY CLRNC_DT2"""
SPSS8802_Q4 = r"""                    SELECT
                    CLRNC_DT2 CLRNC_DT22,
                    SUM (DECODED) SUM_ISN22
                    FROM
                    (
                    SELECT distinct
                    MIN(DGT.CLRNC_DT) CLRNC_DT2,
                    L_VBI.CNTNR_SEQ CNTNR,
                    L_VBI.PORT_CD,
                    L_VBI.MFST_TYPE,
                    L_VBI.MFST_NBR,
                    L_VBI.MFST_DT,
                    L_VBI.BL_SEQ,
                    L_VBI.ITEM_SEQ,
                    DECODE(CT.TYPE_SIZE,20,1,2) DECODED
                    FROM
                    SEA_DLVY_ORDERS SDO,
                    VSSL_BL_ITEMS L_VBI,
                    VSSL_CNTNRS VC,
                    CNTNR_TYPES CT,
                    SEA_DLVY_ITEMS SDI,
                    DECLARATIONS DCLTN,
                    DCLTN_GATE_TRANS DGT
                    WHERE
                    DGT.PORT_CD=v_p_curr_port_cd AND
                    DCLTN.PORT_CD =DGT.PORT_CD AND
                    DCLTN.DCLTN_ISN=DGT.DCLTN_ISN AND
                    SDO.PORT_CD = DCLTN.PORT_CD AND
                    SDO.DCLTN_ISN = DCLTN.DCLTN_ISN AND
                    SDI.PORT_CD = SDO.PORT_CD AND
                    SDI.SHPG_AGNT_NBR = SDO.SHPG_AGNT_NBR AND
                    SDI.DO_NBR = SDO.DO_NBR AND
                    SDI.DO_ISS_DT = SDO.DO_ISS_DT AND
                    L_VBI.PORT_CD = SDI.MFST_PORT_CD AND
                    L_VBI.MFST_TYPE = SDI.MFST_TYPE AND
                    L_VBI.MFST_NBR = SDI.MFST_NBR AND
                    L_VBI.MFST_DT = SDI.MFST_DT AND
                    L_VBI.BL_SEQ = SDI.BL_SEQ AND
                    L_VBI.ITEM_SEQ = SDI.ITEM_SEQ AND
                    L_VBI.CNTNR_SEQ IS NOT NULL AND
                    VC.PORT_CD = L_VBI.PORT_CD AND
                    VC.MFST_TYPE = L_VBI.MFST_TYPE AND
                    VC.MFST_NBR = L_VBI.MFST_NBR AND
                    VC.MFST_DT = L_VBI.MFST_DT AND
                    VC.CNTNR_SEQ = L_VBI.CNTNR_SEQ AND
                    CT.CNTNR_TYPE_CD = VC.CNTNR_TYPE_CD AND
                    EXISTS
                    (
                    SELECT 1 FROM DCLTN_GATE_TRANS DGT1 WHERE
                    DGT1.CLRNC_DT =d.CLRNC_DT AND
                    (
                    (
                    DGT1.PORT_CD = dcltn.PORT_CD AND
                    DGT1.DCLTN_ISN =dcltn.DCLTN_ISN AND
                    DGT1.DGT_TYPE =1
                    )
                    OR
                    (
                    DGT1.PORT_CD = SDO.PORT_CD AND
                    DGT1.DCLTN_ISN =SDO.DCLTN_ISN AND
                    DGT1.SEA_SHPG_AGNT_NBR =SDO.SHPG_AGNT_NBR AND
                    DGT1.SEA_DLVY_NBR = SDO.DO_NBR AND
                    DGT1.SEA_DLVY_DT = SDO.DO_ISS_DT AND
                    DGT1.DGT_TYPE = 2
                    )
                    OR
                    (
                    DGT1.PORT_CD = SDO.PORT_CD AND
                    DGT1.DCLTN_ISN = SDO.DCLTN_ISN AND
                    DGT1.SEA_SHPG_AGNT_NBR = SDO.SHPG_AGNT_NBR AND
                    DGT1.SEA_DLVY_NBR = SDO.DO_NBR AND
                    DGT1.SEA_DLVY_DT = SDO.DO_ISS_DT AND
                    DGT1.DGT_TYPE =3 AND
                    DGT1.SEA_ITEM_SEQ = SDI.PRCSD_ITEM_SEQ
                    )
                    )
                    )
                    GROUP BY L_VBI.CNTNR_SEQ ,
                    L_VBI.PORT_CD,
                    L_VBI.MFST_TYPE,
                    L_VBI.MFST_NBR,
                    L_VBI.MFST_DT,
                    L_VBI.BL_SEQ,
                    L_VBI.ITEM_SEQ,
                    DECODE(CT.TYPE_SIZE,20,1,2)
                    )
                    GROUP BY CLRNC_DT2"""
SPSS8802_Q5 = r"""                    SELECT
                    CLRNC_DT2 CLRNC_DT33,
                    COUNT( * ) SUM_ISN33
                    FROM
                    (
                    SELECT distinct
                    MIN(DGT.CLRNC_DT) CLRNC_DT2,
                    SDI.MFST_PORT_CD,SDI.MFST_TYPE , SDI.MFST_DT , SDI.MFST_NBR , SDI.BL_SEQ
                    FROM
                    SEA_DLVY_ORDERS SDO,
                    SEA_DLVY_ITEMS SDI,
                    DECLARATIONS DCLTN,
                    DCLTN_GATE_TRANS DGT
                    WHERE
                    DGT.PORT_CD=v_p_curr_port_cd AND
                    DCLTN.PORT_CD =DGT.PORT_CD AND
                    DCLTN.DCLTN_ISN=DGT.DCLTN_ISN AND
                    SDO.PORT_CD = DCLTN.PORT_CD AND
                    SDO.DCLTN_ISN = DCLTN.DCLTN_ISN AND
                    SDI.PORT_CD = SDO.PORT_CD AND
                    SDI.SHPG_AGNT_NBR = SDO.SHPG_AGNT_NBR AND
                    SDI.DO_NBR = SDO.DO_NBR AND
                    SDI.DO_ISS_DT = SDO.DO_ISS_DT AND
                    EXISTS
                    (
                    SELECT 1 FROM DCLTN_GATE_TRANS DGT1 WHERE
                    DGT1.CLRNC_DT =d.CLRNC_DT AND
                    (
                    (
                    DGT1.PORT_CD = dcltn.PORT_CD AND
                    DGT1.DCLTN_ISN =dcltn.DCLTN_ISN and
                    DGT1.DGT_TYPE =1
                    )
                    OR
                    (
                    DGT1.PORT_CD = SDO.PORT_CD AND
                    DGT1.DCLTN_ISN =SDO.DCLTN_ISN AND
                    DGT1.SEA_SHPG_AGNT_NBR =SDO.SHPG_AGNT_NBR AND
                    DGT1.SEA_DLVY_NBR = SDO.DO_NBR AND
                    DGT1.SEA_DLVY_DT = SDO.DO_ISS_DT AND
                    DGT1.DGT_TYPE = 2
                    )
                    OR
                    (
                    DGT1.PORT_CD = SDO.PORT_CD AND
                    DGT1.DCLTN_ISN = SDO.DCLTN_ISN AND
                    DGT1.SEA_SHPG_AGNT_NBR = SDO.SHPG_AGNT_NBR AND
                    DGT1.SEA_DLVY_NBR = SDO.DO_NBR AND
                    DGT1.SEA_DLVY_DT = SDO.DO_ISS_DT AND
                    DGT1.DGT_TYPE = 3 AND
                    DGT1.SEA_ITEM_SEQ = SDI.PRCSD_ITEM_SEQ
                    )
                    )
                    )
                    GROUP BY SDI.MFST_PORT_CD,SDI.MFST_TYPE , SDI.MFST_DT , SDI.MFST_NBR , SDI.BL_SEQ
                    )
                    GROUP BY CLRNC_DT2"""
SPSS8802_Q7 = r"""                    SELECT
                    CLRNC_DT2 CLRNC_DT55,
                    SUM(CAR_QTY) SUM_ISN55
                    FROM
                    (
                    SELECT
                    MIN(DGT.CLRNC_DT) CLRNC_DT2,
                    L_VBI.ACTL_QTY CAR_QTY,
                    L_VBI.PORT_CD, L_VBI.MFST_TYPE, L_VBI.MFST_NBR, L_VBI.MFST_DT, L_VBI.BL_SEQ, L_VBI.ITEM_SEQ
                    FROM
                    SEA_DLVY_ORDERS SDO,
                    VSSL_BL_ITEMS L_VBI,
                    SEA_DLVY_ITEMS SDI,
                    DECLARATIONS DCLTN,
                    DCLTN_GATE_TRANS DGT,
                    SEA_GOODS_TYPES SGT
                    WHERE
                    DGT.PORT_CD=v_p_curr_port_cd AND
                    DCLTN.PORT_CD =DGT.PORT_CD AND
                    DCLTN.DCLTN_ISN=DGT.DCLTN_ISN AND
                    SDO.PORT_CD = DCLTN.PORT_CD AND
                    SDO.DCLTN_ISN = DCLTN.DCLTN_ISN AND
                    SDI.PORT_CD = SDO.PORT_CD AND
                    SDI.SHPG_AGNT_NBR = SDO.SHPG_AGNT_NBR AND
                    SDI.DO_NBR = SDO.DO_NBR AND
                    SDI.DO_ISS_DT = SDO.DO_ISS_DT AND
                    ( SGT.MARK_REQ=1 AND
                    L_VBI.GDS_TYPE_CD =SGT.GDS_TYPE_CD
                    )AND
                    L_VBI.PORT_CD = SDI.MFST_PORT_CD AND
                    L_VBI.MFST_TYPE = SDI.MFST_TYPE AND
                    L_VBI.MFST_NBR = SDI.MFST_NBR AND
                    L_VBI.MFST_DT = SDI.MFST_DT AND
                    L_VBI.BL_SEQ = SDI.BL_SEQ AND
                    L_VBI.ITEM_SEQ = SDI.ITEM_SEQ AND
                    EXISTS
                    (
                    SELECT 1 FROM DCLTN_GATE_TRANS DGT1 WHERE
                    DGT1.CLRNC_DT =d.CLRNC_DT AND
                    (
                    (DGT1.DGT_TYPE =1 AND
                    DGT1.PORT_CD = dcltn.PORT_CD AND
                    DGT1.DCLTN_ISN =dcltn.DCLTN_ISN
                    )
                    OR
                    (
                    DGT1.PORT_CD = SDO.PORT_CD AND
                    DGT1.DCLTN_ISN =SDO.DCLTN_ISN AND
                    DGT1.SEA_SHPG_AGNT_NBR =SDO.SHPG_AGNT_NBR AND
                    DGT1.SEA_DLVY_NBR = SDO.DO_NBR AND
                    DGT1.SEA_DLVY_DT = SDO.DO_ISS_DT AND
                    DGT1.DGT_TYPE = 2
                    )
                    OR
                    (
                    DGT1.PORT_CD = SDO.PORT_CD AND
                    DGT1.DCLTN_ISN = SDO.DCLTN_ISN AND
                    DGT1.SEA_SHPG_AGNT_NBR = SDO.SHPG_AGNT_NBR AND
                    DGT1.SEA_DLVY_NBR = SDO.DO_NBR AND
                    DGT1.SEA_DLVY_DT = SDO.DO_ISS_DT AND
                    DGT1.DGT_TYPE =3 AND
                    DGT1.SEA_ITEM_SEQ = SDI.PRCSD_ITEM_SEQ
                    )
                    )
                    )
                    GROUP BY L_VBI.PORT_CD, L_VBI.MFST_TYPE, L_VBI.MFST_NBR, L_VBI.MFST_DT, L_VBI.BL_SEQ, L_VBI.ITEM_SEQ,L_VBI.ACTL_QTY
                    )
                    GROUP BY CLRNC_DT2"""
SPSS8802 = dict(
    name='SPSS8802', folder='SPSS8802', file='SPSS8802.xml', date='2026-12-15',
    query='CG$Q_DCLTN_GATE_TRAN (matrix) + Q_2 / Q_3 / Q_4 / Q_5 / Q_7 / Q_8 + CF_1 + CS_* + CF_date + PORT_NAME',
    title='إحصائية بالمعاملات المفسوحة',
    caller='page 8802 through SPSS8802.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS8802/spss8802_body.sql).',
    params=[('P_CURR_PORT_CD', 'الجمرك (:PORT في الفورم)'),
            ('START_DT', "من تاريخ فسح 'YYYY-MM-MI' (إجباري)"),
            ('END_DT', "إلى تاريخ فسح 'YYYY-MM-MI' (إجباري)"),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير')],
    notes=['الكويريز CG$Q_DCLTN_GATE_TRAN / Q_3 / Q_4 / Q_5 / Q_7 والـ CF_1 زي الـ RDF بالحرف (من غير التعليقات).',
           'صفوف المصفوفة = تواريخ CG$Q_DCLTN_GATE_TRAN (فيها كل تواريخ Q_2 من الفرع الثالث)، الأعمدة = أنواع '
           'COLL_ORDR_CTGRY 1..4 مرتبة بالكود (spec D4).',
           'الفترة: BETWEEN START_DT AND END_DT في الـ RDF؛ هنا لآخر ثانية في يوم النهاية عشان اليوم يدخل كامل (spec D5).',
           'CF_1: SUM_ISN44 / SUM_ISN66 بنفس الحساب (أي جزء NULL يخلي الخلية فاضية زي الـ RDF - spec D6). '
           'P_DCLTN_TYPE مش مستخدم في الـ RDF.'],
    decls=impr.PORT_NAME_TRIGGER_DECL,
    layout=['Layout of SPSS8802.rdf (main section landscape, right to left):',
            '  margin : port name (V_PORT_NAME_SEC1), title MODULE_NAME + CF_date, footer رقم التقرير / التاريخ هـ / م + page',
            '  X_G_Cross: التاريخ | الوصف (TYPE_NAME across) SUM_ISN, المجموع CS_SUM_ISN',
            '  R_1 (per date): ' + ', '.join(SPSS8802_METRICS) + '; المجموع CS_1..CS_6'],
    formulas=impr.PORT_NAME_TRIGGER,
    vars=r"""        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_start_dt             DATE := TO_DATE (P_PARAMETER2, 'YYYY-MM-MI');
        v_end_dt               DATE := TO_DATE (P_PARAMETER3, 'YYYY-MM-MI');
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER4;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER5;
        v_end_last             DATE := TO_DATE (P_PARAMETER3, 'YYYY-MM-MI') + 1 - 1 / 86400;   -- spec D5
        v_port_name            VARCHAR2 (100);   -- PORT_NAME / V_PORT_NAME_SEC1
        v_title                VARCHAR2 (250);   -- CF_date
        TYPE t_text   IS TABLE OF VARCHAR2 (240) INDEX BY PLS_INTEGER;
        TYPE t_number IS TABLE OF NUMBER INDEX BY VARCHAR2 (10);
        v_type_ids             t_text;           -- G_TYPE_NAME (columns)
        v_type_names           t_text;
        v_cell                 t_number;         -- SUM_ISN of one date
        v_type_total           t_number;         -- CS_SUM_ISN
        v_cntnrs               NUMBER;           -- CS_11
        v_teu                  NUMBER;           -- CS_22
        v_bls                  NUMBER;           -- CS_33
        v_packages             NUMBER;           -- CS_44 (SUM_ISN44 of CF_1)
        v_cars                 NUMBER;           -- CS_55
        v_weight               NUMBER;           -- CS_66 (SUM_ISN66 of CF_1)
        v_wt1 NUMBER; v_wt2 NUMBER; v_wt3 NUMBER; v_wt4 NUMBER;
        v_qty1 NUMBER; v_qty2 NUMBER; v_qty3 NUMBER; v_qty4 NUMBER;
        v_tot_cntnrs           NUMBER := 0;      -- CS_1
        v_tot_teu              NUMBER := 0;      -- CS_2
        v_tot_bls              NUMBER := 0;      -- CS_3
        v_tot_packages         NUMBER := 0;      -- CS_4
        v_tot_cars             NUMBER := 0;      -- CS_5
        v_tot_weight           NUMBER := 0;      -- CS_6
""",
    init=r"""
        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        IF v_start_dt <> v_end_dt THEN   -- CF_dateFormula
            v_title := ' خلال الفترة من : ' || TO_CHAR (v_start_dt, 'MI-MM-RRRR') || ' إلى: ' || TO_CHAR (v_end_dt, 'MI-MM-RRRR');
        ELSE
            v_title := ' بتاريخ ' || TO_CHAR (v_start_dt, 'MI-MM-RRRR');
        END IF;
        -- G_TYPE_NAME: the matrix columns (WHERE TYPE_ID IN ('1','2','3','4') of the RDF; order by code - spec D4)
        SELECT RV_LOW_VALUE, RV_MEANING BULK COLLECT INTO v_type_ids, v_type_names
          FROM CG_REF_CODES
         WHERE RV_DOMAIN = 'COLL_ORDR_CTGRY' AND RV_LOW_VALUE IN ('1', '2', '3', '4')
         ORDER BY RV_LOW_VALUE;
        FOR i IN 1 .. v_type_ids.COUNT LOOP
            v_type_total (v_type_ids (i)) := 0;   -- CS_SUM_ISN
        END LOOP;
""",
    header=impr.standard_header(subtitle='v_title'),
    data=r"""
        dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>التاريخ</th>');
        FOR i IN 1 .. v_type_ids.COUNT LOOP
            dbms_lob.append (retVal, '<th>' || APEX_ESCAPE.HTML (v_type_names (i)) || '</th>');
        END LOOP;
        dbms_lob.append (retVal, '<th>""" + '</th><th>'.join(SPSS8802_METRICS) + r"""</th></tr></thead><tbody>');
        -- G_CLRNC_DT: the matrix rows = dates of CG$Q_DCLTN_GATE_TRAN
        FOR d IN (SELECT DISTINCT CLRNC_DT FROM (
""" + SPSS8802_Q1 + r"""
                  ) ORDER BY CLRNC_DT)
        LOOP
            v_cell.DELETE;
            -- CG$Q_DCLTN_GATE_TRAN, cells of the date (SUM_ISN)
            FOR c IN (SELECT TYPE_ID, SUM_ISN FROM (
""" + SPSS8802_Q1 + r"""
                      ) WHERE CLRNC_DT = d.CLRNC_DT)
            LOOP
                v_cell (c.TYPE_ID) := c.SUM_ISN;
            END LOOP;
            -- Q_3 (CS_11)
            SELECT SUM (SUM_ISN11) INTO v_cntnrs FROM (
""" + SPSS8802_Q3 + r"""
                   );
            -- Q_4 (CS_22)
            SELECT SUM (SUM_ISN22) INTO v_teu FROM (
""" + SPSS8802_Q4 + r"""
                   );
            -- Q_5 (CS_33)
            SELECT SUM (SUM_ISN33) INTO v_bls FROM (
""" + SPSS8802_Q5 + r"""
                   );
            -- Q_7 (CS_55)
            SELECT SUM (SUM_ISN55) INTO v_cars FROM (
""" + SPSS8802_Q7 + r"""
                   );
            -- Q_8 + CF_1Formula (SUM_ISN44 / SUM_ISN66), the same four sums
            SELECT SUM (DLVRD_WT), SUM (DLVRD_QTY) INTO v_wt1, v_qty1
              FROM SEA_DLVY_ITEMS SDI, SEA_DLVY_ORDERS SDO, DECLARATIONS DCLTN, DCLTN_GATE_TRANS DGT
             WHERE DGT.PORT_CD = v_p_curr_port_cd AND DGT.DGT_TYPE = 1
               AND DCLTN.DCLTN_TYPE_CD IN (1, 2) AND DCLTN.DCLTN_STA_CD = 9
               AND DCLTN.PORT_CD = DGT.PORT_CD AND DCLTN.DCLTN_ISN = DGT.DCLTN_ISN
               AND DGT.CLRNC_DT = d.CLRNC_DT
               AND SDI.PORT_CD = SDO.PORT_CD AND SDI.SHPG_AGNT_NBR = SDO.SHPG_AGNT_NBR
               AND SDI.DO_NBR = SDO.DO_NBR AND SDI.DO_ISS_DT = SDO.DO_ISS_DT
               AND SDO.PORT_CD = DCLTN.PORT_CD AND SDO.DCLTN_ISN = DCLTN.DCLTN_ISN
               AND (SDO.PORT_CD, SDO.SHPG_AGNT_NBR, SDO.DO_NBR, SDO.DO_ISS_DT) NOT IN
                   (SELECT T.PORT_CD, T.SEA_SHPG_AGNT_NBR, T.SEA_DLVY_NBR, T.SEA_DLVY_DT
                      FROM DCLTN_GATE_TRANS T
                     WHERE T.DGT_TYPE = 2 AND T.PORT_CD = DCLTN.PORT_CD AND T.DCLTN_ISN = DCLTN.DCLTN_ISN);
            SELECT SUM (T3.CLRD_WT), SUM (T3.CLRD_QTY) INTO v_wt2, v_qty2
              FROM DCLTN_GATE_TRANS T3
             WHERE T3.DGT_TYPE IN (3, 5, 6)
               AND (T3.PORT_CD, T3.DCLTN_ISN) IN
                   (SELECT T2.PORT_CD, T2.DCLTN_ISN
                      FROM DCLTN_GATE_TRANS T2, DECLARATIONS D2
                     WHERE T2.PORT_CD = v_p_curr_port_cd AND T2.DGT_TYPE = 1
                       AND D2.DCLTN_TYPE_CD IN (1, 2) AND D2.DCLTN_STA_CD = 9
                       AND D2.PORT_CD = T2.PORT_CD AND D2.DCLTN_ISN = T2.DCLTN_ISN
                       AND T2.CLRNC_DT = d.CLRNC_DT);
            SELECT SUM (DECODE (DGT.DGT_TYPE, 2, DLVRD_WT, 0) - NVL (DGT.CLRD_WT, 0)),
                   SUM (DECODE (DGT.DGT_TYPE, 2, DLVRD_QTY, 0) - NVL (DGT.CLRD_QTY, 0))
              INTO v_wt3, v_qty3
              FROM SEA_DLVY_ITEMS SDI, DECLARATIONS DCLTN, DCLTN_GATE_TRANS DGT
             WHERE DGT.PORT_CD = v_p_curr_port_cd AND DGT.DGT_TYPE IN (2, 3, 5, 6)
               AND DCLTN.DCLTN_TYPE_CD IN (1, 2) AND DCLTN.DCLTN_STA_CD = 9
               AND DCLTN.PORT_CD = DGT.PORT_CD AND DCLTN.DCLTN_ISN = DGT.DCLTN_ISN
               AND SDI.PORT_CD = DGT.PORT_CD AND SDI.SHPG_AGNT_NBR = DGT.SEA_SHPG_AGNT_NBR
               AND SDI.DO_NBR = DGT.SEA_DLVY_NBR AND SDI.DO_ISS_DT = DGT.SEA_DLVY_DT
               AND (SDI.PRCSD_ITEM_SEQ = DGT.SEA_ITEM_SEQ OR DGT.SEA_ITEM_SEQ IS NULL)
               AND (DGT.PORT_CD, DGT.SEA_SHPG_AGNT_NBR, DGT.SEA_DLVY_NBR, DGT.SEA_DLVY_DT) IN
                   (SELECT T.PORT_CD, T.SEA_SHPG_AGNT_NBR, T.SEA_DLVY_NBR, T.SEA_DLVY_DT
                      FROM DCLTN_GATE_TRANS T, DECLARATIONS D
                     WHERE T.PORT_CD = v_p_curr_port_cd AND T.DGT_TYPE = 2
                       AND D.DCLTN_TYPE_CD IN (1, 2) AND D.DCLTN_STA_CD = 9
                       AND D.PORT_CD = T.PORT_CD AND D.DCLTN_ISN = T.DCLTN_ISN
                       AND T.CLRNC_DT = d.CLRNC_DT);
            SELECT SUM (DGT.CLRD_WT), SUM (DGT.CLRD_QTY) INTO v_wt4, v_qty4
              FROM DECLARATIONS DCLTN, DCLTN_GATE_TRANS DGT
             WHERE DGT.PORT_CD = v_p_curr_port_cd AND DGT.DGT_TYPE IN (3, 5, 6)
               AND DCLTN.DCLTN_TYPE_CD IN (1, 2) AND DCLTN.DCLTN_STA_CD = 9
               AND DCLTN.PORT_CD = DGT.PORT_CD AND DCLTN.DCLTN_ISN = DGT.DCLTN_ISN
               AND DGT.CLRNC_DT = d.CLRNC_DT;
            v_weight   := ROUND ((v_wt1 - v_wt2 + v_wt3 + v_wt4) / 1000, 3);   -- SUM_ISN66 (spec D6)
            v_packages := v_qty1 - v_qty2 + v_qty3 + v_qty4;                  -- SUM_ISN44
            -- CS_11..CS_66 valueIfNull 0
            v_cntnrs := NVL (v_cntnrs, 0); v_teu := NVL (v_teu, 0); v_bls := NVL (v_bls, 0); v_cars := NVL (v_cars, 0);
            v_packages := NVL (v_packages, 0); v_weight := NVL (v_weight, 0);
            v_tot_cntnrs := v_tot_cntnrs + v_cntnrs; v_tot_teu := v_tot_teu + v_teu; v_tot_bls := v_tot_bls + v_bls;
            v_tot_packages := v_tot_packages + v_packages; v_tot_cars := v_tot_cars + v_cars;
            v_tot_weight := v_tot_weight + v_weight;
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (TO_CHAR (d.CLRNC_DT, 'MI-MM-YYYY')));
            FOR i IN 1 .. v_type_ids.COUNT LOOP
                IF v_cell.EXISTS (v_type_ids (i)) THEN
                    v_type_total (v_type_ids (i)) := v_type_total (v_type_ids (i)) + NVL (v_cell (v_type_ids (i)), 0);
                    dbms_lob.append (retVal, HTML_CELL (v_cell (v_type_ids (i))));
                ELSE
                    dbms_lob.append (retVal, HTML_CELL (NULL));
                END IF;
            END LOOP;
            dbms_lob.append (retVal, HTML_CELL (v_cntnrs) || HTML_CELL (v_teu) || HTML_CELL (v_bls)
                                     || HTML_CELL (v_packages) || HTML_CELL (v_cars) || HTML_CELL (v_weight) || '</tr>');
        END LOOP;
        -- المجموع: CS_SUM_ISN per type + CS_1..CS_6
        dbms_lob.append (retVal, '<tr style="font-weight:bold;"><td>الـمـجـمـــــوع</td>');
        FOR i IN 1 .. v_type_ids.COUNT LOOP
            dbms_lob.append (retVal, HTML_CELL (v_type_total (v_type_ids (i))));
        END LOOP;
        dbms_lob.append (retVal, HTML_CELL (v_tot_cntnrs) || HTML_CELL (v_tot_teu) || HTML_CELL (v_tot_bls)
                                 || HTML_CELL (v_tot_packages) || HTML_CELL (v_tot_cars) || HTML_CELL (v_tot_weight)
                                 || '</tr></tbody></table>');
""")

# ----------------------------------------------------------------------------- SPSS8803 (report screen SPSS8803)
# Manifest statistics per arrival day VSSL_MFSTS.ARRVL_DT of one manifest type (P_MFST_TYPE): group G_CLRNC_DT5 of
# Q_CLRNCE_DT + linked Q_CNTNRS (containers CS_CNTNR_CNT), Q_TYPICAL_CNTNRS (TEU CS_TYPICAL_CNTNR), Q_2 (reefers
# CS_REFREGIRATOR), Q_IMP_CARS (cars CS_CARS), CF_WT (general cargo weight), Q_1 (BLs CS_BLS), CF_TOT_WT (total weight);
# report totals CS_1..CS_7. Columns in RDF x order (left to right).
SPSS8803_PORT = 'DECODE (v_p_curr_port_cd, 34, 30, v_p_curr_port_cd)'
SPSS8803 = dict(
    name='SPSS8803', folder='SPSS8803', file='SPSS8803.xml', date='2026-12-15',
    query='Q_CLRNCE_DT + Q_CNTNRS / Q_TYPICAL_CNTNRS / Q_2 / Q_IMP_CARS / Q_1 + CF_WT / CF_TOT_WT + CS_* + CF_date + PORT_NAME',
    title='إحصائية بالمعاملات المفسوحة',
    caller='page 8803 through SPSS8803.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS8803/spss8803_body.sql).',
    params=[('P_CURR_PORT_CD', 'الجمرك (:PORT في الفورم)'),
            ('START_DT', "من تاريخ وصول 'YYYY-MM-MI' (إجباري)"),
            ('END_DT', "إلى تاريخ وصول 'YYYY-MM-MI' (إجباري)"),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير'),
            ('P_MFST_TYPE', 'نوع المانفيست 1..5')],
    notes=['الكويريز Q_CLRNCE_DT / Q_CNTNRS / Q_TYPICAL_CNTNRS / Q_2 / Q_IMP_CARS / Q_1 والـ CF_WT / CF_TOT_WT زي الـ RDF '
           '(الجمرك DECODE 34 -> 30 زي ما هو).',
           'CF_WT و CF_TOT_WT في الـ RDF ثابتين على MFST_TYPE = 1 مش P_MFST_TYPE (spec D3) - متنقلين زي ما هم.',
           'الفترة: BETWEEN START_DT AND END_DT في الـ RDF؛ هنا لآخر ثانية في يوم النهاية (spec D4).'],
    decls=impr.PORT_NAME_TRIGGER_DECL,
    layout=['Layout of SPSS8803.rdf (main section, right to left):',
            '  margin : port name (V_PORT_NAME_SEC1), title MODULE_NAME + CF_date, footer رقم التقرير / التاريخ هـ / م + page',
            '  G_CLRNC_DT5: التاريخ | عدد الحاويات | عدد الحاويات النمطية | عدد الثلاجات | عدد السيارات | '
            'وزن البضائع العامة بالطن | عدد البوالص | الوزن الإجمالي بالطن; الـمـجـمـــــوع CS_1..CS_7'],
    formulas=impr.PORT_NAME_TRIGGER,
    vars=r"""        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_start_dt             DATE := TO_DATE (P_PARAMETER2, 'YYYY-MM-MI');
        v_end_dt               DATE := TO_DATE (P_PARAMETER3, 'YYYY-MM-MI');
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER4;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER5;
        v_p_mfst_type          VARCHAR2 (100) := TRIM (P_PARAMETER6);
        v_end_last             DATE := TO_DATE (P_PARAMETER3, 'YYYY-MM-MI') + 1 - 1 / 86400;   -- spec D4
        v_port_name            VARCHAR2 (100);   -- PORT_NAME / V_PORT_NAME_SEC1
        v_title                VARCHAR2 (250);   -- CF_date
        v_cntnrs               NUMBER;           -- CS_CNTNR_CNT (Q_CNTNRS)
        v_teu                  NUMBER;           -- CS_TYPICAL_CNTNR (Q_TYPICAL_CNTNRS)
        v_reefers              NUMBER;           -- CS_REFREGIRATOR (Q_2)
        v_cars                 NUMBER;           -- CS_CARS (Q_IMP_CARS)
        v_gc_weight            NUMBER;           -- CF_WT
        v_bls                  NUMBER;           -- CS_BLS (Q_1)
        v_tot_weight           NUMBER;           -- CF_TOT_WT
        v_sum_cntnrs           NUMBER := 0;      -- CS_1
        v_sum_teu              NUMBER := 0;      -- CS_2
        v_sum_reefers          NUMBER := 0;      -- CS_7
        v_sum_cars             NUMBER := 0;      -- CS_3
        v_sum_gc_weight        NUMBER := 0;      -- CS_4
        v_sum_bls              NUMBER := 0;      -- CS_5
        v_sum_tot_weight       NUMBER := 0;      -- CS_6
""",
    init=r"""
        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        IF v_start_dt <> v_end_dt THEN   -- CF_dateFormula
            v_title := ' خلال الفترة من : ' || TO_CHAR (v_start_dt, 'MI-MM-RRRR') || ' إلى: ' || TO_CHAR (v_end_dt, 'MI-MM-RRRR');
        ELSE
            v_title := ' بتاريخ ' || TO_CHAR (v_start_dt, 'MI-MM-RRRR');
        END IF;
""",
    header=impr.standard_header(subtitle='v_title'),
    data=r"""
        dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>التاريخ</th><th>عدد الحاويات</th>'
                                 || '<th>عدد الحاويات النمطية</th><th>عدد الثلاجات</th><th>عدد السيارات</th>'
                                 || '<th>وزن البضائع العامة بالطن</th><th>عدد البوالص</th><th>الوزن الإجمالي بالطن</th>'
                                 || '</tr></thead><tbody>');
        -- G_CLRNC_DT5 = Q_CLRNCE_DT
        FOR d IN (SELECT DISTINCT VM.ARRVL_DT ARRVL_DT0
                    FROM VSSL_MFSTS VM
                   WHERE VM.PORT_CD = """ + SPSS8803_PORT + r"""
                     AND VM.MFST_TYPE = v_p_mfst_type
                     AND VM.ARRVL_DT BETWEEN v_start_dt AND v_end_last
                   ORDER BY VM.ARRVL_DT)
        LOOP
            -- Q_CNTNRS (CNTNR_COUNT1)
            SELECT COUNT (*) INTO v_cntnrs FROM (
                SELECT DISTINCT VC.PORT_CD, VC.MFST_TYPE, VC.MFST_NBR, VC.MFST_DT, VC.CNTNR_SEQ
                  FROM VSSL_BL_ITEMS L_VBI, VSSL_CNTNRS VC, VSSL_MFSTS VM
                 WHERE L_VBI.CNTNR_SEQ IS NOT NULL
                   AND VC.PORT_CD = L_VBI.PORT_CD AND VC.MFST_TYPE = L_VBI.MFST_TYPE AND VC.MFST_NBR = L_VBI.MFST_NBR
                   AND VC.MFST_DT = L_VBI.MFST_DT AND VC.CNTNR_SEQ = L_VBI.CNTNR_SEQ
                   AND VM.PORT_CD = """ + SPSS8803_PORT + r""" AND VM.MFST_TYPE = v_p_mfst_type
                   AND VM.ARRVL_DT = d.ARRVL_DT0
                   AND VM.PORT_CD = VC.PORT_CD AND VM.MFST_TYPE = VC.MFST_TYPE AND VM.MFST_NBR = VC.MFST_NBR
                   AND VM.MFST_DT = VC.MFST_DT);
            -- Q_TYPICAL_CNTNRS (CNTNR_COUNT2: 20 ft = 1, else 2)
            SELECT SUM (DECODED) INTO v_teu FROM (
                SELECT DISTINCT VC.PORT_CD, VC.MFST_TYPE, VC.MFST_NBR, VC.MFST_DT, VC.CNTNR_SEQ,
                       DECODE (CT.TYPE_SIZE, 20, 1, 2) DECODED
                  FROM VSSL_BL_ITEMS L_VBI, VSSL_CNTNRS VC, CNTNR_TYPES CT, VSSL_MFSTS VM
                 WHERE L_VBI.CNTNR_SEQ IS NOT NULL
                   AND VC.PORT_CD = L_VBI.PORT_CD AND VC.MFST_TYPE = L_VBI.MFST_TYPE AND VC.MFST_NBR = L_VBI.MFST_NBR
                   AND VC.MFST_DT = L_VBI.MFST_DT AND VC.CNTNR_SEQ = L_VBI.CNTNR_SEQ
                   AND CT.CNTNR_TYPE_CD = VC.CNTNR_TYPE_CD
                   AND VM.PORT_CD = """ + SPSS8803_PORT + r""" AND VM.MFST_TYPE = v_p_mfst_type
                   AND VM.ARRVL_DT = d.ARRVL_DT0
                   AND VM.PORT_CD = VC.PORT_CD AND VM.MFST_TYPE = VC.MFST_TYPE AND VM.MFST_NBR = VC.MFST_NBR
                   AND VM.MFST_DT = VC.MFST_DT);
            -- Q_2 (CNTNR_COUNT4: reefers, CNTNR_TYPE_CD 24 / 30 / 31)
            SELECT COUNT (*) INTO v_reefers FROM (
                SELECT DISTINCT VC.PORT_CD, VC.MFST_TYPE, VC.MFST_NBR, VC.MFST_DT, VC.CNTNR_SEQ
                  FROM VSSL_BL_ITEMS L_VBI, VSSL_CNTNRS VC, VSSL_MFSTS VM
                 WHERE L_VBI.CNTNR_SEQ IS NOT NULL
                   AND VC.PORT_CD = L_VBI.PORT_CD AND VC.MFST_TYPE = L_VBI.MFST_TYPE AND VC.MFST_NBR = L_VBI.MFST_NBR
                   AND VC.MFST_DT = L_VBI.MFST_DT AND VC.CNTNR_SEQ = L_VBI.CNTNR_SEQ
                   AND VM.PORT_CD = """ + SPSS8803_PORT + r""" AND VM.MFST_TYPE = v_p_mfst_type
                   AND VM.ARRVL_DT = d.ARRVL_DT0
                   AND VM.PORT_CD = VC.PORT_CD AND VM.MFST_TYPE = VC.MFST_TYPE AND VM.MFST_NBR = VC.MFST_NBR
                   AND VM.MFST_DT = VC.MFST_DT AND VC.CNTNR_TYPE_CD IN (24, 30, 31));
            -- Q_IMP_CARS (CNTNR_COUNT3: SUM ACTL_QTY of goods types with MARK_REQ = 1)
            SELECT SUM (L_VBI.ACTL_QTY) INTO v_cars
              FROM VSSL_BL_ITEMS L_VBI, VSSL_MFSTS VM, SEA_GOODS_TYPES SGT
             WHERE VM.PORT_CD = """ + SPSS8803_PORT + r""" AND VM.MFST_TYPE = v_p_mfst_type
               AND VM.ARRVL_DT = d.ARRVL_DT0
               AND VM.PORT_CD = L_VBI.PORT_CD AND VM.MFST_TYPE = L_VBI.MFST_TYPE AND VM.MFST_NBR = L_VBI.MFST_NBR
               AND VM.MFST_DT = L_VBI.MFST_DT
               AND SGT.MARK_REQ = 1 AND L_VBI.GDS_TYPE_CD = SGT.GDS_TYPE_CD;
            -- CF_Formula (CF_WT): general cargo, MFST_TYPE = 1 as the RDF (spec D3)
            BEGIN
                SELECT SUM (VBI.ACTL_WGT) / 1000 INTO v_gc_weight
                  FROM VSSL_BL_ITEMS VBI, VSSL_MFSTS VM, SEA_GOODS_TYPES SGT
                 WHERE VM.PORT_CD = """ + SPSS8803_PORT + r""" AND VM.ARRVL_DT = d.ARRVL_DT0 AND VM.MFST_TYPE = 1
                   AND VM.PORT_CD = VBI.PORT_CD AND VM.MFST_TYPE = VBI.MFST_TYPE AND VM.MFST_NBR = VBI.MFST_NBR
                   AND VM.MFST_DT = VBI.MFST_DT AND VBI.CNTNR_SEQ IS NULL
                   AND SGT.MARK_REQ <> 1 AND VBI.GDS_TYPE_CD = SGT.GDS_TYPE_CD;
            EXCEPTION
                WHEN OTHERS THEN
                    v_gc_weight := 0;
            END;
            -- Q_1 (CNTNR_COUNT5: BLs)
            SELECT COUNT (*) INTO v_bls
              FROM VSSL_MFSTS VM, VSSL_BLS VB
             WHERE VM.PORT_CD = """ + SPSS8803_PORT + r""" AND VM.MFST_TYPE = v_p_mfst_type
               AND VM.ARRVL_DT = d.ARRVL_DT0
               AND VM.PORT_CD = VB.PORT_CD AND VM.MFST_TYPE = VB.MFST_TYPE AND VM.MFST_NBR = VB.MFST_NBR
               AND VM.MFST_DT = VB.MFST_DT;
            -- CF_TOT_WTFormula (CF_TOT_WT): MFST_TYPE = 1 as the RDF (spec D3)
            BEGIN
                SELECT SUM (VB.BL_TOT_KG_WGT) / 1000 INTO v_tot_weight
                  FROM VSSL_BLS VB, VSSL_MFSTS VM
                 WHERE VM.PORT_CD = """ + SPSS8803_PORT + r""" AND VM.ARRVL_DT = d.ARRVL_DT0 AND VM.MFST_TYPE = 1
                   AND VM.PORT_CD = VB.PORT_CD AND VM.MFST_TYPE = VB.MFST_TYPE AND VM.MFST_NBR = VB.MFST_NBR
                   AND VM.MFST_DT = VB.MFST_DT;
            EXCEPTION
                WHEN OTHERS THEN
                    v_tot_weight := 0;
            END;
            v_cntnrs := NVL (v_cntnrs, 0); v_teu := NVL (v_teu, 0); v_reefers := NVL (v_reefers, 0);
            v_cars := NVL (v_cars, 0); v_bls := NVL (v_bls, 0);
            v_sum_cntnrs := v_sum_cntnrs + v_cntnrs; v_sum_teu := v_sum_teu + v_teu;
            v_sum_reefers := v_sum_reefers + v_reefers; v_sum_cars := v_sum_cars + v_cars;
            v_sum_gc_weight := v_sum_gc_weight + NVL (v_gc_weight, 0); v_sum_bls := v_sum_bls + v_bls;
            v_sum_tot_weight := v_sum_tot_weight + NVL (v_tot_weight, 0);
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (TO_CHAR (d.ARRVL_DT0, 'MI-MM-RRRR'))
                                     || HTML_CELL (v_cntnrs) || HTML_CELL (v_teu) || HTML_CELL (v_reefers)
                                     || HTML_CELL (v_cars)
                                     || HTML_CELL (TO_CHAR (v_gc_weight, 'FM99999999999990D000'))
                                     || HTML_CELL (v_bls)
                                     || HTML_CELL (TO_CHAR (v_tot_weight, 'FM99999999999990D000')) || '</tr>');
        END LOOP;
        -- الـمـجـمـــــوع: CS_1, CS_2, CS_7, CS_3, CS_4, CS_5, CS_6
        dbms_lob.append (retVal, '<tr style="font-weight:bold;"><td>الـمـجـمـــــوع</td>'
                                 || HTML_CELL (v_sum_cntnrs) || HTML_CELL (v_sum_teu) || HTML_CELL (v_sum_reefers)
                                 || HTML_CELL (v_sum_cars)
                                 || HTML_CELL (TO_CHAR (v_sum_gc_weight, 'FM99999999999990D000'))
                                 || HTML_CELL (v_sum_bls)
                                 || HTML_CELL (TO_CHAR (v_sum_tot_weight, 'FM99999999999990D000'))
                                 || '</tr></tbody></table>');
""")

# ----------------------------------------------------------------------------- SPSS8804 (report screen SPSS8804)
# Transfer-voyage statistics per arrival day SHPMTS_TRNFR_LETRS.VYG_ARVL_DT: group G_CLRNC_DT5 of Q_CLRNCE_DT + linked
# Q_CNTNRS (CS_CNTNR_CNT), Q_TYPICAL_CNTNRS (CS_TYPICAL_CNTNR), Q_IMP_CARS (CS_CARS), CF_WT, Q_BLS_CNT (CS_BLS), CF_TOT_WT;
# report totals CS_1..CS_6. The RDF has no port filter (SRCE_PORT_CD commented out): the port is header only (spec D3).
SPSS8804_CHAIN = r"""L_VBI.PORT_CD = STI.SRCE_PORT_CD AND L_VBI.MFST_TYPE = STI.MFST_TYPE
                   AND L_VBI.MFST_NBR = STI.VSSL_MFST_NBR AND L_VBI.MFST_DT = STI.VSSL_MFST_DT
                   AND L_VBI.BL_SEQ = STI.BL_SEQ AND L_VBI.ITEM_SEQ = STI.BL_ITEM_SEQ
                   AND STM.SRCE_PORT_CD = STI.SRCE_PORT_CD AND STM.VYG_MFST_NBR = STI.VYG_MFST_NBR
                   AND STM.VYG_MFST_DT = STI.VYG_MFST_DT
                   AND STL.SRCE_PORT_CD = STM.SRCE_PORT_CD AND STL.VYG_NBR = STM.VYG_NBR AND STL.VYG_DT = STM.VYG_DT
                   AND STL.VYG_ARVL_DT = d.ARRVL_DT0"""
SPSS8804_FROM = 'VSSL_BL_ITEMS L_VBI, SHPMTS_TRNFR_ITEMS STI, SHPMTS_TRNFR_MFSTS STM, SHPMTS_TRNFR_LETRS STL'
SPSS8804_VC = r"""VC.PORT_CD = L_VBI.PORT_CD AND VC.MFST_TYPE = L_VBI.MFST_TYPE AND VC.MFST_NBR = L_VBI.MFST_NBR
                   AND VC.MFST_DT = L_VBI.MFST_DT AND VC.CNTNR_SEQ = L_VBI.CNTNR_SEQ"""
SPSS8804 = dict(
    name='SPSS8804', folder='SPSS8804', file='SPSS8804.xml', date='2026-12-15',
    query='Q_CLRNCE_DT + Q_CNTNRS / Q_TYPICAL_CNTNRS / Q_IMP_CARS / Q_BLS_CNT + CF_WT / CF_TOT_WT + CS_* + CF_date + PORT_NAME',
    title='إحصائية بالمعاملات المفسوحة',
    caller='page 8804 through SPSS8804.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS8804/spss8804_body.sql).',
    params=[('P_CURR_PORT_CD', 'الجمرك (:PORT في الفورم، للعنوان فقط)'),
            ('START_DT', "من تاريخ وصول الرحلة 'YYYY-MM-MI' (إجباري)"),
            ('END_DT', "إلى تاريخ وصول الرحلة 'YYYY-MM-MI' (إجباري)"),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير')],
    notes=['الكويريز Q_CLRNCE_DT / Q_CNTNRS / Q_TYPICAL_CNTNRS / Q_IMP_CARS / Q_BLS_CNT والـ CF_WT / CF_TOT_WT زي الـ RDF '
           '(رحلات النقل SHPMTS_TRNFR_LETRS.VYG_ARVL_DT).',
           'الـ RDF مفيهوش فلتر جمرك (SRCE_PORT_CD متعلق) - الجمرك للعنوان بس (spec D3).',
           'الفترة: BETWEEN START_DT AND END_DT في الـ RDF؛ هنا لآخر ثانية في يوم النهاية (spec D4).'],
    decls=impr.PORT_NAME_TRIGGER_DECL,
    layout=['Layout of SPSS8804.rdf (main section, right to left):',
            '  margin : port name (V_PORT_NAME_SEC1), title MODULE_NAME + CF_date, footer رقم التقرير / التاريخ هـ / م + page',
            '  G_CLRNC_DT5: التاريخ | عدد الحاويات | عدد الحاويات النمطية | عدد السيارات | '
            'وزن البضائع العامة بالطن | عدد البوالص | الوزن الإجمالي بالطن; الـمـجـمـــــوع CS_1..CS_6'],
    formulas=impr.PORT_NAME_TRIGGER,
    vars=r"""        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_start_dt             DATE := TO_DATE (P_PARAMETER2, 'YYYY-MM-MI');
        v_end_dt               DATE := TO_DATE (P_PARAMETER3, 'YYYY-MM-MI');
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER4;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER5;
        v_end_last             DATE := TO_DATE (P_PARAMETER3, 'YYYY-MM-MI') + 1 - 1 / 86400;   -- spec D4
        v_port_name            VARCHAR2 (100);   -- PORT_NAME / V_PORT_NAME_SEC1
        v_title                VARCHAR2 (250);   -- CF_date
        v_cntnrs               NUMBER;           -- CS_CNTNR_CNT (Q_CNTNRS)
        v_teu                  NUMBER;           -- CS_TYPICAL_CNTNR (Q_TYPICAL_CNTNRS)
        v_cars                 NUMBER;           -- CS_CARS (Q_IMP_CARS)
        v_gc_weight            NUMBER;           -- CF_WT
        v_bls                  NUMBER;           -- CS_BLS (Q_BLS_CNT)
        v_tot_weight           NUMBER;           -- CF_TOT_WT
        v_sum_cntnrs           NUMBER := 0;      -- CS_1
        v_sum_teu              NUMBER := 0;      -- CS_2
        v_sum_cars             NUMBER := 0;      -- CS_3
        v_sum_gc_weight        NUMBER := 0;      -- CS_4
        v_sum_bls              NUMBER := 0;      -- CS_5
        v_sum_tot_weight       NUMBER := 0;      -- CS_6
""",
    init=r"""
        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        IF v_start_dt <> v_end_dt THEN   -- CF_dateFormula
            v_title := ' خلال الفترة من : ' || TO_CHAR (v_start_dt, 'MI-MM-RRRR') || ' إلى: ' || TO_CHAR (v_end_dt, 'MI-MM-RRRR');
        ELSE
            v_title := ' بتاريخ ' || TO_CHAR (v_start_dt, 'MI-MM-RRRR');
        END IF;
""",
    header=impr.standard_header(subtitle='v_title'),
    data=r"""
        dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th>التاريخ</th><th>عدد الحاويات</th>'
                                 || '<th>عدد الحاويات النمطية</th><th>عدد السيارات</th>'
                                 || '<th>وزن البضائع العامة بالطن</th><th>عدد البوالص</th><th>الوزن الإجمالي بالطن</th>'
                                 || '</tr></thead><tbody>');
        -- G_CLRNC_DT5 = Q_CLRNCE_DT (no port filter in the RDF - spec D3)
        FOR d IN (SELECT DISTINCT STL.VYG_ARVL_DT ARRVL_DT0
                    FROM SHPMTS_TRNFR_LETRS STL
                   WHERE STL.VYG_ARVL_DT BETWEEN v_start_dt AND v_end_last
                   ORDER BY STL.VYG_ARVL_DT)
        LOOP
            -- Q_CNTNRS (CNTNR_COUNT1)
            SELECT COUNT (*) INTO v_cntnrs FROM (
                SELECT DISTINCT VC.PORT_CD, VC.MFST_TYPE, VC.MFST_NBR, VC.MFST_DT, VC.CNTNR_SEQ
                  FROM """ + SPSS8804_FROM + r""", VSSL_CNTNRS VC
                 WHERE L_VBI.CNTNR_SEQ IS NOT NULL
                   AND """ + SPSS8804_VC + r"""
                   AND """ + SPSS8804_CHAIN + r""");
            -- Q_TYPICAL_CNTNRS (CNTNR_COUNT2: 20 ft = 1, else 2)
            SELECT SUM (DECODED) INTO v_teu FROM (
                SELECT DISTINCT VC.PORT_CD, VC.MFST_TYPE, VC.MFST_NBR, VC.MFST_DT, VC.CNTNR_SEQ,
                       DECODE (CT.TYPE_SIZE, 20, 1, 2) DECODED
                  FROM """ + SPSS8804_FROM + r""", VSSL_CNTNRS VC, CNTNR_TYPES CT
                 WHERE L_VBI.CNTNR_SEQ IS NOT NULL AND CT.CNTNR_TYPE_CD = VC.CNTNR_TYPE_CD
                   AND """ + SPSS8804_VC + r"""
                   AND """ + SPSS8804_CHAIN + r""");
            -- Q_IMP_CARS (CNTNR_COUNT3: SUM ACTL_QTY of goods types with MARK_REQ = 1)
            SELECT SUM (L_VBI.ACTL_QTY) INTO v_cars
              FROM """ + SPSS8804_FROM + r""", SEA_GOODS_TYPES SGT
             WHERE SGT.MARK_REQ = 1 AND L_VBI.GDS_TYPE_CD = SGT.GDS_TYPE_CD
                   AND """ + SPSS8804_CHAIN + r""";
            -- CF_Formula (CF_WT): general cargo weight in tons
            BEGIN
                SELECT SUM (L_VBI.ACTL_WGT) / 1000 INTO v_gc_weight
                  FROM """ + SPSS8804_FROM + r""", SEA_GOODS_TYPES SGT
                 WHERE L_VBI.CNTNR_SEQ IS NULL AND SGT.MARK_REQ <> 1 AND L_VBI.GDS_TYPE_CD = SGT.GDS_TYPE_CD
                   AND """ + SPSS8804_CHAIN + r""";
            EXCEPTION
                WHEN OTHERS THEN
                    v_gc_weight := 0;
            END;
            -- Q_BLS_CNT (CNTNR_COUNT5: BLs)
            SELECT COUNT (*) INTO v_bls FROM (
                SELECT DISTINCT VB.PORT_CD, VB.MFST_TYPE, VB.MFST_NBR, VB.MFST_DT, VB.BL_SEQ
                  FROM VSSL_BLS VB, """ + SPSS8804_FROM + r"""
                 WHERE VB.PORT_CD = L_VBI.PORT_CD AND VB.MFST_TYPE = L_VBI.MFST_TYPE AND VB.MFST_NBR = L_VBI.MFST_NBR
                   AND VB.MFST_DT = L_VBI.MFST_DT AND VB.BL_SEQ = L_VBI.BL_SEQ
                   AND """ + SPSS8804_CHAIN + r""");
            -- CF_TOT_WTFormula (CF_TOT_WT): SUM BL_TOT_KG_WGT per BL item row as the RDF (spec D5)
            BEGIN
                SELECT SUM (VB.BL_TOT_KG_WGT) / 1000 INTO v_tot_weight
                  FROM VSSL_BLS VB, """ + SPSS8804_FROM + r"""
                 WHERE VB.PORT_CD = L_VBI.PORT_CD AND VB.MFST_TYPE = L_VBI.MFST_TYPE AND VB.MFST_NBR = L_VBI.MFST_NBR
                   AND VB.MFST_DT = L_VBI.MFST_DT AND VB.BL_SEQ = L_VBI.BL_SEQ
                   AND """ + SPSS8804_CHAIN + r""";
            EXCEPTION
                WHEN OTHERS THEN
                    v_tot_weight := 0;
            END;
            v_cntnrs := NVL (v_cntnrs, 0); v_teu := NVL (v_teu, 0); v_cars := NVL (v_cars, 0); v_bls := NVL (v_bls, 0);
            v_sum_cntnrs := v_sum_cntnrs + v_cntnrs; v_sum_teu := v_sum_teu + v_teu; v_sum_cars := v_sum_cars + v_cars;
            v_sum_gc_weight := v_sum_gc_weight + NVL (v_gc_weight, 0); v_sum_bls := v_sum_bls + v_bls;
            v_sum_tot_weight := v_sum_tot_weight + NVL (v_tot_weight, 0);
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (TO_CHAR (d.ARRVL_DT0, 'MI-MM-RRRR'))
                                     || HTML_CELL (v_cntnrs) || HTML_CELL (v_teu) || HTML_CELL (v_cars)
                                     || HTML_CELL (TO_CHAR (v_gc_weight, 'FM99999999999990D000'))
                                     || HTML_CELL (v_bls)
                                     || HTML_CELL (TO_CHAR (v_tot_weight, 'FM99999999999990D000')) || '</tr>');
        END LOOP;
        -- الـمـجـمـــــوع: CS_1, CS_2, CS_3, CS_4, CS_5, CS_6
        dbms_lob.append (retVal, '<tr style="font-weight:bold;"><td>الـمـجـمـــــوع</td>'
                                 || HTML_CELL (v_sum_cntnrs) || HTML_CELL (v_sum_teu) || HTML_CELL (v_sum_cars)
                                 || HTML_CELL (TO_CHAR (v_sum_gc_weight, 'FM99999999999990D000'))
                                 || HTML_CELL (v_sum_bls)
                                 || HTML_CELL (TO_CHAR (v_sum_tot_weight, 'FM99999999999990D000'))
                                 || '</tr></tbody></table>');
""")

# ----------------------------------------------------------------------------- SPSS8805 (report screen SPSS8805)
# Cleared-declarations statistics per clearance day DECLARATIONS.CLRNC_DT (DCLTN_TYPE_CD 1 / 2) of one port and an
# optional inspection group: group G_CLRNC_DT5 of Q_CLRNCE_DT + linked Q_IMP_CNTNRS / CF_TYPICAL_CNTNR_CNT /
# Q_IMP_WOUT_CNTNRS (minus livestock: CF_WODCLTN_LS / CF_QTY_WCNTNR_LS / CF_WT_WCNTNR_LS) / Q_IMP_CARS /
# Q_IMP_LIVESTOCK + CF_DCLTN_COUNT_PER_DAY / CF_WT_ALL_PER_DAY; report totals CS_1..CS_13, CS_CF_DCLTN_COUNT_PER_DAY,
# CS_SUM_WT. RDF SQL copied (spec D3 TEU without the group filter, D4 car weight per day).
SPSS8805_DCLTN = r"""DCLTN.PORT_CD = v_p_curr_port_cd AND DCLTN.CLRNC_DT = d.CLRNC_DT0
                   AND (DCLTN.DCLTN_TYPE_CD IN (1, 2) AND DCLTN.CLRNC_DT IS NOT NULL)"""
SPSS8805_GROUP = r"""(DCLTN.GROUP_ID = v_p_group_id OR v_p_group_id IS NULL)"""
SPSS8805_DO = r"""SDO.PORT_CD = DCLTN.PORT_CD AND SDO.DCLTN_ISN = DCLTN.DCLTN_ISN
                   AND SDI.PORT_CD = SDO.PORT_CD AND SDI.SHPG_AGNT_NBR = SDO.SHPG_AGNT_NBR
                   AND SDI.DO_NBR = SDO.DO_NBR AND SDI.DO_ISS_DT = SDO.DO_ISS_DT
                   AND L_VBI.PORT_CD = SDI.MFST_PORT_CD AND L_VBI.MFST_TYPE = SDI.MFST_TYPE
                   AND L_VBI.MFST_DT = SDI.MFST_DT AND L_VBI.MFST_NBR = SDI.MFST_NBR
                   AND L_VBI.BL_SEQ = SDI.BL_SEQ AND L_VBI.ITEM_SEQ = SDI.ITEM_SEQ"""
SPSS8805_VC = r"""VC.PORT_CD = L_VBI.PORT_CD AND VC.MFST_TYPE = L_VBI.MFST_TYPE AND VC.MFST_NBR = L_VBI.MFST_NBR
                   AND VC.MFST_DT = L_VBI.MFST_DT AND VC.CNTNR_SEQ = L_VBI.CNTNR_SEQ"""
SPSS8805_FROM = 'SEA_DLVY_ORDERS SDO, SEA_DLVY_ITEMS SDI, VSSL_BL_ITEMS L_VBI, DECLARATIONS DCLTN'
SPSS8805_WT = "'FM99999999999990D00'"
SPSS8805 = dict(
    name='SPSS8805', folder='SPSS8805', file='SPSS8805.xml', date='2026-12-15',
    query='Q_CLRNCE_DT + Q_IMP_CNTNRS / Q_IMP_WOUT_CNTNRS / Q_IMP_CARS / Q_IMP_LIVESTOCK + CF_TYPICAL_CNTNR_CNT / '
          'CF_WODCLTN_LS / CF_QTY_WCNTNR_LS / CF_WT_WCNTNR_LS / CF_DCLTN_COUNT_PER_DAY / CF_WT_ALL_PER_DAY + CS_* + '
          'CF_date + PORT_NAME + CF_GRP_NAME',
    title='إحصائية بالمعاملات المفسوحة',
    caller='page 8805 through SPSS8805.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS8805/spss8805_body.sql).',
    params=[('P_CURR_PORT_CD', 'الجمرك (:PORT في الفورم)'),
            ('START_DT', "من تاريخ الفسح 'YYYY-MM-MI' (إجباري)"),
            ('END_DT', "إلى تاريخ الفسح 'YYYY-MM-MI' (إجباري)"),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير'),
            ('P_GROUP_ID', 'مجموعة المعاينة DCLTN_GRPS.GRP_ID (فاضي = الكل)')],
    notes=['الكويريز Q_CLRNCE_DT / Q_IMP_CNTNRS / Q_IMP_WOUT_CNTNRS / Q_IMP_CARS / Q_IMP_LIVESTOCK والـ CF_* زي الـ RDF '
           '(البيانات المفسوحة DECLARATIONS.CLRNC_DT، DCLTN_TYPE_CD 1 / 2).',
           'CF_TYPICAL_CNTNR_CNT في الـ RDF مفيهوش فلتر المجموعة - متساب زي ما هو (spec D3).',
           'CS_CAR_WT_SUM في الـ RDF reset على مستوى التقرير (إجمالي تراكمي في عمود اليوم) - هنا وزن اليوم (spec D4).',
           'الفترة: BETWEEN START_DT AND END_DT في الـ RDF؛ هنا لآخر ثانية في يوم النهاية (spec D5).'],
    decls=impr.PORT_NAME_TRIGGER_DECL,
    layout=['Layout of SPSS8805.rdf (main section, right to left):',
            '  margin : port name (V_PORT_NAME_SEC1), title MODULE_NAME + CF_date + CF_GRP_NAME, footer رقم التقرير / '
            'التاريخ هـ / م + page',
            '  G_CLRNC_DT5: التاريخ | الوارد حاويات (عدد البيانات / عدد / عدد الحاويات النمطية / الوزن) | '
            'الوارد بدون حاويات (عدد / الكمية / الوزن) | الوارد سيارات (عدد / الكمية / الوزن) | '
            'الوارد مواشي (عدد / الكمية / الوزن) | المجموع (عدد البيانات / الوزن); الـمـجـمـــــوع CS_*'],
    formulas=impr.PORT_NAME_TRIGGER,
    vars=r"""        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_start_dt             DATE := TO_DATE (P_PARAMETER2, 'YYYY-MM-MI');
        v_end_dt               DATE := TO_DATE (P_PARAMETER3, 'YYYY-MM-MI');
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER4;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER5;
        v_p_group_id           VARCHAR2 (100) := TRIM (P_PARAMETER6);   -- text, never TO_NUMBER (LOV value)
        v_end_last             DATE := TO_DATE (P_PARAMETER3, 'YYYY-MM-MI') + 1 - 1 / 86400;   -- spec D5
        v_port_name            VARCHAR2 (100);   -- PORT_NAME / V_PORT_NAME_SEC1
        v_title                VARCHAR2 (250);   -- CF_date
        v_grp_name             VARCHAR2 (200);   -- CF_GRP_NAME
        v_c_dcltns NUMBER; v_c_cntnrs NUMBER; v_c_teu NUMBER; v_c_wt NUMBER;   -- Q_IMP_CNTNRS + CF_TYPICAL_CNTNR_CNT
        v_w_dcltns NUMBER; v_w_qty NUMBER; v_w_wt NUMBER;                        -- Q_IMP_WOUT_CNTNRS
        v_r_dcltns NUMBER; v_r_qty NUMBER; v_r_wt NUMBER;                        -- Q_IMP_CARS
        v_l_dcltns NUMBER; v_l_qty NUMBER; v_l_wt NUMBER;                        -- Q_IMP_LIVESTOCK
        v_day_dcltns NUMBER; v_day_wt NUMBER;   -- CF_DCLTN_COUNT_PER_DAY / CF_WT_ALL_PER_DAY
        s_c_dcltns NUMBER := 0; s_c_cntnrs NUMBER := 0; s_c_teu NUMBER := 0; s_c_wt NUMBER := 0;   -- CS_13 CS_12 CS_10 CS_11
        s_w_dcltns NUMBER := 0; s_w_qty NUMBER := 0; s_w_wt NUMBER := 0;   -- CS_7 CS_8 CS_9
        s_r_dcltns NUMBER := 0; s_r_qty NUMBER := 0; s_r_wt NUMBER := 0;   -- CS_4 CS_5 CS_6
        s_l_dcltns NUMBER := 0; s_l_qty NUMBER := 0; s_l_wt NUMBER := 0;   -- CS_1 CS_2 CS_3
        s_day_dcltns NUMBER := 0; s_day_wt NUMBER := 0;   -- CS_CF_DCLTN_COUNT_PER_DAY / CS_SUM_WT
""",
    init=r"""
        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        IF v_start_dt <> v_end_dt THEN   -- CF_dateFormula
            v_title := ' خلال الفترة من : ' || TO_CHAR (v_start_dt, 'MI-MM-RRRR') || ' إلى: ' || TO_CHAR (v_end_dt, 'MI-MM-RRRR');
        ELSE
            v_title := ' بتاريخ ' || TO_CHAR (v_start_dt, 'MI-MM-RRRR');
        END IF;
        IF v_p_group_id IS NOT NULL THEN   -- CF_GRP_NAMEFormula
            BEGIN
                SELECT GRP_NAME INTO v_grp_name FROM DCLTN_GRPS
                 WHERE PORT_CD = v_p_curr_port_cd AND GRP_ID = v_p_group_id;
                v_title := v_title || ' - ' || v_grp_name;
            EXCEPTION
                WHEN NO_DATA_FOUND THEN
                    NULL;
            END;
        END IF;
""",
    header=impr.standard_header(subtitle='v_title'),
    data=r"""
        dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th rowspan="2">التاريخ</th>'
                                 || '<th colspan="4">الوارد حاويات</th><th colspan="3">الوارد بدون حاويات</th>'
                                 || '<th colspan="3">الوارد سيارات</th><th colspan="3">الوارد مواشي</th>'
                                 || '<th colspan="2">المجموع</th></tr><tr>'
                                 || '<th>عدد البيانات</th><th>عدد</th><th>عدد الحاويات النمطية</th><th>الوزن</th>'
                                 || '<th>عدد</th><th>الكمية</th><th>الوزن</th>'
                                 || '<th>عدد</th><th>الكمية</th><th>الوزن</th>'
                                 || '<th>عدد</th><th>الكمية</th><th>الوزن</th>'
                                 || '<th>عدد البيانات</th><th>الوزن</th></tr></thead><tbody>');
        -- G_CLRNC_DT5 = Q_CLRNCE_DT
        FOR d IN (SELECT DISTINCT DCLTN.CLRNC_DT CLRNC_DT0
                    FROM DECLARATIONS DCLTN
                   WHERE DCLTN.PORT_CD = v_p_curr_port_cd
                     AND DCLTN.CLRNC_DT BETWEEN v_start_dt AND v_end_last
                     AND (DCLTN.DCLTN_TYPE_CD IN (1, 2) AND DCLTN.CLRNC_DT IS NOT NULL)
                     AND """ + SPSS8805_GROUP + r"""
                   ORDER BY DCLTN.CLRNC_DT)
        LOOP
            -- Q_IMP_CNTNRS
            SELECT ROUND (SUM (VC.GOODS_WT) / 1000, 2), COUNT (DISTINCT DCLTN.DCLTN_ISN),
                   COUNT (DISTINCT VC.PORT_CD || '-' || VC.MFST_TYPE || '-' || VC.MFST_NBR || '-'
                                   || TO_CHAR (VC.MFST_DT, 'RRRR-MM-MI') || '-' || VC.CNTNR_SEQ)
              INTO v_c_wt, v_c_dcltns, v_c_cntnrs
              FROM """ + SPSS8805_FROM + r""", VSSL_CNTNRS VC
             WHERE """ + SPSS8805_DCLTN + r"""
               AND """ + SPSS8805_GROUP + r"""
               AND """ + SPSS8805_DO + r"""
               AND L_VBI.CNTNR_SEQ IS NOT NULL
               AND """ + SPSS8805_VC + r""";
            -- CF_TYPICAL_CNTNR_CNT (20 ft = 1, else 2; no group filter in the RDF - spec D3)
            SELECT SUM (DECODED) INTO v_c_teu FROM (
                SELECT DISTINCT L_VBI.PORT_CD, L_VBI.MFST_TYPE, L_VBI.MFST_NBR, L_VBI.MFST_DT, L_VBI.CNTNR_SEQ,
                       DECODE (CT.TYPE_SIZE, 20, 1, 2) DECODED
                  FROM """ + SPSS8805_FROM + r""", VSSL_CNTNRS VC, CNTNR_TYPES CT
                 WHERE """ + SPSS8805_DCLTN + r"""
                   AND """ + SPSS8805_DO + r"""
                   AND L_VBI.CNTNR_SEQ IS NOT NULL
                   AND """ + SPSS8805_VC + r"""
                   AND CT.CNTNR_TYPE_CD = VC.CNTNR_TYPE_CD);
            -- Q_IMP_WOUT_CNTNRS (goods types MARK_REQ <> 1)
            SELECT COUNT (DISTINCT DCLTN.DCLTN_ISN), SUM (SDI.DLVRD_QTY), ROUND (SUM (SDI.DLVRD_WT) / 1000, 2)
              INTO v_w_dcltns, v_w_qty, v_w_wt
              FROM """ + SPSS8805_FROM + r""", SEA_GOODS_TYPES SGT
             WHERE """ + SPSS8805_DCLTN + r"""
               AND """ + SPSS8805_GROUP + r"""
               AND """ + SPSS8805_DO + r"""
               AND L_VBI.CNTNR_SEQ IS NULL
               AND SGT.MARK_REQ <> 1 AND L_VBI.GDS_TYPE_CD = SGT.GDS_TYPE_CD;
            -- Q_IMP_CARS (goods types MARK_REQ = 1)
            SELECT COUNT (DISTINCT DCLTN.DCLTN_ISN), SUM (SDI.DLVRD_QTY), ROUND (SUM (SDI.DLVRD_WT) / 1000, 2)
              INTO v_r_dcltns, v_r_qty, v_r_wt
              FROM """ + SPSS8805_FROM + r""", SEA_GOODS_TYPES SGT
             WHERE """ + SPSS8805_DCLTN + r"""
               AND """ + SPSS8805_GROUP + r"""
               AND """ + SPSS8805_DO + r"""
               AND L_VBI.CNTNR_SEQ IS NULL
               AND SGT.MARK_REQ = 1 AND L_VBI.GDS_TYPE_CD = SGT.GDS_TYPE_CD;
            -- Q_IMP_LIVESTOCK (tariff chapter 01)
            SELECT SUM (DI.NET_WT) / 1000, SUM (DI.INV_QTY), COUNT (DISTINCT DI.DCLTN_ISN)
              INTO v_l_wt, v_l_qty, v_l_dcltns
              FROM DECLARATIONS DCLTN, DCLTN_ITEMS DI
             WHERE """ + SPSS8805_DCLTN + r"""
               AND """ + SPSS8805_GROUP + r"""
               AND DCLTN.PORT_CD = DI.PORT_CD AND DCLTN.DCLTN_ISN = DI.DCLTN_ISN
               AND SUBSTR (DI.FINAL_TARIFF_CD, 1, 2) = '01';
            v_c_dcltns := NVL (v_c_dcltns, 0); v_c_cntnrs := NVL (v_c_cntnrs, 0); v_c_teu := NVL (v_c_teu, 0);
            v_c_wt := NVL (v_c_wt, 0); v_r_dcltns := NVL (v_r_dcltns, 0); v_r_qty := NVL (v_r_qty, 0);
            v_r_wt := NVL (v_r_wt, 0); v_l_dcltns := NVL (v_l_dcltns, 0); v_l_qty := NVL (v_l_qty, 0);
            v_l_wt := NVL (v_l_wt, 0);
            -- CF_WODCLTN_LS / CF_QTY_WCNTNR_LS / CF_WT_WCNTNR_LS: without containers minus livestock, never < 0
            v_w_dcltns := GREATEST (NVL (v_w_dcltns, 0) - v_l_dcltns, 0);
            v_w_qty := GREATEST (NVL (v_w_qty, 0) - v_l_qty, 0);
            v_w_wt := GREATEST (NVL (v_w_wt, 0) - v_l_wt, 0);
            -- CF_DCLTN_COUNT_PER_DAY / CF_WT_ALL_PER_DAY
            v_day_dcltns := v_l_dcltns + v_r_dcltns + v_w_dcltns + v_c_dcltns;
            v_day_wt := v_l_wt + v_r_wt + v_w_wt + v_c_wt;
            s_c_dcltns := s_c_dcltns + v_c_dcltns; s_c_cntnrs := s_c_cntnrs + v_c_cntnrs; s_c_teu := s_c_teu + v_c_teu;
            s_c_wt := s_c_wt + v_c_wt; s_w_dcltns := s_w_dcltns + v_w_dcltns; s_w_qty := s_w_qty + v_w_qty;
            s_w_wt := s_w_wt + v_w_wt; s_r_dcltns := s_r_dcltns + v_r_dcltns; s_r_qty := s_r_qty + v_r_qty;
            s_r_wt := s_r_wt + v_r_wt; s_l_dcltns := s_l_dcltns + v_l_dcltns; s_l_qty := s_l_qty + v_l_qty;
            s_l_wt := s_l_wt + v_l_wt; s_day_dcltns := s_day_dcltns + v_day_dcltns; s_day_wt := s_day_wt + v_day_wt;
            dbms_lob.append (retVal, '<tr>' || HTML_CELL (TO_CHAR (d.CLRNC_DT0, 'MI-MM-RRRR'))
                                     || HTML_CELL (v_c_dcltns) || HTML_CELL (v_c_cntnrs) || HTML_CELL (v_c_teu)
                                     || HTML_CELL (TO_CHAR (v_c_wt, """ + SPSS8805_WT + r"""))
                                     || HTML_CELL (v_w_dcltns) || HTML_CELL (v_w_qty)
                                     || HTML_CELL (TO_CHAR (v_w_wt, """ + SPSS8805_WT + r"""))
                                     || HTML_CELL (v_r_dcltns) || HTML_CELL (v_r_qty)
                                     || HTML_CELL (TO_CHAR (v_r_wt, """ + SPSS8805_WT + r"""))
                                     || HTML_CELL (v_l_dcltns) || HTML_CELL (v_l_qty)
                                     || HTML_CELL (TO_CHAR (v_l_wt, """ + SPSS8805_WT + r"""))
                                     || HTML_CELL (v_day_dcltns)
                                     || HTML_CELL (TO_CHAR (v_day_wt, """ + SPSS8805_WT + r""")) || '</tr>');
        END LOOP;
        -- الـمـجـمـــــوع: CS_13 CS_12 CS_10 CS_11 | CS_7 CS_8 CS_9 | CS_4 CS_5 CS_6 | CS_1 CS_2 CS_3 | CS_CF_DCLTN_COUNT_PER_DAY CS_SUM_WT
        dbms_lob.append (retVal, '<tr style="font-weight:bold;"><td>الـمـجـمـــــوع</td>'
                                 || HTML_CELL (s_c_dcltns) || HTML_CELL (s_c_cntnrs) || HTML_CELL (s_c_teu)
                                 || HTML_CELL (TO_CHAR (s_c_wt, """ + SPSS8805_WT + r"""))
                                 || HTML_CELL (s_w_dcltns) || HTML_CELL (s_w_qty)
                                 || HTML_CELL (TO_CHAR (s_w_wt, """ + SPSS8805_WT + r"""))
                                 || HTML_CELL (s_r_dcltns) || HTML_CELL (s_r_qty)
                                 || HTML_CELL (TO_CHAR (s_r_wt, """ + SPSS8805_WT + r"""))
                                 || HTML_CELL (s_l_dcltns) || HTML_CELL (s_l_qty)
                                 || HTML_CELL (TO_CHAR (s_l_wt, """ + SPSS8805_WT + r"""))
                                 || HTML_CELL (s_day_dcltns)
                                 || HTML_CELL (TO_CHAR (s_day_wt, """ + SPSS8805_WT + r"""))
                                 || '</tr></tbody></table>');
""")

# ----------------------------------------------------------------------------- SPSS8806 (report screen SPSS8806)
# Statistics per unloading day VSSL_MFSTS.UNLD_DT of import manifests (MFST_TYPE 1) of one port, up to END_DT
# (P_DATE_SELECT 1) or in START_DT..END_DT (2): group G_CLRNC_DT5 of Q_CLRNCE_DT + linked Q_IMP_CNTNRS_AREA_NODCLTN /
# Q_IMP_CNTNRS_DEPOSIT_NODCLTN / Q_IMP_CNTNRS_TRANSHIP_NODCLTN (TEU without a printed declaration) and
# Q_IMP_CNTNRS_UNCLEARD (TEU with a printed, not cleared declaration per DCLTN_STATUS, across: G_TYPE_NAME +
# CF_DCLTN_STA_DESC); report totals CS_1..CS_3, CP_1 / CP_3..CP_7 / CP_999, CF_CS_SUM1, CS_TOTAL_CPS, CF_ALL_CNTNRS.
# AfterPForm: P_PORT_TYPE 2 -> data of port 30, header name of the chosen port (spec D3). RDF SQL copied.
SPSS8806_VM = r"""VM.PORT_CD = v_data_port_cd AND VM.UNLD_DT = d.UNLD_DT0 AND VM.MFST_TYPE = 1
                   AND VM.PORT_CD = VC.PORT_CD AND VM.MFST_TYPE = VC.MFST_TYPE AND VM.MFST_NBR = VC.MFST_NBR
                   AND VM.MFST_DT = VC.MFST_DT"""
SPSS8806_VC = r"""L_VBI.CNTNR_SEQ IS NOT NULL
                   AND VC.PORT_CD = L_VBI.PORT_CD AND VC.MFST_TYPE = L_VBI.MFST_TYPE AND VC.MFST_NBR = L_VBI.MFST_NBR
                   AND VC.MFST_DT = L_VBI.MFST_DT AND VC.CNTNR_SEQ = L_VBI.CNTNR_SEQ
                   AND CT.CNTNR_TYPE_CD = VC.CNTNR_TYPE_CD"""
SPSS8806_SDI = r"""L_VBI.PORT_CD = SDI.MFST_PORT_CD AND L_VBI.MFST_TYPE = SDI.MFST_TYPE AND L_VBI.MFST_DT = SDI.MFST_DT
                                    AND L_VBI.MFST_NBR = SDI.MFST_NBR AND L_VBI.BL_SEQ = SDI.BL_SEQ
                                    AND L_VBI.ITEM_SEQ = SDI.ITEM_SEQ
                                    AND SDI.PORT_CD = SDO.PORT_CD AND SDI.SHPG_AGNT_NBR = SDO.SHPG_AGNT_NBR
                                    AND SDI.DO_NBR = SDO.DO_NBR AND SDI.DO_ISS_DT = SDO.DO_ISS_DT"""
SPSS8806_NO_DCLTN = r"""(NOT EXISTS (SELECT 1 FROM SEA_DLVY_ORDERS SDO, SEA_DLVY_ITEMS SDI
                                  WHERE """ + SPSS8806_SDI + r""")
                     OR EXISTS (SELECT 1 FROM SEA_DLVY_ORDERS SDO, SEA_DLVY_ITEMS SDI
                                 WHERE SDO.DCLTN_ISN IS NULL AND SDO.STATS_DCLTN_ISN IS NULL
                                    AND """ + SPSS8806_SDI + r"""))"""
SPSS8806_TEU = r"""SELECT SUM (DECODED) INTO %s FROM (
                SELECT DISTINCT VC.PORT_CD, VC.MFST_TYPE, VC.MFST_NBR, VC.MFST_DT, VC.CNTNR_SEQ,
                       DECODE (CT.TYPE_SIZE, 20, 1, 2) DECODED
                  FROM VSSL_BL_ITEMS L_VBI, VSSL_CNTNRS VC, CNTNR_TYPES CT, VSSL_MFSTS VM
                 WHERE """ + SPSS8806_VC + r"""
                   AND """ + SPSS8806_VM
SPSS8806 = dict(
    name='SPSS8806', folder='SPSS8806', file='SPSS8806.xml', date='2026-12-15',
    query='Q_CLRNCE_DT + Q_IMP_CNTNRS_AREA_NODCLTN / Q_IMP_CNTNRS_DEPOSIT_NODCLTN / Q_IMP_CNTNRS_TRANSHIP_NODCLTN / '
          'Q_IMP_CNTNRS_UNCLEARD + CF_DCLTN_STA_DESC + CS_* / CP_* / CF_CS_SUM1 / CF_ALL_CNTNRS + MODULE_NAME + CF_date + '
          'PORT_NAME',
    title='إحصائية بالمعاملات المفسوحة',
    caller='page 8806 through SPSS8806.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS8806/spss8806_body.sql).',
    params=[('P_CURR_PORT_CD', 'الجمرك (:PORT في الفورم)'),
            ('START_DT', "من تاريخ التفريغ 'YYYY-MM-MI' (لـ P_DATE_SELECT = 2 بس)"),
            ('END_DT', "إلى تاريخ التفريغ 'YYYY-MM-MI' (إجباري)"),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير'),
            ('P_DATE_SELECT', '1 = حتى تاريخ END_DT / 2 = خلال الفترة START_DT .. END_DT'),
            ('P_PORT_TYPE', 'نوع الجمرك (بارامتر الموديول؛ 2 = بيانات جمرك 30 - AfterPForm)')],
    notes=['الكويريز Q_CLRNCE_DT / Q_IMP_CNTNRS_AREA_NODCLTN / Q_IMP_CNTNRS_DEPOSIT_NODCLTN / Q_IMP_CNTNRS_TRANSHIP_NODCLTN / '
           'Q_IMP_CNTNRS_UNCLEARD زي الـ RDF (أيام التفريغ VSSL_MFSTS.UNLD_DT للمانيفستات الواردة MFST_TYPE 1).',
           'AfterPForm: P_PORT_TYPE = 2 -> البيانات من جمرك 30 واسم الجمرك المختار في العنوان (spec D3).',
           'أعمدة الحالات = DECODE (DCLTN_STA_CD, 1,3,4,5,6,7 / 999) من DCLTN_STATUS نوع 1، و 999 (أخرى) دايماً (spec D4).',
           'الفترة: لآخر ثانية في يوم النهاية (spec D5).'],
    decls=impr.PORT_NAME_TRIGGER_DECL,
    layout=['Layout of SPSS8806.rdf (main section, right to left):',
            '  margin : port name (V_PORT_NAME_SEC1), title MODULE_NAME + CF_date, footer رقم التقرير / التاريخ هـ / م + page',
            '  G_CLRNC_DT5: التاريخ | عدد الحاويات النمطية التي لم يطبع لها بيان (الساحة / الإيداع / مسافنة) | '
            'عدد الحاويات النمطية المطبوع لها بيان استيراد ولم تفسح (وارد: عمود لكل حالة CF_DCLTN_STA_DESC, across)',
            '  الـمـجـمـــــوع CS_1..CS_3 + CP_*; إجمالي لكل نوع CF_CS_SUM1 / CS_TOTAL_CPS; إجمالي كلي للحاويات بالجمرك CF_ALL_CNTNRS'],
    formulas=impr.PORT_NAME_TRIGGER,
    vars=r"""        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_start_dt             DATE := TO_DATE (P_PARAMETER2, 'YYYY-MM-MI');
        v_end_dt               DATE := TO_DATE (P_PARAMETER3, 'YYYY-MM-MI');
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER4;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER5;
        v_p_date_select        VARCHAR2 (10) := NVL (TRIM (P_PARAMETER6), '1');
        v_p_port_type          VARCHAR2 (10) := TRIM (P_PARAMETER7);
        v_end_last             DATE := TO_DATE (P_PARAMETER3, 'YYYY-MM-MI') + 1 - 1 / 86400;   -- spec D5
        v_data_port_cd         VARCHAR2 (100);   -- AfterPForm: P_PORT_TYPE 2 -> 30
        v_port_name            VARCHAR2 (100);   -- PORT_NAME / V_PORT_NAME_SEC1
        v_title                VARCHAR2 (250);   -- CF_date
        TYPE t_num IS TABLE OF NUMBER INDEX BY PLS_INTEGER;
        TYPE t_txt IS TABLE OF VARCHAR2 (200) INDEX BY PLS_INTEGER;
        v_codes                t_num;   -- columns of G_TYPE_NAME (DCLTN_STA_CD4)
        v_descs                t_txt;   -- CF_DCLTN_STA_DESC
        v_cp                   t_num;   -- CP_1 / CP_3..CP_7 / CP_999 by position
        v_day                  t_num;   -- CNTNR_COUNT4 of the day by position
        v_area NUMBER; v_deposit NUMBER; v_tranship NUMBER;   -- CS_IMP_CNTNRS_AREA / DEPOSIT / TRANSHIP
        s_area NUMBER := 0; s_deposit NUMBER := 0; s_tranship NUMBER := 0;   -- CS_1 CS_2 CS_3
        s_total_cps NUMBER := 0;   -- CS_TOTAL_CPS
        v_row                  VARCHAR2 (32767);
""",
    init=r"""
        -- AfterPForm
        v_data_port_cd := CASE WHEN v_p_port_type = '2' THEN '30' ELSE v_p_curr_port_cd END;
        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        IF v_p_date_select = '1' THEN
            v_start_dt := NULL;   -- START_DT invisible in the form
        END IF;
        -- MODULE_NAMEFormula: START_DT <> END_DT -> name; else name || ' بتاريخ ' || START_DT (NULL compare -> else)
        IF NOT (v_start_dt <> v_end_dt) OR v_start_dt IS NULL THEN
            v_p_module_name := v_p_module_name || ' بتاريخ ' || TO_CHAR (v_start_dt, 'MI-MM-RRRR');
        END IF;
        IF v_p_date_select = '2' THEN   -- CF_dateFormula
            v_title := ' خلال الفترة من : ' || TO_CHAR (v_start_dt, 'MI-MM-RRRR') || ' إلى: ' || TO_CHAR (v_end_dt, 'MI-MM-RRRR');
        ELSE
            v_title := ' حتى تاريخ : ' || TO_CHAR (v_end_dt, 'MI-MM-RRRR');
        END IF;
        -- G_TYPE_NAME columns: the DCLTN_STATUS rows of the UNION in Q_IMP_CNTNRS_UNCLEARD (+ 999 أخرى - spec D4)
        FOR c IN (SELECT DISTINCT DECODE (DS.DCLTN_STA_CD, 1, 1, 3, 3, 4, 4, 5, 5, 6, 6, 7, 7, 999) DCLTN_STA_CD4
                    FROM DCLTN_STATUS DS
                   WHERE DS.DCLTN_TYPE_CD = 1
                  UNION
                  SELECT 999 FROM DUAL
                   ORDER BY 1)
        LOOP
            v_codes (v_codes.COUNT + 1) := c.DCLTN_STA_CD4;
            v_cp (v_codes.COUNT) := 0;
            BEGIN   -- CF_DCLTN_STA_DESCFormula
                SELECT DCLTN_STA_DESC INTO v_descs (v_codes.COUNT)
                  FROM DCLTN_STATUS
                 WHERE DCLTN_TYPE_CD = 1 AND DCLTN_STA_CD = c.DCLTN_STA_CD4;
            EXCEPTION
                WHEN OTHERS THEN
                    v_descs (v_codes.COUNT) := 'أخرى';
            END;
        END LOOP;
""",
    header=impr.standard_header(subtitle='v_title'),
    data=r"""
        v_row := '<table class="data" dir="rtl"><thead><tr><th rowspan="3">التاريخ</th>'
                 || '<th colspan="3" rowspan="2">عدد الحاويات النمطية التي لم يطبع لها بيان</th>'
                 || '<th colspan="' || v_codes.COUNT || '">عدد الحاويات النمطية المطبوع لها بيان استيراد ولم تفسح</th></tr>'
                 || '<tr><th colspan="' || v_codes.COUNT || '">وارد</th></tr>'
                 || '<tr><th>الساحة</th><th>الإيداع</th><th>مسافنة</th>';
        FOR i IN 1 .. v_codes.COUNT LOOP
            v_row := v_row || '<th>' || APEX_ESCAPE.HTML (v_descs (i)) || '</th>';
        END LOOP;
        dbms_lob.append (retVal, v_row || '</tr></thead><tbody>');
        -- G_CLRNC_DT5 = Q_CLRNCE_DT
        FOR d IN (SELECT DISTINCT VM.UNLD_DT UNLD_DT0
                    FROM VSSL_MFSTS VM
                   WHERE VM.PORT_CD = v_data_port_cd
                     AND ((VM.UNLD_DT <= v_end_last AND v_p_date_select = '1')
                          OR (VM.UNLD_DT BETWEEN v_start_dt AND v_end_last AND v_p_date_select = '2'))
                     AND VM.MFST_TYPE = 1
                   ORDER BY VM.UNLD_DT)
        LOOP
            -- Q_IMP_CNTNRS_AREA_NODCLTN (yard 0 without a printed declaration, transshipment area 4 without TRNST_SHPMNTS)
            """ + SPSS8806_TEU % 'v_area' + r"""
                   AND VC.STRG_LOC_CD IN (0, 4)
                   AND ((VC.STRG_LOC_CD = 0 AND """ + SPSS8806_NO_DCLTN + r""")
                        OR (VC.STRG_LOC_CD = 4
                            AND NOT EXISTS (SELECT 1 FROM TRNST_SHPMNTS TS
                                             WHERE TS.SDP_PORT_CD = L_VBI.PORT_CD AND TS.VSSL_MFST_TYPE = L_VBI.MFST_TYPE
                                               AND TS.VSSL_MFST_NBR = L_VBI.MFST_NBR AND TS.VSSL_MFST_DT = L_VBI.MFST_DT
                                               AND TS.VSSL_BL_SEQ = L_VBI.BL_SEQ AND TS.VSSL_ITEM_SEQ = L_VBI.ITEM_SEQ))));
            -- Q_IMP_CNTNRS_DEPOSIT_NODCLTN (deposit 1 / 2 without a printed declaration)
            """ + SPSS8806_TEU % 'v_deposit' + r"""
                   AND VC.STRG_LOC_CD IN (1, 2)
                   AND """ + SPSS8806_NO_DCLTN + r""");
            -- Q_IMP_CNTNRS_TRANSHIP_NODCLTN (3 / 5 without TRANSHP_ITEMS)
            """ + SPSS8806_TEU % 'v_tranship' + r"""
                   AND VC.STRG_LOC_CD IN (3, 5)
                   AND NOT EXISTS (SELECT 1 FROM TRANSHP_ITEMS TI
                                    WHERE TI.PORT_CD = L_VBI.PORT_CD AND TI.MFST_TYPE = L_VBI.MFST_TYPE
                                      AND TI.MFST_NBR = L_VBI.MFST_NBR AND TI.MFST_DT = L_VBI.MFST_DT
                                      AND TI.BL_SEQ = L_VBI.BL_SEQ AND TI.ITEM_SEQ = L_VBI.ITEM_SEQ));
            v_area := NVL (v_area, 0); v_deposit := NVL (v_deposit, 0); v_tranship := NVL (v_tranship, 0);
            s_area := s_area + v_area; s_deposit := s_deposit + v_deposit; s_tranship := s_tranship + v_tranship;
            FOR i IN 1 .. v_codes.COUNT LOOP
                v_day (i) := 0;
            END LOOP;
            -- Q_IMP_CNTNRS_UNCLEARD (printed declaration DCLTN_TYPE_CD 1 / 2, not cleared, status not 9 / 12)
            FOR u IN (SELECT DECODE (DCLTN_STA_CD4, 1, 1, 3, 3, 4, 4, 5, 5, 6, 6, 7, 7, 999) DCLTN_STA_CD4,
                             SUM (DECODED) CNTNR_COUNT4
                        FROM (SELECT DISTINCT DCLTN.DCLTN_STA_CD DCLTN_STA_CD4, VC.PORT_CD, VC.MFST_TYPE, VC.MFST_NBR,
                                     VC.MFST_DT, VC.CNTNR_SEQ, DECODE (CT.TYPE_SIZE, 20, 1, 2) DECODED
                                FROM SEA_DLVY_ORDERS SDO, SEA_DLVY_ITEMS SDI, VSSL_BL_ITEMS L_VBI, VSSL_CNTNRS VC,
                                     DECLARATIONS DCLTN, CNTNR_TYPES CT, VSSL_MFSTS VM
                               WHERE """ + SPSS8806_VM + r"""
                                 AND DCLTN.DCLTN_STA_CD NOT IN (9, 12)
                                 AND (DCLTN.DCLTN_TYPE_CD IN (1, 2) AND DCLTN.CLRNC_DT IS NULL)
                                 AND SDO.PORT_CD = DCLTN.PORT_CD AND SDO.DCLTN_ISN = DCLTN.DCLTN_ISN
                                 AND """ + SPSS8806_SDI + r"""
                                 AND """ + SPSS8806_VC + r""")
                       GROUP BY DECODE (DCLTN_STA_CD4, 1, 1, 3, 3, 4, 4, 5, 5, 6, 6, 7, 7, 999))
            LOOP
                FOR i IN 1 .. v_codes.COUNT LOOP
                    IF v_codes (i) = u.DCLTN_STA_CD4 THEN
                        v_day (i) := v_day (i) + NVL (u.CNTNR_COUNT4, 0);
                    END IF;
                END LOOP;
            END LOOP;
            v_row := '<tr>' || HTML_CELL (TO_CHAR (d.UNLD_DT0, 'MI-MM-RRRR'))
                     || HTML_CELL (v_area) || HTML_CELL (v_deposit) || HTML_CELL (v_tranship);
            FOR i IN 1 .. v_codes.COUNT LOOP   -- CF_1: CP_<status> += CNTNR_COUNT4
                v_cp (i) := v_cp (i) + v_day (i);
                s_total_cps := s_total_cps + v_day (i);
                v_row := v_row || HTML_CELL (v_day (i));
            END LOOP;
            dbms_lob.append (retVal, v_row || '</tr>');
        END LOOP;
        -- الـمـجـمـــــوع: CS_1 CS_2 CS_3 | CP_*
        v_row := '<tr style="font-weight:bold;"><td>الـمـجـمـــــوع</td>'
                 || HTML_CELL (s_area) || HTML_CELL (s_deposit) || HTML_CELL (s_tranship);
        FOR i IN 1 .. v_codes.COUNT LOOP
            v_row := v_row || HTML_CELL (v_cp (i));
        END LOOP;
        dbms_lob.append (retVal, v_row || '</tr>'
                                 -- إجمالي لكل نوع: CF_CS_SUM1 = CS_1 + CS_2 + CS_3 | CS_TOTAL_CPS
                                 || '<tr style="font-weight:bold;"><td>إجمالي لكل نوع</td>'
                                 || '<td colspan="3">' || APEX_ESCAPE.HTML (s_area + s_deposit + s_tranship) || '</td>'
                                 || '<td colspan="' || v_codes.COUNT || '">' || APEX_ESCAPE.HTML (s_total_cps) || '</td></tr>'
                                 -- إجمالي كلي للحاويات بالجمرك: CF_ALL_CNTNRS
                                 || '<tr style="font-weight:bold;"><td>إجمالي كلي للحاويات بالجمرك</td>'
                                 || '<td colspan="' || (3 + v_codes.COUNT) || '">'
                                 || APEX_ESCAPE.HTML (s_area + s_deposit + s_tranship + s_total_cps) || '</td></tr>'
                                 || '</tbody></table>');
""")

# ----------------------------------------------------------------------------- SPSS8808
# 16 queries of SPSS8808.rdf (Q_MFST_COUNT / Q_CNTNR_COUNT / Q_ITEM_SUM / Q_WGT_SUM x TYPE1 / TYPE2 / TYPE4 / TYPE5):
# the t2 part of each (grouped values of a day); the t1 day list is the row loop of the ARD (spec D3).
SPSS8808_VBI = r"""VM.PORT_CD = VBI.PORT_CD AND VM.MFST_TYPE = VBI.MFST_TYPE AND VM.MFST_NBR = VBI.MFST_NBR
                             AND VM.MFST_DT = VBI.MFST_DT"""
SPSS8808_VC = r"""VBI.PORT_CD = VC.PORT_CD AND VBI.MFST_TYPE = VC.MFST_TYPE AND VBI.MFST_NBR = VC.MFST_NBR
                             AND VBI.MFST_DT = VC.MFST_DT AND VBI.CNTNR_SEQ = VC.CNTNR_SEQ
                             AND VC.CNTNR_TYPE_CD = CT.CNTNR_TYPE_CD"""
SPSS8808_LP = r"""LP.PORT_CD = VM.PORT_CD AND LP.MFST_TYPE = VM.MFST_TYPE AND LP.MFST_NBR = VM.MFST_NBR
                             AND LP.MFST_DT = VM.MFST_DT AND LP.PORT_CD = TRI.PORT_CD AND LP.PERMIT_NBR = TRI.PERMIT_NBR
                             AND LP.PERMIT_DT = TRI.PERMIT_DT AND TRI.PORT_CD = VBI.PORT_CD AND TRI.MFST_TYPE = VBI.MFST_TYPE
                             AND TRI.MFST_NBR = VBI.MFST_NBR AND TRI.MFST_DT = VBI.MFST_DT AND TRI.BL_SEQ = VBI.BL_SEQ
                             AND TRI.ITEM_SEQ = VBI.ITEM_SEQ"""
SPSS8808_PERIOD = 'BETWEEN v_start_dt AND v_end_dt'   # as the RDF (spec D4)


def spss8808_load(metric, value, group_col, frm, where):
    """one RDF query (t2 part) into v_val ('<metric>:<YYYY-MM-MI>')"""
    return (r"""
        FOR r IN (SELECT TO_CHAR (%(g)s, 'YYYY-MM-MI') DAY_KEY, %(v)s VAL
                    FROM %(f)s
                   WHERE %(w)s
                   GROUP BY TO_CHAR (%(g)s, 'YYYY-MM-MI'))
        LOOP
            v_val ('%(m)s:' || r.DAY_KEY) := NVL (r.VAL, 0);
        END LOOP;""" % dict(g=group_col, v=value, f=frm, w=where, m=metric))


def spss8808_cntnr(date_col, frm, where):
    return ('(SELECT DISTINCT VM.%s, VBI.PORT_CD, VBI.MFST_TYPE, VBI.MFST_NBR, VBI.MFST_DT, VBI.CNTNR_SEQ,\n'
            '                                 DECODE (CT.TYPE_SIZE, 20, 1, 2) CT_TYPE\n'
            '                            FROM %s\n                           WHERE %s)' % (date_col, frm, where))


SPSS8808_LOADS = ''.join([
    '\n        -- Q_MFST_COUNT_TYPE1 / TYPE4 / TYPE2 / TYPE5',
    spss8808_load('MFST1', 'COUNT (*)', 'ARRVL_DT', 'VSSL_MFSTS', 'ARRVL_DT %s AND MFST_TYPE = 1' % SPSS8808_PERIOD),
    spss8808_load('MFST4', 'COUNT (*)', 'ARRVL_DT', 'VSSL_MFSTS', 'ARRVL_DT %s AND MFST_TYPE = 4' % SPSS8808_PERIOD),
    spss8808_load('MFST2', 'COUNT (*)', 'DPTR_DT', 'VSSL_MFSTS', 'DPTR_DT %s AND MFST_TYPE = 2' % SPSS8808_PERIOD),
    # RDF: period on ARRVL_DT, grouped by DPTR_DT (spec D5)
    spss8808_load('MFST5', 'COUNT (*)', 'DPTR_DT', 'VSSL_MFSTS', 'ARRVL_DT %s AND MFST_TYPE = 5' % SPSS8808_PERIOD),
    '\n        -- Q_CNTNR_COUNT_TYPE1 / TYPE4 / TYPE2 / TYPE5 (DISTINCT container, 20 feet = 1 else 2)',
    spss8808_load('CNTNR1', 'SUM (CT_TYPE)', 'ARRVL_DT', spss8808_cntnr('ARRVL_DT',
                  'VSSL_MFSTS VM, VSSL_BL_ITEMS VBI, VSSL_CNTNRS VC, CNTNR_TYPES CT',
                  SPSS8808_VBI + '\n                             AND ' + SPSS8808_VC +
                  '\n                             AND VBI.STRG_LOC_CD = 0 AND VM.ARRVL_DT %s AND VM.MFST_TYPE = 1' % SPSS8808_PERIOD),
                  'ARRVL_DT IS NOT NULL'),
    spss8808_load('CNTNR4', 'SUM (CT_TYPE)', 'ARRVL_DT', spss8808_cntnr('ARRVL_DT',
                  'VSSL_MFSTS VM, VSSL_BL_ITEMS VBI, VSSL_CNTNRS VC, CNTNR_TYPES CT',
                  SPSS8808_VBI + '\n                             AND ' + SPSS8808_VC +
                  '\n                             AND VBI.STRG_LOC_CD IN (3, 5) AND VM.ARRVL_DT %s AND VM.MFST_TYPE = 1' % SPSS8808_PERIOD),
                  'ARRVL_DT IS NOT NULL'),
    spss8808_load('CNTNR2', 'SUM (CT_TYPE)', 'DPTR_DT', spss8808_cntnr('DPTR_DT',
                  'VSSL_MFSTS VM, VSSL_BL_ITEMS VBI, VSSL_CNTNRS VC, CNTNR_TYPES CT',
                  SPSS8808_VBI + '\n                             AND ' + SPSS8808_VC +
                  '\n                             AND VM.DPTR_DT %s AND VM.MFST_TYPE = 2' % SPSS8808_PERIOD),
                  'DPTR_DT IS NOT NULL'),
    spss8808_load('CNTNR5', 'SUM (CT_TYPE)', 'DPTR_DT', spss8808_cntnr('DPTR_DT',
                  'VSSL_MFSTS VM, VSSL_BL_ITEMS VBI, VSSL_CNTNRS VC, CNTNR_TYPES CT, TRANSHP_ITEMS TRI, LOAD_PERMITS LP',
                  SPSS8808_LP + '\n                             AND ' + SPSS8808_VC +
                  '\n                             AND VM.DPTR_DT %s AND VM.MFST_TYPE IN (2, 5)' % SPSS8808_PERIOD),
                  'DPTR_DT IS NOT NULL'),
    '\n        -- Q_ITEM_SUM_TYPE1 / TYPE4 / TYPE2 / TYPE5 (general cargo: items without a container, tons)',
    spss8808_load('ITEM1', 'SUM (ACTL_WGT) / 1000', 'ARRVL_DT', 'VSSL_MFSTS VM, VSSL_BL_ITEMS VBI',
                  SPSS8808_VBI + '\n                     AND VBI.CNTNR_SEQ IS NULL AND VBI.STRG_LOC_CD = 0'
                  ' AND ARRVL_DT %s AND VM.MFST_TYPE = 1' % SPSS8808_PERIOD),
    spss8808_load('ITEM4', 'SUM (ACTL_WGT) / 1000', 'ARRVL_DT', 'VSSL_MFSTS VM, VSSL_BL_ITEMS VBI',
                  SPSS8808_VBI + '\n                     AND VBI.CNTNR_SEQ IS NULL AND VBI.STRG_LOC_CD IN (3, 5)'
                  ' AND ARRVL_DT %s AND VM.MFST_TYPE = 1' % SPSS8808_PERIOD),
    spss8808_load('ITEM2', 'SUM (ACTL_WGT) / 1000', 'DPTR_DT', 'VSSL_MFSTS VM, VSSL_BL_ITEMS VBI',
                  SPSS8808_VBI + '\n                     AND VBI.CNTNR_SEQ IS NULL AND DPTR_DT %s AND VM.MFST_TYPE = 2' % SPSS8808_PERIOD),
    spss8808_load('ITEM5', 'SUM (ACTL_WGT) / 1000', 'DPTR_DT',
                  'VSSL_MFSTS VM, VSSL_BL_ITEMS VBI, TRANSHP_ITEMS TRI, LOAD_PERMITS LP',
                  SPSS8808_LP + '\n                     AND VBI.CNTNR_SEQ IS NULL AND DPTR_DT %s AND VM.MFST_TYPE IN (2, 5)' % SPSS8808_PERIOD),
    '\n        -- Q_WGT_SUM_TYPE1 / TYPE4 / TYPE2 / TYPE5 (all items, tons)',
    spss8808_load('WGT1', 'SUM (ACTL_WGT) / 1000', 'ARRVL_DT', 'VSSL_MFSTS VM, VSSL_BL_ITEMS VBI',
                  SPSS8808_VBI + '\n                     AND VBI.STRG_LOC_CD = 0 AND ARRVL_DT %s AND VM.MFST_TYPE = 1' % SPSS8808_PERIOD),
    spss8808_load('WGT4', 'SUM (ACTL_WGT) / 1000', 'ARRVL_DT', 'VSSL_MFSTS VM, VSSL_BL_ITEMS VBI',
                  SPSS8808_VBI + '\n                     AND VBI.STRG_LOC_CD IN (3, 5) AND ARRVL_DT %s AND VM.MFST_TYPE = 1' % SPSS8808_PERIOD),
    spss8808_load('WGT2', 'SUM (ACTL_WGT) / 1000', 'DPTR_DT', 'VSSL_MFSTS VM, VSSL_BL_ITEMS VBI',
                  SPSS8808_VBI + '\n                     AND DPTR_DT %s AND VM.MFST_TYPE = 2' % SPSS8808_PERIOD),
    spss8808_load('WGT5', 'SUM (ACTL_WGT) / 1000', 'DPTR_DT',
                  'VSSL_MFSTS VM, VSSL_BL_ITEMS VBI, TRANSHP_ITEMS TRI, LOAD_PERMITS LP',
                  SPSS8808_LP + '\n                     AND DPTR_DT %s AND VM.MFST_TYPE IN (2, 5)' % SPSS8808_PERIOD),
])
SPSS8808_GROUPS = [('1', 'الوارد'), ('2', 'الصادر'), ('4', 'مسافنة وارد'), ('5', 'مسافنة صادر')]   # layout B_1..B_4
SPSS8808_METRICS = [('MFST', 'عدد مانفيست', False), ('CNTNR', 'عدد الحاويات', False),
                    ('ITEM', 'وزن البضائع العامة (طن)', True), ('WGT', 'الوزن  (طن)', True)]
SPSS8808_KEYS = ['%s%s' % (m, g) for g, _ in SPSS8808_GROUPS for m, _, _ in SPSS8808_METRICS]
SPSS8808_ROW = '\n'.join(
    "            v_row := v_row || HTML_CELL (%s);   -- F_%s\n"
    "            v_sum ('%s') := v_sum ('%s') + DAY_VALUE ('%s', v_key);"
    % ("TO_CHAR (DAY_VALUE ('%s', v_key), 'FM99999999999990D000')" % k if w else "DAY_VALUE ('%s', v_key)" % k,
       {'MFST': 'MFST_COUNT_TYPE', 'CNTNR': 'CNTNR_COUNT_TYPE', 'ITEM': 'ITEM_SUM_TYPE', 'WGT': 'WGT_SUM_TYPE'}[m] + g,
       k, k, k)
    for g, _ in SPSS8808_GROUPS for m, _, w in SPSS8808_METRICS for k in ['%s%s' % (m, g)])
SPSS8808_TOTAL = '\n'.join(
    "        v_row := v_row || HTML_CELL (%s);   -- CS_%s"
    % ("TO_CHAR (v_sum ('%s%s'), 'FM99999999999990D000')" % (m, g) if w else "v_sum ('%s%s')" % (m, g),
       {'MFST': 'MFST_COUNT_TYPE', 'CNTNR': 'CNTNR_COUNT_TYPE', 'ITEM': 'ITEM_SUM_TYPE', 'WGT': 'WGT_SUM_TYPE'}[m] + g)
    for g, _ in SPSS8808_GROUPS for m, _, w in SPSS8808_METRICS)
SPSS8808_DECL = impr.PORT_NAME_TRIGGER_DECL + "    FUNCTION R_1FormatTrigger (P_DAY DATE) RETURN BOOLEAN;\n"
SPSS8808_FORMULAS = impr.PORT_NAME_TRIGGER + r"""
    -- R_1FormatTrigger .. R_16FormatTrigger من الـ RDF (نفس الكود لكل عمود ونفس التاريخ): يوم 30 بيظهر بس لو الشهر 30 يوم
    FUNCTION R_1FormatTrigger (P_DAY DATE) RETURN BOOLEAN IS
    	DD_NUM NUMBER;
    	MM_NUM NUMBER;
    	YYYY_NUM NUMBER;
    	STRT_DT DATE;
    	END_DT DATE;
    	GREG_STRT_DT DATE;
    	GREG_END_DT DATE;
    BEGIN
      DD_NUM := TO_NUMBER(TO_CHAR(P_DAY,'DD'));
      IF DD_NUM < 30 THEN
      	RETURN TRUE;
      ELSIF DD_NUM > 30 THEN
      	RETURN FALSE;
      ELSE
      	MM_NUM := TO_NUMBER(TO_CHAR(P_DAY,'MM'));
      	YYYY_NUM := TO_NUMBER(TO_CHAR(P_DAY,'YYYY'));
      	STRT_DT := TO_DATE('01'||TO_CHAR(MM_NUM,'00')||TO_CHAR(YYYY_NUM,'0000'),'DDMMYYYY');
      	IF MM_NUM < 12 THEN
      		MM_NUM := MM_NUM + 1;
      	ELSE
      		MM_NUM := 1;
      		YYYY_NUM := YYYY_NUM + 1;
      	END IF;
      	END_DT := TO_DATE('01'||TO_CHAR(MM_NUM,'00')||TO_CHAR(YYYY_NUM,'0000'),'DDMMYYYY');
      	SELECT GREG_DATE INTO GREG_STRT_DT
      	FROM GREG_HIJ_DATES
      	WHERE HIJ_DATE = STRT_DT;
      	SELECT GREG_DATE INTO GREG_END_DT
      	FROM GREG_HIJ_DATES
      	WHERE HIJ_DATE = END_DT;
      	IF GREG_END_DT - GREG_STRT_DT = 30 THEN
      		RETURN TRUE;
      	ELSE
      		RETURN FALSE;
      	END IF;
      END IF;
    EXCEPTION
      WHEN OTHERS THEN
      	RETURN FALSE;
    END R_1FormatTrigger;
"""
SPSS8808 = dict(
    name='SPSS8808', folder='SPSS8808', file='spss8808.xml', date='2026-12-15',
    query='Q_MFST_COUNT_TYPE1/4/2/5 + Q_CNTNR_COUNT_TYPE1/4/2/5 + Q_ITEM_SUM_TYPE1/4/2/5 + Q_WGT_SUM_TYPE1/4/2/5 + '
          'CS_* + V_NAME + R_1..R_16 FormatTrigger + V_PORT_NAME_SEC1',
    title='إحصائية يومية بالمانيفستات والحاويات والأوزان',
    caller='page 8808 through SPSS8808.PRINT_CHECK_VAL (ardpdf link; plsql/SPSS8808/spss8808_body.sql).',
    params=[('P_CURR_PORT_CD', "الجمرك (الفورم بيبعته باسم 'P_CURR_PORT_CD ' بمسافة؛ للعنوان بس - spec D2)"),
            ('START_DT', "من تاريخ 'YYYY-MM-MI' (إجباري)"),
            ('END_DT', "إلى تاريخ 'YYYY-MM-MI' (إجباري)"),
            ('P_MODULE_NAME', 'عنوان التقرير'),
            ('P_REPORT_NO', 'رقم التقرير')],
    notes=['الـ 16 كويري زي الـ RDF (الجزء t2 المجمّع باليوم)؛ قايمة الأيام t1 (ADD_HIJ_DAYS من START_DT لحد END_DT) = لوب '
           'الصفوف، وكل قيمة بتتقري من v_val باليوم (spec D3).',
           'الـ RDF مافيهوش فلتر جمرك: كل الجمارك، واسم الجمرك في العنوان بس (spec D2).',
           'الفترة BETWEEN START_DT AND END_DT زي الـ RDF (spec D4). Q_MFST_COUNT_TYPE5 بيفلتر بـ ARRVL_DT ويجمّع بـ DPTR_DT زي '
           'الـ RDF (spec D5).',
           'R_1..R_16 FormatTrigger: يوم 30 مش بيظهر لو الشهر 29 يوم. V_NAME = الفترة تحت العنوان. CS_* = سطر المجموع.'],
    decls=SPSS8808_DECL,
    layout=['Layout of SPSS8808.rdf (main section landscape, right to left):',
            '  margin : المملكة العربية السعودية / وزارة المالية / مصلحة الجمارك / port name (V_PORT_NAME_SEC1),',
            '           title P_MODULE_NAME + V_NAME (period), footer رقم التقرير / تاريخه هـ / م + page',
            '  heading: التاريخ | ' + ' | '.join(g for _, g in SPSS8808_GROUPS) + ' (each: ' +
            ', '.join(t for _, t, _ in SPSS8808_METRICS) + ')',
            '  row per day (F_DATE) + المجموع CS_*'],
    formulas=SPSS8808_FORMULAS,
    vars=r"""        v_p_curr_port_cd       VARCHAR2 (100) := TRIM (P_PARAMETER1);
        v_start_dt             DATE := TO_DATE (P_PARAMETER2, 'YYYY-MM-MI');
        v_end_dt               DATE := TO_DATE (P_PARAMETER3, 'YYYY-MM-MI');
        v_p_module_name        VARCHAR2 (4000) := P_PARAMETER4;
        v_p_report_no          VARCHAR2 (4000) := P_PARAMETER5;
        v_port_name            VARCHAR2 (100);   -- V_PORT_NAME_SEC1
        v_title                VARCHAR2 (250);   -- V_NAME
        TYPE t_map IS TABLE OF NUMBER INDEX BY VARCHAR2 (40);
        v_val                  t_map;            -- '<metric>:<YYYY-MM-MI>' -> t2 value of the day
        v_sum                  t_map;            -- CS_* by metric
        v_days                 NUMBER;
        v_day                  DATE;
        v_key                  VARCHAR2 (10);
        v_row                  VARCHAR2 (32767);
        -- NVL (t2.<value>, 0) of the outer join t1 = t2 (+)
        FUNCTION DAY_VALUE (P_METRIC VARCHAR2, P_KEY VARCHAR2) RETURN NUMBER IS
        BEGIN
            IF v_val.EXISTS (P_METRIC || ':' || P_KEY) THEN
                RETURN v_val (P_METRIC || ':' || P_KEY);
            END IF;
            RETURN 0;
        END DAY_VALUE;
""",
    init=r"""
        v_port_name := V_PORT_NAME_SEC1FormatTrigger (v_p_curr_port_cd);
        IF v_start_dt IS NOT NULL THEN   -- V_NAMEFormula
            v_title := ' فى خلال الفترة من تاريخ ' || TO_CHAR (v_start_dt, 'MI-MM-YYYY') || '  الى تاريخ ' || TO_CHAR (v_end_dt, 'MI-MM-YYYY');
        END IF;
""" + ''.join("        v_sum ('%s') := 0;\n" % k for k in SPSS8808_KEYS) + SPSS8808_LOADS + '\n',
    header=impr.standard_header(subtitle='v_title'),
    data=r"""
        dbms_lob.append (retVal, '<table class="data" dir="rtl"><thead><tr><th rowspan="2">التاريخ</th>"""
         + ''.join('<th colspan="4">%s</th>' % g for _, g in SPSS8808_GROUPS) + '</tr><tr>'
         + ''.join('<th>%s</th>' % t for _ in SPSS8808_GROUPS for _, t, _ in SPSS8808_METRICS) + r"""</tr></thead><tbody>');
        -- t1 of every RDF query: the Hijri days START_DT .. END_DT (ROWNUM <= HIJ_DATE_DIFF_IN_DAYS + 1)
        v_days := LIB_USR.HIJDATE_DB.HIJ_DATE_DIFF_IN_DAYS (v_start_dt, v_end_dt) + 1;
        FOR i IN 1 .. NVL (v_days, 0) LOOP
            v_day := LIB_USR.HIJDATE_DB.ADD_HIJ_DAYS (v_start_dt, i - 1);
            IF R_1FormatTrigger (v_day) THEN
                v_key := TO_CHAR (v_day, 'YYYY-MM-MI');
                v_row := '<tr>' || HTML_CELL (TO_CHAR (v_day, 'MI-MM-YYYY'));   -- F_DATE
""" + SPSS8808_ROW + r"""
                dbms_lob.append (retVal, v_row || '</tr>');
            END IF;
        END LOOP;
        -- المجموع: CS_* (sum of the shown rows' sources, reset report)
        v_row := '<tr style="font-weight:bold;"><td>المجموع</td>';
""" + SPSS8808_TOTAL + r"""
        dbms_lob.append (retVal, v_row || '</tr></tbody></table>');
""")


REPORTS = [SPSS8115, SPSS8116, SPSS8680, SPSS8809, SPSS8110, SPSS8120, SPSS8130, SPSS8140, SPSS8150, SPSS8160, SPSS8170, SPSS8180, SPSS8190, SPSS8191, SPSS8192, SPSS8193, SPSS8194, SPSS8195, SPSS8196, SPSS8198, SPSS8220, SPSS8230, SPSS8280, SPSS8240, SPSS8250, SPSS8260, SPSS8270, SPSS8304, SPSS8305, SPSS8306, SPSS8307, SPSS8308, SPSS8309, SPSS8311, SPSS8312, SPSS8313, SPSS8411, SPSS8412, SPSS8413, SPSS8414, SPSS8415, SPSS8416, SPSS8417, SPSS8421, SPSS8422, SPSS8423, SPSS8424, SPSS8425, SPSS8426, SPSS8427, SPSS8501, SPSS8610, SPSS8620, SPSS8650, SPSS8660, SPSS8670, SPSS8690, SPSS8801, SPSS8802, SPSS8803, SPSS8804, SPSS8805, SPSS8806, SPSS8808, SPSS6610, SPSS8956]


def fix_header(text, r):
    """the shared spec header names the IMPR folder / generator; date= of the report (default DATE); logo=False: the
    permits print on the letterhead (no ARD_LOGO)"""
    date = r.get('date', DATE)
    date_dmy = '-'.join(reversed(date.split('-')))
    if not r.get('logo', True):
        text = text.replace('Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB',
                            'Depends on HIJDATE_DB (no logo: the RDF margin has none)')
    return (text.replace('forms/IMPR/reports/%s' % r['file'], 'forms/SPSS/reports/%s' % r['file'])
                .replace('scripts/gen_ard_impr_reports.py', 'scripts/gen_ard_spss_reports.py')
                .replace("'%s'" % impr.DATE_DMY, "'%s'" % date_dmy)
                .replace('Created: %s' % impr.DATE, 'Created: %s' % date))


def main(names):
    for r in REPORTS:
        if names and r['name'] not in names:
            continue
        folder = os.path.join(ROOT, 'plsql', r['folder'])
        os.makedirs(folder, exist_ok=True)
        for part, text in (('spec', impr.spec(r)), ('body', impr.body(r))):
            path = os.path.join(folder, '%s_ARD_%s.sql' % (r['name'], part))
            with open(path, 'w', encoding='utf-8', newline='\n') as f:
                f.write(fix_header(text, r))
            print('wrote', os.path.relpath(path, ROOT))


if __name__ == '__main__':
    main(sys.argv[1:])
