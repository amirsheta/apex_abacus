# SPSS3140 – Inventory & Migration Risk Assessment

- **Form:** SPSS3140 (Designer module, version 10 DM-364B 25-10-2022): export container entry by the customs gate. The user types a container number (`SEARCH_BLK.SEARCH_CNTNR`); the query-only block `VC` (`VSSL_CNTNRS`, `MFST_TYPE IN (2, 6)`, `CNTNR_STA_CD` 0, newest manifest first) shows the container, the read-only block `VBI` (`VSSL_BL_ITEMS`, 3 rows) its BL items with BL / declaration / importer, and the non-database block `BL_ITEM_ENT` the entry data (date, place, remarks, exit request of the bonded area). The side menu has 2 functions (EXEC_FUNS): `ALLOW_CNTNR_ENTRY` (one `BL_ITEM_ENTRIES` row per item + container movement + activities + Tabadul DECINI) and `DELET_CONTNR_ENTRY` (delete the entries).
- **Source:** `forms/SPSS/SPSS3140_fmb.xml` (frmf2xml output, 321 KB)
- **Target:** Oracle APEX 21.2 on Oracle Database 12.1.0.2, application **203530** (SPSS, built from f345), CLAUDE.md §4b, §4c

## 1. Summary

**Complexity: MEDIUM** · **business logic: MEDIUM** (entry checks of the BL / declaration, delivery-order release, insert / delete of the item entries, activity log, Tabadul message) · **Effort ESTIMATE: 2 developer-days** (converted 2026-12-02, not compiled / imported)

### 1.1 Counts

| Object | Count | Notes |
|---|---|---|
| Blocks | 8 | 2 base-table query-only: `VC` (VSSL_CNTNRS, 1 row), `VBI` (VSSL_BL_ITEMS, 3 rows); 2 control: `SEARCH_BLK`, `BL_ITEM_ENT` (non-database); OLB frame TITLE, EDI_MSG, LSIDE, TOOLBAR |
| Items | 125 | SEARCH_BLK 1, VC 9, VBI 24, BL_ITEM_ENT 10, frame 81 |
| Triggers | 262 (96 with code) | Form 33 · Block 18 · Item 211; most are OLB frame / Designer KEY-LISTVAL guards |
| Trigger PL/SQL lines | 2,703 total / 1,831 active | business ≈ 330 active lines (KEY-NEXT-ITEM, VC.POST-QUERY, WHEN-LIST-CHANGED) |
| Program units | 31 | 1,512 total / 1,000 active; business: `EXEC_FUNS`, `DO_INSERT_IN_BL_IT_ENTRY`, `DEL_BL_IT_ENTRY`, `CHECK_BEFORE_INSERT`, `SADR_INI`, `CALL_OUT_REQ_NBR_LOV`, `CALL_OUT_ITEMS_LOV` (≈ 480 lines) |
| Relations | 0 | VBI is joined to VC by the Designer block synchronisation (join in the block comment) |
| LOVs / record groups | 5 / 5 | Designer LOVs of query-only / hidden items; EXIT_REQ_NBR calls the LOV forms LOV_BA_OUT_REQS / LOV_BA_OUT_ITEMS |
| Canvases / Windows | 5 / 1 | CG$PAGE_1 + OLB frame canvases |
| Module parameters | 21 | frame parameters only (no caller parameter) |
| Alerts / visual attributes | 10 / 51 | OLB alerts |
| Attached libraries | 17 | CIC_LIB (STR, HIJDATE, INTRFACE, ACTIVITY), CIC_AMSG, TMPLT, NIB, CGBS$ … |

### 1.2 Complexity rubric

| Metric | Value | Category |
|---|---|---|
| Data blocks | 2 base-table + 2 control | Simple |
| Triggers | 96 with code | Medium |
| Lines of PL/SQL | ≈ 810 business lines | Medium |
| Master–detail | 2 levels (container → items) | Simple |
| Called forms / libraries | 2 LOV forms (one missing) | Medium |
| Special features | DML from program units on the side menu, customs settings, Tabadul EDI message, container movement | Medium |

## 2. Module header

| Property | Value |
|---|---|
| Form name | SPSS3140 |
| Title | SPSS3140 |
| First navigation block | SEARCH_BLK |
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
  SPSS3140

MODIFIED
  APPDEV248       21/06/26  13:48 created by Form Generator for
                                  Form Builder Version 6.0.3.11.0

Repository APPLICATION SYSTEM
  SEA&DRY_SHPMT Version 1

PURPOSE
  To support Functions: SPSS8720

MODULE DESCRIPTION
.
استعراض وصف بضائع داخل الحاوية

MODULE NOTES
Developed by Application Design Transformer from Function SPSS8720
Candidate Module because it is an elementary Function
Identified as a screen because response required is immediate
.
.


TABLE USAGES
  BASE   VSSL_CNTNRS                   SEL
  BASE   VSSL_BL_ITEMS                 SEL

WARNINGS - 21/06/26  13:48
  01280: display length = 8, item length = 7;
  01196: Column Usage VSSL_CNTNRS.MFST_DT has display length 12 but
         format of length 10
  01280: display length = 12, item length = 2;
  01280: display length = 12, item length = 5;
  01242: VSSL_CNTNRS.CNTNR_MRK enabled and navigable to allow
         scrolling on queried values
  01242: CNTNR_TYPES.CNTNR_TYPE enabled and navigable to allow
         scrolling on queried values
  01242: VSSL_BL_ITEMS.ITEM_SEQ enabled and navigable to allow
         scrolling on queried values
  01242: VSSL_BL_ITEMS.BL_SEQ enabled and navigable to allow
         scrolling on queried values
  01242: VSSL_BLS.BL_NBR enabled and navigable to allow scrolling
         on queried values
  01242: VSSL_BL_ITEMS.ITEM_GDS_DESC enabled and navigable to allow
         scrolling on queried values
  01242: DECLARATIONS.DCLTN_NBR enabled and navigable to allow
         scrolling on queried values
  01242: IMPORTERS.ARBC_IMPR_NAME enabled and navigable to allow
         scrolling on queried values
  01196: Column Usage . has display length 23 but format of length
         19
  01196: Column Usage . has display length 23 but format of length
         19
  01001: No PL/SQL block text for button item  BL_ITEM_ENT.BTN_LOV;
         Button has no functionality.
  01196: Column Usage . has display length 12 but format of length
         10
  01427: FK VBI_VC_FK considered mandatory in order to link blocks
         based on tables VSSL_BL_ITEMS and VSSL_CNTNRS

*******************************************************************
```


## 3. Blocks

> Properties absent from the XML are Forms defaults **or inherited from the object library** (`ParentModule`/`ParentName`). The .olb is not available, so such values are shown as `default/OLB`.

| Block | Base table / Query data source | DML target | Type | Records displayed | Records buffered | WHERE clause | ORDER BY | Insert | Update | Delete | Query | Canvas(es) | Subclassed from |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| TITLE | – | – | control (non-DB) | default/OLB | default/OLB | – | – | default/OLB | default/OLB | default/OLB | default/OLB | – | CIC_OLB.olb:TITLE |
| EDI_MSG | – | – | control (non-DB) | default/OLB | default/OLB | – | – | default/OLB | default/OLB | default/OLB | default/OLB | – | CIC_OLB.olb:EDI_MSG |
| LSIDE | – | – | control (non-DB) | default/OLB | default/OLB | – | – | default/OLB | default/OLB | default/OLB | default/OLB | – | CIC_OLB.olb:LSIDE |
| TOOLBAR | – | – | control (non-DB) | default/OLB | default/OLB | – | – | default/OLB | default/OLB | default/OLB | default/OLB | – | CIC_OLB.olb:TOOLBAR |
| SEARCH_BLK | – | – | control (non-DB) | default/OLB | 4 | – | – | default/OLB | default/OLB | default/OLB | default/OLB | CG$PAGE_1 | cic_olb.olb:CGSO$BLOCK_CT |
| VC | VSSL_CNTNRS | same as query source (default) | base-table | default/OLB | 4 | WHERE   ( VSSL_CNTNRS.CNTNR_MRK like :SEARCH_CNTNR AND VSSL_CNTNRS.MFST_TYPE IN (2,6) AND NVL(VSSL_CNTNRS.CNTNR_STA_CD,0) IN (0 , NULL) ) | ORDER BY MFST_DT DESC | false | false | false | default/OLB | CG$PAGE_1 | cic_olb.olb:CGSO$BLOCK |
| VBI | VSSL_BL_ITEMS | same as query source (default) | base-table | 3 | 6 | – | – | false | false | false | default/OLB | CG$PAGE_1 | cic_olb.olb:CGSO$BLOCK_MR |
| BL_ITEM_ENT | – | – | control (non-DB) | default/OLB | 4 | – | – | default/OLB | default/OLB | default/OLB | default/OLB | CG$PAGE_1 | cic_olb.olb:CGSO$BLOCK_CT |

Block `SEARCH_BLK` comment (decoded):

```text
*******************************************************************

BLOCK NAME
  SEARCH_BLK

TABLE COMMENT


TABLE USAGES
  LOOKUP

TUI DESCRIPTION


*******************************************************************
```

Block `VC` comment (decoded):

```text
*******************************************************************

BLOCK NAME
  VC

TABLE COMMENT


TABLE USAGE COMMENT
  Autogenerated by App Des Transformer.

TABLE USAGES
  BASE   VSSL_CNTNRS                   SEL
  ...    MFST_NBR                      SEL
  ...    MFST_DT                       SEL
  ...    MFST_TYPE                     SEL
  ...    CNTNR_SEQ                     SEL
  ...    CNTNR_MRK                     SEL
  ...    PORT_CD                       SEL
  ...    CNTNR_TYPE_CD                 SEL

TUI DESCRIPTION


*******************************************************************
```

Block `VBI` comment (decoded):

```text
*******************************************************************

BLOCK NAME
  VBI

TABLE COMMENT


TABLE USAGE COMMENT
  Autogenerated by App Des Transformer.

TABLE USAGES
  BASE   VSSL_BL_ITEMS                 SEL
  ...    ACTL_QTY                      SEL
  ...    ACTL_WGT                      SEL
  ...    ITEM_SEQ                      SEL
  ...    BL_SEQ                        SEL
  ...    PORT_CD                       SEL
  ...    MFST_TYPE
  ...    MFST_NBR                      SEL
  ...    MFST_DT                       SEL
  ...    CNTNR_SEQ                     SEL         NUL
  ...    ITEM_GDS_DESC                 SEL

JOIN CONDITION
  VBI.PORT_CD2 = VC.PORT_CD3
  VBI.MFST_TYPE2 = VC.MFST_TYPE3
  VBI.MFST_NBR2 = VC.MFST_NBR3
  VBI.MFST_DT2 = VC.MFST_DT3
  VBI.CNTNR_SEQ = VC.CNTNR_SEQ2

TUI DESCRIPTION


*******************************************************************
```

Block `BL_ITEM_ENT` comment (decoded):

```text
*******************************************************************

BLOCK NAME
  BL_ITEM_ENT

TABLE COMMENT


TABLE USAGES
  LOOKUP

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

### 4.5 Block `SEARCH_BLK` (1 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | SEARCH_CNTNR | – | CGSO$CHAR_EN_CAP | – | – | – | false | true | – | – | – | CG$PAGE_1 | – | – | رقم الحاوية | – | أدخل رقم الحاوية المطلوب استعراض بضائعها |

### 4.6 Block `VC` (9 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | MFST_NBR3 | – | CGSO$NUMBER_ARB_WT_DO | – | 7 | MFST_NBR | – | false | CGFK$VC_MFST_NBR3 | – | – | CG$PAGE_1 | – | ·/·/true | مانفيست | – | رقم المانفيست - list of values available |
| 2 | MFST_DT3 | – | CGSO$HDATE_ARB | – | – | MFST_DT | – | false | – | – | – | CG$PAGE_1 | – | false/false/· | تاريخ مانفيست | – | تاريخ المانفيست |
| 3 | MFST_TYPE3 | – | CGSO$CHAR_ARB | Number | 2 | MFST_TYPE | – | false | – | 1 | – | – | false | false/false/· | نوعه | – | Enter value for نوعه |
| 4 | MEAN_MFST_TYPE3 | – | CGSO$CHAR_EN_DO_MLINE | – | 26 | – | false | – | CGDV$VC_MEAN_MFST_TYPE3 | – | – | CG$PAGE_1 | – | true/true/· | نوعه | – | - list of values available |
| 5 | CNTNR_SEQ2 | – | CGSO$NUMBER_ARB_WT_DO | – | 5 | CNTNR_SEQ | – | false | – | – | – | CG$PAGE_1 | – | ·/·/true | تاريخ حاوية | – | مسلسل الحاوية |
| 6 | CNTNR_MRK | – | CGSO$CHAR_EN_DO_MLINE | – | 25 | CNTNR_MRK | – | false | – | – | – | CG$PAGE_1 | – | ·/·/true | رقم الحاوية | – | العلامة المميزة |
| 7 | PORT_CD3 | – | CGSO$NUMBER_MD | – | 4 | PORT_CD | – | false | – | – | – | – | false | false/false/false | رمز الجمرك التسجيل | – | رمز الجمرك التسجيل |
| 8 | L_CNTT_CNTNR_TYPE | – | CGSO$CHAR_ARB_DO | – | 40 | – | false | false | CGFK$VC_L_CNTT_CNTNR_TYPE | – | – | CG$PAGE_1 | – | ·/·/true | نوع الحاوية | – | نوع الحاوية - list of values available |
| 9 | CNTNR_TYPE_CD | – | CGSO$NUMBER_MD | – | 3 | CNTNR_TYPE_CD | – | false | – | – | – | – | false | false/false/false | رمز نوع الحاوية | – | رمز نوع الحاوية |

### 4.7 Block `VBI` (25 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | ACTL_QTY | – | CGSO$NUMBER_MR_MD | – | 18 | ACTL_QTY | – | false | – | – | – | – | false | false/false/false | الكمية الفعلية | – | وزن الصنف الوارد فعليا |
| 2 | ACTL_WGT | – | CGSO$NUMBER_MR_MD | – | 18 | ACTL_WGT | – | false | – | – | – | – | false | false/false/false | الوزن الفعلي | – | وزن الصنف الفعلي |
| 3 | DCLTN_DCLTN_STA_CD | – | CGSO$NUMBER_MR_MD | – | 3 | – | false | false | – | – | – | – | false | false/false/false | حالة البيان | – | – |
| 4 | ITEM_SEQ2 | – | CGSO$NUMBER_MR_MD | – | 5 | ITEM_SEQ | – | false | – | – | – | CG$PAGE_1 | – | false/false/· | صنف | – | المسلسل بالبوليصة |
| 5 | BL_SEQ2 | – | CGSO$NUMBER_MR_MD | – | 10 | BL_SEQ | – | false | – | – | – | CG$PAGE_1 | – | false/false/· | ت. البوليصة | – | مسلسل البوليصة |
| 6 | PORT_CD2 | – | CGSO$NUMBER_MR_MD | – | 4 | PORT_CD | – | false | – | – | – | – | false | false/false/false | رمز الجمرك | VC.PORT_CD3 | رمز الجمرك |
| 7 | MFST_TYPE2 | – | CGSO$NUMBER_MR_MD | – | 2 | MFST_TYPE | – | false | CGDV$VBI_MFST_TYPE2 | – | – | – | false | false/false/false | نوع المانفيست | VC.MFST_TYPE3 | - list of values available |
| 8 | MFST_NBR2 | – | CGSO$NUMBER_MR_MD | – | 7 | MFST_NBR | – | false | – | – | – | – | false | false/false/false | رقم المانفيست | VC.MFST_NBR3 | رقم المانفيست |
| 9 | MFST_DT2 | – | CGSO$DATE_MR_MD | – | – | MFST_DT | – | false | – | – | – | – | false | false/false/false | تاريخ المانفيست | VC.MFST_DT3 | تاريخ المانفيست |
| 10 | L_VB_BL_NBR | – | CGSO$CHAR_EN | – | 25 | – | false | false | CGFK$VBI_L_VB_BL_NBR | – | – | CG$PAGE_1 | – | false/false/· | رقم البوليصة | – | الرقم الأصلي للبوليصة - list of values available |
| 11 | L_CTRY_CRTY_ARBC_NAME | – | CGSO$CHAR_MR_MD | – | 50 | – | false | false | – | – | – | – | false | false/false/false | بلد الشحن | – | اسم الدولة عربي |
| 12 | CNTNR_SEQ | – | CGSO$NUMBER_MR | – | 5 | CNTNR_SEQ | – | – | – | – | – | – | false | false/false/false | مسلسل الحاوية | VC.CNTNR_SEQ2 | مسلسل الحاوية |
| 13 | L_VB_CTRY_CD | – | CGSO$NUMBER_MR_MD | – | 4 | – | false | false | – | – | – | – | false | false/false/false | رمز الدولة | – | رمز الدولة |
| 14 | L_FP_PORT_ENG_NAME | – | CGSO$CHAR_EN | – | 40 | – | false | false | – | – | – | – | false | false/false/false | ميناء الشحن | – | اسم الميناء انجليزي |
| 15 | ITEM_GDS_DESC | – | CGSO$CHAR_MR_DO | – | 200 | ITEM_GDS_DESC | – | false | – | – | – | CG$PAGE_1 | – | – | وصف البضاعة حسب الشحن | – | وصف الصنف |
| 16 | DCLTN_DCLTN_NBR | – | CGSO$NUMBER_MR_MD | – | 11 | – | false | false | – | – | – | CG$PAGE_1 | – | false/false/false | رقم البيان | – | رقم بيان الاستيراد |
| 17 | DCLTN_DCLTN_DT | – | CGSO$HDATE_ARB | – | – | – | false | false | – | – | – | CG$PAGE_1 | – | false/false/false | تاريخ البيان | – | تاريخ بيان الاستيراد - هجري |
| 18 | IMP2_ARBC_IMPR_NAME | – | CGSO$CHAR_MR_DO | – | 200 | – | false | false | – | – | – | CG$PAGE_1 | – | ·/·/false | اسم المستورد | – | الاسم العربي للمستورد |
| 19 | DCLTN_PRINT_CNT | – | CGSO$NUMBER_MR_MD | – | 4 | – | false | false | – | – | – | – | false | false/false/false | عدد مرات الطباعة | – | – |
| 20 | DCLTN_AGENT_NBR | – | CGSO$NUMBER_MR_MD | – | 11 | – | false | false | – | – | – | – | false | false/false/false | مسلسل الشركة الوسيطة | – | – |
| 21 | DCLTN_EDI_STA_CD | – | CGSO$NUMBER_MR_MD | – | 3 | – | false | false | – | 0 | – | – | false | false/false/false | Edi Sta Cd | – | – |
| 22 | L_VB_FRGN_PORT_TYPE_CD | – | CGSO$CHAR_MR_MD | – | 1 | – | false | false | – | – | – | – | false | false/false/false | نوع المنفذ | – | رمز نوع الميناء |
| 23 | L_VB_FRGN_PORT_CD | – | CGSO$CHAR_MR_MD | – | 3 | – | false | false | – | – | – | – | false | false/false/false | رمز المنفذ | – | رمز  الميناء |
| 24 | L_VB_BL_STG_CD | – | CGSO$NUMBER_MR_MD | – | 2 | – | false | false | – | 1 | – | – | false | false/false/false | مرحلة البوليصة | – | – |
| 25 | L_VB_DCLTN_ISN | – | CGSO$NUMBER_MR_MD | – | 11 | – | false | false | – | – | – | – | false | false/false/false | الرقم المبدئي للبيان | – | – |

### 4.8 Block `BL_ITEM_ENT` (10 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | ENTRY_DT | – | CGSO$HDATE_ARB_DO | – | – | – | false | true | – | – | mi-mm-yyyy | CG$PAGE_1 | – | ·/false/false | تاريخ الادخـــــال | – | Enter value for تاريخ الادخـــــال |
| 2 | ENTRY_LOC_CD | – | CGSO$POP_CT | – | – | – | – | true | – | 1 | – | CG$PAGE_1 | – | ·/false/false | جهة الادخال | – | 1=البوابة الجمركية; 2=المتروكات; 3=الساحة الجمركية; 4=منطقة الايداع |
| 3 | ENTRY_TYPE_CD | – | CGSO$COMBO | – | – | – | false | false | – | 1 | – | – | – | false/false/false | نوع الادخـــــال | – | 1=حاوية كاملة; 2=طرود; 3=شحنة سائلة; 4=سايب; 5=وحدة |
| 4 | ENTRY_RMRKS | – | CGSO$CHAR_ARB | – | – | – | false | – | – | – | – | CG$PAGE_1 | – | ·/·/false | ملاحظــــــــــــات | – | Enter value for ملاحظــــــــــــات |
| 5 | OPERATION_YARD_IN | – | CGSO$GDATE_ARB | Datetime | 19 | – | false | – | – | – | DD-MM-RRRR HH24:MI:SS | CG$PAGE_1 | – | false/false/· | وقت دخول ساحة المشعل | – | Enter value for وقت دخول ساحة المشعل |
| 6 | OPERATION_YARD_OUT | – | CGSO$GDATE_ARB | Datetime | 19 | – | false | false | – | – | DD-MM-RRRR HH24:MI:SS | CG$PAGE_1 | – | false/false/· | وقت تحميل الحاوية | – | Enter value for وقت تحميل الحاوية |
| 7 | EXIT_REQ_NBR | – | CGSO$CHAR_ARB | – | – | – | false | – | – | – | – | CG$PAGE_1 | – | ·/·/false | طلب الاخراج | – | Enter value for طلب الاخراج |
| 8 | BTN_LOV | – | CGSO$LOV_BUT | – | 2 | – | false | – | – | – | – | CG$PAGE_1 | – | – | – | – | – |
| 9 | EXIT_REQ_DT | – | CGSO$HDATE_ARB | – | – | – | false | – | – | – | – | CG$PAGE_1 | – | ·/·/false | تاريخ الاخراج | – | Enter value for تاريخ الاخراج |
| 10 | OUT_ITEM_SEQ | – | CGSO$CHAR_ARB | – | – | – | false | – | – | – | – | CG$PAGE_1 | – | ·/·/false | مسلسل الصنف | – | Enter value for مسلسل الصنف |


## 5. Relations (master–detail)

**None.** The XML contains 0 `<Relation>` elements. Base-table block(s): `VC`, `VBI`; the other 6 are control blocks.

## 6. Triggers


### 6.0 Trigger index

