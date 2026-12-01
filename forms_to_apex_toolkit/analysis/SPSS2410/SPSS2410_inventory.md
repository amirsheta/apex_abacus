# SPSS2410 – Inventory & Migration Risk Assessment

- **Form:** SPSS2410 (title `SPSS2410`, window `CGSO$WINDOW_1`): shortage / excess (variance) of the items of an incoming sea BL. One base-table block `VSSL_BL_ITEMS` (table `VSSL_BL_ITEMS`, single record): the BL is fixed by the caller parameters `P_MFST_PORT_CD`, `P_MFST_TYPE`, `P_MFST_NBR`, `P_MFST_DT`, `P_BL_SEQ` (function `OPEN_ITEMS_FRM` of SPSS2400 for a penalty BL); the user picks a BL item (`ITEM_SEQ`, LOV form `LOV_VSSL_BL_ITEMS`) and records its variance type, quantity and weight (`VARIANCE_STA_CD`, `VARIANCE_QTY`, `VARIANCE_WT` – the only updatable columns of the Designer table usage). `EXEC_FUNS` / `ADJ_FUNS` are `NULL` (no side-menu function).
- **Source:** `forms/SPSS/SPSS2410_fmb.xml` (frmf2xml output, 273 KB); LOV form `forms/COMMON/lov_forms/LOV_VSSL_BL_ITEMS_fmb.xml`
- **Target:** Oracle APEX 21.2 on Oracle Database 12.1.0.2, application **203530** (SPSS, built from f345), CLAUDE.md §4b, §4c

## 1. Summary

**Complexity: LOW** · **business logic: LOW** (variance rules against the BL penalty status, one update of three columns) · **Effort ESTIMATE: 1 developer-day** (converted 2026-12-01, not compiled / imported)

### 1.1 Counts

| Object | Count | Notes |
|---|---|---|
| Blocks | 5 | 1 base-table: `VSSL_BL_ITEMS` (single record; updatable columns VARIANCE_STA_CD / QTY / WT only); OLB frame TITLE, EDI_MSG, LSIDE, TOOLBAR |
| Items | 109 | VSSL_BL_ITEMS 29, frame 80 |
| Triggers | 243 (78 with code) | Form 26 · Block 11 · Item 206; most are OLB frame / NIB / Designer KEY-LISTVAL guards |
| Trigger PL/SQL lines | 2,423 total / 1,707 active | business ≈ 180 active lines (PRE-QUERY, POST-QUERY, WHEN-NEW-RECORD-INSTANCE, WHEN-VALIDATE-RECORD, VARIANCE_* / ITEM_SEQ triggers, ON-DELETE) |
| Program units | 29 | 1,342 total / 926 active; business: none (`EXEC_FUNS`, `ADJ_FUNS` are `NULL`); Designer look-ups `CGFK$QRY_*`, delete check `CGRI$CHK_VSSL_BL_ITEMS` |
| Relations | 0 | single block |
| LOVs / record groups | 0 / 0 | the LOV form `LOV_VSSL_BL_ITEMS` is called by ITEM_SEQ.KEY-LISTVAL / BLI_LOV_BUT |
| Canvases / Windows | 5 / 1 | CG$PAGE_1 + OLB frame canvases |
| Module parameters | 26 | frame parameters + caller parameters P_MFST_PORT_CD, P_MFST_TYPE, P_MFST_NBR, P_MFST_DT, P_BL_SEQ |
| Alerts / visual attributes | 9 / 51 | OLB alerts |
| Attached libraries | 17 | CIC_LIB (STR, HIJDATE), CIC_AMSG, TMPLT, NIB … |

### 1.2 Complexity rubric

| Metric | Value | Category |
|---|---|---|
| Data blocks | 1 base-table | Simple |
| Triggers | 78 with code (≈ 12 business) | Simple |
| Lines of PL/SQL | ≈ 180 business lines | Simple |
| Master–detail | none | Simple |
| Called forms / libraries | 1 LOV form | Simple |
| Special features | record chosen through :GLOBAL.ITEM_SEQ + re-query, ON-DELETE without DML, Hijri manifest date | Medium |

## 2. Module header

| Property | Value |
|---|---|
| Form name | SPSS2410 |
| Title | SPSS2410 |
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
  SPSS2410

MODIFIED
  APPDEV248       16/06/26  11:31 created by Form Generator for
                                  Form Builder Version 6.0.3.11.0

Repository APPLICATION SYSTEM
  SEA&DRY_SHPMT Version 1

PURPOSE
  To support Functions: SPSS3120

MODULE DESCRIPTION
.
تسجيل و صيانة طرود النقص أو الزياده على أصناف البوليصة

MODULE NOTES
Developed by Application Design Transformer from Function SPSS3120
Candidate Module because it is an elementary Function
Identified as a screen because not overnight and not retrieval only
.
.



TABLE USAGES
  BASE   VSSL_BL_ITEMS                 SEL INS UPD DEL

REFERENTIAL INTEGRITY RULES
Block VSSL_BL_ITEMS
  Deletion of VSSL_BL_ITEMS prevented if BL_ITEM_ENTRS_SUM_VW records exist
  Foreign key(s): BI_VBI_FK
  Deletion of VSSL_BL_ITEMS prevented if DCLTN_INSPTN_POSES records exist
  Foreign key(s): DIP_VBI_FK
  Deletion of VSSL_BL_ITEMS prevented if SHPMTS_TRNFR_ITEMS records exist
  Foreign key(s): STI_VBI_FK
  Deletion of VSSL_BL_ITEMS prevented if BL_ITEM_ENTRIES records exist
  Foreign key(s): BIN_VBI_FK
  Deletion of VSSL_BL_ITEMS prevented if TRANSHP_ITEMS records exist
  Foreign key(s): TRI_VBI2_FK
  Deletion of VSSL_BL_ITEMS prevented if BA_STRG_REQ_ITEMS records exist
  Foreign key(s): SRI_VBI_FK
  Deletion of VSSL_BL_ITEMS prevented if SMPL_ITEMS records exist
  Foreign key(s): SITMS_VBI_FK
  Deletion of VSSL_BL_ITEMS prevented if DEC_SEA_CRGO_DTL_LNK records exist
  Foreign key(s): DSCDL_VBI_FK
  Deletion of VSSL_BL_ITEMS prevented if TRANSHP_ITEMS records exist
  Foreign key(s): TRI_VBI_FK
  Deletion of VSSL_BL_ITEMS prevented if SEA_DLVY_ITEMS records exist
  Foreign key(s): SDI_VBI_FK

WARNINGS - 16/06/26  11:31
  01362: Popup list has too many values; 7 valid values (maximum is
         5)
  01196: Column Usage VSSL_BL_ITEMS.MFST_DT has display length 11
         but format of length 10
  01001: No PL/SQL block text for button item
         VSSL_BL_ITEMS.BLI_LOV_BUT; Button has no functionality.
  01280: display length = 4, item length = 3;
  01280: display length = 5, item length = 4;
  01157: Foreign key item(s) in VSSL_BL_ITEMS not enterable; those
         in lookup not a unique key  (CNTNR_MRK - Cntnr Mrk)
  01494: 'Display in LOV' property for column ignored
  01494: 'Display in LOV' property for column ignored
  01494: 'Display in LOV' property for column ignored
  01494: 'Display in LOV' property for column ignored
  01494: 'Display in LOV' property for column ignored
  01157: Foreign key item(s) in VSSL_BL_ITEMS not enterable; those
         in lookup not a unique key  (BL_NBR - رقــــم البوليصة)
  01494: 'Display in LOV' property for column ignored
  01157: Foreign key item(s) in VSSL_BL_ITEMS not enterable; those
         in lookup not a unique key  (GDS_TYPE_DESC - Gds Type Desc)
  01494: 'Display in LOV' property for column ignored
  01157: Foreign key item(s) in VSSL_BL_ITEMS not enterable; those
         in lookup not a unique key  (PKG_TYPE_DESC - نــــــوع
         الطرد)
  01494: 'Display in LOV' property for column ignored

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
| VSSL_BL_ITEMS | VSSL_BL_ITEMS | same as query source (default) | base-table | default/OLB | 4 | – | – | default/OLB | default/OLB | default/OLB | default/OLB | CG$PAGE_1 | cic_olb.olb:CGSO$BLOCK |

Block `VSSL_BL_ITEMS` comment (decoded):

