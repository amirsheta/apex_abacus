# -*- coding: utf-8 -*-
"""
build_trace.py - SPSS2120 traceability: every Forms object of forms/SPSS/SPSS2120_fmb.xml -> APEX target or rationale.
Mapping is found from the citations: an APEX component of apex/SPSS2120/f345_spss2120.sql or a member of package SPSS2120
(plsql/SPSS2120/spss2120_spec.sql + body) whose comment / source names the Forms object (BLOCK.ITEM.TRIGGER, BLOCK.TRIGGER,
program unit). Objects without a citation are classified by the rules below (phase 2, OLB frame, Designer, UI only).
Writes registry/SPSS2120_registry.sql and work/SPSS2120/step03/trace.md (section 14 of the page spec).
Usage (from forms_to_apex_toolkit): python3 -I work/SPSS2120/step03/build_trace.py
"""
import os, re, collections
import xml.etree.ElementTree as ET

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
NS = '{http://xmlns.oracle.com/Forms}'
XML = os.path.join(ROOT, 'forms', 'SPSS', 'SPSS2120_fmb.xml')
EXPORT = os.path.join(ROOT, 'apex', 'SPSS2120', 'f345_spss2120.sql')
SPEC = os.path.join(ROOT, 'plsql', 'SPSS2120', 'spss2120_spec.sql')
BODY = os.path.join(ROOT, 'plsql', 'SPSS2120', 'spss2120_body.sql')
fm = ET.parse(XML).getroot().find(NS + 'FormModule')

# ---------------------------------------------------------------- citations in the export
def unistr(s):
    return re.sub(r'\\([0-9A-F]{4})', lambda m: chr(int(m.group(1), 16)), s)
export = open(EXPORT, encoding='utf-8').read()
COMP = {'create_page_process': ('PROCESS', 'p_process_name'), 'create_page_validation': ('VALIDATION', 'p_validation_name'),
        'create_page_da_event': ('DA', 'p_name'), 'create_page_plug': ('REGION', 'p_plug_name'),
        'create_page_item': ('PAGE_ITEM', 'p_name'), 'create_page_button': ('BUTTON', 'p_button_name'),
        'create_list_of_values': ('LOV', 'p_lov_name'), 'create_message': ('MESSAGE', 'p_name'),
        'create_flow_item': ('APP_ITEM', 'p_name'), 'create_page_computation': ('COMPUTATION', 'p_computation_item'),
        'create_page': ('PAGE', 'p_name')}
components = []   # (type, name, page, text)
page = None
for chunk in re.split(r'(?=wwv_flow_api\.create_\w+\(|prompt --application/pages/page_)', export):
    m = re.match(r'prompt --application/pages/page_0*(\d+)', chunk)
    if m:
        page = int(m.group(1))
        continue
    m = re.match(r'wwv_flow_api\.(create_\w+)\(', chunk)
    if not m or m.group(1) not in COMP:
        continue
    typ, attr = COMP[m.group(1)]
    body = chunk[:chunk.find('\n);')]
    n = re.search(r"\n[ ,]%s=>(?:unistr\()?'((?:[^']|'')*)'" % attr, body)
    name = unistr(n.group(1)) if n else '?'
    pg = page if typ not in ('LOV', 'MESSAGE', 'APP_ITEM') else None
    if typ == 'REGION':
        sid = re.search(r"\n,p_region_name=>'([^']*)'", body)
        name = '%s (%s)' % (sid.group(1), name) if sid else name
    components.append((typ, name, pg, unistr(body)))

spec_txt = open(SPEC, encoding='utf-8').read()
members = []      # (name, comment + declaration)
for m in re.finditer(r'((?:\n[ \t]*--[^\n]*)+)\n\s*(?:PROCEDURE|FUNCTION)\s+(\w+)', spec_txt):
    members.append((m.group(2), m.group(1)))
body_txt = open(BODY, encoding='utf-8').read()
private = []      # private helpers of the body with a Source comment
for m in re.finditer(r'((?:\n[ \t]*--[^\n]*)+)\n\s*(?:PROCEDURE|FUNCTION)\s+([a-z]\w*)', body_txt):
    private.append((m.group(2), m.group(1)))

def cites(text, key):
    return re.search(r'(?<![\w$])%s(?![\w$])' % re.escape(key), text) is not None

PRIORITY = ['VALIDATION', 'PROCESS', 'DA', 'COMPUTATION', 'REGION', 'LOV', 'PAGE_ITEM', 'BUTTON', 'MESSAGE', 'APP_ITEM', 'PAGE']
def find(keys):
    for typ in PRIORITY:
        for t, name, pg, text in components:
            if t == typ and any(cites(text, k) for k in keys):
                member = re.search(r'SPSS2120\.([A-Z_0-9]+)', text)
                return (t, name, pg, 'SPSS2120.' + member.group(1) if member else None)
    for name, text in members:
        if any(cites(text, k) for k in keys):
            return ('PACKAGE', 'SPSS2120.' + name, None, 'SPSS2120.' + name)
    for name, text in private:
        if any(cites(text, k) for k in keys):
            return ('PACKAGE', 'SPSS2120 private ' + name, None, None)
    return None

