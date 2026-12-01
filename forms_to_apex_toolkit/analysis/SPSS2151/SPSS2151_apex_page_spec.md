# SPSS2151 – APEX Page Specification (step 03)

- **Form:** SPSS2151 (حركة الحاويات – ملف حركة الحاويات الرئيسي) → application **203530**, page **2151** (`SPSS2151`), page group `SPSS`
- **Package:** `SPSS2151` 001 · **Generator:** `scripts/gen_apex_spss2151.py` · **Export:** `apex/SPSS2151/f345_spss2151.sql`
- **Author / date:** Claude Code, 2026-11-30 · **Status:** NOT IMPORTED

## 1. Pages

| Page | Name / alias | Mode | Source |
|---|---|---|---|
| 2151 | SPSS2151 | normal (template Zatca-Minimal_No_Navigation, class `zf`) | SPSS2151.fmb (window CGSO$WINDOW_1, canvas CG$PAGE_1) |

No search page `215101`: the block has no LOV form and the grid itself is searched (page 0 بحث finds no `215101` and
shows nothing, as SPSS2140).

## 2. Page 2151 layout

| Seq | Region (Static ID) | Type / template | Source |
|---|---|---|---|
| 5 | الهيدر (`CNTNRS_MOVMENTS_HERO`) | Static, Hero | OLB TITLE → hero title `FORMS_APX.HEADER_TITLE` (default «حركة الحاويات») |
| 10 | حركة الحاويات (`CNTNRS_MOVMENTS`) | read-only Interactive Grid, template Standard, `cg-card cg-grid`, `t-Region--noPadding`; **Requires Filter**, toolbar search + column filters, 10 rows per page | block CNTNRS_MOVMENTS |

## 3. Grid columns and items

Grid CNTNRS_MOVMENTS – query `cntnrs_movments m LEFT JOIN sd_ports p` (POST-QUERY), no WHERE (as Forms), report sorting
CNTNR_MOV_ISN DESC, MOVING_TIME DESC (Forms ORDER BY, `scripts/ig_sort.py`):

| Column | Type | Heading | Source |
|---|---|---|---|
| ROW_ID | Hidden, primary key | – | ROWID |
| PORT_CD | Display Only (NUMBER) | رقم الجمرك | CNTNRS_MOVMENTS.PORT_CD |
| DSP_PORT_NAME | Display Only | اسم الجمرك | POST-QUERY: SD_PORTS.PORT_NAME |
| CNTNR_MOV_ISN | Display Only (NUMBER) | مسلسل | CNTNRS_MOVMENTS.CNTNR_MOV_ISN |
| CNTNR_MRK | Display Only | رقم الحاوية | CNTNRS_MOVMENTS.CNTNR_MRK |
| CNTNR_TYPE_CD | Display Only (NUMBER, code) | نوع الحاوية | CNTNRS_MOVMENTS.CNTNR_TYPE_CD (LOV CGFK$ = codes) |
| MOVING_TIME | Display Only (DATE, mask DD-MM-YYYY HH24:MI) | التاريخ | CNTNRS_MOVMENTS.MOVING_TIME |
| CNTNR_LOC | Select List `LOV_CNTNR_LOC` (meaning) | موقع الحاوية | List Item, CG_REF_CODES CNTNR_LOC |
| RESOURCE_REC | Select List `LOV_CNTNR_RESOURCES` (meaning) | مصدر السجل | List Item, CG_REF_CODES CNTNR_RESOURCES |

Hidden page items: `P2151_MODULE_ID` (protected), `P2151_HERO_TITLE`.

## 4. Page 0 toolbar

`CREATE` / `SAVE` / `DELETE` are refused (`PRE_INSERT` / `PRE_UPDATE` / `PRE_DELETE` messages: Insert / Update / Delete
Allowed = false); `SEARCH` → no search page; `CLEAR` = KEY-CLRFRM; `FUNCS` → no function.

## 6. Shared components (new)

LOVs `LOV_CNTNR_LOC` (`LOV_APX.REFERENCE_CODES(P_DOMAIN => 'CNTNR_LOC')`) and `LOV_CNTNR_RESOURCES`
(`LOV_APX.REFERENCE_CODES(P_DOMAIN => 'CNTNR_RESOURCES')`) – no LOV_APX change. No application item, no Text Message.

