# SPSS1600 – Inventory & Migration Risk Assessment

- **Form:** SPSS1600 (module `SPSS1600`, title "SPSS1600", window title `Ba Buildings`, module description "Maintain Data of Bonded Area Buildings and Warehouses", APEX title "صيانة بيانات مباني ومستودعات منطقة الإيداع"): maintenance of the buildings of the bonded (deposit) area of a port – table `BA_BUILDINGS` – and of the warehouses in each building – table `BA_WAREHOUSES` (code, name, owning importer, remarks). The clerk adds a building in the user's port, changes its name and remarks, adds / changes / deletes its warehouses and deletes a building without warehouses. Typing an existing building code shows that building with its warehouses.
- **Source:** `forms/SPSS/SPSS1600_fmb.xml` (frmf2xml output)
- **Target:** Oracle APEX 21.2 on Oracle Database 12.1.0.2, application **203530** (SPSS, built from f345 – `analysis/SPSS/SPSS_application_plan.md`), CLAUDE.md §4b, §4c
- **Produced:** 2026-11-29 (step 01): mechanical sections by `work/gen_inv.py`; manual analysis in sections 1, 13–15 (sources in `work/SPSS1600/inv_man/`). Frame compared with SPSS1400 (same OLB frame; SPSS1600 adds the EDI message timer, CGBS$ block synchronisation and the relation triggers).
- **Sources used besides the form XML:** OLB `forms/COMMON/olb/CIC_OLB_OLB.xml` (CGSO$CHAR_MD = Required), LOV form `forms/COMMON/lov_forms/LOV_IMPR_fmb.xml` (importers; WHERE `PORT_CD = NVL(:PARAMETER.PORT_CD, PORT_CD)`), library `CIC_AMSG` texts through `scripts/cic_amsg.py`, the SPSS1100 analysis (activity log, "type a key to query it" pattern), IMPR1140 (editable detail grid). A scan of `forms/*/*.xml`: `BA_BUILDINGS` / `BA_WAREHOUSES` are also read by IMPR1130 and SPSS4120; no form calls SPSS1600.
- **Scope rule:** anything not available is marked **MISSING SOURCE** and is not guessed: the CG library `Des$Form_errors` / `CGTE$*` / `CGBS$`; the DDL of `BA_BUILDINGS`, `BA_WAREHOUSES`, `BA_OWNERSHIPS` (column types and constraint names taken from the Forms items, ON-ERROR and Designer program units).

## 1. Summary

**Complexity: COMPLEX by the rubric** (Designer and OLB frame boilerplate) · **business logic: SIMPLE–MEDIUM** · **Effort ESTIMATE: 2.5 developer-days**

### 1.1 Counts

| Object | Count | Notes |
|---|---|---|
| Blocks | 6 | 2 base-table: `BA_BUILDINGS` (master, single record, ORDER BY BLDG_CD, no WHERE clause), `BA_WAREHOUSES` (detail, 5 records, ORDER BY WHSE_CD); 4 OLB frame blocks (TITLE, EDI_MSG, LSIDE, TOOLBAR) |
| Items | 69 | BA_BUILDINGS 6 (LOV button PORT_CD2), BA_WAREHOUSES 9 (LOV button LOV_BUT; WHSE_NBR, BLDG_CD, PORT_CD not displayed), LSIDE 25, TOOLBAR 16, TITLE 11, EDI_MSG 2 |
| Triggers | 168 | Form 33 · Block 20 · Item 115; 8 business item triggers, the other KEY-LISTVAL ones are the Designer "may the LOV be shown" check |
| Trigger PL/SQL lines | 1,951 total / 1,624 active | business code ≈ 230 active lines (block and item triggers of the two base blocks) |
| Program units | 36 | 1,091 total / 935 active lines; business: `LOV_IMPR`, Designer FK look-ups `CGFK$QRY_* / CGFK$CHK_*`, `CGUV$CHK_BW_PK`, `CGSP$DERIVE_BA_WAREHOUSES_WHSE`, `CGRI$CHK_BA_BUILDINGS`, `CGRI$CHK_BA_WAREHOUSES`, `CGTE$CHECK_CONSTRAINT_VIO` |
| Relations (master–detail) | 1 | `CGFK$BW_BB_FK` (BA_WAREHOUSES.BLDG_CD / PORT_CD = BA_BUILDINGS), Prevent Masterless Operations = true (the generator's section 5 does not see relations nested in a block) |
| LOVs / Record groups | 1 / 1 | `CGFK$BA_BUILDINGS_PORT_CD`, never shown (PORT_CD is not enterable) |
| Called LOV forms | 1 | `LOV_IMPR` (IMPR_NBR; no port parameter → importers of every port) |
| Canvases / Windows | 5 / 1 | `CG$PAGE_1` holds both blocks |
| Alerts | 10 | OLB alerts; STR.DispArbMsg / DispAlert choose them at runtime |
| Module parameters | 21 | OLB set; only P_CURR_PORT_CD / P_USER_ID / P_WS_ID / P_MODULE_ID matter |
| Attached libraries | 9 | OFGTEL, OFGMES, OFGHPL, CIC_AMSG, SEC_LIB, CAPTION, OFGBSL, CIC_LIB, D2KWUTIL |

### 1.2 Complexity rubric

| Metric | Value | Category |
|---|---|---|
| Data blocks | 2 base-table (6 with the frame) | Simple |
| Triggers (total) | 168 | **Complex** |
| Lines of PL/SQL | 3,042 total / 2,559 active | **Complex** |
| Master–detail relations | 1 | Medium |
| Called forms / libraries | 1 LOV form + 9 libraries | Medium |
| Special features | activity log, derived sequence within parent (WHSE_NBR), EDI timer / side menu (frame) | Medium |

**Justification.** The size is the OLB frame and Designer boilerplate. The business logic: (1) a new building takes the
user's port (`PORT_CD := P_CURR_PORT_CD`, not enterable); typing an existing building code queries that building
(globals + `EXECUTE_QUERY` in BLDG_NAME.WHEN-NEW-ITEM-INSTANCE); (2) buildings and warehouses are logged with
`ACTIVITY.ADD_ACTIVITY(18, 17 | 18, 1 / 2 / 3, PORT_CD!BLDG_CD | PORT_CD!WHSE_CD)`; (3) a warehouse code is unique in
the port (`CGUV$CHK_BW_PK`, MSGGETTEXT 6); its number `WHSE_NBR` is MAX + 1 within the building (`CGSP$DERIVE_SEQ`);
(4) the owner IMPR_NBR must be an importer of the port (warning in the form, FK `BW_IMP_FK` at commit); (5) a building
with warehouses and a warehouse with ownerships (`BA_OWNERSHIPS`) cannot be deleted (`CGRI$CHK_*`, MSGGETTEXT 5).

## 2. Module header

| Property | Value |
|---|---|
| Form name | SPSS1600 |
| Title | SPSS1600 |
| First navigation block | BA_BUILDINGS |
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
  SPSS1600

MODIFIED
  APPDEV25        28/01/12  09:12 created by Form Generator for
                                  Form Builder Version 6.0.3.11.0

Repository APPLICATION SYSTEM
  SEA&DRY_SHPMT Version 1

PURPOSE
  To support Functions: SPSS1600

MODULE DESCRIPTION
.
Maintain Data of Bonded Area Buldings and Warehouses.

MODULE NOTES
Developed by Application Design Transformer from Function SPSS1600
Candidate Module because it is an elementary Function
.
Identified as a screen because not overnight and not retrieval only
.


BUSINESS FUNCTIONS IMPLEMENTED
  SPSS1600
  Maintain Data of Bonded
  Area Buldings and Warehouses
  SPSS1600

TABLE USAGES
  BASE   BA_BUILDINGS                  SEL INS UPD DEL
  BASE   BA_WAREHOUSES                 SEL INS UPD DEL

REFERENTIAL INTEGRITY RULES
Block BA_BUILDINGS
  Deletion of BA_BUILDINGS prevented if BA_WAREHOUSES records exist
  Foreign key(s): BW_BB_FK
Block BA_WAREHOUSES
  Deletion of BA_WAREHOUSES prevented if BA_OWNERSHIPS records exist
  Foreign key(s): BOW_BW_FK

WARNINGS - 28/01/12  09:12
  01001: No PL/SQL block text for button item
         BA_WAREHOUSES.LOV_BUT; Button has no functionality.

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
| EDI_MSG | – | – | control (non-DB) | default/OLB | default/OLB | – | – | false | false | false | default/OLB | EDI_MSG | – |
| LSIDE | – | – | control (non-DB) | 1 | default/OLB | – | – | default/OLB | default/OLB | default/OLB | default/OLB | – | – |
| TITLE | – | – | control (non-DB) | default/OLB | default/OLB | – | – | default/OLB | default/OLB | default/OLB | default/OLB | TITLE | – |
| TOOLBAR | – | – | control (non-DB) | default/OLB | default/OLB | – | – | default/OLB | default/OLB | default/OLB | default/OLB | TOOLBAR | – |
| BA_BUILDINGS | BA_BUILDINGS | same as query source (default) | base-table | default/OLB | 4 | – | ORDER BY BLDG_CD | default/OLB | default/OLB | default/OLB | default/OLB | CG$PAGE_1 | cic_olb.olb:CGSO$BLOCK_NAV_NXT_BLK |
| BA_WAREHOUSES | BA_WAREHOUSES | same as query source (default) | base-table | 5 | 8 | – | ORDER BY WHSE_CD | default/OLB | default/OLB | default/OLB | default/OLB | CG$PAGE_1 | cic_olb.olb:CGSO$BLOCK_MR |

Block `BA_BUILDINGS` comment (decoded):

```text
*******************************************************************

BLOCK NAME
  BA_BUILDINGS

TABLE COMMENT


TABLE USAGE COMMENT
  Autogenerated by App Des Transformer.

TABLE USAGES
  BASE   BA_BUILDINGS                  SEL INS UPD DEL
  ...    PORT_CD                       SEL INS     NUL
  ...    BLDG_CD                       SEL INS
  ...    BLDG_NAME                     SEL INS UPD
  ...    BLDG_RMRKS                    SEL INS UPD NUL

TUI DESCRIPTION


*******************************************************************
```

Block `BA_WAREHOUSES` comment (decoded):

```text
*******************************************************************

BLOCK NAME
  BA_WAREHOUSES

TABLE COMMENT


TABLE USAGE COMMENT
  Autogenerated by App Des Transformer.

TABLE USAGES
  BASE   BA_WAREHOUSES                 SEL INS UPD DEL
  ...    WHSE_CD                       SEL INS
  ...    WHSE_NAME                     SEL INS UPD NUL
  ...    WHSE_NBR                      SEL
  ...    IMPR_NBR                      SEL INS UPD NUL
  ...    WHSE_RMRKS                    SEL INS UPD NUL
  ...    BLDG_CD                       SEL INS UPD NUL
  ...    PORT_CD                       SEL INS     NUL

JOIN CONDITION
  BA_WAREHOUSES.BLDG_CD = BA_BUILDINGS.BLDG_CD
  BA_WAREHOUSES.PORT_CD = BA_BUILDINGS.PORT_CD

TUI DESCRIPTION


*******************************************************************
```


## 4. Items

> Legend: `–` = attribute not present in the XML (Forms default or inherited from the OLB property class named in "Subclass"). ItemType `–` therefore normally means *Text Item* unless the OLB class says otherwise (e.g. `CGSO$LOV_BUT` = button, `*_DO` = display-only text item).

### 4.1 Block `EDI_MSG` (2 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | EDI_MSG_TXT | Display Item | – | – | 100 | – | false | – | – | – | – | EDI_MSG | – | false/false/false | – | – | – |
| 2 | EDI_MSG_LOVE_BUT | Push Button | – | – | – | – | – | – | – | – | – | EDI_MSG | – | – | عرض الرسائل | – | – |

### 4.2 Block `LSIDE` (25 items)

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

### 4.3 Block `TITLE` (11 items)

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

### 4.4 Block `TOOLBAR` (16 items)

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

### 4.5 Block `BA_BUILDINGS` (6 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | PORT_CD | – | CGSO$NUMBER | – | 4 | PORT_CD | – | true | CGFK$BA_BUILDINGS_PORT_CD | – | – | CG$PAGE_1 | – | ·/false/· | الجمــــــرك | – | الجمرك - list of values available |
| 2 | PORT_CD2 | – | CGSO$LOV_BUT | – | – | – | – | – | – | – | – | CG$PAGE_1 | – | – | – | – | – |
| 3 | L_SDP_PORT_NAME | – | CGSO$CHAR_ARB_DO | – | 40 | – | false | false | – | – | – | CG$PAGE_1 | – | ·/·/true | – | – | اسم الميناء |
| 4 | BLDG_CD | – | CGSO$CHAR_MD | – | 20 | BLDG_CD | – | – | – | – | – | CG$PAGE_1 | – | ·/false/· | رقم المبنـى | – | رمز المبنى |
| 5 | BLDG_NAME | – | CGSO$CHAR_MD | – | 100 | BLDG_NAME | – | – | – | – | – | CG$PAGE_1 | – | – | اسم المبنى | – | اسم المبنى |
| 6 | BLDG_RMRKS | – | CGSO$CHAR | – | 200 | BLDG_RMRKS | – | – | – | – | – | CG$PAGE_1 | – | – | ملاحظـــات | – | ملاحظات |

### 4.6 Block `BA_WAREHOUSES` (9 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | WHSE_CD | – | CGSO$CHAR_MR_MD | – | 25 | WHSE_CD | – | true | – | – | – | CG$PAGE_1 | – | ·/false/· | الرمز | – | رمز المستودع |
| 2 | WHSE_NAME | – | CGSO$CHAR_MR | – | 100 | WHSE_NAME | – | – | – | – | – | CG$PAGE_1 | – | – | اسم المستودع | – | مسمى المستودع |
| 3 | WHSE_NBR | – | CGSO$NUMBER_MR_MD | – | 4 | WHSE_NBR | – | false | – | – | – | – | false | false/false/false | رقم | – | رقم المستودع |
| 4 | IMPR_NBR | – | CGSO$NUMBER_MR | – | 11 | IMPR_NBR | – | – | – | – | – | CG$PAGE_1 | – | – | المالك | – | مسلسل المستورد |
| 5 | LOV_BUT | – | CGSO$LOV_BUT | – | 2 | – | false | true | – | – | – | CG$PAGE_1 | – | – | – | – | – |
| 6 | L_IMP_ARBC_IMPR_NAME2 | – | CGSO$CHAR_MR_DO | – | 200 | – | false | false | – | – | – | CG$PAGE_1 | – | – | اسم المالك | – | الاسم العربي للمستورد |
| 7 | WHSE_RMRKS | – | CGSO$CHAR_MR | – | 200 | WHSE_RMRKS | – | – | – | – | – | CG$PAGE_1 | – | – | ملاحظات | – | ملاحظات |
| 8 | BLDG_CD | – | CGSO$CHAR_MR | – | 20 | BLDG_CD | – | – | – | – | – | – | false | false/false/false | رمز المبنى | BA_BUILDINGS.BLDG_CD | رمز المبنى |
| 9 | PORT_CD | – | CGSO$NUMBER_MR | – | 4 | PORT_CD | – | – | – | – | – | – | false | false/false/false | رمز الجمرك للمستورد | BA_BUILDINGS.PORT_CD | رمز الميناء |


## 5. Relations (master–detail)

**None.** The XML contains 0 `<Relation>` elements. Base-table block(s): `BA_BUILDINGS`, `BA_WAREHOUSES`; the other 4 are control blocks.

## 6. Triggers


### 6.0 Trigger index

| # | Level | Owner | Trigger | Lines (total / active) | Exec. hierarchy | Source | Program units called |
|---|---|---|---|---|---|---|---|
| 1 | Form | FORM | KEY-EDIT | 17 / 14 | default (Override) | XML | – |
| 2 | Form | FORM | KEY-DUPREC | 8 / 6 | default (Override) | XML | – |
| 3 | Form | FORM | PRE-FORM | 33 / 20 | default (Override) | XML | KEY_CONTROL |
| 4 | Form | FORM | WHEN-NEW-FORM-INSTANCE | 111 / 90 | default (Override) | XML | CG$WHEN_NEW_FORM_INSTANCE, CHECK_EDI_MSG_TIMER, CHECK_EDI_ROLE_ID, CHECK_TIMEOUT, TOGGEL_WND |
| 5 | Form | FORM | WHEN-WINDOW-ACTIVATED | 18 / 13 | default (Override) | XML | – |
| 6 | Form | FORM | KEY-ENTQRY | 45 / 40 | default (Override) | XML | – |
| 7 | Form | FORM | ON-ERROR | 36 / 32 | default (Override) | XML | – |
| 8 | Form | FORM | ON-MESSAGE | 32 / 27 | default (Override) | XML | – |
| 9 | Form | FORM | KEY-CLRBLK | 20 / 14 | default (Override) | XML | – |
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
| 20 | Form | FORM | KEY-EXIT | 48 / 42 | default (Override) | XML | KEY_CONTROL |
| 21 | Form | FORM | WHEN-MOUSE-DOWN | 2 / 1 | default (Override) | XML | – |
| 22 | Form | FORM | KEY-EXEQRY | 15 / 11 | default (Override) | XML | – |
| 23 | Form | FORM | KEY-F9 | 26 / 23 | default (Override) | XML | ADJ_FUNS |
| 24 | Form | FORM | WHEN-TIMER-EXPIRED | 47 / 44 | default (Override) | XML | FOR_EDI_MSG, RETURN_MSG, TURN_MSG, WHEN_TIMER_EXPIRED_MSG |
| 25 | Form | FORM | KEY-HELP | 18 / 16 | default (Override) | XML | – |
| 26 | Form | FORM | WHEN-NEW-BLOCK-INSTANCE | 5 / 3 | default (Override) | XML | – |
| 27 | Form | FORM | ON-CLEAR-DETAILS | 10 / 8 | default (Override) | XML | – |
| 28 | Form | FORM | ON-POPULATE-DETAILS | 5 / 3 | default (Override) | XML | – |
| 29 | Form | FORM | KEY-CQUERY | 9 / 7 | default (Override) | XML | – |
| 30 | Form | FORM | KEY-CLRREC | 11 / 9 | default (Override) | XML | – |
| 31 | Form | FORM | KEY-NXTKEY | 6 / 4 | default (Override) | XML | – |
| 32 | Form | FORM | KEY-MENU | 8 / 3 | default (Override) | XML | CGBS$TOGGLE |
| 33 | Form | FORM | KEY-CLRFRM | 19 / 14 | default (Override) | XML | CG$WHEN_NEW_FORM_INSTANCE |
| 34 | Item | EDI_MSG.EDI_MSG_LOVE_BUT | WHEN-BUTTON-PRESSED | 1 / 1 | default (Override) | XML | EDI_MSG_LOV |
| 35 | Item | LSIDE.FN1 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 36 | Item | LSIDE.FN1 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 37 | Item | LSIDE.FN1 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 38 | Item | LSIDE.FN2 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 39 | Item | LSIDE.FN2 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 40 | Item | LSIDE.FN2 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 41 | Item | LSIDE.FN3 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 42 | Item | LSIDE.FN3 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 43 | Item | LSIDE.FN3 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 44 | Item | LSIDE.FN4 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 45 | Item | LSIDE.FN4 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 46 | Item | LSIDE.FN4 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 47 | Item | LSIDE.FN5 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 48 | Item | LSIDE.FN5 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 49 | Item | LSIDE.FN5 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 50 | Item | LSIDE.FN6 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 51 | Item | LSIDE.FN6 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 52 | Item | LSIDE.FN6 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 53 | Item | LSIDE.FN7 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 54 | Item | LSIDE.FN7 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 55 | Item | LSIDE.FN7 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 56 | Item | LSIDE.FN8 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 57 | Item | LSIDE.FN8 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 58 | Item | LSIDE.FN8 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 59 | Item | LSIDE.FN9 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 60 | Item | LSIDE.FN9 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 61 | Item | LSIDE.FN9 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 62 | Item | LSIDE.FN10 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 63 | Item | LSIDE.FN10 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 64 | Item | LSIDE.FN10 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 65 | Item | LSIDE.FN11 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 66 | Item | LSIDE.FN11 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 67 | Item | LSIDE.FN11 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 68 | Item | LSIDE.FN12 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 69 | Item | LSIDE.FN12 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 70 | Item | LSIDE.FN12 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 71 | Item | LSIDE.FN13 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 72 | Item | LSIDE.FN13 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 73 | Item | LSIDE.FN13 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 74 | Item | LSIDE.FN14 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 75 | Item | LSIDE.FN14 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 76 | Item | LSIDE.FN14 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 77 | Item | LSIDE.FN15 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 78 | Item | LSIDE.FN15 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 79 | Item | LSIDE.FN15 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 80 | Item | LSIDE.FN16 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 81 | Item | LSIDE.FN16 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 82 | Item | LSIDE.FN16 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 83 | Item | LSIDE.FN17 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 84 | Item | LSIDE.FN17 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 85 | Item | LSIDE.FN17 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 86 | Item | LSIDE.FN18 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 87 | Item | LSIDE.FN18 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 88 | Item | LSIDE.FN18 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 89 | Item | LSIDE.FN19 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 90 | Item | LSIDE.FN19 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 91 | Item | LSIDE.FN19 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 92 | Item | LSIDE.FN20 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 93 | Item | LSIDE.FN20 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 94 | Item | LSIDE.FN20 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 95 | Item | LSIDE.FN21 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 96 | Item | LSIDE.FN21 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 97 | Item | LSIDE.FN21 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 98 | Item | LSIDE.FN22 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 99 | Item | LSIDE.FN22 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 100 | Item | LSIDE.FN22 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 101 | Item | LSIDE.FN23 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 102 | Item | LSIDE.FN23 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 103 | Item | LSIDE.FN23 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 104 | Item | LSIDE.FN24 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 105 | Item | LSIDE.FN24 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 106 | Item | LSIDE.FN24 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 107 | Item | LSIDE.FN25 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 108 | Item | LSIDE.FN25 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 109 | Item | LSIDE.FN25 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 110 | Item | TITLE.CGSO$CHAR_ARB_ED | KEY-LISTVAL | 1 / 1 | default (Override) | XML | – |
| 111 | Item | TITLE.CGSO$CHAR_ARB_DO_ENB_Y | KEY-LISTVAL | 1 / 1 | default (Override) | XML | – |
| 112 | Item | TITLE.CGSO$CHAR_ARB_MLINE | KEY-LISTVAL | 1 / 1 | default (Override) | XML | – |
| 113 | Item | TITLE.CGSO$CHAR_ARB | KEY-LISTVAL | 1 / 1 | default (Override) | XML | – |
| 114 | Item | TITLE.CGSO$CHAR_ARB_DO | KEY-LISTVAL | 1 / 1 | default (Override) | XML | – |
| 115 | Item | TITLE.SYSTEM_DATE | WHEN-VALIDATE-ITEM | 13 / 12 | default (Override) | XML | – |
| 116 | Block | TOOLBAR | KEY-DOWN | 3 / 3 | default (Override) | XML | – |
| 117 | Block | TOOLBAR | KEY-UP | 3 / 3 | default (Override) | XML | – |
| 118 | Block | TOOLBAR | KEY-NEXT-ITEM | 10 / 10 | Before | XML | EXECUTE_FUNCTION |
| 119 | Item | TOOLBAR.SAVE | WHEN-BUTTON-PRESSED | 15 / 12 | default (Override) | XML | – |
| 120 | Item | TOOLBAR.CLEAR_ALL | WHEN-BUTTON-PRESSED | 4 / 4 | default (Override) | XML | – |
| 121 | Item | TOOLBAR.EXIT | WHEN-BUTTON-PRESSED | 19 / 15 | default (Override) | XML | – |
| 122 | Item | TOOLBAR.EXIT1 | WHEN-BUTTON-PRESSED | 42 / 38 | default (Override) | XML | KEY_CONTROL |
| 123 | Item | TOOLBAR.ENTER | WHEN-BUTTON-PRESSED | 26 / 24 | default (Override) | XML | – |
| 124 | Item | TOOLBAR.EXECUTE | WHEN-BUTTON-PRESSED | 1 / 1 | default (Override) | XML | – |
| 125 | Item | TOOLBAR.REMOVE | WHEN-BUTTON-PRESSED | 1 / 1 | default (Override) | XML | – |
| 126 | Item | TOOLBAR.LIST_VALUE | WHEN-BUTTON-PRESSED | 1 / 1 | default (Override) | XML | – |
| 127 | Item | TOOLBAR.HELP | WHEN-BUTTON-PRESSED | 1 / 1 | default (Override) | XML | – |
| 128 | Item | TOOLBAR.LAST_REC | WHEN-BUTTON-PRESSED | 1 / 1 | default (Override) | XML | – |
| 129 | Item | TOOLBAR.RE_ENTER_QUERY | WHEN-BUTTON-PRESSED | 6 / 6 | default (Override) | XML | – |
| 130 | Item | TOOLBAR.FIRST_REC | WHEN-BUTTON-PRESSED | 1 / 1 | default (Override) | XML | – |
| 131 | Item | TOOLBAR.PAGE_UP | WHEN-BUTTON-PRESSED | 1 / 1 | default (Override) | XML | – |
| 132 | Item | TOOLBAR.PAGE_DOWN | WHEN-BUTTON-PRESSED | 1 / 1 | default (Override) | XML | – |
| 133 | Item | TOOLBAR.FUN_BUT | WHEN-MOUSE-UP | 15 / 12 | default (Override) | XML | – |
| 134 | Item | TOOLBAR.FUN_BUT | WHEN-MOUSE-DOWN | 13 / 10 | default (Override) | XML | ADJ_FUNS |
| 135 | Block | BA_BUILDINGS | ON-ERROR | 96 / 74 | default (Override) | XML | CGTE$CHECK_CONSTRAINT_VIO |
| 136 | Block | BA_BUILDINGS | POST-QUERY | 34 / 29 | default (Override) | XML | CG$SPSS1600_GLOBALS, CGFK$QRY_BA_BUILDINGS_BB_SDP_F |
| 137 | Block | BA_BUILDINGS | PRE-QUERY | 61 / 52 | default (Override) | XML | CG$SPSS1600_GLOBALS |
| 138 | Block | BA_BUILDINGS | KEY-DELREC | 49 / 17 | default (Override) | XML | CGRI$CHK_BA_BUILDINGS |
| 139 | Block | BA_BUILDINGS | KEY-HELP | 32 / 30 | default (Override) | XML | – |
| 140 | Block | BA_BUILDINGS | PRE-DELETE | 9 / 9 | default (Override) | XML | – |
| 141 | Block | BA_BUILDINGS | PRE-INSERT | 9 / 9 | default (Override) | XML | – |
| 142 | Block | BA_BUILDINGS | PRE-UPDATE | 9 / 9 | default (Override) | XML | – |
| 143 | Block | BA_BUILDINGS | WHEN-CREATE-RECORD | 14 / 12 | default (Override) | XML | – |
| 144 | Item | BA_BUILDINGS.PORT_CD | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 145 | Item | BA_BUILDINGS.PORT_CD | WHEN-VALIDATE-ITEM | 17 / 15 | default (Override) | XML | CGFK$CHK_BA_BUILDINGS_BB_SDP_F |
| 146 | Item | BA_BUILDINGS.PORT_CD2 | WHEN-BUTTON-PRESSED | 6 / 4 | default (Override) | XML | – |
| 147 | Item | BA_BUILDINGS.L_SDP_PORT_NAME | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 148 | Item | BA_BUILDINGS.BLDG_CD | WHEN-VALIDATE-ITEM | 8 / 7 | default (Override) | XML | – |
| 149 | Item | BA_BUILDINGS.BLDG_NAME | WHEN-NEW-ITEM-INSTANCE | 27 / 21 | default (Override) | XML | – |
| 150 | Block | BA_WAREHOUSES | POST-QUERY | 27 / 22 | default (Override) | XML | CG$SPSS1600_GLOBALS, CGFK$QRY_BA_WAREHOUSES_BW_IMP_ |
| 151 | Block | BA_WAREHOUSES | PRE-QUERY | 56 / 47 | default (Override) | XML | CG$SPSS1600_GLOBALS |
| 152 | Block | BA_WAREHOUSES | PRE-INSERT | 35 / 30 | default (Override) | XML | CGSF$CLRLU_BA_WAREHOUSES_BW_IM, CGSP$DERIVE_BA_WAREHOUSES_WHSE |
| 153 | Block | BA_WAREHOUSES | PRE-UPDATE | 21 / 19 | default (Override) | XML | CGSF$CLRLU_BA_WAREHOUSES_BW_IM |
| 154 | Block | BA_WAREHOUSES | KEY-DELREC | 48 / 17 | default (Override) | XML | CGRI$CHK_BA_WAREHOUSES |
| 155 | Block | BA_WAREHOUSES | ON-ERROR | 84 / 62 | default (Override) | XML | CGTE$CHECK_CONSTRAINT_VIO |
| 156 | Block | BA_WAREHOUSES | KEY-HELP | 32 / 30 | default (Override) | XML | – |
| 157 | Block | BA_WAREHOUSES | PRE-DELETE | 9 / 9 | default (Override) | XML | – |
| 158 | Item | BA_WAREHOUSES.WHSE_CD | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 159 | Item | BA_WAREHOUSES.WHSE_CD | WHEN-VALIDATE-ITEM | 20 / 18 | default (Override) | XML | CGUV$CHK_BW_PK |
| 160 | Item | BA_WAREHOUSES.WHSE_NAME | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 161 | Item | BA_WAREHOUSES.IMPR_NBR | KEY-LISTVAL | 38 / 35 | default (Override) | XML | LOV_IMPR |
| 162 | Item | BA_WAREHOUSES.IMPR_NBR | WHEN-VALIDATE-ITEM | 33 / 28 | default (Override) | XML | CGFK$CHK_BA_WAREHOUSES_BW_IMP_, CGSF$CLRLU_BA_WAREHOUSES_BW_IM |
| 163 | Item | BA_WAREHOUSES.IMPR_NBR | KEY-NEXT-ITEM | 3 / 3 | default (Override) | XML | – |
| 164 | Item | BA_WAREHOUSES.LOV_BUT | WHEN-BUTTON-PRESSED | 6 / 4 | default (Override) | XML | LOV_IMPR |
| 165 | Item | BA_WAREHOUSES.WHSE_RMRKS | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 166 | Item | BA_WAREHOUSES.BLDG_CD | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 167 | Item | BA_WAREHOUSES.PORT_CD | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 168 | Item | BA_WAREHOUSES.PORT_CD | WHEN-VALIDATE-ITEM | 15 / 13 | default (Override) | XML | CGSF$CLRLU_BA_WAREHOUSES_BW_IM |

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
- Lines: 33 total / 20 active (non-blank, non-comment)
- Built-ins: FORMS_DDL, SET_APPLICATION_PROPERTY, SET_WINDOW_PROPERTY
- Program units (form): KEY_CONTROL
- Library / DB package calls: CGHP$PRE_FORM, KEY_CONTROL.FOUND_KEY, WIN_API_SESSION.CHANGE_MDI_ICON, WIN_API_SESSION.TIMEOUT_DELETE_TIMER, WIN_API_UTILITY.GET_ACTIVE_WINDOW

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
/* CGAP$TES_SEQUENCE_BEFORE */
	Win_API_Session.Timeout_Delete_Timer;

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
- Lines: 111 total / 90 active (non-blank, non-comment)
- Built-ins: CREATE_TIMER, FIND_TIMER, GET_VIEW_PROPERTY, GET_WINDOW_PROPERTY, ID_NULL, SET_ITEM_PROPERTY, SET_TIMER, SET_VIEW_PROPERTY, SET_WINDOW_PROPERTY
- Program units (form): CG$WHEN_NEW_FORM_INSTANCE, CHECK_EDI_MSG_TIMER, CHECK_EDI_ROLE_ID, CHECK_TIMEOUT, TOGGEL_WND
- Library / DB package calls: CGBS2$.SET_COORD_STYLE, CGBS2$.SET_QRY_ON_ENTRY, CGTE$OTHER_EXCEPTIONS, GNRL.GET_CUSTOMS_SETTING, SEC_DLL.ISWNDCAPTIONDISPLAYED, TMPLT.ENB_DIS_FUN_BUT, TMPLT.LOAD_FUNCTIONS, WIN_API_SESSION.TIMEOUT_START_TIMER, WIN_API_UTILITY.GET_ACTIVE_WINDOW

```plsql
/* CGAP$TES_SEQUENCE_BEFORE */
DECLARE
	cust_clk Timer;
  SYSTEM_DATE   VARCHAR2(20);
  SDATE1  DATE;
	--V_FUN_ITEM_REC 	TMPLT.CUR_Fun_Items%ROWTYPE;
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

	Set_View_Property('EDI_MSG', VISIBLE, PROPERTY_FALSE);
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
-- -----------------------------------------------------------------------------------------------------------
IF CHECK_EDI_ROLE_ID(:PARAMETER.P_CURR_PORT_CD,:PARAMETER.P_USER_ID) = TRUE THEN
IF CHECK_EDI_MSG_TIMER = TRUE THEN
	DECLARE
			TIMER_ID  TIMER;
			V_VAR_VALUE					VARCHAR2(200);
			V_VAR_VALUE_RETURN	VARCHAR2(200);
	BEGIN
		V_VAR_VALUE 				:= GNRL.GET_CUSTOMS_SETTING('EDI_MSG_TIMER',30);
		V_VAR_VALUE_RETURN 	:= GNRL.GET_CUSTOMS_SETTING('MSG_DISPLAY_PERIOD',30);

		IF (V_VAR_VALUE IS NOT NULL AND V_VAR_VALUE_RETURN IS NOT NULL) AND
			 (V_VAR_VALUE > 0 AND V_VAR_VALUE_RETURN > 0) THEN

		TIMER_ID := Find_Timer('EDI_MSG');
	  IF Id_Null(TIMER_ID) THEN
	   		TIMER_ID := CREATE_TIMER('EDI_MSG',V_VAR_VALUE, REPEAT);
	 	ELSE
	   		Set_Timer(TIMER_ID,1, REPEAT);
	 	END IF;

	 	TIMER_ID := Find_Timer('RETURN_EDI_MSG');
	  IF Id_Null(TIMER_ID) THEN
	   		TIMER_ID := CREATE_TIMER('RETURN_EDI_MSG',V_VAR_VALUE_RETURN, REPEAT);
	 	ELSE
	   		Set_Timer(TIMER_ID,1, REPEAT);
	 	END IF;
		END IF;
	END;
END IF;
END IF;
	:GLOBAL.G_TIME_OUT := 0;
	:GLOBAL.TIMER 		 :=	0;
	:global.item_name		:= NULL;


END;

/* CGGN$CALL_GENERATOR_CODE */
/* execute the when-new-form-instance code that was created by forms generator */
BEGIN
  CGBS2$.SET_COORD_STYLE( 'F' );
  CGBS2$.SET_QRY_ON_ENTRY( 'Y' );
  BEGIN
    CG$WHEN_NEW_FORM_INSTANCE;
  EXCEPTION
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
END;

BEGIN
	:global.Exec_Query_Now := 0;
	:GLOBAL.PORT_CD :=NULL;
      :GLOBAL.BLDG_CD :=NULL;
END;
```

#### FORM · WHEN-WINDOW-ACTIVATED

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override)
- Lines: 18 total / 13 active (non-blank, non-comment)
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

 	:title.user_name 		:= :PARAMETER.P_USER_NAME;
	:title.SCREEN_NAME 	:= :PARAMETER.P_MODULE_NAME;
	:title.SYSTEM_DATE 	:= HIJDATE.Cur_Hij_Date;


	SET_VIEW_PROPERTY('TOOLBAR', visible, property_true);
	SET_VIEW_PROPERTY('TOOLBAR', display_position, x,y);
	SET_VIEW_PROPERTY ('TITLE', visible, property_true);
	TMPLT.ENB_DIS_FUN_BUT;