| # | Level | Owner | Trigger | Lines (total / active) | Exec. hierarchy | Source | Program units called |
|---|---|---|---|---|---|---|---|
| 1 | Form | FORM | KEY-EDIT | 21 / 1 | default (Override) | XML | – |
| 2 | Form | FORM | KEY-DUPREC | 10 / 1 | default (Override) | XML | – |
| 3 | Form | FORM | PRE-FORM | 36 / 10 | default (Override) | XML | – |
| 4 | Form | FORM | WHEN-NEW-FORM-INSTANCE | 162 / 24 | default (Override) | XML | CG$WHEN_NEW_FORM_INSTANCE |
| 5 | Form | FORM | WHEN-WINDOW-ACTIVATED | 29 / 1 | default (Override) | XML | – |
| 6 | Form | FORM | KEY-ENTQRY | 53 / 8 | default (Override) | XML | – |
| 7 | Form | FORM | ON-ERROR | 39 / 1 | default (Override) | XML | – |
| 8 | Form | FORM | ON-MESSAGE | 34 / 1 | default (Override) | XML | – |
| 9 | Form | FORM | KEY-CLRBLK | 28 / 10 | default (Override) | XML | – |
| 10 | Form | FORM | KEY-DELREC | 25 / 1 | default (Override) | XML | – |
| 11 | Form | FORM | KEY-F5 | 22 / 1 | default (Override) | XML | – |
| 12 | Form | FORM | KEY-F4 | 0 / 0 | default (Override) | MISSING SOURCE (OLB KEY-F4) | – |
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
| 34 | Item | TITLE.CGSO$CHAR_ARB_ED | KEY-LISTVAL | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 35 | Item | TITLE.CGSO$CHAR_ARB_DO_ENB_Y | KEY-LISTVAL | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 36 | Item | TITLE.CGSO$CHAR_ARB_MLINE | KEY-LISTVAL | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 37 | Item | TITLE.CGSO$CHAR_ARB | KEY-LISTVAL | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 38 | Item | TITLE.CGSO$CHAR_ARB_DO | KEY-LISTVAL | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 39 | Item | TITLE.SYSTEM_DATE | WHEN-VALIDATE-ITEM | 13 / 12 | default (Override) | XML | – |
| 40 | Item | EDI_MSG.EDI_MSG_LOVE_BUT | WHEN-BUTTON-PRESSED | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 41 | Item | LSIDE.FN1 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 42 | Item | LSIDE.FN1 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 43 | Item | LSIDE.FN1 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 44 | Item | LSIDE.FN50 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 45 | Item | LSIDE.FN50 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 46 | Item | LSIDE.FN50 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 47 | Item | LSIDE.FN2 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 48 | Item | LSIDE.FN2 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 49 | Item | LSIDE.FN2 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 50 | Item | LSIDE.FN49 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 51 | Item | LSIDE.FN49 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 52 | Item | LSIDE.FN49 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 53 | Item | LSIDE.FN3 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 54 | Item | LSIDE.FN3 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 55 | Item | LSIDE.FN3 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 56 | Item | LSIDE.FN48 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 57 | Item | LSIDE.FN48 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 58 | Item | LSIDE.FN48 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 59 | Item | LSIDE.FN4 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 60 | Item | LSIDE.FN4 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 61 | Item | LSIDE.FN4 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 62 | Item | LSIDE.FN47 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 63 | Item | LSIDE.FN47 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 64 | Item | LSIDE.FN47 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 65 | Item | LSIDE.FN5 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 66 | Item | LSIDE.FN5 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 67 | Item | LSIDE.FN5 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 68 | Item | LSIDE.FN46 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 69 | Item | LSIDE.FN46 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 70 | Item | LSIDE.FN46 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 71 | Item | LSIDE.FN6 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 72 | Item | LSIDE.FN6 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 73 | Item | LSIDE.FN6 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 74 | Item | LSIDE.FN45 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 75 | Item | LSIDE.FN45 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 76 | Item | LSIDE.FN45 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 77 | Item | LSIDE.FN7 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 78 | Item | LSIDE.FN7 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 79 | Item | LSIDE.FN7 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 80 | Item | LSIDE.FN44 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 81 | Item | LSIDE.FN44 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 82 | Item | LSIDE.FN44 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 83 | Item | LSIDE.FN8 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 84 | Item | LSIDE.FN8 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 85 | Item | LSIDE.FN8 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 86 | Item | LSIDE.FN43 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 87 | Item | LSIDE.FN43 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 88 | Item | LSIDE.FN43 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 89 | Item | LSIDE.FN9 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 90 | Item | LSIDE.FN9 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 91 | Item | LSIDE.FN9 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 92 | Item | LSIDE.FN42 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 93 | Item | LSIDE.FN42 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 94 | Item | LSIDE.FN42 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 95 | Item | LSIDE.FN10 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 96 | Item | LSIDE.FN10 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 97 | Item | LSIDE.FN10 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 98 | Item | LSIDE.FN41 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 99 | Item | LSIDE.FN41 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 100 | Item | LSIDE.FN41 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 101 | Item | LSIDE.FN11 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 102 | Item | LSIDE.FN11 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 103 | Item | LSIDE.FN11 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 104 | Item | LSIDE.FN40 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 105 | Item | LSIDE.FN40 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 106 | Item | LSIDE.FN40 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 107 | Item | LSIDE.FN12 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 108 | Item | LSIDE.FN12 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 109 | Item | LSIDE.FN12 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 110 | Item | LSIDE.FN39 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 111 | Item | LSIDE.FN39 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 112 | Item | LSIDE.FN39 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 113 | Item | LSIDE.FN13 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 114 | Item | LSIDE.FN13 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 115 | Item | LSIDE.FN13 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 116 | Item | LSIDE.FN38 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 117 | Item | LSIDE.FN38 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 118 | Item | LSIDE.FN38 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 119 | Item | LSIDE.FN14 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 120 | Item | LSIDE.FN14 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 121 | Item | LSIDE.FN14 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 122 | Item | LSIDE.FN37 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 123 | Item | LSIDE.FN37 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 124 | Item | LSIDE.FN37 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 125 | Item | LSIDE.FN15 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 126 | Item | LSIDE.FN15 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 127 | Item | LSIDE.FN15 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 128 | Item | LSIDE.FN36 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 129 | Item | LSIDE.FN36 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 130 | Item | LSIDE.FN36 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 131 | Item | LSIDE.FN16 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 132 | Item | LSIDE.FN16 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 133 | Item | LSIDE.FN16 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 134 | Item | LSIDE.FN17 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 135 | Item | LSIDE.FN17 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 136 | Item | LSIDE.FN17 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 137 | Item | LSIDE.FN34 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 138 | Item | LSIDE.FN34 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 139 | Item | LSIDE.FN34 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 140 | Item | LSIDE.FN35 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 141 | Item | LSIDE.FN35 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 142 | Item | LSIDE.FN35 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 143 | Item | LSIDE.FN18 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 144 | Item | LSIDE.FN18 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 145 | Item | LSIDE.FN18 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 146 | Item | LSIDE.FN33 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 147 | Item | LSIDE.FN33 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 148 | Item | LSIDE.FN33 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 149 | Item | LSIDE.FN19 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 150 | Item | LSIDE.FN19 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 151 | Item | LSIDE.FN19 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 152 | Item | LSIDE.FN32 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 153 | Item | LSIDE.FN32 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 154 | Item | LSIDE.FN32 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 155 | Item | LSIDE.FN20 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 156 | Item | LSIDE.FN20 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 157 | Item | LSIDE.FN20 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 158 | Item | LSIDE.FN31 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 159 | Item | LSIDE.FN31 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 160 | Item | LSIDE.FN31 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 161 | Item | LSIDE.FN21 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 162 | Item | LSIDE.FN21 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 163 | Item | LSIDE.FN21 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 164 | Item | LSIDE.FN30 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 165 | Item | LSIDE.FN30 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 166 | Item | LSIDE.FN30 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 167 | Item | LSIDE.FN22 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 168 | Item | LSIDE.FN22 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 169 | Item | LSIDE.FN22 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 170 | Item | LSIDE.FN29 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 171 | Item | LSIDE.FN29 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 172 | Item | LSIDE.FN29 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 173 | Item | LSIDE.FN23 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 174 | Item | LSIDE.FN23 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 175 | Item | LSIDE.FN23 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 176 | Item | LSIDE.FN28 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 177 | Item | LSIDE.FN28 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 178 | Item | LSIDE.FN28 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 179 | Item | LSIDE.FN24 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 180 | Item | LSIDE.FN24 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 181 | Item | LSIDE.FN24 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 182 | Item | LSIDE.FN27 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 183 | Item | LSIDE.FN27 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 184 | Item | LSIDE.FN27 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 185 | Item | LSIDE.FN25 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 186 | Item | LSIDE.FN25 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 187 | Item | LSIDE.FN25 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 188 | Item | LSIDE.FN26 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 189 | Item | LSIDE.FN26 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 190 | Item | LSIDE.FN26 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 191 | Block | TOOLBAR | KEY-DOWN | 3 / 3 | default (Override) | XML | – |
| 192 | Block | TOOLBAR | KEY-UP | 3 / 3 | default (Override) | XML | – |
| 193 | Block | TOOLBAR | KEY-NEXT-ITEM | 10 / 10 | default (Override) | XML | EXECUTE_FUNCTION |
| 194 | Item | TOOLBAR.SAVE | WHEN-BUTTON-PRESSED | 15 / 12 | default (Override) | XML | – |
| 195 | Item | TOOLBAR.CLEAR_ALL | WHEN-BUTTON-PRESSED | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 196 | Item | TOOLBAR.EXIT | WHEN-BUTTON-PRESSED | 19 / 15 | default (Override) | XML | – |
| 197 | Item | TOOLBAR.EXIT1 | WHEN-BUTTON-PRESSED | 42 / 38 | default (Override) | XML | – |
| 198 | Item | TOOLBAR.ENTER | WHEN-BUTTON-PRESSED | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 199 | Item | TOOLBAR.EXECUTE | WHEN-BUTTON-PRESSED | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 200 | Item | TOOLBAR.REMOVE | WHEN-BUTTON-PRESSED | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 201 | Item | TOOLBAR.LIST_VALUE | WHEN-BUTTON-PRESSED | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 202 | Item | TOOLBAR.HELP | WHEN-BUTTON-PRESSED | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 203 | Item | TOOLBAR.LAST_REC | WHEN-BUTTON-PRESSED | 1 / 1 | default (Override) | XML | – |
| 204 | Item | TOOLBAR.RE_ENTER_QUERY | WHEN-BUTTON-PRESSED | 6 / 6 | default (Override) | XML | – |
| 205 | Item | TOOLBAR.FIRST_REC | WHEN-BUTTON-PRESSED | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 206 | Item | TOOLBAR.PAGE_UP | WHEN-BUTTON-PRESSED | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 207 | Item | TOOLBAR.PAGE_DOWN | WHEN-BUTTON-PRESSED | 1 / 1 | default (Override) | XML | – |
| 208 | Item | TOOLBAR.FUN_BUT | WHEN-MOUSE-UP | 15 / 12 | default (Override) | XML | – |
| 209 | Item | TOOLBAR.FUN_BUT | WHEN-MOUSE-DOWN | 13 / 10 | default (Override) | XML | ADJ_FUNS |
| 210 | Block | SEARCH_BLK | KEY-HELP | 18 / 16 | default (Override) | XML | – |
| 211 | Item | SEARCH_BLK.SEARCH_CNTNR | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 212 | Item | SEARCH_BLK.SEARCH_CNTNR | KEY-NEXT-ITEM | 106 / 87 | default (Override) | XML | – |
| 213 | Block | VC | ON-ERROR | 73 / 54 | default (Override) | XML | CGTE$CHECK_CONSTRAINT_VIO |
| 214 | Block | VC | POST-QUERY | 122 / 95 | default (Override) | XML | CG$SPSS3140_PROD_GLOBALS, CGFK$QRY_VC_VC_CT_FK |
| 215 | Block | VC | PRE-QUERY | 55 / 46 | default (Override) | XML | CG$SPSS3140_PROD_GLOBALS |
| 216 | Block | VC | KEY-HELP | 32 / 30 | default (Override) | XML | – |
| 217 | Block | VC | WHEN-NEW-RECORD-INSTANCE | 16 / 3 | default (Override) | XML | – |
| 218 | Item | VC.MFST_NBR3 | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 219 | Item | VC.MFST_DT3 | KEY-LISTVAL | 26 / 25 | default (Override) | XML | – |
| 220 | Item | VC.MFST_DT3 | KEY-F4 | 26 / 25 | default (Override) | XML | – |
| 221 | Item | VC.MFST_DT3 | WHEN-VALIDATE-ITEM | 14 / 12 | default (Override) | XML | – |
| 222 | Item | VC.MFST_TYPE3 | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 223 | Item | VC.MFST_TYPE3 | POST-CHANGE | 14 / 12 | default (Override) | XML | – |
| 224 | Item | VC.MEAN_MFST_TYPE3 | KEY-LISTVAL | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 225 | Item | VC.CNTNR_SEQ2 | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 226 | Item | VC.CNTNR_MRK | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 227 | Item | VC.PORT_CD3 | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 228 | Item | VC.L_CNTT_CNTNR_TYPE | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 229 | Item | VC.CNTNR_TYPE_CD | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 230 | Block | VBI | POST-QUERY | 44 / 39 | default (Override) | XML | CG$SPSS3140_PROD_GLOBALS, CGFK$QRY_VBI_VBI_VB_FK |
| 231 | Block | VBI | PRE-QUERY | 56 / 47 | default (Override) | XML | CG$SPSS3140_PROD_GLOBALS |
| 232 | Block | VBI | ON-ERROR | 59 / 40 | default (Override) | XML | CGTE$CHECK_CONSTRAINT_VIO |
| 233 | Block | VBI | KEY-HELP | 88 / 86 | default (Override) | XML | – |
| 234 | Block | VBI | WHEN-NEW-RECORD-INSTANCE | 16 / 3 | default (Override) | XML | – |
| 235 | Item | VBI.L_VB_BL_NBR | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 236 | Item | VBI.L_CTRY_CRTY_ARBC_NAME | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 237 | Item | VBI.CNTNR_SEQ | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 238 | Item | VBI.L_FP_PORT_ENG_NAME | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 239 | Item | VBI.DCLTN_DCLTN_DT | KEY-LISTVAL | 26 / 25 | default (Override) | XML | – |
| 240 | Item | VBI.DCLTN_DCLTN_DT | KEY-F4 | 26 / 25 | default (Override) | XML | – |
| 241 | Item | VBI.DCLTN_DCLTN_DT | WHEN-VALIDATE-ITEM | 14 / 12 | default (Override) | XML | – |
| 242 | Item | VBI.L_VB_FRGN_PORT_TYPE_CD | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 243 | Item | VBI.L_VB_FRGN_PORT_CD | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 244 | Block | BL_ITEM_ENT | KEY-HELP | 18 / 16 | default (Override) | XML | – |
| 245 | Block | BL_ITEM_ENT | POST-INSERT | 3 / 3 | default (Override) | XML | SADR_INI |
| 246 | Block | BL_ITEM_ENT | POST-UPDATE | 3 / 3 | default (Override) | XML | SADR_INI |
| 247 | Block | BL_ITEM_ENT | PRE-INSERT | 112 / 89 | default (Override) | XML | – |
| 248 | Item | BL_ITEM_ENT.ENTRY_DT | WHEN-VALIDATE-ITEM | 14 / 12 | default (Override) | XML | – |
| 249 | Item | BL_ITEM_ENT.ENTRY_LOC_CD | WHEN-LIST-CHANGED | 28 / 20 | default (Override) | XML | – |
| 250 | Item | BL_ITEM_ENT.ENTRY_RMRKS | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 251 | Item | BL_ITEM_ENT.OPERATION_YARD_IN | WHEN-VALIDATE-ITEM | 20 / 1 | default (Override) | XML | – |
| 252 | Item | BL_ITEM_ENT.OPERATION_YARD_IN | KEY-LISTVAL | 26 / 25 | default (Override) | XML | – |
| 253 | Item | BL_ITEM_ENT.OPERATION_YARD_IN | KEY-F4 | 26 / 25 | default (Override) | XML | – |
| 254 | Item | BL_ITEM_ENT.OPERATION_YARD_OUT | WHEN-VALIDATE-ITEM | 20 / 1 | default (Override) | XML | – |
| 255 | Item | BL_ITEM_ENT.OPERATION_YARD_OUT | KEY-LISTVAL | 26 / 25 | default (Override) | XML | – |
| 256 | Item | BL_ITEM_ENT.OPERATION_YARD_OUT | KEY-F4 | 26 / 25 | default (Override) | XML | – |
| 257 | Item | BL_ITEM_ENT.EXIT_REQ_NBR | KEY-LISTVAL | 37 / 35 | default (Override) | XML | CALL_OUT_REQ_NBR_LOV |
| 258 | Item | BL_ITEM_ENT.BTN_LOV | WHEN-BUTTON-PRESSED | 7 / 5 | default (Override) | XML | – |
| 259 | Item | BL_ITEM_ENT.EXIT_REQ_DT | KEY-LISTVAL | 26 / 25 | default (Override) | XML | – |
| 260 | Item | BL_ITEM_ENT.EXIT_REQ_DT | KEY-F4 | 26 / 25 | default (Override) | XML | – |
| 261 | Item | BL_ITEM_ENT.EXIT_REQ_DT | WHEN-VALIDATE-ITEM | 14 / 12 | default (Override) | XML | – |
| 262 | Item | BL_ITEM_ENT.OUT_ITEM_SEQ | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |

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
- Lines: 162 total / 24 active (non-blank, non-comment)
- Built-ins: SET_ITEM_PROPERTY
- Program units (form): CG$WHEN_NEW_FORM_INSTANCE
- Library / DB package calls: CGBS2$.SET_COORD_STYLE, CGBS2$.SET_QRY_ON_ENTRY, CGTE$OTHER_EXCEPTIONS, HIJDATE.CUR_HIJ_DATE, NIB.WHEN_NEW_FORM_INSTANCE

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
	:global.current_ver := 10; -- DM-364B Mohamed Shehata
	:global.current_DT := '25-10-2022' ;
	:global.current_version := '('||:global.current_ver||'-('||:global.current_DT||')' ;
END;

BEGIN
:BL_ITEM_ENT.ENTRY_DT := HIJDATE.CUR_HIJ_DATE;
:BL_ITEM_ENT.ENTRY_TYPE_CD := 1  ;


SET_ITEM_PROPERTY('BL_ITEM_ENT.BTN_LOV',VISIBLE , PROPERTY_FALSE);
SET_ITEM_PROPERTY('BL_ITEM_ENT.EXIT_REQ_NBR',VISIBLE , PROPERTY_FALSE);
SET_ITEM_PROPERTY('BL_ITEM_ENT.EXIT_REQ_DT',VISIBLE , PROPERTY_FALSE);
SET_ITEM_PROPERTY('BL_ITEM_ENT.OUT_ITEM_SEQ',VISIBLE , PROPERTY_FALSE);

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
| FORM | KEY-F4 | 1 | MISSING SOURCE (OLB KEY-F4) | FORM |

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

#### SEARCH_BLK · KEY-HELP

- Level: Block · Owner: `SEARCH_BLK` · Execution hierarchy: default (Override) · Fire in query: true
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

#### VC · ON-ERROR

- Level: Block · Owner: `VC` · Execution hierarchy: default (Override)
- Lines: 73 total / 54 active (non-blank, non-comment)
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

#### VC · POST-QUERY

- Level: Block · Owner: `VC` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 122 total / 95 active (non-blank, non-comment)
- Built-ins: NAME_IN, SET_BLOCK_PROPERTY, SET_RECORD_PROPERTY
- Program units (form): CG$SPSS3140_PROD_GLOBALS, CGFK$QRY_VC_VC_CT_FK
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.PUSH, GNRL.GET_CUSTOMS_SETTING, STR.DISPALERT

```plsql
DECLARE
V_PORT_CD       NUMBER;
V_MFST_TYPE     NUMBER;
V_MFST_NBR      NUMBER;
V_MFST_DT       DATE;
V_CNTNR_SEQ     NUMBER;
V_CNTNR_STA_CD  NUMBER;
V_BL_SEQ        NUMBER;
V_ITEM_SEQ      NUMBER;
V_COUNT         NUMBER;
BEGIN


IF    :MFST_TYPE3 = 1 THEN
	:MEAN_MFST_TYPE3 :='مانفست وارد';
ELSIF :MFST_TYPE3 = 2 THEN
	:MEAN_MFST_TYPE3 :='مانفست صادر';
ELSIF :MFST_TYPE3 = 3 THEN
	:MEAN_MFST_TYPE3 :='صادر بترول';
ELSIF :MFST_TYPE3 = 4 THEN
	:MEAN_MFST_TYPE3 :='مسافنة وارد';
ELSIF :MFST_TYPE3 = 5 THEN
	:MEAN_MFST_TYPE3 :='مسافنة صادر';
END IF;


-----------------------------/* BASSAM MANSOUR 12/12/2018 */--------------------------------


SELECT PORT_CD,MFST_TYPE,MFST_NBR,MFST_DT,CNTNR_SEQ ,CNTNR_STA_CD
INTO V_PORT_CD,V_MFST_TYPE,V_MFST_NBR,V_MFST_DT,V_CNTNR_SEQ,V_CNTNR_STA_CD
FROM VSSL_CNTNRS
WHERE
     ( VSSL_CNTNRS.CNTNR_MRK LIKE :SEARCH_BLK.SEARCH_CNTNR
AND VSSL_CNTNRS.MFST_TYPE IN (2,6)
AND NVL(VSSL_CNTNRS.CNTNR_STA_CD,0) = 0
AND ROWNUM=1 )
ORDER BY MFST_DT DESC ;

SELECT BL_SEQ, ITEM_SEQ
 INTO V_BL_SEQ , V_ITEM_SEQ
  FROM VSSL_BL_ITEMS
 WHERE     PORT_CD = V_PORT_CD
       AND MFST_TYPE = V_MFST_TYPE
       AND MFST_NBR = V_MFST_NBR
       AND MFST_DT = V_MFST_DT
       AND CNTNR_SEQ = V_CNTNR_SEQ;

SELECT COUNT(*)
 INTO V_COUNT
  FROM BL_ITEM_ENTRIES
 WHERE     PORT_CD = V_PORT_CD
       AND MFST_TYPE = V_MFST_TYPE
       AND MFST_NBR = V_MFST_NBR
       AND MFST_DT = V_MFST_DT
       AND BL_SEQ = V_BL_SEQ
       AND ITEM_SEQ = V_ITEM_SEQ ;

IF V_COUNT > 0 THEN
		STR.DISPALERT('هذه الحاوية تم تسجيل خروجها من البوابة من قبل','ERROR');


END IF;

EXCEPTION
	WHEN OTHERS THEN NULL;

END ;

------------------------------------BASSAM MANSOUR 13/12/2018-----------------------------

------------------------------------BASSAM MANSOUR 13/12/2018-----------------------------
/*ADDED BY MOSTAFA SOLIMAN 14/02/2021 DM-196*/
IF NVL(GNRL.GET_CUSTOMS_SETTING ('CNTNR_TIME', 18),0) = 1 THEN
BEGIN

   SELECT OPERATION_YARD_IN, OPERATION_YARD_OUT
     INTO :BL_ITEM_ENT.OPERATION_YARD_IN, :BL_ITEM_ENT.OPERATION_YARD_OUT
     FROM VSSL_CNTNRS
    WHERE     PORT_CD = :VC.PORT_CD3
          AND MFST_TYPE = :VC.MFST_TYPE3
          AND MFST_NBR = :VC.MFST_NBR3
          AND MFST_DT = :VC.MFST_DT3
          AND CNTNR_SEQ = :VC.CNTNR_SEQ2;
EXCEPTION
   WHEN OTHERS
   THEN
      :BL_ITEM_ENT.OPERATION_YARD_IN := NULL;
      :BL_ITEM_ENT.OPERATION_YARD_OUT := NULL;
      STR.DISPALERT (
         ' خطأ بتسجيل وقت دخول الحاوية ووقت تحميل الحاوية ',
         'ERROR');


END;
END IF ;
/* CGFK$QRY_LOOKUP_DATA */
/* Query lookup data for the foreign key(s) */
BEGIN
  IF (name_in('VC.CNTNR_TYPE_CD') IS NOT NULL) THEN
    BEGIN
      CGFK$QRY_VC_VC_CT_FK(
        :VC.L_CNTT_CNTNR_TYPE    /* MOD: Value in Item :VC.L_CNTT_CNTNR_TYPE.                                                                                                                                                                 */
       ,:VC.CNTNR_TYPE_CD    );  /* IN : Value in Item :VC.CNTNR_TYPE_CD.                                                                                                                                                                     */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('لا يوجد نوع حاوية بهذا الرمز', 'E', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
    SET_RECORD_PROPERTY(:SYSTEM.TRIGGER_RECORD, 'VC', STATUS ,                 QUERY_STATUS);
  END IF;
END;

/* CGFK$RESET_BLOCK_WHERE_CLAUSE */
/* Resets block where clause */
BEGIN
  IF (CG$SPSS3140_PROD_GLOBALS.VC_WHERE <> 'first_time') THEN
    set_block_property('VC', DEFAULT_WHERE, CG$SPSS3140_PROD_GLOBALS.VC_WHERE);
    CG$SPSS3140_PROD_GLOBALS.VC_WHERE := 'first_time';
  END IF;
END;
```