```text
*******************************************************************

BLOCK NAME
  VSSL_BL_ITEMS

TABLE COMMENT


TABLE USAGE COMMENT
  Autogenerated by App Des Transformer.

TABLE USAGES
  BASE   VSSL_BL_ITEMS                 SEL INS UPD DEL
  ...    PORT_CD                       SEL
  ...    MFST_TYPE                     SEL
  ...    MFST_NBR                      SEL
  ...    MFST_DT                       SEL
  ...    BL_SEQ                        SEL
  ...    ITEM_SEQ                      SEL INS
  ...    ITEM_GDS_DESC                 SEL
  ...    GDS_TYPE_CD                   SEL
  ...    ITEM_MARK                     SEL
  ...    CNTNR_SEQ                     SEL
  ...    ACTL_QTY                      SEL
  ...    ACTL_WGT                      SEL
  ...    VARIANCE_STA_CD               SEL INS UPD NUL
  ...    VARIANCE_QTY                  SEL INS UPD NUL
  ...    VARIANCE_WT                   SEL INS UPD NUL
  ...    PKG_TYPE_CD                   SEL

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

### 4.5 Block `VSSL_BL_ITEMS` (29 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | L_VM_SHIP_CD | – | CGSO$NUMBER_MD | – | 11 | – | false | false | – | – | – | – | false | false/false/false | رقم تسجيل الباخرة | – | رقم تسجيل الباخرة |
| 2 | L_VB_BL_STG_CD | – | CGSO$NUMBER_MD | – | 2 | – | false | false | – | 1 | – | – | false | false/false/false | مرحلة البوليصة | – | مرحلة البوليصة |
| 3 | L_SGT_MARK_REQ | – | CGSO$CHECK_BOX_MD | Number | 2 | – | false | false | – | 0 | – | – | false | false/false/false | مطلوب رقم شاسيه؟ | – | checked=1 unchecked=0 |
| 4 | PORT_CD | – | CGSO$CHAR_ARB_DO | Number | 4 | PORT_CD | – | false | – | – | – | CG$PAGE_1 | – | ·/·/true | رمز الجمــــــــــــرك | – | رمز الجمرك |
| 5 | L_SDP_PORT_NAME | – | CGSO$CHAR_ARB_DO | – | 40 | – | false | false | – | – | – | CG$PAGE_1 | – | – | – | – | اسم الميناء العربي |
| 6 | MFST_TYPE | List Item | CGSO$CHAR_ARB_DO | Number | 2 | MFST_TYPE | – | false | – | 1 | – | CG$PAGE_1 | – | ·/·/true | نـوع المانفيست | – | 1=مانفيست وارد; 2=مانفيست صادر بضائع; 3=مانفيست صادر بترول; 4=مسافنة وارد -مباشر; 5=مسافنة صادر-مباشر; 6=صادر ايداع; 7=وارد من  الايداع/اسواق حرة |
| 7 | MFST_NBR | – | CGSO$CHAR_ARB_DO | Number | 7 | MFST_NBR | – | false | – | – | – | CG$PAGE_1 | – | ·/·/true | رقــــــــم المانفيست | – | رقم المانفيست |
| 8 | MFST_DT | – | CGSO$HDATE_ARB_DO | – | – | MFST_DT | – | false | – | – | – | CG$PAGE_1 | – | false/false/· | تاريخ المانفيست | – | تاريخ المانفيست |
| 9 | L_SHP_VSSL_ARBC_NAME | – | CGSO$CHAR_ARB_DO | – | 100 | – | false | false | – | – | – | CG$PAGE_1 | – | – | البـــــــــــــاخرة | – | اسم الباخرة عربي |
| 10 | BL_SEQ | – | CGSO$CHAR_ARB_DO | Number | 10 | BL_SEQ | – | false | – | – | – | CG$PAGE_1 | – | ·/·/true | مسلســــــل بوليصة | – | مسلسل البوليصة |
| 11 | L_VB_BL_NBR | – | CGSO$CHAR_EN_DO_MLINE | – | 25 | – | false | false | – | – | – | CG$PAGE_1 | – | ·/·/true | رقــــم البوليصة | – | الرقم الأصلي للبوليصة |
| 12 | ITEM_SEQ | – | CGSO$NUMBER_MD | – | 5 | ITEM_SEQ | – | – | – | – | – | CG$PAGE_1 | – | ·/false/· | مسلســــــل الصنـف | – | المسلسل بالبوليصة |
| 13 | BLI_LOV_BUT | – | CGSO$LOV_BUT | – | 2 | – | false | true | – | – | – | CG$PAGE_1 | – | – | – | – | – |
| 14 | ITEM_GDS_DESC | – | CGSO$CHAR_ARB_DO | – | 200 | ITEM_GDS_DESC | – | false | – | – | – | CG$PAGE_1 | – | ·/·/true | وصـــف الصنف | – | وصف الصنف |
| 15 | BL_PNLTY_STA | – | CGSO$NUMBER_MD | – | 2 | – | false | false | – | 0 | – | – | false | false/false/false | حالة النقص أو الزيادة | – | – |
| 16 | GDS_TYPE_CD | – | CGSO$CHAR_ARB_DO | Number | 3 | GDS_TYPE_CD | – | true | – | – | – | CG$PAGE_1 | – | ·/·/true | نـــــــــوع البضاعة | – | رمز نوع البضاعة |
| 17 | L_SGT_GDS_TYPE_DESC | – | CGSO$CHAR_ARB_DO | – | 60 | – | false | false | – | – | – | CG$PAGE_1 | – | ·/·/true | – | – | نوع البضاعة |
| 18 | ITEM_MARK | – | CGSO$CHAR_EN_DO_MLINE | – | 22 | ITEM_MARK | – | false | – | – | – | CG$PAGE_1 | – | ·/·/true | العلامة المميزة | – | العلامة المميزة/الشاسيه |
| 19 | CNTNR_SEQ | – | CGSO$NUMBER_ARB_WT_DO | – | 5 | CNTNR_SEQ | – | false | – | – | – | CG$PAGE_1 | – | ·/·/true | الحــــــــــــــــــاوية | – | مسلسل الحاوية |
| 20 | L_VC_CNTNR_MRK | – | CGSO$CHAR_EN_DO_MLINE | – | 25 | – | false | false | – | – | – | CG$PAGE_1 | – | ·/·/true | – | – | العلامة المميزة |
| 21 | L_CNTT_CNTNR_TYPE | – | CGSO$CHAR_ARB_DO | – | 40 | – | false | false | – | – | – | CG$PAGE_1 | – | ·/·/false | نـــوع الحاوية | – | نوع الحاوية |
| 22 | L_VC_CNTNR_TYPE_CD | – | CGSO$NUMBER_MD | – | 3 | – | false | false | – | – | – | – | false | false/false/false | رمز نوع الحاوية | – | رمز نوع الحاوية |
| 23 | ACTL_QTY | – | CGSO$CHAR_ARB_DO | Number | 18 | ACTL_QTY | – | false | – | – | – | CG$PAGE_1 | – | ·/·/true | اجمالي الكميـــــــة | – | وزن الصنف الوارد فعليا |
| 24 | L_PT_PKG_TYPE_DESC | – | CGSO$CHAR_ARB_DO | – | 60 | – | false | false | – | – | – | CG$PAGE_1 | – | ·/·/true | نــــــوع الطرد | – | مسمي نوع الطرد |
| 25 | ACTL_WGT | – | CGSO$CHAR_ARB_DO | Number | 18 | ACTL_WGT | – | false | – | – | – | CG$PAGE_1 | – | ·/·/true | اجمالي الـــــــوزن | – | وزن الصنف الفعلي |
| 26 | VARIANCE_STA_CD | List Item | CGSO$CHAR_ARB | Number | 2 | VARIANCE_STA_CD | – | – | – | – | – | CG$PAGE_1 | – | – | نــــــــــــوع الخلاف | – | 1=نقص كامل; 2=نقص طرود; 3=زيادة بالكامل; 4=زيادة طرود |
| 27 | VARIANCE_QTY | – | CGSO$CHAR_ARB | Number | 18 | VARIANCE_QTY | – | – | – | – | – | CG$PAGE_1 | – | – | كمية النقص/الزيادة | – | كمية الخلاف |
| 28 | VARIANCE_WT | – | CGSO$CHAR_ARB | Number | 18 | VARIANCE_WT | – | – | – | – | – | CG$PAGE_1 | – | – | وزن النقص/الزيادة | – | وزن الخلاف |
| 29 | PKG_TYPE_CD | – | CGSO$NUMBER_MD | – | 4 | PKG_TYPE_CD | – | false | – | – | – | – | false | false/false/false | رمز نوع الطرد | – | رمز نوع الطرد |


## 5. Relations (master–detail)

**None.** The XML contains 0 `<Relation>` elements. Base-table blocks: `VSSL_BL_ITEMS`; the other 4 are control blocks.

## 6. Triggers


### 6.0 Trigger index

| # | Level | Owner | Trigger | Lines (total / active) | Exec. hierarchy | Source | Program units called |
|---|---|---|---|---|---|---|---|
| 1 | Form | FORM | KEY-EDIT | 21 / 1 | default (Override) | XML | – |
| 2 | Form | FORM | KEY-DUPREC | 10 / 1 | default (Override) | XML | – |
| 3 | Form | FORM | PRE-FORM | 36 / 10 | default (Override) | XML | – |
| 4 | Form | FORM | WHEN-NEW-FORM-INSTANCE | 146 / 12 | default (Override) | XML | CG$WHEN_NEW_FORM_INSTANCE |
| 5 | Form | FORM | WHEN-WINDOW-ACTIVATED | 29 / 1 | default (Override) | XML | – |
| 6 | Form | FORM | KEY-ENTQRY | 44 / 1 | default (Override) | XML | – |
| 7 | Form | FORM | ON-ERROR | 39 / 1 | default (Override) | XML | – |
| 8 | Form | FORM | ON-MESSAGE | 34 / 1 | default (Override) | XML | – |
| 9 | Form | FORM | KEY-CLRBLK | 17 / 1 | default (Override) | XML | – |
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
| 22 | Form | FORM | KEY-EXEQRY | 12 / 1 | default (Override) | XML | – |
| 23 | Form | FORM | KEY-F9 | 26 / 23 | default (Override) | XML | ADJ_FUNS |
| 24 | Form | FORM | WHEN-TIMER-EXPIRED | 48 / 1 | default (Override) | XML | – |
| 25 | Form | FORM | KEY-HELP | 18 / 16 | default (Override) | XML | – |
| 26 | Form | FORM | KEY-CLRFRM | 19 / 14 | default (Override) | XML | CG$WHEN_NEW_FORM_INSTANCE |
| 27 | Item | TITLE.CGSO$CHAR_ARB_ED | KEY-LISTVAL | 0 / 0 | default (Override) | OLB code (1 lines): `NULL;` | – |
| 28 | Item | TITLE.CGSO$CHAR_ARB_DO_ENB_Y | KEY-LISTVAL | 0 / 0 | default (Override) | OLB code (1 lines): `NULL;` | – |
| 29 | Item | TITLE.CGSO$CHAR_ARB_MLINE | KEY-LISTVAL | 0 / 0 | default (Override) | OLB code (1 lines): `NULL;` | – |
| 30 | Item | TITLE.CGSO$CHAR_ARB | KEY-LISTVAL | 0 / 0 | default (Override) | OLB code (1 lines): `NULL;` | – |
| 31 | Item | TITLE.CGSO$CHAR_ARB_DO | KEY-LISTVAL | 0 / 0 | default (Override) | OLB code (1 lines): `NULL;` | – |
| 32 | Item | TITLE.SYSTEM_DATE | WHEN-VALIDATE-ITEM | 13 / 12 | default (Override) | XML | – |
| 33 | Item | EDI_MSG.EDI_MSG_LOVE_BUT | WHEN-BUTTON-PRESSED | 0 / 0 | default (Override) | OLB code (1 lines): `EDI_MSG_LOV;` | – |
| 34 | Item | LSIDE.FN1 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 35 | Item | LSIDE.FN1 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 36 | Item | LSIDE.FN1 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 37 | Item | LSIDE.FN50 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 38 | Item | LSIDE.FN50 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 39 | Item | LSIDE.FN50 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 40 | Item | LSIDE.FN2 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 41 | Item | LSIDE.FN2 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 42 | Item | LSIDE.FN2 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 43 | Item | LSIDE.FN49 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 44 | Item | LSIDE.FN49 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 45 | Item | LSIDE.FN49 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 46 | Item | LSIDE.FN3 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 47 | Item | LSIDE.FN3 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 48 | Item | LSIDE.FN3 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 49 | Item | LSIDE.FN48 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 50 | Item | LSIDE.FN48 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 51 | Item | LSIDE.FN48 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 52 | Item | LSIDE.FN4 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 53 | Item | LSIDE.FN4 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 54 | Item | LSIDE.FN4 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 55 | Item | LSIDE.FN47 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 56 | Item | LSIDE.FN47 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 57 | Item | LSIDE.FN47 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 58 | Item | LSIDE.FN5 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 59 | Item | LSIDE.FN5 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 60 | Item | LSIDE.FN5 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 61 | Item | LSIDE.FN46 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 62 | Item | LSIDE.FN46 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 63 | Item | LSIDE.FN46 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 64 | Item | LSIDE.FN6 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 65 | Item | LSIDE.FN6 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 66 | Item | LSIDE.FN6 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 67 | Item | LSIDE.FN45 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 68 | Item | LSIDE.FN45 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 69 | Item | LSIDE.FN45 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 70 | Item | LSIDE.FN7 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 71 | Item | LSIDE.FN7 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 72 | Item | LSIDE.FN7 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 73 | Item | LSIDE.FN44 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 74 | Item | LSIDE.FN44 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 75 | Item | LSIDE.FN44 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 76 | Item | LSIDE.FN8 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 77 | Item | LSIDE.FN8 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 78 | Item | LSIDE.FN8 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 79 | Item | LSIDE.FN43 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 80 | Item | LSIDE.FN43 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 81 | Item | LSIDE.FN43 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 82 | Item | LSIDE.FN9 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 83 | Item | LSIDE.FN9 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 84 | Item | LSIDE.FN9 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 85 | Item | LSIDE.FN42 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 86 | Item | LSIDE.FN42 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 87 | Item | LSIDE.FN42 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 88 | Item | LSIDE.FN10 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 89 | Item | LSIDE.FN10 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 90 | Item | LSIDE.FN10 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 91 | Item | LSIDE.FN41 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 92 | Item | LSIDE.FN41 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 93 | Item | LSIDE.FN41 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 94 | Item | LSIDE.FN11 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 95 | Item | LSIDE.FN11 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 96 | Item | LSIDE.FN11 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 97 | Item | LSIDE.FN40 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 98 | Item | LSIDE.FN40 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 99 | Item | LSIDE.FN40 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 100 | Item | LSIDE.FN12 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 101 | Item | LSIDE.FN12 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 102 | Item | LSIDE.FN12 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 103 | Item | LSIDE.FN39 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 104 | Item | LSIDE.FN39 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 105 | Item | LSIDE.FN39 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 106 | Item | LSIDE.FN13 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 107 | Item | LSIDE.FN13 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 108 | Item | LSIDE.FN13 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 109 | Item | LSIDE.FN38 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 110 | Item | LSIDE.FN38 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 111 | Item | LSIDE.FN38 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 112 | Item | LSIDE.FN14 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 113 | Item | LSIDE.FN14 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 114 | Item | LSIDE.FN14 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 115 | Item | LSIDE.FN37 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 116 | Item | LSIDE.FN37 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 117 | Item | LSIDE.FN37 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 118 | Item | LSIDE.FN15 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 119 | Item | LSIDE.FN15 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 120 | Item | LSIDE.FN15 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 121 | Item | LSIDE.FN36 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 122 | Item | LSIDE.FN36 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 123 | Item | LSIDE.FN36 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 124 | Item | LSIDE.FN16 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 125 | Item | LSIDE.FN16 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 126 | Item | LSIDE.FN16 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 127 | Item | LSIDE.FN17 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 128 | Item | LSIDE.FN17 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 129 | Item | LSIDE.FN17 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 130 | Item | LSIDE.FN34 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 131 | Item | LSIDE.FN34 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 132 | Item | LSIDE.FN34 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 133 | Item | LSIDE.FN35 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 134 | Item | LSIDE.FN35 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 135 | Item | LSIDE.FN35 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 136 | Item | LSIDE.FN18 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 137 | Item | LSIDE.FN18 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 138 | Item | LSIDE.FN18 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 139 | Item | LSIDE.FN33 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 140 | Item | LSIDE.FN33 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 141 | Item | LSIDE.FN33 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 142 | Item | LSIDE.FN19 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 143 | Item | LSIDE.FN19 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 144 | Item | LSIDE.FN19 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 145 | Item | LSIDE.FN32 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 146 | Item | LSIDE.FN32 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 147 | Item | LSIDE.FN32 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 148 | Item | LSIDE.FN20 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 149 | Item | LSIDE.FN20 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 150 | Item | LSIDE.FN20 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 151 | Item | LSIDE.FN31 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 152 | Item | LSIDE.FN31 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 153 | Item | LSIDE.FN31 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 154 | Item | LSIDE.FN21 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 155 | Item | LSIDE.FN21 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 156 | Item | LSIDE.FN21 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 157 | Item | LSIDE.FN30 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 158 | Item | LSIDE.FN30 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 159 | Item | LSIDE.FN30 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 160 | Item | LSIDE.FN22 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 161 | Item | LSIDE.FN22 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 162 | Item | LSIDE.FN22 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 163 | Item | LSIDE.FN29 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 164 | Item | LSIDE.FN29 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 165 | Item | LSIDE.FN29 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 166 | Item | LSIDE.FN23 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 167 | Item | LSIDE.FN23 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 168 | Item | LSIDE.FN23 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 169 | Item | LSIDE.FN28 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 170 | Item | LSIDE.FN28 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 171 | Item | LSIDE.FN28 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 172 | Item | LSIDE.FN24 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 173 | Item | LSIDE.FN24 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 174 | Item | LSIDE.FN24 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 175 | Item | LSIDE.FN27 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 176 | Item | LSIDE.FN27 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 177 | Item | LSIDE.FN27 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 178 | Item | LSIDE.FN25 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 179 | Item | LSIDE.FN25 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 180 | Item | LSIDE.FN25 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 181 | Item | LSIDE.FN26 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_ENTER;` | – |
| 182 | Item | LSIDE.FN26 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | OLB code (1 lines): `TMPLT.MOUSE_LEAVE;` | – |
| 183 | Item | LSIDE.FN26 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | OLB code (1 lines): `MOUSE_CLICK;` | – |
| 184 | Block | TOOLBAR | KEY-DOWN | 3 / 3 | default (Override) | XML | – |
| 185 | Block | TOOLBAR | KEY-UP | 3 / 3 | default (Override) | XML | – |
| 186 | Block | TOOLBAR | KEY-NEXT-ITEM | 10 / 10 | default (Override) | XML | EXECUTE_FUNCTION |
| 187 | Item | TOOLBAR.SAVE | WHEN-BUTTON-PRESSED | 15 / 12 | default (Override) | XML | – |
| 188 | Item | TOOLBAR.CLEAR_ALL | WHEN-BUTTON-PRESSED | 0 / 0 | default (Override) | OLB code (4 lines): `do_key('clear_BLOCK');` | – |
| 189 | Item | TOOLBAR.EXIT | WHEN-BUTTON-PRESSED | 19 / 15 | default (Override) | XML | – |
| 190 | Item | TOOLBAR.EXIT1 | WHEN-BUTTON-PRESSED | 42 / 38 | default (Override) | XML | – |
| 191 | Item | TOOLBAR.ENTER | WHEN-BUTTON-PRESSED | 0 / 0 | default (Override) | OLB code (26 lines): `SET_ITEM_PROPERTY('SAVE',VISIBLE,PROPERTY_FALSE);` | – |
| 192 | Item | TOOLBAR.EXECUTE | WHEN-BUTTON-PRESSED | 0 / 0 | default (Override) | OLB code (1 lines): `do_key('Execute_query');` | – |
| 193 | Item | TOOLBAR.REMOVE | WHEN-BUTTON-PRESSED | 0 / 0 | default (Override) | OLB code (1 lines): `do_key('Delete_record');` | – |
| 194 | Item | TOOLBAR.LIST_VALUE | WHEN-BUTTON-PRESSED | 0 / 0 | default (Override) | OLB code (1 lines): `do_key('LIST_VALUES');` | – |
| 195 | Item | TOOLBAR.HELP | WHEN-BUTTON-PRESSED | 0 / 0 | default (Override) | OLB code (10 lines): `DECLARE` | – |
| 196 | Item | TOOLBAR.LAST_REC | WHEN-BUTTON-PRESSED | 1 / 1 | default (Override) | XML | – |
| 197 | Item | TOOLBAR.RE_ENTER_QUERY | WHEN-BUTTON-PRESSED | 6 / 6 | default (Override) | XML | – |
| 198 | Item | TOOLBAR.FIRST_REC | WHEN-BUTTON-PRESSED | 0 / 0 | default (Override) | OLB code (1 lines): `do_key('Previous_Record');` | – |
| 199 | Item | TOOLBAR.PAGE_UP | WHEN-BUTTON-PRESSED | 0 / 0 | default (Override) | OLB code (1 lines): `do_key('Scroll_Up');` | – |
| 200 | Item | TOOLBAR.PAGE_DOWN | WHEN-BUTTON-PRESSED | 1 / 1 | default (Override) | XML | – |
| 201 | Item | TOOLBAR.FUN_BUT | WHEN-MOUSE-UP | 15 / 12 | default (Override) | XML | – |
| 202 | Item | TOOLBAR.FUN_BUT | WHEN-MOUSE-DOWN | 13 / 10 | default (Override) | XML | ADJ_FUNS |
| 203 | Block | VSSL_BL_ITEMS | ON-ERROR | 120 / 98 | default (Override) | XML | CGTE$CHECK_CONSTRAINT_VIO |
| 204 | Block | VSSL_BL_ITEMS | POST-QUERY | 101 / 90 | default (Override) | XML | CG$SPSS2410_GLOBALS, CGFK$QRY_VSSL_BL_ITEMS_VBI_PT_, CGFK$QRY_VSSL_BL_ITEMS_VBI_SGT, CGFK$QRY_VSSL_BL_ITEMS_VBI_VB_, CGFK$QRY_VSSL_BL_ITEMS_VBI_VC_ |
| 205 | Block | VSSL_BL_ITEMS | PRE-QUERY | 127 / 115 | default (Override) | XML | CG$SPSS2410_GLOBALS |
| 206 | Block | VSSL_BL_ITEMS | KEY-DELREC | 31 / 24 | default (Override) | XML | CGRI$CHK_VSSL_BL_ITEMS |
| 207 | Block | VSSL_BL_ITEMS | KEY-HELP | 130 / 128 | default (Override) | XML | – |
| 208 | Block | VSSL_BL_ITEMS | ON-DELETE | 5 / 5 | default (Override) | XML | – |
| 209 | Block | VSSL_BL_ITEMS | WHEN-NEW-RECORD-INSTANCE | 50 / 42 | default (Override) | XML | – |
| 210 | Block | VSSL_BL_ITEMS | WHEN-VALIDATE-RECORD | 32 / 24 | default (Override) | XML | – |
| 211 | Item | VSSL_BL_ITEMS.L_VM_SHIP_CD | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 212 | Item | VSSL_BL_ITEMS.L_VB_BL_STG_CD | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 213 | Item | VSSL_BL_ITEMS.PORT_CD | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 214 | Item | VSSL_BL_ITEMS.L_SDP_PORT_NAME | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 215 | Item | VSSL_BL_ITEMS.MFST_TYPE | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 216 | Item | VSSL_BL_ITEMS.MFST_NBR | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 217 | Item | VSSL_BL_ITEMS.MFST_DT | WHEN-VALIDATE-ITEM | 14 / 12 | default (Override) | XML | – |
| 218 | Item | VSSL_BL_ITEMS.L_SHP_VSSL_ARBC_NAME | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 219 | Item | VSSL_BL_ITEMS.BL_SEQ | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 220 | Item | VSSL_BL_ITEMS.L_VB_BL_NBR | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 221 | Item | VSSL_BL_ITEMS.ITEM_SEQ | KEY-LISTVAL | 75 / 68 | default (Override) | XML | – |
| 222 | Item | VSSL_BL_ITEMS.ITEM_SEQ | WHEN-VALIDATE-ITEM | 18 / 16 | default (Override) | XML | – |
| 223 | Item | VSSL_BL_ITEMS.BLI_LOV_BUT | WHEN-BUTTON-PRESSED | 7 / 5 | default (Override) | XML | – |
| 224 | Item | VSSL_BL_ITEMS.ITEM_GDS_DESC | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 225 | Item | VSSL_BL_ITEMS.BL_PNLTY_STA | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 226 | Item | VSSL_BL_ITEMS.GDS_TYPE_CD | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 227 | Item | VSSL_BL_ITEMS.L_SGT_GDS_TYPE_DESC | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 228 | Item | VSSL_BL_ITEMS.ITEM_MARK | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 229 | Item | VSSL_BL_ITEMS.CNTNR_SEQ | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 230 | Item | VSSL_BL_ITEMS.L_VC_CNTNR_MRK | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 231 | Item | VSSL_BL_ITEMS.L_CNTT_CNTNR_TYPE | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 232 | Item | VSSL_BL_ITEMS.L_VC_CNTNR_TYPE_CD | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 233 | Item | VSSL_BL_ITEMS.ACTL_QTY | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 234 | Item | VSSL_BL_ITEMS.L_PT_PKG_TYPE_DESC | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 235 | Item | VSSL_BL_ITEMS.ACTL_WGT | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 236 | Item | VSSL_BL_ITEMS.VARIANCE_STA_CD | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 237 | Item | VSSL_BL_ITEMS.VARIANCE_STA_CD | WHEN-NEW-ITEM-INSTANCE | 7 / 7 | default (Override) | XML | – |
| 238 | Item | VSSL_BL_ITEMS.VARIANCE_STA_CD | WHEN-VALIDATE-ITEM | 35 / 29 | default (Override) | XML | – |
| 239 | Item | VSSL_BL_ITEMS.VARIANCE_QTY | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 240 | Item | VSSL_BL_ITEMS.VARIANCE_QTY | WHEN-VALIDATE-ITEM | 17 / 13 | default (Override) | XML | – |
| 241 | Item | VSSL_BL_ITEMS.VARIANCE_WT | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 242 | Item | VSSL_BL_ITEMS.VARIANCE_WT | WHEN-VALIDATE-ITEM | 17 / 13 | default (Override) | XML | – |
| 243 | Item | VSSL_BL_ITEMS.PKG_TYPE_CD | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |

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
- Lines: 146 total / 12 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): CG$WHEN_NEW_FORM_INSTANCE
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, NIB.WHEN_NEW_FORM_INSTANCE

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
  BEGIN
    CG$WHEN_NEW_FORM_INSTANCE;
  EXCEPTION
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
END;

