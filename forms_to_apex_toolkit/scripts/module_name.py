# -*- coding: utf-8 -*-
"""
module_name.py - header (hero) and browser title of every form page, central in one application process
(user requests 2026-12-03).

  "make header of all pages same as :parameter.p_module_name and make it global in page zero, because some pages use
   different names depending on the links from the application"
  "change header title as application process, because all pages are in SC_SYSTEM_OBJECTS"
  "make page title central, I have to change it in all pages"

Forms: the caller (menu, TMPLT EXECUTE_FUNCTION, PRINT_REPORT) passes P_MODULE_ID and P_MODULE_NAME = SYS_ANAME of
that SC_SYSTEM_OBJECTS row; the OLB block TITLE shows :TITLE.SCREEN_NAME := :PARAMETER.P_MODULE_NAME. One form opened
from several menu entries shows the name of the entry it was opened from.

  page 0 item          P0_MODULE_NAME (hidden, value protected) = :PARAMETER.P_MODULE_NAME; the hero region of every
                       form page shows &P0_MODULE_NAME!HTML. (the build rewrites &P<page>_HERO_TITLE.)
  application item     PAGE_TITLE: browser title of every main form page (p_step_title &PAGE_TITLE., the build
                       rewrites '&SYS_ANAME.'); its format is in the process below only
  application process  MODULE NAME (Before Header, seq 4: after SCREEN ENTRY RESET, FORM VERSION, PAGE LAST UPDATE),
                       on a form page (has P<page>_MODULE_ID; a modal dialog keeps the caller's name):
                         1. SYSOBJ_ID passed by the link of the menu application (the key of SC_SYSTEM_OBJECTS,
                            user 2026-12-03), when it is a module of this form -> P<page>_MODULE_ID (the functions
                            drawer lists that module's functions); used once (cleared), so a later in-app link wins
                         1b. no module (a search page row link clears the cache of the page, P<page>_MODULE_ID
                            too): the screen's module kept in the application item P_MODULE_ID (Forms
                            :PARAMETER.P_MODULE_ID), when it is a module of this form (user report 2026-12-03, SPSS2110)
                         2. name = SYS_ANAME of the module: SYSOBJ_ID of the link, else P<page>_MODULE_ID passed by an
                            in-app link (the drawer, a function call ...), else the first module of the form
                            (FORMS_APX.GET_MODULE_ID), else the form name (SPSS2410 has no row of its own)
                         3. P0_MODULE_NAME, SYS_ANAME, P<page>_HERO_TITLE (report title argument of the report pages)
                            := name; PAGE_TITLE := name | الإصدار FORM_VERSION
  application process  MODULE PARAMETERS (Before Header, seq 5, split from MODULE NAME, user request 2026-12-14):
                       steps 3a and 4 below, for the module MODULE NAME chose (application item P_MODULE_ID, only a
                       known module) and its menu-link flag MODULE_FROM_MENU (set by MODULE NAME, used once)
                         4. parameters of the module (user 2026-12-03: "each link in SC_SYSTEM_OBJECTS uses
                            SC_PORT_SETTING as parameters, one form used by many links with different data", SPSS2110
                            reference: TMPLT EXECUTE_FUNCTION c_modudle_parameter -> ADD_PARAMETER(VAR_NAME, VAR_VALUE)):
                            every VAR_NAME of any module of this form -> application items VAR_NAME / P_VAR_NAME and page
                            items P<page>_VAR_NAME / P<page>_P_VAR_NAME = value of the current module (row of the user's port, else PORT_CD 99),
                            the Forms Initial Value when the module has none or is only the form's first one
                         3a. Initial Value of the other parameters of the form (Forms XML ParameterInitializeValue), when
                            the caller passed none (every page of the form, a modal dialog too, only
                            the empty items; again after step 1 for the application items on a menu link)
                         5. G_SYSTEM_OBJ (:GLOBAL.SYSTEM_OBJ, BUTTON_LAST CALL_MENUES) = the system (SYS_TYPE 2) of the
                            module of a menu link, used in the report number P_SYS_ID || '-' || P_REP_NO
  page process         HEADER TITLE (FORMS_APX.HEADER_TITLE, still written by the generators) is removed by the build.
scripts/build_full_app.py applies it; apex/Reference/f345.sql and the component exports stay unchanged.
"""
import re
from functions_drawer import q

