# SPSS1800 – Inventory & Migration Risk Assessment

- **Form:** SPSS1800 (module `SPSS1800`, title "SPSS1800", module description "MAINTAIN SEA PORTS SHIPPING JOURNALS AND REPORTS TYPES.", APEX title "صيانة أنواع المحاضر والتقارير" – **assumption**, from the module description and the delete-message names, open question §15 #4): maintenance of the types of journals / reports (محاضر / تقارير) that are recorded on sea bills of lading – reference table `SEA_RPT_TYPES` (code, description, record status). The clerk adds a type, changes its description / status and deletes a type that no bill of lading journal (`SEA_BL_ACTN_RPTS`) uses.
- **Source:** `forms/SPSS/SPSS1800_fmb.xml` (frmf2xml output)
- **Target:** Oracle APEX 21.2 on Oracle Database 12.1.0.2, application **203530** (SPSS, built from f345 – `analysis/SPSS/SPSS_application_plan.md`), CLAUDE.md §4b, §4c
- **Produced:** 2026-11-29 (step 01): mechanical sections by `work/gen_inv.py`; manual analysis in sections 1, 13–15 (sources in `work/SPSS1800/inv_man/`). Frame and generated code compared with SPSS1400 (identical OLB frame and Designer code; differences: the block and its three items, the WHEN-VALIDATE-ITEM key check `CGUV$CHK_SRT_PK` on `RPT_TYPE_CD`, Arabic table names in the delete message, a required status list).
- **Sources used besides the form XML:** the SPSS1100 – SPSS1400 analyses (shared frame findings, LOV `LOV_REC_STATUS`); a scan of `forms/SPSS/*_fmb.xml` for `SEA_RPT_TYPES` (read by SPSS2400, SPSS6100 and SPSS6200: `SELECT RPT_TYPE_DESC ... WHERE RPT_TYPE_CD = :SEA_BL_ACTN_RPTS.RPT_TYPE_CD [AND RPT_STATUS = 1]`, LOV form `LOV_SEA_RPT_TYPES` – none calls SPSS1800).
- **Scope rule:** anything not available is marked **MISSING SOURCE** and is not guessed: the CG library `Des$Form_errors` / `CGTE$*`; the DDL of `SEA_RPT_TYPES`, `SEA_BL_ACTN_RPTS` (column types taken from the Forms items).

## 1. Summary

**Complexity: MEDIUM by the rubric** (driven by the OLB frame boilerplate) · **business logic: SIMPLE** · **Effort ESTIMATE: 0.5 developer-day**

### 1.1 Counts

| Object | Count | Notes |
|---|---|---|
| Blocks | 4 | 1 base-table: `SEA_RPT_TYPES` (15 records displayed, no WHERE clause, ORDER BY `RPT_TYPE_CD`); 3 OLB frame blocks (TITLE, LSIDE, TOOLBAR) |
| Items | 55 | SEA_RPT_TYPES 3, frame blocks LSIDE / TOOLBAR / TITLE |
| Triggers | 131 | Form 26 · Block 6 · Item 99; business: SEA_RPT_TYPES.KEY-DELREC, ON-ERROR and RPT_TYPE_CD.WHEN-VALIDATE-ITEM (key check); RPT_TYPE_DESC.KEY-LISTVAL is the Designer "may the LOV be shown" check |
| Trigger PL/SQL lines | 934 total / 793 active | business code ≈ 75 active lines (KEY-DELREC, ON-ERROR, RPT_TYPE_CD.WHEN-VALIDATE-ITEM) |
| Program units | 15 | 543 total / 473 active lines; business: `CGRI$CHK_SEA_RPT_TYPES` (delete check), `CGUV$CHK_SRT_PK` (key check), `CGTE$CHECK_CONSTRAINT_VIO` (constraint texts), `CGDV$POPULATE_DYNAMIC_LISTS` (one list), `KEY_CONTROL` (role rights) |
| Relations (master–detail) | 0 | – |
| LOVs / Record groups | 0 / 0 + 1 runtime group `CGDV$DLRG` (list RPT_STATUS on CG_REF_CODES domain `REC_STATUS`) | – |
| Called forms | 1 dynamic (EXECUTE_FUNCTION frame) | no caller of SPSS1800 among the SPSS forms (menu only); SPSS2400 / SPSS6100 / SPSS6200 read the table |
| Canvases / Windows | 4 / 1 | `CG$PAGE_1` holds the SEA_RPT_TYPES block |
| Alerts | 7 | OLB alerts; ON-ERROR / ON-MESSAGE / STR.DispAlert choose them at runtime |
| Module parameters | 21 | OLB set; `P_MODULE_ID` default 1143 (the OLB default, as SPSS1300 / SPSS1400), read by `KEY_CONTROL` |
| Attached libraries | 10 | OFGTEL, OFGMES, OFGHPL, D2KWUTIL, CIC_AMSG, CIC_LIB, SEC_LIB, CAPTION, OFGBSL, GETCOMP |

### 1.2 Complexity rubric

| Metric | Value | Category |
|---|---|---|
| Data blocks | 1 base-table (4 with the frame) | Simple |
| Triggers (total) | 131 | Medium |
| Lines of PL/SQL | 1,477 total / 1,266 active | Medium |
| Master–detail relations | 0 | Simple |
| Called forms / libraries | frame only + 10 libraries | Medium |
| Special features | role rights per module (`KEY_CONTROL`), timers / side menu (frame) | Simple |

**Justification.** The size is the OLB frame. The screen is one multi-record block on the reference table
`SEA_RPT_TYPES` with Designer-generated logic only: (1) insert a type with its code (primary key `SRT_PK`,
4 characters -999..999, checked at once by WHEN-VALIDATE-ITEM `CGUV$CHK_SRT_PK`, not updatable afterwards), description
(`RPT_TYPE_DESC`, required, 60 characters) and `RPT_STATUS` (`REC_STATUS`, required, default 1); (2) update the two
other columns; (3) delete, refused while a bill of lading journal / report (`SEA_BL_ACTN_RPTS`, FK `SBAR_SRT_FK`) uses
the type; (4) constraint errors shown with the CIC_AMSG texts. There is no PRE-/POST- trigger, no activity log and no sequence.

Note: as in SPSS1300, the module comment of the XML also contains the comment of another generated module (`AC1100`) –
a copy left by Designer, not used by the form.

## 2. Module header

| Property | Value |
|---|---|
| Form name | SPSS1800 |
| Title | SPSS1800 |
| First navigation block | SEA_RPT_TYPES |
| Console window | CGSO$WINDOW_1 |
| Menu module (MenuModule) | CIC_MENU |
| Initial menu | (empty) |
| Validation unit | Item |
| Interaction mode | not in XML → Forms default (Blocking) |
| Language direction | Right To Left |
| Runtime compatibility | 5.0 |
| Coordinate system | Real / unit Inch / char cell 100x200 |

Module comment (decoded, verbatim):

```text
*******************************************************************

FORMS MODULE NAME
  SPSS1800

MODIFIED
  ORADES20        08/01/03  13:44 created by Form Generator for
                                  Form Builder Version 6.0.3.11.0

Repository APPLICATION SYSTEM
  SEA&DRY_SHPMT Version 1

PURPOSE
  To support Functions: SPSS1800

MODULE DESCRIPTION
MAINTAIN SEA PORTS SHIPPING JOURNALS AND REPORTS TYPES.


MODULE NOTES
Developed by Application Design Transformer from Function SPSS1800
Candidate Module because it is an elementary Function
.
Identified as a screen because not overnight and not retrieval only
.


BUSINESS FUNCTIONS IMPLEMENTED
  SPSS1800
  Maintain Sea Ports Shipping
  Journals and Reports Types.
  SPSS1800

TABLE USAGES
  BASE   SEA_RPT_TYPES                 SEL INS UPD DEL

REFERENTIAL INTEGRITY RULES
Block SEA_RPT_TYPES
  Deletion of SEA_RPT_TYPES prevented if SEA_BL_ACTN_RPTS records exist
  Foreign key(s): SBAR_SRT_FK

WARNINGS - 08/01/03  13:44
  01280: display length = 5, item length = 4;

*******************************************************************
*******************************************************************

FORMS MODULE NAME
  AC1100

MODIFIED
  DESOWNER        05/09/01  17:23 created by Form Generator for
                                  Form Builder Version 6.0.3.2.0

Repository APPLICATION SYSTEM
  AIR_SHPMT Version 1

PURPOSE
  To support Functions: AC1100

MODULE DESCRIPTION
.
The porpuse of this function is to maintain the Importers Appreviation Codes that used to get the importer name using importer short name.

MODULE NOTES
Developed by Application Design Transformer from Function AC1100
Candidate Module because it is an elementary Function
.
Identified as a screen because not overnight and not retrieval only
.


BUSINESS FUNCTIONS IMPLEMENTED
  AC1100
  Maintain Importers
  Appreviation Codes
  AC1100

TABLE USAGES
  BASE   SD_PORTS                      SEL
  BASE   IMPR_SHORTS                   SEL INS UPD DEL

WARNINGS - 05/09/01  17:23
  01242: SD_PORTS.PORT_CD enabled and navigable to allow scrolling
         on queried values
  01280: display length = 5, item length = 4;

*******************************************************************
```


## 3. Blocks

> Properties absent from the XML are Forms defaults **or inherited from the object library** (`ParentModule`/`ParentName`). The .olb is not available, so such values are shown as `default/OLB`.

| Block | Base table / Query data source | DML target | Type | Records displayed | Records buffered | WHERE clause | ORDER BY | Insert | Update | Delete | Query | Canvas(es) | Subclassed from |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| LSIDE | – | – | control (non-DB) | 1 | default/OLB | – | – | default/OLB | default/OLB | default/OLB | default/OLB | – | – |
| TITLE | – | – | control (non-DB) | default/OLB | default/OLB | – | – | default/OLB | default/OLB | default/OLB | default/OLB | TITLE | – |
| TOOLBAR | – | – | control (non-DB) | default/OLB | default/OLB | – | – | default/OLB | default/OLB | default/OLB | default/OLB | TOOLBAR | – |
| SEA_RPT_TYPES | SEA_RPT_TYPES | same as query source (default) | base-table | 15 | 18 | – | – | default/OLB | default/OLB | default/OLB | default/OLB | CG$PAGE_1 | cic_olb.olb:CGSO$BLOCK_MR |

Block `SEA_RPT_TYPES` comment (decoded):

```text
*******************************************************************

BLOCK NAME
  SEA_RPT_TYPES

TABLE COMMENT


TABLE USAGE COMMENT
  Autogenerated by App Des Transformer.

TABLE USAGES
  BASE   SEA_RPT_TYPES                 SEL INS UPD DEL
  ...    RPT_TYPE_CD                   SEL INS
  ...    RPT_TYPE_DESC                 SEL INS UPD
  ...    RPT_STATUS                    SEL INS UPD

TUI DESCRIPTION


*******************************************************************
```


## 4. Items

> Legend: `–` = attribute not present in the XML (Forms default or inherited from the OLB property class named in "Subclass"). ItemType `–` therefore normally means *Text Item* unless the OLB class says otherwise (e.g. `CGSO$LOV_BUT` = button, `*_DO` = display-only text item).

### 4.1 Block `LSIDE` (25 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | FN1 | Display Item | TEMP$FUN_ITEM | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 2 | FN2 | Display Item | TEMP$FUN_ITEM | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 3 | FN3 | – | TEMP$FUN_ITEM | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 4 | FN4 | – | TEMP$FUN_ITEM | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 5 | FN5 | – | TEMP$FUN_ITEM | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 6 | FN6 | – | TEMP$FUN_ITEM | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 7 | FN7 | – | TEMP$FUN_ITEM | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 8 | FN8 | – | TEMP$FUN_ITEM | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 9 | FN9 | – | TEMP$FUN_ITEM | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 10 | FN10 | – | TEMP$FUN_ITEM | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 11 | FN11 | – | TEMP$FUN_ITEM | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 12 | FN12 | – | TEMP$FUN_ITEM | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 13 | FN13 | – | TEMP$FUN_ITEM | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 14 | FN14 | – | TEMP$FUN_ITEM | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 15 | FN15 | – | TEMP$FUN_ITEM | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 16 | FN16 | – | TEMP$FUN_ITEM | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 17 | FN17 | – | TEMP$FUN_ITEM | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 18 | FN18 | – | TEMP$FUN_ITEM | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 19 | FN19 | – | TEMP$FUN_ITEM | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 20 | FN20 | – | TEMP$FUN_ITEM | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 21 | FN21 | – | TEMP$FUN_ITEM | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 22 | FN22 | – | TEMP$FUN_ITEM | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 23 | FN23 | – | TEMP$FUN_ITEM | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 24 | FN24 | – | TEMP$FUN_ITEM | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 25 | FN25 | – | TEMP$FUN_ITEM | – | – | – | – | – | – | – | – | – | – | – | – | – | – |

### 4.2 Block `TITLE` (11 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | CGSO$CHECK_BOX_U | Check Box | – | – | – | – | – | – | – | – | – | – | – | – | – | – | checked=1 unchecked=0 |
| 2 | CGSO$CHAR_ARB_ED | – | – | – | 200 | – | – | – | – | – | – | – | – | – | – | – | – |
| 3 | CGSO$CHAR_ARB_DO_MLINE | – | – | – | – | – | – | – | – | – | – | – | – | false/false/false | – | – | – |
| 4 | CGSO$CHAR_ARB_ORA_LOV | – | – | – | 200 | – | – | – | – | – | – | – | – | – | – | – | – |
| 5 | CGSO$CHAR_ARB_DO_ENB_Y | – | – | – | 60 | – | – | – | – | – | – | – | – | false/false/false | – | – | – |
| 6 | CGSO$CHAR_ARB_MLINE | – | – | – | 200 | – | – | – | – | – | – | – | – | – | – | – | – |
| 7 | CGSO$CHAR_ARB | – | – | – | 200 | – | – | – | – | – | – | – | – | – | – | – | – |
| 8 | CGSO$CHAR_ARB_DO | – | – | – | 60 | – | – | – | – | – | – | – | – | false/false/false | – | – | – |
| 9 | SCREEN_NAME | Display Item | – | – | 200 | – | – | – | – | :parameter.P_MODULE_NAME | – | TITLE | – | – | – | – | – |
| 10 | USER_NAME | Display Item | – | – | 60 | – | – | – | – | :parameter.P_USER_NAME | – | TITLE | – | – | – | – | – |
| 11 | SYSTEM_DATE | Display Item | CGSO$HDATE_ARB_DO | – | – | – | false | – | – | – | – | TITLE | – | false/false/false | – | – | – |

### 4.3 Block `TOOLBAR` (16 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | DUMMY | – | – | – | – | – | false | – | – | – | – | TOOLBAR | – | false/false/false | – | – | – |
| 2 | SAVE | Push Button | – | – | – | – | – | – | – | – | – | TOOLBAR | – | – | تخزين  [F5] | – | – |
| 3 | CLEAR_ALL | Push Button | – | – | – | – | – | – | – | – | – | TOOLBAR | – | – | مسح  [F3] | – | – |
| 4 | EXIT | Push Button | – | – | – | – | – | – | – | – | – | TOOLBAR | – | – | خروج  [F8] | – | – |
| 5 | EXIT1 | Push Button | – | – | – | – | – | – | – | – | – | TOOLBAR | – | – | خروج  [F8] | – | – |
| 6 | ENTER | Push Button | – | – | – | – | – | – | – | – | – | TOOLBAR | – | – | بحث  [F7] | – | – |
| 7 | EXECUTE | Push Button | – | – | – | – | – | – | – | – | – | TOOLBAR | – | – | استعلام  [F7] | – | – |
| 8 | REMOVE | Push Button | – | – | – | – | – | – | – | – | – | TOOLBAR | – | – | حذف  [F6] | – | – |
| 9 | LIST_VALUE | Push Button | – | – | – | – | – | – | – | – | – | TOOLBAR | – | – | قائمة  [F2] | – | – |
| 10 | HELP | Push Button | – | – | – | – | – | – | – | – | – | TOOLBAR | – | – | مساعدة  [F1] | – | – |
| 11 | LAST_REC | Push Button | – | – | – | – | – | – | – | – | – | TOOLBAR | true | – | الأخير [Ctrl+PageD] | – | – |
| 12 | RE_ENTER_QUERY | Push Button | – | – | – | – | – | – | – | – | – | TOOLBAR | true | – | اعادة بدء [F3] | – | – |
| 13 | FIRST_REC | Push Button | – | – | – | – | – | – | – | – | – | TOOLBAR | true | – | الأول [Ctrl+PageUp] | – | – |
| 14 | PAGE_UP | Push Button | – | – | – | – | – | – | – | – | – | TOOLBAR | true | – | صفحة لأعلى [PageUp] | – | – |
| 15 | PAGE_DOWN | Push Button | – | – | – | – | – | – | – | – | – | TOOLBAR | true | – | صفحة لأسفل [PageD] | – | – |
| 16 | FUN_BUT | Push Button | – | – | – | – | – | – | – | – | – | TOOLBAR | – | – | وظائف  [F9] | – | – |

### 4.4 Block `SEA_RPT_TYPES` (3 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | RPT_TYPE_CD | – | CGSO$NUMBER_MR_MD | – | 4 | RPT_TYPE_CD | – | true | – | – | – | CG$PAGE_1 | – | ·/false/· | رمز النوع | – | رمز المحضر أو التقرير |
| 2 | RPT_TYPE_DESC | – | CGSO$CHAR_MR_MD | – | 60 | RPT_TYPE_DESC | – | true | – | – | – | CG$PAGE_1 | – | – | وصف نوع المحضر / التقرير | – | وصف المحضر/التقرير |
| 3 | RPT_STATUS | – | CGSO$POP_MR | Number | 2 | RPT_STATUS | – | true | – | 1 | – | CG$PAGE_1 | – | – | حالة السجل | – | 1=فعال; 0=غير فعال |


## 5. Relations (master–detail)

**None.** The XML contains 0 `<Relation>` elements. Base-table block(s): `SEA_RPT_TYPES`; the other 3 are control blocks.

## 6. Triggers


### 6.0 Trigger index

| # | Level | Owner | Trigger | Lines (total / active) | Exec. hierarchy | Source | Program units called |
|---|---|---|---|---|---|---|---|
| 1 | Form | FORM | KEY-EDIT | 17 / 14 | default (Override) | XML | – |
| 2 | Form | FORM | KEY-DUPREC | 8 / 6 | default (Override) | XML | – |
| 3 | Form | FORM | PRE-FORM | 30 / 19 | default (Override) | XML | KEY_CONTROL |
| 4 | Form | FORM | WHEN-NEW-FORM-INSTANCE | 67 / 53 | default (Override) | XML | CG$WHEN_NEW_FORM_INSTANCE, CHECK_TIMEOUT, TOGGEL_WND |
| 5 | Form | FORM | WHEN-WINDOW-ACTIVATED | 17 / 13 | default (Override) | XML | – |
| 6 | Form | FORM | KEY-ENTQRY | 40 / 37 | default (Override) | XML | – |
| 7 | Form | FORM | ON-ERROR | 32 / 28 | default (Override) | XML | – |
| 8 | Form | FORM | ON-MESSAGE | 32 / 27 | default (Override) | XML | – |
| 9 | Form | FORM | KEY-CLRBLK | 15 / 11 | default (Override) | XML | – |
| 10 | Form | FORM | KEY-DELREC | 23 / 21 | default (Override) | XML | – |
| 11 | Form | FORM | KEY-F5 | 21 / 17 | default (Override) | XML | – |
| 12 | Form | FORM | KEY-F4 | 9 / 7 | default (Override) | XML | – |
| 13 | Form | FORM | KEY-NXTREC | 12 / 10 | default (Override) | XML | – |
| 14 | Form | FORM | KEY-PRVREC | 12 / 10 | default (Override) | XML | – |
| 15 | Form | FORM | KEY-DOWN | 16 / 15 | default (Override) | XML | – |
| 16 | Form | FORM | KEY-UP | 2 / 1 | default (Override) | XML | – |
| 17 | Form | FORM | KEY-SCRUP | 2 / 1 | default (Override) | XML | – |
| 18 | Form | FORM | KEY-SCRDOWN | 2 / 1 | default (Override) | XML | – |
| 19 | Form | FORM | KEY-PRINT | 11 / 10 | default (Override) | XML | – |
| 20 | Form | FORM | KEY-EXIT | 52 / 45 | default (Override) | XML | KEY_CONTROL |
| 21 | Form | FORM | WHEN-MOUSE-DOWN | 2 / 1 | default (Override) | XML | – |
| 22 | Form | FORM | KEY-EXEQRY | 10 / 8 | default (Override) | XML | – |
| 23 | Form | FORM | KEY-F9 | 26 / 23 | default (Override) | XML | ADJ_FUNS |
| 24 | Form | FORM | WHEN-TIMER-EXPIRED | 34 / 32 | default (Override) | XML | – |
| 25 | Form | FORM | KEY-HELP | 18 / 16 | default (Override) | XML | – |
| 26 | Form | FORM | KEY-CLRFRM | 19 / 14 | default (Override) | XML | CG$WHEN_NEW_FORM_INSTANCE |
| 27 | Item | LSIDE.FN1 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 28 | Item | LSIDE.FN1 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 29 | Item | LSIDE.FN1 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 30 | Item | LSIDE.FN2 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 31 | Item | LSIDE.FN2 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 32 | Item | LSIDE.FN2 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 33 | Item | LSIDE.FN3 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 34 | Item | LSIDE.FN3 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 35 | Item | LSIDE.FN3 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 36 | Item | LSIDE.FN4 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 37 | Item | LSIDE.FN4 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 38 | Item | LSIDE.FN4 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 39 | Item | LSIDE.FN5 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 40 | Item | LSIDE.FN5 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 41 | Item | LSIDE.FN5 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 42 | Item | LSIDE.FN6 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 43 | Item | LSIDE.FN6 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 44 | Item | LSIDE.FN6 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 45 | Item | LSIDE.FN7 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 46 | Item | LSIDE.FN7 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 47 | Item | LSIDE.FN7 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 48 | Item | LSIDE.FN8 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 49 | Item | LSIDE.FN8 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 50 | Item | LSIDE.FN8 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 51 | Item | LSIDE.FN9 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 52 | Item | LSIDE.FN9 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 53 | Item | LSIDE.FN9 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 54 | Item | LSIDE.FN10 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 55 | Item | LSIDE.FN10 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 56 | Item | LSIDE.FN10 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 57 | Item | LSIDE.FN11 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 58 | Item | LSIDE.FN11 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 59 | Item | LSIDE.FN11 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 60 | Item | LSIDE.FN12 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 61 | Item | LSIDE.FN12 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 62 | Item | LSIDE.FN12 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 63 | Item | LSIDE.FN13 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 64 | Item | LSIDE.FN13 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 65 | Item | LSIDE.FN13 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 66 | Item | LSIDE.FN14 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 67 | Item | LSIDE.FN14 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 68 | Item | LSIDE.FN14 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 69 | Item | LSIDE.FN15 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 70 | Item | LSIDE.FN15 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 71 | Item | LSIDE.FN15 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 72 | Item | LSIDE.FN16 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 73 | Item | LSIDE.FN16 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 74 | Item | LSIDE.FN16 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 75 | Item | LSIDE.FN17 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 76 | Item | LSIDE.FN17 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 77 | Item | LSIDE.FN17 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 78 | Item | LSIDE.FN18 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 79 | Item | LSIDE.FN18 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 80 | Item | LSIDE.FN18 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 81 | Item | LSIDE.FN19 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 82 | Item | LSIDE.FN19 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 83 | Item | LSIDE.FN19 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 84 | Item | LSIDE.FN20 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 85 | Item | LSIDE.FN20 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 86 | Item | LSIDE.FN20 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 87 | Item | LSIDE.FN21 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 88 | Item | LSIDE.FN21 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 89 | Item | LSIDE.FN21 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 90 | Item | LSIDE.FN22 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 91 | Item | LSIDE.FN22 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 92 | Item | LSIDE.FN22 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 93 | Item | LSIDE.FN23 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 94 | Item | LSIDE.FN23 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 95 | Item | LSIDE.FN23 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 96 | Item | LSIDE.FN24 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 97 | Item | LSIDE.FN24 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 98 | Item | LSIDE.FN24 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 99 | Item | LSIDE.FN25 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 100 | Item | LSIDE.FN25 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 101 | Item | LSIDE.FN25 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 102 | Item | TITLE.CGSO$CHAR_ARB_ED | KEY-LISTVAL | 1 / 1 | default (Override) | XML | – |
| 103 | Item | TITLE.CGSO$CHAR_ARB_DO_ENB_Y | KEY-LISTVAL | 1 / 1 | default (Override) | XML | – |
| 104 | Item | TITLE.CGSO$CHAR_ARB_MLINE | KEY-LISTVAL | 1 / 1 | default (Override) | XML | – |
| 105 | Item | TITLE.CGSO$CHAR_ARB | KEY-LISTVAL | 1 / 1 | default (Override) | XML | – |
| 106 | Item | TITLE.CGSO$CHAR_ARB_DO | KEY-LISTVAL | 1 / 1 | default (Override) | XML | – |
| 107 | Item | TITLE.SYSTEM_DATE | WHEN-VALIDATE-ITEM | 13 / 12 | default (Override) | XML | – |
| 108 | Block | TOOLBAR | KEY-DOWN | 3 / 3 | default (Override) | XML | – |
| 109 | Block | TOOLBAR | KEY-UP | 3 / 3 | default (Override) | XML | – |
| 110 | Block | TOOLBAR | KEY-NEXT-ITEM | 10 / 10 | Before | XML | EXECUTE_FUNCTION |
| 111 | Item | TOOLBAR.SAVE | WHEN-BUTTON-PRESSED | 11 / 9 | default (Override) | XML | – |
| 112 | Item | TOOLBAR.CLEAR_ALL | WHEN-BUTTON-PRESSED | 1 / 1 | default (Override) | XML | – |
| 113 | Item | TOOLBAR.EXIT | WHEN-BUTTON-PRESSED | 19 / 15 | default (Override) | XML | – |
| 114 | Item | TOOLBAR.EXIT1 | WHEN-BUTTON-PRESSED | 38 / 35 | default (Override) | XML | KEY_CONTROL |
| 115 | Item | TOOLBAR.ENTER | WHEN-BUTTON-PRESSED | 26 / 24 | default (Override) | XML | – |
| 116 | Item | TOOLBAR.EXECUTE | WHEN-BUTTON-PRESSED | 1 / 1 | default (Override) | XML | – |
| 117 | Item | TOOLBAR.REMOVE | WHEN-BUTTON-PRESSED | 1 / 1 | default (Override) | XML | – |
| 118 | Item | TOOLBAR.LIST_VALUE | WHEN-BUTTON-PRESSED | 1 / 1 | default (Override) | XML | – |
| 119 | Item | TOOLBAR.HELP | WHEN-BUTTON-PRESSED | 1 / 1 | default (Override) | XML | – |
| 120 | Item | TOOLBAR.LAST_REC | WHEN-BUTTON-PRESSED | 1 / 1 | default (Override) | XML | – |
| 121 | Item | TOOLBAR.RE_ENTER_QUERY | WHEN-BUTTON-PRESSED | 6 / 6 | default (Override) | XML | – |
| 122 | Item | TOOLBAR.FIRST_REC | WHEN-BUTTON-PRESSED | 1 / 1 | default (Override) | XML | – |
| 123 | Item | TOOLBAR.PAGE_UP | WHEN-BUTTON-PRESSED | 1 / 1 | default (Override) | XML | – |
| 124 | Item | TOOLBAR.PAGE_DOWN | WHEN-BUTTON-PRESSED | 1 / 1 | default (Override) | XML | – |
| 125 | Item | TOOLBAR.FUN_BUT | WHEN-MOUSE-UP | 15 / 12 | default (Override) | XML | – |
| 126 | Item | TOOLBAR.FUN_BUT | WHEN-MOUSE-DOWN | 13 / 10 | default (Override) | XML | ADJ_FUNS |
| 127 | Block | SEA_RPT_TYPES | KEY-DELREC | 26 / 19 | default (Override) | XML | CGRI$CHK_SEA_RPT_TYPES |
| 128 | Block | SEA_RPT_TYPES | ON-ERROR | 67 / 46 | default (Override) | XML | CGTE$CHECK_CONSTRAINT_VIO |
| 129 | Block | SEA_RPT_TYPES | KEY-HELP | 18 / 16 | default (Override) | XML | – |
| 130 | Item | SEA_RPT_TYPES.RPT_TYPE_CD | WHEN-VALIDATE-ITEM | 14 / 12 | default (Override) | XML | CGUV$CHK_SRT_PK |
| 131 | Item | SEA_RPT_TYPES.RPT_TYPE_DESC | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |

### 6.1 Form-level triggers

#### FORM · KEY-EDIT

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override)
- Lines: 17 total / 14 active (non-blank, non-comment)
- Built-ins: CLEAR_FORM, DO_KEY, EXIT_FORM, SET_FORM_PROPERTY
- Program units (form): –
- Library / DB package calls: HIJDATE.CUR_HIJ_DATE

