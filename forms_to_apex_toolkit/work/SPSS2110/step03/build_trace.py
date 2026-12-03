# -*- coding: utf-8 -*-
"""
build_trace.py - SPSS2110 traceability: every Forms object of forms/SPSS/SPSS2110_fmb.xml -> APEX target or rationale.
Writes registry/SPSS2110_registry.sql and work/SPSS2110/step03/trace.md (section 14 of the page spec).
Cloned from work/SPSS1600/step03/build_trace.py; rules instead of one line per object (386 triggers): the Designer
templates (KEY-LISTVAL "may the LOV be shown", calendars, KEY-HELP, PRE-QUERY CGFK$DEFAULT_WHERE, ON-ERROR) are classified
by pattern, the business triggers by the BUSINESS table. An unclassified business trigger stops the script.
Usage (from forms_to_apex_toolkit): python3 -I work/SPSS2110/step03/build_trace.py
"""
import os, collections
import xml.etree.ElementTree as ET

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
XML = os.path.join(ROOT, 'forms', 'SPSS', 'SPSS2110_fmb.xml')
NS = '{http://xmlns.oracle.com/Forms}'
fm = ET.parse(XML).getroot().find(NS + 'FormModule')
PG, PS = 2110, 211001
FRAME = ('TITLE', 'EDI_MSG', 'LSIDE', 'TOOLBAR', 'CG$CTRL')
H, FR, PSG, RT, PC = 'VSSL_MFSTS', 'MFST_FRAMES', 'VSSL_PSNGR_STATS', 'MFST_ROUTES', 'MFST_PCS'
GRID_SAVE = {FR: 'MFST_FRAMES_SAVE_ROW', PSG: 'VSSL_PSNGR_STATS_SAVE_ROW', RT: 'MFST_ROUTES_SAVE_ROW', PC: 'MFST_PCS_SAVE_ROW'}
rows = []

def add(t, name, comp=None, comp_name=None, page=None, member=None, status='MAPPED', notes=''):
    rows.append((t, name, comp, comp_name, page, member, status, notes))
DROP = lambda notes: (None, None, None, None, 'DROPPED', notes)
TODO = lambda notes: (None, None, None, None, 'TODO', notes)

# ---------------------------------------------------------------- blocks
BLOCKS = {
    'TITLE': ('REGION', 'VSSL_MFSTS_HERO', PG, None, 'MAPPED', 'OLB title bar -> f345 hero region (FORMS_APX.HEADER_TITLE)'),
    'EDI_MSG': DROP('OLB EDI message ticker - dropped (timers, IMPR1110 decision 2026-11-19)'),
    'LSIDE': ('REGION', 'FUNCS (page 0 drawer)', 0, 'SPSS2110.ADJ_FUNS', 'MAPPED', 'side function menu -> page 0 FUNCS, f345 list Page Functions'),
    'TOOLBAR': ('REGION', 'P0_ACTIONS (page 0 toolbar, f345)', 0, None, 'MAPPED', 'OLB toolbar -> f345 page 0 toolbar'),
    'CG$CTRL': DROP('Designer control block (canvas / tab management)'),
    H: ('REGION', 'VSSL_MFSTS (Form, key ROWID, i:u)', PG, None, 'MAPPED', 'master; tab canvas CG$TAB_1 -> Tabs Container (Static ID CG_TAB_1)'),
    FR: ('REGION', 'MFST_FRAMES (editable IG)', PG, 'SPSS2110.MFST_FRAMES_SAVE_ROW', 'MAPPED', 'tab CG$M_TAB_1_PAGE_1'),
    PSG: ('REGION', 'VSSL_PSNGR_STATS (editable IG)', PG, 'SPSS2110.VSSL_PSNGR_STATS_SAVE_ROW', 'MAPPED', 'tab CG$M_TAB_1_PAGE_2, import only'),
    RT: ('REGION', 'MFST_ROUTES (editable IG)', PG, 'SPSS2110.MFST_ROUTES_SAVE_ROW', 'MAPPED', 'tab CG$M_TAB_1_PAGE_3, WHERE BL_SEQ IS NULL'),
    PC: ('REGION', 'MFST_PCS (editable IG)', PG, 'SPSS2110.MFST_PCS_SAVE_ROW', 'MAPPED', 'tab CG$M_TAB_1_PAGE_4'),
}
for b in fm.findall(NS + 'Block'):
    add('BLOCK', b.get('Name'), *BLOCKS[b.get('Name')])

# ---------------------------------------------------------------- items
ITEM_DROP = {   # items without an APEX item
    H + '.SRCE_SITE': 'read by POST-QUERY / POST-DATABASE-COMMIT for RESUB_EDI_MFST only (commented out in Forms)',
    H + '.TOT_CNTNR_QTY': 'idem', H + '.TOT_BL_QTY': 'idem',
    H + '.CHOSEN_FUN': 'hidden page item P2110_CHOSEN_FUN', H + '.SHP_VSSL_STD_NAME': 'not displayed; CHECH_SUSP_SHIPS reads SHIPS',
    H + '.SHP_SHIP_STATUS': 'not displayed; SHIP_CD_VALIDATION reads SHIPS',
    H + '.TON_LABEL': 'label text in the TANKER_GROSS_WT prompt', H + '.LABEL_G_TON': 'label text in the TANKER_NET_WT prompt',
    H + '.PORT_CD2': 'Popup LOV button', H + '.MFST_LOV_BUT': 'Popup LOV of MFST_NBR (CALL_MFSTS_LOV)',
    H + '.SHPG_AGNT_NBR2': 'Popup LOV button', H + '.SHIPS_LOV_BUT': 'Popup LOV button',
    H + '.TRNFR_SRCE_PORT_CD2': 'Popup LOV button',
    H + '.SHIPS_BUT': 'not displayed button (OPEN_SHIPS_FRM, CALL_FORM SPSS1100; CD30_OPEN_SHIPS_FRM is commented out)',
    H + '.OPEN_BLS': 'not displayed button (OPEN_MFST_DTLS_FRM) - function CD20_OPEN_DTLS_FRM',
    H + '.T2AGNT': 'not displayed button - function CD5_TRNFR2AGNT', H + '.T2CUSTM': 'not displayed button - function CD10_TRNFR2REVIEW',
    H + '.BAK2AGNT': 'not displayed button - function CD15_BACK2AGNT', H + '.ACPT_BUT': 'not displayed button - function CD50_ACPT_MFST',
    H + '.CNTNRS_LOV': 'not displayed button (CALL_CNTNRS_LOV) - function CD40_DSP_MFST_CNTNRS',
    H + '.BL_LOV': 'not displayed button (CALL_BLS_LOV) - function CD45_DSP_MFST_BLS',
    FR + '.EDI_STA_CD2': 'LOV button of a hidden item', FR + '.SHPG_AGNT_NBR2': 'Popup LOV button',
    PSG + '.CTRY_CD2': 'Popup LOV button', RT + '.CTRY_CD2': 'Popup LOV button', RT + '.FP_LOV_BUT': 'Popup LOV button',
    RT + '.PORT_TYPE_CD2': 'LOV button of a hidden item', RT + '.L_CTRY_CTRY_STATUS': 'not displayed look-up value',
    RT + '.PORT_TYPE_CD': 'always 1 (WHEN-CREATE-RECORD / PRE-INSERT): MFST_ROUTES_SAVE_ROW inserts 1',
    PC + '.PORT_CNTRCTR_CD2': 'Popup LOV button',
}
for b in fm.findall(NS + 'Block'):
    bn = b.get('Name')
    for it in b.findall(NS + 'Item'):
        n = it.get('Name')
        full = '%s.%s' % (bn, n)
        if bn in FRAME:
            add('ITEM', full, *DROP('OLB frame item -> f345 page template / page 0 toolbar / FUNCS'))
        elif full in ITEM_DROP:
            add('ITEM', full, *DROP(ITEM_DROP[full]))
        elif bn == H:
            add('ITEM', full, 'PAGE_ITEM', 'P2110_' + n, PG, None, 'MAPPED', 'spec section 4.1')
        else:
            add('ITEM', full, 'IG_COLUMN', '%s.%s' % (bn, n), PG, None, 'MAPPED', 'spec section 4.2')

