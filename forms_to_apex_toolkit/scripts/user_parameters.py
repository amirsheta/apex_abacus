# -*- coding: utf-8 -*-
"""
user_parameters.py - the user parameters of the Forms login, set once after login (user request 2026-12-03:
"there is form button last, it has links, read it to understand what happened in forms to apply it in apex").

Forms: USER_LOGIN (USER_TERMINALS) reads the user's row of SC_USERS and NEW_FORM('BUTTON_LAST') passes it on; every
menu link (BUTTON_LAST.CALL_RUN_FORM / CALL_RUN_REPORT) passes the same list again to the called form:

    P_USER_ID       :USERNAME                     P_JOB_ID        SC_USERS.JOB_ID
    P_USER_NAME     SC_USERS.USR_ANAME            P_BRKR_PORT_CD  SC_USERS.BRKR_PORT_CD
    P_USER_TYPE     SC_USERS.USR_TYPE_CD          P_SHPG_AGNT_NBR SC_USERS.SHPG_AGNT_NBR
    P_CLASS_CD      SC_USERS.CLASS_CD             P_BRKR_NBR      SC_USERS.LIC_NBR
    P_CURR_PORT_CD  :GLOBAL.V_PORT_CD             P_LIC_TYPE      SC_USERS.LIC_TYPE
    P_PORT_TYPE     SC_PORT_SETTING PORT_TYPE     P_BANK_CD       SC_USERS.BANK_CD
    P_WS_ID         :GLOBAL.V_WS_ID               P_BANK_BRNCH_CD SC_USERS.BANK_BRNCH_CD
    (+ P_MODULE_ID / P_MODULE_NAME / the SC_PORT_SETTING rows of the module: scripts/module_name.py)

APEX: the f345 process "After Auth" sets SSO_APP_USER, P_CURR_PORT_CD, P_PORT_TYPE, P_GLOBAL_V_WS_ID, V_USR_NAME,
V_USR_TYPE, V_CLASS_CD, V_JOB_ID, P_CLASS_CD, but not P_JOB_ID, P_SHPG_AGNT_NBR, P_BRKR_NBR ... that the converted
pages read (SPSS2110: an agent user without P_SHPG_AGNT_NBR gets 18-70; the agent filters see every agent). The
application process USER PARAMETERS (After Login, seq 2, after "After Auth") sets each of them when the application
has an application item of that name, so a new form only needs its application item. P_GROUP_CD is not read by the
Forms login query (V_GROUP_ID stays NULL there too) and is not set.
scripts/build_full_app.py applies it; apex/Reference/f345.sql stays unchanged.
"""
from functions_drawer import q

PROCESS_ID = '900021000040'       # f345 numbering, kind 21 = application process
COMMENT = ('Source: USER_LOGIN.USER_TERMINALS (SC_USERS) -> BUTTON_LAST parameters -> every called form '
           '(CALL_RUN_FORM ADD_PARAMETER); user request 2026-12-03 (scripts/user_parameters.py)')

PROCESS = r"""declare
    l_user sc_users%rowtype;
    procedure set_parameter (p_item in varchar2, p_value in varchar2) is
        l_count number;
    begin
        select count(*) into l_count
          from apex_application_items i
         where i.application_id = :APP_ID
           and i.item_name      = p_item;
        if l_count > 0 then
            apex_util.set_session_state(p_item, p_value);
        end if;
    end set_parameter;
begin
    -- Forms login (USER_LOGIN.USER_TERMINALS) -> BUTTON_LAST -> CALL_RUN_FORM: the user parameters of every form
    begin
        select *
          into l_user
          from sc_users a
         where upper(a.user_id) = upper(:SSO_APP_USER)
           and a.port_cd        = :P_CURR_PORT_CD;
    exception
        when no_data_found or too_many_rows then
            return;
    end;
    set_parameter('P_USER_ID',       :SSO_APP_USER);
    set_parameter('P_USER_NAME',     l_user.usr_aname);
    set_parameter('P_USER_TYPE',     to_char(l_user.usr_type_cd));
    set_parameter('P_CLASS_CD',      to_char(l_user.class_cd));
    set_parameter('P_JOB_ID',        to_char(l_user.job_id));
    set_parameter('P_BRKR_PORT_CD',  to_char(l_user.brkr_port_cd));
    set_parameter('P_SHPG_AGNT_NBR', to_char(l_user.shpg_agnt_nbr));
    set_parameter('P_BRKR_NBR',      to_char(l_user.lic_nbr));
    set_parameter('P_LIC_TYPE',      to_char(l_user.lic_type));
    set_parameter('P_BANK_CD',       to_char(l_user.bank_cd));
    set_parameter('P_BANK_BRNCH_CD', to_char(l_user.bank_brnch_cd));
end;"""


def application_process():
    return '\n'.join([
        'prompt --application/shared_components/logic/application_processes/user_parameters',
        'begin',
        'wwv_flow_api.create_flow_process(',
        ' p_id=>wwv_flow_api.id(%s)' % PROCESS_ID,
        ',p_process_sequence=>2',
        ",p_process_point=>'AFTER_LOGIN'",
        ",p_process_type=>'NATIVE_PLSQL'",
        ",p_process_name=>'USER PARAMETERS'",
        ',p_process_sql_clob=>wwv_flow_string.join(wwv_flow_t_varchar2(',
        ',\n'.join(q(line) for line in PROCESS.split('\n')) + '))',
        ",p_process_clob_language=>'PLSQL'",
        ',p_process_comment=>%s' % q(COMMENT),
        ');',
        'end;',
        '/'])


def patch(ref):
    """f345 text with the After Login process USER PARAMETERS"""
    if "p_process_name=>'USER PARAMETERS'" in ref or 'wwv_flow_api.id(%s)' % PROCESS_ID in ref:
        raise SystemExit('f345.sql already has USER PARAMETERS / id %s' % PROCESS_ID)
    if "p_process_name=>'After Auth'" not in ref:
        raise SystemExit('user_parameters: f345 process After Auth not found')
    marker = 'prompt --application/shared_components/logic/application_processes/'
    i = ref.find(marker)
    if i < 0:
        raise SystemExit('f345.sql: %s not found' % marker)
    return ref[:i] + application_process() + '\n' + ref[i:]
