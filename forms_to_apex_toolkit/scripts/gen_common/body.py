"""gen_common/body.py - shared code of the SPSS page generators (split from gen_apex_spss4200.py, 2026-12-05).
Not imported as a module: gen_common.load(globals(), 'body') runs it in the generator's namespace, so every name works
exactly as when it was written in the generator. Load it after the form data (LOVS, MESSAGES, ...): defines the wwv_flow_api writers (q, page_item, da, process, ig_region, editable_grid, list_grid, ...), shared_components and selfcheck.
"""
# ============================================================================= helpers (cloned from gen_apex_spss4140.py; page_item of gen_apex_spss3120.py)
def q(s):
    """SQL literal; non-ASCII text -> unistr() as in a real APEX export."""
    if s is None:
        return 'null'
    s = str(s)
    if all(ord(ch) < 128 for ch in s):
        return "'" + s.replace("'", "''") + "'"
    out = []
    for ch in s:
        o = ord(ch)
        out.append('\\005C' if ch == '\\' else "''" if ch == "'" else ch if o < 128 else '\\%04X' % o)
    return "unistr('" + ''.join(out) + "')"
def lit(s):
    """long literal: lines joined with wwv_flow_string.join, pieces < 3000 chars"""
    if s is None:
        return 'null'
    if len(s) <= 3000 and '\n' not in s:
        return q(s)
    lines = []
    for line in s.split('\n'):
        parts = [line[i:i + 3000] for i in range(0, len(line), 3000)] or ['']
        lines.append('\n||'.join(q(p) for p in parts))
    return 'wwv_flow_string.join(wwv_flow_t_varchar2(\n' + ',\n'.join(lines) + '))'
_ids = {}
def nid(key, kind):
    """deterministic id <page or shared base><kind 2><seq 6>"""
    if key in _ids:
        return _ids[key]
    page = key.split(':')[0]
    # page-based ids get the SPSS prefix 8 and a trailing 0 (pages 2110 / 211001 exist in 202530 as IMPR2110):
    # 2110 -> 821100..., 211001 -> 82110010...; shared components 82110... (13 digits, never the same length)
    base = int('8' + page + '0') if page.isdigit() and page != str(SHARED_BASE) else SHARED_BASE
    n = sum(1 for k in _ids if k.split(':')[0] == page and _ids[k][len(str(base)):len(str(base)) + 2] == '%02d' % kind) + 1
    _ids[key] = '%d%02d%06d' % (base, kind, n * 10)
    return _ids[key]
def ref(key):
    if key not in _ids:
        raise KeyError('undefined id ' + key)
    return 'wwv_flow_api.id(%s)' % _ids[key]
def fid(name):
    return 'wwv_flow_api.id(%s)' % F345[name]
def call(proc, params, comment=None):
    lines = ['-- ' + comment] if comment else []
    lines.append('wwv_flow_api.%s(' % proc)
    first = True
    for k, v in params:
        if v is None or v == 'null':
            continue
        lines.append('%s%s=>%s' % (' ' if first else ',', k, v))
        first = False
    lines.append(');')
    return '\n'.join(lines)
def block(title, body):
    return 'prompt --%s\nbegin\n%s\nend;\n/\n' % (title, body)
src = lambda s: q('Source: ' + s)
UNCERTAIN = set()
def page_item(page, plug_key, seq, it, form_region=False):
    """create_page_item: attributes as gen_apex_impr1140.page_item (+ Hijri text field and textarea of gen_apex_impr1110)
       it: name, kind, label, column, data_type, pk, req, lov, lov_null, default, mask, maxlen, read_only, hijri, send,
           value_protected, protect, span, newline, hidden_column, comment"""
    name, k = it['name'], it['kind']
    p = [('p_id', 'wwv_flow_api.id(%s)' % nid('%s:item:%s' % (page, name), 4)), ('p_name', q(name))]
    if form_region and it.get('column'):
        p.append(('p_source_data_type', q(it['data_type'])))
        if it.get('pk'):
            p.append(('p_is_primary_key', 'true'))
    if it.get('req'):
        p.append(('p_is_required', 'true'))
    p += [('p_item_sequence', str(seq)), ('p_item_plug_id', ref(it.get('region') or plug_key))]
    if form_region and it.get('column'):
        p.append(('p_item_source_plug_id', ref(plug_key)))
    p += [('p_item_default', q(it.get('default'))), ('p_prompt', q(it.get('label'))), ('p_format_mask', q(it.get('mask')))]
    if form_region and it.get('column'):
        p += [('p_source', q(it['column'])), ('p_source_type', q('REGION_SOURCE_COLUMN'))]
    p.append(('p_display_as', q(k)))
    if it.get('lov'):
        p += [('p_named_lov', q(it['lov'])), ('p_lov_display_null', q(it.get('lov_null', 'YES')))]
        if it.get('cascade'):   # LOV filtered by other items: refreshed / cleared when they change (as f202604 page 2210)
            p += [('p_lov_cascade_parent_items', q(it['cascade'])), ('p_ajax_optimize_refresh', q('Y'))]
            UNCERTAIN.add('Popup LOV p_lov_cascade_parent_items + p_ajax_optimize_refresh Y (as the real 21.2 export '
                          'f202604, page 2210 DCLTN_STA_CD)')
        if it.get('lov_null', 'YES') == 'YES' and k == 'NATIVE_SELECT_LIST':
            p.append(('p_lov_null_text', q('-')))
    if it.get('static'):
        # Forms radio group: static values from the XML (RadioButton labels / values)
        p += [('p_lov', q(it['static'])), ('p_lov_display_null', q('NO'))]
        UNCERTAIN.add('NATIVE_RADIOGROUP with an inline STATIC2 LOV, p_attribute_01 (columns) / 02 (page action NONE) - '
                      'no radio group in f345 / f202604')
    if k in ('NATIVE_TEXT_FIELD', 'NATIVE_NUMBER_FIELD', 'NATIVE_POPUP_LOV', 'NATIVE_TEXTAREA', 'NATIVE_DATE_PICKER_JET'):
        p.append(('p_cSize', '30'))
    if it.get('maxlen') and k in ('NATIVE_TEXT_FIELD', 'NATIVE_NUMBER_FIELD', 'NATIVE_POPUP_LOV', 'NATIVE_TEXTAREA'):
        p.append(('p_cMaxlength', str(it['maxlen'])))
    if k == 'NATIVE_TEXTAREA':
        p.append(('p_cHeight', '3'))
    # a decimal Number Field (none in SPSS1900; MIN_TARE_WGT of SPSS1300) has no number_only class: the page 0 handler keeps digits only
    css = number_only.add_class(None) if k == 'NATIVE_NUMBER_FIELD' and not it.get('decimal') else ('hijri-date-default' if it.get('hijri') else None)
    if css:
        p.append(('p_tag_css_classes', q(css)))
    if item_icons.post_text(name, k):
        p.append(('p_post_element_text', q(item_icons.post_text(name, k))))
    if k != 'NATIVE_HIDDEN':
        p.append(('p_begin_on_new_line', q('YES' if it.get('newline', True) else 'NO')))
        if it.get('span'):
            p.append(('p_colspan', str(it['span'])))
        if it.get('hidden_column'):
            p.append(('p_grid_column_css_classes', q('u-hidden')))
    if it.get('display_when'):
        p += [('p_display_when', q(it['display_when'])), ('p_display_when2', q('PLSQL')), ('p_display_when_type', q('EXPRESSION'))]
    ro = it.get('read_only')
    if ro:
        p += [('p_read_only_when', q(ro)), ('p_read_only_when2', q('PLSQL')), ('p_read_only_when_type', q('EXPRESSION'))]
        UNCERTAIN.add('p_read_only_when2 => PLSQL with p_read_only_when_type => EXPRESSION (f345 shows the pattern only for p_display_when)')
    if k != 'NATIVE_HIDDEN':
        p += [('p_field_template', fid('LABEL_REQ' if it.get('req') or it.get('req_label') else 'LABEL_OPT')),
              ('p_item_template_options', q(ITEM_OPTS))]
    if it.get('hijri'):
        p.append(('p_tag_attributes', q(HIJRI_PLACEHOLDER)))
    p.append(('p_is_persistent', q('Y' if it.get('persistent') else 'N')))   # Y = Per Session
    if it.get('protect'):
        p.append(('p_protection_level', q(it['protect'])))
    if k == 'NATIVE_TEXT_FIELD':
        p += [('p_attribute_01', q('N')), ('p_attribute_02', q('N')), ('p_attribute_04', q('TEXT')), ('p_attribute_05', q('BOTH'))]
    elif k == 'NATIVE_NUMBER_FIELD':
        if it.get('min') or it.get('max'):   # Forms LowestAllowedValue / HighestAllowedValue -> Minimum / Maximum Value
            p += [('p_attribute_01', q(it.get('min'))), ('p_attribute_02', q(it.get('max')))]
            UNCERTAIN.add('Number Field p_attribute_01 / p_attribute_02 = Minimum / Maximum Value (decimal item; '
                          'the real 21.2 export f202604 sets only p_attribute_03)')
        p += [('p_attribute_03', q('right'))]
    elif k == 'NATIVE_SELECT_LIST':
        p += [('p_attribute_01', q('NONE')), ('p_attribute_02', q('N'))]
    elif k == 'NATIVE_POPUP_LOV':
        p += [('p_attribute_01', q('DIALOG')), ('p_attribute_02', q('FIRST_ROWSET')), ('p_attribute_03', q('N'))]
        if it.get('manual'):   # unique typed keys: Manual Entry Y (APEX fetches the outputs of the typed value itself)
            p += [('p_attribute_04', q('Y')), ('p_attribute_05', q('Y'))]
            UNCERTAIN.add('Popup LOV p_attribute_04 Manual Entry Y / p_attribute_05 Search As You Type Y (f202604 shows '
                          '04 N / 05 Y; the unique Forms keys BL_SEQ / ITEM_SEQ are also typed)')
        else:                  # as f202604: typing opens the list searched by the typed text
            p += [('p_attribute_04', q('N')), ('p_attribute_05', q('Y'))]
        if it.get('outputs'):   # the :GLOBAL values of the LOV form: no second lookup (UI-LOV-003)
            p.append(('p_attribute_10', q(it['outputs'])))
            UNCERTAIN.add('Popup LOV p_attribute_10 Additional Outputs COLUMN:ITEM,... (21.2 plugin attribute 10 '
                          'confirmed in apex_21.2 f4411.sql; not used in f345 / f202604)')
    elif k == 'NATIVE_RADIOGROUP':
        p += [('p_attribute_01', q('2')), ('p_attribute_02', q('NONE'))]
    elif k == 'NATIVE_CHECKBOX':     # Checkbox Group of a multi-select LOV form (values separated by ':')
        p += [('p_attribute_01', q('1'))]
        UNCERTAIN.add('NATIVE_CHECKBOX (Checkbox Group) page item on a shared LOV, p_attribute_01 = 1 column (not in f345)')
    elif k == 'NATIVE_DATE_PICKER_JET':
        # 04 Show = button, 05 Show Other Months = N, 07 Navigation List for Year = NONE (APEX 21.2 JET date picker);
        # the format mask is the Forms mask dd-mm-yyyy
        p += [('p_attribute_04', q('button')), ('p_attribute_05', q('N')), ('p_attribute_07', q('NONE'))]
        UNCERTAIN.add('NATIVE_DATE_PICKER_JET page item p_attribute_04 button / 05 N / 07 NONE, p_format_mask DD-MM-YYYY '
                      '(no date item in f345 / f202604 / the converted pages; f345 has only the plug-in setting)')
    elif k == 'NATIVE_SINGLE_CHECKBOX':
        # 01 Use Defaults = N, 02 Checked Value = 1, 03 Unchecked Value = 0 (the Forms check box values)
        p += [('p_attribute_01', q('N')), ('p_attribute_02', q('1')), ('p_attribute_03', q('0'))]
        UNCERTAIN.add('NATIVE_SINGLE_CHECKBOX page item p_attribute_01 N / 02 1 / 03 0 (as the grid column REC_STATUS of '
                      'f202604; no checkbox page item in f345 / f202604)')
    elif k == 'NATIVE_TEXTAREA':
        p += [('p_attribute_01', q('Y')), ('p_attribute_02', q('N')), ('p_attribute_03', q('N')), ('p_attribute_04', q('BOTH'))]
    elif k == 'NATIVE_DISPLAY_ONLY':
        # p_attribute_01 = Send On Page Submit (N: server value set by processes / FOS; Y: PORT_CD read by FOS)
        p += [('p_attribute_01', q('Y' if it.get('send') else 'N')), ('p_attribute_02', q('LOV' if it.get('lov') else 'VALUE')),
              ('p_attribute_04', q('N')),
              ('p_attribute_05', q('PLAIN'))]
    elif k == 'NATIVE_HIDDEN':
        p += [('p_attribute_01', q(it.get('value_protected') or 'Y'))]
    p.append(('p_item_comment', q(it.get('comment'))))
    return call('create_page_item', p)