# ---------------------------------------------------------------- triggers
V = lambda item, member, note='': ('VALIDATION', '%s VALIDATION + DA %s WHEN-VALIDATE-ITEM' % (item, item), PG,
                                   'SPSS2110.' + member, 'MAPPED', note)
BUSINESS = {
    ('FORM', 'PRE-FORM'): DROP('version globals, NLS date format (activity keys keep the format), help path, KEY_CONTROL role rights'),
    ('FORM', 'WHEN-NEW-FORM-INSTANCE'): ('PROCESS', 'WHEN-NEW-FORM-INSTANCE / LABELS', PG, 'SPSS2110.WHEN_NEW_FORM_INSTANCE', 'MAPPED',
                                         'settings, agent check 18-70, visibility as server-side conditions, prompts'),
    ('FORM', 'KEY-ENTQRY'): ('PAGE', 'SPSS2110_SEARCH', PS, None, 'MAPPED', 'page 0 SEARCH'),
    ('FORM', 'KEY-EXEQRY'): ('PAGE', 'SPSS2110_SEARCH', PS, None, 'MAPPED', 'search grid'),
    ('FORM', 'KEY-DELREC'): ('PROCESS', 'PRE-DELETE', PG, 'SPSS2110.PRE_DELETE', 'MAPPED', 'manifests are never deleted'),
    ('FORM', 'KEY-F5'): ('PROCESS', 'Process form + grid DML processes', PG, None, 'MAPPED', 'COMMIT -> page 0 SAVE'),
    ('FORM', 'KEY-CLRFRM'): ('BUTTON', 'CLEAR (page 0 toolbar)', 0, None, 'MAPPED', 'clear_form'),
    ('FORM', 'KEY-CLRBLK'): ('BUTTON', 'CLEAR (page 0 toolbar)', 0, None, 'MAPPED', 'clear_block'),
    ('FORM', 'KEY-EXIT'): ('BUTTON', 'BACK (page 0 toolbar)', 0, None, 'MAPPED', 'exit'),
    ('FORM', 'KEY-F9'): ('REGION', 'FUNCS (page 0)', 0, 'SPSS2110.EXEC_FUNS', 'MAPPED', 'functions menu'),
    ('FORM', 'POST-DATABASE-COMMIT'): ('PROCESS', 'POST-QUERY (after the redirect)', PG, 'SPSS2110.POST_QUERY', 'MAPPED',
                                       'EDI_STA_CD read again: the branch reloads the page'),
    ('FORM', 'ON-CLEAR-DETAILS'): ('REGION', 'grid SQL on the master items', PG, None, 'MAPPED', 'master-detail coordination'),
    ('FORM', 'ON-POPULATE-DETAILS'): ('REGION', 'grid SQL on the master items', PG, None, 'MAPPED', 'master-detail coordination'),
    ('FORM', 'WHEN-TAB-PAGE-CHANGED'): ('REGION', 'CG_M_TAB_1 (Tabs Container)', PG, None, 'MAPPED', 'tab handling'),
    (H, 'PRE-QUERY'): ('PROCESS', 'EXECUTE-QUERY', PG, 'SPSS2110.PRE_QUERY', 'MAPPED', 'CGFK$DEFAULT_WHERE QBE -> search page'),
    (H, 'POST-QUERY'): ('PROCESS', 'POST-QUERY', PG, 'SPSS2110.POST_QUERY', 'MAPPED', 'look-ups, TRANSMISSION_LOC, EDI_STA_CD'),
    (H, 'WHEN-CREATE-RECORD'): ('PROCESS', 'WHEN-CREATE-RECORD', PG, 'SPSS2110.WHEN_CREATE_RECORD', 'MAPPED', 'SET_DFLTS'),
    (H, 'WHEN-NEW-RECORD-INSTANCE'): ('PROCESS', 'WHEN-NEW-RECORD-INSTANCE / ADJ_FUNS', PG, 'SPSS2110.HEADER_IS_LOCKED', 'MAPPED',
                                      'query-only rules, CHOSEN_FUN item rules (ITEM_IS_READ_ONLY), ADJ_FUNS'),
    (H, 'WHEN-NEW-BLOCK-INSTANCE'): DROP('GO_ITEM and global resets (no globals in APEX)'),
    (H, 'PRE-INSERT'): ('PROCESS', 'PRE-INSERT', PG, 'SPSS2110.PRE_INSERT', 'MAPPED', 'MFST_PCS check moved to the stage functions (user decision)'),
    (H, 'PRE-UPDATE'): ('PROCESS', 'PRE-UPDATE', PG, 'SPSS2110.PRE_UPDATE', 'MAPPED', ''),
    (H, 'POST-UPDATE'): ('PROCESS', 'POST-UPDATE', PG, 'SPSS2110.POST_UPDATE', 'MAPPED', ''),
    (H, 'PRE-DELETE'): ('PROCESS', 'PRE-DELETE', PG, 'SPSS2110.PRE_DELETE', 'MAPPED', 'always refused'),
    (H, 'ON-ERROR'): ('MESSAGE', 'SVM_PK, VM_UK, VM_ARVL_UK', None, None, 'MAPPED', 'CGTE$CHECK_CONSTRAINT_VIO texts'),
    (H + '.PORT_CD', 'WHEN-VALIDATE-ITEM'): V('PORT_CD', 'PORT_CD_VALIDATION', 'UK warnings -> constraints VM_UK / VM_ARVL_UK'),
    (H + '.PORT_CD2', 'WHEN-BUTTON-PRESSED'): ('LOV', 'LOV_SD_PORTS (Popup LOV)', PG, None, 'MAPPED', ''),
    (H + '.MFST_NBR', 'KEY-LISTVAL'): ('LOV', 'SPSS2110_MANIFEST_NUMBERS (Popup LOV of P2110_MFST_NBR)', PG, None, 'MAPPED',
                                       'CALL_MFSTS_LOV -> Popup LOV, :GLOBAL.MFST_DT = Additional Output (review 2026-12-03)'),
    (H + '.MFST_NBR', 'WHEN-VALIDATE-ITEM'): ('PROCESS', 'PRE-INSERT (AGNT_EXPRT_DISBLE_DT)', PG, 'SPSS2110.PRE_INSERT', 'MAPPED',
                                              'EDI-only date check for agents moved to the insert'),
    (H + '.MFST_NBR', 'KEY-NEXT-ITEM'): ('DA', 'MFST_NBR KEY-NEXT-ITEM', PG, 'SPSS2110.PRE_QUERY', 'MAPPED',
                                         'chosen manifest (change of the Additional Output MFST_DT) -> Submit EXECUTE_QUERY; '
                                         'no manual entry: a typed number opens the list (COUNT = 0 / > 1 cases gone)'),
    (H + '.MFST_LOV_BUT', 'WHEN-BUTTON-PRESSED'): ('LOV', 'SPSS2110_MANIFEST_NUMBERS (Popup LOV of P2110_MFST_NBR)', PG, None, 'MAPPED', 'CALL_MFSTS_LOV'),
    (H + '.MFST_DT', 'WHEN-VALIDATE-ITEM'): V('MFST_DT', 'MFST_DT_VALIDATION', '18-90'),
    (H + '.MFST_DT', 'POST-CHANGE'): ('DA', 'MFST_DT WHEN-VALIDATE-ITEM', PG, 'SPSS2110.MFST_DT_WHEN_VALIDATE_ITEM', 'MAPPED', 'MFST_G_DT'),
    (H + '.MFST_DT', 'WHEN-NEW-ITEM-INSTANCE'): ('PROCESS', 'EXECUTE-QUERY', PG, 'SPSS2110.PRE_QUERY', 'MAPPED', 'Exec_Query_Now'),
    (H + '.MFST_G_DT', 'WHEN-VALIDATE-ITEM'): DROP('NULL;'),
    (H + '.MFST_G_DT', 'POST-CHANGE'): DROP('MFST_G_DT is display only in APEX (computed from MFST_DT)'),
    (H + '.SHPG_AGNT_NBR', 'KEY-LISTVAL'): ('LOV', 'LOV_SHPG_AGNTS (Popup LOV)', PG, None, 'MAPPED', 'CALL_AGNTS_LOV'),
    (H + '.SHPG_AGNT_NBR', 'WHEN-VALIDATE-ITEM'): V('SHPG_AGNT_NBR', 'SHPG_AGNT_NBR_VALIDATION'),
    (H + '.SHPG_AGNT_NBR', 'KEY-NEXT-ITEM'): V('SHPG_AGNT_NBR', 'SHPG_AGNT_NBR_VALIDATION', 'CHK_AGNT_IS_ACTV'),
    (H + '.SHPG_AGNT_NBR2', 'WHEN-BUTTON-PRESSED'): ('LOV', 'LOV_SHPG_AGNTS (Popup LOV)', PG, None, 'MAPPED', ''),
    (H + '.SHIP_CD', 'KEY-LISTVAL'): ('LOV', 'LOV_SHIPS (Popup LOV)', PG, None, 'MAPPED', 'CALL_SHIPS_LOV'),
    (H + '.SHIP_CD', 'WHEN-VALIDATE-ITEM'): V('SHIP_CD', 'SHIP_CD_VALIDATION', 'DSP_SHIP_DATA -> SHIP_CD_WHEN_VALIDATE_ITEM'),
    (H + '.SHIP_CD', 'KEY-NEXT-ITEM'): DROP('navigation'),
    (H + '.SHIPS_LOV_BUT', 'WHEN-BUTTON-PRESSED'): ('LOV', 'LOV_SHIPS (Popup LOV)', PG, None, 'MAPPED', ''),
    (H + '.AGNT_MFST_NBR', 'WHEN-NEW-ITEM-INSTANCE'): DROP('copies MFST_NBR / MFST_DT of a new record, which are still empty'),
    (H + '.AGNT_MFST_DT', 'WHEN-VALIDATE-ITEM'): DROP('NULL;'),
    (H + '.TANKER_GROSS_WT', 'WHEN-VALIDATE-ITEM'): V('TANKER_GROSS_WT', 'TANKER_GROSS_WT_VALIDATION', '18-135'),
    (H + '.TANKER_NET_WT', 'KEY-NEXT-ITEM'): DROP('navigation'),
    (H + '.TANKER_NET_WT', 'WHEN-VALIDATE-ITEM'): V('TANKER_NET_WT', 'TANKER_NET_WT_VALIDATION', '18-140 / 18-145'),
    (H + '.TRNFR_SRCE_PORT_CD', 'KEY-LISTVAL'): ('LOV', 'LOV_SD_PORTS (Popup LOV)', PG, None, 'MAPPED', 'LOV form PORTS_LOV'),
    (H + '.TRNFR_SRCE_PORT_CD', 'WHEN-VALIDATE-ITEM'): V('TRNFR_SRCE_PORT_CD', 'TRNFR_SRCE_PORT_CD_VALIDATION', '18-110'),
    (H + '.TRNFR_SRCE_PORT_CD2', 'WHEN-BUTTON-PRESSED'): ('LOV', 'LOV_SD_PORTS (Popup LOV)', PG, None, 'MAPPED', ''),
    (H + '.SHIPS_BUT', 'WHEN-BUTTON-PRESSED'): DROP('OPEN_SHIPS_FRM of a button that is not displayed (no canvas); '
                                                    'the ships form SPSS1100 is page 1100 of the menu'),
    (H + '.OPEN_BLS', 'WHEN-BUTTON-PRESSED'): ('DA', 'CD20_OPEN_DTLS_FRM EXECUTE-FUNCTION', PG, 'SPSS2110.CALL_FUNCTION', 'MAPPED',
                                               'not displayed button = function CD20 (OPEN_MFST_DTLS_FRM)'),
    (H + '.T2AGNT', 'WHEN-BUTTON-PRESSED'): ('DA', 'CD5_TRNFR2AGNT EXECUTE-FUNCTION', PG, 'SPSS2110.EXEC_FUNS', 'MAPPED', 'not displayed button'),
    (H + '.T2CUSTM', 'WHEN-BUTTON-PRESSED'): ('DA', 'CD10_TRNFR2REVIEW EXECUTE-FUNCTION', PG, 'SPSS2110.EXEC_FUNS', 'MAPPED', 'idem'),
    (H + '.BAK2AGNT', 'WHEN-BUTTON-PRESSED'): ('DA', 'CD15_BACK2AGNT EXECUTE-FUNCTION', PG, 'SPSS2110.EXEC_FUNS', 'MAPPED', 'idem'),
    (H + '.ACPT_BUT', 'WHEN-BUTTON-PRESSED'): ('DA', 'CD50_ACPT_MFST EXECUTE-FUNCTION', PG, 'SPSS2110.EXEC_FUNS', 'MAPPED', 'idem'),
    (H + '.ARRVL_DT', 'WHEN-VALIDATE-ITEM'): V('ARRVL_DT', 'ARRVL_DT_VALIDATION', '18-115 / 18-130, MFST_DT_CHK_DAYS'),
    (H + '.UNLD_DT', 'WHEN-VALIDATE-ITEM'): V('UNLD_DT', 'UNLD_DT_VALIDATION', '18-120'),
    (H + '.DPTR_DT', 'WHEN-VALIDATE-ITEM'): V('DPTR_DT', 'DPTR_DT_VALIDATION', '18-125 / 18-130 / 18-336'),
    (H + '.UNLD_TIME', 'WHEN-VALIDATE-ITEM'): DROP('NULL;'),
    (H + '.CNTNRS_LOV', 'WHEN-BUTTON-PRESSED'): ('DA', 'CD40_DSP_MFST_CNTNRS EXECUTE-FUNCTION', PG, 'SPSS2110.CALL_FUNCTION', 'MAPPED',
                                                 'not displayed button = function CD40 (dialog 9002)'),
    (H + '.BL_LOV', 'WHEN-BUTTON-PRESSED'): ('DA', 'CD45_DSP_MFST_BLS EXECUTE-FUNCTION', PG, 'SPSS2110.CALL_FUNCTION', 'MAPPED',
                                             'not displayed button = function CD45 (dialog 9003)'),
    (H + '.MFST_RMRKS', 'KEY-NEXT-ITEM'): DROP('navigation'),
    (FR, 'POST-QUERY'): ('REGION', 'MFST_FRAMES grid SQL', PG, None, 'MAPPED', 'agent name, registered BL / container counts'),
    (FR, 'KEY-DELREC'): ('PROCESS', 'MFST_FRAMES - Save Interactive Grid Data', PG, 'SPSS2110.MFST_FRAMES_SAVE_ROW', 'MAPPED', ''),
    (FR, 'POST-RECORD'): ('VALIDATION', 'MFST_FRAMES RECORD VALIDATION', PG, 'SPSS2110.MFST_FRAMES_RECORD_VALIDATION', 'MAPPED', ''),
    (FR, 'WHEN-VALIDATE-RECORD'): ('VALIDATION', 'MFST_FRAMES RECORD VALIDATION', PG, 'SPSS2110.MFST_FRAMES_RECORD_VALIDATION', 'MAPPED', ''),
    (FR, 'WHEN-NEW-BLOCK-INSTANCE'): ('DA', 'MFST_FRAMES SELECTION CHANGE', PG, None, 'MAPPED',
                                      ':GLOBAL.CURR_BLOCK -> the selected contents row (P2110_FRAME_AGNT_NBR)'),
    (FR, 'WHEN-NEW-RECORD-INSTANCE'): ('VALIDATION', 'MFST_FRAMES LOCKED + column read-only', PG,
                                       'SPSS2110.FRAMES_COUNT_IS_READ_ONLY', 'MAPPED', 'DETAIL_IS_LOCKED / FRAMES_COUNT_IS_READ_ONLY'),
    (PSG, 'POST-QUERY'): ('REGION', 'VSSL_PSNGR_STATS grid SQL', PG, None, 'MAPPED', 'country name'),
    (PSG, 'WHEN-NEW-RECORD-INSTANCE'): ('VALIDATION', 'VSSL_PSNGR_STATS LOCKED', PG, 'SPSS2110.DETAIL_IS_LOCKED', 'MAPPED', ''),
    (RT, 'POST-QUERY'): ('REGION', 'MFST_ROUTES grid SQL', PG, None, 'MAPPED', 'port and country names'),
    (RT, 'KEY-DUPREC'): DROP('duplicate record keeps ROUTE_ISN (no duplicate-row action in the grid)'),
    (RT, 'KEY-DELREC'): ('PROCESS', 'MFST_ROUTES - Save Interactive Grid Data', PG, 'SPSS2110.MFST_ROUTES_SAVE_ROW', 'MAPPED', ''),
    (RT, 'WHEN-CREATE-RECORD'): ('PROCESS', 'MFST_ROUTES - Save Interactive Grid Data', PG, 'SPSS2110.MFST_ROUTES_SAVE_ROW', 'MAPPED',
                                 'PORT_TYPE_CD := 1'),
    (RT, 'WHEN-NEW-RECORD-INSTANCE'): ('VALIDATION', 'MFST_ROUTES LOCKED', PG, 'SPSS2110.DETAIL_IS_LOCKED', 'MAPPED', ''),
    (PC, 'POST-QUERY'): ('REGION', 'MFST_PCS grid SQL', PG, None, 'MAPPED', 'contractor name'),
    (PC, 'WHEN-NEW-RECORD-INSTANCE'): ('VALIDATION', 'MFST_PCS LOCKED', PG, 'SPSS2110.DETAIL_IS_LOCKED', 'MAPPED', ''),
    (FR + '.SHPG_AGNT_NBR', 'KEY-LISTVAL'): ('LOV', 'LOV_SHPG_AGNTS (Popup LOV column)', PG, None, 'MAPPED', 'CALL_AGNTS_LOV; name = Additional Output'),
    (FR + '.SHPG_AGNT_NBR', 'WHEN-VALIDATE-ITEM'): ('VALIDATION', 'MFST_FRAMES SHPG_AGNT_NBR VALIDATION + DA', PG,
                                                    'SPSS2110.FRAMES_AGNT_NBR_VALIDATION', 'MAPPED', 'CGUV$CHK_MF_PK'),
    (FR + '.SHPG_AGNT_NBR', 'KEY-NEXT-ITEM'): ('VALIDATION', 'MFST_FRAMES SHPG_AGNT_NBR VALIDATION', PG,
                                               'SPSS2110.FRAMES_AGNT_NBR_VALIDATION', 'MAPPED', 'CHK_AGNT_IS_ACTV'),
    (FR + '.SHPG_AGNT_NBR2', 'WHEN-BUTTON-PRESSED'): ('LOV', 'LOV_SHPG_AGNTS', PG, None, 'MAPPED', ''),
    (FR + '.EDI_STA_CD2', 'WHEN-BUTTON-PRESSED'): DROP('LOV button of a hidden item'),
    (FR + '.AGNT_TOT_BLS', 'WHEN-VALIDATE-ITEM'): DROP('NULL;'), (FR + '.EXCESS_BLS', 'WHEN-VALIDATE-ITEM'): DROP('NULL;'),
    (FR + '.SHORTAGE_BLS', 'WHEN-VALIDATE-ITEM'): DROP('NULL;'),
    (FR + '.AGNT_TOT_CNTNRS', 'WHEN-VALIDATE-ITEM'): ('VALIDATION', 'MFST_FRAMES RECORD VALIDATION', PG,
                                                      'SPSS2110.MFST_FRAMES_RECORD_VALIDATION', 'MAPPED', 'CHK_FRAME_CNTNRS 18-35'),
    (FR + '.AGNT_TOT_LDPRMTS', 'WHEN-VALIDATE-ITEM'): ('VALIDATION', 'MFST_FRAMES RECORD VALIDATION', PG,
                                                       'SPSS2110.MFST_FRAMES_RECORD_VALIDATION', 'MAPPED', 'warning only in Forms'),
    (PSG + '.CTRY_CD', 'WHEN-VALIDATE-ITEM'): ('VALIDATION', 'VSSL_PSNGR_STATS CTRY_CD VALIDATION + DA', PG,
                                               'SPSS2110.PSNGR_CTRY_CD_VALIDATION', 'MAPPED', '1-80'),
    (PSG + '.CTRY_CD', 'KEY-LISTVAL'): ('LOV', 'LOV_COUNTRIES (Popup LOV column)', PG, None, 'MAPPED', 'LOV form LOV_CTR; name = Additional Output'),
    (PSG + '.CTRY_CD2', 'WHEN-BUTTON-PRESSED'): ('LOV', 'LOV_COUNTRIES', PG, None, 'MAPPED', ''),
    (RT + '.CTRY_CD', 'KEY-LISTVAL'): ('LOV', 'LOV_COUNTRIES (Popup LOV column)', PG, None, 'MAPPED', 'CALL_CTRY_LOV; name = Additional Output'),
    (RT + '.CTRY_CD', 'WHEN-VALIDATE-ITEM'): ('VALIDATION', 'MFST_ROUTES CTRY_CD VALIDATION + DA', PG,
                                              'SPSS2110.ROUTES_CTRY_CD_VALIDATION', 'MAPPED', ''),
    (RT + '.CTRY_CD2', 'WHEN-BUTTON-PRESSED'): ('LOV', 'LOV_COUNTRIES', PG, None, 'MAPPED', ''),
    (RT + '.FRGN_PORT_CD', 'KEY-LISTVAL'): ('LOV', 'LOV_SEA_FRGN_PORTS (cascading Popup LOV column)', PG, None, 'MAPPED',
                                            'CALL_FRGN_PORTS_LOV; port name = Additional Output'),
    (RT + '.FRGN_PORT_CD', 'WHEN-VALIDATE-ITEM'): ('VALIDATION', 'MFST_ROUTES FRGN_PORT_CD VALIDATION + DA', PG,
                                                   'SPSS2110.ROUTES_FRGN_PORT_VALIDATION', 'MAPPED', ''),
    (RT + '.FP_LOV_BUT', 'WHEN-BUTTON-PRESSED'): ('LOV', 'LOV_SEA_FRGN_PORTS', PG, None, 'MAPPED', ''),
    (RT + '.PORT_TYPE_CD', 'WHEN-VALIDATE-ITEM'): DROP('hidden item, always 1'),
    (RT + '.PORT_TYPE_CD2', 'WHEN-BUTTON-PRESSED'): DROP('LOV button of a hidden item'),
    (PC + '.PORT_CNTRCTR_CD', 'KEY-LISTVAL'): ('LOV', 'LOV_PORT_CONTRACTORS (Popup LOV column)', PG, None, 'MAPPED',
                                               'LOV form LOV_PORT_CONTRACTORS; name = Additional Output'),
    (PC + '.PORT_CNTRCTR_CD', 'WHEN-VALIDATE-ITEM'): ('VALIDATION', 'MFST_PCS PORT_CNTRCTR_CD VALIDATION + DA', PG,
                                                      'SPSS2110.PORT_CNTRCTR_CD_VALIDATION', 'MAPPED', '1-120, CGUV$CHK_MPC_PK'),
    (PC + '.PORT_CNTRCTR_CD2', 'WHEN-BUTTON-PRESSED'): ('LOV', 'LOV_PORT_CONTRACTORS', PG, None, 'MAPPED', ''),
}
for b in (FR, PSG, RT):   # PRE-INSERT / PRE-UPDATE / PRE-DELETE / POST-* of the detail blocks -> the row save member
    for tn in ('PRE-INSERT', 'PRE-UPDATE', 'PRE-DELETE', 'POST-INSERT', 'POST-UPDATE', 'POST-DELETE'):
        BUSINESS.setdefault((b, tn), ('PROCESS', '%s - Save Interactive Grid Data' % b, PG, 'SPSS2110.' + GRID_SAVE[b], 'MAPPED', ''))
