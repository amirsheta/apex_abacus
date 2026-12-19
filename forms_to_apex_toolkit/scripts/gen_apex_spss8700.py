# -*- coding: utf-8 -*-
"""
gen_apex_spss8700.py - step 04: APEX 21.2 component export of SPSS8700 (wwv_flow_api) into application 203530
(SPSS, built from f345), f345 reference standard.

Form SPSS8700 (manifest / BL / container / item inquiry, query only): control block SEARCH_PERIOD + the five
query-only blocks of the tab canvas CG$M_TAB_1 (VSSL_MFSTS, VSSL_CNTNRS, VSSL_BLS, VSSL_BL_ITEMS, BL_OWNER) + the BL
details of the tab canvas CG$TAB_1 (POST-QUERY FILL_*). Not a report screen (no RDF, no REP.Run_Product).
Layout: page 8700 = hero + static region SEARCH_PERIOD (button SEARCH) + Tabs Container CG_M_TAB_1 (5 read-only grids
filtered by the search items) + Tabs Container CG_TAB_1 (5 static tab pages filled by SPSS8700.BL_DETAILS on the
selection of the BL grid). No search page, no DML. Built on scripts/gen_common (pattern of gen_apex_spss7610.py).

Design: analysis/SPSS8700/SPSS8700_apex_page_spec.md. Usage: python3 -I scripts/gen_apex_spss8700.py
"""

import os, re, sys, json, glob

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen_common

DATE, STAMP = '2026-12-16', '20261216000000'
FORM = 'SPSS8700'
PG = 8700
PI = 'P8700_'
SHARED_BASE = 88700
TITLE = 'استعلام عن المانفيست والبوالص والحاويات'
TABS_OPTIONS = '#DEFAULT#:t-TabsRegion-mod--simple'

gen_common.load(globals(), 'head')

LOVS = []
REUSED_LOVS = ['LOV_SD_PORTS', 'LOV_MFST_TYPES']
MESSAGES = []

R_HERO, R_SEARCH = '8700:plug:HERO', '8700:plug:SEARCH_PERIOD'
R_TABS, R_DTABS = '8700:plug:CG_M_TAB_1', '8700:plug:CG_TAB_1'
S = 'Source: SPSS8700.SEARCH_PERIOD.'

SEARCH_ITEMS = [
    dict(name='P8700_PORT_CD', kind='NATIVE_POPUP_LOV', label='رمز الجمرك', lov='LOV_SD_PORTS', maxlen=200, span=3,
         req=True, outputs='PORT_NAME:P8700_PORT_NAME',
         comment=S + 'PORT_CD (Required; KEY-LISTVAL CALL_FORM PORTS_LOV / PORT_CD_LOV_BUT = Popup LOV, name = Additional '
                     'Output; WHEN-VALIDATE-ITEM DISPARBMSG 18/200 in SPSS8700.SEARCH_CHECK)'),
    dict(name='P8700_PORT_NAME', kind='NATIVE_TEXT_FIELD', label=None, newline=False, span=5,
         comment=S + 'PORT_NAME (not enterable; :GLOBAL.PORT_NAME of PORTS_LOV / SD_PORTS)'),
    dict(name='P8700_MFST_TYPE', kind='NATIVE_SELECT_LIST', label='نوع المانفيست', lov='LOV_MFST_TYPES', lov_null='NO',
         default='1', req=True, newline=False, span=4,
         comment=S + 'MFST_TYPE (List Item, Required, Initial Value 1; values 1-7 = CG_REF_CODES MFST_TYPES)'),
    dict(name='P8700_PERIOD_STRT', kind='NATIVE_TEXT_FIELD', label='بداية فترة البحث', maxlen=10, span=3, hijri=True,
         comment=S + 'PERIOD_STRT (CGSO$HDATE_ARB; WHEN-VALIDATE-ITEM VALID_HIJ_DATE)'),
    dict(name='P8700_PERIOD_END', kind='NATIVE_TEXT_FIELD', label='نهاية الفترة', maxlen=10, span=3, hijri=True,
         newline=False, comment=S + 'PERIOD_END (CGSO$HDATE_ARB; WHEN-VALIDATE-ITEM VALID_HIJ_DATE)'),
    dict(name='P8700_BL_NBR', kind='NATIVE_TEXT_FIELD', label='البوليصة', maxlen=200, span=3,
         comment=S + 'BL_NBR (VSSL_BLS.BL_NBR LIKE; % wildcard allowed)'),
    dict(name='P8700_CNTNR_MARK', kind='NATIVE_TEXT_FIELD', label='الحاوية', maxlen=200, span=3, newline=False,
         comment=S + 'CNTNR_MARK (VSSL_CNTNRS.CNTNR_MRK LIKE)'),
    dict(name='P8700_ITEM_MARK', kind='NATIVE_TEXT_FIELD', label='شاسيه', maxlen=200, span=3, newline=False,
         comment=S + 'ITEM_MARK (VSSL_BL_ITEMS.ITEM_MARK LIKE; KEY-NEXT-ITEM executes the query)'),
]
SEARCH_SUBMIT = 'P8700_PORT_CD,P8700_MFST_TYPE,P8700_PERIOD_STRT,P8700_PERIOD_END,P8700_BL_NBR,P8700_CNTNR_MARK,P8700_ITEM_MARK'