rows = []
def add(otype, oname, comp, cname, pg, member, status, note):
    rows.append((otype, oname, comp, cname, pg, member, status, note))
def DROP(why):
    return (None, None, None, None, 'DROPPED', why)

# ---------------------------------------------------------------- classification rules
FRAME = {'LSIDE', 'EDI_MSG', 'TITLE', 'TOOLBAR', 'CG$CTRL'}
PH2 = 'phase 2 (2026-11-30): functions drawer of page 2120 (SPSS2120.CHECK_FUNCTION / CALL_FUNCTION / EXEC_FUNS)'
PHASE2 = {'EXEC_FUNS', 'EXEC_FUN_CD_04453', 'EXEC_FUN_CD_04451', 'TRNFR_BL_TO_ANTHR_MFST', 'SUBMIT_BL', 'START_SUPPORT',
          'RE_EXPORT_BILL', 'INSERT_GROUP_CHECK', 'INSERT_CHASIH_GROUP', 'DSP_OWNER_CNTNRS', 'DSP_OWNER_BLS', 'DSP_CNTNR_BLS',
          'DSP_BL_CNTNRS', 'CLEAR_CNTNR_WITH_CASE', 'CHNG_MFST_STG', 'CHK_UNLD_DT_UPDT', 'CHECK_PENALITIES_VSS_BILLS',
          'CHECK_ITEMS_SHACIH', 'CHECK_ITEMS_DATA', 'CHECK_CAN_CANCEL_XRAY', 'CHECK_BL_FEES', 'CANCEL_CNTNR_XRAY',
          'CALL_CANCEL_BL', 'CALL_BL_INSTS', 'BL_PARTATIONS', 'BL_DEL_ALL_ITEMS', 'ADD_CNTNS_GRP_ITEMS', 'ACCEPT_BL',
          'ADJ_FUNS', 'CALL_MULTI_BL_ITEMS_LOV', 'GET_OWNER_DLV', 'FILL_DLVY_ORDER', 'EDIT_CNTNR_MRK', 'CHECK_OP',
          'CHECK_ITEM_VALIDTY', 'CHK_EXPORT_CNTNR_OPEN', 'GET_CNT_DCLTN', 'CHK_NUMERIC'}
UI_PU = {'SETUP_MNSFT_TYPE': ('REGION', 'tab pages / item display conditions (MFST_TYPE)'),
         'DISABLE_PTROL': ('PAGE_ITEM', 'Read Only / display conditions of the oil items'),
         'DISABLE_IMP': ('PAGE_ITEM', 'display conditions NOT_EXPORT (types 2, 3, 5)'),
         'CHANGE_BLOCK_ITEMS_PROPS': ('PAGE_ITEM', 'Read Only conditions (WHEN-NEW-RECORD-INSTANCE flags)'),
         'SET_BLOCK_ITEMS': ('PAGE_ITEM', 'Read Only conditions (WHEN-NEW-RECORD-INSTANCE flags)'),
         'RESET_ITEMS': ('PAGE_ITEM', 'flags recomputed on every dialog load'), 'RESET_BLOCKS': ('PAGE_ITEM', 'idem'),
         'ADJ_1_COL': ('PROCESS', 'VSSL_CNTNRS WHEN-NEW-RECORD-INSTANCE (INSPCT_* flags)'),
         'DO_SET_2_COLS': ('PAGE_ITEM', 'XRAY_PLC_TRANSFER / DSP_INSPCT_REASONS display conditions (X-ray functions phase 2)'),
         'INIT_FORM': ('PROCESS', 'WHEN-NEW-FORM-INSTANCE'), 'INIT_REC': ('PROCESS', 'WHEN-CREATE-RECORD'),
         'CHECK_MFST_CNTNRS': ('PROCESS', 'POST-QUERY (P2120_FRAME_CNTNRS)'),
         'SHOW_MFST_LOV': ('PAGE', 'SPSS2120_SEARCH (212001)'), 'MNFST_LOV': ('PAGE', 'SPSS2120_SEARCH (212001)'),
         'SHOW_VSSL_MNFST_LOV': ('PAGE', 'SPSS2120_SEARCH (212001)'), 'CALL_VSSL_MNFST_LOV': ('PAGE', 'SPSS2120_SEARCH (212001)'),
         'CALL_AGNTS_LOV': ('LOV', 'LOV_FRAME_AGNTS'), 'SEA_SHPMT_CALL_AGNTS_LOV': ('LOV', 'LOV_FRAME_AGNTS'),
         'CALL_CTRY_LOV': ('LOV', 'LOV_COUNTRIES'), 'CALL_FRGN_PORTS_LOV': ('LOV', 'LOV_BL_FRGN_PORTS / LOV_OWNER_FRGN_PORTS'),
         'CALL_MULTI_CNTNR_LOV': ('LOV', 'LOV_VSSL_CNTNRS'), 'SHOW_BL_OWNERS': ('LOV', 'LOV_BL_OWNERS'),
         'CGDV$POPULATE_DYNAMIC_LISTS': ('LOV', 'REFERENCE_CODES LOVs (spec 6)'),
         'CGTE$CHECK_CONSTRAINT_VIO': ('MESSAGE', 'Text Messages of the constraints (spec 11)'),
         'TERMINATE_FUN': ('PACKAGE', 'FORMS_APX.FORM_TRIGGER_FAILURE in the function members (APEX rolls back)'),
         'GET_CNTNR_COUNT': ('PACKAGE', 'SPSS2120.BL_ITEMS_GROUP_INSERT (count of the chosen containers)')}