BEGIN
 :GLOBAL.ITEM_SEQ := NULL;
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
- Lines: 44 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: NIB.KEY_ENTQRY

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
- Lines: 17 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: NIB.KEY_CLRBLK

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
- Lines: 12 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: NIB.KEY_EXEQRY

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
- Lines: 120 total / 98 active (non-blank, non-comment)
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

      /* FK - Child record found */
      IF (server_err = 2292) THEN
        IF (err_code = 40510) THEN
          IF (constraint_name = 'SDI_VBI_FK') THEN
            Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists', 'أصناف بوليصة شحن','أصناف اذن التسليم' ), 'E', 'OFG', 5);
          ELSIF (constraint_name = 'TRI_VBI_FK') THEN
            Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists', 'VSSL_BL_ITEMS','TRANSHP_ITEMS' ), 'E', 'OFG', 5);
          ELSIF (constraint_name = 'DSCDL_VBI_FK') THEN
            Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists', 'VSSL_BL_ITEMS','DEC_SEA_CRGO_DTL_LNK' ), 'E', 'OFG', 5);
          ELSIF (constraint_name = 'SITMS_VBI_FK') THEN
            Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists', 'VSSL_BL_ITEMS','SMPL_ITEMS' ), 'E', 'OFG', 5);
          ELSIF (constraint_name = 'SRI_VBI_FK') THEN
            Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists', 'VSSL_BL_ITEMS','BA_STRG_REQ_ITEMS' ), 'E', 'OFG', 5);
          ELSIF (constraint_name = 'TRI_VBI2_FK') THEN
            Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists', 'VSSL_BL_ITEMS','TRANSHP_ITEMS' ), 'E', 'OFG', 5);
          ELSIF (constraint_name = 'BIN_VBI_FK') THEN
            Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists', 'أصناف بوليصة شحن','Bl Item Entries' ), 'E', 'OFG', 5);
          ELSIF (constraint_name = 'STI_VBI_FK') THEN
            Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists', 'VSSL_BL_ITEMS','SHPMTS_TRNFR_ITEMS' ), 'E', 'OFG', 5);
          ELSIF (constraint_name = 'DIP_VBI_FK') THEN
            Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists', 'أصناف بوليصة شحن','Dcltn Insptn Poses' ), 'E', 'OFG', 5);
          ELSIF (constraint_name = 'BI_VBI_FK') THEN
            Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists', 'VSSL_BL_ITEMS','BL_ITEM_ENTRS_SUM_VW' ), 'E', 'OFG', 5);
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

#### VSSL_BL_ITEMS · POST-QUERY

- Level: Block · Owner: `VSSL_BL_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 101 total / 90 active (non-blank, non-comment)
- Built-ins: NAME_IN, SET_BLOCK_PROPERTY, SET_RECORD_PROPERTY
- Program units (form): CG$SPSS2410_GLOBALS, CGFK$QRY_VSSL_BL_ITEMS_VBI_PT_, CGFK$QRY_VSSL_BL_ITEMS_VBI_SGT, CGFK$QRY_VSSL_BL_ITEMS_VBI_VB_, CGFK$QRY_VSSL_BL_ITEMS_VBI_VC_
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, STR.DISPARBMSG

```plsql
/* CGFK$QRY_LOOKUP_DATA */
/* Query lookup data for the foreign key(s) */
BEGIN
  IF (    name_in('VSSL_BL_ITEMS.PORT_CD') IS NOT NULL
      AND name_in('VSSL_BL_ITEMS.MFST_TYPE') IS NOT NULL
      AND name_in('VSSL_BL_ITEMS.MFST_NBR') IS NOT NULL
      AND name_in('VSSL_BL_ITEMS.MFST_DT') IS NOT NULL
      AND name_in('VSSL_BL_ITEMS.CNTNR_SEQ') IS NOT NULL) THEN
    BEGIN
      CGFK$QRY_VSSL_BL_ITEMS_VBI_VC_(
        :VSSL_BL_ITEMS.L_CNTT_CNTNR_TYPE     /* MOD: Value in Item :VSSL_BL_ITEMS.L_CNTT_CNTNR_TYPE.                                                                                                                                          */
       ,:VSSL_BL_ITEMS.L_VC_CNTNR_TYPE_CD    /* MOD: Value in Item :VSSL_BL_ITEMS.L_VC_CNTNR_TYPE_CD.                                                                                                                                         */
       ,:VSSL_BL_ITEMS.L_VC_CNTNR_MRK        /* MOD: Value in Item :VSSL_BL_ITEMS.L_VC_CNTNR_MRK.                                                                                                                                             */
       ,:VSSL_BL_ITEMS.MFST_DT               /* IN : Value in Item :VSSL_BL_ITEMS.MFST_DT.                                                                                                                                                    */
       ,:VSSL_BL_ITEMS.MFST_NBR              /* IN : Value in Item :VSSL_BL_ITEMS.MFST_NBR.                                                                                                                                                   */
       ,:VSSL_BL_ITEMS.MFST_TYPE             /* IN : Value in Item :VSSL_BL_ITEMS.MFST_TYPE.                                                                                                                                                  */
       ,:VSSL_BL_ITEMS.CNTNR_SEQ             /* IN : Value in Item :VSSL_BL_ITEMS.CNTNR_SEQ.                                                                                                                                                  */
       ,:VSSL_BL_ITEMS.PORT_CD           );  /* IN : Value in Item :VSSL_BL_ITEMS.PORT_CD.                                                                                                                                                    */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        --Des$Form_errors.PUSH('لا يوجد حاوية بهذا المسلسل', 'E', 'OFG', 0);
        STR.DISPARBMSG(18,227,'ERROR');
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
    SET_RECORD_PROPERTY(:SYSTEM.TRIGGER_RECORD, 'VSSL_BL_ITEMS', STATUS ,                 QUERY_STATUS);
  END IF;
  IF (    name_in('VSSL_BL_ITEMS.PORT_CD') IS NOT NULL
      AND name_in('VSSL_BL_ITEMS.MFST_TYPE') IS NOT NULL
      AND name_in('VSSL_BL_ITEMS.MFST_NBR') IS NOT NULL
      AND name_in('VSSL_BL_ITEMS.MFST_DT') IS NOT NULL
      AND name_in('VSSL_BL_ITEMS.BL_SEQ') IS NOT NULL) THEN
    BEGIN
      CGFK$QRY_VSSL_BL_ITEMS_VBI_VB_(
        :VSSL_BL_ITEMS.L_SHP_VSSL_ARBC_NAME    /* MOD: Value in Item :VSSL_BL_ITEMS.L_SHP_VSSL_ARBC_NAME.                                                                                                                                     */
       ,:VSSL_BL_ITEMS.L_SDP_PORT_NAME         /* MOD: Value in Item :VSSL_BL_ITEMS.L_SDP_PORT_NAME.                                                                                                                                          */
       ,:VSSL_BL_ITEMS.L_VM_SHIP_CD            /* MOD: Value in Item :VSSL_BL_ITEMS.L_VM_SHIP_CD.                                                                                                                                             */
       ,:VSSL_BL_ITEMS.BL_PNLTY_STA            /* MOD: Value in Item :VSSL_BL_ITEMS.BL_PNLTY_STA.                                                                                                                                             */
       ,:VSSL_BL_ITEMS.L_VB_BL_NBR             /* MOD: Value in Item :VSSL_BL_ITEMS.L_VB_BL_NBR.                                                                                                                                              */
       ,:VSSL_BL_ITEMS.L_VB_BL_STG_CD          /* MOD: Value in Item :VSSL_BL_ITEMS.L_VB_BL_STG_CD.                                                                                                                                           */
       ,:VSSL_BL_ITEMS.MFST_NBR                /* IN : Value in Item :VSSL_BL_ITEMS.MFST_NBR.                                                                                                                                                 */
       ,:VSSL_BL_ITEMS.PORT_CD                 /* IN : Value in Item :VSSL_BL_ITEMS.PORT_CD.                                                                                                                                                  */
       ,:VSSL_BL_ITEMS.BL_SEQ                  /* IN : Value in Item :VSSL_BL_ITEMS.BL_SEQ.                                                                                                                                                   */
       ,:VSSL_BL_ITEMS.MFST_TYPE               /* IN : Value in Item :VSSL_BL_ITEMS.MFST_TYPE.                                                                                                                                                */
       ,:VSSL_BL_ITEMS.MFST_DT             );  /* IN : Value in Item :VSSL_BL_ITEMS.MFST_DT.                                                                                                                                                  */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        --Des$Form_errors.PUSH('لا يوجد بوليصة بهذا الرقم', 'E', 'OFG', 0);
        STR.DISPARBMSG(18,228,'ERROR');
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
    SET_RECORD_PROPERTY(:SYSTEM.TRIGGER_RECORD, 'VSSL_BL_ITEMS', STATUS ,                 QUERY_STATUS);
  END IF;
  IF (name_in('VSSL_BL_ITEMS.GDS_TYPE_CD') IS NOT NULL) THEN
    BEGIN
      CGFK$QRY_VSSL_BL_ITEMS_VBI_SGT(
        :VSSL_BL_ITEMS.L_SGT_GDS_TYPE_DESC    /* MOD: Value in Item :VSSL_BL_ITEMS.L_SGT_GDS_TYPE_DESC.                                                                                                                                       */
       ,:VSSL_BL_ITEMS.L_SGT_MARK_REQ         /* MOD: Value in Item :VSSL_BL_ITEMS.L_SGT_MARK_REQ.                                                                                                                                            */
       ,:VSSL_BL_ITEMS.GDS_TYPE_CD        );  /* IN : Value in Item :VSSL_BL_ITEMS.GDS_TYPE_CD.                                                                                                                                               */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        --Des$Form_errors.PUSH('لا يوجد نوع بضاعة بهذا الرمز', 'E', 'OFG', 0);
        STR.DISPARBMSG(18,229,'ERROR');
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
        --Des$Form_errors.PUSH('لا يوجد وحدة تعبئة بهذا الرمز', 'E', 'OFG', 0);
	  STR.DISPARBMSG(18,231,'ERROR');
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
    SET_RECORD_PROPERTY(:SYSTEM.TRIGGER_RECORD, 'VSSL_BL_ITEMS', STATUS ,                 QUERY_STATUS);
  END IF;
END;

/* CGFK$RESET_BLOCK_WHERE_CLAUSE */
/* Resets block where clause */
BEGIN
  IF (CG$SPSS2410_GLOBALS.VSSL_BL_ITEMS_WHERE <> 'first_time') THEN
    set_block_property('VSSL_BL_ITEMS', DEFAULT_WHERE, CG$SPSS2410_GLOBALS.VSSL_BL_ITEMS_WHERE);
    CG$SPSS2410_GLOBALS.VSSL_BL_ITEMS_WHERE := 'first_time';
  END IF;