end;
```

#### FORM · KEY-ENTQRY

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override)
- Lines: 45 total / 40 active (non-blank, non-comment)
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
/* CGBS$KEY_ENTQRY_FRM_MODIFIED */
/* Check if query is allowed to avoid unnecessary coordination */
BEGIN
NULL;
END;
```

#### FORM · ON-ERROR

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override)
- Lines: 36 total / 32 active (non-blank, non-comment)
- Built-ins: CREATE_TIMER, DBMS_ERROR_CODE, DELETE_TIMER, ERROR_CODE, ERROR_TEXT, ERROR_TYPE, FIND_ALERT, FIND_TIMER, ID_NULL, MESSAGE, SET_ALERT_PROPERTY, SHOW_ALERT
- Program units (form): –
- Library / DB package calls: ERR_DB.GET_LAST_ERROR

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

	 IF DBMS_ERROR_CODE = ERR_DB.GET_DB_ERR_CD THEN
		MsgTxt := ERR_DB.GET_LAST_ERROR;
	 ELSE
		MsgTxt := errtyp||'-'||TO_CHAR(errnum)||': '||errtxt;
	 END IF;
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
- Lines: 20 total / 14 active (non-blank, non-comment)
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
/* CGBS$KEY_CLRBLK_FRM_MODIFIED */
/* Perform checks prior to clearing block */
BEGIN
NULL;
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
- Lines: 48 total / 42 active (non-blank, non-comment)
- Built-ins: EXIT_FORM, GET_ITEM_PROPERTY, SET_FORM_PROPERTY, SET_ITEM_PROPERTY
- Program units (form): KEY_CONTROL
- Library / DB package calls: KEY_CONTROL.FOUND_KEY, TMPLT.ENB_DIS_FUN_BUT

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
- Lines: 15 total / 11 active (non-blank, non-comment)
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
/* CGBS$KEY_EXEQRY_FRM_MODIFIED */
/* Check if query is allowed to avoid unnecessary coordination */
BEGIN
NULL;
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
- Lines: 47 total / 44 active (non-blank, non-comment)
- Built-ins: BELL, COPY, DELETE_TIMER, EXIT_FORM, FIND_TIMER, GET_APPLICATION_PROPERTY, GO_ITEM, NAME_IN, RAISE FORM_TRIGGER_FAILURE
- Program units (form): FOR_EDI_MSG, RETURN_MSG, TURN_MSG, WHEN_TIMER_EXPIRED_MSG
- Library / DB package calls: WIN_API_SESSION.TIMEOUT_DELETE_TIMER, WIN_API_SESSION.TIMEOUT_GET_INACTIVE_TIME

```plsql
/* CGAP$TES_SEQUENCE_BEFORE */
DECLARE
	THE_TIMER VARCHAR2(40) := GET_APPLICATION_PROPERTY(TIMER_NAME);
	TIMER_ID TIMER;
	v_inactive_time NUMBER;
	V_msg_count			NUMBER;
	RET							NUMBER;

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
	ELSIF THE_TIMER = 'EDI_MSG' THEN
			for_edi_msg(V_msg_count);
			IF V_msg_count > 0 THEN
					BELL;BELL;BELL;BELL;
					:EDI_MSG.EDI_MSG_TXT := 'توجد رسائل بعدد '|| V_msg_count ||' مطلوب اتخاذ اجراءات عليها';
					TURN_MSG;
				end if;
	ELSIF THE_TIMER = 'RETURN_EDI_MSG' THEN
					RETURN_MSG;
	END IF;
		WHEN_TIMER_EXPIRED_MSG;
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

#### FORM · WHEN-NEW-BLOCK-INSTANCE

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 5 total / 3 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: CGBS$.NEW_BLOCK

```plsql
/* CGBS$WHEN_NEW_BLOCK_INSTANCE */
/* ensure the current canvas is correctly coordinated */
BEGIN
  CGBS$.NEW_BLOCK( :SYSTEM.CURSOR_BLOCK, :GLOBAL.CG$QUERY_MODE);
END;
```

#### FORM · ON-CLEAR-DETAILS

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 10 total / 8 active (non-blank, non-comment)
- Built-ins: FORM_FAILURE, RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: CGBS$.CLEAR_MASTER_DETAIL

```plsql
/* CGBS$ON_CLEAR_DETAILS */
/* clear all detail blocks for the given master block */
BEGIN
  IF (FORM_FAILURE AND :SYSTEM.COORDINATION_OPERATION IN ('MOUSE', 'DUPLICATE_RECORD')) THEN
    RAISE FORM_TRIGGER_FAILURE;
  END IF;
  IF (:SYSTEM.MASTER_BLOCK = :SYSTEM.TRIGGER_BLOCK) THEN
    CGBS$.CLEAR_MASTER_DETAIL( :SYSTEM.MASTER_BLOCK, :SYSTEM.COORDINATION_OPERATION );
  END IF;
END;
```

#### FORM · ON-POPULATE-DETAILS

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 5 total / 3 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: CGBS$.QUERY_DETAILS

```plsql
/* CGBS$ON_POPULATE_DETAILS */
/* query all detail blocks for the given master block */
BEGIN
  CGBS$.QUERY_DETAILS( :SYSTEM.CURSOR_BLOCK, :GLOBAL.CG$QUERY_MODE );