DESIGNER_T = {'ON-ERROR': 'CGTE$CHECK_CONSTRAINT_VIO -> Text Messages (spec 11) / FORMS_APX error handler',
              'KEY-HELP': 'Designer help file', 'ON-MESSAGE': 'Forms message filter',
              'ON-CLEAR-DETAILS': 'master-detail coordination: the grids query on the manifest key (region SQL)',
              'ON-POPULATE-DETAILS': 'idem', 'ON-CHECK-DELETE-MASTER': 'idem (header is query only)',
              'PRE-QUERY': 'CGFK$DEFAULT_WHERE query by look-up value -> IG search / search page',
              'WHEN-NEW-BLOCK-INSTANCE': 'navigation between blocks (tabs / dialogs)',
              'WHEN-TAB-PAGE-CHANGED': 'Forms tab navigation (Tabs Container)', 'WHEN-WINDOW-ACTIVATED': 'window focus',
              'PRE-FORM': 'Designer globals (CG$SPSS2120_QA_GLOBALS) / OLB frame', 'WHEN-TIMER-EXPIRED': 'EDI ticker timer (dropped, IMPR1110 decision)',
              'WHEN-MOUSE-DOWN': 'OLB mouse handling', 'POST-DATABASE-COMMIT': 'APEX commits at the end of the request (no COMMIT in code)'}
CALENDAR = ('intrface.Disp_Calendar', 'intrface.Disp_date_con')

MFST_ROUTES_WHY = ('Forms v19 block MFST_ROUTES (query-only, canvas CG$PAGE_2 of the Designer window WINDOW): no relation, '
                   'no GO_BLOCK / button reaches it - not converted (spec D table, open with the user 2026-12-23)')
def classify_trigger(owner, item, tn, text):
    if owner == 'MFST_ROUTES':
        return DROP(MFST_ROUTES_WHY)
    if owner in FRAME:
        return DROP('OLB frame trigger (toolbar / side menu / title / EDI ticker -> f345 page 0)')
    if tn in DESIGNER_T:
        return DROP(DESIGNER_T[tn])
    if tn.startswith('KEY-') and not item:
        if tn in ('KEY-DELREC',):
            return ('BUTTON', 'DELETE (dialog)', None, None, 'MAPPED', 'confirmation + Process form delete')
        if tn in ('KEY-COMMIT',):
            return ('BUTTON', 'CREATE / SAVE (dialog)', None, None, 'MAPPED', 'submit + Close Dialog')
        if tn in ('KEY-ENTQRY', 'KEY-EXEQRY', 'KEY-CQUERY'):
            return ('PAGE', 'SPSS2120_SEARCH (212001)', 212001, None, 'MAPPED', 'page 0 SEARCH')
        if tn in ('KEY-F9', 'KEY-MENU'):
            return ('REGION', 'FUNCS (page 0 drawer, list Page Functions)', 0, 'SPSS2120.ADJ_FUNS', 'MAPPED', PH2)
        return DROP('Forms key / navigation trigger (page 0 toolbar, grid and dialog navigation)')
    if item and tn in ('KEY-LISTVAL', 'KEY-F4') and any(c in text for c in CALENDAR):
        return ('PAGE_ITEM', 'Hijri text item', None, None, 'MAPPED', 'calendar of the date item (display only in phase 1)')
    if item and tn == 'KEY-LISTVAL':
        return ('LOV', 'Popup LOV of the item', None, None, 'MAPPED', 'LOV form / Designer LOV -> shared LOV (spec 6)')
    if item and tn == 'WHEN-BUTTON-PRESSED' and re.search(r'LIST_VALUES|_LOV\b|LOV\(|SHOW_LOV|CALL_\w*LOV|SHOW_\w+', text, re.I) \
            and not re.search(r'EXEC_FUNS|EXECUTE_FUNCTION|CALL_FORM|OPEN_FORM', text):
        return ('LOV', 'Popup LOV of the item (LOV button)', None, None, 'MAPPED', 'the Popup LOV icon replaces the LOV button')
    if item and tn == 'WHEN-BUTTON-PRESSED':
        return ('DA', '<CODE> EXECUTE-FUNCTION (drawer of page 2120)', 2120, 'SPSS2120.CALL_FUNCTION', 'MAPPED', PH2)
    if item and tn.startswith(('KEY-', 'WHEN-NEW-ITEM-INSTANCE', 'POST-TEXT-ITEM', 'PRE-TEXT-ITEM', 'WHEN-MOUSE')):
        return DROP('item navigation / key trigger (APEX item focus; no keyboard scripts)')
    if 'EXEC_FUNS' in text or 'EXECUTE_FUNCTION' in text:
        return ('PROCESS', 'EXECUTE-FUNCTION', 2120, 'SPSS2120.EXEC_FUNS', 'MAPPED', PH2)
    return None