DESIGNER = {'PRE-QUERY': 'CGFK$DEFAULT_WHERE query by look-up value -> IG search / search page',
            'ON-ERROR': 'CGTE$CHECK_CONSTRAINT_VIO -> Text Messages (spec 11) / FORMS_APX error handler',
            'KEY-HELP': 'Designer help file (empty CG$HP_HFILE)'}
CALENDAR = ('intrface.Disp_Calendar', 'intrface.Disp_date_con')
for owner_el, owner in [(fm, 'FORM')] + [(b, b.get('Name')) for b in fm.findall(NS + 'Block')]:
    for t in owner_el.findall(NS + 'Trigger'):
        tn = t.get('Name')
        key = (owner, tn)
        if key in BUSINESS:
            add('TRIGGER', '%s.%s' % key, *BUSINESS[key])
        elif owner in FRAME:
            add('TRIGGER', '%s.%s' % key, *DROP('OLB frame block trigger (toolbar keys)'))
        elif tn in DESIGNER:
            add('TRIGGER', '%s.%s' % key, *DROP(DESIGNER[tn]))
        elif owner == 'FORM':
            add('TRIGGER', '%s.%s' % key, *DROP('OLB / NIB frame key or timer trigger (page 0 toolbar, browser navigation)'))
        else:
            raise SystemExit('unclassified block trigger %s %s' % key)
    if owner_el is fm:
        continue
    for it in owner_el.findall(NS + 'Item'):
        for t in it.findall(NS + 'Trigger'):
            full = '%s.%s' % (owner, it.get('Name'))
            tn = t.get('Name')
            text = t.get('TriggerText') or ''
            if (full, tn) in BUSINESS:
                add('TRIGGER', '%s.%s' % (full, tn), *BUSINESS[(full, tn)])
            elif owner in FRAME:
                add('TRIGGER', '%s.%s' % (full, tn), *DROP('OLB frame item trigger (mouse / toolbar / function buttons)'))
            elif tn in ('KEY-LISTVAL', 'KEY-F4') and any(c in text for c in CALENDAR):
                add('TRIGGER', '%s.%s' % (full, tn), 'PAGE_ITEM', 'P2110_%s (Hijri picker / date picker)' % it.get('Name'), PG, None,
                    'MAPPED', 'calendar of the date item')
            elif tn == 'KEY-LISTVAL' and 'CGAP$OLES_SEQUENCE_BEFORE' in text:
                add('TRIGGER', '%s.%s' % (full, tn), *DROP('Designer "may the LOV be shown" check (Read Only / LOV of the item)'))
            else:
                raise SystemExit('unclassified trigger %s %s' % (full, tn))