```plsql
/* CGAP$TES_SEQUENCE_BEFORE */
IF (:SYSTEM.MODE = 'NORMAL' ) THEN
	do_key('clear_form');
	SET_FORM_PROPERTY(:SYSTEM.CURRENT_FORM , VALIDATION_UNIT , FORM_SCOPE);
	Clear_form(NO_VALIDATE);
	SET_FORM_PROPERTY(:SYSTEM.CURRENT_FORM , VALIDATION_UNIT , DEFAULT_SCOPE);
	Clear_form(NO_VALIDATE);
ELSE
	EXIT_FORM(NO_VALIDATE);
END IF;
/* CGAP$TES_SEQUENCE_BEFORE */
begin
 	:title.user_name := :PARAMETER.P_USER_NAME;
	:title.SCREEN_NAME :=:PARAMETER.P_MODULE_NAME;
	:title.SYSTEM_DATE := HIJDATE.Cur_Hij_Date;
--	SELECT TO_CHAR(SYSDATE, 'HH24:MI:SS') INTO :TITLE.CLOCK FROM DUAL;
end;
```

#### FORM · KEY-DUPREC

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override)
- Lines: 8 total / 6 active (non-blank, non-comment)
- Built-ins: DO_KEY
- Program units (form): –
- Library / DB package calls: HIJDATE.CUR_HIJ_DATE

```plsql
/* CGAP$TES_SEQUENCE_BEFORE */
do_key('Create_record');
/* CGAP$TES_SEQUENCE_BEFORE */
begin
 	:title.user_name := :PARAMETER.P_USER_NAME;
	:title.SCREEN_NAME :=:PARAMETER.P_MODULE_NAME;
	:title.SYSTEM_DATE := HIJDATE.Cur_Hij_Date;
end;
```

#### FORM · PRE-FORM

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override)
- Lines: 30 total / 19 active (non-blank, non-comment)
- Built-ins: FORMS_DDL, SET_APPLICATION_PROPERTY, SET_WINDOW_PROPERTY
- Program units (form): KEY_CONTROL
- Library / DB package calls: CGHP$PRE_FORM, KEY_CONTROL.FOUND_KEY, WIN_API_SESSION.CHANGE_MDI_ICON, WIN_API_UTILITY.GET_ACTIVE_WINDOW

```plsql
/* CGAP$TES_SEQUENCE_BEFORE */
declare
	ix 							pls_integer ;

BEGIN
	ix := win_api_utility.get_active_window;
	win_api_session.change_mdi_icon(ix,'gamarek.ico',0);
  set_window_property('CGSO$WINDOW_1',TITLE,'');
  set_window_property(FORMS_MDI_WINDOW,TITLE,'                                                                   [ ] - بسم الله الرحمن الرحيم');


	:GLOBAL.EXIT := NULL;


	KEY_CONTROL.FOUND_KEY;
END;
/* CGYR$SET_DATE_FORMAT */
/* Establish Single Standard Format Mask with 4-digit-year element */
BEGIN
  set_application_property(DATE_FORMAT_COMPATIBILITY_MODE, '5.0');
  set_application_property(PLSQL_DATE_FORMAT, 'YYYY/MM/DD HH24:MI:SS');
  set_application_property(BUILTIN_DATE_FORMAT, 'YYYY/MM/DD HH24:MI:SS');
  forms_ddl('ALTER SESSION SET NLS_DATE_FORMAT = ''YYYY/MM/DD HH24:MI:SS''');
END;

/* CGHP$SET_MOD_GLOBALS */
/* Set up globals that are used by the user help form. */
BEGIN
  :GLOBAL.CG$HP_HPATH := CGHP$PRE_FORM;
END;
```

#### FORM · WHEN-NEW-FORM-INSTANCE

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override)
- Lines: 67 total / 53 active (non-blank, non-comment)
- Built-ins: CREATE_TIMER, GET_VIEW_PROPERTY, GET_WINDOW_PROPERTY, SET_ITEM_PROPERTY, SET_VIEW_PROPERTY, SET_WINDOW_PROPERTY
- Program units (form): CG$WHEN_NEW_FORM_INSTANCE, CHECK_TIMEOUT, TOGGEL_WND
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, SEC_DLL.ISWNDCAPTIONDISPLAYED, TMPLT.ENB_DIS_FUN_BUT, TMPLT.LOAD_FUNCTIONS, WIN_API_SESSION.TIMEOUT_START_TIMER, WIN_API_UTILITY.GET_ACTIVE_WINDOW

```plsql
/* CGAP$TES_SEQUENCE_BEFORE */
DECLARE
	cust_clk Timer;
  SYSTEM_DATE   VARCHAR2(20);
  SDATE1  DATE;
--	V_FUN_ITEM_REC 	TMPLT.CUR_Fun_Items%ROWTYPE;
	x number := 0.0;
	y number := 5.17;
	RET 		PLS_INTEGER;
	WND 		PLS_INTEGER;
	ENAB    VARCHAR2(100);

begin
	SET_WINDOW_PROPERTY(FORMS_MDI_WINDOW,WINDOW_STATE,MAXIMIZE);
	SET_WINDOW_PROPERTY('CGSO$WINDOW_1',WINDOW_STATE,MAXIMIZE);

	WND     := WIN_API_UTILITY.GET_ACTIVE_WINDOW();
	RET     := SEC_DLL.IsWndCaptionDisplayed(WND);
	IF RET = 1 THEN
			TOGGEL_WND;
	END IF;

	TMPLT.FUN_ITEMS_Y_POS := GET_VIEW_PROPERTY('LSIDE', VIEWPORT_Y_POS );
	TMPLT.FUN_ITEMS_VIEW_Y_POS := GET_VIEW_PROPERTY('LSIDE', VIEWPORT_Y_POS_ON_CANVAS );
	TMPLT.HEIGHT := GET_VIEW_PROPERTY('LSIDE', HEIGHT);


	TMPLT.LOAD_FUNCTIONS(:PARAMETER.P_USER_ID, :PARAMETER.P_MODULE_ID);
	TMPLT.ENB_DIS_FUN_BUT;

	 SET_VIEW_PROPERTY('TOOLBAR', visible, property_true);
 	 SET_VIEW_PROPERTY('TOOLBAR', display_position, x,y);
	 SET_VIEW_PROPERTY ('TITLE', visible, property_true);

	SET_ITEM_PROPERTY('EXIT1',VISIBLE,PROPERTY_FALSE);
	SET_ITEM_PROPERTY('RE_ENTER_QUERY',VISIBLE,PROPERTY_FALSE);
	SET_ITEM_PROPERTY('LAST_REC',VISIBLE,PROPERTY_FALSE);
	SET_ITEM_PROPERTY('FIRST_REC',VISIBLE,PROPERTY_FALSE);
	SET_ITEM_PROPERTY('PAGE_UP',VISIBLE,PROPERTY_FALSE);
	SET_ITEM_PROPERTY('PAGE_DOWN',VISIBLE,PROPERTY_FALSE);
	SET_ITEM_PROPERTY('EXECUTE',VISIBLE,PROPERTY_FALSE);
	:GLOBAL.EXIT := 0;

	IF CHECK_TIMEOUT = TRUE THEN
		DECLARE
			hWind		PLS_INTEGER;
			CheckTimer	TIMER;
		BEGIN
			hWind := get_window_property(FORMS_MDI_WINDOW,WINDOW_HANDLE);
			Win_API_Session.Timeout_Start_Timer(hWind);
			CheckTimer := Create_Timer('CheckTimeout',120000,repeat);
		END;
	END IF;
	:GLOBAL.G_TIME_OUT := 0;

END;

/* CGGN$CALL_GENERATOR_CODE */
/* execute the when-new-form-instance code that was created by forms generator */
BEGIN
  BEGIN
    CG$WHEN_NEW_FORM_INSTANCE;
  EXCEPTION
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
END;
```

#### FORM · WHEN-WINDOW-ACTIVATED

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override)
- Lines: 17 total / 13 active (non-blank, non-comment)
- Built-ins: SET_VIEW_PROPERTY, SET_WINDOW_PROPERTY
- Program units (form): –
- Library / DB package calls: HIJDATE.CUR_HIJ_DATE, TMPLT.ENB_DIS_FUN_BUT

```plsql
/* CGAP$TES_SEQUENCE_BEFORE */
	declare
		x number := 0.0;
		y number := 5.17;
	begin
	SET_WINDOW_PROPERTY('CGSO$WINDOW_1',WINDOW_STATE,MAXIMIZE);

 	:title.user_name := :PARAMETER.P_USER_NAME;
	:title.SCREEN_NAME := :PARAMETER.P_MODULE_NAME;
	:title.SYSTEM_DATE := HIJDATE.Cur_Hij_Date;


	SET_VIEW_PROPERTY('TOOLBAR', visible, property_true);
	SET_VIEW_PROPERTY('TOOLBAR', display_position, x,y);
	SET_VIEW_PROPERTY ('TITLE', visible, property_true);
	TMPLT.ENB_DIS_FUN_BUT;
 end;
```

#### FORM · KEY-ENTQRY

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override)
- Lines: 40 total / 37 active (non-blank, non-comment)
- Built-ins: ENTER_QUERY, EXECUTE_QUERY, GET_ITEM_PROPERTY, SET_ITEM_PROPERTY
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGAP$TES_SEQUENCE_BEFORE */
DECLARE
	PROP VARCHAR2(10);
	PROP2 VARCHAR2(10);
	PROP3 VARCHAR2(10);

BEGIN
	PROP  := GET_ITEM_PROPERTY('SAVE',VISIBLE);
	PROP2 := GET_ITEM_PROPERTY('ENTER',ENABLED);
	PROP3 := GET_ITEM_PROPERTY('EXECUTE',VISIBLE);
IF PROP = 'TRUE' AND PROP2 = 'TRUE' THEN

SET_ITEM_PROPERTY('SAVE',VISIBLE,PROPERTY_FALSE);
SET_ITEM_PROPERTY('ENTER',VISIBLE,PROPERTY_FALSE);
SET_ITEM_PROPERTY('EXIT',VISIBLE,PROPERTY_FALSE);
SET_ITEM_PROPERTY('CLEAR_ALL',VISIBLE,PROPERTY_FALSE);
SET_ITEM_PROPERTY('REMOVE',VISIBLE,PROPERTY_FALSE);
SET_ITEM_PROPERTY('LIST_VALUE',VISIBLE,PROPERTY_FALSE);
SET_ITEM_PROPERTY('HELP',VISIBLE,PROPERTY_FALSE);
SET_ITEM_PROPERTY('FUN_BUT',VISIBLE,PROPERTY_FALSE);
SET_ITEM_PROPERTY('EXIT1',VISIBLE,PROPERTY_TRUE);
SET_ITEM_PROPERTY('RE_ENTER_QUERY',VISIBLE,PROPERTY_TRUE);
SET_ITEM_PROPERTY('LAST_REC',VISIBLE,PROPERTY_TRUE);
SET_ITEM_PROPERTY('FIRST_REC',VISIBLE,PROPERTY_TRUE);
SET_ITEM_PROPERTY('PAGE_UP',VISIBLE,PROPERTY_TRUE);
SET_ITEM_PROPERTY('PAGE_DOWN',VISIBLE,PROPERTY_TRUE);
SET_ITEM_PROPERTY('EXECUTE',VISIBLE,PROPERTY_TRUE);
SET_ITEM_PROPERTY('HELP',ENABLED,PROPERTY_FALSE);
SET_ITEM_PROPERTY('EXIT1',ENABLED,PROPERTY_TRUE);
SET_ITEM_PROPERTY('LAST_REC',ENABLED,PROPERTY_TRUE);
SET_ITEM_PROPERTY('FIRST_REC',ENABLED,PROPERTY_TRUE);
SET_ITEM_PROPERTY('PAGE_UP',ENABLED,PROPERTY_TRUE);
SET_ITEM_PROPERTY('PAGE_DOWN',ENABLED,PROPERTY_TRUE);
SET_ITEM_PROPERTY('EXECUTE',ENABLED,PROPERTY_TRUE);
SET_ITEM_PROPERTY('RE_ENTER_QUERY',ENABLED,PROPERTY_TRUE);
ENTER_QUERY ( NO_VALIDATE );
ELSIF PROP = 'FALSE' AND PROP3 = 'TRUE' THEN
EXECUTE_QUERY (NO_VALIDATE);
END IF;
END;
```

#### FORM · ON-ERROR

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override)
- Lines: 32 total / 28 active (non-blank, non-comment)
- Built-ins: CREATE_TIMER, DELETE_TIMER, ERROR_CODE, ERROR_TEXT, ERROR_TYPE, FIND_ALERT, FIND_TIMER, ID_NULL, MESSAGE, SET_ALERT_PROPERTY, SHOW_ALERT
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGAP$TES_SEQUENCE_BEFORE */
 DECLARE
   errnum NUMBER       := ERROR_CODE;
   errtxt VARCHAR2(2000) := ERROR_TEXT;
   errtyp VARCHAR2(2000)  := ERROR_TYPE;
   alert_is     alert;
   alert_button number;
   MsgTxt VARCHAR2(2000);
	 TIMER_ID TIMER;
 BEGIN
 	 IF errtyp = 'FRM' THEN
	 	errtyp := 'خطأ : ش';
	 ELSIF errtyp = 'ORA' THEN
	 	errtyp := 'خطأ : ق';
	 END IF;

	 MsgTxt := errtyp||'-'||TO_CHAR(errnum)||': '||errtxt;
   alert_is := find_alert('CFG_ERROR');

	 if  (not id_null(alert_is)) then
  		set_alert_property(alert_is, ALERT_MESSAGE_TEXT, MsgTxt );
  		alert_button := show_alert(alert_is);
	 else
     Message(MsgTxt);
	 end if;
 		TIMER_ID := FIND_TIMER('ON_ERROR_TIMER');
		IF NOT ID_NULL(TIMER_ID) THEN
			 DELETE_TIMER(TIMER_ID);
		END IF;

	  TIMER_ID := CREATE_TIMER('ON_ERROR_TIMER', 1, REPEAT);
 END;
```

