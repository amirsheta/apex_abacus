# -*- coding: utf-8 -*-
"""
gen_apex_spss2110.py - step 04: APEX 21.2 component export of SPSS2110 (wwv_flow_api) into application 203530
(SPSS, built from f345), f345 reference standard (CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md).
Phases 1 and 2 (user decision 2026-11-29, inventory 15 #2; phase 2 added 2026-11-30: penalty / excess-BL
functions, display lists = dialog pages 9002 - 9005, module calls and reports through SPSS2110.CALL_FUNCTION). Cloned from scripts/gen_apex_spss1600.py (Form region +
editable grid with PL/SQL row DML, helpers, search page, "type a key to query it"); date picker / decimal items from
gen_apex_spss1900.py; functions (Page Functions list, SUPPORT_ENTRY dialog 9001) as gen_apex_impr1110.py.

Design: analysis/SPSS2110/SPSS2110_apex_page_spec.md. The design data is in this file (APP_ITEMS, LOVS, MESSAGES, ITEMS,
HIDDEN, VALIDATIONS, GRIDS, PROCESSES, DAS, FUNCTIONS, SEARCH_SQL): change it here, re-run, and keep the spec in step
(work/SPSS2110/step03/build_spec.py, build_trace.py).

Reads
  apex/Reference/f345.sql             template ids, existing ids / items / LOVs (checks)
  apex/SUPPORT_ENTRY, apex/SPSS*/f345_*.sql   the other component exports of application 203530 (LOV names, items)
  apex/*/f345_*.sql                   every component export (id clashes)
  plsql/SPSS2110/spss2110_spec.sql    members of package SPSS2110 (checks)
Writes
  apex/SPSS2110/f345_spss2110.sql     component export, REVIEW BEFORE IMPORT (4 placeholders); imported only through
                                      the full application apex/f203530_full.sql (user rule 2026-11-29: no per-page
                                      import file)
  work/SPSS2110/step04/uncertain.json parameters f345 does not show (import_notes.md)

Usage (from forms_to_apex_toolkit):  python3 -I scripts/gen_apex_spss2110.py
"""
import os, re, sys, json, glob

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, 'scripts'))
import number_only      # Number Field items: CSS class number_only + one page-load handler on page 0
import functions_drawer # the FUNCS region is on page 0, never on a form page
import item_icons       # Post Text icon next to every entry item
import items_to_submit  # every page item a query / LOV / FOS call reads is in its Items to Submit
import never_process   # no disabled (condition Never) page process (user request 2026-11-30)
import tabs_container   # child regions of a Tabs Container in its slot Tabs (user request 2026-11-30)
import ig_column_action # a DA action with grid columns is the native Execute Server-side Code (user report 2026-11-30)
import ig_sort         # IG source query without ORDER BY: report column sorting (user request 2026-11-30)
import ig_popup_lov    # grid Popup LOV: column Static ID = name, settable value targets (user 2026-12-03, rule 4c.3i)
import static_ids      # no '$' in a Static ID (user report 2026-12-03, rule 4c.3i)
import region_display_selector  # 2+ detail blocks -> Region Display Selector unless a Forms tab canvas (rule 4c.3g)
import client_condition  # an item in an item-type client-side condition has a default value (user rule 2026-11-26)
import search_page      # a search page <page>01 shows every row on opening (user request 2026-11-26)
import readonly_text   # database items: readonly Text Field, never Display Only (sent on submit)
import lov_apx          # shared LOVs: function body returning SQL, code in LOV_APX (CLAUDE.md 4d)
import cic_amsg         # Des$Form_errors.MSGGETTEXT texts of the library CIC_AMSG (user review 2026-11-29)
import forms_apx_helpers
import parameter_names

REF = os.path.join(ROOT, 'apex', 'Reference', 'f345.sql')
PKG = os.path.join(ROOT, 'plsql', 'SPSS2110', 'spss2110_spec.sql')
OUT = os.path.join(ROOT, 'apex', 'SPSS2110', 'f345_spss2110.sql')
ALL_EXPORTS = sorted(f for f in glob.glob(os.path.join(ROOT, 'apex', '*', 'f345_*.sql'))
                     if os.sep + 'SPSS2110' + os.sep not in f and os.sep + 'Reference' + os.sep not in f)
OTHER_EXPORTS = [f for f in ALL_EXPORTS if os.sep + 'SUPPORT_ENTRY' + os.sep in f or os.sep + 'apex' + os.sep + 'SPSS' in f]
DATE, STAMP = '2026-12-03', '20261203000000'
FORM = 'SPSS2110'
PG, PG_SEARCH = 2110, 211001
PI = 'P2110_'
SHARED_BASE = 82110                # SPSS forms: 8 + form number
PAGE_GROUP_SPSS = '8110000000010'  # created by the SPSS1100 export, reused here
TITLE = 'المانفيست'

F345 = dict(
    UI='11622010846008869795', PAGE_MAIN='11622270914969205733', REGION_HERO='11621859120066869682',
    REGION_FORM='11621909206693869707', REGION_GRID='11621913486616869708', REGION_TABS='11621923018393869712',
    LABEL_REQ='11621984380233869750', LABEL_OPT='11621983529556869749',
    BUTTON='11621986167597869752', P0_ACTIONS='73488102084440079322', BLANK='11621859120066869682')
ITEM_OPTS = '#DEFAULT#:t-Form-fieldContainer--stretchInputs'
HIJRI_PLACEHOLDER = 'placeholder="%s"' % 'سنة-شهر-يوم'   # FORMS_APX.HIJRI_DATE_FORMAT default YYYY-MM-MI
HIJRI_MASK = '&P2110_HIJRI_DATE_FORMAT.'
DATE_MASK = '&GREGORIAN_DATE_FORMAT.'                 # rule 3m: one application-wide format
# set by EXECUTE-FUNCTION (EXEC_FUNS) and read after the redirect (ITEM_IS_READ_ONLY / ADJ_FUNS): Per Session, cleared by
# EXECUTE-QUERY / POST-UPDATE, by the search link (clear cache 2110) and by the screen entry reset (review 2026-12-10)
LOCK_ATTRIBUTES = 'readonly tabindex="-1" style="pointer-events:none"'   # CLAUDE.md 3a / 3l
PER_SESSION = {'CHOSEN_FUN', 'CHANGE_ACTIVITY'}

# ============================================================================= design data (spec sections 4-10)
# application items created by this export (none of them is in 203530 yet - spec 13): the SUPPORT_ENTRY globals
# (page 9001 writes them; in 202530 the IMPR1110 export creates them) and the menu / login parameters (user decision
# 2026-11-29, inventory 15 #1)
APP_ITEMS = [
    ('G_PORT_CD', ':GLOBAL.PORT_CD of SUPPORT_ENTRY (page 9001 writes it; DB_JOURNAL.JOURNALING_ON)'),
    ('G_SUPP_TITLE_CD', ':GLOBAL.SUPP_TITLE_CD of SUPPORT_ENTRY (page 9001)'),
    ('G_LETTER_NBR', ':GLOBAL.LETTER_NBR of SUPPORT_ENTRY (page 9001; EXEC_FUNS SUP_CHNG_UNLD_DT / DPTR_DT / RETURN)'),
    ('G_LETTER_DT', ':GLOBAL.LETTER_DT of SUPPORT_ENTRY (page 9001, Hijri text)'),
    ('P_MFST_TYPE', ':PARAMETER.P_MFST_TYPE (manifest type of the menu entry; set by the navigation link)'),
    ('P_TRNFRD_MFST', ':PARAMETER.P_TRNFRD_MFST (transferred land manifest; set by the navigation link)'),
    ('P_SHPG_AGNT_NBR', ':PARAMETER.P_SHPG_AGNT_NBR (agent of a shipping-agent user, V_USR_TYPE 3; set at login - TODO)'),
    ('P_JOB_ID', ':PARAMETER.P_JOB_ID (job of the user; set at login - TODO)'),
]
RECORD = ':P0_PAGE_PK IS NOT NULL'
# Tabs Container: Static IDs without '$' (the Forms canvas names CG$TAB_1 / CG$M_TAB_1 / CG$TAB_PAGE_n are in the comments):
# the template puts the Static ID in the HTML id and the tabs widget selects by it - a '$' is not valid in a jQuery id
# selector. Template options as the real 21.2 export f202604 (D2210_TABS, without js-useLocalStorage: Forms opens on the
# first tab). Review 2026-12-03, user report "tabs not work".
TABS_OPTIONS = '#DEFAULT#:t-TabsRegion-mod--simple'
R_FORM, R_TABS, R_MTABS = '2110:plug:VSSL_MFSTS', '2110:plug:CG$TAB_1', '2110:plug:CG$M_TAB_1'
R_TAB1, R_TAB2, R_TAB3 = '2110:plug:CG$TAB_PAGE_1', '2110:plug:CG$TAB_PAGE_2', '2110:plug:CG$TAB_PAGE_3'
R_FRAMES, R_PSNGR, R_ROUTES, R_PCS = ('2110:plug:MFST_FRAMES', '2110:plug:VSSL_PSNGR_STATS', '2110:plug:MFST_ROUTES',
                                      '2110:plug:MFST_PCS')

def ro(item):
    """read-only condition of a header item: SPSS2110.ITEM_IS_READ_ONLY (spec 4.1)"""
    return ("SPSS2110.ITEM_IS_READ_ONLY(P_ITEM_NAME => '%s', P_PAGE_PK => :P0_PAGE_PK, "
            "P_HEADER_LOCKED => :P2110_HEADER_LOCKED, P_CHOSEN_FUN => :P2110_CHOSEN_FUN, "
            "P_CHANGE_ACTIVITY => :P2110_CHANGE_ACTIVITY, P_MFST_TYPE => :P2110_MFST_TYPE, "
            "P_EDI_ACCOUNT_ID => :P2110_EDI_ACCOUNT_ID, P_CURR_PORT_CD => :P_CURR_PORT_CD, V_USR_TYPE => :V_USR_TYPE)" % item)