DETAIL_PAGES = [   # region key suffix, title, condition, items (name, label)
    ('CG_TAB_PAGE_1', 'النقل', None, [('VYG_NBR', 'رقم الرحلة'), ('VYG_DT', 'تاريخ الرحلة'),
                                      ('VYG_MFST_NBR', 'مانفيست النقل'), ('VYG_MFST_DT', 'تاريخه')]),
    ('CG_TAB_PAGE_2', 'إذن التسليم', None, [('DO_NBR', 'رقم الإذن'), ('DO_ISS_DT', 'تاريخ الإصدار'),
                                            ('DLVY_SHPG_AGNT_NBR', 'وكيل الشحن'), ('DLVY_SHPG_AGNT_NAME', None)]),
    ('CG_TAB_PAGE_3', 'البيان', None, [('DCLTN_NBR', 'رقم البيان'), ('DCLTN_DT', 'تاريخه'),
                                       ('DCLTN_TYPE_NAME', 'نوعه'), ('DCLTN_STA', 'حالته')]),
    ('CG_TAB_PAGE_4', 'طلب التخزين', 'SPSS8700.STORAGE_TABS_VISIBLE(P_CURR_PORT_CD => :P_CURR_PORT_CD)',
     [('STRG_REQ_NBR', 'رقم طلب التخزين'), ('STRG_REQ_DT', 'تاريخ الطلب')]),
    ('CG_TAB_PAGE_5', 'تصريح التحميل', 'SPSS8700.STORAGE_TABS_VISIBLE(P_CURR_PORT_CD => :P_CURR_PORT_CD)',
     [('PERMIT_NBR', 'رقم تصريح التحميل'), ('PERMIT_DT', 'تاريخ التصريح')]),
]
DETAIL_NAMES = [n for _, _, _, its in DETAIL_PAGES for n, _ in its]
READONLY_ITEMS = ['P8700_PORT_NAME'] + [PI + n for n in DETAIL_NAMES]

HERO_ITEMS = [
    dict(name='P8700_BL_ROW_ID', kind='NATIVE_HIDDEN', value_protected='N',
         comment='Source: SPSS8700.VSSL_BLS current record (ROWID of the row selected in the BL grid; Forms record of '
                 'the block whose POST-QUERY fills the tab canvas CG$TAB_1)'),
    dict(name='P8700_CURRENT_TAB', kind='NATIVE_HIDDEN', value_protected='N',
         comment='Source: SPSS8700 :GLOBAL.CUR_TAB (static id of the active tab of CG_M_TAB_1; read by SPSS8700.ADJ_FUNS '
                 'through the page 0 process ADJ_FUNS)'),
    dict(name='P8700_MODULE_ID', kind='NATIVE_HIDDEN', value_protected='Y', protect='S',
         comment='Source: SPSS8700 :PARAMETER.P_MODULE_ID (f345)'),
    dict(name='P8700_HERO_TITLE', kind='NATIVE_HIDDEN', value_protected='Y',
         comment='Source: SPSS8700.TITLE.SCREEN_NAME (:PARAMETER.P_MODULE_NAME)'),
]

# ----------------------------------------------------------------------------- grids
def cases(expr, pairs):
    return 'CASE %s %s END' % (expr, ' '.join("WHEN %s THEN '%s'" % (v, t) for v, t in pairs))

STRG = [(0, 'الساحة الجمركية للترسيم'), (1, 'منطقة الإيداع-كلى'), (2, 'منطقة الإيداع-جزئي'), (3, 'ساحة المسافنة-كلي'),
        (4, 'ساحة الترانزيت'), (5, 'ساحة المسافنة-جزئي')]
MFST_STG = [(1, 'بناء الهيكل عند قسم المانفيست'), (2, 'لدى وكيل الشحن لتعبئة البيانات'), (3, 'مرفوض و معاد للوكيل للتعديل'),
            (4, 'لدى قسم المانفيست للمراجعة'), (5, 'مقبول و منتهي'), (6, 'بقسم المانفيست لتصحيح بيانات بعد القبول')]
SHPMT = [(1, 'حاوية كاملة (FCL)'), (2, 'حاوية مفلولة (LCL)'), (3, 'حاوية مجمعةعدة بوالص لمستفيد واحد (PCL)'),
         (4, 'سايب-بدون حاوية'), (5, 'مشتركة -اكثر من بوليصة في اكثر من حاويه'), (6, 'سيارات أو شاحنات أو مركبات'),
         (7, 'جزء حاويات و جزء فرط'), (8, 'حاويات فارغة'), (9, 'صب /شعير /فول صويا /ذره/بترول'), (10, 'ارسالية مواشي')]
VB_TYPE = [(1, 'بوليصة وارد'), (2, 'بوليصة صادر'), (3, 'صادرات بترولية'), (4, 'مسافنة وارد'), (5, 'صادر ايداع'),
           (6, 'وارد من مناطق الايداع')]
PNLTY = [(0, 'بوليصة عادية'), (1, 'زيادة - غير مذكورة مانفيست الوكيل'), (2, 'نقص - بالمانفيست ولكن لم ترد فعليا'),
         (3, 'نقص طرود أو حاويات')]
