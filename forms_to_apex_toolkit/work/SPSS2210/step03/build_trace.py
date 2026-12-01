# -*- coding: utf-8 -*-
"""
build_trace.py - SPSS2210 traceability (step 03): every Forms object of forms/SPSS/SPSS2210_fmb.xml -> APEX component.
Writes registry/SPSS2210_registry.sql (MIG_FORM_REGISTRY + MIG_OBJECT_MAP) and work/SPSS2210/step03/trace.md
(section 14 of analysis/SPSS2210/SPSS2210_apex_page_spec.md). Item mappings come from the design data of
scripts/gen_apex_spss2210.py (imported, not run).
Usage (from forms_to_apex_toolkit): python3 -I work/SPSS2210/step03/build_trace.py
"""
import os, sys, html, xml.etree.ElementTree as ET

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
sys.path.insert(0, os.path.join(ROOT, 'scripts'))
import gen_apex_spss2210 as G

NS = '{http://xmlns.oracle.com/Forms}'
fm = ET.parse(os.path.join(ROOT, 'forms', 'SPSS', 'SPSS2210_fmb.xml')).getroot().find(NS + 'FormModule')
FRAME = ('TITLE', 'EDI_MSG', 'LSIDE', 'TOOLBAR', 'CG$CTRL')
P, S, M, I, T = G.PG, G.PG_SEARCH, G.PG_MFSTS, G.PG_ITEMS, G.PG_MTHDS
PH2 = 'phase 2 (side-menu functions)'

def mp(comp, name, page, member, notes, status='MAPPED'):
    return (comp, name, page, member, status, notes)
def phase2(notes):
    return (None, None, None, None, 'PHASE_2', notes)