END;
```

#### FORM · KEY-CQUERY

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override) · Fire in query: true
- Lines: 9 total / 7 active (non-blank, non-comment)
- Built-ins: GET_BLOCK_PROPERTY
- Program units (form): –
- Library / DB package calls: CGBS$.DO_KEYQRY, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE

```plsql
/* CGBS$KEY_CQUERY_FRM */
/* Check if query is allowed to avoid unnecessary coordination */
BEGIN
  IF (get_block_property( :SYSTEM.TRIGGER_BLOCK, QUERY_ALLOWED) = 'FALSE') THEN
    Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(37, 'Query not allowed in this block'), 'E', 'OFG', 37);
    Des$Form_errors.RAISE_FAILURE;
  END IF;
  CGBS$.DO_KEYQRY( :SYSTEM.TRIGGER_BLOCK, 'COUNT_QUERY', :SYSTEM.MODE);
END;
```

#### FORM · KEY-CLRREC

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override) · Fire in query: true
- Lines: 11 total / 9 active (non-blank, non-comment)
- Built-ins: CLEAR_RECORD, RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: CGBS2$.DO_COMMIT_DIALOGUE, CGBS2$.IS_COMMIT_NEEDED, CGBS2$.IS_RECORD_DIRTY

```plsql
/* CGBS$KEY_CLRREC */
/* Avoid clearing details if current row is new and invalid */
BEGIN
  IF ( CGBS2$.IS_RECORD_DIRTY(:SYSTEM.TRIGGER_BLOCK) ) THEN
    RAISE FORM_TRIGGER_FAILURE;
  END IF;
  IF (:SYSTEM.BLOCK_STATUS = 'CHANGED' OR CGBS2$.IS_COMMIT_NEEDED( :SYSTEM.TRIGGER_BLOCK ) ) THEN
    CGBS2$.DO_COMMIT_DIALOGUE;
  END IF;
  clear_record;
END;
```

#### FORM · KEY-NXTKEY

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 6 total / 4 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE

```plsql
/* CGBS$DISABLE_NXTKEY */
/* Disable KEY-NXTKEY for the whole form */
BEGIN
  Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(30, 'Key not valid in this context'), 'E', 'OFG', 30);
  Des$Form_errors.RAISE_FAILURE;
END;
```

#### FORM · KEY-MENU

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 8 total / 3 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): CGBS$TOGGLE
- Library / DB package calls: –

```plsql
/* CGBS$TOGGLE_QUERY_MODE */
/* This changes the mode of block synchronization so that if it is */
/* currently ON, then it is changed to OFF, and vice-versa.        */
/* It also queries the dependent blocks as appropriate for the     */
/* new mode.                                                       */
BEGIN
  CGBS$TOGGLE( :GLOBAL.CG$QUERY_MODE );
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

#### BA_BUILDINGS · ON-ERROR

- Level: Block · Owner: `BA_BUILDINGS` · Execution hierarchy: default (Override)
- Lines: 96 total / 74 active (non-blank, non-comment)
- Built-ins: DBMS_ERROR_CODE, DBMS_ERROR_TEXT, ERROR_CODE, ERROR_TEXT, ERROR_TYPE
- Program units (form): CGTE$CHECK_CONSTRAINT_VIO
- Library / DB package calls: CGTE$POP_ERROR_STACK, CGTE$STRIP_CONSTRAINT, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
BEGIN
  DECLARE
    err_code        CONSTANT NUMBER         := ERROR_CODE;
    err_type        CONSTANT VARCHAR2(3)    := ERROR_TYPE;
    server_err               NUMBER         := abs(DBMS_ERROR_CODE);
    server_msg               VARCHAR2(2000) := DBMS_ERROR_TEXT;
    constraint_name          VARCHAR2(61);
  BEGIN
  	IF server_err = 1031 THEN
IF (err_type = 'FRM' AND
        err_code = 40508 ) THEN
Des$Form_errors.PUSH('ليس لديك صلاحية الادخال ' ,'E', 'OFG',0);
END IF;
IF (err_type = 'FRM' AND
        err_code = 40509 ) THEN
Des$Form_errors.PUSH('ليس لديك صلاحية التعديل' ,'E', 'OFG',0);
END IF;
IF (err_type = 'FRM' AND
        err_code = 40510 ) THEN
Des$Form_errors.PUSH('ليس لديك صلاحية الحذف' ,'E', 'OFG',0);
END IF;
END IF;
  END;
  END;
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
        IF (constraint_name = 'BB_SDP_FK') THEN
          Des$Form_errors.PUSH('رمز الجمرك غير صحيح', 'E', 'OFG', 0);
        ELSE
          Des$Form_errors.PUSH(server_msg, 'I', 'OFG', 0);
        END IF;
        Des$Form_errors.RAISE_FAILURE;
      END IF;

      /* FK - Child record found */
      IF (server_err = 2292) THEN
        IF (err_code = 40510) THEN
          IF (constraint_name = 'BW_BB_FK') THEN
            Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists', 'BA_BUILDINGS','BA_WAREHOUSES' ), 'E', 'OFG', 5);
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

#### BA_BUILDINGS · POST-QUERY

- Level: Block · Owner: `BA_BUILDINGS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 34 total / 29 active (non-blank, non-comment)
- Built-ins: NAME_IN, SET_BLOCK_PROPERTY, SET_RECORD_PROPERTY
- Program units (form): CG$SPSS1600_GLOBALS, CGFK$QRY_BA_BUILDINGS_BB_SDP_F
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.PUSH

```plsql
BEGIN
	IF :global.Exec_Query_Now = 1
	 THEN
	:global.Exec_Query_Now := 0;
	:GLOBAL.PORT_CD :=NULL;
      :GLOBAL.BLDG_CD :=NULL;
     	END IF;
END;
/* CGFK$QRY_LOOKUP_DATA */
/* Query lookup data for the foreign key(s) */
BEGIN
  IF (name_in('BA_BUILDINGS.PORT_CD') IS NOT NULL) THEN
    BEGIN
      CGFK$QRY_BA_BUILDINGS_BB_SDP_F(
        :BA_BUILDINGS.L_SDP_PORT_NAME    /* MOD: Value in Item :BA_BUILDINGS.L_SDP_PORT_NAME.                                                                                                                                                 */
       ,:BA_BUILDINGS.PORT_CD        );  /* IN : Value in Item :BA_BUILDINGS.PORT_CD.                                                                                                                                                         */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('رمز الجمرك غير صحيح', 'E', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
    SET_RECORD_PROPERTY(:SYSTEM.TRIGGER_RECORD, 'BA_BUILDINGS', STATUS ,                 QUERY_STATUS);
  END IF;
END;

/* CGFK$RESET_BLOCK_WHERE_CLAUSE */
/* Resets block where clause */
BEGIN
  IF (CG$SPSS1600_GLOBALS.BA_BUILDINGS_WHERE <> 'first_time') THEN
    set_block_property('BA_BUILDINGS', DEFAULT_WHERE, CG$SPSS1600_GLOBALS.BA_BUILDINGS_WHERE);
    CG$SPSS1600_GLOBALS.BA_BUILDINGS_WHERE := 'first_time';
  END IF;
END;
```

#### BA_BUILDINGS · PRE-QUERY

- Level: Block · Owner: `BA_BUILDINGS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 61 total / 52 active (non-blank, non-comment)
- Built-ins: FIND_BLOCK, GET_BLOCK_PROPERTY, NAME_IN, SET_BLOCK_PROPERTY
- Program units (form): CG$SPSS1600_GLOBALS
- Library / DB package calls: CG$SPSS1600_GLOBALS.BA_BUILDINGS_WHERE, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE

```plsql
BEGIN
IF :global.Exec_Query_Now = 1 THEN
	     :BA_BUILDINGS.PORT_CD := :GLOBAL.PORT_CD;
	     :BA_BUILDINGS.BLDG_CD := :GLOBAL.BLDG_CD;
    END IF;
END;
/* CGFK$DEFAULT_WHERE */
/* Add restrictive query on FK items if value(s) entered in non-table items    */
/* and/or if there are items which may contain nulls as valid values.  Code to */
/* restrict the query is added to the default where clause of the block.       */
BEGIN
  DECLARE
    block_id   Block := find_block('BA_BUILDINGS');
    sub_where  VARCHAR2(4000) := NULL;
    def_where  VARCHAR2(4000) := NULL;
    r_string   VARCHAR2(512) := NULL;

    FUNCTION add_and(
      P_WHERE IN VARCHAR2
    ) RETURN VARCHAR2 IS
    BEGIN
      IF (nvl( length(P_WHERE), 0) != 0) THEN
        RETURN( P_WHERE || ' AND ');
      ELSE
        RETURN( P_WHERE );
      END IF;
    END;

  BEGIN
    IF ( CG$SPSS1600_GLOBALS.BA_BUILDINGS_WHERE = 'first_time') THEN
      CG$SPSS1600_GLOBALS.BA_BUILDINGS_WHERE := get_block_property(block_id, DEFAULT_WHERE);
    END IF;
    def_where := CG$SPSS1600_GLOBALS.BA_BUILDINGS_WHERE;

    sub_where := NULL;
    r_string := NAME_IN('BA_BUILDINGS.L_SDP_PORT_NAME');
    IF (r_string IS NOT NULL) THEN
      BEGIN
        IF substr(r_string, 1,1) IN ('<','>','=') THEN
          sub_where := add_and( sub_where ) || '(PORT_NAME '|| r_string || ')';
        ELSIF substr(r_string, 1,1) ='#' THEN
          sub_where := add_and( sub_where ) || '(PORT_NAME '|| substr(r_string,2) || ')';
        ELSIF instr(r_string, '%') <> 0 THEN
          sub_where := add_and( sub_where ) || '(PORT_NAME LIKE '''|| replace(r_string,'''','''''') || ''')';
        ELSE
          sub_where := add_and( sub_where ) || '(PORT_NAME ='''|| replace(r_string,'''','''''') || ''')';
        END IF;
      END;
    END IF;
    IF (sub_where IS NOT NULL) THEN
      def_where := add_and( def_where ) || '((PORT_CD) IN '||'(SELECT PORT_CD '||'FROM SD_PORTS WHERE '|| sub_where || '))';
    END IF;

    set_block_property(block_id, DEFAULT_WHERE, def_where);

  EXCEPTION
    WHEN VALUE_ERROR THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(33, 'Query criteria too complex - simplify and re-query'), 'E', 'OFG', 33);
      Des$Form_errors.RAISE_FAILURE;
  END;
END;
```

#### BA_BUILDINGS · KEY-DELREC

- Level: Block · Owner: `BA_BUILDINGS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 49 total / 17 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): CGRI$CHK_BA_BUILDINGS
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, TMPLT.KEY_DELETE_RECORD

```plsql
/* CGRI$CHECK_ON_DELETE */
/* This checks that the user is allowed to delete the current row, */
/* prior to removing it,  according to any referential integrity   */
/* rules held in the database design.                              */
BEGIN
  BEGIN
    CGRI$CHK_BA_BUILDINGS(
      TRUE                     /* IN : Check FKs validated in BOTH (client/server)?                                                                                                                                                           */
     ,:BA_BUILDINGS.BLDG_CD    /* IN : Item value                                                                                                                                                                                             */
     ,:BA_BUILDINGS.PORT_CD);  /* IN : Item value                                                                                                                                                                                             */
  EXCEPTION
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
END;

/* CGGN$KEY_DELREC_MODIFIED */
/* Perform the key's standard functionality */
BEGIN
NULL;
END;

BEGIN
/*DECLARE
	RET NUMBER;
	PROP VARCHAR2(10);
	PROP1 VARCHAR2(10);
BEGIN
	PROP1 := GET_ITEM_PROPERTY('REMOVE',ENABLED);
  PROP := GET_ITEM_PROPERTY('UPDATE',VISIBLE);
IF PROP = 'FALSE' THEN
       NULL;
  ELSIF :SYSTEM.RECORD_STATUS !='NEW' AND PROP = 'TRUE' AND PROP1 = 'TRUE' THEN
    BEGIN
	    --RET := STR.DispAlert('هل أنت متأكد من عملية الحذف','WARNING');
	    RET := STR.DISPARBMSG(18,5,'CONFIRM');
       IF RET = ALERT_BUTTON1 THEN
   	       Delete_record;
  	       COMMIT;
         ELSIF RET = ALERT_BUTTON2 THEN
           NULL;
       END IF;
    END;
END IF;

END;*/

 TMPLT.KEY_DELETE_RECORD;
END;
```

#### BA_BUILDINGS · KEY-HELP

- Level: Block · Owner: `BA_BUILDINGS` · Execution hierarchy: default (Override) · Fire in query: true
- Lines: 32 total / 30 active (non-blank, non-comment)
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

#### BA_BUILDINGS · PRE-DELETE

- Level: Block · Owner: `BA_BUILDINGS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 9 total / 9 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: ACTIVITY.ADD_ACTIVITY

```plsql
DECLARE
actv_ret BOOLEAN;
BEGIN
actv_ret := activity.ADD_ACTIVITY(18, 17, 3, :BA_BUILDINGS.PORT_CD||'!'||:BA_BUILDINGS.BLDG_CD);
IF  actv_ret = FALSE
THEN
 RAISE form_trigger_failure;
END IF;
END;
```

#### BA_BUILDINGS · PRE-INSERT

- Level: Block · Owner: `BA_BUILDINGS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 9 total / 9 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: ACTIVITY.ADD_ACTIVITY

```plsql
DECLARE
actv_ret BOOLEAN;
BEGIN
actv_ret := activity.ADD_ACTIVITY(18, 17, 1, :BA_BUILDINGS.PORT_CD||'!'||:BA_BUILDINGS.BLDG_CD);
IF  actv_ret = FALSE
THEN
 RAISE form_trigger_failure;
END IF;
END;
```

#### BA_BUILDINGS · PRE-UPDATE

- Level: Block · Owner: `BA_BUILDINGS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 9 total / 9 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: ACTIVITY.ADD_ACTIVITY

```plsql
DECLARE
actv_ret BOOLEAN;
BEGIN
actv_ret := activity.ADD_ACTIVITY(18, 17, 2, :BA_BUILDINGS.PORT_CD||'!'||:BA_BUILDINGS.BLDG_CD);
IF  actv_ret = FALSE
THEN
 RAISE form_trigger_failure;
END IF;
END;
```

#### BA_BUILDINGS · WHEN-CREATE-RECORD

- Level: Block · Owner: `BA_BUILDINGS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 14 total / 12 active (non-blank, non-comment)
- Built-ins: SET_ITEM_PROPERTY
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
BEGIN
:BA_BUILDINGS.PORT_CD    := :PARAMETER.P_CURR_PORT_CD;
set_item_property('BA_BUILDINGS.port_cd',enabled,property_false);
SELECT PORT_NAME INTO :L_SDP_PORT_NAME
FROM SD_PORTS
WHERE PORT_CD = :BA_BUILDINGS.PORT_CD;

EXCEPTION
	WHEN NO_DATA_FOUND THEN NULL;
END;

:BA_BUILDINGS.PORT_CD    := :PARAMETER.P_CURR_PORT_CD;
END;
```

#### BA_WAREHOUSES · POST-QUERY

- Level: Block · Owner: `BA_WAREHOUSES` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 27 total / 22 active (non-blank, non-comment)
- Built-ins: NAME_IN, SET_BLOCK_PROPERTY, SET_RECORD_PROPERTY
- Program units (form): CG$SPSS1600_GLOBALS, CGFK$QRY_BA_WAREHOUSES_BW_IMP_
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, STR.DISPARBMSG

```plsql
/* CGFK$QRY_LOOKUP_DATA */
/* Query lookup data for the foreign key(s) */
BEGIN
  IF (name_in('BA_WAREHOUSES.IMPR_NBR') IS NOT NULL AND name_in('BA_WAREHOUSES.PORT_CD') IS NOT NULL) THEN
    BEGIN
      CGFK$QRY_BA_WAREHOUSES_BW_IMP_(
        :BA_WAREHOUSES.L_IMP_ARBC_IMPR_NAME2    /* MOD: Value in Item :BA_WAREHOUSES.L_IMP_ARBC_IMPR_NAME2.                                                                                                                                   */
       ,:BA_WAREHOUSES.IMPR_NBR                 /* IN : Value in Item :BA_WAREHOUSES.IMPR_NBR.                                                                                                                                                */
       ,:BA_WAREHOUSES.PORT_CD              );  /* IN : Value in Item :BA_WAREHOUSES.PORT_CD.                                                                                                                                                 */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        --Des$Form_errors.PUSH('لا يوجد مستورد بهذا الرقم', 'E', 'OFG', 0);
	  STR.DISPARBMSG(18,220,'ERROR');
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
    SET_RECORD_PROPERTY(:SYSTEM.TRIGGER_RECORD, 'BA_WAREHOUSES', STATUS ,                 QUERY_STATUS);
  END IF;
END;
/* CGFK$RESET_BLOCK_WHERE_CLAUSE */
/* Resets block where clause */
BEGIN
  IF (CG$SPSS1600_GLOBALS.BA_WAREHOUSES_WHERE <> 'first_time') THEN
    set_block_property('BA_WAREHOUSES', DEFAULT_WHERE, CG$SPSS1600_GLOBALS.BA_WAREHOUSES_WHERE);
    CG$SPSS1600_GLOBALS.BA_WAREHOUSES_WHERE := 'first_time';
  END IF;
END;
```

#### BA_WAREHOUSES · PRE-QUERY

- Level: Block · Owner: `BA_WAREHOUSES` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 56 total / 47 active (non-blank, non-comment)
- Built-ins: FIND_BLOCK, GET_BLOCK_PROPERTY, NAME_IN, SET_BLOCK_PROPERTY
- Program units (form): CG$SPSS1600_GLOBALS
- Library / DB package calls: CG$SPSS1600_GLOBALS.BA_WAREHOUSES_WHERE, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE

```plsql
/* CGFK$DEFAULT_WHERE */
/* Add restrictive query on FK items if value(s) entered in non-table items    */
/* and/or if there are items which may contain nulls as valid values.  Code to */
/* restrict the query is added to the default where clause of the block.       */
BEGIN
  DECLARE
    block_id   Block := find_block('BA_WAREHOUSES');
    sub_where  VARCHAR2(4000) := NULL;
    def_where  VARCHAR2(4000) := NULL;
    r_string   VARCHAR2(512) := NULL;

    FUNCTION add_and(
      P_WHERE IN VARCHAR2
    ) RETURN VARCHAR2 IS
    BEGIN
      IF (nvl( length(P_WHERE), 0) != 0) THEN
        RETURN( P_WHERE || ' AND ');
      ELSE
        RETURN( P_WHERE );
      END IF;
    END;

  BEGIN
    IF ( CG$SPSS1600_GLOBALS.BA_WAREHOUSES_WHERE = 'first_time') THEN
      CG$SPSS1600_GLOBALS.BA_WAREHOUSES_WHERE := get_block_property(block_id, DEFAULT_WHERE);
    END IF;
    def_where := CG$SPSS1600_GLOBALS.BA_WAREHOUSES_WHERE;

    sub_where := NULL;
    r_string := NAME_IN('BA_WAREHOUSES.L_IMP_ARBC_IMPR_NAME2');
    IF (r_string IS NOT NULL) THEN
      BEGIN
        IF substr(r_string, 1,1) IN ('<','>','=') THEN
          sub_where := add_and( sub_where ) || '(ARBC_IMPR_NAME '|| r_string || ')';
        ELSIF substr(r_string, 1,1) ='#' THEN
          sub_where := add_and( sub_where ) || '(ARBC_IMPR_NAME '|| substr(r_string,2) || ')';
        ELSIF instr(r_string, '%') <> 0 THEN
          sub_where := add_and( sub_where ) || '(ARBC_IMPR_NAME LIKE '''|| replace(r_string,'''','''''') || ''')';
        ELSE
          sub_where := add_and( sub_where ) || '(ARBC_IMPR_NAME ='''|| replace(r_string,'''','''''') || ''')';
        END IF;
      END;
    END IF;
    IF (sub_where IS NOT NULL) THEN
      def_where := add_and( def_where ) || '((nvl(to_char(IMPR_NBR), ''CG$NULL''), nvl(to_char(PORT_CD), ''CG$NULL'')) IN '||'(SELECT nvl(to_char(IMPR_NBR), ''CG$NULL''), nvl(to_char(PORT_CD), ''CG$NULL'') '||'FROM IMPORTERS WHERE '||
          sub_where || '))';
    END IF;

    set_block_property(block_id, DEFAULT_WHERE, def_where);

  EXCEPTION
    WHEN VALUE_ERROR THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(33, 'Query criteria too complex - simplify and re-query'), 'E', 'OFG', 33);
      Des$Form_errors.RAISE_FAILURE;
  END;
END;
```

#### BA_WAREHOUSES · PRE-INSERT

- Level: Block · Owner: `BA_WAREHOUSES` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 35 total / 30 active (non-blank, non-comment)
- Built-ins: NAME_IN, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CGSF$CLRLU_BA_WAREHOUSES_BW_IM, CGSP$DERIVE_BA_WAREHOUSES_WHSE
- Library / DB package calls: ACTIVITY.ADD_ACTIVITY, CGTE$OTHER_EXCEPTIONS

```plsql
DECLARE
actv_ret BOOLEAN;
BEGIN
actv_ret := activity.ADD_ACTIVITY(18, 18, 1, :BA_WAREHOUSES.PORT_CD||'!'||:BA_WAREHOUSES.WHSE_CD);
IF  actv_ret = FALSE
THEN
 RAISE form_trigger_failure;
END IF;
END;
/* CGFK$CLR_FK_ON_INS */
/* Clear foreign key columns if any optional columns are null */
BEGIN
  IF (name_in('BA_WAREHOUSES.IMPR_NBR') IS NULL AND name_in('BA_WAREHOUSES.PORT_CD') IS NULL) THEN
    BEGIN
      CGSF$CLRLU_BA_WAREHOUSES_BW_IM;
    EXCEPTION
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
END;

/* CGSP$DERIVE_SEQ */
/* Derive the next sequence within parent, by performing query on base table */
BEGIN
  BEGIN
    CGSP$DERIVE_BA_WAREHOUSES_WHSE(
      :BA_WAREHOUSES.WHSE_NBR    /* MOD: Target Item                                                                                                                                                                                          */
     ,:BA_WAREHOUSES.PORT_CD     /* IN : Value in Item :BA_WAREHOUSES.PORT_CD                                                                                                                                                                 */
     ,:BA_WAREHOUSES.BLDG_CD );  /* IN : Value in Item :BA_WAREHOUSES.BLDG_CD                                                                                                                                                                 */
  EXCEPTION
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
END;
```

#### BA_WAREHOUSES · PRE-UPDATE

- Level: Block · Owner: `BA_WAREHOUSES` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 21 total / 19 active (non-blank, non-comment)
- Built-ins: NAME_IN, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CGSF$CLRLU_BA_WAREHOUSES_BW_IM
- Library / DB package calls: ACTIVITY.ADD_ACTIVITY, CGTE$OTHER_EXCEPTIONS

```plsql
DECLARE
actv_ret BOOLEAN;
BEGIN
actv_ret := activity.ADD_ACTIVITY(18, 18, 2, :BA_WAREHOUSES.PORT_CD||'!'||:BA_WAREHOUSES.WHSE_CD);
IF  actv_ret = FALSE
THEN
 RAISE form_trigger_failure;
END IF;
END;
/* CGFK$CLR_FK_ON_UPD */
/* Clear foreign key columns if any optional columns are null */
BEGIN
  IF (name_in('BA_WAREHOUSES.IMPR_NBR') IS NULL AND name_in('BA_WAREHOUSES.PORT_CD') IS NULL) THEN
    BEGIN
      CGSF$CLRLU_BA_WAREHOUSES_BW_IM;
    EXCEPTION
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
END;
```

#### BA_WAREHOUSES · KEY-DELREC

- Level: Block · Owner: `BA_WAREHOUSES` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 48 total / 17 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): CGRI$CHK_BA_WAREHOUSES
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, TMPLT.KEY_DELETE_RECORD

