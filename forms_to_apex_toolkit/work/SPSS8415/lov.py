p='plsql_templates/lov_apx.sql'; t=open(p,encoding='utf-8').read()
t=t.replace('-- Version     : 044','-- Version     : 045',1)
t=t.replace("Other functions unchanged. Previous version: rollback/LOV_APX/v043/\n",
 "Other functions unchanged. Previous version: rollback/LOV_APX/v043/\n"
 "--               2026-12-10 Claude Code 045 SPSS8415: new LOV_ALL_PORT_CONTRACTORS (LOV form LOV_PORT_CONTR: every\n"
 "--                          PORT_CONTRACTORS row, no status / port filter; R = D = PORT_CNTRCTR_CD, PORT_CNTRCTR_ANAME =\n"
 "--                          Additional Output). Existing functions unchanged. Previous version: rollback/LOV_APX/v044/\n",1)
t=t.replace("'VERSION NO. IS:' || '044'","'VERSION NO. IS:' || '045'",1)
spec_anchor="    FUNCTION LOV_PORT_CONTRACTORS (P_PORT_ITEM IN VARCHAR2)\n       RETURN VARCHAR2;\n"
assert t.count(spec_anchor)==1
t=t.replace(spec_anchor, spec_anchor+
"    -- Source: SPSS8415 CALLING_PARAMETERS.PORT_CNTRCTR_CD.KEY-LISTVAL -> LOV form LOV_PORT_CONTR (block PORT_CONTRACTORS,\n"
"    -- no WHERE). Columns: D = R = PORT_CNTRCTR_CD, PORT_CNTRCTR_ANAME, PORT_CNTRCTR_ENAME. Every port contractor.\n"
"    FUNCTION LOV_ALL_PORT_CONTRACTORS\n       RETURN VARCHAR2;\n")
body_anchor="    END LOV_PORT_CONTRACTORS;\n"
assert t.count(body_anchor)==1
t=t.replace(body_anchor, body_anchor+"""
    FUNCTION LOV_ALL_PORT_CONTRACTORS
       RETURN VARCHAR2
    IS
    BEGIN
       RETURN    c_lov_select || 'pc.port_cntrctr_cd d, pc.port_cntrctr_cd r, pc.port_cntrctr_aname, pc.port_cntrctr_ename'
              || ' FROM port_contractors pc'
              || ' ORDER BY pc.port_cntrctr_cd';
    END LOV_ALL_PORT_CONTRACTORS;
""")
open(p,'w',encoding='utf-8').write(t)