HDR_DML = DROP('header VSSL_MFSTS is query only in this form (no insert / update / delete); ENABLE_MAFAME of the detail DML is in their PRE-* members')
DATE_CHECK = DROP('Hijri / Gregorian date check of a display-only (not entrable) date item')
OVERRIDE = {
    'VSSL_MFSTS.PRE-INSERT': HDR_DML, 'VSSL_MFSTS.PRE-UPDATE': HDR_DML, 'VSSL_MFSTS.PRE-DELETE': HDR_DML,
    'VSSL_MFSTS.PRE-RECORD': ('PROCESS', 'POST-QUERY (CHECK_MFST_CNTNRS) + display conditions (SETUP_MNSFT_TYPE)', 2120,
                              'SPSS2120.POST_QUERY', 'MAPPED', ''),
    'VSSL_MFSTS.MFST_TYPE.WHEN-VALIDATE-ITEM': ('REGION', 'display conditions on MFST_TYPE (SETUP_MNSFT_TYPE)', None, None, 'MAPPED',
                                                'MFST_TYPE not entrable; CGUV key check dropped (query only)'),
    'VSSL_MFSTS.MFST_NBR.WHEN-VALIDATE-ITEM': DROP('CGUV$CHK_KEYS_ON_VAL_FLD unique key check of a new header (query only)'),
    'VSSL_MFSTS.MFST_DT.WHEN-VALIDATE-ITEM': DATE_CHECK, 'VSSL_MFSTS.MFST_G_DT.WHEN-VALIDATE-ITEM': DATE_CHECK,
    'VSSL_BLS.DCLTN_DT.WHEN-VALIDATE-ITEM': DATE_CHECK, 'VSSL_BLS.DO_DATE.WHEN-VALIDATE-ITEM': DATE_CHECK,
    'VSSL_BLS.APP_DT.WHEN-VALIDATE-ITEM': DATE_CHECK,
    'VSSL_BLS.OPERATION_YARD_IN.WHEN-VALIDATE-ITEM': DATE_CHECK, 'VSSL_BLS.OPERATION_YARD_OUT.WHEN-VALIDATE-ITEM': DATE_CHECK,
    'VSSL_CNTNRS.OPERATION_YARD_IN.WHEN-VALIDATE-ITEM': DATE_CHECK, 'VSSL_CNTNRS.OPERATION_YARD_OUT.WHEN-VALIDATE-ITEM': DATE_CHECK,
    'VSSL_BL_ITEMS.OPERATION_YARD_IN.WHEN-VALIDATE-ITEM': DATE_CHECK, 'VSSL_BL_ITEMS.OPERATION_YARD_OUT.WHEN-VALIDATE-ITEM': DATE_CHECK,
    'VSSL_BLS.PRE-DELETE': ('PROCESS', 'VSSL_BLS PRE-DELETE', 212002, 'SPSS2120.VSSL_BLS_PRE_DELETE', 'MAPPED', ''),
    'VSSL_CNTNRS.PRE-DELETE': ('PROCESS', 'VSSL_CNTNRS PRE-DELETE (+ DELETE CONFIRM)', 212003, 'SPSS2120.VSSL_CNTNRS_PRE_DELETE', 'MAPPED',
                               'one X-ray inspection: confirmation; more: refused'),
    'VSSL_BL_ITEMS.PRE-DELETE': ('PROCESS', 'VSSL_BL_ITEMS PRE-DELETE', 212004, 'SPSS2120.VSSL_BL_ITEMS_PRE_DELETE', 'MAPPED', ''),
    'VSSL_BLS.WHEN-CLEAR-BLOCK': DROP('CHOSEN_FUN / RESET_ITEMS: the dialog recomputes its flags on every load'),
    'VSSL_CNTNRS.WHEN-CLEAR-BLOCK': DROP('idem (+ :GLOBAL.CRRCT_CNTNR of the correction functions, phase 2)'),
    'VSSL_BL_ITEMS.WHEN-CLEAR-BLOCK': DROP('CHOSEN_FUN / RESET_ITEMS: the dialog recomputes its flags on every load'),
    'VSSL_BLS.ENDORSEMENT.WHEN-VALIDATE-ITEM': DROP('body commented out in Forms (DM_3568)'),
    'VSSL_BLS.PNLTY_STA.WHEN-VALIDATE-ITEM': ('PROCESS', 'VSSL_BLS PRE-INSERT / PRE-UPDATE', 212002, 'SPSS2120.VSSL_BLS_PRE_INSERT',
                                              'MAPPED', 'BL_STA_CD := 11 / 1 (BL_STA_CD is display only); PNLTY_STA Select List without null'),
    'VSSL_BLS.BARRELS_QTY.WHEN-VALIDATE-ITEM': ('DA', 'BARRELS_QTY WHEN-VALIDATE-ITEM (NATIVE_ALERT 18-885)', 212002, None, 'MAPPED',
                                                'message only, no RAISE'),
    'VSSL_CNTNRS.PRE-RECORD': ('PROCESS', 'VSSL_CNTNRS WHEN-NEW-RECORD-INSTANCE (ADJ_1_COL)', 212003,
                               'SPSS2120.CNTNRS_NEW_RECORD_INSTANCE', 'MAPPED', ''),
    'VSSL_CNTNRS.SHPMT_TYPE_CD.WHEN-VALIDATE-ITEM': ('PAGE_ITEM', 'P212003_SHPMT_TYPE_CD (Select List without null value)', 212003,
                                                     None, 'MAPPED', 'not null'),
    'BL_OWNER.OWNER_NAME.WHEN-VALIDATE-ITEM': ('PROCESS', 'BL_OWNER PRE-INSERT / PRE-UPDATE (OWNER_STD_NAME)', 212005,
                                               'SPSS2120.BL_OWNER_PRE_INSERT', 'MAPPED', 'STR.STRFORMAT'),
    'BL_OWNER.CTRY_CD.WHEN-VALIDATE-ITEM': DROP('CGFK$WVI_CLR_DEPS_OVF of a hidden item (CTRY_CD := FP_CTRY_CD in PRE-INSERT)'),
    'BL_OWNER.FP_PORT_TYPE_CD.WHEN-VALIDATE-ITEM': DROP('CGFK$WVI_CLR_DEPS_OVF of a hidden item (always 1)'),
}