#### VC · PRE-QUERY

- Level: Block · Owner: `VC` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 55 total / 46 active (non-blank, non-comment)
- Built-ins: FIND_BLOCK, GET_BLOCK_PROPERTY, NAME_IN, SET_BLOCK_PROPERTY
- Program units (form): CG$SPSS3140_PROD_GLOBALS
- Library / DB package calls: CG$SPSS3140_PROD_GLOBALS.VC_WHERE, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE

```plsql
/* CGFK$DEFAULT_WHERE */
/* Add restrictive query on FK items if value(s) entered in non-table items    */
/* and/or if there are items which may contain nulls as valid values.  Code to */
/* restrict the query is added to the default where clause of the block.       */
BEGIN
  DECLARE
    block_id   Block := find_block('VC');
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
    IF ( CG$SPSS3140_PROD_GLOBALS.VC_WHERE = 'first_time') THEN
      CG$SPSS3140_PROD_GLOBALS.VC_WHERE := get_block_property(block_id, DEFAULT_WHERE);
    END IF;
    def_where := CG$SPSS3140_PROD_GLOBALS.VC_WHERE;

    sub_where := NULL;
    r_string := NAME_IN('VC.L_CNTT_CNTNR_TYPE');
    IF (r_string IS NOT NULL) THEN
      BEGIN
        IF substr(r_string, 1,1) IN ('<','>','=') THEN
          sub_where := add_and( sub_where ) || '(CNTNR_TYPE '|| r_string || ')';
        ELSIF substr(r_string, 1,1) ='#' THEN
          sub_where := add_and( sub_where ) || '(CNTNR_TYPE '|| substr(r_string,2) || ')';
        ELSIF instr(r_string, '%') <> 0 THEN
          sub_where := add_and( sub_where ) || '(CNTNR_TYPE LIKE '''|| replace(r_string,'''','''''') || ''')';
        ELSE
          sub_where := add_and( sub_where ) || '(CNTNR_TYPE ='''|| replace(r_string,'''','''''') || ''')';
        END IF;
      END;
    END IF;
    IF (sub_where IS NOT NULL) THEN
      def_where := add_and( def_where ) || '((CNTNR_TYPE_CD) IN '||'(SELECT CNTNR_TYPE_CD '||'FROM CNTNR_TYPES WHERE '|| sub_where || '))';
    END IF;

    set_block_property(block_id, DEFAULT_WHERE, def_where);

  EXCEPTION
    WHEN VALUE_ERROR THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(33, 'Query criteria too complex - simplify and re-query'), 'E', 'OFG', 33);
      Des$Form_errors.RAISE_FAILURE;
  END;
END;
```

#### VC · KEY-HELP

- Level: Block · Owner: `VC` · Execution hierarchy: default (Override) · Fire in query: true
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

#### VC · WHEN-NEW-RECORD-INSTANCE

- Level: Block · Owner: `VC` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 16 total / 3 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
/*
BEGIN

GO_BLOCK('DCLTN_ITEMS');
CLEAR_BLOCK(NO_VALIDATE);

IF  :SEA_DLVY_ITEMS.SDO_DCLTN_ISN IS NOT NULL
THEN
EXECUTE_QUERY(NO_VALIDATE);
END IF;
GO_BLOCK('VC');
END;
*/
NULL;
END;
```

#### VBI · POST-QUERY

- Level: Block · Owner: `VBI` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 44 total / 39 active (non-blank, non-comment)
- Built-ins: NAME_IN, SET_BLOCK_PROPERTY, SET_RECORD_PROPERTY
- Program units (form): CG$SPSS3140_PROD_GLOBALS, CGFK$QRY_VBI_VBI_VB_FK
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.PUSH

```plsql
/* CGFK$QRY_LOOKUP_DATA */
/* Query lookup data for the foreign key(s) */
BEGIN
  IF (name_in('VBI.BL_SEQ2') IS NOT NULL OR name_in('VBI.PORT_CD2') IS NOT NULL OR name_in('VBI.MFST_TYPE2') IS NOT NULL OR name_in('VBI.MFST_NBR2') IS NOT NULL OR name_in('VBI.MFST_DT2') IS NOT NULL) THEN
    BEGIN
      CGFK$QRY_VBI_VBI_VB_FK(
        :VBI.L_CTRY_CRTY_ARBC_NAME     /* MOD: Value in Item :VBI.L_CTRY_CRTY_ARBC_NAME.                                                                                                                                                      */
       ,:VBI.L_FP_PORT_ENG_NAME        /* MOD: Value in Item :VBI.L_FP_PORT_ENG_NAME.                                                                                                                                                         */
       ,:VBI.IMP2_ARBC_IMPR_NAME       /* MOD: Value in Item :VBI.IMP2_ARBC_IMPR_NAME.                                                                                                                                                        */
       ,:VBI.DCLTN_EDI_STA_CD          /* MOD: Value in Item :VBI.DCLTN_EDI_STA_CD.                                                                                                                                                           */
       ,:VBI.DCLTN_AGENT_NBR           /* MOD: Value in Item :VBI.DCLTN_AGENT_NBR.                                                                                                                                                            */
       ,:VBI.DCLTN_PRINT_CNT           /* MOD: Value in Item :VBI.DCLTN_PRINT_CNT.                                                                                                                                                            */
       ,:VBI.DCLTN_DCLTN_DT            /* MOD: Value in Item :VBI.DCLTN_DCLTN_DT.                                                                                                                                                             */
       ,:VBI.DCLTN_DCLTN_NBR           /* MOD: Value in Item :VBI.DCLTN_DCLTN_NBR.                                                                                                                                                            */
       ,:VBI.DCLTN_DCLTN_STA_CD        /* MOD: Value in Item :VBI.DCLTN_DCLTN_STA_CD.                                                                                                                                                         */
       ,:VBI.L_VB_DCLTN_ISN            /* MOD: Value in Item :VBI.L_VB_DCLTN_ISN.                                                                                                                                                             */
       ,:VBI.L_VB_BL_STG_CD            /* MOD: Value in Item :VBI.L_VB_BL_STG_CD.                                                                                                                                                             */
       ,:VBI.L_VB_FRGN_PORT_CD         /* MOD: Value in Item :VBI.L_VB_FRGN_PORT_CD.                                                                                                                                                          */
       ,:VBI.L_VB_FRGN_PORT_TYPE_CD    /* MOD: Value in Item :VBI.L_VB_FRGN_PORT_TYPE_CD.                                                                                                                                                     */
       ,:VBI.L_VB_CTRY_CD              /* MOD: Value in Item :VBI.L_VB_CTRY_CD.                                                                                                                                                               */
       ,:VBI.L_VB_BL_NBR               /* MOD: Value in Item :VBI.L_VB_BL_NBR.                                                                                                                                                                */
       ,:VBI.PORT_CD2                  /* IN : Value in Item :VBI.PORT_CD2.                                                                                                                                                                   */
       ,:VBI.BL_SEQ2                   /* IN : Value in Item :VBI.BL_SEQ2.                                                                                                                                                                    */
       ,:VBI.MFST_DT2                  /* IN : Value in Item :VBI.MFST_DT2.                                                                                                                                                                   */
       ,:VBI.MFST_NBR2                 /* IN : Value in Item :VBI.MFST_NBR2.                                                                                                                                                                  */
       ,:VBI.MFST_TYPE2            );  /* IN : Value in Item :VBI.MFST_TYPE2.                                                                                                                                                                 */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('لا يوجد بوليصة بهذا الرقم', 'E', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
    SET_RECORD_PROPERTY(:SYSTEM.TRIGGER_RECORD, 'VBI', STATUS ,                 QUERY_STATUS);
  END IF;
END;

/* CGFK$RESET_BLOCK_WHERE_CLAUSE */
/* Resets block where clause */
BEGIN
  IF (CG$SPSS3140_PROD_GLOBALS.VBI_WHERE <> 'first_time') THEN
    set_block_property('VBI', DEFAULT_WHERE, CG$SPSS3140_PROD_GLOBALS.VBI_WHERE);
    CG$SPSS3140_PROD_GLOBALS.VBI_WHERE := 'first_time';
  END IF;
END;
```

#### VBI · PRE-QUERY

- Level: Block · Owner: `VBI` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 56 total / 47 active (non-blank, non-comment)
- Built-ins: FIND_BLOCK, GET_BLOCK_PROPERTY, NAME_IN, SET_BLOCK_PROPERTY
- Program units (form): CG$SPSS3140_PROD_GLOBALS
- Library / DB package calls: CG$SPSS3140_PROD_GLOBALS.VBI_WHERE, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE

```plsql
/* CGFK$DEFAULT_WHERE */
/* Add restrictive query on FK items if value(s) entered in non-table items    */
/* and/or if there are items which may contain nulls as valid values.  Code to */
/* restrict the query is added to the default where clause of the block.       */
BEGIN
  DECLARE
    block_id   Block := find_block('VBI');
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
    IF ( CG$SPSS3140_PROD_GLOBALS.VBI_WHERE = 'first_time') THEN
      CG$SPSS3140_PROD_GLOBALS.VBI_WHERE := get_block_property(block_id, DEFAULT_WHERE);
    END IF;
    def_where := CG$SPSS3140_PROD_GLOBALS.VBI_WHERE;

    sub_where := NULL;
    r_string := NAME_IN('VBI.L_VB_BL_NBR');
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
      def_where := add_and( def_where ) || '((MFST_TYPE, MFST_NBR, MFST_DT, nvl(to_char(BL_SEQ), ''CG$NULL''), PORT_CD) IN '||'(SELECT MFST_TYPE, MFST_NBR, MFST_DT, nvl(to_char(BL_SEQ), ''CG$NULL''), PORT_CD '||'FROM VSSL_BLS WHERE '||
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

#### VBI · ON-ERROR

- Level: Block · Owner: `VBI` · Execution hierarchy: default (Override) · Fire in query: true
- Lines: 59 total / 40 active (non-blank, non-comment)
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

    END IF;

    IF (err_type = 'FRM' AND
        err_code IN (41105, 41106) ) THEN
      IF (err_code = 41105) THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(35, 'Query of <p1> must be in context of <p2>', 'أصناف بوليصة شحن','حاوية شحن' ), 'E', 'OFG', 35);
      Des$Form_errors.RAISE_FAILURE;
    ELSIF (err_code = 41106) THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(36, 'Insert of <p1> must be in context of <p2>', 'أصناف بوليصة شحن','حاوية شحن' ), 'E', 'OFG', 36);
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

#### VBI · KEY-HELP

- Level: Block · Owner: `VBI` · Execution hierarchy: default (Override) · Fire in query: true
- Lines: 88 total / 86 active (non-blank, non-comment)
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
END;
```

#### VBI · WHEN-NEW-RECORD-INSTANCE

- Level: Block · Owner: `VBI` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 16 total / 3 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
/*
BEGIN

GO_BLOCK('DCLTN_ITEMS');
CLEAR_BLOCK(NO_VALIDATE);

IF  :SEA_DLVY_ITEMS.SDO_DCLTN_ISN IS NOT NULL
THEN
EXECUTE_QUERY(NO_VALIDATE);
END IF;
GO_BLOCK('VBI');
END;
*/
NULL;
END;
```

#### BL_ITEM_ENT · KEY-HELP

- Level: Block · Owner: `BL_ITEM_ENT` · Execution hierarchy: default (Override) · Fire in query: true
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

#### BL_ITEM_ENT · POST-INSERT

- Level: Block · Owner: `BL_ITEM_ENT` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 3 total / 3 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): SADR_INI
- Library / DB package calls: –

```plsql
BEGIN
SADR_INI;
END;
```

#### BL_ITEM_ENT · POST-UPDATE

- Level: Block · Owner: `BL_ITEM_ENT` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 3 total / 3 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): SADR_INI
- Library / DB package calls: –

```plsql
BEGIN
SADR_INI;
END;
```

#### BL_ITEM_ENT · PRE-INSERT

- Level: Block · Owner: `BL_ITEM_ENT` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 112 total / 89 active (non-blank, non-comment)
- Built-ins: FORMS_DDL, RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: GNRL.GET_CUSTOMS_SETTING, SEA_SHPMT.CNTNR_MOVMENT, STR.DISPALERT

```plsql
--------------------------BY WALID ELKATAN ON 18/04/2018 ----------------------------

DECLARE
	V_PORT_CD NUMBER;
	V_MFST_TYPE NUMBER;
	V_MFST_NBR NUMBER;
	V_MFST_DT DATE;
	V_CNTNR_SEQ VARCHAR2(25);
	V_BL_SEQ NUMBER;
	V_ITEM_SEQ NUMBER;
	v_cntnr_type_cd NUMBER(2); -- DM-364B Shehata
	BEGIN
SELECT PORT_CD,MFST_TYPE,MFST_NBR,MFST_DT,CNTNR_SEQ,cntnr_type_cd
INTO V_PORT_CD,V_MFST_TYPE,V_MFST_NBR,V_MFST_DT,V_CNTNR_SEQ,v_cntnr_type_cd -- DM-364B Shehata
 FROM VSSL_CNTNRS
WHERE CNTNR_MRK=:CNTNR_MRK AND   NVL(CNTNR_STA_CD, 0)=0 AND MFST_TYPE=1  AND ROWNUM=1
ORDER BY MFST_DT DESC ;

IF 	V_MFST_NBR IS NOT NULL THEN

SELECT BL_SEQ,ITEM_SEQ INTO V_BL_SEQ,V_ITEM_SEQ FROM VSSL_BL_ITEMS
WHERE PORT_CD=V_PORT_CD AND MFST_TYPE=V_MFST_TYPE AND MFST_NBR=V_MFST_NBR AND MFST_DT=V_MFST_DT AND ROWNUM=1 ;

DECLARE
	V_DO_NBR NUMBER;
	V_DO_ISS_DT DATE;
BEGIN
	SELECT DO_NBR,DO_ISS_DT INTO V_DO_NBR,V_DO_ISS_DT FROM SEA_DLVY_ITEMS WHERE
	PORT_CD=V_PORT_CD AND MFST_TYPE=V_MFST_TYPE AND MFST_NBR=V_MFST_NBR AND MFST_DT=V_MFST_DT AND BL_SEQ=V_BL_SEQ AND ITEM_SEQ=V_ITEM_SEQ ;
	DECLARE
	V_STATS_DCLTN_ISN NUMBER;
	V_DCLTN_ISN NUMBER;
	V_DCLTN_STA_CD NUMBER;
BEGIN
	SELECT DCLTN_ISN , STATS_DCLTN_ISN INTO V_DCLTN_ISN,V_STATS_DCLTN_ISN FROM SEA_DLVY_ORDERS
	WHERE PORT_CD=V_PORT_CD AND DO_NBR=V_DO_NBR AND DO_ISS_DT=V_DO_ISS_DT;

	IF V_DCLTN_ISN IS NOT NULL
		THEN
		SELECT DCLTN_STA_CD INTO V_DCLTN_STA_CD FROM DECLARATIONS WHERE DCLTN_ISN=V_DCLTN_ISN AND PORT_CD=V_PORT_CD;
		IF V_DCLTN_STA_CD=9 THEN
			UPDATE VSSL_CNTNRS
			SET CNTNR_STA_CD = 1
			WHERE PORT_CD=V_PORT_CD AND MFST_TYPE=V_MFST_TYPE AND MFST_NBR=V_MFST_NBR AND MFST_DT=V_MFST_DT AND CNTNR_MRK=:CNTNR_MRK ;
			----------
			-- DM-364B Mohamed Shehata 15-12-2018
			-- call the cntnr_movment procedure to insert a record in cntnrs_movments table
			IF sql%rowcount = 1 THEN
				IF NVL(gnrl.get_customs_setting('CNTNR_MOVMENT_DM364',18),0) = 1 THEN
					DECLARE
						p_message_code NUMBER;
						p_message_desc VARCHAR2(200);
					BEGIN
						sea_shpmt.cntnr_movment(v_port_cd,:cntnr_mrk,v_cntnr_type_cd,2,12,p_message_code,p_message_desc);
					END;
				END IF;
			END IF;
			------- end DM-364B -----------
			FORMS_DDL('COMMIT');
		ELSE
						STR.DISPALERT ('الحاوية مربوطة على اذن تسليم بالجمرك وغير مربوطة على بيان مفسوح, لا يمكن إكمال الطلب', 'ERROR');
	RAISE FORM_TRIGGER_FAILURE;
		END IF;
		ELSIF V_STATS_DCLTN_ISN IS NOT NULL THEN
			SELECT STATS_STATUS INTO V_DCLTN_STA_CD FROM STATS_DCLTNS WHERE PORT_CD=V_PORT_CD AND STATS_ISN=V_STATS_DCLTN_ISN;
			IF V_STATS_DCLTN_ISN=7 THEN
							UPDATE VSSL_CNTNRS
			SET CNTNR_STA_CD = 1
			WHERE PORT_CD=V_PORT_CD AND MFST_TYPE=V_MFST_TYPE AND MFST_NBR=V_MFST_NBR AND MFST_DT=V_MFST_DT AND CNTNR_MRK=:CNTNR_MRK ;
			----------
			-- DM-364B Mohamed Shehata 15-12-2018
			-- call the cntnr_movment procedure to insert a record in cntnrs_movments table
			IF sql%rowcount = 1 THEN
				IF NVL(gnrl.get_customs_setting('CNTNR_MOVMENT_DM364',18),0) = 1 THEN
					DECLARE
						p_message_code NUMBER;
						p_message_desc VARCHAR2(200);
					BEGIN
						sea_shpmt.cntnr_movment(v_port_cd,:cntnr_mrk,v_cntnr_type_cd,2,12,p_message_code,p_message_desc);
					END;
				END IF;
			END IF;
			------- end DM-364B -----------
			FORMS_DDL('COMMIT');
					ELSE
						STR.DISPALERT ('الحاوية مربوطة على اذن تسليم بالجمرك وغير مربوطة على بيان مفسوح, لا يمكن إكمال الطلب', 'ERROR');
	RAISE FORM_TRIGGER_FAILURE;
				END IF;
		END IF;

EXCEPTION
	WHEN NO_DATA_FOUND THEN
			STR.DISPALERT ('الحاوية مربوطة على اذن تسليم بالجمرك وغير مربوطة على بيان , لا يمكن إكمال الطلب', 'ERROR');
	RAISE FORM_TRIGGER_FAILURE;
	END;

EXCEPTION
	WHEN NO_DATA_FOUND THEN
		STR.DISPALERT (' الحاوية مفتحة بالجمرك وغير مربوطة على بيان مفسوح لا يمكن إكمال الطلب', 'ERROR');
	RAISE FORM_TRIGGER_FAILURE;

END;



END IF;

	EXCEPTION WHEN NO_DATA_FOUND THEN

	V_MFST_NBR := NULL;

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

#### SEARCH_BLK.SEARCH_CNTNR · KEY-LISTVAL

- Level: Item · Owner: `SEARCH_BLK.SEARCH_CNTNR` · Execution hierarchy: default (Override)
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

#### SEARCH_BLK.SEARCH_CNTNR · KEY-NEXT-ITEM

- Level: Item · Owner: `SEARCH_BLK.SEARCH_CNTNR` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 106 total / 87 active (non-blank, non-comment)
- Built-ins: CLEAR_BLOCK, EXECUTE_QUERY, GO_BLOCK
- Program units (form): –
- Library / DB package calls: GNRL.GET_CUSTOMS_SETTING

```plsql
BEGIN


	go_block('VC');
	clear_block(no_validate);
	execute_query(no_validate);

---------------------AHMED MOMEN DM-3402-----------------------
IF NVL(GNRL.GET_CUSTOMS_SETTING ('JOIN_EXP_DEC_DATA', 27),0) = 1 THEN
DECLARE
	V_PORT_CD NUMBER;
	V_MFST_TYPE NUMBER;
	V_MFST_NBR NUMBER;
	V_MFST_DT DATE;
	V_CNTNR_SEQ VARCHAR2(25);
	V_BL_SEQ NUMBER;
	V_ITEM_SEQ NUMBER;
	V_STATS_DCLTN_ISN NUMBER;
      V_IMPR_EXPR_NBR   NUMBER;


	BEGIN
	SELECT A.PORT_CD,A.MFST_TYPE,A.MFST_NBR,A.MFST_DT,A.CNTNR_SEQ
INTO V_PORT_CD,V_MFST_TYPE,V_MFST_NBR,V_MFST_DT,V_CNTNR_SEQ
FROM VSSL_CNTNRS A,VSSL_BLS B,VSSL_BL_ITEMS C
WHERE A.PORT_CD=C.PORT_CD
AND A.MFST_TYPE=C.MFST_TYPE
AND A.MFST_NBR=C.MFST_NBR
AND A.MFST_DT=C.MFST_DT
AND A.CNTNR_SEQ=C.CNTNR_SEQ
AND B.PORT_CD=C.PORT_CD
AND B.MFST_TYPE = C.MFST_TYPE
AND B.MFST_NBR = C.MFST_NBR
AND B.MFST_DT=C.MFST_DT
AND B.BL_SEQ = C.BL_SEQ
AND A.CNTNR_MRK=:CNTNR_MRK
AND B.STATS_DCLTN_ISN IS NOT NULL
AND a.MFST_TYPE IN (3,5,2,6)
AND NVL(a.CNTNR_STA_CD, 0)=0
AND A.MFST_DT=
(SELECT MAX(A.MFST_DT)
FROM VSSL_CNTNRS A,VSSL_BLS B,VSSL_BL_ITEMS C
WHERE A.PORT_CD=C.PORT_CD
AND A.MFST_TYPE=C.MFST_TYPE
AND A.MFST_NBR=C.MFST_NBR
AND A.MFST_DT=C.MFST_DT
AND A.CNTNR_SEQ=C.CNTNR_SEQ
AND B.PORT_CD=C.PORT_CD
AND B.MFST_TYPE = C.MFST_TYPE
AND B.MFST_NBR = C.MFST_NBR
AND B.MFST_DT=C.MFST_DT
AND B.BL_SEQ = C.BL_SEQ
AND A.CNTNR_MRK=:CNTNR_MRK
AND a.MFST_TYPE IN (3,5,2,6)
AND NVL(a.CNTNR_STA_CD, 0)=0
AND B.STATS_DCLTN_ISN IS NOT NULL
 );



SELECT BL_SEQ ,ITEM_SEQ
INTO V_BL_SEQ , V_ITEM_SEQ
 FROM VSSL_BL_ITEMS
 WHERE PORT_CD = V_PORT_CD
 AND MFST_TYPE = V_MFST_TYPE
 AND MFST_NBR = V_MFST_NBR
 AND MFST_DT = V_MFST_DT
 AND CNTNR_SEQ = V_CNTNR_SEQ
 AND ROWNUM =1;

 SELECT STATS_DCLTN_ISN
 INTO V_STATS_DCLTN_ISN
 FROM  VSSL_BLS
  WHERE PORT_CD = V_PORT_CD
 AND MFST_TYPE = V_MFST_TYPE
 AND MFST_NBR = V_MFST_NBR
 AND MFST_DT = V_MFST_DT
 AND BL_SEQ = V_BL_SEQ
 AND ROWNUM =1;

  IF  V_STATS_DCLTN_ISN IS NOT NULL THEN

  SELECT STATS_NBR ,STATS_DT,IMPR_EXPR_NBR
   INTO :DCLTN_DCLTN_NBR,:DCLTN_DCLTN_DT,V_IMPR_EXPR_NBR
  FROM STATS_DCLTNS
  WHERE  PORT_CD = V_PORT_CD
  AND STATS_ISN = V_STATS_DCLTN_ISN ;

SELECT ARBC_IMPR_NAME
INTO :IMP2_ARBC_IMPR_NAME
FROM IMPORTERS
WHERE PORT_CD =V_PORT_CD
AND   IMPR_NBR = V_IMPR_EXPR_NBR ;
  END IF ;

  EXCEPTION
  WHEN NO_DATA_FOUND  THEN
  NULL;

  END ;