BL_STA = [(0, 'مبدئية'), (1, 'مفتحة'), (2, 'متروكة'), (3, 'مسددة'), (4, 'مسلمة'), (5, 'مفسوحة'), (6, 'مصرح بتحميلها للمسافنة'),
          (7, 'مخزنة في منطقة الايداع'), (8, 'منقولة لجمرك آخر'), (9, 'محجوزة'), (10, 'مفـروزة'), (11, 'لم ترد فعلياً'),
          (12, 'مربوطة على قيد ترانزيت'), (13, 'مغلقة لأسباب أخرى'), (14, 'مربوطة على بيان احصائي عبور'),
          (21, 'مفتحة في جمرك التسليم'), (22, 'متروكات في جمرك التسليم'), (23, 'متروكات مسددة في جمرك التسليم'),
          (24, 'مسلمه في جمرك التسليم'), (25, 'مفسوحة في جمرك التسليم'), (26, 'لم تصل فعليا لجمرك التسليم'),
          (31, 'مربوطة على بيان صادر'), (32, 'ملغاة و منقولة لمانفست آخر'), (33, 'معروضة على مكتب التعليمات'),
          (34, 'تم إعادة تصديرها'), (35, 'خرجت من الإيداع للمسافنة'), (36, 'مسددة – منع فسحها'),
          (37, 'مسددة – بطاقة خروج سيارة'), (38, 'ملغاه'), (39, 'مسددة بحركة سيارة'), (40, 'مسددة قيد ترانزيت'),
          (41, 'مسددة بيان إفصاح'), (42, 'مسددة تصريح خروج حاويات فارغة'), (46, 'تم المغادرة جزئيا'),
          (47, 'تم المغادرة كليا'), (48, 'لم تغادر مع الباخرة'), (49, 'مربوطة على بيان صادر مسافنة'),
          (99, 'جاهزة لتنظيف البيانات')]
BL_STG = [(1, 'بوليصة مبدئية'), (2, 'ادخال بيانات الشحن'), (3, 'مرفوضه و معاده لوكيل الشحن للتعديل'),
          (4, 'معروضة على قسم المانفيست للمراجعة'), (5, 'مؤكدة و منتهية'), (6, 'بقسم المانفيست لتصحيح بيانات بعد القبول'),
          (7, 'مفسوحة'), (8, 'تصحيح بيانات مع وجود بيان'), (9, 'مقدمة للأمن الجمركي')]
DANGER = [(1, 'عادية'), (2, 'خطرة')]

def H(alias, c):
    return 'FORMS_APX.HIJRI_TEXT(%s.%s) AS %s' % (alias, c, c)

def where(alias):
    return ['   AND %s.port_cd = :P8700_PORT_CD AND %s.mfst_type = :P8700_MFST_TYPE' % (alias, alias),
            "   AND (:P8700_PERIOD_STRT IS NULL OR TO_CHAR(%s.mfst_dt, 'YYYY-MM-MI') >= "
            "TO_CHAR(FORMS_APX.HIJRI_TEXT_TO_DATE(:P8700_PERIOD_STRT), 'YYYY-MM-MI'))" % alias,
            "   AND (:P8700_PERIOD_END IS NULL OR TO_CHAR(%s.mfst_dt, 'YYYY-MM-MI') <= "
            "TO_CHAR(FORMS_APX.HIJRI_TEXT_TO_DATE(:P8700_PERIOD_END), 'YYYY-MM-MI'))" % alias]

def marks(alias, own):
    """search marks: the own block uses LIKE (Forms WHERE); another block keeps only rows of the same manifest that hold
       a matching BL / container / item (Forms: the blocks follow the current record of the queried block - spec D2)"""
    out = []
    for item, tab, col in [('BL_NBR', 'vssl_bls', 'bl_nbr'), ('CNTNR_MARK', 'vssl_cntnrs', 'cntnr_mrk'),
                           ('ITEM_MARK', 'vssl_bl_items', 'item_mark')]:
        if tab == own:
            out.append('   AND (:P8700_%s IS NULL OR %s.%s LIKE :P8700_%s)' % (item, alias, col, item))
        else:
            out.append('   AND (:P8700_%s IS NULL OR EXISTS (SELECT 1 FROM %s z WHERE z.port_cd = %s.port_cd AND z.mfst_type = '
                       '%s.mfst_type AND z.mfst_nbr = %s.mfst_nbr AND z.mfst_dt = %s.mfst_dt AND z.%s LIKE :P8700_%s))'
                       % (item, tab, alias, alias, alias, alias, col, item))
    return out

def sql(block, select, frm, alias, extra=()):
    return '\n'.join(['-- block %s (query only). Filters = SEARCH_PERIOD items; no ORDER BY (grid column sorting).' % block,
                      'SELECT ROWIDTOCHAR(%s.ROWID) AS row_id, %s' % (alias, select), '  FROM ' + frm, ' WHERE 1 = 1']
                     + list(extra) + where(alias) + marks(alias, block.lower()))

MFSTS_SQL = sql('VSSL_MFSTS', ',\n       '.join([
    'vm.mfst_nbr, vm.mfst_year', H('vm', 'mfst_dt'), 'vm.shpg_agnt_nbr AS shpg_agnt_nbr2',
    '(SELECT a.agnt_arbc_name FROM shpg_agnts a WHERE a.shpg_agnt_nbr = vm.shpg_agnt_nbr) AS agnt_arbc_name2',
    'vm.ship_cd, shp.vssl_arbc_name AS l_shp_vssl_arbc_name, shp.ntly_ctry_cd AS l_shp_ntly_ctry_cd',
    '(SELECT c.crty_arbc_name FROM countries c WHERE c.ctry_cd = shp.ntly_ctry_cd) AS l_ctry_crty_arbc_name',
    'vm.vyg_nbr', H('vm', 'arrvl_dt'), H('vm', 'unld_dt'), cases('vm.mfst_stg_cd', MFST_STG) + ' AS mfst_stg_cd']),
    'vssl_mfsts vm, ships shp', 'vm', ['   AND shp.port_cd (+) = vm.port_cd AND shp.ship_cd (+) = vm.ship_cd'])
