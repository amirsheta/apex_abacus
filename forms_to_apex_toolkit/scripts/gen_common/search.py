# -*- coding: utf-8 -*-
"""gen_common part 'search' (user request 2026-12-17): the search page <page>01 of a page that had none.

The page 0 SEARCH button opens <page>01 (P0_SEARCH_URL) and is shown only when that page exists
(scripts/report_toolbar.py). This builder copies the search page of SPSS5100 (510001, search_page_block):
one search text over all columns, every row on opening (CLEAR SEARCH added by search_page.fix), no ORDER BY and
no sorting, the link column opens the main page with P0_PAGE_PK = URL-safe ROWID (TRANSLATE '+/' -> '-_'; the page
decodes it with FORMS_APX.ROWID_FROM_URL).

Load it after 'body' (or after the generator's own writers), then call
    search_page_for(spec)  ->  the page block text
spec: title      region / grid title (Arabic)
      block      grid static name (<TABLE>_SEARCH)
      sql        search SQL: columns ROW_ID (URL-safe) + the shown columns; binds :P<page>01_SEARCH and the parameters
      cols       [(column, heading, data type, kind pk / link / text)]
      parameters [(name, PL/SQL expression)]  ->  hidden items P<page>01_<name> set Before Header
      link       target of the link column (f?p=... P0_PAGE_PK:&ROW_ID.)
      source     comment: what the search lists
"""


def search_page_for(spec):
    P_ = []
    A = P_.append
    pg = PG * 100 + 1
    pi = 'P%d_' % pg
    names = [n for n, _ in spec['parameters']]
    A('wwv_flow_api.remove_page (p_flow_id=>wwv_flow.g_flow_id, p_page_id=>%d);' % pg)
    A(call('create_page', [
        ('p_id', str(pg)), ('p_user_interface_id', fid('UI')), ('p_name', q(FORM + '_SEARCH')), ('p_alias', q(FORM + '-SEARCH')),
        ('p_page_mode', q('MODAL')), ('p_step_title', q('&SYS_ANAME.')), ('p_warn_on_unsaved_changes', q('N')),
        ('p_autocomplete_on_off', q('OFF')), ('p_group_id', 'wwv_flow_api.id(%s)' % PAGE_GROUP_SPSS),
        ('p_page_css_classes', q('zf')), ('p_page_template_options', q('#DEFAULT#')), ('p_dialog_height', q('800')),
        ('p_dialog_width', q('1800')), ('p_protection_level', q('C')), ('p_first_item', q('AUTO_FIRST_ITEM')),
        ('p_page_comment', src('page 0 SEARCH of %s (user request 2026-12-17: search page for a page without one; '
                               'pattern 510001)' % FORM)),
        ('p_last_upd_yyyymmddhh24miss', q('20261217000000'))], 'Source: f345 search page <page>01 (page 0 SEARCH)'))
    crit = '%d:plug:CRIT' % pg
    nid(crit, 1)
    A(call('create_page_plug', [
        ('p_id', ref(crit)), ('p_plug_name', q(spec['title'])), ('p_region_name', q(spec['block'] + '_CRITERIA')),
        ('p_region_css_classes', q('zatca-forms cg-form')), ('p_region_template_options', q('#DEFAULT#')),
        ('p_plug_template', fid('REGION_HERO')), ('p_plug_display_sequence', '10'), ('p_attribute_01', q('N')),
        ('p_attribute_02', q('TEXT')), ('p_attribute_03', q('Y')),
        ('p_plug_comment', src('one search text over all columns (pattern 510001)'))]))
    g = dict(key='%d:plug:IG' % pg, block=spec['block'], title=spec['title'], seq=20, uid='%d000201' % pg,
             empty='لا توجد نتائج', sql=spec['sql'], items=','.join([pi + 'SEARCH'] + [pi + n for n in names]),
             cols=spec['cols'], src=spec['source'] + '; one search text over all columns, every row until a search narrows it')
    P_.extend(list_grid(pg, g, None, spec['link'], search=True))
    A(page_item(pg, crit, 10, dict(name=pi + 'SEARCH', kind='NATIVE_TEXT_FIELD', label='بحث في كل الأعمدة', maxlen=200, span=6,
                                   comment='Source: search text over every shown column (pattern 510001)')))
    for i, n in enumerate(names, 2):
        A(page_item(pg, crit, i * 10, dict(name=pi + n, kind='NATIVE_HIDDEN', value_protected='Y',
                                            comment='Source: search parameter %s (process PARAMETERS)' % n)))
    if spec['parameters']:
        code = '\n'.join(['-- search parameters of %s (after CLEAR SEARCH)' % FORM] +
                         [':%s%s := %s;' % (pi, n, e) for n, e in spec['parameters']])
        A(process('%d:proc:PARAMETERS' % pg, 20, 'BEFORE_HEADER', 'PARAMETERS', code, None,
                  '%s search parameters (user request 2026-12-17)' % FORM))
    for b, seq, label, icon, css in [('SEARCH', 20, 'بحث', 'fa-search', 'cg-b-search'),
                                     ('CLEAR', 30, 'مسح البحث', 'fa-eraser', 'cg-b-clear')]:
        A(button(pg, '%d:btn:%s' % (pg, b), crit, seq, b, label, icon, css, 'DEFINED_BY_DA',
                 '%s search page %s (pattern 510001)' % (FORM, b)))
    refresh = [('p_action', q('NATIVE_REFRESH')), ('p_affected_elements_type', q('REGION')), ('p_affected_region_id', ref(g['key']))]
    for ek, name, seq, trig, extra, acts, s in [
            ('%d:da:SEARCH' % pg, 'SEARCH', 10,
             [('p_triggering_element_type', q('BUTTON')), ('p_triggering_button_id', ref('%d:btn:SEARCH' % pg))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('click'))], [refresh], 'search (pattern 510001)'),
            ('%d:da:SEARCH KEY-ENTER' % pg, 'SEARCH KEY-ENTER', 12,
             [('p_triggering_element_type', q('ITEM')), ('p_triggering_element', q(pi + 'SEARCH')),
              ('p_triggering_condition_type', q('JAVASCRIPT_EXPRESSION')), ('p_triggering_expression', q('this.browserEvent.which === 13'))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('keyup'))], [refresh],
             'Enter in the search text (f345 AGR1100_SEARCH keyup pattern)'),
            ('%d:da:CLEAR' % pg, 'CLEAR WHEN-BUTTON-PRESSED', 15,
             [('p_triggering_element_type', q('BUTTON')), ('p_triggering_button_id', ref('%d:btn:CLEAR' % pg))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('click'))],
             [[('p_action', q('NATIVE_CLEAR')), ('p_affected_elements_type', q('ITEM')), ('p_affected_elements', q(pi + 'SEARCH'))], refresh],
             'new search criteria (pattern 510001)')]:
        nid(ek, 8)
        A(call('create_page_da_event', [('p_id', ref(ek)), ('p_name', q(name)), ('p_event_sequence', str(seq))] + trig + extra
               + [('p_da_event_comment', src(s))]))
        for i, a in enumerate(acts, 1):
            nid('%s:%d' % (ek, i * 10), 9)
            A(call('create_page_da_action', [('p_id', ref('%s:%d' % (ek, i * 10))), ('p_event_id', ref(ek)), ('p_event_result', q('TRUE')),
                                             ('p_action_sequence', str(i * 10)), ('p_execute_on_page_init', q('N'))] + a))
    A(hide_toolbar(pg, 20))
    return block('application/pages/page_%d' % pg, '\n'.join(P_))