EXPORT_TYPES = ':P2110_MFST_TYPE IN (2, 3, 5)'
TRANSFERRED = ':P2110_MFST_TYPE IN (1, 2) AND :P_TRNFRD_MFST IS NOT NULL'
# items in canvas order: region, name, column, type, label, data type, newline, span, extra
# labels = the Forms prompts without the tatweel padding; DB items the user cannot type in are readonly Text Fields
# (readonly_text.fix turns a Display Only item with a column into one)
ITEMS = [
    (R_FORM, 'PORT_CD', 'PORT_CD', 'NATIVE_POPUP_LOV', 'جمرك التسجيل', 'NUMBER', True, 2,
     dict(req=True, lov='LOV_SD_PORTS', maxlen=4, read_only=ro('PORT_CD'),
          src='VSSL_MFSTS.PORT_CD (CGSO$CHAR_ARB Required, Update Allowed = false, LOV CGFK$VSSL_MFSTS_PORT_CD / button '
              'PORT_CD2; enterable only in ports 99 / 34 - WHEN-NEW-FORM-INSTANCE)')),
    (R_FORM, 'PORT_NAME', None, 'NATIVE_DISPLAY_ONLY', 'اسم الميناء', None, False, 3,
     dict(src='VSSL_MFSTS.PORT_NAME (non-database CGSO$CHAR_ARB_DO; POST-QUERY / PORT_CD.WHEN-VALIDATE-ITEM / SET_DFLTS)')),
    (R_FORM, 'MFST_TYPE', 'MFST_TYPE', 'NATIVE_DISPLAY_ONLY', 'نوع المانفيست', 'NUMBER', False, 3,
     dict(lov='LOV_MFST_TYPES', send=True, default='1',
          src='VSSL_MFSTS.MFST_TYPE (List Item CGSO$CHAR_ARB_DO, CG_REF_CODES MFST_TYPES, Initial Value 1; SET_DFLTS := '
              ':PARAMETER.P_MFST_TYPE, whose Initial Value is 1 too)')),
    (R_FORM, 'MFST_NBR', 'MFST_NBR', 'NATIVE_POPUP_LOV', 'رقم المانفيست', 'NUMBER', False, 2,
     dict(maxlen=7, read_only=RECORD, lov='SPSS2110_MANIFEST_NUMBERS', cascade='P2110_PORT_CD', outputs='MFST_DT:P2110_MFST_DT',
          src='VSSL_MFSTS.MFST_NBR (CGSO$NUMBER, Update Allowed = false: read-only when a record is open; KEY-NEXT-ITEM / '
              'KEY-LISTVAL / LOV button MFST_LOV_BUT -> CALL_MFSTS_LOV -> LOV form LOV_VSSL_MFSTS = Popup LOV on the column '
              '(user decision 2026-12-02): the number repeats every year, so no manual entry (a typed number opens the list '
              'searched by it), :GLOBAL.MFST_DT = Additional Output, cascading parent PORT_CD; empty on a new manifest, '
              'which gets SEA_SHPMT.GET_NEXT_MFST_NBR in PRE-INSERT)')),
    (R_FORM, 'MFST_YEAR', 'MFST_YEAR', 'NATIVE_DISPLAY_ONLY', 'لسنة', 'NUMBER', False, 2,
     dict(send=True, src='VSSL_MFSTS.MFST_YEAR (CGSO$CHAR_ARB_DO Required; SET_DFLTS)')),
    (R_FORM, 'MFST_DT', 'MFST_DT', 'NATIVE_TEXT_FIELD', 'تاريخ المانفيست', 'DATE', True, 2,
     dict(req=True, mask=HIJRI_MASK, maxlen=10, tag=LOCK_ATTRIBUTES,
          src='VSSL_MFSTS.MFST_DT (CGSO$HDATE_ARB_DO Required, Hijri, inherited Enabled = false, never enabled: locked, '
              'no calendar - filled by SET_DFLTS := today and by the MFST_NBR Popup LOV output; review 2026-12-10)')),
    (R_FORM, 'MFST_G_DT', None, 'NATIVE_DISPLAY_ONLY', 'بالميلادي', None, False, 2,
     dict(mask=DATE_MASK, src='VSSL_MFSTS.MFST_G_DT (non-database CGSO$GDATE_ARB_DO, mask DD-MM-RRRR = '
              '&GREGORIAN_DATE_FORMAT.; MFST_DT.POST-CHANGE HIJDATE.TO_GREG)')),
    (R_FORM, 'SHPG_AGNT_NBR', 'SHPG_AGNT_NBR', 'NATIVE_POPUP_LOV', 'الوكيل الملاحي', 'NUMBER', False, 2,
     dict(req=True, lov='LOV_SHPG_AGNTS', maxlen=5, read_only=ro('SHPG_AGNT_NBR'),
          src='VSSL_MFSTS.SHPG_AGNT_NBR (CGSO$NUMBER Required; KEY-LISTVAL / button SHPG_AGNT_NBR2 -> PU CALL_AGNTS_LOV, '
              'LOV form LOV_SHPG_AGNTS agent type 9 status 2)')),
    (R_FORM, 'AGNT_ARBC_NAME', None, 'NATIVE_DISPLAY_ONLY', 'اسم الوكيل', None, False, 4,
     dict(src='VSSL_MFSTS.AGNT_ARBC_NAME (non-database; POST-QUERY / SHPG_AGNT_NBR.WHEN-VALIDATE-ITEM)')),
    (R_FORM, 'MFST_STG_CD', 'MFST_STG_CD', 'NATIVE_DISPLAY_ONLY', 'حالة المانفيست', 'NUMBER', True, 4,
     dict(lov='LOV_MFST_STATUS', send=True, default='1',
          src='VSSL_MFSTS.MFST_STG_CD (List Item CGSO$CHAR_ARB_DO Required, CG_REF_CODES MFST_STATUS, Initial Value 1; changed '
              'by the functions CHNG_MFST_STG)')),
    # tab page CG$TAB_PAGE_1 وسيلة النقـل
    (R_TAB1, 'SHIP_CD', 'SHIP_CD', 'NATIVE_POPUP_LOV', '&P2110_SHIP_CD_LABEL.', 'NUMBER', True, 2,
     dict(req=True, lov='LOV_SHIPS', maxlen=11, read_only=ro('SHIP_CD'),
          src='VSSL_MFSTS.SHIP_CD (CGSO$CHAR_ARB Required; KEY-LISTVAL / SHIPS_LOV_BUT -> PU CALL_SHIPS_LOV, LOV form '
              'LOV_SHIPS; prompt وسيلة النقل for a transferred manifest)')),
    (R_TAB1, 'VSSL_ARBC_NAME2', None, 'NATIVE_DISPLAY_ONLY', 'اسم الباخرة', None, False, 4,
     dict(src='VSSL_MFSTS.VSSL_ARBC_NAME2 (non-database; CGFK$QRY_VSSL_MFSTS_VM_SHP_FK / DSP_SHIP_DATA)')),
    (R_TAB1, 'SHP_VSSL_ENG_NAME', None, 'NATIVE_DISPLAY_ONLY', 'اسم الباخرة انجليزي', None, False, 3,
     dict(src='VSSL_MFSTS.SHP_VSSL_ENG_NAME (non-database CGSO$CHAR_EN_DO)')),
    (R_TAB1, 'SHP_NTLY_CTRY_CD', None, 'NATIVE_DISPLAY_ONLY', 'جنسيتها', None, False, 1,
     dict(src='VSSL_MFSTS.SHP_NTLY_CTRY_CD (non-database; ship nationality)')),
    (R_TAB1, 'CRTY_ARBC_NAME', None, 'NATIVE_DISPLAY_ONLY', 'اسم الدولة', None, False, 2,
     dict(src='VSSL_MFSTS.CRTY_ARBC_NAME (non-database)')),
    (R_TAB1, 'TRNFR_SRCE_PORT_CD', 'TRNFR_SRCE_PORT_CD', 'NATIVE_POPUP_LOV', '&P2110_TRNFR_LABEL.', 'NUMBER', True, 2,
     dict(lov='LOV_SD_PORTS', maxlen=4, read_only=ro('TRNFR_SRCE_PORT_CD'), display_when=TRANSFERRED,
          src='VSSL_MFSTS.TRNFR_SRCE_PORT_CD (CGSO$NUMBER; KEY-LISTVAL -> LOV form PORTS_LOV; visible for a transferred '
              'manifest only; prompt صادرالى جمرك for type 2)')),
    (R_TAB1, 'TRNFR_PORT_NAME', None, 'NATIVE_DISPLAY_ONLY', 'اسم الجمرك', None, False, 4,
     dict(display_when=TRANSFERRED, src='VSSL_MFSTS.TRNFR_PORT_NAME (non-database; CGFK$QRY_VSSL_MFSTS_VM_SDP_FK2)')),
    (R_TAB1, 'ARRVL_DT', 'ARRVL_DT', 'NATIVE_TEXT_FIELD', 'تاريخ الوصول', 'DATE', True, 2,
     dict(hijri=True, mask=HIJRI_MASK, maxlen=10, read_only=ro('ARRVL_DT'),
          src='VSSL_MFSTS.ARRVL_DT (CGSO$HDATE_ARB, Hijri; required for types 1 / 3 by the validation)')),
    (R_TAB1, 'UNLD_DT', 'UNLD_DT', 'NATIVE_TEXT_FIELD', 'تاريخ التفريغ', 'DATE', False, 2,
     dict(hijri=True, mask=HIJRI_MASK, maxlen=10, read_only=ro('UNLD_DT'), display_when=':P2110_MFST_TYPE NOT IN (2, 3, 5)',
          src='VSSL_MFSTS.UNLD_DT (CGSO$HDATE_ARB, Hijri; hidden for export manifests - WHEN-NEW-FORM-INSTANCE)')),
    (R_TAB1, 'DPTR_DT', 'DPTR_DT', 'NATIVE_TEXT_FIELD', '&P2110_DPTR_DT_LABEL.', 'DATE', False, 2,
     dict(hijri=True, mask=HIJRI_MASK, maxlen=10, read_only=ro('DPTR_DT'), display_when=EXPORT_TYPES,
          src='VSSL_MFSTS.DPTR_DT (CGSO$HDATE_ARB, Hijri; visible for export manifests; prompt تاريخ التحميل for type 5, '
              'تاريخ المغادرة for a transferred manifest)')),
    (R_TAB1, 'UNLD_TIME', 'UNLD_TIME', 'NATIVE_DISPLAY_ONLY', 'وقت التفريغ', 'DATE', False, 3,
     dict(send=True, mask='&GREGORIAN_DATETIME_FORMAT.',
          display_when=":P2110_CNTNR_TIME = '1' AND :P2110_MFST_TYPE = 1",
          src='VSSL_MFSTS.UNLD_TIME (CGSO$GDATE_ARB, Insert / Update Allowed = false; visible when CNTNR_TIME = 1 for import)')),
    (R_TAB1, 'VYG_NBR', 'VYG_NBR', 'NATIVE_TEXT_FIELD', '&P2110_VYG_NBR_LABEL.', 'VARCHAR2', True, 2,
     dict(req=True, maxlen=15, read_only=ro('VYG_NBR'),
          src='VSSL_MFSTS.VYG_NBR (CGSO$CHAR_ARB Required, 15 characters; prompt رقم اللوحة for a transferred manifest)')),
    (R_TAB1, 'TOT_PSNGRS', 'TOT_PSNGRS', 'NATIVE_NUMBER_FIELD', 'عدد الركاب', 'NUMBER', False, 2,
     dict(maxlen=6, read_only=ro('TOT_PSNGRS'), display_when=":P2110_ALLOW_PSNGRS <> 'N'",
          src='VSSL_MFSTS.TOT_PSNGRS (CGSO$NUMBER; visible when SC_PORT_SETTING ALLOW_PSNGRS <> N)')),
    (R_TAB1, 'MFST_RMRKS', 'MFST_RMRKS', 'NATIVE_TEXT_FIELD', 'ملاحظات', 'VARCHAR2', False, 6,
     dict(maxlen=80, read_only=ro('MFST_RMRKS'), src='VSSL_MFSTS.MFST_RMRKS (CGSO$CHAR_ARB, 80 characters)')),
    # tab page CG$TAB_PAGE_2 البترول (oil manifest only)
    (R_TAB2, 'AGNT_MFST_NBR', 'AGNT_MFST_NBR', 'NATIVE_TEXT_FIELD', 'رقم مانفيست الوكيل', 'VARCHAR2', True, 2,
     dict(maxlen=10, read_only=ro('AGNT_MFST_NBR'), src='VSSL_MFSTS.AGNT_MFST_NBR (CGSO$CHAR_ARB, 10 characters)')),
    (R_TAB2, 'AGNT_MFST_DT', 'AGNT_MFST_DT', 'NATIVE_DATE_PICKER_JET', 'تاريخه', 'DATE', False, 2,
     dict(mask=DATE_MASK, read_only=ro('AGNT_MFST_DT'),
          src='VSSL_MFSTS.AGNT_MFST_DT (CGSO$GDATE_ARB, Gregorian; KEY-LISTVAL / KEY-F4 calendar)')),
    (R_TAB2, 'CAPTAIN_ARBC_NAME', 'CAPTAIN_ARBC_NAME', 'NATIVE_TEXT_FIELD', 'اسم القبطان / عربي', 'VARCHAR2', True, 4,
     dict(maxlen=50, read_only=ro('CAPTAIN_ARBC_NAME'), src='VSSL_MFSTS.CAPTAIN_ARBC_NAME (CGSO$CHAR_ARB, 50 characters)')),
    (R_TAB2, 'CAPTAIN_ENG_NAME', 'CAPTAIN_ENG_NAME', 'NATIVE_TEXT_FIELD', 'انجليزي', 'VARCHAR2', False, 4,
     dict(maxlen=50, read_only=ro('CAPTAIN_ENG_NAME'), src='VSSL_MFSTS.CAPTAIN_ENG_NAME (CGSO$CHAR_EN, 50 characters)')),
    (R_TAB2, 'TANKER_OWNER_ARBC_NAME', None, 'NATIVE_DISPLAY_ONLY', 'مالك الناقلة / عربي', None, True, 4,
     dict(src='VSSL_MFSTS.SHP_TANKER_OWNER_ARBC_NAME (non-database; ship data; page item without the SHP_ look-up prefix: P2110_SHP_... is 32 bytes > 30)')),
    (R_TAB2, 'TANKER_OWNER_ENG_NAME', None, 'NATIVE_DISPLAY_ONLY', 'انجليزي', None, False, 4,
     dict(src='VSSL_MFSTS.SHP_TANKER_OWNER_ENG_NAME (non-database; ship data; page item without the SHP_ look-up prefix: P2110_SHP_... is 32 bytes > 30)')),
    (R_TAB2, 'TANKER_GROSS_WT', 'TANKER_GROSS_WT', 'NATIVE_NUMBER_FIELD', 'وزن الناقلة / قائم (طن)', 'NUMBER', True, 3,
     dict(maxlen=14, decimal=True, read_only=ro('TANKER_GROSS_WT'),
          src='VSSL_MFSTS.TANKER_GROSS_WT (CGSO$NUMBER, 14; required for oil: WHEN-VALIDATE-ITEM 18-135; label TON_LABEL طن)')),
    (R_TAB2, 'TANKER_NET_WT', 'TANKER_NET_WT', 'NATIVE_NUMBER_FIELD', 'صافي (طن)', 'NUMBER', False, 3,
     dict(maxlen=14, decimal=True, read_only=ro('TANKER_NET_WT'),
          src='VSSL_MFSTS.TANKER_NET_WT (CGSO$NUMBER, 14; 18-140 / 18-145; label LABEL_G_TON طن)')),
    # tab page CG$TAB_PAGE_3 بيانات التبادل الإلكتروني (EDI manifests only)
    (R_TAB3, 'TRANSMISSION_LOC', None, 'NATIVE_DISPLAY_ONLY', 'جهة إدخال المانفيست', None, True, 6,
     dict(src='VSSL_MFSTS.TRANSMISSION_LOC (non-database; POST-QUERY from ACTIVITY_TRANSACTIONS 18-1-1)')),
    (R_TAB3, 'EDI_ACCOUNT_ID', 'EDI_ACCOUNT_ID', 'NATIVE_DISPLAY_ONLY', 'رمز مستخدم التبادل الإلكتروني', 'VARCHAR2', True, 3,
     dict(send=True, src='VSSL_MFSTS.EDI_ACCOUNT_ID (CGSO$CHAR_ARB_DO, column usage SEL)')),
    (R_TAB3, 'EDI_DOC_REF_NBR', 'EDI_DOC_REF_NBR', 'NATIVE_DISPLAY_ONLY', 'الرقم المرجعي للتبادل الإلكتروني للمانفيست', 'VARCHAR2', False, 3,
     dict(send=True, src='VSSL_MFSTS.EDI_DOC_REF_NBR (CGSO$CHAR_ARB_DO, column usage SEL)')),
    (R_TAB3, 'EDI_STA_CD', None, 'NATIVE_DISPLAY_ONLY', 'حالة التبادل الإلكتروني للمانفيست', None, True, 6,
     dict(lov='LOV_EDI_STAUS_CODES', send=True,
          src='VSSL_MFSTS.EDI_STA_CD (non-database List Item, CG_REF_CODES EDI_STAUS_CODES; POST-QUERY / POST-DATABASE-COMMIT)')),
]
# not displayed: name, column, data type, value protected, default, source
HIDDEN = [
    ('ROW_ID', 'ROWID', 'ROWID', 'Y', None, 'VSSL_MFSTS ROWID (Form region primary key, = P0_PAGE_PK)'),
    ('VSSL_ARBC_NAME', 'VSSL_ARBC_NAME', 'VARCHAR2', 'N', None,
     'VSSL_MFSTS.VSSL_ARBC_NAME (not displayed database item; DSP_SHIP_DATA copies the ship name)'),
    ('DEST_PORT_CD', 'DEST_PORT_CD', 'VARCHAR2', 'Y', None, 'VSSL_MFSTS.DEST_PORT_CD (not displayed database item)'),
    ('HEADER_LOCKED', None, None, 'Y', 'N', 'VSSL_MFSTS.WHEN-NEW-RECORD-INSTANCE MAKE_BLOCK_QUERY_ONLY (SPSS2110.HEADER_IS_LOCKED)'),
    ('MFST_FRAMES_LOCKED', None, None, 'Y', 'N', 'MFST_FRAMES.WHEN-NEW-RECORD-INSTANCE (SPSS2110.DETAIL_IS_LOCKED)'),
    ('VSSL_PSNGR_STATS_LOCKED', None, None, 'Y', 'N', 'VSSL_PSNGR_STATS.WHEN-NEW-RECORD-INSTANCE (DETAIL_IS_LOCKED)'),
    ('MFST_ROUTES_LOCKED', None, None, 'Y', 'N', 'MFST_ROUTES.WHEN-NEW-RECORD-INSTANCE (DETAIL_IS_LOCKED)'),
    ('MFST_PCS_LOCKED', None, None, 'Y', 'N', 'MFST_PCS.WHEN-NEW-RECORD-INSTANCE (DETAIL_IS_LOCKED)'),
    ('CHOSEN_FUN', None, None, 'Y', None, 'VSSL_MFSTS.CHOSEN_FUN (non-database CGSO$CHAR_MD; support function waiting for SAVE)'),
    ('CHANGE_ACTIVITY', None, None, 'Y', None,
     ':GLOBAL.ADD_UNLD_CHNG_ACTVTY / ADD_DPTR_CHNG_ACTVTY (UNLD / DPTR: CD25_CRCT_UNLD_DT / UPDT_DPTR_DT waiting for SAVE)'),
    ('FUNCTION_CODE', None, None, 'N', None, 'function being executed (Set Value by the function DAs; process EXECUTE-FUNCTION)'),
    ('FUNCTION_PENDING', None, None, 'N', None, 'function waiting for the SUPPORT_ENTRY dialog (SUP_CHNG_UNLD_DT / DPTR_DT / RETURN)'),
    ('SUPPORT_URL', None, None, 'N', None, 'URL of dialog page 9001 SUPPORT_ENTRY (FOS SUPPORT_ENTRY.OPEN_DIALOG; set by Ajax)'),
    ('FRAME_AGNT_NBR', None, None, 'N', None,
     ':MFST_FRAMES.SHPG_AGNT_NBR of the current record when CURR_BLOCK = MFST_FRAMES: agent row selected in the contents '
     'grid (DA MFST_FRAMES SELECTION CHANGE; ACCPT_EXCESS_BLS, APPROVE_EXCESS_BLS, CD40 / CD45 lists)'),
    ('CALL_URL', None, None, 'N', None, 'URL of a display list / module page / ARD report (FOS SPSS2110.CALL_FUNCTION; set by Ajax)'),
    ('CALL_TARGET', None, None, 'N', None, 'REDIRECT (page or dialog) or _blank (report) for P2110_CALL_URL (FOS SPSS2110.CALL_FUNCTION)'),
    ('ADJ_FUNS', None, None, 'Y', None, 'f345 Page Functions filter (PU ADJ_FUNS, comma list of SYS_OS_FILE_NAME)'),
    ('MODULE_ID', None, None, 'Y', None, 'f345 Page Functions: P<page>_MODULE_ID'),
    ('HERO_TITLE', None, None, 'Y', None, 'f345 hero title (FORMS_APX.HEADER_TITLE)'),
    ('HIJRI_DATE_FORMAT', None, None, 'Y', None, 'format mask of the Hijri items = FORMS_APX.HIJRI_DATE_FORMAT (computation)'),
    ('ALLOW_PSNGRS', None, None, 'Y', 'N', 'SC_PORT_SETTING ALLOW_PSNGRS (WHEN-NEW-FORM-INSTANCE)'),
    ('MFST_DT_CHK_DAYS', None, None, 'Y', None, ':PARAMETER.MFST_DT_CHK_DAYS (SC_PORT_SETTING, default 15)'),
    ('EDI_START_DATE', None, None, 'Y', None, ':GLOBAL.VAR_EDI_START_DATE (SC_PORT_SETTING EDI_START_DATE, object 999)'),
    ('CNTNR_TIME', None, None, 'Y', None, 'GNRL.GET_CUSTOMS_SETTING CNTNR_TIME (UNLD_TIME visible)'),
    ('SHIP_TYPE', None, None, 'Y', None, 'PU CALL_SHIPS_LOV P_SHIP_TYPE (2 oil, 5 transferred) - LOV_SHIPS'),
    ('SHIP_CD_LABEL', None, None, 'Y', None, 'SHIP_CD prompt (SET_ITEM_PROPERTY PROMPT_TEXT, WHEN-NEW-FORM-INSTANCE)'),
    ('VYG_NBR_LABEL', None, None, 'Y', None, 'VYG_NBR prompt (WHEN-NEW-FORM-INSTANCE)'),
    ('DPTR_DT_LABEL', None, None, 'Y', None, 'DPTR_DT prompt (WHEN-NEW-FORM-INSTANCE)'),
    ('TRNFR_LABEL', None, None, 'Y', None, 'TRNFR_SRCE_PORT_CD prompt (WHEN-NEW-FORM-INSTANCE)'),
    ('CONFIRM_372', None, None, 'Y', None,
     "text of STR.DISPARBMSG(18,372,'CONFIRM') of UPDT_MFST_HDR / CHNG_ALL_MFST_DATA (computation FORMS_APX.ARABIC_MESSAGE)"),
]
URL_ITEMS = ('MODULE_ID',)
LOVS = [   # name, LOV_APX call, list columns (None = Select List / Display Only), source - new in application 203530
    ('SPSS2110_MANIFEST_NUMBERS', lov_apx.call('LOV_MANIFEST_NUMBERS', P_PORT_ITEM='P2110_PORT_CD',
                                               P_MFST_TYPE_ITEM='P2110_MFST_TYPE'),
     [('D', 'رقم المانفيست', 'NUMBER'), ('MFST_YEAR', 'لسنة', 'NUMBER'), ('MFST_DT', 'تاريخ المانفيست', 'VARCHAR2'),
      ('VSSL_ARBC_NAME', 'اسم الباخرة', 'VARCHAR2'), ('VYG_NBR', 'رقم الرحلة', 'VARCHAR2'), ('ARRVL_DT', 'تاريخ الوصول', 'VARCHAR2')],
     'MFST_NBR.KEY-LISTVAL / MFST_LOV_BUT -> PU CALL_MFSTS_LOV -> LOV form LOV_VSSL_MFSTS (:GLOBAL.MFST_NBR / MFST_DT; '
     'the SPSS3120 function bound to the items of page 2110; R = the number, review 2026-12-03, user decision 2026-12-02)'),
    ('LOV_SHPG_AGNTS', lov_apx.call('LOV_SHPG_AGNTS'),
     [('D', 'رقم الوكيل', 'NUMBER'), ('AGNT_ARBC_NAME', 'اسم الوكيل', 'VARCHAR2')],
     'PU CALL_AGNTS_LOV -> LOV form LOV_SHPG_AGNTS (P_AGENT_TYPE 9, P_AGENT_STATUS 2)'),
    ('LOV_SHIPS', lov_apx.call('LOV_SHIPS', P_PORT_ITEM='P2110_PORT_CD', P_SHIP_TYPE_ITEM='P2110_SHIP_TYPE'),
     [('D', 'رقم الباخرة', 'NUMBER'), ('VSSL_ARBC_NAME', 'اسم الباخرة', 'VARCHAR2'), ('NTLY_CTRY_CD', 'الجنسية', 'NUMBER'),
      ('TANKER_OWNER_ARBC_NAME', 'المالك', 'VARCHAR2')],
     'PU CALL_SHIPS_LOV -> LOV form LOV_SHIPS (P_PORT_CD, P_SHIP_TYPE, P_STATUS 1)'),
    ('LOV_SEA_FRGN_PORTS', lov_apx.call('SEA_FOREIGN_PORTS', P_COUNTRY_ITEM='CTRY_CD'),
     [('D', 'رمز الميناء', 'VARCHAR2'), ('PORT_ENG_NAME', 'اسم الميناء', 'VARCHAR2'), ('PORT_ARBC_NAME', 'الاسم العربي', 'VARCHAR2'),
      ('CTRY_CD', 'الدولة', 'NUMBER')],
     'PU CALL_FRGN_PORTS_LOV -> LOV form LOV_SEA_FRGN_PORTS (country of the row, sea ports, status 1)'),
    ('LOV_PORT_CONTRACTORS', lov_apx.call('LOV_PORT_CONTRACTORS', P_PORT_ITEM='P_CURR_PORT_CD'),
     [('D', 'رمز المتعهد', 'VARCHAR2'), ('PORT_CNTRCTR_ANAME', 'اسم الشركة المتعهدة', 'VARCHAR2')],
     'MFST_PCS.PORT_CNTRCTR_CD.KEY-LISTVAL -> LOV form LOV_PORT_CONTRACTORS (P_CURR_PORT_CD)'),
    ('LOV_MFST_TYPES', lov_apx.call('REFERENCE_CODES', P_DOMAIN='MFST_TYPES'), None,
     'CGDV$POPULATE_DYNAMIC_LISTS VSSL_MFSTS.MFST_TYPE (CG_REF_CODES MFST_TYPES)'),
    ('LOV_MFST_STATUS', lov_apx.call('REFERENCE_CODES', P_DOMAIN='MFST_STATUS'), None,
     'CGDV$POPULATE_DYNAMIC_LISTS VSSL_MFSTS.MFST_STG_CD (CG_REF_CODES MFST_STATUS)'),
    ('LOV_EDI_STAUS_CODES', lov_apx.call('REFERENCE_CODES', P_DOMAIN='EDI_STAUS_CODES'), None,
     'CGDV$POPULATE_DYNAMIC_LISTS VSSL_MFSTS.EDI_STA_CD (CG_REF_CODES EDI_STAUS_CODES)'),
    ('LOV_PSNGR_VISA_TYPE', lov_apx.call('REFERENCE_CODES', P_DOMAIN='PSNGR_VISA_TYPE'), None,
     'CGDV$POPULATE_DYNAMIC_LISTS VSSL_PSNGR_STATS.VISA_TYPE_CD (CG_REF_CODES PSNGR_VISA_TYPE)'),
]
DECIMAL_ITEMS = ('TANKER_GROSS_WT', 'TANKER_NET_WT')   # weights in tons: decimals, no number_only (SPSS1300 rule)
REUSED_LOVS = ['LOV_SD_PORTS', 'LOV_COUNTRIES']    # created in 203530 by the SPSS1900 / SPSS1100 exports
MESSAGES = [  # ON-ERROR / CGTE$CHECK_CONSTRAINT_VIO texts (MSGGETTEXT = CIC_AMSG mess_list)
    ('SVM_PK', cic_amsg.msg_get_text(6, 'Row exists already with same <p1>', 'جمرك التسجيل,رقم المانفيست,تاريخ المانفي'),
     'CGTE$CHECK_CONSTRAINT_VIO (ORA-00001, MSGGETTEXT 6)'),
    ('VM_UK', 'سبق تسجيل مانفيست لنفس الباخرة في نفس اليوم..تأكد من البيانات', 'CGTE$CHECK_CONSTRAINT_VIO (ORA-00001)'),
    ('VM_ARVL_UK', 'سبق تسجيل مانفيست لنفس الباخرة في نفس اليوم..تأكد من البيانات', 'CGTE$CHECK_CONSTRAINT_VIO (ORA-00001)'),
    ('MF_PK', 'لا يمكن ادراج اكثر من سجل لنفس وكيل الشحن', 'MFST_FRAMES.SHPG_AGNT_NBR CGUV$CHK_MF_PK (ORA-00001)'),
    ('MF_SHAG_FK', 'رمز وكيل شحن غير صحيح', 'MFST_FRAMES.ON-ERROR (ORA-02291)'),
    ('MF_VM_FK', 'رقم المانفيست غير صحيح', 'MFST_FRAMES.ON-ERROR (ORA-02291)'),
    ('MPC_PK', 'خطأ في بيانات شركة التفريغ', 'MFST_PCS.PORT_CNTRCTR_CD CGUV$CHK_MPC_PK (ORA-00001)'),
]
SAVE = ":REQUEST IN ('CREATE', 'SAVE')"
CREATE = ":REQUEST = 'CREATE'"
KEYS = 'P_PORT_CD => :P2110_PORT_CD, P_MFST_TYPE => :P2110_MFST_TYPE, P_MFST_NBR => :P2110_MFST_NBR, P_MFST_DT => :P2110_MFST_DT'
USER = 'P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID'
V = lambda item, code: (item + ' VALIDATION', item, 'RETURN SPSS2110.%s;' % code, SAVE)
VALIDATIONS = [   # name, item, code, condition, source
    V('PORT_CD', 'PORT_CD_VALIDATION(P_PORT_CD => :P2110_PORT_CD)') + ('VSSL_MFSTS.PORT_CD.WHEN-VALIDATE-ITEM',),
    V('MFST_DT', 'MFST_DT_VALIDATION(P_MFST_DT => :P2110_MFST_DT)') + ('VSSL_MFSTS.MFST_DT.WHEN-VALIDATE-ITEM',),
    V('SHPG_AGNT_NBR', 'SHPG_AGNT_NBR_VALIDATION(P_SHPG_AGNT_NBR => :P2110_SHPG_AGNT_NBR, P_MFST_TYPE => :P2110_MFST_TYPE, '
                       'P_EDI_START_DATE => :P2110_EDI_START_DATE)') + ('VSSL_MFSTS.SHPG_AGNT_NBR.WHEN-VALIDATE-ITEM / KEY-NEXT-ITEM',),
    V('SHIP_CD', 'SHIP_CD_VALIDATION(P_PORT_CD => :P2110_PORT_CD, P_SHIP_CD => :P2110_SHIP_CD, P_MFST_TYPE => :P2110_MFST_TYPE, '
                 'P_MFST_NBR => :P2110_MFST_NBR, P_MFST_STG_CD => :P2110_MFST_STG_CD, P_CHOSEN_FUN => :P2110_CHOSEN_FUN, '
                 'P_TRNFRD_MFST => :P_TRNFRD_MFST)') + ('VSSL_MFSTS.SHIP_CD.WHEN-VALIDATE-ITEM + DSP_SHIP_DATA',),
    V('TRNFR_SRCE_PORT_CD', 'TRNFR_SRCE_PORT_CD_VALIDATION(P_TRNFR_SRCE_PORT_CD => :P2110_TRNFR_SRCE_PORT_CD, '
                            'P_MFST_TYPE => :P2110_MFST_TYPE, P_TRNFRD_MFST => :P_TRNFRD_MFST, P_CURR_PORT_CD => :P_CURR_PORT_CD)')
    + ('VSSL_MFSTS.TRNFR_SRCE_PORT_CD.WHEN-VALIDATE-ITEM',),
    V('ARRVL_DT', 'ARRVL_DT_VALIDATION(P_ARRVL_DT => :P2110_ARRVL_DT, P_UNLD_DT => :P2110_UNLD_DT, P_DPTR_DT => :P2110_DPTR_DT, '
                  'P_MFST_DT => :P2110_MFST_DT, P_MFST_TYPE => :P2110_MFST_TYPE, P_CHOSEN_FUN => :P2110_CHOSEN_FUN, '
                  'P_MFST_DT_CHK_DAYS => :P2110_MFST_DT_CHK_DAYS)') + ('VSSL_MFSTS.ARRVL_DT.WHEN-VALIDATE-ITEM',),
    V('UNLD_DT', 'UNLD_DT_VALIDATION(P_UNLD_DT => :P2110_UNLD_DT, P_ARRVL_DT => :P2110_ARRVL_DT, P_MFST_DT => :P2110_MFST_DT, '
                 'P_MFST_TYPE => :P2110_MFST_TYPE, P_CHOSEN_FUN => :P2110_CHOSEN_FUN, '
                 'P_MFST_DT_CHK_DAYS => :P2110_MFST_DT_CHK_DAYS)') + ('VSSL_MFSTS.UNLD_DT.WHEN-VALIDATE-ITEM',),
    V('DPTR_DT', 'DPTR_DT_VALIDATION(P_DPTR_DT => :P2110_DPTR_DT, P_ARRVL_DT => :P2110_ARRVL_DT, P_PORT_CD => :P2110_PORT_CD, '
                 'P_MFST_TYPE => :P2110_MFST_TYPE, P_MFST_NBR => :P2110_MFST_NBR, P_MFST_DT => :P2110_MFST_DT, '
                 'P_CHOSEN_FUN => :P2110_CHOSEN_FUN, P_MFST_DT_CHK_DAYS => :P2110_MFST_DT_CHK_DAYS)')
    + ('VSSL_MFSTS.DPTR_DT.WHEN-VALIDATE-ITEM',),
    V('TANKER_GROSS_WT', 'TANKER_GROSS_WT_VALIDATION(P_MFST_TYPE => :P2110_MFST_TYPE, P_TANKER_GROSS_WT => :P2110_TANKER_GROSS_WT)')
    + ('VSSL_MFSTS.TANKER_GROSS_WT.WHEN-VALIDATE-ITEM',),
    V('TANKER_NET_WT', 'TANKER_NET_WT_VALIDATION(P_MFST_TYPE => :P2110_MFST_TYPE, P_TANKER_GROSS_WT => :P2110_TANKER_GROSS_WT, '
                       'P_TANKER_NET_WT => :P2110_TANKER_NET_WT)') + ('VSSL_MFSTS.TANKER_NET_WT.WHEN-VALIDATE-ITEM',),
]
HDR = ('P_PORT_CD => :P2110_PORT_CD, P_MFST_TYPE => :P2110_MFST_TYPE, P_MFST_NBR => :P2110_MFST_NBR, '
       'P_MFST_DT => :P2110_MFST_DT')