CNTNRS_SQL = sql('VSSL_CNTNRS', ',\n       '.join([
    'vc.mfst_nbr', H('vc', 'mfst_dt'), 'vc.cntnr_seq, vc.cntnr_mrk, vc.cntnr_type_cd',
    '(SELECT t.cntnr_type FROM cntnr_types t WHERE t.cntnr_type_cd = vc.cntnr_type_cd) AS cntnr_type',
    'vc.actl_tare_wt', cases('vc.strg_loc_cd', STRG) + ' AS strg_loc_cd', 'vc.goods_wt, vc.shpg_agnt_nbr',
    '(SELECT a.agnt_arbc_name FROM shpg_agnts a WHERE a.shpg_agnt_nbr = vc.shpg_agnt_nbr) AS agnt_arbc_name',
    cases('vc.shpmt_type_cd', SHPMT) + ' AS shpmt_type_cd', 'vc.cntnr_rmrks']), 'vssl_cntnrs vc', 'vc')
BLS_SQL = sql('VSSL_BLS', ',\n       '.join([
    'vb.mfst_nbr', H('vb', 'mfst_dt'), 'vb.bl_seq', cases('vb.vb_type', VB_TYPE) + ' AS vb_type', 'vb.bl_nbr, vb.shpg_agnt_nbr',
    '(SELECT a.agnt_arbc_name FROM shpg_agnts a WHERE a.shpg_agnt_nbr = vb.shpg_agnt_nbr) AS agnt_arbc_name',
    'vb.bl_shpr_name, vb.owner_nbr, bo.owner_name AS l_bo_owner_name, bo.impr_nbr AS l_bo_impr_nbr, vb.ctry_cd',
    '(SELECT c.crty_arbc_name FROM countries c WHERE c.ctry_cd = vb.ctry_cd) AS crty_arbc_name, vb.frgn_port_cd',
    '(SELECT fp.port_eng_name FROM foriegn_ports fp WHERE fp.port_cd = vb.frgn_port_cd AND fp.ctry_cd = vb.ctry_cd '
    'AND fp.port_type_cd = vb.frgn_port_type_cd) AS port_eng_name', 'vb.dlvry_port_cd',
    '(SELECT p.port_name FROM sd_ports p WHERE p.port_cd = vb.dlvry_port_cd) AS port_name',
    cases('vb.shpmt_type_cd', SHPMT) + ' AS shpmt_type_cd', 'vb.bl_shpmt_gnrl_desc',
    cases('vb.strg_loc_cd', STRG) + ' AS strg_loc_cd', 'vb.bl_tot_kg_wgt, vb.bl_tot_items, vb.bl_cntnrs_qty',
    H('vb', 'bl_unld_dt'), 'vb.bl_rmrks', cases('vb.pnlty_sta', PNLTY) + ' AS pnlty_sta',
    cases('vb.bl_sta_cd', BL_STA) + ' AS bl_sta_cd', cases('vb.bl_stg_cd', BL_STG) + ' AS bl_stg_cd']),
    'vssl_bls vb, bl_owners bo', 'vb',
    ['   AND bo.port_cd (+) = vb.port_cd AND bo.mfst_type (+) = vb.mfst_type AND bo.mfst_nbr (+) = vb.mfst_nbr',
     '   AND bo.mfst_dt (+) = vb.mfst_dt AND bo.owner_nbr (+) = vb.owner_nbr'])
ITEMS_SQL = sql('VSSL_BL_ITEMS', ',\n       '.join([
    'vbi.mfst_nbr', H('vbi', 'mfst_dt'), 'vbi.bl_seq, vbi.item_seq, vbi.gds_type_cd',
    '(SELECT g.gds_type_desc FROM sea_goods_types g WHERE g.gds_type_cd = vbi.gds_type_cd) AS gds_type_desc',
    'vbi.item_gds_desc, vbi.pkg_type_cd',
    '(SELECT t.pkg_type_desc FROM pkg_types t WHERE t.pkg_type_cd = vbi.pkg_type_cd) AS pkg_type_desc',
    'vbi.item_mark, vbi.cntnr_seq',
    '(SELECT c.cntnr_mrk FROM vssl_cntnrs c WHERE c.port_cd = vbi.port_cd AND c.mfst_type = vbi.mfst_type AND '
    'c.mfst_nbr = vbi.mfst_nbr AND c.mfst_dt = vbi.mfst_dt AND c.cntnr_seq = vbi.cntnr_seq) AS l_vc_cntnr_mrk',
    'vbi.regstrd_qty, vbi.actl_qty, vbi.regstrd_wt, vbi.actl_wgt', cases('vbi.strg_loc_cd', STRG) + ' AS strg_loc_cd',
    cases('vbi.danger_sta_cd', DANGER) + ' AS danger_sta_cd']), 'vssl_bl_items vbi', 'vbi')
OWNER_SQL = sql('BL_OWNER', ',\n       '.join([
    'bo.mfst_nbr', H('bo', 'mfst_dt'), 'bo.owner_nbr, bo.owner_name, bo.owner_adrs, bo.impr_nbr',
    '(SELECT i.arbc_impr_name FROM importers i WHERE i.port_cd = bo.port_cd AND i.impr_nbr = bo.impr_nbr) AS arbc_impr_name',
    'bo.fp_ctry_cd', '(SELECT c.crty_arbc_name FROM countries c WHERE c.ctry_cd = bo.fp_ctry_cd) AS crty_arbc_name',
    'bo.fp_port_cd', '(SELECT fp.port_eng_name FROM foriegn_ports fp WHERE fp.ctry_cd = bo.fp_ctry_cd AND fp.port_cd = '
    'bo.fp_port_cd AND fp.port_type_cd = bo.fp_port_type_cd) AS fp_port_eng_name']), 'bl_owners bo', 'bo')

