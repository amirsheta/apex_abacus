# -*- coding: utf-8 -*-
"""
functions_drawer.py - the functions menu (الوظائف) as ONE side drawer for all pages (user request 2026-11-24).

f345 page 0 has the toolbar button FUNCS (DA "FUNCS OPEN": apex.theme.openRegion('FUNCS')) and the shared list
"Page Functions" (its links call apex.theme.closeRegion('FUNCS') and trigger the function event), but no FUNCS
region: until now every form page carried its own small Inline Dialog. Now the region is on page 0 (global
page), so every page gets the same menu, and its page CSS turns the Inline Dialog into a side drawer:
full height on the LEFT of the page (user request), slides in, with a search box, list rows as f345 styles them (.cg-funcs .t-MediaList).

  page0_dynamic_action()  the page 0 DA FUNCS SEARCH (one line of JavaScript: filter while typing)
  page0_region()   wwv_flow_api.create_page_plug of the page 0 region FUNCS (scripts/build_full_app.py adds it,
                   as the NUMBER ONLY DA; apex/Reference/f345.sql itself stays unchanged)
  CSS              the drawer rules (in the region header, so the region is self-contained)
  patch_list_query(ref)  the list Page Functions lists the functions of the CURRENT module only (user report
                   2026-11-30: one function shown several times): a form opened from several menu entries (SPSS2120:
                   one per manifest type) has one screen row per entry in SC_SYSTEM_OBJECTS, each with its own
                   function rows. Forms (TMPLT) loads the functions of :PARAMETER.P_MODULE_ID; the page item
                   P<page>_MODULE_ID (menu link, else FORMS_APX.GET_MODULE_ID) is the same module. A page without
                   that item keeps the old list (every screen of the page name). Applied by build_full_app.py.
Form pages must NOT have a region FUNCS any more (the generators check it).

Notes: the drawer selector uses :has() (as f345's own Popup LOV dialog CSS); it never sets display, so the
jQuery UI dialog still opens and closes itself. No icon per function (removed 2026-11-24: the copied list with an icon column failed at import); the rows
show the f345 list as it is. Rendered on the pages where the FUNCS button is shown (no
P<page>_REPORT item, not page 100000).
"""
import re

PAGE0_REGION_ID = '900001000990'      # f345 numbering, the IMPR "9000" range, kind 01 = region
REGION_DIALOG = '11621894586660869699'   # f345 Inline Dialog region template
LIST_PAGE_FUNCTIONS = '73054485650159247603'   # f345 list "Page Functions"
LIST_TEMPLATE = '11621967896643869739'          # f345 list template Media List (f345 CSS .cg-funcs .t-MediaList)
CSS_CLASSES = 'cg-funcs cg-funcs-drawer'
D = 'html .ui-dialog:has(> .cg-funcs-drawer)'
CSS = ''.join([
    D, '{position:fixed!important;top:0!important;bottom:0!important;left:0!important;right:auto!important;direction:rtl;text-align:right;',
    'width:min(380px,92vw)!important;max-width:92vw!important;height:100vh!important;max-height:100vh!important;',
    'margin:0!important;border:0!important;border-radius:0 16px 16px 0!important;overflow:hidden!important;',
    'box-shadow:14px 0 40px rgba(0,36,71,.22)!important;animation:cg-funcs-in .22s ease-out}',
    D, ' .ui-dialog-titlebar{height:64px;box-sizing:border-box;padding:0 20px!important;display:flex;align-items:center;',
    'border-bottom:1px solid var(--app-border-soft,#e3ebf2)}',
    D, ' .ui-dialog-title{font-size:18px;font-weight:700;color:var(--app-navy,#0e2445)}',
    D, ' > .ui-dialog-content{position:absolute!important;top:64px;bottom:0;left:0;right:0;width:auto!important;',
    'height:auto!important;max-height:none!important;overflow-y:auto!important;padding:8px 14px 18px!important}',
    D, ' > .ui-dialog-content{padding-top:0!important}',
    D, ' .cg-funcs-searchbar{position:sticky;top:0;z-index:1;background:#fff;padding:12px 0 10px}',
    D, ' .cg-funcs-search{width:100%;box-sizing:border-box;min-height:42px;padding:0 14px;border:1.5px solid var(--app-border,#d5dee8);',
    'border-radius:12px;font:inherit;font-size:15px;direction:rtl;text-align:right;outline:0}',
    D, ' .cg-funcs-search:focus{border-color:var(--app-primary,#1370b4);box-shadow:0 0 0 3px rgba(19,112,180,.15)}',
    D, ' .cg-funcs-empty{margin:18px 4px;color:#6b7c8f;text-align:center}',
    D, ' .t-MediaList-itemWrap{padding:12px 10px}',
    D, ' .t-MediaList-title{font-size:15px}',
    D, ' .t-MediaList-iconWrap .t-Icon{width:32px;height:32px;line-height:32px;font-size:15px}',
    D, ' .t-MediaList-item.cg-fun-off{display:none!important}',
    D, ' .cg-funs-wait .t-MediaList-item,', D, ' .cg-funs-wait .cg-funcs-empty{visibility:hidden}',
    '@keyframes cg-funcs-in{from{transform:translateX(-100%)}to{transform:none}}',
    '@media (prefers-reduced-motion:reduce){', D, '{animation:none}}'])