ROW = ':ROW_ID IS NOT NULL'
MASTER_COLS = [   # the master key of every detail grid (Forms CopyValueFrom VSSL_MFSTS.*)
    dict(name='PORT_CD', kind='HIDDEN', data_type='NUMBER', default_item='P2110_PORT_CD'),
    dict(name='MFST_TYPE', kind='HIDDEN', data_type='NUMBER', default_item='P2110_MFST_TYPE'),
    dict(name='MFST_NBR', kind='HIDDEN', data_type='NUMBER', default_item='P2110_MFST_NBR'),
    dict(name='MFST_DT', kind='HIDDEN', data_type='VARCHAR2', default_item='P2110_MFST_DT')]
def master(block):
    return [dict(c, comment='Source: SPSS2110.%s.%s (not displayed, CopyValueFrom VSSL_MFSTS.%s)' % (block, c['name'], c['name']))
            for c in MASTER_COLS]
MASTER_SQL = ("x.port_cd = :P2110_PORT_CD AND x.mfst_type = :P2110_MFST_TYPE AND x.mfst_nbr = :P2110_MFST_NBR\n"
              "   AND x.mfst_dt = FORMS_APX.HIJRI_TEXT_TO_DATE(:P2110_MFST_DT)")
HIJRI_COL = 'FORMS_APX.HIJRI_TEXT(x.mfst_dt) AS mfst_dt'
SAVE_ROW = ":REQUEST = 'SAVE' AND :APEX$ROW_STATUS IN ('C', 'U')"
def locked(block):
    return ('%s LOCKED' % block, None,
            "RETURN CASE WHEN :P2110_%s_LOCKED = 'Y' AND :APEX$ROW_STATUS IN ('C', 'D') THEN '%s' END;"
            % (block, 'لا يمكن إضافة أو حذف سجلات في هذا الجزء'), ":REQUEST = 'SAVE'",
            '%s.WHEN-NEW-RECORD-INSTANCE (Insert / Delete Allowed = false: FRM-40200 / 41049)' % block)
GRIDS = [
    dict(key=R_FRAMES, block='MFST_FRAMES', title='المحتويات', uid='211004020100', seq=40, rows=4, ops='i:u:d',
         src='SPSS2110.MFST_FRAMES (tab page CG$M_TAB_1_PAGE_1, detail of VSSL_MFSTS by PORT_CD / MFST_TYPE / MFST_NBR / MFST_DT, '
             '4 records shown; insert, update, KEY-DELREC)',
         sql='\n'.join([
             '-- block MFST_FRAMES of the header; POST-QUERY CGFK$QRY_MFST_FRAMES_MF_SHAG_F (agent name) + DSP_RGSTRD_BLS_CNTS.',
             'SELECT ROWIDTOCHAR(x.ROWID) AS row_id, x.port_cd, x.mfst_type, x.mfst_nbr, ' + HIJRI_COL + ',',
             '       x.shpg_agnt_nbr, shag.agnt_arbc_name, x.agnt_tot_bls, x.excess_bls, x.shortage_bls,',
             '       (SELECT COUNT(vb.bl_seq) FROM vssl_bls vb WHERE vb.port_cd = x.port_cd AND vb.mfst_type = x.mfst_type',
             '           AND vb.mfst_nbr = x.mfst_nbr AND vb.mfst_dt = x.mfst_dt AND vb.shpg_agnt_nbr = x.shpg_agnt_nbr) AS actl_rgstrd_bls,',
             '       x.agnt_tot_cntnrs,',
             '       (SELECT COUNT(vc.cntnr_seq) FROM vssl_cntnrs vc WHERE vc.port_cd = x.port_cd AND vc.mfst_type = x.mfst_type',
             '           AND vc.mfst_nbr = x.mfst_nbr AND vc.mfst_dt = x.mfst_dt AND vc.shpg_agnt_nbr = x.shpg_agnt_nbr) AS actl_rgstrd_cntnrs,',
             '       x.agnt_tot_ldprmts, x.edi_sta_cd',
             '  FROM mfst_frames x, shpg_agnts shag',
             ' WHERE ' + MASTER_SQL,
             '   AND shag.shpg_agnt_nbr (+) = x.shpg_agnt_nbr']),
         items='P2110_PORT_CD,P2110_MFST_TYPE,P2110_MFST_NBR,P2110_MFST_DT',
         cols=[dict(name='ROW_ID', kind='HIDDEN', data_type='VARCHAR2', pk=True, comment='Source: SPSS2110.MFST_FRAMES ROWID (grid key)')]
         + master('MFST_FRAMES') + [
             dict(name='SHPG_AGNT_NBR', kind='POPUP', data_type='NUMBER', heading='الوكيل', req=True, maxlen=5,
                  lov_key='%d:lov:LOV_SHPG_AGNTS' % SHARED_BASE, read_only=ROW, outputs='AGNT_ARBC_NAME:AGNT_ARBC_NAME',
                  comment='Source: SPSS2110.MFST_FRAMES.SHPG_AGNT_NBR (CGSO$NUMBER_MR Required, Update Allowed = false; PU CALL_AGNTS_LOV)'),
             dict(name='AGNT_ARBC_NAME', kind='OUTPUT', data_type='VARCHAR2', heading='اسم وكيل الشحن',
                  comment='Source: SPSS2110.MFST_FRAMES.AGNT_ARBC_NAME (non-database; POST-QUERY / SHPG_AGNT_NBR.WHEN-VALIDATE-ITEM)'),
             dict(name='AGNT_TOT_BLS', kind='TEXT', data_type='NUMBER', heading='اجمالي بوالص', req=True, maxlen=5, default='0',
                  read_only="SPSS2110.FRAMES_COUNT_IS_READ_ONLY(P_COLUMN => 'AGNT_TOT_BLS', P_MFST_TYPE => :P2110_MFST_TYPE, "
                            "P_MFST_STG_CD => :P2110_MFST_STG_CD, P_HDR_EDI_STA => :P2110_EDI_STA_CD, EDI_STA_CD => :EDI_STA_CD, "
                            "P_ARRVL_DT => :P2110_ARRVL_DT, P_DPTR_DT => :P2110_DPTR_DT, P_JOB_ID => :P_JOB_ID)",
                  comment='Source: SPSS2110.MFST_FRAMES.AGNT_TOT_BLS (CGSO$NUM_CD Required, default 0; WHEN-NEW-RECORD-INSTANCE locks; '
                          'disabled for type 5)'),
             dict(name='EXCESS_BLS', kind='TEXT', data_type='NUMBER', heading='بوالص-زيادة', req=True, maxlen=5, default='0',
                  read_only="SPSS2110.FRAMES_COUNT_IS_READ_ONLY(P_COLUMN => 'EXCESS_BLS', P_MFST_TYPE => :P2110_MFST_TYPE, "
                            "P_MFST_STG_CD => :P2110_MFST_STG_CD, P_HDR_EDI_STA => :P2110_EDI_STA_CD, EDI_STA_CD => :EDI_STA_CD, "
                            "P_ARRVL_DT => :P2110_ARRVL_DT, P_DPTR_DT => :P2110_DPTR_DT, P_JOB_ID => :P_JOB_ID) "
                            "OR :P2110_MFST_TYPE IN (2, 3, 5)",
                  comment='Source: SPSS2110.MFST_FRAMES.EXCESS_BLS (CGSO$NUM_CD Required, default 0; disabled for export)'),
             dict(name='SHORTAGE_BLS', kind='TEXT', data_type='NUMBER', heading='بوالص-نقص', req=True, maxlen=5, default='0',
                  read_only="SPSS2110.FRAMES_COUNT_IS_READ_ONLY(P_COLUMN => 'SHORTAGE_BLS', P_MFST_TYPE => :P2110_MFST_TYPE, "
                            "P_MFST_STG_CD => :P2110_MFST_STG_CD, P_HDR_EDI_STA => :P2110_EDI_STA_CD, EDI_STA_CD => :EDI_STA_CD, "
                            "P_ARRVL_DT => :P2110_ARRVL_DT, P_DPTR_DT => :P2110_DPTR_DT, P_JOB_ID => :P_JOB_ID) "
                            "OR :P2110_MFST_TYPE IN (2, 3, 5)",
                  comment='Source: SPSS2110.MFST_FRAMES.SHORTAGE_BLS (CGSO$NUM_CD Required, default 0; disabled for export)'),
             dict(name='ACTL_RGSTRD_BLS', kind='OUTPUT', data_type='NUMBER', heading='بوالص مسجلة', default='0',
                  comment='Source: SPSS2110.MFST_FRAMES.ACTL_RGSTRD_BLS (non-database; DSP_RGSTRD_BLS_CNTS)'),
             dict(name='AGNT_TOT_CNTNRS', kind='TEXT', data_type='NUMBER', heading='اجمالى حاويات', req=True, maxlen=5, default='0',
                  read_only="SPSS2110.FRAMES_COUNT_IS_READ_ONLY(P_COLUMN => 'AGNT_TOT_CNTNRS', P_MFST_TYPE => :P2110_MFST_TYPE, "
                            "P_MFST_STG_CD => :P2110_MFST_STG_CD, P_HDR_EDI_STA => :P2110_EDI_STA_CD, EDI_STA_CD => :EDI_STA_CD, "
                            "P_ARRVL_DT => :P2110_ARRVL_DT, P_DPTR_DT => :P2110_DPTR_DT, P_JOB_ID => :P_JOB_ID)",
                  comment='Source: SPSS2110.MFST_FRAMES.AGNT_TOT_CNTNRS (CGSO$NUM_CD Required, default 0; hidden for oil)'),
             dict(name='ACTL_RGSTRD_CNTNRS', kind='OUTPUT', data_type='NUMBER', heading='حاويات مسجلة', default='0',
                  comment='Source: SPSS2110.MFST_FRAMES.ACTL_RGSTRD_CNTNRS (non-database; DSP_RGSTRD_BLS_CNTS)'),
             dict(name='AGNT_TOT_LDPRMTS', kind='TEXT', data_type='NUMBER', heading='اجمالى ت.تحميل', maxlen=5, default='0',
                  read_only=':P2110_MFST_TYPE <> 2',
                  comment='Source: SPSS2110.MFST_FRAMES.AGNT_TOT_LDPRMTS (CGSO$CHAR_ARB, default 0; entrable / visible for type 2 only)'),
             dict(name='EDI_STA_CD', kind='HIDDEN', data_type='NUMBER', query_only=True,
                  comment='Source: SPSS2110.MFST_FRAMES.EDI_STA_CD (non-database; WHEN-NEW-RECORD-INSTANCE reads it)')],
         hidden=['ROW_ID', 'PORT_CD', 'MFST_TYPE', 'MFST_NBR', 'MFST_DT', 'EDI_STA_CD'],
         save=('SPSS2110.MFST_FRAMES_SAVE_ROW(APEX$ROW_STATUS => :APEX$ROW_STATUS, ROW_ID => :ROW_ID, '
               'PORT_CD => NVL(:PORT_CD, :P2110_PORT_CD), MFST_TYPE => NVL(:MFST_TYPE, :P2110_MFST_TYPE), '
               'MFST_NBR => NVL(:MFST_NBR, :P2110_MFST_NBR), MFST_DT => NVL(:MFST_DT, :P2110_MFST_DT), '
               'SHPG_AGNT_NBR => :SHPG_AGNT_NBR, AGNT_TOT_BLS => :AGNT_TOT_BLS, EXCESS_BLS => :EXCESS_BLS, '
               'SHORTAGE_BLS => :SHORTAGE_BLS, AGNT_TOT_CNTNRS => :AGNT_TOT_CNTNRS, AGNT_TOT_LDPRMTS => :AGNT_TOT_LDPRMTS, '
               'ACTL_RGSTRD_BLS => :ACTL_RGSTRD_BLS, P_EDI_ACCOUNT_ID => :P2110_EDI_ACCOUNT_ID, '
               'P_EDI_STA_CD => :P2110_EDI_STA_CD, P_PORT_TYPE => :P_PORT_TYPE, ' + USER + ');'),
         save_src='MFST_FRAMES PRE-INSERT / PRE-UPDATE / KEY-DELREC + PRE-DELETE / POST-* + row DML (MFST_FRAMES_SAVE_ROW)',
         validations=[
             ('MFST_FRAMES SHPG_AGNT_NBR VALIDATION', 'SHPG_AGNT_NBR',
              'RETURN SPSS2110.FRAMES_AGNT_NBR_VALIDATION(SHPG_AGNT_NBR => :SHPG_AGNT_NBR, APEX$ROW_STATUS => :APEX$ROW_STATUS, '
              + HDR + ', P_SHPG_AGNT_NBR => :P2110_SHPG_AGNT_NBR, P_EDI_START_DATE => :P2110_EDI_START_DATE);',
              ":REQUEST = 'SAVE' AND :APEX$ROW_STATUS = 'C'",
              'MFST_FRAMES.SHPG_AGNT_NBR.WHEN-VALIDATE-ITEM / KEY-NEXT-ITEM (CGUV$CHK_MF_PK)'),
             ('MFST_FRAMES RECORD VALIDATION', 'AGNT_TOT_BLS',
              'RETURN SPSS2110.MFST_FRAMES_RECORD_VALIDATION(SHPG_AGNT_NBR => :SHPG_AGNT_NBR, AGNT_TOT_BLS => :AGNT_TOT_BLS, '
              'EXCESS_BLS => :EXCESS_BLS, SHORTAGE_BLS => :SHORTAGE_BLS, AGNT_TOT_CNTNRS => :AGNT_TOT_CNTNRS, '
              'AGNT_TOT_LDPRMTS => :AGNT_TOT_LDPRMTS, ACTL_RGSTRD_BLS => :ACTL_RGSTRD_BLS, '
              'ACTL_RGSTRD_CNTNRS => :ACTL_RGSTRD_CNTNRS, P_MFST_TYPE => :P2110_MFST_TYPE);', SAVE_ROW,
              'MFST_FRAMES.WHEN-VALIDATE-RECORD / POST-RECORD (CHK_FRAME_BLS, CHK_FRAME_CNTNRS)')],
         das=[('MFST_FRAMES SHPG_AGNT_NBR WHEN-VALIDATE-ITEM', 'SHPG_AGNT_NBR',
               [('SPSS2110.FRAMES_AGNT_NBR_VALIDATE_ITEM(SHPG_AGNT_NBR => :SHPG_AGNT_NBR, ' + HDR +
                 ', AGNT_ARBC_NAME => :AGNT_ARBC_NAME, ACTL_RGSTRD_BLS => :ACTL_RGSTRD_BLS, '
                 'ACTL_RGSTRD_CNTNRS => :ACTL_RGSTRD_CNTNRS);',
                 ['SHPG_AGNT_NBR', 'P2110_PORT_CD', 'P2110_MFST_TYPE', 'P2110_MFST_NBR', 'P2110_MFST_DT'],
                 ['AGNT_ARBC_NAME', 'ACTL_RGSTRD_BLS', 'ACTL_RGSTRD_CNTNRS']),
                ('FORMS_APX.CHECK_ERROR(SPSS2110.FRAMES_AGNT_NBR_VALIDATION(SHPG_AGNT_NBR => :SHPG_AGNT_NBR, '
                 "APEX$ROW_STATUS => 'C', " + HDR + ', P_SHPG_AGNT_NBR => :P2110_SHPG_AGNT_NBR, '
                 'P_EDI_START_DATE => :P2110_EDI_START_DATE));',
                 ['SHPG_AGNT_NBR', 'P2110_PORT_CD', 'P2110_MFST_TYPE', 'P2110_MFST_NBR', 'P2110_MFST_DT', 'P2110_SHPG_AGNT_NBR',
                  'P2110_EDI_START_DATE'], [])],
               'MFST_FRAMES.SHPG_AGNT_NBR.WHEN-VALIDATE-ITEM (name, registered BLs / containers, checks)')],
         empty='لا توجد محتويات لهذا المانفيست'),
    dict(key=R_PSNGR, block='VSSL_PSNGR_STATS', title='الركاب', uid='211005020100', seq=50, rows=4, ops='i:u:d',
         display=':P2110_MFST_TYPE = 1',
         src='SPSS2110.VSSL_PSNGR_STATS (tab page CG$M_TAB_1_PAGE_2, import manifests only - WHEN-NEW-FORM-INSTANCE; 4 records)',
         sql='\n'.join([
             '-- block VSSL_PSNGR_STATS of the header; POST-QUERY CGFK$QRY_VSSL_PSNGR_STATS_VPSS (country name).',
             'SELECT ROWIDTOCHAR(x.ROWID) AS row_id, x.port_cd, x.mfst_type, x.mfst_nbr, ' + HIJRI_COL + ',',
             '       x.stat_seq, x.ctry_cd, ctry.crty_arbc_name, x.visa_type_cd, x.psngrs_count',
             '  FROM vssl_psngr_stats x, countries ctry',
             ' WHERE ' + MASTER_SQL,
             '   AND ctry.ctry_cd (+) = x.ctry_cd']),
         items='P2110_PORT_CD,P2110_MFST_TYPE,P2110_MFST_NBR,P2110_MFST_DT',
         cols=[dict(name='ROW_ID', kind='HIDDEN', data_type='VARCHAR2', pk=True, comment='Source: SPSS2110.VSSL_PSNGR_STATS ROWID (grid key)')]
         + master('VSSL_PSNGR_STATS') + [
             dict(name='STAT_SEQ', kind='HIDDEN', data_type='NUMBER',
                  comment='Source: SPSS2110.VSSL_PSNGR_STATS.STAT_SEQ (not displayed; PRE-INSERT MAX + 1)'),
             dict(name='CTRY_CD', kind='POPUP', data_type='NUMBER', heading='الجنسية', req=True, maxlen=4,
                  lov_key='OTHER:LOV_COUNTRIES', outputs='CRTY_ARBC_NAME:CRTY_ARBC_NAME',
                  comment='Source: SPSS2110.VSSL_PSNGR_STATS.CTRY_CD (CGSO$NUMBER_MR_MD Required; KEY-LISTVAL -> LOV form LOV_CTR, status 1)'),
             dict(name='CRTY_ARBC_NAME', kind='OUTPUT', data_type='VARCHAR2', heading='اسم الدولة',
                  comment='Source: SPSS2110.VSSL_PSNGR_STATS.CRTY_ARBC_NAME (non-database; POST-QUERY / CTRY_CD.WHEN-VALIDATE-ITEM)'),
             dict(name='VISA_TYPE_CD', kind='SELECT', data_type='NUMBER', heading='نوع التأشيرة', req=True, default='1',
                  lov_key='%d:lov:LOV_PSNGR_VISA_TYPE' % SHARED_BASE,
                  comment='Source: SPSS2110.VSSL_PSNGR_STATS.VISA_TYPE_CD (CGSO$POP_MR Required, default 1, CG_REF_CODES PSNGR_VISA_TYPE)'),
             dict(name='PSNGRS_COUNT', kind='TEXT', data_type='NUMBER', heading='عدد الركاب', req=True, maxlen=6,
                  comment='Source: SPSS2110.VSSL_PSNGR_STATS.PSNGRS_COUNT (CGSO$NUMBER_MR_MD Required)')],
         hidden=['ROW_ID', 'PORT_CD', 'MFST_TYPE', 'MFST_NBR', 'MFST_DT', 'STAT_SEQ'],
         save=('SPSS2110.VSSL_PSNGR_STATS_SAVE_ROW(APEX$ROW_STATUS => :APEX$ROW_STATUS, ROW_ID => :ROW_ID, '
               'PORT_CD => NVL(:PORT_CD, :P2110_PORT_CD), MFST_TYPE => NVL(:MFST_TYPE, :P2110_MFST_TYPE), '
               'MFST_NBR => NVL(:MFST_NBR, :P2110_MFST_NBR), MFST_DT => NVL(:MFST_DT, :P2110_MFST_DT), STAT_SEQ => :STAT_SEQ, '
               'CTRY_CD => :CTRY_CD, VISA_TYPE_CD => :VISA_TYPE_CD, PSNGRS_COUNT => :PSNGRS_COUNT, '
               'P_PORT_TYPE => :P_PORT_TYPE, ' + USER + ');'),
         save_src='VSSL_PSNGR_STATS PRE-INSERT / PRE-UPDATE / PRE-DELETE + row DML (VSSL_PSNGR_STATS_SAVE_ROW)',
         validations=[
             ('VSSL_PSNGR_STATS CTRY_CD VALIDATION', 'CTRY_CD', 'RETURN SPSS2110.PSNGR_CTRY_CD_VALIDATION(CTRY_CD => :CTRY_CD);',
              SAVE_ROW, 'VSSL_PSNGR_STATS.CTRY_CD.WHEN-VALIDATE-ITEM (1-80)')],
         das=[('VSSL_PSNGR_STATS CTRY_CD WHEN-VALIDATE-ITEM', 'CTRY_CD',
               [('FORMS_APX.CHECK_ERROR(SPSS2110.PSNGR_CTRY_CD_VALIDATION(CTRY_CD => :CTRY_CD));', ['CTRY_CD'], [])],
               'VSSL_PSNGR_STATS.CTRY_CD.WHEN-VALIDATE-ITEM (1-80; the country name = Additional Output of the Popup LOV)')],
         empty='لا توجد بيانات ركاب'),
    dict(key=R_ROUTES, block='MFST_ROUTES', title='مسار الرحلة', uid='211006020100', seq=60, rows=4, ops='i:u:d',
         src='SPSS2110.MFST_ROUTES (tab page CG$M_TAB_1_PAGE_3, WHERE BL_SEQ IS NULL, ORDER BY ORDER_SEQ; 4 records)',
         sql='\n'.join([
             '-- block MFST_ROUTES of the header: WHERE MFST_ROUTES.BL_SEQ IS NULL, ORDER BY ORDER_SEQ;',
             '-- POST-QUERY CGFK$QRY_MFST_ROUTES_MR_FP_FK (port and country names).',
             'SELECT ROWIDTOCHAR(x.ROWID) AS row_id, x.port_cd, x.mfst_type, x.mfst_nbr, ' + HIJRI_COL + ',',
             '       x.order_seq, x.ctry_cd, ctry.crty_arbc_name, x.frgn_port_cd, fp.port_eng_name AS fp_port_eng_name,',
             '       x.frgn_port_rmrks, x.route_isn',
             '  FROM mfst_routes x, foriegn_ports fp, countries ctry',
             ' WHERE ' + MASTER_SQL,
             '   AND x.bl_seq IS NULL',
             '   AND fp.port_cd (+) = x.frgn_port_cd AND fp.ctry_cd (+) = x.ctry_cd AND fp.port_type_cd (+) = x.port_type_cd',
             '   AND ctry.ctry_cd (+) = x.ctry_cd',
             ' ORDER BY x.order_seq']),
         items='P2110_PORT_CD,P2110_MFST_TYPE,P2110_MFST_NBR,P2110_MFST_DT',
         cols=[dict(name='ROW_ID', kind='HIDDEN', data_type='VARCHAR2', pk=True, comment='Source: SPSS2110.MFST_ROUTES ROWID (grid key)')]
         + master('MFST_ROUTES') + [
             dict(name='ORDER_SEQ', kind='TEXT', data_type='NUMBER', heading='الترتيب', maxlen=5,
                  comment='Source: SPSS2110.MFST_ROUTES.ORDER_SEQ (CGSO$NUMBER_MR; PRE-INSERT MAX + 1 when empty)'),
             dict(name='CTRY_CD', kind='POPUP', data_type='NUMBER', heading='الدولة', maxlen=4, lov_key='OTHER:LOV_COUNTRIES', outputs='CRTY_ARBC_NAME:CRTY_ARBC_NAME',
                  read_only=ROW,
                  comment='Source: SPSS2110.MFST_ROUTES.CTRY_CD (CGSO$NUMBER_MR, Update Allowed = false; PU CALL_CTRY_LOV status 1)'),
             dict(name='CRTY_ARBC_NAME', kind='OUTPUT', data_type='VARCHAR2', heading='اسم الدولة',
                  comment='Source: SPSS2110.MFST_ROUTES.CRTY_ARBC_NAME (non-database)'),
             dict(name='FRGN_PORT_CD', kind='POPUP', data_type='VARCHAR2', heading='ميناء', maxlen=3,
                  lov_key='%d:lov:LOV_SEA_FRGN_PORTS' % SHARED_BASE, read_only=ROW, cascade='CTRY_CD',
                  outputs='PORT_ENG_NAME:FP_PORT_ENG_NAME',
                  comment='Source: SPSS2110.MFST_ROUTES.FRGN_PORT_CD (CGSO$CHAR_EN_UP, Update Allowed = false; PU CALL_FRGN_PORTS_LOV '
                          'ports of the country)'),
             dict(name='FP_PORT_ENG_NAME', kind='OUTPUT', data_type='VARCHAR2', heading='اسم الميناء',
                  comment='Source: SPSS2110.MFST_ROUTES.FP_PORT_ENG_NAME (non-database)'),
             dict(name='FRGN_PORT_RMRKS', kind='TEXT', data_type='VARCHAR2', heading='ملاحظات', maxlen=200,
                  comment='Source: SPSS2110.MFST_ROUTES.FRGN_PORT_RMRKS (CGSO$CHAR_MR, 200 characters)'),
             dict(name='ROUTE_ISN', kind='HIDDEN', data_type='NUMBER',
                  comment='Source: SPSS2110.MFST_ROUTES.ROUTE_ISN (not displayed; PRE-INSERT CGUI$GET_NEXT_SEA_ROUTE_ISN_SE)')],
         hidden=['ROW_ID', 'PORT_CD', 'MFST_TYPE', 'MFST_NBR', 'MFST_DT', 'ROUTE_ISN'],
         save=('SPSS2110.MFST_ROUTES_SAVE_ROW(APEX$ROW_STATUS => :APEX$ROW_STATUS, ROW_ID => :ROW_ID, '
               'PORT_CD => NVL(:PORT_CD, :P2110_PORT_CD), MFST_TYPE => NVL(:MFST_TYPE, :P2110_MFST_TYPE), '
               'MFST_NBR => NVL(:MFST_NBR, :P2110_MFST_NBR), MFST_DT => NVL(:MFST_DT, :P2110_MFST_DT), ORDER_SEQ => :ORDER_SEQ, '
               'CTRY_CD => :CTRY_CD, FRGN_PORT_CD => :FRGN_PORT_CD, FRGN_PORT_RMRKS => :FRGN_PORT_RMRKS, '
               'ROUTE_ISN => :ROUTE_ISN, P_EDI_ACCOUNT_ID => :P2110_EDI_ACCOUNT_ID, P_EDI_STA_CD => :P2110_EDI_STA_CD, '
               'P_PORT_TYPE => :P_PORT_TYPE, ' + USER + ');'),
         save_src='MFST_ROUTES PRE-INSERT / PRE-UPDATE / KEY-DELREC + PRE-DELETE / POST-* + row DML (MFST_ROUTES_SAVE_ROW)',
         validations=[
             ('MFST_ROUTES CTRY_CD VALIDATION', 'CTRY_CD',
              'RETURN SPSS2110.ROUTES_CTRY_CD_VALIDATION(CTRY_CD => :CTRY_CD, FRGN_PORT_CD => :FRGN_PORT_CD);',
              ":REQUEST = 'SAVE' AND :APEX$ROW_STATUS = 'C'", 'MFST_ROUTES.CTRY_CD.WHEN-VALIDATE-ITEM'),
             ('MFST_ROUTES FRGN_PORT_CD VALIDATION', 'FRGN_PORT_CD',
              'RETURN SPSS2110.ROUTES_FRGN_PORT_VALIDATION(CTRY_CD => :CTRY_CD, FRGN_PORT_CD => :FRGN_PORT_CD);',
              ":REQUEST = 'SAVE' AND :APEX$ROW_STATUS = 'C'",
              'MFST_ROUTES.FRGN_PORT_CD.WHEN-VALIDATE-ITEM (CGFK$CHK_MFST_ROUTES_MR_FP_FK)')],
         das=[('MFST_ROUTES FRGN_PORT_CD WHEN-VALIDATE-ITEM', 'FRGN_PORT_CD',
               [('FORMS_APX.CHECK_ERROR(SPSS2110.ROUTES_FRGN_PORT_VALIDATION(CTRY_CD => :CTRY_CD, FRGN_PORT_CD => :FRGN_PORT_CD));',
                 ['CTRY_CD', 'FRGN_PORT_CD'], [])],
               'MFST_ROUTES.FRGN_PORT_CD.WHEN-VALIDATE-ITEM (check; the port name = Additional Output of the Popup LOV; '
               'CTRY_CD.WHEN-VALIDATE-ITEM: the country name = Additional Output too)')],
         empty='لا يوجد مسار للرحلة'),
    dict(key=R_PCS, block='MFST_PCS', title='متعهدوا التفريغ', uid='211007020100', seq=70, rows=4, ops='i:u:d',
         src='SPSS2110.MFST_PCS (tab page CG$M_TAB_1_PAGE_4; 4 records)',
         sql='\n'.join([
             '-- block MFST_PCS of the header; POST-QUERY CGFK$QRY_MFST_PCS_MPC_PC_FK (contractor name).',
             'SELECT ROWIDTOCHAR(x.ROWID) AS row_id, x.port_cd, x.mfst_type, x.mfst_nbr, ' + HIJRI_COL + ',',
             '       x.port_cntrctr_cd, l_pc.port_cntrctr_aname AS l_pc_port_cntrctr_aname, x.pc_rmrks',
             '  FROM mfst_pcs x, port_contractors l_pc',
             ' WHERE ' + MASTER_SQL,
             '   AND l_pc.port_cntrctr_cd (+) = x.port_cntrctr_cd']),
         items='P2110_PORT_CD,P2110_MFST_TYPE,P2110_MFST_NBR,P2110_MFST_DT',
         cols=[dict(name='ROW_ID', kind='HIDDEN', data_type='VARCHAR2', pk=True, comment='Source: SPSS2110.MFST_PCS ROWID (grid key)')]
         + master('MFST_PCS') + [
             dict(name='PORT_CNTRCTR_CD', kind='POPUP', data_type='VARCHAR2', heading='رمز المتعهد', req=True, maxlen=3,
                  lov_key='%d:lov:LOV_PORT_CONTRACTORS' % SHARED_BASE, read_only=ROW,
                  outputs='PORT_CNTRCTR_ANAME:L_PC_PORT_CNTRCTR_ANAME',
                  comment='Source: SPSS2110.MFST_PCS.PORT_CNTRCTR_CD (CGSO$CHAR_MR_MD Required, Update Allowed = false; LOV form '
                          'LOV_PORT_CONTRACTORS)'),
             dict(name='L_PC_PORT_CNTRCTR_ANAME', kind='OUTPUT', data_type='VARCHAR2', heading='اسم الشركة المتعهدة',
                  comment='Source: SPSS2110.MFST_PCS.L_PC_PORT_CNTRCTR_ANAME (non-database; POST-QUERY)'),
             dict(name='PC_RMRKS', kind='TEXT', data_type='VARCHAR2', heading='ملاحظات', maxlen=200,
                  comment='Source: SPSS2110.MFST_PCS.PC_RMRKS (CGSO$CHAR_MR)')],
         hidden=['ROW_ID', 'PORT_CD', 'MFST_TYPE', 'MFST_NBR', 'MFST_DT'],
         save=('SPSS2110.MFST_PCS_SAVE_ROW(APEX$ROW_STATUS => :APEX$ROW_STATUS, ROW_ID => :ROW_ID, '
               'PORT_CD => NVL(:PORT_CD, :P2110_PORT_CD), MFST_TYPE => NVL(:MFST_TYPE, :P2110_MFST_TYPE), '
               'MFST_NBR => NVL(:MFST_NBR, :P2110_MFST_NBR), MFST_DT => NVL(:MFST_DT, :P2110_MFST_DT), '
               'PORT_CNTRCTR_CD => :PORT_CNTRCTR_CD, PC_RMRKS => :PC_RMRKS);'),
         save_src='block MFST_PCS row DML (MFST_PCS_SAVE_ROW)',
         validations=[
             ('MFST_PCS PORT_CNTRCTR_CD VALIDATION', 'PORT_CNTRCTR_CD',
              'RETURN SPSS2110.PORT_CNTRCTR_CD_VALIDATION(PORT_CNTRCTR_CD => :PORT_CNTRCTR_CD, APEX$ROW_STATUS => :APEX$ROW_STATUS, '
              + HDR + ', P_CURR_PORT_CD => :P_CURR_PORT_CD);', ":REQUEST = 'SAVE' AND :APEX$ROW_STATUS = 'C'",
              'MFST_PCS.PORT_CNTRCTR_CD.WHEN-VALIDATE-ITEM (1-120, CGUV$CHK_MPC_PK)')],
         das=[('MFST_PCS PORT_CNTRCTR_CD WHEN-VALIDATE-ITEM', 'PORT_CNTRCTR_CD',
               [('FORMS_APX.CHECK_ERROR(SPSS2110.PORT_CNTRCTR_CD_VALIDATION(PORT_CNTRCTR_CD => :PORT_CNTRCTR_CD, '
                 "APEX$ROW_STATUS => 'C', " + HDR + ', P_CURR_PORT_CD => :P_CURR_PORT_CD));',
                 ['PORT_CNTRCTR_CD', 'P2110_PORT_CD', 'P2110_MFST_TYPE', 'P2110_MFST_NBR', 'P2110_MFST_DT', 'P_CURR_PORT_CD'], [])],
               'MFST_PCS.PORT_CNTRCTR_CD.WHEN-VALIDATE-ITEM (1-120, CGUV$CHK_MPC_PK; the name = Additional Output of the Popup LOV)')],
         empty='لا يوجد متعهدو تفريغ'),
]
for g in GRIDS:
    g['validations'] = [locked(g['block'])] + g['validations']