```plsql
/* CGRI$CHECK_ON_DELETE */
/* This checks that the user is allowed to delete the current row, */
/* prior to removing it,  according to any referential integrity   */
/* rules held in the database design.                              */
BEGIN
  BEGIN
    CGRI$CHK_BA_WAREHOUSES(
      TRUE                      /* IN : Check FKs validated in BOTH (client/server)?                                                                                                                                                          */
     ,:BA_WAREHOUSES.WHSE_CD    /* IN : Item value                                                                                                                                                                                            */
     ,:BA_WAREHOUSES.PORT_CD);  /* IN : Item value                                                                                                                                                                                            */
  EXCEPTION
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
END;

/* CGGN$KEY_DELREC_MODIFIED */
/* Perform the key's standard functionality */
BEGIN
NULL;
END;

BEGIN
/*DECLARE
	RET NUMBER;
	PROP VARCHAR2(10);
	PROP1 VARCHAR2(10);
BEGIN
	PROP1 := GET_ITEM_PROPERTY('REMOVE',ENABLED);
  PROP := GET_ITEM_PROPERTY('UPDATE',VISIBLE);
IF PROP = 'FALSE' THEN
       NULL;
  ELSIF :SYSTEM.RECORD_STATUS !='NEW' AND PROP = 'TRUE' AND PROP1 = 'TRUE' THEN
    BEGIN
	    --RET := STR.DispAlert('هل أنت متأكد من عملية الحذف','WARNING');
	    RET := STR.DISPARBMSG(18,5,'CONFIRM');
       IF RET = ALERT_BUTTON1 THEN
   	       Delete_record;
  	       COMMIT;
         ELSIF RET = ALERT_BUTTON2 THEN
           NULL;
       END IF;
    END;
END IF;

end;*/
 TMPLT.KEY_DELETE_RECORD;
END;
```

#### BA_WAREHOUSES · ON-ERROR

- Level: Block · Owner: `BA_WAREHOUSES` · Execution hierarchy: default (Override) · Fire in query: true
- Lines: 84 total / 62 active (non-blank, non-comment)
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
        IF (constraint_name = 'BW_IMP_FK') THEN
          Des$Form_errors.PUSH('لا يوجد مستورد بهذا الرقم', 'E', 'OFG', 0);
        ELSIF (constraint_name = 'BW_BB_FK') THEN
          Des$Form_errors.PUSH('لا يوجد مبنى بهذا الرقم', 'E', 'OFG', 0);
        ELSE
          Des$Form_errors.PUSH(server_msg, 'I', 'OFG', 0);
        END IF;
        Des$Form_errors.RAISE_FAILURE;
      END IF;

      /* FK - Child record found */
      IF (server_err = 2292) THEN
        IF (err_code = 40510) THEN
          IF (constraint_name = 'BOW_BW_FK') THEN
            Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists', 'BA_WAREHOUSES','BA_OWNERSHIPS' ), 'E', 'OFG', 5);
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
        err_code IN (41105, 41106) ) THEN
      IF (err_code = 41105) THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(35, 'Query of <p1> must be in context of <p2>', 'مستودعات منطقة الايداع','مباني منطقة الايداع' ), 'E', 'OFG', 35);
      Des$Form_errors.RAISE_FAILURE;
    ELSIF (err_code = 41106) THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(36, 'Insert of <p1> must be in context of <p2>', 'Ba Warehouses','مباني منطقة الايداع' ), 'E', 'OFG', 36);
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

#### BA_WAREHOUSES · KEY-HELP

- Level: Block · Owner: `BA_WAREHOUSES` · Execution hierarchy: default (Override) · Fire in query: true
- Lines: 32 total / 30 active (non-blank, non-comment)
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

#### BA_WAREHOUSES · PRE-DELETE

- Level: Block · Owner: `BA_WAREHOUSES` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 9 total / 9 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: ACTIVITY.ADD_ACTIVITY

```plsql
DECLARE
actv_ret BOOLEAN;
BEGIN
actv_ret := activity.ADD_ACTIVITY(18, 18, 3, :BA_WAREHOUSES.PORT_CD||'!'||:BA_WAREHOUSES.WHSE_CD);
IF  actv_ret = FALSE
THEN
 RAISE form_trigger_failure;
END IF;
END;
```

### 6.3 Item-level triggers

#### EDI_MSG.EDI_MSG_LOVE_BUT · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `EDI_MSG.EDI_MSG_LOVE_BUT` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): EDI_MSG_LOV
- Library / DB package calls: –

```plsql
EDI_MSG_LOV;
```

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
- Lines: 15 total / 12 active (non-blank, non-comment)
- Built-ins: BELL, CLOSE_FORM, FIND_FORM, ID_NULL, COMMIT (DB)
- Program units (form): –
- Library / DB package calls: HIJDATE.CUR_HIJ_DATE

```plsql
DECLARE
	RET NUMBER;

BEGIN
   BELL;
   COMMIT;

	IF NOT ID_NULL(FIND_FORM('SUPPORT_ENTRY')) AND :SYSTEM.FORM_STATUS = 'QUERY' THEN
   CLOSE_FORM('SUPPORT_ENTRY');
  END IF;

 	:title.user_name   := :PARAMETER.P_USER_NAME;
  :title.SCREEN_NAME := :PARAMETER.P_MODULE_NAME;
	:title.SYSTEM_DATE := HIJDATE.Cur_Hij_Date;
end;
```

#### TOOLBAR.CLEAR_ALL · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `TOOLBAR.CLEAR_ALL` · Execution hierarchy: default (Override)
- Lines: 4 total / 4 active (non-blank, non-comment)
- Built-ins: CLOSE_FORM, DO_KEY, FIND_FORM, ID_NULL
- Program units (form): –
- Library / DB package calls: –

```plsql
	do_key('clear_BLOCK');
	IF NOT ID_NULL(FIND_FORM('SUPPORT_ENTRY')) THEN
   CLOSE_FORM('SUPPORT_ENTRY');
  END IF;
```

#### TOOLBAR.EXIT · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `TOOLBAR.EXIT` · Execution hierarchy: default (Override)
- Lines: 19 total / 15 active (non-blank, non-comment)
- Built-ins: CLOSE_FORM, EXIT_FORM, FIND_FORM, GET_ITEM_PROPERTY, ID_NULL, RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: STR.DISPALERT

```plsql
DECLARE
	RET  VARCHAR2(10);
	PROP VARCHAR2(10);
BEGIN
	IF NOT ID_NULL(FIND_FORM('SUPPORT_ENTRY')) THEN
   CLOSE_FORM('SUPPORT_ENTRY');
  END IF;

IF :GLOBAL.EXIT = 2 THEN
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
- Lines: 42 total / 38 active (non-blank, non-comment)
- Built-ins: CLOSE_FORM, EXIT_FORM, FIND_FORM, ID_NULL, SET_FORM_PROPERTY, SET_ITEM_PROPERTY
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

	IF NOT ID_NULL(FIND_FORM('SUPPORT_ENTRY')) THEN
   CLOSE_FORM('SUPPORT_ENTRY');
  END IF;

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

#### BA_BUILDINGS.PORT_CD · KEY-LISTVAL

- Level: Item · Owner: `BA_BUILDINGS.PORT_CD` · Execution hierarchy: default (Override)
- Lines: 33 total / 32 active (non-blank, non-comment)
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

#### BA_BUILDINGS.PORT_CD · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BA_BUILDINGS.PORT_CD` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 17 total / 15 active (non-blank, non-comment)
- Built-ins: NAME_IN
- Program units (form): CGFK$CHK_BA_BUILDINGS_BB_SDP_F
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE

```plsql
/* CGFK$VALDIDATE_FK_OVF */
/* Check that foreign key value exists in referenced table */
BEGIN
  IF (name_in('BA_BUILDINGS.PORT_CD') IS NOT NULL) THEN
    BEGIN
      CGFK$CHK_BA_BUILDINGS_BB_SDP_F(
        :BA_BUILDINGS.L_SDP_PORT_NAME    /* MOD: Value in Item :BA_BUILDINGS.L_SDP_PORT_NAME.                                                                                                                                                 */
       ,:BA_BUILDINGS.PORT_CD        );  /* IN : Value in Item :BA_BUILDINGS.PORT_CD.                                                                                                                                                         */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('رمز الجمرك غير صحيح', 'E', 'OFG', 0);
        Des$Form_errors.RAISE_FAILURE;
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
END;
```

#### BA_BUILDINGS.PORT_CD2 · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `BA_BUILDINGS.PORT_CD2` · Execution hierarchy: default (Override)
- Lines: 6 total / 4 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGLY$WHEN_BUTTON_PRESSED */
/* Replicate default menu functionality */
BEGIN
  go_item('BA_BUILDINGS.PORT_CD');
  do_key('List_values');
END;
```

#### BA_BUILDINGS.L_SDP_PORT_NAME · KEY-LISTVAL

- Level: Item · Owner: `BA_BUILDINGS.L_SDP_PORT_NAME` · Execution hierarchy: default (Override)
- Lines: 33 total / 32 active (non-blank, non-comment)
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

#### BA_BUILDINGS.BLDG_CD · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BA_BUILDINGS.BLDG_CD` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 8 total / 7 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
IF :BA_BUILDINGS.BLDG_CD IS NOT NULL THEN
      :global.PORT_CD	:= :BA_BUILDINGS.PORT_CD;
	:global.BLDG_CD	:= :BA_BUILDINGS.BLDG_CD;
	:global.Exec_Query_Now := 1;

	END IF;
END;
```

#### BA_BUILDINGS.BLDG_NAME · WHEN-NEW-ITEM-INSTANCE

- Level: Item · Owner: `BA_BUILDINGS.BLDG_NAME` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 27 total / 21 active (non-blank, non-comment)
- Built-ins: CLEAR_BLOCK, EXECUTE_QUERY
- Program units (form): –
- Library / DB package calls: –

```plsql
DECLARE
      R_COUNT NUMBER;
BEGIN
	SELECT COUNT(*)
	INTO R_COUNT
	FROM BA_BUILDINGS
	WHERE  PORT_CD  = :BA_BUILDINGS.PORT_CD
      AND    BLDG_CD  = :BA_BUILDINGS.BLDG_CD ;




	IF R_COUNT > 0
	THEN
BEGIN
	:GLOBAL.SHIP_CD  := :BA_BUILDINGS.BLDG_CD;


	IF :global.Exec_Query_Now = 1 THEN
     CLEAR_BLOCK(NO_VALIDATE);
    EXECUTE_QUERY;
	END IF;
END;
ELSIF
  R_COUNT = 0 THEN NULL;
END IF;
END;
```

#### BA_WAREHOUSES.WHSE_CD · KEY-LISTVAL

- Level: Item · Owner: `BA_WAREHOUSES.WHSE_CD` · Execution hierarchy: default (Override)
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

#### BA_WAREHOUSES.WHSE_CD · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BA_WAREHOUSES.WHSE_CD` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 20 total / 18 active (non-blank, non-comment)
- Built-ins: NAME_IN
- Program units (form): CGUV$CHK_BW_PK
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE

```plsql
/* CGUV$CHK_KEYS_ON_VAL_FLD */
/* Check item value against unique or primary key */
BEGIN
  IF (name_in('BA_WAREHOUSES.WHSE_CD') IS NOT NULL OR name_in('BA_WAREHOUSES.PORT_CD') IS NOT NULL) THEN
  BEGIN
    CGUV$CHK_BW_PK(
      :BA_WAREHOUSES.PORT_CD    /* IN : Item value                                                                                                                                                                                            */
     ,:BA_WAREHOUSES.WHSE_CD);  /* IN : Item value                                                                                                                                                                                            */
    Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'الرمز,رمز الجمرك للمستورد' ), 'E', 'OFG', 6);
    Des$Form_errors.RAISE_FAILURE;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN NULL;
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
  ELSE
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(78, '<p1> must be entered', 'الرمز' ), 'E', 'OFG', 78);
      Des$Form_errors.RAISE_FAILURE;
  END IF;
END;
```

#### BA_WAREHOUSES.WHSE_NAME · KEY-LISTVAL

- Level: Item · Owner: `BA_WAREHOUSES.WHSE_NAME` · Execution hierarchy: default (Override)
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

#### BA_WAREHOUSES.IMPR_NBR · KEY-LISTVAL

- Level: Item · Owner: `BA_WAREHOUSES.IMPR_NBR` · Execution hierarchy: default (Override)
- Lines: 38 total / 35 active (non-blank, non-comment)
- Built-ins: GET_BLOCK_PROPERTY, GET_ITEM_PROPERTY, GET_RECORD_PROPERTY, RAISE FORM_TRIGGER_FAILURE
- Program units (form): LOV_IMPR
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

BEGIN
LOV_IMPR;
END;
```

#### BA_WAREHOUSES.IMPR_NBR · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BA_WAREHOUSES.IMPR_NBR` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 33 total / 28 active (non-blank, non-comment)
- Built-ins: NAME_IN
- Program units (form): CGFK$CHK_BA_WAREHOUSES_BW_IMP_, CGSF$CLRLU_BA_WAREHOUSES_BW_IM
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.PUSH

```plsql
/* CGFK$WVI_CLR_DEPS_OVF */
/* Clear dependent items, if this item is null. */
BEGIN
  IF (name_in('BA_WAREHOUSES.IMPR_NBR') IS NULL AND name_in('BA_WAREHOUSES.PORT_CD') IS NULL) THEN
    IF (:SYSTEM.RECORD_STATUS = 'NEW') THEN
      RETURN;
    END IF;
    BEGIN
      CGSF$CLRLU_BA_WAREHOUSES_BW_IM;
    EXCEPTION
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
END;

/* CGFK$VALDIDATE_FK_OVF */
/* Check that foreign key value exists in referenced table */
BEGIN
  IF (name_in('BA_WAREHOUSES.IMPR_NBR') IS NOT NULL AND name_in('BA_WAREHOUSES.PORT_CD') IS NOT NULL) THEN
    BEGIN
      CGFK$CHK_BA_WAREHOUSES_BW_IMP_(
        :BA_WAREHOUSES.L_IMP_ARBC_IMPR_NAME2    /* MOD: Value in Item :BA_WAREHOUSES.L_IMP_ARBC_IMPR_NAME2.                                                                                                                                   */
       ,:BA_WAREHOUSES.PORT_CD                  /* IN : Value in Item :BA_WAREHOUSES.PORT_CD.                                                                                                                                                 */
       ,:BA_WAREHOUSES.IMPR_NBR             );  /* IN : Value in Item :BA_WAREHOUSES.IMPR_NBR.                                                                                                                                                */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('لا يوجد مستورد بهذا الرقم', 'W', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
END;
```

#### BA_WAREHOUSES.IMPR_NBR · KEY-NEXT-ITEM

- Level: Item · Owner: `BA_WAREHOUSES.IMPR_NBR` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 3 total / 3 active (non-blank, non-comment)
- Built-ins: GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
GO_ITEM('BA_WAREHOUSES.L_IMP_ARBC_IMPR_NAME2');
END;
```

#### BA_WAREHOUSES.LOV_BUT · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `BA_WAREHOUSES.LOV_BUT` · Execution hierarchy: default (Override)
- Lines: 6 total / 4 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): LOV_IMPR
- Library / DB package calls: –

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
NULL;

BEGIN
LOV_IMPR;
END;
```

#### BA_WAREHOUSES.WHSE_RMRKS · KEY-LISTVAL

- Level: Item · Owner: `BA_WAREHOUSES.WHSE_RMRKS` · Execution hierarchy: default (Override)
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

#### BA_WAREHOUSES.BLDG_CD · KEY-LISTVAL

- Level: Item · Owner: `BA_WAREHOUSES.BLDG_CD` · Execution hierarchy: default (Override)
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

#### BA_WAREHOUSES.PORT_CD · KEY-LISTVAL

- Level: Item · Owner: `BA_WAREHOUSES.PORT_CD` · Execution hierarchy: default (Override)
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

#### BA_WAREHOUSES.PORT_CD · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BA_WAREHOUSES.PORT_CD` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 15 total / 13 active (non-blank, non-comment)
- Built-ins: NAME_IN
- Program units (form): CGSF$CLRLU_BA_WAREHOUSES_BW_IM
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS

```plsql
/* CGFK$WVI_CLR_DEPS_OVF */
/* Clear dependent items, if this item is null. */
BEGIN
  IF (name_in('BA_WAREHOUSES.IMPR_NBR') IS NULL AND name_in('BA_WAREHOUSES.PORT_CD') IS NULL) THEN
    IF (:SYSTEM.RECORD_STATUS = 'NEW') THEN
      RETURN;
    END IF;
    BEGIN
      CGSF$CLRLU_BA_WAREHOUSES_BW_IM;
    EXCEPTION
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
END;
```

## 7. LOVs & Record Groups

| LOV | Title | Record group | Return items (column → item) | Attached to items | Validate from list | Auto-display |
|---|---|---|---|---|---|---|
| CGFK$BA_BUILDINGS_PORT_CD | Valid values for الجمــــــرك | CGFK$BA_BUILDINGS_PORT_CD | PORT_CD → BA_BUILDINGS.PORT_CD; L_SDP_PORT_NAME → BA_BUILDINGS.L_SDP_PORT_NAME | BA_BUILDINGS.PORT_CD | not in XML (item property `ValidateFromList` absent → default/OLB) | default/OLB |

### 7.1 Record groups