# search box (header) and "no function" message (footer); every text of the drawer is Arabic
HEADER = ('<div class="cg-funcs-searchbar"><input type="search" class="cg-funcs-search" autocomplete="off" '
          'placeholder="ابحث عن وظيفة…" '
          'aria-label="البحث في الوظائف"></div>')
FOOTER = '<p class="cg-funcs-empty" hidden>لا توجد وظيفة بهذا الاسم</p>'
CLOSE_TEXT = 'إغلاق'
# page 0 DA "FUNCS SEARCH" (Page Load, ONE line of Execute JavaScript Code, CLAUDE.md 4c): filters the rows while
# typing (Arabic letters normalised: alef forms, ya / alef maqsura, ta marbuta / ha), shows the empty message,
# and on every open clears the search and sets the Arabic close label. ASCII only (\u escapes).
JS = ('$(document).off(".cgFuncs").on("input.cgFuncs", "#FUNCS .cg-funcs-search", function () { '
      'var n = function (s) { return (s || "").replace(/[\u0623\u0625\u0622]/g, "\u0627").replace(/\u0649/g, "\u064A")'
      '.replace(/\u0629/g, "\u0647").replace(/\\s+/g, " ").trim(); }, s = n(this.value), any = false; '
      '$("#FUNCS .t-MediaList-item:not(.cg-fun-off)").each(function () { var ok = !s || n($(this).text()).indexOf(s) > -1; '
      '$(this).toggle(ok); any = any || ok; }); $("#FUNCS .cg-funcs-empty").prop("hidden", any); })'
      '.on("dialogopen.cgFuncs", "#FUNCS", function () { $(this).dialog("option", "closeText", "\u0625\u063A\u0644\u0627\u0642"); '
      '$(this).find(".cg-funcs-search").val("").trigger("input").trigger("focus"); });')
PAGE0_EVENT_ID = '900008000020'
PAGE0_ACTION_ID = '900009000020'
CONDITION = ('select 1 from dual where :APP_PAGE_ID <> 100000 and not exists (select 1 from APEX_APPLICATION_PAGE_ITEMS I '
             "where I.APPLICATION_ID = :APP_ID and I.PAGE_ID = :APP_PAGE_ID and I.ITEM_NAME = 'P' || :APP_PAGE_ID || '_REPORT')")
COMMENT = ('Source: Claude Code - functions menu of every page as one side drawer (user request 2026-11-24); opened by '
           'the page 0 button FUNCS, list Page Functions; Forms TMPLT / LSIDE (KEY-F9)')

def q(s):
    """PL/SQL literal; non-ASCII text as unistr (as App Builder exports it)"""
    s = s.replace("'", "''")
    if all(ord(c) < 128 for c in s):
        return "'%s'" % s
    return "unistr('%s')" % ''.join(c if ord(c) < 128 and c != '\\' else '\\%04X' % ord(c) for c in s)


