p='scripts/gen_apex_spss8415.py'; t=open(p,encoding='utf-8').read()
def R(a,b):
    global t; assert t.count(a)==1,a; t=t.replace(a,b)
R("""Form SPSS8415 (report parameter form of SPSS8415.rdf, the BLs and items unloaded more than N days ago by BL status, with
delivery order / declaration): control block CALLING_PARAMETERS (port - head office only -, BL status, days, manifest) +""",
"""Form SPSS8415 (report parameter form of SPSS8415.rdf, short report of the open BLs at customs: items of the BLs unloaded in
a Hijri period by BL status, with delivery order / declaration): control block CALLING_PARAMETERS (port - head office
only -, BL status, period, manifest, shipping agent, discharge contractor) +""")
R("Clone of gen_apex_spss8411.py (head-office port, BL status list) + the manifest Popup LOV of gen_apex_spss8304.py.",
  "Clone of gen_apex_spss8412.py + the Hijri period of gen_apex_spss8414.py + the agent Popup LOV of gen_apex_spss8411.py\n+ a discharge contractor Popup LOV (LOV_APX 045 LOV_ALL_PORT_CONTRACTORS).")
R("TITLE = 'تقرير البوالص التي مر على تفريغها أكثر من عدد أيام'   # P_MODULE_NAME of the XML = SPSS8411 text (spec D9)",
  "TITLE = 'تقرير مختصر عن البوالص المفتحات بالجمرك'   # P_MODULE_NAME of the XML")
R("""     'P_PORT_CD; :GLOBAL.MFST_NBR / MFST_DT = Additional Output; bound to P8415_P_PORT_CD / P8415_P_MFST_TYPE - own LOV)'),
]""","""     'P_PORT_CD; :GLOBAL.MFST_NBR / MFST_DT = Additional Output; bound to P8415_P_PORT_CD / P8415_P_MFST_TYPE - own LOV)'),
    ('SPSS8415_PORT_CONTRACTORS', lov_apx.call('LOV_ALL_PORT_CONTRACTORS'),
     [('D', 'رمز المتعهد', 'VARCHAR2'), ('PORT_CNTRCTR_ANAME', 'اسم الشركة', 'VARCHAR2')],
     'CALLING_PARAMETERS.PORT_CNTRCTR_CD.KEY-LISTVAL / P_LOV_PORT_CON -> LOV form LOV_PORT_CONTR (every PORT_CONTRACTORS '
     'row; :GLOBAL.PORT_CNTRCTR_ANAME = Additional Output)'),
]""")
R("REUSED_LOVS = ['LOV_SD_PORTS']","REUSED_LOVS = ['LOV_SD_PORTS', 'LOV_SHPG_AGNTS']")
a=t.index("    dict(name='P8415_P_UNLD_NBR'"); b=t.index("    dict(name='P8415_P_MFST_NBR'")
t=t[:a]+"""    dict(name='P8415_START_DT', kind='NATIVE_TEXT_FIELD', label='من تاريخ', maxlen=10, span=3, hijri=True,
         req_label=True,
         comment=S + "START_DT (Datetime10, Hijri calendar KEY-LISTVAL, HIJDATE.VALID_HIJ_DATE; required in CHECK_VAL)"),
    dict(name='P8415_END_DT', kind='NATIVE_TEXT_FIELD', label='إلى تاريخ', maxlen=10, span=3, hijri=True,
         req_label=True, newline=False,
         comment=S + "END_DT (Datetime10, Hijri calendar KEY-LISTVAL, HIJDATE.VALID_HIJ_DATE; required in CHECK_VAL)"),
"""+t[b:]
R("""         comment=S + 'P_MFST_DT (Datetime10, non-database; :GLOBAL.MFST_DT of the LOV form, Hijri text)'),
]""","""         comment=S + 'P_MFST_DT (Datetime10, non-database; :GLOBAL.MFST_DT of the LOV form, Hijri text)'),
    dict(name='P8415_SHIP_AGENT_NBR', kind='NATIVE_POPUP_LOV', label='وكيل الشحن', lov='LOV_SHPG_AGNTS', maxlen=10,
         span=3, outputs='AGNT_ARBC_NAME:P8415_SHMNT_AGNT_NAME',
         comment=S + 'SHIP_AGENT_NBR (Number, non-database; LOV_SPMT_AGNT / WHEN-VALIDATE-ITEM -> LOV form LOV_SHPG_AGNTS '
                     '(type 9, status 2) = Popup LOV, name = Additional Output)'),
    dict(name='P8415_SHMNT_AGNT_NAME', kind='NATIVE_DISPLAY_ONLY', label='اسم وكيل الشحن', span=9, newline=False,
         comment=S + 'SHMNT_AGNT_NAME (Text 300, non-database, not enabled; :GLOBAL.AGNT_ARBC_NAME = Additional Output)'),
    dict(name='P8415_PORT_CNTRCTR_CD', kind='NATIVE_POPUP_LOV', label='شركة التفريغ', lov='SPSS8415_PORT_CONTRACTORS',
         maxlen=3, span=3, outputs='PORT_CNTRCTR_ANAME:P8415_PORT_CNTRCTR_ANAME',
         comment=S + 'PORT_CNTRCTR_CD (Char, non-database; KEY-LISTVAL / P_LOV_PORT_CON -> LOV form LOV_PORT_CONTR = '
                     'Popup LOV, name = Additional Output; report parameter P_PORT_CONTRACTORS)'),
    dict(name='P8415_PORT_CNTRCTR_ANAME', kind='NATIVE_DISPLAY_ONLY', label='اسم شركة التفريغ', span=9, newline=False,
         comment=S + 'PORT_CNTRCTR_ANAME (Text 300, non-database, not enabled; :GLOBAL.PORT_CNTRCTR_ANAME)'),
]""")
R("""PRINT_ARGS = ('P_PORT_CD => :P8415_P_PORT_CD, P_STA_CD => :P8415_P_STA_CD, P_UNLD_NBR => :P8415_P_UNLD_NBR, '
              'P_MFST_NBR => :P8415_P_MFST_NBR, P_MFST_DT => :P8415_P_MFST_DT, P_REPORT_NO => :P8415_REPORT_NO, '""",
"""PRINT_ARGS = ('P_PORT_CD => :P8415_P_PORT_CD, P_STA_CD => :P8415_P_STA_CD, P_START_DT => :P8415_START_DT, '
              'P_END_DT => :P8415_END_DT, P_MFST_NBR => :P8415_P_MFST_NBR, P_MFST_DT => :P8415_P_MFST_DT, '
              'P_SHIP_AGENT_NBR => :P8415_SHIP_AGENT_NBR, P_PORT_CNTRCTR_CD => :P8415_PORT_CNTRCTR_CD, '
              'P_REPORT_NO => :P8415_REPORT_NO, '""")