ITEM = 'P0_MODULE_NAME'
ITEM_ID = '900004000010'          # f345 numbering, the IMPR "9000" range, kind 04 = page item
TITLE_ITEM = 'PAGE_TITLE'
TITLE_ITEM_ID = '900020000030'    # kind 20 = application item
MODULE_ITEM = 'P_MODULE_ID'       # Forms :PARAMETER.P_MODULE_ID of the current screen
MODULE_ITEM_ID = '900020000040'
SYSTEM_ITEM = 'G_SYSTEM_OBJ'      # Forms :GLOBAL.SYSTEM_OBJ (FORMS_APX.GET_GLOBAL('SYSTEM_OBJ'))
SYSTEM_ITEM_ID = '900020000050'
SYSTEM_COMMENT = ('Source: BUTTON_LAST.CALL_MENUES :GLOBAL.SYSTEM_OBJ (system of the menu link, SC_SYSTEM_OBJECTS SYS_TYPE 2), '
                  'set by the application process MODULE NAME; report number P_SYS_ID (scripts/module_name.py)')
PROCESS_ID = '900021000030'
PARAMETERS_PROCESS_ID = '900021000060'
FROM_MENU_ITEM = 'MODULE_FROM_MENU'   # Y: MODULE NAME took the module from the menu link; read once by MODULE PARAMETERS
FROM_MENU_ITEM_ID = '900020000090'
FROM_MENU_COMMENT = ('Y when the application process MODULE NAME took the module from the link of the menu application '
                     '(SYSOBJ_ID); read and cleared by MODULE PARAMETERS (scripts/module_name.py)')
PARAMETERS_COMMENT = ('Source: BUTTON_LAST CALL_RUN_FORM / TMPLT EXECUTE_FUNCTION ADD_PARAMETER - Forms parameters of the '
                      'module (SC_PORT_SETTING) and their Initial Values, split from MODULE NAME (user request 2026-12-14, '
                      'scripts/module_name.py)')
COMMENT = ('Source: CIC_OLB :PARAMETER.P_MODULE_NAME (TITLE.SCREEN_NAME) - header and browser title of every page, '
           'user requests 2026-12-03 (scripts/module_name.py)')

