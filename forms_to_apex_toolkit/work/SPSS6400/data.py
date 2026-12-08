LOVS = [   # name, LOV_APX call, list columns (Popup LOV), source
    ('SPSS6400_TRANSFER_VOYAGES', lov_apx.call('LOV_SEA_TRANSFER_VOYAGES', P_SOURCE_PORT_ITEM='P6400_SRCE_PORT_CD',
                                               P_DEST_PORT_ITEM='P6400_DEST_PORT_CD'),
     [('D', 'رقم الرحلة', 'NUMBER'), ('VYG_DT', 'تاريخ الرحلة', 'VARCHAR2'), ('TRNF_LETR_NBR', 'رقم خطاب التحويل', 'VARCHAR2'),
      ('TRNF_LETR_DT', 'تاريخ الخطاب', 'VARCHAR2'), ('VYG_ARVL_DT', 'تاريخ الوصول', 'VARCHAR2'),
      ('VYG_UNLD_DT', 'تاريخ انتهاء التفريغ', 'VARCHAR2'), ('PORT_NAME', 'جمرك الوصول', 'VARCHAR2')],
     'SHPMTS_TRNFR_LETRS.VYG_NBR.KEY-LISTVAL / LOV_BUT -> PU CALL_TRNFR_VYGS_LOV (LOV form LOV_SEA_TRNFR_VYGS: P_VYG_NBR, '
     'P_SRC_PORT, P_DEST_PORT; :GLOBAL.VYG_NBR / VYG_DT; bound to P6400_SRCE_PORT_CD / P6400_DEST_PORT_CD)'),
]

REUSED_LOVS = ['LOV_SD_PORTS', 'LOV_TRNFR_VYG_STATUS']

MESSAGES = []  # query only: no DML, no constraint of the ON-ERROR can fail

# ----------------------------------------------------------------------------- page 6400
R_LTR, R_BLS = '6400:plug:SHPMTS_TRNFR_LETRS', '6400:plug:MFST_BLS'

HIJRI = '&P6400_HIJRI_DATE_FORMAT.'
RO_DEST = ':P0_PAGE_PK IS NOT NULL OR NVL(:P_CURR_PORT_CD, 99) <> 99'