def declaration_search(where, port_item='P_CURR_PORT_CD', note=''):
    """search spec over DECLARATIONS (pages 5101, 5102, 7502, 7504): number, date, type, status, importer"""
    pi = 'P%d_' % (PG * 100 + 1)
    return dict(
        title='البيانات الجمركية', block='DECLARATIONS_SEARCH',
        sql='\n'.join([
            '-- declarations the page accepts (%s); port of the user (99 = every port). One optional search text;' % note,
            '-- no ORDER BY and no sorting (search page rule).',
            'SELECT x.*',
            "  FROM (SELECT TRANSLATE(ROWIDTOCHAR(d.ROWID), '+/', '-_') AS row_id,   -- URL-safe: a '+' in f?p arrives as a space",
            '               d.dcltn_nbr, FORMS_APX.HIJRI_TEXT(d.dcltn_dt) AS dcltn_dt, d.dcltn_isn, dt.type_name, ds.dcltn_sta_desc,',
            "               NVL(imp.arbc_impr_name, 'غير معروف') AS impr_name",
            '          FROM declarations d, dcltn_types dt, dcltn_status ds, importers imp',
            '         WHERE d.port_cd = NVL(:%sP_PORT_CD, d.port_cd)' % pi,
            '           AND %s' % where,
            '           AND dt.type_id (+) = d.dcltn_type_cd',
            '           AND ds.dcltn_sta_cd (+) = d.dcltn_sta_cd AND ds.dcltn_type_cd (+) = d.dcltn_type_cd',
            '           AND imp.port_cd (+) = d.port_cd',
            '           AND imp.impr_nbr (+) = CASE WHEN d.dcltn_type_cd IN (1, 2) THEN d.impr_nbr ELSE d.agent_nbr END) x',
            " WHERE (:%sSEARCH IS NULL OR INSTR(UPPER(x.dcltn_nbr || '|' || x.dcltn_dt || '|' || x.dcltn_isn || '|' ||" % pi,
            "                   x.type_name || '|' || x.dcltn_sta_desc || '|' || x.impr_name), UPPER(TRIM(:%sSEARCH))) > 0)" % pi]),
        cols=[('ROW_ID', None, 'VARCHAR2', 'pk'), ('DCLTN_NBR', 'رقم البيان', 'NUMBER', 'link'),
              ('DCLTN_DT', 'تاريخ البيان', 'VARCHAR2', 'text'), ('DCLTN_ISN', 'الرقم المبدئي', 'NUMBER', 'text'),
              ('TYPE_NAME', 'نوع البيان', 'VARCHAR2', 'text'), ('DCLTN_STA_DESC', 'حالة البيان', 'VARCHAR2', 'text'),
              ('IMPR_NAME', 'المستورد/المصدر', 'VARCHAR2', 'text')],
        parameters=[('P_PORT_CD', 'CASE WHEN NVL(:%s, 99) <> 99 THEN :%s END' % (port_item, port_item))],
        link='f?p=&APP_ID.:%d:&SESSION.::&DEBUG.::P0_PAGE_PK:&ROW_ID.' % PG,
        source='DECLARATIONS (%s) of the port of the user' % note)