MAP = {
    ('BLOCK', 'SHPMTS_TRNFR_LETRS'): mp('REGION', 'SHPMTS_TRNFR_LETRS (Form region, i:u)', P, None,
                                        'master, single record; Delete Allowed = false; ORDER BY = search page 221001'),
    ('BLOCK', 'SHPMTS_TRNFR_MFSTS'): mp('REGION', 'SHPMTS_TRNFR_MFSTS (grid) + page 221002 (Form dialog)', P, None,
                                        'single-record detail on tab المانفيست -> list + modal dialog'),
    ('BLOCK', 'SHPMTS_TRNFR_ITEMS'): mp('REGION', 'SHPMTS_TRNFR_ITEMS (grid) + page 221003 (dialog)', P, None,
                                        'single-record detail on tab البوالص; ON-INSERT / ON-DELETE in the package'),
    ('BLOCK', 'DUMMY'): mp('REGION', 'DUMMY (static region of tab الحاويات)', P, None, 'control block: container mark + attach'),
    ('BLOCK', 'SHPMTS_TRNFR_ITEMS_CNTNR'): mp('REGION', 'SHPMTS_TRNFR_ITEMS_CNTNR (read-only grid + button DETACH_CNTNR)', P, None,
                                              '5 rows, query only + KEY-DELREC'),
    ('BLOCK', 'TRNFR_MTHDS'): mp('REGION', 'TRNFR_MTHDS (grid) + page 221004 (Form dialog)', P, None, 'tab وسيلة النقل'),
    ('BLOCK', 'TITLE'): mp('REGION', 'SHPMTS_TRNFR_LETRS_HERO', P, None, 'OLB title bar -> f345 hero (FORMS_APX.HEADER_TITLE)'),
    ('BLOCK', 'TOOLBAR'): mp('REGION', 'P0_ACTIONS (page 0 toolbar, f345)', 0, None, 'OLB toolbar -> f345 page 0 toolbar'),
    ('BLOCK', 'LSIDE'): mp('REGION', 'FUNCS (page 0 drawer)', 0, None, 'OLB side menu -> page 0 FUNCS (functions of SPSS2210, P2210_ADJ_FUNS)'),
    ('BLOCK', 'EDI_MSG'): (None, None, None, None, 'DROPPED', 'OLB EDI message ticker - dropped (timers, IMPR1110 decision)'),
    ('BLOCK', 'CG$CTRL'): (None, None, None, None, 'DROPPED', 'Designer control block (canvas management)'),
    # form level
    ('TRIGGER', 'FORM.WHEN-NEW-FORM-INSTANCE'): mp('PROCESS', 'PARAMETERS / HEADER TITLE', P, None,
                                                   'NIB / CG$WHEN_NEW_FORM_INSTANCE: lists = shared LOVs; globals reset'),
    ('TRIGGER', 'FORM.PRE-FORM'): (None, None, None, None, 'DROPPED', 'NIB.PRE_FORM / date format -> FORMS_APX.HIJRI_DATE_FORMAT'),
    ('TRIGGER', 'FORM.KEY-ENTQRY'): mp('PAGE', 'SPSS2210_SEARCH', S, None, 'ENTER_QUERY -> page 0 SEARCH (221001)'),
    ('TRIGGER', 'FORM.KEY-EXEQRY'): mp('PAGE', 'SPSS2210_SEARCH', S, None, 'EXECUTE_QUERY -> search page 221001'),
    ('TRIGGER', 'FORM.KEY-CLRFRM'): mp('BUTTON', 'CLEAR (page 0)', 0, None, 'clear_form -> f345 CLEAR'),
    ('TRIGGER', 'FORM.KEY-CLRBLK'): mp('BUTTON', 'CLEAR (page 0)', 0, None, 'clear_block -> f345 CLEAR'),
    ('TRIGGER', 'FORM.KEY-DELREC'): mp('PROCESS', 'PRE-DELETE / dialog DELETE', P, 'SPSS2210.PRE_DELETE', 'delete of the block'),
    ('TRIGGER', 'FORM.KEY-F5'): mp('PROCESS', 'Process form (page 0 CREATE / SAVE)', P, None, 'COMMIT_FORM -> page submit'),
    ('TRIGGER', 'FORM.KEY-F9'): mp('REGION', 'FUNCS (page 0 drawer)', 0, None, 'side menu'),
    ('TRIGGER', 'FORM.KEY-PRINT'): mp('DA', 'PRINT_VYG / PRINT_VYG_MFST EXECUTE-FUNCTION', P, 'SPSS2210.CALL_FUNCTION',
                                      'reports through the functions drawer (ARD link)'),
    ('TRIGGER', 'FORM.WHEN-TAB-PAGE-CHANGED'): mp('REGION', 'CG$M_TAB_1 (Tabs Container)', P, None, 'tab change -> APEX tabs'),
    ('TRIGGER', 'FORM.ON-POPULATE-DETAILS'): mp('DA', 'SHPMTS_TRNFR_MFSTS SELECTION CHANGE', P, None,
                                                'CGBS$ block synchronisation -> grid refresh on the selected manifest'),
    ('TRIGGER', 'FORM.ON-CLEAR-DETAILS'): mp('DA', 'SHPMTS_TRNFR_MFSTS SELECTION CHANGE', P, None, 'CGBS$ -> grid refresh'),
    # SHPMTS_TRNFR_LETRS
    ('TRIGGER', 'SHPMTS_TRNFR_LETRS.POST-QUERY'): mp('PROCESS', 'POST-QUERY', P, 'SPSS2210.POST_QUERY', 'names + DSP_TOTALS'),
    ('TRIGGER', 'SHPMTS_TRNFR_LETRS.PRE-QUERY'): mp('PROCESS', 'EXECUTE-QUERY', P, 'SPSS2210.PRE_QUERY',
                                                    'typed number (:GLOBAL.EXEC_QRY_NOW); CGFK$DEFAULT_WHERE -> search text'),
    ('TRIGGER', 'SHPMTS_TRNFR_LETRS.KEY-DELREC'): mp('PROCESS', 'PRE-DELETE', P, 'SPSS2210.PRE_DELETE', 'Delete Allowed = false'),
    ('TRIGGER', 'SHPMTS_TRNFR_LETRS.POST-UPDATE'): mp('PROCESS', 'POST-UPDATE', P, 'SPSS2210.POST_UPDATE', 'SEA_SHPMT.DISABLE_MAFAME'),
    ('TRIGGER', 'SHPMTS_TRNFR_LETRS.PRE-DELETE'): mp('PROCESS', 'PRE-DELETE', P, 'SPSS2210.PRE_DELETE',
                                                     'ACTIVITY 18-12-3 never reached (Delete Allowed = false)'),
    ('TRIGGER', 'SHPMTS_TRNFR_LETRS.PRE-INSERT'): mp('PROCESS', 'PRE-INSERT', P, 'SPSS2210.PRE_INSERT',
                                                     'EDI stop date, fiscal year, VYG_NBR MAX + 1, ACTIVITY 18-12-1'),
    ('TRIGGER', 'SHPMTS_TRNFR_LETRS.PRE-UPDATE'): mp('PROCESS', 'PRE-UPDATE', P, 'SPSS2210.PRE_UPDATE', 'ACTIVITY 18-12-2, MAFAME'),
    ('TRIGGER', 'SHPMTS_TRNFR_LETRS.WHEN-NEW-BLOCK-INSTANCE'): mp('PROCESS', 'ADJ_FUNS / <BLOCK> CURSOR', P, 'SPSS2210.ADJ_FUNS', 'ADJ_FUNS; :GLOBAL.CURSOR_BLOCK = P2210_CURRENT_BLOCK'),
    ('TRIGGER', 'SHPMTS_TRNFR_LETRS.WHEN-NEW-RECORD-INSTANCE'): mp('PROCESS', 'WHEN-CREATE-RECORD / CHK_USR_STAT', P,
                                                                   'SPSS2210.WHEN_CREATE_RECORD, SPSS2210.CHK_USR_STAT',
                                                                   'P_VYG_OPRTN ports, FILL_PORT_FLDS, rights'),
    ('TRIGGER', 'SHPMTS_TRNFR_LETRS.SRCE_PORT_CD.WHEN-VALIDATE-ITEM'): mp('VALIDATION', 'SRCE_PORT_CD VALIDATION + DA', P,
                                                                          'SPSS2210.SRCE_PORT_CD_VALIDATION', 'active port'),
    ('TRIGGER', 'SHPMTS_TRNFR_LETRS.VYG_NBR.WHEN-VALIDATE-ITEM'): mp('DA', 'VYG_NBR WHEN-VALIDATE-ITEM', P,
                                                                     'SPSS2210.VYG_NBR_WHEN_VALIDATE_ITEM', '0 / 1 / several'),
    ('TRIGGER', 'SHPMTS_TRNFR_LETRS.VYGS_LOV_BUT.WHEN-BUTTON-PRESSED'): mp('PAGE', 'SPSS2210_SEARCH', S, None,
                                                                           'CALL_TRNFR_VYGS_LOV -> search page'),
    ('TRIGGER', 'SHPMTS_TRNFR_LETRS.VYG_DT.WHEN-VALIDATE-ITEM'): mp('VALIDATION', 'VYG_DT VALIDATION + DA', P,
                                                                    'SPSS2210.VYG_DT_VALIDATION, VYG_DT_WHEN_VALIDATE_ITEM', '18-46 / 18-247'),
    ('TRIGGER', 'SHPMTS_TRNFR_LETRS.VYG_DT.WHEN-NEW-ITEM-INSTANCE'): mp('PROCESS', 'EXECUTE-QUERY', P, 'SPSS2210.PRE_QUERY',
                                                                        'EXECUTE_QUERY after the typed number'),
    ('TRIGGER', 'SHPMTS_TRNFR_LETRS.DEST_PORT_CD.WHEN-VALIDATE-ITEM'): mp('VALIDATION', 'DEST_PORT_CD VALIDATION + DA', P,
                                                                          'SPSS2210.DEST_PORT_CD_VALIDATION', 'DISP_DEST_PORT_NM'),
    ('TRIGGER', 'SHPMTS_TRNFR_LETRS.TRNF_LETR_DT.WHEN-VALIDATE-ITEM'): mp('VALIDATION', 'TRNF_LETR_DT VALIDATION + DA', P,
                                                                          'FORMS_APX.HIJRI_DATE_ERROR', 'Hijri date'),
    ('TRIGGER', 'SHPMTS_TRNFR_LETRS.VYG_ARVL_DT.WHEN-VALIDATE-ITEM'): mp('VALIDATION', 'VYG_ARVL_DT VALIDATION + DA', P,
                                                                         'FORMS_APX.HIJRI_DATE_ERROR', 'Hijri date (rules commented out)'),
    ('TRIGGER', 'SHPMTS_TRNFR_LETRS.VYG_UNLD_DT.WHEN-VALIDATE-ITEM'): mp('VALIDATION', 'VYG_UNLD_DT VALIDATION + DA', P,
                                                                         'SPSS2210.VYG_UNLD_DT_VALIDATION', '18-49'),
    # SHPMTS_TRNFR_MFSTS
    ('TRIGGER', 'SHPMTS_TRNFR_MFSTS.POST-QUERY'): mp('PROCESS', 'SHPMTS_TRNFR_MFSTS POST-QUERY', M, 'SPSS2210.MFSTS_POST_QUERY',
                                                     'CGFK$QRY_SHPMTS_TRNFR_MFSTS_TV (also the grid SQL)'),
    ('TRIGGER', 'SHPMTS_TRNFR_MFSTS.PRE-QUERY'): mp('REGION', 'SHPMTS_TRNFR_MFSTS grid', P, None, 'query of the voyage manifests'),
    ('TRIGGER', 'SHPMTS_TRNFR_MFSTS.KEY-DELREC'): mp('BUTTON', 'DELETE', M, None, 'TMPLT.KEY_DELETE_RECORD -> dialog DELETE'),
    ('TRIGGER', 'SHPMTS_TRNFR_MFSTS.PRE-DELETE'): mp('PROCESS', 'SHPMTS_TRNFR_MFSTS PRE-DELETE', M,
                                                     'SPSS2210.SHPMTS_TRNFR_MFSTS_PRE_DELETE', 'port type 2 refused; ACTIVITY 18-13-3'),
    ('TRIGGER', 'SHPMTS_TRNFR_MFSTS.PRE-INSERT'): mp('PROCESS', 'SHPMTS_TRNFR_MFSTS PRE-INSERT', M,
                                                     'SPSS2210.SHPMTS_TRNFR_MFSTS_PRE_INSERT', 'duplicate number; ACTIVITY 18-13-1'),
    ('TRIGGER', 'SHPMTS_TRNFR_MFSTS.PRE-UPDATE'): mp('PROCESS', 'SHPMTS_TRNFR_MFSTS PRE-UPDATE', M,
                                                     'SPSS2210.SHPMTS_TRNFR_MFSTS_PRE_UPDATE', 'ACTIVITY 18-13-2'),
    ('TRIGGER', 'SHPMTS_TRNFR_MFSTS.WHEN-CREATE-RECORD'): mp('PAGE_ITEM', 'P221002_VSSL_MFST_TYPE (default 1)', M, None, ''),
    ('TRIGGER', 'SHPMTS_TRNFR_MFSTS.WHEN-NEW-BLOCK-INSTANCE'): mp('PROCESS', 'ADJ_FUNS / <BLOCK> CURSOR', P, 'SPSS2210.ADJ_FUNS', 'ADJ_FUNS; :GLOBAL.CURSOR_BLOCK = P2210_CURRENT_BLOCK'),
    ('TRIGGER', 'SHPMTS_TRNFR_MFSTS.WHEN-NEW-RECORD-INSTANCE'): mp('PROCESS', 'SHPMTS_TRNFR_MFSTS WHEN-NEW-RECORD-INSTANCE', M,
                                                                   'SPSS2210.MFSTS_NEW_RECORD_INSTANCE', 'VSSL_MFST_NBR lock'),
    ('TRIGGER', 'SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR.WHEN-VALIDATE-ITEM'): mp('VALIDATION', 'VYG_MFST_NBR VALIDATION', M,
                                                                          'SPSS2210.VYG_MFST_NBR_VALIDATION',
                                                                          '18-555; an existing number -> PRE-INSERT text (D3)'),
    ('TRIGGER', 'SHPMTS_TRNFR_MFSTS.VYG_MFST_LOV_BUT.WHEN-BUTTON-PRESSED'): mp('REGION', 'SHPMTS_TRNFR_MFSTS grid', P, None,
                                                                               'CALL_TRNFR_MFSTS_LOV -> the manifests list'),
    ('TRIGGER', 'SHPMTS_TRNFR_MFSTS.VYG_MFST_DT.WHEN-VALIDATE-ITEM'): mp('VALIDATION', 'VYG_MFST_DT VALIDATION + DA', M,
                                                                         'FORMS_APX.HIJRI_DATE_ERROR', 'Hijri date'),
    ('TRIGGER', 'SHPMTS_TRNFR_MFSTS.VYG_MFST_DT.WHEN-NEW-ITEM-INSTANCE'): mp('REGION', 'SHPMTS_TRNFR_MFSTS grid', P, None,
                                                                             'EXECUTE_QUERY of a typed number -> grid link'),
    ('TRIGGER', 'SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR.WHEN-VALIDATE-ITEM'): mp('VALIDATION', 'VSSL_MFST_NBR VALIDATION + DA', M,
                                                                           'SPSS2210.VSSL_MFST_NBR_VALIDATION, VSSL_MFST_NBR_VALIDATE_ITEM',
                                                                           '18-51, DISP_MFST_DATA'),
    ('TRIGGER', 'SHPMTS_TRNFR_MFSTS.VSSL_MFST_LOV_BUT.WHEN-BUTTON-PRESSED'): mp('PAGE_ITEM', 'P221002_VSSL_MFST_LOV_BUT', M,
                                                                                'SPSS2210.VSSL_MFST_LOV_BUT_SELECTED',
                                                                                'Popup LOV LOV_VSSL_MFSTS'),
    ('TRIGGER', 'SHPMTS_TRNFR_MFSTS.VSSL_MFST_DT.WHEN-VALIDATE-ITEM'): (None, None, None, None, 'DROPPED',
                                                                        'display-only item set from the vessel manifest'),
    ('TRIGGER', 'SHPMTS_TRNFR_MFSTS.MOVE2AGNT.WHEN-BUTTON-PRESSED'): (None, None, None, None, 'DROPPED', 'hidden button (no canvas)'),
    ('TRIGGER', 'SHPMTS_TRNFR_MFSTS.MOV2CSTMS.WHEN-BUTTON-PRESSED'): (None, None, None, None, 'DROPPED', 'hidden button (no canvas)'),
    ('TRIGGER', 'SHPMTS_TRNFR_MFSTS.BACK2AGNT.WHEN-BUTTON-PRESSED'): (None, None, None, None, 'DROPPED', 'hidden button (no canvas)'),
    ('TRIGGER', 'SHPMTS_TRNFR_MFSTS.ACPT_VYG.WHEN-BUTTON-PRESSED'): (None, None, None, None, 'DROPPED', 'hidden button (no canvas)'),
    # SHPMTS_TRNFR_ITEMS
    ('TRIGGER', 'SHPMTS_TRNFR_ITEMS.POST-QUERY'): mp('PROCESS', 'SHPMTS_TRNFR_ITEMS POST-QUERY', I, 'SPSS2210.ITEMS_POST_QUERY',
                                                     'CGFK$QRY_SHPMTS_TRNFR_ITEMS_ST (also the grid SQL)'),
    ('TRIGGER', 'SHPMTS_TRNFR_ITEMS.PRE-QUERY'): mp('REGION', 'SHPMTS_TRNFR_ITEMS grid', P, None, 'items of the current manifest'),
    ('TRIGGER', 'SHPMTS_TRNFR_ITEMS.ON-DELETE'): mp('PROCESS', 'SHPMTS_TRNFR_ITEMS ON-DELETE', I,
                                                    'SPSS2210.SHPMTS_TRNFR_ITEMS_ON_DELETE', 'DETACH_BL_ITEMS + CHNG_BL_STATUS'),
    ('TRIGGER', 'SHPMTS_TRNFR_ITEMS.ON-INSERT'): mp('PROCESS', 'SHPMTS_TRNFR_ITEMS ON-INSERT', I,
                                                    'SPSS2210.SHPMTS_TRNFR_ITEMS_ON_INSERT', 'ATTCH_BL_ITEMS + CHNG_BL_STATUS'),
    ('TRIGGER', 'SHPMTS_TRNFR_ITEMS.POST-DELETE'): mp('PROCESS', 'SHPMTS_TRNFR_ITEMS ON-DELETE', I,
                                                      'SPSS2210.SHPMTS_TRNFR_ITEMS_ON_DELETE', 'DISABLE_MAFAME'),
    ('TRIGGER', 'SHPMTS_TRNFR_ITEMS.POST-INSERT'): mp('PROCESS', 'SHPMTS_TRNFR_ITEMS ON-INSERT', I,
                                                      'SPSS2210.SHPMTS_TRNFR_ITEMS_ON_INSERT', 'DISABLE_MAFAME'),
    ('TRIGGER', 'SHPMTS_TRNFR_ITEMS.PRE-DELETE'): mp('PROCESS', 'SHPMTS_TRNFR_ITEMS ON-DELETE', I,
                                                     'SPSS2210.SHPMTS_TRNFR_ITEMS_ON_DELETE', 'ACTIVITY 18-4-33'),
    ('TRIGGER', 'SHPMTS_TRNFR_ITEMS.PRE-INSERT'): mp('PROCESS', 'SHPMTS_TRNFR_ITEMS ON-INSERT', I,
                                                     'SPSS2210.SHPMTS_TRNFR_ITEMS_ON_INSERT', 'status 6 refused, ACTIVITY 18-4-32'),
    ('TRIGGER', 'SHPMTS_TRNFR_ITEMS.WHEN-CREATE-RECORD'): mp('PROCESS', 'ITEMS CONTEXT', I, 'SPSS2210.ITEMS_CONTEXT', ''),
    ('TRIGGER', 'SHPMTS_TRNFR_ITEMS.WHEN-NEW-BLOCK-INSTANCE'): mp('PROCESS', 'ADJ_FUNS / <BLOCK> CURSOR', P, 'SPSS2210.ADJ_FUNS', 'ADJ_FUNS; :GLOBAL.CURSOR_BLOCK = P2210_CURRENT_BLOCK'),
    ('TRIGGER', 'SHPMTS_TRNFR_ITEMS.WHEN-NEW-RECORD-INSTANCE'): mp('PROCESS', 'ITEMS CONTEXT', I, 'SPSS2210.ITEMS_CONTEXT', ''),
    ('TRIGGER', 'SHPMTS_TRNFR_ITEMS.PRCSD_ITEM_SEQ.WHEN-VALIDATE-ITEM'): mp('REGION', 'SHPMTS_TRNFR_ITEMS grid', P, None,
                                                                            'query of a typed item -> grid link'),
    ('TRIGGER', 'SHPMTS_TRNFR_ITEMS.TRNFR_ITEMS_LOV_BUT.WHEN-BUTTON-PRESSED'): mp('REGION', 'SHPMTS_TRNFR_ITEMS grid', P, None,
                                                                                 'CALL_TRNFR_ITEMS_LOV -> the grid'),
    ('TRIGGER', 'SHPMTS_TRNFR_ITEMS.BL_SEQ.WHEN-VALIDATE-ITEM'): mp('VALIDATION', 'BL_SEQ VALIDATION + DA', I,
                                                                    'SPSS2210.BL_SEQ_VALIDATION, ITEMS_POST_QUERY', 'CHK_VALID_BL'),
    ('TRIGGER', 'SHPMTS_TRNFR_ITEMS.BL_SEQ.WHEN-NEW-ITEM-INSTANCE'): mp('REGION', 'SHPMTS_TRNFR_ITEMS grid', P, None,
                                                                        'EXECUTE_QUERY -> grid'),
    ('TRIGGER', 'SHPMTS_TRNFR_ITEMS.BL_SEQ_LOV_BUT.WHEN-BUTTON-PRESSED'): mp('PAGE_ITEM', 'P221003_BL_SEQ (Popup LOV LOV_VSSL_BLS)', I,
                                                                            None, 'CALL_MFST_BLS_LOV'),
    ('TRIGGER', 'SHPMTS_TRNFR_ITEMS.BL_ITEM_SEQ.WHEN-VALIDATE-ITEM'): mp('PROCESS', 'SHPMTS_TRNFR_ITEMS POST-QUERY', I,
                                                                         'SPSS2210.ITEMS_POST_QUERY', 'item data (display only, D4)'),
    ('TRIGGER', 'SHPMTS_TRNFR_ITEMS.BL_ITEMS_LOV_BUT.WHEN-BUTTON-PRESSED'): (None, None, None, None, 'DROPPED',
                                                                             'CALL_BL_ITEMS_LOV: ON-INSERT takes every item (D4)'),
    # DUMMY / SHPMTS_TRNFR_ITEMS_CNTNR
    ('TRIGGER', 'DUMMY.VAR_CNTNR_MRK.WHEN-VALIDATE-ITEM'): mp('VALIDATION', 'VAR_CNTNR_MRK VALIDATION + DA', P,
                                                              'SPSS2210.VAR_CNTNR_MRK_VALIDATION', 'container mark format'),
    ('TRIGGER', 'DUMMY.VAR_CNTNR_MRK.KEY-NEXT-ITEM'): mp('PROCESS', 'VAR_CNTNR_MRK KEY-NEXT-ITEM (button ATTACH_CNTNR)', P,
                                                         'SPSS2210.VAR_CNTNR_MRK_KEY_NEXT_ITEM', 'attach the BLs of the container'),
    ('TRIGGER', 'DUMMY.LOV_BUT.WHEN-BUTTON-PRESSED'): mp('PAGE_ITEM', 'P2210_SELECTED_CNTNRS + button ATTACH_SELECTED', P,
                                                         'SPSS2210.ATTACH_BLS_AND_CNTNRS', 'DO_KEY(LIST_VALUES) -> KEY-LISTVAL'),
    ('TRIGGER', 'DUMMY.VAR_CNTNR_MRK.KEY-LISTVAL'): mp('PAGE_ITEM', 'P2210_SELECTED_CNTNRS (Checkbox Group LOV_CNTNRS_MULTI_SEL)', P,
                                                       'SPSS2210.ATTACH_BLS_AND_CNTNRS',
                                                       'LOV form LOV_CNTNRS_MULTI_SEL (MISSING SOURCE) -> ATTACH_BLS_AND_CNTNRS'),
    ('TRIGGER', 'SHPMTS_TRNFR_ITEMS_CNTNR.POST-QUERY'): mp('REGION', 'SHPMTS_TRNFR_ITEMS_CNTNR grid', P, None,
                                                           'CGFK$QRY_SHPMTS_TRNFR_ITEMS_CN -> grid SQL'),
    ('TRIGGER', 'SHPMTS_TRNFR_ITEMS_CNTNR.PRE-QUERY'): mp('REGION', 'SHPMTS_TRNFR_ITEMS_CNTNR grid', P, None, 'QBE -> grid filters'),
    ('TRIGGER', 'SHPMTS_TRNFR_ITEMS_CNTNR.KEY-DELREC'): mp('PROCESS', 'SHPMTS_TRNFR_ITEMS_CNTNR KEY-DELREC (button DETACH_CNTNR)', P,
                                                           'SPSS2210.ITEMS_CNTNR_KEY_DELREC, ITEMS_CNTNR_CONFIRM_TEXT', 'detach'),
    # TRNFR_MTHDS
    ('TRIGGER', 'TRNFR_MTHDS.PRE-INSERT'): mp('PROCESS', 'TRNFR_MTHDS PRE-INSERT', T, 'SPSS2210.TRNFR_MTHDS_PRE_INSERT', 'MTHD_SEQ'),
    ('TRIGGER', 'TRNFR_MTHDS.WHEN-NEW-BLOCK-INSTANCE'): mp('PROCESS', 'ADJ_FUNS / <BLOCK> CURSOR', P, 'SPSS2210.ADJ_FUNS', 'ADJ_FUNS; :GLOBAL.CURSOR_BLOCK = P2210_CURRENT_BLOCK'),
    ('TRIGGER', 'TRNFR_MTHDS.LETR_DATE.WHEN-VALIDATE-ITEM'): mp('VALIDATION', 'LETR_DATE VALIDATION + DA', T,
                                                                'FORMS_APX.HIJRI_DATE_ERROR', 'Hijri date'),
}
PU_MAP = {
    'CHK_USR_STAT': mp('PROCESS', 'CHK_USR_STAT', P, 'SPSS2210.CHK_USR_STAT', 'rights by status / user type'),
    'FILL_PORT_FLDS': mp('PROCESS', 'WHEN-CREATE-RECORD', P, 'SPSS2210.WHEN_CREATE_RECORD', 'port names'),
    'DISP_DEST_PORT_NM': mp('DA', 'DEST_PORT_CD WHEN-VALIDATE-ITEM', P, 'SPSS2210.DEST_PORT_CD_VALIDATE_ITEM', ''),
    'DISP_SD_PORTS_LOV': mp('LOV', 'LOV_SD_PORTS', None, 'LOV_APX.LOV_SD_PORTS', 'LOV form PORTS_LOV (P_STATUS 1)'),
    'DSP_TOTALS': mp('PROCESS', 'POST-QUERY', P, 'SPSS2210.DSP_TOTALS (private)', ''),
    'DISP_MFST_DATA': mp('PROCESS', 'SHPMTS_TRNFR_MFSTS POST-QUERY', M, 'SPSS2210.DISP_MFST_DATA (private)', ''),
    'CHK_VYG_MFST_DTLS_EXIST': mp('PROCESS', 'SHPMTS_TRNFR_MFSTS WHEN-NEW-RECORD-INSTANCE', M, 'SPSS2210.MFSTS_NEW_RECORD_INSTANCE', ''),
    'CALL_VSSL_MFSTS_LOV': mp('LOV', 'LOV_VSSL_MFSTS', None, 'LOV_APX.VESSEL_MANIFESTS', 'LOV form LOV_VSSL_MFSTS'),
    'CALL_TRNFR_VYGS_LOV': mp('PAGE', 'SPSS2210_SEARCH', S, None, 'LOV form LOV_SEA_TRNFR_VYGS'),
    'CALL_TRNFR_MFSTS_LOV': mp('REGION', 'SHPMTS_TRNFR_MFSTS grid', P, None, 'LOV form LOV_SEA_TRNFR_MFSTS -> the list'),
    'CALL_TRNFR_ITEMS_LOV': mp('REGION', 'SHPMTS_TRNFR_ITEMS grid', P, None, 'LOV form LOV_BL_TRNFR_ITEMS -> the list'),
    'CALL_MFST_BLS_LOV': mp('LOV', 'LOV_VSSL_BLS', None, 'LOV_APX.LOV_VSSL_BLS', 'LOV form LOV_VSSL_BLS (P_DLVRY_PORT_CD)'),
    'CALL_BL_ITEMS_LOV': (None, None, None, None, 'DROPPED', 'ON-INSERT takes every item of the BL (D4)'),
    'CHK_VALID_BL': mp('VALIDATION', 'BL_SEQ VALIDATION', I, 'SPSS2210.BL_SEQ_VALIDATION', ''),
    'CHK_BL_ATTCHD_VYG': mp('VALIDATION', 'BL_SEQ VALIDATION', I, 'SPSS2210.CHK_BL_ATTCHD_VYG (private)', ''),
    'DISP_BL_STATUS': mp('VALIDATION', 'BL_SEQ VALIDATION', I, 'SPSS2210.DISP_BL_STATUS (private)', '18-445 .. 18-485'),
    'DISP_BL_DATA': mp('DA', 'BL_SEQ WHEN-VALIDATE-ITEM', I, 'SPSS2210.ITEMS_POST_QUERY', ''),
    'DISP_BL_ITEM_DATA': mp('DA', 'BL_SEQ WHEN-VALIDATE-ITEM', I, 'SPSS2210.ITEMS_POST_QUERY', 'first item of the BL'),
    'GET_NEXT_TI_SEQ': mp('PROCESS', 'SHPMTS_TRNFR_ITEMS ON-INSERT', I, 'SPSS2210.GET_NEXT_TI_SEQ (private)', ''),
    'ATTCH_BL_ITEMS': mp('PROCESS', 'SHPMTS_TRNFR_ITEMS ON-INSERT', I, 'SPSS2210.SHPMTS_TRNFR_ITEMS_ON_INSERT', ''),
    'DETACH_BL_ITEMS': mp('PROCESS', 'SHPMTS_TRNFR_ITEMS ON-DELETE', I, 'SPSS2210.SHPMTS_TRNFR_ITEMS_ON_DELETE', ''),
    'CHNG_BL_STATUS': mp('PROCESS', 'SHPMTS_TRNFR_ITEMS ON-INSERT / ON-DELETE', I, 'SPSS2210.CHNG_BL_STATUS (private)', ''),
    'ATTACH_SPECIFIC_BILL': mp('PROCESS', 'VAR_CNTNR_MRK KEY-NEXT-ITEM', P, 'SPSS2210.ATTACH_SPECIFIC_BILL (private)', ''),
    'DETACH_SPECIFIC_BL': mp('PROCESS', 'SHPMTS_TRNFR_ITEMS_CNTNR KEY-DELREC', P, 'SPSS2210.DETACH_SPECIFIC_BL (private)', ''),
    'CHANGE_SPECIFIC_BL_STATUS': mp('PROCESS', 'container attach / detach', P, 'SPSS2210.CHANGE_SPECIFIC_BL_STATUS (private)', ''),
    'GET_CNTNR_ATTACHED_VYG_MSG': mp('PROCESS', 'VAR_CNTNR_MRK KEY-NEXT-ITEM', P, 'SPSS2210.GET_CNTNR_ATTACHED_VYG_MSG (private)', ''),
    'ATTACH_BLS_AND_CNTNRS': mp('PROCESS', 'ATTACH_BLS_AND_CNTNRS (request ATTACH_SELECTED)', P, 'SPSS2210.ATTACH_BLS_AND_CNTNRS',
                                'the containers of the Checkbox Group (:GLOBAL.SELECTED_CNTNRS; SELECTED_BLS not offered)'),
    'CGDV$POPULATE_DYNAMIC_LISTS': mp('LOV', 'LOV_TRNFR_VYG_STATUS / LOV_TRNSPORT_METHOD (+ LOV_SHPMT_TYPE, LOV_EDI_STAUS_CODES)',
                                      None, 'LOV_APX.REFERENCE_CODES', 'CG_REF_CODES lists'),
    'CG$WHEN_NEW_FORM_INSTANCE': mp('LOV', 'shared LOVs', None, 'LOV_APX.REFERENCE_CODES', 'dynamic lists'),
}
PU_MAP.update({
    'EXEC_FUNS': mp('PROCESS', 'EXECUTE-FUNCTION', P, 'SPSS2210.EXEC_FUNS, SPSS2210.CALL_FUNCTION', 'data functions on submit'),
    'ADJ_FUNS': mp('PROCESS', 'ADJ_FUNS', P, 'SPSS2210.ADJ_FUNS, SPSS2210.CHECK_FUNCTION', 'voyage part / block part'),
    'EXECUTE_FUNCTION': mp('DA', '<code> EXECUTE-FUNCTION / FUNCTION CONFIRMED', P, 'SPSS2210.CHECK_FUNCTION, CALL_FUNCTION',
                           'TMPLT dispatcher (module / report / EXEC_FUNS)'),
    'SET_DEST_PORT': mp('PROCESS', 'EXECUTE-FUNCTION', P, 'SPSS2210.EXEC_FUNS (TRNFR2DEST)', 'SET_DEST_PORT_CD (DB, MISSING SOURCE)'),
    'RE_OPEN_VYG_BLS': mp('PROCESS', 'EXECUTE-FUNCTION', P, 'SPSS2210.EXEC_FUNS', 'RE_OPEN_VYG_BILLS (DB, MISSING SOURCE)'),
    'RE_OPEN_ADD_VYG_BILLS': mp('PROCESS', 'EXECUTE-FUNCTION', P, 'SPSS2210.EXEC_FUNS', 'RE_OPEN_ADD_VYG_BLS (DB, MISSING SOURCE)'),
    'OPEN_MFST_DTLS_FRM': mp('DA', 'REVIW_BL EXECUTE-FUNCTION', P, 'SPSS2210.CALL_FUNCTION', 'module call (P_MFST_* items)'),
    'CALL_REP': mp('DA', 'PRINT_VYG / PRINT_VYG_MFST EXECUTE-FUNCTION', P, 'SPSS2210.CALL_FUNCTION', 'ARD link (report not converted)'),
    'DSP_BLS': mp('PAGE', 'LOV_TRNFR_BLS', 9011, 'SPSS2210.CALL_FUNCTION', 'list dialog'),
    'DSP_CNTNRS': mp('PAGE', 'LOV_TRNFR_CNTNRS', 9012, 'SPSS2210.CALL_FUNCTION', 'list dialog'),
    'DSP_CHASIH': mp('PAGE', 'LOV_TRNFR_VEHICLS', 9013, 'SPSS2210.CALL_FUNCTION', 'list dialog'),
    'CHK_MANY_BLS_CNTNRS': mp('DA', 'TRNFR2REVIEW / ACCEPT_VYG EXECUTE-FUNCTION', P, 'SPSS2210.CHK_MANY_BLS_CNTNRS (private)',
                              'USR_CONFIRM -> confirm text'),
    'CHNG_VYG_STA': (None, None, None, None, 'DROPPED', 'used only by the hidden buttons MOVE2AGNT ... (no canvas)'),
    'CHK_VYG_DTLS_EXIST': (None, None, None, None, 'DROPPED', 'not called'),
    'PRINT_REPORT': (None, None, None, None, 'DROPPED', 'frame report printing (TMPLT) -> ARD link'),
})
PU_MAP['CHK_VYG_HAS_BL_DCLTN_ATCH'] = (None, None, None, None, 'DROPPED', 'its only call is commented out in CHK_USR_STAT')
DROP_PU = ('CHECK_TIMEOUT', 'MOUSE_CLICK', 'TOGGEL_WND', 'EXECUTE_FUNCTION', 'TERMINATE_FUN', 'CHECK_EDI_MSG_LOV',
           'CHECK_EDI_MSG_TIMER', 'CHECK_EDI_ROLE_ID', 'EDI_MSG_LOV', 'FOR_EDI_MSG', 'RETURN_MSG', 'TURN_MSG',
           'WHEN_TIMER_EXPIRED_MSG', 'CG$SPSS2210_GLOBALS', 'CGTE$CHECK_CONSTRAINT_VIO')