END;
/* CGFK$RESET_BLOCK_WHERE_CLAUSE */
/* Resets block where clause */
BEGIN
  IF (CG$SPSS2410_GLOBALS.VSSL_BL_ITEMS_WHERE <> 'first_time') THEN
    set_block_property('VSSL_BL_ITEMS', DEFAULT_WHERE, CG$SPSS2410_GLOBALS.VSSL_BL_ITEMS_WHERE);
    CG$SPSS2410_GLOBALS.VSSL_BL_ITEMS_WHERE := 'first_time';
  END IF;
END;
```

#### VSSL_BL_ITEMS · PRE-QUERY

- Level: Block · Owner: `VSSL_BL_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 127 total / 115 active (non-blank, non-comment)
- Built-ins: FIND_BLOCK, GET_BLOCK_PROPERTY, NAME_IN, SET_BLOCK_PROPERTY
- Program units (form): CG$SPSS2410_GLOBALS
- Library / DB package calls: CG$SPSS2410_GLOBALS.VSSL_BL_ITEMS_WHERE, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE

```plsql
BEGIN
 :PORT_CD := :PARAMETER.P_MFST_PORT_CD;
 :MFST_TYPE := :PARAMETER.P_MFST_TYPE;
 :MFST_NBR := :PARAMETER.P_MFST_NBR;
 :MFST_DT := :PARAMETER.P_MFST_DT;
 :BL_SEQ := :PARAMETER.P_BL_SEQ;
 IF :GLOBAL.ITEM_SEQ IS NOT NULL THEN
  :ITEM_SEQ := :GLOBAL.ITEM_SEQ;
  :GLOBAL.ITEM_SEQ := NULL;
 END IF;
END;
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
    IF ( CG$SPSS2410_GLOBALS.VSSL_BL_ITEMS_WHERE = 'first_time') THEN
      CG$SPSS2410_GLOBALS.VSSL_BL_ITEMS_WHERE := get_block_property(block_id, DEFAULT_WHERE);
    END IF;
    def_where := CG$SPSS2410_GLOBALS.VSSL_BL_ITEMS_WHERE;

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
      def_where := add_and( def_where ) || '((nvl(to_char(PORT_CD), ''CG$NULL''), nvl(to_char(MFST_NBR), ''CG$NULL''), nvl(to_char(MFST_TYPE), ''CG$NULL''), nvl(to_char(MFST_DT), ''CG$NULL''), nvl(to_char(CNTNR_SEQ), ''CG$NULL'')) IN
          '||'(SELECT nvl(to_char(PORT_CD), ''CG$NULL''), nvl(to_char(MFST_NBR), ''CG$NULL''), nvl(to_char(MFST_TYPE), ''CG$NULL''), nvl(to_char(MFST_DT), ''CG$NULL''), nvl(to_char(CNTNR_SEQ), ''CG$NULL'') '||'FROM VSSL_CNTNRS WHERE '||
          sub_where || '))';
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
      def_where := add_and( def_where ) || '((nvl(to_char(MFST_TYPE), ''CG$NULL''), nvl(to_char(MFST_NBR), ''CG$NULL''), nvl(to_char(MFST_DT), ''CG$NULL''), nvl(to_char(BL_SEQ), ''CG$NULL''), nvl(to_char(PORT_CD), ''CG$NULL'')) IN
          '||'(SELECT nvl(to_char(MFST_TYPE), ''CG$NULL''), nvl(to_char(MFST_NBR), ''CG$NULL''), nvl(to_char(MFST_DT), ''CG$NULL''), nvl(to_char(BL_SEQ), ''CG$NULL''), nvl(to_char(PORT_CD), ''CG$NULL'') '||'FROM VSSL_BLS WHERE '||
          sub_where || '))';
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

#### VSSL_BL_ITEMS · KEY-DELREC

- Level: Block · Owner: `VSSL_BL_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 31 total / 24 active (non-blank, non-comment)
- Built-ins: DELETE_RECORD
- Program units (form): CGRI$CHK_VSSL_BL_ITEMS
- Library / DB package calls: CG$CHK_PACKAGE_FAILURE, CGTE$OTHER_EXCEPTIONS

```plsql
/* CGRI$CHECK_ON_DELETE */
/* This checks that the user is allowed to delete the current row, */
/* prior to removing it,  according to any referential integrity   */
/* rules held in the database design.                              */
BEGIN
  BEGIN
    CGRI$CHK_VSSL_BL_ITEMS(
      TRUE                        /* IN : Check FKs validated in BOTH (client/server)?                                                                                                                                                        */
     ,:VSSL_BL_ITEMS.MFST_DT      /* IN : Item value                                                                                                                                                                                          */
     ,:VSSL_BL_ITEMS.MFST_TYPE    /* IN : Item value                                                                                                                                                                                          */
     ,:VSSL_BL_ITEMS.PORT_CD      /* IN : Item value                                                                                                                                                                                          */
     ,:VSSL_BL_ITEMS.ITEM_SEQ     /* IN : Item value                                                                                                                                                                                          */
     ,:VSSL_BL_ITEMS.BL_SEQ       /* IN : Item value                                                                                                                                                                                          */
     ,:VSSL_BL_ITEMS.MFST_NBR );  /* IN : Item value                                                                                                                                                                                          */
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

#### VSSL_BL_ITEMS · ON-DELETE

- Level: Block · Owner: `VSSL_BL_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 5 total / 5 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
 :VARIANCE_STA_CD := NULL;
 :VARIANCE_QTY := NULL;
 :VARIANCE_WT := NULL;
END;
```

#### VSSL_BL_ITEMS · WHEN-NEW-RECORD-INSTANCE

- Level: Block · Owner: `VSSL_BL_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 50 total / 42 active (non-blank, non-comment)
- Built-ins: SET_ITEM_PROPERTY
- Program units (form): –
- Library / DB package calls: SHIPS.SHIP_CD, STR.DISPARBMSG

```plsql
BEGIN
 IF :SYSTEM.RECORD_STATUS <> 'NEW' THEN
  RETURN;
 END IF;
 :PORT_CD := :PARAMETER.P_MFST_PORT_CD;
 :MFST_TYPE := :PARAMETER.P_MFST_TYPE;
 :MFST_NBR := :PARAMETER.P_MFST_NBR;
 :MFST_DT := :PARAMETER.P_MFST_DT;
 :BL_SEQ := :PARAMETER.P_BL_SEQ;

 BEGIN
  SELECT PORT_NAME INTO :L_SDP_PORT_NAME
  FROM SD_PORTS
  WHERE PORT_CD = :PORT_CD;
 EXCEPTION
  WHEN NO_DATA_FOUND THEN
   --MESSAGE('رمز الجمرك غير صحيح');
   --MESSAGE('رمز الجمرك غير صحيح');
   STR.DISPARBMSG(18,167,'ERROR');
 END;
 BEGIN
  SELECT SHIPS.VSSL_ARBC_NAME INTO :L_SHP_VSSL_ARBC_NAME
  FROM VSSL_MFSTS,SHIPS
  WHERE VSSL_MFSTS.PORT_CD = :PORT_CD AND MFST_TYPE = :MFST_TYPE
  AND MFST_NBR = :MFST_NBR AND MFST_DT = :MFST_DT
  AND VSSL_MFSTS.PORT_CD = SHIPS.PORT_CD AND VSSL_MFSTS.SHIP_CD = SHIPS.SHIP_CD;
 EXCEPTION
  WHEN NO_DATA_FOUND THEN
   --MESSAGE('خطأ في بيانات المانفيست أو الباخرة');
   --MESSAGE('خطأ في بيانات المانفيست أو الباخرة');
   STR.DISPARBMSG(18,232,'ERROR');
 END;

 BEGIN
  SELECT BL_NBR,PNLTY_STA INTO :L_VB_BL_NBR,:BL_PNLTY_STA
  FROM VSSL_BLS
  WHERE PORT_CD = :PORT_CD AND MFST_TYPE = :MFST_TYPE
  AND MFST_NBR = :MFST_NBR AND MFST_DT = :MFST_DT
  AND BL_SEQ = :BL_SEQ;
 EXCEPTION
  WHEN NO_DATA_FOUND THEN
   --MESSAGE('هذه البوليصة غير موجودة');
   --MESSAGE('هذه البوليصة غير موجودة');
   STR.DISPARBMSG(18,233,'ERROR');
 END;
 SET_ITEM_PROPERTY('VARIANCE_QTY',INSERT_ALLOWED,PROPERTY_FALSE);
 SET_ITEM_PROPERTY('VARIANCE_QTY',UPDATE_ALLOWED,PROPERTY_FALSE);
 SET_ITEM_PROPERTY('VARIANCE_WT',INSERT_ALLOWED,PROPERTY_FALSE);
 SET_ITEM_PROPERTY('VARIANCE_WT',UPDATE_ALLOWED,PROPERTY_FALSE);
END;
```

#### VSSL_BL_ITEMS · WHEN-VALIDATE-RECORD