END IF;
----------------------******************--------------------------


END;
```

#### VC.MFST_NBR3 · KEY-LISTVAL

- Level: Item · Owner: `VC.MFST_NBR3` · Execution hierarchy: default (Override)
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

#### VC.MFST_DT3 · KEY-LISTVAL

- Level: Item · Owner: `VC.MFST_DT3` · Execution hierarchy: default (Override)
- Lines: 26 total / 25 active (non-blank, non-comment)
- Built-ins: GET_BLOCK_PROPERTY, GET_ITEM_PROPERTY, GET_RECORD_PROPERTY
- Program units (form): –
- Library / DB package calls: INTRFACE.DISP_CALENDAR

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
IF :SYSTEM.MODE <> 'ENTER-QUERY' THEN
	IF Get_Record_Property(:SYSTEM.CURSOR_RECORD,:SYSTEM.CURSOR_BLOCK,STATUS) IN ('NEW', 'INSERT') THEN
		IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, INSERT_ALLOWED) = 'TRUE' THEN
				IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, ENABLED) = 'TRUE' THEN
					IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, INSERT_ALLOWED) = 'TRUE' THEN
								intrface.Disp_Calendar('H', 3, 2, FALSE);
					END IF;
				END IF;
		END IF;
	ELSE
		IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, UPDATE_ALLOWED) = 'TRUE'	THEN
				IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, ENABLED) = 'TRUE' THEN
					IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, UPDATE_ALLOWED) = 'TRUE' THEN
								intrface.Disp_Calendar('H', 3, 2, FALSE);
					END IF;
				END IF;
		END IF;
	END IF;
ELSE
	IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, QUERY_ALLOWED) = 'TRUE' THEN
		IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, QUERYABLE) = 'TRUE' THEN
				intrface.Disp_Calendar('H', 3, 2, FALSE);
		END IF;
	END IF;
END IF;
```

#### VC.MFST_DT3 · KEY-F4

- Level: Item · Owner: `VC.MFST_DT3` · Execution hierarchy: default (Override)
- Lines: 26 total / 25 active (non-blank, non-comment)
- Built-ins: GET_BLOCK_PROPERTY, GET_ITEM_PROPERTY, GET_RECORD_PROPERTY
- Program units (form): –
- Library / DB package calls: INTRFACE.DISP_DATE_CON

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
IF :SYSTEM.MODE <> 'ENTER-QUERY' THEN
	IF Get_Record_Property(:SYSTEM.CURSOR_RECORD,:SYSTEM.CURSOR_BLOCK,STATUS) IN ('NEW', 'INSERT') THEN
		IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, INSERT_ALLOWED) = 'TRUE' THEN
				IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, ENABLED) = 'TRUE' THEN
					IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, INSERT_ALLOWED) = 'TRUE' THEN
								intrface.Disp_date_con('H', 2, 1);
					END IF;
				END IF;
		END IF;
	ELSE
		IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, UPDATE_ALLOWED) = 'TRUE'	THEN
				IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, ENABLED) = 'TRUE' THEN
					IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, UPDATE_ALLOWED) = 'TRUE' THEN
								intrface.Disp_date_con('H', 2, 1);
					END IF;
				END IF;
		END IF;
	END IF;
ELSE
	IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, QUERY_ALLOWED) = 'TRUE' THEN
		IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, QUERYABLE) = 'TRUE' THEN
				intrface.Disp_date_con('H', 2, 1);
		END IF;
	END IF;
END IF;
```

#### VC.MFST_DT3 · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `VC.MFST_DT3` · Execution hierarchy: default (Override)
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

#### VC.MFST_TYPE3 · KEY-LISTVAL

- Level: Item · Owner: `VC.MFST_TYPE3` · Execution hierarchy: default (Override)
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

#### VC.MFST_TYPE3 · POST-CHANGE

- Level: Item · Owner: `VC.MFST_TYPE3` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 14 total / 12 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: CGDV$REF_CODES.SOFT_VAL, CGTE$OTHER_EXCEPTIONS

```plsql
/* CGDV$PC_POPULATE_MEANING */
/* Populate unbound item to display domain meaning */
BEGIN
  DECLARE
    curr_value VARCHAR2(2) := :VC.MFST_TYPE3;
  BEGIN
    CGDV$REF_CODES.SOFT_VAL(P_VALUE=>curr_value, P_MEANING=>:VC.MEAN_MFST_TYPE3, P_DOMAIN=>'MFST_TYPES', P_VAL_CODE=>TRUE);
  EXCEPTION
  WHEN NO_DATA_FOUND THEN
      :VC.MEAN_MFST_TYPE3 := NULL;
  WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
END;
```

#### VC.CNTNR_SEQ2 · KEY-LISTVAL

- Level: Item · Owner: `VC.CNTNR_SEQ2` · Execution hierarchy: default (Override)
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

#### VC.CNTNR_MRK · KEY-LISTVAL

- Level: Item · Owner: `VC.CNTNR_MRK` · Execution hierarchy: default (Override)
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

#### VC.PORT_CD3 · KEY-LISTVAL

- Level: Item · Owner: `VC.PORT_CD3` · Execution hierarchy: default (Override)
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

#### VC.L_CNTT_CNTNR_TYPE · KEY-LISTVAL

- Level: Item · Owner: `VC.L_CNTT_CNTNR_TYPE` · Execution hierarchy: default (Override)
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

#### VC.CNTNR_TYPE_CD · KEY-LISTVAL

- Level: Item · Owner: `VC.CNTNR_TYPE_CD` · Execution hierarchy: default (Override)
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

#### VBI.L_VB_BL_NBR · KEY-LISTVAL

- Level: Item · Owner: `VBI.L_VB_BL_NBR` · Execution hierarchy: default (Override)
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

#### VBI.L_CTRY_CRTY_ARBC_NAME · KEY-LISTVAL

- Level: Item · Owner: `VBI.L_CTRY_CRTY_ARBC_NAME` · Execution hierarchy: default (Override)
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

#### VBI.CNTNR_SEQ · KEY-LISTVAL

- Level: Item · Owner: `VBI.CNTNR_SEQ` · Execution hierarchy: default (Override)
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

#### VBI.L_FP_PORT_ENG_NAME · KEY-LISTVAL

- Level: Item · Owner: `VBI.L_FP_PORT_ENG_NAME` · Execution hierarchy: default (Override)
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

#### VBI.DCLTN_DCLTN_DT · KEY-LISTVAL

- Level: Item · Owner: `VBI.DCLTN_DCLTN_DT` · Execution hierarchy: default (Override)
- Lines: 26 total / 25 active (non-blank, non-comment)
- Built-ins: GET_BLOCK_PROPERTY, GET_ITEM_PROPERTY, GET_RECORD_PROPERTY
- Program units (form): –
- Library / DB package calls: INTRFACE.DISP_CALENDAR

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
IF :SYSTEM.MODE <> 'ENTER-QUERY' THEN
	IF Get_Record_Property(:SYSTEM.CURSOR_RECORD,:SYSTEM.CURSOR_BLOCK,STATUS) IN ('NEW', 'INSERT') THEN
		IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, INSERT_ALLOWED) = 'TRUE' THEN
				IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, ENABLED) = 'TRUE' THEN
					IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, INSERT_ALLOWED) = 'TRUE' THEN
								intrface.Disp_Calendar('H', 3, 2, FALSE);
					END IF;
				END IF;
		END IF;
	ELSE
		IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, UPDATE_ALLOWED) = 'TRUE'	THEN
				IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, ENABLED) = 'TRUE' THEN
					IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, UPDATE_ALLOWED) = 'TRUE' THEN
								intrface.Disp_Calendar('H', 3, 2, FALSE);
					END IF;
				END IF;
		END IF;
	END IF;
ELSE
	IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, QUERY_ALLOWED) = 'TRUE' THEN
		IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, QUERYABLE) = 'TRUE' THEN
				intrface.Disp_Calendar('H', 3, 2, FALSE);
		END IF;
	END IF;
END IF;
```

#### VBI.DCLTN_DCLTN_DT · KEY-F4

- Level: Item · Owner: `VBI.DCLTN_DCLTN_DT` · Execution hierarchy: default (Override)
- Lines: 26 total / 25 active (non-blank, non-comment)
- Built-ins: GET_BLOCK_PROPERTY, GET_ITEM_PROPERTY, GET_RECORD_PROPERTY
- Program units (form): –
- Library / DB package calls: INTRFACE.DISP_DATE_CON

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
IF :SYSTEM.MODE <> 'ENTER-QUERY' THEN
	IF Get_Record_Property(:SYSTEM.CURSOR_RECORD,:SYSTEM.CURSOR_BLOCK,STATUS) IN ('NEW', 'INSERT') THEN
		IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, INSERT_ALLOWED) = 'TRUE' THEN
				IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, ENABLED) = 'TRUE' THEN
					IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, INSERT_ALLOWED) = 'TRUE' THEN
								intrface.Disp_date_con('H', 2, 1);
					END IF;
				END IF;
		END IF;
	ELSE
		IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, UPDATE_ALLOWED) = 'TRUE'	THEN
				IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, ENABLED) = 'TRUE' THEN
					IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, UPDATE_ALLOWED) = 'TRUE' THEN
								intrface.Disp_date_con('H', 2, 1);
					END IF;
				END IF;
		END IF;
	END IF;
ELSE
	IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, QUERY_ALLOWED) = 'TRUE' THEN
		IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, QUERYABLE) = 'TRUE' THEN
				intrface.Disp_date_con('H', 2, 1);
		END IF;
	END IF;
END IF;
```

#### VBI.DCLTN_DCLTN_DT · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `VBI.DCLTN_DCLTN_DT` · Execution hierarchy: default (Override)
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

#### VBI.L_VB_FRGN_PORT_TYPE_CD · KEY-LISTVAL

- Level: Item · Owner: `VBI.L_VB_FRGN_PORT_TYPE_CD` · Execution hierarchy: default (Override)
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

#### VBI.L_VB_FRGN_PORT_CD · KEY-LISTVAL

- Level: Item · Owner: `VBI.L_VB_FRGN_PORT_CD` · Execution hierarchy: default (Override)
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

#### BL_ITEM_ENT.ENTRY_DT · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BL_ITEM_ENT.ENTRY_DT` · Execution hierarchy: default (Override)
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

#### BL_ITEM_ENT.ENTRY_LOC_CD · WHEN-LIST-CHANGED

- Level: Item · Owner: `BL_ITEM_ENT.ENTRY_LOC_CD` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 28 total / 20 active (non-blank, non-comment)
- Built-ins: SET_ITEM_PROPERTY
- Program units (form): –
- Library / DB package calls: INTRFACE.MAKE_FIELD_ENTRABLE

```plsql
BEGIN
	--ENTRY_LOC_CD
	IF :BL_ITEM_ENT.ENTRY_LOC_CD = 4 THEN
		SET_ITEM_PROPERTY('BL_ITEM_ENT.EXIT_REQ_NBR',VISIBLE , PROPERTY_TRUE);
		SET_ITEM_PROPERTY('BL_ITEM_ENT.EXIT_REQ_DT',VISIBLE , PROPERTY_TRUE);
		SET_ITEM_PROPERTY('BL_ITEM_ENT.OUT_ITEM_SEQ',VISIBLE , PROPERTY_TRUE);
		SET_ITEM_PROPERTY('BL_ITEM_ENT.BTN_LOV',VISIBLE , PROPERTY_TRUE);
		SET_ITEM_PROPERTY('BL_ITEM_ENT.BTN_LOV',ENABLED , PROPERTY_TRUE);

		INTRFACE.MAKE_FIELD_ENTRABLE('BL_ITEM_ENT.EXIT_REQ_NBR', TRUE);
		INTRFACE.MAKE_FIELD_ENTRABLE('BL_ITEM_ENT.EXIT_REQ_DT', FALSE);
		INTRFACE.MAKE_FIELD_ENTRABLE('BL_ITEM_ENT.OUT_ITEM_SEQ', FALSE);



	ELSE
		SET_ITEM_PROPERTY('BL_ITEM_ENT.EXIT_REQ_NBR',VISIBLE , PROPERTY_FALSE);
		SET_ITEM_PROPERTY('BL_ITEM_ENT.EXIT_REQ_DT',VISIBLE , PROPERTY_FALSE);
		SET_ITEM_PROPERTY('BL_ITEM_ENT.OUT_ITEM_SEQ',VISIBLE , PROPERTY_FALSE);
		SET_ITEM_PROPERTY('BL_ITEM_ENT.BTN_LOV',VISIBLE , PROPERTY_FALSE);

		:BL_ITEM_ENT.EXIT_REQ_NBR := NULL;
		:BL_ITEM_ENT.EXIT_REQ_DT := NULL;
		:BL_ITEM_ENT.OUT_ITEM_SEQ := NULL;

	END IF;

END;
```

#### BL_ITEM_ENT.ENTRY_RMRKS · KEY-LISTVAL

- Level: Item · Owner: `BL_ITEM_ENT.ENTRY_RMRKS` · Execution hierarchy: default (Override)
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

#### BL_ITEM_ENT.OPERATION_YARD_IN · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BL_ITEM_ENT.OPERATION_YARD_IN` · Execution hierarchy: default (Override)
- Lines: 20 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
/*
DECLARE
	GDATE_YEAR NUMBER;
	GDATE DATE;
	Ret  number;
BEGIN
	IF :System.TRIGGER_ITEM = :System.CURSOR_ITEM THEN
			IF :System.Cursor_Value IS NOT NULL THEN
			GDATE := TO_DATE(:System.Cursor_Value);
			GDATE_YEAR := TO_NUMBER(TO_CHAR(GDATE, 'YYYY'));
			IF GDATE_YEAR < 1950 THEN
				RET := STR.DispAlert('التاريخ الميلادي خارج المدي المسموح به - إتصل بالمساندة الفنية' ,'SYSTEM_ERROR');
				RAISE FORM_TRIGGER_FAILURE;
			END IF;
			END IF;
	END IF;
END;
*/
NULL;
```

#### BL_ITEM_ENT.OPERATION_YARD_IN · KEY-LISTVAL

- Level: Item · Owner: `BL_ITEM_ENT.OPERATION_YARD_IN` · Execution hierarchy: default (Override)
- Lines: 26 total / 25 active (non-blank, non-comment)
- Built-ins: GET_BLOCK_PROPERTY, GET_ITEM_PROPERTY, GET_RECORD_PROPERTY
- Program units (form): –
- Library / DB package calls: INTRFACE.DISP_CALENDAR

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
IF :SYSTEM.MODE <> 'ENTER-QUERY' THEN
	IF Get_Record_Property(:SYSTEM.CURSOR_RECORD,:SYSTEM.CURSOR_BLOCK,STATUS) IN ('NEW', 'INSERT') THEN
		IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, INSERT_ALLOWED) = 'TRUE' THEN
				IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, ENABLED) = 'TRUE' THEN
					IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, INSERT_ALLOWED) = 'TRUE' THEN
								intrface.Disp_Calendar('G', 3, 2, FALSE);
					END IF;
				END IF;
		END IF;
	ELSE
		IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, UPDATE_ALLOWED) = 'TRUE'	THEN
				IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, ENABLED) = 'TRUE' THEN
					IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, UPDATE_ALLOWED) = 'TRUE' THEN
								intrface.Disp_Calendar('G', 3, 2, FALSE);
					END IF;
				END IF;
		END IF;
	END IF;
ELSE
	IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, QUERY_ALLOWED) = 'TRUE' THEN
		IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, QUERYABLE) = 'TRUE' THEN
				intrface.Disp_Calendar('G', 3, 2, FALSE);
		END IF;
	END IF;
END IF;
```

#### BL_ITEM_ENT.OPERATION_YARD_IN · KEY-F4

- Level: Item · Owner: `BL_ITEM_ENT.OPERATION_YARD_IN` · Execution hierarchy: default (Override)
- Lines: 26 total / 25 active (non-blank, non-comment)
- Built-ins: GET_BLOCK_PROPERTY, GET_ITEM_PROPERTY, GET_RECORD_PROPERTY
- Program units (form): –
- Library / DB package calls: INTRFACE.DISP_DATE_CON

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
IF :SYSTEM.MODE <> 'ENTER-QUERY' THEN
	IF Get_Record_Property(:SYSTEM.CURSOR_RECORD,:SYSTEM.CURSOR_BLOCK,STATUS) IN ('NEW', 'INSERT') THEN
		IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, INSERT_ALLOWED) = 'TRUE' THEN
				IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, ENABLED) = 'TRUE' THEN
					IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, INSERT_ALLOWED) = 'TRUE' THEN
								intrface.Disp_date_con('G', 2, 1);
					END IF;
				END IF;
		END IF;
	ELSE
		IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, UPDATE_ALLOWED) = 'TRUE'	THEN
				IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, ENABLED) = 'TRUE' THEN
					IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, UPDATE_ALLOWED) = 'TRUE' THEN
								intrface.Disp_date_con('G', 2, 1);
					END IF;
				END IF;
		END IF;
	END IF;
ELSE
	IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, QUERY_ALLOWED) = 'TRUE' THEN
		IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, QUERYABLE) = 'TRUE' THEN
				intrface.Disp_date_con('G', 2, 1);
		END IF;
	END IF;
END IF;
```

#### BL_ITEM_ENT.OPERATION_YARD_OUT · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BL_ITEM_ENT.OPERATION_YARD_OUT` · Execution hierarchy: default (Override)
- Lines: 20 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
/*
DECLARE
	GDATE_YEAR NUMBER;
	GDATE DATE;
	Ret  number;
BEGIN
	IF :System.TRIGGER_ITEM = :System.CURSOR_ITEM THEN
			IF :System.Cursor_Value IS NOT NULL THEN
			GDATE := TO_DATE(:System.Cursor_Value);
			GDATE_YEAR := TO_NUMBER(TO_CHAR(GDATE, 'YYYY'));
			IF GDATE_YEAR < 1950 THEN
				RET := STR.DispAlert('التاريخ الميلادي خارج المدي المسموح به - إتصل بالمساندة الفنية' ,'SYSTEM_ERROR');
				RAISE FORM_TRIGGER_FAILURE;
			END IF;
			END IF;
	END IF;
END;
*/
NULL;
```

#### BL_ITEM_ENT.OPERATION_YARD_OUT · KEY-LISTVAL

- Level: Item · Owner: `BL_ITEM_ENT.OPERATION_YARD_OUT` · Execution hierarchy: default (Override)
- Lines: 26 total / 25 active (non-blank, non-comment)
- Built-ins: GET_BLOCK_PROPERTY, GET_ITEM_PROPERTY, GET_RECORD_PROPERTY
- Program units (form): –
- Library / DB package calls: INTRFACE.DISP_CALENDAR

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
IF :SYSTEM.MODE <> 'ENTER-QUERY' THEN
	IF Get_Record_Property(:SYSTEM.CURSOR_RECORD,:SYSTEM.CURSOR_BLOCK,STATUS) IN ('NEW', 'INSERT') THEN
		IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, INSERT_ALLOWED) = 'TRUE' THEN
				IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, ENABLED) = 'TRUE' THEN
					IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, INSERT_ALLOWED) = 'TRUE' THEN
								intrface.Disp_Calendar('G', 3, 2, FALSE);
					END IF;
				END IF;
		END IF;
	ELSE
		IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, UPDATE_ALLOWED) = 'TRUE'	THEN
				IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, ENABLED) = 'TRUE' THEN
					IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, UPDATE_ALLOWED) = 'TRUE' THEN
								intrface.Disp_Calendar('G', 3, 2, FALSE);
					END IF;
				END IF;
		END IF;
	END IF;
ELSE
	IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, QUERY_ALLOWED) = 'TRUE' THEN
		IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, QUERYABLE) = 'TRUE' THEN
				intrface.Disp_Calendar('G', 3, 2, FALSE);
		END IF;
	END IF;
END IF;
```

#### BL_ITEM_ENT.OPERATION_YARD_OUT · KEY-F4

- Level: Item · Owner: `BL_ITEM_ENT.OPERATION_YARD_OUT` · Execution hierarchy: default (Override)
- Lines: 26 total / 25 active (non-blank, non-comment)
- Built-ins: GET_BLOCK_PROPERTY, GET_ITEM_PROPERTY, GET_RECORD_PROPERTY
- Program units (form): –
- Library / DB package calls: INTRFACE.DISP_DATE_CON

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
IF :SYSTEM.MODE <> 'ENTER-QUERY' THEN
	IF Get_Record_Property(:SYSTEM.CURSOR_RECORD,:SYSTEM.CURSOR_BLOCK,STATUS) IN ('NEW', 'INSERT') THEN
		IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, INSERT_ALLOWED) = 'TRUE' THEN
				IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, ENABLED) = 'TRUE' THEN
					IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, INSERT_ALLOWED) = 'TRUE' THEN
								intrface.Disp_date_con('G', 2, 1);
					END IF;
				END IF;
		END IF;
	ELSE
		IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, UPDATE_ALLOWED) = 'TRUE'	THEN
				IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, ENABLED) = 'TRUE' THEN
					IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, UPDATE_ALLOWED) = 'TRUE' THEN
								intrface.Disp_date_con('G', 2, 1);
					END IF;
				END IF;
		END IF;
	END IF;
ELSE
	IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, QUERY_ALLOWED) = 'TRUE' THEN
		IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, QUERYABLE) = 'TRUE' THEN
				intrface.Disp_date_con('G', 2, 1);
		END IF;
	END IF;
END IF;
```

#### BL_ITEM_ENT.EXIT_REQ_NBR · KEY-LISTVAL

- Level: Item · Owner: `BL_ITEM_ENT.EXIT_REQ_NBR` · Execution hierarchy: default (Override)
- Lines: 37 total / 35 active (non-blank, non-comment)
- Built-ins: GET_BLOCK_PROPERTY, GET_ITEM_PROPERTY, GET_RECORD_PROPERTY, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CALL_OUT_REQ_NBR_LOV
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
CALL_OUT_REQ_NBR_LOV ;
END;
```

#### BL_ITEM_ENT.BTN_LOV · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `BL_ITEM_ENT.BTN_LOV` · Execution hierarchy: default (Override)
- Lines: 7 total / 5 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
NULL;

BEGIN
go_item('BL_ITEM_ENT.EXIT_REQ_NBR');
do_key('List_values');
END;
```

#### BL_ITEM_ENT.EXIT_REQ_DT · KEY-LISTVAL

- Level: Item · Owner: `BL_ITEM_ENT.EXIT_REQ_DT` · Execution hierarchy: default (Override)
- Lines: 26 total / 25 active (non-blank, non-comment)
- Built-ins: GET_BLOCK_PROPERTY, GET_ITEM_PROPERTY, GET_RECORD_PROPERTY
- Program units (form): –
- Library / DB package calls: INTRFACE.DISP_CALENDAR

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
IF :SYSTEM.MODE <> 'ENTER-QUERY' THEN
	IF Get_Record_Property(:SYSTEM.CURSOR_RECORD,:SYSTEM.CURSOR_BLOCK,STATUS) IN ('NEW', 'INSERT') THEN
		IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, INSERT_ALLOWED) = 'TRUE' THEN
				IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, ENABLED) = 'TRUE' THEN
					IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, INSERT_ALLOWED) = 'TRUE' THEN
								intrface.Disp_Calendar('H', 3, 2, FALSE);
					END IF;
				END IF;
		END IF;
	ELSE
		IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, UPDATE_ALLOWED) = 'TRUE'	THEN
				IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, ENABLED) = 'TRUE' THEN
					IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, UPDATE_ALLOWED) = 'TRUE' THEN
								intrface.Disp_Calendar('H', 3, 2, FALSE);
					END IF;
				END IF;
		END IF;
	END IF;
ELSE
	IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, QUERY_ALLOWED) = 'TRUE' THEN
		IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, QUERYABLE) = 'TRUE' THEN
				intrface.Disp_Calendar('H', 3, 2, FALSE);
		END IF;
	END IF;
END IF;
```

