# SPSS3120 – Inventory & Migration Risk Assessment

- **Form:** SPSS3120 (title `SPSS3120`, window `CGSO$WINDOW_1`): entries (gate-in) of the items of an export sea BL. Master block `VSSL_BL_ITEMS` (table `VSSL_BL_ITEMS`, single record, Update / Delete Allowed = false – used only to choose the BL item: port (= P_CURR_PORT_CD), manifest type 2 / 6, manifest number → date, BL sequence, item sequence, LOV forms `LOV_VSSL_MFSTS`, `LOV_VSSL_BLS`, `LOV_VSSL_BL_ITEMS`) and detail block `BL_ITEM_ENTRIES` (table `BL_ITEM_ENTRIES`, insert / update / delete, relation `CGFK$BIN_VBI_FK`): the quantity and weight entered for the item, with the remaining quantity / weight of the item. Side-menu functions `DSP_ITEM_ENTRS`, `DSP_DT_ENTRS`, `DSP_BL_ENTRS` (LOV form `LOV_BL_ENTRD_ITEMS`) and `ENTR_ALL_BL_ITEMS` (automatic entry of every item of the BL).
- **Source:** `forms/SPSS/SPSS3120_fmb.xml` (frmf2xml output, 383 KB); LOV forms `forms/COMMON/lov_forms/LOV_VSSL_MFSTS_fmb.xml`, `LOV_VSSL_BLS_fmb.xml`, `LOV_VSSL_BL_ITEMS_fmb.xml`, `LOV_BL_ENTRD_ITEMS_fmb.xml`
- **Target:** Oracle APEX 21.2 on Oracle Database 12.1.0.2, application **203530** (SPSS, built from f345), CLAUDE.md §4b, §4c

## 1. Summary

**Complexity: MEDIUM** · **business logic: MEDIUM** (BL / declaration state checks, quantity and weight against the remaining item balance, activity log, Tabadul DECINI message after an entry, automatic entry of the whole BL) · **Effort ESTIMATE: 2 developer-days** (converted 2026-12-01, not compiled / imported)

### 1.1 Counts

| Object | Count | Notes |
|---|---|---|
| Blocks | 6 | 2 base-table: `VSSL_BL_ITEMS` (single record, query keys only – Update / Delete Allowed = false), `BL_ITEM_ENTRIES` (detail, insert / update / delete); OLB frame TITLE, EDI_MSG, LSIDE, TOOLBAR |
| Items | 134 | VSSL_BL_ITEMS 40, BL_ITEM_ENTRIES 14, frame 80 |
| Triggers | 279 (114 with code) | Form 33 · Block 21 · Item 225; most are OLB frame / NIB / Designer KEY-LISTVAL guards |
| Trigger PL/SQL lines | 3,526 total / 2,588 active | business ≈ 420 active lines (WHEN-NEW-FORM-INSTANCE lists, POST-QUERY, WHEN-NEW-RECORD-INSTANCE of both blocks, MFST_NBR / BL_SEQ / ITEM_SEQ validation, BL_ITEM_ENTRIES DML triggers and item triggers) |
| Program units | 43 | 1,641 total / 1,119 active; business: `SADR_INI`, `EXEC_FUNS`, `ENTR_ALL_BL_ITEMS`, `DSP_QTYS`, `DISP_ITEM_DATA`, `DISP_BL_DATA`, `CALL_*_LOV`; `CHK_DCLTN_ATTCH` only in commented code; `ADJ_FUNS` is `NULL` |
| Relations | 1 | `CGFK$BIN_VBI_FK` VSSL_BL_ITEMS → BL_ITEM_ENTRIES (6 key columns) |
| LOVs / record groups | 2 / 2 | `CGDV$BL_ITEM_ENTRIES_MFST_TYPE` (hidden item), `CGFK$VSSL_BL_ITEMS_PORT_CD` (port not entrable); the real look-ups are LOV forms |
| Canvases / Windows | 5 / 1 | CG$PAGE_1 + OLB frame canvases |
| Module parameters | 21 | frame parameters (P_CLASS_CD used: 19 customs security, 22 export section) |
| Alerts / visual attributes | 10 / 51 | OLB alerts |
| Attached libraries | 17 | CIC_LIB (STR, HIJDATE, INTRFACE, ACTIVITY, GNRL), CIC_AMSG, TMPLT, NIB … |

### 1.2 Complexity rubric

| Metric | Value | Category |
|---|---|---|
| Data blocks | 2 base-table | Simple |
| Triggers | 114 with code (≈ 25 business) | Medium |
| Lines of PL/SQL | ≈ 600 business lines | Medium |
| Master–detail | 1 relation | Medium |
| Called forms / libraries | 4 LOV forms | Medium |
| Special features | master record never saved (key entry only), per-row remaining balance with `:GLOBAL.LAST_QTY / LAST_WT`, class-dependent lists, EDI DECINI message after insert, automatic bulk entry | Medium |

## 2. Module header

| Property | Value |
|---|---|
| Form name | SPSS3120 |
| Title | MOD_3632845 |
| First navigation block | VSSL_BL_ITEMS |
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
  SPSS3120

MODIFIED
  APPDEV248       16/06/26  11:22 created by Form Generator for
                                  Form Builder Version 6.0.3.11.0

Repository APPLICATION SYSTEM
  SEA&DRY_SHPMT Version 1

PURPOSE
  To support Functions: SPSS3120

MODULE DESCRIPTION
.
تسجيل و صيانة أجزاء أصناف بوليصة صادر الى ساحة الشحن

MODULE NOTES
Developed by Application Design Transformer from Function SPSS3120
Candidate Module because it is an elementary Function
Identified as a screen because not overnight and not retrieval only
.
.



TABLE USAGES
  BASE   VSSL_BL_ITEMS                 SEL INS
  BASE   BL_ITEM_ENTRIES               SEL INS UPD DEL

WARNINGS - 16/06/26  11:22
  01362: Popup list has too many values; 7 valid values (maximum is
         5)
  01001: No PL/SQL block text for button item
         VSSL_BL_ITEMS.MF_LOV_BUT; Button has no functionality.
  01196: Column Usage VSSL_BL_ITEMS.MFST_DT has display length 11
         but format of length 10
  01001: No PL/SQL block text for button item
         VSSL_BL_ITEMS.BL_LOV_BUT; Button has no functionality.
  01196: Column Usage VSSL_BL_ITEMS. has display length 11 but
         format of length 10
  01001: No PL/SQL block text for button item
         VSSL_BL_ITEMS.BLI_LOV_BUT; Button has no functionality.
  01280: display length = 4, item length = 3;
  01280: display length = 27, item length = 25;
  01077: Implementation source object cgso$num_arb_do not found in
         Object Library
  01077: Implementation source object CGSO$NUM_ARB_DO not found in
         Object Library
  01077: Implementation source object CGSO$NUM_ARB_DO not found in
         Object Library
  01077: Implementation source object CGSO$NUM_ARB_DO not found in
         Object Library
  01280: display length = 5, item length = 4;
  01157: Foreign key item(s) in VSSL_BL_ITEMS not enterable; those
         in lookup not a unique key  (GDS_TYPE_DESC - Gds Type Desc)
  01157: Foreign key item(s) in VSSL_BL_ITEMS not enterable; those
         in lookup not a unique key  (PKG_TYPE_DESC - نوع الطرد)
  01139: No validation generated on partially specified foreign key
         BL_ITEM_ENTRIES.BINTRIES_OTI_FK

*******************************************************************
```


## 3. Blocks

> Properties absent from the XML are Forms defaults **or inherited from the object library** (`ParentModule`/`ParentName`); such values are shown as `default/OLB` (OLB properties: `forms/COMMON/olb/CIC_OLB_OLB.xml`).

| Block | Base table / Query data source | DML target | Type | Records displayed | Records buffered | WHERE clause | ORDER BY | Insert | Update | Delete | Query | Canvas(es) | Subclassed from |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| TITLE | – | – | control (non-DB) | default/OLB | default/OLB | – | – | default/OLB | default/OLB | default/OLB | default/OLB | – | CIC_OLB.olb:TITLE |
| EDI_MSG | – | – | control (non-DB) | default/OLB | default/OLB | – | – | default/OLB | default/OLB | default/OLB | default/OLB | – | CIC_OLB.olb:EDI_MSG |
| LSIDE | – | – | control (non-DB) | default/OLB | default/OLB | – | – | default/OLB | default/OLB | default/OLB | default/OLB | – | CIC_OLB.olb:LSIDE |
| TOOLBAR | – | – | control (non-DB) | default/OLB | default/OLB | – | – | default/OLB | default/OLB | default/OLB | default/OLB | – | CIC_OLB.olb:TOOLBAR |
| VSSL_BL_ITEMS | VSSL_BL_ITEMS | same as query source (default) | base-table | default/OLB | 4 | WHERE   ( VSSL_BL_ITEMS.PORT_CD= VSSL_BL_ITEMS.PORT_CD and VSSL_BL_ITEMS.MFST_TYPE= :VSSL_BL_ITEMS.MFST_TYPE and VSSL_BL_ITEMS.MFST_NBR=VSSL_BL_ITEMS.MFST_NBR and VSSL_BL_ITEMS.MFST_DT=VSSL_BL_ITEMS.MFST_DT ) | – | default/OLB | false | false | default/OLB | CG$PAGE_1 | cic_olb.olb:CGSO$BLOCK_NAV_NXT_BLK |
| BL_ITEM_ENTRIES | BL_ITEM_ENTRIES | same as query source (default) | base-table | default/OLB | 4 | – | – | default/OLB | default/OLB | default/OLB | default/OLB | CG$PAGE_1 | cic_olb.olb:CGSO$BLOCK_NAV_NXT_BLK |

Block `VSSL_BL_ITEMS` comment (decoded):

```text
*******************************************************************

BLOCK NAME
  VSSL_BL_ITEMS

TABLE COMMENT


TABLE USAGE COMMENT
  Autogenerated by App Des Transformer.

TABLE USAGES
  BASE   VSSL_BL_ITEMS                 SEL INS
  ...    PORT_CD                       SEL INS
  ...    MFST_TYPE                     SEL INS
  ...    MFST_NBR                      SEL INS
  ...    MFST_DT                       SEL INS
  ...    BL_SEQ                        SEL INS
  ...    ITEM_SEQ                      SEL INS
  ...    ITEM_GDS_DESC                 SEL
  ...    GDS_TYPE_CD                   SEL
  ...    ITEM_MARK                     SEL
  ...    CNTNR_SEQ                     SEL         NUL
  ...    ACTL_QTY                      SEL
  ...    ACTL_WGT                      SEL
  ...    PKG_TYPE_CD                   SEL

TUI DESCRIPTION


*******************************************************************
```

Block `BL_ITEM_ENTRIES` comment (decoded):

```text
*******************************************************************

BLOCK NAME
  BL_ITEM_ENTRIES

TABLE COMMENT
  مدخلات صنف البوليصة

TABLE USAGE COMMENT
  Autogenerated by App Des Transformer.

TABLE USAGES
  BASE   BL_ITEM_ENTRIES               SEL INS UPD DEL
  ...    ENTRY_DT                      SEL INS
  ...    ENTRY_LOC_CD                  SEL INS UPD
  ...    ENTRY_TYPE_CD                 SEL INS UPD
  ...    ENTRY_SEQ                     SEL INS
  ...    ENTRD_QTY                     SEL INS UPD
  ...    ENTRD_WT                      SEL INS UPD
  ...    ENTRY_RMRKS                   SEL INS UPD NUL
  ...    BL_SEQ                        SEL INS
  ...    PORT_CD                       SEL INS
  ...    MFST_NBR                      SEL INS
  ...    MFST_DT                       SEL INS
  ...    MFST_TYPE                         INS
  ...    ITEM_SEQ                      SEL INS

JOIN CONDITION
  BL_ITEM_ENTRIES.BL_SEQ = VSSL_BL_ITEMS.BL_SEQ
  BL_ITEM_ENTRIES.PORT_CD = VSSL_BL_ITEMS.PORT_CD
  BL_ITEM_ENTRIES.MFST_NBR = VSSL_BL_ITEMS.MFST_NBR
  BL_ITEM_ENTRIES.MFST_DT = VSSL_BL_ITEMS.MFST_DT
  BL_ITEM_ENTRIES.MFST_TYPE = VSSL_BL_ITEMS.MFST_TYPE
  BL_ITEM_ENTRIES.ITEM_SEQ = VSSL_BL_ITEMS.ITEM_SEQ

TUI DESCRIPTION


*******************************************************************
```


## 4. Items

> Legend: `–` = attribute not present in the XML (Forms default or inherited from the OLB property class named in "Subclass"). ItemType `–` therefore normally means *Text Item* unless the OLB class says otherwise (e.g. `CGSO$LOV_BUT` = button, `*_DO` = display-only text item).

### 4.1 Block `TITLE` (12 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | CGSO$CHECK_BOX_U | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 2 | CGSO$CHAR_ARB_ED | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 3 | CGSO$CHAR_ARB_DO_MLINE | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 4 | CGSO$CHAR_ARB_ORA_LOV | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 5 | CGSO$CHAR_ARB_DO_ENB_Y | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 6 | CGSO$CHAR_ARB_MLINE | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 7 | CGSO$CHAR_ARB | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 8 | CGSO$CHAR_ARB_DO | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 9 | SCREEN_NAME | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 10 | USER_NAME | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 11 | SYSTEM_DATE | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 12 | VERSION | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |

### 4.2 Block `EDI_MSG` (2 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | EDI_MSG_TXT | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 2 | EDI_MSG_LOVE_BUT | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |

### 4.3 Block `LSIDE` (50 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | FN1 | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 2 | FN50 | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 3 | FN2 | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 4 | FN49 | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 5 | FN3 | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 6 | FN48 | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 7 | FN4 | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 8 | FN47 | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 9 | FN5 | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 10 | FN46 | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 11 | FN6 | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 12 | FN45 | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 13 | FN7 | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 14 | FN44 | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 15 | FN8 | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 16 | FN43 | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 17 | FN9 | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 18 | FN42 | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 19 | FN10 | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 20 | FN41 | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 21 | FN11 | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 22 | FN40 | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 23 | FN12 | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 24 | FN39 | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 25 | FN13 | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 26 | FN38 | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 27 | FN14 | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 28 | FN37 | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 29 | FN15 | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 30 | FN36 | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 31 | FN16 | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 32 | FN17 | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 33 | FN34 | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 34 | FN35 | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 35 | FN18 | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 36 | FN33 | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 37 | FN19 | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 38 | FN32 | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 39 | FN20 | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 40 | FN31 | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 41 | FN21 | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 42 | FN30 | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 43 | FN22 | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 44 | FN29 | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 45 | FN23 | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 46 | FN28 | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 47 | FN24 | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 48 | FN27 | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 49 | FN25 | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 50 | FN26 | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |

### 4.4 Block `TOOLBAR` (16 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | DUMMY | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 2 | SAVE | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 3 | CLEAR_ALL | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 4 | EXIT | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 5 | EXIT1 | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 6 | ENTER | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 7 | EXECUTE | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 8 | REMOVE | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 9 | LIST_VALUE | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 10 | HELP | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 11 | LAST_REC | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 12 | RE_ENTER_QUERY | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 13 | FIRST_REC | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 14 | PAGE_UP | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 15 | PAGE_DOWN | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 16 | FUN_BUT | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – | – |

### 4.5 Block `VSSL_BL_ITEMS` (40 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | L_DCLTN_EDI_STA_CD | – | CGSO$CHAR_MD | – | – | – | false | false | – | – | – | – | false | false/false/false | – | – | – |
| 2 | PRINT_CNT | – | CGSO$CHAR_MD | – | – | – | false | false | – | – | – | – | false | false/false/false | – | – | – |
| 3 | L_VM_SHIP_CD | – | CGSO$NUMBER_MD | – | 11 | – | false | false | – | – | – | – | false | false/false/false | رقم تسجيل الباخرة | – | رقم تسجيل الباخرة |
| 4 | L_VB_BL_STG_CD | – | CGSO$NUMBER_MD | – | 2 | – | false | false | – | 1 | – | – | false | false/false/false | مرحلة البوليصة | – | مرحلة البوليصة |
| 5 | L_SGT_MARK_REQ | – | CGSO$CHECK_BOX_MD | Number | 2 | – | false | false | – | 0 | – | – | false | false/false/false | مطلوب رقم شاسيه؟ | – | checked=1 unchecked=0 |
| 6 | PORT_CD | – | CGSO$CHAR_ARB | Number | 4 | PORT_CD | – | true | CGFK$VSSL_BL_ITEMS_PORT_CD | – | – | CG$PAGE_1 | – | ·/false/· | رمـــز الجمــــــرك | – | رمز الجمرك - list of values available |
| 7 | PORT_CD2 | – | CGSO$LOV_BUT | – | – | – | – | – | – | – | – | CG$PAGE_1 | – | – | – | – | – |
| 8 | L_SDP_PORT_NAME | – | CGSO$CHAR_ARB_DO | – | 40 | – | false | false | – | – | – | CG$PAGE_1 | – | – | – | – | اسم الميناء العربي |
| 9 | MFST_TYPE | – | CGSO$POP_MD | Number | 2 | MFST_TYPE | – | – | – | 2 | – | CG$PAGE_1 | – | ·/false/· | نــوع المانفيست | – | 1=مانفيست وارد; 2=مانفيست صادر بضائع; 3=مانفيست صادر بترول; 4=مسافنة وارد -مباشر; 5=مسافنة صادر-مباشر; 6=صادر ايداع; 7=وارد من  الايداع/اسواق حرة |
| 10 | MFST_NBR | – | CGSO$NUMBER_MD | – | 7 | MFST_NBR | – | – | – | – | – | CG$PAGE_1 | – | ·/false/· | رقـــم المانفيسـت | – | رقم المانفيست |
| 11 | MF_LOV_BUT | – | CGSO$LOV_BUT | – | 2 | – | false | – | – | – | – | CG$PAGE_1 | – | – | – | – | – |
| 12 | MFST_DT | – | CGSO$HDATE_ARB_DO | – | – | MFST_DT | – | true | – | – | – | CG$PAGE_1 | – | ·/false/· | تاريخ المانفيست | – | تاريخ المانفيست |
| 13 | L_SHP_VSSL_ARBC_NAME | – | CGSO$CHAR_ARB_DO | – | 100 | – | false | false | – | – | – | CG$PAGE_1 | – | – | الباخــــــــــــرة | – | اسم الباخرة عربي |
| 14 | BL_SEQ | – | CGSO$NUMBER_MD | – | 10 | BL_SEQ | – | – | – | – | – | CG$PAGE_1 | – | ·/false/· | مسلسـل بوليصــة | – | مسلسل البوليصة |
| 15 | BL_LOV_BUT | – | CGSO$LOV_BUT | – | 2 | – | false | – | – | – | – | CG$PAGE_1 | – | – | – | – | – |
| 16 | L_VB_BL_NBR | – | CGSO$CHAR_EN_DO_MLINE | – | 25 | – | false | false | – | – | – | CG$PAGE_1 | – | ·/·/true | رقم البوليصة | – | الرقم الأصلي للبوليصة |
| 17 | L_DCLTN_DCLTN_NBR | – | CGSO$CHAR_EN_DO_MLINE | – | – | – | false | false | – | – | – | CG$PAGE_1 | – | – | رقم البيــــــــان | – | Enter value for رقم البيــــــــان |
| 18 | L_DCLTN_DCLTN_DT | – | CGSO$HDATE_ARB_DO | – | – | – | false | false | – | – | mi-mm-yyyy | CG$PAGE_1 | – | false/false/false | تاريخ البيان | – | Enter value for تاريخ البيان |
| 19 | L_DCLTN_DCLTN_STA_CD | – | CGSO$CHAR_EN_DO_MLINE | – | – | – | false | false | – | – | – | CG$PAGE_1 | – | – | حالة البيــان | – | Enter value for حالة البيــان |
| 20 | L_DCLTN_ST_DCLTN_STA_DESC | – | CGSO$CHAR_ARB_DO | – | – | – | false | false | – | – | – | CG$PAGE_1 | – | – | – | – | Enter value for |
| 21 | ITEM_SEQ | – | CGSO$NUMBER_MD | – | 5 | ITEM_SEQ | – | – | – | – | – | CG$PAGE_1 | – | ·/false/· | مسلسل الصنــــف | – | المسلسل بالبوليصة |
| 22 | BLI_LOV_BUT | – | CGSO$LOV_BUT | – | 2 | – | false | – | – | – | – | CG$PAGE_1 | – | – | – | – | – |
| 23 | ITEM_GDS_DESC | – | CGSO$CHAR_ARB_DO | – | 200 | ITEM_GDS_DESC | – | false | – | – | – | CG$PAGE_1 | – | ·/·/true | وصـف الصنـف | – | وصف الصنف |
| 24 | L_VB_STATS_DCLTN_ISN | – | CGSO$NUMBER_MD | – | 11 | – | false | false | – | – | – | – | false | false/false/false | Sd Stats Isn | – | – |
| 25 | L_VB_DCLTN_ISN | – | CGSO$NUMBER_MD | – | 11 | – | false | false | – | – | – | – | false | false/false/false | الرقم المبدئي للبيان | – | – |
| 26 | GDS_TYPE_CD | – | CGSO$NUMBER_ARB_WT_DO | – | 3 | GDS_TYPE_CD | – | true | – | – | – | CG$PAGE_1 | – | ·/·/true | نــــوع البضاعـــة | – | رمز نوع البضاعة |
| 27 | L_SGT_GDS_TYPE_DESC | – | CGSO$CHAR_ARB_DO | – | 60 | – | false | false | – | – | – | CG$PAGE_1 | – | ·/·/true | – | – | نوع البضاعة |
| 28 | ITEM_MARK | – | CGSO$CHAR_EN_DO_MLINE | – | 22 | ITEM_MARK | – | false | – | – | – | CG$PAGE_1 | – | ·/·/true | العلامة المميزة | – | العلامة المميزة/الشاسيه |
| 29 | CNTNR_SEQ | – | CGSO$NUMBER_DO | – | 5 | CNTNR_SEQ | – | – | – | – | – | CG$PAGE_1 | – | – | الحاويـــــــــــــــة | – | مسلسل الحاوية |
| 30 | L_VC_CNTNR_MRK | – | CGSO$CHAR_EN_DO_MLINE | – | 25 | – | false | false | – | – | – | CG$PAGE_1 | – | ·/·/true | – | – | العلامة المميزة |
| 31 | L_CNTT_CNTNR_TYPE | – | CGSO$CHAR_ARB_DO | – | 40 | – | false | false | – | – | – | CG$PAGE_1 | – | ·/·/false | نـوع الحاويـة | – | نوع الحاوية |
| 32 | L_VC_CNTNR_TYPE_CD | – | CGSO$NUMBER_MD | – | 3 | – | false | false | – | – | – | – | false | false/false/false | رمز نوع الحاوية | – | رمز نوع الحاوية |
| 33 | ACTL_QTY | – | CGSO$CHAR_ARB_DO | Number | 18 | ACTL_QTY | – | false | – | 0 | – | CG$PAGE_1 | – | ·/·/true | اجمالي الكميـــــة | – | وزن الصنف الوارد فعليا |
| 34 | L_PT_PKG_TYPE_DESC | – | CGSO$CHAR_ARB_DO | – | 60 | – | false | false | – | – | – | CG$PAGE_1 | – | ·/·/true | نوع الطرد | – | مسمي نوع الطرد |
| 35 | ACTL_WGT | – | CGSO$CHAR_ARB_DO | Number | 18 | ACTL_WGT | – | false | – | 0 | – | CG$PAGE_1 | – | ·/·/true | اجمالي الــوزن | – | وزن الصنف الفعلي |
| 36 | TOT_ENTRD_QTY | – | CGSO$NUMBER_DO | – | – | – | false | – | – | 0 | – | CG$PAGE_1 | – | ·/·/false | اجمالي كمية مدخلة | – | Enter value for اجمالي كمية مدخلة |
| 37 | REST_QTY | – | CGSO$NUMBER_DO | – | – | – | false | – | – | 0 | – | CG$PAGE_1 | – | ·/·/false | متبقي الكمية بانتظار الادخال | – | Enter value for متبقي الكمية بانتظار الادخال |
| 38 | TOT_ENTRD_WT | – | CGSO$NUMBER_DO | – | – | – | false | – | – | 0 | – | CG$PAGE_1 | – | ·/·/false | اجمالي وزن مدخل | – | Enter value for اجمالي وزن مدخل |
| 39 | REST_WT | – | CGSO$NUMBER_DO | – | – | – | false | – | – | 0 | – | CG$PAGE_1 | – | ·/·/false | متبقي الوزن بانتظار الادخال | – | Enter value for متبقي الوزن بانتظار الادخال |
| 40 | PKG_TYPE_CD | – | CGSO$NUMBER_MD | – | 4 | PKG_TYPE_CD | – | false | – | – | – | – | false | false/false/false | رمز نوع الطرد | – | رمز نوع الطرد |

### 4.6 Block `BL_ITEM_ENTRIES` (14 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | ENTRY_DT | – | CGSO$HDATE_ARB_DO | – | – | ENTRY_DT | – | true | – | $$DATE$$ | – | CG$PAGE_1 | – | ·/false/· | تاريخ الادخـــــال | – | تاريخ الاجراء |
| 2 | ENTRY_LOC_CD | – | CGSO$POP_MD | Number | 2 | ENTRY_LOC_CD | – | – | – | 1 | – | CG$PAGE_1 | – | – | جهة الادخال | – | 1=البوابة الجمركية; 2=المتروكات; 3=الساحة الجمركية; 4=منطقة الايداع |
| 3 | ENTRY_TYPE_CD | – | CGSO$POP_MD | Number | 2 | ENTRY_TYPE_CD | – | – | – | 2 | – | CG$PAGE_1 | – | – | نوع الادخـــــال | – | 1=حاوية كاملة; 2=طرود; 3=شحنة سائلة; 4=سايب; 5=وحدة |
| 4 | ENTRY_SEQ | – | CGSO$NUMBER_MD | – | 4 | ENTRY_SEQ | – | false | – | 1 | – | – | false | false/false/false | مسلسل دخول | – | مسلسل دخول |
| 5 | ENTRD_QTY | – | CGSO$NUMBER_MD | – | 18 | ENTRD_QTY | – | – | – | – | – | CG$PAGE_1 | – | – | الكمية المــــدخلة | – | الكمية |
| 6 | ENTRD_WT | – | CGSO$NUMBER_MD | – | 18 | ENTRD_WT | – | – | – | 0 | – | CG$PAGE_1 | – | – | الوزن المـــدخل | – | الوزن |
| 7 | ENTRY_RMRKS | – | CGSO$CHAR_ARB | – | – | ENTRY_RMRKS | – | – | – | – | – | CG$PAGE_1 | – | – | ملاحظــــــــــــات | – | ملاحظات |
| 8 | BL_SEQ | – | CGSO$NUMBER_MD | – | 10 | BL_SEQ | – | false | – | – | – | – | false | false/false/false | مسلسل البوليصة | VSSL_BL_ITEMS.BL_SEQ | مسلسل البوليصة |
| 9 | PORT_CD | – | CGSO$NUMBER_MD | – | 4 | PORT_CD | – | false | – | – | – | – | false | false/false/false | رمز الجمرك | VSSL_BL_ITEMS.PORT_CD | رمز الجمرك |
| 10 | MFST_NBR | – | CGSO$NUMBER_MD | – | 7 | MFST_NBR | – | false | – | – | – | – | false | false/false/false | رقم المانفيست | VSSL_BL_ITEMS.MFST_NBR | رقم المانفيست |
| 11 | MFST_DT | – | CGSO$DATE_MD | – | – | MFST_DT | – | false | – | – | – | – | false | false/false/false | تاريخ المانفيست | VSSL_BL_ITEMS.MFST_DT | تاريخ المانفيست |
| 12 | MFST_TYPE | – | CGSO$NUMBER_MD | – | 2 | MFST_TYPE | – | false | CGDV$BL_ITEM_ENTRIES_MFST_TYPE | – | – | – | false | false/false/false | نوع المانفيست | VSSL_BL_ITEMS.MFST_TYPE | - list of values available |
| 13 | MFST_TYPE2 | – | CGSO$LOV_BUT | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 14 | ITEM_SEQ | – | CGSO$NUMBER_MD | – | 5 | ITEM_SEQ | – | false | – | – | – | – | false | false/false/false | المسلسل بالبوليصة | VSSL_BL_ITEMS.ITEM_SEQ | المسلسل بالبوليصة |


## 5. Relations (master–detail)

| Relation | Master block | Detail block | Join condition | Delete behaviour | Deferred / Auto-query | Prevent masterless operations | Subclassed from |
|---|---|---|---|---|---|---|---|
| CGFK$BIN_VBI_FK | VSSL_BL_ITEMS | BL_ITEM_ENTRIES | VSSL_BL_ITEMS.PORT_CD = BL_ITEM_ENTRIES.PORT_CD AND     VSSL_BL_ITEMS.MFST_NBR = BL_ITEM_ENTRIES.MFST_NBR AND     VSSL_BL_ITEMS.MFST_DT = BL_ITEM_ENTRIES.MFST_DT AND     VSSL_BL_ITEMS.MFST_TYPE = BL_ITEM_ENTRIES.MFST_TYPE AND     VSSL_BL_ITEMS.ITEM_SEQ = BL_ITEM_ENTRIES.ITEM_SEQ AND     VSSL_BL_ITEMS.BL_SEQ = BL_ITEM_ENTRIES.BL_SEQ | not in XML → Forms default (Non-Isolated) | default (false)/default (false) | true | – |

## 6. Triggers


### 6.0 Trigger index

| # | Level | Owner | Trigger | Lines (total / active) | Exec. hierarchy | Source | Program units called |
|---|---|---|---|---|---|---|---|
| 1 | Form | FORM | KEY-EDIT | 21 / 1 | default (Override) | XML | – |
| 2 | Form | FORM | KEY-DUPREC | 10 / 1 | default (Override) | XML | – |
| 3 | Form | FORM | PRE-FORM | 36 / 10 | default (Override) | XML | – |
| 4 | Form | FORM | WHEN-NEW-FORM-INSTANCE | 222 / 68 | default (Override) | XML | CG$WHEN_NEW_FORM_INSTANCE |
| 5 | Form | FORM | WHEN-WINDOW-ACTIVATED | 29 / 1 | default (Override) | XML | – |
| 6 | Form | FORM | KEY-ENTQRY | 53 / 8 | default (Override) | XML | – |
| 7 | Form | FORM | ON-ERROR | 39 / 1 | default (Override) | XML | – |
| 8 | Form | FORM | ON-MESSAGE | 34 / 1 | default (Override) | XML | – |
| 9 | Form | FORM | KEY-CLRBLK | 28 / 10 | default (Override) | XML | – |
| 10 | Form | FORM | KEY-DELREC | 25 / 1 | default (Override) | XML | – |
| 11 | Form | FORM | KEY-F5 | 22 / 1 | default (Override) | XML | – |
| 12 | Form | FORM | KEY-F4 | 0 / 0 | default (Override) | OLB code (26 lines): `IF :SYSTEM.MODE <> 'ENTER-QUERY' THEN` | – |
| 13 | Form | FORM | KEY-NXTREC | 15 / 1 | default (Override) | XML | – |
| 14 | Form | FORM | KEY-PRVREC | 13 / 1 | default (Override) | XML | – |
| 15 | Form | FORM | KEY-DOWN | 17 / 1 | default (Override) | XML | – |
| 16 | Form | FORM | KEY-UP | 3 / 1 | default (Override) | XML | – |
| 17 | Form | FORM | KEY-SCRUP | 3 / 1 | default (Override) | XML | – |
| 18 | Form | FORM | KEY-SCRDOWN | 3 / 1 | default (Override) | XML | – |
| 19 | Form | FORM | KEY-PRINT | 13 / 1 | default (Override) | XML | – |
| 20 | Form | FORM | KEY-EXIT | 50 / 1 | default (Override) | XML | – |
| 21 | Form | FORM | WHEN-MOUSE-DOWN | 3 / 1 | default (Override) | XML | – |
| 22 | Form | FORM | KEY-EXEQRY | 21 / 8 | default (Override) | XML | – |
| 23 | Form | FORM | KEY-F9 | 26 / 23 | default (Override) | XML | ADJ_FUNS |
| 24 | Form | FORM | WHEN-TIMER-EXPIRED | 48 / 1 | default (Override) | XML | – |
| 25 | Form | FORM | KEY-HELP | 18 / 16 | default (Override) | XML | – |
| 26 | Form | FORM | WHEN-NEW-BLOCK-INSTANCE | 5 / 3 | default (Override) | XML | – |
| 27 | Form | FORM | ON-CLEAR-DETAILS | 10 / 8 | default (Override) | XML | – |
| 28 | Form | FORM | ON-POPULATE-DETAILS | 5 / 3 | default (Override) | XML | – |
| 29 | Form | FORM | KEY-CQUERY | 9 / 7 | default (Override) | XML | – |
| 30 | Form | FORM | KEY-CLRREC | 11 / 9 | default (Override) | XML | – |
| 31 | Form | FORM | KEY-NXTKEY | 6 / 4 | default (Override) | XML | – |
| 32 | Form | FORM | KEY-MENU | 8 / 3 | default (Override) | XML | CGBS$TOGGLE |
| 33 | Form | FORM | KEY-CLRFRM | 19 / 14 | default (Override) | XML | CG$WHEN_NEW_FORM_INSTANCE |
| 34 | Item | TITLE.CGSO$CHAR_ARB_ED | KEY-LISTVAL | 0 / 0 | default (Override) | OLB code (1 lines): `NULL;` | – |
| 35 | Item | TITLE.CGSO$CHAR_ARB_DO_ENB_Y | KEY-LISTVAL | 0 / 0 | default (Override) | OLB code (1 lines): `NULL;` | – |
| 36 | Item | TITLE.CGSO$CHAR_ARB_MLINE | KEY-LISTVAL | 0 / 0 | default (Override) | OLB code (1 lines): `NULL;` | – |
| 37 | Item | TITLE.CGSO$CHAR_ARB | KEY-LISTVAL | 0 / 0 | default (Override) | OLB code (1 lines): `NULL;` | – |
| 38 | Item | TITLE.CGSO$CHAR_ARB_DO | KEY-LISTVAL | 0 / 0 | default (Override) | OLB code (1 lines): `NULL;` | – |
| 39 | Item | TITLE.SYSTEM_DATE | WHEN-VALIDATE-ITEM | 13 / 12 | default (Override) | XML | – |
| 40 | Item | EDI_MSG.EDI_MSG_LOVE_BUT | WHEN-BUTTON-PRESSED | 0 / 0 | default (Override) | OLB code (1 lines): `EDI_MSG_LOV;` | – |
| 41 | Item | LSIDE.FN1 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 42 | Item | LSIDE.FN1 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 43 | Item | LSIDE.FN1 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 44 | Item | LSIDE.FN50 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 45 | Item | LSIDE.FN50 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 46 | Item | LSIDE.FN50 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 47 | Item | LSIDE.FN2 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 48 | Item | LSIDE.FN2 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 49 | Item | LSIDE.FN2 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 50 | Item | LSIDE.FN49 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 51 | Item | LSIDE.FN49 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 52 | Item | LSIDE.FN49 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 53 | Item | LSIDE.FN3 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 54 | Item | LSIDE.FN3 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 55 | Item | LSIDE.FN3 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 56 | Item | LSIDE.FN48 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 57 | Item | LSIDE.FN48 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 58 | Item | LSIDE.FN48 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 59 | Item | LSIDE.FN4 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 60 | Item | LSIDE.FN4 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 61 | Item | LSIDE.FN4 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 62 | Item | LSIDE.FN47 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 63 | Item | LSIDE.FN47 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 64 | Item | LSIDE.FN47 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 65 | Item | LSIDE.FN5 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 66 | Item | LSIDE.FN5 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 67 | Item | LSIDE.FN5 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 68 | Item | LSIDE.FN46 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 69 | Item | LSIDE.FN46 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 70 | Item | LSIDE.FN46 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 71 | Item | LSIDE.FN6 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 72 | Item | LSIDE.FN6 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 73 | Item | LSIDE.FN6 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 74 | Item | LSIDE.FN45 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 75 | Item | LSIDE.FN45 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 76 | Item | LSIDE.FN45 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 77 | Item | LSIDE.FN7 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 78 | Item | LSIDE.FN7 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 79 | Item | LSIDE.FN7 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 80 | Item | LSIDE.FN44 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 81 | Item | LSIDE.FN44 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 82 | Item | LSIDE.FN44 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 83 | Item | LSIDE.FN8 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 84 | Item | LSIDE.FN8 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 85 | Item | LSIDE.FN8 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 86 | Item | LSIDE.FN43 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 87 | Item | LSIDE.FN43 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 88 | Item | LSIDE.FN43 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 89 | Item | LSIDE.FN9 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 90 | Item | LSIDE.FN9 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 91 | Item | LSIDE.FN9 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 92 | Item | LSIDE.FN42 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 93 | Item | LSIDE.FN42 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 94 | Item | LSIDE.FN42 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 95 | Item | LSIDE.FN10 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 96 | Item | LSIDE.FN10 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 97 | Item | LSIDE.FN10 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 98 | Item | LSIDE.FN41 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 99 | Item | LSIDE.FN41 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 100 | Item | LSIDE.FN41 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 101 | Item | LSIDE.FN11 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 102 | Item | LSIDE.FN11 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 103 | Item | LSIDE.FN11 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 104 | Item | LSIDE.FN40 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 105 | Item | LSIDE.FN40 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 106 | Item | LSIDE.FN40 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 107 | Item | LSIDE.FN12 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 108 | Item | LSIDE.FN12 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 109 | Item | LSIDE.FN12 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 110 | Item | LSIDE.FN39 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 111 | Item | LSIDE.FN39 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 112 | Item | LSIDE.FN39 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 113 | Item | LSIDE.FN13 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 114 | Item | LSIDE.FN13 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 115 | Item | LSIDE.FN13 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 116 | Item | LSIDE.FN38 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 117 | Item | LSIDE.FN38 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 118 | Item | LSIDE.FN38 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 119 | Item | LSIDE.FN14 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 120 | Item | LSIDE.FN14 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 121 | Item | LSIDE.FN14 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 122 | Item | LSIDE.FN37 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 123 | Item | LSIDE.FN37 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 124 | Item | LSIDE.FN37 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 125 | Item | LSIDE.FN15 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 126 | Item | LSIDE.FN15 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 127 | Item | LSIDE.FN15 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 128 | Item | LSIDE.FN36 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 129 | Item | LSIDE.FN36 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 130 | Item | LSIDE.FN36 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 131 | Item | LSIDE.FN16 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 132 | Item | LSIDE.FN16 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 133 | Item | LSIDE.FN16 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 134 | Item | LSIDE.FN17 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 135 | Item | LSIDE.FN17 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 136 | Item | LSIDE.FN17 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 137 | Item | LSIDE.FN34 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 138 | Item | LSIDE.FN34 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 139 | Item | LSIDE.FN34 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 140 | Item | LSIDE.FN35 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 141 | Item | LSIDE.FN35 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 142 | Item | LSIDE.FN35 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 143 | Item | LSIDE.FN18 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 144 | Item | LSIDE.FN18 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 145 | Item | LSIDE.FN18 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 146 | Item | LSIDE.FN33 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 147 | Item | LSIDE.FN33 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 148 | Item | LSIDE.FN33 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 149 | Item | LSIDE.FN19 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 150 | Item | LSIDE.FN19 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 151 | Item | LSIDE.FN19 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 152 | Item | LSIDE.FN32 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 153 | Item | LSIDE.FN32 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 154 | Item | LSIDE.FN32 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 155 | Item | LSIDE.FN20 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 156 | Item | LSIDE.FN20 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 157 | Item | LSIDE.FN20 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 158 | Item | LSIDE.FN31 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 159 | Item | LSIDE.FN31 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 160 | Item | LSIDE.FN31 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 161 | Item | LSIDE.FN21 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 162 | Item | LSIDE.FN21 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 163 | Item | LSIDE.FN21 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 164 | Item | LSIDE.FN30 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 165 | Item | LSIDE.FN30 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 166 | Item | LSIDE.FN30 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 167 | Item | LSIDE.FN22 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 168 | Item | LSIDE.FN22 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 169 | Item | LSIDE.FN22 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 170 | Item | LSIDE.FN29 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 171 | Item | LSIDE.FN29 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 172 | Item | LSIDE.FN29 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 173 | Item | LSIDE.FN23 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 174 | Item | LSIDE.FN23 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 175 | Item | LSIDE.FN23 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 176 | Item | LSIDE.FN28 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 177 | Item | LSIDE.FN28 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 178 | Item | LSIDE.FN28 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 179 | Item | LSIDE.FN24 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 180 | Item | LSIDE.FN24 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 181 | Item | LSIDE.FN24 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 182 | Item | LSIDE.FN27 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 183 | Item | LSIDE.FN27 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 184 | Item | LSIDE.FN27 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 185 | Item | LSIDE.FN25 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 186 | Item | LSIDE.FN25 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 187 | Item | LSIDE.FN25 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 188 | Item | LSIDE.FN26 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 189 | Item | LSIDE.FN26 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 190 | Item | LSIDE.FN26 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 191 | Block | TOOLBAR | KEY-DOWN | 3 / 3 | default (Override) | XML | – |
| 192 | Block | TOOLBAR | KEY-UP | 3 / 3 | default (Override) | XML | – |
| 193 | Block | TOOLBAR | KEY-NEXT-ITEM | 10 / 10 | default (Override) | XML | EXECUTE_FUNCTION |
| 194 | Item | TOOLBAR.SAVE | WHEN-BUTTON-PRESSED | 15 / 12 | default (Override) | XML | – |
| 195 | Item | TOOLBAR.CLEAR_ALL | WHEN-BUTTON-PRESSED | 0 / 0 | default (Override) | OLB code (4 lines): `do_key('clear_BLOCK');` | – |
| 196 | Item | TOOLBAR.EXIT | WHEN-BUTTON-PRESSED | 19 / 15 | default (Override) | XML | – |
| 197 | Item | TOOLBAR.EXIT1 | WHEN-BUTTON-PRESSED | 42 / 38 | default (Override) | XML | – |
| 198 | Item | TOOLBAR.ENTER | WHEN-BUTTON-PRESSED | 0 / 0 | default (Override) | OLB code (26 lines): `SET_ITEM_PROPERTY('SAVE',VISIBLE,PROPERTY_FALSE);` | – |
| 199 | Item | TOOLBAR.EXECUTE | WHEN-BUTTON-PRESSED | 0 / 0 | default (Override) | OLB code (1 lines): `do_key('Execute_query');` | – |
| 200 | Item | TOOLBAR.REMOVE | WHEN-BUTTON-PRESSED | 0 / 0 | default (Override) | OLB code (1 lines): `do_key('Delete_record');` | – |
| 201 | Item | TOOLBAR.LIST_VALUE | WHEN-BUTTON-PRESSED | 0 / 0 | default (Override) | OLB code (1 lines): `do_key('LIST_VALUES');` | – |
| 202 | Item | TOOLBAR.HELP | WHEN-BUTTON-PRESSED | 0 / 0 | default (Override) | OLB code (10 lines): `DECLARE` | – |
| 203 | Item | TOOLBAR.LAST_REC | WHEN-BUTTON-PRESSED | 1 / 1 | default (Override) | XML | – |
| 204 | Item | TOOLBAR.RE_ENTER_QUERY | WHEN-BUTTON-PRESSED | 6 / 6 | default (Override) | XML | – |
| 205 | Item | TOOLBAR.FIRST_REC | WHEN-BUTTON-PRESSED | 0 / 0 | default (Override) | OLB code (1 lines): `do_key('Previous_Record');` | – |
| 206 | Item | TOOLBAR.PAGE_UP | WHEN-BUTTON-PRESSED | 0 / 0 | default (Override) | OLB code (1 lines): `do_key('Scroll_Up');` | – |
| 207 | Item | TOOLBAR.PAGE_DOWN | WHEN-BUTTON-PRESSED | 1 / 1 | default (Override) | XML | – |
| 208 | Item | TOOLBAR.FUN_BUT | WHEN-MOUSE-UP | 15 / 12 | default (Override) | XML | – |
| 209 | Item | TOOLBAR.FUN_BUT | WHEN-MOUSE-DOWN | 13 / 10 | default (Override) | XML | ADJ_FUNS |
| 210 | Block | VSSL_BL_ITEMS | ON-ERROR | 88 / 68 | default (Override) | XML | CGTE$CHECK_CONSTRAINT_VIO |
| 211 | Block | VSSL_BL_ITEMS | POST-QUERY | 113 / 108 | default (Override) | XML | CG$SPSS3120_GLOBALS, CGFK$QRY_VSSL_BL_ITEMS_VBI_PT_, CGFK$QRY_VSSL_BL_ITEMS_VBI_SGT, CGFK$QRY_VSSL_BL_ITEMS_VBI_VB_, CGFK$QRY_VSSL_BL_ITEMS_VBI_VC_ |
| 212 | Block | VSSL_BL_ITEMS | PRE-QUERY | 113 / 101 | default (Override) | XML | CG$SPSS3120_GLOBALS |
| 213 | Block | VSSL_BL_ITEMS | KEY-HELP | 130 / 128 | default (Override) | XML | – |
| 214 | Block | VSSL_BL_ITEMS | POST-RECORD | 5 / 3 | default (Override) | XML | – |
| 215 | Block | VSSL_BL_ITEMS | WHEN-CREATE-RECORD | 10 / 6 | default (Override) | XML | – |
| 216 | Block | VSSL_BL_ITEMS | WHEN-NEW-RECORD-INSTANCE | 51 / 40 | default (Override) | XML | DSP_QTYS |
| 217 | Item | VSSL_BL_ITEMS.L_VM_SHIP_CD | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 218 | Item | VSSL_BL_ITEMS.L_VB_BL_STG_CD | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 219 | Item | VSSL_BL_ITEMS.PORT_CD | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 220 | Item | VSSL_BL_ITEMS.PORT_CD | WHEN-VALIDATE-ITEM | 52 / 50 | default (Override) | XML | CGFK$CHK_VSSL_BL_ITEMS_VBI_VB_, CGFK$CHK_VSSL_BL_ITEMS_VBI_VC_ |
| 221 | Item | VSSL_BL_ITEMS.PORT_CD2 | WHEN-BUTTON-PRESSED | 6 / 4 | default (Override) | XML | – |
| 222 | Item | VSSL_BL_ITEMS.L_SDP_PORT_NAME | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 223 | Item | VSSL_BL_ITEMS.MFST_TYPE | WHEN-VALIDATE-ITEM | 52 / 50 | default (Override) | XML | CGFK$CHK_VSSL_BL_ITEMS_VBI_VB_, CGFK$CHK_VSSL_BL_ITEMS_VBI_VC_ |
| 224 | Item | VSSL_BL_ITEMS.MFST_NBR | KEY-LISTVAL | 56 / 49 | default (Override) | XML | CALL_MFSTS_LOV |
| 225 | Item | VSSL_BL_ITEMS.MFST_NBR | WHEN-VALIDATE-ITEM | 123 / 107 | default (Override) | XML | CALL_MFSTS_LOV, CGFK$CHK_VSSL_BL_ITEMS_VBI_VB_, CGFK$CHK_VSSL_BL_ITEMS_VBI_VC_ |
| 226 | Item | VSSL_BL_ITEMS.MF_LOV_BUT | WHEN-BUTTON-PRESSED | 8 / 5 | default (Override) | XML | – |
| 227 | Item | VSSL_BL_ITEMS.MFST_DT | WHEN-VALIDATE-ITEM | 14 / 12 | default (Override) | XML | – |
| 228 | Item | VSSL_BL_ITEMS.L_SHP_VSSL_ARBC_NAME | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 229 | Item | VSSL_BL_ITEMS.BL_SEQ | KEY-LISTVAL | 42 / 38 | default (Override) | XML | CALL_MFST_BLS_LOV |
| 230 | Item | VSSL_BL_ITEMS.BL_SEQ | WHEN-VALIDATE-ITEM | 77 / 43 | default (Override) | XML | CGFK$CHK_VSSL_BL_ITEMS_VBI_VB_, DISP_BL_DATA |
| 231 | Item | VSSL_BL_ITEMS.BL_LOV_BUT | WHEN-BUTTON-PRESSED | 8 / 5 | default (Override) | XML | – |
| 232 | Item | VSSL_BL_ITEMS.L_VB_BL_NBR | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 233 | Item | VSSL_BL_ITEMS.L_DCLTN_DCLTN_NBR | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 234 | Item | VSSL_BL_ITEMS.L_DCLTN_DCLTN_DT | WHEN-VALIDATE-ITEM | 14 / 12 | default (Override) | XML | – |
| 235 | Item | VSSL_BL_ITEMS.L_DCLTN_DCLTN_STA_CD | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 236 | Item | VSSL_BL_ITEMS.L_DCLTN_ST_DCLTN_STA_DESC | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 237 | Item | VSSL_BL_ITEMS.ITEM_SEQ | KEY-LISTVAL | 38 / 35 | default (Override) | XML | CALL_BL_ITEMS_LOV |
| 238 | Item | VSSL_BL_ITEMS.ITEM_SEQ | WHEN-VALIDATE-ITEM | 52 / 40 | default (Override) | XML | DISP_ITEM_DATA |
| 239 | Item | VSSL_BL_ITEMS.BLI_LOV_BUT | WHEN-BUTTON-PRESSED | 8 / 5 | default (Override) | XML | – |
| 240 | Item | VSSL_BL_ITEMS.ITEM_GDS_DESC | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 241 | Item | VSSL_BL_ITEMS.L_VB_STATS_DCLTN_ISN | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 242 | Item | VSSL_BL_ITEMS.L_VB_DCLTN_ISN | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 243 | Item | VSSL_BL_ITEMS.GDS_TYPE_CD | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 244 | Item | VSSL_BL_ITEMS.L_SGT_GDS_TYPE_DESC | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 245 | Item | VSSL_BL_ITEMS.ITEM_MARK | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 246 | Item | VSSL_BL_ITEMS.L_VC_CNTNR_MRK | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 247 | Item | VSSL_BL_ITEMS.L_CNTT_CNTNR_TYPE | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 248 | Item | VSSL_BL_ITEMS.L_VC_CNTNR_TYPE_CD | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 249 | Item | VSSL_BL_ITEMS.ACTL_QTY | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 250 | Item | VSSL_BL_ITEMS.L_PT_PKG_TYPE_DESC | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 251 | Item | VSSL_BL_ITEMS.ACTL_WGT | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 252 | Item | VSSL_BL_ITEMS.PKG_TYPE_CD | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 253 | Block | BL_ITEM_ENTRIES | ON-ERROR | 105 / 82 | default (Override) | XML | CGTE$CHECK_CONSTRAINT_VIO |
| 254 | Block | BL_ITEM_ENTRIES | KEY-HELP | 18 / 16 | default (Override) | XML | – |
| 255 | Block | BL_ITEM_ENTRIES | POST-DELETE | 3 / 3 | default (Override) | XML | DSP_QTYS |
| 256 | Block | BL_ITEM_ENTRIES | POST-INSERT | 37 / 32 | default (Override) | XML | DSP_QTYS, SADR_INI |
| 257 | Block | BL_ITEM_ENTRIES | POST-UPDATE | 3 / 3 | default (Override) | XML | DSP_QTYS |
| 258 | Block | BL_ITEM_ENTRIES | PRE-DELETE | 29 / 14 | default (Override) | XML | – |
| 259 | Block | BL_ITEM_ENTRIES | PRE-INSERT | 32 / 28 | default (Override) | XML | – |
| 260 | Block | BL_ITEM_ENTRIES | PRE-UPDATE | 29 / 14 | default (Override) | XML | – |
| 261 | Block | BL_ITEM_ENTRIES | WHEN-CREATE-RECORD | 21 / 16 | default (Override) | XML | – |
| 262 | Block | BL_ITEM_ENTRIES | WHEN-NEW-RECORD-INSTANCE | 58 / 49 | default (Override) | XML | TERMINATE_FUN |
| 263 | Block | BL_ITEM_ENTRIES | WHEN-VALIDATE-RECORD | 16 / 11 | default (Override) | XML | – |
| 264 | Item | BL_ITEM_ENTRIES.ENTRY_DT | WHEN-VALIDATE-ITEM | 14 / 12 | default (Override) | XML | – |
| 265 | Item | BL_ITEM_ENTRIES.ENTRY_TYPE_CD | WHEN-VALIDATE-ITEM | 14 / 12 | default (Override) | XML | – |
| 266 | Item | BL_ITEM_ENTRIES.ENTRY_SEQ | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 267 | Item | BL_ITEM_ENTRIES.ENTRD_QTY | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 268 | Item | BL_ITEM_ENTRIES.ENTRD_QTY | WHEN-NEW-ITEM-INSTANCE | 21 / 16 | default (Override) | XML | – |
| 269 | Item | BL_ITEM_ENTRIES.ENTRD_QTY | WHEN-VALIDATE-ITEM | 31 / 21 | default (Override) | XML | – |
| 270 | Item | BL_ITEM_ENTRIES.ENTRD_WT | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 271 | Item | BL_ITEM_ENTRIES.ENTRD_WT | WHEN-NEW-ITEM-INSTANCE | 3 / 3 | default (Override) | XML | – |
| 272 | Item | BL_ITEM_ENTRIES.ENTRD_WT | WHEN-VALIDATE-ITEM | 23 / 17 | default (Override) | XML | – |
| 273 | Item | BL_ITEM_ENTRIES.ENTRY_RMRKS | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 274 | Item | BL_ITEM_ENTRIES.BL_SEQ | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 275 | Item | BL_ITEM_ENTRIES.PORT_CD | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 276 | Item | BL_ITEM_ENTRIES.MFST_NBR | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 277 | Item | BL_ITEM_ENTRIES.MFST_TYPE | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 278 | Item | BL_ITEM_ENTRIES.MFST_TYPE2 | WHEN-BUTTON-PRESSED | 6 / 4 | default (Override) | XML | – |
| 279 | Item | BL_ITEM_ENTRIES.ITEM_SEQ | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |

### 6.1 Form-level triggers

#### FORM · KEY-EDIT

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override) · Subclassed from CIC_OLB.olb:KEY-EDIT
- Lines: 21 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: NIB.KEY_EDIT

```plsql
/* CGAP$TES_SEQUENCE_BEFORE */
/*IF (:SYSTEM.MODE = 'NORMAL' ) THEN
	do_key('clear_form');
	SET_FORM_PROPERTY(:SYSTEM.CURRENT_FORM , VALIDATION_UNIT , FORM_SCOPE);
	Clear_form(NO_VALIDATE);
	SET_FORM_PROPERTY(:SYSTEM.CURRENT_FORM , VALIDATION_UNIT , DEFAULT_SCOPE);
	Clear_form(NO_VALIDATE);
ELSE
	EXIT_FORM(NO_VALIDATE);
END IF;

begin
 	:title.user_name := :PARAMETER.P_USER_NAME;
	:title.SCREEN_NAME :=:PARAMETER.P_MODULE_NAME;
	:title.SYSTEM_DATE := HIJDATE.Cur_Hij_Date;
--	SELECT TO_CHAR(SYSDATE, 'HH24:MI:SS') INTO :TITLE.CLOCK FROM DUAL;

end;
*/