def item_targets():
    """Forms item -> page item / grid column, from the generator design data"""
    out = {}
    for x in G.HEADER_ITEMS + G.DUMMY_ITEMS:
        out.setdefault('SHPMTS_TRNFR_LETRS.' + x[1] if x[1] != 'VAR_CNTNR_MRK' else 'DUMMY.VAR_CNTNR_MRK', ('PAGE_ITEM', 'P2210_' + x[1], P))
    for h in G.HEADER_HIDDEN:
        if h[1] and h[1] != 'ROWID':
            out['SHPMTS_TRNFR_LETRS.' + h[0]] = ('PAGE_ITEM', 'P2210_' + h[0], P)
    for d, blk in ((G.DIALOGS[0], 'SHPMTS_TRNFR_MFSTS'), (G.DIALOGS[1], 'SHPMTS_TRNFR_ITEMS'), (G.DIALOGS[2], 'TRNFR_MTHDS')):
        for x in d['items']:
            out['%s.%s' % (blk, x[1])] = ('PAGE_ITEM', 'P%d_%s' % (d['page'], x[1]), d['page'])
        for h in d['hidden']:
            out.setdefault('%s.%s' % (blk, h[0]), ('PAGE_ITEM', 'P%d_%s' % (d['page'], h[0]), d['page']))
    for c in G.GRIDS[2]['cols']:
        out['SHPMTS_TRNFR_ITEMS_CNTNR.' + c[0]] = ('IG_COLUMN', 'SHPMTS_TRNFR_ITEMS_CNTNR column ' + c[0], P)
    return out