# items in canvas order: region, name, column, type, label, data type, newline, span, extra
MANIFEST_ITEMS = [
    (R_LTR, 'SRCE_PORT_CD', 'SRCE_PORT_CD', 'NATIVE_POPUP_LOV', 'جمرك الاصدار', 'NUMBER', True, 2,
     dict(req_label=True, maxlen=4, lov='LOV_SD_PORTS', manual=True, outputs='PORT_NAME:P6400_L_SDP_PORT_NAME',
          read_only=RECORD,
          src='SHPMTS_TRNFR_LETRS.SRCE_PORT_CD (KEY-LISTVAL / SRCE_PORT_LOV PORTS_LOV = Popup LOV; WHEN-VALIDATE-ITEM '
              'PORT_STATUS 1 + CGFK TV_SDP_FK)')),
    (R_LTR, 'L_SDP_PORT_NAME', None, 'NATIVE_DISPLAY_ONLY', 'اسم جمرك الاصدار', None, False, 3,
     dict(src='SHPMTS_TRNFR_LETRS.L_SDP_PORT_NAME (non-database; CGFK TV_SDP_FK = Additional Output of SRCE_PORT_CD)')),
    (R_LTR, 'DEST_PORT_CD', 'DEST_PORT_CD', 'NATIVE_POPUP_LOV', 'جمرك وصول', 'NUMBER', False, 2,
     dict(maxlen=4, lov='LOV_SD_PORTS', manual=True, outputs='PORT_NAME:P6400_L_SDP_PORT_NAME2', read_only=RO_DEST,
          src='SHPMTS_TRNFR_LETRS.DEST_PORT_CD (WHEN-NEW-RECORD-INSTANCE: P_CURR_PORT_CD, entrable only for NULL / 99; '
              'filter of VYG_NBR and of the voyage list)')),
    (R_LTR, 'L_SDP_PORT_NAME2', None, 'NATIVE_DISPLAY_ONLY', 'اسم جمرك الوصول', None, False, 3,
     dict(src='SHPMTS_TRNFR_LETRS.L_SDP_PORT_NAME2 (non-database; CGFK TV_SDP_GO_TO_FK = Additional Output of DEST_PORT_CD)')),
    (R_LTR, 'VYG_STA_CD', 'VYG_STA_CD', 'NATIVE_DISPLAY_ONLY', 'حالة الرحلة', 'NUMBER', False, 2,
     dict(lov='LOV_TRNFR_VYG_STATUS', src='SHPMTS_TRNFR_LETRS.VYG_STA_CD (list item CG_REF_CODES TRNFR_VYG_STATUS; query only here)')),
    (R_LTR, 'VYG_NBR', 'VYG_NBR', 'NATIVE_POPUP_LOV', 'رقم الرحلة', 'NUMBER', True, 2,
     dict(req_label=True, maxlen=11, lov='SPSS6400_TRANSFER_VOYAGES', cascade='P6400_SRCE_PORT_CD,P6400_DEST_PORT_CD',
          outputs='VYG_DT:P6400_VYG_DT', read_only=RECORD,
          src='SHPMTS_TRNFR_LETRS.VYG_NBR (KEY-LISTVAL / LOV_BUT LOV form LOV_SEA_TRNFR_VYGS = Popup LOV, the number repeats '
              'by date: no manual entry; WHEN-VALIDATE-ITEM 18-158 + EXECUTE_QUERY)')),
    (R_LTR, 'VYG_DT', 'VYG_DT', 'NATIVE_DISPLAY_ONLY', 'تاريخ الرحلة', 'DATE', False, 2,
     dict(mask=HIJRI, send=True, src='SHPMTS_TRNFR_LETRS.VYG_DT (Hijri; :GLOBAL.VYG_DT of the LOV form = Additional Output)')),
    (R_LTR, 'TRNF_LETR_NBR', 'TRNF_LETR_NBR', 'NATIVE_DISPLAY_ONLY', 'رقم خطاب', 'NUMBER', False, 2,
     dict(src='SHPMTS_TRNFR_LETRS.TRNF_LETR_NBR (query only here)')),
    (R_LTR, 'LETR_SUB_NBR', 'LETR_SUB_NBR', 'NATIVE_DISPLAY_ONLY', '/', 'NUMBER', False, 1,
     dict(src='SHPMTS_TRNFR_LETRS.LETR_SUB_NBR (query only here)')),
    (R_LTR, 'TRNF_LETR_DT', 'TRNF_LETR_DT', 'NATIVE_DISPLAY_ONLY', 'تاريخ خطاب', 'DATE', False, 3,
     dict(mask=HIJRI, src='SHPMTS_TRNFR_LETRS.TRNF_LETR_DT (Hijri, query only)')),
    (R_LTR, 'VYG_ARVL_DT', 'VYG_ARVL_DT', 'NATIVE_DISPLAY_ONLY', 'تاريخ الوصول', 'DATE', True, 3,
     dict(mask=HIJRI, src='SHPMTS_TRNFR_LETRS.VYG_ARVL_DT (Hijri, query only)')),
    (R_LTR, 'VYG_UNLD_DT', 'VYG_UNLD_DT', 'NATIVE_DISPLAY_ONLY', 'انتهاء التفريغ', 'DATE', False, 3,
     dict(mask=HIJRI, src='SHPMTS_TRNFR_LETRS.VYG_UNLD_DT (Hijri, query only)')),
    (R_LTR, 'VYG_RMRKS', 'VYG_RMRKS', 'NATIVE_DISPLAY_ONLY', 'ملاحظات', 'VARCHAR2', False, 6,
     dict(src='SHPMTS_TRNFR_LETRS.VYG_RMRKS (query only here)')),
]