PROCESS = r"""declare
    l_item  varchar2(100) := 'P' || :APP_PAGE_ID || '_MODULE_ID';
    l_hero  varchar2(100) := 'P' || :APP_PAGE_ID || '_HERO_TITLE';
    l_mode  varchar2(30);
    l_form  varchar2(100);
    l_has   number;
    l_count number;
    l_id    varchar2(40);
    l_name  varchar2(400);
    l_given varchar2(1) := 'N';     -- Y: the module is known (link / in-app link / kept), not the first module of the form
    l_value varchar2(4000);
    l_from_menu varchar2(1) := 'N';  -- Y: opened by the link of the menu application (SYSOBJ_ID)
begin
    -- Forms :PARAMETER.P_MODULE_NAME = header and browser title of every form page (scripts/module_name.py)
    select max(p.page_mode), max(upper(regexp_substr(p.page_alias, '^[^-]+')))
      into l_mode, l_form
      from apex_application_pages p
     where p.application_id = :APP_ID
       and p.page_id        = :APP_PAGE_ID;
    select count(*) into l_has
      from apex_application_page_items i
     where i.application_id = :APP_ID
       and i.page_id        = :APP_PAGE_ID
       and i.item_name      = l_item;
    -- not a form page, or a modal dialog: it keeps the name of the screen that opened it
    if l_has = 0 or upper(l_mode) like '%DIALOG%' then
        return;
    end if;
    -- 1. module passed by the link of the menu application (Forms P_MODULE_ID), when it is a module of this form
    if :SYSOBJ_ID is not null then
        begin
            select max(to_char(o.sysobj_id)) into l_id
              from sc_system_objects o
             where o.sysobj_id = to_number(:SYSOBJ_ID)
               and upper(regexp_replace(o.sys_os_file_name, '\..*$', '')) = l_form;
        exception
            when value_error or invalid_number then
                l_id := null;
        end;
        :SYSOBJ_ID := null;    -- used once: it never names a later screen
        if l_id is not null then
            -- a form opened from the menu starts empty (Forms opens a new form instance; user request 2026-12-13,
            -- SPSS7501 kept the last container and re-ran its search on opening): MENU_RESET_FORMS of module_name.py
            if l_form in (%s) then
                apex_util.clear_page_cache(:APP_PAGE_ID);
                :P0_PAGE_PK := null;
            end if;
            apex_util.set_session_state(l_item, l_id);
            l_from_menu := 'Y';
        end if;
    end if;
    -- 1b. the page came back without its module (a search page row link clears the cache of the page, P<page>_MODULE_ID
    --     too): the module of the screen kept in the application item P_MODULE_ID, when it is a module of this form
    if l_id is null and v(l_item) is null and :P_MODULE_ID is not null then
        begin
            select max(to_char(o.sysobj_id)) into l_id
              from sc_system_objects o
             where o.sysobj_id = to_number(:P_MODULE_ID)
               and upper(regexp_replace(o.sys_os_file_name, '\..*$', '')) = l_form;
        exception
            when value_error or invalid_number then
                l_id := null;
        end;
        if l_id is not null then
            apex_util.set_session_state(l_item, l_id);
        end if;
    end if;
    -- 2. name = SYS_ANAME of the module the screen is opened as (Forms: the caller passes P_MODULE_NAME = SYS_ANAME of
    --    P_MODULE_ID): SYSOBJ_ID of the link, else P<page>_MODULE_ID of an in-app link (drawer, function call),
    --    else the first module of the form
    if l_id is null and v(l_item) is not null then
        begin
            select max(to_char(o.sysobj_id)) into l_id
              from sc_system_objects o
             where o.sysobj_id = to_number(v(l_item))
               and upper(regexp_replace(o.sys_os_file_name, '\..*$', '')) = l_form;
        exception
            when value_error or invalid_number then
                l_id := null;
        end;
    end if;
    if l_id is not null then
        l_given := 'Y';
    end if;
    l_id := nvl(l_id, FORMS_APX.GET_MODULE_ID(P_MODULE_ID => v(l_item), FORM_NAME => l_form));
    begin
        select max(o.sys_aname) into l_name
          from sc_system_objects o
         where o.sysobj_id = to_number(l_id);
    exception
        when value_error or invalid_number then
            l_name := null;
    end;
    -- a form without a row in SC_SYSTEM_OBJECTS: the form name (Forms window title)
    l_name := nvl(l_name, l_form);
    -- Forms :PARAMETER.P_MODULE_ID of the screen: survives a clear cache of the page (1b). Only a known module: the
    -- first module of the form kept here would count as known on the next request and pass its parameters (step 4)
    :P_MODULE_ID := case when l_given = 'Y' then l_id end;
    -- :GLOBAL.SYSTEM_OBJ (BUTTON_LAST CALL_MENUES: the system button clicked, SC_SYSTEM_OBJECTS SYS_TYPE 2, e.g. 18
    -- sea shipping): system of the module of a menu link; kept for the in-app calls (P_SYS_ID / REPORT_NO of the reports)
    if l_from_menu = 'Y' or (l_given = 'Y' and :G_SYSTEM_OBJ is null) then
        select max(o.sysobj_id) into l_value
          from sc_system_objects o
         where o.sys_type = 2
         start with o.sysobj_id = to_number(l_id)
       connect by nocycle o.sysobj_id = prior o.mainsysobj_id;
        :G_SYSTEM_OBJ := nvl(l_value, :G_SYSTEM_OBJ);
    end if;
    -- 3. header (hero &P0_MODULE_NAME.), SYS_ANAME and the report title argument
    :P0_MODULE_NAME := l_name;
    :SYS_ANAME      := l_name;
    select count(*) into l_count
      from apex_application_page_items i
     where i.application_id = :APP_ID
       and i.page_id        = :APP_PAGE_ID
       and i.item_name      = l_hero;
    if l_count > 0 then
        apex_util.set_session_state(l_hero, l_name);
    end if;
    -- browser title of every main form page (p_step_title &PAGE_TITLE.): change its format here only
    :PAGE_TITLE := l_name || case when :FORM_VERSION is not null then ' | الإصدار ' || :FORM_VERSION end;
    -- the parameters of the module are set by the next application process MODULE PARAMETERS (seq 5)
    :MODULE_FROM_MENU := l_from_menu;
end;"""
PARAMETERS_PROCESS = r"""declare
    l_item  varchar2(100) := 'P' || :APP_PAGE_ID || '_MODULE_ID';
    l_mode  varchar2(30);
    l_form  varchar2(100);
    l_has   number;
    l_id    varchar2(40);
    l_given varchar2(1) := 'N';     -- Y: the module is known (P_MODULE_ID set by MODULE NAME), not the first module of the form
    l_value varchar2(4000);
    l_from_menu varchar2(1) := 'N';  -- Y: opened by the link of the menu application (SYSOBJ_ID)
    l_defaults apex_t_varchar2 := apex_t_varchar2();   -- NAME=VALUE: Initial Value of the Forms parameters of the form
    -- Forms parameter X -> application items X / P_X, page items P<page>_X / P<page>_P_X (CLAUDE.md 4a)
    procedure set_parameter(p_name varchar2, p_value varchar2, p_only_null boolean) is
    begin
        for t in (select i.item_name, 'A' kind
                    from apex_application_items i
                   where i.application_id = :APP_ID
                     and i.item_name in (p_name, 'P_' || p_name)
                  union
                  select pi.item_name, 'P' kind
                    from apex_application_page_items pi
                   where pi.application_id = :APP_ID
                     and pi.page_id        = :APP_PAGE_ID
                     and pi.item_name in ('P' || :APP_PAGE_ID || '_' || p_name,
                                          'P' || :APP_PAGE_ID || '_P_' || p_name)) loop
            -- p_only_null: a value passed by the caller wins; an application item is shared by all forms, so on a
            -- new form instance (menu link) it takes the Initial Value of this form
            if not p_only_null or v(t.item_name) is null or (t.kind = 'A' and l_from_menu = 'Y') then
                apex_util.set_session_state(t.item_name, p_value);
            end if;
        end loop;
    end set_parameter;
    function initial_value(p_name varchar2) return varchar2 is
    begin
        for i in 1 .. l_defaults.count loop
            if upper(substr(l_defaults(i), 1, instr(l_defaults(i), '=') - 1)) = upper(p_name) then
                return substr(l_defaults(i), instr(l_defaults(i), '=') + 1);
            end if;
        end loop;
        return null;
    end initial_value;
begin
    -- Forms parameters of the screen (scripts/module_name.py): Initial Values + SC_PORT_SETTING rows of the module
    -- that the application process MODULE NAME (seq 4) has chosen
    select max(p.page_mode), max(upper(regexp_substr(p.page_alias, '^[^-]+')))
      into l_mode, l_form
      from apex_application_pages p
     where p.application_id = :APP_ID
       and p.page_id        = :APP_PAGE_ID;
    -- opened by the link of the menu application: set by MODULE NAME, used once
    l_from_menu := nvl(:MODULE_FROM_MENU, 'N');
    :MODULE_FROM_MENU := null;
    -- Initial Value of the ModuleParameters of the form (Forms XML ParameterInitializeValue, scripts/module_name.py
    -- PARAMETER_DEFAULTS; user request 2026-12-14): a parameter not passed keeps its Initial Value
    %DEFAULTS%
    -- every page of the form (a dialog, a page without a module too): only the items the caller left empty; the
    -- application items take the Initial Value of this form on a menu link (set_parameter)
    for i in 1 .. l_defaults.count loop
        set_parameter(substr(l_defaults(i), 1, instr(l_defaults(i), '=') - 1),
                      substr(l_defaults(i), instr(l_defaults(i), '=') + 1), true);
    end loop;
    select count(*) into l_has
      from apex_application_page_items i
     where i.application_id = :APP_ID
       and i.page_id        = :APP_PAGE_ID
       and i.item_name      = l_item;
    -- not a form page, or a modal dialog: it keeps the parameters of the screen that opened it
    if l_has = 0 or upper(l_mode) like '%DIALOG%' then
        return;
    end if;
    -- module of the screen: MODULE NAME keeps it in P_MODULE_ID only when it is known (menu link / in-app link /
    -- kept); the first module of the form passes no parameter
    l_id := :P_MODULE_ID;
    if l_id is not null then
        l_given := 'Y';
    end if;
    -- 4. parameters of the module (Forms menu / TMPLT EXECUTE_FUNCTION: for i in c_modudle_parameter(MID) loop
    --    ADD_PARAMETER(pl_id, i.VAR_NAME, TEXT_PARAMETER, i.VAR_VALUE)): one form, many menu entries, each with its own
    --    SC_PORT_SETTING rows (SPSS2110: P_MFST_TYPE / P_TRNFRD_MFST). Every VAR_NAME of a module of this form is set
    --    to the value of the current module, NULL when it has none (Forms: a parameter not passed keeps its Initial
    --    Value, the packages NVL to it); a module that is not known (first module of the form) passes no parameter.
    --    Targets: the application items VAR_NAME / P_VAR_NAME and the page items P<page>_VAR_NAME / P<page>_P_VAR_NAME.
    for r in (select distinct upper(s.var_name) var_name
                from sc_port_setting s
                join sc_system_objects o
                  on o.sysobj_id = s.sysobj_id
                 and upper(regexp_replace(o.sys_os_file_name, '\..*$', '')) = l_form) loop
        l_value := null;
        if l_given = 'Y' then
            -- the row of the user's port first, else the central row (PORT_CD 99, NALSALEH CENTRALIZED PROJECT);
            -- Forms parameter names are not case sensitive
            select max(s.var_value) keep (dense_rank first order by case when s.port_cd = to_number(:P_CURR_PORT_CD)
                                                                          then 1 when s.port_cd = 99 then 2 else 3 end)
              into l_value
              from sc_port_setting s
             where s.sysobj_id       = to_number(l_id)
               and upper(s.var_name) = r.var_name;
        end if;
        -- not set by the module: the Initial Value of the Forms parameter (NULL when it has none). Every item of the
        -- parameter (CLAUDE.md 4a; IMPR1110 PRSNL_IMPR -> P_PRSNL_IMPR + P1110_P_PRSNL_IMPR), so a page that copies
        -- the application item into its page item (PARAMETERS ENTRY, NVL) never keeps the value of another module
        set_parameter(r.var_name, nvl(l_value, initial_value(r.var_name)), false);
    end loop;
end;"""
# Forms parameters set elsewhere: user / login parameters (scripts/user_parameters.py), module and report numbering
NOT_DEFAULTED = {'P_MODULE_ID', 'P_MODULE_NAME', 'P_SYS_ID', 'P_REP_NO', 'P_CURR_PORT_CD', 'P_PORT_TYPE', 'P_WS_ID',
                 'P_USER_ID', 'P_USER_NAME', 'P_USER_TYPE', 'P_CLASS_CD', 'P_JOB_ID', 'P_BRKR_PORT_CD',
                 'P_SHPG_AGNT_NBR', 'P_BRKR_NBR', 'P_LIC_TYPE', 'P_BANK_CD', 'P_BANK_BRNCH_CD',
                 # Forms runtime only: report server path / file (ARD packages), report number (FORMS_APX
                 # REPORT_NUMBER), group (never read, user_parameters.py), window position
                 'P_REPORT_PATH', 'P_REPORT_PATH2', 'P_REPORT_FILE', 'P_REPORT_FILE2', 'P_REPORT_NO', 'P_GROUP_CD',
                 'WINDOW_X_POS', 'WINDOW_Y_POS'}