ITEMS = item_targets()
U = lambda s: html.unescape(html.unescape(s or ''))


def trig(name, block):
    m = MAP.get(('TRIGGER', name))
    if m:
        return ('TRIGGER', name) + m
    if block in FRAME:
        return ('TRIGGER', name, None, None, None, None, 'DROPPED', 'OLB frame trigger -> f345 page 0 / template')
    if name.endswith(('KEY-LISTVAL', 'KEY-F4', 'KEY-HELP', 'ON-ERROR', 'WHEN-BUTTON-PRESSED')) or name.startswith('FORM.'):
        why = ('constraint texts -> Text Messages + FORMS_APX.apex_error_handler' if 'ON-ERROR' in name else
               'Forms keyboard / LOV guard / help / frame (NIB) -> f345 page 0 and APEX built-ins')
        return ('TRIGGER', name, None, None, None, None, 'DROPPED', why)
    return ('TRIGGER', name, None, None, None, None, 'DROPPED', 'no business logic')


def rows():
    out = []
    for b in fm.findall(NS + 'Block'):
        bn = b.get('Name')
        out.append(('BLOCK', bn) + MAP.get(('BLOCK', bn), (None, None, None, None, 'DROPPED', '')))
        for it in b.findall(NS + 'Item'):
            n = '%s.%s' % (bn, it.get('Name'))
            if bn in FRAME:
                out.append(('ITEM', n, None, None, None, None, 'DROPPED', 'OLB frame item -> f345 page template / page 0'))
            elif n in ITEMS:
                c, nm, pg = ITEMS[n]
                out.append(('ITEM', n, c, nm, pg, None, 'MAPPED', ''))
            elif it.get('Name').endswith(('LOV_BUT', '2')) or it.get('Name') in ('LOV_BUT',):
                out.append(('ITEM', n, None, None, None, None, 'DROPPED', 'LOV / list button -> Popup LOV / grid'))
            elif it.get('Name') in ('RVIW_VSSL', 'MOVE2AGNT', 'MOV2CSTMS', 'BACK2AGNT', 'ACPT_VYG', 'TRNFR2DEST'):
                out.append(('ITEM', n, None, None, None, None, 'DROPPED', 'hidden button (no canvas)'))
            else:
                out.append(('ITEM', n, None, None, None, None, 'DROPPED', 'not displayed / key copied by the package'))
        for tr in b.findall(NS + 'Trigger'):
            out.append(trig('%s.%s' % (bn, tr.get('Name')), bn))
        for it in b.findall(NS + 'Item'):
            for tr in it.findall(NS + 'Trigger'):
                out.append(trig('%s.%s.%s' % (bn, it.get('Name'), tr.get('Name')), bn))
    for tr in fm.findall(NS + 'Trigger'):
        out.append(trig('FORM.' + tr.get('Name'), 'FORM'))
    for pu in fm.findall(NS + 'ProgramUnit'):
        n = pu.get('Name')
        m = PU_MAP.get(n)
        if m:
            out.append(('PROGRAM_UNIT', n) + m)
        elif n.startswith(('CGFK$QRY', 'CGFK$CHK')):
            out.append(('PROGRAM_UNIT', n, None, None, None, None, 'DROPPED', 'Designer FK look-up -> grid SQL / package checks'))
        else:
            out.append(('PROGRAM_UNIT', n, None, None, None, None, 'DROPPED',
                        'frame / Designer runtime unit (f345, FORMS_APX, page 0)' if n in DROP_PU or n.startswith('CG')
                        else 'not used'))
    for lv in fm.findall(NS + 'LOV'):
        out.append(('LOV', lv.get('Name'), None, None, None, None, 'DROPPED', 'Designer LOV -> shared LOVs LOV_SD_PORTS / LOV_VSSL_MFSTS'))
    for al in fm.findall(NS + 'Alert'):
        out.append(('ALERT', al.get('Name'), None, None, None, None, 'DROPPED', 'OLB alert -> FORMS_APX messages'))
    for p in fm.findall(NS + 'ModuleParameter'):
        n = p.get('Name')
        if n == 'P_VYG_OPRTN':
            out.append(('PARAMETER', n, 'APP_ITEM', 'P_VYG_OPRTN', None, None, 'MAPPED', 'new application item (navigation link)'))
        elif n in ('P_CURR_PORT_CD', 'P_PORT_TYPE', 'P_USER_TYPE', 'P_SHPG_AGNT_NBR'):
            out.append(('PARAMETER', n, 'APP_ITEM', 'V_USR_TYPE' if n == 'P_USER_TYPE' else n, None, None, 'MAPPED',
                        'application item of 203530'))
        else:
            out.append(('PARAMETER', n, None, None, None, None, 'DROPPED', 'frame parameter (f345 session state)'))
    return out