# ---------------------------------------------------------------- triggers
unmapped = []
for owner_el, owner in [(fm, 'FORM')] + [(b, b.get('Name')) for b in fm.findall(NS + 'Block')]:
    for t in owner_el.findall(NS + 'Trigger'):
        tn = t.get('Name')
        keys = ['%s.%s' % (owner, tn)] + (['FORM.%s' % tn] if owner == 'FORM' else [])
        if keys[0] in OVERRIDE:
            add('TRIGGER', keys[0], *OVERRIDE[keys[0]])
            continue
        hit = None if owner in FRAME else find(keys)
        if hit:
            add('TRIGGER', keys[0], hit[0], hit[1], hit[2], hit[3], 'MAPPED', '')
            continue
        c = classify_trigger(owner, None, tn, t.get('TriggerText') or '')
        if c:
            add('TRIGGER', keys[0], *c)
        else:
            add('TRIGGER', keys[0], None, None, None, None, 'TODO', 'not cited by the export or the package - review')
            unmapped.append(keys[0])
    if owner_el is fm:
        continue
    for it in owner_el.findall(NS + 'Item'):
        for t in it.findall(NS + 'Trigger'):
            tn, iname = t.get('Name'), it.get('Name')
            key = '%s.%s.%s' % (owner, iname, tn)
            if key in OVERRIDE:
                add('TRIGGER', key, *OVERRIDE[key])
                continue
            hit = None if owner in FRAME or tn == 'KEY-LISTVAL' else find([key])
            if hit:
                add('TRIGGER', key, hit[0], hit[1], hit[2], hit[3], 'MAPPED', '')
                continue
            c = classify_trigger(owner, iname, tn, t.get('TriggerText') or '')
            if c:
                add('TRIGGER', key, *c)
            else:
                add('TRIGGER', key, None, None, None, None, 'TODO', 'not cited by the export or the package - review')
                unmapped.append(key)

# ---------------------------------------------------------------- items of the data blocks
for b in fm.findall(NS + 'Block'):
    if b.get('Name') in FRAME:
        continue
    for it in b.findall(NS + 'Item'):
        n = it.get('Name')
        hit = None
        for typ, name, pg, text in components:
            if typ == 'PAGE_ITEM' and re.match(r'P\d+_%s$' % re.escape(n), name) and (
                    '%s.%s' % (b.get('Name'), n) in text or b.get('Name') == 'VSSL_MFSTS' and pg == 2120):
                hit = (typ, name, pg)
                break
        if not hit and n == 'L_DCLTN_ST_DCLTN_STA_DESC':
            hit = ('PAGE_ITEM', 'P212002_DCLTN_STA_DESC', 212002)
        if b.get('Name') == 'MFST_ROUTES':
            add('ITEM', '%s.%s' % (b.get('Name'), n), *DROP(MFST_ROUTES_WHY))
        elif hit:
            add('ITEM', '%s.%s' % (b.get('Name'), n), hit[0], hit[1], hit[2], None, 'MAPPED', '')
        elif it.get('ItemType') == 'Push Button' or n.endswith(('_BUT', '_LOV', '_BTN')):
            add('ITEM', '%s.%s' % (b.get('Name'), n), *DROP('LOV / function button: Popup LOV of the item, or a phase 2 function'))
        else:
            add('ITEM', '%s.%s' % (b.get('Name'), n), *DROP('not displayed / Designer helper item (CG$ / control)'))