INS = ":P0_PAGE_PK IS NULL AND :REQUEST = 'CREATE'"
UPD = ":P0_PAGE_PK IS NOT NULL AND :REQUEST = 'SAVE'"
DEL = ":P0_PAGE_PK IS NOT NULL AND :REQUEST = 'DELETE'"
FORM_DML = "'DML'"
IG_DML = "'IG'"
SAVED = 'تم الحفظ بنجاح'
LOCK_ARGS = (HDR + ', P_MFST_STG_CD => :P2110_MFST_STG_CD, P_EDI_STA_CD => :P2110_EDI_STA_CD, '
             'P_SHPG_AGNT_NBR => :P2110_SHPG_AGNT_NBR, P_CURR_PORT_CD => :P_CURR_PORT_CD, V_USR_TYPE => :V_USR_TYPE, '
             'APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR')
WNRI = '\n'.join([
    ':P2110_HEADER_LOCKED := SPSS2110.HEADER_IS_LOCKED(%s, P_DPTR_DT => :P2110_DPTR_DT, '
    'P_CHANGE_ACTIVITY => :P2110_CHANGE_ACTIVITY);' % LOCK_ARGS.replace(', P_CURR_PORT_CD', ', P_CURR_PORT_CD', 1)]
    + [":P2110_%s_LOCKED := SPSS2110.DETAIL_IS_LOCKED(P_BLOCK => '%s', P_HEADER_LOCKED => :P2110_HEADER_LOCKED, %s);"
       % (b, b, LOCK_ARGS) for b in ('MFST_FRAMES', 'VSSL_PSNGR_STATS', 'MFST_ROUTES', 'MFST_PCS')])
WNFI = ('SPSS2110.WHEN_NEW_FORM_INSTANCE(APP_P_MFST_TYPE => :P_MFST_TYPE, P_TRNFRD_MFST => :P_TRNFRD_MFST, '
        'V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_ALLOW_PSNGRS => :P2110_ALLOW_PSNGRS, '
        'P_MFST_DT_CHK_DAYS => :P2110_MFST_DT_CHK_DAYS, P_EDI_START_DATE => :P2110_EDI_START_DATE, '
        'P_CNTNR_TIME => :P2110_CNTNR_TIME, P_SHIP_TYPE => :P2110_SHIP_TYPE);')
LABELS = '\n'.join([   # SET_ITEM_PROPERTY(.., PROMPT_TEXT, ..) of WHEN-NEW-FORM-INSTANCE / WHEN-NEW-RECORD-INSTANCE
    ":P2110_SHIP_CD_LABEL := CASE WHEN %s THEN 'وسيلة النقل' ELSE 'الباخرة' END;" % TRANSFERRED,
    ":P2110_VYG_NBR_LABEL := CASE WHEN %s THEN 'رقم اللوحة' ELSE 'رقم الرحلة' END;" % TRANSFERRED,
    ":P2110_DPTR_DT_LABEL := CASE WHEN %s THEN 'تاريخ المغادرة' WHEN :P2110_MFST_TYPE = 5 THEN 'تاريخ التحميل' "
    "ELSE 'تاريخ الابحار' END;" % TRANSFERRED,
    ":P2110_TRNFR_LABEL := CASE WHEN :P2110_MFST_TYPE = 2 THEN 'صادرالى جمرك' ELSE 'وارد من جمرك' END;"])
POST_QUERY = ('SPSS2110.POST_QUERY(%s, P_SHIP_CD => :P2110_SHIP_CD, P_SHPG_AGNT_NBR => :P2110_SHPG_AGNT_NBR, '
              'P_TRNFR_SRCE_PORT_CD => :P2110_TRNFR_SRCE_PORT_CD, P_PORT_NAME => :P2110_PORT_NAME, '
              'P_MFST_G_DT => :P2110_MFST_G_DT, P_AGNT_ARBC_NAME => :P2110_AGNT_ARBC_NAME, '
              'P_VSSL_ARBC_NAME2 => :P2110_VSSL_ARBC_NAME2, P_SHP_VSSL_ENG_NAME => :P2110_SHP_VSSL_ENG_NAME, '
              'P_SHP_NTLY_CTRY_CD => :P2110_SHP_NTLY_CTRY_CD, P_CRTY_ARBC_NAME => :P2110_CRTY_ARBC_NAME, '
              'P_TANKER_OWNER_ARBC_NAME => :P2110_TANKER_OWNER_ARBC_NAME, '
              'P_TANKER_OWNER_ENG_NAME => :P2110_TANKER_OWNER_ENG_NAME, '
              'P_TRNFR_PORT_NAME => :P2110_TRNFR_PORT_NAME, P_TRANSMISSION_LOC => :P2110_TRANSMISSION_LOC, '
              'P_EDI_STA_CD => :P2110_EDI_STA_CD);' % HDR)
WCR = ('SPSS2110.WHEN_CREATE_RECORD(P_CURR_PORT_CD => :P_CURR_PORT_CD, APP_P_MFST_TYPE => :P_MFST_TYPE, '
       'APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, P_PORT_CD => :P2110_PORT_CD, P_PORT_NAME => :P2110_PORT_NAME, '
       'P_MFST_TYPE => :P2110_MFST_TYPE, P_SHPG_AGNT_NBR => :P2110_SHPG_AGNT_NBR, P_AGNT_ARBC_NAME => :P2110_AGNT_ARBC_NAME, '
       'P_MFST_DT => :P2110_MFST_DT, P_MFST_G_DT => :P2110_MFST_G_DT, P_MFST_YEAR => :P2110_MFST_YEAR, '
       'P_MFST_STG_CD => :P2110_MFST_STG_CD);')
ADJ = (':P2110_ADJ_FUNS := SPSS2110.ADJ_FUNS(%s, P_MFST_STG_CD => :P2110_MFST_STG_CD, P_SHPG_AGNT_NBR => :P2110_SHPG_AGNT_NBR, '
       'P_EDI_ACCOUNT_ID => :P2110_EDI_ACCOUNT_ID, P_CHOSEN_FUN => :P2110_CHOSEN_FUN, P_HEADER_LOCKED => :P2110_HEADER_LOCKED, '
       'P_PORT_TYPE => :P_PORT_TYPE, V_USR_TYPE => :V_USR_TYPE, APP_P_SHPG_AGNT_NBR => :P_SHPG_AGNT_NBR, '
       'P_CURR_PORT_CD => :P_CURR_PORT_CD);' % HDR)
PRE_INSERT = ('SPSS2110.PRE_INSERT(P_PORT_CD => :P2110_PORT_CD, P_MFST_TYPE => :P2110_MFST_TYPE, P_MFST_NBR => :P2110_MFST_NBR, '
              'P_MFST_DT => :P2110_MFST_DT, P_SHPG_AGNT_NBR => :P2110_SHPG_AGNT_NBR, P_ARRVL_DT => :P2110_ARRVL_DT, '
              'P_UNLD_DT => :P2110_UNLD_DT, P_PORT_TYPE => :P_PORT_TYPE, V_USR_TYPE => :V_USR_TYPE, %s);' % USER)
PRE_UPDATE = ('SPSS2110.PRE_UPDATE(%s, P_UNLD_DT => :P2110_UNLD_DT, P_DPTR_DT => :P2110_DPTR_DT, '
              'P_EDI_ACCOUNT_ID => :P2110_EDI_ACCOUNT_ID, P_EDI_STA_CD => :P2110_EDI_STA_CD, P_CHOSEN_FUN => :P2110_CHOSEN_FUN, '
              'P_CHANGE_ACTIVITY => :P2110_CHANGE_ACTIVITY, P_PORT_TYPE => :P_PORT_TYPE, G_PORT_CD => :G_PORT_CD, '
              'G_SUPP_TITLE_CD => :G_SUPP_TITLE_CD, G_LETTER_NBR => :G_LETTER_NBR, G_LETTER_DT => :G_LETTER_DT, %s);'
              % (HDR, USER))
EXEC_FUNS = ('SPSS2110.EXEC_FUNS(FUNCTION_CODE => :P2110_FUNCTION_CODE, %s, P_SHPG_AGNT_NBR => :P2110_SHPG_AGNT_NBR, '
             'P_SHIP_CD => :P2110_SHIP_CD, P_VSSL_ARBC_NAME2 => :P2110_VSSL_ARBC_NAME2, '
             'P_SHP_VSSL_ENG_NAME => :P2110_SHP_VSSL_ENG_NAME, P_UNLD_DT => :P2110_UNLD_DT, P_DPTR_DT => :P2110_DPTR_DT, '
             'P_EDI_ACCOUNT_ID => :P2110_EDI_ACCOUNT_ID, P_EDI_STA_CD => :P2110_EDI_STA_CD, P_CHOSEN_FUN => :P2110_CHOSEN_FUN, '
             'P_CHANGE_ACTIVITY => :P2110_CHANGE_ACTIVITY, P_FRAME_AGNT_NBR => :P2110_FRAME_AGNT_NBR, '
             'G_LETTER_NBR => :G_LETTER_NBR, V_USR_TYPE => :V_USR_TYPE, '
             'P_CLASS_CD => :P_CLASS_CD, P_JOB_ID => :P_JOB_ID, %s);' % (HDR, USER))