T, V, N = 'text', 'VARCHAR2', 'NUMBER'
def grid(block, title, n, sql_, cols, empty):
    return dict(key='8700:plug:' + block, block=block, title=title, seq=n * 10, parent=R_TABS, uid='87000000%02d10' % n,
                sql=sql_, items=SEARCH_SUBMIT, empty=empty, cols=[('ROW_ID', None, V, 'pk')] + cols,
                src='SPSS8700.%s (query only, tab page CG$M_TAB_1_PAGE_%d; POST-QUERY names = joins)' % (block, n))
GRIDS = [
    grid('VSSL_MFSTS', 'المانفيست', 1, MFSTS_SQL, [
        ('MFST_NBR', 'رقم المانفيست', N, T), ('MFST_YEAR', 'لسنة', N, T), ('MFST_DT', 'تاريخ المانفيست', V, T),
        ('SHPG_AGNT_NBR2', 'الوكيل الملاحي', N, T), ('AGNT_ARBC_NAME2', 'اسم الوكيل', V, T), ('SHIP_CD', 'الباخرة', N, T),
        ('L_SHP_VSSL_ARBC_NAME', 'اسم الباخرة', V, T), ('L_SHP_NTLY_CTRY_CD', 'جنسيتها', N, T),
        ('L_CTRY_CRTY_ARBC_NAME', 'الدولة', V, T), ('VYG_NBR', 'رقم الرحلة', V, T), ('ARRVL_DT', 'تاريخ الوصول', V, T),
        ('UNLD_DT', 'تاريخ التفريغ', V, T), ('MFST_STG_CD', 'حالة المانفيست', V, T)], 'لا توجد مانفيستات'),
    grid('VSSL_CNTNRS', 'الحاويات', 2, CNTNRS_SQL, [
        ('MFST_NBR', 'رقم المانفيست', N, T), ('MFST_DT', 'تاريخه', V, T), ('CNTNR_SEQ', 'مسلسل الحاوية', N, T),
        ('CNTNR_MRK', 'العلامة المميزة', V, T), ('CNTNR_TYPE_CD', 'نوع الحاوية', N, T), ('CNTNR_TYPE', 'وصف النوع', V, T),
        ('ACTL_TARE_WT', 'الوزن الفارغ', N, T), ('STRG_LOC_CD', 'التخزين', V, T), ('GOODS_WT', 'وزن البضاعة', N, T),
        ('SHPG_AGNT_NBR', 'وكيل الشحن', N, T), ('AGNT_ARBC_NAME', 'اسم الوكيل', V, T),
        ('SHPMT_TYPE_CD', 'نوع الأرسالية', V, T), ('CNTNR_RMRKS', 'ملاحظات', V, T)], 'لا توجد حاويات'),
    grid('VSSL_BLS', 'البوالص', 3, BLS_SQL, [
        ('MFST_NBR', 'المانفيست', N, T), ('MFST_DT', 'تاريخــه', V, T), ('BL_SEQ', 'المسلسل', N, T), ('VB_TYPE', 'نوعها', V, T),
        ('BL_NBR', 'الرقم الأصلي', V, T), ('SHPG_AGNT_NBR', 'وكيـل الشـحن', N, T), ('AGNT_ARBC_NAME', 'اسم الوكيل', V, T),
        ('BL_SHPR_NAME', 'شاحن أجنبي', V, T), ('OWNER_NBR', 'المــــــــــالك', N, T), ('L_BO_OWNER_NAME', 'اسم المالك', V, T),
        ('L_BO_IMPR_NBR', 'المستورد', N, T), ('CTRY_CD', 'بـــلد الشـحن', N, T), ('CRTY_ARBC_NAME', 'اسم البلد', V, T),
        ('FRGN_PORT_CD', 'ميناء الشحن', V, T), ('PORT_ENG_NAME', 'اسم الميناء', V, T), ('DLVRY_PORT_CD', 'جمرك التسليم', N, T),
        ('PORT_NAME', 'اسم جمرك التسليم', V, T), ('SHPMT_TYPE_CD', 'نوع الارسالية', V, T),
        ('BL_SHPMT_GNRL_DESC', 'الوصـــــــــف', V, T), ('STRG_LOC_CD', 'موقع التخزين', V, T),
        ('BL_TOT_KG_WGT', 'وزن اجمالي', N, T), ('BL_TOT_ITEMS', 'عدد الأصناف', N, T), ('BL_CNTNRS_QTY', 'عدد الحاويات', N, T),
        ('BL_UNLD_DT', 'تاريخ التفريغ', V, T), ('BL_RMRKS', 'ملاحــــــظات', V, T), ('PNLTY_STA', 'نقص أو زيادة', V, T),
        ('BL_STA_CD', 'الحـــــــــــالة', V, T), ('BL_STG_CD', 'المرحــــــــلة', V, T)], 'لا توجد بوالص'),
    grid('VSSL_BL_ITEMS', 'الأصناف', 4, ITEMS_SQL, [
        ('MFST_NBR', 'رقم المانفيست', N, T), ('MFST_DT', 'تاريخه', V, T), ('BL_SEQ', 'مسلسل البوليصة', N, T),
        ('ITEM_SEQ', 'مسلسل الصنف', N, T), ('GDS_TYPE_CD', 'نوع البضاعة', N, T), ('GDS_TYPE_DESC', 'وصف النوع', V, T),
        ('ITEM_GDS_DESC', 'الوصف', V, T), ('PKG_TYPE_CD', 'نوع الطرد', N, T), ('PKG_TYPE_DESC', 'وصف الطرد', V, T),
        ('ITEM_MARK', 'علامة/شاسيه', V, T), ('CNTNR_SEQ', 'حاوية', N, T), ('L_VC_CNTNR_MRK', 'علامة الحاوية', V, T),
        ('REGSTRD_QTY', 'كمية مسجلة', N, T), ('ACTL_QTY', 'كمية فعلية', N, T), ('REGSTRD_WT', 'وزن مسجل', N, T),
        ('ACTL_WGT', 'الوزن الفعلي', N, T), ('STRG_LOC_CD', 'موقع التخزين', V, T), ('DANGER_STA_CD', 'الخطورة', V, T)],
        'لا توجد أصناف'),
    grid('BL_OWNER', 'الملاك', 5, OWNER_SQL, [
        ('MFST_NBR', 'رقم المانفيست', N, T), ('MFST_DT', 'تاريخـه', V, T), ('OWNER_NBR', 'رقم المالك', N, T),
        ('OWNER_NAME', 'اسم المالك', V, T), ('OWNER_ADRS', 'العنوان', V, T), ('IMPR_NBR', 'الرقم الجمركي', N, T),
        ('ARBC_IMPR_NAME', 'اسم المستورد', V, T), ('FP_CTRY_CD', 'بلد التسليم', N, T), ('CRTY_ARBC_NAME', 'اسم البلد', V, T),
        ('FP_PORT_CD', 'ميناء التسليم', V, T), ('FP_PORT_ENG_NAME', 'اسم الميناء', V, T)], 'لا يوجد ملاك'),
]