# ---------------------------------------------------------------- program units
for pu in fm.findall(NS + 'ProgramUnit'):
    n = pu.get('Name')
    hit = find([n])
    if not hit and n in PHASE2:
        hit = ('PROCESS', 'EXECUTE-FUNCTION / FUNCTION CONFIRMED (functions drawer)', 2120, 'SPSS2120.EXEC_FUNS')
    if hit:
        add('PROGRAM_UNIT', n, hit[0], hit[1], hit[2], hit[3], 'MAPPED', '')
    elif n in UI_PU:
        add('PROGRAM_UNIT', n, UI_PU[n][0], UI_PU[n][1], None, None, 'MAPPED', 'declarative APEX')
    elif n.startswith(('CGFK$QRY', 'CGFK$CHK', 'CGSF$CLRLU', 'CGUV$', 'CGRI$')):
        add('PROGRAM_UNIT', n, 'PACKAGE', 'SPSS2120 look-up / key / restrict members', None, None, 'MAPPED',
            'Designer look-up / unique key / delete-restrict unit (folded into the members that use it)')
    else:
        add('PROGRAM_UNIT', n, *DROP('Designer / OLB frame unit (canvases, query mode, EDI messages, timers, TMPLT, KEY_CONTROL)'))

# ---------------------------------------------------------------- the rest
for r_name, target in [('CGFK$VB_VM_FK', 'VSSL_BLS grid SQL (manifest keys)'), ('CGFK$VC_VM_FK', 'VSSL_CNTNRS grid SQL (manifest keys)'),
                       ('CGFK$VBI_VB_FK', 'VSSL_BL_ITEMS grid SQL (BL_SEQ = selected BL, P2120_BL_SEQ)')]:
    add('RELATION', r_name, 'REGION', target, 2120, None, 'MAPPED', 'dialogs: MANIFEST CONTEXT / CURRENT BL processes')
for l in fm.findall(NS + 'LOV'):
    add('LOV', l.get('Name'), *DROP('Designer LOV; replaced by the shared LOVs of spec 6'))
for rg in fm.findall(NS + 'RecordGroup'):
    add('RECORD_GROUP', rg.get('Name'), *DROP('record group of a Designer LOV / dynamic list (REFERENCE_CODES LOVs)'))
for lf, pg in (('LOV_CNTNR_BLS', 9006), ('LOV_BL_CNTNRS', 9007), ('LOV_BL_INSTS', 9008)):
    add('LOV_FORM', lf, 'PAGE', '%s (%d, read-only dialog)' % (lf, pg), pg, 'SPSS2120.CALL_FUNCTION', 'MAPPED',
        'display list of a function (CD10 / CD30 / SHOW_BL_INSTS)')
for lf, lov in [('LOV_MULTI_CNTNRS', 'LOV_MULTI_CNTNRS (Checkbox Group P212004_SELECTED_CNTNRS)'),
                ('LOV_MULTI_BL_ITEMS', 'LOV_MULTI_BL_ITEMS (Checkbox Group P212002_DECOMP_ITEMS)'),
                ('SUPPORT_ENTRY', 'SUPPORT_ENTRY (9001, dialog)')]:
    add('LOV_FORM', lf, 'LOV', lov, None, 'SPSS2120.CALL_FUNCTION', 'MAPPED', 'called by a function (phase 2)')
for lf, lov in [('LOV_FRAME_AGNTS', 'LOV_FRAME_AGNTS'), ('LOV_BL_OWNERS', 'LOV_BL_OWNERS'), ('LOV_VSSL_CNTNRS', 'LOV_VSSL_CNTNRS'),
                ('LOV_OIL_BUYERS', 'LOV_OIL_BUYERS'), ('LOV_CNTNR_TYPES', 'LOV_CNTNR_TYPES'), ('LOV_SEA_FRGN_PORTS', 'LOV_BL_FRGN_PORTS / LOV_OWNER_FRGN_PORTS'),
                ('LOV_IMPR', 'LOV_IMPR'), ('LOV_VSSL_MFSTS', 'SPSS2120_SEARCH (212001) / LOV_OPEN_MANIFESTS (functions)'),
                ('LOV_VSSL_BLS', 'VSSL_BLS grid of page 2120 / page 9003 (DSP_OWNER_BLS)')]:
    add('LOV_FORM', lf, 'LOV', lov, None, None, 'MAPPED', 'called LOV form -> shared LOV (LOV_APX 009)')