def page0_region():
    """wwv_flow_api call of the page 0 region FUNCS (inserted at the end of the page_00000 block)"""
    return '\n'.join([
        'wwv_flow_api.create_page_plug(',
        ' p_id=>wwv_flow_api.id(%s)' % PAGE0_REGION_ID,
        ",p_plug_name=>unistr('\\0627\\0644\\0648\\0638\\0627\\0626\\0641')",
        ",p_region_name=>'FUNCS'",
        ',p_region_css_classes=>%s' % q(CSS_CLASSES),
        ",p_region_template_options=>'#DEFAULT#:js-dialog-size480x320'",
        ',p_component_template_options=>%s' % q('#DEFAULT#:t-MediaList--showIcons'),
        ',p_plug_template=>wwv_flow_api.id(%s)' % REGION_DIALOG,
        ',p_plug_display_sequence=>990',
        ',p_plug_header=>%s' % q('<style>%s</style>%s' % (CSS, HEADER)),
        ',p_plug_footer=>%s' % q(FOOTER),
        ",p_plug_source_type=>'NATIVE_LIST'",
        ',p_list_id=>wwv_flow_api.id(%s)' % LIST_PAGE_FUNCTIONS,
        ',p_list_template_id=>wwv_flow_api.id(%s)' % LIST_TEMPLATE,
        ',p_plug_query_num_rows=>50',
        ",p_plug_display_condition_type=>'EXISTS'",
        ',p_plug_display_when_condition=>%s' % q(CONDITION),
        ',p_plug_comment=>%s' % q(COMMENT),
        ');'])


def check_form_page(text):
    """problems: a form page export must not carry its own FUNCS region any more"""
    return ['page has its own FUNCS region (it is on page 0 now: scripts/functions_drawer.py)'] \
        if "p_region_name=>'FUNCS'" in text else []


def page0_dynamic_action():
    """wwv_flow_api calls of the page 0 DA "FUNCS SEARCH" (inserted at the end of the page_00000 block)"""
    return '\n'.join([
        'wwv_flow_api.create_page_da_event(',
        ' p_id=>wwv_flow_api.id(%s)' % PAGE0_EVENT_ID,
        ",p_name=>'FUNCS SEARCH'",
        ',p_event_sequence=>9',
        ",p_bind_type=>'bind'",
        ",p_bind_event_type=>'ready'",
        ',p_da_event_comment=>%s' % q('Source: Claude Code - search box of the functions side drawer (region FUNCS), user request 2026-11-24'),
        ');',
        'wwv_flow_api.create_page_da_action(',
        ' p_id=>wwv_flow_api.id(%s)' % PAGE0_ACTION_ID,
        ',p_event_id=>wwv_flow_api.id(%s)' % PAGE0_EVENT_ID,
        ",p_event_result=>'TRUE'",
        ',p_action_sequence=>10',
        ",p_execute_on_page_init=>'Y'",
        ",p_action=>'NATIVE_JAVASCRIPT_CODE'",
        ',p_attribute_01=>%s' % q(JS),
        ');'])


LIST_MODULE_ANCHOR = ("'where P.APPLICATION_ID = :APP_ID and P.PAGE_ID = :APP_PAGE_ID)',\n"
                      "'and SOF.ROLE_ID in (select UR.ROLE_ID from SC_USER_ROLES UR',\n")
LIST_MODULE_FILTER = ("'and (v(''P'' || :APP_PAGE_ID || ''_MODULE_ID'') is null',\n"
                      "'or to_char(SCREN.SYSOBJ_ID) = v(''P'' || :APP_PAGE_ID || ''_MODULE_ID''))',\n")


def patch_list_query(ref):
    """f345 text with the module filter in the query of the list Page Functions (see the module docstring)"""
    if LIST_MODULE_FILTER in ref:
        raise SystemExit('f345.sql: the list Page Functions already has the module filter')
    if ref.count(LIST_MODULE_ANCHOR) != 1:
        raise SystemExit('f345.sql: the screen condition of the list Page Functions was not found exactly once')
    i = ref.index(LIST_MODULE_ANCHOR) + LIST_MODULE_ANCHOR.index("'and SOF.ROLE_ID")
    return ref[:i] + LIST_MODULE_FILTER + ref[i:]