#### BL_ITEM_ENT.EXIT_REQ_DT · KEY-F4

- Level: Item · Owner: `BL_ITEM_ENT.EXIT_REQ_DT` · Execution hierarchy: default (Override)
- Lines: 26 total / 25 active (non-blank, non-comment)
- Built-ins: GET_BLOCK_PROPERTY, GET_ITEM_PROPERTY, GET_RECORD_PROPERTY
- Program units (form): –
- Library / DB package calls: INTRFACE.DISP_DATE_CON

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
IF :SYSTEM.MODE <> 'ENTER-QUERY' THEN
	IF Get_Record_Property(:SYSTEM.CURSOR_RECORD,:SYSTEM.CURSOR_BLOCK,STATUS) IN ('NEW', 'INSERT') THEN
		IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, INSERT_ALLOWED) = 'TRUE' THEN
				IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, ENABLED) = 'TRUE' THEN
					IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, INSERT_ALLOWED) = 'TRUE' THEN
								intrface.Disp_date_con('H', 2, 1);
					END IF;
				END IF;
		END IF;
	ELSE
		IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, UPDATE_ALLOWED) = 'TRUE'	THEN
				IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, ENABLED) = 'TRUE' THEN
					IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, UPDATE_ALLOWED) = 'TRUE' THEN
								intrface.Disp_date_con('H', 2, 1);
					END IF;
				END IF;
		END IF;
	END IF;
ELSE
	IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, QUERY_ALLOWED) = 'TRUE' THEN
		IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, QUERYABLE) = 'TRUE' THEN
				intrface.Disp_date_con('H', 2, 1);
		END IF;
	END IF;
END IF;
```

#### BL_ITEM_ENT.EXIT_REQ_DT · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BL_ITEM_ENT.EXIT_REQ_DT` · Execution hierarchy: default (Override)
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

#### BL_ITEM_ENT.OUT_ITEM_SEQ · KEY-LISTVAL

- Level: Item · Owner: `BL_ITEM_ENT.OUT_ITEM_SEQ` · Execution hierarchy: default (Override)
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

Triggers of this level without code in the XML (165):

| Block | Trigger | Count | Source status | Owners |
|---|---|---|---|---|
| TITLE | KEY-LISTVAL | 5 | MISSING SOURCE (OLB parent) | TITLE.CGSO$CHAR_ARB_ED, TITLE.CGSO$CHAR_ARB_DO_ENB_Y, TITLE.CGSO$CHAR_ARB_MLINE, TITLE.CGSO$CHAR_ARB, TITLE.CGSO$CHAR_ARB_DO |
| EDI_MSG | WHEN-BUTTON-PRESSED | 1 | MISSING SOURCE (OLB parent) | EDI_MSG.EDI_MSG_LOVE_BUT |
| LSIDE | WHEN-MOUSE-ENTER | 50 | MISSING SOURCE (OLB parent) | LSIDE.FN1 … LSIDE.FN26 |
| LSIDE | WHEN-MOUSE-LEAVE | 50 | MISSING SOURCE (OLB parent) | LSIDE.FN1 … LSIDE.FN26 |
| LSIDE | WHEN-MOUSE-CLICK | 50 | MISSING SOURCE (OLB parent) | LSIDE.FN1 … LSIDE.FN26 |
| TOOLBAR | WHEN-BUTTON-PRESSED | 8 | MISSING SOURCE (OLB parent) | TOOLBAR.CLEAR_ALL … TOOLBAR.PAGE_UP |
| VC | KEY-LISTVAL | 1 | MISSING SOURCE (OLB parent) | VC.MEAN_MFST_TYPE3 |

## 7. LOVs & Record Groups

| LOV | Title | Record group | Return items (column → item) | Attached to items | Validate from list | Auto-display |
|---|---|---|---|---|---|---|
| CGDV$VBI_MFST_TYPE2 | Valid values for نوع المانفيست | CGDV$MFST_TYPES2 | RV_LOW_VALUE → VBI.MFST_TYPE2 | VBI.MFST_TYPE2 | not in XML (item property `ValidateFromList` absent → default/OLB) | default/OLB |
| CGFK$VBI_L_VB_BL_NBR | Valid values for رقم البوليصة | CGFK$VBI_L_VB_BL_NBR | DCLTN_DCLTN_STA_CD → VBI.DCLTN_DCLTN_STA_CD; BL_SEQ2 → VBI.BL_SEQ2; PORT_CD2 → VBI.PORT_CD2; MFST_TYPE2 → VBI.MFST_TYPE2; MFST_NBR2 → VBI.MFST_NBR2; MFST_DT2 → VBI.MFST_DT2; L_VB_BL_NBR → VBI.L_VB_BL_NBR; L_CTRY_CRTY_ARBC_NAME → VBI.L_CTRY_CRTY_ARBC_NAME; L_VB_CTRY_CD → VBI.L_VB_CTRY_CD; L_FP_PORT_ENG_NAME → VBI.L_FP_PORT_ENG_NAME; DCLTN_DCLTN_NBR → VBI.DCLTN_DCLTN_NBR; DCLTN_DCLTN_DT → VBI.DCLTN_DCLTN_DT; IMP2_ARBC_IMPR_NAME → VBI.IMP2_ARBC_IMPR_NAME; DCLTN_PRINT_CNT → VBI.DCLTN_PRINT_CNT; DCLTN_AGENT_NBR → VBI.DCLTN_AGENT_NBR; DCLTN_EDI_STA_CD → VBI.DCLTN_EDI_STA_CD; L_VB_FRGN_PORT_TYPE_CD → VBI.L_VB_FRGN_PORT_TYPE_CD; L_VB_FRGN_PORT_CD → VBI.L_VB_FRGN_PORT_CD; L_VB_BL_STG_CD → VBI.L_VB_BL_STG_CD; L_VB_DCLTN_ISN → VBI.L_VB_DCLTN_ISN | VBI.L_VB_BL_NBR | not in XML (item property `ValidateFromList` absent → default/OLB) | default/OLB |
| CGFK$VC_L_CNTT_CNTNR_TYPE | Valid values for نوع الحاوية | CGFK$VC_L_CNTT_CNTNR_TYPE | L_CNTT_CNTNR_TYPE → VC.L_CNTT_CNTNR_TYPE | VC.L_CNTT_CNTNR_TYPE | not in XML (item property `ValidateFromList` absent → default/OLB) | default/OLB |
| CGFK$VC_MFST_NBR3 | Valid values for مانفيست | CGFK$VC_MFST_NBR3 | MFST_NBR3 → VC.MFST_NBR3 | VC.MFST_NBR3 | not in XML (item property `ValidateFromList` absent → default/OLB) | default/OLB |
| CGDV$VC_MEAN_MFST_TYPE3 | Valid values for نوعه | CGDV$MFST_TYPES | RV_MEANING → VC.MEAN_MFST_TYPE3; RV_LOW_VALUE → VC.MFST_TYPE3 | VC.MEAN_MFST_TYPE3 | not in XML (item property `ValidateFromList` absent → default/OLB) | default/OLB |

### 7.1 Record groups

#### CGDV$MFST_TYPES2
- Type: Query · Attached to LOV: yes · Comment: CGDV.D.MFST_TYPES.L
- Columns: RV_LOW_VALUE (1)

```sql
SELECT  substr(RV_LOW_VALUE,1,1)  RV_LOW_VALUE
FROM    CG_REF_CODES
WHERE   RV_DOMAIN = 'MFST_TYPES'
ORDER BY  RV_LOW_VALUE
```


#### CGFK$VBI_L_VB_BL_NBR
- Type: Query · Attached to LOV: yes
- Columns: DCLTN_DCLTN_STA_CD Number(2), BL_SEQ2 Number(8), PORT_CD2 Number(3), MFST_TYPE2 Number(1), MFST_NBR2 Number(6), MFST_DT2 Date(0), L_VB_BL_NBR (25), L_CTRY_CRTY_ARBC_NAME (50), L_VB_CTRY_CD Number(3), L_FP_PORT_ENG_NAME (40), DCLTN_DCLTN_NBR Number(10), DCLTN_DCLTN_DT Date(0), IMP2_ARBC_IMPR_NAME (200), DCLTN_PRINT_CNT Number(3), DCLTN_AGENT_NBR Number(10), DCLTN_EDI_STA_CD Number(2), L_VB_FRGN_PORT_TYPE_CD (1), L_VB_FRGN_PORT_CD (3), L_VB_BL_STG_CD Number(1), L_VB_DCLTN_ISN Number(10)

```sql
SELECT DCLTN.DCLTN_STA_CD  DCLTN_DCLTN_STA_CD  /* CG$FK */
      ,L_VB.BL_SEQ  BL_SEQ2
      ,L_VB.PORT_CD  PORT_CD2
      ,L_VB.MFST_TYPE  MFST_TYPE2
      ,L_VB.MFST_NBR  MFST_NBR2
      ,L_VB.MFST_DT  MFST_DT2
      ,L_VB.BL_NBR  L_VB_BL_NBR
      ,L_CTRY.CRTY_ARBC_NAME  L_CTRY_CRTY_ARBC_NAME
      ,L_VB.CTRY_CD  L_VB_CTRY_CD
      ,L_FP.PORT_ENG_NAME  L_FP_PORT_ENG_NAME
      ,DCLTN.DCLTN_NBR  DCLTN_DCLTN_NBR
      ,DCLTN.DCLTN_DT  DCLTN_DCLTN_DT
      ,IMP2.ARBC_IMPR_NAME  IMP2_ARBC_IMPR_NAME
      ,DCLTN.PRINT_CNT  DCLTN_PRINT_CNT
      ,DCLTN.AGENT_NBR  DCLTN_AGENT_NBR
      ,DCLTN.EDI_STA_CD  DCLTN_EDI_STA_CD
      ,L_VB.FRGN_PORT_TYPE_CD  L_VB_FRGN_PORT_TYPE_CD
      ,L_VB.FRGN_PORT_CD  L_VB_FRGN_PORT_CD
      ,L_VB.BL_STG_CD  L_VB_BL_STG_CD
      ,L_VB.DCLTN_ISN  L_VB_DCLTN_ISN
FROM   VSSL_BLS L_VB
      ,DECLARATIONS DCLTN
      ,IMPORTERS IMP2
      ,FORIEGN_PORTS L_FP
      ,COUNTRIES L_CTRY
WHERE  DCLTN.PORT_CD (+) = L_VB.PORT_CD
AND    DCLTN.DCLTN_ISN (+) = L_VB.DCLTN_ISN
AND    IMP2.PORT_CD (+) = DCLTN.PORT_CD
AND    IMP2.IMPR_NBR (+) = DCLTN.AGENT_NBR
AND    L_FP.PORT_CD (+) = L_VB.FRGN_PORT_CD
AND    L_FP.CTRY_CD (+) = L_VB.CTRY_CD
AND    L_FP.PORT_TYPE_CD (+) = L_VB.FRGN_PORT_TYPE_CD
AND    L_CTRY.CTRY_CD (+) = L_FP.CTRY_CD
AND    L_VB.PORT_CD = :VBI.PORT_CD2
AND    L_VB.MFST_TYPE = :VBI.MFST_TYPE2
AND    L_VB.MFST_NBR = :VBI.MFST_NBR2
AND    L_VB.MFST_DT = :VBI.MFST_DT2
```


#### CGFK$VC_L_CNTT_CNTNR_TYPE
- Type: Query · Attached to LOV: yes
- Columns: L_CNTT_CNTNR_TYPE (40)

```sql
SELECT L_CNTT.CNTNR_TYPE  L_CNTT_CNTNR_TYPE  /* CG$FK */
      ,L_CNTT.CNTNR_TYPE_CD  CNTNR_TYPE_CD
FROM   CNTNR_TYPES L_CNTT
```


#### CGFK$VC_MFST_NBR3
- Type: Query · Attached to LOV: yes
- Columns: MFST_NBR3 Number(6)

```sql
SELECT MFST_NBR  MFST_NBR3  /* CG$FK */
      ,MFST_DT  MFST_DT3
      ,MFST_TYPE  MFST_TYPE3
      ,PORT_CD  PORT_CD3
FROM   VSSL_MFSTS
```


#### CGDV$MFST_TYPES
- Type: Query · Attached to LOV: yes · Comment: CGDV.D.MFST_TYPES.L.M
- Columns: RV_LOW_VALUE (1), RV_MEANING (26)

```sql
SELECT  substr(RV_LOW_VALUE,1,1)  RV_LOW_VALUE
      , substr(RV_MEANING,1,26)  RV_MEANING
FROM    CG_REF_CODES
WHERE   RV_DOMAIN = 'MFST_TYPES'
ORDER BY  RV_LOW_VALUE
```



## 8. Canvases & Windows

| Canvas | Type | Window | Size (W×H) | Viewport | Tab pages | Items shown | Subclassed from |
|---|---|---|---|---|---|---|---|
| LSIDE | Content (default) / OLB | default/OLB | – | – | – | 0: – | CIC_OLB.olb:LSIDE |
| EDI_MSG | Content (default) / OLB | default/OLB | – | – | – | 0: – | CIC_OLB.olb:EDI_MSG |
| TITLE | Content (default) / OLB | default/OLB | – | – | – | 0: – | CIC_OLB.olb:TITLE |
| TOOLBAR | Content (default) / OLB | default/OLB | – | – | – | 0: – | CIC_OLB.olb:TOOLBAR |
| CG$PAGE_1 | Content (default) / OLB | CGSO$WINDOW_1 | 8400×5600 | 0×5600 | – | 23: SEARCH_CNTNR, MFST_NBR3, MFST_DT3, MEAN_MFST_TYPE3, CNTNR_SEQ2, CNTNR_MRK, L_CNTT_CNTNR_TYPE, ITEM_SEQ2, BL_SEQ2, L_VB_BL_NBR, ITEM_GDS_DESC, DCLTN_DCLTN_NBR, DCLTN_DCLTN_DT, IMP2_ARBC_IMPR_NAME, ENTRY_DT, ENTRY_LOC_CD, ENTRY_RMRKS, OPERATION_YARD_IN, OPERATION_YARD_OUT, EXIT_REQ_NBR, BTN_LOV, EXIT_REQ_DT, OUT_ITEM_SEQ | cic_olb.olb:CGSO$CANVAS |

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
| CG$PAGE_1 | CG_RECT_2 | not in XML (OLB sub-object) | CIC_OLB.olb:CG_RECT |
| CG$PAGE_1 | CG_RECT_3 | not in XML (OLB sub-object) | CIC_OLB.olb:CG_RECT |
| CG$PAGE_1 | CG_RECT_4 | not in XML (OLB sub-object) | CIC_OLB.olb:CG_RECT |


## 9. Program Units

| # | Name | Type | Lines (total / active) | Called by | Uses built-ins | Calls (form PUs) | Library / DB calls |
|---|---|---|---|---|---|---|---|
| 1 | CHECK_TIMEOUT | Function | 34 / 10 | not referenced in XML code | TEXT_IO | – | NIB.CHECK_TIMEOUT |
| 2 | MOUSE_CLICK | Procedure | 10 / 7 | not referenced in XML code | COPY, GO_ITEM, NAME_IN, SET_ITEM_PROPERTY | EXECUTE_FUNCTION | – |
| 3 | TOGGEL_WND | Procedure | 27 / 5 | not referenced in XML code | – | – | NIB.TOGGEL_WND |
| 4 | PRINT_REPORT | Procedure | 121 / 14 | not referenced in XML code | – | – | NIB.PRINT_REPORT |
| 5 | EXECUTE_FUNCTION | Procedure | 160 / 144 | PU MOUSE_CLICK, TOOLBAR.KEY-NEXT-ITEM | ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DEFAULT_VALUE, DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, ID_NULL, NAME_IN, SET_VIEW_PROPERTY, RAISE FORM_TRIGGER_FAILURE | EXEC_FUNS | ADJ_PRN.ADJ_REPORT_PRINTER, REP.RUN_PRODUCT, STR.DISPALERT, TMPLT.FUN_ITEMS |
| 6 | TERMINATE_FUN | Procedure | 17 / 7 | PU CHECK_BEFORE_INSERT, PU DO_INSERT_IN_BL_IT_ENTRY, PU EXEC_FUNS, PU SADR_INI | – | – | NIB.TERMINATE_FUN |
| 7 | CHECK_EDI_MSG_LOV | Function | 26 / 9 | not referenced in XML code | – | – | NIB.CHECK_EDI_MSG_LOV |
| 8 | CHECK_EDI_MSG_TIMER | Function | 26 / 9 | not referenced in XML code | – | – | NIB.CHECK_EDI_MSG_TIMER |
| 9 | CHECK_EDI_ROLE_ID | Function | 42 / 9 | not referenced in XML code | – | – | NIB.CHECK_EDI_ROLE_ID |
| 10 | EDI_MSG_LOV | Procedure | 40 / 8 | not referenced in XML code | – | – | NIB.EDI_MSG_LOV |
| 11 | FOR_EDI_MSG | Procedure | 26 / 5 | not referenced in XML code | – | – | NIB.FOR_EDI_MSG |
| 12 | RETURN_MSG | Procedure | 19 / 6 | not referenced in XML code | – | – | NIB.RETURN_MSG |
| 13 | TURN_MSG | Procedure | 19 / 6 | not referenced in XML code | – | – | NIB.TURN_MSG |
| 14 | WHEN_TIMER_EXPIRED_MSG | Procedure | 32 / 8 | not referenced in XML code | – | – | NIB.WHEN_TIMER_EXPIRED_MSG |
| 15 | CG$WHEN_NEW_FORM_INSTANCE | Procedure | 23 / 14 | FORM.KEY-CLRFRM, FORM.WHEN-NEW-FORM-INSTANCE | – | CGBS$SET_QUERY_MODE, CGDV$POPULATE_DYNAMIC_LISTS | CGBS$.SET_RELATIONS, CGTE$OTHER_EXCEPTIONS |
| 16 | CGDV$POPULATE_DYNAMIC_LISTS | Procedure | 25 / 21 | PU CG$WHEN_NEW_FORM_INSTANCE | CREATE_GROUP_FROM_QUERY, DELETE_GROUP, POPULATE_GROUP, POPULATE_LIST | – | – |
| 17 | CGFK$QRY_VC_VC_CT_FK | Procedure | 22 / 20 | VC.POST-QUERY | – | – | – |
| 18 | CG$SPSS3140_PROD_GLOBALS | Package Spec | 5 / 4 | VBI.POST-QUERY, VBI.PRE-QUERY, VC.POST-QUERY, VC.PRE-QUERY | – | – | – |
| 19 | CGFK$QRY_VBI_VBI_VB_FK | Procedure | 86 / 84 | VBI.POST-QUERY | – | – | DCLTN.DCLTN_ISN, DCLTN.PORT_CD, IMP2.IMPR_NBR, IMP2.PORT_CD, L_CTRY.CTRY_CD, L_FP.CTRY_CD, L_FP.PORT_CD, L_FP.PORT_TYPE_CD |
| 20 | CGTE$CHECK_CONSTRAINT_VIO | Function | 31 / 23 | VBI.ON-ERROR, VC.ON-ERROR | – | – | CGTE$STRIP_CONSTRAINT, CGTE$STRIP_FIRST_ERROR, DES$FORM_ERRORS.PUSH |
| 21 | CGBS$TOGGLE | Procedure | 24 / 15 | FORM.KEY-MENU | – | CGBS$MESSAGE_QUERY_MODE, CGBS$SET_QUERY_MODE | CGBS$.COORD_VISIBLE_BLKS, CGBS$.SET_RELATIONS |
| 22 | CGBS$SET_QUERY_MODE | Procedure | 7 / 5 | PU CG$WHEN_NEW_FORM_INSTANCE, PU CGBS$TOGGLE | – | – | – |
| 23 | CGBS$MESSAGE_QUERY_MODE | Procedure | 11 / 9 | PU CGBS$TOGGLE | – | – | DES$FORM_ERRORS.PUSH |
| 24 | SADR_INI | Procedure | 100 / 60 | BL_ITEM_ENT.POST-INSERT, BL_ITEM_ENT.POST-UPDATE, PU EXEC_FUNS | FORMS_DDL | TERMINATE_FUN | ACTIVITY.ADD_ACTIVITY, EDI_TRG.DATABASE_XML_CREATE, GNRL.GET_CUSTOMS_SETTING, LIB_USR.PRTL_NEBRAS_SERVICES.BL_PARTS_APPLIED |
| 25 | EXEC_FUNS | Procedure | 75 / 55 | PU EXECUTE_FUNCTION | – | DEL_BL_IT_ENTRY, DO_INSERT_IN_BL_IT_ENTRY, SADR_INI, TERMINATE_FUN | STR.DISPALERT |
| 26 | DO_INSERT_IN_BL_IT_ENTRY | Procedure | 157 / 133 | PU EXEC_FUNS | FIRST_RECORD, FORMS_DDL, GO_BLOCK, LAST_RECORD, NEXT_RECORD, RAISE FORM_TRIGGER_FAILURE | CHECK_BEFORE_INSERT, TERMINATE_FUN | ACTIVITY.ADD_ACTIVITY, GNRL.GET_CUSTOMS_SETTING, SEA_SHPMT.CNTNR_MOVMENT, STR.DISPALERT |
| 27 | DEL_BL_IT_ENTRY | Procedure | 42 / 33 | PU EXEC_FUNS | FIRST_RECORD, NEXT_RECORD, COMMIT (DB) | – | STR.DISPALERT |
| 28 | CHECK_BEFORE_INSERT | Procedure | 211 / 192 | PU DO_INSERT_IN_BL_IT_ENTRY | FORMS_DDL | TERMINATE_FUN | GNRL.GET_CUSTOMS_SETTING, STR.DISPALERT, STR.DISPARBMSG |
| 29 | CALL_OUT_REQ_NBR_LOV | Procedure | 56 / 51 | BL_ITEM_ENT.EXIT_REQ_NBR.KEY-LISTVAL | ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, ID_NULL, RAISE FORM_TRIGGER_FAILURE | CALL_OUT_ITEMS_LOV | STR.DISPALERT |
| 30 | CALL_OUT_ITEMS_LOV | Procedure | 33 / 29 | PU CALL_OUT_REQ_NBR_LOV | ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, ID_NULL, RAISE FORM_TRIGGER_FAILURE | – | STR.DISPALERT |
| 31 | ADJ_FUNS | Procedure | 5 / 5 | FORM.KEY-F9, TOOLBAR.FUN_BUT.WHEN-MOUSE-DOWN | – | – | – |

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

### PU CGDV$POPULATE_DYNAMIC_LISTS (Procedure, 25 lines)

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
    'WHERE  RV_DOMAIN = ''BL_ITEM_ENTRY_LOC'' '||
    'ORDER BY  2');
  temp := populate_group(rg_id);
  populate_list('BL_ITEM_ENT.ENTRY_LOC_CD', rg_id);
  delete_group(rg_id);

  rg_id := create_group_from_query('CGDV$DLRG',
    'SELECT RV_MEANING, RV_LOW_VALUE '||
    'FROM   CG_REF_CODES '||
    'WHERE  RV_DOMAIN = ''ENTRY_TYPES'' '||
    'ORDER BY  2');
  temp := populate_group(rg_id);
  populate_list('BL_ITEM_ENT.ENTRY_TYPE_CD', rg_id);
  delete_group(rg_id);

END;
```

### PU CGFK$QRY_VC_VC_CT_FK (Procedure, 22 lines)

```plsql
/* CGFK$QRY_VC_VC_CT_FK */
PROCEDURE CGFK$QRY_VC_VC_CT_FK(
   P_L_CNTT_CNTNR_TYPE IN OUT VARCHAR2      /* Value in Item :VC.L_CNTT_CNTNR_TYPE. */
  ,P_CNTNR_TYPE_CD     IN     NUMBER  ) IS  /* Value in Item :VC.CNTNR_TYPE_CD.     */