for a in fm.findall(NS + 'Alert'):
    n = a.get('Name')
    if n in ('CFG_ERROR', 'CFG_INFORMATION', 'CFG_WARNING_A', 'USR_WARNING_B', 'USR_WARNING_C'):
        add('ALERT', n, 'MESSAGE', 'validation texts / page messages (FORMS_APX)', None, None, 'MAPPED', 'STR.DispAlert / DispArbMsg')
    elif n in ('USR_CONFIRM', 'USR_CONFIRM_B'):
        add('ALERT', n, 'DA', 'NATIVE_CONFIRM (DELETE / SAVE of the dialogs)', None, None, 'MAPPED', '18-283, container X-ray question')
    else:
        add('ALERT', n, *DROP('OLB alert (ask commit / system error): APEX saves on submit'))
PARAMS = {'P_MODULE_ID': ('PAGE_ITEM', 'P2120_MODULE_ID', 2120), 'P_CURR_PORT_CD': ('APP_ITEM', 'P_CURR_PORT_CD', None),
          'P_USER_ID': ('APP_ITEM', 'SSO_APP_USER', None), 'P_WS_ID': ('APP_ITEM', 'P_GLOBAL_V_WS_ID', None),
          'P_USER_TYPE': ('APP_ITEM', 'V_USR_TYPE', None), 'P_CLASS_CD': ('APP_ITEM', 'P_CLASS_CD', None),
          'P_PORT_TYPE': ('APP_ITEM', 'P_PORT_TYPE', None), 'P_MFST_TYPE': ('APP_ITEM', 'P_MFST_TYPE (SPSS2110)', None),
          'P_SHPG_AGNT_NBR': ('APP_ITEM', 'P_SHPG_AGNT_NBR (SPSS2110)', None), 'P_JOB_ID': ('APP_ITEM', 'P_JOB_ID (SPSS2110)', None),
          'P_MFST_PORT_CD': ('APP_ITEM', 'P_MFST_PORT_CD (new)', None), 'P_MFST_NBR': ('APP_ITEM', 'P_MFST_NBR (new)', None),
          'P_MFST_DT': ('APP_ITEM', 'P_MFST_DT (new)', None), 'P_MFST_STAT': ('APP_ITEM', 'P_MFST_STAT (new)', None),
          'P_MOSAFANEH': ('APP_ITEM', 'P_MOSAFANEH (new)', None), 'MFST_DT_CHK_DAYS': ('PACKAGE', 'SPSS2120 private mfst_dt_chk_days', None),
          'P_BL_SEQ': ('PAGE_ITEM', 'P2120_BL_SEQ', 2120), 'RESET_BLOCKS': ('PAGE_ITEM', 'dialog flags', None),
          'RESET_ITEMS': ('PAGE_ITEM', 'dialog flags', None)}
for p in fm.findall(NS + 'ModuleParameter'):
    n = p.get('Name')
    if n in PARAMS:
        c, cn, pg = PARAMS[n]
        add('PARAMETER', n, c, cn, pg, None, 'MAPPED', 'spec 13')
    elif n == 'DUP_CNTNR_MRK_ALLOW':
        add('PARAMETER', n, 'PAGE_ITEM', 'P212003_CHOSEN_FUN = FORCE_SAVE_CNTNR', 212003, 'SPSS2120.VSSL_CNTNRS_PRE_UPDATE',
            'MAPPED', 'set to 1 only by FORCE_SAVE_CNTNR')
    elif n == 'P_CRCT_UNLD_PORT':
        add('PARAMETER', n, None, None, None, None, 'DROPPED', 'not read by the form code (CRCT_UNLD_PORT opens CTRY_CD / FRGN_PORT_CD)')
    else:
        add('PARAMETER', n, *DROP('used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers)'))
CANVAS = {'CG$PAGE_1': ('REGION', 'VSSL_MFSTS + CG$M_TAB_1 (page 2120)', 2120), 'CG$M_TAB_1': ('REGION', 'CG$M_TAB_1 (Tabs Container)', 2120),
          'CG$TAB_1': ('REGION', 'CG$TAB_1 (Tabs Container of dialog 212002)', 212002)}
for c in fm.findall(NS + 'Canvas'):
    n = c.get('Name')
    add('CANVAS', n, *((CANVAS[n] + (None, 'MAPPED', 'tab pages -> sub-regions')) if n in CANVAS else DROP('OLB frame canvas')))
for w in fm.findall(NS + 'Window'):
    add('WINDOW', w.get('Name'), 'PAGE', 'SPSS2120 (+ dialogs 212002 - 212005)', 2120, None, 'MAPPED', '')
for l in fm.findall(NS + 'AttachedLibrary'):
    n = l.get('Name')
    if n == 'CIC_LIB':
        add('LIBRARY', n, 'PACKAGE', 'FORMS_APX / ACTIVITY_DB / HIJDATE_DB', None, None, 'MAPPED', 'STR, ACTIVITY, HIJDATE')
    elif n == 'CIC_AMSG':
        add('LIBRARY', n, 'MESSAGE', 'FORMS_APX.ARABIC_MESSAGE / constants / Text Messages', None, None, 'MAPPED', 'texts')
    else:
        add('LIBRARY', n, *DROP('frame / client library (windows, timers, help, DLLs, TMPLT)'))