# ---------------------------------------------------------------- program units
PH2 = 'phase 2 (user decision 2026-11-29)'
PUS = {
    'EXEC_FUNS': ('PROCESS', 'EXECUTE-FUNCTION', PG, 'SPSS2110.EXEC_FUNS', 'MAPPED',
                  'data functions; lists / module calls / reports -> SPSS2110.CALL_FUNCTION (version 002); RESUB_EDI_MFST '
                  'and MOVE_TO_BTV commented out in Forms; MOD_CALL_BACK = page reload'),
    'ADJ_FUNS': ('PROCESS', 'ADJ_FUNS', PG, 'SPSS2110.ADJ_FUNS', 'MAPPED', 'all codes (version 002); agent tests at manifest level'),
    'SET_DFLTS': ('PROCESS', 'WHEN-CREATE-RECORD', PG, 'SPSS2110.WHEN_CREATE_RECORD', 'MAPPED', ''),
    'UPDATE_BLS': ('PROCESS', 'PRE-UPDATE', PG, 'SPSS2110.PRE_UPDATE', 'MAPPED', 'private update_bls'),
    'UPDATE_MNFST_SADAD_BILLS': ('PROCESS', 'PRE-UPDATE', PG, 'SPSS2110.PRE_UPDATE', 'MAPPED', 'private update_sadad_bills'),
    'UPDT_UNLD_DT': ('PROCESS', 'EXECUTE-FUNCTION', PG, 'SPSS2110.EXEC_FUNS', 'MAPPED', 'CD25: P2110_CHANGE_ACTIVITY UNLD'),
    'UPDT_DPTR_DT': ('PROCESS', 'EXECUTE-FUNCTION', PG, 'SPSS2110.EXEC_FUNS', 'MAPPED', 'P2110_CHANGE_ACTIVITY DPTR'),
    'CHNG_MFST_STG': ('PROCESS', 'EXECUTE-FUNCTION', PG, 'SPSS2110.EXEC_FUNS', 'MAPPED', 'private change_stage'),
    'CHK_FRAME_EXIST': ('PROCESS', 'EXECUTE-FUNCTION', PG, 'SPSS2110.EXEC_FUNS', 'MAPPED', 'private manifest_rows'),
    'CHK_LOAD_PERMITS': ('PROCESS', 'EXECUTE-FUNCTION', PG, 'SPSS2110.EXEC_FUNS', 'MAPPED', 'local check_load_permits'),
    'CHECH_SUSP_SHIPS': ('PROCESS', 'EXECUTE-FUNCTION', PG, 'SPSS2110.EXEC_FUNS', 'MAPPED', 'local check_suspended_ship'),
    'DEL_UNUSED_OWNRS': ('PROCESS', 'EXECUTE-FUNCTION', PG, 'SPSS2110.EXEC_FUNS', 'MAPPED', 'CD50'),
    'CHK_USER_ALWD_OPRTNS': ('PROCESS', 'WHEN-NEW-RECORD-INSTANCE', PG, 'SPSS2110.HEADER_IS_LOCKED', 'MAPPED', '+ ITEM_IS_READ_ONLY'),
    'CHANGE_BLOCK_ITEMS_PROPS': ('PAGE_ITEM', 'read-only conditions', PG, 'SPSS2110.ITEM_IS_READ_ONLY', 'MAPPED', 'CHOSEN_FUN'),
    'RESET_ITEMS': ('PROCESS', 'POST-UPDATE (CHOSEN_FUN := NULL)', PG, None, 'MAPPED', 'no item properties to reset'),
    'RESET_BLOCKS': ('PROCESS', 'POST-UPDATE (CHOSEN_FUN := NULL)', PG, None, 'MAPPED', 'idem'),
    'DSP_SHIP_DATA': ('DA', 'SHIP_CD WHEN-VALIDATE-ITEM', PG, 'SPSS2110.SHIP_CD_WHEN_VALIDATE_ITEM', 'MAPPED', '+ SHIP_CD_VALIDATION'),
    'DSP_RGSTRD_BLS_CNTS': ('REGION', 'MFST_FRAMES grid SQL', PG, 'SPSS2110.FRAMES_AGNT_NBR_VALIDATE_ITEM', 'MAPPED', ''),
    'CHK_FRAME_BLS': ('VALIDATION', 'MFST_FRAMES RECORD VALIDATION', PG, 'SPSS2110.MFST_FRAMES_RECORD_VALIDATION', 'MAPPED', ''),
    'CHK_FRAME_CNTNRS': ('VALIDATION', 'MFST_FRAMES RECORD VALIDATION', PG, 'SPSS2110.MFST_FRAMES_RECORD_VALIDATION', 'MAPPED', ''),
    'CALL_SHIPS_LOV': ('LOV', 'LOV_SHIPS', PG, None, 'MAPPED', 'P2110_SHIP_TYPE'),
    'CALL_AGNTS_LOV': ('LOV', 'LOV_SHPG_AGNTS', PG, None, 'MAPPED', ''),
    'CALL_CTRY_LOV': ('LOV', 'LOV_COUNTRIES', PG, None, 'MAPPED', ''),
    'CALL_FRGN_PORTS_LOV': ('LOV', 'LOV_SEA_FRGN_PORTS', PG, None, 'MAPPED', ''),
    'CALL_MFSTS_LOV': ('LOV', 'SPSS2110_MANIFEST_NUMBERS (Popup LOV of P2110_MFST_NBR)', PG, None, 'MAPPED', 'LOV form LOV_VSSL_MFSTS -> Popup LOV (LOV_APX.LOV_MANIFEST_NUMBERS)'),
    'CALL_MFST_ERRS_LOV': ('PAGE', 'LOV_SEA_MFST_LOG (9004, dialog)', 9004, 'SPSS2110.CALL_FUNCTION', 'MAPPED', 'DSP_MFST_ERRS'),
    'CALL_LOAD_PERMITS_LOV': ('PAGE', 'LOV_SEA_LOAD_PERMITS (9005, dialog)', 9005, 'SPSS2110.CALL_FUNCTION', 'MAPPED', 'DISP_LPS'),
    'CALL_CNTNRS_LOV': ('PAGE', 'LOV_VSSL_CNTNRS (9002, dialog)', 9002, 'SPSS2110.CALL_FUNCTION', 'MAPPED', 'CD40'),
    'CALL_BLS_LOV': ('PAGE', 'LOV_VSSL_BLS (9003, dialog)', 9003, 'SPSS2110.CALL_FUNCTION', 'MAPPED', 'CD45'),
    'OPEN_SHIPS_FRM': DROP('only SHIPS_BUT (not displayed) and CD30_OPEN_SHIPS_FRM (commented out) call it'),
    'OPEN_MFST_DTLS_FRM': ('DA', 'CD20_OPEN_DTLS_FRM EXECUTE-FUNCTION', PG, 'SPSS2110.CALL_FUNCTION', 'MAPPED',
                           'page named like FUN_MODULE (SPSS2120 when converted)'),
    'OPEN_STATUS_FRM': ('DA', 'DSP_MFST_STAT / DSP_BLS_DTLS EXECUTE-FUNCTION', PG, 'SPSS2110.CALL_FUNCTION', 'MAPPED', 'module page'),
    'OPEN_PERMITS_FRM': ('DA', 'CD35_OPEN_PRMTS_FRM EXECUTE-FUNCTION', PG, 'SPSS2110.CALL_FUNCTION', 'MAPPED', 'module page'),
    'PRINT_REPORT': DROP('not called in the form (TMPLT EXECUTE_FUNCTION prints; PRINT_* -> SPSS2110.CALL_FUNCTION + ARD)'),
    'SEA_SHPMT_SCREEN': ('PACKAGE', 'SPSS2110 private add_sea_bill_penalty_agnt', PG, 'SPSS2110.EXEC_FUNS', 'MAPPED',
                         'ADD_SEA_BILL_PENALTY = loop in APPROVE_EXCESS_BLS; COMMIT removed'),
    'DISP_PENALTY_MSG_DTLS': ('PACKAGE', 'SPSS2110 private penalty_message', PG, 'SPSS2110.EXEC_FUNS', 'MAPPED', 'page message'),
    'APPROVE_EXCESS_BLS': ('PROCESS', 'EXECUTE-FUNCTION', PG, 'SPSS2110.EXEC_FUNS', 'MAPPED', 'local approve_excess_bls(NULL)'),
    'APPROVE_EXCESS_BLS_AGNT': ('PROCESS', 'EXECUTE-FUNCTION', PG, 'SPSS2110.EXEC_FUNS', 'MAPPED', 'approve_excess_bls(agent)'),
    'ACCPT_EXCESS_BLS_AGNT': ('PROCESS', 'EXECUTE-FUNCTION', PG, 'SPSS2110.EXEC_FUNS', 'MAPPED', 'ACCPT_EXCESS_BLS'),
}
for pu in fm.findall(NS + 'ProgramUnit'):
    n = pu.get('Name')
    if n in PUS:
        add('PROGRAM_UNIT', n, *PUS[n])
    elif n.startswith(('CGFK$QRY', 'CGFK$CHK', 'CGSF$CLRLU', 'CGUV$', 'CGUI$')):
        add('PROGRAM_UNIT', n, 'PACKAGE', 'SPSS2110 look-up / key check members and grid SQL', PG, None, 'MAPPED',
            'Designer look-up / unique key / sequence unit (folded into the members that use it)')
    else:
        add('PROGRAM_UNIT', n, *DROP('Designer / OLB frame unit (canvases, tabs, query mode, EDI messages, timers, '
                                     'TMPLT EXECUTE_FUNCTION, KEY_CONTROL role rights)'))