# =====================================================================================================================
# ADJ_FUNS before the drawer opens (user request 2026-12-17): as Forms TMPLT calls the form's program unit ADJ_FUNS
# before it shows the functions menu, the page 0 button FUNCS now first calls the On Demand application process
# ADJ_FUNS. It calls <PAGE_NAME>.ADJ_FUNS of the current page dynamically (the page name = the form = the package)
# and returns the allowed codes separated by ','; the drawer hides every other function, then opens.
#   - the parameters of ADJ_FUNS are read from ALL_ARGUMENTS and filled from session state by the project naming rule:
#     P_PAGE_PK -> P0_PAGE_PK; P_X -> P<page>_X, else P<page>_P_X, else the application item P_X / X;
#     prefix I_ is dropped first (IMPR I_P<page>_MODULE_ID); APP_X = the application item X only (SPSS2110 /
#     SPSS7200 APP_P_SHPG_AGNT_NBR, never the page item P<page>_SHPG_AGNT_NBR). Unknown -> NULL.
#   - no package / no ADJ_FUNS function on the page -> '*' (every function of the user, as before).
#   - an error in ADJ_FUNS -> '*' and APEX debug error; CHECK_FUNCTION still refuses a disabled function when run.
#   - the DA sends P0_PAGE_PK and every P<page>_ item of the page (pageItems) with the call, so Per Request items
#     (p_is_persistent N, e.g. P7501_MODULE_ID, not in session state after the render) and values changed in the
#     browser reach ADJ_FUNS - as the FOS calls list them in Items to Submit (checked on SPSS7501, 2026-12-17).
# The list Page Functions no longer filters by P<page>_ADJ_FUNS on page load (a function hidden at load could never
# come back); each row carries its code in data-fun (IMAGE_ATTRIBUTE) for the filter.
# =====================================================================================================================
ADJ_PROCESS_ID = '900021000070'
ADJ_PROCESS_NAME = 'ADJ_FUNS'
ADJ_PROCESS = r"""declare
    l_page  varchar2(30) := to_char(:APP_PAGE_ID);
    l_pkg   varchar2(128);
    l_owner varchar2(128);
    l_ovl   varchar2(40);
    l_call  varchar2(32767);
    l_sep   varchar2(2);
    l_item  varchar2(128);
    l_list  varchar2(32767);
    function item_of (p_arg in varchar2) return varchar2 is
        l_name varchar2(128) := regexp_replace(p_arg, '^(I_|APP_)', '');
        l_cand apex_t_varchar2;
        l_cnt  number;
        l_one  varchar2(128);
    begin
        if l_name = 'P_PAGE_PK' then
            return 'P0_PAGE_PK';
        end if;
        if p_arg like 'APP\_%' escape '\' then                 -- APP_<item> = the application item <item>
            select count(*) into l_cnt from apex_application_items ai
             where ai.application_id = :APP_ID and ai.item_name = l_name;
            return case when l_cnt > 0 then l_name end;
        end if;
        l_cand := apex_t_varchar2('P' || l_page || '_' || regexp_replace(l_name, '^P_', ''),
                                  'P' || l_page || '_' || l_name, l_name, regexp_replace(l_name, '^P_', ''));
        for k in 1 .. l_cand.count loop
            l_one := l_cand(k);
            select count(*) into l_cnt
              from (select pi.item_name from apex_application_page_items pi
                     where pi.application_id = :APP_ID and pi.page_id in (:APP_PAGE_ID, 0) and pi.item_name = l_one
                    union all
                    select ai.item_name from apex_application_items ai
                     where ai.application_id = :APP_ID and ai.item_name = l_one);
            if l_cnt > 0 then
                return l_one;
            end if;
        end loop;
        return null;
    end item_of;
begin
    -- build-time map (scripts/functions_drawer.py fill_adj_map): the call of each page, no dictionary lookup
    l_call := case :APP_PAGE_ID
/*ADJ_MAP*/
              end;
    if l_call = '*' then
        htp.prn('*');
        return;
    elsif l_call is not null then
        execute immediate l_call using out l_list;
        htp.prn(l_list);
        return;
    end if;
    -- fallback: a page whose package is not in plsql/ at build time
    select upper(regexp_replace(p.page_name, '\..*$', '')) into l_pkg
      from apex_application_pages p
     where p.application_id = :APP_ID and p.page_id = :APP_PAGE_ID;
    begin
        select x.owner, x.overload into l_owner, l_ovl
          from (select a.owner, a.overload from all_arguments a
                 where a.package_name = l_pkg and a.object_name = 'ADJ_FUNS' and a.position = 0
                 order by case a.owner when sys_context('userenv', 'current_schema') then 0 else 1 end, a.overload) x
         where rownum = 1;
    exception
        when no_data_found then
            htp.prn('*');
            return;
    end;
    l_call := 'begin :r := ' || dbms_assert.enquote_name(l_owner) || '.' || dbms_assert.enquote_name(l_pkg) || '.ADJ_FUNS(';
    for a in (select a.argument_name from all_arguments a
               where a.owner = l_owner and a.package_name = l_pkg and a.object_name = 'ADJ_FUNS'
                 and nvl(a.overload, '0') = nvl(l_ovl, '0') and a.data_level = 0 and a.position > 0
               order by a.position) loop
        l_item := item_of(a.argument_name);
        l_call := l_call || l_sep || dbms_assert.simple_sql_name(a.argument_name) || ' => '
                  || case when l_item is null then 'null' else 'v(' || dbms_assert.enquote_literal(l_item) || ')' end;
        l_sep := ', ';
    end loop;
    l_call := l_call || '); end;';
    execute immediate l_call using out l_list;
    htp.prn(l_list);
exception
    when others then
        apex_debug.error('ADJ_FUNS page %s %s: %s', :APP_PAGE_ID, l_pkg, sqlerrm);
        htp.prn('*');
end;"""
ADJ_COMMENT = ('Source: Claude Code - Forms TMPLT calls the program unit ADJ_FUNS before it shows the functions menu: '
               'the page 0 DA FUNCS OPEN calls this process, which runs <PAGE_NAME>.ADJ_FUNS with the page items '
               '(scripts/functions_drawer.py, user request 2026-12-17)')