R("""PRINT_SUBMIT = ['P8415_P_PORT_CD', 'P8415_P_STA_CD', 'P8415_P_UNLD_NBR', 'P8415_P_MFST_NBR', 'P8415_P_MFST_DT',""",
  """PRINT_SUBMIT = ['P8415_P_PORT_CD', 'P8415_P_STA_CD', 'P8415_START_DT', 'P8415_END_DT', 'P8415_P_MFST_NBR',
                'P8415_P_MFST_DT', 'P8415_SHIP_AGENT_NBR', 'P8415_PORT_CNTRCTR_CD',""")
R("""DAS = [""","""def DATE_CHECK(item):
    return FOS('FORMS_APX.CHECK_ERROR(FORMS_APX.HIJRI_DATE_ERROR(:%s));' % item, [item])

DAS = [""")
R("""    ('REPORT_PRINT', 'custom:REPORT_PRINT',""","""    ('START_DT WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P8415_START_DT'), None, False,
     [DATE_CHECK('P8415_START_DT')],
     'CALLING_PARAMETERS.START_DT.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE)'),
    ('END_DT WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P8415_END_DT'), None, False,
     [DATE_CHECK('P8415_END_DT')],
     'CALLING_PARAMETERS.END_DT.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE)'),
    ('SHIP_AGENT_NBR WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P8415_SHIP_AGENT_NBR'), None, False,
     [FOS('FORMS_APX.CHECK_ERROR(SPSS8415.SHIP_AGENT_NBR_VALIDATION(P_SHIP_AGENT_NBR => :P8415_SHIP_AGENT_NBR));',
          ['P8415_SHIP_AGENT_NBR'])],
     'CALLING_PARAMETERS.SHIP_AGENT_NBR.WHEN-VALIDATE-ITEM (name = Additional Output of the Popup LOV, check only)'),
    ('PORT_CNTRCTR_CD WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P8415_PORT_CNTRCTR_CD'), None, False,
     [FOS('FORMS_APX.CHECK_ERROR(SPSS8415.PORT_CNTRCTR_CD_VALIDATION(P_PORT_CNTRCTR_CD => :P8415_PORT_CNTRCTR_CD));',
          ['P8415_PORT_CNTRCTR_CD'])],
     'CALLING_PARAMETERS.PORT_CNTRCTR_CD.WHEN-VALIDATE-ITEM (name = Additional Output of the Popup LOV, check only)'),
    ('REPORT_PRINT', 'custom:REPORT_PRINT',""")
R("(page 0 button REPORT_PRINT triggers","(page 0 button REPORT_PRINT triggers")
t=t.replace("'KEY-F4 / KEY-F5 -> PU CHECK_VAL (= PU PRINT_CHECK_VAL, DESTYPE SCREEN / PRINTER)","'KEY-F4 / KEY-F5 -> PU CHECK_VAL (DESTYPE SCREEN; PU PRINT_CHECK_VAL = PRINTER)")
open(p,'w',encoding='utf-8').write(t)