# Forms test values left in the module, never applied (user decision 2026-12-14): SPSS2140 manifest key of a test record
NOT_DEFAULTED_FORM = {'SPSS2140': {'P_CNTNR_SEQ', 'P_MFST_DT', 'P_MFST_NBR', 'P_MFST_TYPE', 'P_PORT_CD'}}


def parameter_defaults():
    """{FORM: [(NAME, initial value)]}: ModuleParameters with a ParameterInitializeValue (user request 2026-12-14:
    a parameter the form uses that MODULE NAME does not set keeps its Forms default, set before header)"""
    import glob, os
    from xml.sax.saxutils import unescape
    root = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'forms')
    out = {}
    for path in sorted(glob.glob(os.path.join(root, '*', '*_fmb.xml'))):
        form = os.path.basename(path)[:-8].upper()
        if not glob.glob(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'gen_apex_%s.py' % form.lower())):
            continue                                  # no APEX page for this form
        text = open(path, encoding='utf-8', errors='ignore').read()
        used = set(n.upper() for n in re.findall(r':PARAMETER\.([A-Za-z0-9_$#]+)', text, re.I))
        for m in re.finditer(r'<ModuleParameter Name="([^"]+)"[^>]*?ParameterInitializeValue="([^"]+)"', text):
            name, value = m.group(1).upper(), unescape(m.group(2), {'&quot;': '"', '&apos;': "'"})
            if name not in NOT_DEFAULTED and name in used and name not in NOT_DEFAULTED_FORM.get(form, ()):   # only parameters the form reads
                out.setdefault(form, []).append((name, value))
    return out