#### CGFK$BA_BUILDINGS_PORT_CD
- Type: Query · Attached to LOV: yes
- Columns: PORT_CD Number(3), L_SDP_PORT_NAME (40)

```sql
SELECT L_SDP.PORT_CD  PORT_CD  /* CG$FK */
      ,L_SDP.PORT_NAME  L_SDP_PORT_NAME
FROM   SD_PORTS L_SDP
```



## 8. Canvases & Windows

| Canvas | Type | Window | Size (W×H) | Viewport | Tab pages | Items shown | Subclassed from |
|---|---|---|---|---|---|---|---|
| EDI_MSG | Stacked | CGSO$WINDOW_1 | 2833×688 | 2865×708 | – | 2: EDI_MSG_TXT, EDI_MSG_LOVE_BUT | : |
| LSIDE | Stacked | CGSO$WINDOW_1 | 2500×4876 | 2500×4865 | – | 0: – | : |
| TITLE | Horizontal Toolbar | CGSO$WINDOW_1 | 8344×427 | 8406×542 | – | 3: SCREEN_NAME, USER_NAME, SYSTEM_DATE | : |
| TOOLBAR | Stacked | CGSO$WINDOW_1 | 8365×292 | 8385×292 | – | 16: DUMMY, SAVE, CLEAR_ALL, EXIT, EXIT1, ENTER, EXECUTE, REMOVE, LIST_VALUE, HELP, LAST_REC, RE_ENTER_QUERY, FIRST_REC, PAGE_UP, PAGE_DOWN, FUN_BUT | : |
| CG$PAGE_1 | Content (default) / OLB | CGSO$WINDOW_1 | 8300×4800 | 0×4800 | – | 12: PORT_CD, PORT_CD2, L_SDP_PORT_NAME, BLDG_CD, BLDG_NAME, BLDG_RMRKS, WHSE_CD, WHSE_NAME, IMPR_NBR, LOV_BUT, L_IMP_ARBC_IMPR_NAME2, WHSE_RMRKS | cic_olb.olb:CGSO$CANVAS |

| Window | Modal | Title | Size | Subclassed from |
|---|---|---|---|---|
| CGSO$WINDOW_1 | default/OLB | Ba Buildings | default/OLB | cic_olb.olb:CGSO$WINDOW_1 |

Graphics objects on canvases (boilerplate, from XML):

| Canvas | Name | Type | Subclassed from |
|---|---|---|---|
| TITLE | RECT9 | Rectangle | – |
| TITLE | RECT10 | Rectangle | – |
| CG$PAGE_1 | CG_BOILERPLATE_GROUP | Group | – |
| CG$PAGE_1 | CG_RECT_1 | not in XML (OLB sub-object) | CIC_OLB.olb:CG_RECT |
| CG$PAGE_1 | CG_RECT_2 | not in XML (OLB sub-object) | CIC_OLB.olb:CG_RECT |


## 9. Program Units

| # | Name | Type | Lines (total / active) | Called by | Uses built-ins | Calls (form PUs) | Library / DB calls |
|---|---|---|---|---|---|---|---|
| 1 | KEY_CONTROL | Package Body | 91 / 76 | FORM.KEY-EXIT, FORM.PRE-FORM, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED | SET_ITEM_PROPERTY | – | – |
| 2 | KEY_CONTROL | Package Spec | 4 / 4 | FORM.KEY-EXIT, FORM.PRE-FORM, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED | – | – | – |
| 3 | CHECK_TIMEOUT | Function | 24 / 22 | FORM.WHEN-NEW-FORM-INSTANCE | TEXT_IO | – | – |
| 4 | MOUSE_CLICK | Procedure | 10 / 7 | LSIDE.FN1.WHEN-MOUSE-CLICK, LSIDE.FN10.WHEN-MOUSE-CLICK, LSIDE.FN11.WHEN-MOUSE-CLICK, LSIDE.FN12.WHEN-MOUSE-CLICK, LSIDE.FN13.WHEN-MOUSE-CLICK, LSIDE.FN14.WHEN-MOUSE-CLICK, LSIDE.FN15.WHEN-MOUSE-CLICK, LSIDE.FN16.WHEN-MOUSE-CLICK, LSIDE.FN17.WHEN-MOUSE-CLICK, LSIDE.FN18.WHEN-MOUSE-CLICK, LSIDE.FN19.WHEN-MOUSE-CLICK, LSIDE.FN2.WHEN-MOUSE-CLICK, LSIDE.FN20.WHEN-MOUSE-CLICK, LSIDE.FN21.WHEN-MOUSE-CLICK, LSIDE.FN22.WHEN-MOUSE-CLICK, LSIDE.FN23.WHEN-MOUSE-CLICK, LSIDE.FN24.WHEN-MOUSE-CLICK, LSIDE.FN25.WHEN-MOUSE-CLICK, LSIDE.FN3.WHEN-MOUSE-CLICK, LSIDE.FN4.WHEN-MOUSE-CLICK, LSIDE.FN5.WHEN-MOUSE-CLICK, LSIDE.FN6.WHEN-MOUSE-CLICK, LSIDE.FN7.WHEN-MOUSE-CLICK, LSIDE.FN8.WHEN-MOUSE-CLICK, LSIDE.FN9.WHEN-MOUSE-CLICK | COPY, GO_ITEM, NAME_IN, SET_ITEM_PROPERTY | EXECUTE_FUNCTION | – |
| 5 | TOGGEL_WND | Procedure | 23 / 19 | FORM.WHEN-NEW-FORM-INSTANCE | GET_WINDOW_PROPERTY | – | SEC_DLL.TOGGLEWNDCAPTION, WIN_API_UTILITY.GET_ACTIVE_WINDOW |
| 6 | PRINT_REPORT | Procedure | 118 / 105 | not referenced in XML code | ADD_PARAMETER, CALL_FORM, DEFAULT_VALUE | – | ADJ_PRN.ADJ_REPORT_PRINTER, REP.RUN_PRODUCT, STR.DISPALERT, TMPLT.FUN_ITEMS |
| 7 | EXECUTE_FUNCTION | Procedure | 159 / 143 | PU MOUSE_CLICK, TOOLBAR.KEY-NEXT-ITEM | ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DEFAULT_VALUE, DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, ID_NULL, NAME_IN, SET_VIEW_PROPERTY, RAISE FORM_TRIGGER_FAILURE | EXEC_FUNS | ADJ_PRN.ADJ_REPORT_PRINTER, REP.RUN_PRODUCT, STR.DISPALERT, TMPLT.FUN_ITEMS |
| 8 | TERMINATE_FUN | Procedure | 14 / 11 | not referenced in XML code | DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, ID_NULL, ISSUE_ROLLBACK, RAISE FORM_TRIGGER_FAILURE | – | – |
| 9 | CHECK_EDI_MSG_LOV | Function | 16 / 15 | not referenced in XML code | – | – | – |
| 10 | CHECK_EDI_MSG_TIMER | Function | 16 / 15 | FORM.WHEN-NEW-FORM-INSTANCE | – | – | – |
| 11 | CHECK_EDI_ROLE_ID | Function | 34 / 33 | FORM.WHEN-NEW-FORM-INSTANCE | – | – | – |
| 12 | EDI_MSG_LOV | Procedure | 36 / 30 | EDI_MSG.EDI_MSG_LOVE_BUT.WHEN-BUTTON-PRESSED | ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, ID_NULL, RAISE FORM_TRIGGER_FAILURE | – | STR.DISPALERT |
| 13 | FOR_EDI_MSG | Procedure | 23 / 11 | FORM.WHEN-TIMER-EXPIRED | – | – | MSG_FOR_USER.IS_MSG_FOR_USR |
| 14 | RETURN_MSG | Procedure | 14 / 10 | FORM.WHEN-TIMER-EXPIRED | CREATE_TIMER, DELETE_TIMER, FIND_TIMER, ID_NULL | – | – |
| 15 | TURN_MSG | Procedure | 16 / 12 | FORM.WHEN-TIMER-EXPIRED | CREATE_TIMER, DELETE_TIMER, FIND_TIMER, ID_NULL, SET_VIEW_PROPERTY, SYNCHRONIZE | – | – |
| 16 | WHEN_TIMER_EXPIRED_MSG | Procedure | 31 / 27 | FORM.WHEN-TIMER-EXPIRED | DELETE_TIMER, GET_APPLICATION_PROPERTY, GET_VIEW_PROPERTY, SET_VIEW_PROPERTY | – | – |
| 17 | CGFK$QRY_BA_BUILDINGS_BB_SDP_F | Procedure | 22 / 20 | BA_BUILDINGS.POST-QUERY | – | – | – |
| 18 | CGFK$CHK_BA_BUILDINGS_BB_SDP_F | Procedure | 22 / 20 | BA_BUILDINGS.PORT_CD.WHEN-VALIDATE-ITEM | – | – | – |
| 19 | CG$SPSS1600_GLOBALS | Package Spec | 5 / 4 | BA_BUILDINGS.POST-QUERY, BA_BUILDINGS.PRE-QUERY, BA_WAREHOUSES.POST-QUERY, BA_WAREHOUSES.PRE-QUERY | – | – | – |
| 20 | CGFK$QRY_BA_WAREHOUSES_BW_IMP_ | Procedure | 28 / 26 | BA_WAREHOUSES.POST-QUERY | – | – | – |
| 21 | CGFK$CHK_BA_WAREHOUSES_BW_IMP_ | Procedure | 28 / 26 | BA_WAREHOUSES.IMPR_NBR.WHEN-VALIDATE-ITEM | – | – | – |
| 22 | CGSF$CLRLU_BA_WAREHOUSES_BW_IM | Procedure | 11 / 9 | BA_WAREHOUSES.IMPR_NBR.WHEN-VALIDATE-ITEM, BA_WAREHOUSES.PORT_CD.WHEN-VALIDATE-ITEM, BA_WAREHOUSES.PRE-INSERT, BA_WAREHOUSES.PRE-UPDATE | – | – | – |
| 23 | CGFK$CHK_BA_WAREHOUSES_BW_BB_F | Procedure | 28 / 26 | not referenced in XML code | – | – | CG$DUMMY |
| 24 | CGUV$CHK_BW_PK | Procedure | 27 / 24 | BA_WAREHOUSES.WHSE_CD.WHEN-VALIDATE-ITEM | – | – | CG$DUMMY |
| 25 | CGUV$CHK_BW_BW_UK_UK | Procedure | 59 / 56 | not referenced in XML code | – | – | CG$DUMMY |
| 26 | CGSP$DERIVE_BA_WAREHOUSES_WHSE | Procedure | 24 / 22 | BA_WAREHOUSES.PRE-INSERT | – | – | – |
| 27 | CGRI$CHK_BA_BUILDINGS | Procedure | 29 / 24 | BA_BUILDINGS.KEY-DELREC | – | – | CG$DUMMY, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE |
| 28 | CGRI$CHK_BA_WAREHOUSES | Procedure | 31 / 26 | BA_WAREHOUSES.KEY-DELREC | – | – | CG$DUMMY, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE |
| 29 | CGTE$CHECK_CONSTRAINT_VIO | Function | 45 / 37 | BA_BUILDINGS.ON-ERROR, BA_WAREHOUSES.ON-ERROR | – | – | CGTE$STRIP_CONSTRAINT, CGTE$STRIP_FIRST_ERROR, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH |
| 30 | CG$WHEN_NEW_FORM_INSTANCE | Procedure | 14 / 8 | FORM.KEY-CLRFRM, FORM.WHEN-NEW-FORM-INSTANCE | – | CGBS$SET_QUERY_MODE | CGBS$.SET_RELATIONS |
| 31 | CGBS$TOGGLE | Procedure | 24 / 15 | FORM.KEY-MENU | – | CGBS$MESSAGE_QUERY_MODE, CGBS$SET_QUERY_MODE | CGBS$.COORD_VISIBLE_BLKS, CGBS$.SET_RELATIONS |
| 32 | CGBS$SET_QUERY_MODE | Procedure | 7 / 5 | PU CG$WHEN_NEW_FORM_INSTANCE, PU CGBS$TOGGLE | – | – | – |
| 33 | CGBS$MESSAGE_QUERY_MODE | Procedure | 11 / 9 | PU CGBS$TOGGLE | – | – | DES$FORM_ERRORS.PUSH |
| 34 | LOV_IMPR | Procedure | 39 / 30 | BA_WAREHOUSES.IMPR_NBR.KEY-LISTVAL, BA_WAREHOUSES.LOV_BUT.WHEN-BUTTON-PRESSED | ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, ID_NULL, RAISE FORM_TRIGGER_FAILURE | – | STR.DISPALERT |
| 35 | EXEC_FUNS | Procedure | 4 / 4 | PU EXECUTE_FUNCTION | – | – | – |
| 36 | ADJ_FUNS | Procedure | 4 / 4 | FORM.KEY-F9, TOOLBAR.FUN_BUT.WHEN-MOUSE-DOWN | – | – | – |

### PU KEY_CONTROL (Package Body, 91 lines)

```plsql
PACKAGE BODY KEY_CONTROL IS
PROCEDURE FOUND_KEY IS
BEGIN

:GLOBAL.V_INSERT  :=1;
:GLOBAL.V_UPDATE  :=1;
:GLOBAL.V_DELETE  :=1;

DECLARE
	FLAG1 		NUMBER := 0;
	V_UPDATE 	NUMBER := 0;
	V_DELETE 	NUMBER := 0;
	V_INSERT 	NUMBER := 0;

	CURSOR C_FK(VROLE VARCHAR2) IS

	SELECT 	RL_SYS_UPDATE,RL_SYS_INSERT,RL_SYS_DELETE
  FROM 		SC_SYSOBJ_ROLE_PRIVS
  WHERE 	SYSOBJ_ID =	:PARAMETER.P_MODULE_ID
  AND 		ROLE_ID 	= VROLE
  AND 		SYS_TYPE IN (5,6);

 CURSOR C_ROLES IS
		SELECT DISTINCT  ROLE_ID
				   FROM SC_USER_ROLES  SCUR
				   WHERE USER_ID = :PARAMETER.P_USER_ID
				   AND PORT_CD = :PARAMETER.P_CURR_PORT_CD
				   AND UR_ACTIVE = 1
			 	   AND EXISTS(SELECT '1' FROM SC_SYSOBJ_ROLE_PRIVS
		 		   WHERE SYSOBJ_ID =:PARAMETER.P_MODULE_ID
		  		 AND ROLE_ID =SCUR.ROLE_ID)
		 UNION
			  	 SELECT ROLE_ID FROM SC_GROUP_ROLES SCGR,SC_USER_GROUPS SCUG
				   WHERE SCUG.GROUP_ID = SCGR.GROUP_ID
				   AND SCUG.USER_ID = :PARAMETER.P_USER_ID
				   AND SCUG.PORT_CD = :PARAMETER.P_CURR_PORT_CD
				   AND GR_ACTIVE = 1
				   AND EXISTS(SELECT '1' FROM SC_SYSOBJ_ROLE_PRIVS
		 		   WHERE SYSOBJ_ID =:PARAMETER.P_MODULE_ID
		  		 AND ROLE_ID =SCGR.ROLE_ID)
		  MINUS
						SELECT ROLE_ID  FROM SC_USER_EXCLUDED_ROLES UER
						WHERE 	UER.USER_ID = :PARAMETER.P_USER_ID
						AND 		UER.PORT_CD = :PARAMETER.P_CURR_PORT_CD
						AND 		UER.UER_ACTIVE =1;
	 vc varchar2(2000) ;
	 vrol_password  varchar2(200) ;
   V_ROLE VARCHAR2(2000);

BEGIN
	FOR J in c_roles LOOP
			FOR I IN C_FK(J.ROLE_ID)LOOP
			FLAG1 :=1;
				IF 	I.RL_SYS_INSERT =1 THEN V_INSERT := 1 ; END IF;
        IF 	I.RL_SYS_DELETE =1 THEN V_DELETE := 1 ; END IF;
				IF 	I.RL_SYS_UPDATE =1 THEN V_UPDATE := 1 ; END IF;

			END LOOP;
	END LOOP;
-- ---------------------------------------------------------------------------------------------------------------------
	IF FLAG1 =1 THEN
			IF 	V_INSERT =	0	THEN
					:GLOBAL.V_INSERT :=0;
			END IF;
-- ---------------------------------------------------------------------------------------------------------------------
			IF  V_UPDATE =	0	THEN
					:GLOBAL.V_UPDATE :=0;
			END IF;
-- ---------------------------------------------------------------------------------------------------------------------
			IF 	V_DELETE	=0 THEN
			  	:GLOBAL.V_DELETE :=0;
			END IF;

	END IF;
-- ---------------------------------------------------------------------------------------------------------------------
END;
	FK_DISPLAY;
END;



	PROCEDURE FK_DISPLAY  IS
		BEGIN
			IF	:GLOBAL.V_INSERT =	0 AND :GLOBAL.V_UPDATE =	0 THEN
					SET_ITEM_PROPERTY('TOOLBAR.SAVE',ENABLED,PROPERTY_FALSE);
			END IF;
			IF 	:GLOBAL.V_DELETE =	0 THEN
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
                        ADD_PARAMETER(pl_id,'P_REPORT_NO',TEXT_PARAMETER,:GLOBAL.SYSTEM_OBJ ||'-'||V_SEQ_NO);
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

### PU TERMINATE_FUN (Procedure, 14 lines)

```plsql
PROCEDURE TERMINATE_FUN IS
	pl_id   	ParamList;
	pl_name   VARCHAR2(100) := 'TMPLT_MOD_CALL';
BEGIN
 	pl_id := Get_Parameter_List(pl_name);
	IF NOT Id_Null(pl_id) THEN
    Destroy_Parameter_List(pl_id);
	END IF;
	-- BY SHERIFT @29/01/2007
	  ISSUE_ROLLBACK(null);
--	ROLLBACK;
	--
	RAISE FORM_TRIGGER_FAILURE;
END;
```

### PU CHECK_EDI_MSG_LOV (Function, 16 lines)

```plsql
FUNCTION CHECK_EDI_MSG_LOV RETURN BOOLEAN IS
	V_COUNT NUMBER;
BEGIN
		SELECT COUNT(*) INTO V_COUNT
		FROM SC_PORT_SETTING
		WHERE SYSOBJ_ID = 30
		AND VAR_NAME 		= 'EDIMSG1220_LOV'
		AND VAR_VALUE > 0
		;

IF V_COUNT > 0 THEN
	RETURN(TRUE);
ELSE
	RETURN(FALSE);
END IF;
END;
```

### PU CHECK_EDI_MSG_TIMER (Function, 16 lines)

```plsql
FUNCTION CHECK_EDI_MSG_TIMER RETURN BOOLEAN IS
	V_COUNT NUMBER;
BEGIN
		SELECT COUNT(*) INTO V_COUNT
		FROM SC_PORT_SETTING
		WHERE SYSOBJ_ID = 30
		AND VAR_NAME 		= 'EDI_MSG_TIMERS'
		AND VAR_VALUE > 0
		;

IF V_COUNT > 0 THEN
	RETURN(TRUE);
ELSE
	RETURN(FALSE);
END IF;
END;
```

### PU CHECK_EDI_ROLE_ID (Function, 34 lines)

```plsql
FUNCTION CHECK_EDI_ROLE_ID(V_PORT_CD NUMBER,V_USER_ID VARCHAR2) RETURN BOOLEAN IS
V_ROLE_ID VARCHAR2(30);
BEGIN
BEGIN
		SELECT UR.ROLE_ID INTO V_ROLE_ID
		FROM SC_USER_ROLES UR
		WHERE  UR.USER_ID 	= V_USER_ID
		AND		UR.PORT_CD 		= V_PORT_CD
		AND  	UR.UR_ACTIVE 	= 1
		AND		UR.ROLE_ID 		= 'EDIMSG_ALL'
	UNION
		SELECT  GR.ROLE_ID
		FROM 		SC_GROUP_ROLES GR, SC_USER_GROUPS UG
		WHERE  	UG.PORT_CD 		=	V_PORT_CD
		AND			UG.USER_ID 		= V_USER_ID
		AND			GR.ROLE_ID 		= 'EDIMSG_ALL'
		AND 		GR.GROUP_ID   = UG.GROUP_ID
		AND 		GR.GR_ACTIVE 	= 1
	MINUS
		SELECT ROLE_ID  FROM SC_USER_EXCLUDED_ROLES UER
		WHERE 	UER.USER_ID = V_USER_ID
		AND 		UER.PORT_CD = V_PORT_CD
		AND			UER.ROLE_ID = 'EDIMSG_ALL'
		AND 		UER.UER_ACTIVE =1
		;

  	EXCEPTION WHEN NO_DATA_FOUND THEN RETURN(FALSE);