#### FORM · ON-MESSAGE

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override)
- Lines: 32 total / 27 active (non-blank, non-comment)
- Built-ins: CREATE_TIMER, DELETE_TIMER, FIND_ALERT, FIND_TIMER, ID_NULL, MESSAGE, MESSAGE_CODE, MESSAGE_TEXT, MESSAGE_TYPE, SET_ALERT_PROPERTY, SHOW_ALERT
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGAP$TES_SEQUENCE_BEFORE */
 DECLARE
   msgnum NUMBER         := MESSAGE_CODE;
   msgtxt VARCHAR2(2000) := MESSAGE_TEXT;
   msgtyp VARCHAR2(2000)   := MESSAGE_TYPE;
   alert_is	ALERT;
   alert_button NUMBER;
 	 TIMER_ID TIMER;
 BEGIN
	 IF msgtyp = 'FRM' THEN
	 	msgtyp := 'معلومه : ش';
	 ELSIF msgtyp = 'ORA' THEN
	 	msgtyp := 'معلومه : ق';
	 END IF;


	 MsgTxt := msgtyp||'-'||TO_CHAR(msgnum)||': '||msgtxt;
   alert_is := find_alert('CFG_INFORMATION');

	 if  (not id_null(alert_is)) then
  		set_alert_property(alert_is, ALERT_MESSAGE_TEXT, MsgTxt );
  		alert_button := show_alert(alert_is);
	 else
     Message(MsgTxt);
	 end if;
 		TIMER_ID := FIND_TIMER('ON_MESSAGE_TIMER');
		IF NOT ID_NULL(TIMER_ID) THEN
			 DELETE_TIMER(TIMER_ID);
		END IF;

	  TIMER_ID := CREATE_TIMER('ON_MESSAGE_TIMER', 1, REPEAT);
 END;
```

#### FORM · KEY-CLRBLK

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override) · Fire in query: true
- Lines: 15 total / 11 active (non-blank, non-comment)
- Built-ins: CLEAR_BLOCK, ENTER_QUERY, GET_ITEM_PROPERTY
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGAP$TES_SEQUENCE_BEFORE */
DECLARE
	PROP VARCHAR2(10);
	RET NUMBER;
BEGIN

PROP := GET_ITEM_PROPERTY('SAVE',VISIBLE);
IF PROP = 'FALSE' THEN
     ENTER_QUERY (NO_VALIDATE);
    ELSE
     CLEAR_BLOCK(NO_VALIDATE);

END IF;

END;
```

#### FORM · KEY-DELREC

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override)
- Lines: 23 total / 21 active (non-blank, non-comment)
- Built-ins: DELETE_RECORD, GET_ITEM_PROPERTY, COMMIT (DB)
- Program units (form): –
- Library / DB package calls: STR.DISPALERT

```plsql
/* CGAP$TES_SEQUENCE_BEFORE */
DECLARE
	RET NUMBER;
	PROP VARCHAR2(10);
	PROP1 VARCHAR2(10);
BEGIN
	PROP1 := GET_ITEM_PROPERTY('REMOVE',ENABLED);
  PROP  := GET_ITEM_PROPERTY('REMOVE',VISIBLE);
IF PROP = 'FALSE' THEN
       NULL;
  ELSIF :SYSTEM.FORM_STATUS !='NEW' AND PROP = 'TRUE' AND PROP1 = 'TRUE' THEN
    BEGIN
	    RET := STR.DispAlert('هل أنت متأكد من عملية الحذف','WARNING');
       IF RET = ALERT_BUTTON1 THEN
   	       Delete_record;
  	       COMMIT;
         ELSIF RET = ALERT_BUTTON2 THEN
           NULL;
       END IF;
    END;
END IF;

end;
```

#### FORM · KEY-F5

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override)
- Lines: 21 total / 17 active (non-blank, non-comment)
- Built-ins: BELL, GET_ITEM_PROPERTY, COMMIT (DB)
- Program units (form): –
- Library / DB package calls: HIJDATE.CUR_HIJ_DATE

```plsql
/* CGAP$TES_SEQUENCE_BEFORE */
DECLARE
	RET NUMBER;
	PROP VARCHAR2(10);
	PROP1 VARCHAR2(10);

BEGIN
	PROP1 := GET_ITEM_PROPERTY('SAVE',ENABLED);
  PROP  := GET_ITEM_PROPERTY('SAVE',VISIBLE);
   IF PROP = 'FALSE' OR PROP1 = 'FALSE' THEN
       NULL;
   ELSE
           	   BELL;
               COMMIT;
    END IF;


 	:title.user_name   := :PARAMETER.P_USER_NAME;
  :title.SCREEN_NAME := :PARAMETER.P_MODULE_NAME;
	:title.SYSTEM_DATE := HIJDATE.Cur_Hij_Date;
end;
```

#### FORM · KEY-F4

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override)
- Lines: 9 total / 7 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGAP$TES_SEQUENCE_BEFORE */
DECLARE
	RET NUMBER;
	PROP VARCHAR2(10);
	PROP1 VARCHAR2(10);
BEGIN
       NULL;

end;
```

#### FORM · KEY-NXTREC

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override)
- Lines: 12 total / 10 active (non-blank, non-comment)
- Built-ins: GET_ITEM_PROPERTY, LAST_RECORD
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGAP$TES_SEQUENCE_BEFORE */
DECLARE

	PROP VARCHAR2(10);
BEGIN
  PROP := GET_ITEM_PROPERTY('SAVE',VISIBLE);
    IF PROP = 'TRUE' THEN
         NULL;
    ELSE
         last_record;
    END IF;
end;
```

#### FORM · KEY-PRVREC

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override)
- Lines: 12 total / 10 active (non-blank, non-comment)
- Built-ins: FIRST_RECORD, GET_ITEM_PROPERTY
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGAP$TES_SEQUENCE_BEFORE */
DECLARE

	PROP VARCHAR2(10);
BEGIN
  PROP := GET_ITEM_PROPERTY('SAVE',VISIBLE);
    IF PROP = 'TRUE' THEN
         NULL;
           ELSE
            first_record;
    END IF;
end;
```

#### FORM · KEY-DOWN

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override)
- Lines: 16 total / 15 active (non-blank, non-comment)
- Built-ins: DOWN, GET_ITEM_PROPERTY
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGAP$TES_SEQUENCE_BEFORE */
DECLARE
	RET NUMBER;
	PROP VARCHAR2(10);
BEGIN
  PROP := GET_ITEM_PROPERTY('SAVE',VISIBLE);
   IF PROP = 'FALSE' THEN
   	 IF :System.Last_Record = 'FALSE' THEN
        DOWN;
   	    ELSE
   	 	    NULL;
   	    END IF;
      ELSE
     DOWN;
   END IF;
 END;
```

#### FORM · KEY-UP

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override)
- Lines: 2 total / 1 active (non-blank, non-comment)
- Built-ins: UP
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGAP$TES_SEQUENCE_BEFORE */
Up;
```

#### FORM · KEY-SCRUP

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override)
- Lines: 2 total / 1 active (non-blank, non-comment)
- Built-ins: SCROLL_UP
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGAP$TES_SEQUENCE_BEFORE */
Scroll_up;
```

#### FORM · KEY-SCRDOWN

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override)
- Lines: 2 total / 1 active (non-blank, non-comment)
- Built-ins: SCROLL_DOWN
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGAP$TES_SEQUENCE_BEFORE */
 Scroll_Down;
```

#### FORM · KEY-PRINT

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override)
- Lines: 11 total / 10 active (non-blank, non-comment)
- Built-ins: GET_ITEM_PROPERTY, PRINT
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGAP$TES_SEQUENCE_BEFORE */
DECLARE
	PROP VARCHAR2(10);
BEGIN
	  PROP := GET_ITEM_PROPERTY('SAVE',VISIBLE);
	    IF PROP = 'TRUE' THEN
  	      PRINT;
	      ELSE
	    	  NULL;
	    END IF;
	  END;
```

#### FORM · KEY-EXIT

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override)
- Lines: 52 total / 45 active (non-blank, non-comment)
- Built-ins: EXIT_FORM, GET_ITEM_PROPERTY, SET_FORM_PROPERTY, SET_ITEM_PROPERTY, RAISE FORM_TRIGGER_FAILURE
- Program units (form): KEY_CONTROL
- Library / DB package calls: KEY_CONTROL.FOUND_KEY, STR.DISPALERT, TMPLT.ENB_DIS_FUN_BUT

```plsql
/* CGAP$TES_SEQUENCE_BEFORE */
DECLARE
	PROP VARCHAR2(10);
	RET  VARCHAR2(50);
BEGIN
	  PROP := GET_ITEM_PROPERTY('SAVE',VISIBLE);

	    IF PROP = 'TRUE' AND :GLOBAL.EXIT = 0 THEN
	    	  	 EXIT_FORM(NO_VALIDATE);

      ELSIF PROP = 'TRUE' AND :GLOBAL.EXIT = 0 AND :SYSTEM.FORM_STATUS IN ('QUERY','NEW','CHANGED') AND :SYSTEM.RECORD_STATUS != 'CHANGED' THEN
         EXIT_FORM(NO_VALIDATE);

  	  ELSIF PROP = 'TRUE' AND :GLOBAL.EXIT = 1 THEN
  	  RET := STR.DISPAlert('يجب إدخال جميع السيارات المحمولة','INFORMATION');
	    RAISE FORM_TRIGGER_FAILURE;

	   ELSE
		SET_ITEM_PROPERTY('SAVE',VISIBLE,PROPERTY_TRUE);
    SET_ITEM_PROPERTY('EXIT',VISIBLE,PROPERTY_TRUE);
    SET_ITEM_PROPERTY('CLEAR_ALL',VISIBLE,PROPERTY_TRUE);
    SET_ITEM_PROPERTY('REMOVE',VISIBLE,PROPERTY_TRUE);
    SET_ITEM_PROPERTY('LIST_VALUE',VISIBLE,PROPERTY_TRUE);
    SET_ITEM_PROPERTY('HELP',VISIBLE,PROPERTY_TRUE);
    SET_ITEM_PROPERTY('ENTER',VISIBLE,PROPERTY_TRUE);
    SET_ITEM_PROPERTY('FUN_BUT',VISIBLE,PROPERTY_TRUE);
    SET_ITEM_PROPERTY('EXIT1',VISIBLE,PROPERTY_FALSE);
    SET_ITEM_PROPERTY('LAST_REC',VISIBLE,PROPERTY_FALSE);
    SET_ITEM_PROPERTY('FIRST_REC',VISIBLE,PROPERTY_FALSE);
    SET_ITEM_PROPERTY('RE_ENTER_QUERY',VISIBLE,PROPERTY_FALSE);
    SET_ITEM_PROPERTY('PAGE_UP',VISIBLE,PROPERTY_FALSE);
    SET_ITEM_PROPERTY('PAGE_DOWN',VISIBLE,PROPERTY_FALSE);
    SET_ITEM_PROPERTY('EXECUTE',VISIBLE,PROPERTY_FALSE);
    SET_ITEM_PROPERTY('SAVE',ENABLED,PROPERTY_TRUE);
    SET_ITEM_PROPERTY('EXIT',ENABLED,PROPERTY_TRUE);
    SET_ITEM_PROPERTY('CLEAR_ALL',ENABLED,PROPERTY_TRUE);
    SET_ITEM_PROPERTY('REMOVE',ENABLED,PROPERTY_TRUE);
    SET_ITEM_PROPERTY('LIST_VALUE',ENABLED,PROPERTY_TRUE);
    SET_ITEM_PROPERTY('HELP',ENABLED,PROPERTY_TRUE);
    SET_ITEM_PROPERTY('ENTER',ENABLED,PROPERTY_TRUE);
    TMPLT.ENB_DIS_FUN_BUT;
    KEY_CONTROL.FOUND_KEY;

    IF (:SYSTEM.MODE = 'NORMAL' ) THEN

      	SET_FORM_PROPERTY(:SYSTEM.CURRENT_FORM , VALIDATION_UNIT , FORM_SCOPE);
      	SET_FORM_PROPERTY(:SYSTEM.CURRENT_FORM , VALIDATION_UNIT , DEFAULT_SCOPE);
    ELSE
	      EXIT_FORM(NO_VALIDATE);
    END IF;
END IF;
END;
```

#### FORM · WHEN-MOUSE-DOWN

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override)
- Lines: 2 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_DOWN

```plsql
/* CGAP$TES_SEQUENCE_BEFORE */
TMPLT.MOUSE_DOWN;
```

#### FORM · KEY-EXEQRY

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override)
- Lines: 10 total / 8 active (non-blank, non-comment)
- Built-ins: EXECUTE_QUERY, GET_ITEM_PROPERTY
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGAP$TES_SEQUENCE_BEFORE */
DECLARE
	PROP VARCHAR2(10);
BEGIN

	PROP := GET_ITEM_PROPERTY('SAVE',VISIBLE);
	IF PROP = 'FALSE' THEN
  	EXECUTE_QUERY(NO_VALIDATE);
	END IF;
END;
```

#### FORM · KEY-F9

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override)
- Lines: 26 total / 23 active (non-blank, non-comment)
- Built-ins: COPY, GET_ITEM_PROPERTY, GET_VIEW_PROPERTY, GO_ITEM, NAME_IN, SET_VIEW_PROPERTY
- Program units (form): ADJ_FUNS
- Library / DB package calls: TMPLT.KEYB_UP_DOWN, TMPLT.POPULATE_FUNCTIONS

```plsql
/* CGAP$TES_SEQUENCE_BEFORE */
DECLARE
	PROP VARCHAR2(10);
	VIS VARCHAR2(200);
	V_FUN VARCHAR2(200);
BEGIN
		VIS    :=  GET_VIEW_PROPERTY('LSIDE', VISIBLE);
	  V_FUN  :=  GET_ITEM_PROPERTY('FUN_BUT',VISIBLE);

		IF VIS = 'TRUE' THEN
			SET_VIEW_PROPERTY('LSIDE', VISIBLE, PROPERTY_FALSE);
			GO_ITEM(NAME_IN('PARAMETER.P_CURRENT_ITEM'));
			COPY('', 'PARAMETER.P_CURRENT_ITEM');
		ELSE
			IF V_FUN = 'TRUE' THEN
	  	COPY(NAME_IN('SYSTEM.CURSOR_ITEM'), 'PARAMETER.P_CURRENT_ITEM');
			ADJ_FUNS;
	  	GO_ITEM('DUMMY');

			TMPLT.Populate_Functions;
			TMPLT.USING_KEYB := TRUE;
			TMPLT.CURSOR_AT := 1;
			TMPLT.KEYB_UP_DOWN(0);
			END IF;
		END IF;
END;
```

#### FORM · WHEN-TIMER-EXPIRED

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override)
- Lines: 34 total / 32 active (non-blank, non-comment)
- Built-ins: BELL, COPY, DELETE_TIMER, EXIT_FORM, FIND_TIMER, GET_APPLICATION_PROPERTY, GO_ITEM, NAME_IN, RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: WIN_API_SESSION.TIMEOUT_DELETE_TIMER, WIN_API_SESSION.TIMEOUT_GET_INACTIVE_TIME

```plsql
/* CGAP$TES_SEQUENCE_BEFORE */
DECLARE
	THE_TIMER VARCHAR2(40) := GET_APPLICATION_PROPERTY(TIMER_NAME);
	TIMER_ID TIMER;
	v_inactive_time NUMBER;
BEGIN
  IF THE_TIMER = 'CHECKTIMEOUT' THEN
  	v_inactive_time := Win_API_Session.Timeout_get_inactive_time;
		IF v_inactive_time >= 600 then
			Win_API_Session.Timeout_Delete_Timer;
			:GLOBAL.G_TIME_OUT := 1;
			BELL;
			EXIT_FORM (NO_VALIDATE);
		ELSIF v_inactive_time >= 360 then
			BELL;
		END IF;
	ELSIF THE_TIMER = 'ON_ERROR_TIMER' THEN
		IF :PARAMETER.P_CURRENT_ITEM IS NOT NULL THEN
			GO_ITEM(NAME_IN('PARAMETER.P_CURRENT_ITEM'));
			COPY ('' , 'PARAMETER.P_CURRENT_ITEM');
		END IF;
		TIMER_ID := FIND_TIMER(THE_TIMER);
		DELETE_TIMER(TIMER_ID);
	  RAISE Form_Trigger_Failure;
	ELSIF THE_TIMER = 'ON_MESSAGE_TIMER' THEN
		IF :PARAMETER.P_CURRENT_ITEM IS NOT NULL THEN
			GO_ITEM(NAME_IN('PARAMETER.P_CURRENT_ITEM'));
			COPY ('' , 'PARAMETER.P_CURRENT_ITEM');
		END IF;

		TIMER_ID := FIND_TIMER(THE_TIMER);
		DELETE_TIMER(TIMER_ID);
	END IF;
END;
```

#### FORM · KEY-HELP

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override) · Fire in query: true
- Lines: 18 total / 16 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: CGHP$CALL_MS_HELP, CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH

```plsql
/* CGHP$CALL_HELP_FORM */
/* Call the help system after setting globals with current block and item */
BEGIN
  :GLOBAL.CG$HP_HFILE := '';
  IF (:GLOBAL.CG$HP_HFILE IS NULL) THEN
    Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(23, 'Help file is missing or incorrect'), 'W', 'OFG', 23);
  ELSE
    :GLOBAL.CG$HP_HFILE := :GLOBAL.CG$HP_HPATH || '';
    BEGIN
      CGHP$CALL_MS_HELP(
        0                      /* IN : Help Context Id                                                                                                                                                                                        */
       ,:GLOBAL.CG$HP_HFILE);  /* IN : Help Resource File                                                                                                                                                                                     */
    EXCEPTION
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
END;
```

#### FORM · KEY-CLRFRM

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 19 total / 14 active (non-blank, non-comment)
- Built-ins: CLEAR_FORM, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CG$WHEN_NEW_FORM_INSTANCE
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS

```plsql
/* CGGN$KEY_CLRFRM */
/* Perform the key's standard functionality */
BEGIN
  clear_form;
  IF :SYSTEM.FORM_STATUS = 'CHANGED' THEN
    RAISE FORM_TRIGGER_FAILURE;
  END IF;
END;

/* CGCF$PERFORM_STARTUP */
/* execute the when-new-form-instance code that was created by forms generator */
BEGIN
  BEGIN
    CG$WHEN_NEW_FORM_INSTANCE;
  EXCEPTION
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
END;
```

### 6.2 Block-level triggers

#### TOOLBAR · KEY-DOWN

- Level: Block · Owner: `TOOLBAR` · Execution hierarchy: default (Override)
- Lines: 3 total / 3 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.KEYB_UP_DOWN

```plsql
IF TMPLT.USING_KEYB = TRUE THEN
	TMPLT.KEYB_UP_DOWN(-1);
END IF;
```

#### TOOLBAR · KEY-UP

- Level: Block · Owner: `TOOLBAR` · Execution hierarchy: default (Override)
- Lines: 3 total / 3 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.KEYB_UP_DOWN

```plsql
IF TMPLT.USING_KEYB = TRUE THEN
  TMPLT.KEYB_UP_DOWN(1);