## 7. Validations

None (no item is entered).

## 8. Processes (page 2151)

| Point / seq | Name | Code | Condition |
|---|---|---|---|
| Before Header 40 | PARAMETERS | `FORMS_APX.GET_MODULE_ID` | – |
| Before Header 100 | HEADER TITLE | `FORMS_APX.HEADER_TITLE` | – |
| After Submit 10 | PRE-INSERT | `SPSS2151.PRE_INSERT` (refused) | request CREATE |
| After Submit 20 | PRE-UPDATE | `SPSS2151.PRE_UPDATE` (refused) | request SAVE |
| After Submit 30 | PRE-DELETE | `SPSS2151.PRE_DELETE` (refused) | request DELETE |

## 10. Dynamic actions

None. JavaScript (CLAUDE.md 4c.2): none.

## 12. Branch

After processing → page 2151 with `#SUCCESS_MSG#`.

## 13. Deviations from Forms (SUGGESTION – business confirmation)

| # | Forms | APEX |
|---|---|---|
| D1 | the form opens without a query; EXECUTE_QUERY without criteria fetches every movement | the grid Requires Filter: rows appear after a toolbar search or a column filter (no "all rows" query of the whole table) – open question 1 |
| D2 | query by example in the block items (ENTER-QUERY, PORT_CD general LOV form, calendar on MOVING_TIME) | grid toolbar search and column filters (equals / contains / date ranges) |
| – | kept as Forms | no WHERE clause (all ports), ORDER BY CNTNR_MOV_ISN DESC, MOVING_TIME DESC, container type shown as code |

## 14. Traceability (Forms object → APEX)