# ---------------------------------------------------------------- LOVs, record groups, alerts, parameters, canvases, windows, libraries
for l in fm.findall(NS + 'LOV'):
    add('LOV', l.get('Name'), *DROP('Designer LOV; the triggers call LOV forms instead (shared LOVs, spec 6)'))
for rg in fm.findall(NS + 'RecordGroup'):
    add('RECORD_GROUP', rg.get('Name'), *DROP('record group of a Designer LOV / dynamic list (REFERENCE_CODES LOVs)'))
for lf, lov in [('LOV_SHPG_AGNTS', 'LOV_SHPG_AGNTS'), ('LOV_SHIPS', 'LOV_SHIPS'), ('PORTS_LOV', 'LOV_SD_PORTS'),
                ('LOV_CTR', 'LOV_COUNTRIES'), ('LOV_COUNTRIES', 'LOV_COUNTRIES'), ('LOV_SEA_FRGN_PORTS', 'LOV_SEA_FRGN_PORTS'),
                ('LOV_PORT_CONTRACTORS', 'LOV_PORT_CONTRACTORS'), ('LOV_VSSL_MFSTS', 'SPSS2110_MANIFEST_NUMBERS')]:
    add('LOV_FORM', lf, 'LOV', lov, PG, None, 'MAPPED', 'called LOV form -> shared LOV (LOV_APX 008)')