END IF;
```

#### TOOLBAR · KEY-NEXT-ITEM

- Level: Block · Owner: `TOOLBAR` · Execution hierarchy: Before
- Lines: 10 total / 10 active (non-blank, non-comment)
- Built-ins: COPY, GO_ITEM, NAME_IN, SET_ITEM_PROPERTY
- Program units (form): EXECUTE_FUNCTION
- Library / DB package calls: –

```plsql
BEGIN
IF TMPLT.USING_KEYB = TRUE THEN
		Set_Item_Property('LSIDE.FN'||TMPLT.CURSOR_AT, VISUAL_ATTRIBUTE, 'STD_NORMAL_FUNCTION');
		Execute_Function('LSIDE.FN'||TMPLT.CURSOR_AT);
		GO_ITEM(NAME_IN('PARAMETER.P_CURRENT_ITEM'));
		COPY ('', 'PARAMETER.P_CURRENT_ITEM');
		TMPLT.USING_KEYB := FALSE;
		TMPLT.CURSOR_AT := 0;
END IF;
END;
```

#### SEA_RPT_TYPES · KEY-DELREC

- Level: Block · Owner: `SEA_RPT_TYPES` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 26 total / 19 active (non-blank, non-comment)
- Built-ins: DELETE_RECORD
- Program units (form): CGRI$CHK_SEA_RPT_TYPES
- Library / DB package calls: CG$CHK_PACKAGE_FAILURE, CGTE$OTHER_EXCEPTIONS

```plsql
/* CGRI$CHECK_ON_DELETE */
/* This checks that the user is allowed to delete the current row, */
/* prior to removing it,  according to any referential integrity   */
/* rules held in the database design.                              */
BEGIN
  BEGIN
    CGRI$CHK_SEA_RPT_TYPES(
      TRUE                          /* IN : Check FKs validated in BOTH (client/server)?                                                                                                                                                      */
     ,:SEA_RPT_TYPES.RPT_TYPE_CD);  /* IN : Item value                                                                                                                                                                                        */
  EXCEPTION
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
END;

/* CGGN$KEY_DELREC */
/* Perform the key's standard functionality */
BEGIN
  delete_record;
  BEGIN
    CG$CHK_PACKAGE_FAILURE;
  EXCEPTION
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
END;
```

#### SEA_RPT_TYPES · ON-ERROR

- Level: Block · Owner: `SEA_RPT_TYPES` · Execution hierarchy: default (Override) · Fire in query: true
- Lines: 67 total / 46 active (non-blank, non-comment)
- Built-ins: DBMS_ERROR_CODE, DBMS_ERROR_TEXT, ERROR_CODE, ERROR_TEXT, ERROR_TYPE
- Program units (form): CGTE$CHECK_CONSTRAINT_VIO
- Library / DB package calls: CGTE$POP_ERROR_STACK, CGTE$STRIP_CONSTRAINT, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE

```plsql
/* CGTE$BLK_LEVEL_ERROR_TRAP */
/* Trap errors returning from the server and report in a user friendly manner */
BEGIN
  DECLARE
    err_code        CONSTANT NUMBER         := ERROR_CODE;
    err_type        CONSTANT VARCHAR2(3)    := ERROR_TYPE;
    server_err               NUMBER         := abs(DBMS_ERROR_CODE);
    server_msg               VARCHAR2(2000) := DBMS_ERROR_TEXT;
    constraint_name          VARCHAR2(61);
  BEGIN
    IF (err_type = 'FRM' AND
        err_code IN (40506, 40508, 40509, 40510) ) THEN

      /* Remove recursive errors from the top of the stack */
      WHILE (server_err = 604) LOOP
        CGTE$POP_ERROR_STACK(server_err, server_msg);
      END LOOP;

      /* Check and report the generic constraint violations */
      IF ( CGTE$CHECK_CONSTRAINT_VIO(server_err, server_msg) ) THEN
        Des$Form_errors.RAISE_FAILURE;
      END IF;

      /* Check and report the constraint violations specific to this block */
      constraint_name := CGTE$STRIP_CONSTRAINT(server_msg);

      /* FK - Parent key not found */
      IF (server_err = 2291) THEN
        Des$Form_errors.PUSH(server_msg, 'I', 'OFG', 0);
        Des$Form_errors.RAISE_FAILURE;
      END IF;

      /* FK - Child record found */
      IF (server_err = 2292) THEN
        IF (err_code = 40510) THEN
          IF (constraint_name = 'SBAR_SRT_FK') THEN
            Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists', 'أنواع المحاضر','محاضر على بوليصة' ), 'E', 'OFG', 5);
          ELSE
            Des$Form_errors.PUSH(server_msg, 'I', 'OFG', 0);
          END IF;
        ELSIF (err_code = 40509) THEN
          Des$Form_errors.PUSH(server_msg, 'I', 'OFG', 0);
        END IF;
        Des$Form_errors.RAISE_FAILURE;
      END IF;
    END IF;

    IF (err_type = 'FRM' AND
        err_code = 40735 ) THEN


      /* Remove recursive errors from the top of the stack */
      WHILE (server_err = 604) LOOP
        CGTE$POP_ERROR_STACK(server_err, server_msg);
      END LOOP;

      /* If error not found, issue default message */
      Des$Form_errors.PUSH(err_type||'-'||to_char(server_err)||': '||server_msg, 'I', 'OFG', 0);
      Des$Form_errors.RAISE_FAILURE;
    END IF;

    /* If error not found, issue default message */
    Des$Form_errors.PUSH(err_type||'-'||to_char(err_code)||': '||ERROR_TEXT, 'I', 'OFG', 0);
    Des$Form_errors.RAISE_FAILURE;

  END;
END;
```

#### SEA_RPT_TYPES · KEY-HELP

- Level: Block · Owner: `SEA_RPT_TYPES` · Execution hierarchy: default (Override) · Fire in query: true
- Lines: 18 total / 16 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: CGHP$CALL_MS_HELP, CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH

```plsql
/* CGHP$CALL_HELP_FORM */
/* Call the help system after setting globals with current block and item */
BEGIN
  :GLOBAL.CG$HP_HFILE := '';
  IF (:GLOBAL.CG$HP_HFILE IS NULL) THEN
    Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(23, 'Help file is missing or incorrect'), 'W', 'OFG', 23);
  ELSE
    :GLOBAL.CG$HP_HFILE := :GLOBAL.CG$HP_HPATH || '';
    BEGIN
      CGHP$CALL_MS_HELP(
        0                      /* IN : Help Context Id                                                                                                                                                                                        */
       ,:GLOBAL.CG$HP_HFILE);  /* IN : Help Resource File                                                                                                                                                                                     */
    EXCEPTION
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
END;
```

### 6.3 Item-level triggers

#### LSIDE.FN1 · WHEN-MOUSE-ENTER

- Level: Item · Owner: `LSIDE.FN1` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_ENTER

```plsql
TMPLT.MOUSE_ENTER;
```

#### LSIDE.FN1 · WHEN-MOUSE-LEAVE

- Level: Item · Owner: `LSIDE.FN1` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_LEAVE

```plsql
TMPLT.MOUSE_LEAVE;
```

#### LSIDE.FN1 · WHEN-MOUSE-CLICK

- Level: Item · Owner: `LSIDE.FN1` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): MOUSE_CLICK
- Library / DB package calls: –

```plsql
MOUSE_CLICK;
```

#### LSIDE.FN2 · WHEN-MOUSE-ENTER

- Level: Item · Owner: `LSIDE.FN2` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_ENTER

```plsql
TMPLT.MOUSE_ENTER;
```

#### LSIDE.FN2 · WHEN-MOUSE-LEAVE

- Level: Item · Owner: `LSIDE.FN2` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_LEAVE

```plsql
TMPLT.MOUSE_LEAVE;
```

#### LSIDE.FN2 · WHEN-MOUSE-CLICK

- Level: Item · Owner: `LSIDE.FN2` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): MOUSE_CLICK
- Library / DB package calls: –

```plsql
MOUSE_CLICK;
```

#### LSIDE.FN3 · WHEN-MOUSE-ENTER

- Level: Item · Owner: `LSIDE.FN3` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_ENTER

```plsql
TMPLT.MOUSE_ENTER;
```

#### LSIDE.FN3 · WHEN-MOUSE-LEAVE

- Level: Item · Owner: `LSIDE.FN3` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_LEAVE

```plsql
TMPLT.MOUSE_LEAVE;
```

#### LSIDE.FN3 · WHEN-MOUSE-CLICK

- Level: Item · Owner: `LSIDE.FN3` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): MOUSE_CLICK
- Library / DB package calls: –

```plsql
MOUSE_CLICK;
```

#### LSIDE.FN4 · WHEN-MOUSE-ENTER

- Level: Item · Owner: `LSIDE.FN4` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_ENTER

```plsql
TMPLT.MOUSE_ENTER;
```

#### LSIDE.FN4 · WHEN-MOUSE-LEAVE

- Level: Item · Owner: `LSIDE.FN4` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_LEAVE

```plsql
TMPLT.MOUSE_LEAVE;
```

#### LSIDE.FN4 · WHEN-MOUSE-CLICK

- Level: Item · Owner: `LSIDE.FN4` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): MOUSE_CLICK
- Library / DB package calls: –

```plsql
MOUSE_CLICK;
```

#### LSIDE.FN5 · WHEN-MOUSE-ENTER

- Level: Item · Owner: `LSIDE.FN5` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_ENTER

```plsql
TMPLT.MOUSE_ENTER;
```

#### LSIDE.FN5 · WHEN-MOUSE-LEAVE

- Level: Item · Owner: `LSIDE.FN5` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_LEAVE

```plsql
TMPLT.MOUSE_LEAVE;
```

#### LSIDE.FN5 · WHEN-MOUSE-CLICK

- Level: Item · Owner: `LSIDE.FN5` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): MOUSE_CLICK
- Library / DB package calls: –

```plsql
MOUSE_CLICK;
```

#### LSIDE.FN6 · WHEN-MOUSE-ENTER

- Level: Item · Owner: `LSIDE.FN6` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_ENTER

```plsql
TMPLT.MOUSE_ENTER;
```

#### LSIDE.FN6 · WHEN-MOUSE-LEAVE

- Level: Item · Owner: `LSIDE.FN6` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_LEAVE

```plsql
TMPLT.MOUSE_LEAVE;
```

#### LSIDE.FN6 · WHEN-MOUSE-CLICK

- Level: Item · Owner: `LSIDE.FN6` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): MOUSE_CLICK
- Library / DB package calls: –

```plsql
MOUSE_CLICK;
```

#### LSIDE.FN7 · WHEN-MOUSE-ENTER

- Level: Item · Owner: `LSIDE.FN7` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_ENTER

```plsql
TMPLT.MOUSE_ENTER;
```

#### LSIDE.FN7 · WHEN-MOUSE-LEAVE

- Level: Item · Owner: `LSIDE.FN7` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_LEAVE

```plsql
TMPLT.MOUSE_LEAVE;
```

#### LSIDE.FN7 · WHEN-MOUSE-CLICK

- Level: Item · Owner: `LSIDE.FN7` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): MOUSE_CLICK
- Library / DB package calls: –

```plsql
MOUSE_CLICK;
```

#### LSIDE.FN8 · WHEN-MOUSE-ENTER

- Level: Item · Owner: `LSIDE.FN8` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_ENTER

```plsql
TMPLT.MOUSE_ENTER;
```

#### LSIDE.FN8 · WHEN-MOUSE-LEAVE

- Level: Item · Owner: `LSIDE.FN8` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_LEAVE

```plsql
TMPLT.MOUSE_LEAVE;
```

#### LSIDE.FN8 · WHEN-MOUSE-CLICK

- Level: Item · Owner: `LSIDE.FN8` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): MOUSE_CLICK
- Library / DB package calls: –

```plsql
MOUSE_CLICK;
```

#### LSIDE.FN9 · WHEN-MOUSE-ENTER

- Level: Item · Owner: `LSIDE.FN9` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_ENTER

```plsql
TMPLT.MOUSE_ENTER;
```

#### LSIDE.FN9 · WHEN-MOUSE-LEAVE

- Level: Item · Owner: `LSIDE.FN9` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_LEAVE

```plsql
TMPLT.MOUSE_LEAVE;
```

#### LSIDE.FN9 · WHEN-MOUSE-CLICK

- Level: Item · Owner: `LSIDE.FN9` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): MOUSE_CLICK
- Library / DB package calls: –

```plsql
MOUSE_CLICK;
```

#### LSIDE.FN10 · WHEN-MOUSE-ENTER

- Level: Item · Owner: `LSIDE.FN10` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_ENTER

```plsql
TMPLT.MOUSE_ENTER;
```

#### LSIDE.FN10 · WHEN-MOUSE-LEAVE

- Level: Item · Owner: `LSIDE.FN10` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_LEAVE

```plsql
TMPLT.MOUSE_LEAVE;
```

#### LSIDE.FN10 · WHEN-MOUSE-CLICK

- Level: Item · Owner: `LSIDE.FN10` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): MOUSE_CLICK
- Library / DB package calls: –

```plsql
MOUSE_CLICK;
```

#### LSIDE.FN11 · WHEN-MOUSE-ENTER

- Level: Item · Owner: `LSIDE.FN11` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_ENTER

```plsql
TMPLT.MOUSE_ENTER;
```

#### LSIDE.FN11 · WHEN-MOUSE-LEAVE

- Level: Item · Owner: `LSIDE.FN11` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_LEAVE

```plsql
TMPLT.MOUSE_LEAVE;
```

#### LSIDE.FN11 · WHEN-MOUSE-CLICK

- Level: Item · Owner: `LSIDE.FN11` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): MOUSE_CLICK
- Library / DB package calls: –

```plsql
MOUSE_CLICK;
```

#### LSIDE.FN12 · WHEN-MOUSE-ENTER

- Level: Item · Owner: `LSIDE.FN12` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_ENTER

```plsql
TMPLT.MOUSE_ENTER;
```

#### LSIDE.FN12 · WHEN-MOUSE-LEAVE

- Level: Item · Owner: `LSIDE.FN12` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_LEAVE

```plsql
TMPLT.MOUSE_LEAVE;
```

#### LSIDE.FN12 · WHEN-MOUSE-CLICK

- Level: Item · Owner: `LSIDE.FN12` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): MOUSE_CLICK
- Library / DB package calls: –

```plsql
MOUSE_CLICK;
```

#### LSIDE.FN13 · WHEN-MOUSE-ENTER

- Level: Item · Owner: `LSIDE.FN13` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_ENTER

```plsql
TMPLT.MOUSE_ENTER;
```

#### LSIDE.FN13 · WHEN-MOUSE-LEAVE

- Level: Item · Owner: `LSIDE.FN13` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_LEAVE

```plsql
TMPLT.MOUSE_LEAVE;
```

#### LSIDE.FN13 · WHEN-MOUSE-CLICK

- Level: Item · Owner: `LSIDE.FN13` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): MOUSE_CLICK
- Library / DB package calls: –

```plsql
MOUSE_CLICK;
```

#### LSIDE.FN14 · WHEN-MOUSE-ENTER

- Level: Item · Owner: `LSIDE.FN14` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_ENTER

```plsql
TMPLT.MOUSE_ENTER;
```

#### LSIDE.FN14 · WHEN-MOUSE-LEAVE

- Level: Item · Owner: `LSIDE.FN14` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_LEAVE

```plsql
TMPLT.MOUSE_LEAVE;
```

#### LSIDE.FN14 · WHEN-MOUSE-CLICK

- Level: Item · Owner: `LSIDE.FN14` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): MOUSE_CLICK
- Library / DB package calls: –

```plsql
MOUSE_CLICK;
```

#### LSIDE.FN15 · WHEN-MOUSE-ENTER

- Level: Item · Owner: `LSIDE.FN15` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_ENTER

```plsql
TMPLT.MOUSE_ENTER;
```

#### LSIDE.FN15 · WHEN-MOUSE-LEAVE

- Level: Item · Owner: `LSIDE.FN15` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_LEAVE

```plsql
TMPLT.MOUSE_LEAVE;
```

#### LSIDE.FN15 · WHEN-MOUSE-CLICK

- Level: Item · Owner: `LSIDE.FN15` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): MOUSE_CLICK
- Library / DB package calls: –

```plsql
MOUSE_CLICK;
```

#### LSIDE.FN16 · WHEN-MOUSE-ENTER

- Level: Item · Owner: `LSIDE.FN16` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_ENTER

```plsql
TMPLT.MOUSE_ENTER;
```

#### LSIDE.FN16 · WHEN-MOUSE-LEAVE

- Level: Item · Owner: `LSIDE.FN16` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_LEAVE

```plsql
TMPLT.MOUSE_LEAVE;
```

#### LSIDE.FN16 · WHEN-MOUSE-CLICK

- Level: Item · Owner: `LSIDE.FN16` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): MOUSE_CLICK
- Library / DB package calls: –

```plsql
MOUSE_CLICK;
```

#### LSIDE.FN17 · WHEN-MOUSE-ENTER

- Level: Item · Owner: `LSIDE.FN17` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_ENTER

```plsql
TMPLT.MOUSE_ENTER;
```

#### LSIDE.FN17 · WHEN-MOUSE-LEAVE

- Level: Item · Owner: `LSIDE.FN17` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_LEAVE

```plsql
TMPLT.MOUSE_LEAVE;
```

#### LSIDE.FN17 · WHEN-MOUSE-CLICK

- Level: Item · Owner: `LSIDE.FN17` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): MOUSE_CLICK
- Library / DB package calls: –

```plsql
MOUSE_CLICK;
```

#### LSIDE.FN18 · WHEN-MOUSE-ENTER

- Level: Item · Owner: `LSIDE.FN18` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_ENTER

```plsql
TMPLT.MOUSE_ENTER;
```

#### LSIDE.FN18 · WHEN-MOUSE-LEAVE

- Level: Item · Owner: `LSIDE.FN18` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_LEAVE

```plsql
TMPLT.MOUSE_LEAVE;
```

#### LSIDE.FN18 · WHEN-MOUSE-CLICK

- Level: Item · Owner: `LSIDE.FN18` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): MOUSE_CLICK
- Library / DB package calls: –

```plsql
MOUSE_CLICK;
```

#### LSIDE.FN19 · WHEN-MOUSE-ENTER

- Level: Item · Owner: `LSIDE.FN19` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_ENTER

```plsql
TMPLT.MOUSE_ENTER;
```

#### LSIDE.FN19 · WHEN-MOUSE-LEAVE

- Level: Item · Owner: `LSIDE.FN19` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_LEAVE

```plsql
TMPLT.MOUSE_LEAVE;
```

#### LSIDE.FN19 · WHEN-MOUSE-CLICK

- Level: Item · Owner: `LSIDE.FN19` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): MOUSE_CLICK
- Library / DB package calls: –

```plsql
MOUSE_CLICK;
```

#### LSIDE.FN20 · WHEN-MOUSE-ENTER

- Level: Item · Owner: `LSIDE.FN20` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_ENTER

```plsql
TMPLT.MOUSE_ENTER;
```

#### LSIDE.FN20 · WHEN-MOUSE-LEAVE

- Level: Item · Owner: `LSIDE.FN20` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_LEAVE

```plsql
TMPLT.MOUSE_LEAVE;
```

#### LSIDE.FN20 · WHEN-MOUSE-CLICK

- Level: Item · Owner: `LSIDE.FN20` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): MOUSE_CLICK
- Library / DB package calls: –

```plsql
MOUSE_CLICK;
```

#### LSIDE.FN21 · WHEN-MOUSE-ENTER

- Level: Item · Owner: `LSIDE.FN21` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_ENTER

```plsql
TMPLT.MOUSE_ENTER;
```

#### LSIDE.FN21 · WHEN-MOUSE-LEAVE

- Level: Item · Owner: `LSIDE.FN21` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_LEAVE

```plsql
TMPLT.MOUSE_LEAVE;
```

#### LSIDE.FN21 · WHEN-MOUSE-CLICK

- Level: Item · Owner: `LSIDE.FN21` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): MOUSE_CLICK
- Library / DB package calls: –

```plsql
MOUSE_CLICK;
```

#### LSIDE.FN22 · WHEN-MOUSE-ENTER

- Level: Item · Owner: `LSIDE.FN22` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_ENTER

```plsql
TMPLT.MOUSE_ENTER;
```

#### LSIDE.FN22 · WHEN-MOUSE-LEAVE

- Level: Item · Owner: `LSIDE.FN22` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_LEAVE

```plsql
TMPLT.MOUSE_LEAVE;
```

#### LSIDE.FN22 · WHEN-MOUSE-CLICK

- Level: Item · Owner: `LSIDE.FN22` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): MOUSE_CLICK
- Library / DB package calls: –

```plsql
MOUSE_CLICK;
```

#### LSIDE.FN23 · WHEN-MOUSE-ENTER

- Level: Item · Owner: `LSIDE.FN23` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_ENTER

```plsql
TMPLT.MOUSE_ENTER;
```

#### LSIDE.FN23 · WHEN-MOUSE-LEAVE

- Level: Item · Owner: `LSIDE.FN23` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_LEAVE

```plsql
TMPLT.MOUSE_LEAVE;
```

#### LSIDE.FN23 · WHEN-MOUSE-CLICK

- Level: Item · Owner: `LSIDE.FN23` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): MOUSE_CLICK
- Library / DB package calls: –

```plsql
MOUSE_CLICK;
```

#### LSIDE.FN24 · WHEN-MOUSE-ENTER

- Level: Item · Owner: `LSIDE.FN24` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_ENTER

```plsql
TMPLT.MOUSE_ENTER;
```

#### LSIDE.FN24 · WHEN-MOUSE-LEAVE

- Level: Item · Owner: `LSIDE.FN24` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_LEAVE

```plsql
TMPLT.MOUSE_LEAVE;
```

#### LSIDE.FN24 · WHEN-MOUSE-CLICK

- Level: Item · Owner: `LSIDE.FN24` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): MOUSE_CLICK
- Library / DB package calls: –

```plsql
MOUSE_CLICK;
```

#### LSIDE.FN25 · WHEN-MOUSE-ENTER

- Level: Item · Owner: `LSIDE.FN25` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_ENTER

```plsql
TMPLT.MOUSE_ENTER;
```

#### LSIDE.FN25 · WHEN-MOUSE-LEAVE

- Level: Item · Owner: `LSIDE.FN25` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_LEAVE

```plsql
TMPLT.MOUSE_LEAVE;
```

#### LSIDE.FN25 · WHEN-MOUSE-CLICK

- Level: Item · Owner: `LSIDE.FN25` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): MOUSE_CLICK
- Library / DB package calls: –

```plsql
MOUSE_CLICK;
```

#### TITLE.CGSO$CHAR_ARB_ED · KEY-LISTVAL

- Level: Item · Owner: `TITLE.CGSO$CHAR_ARB_ED` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: –

```plsql
NULL;
```

#### TITLE.CGSO$CHAR_ARB_DO_ENB_Y · KEY-LISTVAL

- Level: Item · Owner: `TITLE.CGSO$CHAR_ARB_DO_ENB_Y` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: –

```plsql
NULL;
```

#### TITLE.CGSO$CHAR_ARB_MLINE · KEY-LISTVAL

- Level: Item · Owner: `TITLE.CGSO$CHAR_ARB_MLINE` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: –

```plsql
NULL;
```

#### TITLE.CGSO$CHAR_ARB · KEY-LISTVAL

- Level: Item · Owner: `TITLE.CGSO$CHAR_ARB` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: –

```plsql
NULL;
```

#### TITLE.CGSO$CHAR_ARB_DO · KEY-LISTVAL

- Level: Item · Owner: `TITLE.CGSO$CHAR_ARB_DO` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: –

```plsql
NULL;
```

#### TITLE.SYSTEM_DATE · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `TITLE.SYSTEM_DATE` · Execution hierarchy: default (Override)
- Lines: 13 total / 12 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: HIJDATE.VALID_HIJ_DATE

```plsql
DECLARE
	HDATE DATE;