def da(page, n, name, event, selection, condition, init, actions, source):
    ek = '%s:da:%s' % (page, name)
    nid(ek, 8)
    prm = [('p_id', ref(ek)), ('p_name', q(name)), ('p_event_sequence', str(n * 10))]
    if selection and selection[0] == 'ITEM':
        prm += [('p_triggering_element_type', q('ITEM')), ('p_triggering_element', q(selection[1]))]
    elif selection and selection[0] == 'COLUMN':
        prm += [('p_triggering_element_type', q('COLUMN')), ('p_triggering_region_id', ref(selection[1])),
                ('p_triggering_element', q(selection[2]))]
    elif selection and selection[0] == 'DOCUMENT':
        prm += [('p_triggering_element_type', q('JAVASCRIPT_EXPRESSION')), ('p_triggering_element', q('document'))]
    elif selection and selection[0] == 'BUTTON':
        prm += [('p_triggering_element_type', q('BUTTON')), ('p_triggering_button_id', ref(selection[1]))]
        UNCERTAIN.add('button DA: p_triggering_button_id (as page 113001 SEARCH; IMPR1110 uses it)')
    elif selection and selection[0] == 'REGION':
        prm += [('p_triggering_element_type', q('REGION')), ('p_triggering_region_id', ref(selection[1]))]
        UNCERTAIN.add('IG Selection Change DA: p_triggering_element_type REGION + p_bind_event_type '
                      "'NATIVE_IG|REGION TYPE|interactivegridselectionchange' (21.2 export form; not in f345)")
    if condition and condition[0] == 'SERVER':   # server-side condition of the DA (PL/SQL expression)
        prm += [('p_display_when_type', q('EXPRESSION')), ('p_display_when_cond', q(condition[1])),
                ('p_display_when_cond2', q('PLSQL'))]
        UNCERTAIN.add('DA server-side condition p_display_when_type EXPRESSION / p_display_when_cond / _cond2 PLSQL (not in f345)')
    elif condition:
        prm.append(('p_triggering_condition_type', q(condition[0])))
        if condition[1]:
            prm.append(('p_triggering_expression', q(condition[1])))
        UNCERTAIN.add('DA client-side condition p_triggering_condition_type / p_triggering_expression (not in f345)')
    if event.startswith('custom:'):
        prm += [('p_bind_type', q('bind')), ('p_bind_event_type', q('custom')), ('p_bind_event_type_custom', q(event[7:]))]
    else:
        prm += [('p_bind_type', q('bind')), ('p_bind_event_type', q(event))]
    prm.append(('p_da_event_comment', src('%s.%s / spec 10' % (FORM, source))))
    out = [call('create_page_da_event', prm)]
    seq = {'TRUE': 0, 'FALSE': 0}
    for a in actions:
        res = a.get('result', 'TRUE')
        seq[res] += 10
        ak = '%s:daa:%s:%s:%d' % (page, name, res, seq[res])
        nid(ak, 9)
        base = [('p_id', ref(ak)), ('p_event_id', ref(ek)), ('p_event_result', q(res)),
                ('p_action_sequence', str(seq[res])), ('p_execute_on_page_init', q('Y' if init else 'N'))]
        act = a['action']
        if act == 'FOS':
            base += [('p_action', q('PLUGIN_COM.FOS.EXECUTE_PLSQL_CODE')), ('p_attribute_01', lit(a['code'])),
                     ('p_attribute_02', q(','.join(a['submit']) or None)), ('p_attribute_03', q(','.join(a['ret']) or None)),
                     ('p_attribute_05', q('#SQLERRM#')), ('p_attribute_15', q('suppressChangeEvent:escape-message')),
                     ('p_wait_for_result', q('Y'))]
        elif act == 'SUBMIT':
            base += [('p_action', q('NATIVE_SUBMIT_PAGE')), ('p_attribute_01', q(a['request'])), ('p_attribute_02', q('Y'))]
            UNCERTAIN.add('NATIVE_SUBMIT_PAGE attributes 01 / 02 (f202604 shows the same pair for DELETE)')
        elif act in ('NATIVE_HIDE', 'NATIVE_SHOW', 'NATIVE_SET_FOCUS'):
            base += [('p_action', q(act)), ('p_affected_elements_type', q('ITEM')), ('p_affected_elements', q(a['items']))]
            if act == 'NATIVE_HIDE':
                base.append(('p_attribute_01', q('N')))
            UNCERTAIN.add('NATIVE_SHOW / NATIVE_HIDE / NATIVE_SET_FOCUS with p_affected_elements items (f345 hides a region only)')
        elif act == 'NATIVE_CONFIRM':
            base += [('p_action', q('NATIVE_CONFIRM')), ('p_attribute_01', q(a['text']))]
            UNCERTAIN.add('NATIVE_CONFIRM with the text in p_attribute_01 (as page 1125); &P2110_CONFIRM_372. substitution in it')
        elif act == 'NATIVE_REFRESH':
            base += [('p_action', q('NATIVE_REFRESH')), ('p_affected_elements_type', q('REGION')),
                     ('p_affected_region_id', ref(a['region']))]
        elif act == 'SET_VALUE':     # as gen_apex_impr1110.py (Static / JavaScript Expression)
            if 'static' in a:
                base += [('p_action', q('NATIVE_SET_VALUE')), ('p_affected_elements_type', q('ITEM')), ('p_affected_elements', q(a['item'])),
                         ('p_attribute_01', q('STATIC_ASSIGNMENT')), ('p_attribute_02', q(a['static'])),
                         ('p_attribute_09', q('N')), ('p_wait_for_result', q('Y'))]
            else:
                base += [('p_action', q('NATIVE_SET_VALUE')), ('p_affected_elements_type', q('ITEM')), ('p_affected_elements', q(a['item'])),
                         ('p_attribute_01', q('JAVASCRIPT_EXPRESSION')), ('p_attribute_05', q(a['js'])),
                         ('p_attribute_09', q('N')), ('p_wait_for_result', q('Y'))]
            UNCERTAIN.add('NATIVE_SET_VALUE attributes 01 / 02 / 05 / 09 (not in f345; as IMPR1110)')
        elif act == 'JS':            # one line: open the SUPPORT_ENTRY dialog (IMPR1110 functions F1 ...)
            base += [('p_action', q('NATIVE_JAVASCRIPT_CODE')), ('p_attribute_01', lit(a['code']))]
        elif act in ('LOCK', 'UNLOCK'):  # lock / unlock items without disabling them (scripts/lock_items.py; as SPSS2410)
            base += [('p_action', q('NATIVE_JAVASCRIPT_CODE')), ('p_affected_elements_type', q('ITEM')),
                     ('p_affected_elements', q(a['items'])),
                     ('p_attribute_01', q(lock_items.LOCK_JS if act == 'LOCK' else lock_items.UNLOCK_JS))]
        elif act == 'NATIVE_CLEAR':  # Popup LOV Additional Output targets cleared first (rule 3j; as IMPR3100)
            base += [('p_action', q('NATIVE_CLEAR')), ('p_affected_elements_type', q('ITEM')), ('p_affected_elements', q(a['items']))]
            UNCERTAIN.add('NATIVE_CLEAR with p_affected_elements_type ITEM (IMPR1120 uses it)')
        elif act in ('NATIVE_DIALOG_CANCEL', 'NATIVE_DIALOG_CLOSE'):
            base += [('p_action', q(act))]
        elif act == 'NATIVE_ALERT':
            base += [('p_action', q('NATIVE_ALERT')), ('p_attribute_01', q(a['text']))]
            UNCERTAIN.add('NATIVE_ALERT with the text in p_attribute_01 (as page 1140; not in f345)')
        else:
            raise ValueError(act)
        if a.get('when'):     # action client-side condition: (type, item, value)
            base += [('p_client_condition_type', q(a['when'][0])), ('p_client_condition_element', q(a['when'][1])),
                     ('p_client_condition_expression', q(a['when'][2]))]
            UNCERTAIN.add('DA action client-side condition p_client_condition_type EQUALS / p_client_condition_element / '
                          'p_client_condition_expression (Submit EXECUTE_QUERY only when P2110_MFST_EXISTS = Y; not in f345 / f202604)')
        out.append(call('create_page_da_action', base))
    return '\n'.join(out)