HIDDEN = [   # region, name, column, data type, value protected, default, source
    (R_LTR, 'ROW_ID', 'ROWID', 'ROWID', 'Y', None, 'SHPMTS_TRNFR_LETRS ROWID (Form region primary key, = P0_PAGE_PK)'),
    (R_LTR, 'MODULE_ID', None, None, 'Y', None, 'f345 Page Functions: P<page>_MODULE_ID (:PARAMETER.P_MODULE_ID)'),
    (R_LTR, 'HERO_TITLE', None, None, 'Y', None, 'f345 hero title (FORMS_APX.HEADER_TITLE)'),
    (R_LTR, 'HIJRI_DATE_FORMAT', None, None, 'Y', None, 'format mask of the Hijri items = FORMS_APX.HIJRI_DATE_FORMAT (computation)'),
]

PERSISTENT_HIDDEN = set()

# control block MFST_BLS = PU DISP_STATUS (8 records of STATUS / BLS_COUNT); the '====' separator row is not kept
_STATUSES = [
    (1, 'بوالص مفتحـــــات', 'IN (0, 21)'), (2, 'بوالص مرتبطه باذن تسليم', '= 24'),
    (3, 'بوالص مرتبطه ببيان ومفسوحة', '= 25'), (4, 'بوالص محوله الى محجوزات', '= 9'),
    (5, 'بوالص محوله الى متروكات', '= 22'), (6, 'بوالص محولة الى متروكات و تم تسديدها', '= 23'),
    (7, 'إجمالي عدد بوالص الرحلة ', None)]
BLS_SQL = '\n'.join(
    ['-- control block MFST_BLS filled by PU DISP_STATUS (SHPMTS_TRNFR_LETRS.WHEN-NEW-RECORD-INSTANCE of a queried',
     '-- voyage): the distinct BLs of the voyage (SHPMTS_TRNFR_MFSTS -> SHPMTS_TRNFR_ITEMS -> VSSL_BLS) per BL_STA_CD',
     '-- group, the last row = all BLs. STATUS_SEQ keeps the record order of the Forms block (column sorting).',
     'WITH voyage_bls AS (',
     '  SELECT DISTINCT vb.port_cd, vb.mfst_type, vb.mfst_nbr, vb.mfst_dt, vb.bl_seq, vb.bl_sta_cd',
     '    FROM shpmts_trnfr_letrs stl, shpmts_trnfr_mfsts stm, shpmts_trnfr_items sti, vssl_bls vb',
     '   WHERE stl.ROWID = CHARTOROWID(:P0_PAGE_PK)',
     '     AND stm.srce_port_cd = stl.srce_port_cd AND stm.vyg_nbr = stl.vyg_nbr AND stm.vyg_dt = stl.vyg_dt',
     '     AND sti.srce_port_cd = stm.srce_port_cd AND sti.vyg_mfst_nbr = stm.vyg_mfst_nbr',
     '     AND sti.vyg_mfst_dt = stm.vyg_mfst_dt',
     '     AND vb.port_cd = sti.srce_port_cd AND vb.mfst_type = sti.mfst_type AND vb.mfst_nbr = sti.vssl_mfst_nbr',
     '     AND vb.mfst_dt = sti.vssl_mfst_dt AND vb.bl_seq = sti.bl_seq)',
     'SELECT s.status_seq, s.status,',
     '       (SELECT COUNT(*) FROM voyage_bls b',
     '         WHERE s.status_seq = 7',
     ] + ['            OR (s.status_seq = %d AND b.bl_sta_cd %s)' % (n, c) for n, _, c in _STATUSES if c] + [
     '       ) AS bls_count',
     '  FROM (' + '\n        UNION ALL '.join("SELECT %d status_seq, '%s' status FROM dual" % (n, t) for n, t, _ in _STATUSES)
     + ') s',
     ' WHERE :P0_PAGE_PK IS NOT NULL',
     ' ORDER BY s.status_seq'])

BLS_COLUMNS = [('STATUS_SEQ', 'م', 'NUMBER', 'text'), ('STATUS', 'الحالة', 'VARCHAR2', 'text'),
               ('BLS_COUNT', 'عدد البوالص', 'NUMBER', 'text')]