BEGIN
	IF :System.TRIGGER_ITEM = :System.CURSOR_ITEM THEN
		IF :System.Cursor_Value IS NOT NULL THEN
			HDATE := TO_DATE(:System.Cursor_Value);

			IF NOT HIJDATE.VALID_HIJ_DATE(HDATE) THEN
				RAISE FORM_TRIGGER_FAILURE;
			END IF;
		END IF;
	END IF;
END;
```

#### TOOLBAR.SAVE · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `TOOLBAR.SAVE` · Execution hierarchy: default (Override)
- Lines: 11 total / 9 active (non-blank, non-comment)
- Built-ins: BELL, COMMIT (DB)
- Program units (form): –
- Library / DB package calls: HIJDATE.CUR_HIJ_DATE

```plsql
DECLARE
	RET NUMBER;

BEGIN
   BELL;
   COMMIT;

 	:title.user_name   := :PARAMETER.P_USER_NAME;
  :title.SCREEN_NAME := :PARAMETER.P_MODULE_NAME;
	:title.SYSTEM_DATE := HIJDATE.Cur_Hij_Date;
end;
```

#### TOOLBAR.CLEAR_ALL · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `TOOLBAR.CLEAR_ALL` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: DO_KEY
- Program units (form): –
- Library / DB package calls: –

```plsql
	do_key('clear_BLOCK');
```

#### TOOLBAR.EXIT · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `TOOLBAR.EXIT` · Execution hierarchy: default (Override)
- Lines: 19 total / 15 active (non-blank, non-comment)
- Built-ins: EXIT_FORM, GET_ITEM_PROPERTY, RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: STR.DISPALERT

```plsql
DECLARE
	RET  VARCHAR2(10);
	PROP VARCHAR2(10);
	BEGIN
IF :GLOBAL.EXIT = 1 THEN
  RET := STR.DISPAlert('يجب إدخال جميع السيارات المحمولة','INFORMATION');
	 RAISE FORM_TRIGGER_FAILURE;

ELSIF :GLOBAL.EXIT = 2 THEN
 RET := STR.DISPAlert('يجب ادخال بنود للتعهد او حذف التعهد','INFORMATION');
  	  RAISE FORM_TRIGGER_FAILURE;

ELSIF :GLOBAL.EXIT = 0 THEN
 PROP := GET_ITEM_PROPERTY('SAVE',VISIBLE);

       EXIT_FORM(NO_VALIDATE);

END IF;
END;
```

#### TOOLBAR.EXIT1 · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `TOOLBAR.EXIT1` · Execution hierarchy: default (Override)
- Lines: 38 total / 35 active (non-blank, non-comment)
- Built-ins: EXIT_FORM, SET_FORM_PROPERTY, SET_ITEM_PROPERTY
- Program units (form): KEY_CONTROL
- Library / DB package calls: HIJDATE.CUR_HIJ_DATE, KEY_CONTROL.FOUND_KEY, TMPLT.ENB_DIS_FUN_BUT

```plsql
SET_ITEM_PROPERTY('SAVE',VISIBLE,PROPERTY_TRUE);
SET_ITEM_PROPERTY('EXIT',VISIBLE,PROPERTY_TRUE);
SET_ITEM_PROPERTY('CLEAR_ALL',VISIBLE,PROPERTY_TRUE);
SET_ITEM_PROPERTY('REMOVE',VISIBLE,PROPERTY_TRUE);
SET_ITEM_PROPERTY('LIST_VALUE',VISIBLE,PROPERTY_TRUE);
SET_ITEM_PROPERTY('HELP',VISIBLE,PROPERTY_TRUE);
SET_ITEM_PROPERTY('ENTER',VISIBLE,PROPERTY_TRUE);
SET_ITEM_PROPERTY('FUN_BUT',VISIBLE,PROPERTY_TRUE);
SET_ITEM_PROPERTY('EXIT1',VISIBLE,PROPERTY_FALSE);
SET_ITEM_PROPERTY('LAST_REC',VISIBLE,PROPERTY_FALSE);
SET_ITEM_PROPERTY('FIRST_REC',VISIBLE,PROPERTY_FALSE);
SET_ITEM_PROPERTY('RE_ENTER_QUERY',VISIBLE,PROPERTY_FALSE);
SET_ITEM_PROPERTY('PAGE_UP',VISIBLE,PROPERTY_FALSE);
SET_ITEM_PROPERTY('PAGE_DOWN',VISIBLE,PROPERTY_FALSE);
SET_ITEM_PROPERTY('EXECUTE',VISIBLE,PROPERTY_FALSE);
SET_ITEM_PROPERTY('SAVE',ENABLED,PROPERTY_TRUE);
SET_ITEM_PROPERTY('EXIT',ENABLED,PROPERTY_TRUE);
SET_ITEM_PROPERTY('CLEAR_ALL',ENABLED,PROPERTY_TRUE);
SET_ITEM_PROPERTY('REMOVE',ENABLED,PROPERTY_TRUE);
SET_ITEM_PROPERTY('LIST_VALUE',ENABLED,PROPERTY_TRUE);
SET_ITEM_PROPERTY('HELP',ENABLED,PROPERTY_TRUE);
SET_ITEM_PROPERTY('ENTER',ENABLED,PROPERTY_TRUE);
KEY_CONTROL.FOUND_KEY;
TMPLT.ENB_DIS_FUN_BUT;

IF (:SYSTEM.MODE = 'NORMAL' ) THEN

  	SET_FORM_PROPERTY(:SYSTEM.CURRENT_FORM , VALIDATION_UNIT , FORM_SCOPE);
  	SET_FORM_PROPERTY(:SYSTEM.CURRENT_FORM , VALIDATION_UNIT , DEFAULT_SCOPE);
  ELSE
  	EXIT_FORM(NO_VALIDATE);
  END IF;

begin
 	:title.user_name := :PARAMETER.P_USER_NAME;
	:title.SCREEN_NAME :=:PARAMETER.P_MODULE_NAME;
	:title.SYSTEM_DATE := HIJDATE.Cur_Hij_Date;
end;
```

#### TOOLBAR.ENTER · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `TOOLBAR.ENTER` · Execution hierarchy: default (Override)
- Lines: 26 total / 24 active (non-blank, non-comment)
- Built-ins: ENTER_QUERY, SET_ITEM_PROPERTY
- Program units (form): –
- Library / DB package calls: –

```plsql
SET_ITEM_PROPERTY('SAVE',VISIBLE,PROPERTY_FALSE);
SET_ITEM_PROPERTY('EXIT',VISIBLE,PROPERTY_FALSE);
SET_ITEM_PROPERTY('CLEAR_ALL',VISIBLE,PROPERTY_FALSE);
SET_ITEM_PROPERTY('REMOVE',VISIBLE,PROPERTY_FALSE);
SET_ITEM_PROPERTY('LIST_VALUE',VISIBLE,PROPERTY_FALSE);
SET_ITEM_PROPERTY('HELP',VISIBLE,PROPERTY_FALSE);
SET_ITEM_PROPERTY('ENTER',VISIBLE,PROPERTY_FALSE);
SET_ITEM_PROPERTY('FUN_BUT',VISIBLE,PROPERTY_FALSE);
SET_ITEM_PROPERTY('EXIT1',VISIBLE,PROPERTY_TRUE);
SET_ITEM_PROPERTY('LAST_REC',VISIBLE,PROPERTY_TRUE);
SET_ITEM_PROPERTY('RE_ENTER_QUERY',VISIBLE,PROPERTY_TRUE);
SET_ITEM_PROPERTY('FIRST_REC',VISIBLE,PROPERTY_TRUE);
SET_ITEM_PROPERTY('PAGE_UP',VISIBLE,PROPERTY_TRUE);
SET_ITEM_PROPERTY('PAGE_DOWN',VISIBLE,PROPERTY_TRUE);
SET_ITEM_PROPERTY('EXECUTE',VISIBLE,PROPERTY_TRUE);
SET_ITEM_PROPERTY('HELP',ENABLED,PROPERTY_FALSE);
SET_ITEM_PROPERTY('EXIT1',ENABLED,PROPERTY_TRUE);
SET_ITEM_PROPERTY('LAST_REC',ENABLED,PROPERTY_TRUE);
SET_ITEM_PROPERTY('FIRST_REC',ENABLED,PROPERTY_TRUE);
SET_ITEM_PROPERTY('RE_ENTER_QUERY',ENABLED,PROPERTY_TRUE);
SET_ITEM_PROPERTY('PAGE_UP',ENABLED,PROPERTY_TRUE);
SET_ITEM_PROPERTY('PAGE_DOWN',ENABLED,PROPERTY_TRUE);
SET_ITEM_PROPERTY('EXECUTE',ENABLED,PROPERTY_TRUE);


ENTER_QUERY ( NO_VALIDATE );
```

#### TOOLBAR.EXECUTE · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `TOOLBAR.EXECUTE` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: DO_KEY
- Program units (form): –
- Library / DB package calls: –

```plsql
do_key('Execute_query');
```

#### TOOLBAR.REMOVE · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `TOOLBAR.REMOVE` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: DO_KEY
- Program units (form): –
- Library / DB package calls: –

```plsql
do_key('Delete_record');
```

#### TOOLBAR.LIST_VALUE · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `TOOLBAR.LIST_VALUE` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: DO_KEY
- Program units (form): –
- Library / DB package calls: –

```plsql
do_key('LIST_VALUES');
```

#### TOOLBAR.HELP · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `TOOLBAR.HELP` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: DO_KEY
- Program units (form): –
- Library / DB package calls: –

```plsql
do_key('help');
```

#### TOOLBAR.LAST_REC · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `TOOLBAR.LAST_REC` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: DO_KEY
- Program units (form): –
- Library / DB package calls: –

```plsql
do_key('Next_Record');
```

#### TOOLBAR.RE_ENTER_QUERY · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `TOOLBAR.RE_ENTER_QUERY` · Execution hierarchy: default (Override)
- Lines: 6 total / 6 active (non-blank, non-comment)
- Built-ins: ENTER_QUERY
- Program units (form): –
- Library / DB package calls: HIJDATE.CUR_HIJ_DATE

```plsql
ENTER_QUERY ( NO_VALIDATE );
begin
 	:title.user_name := :PARAMETER.P_USER_NAME;
	:title.SCREEN_NAME :=:PARAMETER.P_MODULE_NAME;
	:title.SYSTEM_DATE := HIJDATE.Cur_Hij_Date;
end;
```

#### TOOLBAR.FIRST_REC · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `TOOLBAR.FIRST_REC` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: DO_KEY
- Program units (form): –
- Library / DB package calls: –

```plsql
do_key('Previous_Record');
```

#### TOOLBAR.PAGE_UP · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `TOOLBAR.PAGE_UP` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: DO_KEY
- Program units (form): –
- Library / DB package calls: –

```plsql
 do_key('Scroll_Up');
```

#### TOOLBAR.PAGE_DOWN · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `TOOLBAR.PAGE_DOWN` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: DO_KEY
- Program units (form): –
- Library / DB package calls: –

```plsql
  do_key('Scroll_Down');
```

#### TOOLBAR.FUN_BUT · WHEN-MOUSE-UP

- Level: Item · Owner: `TOOLBAR.FUN_BUT` · Execution hierarchy: default (Override)
- Lines: 15 total / 12 active (non-blank, non-comment)
- Built-ins: COPY, GET_VIEW_PROPERTY, GO_ITEM, NAME_IN, SET_VIEW_PROPERTY
- Program units (form): –
- Library / DB package calls: TMPLT.POPULATE_FUNCTIONS

```plsql
DECLARE
	vis varchar2(200);
BEGIN

	vis :=  GET_VIEW_PROPERTY('LSIDE', visible);

	if vis = 'TRUE' then
		SET_VIEW_PROPERTY('LSIDE', visible, property_false);
		GO_ITEM(NAME_IN('PARAMETER.P_CURRENT_ITEM'));
		COPY('', 'PARAMETER.P_CURRENT_ITEM');
	else
		TMPLT.Populate_Functions ;
	end if;

END;
```

#### TOOLBAR.FUN_BUT · WHEN-MOUSE-DOWN

- Level: Item · Owner: `TOOLBAR.FUN_BUT` · Execution hierarchy: default (Override)
- Lines: 13 total / 10 active (non-blank, non-comment)
- Built-ins: COPY, GET_VIEW_PROPERTY, GO_ITEM, NAME_IN
- Program units (form): ADJ_FUNS
- Library / DB package calls: –

```plsql
DECLARE
	vis varchar2(200);
BEGIN

	vis :=  GET_VIEW_PROPERTY('LSIDE', visible);

	IF vis = 'FALSE' THEN
		COPY(NAME_IN('SYSTEM.CURSOR_ITEM'), 'PARAMETER.P_CURRENT_ITEM');
    ADJ_FUNS;
		GO_ITEM('DUMMY');
	END IF;

END;
```

#### SEA_RPT_TYPES.RPT_TYPE_CD · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `SEA_RPT_TYPES.RPT_TYPE_CD` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 14 total / 12 active (non-blank, non-comment)
- Built-ins: NAME_IN
- Program units (form): CGUV$CHK_SRT_PK
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE

```plsql
/* CGUV$CHK_KEYS_ON_VAL_FLD */
/* Check item value against unique or primary key */
BEGIN
  IF (name_in('SEA_RPT_TYPES.RPT_TYPE_CD') IS NOT NULL) THEN
  CGUV$CHK_SRT_PK(
    :SEA_RPT_TYPES.RPT_TYPE_CD);  /* IN : Item value                                                                                                                                                                                        */
  Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'رمز النوع' ), 'E', 'OFG', 6);
  Des$Form_errors.RAISE_FAILURE;
  END IF;
EXCEPTION
  WHEN NO_DATA_FOUND THEN NULL;
  WHEN OTHERS THEN
    CGTE$OTHER_EXCEPTIONS;
END;
```

#### SEA_RPT_TYPES.RPT_TYPE_DESC · KEY-LISTVAL

- Level: Item · Owner: `SEA_RPT_TYPES.RPT_TYPE_DESC` · Execution hierarchy: default (Override)
- Lines: 34 total / 32 active (non-blank, non-comment)
- Built-ins: GET_BLOCK_PROPERTY, GET_ITEM_PROPERTY, GET_RECORD_PROPERTY, RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
DECLARE
	V_DISP_LOV BOOLEAN := FALSE;
BEGIN
IF :SYSTEM.MODE <> 'ENTER-QUERY' THEN
	IF Get_Record_Property(:SYSTEM.CURSOR_RECORD,:SYSTEM.CURSOR_BLOCK,STATUS) IN ('NEW', 'INSERT') THEN
		IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, INSERT_ALLOWED) = 'TRUE' THEN
				IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, ENABLED) = 'TRUE' THEN
					IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, INSERT_ALLOWED) = 'TRUE' THEN
								V_DISP_LOV := TRUE;
					END IF;
				END IF;
		END IF;
	ELSE
		IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, UPDATE_ALLOWED) = 'TRUE'	THEN
				IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, ENABLED) = 'TRUE' THEN
					IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, UPDATE_ALLOWED) = 'TRUE' THEN
								V_DISP_LOV := TRUE;
					END IF;
				END IF;
		END IF;
	END IF;
ELSE
	IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, QUERY_ALLOWED) = 'TRUE' THEN
		IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, QUERYABLE) = 'TRUE' THEN
					V_DISP_LOV := TRUE;
		END IF;
	END IF;
END IF;
IF NOT V_DISP_LOV THEN
	RAISE FORM_TRIGGER_FAILURE;
END IF;

END;
```

## 7. LOVs & Record Groups

| LOV | Title | Record group | Return items (column → item) | Attached to items | Validate from list | Auto-display |
|---|---|---|---|---|---|---|

### 7.1 Record groups


## 8. Canvases & Windows

| Canvas | Type | Window | Size (W×H) | Viewport | Tab pages | Items shown | Subclassed from |
|---|---|---|---|---|---|---|---|
| LSIDE | Stacked | CGSO$WINDOW_1 | 2500×4876 | 2500×4865 | – | 0: – | : |
| TITLE | Horizontal Toolbar | CGSO$WINDOW_1 | 8344×427 | 8406×542 | – | 3: SCREEN_NAME, USER_NAME, SYSTEM_DATE | : |
| TOOLBAR | Stacked | CGSO$WINDOW_1 | 8365×292 | 8385×292 | – | 16: DUMMY, SAVE, CLEAR_ALL, EXIT, EXIT1, ENTER, EXECUTE, REMOVE, LIST_VALUE, HELP, LAST_REC, RE_ENTER_QUERY, FIRST_REC, PAGE_UP, PAGE_DOWN, FUN_BUT | : |
| CG$PAGE_1 | Content (default) / OLB | CGSO$WINDOW_1 | 8400×9000 | 0×9000 | – | 3: RPT_TYPE_CD, RPT_TYPE_DESC, RPT_STATUS | cic_olb.olb:CGSO$CANVAS |

| Window | Modal | Title | Size | Subclassed from |
|---|---|---|---|---|
| CGSO$WINDOW_1 | default/OLB | بسم الله الرحمن الرحيم | default/OLB | cic_olb.olb:CGSO$WINDOW_1 |

Graphics objects on canvases (boilerplate, from XML):

| Canvas | Name | Type | Subclassed from |
|---|---|---|---|
| TITLE | RECT9 | Rectangle | – |
| TITLE | RECT10 | Rectangle | – |
| CG$PAGE_1 | CG_BOILERPLATE_GROUP | Group | – |
| CG$PAGE_1 | CG_RECT_1 | not in XML (OLB sub-object) | CIC_OLB.olb:CG_RECT |


## 9. Program Units