/* Query foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT L_CNTT.CNTNR_TYPE
      FROM   CNTNR_TYPES L_CNTT
      WHERE  L_CNTT.CNTNR_TYPE_CD = P_CNTNR_TYPE_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_L_CNTT_CNTNR_TYPE;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CG$SPSS3140_PROD_GLOBALS (Package Spec, 5 lines)

```plsql
/* CG$SPSS3140_PROD_GLOBALS */
PACKAGE CG$SPSS3140_PROD_GLOBALS IS
VBI_WHERE VARCHAR2(2000) := 'first_time'; /* Block default where clause */
VC_WHERE  VARCHAR2(2000) := 'first_time'; /* Block default where clause */
END;
```

### PU CGFK$QRY_VBI_VBI_VB_FK (Procedure, 86 lines)

```plsql
/* CGFK$QRY_VBI_VBI_VB_FK */
PROCEDURE CGFK$QRY_VBI_VBI_VB_FK(
   P_L_CTRY_CRTY_ARBC_NAME  IN OUT VARCHAR2      /* Value in Item :VBI.L_CTRY_CRTY_ARBC_NAME.  */
  ,P_L_FP_PORT_ENG_NAME     IN OUT VARCHAR2      /* Value in Item :VBI.L_FP_PORT_ENG_NAME.     */
  ,P_IMP2_ARBC_IMPR_NAME    IN OUT VARCHAR2      /* Value in Item :VBI.IMP2_ARBC_IMPR_NAME.    */
  ,P_DCLTN_EDI_STA_CD       IN OUT NUMBER        /* Value in Item :VBI.DCLTN_EDI_STA_CD.       */
  ,P_DCLTN_AGENT_NBR        IN OUT NUMBER        /* Value in Item :VBI.DCLTN_AGENT_NBR.        */
  ,P_DCLTN_PRINT_CNT        IN OUT NUMBER        /* Value in Item :VBI.DCLTN_PRINT_CNT.        */
  ,P_DCLTN_DCLTN_DT         IN OUT DATE          /* Value in Item :VBI.DCLTN_DCLTN_DT.         */
  ,P_DCLTN_DCLTN_NBR        IN OUT NUMBER        /* Value in Item :VBI.DCLTN_DCLTN_NBR.        */
  ,P_DCLTN_DCLTN_STA_CD     IN OUT NUMBER        /* Value in Item :VBI.DCLTN_DCLTN_STA_CD.     */
  ,P_L_VB_DCLTN_ISN         IN OUT NUMBER        /* Value in Item :VBI.L_VB_DCLTN_ISN.         */
  ,P_L_VB_BL_STG_CD         IN OUT NUMBER        /* Value in Item :VBI.L_VB_BL_STG_CD.         */
  ,P_L_VB_FRGN_PORT_CD      IN OUT VARCHAR2      /* Value in Item :VBI.L_VB_FRGN_PORT_CD.      */
  ,P_L_VB_FRGN_PORT_TYPE_CD IN OUT VARCHAR2      /* Value in Item :VBI.L_VB_FRGN_PORT_TYPE_CD. */
  ,P_L_VB_CTRY_CD           IN OUT NUMBER        /* Value in Item :VBI.L_VB_CTRY_CD.           */
  ,P_L_VB_BL_NBR            IN OUT VARCHAR2      /* Value in Item :VBI.L_VB_BL_NBR.            */
  ,P_PORT_CD2               IN     NUMBER        /* Value in Item :VBI.PORT_CD2.               */
  ,P_BL_SEQ2                IN     NUMBER        /* Value in Item :VBI.BL_SEQ2.                */
  ,P_MFST_DT2               IN     DATE          /* Value in Item :VBI.MFST_DT2.               */
  ,P_MFST_NBR2              IN     NUMBER        /* Value in Item :VBI.MFST_NBR2.              */
  ,P_MFST_TYPE2             IN     NUMBER  ) IS  /* Value in Item :VBI.MFST_TYPE2.             */
/* Query foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT L_VB.BL_NBR
            ,L_VB.CTRY_CD
            ,L_VB.FRGN_PORT_TYPE_CD
            ,L_VB.FRGN_PORT_CD
            ,L_VB.BL_STG_CD
            ,L_VB.DCLTN_ISN
            ,DCLTN.DCLTN_STA_CD
            ,DCLTN.DCLTN_NBR
            ,DCLTN.DCLTN_DT
            ,DCLTN.PRINT_CNT
            ,DCLTN.AGENT_NBR
            ,DCLTN.EDI_STA_CD
            ,IMP2.ARBC_IMPR_NAME
            ,L_FP.PORT_ENG_NAME
            ,L_CTRY.CRTY_ARBC_NAME
      FROM   VSSL_BLS L_VB
            ,DECLARATIONS DCLTN
            ,IMPORTERS IMP2
            ,FORIEGN_PORTS L_FP
            ,COUNTRIES L_CTRY
      WHERE  L_VB.MFST_TYPE = P_MFST_TYPE2
      AND    L_VB.MFST_NBR = P_MFST_NBR2
      AND    L_VB.MFST_DT = P_MFST_DT2
      AND    (L_VB.BL_SEQ = P_BL_SEQ2 OR
             (L_VB.BL_SEQ IS NULL AND
              P_BL_SEQ2 IS NULL ))
      AND    L_VB.PORT_CD = P_PORT_CD2
      AND    DCLTN.PORT_CD (+) = L_VB.PORT_CD
      AND    DCLTN.DCLTN_ISN (+) = L_VB.DCLTN_ISN
      AND    IMP2.PORT_CD (+) = DCLTN.PORT_CD
      AND    IMP2.IMPR_NBR (+) = DCLTN.AGENT_NBR
      AND    L_FP.PORT_CD (+) = L_VB.FRGN_PORT_CD
      AND    L_FP.CTRY_CD (+) = L_VB.CTRY_CD
      AND    L_FP.PORT_TYPE_CD (+) = L_VB.FRGN_PORT_TYPE_CD
      AND    L_CTRY.CTRY_CD (+) = L_FP.CTRY_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_L_VB_BL_NBR
          , P_L_VB_CTRY_CD
          , P_L_VB_FRGN_PORT_TYPE_CD
          , P_L_VB_FRGN_PORT_CD
          , P_L_VB_BL_STG_CD
          , P_L_VB_DCLTN_ISN
          , P_DCLTN_DCLTN_STA_CD
          , P_DCLTN_DCLTN_NBR
          , P_DCLTN_DCLTN_DT
          , P_DCLTN_PRINT_CNT
          , P_DCLTN_AGENT_NBR
          , P_DCLTN_EDI_STA_CD
          , P_IMP2_ARBC_IMPR_NAME
          , P_L_FP_PORT_ENG_NAME
          , P_L_CTRY_CRTY_ARBC_NAME;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGTE$CHECK_CONSTRAINT_VIO (Function, 31 lines)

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
    Des$Form_errors.PUSH(P_SERVER_MSG, 'I', 'OFG', 0);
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

### PU SADR_INI (Procedure, 100 lines)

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
       WHERE port_cd  =:VBI.PORT_CD2
       AND dcltn_isn = :VBI.L_VB_DCLTN_ISN;






      IF V_recp_flag  = 1 THEN

             	SELECT DISTINCT PORT_CNTRCTR_CD
 INTO V_PORT_CNTRCTR_CD
	FROM  VSSL_BLS
	WHERE port_cd                       =:VBI.PORT_CD2
      AND DCLTN_ISN                        = :VBI.L_VB_DCLTN_ISN;

         SELECT COUNT (*)
           INTO V_SEND_INI
           FROM MSG_HDRS
          WHERE     MSG_TYPE = 'DECINI'
                AND PORT_CD =:VBI.PORT_CD2
                AND DCLTN_ISN = :VBI.L_VB_DCLTN_ISN
                AND PORT_CNTRCTR_CD = V_PORT_CNTRCTR_CD;



-----------------------------------------------------------


         IF V_SEND_INI = 0
         THEN
               IF   NVL (GNRL.GET_CUSTOMS_SETTING ('LINK_PC_IMPORT', 21), 0) <> 0

              AND LIB_USR.prtl_nebras_services.BL_PARTS_APPLIED(:VBI.PORT_CD2, :VBI.L_VB_DCLTN_ISN)
             <> 0
             THEN

               EDI_TRG.DATABASE_XML_CREATE (2,
                                            'IDEC_MSG.DecIni',
                                            'DatabaseDecInspectIni',
                                            'DEC',
                                            'DECLARATIONS',
                                          :VBI.L_VB_DCLTN_ISN,
                                            'JAVA_P_user_id'
                                            );





	IF NOT ACTIVITY.ADD_ACTIVITY(21, 1, 166, :VBI.PORT_CD2||'!'||:VBI.L_VB_DCLTN_ISN)	THEN
	TERMINATE_FUN;
	END IF;
           END IF;
        END IF;
      END IF;


FORMS_DDL('COMMIT');







END;
```

### PU EXEC_FUNS (Procedure, 75 lines)

```plsql
PROCEDURE exec_funs(F_CODE IN VARCHAR2) IS

	RET NUMBER;
	X   NUMBER;
      V_CNT NUMBER;
BEGIN

IF F_CODE = 'ALLOW_CNTNR_ENTRY' THEN

		IF :VBI.BL_SEQ2 IS NOT NULL THEN

SELECT COUNT(*) INTO X FROM BL_ITEM_ENTRIES
WHERE MFST_NBR=:VC.MFST_NBR3
AND MFST_DT= :VC.MFST_DT3
AND MFST_TYPE= :VC.MFST_TYPE3
AND PORT_CD=:VBI.PORT_CD2
AND BL_SEQ=:VBI.BL_SEQ2
AND ITEM_SEQ = :VBI.ITEM_SEQ2 ;
  IF( X > 0) THEN
  	STR.DISPALERT('لا يمكن إستخدام هذه الوظيفة حيث تم خروج الحاوية من قبل','ERROR');
  	TERMINATE_FUN ;
  ELSE

	DO_INSERT_IN_BL_IT_ENTRY ;

SADR_INI;
--------------------

   BEGIN

			SELECT COUNT(*)
			INTO V_CNT
			FROM VSSL_CNTNR_INSPCTS VCI
			WHERE VCI.PORT_CD          = :VBI.PORT_CD2
			AND   VCI.MFST_TYPE        = :VBI.MFST_TYPE2
			AND   VCI.MFST_NBR         = :VBI.MFST_NBR2
			AND   VCI.MFST_DT          = :VBI.MFST_DT2
			AND   VCI.CNTNR_SEQ        = :VBI.CNTNR_SEQ
		  AND   VCI.INSPCT_ACTN_CD   = 5
      AND   VCI.INSPCT_RESULT_CD = 9  ;

      IF V_CNT > 0 THEN
      	 	Str.DispAlert(' يجب إدخال الحاوية للاشعة ' || :VC.CNTNR_MRK ,'INFORMATION');
      END IF;

	 END;
-------------------
  END IF ;
  END IF;


ELSIF F_CODE = 'DELET_CONTNR_ENTRY' THEN

	IF :VBI.BL_SEQ2 IS NOT NULL THEN

SELECT COUNT(*) INTO X FROM BL_ITEM_ENTRIES
WHERE MFST_NBR=:VC.MFST_NBR3
AND MFST_DT= :VC.MFST_DT3
AND MFST_TYPE= :VC.MFST_TYPE3
AND PORT_CD=:VBI.PORT_CD2
AND BL_SEQ=:VBI.BL_SEQ2
AND ITEM_SEQ = :VBI.ITEM_SEQ2 ;
  IF( X > 0) THEN
  	DEL_BL_IT_ENTRY;

 ELSE

STR.DISPALERT('لا يمكن إستخدام الوظيفة .. حيث لم يتم إدخال الحاوية بعد!','ERROR');
TERMINATE_FUN ;
	END IF;
	END IF;

END IF;

		END;
```

### PU DO_INSERT_IN_BL_IT_ENTRY (Procedure, 157 lines)

```plsql
-----ALAA FAWZY 28-10-1430
PROCEDURE DO_INSERT_IN_BL_IT_ENTRY IS
	V_PORT_CD		NUMBER ;
	V_MFST_TYPE		NUMBER ;
	V_MFST_NBR		NUMBER ;
	V_MFST_DT   	DATE;
	V_BL_SEQ		NUMBER ;
	V_ITEM_SEQ 		NUMBER ;
	V_ENTRY_DT 		DATE ;
	V_ENTRY_SEQ  	NUMBER ;
	V_ENTRY_TYPE_CD 	NUMBER ;
	V_ENTRD_QTY 	NUMBER ;
	V_ENTRD_WT 		NUMBER ;
	V_ENTRY_LOC_CD 	NUMBER ;
	V_ENTRY_RMRKS 	VARCHAR2(200) ;
	V_REC_NUM 		VARCHAR2(20) ;
	V_EXIT_REQ_NBR 		NUMBER ;
	V_EXIT_REQ_DT		DATE ;
	V_OUT_ITEM_SEQ  		NUMBER ;
	V_COUNT		NUMBER := 1 ;
	actv_ret BOOLEAN;
	actv_ret1 BOOLEAN;
	PKEY     VARCHAR2(100);
	PKEY1     VARCHAR2(100);
BEGIN
	--- CHECK_FIRST---------------------
	CHECK_BEFORE_INSERT ;
	------------------------------------
	--STR.DISPALERT('1','ERROR');
	V_MFST_NBR		:= :VC.MFST_NBR3;
	V_MFST_DT   	:= :VC.MFST_DT3;
	V_MFST_TYPE		:= :VC.MFST_TYPE3;
	V_ENTRY_SEQ  	:= 1;
	--STR.DISPALERT('2','ERROR');
	V_ENTRY_DT		:= :BL_ITEM_ENT.ENTRY_DT;
	V_ENTRY_TYPE_CD	:= :BL_ITEM_ENT.ENTRY_TYPE_CD;
	V_ENTRY_LOC_CD	:= :BL_ITEM_ENT.ENTRY_LOC_CD;
	V_ENTRY_RMRKS	:= :BL_ITEM_ENT.ENTRY_RMRKS;
	--
	IF :BL_ITEM_ENT.ENTRY_LOC_CD = 4 THEN
		V_EXIT_REQ_NBR 		:= :BL_ITEM_ENT.EXIT_REQ_NBR ;
		V_EXIT_REQ_DT		:= :BL_ITEM_ENT.EXIT_REQ_DT  ;
		V_OUT_ITEM_SEQ  		:= :BL_ITEM_ENT.OUT_ITEM_SEQ  ;
	ELSE
		V_EXIT_REQ_NBR 		:= NULL ;
		V_EXIT_REQ_DT		:= NULL ;
		V_OUT_ITEM_SEQ  		:= NULL ;
	END IF ;
	GO_BLOCK('VBI');
	LAST_RECORD;
	V_REC_NUM := :SYSTEM.CURSOR_RECORD ;
	--V_REC_NUM := Get_Block_Property( 'VBI', CURRENT_RECORD);
	--STR.DISPALERT('V_REC_NUM'||V_REC_NUM,'ERROR');
	FIRST_RECORD;
	LOOP
		V_PORT_CD 			:=:VBI.PORT_CD2;
		V_BL_SEQ 			:=:VBI.BL_SEQ2;
		V_ITEM_SEQ 			:=:VBI.ITEM_SEQ2;
		V_ENTRD_QTY 		:=:VBI.ACTL_QTY;
		V_ENTRD_WT 			:=:VBI.ACTL_WGT;
		-------------------------------------
		INSERT INTO BL_ITEM_ENTRIES
		(
		PORT_CD, MFST_TYPE, MFST_NBR, MFST_DT,
		BL_SEQ, ITEM_SEQ, ENTRY_DT,ENTRY_SEQ, ENTRY_TYPE_CD,
		ENTRD_QTY, ENTRD_WT, ENTRY_LOC_CD, ENTRY_RMRKS ,
		EXIT_REQ_NBR , EXIT_REQ_DT , OUT_ITEM_SEQ
		)
		VALUES
		(
		V_PORT_CD, V_MFST_TYPE, V_MFST_NBR, V_MFST_DT,
		V_BL_SEQ, V_ITEM_SEQ, V_ENTRY_DT,V_ENTRY_SEQ, V_ENTRY_TYPE_CD,
		V_ENTRD_QTY, V_ENTRD_WT, V_ENTRY_LOC_CD, V_ENTRY_RMRKS ,
		V_EXIT_REQ_NBR , V_EXIT_REQ_DT , V_OUT_ITEM_SEQ
		)
		;
		-----------------------------------
		------------------------------------
		-- DM-364B Mohamed Shehata 15-12-2018
		-- call the cntnr_movment procedure to insert a record in cntnrs_movments table
		IF NVL(gnrl.get_customs_setting('CNTNR_MOVMENT_DM364',18),0) = 1 THEN
			DECLARE
				p_message_code NUMBER;
				p_message_desc VARCHAR2(200);
			BEGIN
				FOR cntnr IN (
											SELECT DISTINCT c.cntnr_mrk,c.cntnr_type_cd
											FROM vssl_cntnrs c,vssl_bl_items bi,bl_item_entries e
											WHERE e.PORT_CD = V_PORT_CD
											  AND e.MFST_TYPE = V_MFST_TYPE
											  AND e.MFST_NBR = V_MFST_NBR
											  AND e.MFST_DT = V_MFST_DT
											  AND e.BL_SEQ = V_BL_SEQ
											  AND e.ITEM_SEQ = V_ITEM_SEQ
											  AND e.eNTRY_DT = V_ENTRY_DT
											  AND e.eNTRY_SEQ = V_ENTRY_SEQ
											  AND c.port_cd = bi.port_cd
											  AND c.mfst_type = bi.mfst_type
											  AND c.mfst_nbr = bi.mfst_nbr
											  AND c.mfst_dt = bi.mfst_dt
											  AND c.cntnr_seq = bi.cntnr_seq
											  --
											  AND bi.port_cd = e.port_cd
											  AND bi.mfst_type = e.mfst_type
											  AND bi.mfst_nbr = e.mfst_nbr
											  AND bi.mfst_dt = e.mfst_dt
											  AND bi.bl_seq = e.bl_seq
											  AND bi.item_seq = e.item_seq
											 ) LOOP
					sea_shpmt.cntnr_movment(v_port_cd,cntnr.cntnr_mrk,cntnr.cntnr_type_cd,2,12,p_message_code,p_message_desc);
				END LOOP;
			END;
		END IF;
		------- end DM-364B ---------------------------
		PKEY :=
					:VBI.PORT_CD2 || '!' ||
					:VC.MFST_TYPE3|| '!' ||
					:VC.MFST_NBR3 || '!' ||
					:VC.MFST_DT3 || '!' ||
					:VBI.BL_SEQ2|| '!' ||
					:VBI.ITEM_SEQ2|| '!' ||
					:BL_ITEM_ENT.ENTRY_DT|| '!' ||
					1;
		--add amjad 10-09-2019
     PKEY1 :=
					:VBI.PORT_CD2 || '!' ||
					:VC.MFST_TYPE3|| '!' ||
					:VC.MFST_NBR3 || '!' ||
					:VC.MFST_DT3 || '!' ||
					:VC.CNTNR_SEQ2;
		--end amjad 10-09-2019
		--add amjad 10-09-2019
		actv_ret1 := activity.ADD_ACTIVITY(18, 5,40, PKEY1);
		IF  actv_ret1 = FALSE THEN
			RAISE form_trigger_failure;
		END IF;
		--end amjad 10-09-2019
		actv_ret := activity.ADD_ACTIVITY(18, 24,1, PKEY);
		IF  actv_ret = FALSE THEN
			RAISE form_trigger_failure;
		END IF;
		-------------------------------------
		EXIT WHEN V_COUNT = V_REC_NUM  ;
		V_COUNT := V_COUNT +1 ;
		NEXT_RECORD;
	END LOOP;
	STR.DISPALERT('تمت العملية بنجاح','INFORMATION');
	FORMS_DDL('COMMIT');
EXCEPTION
	WHEN OTHERS THEN
	/*
	STR.DISPALERT(ERROR_TEXT,'ERROR');
	STR.DISPALERT(DBMS_ERROR_TEXT,'ERROR');
	*/
	STR.DISPALERT('حدث خطأ أثناء عملية التسجيل , راجع الحاسب الآلي','ERROR');
	TERMINATE_FUN ;
END;
```

### PU DEL_BL_IT_ENTRY (Procedure, 42 lines)

```plsql
PROCEDURE DEL_BL_IT_ENTRY IS
	X NUMBER;
	V_REC_NUM NUMBER;
	V_COUNT NUMBER := 1;
BEGIN



SELECT COUNT(*) INTO X FROM VSSL_BLS WHERE MFST_NBR=:VC.MFST_NBR3
AND MFST_DT= :VC.MFST_DT3
AND MFST_TYPE= :VC.MFST_TYPE3
AND PORT_CD=:VBI.PORT_CD2
AND BL_SEQ=:VBI.BL_SEQ2
AND (DCLTN_ISN IN (SELECT DCLTN_ISN FROM DECLARATIONS WHERE DCLTN_STA_CD=5)
OR STATS_DCLTN_ISN IN (SELECT STATS_ISN FROM STATS_DCLTNS WHERE STATS_STATUS=7));

IF(X=0) THEN

V_REC_NUM := :SYSTEM.CURSOR_RECORD ;

	fiRst_record ;
	LOOP
DELETE FROM BL_ITEM_ENTRIES
WHERE MFST_NBR=:VC.MFST_NBR3
AND MFST_DT= :VC.MFST_DT3
AND MFST_TYPE= :VC.MFST_TYPE3
AND PORT_CD=:VBI.PORT_CD2
AND BL_SEQ=:VBI.BL_SEQ2
AND ITEM_SEQ = :VBI.ITEM_SEQ2;

	EXIT WHEN V_COUNT = V_REC_NUM  ;
			V_COUNT := V_COUNT +1 ;
			NEXT_RECORD;

	END LOOP;

STANDARD.COMMIT;
	STR.DISPALERT('تم حذف دخول الحاوية','INFORMATION');
ELSE
STR.DISPALERT('لا يمكن حذف دخول الحاوية حيث تم ربطها ببيان مفسوح','ERROR');
END IF;
END;
```

### PU CHECK_BEFORE_INSERT (Procedure, 211 lines)

```plsql
PROCEDURE CHECK_BEFORE_INSERT IS
	V_COUNT	NUMBER := 0 ;
	v_24hoursexp             NUMBER := NVL (gnrl.get_customs_setting ('24HOURSEXP', 21), 0);
	v_recp_count NUMBER;