def process(key, seq, point, name, code, cond, s, ptype='NATIVE_PLSQL', extra=None, region=None, success=None):
    nid(key, 7)
    prm = [('p_id', ref(key)), ('p_process_sequence', str(seq)), ('p_process_point', q(point))]
    if region:
        prm.append(('p_region_id', ref(region)))
    prm += [('p_process_type', q(ptype)), ('p_process_name', q(name)),
            ('p_process_sql_clob', lit(code) if code else None), ('p_process_clob_language', q('PLSQL') if code else None)]
    prm += (extra or [])
    prm.append(('p_error_display_location', q('INLINE_IN_NOTIFICATION')))
    if cond == 'NEVER':
        prm.append(('p_process_when_type', q('NEVER')))
    elif cond:
        prm += [('p_process_when', q(cond)), ('p_process_when_type', q('EXPRESSION')), ('p_process_when2', q('PLSQL'))]
    if success:
        prm.append(('p_process_success_message', q(success)))
    prm.append(('p_process_comment', src(s)))
    return call('create_page_process', prm)
def ig_region(page, rk, sql, items_submit, cols, uid, empty_msg, search, comment, name, static_id, seq, link=None):
    """read-only Interactive Grid (search grid 115001 / documents grid IMPORTER_DOCS)"""
    out = []
    nid(rk, 1)
    out.append(call('create_page_plug', [
        ('p_id', ref(rk)), ('p_plug_name', q(name)), ('p_region_name', q(static_id)),
        ('p_region_css_classes', q('cg-card cg-grid')), ('p_region_template_options', q('#DEFAULT#:t-Region--noPadding')),
        ('p_plug_template', fid('REGION_GRID')), ('p_plug_display_sequence', str(seq)), ('p_query_type', q('SQL')),
        ('p_plug_source', lit(sql)), ('p_plug_source_type', q('NATIVE_IG')),
        ('p_ajax_items_to_submit', q(items_submit)), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_plug_comment', src(comment))]))
    filt = [('p_enable_filter', 'true'), ('p_filter_operators', q('C:S:CASE_INSENSITIVE:REGEXP')), ('p_filter_is_required', 'false'),
            ('p_filter_text_case', q('MIXED')), ('p_filter_lov_type', q('NONE')), ('p_use_as_row_header', 'false'),
            ('p_enable_sort_group', 'true'), ('p_enable_control_break', 'true'), ('p_enable_hide', 'true'),
            ('p_is_primary_key', 'false'), ('p_duplicate_value', 'true'), ('p_include_in_export', 'true')]
    for i, (c, h, dt, kind) in enumerate(cols):
        key = '%s:col:%s' % (rk, c)
        nid(key, 2)
        prm = [('p_id', ref(key)), ('p_name', q(c)), ('p_source_type', q('DB_COLUMN')), ('p_source_expression', q(c)),
               ('p_data_type', q(dt)), ('p_is_query_only', 'false')]
        if kind == 'pk':
            prm += [('p_item_type', q('NATIVE_HIDDEN')), ('p_display_sequence', str((i + 1) * 10)), ('p_attribute_01', q('N')),
                    ('p_use_as_row_header', 'false'), ('p_enable_sort_group', 'false'), ('p_is_primary_key', 'true'),
                    ('p_duplicate_value', 'true'), ('p_include_in_export', 'false')]
        elif kind == 'hidden':
            prm += [('p_item_type', q('NATIVE_HIDDEN')), ('p_display_sequence', str((i + 1) * 10)), ('p_attribute_01', q('N')),
                    ('p_use_as_row_header', 'false'), ('p_enable_sort_group', 'false'), ('p_is_primary_key', 'false'),
                    ('p_duplicate_value', 'true'), ('p_include_in_export', 'false')]
        elif kind == 'link':
            prm += [('p_item_type', q('NATIVE_LINK')), ('p_heading', q(h)), ('p_heading_alignment', q('CENTER')),
                    ('p_display_sequence', str((i + 1) * 10)), ('p_value_alignment', q('CENTER')),
                    ('p_link_target', q(link)), ('p_link_text', q('&%s.' % c)), ('p_link_attributes', q('target="_top"'))] + filt
        else:
            prm += [('p_item_type', q('NATIVE_DISPLAY_ONLY')), ('p_heading', q(h)), ('p_heading_alignment', q('CENTER')),
                    ('p_display_sequence', str((i + 1) * 10)), ('p_value_alignment', q('CENTER')),
                    ('p_attribute_02', q('VALUE')), ('p_attribute_05', q('PLAIN'))] + filt
        out.append(call('create_region_column', prm))
    gk, rpk, vk = rk + ':ig', rk + ':igr', rk + ':igv'
    nid(gk, 3); nid(rpk, 3); nid(vk, 3)
    out.append(call('create_interactive_grid', [
        ('p_id', ref(gk)), ('p_internal_uid', uid), ('p_is_editable', 'false'), ('p_lazy_loading', 'true' if search else 'false'),
        ('p_requires_filter', 'false'), ('p_select_first_row', 'true'), ('p_fixed_row_height', 'true'), ('p_pagination_type', q('SET')),
        ('p_show_total_row_count', 'false' if search else 'true'), ('p_no_data_found_message', q(empty_msg)),
        ('p_show_toolbar', 'true'),
        ('p_toolbar_buttons', q('ACTIONS_MENU:RESET' if search else 'SEARCH_COLUMN:SEARCH_FIELD:ACTIONS_MENU:RESET')),
        ('p_enable_save_public_report', 'false'), ('p_enable_subscriptions', 'true'), ('p_enable_flashback', 'true'),
        ('p_define_chart_view', 'true'), ('p_enable_download', 'true'), ('p_download_formats', q('CSV:HTML:XLSX:PDF')),
        ('p_enable_mail_download', 'true'), ('p_fixed_header', q('PAGE')), ('p_show_icon_view', 'false'), ('p_show_detail_view', 'false')]))
    out.append(call('create_ig_report', [('p_id', ref(rpk)), ('p_interactive_grid_id', ref(gk)), ('p_static_id', q(uid[:-1] + '2')),
                                         ('p_type', q('PRIMARY')), ('p_default_view', q('GRID')),
                                         ('p_show_row_number', 'false'), ('p_settings_area_expanded', 'true')]))
    out.append(call('create_ig_report_view', [('p_id', ref(vk)), ('p_report_id', ref(rpk)), ('p_view_type', q('GRID')),
                                              ('p_stretch_columns', 'true'), ('p_srv_exclude_null_values', 'false'),
                                              ('p_srv_only_display_columns', 'true'), ('p_edit_mode', 'false')]))
    for i, (c, h, dt, kind) in enumerate(cols):
        key = '%s:igc:%s' % (rk, c)
        nid(key, 3)
        out.append(call('create_ig_report_column', [('p_id', ref(key)), ('p_view_id', ref(vk)), ('p_display_seq', str((i + 1) * 10)),
                                                    ('p_column_id', ref('%s:col:%s' % (rk, c))),
                                                    ('p_is_visible', 'false' if kind in ('pk', 'hidden') else 'true'),
                                                    ('p_is_frozen', 'false')]))
    return out
# ============================================================================= generation
def other_lov_ids():
    """ids of the shared LOVs created by the other exports of 203530 (REUSED_LOVS)"""
    out = {}
    for f in OTHER_EXPORTS:
        t = open(f, encoding='utf-8', errors='replace').read()
        for m in re.finditer(r"create_list_of_values\(\n p_id=>wwv_flow_api\.id\((\d+)\)\n,p_lov_name=>'(\w+)'", t):
            out[m.group(2)] = m.group(1)
    return out
OTHER_LOV_IDS = other_lov_ids()
def lov_ref(key):
    if key.startswith('OTHER:'):
        return 'wwv_flow_api.id(%s)' % OTHER_LOV_IDS[key[6:]]
    return ref(key)
def static_region(key, name, sid, seq, parent, comment, condition=None):
    nid(key, 1)
    p = [('p_id', ref(key)), ('p_plug_name', q(name)), ('p_region_name', q(sid))]
    if parent:
        p.append(('p_parent_plug_id', ref(parent)))
    p += [('p_region_css_classes', q('zatca-forms cg-form')), ('p_region_template_options', q('#DEFAULT#')),
          ('p_plug_template', fid('REGION_GRID')), ('p_plug_display_sequence', str(seq)),
          ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')), ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML'))]
    if condition:
        p += [('p_plug_display_condition_type', q('EXPRESSION')), ('p_plug_display_when_condition', q(condition)),
              ('p_plug_display_when_cond2', q('PLSQL'))]
        UNCERTAIN.add('region display condition EXPRESSION + p_plug_display_when_cond2 PLSQL (tab pages of SPSS2110)')
    p.append(('p_plug_comment', src(comment)))
    return call('create_page_plug', p)
# ============================================================================= builders (as SPSS2120)
def lov_id(name):
    """id of a shared LOV of this export or of another 203530 export"""
    key = '%d:lov:%s' % (SHARED_BASE, name)
    return ref(key) if key in _ids else 'wwv_flow_api.id(%s)' % OTHER_LOV_IDS[name]
def tabs_region(pg, key, name, sid, seq, parent, comment, condition=None):
    nid(key, 1)
    p = [('p_id', ref(key)), ('p_plug_name', q(name)), ('p_region_name', q(sid))]
    if parent:
        p.append(('p_parent_plug_id', ref(parent)))
    p += [('p_region_template_options', q(TABS_OPTIONS)), ('p_plug_template', fid('REGION_TABS')),
          ('p_plug_display_sequence', str(seq)), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
          ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML'))]
    if condition == RECORD:
        p += [('p_plug_display_condition_type', q('ITEM_IS_NOT_NULL')), ('p_plug_display_when_condition', q('P0_PAGE_PK'))]
    elif condition:
        p += [('p_plug_display_condition_type', q('EXPRESSION')), ('p_plug_display_when_condition', q(condition)),
              ('p_plug_display_when_cond2', q('PLSQL'))]
    p.append(('p_plug_comment', src(comment)))
    return call('create_page_plug', p)
def hero_region(key, name, sid, seq, comment, condition=None):
    nid(key, 1)
    p = [('p_id', ref(key)), ('p_plug_name', q(name)), ('p_region_name', q(sid)),
         ('p_region_css_classes', q('zatca-forms cg-form')), ('p_region_template_options', q('#DEFAULT#')),
         ('p_plug_template', fid('REGION_HERO')), ('p_plug_display_sequence', str(seq)), ('p_attribute_01', q('N')),
         ('p_attribute_02', q('TEXT')), ('p_attribute_03', q('Y'))]
    if condition == RECORD:
        p += [('p_plug_display_condition_type', q('ITEM_IS_NOT_NULL')), ('p_plug_display_when_condition', q('P0_PAGE_PK'))]
    p.append(('p_plug_comment', src(comment)))
    return call('create_page_plug', p)
def form_region(key, name, sid, seq, table, edit_ops, comment):
    nid(key, 1)
    p = [('p_id', ref(key)), ('p_plug_name', q(name)), ('p_region_name', q(sid)),
         ('p_region_css_classes', q('zatca-forms cg-form cg-card')), ('p_region_template_options', q('#DEFAULT#')),
         ('p_plug_template', fid('REGION_FORM')), ('p_plug_display_sequence', str(seq)), ('p_query_type', q('TABLE')),
         ('p_query_table', q(table)), ('p_include_rowid_column', 'true'),
         ('p_is_editable', 'true' if edit_ops else 'false'), ('p_edit_operations', q(edit_ops)),
         ('p_plug_source_type', q('NATIVE_FORM')), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
         ('p_plug_comment', src(comment))]
    return call('create_page_plug', p)
def button(pg, key, plug, seq, name, label, icon, css, action, comment, condition=None):
    nid(key, 2)
    p = [('p_id', ref(key)), ('p_button_sequence', str(seq)), ('p_button_plug_id', ref(plug)), ('p_button_name', q(name)),
         ('p_button_action', q(action)), ('p_button_template_options', q('#DEFAULT#:t-Button--iconLeft')),
         ('p_button_template_id', fid('BUTTON')), ('p_button_image_alt', q(label)), ('p_button_position', q('BODY')),
         ('p_icon_css_classes', q(icon)), ('p_button_css_classes', q(css))]
    if condition:
        p += [('p_button_condition', q(condition)), ('p_button_condition2', q('PLSQL')),
              ('p_button_condition_type', q('EXPRESSION'))]
    p.append(('p_button_comment', src(comment)))
    return call('create_page_button', p)
def list_grid(pg, g, parent, link_page, search=False):
    """read-only Interactive Grid of a detail block (a link column opens the Form dialog) or of the search page"""
    out = []
    rk = g['key']
    nid(rk, 1)
    p = [('p_id', ref(rk)), ('p_plug_name', q(g['title'])), ('p_region_name', q(g['block']))]
    if parent:
        p.append(('p_parent_plug_id', ref(parent)))
    p += [('p_region_css_classes', q('cg-card cg-grid')), ('p_region_template_options', q('#DEFAULT#:t-Region--noPadding')),
          ('p_plug_template', fid('REGION_GRID')), ('p_plug_display_sequence', str(g['seq'])), ('p_query_type', q('SQL')),
          ('p_plug_source', lit(g['sql'])), ('p_plug_source_type', q('NATIVE_IG')),
          ('p_ajax_items_to_submit', q(g['items'])), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS'))]
    if g.get('display'):
        p += [('p_plug_display_condition_type', q('EXPRESSION')), ('p_plug_display_when_condition', q(g['display'])),
              ('p_plug_display_when_cond2', q('PLSQL'))]
        UNCERTAIN.add('IG region display condition EXPRESSION in a Tabs Container (as SPSS2110 VSSL_PSNGR_STATS)')
    p.append(('p_plug_comment', src(g['src'] + ' / spec 3')))
    out.append(call('create_page_plug', p))
    filt = [('p_enable_filter', 'true'), ('p_filter_operators', q('C:S:CASE_INSENSITIVE:REGEXP')), ('p_filter_is_required', 'false'),
            ('p_filter_text_case', q('MIXED')), ('p_filter_lov_type', q('NONE')), ('p_use_as_row_header', 'false'),
            ('p_enable_sort_group', 'true'), ('p_enable_control_break', 'true'), ('p_enable_hide', 'true'),
            ('p_is_primary_key', 'false'), ('p_duplicate_value', 'true'), ('p_include_in_export', 'true')]
    target = link(link_page) if isinstance(link_page, int) else link_page
    for i, (c, h, dt, kind) in enumerate(g['cols']):
        key = '%s:col:%s' % (rk, c)
        nid(key, 2)
        prm = [('p_id', ref(key)), ('p_name', q(c)), ('p_source_type', q('DB_COLUMN')), ('p_source_expression', q(c)),
               ('p_data_type', q(dt)), ('p_is_query_only', 'false')]
        if kind in ('pk', 'hidden'):
            prm += [('p_item_type', q('NATIVE_HIDDEN')), ('p_display_sequence', str((i + 1) * 10)), ('p_attribute_01', q('N')),
                    ('p_use_as_row_header', 'false'), ('p_enable_sort_group', 'false'),
                    ('p_is_primary_key', 'true' if kind == 'pk' else 'false'), ('p_duplicate_value', 'true'),
                    ('p_include_in_export', 'false')]
        elif kind == 'link':
            prm += [('p_item_type', q('NATIVE_LINK')), ('p_heading', q(h)), ('p_heading_alignment', q('CENTER')),
                    ('p_display_sequence', str((i + 1) * 10)), ('p_value_alignment', q('CENTER')),
                    ('p_link_target', q(target)), ('p_link_text', q('&%s.' % c))]
            if search:
                prm.append(('p_link_attributes', q('target="_top"')))
            prm += filt
        else:
            prm += [('p_item_type', q('NATIVE_DISPLAY_ONLY')), ('p_heading', q(h)), ('p_heading_alignment', q('CENTER')),
                    ('p_display_sequence', str((i + 1) * 10)), ('p_value_alignment', q('CENTER')),
                    ('p_attribute_02', q('VALUE')), ('p_attribute_05', q('PLAIN'))] + filt
        out.append(call('create_region_column', prm))
    gk, rpk, vk = rk + ':ig', rk + ':igr', rk + ':igv'
    nid(gk, 3); nid(rpk, 3); nid(vk, 3)
    out.append(call('create_interactive_grid', [
        ('p_id', ref(gk)), ('p_internal_uid', g['uid']), ('p_is_editable', 'false'), ('p_lazy_loading', 'true' if search else 'false'),
        ('p_requires_filter', 'false'), ('p_select_first_row', 'true'), ('p_fixed_row_height', 'true'), ('p_pagination_type', q('SET')),
        ('p_show_total_row_count', 'false' if search else 'true'), ('p_no_data_found_message', q(g.get('empty', 'لا توجد بيانات'))),
        ('p_show_toolbar', 'true'),
        ('p_toolbar_buttons', q('ACTIONS_MENU:RESET' if search else 'SEARCH_COLUMN:SEARCH_FIELD:ACTIONS_MENU:RESET')),
        ('p_enable_save_public_report', 'false'), ('p_enable_subscriptions', 'true'), ('p_enable_flashback', 'true'),
        ('p_define_chart_view', 'true'), ('p_enable_download', 'true'), ('p_download_formats', q('CSV:HTML:XLSX:PDF')),
        ('p_enable_mail_download', 'true'), ('p_fixed_header', q('PAGE')), ('p_show_icon_view', 'false'), ('p_show_detail_view', 'false')]))
    out.append(call('create_ig_report', [('p_id', ref(rpk)), ('p_interactive_grid_id', ref(gk)), ('p_static_id', q(g['uid'][:-1] + '2')),
                                         ('p_type', q('PRIMARY')), ('p_default_view', q('GRID')),
                                         ('p_show_row_number', 'false'), ('p_settings_area_expanded', 'true')]))
    out.append(call('create_ig_report_view', [('p_id', ref(vk)), ('p_report_id', ref(rpk)), ('p_view_type', q('GRID')),
                                              ('p_stretch_columns', 'true'), ('p_srv_exclude_null_values', 'false'),
                                              ('p_srv_only_display_columns', 'true'), ('p_edit_mode', 'false')]))
    for i, (c, h, dt, kind) in enumerate(g['cols']):
        key = '%s:igc:%s' % (rk, c)
        nid(key, 3)
        out.append(call('create_ig_report_column', [('p_id', ref(key)), ('p_view_id', ref(vk)), ('p_display_seq', str((i + 1) * 10)),
                                                    ('p_column_id', ref('%s:col:%s' % (rk, c))),
                                                    ('p_is_visible', 'false' if kind in ('pk', 'hidden') else 'true'),
                                                    ('p_is_frozen', 'false')]))
    UNCERTAIN.add('IG link column to a modal page (p_link_target f?p=...): APEX opens it as a dialog')
    return out
def hide_toolbar(pg, seq):
    ek, ak = '%d:da:Hide' % pg, '%d:daa:Hide:10' % pg
    nid(ek, 8); nid(ak, 9)
    return '\n'.join([
        call('create_page_da_event', [('p_id', ref(ek)), ('p_name', q('Hide')), ('p_event_sequence', str(seq)),
                                      ('p_bind_type', q('bind')), ('p_bind_event_type', q('ready')),
                                      ('p_da_event_comment', src('f345 AGR1100_SEARCH "Hide" (page 0 toolbar not used in a dialog)'))]),
        call('create_page_da_action', [('p_id', ref(ak)), ('p_event_id', ref(ek)), ('p_event_result', q('TRUE')),
                                       ('p_action_sequence', '10'), ('p_execute_on_page_init', q('Y')), ('p_action', q('NATIVE_HIDE')),
                                       ('p_affected_elements_type', q('REGION')), ('p_affected_region_id', fid('P0_ACTIONS'))])])
def computation(pg, n, item, expr, s):
    key = '%d:comp:%s' % (pg, item)
    nid(key, 5)
    return call('create_page_computation', [
        ('p_id', ref(key)), ('p_computation_sequence', str(n * 10)), ('p_computation_item', q(item)),
        ('p_computation_point', q('BEFORE_HEADER')), ('p_computation_type', q('EXPRESSION')),
        ('p_computation_language', q('PLSQL')), ('p_computation', q(expr)),
        ('p_computation_comment', src('%s %s / spec 9' % (FORM, s)))])
def validation(pg, n, name, item, code, cond, s):
    key = '%d:val:%s' % (pg, name)
    nid(key, 6)
    p = [('p_id', ref(key)), ('p_validation_name', q(name)), ('p_validation_sequence', str(n * 10)),
         ('p_validation', lit(code)), ('p_validation2', q('PLSQL')), ('p_validation_type', q('FUNC_BODY_RETURNING_ERR_TEXT')),
         ('p_validation_condition', q(cond)), ('p_validation_condition2', q('PLSQL')), ('p_validation_condition_type', q('EXPRESSION'))]
    if item:
        p.append(('p_associated_item', 'wwv_flow_api.id(%s)' % _ids['%d:item:P%d_%s' % (pg, pg, item)]))
    p += [('p_error_display_location', q('INLINE_WITH_FIELD_AND_NOTIFICATION')), ('p_validation_comment', src('%s.%s / spec 7' % (FORM, s)))]
    return call('create_page_validation', p)
# ============================================================================= editable grid (from gen_apex_spss1600.py)
FILTER = [('p_enable_filter', 'true'), ('p_filter_operators', q('C:S:CASE_INSENSITIVE:REGEXP')), ('p_filter_is_required', 'false'),
          ('p_filter_text_case', q('MIXED')), ('p_filter_lov_type', q('NONE')), ('p_use_as_row_header', 'false'),
          ('p_enable_sort_group', 'true'), ('p_enable_control_break', 'true'), ('p_enable_hide', 'true')]
def grid_column(rk, c, seq):
    """c: name, kind (HIDDEN / TEXT / POPUP / DISPLAY / SELECT / OUTPUT), data_type, heading, pk, req, maxlen, lov, outputs,
       cascade, default_item, decimal, query_only, read_only (+ each_row: per-row test), comment
       (gen_apex_spss4130 + POPUP outputs / OUTPUT / SELECT / cascade / default_item of gen_apex_spss2110.py)"""
    key = '%s:col:%s' % (rk, c['name'])
    nid(key, 2)
    p = [('p_id', ref(key)), ('p_name', q(c['name'])), ('p_static_id', q(c['name'])), ('p_source_type', q('DB_COLUMN')),
         ('p_source_expression', q(c['name'])),
         ('p_data_type', q(c['data_type'])), ('p_is_query_only', 'true' if c.get('query_only') else 'false')]
    k_ = c['kind']
    if k_ == 'HIDDEN':
        p += [('p_item_type', q('NATIVE_HIDDEN')), ('p_display_sequence', str(seq)), ('p_attribute_01', q('Y')),
              ('p_use_as_row_header', 'false'), ('p_enable_sort_group', 'false'),
              ('p_is_primary_key', 'true' if c.get('pk') else 'false'), ('p_duplicate_value', 'true'), ('p_include_in_export', 'false')]
        return call('create_region_column', p, c.get('comment'))
    item_type = dict(TEXT='NATIVE_TEXT_FIELD', POPUP='NATIVE_POPUP_LOV', DISPLAY='NATIVE_DISPLAY_ONLY',
                     SELECT='NATIVE_SELECT_LIST', OUTPUT='NATIVE_TEXT_FIELD')[k_]
    p += [('p_item_type', q(item_type)), ('p_heading', q(c['heading'])), ('p_heading_alignment', q('CENTER')),
          ('p_display_sequence', str(seq)), ('p_value_alignment', q('CENTER'))]
    if k_ == 'TEXT':
        p += [('p_attribute_01', q('N')), ('p_attribute_02', q('N')), ('p_attribute_04', q('TEXT')), ('p_attribute_05', q('BOTH'))]
        if c['data_type'] == 'NUMBER' and not c.get('decimal'):   # decimal columns keep the decimal point
            p.append(('p_item_css_classes', q(number_only.add_class(None))))
    elif k_ == 'POPUP':        # as SPSS2110 / AGR1100 page 11100 column CTRY_CD
        p += [('p_attribute_01', q('POPUP')), ('p_attribute_02', q('FIRST_ROWSET')), ('p_attribute_03', q('N')),
              ('p_attribute_04', q('N')), ('p_attribute_05', q('N'))]
        if c.get('outputs'):   # the values the LOV form returned with the key (:GLOBAL.*) -> Additional Outputs
            p.append(('p_attribute_10', q(c['outputs'])))
            UNCERTAIN.add('IG Popup LOV column p_attribute_10 Additional Outputs LOV_COLUMN:GRID_COLUMN (as SPSS2110)')
    elif k_ == 'DISPLAY':
        p += [('p_attribute_02', q('VALUE')), ('p_attribute_05', q('PLAIN'))]
    elif k_ == 'OUTPUT':       # a value set in the row (Additional Output / column DA): readonly Text Field (CLAUDE.md 3i)
        p += [('p_attribute_01', q('N')), ('p_attribute_02', q('N')), ('p_attribute_04', q('TEXT')), ('p_attribute_05', q('BOTH')),
              ('p_item_attributes', q('readonly tabindex="-1"'))]
        UNCERTAIN.add('IG column Custom Attributes p_item_attributes readonly tabindex="-1" (Text Field set by Additional '
                      'Outputs / a column DA; as SPSS2110)')
    elif k_ == 'SELECT':
        p += [('p_lov_type', q('SHARED')), ('p_lov_id', lov_id(c['lov'])), ('p_lov_display_extra', 'false'),
              ('p_lov_display_null', 'false')]
        UNCERTAIN.add('IG Select List column on a shared LOV without null entry (MFST_TYPE; as SPSS2110 VISA_TYPE_CD)')
    if k_ in ('TEXT', 'POPUP', 'SELECT', 'OUTPUT'):
        p.append(('p_is_required', 'true' if c.get('req') else 'false'))
    if c.get('maxlen'):
        p.append(('p_max_length', str(c['maxlen'])))
    if k_ == 'POPUP':
        p += [('p_lov_type', q('SHARED')), ('p_lov_id', lov_id(c['lov'])), ('p_lov_display_extra', 'false'),
              ('p_lov_display_null', 'true')]
        UNCERTAIN.add('IG popup LOV column on a shared LOV: p_lov_type => SHARED + p_lov_id (f345 shows only SQL_QUERY; '
                      'IMPR1120 / IMPR1140 / SPSS2110 use it)')
    if c.get('cascade'):       # LOV of the row's parent column (BL_SEQ2: BLs of MFST_NBR2)
        p += [('p_lov_cascade_parent_items', q(c['cascade'])), ('p_ajax_items_to_submit', q(c['cascade'])),
              ('p_ajax_optimize_refresh', 'true')]
        UNCERTAIN.add('IG popup LOV column with a cascading parent column (p_lov_cascade_parent_items, p_ajax_items_to_submit; '
                      'as SPSS2110)')
    if c.get('default'):         # Forms Initial Value (InitializeValue)
        p += [('p_default_type', q('STATIC')), ('p_default_expression', q(c['default']))]
    if c.get('default_item'):  # Forms Initial Value / WHEN-NEW-RECORD-INSTANCE default kept in a page item
        p += [('p_default_type', q('ITEM')), ('p_default_expression', q(c['default_item']))]
        UNCERTAIN.add('IG column default from a page item: p_default_type => ITEM + p_default_expression (as IMPR1140)')
    if c.get('read_only'):
        each = c.get('each_row', False)
        p += [('p_readonly_condition_type', q('EXPRESSION')), ('p_readonly_condition', lit(c['read_only'])),
              ('p_readonly_condition2', q('PLSQL')), ('p_readonly_for_each_row', 'true' if each else 'false')]
        UNCERTAIN.add('IG column read-only condition EXPRESSION / PLSQL: p_readonly_for_each_row false = one test for the grid '
                      '(MAKE_BLOCK_QUERY_ONLY for REQ_STA_CD 4 / 6), true = per row (container status <> 3; as SPSS3140)')
    p += FILTER + [('p_is_primary_key', 'false'), ('p_duplicate_value', 'true'), ('p_include_in_export', 'true')]
    return call('create_region_column', p, c.get('comment'))
def grid_row_columns(rk):
    out = []
    for name, itype, seq, extra in [('APEX$ROW_ACTION', 'NATIVE_ROW_ACTION', 20, []),
                                    ('APEX$ROW_SELECTOR', 'NATIVE_ROW_SELECTOR', 10,
                                     [('p_attribute_01', q('Y')), ('p_attribute_02', q('Y')), ('p_attribute_03', q('N'))])]:
        key = '%s:col:%s' % (rk, name)
        nid(key, 2)
        out.append(call('create_region_column', [('p_id', ref(key)), ('p_name', q(name)), ('p_item_type', q(itype)),
                                                 ('p_display_sequence', str(seq))] + extra))
    return out
def editable_grid(rk, uid, edit_ops, cols, hidden, empty_msg, rows):
    gk, rpk, vk = rk + ':ig', rk + ':igr', rk + ':igv'
    nid(gk, 3); nid(rpk, 3); nid(vk, 3)
    out = [call('create_interactive_grid', [
        ('p_id', ref(gk)), ('p_internal_uid', uid), ('p_is_editable', 'true'), ('p_edit_operations', q(edit_ops)),
        ('p_lost_update_check_type', q('VALUES')), ('p_add_row_if_empty', 'false'), ('p_submit_checked_rows', 'false'),
        ('p_lazy_loading', 'false'), ('p_requires_filter', 'false'), ('p_select_first_row', 'true'),
        ('p_fixed_row_height', 'true'), ('p_pagination_type', q('SET')), ('p_show_total_row_count', 'true'),
        ('p_no_data_found_message', q(empty_msg)), ('p_show_toolbar', 'true'),
        ('p_toolbar_buttons', q('SEARCH_COLUMN:SEARCH_FIELD:ACTIONS_MENU:RESET')),
        ('p_enable_save_public_report', 'false'), ('p_enable_subscriptions', 'true'), ('p_enable_flashback', 'true'),
        ('p_define_chart_view', 'true'), ('p_enable_download', 'true'), ('p_download_formats', q('CSV:HTML:XLSX:PDF')),
        ('p_enable_mail_download', 'true'), ('p_fixed_header', q('PAGE')), ('p_show_icon_view', 'false'), ('p_show_detail_view', 'false')])]
    out.append(call('create_ig_report', [('p_id', ref(rpk)), ('p_interactive_grid_id', ref(gk)), ('p_static_id', q(uid[:-1] + '2')),
                                         ('p_type', q('PRIMARY')), ('p_default_view', q('GRID')), ('p_rows_per_page', str(rows)),
                                         ('p_show_row_number', 'false'), ('p_settings_area_expanded', 'true')]))
    UNCERTAIN.add('create_ig_report p_rows_per_page (Forms Records Displayed; not in f345; IMPR1120 / IMPR1140 use it)')
    out.append(call('create_ig_report_view', [('p_id', ref(vk)), ('p_report_id', ref(rpk)), ('p_view_type', q('GRID')),
                                              ('p_stretch_columns', 'true'), ('p_srv_exclude_null_values', 'false'),
                                              ('p_srv_only_display_columns', 'true'), ('p_edit_mode', 'false')]))
    for i, name in enumerate(cols):
        key = '%s:igc:%s' % (rk, name)
        nid(key, 3)
        out.append(call('create_ig_report_column', [('p_id', ref(key)), ('p_view_id', ref(vk)), ('p_display_seq', str(i)),
                                                    ('p_column_id', ref('%s:col:%s' % (rk, name))),
                                                    ('p_is_visible', 'false' if name in hidden else 'true'), ('p_is_frozen', 'false')]))
    return out
def k(pg, name):
    return '%d:plug:%s' % (pg, name)
def other_message_names():
    """Text Messages of the other component exports of the application: name -> p_message_text literal (one name per
       message, as SPSS2120)."""
    names = {}
    for d in sorted(os.listdir(os.path.join(ROOT, 'apex'))):
        f = os.path.join(ROOT, 'apex', d, 'f345_%s.sql' % d.lower())
        if d != FORM and os.path.isfile(f):
            for m in re.finditer(r"create_message\(\s*p_id=>[^\n]*\n,p_name=>'([^']+)'(.*?)\n\);", open(f, encoding='utf-8').read(), re.S):
                t_ = re.search(r"\n,p_message_text=>(.*)", m.group(2))
                names[m.group(1)] = t_.group(1).strip() if t_ else None
    return names
MESSAGE_NAMES = []   # final Text Message names (spec section 11)
REUSED_MESSAGES = [] # Text Messages of another export with the same name and text: used as they are
def shared_components():
    """shared LOVs and Text Messages of this export (as gen_apex_spss4140.py; a name used twice in this export or by
       another export gets the suffix _<ORA code>, FORMS_APX 005; the same name and text of another export is reused)"""
    out = []
    UNCERTAIN.add(lov_apx.UNCERTAIN)
    for name, sql, cols, s in LOVS:
        key = '%d:lov:%s' % (SHARED_BASE, name)
        nid(key, 5)
        b = [call('create_list_of_values', [('p_id', ref(key)), ('p_lov_name', q(name))] + lov_apx.lov_attributes(sql, q),
                  'Source: ' + FORM + ' ' + s + ' / spec 6')]
        for i, (c, h, dt, visible) in enumerate(lov_apx.column_definitions(cols)):
            ck = '%d:lovc:%s:%s' % (SHARED_BASE, name, c)
            nid(ck, 6)
            b.append(call('create_list_of_values_cols', [
                ('p_id', ref(ck)), ('p_lov_id', ref(key)), ('p_query_column_name', q(c)),
                ('p_heading', q(h)), ('p_display_sequence', str((i + 1) * 10)), ('p_data_type', q(dt))]
                + lov_apx.column_attributes(visible)))
        out.append(block('application/shared_components/user_interface/lovs/' + name.lower(), '\n'.join(b)))
    taken = other_message_names()
    for name, text, s in MESSAGES:
        code = re.search(r'ORA-(\d{5})', s).group(1)
        same = [n for n in (name, '%s_%s' % (name, code)) if taken.get(n) == q(text)]
        if same:             # the same constraint text exists already: FORMS_APX finds it by name
            REUSED_MESSAGES.append(same[0])
            continue
        if name in taken or name in MESSAGE_NAMES:
            name = '%s_%s' % (name, code)   # FORMS_APX 005 looks up <constraint>_<code> first
        if name in taken or name in MESSAGE_NAMES:
            raise SystemExit('Text Message name %s used twice' % name)
        MESSAGE_NAMES.append(name)
        key = '%d:msg:%s' % (SHARED_BASE, name)
        nid(key, 3)
        out.append(block('application/shared_components/globalization/messages/' + name.lower(),
                         call('create_message', [('p_id', ref(key)), ('p_name', q(name)),
                                                 ('p_message_language', q('ar-sa')), ('p_message_text', q(text))],
                              'Source: %s.%s (constraint %s) / spec 11' % (FORM, s, name))))
    UNCERTAIN.add('wwv_flow_api.create_message (Text Message; f345 has none; IMPR1110 / IMPR1120 / IMPR1140 use it) - p_message_language ar-sa')
    return out
# ============================================================================= checks
def names_of(text, api):
    out = []
    for chunk in text.split('wwv_flow_api.%s(' % api)[1:]:
        m = re.search(r"\n[ ,]p_name=>'([^']+)'", chunk[:chunk.find('\n);')])
        if m: out.append(m.group(1))
    return out
def selfcheck(text):
    problems = (grid_columns.check(text) + conditional_parent_items.check(text) + per_request_items.check(text) + region_display_selector.check(text) + page_popup_lov.check(text) + ig_popup_lov.check(text) + static_ids.check(text) + tabs_container.check(text) + ig_column_action.check(text) + never_process.check(text) + ig_sort.check(text) + readonly_text.check(text) + items_to_submit.check(text) + client_condition.check(text)
                + search_page.check(text) + item_icons.check(text) + lov_apx.check(text) + functions_drawer.check_form_page(text)
                + cic_amsg.check_export(text) + (lock_items.check(text) if hasattr(lock_items, 'check') else []))
    ref_txt = open(REF, encoding='utf-8', errors='replace').read()
    others = '\n'.join(open(f, encoding='utf-8', errors='replace').read() for f in OTHER_EXPORTS)
    problems += sql_syntax.check(text, set(re.findall(r"p_name=>'(P\d+_[A-Z0-9_$#]+)'", ref_txt + others)))
    pkg_txt = re.sub(r'--[^\n]*', '', open(PKG, encoding='utf-8').read())
    if 'wwv_flow_imp' in text: problems.append('wwv_flow_imp found')
    allowed = {'__WORKSPACE_ID__', '__APP_ID__', '__SCHEMA_NAME__', '__ID_OFFSET__'}
    ph = set(re.findall(r'__[A-Z_]+__', text))
    if ph - allowed: problems.append('unexpected placeholders %s' % sorted(ph - allowed))
    if re.search(r'password|pwd', text, re.I): problems.append('password text found')
    code = '\n'.join(l for l in text.splitlines() if not l.startswith('--') and not re.match(r'^[ ,]p_\w*comment=>', l))
    if re.search(r'\bAI_[A-Z]', code): problems.append('AI_ item name found')
    if re.search(r'\bpkg_\w+\.|IMPR\d{4}\.|SPSS(?!%s)\d{4}\.' % FORM[4:], code, re.I): problems.append('page calls pkg_ / another form package')
    fx = forms_apx_helpers.forms_apx_members(ROOT)
    for name in set(re.findall(r'FORMS_APX\.([A-Z0-9_$]+)', code)):
        if name not in fx: problems.append('FORMS_APX.%s not in forms_apx.sql' % name)
    for m in re.finditer(r'FORMS_APX\.([A-Z0-9_$]+)\(([^()]*(?:\([^()]*\)[^()]*)*)\)', code):
        name, args = m.groups()
        given = set(re.findall(r'(?<![.\w])([A-Z0-9_$]+)\s*=>', re.sub(r'\([^()]*\)', '()', args)))
        if name in fx and given and not given <= fx[name]:
            problems.append('call FORMS_APX.%s: unknown parameters %s' % (name, sorted(given - fx[name])))
    for j in re.findall(r"p_action=>'NATIVE_JAVASCRIPT_CODE'\n,p_attribute_01=>(.*?)\n(?=[,)])", text, re.S):
        if j.count("',\n") + 1 > 3: problems.append('JavaScript action > 3 lines')
    for bad in ('ON_DEMAND', 'p_javascript_file_urls', 'AJAX_FUNCTION', 'NATIVE_DISABLE', 'NATIVE_ENABLE'):
        if bad in code: problems.append('not allowed: ' + bad)
    defined = re.findall(r'[ ,]p_id=>wwv_flow_api\.id\((\d+)\)', text)
    if len(defined) != len(set(defined)): problems.append('duplicate p_id')
    ref_ids = set(re.findall(r'(?:^|[ ,])p_id=>wwv_flow_api\.id\((\d+)\)', ref_txt))
    if set(defined) & ref_ids: problems.append('ids clash with f345')
    other_ids = set(re.findall(r'(?:^|[ ,])p_id=>wwv_flow_api\.id\((\d+)\)', others))
    if set(defined) & other_ids: problems.append('ids clash with the other component exports: %s' % sorted(set(defined) & other_ids)[:5])
    all_ids = set(re.findall(r'(?:^|[ ,])p_id=>wwv_flow_api\.id\((\d+)\)', '\n'.join(
        open(f, encoding='utf-8', errors='replace').read() for f in ALL_EXPORTS)))
    if set(defined) & all_ids: problems.append('ids clash with a component export of 202530: %s' % sorted(set(defined) & all_ids)[:5])
    if PAGE_GROUP_SPSS not in other_ids: problems.append('page group SPSS %s not in the SPSS1100 export' % PAGE_GROUP_SPSS)
    missing = set(re.findall(r'wwv_flow_api\.id\((\d+)\)', text)) - set(defined) - ref_ids - other_ids
    if missing: problems.append('ids used but defined nowhere: %s' % sorted(missing))
    for k_, v in F345.items():
        if v not in ref_ids: problems.append('f345 id %s (%s) not in f345.sql' % (k_, v))
    ref_items = set(names_of(ref_txt, 'create_flow_item')) | set(names_of(others, 'create_flow_item'))
    for n in names_of(text, 'create_flow_item'):
        if n in ref_items: problems.append('application item %s already exists (f345 / other export)' % n)
    ref_items |= set(names_of(text, 'create_flow_item'))
    for n in ('SSO_APP_USER', 'P_CURR_PORT_CD', 'P_GLOBAL_V_WS_ID', 'V_USR_TYPE', 'P_JOB_ID', 'P_PORT_TYPE'):
        if n not in ref_items: problems.append('application item %s not in f345 / the 203530 exports' % n)
    lovs_here = set(re.findall(r"p_lov_name=>'([^']+)'", text))
    other_lovs = set(re.findall(r"p_lov_name=>'([^']+)'", ref_txt + others))
    for n in lovs_here & other_lovs: problems.append('LOV %s already exists (f345 / other export)' % n)
    for n in REUSED_LOVS:
        if n not in OTHER_LOV_IDS: problems.append('reused LOV %s not in the 203530 exports' % n)
    for n in set(re.findall(r"p_named_lov=>'([^']+)'", text)):
        if n not in lovs_here | other_lovs: problems.append('named LOV %s not defined' % n)
    spec_raw = open(PKG, encoding='utf-8').read()
    body_raw = open(PKG.replace('_spec.sql', '_body.sql'), encoding='utf-8').read()
    members = {}
    for m in re.finditer(r'(?ms)^\s*(?:PROCEDURE|FUNCTION)\s+(\w+)\s*(\((.*?)\))?\s*(?:RETURN\s+\w+\s*)?;', pkg_txt):
        members[m.group(1).upper()] = set(re.findall(r'(?m)(?:^|,|\()\s*([A-Z_0-9$]+)\s+(?:IN|OUT)\b', m.group(3) or ''))
    for m in re.finditer(FORM + r'\.([A-Z_0-9]+)(\(([^()]*(?:\([^()]*\)[^()]*)*)\))?', code):
        name, args = m.group(1), m.group(3) or ''
        if name not in members:
            problems.append('%s.%s not in %s_spec.sql' % (FORM, name, FORM.lower()))
            continue
        given = set(re.findall(r'(?<![.\w])([A-Z0-9_$]+)\s*=>', re.sub(r'\([^()]*\)', '()', args)))
        if given - members[name]:
            problems.append('call %s.%s: unknown parameters %s' % (FORM, name, sorted(given - members[name])))
    for name in re.findall(r"p_(?:name|process_name|validation_name)=>'([^']*)'", text):
        if '.' in name and ' ' not in name and not name.startswith('P'): problems.append('dot in component name ' + name)
    page_items_ = set(names_of(text, 'create_page_item'))
    for n in page_items_:
        if len(n.encode()) > 30: problems.append('page item name longer than 30 bytes: ' + n)
    app_items = ref_items | {'APP_USER', 'REQUEST', 'APP_ID'}
    for b in set(re.findall(r"(?<![\w$&])[:](P\d+_\w+|P_\w+|G_\w+|SSO_APP_USER|V_USR_TYPE|P0_PAGE_PK)\b", code)):
        if b not in page_items_ | app_items and not b.startswith('P0_'): problems.append('bind :%s has no item' % b)
    for b in set(re.findall(r"&(P\d+_\w+)\.", code)):
        if b not in page_items_ and not b.startswith('P0_'): problems.append('substitution &%s. has no item' % b)
    for b in set(re.findall(r"p_attribute_0[23]=>'([^']+)'", code)):
        for i in b.split(','):
            if re.match(r'P\d+_', i) and i not in page_items_: problems.append('FOS item %s missing' % i)
    if text.count('\nbegin\n') != text.count('\nend;\n/'): problems.append('begin/end not balanced')
    if "p_name=>'NUMBER ONLY'" in text: problems.append('NUMBER ONLY DA on a form page (it belongs to page 0)')
    for c in text.split('wwv_flow_api.create_page_item(')[1:]:
        c = c[:c.find('\n);')]
        if "p_display_as=>'NATIVE_NUMBER_FIELD'" in c and number_only.CLASS not in c and not any(
                re.search(r"p_name=>'P\d+_%s'" % d, c) for d in DECIMAL_ITEMS):
            problems.append('number field without class %s' % number_only.CLASS)
    for p in parameter_names.unqualified_in_sql(spec_raw, body_raw):
        problems.append('package body: parameter not qualified inside SQL: %s' % (p,))
    problems += ['package: BOOLEAN %s inside SQL in %s (no BOOLEAN in SQL on 12.1.0.2: ORA-00920)' % (b, m)
                 for m, b, _ in parameter_names.boolean_in_sql(spec_raw, body_raw)]
    problems += ['package: exception %s does not exist (PLS-00201): %s' % (x, l)
                 for x, l in parameter_names.unknown_exceptions(spec_raw, body_raw)]
    for p in parameter_names.private_functions_in_sql(spec_raw, body_raw):
        problems.append('package body: private function inside SQL: %s' % (p,))
    if re.search(r'\b[IO]{1,2}_[A-Z]\w*\s+(IN|OUT)\b', spec_raw): problems.append('I_ / IO_ / O_ parameter in the spec')
    for name in re.findall(r'(?m)^\s*(?:PROCEDURE|FUNCTION)\s+(\w+)', spec_raw + body_raw):
        if len(name.encode()) > 30: problems.append('identifier longer than 30 bytes: ' + name)
    for name in re.findall(r'(?m)^\s+([A-Z_0-9]+)\s+(?:IN|OUT)\b', spec_raw):
        if len(name.encode()) > 30: problems.append('parameter longer than 30 bytes: ' + name)
    problems += ['package: FORMS_APX helper copy %s' % (x,) for x in forms_apx_helpers.leftovers(body_raw)]
    problems += ['package: %s' % (x,) for x in forms_apx_helpers.unknown_calls(body_raw, ROOT)]
    counts = {k_: len(re.findall(r'wwv_flow_api\.%s\(' % k_, text)) for k_ in [
        'create_page', 'create_page_plug', 'create_page_item', 'create_page_button', 'create_page_validation',
        'create_page_process', 'create_page_da_event', 'create_page_da_action', 'create_page_computation', 'create_page_branch',
        'create_region_column', 'create_interactive_grid', 'create_ig_report_column', 'create_list_of_values', 'create_flow_item',
        'create_message']}
    counts['NATIVE_JAVASCRIPT_CODE actions'] = text.count("p_action=>'NATIVE_JAVASCRIPT_CODE'")
    counts['FOS actions'] = text.count("p_action=>'PLUGIN_COM.FOS.EXECUTE_PLSQL_CODE'")
    return problems, counts, sorted(ph)