END;
  IF V_ROLE_ID = 'EDIMSG_ALL' THEN
  	RETURN(TRUE);
  ELSE
  	RETURN(FALSE);
  END IF;
END;
```

### PU EDI_MSG_LOV (Procedure, 36 lines)

```plsql
PROCEDURE EDI_MSG_LOV IS
   pl_id   ParamList;
   pl_name VARCHAR2(100) := 'EDI_MSG_PARAM';
   RET NUMBER;

BEGIN
   pl_id := Get_Parameter_List(pl_name);
   IF Id_Null(pl_id) THEN
     pl_id := Create_Parameter_List(pl_name);
     IF Id_Null(pl_id) THEN
       ret := Str.Dispalert('Error creating parameter list '||pl_name, 'SYSTEM_ERROR');
       RAISE Form_Trigger_Failure;
     END IF;

   Add_Parameter(pl_id, 'WINDOW_TITLE', TEXT_PARAMETER, 'EDI MESSAGES');
   Add_Parameter(pl_id, 'ROW_COUNT'		, TEXT_PARAMETER,12);
   Add_Parameter(pl_id, 'P_USER_NAME' , TEXT_PARAMETER, :PARAMETER.P_USER_NAME);
   Add_Parameter(pl_id, 'P_JOB_ID'  	, TEXT_PARAMETER, :PARAMETER.P_JOB_ID);
   Add_Parameter(pl_id, 'P_CLASS_CD'  , TEXT_PARAMETER, :PARAMETER.P_CLASS_CD);
   Add_Parameter(pl_id, 'P_USER_TYPE' , TEXT_PARAMETER, :PARAMETER.P_USER_TYPE);
   Add_Parameter(pl_id, 'P_USER_ID'  	, TEXT_PARAMETER, :PARAMETER.P_USER_ID);

   CALL_FORM('EDIMSG1220.fmx',
              no_hide,
              no_replace,
              no_query_only,
              pl_id);


   Destroy_Parameter_List(pl_id);
   ELSE
     ret := Str.DispAlert('Parameter list '||pl_name||' already EXISTS!','INFORMATION');
     RAISE Form_Trigger_Failure;
   END IF;

END;
```

### PU FOR_EDI_MSG (Procedure, 23 lines)

```plsql
PROCEDURE for_edi_msg(msg_count OUT NUMBER) IS
BEGIN
	/* ----OLD STATEMENT------
  select count(*) into msg_count
  from  MSG_HDRS mh
  where msg_for_user.is_msg_for_usr(mh.MSG_ID,:parameter.p_user_id,:parameter.p_class_cd,:parameter.p_user_type) = 1
  AND 	MSG_DIRECTION	=	1
  ;
  */

  SELECT COUNT(*)
  into   msg_count
  FROM	 (
    			 SELECT /*+ INDEX (MSG_HDRS MSG_HDRS_IDX_005) */ *
    			 FROM   MSG_HDRS mh
    			 WHERE  (MSG_DIRECTION = 1 AND  MH.MSG_STAT =1)  OR  (MSG_DIRECTION = 1 AND  MH.MSG_STAT =2)
  				) MSG_DATA
  WHERE msg_for_user.is_msg_for_usr(MSG_DATA.MSG_ID,:parameter.p_user_id,:parameter.p_class_cd,:parameter.p_user_type) = 1;




END;
```

### PU RETURN_MSG (Procedure, 14 lines)

```plsql
PROCEDURE RETURN_MSG IS
   tim timer;

begin
   if Id_Null(Find_Timer('RETURN')) then

--Stop the Turn timer
      if not Id_Null(Find_Timer('TURN')) then
         Delete_Timer('TURN');
      end if;

      Tim := Create_Timer('RETURN', 10, REPEAT);
   end if;
end;
```

### PU TURN_MSG (Procedure, 16 lines)

```plsql
PROCEDURE TURN_MSG IS
   tim timer;

begin
   if Id_Null(Find_Timer('TURN')) then

--Stop the Return timer
      if not Id_Null(Find_Timer('RETURN')) then
         Delete_Timer('RETURN');
      end if;
      Synchronize;
			Set_View_Property('EDI_MSG', VISIBLE, PROPERTY_TRUE);
      tim := Create_Timer('TURN', 10, REPEAT);
   end if;

END;
```

### PU WHEN_TIMER_EXPIRED_MSG (Procedure, 31 lines)

```plsql
PROCEDURE WHEN_TIMER_EXPIRED_MSG IS

   Timer_Expired varchar2(30);
   Tim timer;
   dummy varchar2(32);

begin
   Timer_Expired := Get_Application_Property(TIMER_NAME);
   if Timer_Expired = 'TURN' then
      dummy := To_Number(Get_View_Property('EDI_MSG', DISPLAY_X_POS));
      if dummy <= 5.5 then
         Set_View_Property('EDI_MSG', DISPLAY_X_POS, 5.5);
         Delete_Timer('TURN');
      else
         Set_View_Property('EDI_MSG', DISPLAY_X_POS,
            To_Number(Get_View_Property('EDI_MSG', DISPLAY_X_POS))-0.006);
      end if;

		:global.timer := 1;
   elsif Timer_Expired = 'RETURN' then
      if To_Number(Get_View_Property('EDI_MSG', DISPLAY_X_POS)) >= 8.5 then
--Stop this timer
         Delete_Timer('RETURN');
         Set_View_Property('EDI_MSG', DISPLAY_X_POS, 8.5);
     else
         Set_View_Property('EDI_MSG', DISPLAY_X_POS,
            To_Number(Get_View_Property('EDI_MSG', DISPLAY_X_POS))+0.006);
      end if;
   :global.timer := 2;
		END IF;
END;
```

### PU CGFK$QRY_BA_BUILDINGS_BB_SDP_F (Procedure, 22 lines)

```plsql
/* CGFK$QRY_BA_BUILDINGS_BB_SDP_F */
PROCEDURE CGFK$QRY_BA_BUILDINGS_BB_SDP_F(
   P_L_SDP_PORT_NAME IN OUT VARCHAR2      /* Value in Item :BA_BUILDINGS.L_SDP_PORT_NAME. */
  ,P_PORT_CD         IN     NUMBER  ) IS  /* Value in Item :BA_BUILDINGS.PORT_CD.         */
/* Query foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT L_SDP.PORT_NAME
      FROM   SD_PORTS L_SDP
      WHERE  L_SDP.PORT_CD = P_PORT_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_L_SDP_PORT_NAME;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGFK$CHK_BA_BUILDINGS_BB_SDP_F (Procedure, 22 lines)

```plsql
/* CGFK$CHK_BA_BUILDINGS_BB_SDP_F */
PROCEDURE CGFK$CHK_BA_BUILDINGS_BB_SDP_F(
   P_L_SDP_PORT_NAME IN OUT VARCHAR2      /* Value in Item :BA_BUILDINGS.L_SDP_PORT_NAME. */
  ,P_PORT_CD         IN     NUMBER  ) IS  /* Value in Item :BA_BUILDINGS.PORT_CD.         */
/* Validate foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT L_SDP.PORT_NAME
      FROM   SD_PORTS L_SDP
      WHERE  L_SDP.PORT_CD = P_PORT_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_L_SDP_PORT_NAME;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CG$SPSS1600_GLOBALS (Package Spec, 5 lines)

```plsql
/* CG$SPSS1600_GLOBALS */
PACKAGE CG$SPSS1600_GLOBALS IS
BA_WAREHOUSES_WHERE VARCHAR2(2000) := 'first_time'; /* Block default where clause */
BA_BUILDINGS_WHERE  VARCHAR2(2000) := 'first_time'; /* Block default where clause */
END;
```

### PU CGFK$QRY_BA_WAREHOUSES_BW_IMP_ (Procedure, 28 lines)

```plsql
/* CGFK$QRY_BA_WAREHOUSES_BW_IMP_ */
PROCEDURE CGFK$QRY_BA_WAREHOUSES_BW_IMP_(
   P_L_IMP_ARBC_IMPR_NAME2 IN OUT VARCHAR2      /* Value in Item :BA_WAREHOUSES.L_IMP_ARBC_IMPR_NAME2. */
  ,P_PORT_CD               IN     NUMBER        /* Value in Item :BA_WAREHOUSES.PORT_CD.               */
  ,P_IMPR_NBR              IN     NUMBER  ) IS  /* Value in Item :BA_WAREHOUSES.IMPR_NBR.              */
/* Query foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT L_IMP.ARBC_IMPR_NAME
      FROM   IMPORTERS L_IMP
      WHERE  (L_IMP.IMPR_NBR = P_IMPR_NBR OR
             (L_IMP.IMPR_NBR IS NULL AND
              P_IMPR_NBR IS NULL ))
      AND    (L_IMP.PORT_CD = P_PORT_CD OR
             (L_IMP.PORT_CD IS NULL AND
              P_PORT_CD IS NULL ));
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_L_IMP_ARBC_IMPR_NAME2;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGFK$CHK_BA_WAREHOUSES_BW_IMP_ (Procedure, 28 lines)

```plsql
/* CGFK$CHK_BA_WAREHOUSES_BW_IMP_ */
PROCEDURE CGFK$CHK_BA_WAREHOUSES_BW_IMP_(
   P_L_IMP_ARBC_IMPR_NAME2 IN OUT VARCHAR2      /* Value in Item :BA_WAREHOUSES.L_IMP_ARBC_IMPR_NAME2. */
  ,P_PORT_CD               IN     NUMBER        /* Value in Item :BA_WAREHOUSES.PORT_CD.               */
  ,P_IMPR_NBR              IN     NUMBER  ) IS  /* Value in Item :BA_WAREHOUSES.IMPR_NBR.              */
/* Validate foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT L_IMP.ARBC_IMPR_NAME
      FROM   IMPORTERS L_IMP
      WHERE  (L_IMP.IMPR_NBR = P_IMPR_NBR OR
             (L_IMP.IMPR_NBR IS NULL AND
              P_IMPR_NBR IS NULL ))
      AND    (L_IMP.PORT_CD = P_PORT_CD OR
             (L_IMP.PORT_CD IS NULL AND
              P_PORT_CD IS NULL ));
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_L_IMP_ARBC_IMPR_NAME2;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGSF$CLRLU_BA_WAREHOUSES_BW_IM (Procedure, 11 lines)

```plsql
/* CGSF$CLRLU_BA_WAREHOUSES_BW_IM */
PROCEDURE CGSF$CLRLU_BA_WAREHOUSES_BW_IM IS
/* This clears all items associated with the given foreign key. */
BEGIN
  IF (:BA_WAREHOUSES.IMPR_NBR IS NOT NULL) THEN
    :BA_WAREHOUSES.IMPR_NBR := NULL;
  END IF;
  IF (:BA_WAREHOUSES.L_IMP_ARBC_IMPR_NAME2 IS NOT NULL) THEN
    :BA_WAREHOUSES.L_IMP_ARBC_IMPR_NAME2 := NULL;
  END IF;
END;
```

### PU CGFK$CHK_BA_WAREHOUSES_BW_BB_F (Procedure, 28 lines)

```plsql
/* CGFK$CHK_BA_WAREHOUSES_BW_BB_F */
PROCEDURE CGFK$CHK_BA_WAREHOUSES_BW_BB_F(
   P_PORT_CD IN NUMBER        /* Value in Item :BA_WAREHOUSES.PORT_CD. */
  ,P_BLDG_CD IN VARCHAR2) IS  /* Value in Item :BA_WAREHOUSES.BLDG_CD. */
/* Validate foreign key value/query lookup data. */
  CG$DUMMY VARCHAR2(1);
BEGIN
  DECLARE
    CURSOR C IS
      SELECT  '1'
      FROM   BA_BUILDINGS
      WHERE  (BLDG_CD = P_BLDG_CD OR
             (BLDG_CD IS NULL AND
              P_BLDG_CD IS NULL ))
      AND    (PORT_CD = P_PORT_CD OR
             (PORT_CD IS NULL AND
              P_PORT_CD IS NULL ));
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

### PU CGUV$CHK_BW_PK (Procedure, 27 lines)

```plsql
/* CGUV$CHK_BW_PK */
PROCEDURE CGUV$CHK_BW_PK(
   P_PORT_CD IN NUMBER        /* Item value */
  ,P_WHSE_CD IN VARCHAR2) IS  /* Item value */
/* Check uniqueness against primary/unique constraint        */
/* Note : NO_DATA_FOUND exception handled by calling trigger */
  CG$DUMMY VARCHAR2(1);
BEGIN
    DECLARE
      CURSOR C IS
        SELECT  '1'
        FROM    BA_WAREHOUSES
        WHERE   WHSE_CD = P_WHSE_CD
        AND     (PORT_CD = P_PORT_CD OR
                 (PORT_CD IS NULL AND
                 P_PORT_CD IS NULL ));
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

### PU CGUV$CHK_BW_BW_UK_UK (Procedure, 59 lines)

```plsql
/* CGUV$CHK_BW_BW_UK_UK */
PROCEDURE CGUV$CHK_BW_BW_UK_UK(
   P_WHSE_NBR      IN NUMBER        /* Item value                            */
  ,P_BLDG_CD       IN VARCHAR2      /* Item value                            */
  ,P_PORT_CD       IN VARCHAR2      /* Value in Item :BA_WAREHOUSES.PORT_CD. */
  ,P_WHSE_CD       IN VARCHAR2      /* Value in Item :BA_WAREHOUSES.WHSE_CD. */
  ,P_RECORD_STATUS IN VARCHAR2) IS  /* The ROWID                             */
/* Check uniqueness against primary/unique constraint        */
/* Note : NO_DATA_FOUND exception handled by calling trigger */
  CG$DUMMY VARCHAR2(1);
BEGIN
  IF (P_RECORD_STATUS = 'INSERT') THEN
    DECLARE
      CURSOR C IS
        SELECT  '1'
        FROM    BA_WAREHOUSES
        WHERE   (BLDG_CD = P_BLDG_CD OR
                 (BLDG_CD IS NULL AND
                 P_BLDG_CD IS NULL ))
        AND     WHSE_NBR = P_WHSE_NBR
        AND     (PORT_CD = P_PORT_CD OR
                 (PORT_CD IS NULL AND
                 P_PORT_CD IS NULL ));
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
  ELSE
    DECLARE
      CURSOR C IS
        SELECT  '1'
        FROM    BA_WAREHOUSES
        WHERE   (BLDG_CD = P_BLDG_CD OR
                 (BLDG_CD IS NULL AND
                 P_BLDG_CD IS NULL ))
        AND     WHSE_NBR = P_WHSE_NBR
        AND     (PORT_CD = P_PORT_CD OR
                 (PORT_CD IS NULL AND
                 P_PORT_CD IS NULL ))
        AND     P_WHSE_CD != WHSE_CD
        AND     P_PORT_CD != PORT_CD;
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
  END IF;
END;
```

### PU CGSP$DERIVE_BA_WAREHOUSES_WHSE (Procedure, 24 lines)

```plsql
/* CGSP$DERIVE_BA_WAREHOUSES_WHSE */
PROCEDURE CGSP$DERIVE_BA_WAREHOUSES_WHSE(
   P_WHSE_NBR IN OUT NUMBER        /* Target Item                          */
  ,P_PORT_CD  IN     NUMBER        /* Value in Item :BA_WAREHOUSES.PORT_CD */
  ,P_BLDG_CD  IN     VARCHAR2) IS  /* Value in Item :BA_WAREHOUSES.BLDG_CD */
/* Derive the next sequence within parent, by performing query on base table */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT nvl(max(WHSE_NBR),0) + 1
      FROM   BA_WAREHOUSES
      WHERE  nvl(BLDG_CD, '1') = nvl(P_BLDG_CD, '1')
      AND    nvl(PORT_CD, 1) = nvl(P_PORT_CD, 1);
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_WHSE_NBR;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGRI$CHK_BA_BUILDINGS (Procedure, 29 lines)

```plsql
/* CGRI$CHK_BA_BUILDINGS */
PROCEDURE CGRI$CHK_BA_BUILDINGS(
   P_CHECK_BOTH IN BOOLEAN       /* Check FKs validated in BOTH (client/server)? */
  ,P_BLDG_CD    IN VARCHAR2      /* Item value                                   */
  ,P_PORT_CD    IN NUMBER  ) IS  /* Item value                                   */
/* Validate that the deletion of the record is permitted    */
/* by checking for the existence of rows in related tables. */
  CG$DUMMY VARCHAR2(1);  /* Dummy variable */
BEGIN
  /* Deletion of BA_BUILDINGS prevented if BA_WAREHOUSES records exist */
  /* Foreign key(s): BW_BB_FK                                          */
  DECLARE
    CURSOR C IS
      SELECT  '1'
      FROM    BA_WAREHOUSES BW
      WHERE   BW.BLDG_CD = P_BLDG_CD
      AND     BW.PORT_CD = P_PORT_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    CG$DUMMY;
    IF C%FOUND THEN
      CLOSE C;
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists', 'BA_BUILDINGS','BA_WAREHOUSES' ), 'E', 'OFG', 5);
      Des$Form_errors.RAISE_FAILURE;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGRI$CHK_BA_WAREHOUSES (Procedure, 31 lines)

```plsql
/* CGRI$CHK_BA_WAREHOUSES */
PROCEDURE CGRI$CHK_BA_WAREHOUSES(
   P_CHECK_BOTH IN BOOLEAN       /* Check FKs validated in BOTH (client/server)? */
  ,P_WHSE_CD    IN VARCHAR2      /* Item value                                   */
  ,P_PORT_CD    IN NUMBER  ) IS  /* Item value                                   */
/* Validate that the deletion of the record is permitted    */
/* by checking for the existence of rows in related tables. */
  CG$DUMMY VARCHAR2(1);  /* Dummy variable */