def defaults_plsql():
    forms = parameter_defaults()
    if not forms:
        return 'null;'
    lines = ['case l_form']
    for form, pairs in sorted(forms.items()):
        lines.append("        when '%s' then l_defaults := apex_t_varchar2(%s);" % (
            form, ', '.join("'%s=%s'" % (n, v.replace("'", "''")) for n, v in pairs)))
    lines.append('        else null;')
    lines.append('    end case;')
    return '\n'.join(lines)


MENU_RESET_FORMS = ['SPSS7501']   # forms that start empty when opened from the menu (user request 2026-12-13)
PARAMETERS_PROCESS = PARAMETERS_PROCESS.replace('%DEFAULTS%', defaults_plsql())
PROCESS = PROCESS.replace('l_form in (%s)', 'l_form in (%s)' % ', '.join("'%s'" % f for f in MENU_RESET_FORMS))

HEADER_PROCESS = re.compile(r"wwv_flow_api\.create_page_process\(\n(?:(?!\n\);\n).)*?"
                            r",p_process_name=>'HEADER TITLE'\n.*?\n\);\n", re.S)
OLD_ITEM_COMMENT = 'f345 hero title (FORMS_APX.HEADER_TITLE)'
NEW_ITEM_COMMENT = 'header / report title, filled by the application process MODULE NAME (scripts/module_name.py)'
STEP_TITLE = ",p_step_title=>'&SYS_ANAME.'\n"
NEW_STEP_TITLE = ",p_step_title=>'&%s.'\n" % TITLE_ITEM


