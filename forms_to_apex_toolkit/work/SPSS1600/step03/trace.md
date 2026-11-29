349 objects: DROPPED 268, MAPPED 79, TODO 2.

| # | Type | Forms object | APEX component | Page | Package member | Status | Notes |
|---|---|---|---|---|---|---|---|
| 1 | BLOCK | `EDI_MSG` | - | - | - | - | DROPPED | OLB EDI message ticker - dropped (timers, IMPR1110 decision 2026-11-19) |
| 2 | BLOCK | `LSIDE` | REGION | FUNCS (page 0 drawer) | 0 | - | MAPPED | OLB side function menu -> page 0 FUNCS, f345 list Page Functions |
| 3 | BLOCK | `TITLE` | REGION | BA_BUILDINGS_HERO | 1600 | - | MAPPED | OLB title bar -> f345 hero region (FORMS_APX.HEADER_TITLE) |
| 4 | BLOCK | `TOOLBAR` | REGION | P0_ACTIONS (page 0 toolbar, f345) | 0 | - | MAPPED | OLB toolbar -> f345 page 0 toolbar |
| 5 | BLOCK | `BA_BUILDINGS` | REGION | BA_BUILDINGS (Form, key ROWID, i:u:d) | 1600 | - | MAPPED | master, single record, no WHERE clause, ORDER BY BLDG_CD; delete via page 0 DELETE |
| 6 | RELATION | `BA_BUILDINGS.CGFK$BW_BB_FK` | REGION | BA_WAREHOUSES grid SQL WHERE + column defaults | 1600 | - | MAPPED | BW.BLDG_CD = BB.BLDG_CD AND BW.PORT_CD = BB.PORT_CD; Prevent Masterless Operations -> grid shown only when P0_PAGE_PK is set; master delete refused while warehouses exist (PRE_DELETE) |
| 7 | BLOCK | `BA_WAREHOUSES` | REGION | BA_WAREHOUSES (editable IG, i:u:d) | 1600 | SPSS1600.BA_WAREHOUSES_SAVE_ROW | MAPPED | detail (5 rows), WHERE PORT_CD / BLDG_CD of the master, ORDER BY WHSE_CD; shown once the building is stored |
| 8 | ITEM | `EDI_MSG.EDI_MSG_TXT` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 9 | ITEM | `EDI_MSG.EDI_MSG_LOVE_BUT` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 10 | ITEM | `LSIDE.FN1` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 11 | ITEM | `LSIDE.FN2` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 12 | ITEM | `LSIDE.FN3` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 13 | ITEM | `LSIDE.FN4` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 14 | ITEM | `LSIDE.FN5` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 15 | ITEM | `LSIDE.FN6` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 16 | ITEM | `LSIDE.FN7` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 17 | ITEM | `LSIDE.FN8` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 18 | ITEM | `LSIDE.FN9` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 19 | ITEM | `LSIDE.FN10` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 20 | ITEM | `LSIDE.FN11` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 21 | ITEM | `LSIDE.FN12` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 22 | ITEM | `LSIDE.FN13` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 23 | ITEM | `LSIDE.FN14` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 24 | ITEM | `LSIDE.FN15` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 25 | ITEM | `LSIDE.FN16` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 26 | ITEM | `LSIDE.FN17` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 27 | ITEM | `LSIDE.FN18` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 28 | ITEM | `LSIDE.FN19` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 29 | ITEM | `LSIDE.FN20` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 30 | ITEM | `LSIDE.FN21` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 31 | ITEM | `LSIDE.FN22` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 32 | ITEM | `LSIDE.FN23` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 33 | ITEM | `LSIDE.FN24` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 34 | ITEM | `LSIDE.FN25` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 35 | ITEM | `TITLE.CGSO$CHECK_BOX_U` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 36 | ITEM | `TITLE.CGSO$CHAR_ARB_ED` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 37 | ITEM | `TITLE.CGSO$CHAR_ARB_DO_MLINE` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 38 | ITEM | `TITLE.CGSO$CHAR_ARB_ORA_LOV` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 39 | ITEM | `TITLE.CGSO$CHAR_ARB_DO_ENB_Y` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 40 | ITEM | `TITLE.CGSO$CHAR_ARB_MLINE` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 41 | ITEM | `TITLE.CGSO$CHAR_ARB` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 42 | ITEM | `TITLE.CGSO$CHAR_ARB_DO` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 43 | ITEM | `TITLE.SCREEN_NAME` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 44 | ITEM | `TITLE.USER_NAME` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 45 | ITEM | `TITLE.SYSTEM_DATE` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 46 | ITEM | `TOOLBAR.DUMMY` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 47 | ITEM | `TOOLBAR.SAVE` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 48 | ITEM | `TOOLBAR.CLEAR_ALL` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 49 | ITEM | `TOOLBAR.EXIT` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 50 | ITEM | `TOOLBAR.EXIT1` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 51 | ITEM | `TOOLBAR.ENTER` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 52 | ITEM | `TOOLBAR.EXECUTE` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 53 | ITEM | `TOOLBAR.REMOVE` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 54 | ITEM | `TOOLBAR.LIST_VALUE` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 55 | ITEM | `TOOLBAR.HELP` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 56 | ITEM | `TOOLBAR.LAST_REC` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 57 | ITEM | `TOOLBAR.RE_ENTER_QUERY` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 58 | ITEM | `TOOLBAR.FIRST_REC` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 59 | ITEM | `TOOLBAR.PAGE_UP` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 60 | ITEM | `TOOLBAR.PAGE_DOWN` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 61 | ITEM | `TOOLBAR.FUN_BUT` | - | - | - | - | DROPPED | OLB frame item -> f345 page template / page 0 toolbar / FUNCS |
| 62 | ITEM | `BA_BUILDINGS.PORT_CD` | PAGE_ITEM | P1600_PORT_CD | 1600 | - | MAPPED | spec section 4.1 |
| 63 | ITEM | `BA_BUILDINGS.PORT_CD2` | - | - | - | - | DROPPED | LOV button of PORT_CD: the item is never enterable |
| 64 | ITEM | `BA_BUILDINGS.L_SDP_PORT_NAME` | PAGE_ITEM | P1600_L_SDP_PORT_NAME | 1600 | - | MAPPED | spec section 4.1 |
| 65 | ITEM | `BA_BUILDINGS.BLDG_CD` | PAGE_ITEM | P1600_BLDG_CD | 1600 | - | MAPPED | spec section 4.1 |
| 66 | ITEM | `BA_BUILDINGS.BLDG_NAME` | PAGE_ITEM | P1600_BLDG_NAME | 1600 | - | MAPPED | spec section 4.1 |
| 67 | ITEM | `BA_BUILDINGS.BLDG_RMRKS` | PAGE_ITEM | P1600_BLDG_RMRKS | 1600 | - | MAPPED | spec section 4.1 |
| 68 | ITEM | `BA_WAREHOUSES.WHSE_CD` | IG_COLUMN | WHSE_CD | 1600 | - | MAPPED | spec section 4.2 |
| 69 | ITEM | `BA_WAREHOUSES.WHSE_NAME` | IG_COLUMN | WHSE_NAME | 1600 | - | MAPPED | spec section 4.2 |
| 70 | ITEM | `BA_WAREHOUSES.WHSE_NBR` | IG_COLUMN | WHSE_NBR | 1600 | - | MAPPED | spec section 4.2 |
| 71 | ITEM | `BA_WAREHOUSES.IMPR_NBR` | IG_COLUMN | IMPR_NBR | 1600 | - | MAPPED | spec section 4.2 |
| 72 | ITEM | `BA_WAREHOUSES.LOV_BUT` | - | - | - | - | DROPPED | LOV button of IMPR_NBR -> Popup LOV button of the grid column IMPR_NBR |
| 73 | ITEM | `BA_WAREHOUSES.L_IMP_ARBC_IMPR_NAME2` | IG_COLUMN | L_IMP_ARBC_IMPR_NAME2 | 1600 | - | MAPPED | spec section 4.2 |
| 74 | ITEM | `BA_WAREHOUSES.WHSE_RMRKS` | IG_COLUMN | WHSE_RMRKS | 1600 | - | MAPPED | spec section 4.2 |
| 75 | ITEM | `BA_WAREHOUSES.BLDG_CD` | IG_COLUMN | BLDG_CD | 1600 | - | MAPPED | spec section 4.2 |
| 76 | ITEM | `BA_WAREHOUSES.PORT_CD` | IG_COLUMN | PORT_CD | 1600 | - | MAPPED | spec section 4.2 |
| 77 | ITEM | `P1600_BLDG_EXISTS (new)` | PAGE_ITEM | P1600_BLDG_EXISTS | 1600 | SPSS1600.BLDG_CD_WHEN_VALIDATE_ITEM | MAPPED | :GLOBAL.Exec_Query_Now + COUNT(*) of BLDG_NAME.WHEN-NEW-ITEM-INSTANCE (Y = existing building) |
| 78 | TRIGGER | `FORM.KEY-EDIT` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 79 | TRIGGER | `FORM.KEY-DUPREC` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 80 | TRIGGER | `FORM.PRE-FORM` | - | - | - | - | DROPPED | NIB.PRE_FORM, version globals, NLS date format, help globals |
| 81 | TRIGGER | `FORM.WHEN-NEW-FORM-INSTANCE` | PROCESS | PARAMETERS / HEADER TITLE | 1600 | - | MAPPED | NIB frame, EDI timers, CGBS2$ coordination; Exec_Query_Now / PORT_CD / BLDG_CD reset -> request EXECUTE_QUERY |
| 82 | TRIGGER | `FORM.WHEN-WINDOW-ACTIVATED` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 83 | TRIGGER | `FORM.KEY-ENTQRY` | PAGE | SPSS1600_SEARCH | 160001 | - | MAPPED | NIB.KEY_ENTQRY -> page 0 SEARCH |
| 84 | TRIGGER | `FORM.ON-ERROR` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 85 | TRIGGER | `FORM.ON-MESSAGE` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 86 | TRIGGER | `FORM.KEY-CLRBLK` | BUTTON | CLEAR (page 0 toolbar) | 0 | - | MAPPED | NIB.KEY_CLRBLK |
| 87 | TRIGGER | `FORM.KEY-DELREC` | PROCESS | Process form - DELETE | 1600 | - | MAPPED | NIB.KEY_DELREC; the block triggers KEY-DELREC run instead |
| 88 | TRIGGER | `FORM.KEY-F5` | PROCESS | Process form + BA_WAREHOUSES - Save Interactive Grid Data | 1600 | - | MAPPED | NIB.KEY_F5 (commit) -> page 0 CREATE / SAVE |
| 89 | TRIGGER | `FORM.KEY-F4` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 90 | TRIGGER | `FORM.KEY-NXTREC` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 91 | TRIGGER | `FORM.KEY-PRVREC` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 92 | TRIGGER | `FORM.KEY-DOWN` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 93 | TRIGGER | `FORM.KEY-UP` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 94 | TRIGGER | `FORM.KEY-SCRUP` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 95 | TRIGGER | `FORM.KEY-SCRDOWN` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 96 | TRIGGER | `FORM.KEY-PRINT` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 97 | TRIGGER | `FORM.KEY-EXIT` | BUTTON | BACK (page 0 toolbar) | 0 | - | MAPPED | NIB.KEY_EXIT |
| 98 | TRIGGER | `FORM.WHEN-MOUSE-DOWN` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 99 | TRIGGER | `FORM.KEY-EXEQRY` | PAGE | SPSS1600_SEARCH | 160001 | - | MAPPED | NIB.KEY_EXEQRY -> search grid |
| 100 | TRIGGER | `FORM.KEY-F9` | REGION | FUNCS (page 0) | 0 | - | MAPPED | functions menu (no function of this form) |
| 101 | TRIGGER | `FORM.WHEN-TIMER-EXPIRED` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 102 | TRIGGER | `FORM.KEY-HELP` | - | - | - | - | DROPPED | Designer help file (empty CG$HP_HFILE) |
| 103 | TRIGGER | `FORM.WHEN-NEW-BLOCK-INSTANCE` | - | - | - | - | DROPPED | CGBS$ block coordination (query mode A) |
| 104 | TRIGGER | `FORM.ON-CLEAR-DETAILS` | REGION | BA_WAREHOUSES (grid SQL on the master items) | 1600 | - | MAPPED | relation coordination (CGBS$ / Forms default) |
| 105 | TRIGGER | `FORM.ON-POPULATE-DETAILS` | REGION | BA_WAREHOUSES (grid SQL on the master items) | 1600 | - | MAPPED | relation coordination: the grid queries the building's warehouses |
| 106 | TRIGGER | `FORM.KEY-CQUERY` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 107 | TRIGGER | `FORM.KEY-CLRREC` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 108 | TRIGGER | `FORM.KEY-NXTKEY` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 109 | TRIGGER | `FORM.KEY-MENU` | - | - | - | - | DROPPED | screen frame: NIB / TMPLT / toolbar / timers / windows (replaced by f345 page template, page 0 toolbar, FUNCS) |
| 110 | TRIGGER | `FORM.KEY-CLRFRM` | BUTTON | CLEAR (page 0 toolbar) | 0 | - | MAPPED | clear_form |
| 111 | TRIGGER | `EDI_MSG.EDI_MSG_LOVE_BUT.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 112 | TRIGGER | `LSIDE.FN1.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 113 | TRIGGER | `LSIDE.FN1.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 114 | TRIGGER | `LSIDE.FN1.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 115 | TRIGGER | `LSIDE.FN2.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 116 | TRIGGER | `LSIDE.FN2.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 117 | TRIGGER | `LSIDE.FN2.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 118 | TRIGGER | `LSIDE.FN3.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 119 | TRIGGER | `LSIDE.FN3.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 120 | TRIGGER | `LSIDE.FN3.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 121 | TRIGGER | `LSIDE.FN4.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 122 | TRIGGER | `LSIDE.FN4.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 123 | TRIGGER | `LSIDE.FN4.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 124 | TRIGGER | `LSIDE.FN5.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 125 | TRIGGER | `LSIDE.FN5.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 126 | TRIGGER | `LSIDE.FN5.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 127 | TRIGGER | `LSIDE.FN6.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 128 | TRIGGER | `LSIDE.FN6.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 129 | TRIGGER | `LSIDE.FN6.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 130 | TRIGGER | `LSIDE.FN7.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 131 | TRIGGER | `LSIDE.FN7.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 132 | TRIGGER | `LSIDE.FN7.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 133 | TRIGGER | `LSIDE.FN8.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 134 | TRIGGER | `LSIDE.FN8.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 135 | TRIGGER | `LSIDE.FN8.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 136 | TRIGGER | `LSIDE.FN9.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 137 | TRIGGER | `LSIDE.FN9.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 138 | TRIGGER | `LSIDE.FN9.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 139 | TRIGGER | `LSIDE.FN10.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 140 | TRIGGER | `LSIDE.FN10.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 141 | TRIGGER | `LSIDE.FN10.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 142 | TRIGGER | `LSIDE.FN11.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 143 | TRIGGER | `LSIDE.FN11.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 144 | TRIGGER | `LSIDE.FN11.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 145 | TRIGGER | `LSIDE.FN12.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 146 | TRIGGER | `LSIDE.FN12.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 147 | TRIGGER | `LSIDE.FN12.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 148 | TRIGGER | `LSIDE.FN13.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 149 | TRIGGER | `LSIDE.FN13.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 150 | TRIGGER | `LSIDE.FN13.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 151 | TRIGGER | `LSIDE.FN14.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 152 | TRIGGER | `LSIDE.FN14.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 153 | TRIGGER | `LSIDE.FN14.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 154 | TRIGGER | `LSIDE.FN15.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 155 | TRIGGER | `LSIDE.FN15.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 156 | TRIGGER | `LSIDE.FN15.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 157 | TRIGGER | `LSIDE.FN16.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 158 | TRIGGER | `LSIDE.FN16.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 159 | TRIGGER | `LSIDE.FN16.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 160 | TRIGGER | `LSIDE.FN17.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 161 | TRIGGER | `LSIDE.FN17.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 162 | TRIGGER | `LSIDE.FN17.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 163 | TRIGGER | `LSIDE.FN18.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 164 | TRIGGER | `LSIDE.FN18.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 165 | TRIGGER | `LSIDE.FN18.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 166 | TRIGGER | `LSIDE.FN19.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 167 | TRIGGER | `LSIDE.FN19.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 168 | TRIGGER | `LSIDE.FN19.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 169 | TRIGGER | `LSIDE.FN20.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 170 | TRIGGER | `LSIDE.FN20.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 171 | TRIGGER | `LSIDE.FN20.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 172 | TRIGGER | `LSIDE.FN21.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 173 | TRIGGER | `LSIDE.FN21.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 174 | TRIGGER | `LSIDE.FN21.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 175 | TRIGGER | `LSIDE.FN22.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 176 | TRIGGER | `LSIDE.FN22.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 177 | TRIGGER | `LSIDE.FN22.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 178 | TRIGGER | `LSIDE.FN23.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 179 | TRIGGER | `LSIDE.FN23.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 180 | TRIGGER | `LSIDE.FN23.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 181 | TRIGGER | `LSIDE.FN24.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 182 | TRIGGER | `LSIDE.FN24.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 183 | TRIGGER | `LSIDE.FN24.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 184 | TRIGGER | `LSIDE.FN25.WHEN-MOUSE-ENTER` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 185 | TRIGGER | `LSIDE.FN25.WHEN-MOUSE-LEAVE` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 186 | TRIGGER | `LSIDE.FN25.WHEN-MOUSE-CLICK` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 187 | TRIGGER | `TITLE.CGSO$CHAR_ARB_ED.KEY-LISTVAL` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 188 | TRIGGER | `TITLE.CGSO$CHAR_ARB_DO_ENB_Y.KEY-LISTVAL` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 189 | TRIGGER | `TITLE.CGSO$CHAR_ARB_MLINE.KEY-LISTVAL` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 190 | TRIGGER | `TITLE.CGSO$CHAR_ARB.KEY-LISTVAL` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 191 | TRIGGER | `TITLE.CGSO$CHAR_ARB_DO.KEY-LISTVAL` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 192 | TRIGGER | `TITLE.SYSTEM_DATE.WHEN-VALIDATE-ITEM` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 193 | TRIGGER | `TOOLBAR.KEY-DOWN` | - | - | - | - | DROPPED | OLB frame block trigger (toolbar keys) |
| 194 | TRIGGER | `TOOLBAR.KEY-UP` | - | - | - | - | DROPPED | OLB frame block trigger (toolbar keys) |
| 195 | TRIGGER | `TOOLBAR.KEY-NEXT-ITEM` | - | - | - | - | DROPPED | OLB frame block trigger (toolbar keys) |
| 196 | TRIGGER | `TOOLBAR.SAVE.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 197 | TRIGGER | `TOOLBAR.CLEAR_ALL.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 198 | TRIGGER | `TOOLBAR.EXIT.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 199 | TRIGGER | `TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 200 | TRIGGER | `TOOLBAR.ENTER.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 201 | TRIGGER | `TOOLBAR.EXECUTE.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 202 | TRIGGER | `TOOLBAR.REMOVE.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 203 | TRIGGER | `TOOLBAR.LIST_VALUE.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 204 | TRIGGER | `TOOLBAR.HELP.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 205 | TRIGGER | `TOOLBAR.LAST_REC.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 206 | TRIGGER | `TOOLBAR.RE_ENTER_QUERY.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 207 | TRIGGER | `TOOLBAR.FIRST_REC.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 208 | TRIGGER | `TOOLBAR.PAGE_UP.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 209 | TRIGGER | `TOOLBAR.PAGE_DOWN.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 210 | TRIGGER | `TOOLBAR.FUN_BUT.WHEN-MOUSE-UP` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 211 | TRIGGER | `TOOLBAR.FUN_BUT.WHEN-MOUSE-DOWN` | - | - | - | - | DROPPED | OLB frame item trigger (mouse / toolbar) |
| 212 | TRIGGER | `BA_BUILDINGS.ON-ERROR` | MESSAGE | BB_PK, BW_BB_FK | - | - | MAPPED | constraint texts -> Text Messages (FORMS_APX.apex_error_handler); ORA-01031 texts dropped |
| 213 | TRIGGER | `BA_BUILDINGS.POST-QUERY` | PROCESS | POST-QUERY | 1600 | SPSS1600.POST_QUERY | MAPPED | Before Header after Initialize form |
| 214 | TRIGGER | `BA_BUILDINGS.PRE-QUERY` | PROCESS | EXECUTE-QUERY | 1600 | SPSS1600.PRE_QUERY | MAPPED | globals of BLDG_CD -> request EXECUTE_QUERY; L_SDP_PORT_NAME criteria -> search page text |
| 215 | TRIGGER | `BA_BUILDINGS.KEY-DELREC` | PROCESS | PRE-DELETE + Process form - DELETE | 1600 | SPSS1600.PRE_DELETE | MAPPED | CGRI$CHK_BA_BUILDINGS -> warehouses check; TMPLT.KEY_DELETE_RECORD confirm -> page 0 DELETE Confirm |
| 216 | TRIGGER | `BA_BUILDINGS.KEY-HELP` | - | - | - | - | DROPPED | Designer help file (empty CG$HP_HFILE) |
| 217 | TRIGGER | `BA_BUILDINGS.PRE-DELETE` | PROCESS | PRE-DELETE | 1600 | SPSS1600.PRE_DELETE | MAPPED | activity (18, 17, 3) |
| 218 | TRIGGER | `BA_BUILDINGS.PRE-INSERT` | PROCESS | PRE-INSERT | 1600 | SPSS1600.PRE_INSERT | MAPPED | activity (18, 17, 1) |
| 219 | TRIGGER | `BA_BUILDINGS.PRE-UPDATE` | PROCESS | PRE-UPDATE | 1600 | SPSS1600.PRE_UPDATE | MAPPED | activity (18, 17, 2) for a changed building |
| 220 | TRIGGER | `BA_BUILDINGS.WHEN-CREATE-RECORD` | PROCESS | WHEN-CREATE-RECORD | 1600 | SPSS1600.WHEN_CREATE_RECORD | MAPPED | PORT_CD, L_SDP_PORT_NAME; PORT_CD disabled -> readonly item |
| 221 | TRIGGER | `BA_BUILDINGS.PORT_CD.KEY-LISTVAL` | - | - | - | - | DROPPED | LOV of an item that is never enterable |
| 222 | TRIGGER | `BA_BUILDINGS.PORT_CD.WHEN-VALIDATE-ITEM` | - | - | - | - | DROPPED | CGFK check of a never-entered item |
| 223 | TRIGGER | `BA_BUILDINGS.PORT_CD2.WHEN-BUTTON-PRESSED` | - | - | - | - | DROPPED | LOV button of a non-enterable item |
| 224 | TRIGGER | `BA_BUILDINGS.L_SDP_PORT_NAME.KEY-LISTVAL` | - | - | - | - | DROPPED | Designer "may the LOV be shown" check of an item without LOV |
| 225 | TRIGGER | `BA_BUILDINGS.BLDG_CD.WHEN-VALIDATE-ITEM` | DA | BLDG_CD WHEN-VALIDATE-ITEM | 1600 | SPSS1600.BLDG_CD_WHEN_VALIDATE_ITEM | MAPPED | existing building -> Submit EXECUTE_QUERY |
| 226 | TRIGGER | `BA_BUILDINGS.BLDG_NAME.WHEN-NEW-ITEM-INSTANCE` | BRANCH | SPSS1600 - stay in the form | 1600 | SPSS1600.BLDG_CD_WHEN_VALIDATE_ITEM | MAPPED | COUNT(*) + CLEAR_BLOCK + EXECUTE_QUERY = page reload with P0_PAGE_PK |
| 227 | TRIGGER | `BA_WAREHOUSES.POST-QUERY` | REGION | BA_WAREHOUSES (outer join IMPORTERS) | 1600 | - | MAPPED | L_IMP_ARBC_IMPR_NAME2; message 18-220 for a missing importer dropped (FK BW_IMP_FK keeps it valid) |
| 228 | TRIGGER | `BA_WAREHOUSES.PRE-QUERY` | - | - | - | - | DROPPED | CGFK$DEFAULT_WHERE: query by owner name -> IG search field |
| 229 | TRIGGER | `BA_WAREHOUSES.PRE-INSERT` | PROCESS | BA_WAREHOUSES - Save Interactive Grid Data | 1600 | SPSS1600.BA_WAREHOUSES_PRE_INSERT | MAPPED | activity (18, 18, 1), WHSE_NBR = MAX + 1 (CGSP$DERIVE_SEQ) |
| 230 | TRIGGER | `BA_WAREHOUSES.PRE-UPDATE` | PROCESS | BA_WAREHOUSES - Save Interactive Grid Data | 1600 | SPSS1600.BA_WAREHOUSES_PRE_UPDATE | MAPPED | activity (18, 18, 2) |
| 231 | TRIGGER | `BA_WAREHOUSES.KEY-DELREC` | PROCESS | BA_WAREHOUSES - Save Interactive Grid Data | 1600 | SPSS1600.BA_WAREHOUSES_PRE_DELETE | MAPPED | CGRI$CHK_BA_WAREHOUSES (ownerships); TMPLT.KEY_DELETE_RECORD -> IG row Delete + SAVE |
| 232 | TRIGGER | `BA_WAREHOUSES.ON-ERROR` | MESSAGE | BW_PK, BW_BW_UK_UK, BW_IMP_FK, BOW_BW_FK | - | - | MAPPED | constraint texts -> Text Messages; FRM-41105 / 41106 (masterless) -> grid only with a stored building |
| 233 | TRIGGER | `BA_WAREHOUSES.KEY-HELP` | - | - | - | - | DROPPED | Designer help file (empty CG$HP_HFILE) |
| 234 | TRIGGER | `BA_WAREHOUSES.PRE-DELETE` | PROCESS | BA_WAREHOUSES - Save Interactive Grid Data | 1600 | SPSS1600.BA_WAREHOUSES_PRE_DELETE | MAPPED | activity (18, 18, 3) |
| 235 | TRIGGER | `BA_WAREHOUSES.WHSE_CD.KEY-LISTVAL` | - | - | - | - | DROPPED | Designer "may the LOV be shown" check of an item without LOV |
| 236 | TRIGGER | `BA_WAREHOUSES.WHSE_CD.WHEN-VALIDATE-ITEM` | VALIDATION | BA_WAREHOUSES WHSE_CD VALIDATION + DA | 1600 | SPSS1600.WHSE_CD_VALIDATION | MAPPED | CGUV$CHK_BW_PK (MSGGETTEXT 6) |
| 237 | TRIGGER | `BA_WAREHOUSES.WHSE_NAME.KEY-LISTVAL` | - | - | - | - | DROPPED | Designer "may the LOV be shown" check of an item without LOV |
| 238 | TRIGGER | `BA_WAREHOUSES.IMPR_NBR.KEY-LISTVAL` | LOV | LOV_IMPR | 1600 | - | MAPPED | PU LOV_IMPR (CALL_FORM LOV_IMPR) -> Popup LOV column |
| 239 | TRIGGER | `BA_WAREHOUSES.IMPR_NBR.WHEN-VALIDATE-ITEM` | VALIDATION | BA_WAREHOUSES IMPR_NBR VALIDATION + DA | 1600 | SPSS1600.IMPR_NBR_WHEN_VALIDATE_ITEM | MAPPED | importer of the port, owner name |
| 240 | TRIGGER | `BA_WAREHOUSES.IMPR_NBR.KEY-NEXT-ITEM` | - | - | - | - | DROPPED | GO_ITEM to the owner name (navigation) |
| 241 | TRIGGER | `BA_WAREHOUSES.LOV_BUT.WHEN-BUTTON-PRESSED` | LOV | LOV_IMPR (Popup LOV button) | 1600 | - | MAPPED | PU LOV_IMPR |
| 242 | TRIGGER | `BA_WAREHOUSES.WHSE_RMRKS.KEY-LISTVAL` | - | - | - | - | DROPPED | Designer "may the LOV be shown" check of an item without LOV |
| 243 | TRIGGER | `BA_WAREHOUSES.BLDG_CD.KEY-LISTVAL` | - | - | - | - | DROPPED | Designer "may the LOV be shown" check of an item without LOV |
| 244 | TRIGGER | `BA_WAREHOUSES.PORT_CD.KEY-LISTVAL` | - | - | - | - | DROPPED | Designer "may the LOV be shown" check of an item without LOV |
| 245 | TRIGGER | `BA_WAREHOUSES.PORT_CD.WHEN-VALIDATE-ITEM` | - | - | - | - | DROPPED | CGFK$WVI_CLR_DEPS_OVF: never runs (PORT_CD copied from the building) |
| 246 | PROGRAM_UNIT | `KEY_CONTROL` | - | - | - | - | DROPPED | NIB wrapper not called by business code (timers, EDI ticker, window, print, roles) |
| 247 | PROGRAM_UNIT | `KEY_CONTROL` | - | - | - | - | DROPPED | NIB wrapper not called by business code (timers, EDI ticker, window, print, roles) |
| 248 | PROGRAM_UNIT | `CHECK_TIMEOUT` | - | - | - | - | DROPPED | NIB wrapper not called by business code (timers, EDI ticker, window, print, roles) |
| 249 | PROGRAM_UNIT | `MOUSE_CLICK` | REGION | FUNCS (page 0) | 0 | - | MAPPED | function list click |
| 250 | PROGRAM_UNIT | `TOGGEL_WND` | - | - | - | - | DROPPED | NIB wrapper not called by business code (timers, EDI ticker, window, print, roles) |
| 251 | PROGRAM_UNIT | `PRINT_REPORT` | - | - | - | - | DROPPED | NIB wrapper not called by business code (timers, EDI ticker, window, print, roles) |
| 252 | PROGRAM_UNIT | `EXECUTE_FUNCTION` | REGION | FUNCS (page 0) | 0 | - | MAPPED | f345 Page Functions (no function of this form) |
| 253 | PROGRAM_UNIT | `TERMINATE_FUN` | - | - | - | - | DROPPED | NIB wrapper not called by business code (timers, EDI ticker, window, print, roles) |
| 254 | PROGRAM_UNIT | `CHECK_EDI_MSG_LOV` | - | - | - | - | DROPPED | NIB wrapper not called by business code (timers, EDI ticker, window, print, roles) |
| 255 | PROGRAM_UNIT | `CHECK_EDI_MSG_TIMER` | - | - | - | - | DROPPED | NIB wrapper not called by business code (timers, EDI ticker, window, print, roles) |
| 256 | PROGRAM_UNIT | `CHECK_EDI_ROLE_ID` | - | - | - | - | DROPPED | NIB wrapper not called by business code (timers, EDI ticker, window, print, roles) |
| 257 | PROGRAM_UNIT | `EDI_MSG_LOV` | - | - | - | - | DROPPED | NIB wrapper not called by business code (timers, EDI ticker, window, print, roles) |
| 258 | PROGRAM_UNIT | `FOR_EDI_MSG` | - | - | - | - | DROPPED | NIB wrapper not called by business code (timers, EDI ticker, window, print, roles) |
| 259 | PROGRAM_UNIT | `RETURN_MSG` | - | - | - | - | DROPPED | NIB wrapper not called by business code (timers, EDI ticker, window, print, roles) |
| 260 | PROGRAM_UNIT | `TURN_MSG` | - | - | - | - | DROPPED | NIB wrapper not called by business code (timers, EDI ticker, window, print, roles) |
| 261 | PROGRAM_UNIT | `WHEN_TIMER_EXPIRED_MSG` | - | - | - | - | DROPPED | NIB wrapper not called by business code (timers, EDI ticker, window, print, roles) |
| 262 | PROGRAM_UNIT | `CGFK$QRY_BA_BUILDINGS_BB_SDP_F` | PACKAGE | SPSS1600.POST_QUERY | - | SPSS1600.POST_QUERY | MAPPED | private port_name |
| 263 | PROGRAM_UNIT | `CGFK$CHK_BA_BUILDINGS_BB_SDP_F` | - | - | - | - | DROPPED | PORT_CD is never entered |
| 264 | PROGRAM_UNIT | `CG$SPSS1600_GLOBALS` | - | - | - | - | DROPPED | saved DEFAULT_WHERE of the blocks (QBE) -> region SQL |
| 265 | PROGRAM_UNIT | `CGFK$QRY_BA_WAREHOUSES_BW_IMP_` | REGION | BA_WAREHOUSES (outer join IMPORTERS) | 1600 | - | MAPPED | owner name |
| 266 | PROGRAM_UNIT | `CGFK$CHK_BA_WAREHOUSES_BW_IMP_` | PACKAGE | SPSS1600.IMPR_NBR_VALIDATION | - | SPSS1600.IMPR_NBR_VALIDATION | MAPPED | private importer_name |
| 267 | PROGRAM_UNIT | `CGSF$CLRLU_BA_WAREHOUSES_BW_IM` | PACKAGE | SPSS1600.IMPR_NBR_WHEN_VALIDATE_ITEM | - | SPSS1600.IMPR_NBR_WHEN_VALIDATE_ITEM | MAPPED | empty IMPR_NBR clears the name |
| 268 | PROGRAM_UNIT | `CGFK$CHK_BA_WAREHOUSES_BW_BB_F` | - | - | - | - | DROPPED | never called; BLDG_CD comes from the master |
| 269 | PROGRAM_UNIT | `CGUV$CHK_BW_PK` | PACKAGE | SPSS1600.WHSE_CD_VALIDATION | - | SPSS1600.WHSE_CD_VALIDATION | MAPPED | PORT_CD, WHSE_CD |
| 270 | PROGRAM_UNIT | `CGUV$CHK_BW_BW_UK_UK` | - | - | - | - | DROPPED | never called; Text Message BW_BW_UK_UK |
| 271 | PROGRAM_UNIT | `CGSP$DERIVE_BA_WAREHOUSES_WHSE` | PACKAGE | SPSS1600.BA_WAREHOUSES_PRE_INSERT | - | SPSS1600.BA_WAREHOUSES_PRE_INSERT | MAPPED | WHSE_NBR = MAX + 1 in the building |
| 272 | PROGRAM_UNIT | `CGRI$CHK_BA_BUILDINGS` | PACKAGE | SPSS1600.PRE_DELETE | - | SPSS1600.PRE_DELETE | MAPPED | private warehouses_exist, MSGGETTEXT 5 (CIC_AMSG) |
| 273 | PROGRAM_UNIT | `CGRI$CHK_BA_WAREHOUSES` | PACKAGE | SPSS1600.BA_WAREHOUSES_PRE_DELETE | - | SPSS1600.BA_WAREHOUSES_PRE_DELETE | MAPPED | private ownerships_exist, MSGGETTEXT 5 (CIC_AMSG) |
| 274 | PROGRAM_UNIT | `CGTE$CHECK_CONSTRAINT_VIO` | MESSAGE | BB_PK, BW_PK, BW_BW_UK_UK | - | - | MAPPED | ORA-00001 texts; SDP_PK / IMP_PK / IMP_BUSID_UK are other tables |
| 275 | PROGRAM_UNIT | `CG$WHEN_NEW_FORM_INSTANCE` | - | - | - | - | DROPPED | CGBS$ block synchronisation start-up |
| 276 | PROGRAM_UNIT | `CGBS$TOGGLE` | - | - | - | - | DROPPED | CGBS$ query mode (always A) |
| 277 | PROGRAM_UNIT | `CGBS$SET_QUERY_MODE` | - | - | - | - | DROPPED | body NULL; |
| 278 | PROGRAM_UNIT | `CGBS$MESSAGE_QUERY_MODE` | - | - | - | - | DROPPED | status-line message |
| 279 | PROGRAM_UNIT | `LOV_IMPR` | LOV | LOV_IMPR | 1600 | - | MAPPED | CALL_FORM LOV_IMPR -> Popup LOV (LOV_APX.IMPORTERS) |
| 280 | PROGRAM_UNIT | `EXEC_FUNS` | - | - | - | - | DROPPED | body NULL; |
| 281 | PROGRAM_UNIT | `ADJ_FUNS` | - | - | - | - | DROPPED | body NULL; |
| 282 | LOV | `CGFK$BA_BUILDINGS_PORT_CD` | - | - | - | - | DROPPED | LOV of PORT_CD, never shown (item not enterable) |
| 283 | RECORD_GROUP | `CGFK$BA_BUILDINGS_PORT_CD` | - | - | - | - | DROPPED | record group of the PORT_CD LOV |
| 284 | LOV_FORM | `LOV_IMPR` | LOV | LOV_IMPR (LOV_APX.IMPORTERS) | 1600 | - | MAPPED | IMPR_NBR; importers of the user's port |
| 285 | ALERT | `CG$ASK_COMMIT` | - | - | - | - | DROPPED | OLB alert not used by the business code |
| 286 | ALERT | `CFG_ASK_COMMIT` | - | - | - | - | DROPPED | OLB alert not used by the business code |
| 287 | ALERT | `CFG_SYSTEM_ERROR` | - | - | - | - | DROPPED | OLB alert not used by the business code |
| 288 | ALERT | `CFG_ERROR` | APP_ITEM | page messages (validation texts / FORMS_APX.FORM_TRIGGER_FAILURE) | - | - | MAPPED | STR.DispArbMsg / DispAlert ERROR / INFORMATION |
| 289 | ALERT | `CFG_INFORMATION` | APP_ITEM | page messages (validation texts / FORMS_APX.FORM_TRIGGER_FAILURE) | - | - | MAPPED | STR.DispArbMsg / DispAlert ERROR / INFORMATION |
| 290 | ALERT | `CFG_WARNING_A` | - | - | - | - | DROPPED | OLB alert not used by the business code |
| 291 | ALERT | `USR_WARNING_B` | DA | page 0 DELETE Confirm (f345) | 0 | - | MAPPED | TMPLT.KEY_DELETE_RECORD STR.DispAlert WARNING / CONFIRM |
| 292 | ALERT | `USR_WARNING_C` | - | - | - | - | DROPPED | OLB alert not used by the business code |
| 293 | ALERT | `USR_CONFIRM` | DA | page 0 DELETE Confirm (f345) | 0 | - | MAPPED | TMPLT.KEY_DELETE_RECORD STR.DispAlert WARNING / CONFIRM |
| 294 | ALERT | `USR_CONFIRM_B` | - | - | - | - | DROPPED | OLB alert not used by the business code |
| 295 | PARAMETER | `P_SHPG_AGNT_NBR` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 296 | PARAMETER | `P_CTRL_LAST_EXEC_CD` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 297 | PARAMETER | `P_BANK_CD` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 298 | PARAMETER | `P_BANK_BRNCH_CD` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 299 | PARAMETER | `P_BRKR_PORT_CD` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 300 | PARAMETER | `P_LIC_TYPE` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 301 | PARAMETER | `P_BRKR_NBR` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 302 | PARAMETER | `P_CLASS_CD` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 303 | PARAMETER | `P_JOB_ID` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 304 | PARAMETER | `P_CURRENT_ITEM` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 305 | PARAMETER | `P_GROUP_CD` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 306 | PARAMETER | `P_USER_TYPE` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 307 | PARAMETER | `P_PORT_TYPE` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 308 | PARAMETER | `P_CURR_PORT_CD` | APP_ITEM | P_CURR_PORT_CD | - | - | MAPPED | f345 application item |
| 309 | PARAMETER | `P_MODULE_ID` | PAGE_ITEM | P1600_MODULE_ID | 1600 | - | MAPPED | FORMS_APX.GET_MODULE_ID |
| 310 | PARAMETER | `P_MODULE_NAME` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 311 | PARAMETER | `P_APPLICATION_NAME` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 312 | PARAMETER | `P_USER_ID` | APP_ITEM | SSO_APP_USER | - | - | MAPPED | f345 application item |
| 313 | PARAMETER | `P_WS_ID` | APP_ITEM | P_GLOBAL_V_WS_ID | - | - | MAPPED | f345 application item |
| 314 | PARAMETER | `P_USER_NAME` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 315 | PARAMETER | `CG$STARTUP_MODE` | - | - | - | - | DROPPED | used only by the OLB frame (EXECUTE_FUNCTION parameter list, print, EDI, timers) |
| 316 | CANVAS | `EDI_MSG` | - | - | - | - | DROPPED | OLB frame canvas |
| 317 | CANVAS | `LSIDE` | - | - | - | - | DROPPED | OLB frame canvas |
| 318 | CANVAS | `TITLE` | - | - | - | - | DROPPED | OLB frame canvas |
| 319 | CANVAS | `TOOLBAR` | - | - | - | - | DROPPED | OLB frame canvas |
| 320 | CANVAS | `CG$PAGE_1` | PAGE | SPSS1600 | 1600 | - | MAPPED | regions BA_BUILDINGS, BA_WAREHOUSES |
| 321 | WINDOW | `CGSO$WINDOW_1` | PAGE | SPSS1600 | 1600 | - | MAPPED | one page |
| 322 | LIBRARY | `OFGTEL` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 323 | LIBRARY | `OFGMES` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 324 | LIBRARY | `OFGHPL` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 325 | LIBRARY | `CIC_AMSG` | MESSAGE | texts in SPSS1600 constants / Text Messages | - | - | MAPPED | Des$Form_errors.MSGGETTEXT -> CIC_AMSG mess_list (scripts/cic_amsg.py) |
| 326 | LIBRARY | `SEC_LIB` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 327 | LIBRARY | `CAPTION` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 328 | LIBRARY | `OFGBSL` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 329 | LIBRARY | `CIC_LIB` | PACKAGE | FORMS_APX / ACTIVITY_DB | - | - | MAPPED | STR -> FORMS_APX, ACTIVITY -> ACTIVITY_DB, TMPLT.KEY_DELETE_RECORD -> page 0 DELETE, TMPLT -> FUNCS |
| 330 | LIBRARY | `D2KWUTIL` | - | - | - | - | DROPPED | frame / client library (windows, timers, help, DLLs) |
| 331 | GLOBAL | `PORT_CD` | PROCESS | EXECUTE-QUERY (request EXECUTE_QUERY, P0_PAGE_PK) | 1600 | SPSS1600.PRE_QUERY | MAPPED | query key |
| 332 | GLOBAL | `BLDG_CD` | PROCESS | EXECUTE-QUERY (request EXECUTE_QUERY, P0_PAGE_PK) | 1600 | SPSS1600.PRE_QUERY | MAPPED | query key |
| 333 | GLOBAL | `EXEC_QUERY_NOW` | PROCESS | EXECUTE-QUERY (request EXECUTE_QUERY, P0_PAGE_PK) | 1600 | SPSS1600.PRE_QUERY | MAPPED | query key |
| 334 | GLOBAL | `IMPR_NBR` | - | - | - | - | DROPPED | return values of the LOV form LOV_IMPR -> Popup LOV |
| 335 | GLOBAL | `IMPR_NAME` | - | - | - | - | DROPPED | return values of the LOV form LOV_IMPR -> Popup LOV |
| 336 | GLOBAL | `SHIP_CD` | - | - | - | - | DROPPED | written by BLDG_NAME.WHEN-NEW-ITEM-INSTANCE, never read (copy of SPSS1100) |
| 337 | GLOBAL | `CG$HP_HFILE` | - | - | - | - | DROPPED | help / frame / timers / role rights (KEY_CONTROL) |
| 338 | GLOBAL | `CG$HP_HPATH` | - | - | - | - | DROPPED | help / frame / timers / role rights (KEY_CONTROL) |
| 339 | GLOBAL | `CG$QUERY_MODE` | - | - | - | - | DROPPED | help / frame / timers / role rights (KEY_CONTROL) |
| 340 | GLOBAL | `EXIT` | - | - | - | - | DROPPED | help / frame / timers / role rights (KEY_CONTROL) |
| 341 | GLOBAL | `G_TIME_OUT` | - | - | - | - | DROPPED | help / frame / timers / role rights (KEY_CONTROL) |
| 342 | GLOBAL | `ITEM_NAME` | - | - | - | - | DROPPED | help / frame / timers / role rights (KEY_CONTROL) |
| 343 | GLOBAL | `SYSTEM_OBJ` | - | - | - | - | DROPPED | help / frame / timers / role rights (KEY_CONTROL) |
| 344 | GLOBAL | `TIMER` | - | - | - | - | DROPPED | help / frame / timers / role rights (KEY_CONTROL) |
| 345 | GLOBAL | `V_INSERT` | - | - | - | - | DROPPED | help / frame / timers / role rights (KEY_CONTROL) |
| 346 | GLOBAL | `V_UPDATE` | - | - | - | - | DROPPED | help / frame / timers / role rights (KEY_CONTROL) |
| 347 | GLOBAL | `V_DELETE` | - | - | - | - | DROPPED | help / frame / timers / role rights (KEY_CONTROL) |
| 348 | EXTERNAL | `block BA_BUILDINGS without WHERE clause` | PAGE | SPSS1600_SEARCH (every port) | 160001 | - | TODO | data scope to confirm (inventory 15 #1) |
| 349 | EXTERNAL | `LOV_IMPR port` | LOV | LOV_IMPR (P_CURR_PORT_CD) | 1600 | - | TODO | LOV form lists importers of every port; FK BW_IMP_FK needs the building's port (inventory 15 #2) |