OPEN_OLD = ",p_attribute_01=>'apex.theme.openRegion(''FUNCS'');'"
# page 0 DA FUNCS OPEN, new code: the drawer logic is the page-load DA FUNCS ADJ (below)
OPEN_JS = 'if (window.cgFuns) { cgFuns.open(); } else { apex.theme.openRegion("FUNCS"); }'
# page 0 DA "FUNCS ADJ" (Page Load, ASCII only, < 3900 bytes). Speed (user report 2026-12-20, SPSS2110 slow to
# show the functions): ADJ_FUNS is called in the background when the page is ready, so the button opens the drawer
# with the answer already there. The answer is dropped and asked again (400 ms after the last Ajax call ends) when
# an item ADJ_FUNS reads changes or any other Ajax call ends (FOS / IG save may change session state). A click while
# no answer is ready waits for it with a spinner, as before. /*ADJ_ITEMS*/ = {page: [items sent]}, only the pages
# whose package has ADJ_FUNS (fill_adj_map); any other page opens at once with every function.
ADJ_JS = ('var p = $v("pFlowStepId"), it = (/*ADJ_ITEMS*/)[p], $f = $("#FUNCS"), x = null, t = 0, '
          'show = function (r) { r = (r || "").replace(/\\s+/g, "").toUpperCase(); '
          'if (!/^[A-Z0-9_$#,*]*$/.test(r)) { if (window.console) { console.error("ADJ_FUNS", r); } r = "*"; } '
          'var all = r === "*", s = "," + r + ","; '
          '$f.find(".t-MediaList-item").each(function () { var c = ($(this).find("[data-fun]").attr("data-fun") || "").toUpperCase(); '
          '$(this).toggleClass("cg-fun-off", !(all || s.indexOf("," + c + ",") > -1)); }); '
          '$f.removeClass("cg-funs-wait").find(".cg-funcs-search").trigger("input"); }, '
          'get = function () { var q = apex.server.process("ADJ_FUNS", {pageItems: it}, {dataType: "text"}).then(null, function (j, s, e) { '
          'if (window.console) { console.error("ADJ_FUNS", s, e, j && j.responseText); } if (x === q) { x = null; } return "*"; }); return q; }, '
          'pre = function () { clearTimeout(t); t = setTimeout(function () { if ($.active) { pre(); } else if (!x) { x = get(); } }, 400); }; '
          'if ($f.length && it) { if (it.length) { $(document).on("change", "#" + it.join(",#"), function () { x = null; pre(); }); } '
          '$(document).ajaxComplete(function (e, j, o) { if (!/ADJ_FUNS/.test(o && o.data || "")) { x = null; pre(); } }); pre(); } '
          'window.cgFuns = {open: function () { if (!it) { show("*"); apex.theme.openRegion("FUNCS"); return; } '
          'x = x || get(); if (x.state() === "resolved") { x.done(show); apex.theme.openRegion("FUNCS"); return; } '
          '$f.addClass("cg-funs-wait"); apex.theme.openRegion("FUNCS"); var sp = apex.util.showSpinner($f); '
          'x.done(show).always(function () { sp.remove(); }); }};')