RESET_FUN = ':P2110_CHOSEN_FUN := NULL;\n:P2110_CHANGE_ACTIVITY := NULL;'
PROCESSES = [   # point, seq, name, code, condition, source, success message
    ('BEFORE_HEADER', 10, 'New', None, 'NEVER', 'f345 session setup copied from AGR1100 (condition Never) / standard 6', None),
    ('BEFORE_HEADER', 20, 'P0_PAGE_PK CHECK', 'SPSS2110.P0_PAGE_PK_CHECK(P_PAGE_PK => :P0_PAGE_PK, APP_P_MFST_TYPE => :P_MFST_TYPE);',
     None, 'f345 key (ROWID of VSSL_MFSTS, URL-safe from page 211001; block WHERE MFST_TYPE = :PARAMETER.P_MFST_TYPE)', None),
    ('BEFORE_HEADER', 30, 'WHEN-NEW-FORM-INSTANCE', WNFI, None,
     'FORM.WHEN-NEW-FORM-INSTANCE (settings, agent user 18-70) + PU CALL_SHIPS_LOV ship type', None),
    ('BEFORE_HEADER', 40, 'PARAMETERS',
     ":P2110_MODULE_ID := FORMS_APX.GET_MODULE_ID(P_MODULE_ID => :P2110_MODULE_ID, FORM_NAME => 'SPSS2110');", None,
     'f345 module id of the Page Functions list', None),
    ('BEFORE_HEADER', 70, 'P0_PAGE_PK', ':P2110_ROW_ID := :P0_PAGE_PK;', None, 'f345 (key = ROWID)', None),
    ('BEFORE_HEADER', 80, 'Initialize form', None, None, 'block VSSL_MFSTS fetch', None),
    ('BEFORE_HEADER', 82, 'POST-QUERY', POST_QUERY, ':P2110_ROW_ID IS NOT NULL', 'VSSL_MFSTS.POST-QUERY', None),
    ('BEFORE_HEADER', 84, 'WHEN-CREATE-RECORD', WCR, ':P2110_ROW_ID IS NULL',
     'VSSL_MFSTS.WHEN-CREATE-RECORD -> SET_DFLTS (after Initialize form, which would clear the values)', None),
    ('BEFORE_HEADER', 86, 'WHEN-NEW-RECORD-INSTANCE', WNRI, None,
     'WHEN-NEW-RECORD-INSTANCE of VSSL_MFSTS / MFST_FRAMES / VSSL_PSNGR_STATS / MFST_ROUTES / MFST_PCS (query-only rules)', None),
    ('BEFORE_HEADER', 88, 'ADJ_FUNS', ADJ, None, 'PU ADJ_FUNS (enabled functions of the record)', None),
    ('BEFORE_HEADER', 90, 'LABELS', LABELS, None, 'WHEN-NEW-FORM-INSTANCE SET_ITEM_PROPERTY PROMPT_TEXT (transferred manifest)', None),
    ('BEFORE_HEADER', 100, 'HEADER TITLE',
     "FORMS_APX.HEADER_TITLE(P_MODULE_ID => :P2110_MODULE_ID, P_HERO_TITLE => :P2110_HERO_TITLE, "
     "DEFAULT_TITLE => '%s');" % TITLE, None, 'f345 hero title (module title)', None),
    ('AFTER_SUBMIT', 5, 'EXECUTE-QUERY', ':P0_PAGE_PK := SPSS2110.PRE_QUERY(P_PORT_CD => :P2110_PORT_CD, '
     'P_MFST_TYPE => :P2110_MFST_TYPE, P_MFST_NBR => :P2110_MFST_NBR, P_MFST_DT => :P2110_MFST_DT);\n' + RESET_FUN,
     ":REQUEST = 'EXECUTE_QUERY'", 'VSSL_MFSTS.MFST_NBR.KEY-NEXT-ITEM / KEY-LISTVAL (CALL_MFSTS_LOV: number + date of the '
     'chosen manifest) / MFST_DT.WHEN-NEW-ITEM-INSTANCE (EXECUTE_QUERY)', None),
    ('AFTER_SUBMIT', 7, 'EXECUTE-FUNCTION', EXEC_FUNS, ":REQUEST = 'EXECUTE_FUNCTION'",
     'PU EXEC_FUNS (TMPLT EXECUTE_FUNCTION of the Page Functions list)', None),
    ('AFTER_SUBMIT', 10, 'PRE-INSERT', PRE_INSERT, INS, 'VSSL_MFSTS.PRE-INSERT', None),
    ('AFTER_SUBMIT', 20, 'PRE-UPDATE', PRE_UPDATE, UPD, 'VSSL_MFSTS.PRE-UPDATE', None),
    ('AFTER_SUBMIT', 30, 'PRE-DELETE', 'SPSS2110.PRE_DELETE;', DEL, 'VSSL_MFSTS.PRE-DELETE (Delete Allowed = false)', None),
    ('AFTER_SUBMIT', 40, 'Process form', FORM_DML, SAVE, 'block VSSL_MFSTS DML (insert / update)', SAVED),
    ('AFTER_SUBMIT', 45, 'POST-UPDATE', 'SPSS2110.POST_UPDATE;\n' + RESET_FUN, UPD,
     'VSSL_MFSTS.POST-UPDATE (journaling off, MAFAME off; CHOSEN_FUN := NULL, :GLOBAL.ADD_*_CHNG_ACTVTY := 0)', None),
    ('AFTER_SUBMIT', 80, 'P0_PAGE_PK AFTER INSERT', ':P0_PAGE_PK := :P2110_ROW_ID;', CREATE, 'f345', None),
] + [('AFTER_SUBMIT', 100 + i * 10, '%s - Save Interactive Grid Data' % g['block'], IG_DML,
      ":P0_PAGE_PK IS NOT NULL AND :REQUEST = 'SAVE'", g['save_src'], SAVED) for i, g in enumerate(GRIDS, 1)]
COMPUTATIONS = [('HIJRI_DATE_FORMAT', 'FORMS_APX.HIJRI_DATE_FORMAT',
                 'format of the Hijri items (Application Setting HIJRI_DATE_FORMAT, default YYYY-MM-MI)'),
                ('CONFIRM_372', 'FORMS_APX.ARABIC_MESSAGE(18, 372)',
                 "question of UPDT_MFST_HDR / CHNG_ALL_MFST_DATA (STR.DISPARBMSG(18,372,'CONFIRM'), CIC_AMSG table)")]
def fos(code, submit, ret=()):
    return dict(action='FOS', code=code, submit=list(submit), ret=list(ret))
def check(item, code, submit):
    return fos('FORMS_APX.CHECK_ERROR(SPSS2110.%s);' % code, submit)
I = lambda *names: [PI + n for n in names]
# the SHPG_AGNT_NBR of the selected contents row (Popup LOV column: the model value may be {v, d})
FRAME_AGENT_JS = ("this.data && this.data.selectedRecords.length ? (function (v) { return v && typeof v === 'object' ? v.v : "
                  "(v || ''); })(this.data.model.getValue(this.data.selectedRecords[0], 'SHPG_AGNT_NBR')) : ''")
DAS = [   # name, event, selection, client condition, fire on init, actions, source
    ('MFST_NBR KEY-NEXT-ITEM', 'change', ('ITEM', 'P2110_MFST_DT'),
     ('JAVASCRIPT_EXPRESSION', "$v('P2110_MFST_NBR') !== '' && $v('P0_PAGE_PK') === ''"), False,
     [dict(action='SUBMIT', request='EXECUTE_QUERY')],
     'VSSL_MFSTS.MFST_NBR.KEY-NEXT-ITEM / KEY-LISTVAL (CALL_MFSTS_LOV): the chosen manifest -> EXECUTE_QUERY; fired by the '
     'Additional Output MFST_DT (set after the number, so both are submitted; no second lookup). Only with a chosen number '
     'and no open record: the date typed for a new manifest (MFST_NBR empty) does not query'),
    ('PORT_CD WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P2110_PORT_CD'), None, False,
     [fos('SPSS2110.PORT_CD_WHEN_VALIDATE_ITEM(P_PORT_CD => :P2110_PORT_CD, P_PORT_NAME => :P2110_PORT_NAME);',
          I('PORT_CD'), I('PORT_NAME')),
      check('PORT_CD', 'PORT_CD_VALIDATION(P_PORT_CD => :P2110_PORT_CD)', I('PORT_CD'))],
     'VSSL_MFSTS.PORT_CD.WHEN-VALIDATE-ITEM (CGFK$CHK_VSSL_MFSTS_VM_SDP_FK)'),
    ('MFST_DT WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P2110_MFST_DT'), ('NOT_NULL', None), False,
     [check('MFST_DT', 'MFST_DT_VALIDATION(P_MFST_DT => :P2110_MFST_DT)', I('MFST_DT')),
      fos('SPSS2110.MFST_DT_WHEN_VALIDATE_ITEM(P_MFST_DT => :P2110_MFST_DT, P_MFST_TYPE => :P2110_MFST_TYPE, '
          'P_MFST_G_DT => :P2110_MFST_G_DT, P_MFST_YEAR => :P2110_MFST_YEAR);', I('MFST_DT', 'MFST_TYPE'),
          I('MFST_G_DT', 'MFST_YEAR'))],
     'VSSL_MFSTS.MFST_DT.WHEN-VALIDATE-ITEM + POST-CHANGE (MFST_G_DT)'),
    ('SHPG_AGNT_NBR WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P2110_SHPG_AGNT_NBR'), ('NOT_NULL', None), False,
     [fos('SPSS2110.SHPG_AGNT_NBR_VALIDATE_ITEM(P_SHPG_AGNT_NBR => :P2110_SHPG_AGNT_NBR, '
          'P_AGNT_ARBC_NAME => :P2110_AGNT_ARBC_NAME);', I('SHPG_AGNT_NBR'), I('AGNT_ARBC_NAME')),
      check('SHPG_AGNT_NBR', 'SHPG_AGNT_NBR_VALIDATION(P_SHPG_AGNT_NBR => :P2110_SHPG_AGNT_NBR, P_MFST_TYPE => :P2110_MFST_TYPE, '
            'P_EDI_START_DATE => :P2110_EDI_START_DATE)', I('SHPG_AGNT_NBR', 'MFST_TYPE', 'EDI_START_DATE'))],
     'VSSL_MFSTS.SHPG_AGNT_NBR.WHEN-VALIDATE-ITEM / KEY-NEXT-ITEM (also after the Popup LOV, PU CALL_AGNTS_LOV)'),
    ('SHIP_CD WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P2110_SHIP_CD'), ('NOT_NULL', None), False,
     [fos('SPSS2110.SHIP_CD_WHEN_VALIDATE_ITEM(P_PORT_CD => :P2110_PORT_CD, P_SHIP_CD => :P2110_SHIP_CD, '
          'P_VSSL_ARBC_NAME2 => :P2110_VSSL_ARBC_NAME2, P_VSSL_ARBC_NAME => :P2110_VSSL_ARBC_NAME, '
          'P_SHP_VSSL_ENG_NAME => :P2110_SHP_VSSL_ENG_NAME, P_SHP_NTLY_CTRY_CD => :P2110_SHP_NTLY_CTRY_CD, '
          'P_CRTY_ARBC_NAME => :P2110_CRTY_ARBC_NAME, P_TANKER_OWNER_ARBC_NAME => :P2110_TANKER_OWNER_ARBC_NAME, '
          'P_TANKER_OWNER_ENG_NAME => :P2110_TANKER_OWNER_ENG_NAME);', I('PORT_CD', 'SHIP_CD'),
          I('VSSL_ARBC_NAME2', 'VSSL_ARBC_NAME', 'SHP_VSSL_ENG_NAME', 'SHP_NTLY_CTRY_CD', 'CRTY_ARBC_NAME',
            'TANKER_OWNER_ARBC_NAME', 'TANKER_OWNER_ENG_NAME')),
      check('SHIP_CD', 'SHIP_CD_VALIDATION(P_PORT_CD => :P2110_PORT_CD, P_SHIP_CD => :P2110_SHIP_CD, '
            'P_MFST_TYPE => :P2110_MFST_TYPE, P_MFST_NBR => :P2110_MFST_NBR, P_MFST_STG_CD => :P2110_MFST_STG_CD, '
            'P_CHOSEN_FUN => :P2110_CHOSEN_FUN, P_TRNFRD_MFST => :P_TRNFRD_MFST)',
            I('PORT_CD', 'SHIP_CD', 'MFST_TYPE', 'MFST_NBR', 'MFST_STG_CD', 'CHOSEN_FUN'))],
     'VSSL_MFSTS.SHIP_CD.WHEN-VALIDATE-ITEM (PU DSP_SHIP_DATA; also after the Popup LOV, PU CALL_SHIPS_LOV)'),
    ('TRNFR_SRCE_PORT_CD WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P2110_TRNFR_SRCE_PORT_CD'), None, False,
     [fos('SPSS2110.TRNFR_PORT_WHEN_VALIDATE_ITEM(P_TRNFR_SRCE_PORT_CD => :P2110_TRNFR_SRCE_PORT_CD, '
          'P_TRNFR_PORT_NAME => :P2110_TRNFR_PORT_NAME);', I('TRNFR_SRCE_PORT_CD'), I('TRNFR_PORT_NAME')),
      check('TRNFR_SRCE_PORT_CD', 'TRNFR_SRCE_PORT_CD_VALIDATION(P_TRNFR_SRCE_PORT_CD => :P2110_TRNFR_SRCE_PORT_CD, '
            'P_MFST_TYPE => :P2110_MFST_TYPE, P_TRNFRD_MFST => :P_TRNFRD_MFST, P_CURR_PORT_CD => :P_CURR_PORT_CD)',
            I('TRNFR_SRCE_PORT_CD', 'MFST_TYPE'))],
     'VSSL_MFSTS.TRNFR_SRCE_PORT_CD.WHEN-VALIDATE-ITEM (name, 18-110)'),
    ('ARRVL_DT WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P2110_ARRVL_DT'), None, False,
     [check('ARRVL_DT', 'ARRVL_DT_VALIDATION(P_ARRVL_DT => :P2110_ARRVL_DT, P_UNLD_DT => :P2110_UNLD_DT, '
            'P_DPTR_DT => :P2110_DPTR_DT, P_MFST_DT => :P2110_MFST_DT, P_MFST_TYPE => :P2110_MFST_TYPE, '
            'P_CHOSEN_FUN => :P2110_CHOSEN_FUN, P_MFST_DT_CHK_DAYS => :P2110_MFST_DT_CHK_DAYS)',
            I('ARRVL_DT', 'UNLD_DT', 'DPTR_DT', 'MFST_DT', 'MFST_TYPE', 'CHOSEN_FUN', 'MFST_DT_CHK_DAYS'))],
     'VSSL_MFSTS.ARRVL_DT.WHEN-VALIDATE-ITEM'),
    ('UNLD_DT WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P2110_UNLD_DT'), None, False,
     [check('UNLD_DT', 'UNLD_DT_VALIDATION(P_UNLD_DT => :P2110_UNLD_DT, P_ARRVL_DT => :P2110_ARRVL_DT, '
            'P_MFST_DT => :P2110_MFST_DT, P_MFST_TYPE => :P2110_MFST_TYPE, P_CHOSEN_FUN => :P2110_CHOSEN_FUN, '
            'P_MFST_DT_CHK_DAYS => :P2110_MFST_DT_CHK_DAYS)',
            I('UNLD_DT', 'ARRVL_DT', 'MFST_DT', 'MFST_TYPE', 'CHOSEN_FUN', 'MFST_DT_CHK_DAYS'))],
     'VSSL_MFSTS.UNLD_DT.WHEN-VALIDATE-ITEM'),
    ('DPTR_DT WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P2110_DPTR_DT'), None, False,
     [check('DPTR_DT', 'DPTR_DT_VALIDATION(P_DPTR_DT => :P2110_DPTR_DT, P_ARRVL_DT => :P2110_ARRVL_DT, '
            'P_PORT_CD => :P2110_PORT_CD, P_MFST_TYPE => :P2110_MFST_TYPE, P_MFST_NBR => :P2110_MFST_NBR, '
            'P_MFST_DT => :P2110_MFST_DT, P_CHOSEN_FUN => :P2110_CHOSEN_FUN, P_MFST_DT_CHK_DAYS => :P2110_MFST_DT_CHK_DAYS)',
            I('DPTR_DT', 'ARRVL_DT', 'PORT_CD', 'MFST_TYPE', 'MFST_NBR', 'MFST_DT', 'CHOSEN_FUN', 'MFST_DT_CHK_DAYS'))],
     'VSSL_MFSTS.DPTR_DT.WHEN-VALIDATE-ITEM'),
    ('TANKER_NET_WT WHEN-VALIDATE-ITEM', 'change', ('ITEM', 'P2110_TANKER_NET_WT'), None, False,
     [check('TANKER_NET_WT', 'TANKER_NET_WT_VALIDATION(P_MFST_TYPE => :P2110_MFST_TYPE, '
            'P_TANKER_GROSS_WT => :P2110_TANKER_GROSS_WT, P_TANKER_NET_WT => :P2110_TANKER_NET_WT)',
            I('MFST_TYPE', 'TANKER_GROSS_WT', 'TANKER_NET_WT'))],
     'VSSL_MFSTS.TANKER_NET_WT.WHEN-VALIDATE-ITEM (18-140 / 18-145)'),
    # phase 2: the agent of the current MFST_FRAMES record (EXEC_FUNS: CURR_BLOCK = 'MFST_FRAMES' / :MFST_FRAMES.SHPG_AGNT_NBR)
    ('MFST_FRAMES SELECTION CHANGE', 'NATIVE_IG|REGION TYPE|interactivegridselectionchange', ('REGION', R_FRAMES), None, False,
     [dict(action='SET_VALUE', item='P2110_FRAME_AGNT_NBR', js=FRAME_AGENT_JS)],
     'MFST_FRAMES.WHEN-NEW-RECORD-INSTANCE (:GLOBAL.CURR_BLOCK / current agent of ACCPT_EXCESS_BLS, APPROVE_EXCESS_BLS, '
     'CALL_CNTNRS_LOV, CALL_BLS_LOV)'),
]
# functions of the side menu: code, kind, confirm text (CIC_AMSG 18-372 = STR.DISPARBMSG(18,372,'CONFIRM'))
#   kind RUN = submit EXECUTE_FUNCTION; LETTER = SUPPORT_ENTRY dialog first, then EXECUTE_FUNCTION when a letter came back;
#   CONFIRM_JS = submit EXECUTE_FUNCTION after a confirmation whose text names the selected agent (one line of JavaScript);
#   CALL = FOS SPSS2110.CALL_FUNCTION returns a URL that one line of JavaScript opens (phase 2: lists, modules, reports)
FUNCTIONS = [
    ('CD5_TRNFR2AGNT', 'RUN', None), ('CD10_TRNFR2REVIEW', 'RUN', None), ('CD15_BACK2AGNT', 'RUN', None),
    ('CD25_CRCT_UNLD_DT', 'RUN', None), ('UPDT_DPTR_DT', 'RUN', None), ('CD50_ACPT_MFST', 'RUN', None),
    ('UPDT_MFST_HDR', 'RUN', 18372), ('CHNG_ALL_MFST_DATA', 'RUN', 18372),
    ('SUP_CHNG_SHIP_CD', 'RUN', None), ('SUP_CHNG_VYG_NBR', 'RUN', None), ('SUP_CHNG_ARRVL_DT', 'RUN', None),
    ('SUP_CHNG_UNLD_DT', 'LETTER', None), ('SUP_CHNG_DPTR_DT', 'LETTER', None), ('SUP_RETURN_TO_MNFST', 'LETTER', None),
    # phase 2 (2026-11-30)
    ('ACCPT_EXCESS_BLS', 'CONFIRM_JS',
     "'هل أنت متأكد من رغبتك في تحويل جميع البوالص الزيادة للوكيل الى عادية ' + $v('P2110_FRAME_AGNT_NBR') + ' ؟ '"),
    ('APPROVE_EXCESS_BLS', 'CONFIRM_JS',
     "($v('P2110_FRAME_AGNT_NBR') ? 'هل أنت متأكد من رغبتك في قبول جميع البوالص الزيادة للوكيل ' + $v('P2110_FRAME_AGNT_NBR') "
     "+ ' ؟ ' : 'هل أنت متأكد من رغبتك في قبول جميع البوالص الزيادة للمانفيست ؟ ')"),
    ('ACCPT_TRNSFR_BLS', 'RUN', 'هل ترغب في قبول جميع البوالص المنقولة لجمرك آخر؟'),
    ('CD40_DSP_MFST_CNTNRS', 'CALL', None), ('CD45_DSP_MFST_BLS', 'CALL', None), ('DSP_MFST_ERRS', 'CALL', None),
    ('DISP_LPS', 'CALL', None), ('CD20_OPEN_DTLS_FRM', 'CALL', None), ('CD35_OPEN_PRMTS_FRM', 'CALL', None),
    ('DSP_MFST_STAT', 'CALL', None), ('DSP_BLS_DTLS', 'CALL', None), ('PRINT_MNFST_DTLS', 'CALL', None),
    ('PRINT_TRAVEL_PERMIT', 'CALL', None), ('PRINT_UNLOAD_PERMIT', 'CALL', None),
]
CALL_FUNCTION = ("SPSS2110.CALL_FUNCTION(FUNCTION_CODE => '%s', P_PORT_CD => :P2110_PORT_CD, P_MFST_TYPE => :P2110_MFST_TYPE, "
                 "P_MFST_NBR => :P2110_MFST_NBR, P_MFST_DT => :P2110_MFST_DT, P_MFST_STG_CD => :P2110_MFST_STG_CD, "
                 "P_FRAME_AGNT_NBR => :P2110_FRAME_AGNT_NBR, P_MODULE_ID => :P2110_MODULE_ID, "
                 "P_CURR_PORT_CD => :P_CURR_PORT_CD, APP_ID => :APP_ID, P_CALL_URL => :P2110_CALL_URL, "
                 "P_CALL_TARGET => :P2110_CALL_TARGET);")
CALL_OPEN_JS = ("if ($v('P2110_CALL_TARGET') === '_blank') { window.open($v('P2110_CALL_URL'), '_blank'); } "
                "else if ($v('P2110_CALL_URL')) { apex.navigation.redirect($v('P2110_CALL_URL')); }")
CONFIRM_372 = '&P2110_CONFIRM_372.'   # STR.DISPARBMSG(18,372,'CONFIRM'): text read at run time (computation)
SEARCH_SQL = '\n'.join([
    '-- one search text over every shown column; every row while the search text is empty (user request 2026-11-26).',
    '-- Block VSSL_MFSTS: WHERE PORT_CD = NVL(:PARAMETER.P_MFST_PORT_CD, PORT_CD) AND MFST_TYPE = NVL(:PARAMETER.P_MFST_TYPE,',
    '-- MFST_TYPE) ..., ORDER BY MFST_DT DESC, MFST_NBR DESC; POST-QUERY names (agent, ship).',
    '-- No ORDER BY and no grid sorting: the sort over every manifest took too long (user request 2026-11-30).',
    'SELECT x.*',
    "  FROM (SELECT TRANSLATE(ROWIDTOCHAR(vm.ROWID), '+/', '-_') AS row_id,   -- URL-safe: a '+' in f?p arrives as a space",
    '               vm.mfst_nbr, FORMS_APX.HIJRI_TEXT(vm.mfst_dt) AS mfst_dt, vm.port_cd, vm.shpg_agnt_nbr,',
    '               shag.agnt_arbc_name, vm.ship_cd, shp.vssl_arbc_name, vm.vyg_nbr, stg.rv_meaning AS mfst_stg_name',
    '          FROM vssl_mfsts vm, shpg_agnts shag, ships shp, cg_ref_codes stg',
    '         WHERE vm.mfst_type = NVL(:P_MFST_TYPE, 1)   -- :PARAMETER.P_MFST_TYPE, Initial Value 1',
    '           AND shag.shpg_agnt_nbr (+) = vm.shpg_agnt_nbr',
    '           AND shp.port_cd (+) = vm.port_cd AND shp.ship_cd (+) = vm.ship_cd',
    "           AND stg.rv_domain (+) = 'MFST_STATUS' AND stg.rv_low_value (+) = TO_CHAR(vm.mfst_stg_cd)) x",
    " WHERE (:P211001_SEARCH IS NULL OR INSTR(UPPER(x.mfst_nbr || '|' || x.mfst_dt || '|' || x.port_cd || '|' ||",
    "                   x.shpg_agnt_nbr || '|' || x.agnt_arbc_name || '|' || x.ship_cd || '|' || x.vssl_arbc_name || '|' ||",
    "                   x.vyg_nbr || '|' || x.mfst_stg_name), UPPER(TRIM(:P211001_SEARCH))) > 0)"])
SEARCH_COLUMNS = [   # name, heading, data type, kind
    ('ROW_ID', None, 'VARCHAR2', 'pk'), ('MFST_NBR', 'رقم المانفيست', 'NUMBER', 'link'),
    ('MFST_DT', 'تاريخ المانفيست', 'VARCHAR2', 'text'), ('PORT_CD', 'الجمرك', 'NUMBER', 'text'),
    ('SHPG_AGNT_NBR', 'الوكيل', 'NUMBER', 'text'), ('AGNT_ARBC_NAME', 'اسم الوكيل', 'VARCHAR2', 'text'),
    ('SHIP_CD', 'الباخرة', 'NUMBER', 'text'), ('VSSL_ARBC_NAME', 'اسم الباخرة', 'VARCHAR2', 'text'),
    ('VYG_NBR', 'رقم الرحلة', 'VARCHAR2', 'text'), ('MFST_STG_NAME', 'حالة المانفيست', 'VARCHAR2', 'text')]


