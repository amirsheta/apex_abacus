"""gen_common/head.py - shared code of the SPSS page generators (split from gen_apex_spss4200.py, 2026-12-05).
Not imported as a module: gen_common.load(globals(), 'head') runs it in the generator's namespace, so every name works
exactly as when it was written in the generator. Needs FORM (e.g. 'SPSS4200') defined first; defines ROOT, the check modules, REF / PKG / OUT, the exports, the f345 template ids and the shared constants.
"""
import os, re, sys, json, glob

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, 'scripts'))
import number_only      # Number Field items: CSS class number_only + one page-load handler on page 0
import functions_drawer # the FUNCS region is on page 0, never on a form page
import item_icons       # Post Text icon next to every entry item
import items_to_submit  # every page item a query / LOV / FOS call reads is in its Items to Submit
import never_process    # no disabled (condition Never) page process (user request 2026-11-30)
import tabs_container   # child regions of a Tabs Container in its slot Tabs (user request 2026-11-30)
import region_display_selector  # 2+ detail blocks -> Region Display Selector (user rule 2026-12-02)
import ig_popup_lov     # grid columns: Static ID = name; a column that receives a value is settable (CLAUDE.md 3i)
import page_popup_lov   # Popup LOV Additional Outputs: readonly Text Field targets, no second lookup (user 2026-12-05)
import static_ids       # no $ in a Static ID (jQuery id selectors; user report 2026-12-03 SPSS2110)
import ig_column_action # a DA action with grid columns is the native Execute Server-side Code (user report 2026-11-30)
import ig_sort          # IG source query without ORDER BY: report column sorting (user request 2026-11-30)
import client_condition # an item in an item-type client-side condition has a default value (user rule 2026-11-26)
import search_page      # a search page <page>01 shows every row on opening (user request 2026-11-26)
import readonly_text    # database items: readonly Text Field, never Display Only (sent on submit)
import lock_items       # no Disable / Enable of items (user decision 2026-11-26)
import lov_apx          # shared LOVs: function body returning SQL, code in LOV_APX (CLAUDE.md 4d)
import cic_amsg         # Des$Form_errors.MSGGETTEXT texts of the library CIC_AMSG (user review 2026-11-29)
import forms_apx_helpers
import parameter_names
import per_request_items  # a Before Header process never reads a Per Request item emptied by the redirect
import conditional_parent_items  # no server condition on an item other components depend on (user 2026-12-09)
import grid_columns  # rule 3n: a region row never exceeds 12 grid columns (user request 2026-12-13)
import sql_syntax  # SQL / PL/SQL syntax of every source without a database (user request 2026-12-16)
REF = os.path.join(ROOT, 'apex', 'Reference', 'f345.sql')
PKG = os.path.join(ROOT, 'plsql', FORM, FORM.lower() + '_spec.sql')
OUT = os.path.join(ROOT, 'apex', FORM, 'f345_' + FORM.lower() + '.sql')
ALL_EXPORTS = sorted(f for f in glob.glob(os.path.join(ROOT, 'apex', '*', 'f345_*.sql'))
                     if os.sep + FORM + os.sep not in f and os.sep + 'Reference' + os.sep not in f)
OTHER_EXPORTS = [f for f in ALL_EXPORTS if os.sep + 'SUPPORT_ENTRY' + os.sep in f or os.sep + 'apex' + os.sep + 'SPSS' in f]
PAGE_GROUP_SPSS = '8110000000010'  # created by the SPSS1100 export, reused here
F345 = dict(
    UI='11622010846008869795', PAGE_MAIN='11622270914969205733', REGION_HERO='11621859120066869682',
    REGION_FORM='11621909206693869707', REGION_GRID='11621913486616869708', REGION_TABS='11621923018393869712',
    LABEL_REQ='11621984380233869750', LABEL_OPT='11621983529556869749',
    BUTTON='11621986167597869752', P0_ACTIONS='73488102084440079322')
ITEM_OPTS = '#DEFAULT#:t-Form-fieldContainer--stretchInputs'
HIJRI_PLACEHOLDER = 'placeholder="%s"' % 'سنة-شهر-يوم'   # FORMS_APX.HIJRI_DATE_FORMAT default YYYY-MM-MI
SAVED = 'تم الحفظ بنجاح'
# ============================================================================= design data (spec sections 4-12)
APP_ITEMS = []      # P_JOB_ID (SPSS2110), V_USR_TYPE / P_CURR_PORT_CD / SSO_APP_USER / P_GLOBAL_V_WS_ID (f345) exist
C5 = 'Cannot delete <p1> while dependent <p2> exists'
C13 = 'This <p1> does not exist'
DECIMAL_ITEMS = ()
RECORD = ':P0_PAGE_PK IS NOT NULL'
USERS = 'P_CURR_PORT_CD => :P_CURR_PORT_CD, SSO_APP_USER => :SSO_APP_USER, P_GLOBAL_V_WS_ID => :P_GLOBAL_V_WS_ID'
def _required(rk, block, cols, cond):
    return [(rk, '%s %s REQUIRED' % (block, c), c,
             "RETURN FORMS_APX.REQUIRED_VALIDATION(ITEM_VALUE => :%s, ITEM_LABEL => '%s');" % (c, l), cond,
             '%s.%s (Required)' % (block, c)) for c, l in cols]
def native(code, submit, ret):   # grid column action: FOS form, turned into NATIVE_EXECUTE_PLSQL_CODE by ig_column_action.fix
    return dict(action='FOS', code=code, submit=list(submit), ret=list(ret))