| # | Name | Type | Lines (total / active) | Called by | Uses built-ins | Calls (form PUs) | Library / DB calls |
|---|---|---|---|---|---|---|---|
| 1 | CHECK_TIMEOUT | Function | 24 / 22 | FORM.WHEN-NEW-FORM-INSTANCE | TEXT_IO | – | – |
| 2 | KEY_CONTROL | Package Body | 74 / 65 | FORM.KEY-EXIT, FORM.PRE-FORM, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED | SET_ITEM_PROPERTY | – | – |
| 3 | KEY_CONTROL | Package Spec | 4 / 4 | FORM.KEY-EXIT, FORM.PRE-FORM, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED | – | – | – |
| 4 | MOUSE_CLICK | Procedure | 10 / 7 | LSIDE.FN1.WHEN-MOUSE-CLICK, LSIDE.FN10.WHEN-MOUSE-CLICK, LSIDE.FN11.WHEN-MOUSE-CLICK, LSIDE.FN12.WHEN-MOUSE-CLICK, LSIDE.FN13.WHEN-MOUSE-CLICK, LSIDE.FN14.WHEN-MOUSE-CLICK, LSIDE.FN15.WHEN-MOUSE-CLICK, LSIDE.FN16.WHEN-MOUSE-CLICK, LSIDE.FN17.WHEN-MOUSE-CLICK, LSIDE.FN18.WHEN-MOUSE-CLICK, LSIDE.FN19.WHEN-MOUSE-CLICK, LSIDE.FN2.WHEN-MOUSE-CLICK, LSIDE.FN20.WHEN-MOUSE-CLICK, LSIDE.FN21.WHEN-MOUSE-CLICK, LSIDE.FN22.WHEN-MOUSE-CLICK, LSIDE.FN23.WHEN-MOUSE-CLICK, LSIDE.FN24.WHEN-MOUSE-CLICK, LSIDE.FN25.WHEN-MOUSE-CLICK, LSIDE.FN3.WHEN-MOUSE-CLICK, LSIDE.FN4.WHEN-MOUSE-CLICK, LSIDE.FN5.WHEN-MOUSE-CLICK, LSIDE.FN6.WHEN-MOUSE-CLICK, LSIDE.FN7.WHEN-MOUSE-CLICK, LSIDE.FN8.WHEN-MOUSE-CLICK, LSIDE.FN9.WHEN-MOUSE-CLICK | COPY, GO_ITEM, NAME_IN, SET_ITEM_PROPERTY | EXECUTE_FUNCTION | – |
| 5 | TOGGEL_WND | Procedure | 23 / 19 | FORM.WHEN-NEW-FORM-INSTANCE | GET_WINDOW_PROPERTY | – | SEC_DLL.TOGGLEWNDCAPTION, WIN_API_UTILITY.GET_ACTIVE_WINDOW |
| 6 | PRINT_REPORT | Procedure | 118 / 105 | not referenced in XML code | ADD_PARAMETER, CALL_FORM, DEFAULT_VALUE | – | ADJ_PRN.ADJ_REPORT_PRINTER, REP.RUN_PRODUCT, STR.DISPALERT, TMPLT.FUN_ITEMS |
| 7 | EXECUTE_FUNCTION | Procedure | 159 / 142 | PU MOUSE_CLICK, TOOLBAR.KEY-NEXT-ITEM | ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DEFAULT_VALUE, DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, ID_NULL, NAME_IN, SET_VIEW_PROPERTY, RAISE FORM_TRIGGER_FAILURE | EXEC_FUNS | ADJ_PRN.ADJ_REPORT_PRINTER, REP.RUN_PRODUCT, STR.DISPALERT, TMPLT.FUN_ITEMS |
| 8 | TERMINATE_FUN | Procedure | 10 / 10 | not referenced in XML code | DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, ID_NULL, RAISE FORM_TRIGGER_FAILURE | – | – |
| 9 | CG$WHEN_NEW_FORM_INSTANCE | Procedure | 12 / 9 | FORM.KEY-CLRFRM, FORM.WHEN-NEW-FORM-INSTANCE | – | CGDV$POPULATE_DYNAMIC_LISTS | CGTE$OTHER_EXCEPTIONS |
| 10 | CGDV$POPULATE_DYNAMIC_LISTS | Procedure | 16 / 13 | PU CG$WHEN_NEW_FORM_INSTANCE | CREATE_GROUP_FROM_QUERY, DELETE_GROUP, POPULATE_GROUP, POPULATE_LIST | – | – |
| 11 | CGUV$CHK_SRT_PK | Procedure | 23 / 20 | SEA_RPT_TYPES.RPT_TYPE_CD.WHEN-VALIDATE-ITEM | – | – | CG$DUMMY |
| 12 | CGRI$CHK_SEA_RPT_TYPES | Procedure | 27 / 22 | SEA_RPT_TYPES.KEY-DELREC | – | – | CG$DUMMY, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE |
| 13 | CGTE$CHECK_CONSTRAINT_VIO | Function | 35 / 27 | SEA_RPT_TYPES.ON-ERROR | – | – | CGTE$STRIP_CONSTRAINT, CGTE$STRIP_FIRST_ERROR, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH |
| 14 | EXEC_FUNS | Procedure | 4 / 4 | PU EXECUTE_FUNCTION | – | – | – |
| 15 | ADJ_FUNS | Procedure | 4 / 4 | FORM.KEY-F9, TOOLBAR.FUN_BUT.WHEN-MOUSE-DOWN | – | – | – |

### PU CHECK_TIMEOUT (Function, 24 lines)

```plsql
FUNCTION CHECK_TIMEOUT RETURN BOOLEAN IS
	HFILE	      TEXT_IO.FILE_TYPE;
	V_FILENAME  VARCHAR2(2000);
BEGIN
	BEGIN
		SELECT VAR_VALUE
		INTO V_FILENAME
		FROM SC_PORT_SETTING
		WHERE SYSOBJ_ID = 999
		AND VAR_NAME = 'NO_TIMEOUT_FILENAME'
		;
	EXCEPTION
	WHEN NO_DATA_FOUND THEN
		RETURN TRUE;
	END;

	HFILE := TEXT_IO.FOPEN(V_FILENAME, 'R');
	TEXT_IO.FCLOSE(HFILE);
	RETURN(FALSE);

EXCEPTION
  WHEN OTHERS THEN
  	RETURN(TRUE);
END;
```

### PU KEY_CONTROL (Package Body, 74 lines)

```plsql
PACKAGE BODY KEY_CONTROL IS
PROCEDURE FOUND_KEY IS
BEGIN

:GLOBAL.V_INSERT  :=1;
:GLOBAL.V_UPDATE  :=1;
:GLOBAL.V_DELETE  :=1;
	DECLARE
			FLAG1 NUMBER    := 0;
	V_UPDATE NUMBER := 0;
	V_DELETE NUMBER := 0;
	V_INSERT NUMBER := 0;
	CURSOR C_FK(VROLE VARCHAR2) IS
	SELECT  RL_SYS_UPDATE,RL_SYS_INSERT,RL_SYS_DELETE
  FROM SC_SYSOBJ_ROLE_PRIVS
  WHERE SYSOBJ_ID =:PARAMETER.P_MODULE_ID
  AND ROLE_ID = VROLE
  AND SYS_TYPE IN (5,6);

Cursor c_roles is
	SELECT DISTINCT  ROLE_ID
	FROM sc_user_roles
	WHERE USER_ID = :PARAMETER.P_USER_ID
	AND PORT_CD = :PARAMETER.P_CURR_PORT_CD
	AND ur_active = 1
	UNION
	SELECT ROLE_ID FROM SC_GROUP_ROLES
	WHERE GROUP_ID = :PARAMETER.P_GROUP_CD
	AND gr_active = 1;
	 vc varchar2(2000) ;
	 vrol_password  varchar2(200) ;
   V_ROLE VARCHAR2(2000);

	BEGIN
		FOR J in c_roles
		LOOP
			FOR I IN C_FK(J.ROLE_ID)
			LOOP
			FLAG1 :=1;
				IF 	I.RL_SYS_INSERT =1 THEN V_INSERT := 1 ; END IF;
        IF 	I.RL_SYS_DELETE =1 THEN V_DELETE := 1 ; END IF;
				IF 	I.RL_SYS_UPDATE =1 THEN V_UPDATE := 1 ; END IF;

			END LOOP;


		END LOOP;
		IF FLAG1 =1 THEN
	IF 	V_INSERT =0
	THEN :GLOBAL.V_INSERT :=0;
END IF;
IF  V_UPDATE =0
THEN :GLOBAL.V_UPDATE :=0;
END IF;
IF 	V_DELETE	=0
THEN :GLOBAL.V_DELETE :=0;
END IF;
END IF;
	END;
	FK_DISPLAY;
END;



PROCEDURE FK_DISPLAY  IS
BEGIN
IF	:GLOBAL.V_INSERT =0 AND :GLOBAL.V_UPDATE =0 THEN
	SET_ITEM_PROPERTY('TOOLBAR.SAVE',ENABLED,PROPERTY_FALSE);
END IF;
IF 	:GLOBAL.V_DELETE =0 THEN
	SET_ITEM_PROPERTY('TOOLBAR.REMOVE',ENABLED,PROPERTY_FALSE);
END IF;
END;
END;
```

### PU KEY_CONTROL (Package Spec, 4 lines)

```plsql
PACKAGE KEY_CONTROL IS
  PROCEDURE FOUND_KEY ;
  PROCEDURE FK_DISPLAY ;
END;
```

### PU MOUSE_CLICK (Procedure, 10 lines)

```plsql
------------------------------------------------------------------------------
	PROCEDURE MOUSE_CLICK IS
------------------------------------------------------------------------------
	BEGIN
		Set_Item_Property(NAME_IN('SYSTEM.TRIGGER_ITEM'), VISUAL_ATTRIBUTE, 'STD_NORMAL_FUNCTION');
		Execute_Function(NAME_IN('SYSTEM.TRIGGER_ITEM'));
		GO_ITEM(NAME_IN('PARAMETER.P_CURRENT_ITEM'));
		COPY ('', 'PARAMETER.P_CURRENT_ITEM');

	END MOUSE_CLICK ;
```

### PU TOGGEL_WND (Procedure, 23 lines)

```plsql
PROCEDURE TOGGEL_WND IS
BEGIN
DECLARE
	RET 		PLS_INTEGER;
	WND 		PLS_INTEGER;
	WND_TXT VARCHAR2(100);
BEGIN
	WND_TXT := GET_WINDOW_PROPERTY('CGSO$WINDOW_1', WINDOW_HANDLE);
	WND     := TO_NUMBER(WND_TXT);
	RET     := SEC_DLL.ToggleWndCaption(WND);
END;



  DECLARE
	RET 		PLS_INTEGER;
	WND 		PLS_INTEGER;
BEGIN
	WND     := WIN_API_UTILITY.GET_ACTIVE_WINDOW();
	RET     := SEC_DLL.ToggleWndCaption(WND);
END;

END;
```

### PU PRINT_REPORT (Procedure, 118 lines)

```plsql
------------------------------------------------------------------------------
	PROCEDURE PRINT_REPORT(FN In VARCHAR2, PL_ID PARAMLIST, V_REP_FRM_FLG NUMBER, V_REP_PRNT_FLG NUMBER) IS
------------------------------------------------------------------------------
	FOUND_CD BOOLEAN := FALSE;
	ROW_COUNT NUMBER := 1;


	V_MOD_ID NUMBER;
	V_MSG VARCHAR2(500);
	V_PATH VARCHAR2(200);
	V_CALLED_FORM VARCHAR2(200);
	V_MOD_NAME VARCHAR2(200);
	V_SEQ_NO NUMBER;
	V_SYS_TYPE	NUMBER;
	V_FILE_NAME VARCHAR2(200);

	cursor c_modudle_parameter(p_mid 	NUMBER)
	is select VAR_NAME ,VAR_VALUE
	from sc_port_setting
	where sysobj_id = p_mid;

	BEGIN
	  IF FN IS NOT NULL THEN
	  	WHILE ROW_COUNT <= TMPLT.FUN_ITEMS_COUNT AND NOT FOUND_CD LOOP
	  		IF TMPLT.FUN_ITEMS(ROW_COUNT).CD LIKE FN THEN
	  			FOUND_CD := TRUE;
	  		ELSE
		  		ROW_COUNT := ROW_COUNT + 1;
	  		END IF;
	  	END LOOP;

	  	IF FOUND_CD THEN
					IF TMPLT.FUN_ITEMS(ROW_COUNT).MID IS NOT NULL THEN
							BEGIN
						  	SELECT SYS_OS_FILE_NAME, SYS_ANAME, SYS_TYPE, SEQ_NO
					  		INTO V_FILE_NAME, V_MOD_NAME, V_SYS_TYPE, V_SEQ_NO
					  		FROM sc_system_objects
					  		WHERE SYS_TYPE = 6
					  		AND SYS_STATUS = 1
					  		AND SYSOBJ_ID = TMPLT.FUN_ITEMS(ROW_COUNT).MID;
							EXCEPTION
									WHEN NO_DATA_FOUND THEN
					  			STR.DISPALERT('الشاشة المطلوبة غير معرفة داخل نظام الأمن' ,'ERROR');
							END;

							IF V_FILE_NAME IS NOT NULL THEN
					      ADD_PARAMETER(pl_id ,'P_USER_ID',TEXT_PARAMETER,:PARAMETER.P_USER_ID);
					      ADD_PARAMETER(pl_id ,'P_USER_NAME',TEXT_PARAMETER,:PARAMETER.P_USER_NAME);
					      ADD_PARAMETER(pl_id ,'P_WS_ID',TEXT_PARAMETER,:PARAMETER.P_WS_ID);
					      ADD_PARAMETER(pl_id ,'P_CURR_PORT_CD',TEXT_PARAMETER,:PARAMETER.P_CURR_PORT_CD);
					      ADD_PARAMETER(pl_id ,'P_PORT_TYPE',TEXT_PARAMETER,:PARAMETER.P_PORT_TYPE);
							  Add_Parameter(pl_id ,'P_GROUP_CD', TEXT_PARAMETER,:PARAMETER.P_GROUP_CD);
							  Add_Parameter(pl_id ,'P_USER_TYPE', TEXT_PARAMETER, :PARAMETER.P_USER_TYPE);
							  Add_Parameter(pl_id ,'P_JOB_ID', TEXT_PARAMETER, :PARAMETER.P_JOB_ID);
							  Add_Parameter(pl_id, 'P_CLASS_CD', TEXT_PARAMETER, :PARAMETER.P_CLASS_CD);
					      ADD_PARAMETER(pl_id ,'P_MODULE_ID',TEXT_PARAMETER,TMPLT.FUN_ITEMS(ROW_COUNT).MID);
					      ADD_PARAMETER(pl_id ,'P_MODULE_NAME',TEXT_PARAMETER,V_MOD_NAME);
						    ADD_PARAMETER(pl_id,'P_BRKR_PORT_CD' ,TEXT_PARAMETER,:PARAMETER.P_BRKR_PORT_CD);
		     				ADD_PARAMETER(pl_id,'P_SHPG_AGNT_NBR',TEXT_PARAMETER,:PARAMETER.P_SHPG_AGNT_NBR);
		     				ADD_PARAMETER(pl_id,'P_BRKR_NBR'      ,TEXT_PARAMETER,:PARAMETER.P_BRKR_NBR);
		     				ADD_PARAMETER(pl_id,'P_LIC_TYPE'     ,TEXT_PARAMETER,:PARAMETER.P_LIC_TYPE);
		     				ADD_PARAMETER(pl_id,'P_BANK_CD'      ,TEXT_PARAMETER,:PARAMETER.P_BANK_CD);
		     				ADD_PARAMETER(pl_id,'P_BANK_BRNCH_CD',TEXT_PARAMETER,:PARAMETER.P_BANK_BRNCH_CD);

								DEFAULT_VALUE('0', 'GLOBAL.SYSTEM_OBJ');
	     					ADD_PARAMETER(pl_id,'P_SYS_ID',TEXT_PARAMETER,:GLOBAL.SYSTEM_OBJ);
	     					ADD_PARAMETER(pl_id,'P_REP_NO',TEXT_PARAMETER,V_SEQ_NO);

						    for i in c_modudle_parameter(TMPLT.FUN_ITEMS(ROW_COUNT).MID)
				  			loop
				  				ADD_PARAMETER(pl_id ,i.VAR_NAME,TEXT_PARAMETER,i.VAR_VALUE);
				  			end loop;

								V_CALLED_FORM := TMPLT.FUN_ITEMS(ROW_COUNT).PATH;
								IF SUBSTR(V_CALLED_FORM, LENGTH(V_CALLED_FORM), 1) <> '\' THEN
								  		V_CALLED_FORM := V_CALLED_FORM||'\';
								END IF;


								V_CALLED_FORM := V_CALLED_FORM||V_FILE_NAME;
					      IF V_REP_FRM_FLG = 1 THEN
									CALL_FORM(V_CALLED_FORM,
								          no_hide,
								          no_replace,
								          no_query_only,
								          pl_id);
								ELSIF V_REP_PRNT_FLG = 1 THEN
	      					ADD_PARAMETER(pl_id,'DESTYPE',TEXT_PARAMETER,'PRINTER');
	      					Add_Parameter(pl_id,'PARAMFORM',TEXT_PARAMETER,'NO');
	      					ADD_PARAMETER(pl_id,'ORACLE_SHUTDOWN',TEXT_PARAMETER,'YES');
 									IF ADJ_PRN.ADJ_REPORT_PRINTER(TMPLT.FUN_ITEMS(ROW_COUNT).MID, V_MSG) = TRUE THEN
										REP.Run_Product(REPORTS,V_CALLED_FORM,SYNCHRONOUS,BATCH,FILESYSTEM,pl_id,NULL);
 									ELSIF V_MSG IS NOT NULL THEN
 										STR.DISPALERT(V_MSG, 'ERROR');
 									ELSE
 										STR.DISPALERT('لا يمكن ضبط الطابعة للتقرير', 'ERROR');
 									END IF;
								ELSE
	      					Add_Parameter(pl_id,'PARAMFORM',TEXT_PARAMETER,'NO');
	      					ADD_PARAMETER(pl_id,'ORACLE_SHUTDOWN',TEXT_PARAMETER,'YES');
	      					ADD_PARAMETER(pl_id,'MAXIMIZE',TEXT_PARAMETER,'YES');
 									IF ADJ_PRN.ADJ_REPORT_PRINTER(TMPLT.FUN_ITEMS(ROW_COUNT).MID, V_MSG) = TRUE THEN
										REP.Run_Product(REPORTS,V_CALLED_FORM,SYNCHRONOUS,RUNTIME,FILESYSTEM,pl_id,NULL);
 									ELSIF V_MSG IS NOT NULL THEN
 										STR.DISPALERT(V_MSG, 'ERROR');
 									ELSE
 										STR.DISPALERT('لا يمكن ضبط الطابعة للتقرير', 'ERROR');
 									END IF;
	     					END IF;
						  ELSE
				  			STR.DISPALERT('مسار ملف التقرير غير معرفة داخل نظام الأمن' ,'ERROR');
						  END IF;
				ELSE
				  			STR.DISPALERT('ملف التقرير غير معرف داخل نظام الأمن' ,'ERROR');
				END IF;
	  	END IF;
	  END IF;
	END PRINT_REPORT;
```

### PU EXECUTE_FUNCTION (Procedure, 159 lines)