def storage_request_search():
    """search spec over BA_STRG_REQS (pages 4121, 4130, 4140), as the search page 412001 of SPSS4120"""
    pi = 'P%d_' % (PG * 100 + 1)
    return dict(
        title='طلبات الإيداع', block='BA_STRG_REQS_SEARCH',
        sql='\n'.join([
            '-- storage requests of the port of the user (99 = every port), as 412001 (LOV_BA_STRG_REQS). One optional',
            '-- search text; no ORDER BY and no sorting (search page rule).',
            'SELECT x.*',
            "  FROM (SELECT TRANSLATE(ROWIDTOCHAR(bsr.ROWID), '+/', '-_') AS row_id,   -- URL-safe: a '+' in f?p arrives as a space",
            '               bsr.strg_req_nbr, FORMS_APX.HIJRI_TEXT(bsr.strg_req_dt) AS strg_req_dt, bsr.owner_name,',
            '               gdo.rv_meaning AS goods_origin, dir.rv_meaning AS strg_direction, sta.rv_meaning AS req_sta',
            '          FROM ba_strg_reqs bsr, cg_ref_codes gdo, cg_ref_codes dir, cg_ref_codes sta',
            '         WHERE bsr.port_cd = NVL(:%sP_PORT_CD, bsr.port_cd)' % pi,
            "           AND gdo.rv_domain (+) = 'BA_GDS_ORIGINS' AND gdo.rv_low_value (+) = TO_CHAR(bsr.goods_origin_cd)",
            "           AND dir.rv_domain (+) = 'BA_DIRECTION_TYPES' AND dir.rv_low_value (+) = TO_CHAR(bsr.strg_direction_cd)",
            "           AND sta.rv_domain (+) = 'REQUEST_STATUS' AND sta.rv_low_value (+) = TO_CHAR(bsr.req_sta_cd)) x",
            " WHERE (:%sSEARCH IS NULL OR INSTR(UPPER(x.strg_req_nbr || '|' || x.strg_req_dt || '|' || x.owner_name || '|' ||" % pi,
            "                   x.goods_origin || '|' || x.strg_direction || '|' || x.req_sta), UPPER(TRIM(:%sSEARCH))) > 0)" % pi]),
        cols=[('ROW_ID', None, 'VARCHAR2', 'pk'), ('STRG_REQ_NBR', 'رقم الطلب', 'NUMBER', 'link'),
              ('STRG_REQ_DT', 'تاريخ الطلب', 'VARCHAR2', 'text'), ('OWNER_NAME', 'اسم المالك', 'VARCHAR2', 'text'),
              ('GOODS_ORIGIN', 'جهة ورود البضاعة', 'VARCHAR2', 'text'), ('STRG_DIRECTION', 'الغرض من الايداع', 'VARCHAR2', 'text'),
              ('REQ_STA', 'حالة الطلب', 'VARCHAR2', 'text')],
        parameters=[('P_PORT_CD', 'CASE WHEN NVL(:P_CURR_PORT_CD, 99) <> 99 THEN :P_CURR_PORT_CD END')],
        # clear cache of the page: its caller parameters P<page>_P_* would run PARAMETERS ENTRY over the chosen request
        link='f?p=&APP_ID.:%d:&SESSION.::&DEBUG.:%d:P0_PAGE_PK:&ROW_ID.' % (PG, PG),
        source='BA_STRG_REQS of the port of the user (as 412001)')