NIB.KEY_EDIT;
```

#### FORM · KEY-DUPREC

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override) · Subclassed from CIC_OLB.olb:KEY-DUPREC
- Lines: 10 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: NIB.KEY_DUPREC

```plsql
/* CGAP$TES_SEQUENCE_BEFORE */
/*do_key('Create_record');
begin
 	:title.user_name := :PARAMETER.P_USER_NAME;
	:title.SCREEN_NAME :=:PARAMETER.P_MODULE_NAME;
	:title.SYSTEM_DATE := HIJDATE.Cur_Hij_Date;
end;*/

NIB.KEY_DUPREC;
```

#### FORM · PRE-FORM

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override) · Subclassed from CIC_OLB.olb:PRE-FORM
- Lines: 36 total / 10 active (non-blank, non-comment)
- Built-ins: FORMS_DDL, SET_APPLICATION_PROPERTY
- Program units (form): –
- Library / DB package calls: CGHP$PRE_FORM, NIB.PRE_FORM

```plsql
/* CGAP$TES_SEQUENCE_BEFORE */
/*declare
	ix 							pls_integer ;

BEGIN
	:GLOBAL.current_ver := null ;
	ix := win_api_utility.get_active_window;
	win_api_session.change_mdi_icon(ix,'gamarek.ico',0);
  set_window_property('CGSO$WINDOW_1',TITLE,'');
  set_window_property(FORMS_MDI_WINDOW,TITLE,'                                                                   [ ] - بسم الله الرحمن الرحيم');


	:GLOBAL.EXIT := NULL;


	KEY_CONTROL.FOUND_KEY;
END;

	Win_API_Session.Timeout_Delete_Timer;
	*/

	NIB.PRE_FORM;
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

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override) · Subclassed from CIC_OLB.olb:WHEN-NEW-FORM-INSTANCE
- Lines: 222 total / 68 active (non-blank, non-comment)
- Built-ins: CREATE_GROUP_FROM_QUERY, DELETE_GROUP, FIND_GROUP, GET_ITEM_PROPERTY, ID_NULL, POPULATE_GROUP, POPULATE_LIST
- Program units (form): CG$WHEN_NEW_FORM_INSTANCE
- Library / DB package calls: CGBS2$.SET_COORD_STYLE, CGBS2$.SET_QRY_ON_ENTRY, CGTE$OTHER_EXCEPTIONS, HIJDATE.CUR_HIJ_DATE, INTRFACE.MAKE_FIELD_ENTRABLE, INTRFACE.POPULATE_LIST_WITH_QUERY, NIB.WHEN_NEW_FORM_INSTANCE

```plsql
/* CGAP$TES_SEQUENCE_BEFORE */
/*DECLARE
	cust_clk Timer;
  SYSTEM_DATE   VARCHAR2(20);
  SDATE1  DATE;
	V_FUN_ITEM_REC 	LIB_APX_USR.TMPLT.CUR_Fun_Items%ROWTYPE;
	x number := 0.0;
--	y number := 5.25;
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
		V_VAR_VALUE 				:= GNRL.GET_CUSTOMS_SETTING(:PARAMETER.P_CURR_PORT_CD,'EDI_MSG_TIMER',30);
		V_VAR_VALUE_RETURN 	:= GNRL.GET_CUSTOMS_SETTING(:PARAMETER.P_CURR_PORT_CD,'MSG_DISPLAY_PERIOD',30);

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


BEGIN
SYS.DBMS_APPLICATION_INFO.set_module (NVL(:PARAMETER.P_MODULE_NAME,'NEBRAS')||'  '||nvl(:GLOBAL.current_ver,' '), NULL);
EXCEPTION
		WHEN OTHERS THEN
		NULL;
END;
END;
--------------------------------------------------------------------
--------------------- MAIH 17-01-2016-------------------------------
-------------------------VERSIONING---------------------------------
--------------------------------------------------------------------
DECLARE
   v_obj_version   NUMBER;
   v_obj_status    NUMBER;
BEGIN
   SELECT obj_version, obj_status
     INTO v_obj_version, v_obj_status
     FROM sc_sys_obj_ver
    WHERE sysobj_id = :parameter.p_module_id
    AND PORT_CD = :PARAMETER.P_CURR_PORT_CD

   IF v_obj_version > nvl(:GLOBAL.current_ver,1)
   THEN
      IF v_obj_status IN (1, 2)
      THEN
         str.dispalert ('إصدار الشاشة الحالي ( '||nvl(:GLOBAL.current_ver,1) || ' ) قديم , من فضلك قم بالتحديث ', 'ERROR');

         IF v_obj_status = 1
         THEN
            EXIT_FORM ;
         END IF;
      END IF;
   END IF;
 EXCEPTION
 		WHEN OTHERS THEN
 				NULL;
 END;
 */

 NIB.WHEN_NEW_FORM_INSTANCE;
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
	--:global.current_ver := 4;
	:global.current_ver := 5;
	:global.current_DT := '16-11-2025' ;
	:global.current_version := '('||:global.current_ver||'-('||:global.current_DT||')' ;
END;

  DECLARE
  	temp NUMBER;  /* Return value of populate_group call */
  	rg_id RECORDGROUP;  /* Return value of populate_group call */
	BEGIN
  	rg_id := create_group_from_query('CGDV$DLRG',
    'SELECT RV_MEANING, RV_LOW_VALUE '||
    'FROM   CG_REF_CODES '||
    'WHERE  RV_DOMAIN = ''MFST_TYPES'' and RV_LOW_VALUE IN(''2'',''6'') '||
    'ORDER BY  2')
    ;

  temp := populate_group(rg_id);
  populate_list('VSSL_BL_ITEMS.MFST_TYPE', rg_id);
  delete_group(rg_id);

END;

BEGIN
:global.entry_dt := NULL;
:global.entry_seq := NULL;
:global.last_qty := 0;
:global.last_wt := 0;

:VSSL_BL_ITEMS.PORT_CD := :PARAMETER.P_CURR_PORT_CD;

  SELECT PORT_NAME INTO :L_SDP_PORT_NAME FROM SD_PORTS
  WHERE PORT_CD = :VSSL_BL_ITEMS.PORT_CD;


-- :VSSL_BL_ITEMS.MFST_TYPE := 2;
--GO_ITEM('VSSL_BL_ITEMS.MFST_NBR');

INTRFACE.MAKE_FIELD_ENTRABLE('VSSL_BL_ITEMS.PORT_CD',FALSE);
END;
----------------------------------------------------------------------------
DECLARE
 	rg_name CONSTANT VARCHAR2(30) :=get_item_property('BL_ITEM_ENTRIES.ENTRY_LOC_CD',item_name);
	rg_id RECORDGROUP;
BEGIN

	rg_id :=FIND_GROUP(rg_name);

 	IF NOT Id_Null(rg_id)
 	THEN
 	delete_group(rg_id);
 	END IF;

	IF :PARAMETER.P_CLASS_CD = 19 	-- CUSTOMS SECURITY SECTION
	THEN
	INTRFACE.populate_list_with_query('BL_ITEM_ENTRIES.ENTRY_LOC_CD',
			'select RV_MEANING,to_char(RV_LOW_VALUE)
			 FROM CG_REF_CODES
			 WHERE RV_DOMAIN= ''BL_ITEM_ENTRY_LOC''
			 and RV_LOW_VALUE IN(''1'')');
	INTRFACE.MAKE_FIELD_ENTRABLE('BL_ITEM_ENTRIES.ENTRY_LOC_CD',FALSE);
	:BL_ITEM_ENTRIES.ENTRY_DT := HIJDATE.Cur_Hij_Date;

	ELSIF :PARAMETER.P_CLASS_CD = 22 	-- EXPORT SECTION
	THEN
	INTRFACE.populate_list_with_query('BL_ITEM_ENTRIES.ENTRY_LOC_CD',
			'select RV_MEANING,to_char(RV_LOW_VALUE)
			 FROM CG_REF_CODES
			 WHERE RV_DOMAIN= ''BL_ITEM_ENTRY_LOC''
			 and RV_LOW_VALUE IN(''2'',''3'')');

	:BL_ITEM_ENTRIES.ENTRY_LOC_CD := 3;
	END IF;


END;
```

#### FORM · WHEN-WINDOW-ACTIVATED

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override) · Subclassed from CIC_OLB.olb:WHEN-WINDOW-ACTIVATED
- Lines: 29 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: NIB.WHEN_WINDOW_ACTIVATED

```plsql
/* CGAP$TES_SEQUENCE_BEFORE */
/*declare
		x number := 0.0;
		--y number := 5.25;
		y number := 5.17;
begin
	SET_WINDOW_PROPERTY('CGSO$WINDOW_1',WINDOW_STATE,MAXIMIZE);

 	:title.user_name 		:= :PARAMETER.P_USER_NAME;
	:title.SCREEN_NAME 	:= :PARAMETER.P_MODULE_NAME;
	:title.SYSTEM_DATE 	:= HIJDATE.Cur_Hij_Date;
	begin
  	if nvl(:global.current_ver,0)  = 0 then
	  	:global.current_ver := 1;
	  end if;

    :title.VERSION 	    := :global.current_ver ;
	exception
			when others then
						null;
	end ;

	SET_VIEW_PROPERTY('TOOLBAR', visible, property_true);
	SET_VIEW_PROPERTY('TOOLBAR', display_position, x,y);
	SET_VIEW_PROPERTY ('TITLE', visible, property_true);
	TMPLT.ENB_DIS_FUN_BUT;

end;*/
NIB.WHEN_WINDOW_ACTIVATED;
```

#### FORM · KEY-ENTQRY

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override) · Subclassed from CIC_OLB.olb:KEY-ENTQRY
- Lines: 53 total / 8 active (non-blank, non-comment)
- Built-ins: GET_BLOCK_PROPERTY
- Program units (form): –
- Library / DB package calls: CGBS$.DO_KEYQRY, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE, NIB.KEY_ENTQRY

```plsql
/* CGAP$TES_SEQUENCE_BEFORE */
/*DECLARE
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

*/

NIB.KEY_ENTQRY;
/* CGBS$KEY_ENTQRY_FRM */
/* Check if query is allowed to avoid unnecessary coordination */
BEGIN
  IF (get_block_property( :SYSTEM.TRIGGER_BLOCK, QUERY_ALLOWED) = 'FALSE') THEN
    Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(37, 'Query not allowed in this block'), 'E', 'OFG', 37);
    Des$Form_errors.RAISE_FAILURE;
  END IF;
  CGBS$.DO_KEYQRY( :SYSTEM.TRIGGER_BLOCK, 'ENTER_QUERY', :SYSTEM.MODE);
END;
```

#### FORM · ON-ERROR

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override) · Subclassed from CIC_OLB.olb:ON-ERROR
- Lines: 39 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: NIB.ON_ERROR

```plsql
/* CGAP$TES_SEQUENCE_BEFORE */
 /*DECLARE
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
 */

 NIB.ON_ERROR;
```

#### FORM · ON-MESSAGE

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override) · Subclassed from CIC_OLB.olb:ON-MESSAGE
- Lines: 34 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: NIB.ON_MESSAGE

```plsql
/* CGAP$TES_SEQUENCE_BEFORE */
 /*DECLARE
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
*/
NIB.ON_MESSAGE;
```

#### FORM · KEY-CLRBLK

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override) · Subclassed from CIC_OLB.olb:KEY-CLRBLK
- Lines: 28 total / 10 active (non-blank, non-comment)
- Built-ins: CLEAR_BLOCK, RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: CGBS2$.DO_COMMIT_DIALOGUE, CGBS2$.IS_COMMIT_NEEDED, CGBS2$.IS_RECORD_DIRTY, NIB.KEY_CLRBLK

```plsql
/* CGAP$TES_SEQUENCE_BEFORE */
/*DECLARE
	PROP VARCHAR2(10);
	RET NUMBER;
BEGIN

PROP := GET_ITEM_PROPERTY('SAVE',VISIBLE);
IF PROP = 'FALSE' THEN
     ENTER_QUERY (NO_VALIDATE);
    ELSE
     CLEAR_BLOCK(NO_VALIDATE);

END IF;

END;*/

NIB.KEY_CLRBLK;
/* CGBS$KEY_CLRBLK_FRM */
/* Perform checks prior to clearing block */
BEGIN
  IF ( CGBS2$.IS_RECORD_DIRTY(:SYSTEM.TRIGGER_BLOCK) ) THEN
    RAISE FORM_TRIGGER_FAILURE;
  END IF;
  IF (:SYSTEM.BLOCK_STATUS = 'CHANGED' OR CGBS2$.IS_COMMIT_NEEDED( :SYSTEM.TRIGGER_BLOCK ) ) THEN
    CGBS2$.DO_COMMIT_DIALOGUE;
  END IF;
  clear_block( NO_VALIDATE );
END;
```

#### FORM · KEY-DELREC

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override) · Subclassed from CIC_OLB.olb:KEY-DELREC
- Lines: 25 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: NIB.KEY_DELREC

```plsql
/* CGAP$TES_SEQUENCE_BEFORE */
/*DECLARE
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

end;*/

NIB.KEY_DELREC;
```

#### FORM · KEY-F5

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override) · Subclassed from CIC_OLB.olb:KEY-F5
- Lines: 22 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: NIB.KEY_F5

```plsql
/* CGAP$TES_SEQUENCE_BEFORE */
/*DECLARE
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
end;*/
NIB.KEY_F5;
```

#### FORM · KEY-NXTREC

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override) · Subclassed from CIC_OLB.olb:KEY-NXTREC
- Lines: 15 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: NIB.KEY_NXTREC

```plsql
/* CGAP$TES_SEQUENCE_BEFORE */
/*DECLARE

	PROP VARCHAR2(10);
BEGIN
  PROP := GET_ITEM_PROPERTY('SAVE',VISIBLE);
    IF PROP = 'TRUE' THEN
         NULL;
    ELSE
         last_record;
    END IF;
end;
*/

NIB.KEY_NXTREC;
```

#### FORM · KEY-PRVREC

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override) · Subclassed from CIC_OLB.olb:KEY-PRVREC
- Lines: 13 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: NIB.KEY_PRVREC

```plsql
/* CGAP$TES_SEQUENCE_BEFORE */
/*DECLARE

	PROP VARCHAR2(10);
BEGIN
  PROP := GET_ITEM_PROPERTY('SAVE',VISIBLE);
    IF PROP = 'TRUE' THEN
         NULL;
           ELSE
            first_record;
    END IF;
end;*/
NIB.KEY_PRVREC;
```

#### FORM · KEY-DOWN

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override) · Subclassed from CIC_OLB.olb:KEY-DOWN
- Lines: 17 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: NIB.KEY_DOWN

```plsql
/* CGAP$TES_SEQUENCE_BEFORE */
/*DECLARE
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
 END;*/
 NIB.KEY_DOWN;
```

#### FORM · KEY-UP

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override) · Subclassed from CIC_OLB.olb:KEY-UP
- Lines: 3 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: NIB.KEY_UP

```plsql
/* CGAP$TES_SEQUENCE_BEFORE */
--Up;
NIB.KEY_UP;
```

#### FORM · KEY-SCRUP

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override) · Subclassed from CIC_OLB.olb:KEY-SCRUP
- Lines: 3 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: NIB.KEY_SCRUP

```plsql
/* CGAP$TES_SEQUENCE_BEFORE */
--Scroll_up;
NIB.KEY_SCRUP;
```

#### FORM · KEY-SCRDOWN

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override) · Subclassed from CIC_OLB.olb:KEY-SCRDOWN
- Lines: 3 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: NIB.KEY_SCRDOWN

```plsql
/* CGAP$TES_SEQUENCE_BEFORE */
-- Scroll_Down;
NIB.KEY_SCRDOWN;
```

#### FORM · KEY-PRINT

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override) · Subclassed from CIC_OLB.olb:KEY-PRINT
- Lines: 13 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: NIB.KEY_PRINT

```plsql
/* CGAP$TES_SEQUENCE_BEFORE */
/*DECLARE
	PROP VARCHAR2(10);
BEGIN
	  PROP := GET_ITEM_PROPERTY('SAVE',VISIBLE);
	    IF PROP = 'TRUE' THEN
  	      PRINT;
	      ELSE
	    	  NULL;
	    END IF;
	  END;
*/
NIB.KEY_PRINT;
```

#### FORM · KEY-EXIT

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override) · Subclassed from CIC_OLB.olb:KEY-EXIT
- Lines: 50 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: NIB.KEY_EXIT

```plsql
/* CGAP$TES_SEQUENCE_BEFORE */
/*DECLARE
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
*/
NIB.KEY_EXIT;
```

#### FORM · WHEN-MOUSE-DOWN

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override) · Subclassed from CIC_OLB.olb:WHEN-MOUSE-DOWN
- Lines: 3 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: NIB.WHEN_MOUSE_DOWN

```plsql
/* CGAP$TES_SEQUENCE_BEFORE */
--TMPLT.MOUSE_DOWN;
NIB.WHEN_MOUSE_DOWN;
```

#### FORM · KEY-EXEQRY

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override) · Subclassed from CIC_OLB.olb:KEY-EXEQRY
- Lines: 21 total / 8 active (non-blank, non-comment)
- Built-ins: GET_BLOCK_PROPERTY
- Program units (form): –
- Library / DB package calls: CGBS$.DO_KEYQRY, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE, NIB.KEY_EXEQRY

```plsql
/* CGAP$TES_SEQUENCE_BEFORE */
/*DECLARE
	PROP VARCHAR2(10);
BEGIN

	PROP := GET_ITEM_PROPERTY('SAVE',VISIBLE);
	IF PROP = 'FALSE' THEN
  	EXECUTE_QUERY(NO_VALIDATE);
	END IF;
END;
*/
NIB.KEY_EXEQRY;
/* CGBS$KEY_EXEQRY_FRM */
/* Check if query is allowed to avoid unnecessary coordination */
BEGIN
  IF (get_block_property( :SYSTEM.TRIGGER_BLOCK, QUERY_ALLOWED) = 'FALSE') THEN
    Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(37, 'Query not allowed in this block'), 'E', 'OFG', 37);
    Des$Form_errors.RAISE_FAILURE;
  END IF;
  CGBS$.DO_KEYQRY( :SYSTEM.TRIGGER_BLOCK, 'EXECUTE_QUERY', :SYSTEM.MODE);
END;
```

#### FORM · KEY-F9

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override) · Subclassed from CIC_OLB.olb:KEY-F9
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

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override) · Subclassed from CIC_OLB.olb:WHEN-TIMER-EXPIRED
- Lines: 48 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: NIB.WHEN_TIMER_EXPIRED

