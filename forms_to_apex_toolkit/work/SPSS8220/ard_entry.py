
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
