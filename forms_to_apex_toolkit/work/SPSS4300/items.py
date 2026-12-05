import sys, xml.etree.ElementTree as ET, html
ns={'f':'http://xmlns.oracle.com/Forms'}
fm=ET.parse(sys.argv[1]).getroot().find('f:FormModule',ns)
for b in fm.findall('f:Block',ns):
    if b.get('Name') in ('TITLE','EDI_MSG','LSIDE','TOOLBAR'): continue
    A={k:v for k,v in b.attrib.items() if k in('QueryDataSourceName','RecordsDisplayCount','DatabaseBlock','WhereClause','OrderByClause','InsertAllowed','UpdateAllowed','DeleteAllowed','QueryAllowed')}
    print('\nBLOCK',b.get('Name'),A)
    print('  BTRG',[t.get('Name') for t in b.findall('f:Trigger',ns)])
    for it in b.findall('f:Item',ns):
        d={k:v for k,v in it.attrib.items() if k in('ItemType','DataType','MaximumLength','ColumnName','DatabaseItem','Required','Prompt','LovName','CanvasName','Visible','InitializeValue','FormatMask','QueryOnly','UpdateAllowed','InsertAllowed','Enabled','CopyValueFromItem','Label','Hint','ItemsDisplay')}
        tr=[t.get('Name') for t in it.findall('f:Trigger',ns)]
        print('  ',it.get('Name'),d,tr if tr else '')
        for le in it.findall('f:ListItemElement',ns): print('       LIST',le.get('Name'),le.get('Value'))
print()
for tr in fm.findall('f:Trigger',ns): print("FTRG",tr.get('Name'))
for x in fm.findall('f:Alert',ns): print("ALERT",x.get('Name'),x.get('AlertMessage'))
for x in fm.findall('f:RecordGroup',ns): print("RG",x.get('Name'),(x.get('RecordGroupQuery') or '').replace('\n',' '))
for x in fm.findall('f:LOV',ns):
    print("LOV",x.get('Name'),x.get('RecordGroupName'),x.get('Title'))
    for m in x.findall('f:LOVColumnMapping',ns): print("   MAP",m.get('Name'),m.get('ReturnItem'),m.get('Title'))
for x in fm.findall('f:ModuleParameter',ns): print("PARAM",x.get('Name'),x.get('ParameterInitializeValue'))
for x in fm.findall('f:Canvas',ns):
    print("CANVAS",x.get('Name'),x.get('CanvasType'))
    for t in x.findall('f:TabPage',ns): print('   TAB',t.get('Name'),t.get('Label'))
for x in fm.findall('f:Relation',ns): print("REL",x.attrib)
