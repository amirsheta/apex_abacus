# -*- coding: utf-8 -*-
"""
gen_ard_spss_reports.py - the SPSS Oracle Reports called by SPSS2110 (forms/SPSS/reports/*.xml) as ARD packages.

Pattern : as scripts/gen_ard_impr_reports.py (user decision 2026-11-25, Forms_to_APEX standard 13-c): ARD_<REPORT>
          (P_PARAMETER1..n) RETURN CLOB builds the report as HTML, the ARD server (ardpdf) makes the PDF. The shared
          pieces (spec header, styles, IMPR margin, grants) are imported from gen_ard_impr_reports.py; each report is
          written below by hand from its RDF (data model, formulas, layout). RDF formula columns keep their names and
          code (bind variables become parameters). Date parameters are text 'YYYY-MM-MI' (as DCLN3300_ARD).
Reports : called by the SPSS2110 functions through SPSS2110.CALL_FUNCTION (print_report: the report module of the
          function, SC_SYSTEM_OBJECTS.FUN_MODULE). The function -> report pairs come from the report contents (the SC
          data is not in the repository) - confirm them at UAT:
            PRINT_UNLOAD_PERMIT -> spss8115 (تصريح تفريغ: "ويسمح لها بالتفريغ", arrival date)
            PRINT_TRAVEL_PERMIT -> spss8116 (تصريح سفر: "ويسمح لها بالسفر", departure ports)
            PRINT_MNFST_DTLS    -> spss8680 (transshipped items of the load permits: the ADJ_FUNS condition)
          Parameters of the three (SPSS2110.CALL_FUNCTION sends them in this order): P_PORT_CD, P_MFST_TYPE, P_MFST_NBR,
          P_MFST_DT 'YYYY-MM-MI', P_CURR_PORT_CD, P_MODULE_NAME, P_REPORT_NO.
Writes  : plsql/SPSS2110/<REPORT>_ARD_spec.sql / <REPORT>_ARD_body.sql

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
VARS = r"""        v_p_port_cd            NUMBER := TO_NUMBER (P_PARAMETER1);
        v_p_mfst_type          NUMBER := TO_NUMBER (P_PARAMETER2);
        v_p_mfst_nbr           NUMBER := TO_NUMBER (P_PARAMETER3);
        v_p_mfst_dt            DATE := TO_DATE (P_PARAMETER4, 'YYYY-MM-MI');
        v_p_curr_port_cd       NUMBER := TO_NUMBER (P_PARAMETER5);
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
    FUNCTION DPTR_ROTSFormula (P_PORT_CD NUMBER, P_MFST_TYPE NUMBER, PORT_CD NUMBER, MFST_NBR NUMBER, MFST_DT DATE,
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

PERMIT_DECLS = ("    FUNCTION DPTR_ROTSFormula (P_PORT_CD NUMBER, P_MFST_TYPE NUMBER, PORT_CD NUMBER, MFST_NBR NUMBER,\n"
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
        caller=caller, params=PARAMS, notes=notes, decls=PERMIT_DECLS,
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
    CALLER % 'PRINT_UNLOAD_PERMIT')

SPSS8116 = permit_report(
    'SPSS8116', 'spss8116.xml', 'تصريح سفر باخرة', 'جهة المغادرة :', 'تم استكمال الإجراءات الجمركية ويسمح لها بالسفر',
    '',
    [('M_4', 'CF_3', 'عدد المركبات :'), ('M_3', 'CF_4', 'وزن السـايب :'), ('M_2', 'CF_5', 'عدد الحاويات الفارغة :'),
     ('M_1', 'CF_6', 'عدد المواشي :')],
    ('v_p_mfst_type <> 1',),
    ['الفلتر: TO_CHAR(VMF.MFST_DT,\'RRRR-MM-MI\') = TO_CHAR(:P_MFST_DT,\'RRRR-MM-MI\') زي الـ RDF.',
     'DPTR_DT بيتقرا في الكويري ومش بيطبع في الـ layout (زي الـ RDF).',
     'M_5FormatTrigger: إطار الأعداد كله بيتطبع بس لما نوع المانفيست مش 1 (وارد).'],
    CALLER % 'PRINT_TRAVEL_PERMIT')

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

REPORTS = [SPSS8115, SPSS8116, SPSS8680]


def fix_header(text, r):
    """the shared spec header names the IMPR folder / generator"""
    if r['name'] != 'SPSS8680':      # the permits print on the letterhead: no ARD_LOGO
        text = text.replace('Depends on ARD_LOGO (static file LOGO1.jpg, DEC-034) and HIJDATE_DB',
                            'Depends on HIJDATE_DB (no logo: the RDF margin has none)')
    return (text.replace('forms/IMPR/reports/%s' % r['file'], 'forms/SPSS/reports/%s' % r['file'])
                .replace('scripts/gen_ard_impr_reports.py', 'scripts/gen_ard_spss_reports.py')
                .replace("'%s'" % impr.DATE_DMY, "'%s'" % DATE_DMY)
                .replace('Created: %s' % impr.DATE, 'Created: %s' % DATE))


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