| # | Forms object | Type | APEX component | Page | Package member | Status | Notes |
|---|---|---|---|---|---|---|---|
| 1 | `LSIDE` | BLOCK | FUNCS (page 0 drawer) | 0 | – | MAPPED | OLB side menu -> page 0 FUNCS (no function: EXEC_FUNS is NULL) |
| 202 | `EDI_MSG` | BLOCK | – | – | – | DROPPED | OLB EDI message ticker - dropped (timers, IMPR1110 decision) |
| 206 | `TITLE` | BLOCK | CNTNRS_MOVMENTS_HERO | 2151 | – | MAPPED | OLB title bar -> f345 hero (FORMS_APX.HEADER_TITLE) |
| 225 | `TOOLBAR` | BLOCK | P0_ACTIONS (page 0 toolbar, f345) | 0 | – | MAPPED | OLB toolbar -> f345 page 0 toolbar |
| 261 | `CNTNRS_MOVMENTS` | BLOCK | CNTNRS_MOVMENTS (read-only IG, Requires Filter) | 2151 | – | MAPPED | 10 rows, query only (Insert / Update / Delete Allowed = false); ORDER BY = report sorting |
| 262 | `CNTNRS_MOVMENTS.PORT_CD` | ITEM | CNTNRS_MOVMENTS column PORT_CD | 2151 | – | MAPPED |  |
| 263 | `CNTNRS_MOVMENTS.BTN_PORTS_LOV` | ITEM | – | – | – | DROPPED | LOV button -> grid column filter |
| 264 | `CNTNRS_MOVMENTS.DSP_PORT_NAME` | ITEM | CNTNRS_MOVMENTS column DSP_PORT_NAME | 2151 | – | MAPPED |  |
| 265 | `CNTNRS_MOVMENTS.CNTNR_MOV_ISN` | ITEM | CNTNRS_MOVMENTS column CNTNR_MOV_ISN | 2151 | – | MAPPED |  |
| 266 | `CNTNRS_MOVMENTS.CNTNR_MRK` | ITEM | CNTNRS_MOVMENTS column CNTNR_MRK | 2151 | – | MAPPED |  |
| 267 | `CNTNRS_MOVMENTS.CNTNR_TYPE_CD` | ITEM | CNTNRS_MOVMENTS column CNTNR_TYPE_CD | 2151 | – | MAPPED |  |
| 268 | `CNTNRS_MOVMENTS.MOVING_TIME` | ITEM | CNTNRS_MOVMENTS column MOVING_TIME | 2151 | – | MAPPED |  |
| 269 | `CNTNRS_MOVMENTS.CNTNR_LOC` | ITEM | CNTNRS_MOVMENTS column CNTNR_LOC (Select List LOV_CNTNR_LOC) | 2151 | – | MAPPED |  |
| 270 | `CNTNRS_MOVMENTS.RESOURCE_REC` | ITEM | CNTNRS_MOVMENTS column RESOURCE_REC (Select List LOV_CNTNR_RESOURCES) | 2151 | – | MAPPED |  |
| 271 | `CNTNRS_MOVMENTS.ON-ERROR` | TRIGGER | – | – | FORMS_APX.apex_error_handler | DROPPED | query only block |
| 273 | `CNTNRS_MOVMENTS.POST-QUERY` | TRIGGER | CNTNRS_MOVMENTS column DSP_PORT_NAME (LEFT JOIN SD_PORTS) | 2151 | – | MAPPED | port name of SD_PORTS |
| 274 | `CNTNRS_MOVMENTS.PORT_CD.KEY-LISTVAL` | TRIGGER | CNTNRS_MOVMENTS (read-only IG: toolbar search / column filters) | 2151 | – | MAPPED | CALL_PORTS_LOV in query mode -> column filter PORT_CD |
| 275 | `CNTNRS_MOVMENTS.PORT_CD.KEY-NEXT-ITEM` | TRIGGER | CNTNRS_MOVMENTS (read-only IG: toolbar search / column filters) | 2151 | – | MAPPED | LOV on an empty port -> column filter PORT_CD |
| 276 | `CNTNRS_MOVMENTS.BTN_PORTS_LOV.WHEN-BUTTON-PRESSED` | TRIGGER | CNTNRS_MOVMENTS (read-only IG: toolbar search / column filters) | 2151 | – | MAPPED | port LOV button -> column filter PORT_CD |
| 281 | `CNTNRS_MOVMENTS.MOVING_TIME.WHEN-VALIDATE-ITEM` | TRIGGER | – | – | – | DROPPED | commented out in Forms (body NULL) |
| 282 | `CNTNRS_MOVMENTS.MOVING_TIME.KEY-LISTVAL` | TRIGGER | CNTNRS_MOVMENTS (read-only IG: toolbar search / column filters) | 2151 | – | MAPPED | INTRFACE.DISP_CALENDAR G -> date filter of MOVING_TIME |
| 283 | `CNTNRS_MOVMENTS.MOVING_TIME.KEY-F4` | TRIGGER | CNTNRS_MOVMENTS (read-only IG: toolbar search / column filters) | 2151 | – | MAPPED | calendar -> date filter of MOVING_TIME |
| 289 | `FORM.WHEN-NEW-FORM-INSTANCE` | TRIGGER | PARAMETERS / HEADER TITLE | 2151 | – | MAPPED | NIB / CG$WHEN_NEW_FORM_INSTANCE: lists (LOV_CNTNR_LOC / LOV_CNTNR_RESOURCES); no query on entry |
| 291 | `FORM.KEY-ENTQRY` | TRIGGER | CNTNRS_MOVMENTS (read-only IG: toolbar search / column filters) | 2151 | – | MAPPED | ENTER_QUERY -> grid search / filters |
| 292 | `FORM.ON-ERROR` | TRIGGER | – | – | – | DROPPED | constraint texts -> FORMS_APX.apex_error_handler |
| 294 | `FORM.KEY-CLRBLK` | TRIGGER | CLEAR (page 0) | 0 | – | MAPPED | clear_block -> f345 CLEAR / grid RESET |
| 295 | `FORM.KEY-DELREC` | TRIGGER | PRE-DELETE | 2151 | SPSS2151.PRE_DELETE | MAPPED | Delete Allowed = false |
| 296 | `FORM.KEY-F5` | TRIGGER | PRE-INSERT / PRE-UPDATE | 2151 | SPSS2151.PRE_INSERT, SPSS2151.PRE_UPDATE | MAPPED | COMMIT of a query-only block -> page 0 CREATE / SAVE refused |
| 307 | `FORM.KEY-EXEQRY` | TRIGGER | CNTNRS_MOVMENTS (read-only IG: toolbar search / column filters) | 2151 | – | MAPPED | EXECUTE_QUERY -> grid search / filters (Requires Filter, D1) |
| 308 | `FORM.KEY-F9` | TRIGGER | FUNCS (page 0 drawer) | 0 | – | MAPPED | side menu (ADJ_FUNS is NULL) |
| 311 | `FORM.KEY-CLRFRM` | TRIGGER | CLEAR (page 0) | 0 | – | MAPPED | clear_form -> f345 CLEAR |
| 312 | `KEY_CONTROL` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 313 | `KEY_CONTROL` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 314 | `CHECK_TIMEOUT` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 315 | `MOUSE_CLICK` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 316 | `TOGGEL_WND` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 317 | `PRINT_REPORT` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 318 | `EXECUTE_FUNCTION` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 319 | `TERMINATE_FUN` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 320 | `CHECK_EDI_MSG_LOV` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 321 | `CHECK_EDI_MSG_TIMER` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 322 | `CHECK_EDI_ROLE_ID` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 323 | `EDI_MSG_LOV` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 324 | `FOR_EDI_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 325 | `RETURN_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 326 | `TURN_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 327 | `WHEN_TIMER_EXPIRED_MSG` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 328 | `CG$WHEN_NEW_FORM_INSTANCE` | PROGRAM_UNIT | LOV_CNTNR_LOC / LOV_CNTNR_RESOURCES | – | LOV_APX.REFERENCE_CODES | MAPPED | CGDV$POPULATE_DYNAMIC_LISTS |
| 329 | `CGDV$POPULATE_DYNAMIC_LISTS` | PROGRAM_UNIT | LOV_CNTNR_LOC / LOV_CNTNR_RESOURCES | – | LOV_APX.REFERENCE_CODES | MAPPED | CG_REF_CODES CNTNR_LOC / CNTNR_RESOURCES |
| 330 | `CGTE$CHECK_CONSTRAINT_VIO` | PROGRAM_UNIT | – | – | – | DROPPED | frame / Designer runtime unit (f345, FORMS_APX, page 0) |
| 331 | `EXEC_FUNS` | PROGRAM_UNIT | – | – | – | DROPPED | body NULL - no function |
| 332 | `CALL_PORTS_LOV` | PROGRAM_UNIT | CNTNRS_MOVMENTS (read-only IG: toolbar search / column filters) | 2151 | – | MAPPED | general LOV form of the ports -> column filter PORT_CD |
| 333 | `CALL_GENERAL_LOV` | PROGRAM_UNIT | – | – | – | DROPPED | general LOV form (CALL_FORM) -> grid filters |
| 334 | `ADJ_FUNS` | PROGRAM_UNIT | – | – | – | DROPPED | body NULL |
| 335 | `CGFK$CNTNRS_MOVMENTS_CNTNR_TYP` | LOV | – | – | – | DROPPED | Designer LOV CGFK$ (type codes) -> column filter CNTNR_TYPE_CD |
| 336 | `CFG_ASK_COMMIT` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 337 | `CFG_SYSTEM_ERROR` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 338 | `CFG_ERROR` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 339 | `CFG_INFORMATION` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 340 | `CFG_WARNING_A` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 341 | `USR_WARNING_B` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 342 | `USR_WARNING_C` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 343 | `USR_CONFIRM` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 344 | `USR_CONFIRM_B` | ALERT | – | – | – | DROPPED | OLB alert -> FORMS_APX messages |
| 345 | `P_SHPG_AGNT_NBR` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 346 | `P_CTRL_LAST_EXEC_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 347 | `P_BANK_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 348 | `P_BANK_BRNCH_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 349 | `P_BRKR_PORT_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 350 | `P_LIC_TYPE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 351 | `P_BRKR_NBR` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 352 | `P_CLASS_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 353 | `P_JOB_ID` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 354 | `P_CURRENT_ITEM` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 355 | `P_GROUP_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 356 | `P_USER_TYPE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 357 | `P_PORT_TYPE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 358 | `P_CURR_PORT_CD` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 359 | `P_MODULE_ID` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 360 | `P_MODULE_NAME` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 361 | `P_APPLICATION_NAME` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 362 | `P_USER_ID` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 363 | `P_WS_ID` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 364 | `P_USER_NAME` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |
| 365 | `CG$STARTUP_MODE` | PARAMETER | – | – | – | DROPPED | frame parameter (f345 session state) |

Totals: 365 objects - DROPPED 336, MAPPED 29 (frame items / triggers / guards are listed only in registry/SPSS2151_registry.sql).