BLS_GRID = dict(key=R_BLS, block='MFST_BLS', title='حالة بوالص الرحلة', seq=20, uid='640000000210',
                empty='لا توجد بوالص', sql=BLS_SQL, items='P0_PAGE_PK', cols=BLS_COLUMNS, display=RECORD,
                src='SPSS6400.MFST_BLS (control block, 8 rows, PU DISP_STATUS: STATUS / BLS_COUNT; read-only grid)')

FORM_INIT = "'INIT'" # marker: Initialize form (NATIVE_FORM_INIT)

EXECUTE_QUERY = ":REQUEST = 'EXECUTE_QUERY'"

PROCESSES = [   # point, seq, name, code, condition, source, success message, region
    ('BEFORE_HEADER', 10, 'P0_PAGE_PK CHECK', 'SPSS6400.P0_PAGE_PK_CHECK(P_PAGE_PK => :P0_PAGE_PK);', None,
     'f345 key (ROWID of SHPMTS_TRNFR_LETRS)', None, None),
    ('BEFORE_HEADER', 20, 'PARAMETERS',
     ":P6400_MODULE_ID := FORMS_APX.GET_MODULE_ID(P_MODULE_ID => :P6400_MODULE_ID, FORM_NAME => 'SPSS6400');", None,
     'f345 module id of the Page Functions list', None, None),
    ('BEFORE_HEADER', 30, 'P0_PAGE_PK', ':P6400_ROW_ID := :P0_PAGE_PK;', None, 'f345 (key = ROWID)', None, None),
    ('BEFORE_HEADER', 40, 'Initialize form SHPMTS_TRNFR_LETRS', FORM_INIT, None, 'block SHPMTS_TRNFR_LETRS fetch', None, R_LTR),
    ('BEFORE_HEADER', 50, 'POST-QUERY',
     'SPSS6400.POST_QUERY(P_PAGE_PK => :P0_PAGE_PK, P_L_SDP_PORT_NAME => :P6400_L_SDP_PORT_NAME, '
     'P_L_SDP_PORT_NAME2 => :P6400_L_SDP_PORT_NAME2);',
     ':P6400_ROW_ID IS NOT NULL', 'SHPMTS_TRNFR_LETRS.POST-QUERY (source and destination port names)', None, None),
    ('BEFORE_HEADER', 60, 'WHEN-CREATE-RECORD',
     'SPSS6400.WHEN_CREATE_RECORD(P_CURR_PORT_CD => :P_CURR_PORT_CD, P_DEST_PORT_CD => :P6400_DEST_PORT_CD, '
     'P_L_SDP_PORT_NAME2 => :P6400_L_SDP_PORT_NAME2);',
     ':P6400_ROW_ID IS NULL', 'SHPMTS_TRNFR_LETRS.WHEN-NEW-RECORD-INSTANCE (destination port of the user)', None, None),
    ('BEFORE_HEADER', 110, 'HEADER TITLE',
     "FORMS_APX.HEADER_TITLE(P_MODULE_ID => :P6400_MODULE_ID, P_HERO_TITLE => :P6400_HERO_TITLE, DEFAULT_TITLE => '%s');" % TITLE,
     None, 'f345 hero title (module title)', None, None),
    ('AFTER_SUBMIT', 2, 'EXECUTE-QUERY',
     ':P0_PAGE_PK := SPSS6400.PRE_QUERY(P_SRCE_PORT_CD => :P6400_SRCE_PORT_CD, P_VYG_NBR => :P6400_VYG_NBR, '
     'P_VYG_DT => :P6400_VYG_DT, P_DEST_PORT_CD => :P6400_DEST_PORT_CD);',
     EXECUTE_QUERY, 'VYG_NBR.WHEN-VALIDATE-ITEM / VYG_DT.WHEN-NEW-ITEM-INSTANCE (EXECUTE_QUERY of the chosen voyage)', None, None),
]

def required(item, label, cond, s):
    return ('%s REQUIRED' % item, item,
            "RETURN FORMS_APX.REQUIRED_VALIDATION(ITEM_VALUE => :P6400_%s, ITEM_LABEL => '%s');" % (item, label), cond, s)