```plsql
------------------------------------------------------------------------------
	PROCEDURE Execute_Function(FN In VARCHAR2) IS
------------------------------------------------------------------------------
	FOUND_CD BOOLEAN := FALSE;
	ROW_COUNT NUMBER := 1;
	CD_TITLE VARCHAR2(200);
	RET NUMBER;
	V_MSG VARCHAR2(2000);

	V_MOD_ID NUMBER;
	V_PATH VARCHAR2(200);
	pl_id   ParamList;
	V_CALLED_FORM VARCHAR2(200);
	V_MOD_NAME VARCHAR2(200);
	V_SEQ_NO NUMBER;
	V_SYS_TYPE	NUMBER;
	V_FILE_NAME VARCHAR2(200);

	cursor c_modudle_parameter(p_mid 	NUMBER)
	is select VAR_NAME ,VAR_VALUE
	from sc_port_setting
	where sysobj_id = p_mid;

	BEGIN
	  IF FN IS NOT NULL THEN
			SET_VIEW_PROPERTY('LSIDE', VISIBLE, PROPERTY_FALSE);
			CD_TITLE := NAME_IN(FN);

	  	WHILE ROW_COUNT <= TMPLT.FUN_ITEMS_COUNT AND NOT FOUND_CD LOOP
	  		IF TMPLT.FUN_ITEMS(ROW_COUNT).TITLE LIKE CD_TITLE AND TMPLT.FUN_ITEMS(ROW_COUNT).ACT = 1 THEN
	  			FOUND_CD := TRUE;
	  		ELSE
		  		ROW_COUNT := ROW_COUNT + 1;
	  		END IF;

	  	END LOOP;

	  	IF FOUND_CD THEN
					IF TMPLT.FUN_ITEMS(ROW_COUNT).MID IS NOT NULL THEN
							BEGIN
						  	SELECT SYS_OS_FILE_NAME, SYS_ANAME, SYS_TYPE, SEQ_NO
					  		INTO V_FILE_NAME, V_MOD_NAME, V_SYS_TYPE, V_SEQ_NO
					  		FROM sc_system_objects
					  		WHERE SYS_TYPE IN (5,6)
					  		AND SYS_STATUS = 1
					  		AND SYSOBJ_ID = TMPLT.FUN_ITEMS(ROW_COUNT).MID;
							EXCEPTION
									WHEN NO_DATA_FOUND THEN
					  			STR.DISPALERT('الشاشة المطلوبة غير معرفة داخل نظام الأمن او انها غير فعالة' ,'ERROR');
							END;

							IF V_FILE_NAME IS NOT NULL THEN
						   pl_id := Get_Parameter_List('TMPLT_MOD_CALL');
						   IF Id_Null(pl_id) THEN
						     pl_id := Create_Parameter_List('TMPLT_MOD_CALL');
						     IF Id_Null(pl_id) THEN
						       ret := Str.Dispalert('Error creating parameter list TMPLT_MOD_CALL IN TEMPLATE ', 'SYSTEM_ERROR');
						       RAISE Form_Trigger_Failure;
						     END IF;

					      ADD_PARAMETER(pl_id ,'P_USER_ID',TEXT_PARAMETER,:PARAMETER.P_USER_ID);
					      ADD_PARAMETER(pl_id ,'P_USER_NAME',TEXT_PARAMETER,:PARAMETER.P_USER_NAME);
					      ADD_PARAMETER(pl_id ,'P_WS_ID',TEXT_PARAMETER,:PARAMETER.P_WS_ID);
					      ADD_PARAMETER(pl_id ,'P_CURR_PORT_CD',TEXT_PARAMETER,:PARAMETER.P_CURR_PORT_CD);
					      ADD_PARAMETER(pl_id ,'P_PORT_TYPE',TEXT_PARAMETER,:PARAMETER.P_PORT_TYPE);
							  Add_Parameter(pl_id ,'P_GROUP_CD', TEXT_PARAMETER,:PARAMETER.P_GROUP_CD);
							  Add_Parameter(pl_id ,'P_USER_TYPE', TEXT_PARAMETER, :PARAMETER.P_USER_TYPE);
							  Add_Parameter(pl_id ,'P_JOB_ID', TEXT_PARAMETER, :PARAMETER.P_JOB_ID);
							  Add_Parameter(pl_id, 'P_CLASS_CD', TEXT_PARAMETER, :PARAMETER.P_CLASS_CD);
					      ADD_PARAMETER(pl_id ,'P_MODULE_ID',TEXT_PARAMETER,TMPLT.FUN_ITEMS(ROW_COUNT).MID);
					      ADD_PARAMETER(pl_id ,'P_MODULE_NAME',TEXT_PARAMETER,V_MOD_NAME);
						    ADD_PARAMETER(pl_id,'P_BRKR_PORT_CD' ,TEXT_PARAMETER,:PARAMETER.P_BRKR_PORT_CD);
		     				ADD_PARAMETER(pl_id,'P_SHPG_AGNT_NBR',TEXT_PARAMETER,:PARAMETER.P_SHPG_AGNT_NBR);
		     				ADD_PARAMETER(pl_id,'P_BRKR_NBR'      ,TEXT_PARAMETER,:PARAMETER.P_BRKR_NBR);
		     				ADD_PARAMETER(pl_id,'P_LIC_TYPE'     ,TEXT_PARAMETER,:PARAMETER.P_LIC_TYPE);
		     				ADD_PARAMETER(pl_id,'P_BANK_CD'      ,TEXT_PARAMETER,:PARAMETER.P_BANK_CD);
		     				ADD_PARAMETER(pl_id,'P_BANK_BRNCH_CD',TEXT_PARAMETER,:PARAMETER.P_BANK_BRNCH_CD);
						    for i in c_modudle_parameter(TMPLT.FUN_ITEMS(ROW_COUNT).MID)
				  			loop
				  				ADD_PARAMETER(pl_id ,i.VAR_NAME,TEXT_PARAMETER,i.VAR_VALUE);
				  			end loop;

								EXEC_FUNS(TMPLT.FUN_ITEMS(ROW_COUNT).CD);
						    pl_id := Get_Parameter_List('TMPLT_MOD_CALL');
					   		IF NOT Id_Null(pl_id) THEN
								  	V_CALLED_FORM := TMPLT.FUN_ITEMS(ROW_COUNT).PATH;
								  	IF SUBSTR(V_CALLED_FORM, LENGTH(V_CALLED_FORM), 1) <> '\' THEN
								  		V_CALLED_FORM := V_CALLED_FORM||'\';
								  	END IF;


								  	V_CALLED_FORM := V_CALLED_FORM||V_FILE_NAME;
										IF V_SYS_TYPE = 5 THEN
											  CALL_FORM(V_CALLED_FORM,
										              no_hide,
										              no_replace,
										              no_query_only,
										              pl_id);
										ELSE
												DEFAULT_VALUE('0', 'GLOBAL.SYSTEM_OBJ');
						     				ADD_PARAMETER(pl_id,'P_SYS_ID',TEXT_PARAMETER,:GLOBAL.SYSTEM_OBJ);
	  	   								ADD_PARAMETER(pl_id,'P_REP_NO',TEXT_PARAMETER,V_SEQ_NO);

									     IF TMPLT.FUN_ITEMS(ROW_COUNT).FORM_FLAG = 1 THEN
												  CALL_FORM(V_CALLED_FORM,
											              no_hide,
											              no_replace,
											              no_query_only,
											              pl_id);
									     ELSIF TMPLT.FUN_ITEMS(ROW_COUNT).PRNT_FLAG = 1 THEN
	      									ADD_PARAMETER(pl_id,'DESTYPE',TEXT_PARAMETER,'PRINTER');
	      									Add_Parameter(pl_id,'PARAMFORM',TEXT_PARAMETER,'NO');
	      									ADD_PARAMETER(pl_id,'ORACLE_SHUTDOWN',TEXT_PARAMETER,'YES');

	      									IF ADJ_PRN.ADJ_REPORT_PRINTER(TMPLT.FUN_ITEMS(ROW_COUNT).MID, V_MSG) = TRUE THEN
									  				REP.Run_Product(REPORTS,V_CALLED_FORM,SYNCHRONOUS,BATCH,FILESYSTEM,pl_id,NULL);
	      									ELSIF V_MSG IS NOT NULL THEN
	      										STR.DISPALERT(V_MSG, 'ERROR');
	      									ELSE
	      										STR.DISPALERT('لا يمكن ضبط الطابعة للتقرير', 'ERROR');
	      									END IF;
									     ELSE
	      									Add_Parameter(pl_id,'PARAMFORM',TEXT_PARAMETER,'NO');
	      									ADD_PARAMETER(pl_id,'ORACLE_SHUTDOWN',TEXT_PARAMETER,'YES');
	      									ADD_PARAMETER(pl_id,'MAXIMIZE',TEXT_PARAMETER,'YES');
	      									IF ADJ_PRN.ADJ_REPORT_PRINTER(TMPLT.FUN_ITEMS(ROW_COUNT).MID, V_MSG) = TRUE THEN
										  			REP.Run_Product(REPORTS,V_CALLED_FORM,SYNCHRONOUS,RUNTIME,FILESYSTEM,pl_id,NULL);
	      									ELSIF V_MSG IS NOT NULL THEN
	      										STR.DISPALERT(V_MSG, 'ERROR');
	      									ELSE
	      										STR.DISPALERT('لا يمكن ضبط الطابعة للتقرير', 'ERROR');
	      									END IF;

	     								 END IF;
										END IF;

										:PARAMETER.P_CTRL_LAST_EXEC_CD := TMPLT.FUN_ITEMS(ROW_COUNT).CD;
									  EXEC_FUNS('MOD_CALL_BACK');
									  :PARAMETER.P_CTRL_LAST_EXEC_CD := NULL;
	  						    Destroy_Parameter_List(pl_id);
					   		END IF;
							 ELSE
							   ret := Str.DispAlert('Parameter list '||'TMPLT_MOD_CALL'||' already exists!','INFORMATION');
							   RAISE Form_Trigger_Failure;
							 END IF;
						  ELSE
				  			RET := STR.DISPALERT('الشاشة المطلوبة غير معرفة داخل نظام الأمن او انها غير فعالة' ,'ERROR');
						  END IF;
				ELSE
						EXEC_FUNS(TMPLT.FUN_ITEMS(ROW_COUNT).CD);
						:PARAMETER.P_CTRL_LAST_EXEC_CD := TMPLT.FUN_ITEMS(ROW_COUNT).CD;
					  EXEC_FUNS('MOD_CALL_BACK');
					  :PARAMETER.P_CTRL_LAST_EXEC_CD := NULL;
				END IF;
	  	ELSE
	  		RET := STR.DISPALERT('خطأ داخلي في أكواد الوظائف - إتصل بالمساندة الفنية' ,'ERROR');
	  	END IF;
	  END IF;
	END Execute_Function;
```

### PU TERMINATE_FUN (Procedure, 10 lines)

```plsql
PROCEDURE TERMINATE_FUN IS
	pl_id   	ParamList;
	pl_name   VARCHAR2(100) := 'TMPLT_MOD_CALL';
BEGIN
 	pl_id := Get_Parameter_List(pl_name);
	IF NOT Id_Null(pl_id) THEN
    Destroy_Parameter_List(pl_id);
	END IF;
	RAISE FORM_TRIGGER_FAILURE;
END;
```

### PU CG$WHEN_NEW_FORM_INSTANCE (Procedure, 12 lines)

```plsql
/* CG$WHEN_NEW_FORM_INSTANCE */
PROCEDURE CG$WHEN_NEW_FORM_INSTANCE IS
BEGIN
/* CGDV$POPULATE_DYNAMIC_LISTS */
/* Read the values for dynamic lists from the CG_REF_CODES table */
BEGIN
  CGDV$POPULATE_DYNAMIC_LISTS;
EXCEPTION
  WHEN OTHERS THEN
    CGTE$OTHER_EXCEPTIONS;
END;
END;
```

### PU CGDV$POPULATE_DYNAMIC_LISTS (Procedure, 16 lines)

```plsql
/* CGDV$POPULATE_DYNAMIC_LISTS */
PROCEDURE CGDV$POPULATE_DYNAMIC_LISTS IS
/* Read each lists values from its record group and populate the list */
  temp NUMBER;  /* Return value of populate_group call */
  rg_id RECORDGROUP;  /* Return value of populate_group call */
BEGIN
  rg_id := create_group_from_query('CGDV$DLRG',
    'SELECT RV_MEANING, RV_LOW_VALUE '||
    'FROM   CG_REF_CODES '||
    'WHERE  RV_DOMAIN = ''REC_STATUS'' '||
    'ORDER BY  2');
  temp := populate_group(rg_id);
  populate_list('SEA_RPT_TYPES.RPT_STATUS', rg_id);
  delete_group(rg_id);

END;
```

### PU CGUV$CHK_SRT_PK (Procedure, 23 lines)

```plsql
/* CGUV$CHK_SRT_PK */
PROCEDURE CGUV$CHK_SRT_PK(
   P_RPT_TYPE_CD IN NUMBER) IS  /* Item value */
/* Check uniqueness against primary/unique constraint        */
/* Note : NO_DATA_FOUND exception handled by calling trigger */
  CG$DUMMY VARCHAR2(1);
BEGIN
    DECLARE
      CURSOR C IS
        SELECT  '1'
        FROM    SEA_RPT_TYPES
        WHERE   RPT_TYPE_CD = P_RPT_TYPE_CD;
    BEGIN
      OPEN C;
      FETCH C
      INTO    CG$DUMMY;
      IF C%NOTFOUND THEN
        CLOSE C;
        RAISE NO_DATA_FOUND;
      END IF;
      CLOSE C;
    END;
END;
```

### PU CGRI$CHK_SEA_RPT_TYPES (Procedure, 27 lines)

```plsql
/* CGRI$CHK_SEA_RPT_TYPES */
PROCEDURE CGRI$CHK_SEA_RPT_TYPES(
   P_CHECK_BOTH  IN BOOLEAN      /* Check FKs validated in BOTH (client/server)? */
  ,P_RPT_TYPE_CD IN NUMBER ) IS  /* Item value                                   */
/* Validate that the deletion of the record is permitted    */
/* by checking for the existence of rows in related tables. */
  CG$DUMMY VARCHAR2(1);  /* Dummy variable */
BEGIN
  /* Deletion of SEA_RPT_TYPES prevented if SEA_BL_ACTN_RPTS records exist */
  /* Foreign key(s): SBAR_SRT_FK                                           */
  DECLARE
    CURSOR C IS
      SELECT  '1'
      FROM    SEA_BL_ACTN_RPTS SBAR
      WHERE   SBAR.RPT_TYPE_CD = P_RPT_TYPE_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    CG$DUMMY;
    IF C%FOUND THEN
      CLOSE C;
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists', 'أنواع المحاضر','محاضر على بوليصة' ), 'E', 'OFG', 5);
      Des$Form_errors.RAISE_FAILURE;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGTE$CHECK_CONSTRAINT_VIO (Function, 35 lines)

```plsql
/* CGTE$CHECK_CONSTRAINT_VIO */
FUNCTION CGTE$CHECK_CONSTRAINT_VIO(
   P_SERVER_ERR IN NUMBER        /* Server error message */
  ,P_SERVER_MSG IN VARCHAR2)     /* Server error number  */
RETURN BOOLEAN IS
/* Check and report Primary/Unique Key, Check Constraint and User */
/* Defined Constraint violations                                  */
  constraint_name VARCHAR2(61);  /* Violated constraint */