BEGIN
	IF v_24hoursexp = 1 AND :VBI.L_VB_DCLTN_ISN IS NOT NULL THEN
		SELECT COUNT(*)
		INTO v_recp_count
		FROM declarations
		WHERE recp_flag = 1
			AND dcltn_isn = :VBI.L_VB_DCLTN_ISN
		;
		IF v_recp_count = 0 THEN
			str.dispalert('يجب إنهاء استقبال البيان','error');
			TERMINATE_FUN ;
		END IF;
	END IF;
	----------------------
	IF :VBI.BL_SEQ2 IS NOT NULL THEN
		IF :VBI.L_VB_BL_STG_CD < 4 THEN												 					-- BL NOT IN REVIEW STATUS
			--STR.DISPALERT ('حالة البوليصة ليست معروضة ولا مقبولة بالمانفيست لذا لا يمكن التعامل معها حاليا..راجع قسم المانفست', 'ERROR');--
			STR.DISPARBMSG(18,218,'ERROR');
			TERMINATE_FUN ;
		ELSIF :VBI.DCLTN_DCLTN_NBR IS NULL THEN         		-- BL NOT ATTACHED TO dcltn
			--STR.DISPALERT ('لا يمكن التعامل مع البوليصة قبل ربطها على بيان صادر..راجع قسم الصادر', 'ERROR');--
			STR.DISPARBMSG(18,995,'ERROR');
			TERMINATE_FUN ;
		ELSIF :VBI.DCLTN_DCLTN_STA_CD NOT IN (2,6)  OR  (:VBI.DCLTN_DCLTN_STA_CD  = 17 AND   :DCLTN_DCLTN_STA_CD = 2)  THEN	-- DCLTN NOT IN REVIW OR lOADING CERTIFICATE STATUS
		  IF :MFST_TYPE3 <> 6 THEN
				--STR.DISPALERT ('لايمكن التعامل مع البوليصة بينما مرتبطه على بيان صادر في حالة لا تسمح بتعديل الكميات..راجع قسم الصادر', 'ERROR'); --
				STR.DISPARBMSG(18,996,'ERROR');
				TERMINATE_FUN ;
		  END IF;
		ELSIF  	:VBI.DCLTN_PRINT_CNT < 1 THEN -- DCLTN NOT IN PRINTED
			--STR.DISPALERT ('لايمكن التعامل مع البوليصة قبل طباعة بيان الصادر..راجع قسم الصادر', 'ERROR');
			STR.DISPARBMSG(18,997,'ERROR');
			TERMINATE_FUN ;
		END IF;
		---------------------------
		IF :BL_ITEM_ENT.ENTRY_DT IS NULL THEN
			STR.DISPALERT ('يجب إدخال تاريخ الإدخال ', 'ERROR');
			TERMINATE_FUN ;
		ELSIF :BL_ITEM_ENT.ENTRY_LOC_CD IS NULL THEN
			STR.DISPALERT ('يجب إدخال جهة الإدخال ', 'ERROR');
			TERMINATE_FUN ;
		END IF ;
		--
		IF :BL_ITEM_ENT.ENTRY_LOC_CD = 4  THEN
			IF :BL_ITEM_ENT.EXIT_REQ_NBR IS NULL THEN
				STR.DISPALERT (' يجب ادخال رقم طلب الأخراج  ', 'ERROR');
				TERMINATE_FUN ;
			END IF ;
			--
			IF :BL_ITEM_ENT.EXIT_REQ_DT IS NULL THEN
				STR.DISPALERT ('يجب أدخال تاريخ طلب الأخراج ', 'ERROR');
				TERMINATE_FUN ;
			END IF ;
			--
			IF :BL_ITEM_ENT.OUT_ITEM_SEQ IS NULL THEN
				STR.DISPALERT ('يجب ادخال مسلسل الصنف ', 'ERROR');
				TERMINATE_FUN ;
			END IF ;
		END IF ;
		----------------------------
		SELECT COUNT(*) INTO V_COUNT
		FROM BL_ITEM_ENTRIES
		WHERE PORT_CD	= :VBI.PORT_CD2
			AND	MFST_TYPE	= :VBI.MFST_TYPE2
			AND	MFST_NBR	= :VBI.MFST_NBR2
			AND	MFST_DT	= :VBI.MFST_DT2
			AND	BL_SEQ = :VBI.BL_SEQ2
			AND	ITEM_SEQ = :VBI.ITEM_SEQ2
		;
		-----
		IF V_COUNT > 0 THEN
			STR.DISPALERT ('هذه الحاوية تم إدخالها من قبل , لا يمكن إدخالها مرة آخرى ', 'ERROR');
			TERMINATE_FUN ;
		END IF ;
		--------------------------BY WALID ELKATAN ON 18/04/2018 ----------------------------
		DECLARE
			V_PORT_CD NUMBER;
			V_MFST_TYPE NUMBER;
			V_MFST_NBR NUMBER;
			V_MFST_DT DATE;
			V_CNTNR_SEQ VARCHAR2(25);
			V_BL_SEQ NUMBER;
			V_ITEM_SEQ NUMBER;
		  V_CNTNR_STA_CD NUMBER;
		BEGIN
			SELECT PORT_CD,MFST_TYPE,MFST_NBR,MFST_DT,CNTNR_SEQ,CNTNR_STA_CD
			INTO V_PORT_CD,V_MFST_TYPE,V_MFST_NBR,V_MFST_DT,V_CNTNR_SEQ,V_CNTNR_STA_CD
			FROM VSSL_CNTNRS
			WHERE CNTNR_MRK = :CNTNR_MRK
				--AND NVL(CNTNR_STA_CD, 0)=0
				AND MFST_TYPE = 2
				AND MFST_DT =
										(
										SELECT MAX(MFST_DT)
										FROM VSSL_CNTNRS
										WHERE CNTNR_MRK = :CNTNR_MRK
											AND MFST_TYPE = 2
										)
			;
			-- AND ROWNUM=1
			--ORDER BY MFST_DT DESC ;
			IF 	V_MFST_NBR IS NOT NULL AND  NVL(V_CNTNR_STA_CD,0) = 0  THEN
				begin
					SELECT BL_SEQ,ITEM_SEQ
					INTO V_BL_SEQ,V_ITEM_SEQ
					FROM VSSL_BL_ITEMS
					WHERE PORT_CD = V_PORT_CD
						AND MFST_TYPE = V_MFST_TYPE
						AND MFST_NBR = V_MFST_NBR
						AND MFST_DT = V_MFST_DT
						AND CNTNR_SEQ = V_CNTNR_SEQ
						AND ROWNUM = 1
					;
				end;
				DECLARE
					V_DO_NBR NUMBER;
					V_DO_ISS_DT DATE;
				BEGIN
					begin
						SELECT DO_NBR,DO_ISS_DT
						INTO V_DO_NBR,V_DO_ISS_DT
						FROM SEA_DLVY_ITEMS
						WHERE PORT_CD = V_PORT_CD
							AND MFST_TYPE = V_MFST_TYPE
							AND MFST_NBR = V_MFST_NBR
							AND MFST_DT = V_MFST_DT
							AND BL_SEQ = V_BL_SEQ
							AND ITEM_SEQ = V_ITEM_SEQ
						;
					end;
					DECLARE
						V_STATS_DCLTN_ISN NUMBER;
						V_DCLTN_ISN NUMBER;
						V_DCLTN_STA_CD NUMBER;
					BEGIN
						begin
							SELECT DCLTN_ISN,STATS_DCLTN_ISN
							INTO V_DCLTN_ISN,V_STATS_DCLTN_ISN
							FROM SEA_DLVY_ORDERS
							WHERE PORT_CD=V_PORT_CD
								AND DO_NBR=V_DO_NBR
								AND DO_ISS_DT=V_DO_ISS_DT
							;
						end;
						--
						IF V_DCLTN_ISN IS NOT NULL THEN
							SELECT DCLTN_STA_CD
							INTO V_DCLTN_STA_CD
							FROM DECLARATIONS
							WHERE DCLTN_ISN = V_DCLTN_ISN
								AND PORT_CD = V_PORT_CD
							;
							IF V_DCLTN_STA_CD = 9 THEN
								UPDATE VSSL_CNTNRS
									 SET CNTNR_STA_CD = 1
								 WHERE PORT_CD = V_PORT_CD
									 AND MFST_TYPE = V_MFST_TYPE
									 AND MFST_NBR = V_MFST_NBR
									 AND MFST_DT = V_MFST_DT
									 AND CNTNR_MRK = :CNTNR_MRK
								;
								FORMS_DDL('COMMIT');
							ELSE
								STR.DISPALERT ('الحاوية مربوطة على اذن تسليم بالجمرك وغير مربوطة على بيان مفسوح, لا يمكن إكمال الطلب', 'ERROR');
								TERMINATE_FUN ;
							END IF;
						ELSIF V_STATS_DCLTN_ISN IS NOT NULL THEN
							SELECT STATS_STATUS
							INTO V_DCLTN_STA_CD
							FROM STATS_DCLTNS
							WHERE PORT_CD = V_PORT_CD
								AND STATS_ISN = V_STATS_DCLTN_ISN
							;
							IF V_STATS_DCLTN_ISN = 7 THEN
								UPDATE VSSL_CNTNRS
									 SET CNTNR_STA_CD = 1
								 WHERE PORT_CD = V_PORT_CD
									 AND MFST_TYPE = V_MFST_TYPE
									 AND MFST_NBR = V_MFST_NBR
									 AND MFST_DT = V_MFST_DT
									 AND CNTNR_MRK = :CNTNR_MRK
								;
								FORMS_DDL('COMMIT');
							ELSE
								STR.DISPALERT ('الحاوية مربوطة على اذن تسليم بالجمرك وغير مربوطة على بيان مفسوح, لا يمكن إكمال الطلب', 'ERROR');
								TERMINATE_FUN ;
							END IF;
						END IF;
					EXCEPTION
						WHEN NO_DATA_FOUND THEN
						STR.DISPALERT ('الحاوية مربوطة على اذن تسليم بالجمرك وغير مربوطة على بيان , لا يمكن إكمال الطلب', 'ERROR');
						TERMINATE_FUN ;
					END;
				EXCEPTION
					WHEN NO_DATA_FOUND THEN
					NULL;
					--STR.DISPALERT (' الحاوية مفتحة بالجمرك وغير مربوطة على بيان مفسوح لا يمكن إكمال الطلب', 'ERROR');
					--TERMINATE_FUN ;
				END;
			END IF;
		EXCEPTION
			WHEN NO_DATA_FOUND THEN
			V_MFST_NBR := NULL;
		END;
		-----------------------------END------------------------------------------------------
	END IF;
END;
```

### PU CALL_OUT_REQ_NBR_LOV (Procedure, 56 lines)

```plsql
PROCEDURE CALL_OUT_REQ_NBR_LOV IS
 PL_ID PARAMLIST;
 DO_NBR NUMBER;