def application_process(name='MODULE NAME', process_id=PROCESS_ID, sequence=4, text=None, comment=COMMENT):
    text = PROCESS if text is None else text
    return '\n'.join([
        'prompt --application/shared_components/logic/application_processes/%s' % name.lower().replace(' ', '_'),
        'begin',
        'wwv_flow_api.create_flow_process(',
        ' p_id=>wwv_flow_api.id(%s)' % process_id,
        ',p_process_sequence=>%d' % sequence,
        ",p_process_point=>'BEFORE_HEADER'",
        ",p_process_type=>'NATIVE_PLSQL'",
        ",p_process_name=>'%s'" % name,
        ',p_process_sql_clob=>wwv_flow_string.join(wwv_flow_t_varchar2(',
        ',\n'.join(q(line) for line in text.split('\n')) + '))',
        ",p_process_clob_language=>'PLSQL'",
        ',p_process_comment=>%s' % q(comment),
        ');',
        'end;',
        '/'])


def parameters_process():
    """MODULE PARAMETERS (Before Header, seq 5, right after MODULE NAME): Initial Values + SC_PORT_SETTING rows"""
    return application_process('MODULE PARAMETERS', PARAMETERS_PROCESS_ID, 5, PARAMETERS_PROCESS, PARAMETERS_COMMENT)


def application_item():
    return '\n'.join([
        'prompt --application/shared_components/logic/application_items/page_title',
        'begin',
        'wwv_flow_api.create_flow_item(',
        ' p_id=>wwv_flow_api.id(%s)' % TITLE_ITEM_ID,
        ",p_name=>'%s'" % TITLE_ITEM,
        ",p_protection_level=>'I'",
        ',p_item_comment=>%s' % q(COMMENT),
        ');',
        'end;',
        '/'])


def module_item(item=MODULE_ITEM, item_id=MODULE_ITEM_ID, comment=COMMENT):
    return '\n'.join([
        'prompt --application/shared_components/logic/application_items/%s' % item.lower(),
        'begin',
        'wwv_flow_api.create_flow_item(',
        ' p_id=>wwv_flow_api.id(%s)' % item_id,
        ",p_name=>'%s'" % item,
        ",p_protection_level=>'I'",
        ',p_item_comment=>%s' % q(comment),
        ');',
        'end;',
        '/'])


def page0_item():
    return '\n'.join([
        'wwv_flow_api.create_page_item(',
        ' p_id=>wwv_flow_api.id(%s)' % ITEM_ID,
        ",p_name=>'%s'" % ITEM,
        ',p_item_sequence=>60',
        ",p_display_as=>'NATIVE_HIDDEN'",
        ",p_attribute_01=>'Y'",
        ',p_item_comment=>%s' % q(COMMENT),
        ');'])