# ----------------------------------------------------------------------------- display lists (phase 2, 2026-11-30)
# The LOV forms that EXEC_FUNS opens by CALL_FORM (CALL_CNTNRS_LOV, CALL_BLS_LOV, CALL_MFST_ERRS_LOV, CALL_LOAD_PERMITS_LOV)
# as read-only modal dialogs named after the LOV form (as 9001 SUPPORT_ENTRY), opened by SPSS2110.CALL_FUNCTION. The page
# items are the parameters SPSS2110 sends (Add_Parameter); the other LOV form parameters (P_SHPMT_TYPE, P_STRG_LOC_CD,
# P_FREE_CNTNRS_ONLY / P_ITEM_WT, P_STA_CD, P_DLVRY_PORT_CD, P_PNLTY_STA, P_OWNER_NBR, P_DLVY_ALWD, P_XPRT_OPEN, P_AGNT_NBR,
# P_PERMIT_NBR, P_STAT) are NULL for SPSS2110: their conditions are left out (a later caller adds the item + condition);
# NVL(:PARAMETER.X, column) of a missing parameter keeps its "column IS NOT NULL" effect.
LIST_KEYS = ['P_PORT_CD', 'P_MFST_TYPE', 'P_MFST_NBR', 'P_MFST_DT']
def list_where(alias, page):
    return ('       %s.port_cd = :P%d_P_PORT_CD AND %s.mfst_type = :P%d_P_MFST_TYPE AND %s.mfst_nbr = :P%d_P_MFST_NBR\n'
            '   AND %s.mfst_dt = FORMS_APX.HIJRI_TEXT_TO_DATE(:P%d_P_MFST_DT)') % (alias, page, alias, page, alias, page, alias, page)
LIST_DIALOGS = [
    dict(page=9002, form='LOV_VSSL_CNTNRS', title='قائمة الحاويـــات', width=1000, keys=LIST_KEYS + ['P_SHPG_AGNT_NBR'],
         caller='PU CALL_CNTNRS_LOV (CD40_DSP_MFST_CNTNRS; P_SHPG_AGNT_NBR when CURR_BLOCK = MFST_FRAMES)',
         block='VSSLCNTR', src='LOV_VSSL_CNTNRS.VSSLCNTR (VSSL_CNTNRS, WHERE of the block, ORDER BY CNTNR_SEQ; POST-QUERY '
                              'CGFK$QRY_VSSLCNTR_VC_SHAG_FK / VC_CT_FK)',
         sql='\n'.join([
             'SELECT ROWIDTOCHAR(vc.ROWID) AS row_id, vc.cntnr_seq, vc.cntnr_mrk, l_cntt.cntnr_type AS l_cntt_cntnr_type,',
             '       l_shag.agnt_arbc_name AS l_shag_agnt_arbc_name',
             '  FROM vssl_cntnrs vc, cntnr_types l_cntt, shpg_agnts l_shag',
             ' WHERE' + list_where('vc', 9002)[6:],
             '   AND vc.shpg_agnt_nbr LIKE NVL(:P9002_P_SHPG_AGNT_NBR, vc.shpg_agnt_nbr)',
             '   AND vc.shpmt_type_cd IS NOT NULL      -- LIKE NVL(:PARAMETER.P_SHPMT_TYPE, SHPMT_TYPE_CD), not sent',
             '   AND vc.strg_loc_cd IS NOT NULL        -- LIKE NVL(:PARAMETER.P_STRG_LOC_CD, STRG_LOC_CD), not sent',
             '   AND l_cntt.cntnr_type_cd (+) = vc.cntnr_type_cd',
             '   AND l_shag.shpg_agnt_nbr (+) = vc.shpg_agnt_nbr',
             ' ORDER BY vc.cntnr_seq']),
         cols=[('ROW_ID', None, 'VARCHAR2', 'pk'), ('CNTNR_SEQ', 'مسلسل الحاوية', 'NUMBER', 'text'),
               ('CNTNR_MRK', 'العلامة المميزة', 'VARCHAR2', 'text'), ('L_CNTT_CNTNR_TYPE', 'نوعها', 'VARCHAR2', 'text'),
               ('L_SHAG_AGNT_ARBC_NAME', 'وكيل الشحن', 'VARCHAR2', 'text')]),
    dict(page=9003, form='LOV_VSSL_BLS', title='قائمة البـــوالص', width=1100,
         keys=LIST_KEYS + ['P_SHPG_AGNT_NBR', 'P_OWNER_NBR'],
         caller='PU CALL_BLS_LOV (CD45_DSP_MFST_BLS; P_SHPG_AGNT_NBR when CURR_BLOCK = MFST_FRAMES); SPSS2120 DSP_OWNER_BLS / '
                'DSP_OWNER_CNTNRS (P_OWNER_NBR, added 2026-11-30)',
         block='LOV_VSSL_BLS', src='LOV_VSSL_BLS.LOV_VSSL_BLS (VSSL_BLS, WHERE of the block, ORDER BY BL_SEQ; POST-QUERY '
                                   'CGFK$QRY_LOV_VSSL_BLS_VB_SHAG_ / VB_BO_FK)',
         sql='\n'.join([
             'SELECT ROWIDTOCHAR(vb.ROWID) AS row_id, vb.bl_seq, vb.bl_nbr, l_bo.owner_name AS l_bo_owner_name,',
             '       l_bo.owner_eng_name AS l_bo_owner_eng_name, vb.bl_cntnrs_qty, vb.bl_tot_items,',
             '       l_shag.agnt_arbc_name AS l_shag_agnt_arbc_name',
             '  FROM vssl_bls vb, bl_owners l_bo, shpg_agnts l_shag',
             ' WHERE' + list_where('vb', 9003)[6:],
             '   AND vb.shpg_agnt_nbr = NVL(:P9003_P_SHPG_AGNT_NBR, vb.shpg_agnt_nbr)',
             '   AND (vb.owner_nbr = :P9003_P_OWNER_NBR OR :P9003_P_OWNER_NBR IS NULL)   -- SPSS2120 DSP_OWNER_BLS',
             '   AND vb.bl_sta_cd IS NOT NULL          -- = NVL(:PARAMETER.P_STA_CD, BL_STA_CD), not sent',
             '   AND l_bo.port_cd (+) = vb.port_cd AND l_bo.mfst_type (+) = vb.mfst_type AND l_bo.mfst_nbr (+) = vb.mfst_nbr',
             '   AND l_bo.mfst_dt (+) = vb.mfst_dt AND l_bo.owner_nbr (+) = vb.owner_nbr',
             '   AND l_shag.shpg_agnt_nbr (+) = vb.shpg_agnt_nbr',
             ' ORDER BY vb.bl_seq']),
         cols=[('ROW_ID', None, 'VARCHAR2', 'pk'), ('BL_SEQ', 'مسلسل البوليصة', 'NUMBER', 'text'),
               ('BL_NBR', 'الرقم الأصلي', 'VARCHAR2', 'text'), ('L_BO_OWNER_NAME', 'مالك البوليصة', 'VARCHAR2', 'text'),
               ('L_BO_OWNER_ENG_NAME', 'مالك انجليزى', 'VARCHAR2', 'text'), ('BL_CNTNRS_QTY', 'عدد الحاويات', 'NUMBER', 'text'),
               ('BL_TOT_ITEMS', 'عدد الأصناف', 'NUMBER', 'text'), ('L_SHAG_AGNT_ARBC_NAME', 'وكيل الشحن', 'VARCHAR2', 'text')]),
    dict(page=9004, form='LOV_SEA_MFST_LOG', title='قائمة أخطاء المانفست', width=1000, keys=LIST_KEYS,
         caller='PU CALL_MFST_ERRS_LOV (DSP_MFST_ERRS when SEA_SHPMT.REVIEW_MFST_DATA = 0)',
         block='SEA_MFST_ERRS', src='LOV_SEA_MFST_LOG.SEA_MFST_ERRS (WHERE of the block, ORDER BY BL_SEQ, CNTNR_SEQ)',
         sql='\n'.join([
             'SELECT ROWIDTOCHAR(sme.ROWID) AS row_id, sme.bl_seq, sme.cntnr_seq, sme.err_desc',
             '  FROM sea_mfst_errs sme',
             ' WHERE' + list_where('sme', 9004)[6:],
             ' ORDER BY sme.bl_seq, sme.cntnr_seq']),
         cols=[('ROW_ID', None, 'VARCHAR2', 'pk'), ('BL_SEQ', 'م بوليصة', 'NUMBER', 'text'),
               ('CNTNR_SEQ', 'م حاوية', 'NUMBER', 'text'), ('ERR_DESC', 'وصف الخطأ', 'VARCHAR2', 'text')]),
    dict(page=9005, form='LOV_SEA_LOAD_PERMITS', title='قائمة تصاريح تحميل المسافنة', width=1100, keys=LIST_KEYS,
         caller='PU CALL_LOAD_PERMITS_LOV (DISP_LPS when the manifest has load permits)',
         block='LOAD_PERMITS', src='LOV_SEA_LOAD_PERMITS.LOAD_PERMITS (WHERE of the block, ORDER BY PERMIT_DT DESC, PERMIT_NBR '
                                   'DESC; POST-QUERY CGFK$QRY_LOAD_PERMITS_LP_VM_FK; PYMT_STA_CD list = CG_REF_CODES PYMT_STATUS)',
         sql='\n'.join([
             'SELECT ROWIDTOCHAR(lp.ROWID) AS row_id, lp.permit_nbr, FORMS_APX.HIJRI_TEXT(lp.permit_dt) AS permit_dt,',
             '       lp.mfst_nbr, FORMS_APX.HIJRI_TEXT(lp.mfst_dt) AS mfst_dt, l_shp.vssl_arbc_name AS l_shp_vssl_arbc_name,',
             '       stat.rv_meaning AS pymt_sta_cd, lp.permit_dt AS permit_dt_order',
             '  FROM load_permits lp, vssl_mfsts vm, ships l_shp, cg_ref_codes stat',
             ' WHERE lp.port_cd = NVL(:P9005_P_PORT_CD, lp.port_cd) AND lp.mfst_type = NVL(:P9005_P_MFST_TYPE, lp.mfst_type)',
             '   AND lp.mfst_nbr = NVL(:P9005_P_MFST_NBR, lp.mfst_nbr)',
             '   AND lp.mfst_dt = NVL(FORMS_APX.HIJRI_TEXT_TO_DATE(:P9005_P_MFST_DT), lp.mfst_dt)',
             '   AND lp.shpg_agnt_nbr IS NOT NULL      -- = NVL(:PARAMETER.P_AGNT_NBR, SHPG_AGNT_NBR), not sent',
             '   AND lp.pymt_sta_cd IS NOT NULL        -- = NVL(:PARAMETER.P_STAT, PYMT_STA_CD), not sent',
             '   AND vm.port_cd (+) = lp.port_cd AND vm.mfst_type (+) = lp.mfst_type AND vm.mfst_nbr (+) = lp.mfst_nbr',
             '   AND vm.mfst_dt (+) = lp.mfst_dt',
             '   AND l_shp.port_cd (+) = vm.port_cd AND l_shp.ship_cd (+) = vm.ship_cd',
             "   AND stat.rv_domain (+) = 'PYMT_STATUS' AND stat.rv_low_value (+) = TO_CHAR(lp.pymt_sta_cd)",
             ' ORDER BY lp.permit_dt DESC, lp.permit_nbr DESC']),
         cols=[('ROW_ID', None, 'VARCHAR2', 'pk'), ('PERMIT_NBR', 'رقم تصريح التحميل', 'NUMBER', 'text'),
               ('PERMIT_DT', 'تاريخ التصريح', 'VARCHAR2', 'text'), ('MFST_NBR', 'رقم المانفيست', 'NUMBER', 'text'),
               ('MFST_DT', 'تاريخ المانفيست', 'VARCHAR2', 'text'), ('L_SHP_VSSL_ARBC_NAME', 'اسم الباخرة', 'VARCHAR2', 'text'),
               ('PYMT_STA_CD', 'حالة السداد', 'VARCHAR2', 'text'), ('PERMIT_DT_ORDER', None, 'DATE', 'hidden')]),
]

# ============================================================================= helpers (as gen_apex_impr1130.py)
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
        p += [('p_field_template', fid('LABEL_REQ' if it.get('req') else 'LABEL_OPT')), ('p_item_template_options', q(ITEM_OPTS))]
    if it.get('tag'):
        p.append(('p_tag_attributes', q(it['tag'])))
    elif it.get('hijri'):
        p.append(('p_tag_attributes', q(HIJRI_PLACEHOLDER)))
    p.append(('p_is_persistent', q(it.get('persistent', 'N'))))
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
        if it.get('outputs'):  # LOV form filling a key + :GLOBAL values (user decision 2026-12-02, as gen_apex_spss3130.py):
            # a repeating value (the manifest number) -> no manual entry, typing opens the list searched by it
            p += [('p_attribute_04', q('N')), ('p_attribute_05', q('Y')), ('p_attribute_10', q(it['outputs']))]
            UNCERTAIN.add('Popup LOV p_attribute_10 Additional Outputs COLUMN:ITEM,... (21.2 plugin attribute 10 '
                          'confirmed in apex_21.2 f4411.sql; not used in f345 / f202604)')
    elif k == 'NATIVE_RADIOGROUP':
        p += [('p_attribute_01', q('2')), ('p_attribute_02', q('NONE'))]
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
    elif selection and selection[0] == 'REGION':
        prm += [('p_triggering_element_type', q('REGION')), ('p_triggering_region_id', ref(selection[1]))]
        UNCERTAIN.add('IG Selection Change DA: p_triggering_element_type REGION + p_bind_event_type '
                      "'NATIVE_IG|REGION TYPE|interactivegridselectionchange' (21.2 export form; not in f345)")
    if condition:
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
        prm = [('p_id', ref(key)), ('p_name', q(c)), ('p_static_id', q(c)), ('p_source_type', q('DB_COLUMN')),
               ('p_source_expression', q(c)), ('p_data_type', q(dt)), ('p_is_query_only', 'false')]   # Static ID = name (user 2026-12-03)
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

# ----------------------------------------------------------------------------- editable grid (as gen_apex_impr1140.py)
FILTER = [('p_enable_filter', 'true'), ('p_filter_operators', q('C:S:CASE_INSENSITIVE:REGEXP')), ('p_filter_is_required', 'false'),
          ('p_filter_text_case', q('MIXED')), ('p_filter_lov_type', q('NONE')), ('p_use_as_row_header', 'false'),
          ('p_enable_sort_group', 'true'), ('p_enable_control_break', 'true'), ('p_enable_hide', 'true')]

def grid_column(rk, c, seq):
    """c: name, kind (HIDDEN / TEXT / POPUP / DISPLAY), data_type, heading, pk, req, maxlen, lov_key, default_item,
       query_only, read_only, comment"""
    key = '%s:col:%s' % (rk, c['name'])
    nid(key, 2)
    # Static ID = the column name on every column: the Additional Outputs of a grid Popup LOV (LOV_COLUMN:STATIC_ID) find
    # their target column by its Static ID (user 2026-12-03: "you have always to set static id same name")
    p = [('p_id', ref(key)), ('p_name', q(c['name'])), ('p_static_id', q(c['name'])), ('p_source_type', q('DB_COLUMN')),
         ('p_source_expression', q(c['name'])),
         ('p_data_type', q(c['data_type'])), ('p_is_query_only', 'true' if c.get('query_only') else 'false')]
    k = c['kind']
    if k == 'HIDDEN':
        p += [('p_item_type', q('NATIVE_HIDDEN')), ('p_display_sequence', str(seq)), ('p_attribute_01', q('Y')),
              ('p_use_as_row_header', 'false'), ('p_enable_sort_group', 'false'),
              ('p_is_primary_key', 'true' if c.get('pk') else 'false'), ('p_duplicate_value', 'true'), ('p_include_in_export', 'false')]
    else:
        item_type = dict(TEXT='NATIVE_TEXT_FIELD', POPUP='NATIVE_POPUP_LOV', DISPLAY='NATIVE_DISPLAY_ONLY',
                         SELECT='NATIVE_SELECT_LIST', OUTPUT='NATIVE_TEXT_FIELD')[k]
        p += [('p_item_type', q(item_type)), ('p_heading', q(c['heading'])), ('p_heading_alignment', q('CENTER')),
              ('p_display_sequence', str(seq)), ('p_value_alignment', q('CENTER'))]
        if k == 'TEXT':
            p += [('p_attribute_01', q('N')), ('p_attribute_02', q('N')), ('p_attribute_04', q('TEXT')), ('p_attribute_05', q('BOTH'))]
            if c['data_type'] == 'NUMBER':
                p.append(('p_item_css_classes', q(number_only.add_class(None))))
        elif k == 'POPUP':        # as AGR1100 page 11100 column CTRY_CD
            p += [('p_attribute_01', q('POPUP')), ('p_attribute_02', q('FIRST_ROWSET')), ('p_attribute_03', q('N')),
                  ('p_attribute_04', q('N')), ('p_attribute_05', q('N'))]
            if c.get('outputs'):  # the name of the chosen row into a column of the same row (Additional Outputs LOV_COL:COLUMN):
                # the LOV form returned it with the key, no second lookup (user decision 2026-12-02; review 2026-12-03,
                # user report "popup lov additional outputs in interactive grid not work")
                p.append(('p_attribute_10', q(c['outputs'])))
                UNCERTAIN.add('IG Popup LOV column p_attribute_10 Additional Outputs LOV_COLUMN:GRID_COLUMN (same attribute as '
                              'the page item, 21.2 f4411.sql; first grid use in the project)')
        elif k == 'DISPLAY':
            p += [('p_attribute_02', q('VALUE')), ('p_attribute_05', q('PLAIN'))]
        elif k == 'OUTPUT':       # a value set in the row (Additional Output / column DA): a Display Only or Query Only
            # column cannot take a value (user 2026-12-03) -> readonly Text Field, not typeable (CLAUDE.md 4c.3b rule of items)
            p += [('p_attribute_01', q('N')), ('p_attribute_02', q('N')), ('p_attribute_04', q('TEXT')), ('p_attribute_05', q('BOTH')),
                  ('p_item_attributes', q('readonly tabindex="-1"')), ('p_is_required', 'false')]
            UNCERTAIN.add('IG column Custom Attributes p_item_attributes readonly tabindex="-1" (Text Field set by Additional '
                          'Outputs / a column DA; not in f345 / f202604)')
        elif k == 'SELECT':
            p += [('p_lov_type', q('SHARED')), ('p_lov_id', lov_ref(c['lov_key'])), ('p_lov_display_extra', 'false'),
                  ('p_lov_display_null', 'false')]
            UNCERTAIN.add('IG Select List column on a shared LOV without null entry (VISA_TYPE_CD; not in f345)')
        if k in ('TEXT', 'POPUP', 'SELECT'):
            p.append(('p_is_required', 'true' if c.get('req') else 'false'))
        if c.get('maxlen'):
            p.append(('p_max_length', str(c['maxlen'])))
        if k == 'POPUP':
            p += [('p_lov_type', q('SHARED')), ('p_lov_id', lov_ref(c['lov_key'])), ('p_lov_display_extra', 'false'),
                  ('p_lov_display_null', 'true')]
            UNCERTAIN.add('IG popup LOV column on a shared LOV: p_lov_type => SHARED + p_lov_id (f345 shows only SQL_QUERY; '
                          'IMPR1120 / IMPR1140 use it)')
        p += FILTER + [('p_is_primary_key', 'false')]
    if c.get('cascade'):         # LOV of the row's parent column (FRGN_PORT_CD: ports of CTRY_CD)
        p += [('p_lov_cascade_parent_items', q(c['cascade'])), ('p_ajax_items_to_submit', q(c['cascade'])),
              ('p_ajax_optimize_refresh', 'true')]
        UNCERTAIN.add('IG popup LOV column with a cascading parent column (p_lov_cascade_parent_items, p_ajax_items_to_submit; not in f345)')
    if c.get('default'):         # Forms Initial Value
        p += [('p_default_type', q('STATIC')), ('p_default_expression', q(c['default']))]
        UNCERTAIN.add('IG column static default: p_default_type => STATIC + p_default_expression (Forms Initial Value)')
    if c.get('default_item'):    # master key from the master form item (Forms CopyValueFrom)
        p += [('p_default_type', q('ITEM')), ('p_default_expression', q(c['default_item']))]
        UNCERTAIN.add('IG column default from a page item: p_default_type => ITEM + p_default_expression (as IMPR1140)')
    if k != 'HIDDEN':
        p += [('p_duplicate_value', 'true'), ('p_include_in_export', 'true')]
    if c.get('read_only'):
        p += [('p_readonly_condition_type', q('EXPRESSION')), ('p_readonly_condition', lit(c['read_only'])),
              ('p_readonly_condition2', q('PLSQL')), ('p_readonly_for_each_row', 'true')]
        UNCERTAIN.add('IG column read-only condition for each row (p_readonly_condition*, :ROW_ID IS NOT NULL; as IMPR1140)')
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