for lf, pg in (('LOV_VSSL_CNTNRS', 9002), ('LOV_VSSL_BLS', 9003), ('LOV_SEA_MFST_LOG', 9004), ('LOV_SEA_LOAD_PERMITS', 9005)):
    add('LOV_FORM', lf, 'PAGE', '%s (%d, read-only dialog)' % (lf, pg), pg, 'SPSS2110.CALL_FUNCTION', 'MAPPED',
        'display list opened by a function (version 002)')
for rep_, fn in (('SPSS8115', 'PRINT_UNLOAD_PERMIT'), ('SPSS8116', 'PRINT_TRAVEL_PERMIT'), ('SPSS8680', 'PRINT_MNFST_DTLS')):
    add('REPORT', rep_ + '.rdf', 'PACKAGE', rep_ + '_ARD.ARD_' + rep_, None, 'SPSS2110.CALL_FUNCTION', 'MAPPED',
        fn + ' (report module of the function; pair taken from the report contents - confirm at UAT)')
add('CALLED_FORM', 'SUPPORT_ENTRY', 'PAGE', 'SUPPORT_ENTRY (9001, dialog)', 9001, 'SUPPORT_ENTRY.OPEN_DIALOG', 'MAPPED',
    'SUP_CHNG_UNLD_DT / SUP_CHNG_DPTR_DT / SUP_RETURN_TO_MNFST; G_ items created by this export')