```plsql
/* CGAP$TES_SEQUENCE_BEFORE */
/*DECLARE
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
END;*/
NIB.WHEN_TIMER_EXPIRED;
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

Triggers of this level without code in the XML (1):

| Block | Trigger | Count | Source status | Owners |
|---|---|---|---|---|
| FORM | KEY-F4 | 1 | OLB code (26 lines): `IF :SYSTEM.MODE <> 'ENTER-QUERY' THEN` | FORM |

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

- Level: Block · Owner: `TOOLBAR` · Execution hierarchy: default (Override)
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

#### VSSL_BL_ITEMS · ON-ERROR

- Level: Block · Owner: `VSSL_BL_ITEMS` · Execution hierarchy: default (Override)
- Lines: 88 total / 68 active (non-blank, non-comment)
- Built-ins: DBMS_ERROR_CODE, DBMS_ERROR_TEXT, ERROR_CODE, ERROR_TEXT, ERROR_TYPE
- Program units (form): CGTE$CHECK_CONSTRAINT_VIO
- Library / DB package calls: CGTE$POP_ERROR_STACK, CGTE$STRIP_CONSTRAINT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE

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
        IF (constraint_name = 'VBI_VC_FK') THEN
          Des$Form_errors.PUSH('لا يوجد حاوية بهذا المسلسل', 'E', 'OFG', 0);
        ELSIF (constraint_name = 'VBI_VB_FK') THEN
          Des$Form_errors.PUSH('لا يوجد بوليصة بهذا الرقم', 'E', 'OFG', 0);
        ELSIF (constraint_name = 'VBI_SGT_FK') THEN
          Des$Form_errors.PUSH('لا يوجد نوع بضاعة بهذا الرمز', 'E', 'OFG', 0);
        ELSIF (constraint_name = 'VBI_PT_FK') THEN
          Des$Form_errors.PUSH('لا يوجد وحدة تعبئة بهذا الرمز', 'E', 'OFG', 0);
        ELSE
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

#### VSSL_BL_ITEMS · POST-QUERY

- Level: Block · Owner: `VSSL_BL_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 113 total / 108 active (non-blank, non-comment)
- Built-ins: NAME_IN, SET_BLOCK_PROPERTY, SET_RECORD_PROPERTY
- Program units (form): CG$SPSS3120_GLOBALS, CGFK$QRY_VSSL_BL_ITEMS_VBI_PT_, CGFK$QRY_VSSL_BL_ITEMS_VBI_SGT, CGFK$QRY_VSSL_BL_ITEMS_VBI_VB_, CGFK$QRY_VSSL_BL_ITEMS_VBI_VC_
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, CG_REF_CODES.RV_DOMAIN, CG_REF_CODES.RV_LOW_VALUE, DCLTN_STATUS.DCLTN_STA_CD, DCLTN_STATUS.DCLTN_TYPE_CD, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE

```plsql
BEGIN
IF :VSSL_BL_ITEMS.L_VB_DCLTN_ISN  IS NOT NULL THEN
SELECT dcltn_nbr,dcltn_dt,DECLARATIONS.DCLTN_STA_CD,DCLTN_STA_DESC,PRINT_CNT,EDI_STA_CD
INTO :L_DCLTN_DCLTN_NBR,:L_DCLTN_DCLTN_DT,:L_DCLTN_DCLTN_STA_CD,:L_DCLTN_ST_DCLTN_STA_DESC,:PRINT_CNT,:L_DCLTN_EDI_STA_CD
FROM DECLARATIONS,DCLTN_STATUS
WHERE DCLTN_STATUS.DCLTN_STA_CD (+) = DECLARATIONS.DCLTN_STA_CD
AND   DCLTN_STATUS.DCLTN_TYPE_CD (+) = DECLARATIONS.DCLTN_TYPE_CD
AND   DECLARATIONS.port_cd = :VSSL_BL_ITEMS.PORT_CD
AND   DECLARATIONS.dcltn_isn = :VSSL_BL_ITEMS.L_VB_DCLTN_ISN;
END IF;
IF :VSSL_BL_ITEMS.L_VB_STATS_DCLTN_ISN IS NOT NULL THEN
SELECT stats_nbr,stats_dt,stats_dcltns.STATS_STATUS,RV_MEANING,PRNT_CNT,EDI_STA_CD
INTO :L_DCLTN_DCLTN_NBR,:L_DCLTN_DCLTN_DT,:L_DCLTN_DCLTN_STA_CD,:L_DCLTN_ST_DCLTN_STA_DESC,:PRINT_CNT,:L_DCLTN_EDI_STA_CD
FROM stats_dcltns,CG_REF_CODES
WHERE CG_REF_CODES.RV_LOW_VALUE (+) = TO_CHAR(stats_dcltns.STATS_STATUS)
AND   CG_REF_CODES.RV_DOMAIN (+) = 'STATS_STATUS'
AND   stats_dcltns.port_cd = :VSSL_BL_ITEMS.PORT_CD
AND   stats_dcltns.STATS_isn = :VSSL_BL_ITEMS.L_VB_STATS_DCLTN_ISN ;
END IF;
END;
/* CGFK$QRY_LOOKUP_DATA */
/* Query lookup data for the foreign key(s) */
BEGIN
  IF (    name_in('VSSL_BL_ITEMS.PORT_CD') IS NOT NULL
      OR name_in('VSSL_BL_ITEMS.MFST_TYPE') IS NOT NULL
      OR name_in('VSSL_BL_ITEMS.MFST_NBR') IS NOT NULL
      OR name_in('VSSL_BL_ITEMS.MFST_DT') IS NOT NULL
      OR name_in('VSSL_BL_ITEMS.CNTNR_SEQ') IS NOT NULL) THEN
    BEGIN
      CGFK$QRY_VSSL_BL_ITEMS_VBI_VC_(
        :VSSL_BL_ITEMS.L_CNTT_CNTNR_TYPE     /* MOD: Value in Item :VSSL_BL_ITEMS.L_CNTT_CNTNR_TYPE.                                                                                                                                          */
       ,:VSSL_BL_ITEMS.L_VC_CNTNR_TYPE_CD    /* MOD: Value in Item :VSSL_BL_ITEMS.L_VC_CNTNR_TYPE_CD.                                                                                                                                         */
       ,:VSSL_BL_ITEMS.L_VC_CNTNR_MRK        /* MOD: Value in Item :VSSL_BL_ITEMS.L_VC_CNTNR_MRK.                                                                                                                                             */
       ,:VSSL_BL_ITEMS.CNTNR_SEQ             /* IN : Value in Item :VSSL_BL_ITEMS.CNTNR_SEQ.                                                                                                                                                  */
       ,:VSSL_BL_ITEMS.MFST_DT               /* IN : Value in Item :VSSL_BL_ITEMS.MFST_DT.                                                                                                                                                    */
       ,:VSSL_BL_ITEMS.MFST_TYPE             /* IN : Value in Item :VSSL_BL_ITEMS.MFST_TYPE.                                                                                                                                                  */
       ,:VSSL_BL_ITEMS.MFST_NBR              /* IN : Value in Item :VSSL_BL_ITEMS.MFST_NBR.                                                                                                                                                   */
       ,:VSSL_BL_ITEMS.PORT_CD           );  /* IN : Value in Item :VSSL_BL_ITEMS.PORT_CD.                                                                                                                                                    */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('لا يوجد حاوية بهذا المسلسل', 'E', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
    SET_RECORD_PROPERTY(:SYSTEM.TRIGGER_RECORD, 'VSSL_BL_ITEMS', STATUS ,                 QUERY_STATUS);
  END IF;
  IF (    name_in('VSSL_BL_ITEMS.PORT_CD') IS NOT NULL
      OR name_in('VSSL_BL_ITEMS.MFST_TYPE') IS NOT NULL
      OR name_in('VSSL_BL_ITEMS.MFST_NBR') IS NOT NULL
      OR name_in('VSSL_BL_ITEMS.MFST_DT') IS NOT NULL
      OR name_in('VSSL_BL_ITEMS.BL_SEQ') IS NOT NULL) THEN
    BEGIN
      CGFK$QRY_VSSL_BL_ITEMS_VBI_VB_(
        :VSSL_BL_ITEMS.L_SHP_VSSL_ARBC_NAME    /* MOD: Value in Item :VSSL_BL_ITEMS.L_SHP_VSSL_ARBC_NAME.                                                                                                                                     */
       ,:VSSL_BL_ITEMS.L_SDP_PORT_NAME         /* MOD: Value in Item :VSSL_BL_ITEMS.L_SDP_PORT_NAME.                                                                                                                                          */
       ,:VSSL_BL_ITEMS.L_VM_SHIP_CD            /* MOD: Value in Item :VSSL_BL_ITEMS.L_VM_SHIP_CD.                                                                                                                                             */
       ,:VSSL_BL_ITEMS.L_VB_DCLTN_ISN          /* MOD: Value in Item :VSSL_BL_ITEMS.L_VB_DCLTN_ISN.                                                                                                                                           */
       ,:VSSL_BL_ITEMS.L_VB_STATS_DCLTN_ISN    /* MOD: Value in Item :VSSL_BL_ITEMS.L_VB_STATS_DCLTN_ISN.                                                                                                                                     */
       ,:VSSL_BL_ITEMS.L_VB_BL_NBR             /* MOD: Value in Item :VSSL_BL_ITEMS.L_VB_BL_NBR.                                                                                                                                              */
       ,:VSSL_BL_ITEMS.L_VB_BL_STG_CD          /* MOD: Value in Item :VSSL_BL_ITEMS.L_VB_BL_STG_CD.                                                                                                                                           */
       ,:VSSL_BL_ITEMS.PORT_CD                 /* IN : Value in Item :VSSL_BL_ITEMS.PORT_CD.                                                                                                                                                  */
       ,:VSSL_BL_ITEMS.BL_SEQ                  /* IN : Value in Item :VSSL_BL_ITEMS.BL_SEQ.                                                                                                                                                   */
       ,:VSSL_BL_ITEMS.MFST_DT                 /* IN : Value in Item :VSSL_BL_ITEMS.MFST_DT.                                                                                                                                                  */
       ,:VSSL_BL_ITEMS.MFST_NBR                /* IN : Value in Item :VSSL_BL_ITEMS.MFST_NBR.                                                                                                                                                 */
       ,:VSSL_BL_ITEMS.MFST_TYPE           );  /* IN : Value in Item :VSSL_BL_ITEMS.MFST_TYPE.                                                                                                                                                */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('لا يوجد بوليصة بهذا الرقم', 'E', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
    SET_RECORD_PROPERTY(:SYSTEM.TRIGGER_RECORD, 'VSSL_BL_ITEMS', STATUS ,                 QUERY_STATUS);
  ELSE
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(78, '<p1> must be entered', 'رمـــز الجمــــــرك,نــوع المانفيست,رقـــم المانفيسـت,مسلسـل بوليصــة' ), 'E', 'OFG', 78);
      Des$Form_errors.RAISE_FAILURE;
  END IF;
  IF (name_in('VSSL_BL_ITEMS.GDS_TYPE_CD') IS NOT NULL) THEN
    BEGIN
      CGFK$QRY_VSSL_BL_ITEMS_VBI_SGT(
        :VSSL_BL_ITEMS.L_SGT_GDS_TYPE_DESC    /* MOD: Value in Item :VSSL_BL_ITEMS.L_SGT_GDS_TYPE_DESC.                                                                                                                                       */
       ,:VSSL_BL_ITEMS.L_SGT_MARK_REQ         /* MOD: Value in Item :VSSL_BL_ITEMS.L_SGT_MARK_REQ.                                                                                                                                            */
       ,:VSSL_BL_ITEMS.GDS_TYPE_CD        );  /* IN : Value in Item :VSSL_BL_ITEMS.GDS_TYPE_CD.                                                                                                                                               */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('لا يوجد نوع بضاعة بهذا الرمز', 'E', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
    SET_RECORD_PROPERTY(:SYSTEM.TRIGGER_RECORD, 'VSSL_BL_ITEMS', STATUS ,                 QUERY_STATUS);
  END IF;
  IF (name_in('VSSL_BL_ITEMS.PKG_TYPE_CD') IS NOT NULL) THEN
    BEGIN
      CGFK$QRY_VSSL_BL_ITEMS_VBI_PT_(
        :VSSL_BL_ITEMS.L_PT_PKG_TYPE_DESC    /* MOD: Value in Item :VSSL_BL_ITEMS.L_PT_PKG_TYPE_DESC.                                                                                                                                         */
       ,:VSSL_BL_ITEMS.PKG_TYPE_CD       );  /* IN : Value in Item :VSSL_BL_ITEMS.PKG_TYPE_CD.                                                                                                                                                */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('لا يوجد وحدة تعبئة بهذا الرمز', 'E', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
    SET_RECORD_PROPERTY(:SYSTEM.TRIGGER_RECORD, 'VSSL_BL_ITEMS', STATUS ,                 QUERY_STATUS);
  END IF;
END;

/* CGFK$RESET_BLOCK_WHERE_CLAUSE */
/* Resets block where clause */
BEGIN
  IF (CG$SPSS3120_GLOBALS.VSSL_BL_ITEMS_WHERE <> 'first_time') THEN
    set_block_property('VSSL_BL_ITEMS', DEFAULT_WHERE, CG$SPSS3120_GLOBALS.VSSL_BL_ITEMS_WHERE);
    CG$SPSS3120_GLOBALS.VSSL_BL_ITEMS_WHERE := 'first_time';
  END IF;
END;
```

#### VSSL_BL_ITEMS · PRE-QUERY

- Level: Block · Owner: `VSSL_BL_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 113 total / 101 active (non-blank, non-comment)
- Built-ins: FIND_BLOCK, GET_BLOCK_PROPERTY, NAME_IN, SET_BLOCK_PROPERTY
- Program units (form): CG$SPSS3120_GLOBALS
- Library / DB package calls: CG$SPSS3120_GLOBALS.VSSL_BL_ITEMS_WHERE, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE

```plsql
/* CGFK$DEFAULT_WHERE */
/* Add restrictive query on FK items if value(s) entered in non-table items    */
/* and/or if there are items which may contain nulls as valid values.  Code to */
/* restrict the query is added to the default where clause of the block.       */
BEGIN
  DECLARE
    block_id   Block := find_block('VSSL_BL_ITEMS');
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
    IF ( CG$SPSS3120_GLOBALS.VSSL_BL_ITEMS_WHERE = 'first_time') THEN
      CG$SPSS3120_GLOBALS.VSSL_BL_ITEMS_WHERE := get_block_property(block_id, DEFAULT_WHERE);
    END IF;
    def_where := CG$SPSS3120_GLOBALS.VSSL_BL_ITEMS_WHERE;

    sub_where := NULL;
    r_string := NAME_IN('VSSL_BL_ITEMS.L_VC_CNTNR_MRK');
    IF (r_string IS NOT NULL) THEN
      BEGIN
        IF substr(r_string, 1,1) IN ('<','>','=') THEN
          sub_where := add_and( sub_where ) || '(CNTNR_MRK '|| r_string || ')';
        ELSIF substr(r_string, 1,1) ='#' THEN
          sub_where := add_and( sub_where ) || '(CNTNR_MRK '|| substr(r_string,2) || ')';
        ELSIF instr(r_string, '%') <> 0 THEN
          sub_where := add_and( sub_where ) || '(CNTNR_MRK LIKE '''|| replace(r_string,'''','''''') || ''')';
        ELSE
          sub_where := add_and( sub_where ) || '(CNTNR_MRK ='''|| replace(r_string,'''','''''') || ''')';
        END IF;
      END;
    END IF;
    IF (sub_where IS NOT NULL) THEN
      def_where := add_and( def_where ) || '((PORT_CD, MFST_NBR, MFST_TYPE, MFST_DT, nvl(to_char(CNTNR_SEQ), ''CG$NULL'')) IN '||'(SELECT PORT_CD, MFST_NBR, MFST_TYPE, MFST_DT, nvl(to_char(CNTNR_SEQ), ''CG$NULL'') '||'FROM VSSL_CNTNRS
          WHERE '|| sub_where || '))';
    END IF;

    sub_where := NULL;
    r_string := NAME_IN('VSSL_BL_ITEMS.L_VB_BL_NBR');
    IF (r_string IS NOT NULL) THEN
      BEGIN
        IF substr(r_string, 1,1) IN ('<','>','=') THEN
          sub_where := add_and( sub_where ) || '(BL_NBR '|| r_string || ')';
        ELSIF substr(r_string, 1,1) ='#' THEN
          sub_where := add_and( sub_where ) || '(BL_NBR '|| substr(r_string,2) || ')';
        ELSIF instr(r_string, '%') <> 0 THEN
          sub_where := add_and( sub_where ) || '(BL_NBR LIKE '''|| replace(r_string,'''','''''') || ''')';
        ELSE
          sub_where := add_and( sub_where ) || '(BL_NBR ='''|| replace(r_string,'''','''''') || ''')';
        END IF;
      END;
    END IF;
    IF (sub_where IS NOT NULL) THEN
      def_where := add_and( def_where ) || '((MFST_TYPE, MFST_NBR, MFST_DT, BL_SEQ, PORT_CD) IN '||'(SELECT MFST_TYPE, MFST_NBR, MFST_DT, BL_SEQ, PORT_CD '||'FROM VSSL_BLS WHERE '|| sub_where || '))';
    END IF;

    sub_where := NULL;
    r_string := NAME_IN('VSSL_BL_ITEMS.L_SGT_GDS_TYPE_DESC');
    IF (r_string IS NOT NULL) THEN
      BEGIN
        IF substr(r_string, 1,1) IN ('<','>','=') THEN
          sub_where := add_and( sub_where ) || '(GDS_TYPE_DESC '|| r_string || ')';
        ELSIF substr(r_string, 1,1) ='#' THEN
          sub_where := add_and( sub_where ) || '(GDS_TYPE_DESC '|| substr(r_string,2) || ')';
        ELSIF instr(r_string, '%') <> 0 THEN
          sub_where := add_and( sub_where ) || '(GDS_TYPE_DESC LIKE '''|| replace(r_string,'''','''''') || ''')';
        ELSE
          sub_where := add_and( sub_where ) || '(GDS_TYPE_DESC ='''|| replace(r_string,'''','''''') || ''')';
        END IF;
      END;
    END IF;
    IF (sub_where IS NOT NULL) THEN
      def_where := add_and( def_where ) || '((GDS_TYPE_CD) IN '||'(SELECT GDS_TYPE_CD '||'FROM SEA_GOODS_TYPES WHERE '|| sub_where || '))';
    END IF;

    sub_where := NULL;
    r_string := NAME_IN('VSSL_BL_ITEMS.L_PT_PKG_TYPE_DESC');
    IF (r_string IS NOT NULL) THEN
      BEGIN
        IF substr(r_string, 1,1) IN ('<','>','=') THEN
          sub_where := add_and( sub_where ) || '(PKG_TYPE_DESC '|| r_string || ')';
        ELSIF substr(r_string, 1,1) ='#' THEN
          sub_where := add_and( sub_where ) || '(PKG_TYPE_DESC '|| substr(r_string,2) || ')';
        ELSIF instr(r_string, '%') <> 0 THEN
          sub_where := add_and( sub_where ) || '(PKG_TYPE_DESC LIKE '''|| replace(r_string,'''','''''') || ''')';
        ELSE
          sub_where := add_and( sub_where ) || '(PKG_TYPE_DESC ='''|| replace(r_string,'''','''''') || ''')';
        END IF;
      END;
    END IF;
    IF (sub_where IS NOT NULL) THEN
      def_where := add_and( def_where ) || '((PKG_TYPE_CD) IN '||'(SELECT PKG_TYPE_CD '||'FROM PKG_TYPES WHERE '|| sub_where || '))';
    END IF;

    set_block_property(block_id, DEFAULT_WHERE, def_where);

  EXCEPTION
    WHEN VALUE_ERROR THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(33, 'Query criteria too complex - simplify and re-query'), 'E', 'OFG', 33);
      Des$Form_errors.RAISE_FAILURE;
  END;
END;
```

#### VSSL_BL_ITEMS · KEY-HELP

- Level: Block · Owner: `VSSL_BL_ITEMS` · Execution hierarchy: default (Override) · Fire in query: true
- Lines: 130 total / 128 active (non-blank, non-comment)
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

#### VSSL_BL_ITEMS · POST-RECORD

- Level: Block · Owner: `VSSL_BL_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 5 total / 3 active (non-blank, non-comment)
- Built-ins: SET_RECORD_PROPERTY
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN

SET_RECORD_PROPERTY(:SYSTEM.TRIGGER_RECORD, 'VSSL_BL_ITEMS', STATUS ,QUERY_STATUS);

END;
```

#### VSSL_BL_ITEMS · WHEN-CREATE-RECORD

- Level: Block · Owner: `VSSL_BL_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 10 total / 6 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: INTRFACE.MAKE_FIELD_ENTRABLE

```plsql
BEGIN

:VSSL_BL_ITEMS.PORT_CD := :PARAMETER.P_CURR_PORT_CD;

  SELECT PORT_NAME INTO :L_SDP_PORT_NAME FROM SD_PORTS
  WHERE PORT_CD = :VSSL_BL_ITEMS.PORT_CD;


 INTRFACE.MAKE_FIELD_ENTRABLE('VSSL_BL_ITEMS.PORT_CD',FALSE);
END;
```

#### VSSL_BL_ITEMS · WHEN-NEW-RECORD-INSTANCE

- Level: Block · Owner: `VSSL_BL_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 51 total / 40 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): DSP_QTYS
- Library / DB package calls: INTRFACE.MAKE_BLOCK_FULL_OPERATION, INTRFACE.MAKE_BLOCK_QUERY_ONLY, INTRFACE.MAKE_FIELD_ENTRABLE, STR.DISPARBMSG

```plsql
BEGIN
		dsp_qtys;
		IF :VSSL_BL_ITEMS.BL_SEQ IS NOT NULL
		THEN
			IF :VSSL_BL_ITEMS.L_VB_BL_STG_CD < 4 												 					-- BL NOT IN REVIEW STATUS
			THEN
				--STR.DISPALERT ('حالة البوليصة ليست معروضة ولا مقبولة بالمانفيست لذا لا يمكن التعامل معها حاليا..راجع قسم المانفست', 'ERROR');
				STR.DISPARBMSG(18,218,'ERROR');
				INTRFACE.MAKE_BLOCK_QUERY_ONLY('BL_ITEM_ENTRIES');
		    		INTRFACE.Make_Field_Entrable('ENTRD_QTY',FALSE);
		    		INTRFACE.Make_Field_Entrable('ENTRD_WT',FALSE);

				RAISE FORM_TRIGGER_FAILURE;
			ELSIF :VSSL_BL_ITEMS.L_DCLTN_DCLTN_NBR is NULL          		-- BL NOT ATTACHED TO dcltn
			THEN
				--STR.DISPALERT ('لا يمكن التعامل مع البوليصة قبل ربطها على بيان صادر..راجع قسم الصادر', 'ERROR');
				STR.DISPARBMSG(18,995,'ERROR');

				INTRFACE.MAKE_BLOCK_QUERY_ONLY('BL_ITEM_ENTRIES');
		    		INTRFACE.Make_Field_Entrable('ENTRD_QTY',FALSE);
		    		INTRFACE.Make_Field_Entrable('ENTRD_WT',FALSE);

				RAISE FORM_TRIGGER_FAILURE;
			ELSIF  	(:VSSL_BL_ITEMS.L_DCLTN_DCLTN_STA_CD NOT IN (2,6) AND :L_VB_DCLTN_ISN IS NOT NULL AND :VSSL_BL_ITEMS.MFST_TYPE  <> 6 )
					OR (:VSSL_BL_ITEMS.L_DCLTN_DCLTN_STA_CD NOT IN (2,3,4) AND :L_VB_STATS_DCLTN_ISN IS NOT NULL AND :VSSL_BL_ITEMS.MFST_TYPE  <> 6 )
			THEN
				--STR.DISPALERT ('لايمكن التعامل مع البوليصة بينما مرتبطه على بيان صادر في حالة لا تسمح بتعديل الكميات..راجع قسم الصادر', 'ERROR');
				STR.DISPARBMSG(18,996,'ERROR');
				INTRFACE.MAKE_BLOCK_QUERY_ONLY('BL_ITEM_ENTRIES');
		    		INTRFACE.Make_Field_Entrable('ENTRD_QTY',FALSE);
		    		INTRFACE.Make_Field_Entrable('ENTRD_WT',FALSE);

				RAISE FORM_TRIGGER_FAILURE;
			ELSIF  	:VSSL_BL_ITEMS.PRINT_CNT < 1 	-- DCLTN NOT IN PRINTED
			THEN
				--STR.DISPALERT ('لايمكن التعامل مع البوليصة قبل طباعة بيان الصادر..راجع قسم الصادر', 'ERROR');
				STR.DISPARBMSG(18,997,'ERROR');
				INTRFACE.MAKE_BLOCK_QUERY_ONLY('BL_ITEM_ENTRIES');
		    		INTRFACE.Make_Field_Entrable('ENTRD_QTY',FALSE);
		    		INTRFACE.Make_Field_Entrable('ENTRD_WT',FALSE);

				RAISE FORM_TRIGGER_FAILURE;

			ELSE
				INTRFACE.MAKE_BLOCK_FULL_OPERATION('BL_ITEM_ENTRIES',TRUE,TRUE,TRUE);
		    		INTRFACE.Make_Field_Entrable('ENTRD_QTY',TRUE);
		    		INTRFACE.Make_Field_Entrable('ENTRD_WT',TRUE);

			END IF;
		END IF;
END;
```

#### BL_ITEM_ENTRIES · ON-ERROR

- Level: Block · Owner: `BL_ITEM_ENTRIES` · Execution hierarchy: default (Override)
- Lines: 105 total / 82 active (non-blank, non-comment)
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
        IF (constraint_name = 'BIN_VBI_FK') THEN
          Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(13, 'This <p1> does not exist', 'رمز الجمرك,رقم المانفيست,تاريخ المانفيست,نوع الما' ), 'E', 'OFG', 13);
        ELSIF (constraint_name = 'BINTRIES_OTI_FK') THEN
          Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(13, 'This <p1> does not exist', 'EXIT_REQ_NBR,PORT_CD,EXIT_REQ_DT,OUT_ITEM_SEQ' ), 'E', 'OFG', 13);
        ELSE
          Des$Form_errors.PUSH(server_msg, 'I', 'OFG', 0);
        END IF;
        Des$Form_errors.RAISE_FAILURE;
      END IF;

      /* FK - Child record found */
      IF (server_err = 2292) THEN
        IF (err_code = 40510) THEN
          Des$Form_errors.PUSH(server_msg, 'I', 'OFG', 0);
        ELSIF (err_code = 40509) THEN
          Des$Form_errors.PUSH(server_msg, 'I', 'OFG', 0);
        END IF;
        Des$Form_errors.RAISE_FAILURE;
      END IF;
    END IF;

    IF (err_type = 'FRM' AND
        err_code IN (41105, 41106) ) THEN
      IF (err_code = 41105) THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(35, 'Query of <p1> must be in context of <p2>', 'Bl Item Entries','أصناف بوليصة شحن' ), 'E', 'OFG', 35);
      Des$Form_errors.RAISE_FAILURE;
    ELSIF (err_code = 41106) THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(36, 'Insert of <p1> must be in context of <p2>', 'Bl Item Entries','أصناف بوليصة شحن' ), 'E', 'OFG', 36);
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

#### BL_ITEM_ENTRIES · KEY-HELP

- Level: Block · Owner: `BL_ITEM_ENTRIES` · Execution hierarchy: default (Override) · Fire in query: true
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

#### BL_ITEM_ENTRIES · POST-DELETE

- Level: Block · Owner: `BL_ITEM_ENTRIES` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 3 total / 3 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): DSP_QTYS
- Library / DB package calls: –

```plsql
BEGIN
dsp_qtys;
END;
```

#### BL_ITEM_ENTRIES · POST-INSERT

- Level: Block · Owner: `BL_ITEM_ENTRIES` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 37 total / 32 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): DSP_QTYS, SADR_INI
- Library / DB package calls: STR.DISPALERT

```plsql
DECLARE
	V_CNT NUMBER ;
	V_CNTNR_MRK VARCHAR2(25);
BEGIN
dsp_qtys;
SADR_INI;

  BEGIN

			SELECT COUNT(*)
			INTO V_CNT
			FROM VSSL_CNTNR_INSPCTS VCI
			WHERE VCI.PORT_CD          = :BL_ITEM_ENTRIES.PORT_CD
			AND   VCI.MFST_TYPE        = :BL_ITEM_ENTRIES.MFST_TYPE
			AND   VCI.MFST_NBR         = :BL_ITEM_ENTRIES.MFST_NBR
			AND   VCI.MFST_DT          = :BL_ITEM_ENTRIES.MFST_DT
			AND   VCI.CNTNR_SEQ        = :VSSL_BL_ITEMS.CNTNR_SEQ
		  AND   VCI.INSPCT_ACTN_CD   = 5
      AND   VCI.INSPCT_RESULT_CD = 9  ;

      IF V_CNT > 0 THEN
      	     BEGIN
      	       SELECT CNTNR_MRK
      	       INTO V_CNTNR_MRK
      	        FROM VSSL_CNTNRS VC
					    	WHERE VC.PORT_CD          = :BL_ITEM_ENTRIES.PORT_CD
								AND   VC.MFST_TYPE        = :BL_ITEM_ENTRIES.MFST_TYPE
								AND   VC.MFST_NBR         = :BL_ITEM_ENTRIES.MFST_NBR
								AND   VC.MFST_DT          = :BL_ITEM_ENTRIES.MFST_DT
								AND   VC.CNTNR_SEQ        = :VSSL_BL_ITEMS.CNTNR_SEQ  ;
      	     END;

      	 	Str.DispAlert(' يجب إدخال الحاوية للاشعة ' || V_CNTNR_MRK ,'INFORMATION');
      END IF;

	 END;
END;
```

#### BL_ITEM_ENTRIES · POST-UPDATE

- Level: Block · Owner: `BL_ITEM_ENTRIES` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 3 total / 3 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): DSP_QTYS
- Library / DB package calls: –

```plsql
BEGIN
dsp_qtys;
END;
```

#### BL_ITEM_ENTRIES · PRE-DELETE

- Level: Block · Owner: `BL_ITEM_ENTRIES` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 29 total / 14 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: ACTIVITY.ADD_ACTIVITY

```plsql
DECLARE
	actv_ret BOOLEAN;
	PKEY     VARCHAR2(100);
BEGIN
	PKEY := :VSSL_BL_ITEMS.PORT_CD || '!' || :VSSL_BL_ITEMS.MFST_TYPE || '!' || :VSSL_BL_ITEMS.MFST_NBR || '!' || :VSSL_BL_ITEMS.MFST_DT || '!' || :VSSL_BL_ITEMS.bl_seq|| '!' || :VSSL_BL_ITEMS.item_seq|| '!' || :BL_ITEM_ENTRIES.ENTRY_DT|| '!'
|| :BL_ITEM_ENTRIES.ENTRY_SEQ;
	actv_ret := activity.ADD_ACTIVITY(18, 24,3, PKEY);
  IF  actv_ret = FALSE THEN
      RAISE form_trigger_failure;
  END IF;
END;

BEGIN
 /*
BEGIN

	IF CHK_DCLTN_ATTCH = TRUE
	THEN
		--MESSAGE('تم الربط مع بيان صادر و لا يمكن حذف أي سجل ادخال طرود');
		--MESSAGE('تم الربط مع بيان صادر و لا يمكن حذف أي سجل ادخال طرود');
		STR.DISPARBMSG(18,216,'ERROR');
		RAISE FORM_TRIGGER_FAILURE;
	END IF;


END;
*/
NULL;
END;
```

#### BL_ITEM_ENTRIES · PRE-INSERT

- Level: Block · Owner: `BL_ITEM_ENTRIES` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 32 total / 28 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: ACTIVITY.ADD_ACTIVITY, HIJDATE.CUR_HIJ_DATE

```plsql
BEGIN
	:BL_ITEM_ENTRIES.ENTRY_DT := HIJDATE.Cur_Hij_Date;
	SELECT NVL(MAX(ENTRY_SEQ)+1,1)
	INTO :BL_ITEM_ENTRIES.ENTRY_SEQ
	FROM BL_ITEM_ENTRIES
	WHERE
		PORT_CD=:VSSL_BL_ITEMS.PORT_CD AND
		MFST_TYPE=:VSSL_BL_ITEMS.MFST_TYPE AND
		MFST_NBR=:VSSL_BL_ITEMS.MFST_NBR AND
		MFST_DT=:VSSL_BL_ITEMS.MFST_DT AND
		BL_SEQ =:VSSL_BL_ITEMS.BL_SEQ AND
		ITEM_SEQ = :VSSL_BL_ITEMS.ITEM_SEQ
		AND ENTRY_DT = :BL_ITEM_ENTRIES.ENTRY_DT;

 EXCEPTION
	WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
		RAISE FORM_TRIGGER_FAILURE;

END;


DECLARE
	actv_ret BOOLEAN;
	PKEY     VARCHAR2(100);
BEGIN
	PKEY := :VSSL_BL_ITEMS.PORT_CD || '!' || :VSSL_BL_ITEMS.MFST_TYPE || '!' || :VSSL_BL_ITEMS.MFST_NBR || '!' || :VSSL_BL_ITEMS.MFST_DT || '!' || :VSSL_BL_ITEMS.bl_seq|| '!' || :VSSL_BL_ITEMS.item_seq|| '!' || :BL_ITEM_ENTRIES.ENTRY_DT|| '!'
|| :BL_ITEM_ENTRIES.ENTRY_SEQ;
	actv_ret := activity.ADD_ACTIVITY(18, 24,1, PKEY);
  IF  actv_ret = FALSE THEN
      RAISE form_trigger_failure;
  END IF;
END;
```

#### BL_ITEM_ENTRIES · PRE-UPDATE

- Level: Block · Owner: `BL_ITEM_ENTRIES` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 29 total / 14 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: ACTIVITY.ADD_ACTIVITY

```plsql
DECLARE
	actv_ret BOOLEAN;
	PKEY     VARCHAR2(100);
BEGIN
	PKEY := :VSSL_BL_ITEMS.PORT_CD || '!' || :VSSL_BL_ITEMS.MFST_TYPE || '!' || :VSSL_BL_ITEMS.MFST_NBR || '!' || :VSSL_BL_ITEMS.MFST_DT || '!' || :VSSL_BL_ITEMS.bl_seq|| '!' || :VSSL_BL_ITEMS.item_seq|| '!' || :BL_ITEM_ENTRIES.ENTRY_DT|| '!'
|| :BL_ITEM_ENTRIES.ENTRY_SEQ;
	actv_ret := activity.ADD_ACTIVITY(18, 24,2, PKEY);
  IF  actv_ret = FALSE THEN
      RAISE form_trigger_failure;
  END IF;
END;

BEGIN
/*
BEGIN

	IF CHK_DCLTN_ATTCH = TRUE
	THEN
		--MESSAGE('تم الربط مع بيان صادر و لا يمكن تعديل أي سجل ادخال طرود');
		--MESSAGE('تم الربط مع بيان صادر و لا يمكن تعديل أي سجل ادخال طرود');
		STR.DISPARBMSG(18,217,'ERROR');
		RAISE FORM_TRIGGER_FAILURE;
	END IF;


END;
*/
NULL;
END;
```

#### BL_ITEM_ENTRIES · WHEN-CREATE-RECORD

- Level: Block · Owner: `BL_ITEM_ENTRIES` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 21 total / 16 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: HIJDATE.CUR_HIJ_DATE, INTRFACE.MAKE_FIELD_ENTRABLE

```plsql
BEGIN

	:BL_ITEM_ENTRIES.ENTRY_DT := HIJDATE.Cur_Hij_Date;


	IF :PARAMETER.P_CLASS_CD = 19	-- CUSTOMS SECURITY USER
	THEN
		INTRFACE.MAKE_FIELD_ENTRABLE('ENTRY_LOC_CD',FALSE);
	ELSE
		INTRFACE.MAKE_FIELD_ENTRABLE('ENTRY_LOC_CD',TRUE);
	END IF;

	IF :VSSL_BL_ITEMS.CNTNR_SEQ IS NULL
	THEN
		:ENTRY_TYPE_CD := 2;
		INTRFACE.MAKE_FIELD_ENTRABLE('ENTRY_TYPE_CD',FALSE);
	ELSE
		INTRFACE.MAKE_FIELD_ENTRABLE('ENTRY_TYPE_CD',TRUE);
	END IF;

END;
```

#### BL_ITEM_ENTRIES · WHEN-NEW-RECORD-INSTANCE

- Level: Block · Owner: `BL_ITEM_ENTRIES` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 58 total / 49 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): TERMINATE_FUN
- Library / DB package calls: GNRL.GET_CUSTOMS_SETTING, INTRFACE.MAKE_BLOCK_FULL_OPERATION, INTRFACE.MAKE_BLOCK_QUERY_ONLY, INTRFACE.MAKE_FIELD_ENTRABLE, STR.DISPALERT, STR.DISPARBMSG

```plsql
BEGIN
		INTRFACE.MAKE_FIELD_ENTRABLE('ENTRD_QTY',TRUE);
		INTRFACE.MAKE_FIELD_ENTRABLE('ENTRD_WT',TRUE);
		IF :VSSL_BL_ITEMS.BL_SEQ IS NOT NULL
		THEN