VALIDATIONS = [   # name, item, code, condition, source
    required('SRCE_PORT_CD', 'جمرك الاصدار', EXECUTE_QUERY, 'SHPMTS_TRNFR_LETRS.SRCE_PORT_CD (query key)'),
    ('SRCE_PORT_CD VALIDATION', 'SRCE_PORT_CD', 'RETURN SPSS6400.SRCE_PORT_CD_VALIDATION(P_SRCE_PORT_CD => :P6400_SRCE_PORT_CD);',
     EXECUTE_QUERY, 'SHPMTS_TRNFR_LETRS.SRCE_PORT_CD.WHEN-VALIDATE-ITEM'),
    ('DEST_PORT_CD VALIDATION', 'DEST_PORT_CD', 'RETURN SPSS6400.DEST_PORT_CD_VALIDATION(P_DEST_PORT_CD => :P6400_DEST_PORT_CD);',
     EXECUTE_QUERY, 'SHPMTS_TRNFR_LETRS.ON-ERROR TV_SDP_GO_TO_FK'),
    required('VYG_NBR', 'رقم الرحلة', EXECUTE_QUERY, 'SHPMTS_TRNFR_LETRS.VYG_NBR (query key)'),
    ('VYG_NBR VALIDATION', 'VYG_NBR',
     'RETURN SPSS6400.VYG_NBR_VALIDATION(P_SRCE_PORT_CD => :P6400_SRCE_PORT_CD, P_VYG_NBR => :P6400_VYG_NBR, '
     'P_DEST_PORT_CD => :P6400_DEST_PORT_CD);',
     EXECUTE_QUERY, 'SHPMTS_TRNFR_LETRS.VYG_NBR.WHEN-VALIDATE-ITEM (18-158)'),
]

GRID_VALIDATIONS = []

COMPUTATIONS = [
    ('HIJRI_DATE_FORMAT', 'FORMS_APX.HIJRI_DATE_FORMAT', 'format of the Hijri items (default YYYY-MM-MI)'),
]

SEARCH_SQL = '\n'.join([
    '-- one search text over every shown column; every letter while the search text is empty (search page rule).',
    '-- LOV form LOV_SEA_TRNFR_VYGS of VYG_NBR.KEY-LISTVAL / LOV_BUT: P_VYG_NBR, P_SRC_PORT, P_DEST_PORT of',
    '-- PU CALL_TRNFR_VYGS_LOV. No ORDER BY and no grid sorting (search page rule).',
    'SELECT x.*',
    "  FROM (SELECT TRANSLATE(ROWIDTOCHAR(stl.ROWID), '+/', '-_') AS row_id,   -- URL-safe: a '+' in f?p arrives as a space",
    '               stl.vyg_nbr, FORMS_APX.HIJRI_TEXT(stl.vyg_dt) AS vyg_dt, stl.trnf_letr_nbr, stl.letr_sub_nbr,',
    '               FORMS_APX.HIJRI_TEXT(stl.trnf_letr_dt) AS trnf_letr_dt, FORMS_APX.HIJRI_TEXT(stl.vyg_arvl_dt) AS vyg_arvl_dt,',
    '               FORMS_APX.HIJRI_TEXT(stl.vyg_unld_dt) AS vyg_unld_dt, sdp.port_name AS l_sdp_port_name',
    '          FROM shpmts_trnfr_letrs stl, sd_ports sdp',
    '         WHERE stl.srce_port_cd = NVL(:P640001_P_SRC_PORT, stl.srce_port_cd)',
    '           AND stl.dest_port_cd = NVL(:P640001_P_DEST_PORT, stl.dest_port_cd)',
    '           AND (:P640001_P_VYG_NBR IS NULL OR stl.vyg_nbr = :P640001_P_VYG_NBR)',
    '           AND sdp.port_cd (+) = stl.dest_port_cd) x',
    " WHERE (:P640001_SEARCH IS NULL OR INSTR(UPPER(x.vyg_nbr || '|' || x.vyg_dt || '|' || x.trnf_letr_nbr || '|' ||",
    "                   x.letr_sub_nbr || '|' || x.trnf_letr_dt || '|' || x.vyg_arvl_dt || '|' || x.vyg_unld_dt || '|' ||",
    "                   x.l_sdp_port_name), UPPER(TRIM(:P640001_SEARCH))) > 0)"])