PROCESSES = [
    ('BEFORE_HEADER', 20, 'P0_PAGE_PK CHECK', ':P0_PAGE_PK := NULL;  -- inquiry page: no record key', None,
     'f345 P0_PAGE_PK CHECK - query-only inquiry'),
    ('BEFORE_HEADER', 40, 'PARAMETERS',
     ":P8700_MODULE_ID := FORMS_APX.GET_MODULE_ID(P_MODULE_ID => :P8700_MODULE_ID, FORM_NAME => 'SPSS8700');", None,
     'f345 module id'),
    ('BEFORE_HEADER', 60, 'WHEN-NEW-RECORD-INSTANCE',
     'SPSS8700.WHEN_NEW_RECORD_INSTANCE(P_PORT_CD => :P8700_PORT_CD, P_PORT_NAME => :P8700_PORT_NAME, '
     'P_CURR_PORT_CD => :P_CURR_PORT_CD);', None, 'SEARCH_PERIOD.WHEN-NEW-RECORD-INSTANCE (port of the user)'),
    ('BEFORE_HEADER', 100, 'HEADER TITLE',
     "FORMS_APX.HEADER_TITLE(P_MODULE_ID => :P8700_MODULE_ID, P_HERO_TITLE => :P8700_HERO_TITLE, DEFAULT_TITLE => '%s');"
     % TITLE, None, 'f345 hero title'),
]

def FOS(code, submit, ret=()):
    return dict(action='FOS', code=code, submit=list(submit), ret=list(ret))

REFRESH = [dict(action='NATIVE_REFRESH', region=g['key']) for g in GRIDS]
SEARCH_ACTIONS = [FOS('SPSS8700.SEARCH_CHECK(P_PORT_CD => :P8700_PORT_CD, P_MFST_TYPE => :P8700_MFST_TYPE, '
                      'P_PERIOD_STRT => :P8700_PERIOD_STRT, P_PERIOD_END => :P8700_PERIOD_END);',
                      ['P8700_PORT_CD', 'P8700_MFST_TYPE', 'P8700_PERIOD_STRT', 'P8700_PERIOD_END'])] + REFRESH
DETAIL_ITEMS = [PI + n for n in DETAIL_NAMES]
BL_ROW_JS = ("var r = this.data && this.data.selectedRecords && this.data.selectedRecords[0]; "
             "$s('P8700_BL_ROW_ID', r ? this.data.model.getValue(r, 'ROW_ID') : '', null, true);")

def DATE_CHECK(item):
    return FOS('FORMS_APX.CHECK_ERROR(FORMS_APX.HIJRI_DATE_ERROR(:%s));' % item, [item])