for a in fm.findall(NS + 'Alert'):
    n = a.get('Name')
    if n in ('CFG_ERROR', 'CFG_INFORMATION'):
        add('ALERT', n, 'APP_ITEM', 'page messages (validation texts / FORMS_APX)', None, None, 'MAPPED', 'STR.DispAlert / DispArbMsg')
    elif n in ('USR_CONFIRM', 'CFG_CONFIRM'):
        add('ALERT', n, 'DA', 'NATIVE_CONFIRM / apex.message.confirm of the functions', PG, None, 'MAPPED',
            '18-372; ACCPT_EXCESS_BLS / APPROVE_EXCESS_BLS (agent in the text), ACCPT_TRNSFR_BLS')
    else:
        add('ALERT', n, *DROP('OLB alert not used by the form code'))
PARAMS = {'P_MODULE_ID': ('PAGE_ITEM', 'P2110_MODULE_ID', PG), 'P_CURR_PORT_CD': ('APP_ITEM', 'P_CURR_PORT_CD', None),
          'P_USER_ID': ('APP_ITEM', 'SSO_APP_USER', None), 'P_WS_ID': ('APP_ITEM', 'P_GLOBAL_V_WS_ID', None),
          'P_USER_TYPE': ('APP_ITEM', 'V_USR_TYPE', None), 'P_CLASS_CD': ('APP_ITEM', 'P_CLASS_CD', None),
          'P_PORT_TYPE': ('APP_ITEM', 'P_PORT_TYPE', None), 'P_MFST_TYPE': ('APP_ITEM', 'P_MFST_TYPE (new)', None),
          'P_TRNFRD_MFST': ('APP_ITEM', 'P_TRNFRD_MFST (new)', None), 'P_SHPG_AGNT_NBR': ('APP_ITEM', 'P_SHPG_AGNT_NBR (new)', None),
          'P_JOB_ID': ('APP_ITEM', 'P_JOB_ID (new)', None), 'MFST_DT_CHK_DAYS': ('PAGE_ITEM', 'P2110_MFST_DT_CHK_DAYS', PG),
          'RESET_BLOCKS': ('PAGE_ITEM', 'P2110_CHOSEN_FUN', PG), 'RESET_ITEMS': ('PAGE_ITEM', 'P2110_CHOSEN_FUN', PG),
          'P_MFST_NBR': ('PAGE_ITEM', 'P0_PAGE_PK (callers pass the key)', 0), 'P_MFST_PORT_CD': ('PAGE_ITEM', 'P0_PAGE_PK', 0),
          'P_MFST_DT': ('PAGE_ITEM', 'P0_PAGE_PK', 0)}
for p in fm.findall(NS + 'ModuleParameter'):
    n = p.get('Name')
    if n in PARAMS:
        c, cn, pg = PARAMS[n]
        add('PARAMETER', n, c, cn, pg, None, 'MAPPED', 'spec 13')
    else:
        add('PARAMETER', n, *DROP('used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers)'))
CANVAS = {'CG$PAGE_1': ('REGION', 'VSSL_MFSTS', PG), 'CG$TAB_1': ('REGION', 'CG_TAB_1 (Tabs Container)', PG),
          'CG$M_TAB_1': ('REGION', 'CG_M_TAB_1 (Tabs Container)', PG)}
for c in fm.findall(NS + 'Canvas'):
    n = c.get('Name')
    add('CANVAS', n, *((CANVAS[n] + (None, 'MAPPED', 'tab pages -> sub-regions')) if n in CANVAS else DROP('OLB frame canvas')))