BEGIN
 PL_ID := GET_PARAMETER_LIST('LOV_BA_OUT_REQS');
 IF ID_NULL(PL_ID) THEN
  PL_ID := CREATE_PARAMETER_LIST('LOV_BA_OUT_REQS');
  IF ID_NULL(PL_ID) THEN
   STR.DISPALERT('Error creating parameter list LOV_BA_OUT_REQS','SYSTEM_ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  ADD_PARAMETER(PL_ID,'WINDOW_TITLE',TEXT_PARAMETER,'قائمة طلبات إخراج بضائع من منطقة الإيداع');
  ADD_PARAMETER(PL_ID,'WINDOW_WIDTH',TEXT_PARAMETER,7.5);
  ADD_PARAMETER(PL_ID,'WINDOW_X_POS',TEXT_PARAMETER,0.4);
  ADD_PARAMETER(PL_ID,'WINDOW_Y_POS',TEXT_PARAMETER,1);
  ADD_PARAMETER(PL_ID,'ROW_COUNT',TEXT_PARAMETER,12);

  ADD_PARAMETER(PL_ID,'P_PORT_CD',TEXT_PARAMETER,:VC.PORT_CD3);
  ADD_PARAMETER(PL_ID,'P_IMPR_NBR',TEXT_PARAMETER,:VBI.DCLTN_AGENT_NBR);
  ADD_PARAMETER(PL_ID,'P_OUT_DIRECTION_CD',TEXT_PARAMETER,1);
  ADD_PARAMETER(PL_ID,'P_REQ_STA_CD',TEXT_PARAMETER,4);
  ADD_PARAMETER(PL_ID,'P_REQ_NBR',TEXT_PARAMETER,:BL_ITEM_ENT.EXIT_REQ_NBR);

  CALL_FORM('LOV_BA_OUT_REQS.fmx',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID);

  IF :GLOBAL.OUT_REQ_NBR IS NOT NULL AND :GLOBAL.OUT_REQ_DT IS NOT NULL THEN
   BEGIN
    SELECT DO_NBR INTO DO_NBR
    FROM SEA_DLVY_ITEMS
    WHERE MFST_PORT_CD = :VC.PORT_CD3
    AND EXIT_REQ_NBR = :GLOBAL.OUT_REQ_NBR
    AND EXIT_REQ_DT = :GLOBAL.OUT_REQ_DT
    AND ROWNUM = 1;
   EXCEPTION
    WHEN NO_DATA_FOUND THEN
     NULL;
   END;
   IF DO_NBR IS NOT NULL THEN
    STR.DISPALERT('طلب الإخراج تم ربطه على إذن تسليم آخر برقم '||DO_NBR,'ERROR');
   ELSE
    SELECT OUT_REQ_NBR,OUT_REQ_DT
    INTO :BL_ITEM_ENT.EXIT_REQ_NBR,:BL_ITEM_ENT.EXIT_REQ_DT
    FROM BA_OUT_REQS
    WHERE OUT_REQ_NBR = :GLOBAL.OUT_REQ_NBR AND OUT_REQ_DT = :GLOBAL.OUT_REQ_DT
    AND PORT_CD = :VC.PORT_CD3;
    --------------------------------
    CALL_OUT_ITEMS_LOV ;
    -------------------------------
   END IF;
  END IF;
  DESTROY_PARAMETER_LIST(PL_ID);
 ELSE
  STR.DISPALERT('Parameter list '||'LOV_BA_OUT_REQS'||' already EXISTS!','INFORMATION');
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
END;
```

### PU CALL_OUT_ITEMS_LOV (Procedure, 33 lines)

```plsql
PROCEDURE CALL_OUT_ITEMS_LOV IS
 PL_ID PARAMLIST;
BEGIN
 PL_ID := GET_PARAMETER_LIST('LOV_BA_OUT_ITEMS');
 IF ID_NULL(PL_ID) THEN
  PL_ID := CREATE_PARAMETER_LIST('LOV_BA_OUT_ITEMS');
  IF ID_NULL(PL_ID) THEN
   STR.DISPALERT('Error creating parameter list LOV_BA_OUT_ITEMS','SYSTEM_ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  ADD_PARAMETER(PL_ID,'WINDOW_TITLE',TEXT_PARAMETER,'قائمة أصناف طلبات إخراج بضائع من منطقة الإيداع');
  ADD_PARAMETER(PL_ID,'WINDOW_WIDTH',TEXT_PARAMETER,7.5);
  ADD_PARAMETER(PL_ID,'WINDOW_X_POS',TEXT_PARAMETER,0.4);
  ADD_PARAMETER(PL_ID,'WINDOW_Y_POS',TEXT_PARAMETER,1);
  ADD_PARAMETER(PL_ID,'ROW_COUNT',TEXT_PARAMETER,12);

  ADD_PARAMETER(PL_ID,'P_PORT_CD',TEXT_PARAMETER,:VC.PORT_CD3);
  ADD_PARAMETER(PL_ID,'P_REQ_NBR',TEXT_PARAMETER,:BL_ITEM_ENT.EXIT_REQ_NBR);
  ADD_PARAMETER(PL_ID,'P_REQ_DT',TEXT_PARAMETER,:BL_ITEM_ENT.EXIT_REQ_DT);

  CALL_FORM('LOV_BA_OUT_ITEMS.fmx',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID);

  IF :GLOBAL.OUT_ITEM_SEQ IS NOT NULL
  THEN
	:BL_ITEM_ENT.OUT_ITEM_SEQ :=  :GLOBAL.OUT_ITEM_SEQ;

  END IF;
  DESTROY_PARAMETER_LIST(PL_ID);
 ELSE
  STR.DISPALERT('Parameter list '||'LOV_BA_OUT_REQS'||' already EXISTS!','INFORMATION');
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
END;
```

### PU ADJ_FUNS (Procedure, 5 lines)

```plsql
PROCEDURE adj_funs  IS
X NUMBER;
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
| ACTIVITY.ADD_ACTIVITY | 2 | PU DO_INSERT_IN_BL_IT_ENTRY, PU SADR_INI |
| ADJ_PRN.ADJ_REPORT_PRINTER | 1 | PU EXECUTE_FUNCTION |
| CG$SPSS3140_PROD_GLOBALS.VBI_WHERE | 1 | VBI.PRE-QUERY |
| CG$SPSS3140_PROD_GLOBALS.VC_WHERE | 1 | VC.PRE-QUERY |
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
| CGDV$REF_CODES.SOFT_VAL | 1 | VC.MFST_TYPE3.POST-CHANGE |
| CGHP$CALL_MS_HELP | 5 | BL_ITEM_ENT.KEY-HELP, FORM.KEY-HELP, SEARCH_BLK.KEY-HELP, VBI.KEY-HELP, VC.KEY-HELP |
| CGHP$PRE_FORM | 1 | FORM.PRE-FORM |
| CGTE$OTHER_EXCEPTIONS | 11 | BL_ITEM_ENT.KEY-HELP, FORM.KEY-CLRFRM, FORM.KEY-HELP, FORM.WHEN-NEW-FORM-INSTANCE, PU CG$WHEN_NEW_FORM_INSTANCE, SEARCH_BLK.KEY-HELP, VBI.KEY-HELP, VBI.POST-QUERY … (+3) |
| CGTE$POP_ERROR_STACK | 2 | VBI.ON-ERROR, VC.ON-ERROR |
| CGTE$STRIP_CONSTRAINT | 3 | PU CGTE$CHECK_CONSTRAINT_VIO, VBI.ON-ERROR, VC.ON-ERROR |
| CGTE$STRIP_FIRST_ERROR | 1 | PU CGTE$CHECK_CONSTRAINT_VIO |
| DCLTN.DCLTN_ISN | 1 | PU CGFK$QRY_VBI_VBI_VB_FK |
| DCLTN.PORT_CD | 1 | PU CGFK$QRY_VBI_VBI_VB_FK |
| DES$FORM_ERRORS.MSGGETTEXT | 12 | BL_ITEM_ENT.KEY-HELP, FORM.KEY-CQUERY, FORM.KEY-ENTQRY, FORM.KEY-EXEQRY, FORM.KEY-HELP, FORM.KEY-NXTKEY, SEARCH_BLK.KEY-HELP, VBI.KEY-HELP … (+4) |
| DES$FORM_ERRORS.PUSH | 17 | BL_ITEM_ENT.KEY-HELP, FORM.KEY-CQUERY, FORM.KEY-ENTQRY, FORM.KEY-EXEQRY, FORM.KEY-HELP, FORM.KEY-NXTKEY, PU CGBS$MESSAGE_QUERY_MODE, PU CGTE$CHECK_CONSTRAINT_VIO … (+9) |
| DES$FORM_ERRORS.RAISE_FAILURE | 8 | FORM.KEY-CQUERY, FORM.KEY-ENTQRY, FORM.KEY-EXEQRY, FORM.KEY-NXTKEY, VBI.ON-ERROR, VBI.PRE-QUERY, VC.ON-ERROR, VC.PRE-QUERY |
| EDI_TRG.DATABASE_XML_CREATE | 1 | PU SADR_INI |
| GNRL.GET_CUSTOMS_SETTING | 6 | BL_ITEM_ENT.PRE-INSERT, PU CHECK_BEFORE_INSERT, PU DO_INSERT_IN_BL_IT_ENTRY, PU SADR_INI, SEARCH_BLK.SEARCH_CNTNR.KEY-NEXT-ITEM, VC.POST-QUERY |
| HIJDATE.CUR_HIJ_DATE | 4 | FORM.WHEN-NEW-FORM-INSTANCE, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED, TOOLBAR.RE_ENTER_QUERY.WHEN-BUTTON-PRESSED, TOOLBAR.SAVE.WHEN-BUTTON-PRESSED |
| HIJDATE.VALID_HIJ_DATE | 5 | BL_ITEM_ENT.ENTRY_DT.WHEN-VALIDATE-ITEM, BL_ITEM_ENT.EXIT_REQ_DT.WHEN-VALIDATE-ITEM, TITLE.SYSTEM_DATE.WHEN-VALIDATE-ITEM, VBI.DCLTN_DCLTN_DT.WHEN-VALIDATE-ITEM, VC.MFST_DT3.WHEN-VALIDATE-ITEM |
| IMP2.IMPR_NBR | 1 | PU CGFK$QRY_VBI_VBI_VB_FK |
| IMP2.PORT_CD | 1 | PU CGFK$QRY_VBI_VBI_VB_FK |
| INTRFACE.DISP_CALENDAR | 5 | BL_ITEM_ENT.EXIT_REQ_DT.KEY-LISTVAL, BL_ITEM_ENT.OPERATION_YARD_IN.KEY-LISTVAL, BL_ITEM_ENT.OPERATION_YARD_OUT.KEY-LISTVAL, VBI.DCLTN_DCLTN_DT.KEY-LISTVAL, VC.MFST_DT3.KEY-LISTVAL |
| INTRFACE.DISP_DATE_CON | 5 | BL_ITEM_ENT.EXIT_REQ_DT.KEY-F4, BL_ITEM_ENT.OPERATION_YARD_IN.KEY-F4, BL_ITEM_ENT.OPERATION_YARD_OUT.KEY-F4, VBI.DCLTN_DCLTN_DT.KEY-F4, VC.MFST_DT3.KEY-F4 |
| INTRFACE.MAKE_FIELD_ENTRABLE | 1 | BL_ITEM_ENT.ENTRY_LOC_CD.WHEN-LIST-CHANGED |
| KEY_CONTROL.FOUND_KEY | 1 | TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED |
| LIB_USR.PRTL_NEBRAS_SERVICES.BL_PARTS_APPLIED | 1 | PU SADR_INI |
| L_CTRY.CTRY_CD | 1 | PU CGFK$QRY_VBI_VBI_VB_FK |
| L_FP.CTRY_CD | 1 | PU CGFK$QRY_VBI_VBI_VB_FK |
| L_FP.PORT_CD | 1 | PU CGFK$QRY_VBI_VBI_VB_FK |
| L_FP.PORT_TYPE_CD | 1 | PU CGFK$QRY_VBI_VBI_VB_FK |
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
| SEA_SHPMT.CNTNR_MOVMENT | 2 | BL_ITEM_ENT.PRE-INSERT, PU DO_INSERT_IN_BL_IT_ENTRY |
| STR.DISPALERT | 10 | BL_ITEM_ENT.PRE-INSERT, PU CALL_OUT_ITEMS_LOV, PU CALL_OUT_REQ_NBR_LOV, PU CHECK_BEFORE_INSERT, PU DEL_BL_IT_ENTRY, PU DO_INSERT_IN_BL_IT_ENTRY, PU EXECUTE_FUNCTION, PU EXEC_FUNS … (+2) |
| STR.DISPARBMSG | 1 | PU CHECK_BEFORE_INSERT |
| TMPLT.ENB_DIS_FUN_BUT | 1 | TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED |
| TMPLT.FUN_ITEMS | 1 | PU EXECUTE_FUNCTION |
| TMPLT.KEYB_UP_DOWN | 3 | FORM.KEY-F9, TOOLBAR.KEY-DOWN, TOOLBAR.KEY-UP |
| TMPLT.POPULATE_FUNCTIONS | 2 | FORM.KEY-F9, TOOLBAR.FUN_BUT.WHEN-MOUSE-UP |


### 10.4 Called forms

| Caller | Built-in | Arguments (verbatim) | ADD_PARAMETER calls in the same unit (name, type, value) |
|---|---|---|---|
| PU EXECUTE_FUNCTION | CALL_FORM | `V_CALLED_FORM, no_hide, no_replace, no_query_only, pl_id` | P_USER_ID TEXT_PARAMETER = :PARAMETER.P_USER_ID; P_USER_NAME TEXT_PARAMETER = :PARAMETER.P_USER_NAME; P_WS_ID TEXT_PARAMETER = :PARAMETER.P_WS_ID; P_CURR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_CURR_PORT_CD; P_PORT_TYPE TEXT_PARAMETER = :PARAMETER.P_PORT_TYPE; P_GROUP_CD TEXT_PARAMETER = :PARAMETER.P_GROUP_CD; P_USER_TYPE TEXT_PARAMETER = :PARAMETER.P_USER_TYPE; P_JOB_ID TEXT_PARAMETER = :PARAMETER.P_JOB_ID; P_CLASS_CD TEXT_PARAMETER = :PARAMETER.P_CLASS_CD; P_MODULE_ID TEXT_PARAMETER = TMPLT.FUN_ITEMS(ROW_COUNT).MID; P_MODULE_NAME TEXT_PARAMETER = V_MOD_NAME; P_BRKR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_BRKR_PORT_CD; P_SHPG_AGNT_NBR TEXT_PARAMETER = :PARAMETER.P_SHPG_AGNT_NBR; P_BRKR_NBR TEXT_PARAMETER = :PARAMETER.P_BRKR_NBR; P_LIC_TYPE TEXT_PARAMETER = :PARAMETER.P_LIC_TYPE; P_BANK_CD TEXT_PARAMETER = :PARAMETER.P_BANK_CD; P_BANK_BRNCH_CD TEXT_PARAMETER = :PARAMETER.P_BANK_BRNCH_CD; P_SYS_ID TEXT_PARAMETER = :GLOBAL.SYSTEM_OBJ; P_REP_NO TEXT_PARAMETER = V_SEQ_NO; P_REPORT_NO TEXT_PARAMETER = :GLOBAL.SYSTEM_OBJ \|\|'-'\|\|V_SEQ_NO; DESTYPE TEXT_PARAMETER = 'PRINTER'; PARAMFORM TEXT_PARAMETER = 'NO'; ORACLE_SHUTDOWN TEXT_PARAMETER = 'YES'; MAXIMIZE TEXT_PARAMETER = 'YES' |
| PU EXECUTE_FUNCTION | CALL_FORM | `V_CALLED_FORM, no_hide, no_replace, no_query_only, pl_id` | P_USER_ID TEXT_PARAMETER = :PARAMETER.P_USER_ID; P_USER_NAME TEXT_PARAMETER = :PARAMETER.P_USER_NAME; P_WS_ID TEXT_PARAMETER = :PARAMETER.P_WS_ID; P_CURR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_CURR_PORT_CD; P_PORT_TYPE TEXT_PARAMETER = :PARAMETER.P_PORT_TYPE; P_GROUP_CD TEXT_PARAMETER = :PARAMETER.P_GROUP_CD; P_USER_TYPE TEXT_PARAMETER = :PARAMETER.P_USER_TYPE; P_JOB_ID TEXT_PARAMETER = :PARAMETER.P_JOB_ID; P_CLASS_CD TEXT_PARAMETER = :PARAMETER.P_CLASS_CD; P_MODULE_ID TEXT_PARAMETER = TMPLT.FUN_ITEMS(ROW_COUNT).MID; P_MODULE_NAME TEXT_PARAMETER = V_MOD_NAME; P_BRKR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_BRKR_PORT_CD; P_SHPG_AGNT_NBR TEXT_PARAMETER = :PARAMETER.P_SHPG_AGNT_NBR; P_BRKR_NBR TEXT_PARAMETER = :PARAMETER.P_BRKR_NBR; P_LIC_TYPE TEXT_PARAMETER = :PARAMETER.P_LIC_TYPE; P_BANK_CD TEXT_PARAMETER = :PARAMETER.P_BANK_CD; P_BANK_BRNCH_CD TEXT_PARAMETER = :PARAMETER.P_BANK_BRNCH_CD; P_SYS_ID TEXT_PARAMETER = :GLOBAL.SYSTEM_OBJ; P_REP_NO TEXT_PARAMETER = V_SEQ_NO; P_REPORT_NO TEXT_PARAMETER = :GLOBAL.SYSTEM_OBJ \|\|'-'\|\|V_SEQ_NO; DESTYPE TEXT_PARAMETER = 'PRINTER'; PARAMFORM TEXT_PARAMETER = 'NO'; ORACLE_SHUTDOWN TEXT_PARAMETER = 'YES'; MAXIMIZE TEXT_PARAMETER = 'YES' |
| PU CALL_OUT_REQ_NBR_LOV | CALL_FORM | `'LOV_BA_OUT_REQS.fmx',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID` | WINDOW_TITLE TEXT_PARAMETER = 'قائمة طلبات إخراج بضائع من منطقة الإيداع'; WINDOW_WIDTH TEXT_PARAMETER = 7.5; WINDOW_X_POS TEXT_PARAMETER = 0.4; WINDOW_Y_POS TEXT_PARAMETER = 1; ROW_COUNT TEXT_PARAMETER = 12; P_PORT_CD TEXT_PARAMETER = :VC.PORT_CD3; P_IMPR_NBR TEXT_PARAMETER = :VBI.DCLTN_AGENT_NBR; P_OUT_DIRECTION_CD TEXT_PARAMETER = 1; P_REQ_STA_CD TEXT_PARAMETER = 4; P_REQ_NBR TEXT_PARAMETER = :BL_ITEM_ENT.EXIT_REQ_NBR |
| PU CALL_OUT_ITEMS_LOV | CALL_FORM | `'LOV_BA_OUT_ITEMS.fmx',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID` | WINDOW_TITLE TEXT_PARAMETER = 'قائمة أصناف طلبات إخراج بضائع من منطقة الإيداع'; WINDOW_WIDTH TEXT_PARAMETER = 7.5; WINDOW_X_POS TEXT_PARAMETER = 0.4; WINDOW_Y_POS TEXT_PARAMETER = 1; ROW_COUNT TEXT_PARAMETER = 12; P_PORT_CD TEXT_PARAMETER = :VC.PORT_CD3; P_REQ_NBR TEXT_PARAMETER = :BL_ITEM_ENT.EXIT_REQ_NBR; P_REQ_DT TEXT_PARAMETER = :BL_ITEM_ENT.EXIT_REQ_DT |

### 10.5 Database tables / views referenced in SQL (17)

Extracted from active (non-comment) code. Record-group queries are listed in section 7.

| Object | DML used | Referenced in |
|---|---|---|
| BA_OUT_REQS | SELECT | PU CALL_OUT_REQ_NBR_LOV |
| BL_ITEM_ENTRIES | DELETE, INSERT, SELECT | PU CHECK_BEFORE_INSERT, PU DEL_BL_IT_ENTRY, PU DO_INSERT_IN_BL_IT_ENTRY, PU EXEC_FUNS, VC.POST-QUERY |
| CNTNR_TYPES | SELECT | PU CGFK$QRY_VC_VC_CT_FK |
| COUNTRIES | SELECT | PU CGFK$QRY_VBI_VBI_VB_FK |
| DECLARATIONS | SELECT | BL_ITEM_ENT.PRE-INSERT, PU CGFK$QRY_VBI_VBI_VB_FK, PU CHECK_BEFORE_INSERT, PU DEL_BL_IT_ENTRY, PU SADR_INI |
| FORIEGN_PORTS | SELECT | PU CGFK$QRY_VBI_VBI_VB_FK |
| IMPORTERS | SELECT | PU CGFK$QRY_VBI_VBI_VB_FK, SEARCH_BLK.SEARCH_CNTNR.KEY-NEXT-ITEM |
| MSG_HDRS | SELECT | PU SADR_INI |
| SC_PORT_SETTING | SELECT | PU EXECUTE_FUNCTION |
| SC_SYSTEM_OBJECTS | SELECT | PU EXECUTE_FUNCTION |
| SEA_DLVY_ITEMS | SELECT | BL_ITEM_ENT.PRE-INSERT, PU CALL_OUT_REQ_NBR_LOV, PU CHECK_BEFORE_INSERT |
| SEA_DLVY_ORDERS | SELECT | BL_ITEM_ENT.PRE-INSERT, PU CHECK_BEFORE_INSERT |
| STATS_DCLTNS | SELECT | BL_ITEM_ENT.PRE-INSERT, PU CHECK_BEFORE_INSERT, PU DEL_BL_IT_ENTRY, SEARCH_BLK.SEARCH_CNTNR.KEY-NEXT-ITEM |
| VSSL_BLS | SELECT | PU CGFK$QRY_VBI_VBI_VB_FK, PU DEL_BL_IT_ENTRY, PU SADR_INI, SEARCH_BLK.SEARCH_CNTNR.KEY-NEXT-ITEM |
| VSSL_BL_ITEMS | SELECT | BL_ITEM_ENT.PRE-INSERT, PU CHECK_BEFORE_INSERT, PU DO_INSERT_IN_BL_IT_ENTRY, SEARCH_BLK.SEARCH_CNTNR.KEY-NEXT-ITEM, VC.POST-QUERY |
| VSSL_CNTNRS | SELECT, UPDATE | BL_ITEM_ENT.PRE-INSERT, PU CHECK_BEFORE_INSERT, PU DO_INSERT_IN_BL_IT_ENTRY, SEARCH_BLK.SEARCH_CNTNR.KEY-NEXT-ITEM, VC.POST-QUERY |
| VSSL_CNTNR_INSPCTS | SELECT | PU EXEC_FUNS |


## 11. Alerts

| Alert | Style | Title | Message | Buttons | Where used (by literal name) | Source |
|---|---|---|---|---|---|---|
| CG$ASK_COMMIT | Caution | MISSING SOURCE | Do you wish to commit the changes you have made? | Yes/No/Cancel | not referenced by literal name | None:None |
| USR_CONFIRM_B | MISSING SOURCE | MISSING SOURCE | MISSING SOURCE | MISSING SOURCE | not referenced by literal name | CIC_OLB.olb:USR_CONFIRM_B |
| USR_CONFIRM | MISSING SOURCE | MISSING SOURCE | MISSING SOURCE | MISSING SOURCE | not referenced by literal name | CIC_OLB.olb:USR_CONFIRM |
| USR_WARNING_C | MISSING SOURCE | MISSING SOURCE | MISSING SOURCE | MISSING SOURCE | not referenced by literal name | CIC_OLB.olb:USR_WARNING_C |
| USR_WARNING_B | MISSING SOURCE | MISSING SOURCE | MISSING SOURCE | MISSING SOURCE | not referenced by literal name | CIC_OLB.olb:USR_WARNING_B |
| CFG_WARNING_A | MISSING SOURCE | MISSING SOURCE | MISSING SOURCE | MISSING SOURCE | not referenced by literal name | CIC_OLB.olb:CFG_WARNING_A |
| CFG_INFORMATION | MISSING SOURCE | MISSING SOURCE | MISSING SOURCE | MISSING SOURCE | FORM.ON-MESSAGE | CIC_OLB.olb:CFG_INFORMATION |
| CFG_ERROR | MISSING SOURCE | MISSING SOURCE | MISSING SOURCE | MISSING SOURCE | FORM.ON-ERROR | CIC_OLB.olb:CFG_ERROR |
| CFG_SYSTEM_ERROR | MISSING SOURCE | MISSING SOURCE | MISSING SOURCE | MISSING SOURCE | not referenced by literal name | CIC_OLB.olb:CFG_SYSTEM_ERROR |
| CFG_ASK_COMMIT | MISSING SOURCE | MISSING SOURCE | MISSING SOURCE | MISSING SOURCE | not referenced by literal name | CIC_OLB.olb:CFG_ASK_COMMIT |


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
| P_CLASS_CD | default (CHAR) / OLB | default/OLB | P_CLASS_CD | PU EDI_MSG_LOV, PU EXECUTE_FUNCTION, PU FOR_EDI_MSG, PU PRINT_REPORT |
| P_JOB_ID | default (CHAR) / OLB | default/OLB | P_JOB_ID | PU EDI_MSG_LOV, PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| P_CURRENT_ITEM | default (CHAR) / OLB | default/OLB | P_CURRENT_ITEM | FORM.WHEN-TIMER-EXPIRED |
| P_GROUP_CD | default (CHAR) / OLB | default/OLB | P_GROUP_CD | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| P_USER_TYPE | default (CHAR) / OLB | default/OLB | P_USER_TYPE | PU EDI_MSG_LOV, PU EXECUTE_FUNCTION, PU FOR_EDI_MSG, PU PRINT_REPORT |
| P_PORT_TYPE | default (CHAR) / OLB | default/OLB | P_PORT_TYPE | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| P_CURR_PORT_CD | default (CHAR) / OLB | default/OLB | P_CURR_PORT_CD | FORM.WHEN-NEW-FORM-INSTANCE, PU CHECK_EDI_MSG_LOV, PU CHECK_EDI_MSG_TIMER, PU CHECK_TIMEOUT, PU EXECUTE_FUNCTION, PU FOR_EDI_MSG, PU PRINT_REPORT |
| P_MODULE_ID | default (CHAR) / OLB | default/OLB | P_MODULE_ID | FORM.WHEN-NEW-FORM-INSTANCE |
| P_MODULE_NAME | default (CHAR) / OLB | default/OLB | P_MODULE_NAME | FORM.KEY-DUPREC, FORM.KEY-EDIT, FORM.KEY-F5, FORM.WHEN-NEW-FORM-INSTANCE, FORM.WHEN-WINDOW-ACTIVATED, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED, TOOLBAR.RE_ENTER_QUERY.WHEN-BUTTON-PRESSED, TOOLBAR.SAVE.WHEN-BUTTON-PRESSED |
| P_APPLICATION_NAME | default (CHAR) / OLB | default/OLB | P_APPLICATION_NAME | – |
| P_USER_ID | default (CHAR) / OLB | default/OLB | P_USER_ID | FORM.WHEN-NEW-FORM-INSTANCE, PU EDI_MSG_LOV, PU EXECUTE_FUNCTION, PU FOR_EDI_MSG, PU PRINT_REPORT |
| P_WS_ID | default (CHAR) / OLB | default/OLB | P_WS_ID | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| P_USER_NAME | default (CHAR) / OLB | default/OLB | P_USER_NAME | FORM.KEY-DUPREC, FORM.KEY-EDIT, FORM.KEY-F5, FORM.WHEN-WINDOW-ACTIVATED, PU EDI_MSG_LOV, PU EXECUTE_FUNCTION, PU PRINT_REPORT, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED, TOOLBAR.RE_ENTER_QUERY.WHEN-BUTTON-PRESSED, TOOLBAR.SAVE.WHEN-BUTTON-PRESSED |
| CG$STARTUP_MODE | default (CHAR) / OLB | NORMAL | – | – |

### 12.1 :GLOBAL variables (11)

| Global | Read in | Written in |
|---|---|---|
| CG$HP_HFILE | BL_ITEM_ENT.KEY-HELP, FORM.KEY-HELP, SEARCH_BLK.KEY-HELP, VBI.KEY-HELP, VC.KEY-HELP | BL_ITEM_ENT.KEY-HELP, FORM.KEY-HELP, SEARCH_BLK.KEY-HELP, VBI.KEY-HELP, VC.KEY-HELP |
| CG$HP_HPATH | BL_ITEM_ENT.KEY-HELP, FORM.KEY-HELP, SEARCH_BLK.KEY-HELP, VBI.KEY-HELP, VC.KEY-HELP | FORM.PRE-FORM |
| CG$QUERY_MODE | FORM.KEY-MENU, FORM.ON-POPULATE-DETAILS, FORM.WHEN-NEW-BLOCK-INSTANCE, PU CG$WHEN_NEW_FORM_INSTANCE | PU CG$WHEN_NEW_FORM_INSTANCE |
| CURRENT_DT | FORM.WHEN-NEW-FORM-INSTANCE | FORM.WHEN-NEW-FORM-INSTANCE |
| CURRENT_VER | FORM.WHEN-NEW-FORM-INSTANCE | FORM.WHEN-NEW-FORM-INSTANCE |
| CURRENT_VERSION | – | FORM.WHEN-NEW-FORM-INSTANCE |
| EXIT | TOOLBAR.EXIT.WHEN-BUTTON-PRESSED | – |
| OUT_ITEM_SEQ | PU CALL_OUT_ITEMS_LOV | – |
| OUT_REQ_DT | PU CALL_OUT_REQ_NBR_LOV | – |
| OUT_REQ_NBR | PU CALL_OUT_REQ_NBR_LOV | – |
| SYSTEM_OBJ | PU EXECUTE_FUNCTION | PU EXECUTE_FUNCTION (DEFAULT_VALUE) |

### 12.2 :SYSTEM variables (13)

| Variable | Used in |
|---|---|
| BLOCK_STATUS | FORM.KEY-CLRBLK, FORM.KEY-CLRREC |
| COORDINATION_OPERATION | FORM.ON-CLEAR-DETAILS |
| CURRENT_FORM | TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED |
| CURSOR_BLOCK | BL_ITEM_ENT.ENTRY_RMRKS.KEY-LISTVAL, BL_ITEM_ENT.EXIT_REQ_DT.KEY-F4, BL_ITEM_ENT.EXIT_REQ_DT.KEY-LISTVAL, BL_ITEM_ENT.EXIT_REQ_NBR.KEY-LISTVAL, BL_ITEM_ENT.OPERATION_YARD_IN.KEY-F4, BL_ITEM_ENT.OPERATION_YARD_IN.KEY-LISTVAL … (+24) |
| CURSOR_ITEM | BL_ITEM_ENT.ENTRY_DT.WHEN-VALIDATE-ITEM, BL_ITEM_ENT.ENTRY_RMRKS.KEY-LISTVAL, BL_ITEM_ENT.EXIT_REQ_DT.KEY-F4, BL_ITEM_ENT.EXIT_REQ_DT.KEY-LISTVAL, BL_ITEM_ENT.EXIT_REQ_DT.WHEN-VALIDATE-ITEM, BL_ITEM_ENT.EXIT_REQ_NBR.KEY-LISTVAL … (+26) |
| CURSOR_RECORD | BL_ITEM_ENT.ENTRY_RMRKS.KEY-LISTVAL, BL_ITEM_ENT.EXIT_REQ_DT.KEY-F4, BL_ITEM_ENT.EXIT_REQ_DT.KEY-LISTVAL, BL_ITEM_ENT.EXIT_REQ_NBR.KEY-LISTVAL, BL_ITEM_ENT.OPERATION_YARD_IN.KEY-F4, BL_ITEM_ENT.OPERATION_YARD_IN.KEY-LISTVAL … (+23) |
| CURSOR_VALUE | BL_ITEM_ENT.ENTRY_DT.WHEN-VALIDATE-ITEM, BL_ITEM_ENT.EXIT_REQ_DT.WHEN-VALIDATE-ITEM, TITLE.SYSTEM_DATE.WHEN-VALIDATE-ITEM, VBI.DCLTN_DCLTN_DT.WHEN-VALIDATE-ITEM, VC.MFST_DT3.WHEN-VALIDATE-ITEM |
| FORM_STATUS | FORM.KEY-CLRFRM, TOOLBAR.SAVE.WHEN-BUTTON-PRESSED |
| MASTER_BLOCK | FORM.ON-CLEAR-DETAILS |
| MODE | BL_ITEM_ENT.ENTRY_RMRKS.KEY-LISTVAL, BL_ITEM_ENT.EXIT_REQ_DT.KEY-F4, BL_ITEM_ENT.EXIT_REQ_DT.KEY-LISTVAL, BL_ITEM_ENT.EXIT_REQ_NBR.KEY-LISTVAL, BL_ITEM_ENT.OPERATION_YARD_IN.KEY-F4, BL_ITEM_ENT.OPERATION_YARD_IN.KEY-LISTVAL … (+25) |
| TRIGGER_BLOCK | FORM.KEY-CLRBLK, FORM.KEY-CLRREC, FORM.KEY-CQUERY, FORM.KEY-ENTQRY, FORM.KEY-EXEQRY, FORM.ON-CLEAR-DETAILS |
| TRIGGER_ITEM | BL_ITEM_ENT.ENTRY_DT.WHEN-VALIDATE-ITEM, BL_ITEM_ENT.EXIT_REQ_DT.WHEN-VALIDATE-ITEM, TITLE.SYSTEM_DATE.WHEN-VALIDATE-ITEM, VBI.DCLTN_DCLTN_DT.WHEN-VALIDATE-ITEM, VC.MFST_DT3.WHEN-VALIDATE-ITEM |
| TRIGGER_RECORD | VBI.POST-QUERY, VC.POST-QUERY |


## 13. Menu & Security

### 13.1 Menu and functions

| Property | Value |
|---|---|
| Menu module | `CIC_MENU` (not in the repository) |
| Callers | none of the forms in `forms/` calls SPSS3140; no caller parameter |
| Functions (TMPLT / EXEC_FUNS) | `ALLOW_CNTNR_ENTRY` (السماح بدخول الحاوية: entries of every item of the container), `DELET_CONTNR_ENTRY` (حذف دخول الحاوية); ADJ_FUNS is `NULL` (nothing disabled) |
| Security | no role check in the form; the rights come from the f345 Page Functions list (SC_SYSOBJ_ROLE_PRIVS); ON-ERROR of VC shows the FRM-40508/9/10 privilege texts for ORA-01031 |

## 14. Risk Assessment

| # | Risk | Location | Level | Reason | Proposed APEX approach |
|---|---|---|---|---|---|
| 1 | The functions write `BL_ITEM_ENTRIES` / `VSSL_CNTNRS` and commit several times (FORMS_DDL('COMMIT') in CHECK_BEFORE_INSERT, DO_INSERT, SADR_INI) | PU EXEC_FUNS and callees | High | partial commits in Forms; APEX is one transaction | one page submit, SPSS3140.EXEC_FUNS, APEX commits once (spec D6) |
| 2 | The "current record" of VBI (cursor position) drives the checks, and DEL_BL_IT_ENTRY loops `FIRST_RECORD .. :SYSTEM.CURSOR_RECORD` without GO_BLOCK | PU EXEC_FUNS, DEL_BL_IT_ENTRY | Medium | Forms navigation semantics | current record = selected grid row; delete = every item of the container (spec D5) |
| 3 | JOIN_EXP_DEC_DATA overwrites the declaration items of the current VBI record only | SEARCH_CNTNR.KEY-NEXT-ITEM | Medium | record-level item assignment | hidden items P3140_JOIN_*, used for every grid row and by the checks (spec D2) |
| 4 | LOV form `LOV_BA_OUT_ITEMS` is not in the repository | CALL_OUT_ITEMS_LOV | Medium | missing source | Popup LOV LOV_BA_OUT_ITEMS built from LOV_BA_OUT_ITEMS_LOA (spec D4) |
| 5 | BL_ITEM_ENT PRE-INSERT / POST-INSERT / POST-UPDATE never fire (non-database block) | BL_ITEM_ENT | Low | dead code | not converted (listed in section 15) |
| 6 | Code bugs kept as in Forms: `IF V_STATS_DCLTN_ISN = 7` (ISN instead of status), `(STA = 17 AND STA = 2)`, POST-QUERY `ROWNUM = 1` before ORDER BY | CHECK_BEFORE_INSERT, VC.POST-QUERY | Low | preserve behaviour first | `-- SUGGESTION:` comments in the package |

## 15. Open Questions / Missing Sources

| # | Open question / missing source | Status (2026-12-02) | Why it matters | Needed from |
|---|---|---|---|---|
| 1 | `LOV_BA_OUT_ITEMS.fmx` (CALL_OUT_ITEMS_LOV) | TODO: MISSING SOURCE – Popup LOV built from LOV_BA_OUT_ITEMS_LOA (D4) | the item list of an exit request | Forms owner |
| 2 | D1 – D10 of the page spec (several containers, JOIN override scope, request date, delete scope, single transaction …) | Pending business confirmation | behaviour differences | business owner |
| 3 | `BL_ITEM_ENT.PRE-INSERT` (WALID ELKATAN, import container release, DM-364B movement) on a non-database block | not converted: never fires in Forms; the export version of the check is in CHECK_BEFORE_INSERT | dead code | Forms owner (confirm) |
| 4 | Menu link of SPSS3140 in the navigation | Open | entry point | menu owner |
| 5 | NIB library (NIB.KEY_EDIT, NIB.WHEN_NEW_FORM_INSTANCE …) of the frame triggers | not converted (frame behaviour = f345 page 0 / template) | – | – |
| 6 | DB objects used by the package: ACTIVITY_DB, GNRL, SEA_SHPMT.CNTNR_MOVMENT, EDI_TRG.DATABASE_XML_CREATE, LIB_USR.PRTL_NEBRAS_SERVICES.BL_PARTS_APPLIED, view BA_OUT_REQS_VW | grants needed for LIB_APX_USR | compile | DBA |