DAS = [
    ('CURRENT TAB', 'ready', None, None, True, [dict(action='JS', code='var t = ["VSSL_MFSTS", "VSSL_CNTNRS", "VSSL_BLS", "VSSL_BL_ITEMS", "BL_OWNER"], f = function () { var v = ""; $(".t-Tabs-item.is-active .t-Tabs-link").each(function () { var h = (this.getAttribute("href") || "").replace(/^#SR_/, ""); if (t.indexOf(h) > -1) { v = h; } }); $s("P8700_CURRENT_TAB", v); }; setTimeout(f, 0); $(document).on("click", ".t-Tabs-link", function () { setTimeout(f, 0); });')],
     'CG$M_TAB_1 WHEN-TAB-PAGE-CHANGED (:GLOBAL.CUR_TAB) -> P8700_CURRENT_TAB, read by PU ADJ_FUNS (functions menu)'),
    ('PORT_CD WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P8700_PORT_CD'), None, False,
     [dict(action='NATIVE_CLEAR', items='P8700_PORT_NAME')],
     'SEARCH_PERIOD.PORT_CD.WHEN-VALIDATE-ITEM (name = Additional Output; the port check runs in SEARCH_CHECK)'),
    ('PERIOD_STRT WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P8700_PERIOD_STRT'), None, False,
     [DATE_CHECK('P8700_PERIOD_STRT')], 'SEARCH_PERIOD.PERIOD_STRT.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE)'),
    ('PERIOD_END WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P8700_PERIOD_END'), None, False,
     [DATE_CHECK('P8700_PERIOD_END')], 'SEARCH_PERIOD.PERIOD_END.WHEN-VALIDATE-ITEM (HIJDATE.VALID_HIJ_DATE)'),
    ('SEARCH', 'click', ('BUTTON', '8700:btn:SEARCH'), None, False, SEARCH_ACTIONS,
     'KEY-EXEQRY / EXECUTE_QUERY of the blocks with the SEARCH_PERIOD criteria (CG$M_TAB_1 blocks)'),
    ('ITEM_MARK KEY-NEXT-ITEM', 'keyup', ('ITEM', 'P8700_ITEM_MARK'), ('JAVASCRIPT_EXPRESSION', 'this.browserEvent.which === 13'),
     False, SEARCH_ACTIONS, 'SEARCH_PERIOD.ITEM_MARK.KEY-NEXT-ITEM (EXECUTE_QUERY of the marked block)'),
    ('VSSL_BLS SELECTION', 'NATIVE_IG|REGION TYPE|interactivegridselectionchange', ('REGION', '8700:plug:VSSL_BLS'), None,
     False, [dict(action='JS', code=BL_ROW_JS),
             FOS('SPSS8700.BL_DETAILS(P_BL_ROW_ID => :P8700_BL_ROW_ID, P_PORT_CD => :P8700_PORT_CD, '
                 'P_MFST_TYPE => :P8700_MFST_TYPE, P_CURR_PORT_CD => :P_CURR_PORT_CD, ' +
                 ', '.join('P_%s => :P8700_%s' % (n, n) for n in DETAIL_NAMES) + ');',
                 ['P8700_BL_ROW_ID', 'P8700_PORT_CD', 'P8700_MFST_TYPE'], DETAIL_ITEMS)],
     'VSSL_BLS.POST-QUERY (PU FILL_STRG_REQ / FILL_VYG / FILL_LOAD_PERMIT / FILL_DLVY_ORDER / FILL_DCLTN) of the current BL'),
]

gen_common.load(globals(), 'body')


def header():
    return '''-- =============================================================================
-- REVIEW BEFORE IMPORT
-- File        : apex/SPSS8700/f345_spss8700.sql
-- Generated by: Claude Code (scripts/gen_apex_spss8700.py, step 04), %s, form SPSS8700 (%s)
-- Target      : Oracle APEX 21.2 (export version 2021.10.15), Oracle Database 12.1.0.2, application 203530 (SPSS)
-- Standard    : CLAUDE.md 4b / 4c / 4d: static region SEARCH_PERIOD + Tabs Containers CG_M_TAB_1 (5 read-only grids)
--               and CG_TAB_1 (BL details); one-line calls into package SPSS8700 (version 001), FORMS_APX, LOV_APX (060,
--               unchanged). Reuses the page group SPSS and the LOVs %s. No search page, no DML.
-- Placeholders: __WORKSPACE_ID__, __APP_ID__, __SCHEMA_NAME__, __ID_OFFSET__ (filled by scripts/build_full_app.py)
-- Status      : NOT IMPORTED.
-- =============================================================================
prompt --application/set_environment
set define off verify off feedback off
whenever sqlerror exit sql.sqlcode rollback
--------------------------------------------------------------------------------
begin
wwv_flow_api.component_begin (
 p_version_yyyy_mm_dd=>'2021.10.15'
,p_release=>'21.2.0'
,p_default_workspace_id=>__WORKSPACE_ID__
,p_default_application_id=>__APP_ID__
,p_default_id_offset=>__ID_OFFSET__
,p_default_owner=>'__SCHEMA_NAME__'
);
end;
/
''' % (DATE, TITLE, ', '.join(REUSED_LOVS))