def patch(ref):
    """f345 text with the page 0 item P0_MODULE_NAME, the application item PAGE_TITLE and the process MODULE NAME"""
    for name in ("p_name=>'%s'" % ITEM, "p_name=>'%s'" % TITLE_ITEM, "p_name=>'%s'" % MODULE_ITEM,
                 "p_name=>'%s'" % SYSTEM_ITEM, "p_name=>'%s'" % FROM_MENU_ITEM, "p_process_name=>'MODULE NAME'",
                 "p_process_name=>'MODULE PARAMETERS'"):
        if name in ref:
            raise SystemExit('f345.sql already has %s' % name)
    for i in (ITEM_ID, TITLE_ITEM_ID, MODULE_ITEM_ID, SYSTEM_ITEM_ID, FROM_MENU_ITEM_ID, PROCESS_ID, PARAMETERS_PROCESS_ID):
        if 'wwv_flow_api.id(%s)' % i in ref:
            raise SystemExit('module_name: id %s already used in f345.sql' % i)
    for marker, block in [('prompt --application/shared_components/logic/application_items/', application_item()),
                          ('prompt --application/shared_components/logic/application_items/', module_item()),
                          ('prompt --application/shared_components/logic/application_items/',
                           module_item(SYSTEM_ITEM, SYSTEM_ITEM_ID, SYSTEM_COMMENT)),
                          ('prompt --application/shared_components/logic/application_items/',
                           module_item(FROM_MENU_ITEM, FROM_MENU_ITEM_ID, FROM_MENU_COMMENT)),
                          ('prompt --application/shared_components/logic/application_processes/', parameters_process()),
                          ('prompt --application/shared_components/logic/application_processes/',
                           application_process())]:
        i = ref.find(marker)
        if i < 0:
            raise SystemExit('f345.sql: %s not found' % marker)
        ref = ref[:i] + block + '\n' + ref[i:]
    p0 = ref.index('prompt --application/pages/page_00000\n')
    p0_end = ref.index('\nend;\n/\nprompt --', p0)
    return ref[:p0_end] + '\n' + page0_item() + ref[p0_end:]


def fix(body):
    """component export text: no page process HEADER TITLE (the application process names the page), heroes show
    &P0_MODULE_NAME!HTML., main form pages have the browser title &PAGE_TITLE."""
    body = HEADER_PROCESS.sub('', body)
    body = body.replace(OLD_ITEM_COMMENT, NEW_ITEM_COMMENT)
    body = re.sub(r'(cg-hero-t">)&P\d+_HERO_TITLE\.', r'\1&%s!HTML.' % ITEM, body)

    def page(m):
        block = m.group(0)
        page_id = re.search(r'wwv_flow_api\.create_page\(\n p_id=>(\d+)\n', block)
        if page_id and "p_name=>'P%s_MODULE_ID'" % page_id.group(1) in block and "p_page_mode=>'MODAL'" not in block:
            block = block.replace(STEP_TITLE, NEW_STEP_TITLE, 1)
        return block
    return re.sub(r'^prompt --application/pages/page_\d+\n.*?(?=^prompt --application/pages/page_|\Z)', page, body,
                  flags=re.M | re.S)


def check(text):
    """problems left in a component export (after fix)"""
    out = []
    if re.search(r'cg-hero-t">&P\d+_HERO_TITLE\.', text):
        out.append('hero shows &P<page>_HERO_TITLE. instead of &%s!HTML. (scripts/module_name.py)' % ITEM)
    if OLD_ITEM_COMMENT in text:
        out.append('item comment still names FORMS_APX.HEADER_TITLE (scripts/module_name.py)')
    if "p_process_name=>'HEADER TITLE'" in text:
        out.append('page process HEADER TITLE left (the application process MODULE NAME names the page)')
    for m in re.finditer(r'^prompt --application/pages/page_\d+\n.*?(?=^prompt --application/pages/page_|\Z)', text,
                         re.M | re.S):
        block = m.group(0)
        page_id = re.search(r'wwv_flow_api\.create_page\(\n p_id=>(\d+)\n', block)
        if page_id and "p_name=>'P%s_MODULE_ID'" % page_id.group(1) in block \
                and "p_page_mode=>'MODAL'" not in block and NEW_STEP_TITLE not in block:
            out.append('page %s: browser title is not &%s. (scripts/module_name.py)' % (page_id.group(1), TITLE_ITEM))
    return out