ADJ_EVENT_ID = '900008000040'
ADJ_ACTION_ID = '900009000040'


def page0_adj_dynamic_action():
    """wwv_flow_api calls of the page 0 DA "FUNCS ADJ" (Page Load): preloads ADJ_FUNS, defines cgFuns.open"""
    return '\n'.join([
        'wwv_flow_api.create_page_da_event(',
        ' p_id=>wwv_flow_api.id(%s)' % ADJ_EVENT_ID,
        ",p_name=>'FUNCS ADJ'",
        ',p_event_sequence=>8',
        ",p_bind_type=>'bind'",
        ",p_bind_event_type=>'ready'",
        ',p_da_event_comment=>%s' % q('Source: Claude Code - ADJ_FUNS preloaded when the page is ready, functions drawer opens at once (user report 2026-12-20, SPSS2110)'),
        ');',
        'wwv_flow_api.create_page_da_action(',
        ' p_id=>wwv_flow_api.id(%s)' % ADJ_ACTION_ID,
        ',p_event_id=>wwv_flow_api.id(%s)' % ADJ_EVENT_ID,
        ",p_event_result=>'TRUE'",
        ',p_action_sequence=>10',
        ",p_execute_on_page_init=>'Y'",
        ",p_action=>'NATIVE_JAVASCRIPT_CODE'",
        ',p_attribute_01=>%s' % q(ADJ_JS),
        ');'])

LIST_ADJ_OLD = ("'and (not exists (select 1 from APEX_APPLICATION_PAGE_ITEMS I',\n"
                "'where I.APPLICATION_ID = :APP_ID and I.PAGE_ID = :APP_PAGE_ID',\n"
                "'and I.ITEM_NAME = ''P'' || :APP_PAGE_ID || ''_ADJ_FUNS'')',\n"
                "'or upper(trim(FUN.SYS_OS_FILE_NAME)) in',\n"
                "'(select upper(trim(column_value))',\n"
                "'from table(apex_string.split(v(''P'' || :APP_PAGE_ID || ''_ADJ_FUNS''), '',''))))) X) F',\n")
LIST_ADJ_NEW = "') X) F',\n"
IMAGE_ATTR_OLD = "'null IMAGE_ATTRIBUTE,',\n"
IMAGE_ATTR_NEW = "'''data-fun=\"'' || replace(F.EVENT_NAME, ''\"'', '''') || ''\"'' IMAGE_ATTRIBUTE,',\n"


def adj_process():
    lines = ADJ_PROCESS.split('\n')
    return '\n'.join([
        'prompt --application/shared_components/logic/application_processes/adj_funs',
        'begin',
        'wwv_flow_api.create_flow_process(',
        ' p_id=>wwv_flow_api.id(%s)' % ADJ_PROCESS_ID,
        ',p_process_sequence=>1',
        ",p_process_point=>'ON_DEMAND'",
        ",p_process_type=>'NATIVE_PLSQL'",
        ",p_process_name=>'%s'" % ADJ_PROCESS_NAME,
        ',p_process_sql_clob=>wwv_flow_string.join(wwv_flow_t_varchar2(',
        ',\n'.join(q(line) for line in lines) + '))',
        ",p_process_clob_language=>'PLSQL'",
        ',p_process_comment=>%s' % q(ADJ_COMMENT),
        ');',
        'end;',
        '/'])