def main_page():
    P_ = []
    A = P_.append
    A('wwv_flow_api.remove_page (p_flow_id=>wwv_flow.g_flow_id, p_page_id=>%d);' % PG)
    A(call('create_page', [
        ('p_id', str(PG)), ('p_user_interface_id', fid('UI')), ('p_name', q(FORM)), ('p_alias', q(FORM)),
        ('p_step_title', q('&SYS_ANAME.')), ('p_warn_on_unsaved_changes', q('N')), ('p_autocomplete_on_off', q('OFF')),
        ('p_group_id', 'wwv_flow_api.id(%s)' % PAGE_GROUP_SPSS), ('p_step_template', fid('PAGE_MAIN')),
        ('p_page_css_classes', q('zf')), ('p_page_template_options', q('#DEFAULT#')), ('p_protection_level', q('C')),
        ('p_page_comment', src('SPSS8700.fmb (window CGSO$WINDOW_1, canvas CG$PAGE_1 + tab canvases CG$M_TAB_1 / CG$TAB_1) / spec 2')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: SPSS8700.fmb - spec 2 / f345 standard 4'))
    hero = ('<div class="cg-hero-row"><div class="cg-hero-top"><span class="cg-hero-ic fa fa-search" aria-hidden="true"></span>'
            '<div><div class="cg-hero-k">استعلامات المانفيست</div><div class="cg-hero-t">&P8700_HERO_TITLE.</div>'
            '<div class="cg-hero-d">المانفيست والحاويات والبوالص والأصناف والملاك</div></div></div></div>')
    nid(R_HERO, 1)
    A(call('create_page_plug', [
        ('p_id', ref(R_HERO)), ('p_plug_name', q('الهيدر')), ('p_region_name', q('TITLE')),
        ('p_region_css_classes', q('cg-hero')), ('p_region_template_options', q('#DEFAULT#')), ('p_plug_template', fid('REGION_HERO')),
        ('p_plug_display_sequence', '5'), ('p_plug_source', q(hero)), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')), ('p_plug_comment', src('SPSS8700.TITLE (OLB) -> f345 hero / spec 3'))]))
    nid(R_SEARCH, 1)
    A(call('create_page_plug', [
        ('p_id', ref(R_SEARCH)), ('p_plug_name', q('معايير البحث')), ('p_region_name', q('SEARCH_PERIOD')),
        ('p_region_css_classes', q('zatca-forms cg-form cg-card')), ('p_region_template_options', q('#DEFAULT#')),
        ('p_plug_template', fid('REGION_FORM')), ('p_plug_display_sequence', '10'), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')),
        ('p_plug_comment', src('SPSS8700.SEARCH_PERIOD (control block, query criteria) / spec 3'))]))
    A(button(PG, '8700:btn:SEARCH', R_SEARCH, 10, 'SEARCH_PERIOD_QUERY', 'بحث', 'fa-search', 'cg-b-search', 'DEFINED_BY_DA',
             'SPSS8700 KEY-EXEQRY (execute the query of the blocks) / spec 3'))
    A(tabs_region(PG, R_TABS, 'نتائج البحث', 'CG_M_TAB_1', 20, None,
                  'SPSS8700 tab canvas CG$M_TAB_1 (5 tab pages, one query-only block each) -> Tabs Container / spec 2'))
    for g in GRIDS:
        P_.extend(list_grid(PG, g, g['parent'], None))
    A(tabs_region(PG, R_DTABS, 'بيانات البوليصة المختارة', 'CG_TAB_1', 30, None,
                  'SPSS8700 tab canvas CG$TAB_1 (items of VSSL_BLS filled by POST-QUERY FILL_*) -> Tabs Container / spec 2'))
    for i, (sid, title, cond, items) in enumerate(DETAIL_PAGES, 1):
        A(static_region('8700:plug:' + sid, title, sid, i * 10, R_DTABS,
                        'SPSS8700 tab page %s (VSSL_BLS non-database items)%s / spec 3'
                        % (sid.replace('CG_', 'CG$'), '; hidden for port 34 (WHEN-NEW-RECORD-INSTANCE)' if cond else ''),
                        cond))
    for i, it in enumerate(SEARCH_ITEMS, 1):
        A(page_item(PG, R_SEARCH, i * 10, it))
    seq = 0
    for sid, title, cond, items in DETAIL_PAGES:
        for j, (n, label) in enumerate(items):
            seq += 10
            A(page_item(PG, '8700:plug:' + sid, seq, dict(
                name=PI + n, kind='NATIVE_TEXT_FIELD', label=label, newline=(j % 2 == 0), span=6 if label is None else 3,
                comment='Source: SPSS8700.VSSL_BLS.%s (non-database, not enterable; SPSS8700.BL_DETAILS)' % n)))
    for i, it in enumerate(HERO_ITEMS, 1):
        A(page_item(PG, R_HERO, i * 10, it))
    for point, seq_, name, code, cond_, s in PROCESSES:
        A(process('8700:proc:%s:%s' % (point, name), seq_, point, name, code, cond_, 'SPSS8700 ' + s + ' / spec 8'))
    for n, d in enumerate(DAS, 1):
        A(da(PG, n, *d))
    return block('application/pages/page_08700', '\n'.join(P_))

def lock(text):
    """the not-enterable items (Forms Enabled = false): readonly Text Field, still submitted"""
    def f(m):
        b = m.group(0)
        nm = re.search(r"p_name=>'([A-Z0-9_]+)'", b).group(1)
        if nm in READONLY_ITEMS and 'p_tag_attributes' not in b:
            b = b.replace(",p_display_as=>'NATIVE_TEXT_FIELD'",
                          ",p_display_as=>'NATIVE_TEXT_FIELD'\n,p_tag_attributes=>'readonly tabindex=\"-1\"'")
        if nm in ('P8700_BL_NBR', 'P8700_CNTNR_MARK') and "p_attribute_03=>'UPPER'" not in b:   # CIC_OLB Case Upper
            b = b.replace(",p_attribute_02=>'N'", ",p_attribute_02=>'N'\n,p_attribute_03=>'UPPER'", 1)
        return b
    return re.sub(r'wwv_flow_api\.create_page_item\(.*?\n\);', f, text, flags=re.S)

def gen():
    out = [header()]
    out.extend(shared_components())
    out.append(main_page())
    out.append('''prompt --application/end_environment
begin
wwv_flow_api.component_end;
end;
/
set verify on feedback on define on
prompt  ...done
''')
    text = lock('\n'.join(out))
    text = lock_items.fix(text) if hasattr(lock_items, 'fix') else text
    text = never_process.fix(ig_sort.fix(search_page.fix(client_condition.fix(items_to_submit.fix(readonly_text.fix(text))))))
    text = tabs_container.fix(text)
    text = ig_column_action.fix(text)
    text = static_ids.fix(ig_popup_lov.fix(text))
    text = page_popup_lov.fix(text)
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, 'w', encoding='utf-8', newline='\n') as f:
        f.write(text)
    return text

if __name__ == '__main__':
    sys.stdout.reconfigure(encoding='utf-8')
    t = gen()
    probs, counts, ph = selfcheck(t)
    print('written', OUT, len(t.splitlines()), 'lines')
    for k_, v in counts.items():
        print('  %-32s %d' % (k_, v))
    print('placeholders:', ', '.join(ph))
    os.makedirs(os.path.join(ROOT, 'work', FORM, 'step04'), exist_ok=True)
    json.dump(sorted(UNCERTAIN), open(os.path.join(ROOT, 'work', FORM, 'step04', 'uncertain.json'), 'w'), indent=1)
    print('problems:', probs or 'none')
    if probs:
        sys.exit(1)