def grid(rk, uid, edit_ops, cols, hidden, empty_msg, rows):
    gk, rpk, vk = rk + ':ig', rk + ':igr', rk + ':igv'
    nid(gk, 3); nid(rpk, 3); nid(vk, 3)
    out = [call('create_interactive_grid', [
        ('p_id', ref(gk)), ('p_internal_uid', uid), ('p_is_editable', 'true'), ('p_edit_operations', q(edit_ops)),
        ('p_lost_update_check_type', q('VALUES')), ('p_add_row_if_empty', 'false'), ('p_submit_checked_rows', 'false'),
        # MFST_FRAMES: no automatic first-row selection - a selected row is the Forms 'cursor in MFST_FRAMES' of
        # ACCPT_EXCESS_BLS / APPROVE_EXCESS_BLS / CD40 / CD45 (DA MFST_FRAMES SELECTION CHANGE), phase 2
        ('p_lazy_loading', 'false'), ('p_requires_filter', 'false'),
        ('p_select_first_row', 'false' if rk == R_FRAMES else 'true'),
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
    # a tab page of a Tabs Container: template Blank with Attributes (the tab shows the title), as the real 21.2 export
    # f202604 (page 2210 D2210_TP1); review 2026-12-03, user report "tabs not work"
    p += [('p_region_css_classes', q('zatca-forms cg-form')), ('p_region_template_options', q('#DEFAULT#')),
          ('p_plug_template', fid('BLANK') if parent else fid('REGION_GRID')), ('p_plug_display_sequence', str(seq)),
          ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')), ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML'))]
    if condition:
        p += [('p_plug_display_condition_type', q('EXPRESSION')), ('p_plug_display_when_condition', q(condition)),
              ('p_plug_display_when_cond2', q('PLSQL'))]
        UNCERTAIN.add('region display condition EXPRESSION + p_plug_display_when_cond2 PLSQL (tab pages of SPSS2110)')
    p.append(('p_plug_comment', src(comment)))
    return call('create_page_plug', p)

def gen():
    out = []
    W = out.append
    W('''-- =============================================================================
-- REVIEW BEFORE IMPORT
-- File        : apex/SPSS2110/f345_spss2110.sql
-- Generated by: Claude Code (scripts/gen_apex_spss2110.py, step 04) from
--               analysis/SPSS2110/SPSS2110_apex_page_spec.md, %s, form SPSS2110 (المانفيست), phases 1 and 2
-- Target      : Oracle APEX 21.2 (export version 2021.10.15), Oracle Database 12.1.0.2,
--               application 203530 (SPSS) built from the reference application f345 (apex/Reference/f345.sql)
-- Standard    : CLAUDE.md 4b / 4c / 4d, docs/f345_reference_standard.md 3-9: editable native Form region on
--               VSSL_MFSTS (key ROWID, i:u) with its tab pages, 4 editable Interactive Grids (IG DML in PL/SQL) in a
--               Tabs Container, shared LOVs on LOV_APX, FOS + native dynamic actions, one-line calls into package
--               SPSS2110 (version 002), FORMS_APX (004) and SUPPORT_ENTRY (003). No JavaScript file, no AJAX callback.
-- Contents    : component export INTO application 203530: 8 application items, %d LOVs, %d Text Messages,
--               pages 2110 (main), 211001 (search) and the display-list dialogs 9002 LOV_VSSL_CNTNRS, 9003 LOV_VSSL_BLS,
--               9004 LOV_SEA_MFST_LOG, 9005 LOV_SEA_LOAD_PERMITS. Reuses the page group SPSS (SPSS1100) and the LOVs LOV_SD_PORTS,
--               LOV_COUNTRIES. Imported through the full application apex/f203530_full.sql only.
-- Placeholders: __WORKSPACE_ID__, __APP_ID__, __SCHEMA_NAME__, __ID_OFFSET__ (filled by scripts/build_full_app.py)
-- WARNING     : generated wwv_flow_api code is not an officially supported way to build APEX
--               applications. Import into a DEV workspace first, back up the application,
--               review every page in Page Designer.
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
''' % (DATE, len(LOVS), len(MESSAGES)))
    # ---------------------------------------------------------------- application items (spec 13)
    b = []
    for name, s in APP_ITEMS:
        key = '%d:app:%s' % (SHARED_BASE, name)
        nid(key, 7)
        b.append(call('create_flow_item', [('p_id', ref(key)), ('p_name', q(name)), ('p_protection_level', q('I')),
                                           ('p_item_comment', q('Source: SPSS2110 ' + s + ' / spec 13'))]))
    W(block('application/shared_components/logic/application_items', '\n'.join(b)))
    # ---------------------------------------------------------------- shared LOVs and Text Messages (spec 6, 11)
    UNCERTAIN.add(lov_apx.UNCERTAIN)
    for name, sql, cols, s in LOVS:
        key = '%d:lov:%s' % (SHARED_BASE, name)
        nid(key, 5)
        b = [call('create_list_of_values', [('p_id', ref(key)), ('p_lov_name', q(name))] + lov_apx.lov_attributes(sql, q),
                  'Source: SPSS2110 ' + s + ' / spec 6')]
        for i, (c, h, dt, visible) in enumerate(lov_apx.column_definitions(cols)):
            ck = '%d:lovc:%s:%s' % (SHARED_BASE, name, c)
            nid(ck, 6)
            b.append(call('create_list_of_values_cols', [
                ('p_id', ref(ck)), ('p_lov_id', ref(key)), ('p_query_column_name', q(c)),
                ('p_heading', q(h)), ('p_display_sequence', str((i + 1) * 10)), ('p_data_type', q(dt))]
                + lov_apx.column_attributes(visible)))
        W(block('application/shared_components/user_interface/lovs/' + name.lower(), '\n'.join(b)))
    for name, text, s in MESSAGES:
        key = '%d:msg:%s' % (SHARED_BASE, name)
        nid(key, 3)
        W(block('application/shared_components/globalization/messages/' + name.lower(),
                call('create_message', [('p_id', ref(key)), ('p_name', q(name)),
                                        ('p_message_language', q('ar-sa')), ('p_message_text', q(text))],
                     'Source: SPSS2110.%s (constraint %s) / spec 11' % (s, name))))
    UNCERTAIN.add('wwv_flow_api.create_message (Text Message; f345 has none; IMPR1110 / IMPR1120 / IMPR1140 use it) - p_message_language ar-sa')

    # ---------------------------------------------------------------- page 2110
    P = []
    A = P.append
    A('wwv_flow_api.remove_page (p_flow_id=>wwv_flow.g_flow_id, p_page_id=>%d);' % PG)
    A(call('create_page', [
        ('p_id', str(PG)), ('p_user_interface_id', fid('UI')), ('p_name', q(FORM)), ('p_alias', q(FORM)),
        ('p_step_title', q('&SYS_ANAME.')), ('p_warn_on_unsaved_changes', q('Y')), ('p_autocomplete_on_off', q('OFF')),
        ('p_group_id', 'wwv_flow_api.id(%s)' % PAGE_GROUP_SPSS), ('p_step_template', fid('PAGE_MAIN')),
        ('p_page_css_classes', q('zf')), ('p_page_template_options', q('#DEFAULT#')), ('p_protection_level', q('C')),
        ('p_page_comment', src('SPSS2110.fmb (window CGSO$WINDOW_1, canvases CG$PAGE_1, CG$TAB_1, CG$M_TAB_1) / spec 2')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: SPSS2110.fmb - spec 2 / f345 standard 4'))
    hero = ('<div class="cg-hero-row"><div class="cg-hero-top"><span class="cg-hero-ic fa fa-ship" aria-hidden="true"></span>'
            '<div><div class="cg-hero-k">المنافيست البحرية</div><div class="cg-hero-t">&P2110_HERO_TITLE.</div>'
            '<div class="cg-hero-d">بيانات المانفيست ومحتوياته والركاب ومسار الرحلة ومتعهدي التفريغ</div></div></div></div>')
    nid('2110:plug:HERO', 1)
    A(call('create_page_plug', [
        ('p_id', ref('2110:plug:HERO')), ('p_plug_name', q('الهيدر')), ('p_region_name', q('VSSL_MFSTS_HERO')),
        ('p_region_css_classes', q('cg-hero')), ('p_region_template_options', q('#DEFAULT#')), ('p_plug_template', fid('REGION_HERO')),
        ('p_plug_display_sequence', '5'), ('p_plug_source', q(hero)), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')), ('p_plug_comment', src('SPSS2110.TITLE (OLB) -> f345 hero / spec 3'))]))
    nid(R_FORM, 1)
    A(call('create_page_plug', [
        ('p_id', ref(R_FORM)), ('p_plug_name', q('المانفيست')), ('p_region_name', q('VSSL_MFSTS')),
        ('p_region_css_classes', q('zatca-forms cg-form cg-card')), ('p_region_template_options', q('#DEFAULT#')),
        ('p_plug_template', fid('REGION_FORM')), ('p_plug_display_sequence', '10'), ('p_query_type', q('TABLE')),
        ('p_query_table', q('VSSL_MFSTS')), ('p_include_rowid_column', 'true'), ('p_is_editable', 'true'),
        ('p_edit_operations', q('i:u')), ('p_plug_source_type', q('NATIVE_FORM')), ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')),
        ('p_plug_comment', src('SPSS2110.VSSL_MFSTS (master, single record; WHERE on the manifest type, ORDER BY MFST_DT DESC, '
                               'MFST_NBR DESC; insert, update; Delete Allowed = false; key mode ROWID) / spec 3'))]))
    UNCERTAIN.add('ROWID primary key of the Form region: p_include_rowid_column, item source ROWID / p_source_data_type ROWID (as IMPR1110 / IMPR1140)')
    # header tab canvas CG$TAB_1: Tabs Container with three static tab pages; their items keep the Form region as source
    nid(R_TABS, 1)
    A(call('create_page_plug', [
        ('p_id', ref(R_TABS)), ('p_plug_name', q('بيانات المانفيست')), ('p_region_name', q('CG_TAB_1')),
        ('p_region_template_options', q(TABS_OPTIONS)), ('p_plug_template', fid('REGION_TABS')), ('p_plug_display_sequence', '20'),
        ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')), ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')),
        ('p_plug_comment', src('SPSS2110 tab canvas CG$TAB_1 (CG$TAB_PAGE_1 / 2 / 3) / spec 3'))]))
    UNCERTAIN.add('Tabs Container region (template 11621923018393869712) with sub-regions (p_parent_plug_id; as IMPR1140)')
    A(static_region(R_TAB1, 'وسيلة النقل', 'CG_TAB_PAGE_1', 10, R_TABS, 'SPSS2110 tab page CG$TAB_PAGE_1 / spec 3'))
    A(static_region(R_TAB2, 'البترول', 'CG_TAB_PAGE_2', 20, R_TABS,
                    'SPSS2110 tab page CG$TAB_PAGE_2 (visible for oil manifests only - WHEN-NEW-FORM-INSTANCE) / spec 3',
                    ':P2110_MFST_TYPE = 3'))
    A(static_region(R_TAB3, 'بيانات التبادل الإلكتروني', 'CG_TAB_PAGE_3', 30, R_TABS,
                    'SPSS2110 tab page CG$TAB_PAGE_3 (visible for EDI manifests - VSSL_MFSTS.WHEN-NEW-RECORD-INSTANCE) / spec 3',
                    ':P2110_EDI_ACCOUNT_ID IS NOT NULL'))
    # detail tab canvas CG$M_TAB_1: Tabs Container with the four grids, once the manifest is stored
    nid(R_MTABS, 1)
    A(call('create_page_plug', [
        ('p_id', ref(R_MTABS)), ('p_plug_name', q('تفاصيل المانفيست')), ('p_region_name', q('CG_M_TAB_1')),
        ('p_region_template_options', q(TABS_OPTIONS)), ('p_plug_template', fid('REGION_TABS')), ('p_plug_display_sequence', '30'),
        ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS')), ('p_attribute_01', q('N')), ('p_attribute_02', q('HTML')),
        ('p_plug_display_condition_type', q('ITEM_IS_NOT_NULL')), ('p_plug_display_when_condition', q('P0_PAGE_PK')),
        ('p_plug_comment', src('SPSS2110 tab canvas CG$M_TAB_1 (WHEN-TAB-PAGE-CHANGED, CGLT$TAB_BLOCKS); the details need the '
                               'stored manifest (copy-value-from master keys) / spec 3'))]))
    UNCERTAIN.add('IG region display condition ITEM_IS_NOT_NULL P0_PAGE_PK (as the IMPR1140 tabs region)')
    for g in GRIDS:
        rk = g['key']
        nid(rk, 1)
        p = [('p_id', ref(rk)), ('p_plug_name', q(g['title'])), ('p_region_name', q(g['block'])), ('p_parent_plug_id', ref(R_MTABS)),
             ('p_region_css_classes', q('cg-card cg-grid')), ('p_region_template_options', q('#DEFAULT#:t-Region--noPadding')),
             ('p_plug_template', fid('REGION_GRID')), ('p_plug_display_sequence', str(g['seq'])), ('p_query_type', q('SQL')),
             ('p_plug_source', lit(g['sql'])), ('p_plug_source_type', q('NATIVE_IG')), ('p_ajax_items_to_submit', q(g['items'])),
             ('p_plug_query_options', q('DERIVED_REPORT_COLUMNS'))]
        if g.get('display'):
            p += [('p_plug_display_condition_type', q('EXPRESSION')), ('p_plug_display_when_condition', q(g['display'])),
                  ('p_plug_display_when_cond2', q('PLSQL'))]
        p.append(('p_plug_comment', src(g['src'] + ' / spec 3')))
        A(call('create_page_plug', p))
        for c in grid_row_columns(rk):
            A(c)
        for i, c in enumerate(g['cols']):
            A(grid_column(rk, c, (i + 3) * 10))
        for c in grid(rk, g['uid'], g['ops'], ['APEX$ROW_ACTION', 'APEX$ROW_SELECTOR'] + [c['name'] for c in g['cols']],
                      g['hidden'], g['empty'], rows=g['rows']):
            A(c)
    nid('2110:branch:STAY', 3)
    A(call('create_page_branch', [
        ('p_id', ref('2110:branch:STAY')), ('p_branch_name', q('SPSS2110 - stay in the form')),
        ('p_branch_action', q('f?p=&APP_ID.:2110:&SESSION.::&DEBUG.:::&success_msg=#SUCCESS_MSG#')),
        ('p_branch_point', q('AFTER_PROCESSING')), ('p_branch_type', q('REDIRECT_URL')), ('p_branch_sequence', '20'),
        ('p_branch_comment', src('Forms stays on the record after COMMIT, EXECUTE_QUERY and the functions (P0_PAGE_PK kept, '
                                 'set by EXECUTE-QUERY / AFTER INSERT) / spec 12'))]))
    UNCERTAIN.add('NATIVE_FORM region p_edit_operations => i:u (block VSSL_MFSTS Delete Allowed = false)')
    # items (spec 4)
    seq = 0
    for region, name, col, kind, label, dt, newline, span, x in ITEMS:
        seq += 10
        it = dict(name=PI + name, kind=kind, label=label, newline=newline, span=span, column=col, data_type=dt,
                  region=region, comment='Source: %s.%s' % (FORM, x['src']), **{k: v for k, v in x.items() if k != 'src'})
        A(page_item(PG, R_FORM, seq, it, form_region=True))
    UNCERTAIN.add('Form region items shown in tab sub-regions: p_item_plug_id = tab page, p_item_source_plug_id = VSSL_MFSTS')
    seq = 1000
    for name, col, dt, vp, default, s in HIDDEN:
        seq += 10
        it = dict(name=PI + name, kind='NATIVE_HIDDEN', column=col, data_type=dt, value_protected=vp,
                  pk=(name == 'ROW_ID'), default=default, persistent='Y' if name in PER_SESSION else 'N',
                  protect='S' if name in URL_ITEMS else None, comment='Source: %s - %s' % (FORM, s))
        A(page_item(PG, R_FORM, seq, it, form_region=True))
    # computations (spec 9)
    for n, (item, expr, s) in enumerate(COMPUTATIONS, 1):
        key = '2110:comp:' + item
        nid(key, 5)
        A(call('create_page_computation', [
            ('p_id', ref(key)), ('p_computation_sequence', str(n * 10)), ('p_computation_item', q(PI + item)),
            ('p_computation_point', q('BEFORE_HEADER')), ('p_computation_type', q('EXPRESSION')),
            ('p_computation_language', q('PLSQL')), ('p_computation', q(expr)),
            ('p_computation_comment', src('SPSS2110 ' + s + ' / spec 9'))]))
    UNCERTAIN.add('create_page_computation EXPRESSION / PLSQL (as SUPPORT_ENTRY P9001_HIJRI_DATE_FORMAT)')
    # validations (spec 7)
    for n, (name, item, code, cond, s) in enumerate(VALIDATIONS, 1):
        key = '2110:val:' + name
        nid(key, 6)
        A(call('create_page_validation', [
            ('p_id', ref(key)), ('p_validation_name', q(name)), ('p_validation_sequence', str(n * 10)),
            ('p_validation', lit(code)), ('p_validation2', q('PLSQL')), ('p_validation_type', q('FUNC_BODY_RETURNING_ERR_TEXT')),
            ('p_validation_condition', q(cond)), ('p_validation_condition2', q('PLSQL')), ('p_validation_condition_type', q('EXPRESSION')),
            ('p_associated_item', 'wwv_flow_api.id(%s)' % _ids['2110:item:' + PI + item]),
            ('p_error_display_location', q('INLINE_WITH_FIELD_AND_NOTIFICATION')),
            ('p_validation_comment', src('SPSS2110.' + s + ' / spec 7'))]))
    n0 = 200
    for g in GRIDS:
        for name, col, code, cond, s in g['validations']:
            n0 += 10
            key = '2110:val:' + name
            nid(key, 6)
            A(call('create_page_validation', [
                ('p_id', ref(key)), ('p_tabular_form_region_id', ref(g['key'])), ('p_validation_name', q(name)),
                ('p_validation_sequence', str(n0)), ('p_validation', lit(code)), ('p_validation2', q('PLSQL')),
                ('p_validation_type', q('FUNC_BODY_RETURNING_ERR_TEXT')),
                ('p_validation_condition', q(cond)), ('p_validation_condition2', q('PLSQL')), ('p_validation_condition_type', q('EXPRESSION')),
                ('p_exec_cond_for_each_row', q('Y')), ('p_associated_column', q(col)),
                ('p_error_display_location', q('INLINE_WITH_FIELD_AND_NOTIFICATION')),
                ('p_validation_comment', src('SPSS2110.' + s + ' / spec 7'))]))
    UNCERTAIN.add('IG row validations: p_tabular_form_region_id + p_exec_cond_for_each_row + p_associated_column (as IMPR1140)')
    # processes (spec 8, f345 standard 6)
    AGR_NEW = 'NULL;  -- f345 session setup (SSO_APP_USER, P_CURR_PORT_CD, V_USR_TYPE ...) is done by the application; disabled as in AGR1100'
    form_dml = [('p_attribute_01', q('REGION_SOURCE')), ('p_attribute_05', q('Y')), ('p_attribute_06', q('Y')),
                ('p_attribute_08', q('Y'))]
    saves = {'%s - Save Interactive Grid Data' % g['block']: g for g in GRIDS}
    for point, seq, name, code, cond, s, msg in PROCESSES:
        key = '2110:proc:%s:%s' % (point, name)
        if name == 'New':
            A(process(key, seq, point, 'New', AGR_NEW, 'NEVER', s))
        elif name == 'Initialize form':
            A(process(key, seq, point, name, None, None, 'SPSS2110 ' + s + ' / spec 8', ptype='NATIVE_FORM_INIT', region=R_FORM))
        elif code == IG_DML:
            g = saves[name]
            A(process(key, seq, point, name, None, cond, 'SPSS2110 ' + s + ' / spec 8', ptype='NATIVE_IG_DML', region=g['key'],
                      extra=[('p_attribute_01', q('PLSQL_CODE')), ('p_attribute_04', lit(g['save'])), ('p_attribute_05', q('Y')),
                             ('p_attribute_06', q('N')), ('p_attribute_08', q('Y'))], success=msg))
            UNCERTAIN.add('NATIVE_IG_DML Target Type PL/SQL Code: p_attribute_01 => PLSQL_CODE, code in p_attribute_04 '
                          '(as IMPR1120 / IMPR1140); the code returns ROW_ID / sequence columns of a new row')
        elif code == FORM_DML:
            A(process(key, seq, point, name, None, cond, 'SPSS2110 ' + s + ' / spec 8', ptype='NATIVE_FORM_DML',
                      extra=form_dml, region=R_FORM, success=msg))
        else:
            A(process(key, seq, point, name, code, cond, 'SPSS2110 ' + s + ' / spec 8', success=msg))
    # dynamic actions (spec 10): header items, grid columns, functions, SUPPORT_ENTRY return
    das = list(DAS)
    for g in GRIDS:
        for name, col, fos_list, s in g['das']:
            das.append((name, 'change', ('COLUMN', g['key'], col), None, False, [fos(*f) for f in fos_list], s))
    for code, kind, confirm in FUNCTIONS:
        acts = []
        if confirm and kind != 'CONFIRM_JS':
            acts.append(dict(action='NATIVE_CONFIRM', text=CONFIRM_372 if confirm == 18372 else confirm))
        if kind == 'RUN':
            acts += [dict(action='SET_VALUE', item='P2110_FUNCTION_CODE', static=code),
                     dict(action='SUBMIT', request='EXECUTE_FUNCTION')]
        elif kind == 'CONFIRM_JS':   # STR.DISPALERT(<text with the agent>, 'USR_CONFIRM')
            acts += [dict(action='SET_VALUE', item='P2110_FUNCTION_CODE', static=code),
                     dict(action='JS', code="apex.message.confirm(%s, function (ok) { if (ok) { apex.page.submit("
                                            "{request: 'EXECUTE_FUNCTION', showWait: true}); } });" % confirm)]
        elif kind == 'CALL':
            acts += [fos(CALL_FUNCTION % code, I('PORT_CD', 'MFST_TYPE', 'MFST_NBR', 'MFST_DT', 'MFST_STG_CD',
                                                 'FRAME_AGNT_NBR', 'MODULE_ID'), I('CALL_URL', 'CALL_TARGET')),
                     dict(action='JS', code=CALL_OPEN_JS)]
        else:
            acts += [dict(action='SET_VALUE', item='P2110_FUNCTION_PENDING', static=code),
                     fos('SUPPORT_ENTRY.OPEN_DIALOG(P_MODE => 0, P_CURR_PORT_CD => :P2110_PORT_CD, P_SUPPORT_URL => :P2110_SUPPORT_URL);',
                         ['P2110_PORT_CD'], ['P2110_SUPPORT_URL']),
                     dict(action='JS', code="apex.navigation.redirect($v('P2110_SUPPORT_URL'));")]
        how = {'LETTER': '; SUPPORT_ENTRY first (CALL_FORM)', 'CALL': '; SPSS2110.CALL_FUNCTION (CALL_FORM / REP.Run_Product)',
               'CONFIRM_JS': '; STR.DISPALERT USR_CONFIRM with the agent'}.get(kind, '')
        das.append(('%s EXECUTE-FUNCTION' % code, 'custom:' + code, ('DOCUMENT',), None, False, acts,
                    'PU EXEC_FUNS / TMPLT EXECUTE_FUNCTION (%s)%s' % (code, how)))
    das.append(('SUPPORT_ENTRY DIALOG CLOSED', 'apexafterclosedialog', ('DOCUMENT',),
                ('JAVASCRIPT_EXPRESSION', 'this.data && this.data.dialogPageId == 9001'), False,
                [dict(action='SET_VALUE', item='P2110_FUNCTION_CODE', js="$v('P2110_FUNCTION_PENDING')"),
                 dict(action='SUBMIT', request='EXECUTE_FUNCTION')],
                'CALL_FORM(SUPPORT_ENTRY) return of SUP_CHNG_UNLD_DT / SUP_CHNG_DPTR_DT / SUP_RETURN_TO_MNFST (EXEC_FUNS goes on only '
                'when G_LETTER_NBR is set)'))
    for n, d in enumerate(das, 1):
        A(da(PG, n, *d))
    W(block('application/pages/page_02110', '\n'.join(P)))

    # ---------------------------------------------------------------- page 211001 (search)
    P = []
    A = P.append
    A('wwv_flow_api.remove_page (p_flow_id=>wwv_flow.g_flow_id, p_page_id=>%d);' % PG_SEARCH)
    A(call('create_page', [
        ('p_id', str(PG_SEARCH)), ('p_user_interface_id', fid('UI')), ('p_name', q(FORM + '_SEARCH')), ('p_alias', q(FORM + '-SEARCH')),
        ('p_page_mode', q('MODAL')), ('p_step_title', q('&SYS_ANAME.')), ('p_warn_on_unsaved_changes', q('N')),
        ('p_autocomplete_on_off', q('OFF')), ('p_group_id', 'wwv_flow_api.id(%s)' % PAGE_GROUP_SPSS),
        ('p_page_css_classes', q('zf')), ('p_page_template_options', q('#DEFAULT#')), ('p_dialog_height', q('800')),
        ('p_dialog_width', q('1800')), ('p_protection_level', q('C')), ('p_first_item', q('AUTO_FIRST_ITEM')),
        ('p_page_comment', src('SPSS2110 Enter-Query / Execute-Query of block VSSL_MFSTS (KEY-ENTQRY, KEY-EXEQRY) / spec 2, 3')),
        ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: f345 search page <page>01 (page 0 SEARCH)'))
    nid('211001:plug:CRIT', 1)
    A(call('create_page_plug', [
        ('p_id', ref('211001:plug:CRIT')), ('p_plug_name', q('بحث')), ('p_region_name', q('VSSL_MFSTS_SEARCH_CRITERIA')),
        ('p_region_css_classes', q('zatca-forms cg-form')), ('p_region_template_options', q('#DEFAULT#')),
        ('p_plug_template', fid('REGION_HERO')), ('p_plug_display_sequence', '10'), ('p_attribute_01', q('N')),
        ('p_attribute_02', q('TEXT')), ('p_attribute_03', q('Y')),
        ('p_plug_comment', src('SPSS2110.VSSL_MFSTS query criteria (QBE, PRE-QUERY) as one search text over all columns / spec 3'))]))
    P.extend(ig_region(PG_SEARCH, '211001:plug:IG', SEARCH_SQL, 'P211001_SEARCH', SEARCH_COLUMNS,
                       '211001000201', 'لا توجد نتائج', True,
                       'SPSS2110.VSSL_MFSTS block query (manifests of the menu type; block ORDER BY MFST_DT DESC, MFST_NBR DESC dropped: too slow, user request 2026-11-30) with '
                       'the POST-QUERY names; one search text over all columns, every row until a search narrows it / spec 3',
                       'المنافيست', 'VSSL_MFSTS_SEARCH', 20,
                       link='f?p=&APP_ID.:2110:&SESSION.::&DEBUG.:2110:P0_PAGE_PK:&ROW_ID.'))
    UNCERTAIN.add('search IG 211001: p_lazy_loading true, p_show_total_row_count false, toolbar ACTIONS_MENU:RESET (search field removed)')
    A(page_item(PG_SEARCH, '211001:plug:CRIT', 10, dict(
        name='P211001_SEARCH', kind='NATIVE_TEXT_FIELD', label='بحث في كل الأعمدة', maxlen=200, span=6,
        comment='Source: SPSS2110.VSSL_MFSTS query criteria (QBE of MFST_NBR, MFST_DT, SHPG_AGNT_NBR, SHIP_CD ...) as one text over all columns')))
    for b, seq, label, icon, css, s in [('SEARCH', 20, 'بحث', 'fa-search', 'cg-b-search', 'EXECUTE_QUERY of block VSSL_MFSTS'),
                                        ('CLEAR', 30, 'مسح البحث', 'fa-eraser', 'cg-b-clear', 'TOOLBAR.CLEAR_ALL for the search')]:
        nid('211001:btn:' + b, 2)
        A(call('create_page_button', [
            ('p_id', ref('211001:btn:' + b)), ('p_button_sequence', str(seq)), ('p_button_plug_id', ref('211001:plug:CRIT')),
            ('p_button_name', q(b)), ('p_button_action', q('DEFINED_BY_DA')), ('p_button_template_options', q('#DEFAULT#:t-Button--iconLeft')),
            ('p_button_template_id', fid('BUTTON')), ('p_button_image_alt', q(label)), ('p_button_position', q('BODY')),
            ('p_icon_css_classes', q(icon)), ('p_button_css_classes', q(css)), ('p_button_comment', src('SPSS2110 %s / spec 3' % s))]))
    refresh = [('p_action', q('NATIVE_REFRESH')), ('p_affected_elements_type', q('REGION')), ('p_affected_region_id', ref('211001:plug:IG'))]
    for ek, name, seq, trig, extra, acts, s in [
            ('211001:da:SEARCH', 'SEARCH', 10, [('p_triggering_element_type', q('BUTTON')), ('p_triggering_button_id', ref('211001:btn:SEARCH'))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('click'))], [refresh], 'SPSS2110 EXECUTE_QUERY / spec 3'),
            ('211001:da:SEARCH KEY-ENTER', 'SEARCH KEY-ENTER', 12,
             [('p_triggering_element_type', q('ITEM')), ('p_triggering_element', q('P211001_SEARCH')),
              ('p_triggering_condition_type', q('JAVASCRIPT_EXPRESSION')), ('p_triggering_expression', q('this.browserEvent.which === 13'))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('keyup'))], [refresh],
             'SPSS2110 KEY-EXEQRY (Enter in the search text; f345 AGR1100_SEARCH keyup pattern) / spec 3'),
            ('211001:da:CLEAR', 'CLEAR WHEN-BUTTON-PRESSED', 15,
             [('p_triggering_element_type', q('BUTTON')), ('p_triggering_button_id', ref('211001:btn:CLEAR'))],
             [('p_bind_type', q('bind')), ('p_bind_event_type', q('click'))],
             [[('p_action', q('NATIVE_CLEAR')), ('p_affected_elements_type', q('ITEM')), ('p_affected_elements', q('P211001_SEARCH'))], refresh],
             'SPSS2110 TOOLBAR.CLEAR_ALL (search criteria) / spec 3')]:
        nid(ek, 8)
        A(call('create_page_da_event', [('p_id', ref(ek)), ('p_name', q(name)), ('p_event_sequence', str(seq))] + trig + extra
               + [('p_da_event_comment', src(s))]))
        for i, a in enumerate(acts, 1):
            nid('%s:%d' % (ek, i * 10), 9)
            A(call('create_page_da_action', [('p_id', ref('%s:%d' % (ek, i * 10))), ('p_event_id', ref(ek)), ('p_event_result', q('TRUE')),
                                             ('p_action_sequence', str(i * 10)), ('p_execute_on_page_init', q('N'))] + a))
    UNCERTAIN.add('button DA: p_triggering_button_id (as page 113001 SEARCH; IMPR1110 uses it)')
    UNCERTAIN.add('DA client-side condition JAVASCRIPT_EXPRESSION this.browserEvent.which === 13 (Enter key; not in f345)')
    UNCERTAIN.add('NATIVE_CLEAR action with p_affected_elements (search page CLEAR; not in f345)')
    ek, ak = '211001:da:Hide', '211001:daa:Hide:10'
    nid(ek, 8); nid(ak, 9)
    A(call('create_page_da_event', [('p_id', ref(ek)), ('p_name', q('Hide')), ('p_event_sequence', '20'),
                                    ('p_bind_type', q('bind')), ('p_bind_event_type', q('ready')),
                                    ('p_da_event_comment', src('f345 AGR1100_SEARCH "Hide" (page 0 toolbar not used in a dialog)'))]))
    A(call('create_page_da_action', [('p_id', ref(ak)), ('p_event_id', ref(ek)), ('p_event_result', q('TRUE')),
                                     ('p_action_sequence', '10'), ('p_execute_on_page_init', q('Y')), ('p_action', q('NATIVE_HIDE')),
                                     ('p_affected_elements_type', q('REGION')), ('p_affected_region_id', fid('P0_ACTIONS'))]))
    W(block('application/pages/page_211001', '\n'.join(P)))

    # ---------------------------------------------------------------- pages 9002 - 9005 (display lists, phase 2)
    for d in LIST_DIALOGS:
        pg, pk = d['page'], str(d['page'])
        P = []
        A = P.append
        A('wwv_flow_api.remove_page (p_flow_id=>wwv_flow.g_flow_id, p_page_id=>%d);' % pg)
        A(call('create_page', [
            ('p_id', pk), ('p_user_interface_id', fid('UI')), ('p_name', q(d['form'])), ('p_alias', q(d['form'].replace('_', '-'))),
            ('p_page_mode', q('MODAL')), ('p_step_title', q(d['title'])), ('p_warn_on_unsaved_changes', q('N')),
            ('p_autocomplete_on_off', q('OFF')), ('p_group_id', 'wwv_flow_api.id(%s)' % PAGE_GROUP_SPSS),
            ('p_page_css_classes', q('zf')), ('p_page_template_options', q('#DEFAULT#')), ('p_dialog_height', q('600')),
            ('p_dialog_width', q(str(d['width']))), ('p_protection_level', q('C')),
            ('p_page_comment', src('%s.fmb (LOV form, display only) called by SPSS2110 %s / spec 2' % (d['form'], d['caller']))),
            ('p_last_upd_yyyymmddhh24miss', q(STAMP))], 'Source: %s (CALL_FORM from SPSS2110)' % d['form']))
        ck = '%s:plug:CTRL_BLK' % pk
        nid(ck, 1)
        A(call('create_page_plug', [
            ('p_id', ref(ck)), ('p_plug_name', q(d['title'])), ('p_region_name', q('CTRL_BLK')),
            ('p_region_css_classes', q('zatca-forms cg-form')), ('p_region_template_options', q('#DEFAULT#')),
            ('p_plug_template', fid('REGION_HERO')), ('p_plug_display_sequence', '10'), ('p_attribute_01', q('N')),
            ('p_attribute_02', q('TEXT')), ('p_attribute_03', q('Y')),
            ('p_plug_comment', src('%s.CTRL_BLK (window title %s, buttons PB_CANCEL; the parameters of the form) / spec 3'
                                   % (d['form'], d['title'])))]))
        P.extend(ig_region(pg, '%s:plug:IG' % pk, d['sql'], ','.join('P%d_%s' % (pg, k) for k in d['keys']), d['cols'],
                           '%s000201' % pk, 'لا توجد بيانات', False,
                           '%s (display only; the OK button COPY_SELECTED_VALUES is not used by SPSS2110) / spec 3' % d['src'],
                           d['title'], d['block'], 20))
        for i, k in enumerate(d['keys'], 1):
            A(page_item(pg, ck, i * 10, dict(name='P%d_%s' % (pg, k), kind='NATIVE_HIDDEN', value_protected='Y', protect='S',
                                              comment='Source: %s :PARAMETER.%s (Add_Parameter of SPSS2110 %s)'
                                                      % (d['form'], k, d['caller'].split(' (')[0]))))
        bk = '%s:btn:CANCEL' % pk
        nid(bk, 2)
        A(call('create_page_button', [
            ('p_id', ref(bk)), ('p_button_sequence', '10'), ('p_button_plug_id', ref(ck)), ('p_button_name', q('CANCEL')),
            ('p_button_action', q('DEFINED_BY_DA')), ('p_button_template_options', q('#DEFAULT#:t-Button--iconLeft')),
            ('p_button_template_id', fid('BUTTON')), ('p_button_image_alt', q('إغلاق')), ('p_button_position', q('BODY')),
            ('p_icon_css_classes', q('fa-times')), ('p_button_css_classes', q('cg-b-clear')),
            ('p_button_comment', src('%s.CTRL_BLK.PB_CANCEL (EXIT_FORM) / spec 5' % d['form']))]))
        for ek, name, seq, trig, extra, act, s in [
                ('%s:da:CANCEL' % pk, 'PB_CANCEL WHEN-BUTTON-PRESSED', 10,
                 [('p_triggering_element_type', q('BUTTON')), ('p_triggering_button_id', ref(bk))],
                 [('p_bind_type', q('bind')), ('p_bind_event_type', q('click'))],
                 [('p_action', q('NATIVE_DIALOG_CANCEL'))], '%s.CTRL_BLK.PB_CANCEL.WHEN-BUTTON-PRESSED (EXIT_FORM) / spec 10' % d['form']),
                ('%s:da:Hide' % pk, 'Hide', 20, [], [('p_bind_type', q('bind')), ('p_bind_event_type', q('ready'))],
                 [('p_action', q('NATIVE_HIDE')), ('p_affected_elements_type', q('REGION')), ('p_affected_region_id', fid('P0_ACTIONS'))],
                 'f345 AGR1100_SEARCH "Hide" (page 0 toolbar not used in a dialog)')]:
            nid(ek, 8)
            A(call('create_page_da_event', [('p_id', ref(ek)), ('p_name', q(name)), ('p_event_sequence', str(seq))] + trig + extra
                   + [('p_da_event_comment', src(s))]))
            nid(ek + ':10', 9)
            A(call('create_page_da_action', [('p_id', ref(ek + ':10')), ('p_event_id', ref(ek)), ('p_event_result', q('TRUE')),
                                             ('p_action_sequence', '10'),
                                             ('p_execute_on_page_init', q('Y' if name == 'Hide' else 'N'))] + act))
        W(block('application/pages/page_%05d' % pg, '\n'.join(P)))
    UNCERTAIN.add('NATIVE_DIALOG_CANCEL action of the list dialogs 9002 - 9005 (SUPPORT_ENTRY uses NATIVE_DIALOG_CLOSE)')
    UNCERTAIN.add('read-only IG of the list dialogs 9002 - 9005: p_lazy_loading false, toolbar SEARCH_COLUMN:SEARCH_FIELD:ACTIONS_MENU:RESET')
    W('''prompt --application/end_environment
begin
wwv_flow_api.component_end;
end;
/
set verify on feedback on define on
prompt  ...done
''')
    text = never_process.fix(ig_sort.fix(search_page.fix(client_condition.fix(items_to_submit.fix(readonly_text.fix('\n'.join(out)))))))
    text = tabs_container.fix(text)   # children of a Tabs Container in the slot Tabs (user request 2026-11-30)
    text = static_ids.fix(ig_popup_lov.fix(text))   # rule 4c.3i (user 2026-12-03)
    text = ig_column_action.fix(text)   # grid columns: native Execute Server-side Code, not FOS (user report 2026-11-30)
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, 'w', encoding='utf-8', newline='\n') as f:
        f.write(text)
    return text

# ============================================================================= checks
def names_of(text, api):
    out = []
    for chunk in text.split('wwv_flow_api.%s(' % api)[1:]:
        m = re.search(r"\n[ ,]p_name=>'([^']+)'", chunk[:chunk.find('\n);')])
        if m: out.append(m.group(1))
    return out

def selfcheck(text):
    problems = ig_popup_lov.check(text) + static_ids.check(text) + region_display_selector.check(text) + tabs_container.check(text) + ig_column_action.check(text) + never_process.check(text) + ig_sort.check(text) + readonly_text.check(text) + items_to_submit.check(text) + client_condition.check(text) + search_page.check(text) + item_icons.check(text) + lov_apx.check(text) + functions_drawer.check_form_page(text) + cic_amsg.check_export(text)
    ref_txt = open(REF, encoding='utf-8', errors='replace').read()
    others = '\n'.join(open(f, encoding='utf-8', errors='replace').read() for f in OTHER_EXPORTS)
    pkg_txt = re.sub(r'--[^\n]*', '', open(PKG, encoding='utf-8').read())
    if 'wwv_flow_imp' in text: problems.append('wwv_flow_imp found')
    allowed = {'__WORKSPACE_ID__', '__APP_ID__', '__SCHEMA_NAME__', '__ID_OFFSET__'}
    ph = set(re.findall(r'__[A-Z_]+__', text))
    if ph - allowed: problems.append('unexpected placeholders %s' % sorted(ph - allowed))
    if re.search(r'password|pwd', text, re.I): problems.append('password text found')
    code = '\n'.join(l for l in text.splitlines() if not l.startswith('--') and not re.match(r'^[ ,]p_\w*comment=>', l))
    if re.search(r'\bAI_[A-Z]', code): problems.append('AI_ item name found')
    if re.search(r'pkg_|IMPR\d{4}\.', code, re.I): problems.append('page calls pkg_ / an IMPR package')
    fx = forms_apx_helpers.forms_apx_members(ROOT)
    for name in set(re.findall(r'FORMS_APX\.([A-Z0-9_$]+)', code)):
        if name not in fx: problems.append('FORMS_APX.%s not in forms_apx.sql' % name)
    for m in re.finditer(r'FORMS_APX\.([A-Z0-9_$]+)\(([^()]*(?:\([^()]*\)[^()]*)*)\)', code):
        name, args = m.groups()
        given = set(re.findall(r'(?<![.\w])([A-Z0-9_$]+)\s*=>', re.sub(r'\([^()]*\)', '()', args)))
        if name in fx and given and not given <= fx[name]:
            problems.append('call FORMS_APX.%s: unknown parameters %s' % (name, sorted(given - fx[name])))
    js = re.findall(r"p_action=>'NATIVE_JAVASCRIPT_CODE'\n,p_attribute_01=>(.*?)\n(?=[,)])", text, re.S)
    for j in js:
        if j.count("',\n") + 1 > 3: problems.append('JavaScript action > 3 lines')
    for bad in ('ON_DEMAND', 'p_javascript_file_urls', 'AJAX_FUNCTION'):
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
    for k, v in F345.items():
        if v not in ref_ids: problems.append('f345 id %s (%s) not in f345.sql' % (k, v))
    ref_items = set(names_of(ref_txt, 'create_flow_item')) | set(names_of(others, 'create_flow_item'))
    for n in names_of(text, 'create_flow_item'):
        if n in ref_items: problems.append('application item %s already exists (f345 / other export)' % n)
    ref_items |= set(names_of(text, 'create_flow_item'))
    for n in ('SSO_APP_USER', 'P_CURR_PORT_CD', 'P_GLOBAL_V_WS_ID', 'V_USR_TYPE', 'P_PORT_TYPE', 'P_CLASS_CD'):
        if n not in ref_items: problems.append('application item %s not in f345' % n)
    lovs_here = set(re.findall(r"p_lov_name=>'([^']+)'", text))
    other_lovs = set(re.findall(r"p_lov_name=>'([^']+)'", ref_txt + others))
    for n in lovs_here & other_lovs: problems.append('LOV %s already exists (f345 / other export)' % n)
    for n in REUSED_LOVS:
        if n not in OTHER_LOV_IDS: problems.append('reused LOV %s not in the 203530 exports' % n)
    for n in set(re.findall(r"p_named_lov=>'([^']+)'", text)):
        if n not in lovs_here | other_lovs: problems.append('named LOV %s not defined' % n)
    members = set(m.upper() for m in re.findall(r'(?m)^\s*(?:PROCEDURE|FUNCTION)\s+(\w+)', pkg_txt))
    for m in set(re.findall(r'SPSS2110\.([A-Z_0-9]+)', code)):
        if m not in members: problems.append('SPSS2110.%s not in spss2110_spec.sql' % m)
    for name in re.findall(r"p_(?:name|process_name|validation_name)=>'([^']*)'", text):
        if '.' in name and ' ' not in name and not name.startswith('P'): problems.append('dot in component name ' + name)
    page_items = set(names_of(text, 'create_page_item'))
    for n in page_items:   # a longer item cannot be a bind variable (ORA-20001 Unable to bind, user report 2026-11-30)
        if len(n.encode()) > 30: problems.append('page item name longer than 30 bytes: ' + n)
    app_items = ref_items | {'APP_USER', 'REQUEST', 'APP_ID'}
    for b in set(re.findall(r"(?<![\w$&])[:](P\d+_\w+|P_\w+|G_\w+|SSO_APP_USER|V_USR_TYPE|P0_PAGE_PK)\b", code)):
        if b not in page_items | app_items and not b.startswith('P0_'): problems.append('bind :%s has no item' % b)
    for b in set(re.findall(r"p_attribute_0[23]=>'([^']+)'", code)):
        for i in b.split(','):
            if re.match(r'P\d+_', i) and i not in page_items: problems.append('FOS item %s missing' % i)
    if text.count('\nbegin\n') != text.count('\nend;\n/'): problems.append('begin/end not balanced')
    if "p_name=>'NUMBER ONLY'" in text: problems.append('NUMBER ONLY DA on a form page (it belongs to page 0)')
    for c in text.split('wwv_flow_api.create_page_item(')[1:]:
        c = c[:c.find('\n);')]
        if "p_display_as=>'NATIVE_NUMBER_FIELD'" in c and number_only.CLASS not in c and not any(
                "p_name=>'%s%s'" % (PI, d) in c for d in DECIMAL_ITEMS):
            problems.append('number field without class %s' % number_only.CLASS)
    # page items named after the Forms items; the package: parameter names, qualified parameters inside SQL
    spec_raw = open(PKG, encoding='utf-8').read()
    body_raw = open(PKG.replace('_spec.sql', '_body.sql'), encoding='utf-8').read()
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
    problems += ['package: FORMS_APX helper copy %s' % (x,) for x in forms_apx_helpers.leftovers(body_raw)]
    problems += ['package: %s' % (x,) for x in forms_apx_helpers.unknown_calls(body_raw, ROOT)]
    counts = {k: len(re.findall(r'wwv_flow_api\.%s\(' % k, text)) for k in [
        'create_page', 'create_page_plug', 'create_page_item', 'create_page_button', 'create_page_validation',
        'create_page_process', 'create_page_da_event', 'create_page_da_action', 'create_page_computation', 'create_page_branch',
        'create_region_column', 'create_interactive_grid', 'create_ig_report_column', 'create_list_of_values', 'create_flow_item',
        'create_message']}
    counts['NATIVE_JAVASCRIPT_CODE actions'] = text.count("p_action=>'NATIVE_JAVASCRIPT_CODE'")
    counts['FOS actions'] = text.count("p_action=>'PLUGIN_COM.FOS.EXECUTE_PLSQL_CODE'")
    return problems, counts, sorted(ph)


if __name__ == '__main__':
    sys.stdout.reconfigure(encoding='utf-8')
    t = gen()
    probs, counts, ph = selfcheck(t)
    print('written', OUT, len(t.splitlines()), 'lines')
    for k, v in counts.items():
        print('  %-32s %d' % (k, v))
    print('placeholders:', ', '.join(ph))
    print('uncertain parameters (import_notes.md):')
    for u in sorted(UNCERTAIN):
        print('  -', u)
    os.makedirs(os.path.join(ROOT, 'work', 'SPSS2110', 'step04'), exist_ok=True)
    json.dump(sorted(UNCERTAIN), open(os.path.join(ROOT, 'work', 'SPSS2110', 'step04', 'uncertain.json'), 'w'), indent=1)
    print('problems:', probs or 'none')
    if probs:
        sys.exit(1)