def patch_adj_funs(ref):
    """f345 text: On Demand process ADJ_FUNS, page 0 DA FUNCS OPEN calls it, list rows carry data-fun, no load filter"""
    if "p_process_name=>'%s'" % ADJ_PROCESS_NAME in ref or 'wwv_flow_api.id(%s)' % ADJ_PROCESS_ID in ref:
        raise SystemExit('f345.sql already has the application process ADJ_FUNS / its id')
    for old, new, what in [(LIST_ADJ_OLD, LIST_ADJ_NEW, 'the ADJ_FUNS filter of the list Page Functions'),
                           (IMAGE_ATTR_OLD, IMAGE_ATTR_NEW, 'IMAGE_ATTRIBUTE of the list Page Functions'),
                           (OPEN_OLD, ',p_attribute_01=>%s' % q(OPEN_JS), 'the code of the page 0 DA FUNCS OPEN')]:
        if ref.count(old) != 1:
            raise SystemExit('f345.sql: %s was not found exactly once' % what)
        ref = ref.replace(old, new)
    # the page 0 DA FUNCS ADJ right after FUNCS SEARCH (page0_dynamic_action, inserted by build_full_app.py)
    anchor = ',p_attribute_01=>%s\n);' % q(JS)
    if ref.count(anchor) != 1 or 'wwv_flow_api.id(%s)' % ADJ_EVENT_ID in ref:
        raise SystemExit('f345.sql: the page 0 DA FUNCS SEARCH was not found exactly once / FUNCS ADJ id is used')
    ref = ref.replace(anchor, anchor + '\n' + page0_adj_dynamic_action())
    marker = 'prompt --application/shared_components/logic/application_processes/'
    i = ref.find(marker)
    if i < 0:
        raise SystemExit('f345.sql: %s not found' % marker)
    return ref[:i] + adj_process() + '\n' + ref[i:]


# ---------------------------------------------------------------------------------------------------------------------
# fill_adj_map(out, root): the build knows every page (name + items), the application items and the package specs in
# plsql/<FORM>/<form>_spec.sql, so the call of <PAGE_NAME>.ADJ_FUNS and the items it reads are fixed here, once:
#   - process ADJ_FUNS: CASE :APP_PAGE_ID WHEN <page> THEN '<call>' / '*' (package without ADJ_FUNS) - no
#     ALL_ARGUMENTS / APEX view lookup and a soft-parsed EXECUTE IMMEDIATE at run time;
#   - DA FUNCS ADJ: {page: [items]} = only the page items ADJ_FUNS reads are sent, only for the pages whose package
#     has ADJ_FUNS; any other page (no ADJ_FUNS, or no package in plsql/: search pages, LOV dialogs) opens the drawer
#     at once with every function and no server call (2026-12-20; before, a page missing from the map made the slow
#     ALL_ARGUMENTS fallback call, which always answered '*'). The process fallback stays for direct calls.
# ---------------------------------------------------------------------------------------------------------------------
def _resolve(arg, page, page_items, app_items):
    if arg.startswith('APP_'):
        return arg[4:] if arg[4:] in app_items else None
    n = re.sub(r'^I_', '', arg)
    if n == 'P_PAGE_PK':
        return 'P0_PAGE_PK'
    for c in ('P%s_%s' % (page, re.sub(r'^P_', '', n)), 'P%s_%s' % (page, n), n, re.sub(r'^P_', '', n)):
        if c in page_items.get(page, set()) or c in page_items.get('0', set()) or c in app_items:
            return c
    return None