SEARCH_COLUMNS = [   # LOV_SEA_TRNFR_VYGS items in canvas order
    ('ROW_ID', None, 'VARCHAR2', 'pk'), ('VYG_NBR', 'رقم الرحلة', 'NUMBER', 'link'),
    ('VYG_DT', 'تاريخ الرحلة', 'VARCHAR2', 'text'), ('TRNF_LETR_NBR', 'رقم خطاب التحويل', 'NUMBER', 'text'),
    ('LETR_SUB_NBR', '/', 'NUMBER', 'text'), ('TRNF_LETR_DT', 'تاريخ الخطاب', 'VARCHAR2', 'text'),
    ('VYG_ARVL_DT', 'تاريخ الوصول', 'VARCHAR2', 'text'), ('VYG_UNLD_DT', 'تاريخ انتهاء التفريغ', 'VARCHAR2', 'text'),
    ('L_SDP_PORT_NAME', 'جمرك الوصول', 'VARCHAR2', 'text')]

SEARCH_PARAMETER_NAMES = ['P_SRC_PORT', 'P_DEST_PORT', 'P_VYG_NBR']

SEARCH_PARAMETERS = ('-- CALL_TRNFR_VYGS_LOV: Add_Parameter P_VYG_NBR / P_SRC_PORT / P_DEST_PORT of the letter\n'
                     ':P640001_P_SRC_PORT := :P6400_SRCE_PORT_CD;\n'
                     ':P640001_P_DEST_PORT := :P6400_DEST_PORT_CD;\n'
                     ':P640001_P_VYG_NBR := CASE WHEN :P0_PAGE_PK IS NULL THEN :P6400_VYG_NBR END;')

def fos(code, submit, ret=()):
    return dict(action='FOS', code=code, submit=list(submit), ret=list(ret))

def chk(code, submit):
    return fos('FORMS_APX.CHECK_ERROR(%s);' % code, submit)

I = lambda *names: [PI + n for n in names]

FUNCTIONS = []   # PU EXEC_FUNS / ADJ_FUNS are NULL: no side-menu function (spec D3)

DAS = [   # name, event, selection, client condition, fire on init, actions, source
    ('SRCE_PORT_CD WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P6400_SRCE_PORT_CD'), ('NOT_NULL', None), False,
     [chk('SPSS6400.SRCE_PORT_CD_VALIDATION(P_SRCE_PORT_CD => :P6400_SRCE_PORT_CD)', I('SRCE_PORT_CD'))],
     'SHPMTS_TRNFR_LETRS.SRCE_PORT_CD.WHEN-VALIDATE-ITEM (the name is the Additional Output of the Popup LOV)'),
    ('DEST_PORT_CD WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P6400_DEST_PORT_CD'), ('NOT_NULL', None), False,
     [chk('SPSS6400.DEST_PORT_CD_VALIDATION(P_DEST_PORT_CD => :P6400_DEST_PORT_CD)', I('DEST_PORT_CD'))],
     'SHPMTS_TRNFR_LETRS.ON-ERROR TV_SDP_GO_TO_FK (the name is the Additional Output of the Popup LOV)'),
    ('VYG_NBR WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P6400_VYG_NBR'), ('NOT_NULL', None), False,
     [chk('SPSS6400.VYG_NBR_VALIDATION(P_SRCE_PORT_CD => :P6400_SRCE_PORT_CD, P_VYG_NBR => :P6400_VYG_NBR, '
          'P_DEST_PORT_CD => :P6400_DEST_PORT_CD)', I('SRCE_PORT_CD', 'VYG_NBR', 'DEST_PORT_CD')),
      dict(action='SUBMIT', request='EXECUTE_QUERY')],
     'SHPMTS_TRNFR_LETRS.VYG_NBR.WHEN-VALIDATE-ITEM (18-158) / KEY-LISTVAL + VYG_DT.WHEN-NEW-ITEM-INSTANCE (EXECUTE_QUERY)'),
]