BEGIN
  /* Check if the error code is one we are interested in */
  IF ( NOT (P_SERVER_ERR IN  (1, 2290) OR
           (P_SERVER_ERR >= 20000 AND P_SERVER_ERR <= 20999) ) )
  THEN
    RETURN( FALSE );
  END IF;

  /* Deal with user defined errors */
  IF (P_SERVER_ERR >= 20000 AND P_SERVER_ERR <= 20999) THEN
    Des$Form_errors.PUSH(''||CGTE$STRIP_FIRST_ERROR(P_SERVER_MSG), 'E', 'OFG', 0);
    RETURN( TRUE );
  END IF;

  /* Deal with Primary/Unique Key and Check Constraint violations */
  constraint_name := CGTE$STRIP_CONSTRAINT(P_SERVER_MSG);
  IF (P_SERVER_ERR = 1) THEN
    IF (constraint_name = 'SRT_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'رمز النوع' ), 'E', 'OFG', 6);
    ELSE
      Des$Form_errors.PUSH(P_SERVER_MSG, 'I', 'OFG', 0);
    END IF;
  ELSIF (P_SERVER_ERR = 2290) THEN
    Des$Form_errors.PUSH(P_SERVER_MSG, 'I', 'OFG', 0);
  END IF;
  RETURN( TRUE );
END;
```

### PU EXEC_FUNS (Procedure, 4 lines)

```plsql
PROCEDURE exec_funs(f_code IN VARCHAR2) IS
BEGIN
NULL;
END;
```

### PU ADJ_FUNS (Procedure, 4 lines)

```plsql
PROCEDURE adj_funs IS
BEGIN
NULL;
END;
```

## 10. External Dependencies

### 10.1 Attached libraries

| Library | Location | Source |
|---|---|---|
| OFGTEL | OFGTEL | File |
| OFGMES | Ofgmes | File |
| OFGHPL | OFGHPL | File |
| D2KWUTIL | d2kwutil | File |
| CIC_AMSG | CIC_AMSG | File |
| CIC_LIB | CIC_LIB | File |
| SEC_LIB | SEC_LIB | File |
| CAPTION | caption | File |
| OFGBSL | OFGBSL | File |
| GETCOMP | getcomp | File |

### 10.2 Package-qualified calls found in the code (library or database — classification in 10.3)

| Call | Count of callers | Callers |
|---|---|---|
| ADJ_PRN.ADJ_REPORT_PRINTER | 2 | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| CG$CHK_PACKAGE_FAILURE | 1 | SEA_RPT_TYPES.KEY-DELREC |
| CG$DUMMY | 2 | PU CGRI$CHK_SEA_RPT_TYPES, PU CGUV$CHK_SRT_PK |
| CGHP$CALL_MS_HELP | 2 | FORM.KEY-HELP, SEA_RPT_TYPES.KEY-HELP |
| CGHP$PRE_FORM | 1 | FORM.PRE-FORM |
| CGTE$OTHER_EXCEPTIONS | 7 | FORM.KEY-CLRFRM, FORM.KEY-HELP, FORM.WHEN-NEW-FORM-INSTANCE, PU CG$WHEN_NEW_FORM_INSTANCE, SEA_RPT_TYPES.KEY-DELREC, SEA_RPT_TYPES.KEY-HELP, SEA_RPT_TYPES.RPT_TYPE_CD.WHEN-VALIDATE-ITEM |
| CGTE$POP_ERROR_STACK | 1 | SEA_RPT_TYPES.ON-ERROR |
| CGTE$STRIP_CONSTRAINT | 2 | PU CGTE$CHECK_CONSTRAINT_VIO, SEA_RPT_TYPES.ON-ERROR |
| CGTE$STRIP_FIRST_ERROR | 1 | PU CGTE$CHECK_CONSTRAINT_VIO |
| DES$FORM_ERRORS.MSGGETTEXT | 6 | FORM.KEY-HELP, PU CGRI$CHK_SEA_RPT_TYPES, PU CGTE$CHECK_CONSTRAINT_VIO, SEA_RPT_TYPES.KEY-HELP, SEA_RPT_TYPES.ON-ERROR, SEA_RPT_TYPES.RPT_TYPE_CD.WHEN-VALIDATE-ITEM |
| DES$FORM_ERRORS.PUSH | 6 | FORM.KEY-HELP, PU CGRI$CHK_SEA_RPT_TYPES, PU CGTE$CHECK_CONSTRAINT_VIO, SEA_RPT_TYPES.KEY-HELP, SEA_RPT_TYPES.ON-ERROR, SEA_RPT_TYPES.RPT_TYPE_CD.WHEN-VALIDATE-ITEM |
| DES$FORM_ERRORS.RAISE_FAILURE | 3 | PU CGRI$CHK_SEA_RPT_TYPES, SEA_RPT_TYPES.ON-ERROR, SEA_RPT_TYPES.RPT_TYPE_CD.WHEN-VALIDATE-ITEM |
| HIJDATE.CUR_HIJ_DATE | 7 | FORM.KEY-DUPREC, FORM.KEY-EDIT, FORM.KEY-F5, FORM.WHEN-WINDOW-ACTIVATED, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED, TOOLBAR.RE_ENTER_QUERY.WHEN-BUTTON-PRESSED, TOOLBAR.SAVE.WHEN-BUTTON-PRESSED |
| HIJDATE.VALID_HIJ_DATE | 1 | TITLE.SYSTEM_DATE.WHEN-VALIDATE-ITEM |
| KEY_CONTROL.FOUND_KEY | 3 | FORM.KEY-EXIT, FORM.PRE-FORM, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED |
| REP.RUN_PRODUCT | 2 | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| SEC_DLL.ISWNDCAPTIONDISPLAYED | 1 | FORM.WHEN-NEW-FORM-INSTANCE |
| SEC_DLL.TOGGLEWNDCAPTION | 1 | PU TOGGEL_WND |
| STR.DISPALERT | 5 | FORM.KEY-DELREC, FORM.KEY-EXIT, PU EXECUTE_FUNCTION, PU PRINT_REPORT, TOOLBAR.EXIT.WHEN-BUTTON-PRESSED |
| TMPLT.ENB_DIS_FUN_BUT | 4 | FORM.KEY-EXIT, FORM.WHEN-NEW-FORM-INSTANCE, FORM.WHEN-WINDOW-ACTIVATED, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED |
| TMPLT.FUN_ITEMS | 2 | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| TMPLT.KEYB_UP_DOWN | 3 | FORM.KEY-F9, TOOLBAR.KEY-DOWN, TOOLBAR.KEY-UP |
| TMPLT.LOAD_FUNCTIONS | 1 | FORM.WHEN-NEW-FORM-INSTANCE |
| TMPLT.MOUSE_DOWN | 1 | FORM.WHEN-MOUSE-DOWN |
| TMPLT.MOUSE_ENTER | 25 | LSIDE.FN1.WHEN-MOUSE-ENTER, LSIDE.FN10.WHEN-MOUSE-ENTER, LSIDE.FN11.WHEN-MOUSE-ENTER, LSIDE.FN12.WHEN-MOUSE-ENTER, LSIDE.FN13.WHEN-MOUSE-ENTER, LSIDE.FN14.WHEN-MOUSE-ENTER, LSIDE.FN15.WHEN-MOUSE-ENTER, LSIDE.FN16.WHEN-MOUSE-ENTER … (+17) |
| TMPLT.MOUSE_LEAVE | 25 | LSIDE.FN1.WHEN-MOUSE-LEAVE, LSIDE.FN10.WHEN-MOUSE-LEAVE, LSIDE.FN11.WHEN-MOUSE-LEAVE, LSIDE.FN12.WHEN-MOUSE-LEAVE, LSIDE.FN13.WHEN-MOUSE-LEAVE, LSIDE.FN14.WHEN-MOUSE-LEAVE, LSIDE.FN15.WHEN-MOUSE-LEAVE, LSIDE.FN16.WHEN-MOUSE-LEAVE … (+17) |
| TMPLT.POPULATE_FUNCTIONS | 2 | FORM.KEY-F9, TOOLBAR.FUN_BUT.WHEN-MOUSE-UP |
| WIN_API_SESSION.CHANGE_MDI_ICON | 1 | FORM.PRE-FORM |
| WIN_API_SESSION.TIMEOUT_DELETE_TIMER | 1 | FORM.WHEN-TIMER-EXPIRED |
| WIN_API_SESSION.TIMEOUT_GET_INACTIVE_TIME | 1 | FORM.WHEN-TIMER-EXPIRED |
| WIN_API_SESSION.TIMEOUT_START_TIMER | 1 | FORM.WHEN-NEW-FORM-INSTANCE |
| WIN_API_UTILITY.GET_ACTIVE_WINDOW | 3 | FORM.PRE-FORM, FORM.WHEN-NEW-FORM-INSTANCE, PU TOGGEL_WND |


### 10.4 Called forms

| Caller | Built-in | Arguments (verbatim) | ADD_PARAMETER calls in the same unit (name, type, value) |
|---|---|---|---|
| PU PRINT_REPORT | CALL_FORM | `V_CALLED_FORM, no_hide, no_replace, no_query_only, pl_id` | P_USER_ID TEXT_PARAMETER = :PARAMETER.P_USER_ID; P_USER_NAME TEXT_PARAMETER = :PARAMETER.P_USER_NAME; P_WS_ID TEXT_PARAMETER = :PARAMETER.P_WS_ID; P_CURR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_CURR_PORT_CD; P_PORT_TYPE TEXT_PARAMETER = :PARAMETER.P_PORT_TYPE; P_GROUP_CD TEXT_PARAMETER = :PARAMETER.P_GROUP_CD; P_USER_TYPE TEXT_PARAMETER = :PARAMETER.P_USER_TYPE; P_JOB_ID TEXT_PARAMETER = :PARAMETER.P_JOB_ID; P_CLASS_CD TEXT_PARAMETER = :PARAMETER.P_CLASS_CD; P_MODULE_ID TEXT_PARAMETER = TMPLT.FUN_ITEMS(ROW_COUNT).MID; P_MODULE_NAME TEXT_PARAMETER = V_MOD_NAME; P_BRKR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_BRKR_PORT_CD; P_SHPG_AGNT_NBR TEXT_PARAMETER = :PARAMETER.P_SHPG_AGNT_NBR; P_BRKR_NBR TEXT_PARAMETER = :PARAMETER.P_BRKR_NBR; P_LIC_TYPE TEXT_PARAMETER = :PARAMETER.P_LIC_TYPE; P_BANK_CD TEXT_PARAMETER = :PARAMETER.P_BANK_CD; P_BANK_BRNCH_CD TEXT_PARAMETER = :PARAMETER.P_BANK_BRNCH_CD; P_SYS_ID TEXT_PARAMETER = :GLOBAL.SYSTEM_OBJ; P_REP_NO TEXT_PARAMETER = V_SEQ_NO; DESTYPE TEXT_PARAMETER = 'PRINTER'; PARAMFORM TEXT_PARAMETER = 'NO'; ORACLE_SHUTDOWN TEXT_PARAMETER = 'YES'; MAXIMIZE TEXT_PARAMETER = 'YES' |
| PU EXECUTE_FUNCTION | CALL_FORM | `V_CALLED_FORM, no_hide, no_replace, no_query_only, pl_id` | P_USER_ID TEXT_PARAMETER = :PARAMETER.P_USER_ID; P_USER_NAME TEXT_PARAMETER = :PARAMETER.P_USER_NAME; P_WS_ID TEXT_PARAMETER = :PARAMETER.P_WS_ID; P_CURR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_CURR_PORT_CD; P_PORT_TYPE TEXT_PARAMETER = :PARAMETER.P_PORT_TYPE; P_GROUP_CD TEXT_PARAMETER = :PARAMETER.P_GROUP_CD; P_USER_TYPE TEXT_PARAMETER = :PARAMETER.P_USER_TYPE; P_JOB_ID TEXT_PARAMETER = :PARAMETER.P_JOB_ID; P_CLASS_CD TEXT_PARAMETER = :PARAMETER.P_CLASS_CD; P_MODULE_ID TEXT_PARAMETER = TMPLT.FUN_ITEMS(ROW_COUNT).MID; P_MODULE_NAME TEXT_PARAMETER = V_MOD_NAME; P_BRKR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_BRKR_PORT_CD; P_SHPG_AGNT_NBR TEXT_PARAMETER = :PARAMETER.P_SHPG_AGNT_NBR; P_BRKR_NBR TEXT_PARAMETER = :PARAMETER.P_BRKR_NBR; P_LIC_TYPE TEXT_PARAMETER = :PARAMETER.P_LIC_TYPE; P_BANK_CD TEXT_PARAMETER = :PARAMETER.P_BANK_CD; P_BANK_BRNCH_CD TEXT_PARAMETER = :PARAMETER.P_BANK_BRNCH_CD; P_SYS_ID TEXT_PARAMETER = :GLOBAL.SYSTEM_OBJ; P_REP_NO TEXT_PARAMETER = V_SEQ_NO; DESTYPE TEXT_PARAMETER = 'PRINTER'; PARAMFORM TEXT_PARAMETER = 'NO'; ORACLE_SHUTDOWN TEXT_PARAMETER = 'YES'; MAXIMIZE TEXT_PARAMETER = 'YES' |
| PU EXECUTE_FUNCTION | CALL_FORM | `V_CALLED_FORM, no_hide, no_replace, no_query_only, pl_id` | P_USER_ID TEXT_PARAMETER = :PARAMETER.P_USER_ID; P_USER_NAME TEXT_PARAMETER = :PARAMETER.P_USER_NAME; P_WS_ID TEXT_PARAMETER = :PARAMETER.P_WS_ID; P_CURR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_CURR_PORT_CD; P_PORT_TYPE TEXT_PARAMETER = :PARAMETER.P_PORT_TYPE; P_GROUP_CD TEXT_PARAMETER = :PARAMETER.P_GROUP_CD; P_USER_TYPE TEXT_PARAMETER = :PARAMETER.P_USER_TYPE; P_JOB_ID TEXT_PARAMETER = :PARAMETER.P_JOB_ID; P_CLASS_CD TEXT_PARAMETER = :PARAMETER.P_CLASS_CD; P_MODULE_ID TEXT_PARAMETER = TMPLT.FUN_ITEMS(ROW_COUNT).MID; P_MODULE_NAME TEXT_PARAMETER = V_MOD_NAME; P_BRKR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_BRKR_PORT_CD; P_SHPG_AGNT_NBR TEXT_PARAMETER = :PARAMETER.P_SHPG_AGNT_NBR; P_BRKR_NBR TEXT_PARAMETER = :PARAMETER.P_BRKR_NBR; P_LIC_TYPE TEXT_PARAMETER = :PARAMETER.P_LIC_TYPE; P_BANK_CD TEXT_PARAMETER = :PARAMETER.P_BANK_CD; P_BANK_BRNCH_CD TEXT_PARAMETER = :PARAMETER.P_BANK_BRNCH_CD; P_SYS_ID TEXT_PARAMETER = :GLOBAL.SYSTEM_OBJ; P_REP_NO TEXT_PARAMETER = V_SEQ_NO; DESTYPE TEXT_PARAMETER = 'PRINTER'; PARAMFORM TEXT_PARAMETER = 'NO'; ORACLE_SHUTDOWN TEXT_PARAMETER = 'YES'; MAXIMIZE TEXT_PARAMETER = 'YES' |

### 10.5 Database tables / views referenced in SQL (7)

Extracted from active (non-comment) code. Record-group queries are listed in section 7.

| Object | DML used | Referenced in |
|---|---|---|
| SC_GROUP_ROLES | SELECT | PU KEY_CONTROL |
| SC_PORT_SETTING | SELECT | PU CHECK_TIMEOUT, PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| SC_SYSOBJ_ROLE_PRIVS | SELECT | PU KEY_CONTROL |
| SC_SYSTEM_OBJECTS | SELECT | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| SC_USER_ROLES | SELECT | PU KEY_CONTROL |
| SEA_BL_ACTN_RPTS | SELECT | PU CGRI$CHK_SEA_RPT_TYPES |
| SEA_RPT_TYPES | SELECT | PU CGUV$CHK_SRT_PK |


## 11. Alerts

| Alert | Style | Title | Message | Buttons | Where used (by literal name) | Source |
|---|---|---|---|---|---|---|
| CFG_ASK_COMMIT | Caution | MISSING SOURCE | هل تريد حفظ التغييرات ؟ | نعم/لا/إلغاء | not referenced by literal name | None:None |
| CFG_SYSTEM_ERROR | Stop | رسالة خطــأ بالنظام | MISSING SOURCE | موافق | not referenced by literal name | None:None |
| CFG_ERROR | Stop | رسالة خطأ | MISSING SOURCE | موافق | FORM.ON-ERROR | None:None |
| CFG_INFORMATION | Note | رسالة إرشاديه | MISSING SOURCE | موافق | FORM.ON-MESSAGE | None:None |
| CFG_WARNING_A | Caution | رسالة تحذيريه | MISSING SOURCE | موافق | not referenced by literal name | None:None |
| USR_WARNING_B | Caution | رسالة تحذيرية | MISSING SOURCE | موافق/إلغاء | not referenced by literal name | None:None |
| USR_CONFIRM | Caution | تأكـــــــيد | MISSING SOURCE | نعم/لا | not referenced by literal name | None:None |


## 12. Parameters & Globals

| Parameter | Data type | Default | Subclassed from | Where used |
|---|---|---|---|---|
| P_SHPG_AGNT_NBR | Number | default/OLB | – | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| P_CTRL_LAST_EXEC_CD | default (CHAR) / OLB | default/OLB | – | PU EXECUTE_FUNCTION |
| P_BANK_CD | Number | default/OLB | – | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| P_BANK_BRNCH_CD | Number | default/OLB | – | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| P_BRKR_PORT_CD | Number | 99 | – | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| P_LIC_TYPE | Number | 2 | – | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| P_BRKR_NBR | Number | 1365 | – | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| P_CLASS_CD | Number | 1 | – | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| P_JOB_ID | Number | default/OLB | – | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| P_CURRENT_ITEM | default (CHAR) / OLB | default/OLB | – | FORM.WHEN-TIMER-EXPIRED |
| P_GROUP_CD | Number | 1 | – | PU EXECUTE_FUNCTION, PU KEY_CONTROL, PU PRINT_REPORT |
| P_USER_TYPE | Number | 1 | – | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| P_PORT_TYPE | Number | default/OLB | – | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| P_CURR_PORT_CD | Number | 23 | – | PU EXECUTE_FUNCTION, PU KEY_CONTROL, PU PRINT_REPORT |
| P_MODULE_ID | Number | 1143 | – | FORM.WHEN-NEW-FORM-INSTANCE, PU KEY_CONTROL |
| P_MODULE_NAME | default (CHAR) / OLB | إسم الشاشة | – | FORM.KEY-DUPREC, FORM.KEY-EDIT, FORM.KEY-F5, FORM.WHEN-WINDOW-ACTIVATED, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED, TOOLBAR.RE_ENTER_QUERY.WHEN-BUTTON-PRESSED, TOOLBAR.SAVE.WHEN-BUTTON-PRESSED |
| P_APPLICATION_NAME | default (CHAR) / OLB | إسم النظام | – | – |
| P_USER_ID | default (CHAR) / OLB | SYSADMIN | – | FORM.WHEN-NEW-FORM-INSTANCE, PU EXECUTE_FUNCTION, PU KEY_CONTROL, PU PRINT_REPORT |
| P_WS_ID | default (CHAR) / OLB | NO_TRM_DEF | – | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| P_USER_NAME | default (CHAR) / OLB | اسم المستخدم | – | FORM.KEY-DUPREC, FORM.KEY-EDIT, FORM.KEY-F5, FORM.WHEN-WINDOW-ACTIVATED, PU EXECUTE_FUNCTION, PU PRINT_REPORT, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED, TOOLBAR.RE_ENTER_QUERY.WHEN-BUTTON-PRESSED, TOOLBAR.SAVE.WHEN-BUTTON-PRESSED |
| CG$STARTUP_MODE | default (CHAR) / OLB | NORMAL | – | – |

### 12.1 :GLOBAL variables (8)

| Global | Read in | Written in |
|---|---|---|
| CG$HP_HFILE | FORM.KEY-HELP, SEA_RPT_TYPES.KEY-HELP | FORM.KEY-HELP, SEA_RPT_TYPES.KEY-HELP |
| CG$HP_HPATH | FORM.KEY-HELP, SEA_RPT_TYPES.KEY-HELP | FORM.PRE-FORM |
| EXIT | FORM.KEY-EXIT, TOOLBAR.EXIT.WHEN-BUTTON-PRESSED | FORM.PRE-FORM, FORM.WHEN-NEW-FORM-INSTANCE |
| G_TIME_OUT | – | FORM.WHEN-NEW-FORM-INSTANCE, FORM.WHEN-TIMER-EXPIRED |
| SYSTEM_OBJ | PU EXECUTE_FUNCTION, PU PRINT_REPORT | PU EXECUTE_FUNCTION (DEFAULT_VALUE), PU PRINT_REPORT (DEFAULT_VALUE) |
| V_DELETE | PU KEY_CONTROL | PU KEY_CONTROL |
| V_INSERT | PU KEY_CONTROL | PU KEY_CONTROL |
| V_UPDATE | PU KEY_CONTROL | PU KEY_CONTROL |

### 12.2 :SYSTEM variables (10)

| Variable | Used in |
|---|---|
| CURRENT_FORM | FORM.KEY-EDIT, FORM.KEY-EXIT, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED |
| CURSOR_BLOCK | SEA_RPT_TYPES.RPT_TYPE_DESC.KEY-LISTVAL |
| CURSOR_ITEM | SEA_RPT_TYPES.RPT_TYPE_DESC.KEY-LISTVAL, TITLE.SYSTEM_DATE.WHEN-VALIDATE-ITEM |
| CURSOR_RECORD | SEA_RPT_TYPES.RPT_TYPE_DESC.KEY-LISTVAL |
| CURSOR_VALUE | TITLE.SYSTEM_DATE.WHEN-VALIDATE-ITEM |
| FORM_STATUS | FORM.KEY-CLRFRM, FORM.KEY-DELREC, FORM.KEY-EXIT |
| LAST_RECORD | FORM.KEY-DOWN |
| MODE | FORM.KEY-EDIT, FORM.KEY-EXIT, SEA_RPT_TYPES.RPT_TYPE_DESC.KEY-LISTVAL, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED |
| RECORD_STATUS | FORM.KEY-EXIT |
| TRIGGER_ITEM | TITLE.SYSTEM_DATE.WHEN-VALIDATE-ITEM |


## 13. Menu & Security

### 13.1 Menu and functions

| Property | Value |
|---|---|
| Menu module | `CIC_MENU`; SET_MENU_ITEM_PROPERTY not used |
| In-form "menu" | `LSIDE` side menu / `KEY-F9`: the module functions from `SC_SYSTEM_OBJECTS` (TMPLT). `EXEC_FUNS` and `ADJ_FUNS` are empty (`NULL;`): the form has no function of its own |
| Callers | menu only (no SPSS form calls SPSS1800) |

### 13.2 Data security

| Mechanism | Location | Details |
|---|---|---|
| Role rights | FORM.PRE-FORM → PU `KEY_CONTROL.FOUND_KEY` / `FK_DISPLAY` | the roles of the user in the port (`SC_USER_ROLES`, `PORT_CD = P_CURR_PORT_CD`, active) and of the group (`SC_GROUP_ROLES`, `P_GROUP_CD`); for module `P_MODULE_ID` (1143) in `SC_SYSOBJ_ROLE_PRIVS` (SYS_TYPE 5, 6) the flags `RL_SYS_INSERT / UPDATE / DELETE`. No insert and no update → TOOLBAR.SAVE disabled; no delete → TOOLBAR.REMOVE disabled. Only buttons are disabled: the keyboard keys still work |
| Query scope | block SEA_RPT_TYPES (no WHERE clause) | reference table, every row |
| Delete rule | SEA_RPT_TYPES.KEY-DELREC | no delete while child rows exist (one Designer check `SEA_BL_ACTN_RPTS` + the FK `SBAR_SRT_FK`) |

### 13.3 APEX mapping notes

- Application **203530**; page access by the application's existing privileges (CLAUDE.md §8); no authorization schemes.
  The KEY_CONTROL rights are recorded in the page spec §13 for the privilege administrators.
- No function of its own: the page 0 FUNCS drawer lists the f345 Page Functions of the module as for every page.

## 14. Risk Assessment

| # | Risk | Location | Level | Reason | Proposed APEX approach |
|---|---|---|---|---|---|
| 1 | The block shows 15 rows to edit at once; the f345 page 0 toolbar works on one record key | block SEA_RPT_TYPES | Medium | layout change | **User decision 2026-11-29** (multi-record code tables): one record per page (Form region) + search page 180001 listing all rows (SPSS1200 – SPSS1400 pattern) |
| 2 | Delete check order: `CGRI$CHK_SEA_RPT_TYPES` before `DELETE_RECORD`; the block KEY-DELREC overrides the form KEY-DELREC, so Forms deletes without the confirmation question | SEA_RPT_TYPES.KEY-DELREC | Low | f345 always asks | page 0 DELETE (f345 Confirm) → `PRE-DELETE` (the check) → Form DML delete; the question is kept (f345 standard) |
| 3 | `RPT_TYPE_CD` is typed by the user (no sequence); Forms checks a duplicate code at once (WHEN-VALIDATE-ITEM `CGUV$CHK_SRT_PK`) and again at save (`SRT_PK`) | RPT_TYPE_CD | Low | – | DA `RPT_TYPE_CD WHEN-VALIDATE-ITEM` (FOS `CHECK_ERROR`) + validation `RPT_TYPE_CD VALIDATION` on CREATE (`SPSS1800.RPT_TYPE_CD_VALIDATION`) + Text Message `SRT_PK` (CIC_AMSG 6: "يوجد سجل بنفس القيمه رمز النوع") |
| 4 | `KEY_CONTROL` role rights (insert / update / delete) per module | FORM.PRE-FORM | Low | Forms-side security | f345 application privileges (no authorization scheme, CLAUDE.md §8); recorded for the administrators |
| 5 | `RPT_TYPE_CD` allows -999..999 (4 characters) but the readers' LOV record groups declare it with length 3 | RPT_TYPE_CD | Low | data range | Number Field with class `number_only` (digits only, as every SPSS code field); negative codes cannot be typed – as SPSS1400 |
| 6 | `RPT_STATUS` is required (poplist Required, Initial Value 1); SPSS6100 / SPSS6200 only use types with `RPT_STATUS = 1` | SEA_RPT_TYPES.RPT_STATUS | Low | – | Select List on `LOV_REC_STATUS`, required, no null entry, default 1 (as SPSS1300) |

## 15. Open Questions / Missing Sources

| # | Open question / missing source | Status (2026-11-29) | Why it matters | Needed from |
|---|---|---|---|---|
| 1 | DDL of `SEA_RPT_TYPES` (key `SRT_PK` on RPT_TYPE_CD, child FK `SBAR_SRT_FK` of SEA_BL_ACTN_RPTS) | **MISSING SOURCE** – taken from the Forms items, block comment and ON-ERROR | Region key / Text Messages | DBA |
| 2 | Hint of `RPT_STATUS` has an unclosed parenthesis "حالة سجل ( نشط أو غير نشط" | Kept as Forms in comments; label "حالة السجل" | Label only | – |
| 3 | Number range -999..999: can negative codes exist in `SEA_RPT_TYPES`? | Assumed not (digits-only field, as SPSS1400) | A negative code could not be typed in APEX | Business owner |
| 4 | Arabic page title: the module has no Arabic title; "صيانة أنواع المحاضر والتقارير" is taken from the module description and the delete-message names ("أنواع المحاضر"); `SC_SYSTEM_OBJECTS` title of the module wins at runtime (`FORMS_APX.HEADER_TITLE`) | **Assumption** | Hero title default only | Business owner |