BEGIN
  /* Deletion of BA_WAREHOUSES prevented if BA_OWNERSHIPS records exist */
  /* Foreign key(s): BOW_BW_FK                                          */
  DECLARE
    CURSOR C IS
      SELECT  '1'
      FROM    BA_OWNERSHIPS BOW
      WHERE   (BOW.WHSE_CD = P_WHSE_CD OR
              (BOW.WHSE_CD IS NULL AND
               P_WHSE_CD IS NULL ))
      AND     BOW.PORT_CD = P_PORT_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    CG$DUMMY;
    IF C%FOUND THEN
      CLOSE C;
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists', 'BA_WAREHOUSES','BA_OWNERSHIPS' ), 'E', 'OFG', 5);
      Des$Form_errors.RAISE_FAILURE;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGTE$CHECK_CONSTRAINT_VIO (Function, 45 lines)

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
    IF (constraint_name = 'BB_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'رقم المبنـى,الجمــــــرك' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'SDP_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'رمز المنفذ' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'BW_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'الرمز,رمز الجمرك للمستورد' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'BW_BW_UK_UK') THEN
      Des$Form_errors.PUSH('لا يمكن تكرار رقم المستودع في نفس المبنى بنفس الجمرك', 'E', 'OFG', 0);
    ELSIF (constraint_name = 'IMP_PK') THEN
      Des$Form_errors.PUSH('هذا السجل مدخل سابقاً - أعد ادخال البيانات', 'E', 'OFG', 0);
    ELSIF (constraint_name = 'IMP_BUSID_UK') THEN
      Des$Form_errors.PUSH('هذا السجل مدخل سابقاً - أعد ادخال البيانات', 'E', 'OFG', 0);
    ELSE
      Des$Form_errors.PUSH(P_SERVER_MSG, 'I', 'OFG', 0);
    END IF;
  ELSIF (P_SERVER_ERR = 2290) THEN
    Des$Form_errors.PUSH(P_SERVER_MSG, 'I', 'OFG', 0);
  END IF;
  RETURN( TRUE );
END;
```

### PU CG$WHEN_NEW_FORM_INSTANCE (Procedure, 14 lines)

```plsql
/* CG$WHEN_NEW_FORM_INSTANCE */
PROCEDURE CG$WHEN_NEW_FORM_INSTANCE IS
BEGIN
/* CGBS$STARTUP */
/* Perform start-up processing for Block Synchronization */
BEGIN
  /* Set the defaults for the globals */
  :GLOBAL.CG$QUERY_MODE := 'A';
  /* Set the relations to the default query mode */
  CGBS$.SET_RELATIONS( :GLOBAL.CG$QUERY_MODE );
  /* Set the query mode items */
  CGBS$SET_QUERY_MODE( :GLOBAL.CG$QUERY_MODE );
END;
END;
```

### PU CGBS$TOGGLE (Procedure, 24 lines)

```plsql
/* CGBS$TOGGLE */
PROCEDURE CGBS$TOGGLE(
   P_QUERY_MODE IN OUT VARCHAR2) IS  /* Query Mode */
/* Toggle query mode between BSMON and BSMOFF, set all query mode items, */
/* display query mode message, set the relations and ensure that the     */
/* canvas is coordinated.                                                */
BEGIN
  /* Toggle the mode */
  IF (P_QUERY_MODE != 'A') THEN
    P_QUERY_MODE := 'A';
  ELSE
    P_QUERY_MODE := 'A';
  END IF;
  /* Set all the items */
  CGBS$SET_QUERY_MODE( P_QUERY_MODE );
  /* Display query mode messages */
  CGBS$MESSAGE_QUERY_MODE( P_QUERY_MODE );
  /* Set the relations */
  CGBS$.SET_RELATIONS( P_QUERY_MODE );
  /* If the query mode is AutoQuery, coordinate outstanding blocks */
  IF (P_QUERY_MODE = 'A') THEN
    CGBS$.COORD_VISIBLE_BLKS( :SYSTEM.CURSOR_BLOCK );
  END IF;
END;
```

### PU CGBS$SET_QUERY_MODE (Procedure, 7 lines)

```plsql
/* CGBS$SET_QUERY_MODE */
PROCEDURE CGBS$SET_QUERY_MODE(
   P_QUERY_MODE IN VARCHAR2) IS  /* Query Mode */
/* Set all query items to the current query mode */
BEGIN
  NULL;
END;
```

### PU CGBS$MESSAGE_QUERY_MODE (Procedure, 11 lines)

```plsql
/* CGBS$MESSAGE_QUERY_MODE */
PROCEDURE CGBS$MESSAGE_QUERY_MODE(
   P_QUERY_MODE IN VARCHAR2) IS  /* Query Mode */
/* Send a message to the status line indicating the current query mode */
BEGIN
  IF (P_QUERY_MODE = 'A') THEN
    Des$Form_errors.PUSH('Auto-query mode on', 'I', 'OFG', 0);
  ELSE
    Des$Form_errors.PUSH('Auto-query mode off', 'I', 'OFG', 0);
  END IF;
END;
```

### PU LOV_IMPR (Procedure, 39 lines)

```plsql
PROCEDURE LOV_IMPR IS
 RET NUMBER;
   pl_id   ParamList;

 BEGIN
   pl_id := Get_Parameter_List('LOV_CITIES');
   IF Id_Null(pl_id) THEN
     pl_id := Create_Parameter_List('LOV_CITIES');
     IF Id_Null(pl_id) THEN
       ret := Str.Dispalert('Error creating parameter list LOV_CITIES ', 'SYSTEM_ERROR');
       RAISE Form_Trigger_Failure;
     END IF;

   Add_Parameter(pl_id, 'WINDOW_TITLE ', TEXT_PARAMETER,'قائمة المدن العالميه');
   Add_Parameter(pl_id, 'WINDOW_WIDTH ', TEXT_PARAMETER, 7.5);
   Add_Parameter(pl_id, 'WINDOW_X_POS', TEXT_PARAMETER, .5);
   Add_Parameter(pl_id, 'WINDOW_Y_POS', TEXT_PARAMETER, .8);



   CALL_FORM('LOV_IMPR.fmx ',
              no_hide,
              no_replace,
              no_query_only,
              pl_id);


 	IF  :GLOBAL.IMPR_NBR IS NOT NULL THEN
	    :BA_WAREHOUSES.IMPR_NBR :=:GLOBAL.IMPR_NBR ;
	    :BA_WAREHOUSES.L_IMP_ARBC_IMPR_NAME2 :=:GLOBAL.IMPR_NAME ;
 	END IF;

   Destroy_Parameter_List(pl_id);
   ELSE
     ret := Str.DispAlert('Parameter list '||'LOV_CITIES'||' already exists!','INFORMATION');
     RAISE Form_Trigger_Failure;
   END IF;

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
PROCEDURE ADJ_FUNS IS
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
| CIC_AMSG | CIC_AMSG | File |
| SEC_LIB | SEC_LIB | File |
| CAPTION | caption | File |
| OFGBSL | OFGBSL | File |
| CIC_LIB | CIC_LIB | File |
| D2KWUTIL | d2kwutil | File |

### 10.2 Package-qualified calls found in the code (library or database — classification in 10.3)

| Call | Count of callers | Callers |
|---|---|---|
| ACTIVITY.ADD_ACTIVITY | 6 | BA_BUILDINGS.PRE-DELETE, BA_BUILDINGS.PRE-INSERT, BA_BUILDINGS.PRE-UPDATE, BA_WAREHOUSES.PRE-DELETE, BA_WAREHOUSES.PRE-INSERT, BA_WAREHOUSES.PRE-UPDATE |
| ADJ_PRN.ADJ_REPORT_PRINTER | 2 | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| CG$DUMMY | 5 | PU CGFK$CHK_BA_WAREHOUSES_BW_BB_F, PU CGRI$CHK_BA_BUILDINGS, PU CGRI$CHK_BA_WAREHOUSES, PU CGUV$CHK_BW_BW_UK_UK, PU CGUV$CHK_BW_PK |
| CG$SPSS1600_GLOBALS.BA_BUILDINGS_WHERE | 1 | BA_BUILDINGS.PRE-QUERY |
| CG$SPSS1600_GLOBALS.BA_WAREHOUSES_WHERE | 1 | BA_WAREHOUSES.PRE-QUERY |
| CGBS$.CLEAR_MASTER_DETAIL | 1 | FORM.ON-CLEAR-DETAILS |
| CGBS$.COORD_VISIBLE_BLKS | 1 | PU CGBS$TOGGLE |
| CGBS$.DO_KEYQRY | 1 | FORM.KEY-CQUERY |
| CGBS$.NEW_BLOCK | 1 | FORM.WHEN-NEW-BLOCK-INSTANCE |
| CGBS$.QUERY_DETAILS | 1 | FORM.ON-POPULATE-DETAILS |
| CGBS$.SET_RELATIONS | 2 | PU CG$WHEN_NEW_FORM_INSTANCE, PU CGBS$TOGGLE |
| CGBS2$.DO_COMMIT_DIALOGUE | 1 | FORM.KEY-CLRREC |
| CGBS2$.IS_COMMIT_NEEDED | 1 | FORM.KEY-CLRREC |
| CGBS2$.IS_RECORD_DIRTY | 1 | FORM.KEY-CLRREC |
| CGBS2$.SET_COORD_STYLE | 1 | FORM.WHEN-NEW-FORM-INSTANCE |
| CGBS2$.SET_QRY_ON_ENTRY | 1 | FORM.WHEN-NEW-FORM-INSTANCE |
| CGHP$CALL_MS_HELP | 3 | BA_BUILDINGS.KEY-HELP, BA_WAREHOUSES.KEY-HELP, FORM.KEY-HELP |
| CGHP$PRE_FORM | 1 | FORM.PRE-FORM |
| CGTE$OTHER_EXCEPTIONS | 15 | BA_BUILDINGS.KEY-DELREC, BA_BUILDINGS.KEY-HELP, BA_BUILDINGS.PORT_CD.WHEN-VALIDATE-ITEM, BA_BUILDINGS.POST-QUERY, BA_WAREHOUSES.IMPR_NBR.WHEN-VALIDATE-ITEM, BA_WAREHOUSES.KEY-DELREC, BA_WAREHOUSES.KEY-HELP, BA_WAREHOUSES.PORT_CD.WHEN-VALIDATE-ITEM … (+7) |
| CGTE$POP_ERROR_STACK | 2 | BA_BUILDINGS.ON-ERROR, BA_WAREHOUSES.ON-ERROR |
| CGTE$STRIP_CONSTRAINT | 3 | BA_BUILDINGS.ON-ERROR, BA_WAREHOUSES.ON-ERROR, PU CGTE$CHECK_CONSTRAINT_VIO |
| CGTE$STRIP_FIRST_ERROR | 1 | PU CGTE$CHECK_CONSTRAINT_VIO |
| DES$FORM_ERRORS.MSGGETTEXT | 13 | BA_BUILDINGS.KEY-HELP, BA_BUILDINGS.ON-ERROR, BA_BUILDINGS.PRE-QUERY, BA_WAREHOUSES.KEY-HELP, BA_WAREHOUSES.ON-ERROR, BA_WAREHOUSES.PRE-QUERY, BA_WAREHOUSES.WHSE_CD.WHEN-VALIDATE-ITEM, FORM.KEY-CQUERY … (+5) |
| DES$FORM_ERRORS.PUSH | 17 | BA_BUILDINGS.KEY-HELP, BA_BUILDINGS.ON-ERROR, BA_BUILDINGS.PORT_CD.WHEN-VALIDATE-ITEM, BA_BUILDINGS.POST-QUERY, BA_BUILDINGS.PRE-QUERY, BA_WAREHOUSES.IMPR_NBR.WHEN-VALIDATE-ITEM, BA_WAREHOUSES.KEY-HELP, BA_WAREHOUSES.ON-ERROR … (+9) |
| DES$FORM_ERRORS.RAISE_FAILURE | 10 | BA_BUILDINGS.ON-ERROR, BA_BUILDINGS.PORT_CD.WHEN-VALIDATE-ITEM, BA_BUILDINGS.PRE-QUERY, BA_WAREHOUSES.ON-ERROR, BA_WAREHOUSES.PRE-QUERY, BA_WAREHOUSES.WHSE_CD.WHEN-VALIDATE-ITEM, FORM.KEY-CQUERY, FORM.KEY-NXTKEY … (+2) |
| ERR_DB.GET_LAST_ERROR | 1 | FORM.ON-ERROR |
| GNRL.GET_CUSTOMS_SETTING | 1 | FORM.WHEN-NEW-FORM-INSTANCE |
| HIJDATE.CUR_HIJ_DATE | 7 | FORM.KEY-DUPREC, FORM.KEY-EDIT, FORM.KEY-F5, FORM.WHEN-WINDOW-ACTIVATED, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED, TOOLBAR.RE_ENTER_QUERY.WHEN-BUTTON-PRESSED, TOOLBAR.SAVE.WHEN-BUTTON-PRESSED |
| HIJDATE.VALID_HIJ_DATE | 1 | TITLE.SYSTEM_DATE.WHEN-VALIDATE-ITEM |
| KEY_CONTROL.FOUND_KEY | 3 | FORM.KEY-EXIT, FORM.PRE-FORM, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED |
| MSG_FOR_USER.IS_MSG_FOR_USR | 1 | PU FOR_EDI_MSG |
| REP.RUN_PRODUCT | 2 | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| SEC_DLL.ISWNDCAPTIONDISPLAYED | 1 | FORM.WHEN-NEW-FORM-INSTANCE |
| SEC_DLL.TOGGLEWNDCAPTION | 1 | PU TOGGEL_WND |
| STR.DISPALERT | 6 | FORM.KEY-DELREC, PU EDI_MSG_LOV, PU EXECUTE_FUNCTION, PU LOV_IMPR, PU PRINT_REPORT, TOOLBAR.EXIT.WHEN-BUTTON-PRESSED |
| STR.DISPARBMSG | 1 | BA_WAREHOUSES.POST-QUERY |
| TMPLT.ENB_DIS_FUN_BUT | 4 | FORM.KEY-EXIT, FORM.WHEN-NEW-FORM-INSTANCE, FORM.WHEN-WINDOW-ACTIVATED, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED |
| TMPLT.FUN_ITEMS | 2 | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| TMPLT.KEYB_UP_DOWN | 3 | FORM.KEY-F9, TOOLBAR.KEY-DOWN, TOOLBAR.KEY-UP |
| TMPLT.KEY_DELETE_RECORD | 2 | BA_BUILDINGS.KEY-DELREC, BA_WAREHOUSES.KEY-DELREC |
| TMPLT.LOAD_FUNCTIONS | 1 | FORM.WHEN-NEW-FORM-INSTANCE |
| TMPLT.MOUSE_DOWN | 1 | FORM.WHEN-MOUSE-DOWN |
| TMPLT.MOUSE_ENTER | 25 | LSIDE.FN1.WHEN-MOUSE-ENTER, LSIDE.FN10.WHEN-MOUSE-ENTER, LSIDE.FN11.WHEN-MOUSE-ENTER, LSIDE.FN12.WHEN-MOUSE-ENTER, LSIDE.FN13.WHEN-MOUSE-ENTER, LSIDE.FN14.WHEN-MOUSE-ENTER, LSIDE.FN15.WHEN-MOUSE-ENTER, LSIDE.FN16.WHEN-MOUSE-ENTER … (+17) |
| TMPLT.MOUSE_LEAVE | 25 | LSIDE.FN1.WHEN-MOUSE-LEAVE, LSIDE.FN10.WHEN-MOUSE-LEAVE, LSIDE.FN11.WHEN-MOUSE-LEAVE, LSIDE.FN12.WHEN-MOUSE-LEAVE, LSIDE.FN13.WHEN-MOUSE-LEAVE, LSIDE.FN14.WHEN-MOUSE-LEAVE, LSIDE.FN15.WHEN-MOUSE-LEAVE, LSIDE.FN16.WHEN-MOUSE-LEAVE … (+17) |
| TMPLT.POPULATE_FUNCTIONS | 2 | FORM.KEY-F9, TOOLBAR.FUN_BUT.WHEN-MOUSE-UP |
| WIN_API_SESSION.CHANGE_MDI_ICON | 1 | FORM.PRE-FORM |
| WIN_API_SESSION.TIMEOUT_DELETE_TIMER | 2 | FORM.PRE-FORM, FORM.WHEN-TIMER-EXPIRED |
| WIN_API_SESSION.TIMEOUT_GET_INACTIVE_TIME | 1 | FORM.WHEN-TIMER-EXPIRED |
| WIN_API_SESSION.TIMEOUT_START_TIMER | 1 | FORM.WHEN-NEW-FORM-INSTANCE |
| WIN_API_UTILITY.GET_ACTIVE_WINDOW | 3 | FORM.PRE-FORM, FORM.WHEN-NEW-FORM-INSTANCE, PU TOGGEL_WND |


### 10.4 Called forms

| Caller | Built-in | Arguments (verbatim) | ADD_PARAMETER calls in the same unit (name, type, value) |
|---|---|---|---|
| PU PRINT_REPORT | CALL_FORM | `V_CALLED_FORM, no_hide, no_replace, no_query_only, pl_id` | P_USER_ID TEXT_PARAMETER = :PARAMETER.P_USER_ID; P_USER_NAME TEXT_PARAMETER = :PARAMETER.P_USER_NAME; P_WS_ID TEXT_PARAMETER = :PARAMETER.P_WS_ID; P_CURR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_CURR_PORT_CD; P_PORT_TYPE TEXT_PARAMETER = :PARAMETER.P_PORT_TYPE; P_GROUP_CD TEXT_PARAMETER = :PARAMETER.P_GROUP_CD; P_USER_TYPE TEXT_PARAMETER = :PARAMETER.P_USER_TYPE; P_JOB_ID TEXT_PARAMETER = :PARAMETER.P_JOB_ID; P_CLASS_CD TEXT_PARAMETER = :PARAMETER.P_CLASS_CD; P_MODULE_ID TEXT_PARAMETER = TMPLT.FUN_ITEMS(ROW_COUNT).MID; P_MODULE_NAME TEXT_PARAMETER = V_MOD_NAME; P_BRKR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_BRKR_PORT_CD; P_SHPG_AGNT_NBR TEXT_PARAMETER = :PARAMETER.P_SHPG_AGNT_NBR; P_BRKR_NBR TEXT_PARAMETER = :PARAMETER.P_BRKR_NBR; P_LIC_TYPE TEXT_PARAMETER = :PARAMETER.P_LIC_TYPE; P_BANK_CD TEXT_PARAMETER = :PARAMETER.P_BANK_CD; P_BANK_BRNCH_CD TEXT_PARAMETER = :PARAMETER.P_BANK_BRNCH_CD; P_SYS_ID TEXT_PARAMETER = :GLOBAL.SYSTEM_OBJ; P_REP_NO TEXT_PARAMETER = V_SEQ_NO; DESTYPE TEXT_PARAMETER = 'PRINTER'; PARAMFORM TEXT_PARAMETER = 'NO'; ORACLE_SHUTDOWN TEXT_PARAMETER = 'YES'; MAXIMIZE TEXT_PARAMETER = 'YES' |
| PU EXECUTE_FUNCTION | CALL_FORM | `V_CALLED_FORM, no_hide, no_replace, no_query_only, pl_id` | P_USER_ID TEXT_PARAMETER = :PARAMETER.P_USER_ID; P_USER_NAME TEXT_PARAMETER = :PARAMETER.P_USER_NAME; P_WS_ID TEXT_PARAMETER = :PARAMETER.P_WS_ID; P_CURR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_CURR_PORT_CD; P_PORT_TYPE TEXT_PARAMETER = :PARAMETER.P_PORT_TYPE; P_GROUP_CD TEXT_PARAMETER = :PARAMETER.P_GROUP_CD; P_USER_TYPE TEXT_PARAMETER = :PARAMETER.P_USER_TYPE; P_JOB_ID TEXT_PARAMETER = :PARAMETER.P_JOB_ID; P_CLASS_CD TEXT_PARAMETER = :PARAMETER.P_CLASS_CD; P_MODULE_ID TEXT_PARAMETER = TMPLT.FUN_ITEMS(ROW_COUNT).MID; P_MODULE_NAME TEXT_PARAMETER = V_MOD_NAME; P_BRKR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_BRKR_PORT_CD; P_SHPG_AGNT_NBR TEXT_PARAMETER = :PARAMETER.P_SHPG_AGNT_NBR; P_BRKR_NBR TEXT_PARAMETER = :PARAMETER.P_BRKR_NBR; P_LIC_TYPE TEXT_PARAMETER = :PARAMETER.P_LIC_TYPE; P_BANK_CD TEXT_PARAMETER = :PARAMETER.P_BANK_CD; P_BANK_BRNCH_CD TEXT_PARAMETER = :PARAMETER.P_BANK_BRNCH_CD; P_SYS_ID TEXT_PARAMETER = :GLOBAL.SYSTEM_OBJ; P_REP_NO TEXT_PARAMETER = V_SEQ_NO; P_REPORT_NO TEXT_PARAMETER = :GLOBAL.SYSTEM_OBJ \|\|'-'\|\|V_SEQ_NO; DESTYPE TEXT_PARAMETER = 'PRINTER'; PARAMFORM TEXT_PARAMETER = 'NO'; ORACLE_SHUTDOWN TEXT_PARAMETER = 'YES'; MAXIMIZE TEXT_PARAMETER = 'YES' |
| PU EXECUTE_FUNCTION | CALL_FORM | `V_CALLED_FORM, no_hide, no_replace, no_query_only, pl_id` | P_USER_ID TEXT_PARAMETER = :PARAMETER.P_USER_ID; P_USER_NAME TEXT_PARAMETER = :PARAMETER.P_USER_NAME; P_WS_ID TEXT_PARAMETER = :PARAMETER.P_WS_ID; P_CURR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_CURR_PORT_CD; P_PORT_TYPE TEXT_PARAMETER = :PARAMETER.P_PORT_TYPE; P_GROUP_CD TEXT_PARAMETER = :PARAMETER.P_GROUP_CD; P_USER_TYPE TEXT_PARAMETER = :PARAMETER.P_USER_TYPE; P_JOB_ID TEXT_PARAMETER = :PARAMETER.P_JOB_ID; P_CLASS_CD TEXT_PARAMETER = :PARAMETER.P_CLASS_CD; P_MODULE_ID TEXT_PARAMETER = TMPLT.FUN_ITEMS(ROW_COUNT).MID; P_MODULE_NAME TEXT_PARAMETER = V_MOD_NAME; P_BRKR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_BRKR_PORT_CD; P_SHPG_AGNT_NBR TEXT_PARAMETER = :PARAMETER.P_SHPG_AGNT_NBR; P_BRKR_NBR TEXT_PARAMETER = :PARAMETER.P_BRKR_NBR; P_LIC_TYPE TEXT_PARAMETER = :PARAMETER.P_LIC_TYPE; P_BANK_CD TEXT_PARAMETER = :PARAMETER.P_BANK_CD; P_BANK_BRNCH_CD TEXT_PARAMETER = :PARAMETER.P_BANK_BRNCH_CD; P_SYS_ID TEXT_PARAMETER = :GLOBAL.SYSTEM_OBJ; P_REP_NO TEXT_PARAMETER = V_SEQ_NO; P_REPORT_NO TEXT_PARAMETER = :GLOBAL.SYSTEM_OBJ \|\|'-'\|\|V_SEQ_NO; DESTYPE TEXT_PARAMETER = 'PRINTER'; PARAMFORM TEXT_PARAMETER = 'NO'; ORACLE_SHUTDOWN TEXT_PARAMETER = 'YES'; MAXIMIZE TEXT_PARAMETER = 'YES' |
| PU EDI_MSG_LOV | CALL_FORM | `'EDIMSG1220.fmx', no_hide, no_replace, no_query_only, pl_id` | WINDOW_TITLE TEXT_PARAMETER = 'EDI MESSAGES'; ROW_COUNT TEXT_PARAMETER = 12; P_USER_NAME TEXT_PARAMETER = :PARAMETER.P_USER_NAME; P_JOB_ID TEXT_PARAMETER = :PARAMETER.P_JOB_ID; P_CLASS_CD TEXT_PARAMETER = :PARAMETER.P_CLASS_CD; P_USER_TYPE TEXT_PARAMETER = :PARAMETER.P_USER_TYPE; P_USER_ID TEXT_PARAMETER = :PARAMETER.P_USER_ID |
| PU LOV_IMPR | CALL_FORM | `'LOV_IMPR.fmx ', no_hide, no_replace, no_query_only, pl_id` | WINDOW_TITLE  TEXT_PARAMETER = 'قائمة المدن العالميه'; WINDOW_WIDTH  TEXT_PARAMETER = 7.5; WINDOW_X_POS TEXT_PARAMETER = .5; WINDOW_Y_POS TEXT_PARAMETER = .8 |

### 10.5 Database tables / views referenced in SQL (12)

Extracted from active (non-comment) code. Record-group queries are listed in section 7.

| Object | DML used | Referenced in |
|---|---|---|
| BA_BUILDINGS | SELECT | BA_BUILDINGS.BLDG_NAME.WHEN-NEW-ITEM-INSTANCE, PU CGFK$CHK_BA_WAREHOUSES_BW_BB_F |
| BA_OWNERSHIPS | SELECT | PU CGRI$CHK_BA_WAREHOUSES |
| BA_WAREHOUSES | SELECT | PU CGRI$CHK_BA_BUILDINGS, PU CGSP$DERIVE_BA_WAREHOUSES_WHSE, PU CGUV$CHK_BW_BW_UK_UK, PU CGUV$CHK_BW_PK |
| IMPORTERS | SELECT | PU CGFK$CHK_BA_WAREHOUSES_BW_IMP_, PU CGFK$QRY_BA_WAREHOUSES_BW_IMP_ |
| SC_GROUP_ROLES | SELECT | PU CHECK_EDI_ROLE_ID, PU KEY_CONTROL |
| SC_PORT_SETTING | SELECT | PU CHECK_EDI_MSG_LOV, PU CHECK_EDI_MSG_TIMER, PU CHECK_TIMEOUT, PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| SC_SYSOBJ_ROLE_PRIVS | SELECT | PU KEY_CONTROL |
| SC_SYSTEM_OBJECTS | SELECT | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| SC_USER_EXCLUDED_ROLES | SELECT | PU CHECK_EDI_ROLE_ID, PU KEY_CONTROL |
| SC_USER_GROUPS | SELECT | PU CHECK_EDI_ROLE_ID, PU KEY_CONTROL |
| SC_USER_ROLES | SELECT | PU CHECK_EDI_ROLE_ID, PU KEY_CONTROL |
| SD_PORTS | SELECT | BA_BUILDINGS.WHEN-CREATE-RECORD, PU CGFK$CHK_BA_BUILDINGS_BB_SDP_F, PU CGFK$QRY_BA_BUILDINGS_BB_SDP_F |


## 11. Alerts

| Alert | Style | Title | Message | Buttons | Where used (by literal name) | Source |
|---|---|---|---|---|---|---|
| CG$ASK_COMMIT | Caution | MISSING SOURCE | Do you wish to commit the changes you have made? | Yes/No/Cancel | not referenced by literal name | None:None |
| CFG_ASK_COMMIT | Caution | MISSING SOURCE | هل تريد حفظ التغييرات ؟ | نعم/لا/إلغاء | not referenced by literal name | None:None |
| CFG_SYSTEM_ERROR | Stop | رسالة خطــأ بالنظام | MISSING SOURCE | موافق | not referenced by literal name | None:None |
| CFG_ERROR | Stop | رسالة خطأ | MISSING SOURCE | موافق | FORM.ON-ERROR | None:None |
| CFG_INFORMATION | Note | رسالة إرشاديه | MISSING SOURCE | موافق | FORM.ON-MESSAGE | None:None |
| CFG_WARNING_A | Caution | رسالة تحذيريه | MISSING SOURCE | موافق | not referenced by literal name | None:None |
| USR_WARNING_B | Caution | رسالة تحذيرية | MISSING SOURCE | موافق/إلغاء | not referenced by literal name | None:None |
| USR_WARNING_C | Caution | رسالة تحذيرية | MISSING SOURCE | موافق/إلغاء | not referenced by literal name | None:None |
| USR_CONFIRM | Caution | تأكـــــــيد | MISSING SOURCE | نعم/لا | not referenced by literal name | None:None |
| USR_CONFIRM_B | Caution | تأكـــــــيد | MISSING SOURCE | نعم/لا | not referenced by literal name | None:None |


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
| P_CLASS_CD | Number | 1 | – | PU EDI_MSG_LOV, PU EXECUTE_FUNCTION, PU FOR_EDI_MSG, PU PRINT_REPORT |
| P_JOB_ID | Number | default/OLB | – | PU EDI_MSG_LOV, PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| P_CURRENT_ITEM | default (CHAR) / OLB | default/OLB | – | FORM.WHEN-TIMER-EXPIRED |
| P_GROUP_CD | Number | 1 | – | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| P_USER_TYPE | Number | 1 | – | PU EDI_MSG_LOV, PU EXECUTE_FUNCTION, PU FOR_EDI_MSG, PU PRINT_REPORT |
| P_PORT_TYPE | Number | default/OLB | – | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| P_CURR_PORT_CD | Number | 30 | – | BA_BUILDINGS.WHEN-CREATE-RECORD, FORM.WHEN-NEW-FORM-INSTANCE, PU EXECUTE_FUNCTION, PU KEY_CONTROL, PU PRINT_REPORT |
| P_MODULE_ID | Number | 1143 | – | FORM.WHEN-NEW-FORM-INSTANCE, PU KEY_CONTROL |
| P_MODULE_NAME | default (CHAR) / OLB | إسم الشاشة | – | FORM.KEY-DUPREC, FORM.KEY-EDIT, FORM.KEY-F5, FORM.WHEN-WINDOW-ACTIVATED, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED, TOOLBAR.RE_ENTER_QUERY.WHEN-BUTTON-PRESSED, TOOLBAR.SAVE.WHEN-BUTTON-PRESSED |
| P_APPLICATION_NAME | default (CHAR) / OLB | إسم النظام | – | – |
| P_USER_ID | default (CHAR) / OLB | SYSADMIN | – | FORM.WHEN-NEW-FORM-INSTANCE, PU EDI_MSG_LOV, PU EXECUTE_FUNCTION, PU FOR_EDI_MSG, PU KEY_CONTROL, PU PRINT_REPORT |
| P_WS_ID | default (CHAR) / OLB | NO_TRM_DEF | – | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| P_USER_NAME | default (CHAR) / OLB | اسم المستخدم | – | FORM.KEY-DUPREC, FORM.KEY-EDIT, FORM.KEY-F5, FORM.WHEN-WINDOW-ACTIVATED, PU EDI_MSG_LOV, PU EXECUTE_FUNCTION, PU PRINT_REPORT, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED, TOOLBAR.RE_ENTER_QUERY.WHEN-BUTTON-PRESSED, TOOLBAR.SAVE.WHEN-BUTTON-PRESSED |
| CG$STARTUP_MODE | default (CHAR) / OLB | NORMAL | – | – |

### 12.1 :GLOBAL variables (17)

| Global | Read in | Written in |
|---|---|---|
| BLDG_CD | BA_BUILDINGS.PRE-QUERY | BA_BUILDINGS.BLDG_CD.WHEN-VALIDATE-ITEM, BA_BUILDINGS.POST-QUERY, FORM.WHEN-NEW-FORM-INSTANCE |
| CG$HP_HFILE | BA_BUILDINGS.KEY-HELP, BA_WAREHOUSES.KEY-HELP, FORM.KEY-HELP | BA_BUILDINGS.KEY-HELP, BA_WAREHOUSES.KEY-HELP, FORM.KEY-HELP |
| CG$HP_HPATH | BA_BUILDINGS.KEY-HELP, BA_WAREHOUSES.KEY-HELP, FORM.KEY-HELP | FORM.PRE-FORM |
| CG$QUERY_MODE | FORM.KEY-MENU, FORM.ON-POPULATE-DETAILS, FORM.WHEN-NEW-BLOCK-INSTANCE, PU CG$WHEN_NEW_FORM_INSTANCE | PU CG$WHEN_NEW_FORM_INSTANCE |
| EXEC_QUERY_NOW | BA_BUILDINGS.BLDG_NAME.WHEN-NEW-ITEM-INSTANCE, BA_BUILDINGS.POST-QUERY, BA_BUILDINGS.PRE-QUERY | BA_BUILDINGS.BLDG_CD.WHEN-VALIDATE-ITEM, BA_BUILDINGS.POST-QUERY, FORM.WHEN-NEW-FORM-INSTANCE |
| EXIT | FORM.KEY-EXIT, TOOLBAR.EXIT.WHEN-BUTTON-PRESSED | FORM.PRE-FORM, FORM.WHEN-NEW-FORM-INSTANCE |
| G_TIME_OUT | – | FORM.WHEN-NEW-FORM-INSTANCE, FORM.WHEN-TIMER-EXPIRED |
| IMPR_NAME | PU LOV_IMPR | – |
| IMPR_NBR | PU LOV_IMPR | – |
| ITEM_NAME | – | FORM.WHEN-NEW-FORM-INSTANCE |
| PORT_CD | BA_BUILDINGS.PRE-QUERY | BA_BUILDINGS.BLDG_CD.WHEN-VALIDATE-ITEM, BA_BUILDINGS.POST-QUERY, FORM.WHEN-NEW-FORM-INSTANCE |
| SHIP_CD | – | BA_BUILDINGS.BLDG_NAME.WHEN-NEW-ITEM-INSTANCE |
| SYSTEM_OBJ | PU EXECUTE_FUNCTION, PU PRINT_REPORT | PU EXECUTE_FUNCTION (DEFAULT_VALUE), PU PRINT_REPORT (DEFAULT_VALUE) |
| TIMER | – | FORM.WHEN-NEW-FORM-INSTANCE, PU WHEN_TIMER_EXPIRED_MSG |
| V_DELETE | PU KEY_CONTROL | PU KEY_CONTROL |
| V_INSERT | PU KEY_CONTROL | PU KEY_CONTROL |
| V_UPDATE | PU KEY_CONTROL | PU KEY_CONTROL |

### 12.2 :SYSTEM variables (15)

| Variable | Used in |
|---|---|
| BLOCK_STATUS | FORM.KEY-CLRREC |
| COORDINATION_OPERATION | FORM.ON-CLEAR-DETAILS |
| CURRENT_FORM | FORM.KEY-EDIT, FORM.KEY-EXIT, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED |
| CURSOR_BLOCK | BA_BUILDINGS.L_SDP_PORT_NAME.KEY-LISTVAL, BA_BUILDINGS.PORT_CD.KEY-LISTVAL, BA_WAREHOUSES.BLDG_CD.KEY-LISTVAL, BA_WAREHOUSES.IMPR_NBR.KEY-LISTVAL, BA_WAREHOUSES.PORT_CD.KEY-LISTVAL, BA_WAREHOUSES.WHSE_CD.KEY-LISTVAL … (+5) |
| CURSOR_ITEM | BA_BUILDINGS.L_SDP_PORT_NAME.KEY-LISTVAL, BA_BUILDINGS.PORT_CD.KEY-LISTVAL, BA_WAREHOUSES.BLDG_CD.KEY-LISTVAL, BA_WAREHOUSES.IMPR_NBR.KEY-LISTVAL, BA_WAREHOUSES.PORT_CD.KEY-LISTVAL, BA_WAREHOUSES.WHSE_CD.KEY-LISTVAL … (+3) |
| CURSOR_RECORD | BA_BUILDINGS.L_SDP_PORT_NAME.KEY-LISTVAL, BA_BUILDINGS.PORT_CD.KEY-LISTVAL, BA_WAREHOUSES.BLDG_CD.KEY-LISTVAL, BA_WAREHOUSES.IMPR_NBR.KEY-LISTVAL, BA_WAREHOUSES.PORT_CD.KEY-LISTVAL, BA_WAREHOUSES.WHSE_CD.KEY-LISTVAL … (+2) |
| CURSOR_VALUE | TITLE.SYSTEM_DATE.WHEN-VALIDATE-ITEM |
| FORM_STATUS | FORM.KEY-CLRFRM, FORM.KEY-DELREC, FORM.KEY-EXIT, TOOLBAR.SAVE.WHEN-BUTTON-PRESSED |
| LAST_RECORD | FORM.KEY-DOWN |
| MASTER_BLOCK | FORM.ON-CLEAR-DETAILS |
| MODE | BA_BUILDINGS.L_SDP_PORT_NAME.KEY-LISTVAL, BA_BUILDINGS.PORT_CD.KEY-LISTVAL, BA_WAREHOUSES.BLDG_CD.KEY-LISTVAL, BA_WAREHOUSES.IMPR_NBR.KEY-LISTVAL, BA_WAREHOUSES.PORT_CD.KEY-LISTVAL, BA_WAREHOUSES.WHSE_CD.KEY-LISTVAL … (+6) |
| RECORD_STATUS | BA_WAREHOUSES.IMPR_NBR.WHEN-VALIDATE-ITEM, BA_WAREHOUSES.PORT_CD.WHEN-VALIDATE-ITEM, FORM.KEY-EXIT |
| TRIGGER_BLOCK | FORM.KEY-CLRREC, FORM.KEY-CQUERY, FORM.ON-CLEAR-DETAILS |
| TRIGGER_ITEM | TITLE.SYSTEM_DATE.WHEN-VALIDATE-ITEM |
| TRIGGER_RECORD | BA_BUILDINGS.POST-QUERY, BA_WAREHOUSES.POST-QUERY |


## 13. Menu & Security

### 13.1 Menu and functions

| Property | Value |
|---|---|
| Menu module | `CIC_MENU`; SET_MENU_ITEM_PROPERTY not used |
| In-form "menu" | `LSIDE` side menu / `KEY-F9`: the module functions from `SC_SYSTEM_OBJECTS` (TMPLT). `EXEC_FUNS` and `ADJ_FUNS` are empty (`NULL;`) |
| Callers | menu only (no form calls SPSS1600) |

### 13.2 Data security

| Mechanism | Location | Details |
|---|---|---|
| Query scope | block BA_BUILDINGS (no WHERE clause) | **every building of every port** can be queried and changed; new buildings get the user's port. Kept (inventory 14 #1) |
| Port of a new record | BA_BUILDINGS.WHEN-CREATE-RECORD | `PORT_CD := P_CURR_PORT_CD`, item disabled (column usage SEL INS) |
| Role rights | PU KEY_CONTROL / FK_DISPLAY | `SC_SYSOBJ_ROLE_PRIVS` insert / update / delete of the module → SAVE / REMOVE buttons disabled |
| Activity log | PRE-INSERT, PRE-UPDATE, PRE-DELETE of both blocks | `ACTIVITY.ADD_ACTIVITY(18, 17 building / 18 warehouse, 1 / 2 / 3, key)` → `ACTIVITY_DB` |
| Privilege errors | BA_BUILDINGS.ON-ERROR (ORA-01031 + FRM-40508/9/10) | "ليس لديك صلاحية الادخال / التعديل / الحذف": table grants |

### 13.3 APEX mapping notes

- Application **203530**; page access by the application's existing privileges (CLAUDE.md §8); no authorization schemes.
  The KEY_CONTROL role rights are for the privilege administrators (f345 Page Functions / privileges).
- The ORA-01031 messages are not needed: APEX runs as the parsing schema.

## 14. Risk Assessment

| # | Risk | Location | Level | Reason | Proposed APEX approach |
|---|---|---|---|---|---|
| 1 | The master block has no WHERE clause: buildings of every port can be queried and changed | block BA_BUILDINGS | Medium | data scope wider than the port | Kept (behaviour first): search page and P0_PAGE_PK check without a port filter; open question §15 #1 |
| 2 | Typing an existing BLDG_CD queries it (globals in WHEN-VALIDATE-ITEM, COUNT + CLEAR_BLOCK + EXECUTE_QUERY in BLDG_NAME.WHEN-NEW-ITEM-INSTANCE); a new code goes on as a new record | BLDG_CD, BLDG_NAME, PRE-QUERY, POST-QUERY | Medium | cross-trigger globals | DA: FOS returns `P1600_BLDG_EXISTS`; Submit `EXECUTE_QUERY` only when Y; process sets `P0_PAGE_PK` |
| 3 | Master-detail with Prevent Masterless Operations; detail rows copy PORT_CD / BLDG_CD from the master | relation CGFK$BW_BB_FK, BA_WAREHOUSES.ON-ERROR 41105 / 41106 | Medium | coordination | Editable IG filtered by the master items, shown once the building is stored; column defaults from the master items |
| 4 | Detail DML with triggers (activity, derived WHSE_NBR, ownership check) | BA_WAREHOUSES PRE-INSERT / PRE-UPDATE / PRE-DELETE / KEY-DELREC | Medium | per-row logic | IG DML Target Type PL/SQL Code → `SPSS1600.BA_WAREHOUSES_SAVE_ROW` (IMPR1140 pattern) |
| 5 | WHSE_NBR = MAX + 1 within the building read at insert time | PU CGSP$DERIVE_BA_WAREHOUSES_WHSE | Low | concurrent inserts could get the same number (unique key BW_BW_UK_UK) | Kept as Forms; the constraint text BW_BW_UK_UK is a Text Message |
| 6 | IMPR_NBR not found is only a warning ('W'); the commit then fails on FK BW_IMP_FK; the LOV form shows importers of every port | IMPR_NBR.WHEN-VALIDATE-ITEM, PU LOV_IMPR | Low | inconsistent check | DA shows the text at once, row validation before the DML; LOV `LOV_IMPR` on the user's port (as 202530); open question §15 #2 |
| 7 | Master PRE-UPDATE fires only for a changed building in Forms; the APEX page saves the master on every SAVE | BA_BUILDINGS.PRE-UPDATE | Low | activity rows | `PRE_UPDATE` logs only when BLDG_NAME / BLDG_RMRKS changed |
| 8 | BLDG_NAME Required would stop the Submit EXECUTE_QUERY of #2 (APEX Value Required runs on every submit) | BLDG_NAME (CGSO$CHAR_MD) | Low | APEX behaviour | Required label + validation `BLDG_NAME REQUIRED` on CREATE / SAVE |
| 9 | Dead Designer code: CGUV$CHK_BW_BW_UK_UK, CGFK$CHK_BA_WAREHOUSES_BW_BB_F never called; CGFK$CLR_FK_ON_INS / _UPD and PORT_CD.WHEN-VALIDATE-ITEM never run (PORT_CD always set) | program units / triggers | Low | boilerplate | Dropped; constraint texts → Text Messages |
| 10 | LOV / KEY-LISTVAL checks, ON-ERROR, KEY-HELP, CGBS$ synchronisation, EDI timer, NIB / TMPLT frame | many | Low | boilerplate | Dropped / f345 page 0 |

## 15. Open Questions / Missing Sources

| # | Open question / missing source | Status (2026-11-29) | Why it matters | Needed from |
|---|---|---|---|---|
| 1 | The master block shows and changes the buildings of every port (no WHERE clause). Keep, or limit the search to the user's port? | Kept as Forms, to confirm | Data scope | Business owner |
| 2 | Owner LOV: the LOV form LOV_IMPR is called without a port (every port), but FK `BW_IMP_FK` (IMPR_NBR, PORT_CD) accepts only importers of the building's port. APEX LOV `LOV_IMPR` lists the importers of the user's port (same LOV as 202530) | Chosen as above, to confirm (a building of another port would need its own port) | LOV content | Business owner |
| 3 | DDL of `BA_BUILDINGS` (key `BB_PK`), `BA_WAREHOUSES` (key `BW_PK` = PORT_CD, WHSE_CD; unique `BW_BW_UK_UK` = BLDG_CD, WHSE_NBR, PORT_CD; FKs `BW_BB_FK`, `BW_IMP_FK`), child `BA_OWNERSHIPS` (FK `BOW_BW_FK`) | **MISSING SOURCE** – taken from the Forms items, ON-ERROR and Designer program units | Package types / grid key | DBA |
| 4 | Text of message 18-220 (BA_WAREHOUSES.POST-QUERY, importer not found while querying) | Dropped (outer join, the FK keeps the owner valid) | Label | – |