DECLARE
		 v_24hoursexp             NUMBER := NVL (gnrl.get_customs_setting ('24HOURSEXP', 21), 0);
v_recp_count NUMBER;
BEGIN
IF v_24hoursexp = 1 AND :L_VB_DCLTN_ISN IS NOT NULL THEN
SELECT COUNT(*) INTO v_recp_count
FROM declarations
WHERE recp_flag=1 AND dcltn_isn=:L_VB_DCLTN_ISN;
IF v_recp_count = 0 THEN
str.dispalert('يجب إنهاء استقبال البيان','error');
TERMINATE_FUN ;
END IF;
END IF;
end;
			IF :VSSL_BL_ITEMS.L_VB_BL_STG_CD < 4 												 					-- BL NOT IN REVIEW STATUS
			THEN
				--STR.DISPALERT ('حالة البوليصة ليست معروضة ولا مقبولة بالمانفيست لذا لا يمكن التعامل معها حاليا..راجع قسم المانفست', 'ERROR'); --
				STR.DISPARBMSG(18,218,'ERROR');
				INTRFACE.MAKE_BLOCK_QUERY_ONLY('BL_ITEM_ENTRIES');
		    		INTRFACE.Make_Field_Entrable('ENTRD_QTY',FALSE);
		    		INTRFACE.Make_Field_Entrable('ENTRD_WT',FALSE);

				RAISE FORM_TRIGGER_FAILURE;
			ELSIF :VSSL_BL_ITEMS.L_DCLTN_DCLTN_NBR IS NULL          		-- BL NOT ATTACHED TO dcltn
			THEN
				--STR.DISPALERT ('لا يمكن التعامل مع البوليصة قبل ربطها على بيان صادر..راجع قسم الصادر', 'ERROR'); --
				STR.DISPARBMSG(18,995,'ERROR');
				INTRFACE.MAKE_BLOCK_QUERY_ONLY('BL_ITEM_ENTRIES');
		    		INTRFACE.Make_Field_Entrable('ENTRD_QTY',FALSE);
		    		INTRFACE.Make_Field_Entrable('ENTRD_WT',FALSE);

				RAISE FORM_TRIGGER_FAILURE;
			ELSIF  (:VSSL_BL_ITEMS.L_DCLTN_DCLTN_STA_CD NOT IN (2,6) AND :L_VB_DCLTN_ISN IS NOT NULL AND :VSSL_BL_ITEMS.MFST_TYPE  <> 6 ) OR   (:VSSL_BL_ITEMS.L_DCLTN_DCLTN_STA_CD =17 AND   :L_DCLTN_EDI_STA_CD=2 AND :VSSL_BL_ITEMS.MFST_TYPE  <> 6
)	-- DCLTN NOT IN REVIW OR lOADING CERTIFICATE STATUS
				 OR (:VSSL_BL_ITEMS.L_DCLTN_DCLTN_STA_CD NOT IN (2,3,4) AND :L_VB_STATS_DCLTN_ISN IS NOT NULL AND :VSSL_BL_ITEMS.MFST_TYPE  <> 6 )
				THEN
				--STR.DISPALERT ('لايمكن التعامل مع البوليصة بينما مرتبطه على بيان صادر في حالة لا تسمح بتعديل الكميات..راجع قسم الصادر', 'ERROR');  --
				STR.DISPARBMSG(18,996,'ERROR');
				INTRFACE.MAKE_BLOCK_QUERY_ONLY('BL_ITEM_ENTRIES');
		    		INTRFACE.Make_Field_Entrable('ENTRD_QTY',FALSE);
		    		INTRFACE.Make_Field_Entrable('ENTRD_WT',FALSE);

				RAISE FORM_TRIGGER_FAILURE;
			ELSE
				INTRFACE.MAKE_BLOCK_FULL_OPERATION('BL_ITEM_ENTRIES',TRUE,TRUE,TRUE);
		    		INTRFACE.Make_Field_Entrable('ENTRD_QTY',TRUE);
		    		INTRFACE.Make_Field_Entrable('ENTRD_WT',TRUE);

			END IF;
		END IF;

-- End added by A.Hassan  26/7/2005
END;
```

#### BL_ITEM_ENTRIES · WHEN-VALIDATE-RECORD

- Level: Block · Owner: `BL_ITEM_ENTRIES` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 16 total / 11 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: STR.DISPALERT

```plsql
BEGIN
IF :ENTRD_WT = :VSSL_BL_ITEMS.REST_WT+:global.last_wt AND :ENTRD_QTY != :VSSL_BL_ITEMS.REST_QTY+:global.last_qty
THEN

	STR.DISPALERT('خطأ في بيانات الكمية اذا كان الكمية المدخله لجميع الوزن المتبقي' ,'ERROR');
	--STR.DISPARBMSG(18,213,'ERROR');
	RAISE FORM_TRIGGER_FAILURE;

ELSIF :ENTRD_WT != :VSSL_BL_ITEMS.REST_WT+:global.last_wt and :ENTRD_QTY = :VSSL_BL_ITEMS.REST_QTY+:global.last_qty
THEN
	STR.DISPALERT('خطأ في بيانات الوزن اذا كان الوزن المدخل لجميع الكمية المتبقية','ERROR');
	--STR.DISPARBMSG(18,213,'ERROR');
	RAISE FORM_TRIGGER_FAILURE;
END IF;