def _must_send(p):
    """an item ADJ_FUNS reads is sent with the call only when session state may not hold its current value:
    Per Request (p_is_persistent N) or an item the user changes (not Hidden). A Value Protected Hidden item stored
    Per Session is already in session state; posting it in the Ajax call made APEX answer 400 Bad Request (SPSS7504,
    user report 2026-12-19)."""
    hidden = "p_display_as=>'NATIVE_HIDDEN'" in p
    protected = hidden and "p_attribute_01=>'Y'" in p
    per_request = "p_is_persistent=>'N'" in p
    if protected and not per_request:
        return False
    return per_request or not hidden or "p_attribute_01=>'N'" in p


def fill_adj_map(out, root):
    import glob, json, os
    app_items = set(re.findall(r"create_flow_item\(\n p_id=>[^\n]*\n,p_name=>'([^']+)'", out))
    pages, page_items, props = {}, {}, {}
    for m in re.finditer(r"prompt --application/pages/page_\d+\n(.*?)(?=prompt --application/pages/page_|prompt --application/end_environment|\Z)",
                         out, re.S):
        body = m.group(1)
        pm = re.search(r"create_page\(\n p_id=>(\d+)\n(?:,[^\n]*\n)*?,p_name=>'([^']*)'", body)
        if not pm:
            continue
        pages[pm.group(1)] = pm.group(2).upper()
        page_items[pm.group(1)] = set(re.findall(r"create_page_item\(\n p_id=>[^\n]*\n,p_name=>'([^']+)'", body))
        for im in re.finditer(r"create_page_item\(\n p_id=>[^\n]*\n,p_name=>'([^']+)'\n(.*?)\n\);", body, re.S):
            props[im.group(1)] = im.group(2)
    cases, items = [], {}
    for page, name in sorted(pages.items(), key=lambda x: int(x[0])):
        spec = os.path.join(root, 'plsql', name, name.lower() + '_spec.sql')
        if page == '0' or not os.path.exists(spec):
            continue
        t = re.sub(r'--[^\n]*', '', open(spec, encoding='utf-8', errors='replace').read())   # comments out
        own = re.search(r'CREATE\s+OR\s+REPLACE\s+PACKAGE\s+([\w$#.]+)\s', t, re.I)
        pkg = own.group(1).upper() if own else name
        f = re.search(r'^\s*FUNCTION\s+ADJ_FUNS\b\s*(\((.*?)\))?\s*RETURN\b', t, re.I | re.M | re.S)
        if not f:
            cases.append("                  when %s then '*'" % page)
            items[page] = 0
            continue
        args = re.findall(r'(\w+)\s+IN\b', f.group(2) or '', re.I)
        parts, sent = [], []
        for a in args:
            it = _resolve(a.upper(), page, page_items, app_items)
            parts.append("%s => %s" % (a.upper(), "v(''%s'')" % it if it else 'null'))
            if it and re.match(r'^P\d+_', it) and it not in sent and _must_send(props.get(it, '')):
                sent.append(it)
        call = 'begin :r := %s.ADJ_FUNS%s; end;' % (pkg, '(%s)' % ', '.join(parts) if parts else '')
        cases.append("                  when %s then '%s'" % (page, call))
        items[page] = sent
    if out.count('/*ADJ_MAP*/') != 1 or out.count('/*ADJ_ITEMS*/') != 1:
        raise SystemExit('fill_adj_map: the ADJ_FUNS markers were not found exactly once')
    js_map = json.dumps(dict((k, v) for k, v in items.items() if v != 0), separators=(',', ':'))
    # the process text sits in wwv_flow_string.join lines: one quoted export line per CASE line
    out = out.replace("'/*ADJ_MAP*/',\n", ''.join("%s,\n" % q(c) for c in cases), 1)
    out = out.replace('/*ADJ_ITEMS*/', js_map, 1)
    m = re.search(r",p_attribute_01=>'var p = \$v\(\"pFlowStepId\"\)[^\n]*", out)
    if not m or len(m.group(0).encode('utf-8')) > 3900:
        raise SystemExit('fill_adj_map: the FUNCS ADJ code is missing or over 3900 bytes (%d)' % (len(m.group(0)) if m else 0))
    return out, len([c for c in items.values() if c != 0]), len([c for c in items.values() if c == 0])