for w in fm.findall(NS + 'Window'):
    add('WINDOW', w.get('Name'), 'PAGE', 'SPSS2110', PG, None, 'MAPPED', 'one page')
for l in fm.findall(NS + 'AttachedLibrary'):
    n = l.get('Name')
    if n == 'CIC_LIB':
        add('LIBRARY', n, 'PACKAGE', 'FORMS_APX / ACTIVITY_DB / HIJDATE_DB', None, None, 'MAPPED', 'STR, ACTIVITY, HIJDATE, INTRFACE')
    elif n == 'CIC_AMSG':
        add('LIBRARY', n, 'MESSAGE', 'FORMS_APX.ARABIC_MESSAGE / constants / Text Messages', None, None, 'MAPPED', 'texts')
    else:
        add('LIBRARY', n, *DROP('frame / client library (windows, timers, help, DLLs, TMPLT)'))
for gl, target in [('ADD_UNLD_CHNG_ACTVTY', 'P2110_CHANGE_ACTIVITY'), ('ADD_DPTR_CHNG_ACTVTY', 'P2110_CHANGE_ACTIVITY'),
                   ('ORG_UNLD_DT', 'PRE_UPDATE (database value)'), ('ORG_DPTR_DT', 'PRE_UPDATE (database value)'),
                   ('VAR_EDI_START_DATE', 'P2110_EDI_START_DATE'), ('PORT_CD', 'G_PORT_CD'), ('SUPP_TITLE_CD', 'G_SUPP_TITLE_CD'),
                   ('LETTER_NBR', 'G_LETTER_NBR'), ('LETTER_DT', 'G_LETTER_DT'), ('MFST_NBR', 'P0_PAGE_PK'),
                   ('MFST_DT', 'P0_PAGE_PK'), ('EXEC_QRY_NOW', 'request EXECUTE_QUERY'), ('FETCH_COUNTER', 'P2110_MFST_NBR Popup LOV (one row chosen)'),
                   ('SHIP_TYPE_CD', 'SHIP_CD_VALIDATION (reads SHIPS)'), ('ROWID', 'P0_PAGE_PK')]:
    add('GLOBAL', gl, 'PAGE_ITEM', target, PG, None, 'MAPPED', '')
add('EXTERNAL', 'SEA_SHPMT / GNRL / SADAD4PORT / REVENUE signatures', 'PACKAGE', 'SPSS2110 calls', None, None, 'TODO',
    'inventory 15 #4 (DBA); version 002 adds SEA_SHPMT.CHK_CNTNR_CONTENTS / ACCEPT_SPECIAL_BL, REVENUE.GET_FISCAL_YEAR_START')
add('EXTERNAL', 'SC_SYSTEM_OBJECTS function -> module / report (FUN_MODULE)', 'PACKAGE', 'SPSS2110.CALL_FUNCTION', None, None,
    'TODO', 'module pages SPSS2120 / status / permits forms not converted yet (message at run time); report pairs at UAT')
add('EXTERNAL', 'CIC_AMSG 18-372 text', 'PAGE_ITEM', 'P2110_CONFIRM_372 (FORMS_APX.ARABIC_MESSAGE at run time)', PG, None, 'MAPPED', '')
add('EXTERNAL', 'login sets P_SHPG_AGNT_NBR / P_JOB_ID', 'APP_ITEM', 'f345 login', None, None, 'TODO', 'inventory 15 #1')
add('EXTERNAL', 'menu links set P_MFST_TYPE / P_TRNFRD_MFST', 'APP_ITEM', 'navigation menu of 203530', None, None, 'TODO',
    'one entry per manifest type, inventory 15 #1')

# ---------------------------------------------------------------- write
cnt = collections.Counter(r[6] for r in rows)
def s(v):
    return 'NULL' if v is None else str(v) if isinstance(v, int) else "'%s'" % str(v).replace("'", "''")
out = ['''-- =============================================================================
-- SPSS2110 - migration registry rows (scripts/create_migration_registry.sql)
-- Purpose : MIG_FORM_REGISTRY row for the form + one MIG_OBJECT_MAP row per Forms object
--           (traceability matrix, analysis/SPSS2110/SPSS2110_apex_page_spec.md section 14)
-- Form    : SPSS2110.fmb (المانفيست)
-- Author  : Claude Code
-- Date    : 2026-11-29
-- Version : 1.0 (step 03, package SPSS2110 version 001, phase 1 of 2)
-- Generated by work/SPSS2110/step03/build_trace.py - %d objects: %s.
-- app_id 203530 = the SPSS application built from f345 (analysis/SPSS/SPSS_application_plan.md).
-- Re-runnable: deletes the form's rows first. NOT executed (CLAUDE.md 6.10).
-- =============================================================================
SET DEFINE OFF

DELETE FROM mig_object_map    WHERE form_name = 'SPSS2110';
DELETE FROM mig_form_registry WHERE form_name = 'SPSS2110';

INSERT INTO mig_form_registry
    (form_name, forms_app, subsystem, app_id, page_from, page_to, page_alias,
     package_name, complexity, status, owner, business_owner, notes)
VALUES
    ('SPSS2110', 'SPSS', 'SPSS', 203530, 2110, 2110, 'SPSS2110',
     'SPSS2110', 'COMPLEX', 'DESIGN', NULL, NULL,
     'المانفيست (VSSL_MFSTS + MFST_FRAMES, VSSL_PSNGR_STATS, MFST_ROUTES, MFST_PCS) - pages 2110, 211001; package SPSS2110 001 not compiled; phase 1 of 2');

DECLARE
    PROCEDURE m (p_type    VARCHAR2, p_name   VARCHAR2, p_comp  VARCHAR2, p_comp_name VARCHAR2,
                 p_page    NUMBER,   p_member VARCHAR2, p_status VARCHAR2, p_notes   VARCHAR2)
    IS
    BEGIN
        INSERT INTO mig_object_map
            (form_name, forms_object_type, forms_object_name, apex_comp_type,
             apex_comp_name, page_id, plsql_member, status, notes)
        VALUES ('SPSS2110', p_type, p_name, p_comp, p_comp_name, p_page, p_member, p_status, p_notes);
    END m;
BEGIN''' % (len(rows), ', '.join('%s %d' % kv for kv in sorted(cnt.items())))]
for r in rows:
    out.append('    m(%s);' % ', '.join(s(v) for v in r))
out += ['END;', '/', 'COMMIT;', '']
open(os.path.join(ROOT, 'registry', 'SPSS2110_registry.sql'), 'w', encoding='utf-8', newline='\n').write('\n'.join(out))
md = ['| # | Forms object type | Forms object | APEX component | APEX name | Page | Package member | Status | Notes |',
      '|---|---|---|---|---|---|---|---|---|']
for i, r in enumerate(rows, 1):
    md.append('| %d | %s |' % (i, ' | '.join('–' if v is None else str(v).replace('|', '\\|') for v in r)))
open(os.path.join(ROOT, 'work', 'SPSS2110', 'step03', 'trace.md'), 'w', encoding='utf-8', newline='\n').write(
    '%d objects: %s.\n\n' % (len(rows), ', '.join('%s %d' % kv for kv in sorted(cnt.items()))) + '\n'.join(md) + '\n')
print(len(rows), 'objects', dict(cnt))