END;
```

### 6.3 Item-level triggers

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
- Program units (form): –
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

#### VSSL_BL_ITEMS.L_VM_SHIP_CD · KEY-LISTVAL

- Level: Item · Owner: `VSSL_BL_ITEMS.L_VM_SHIP_CD` · Execution hierarchy: default (Override)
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

#### VSSL_BL_ITEMS.L_VB_BL_STG_CD · KEY-LISTVAL

- Level: Item · Owner: `VSSL_BL_ITEMS.L_VB_BL_STG_CD` · Execution hierarchy: default (Override)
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

#### VSSL_BL_ITEMS.PORT_CD · KEY-LISTVAL

- Level: Item · Owner: `VSSL_BL_ITEMS.PORT_CD` · Execution hierarchy: default (Override)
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

#### VSSL_BL_ITEMS.PORT_CD · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `VSSL_BL_ITEMS.PORT_CD` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 52 total / 50 active (non-blank, non-comment)
- Built-ins: NAME_IN
- Program units (form): CGFK$CHK_VSSL_BL_ITEMS_VBI_VB_, CGFK$CHK_VSSL_BL_ITEMS_VBI_VC_
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.PUSH

```plsql
/* CGFK$VALDIDATE_FK_OVF */
/* Check that foreign key value exists in referenced table */
BEGIN
  IF (    name_in('VSSL_BL_ITEMS.PORT_CD') IS NOT NULL
      AND name_in('VSSL_BL_ITEMS.MFST_TYPE') IS NOT NULL
      AND name_in('VSSL_BL_ITEMS.MFST_NBR') IS NOT NULL
      AND name_in('VSSL_BL_ITEMS.MFST_DT') IS NOT NULL
      AND name_in('VSSL_BL_ITEMS.CNTNR_SEQ') IS NOT NULL) THEN
    BEGIN
      CGFK$CHK_VSSL_BL_ITEMS_VBI_VC_(
        :VSSL_BL_ITEMS.L_CNTT_CNTNR_TYPE     /* MOD: Value in Item :VSSL_BL_ITEMS.L_CNTT_CNTNR_TYPE.                                                                                                                                          */
       ,:VSSL_BL_ITEMS.L_VC_CNTNR_TYPE_CD    /* MOD: Value in Item :VSSL_BL_ITEMS.L_VC_CNTNR_TYPE_CD.                                                                                                                                         */
       ,:VSSL_BL_ITEMS.L_VC_CNTNR_MRK        /* MOD: Value in Item :VSSL_BL_ITEMS.L_VC_CNTNR_MRK.                                                                                                                                             */
       ,:VSSL_BL_ITEMS.CNTNR_SEQ             /* IN : Value in Item :VSSL_BL_ITEMS.CNTNR_SEQ.                                                                                                                                                  */
       ,:VSSL_BL_ITEMS.MFST_DT               /* IN : Value in Item :VSSL_BL_ITEMS.MFST_DT.                                                                                                                                                    */
       ,:VSSL_BL_ITEMS.MFST_TYPE             /* IN : Value in Item :VSSL_BL_ITEMS.MFST_TYPE.                                                                                                                                                  */
       ,:VSSL_BL_ITEMS.MFST_NBR              /* IN : Value in Item :VSSL_BL_ITEMS.MFST_NBR.                                                                                                                                                   */
       ,:VSSL_BL_ITEMS.PORT_CD           );  /* IN : Value in Item :VSSL_BL_ITEMS.PORT_CD.                                                                                                                                                    */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('لا يوجد حاوية بهذا المسلسل', 'W', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
  IF (    name_in('VSSL_BL_ITEMS.PORT_CD') IS NOT NULL
      AND name_in('VSSL_BL_ITEMS.MFST_TYPE') IS NOT NULL
      AND name_in('VSSL_BL_ITEMS.MFST_NBR') IS NOT NULL
      AND name_in('VSSL_BL_ITEMS.MFST_DT') IS NOT NULL
      AND name_in('VSSL_BL_ITEMS.BL_SEQ') IS NOT NULL) THEN
    BEGIN
      CGFK$CHK_VSSL_BL_ITEMS_VBI_VB_(
        :VSSL_BL_ITEMS.L_SHP_VSSL_ARBC_NAME    /* MOD: Value in Item :VSSL_BL_ITEMS.L_SHP_VSSL_ARBC_NAME.                                                                                                                                     */
       ,:VSSL_BL_ITEMS.L_SDP_PORT_NAME         /* MOD: Value in Item :VSSL_BL_ITEMS.L_SDP_PORT_NAME.                                                                                                                                          */
       ,:VSSL_BL_ITEMS.L_VM_SHIP_CD            /* MOD: Value in Item :VSSL_BL_ITEMS.L_VM_SHIP_CD.                                                                                                                                             */
       ,:VSSL_BL_ITEMS.L_VB_DCLTN_ISN          /* MOD: Value in Item :VSSL_BL_ITEMS.L_VB_DCLTN_ISN.                                                                                                                                           */
       ,:VSSL_BL_ITEMS.L_VB_STATS_DCLTN_ISN    /* MOD: Value in Item :VSSL_BL_ITEMS.L_VB_STATS_DCLTN_ISN.                                                                                                                                     */
       ,:VSSL_BL_ITEMS.L_VB_BL_NBR             /* MOD: Value in Item :VSSL_BL_ITEMS.L_VB_BL_NBR.                                                                                                                                              */
       ,:VSSL_BL_ITEMS.L_VB_BL_STG_CD          /* MOD: Value in Item :VSSL_BL_ITEMS.L_VB_BL_STG_CD.                                                                                                                                           */
       ,:VSSL_BL_ITEMS.PORT_CD                 /* IN : Value in Item :VSSL_BL_ITEMS.PORT_CD.                                                                                                                                                  */
       ,:VSSL_BL_ITEMS.BL_SEQ                  /* IN : Value in Item :VSSL_BL_ITEMS.BL_SEQ.                                                                                                                                                   */
       ,:VSSL_BL_ITEMS.MFST_DT                 /* IN : Value in Item :VSSL_BL_ITEMS.MFST_DT.                                                                                                                                                  */
       ,:VSSL_BL_ITEMS.MFST_NBR                /* IN : Value in Item :VSSL_BL_ITEMS.MFST_NBR.                                                                                                                                                 */
       ,:VSSL_BL_ITEMS.MFST_TYPE           );  /* IN : Value in Item :VSSL_BL_ITEMS.MFST_TYPE.                                                                                                                                                */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('لا يوجد بوليصة بهذا الرقم', 'W', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
END;
```

#### VSSL_BL_ITEMS.PORT_CD2 · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `VSSL_BL_ITEMS.PORT_CD2` · Execution hierarchy: default (Override)
- Lines: 6 total / 4 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGLY$WHEN_BUTTON_PRESSED */
/* Replicate default menu functionality */
BEGIN
  go_item('VSSL_BL_ITEMS.PORT_CD');
  do_key('List_values');
END;
```

#### VSSL_BL_ITEMS.L_SDP_PORT_NAME · KEY-LISTVAL

- Level: Item · Owner: `VSSL_BL_ITEMS.L_SDP_PORT_NAME` · Execution hierarchy: default (Override)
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

#### VSSL_BL_ITEMS.MFST_TYPE · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `VSSL_BL_ITEMS.MFST_TYPE` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 52 total / 50 active (non-blank, non-comment)
- Built-ins: NAME_IN
- Program units (form): CGFK$CHK_VSSL_BL_ITEMS_VBI_VB_, CGFK$CHK_VSSL_BL_ITEMS_VBI_VC_
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.PUSH

```plsql
/* CGFK$VALDIDATE_FK_OVF */
/* Check that foreign key value exists in referenced table */
BEGIN
  IF (    name_in('VSSL_BL_ITEMS.PORT_CD') IS NOT NULL
      AND name_in('VSSL_BL_ITEMS.MFST_TYPE') IS NOT NULL
      AND name_in('VSSL_BL_ITEMS.MFST_NBR') IS NOT NULL
      AND name_in('VSSL_BL_ITEMS.MFST_DT') IS NOT NULL
      AND name_in('VSSL_BL_ITEMS.CNTNR_SEQ') IS NOT NULL) THEN
    BEGIN
      CGFK$CHK_VSSL_BL_ITEMS_VBI_VC_(
        :VSSL_BL_ITEMS.L_CNTT_CNTNR_TYPE     /* MOD: Value in Item :VSSL_BL_ITEMS.L_CNTT_CNTNR_TYPE.                                                                                                                                          */
       ,:VSSL_BL_ITEMS.L_VC_CNTNR_TYPE_CD    /* MOD: Value in Item :VSSL_BL_ITEMS.L_VC_CNTNR_TYPE_CD.                                                                                                                                         */
       ,:VSSL_BL_ITEMS.L_VC_CNTNR_MRK        /* MOD: Value in Item :VSSL_BL_ITEMS.L_VC_CNTNR_MRK.                                                                                                                                             */
       ,:VSSL_BL_ITEMS.CNTNR_SEQ             /* IN : Value in Item :VSSL_BL_ITEMS.CNTNR_SEQ.                                                                                                                                                  */
       ,:VSSL_BL_ITEMS.MFST_DT               /* IN : Value in Item :VSSL_BL_ITEMS.MFST_DT.                                                                                                                                                    */
       ,:VSSL_BL_ITEMS.MFST_TYPE             /* IN : Value in Item :VSSL_BL_ITEMS.MFST_TYPE.                                                                                                                                                  */
       ,:VSSL_BL_ITEMS.MFST_NBR              /* IN : Value in Item :VSSL_BL_ITEMS.MFST_NBR.                                                                                                                                                   */
       ,:VSSL_BL_ITEMS.PORT_CD           );  /* IN : Value in Item :VSSL_BL_ITEMS.PORT_CD.                                                                                                                                                    */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('لا يوجد حاوية بهذا المسلسل', 'W', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
  IF (    name_in('VSSL_BL_ITEMS.PORT_CD') IS NOT NULL
      AND name_in('VSSL_BL_ITEMS.MFST_TYPE') IS NOT NULL
      AND name_in('VSSL_BL_ITEMS.MFST_NBR') IS NOT NULL
      AND name_in('VSSL_BL_ITEMS.MFST_DT') IS NOT NULL
      AND name_in('VSSL_BL_ITEMS.BL_SEQ') IS NOT NULL) THEN
    BEGIN
      CGFK$CHK_VSSL_BL_ITEMS_VBI_VB_(
        :VSSL_BL_ITEMS.L_SHP_VSSL_ARBC_NAME    /* MOD: Value in Item :VSSL_BL_ITEMS.L_SHP_VSSL_ARBC_NAME.                                                                                                                                     */
       ,:VSSL_BL_ITEMS.L_SDP_PORT_NAME         /* MOD: Value in Item :VSSL_BL_ITEMS.L_SDP_PORT_NAME.                                                                                                                                          */
       ,:VSSL_BL_ITEMS.L_VM_SHIP_CD            /* MOD: Value in Item :VSSL_BL_ITEMS.L_VM_SHIP_CD.                                                                                                                                             */
       ,:VSSL_BL_ITEMS.L_VB_DCLTN_ISN          /* MOD: Value in Item :VSSL_BL_ITEMS.L_VB_DCLTN_ISN.                                                                                                                                           */
       ,:VSSL_BL_ITEMS.L_VB_STATS_DCLTN_ISN    /* MOD: Value in Item :VSSL_BL_ITEMS.L_VB_STATS_DCLTN_ISN.                                                                                                                                     */
       ,:VSSL_BL_ITEMS.L_VB_BL_NBR             /* MOD: Value in Item :VSSL_BL_ITEMS.L_VB_BL_NBR.                                                                                                                                              */
       ,:VSSL_BL_ITEMS.L_VB_BL_STG_CD          /* MOD: Value in Item :VSSL_BL_ITEMS.L_VB_BL_STG_CD.                                                                                                                                           */
       ,:VSSL_BL_ITEMS.PORT_CD                 /* IN : Value in Item :VSSL_BL_ITEMS.PORT_CD.                                                                                                                                                  */
       ,:VSSL_BL_ITEMS.BL_SEQ                  /* IN : Value in Item :VSSL_BL_ITEMS.BL_SEQ.                                                                                                                                                   */
       ,:VSSL_BL_ITEMS.MFST_DT                 /* IN : Value in Item :VSSL_BL_ITEMS.MFST_DT.                                                                                                                                                  */
       ,:VSSL_BL_ITEMS.MFST_NBR                /* IN : Value in Item :VSSL_BL_ITEMS.MFST_NBR.                                                                                                                                                 */
       ,:VSSL_BL_ITEMS.MFST_TYPE           );  /* IN : Value in Item :VSSL_BL_ITEMS.MFST_TYPE.                                                                                                                                                */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('لا يوجد بوليصة بهذا الرقم', 'W', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
END;
```

#### VSSL_BL_ITEMS.MFST_NBR · KEY-LISTVAL

- Level: Item · Owner: `VSSL_BL_ITEMS.MFST_NBR` · Execution hierarchy: default (Override)
- Lines: 56 total / 49 active (non-blank, non-comment)
- Built-ins: GET_BLOCK_PROPERTY, GET_ITEM_PROPERTY, GET_RECORD_PROPERTY, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CALL_MFSTS_LOV
- Library / DB package calls: VM.SHIP_CD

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

	CALL_MFSTS_LOV;

	IF :GLOBAL.MFST_NBR IS NOT NULL
	THEN
      	:VSSL_BL_ITEMS.MFST_NBR := :GLOBAL.MFST_NBR;
	      :VSSL_BL_ITEMS.MFST_DT  := :GLOBAL.MFST_DT;

	SELECT SHIPS.VSSL_ARBC_NAME
	INTO   :VSSL_BL_ITEMS.L_SHP_VSSL_ARBC_NAME
	FROM 	 VSSL_MFSTS VM,SHIPS
	WHERE  VM.PORT_CD	= :VSSL_BL_ITEMS.PORT_CD
	AND    MFST_TYPE	= :VSSL_BL_ITEMS.MFST_TYPE
	AND    MFST_NBR	= :VSSL_BL_ITEMS.MFST_NBR
	AND 	 MFST_DT	= :VSSL_BL_ITEMS.MFST_DT
	AND	 SHIPS.PORT_CD = VM.PORT_CD
	AND	 SHIPS.SHIP_CD = VM.SHIP_CD;

 	END IF;
END;
```

#### VSSL_BL_ITEMS.MFST_NBR · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `VSSL_BL_ITEMS.MFST_NBR` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 123 total / 107 active (non-blank, non-comment)
- Built-ins: NAME_IN, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CALL_MFSTS_LOV, CGFK$CHK_VSSL_BL_ITEMS_VBI_VB_, CGFK$CHK_VSSL_BL_ITEMS_VBI_VC_
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.PUSH, STR.DISPARBMSG, VM.SHIP_CD

```plsql
DECLARE
V_COUNT NUMBER;
BEGIN

IF :VSSL_BL_ITEMS.MFST_NBR IS NOT NULL THEN

   SELECT COUNT(MFST_NBR)
   INTO V_COUNT
   FROM VSSL_MFSTS
   WHERE  PORT_CD   = :VSSL_BL_ITEMS.PORT_CD
   AND    MFST_TYPE = :VSSL_BL_ITEMS.MFST_TYPE
   AND    MFST_NBR = :VSSL_BL_ITEMS.MFST_NBR;


	IF V_COUNT = 0
	THEN
		--STR.DISPALERT('لا يوجد مانفيست بهذا الرقم','ERROR');
		STR.DISPARBMSG(18,570,'ERROR');
		RAISE FORM_TRIGGER_FAILURE;

	ELSIF V_COUNT > 1 AND :VSSL_BL_ITEMS.MFST_DT IS NULL
	THEN
	   	CALL_MFSTS_LOV;
			IF :GLOBAL.MFST_NBR IS NOT NULL
			THEN
      	:VSSL_BL_ITEMS.MFST_NBR := :GLOBAL.MFST_NBR;
	      :VSSL_BL_ITEMS.MFST_DT  := :GLOBAL.MFST_DT;

			SELECT SHIPS.VSSL_ARBC_NAME
			INTO   :VSSL_BL_ITEMS.L_SHP_VSSL_ARBC_NAME
			FROM 	 VSSL_MFSTS VM,SHIPS
			WHERE  VM.PORT_CD	= :VSSL_BL_ITEMS.PORT_CD
			AND    MFST_TYPE	= :VSSL_BL_ITEMS.MFST_TYPE
			AND    MFST_NBR	= :VSSL_BL_ITEMS.MFST_NBR
			AND 	 MFST_DT	= :VSSL_BL_ITEMS.MFST_DT
			AND	 SHIPS.PORT_CD = VM.PORT_CD
			AND	 SHIPS.SHIP_CD = VM.SHIP_CD;
	 		END IF;

	 ELSIF V_COUNT = 1
	 THEN
	   SELECT MFST_DT
	   INTO :VSSL_BL_ITEMS.MFST_DT
	   FROM VSSL_MFSTS
	   WHERE  PORT_CD   = :VSSL_BL_ITEMS.PORT_CD
	   AND    MFST_NBR = :VSSL_BL_ITEMS.MFST_NBR
	   AND    MFST_TYPE = :VSSL_BL_ITEMS.MFST_TYPE;

		SELECT SHIPS.VSSL_ARBC_NAME
		INTO   :VSSL_BL_ITEMS.L_SHP_VSSL_ARBC_NAME
		FROM 	 VSSL_MFSTS VM,SHIPS
		WHERE  VM.PORT_CD	= :VSSL_BL_ITEMS.PORT_CD
		AND    MFST_TYPE	= :VSSL_BL_ITEMS.MFST_TYPE
		AND    MFST_NBR	= :VSSL_BL_ITEMS.MFST_NBR
		AND 	 MFST_DT	= :VSSL_BL_ITEMS.MFST_DT
		AND	 SHIPS.PORT_CD = VM.PORT_CD
		AND	 SHIPS.SHIP_CD = VM.SHIP_CD;


	END IF;
 END IF;

EXCEPTION
	WHEN NO_DATA_FOUND THEN
			--STR.DISPALERT('لا يوجد مانفيست بهذا الرقم','ERROR');
		STR.DISPARBMSG(18,570,'ERROR');
		RAISE FORM_TRIGGER_FAILURE;
	WHEN OTHERS THEN
		RAISE FORM_TRIGGER_FAILURE;

END;
/* CGFK$VALDIDATE_FK_OVF */
/* Check that foreign key value exists in referenced table */
BEGIN
  IF (    name_in('VSSL_BL_ITEMS.PORT_CD') IS NOT NULL
      AND name_in('VSSL_BL_ITEMS.MFST_TYPE') IS NOT NULL
      AND name_in('VSSL_BL_ITEMS.MFST_NBR') IS NOT NULL
      AND name_in('VSSL_BL_ITEMS.MFST_DT') IS NOT NULL
      AND name_in('VSSL_BL_ITEMS.CNTNR_SEQ') IS NOT NULL) THEN
    BEGIN
      CGFK$CHK_VSSL_BL_ITEMS_VBI_VC_(
        :VSSL_BL_ITEMS.L_CNTT_CNTNR_TYPE     /* MOD: Value in Item :VSSL_BL_ITEMS.L_CNTT_CNTNR_TYPE.                                                                                                                                          */
       ,:VSSL_BL_ITEMS.L_VC_CNTNR_TYPE_CD    /* MOD: Value in Item :VSSL_BL_ITEMS.L_VC_CNTNR_TYPE_CD.                                                                                                                                         */
       ,:VSSL_BL_ITEMS.L_VC_CNTNR_MRK        /* MOD: Value in Item :VSSL_BL_ITEMS.L_VC_CNTNR_MRK.                                                                                                                                             */
       ,:VSSL_BL_ITEMS.CNTNR_SEQ             /* IN : Value in Item :VSSL_BL_ITEMS.CNTNR_SEQ.                                                                                                                                                  */
       ,:VSSL_BL_ITEMS.MFST_DT               /* IN : Value in Item :VSSL_BL_ITEMS.MFST_DT.                                                                                                                                                    */
       ,:VSSL_BL_ITEMS.MFST_TYPE             /* IN : Value in Item :VSSL_BL_ITEMS.MFST_TYPE.                                                                                                                                                  */
       ,:VSSL_BL_ITEMS.MFST_NBR              /* IN : Value in Item :VSSL_BL_ITEMS.MFST_NBR.                                                                                                                                                   */
       ,:VSSL_BL_ITEMS.PORT_CD           );  /* IN : Value in Item :VSSL_BL_ITEMS.PORT_CD.                                                                                                                                                    */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('لا يوجد حاوية بهذا المسلسل', 'W', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
  IF (    name_in('VSSL_BL_ITEMS.PORT_CD') IS NOT NULL
      AND name_in('VSSL_BL_ITEMS.MFST_TYPE') IS NOT NULL
      AND name_in('VSSL_BL_ITEMS.MFST_NBR') IS NOT NULL
      AND name_in('VSSL_BL_ITEMS.MFST_DT') IS NOT NULL
      AND name_in('VSSL_BL_ITEMS.BL_SEQ') IS NOT NULL) THEN
    BEGIN
      CGFK$CHK_VSSL_BL_ITEMS_VBI_VB_(
        :VSSL_BL_ITEMS.L_SHP_VSSL_ARBC_NAME    /* MOD: Value in Item :VSSL_BL_ITEMS.L_SHP_VSSL_ARBC_NAME.                                                                                                                                     */
       ,:VSSL_BL_ITEMS.L_SDP_PORT_NAME         /* MOD: Value in Item :VSSL_BL_ITEMS.L_SDP_PORT_NAME.                                                                                                                                          */
       ,:VSSL_BL_ITEMS.L_VM_SHIP_CD            /* MOD: Value in Item :VSSL_BL_ITEMS.L_VM_SHIP_CD.                                                                                                                                             */
       ,:VSSL_BL_ITEMS.L_VB_DCLTN_ISN          /* MOD: Value in Item :VSSL_BL_ITEMS.L_VB_DCLTN_ISN.                                                                                                                                           */
       ,:VSSL_BL_ITEMS.L_VB_STATS_DCLTN_ISN    /* MOD: Value in Item :VSSL_BL_ITEMS.L_VB_STATS_DCLTN_ISN.                                                                                                                                     */
       ,:VSSL_BL_ITEMS.L_VB_BL_NBR             /* MOD: Value in Item :VSSL_BL_ITEMS.L_VB_BL_NBR.                                                                                                                                              */
       ,:VSSL_BL_ITEMS.L_VB_BL_STG_CD          /* MOD: Value in Item :VSSL_BL_ITEMS.L_VB_BL_STG_CD.                                                                                                                                           */
       ,:VSSL_BL_ITEMS.PORT_CD                 /* IN : Value in Item :VSSL_BL_ITEMS.PORT_CD.                                                                                                                                                  */
       ,:VSSL_BL_ITEMS.BL_SEQ                  /* IN : Value in Item :VSSL_BL_ITEMS.BL_SEQ.                                                                                                                                                   */
       ,:VSSL_BL_ITEMS.MFST_DT                 /* IN : Value in Item :VSSL_BL_ITEMS.MFST_DT.                                                                                                                                                  */
       ,:VSSL_BL_ITEMS.MFST_NBR                /* IN : Value in Item :VSSL_BL_ITEMS.MFST_NBR.                                                                                                                                                 */
       ,:VSSL_BL_ITEMS.MFST_TYPE           );  /* IN : Value in Item :VSSL_BL_ITEMS.MFST_TYPE.                                                                                                                                                */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('لا يوجد بوليصة بهذا الرقم', 'W', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
END;
```

#### VSSL_BL_ITEMS.MF_LOV_BUT · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `VSSL_BL_ITEMS.MF_LOV_BUT` · Execution hierarchy: default (Override)
- Lines: 8 total / 5 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
NULL;

BEGIN
 go_item('VSSL_BL_ITEMS.MFST_NBR');
 do_key('List_values');

END;
```

#### VSSL_BL_ITEMS.MFST_DT · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `VSSL_BL_ITEMS.MFST_DT` · Execution hierarchy: default (Override)
- Lines: 14 total / 12 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: HIJDATE.VALID_HIJ_DATE

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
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

#### VSSL_BL_ITEMS.L_SHP_VSSL_ARBC_NAME · KEY-LISTVAL

- Level: Item · Owner: `VSSL_BL_ITEMS.L_SHP_VSSL_ARBC_NAME` · Execution hierarchy: default (Override)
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

#### VSSL_BL_ITEMS.BL_SEQ · KEY-LISTVAL

- Level: Item · Owner: `VSSL_BL_ITEMS.BL_SEQ` · Execution hierarchy: default (Override)
- Lines: 42 total / 38 active (non-blank, non-comment)
- Built-ins: GET_BLOCK_PROPERTY, GET_ITEM_PROPERTY, GET_RECORD_PROPERTY, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CALL_MFST_BLS_LOV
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
	if :VSSL_BL_ITEMS.BL_SEQ is null
	then
	call_mfst_bls_lov;
	end if;
END;
```

#### VSSL_BL_ITEMS.BL_SEQ · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `VSSL_BL_ITEMS.BL_SEQ` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 77 total / 43 active (non-blank, non-comment)
- Built-ins: NAME_IN, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CGFK$CHK_VSSL_BL_ITEMS_VBI_VB_, DISP_BL_DATA
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.PUSH, STR.DISPARBMSG

```plsql
 DECLARE
BL_REC VSSL_BLS%ROWTYPE;
	RET BOOLEAN;
	BL_COUNT NUMBER;
BEGIN

	IF  :VSSL_BL_ITEMS.BL_SEQ IS NULL
	THEN
		RAISE FORM_TRIGGER_FAILURE;
	ELSE 	DISP_BL_DATA;
	END IF;


/*
BEGIN

		SELECT *
		INTO BL_REC
		FROM VSSL_BLS
		WHERE PORT_CD = :VSSL_BL_ITEMS.PORT_CD
		AND MFST_TYPE = :VSSL_BL_ITEMS.MFST_TYPE
		AND MFST_NBR = :VSSL_BL_ITEMS.MFST_NBR
		AND MFST_DT = :VSSL_BL_ITEMS.MFST_DT
		AND BL_SEQ = :VSSL_BL_ITEMS.BL_SEQ;

		IF BL_REC.BL_STG_CD < 4 OR BL_REC.BL_STA_CD <> 1	-- NOT IN REVIW STATUS AT LEAST AND OPEN
		THEN
			--STR.DISPALERT ('حالة البوليصة ليست معروضة ولا مقبولة بالمانفيست لذا لا يمكن التعامل معها حاليا..راجع قسم المانفست', 'ERROR');
			STR.DISPARBMSG(18,218,'ERROR');
			RAISE FORM_TRIGGER_FAILURE;

		ELSE

			DISP_BL_DATA;
		END IF;
	END;
	END IF;

*/


EXCEPTION
	WHEN NO_DATA_FOUND THEN
			--STR.DISPALERT ( ' لا يوجد بوليصة بهذا الرقم '  , 'ERROR');
			STR.DISPARBMSG(18,545,'ERROR');
			RAISE FORM_TRIGGER_FAILURE;
END;
/* CGFK$VALDIDATE_FK_OVF */
/* Check that foreign key value exists in referenced table */
BEGIN
  IF (    name_in('VSSL_BL_ITEMS.PORT_CD') IS NOT NULL
      AND name_in('VSSL_BL_ITEMS.MFST_TYPE') IS NOT NULL
      AND name_in('VSSL_BL_ITEMS.MFST_NBR') IS NOT NULL
      AND name_in('VSSL_BL_ITEMS.MFST_DT') IS NOT NULL
      AND name_in('VSSL_BL_ITEMS.BL_SEQ') IS NOT NULL) THEN
    BEGIN
      CGFK$CHK_VSSL_BL_ITEMS_VBI_VB_(
        :VSSL_BL_ITEMS.L_SHP_VSSL_ARBC_NAME    /* MOD: Value in Item :VSSL_BL_ITEMS.L_SHP_VSSL_ARBC_NAME.                                                                                                                                     */
       ,:VSSL_BL_ITEMS.L_SDP_PORT_NAME         /* MOD: Value in Item :VSSL_BL_ITEMS.L_SDP_PORT_NAME.                                                                                                                                          */
       ,:VSSL_BL_ITEMS.L_VM_SHIP_CD            /* MOD: Value in Item :VSSL_BL_ITEMS.L_VM_SHIP_CD.                                                                                                                                             */
       ,:VSSL_BL_ITEMS.L_VB_DCLTN_ISN          /* MOD: Value in Item :VSSL_BL_ITEMS.L_VB_DCLTN_ISN.                                                                                                                                           */
       ,:VSSL_BL_ITEMS.L_VB_STATS_DCLTN_ISN    /* MOD: Value in Item :VSSL_BL_ITEMS.L_VB_STATS_DCLTN_ISN.                                                                                                                                     */
       ,:VSSL_BL_ITEMS.L_VB_BL_NBR             /* MOD: Value in Item :VSSL_BL_ITEMS.L_VB_BL_NBR.                                                                                                                                              */
       ,:VSSL_BL_ITEMS.L_VB_BL_STG_CD          /* MOD: Value in Item :VSSL_BL_ITEMS.L_VB_BL_STG_CD.                                                                                                                                           */
       ,:VSSL_BL_ITEMS.PORT_CD                 /* IN : Value in Item :VSSL_BL_ITEMS.PORT_CD.                                                                                                                                                  */
       ,:VSSL_BL_ITEMS.BL_SEQ                  /* IN : Value in Item :VSSL_BL_ITEMS.BL_SEQ.                                                                                                                                                   */
       ,:VSSL_BL_ITEMS.MFST_DT                 /* IN : Value in Item :VSSL_BL_ITEMS.MFST_DT.                                                                                                                                                  */
       ,:VSSL_BL_ITEMS.MFST_NBR                /* IN : Value in Item :VSSL_BL_ITEMS.MFST_NBR.                                                                                                                                                 */
       ,:VSSL_BL_ITEMS.MFST_TYPE           );  /* IN : Value in Item :VSSL_BL_ITEMS.MFST_TYPE.                                                                                                                                                */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('لا يوجد بوليصة بهذا الرقم', 'W', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
END;
```

#### VSSL_BL_ITEMS.BL_LOV_BUT · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `VSSL_BL_ITEMS.BL_LOV_BUT` · Execution hierarchy: default (Override)
- Lines: 8 total / 5 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
NULL;

BEGIN
 go_item('VSSL_BL_ITEMS.BL_SEQ');
 do_key('List_values');

END;
```

#### VSSL_BL_ITEMS.L_VB_BL_NBR · KEY-LISTVAL

- Level: Item · Owner: `VSSL_BL_ITEMS.L_VB_BL_NBR` · Execution hierarchy: default (Override)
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

#### VSSL_BL_ITEMS.L_DCLTN_DCLTN_NBR · KEY-LISTVAL

- Level: Item · Owner: `VSSL_BL_ITEMS.L_DCLTN_DCLTN_NBR` · Execution hierarchy: default (Override)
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

#### VSSL_BL_ITEMS.L_DCLTN_DCLTN_DT · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `VSSL_BL_ITEMS.L_DCLTN_DCLTN_DT` · Execution hierarchy: default (Override)
- Lines: 14 total / 12 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: HIJDATE.VALID_HIJ_DATE

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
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

#### VSSL_BL_ITEMS.L_DCLTN_DCLTN_STA_CD · KEY-LISTVAL

- Level: Item · Owner: `VSSL_BL_ITEMS.L_DCLTN_DCLTN_STA_CD` · Execution hierarchy: default (Override)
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

#### VSSL_BL_ITEMS.L_DCLTN_ST_DCLTN_STA_DESC · KEY-LISTVAL

- Level: Item · Owner: `VSSL_BL_ITEMS.L_DCLTN_ST_DCLTN_STA_DESC` · Execution hierarchy: default (Override)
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

#### VSSL_BL_ITEMS.ITEM_SEQ · KEY-LISTVAL

- Level: Item · Owner: `VSSL_BL_ITEMS.ITEM_SEQ` · Execution hierarchy: default (Override)
- Lines: 38 total / 35 active (non-blank, non-comment)
- Built-ins: GET_BLOCK_PROPERTY, GET_ITEM_PROPERTY, GET_RECORD_PROPERTY, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CALL_BL_ITEMS_LOV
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
	call_bl_items_lov;
END;
```

#### VSSL_BL_ITEMS.ITEM_SEQ · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `VSSL_BL_ITEMS.ITEM_SEQ` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 52 total / 40 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): DISP_ITEM_DATA
- Library / DB package calls: INTRFACE.MAKE_BLOCK_FULL_OPERATION, INTRFACE.MAKE_BLOCK_QUERY_ONLY, INTRFACE.MAKE_FIELD_ENTRABLE, STR.DISPARBMSG

```plsql
BEGIN
		IF :VSSL_BL_ITEMS.BL_SEQ IS NOT NULL
		THEN
			IF :VSSL_BL_ITEMS.L_VB_BL_STG_CD < 4 												 					-- BL NOT IN REVIEW STATUS
			THEN
				--STR.DISPALERT ('حالة البوليصة ليست معروضة ولا مقبولة بالمانفيست لذا لا يمكن التعامل معها حاليا..راجع قسم المانفست', 'ERROR');
				STR.DISPARBMSG(18,218,'ERROR');
				INTRFACE.MAKE_BLOCK_QUERY_ONLY('BL_ITEM_ENTRIES');
		    		INTRFACE.Make_Field_Entrable('ENTRD_QTY',FALSE);
		    		INTRFACE.Make_Field_Entrable('ENTRD_WT',FALSE);

				RAISE FORM_TRIGGER_FAILURE;
			ELSIF :VSSL_BL_ITEMS.L_DCLTN_DCLTN_NBR is NULL          		-- BL NOT ATTACHED TO dcltn
			THEN
				--STR.DISPALERT ('لا يمكن التعامل مع البوليصة قبل ربطها على بيان صادر..راجع قسم الصادر', 'ERROR');
				STR.DISPARBMSG(18,995,'ERROR');

				INTRFACE.MAKE_BLOCK_QUERY_ONLY('BL_ITEM_ENTRIES');
		    		INTRFACE.Make_Field_Entrable('ENTRD_QTY',FALSE);
		    		INTRFACE.Make_Field_Entrable('ENTRD_WT',FALSE);

				RAISE FORM_TRIGGER_FAILURE;
			ELSIF  	 (:VSSL_BL_ITEMS.L_DCLTN_DCLTN_STA_CD NOT IN (2,6) AND :L_VB_DCLTN_ISN IS NOT NULL AND :VSSL_BL_ITEMS.MFST_TYPE  <> 6 )
					OR (:VSSL_BL_ITEMS.L_DCLTN_DCLTN_STA_CD NOT IN (2,3,4) AND :L_VB_STATS_DCLTN_ISN IS NOT NULL AND :VSSL_BL_ITEMS.MFST_TYPE  <> 6 )
			THEN
				--STR.DISPALERT ('لايمكن التعامل مع البوليصة بينما مرتبطه على بيان صادر في حالة لا تسمح بتعديل الكميات..راجع قسم الصادر', 'ERROR');
				STR.DISPARBMSG(18,996,'ERROR');
				INTRFACE.MAKE_BLOCK_QUERY_ONLY('BL_ITEM_ENTRIES');
		    		INTRFACE.Make_Field_Entrable('ENTRD_QTY',FALSE);
		    		INTRFACE.Make_Field_Entrable('ENTRD_WT',FALSE);

				RAISE FORM_TRIGGER_FAILURE;
			ELSIF  	:VSSL_BL_ITEMS.PRINT_CNT < 1 	-- DCLTN NOT IN PRINTED
			THEN
				--STR.DISPALERT ('لايمكن التعامل مع البوليصة قبل طباعة بيان الصادر..راجع قسم الصادر', 'ERROR');
				STR.DISPARBMSG(18,997,'ERROR');
				INTRFACE.MAKE_BLOCK_QUERY_ONLY('BL_ITEM_ENTRIES');
		    		INTRFACE.Make_Field_Entrable('ENTRD_QTY',FALSE);
		    		INTRFACE.Make_Field_Entrable('ENTRD_WT',FALSE);

				RAISE FORM_TRIGGER_FAILURE;

			ELSE
				INTRFACE.MAKE_BLOCK_FULL_OPERATION('BL_ITEM_ENTRIES',TRUE,TRUE,TRUE);
		    		INTRFACE.Make_Field_Entrable('ENTRD_QTY',TRUE);
		    		INTRFACE.Make_Field_Entrable('ENTRD_WT',TRUE);

			END IF;
		END IF;

	disp_item_data;
END;
```

#### VSSL_BL_ITEMS.BLI_LOV_BUT · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `VSSL_BL_ITEMS.BLI_LOV_BUT` · Execution hierarchy: default (Override)
- Lines: 8 total / 5 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
NULL;

BEGIN
 go_item('VSSL_BL_ITEMS.ITEM_SEQ');
 do_key('List_values');

END;
```

#### VSSL_BL_ITEMS.ITEM_GDS_DESC · KEY-LISTVAL

- Level: Item · Owner: `VSSL_BL_ITEMS.ITEM_GDS_DESC` · Execution hierarchy: default (Override)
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

#### VSSL_BL_ITEMS.L_VB_STATS_DCLTN_ISN · KEY-LISTVAL

- Level: Item · Owner: `VSSL_BL_ITEMS.L_VB_STATS_DCLTN_ISN` · Execution hierarchy: default (Override)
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

#### VSSL_BL_ITEMS.L_VB_DCLTN_ISN · KEY-LISTVAL

- Level: Item · Owner: `VSSL_BL_ITEMS.L_VB_DCLTN_ISN` · Execution hierarchy: default (Override)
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

#### VSSL_BL_ITEMS.GDS_TYPE_CD · KEY-LISTVAL

- Level: Item · Owner: `VSSL_BL_ITEMS.GDS_TYPE_CD` · Execution hierarchy: default (Override)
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

#### VSSL_BL_ITEMS.L_SGT_GDS_TYPE_DESC · KEY-LISTVAL

- Level: Item · Owner: `VSSL_BL_ITEMS.L_SGT_GDS_TYPE_DESC` · Execution hierarchy: default (Override)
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

#### VSSL_BL_ITEMS.ITEM_MARK · KEY-LISTVAL

- Level: Item · Owner: `VSSL_BL_ITEMS.ITEM_MARK` · Execution hierarchy: default (Override)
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

#### VSSL_BL_ITEMS.L_VC_CNTNR_MRK · KEY-LISTVAL

- Level: Item · Owner: `VSSL_BL_ITEMS.L_VC_CNTNR_MRK` · Execution hierarchy: default (Override)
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

#### VSSL_BL_ITEMS.L_CNTT_CNTNR_TYPE · KEY-LISTVAL

- Level: Item · Owner: `VSSL_BL_ITEMS.L_CNTT_CNTNR_TYPE` · Execution hierarchy: default (Override)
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

#### VSSL_BL_ITEMS.L_VC_CNTNR_TYPE_CD · KEY-LISTVAL

- Level: Item · Owner: `VSSL_BL_ITEMS.L_VC_CNTNR_TYPE_CD` · Execution hierarchy: default (Override)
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

#### VSSL_BL_ITEMS.ACTL_QTY · KEY-LISTVAL

- Level: Item · Owner: `VSSL_BL_ITEMS.ACTL_QTY` · Execution hierarchy: default (Override)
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

#### VSSL_BL_ITEMS.L_PT_PKG_TYPE_DESC · KEY-LISTVAL

- Level: Item · Owner: `VSSL_BL_ITEMS.L_PT_PKG_TYPE_DESC` · Execution hierarchy: default (Override)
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

#### VSSL_BL_ITEMS.ACTL_WGT · KEY-LISTVAL

- Level: Item · Owner: `VSSL_BL_ITEMS.ACTL_WGT` · Execution hierarchy: default (Override)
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

#### VSSL_BL_ITEMS.PKG_TYPE_CD · KEY-LISTVAL

- Level: Item · Owner: `VSSL_BL_ITEMS.PKG_TYPE_CD` · Execution hierarchy: default (Override)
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

#### BL_ITEM_ENTRIES.ENTRY_DT · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BL_ITEM_ENTRIES.ENTRY_DT` · Execution hierarchy: default (Override)
- Lines: 14 total / 12 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: HIJDATE.VALID_HIJ_DATE

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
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

#### BL_ITEM_ENTRIES.ENTRY_TYPE_CD · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BL_ITEM_ENTRIES.ENTRY_TYPE_CD` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 14 total / 12 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: INTRFACE.MAKE_FIELD_ENTRABLE

```plsql
BEGIN

	IF :ENTRY_TYPE_CD = 1
	THEN
		:ENTRD_QTY := :REST_QTY;
		:ENTRD_WT := :REST_WT;
		INTRFACE.MAKE_FIELD_ENTRABLE('ENTRD_QTY',FALSE);
		INTRFACE.MAKE_FIELD_ENTRABLE('ENTRD_WT',FALSE);
	ELSE
		INTRFACE.MAKE_FIELD_ENTRABLE('ENTRD_QTY',TRUE);
		INTRFACE.MAKE_FIELD_ENTRABLE('ENTRD_WT',TRUE);
	END IF;

END;
```

#### BL_ITEM_ENTRIES.ENTRY_SEQ · KEY-LISTVAL

- Level: Item · Owner: `BL_ITEM_ENTRIES.ENTRY_SEQ` · Execution hierarchy: default (Override)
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

#### BL_ITEM_ENTRIES.ENTRD_QTY · KEY-LISTVAL

- Level: Item · Owner: `BL_ITEM_ENTRIES.ENTRD_QTY` · Execution hierarchy: default (Override)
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

#### BL_ITEM_ENTRIES.ENTRD_QTY · WHEN-NEW-ITEM-INSTANCE

- Level: Item · Owner: `BL_ITEM_ENTRIES.ENTRD_QTY` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 21 total / 16 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN

:global.last_qty := NVL(:entrd_qty,0);

select NVL(:entrd_qty,0)
into :global.last_qty
from BL_ITEM_ENTRIES
WHERE PORT_CD = :VSSL_BL_ITEMS.PORT_CD
AND MFST_TYPE = :VSSL_BL_ITEMS.MFST_TYPE
AND MFST_NBR = :VSSL_BL_ITEMS.MFST_NBR
AND MFST_DT = :VSSL_BL_ITEMS.MFST_DT
AND BL_SEQ = :VSSL_BL_ITEMS.BL_SEQ
AND ITEM_SEQ = :VSSL_BL_ITEMS.ITEM_SEQ
AND ENTRY_DT = :BL_ITEM_ENTRIES.ENTRY_DT
AND ENTRY_SEQ = :BL_ITEM_ENTRIES.ENTRY_SEQ;


EXCEPTION
 WHEN NO_DATA_FOUND THEN NULL;

END;
```

#### BL_ITEM_ENTRIES.ENTRD_QTY · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BL_ITEM_ENTRIES.ENTRD_QTY` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 31 total / 21 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: INTRFACE.MAKE_FIELD_ENTRABLE, STR.DISPARBMSG

```plsql
BEGIN
IF :ENTRD_QTY > :VSSL_BL_ITEMS.REST_QTY+:global.last_qty
THEN
	--MESSAGE('الكمية المدخلة يجب ألا تزيد عن الكمية الإجمالية للصنف');
	--MESSAGE('الكمية المدخلة يجب ألا تزيد عن الكمية الإجمالية للصنف');
	STR.DISPARBMSG(18,211,'ERROR');

	RAISE FORM_TRIGGER_FAILURE;
ELSIF :ENTRD_QTY <=0
THEN
	--MESSAGE('الكمية المدخلة يجب أن تزيد عن صفر');
	--MESSAGE('الكمية المدخلة يجب أن تزيد عن صفر');
	STR.DISPARBMSG(18,212,'ERROR');
	RAISE FORM_TRIGGER_FAILURE;
ELSIF :ENTRD_QTY = :VSSL_BL_ITEMS.REST_QTY
THEN
	:ENTRD_WT := :VSSL_BL_ITEMS.REST_WT;
	INTRFACE.MAKE_FIELD_ENTRABLE('ENTRD_WT',FALSE);
ELSE
--INTRFACE.MAKE_FIELD_ENTRABLE('ENTRD_QTY',TRUE);
	INTRFACE.MAKE_FIELD_ENTRABLE('ENTRD_WT',TRUE);

END IF;

IF :ENTRD_QTY < :VSSL_BL_ITEMS.ACTL_QTY
THEN
	:entry_type_cd := 2;
END IF;


END;
```

#### BL_ITEM_ENTRIES.ENTRD_WT · KEY-LISTVAL

- Level: Item · Owner: `BL_ITEM_ENTRIES.ENTRD_WT` · Execution hierarchy: default (Override)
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

#### BL_ITEM_ENTRIES.ENTRD_WT · WHEN-NEW-ITEM-INSTANCE

- Level: Item · Owner: `BL_ITEM_ENTRIES.ENTRD_WT` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 3 total / 3 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
:global.last_wt := NVL(:entrd_wt,0);
END;
```

#### BL_ITEM_ENTRIES.ENTRD_WT · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BL_ITEM_ENTRIES.ENTRD_WT` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 23 total / 17 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: INTRFACE.MAKE_FIELD_ENTRABLE, STR.DISPARBMSG

```plsql
BEGIN
IF :ENTRD_WT > :VSSL_BL_ITEMS.REST_WT+:global.last_wt
THEN
	--MESSAGE('الوزن المدخل يجب الا يزيد عن الوزن الإجمالي للصنف');
	--MESSAGE('الوزن المدخل يجب الا يزيد عن الوزن الإجمالي للصنف');
	STR.DISPARBMSG(18,213,'ERROR');
	RAISE FORM_TRIGGER_FAILURE;
ELSIF :ENTRD_WT <=0 AND :PARAMETER.P_CLASS_CD <> 19
THEN
	--MESSAGE('الوزن المدخل يجب أن يزيد عن صفر');
	--MESSAGE('الوزن المدخل يجب أن يزيد عن صفر');
	STR.DISPARBMSG(18,214,'ERROR');
	RAISE FORM_TRIGGER_FAILURE;

ELSIF :ENTRD_WT = :VSSL_BL_ITEMS.REST_WT
THEN
	:ENTRD_QTY := :VSSL_BL_ITEMS.REST_QTY;
	INTRFACE.MAKE_FIELD_ENTRABLE('ENTRD_QTY',FALSE);
ELSE
	INTRFACE.MAKE_FIELD_ENTRABLE('ENTRD_QTY',TRUE);
	--INTRFACE.MAKE_FIELD_ENTRABLE('ENTRD_WT',TRUE);
END IF;
END;
```

#### BL_ITEM_ENTRIES.ENTRY_RMRKS · KEY-LISTVAL

- Level: Item · Owner: `BL_ITEM_ENTRIES.ENTRY_RMRKS` · Execution hierarchy: default (Override)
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

#### BL_ITEM_ENTRIES.BL_SEQ · KEY-LISTVAL

- Level: Item · Owner: `BL_ITEM_ENTRIES.BL_SEQ` · Execution hierarchy: default (Override)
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

#### BL_ITEM_ENTRIES.PORT_CD · KEY-LISTVAL

- Level: Item · Owner: `BL_ITEM_ENTRIES.PORT_CD` · Execution hierarchy: default (Override)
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

#### BL_ITEM_ENTRIES.MFST_NBR · KEY-LISTVAL

- Level: Item · Owner: `BL_ITEM_ENTRIES.MFST_NBR` · Execution hierarchy: default (Override)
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

#### BL_ITEM_ENTRIES.MFST_TYPE · KEY-LISTVAL

- Level: Item · Owner: `BL_ITEM_ENTRIES.MFST_TYPE` · Execution hierarchy: default (Override)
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

#### BL_ITEM_ENTRIES.MFST_TYPE2 · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `BL_ITEM_ENTRIES.MFST_TYPE2` · Execution hierarchy: default (Override)
- Lines: 6 total / 4 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGLY$WHEN_BUTTON_PRESSED */
/* Replicate default menu functionality */
BEGIN
  go_item('BL_ITEM_ENTRIES.MFST_TYPE');
  do_key('List_values');
END;
```

#### BL_ITEM_ENTRIES.ITEM_SEQ · KEY-LISTVAL

- Level: Item · Owner: `BL_ITEM_ENTRIES.ITEM_SEQ` · Execution hierarchy: default (Override)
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

Triggers of this level without code in the XML (164):

| Block | Trigger | Count | Source status | Owners |
|---|---|---|---|---|
| TITLE | KEY-LISTVAL | 5 | OLB code (1 lines): `NULL;` | TITLE.CGSO$CHAR_ARB_ED, TITLE.CGSO$CHAR_ARB_DO_ENB_Y, TITLE.CGSO$CHAR_ARB_MLINE, TITLE.CGSO$CHAR_ARB, TITLE.CGSO$CHAR_ARB_DO |
| EDI_MSG | WHEN-BUTTON-PRESSED | 1 | OLB code (1 lines): `EDI_MSG_LOV;` | EDI_MSG.EDI_MSG_LOVE_BUT |
| LSIDE | WHEN-MOUSE-ENTER | 50 | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | LSIDE.FN1 … LSIDE.FN26 |
| LSIDE | WHEN-MOUSE-LEAVE | 50 | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | LSIDE.FN1 … LSIDE.FN26 |
| LSIDE | WHEN-MOUSE-CLICK | 50 | OLB code (1 lines): `MOUSE_CLICK;` | LSIDE.FN1 … LSIDE.FN26 |
| TOOLBAR | WHEN-BUTTON-PRESSED | 1 | OLB code (4 lines): `do_key('clear_BLOCK');` | TOOLBAR.CLEAR_ALL |
| TOOLBAR | WHEN-BUTTON-PRESSED | 1 | OLB code (26 lines): `SET_ITEM_PROPERTY('SAVE',VISIBLE,PROPERTY_FALSE);` | TOOLBAR.ENTER |
| TOOLBAR | WHEN-BUTTON-PRESSED | 1 | OLB code (1 lines): `do_key('Execute_query');` | TOOLBAR.EXECUTE |
| TOOLBAR | WHEN-BUTTON-PRESSED | 1 | OLB code (1 lines): `do_key('Delete_record');` | TOOLBAR.REMOVE |
| TOOLBAR | WHEN-BUTTON-PRESSED | 1 | OLB code (1 lines): `do_key('LIST_VALUES');` | TOOLBAR.LIST_VALUE |
| TOOLBAR | WHEN-BUTTON-PRESSED | 1 | OLB code (10 lines): `DECLARE` | TOOLBAR.HELP |
| TOOLBAR | WHEN-BUTTON-PRESSED | 1 | OLB code (1 lines): `do_key('Previous_Record');` | TOOLBAR.FIRST_REC |
| TOOLBAR | WHEN-BUTTON-PRESSED | 1 | OLB code (1 lines): `do_key('Scroll_Up');` | TOOLBAR.PAGE_UP |

## 7. LOVs & Record Groups

| LOV | Title | Record group | Return items (column → item) | Attached to items | Validate from list | Auto-display |
|---|---|---|---|---|---|---|
| CGDV$BL_ITEM_ENTRIES_MFST_TYPE | Valid values for نوع المانفيست | CGDV$MFST_TYPES | RV_LOW_VALUE → BL_ITEM_ENTRIES.MFST_TYPE | BL_ITEM_ENTRIES.MFST_TYPE | not in XML (item property `ValidateFromList` absent → default/OLB) | default/OLB |
| CGFK$VSSL_BL_ITEMS_PORT_CD | Valid values for رمـــز الجمــــــرك | CGFK$VSSL_BL_ITEMS_PORT_CD | L_VM_SHIP_CD → VSSL_BL_ITEMS.L_VM_SHIP_CD; L_VB_BL_STG_CD → VSSL_BL_ITEMS.L_VB_BL_STG_CD; PORT_CD → VSSL_BL_ITEMS.PORT_CD; L_SDP_PORT_NAME → VSSL_BL_ITEMS.L_SDP_PORT_NAME | VSSL_BL_ITEMS.PORT_CD | not in XML (item property `ValidateFromList` absent → default/OLB) | default/OLB |

### 7.1 Record groups

#### CGDV$MFST_TYPES
- Type: Query · Attached to LOV: yes · Comment: CGDV.D.MFST_TYPES.L
- Columns: RV_LOW_VALUE (1)

```sql
SELECT  substr(RV_LOW_VALUE,1,1)  RV_LOW_VALUE
FROM    CG_REF_CODES
WHERE   RV_DOMAIN = 'MFST_TYPES'
ORDER BY  RV_LOW_VALUE
```


#### CGFK$VSSL_BL_ITEMS_PORT_CD
- Type: Query · Attached to LOV: yes
- Columns: L_VM_SHIP_CD Number(10), L_VB_BL_STG_CD Number(1), PORT_CD Number(3), L_SDP_PORT_NAME (40)

```sql
SELECT L_VM.SHIP_CD  L_VM_SHIP_CD  /* CG$FK */
      ,L_VB.BL_STG_CD  L_VB_BL_STG_CD
      ,L_VB.PORT_CD  PORT_CD
      ,L_SDP.PORT_NAME  L_SDP_PORT_NAME
      ,L_VB.MFST_TYPE  MFST_TYPE
      ,L_VB.MFST_NBR  MFST_NBR
      ,L_VB.MFST_DT  MFST_DT
      ,L_SHP.VSSL_ARBC_NAME  L_SHP_VSSL_ARBC_NAME
      ,L_VB.BL_SEQ  BL_SEQ
      ,L_VB.BL_NBR  L_VB_BL_NBR
      ,L_VB.STATS_DCLTN_ISN  L_VB_STATS_DCLTN_ISN
      ,L_VB.DCLTN_ISN  L_VB_DCLTN_ISN
FROM   VSSL_BLS L_VB
      ,VSSL_MFSTS L_VM
      ,SD_PORTS L_SDP
      ,SHIPS L_SHP
WHERE  L_VM.MFST_DT = L_VB.MFST_DT
AND    L_VM.PORT_CD = L_VB.PORT_CD
AND    L_VM.MFST_TYPE = L_VB.MFST_TYPE
AND    L_VM.MFST_NBR = L_VB.MFST_NBR
AND    L_SDP.PORT_CD = L_VM.PORT_CD
AND    L_SHP.PORT_CD = L_VM.PORT_CD
AND    L_SHP.SHIP_CD = L_VM.SHIP_CD
```



## 8. Canvases & Windows

| Canvas | Type | Window | Size (W×H) | Viewport | Tab pages | Items shown | Subclassed from |
|---|---|---|---|---|---|---|---|
| LSIDE | Content (default) / OLB | default/OLB | – | – | – | 0: – | CIC_OLB.olb:LSIDE |
| EDI_MSG | Content (default) / OLB | default/OLB | – | – | – | 0: – | CIC_OLB.olb:EDI_MSG |
| TITLE | Content (default) / OLB | default/OLB | – | – | – | 0: – | CIC_OLB.olb:TITLE |
| TOOLBAR | Content (default) / OLB | default/OLB | – | – | – | 0: – | CIC_OLB.olb:TOOLBAR |
| CG$PAGE_1 | Content (default) / OLB | CGSO$WINDOW_1 | 8400×5600 | 0×5600 | – | 37: PORT_CD, PORT_CD2, L_SDP_PORT_NAME, MFST_TYPE, MFST_NBR, MF_LOV_BUT, MFST_DT, L_SHP_VSSL_ARBC_NAME, BL_SEQ, BL_LOV_BUT, L_VB_BL_NBR, L_DCLTN_DCLTN_NBR, L_DCLTN_DCLTN_DT, L_DCLTN_DCLTN_STA_CD, L_DCLTN_ST_DCLTN_STA_DESC, ITEM_SEQ, BLI_LOV_BUT, ITEM_GDS_DESC, GDS_TYPE_CD, L_SGT_GDS_TYPE_DESC, ITEM_MARK, CNTNR_SEQ, L_VC_CNTNR_MRK, L_CNTT_CNTNR_TYPE, ACTL_QTY, L_PT_PKG_TYPE_DESC, ACTL_WGT, TOT_ENTRD_QTY, REST_QTY, TOT_ENTRD_WT, REST_WT, ENTRY_DT, ENTRY_LOC_CD, ENTRY_TYPE_CD, ENTRD_QTY, ENTRD_WT, ENTRY_RMRKS | cic_olb.olb:CGSO$CANVAS |

| Window | Modal | Title | Size | Subclassed from |
|---|---|---|---|---|
| CGSO$WINDOW_1 | default/OLB | بسم الله الرحمن الرحيم | default/OLB | cic_olb.olb:CGSO$WINDOW_1 |

Graphics objects on canvases (boilerplate, from XML):

| Canvas | Name | Type | Subclassed from |
|---|---|---|---|
| LSIDE | LINE617 | not in XML (OLB sub-object) | – |
| TITLE | RECT9 | not in XML (OLB sub-object) | – |
| TITLE | RECT10 | not in XML (OLB sub-object) | – |
| CG$PAGE_1 | CG_BOILERPLATE_GROUP | Group | – |
| CG$PAGE_1 | CG_RECT_1 | not in XML (OLB sub-object) | CIC_OLB.olb:CG_RECT |
| CG$PAGE_1 | CG_LINE_1 | Line | – |
| CG$PAGE_1 | CG_LINE_2 | Line | – |
| CG$PAGE_1 | CG_RECT_2 | not in XML (OLB sub-object) | CIC_OLB.olb:CG_RECT |


## 9. Program Units

| # | Name | Type | Lines (total / active) | Called by | Uses built-ins | Calls (form PUs) | Library / DB calls |
|---|---|---|---|---|---|---|---|
| 1 | CHECK_TIMEOUT | Function | 34 / 10 | not referenced in XML code | TEXT_IO | – | NIB.CHECK_TIMEOUT |
| 2 | MOUSE_CLICK | Procedure | 10 / 7 | not referenced in XML code | COPY, GO_ITEM, NAME_IN, SET_ITEM_PROPERTY | EXECUTE_FUNCTION | – |
| 3 | TOGGEL_WND | Procedure | 27 / 5 | not referenced in XML code | – | – | NIB.TOGGEL_WND |
| 4 | PRINT_REPORT | Procedure | 121 / 14 | not referenced in XML code | – | – | NIB.PRINT_REPORT |
| 5 | EXECUTE_FUNCTION | Procedure | 160 / 144 | PU MOUSE_CLICK, TOOLBAR.KEY-NEXT-ITEM | ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DEFAULT_VALUE, DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, ID_NULL, NAME_IN, SET_VIEW_PROPERTY, RAISE FORM_TRIGGER_FAILURE | EXEC_FUNS | ADJ_PRN.ADJ_REPORT_PRINTER, REP.RUN_PRODUCT, STR.DISPALERT, TMPLT.FUN_ITEMS |
| 6 | TERMINATE_FUN | Procedure | 17 / 7 | BL_ITEM_ENTRIES.WHEN-NEW-RECORD-INSTANCE, PU SADR_INI | – | – | NIB.TERMINATE_FUN |
| 7 | CHECK_EDI_MSG_LOV | Function | 26 / 9 | not referenced in XML code | – | – | NIB.CHECK_EDI_MSG_LOV |
| 8 | CHECK_EDI_MSG_TIMER | Function | 26 / 9 | not referenced in XML code | – | – | NIB.CHECK_EDI_MSG_TIMER |
| 9 | CHECK_EDI_ROLE_ID | Function | 42 / 9 | not referenced in XML code | – | – | NIB.CHECK_EDI_ROLE_ID |
| 10 | EDI_MSG_LOV | Procedure | 40 / 8 | not referenced in XML code | – | – | NIB.EDI_MSG_LOV |
| 11 | FOR_EDI_MSG | Procedure | 26 / 5 | not referenced in XML code | – | – | NIB.FOR_EDI_MSG |
| 12 | RETURN_MSG | Procedure | 19 / 6 | not referenced in XML code | – | – | NIB.RETURN_MSG |
| 13 | TURN_MSG | Procedure | 19 / 6 | not referenced in XML code | – | – | NIB.TURN_MSG |
| 14 | WHEN_TIMER_EXPIRED_MSG | Procedure | 32 / 8 | not referenced in XML code | – | – | NIB.WHEN_TIMER_EXPIRED_MSG |
| 15 | CG$WHEN_NEW_FORM_INSTANCE | Procedure | 23 / 14 | FORM.KEY-CLRFRM, FORM.WHEN-NEW-FORM-INSTANCE | – | CGBS$SET_QUERY_MODE, CGDV$POPULATE_DYNAMIC_LISTS | CGBS$.SET_RELATIONS, CGTE$OTHER_EXCEPTIONS |
| 16 | CGDV$POPULATE_DYNAMIC_LISTS | Procedure | 34 / 29 | PU CG$WHEN_NEW_FORM_INSTANCE | CREATE_GROUP_FROM_QUERY, DELETE_GROUP, POPULATE_GROUP, POPULATE_LIST | – | – |
| 17 | CGFK$QRY_VSSL_BL_ITEMS_VBI_VC_ | Procedure | 40 / 38 | VSSL_BL_ITEMS.POST-QUERY | – | – | L_CNTT.CNTNR_TYPE_CD, L_VC.CNTNR_TYPE_CD |
| 18 | CGFK$CHK_VSSL_BL_ITEMS_VBI_VC_ | Procedure | 40 / 38 | VSSL_BL_ITEMS.MFST_NBR.WHEN-VALIDATE-ITEM, VSSL_BL_ITEMS.MFST_TYPE.WHEN-VALIDATE-ITEM, VSSL_BL_ITEMS.PORT_CD.WHEN-VALIDATE-ITEM | – | – | L_CNTT.CNTNR_TYPE_CD, L_VC.CNTNR_TYPE_CD |
| 19 | CG$SPSS3120_GLOBALS | Package Spec | 4 / 3 | VSSL_BL_ITEMS.POST-QUERY, VSSL_BL_ITEMS.PRE-QUERY | – | – | – |
| 20 | CGFK$QRY_VSSL_BL_ITEMS_VBI_VB_ | Procedure | 58 / 56 | VSSL_BL_ITEMS.POST-QUERY | – | – | L_VM.SHIP_CD |
| 21 | CGFK$CHK_VSSL_BL_ITEMS_VBI_VB_ | Procedure | 58 / 56 | VSSL_BL_ITEMS.BL_SEQ.WHEN-VALIDATE-ITEM, VSSL_BL_ITEMS.MFST_NBR.WHEN-VALIDATE-ITEM, VSSL_BL_ITEMS.MFST_TYPE.WHEN-VALIDATE-ITEM, VSSL_BL_ITEMS.PORT_CD.WHEN-VALIDATE-ITEM | – | – | L_VM.SHIP_CD |
| 22 | CGFK$QRY_VSSL_BL_ITEMS_VBI_SGT | Procedure | 25 / 23 | VSSL_BL_ITEMS.POST-QUERY | – | – | – |
| 23 | CGFK$CHK_VSSL_BL_ITEMS_VBI_SGT | Procedure | 25 / 23 | not referenced in XML code | – | – | – |
| 24 | CGFK$QRY_VSSL_BL_ITEMS_VBI_PT_ | Procedure | 22 / 20 | VSSL_BL_ITEMS.POST-QUERY | – | – | – |
| 25 | CGFK$CHK_VSSL_BL_ITEMS_VBI_PT_ | Procedure | 22 / 20 | not referenced in XML code | – | – | – |
| 26 | CGFK$CHK_BL_ITEM_ENTRIES_BIN_V | Procedure | 32 / 30 | not referenced in XML code | – | – | CG$DUMMY |
| 27 | CGUV$CHK_BIN_PK | Procedure | 37 / 34 | not referenced in XML code | – | – | CG$DUMMY |
| 28 | CGTE$CHECK_CONSTRAINT_VIO | Function | 63 / 55 | BL_ITEM_ENTRIES.ON-ERROR, VSSL_BL_ITEMS.ON-ERROR | – | – | CGTE$STRIP_CONSTRAINT, CGTE$STRIP_FIRST_ERROR, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH |
| 29 | CGBS$TOGGLE | Procedure | 24 / 15 | FORM.KEY-MENU | – | CGBS$MESSAGE_QUERY_MODE, CGBS$SET_QUERY_MODE | CGBS$.COORD_VISIBLE_BLKS, CGBS$.SET_RELATIONS |
| 30 | CGBS$SET_QUERY_MODE | Procedure | 7 / 5 | PU CG$WHEN_NEW_FORM_INSTANCE, PU CGBS$TOGGLE | – | – | – |
| 31 | CGBS$MESSAGE_QUERY_MODE | Procedure | 11 / 9 | PU CGBS$TOGGLE | – | – | DES$FORM_ERRORS.PUSH |
| 32 | SADR_INI | Procedure | 95 / 60 | BL_ITEM_ENTRIES.POST-INSERT | FORMS_DDL | TERMINATE_FUN | ACTIVITY.ADD_ACTIVITY, EDI_TRG.DATABASE_XML_CREATE, GNRL.GET_CUSTOMS_SETTING, LIB_USR.PRTL_NEBRAS_SERVICES.BL_PARTS_APPLIED |
| 33 | EXEC_FUNS | Procedure | 20 / 16 | PU EXECUTE_FUNCTION | – | CALL_ENTRD_ITEMS_LOV, ENTR_ALL_BL_ITEMS | – |
| 34 | ENTR_ALL_BL_ITEMS | Procedure | 79 / 60 | PU EXEC_FUNS | DO_KEY, EXECUTE_QUERY, GO_BLOCK, COMMIT (DB), RAISE FORM_TRIGGER_FAILURE | – | ACTIVITY.ADD_ACTIVITY, HIJDATE.CUR_HIJ_DATE, STR.DISPARBMSG |
| 35 | DSP_QTYS | Procedure | 17 / 14 | BL_ITEM_ENTRIES.POST-DELETE, BL_ITEM_ENTRIES.POST-INSERT, BL_ITEM_ENTRIES.POST-UPDATE, VSSL_BL_ITEMS.WHEN-NEW-RECORD-INSTANCE | – | – | – |
| 36 | DISP_ITEM_DATA | Procedure | 55 / 44 | PU CALL_BL_ITEMS_LOV, VSSL_BL_ITEMS.ITEM_SEQ.WHEN-VALIDATE-ITEM | RAISE FORM_TRIGGER_FAILURE | – | STR.DISPARBMSG, VBI.PKG_TYPE_CD, VC.CNTNR_TYPE_CD |
| 37 | DISP_BL_DATA | Procedure | 51 / 43 | PU CALL_MFST_BLS_LOV, VSSL_BL_ITEMS.BL_SEQ.WHEN-VALIDATE-ITEM | RAISE FORM_TRIGGER_FAILURE | – | CG_REF_CODES.RV_DOMAIN, CG_REF_CODES.RV_LOW_VALUE, DCLTN_STATUS.DCLTN_STA_CD, DCLTN_STATUS.DCLTN_TYPE_CD, STR.DISPARBMSG |
| 38 | CHK_DCLTN_ATTCH | Function | 25 / 20 | not referenced in XML code | – | – | – |
| 39 | CALL_MFSTS_LOV | Procedure | 36 / 29 | VSSL_BL_ITEMS.MFST_NBR.KEY-LISTVAL, VSSL_BL_ITEMS.MFST_NBR.WHEN-VALIDATE-ITEM | ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, ID_NULL, RAISE FORM_TRIGGER_FAILURE | – | STR.DISPALERT |
| 40 | CALL_MFST_BLS_LOV | Procedure | 39 / 32 | VSSL_BL_ITEMS.BL_SEQ.KEY-LISTVAL | ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, ID_NULL, RAISE FORM_TRIGGER_FAILURE | DISP_BL_DATA | STR.DISPALERT |
| 41 | CALL_ENTRD_ITEMS_LOV | Procedure | 51 / 43 | PU EXEC_FUNS | ADD_PARAMETER, CALL_FORM, CLEAR_BLOCK, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, EXECUTE_QUERY, GET_PARAMETER_LIST, GO_BLOCK, ID_NULL, RAISE FORM_TRIGGER_FAILURE | – | STR.DISPALERT |
| 42 | CALL_BL_ITEMS_LOV | Procedure | 45 / 39 | VSSL_BL_ITEMS.ITEM_SEQ.KEY-LISTVAL | ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, ID_NULL, RAISE FORM_TRIGGER_FAILURE | DISP_ITEM_DATA | STR.DISPALERT |
| 43 | ADJ_FUNS | Procedure | 4 / 4 | FORM.KEY-F9, TOOLBAR.FUN_BUT.WHEN-MOUSE-DOWN | – | – | – |

### PU CHECK_TIMEOUT (Function, 34 lines)

```plsql
/* Formatted on 14/05/2026 03:56:14 ? (QP5 v5.287) */
FUNCTION CHECK_TIMEOUT
   RETURN BOOLEAN
IS
   HFILE        TEXT_IO.FILE_TYPE;
   V_FILENAME   VARCHAR2 (2000);
   V_RETURN     BOOLEAN;
BEGIN
   /*BEGIN
    SELECT VAR_VALUE
    INTO V_FILENAME
    FROM SC_PORT_SETTING
    WHERE PORT_CD = :PARAMETER.P_CURR_PORT_CD -- NALSALEH CENTRALIZED PROJECT
    AND SYSOBJ_ID = 999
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
     RETURN(TRUE);*/



   V_RETURN := NIB.CHECK_TIMEOUT;
   RETURN V_RETURN;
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

### PU TOGGEL_WND (Procedure, 27 lines)

```plsql
/* Formatted on 14/05/2026 03:58:00 ? (QP5 v5.287) */
PROCEDURE TOGGEL_WND
IS
BEGIN
   /*DECLARE
    RET   PLS_INTEGER;
    WND   PLS_INTEGER;
    WND_TXT VARCHAR2(100);
   BEGIN
    WND_TXT := GET_WINDOW_PROPERTY('CGSO$WINDOW_1', WINDOW_HANDLE);
    WND     := TO_NUMBER(WND_TXT);
    RET     := SEC_DLL.ToggleWndCaption(WND);
   END;*/

   /*

     DECLARE
    RET   PLS_INTEGER;
    WND   PLS_INTEGER;
   BEGIN
    WND     := WIN_API_UTILITY.GET_ACTIVE_WINDOW();
    RET     := SEC_DLL.ToggleWndCaption(WND);
   END;
   */

   NIB.TOGGEL_WND;
END;
```

### PU PRINT_REPORT (Procedure, 121 lines)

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
/*
	cursor c_modudle_parameter(p_mid 	NUMBER)
	is select VAR_NAME ,VAR_VALUE
	from sc_port_setting
	where PORT_CD = :PARAMETER.P_CURR_PORT_CD
	AND	sysobj_id = p_mid;
*/
	BEGIN
/*	  IF FN IS NOT NULL THEN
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
										rep.Run_Product(REPORTS,V_CALLED_FORM,SYNCHRONOUS,BATCH,FILESYSTEM,pl_id,NULL);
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
										rep.Run_Product(REPORTS,V_CALLED_FORM,SYNCHRONOUS,RUNTIME,FILESYSTEM,pl_id,NULL);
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
	  END IF;*/

	  NIB.PRINT_REPORT(FN,PL_ID,V_REP_FRM_FLG,V_REP_PRNT_FLG);
	END PRINT_REPORT;
```

### PU EXECUTE_FUNCTION (Procedure, 160 lines)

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
	where PORT_CD = :PARAMETER.P_CURR_PORT_CD -- NALSALEH CENTRALIZED PROJECT
	AND sysobj_id = p_mid;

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

### PU TERMINATE_FUN (Procedure, 17 lines)

```plsql
/* Formatted on 14/05/2026 03:57:49 ? (QP5 v5.287) */
PROCEDURE TERMINATE_FUN
IS
   PL_ID     PARAMLIST;
   PL_NAME   VARCHAR2 (100) := 'TMPLT_MOD_CALL';
BEGIN
   /* pl_id := Get_Parameter_List(pl_name);
   IF NOT Id_Null(pl_id) THEN
      Destroy_Parameter_List(pl_id);
   END IF;
   -- BY SHERIFT @29/01/2007
     ISSUE_ROLLBACK(null);
  -- ROLLBACK;
   --
   RAISE FORM_TRIGGER_FAILURE;*/
   NIB.TERMINATE_FUN;
END;
```

### PU CHECK_EDI_MSG_LOV (Function, 26 lines)

```plsql
/* Formatted on 14/05/2026 03:54:50 ? (QP5 v5.287) */
FUNCTION CHECK_EDI_MSG_LOV
   RETURN BOOLEAN
IS
   V_COUNT    NUMBER;
   V_RETURN   BOOLEAN;
BEGIN
   /*
     SELECT COUNT(*) INTO V_COUNT
    FROM SC_PORT_SETTING
    WHERE PORT_CD = :PARAMETER.P_CURR_PORT_CD -- NALSALEH CENTRALIZED PROJECT
    AND SYSOBJ_ID = 30
    AND VAR_NAME   = 'EDIMSG1220_LOV'
    AND VAR_VALUE > 0
    ;

  IF V_COUNT > 0 THEN
   RETURN(TRUE);
  ELSE
   RETURN(FALSE);
  END IF;
   */

   V_RETURN := NIB.CHECK_EDI_MSG_LOV;
   RETURN V_RETURN;
END;
```

### PU CHECK_EDI_MSG_TIMER (Function, 26 lines)

```plsql
/* Formatted on 14/05/2026 03:55:00 ? (QP5 v5.287) */
FUNCTION CHECK_EDI_MSG_TIMER
   RETURN BOOLEAN
IS
   V_COUNT    NUMBER;
   V_RETURN   BOOLEAN;
BEGIN
   /*  SELECT COUNT(*) INTO V_COUNT
     FROM SC_PORT_SETTING
     WHERE PORT_CD = :PARAMETER.P_CURR_PORT_CD -- NALSALEH CENTRALIZED PROJECT
     AND SYSOBJ_ID = 30
     AND VAR_NAME   = 'EDI_MSG_TIMERS'
     AND VAR_VALUE > 0
     ;

   IF V_COUNT > 0 THEN
    RETURN(TRUE);
   ELSE
    RETURN(FALSE);
   END IF; */



   V_RETURN := NIB.CHECK_EDI_MSG_TIMER;
   RETURN V_RETURN;
END;
```

### PU CHECK_EDI_ROLE_ID (Function, 42 lines)

```plsql
/* Formatted on 14/05/2026 03:55:11 ? (QP5 v5.287) */
FUNCTION CHECK_EDI_ROLE_ID (V_PORT_CD NUMBER, V_USER_ID VARCHAR2)
   RETURN BOOLEAN
IS
   V_ROLE_ID   VARCHAR2 (30);
   V_RETURN    BOOLEAN;
BEGIN
   /*BEGIN
     SELECT UR.ROLE_ID INTO V_ROLE_ID
     FROM SC_USER_ROLES UR
     WHERE  UR.USER_ID  = V_USER_ID
     AND  UR.PORT_CD   = V_PORT_CD
     AND   UR.UR_ACTIVE  = 1
     AND  UR.ROLE_ID   = 'EDIMSG_ALL'
    UNION
     SELECT  GR.ROLE_ID
     FROM   SC_GROUP_ROLES GR, SC_USER_GROUPS UG
     WHERE   UG.PORT_CD   = V_PORT_CD
     AND   UG.USER_ID   = V_USER_ID
     AND   GR.ROLE_ID   = 'EDIMSG_ALL'
     AND   GR.GROUP_ID   = UG.GROUP_ID
     AND   GR.GR_ACTIVE  = 1
    MINUS
     SELECT ROLE_ID  FROM SC_USER_EXCLUDED_ROLES UER
     WHERE  UER.USER_ID = V_USER_ID
     AND   UER.PORT_CD = V_PORT_CD
     AND   UER.ROLE_ID = 'EDIMSG_ALL'
     AND   UER.UER_ACTIVE =1
     ;

      EXCEPTION WHEN NO_DATA_FOUND THEN RETURN(FALSE);
   END;
     IF V_ROLE_ID = 'EDIMSG_ALL' THEN
      RETURN(TRUE);
     ELSE
      RETURN(FALSE);
     END IF; */


   V_RETURN := NIB.CHECK_EDI_ROLE_ID (V_PORT_CD, V_USER_ID);
   RETURN V_RETURN;
END;
```

### PU EDI_MSG_LOV (Procedure, 40 lines)

```plsql
/* Formatted on 14/05/2026 03:56:27 ? (QP5 v5.287) */
PROCEDURE EDI_MSG_LOV
IS
   pl_id     ParamList;
   pl_name   VARCHAR2 (100) := 'EDI_MSG_PARAM';
   RET       NUMBER;
BEGIN
   /* pl_id := Get_Parameter_List(pl_name);
    IF Id_Null(pl_id) THEN
      pl_id := Create_Parameter_List(pl_name);
      IF Id_Null(pl_id) THEN
        ret := Str.Dispalert('Error creating parameter list '||pl_name, 'SYSTEM_ERROR');
        RAISE Form_Trigger_Failure;
      END IF;

    Add_Parameter(pl_id, 'WINDOW_TITLE', TEXT_PARAMETER, 'EDI MESSAGES');
    Add_Parameter(pl_id, 'ROW_COUNT'  , TEXT_PARAMETER,12);
    Add_Parameter(pl_id, 'P_USER_NAME' , TEXT_PARAMETER, :PARAMETER.P_USER_NAME);
    Add_Parameter(pl_id, 'P_JOB_ID'   , TEXT_PARAMETER, :PARAMETER.P_JOB_ID);
    Add_Parameter(pl_id, 'P_CLASS_CD'  , TEXT_PARAMETER, :PARAMETER.P_CLASS_CD);
    Add_Parameter(pl_id, 'P_USER_TYPE' , TEXT_PARAMETER, :PARAMETER.P_USER_TYPE);
    Add_Parameter(pl_id, 'P_USER_ID'   , TEXT_PARAMETER, :PARAMETER.P_USER_ID);

    CALL_FORM('EDIMSG1220.fmx',
               no_hide,
               no_replace,
               no_query_only,
               pl_id);


    Destroy_Parameter_List(pl_id);
    ELSE
      ret := Str.DispAlert('Parameter list '||pl_name||' already EXISTS!','INFORMATION');
      RAISE Form_Trigger_Failure;
    END IF;*/



   NIB.EDI_MSG_LOV;
END;
```

### PU FOR_EDI_MSG (Procedure, 26 lines)

```plsql
/* Formatted on 14/05/2026 03:56:47 ? (QP5 v5.287) */
PROCEDURE FOR_EDI_MSG (MSG_COUNT OUT NUMBER)
IS
BEGIN
   /* ----OLD STATEMENT------
    select count(*) into msg_count
    from  MSG_HDRS mh
    where msg_for_user.is_msg_for_usr(mh.MSG_ID,:parameter.p_user_id,:parameter.p_class_cd,:parameter.p_user_type) = 1
    AND  MSG_DIRECTION = 1
    ;
    */
   /*
   SELECT COUNT(*)
   into   msg_count
   FROM  (
         SELECT
         FROM   MSG_HDRS mh
         WHERE  port_cd = :PARAMETER.P_CURR_PORT_CD -- NALSALEH CENTRALIZED PROJECT
         and (MSG_DIRECTION = 1 AND  MH.MSG_STAT =1)  OR  (MSG_DIRECTION = 1 AND  MH.MSG_STAT =2)
       ) MSG_DATA
   WHERE lib_usr.msg_for_user.is_msg_for_usr(MSG_DATA.MSG_ID,:parameter.p_user_id,:parameter.p_class_cd,:parameter.p_user_type) = 1;

 */

   NIB.FOR_EDI_MSG (MSG_COUNT);
END;
```

### PU RETURN_MSG (Procedure, 19 lines)

```plsql
/* Formatted on 14/05/2026 03:57:34 ? (QP5 v5.287) */
PROCEDURE RETURN_MSG
IS
   TIM   TIMER;
BEGIN
   /* if Id_Null(Find_Timer('RETURN')) then

 --Stop the Turn timer
       if not Id_Null(Find_Timer('TURN')) then
          Delete_Timer('TURN');
       end if;

       Tim := Create_Timer('RETURN', 10, REPEAT);
    end if;*/



   NIB.RETURN_MSG;
END;
```

### PU TURN_MSG (Procedure, 19 lines)

```plsql
/* Formatted on 14/05/2026 03:58:25 ? (QP5 v5.287) */
PROCEDURE TURN_MSG
IS
   TIM   TIMER;
BEGIN
   /*  if Id_Null(Find_Timer('TURN')) then

  --Stop the Return timer
        if not Id_Null(Find_Timer('RETURN')) then
           Delete_Timer('RETURN');
        end if;
        Synchronize;
     Set_View_Property('EDI_MSG', VISIBLE, PROPERTY_TRUE);
        tim := Create_Timer('TURN', 10, REPEAT);
     end if;
    */

   NIB.TURN_MSG;
END;
```

### PU WHEN_TIMER_EXPIRED_MSG (Procedure, 32 lines)

```plsql
PROCEDURE WHEN_TIMER_EXPIRED_MSG
IS
   TIMER_EXPIRED   VARCHAR2 (30);
   TIM             TIMER;
   DUMMY           VARCHAR2 (32);
BEGIN
   /*  Timer_Expired := Get_Application_Property(TIMER_NAME);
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
    END IF;*/

   NIB.WHEN_TIMER_EXPIRED_MSG;
END;
```

### PU CG$WHEN_NEW_FORM_INSTANCE (Procedure, 23 lines)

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

### PU CGDV$POPULATE_DYNAMIC_LISTS (Procedure, 34 lines)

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
    'WHERE  RV_DOMAIN = ''MFST_TYPES'' '||
    'ORDER BY  2');
  temp := populate_group(rg_id);
  populate_list('VSSL_BL_ITEMS.MFST_TYPE', rg_id);
  delete_group(rg_id);

  rg_id := create_group_from_query('CGDV$DLRG',
    'SELECT RV_MEANING, RV_LOW_VALUE '||
    'FROM   CG_REF_CODES '||
    'WHERE  RV_DOMAIN = ''BL_ITEM_ENTRY_LOC'' '||
    'ORDER BY  2');
  temp := populate_group(rg_id);
  populate_list('BL_ITEM_ENTRIES.ENTRY_LOC_CD', rg_id);
  delete_group(rg_id);

  rg_id := create_group_from_query('CGDV$DLRG',
    'SELECT RV_MEANING, RV_LOW_VALUE '||
    'FROM   CG_REF_CODES '||
    'WHERE  RV_DOMAIN = ''ENTRY_TYPES'' '||
    'ORDER BY  2');
  temp := populate_group(rg_id);
  populate_list('BL_ITEM_ENTRIES.ENTRY_TYPE_CD', rg_id);
  delete_group(rg_id);

END;
```

### PU CGFK$QRY_VSSL_BL_ITEMS_VBI_VC_ (Procedure, 40 lines)

```plsql
/* CGFK$QRY_VSSL_BL_ITEMS_VBI_VC_ */
PROCEDURE CGFK$QRY_VSSL_BL_ITEMS_VBI_VC_(
   P_L_CNTT_CNTNR_TYPE  IN OUT VARCHAR2      /* Value in Item :VSSL_BL_ITEMS.L_CNTT_CNTNR_TYPE.  */
  ,P_L_VC_CNTNR_TYPE_CD IN OUT NUMBER        /* Value in Item :VSSL_BL_ITEMS.L_VC_CNTNR_TYPE_CD. */
  ,P_L_VC_CNTNR_MRK     IN OUT VARCHAR2      /* Value in Item :VSSL_BL_ITEMS.L_VC_CNTNR_MRK.     */
  ,P_CNTNR_SEQ          IN     NUMBER        /* Value in Item :VSSL_BL_ITEMS.CNTNR_SEQ.          */
  ,P_MFST_DT            IN     DATE          /* Value in Item :VSSL_BL_ITEMS.MFST_DT.            */
  ,P_MFST_TYPE          IN     NUMBER        /* Value in Item :VSSL_BL_ITEMS.MFST_TYPE.          */
  ,P_MFST_NBR           IN     NUMBER        /* Value in Item :VSSL_BL_ITEMS.MFST_NBR.           */
  ,P_PORT_CD            IN     NUMBER  ) IS  /* Value in Item :VSSL_BL_ITEMS.PORT_CD.            */
/* Query foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT L_VC.CNTNR_MRK
            ,L_VC.CNTNR_TYPE_CD
            ,L_CNTT.CNTNR_TYPE
      FROM   VSSL_CNTNRS L_VC
            ,CNTNR_TYPES L_CNTT
      WHERE  L_VC.PORT_CD = P_PORT_CD
      AND    L_VC.MFST_NBR = P_MFST_NBR
      AND    L_VC.MFST_TYPE = P_MFST_TYPE
      AND    L_VC.MFST_DT = P_MFST_DT
      AND    (L_VC.CNTNR_SEQ = P_CNTNR_SEQ OR
             (L_VC.CNTNR_SEQ IS NULL AND
              P_CNTNR_SEQ IS NULL ))
      AND    L_CNTT.CNTNR_TYPE_CD (+) = L_VC.CNTNR_TYPE_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_L_VC_CNTNR_MRK
          , P_L_VC_CNTNR_TYPE_CD
          , P_L_CNTT_CNTNR_TYPE;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGFK$CHK_VSSL_BL_ITEMS_VBI_VC_ (Procedure, 40 lines)

```plsql
/* CGFK$CHK_VSSL_BL_ITEMS_VBI_VC_ */
PROCEDURE CGFK$CHK_VSSL_BL_ITEMS_VBI_VC_(
   P_L_CNTT_CNTNR_TYPE  IN OUT VARCHAR2      /* Value in Item :VSSL_BL_ITEMS.L_CNTT_CNTNR_TYPE.  */
  ,P_L_VC_CNTNR_TYPE_CD IN OUT NUMBER        /* Value in Item :VSSL_BL_ITEMS.L_VC_CNTNR_TYPE_CD. */
  ,P_L_VC_CNTNR_MRK     IN OUT VARCHAR2      /* Value in Item :VSSL_BL_ITEMS.L_VC_CNTNR_MRK.     */
  ,P_CNTNR_SEQ          IN     NUMBER        /* Value in Item :VSSL_BL_ITEMS.CNTNR_SEQ.          */
  ,P_MFST_DT            IN     DATE          /* Value in Item :VSSL_BL_ITEMS.MFST_DT.            */
  ,P_MFST_TYPE          IN     NUMBER        /* Value in Item :VSSL_BL_ITEMS.MFST_TYPE.          */
  ,P_MFST_NBR           IN     NUMBER        /* Value in Item :VSSL_BL_ITEMS.MFST_NBR.           */
  ,P_PORT_CD            IN     NUMBER  ) IS  /* Value in Item :VSSL_BL_ITEMS.PORT_CD.            */
/* Validate foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT L_VC.CNTNR_MRK
            ,L_VC.CNTNR_TYPE_CD
            ,L_CNTT.CNTNR_TYPE
      FROM   VSSL_CNTNRS L_VC
            ,CNTNR_TYPES L_CNTT
      WHERE  L_VC.PORT_CD = P_PORT_CD
      AND    L_VC.MFST_NBR = P_MFST_NBR
      AND    L_VC.MFST_TYPE = P_MFST_TYPE
      AND    L_VC.MFST_DT = P_MFST_DT
      AND    (L_VC.CNTNR_SEQ = P_CNTNR_SEQ OR
             (L_VC.CNTNR_SEQ IS NULL AND
              P_CNTNR_SEQ IS NULL ))
      AND    L_CNTT.CNTNR_TYPE_CD (+) = L_VC.CNTNR_TYPE_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_L_VC_CNTNR_MRK
          , P_L_VC_CNTNR_TYPE_CD
          , P_L_CNTT_CNTNR_TYPE;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CG$SPSS3120_GLOBALS (Package Spec, 4 lines)

```plsql
/* CG$SPSS3120_GLOBALS */
PACKAGE CG$SPSS3120_GLOBALS IS
VSSL_BL_ITEMS_WHERE VARCHAR2(2000) := 'first_time'; /* Block default where clause */
END;
```

### PU CGFK$QRY_VSSL_BL_ITEMS_VBI_VB_ (Procedure, 58 lines)

```plsql
/* CGFK$QRY_VSSL_BL_ITEMS_VBI_VB_ */
PROCEDURE CGFK$QRY_VSSL_BL_ITEMS_VBI_VB_(
   P_L_SHP_VSSL_ARBC_NAME IN OUT VARCHAR2      /* Value in Item :VSSL_BL_ITEMS.L_SHP_VSSL_ARBC_NAME. */
  ,P_L_SDP_PORT_NAME      IN OUT VARCHAR2      /* Value in Item :VSSL_BL_ITEMS.L_SDP_PORT_NAME.      */
  ,P_L_VM_SHIP_CD         IN OUT NUMBER        /* Value in Item :VSSL_BL_ITEMS.L_VM_SHIP_CD.         */
  ,P_L_VB_DCLTN_ISN       IN OUT NUMBER        /* Value in Item :VSSL_BL_ITEMS.L_VB_DCLTN_ISN.       */
  ,P_L_VB_STATS_DCLTN_ISN IN OUT NUMBER        /* Value in Item :VSSL_BL_ITEMS.L_VB_STATS_DCLTN_ISN. */
  ,P_L_VB_BL_NBR          IN OUT VARCHAR2      /* Value in Item :VSSL_BL_ITEMS.L_VB_BL_NBR.          */
  ,P_L_VB_BL_STG_CD       IN OUT NUMBER        /* Value in Item :VSSL_BL_ITEMS.L_VB_BL_STG_CD.       */
  ,P_PORT_CD              IN     NUMBER        /* Value in Item :VSSL_BL_ITEMS.PORT_CD.              */
  ,P_BL_SEQ               IN     NUMBER        /* Value in Item :VSSL_BL_ITEMS.BL_SEQ.               */
  ,P_MFST_DT              IN     DATE          /* Value in Item :VSSL_BL_ITEMS.MFST_DT.              */
  ,P_MFST_NBR             IN     NUMBER        /* Value in Item :VSSL_BL_ITEMS.MFST_NBR.             */
  ,P_MFST_TYPE            IN     NUMBER  ) IS  /* Value in Item :VSSL_BL_ITEMS.MFST_TYPE.            */
/* Query foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT L_VB.BL_STG_CD
            ,L_VB.BL_NBR
            ,L_VB.STATS_DCLTN_ISN
            ,L_VB.DCLTN_ISN
            ,L_VM.SHIP_CD
            ,L_SDP.PORT_NAME
            ,L_SHP.VSSL_ARBC_NAME
      FROM   VSSL_BLS L_VB
            ,VSSL_MFSTS L_VM
            ,SD_PORTS L_SDP
            ,SHIPS L_SHP
      WHERE  L_VB.MFST_TYPE = P_MFST_TYPE
      AND    L_VB.MFST_NBR = P_MFST_NBR
      AND    L_VB.MFST_DT = P_MFST_DT
      AND    L_VB.BL_SEQ = P_BL_SEQ
      AND    L_VB.PORT_CD = P_PORT_CD
      AND    L_VM.MFST_DT = L_VB.MFST_DT
      AND    L_VM.PORT_CD = L_VB.PORT_CD
      AND    L_VM.MFST_TYPE = L_VB.MFST_TYPE
      AND    L_VM.MFST_NBR = L_VB.MFST_NBR
      AND    L_SDP.PORT_CD = L_VM.PORT_CD
      AND    L_SHP.PORT_CD = L_VM.PORT_CD
      AND    L_SHP.SHIP_CD = L_VM.SHIP_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_L_VB_BL_STG_CD
          , P_L_VB_BL_NBR
          , P_L_VB_STATS_DCLTN_ISN
          , P_L_VB_DCLTN_ISN
          , P_L_VM_SHIP_CD
          , P_L_SDP_PORT_NAME
          , P_L_SHP_VSSL_ARBC_NAME;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGFK$CHK_VSSL_BL_ITEMS_VBI_VB_ (Procedure, 58 lines)

```plsql
/* CGFK$CHK_VSSL_BL_ITEMS_VBI_VB_ */
PROCEDURE CGFK$CHK_VSSL_BL_ITEMS_VBI_VB_(
   P_L_SHP_VSSL_ARBC_NAME IN OUT VARCHAR2      /* Value in Item :VSSL_BL_ITEMS.L_SHP_VSSL_ARBC_NAME. */
  ,P_L_SDP_PORT_NAME      IN OUT VARCHAR2      /* Value in Item :VSSL_BL_ITEMS.L_SDP_PORT_NAME.      */
  ,P_L_VM_SHIP_CD         IN OUT NUMBER        /* Value in Item :VSSL_BL_ITEMS.L_VM_SHIP_CD.         */
  ,P_L_VB_DCLTN_ISN       IN OUT NUMBER        /* Value in Item :VSSL_BL_ITEMS.L_VB_DCLTN_ISN.       */
  ,P_L_VB_STATS_DCLTN_ISN IN OUT NUMBER        /* Value in Item :VSSL_BL_ITEMS.L_VB_STATS_DCLTN_ISN. */
  ,P_L_VB_BL_NBR          IN OUT VARCHAR2      /* Value in Item :VSSL_BL_ITEMS.L_VB_BL_NBR.          */
  ,P_L_VB_BL_STG_CD       IN OUT NUMBER        /* Value in Item :VSSL_BL_ITEMS.L_VB_BL_STG_CD.       */
  ,P_PORT_CD              IN     NUMBER        /* Value in Item :VSSL_BL_ITEMS.PORT_CD.              */
  ,P_BL_SEQ               IN     NUMBER        /* Value in Item :VSSL_BL_ITEMS.BL_SEQ.               */
  ,P_MFST_DT              IN     DATE          /* Value in Item :VSSL_BL_ITEMS.MFST_DT.              */
  ,P_MFST_NBR             IN     NUMBER        /* Value in Item :VSSL_BL_ITEMS.MFST_NBR.             */
  ,P_MFST_TYPE            IN     NUMBER  ) IS  /* Value in Item :VSSL_BL_ITEMS.MFST_TYPE.            */
/* Validate foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT L_VB.BL_STG_CD
            ,L_VB.BL_NBR
            ,L_VB.STATS_DCLTN_ISN
            ,L_VB.DCLTN_ISN
            ,L_VM.SHIP_CD
            ,L_SDP.PORT_NAME
            ,L_SHP.VSSL_ARBC_NAME
      FROM   VSSL_BLS L_VB
            ,VSSL_MFSTS L_VM
            ,SD_PORTS L_SDP
            ,SHIPS L_SHP
      WHERE  L_VB.MFST_TYPE = P_MFST_TYPE
      AND    L_VB.MFST_NBR = P_MFST_NBR
      AND    L_VB.MFST_DT = P_MFST_DT
      AND    L_VB.BL_SEQ = P_BL_SEQ
      AND    L_VB.PORT_CD = P_PORT_CD
      AND    L_VM.MFST_DT = L_VB.MFST_DT
      AND    L_VM.PORT_CD = L_VB.PORT_CD
      AND    L_VM.MFST_TYPE = L_VB.MFST_TYPE
      AND    L_VM.MFST_NBR = L_VB.MFST_NBR
      AND    L_SDP.PORT_CD = L_VM.PORT_CD
      AND    L_SHP.PORT_CD = L_VM.PORT_CD
      AND    L_SHP.SHIP_CD = L_VM.SHIP_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_L_VB_BL_STG_CD
          , P_L_VB_BL_NBR
          , P_L_VB_STATS_DCLTN_ISN
          , P_L_VB_DCLTN_ISN
          , P_L_VM_SHIP_CD
          , P_L_SDP_PORT_NAME
          , P_L_SHP_VSSL_ARBC_NAME;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGFK$QRY_VSSL_BL_ITEMS_VBI_SGT (Procedure, 25 lines)

```plsql
/* CGFK$QRY_VSSL_BL_ITEMS_VBI_SGT */
PROCEDURE CGFK$QRY_VSSL_BL_ITEMS_VBI_SGT(
   P_L_SGT_GDS_TYPE_DESC IN OUT VARCHAR2      /* Value in Item :VSSL_BL_ITEMS.L_SGT_GDS_TYPE_DESC. */
  ,P_L_SGT_MARK_REQ      IN OUT NUMBER        /* Value in Item :VSSL_BL_ITEMS.L_SGT_MARK_REQ.      */
  ,P_GDS_TYPE_CD         IN     NUMBER  ) IS  /* Value in Item :VSSL_BL_ITEMS.GDS_TYPE_CD.         */
/* Query foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT L_SGT.MARK_REQ
            ,L_SGT.GDS_TYPE_DESC
      FROM   SEA_GOODS_TYPES L_SGT
      WHERE  L_SGT.GDS_TYPE_CD = P_GDS_TYPE_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_L_SGT_MARK_REQ
          , P_L_SGT_GDS_TYPE_DESC;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGFK$CHK_VSSL_BL_ITEMS_VBI_SGT (Procedure, 25 lines)

```plsql
/* CGFK$CHK_VSSL_BL_ITEMS_VBI_SGT */
PROCEDURE CGFK$CHK_VSSL_BL_ITEMS_VBI_SGT(
   P_L_SGT_GDS_TYPE_DESC IN OUT VARCHAR2      /* Value in Item :VSSL_BL_ITEMS.L_SGT_GDS_TYPE_DESC. */
  ,P_L_SGT_MARK_REQ      IN OUT NUMBER        /* Value in Item :VSSL_BL_ITEMS.L_SGT_MARK_REQ.      */
  ,P_GDS_TYPE_CD         IN     NUMBER  ) IS  /* Value in Item :VSSL_BL_ITEMS.GDS_TYPE_CD.         */
/* Validate foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT L_SGT.MARK_REQ
            ,L_SGT.GDS_TYPE_DESC
      FROM   SEA_GOODS_TYPES L_SGT
      WHERE  L_SGT.GDS_TYPE_CD = P_GDS_TYPE_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_L_SGT_MARK_REQ
          , P_L_SGT_GDS_TYPE_DESC;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGFK$QRY_VSSL_BL_ITEMS_VBI_PT_ (Procedure, 22 lines)

```plsql
/* CGFK$QRY_VSSL_BL_ITEMS_VBI_PT_ */
PROCEDURE CGFK$QRY_VSSL_BL_ITEMS_VBI_PT_(
   P_L_PT_PKG_TYPE_DESC IN OUT VARCHAR2      /* Value in Item :VSSL_BL_ITEMS.L_PT_PKG_TYPE_DESC. */
  ,P_PKG_TYPE_CD        IN     NUMBER  ) IS  /* Value in Item :VSSL_BL_ITEMS.PKG_TYPE_CD.        */
/* Query foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT L_PT.PKG_TYPE_DESC
      FROM   PKG_TYPES L_PT
      WHERE  L_PT.PKG_TYPE_CD = P_PKG_TYPE_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_L_PT_PKG_TYPE_DESC;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGFK$CHK_VSSL_BL_ITEMS_VBI_PT_ (Procedure, 22 lines)

```plsql
/* CGFK$CHK_VSSL_BL_ITEMS_VBI_PT_ */
PROCEDURE CGFK$CHK_VSSL_BL_ITEMS_VBI_PT_(
   P_L_PT_PKG_TYPE_DESC IN OUT VARCHAR2      /* Value in Item :VSSL_BL_ITEMS.L_PT_PKG_TYPE_DESC. */
  ,P_PKG_TYPE_CD        IN     NUMBER  ) IS  /* Value in Item :VSSL_BL_ITEMS.PKG_TYPE_CD.        */
/* Validate foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT L_PT.PKG_TYPE_DESC
      FROM   PKG_TYPES L_PT
      WHERE  L_PT.PKG_TYPE_CD = P_PKG_TYPE_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_L_PT_PKG_TYPE_DESC;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGFK$CHK_BL_ITEM_ENTRIES_BIN_V (Procedure, 32 lines)

```plsql
/* CGFK$CHK_BL_ITEM_ENTRIES_BIN_V */
PROCEDURE CGFK$CHK_BL_ITEM_ENTRIES_BIN_V(
   P_BL_SEQ    IN NUMBER      /* Value in Item :BL_ITEM_ENTRIES.BL_SEQ.    */
  ,P_ITEM_SEQ  IN NUMBER      /* Value in Item :BL_ITEM_ENTRIES.ITEM_SEQ.  */
  ,P_MFST_TYPE IN NUMBER      /* Value in Item :BL_ITEM_ENTRIES.MFST_TYPE. */
  ,P_MFST_DT   IN DATE        /* Value in Item :BL_ITEM_ENTRIES.MFST_DT.   */
  ,P_MFST_NBR  IN NUMBER      /* Value in Item :BL_ITEM_ENTRIES.MFST_NBR.  */
  ,P_PORT_CD   IN NUMBER) IS  /* Value in Item :BL_ITEM_ENTRIES.PORT_CD.   */
/* Validate foreign key value/query lookup data. */
  CG$DUMMY VARCHAR2(1);
BEGIN
  DECLARE
    CURSOR C IS
      SELECT  '1'
      FROM   VSSL_BL_ITEMS
      WHERE  PORT_CD = P_PORT_CD
      AND    MFST_NBR = P_MFST_NBR
      AND    MFST_DT = P_MFST_DT
      AND    MFST_TYPE = P_MFST_TYPE
      AND    ITEM_SEQ = P_ITEM_SEQ
      AND    BL_SEQ = P_BL_SEQ;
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

### PU CGUV$CHK_BIN_PK (Procedure, 37 lines)

```plsql
/* CGUV$CHK_BIN_PK */
PROCEDURE CGUV$CHK_BIN_PK(
   P_ENTRY_DT  IN DATE        /* Item value */
  ,P_ITEM_SEQ  IN NUMBER      /* Item value */
  ,P_MFST_TYPE IN NUMBER      /* Item value */
  ,P_MFST_DT   IN DATE        /* Item value */
  ,P_MFST_NBR  IN NUMBER      /* Item value */
  ,P_PORT_CD   IN NUMBER      /* Item value */
  ,P_BL_SEQ    IN NUMBER      /* Item value */
  ,P_ENTRY_SEQ IN NUMBER) IS  /* Item value */
/* Check uniqueness against primary/unique constraint        */
/* Note : NO_DATA_FOUND exception handled by calling trigger */
  CG$DUMMY VARCHAR2(1);
BEGIN
    DECLARE
      CURSOR C IS
        SELECT  '1'
        FROM    BL_ITEM_ENTRIES
        WHERE   ENTRY_SEQ = P_ENTRY_SEQ
        AND     BL_SEQ = P_BL_SEQ
        AND     PORT_CD = P_PORT_CD
        AND     MFST_NBR = P_MFST_NBR
        AND     MFST_DT = P_MFST_DT
        AND     MFST_TYPE = P_MFST_TYPE
        AND     ITEM_SEQ = P_ITEM_SEQ
        AND     ENTRY_DT = P_ENTRY_DT;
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

### PU CGTE$CHECK_CONSTRAINT_VIO (Function, 63 lines)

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
    IF (constraint_name = 'VBI_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'مسلسل الصنــــف,مسلسـل بوليصــة,رمـــز ا' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'PT_PK') THEN
      Des$Form_errors.PUSH('هل السجل مدخل مسبقاً - أعد إدخال سجل جديد', 'E', 'OFG', 0);
    ELSIF (constraint_name = 'VB_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'مسلسل البوليصة,رمز الجمرك,رقم المانفيست,' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'VB_BL_NBR_UK') THEN
      Des$Form_errors.PUSH('لا يمكن تكرار الرقم الأصلي للبوليصة على نفس المانفيست', 'E', 'OFG', 0);
    ELSIF (constraint_name = 'SVM_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'رمز الجمرك,رقم المانفيست,تاريخ المانفيست' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'VM_UK') THEN
      Des$Form_errors.PUSH('سبق تسجيل مانفيست لنفس الباخرة في نفس اليوم..تأكد من البيانات', 'E', 'OFG', 0);
    ELSIF (constraint_name = 'VM_ARVL_UK') THEN
      Des$Form_errors.PUSH('سبق تسجيل مانفيست لنفس الباخرة في نفس اليوم..تأكد من البيانات', 'E', 'OFG', 0);
    ELSIF (constraint_name = 'SDP_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'رمز الجمرك' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'SHP_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'رمز الجمرك التسجيل,رمز الباخرة' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'SHP_UK') THEN
      Des$Form_errors.PUSH('لا يمكن اضافة باخرة بنفس الاسم و الجنسية أكثر من مرة', 'E', 'OFG', 0);
    ELSIF (constraint_name = 'GT_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'رمز نوع البضاعة' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'SVC_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'رمز الجمرك التسجيل,نوع المانفيست,رقم الم' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'SVCNTNR_UK') THEN
      Des$Form_errors.PUSH('عفوا..سبق تسجيل نفس العلامة المميزة للحاوية على نفس المانفيست', 'E', 'OFG', 0);
    ELSIF (constraint_name = 'CNTT_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'رمز نوع الحاوية' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'BIN_PK') THEN
      Des$Form_errors.PUSH('يوجد سجل سابق بنفس البيانات الرئيسية', 'E', 'OFG', 0);
    ELSE
      Des$Form_errors.PUSH(P_SERVER_MSG, 'I', 'OFG', 0);
    END IF;
  ELSIF (P_SERVER_ERR = 2290) THEN
    Des$Form_errors.PUSH(P_SERVER_MSG, 'I', 'OFG', 0);
  END IF;
  RETURN( TRUE );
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

### PU SADR_INI (Procedure, 95 lines)

```plsql
PROCEDURE SADR_INI IS

v_port_type             NUMBER;
V_recp_flag             NUMBER;
V_DCLTN_ISN             NUMBER;
V_PORT_CD              NUMBER;
v_PORT_CNTRCTR_CD      NUMBER;
V_SEND_INI             NUMBER;
V_DCLTN_TYPE_CD        NUMBER;
v_msg_txt              VARCHAR2 (500);
p_out_msg              VARCHAR2 (500);
p_out_result           NUMBER;
V_CURR_port_cd         VARCHAR2(100):= gnrl.get_customs_setting ('PORT_CD', 999);
V_BL_QTY               NUMBER;
V_IN_QTY               NUMBER;
V_MFST_TYPE           NUMBER;
        V_MFST_NBR   NUMBER;
        V_MFST_DT    DATE;
        V_BL_SEQ     NUMBER;
        V_L    NUMBER;





BEGIN




     SELECT  recp_flag
         INTO V_recp_flag
           FROM declarations
       WHERE port_cd  =:VSSL_BL_ITEMS.PORT_CD
       AND dcltn_isn = :L_VB_DCLTN_ISN;






      IF V_recp_flag  = 1 THEN

             	SELECT DISTINCT PORT_CNTRCTR_CD
 INTO V_PORT_CNTRCTR_CD
	FROM  VSSL_BLS
	WHERE port_cd                       =:VSSL_BL_ITEMS.PORT_CD
      AND DCLTN_ISN                        = :L_VB_DCLTN_ISN;

         SELECT COUNT (*)
           INTO V_SEND_INI
           FROM MSG_HDRS
          WHERE     MSG_TYPE = 'DECINI'
                AND PORT_CD =:VSSL_BL_ITEMS.PORT_CD
                AND DCLTN_ISN = :L_VB_DCLTN_ISN
                AND PORT_CNTRCTR_CD = V_PORT_CNTRCTR_CD;



-----------------------------------------------------------


         IF V_SEND_INI = 0
         THEN
               IF   NVL (GNRL.GET_CUSTOMS_SETTING ('LINK_PC_IMPORT', 21), 0) <> 0

              AND LIB_USR.prtl_nebras_services.BL_PARTS_APPLIED(:VSSL_BL_ITEMS.PORT_CD, :L_VB_DCLTN_ISN)
             <> 0
             THEN

               EDI_TRG.DATABASE_XML_CREATE (2,
                                            'IDEC_MSG.DecIni',
                                            'DatabaseDecInspectIni',
                                            'DEC',
                                            'DECLARATIONS',
                                          :L_VB_DCLTN_ISN,
                                            'JAVA_P_user_id'
                                            );
	IF NOT ACTIVITY.ADD_ACTIVITY(21, 1, 166, :VSSL_BL_ITEMS.PORT_CD||'!'||:L_VB_DCLTN_ISN)	THEN
	TERMINATE_FUN;
	END IF;
           END IF;
        END IF;
      END IF;


FORMS_DDL('COMMIT');







END;
```

### PU EXEC_FUNS (Procedure, 20 lines)

```plsql
PROCEDURE exec_funs(f_code IN VARCHAR2) IS
BEGIN

	IF F_CODE = 'DSP_ITEM_ENTRS'
	THEN
		CALL_ENTRD_ITEMS_LOV(:VSSL_BL_ITEMS.ITEM_SEQ,NULL);
	ELSIF F_CODE = 'DSP_DT_ENTRS'
	THEN

		CALL_ENTRD_ITEMS_LOV(:VSSL_BL_ITEMS.ITEM_SEQ,:BL_ITEM_ENTRIES.ENTRY_DT);
	ELSIF F_CODE = 'DSP_BL_ENTRS'
	THEN
		CALL_ENTRD_ITEMS_LOV(NULL,NULL);
	ELSIF F_CODE = 'ENTR_ALL_BL_ITEMS'
	THEN
		ENTR_ALL_BL_ITEMS;

	END IF;

END;
```

### PU ENTR_ALL_BL_ITEMS (Procedure, 79 lines)

```plsql
PROCEDURE ENTR_ALL_BL_ITEMS IS
 ALERT_RET NUMBER;
 MESSAGE_LEVEL NUMBER;
 CURSOR BL_ITEMS_CURSOR IS
  SELECT * FROM VSSL_BL_ITEMS VBI
  WHERE PORT_CD = :VSSL_BL_ITEMS.PORT_CD AND
        MFST_TYPE = :VSSL_BL_ITEMS.MFST_TYPE AND
        MFST_NBR = :VSSL_BL_ITEMS.MFST_NBR AND
        MFST_DT = :VSSL_BL_ITEMS.MFST_DT AND
        BL_SEQ = :VSSL_BL_ITEMS.BL_SEQ AND
        NOT EXISTS(SELECT 1 FROM BL_ITEM_ENTRIES BIN
				WHERE VBI.PORT_CD = BIN.PORT_CD AND
        VBI.MFST_TYPE = BIN.MFST_TYPE AND
        VBI.MFST_NBR = BIN.MFST_NBR AND
        VBI.MFST_DT = BIN.MFST_DT AND
        VBI.BL_SEQ = BIN.BL_SEQ AND
        VBI.ITEM_SEQ = BIN.ITEM_SEQ);


 BL_ITEMS_CURSOR_RECORD BL_ITEMS_CURSOR%ROWTYPE;

 ENTRY_SEQ NUMBER;

TODAY DATE:= HIJDATE.Cur_Hij_Date;
BEGIN

 --ALERT_RET := STR.DISPALERT('سوف يتم إدخال جميع أصناف البوليصة آليا. إضغط نعم للاستمرار','USR_CONFIRM');

 ALERT_RET := STR.DISPARBMSG(18,209,'CONFIRM');

 IF ALERT_RET = ALERT_BUTTON1 THEN
  MESSAGE_LEVEL := :SYSTEM.MESSAGE_LEVEL;
  :SYSTEM.MESSAGE_LEVEL := 25;
  DO_KEY('COMMIT_FORM');
  :SYSTEM.MESSAGE_LEVEL := MESSAGE_LEVEL;

  OPEN BL_ITEMS_CURSOR;
  IF BL_ITEMS_CURSOR%ISOPEN THEN
   LOOP
    FETCH BL_ITEMS_CURSOR INTO BL_ITEMS_CURSOR_RECORD;
    EXIT WHEN BL_ITEMS_CURSOR%NOTFOUND OR BL_ITEMS_CURSOR%NOTFOUND IS NULL;


    ENTRY_SEQ := 1;
    INSERT INTO BL_ITEM_ENTRIES (PORT_CD,MFST_TYPE,MFST_NBR,MFST_DT,
                               BL_SEQ,ITEM_SEQ,ENTRY_DT,ENTRY_SEQ,ENTRY_TYPE_CD,
                               ENTRD_QTY,ENTRD_WT,ENTRY_LOC_CD,ENTRY_RMRKS)
     VALUES(BL_ITEMS_CURSOR_RECORD.PORT_CD,BL_ITEMS_CURSOR_RECORD.MFST_TYPE,
		BL_ITEMS_CURSOR_RECORD.MFST_NBR,BL_ITEMS_CURSOR_RECORD.MFST_DT,
     		BL_ITEMS_CURSOR_RECORD.BL_SEQ,BL_ITEMS_CURSOR_RECORD.ITEM_SEQ,
		TODAY,1,2,BL_ITEMS_CURSOR_RECORD.ACTL_QTY,BL_ITEMS_CURSOR_RECORD.ACTL_WGT,
      	3,'ادخال آلى لجميع طرود البوليصة');

-- Begin Added by A.Hassan 08-02-2005 to add activity in case of automatic entries registeration
	DECLARE
		actv_ret BOOLEAN;
		PKEY     VARCHAR2(100);
	BEGIN
		PKEY := :VSSL_BL_ITEMS.PORT_CD || '!' || :VSSL_BL_ITEMS.MFST_TYPE || '!' || :VSSL_BL_ITEMS.MFST_NBR || '!' || :VSSL_BL_ITEMS.MFST_DT || '!' || :VSSL_BL_ITEMS.bl_seq|| '!' || :VSSL_BL_ITEMS.item_seq|| '!' || :BL_ITEM_ENTRIES.ENTRY_DT|| '!' || :BL_ITEM_ENTRIES.ENTRY_SEQ;
		actv_ret := activity.ADD_ACTIVITY(18, 24,1, PKEY);
  		IF  actv_ret = FALSE THEN
      		RAISE form_trigger_failure;
  		END IF;
	END;
-- End Added by A.Hassan 08-02-2005 to add activity in case of automatic entries registeration


   END LOOP;
  END IF;
  :SYSTEM.MESSAGE_LEVEL := 25;
  COMMIT;
 END IF;
 :SYSTEM.MESSAGE_LEVEL := MESSAGE_LEVEL;


GO_BLOCK('BL_ITEM_ENTRIES');
EXECUTE_QUERY(NO_VALIDATE);

END;
```

### PU DSP_QTYS (Procedure, 17 lines)

```plsql
PROCEDURE dsp_qtys IS
BEGIN

	SELECT NVL(SUM(ENTRD_QTY),0),NVL(sum(ENTRD_WT),0)
	INTO :TOT_ENTRD_QTY,:TOT_ENTRD_WT
	FROM BL_ITEM_ENTRIES
	WHERE PORT_CD = :VSSL_BL_ITEMS.PORT_CD
	AND MFST_TYPE= :VSSL_BL_ITEMS.MFST_TYPE
	AND MFST_NBR= :VSSL_BL_ITEMS.MFST_NBR
	AND MFST_DT= :VSSL_BL_ITEMS.MFST_DT
	AND BL_SEQ= :VSSL_BL_ITEMS.BL_SEQ
	AND ITEM_SEQ= :VSSL_BL_ITEMS.ITEM_SEQ;

	:REST_QTY := :ACTL_QTY - :TOT_ENTRD_QTY;
	:REST_WT := :ACTL_WGT - :TOT_ENTRD_WT;

END;
```

### PU DISP_ITEM_DATA (Procedure, 55 lines)

```plsql
PROCEDURE disp_item_data IS

BEGIN
	SELECT VBI.ITEM_SEQ,VBI.ITEM_GDS_DESC,VBI.GDS_TYPE_CD,GT.GDS_TYPE_DESC,
		VBI.CNTNR_SEQ,VBI.ITEM_MARK,VBI.ACTL_QTY,PT.PKG_TYPE_DESC,VBI.ACTL_WGT

	INTO :VSSL_BL_ITEMS.ITEM_SEQ,:ITEM_GDS_DESC,:GDS_TYPE_CD,:L_SGT_GDS_TYPE_DESC,
		:CNTNR_SEQ,:ITEM_MARK,:ACTL_QTY,:L_PT_PKG_TYPE_DESC,:ACTL_WGT

	FROM VSSL_BL_ITEMS VBI,SEA_GOODS_TYPES GT,PKG_TYPES PT
	WHERE VBI.PORT_CD = :VSSL_BL_ITEMS.PORT_CD
	AND VBI.MFST_TYPE = :VSSL_BL_ITEMS.MFST_TYPE
	AND VBI.MFST_NBR = :VSSL_BL_ITEMS.MFST_NBR
	AND VBI.MFST_DT = :VSSL_BL_ITEMS.MFST_DT
	AND VBI.BL_SEQ = :VSSL_BL_ITEMS.BL_SEQ
	AND item_seq = :VSSL_BL_ITEMS.item_SEQ
	AND GT.GDS_TYPE_CD = VBI.GDS_TYPE_CD
	AND PT.PKG_TYPE_CD = VBI.PKG_TYPE_CD;

-----------------------------------------------------------------

	IF :CNTNR_SEQ IS NOT NULL
	THEN
		SELECT VC.CNTNR_MRK,CNTT.CNTNR_TYPE
		INTO :L_VC_CNTNR_MRK,:L_CNTT_CNTNR_TYPE
		FROM  VSSL_CNTNRS VC,CNTNR_TYPES CNTT
		WHERE VC.PORT_CD = :VSSL_BL_ITEMS.PORT_CD
		AND VC.MFST_TYPE = :VSSL_BL_ITEMS.MFST_TYPE
		AND VC.MFST_NBR = :VSSL_BL_ITEMS.MFST_NBR
		AND VC.MFST_DT = :VSSL_BL_ITEMS.MFST_DT
		AND VC.CNTNR_SEQ = :CNTNR_SEQ
		AND CNTT.CNTNR_TYPE_CD = VC.CNTNR_TYPE_CD;
	END IF;

	SELECT NVL(SUM(ENTRD_QTY),0),NVL(sum(ENTRD_WT),0)
	INTO :TOT_ENTRD_QTY,:TOT_ENTRD_WT
	FROM BL_ITEM_ENTRIES
	WHERE PORT_CD = :VSSL_BL_ITEMS.PORT_CD
	AND MFST_TYPE= :VSSL_BL_ITEMS.MFST_TYPE
	AND MFST_NBR= :VSSL_BL_ITEMS.MFST_NBR
	AND MFST_DT= :VSSL_BL_ITEMS.MFST_DT
	AND BL_SEQ= :VSSL_BL_ITEMS.BL_SEQ
	AND ITEM_SEQ= :VSSL_BL_ITEMS.ITEM_SEQ;

	:REST_QTY := :ACTL_QTY - :TOT_ENTRD_QTY;
	:REST_WT := :ACTL_WGT - :TOT_ENTRD_WT;

EXCEPTION
	WHEN NO_DATA_FOUND THEN
	--STR.DISPALERT('لم يمكن عرض بيانات البوليصة','ERROR');
	STR.DISPARBMSG(18,440,'ERROR');
	RAISE FORM_TRIGGER_FAILURE;
	WHEN OTHERS THEN NULL;

END;
```

### PU DISP_BL_DATA (Procedure, 51 lines)

```plsql
PROCEDURE DISP_BL_DATA IS
BEGIN
	SELECT BL_NBR,DCLTN_ISN,STATS_DCLTN_ISN
	INTO :L_VB_BL_NBR,:VSSL_BL_ITEMS.L_VB_DCLTN_ISN,:VSSL_BL_ITEMS.L_VB_STATS_DCLTN_ISN
	FROM VSSL_BLS
	WHERE PORT_CD = :VSSL_BL_ITEMS.PORT_CD
	AND MFST_TYPE = :VSSL_BL_ITEMS.MFST_TYPE
	AND MFST_NBR = :VSSL_BL_ITEMS.MFST_NBR
	AND MFST_DT = :VSSL_BL_ITEMS.MFST_DT
	AND BL_SEQ = :VSSL_BL_ITEMS.BL_SEQ;

	SELECT item_seq INTO :VSSL_BL_ITEMS.ITEM_SEQ
	FROM vssl_bl_items
	WHERE PORT_CD = :VSSL_BL_ITEMS.PORT_CD
	AND MFST_TYPE = :VSSL_BL_ITEMS.MFST_TYPE
	AND MFST_NBR = :VSSL_BL_ITEMS.MFST_NBR
	AND MFST_DT = :VSSL_BL_ITEMS.MFST_DT
	AND BL_SEQ = :VSSL_BL_ITEMS.BL_SEQ
	AND ROWNUM = 1;
BEGIN

IF :VSSL_BL_ITEMS.L_VB_DCLTN_ISN  IS NOT NULL THEN
SELECT dcltn_nbr,dcltn_dt,DECLARATIONS.DCLTN_STA_CD,DCLTN_STA_DESC,PRINT_CNT,EDI_STA_CD
INTO :L_DCLTN_DCLTN_NBR,:L_DCLTN_DCLTN_DT,:L_DCLTN_DCLTN_STA_CD,:L_DCLTN_ST_DCLTN_STA_DESC,:PRINT_CNT,:L_DCLTN_EDI_STA_CD
FROM DECLARATIONS,DCLTN_STATUS
WHERE DCLTN_STATUS.DCLTN_STA_CD (+) = DECLARATIONS.DCLTN_STA_CD
AND   DCLTN_STATUS.DCLTN_TYPE_CD (+) = DECLARATIONS.DCLTN_TYPE_CD
AND   DECLARATIONS.port_cd = :VSSL_BL_ITEMS.PORT_CD
AND   DECLARATIONS.dcltn_isn = :VSSL_BL_ITEMS.L_VB_DCLTN_ISN;
END IF;
IF :VSSL_BL_ITEMS.L_VB_STATS_DCLTN_ISN IS NOT NULL THEN
SELECT stats_nbr,stats_dt,stats_dcltns.STATS_STATUS,RV_MEANING,PRNT_CNT,EDI_STA_CD
INTO :L_DCLTN_DCLTN_NBR,:L_DCLTN_DCLTN_DT,:L_DCLTN_DCLTN_STA_CD,:L_DCLTN_ST_DCLTN_STA_DESC,:PRINT_CNT,:L_DCLTN_EDI_STA_CD
FROM stats_dcltns,CG_REF_CODES
WHERE CG_REF_CODES.RV_LOW_VALUE (+) = TO_CHAR(stats_dcltns.STATS_STATUS)
AND   CG_REF_CODES.RV_DOMAIN (+) = 'STATS_STATUS'
AND   stats_dcltns.port_cd = :VSSL_BL_ITEMS.PORT_CD
AND   stats_dcltns.STATS_isn = :VSSL_BL_ITEMS.L_VB_STATS_DCLTN_ISN ;
END IF;
END;



--	:VSSL_BL_ITEMS.ITEM_SEQ := 1; 	disp_item_data;

EXCEPTION
	WHEN NO_DATA_FOUND THEN
	--STR.DISPALERT('لم يمكن عرض بيانات البوليصة','ERROR');
	STR.DISPARBMSG(18,440,'ERROR');
	RAISE FORM_TRIGGER_FAILURE;
END;
```

### PU CHK_DCLTN_ATTCH (Function, 25 lines)

```plsql
FUNCTION CHK_DCLTN_ATTCH RETURN boolean IS
	EX_DCLTN_ISN NUMBER;
BEGIN
	SELECT NVL(DCLTN_ISN,0)
	INTO EX_DCLTN_ISN
	FROM VSSL_BLS
	WHERE PORT_CD = :VSSL_BL_ITEMS.PORT_CD
	AND MFST_TYPE = :VSSL_BL_ITEMS.MFST_TYPE
	AND MFST_NBR = :VSSL_BL_ITEMS.MFST_NBR
	AND MFST_DT = :VSSL_BL_ITEMS.MFST_DT
	AND BL_SEQ = :VSSL_BL_ITEMS.BL_SEQ;

	IF EX_DCLTN_ISN > 0
	THEN
		RETURN(TRUE);
	ELSE
		RETURN(FALSE);
	END IF;


EXCEPTION
	WHEN NO_DATA_FOUND THEN RETURN(FALSE);


END;
```

### PU CALL_MFSTS_LOV (Procedure, 36 lines)

```plsql
PROCEDURE CALL_MFSTS_LOV IS
RET NUMBER;
   pl_id   ParamList;

 BEGIN
   pl_id := Get_Parameter_List('VSSL_MFSTS');
   IF Id_Null(pl_id) THEN
     pl_id := Create_Parameter_List('VSSL_MFSTS');
     IF Id_Null(pl_id) THEN
       ret := Str.Dispalert('Error creating parameter list LOV_VSSL_MFSTS ', 'SYSTEM_ERROR');
       RAISE Form_Trigger_Failure;
     END IF;

   Add_Parameter(pl_id, 'WINDOW_TITLE ', TEXT_PARAMETER,'قائمة المنافيستات');
   Add_Parameter(pl_id, 'WINDOW_WIDTH ', TEXT_PARAMETER, 7.5);
   Add_Parameter(pl_id, 'ROW_COUNT', TEXT_PARAMETER, 12);
   Add_Parameter(pl_id, 'WINDOW_X_POS', TEXT_PARAMETER, .5);
   Add_Parameter(pl_id, 'WINDOW_Y_POS', TEXT_PARAMETER, 1.0);
   Add_Parameter(pl_id, 'P_MFST_NBR', TEXT_PARAMETER, :VSSL_BL_ITEMS.MFST_NBR);
  Add_Parameter(pl_id, 'P_MFST_TYPE', TEXT_PARAMETER, :VSSL_BL_ITEMS.MFST_TYPE);
   Add_Parameter(pl_id, 'P_PORT_CD', TEXT_PARAMETER, :VSSL_BL_ITEMS.PORT_CD);

   CALL_FORM('LOV_VSSL_MFSTS.fmx ',
              no_hide,
              no_replace,
              no_query_only,
              pl_id);



   Destroy_Parameter_List(pl_id);
   ELSE
     --ret := Str.DispAlert('Parameter list '||pl_name||' already exists!','INFORMATION');
     RAISE Form_Trigger_Failure;
   END IF;
 END;
```

### PU CALL_MFST_BLS_LOV (Procedure, 39 lines)

```plsql
PROCEDURE call_mfst_bls_lov IS
   pl_id   ParamList;
BEGIN


   pl_id := Get_Parameter_List('LOV_VSSL_BLS');
   IF Id_Null(pl_id) THEN
     pl_id := Create_Parameter_List('LOV_VSSL_BLS');
     IF Id_Null(pl_id) THEN
		Str.Dispalert('Error creating parameter list LOV_VSSL_BLS', 'SYSTEM_ERROR');
	      RAISE Form_Trigger_Failure;
     END IF;

   Add_Parameter(pl_id, 'WINDOW_TITLE ', TEXT_PARAMETER,'قائمة البوالــص');
   Add_Parameter(pl_id, 'WINDOW_WIDTH ', TEXT_PARAMETER,7.5);
   Add_Parameter(pl_id, 'P_PORT_CD', TEXT_PARAMETER,:VSSL_BL_ITEMS.PORT_CD);
   Add_Parameter(pl_id, 'P_MFST_TYPE', TEXT_PARAMETER,:VSSL_BL_ITEMS.MFST_TYPE);
   Add_Parameter(pl_id, 'P_MFST_NBR', TEXT_PARAMETER,:VSSL_BL_ITEMS.MFST_NBR);
   Add_Parameter(pl_id, 'P_MFST_DT', TEXT_PARAMETER,:VSSL_BL_ITEMS.MFST_DT);


   CALL_FORM('LOV_VSSL_BLS.fmx ',
              no_hide,
              no_replace,
              no_query_only,
              pl_id);

	IF  :GLOBAL.BL_SEQ IS NOT NULL THEN
		:VSSL_BL_ITEMS.BL_SEQ := :GLOBAL.BL_SEQ;
		DISP_BL_DATA;
		:GLOBAL.BL_SEQ := NULL;
	END IF;
   Destroy_Parameter_List(pl_id);
   ELSE
	Str.DispAlert('Parameter list '||'LOV_VSSL_BLS'||' already EXISTS!','INFORMATION');
      RAISE Form_Trigger_Failure;
   END IF;

 END;
```

### PU CALL_ENTRD_ITEMS_LOV (Procedure, 51 lines)

```plsql
PROCEDURE CALL_ENTRD_ITEMS_LOV(V_ITEM_SEQ NUMBER,V_ENTRY_DT DATE) IS
   pl_id   ParamList;
   PL_NAME VARCHAR2(100) := 'LOV_ENTRD_ITEMS';

 BEGIN
   IF :VSSL_BL_ITEMS.BL_SEQ IS NULL THEN
	RAISE Form_Trigger_Failure;
   END IF;
   pl_id := Get_Parameter_List(PL_NAME);
   IF Id_Null(pl_id) THEN
     pl_id := Create_Parameter_List(PL_NAME);
     IF Id_Null(pl_id) THEN
		Str.Dispalert('Error creating parameter list ' || PL_NAME , 'SYSTEM_ERROR');
	      RAISE Form_Trigger_Failure;
     END IF;

   Add_Parameter(pl_id, 'WINDOW_TITLE ', TEXT_PARAMETER,'قائمة الكميات المدخلة لأصناف بوالــص الصادر');
   Add_Parameter(pl_id, 'WINDOW_WIDTH ', TEXT_PARAMETER, 7.5);
   Add_Parameter(pl_id, 'WINDOW_X_POS', TEXT_PARAMETER, 0.4);
   Add_Parameter(pl_id, 'WINDOW_Y_POS', TEXT_PARAMETER, 1);
   Add_Parameter(pl_id, 'ROW_COUNT', TEXT_PARAMETER, 12);

   Add_Parameter(pl_id, 'P_PORT_CD', TEXT_PARAMETER,:VSSL_BL_ITEMS.PORT_CD);
   Add_Parameter(pl_id, 'P_MFST_TYPE', TEXT_PARAMETER,:VSSL_BL_ITEMS.MFST_TYPE);
   Add_Parameter(pl_id, 'P_MFST_NBR', TEXT_PARAMETER,:VSSL_BL_ITEMS.MFST_NBR);
   Add_Parameter(pl_id, 'P_MFST_DT', TEXT_PARAMETER,:VSSL_BL_ITEMS.MFST_DT);
   Add_Parameter(pl_id, 'P_BL_SEQ', TEXT_PARAMETER,:VSSL_BL_ITEMS.BL_SEQ);

   Add_Parameter(pl_id, 'P_ITEM_SEQ', TEXT_PARAMETER,V_ITEM_SEQ);
   Add_Parameter(pl_id, 'P_ENTRY_DT', TEXT_PARAMETER,V_ENTRY_DT);

   CALL_FORM('LOV_BL_ENTRD_ITEMS.fmx ',
              no_hide,
              no_replace,
              no_query_only,
              pl_id);

	IF :GLOBAL.ENTRY_SEQ IS NOT NULL THEN
		:ENTRY_SEQ := :GLOBAL.ENTRY_SEQ;

GO_BLOCK('BL_ITEM_ENTRIES');
		Clear_Block(No_Validate);
		EXECUTE_QUERY;
	END IF;
   Destroy_Parameter_List(pl_id);
   ELSE
	Str.DispAlert('Parameter list '|| PL_NAME ||' already EXISTS!','INFORMATION');
      RAISE Form_Trigger_Failure;
   END IF;

 END;
```

### PU CALL_BL_ITEMS_LOV (Procedure, 45 lines)

```plsql
PROCEDURE call_bl_items_lov IS
   pl_id   ParamList;
   PL_NAME VARCHAR2(100) := 'LOV_VSSL_BL_ITEMS';

 BEGIN
   IF :VSSL_BL_ITEMS.BL_SEQ IS NULL THEN
	RAISE Form_Trigger_Failure;
   END IF;
   pl_id := Get_Parameter_List(PL_NAME);
   IF Id_Null(pl_id) THEN
     pl_id := Create_Parameter_List(PL_NAME);
     IF Id_Null(pl_id) THEN
		Str.Dispalert('Error creating parameter list ' || PL_NAME , 'SYSTEM_ERROR');
	      RAISE Form_Trigger_Failure;
     END IF;

   Add_Parameter(pl_id, 'WINDOW_TITLE ', TEXT_PARAMETER,'قائمة أصناف البوالــص');
   Add_Parameter(pl_id, 'WINDOW_WIDTH ', TEXT_PARAMETER, 7.5);
   Add_Parameter(pl_id, 'WINDOW_X_POS', TEXT_PARAMETER, 0.4);
   Add_Parameter(pl_id, 'WINDOW_Y_POS', TEXT_PARAMETER, 1);
   Add_Parameter(pl_id, 'ROW_COUNT', TEXT_PARAMETER, 12);

   Add_Parameter(pl_id, 'P_PORT_CD', TEXT_PARAMETER,:VSSL_BL_ITEMS.PORT_CD);
   Add_Parameter(pl_id, 'P_MFST_TYPE', TEXT_PARAMETER,:VSSL_BL_ITEMS.MFST_TYPE);
   Add_Parameter(pl_id, 'P_MFST_NBR', TEXT_PARAMETER,:VSSL_BL_ITEMS.MFST_NBR);
   Add_Parameter(pl_id, 'P_MFST_DT', TEXT_PARAMETER,:VSSL_BL_ITEMS.MFST_DT);
   Add_Parameter(pl_id, 'P_BL_SEQ', TEXT_PARAMETER,:VSSL_BL_ITEMS.BL_SEQ);

   CALL_FORM('LOV_VSSL_BL_ITEMS.fmx ',
              no_hide,
              no_replace,
              no_query_only,
              pl_id);

	IF  :GLOBAL.ITEM_SEQ IS NOT NULL THEN
		:VSSL_BL_ITEMS.ITEM_SEQ := :GLOBAL.ITEM_SEQ;
		disp_item_data;
	END IF;
   Destroy_Parameter_List(pl_id);
   ELSE
	Str.DispAlert('Parameter list '|| PL_NAME ||' already EXISTS!','INFORMATION');
      RAISE Form_Trigger_Failure;
   END IF;

 END;
```

### PU ADJ_FUNS (Procedure, 4 lines)

```plsql
PROCEDURE adj_funs IS
BEGIN
null;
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
| D2KWUTIL | d2kwutil | File |
| CUSTOMDLL | CUSTOMDLL | File |
| D2KWUTIL_PDF | D2kwutil_PDF | File |
| GETCOMP | getcomp | File |
| OFGTAB | OFGTAB | File |
| PICKLIST | picklist | File |
| POS | POS | File |
| SCDLL | SCDLL | File |
| VCDLL | VCDLL | File |
| CIC_LIB | CIC_LIB | File |

### 10.2 Package-qualified calls found in the code (library or database — classification in 10.3)

| Call | Count of callers | Callers |
|---|---|---|
| ACTIVITY.ADD_ACTIVITY | 5 | BL_ITEM_ENTRIES.PRE-DELETE, BL_ITEM_ENTRIES.PRE-INSERT, BL_ITEM_ENTRIES.PRE-UPDATE, PU ENTR_ALL_BL_ITEMS, PU SADR_INI |
| ADJ_PRN.ADJ_REPORT_PRINTER | 1 | PU EXECUTE_FUNCTION |
| CG$DUMMY | 2 | PU CGFK$CHK_BL_ITEM_ENTRIES_BIN_V, PU CGUV$CHK_BIN_PK |
| CG$SPSS3120_GLOBALS.VSSL_BL_ITEMS_WHERE | 1 | VSSL_BL_ITEMS.PRE-QUERY |
| CGBS$.CLEAR_MASTER_DETAIL | 1 | FORM.ON-CLEAR-DETAILS |
| CGBS$.COORD_VISIBLE_BLKS | 1 | PU CGBS$TOGGLE |
| CGBS$.DO_KEYQRY | 3 | FORM.KEY-CQUERY, FORM.KEY-ENTQRY, FORM.KEY-EXEQRY |
| CGBS$.NEW_BLOCK | 1 | FORM.WHEN-NEW-BLOCK-INSTANCE |
| CGBS$.QUERY_DETAILS | 1 | FORM.ON-POPULATE-DETAILS |
| CGBS$.SET_RELATIONS | 2 | PU CG$WHEN_NEW_FORM_INSTANCE, PU CGBS$TOGGLE |
| CGBS2$.DO_COMMIT_DIALOGUE | 2 | FORM.KEY-CLRBLK, FORM.KEY-CLRREC |
| CGBS2$.IS_COMMIT_NEEDED | 2 | FORM.KEY-CLRBLK, FORM.KEY-CLRREC |
| CGBS2$.IS_RECORD_DIRTY | 2 | FORM.KEY-CLRBLK, FORM.KEY-CLRREC |
| CGBS2$.SET_COORD_STYLE | 1 | FORM.WHEN-NEW-FORM-INSTANCE |
| CGBS2$.SET_QRY_ON_ENTRY | 1 | FORM.WHEN-NEW-FORM-INSTANCE |
| CGHP$CALL_MS_HELP | 3 | BL_ITEM_ENTRIES.KEY-HELP, FORM.KEY-HELP, VSSL_BL_ITEMS.KEY-HELP |
| CGHP$PRE_FORM | 1 | FORM.PRE-FORM |
| CGTE$OTHER_EXCEPTIONS | 11 | BL_ITEM_ENTRIES.KEY-HELP, FORM.KEY-CLRFRM, FORM.KEY-HELP, FORM.WHEN-NEW-FORM-INSTANCE, PU CG$WHEN_NEW_FORM_INSTANCE, VSSL_BL_ITEMS.BL_SEQ.WHEN-VALIDATE-ITEM, VSSL_BL_ITEMS.KEY-HELP, VSSL_BL_ITEMS.MFST_NBR.WHEN-VALIDATE-ITEM … (+3) |
| CGTE$POP_ERROR_STACK | 2 | BL_ITEM_ENTRIES.ON-ERROR, VSSL_BL_ITEMS.ON-ERROR |
| CGTE$STRIP_CONSTRAINT | 3 | BL_ITEM_ENTRIES.ON-ERROR, PU CGTE$CHECK_CONSTRAINT_VIO, VSSL_BL_ITEMS.ON-ERROR |
| CGTE$STRIP_FIRST_ERROR | 1 | PU CGTE$CHECK_CONSTRAINT_VIO |
| CG_REF_CODES.RV_DOMAIN | 2 | PU DISP_BL_DATA, VSSL_BL_ITEMS.POST-QUERY |
| CG_REF_CODES.RV_LOW_VALUE | 2 | PU DISP_BL_DATA, VSSL_BL_ITEMS.POST-QUERY |
| DCLTN_STATUS.DCLTN_STA_CD | 2 | PU DISP_BL_DATA, VSSL_BL_ITEMS.POST-QUERY |
| DCLTN_STATUS.DCLTN_TYPE_CD | 2 | PU DISP_BL_DATA, VSSL_BL_ITEMS.POST-QUERY |
| DES$FORM_ERRORS.MSGGETTEXT | 11 | BL_ITEM_ENTRIES.KEY-HELP, BL_ITEM_ENTRIES.ON-ERROR, FORM.KEY-CQUERY, FORM.KEY-ENTQRY, FORM.KEY-EXEQRY, FORM.KEY-HELP, FORM.KEY-NXTKEY, PU CGTE$CHECK_CONSTRAINT_VIO … (+3) |
| DES$FORM_ERRORS.PUSH | 17 | BL_ITEM_ENTRIES.KEY-HELP, BL_ITEM_ENTRIES.ON-ERROR, FORM.KEY-CQUERY, FORM.KEY-ENTQRY, FORM.KEY-EXEQRY, FORM.KEY-HELP, FORM.KEY-NXTKEY, PU CGBS$MESSAGE_QUERY_MODE … (+9) |
| DES$FORM_ERRORS.RAISE_FAILURE | 8 | BL_ITEM_ENTRIES.ON-ERROR, FORM.KEY-CQUERY, FORM.KEY-ENTQRY, FORM.KEY-EXEQRY, FORM.KEY-NXTKEY, VSSL_BL_ITEMS.ON-ERROR, VSSL_BL_ITEMS.POST-QUERY, VSSL_BL_ITEMS.PRE-QUERY |
| EDI_TRG.DATABASE_XML_CREATE | 1 | PU SADR_INI |
| GNRL.GET_CUSTOMS_SETTING | 2 | BL_ITEM_ENTRIES.WHEN-NEW-RECORD-INSTANCE, PU SADR_INI |
| HIJDATE.CUR_HIJ_DATE | 7 | BL_ITEM_ENTRIES.PRE-INSERT, BL_ITEM_ENTRIES.WHEN-CREATE-RECORD, FORM.WHEN-NEW-FORM-INSTANCE, PU ENTR_ALL_BL_ITEMS, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED, TOOLBAR.RE_ENTER_QUERY.WHEN-BUTTON-PRESSED, TOOLBAR.SAVE.WHEN-BUTTON-PRESSED |
| HIJDATE.VALID_HIJ_DATE | 4 | BL_ITEM_ENTRIES.ENTRY_DT.WHEN-VALIDATE-ITEM, TITLE.SYSTEM_DATE.WHEN-VALIDATE-ITEM, VSSL_BL_ITEMS.L_DCLTN_DCLTN_DT.WHEN-VALIDATE-ITEM, VSSL_BL_ITEMS.MFST_DT.WHEN-VALIDATE-ITEM |
| INTRFACE.MAKE_BLOCK_FULL_OPERATION | 3 | BL_ITEM_ENTRIES.WHEN-NEW-RECORD-INSTANCE, VSSL_BL_ITEMS.ITEM_SEQ.WHEN-VALIDATE-ITEM, VSSL_BL_ITEMS.WHEN-NEW-RECORD-INSTANCE |
| INTRFACE.MAKE_BLOCK_QUERY_ONLY | 3 | BL_ITEM_ENTRIES.WHEN-NEW-RECORD-INSTANCE, VSSL_BL_ITEMS.ITEM_SEQ.WHEN-VALIDATE-ITEM, VSSL_BL_ITEMS.WHEN-NEW-RECORD-INSTANCE |
| INTRFACE.MAKE_FIELD_ENTRABLE | 9 | BL_ITEM_ENTRIES.ENTRD_QTY.WHEN-VALIDATE-ITEM, BL_ITEM_ENTRIES.ENTRD_WT.WHEN-VALIDATE-ITEM, BL_ITEM_ENTRIES.ENTRY_TYPE_CD.WHEN-VALIDATE-ITEM, BL_ITEM_ENTRIES.WHEN-CREATE-RECORD, BL_ITEM_ENTRIES.WHEN-NEW-RECORD-INSTANCE, FORM.WHEN-NEW-FORM-INSTANCE, VSSL_BL_ITEMS.ITEM_SEQ.WHEN-VALIDATE-ITEM, VSSL_BL_ITEMS.WHEN-CREATE-RECORD … (+1) |
| INTRFACE.POPULATE_LIST_WITH_QUERY | 1 | FORM.WHEN-NEW-FORM-INSTANCE |
| KEY_CONTROL.FOUND_KEY | 1 | TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED |
| LIB_USR.PRTL_NEBRAS_SERVICES.BL_PARTS_APPLIED | 1 | PU SADR_INI |
| L_CNTT.CNTNR_TYPE_CD | 2 | PU CGFK$CHK_VSSL_BL_ITEMS_VBI_VC_, PU CGFK$QRY_VSSL_BL_ITEMS_VBI_VC_ |
| L_VC.CNTNR_TYPE_CD | 2 | PU CGFK$CHK_VSSL_BL_ITEMS_VBI_VC_, PU CGFK$QRY_VSSL_BL_ITEMS_VBI_VC_ |
| L_VM.SHIP_CD | 2 | PU CGFK$CHK_VSSL_BL_ITEMS_VBI_VB_, PU CGFK$QRY_VSSL_BL_ITEMS_VBI_VB_ |
| NIB.CHECK_EDI_MSG_LOV | 1 | PU CHECK_EDI_MSG_LOV |
| NIB.CHECK_EDI_MSG_TIMER | 1 | PU CHECK_EDI_MSG_TIMER |
| NIB.CHECK_EDI_ROLE_ID | 1 | PU CHECK_EDI_ROLE_ID |
| NIB.CHECK_TIMEOUT | 1 | PU CHECK_TIMEOUT |
| NIB.EDI_MSG_LOV | 1 | PU EDI_MSG_LOV |
| NIB.FOR_EDI_MSG | 1 | PU FOR_EDI_MSG |
| NIB.KEY_CLRBLK | 1 | FORM.KEY-CLRBLK |
| NIB.KEY_DELREC | 1 | FORM.KEY-DELREC |
| NIB.KEY_DOWN | 1 | FORM.KEY-DOWN |
| NIB.KEY_DUPREC | 1 | FORM.KEY-DUPREC |
| NIB.KEY_EDIT | 1 | FORM.KEY-EDIT |
| NIB.KEY_ENTQRY | 1 | FORM.KEY-ENTQRY |
| NIB.KEY_EXEQRY | 1 | FORM.KEY-EXEQRY |
| NIB.KEY_EXIT | 1 | FORM.KEY-EXIT |
| NIB.KEY_F5 | 1 | FORM.KEY-F5 |
| NIB.KEY_NXTREC | 1 | FORM.KEY-NXTREC |
| NIB.KEY_PRINT | 1 | FORM.KEY-PRINT |
| NIB.KEY_PRVREC | 1 | FORM.KEY-PRVREC |
| NIB.KEY_SCRDOWN | 1 | FORM.KEY-SCRDOWN |
| NIB.KEY_SCRUP | 1 | FORM.KEY-SCRUP |
| NIB.KEY_UP | 1 | FORM.KEY-UP |
| NIB.ON_ERROR | 1 | FORM.ON-ERROR |
| NIB.ON_MESSAGE | 1 | FORM.ON-MESSAGE |
| NIB.PRE_FORM | 1 | FORM.PRE-FORM |
| NIB.PRINT_REPORT | 1 | PU PRINT_REPORT |
| NIB.RETURN_MSG | 1 | PU RETURN_MSG |
| NIB.TERMINATE_FUN | 1 | PU TERMINATE_FUN |
| NIB.TOGGEL_WND | 1 | PU TOGGEL_WND |
| NIB.TURN_MSG | 1 | PU TURN_MSG |
| NIB.WHEN_MOUSE_DOWN | 1 | FORM.WHEN-MOUSE-DOWN |
| NIB.WHEN_NEW_FORM_INSTANCE | 1 | FORM.WHEN-NEW-FORM-INSTANCE |
| NIB.WHEN_TIMER_EXPIRED | 1 | FORM.WHEN-TIMER-EXPIRED |
| NIB.WHEN_TIMER_EXPIRED_MSG | 1 | PU WHEN_TIMER_EXPIRED_MSG |
| NIB.WHEN_WINDOW_ACTIVATED | 1 | FORM.WHEN-WINDOW-ACTIVATED |
| REP.RUN_PRODUCT | 1 | PU EXECUTE_FUNCTION |
| STR.DISPALERT | 9 | BL_ITEM_ENTRIES.POST-INSERT, BL_ITEM_ENTRIES.WHEN-NEW-RECORD-INSTANCE, BL_ITEM_ENTRIES.WHEN-VALIDATE-RECORD, PU CALL_BL_ITEMS_LOV, PU CALL_ENTRD_ITEMS_LOV, PU CALL_MFSTS_LOV, PU CALL_MFST_BLS_LOV, PU EXECUTE_FUNCTION … (+1) |
| STR.DISPARBMSG | 10 | BL_ITEM_ENTRIES.ENTRD_QTY.WHEN-VALIDATE-ITEM, BL_ITEM_ENTRIES.ENTRD_WT.WHEN-VALIDATE-ITEM, BL_ITEM_ENTRIES.WHEN-NEW-RECORD-INSTANCE, PU DISP_BL_DATA, PU DISP_ITEM_DATA, PU ENTR_ALL_BL_ITEMS, VSSL_BL_ITEMS.BL_SEQ.WHEN-VALIDATE-ITEM, VSSL_BL_ITEMS.ITEM_SEQ.WHEN-VALIDATE-ITEM … (+2) |
| TMPLT.ENB_DIS_FUN_BUT | 1 | TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED |
| TMPLT.FUN_ITEMS | 1 | PU EXECUTE_FUNCTION |
| TMPLT.KEYB_UP_DOWN | 3 | FORM.KEY-F9, TOOLBAR.KEY-DOWN, TOOLBAR.KEY-UP |
| TMPLT.POPULATE_FUNCTIONS | 2 | FORM.KEY-F9, TOOLBAR.FUN_BUT.WHEN-MOUSE-UP |
| VBI.PKG_TYPE_CD | 1 | PU DISP_ITEM_DATA |
| VC.CNTNR_TYPE_CD | 1 | PU DISP_ITEM_DATA |
| VM.SHIP_CD | 2 | VSSL_BL_ITEMS.MFST_NBR.KEY-LISTVAL, VSSL_BL_ITEMS.MFST_NBR.WHEN-VALIDATE-ITEM |


### 10.4 Called forms

| Caller | Built-in | Arguments (verbatim) | ADD_PARAMETER calls in the same unit (name, type, value) |
|---|---|---|---|
| PU EXECUTE_FUNCTION | CALL_FORM | `V_CALLED_FORM, no_hide, no_replace, no_query_only, pl_id` | P_USER_ID TEXT_PARAMETER = :PARAMETER.P_USER_ID; P_USER_NAME TEXT_PARAMETER = :PARAMETER.P_USER_NAME; P_WS_ID TEXT_PARAMETER = :PARAMETER.P_WS_ID; P_CURR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_CURR_PORT_CD; P_PORT_TYPE TEXT_PARAMETER = :PARAMETER.P_PORT_TYPE; P_GROUP_CD TEXT_PARAMETER = :PARAMETER.P_GROUP_CD; P_USER_TYPE TEXT_PARAMETER = :PARAMETER.P_USER_TYPE; P_JOB_ID TEXT_PARAMETER = :PARAMETER.P_JOB_ID; P_CLASS_CD TEXT_PARAMETER = :PARAMETER.P_CLASS_CD; P_MODULE_ID TEXT_PARAMETER = TMPLT.FUN_ITEMS(ROW_COUNT).MID; P_MODULE_NAME TEXT_PARAMETER = V_MOD_NAME; P_BRKR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_BRKR_PORT_CD; P_SHPG_AGNT_NBR TEXT_PARAMETER = :PARAMETER.P_SHPG_AGNT_NBR; P_BRKR_NBR TEXT_PARAMETER = :PARAMETER.P_BRKR_NBR; P_LIC_TYPE TEXT_PARAMETER = :PARAMETER.P_LIC_TYPE; P_BANK_CD TEXT_PARAMETER = :PARAMETER.P_BANK_CD; P_BANK_BRNCH_CD TEXT_PARAMETER = :PARAMETER.P_BANK_BRNCH_CD; P_SYS_ID TEXT_PARAMETER = :GLOBAL.SYSTEM_OBJ; P_REP_NO TEXT_PARAMETER = V_SEQ_NO; P_REPORT_NO TEXT_PARAMETER = :GLOBAL.SYSTEM_OBJ \|\|'-'\|\|V_SEQ_NO; DESTYPE TEXT_PARAMETER = 'PRINTER'; PARAMFORM TEXT_PARAMETER = 'NO'; ORACLE_SHUTDOWN TEXT_PARAMETER = 'YES'; MAXIMIZE TEXT_PARAMETER = 'YES' |
| PU EXECUTE_FUNCTION | CALL_FORM | `V_CALLED_FORM, no_hide, no_replace, no_query_only, pl_id` | P_USER_ID TEXT_PARAMETER = :PARAMETER.P_USER_ID; P_USER_NAME TEXT_PARAMETER = :PARAMETER.P_USER_NAME; P_WS_ID TEXT_PARAMETER = :PARAMETER.P_WS_ID; P_CURR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_CURR_PORT_CD; P_PORT_TYPE TEXT_PARAMETER = :PARAMETER.P_PORT_TYPE; P_GROUP_CD TEXT_PARAMETER = :PARAMETER.P_GROUP_CD; P_USER_TYPE TEXT_PARAMETER = :PARAMETER.P_USER_TYPE; P_JOB_ID TEXT_PARAMETER = :PARAMETER.P_JOB_ID; P_CLASS_CD TEXT_PARAMETER = :PARAMETER.P_CLASS_CD; P_MODULE_ID TEXT_PARAMETER = TMPLT.FUN_ITEMS(ROW_COUNT).MID; P_MODULE_NAME TEXT_PARAMETER = V_MOD_NAME; P_BRKR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_BRKR_PORT_CD; P_SHPG_AGNT_NBR TEXT_PARAMETER = :PARAMETER.P_SHPG_AGNT_NBR; P_BRKR_NBR TEXT_PARAMETER = :PARAMETER.P_BRKR_NBR; P_LIC_TYPE TEXT_PARAMETER = :PARAMETER.P_LIC_TYPE; P_BANK_CD TEXT_PARAMETER = :PARAMETER.P_BANK_CD; P_BANK_BRNCH_CD TEXT_PARAMETER = :PARAMETER.P_BANK_BRNCH_CD; P_SYS_ID TEXT_PARAMETER = :GLOBAL.SYSTEM_OBJ; P_REP_NO TEXT_PARAMETER = V_SEQ_NO; P_REPORT_NO TEXT_PARAMETER = :GLOBAL.SYSTEM_OBJ \|\|'-'\|\|V_SEQ_NO; DESTYPE TEXT_PARAMETER = 'PRINTER'; PARAMFORM TEXT_PARAMETER = 'NO'; ORACLE_SHUTDOWN TEXT_PARAMETER = 'YES'; MAXIMIZE TEXT_PARAMETER = 'YES' |
| PU CALL_MFSTS_LOV | CALL_FORM | `'LOV_VSSL_MFSTS.fmx ', no_hide, no_replace, no_query_only, pl_id` | WINDOW_TITLE  TEXT_PARAMETER = 'قائمة المنافيستات'; WINDOW_WIDTH  TEXT_PARAMETER = 7.5; ROW_COUNT TEXT_PARAMETER = 12; WINDOW_X_POS TEXT_PARAMETER = .5; WINDOW_Y_POS TEXT_PARAMETER = 1.0; P_MFST_NBR TEXT_PARAMETER = :VSSL_BL_ITEMS.MFST_NBR; P_MFST_TYPE TEXT_PARAMETER = :VSSL_BL_ITEMS.MFST_TYPE; P_PORT_CD TEXT_PARAMETER = :VSSL_BL_ITEMS.PORT_CD |
| PU CALL_MFST_BLS_LOV | CALL_FORM | `'LOV_VSSL_BLS.fmx ', no_hide, no_replace, no_query_only, pl_id` | WINDOW_TITLE  TEXT_PARAMETER = 'قائمة البوالــص'; WINDOW_WIDTH  TEXT_PARAMETER = 7.5; P_PORT_CD TEXT_PARAMETER = :VSSL_BL_ITEMS.PORT_CD; P_MFST_TYPE TEXT_PARAMETER = :VSSL_BL_ITEMS.MFST_TYPE; P_MFST_NBR TEXT_PARAMETER = :VSSL_BL_ITEMS.MFST_NBR; P_MFST_DT TEXT_PARAMETER = :VSSL_BL_ITEMS.MFST_DT |
| PU CALL_ENTRD_ITEMS_LOV | CALL_FORM | `'LOV_BL_ENTRD_ITEMS.fmx ', no_hide, no_replace, no_query_only, pl_id` | WINDOW_TITLE  TEXT_PARAMETER = 'قائمة الكميات المدخلة لأصناف بوالــص الصادر'; WINDOW_WIDTH  TEXT_PARAMETER = 7.5; WINDOW_X_POS TEXT_PARAMETER = 0.4; WINDOW_Y_POS TEXT_PARAMETER = 1; ROW_COUNT TEXT_PARAMETER = 12; P_PORT_CD TEXT_PARAMETER = :VSSL_BL_ITEMS.PORT_CD; P_MFST_TYPE TEXT_PARAMETER = :VSSL_BL_ITEMS.MFST_TYPE; P_MFST_NBR TEXT_PARAMETER = :VSSL_BL_ITEMS.MFST_NBR; P_MFST_DT TEXT_PARAMETER = :VSSL_BL_ITEMS.MFST_DT; P_BL_SEQ TEXT_PARAMETER = :VSSL_BL_ITEMS.BL_SEQ; P_ITEM_SEQ TEXT_PARAMETER = V_ITEM_SEQ; P_ENTRY_DT TEXT_PARAMETER = V_ENTRY_DT |
| PU CALL_BL_ITEMS_LOV | CALL_FORM | `'LOV_VSSL_BL_ITEMS.fmx ', no_hide, no_replace, no_query_only, pl_id` | WINDOW_TITLE  TEXT_PARAMETER = 'قائمة أصناف البوالــص'; WINDOW_WIDTH  TEXT_PARAMETER = 7.5; WINDOW_X_POS TEXT_PARAMETER = 0.4; WINDOW_Y_POS TEXT_PARAMETER = 1; ROW_COUNT TEXT_PARAMETER = 12; P_PORT_CD TEXT_PARAMETER = :VSSL_BL_ITEMS.PORT_CD; P_MFST_TYPE TEXT_PARAMETER = :VSSL_BL_ITEMS.MFST_TYPE; P_MFST_NBR TEXT_PARAMETER = :VSSL_BL_ITEMS.MFST_NBR; P_MFST_DT TEXT_PARAMETER = :VSSL_BL_ITEMS.MFST_DT; P_BL_SEQ TEXT_PARAMETER = :VSSL_BL_ITEMS.BL_SEQ |

### 10.5 Database tables / views referenced in SQL (18)

Extracted from active (non-comment) code. Record-group queries are listed in section 7.

| Object | DML used | Referenced in |
|---|---|---|
| BL_ITEM_ENTRIES | INSERT, SELECT | BL_ITEM_ENTRIES.ENTRD_QTY.WHEN-NEW-ITEM-INSTANCE, BL_ITEM_ENTRIES.PRE-INSERT, PU CGUV$CHK_BIN_PK, PU DISP_ITEM_DATA, PU DSP_QTYS, PU ENTR_ALL_BL_ITEMS |
| CG_REF_CODES | SELECT | PU DISP_BL_DATA, VSSL_BL_ITEMS.POST-QUERY |
| CNTNR_TYPES | SELECT | PU CGFK$CHK_VSSL_BL_ITEMS_VBI_VC_, PU CGFK$QRY_VSSL_BL_ITEMS_VBI_VC_, PU DISP_ITEM_DATA |
| DCLTN_STATUS | SELECT | PU DISP_BL_DATA, VSSL_BL_ITEMS.POST-QUERY |
| DECLARATIONS | SELECT | BL_ITEM_ENTRIES.WHEN-NEW-RECORD-INSTANCE, PU DISP_BL_DATA, PU SADR_INI, VSSL_BL_ITEMS.POST-QUERY |
| MSG_HDRS | SELECT | PU SADR_INI |
| PKG_TYPES | SELECT | PU CGFK$CHK_VSSL_BL_ITEMS_VBI_PT_, PU CGFK$QRY_VSSL_BL_ITEMS_VBI_PT_, PU DISP_ITEM_DATA |
| SC_PORT_SETTING | SELECT | PU EXECUTE_FUNCTION |
| SC_SYSTEM_OBJECTS | SELECT | PU EXECUTE_FUNCTION |
| SD_PORTS | SELECT | FORM.WHEN-NEW-FORM-INSTANCE, PU CGFK$CHK_VSSL_BL_ITEMS_VBI_VB_, PU CGFK$QRY_VSSL_BL_ITEMS_VBI_VB_, VSSL_BL_ITEMS.WHEN-CREATE-RECORD |
| SEA_GOODS_TYPES | SELECT | PU CGFK$CHK_VSSL_BL_ITEMS_VBI_SGT, PU CGFK$QRY_VSSL_BL_ITEMS_VBI_SGT, PU DISP_ITEM_DATA |
| SHIPS | SELECT | PU CGFK$CHK_VSSL_BL_ITEMS_VBI_VB_, PU CGFK$QRY_VSSL_BL_ITEMS_VBI_VB_, VSSL_BL_ITEMS.MFST_NBR.KEY-LISTVAL, VSSL_BL_ITEMS.MFST_NBR.WHEN-VALIDATE-ITEM |
| STATS_DCLTNS | SELECT | PU DISP_BL_DATA, VSSL_BL_ITEMS.POST-QUERY |
| VSSL_BLS | SELECT | PU CGFK$CHK_VSSL_BL_ITEMS_VBI_VB_, PU CGFK$QRY_VSSL_BL_ITEMS_VBI_VB_, PU CHK_DCLTN_ATTCH, PU DISP_BL_DATA, PU SADR_INI |
| VSSL_BL_ITEMS | SELECT | PU CGFK$CHK_BL_ITEM_ENTRIES_BIN_V, PU DISP_BL_DATA, PU DISP_ITEM_DATA, PU ENTR_ALL_BL_ITEMS |
| VSSL_CNTNRS | SELECT | BL_ITEM_ENTRIES.POST-INSERT, PU CGFK$CHK_VSSL_BL_ITEMS_VBI_VC_, PU CGFK$QRY_VSSL_BL_ITEMS_VBI_VC_, PU DISP_ITEM_DATA |
| VSSL_CNTNR_INSPCTS | SELECT | BL_ITEM_ENTRIES.POST-INSERT |
| VSSL_MFSTS | SELECT | PU CGFK$CHK_VSSL_BL_ITEMS_VBI_VB_, PU CGFK$QRY_VSSL_BL_ITEMS_VBI_VB_, VSSL_BL_ITEMS.MFST_NBR.KEY-LISTVAL, VSSL_BL_ITEMS.MFST_NBR.WHEN-VALIDATE-ITEM |


## 11. Alerts

| Alert | Style | Title | Message | Buttons | Where used (by literal name) | Source |
|---|---|---|---|---|---|---|
| CG$ASK_COMMIT | Caution | MISSING SOURCE | Do you wish to commit the changes you have made? | Yes/No/Cancel | not referenced by literal name | None:None |
| USR_CONFIRM_B | Caution | تأكـــــــيد | (set at runtime) | نعم/لا | not referenced by literal name | CIC_OLB.olb:USR_CONFIRM_B (resolved from the OLB XML) |
| USR_CONFIRM | Caution | تأكـــــــيد | (set at runtime) | نعم/لا | PU ENTR_ALL_BL_ITEMS | CIC_OLB.olb:USR_CONFIRM (resolved from the OLB XML) |
| USR_WARNING_C | Caution | رسالة تحذيرية | (set at runtime) | موافق/إلغاء | not referenced by literal name | CIC_OLB.olb:USR_WARNING_C (resolved from the OLB XML) |
| USR_WARNING_B | Caution | رسالة تحذيرية | (set at runtime) | موافق/إلغاء | not referenced by literal name | CIC_OLB.olb:USR_WARNING_B (resolved from the OLB XML) |
| CFG_WARNING_A | Caution | رسالة تحذيريه | (set at runtime) | موافق | not referenced by literal name | CIC_OLB.olb:CFG_WARNING_A (resolved from the OLB XML) |
| CFG_INFORMATION | Note | رسالة إرشاديه | (set at runtime) | موافق | FORM.ON-MESSAGE | CIC_OLB.olb:CFG_INFORMATION (resolved from the OLB XML) |
| CFG_ERROR | Stop | رسالة خطأ | (set at runtime) | موافق | FORM.ON-ERROR | CIC_OLB.olb:CFG_ERROR (resolved from the OLB XML) |
| CFG_SYSTEM_ERROR | Stop | رسالة خطــأ بالنظام | (set at runtime) | موافق | not referenced by literal name | CIC_OLB.olb:CFG_SYSTEM_ERROR (resolved from the OLB XML) |
| CFG_ASK_COMMIT | Caution | – | هل تريد حفظ التغييرات ؟ | نعم/لا/إلغاء | not referenced by literal name | CIC_OLB.olb:CFG_ASK_COMMIT (resolved from the OLB XML) |


## 12. Parameters & Globals

| Parameter | Data type | Default | Subclassed from | Where used |
|---|---|---|---|---|
| P_SHPG_AGNT_NBR | default (CHAR) / OLB | default/OLB | P_SHPG_AGNT_NBR | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| P_CTRL_LAST_EXEC_CD | default (CHAR) / OLB | default/OLB | P_CTRL_LAST_EXEC_CD | PU EXECUTE_FUNCTION |
| P_BANK_CD | default (CHAR) / OLB | default/OLB | P_BANK_CD | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| P_BANK_BRNCH_CD | default (CHAR) / OLB | default/OLB | P_BANK_BRNCH_CD | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| P_BRKR_PORT_CD | default (CHAR) / OLB | default/OLB | P_BRKR_PORT_CD | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| P_LIC_TYPE | default (CHAR) / OLB | default/OLB | P_LIC_TYPE | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| P_BRKR_NBR | default (CHAR) / OLB | default/OLB | P_BRKR_NBR | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| P_CLASS_CD | default (CHAR) / OLB | default/OLB | P_CLASS_CD | BL_ITEM_ENTRIES.ENTRD_WT.WHEN-VALIDATE-ITEM, BL_ITEM_ENTRIES.WHEN-CREATE-RECORD, FORM.WHEN-NEW-FORM-INSTANCE, PU EDI_MSG_LOV, PU EXECUTE_FUNCTION, PU FOR_EDI_MSG, PU PRINT_REPORT |
| P_JOB_ID | default (CHAR) / OLB | default/OLB | P_JOB_ID | PU EDI_MSG_LOV, PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| P_CURRENT_ITEM | default (CHAR) / OLB | default/OLB | P_CURRENT_ITEM | FORM.WHEN-TIMER-EXPIRED |
| P_GROUP_CD | default (CHAR) / OLB | default/OLB | P_GROUP_CD | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| P_USER_TYPE | default (CHAR) / OLB | default/OLB | P_USER_TYPE | PU EDI_MSG_LOV, PU EXECUTE_FUNCTION, PU FOR_EDI_MSG, PU PRINT_REPORT |
| P_PORT_TYPE | default (CHAR) / OLB | default/OLB | P_PORT_TYPE | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| P_CURR_PORT_CD | default (CHAR) / OLB | default/OLB | P_CURR_PORT_CD | FORM.WHEN-NEW-FORM-INSTANCE, PU CHECK_EDI_MSG_LOV, PU CHECK_EDI_MSG_TIMER, PU CHECK_TIMEOUT, PU EXECUTE_FUNCTION, PU FOR_EDI_MSG, PU PRINT_REPORT, VSSL_BL_ITEMS.WHEN-CREATE-RECORD |
| P_MODULE_ID | default (CHAR) / OLB | default/OLB | P_MODULE_ID | FORM.WHEN-NEW-FORM-INSTANCE |
| P_MODULE_NAME | default (CHAR) / OLB | default/OLB | P_MODULE_NAME | FORM.KEY-DUPREC, FORM.KEY-EDIT, FORM.KEY-F5, FORM.WHEN-NEW-FORM-INSTANCE, FORM.WHEN-WINDOW-ACTIVATED, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED, TOOLBAR.RE_ENTER_QUERY.WHEN-BUTTON-PRESSED, TOOLBAR.SAVE.WHEN-BUTTON-PRESSED |
| P_APPLICATION_NAME | default (CHAR) / OLB | default/OLB | P_APPLICATION_NAME | – |
| P_USER_ID | default (CHAR) / OLB | default/OLB | P_USER_ID | FORM.WHEN-NEW-FORM-INSTANCE, PU EDI_MSG_LOV, PU EXECUTE_FUNCTION, PU FOR_EDI_MSG, PU PRINT_REPORT |
| P_WS_ID | default (CHAR) / OLB | default/OLB | P_WS_ID | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| P_USER_NAME | default (CHAR) / OLB | default/OLB | P_USER_NAME | FORM.KEY-DUPREC, FORM.KEY-EDIT, FORM.KEY-F5, FORM.WHEN-WINDOW-ACTIVATED, PU EDI_MSG_LOV, PU EXECUTE_FUNCTION, PU PRINT_REPORT, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED, TOOLBAR.RE_ENTER_QUERY.WHEN-BUTTON-PRESSED, TOOLBAR.SAVE.WHEN-BUTTON-PRESSED |
| CG$STARTUP_MODE | default (CHAR) / OLB | NORMAL | – | – |

### 12.1 :GLOBAL variables (16)

| Global | Read in | Written in |
|---|---|---|
| BL_SEQ | PU CALL_MFST_BLS_LOV | PU CALL_MFST_BLS_LOV |
| CG$HP_HFILE | BL_ITEM_ENTRIES.KEY-HELP, FORM.KEY-HELP, VSSL_BL_ITEMS.KEY-HELP | BL_ITEM_ENTRIES.KEY-HELP, FORM.KEY-HELP, VSSL_BL_ITEMS.KEY-HELP |
| CG$HP_HPATH | BL_ITEM_ENTRIES.KEY-HELP, FORM.KEY-HELP, VSSL_BL_ITEMS.KEY-HELP | FORM.PRE-FORM |
| CG$QUERY_MODE | FORM.KEY-MENU, FORM.ON-POPULATE-DETAILS, FORM.WHEN-NEW-BLOCK-INSTANCE, PU CG$WHEN_NEW_FORM_INSTANCE | PU CG$WHEN_NEW_FORM_INSTANCE |
| CURRENT_DT | FORM.WHEN-NEW-FORM-INSTANCE | FORM.WHEN-NEW-FORM-INSTANCE |
| CURRENT_VER | FORM.WHEN-NEW-FORM-INSTANCE | FORM.WHEN-NEW-FORM-INSTANCE |
| CURRENT_VERSION | – | FORM.WHEN-NEW-FORM-INSTANCE |
| ENTRY_DT | – | FORM.WHEN-NEW-FORM-INSTANCE |
| ENTRY_SEQ | PU CALL_ENTRD_ITEMS_LOV | FORM.WHEN-NEW-FORM-INSTANCE |
| EXIT | TOOLBAR.EXIT.WHEN-BUTTON-PRESSED | – |
| ITEM_SEQ | PU CALL_BL_ITEMS_LOV | – |
| LAST_QTY | BL_ITEM_ENTRIES.ENTRD_QTY.WHEN-NEW-ITEM-INSTANCE, BL_ITEM_ENTRIES.ENTRD_QTY.WHEN-VALIDATE-ITEM, BL_ITEM_ENTRIES.WHEN-VALIDATE-RECORD | BL_ITEM_ENTRIES.ENTRD_QTY.WHEN-NEW-ITEM-INSTANCE, FORM.WHEN-NEW-FORM-INSTANCE |
| LAST_WT | BL_ITEM_ENTRIES.ENTRD_WT.WHEN-VALIDATE-ITEM, BL_ITEM_ENTRIES.WHEN-VALIDATE-RECORD | BL_ITEM_ENTRIES.ENTRD_WT.WHEN-NEW-ITEM-INSTANCE, FORM.WHEN-NEW-FORM-INSTANCE |
| MFST_DT | VSSL_BL_ITEMS.MFST_NBR.KEY-LISTVAL, VSSL_BL_ITEMS.MFST_NBR.WHEN-VALIDATE-ITEM | – |
| MFST_NBR | VSSL_BL_ITEMS.MFST_NBR.KEY-LISTVAL, VSSL_BL_ITEMS.MFST_NBR.WHEN-VALIDATE-ITEM | – |
| SYSTEM_OBJ | PU EXECUTE_FUNCTION | PU EXECUTE_FUNCTION (DEFAULT_VALUE) |

### 12.2 :SYSTEM variables (14)

| Variable | Used in |
|---|---|
| BLOCK_STATUS | FORM.KEY-CLRBLK, FORM.KEY-CLRREC |
| COORDINATION_OPERATION | FORM.ON-CLEAR-DETAILS |
| CURRENT_FORM | TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED |
| CURSOR_BLOCK | BL_ITEM_ENTRIES.BL_SEQ.KEY-LISTVAL, BL_ITEM_ENTRIES.ENTRD_QTY.KEY-LISTVAL, BL_ITEM_ENTRIES.ENTRD_WT.KEY-LISTVAL, BL_ITEM_ENTRIES.ENTRY_RMRKS.KEY-LISTVAL, BL_ITEM_ENTRIES.ENTRY_SEQ.KEY-LISTVAL, BL_ITEM_ENTRIES.ITEM_SEQ.KEY-LISTVAL … (+31) |
| CURSOR_ITEM | BL_ITEM_ENTRIES.BL_SEQ.KEY-LISTVAL, BL_ITEM_ENTRIES.ENTRD_QTY.KEY-LISTVAL, BL_ITEM_ENTRIES.ENTRD_WT.KEY-LISTVAL, BL_ITEM_ENTRIES.ENTRY_DT.WHEN-VALIDATE-ITEM, BL_ITEM_ENTRIES.ENTRY_RMRKS.KEY-LISTVAL, BL_ITEM_ENTRIES.ENTRY_SEQ.KEY-LISTVAL … (+32) |
| CURSOR_RECORD | BL_ITEM_ENTRIES.BL_SEQ.KEY-LISTVAL, BL_ITEM_ENTRIES.ENTRD_QTY.KEY-LISTVAL, BL_ITEM_ENTRIES.ENTRD_WT.KEY-LISTVAL, BL_ITEM_ENTRIES.ENTRY_RMRKS.KEY-LISTVAL, BL_ITEM_ENTRIES.ENTRY_SEQ.KEY-LISTVAL, BL_ITEM_ENTRIES.ITEM_SEQ.KEY-LISTVAL … (+28) |
| CURSOR_VALUE | BL_ITEM_ENTRIES.ENTRY_DT.WHEN-VALIDATE-ITEM, TITLE.SYSTEM_DATE.WHEN-VALIDATE-ITEM, VSSL_BL_ITEMS.L_DCLTN_DCLTN_DT.WHEN-VALIDATE-ITEM, VSSL_BL_ITEMS.MFST_DT.WHEN-VALIDATE-ITEM |
| FORM_STATUS | FORM.KEY-CLRFRM, TOOLBAR.SAVE.WHEN-BUTTON-PRESSED |
| MASTER_BLOCK | FORM.ON-CLEAR-DETAILS |
| MESSAGE_LEVEL | PU ENTR_ALL_BL_ITEMS |
| MODE | BL_ITEM_ENTRIES.BL_SEQ.KEY-LISTVAL, BL_ITEM_ENTRIES.ENTRD_QTY.KEY-LISTVAL, BL_ITEM_ENTRIES.ENTRD_WT.KEY-LISTVAL, BL_ITEM_ENTRIES.ENTRY_RMRKS.KEY-LISTVAL, BL_ITEM_ENTRIES.ENTRY_SEQ.KEY-LISTVAL, BL_ITEM_ENTRIES.ITEM_SEQ.KEY-LISTVAL … (+32) |
| TRIGGER_BLOCK | FORM.KEY-CLRBLK, FORM.KEY-CLRREC, FORM.KEY-CQUERY, FORM.KEY-ENTQRY, FORM.KEY-EXEQRY, FORM.ON-CLEAR-DETAILS |
| TRIGGER_ITEM | BL_ITEM_ENTRIES.ENTRY_DT.WHEN-VALIDATE-ITEM, TITLE.SYSTEM_DATE.WHEN-VALIDATE-ITEM, VSSL_BL_ITEMS.L_DCLTN_DCLTN_DT.WHEN-VALIDATE-ITEM, VSSL_BL_ITEMS.MFST_DT.WHEN-VALIDATE-ITEM |
| TRIGGER_RECORD | VSSL_BL_ITEMS.POST-QUERY, VSSL_BL_ITEMS.POST-RECORD |


## 13. Menu & Security

### 13.1 Menu and functions

| Property | Value |
|---|---|
| Menu module | `CIC_MENU`; the module is opened from the menu (SC_SYSTEM_OBJECTS entry of SPSS3120); no form passes parameters to it |
| Functions (TMPLT / EXEC_FUNS) | `DSP_ITEM_ENTRS` (entries of the item), `DSP_DT_ENTRS` (entries of the item on the date of the current entry), `DSP_BL_ENTRS` (entries of every item of the BL) → LOV form `LOV_BL_ENTRD_ITEMS`; `ENTR_ALL_BL_ITEMS` (confirm 18-209, COMMIT_FORM, one entry per item of the BL that has none); `ADJ_FUNS` is `NULL` (always enabled) |
| Security | `:PARAMETER.P_CLASS_CD` 19 (customs security: entry location 1 only, not entrable; weight 0 allowed) / 22 (export section: locations 2 / 3, default 3); rights from the f345 page privileges |

## 14. Risk Assessment

| # | Risk | Location | Level | Reason | Proposed APEX approach |
|---|---|---|---|---|---|
| 1 | The master block is a key-entry record that is never saved (POST-RECORD sets QUERY_STATUS); MFST_NBR / BL_SEQ / ITEM_SEQ fill the item by SELECT … INTO | VSSL_BL_ITEMS triggers, DISP_BL_DATA, DISP_ITEM_DATA | Medium | Forms "new record as control block" | native Form region on VSSL_BL_ITEMS (fetch only, key ROWID = `P0_PAGE_PK`); typed keys → DAs (FOS) → Submit EXECUTE_QUERY → ROWID of the item |
| 2 | Remaining balance uses `:GLOBAL.LAST_QTY / LAST_WT` (stored value of the current entry, set in WHEN-NEW-ITEM-INSTANCE) | ENTRD_QTY / ENTRD_WT triggers, BL_ITEM_ENTRIES.WHEN-VALIDATE-RECORD | Medium | per-row client state | the package computes the available quantity / weight per row: ACTL − (entered total − stored value of the row ROWID) |
| 3 | Block lock rules by BL stage / declaration state (18-218 / 995 / 996 / 997, receipt of the declaration) in three triggers with slightly different conditions | ITEM_SEQ.WHEN-VALIDATE-ITEM, VSSL_BL_ITEMS / BL_ITEM_ENTRIES.WHEN-NEW-RECORD-INSTANCE | Medium | duplicated rules | one package function: typed item refused (validation); open item → grid locked (read-only columns + row validation) with the alert text |
| 4 | POST-INSERT sends the Tabadul DECINI message (`EDI_TRG.DATABASE_XML_CREATE`) + activity and runs `FORMS_DDL('COMMIT')` | SADR_INI | Medium | external message, commit inside the trigger | package call after the grid save, no COMMIT (APEX commits); D5 |
| 5 | Lists filtered at run time (MFST_TYPE 2 / 6, ENTRY_LOC_CD by P_CLASS_CD) | WHEN-NEW-FORM-INSTANCE | Low | populate_list | static LOV of the two export manifest types; entry location rule as validation + read-only column (D3) |
| 6 | ENTR_ALL_BL_ITEMS logs every automatic entry with the key of the current item / current entry | PU ENTR_ALL_BL_ITEMS | Low | wrong activity key | key of the inserted entry (D6) |

## 15. Open Questions / Missing Sources

| # | Open question / missing source | Status (2026-12-01) | Why it matters | Needed from |
|---|---|---|---|---|
| 1 | LOV forms `LOV_VSSL_MFSTS`, `LOV_VSSL_BLS`, `LOV_VSSL_BL_ITEMS` | one search page 312001 (BL items of the export manifests of the port, filtered by the header) – D1 | navigation | – |
| 2 | LOV form `LOV_BL_ENTRD_ITEMS` | converted as the read-only list dialog 9014 (functions DSP_*) | functions | – |
| 3 | `NIB.TERMINATE_FUN`, `LIB_USR.PRTL_NEBRAS_SERVICES.BL_PARTS_APPLIED`, `EDI_TRG.DATABASE_XML_CREATE` | NIB library not in the repository; the two DB members are called as in Forms | receipt check / DECINI | DBA (grants) |
| 4 | CIC_AMSG texts 18-209 … 18-218, 18-440, 18-545, 18-570, 18-995 … 18-997 | read at run time by `FORMS_APX.ARABIC_MESSAGE` | messages | – |
| 5 | Deviations D1–D7 (page spec §13) | pending | behaviour | business |