add('EXTERNAL', 'SPSS2110 CD20_OPEN_DTLS_FRM -> SPSS2120', 'APP_ITEM', 'P_MFST_PORT_CD / P_MFST_NBR / P_MFST_DT / P_MFST_STAT',
    None, 'SPSS2110.CALL_FUNCTION', 'MAPPED', 'SPSS2110 003 open_module sets the application items (stage <= 1: 18-810 on 2110)')
add('EXTERNAL', 'report module of ISSUE_SHORT_CERTFY / PRINT_SHORT_CERTFY (FUN_MODULE)', 'PACKAGE', '<REPORT>_ARD', None,
    'SPSS2120.CALL_FUNCTION', 'TODO', 'the RDF of the shortage certificate is not in the repository: ARD package to convert')
add('EXTERNAL', 'menu entry with P_MOSAFANEH', 'APP_ITEM', 'P_MOSAFANEH', None, None, 'TODO', 'navigation menu link of 203530')
add('EXTERNAL', 'SEA_SHPMT / ACTIVITY_DB / HIJDATE_DB signatures', 'PACKAGE', 'SPSS2120 calls', None, None, 'TODO',
    'confirm with the DBA before compiling (inventory 15)')

# ---------------------------------------------------------------- write
cnt = collections.Counter(r[6] for r in rows)
def s(v):
    return 'NULL' if v is None else str(v) if isinstance(v, int) else "'%s'" % str(v).replace("'", "''")
summary = ', '.join('%s %d' % kv for kv in sorted(cnt.items()))
out = ['''-- =============================================================================
-- SPSS2120 - migration registry rows (scripts/create_migration_registry.sql)
-- Purpose : MIG_FORM_REGISTRY row for the form + one MIG_OBJECT_MAP row per Forms object
--           (traceability matrix, analysis/SPSS2120/SPSS2120_apex_page_spec.md section 14)
-- Form    : SPSS2120.fmb (تفاصيل المانفيست)
-- Author  : Claude Code
-- Date    : 2026-11-30
-- Version : 2.0 (step 03, package SPSS2120 version 002, phases 1 and 2)
-- Generated by work/SPSS2120/step03/build_trace.py - %d objects: %s.
-- app_id 203530 = the SPSS application built from f345 (analysis/SPSS/SPSS_application_plan.md).
-- Re-runnable: deletes the form's rows first. NOT executed (CLAUDE.md 6.10).
-- =============================================================================
SET DEFINE OFF

DELETE FROM mig_object_map    WHERE form_name = 'SPSS2120';
DELETE FROM mig_form_registry WHERE form_name = 'SPSS2120';

INSERT INTO mig_form_registry
    (form_name, forms_app, subsystem, app_id, page_from, page_to, page_alias,
     package_name, complexity, status, owner, business_owner, notes)
VALUES
    ('SPSS2120', 'SPSS', 'SPSS', 203530, 2120, 212005, 'SPSS2120',
     'SPSS2120', 'COMPLEX', 'DESIGN', NULL, NULL,
     'تفاصيل المانفيست (VSSL_MFSTS query only + VSSL_BLS, VSSL_CNTNRS, VSSL_BL_ITEMS, BL_OWNER) - pages 2120, 212001 - 212005, 9006 - 9008; package SPSS2120 002 not compiled; phases 1 and 2');

DECLARE
    PROCEDURE m (p_type    VARCHAR2, p_name   VARCHAR2, p_comp  VARCHAR2, p_comp_name VARCHAR2,
                 p_page    NUMBER,   p_member VARCHAR2, p_status VARCHAR2, p_notes   VARCHAR2)
    IS
    BEGIN
        INSERT INTO mig_object_map
            (form_name, forms_object_type, forms_object_name, apex_comp_type,
             apex_comp_name, page_id, plsql_member, status, notes)
        VALUES ('SPSS2120', p_type, p_name, p_comp, SUBSTR(p_comp_name, 1, 200), p_page, p_member, p_status, SUBSTR(p_notes, 1, 400));
    END m;
BEGIN''' % (len(rows), summary)]
for r in rows:
    out.append('    m(%s);' % ', '.join(s(v) for v in r))
out += ['END;', '/', 'COMMIT;', '']
open(os.path.join(ROOT, 'registry', 'SPSS2120_registry.sql'), 'w', encoding='utf-8', newline='\n').write('\n'.join(out))
md = ['| # | Forms object type | Forms object | APEX component | APEX name | Page | Package member | Status | Notes |',
      '|---|---|---|---|---|---|---|---|---|']
for i, r in enumerate(rows, 1):
    md.append('| %d | %s |' % (i, ' | '.join('–' if v is None else str(v).replace('|', '\\|') for v in r)))
open(os.path.join(ROOT, 'work', 'SPSS2120', 'step03', 'trace.md'), 'w', encoding='utf-8', newline='\n').write(
    '%d objects: %s.\n\n' % (len(rows), summary) + '\n'.join(md) + '\n')
print(len(rows), 'objects', dict(cnt))
print('unmapped (review):', len(unmapped))
for u in unmapped:
    print('  ', u)