def sql_lit(v):
    return 'NULL' if v is None else ("'" + str(v).replace("'", "''") + "'")


def main():
    r = rows()
    stats = {}
    for x in r:
        stats[x[6]] = stats.get(x[6], 0) + 1
    summary = ', '.join('%s %d' % (k, v) for k, v in sorted(stats.items()))
    lines = ['-- =============================================================================',
             '-- SPSS2210 - migration registry rows (scripts/create_migration_registry.sql)',
             '-- Purpose : MIG_FORM_REGISTRY row for the form + one MIG_OBJECT_MAP row per Forms object',
             '--           (traceability matrix, analysis/SPSS2210/SPSS2210_apex_page_spec.md section 14)',
             '-- Form    : SPSS2210.fmb (رحلات نقل البضائع بين الجمارك البحرية والميناء الجاف)',
             '-- Author  : Claude Code', '-- Date    : 2026-12-01', '-- Version : 2.0 (step 03, package SPSS2210 version 002, phases 1 + 2)',
             '-- Generated by work/SPSS2210/step03/build_trace.py - %d objects: %s.' % (len(r), summary),
             '-- Phase 1 + phase 2 (side-menu functions) converted.',
             '-- app_id 203530 = the SPSS application built from f345. Re-runnable: deletes the form\'s rows first.',
             '-- NOT executed (CLAUDE.md 6.10).',
             '-- =============================================================================', 'SET DEFINE OFF', '',
             "DELETE FROM mig_object_map    WHERE form_name = 'SPSS2210';",
             "DELETE FROM mig_form_registry WHERE form_name = 'SPSS2210';", '',
             'INSERT INTO mig_form_registry', '    (form_name, forms_app, subsystem, app_id, page_from, page_to, page_alias,',
             '     package_name, complexity, status, owner, business_owner, notes)', 'VALUES',
             "    ('SPSS2210', 'SPSS', 'SPSS', 203530, 2210, 221004, 'SPSS2210',",
             "     'SPSS2210', 'COMPLEX', 'DESIGN', NULL, NULL,",
             "     'رحلات نقل البضائع (SHPMTS_TRNFR_LETRS + 4 tab blocks) - pages 2210, 221001-221004, 9011-9013; phases 1 + 2; "
             "package SPSS2210 002 not compiled');", '',
             'DECLARE',
             '    PROCEDURE m (p_type    VARCHAR2, p_name   VARCHAR2, p_comp  VARCHAR2, p_comp_name VARCHAR2,',
             '                 p_page    NUMBER,   p_member VARCHAR2, p_status VARCHAR2, p_notes   VARCHAR2)',
             '    IS', '    BEGIN', '        INSERT INTO mig_object_map',
             '            (form_name, forms_object_type, forms_object_name, apex_comp_type,',
             '             apex_comp_name, page_id, plsql_member, status, notes)',
             "        VALUES ('SPSS2210', p_type, p_name, p_comp, p_comp_name, p_page, p_member, p_status, p_notes);",
             '    END m;', 'BEGIN']
    for x in r:
        x = list(x)
        if x[6] == 'PHASE_2':
            x[6] = 'PLANNED'
        lines.append('    m(%s);' % ', '.join(sql_lit(v) for v in x))
    lines += ['END;', '/', '', 'COMMIT;', '']
    open(os.path.join(ROOT, 'registry', 'SPSS2210_registry.sql'), 'w', encoding='utf-8', newline='\n').write('\n'.join(lines))
    md = ['| # | Forms object | Type | APEX component | Page | Package member | Status | Notes |', '|---|---|---|---|---|---|---|---|']
    for i, x in enumerate(r, 1):
        if x[6] == 'DROPPED' and x[0] in ('ITEM', 'TRIGGER') and ('frame' in (x[7] or '') or 'guard' in (x[7] or '')):
            continue
        md.append('| %d | `%s` | %s | %s | %s | %s | %s | %s |' % (i, x[1], x[0], x[3] or '–', x[4] if x[4] is not None else '–',
                                                                  x[5] or '–', x[6], (x[7] or '').replace('|', '/')))
    md.append('')
    md.append('Totals: %d objects - %s (frame items / triggers / guards are listed only in registry/SPSS2210_registry.sql).'
              % (len(r), summary))
    open(os.path.join(ROOT, 'work', 'SPSS2210', 'step03', 'trace.md'), 'w', encoding='utf-8').write('\n'.join(md) + '\n')
    print('objects', len(r), stats)


if __name__ == '__main__':
    main()