- Level: Block · Owner: `VSSL_BL_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 32 total / 24 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: STR.DISPARBMSG

```plsql
BEGIN
 IF :VARIANCE_STA_CD IN (1,3) THEN
  IF :VARIANCE_QTY <> :ACTL_QTY THEN
   --MESSAGE('يجب أن تكون كمية النقص/الزيادة مساوية لإجمالي الكمية');
   --MESSAGE('يجب أن تكون كمية النقص/الزيادة مساوية لإجمالي الكمية');
   STR.DISPARBMSG(18,222,'ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
 ELSE
  IF :VARIANCE_QTY >= :ACTL_QTY THEN
   --MESSAGE('يجب أن تكون كمية النقص/الزيادة أقل من إجمالي الكمية');
   --MESSAGE('يجب أن تكون كمية النقص/الزيادة أقل من إجمالي الكمية');
   STR.DISPARBMSG(18,223,'ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
 END IF;
 IF :VARIANCE_STA_CD IN (1,3) THEN
  IF :VARIANCE_WT <> :ACTL_WGT THEN
   --MESSAGE('يجب أن يكون وزن النقص/الزيادة مساويا لإجمالي الوزن');
   --MESSAGE('يجب أن يكون وزن النقص/الزيادة مساويا لإجمالي الوزن');
   STR.DISPARBMSG(18,224,'ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
 ELSE
  IF :VARIANCE_WT >= :ACTL_WGT THEN
   --MESSAGE('يجب أن يكون وزن النقص/الزيادة أقل من إجمالي الوزن');
   --MESSAGE('يجب أن يكون وزن النقص/الزيادة أقل من إجمالي الوزن');
   STR.DISPARBMSG(18,226,'ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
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

#### VSSL_BL_ITEMS.MFST_TYPE · KEY-LISTVAL

- Level: Item · Owner: `VSSL_BL_ITEMS.MFST_TYPE` · Execution hierarchy: default (Override)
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

#### VSSL_BL_ITEMS.MFST_NBR · KEY-LISTVAL

- Level: Item · Owner: `VSSL_BL_ITEMS.MFST_NBR` · Execution hierarchy: default (Override)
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

#### VSSL_BL_ITEMS.ITEM_SEQ · KEY-LISTVAL

- Level: Item · Owner: `VSSL_BL_ITEMS.ITEM_SEQ` · Execution hierarchy: default (Override)
- Lines: 75 total / 68 active (non-blank, non-comment)
- Built-ins: ADD_PARAMETER, CALL_FORM, CLEAR_BLOCK, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, EXECUTE_QUERY, GET_BLOCK_PROPERTY, GET_ITEM_PROPERTY, GET_PARAMETER_LIST, GET_RECORD_PROPERTY, ID_NULL, RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: STR.DISPALERT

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

DECLARE
 PL_ID PARAMLIST;
 PL_NAME VARCHAR2(100) := 'LOV_VSSL_BL_ITEMS';
BEGIN
 IF :VSSL_BL_ITEMS.BL_SEQ IS NULL THEN
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
 PL_ID := GET_PARAMETER_LIST(PL_NAME);
 IF ID_NULL(PL_ID) THEN
  PL_ID := CREATE_PARAMETER_LIST(PL_NAME);
  IF ID_NULL(PL_ID) THEN
   STR.DISPALERT('Error creating parameter list ' || PL_NAME , 'SYSTEM_ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;

  ADD_PARAMETER(PL_ID,'WINDOW_TITLE',TEXT_PARAMETER,'قائمة أصناف البوالــص');
  ADD_PARAMETER(PL_ID,'WINDOW_WIDTH',TEXT_PARAMETER,7.5);
  ADD_PARAMETER(PL_ID,'WINDOW_X_POS',TEXT_PARAMETER,0.4);
  ADD_PARAMETER(PL_ID,'WINDOW_Y_POS',TEXT_PARAMETER,1);
  ADD_PARAMETER(PL_ID,'ROW_COUNT',TEXT_PARAMETER,12);

  ADD_PARAMETER(PL_ID,'P_PORT_CD',TEXT_PARAMETER,:PORT_CD);
  ADD_PARAMETER(PL_ID,'P_MFST_TYPE',TEXT_PARAMETER,:MFST_TYPE);
  ADD_PARAMETER(PL_ID,'P_MFST_NBR',TEXT_PARAMETER,:MFST_NBR);
  ADD_PARAMETER(PL_ID,'P_MFST_DT',TEXT_PARAMETER,:MFST_DT);
  ADD_PARAMETER(PL_ID,'P_BL_SEQ',TEXT_PARAMETER,:BL_SEQ);

  CALL_FORM('LOV_VSSL_BL_ITEMS.FMX',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID);

  IF :GLOBAL.ITEM_SEQ IS NOT NULL THEN
   CLEAR_BLOCK(NO_VALIDATE);
   EXECUTE_QUERY;
   :GLOBAL.ITEM_SEQ := NULL;
  END IF;
  DESTROY_PARAMETER_LIST(PL_ID);
 ELSE
  STR.DISPALERT('Parameter list '|| PL_NAME ||' already EXISTS!','INFORMATION');
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
END;
```

#### VSSL_BL_ITEMS.ITEM_SEQ · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `VSSL_BL_ITEMS.ITEM_SEQ` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 18 total / 16 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: STR.DISPARBMSG

```plsql
DECLARE
 ITEM_EXIST NUMBER;
BEGIN
 IF :VSSL_BL_ITEMS.ITEM_SEQ IS NOT NULL THEN
  SELECT COUNT(*) INTO ITEM_EXIST
  FROM VSSL_BL_ITEMS
  WHERE PORT_CD = :PORT_CD AND MFST_TYPE = :MFST_TYPE
  AND MFST_NBR = :MFST_NBR AND MFST_DT = :MFST_DT
  AND BL_SEQ = :BL_SEQ AND ITEM_SEQ = :ITEM_SEQ;
  IF ITEM_EXIST < 0 THEN
   --MESSAGE('لا يوجد صنف بهذا المسلسل');
   --MESSAGE('لا يوجد صنف بهذا المسلسل');
   STR.DISPARBMSG(18,219,'ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  :GLOBAL.ITEM_SEQ := :ITEM_SEQ;
 END IF;
END;
```

#### VSSL_BL_ITEMS.BLI_LOV_BUT · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `VSSL_BL_ITEMS.BLI_LOV_BUT` · Execution hierarchy: default (Override)
- Lines: 7 total / 5 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
NULL;

BEGIN
 GO_ITEM('ITEM_SEQ');
 DO_KEY('LIST_VALUES');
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

#### VSSL_BL_ITEMS.BL_PNLTY_STA · KEY-LISTVAL

- Level: Item · Owner: `VSSL_BL_ITEMS.BL_PNLTY_STA` · Execution hierarchy: default (Override)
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

#### VSSL_BL_ITEMS.CNTNR_SEQ · KEY-LISTVAL

- Level: Item · Owner: `VSSL_BL_ITEMS.CNTNR_SEQ` · Execution hierarchy: default (Override)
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

#### VSSL_BL_ITEMS.VARIANCE_STA_CD · KEY-LISTVAL

- Level: Item · Owner: `VSSL_BL_ITEMS.VARIANCE_STA_CD` · Execution hierarchy: default (Override)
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

#### VSSL_BL_ITEMS.VARIANCE_STA_CD · WHEN-NEW-ITEM-INSTANCE

- Level: Item · Owner: `VSSL_BL_ITEMS.VARIANCE_STA_CD` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 7 total / 7 active (non-blank, non-comment)
- Built-ins: CLEAR_BLOCK, EXECUTE_QUERY
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
 IF :GLOBAL.ITEM_SEQ IS NOT NULL THEN
  CLEAR_BLOCK(NO_VALIDATE);
  EXECUTE_QUERY;
  :GLOBAL.ITEM_SEQ := NULL;
 END IF;
END;
```

#### VSSL_BL_ITEMS.VARIANCE_STA_CD · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `VSSL_BL_ITEMS.VARIANCE_STA_CD` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 35 total / 29 active (non-blank, non-comment)
- Built-ins: SET_ITEM_PROPERTY, RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: STR.DISPARBMSG

```plsql
BEGIN
 IF :BL_PNLTY_STA = 1 AND :VARIANCE_STA_CD NOT IN (3,4) THEN
  --MESSAGE('نوع الخلاف يجب أن يتوافق مع حالة الغرامة للبوليصة');
  --MESSAGE('نوع الخلاف يجب أن يتوافق مع حالة الغرامة للبوليصة');
  STR.DISPARBMSG(18,221,'ERROR');
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
 IF :BL_PNLTY_STA = 2 AND :VARIANCE_STA_CD <> 1 THEN
  --MESSAGE('نوع الخلاف يجب أن يتوافق مع حالة الغرامة للبوليصة');
  --MESSAGE('نوع الخلاف يجب أن يتوافق مع حالة الغرامة للبوليصة');
  STR.DISPARBMSG(18,221,'ERROR');
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
 IF :BL_PNLTY_STA = 3 AND :VARIANCE_STA_CD <> 2 THEN
  --MESSAGE('نوع الخلاف يجب أن يتوافق مع حالة الغرامة للبوليصة');
  --MESSAGE('نوع الخلاف يجب أن يتوافق مع حالة الغرامة للبوليصة');
  STR.DISPARBMSG(18,221,'ERROR');
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
 IF :VARIANCE_STA_CD IN (1,3) THEN
  :VARIANCE_QTY := :ACTL_QTY;
  :VARIANCE_WT := :ACTL_WGT;
  SET_ITEM_PROPERTY('VARIANCE_QTY',INSERT_ALLOWED,PROPERTY_FALSE);
  SET_ITEM_PROPERTY('VARIANCE_QTY',UPDATE_ALLOWED,PROPERTY_FALSE);
  SET_ITEM_PROPERTY('VARIANCE_WT',INSERT_ALLOWED,PROPERTY_FALSE);
  SET_ITEM_PROPERTY('VARIANCE_WT',UPDATE_ALLOWED,PROPERTY_FALSE);
 ELSE
  SET_ITEM_PROPERTY('VARIANCE_QTY',INSERT_ALLOWED,PROPERTY_TRUE);
  SET_ITEM_PROPERTY('VARIANCE_QTY',UPDATE_ALLOWED,PROPERTY_TRUE);
  SET_ITEM_PROPERTY('VARIANCE_WT',INSERT_ALLOWED,PROPERTY_TRUE);
  SET_ITEM_PROPERTY('VARIANCE_WT',UPDATE_ALLOWED,PROPERTY_TRUE);
 END IF;
 SET_ITEM_PROPERTY('VARIANCE_QTY',ITEM_IS_VALID,PROPERTY_FALSE);
 SET_ITEM_PROPERTY('VARIANCE_WT',ITEM_IS_VALID,PROPERTY_FALSE);
END;
```

#### VSSL_BL_ITEMS.VARIANCE_QTY · KEY-LISTVAL

- Level: Item · Owner: `VSSL_BL_ITEMS.VARIANCE_QTY` · Execution hierarchy: default (Override)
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

#### VSSL_BL_ITEMS.VARIANCE_QTY · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `VSSL_BL_ITEMS.VARIANCE_QTY` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 17 total / 13 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: STR.DISPARBMSG

```plsql
BEGIN
 IF :VARIANCE_STA_CD IN (1,3) THEN
  IF :VARIANCE_QTY <> :ACTL_QTY THEN
   --MESSAGE('يجب أن تكون كمية النقص/الزيادة مساوية لإجمالي الكمية');
   --MESSAGE('يجب أن تكون كمية النقص/الزيادة مساوية لإجمالي الكمية');
   STR.DISPARBMSG(18,222,'ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
 ELSE
  IF :VARIANCE_QTY >= :ACTL_QTY THEN
   --MESSAGE('يجب أن تكون كمية النقص/الزيادة أقل من إجمالي الكمية');
   --MESSAGE('يجب أن تكون كمية النقص/الزيادة أقل من إجمالي الكمية');
   STR.DISPARBMSG(18,223,'ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
 END IF;
END;
```

#### VSSL_BL_ITEMS.VARIANCE_WT · KEY-LISTVAL

- Level: Item · Owner: `VSSL_BL_ITEMS.VARIANCE_WT` · Execution hierarchy: default (Override)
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

#### VSSL_BL_ITEMS.VARIANCE_WT · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `VSSL_BL_ITEMS.VARIANCE_WT` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 17 total / 13 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: STR.DISPARBMSG

```plsql
BEGIN
 IF :VARIANCE_STA_CD IN (1,3) THEN
  IF :VARIANCE_WT <> :ACTL_WGT THEN
   --MESSAGE('يجب أن يكون وزن النقص/الزيادة مساويا لإجمالي الوزن');
   --MESSAGE('يجب أن يكون وزن النقص/الزيادة مساويا لإجمالي الوزن');
   STR.DISPARBMSG(18,224,'ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
 ELSE
  IF :VARIANCE_WT >= :ACTL_WGT THEN
   --MESSAGE('يجب أن يكون وزن النقص/الزيادة أقل من إجمالي الوزن');
   --MESSAGE('يجب أن يكون وزن النقص/الزيادة أقل من إجمالي الوزن');
   STR.DISPARBMSG(18,226,'ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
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

### 7.1 Record groups


## 8. Canvases & Windows

| Canvas | Type | Window | Size (W×H) | Viewport | Tab pages | Items shown | Subclassed from |
|---|---|---|---|---|---|---|---|
| LSIDE | Content (default) / OLB | default/OLB | – | – | – | 0: – | CIC_OLB.olb:LSIDE |
| EDI_MSG | Content (default) / OLB | default/OLB | – | – | – | 0: – | CIC_OLB.olb:EDI_MSG |
| TITLE | Content (default) / OLB | default/OLB | – | – | – | 0: – | CIC_OLB.olb:TITLE |
| TOOLBAR | Content (default) / OLB | default/OLB | – | – | – | 0: – | CIC_OLB.olb:TOOLBAR |
| CG$PAGE_1 | Content (default) / OLB | CGSO$WINDOW_1 | 8400×5528 | 0×5528 | – | 23: PORT_CD, L_SDP_PORT_NAME, MFST_TYPE, MFST_NBR, MFST_DT, L_SHP_VSSL_ARBC_NAME, BL_SEQ, L_VB_BL_NBR, ITEM_SEQ, BLI_LOV_BUT, ITEM_GDS_DESC, GDS_TYPE_CD, L_SGT_GDS_TYPE_DESC, ITEM_MARK, CNTNR_SEQ, L_VC_CNTNR_MRK, L_CNTT_CNTNR_TYPE, ACTL_QTY, L_PT_PKG_TYPE_DESC, ACTL_WGT, VARIANCE_STA_CD, VARIANCE_QTY, VARIANCE_WT | cic_olb.olb:CGSO$CANVAS |

| Window | Modal | Title | Size | Subclassed from |
|---|---|---|---|---|
| CGSO$WINDOW_1 | default/OLB | – | default/OLB | cic_olb.olb:CGSO$WINDOW_1 |

Graphics objects on canvases (boilerplate, from XML):

| Canvas | Name | Type | Subclassed from |
|---|---|---|---|
| LSIDE | LINE617 | not in XML (OLB sub-object) | – |
| TITLE | RECT9 | not in XML (OLB sub-object) | – |
| TITLE | RECT10 | not in XML (OLB sub-object) | – |
| CG$PAGE_1 | CG_BOILERPLATE_GROUP | Group | – |
| CG$PAGE_1 | CG_RECT_1 | not in XML (OLB sub-object) | CIC_OLB.olb:CG_RECT |


## 9. Program Units

| # | Name | Type | Lines (total / active) | Called by | Uses built-ins | Calls (form PUs) | Library / DB calls |
|---|---|---|---|---|---|---|---|
| 1 | CHECK_TIMEOUT | Function | 34 / 10 | not referenced in XML code | TEXT_IO | – | NIB.CHECK_TIMEOUT |
| 2 | MOUSE_CLICK | Procedure | 10 / 7 | not referenced in XML code | COPY, GO_ITEM, NAME_IN, SET_ITEM_PROPERTY | EXECUTE_FUNCTION | – |
| 3 | TOGGEL_WND | Procedure | 27 / 5 | not referenced in XML code | – | – | NIB.TOGGEL_WND |
| 4 | PRINT_REPORT | Procedure | 121 / 14 | not referenced in XML code | – | – | NIB.PRINT_REPORT |
| 5 | EXECUTE_FUNCTION | Procedure | 160 / 144 | PU MOUSE_CLICK, TOOLBAR.KEY-NEXT-ITEM | ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DEFAULT_VALUE, DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, ID_NULL, NAME_IN, SET_VIEW_PROPERTY, RAISE FORM_TRIGGER_FAILURE | EXEC_FUNS | ADJ_PRN.ADJ_REPORT_PRINTER, REP.RUN_PRODUCT, STR.DISPALERT, TMPLT.FUN_ITEMS |
| 6 | TERMINATE_FUN | Procedure | 17 / 7 | not referenced in XML code | – | – | NIB.TERMINATE_FUN |
| 7 | CHECK_EDI_MSG_LOV | Function | 26 / 9 | not referenced in XML code | – | – | NIB.CHECK_EDI_MSG_LOV |
| 8 | CHECK_EDI_MSG_TIMER | Function | 26 / 9 | not referenced in XML code | – | – | NIB.CHECK_EDI_MSG_TIMER |
| 9 | CHECK_EDI_ROLE_ID | Function | 42 / 9 | not referenced in XML code | – | – | NIB.CHECK_EDI_ROLE_ID |
| 10 | EDI_MSG_LOV | Procedure | 40 / 8 | not referenced in XML code | – | – | NIB.EDI_MSG_LOV |
| 11 | FOR_EDI_MSG | Procedure | 26 / 5 | not referenced in XML code | – | – | NIB.FOR_EDI_MSG |
| 12 | RETURN_MSG | Procedure | 19 / 6 | not referenced in XML code | – | – | NIB.RETURN_MSG |
| 13 | TURN_MSG | Procedure | 19 / 6 | not referenced in XML code | – | – | NIB.TURN_MSG |
| 14 | WHEN_TIMER_EXPIRED_MSG | Procedure | 32 / 8 | not referenced in XML code | – | – | NIB.WHEN_TIMER_EXPIRED_MSG |
| 15 | CG$WHEN_NEW_FORM_INSTANCE | Procedure | 12 / 9 | FORM.KEY-CLRFRM, FORM.WHEN-NEW-FORM-INSTANCE | – | CGDV$POPULATE_DYNAMIC_LISTS | CGTE$OTHER_EXCEPTIONS |
| 16 | CGDV$POPULATE_DYNAMIC_LISTS | Procedure | 25 / 21 | PU CG$WHEN_NEW_FORM_INSTANCE | CREATE_GROUP_FROM_QUERY, DELETE_GROUP, POPULATE_GROUP, POPULATE_LIST | – | – |
| 17 | CGFK$QRY_VSSL_BL_ITEMS_VBI_VC_ | Procedure | 48 / 46 | VSSL_BL_ITEMS.POST-QUERY | – | – | L_CNTT.CNTNR_TYPE_CD, L_VC.CNTNR_TYPE_CD |
| 18 | CGFK$CHK_VSSL_BL_ITEMS_VBI_VC_ | Procedure | 48 / 46 | not referenced in XML code | – | – | L_CNTT.CNTNR_TYPE_CD, L_VC.CNTNR_TYPE_CD |
| 19 | CG$SPSS2410_GLOBALS | Package Spec | 4 / 3 | VSSL_BL_ITEMS.POST-QUERY, VSSL_BL_ITEMS.PRE-QUERY | – | – | – |
| 20 | CGFK$QRY_VSSL_BL_ITEMS_VBI_VB_ | Procedure | 65 / 63 | VSSL_BL_ITEMS.POST-QUERY | – | – | L_VM.SHIP_CD |
| 21 | CGFK$CHK_VSSL_BL_ITEMS_VBI_VB_ | Procedure | 65 / 63 | not referenced in XML code | – | – | L_VM.SHIP_CD |
| 22 | CGFK$QRY_VSSL_BL_ITEMS_VBI_SGT | Procedure | 25 / 23 | VSSL_BL_ITEMS.POST-QUERY | – | – | – |
| 23 | CGFK$CHK_VSSL_BL_ITEMS_VBI_SGT | Procedure | 25 / 23 | not referenced in XML code | – | – | – |
| 24 | CGFK$QRY_VSSL_BL_ITEMS_VBI_PT_ | Procedure | 22 / 20 | VSSL_BL_ITEMS.POST-QUERY | – | – | – |
| 25 | CGFK$CHK_VSSL_BL_ITEMS_VBI_PT_ | Procedure | 22 / 20 | not referenced in XML code | – | – | – |
| 26 | CGRI$CHK_VSSL_BL_ITEMS | Procedure | 313 / 281 | VSSL_BL_ITEMS.KEY-DELREC | – | – | CG$DUMMY, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE |
| 27 | CGTE$CHECK_CONSTRAINT_VIO | Function | 61 / 53 | VSSL_BL_ITEMS.ON-ERROR | – | – | CGTE$STRIP_CONSTRAINT, CGTE$STRIP_FIRST_ERROR, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH |
| 28 | EXEC_FUNS | Procedure | 4 / 4 | PU EXECUTE_FUNCTION | – | – | – |
| 29 | ADJ_FUNS | Procedure | 4 / 4 | FORM.KEY-F9, TOOLBAR.FUN_BUT.WHEN-MOUSE-DOWN | – | – | – |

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
    'WHERE  RV_DOMAIN = ''MFST_TYPES'' '||
    'ORDER BY  2');
  temp := populate_group(rg_id);
  populate_list('VSSL_BL_ITEMS.MFST_TYPE', rg_id);
  delete_group(rg_id);

  rg_id := create_group_from_query('CGDV$DLRG',
    'SELECT RV_MEANING, RV_LOW_VALUE '||
    'FROM   CG_REF_CODES '||
    'WHERE  RV_DOMAIN = ''BL_ITEM_VARIANCE_STATUS'' '||
    'ORDER BY  2');
  temp := populate_group(rg_id);
  populate_list('VSSL_BL_ITEMS.VARIANCE_STA_CD', rg_id);
  delete_group(rg_id);

END;
```

### PU CGFK$QRY_VSSL_BL_ITEMS_VBI_VC_ (Procedure, 48 lines)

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
      WHERE  (L_VC.PORT_CD = P_PORT_CD OR
             (L_VC.PORT_CD IS NULL AND
              P_PORT_CD IS NULL ))
      AND    (L_VC.MFST_NBR = P_MFST_NBR OR
             (L_VC.MFST_NBR IS NULL AND
              P_MFST_NBR IS NULL ))
      AND    (L_VC.MFST_TYPE = P_MFST_TYPE OR
             (L_VC.MFST_TYPE IS NULL AND
              P_MFST_TYPE IS NULL ))
      AND    (L_VC.MFST_DT = P_MFST_DT OR
             (L_VC.MFST_DT IS NULL AND
              P_MFST_DT IS NULL ))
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

### PU CGFK$CHK_VSSL_BL_ITEMS_VBI_VC_ (Procedure, 48 lines)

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
      WHERE  (L_VC.PORT_CD = P_PORT_CD OR
             (L_VC.PORT_CD IS NULL AND
              P_PORT_CD IS NULL ))
      AND    (L_VC.MFST_NBR = P_MFST_NBR OR
             (L_VC.MFST_NBR IS NULL AND
              P_MFST_NBR IS NULL ))
      AND    (L_VC.MFST_TYPE = P_MFST_TYPE OR
             (L_VC.MFST_TYPE IS NULL AND
              P_MFST_TYPE IS NULL ))
      AND    (L_VC.MFST_DT = P_MFST_DT OR
             (L_VC.MFST_DT IS NULL AND
              P_MFST_DT IS NULL ))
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

### PU CG$SPSS2410_GLOBALS (Package Spec, 4 lines)

```plsql
/* CG$SPSS2410_GLOBALS */
PACKAGE CG$SPSS2410_GLOBALS IS
VSSL_BL_ITEMS_WHERE VARCHAR2(2000) := 'first_time'; /* Block default where clause */
END;
```

### PU CGFK$QRY_VSSL_BL_ITEMS_VBI_VB_ (Procedure, 65 lines)

```plsql
/* CGFK$QRY_VSSL_BL_ITEMS_VBI_VB_ */
PROCEDURE CGFK$QRY_VSSL_BL_ITEMS_VBI_VB_(
   P_L_SHP_VSSL_ARBC_NAME IN OUT VARCHAR2      /* Value in Item :VSSL_BL_ITEMS.L_SHP_VSSL_ARBC_NAME. */
  ,P_L_SDP_PORT_NAME      IN OUT VARCHAR2      /* Value in Item :VSSL_BL_ITEMS.L_SDP_PORT_NAME.      */
  ,P_L_VM_SHIP_CD         IN OUT NUMBER        /* Value in Item :VSSL_BL_ITEMS.L_VM_SHIP_CD.         */
  ,P_BL_PNLTY_STA         IN OUT NUMBER        /* Value in Item :VSSL_BL_ITEMS.BL_PNLTY_STA.         */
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
            ,L_VB.PNLTY_STA
            ,L_VM.SHIP_CD
            ,L_SDP.PORT_NAME
            ,L_SHP.VSSL_ARBC_NAME
      FROM   VSSL_BLS L_VB
            ,VSSL_MFSTS L_VM
            ,SD_PORTS L_SDP
            ,SHIPS L_SHP
      WHERE  (L_VB.MFST_TYPE = P_MFST_TYPE OR
             (L_VB.MFST_TYPE IS NULL AND
              P_MFST_TYPE IS NULL ))
      AND    (L_VB.MFST_NBR = P_MFST_NBR OR
             (L_VB.MFST_NBR IS NULL AND
              P_MFST_NBR IS NULL ))
      AND    (L_VB.MFST_DT = P_MFST_DT OR
             (L_VB.MFST_DT IS NULL AND
              P_MFST_DT IS NULL ))
      AND    (L_VB.BL_SEQ = P_BL_SEQ OR
             (L_VB.BL_SEQ IS NULL AND
              P_BL_SEQ IS NULL ))
      AND    (L_VB.PORT_CD = P_PORT_CD OR
             (L_VB.PORT_CD IS NULL AND
              P_PORT_CD IS NULL ))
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
          , P_BL_PNLTY_STA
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

### PU CGFK$CHK_VSSL_BL_ITEMS_VBI_VB_ (Procedure, 65 lines)

```plsql
/* CGFK$CHK_VSSL_BL_ITEMS_VBI_VB_ */
PROCEDURE CGFK$CHK_VSSL_BL_ITEMS_VBI_VB_(
   P_L_SHP_VSSL_ARBC_NAME IN OUT VARCHAR2      /* Value in Item :VSSL_BL_ITEMS.L_SHP_VSSL_ARBC_NAME. */
  ,P_L_SDP_PORT_NAME      IN OUT VARCHAR2      /* Value in Item :VSSL_BL_ITEMS.L_SDP_PORT_NAME.      */
  ,P_L_VM_SHIP_CD         IN OUT NUMBER        /* Value in Item :VSSL_BL_ITEMS.L_VM_SHIP_CD.         */
  ,P_BL_PNLTY_STA         IN OUT NUMBER        /* Value in Item :VSSL_BL_ITEMS.BL_PNLTY_STA.         */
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
            ,L_VB.PNLTY_STA
            ,L_VM.SHIP_CD
            ,L_SDP.PORT_NAME
            ,L_SHP.VSSL_ARBC_NAME
      FROM   VSSL_BLS L_VB
            ,VSSL_MFSTS L_VM
            ,SD_PORTS L_SDP
            ,SHIPS L_SHP
      WHERE  (L_VB.MFST_TYPE = P_MFST_TYPE OR
             (L_VB.MFST_TYPE IS NULL AND
              P_MFST_TYPE IS NULL ))
      AND    (L_VB.MFST_NBR = P_MFST_NBR OR
             (L_VB.MFST_NBR IS NULL AND
              P_MFST_NBR IS NULL ))
      AND    (L_VB.MFST_DT = P_MFST_DT OR
             (L_VB.MFST_DT IS NULL AND
              P_MFST_DT IS NULL ))
      AND    (L_VB.BL_SEQ = P_BL_SEQ OR
             (L_VB.BL_SEQ IS NULL AND
              P_BL_SEQ IS NULL ))
      AND    (L_VB.PORT_CD = P_PORT_CD OR
             (L_VB.PORT_CD IS NULL AND
              P_PORT_CD IS NULL ))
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
          , P_BL_PNLTY_STA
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

### PU CGRI$CHK_VSSL_BL_ITEMS (Procedure, 313 lines)

```plsql
/* CGRI$CHK_VSSL_BL_ITEMS */
PROCEDURE CGRI$CHK_VSSL_BL_ITEMS(
   P_CHECK_BOTH IN BOOLEAN      /* Check FKs validated in BOTH (client/server)? */
  ,P_MFST_DT    IN DATE         /* Item value                                   */
  ,P_MFST_TYPE  IN NUMBER       /* Item value                                   */
  ,P_PORT_CD    IN NUMBER       /* Item value                                   */
  ,P_ITEM_SEQ   IN NUMBER       /* Item value                                   */
  ,P_BL_SEQ     IN NUMBER       /* Item value                                   */
  ,P_MFST_NBR   IN NUMBER ) IS  /* Item value                                   */
/* Validate that the deletion of the record is permitted    */
/* by checking for the existence of rows in related tables. */
  CG$DUMMY VARCHAR2(1);  /* Dummy variable */
BEGIN
  /* Deletion of VSSL_BL_ITEMS prevented if SEA_DLVY_ITEMS records exist */
  /* Foreign key(s): SDI_VBI_FK                                          */
  DECLARE
    CURSOR C IS
      SELECT  '1'
      FROM    SEA_DLVY_ITEMS SDI
      WHERE   (SDI.MFST_DT = P_MFST_DT OR
              (SDI.MFST_DT IS NULL AND
               P_MFST_DT IS NULL ))
      AND     (SDI.MFST_TYPE = P_MFST_TYPE OR
              (SDI.MFST_TYPE IS NULL AND
               P_MFST_TYPE IS NULL ))
      AND     (SDI.MFST_PORT_CD = P_PORT_CD OR
              (SDI.MFST_PORT_CD IS NULL AND
               P_PORT_CD IS NULL ))
      AND     (SDI.ITEM_SEQ = P_ITEM_SEQ OR
              (SDI.ITEM_SEQ IS NULL AND
               P_ITEM_SEQ IS NULL ))
      AND     (SDI.BL_SEQ = P_BL_SEQ OR
              (SDI.BL_SEQ IS NULL AND
               P_BL_SEQ IS NULL ))
      AND     (SDI.MFST_NBR = P_MFST_NBR OR
              (SDI.MFST_NBR IS NULL AND
               P_MFST_NBR IS NULL ));
  BEGIN
    OPEN C;
    FETCH C
    INTO    CG$DUMMY;
    IF C%FOUND THEN
      CLOSE C;
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists', 'أصناف بوليصة شحن','أصناف اذن التسليم' ), 'E', 'OFG', 5);
      Des$Form_errors.RAISE_FAILURE;
    END IF;
    CLOSE C;
  END;

  /* Deletion of VSSL_BL_ITEMS prevented if TRANSHP_ITEMS records exist */
  /* Foreign key(s): TRI_VBI_FK                                         */
  DECLARE
    CURSOR C IS
      SELECT  '1'
      FROM    TRANSHP_ITEMS TRI
      WHERE   TRI.MFST_NBR = P_MFST_NBR
      AND     TRI.MFST_DT = P_MFST_DT
      AND     TRI.ITEM_SEQ = P_ITEM_SEQ
      AND     TRI.BL_SEQ = P_BL_SEQ
      AND     TRI.PORT_CD = P_PORT_CD
      AND     TRI.MFST_TYPE = P_MFST_TYPE;
  BEGIN
    OPEN C;
    FETCH C
    INTO    CG$DUMMY;
    IF C%FOUND THEN
      CLOSE C;
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists', 'VSSL_BL_ITEMS','TRANSHP_ITEMS' ), 'E', 'OFG', 5);
      Des$Form_errors.RAISE_FAILURE;
    END IF;
    CLOSE C;
  END;

  /* Deletion of VSSL_BL_ITEMS prevented if DEC_SEA_CRGO_DTL_LNK records exist */
  /* Foreign key(s): DSCDL_VBI_FK                                              */
  DECLARE
    CURSOR C IS
      SELECT  '1'
      FROM    DEC_SEA_CRGO_DTL_LNK DSCDL
      WHERE   DSCDL.MFST_DT = P_MFST_DT
      AND     DSCDL.MFST_TYPE = P_MFST_TYPE
      AND     DSCDL.MFST_PORT_CD = P_PORT_CD
      AND     (DSCDL.BL_ITEM_SEQ = P_ITEM_SEQ OR
              (DSCDL.BL_ITEM_SEQ IS NULL AND
               P_ITEM_SEQ IS NULL ))
      AND     (DSCDL.BL_SEQ = P_BL_SEQ OR
              (DSCDL.BL_SEQ IS NULL AND
               P_BL_SEQ IS NULL ))
      AND     DSCDL.MFST_NBR = P_MFST_NBR;
  BEGIN
    OPEN C;
    FETCH C
    INTO    CG$DUMMY;
    IF C%FOUND THEN
      CLOSE C;
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists', 'VSSL_BL_ITEMS','DEC_SEA_CRGO_DTL_LNK' ), 'E', 'OFG', 5);
      Des$Form_errors.RAISE_FAILURE;
    END IF;
    CLOSE C;
  END;

  /* Deletion of VSSL_BL_ITEMS prevented if SMPL_ITEMS records exist */
  /* Foreign key(s): SITMS_VBI_FK                                    */
  DECLARE
    CURSOR C IS
      SELECT  '1'
      FROM    SMPL_ITEMS SITMS
      WHERE   (SITMS.MFST_TYPE = P_MFST_TYPE OR
              (SITMS.MFST_TYPE IS NULL AND
               P_MFST_TYPE IS NULL ))
      AND     (SITMS.ITEM_SEQ = P_ITEM_SEQ OR
              (SITMS.ITEM_SEQ IS NULL AND
               P_ITEM_SEQ IS NULL ))
      AND     (SITMS.BL_SEQ = P_BL_SEQ OR
              (SITMS.BL_SEQ IS NULL AND
               P_BL_SEQ IS NULL ))
      AND     (SITMS.MFST_PORT_CD = P_PORT_CD OR
              (SITMS.MFST_PORT_CD IS NULL AND
               P_PORT_CD IS NULL ))
      AND     (SITMS.MFST_NBR = P_MFST_NBR OR
              (SITMS.MFST_NBR IS NULL AND
               P_MFST_NBR IS NULL ))
      AND     (SITMS.MFST_DT = P_MFST_DT OR
              (SITMS.MFST_DT IS NULL AND
               P_MFST_DT IS NULL ));
  BEGIN
    OPEN C;
    FETCH C
    INTO    CG$DUMMY;
    IF C%FOUND THEN
      CLOSE C;
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists', 'VSSL_BL_ITEMS','SMPL_ITEMS' ), 'E', 'OFG', 5);
      Des$Form_errors.RAISE_FAILURE;
    END IF;
    CLOSE C;
  END;

  /* Deletion of VSSL_BL_ITEMS prevented if BA_STRG_REQ_ITEMS records exist */
  /* Foreign key(s): SRI_VBI_FK                                             */
  DECLARE
    CURSOR C IS
      SELECT  '1'
      FROM    BA_STRG_REQ_ITEMS SRI
      WHERE   (SRI.MFST_DT = P_MFST_DT OR
              (SRI.MFST_DT IS NULL AND
               P_MFST_DT IS NULL ))
      AND     (SRI.MFST_TYPE = P_MFST_TYPE OR
              (SRI.MFST_TYPE IS NULL AND
               P_MFST_TYPE IS NULL ))
      AND     (SRI.BL_ITEM_SEQ = P_ITEM_SEQ OR
              (SRI.BL_ITEM_SEQ IS NULL AND
               P_ITEM_SEQ IS NULL ))
      AND     (SRI.BL_SEQ = P_BL_SEQ OR
              (SRI.BL_SEQ IS NULL AND
               P_BL_SEQ IS NULL ))
      AND     SRI.PORT_CD = P_PORT_CD
      AND     (SRI.MFST_NBR = P_MFST_NBR OR
              (SRI.MFST_NBR IS NULL AND
               P_MFST_NBR IS NULL ));
  BEGIN
    OPEN C;
    FETCH C
    INTO    CG$DUMMY;
    IF C%FOUND THEN
      CLOSE C;
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists', 'VSSL_BL_ITEMS','BA_STRG_REQ_ITEMS' ), 'E', 'OFG', 5);
      Des$Form_errors.RAISE_FAILURE;
    END IF;
    CLOSE C;
  END;

  /* Deletion of VSSL_BL_ITEMS prevented if TRANSHP_ITEMS records exist */
  /* Foreign key(s): TRI_VBI2_FK                                        */
  DECLARE
    CURSOR C IS
      SELECT  '1'
      FROM    TRANSHP_ITEMS TRI
      WHERE   (TRI.OUT_MFST_NBR = P_MFST_NBR OR
              (TRI.OUT_MFST_NBR IS NULL AND
               P_MFST_NBR IS NULL ))
      AND     (TRI.OUT_MFST_DT = P_MFST_DT OR
              (TRI.OUT_MFST_DT IS NULL AND
               P_MFST_DT IS NULL ))
      AND     (TRI.OUT_MFST_TYPE = P_MFST_TYPE OR
              (TRI.OUT_MFST_TYPE IS NULL AND
               P_MFST_TYPE IS NULL ))
      AND     (TRI.OUT_ITEM_SEQ = P_ITEM_SEQ OR
              (TRI.OUT_ITEM_SEQ IS NULL AND
               P_ITEM_SEQ IS NULL ))
      AND     (TRI.OUT_BL_SEQ = P_BL_SEQ OR
              (TRI.OUT_BL_SEQ IS NULL AND
               P_BL_SEQ IS NULL ))
      AND     TRI.PORT_CD = P_PORT_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    CG$DUMMY;
    IF C%FOUND THEN
      CLOSE C;
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists', 'VSSL_BL_ITEMS','TRANSHP_ITEMS' ), 'E', 'OFG', 5);
      Des$Form_errors.RAISE_FAILURE;
    END IF;
    CLOSE C;
  END;

  /* Deletion of VSSL_BL_ITEMS prevented if BL_ITEM_ENTRIES records exist */
  /* Foreign key(s): BIN_VBI_FK                                           */
  DECLARE
    CURSOR C IS
      SELECT  '1'
      FROM    BL_ITEM_ENTRIES BINTRIES
      WHERE   BINTRIES.PORT_CD = P_PORT_CD
      AND     BINTRIES.MFST_NBR = P_MFST_NBR
      AND     BINTRIES.MFST_DT = P_MFST_DT
      AND     BINTRIES.MFST_TYPE = P_MFST_TYPE
      AND     BINTRIES.ITEM_SEQ = P_ITEM_SEQ
      AND     BINTRIES.BL_SEQ = P_BL_SEQ;
  BEGIN
    OPEN C;
    FETCH C
    INTO    CG$DUMMY;
    IF C%FOUND THEN
      CLOSE C;
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists', 'أصناف بوليصة شحن','Bl Item Entries' ), 'E', 'OFG', 5);
      Des$Form_errors.RAISE_FAILURE;
    END IF;
    CLOSE C;
  END;

  /* Deletion of VSSL_BL_ITEMS prevented if SHPMTS_TRNFR_ITEMS records exist */
  /* Foreign key(s): STI_VBI_FK                                              */
  DECLARE
    CURSOR C IS
      SELECT  '1'
      FROM    SHPMTS_TRNFR_ITEMS STI
      WHERE   STI.SRCE_PORT_CD = P_PORT_CD
      AND     STI.VSSL_MFST_NBR = P_MFST_NBR
      AND     STI.MFST_TYPE = P_MFST_TYPE
      AND     STI.VSSL_MFST_DT = P_MFST_DT
      AND     STI.BL_ITEM_SEQ = P_ITEM_SEQ
      AND     STI.BL_SEQ = P_BL_SEQ;
  BEGIN
    OPEN C;
    FETCH C
    INTO    CG$DUMMY;
    IF C%FOUND THEN
      CLOSE C;
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists', 'VSSL_BL_ITEMS','SHPMTS_TRNFR_ITEMS' ), 'E', 'OFG', 5);
      Des$Form_errors.RAISE_FAILURE;
    END IF;
    CLOSE C;
  END;

  /* Deletion of VSSL_BL_ITEMS prevented if DCLTN_INSPTN_POSES records exist */
  /* Foreign key(s): DIP_VBI_FK                                              */
  DECLARE
    CURSOR C IS
      SELECT  '1'
      FROM    DCLTN_INSPTN_POSES DIP
      WHERE   (DIP.ITEM_SEQ = P_ITEM_SEQ OR
              (DIP.ITEM_SEQ IS NULL AND
               P_ITEM_SEQ IS NULL ))
      AND     (DIP.BL_SEQ = P_BL_SEQ OR
              (DIP.BL_SEQ IS NULL AND
               P_BL_SEQ IS NULL ))
      AND     (DIP.MFST_PORT_CD = P_PORT_CD OR
              (DIP.MFST_PORT_CD IS NULL AND
               P_PORT_CD IS NULL ))
      AND     (DIP.MFST_NBR = P_MFST_NBR OR
              (DIP.MFST_NBR IS NULL AND
               P_MFST_NBR IS NULL ))
      AND     (DIP.MFST_DT = P_MFST_DT OR
              (DIP.MFST_DT IS NULL AND
               P_MFST_DT IS NULL ))
      AND     (DIP.MFST_TYPE = P_MFST_TYPE OR
              (DIP.MFST_TYPE IS NULL AND
               P_MFST_TYPE IS NULL ));
  BEGIN
    OPEN C;
    FETCH C
    INTO    CG$DUMMY;
    IF C%FOUND THEN
      CLOSE C;
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists', 'أصناف بوليصة شحن','Dcltn Insptn Poses' ), 'E', 'OFG', 5);
      Des$Form_errors.RAISE_FAILURE;
    END IF;
    CLOSE C;
  END;

  /* Deletion of VSSL_BL_ITEMS prevented if BL_ITEM_ENTRS_SUM_VW records exist */
  /* Foreign key(s): BI_VBI_FK                                                 */
  DECLARE
    CURSOR C IS
      SELECT  '1'
      FROM    BL_ITEM_ENTRS_SUM_VW BIESVW
      WHERE   BIESVW.ITEM_SEQ = P_ITEM_SEQ
      AND     BIESVW.BL_SEQ = P_BL_SEQ
      AND     BIESVW.PORT_CD = P_PORT_CD
      AND     BIESVW.MFST_NBR = P_MFST_NBR
      AND     BIESVW.MFST_DT = P_MFST_DT
      AND     BIESVW.MFST_TYPE = P_MFST_TYPE;
  BEGIN
    OPEN C;
    FETCH C
    INTO    CG$DUMMY;
    IF C%FOUND THEN
      CLOSE C;
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists', 'VSSL_BL_ITEMS','BL_ITEM_ENTRS_SUM_VW' ), 'E', 'OFG', 5);
      Des$Form_errors.RAISE_FAILURE;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGTE$CHECK_CONSTRAINT_VIO (Function, 61 lines)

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
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'مسلســــــل الصنـف,مسلســــــل بوليصة,رم' ), 'E', 'OFG', 6);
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
null;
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
| ADJ_PRN.ADJ_REPORT_PRINTER | 1 | PU EXECUTE_FUNCTION |
| CG$CHK_PACKAGE_FAILURE | 1 | VSSL_BL_ITEMS.KEY-DELREC |
| CG$DUMMY | 1 | PU CGRI$CHK_VSSL_BL_ITEMS |
| CG$SPSS2410_GLOBALS.VSSL_BL_ITEMS_WHERE | 1 | VSSL_BL_ITEMS.PRE-QUERY |
| CGHP$CALL_MS_HELP | 2 | FORM.KEY-HELP, VSSL_BL_ITEMS.KEY-HELP |
| CGHP$PRE_FORM | 1 | FORM.PRE-FORM |
| CGTE$OTHER_EXCEPTIONS | 7 | FORM.KEY-CLRFRM, FORM.KEY-HELP, FORM.WHEN-NEW-FORM-INSTANCE, PU CG$WHEN_NEW_FORM_INSTANCE, VSSL_BL_ITEMS.KEY-DELREC, VSSL_BL_ITEMS.KEY-HELP, VSSL_BL_ITEMS.POST-QUERY |
| CGTE$POP_ERROR_STACK | 1 | VSSL_BL_ITEMS.ON-ERROR |
| CGTE$STRIP_CONSTRAINT | 2 | PU CGTE$CHECK_CONSTRAINT_VIO, VSSL_BL_ITEMS.ON-ERROR |
| CGTE$STRIP_FIRST_ERROR | 1 | PU CGTE$CHECK_CONSTRAINT_VIO |
| DES$FORM_ERRORS.MSGGETTEXT | 6 | FORM.KEY-HELP, PU CGRI$CHK_VSSL_BL_ITEMS, PU CGTE$CHECK_CONSTRAINT_VIO, VSSL_BL_ITEMS.KEY-HELP, VSSL_BL_ITEMS.ON-ERROR, VSSL_BL_ITEMS.PRE-QUERY |
| DES$FORM_ERRORS.PUSH | 6 | FORM.KEY-HELP, PU CGRI$CHK_VSSL_BL_ITEMS, PU CGTE$CHECK_CONSTRAINT_VIO, VSSL_BL_ITEMS.KEY-HELP, VSSL_BL_ITEMS.ON-ERROR, VSSL_BL_ITEMS.PRE-QUERY |
| DES$FORM_ERRORS.RAISE_FAILURE | 3 | PU CGRI$CHK_VSSL_BL_ITEMS, VSSL_BL_ITEMS.ON-ERROR, VSSL_BL_ITEMS.PRE-QUERY |
| HIJDATE.CUR_HIJ_DATE | 3 | TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED, TOOLBAR.RE_ENTER_QUERY.WHEN-BUTTON-PRESSED, TOOLBAR.SAVE.WHEN-BUTTON-PRESSED |
| HIJDATE.VALID_HIJ_DATE | 2 | TITLE.SYSTEM_DATE.WHEN-VALIDATE-ITEM, VSSL_BL_ITEMS.MFST_DT.WHEN-VALIDATE-ITEM |
| KEY_CONTROL.FOUND_KEY | 1 | TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED |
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
| SHIPS.SHIP_CD | 1 | VSSL_BL_ITEMS.WHEN-NEW-RECORD-INSTANCE |
| STR.DISPALERT | 3 | PU EXECUTE_FUNCTION, TOOLBAR.EXIT.WHEN-BUTTON-PRESSED, VSSL_BL_ITEMS.ITEM_SEQ.KEY-LISTVAL |
| STR.DISPARBMSG | 7 | VSSL_BL_ITEMS.ITEM_SEQ.WHEN-VALIDATE-ITEM, VSSL_BL_ITEMS.POST-QUERY, VSSL_BL_ITEMS.VARIANCE_QTY.WHEN-VALIDATE-ITEM, VSSL_BL_ITEMS.VARIANCE_STA_CD.WHEN-VALIDATE-ITEM, VSSL_BL_ITEMS.VARIANCE_WT.WHEN-VALIDATE-ITEM, VSSL_BL_ITEMS.WHEN-NEW-RECORD-INSTANCE, VSSL_BL_ITEMS.WHEN-VALIDATE-RECORD |
| TMPLT.ENB_DIS_FUN_BUT | 1 | TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED |
| TMPLT.FUN_ITEMS | 1 | PU EXECUTE_FUNCTION |
| TMPLT.KEYB_UP_DOWN | 3 | FORM.KEY-F9, TOOLBAR.KEY-DOWN, TOOLBAR.KEY-UP |
| TMPLT.POPULATE_FUNCTIONS | 2 | FORM.KEY-F9, TOOLBAR.FUN_BUT.WHEN-MOUSE-UP |


### 10.4 Called forms

| Caller | Built-in | Arguments (verbatim) | ADD_PARAMETER calls in the same unit (name, type, value) |
|---|---|---|---|
| VSSL_BL_ITEMS.ITEM_SEQ.KEY-LISTVAL | CALL_FORM | `'LOV_VSSL_BL_ITEMS.FMX',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID` | WINDOW_TITLE TEXT_PARAMETER = 'قائمة أصناف البوالــص'; WINDOW_WIDTH TEXT_PARAMETER = 7.5; WINDOW_X_POS TEXT_PARAMETER = 0.4; WINDOW_Y_POS TEXT_PARAMETER = 1; ROW_COUNT TEXT_PARAMETER = 12; P_PORT_CD TEXT_PARAMETER = :PORT_CD; P_MFST_TYPE TEXT_PARAMETER = :MFST_TYPE; P_MFST_NBR TEXT_PARAMETER = :MFST_NBR; P_MFST_DT TEXT_PARAMETER = :MFST_DT; P_BL_SEQ TEXT_PARAMETER = :BL_SEQ |
| PU EXECUTE_FUNCTION | CALL_FORM | `V_CALLED_FORM, no_hide, no_replace, no_query_only, pl_id` | P_USER_ID TEXT_PARAMETER = :PARAMETER.P_USER_ID; P_USER_NAME TEXT_PARAMETER = :PARAMETER.P_USER_NAME; P_WS_ID TEXT_PARAMETER = :PARAMETER.P_WS_ID; P_CURR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_CURR_PORT_CD; P_PORT_TYPE TEXT_PARAMETER = :PARAMETER.P_PORT_TYPE; P_GROUP_CD TEXT_PARAMETER = :PARAMETER.P_GROUP_CD; P_USER_TYPE TEXT_PARAMETER = :PARAMETER.P_USER_TYPE; P_JOB_ID TEXT_PARAMETER = :PARAMETER.P_JOB_ID; P_CLASS_CD TEXT_PARAMETER = :PARAMETER.P_CLASS_CD; P_MODULE_ID TEXT_PARAMETER = TMPLT.FUN_ITEMS(ROW_COUNT).MID; P_MODULE_NAME TEXT_PARAMETER = V_MOD_NAME; P_BRKR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_BRKR_PORT_CD; P_SHPG_AGNT_NBR TEXT_PARAMETER = :PARAMETER.P_SHPG_AGNT_NBR; P_BRKR_NBR TEXT_PARAMETER = :PARAMETER.P_BRKR_NBR; P_LIC_TYPE TEXT_PARAMETER = :PARAMETER.P_LIC_TYPE; P_BANK_CD TEXT_PARAMETER = :PARAMETER.P_BANK_CD; P_BANK_BRNCH_CD TEXT_PARAMETER = :PARAMETER.P_BANK_BRNCH_CD; P_SYS_ID TEXT_PARAMETER = :GLOBAL.SYSTEM_OBJ; P_REP_NO TEXT_PARAMETER = V_SEQ_NO; P_REPORT_NO TEXT_PARAMETER = :GLOBAL.SYSTEM_OBJ \|\|'-'\|\|V_SEQ_NO; DESTYPE TEXT_PARAMETER = 'PRINTER'; PARAMFORM TEXT_PARAMETER = 'NO'; ORACLE_SHUTDOWN TEXT_PARAMETER = 'YES'; MAXIMIZE TEXT_PARAMETER = 'YES' |
| PU EXECUTE_FUNCTION | CALL_FORM | `V_CALLED_FORM, no_hide, no_replace, no_query_only, pl_id` | P_USER_ID TEXT_PARAMETER = :PARAMETER.P_USER_ID; P_USER_NAME TEXT_PARAMETER = :PARAMETER.P_USER_NAME; P_WS_ID TEXT_PARAMETER = :PARAMETER.P_WS_ID; P_CURR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_CURR_PORT_CD; P_PORT_TYPE TEXT_PARAMETER = :PARAMETER.P_PORT_TYPE; P_GROUP_CD TEXT_PARAMETER = :PARAMETER.P_GROUP_CD; P_USER_TYPE TEXT_PARAMETER = :PARAMETER.P_USER_TYPE; P_JOB_ID TEXT_PARAMETER = :PARAMETER.P_JOB_ID; P_CLASS_CD TEXT_PARAMETER = :PARAMETER.P_CLASS_CD; P_MODULE_ID TEXT_PARAMETER = TMPLT.FUN_ITEMS(ROW_COUNT).MID; P_MODULE_NAME TEXT_PARAMETER = V_MOD_NAME; P_BRKR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_BRKR_PORT_CD; P_SHPG_AGNT_NBR TEXT_PARAMETER = :PARAMETER.P_SHPG_AGNT_NBR; P_BRKR_NBR TEXT_PARAMETER = :PARAMETER.P_BRKR_NBR; P_LIC_TYPE TEXT_PARAMETER = :PARAMETER.P_LIC_TYPE; P_BANK_CD TEXT_PARAMETER = :PARAMETER.P_BANK_CD; P_BANK_BRNCH_CD TEXT_PARAMETER = :PARAMETER.P_BANK_BRNCH_CD; P_SYS_ID TEXT_PARAMETER = :GLOBAL.SYSTEM_OBJ; P_REP_NO TEXT_PARAMETER = V_SEQ_NO; P_REPORT_NO TEXT_PARAMETER = :GLOBAL.SYSTEM_OBJ \|\|'-'\|\|V_SEQ_NO; DESTYPE TEXT_PARAMETER = 'PRINTER'; PARAMFORM TEXT_PARAMETER = 'NO'; ORACLE_SHUTDOWN TEXT_PARAMETER = 'YES'; MAXIMIZE TEXT_PARAMETER = 'YES' |

### 10.5 Database tables / views referenced in SQL (20)

Extracted from active (non-comment) code. Record-group queries are listed in section 7.

| Object | DML used | Referenced in |
|---|---|---|
| BA_STRG_REQ_ITEMS | SELECT | PU CGRI$CHK_VSSL_BL_ITEMS |
| BL_ITEM_ENTRIES | SELECT | PU CGRI$CHK_VSSL_BL_ITEMS |
| BL_ITEM_ENTRS_SUM_VW | SELECT | PU CGRI$CHK_VSSL_BL_ITEMS |
| CNTNR_TYPES | SELECT | PU CGFK$CHK_VSSL_BL_ITEMS_VBI_VC_, PU CGFK$QRY_VSSL_BL_ITEMS_VBI_VC_ |
| DCLTN_INSPTN_POSES | SELECT | PU CGRI$CHK_VSSL_BL_ITEMS |
| DEC_SEA_CRGO_DTL_LNK | SELECT | PU CGRI$CHK_VSSL_BL_ITEMS |
| PKG_TYPES | SELECT | PU CGFK$CHK_VSSL_BL_ITEMS_VBI_PT_, PU CGFK$QRY_VSSL_BL_ITEMS_VBI_PT_ |
| SC_PORT_SETTING | SELECT | PU EXECUTE_FUNCTION |
| SC_SYSTEM_OBJECTS | SELECT | PU EXECUTE_FUNCTION |
| SD_PORTS | SELECT | PU CGFK$CHK_VSSL_BL_ITEMS_VBI_VB_, PU CGFK$QRY_VSSL_BL_ITEMS_VBI_VB_, VSSL_BL_ITEMS.WHEN-NEW-RECORD-INSTANCE |
| SEA_DLVY_ITEMS | SELECT | PU CGRI$CHK_VSSL_BL_ITEMS |
| SEA_GOODS_TYPES | SELECT | PU CGFK$CHK_VSSL_BL_ITEMS_VBI_SGT, PU CGFK$QRY_VSSL_BL_ITEMS_VBI_SGT |
| SHIPS | SELECT | PU CGFK$CHK_VSSL_BL_ITEMS_VBI_VB_, PU CGFK$QRY_VSSL_BL_ITEMS_VBI_VB_, VSSL_BL_ITEMS.WHEN-NEW-RECORD-INSTANCE |
| SHPMTS_TRNFR_ITEMS | SELECT | PU CGRI$CHK_VSSL_BL_ITEMS |
| SMPL_ITEMS | SELECT | PU CGRI$CHK_VSSL_BL_ITEMS |
| TRANSHP_ITEMS | SELECT | PU CGRI$CHK_VSSL_BL_ITEMS |
| VSSL_BLS | SELECT | PU CGFK$CHK_VSSL_BL_ITEMS_VBI_VB_, PU CGFK$QRY_VSSL_BL_ITEMS_VBI_VB_, VSSL_BL_ITEMS.WHEN-NEW-RECORD-INSTANCE |
| VSSL_BL_ITEMS | SELECT | VSSL_BL_ITEMS.ITEM_SEQ.WHEN-VALIDATE-ITEM |
| VSSL_CNTNRS | SELECT | PU CGFK$CHK_VSSL_BL_ITEMS_VBI_VC_, PU CGFK$QRY_VSSL_BL_ITEMS_VBI_VC_ |
| VSSL_MFSTS | SELECT | PU CGFK$CHK_VSSL_BL_ITEMS_VBI_VB_, PU CGFK$QRY_VSSL_BL_ITEMS_VBI_VB_, VSSL_BL_ITEMS.WHEN-NEW-RECORD-INSTANCE |


## 11. Alerts

| Alert | Style | Title | Message | Buttons | Where used (by literal name) | Source |
|---|---|---|---|---|---|---|
| USR_CONFIRM_B | Caution | تأكـــــــيد | (set at runtime) | نعم/لا | not referenced by literal name | CIC_OLB.olb:USR_CONFIRM_B (resolved from the OLB XML) |
| USR_CONFIRM | Caution | تأكـــــــيد | (set at runtime) | نعم/لا | not referenced by literal name | CIC_OLB.olb:USR_CONFIRM (resolved from the OLB XML) |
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
| P_MFST_PORT_CD | default (CHAR) / OLB | – | – | VSSL_BL_ITEMS.PRE-QUERY, VSSL_BL_ITEMS.WHEN-NEW-RECORD-INSTANCE |
| P_MFST_TYPE | default (CHAR) / OLB | – | – | VSSL_BL_ITEMS.PRE-QUERY, VSSL_BL_ITEMS.WHEN-NEW-RECORD-INSTANCE |
| P_MFST_NBR | default (CHAR) / OLB | – | – | VSSL_BL_ITEMS.PRE-QUERY, VSSL_BL_ITEMS.WHEN-NEW-RECORD-INSTANCE |
| P_MFST_DT | default (CHAR) / OLB | – | – | VSSL_BL_ITEMS.PRE-QUERY, VSSL_BL_ITEMS.WHEN-NEW-RECORD-INSTANCE |
| P_BL_SEQ | default (CHAR) / OLB | – | – | VSSL_BL_ITEMS.PRE-QUERY, VSSL_BL_ITEMS.WHEN-NEW-RECORD-INSTANCE |

### 12.1 :GLOBAL variables (5)

| Global | Read in | Written in |
|---|---|---|
| CG$HP_HFILE | FORM.KEY-HELP, VSSL_BL_ITEMS.KEY-HELP | FORM.KEY-HELP, VSSL_BL_ITEMS.KEY-HELP |
| CG$HP_HPATH | FORM.KEY-HELP, VSSL_BL_ITEMS.KEY-HELP | FORM.PRE-FORM |
| EXIT | TOOLBAR.EXIT.WHEN-BUTTON-PRESSED | – |
| ITEM_SEQ | VSSL_BL_ITEMS.ITEM_SEQ.KEY-LISTVAL, VSSL_BL_ITEMS.PRE-QUERY, VSSL_BL_ITEMS.VARIANCE_STA_CD.WHEN-NEW-ITEM-INSTANCE | FORM.WHEN-NEW-FORM-INSTANCE, VSSL_BL_ITEMS.ITEM_SEQ.KEY-LISTVAL, VSSL_BL_ITEMS.ITEM_SEQ.WHEN-VALIDATE-ITEM, VSSL_BL_ITEMS.PRE-QUERY, VSSL_BL_ITEMS.VARIANCE_STA_CD.WHEN-NEW-ITEM-INSTANCE |
| SYSTEM_OBJ | PU EXECUTE_FUNCTION | PU EXECUTE_FUNCTION (DEFAULT_VALUE) |

### 12.2 :SYSTEM variables (10)

| Variable | Used in |
|---|---|
| CURRENT_FORM | TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED |
| CURSOR_BLOCK | VSSL_BL_ITEMS.ACTL_QTY.KEY-LISTVAL, VSSL_BL_ITEMS.ACTL_WGT.KEY-LISTVAL, VSSL_BL_ITEMS.BL_PNLTY_STA.KEY-LISTVAL, VSSL_BL_ITEMS.BL_SEQ.KEY-LISTVAL, VSSL_BL_ITEMS.CNTNR_SEQ.KEY-LISTVAL, VSSL_BL_ITEMS.GDS_TYPE_CD.KEY-LISTVAL … (+20) |
| CURSOR_ITEM | TITLE.SYSTEM_DATE.WHEN-VALIDATE-ITEM, VSSL_BL_ITEMS.ACTL_QTY.KEY-LISTVAL, VSSL_BL_ITEMS.ACTL_WGT.KEY-LISTVAL, VSSL_BL_ITEMS.BL_PNLTY_STA.KEY-LISTVAL, VSSL_BL_ITEMS.BL_SEQ.KEY-LISTVAL, VSSL_BL_ITEMS.CNTNR_SEQ.KEY-LISTVAL … (+22) |
| CURSOR_RECORD | VSSL_BL_ITEMS.ACTL_QTY.KEY-LISTVAL, VSSL_BL_ITEMS.ACTL_WGT.KEY-LISTVAL, VSSL_BL_ITEMS.BL_PNLTY_STA.KEY-LISTVAL, VSSL_BL_ITEMS.BL_SEQ.KEY-LISTVAL, VSSL_BL_ITEMS.CNTNR_SEQ.KEY-LISTVAL, VSSL_BL_ITEMS.GDS_TYPE_CD.KEY-LISTVAL … (+20) |
| CURSOR_VALUE | TITLE.SYSTEM_DATE.WHEN-VALIDATE-ITEM, VSSL_BL_ITEMS.MFST_DT.WHEN-VALIDATE-ITEM |
| FORM_STATUS | FORM.KEY-CLRFRM, TOOLBAR.SAVE.WHEN-BUTTON-PRESSED |
| MODE | TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED, VSSL_BL_ITEMS.ACTL_QTY.KEY-LISTVAL, VSSL_BL_ITEMS.ACTL_WGT.KEY-LISTVAL, VSSL_BL_ITEMS.BL_PNLTY_STA.KEY-LISTVAL, VSSL_BL_ITEMS.BL_SEQ.KEY-LISTVAL, VSSL_BL_ITEMS.CNTNR_SEQ.KEY-LISTVAL … (+21) |
| RECORD_STATUS | VSSL_BL_ITEMS.WHEN-NEW-RECORD-INSTANCE |
| TRIGGER_ITEM | TITLE.SYSTEM_DATE.WHEN-VALIDATE-ITEM, VSSL_BL_ITEMS.MFST_DT.WHEN-VALIDATE-ITEM |
| TRIGGER_RECORD | VSSL_BL_ITEMS.POST-QUERY |


## 13. Menu & Security

### 13.1 Menu and functions

| Property | Value |
|---|---|
| Menu module | `CIC_MENU`; no static menu entry names SPSS2410 (entries come from SC_SYSTEM_OBJECTS) |
| Callers | TMPLT EXECUTE_FUNCTION of another module with P_MFST_PORT_CD, P_MFST_TYPE, P_MFST_NBR, P_MFST_DT, P_BL_SEQ: SPSS2400 `OPEN_ITEMS_FRM` (penalty BL). In APEX: `SPSS2400.CALL_FUNCTION` → `page_url` of the page named `SPSS2410` with the page items P2410_MODULE_ID, P2410_P_MFST_PORT_CD … P2410_P_BL_SEQ (MFST_DT as Hijri text) |
| Functions (TMPLT / EXEC_FUNS) | none: `EXEC_FUNS` and `ADJ_FUNS` are `NULL`; the f345 drawer shows whatever SC_SYSTEM_OBJECTS lists for the module (P2410_MODULE_ID) |
| Security | no role / job check in the form; rights from the f345 page privileges |

## 14. Risk Assessment

| # | Risk | Location | Level | Reason | Proposed APEX approach |
|---|---|---|---|---|---|
| 1 | The record is chosen through `:GLOBAL.ITEM_SEQ` + CLEAR_BLOCK + EXECUTE_QUERY (PRE-QUERY copies the caller BL and the global into the criteria) | ITEM_SEQ.KEY-LISTVAL / WHEN-VALIDATE-ITEM, VARIANCE_STA_CD.WHEN-NEW-ITEM-INSTANCE, PRE-QUERY | Medium | Forms query mode / global | typed ITEM_SEQ → DA (FOS `ITEM_SEQ_WHEN_VALIDATE_ITEM`) → Submit EXECUTE_QUERY → `P0_PAGE_PK` = ROWID; LOV form = search page 241001 (link → P0_PAGE_PK) |
| 2 | ON-DELETE only clears the item values: Forms issues no DML, so "delete" changes nothing in the database | VSSL_BL_ITEMS.ON-DELETE | Medium | evident intent (clear the variance) vs. real behaviour | page 0 DELETE = KEY-DELREC check + UPDATE of the three variance columns to NULL (deviation D2, business confirmation) |
| 3 | ITEM_SEQ check `COUNT(*) < 0` can never fail | ITEM_SEQ.WHEN-VALIDATE-ITEM | Low | dead check; FRM-40301 follows instead | `ITEM_SEQ_VALIDATION` returns 18-219 when the item does not exist (D3) |
| 4 | Look-up misses show STR.DISPARBMSG 'ERROR' without stopping | POST-QUERY, WHEN-NEW-RECORD-INSTANCE | Low | non-blocking alert | the name item shows the message text (as SPSS2400 POST_QUERY) |
| 5 | Without the caller parameters the form has no BL (PRE-QUERY overwrites the criteria with NULL) | PRE-QUERY | Low | only usable from a caller | page shows an empty BL header; the search page lists nothing (D4) |

## 15. Open Questions / Missing Sources

| # | Open question / missing source | Status (2026-12-01) | Why it matters | Needed from |
|---|---|---|---|---|
| 1 | LOV form `LOV_VSSL_BL_ITEMS` | Converted from `forms/COMMON/lov_forms` as search page 241001 (selection link; the list-only dialog 9009 of SPSS2130 stays unchanged) | – | – |
| 2 | CIC_AMSG texts 18-167, 18-219 … 18-233 | read at run time by `FORMS_APX.ARABIC_MESSAGE` (table of the CIC_AMSG library) | messages | – |
| 3 | ON-DELETE intent (D2) | implemented as "clear the variance" | data | business |
| 4 | NIB library frame triggers | not converted (frame behaviour = f345 shell) | – | – |
