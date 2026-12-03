# SPSS4130 – Inventory & Migration Risk Assessment

- **Form:** SPSS4130 (window «بسم الله الرحمن الرحيم»): containers and items of a bonded-area storage request whose goods come from inside the Kingdom / another customs. The header `BA_STRG_REQS` (single record; Update / Delete Allowed = false and every item Insert Allowed = false – a **query-only selector**), and on the tab canvas `CG$M_TAB_1` the detail blocks `BA_STRG_CNTNRS` (tab «الحاويات بالطلب», **insert / delete**) and `BA_STRG_REQ_ITEMS` (tab «أصناف الطلب», **insert / update / delete**). Opened by SPSS4120 function `OPEN_IN_ITEMS` with `P_PORT_CD` / `P_REQ_NBR` / `P_REQ_DT`.
- **Source:** `forms/SPSS/SPSS4130_fmb.xml` (frmf2xml output, 381 KB)
- **Target:** Oracle APEX 21.2 on Oracle Database 12.1.0.2, application **203530** (SPSS, built from f345), CLAUDE.md §4b, §4c

## 1. Summary

**Complexity: MEDIUM** · **business logic: MEDIUM** (two editable detail blocks, item checks, sequences, activity log) · **Effort ESTIMATE: 1.5 developer-days** (converted 2026-12-02, not compiled / imported)

### 1.1 Counts

| Object | Count | Notes |
|---|---|---|
| Blocks | 8 | 3 base-table: `BA_STRG_REQS` (header, query only), `BA_STRG_CNTNRS` (i:d), `BA_STRG_REQ_ITEMS` (i:u:d); `CG$CTRL` + OLB frame TITLE, EDI_MSG, LSIDE, TOOLBAR |
| Items | 140 | BA_STRG_REQS 14, BA_STRG_CNTNRS 15, BA_STRG_REQ_ITEMS 28, CG$CTRL 3, frame 80 |
| Triggers | 294 (129 with code) | Form 34 · Block 25 · Item 235; most are OLB frame / NIB / Designer KEY-LISTVAL guards |
| Trigger PL/SQL lines | 3,655 total / 2,750 active | business ≈ 250 active lines (item checks, PRE-INSERT sequences, activity, MARK_REQ rule) |
| Program units | 50 | 1,437 total / 973 active; business: `CGFK$*` look-ups, `CGTE$CHECK_CONSTRAINT_VIO`; `EXEC_FUNS` / `ADJ_FUNS` NULL; `GET_NEXT_*_SEQ`, `INIT_REQ_REC` never called |
| Relations | 0 | master-detail by Designer block synchronisation (`CGBS$`, joins in the block comments: PORT_CD / STRG_REQ_NBR / STRG_REQ_DT) |
| LOVs / record groups | 5 / 6 | container types, goods types, package types, containers of the request, ISN type (hidden) |
| Canvases / Windows | 6 / 1 | CG$PAGE_1 (header) + tab canvas CG$M_TAB_1 (2 tab pages) + OLB frame canvases |
| Module parameters | 24 | frame parameters + caller parameters `P_PORT_CD`, `P_REQ_NBR`, `P_REQ_DT` |
| Alerts / visual attributes | 10 / 51 | OLB alerts |
| Attached libraries | 17 | CIC_LIB, CIC_AMSG, NIB frame … |

### 1.2 Complexity rubric

| Metric | Value | Category |
|---|---|---|
| Data blocks | 3 base-table | Medium |
| Triggers | 129 with code, ≈ 20 business | Medium |
| Lines of PL/SQL | ≈ 250 business lines | Low |
| Master–detail | 1 level, 2 details on tabs | Medium |
| Called forms / libraries | LOV forms LOV_BA_STRG_REQS, LOV_BA_STRG_ITEMS, LOV_CNTNR_TYPES | Low |
| Special features | caller parameters, Hijri date in the key, decimal weights, activity log, query-only by status | Medium |

## 2. Module header

| Property | Value |
|---|---|
| Form name | SPSS4130 |
| Title | SPSS4130 |
| First navigation block | BA_STRG_REQS |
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
  SPSS4130

MODIFIED
  APPDEV248       16/06/26  11:28 created by Form Generator for
                                  Form Builder Version 6.0.3.11.0

Repository APPLICATION SYSTEM
  SEA&DRY_SHPMT Version 1

PURPOSE
  To support Functions: SPSS4120

MODULE DESCRIPTION
.

*************************************************************************
* Warning: This Module is developed from Function SPSS4120
* which only has some of its Entities directly implemented as
* Tables accessible to this user.
* This suggests that part of the Module may be a manual process
*************************************************************************


MODULE NOTES
Developed by Application Design Transformer from Function SPSS4120
Candidate Module because it is an elementary Function
Identified as a screen because response required is immediate
.
.



TABLE USAGES
  BASE   BA_STRG_REQS                  SEL INS
  BASE   BA_STRG_CNTNRS                SEL INS     DEL
  BASE   BA_STRG_REQ_ITEMS             SEL INS UPD DEL

REFERENTIAL INTEGRITY RULES
Block BA_STRG_CNTNRS
  Deletion of BA_STRG_CNTNRS prevented if BA_STRG_REQ_ITEMS records exist
  Foreign key(s): SRI_BSC_FK
Block BA_STRG_REQ_ITEMS
  Deletion of BA_STRG_REQ_ITEMS prevented if BA_OUT_ITEMS records exist
  Foreign key(s): OTI_SRI_FK
  Deletion of BA_STRG_REQ_ITEMS prevented if BA_RPKG_RSLTD_ITEMS records exist
  Foreign key(s): RRI_SRI_FK

WARNINGS - 16/06/26  11:28
  01362: Popup list has too many values; 7 valid values (maximum is
         5)
  01001: No PL/SQL block text for button item
         BA_STRG_REQS.REQ_NBR_LOV_BUT; Button has no functionality.
  01474: Combo-box list style invalid
  01280: display length = 6, item length = 5;
  01001: No PL/SQL block text for button item
         BA_STRG_CNTNRS.STRD_CNT_LOV_BUT; Button has no
         functionality.
  01280: display length = 6, item length = 5;
  01001: No PL/SQL block text for button item
         BA_STRG_REQ_ITEMS.STRD_ITEM_LOV_BUT; Button has no
         functionality.
  01280: display length = 46, item length = 22;
  01280: display length = 5, item length = 2;
  01139: No validation generated on partially specified foreign key
         BA_STRG_CNTNRS.BSC_VC_FK
  01139: No validation generated on partially specified foreign key
         BA_STRG_REQ_ITEMS.SRI_VBI_FK
  01139: No validation generated on partially specified foreign key
         BA_STRG_REQ_ITEMS.SRI_CHNG_BSC_FK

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
| BA_STRG_REQS | BA_STRG_REQS | same as query source (default) | base-table | default/OLB | 4 | – | – | default/OLB | false | false | default/OLB | CG$PAGE_1 | cic_olb.olb:CGSO$BLOCK_NAV_NXT_BLK |
| BA_STRG_CNTNRS | BA_STRG_CNTNRS | same as query source (default) | base-table | default/OLB | 4 | – | ORDER BY STRD_CNTNR_SEQ | default/OLB | false | default/OLB | default/OLB | CG$M_TAB_1 | cic_olb.olb:CGSO$BLOCK |
| BA_STRG_REQ_ITEMS | BA_STRG_REQ_ITEMS | same as query source (default) | base-table | default/OLB | 4 | – | ORDER BY STRD_ITEM_SEQ | default/OLB | default/OLB | default/OLB | default/OLB | CG$M_TAB_1 | cic_olb.olb:CGSO$BLOCK |
| CG$CTRL | – | – | control (non-DB) | default/OLB | default/OLB | – | – | default/OLB | default/OLB | default/OLB | default/OLB | – | cic_olb.olb:CGSO$BLOCK_CT |

Block `BA_STRG_REQS` comment (decoded):

```text
*******************************************************************

BLOCK NAME
  BA_STRG_REQS

TABLE COMMENT


TABLE USAGE COMMENT
  Autogenerated by App Des Transformer.

TABLE USAGES
  BASE   BA_STRG_REQS                  SEL INS
  ...    PORT_CD
  ...    REQ_STA_CD                                NUL
  ...    STRG_REQ_NBR                      INS     NUL
  ...    STRG_REQ_DT
  ...    OWNER_NAME
  ...    GOODS_ORIGIN_CD
  ...    STRG_DIRECTION_CD
  ...    STRG_REQ_RMRKS                            NUL
  ...    TOT_CNTNRS_QTY                SEL INS UPD
  ...    DCLTN_STATS_ISN               SEL INS     NUL
  ...    ISN_TYPE                          INS     NUL

TUI DESCRIPTION


*******************************************************************
```

Block `BA_STRG_CNTNRS` comment (decoded):

```text
CG$LAYOUT_NEW_TAB_PAGE
*******************************************************************

BLOCK NAME
  BA_STRG_CNTNRS

TABLE COMMENT


TABLE USAGE COMMENT
  Autogenerated by App Des Transformer.

TABLE USAGES
  BASE   BA_STRG_CNTNRS                SEL INS     DEL
  ...    STRD_CNTNR_SEQ                SEL INS     NUL
  ...    CNTNR_MRK                     SEL INS
  ...    CNTNR_TYPE_CD                 SEL INS
  ...    ACTL_TARE_WGT                 SEL INS
  ...    GDS_WGT                       SEL INS
  ...    SEAL_NBR                      SEL INS     NUL
  ...    CNTNR_RMRKS                   SEL INS     NUL
  ...    TRNFRD_SHPMT_SEQ              SEL INS     NUL
  ...    TRNFR_SRCE_SAUDI_PORT_CD      SEL INS     NUL
  ...    STRG_REQ_NBR                  SEL INS
  ...    STRG_REQ_DT                   SEL INS
  ...    PORT_CD                       SEL INS

JOIN CONDITION
  BA_STRG_CNTNRS.STRG_REQ_NBR = BA_STRG_REQS.STRG_REQ_NBR
  BA_STRG_CNTNRS.STRG_REQ_DT = BA_STRG_REQS.STRG_REQ_DT
  BA_STRG_CNTNRS.PORT_CD = BA_STRG_REQS.PORT_CD

TUI DESCRIPTION


*******************************************************************
```

Block `BA_STRG_REQ_ITEMS` comment (decoded):

```text
CG$LAYOUT_NEW_TAB_PAGE
*******************************************************************

BLOCK NAME
  BA_STRG_REQ_ITEMS

TABLE COMMENT


TABLE USAGE COMMENT
  Autogenerated by App Des Transformer.

TABLE USAGES
  BASE   BA_STRG_REQ_ITEMS             SEL INS UPD DEL
  ...    STRD_ITEM_SEQ                 SEL INS     NUL
  ...    GDS_TYPE_CD                   SEL INS UPD
  ...    TRNFR_SRCE_SAUDI_PORT_CD      SEL INS UPD NUL
  ...    GDS_DESC                      SEL INS UPD
  ...    ITEM_MARK                     SEL INS UPD NUL
  ...    PKG_TYPE_CD                   SEL INS UPD
  ...    ACTL_QTY                      SEL INS UPD
  ...    ACTL_WGT                      SEL INS UPD
  ...    STRD_CNTNR_SEQ                SEL INS UPD NUL
  ...    TRNFRD_SHPMT_SEQ              SEL INS UPD NUL
  ...    PKGS_WGT_BALC                 SEL INS
  ...    STRG_REQ_NBR                  SEL INS
  ...    STRG_REQ_DT                   SEL INS
  ...    PORT_CD                       SEL INS
  ...    REPKG_REQ_DT                  SEL
  ...    REPKG_REQ_NBR                 SEL INS UPD NUL
  ...    ITEM_RMRKS                    SEL INS UPD NUL
  ...    PKGS_QTY_BALC                 SEL INS

JOIN CONDITION
  BA_STRG_REQ_ITEMS.STRG_REQ_NBR = BA_STRG_REQS.STRG_REQ_NBR
  BA_STRG_REQ_ITEMS.STRG_REQ_DT = BA_STRG_REQS.STRG_REQ_DT
  BA_STRG_REQ_ITEMS.PORT_CD = BA_STRG_REQS.PORT_CD

TUI DESCRIPTION


*******************************************************************
```

Block `CG$CTRL` comment (decoded):

```text
*******************************************************************

BLOCK NAME
  CG$CTRL

control block generated by Form Generator to hold items used to
display content canvas and block header information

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

### 4.5 Block `BA_STRG_REQS` (14 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | PORT_CD | – | CGSO$CHAR_ARB | Number | 4 | PORT_CD | – | true | – | – | – | CG$PAGE_1 | – | false/false/false | جمــــرك التسجيــل | – | جمرك التسجيل |
| 2 | L_SDP_PORT_NAME | – | CGSO$CHAR_ARB_DO | – | 40 | – | false | false | – | – | – | CG$PAGE_1 | – | – | – | – | اسم الميناء |
| 3 | REQ_STA_CD | – | CGSO$POP_DO | Number | 2 | REQ_STA_CD | – | – | – | 1 | – | CG$PAGE_1 | – | ·/·/false | حــــالــــة الـطـلــب | – | 1=مرحلة تعبئة البيانات بمنطقة الأيداع; 2=معروض على الجمرك للمراجعة; 3=مرفوض و معاد لموظف الأيداع للتعديل; 4=مقبول  و منتهى; 5=تصحيح بيانات سبق قبولها بالجمرك; 6=مربوط على اذن تسليم |
| 4 | STRG_REQ_NBR | – | CGSO$CHAR_ARB | Number | 7 | STRG_REQ_NBR | – | – | – | – | – | CG$PAGE_1 | – | ·/false/false | رقـم طلب التخزيــن | – | رقم طلب التخزين |
| 5 | REQ_NBR_LOV_BUT | – | CGSO$LOV_BUT | – | 2 | – | false | – | – | – | – | – | false | false/false/false | – | – | – |
| 6 | STRG_REQ_DT | – | CGSO$HDATE_ARB_DO | – | – | STRG_REQ_DT | – | false | – | – | – | CG$PAGE_1 | – | false/false/false | بتاريـــخ | – | تاريخ الطلب |
| 7 | OWNER_NAME | – | CGSO$CHAR_ARB_DO | – | 200 | OWNER_NAME | – | false | – | – | – | CG$PAGE_1 | – | – | اســـــم الـمـــــالـك | – | اسم المالك |
| 8 | GOODS_ORIGIN_CD | – | CGSO$POP_DO | Number | 2 | GOODS_ORIGIN_CD | – | false | – | 1 | – | CG$PAGE_1 | – | ·/·/false | جهة ورود البضاعة | – | 1=الساحة الجمركية; 2=داخل المملكة; 3=من خارج المملكة عن طريق جمرك آخر |
| 9 | STRG_DIRECTION_CD | – | CGSO$COMBO_DO | Number | 2 | STRG_DIRECTION_CD | – | false | – | 1 | – | CG$PAGE_1 | – | ·/·/false | الغرض من الايــداع | – | 1=ترسيم-الأستيراد; 2=اعادة التصدير; 3=التصدير; 4=المسافنة; 5=الدخول المؤقت; 6=الترانزيت |
| 10 | STRG_REQ_RMRKS | – | CGSO$CHAR_ARB_DO | – | 200 | STRG_REQ_RMRKS | – | – | – | – | – | CG$PAGE_1 | – | – | مـلاحظـــــــــــــات | – | ملاحظات |
| 11 | TOT_CNTNRS_QTY | – | CGSO$NUMBER_MD | – | 5 | TOT_CNTNRS_QTY | – | false | – | 0 | – | – | false | false/false/false | اجمالي عدد  الحاويات بالطلب | – | اجمالي عدد  الحاويات بالطلب |
| 12 | DCLTN_STATS_ISN | – | CGSO$NUMBER | – | 11 | DCLTN_STATS_ISN | – | – | – | – | – | – | false | false/false/false | Dcltn Stats Isn | – | – |
| 13 | ISN_TYPE | – | CGSO$NUMBER | – | 2 | ISN_TYPE | – | – | CGDV$BA_STRG_REQS_ISN_TYPE | – | – | – | false | false/false/false | Isn Type | – | - list of values available |
| 14 | ISN_TYPE2 | – | CGSO$LOV_BUT | – | – | – | – | – | – | – | – | – | – | – | – | – | – |

### 4.6 Block `BA_STRG_CNTNRS` (15 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | STRD_CNTNR_SEQ | – | CGSO$NUMBER | – | 5 | STRD_CNTNR_SEQ | – | – | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | ·/false/· | مسلسل الحاوية بالطلب | – | مسلسل الحاوية |
| 2 | STRD_CNT_LOV_BUT | – | CGSO$LOV_BUT | – | 2 | – | false | – | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | – | – | – | – |
| 3 | STRD_CNTNR_MRK | – | CGSO$CHAR_CNTNR_MRK | – | 25 | CNTNR_MRK | – | true | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | ·/false/· | الـعـلامــــة المميــــــزة | – | علامة الحاوية |
| 4 | STRD_CNTNR_TYPE_CD | – | CGSO$NUMBER_MD | – | 3 | CNTNR_TYPE_CD | – | – | CGFK$BA_STRG_CNTNRS_STRD_CNTNR | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | ·/false/· | نـــوع الحــــــاويـــــــة | – | رمز نوع الحاوية - list of values available |
| 5 | STRD_CNTNR_TYPE_CD2 | – | CGSO$LOV_BUT | – | – | – | – | – | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | – | – | – | – |
| 6 | STRD_CNTNR_TYPE | – | CGSO$CHAR_ARB_DO | – | 40 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | ·/·/true | – | – | نوع الحاوية |
| 7 | STRD_CNTNR_TARE_WGT | – | CGSO$NUMBER_MD | – | 18 | ACTL_TARE_WGT | – | – | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | ·/false/· | وزن الحــــاويـة فــارغ | – | وزن فارغة الحاوية |
| 8 | STRD_CNTNR_GDS_WGT | – | CGSO$NUMBER_MD | – | 18 | GDS_WGT | – | – | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | ·/false/· | وزن البضاعة | – | وزن البضاعة |
| 9 | STRD_SEAL_NBR | – | CGSO$CHAR | – | 20 | SEAL_NBR | – | – | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | ·/false/· | رقـــــم الـرصـــــــــاص | – | رقم رصاص الحاوية |
| 10 | STRD_CNTNR_RMRKS | – | CGSO$CHAR | – | 200 | CNTNR_RMRKS | – | – | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | ·/false/· | ملاحظـــــــات التخزيـن | – | ملاحظات |
| 11 | TRNFRD_SHPMT_SEQ | – | CGSO$NUMBER | – | 4 | TRNFRD_SHPMT_SEQ | – | – | – | – | – | – | false | false/false/false | Trnfrd Shpmt Seq | – | – |
| 12 | TRNFR_SRCE_SAUDI_PORT_CD | – | CGSO$NUMBER | – | 4 | TRNFR_SRCE_SAUDI_PORT_CD | – | – | – | – | – | – | false | false/false/false | Trnfr Srce Saudi Port Cd | – | – |
| 13 | STRG_REQ_NBR | – | CGSO$NUMBER_MD | – | 7 | STRG_REQ_NBR | – | false | – | – | – | – | false | false/false/false | رقم طلب التخزين | BA_STRG_REQS.STRG_REQ_NBR | رقم طلب التخزين |
| 14 | STRG_REQ_DT | – | CGSO$DATE_MD | – | – | STRG_REQ_DT | – | false | – | – | – | – | false | false/false/false | تاريخ الطلب | BA_STRG_REQS.STRG_REQ_DT | تاريخ الطلب |
| 15 | PORT_CD | – | CGSO$NUMBER_MD | – | 4 | PORT_CD | – | false | – | – | – | – | false | false/false/false | رمز جمرك التسجيل | BA_STRG_REQS.PORT_CD | رمز جمرك التسجيل |

### 4.7 Block `BA_STRG_REQ_ITEMS` (28 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | STRD_ITEM_SEQ | – | CGSO$NUMBER | – | 5 | STRD_ITEM_SEQ | – | – | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | ·/false/· | المسلسل بالطلب | – | مسلسل الصنف بطلب التخزين |
| 2 | STRD_ITEM_LOV_BUT | – | CGSO$LOV_BUT | – | 2 | – | false | – | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | – | – | – | – |
| 3 | GDS_TYPE_CD | – | CGSO$NUMBER_MD | – | 3 | GDS_TYPE_CD | – | – | CGFK$BA_STRG_REQ_ITEMS_GDS_TYP | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | – | نوع البضاعة | – | رمز نوع البضاعة - list of values available |
| 4 | GDS_TYPE_CD2 | – | CGSO$LOV_BUT | – | – | – | – | – | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | – | – | – | – |
| 5 | STRG_GDS_TYPE_DESC | – | CGSO$CHAR_ARB_DO | – | 60 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | ·/·/true | – | – | نوع البضاعة |
| 6 | TRNFR_SRCE_SAUDI_PORT_CD | – | CGSO$NUMBER | – | 4 | TRNFR_SRCE_SAUDI_PORT_CD | – | – | – | – | – | – | false | false/false/false | جمرك التحويل | – | – |
| 7 | GDS_DESC | – | CGSO$CHAR_MD | – | 200 | GDS_DESC | – | – | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | – | وصــف الصنـــف | – | وصف الصنف |
| 8 | STRD_ITEM_MARK | – | CGSO$CHAR_EN | – | 22 | ITEM_MARK | – | – | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | – | عـلامـة / شـاسيه | – | العلامة المميزة |
| 9 | PKG_TYPE_CD | – | CGSO$NUMBER_MD | – | 4 | PKG_TYPE_CD | – | – | CGFK$BA_STRG_REQ_ITEMS_PKG_TYP | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | – | نـــــــوع الطـــرد | – | رمز نوع الطرد - list of values available |
| 10 | PKG_TYPE_CD2 | – | CGSO$LOV_BUT | – | – | – | – | – | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | – | – | – | – |
| 11 | STRG_PKG_TYPE_DESC | – | CGSO$CHAR_ARB_DO | – | 60 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | ·/·/true | – | – | مسمي نوع الطرد |
| 12 | ACTL_QTY | – | CGSO$NUMBER_MD | – | 18 | ACTL_QTY | – | – | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | – | الكــمـيـــــــــــــة | – | الكمية الفعلية بعد المعاينة بالمنطقة |
| 13 | ACTL_WGT | – | CGSO$NUMBER_MD | – | 18 | ACTL_WGT | – | – | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | – | الوزن | – | الوزن الفعلي بعد المعاينة بالمنطقة |
| 14 | STRD_CNTNR_SEQ | – | CGSO$NUMBER | – | 5 | STRD_CNTNR_SEQ | – | – | CGFK$BA_STRG_REQ_ITEMS_STRD_CN | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | – | الحـاوية بالتخزين | – | مسلسل الحاوية - list of values available |
| 15 | STRD_CNTNR_SEQ2 | – | CGSO$LOV_BUT | – | – | – | – | – | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | – | – | – | – |
| 16 | L_BSC_CNTNR_MRK | – | CGSO$CHAR_CNTNR_MRK | – | 25 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | false/false/· | – | – | علامة الحاوية |
| 17 | TRNFRD_SHPMT_SEQ | – | CGSO$NUMBER | – | 4 | TRNFRD_SHPMT_SEQ | – | – | – | – | – | – | false | false/false/false | مسلسل ارسالية محولة | – | – |
| 18 | L_SGT_MARK_REQ | – | CGSO$CHECK_BOX_MD | Number | 2 | – | false | false | – | 0 | – | – | false | false/false/false | مطلوب رقم شاسيه؟ | – | checked=1 unchecked=0 |
| 19 | L_SGT_GDS_TYPE_STAT | – | CGSO$NUMBER_MD | – | 2 | – | false | false | – | 1 | – | – | false | false/false/false | حالة فاعلية النوع | – | حالة فاعلية النوع |
| 20 | L_PT_PKG_TYPE_STATUS | – | CGSO$NUMBER_MD | – | 2 | – | false | false | – | 1 | – | – | false | false/false/false | الحالة | – | حالة سجل - نشط أو غير نشط |
| 21 | PKGS_WGT_BALC | – | CGSO$NUMBER_MD | – | 18 | PKGS_WGT_BALC | – | false | – | – | – | – | false | false/false/false | الوزن المتبقي كرصيد | – | الوزن المتبقي كرصيد |
| 22 | STRG_REQ_NBR | – | CGSO$NUMBER_MD | – | 7 | STRG_REQ_NBR | – | false | – | – | – | – | false | false/false/false | رقم طلب التخزين | BA_STRG_REQS.STRG_REQ_NBR | رقم طلب التخزين |
| 23 | STRG_REQ_DT | – | CGSO$DATE_MD | – | – | STRG_REQ_DT | – | false | – | – | – | – | false | false/false/false | تاريخ الطلب | BA_STRG_REQS.STRG_REQ_DT | تاريخ الطلب |
| 24 | PORT_CD | – | CGSO$NUMBER_MD | – | 4 | PORT_CD | – | false | – | – | – | – | false | false/false/false | رمز جمرك التسجيل | BA_STRG_REQS.PORT_CD | رمز جمرك التسجيل |
| 25 | REPKG_REQ_DT | – | CGSO$DATE_MD | – | – | REPKG_REQ_DT | – | false | – | – | – | – | false | false/false/false | تاريخ الطلب | – | تاريخ الطلب |
| 26 | REPKG_REQ_NBR | – | CGSO$NUMBER | – | 7 | REPKG_REQ_NBR | – | – | – | – | – | – | false | false/false/false | رقم طلب اعادة التغليف | – | رقم طلب اعادة التغليف |
| 27 | STRD_ITEM_RMRKS | – | CGSO$CHAR | – | 200 | ITEM_RMRKS | – | – | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | – | ملاحظات التخزين | – | ملاحظات |
| 28 | PKGS_QTY_BALC | – | CGSO$NUMBER_MD | – | 18 | PKGS_QTY_BALC | – | false | – | – | – | – | false | false/false/false | رصيد كمية الصنف | – | رصيد كمية الصنف |

### 4.8 Block `CG$CTRL` (3 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | CG$PAGE_1_LIST | – | CGSO$DEFAULT_ITEM_CT | – | 2000 | – | – | – | – | – | – | – | false | – | – | – | – |
| 2 | CG$WINDOWCGSO$WINDOW_1_PAGE | – | CGSO$DEFAULT_ITEM_CT | – | – | – | – | – | – | – | – | – | false | – | – | – | – |
| 3 | CG$LAST_CANVAS | – | CGSO$DEFAULT_ITEM_CT | – | – | – | – | – | – | – | – | – | false | – | – | – | – |


## 5. Relations (master–detail)

**None.** The XML contains 0 `<Relation>` elements. Base-table block(s): `BA_STRG_REQS`, `BA_STRG_CNTNRS`, `BA_STRG_REQ_ITEMS`; the other 5 are control blocks.

## 6. Triggers


### 6.0 Trigger index

| # | Level | Owner | Trigger | Lines (total / active) | Exec. hierarchy | Source | Program units called |
|---|---|---|---|---|---|---|---|
| 1 | Form | FORM | KEY-EDIT | 21 / 1 | default (Override) | XML | – |
| 2 | Form | FORM | KEY-DUPREC | 10 / 1 | default (Override) | XML | – |
| 3 | Form | FORM | PRE-FORM | 40 / 13 | default (Override) | XML | INIT_FORM |
| 4 | Form | FORM | WHEN-NEW-FORM-INSTANCE | 149 / 15 | default (Override) | XML | CG$WHEN_NEW_FORM_INSTANCE |
| 5 | Form | FORM | WHEN-WINDOW-ACTIVATED | 29 / 1 | default (Override) | XML | – |
| 6 | Form | FORM | KEY-ENTQRY | 49 / 4 | default (Override) | XML | – |
| 7 | Form | FORM | ON-ERROR | 39 / 1 | default (Override) | XML | – |
| 8 | Form | FORM | ON-MESSAGE | 34 / 1 | default (Override) | XML | – |
| 9 | Form | FORM | KEY-CLRBLK | 22 / 4 | default (Override) | XML | – |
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
| 22 | Form | FORM | KEY-EXEQRY | 17 / 4 | default (Override) | XML | – |
| 23 | Form | FORM | KEY-F9 | 26 / 23 | default (Override) | XML | ADJ_FUNS |
| 24 | Form | FORM | WHEN-TIMER-EXPIRED | 48 / 1 | default (Override) | XML | – |
| 25 | Form | FORM | KEY-HELP | 18 / 16 | default (Override) | XML | – |
| 26 | Form | FORM | WHEN-NEW-BLOCK-INSTANCE | 33 / 22 | default (Override) | XML | CGLY$CANVAS_MANAGEMENT, CGLY$GET_RELATED_CANVASES |
| 27 | Form | FORM | ON-CLEAR-DETAILS | 10 / 8 | default (Override) | XML | – |
| 28 | Form | FORM | ON-POPULATE-DETAILS | 5 / 3 | default (Override) | XML | – |
| 29 | Form | FORM | KEY-CQUERY | 9 / 7 | default (Override) | XML | – |
| 30 | Form | FORM | KEY-CLRREC | 11 / 9 | default (Override) | XML | – |
| 31 | Form | FORM | KEY-NXTKEY | 6 / 4 | default (Override) | XML | – |
| 32 | Form | FORM | KEY-MENU | 8 / 3 | default (Override) | XML | CGBS$TOGGLE |
| 33 | Form | FORM | KEY-CLRFRM | 19 / 14 | default (Override) | XML | CG$WHEN_NEW_FORM_INSTANCE |
| 34 | Form | FORM | WHEN-TAB-PAGE-CHANGED | 8 / 6 | default (Override) | XML | – |
| 35 | Item | TITLE.CGSO$CHAR_ARB_ED | KEY-LISTVAL | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 36 | Item | TITLE.CGSO$CHAR_ARB_DO_ENB_Y | KEY-LISTVAL | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 37 | Item | TITLE.CGSO$CHAR_ARB_MLINE | KEY-LISTVAL | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 38 | Item | TITLE.CGSO$CHAR_ARB | KEY-LISTVAL | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 39 | Item | TITLE.CGSO$CHAR_ARB_DO | KEY-LISTVAL | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 40 | Item | TITLE.SYSTEM_DATE | WHEN-VALIDATE-ITEM | 13 / 12 | default (Override) | XML | – |
| 41 | Item | EDI_MSG.EDI_MSG_LOVE_BUT | WHEN-BUTTON-PRESSED | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 42 | Item | LSIDE.FN1 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 43 | Item | LSIDE.FN1 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 44 | Item | LSIDE.FN1 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 45 | Item | LSIDE.FN50 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 46 | Item | LSIDE.FN50 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 47 | Item | LSIDE.FN50 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 48 | Item | LSIDE.FN2 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 49 | Item | LSIDE.FN2 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 50 | Item | LSIDE.FN2 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 51 | Item | LSIDE.FN49 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 52 | Item | LSIDE.FN49 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 53 | Item | LSIDE.FN49 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 54 | Item | LSIDE.FN3 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 55 | Item | LSIDE.FN3 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 56 | Item | LSIDE.FN3 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 57 | Item | LSIDE.FN48 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 58 | Item | LSIDE.FN48 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 59 | Item | LSIDE.FN48 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 60 | Item | LSIDE.FN4 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 61 | Item | LSIDE.FN4 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 62 | Item | LSIDE.FN4 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 63 | Item | LSIDE.FN47 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 64 | Item | LSIDE.FN47 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 65 | Item | LSIDE.FN47 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 66 | Item | LSIDE.FN5 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 67 | Item | LSIDE.FN5 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 68 | Item | LSIDE.FN5 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 69 | Item | LSIDE.FN46 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 70 | Item | LSIDE.FN46 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 71 | Item | LSIDE.FN46 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 72 | Item | LSIDE.FN6 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 73 | Item | LSIDE.FN6 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 74 | Item | LSIDE.FN6 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 75 | Item | LSIDE.FN45 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 76 | Item | LSIDE.FN45 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 77 | Item | LSIDE.FN45 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 78 | Item | LSIDE.FN7 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 79 | Item | LSIDE.FN7 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 80 | Item | LSIDE.FN7 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 81 | Item | LSIDE.FN44 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 82 | Item | LSIDE.FN44 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 83 | Item | LSIDE.FN44 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 84 | Item | LSIDE.FN8 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 85 | Item | LSIDE.FN8 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 86 | Item | LSIDE.FN8 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 87 | Item | LSIDE.FN43 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 88 | Item | LSIDE.FN43 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 89 | Item | LSIDE.FN43 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 90 | Item | LSIDE.FN9 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 91 | Item | LSIDE.FN9 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 92 | Item | LSIDE.FN9 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 93 | Item | LSIDE.FN42 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 94 | Item | LSIDE.FN42 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 95 | Item | LSIDE.FN42 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 96 | Item | LSIDE.FN10 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 97 | Item | LSIDE.FN10 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 98 | Item | LSIDE.FN10 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 99 | Item | LSIDE.FN41 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 100 | Item | LSIDE.FN41 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 101 | Item | LSIDE.FN41 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 102 | Item | LSIDE.FN11 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 103 | Item | LSIDE.FN11 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 104 | Item | LSIDE.FN11 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 105 | Item | LSIDE.FN40 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 106 | Item | LSIDE.FN40 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 107 | Item | LSIDE.FN40 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 108 | Item | LSIDE.FN12 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 109 | Item | LSIDE.FN12 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 110 | Item | LSIDE.FN12 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 111 | Item | LSIDE.FN39 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 112 | Item | LSIDE.FN39 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 113 | Item | LSIDE.FN39 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 114 | Item | LSIDE.FN13 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 115 | Item | LSIDE.FN13 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 116 | Item | LSIDE.FN13 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 117 | Item | LSIDE.FN38 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 118 | Item | LSIDE.FN38 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 119 | Item | LSIDE.FN38 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 120 | Item | LSIDE.FN14 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 121 | Item | LSIDE.FN14 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 122 | Item | LSIDE.FN14 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 123 | Item | LSIDE.FN37 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 124 | Item | LSIDE.FN37 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 125 | Item | LSIDE.FN37 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 126 | Item | LSIDE.FN15 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 127 | Item | LSIDE.FN15 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 128 | Item | LSIDE.FN15 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 129 | Item | LSIDE.FN36 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 130 | Item | LSIDE.FN36 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 131 | Item | LSIDE.FN36 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 132 | Item | LSIDE.FN16 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 133 | Item | LSIDE.FN16 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 134 | Item | LSIDE.FN16 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 135 | Item | LSIDE.FN17 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 136 | Item | LSIDE.FN17 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 137 | Item | LSIDE.FN17 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 138 | Item | LSIDE.FN34 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 139 | Item | LSIDE.FN34 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 140 | Item | LSIDE.FN34 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 141 | Item | LSIDE.FN35 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 142 | Item | LSIDE.FN35 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 143 | Item | LSIDE.FN35 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 144 | Item | LSIDE.FN18 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 145 | Item | LSIDE.FN18 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 146 | Item | LSIDE.FN18 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 147 | Item | LSIDE.FN33 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 148 | Item | LSIDE.FN33 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 149 | Item | LSIDE.FN33 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 150 | Item | LSIDE.FN19 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 151 | Item | LSIDE.FN19 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 152 | Item | LSIDE.FN19 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 153 | Item | LSIDE.FN32 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 154 | Item | LSIDE.FN32 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 155 | Item | LSIDE.FN32 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 156 | Item | LSIDE.FN20 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 157 | Item | LSIDE.FN20 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 158 | Item | LSIDE.FN20 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 159 | Item | LSIDE.FN31 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 160 | Item | LSIDE.FN31 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 161 | Item | LSIDE.FN31 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 162 | Item | LSIDE.FN21 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 163 | Item | LSIDE.FN21 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 164 | Item | LSIDE.FN21 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 165 | Item | LSIDE.FN30 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 166 | Item | LSIDE.FN30 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 167 | Item | LSIDE.FN30 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 168 | Item | LSIDE.FN22 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 169 | Item | LSIDE.FN22 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 170 | Item | LSIDE.FN22 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 171 | Item | LSIDE.FN29 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 172 | Item | LSIDE.FN29 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 173 | Item | LSIDE.FN29 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 174 | Item | LSIDE.FN23 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 175 | Item | LSIDE.FN23 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 176 | Item | LSIDE.FN23 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 177 | Item | LSIDE.FN28 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 178 | Item | LSIDE.FN28 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 179 | Item | LSIDE.FN28 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 180 | Item | LSIDE.FN24 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 181 | Item | LSIDE.FN24 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 182 | Item | LSIDE.FN24 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 183 | Item | LSIDE.FN27 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 184 | Item | LSIDE.FN27 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 185 | Item | LSIDE.FN27 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 186 | Item | LSIDE.FN25 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 187 | Item | LSIDE.FN25 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 188 | Item | LSIDE.FN25 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 189 | Item | LSIDE.FN26 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 190 | Item | LSIDE.FN26 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 191 | Item | LSIDE.FN26 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 192 | Block | TOOLBAR | KEY-DOWN | 3 / 3 | default (Override) | XML | – |
| 193 | Block | TOOLBAR | KEY-UP | 3 / 3 | default (Override) | XML | – |
| 194 | Block | TOOLBAR | KEY-NEXT-ITEM | 10 / 10 | default (Override) | XML | EXECUTE_FUNCTION |
| 195 | Item | TOOLBAR.SAVE | WHEN-BUTTON-PRESSED | 15 / 12 | default (Override) | XML | – |
| 196 | Item | TOOLBAR.CLEAR_ALL | WHEN-BUTTON-PRESSED | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 197 | Item | TOOLBAR.EXIT | WHEN-BUTTON-PRESSED | 19 / 15 | default (Override) | XML | – |
| 198 | Item | TOOLBAR.EXIT1 | WHEN-BUTTON-PRESSED | 42 / 38 | default (Override) | XML | – |
| 199 | Item | TOOLBAR.ENTER | WHEN-BUTTON-PRESSED | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 200 | Item | TOOLBAR.EXECUTE | WHEN-BUTTON-PRESSED | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 201 | Item | TOOLBAR.REMOVE | WHEN-BUTTON-PRESSED | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 202 | Item | TOOLBAR.LIST_VALUE | WHEN-BUTTON-PRESSED | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 203 | Item | TOOLBAR.HELP | WHEN-BUTTON-PRESSED | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 204 | Item | TOOLBAR.LAST_REC | WHEN-BUTTON-PRESSED | 1 / 1 | default (Override) | XML | – |
| 205 | Item | TOOLBAR.RE_ENTER_QUERY | WHEN-BUTTON-PRESSED | 6 / 6 | default (Override) | XML | – |
| 206 | Item | TOOLBAR.FIRST_REC | WHEN-BUTTON-PRESSED | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 207 | Item | TOOLBAR.PAGE_UP | WHEN-BUTTON-PRESSED | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 208 | Item | TOOLBAR.PAGE_DOWN | WHEN-BUTTON-PRESSED | 1 / 1 | default (Override) | XML | – |
| 209 | Item | TOOLBAR.FUN_BUT | WHEN-MOUSE-UP | 15 / 12 | default (Override) | XML | – |
| 210 | Item | TOOLBAR.FUN_BUT | WHEN-MOUSE-DOWN | 13 / 10 | default (Override) | XML | ADJ_FUNS |
| 211 | Block | BA_STRG_REQS | ON-ERROR | 84 / 64 | default (Override) | XML | CGTE$CHECK_CONSTRAINT_VIO |
| 212 | Block | BA_STRG_REQS | POST-QUERY | 17 / 15 | default (Override) | XML | CGFK$QRY_BA_STRG_REQS_BASR_SDP |
| 213 | Block | BA_STRG_REQS | KEY-HELP | 32 / 30 | default (Override) | XML | – |
| 214 | Block | BA_STRG_REQS | PRE-QUERY | 21 / 18 | default (Override) | XML | – |
| 215 | Block | BA_STRG_REQS | PRE-RECORD | 4 / 3 | default (Override) | XML | – |
| 216 | Block | BA_STRG_REQS | WHEN-CREATE-RECORD | 11 / 9 | default (Override) | XML | – |
| 217 | Item | BA_STRG_REQS.PORT_CD | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 218 | Item | BA_STRG_REQS.L_SDP_PORT_NAME | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 219 | Item | BA_STRG_REQS.STRG_REQ_NBR | KEY-LISTVAL | 74 / 65 | default (Override) | XML | – |
| 220 | Item | BA_STRG_REQS.STRG_REQ_NBR | KEY-NEXT-ITEM | 28 / 27 | default (Override) | XML | – |
| 221 | Item | BA_STRG_REQS.REQ_NBR_LOV_BUT | WHEN-BUTTON-PRESSED | 7 / 5 | default (Override) | XML | – |
| 222 | Item | BA_STRG_REQS.STRG_REQ_DT | WHEN-VALIDATE-ITEM | 14 / 12 | default (Override) | XML | – |
| 223 | Item | BA_STRG_REQS.STRG_REQ_DT | KEY-NEXT-ITEM | 12 / 12 | default (Override) | XML | ENABLE_REQ_NBR |
| 224 | Item | BA_STRG_REQS.OWNER_NAME | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 225 | Item | BA_STRG_REQS.GOODS_ORIGIN_CD | WHEN-VALIDATE-ITEM | 13 / 13 | default (Override) | XML | – |
| 226 | Item | BA_STRG_REQS.STRG_REQ_RMRKS | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 227 | Item | BA_STRG_REQS.TOT_CNTNRS_QTY | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 228 | Item | BA_STRG_REQS.DCLTN_STATS_ISN | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 229 | Item | BA_STRG_REQS.ISN_TYPE | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 230 | Item | BA_STRG_REQS.ISN_TYPE2 | WHEN-BUTTON-PRESSED | 6 / 4 | default (Override) | XML | – |
| 231 | Block | BA_STRG_CNTNRS | ON-ERROR | 111 / 88 | default (Override) | XML | CGTE$CHECK_CONSTRAINT_VIO |
| 232 | Block | BA_STRG_CNTNRS | POST-QUERY | 26 / 21 | default (Override) | XML | CG$SPSS4130_GLOBALS, CGFK$QRY_BA_STRG_CNTNRS_BSC_CT |
| 233 | Block | BA_STRG_CNTNRS | PRE-QUERY | 55 / 46 | default (Override) | XML | CG$SPSS4130_GLOBALS |
| 234 | Block | BA_STRG_CNTNRS | KEY-DELREC | 15 / 9 | default (Override) | XML | – |
| 235 | Block | BA_STRG_CNTNRS | KEY-HELP | 32 / 30 | default (Override) | XML | – |
| 236 | Block | BA_STRG_CNTNRS | PRE-INSERT | 9 / 9 | default (Override) | XML | – |
| 237 | Block | BA_STRG_CNTNRS | WHEN-NEW-RECORD-INSTANCE | 7 / 7 | default (Override) | XML | – |
| 238 | Item | BA_STRG_CNTNRS.STRD_CNTNR_SEQ | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 239 | Item | BA_STRG_CNTNRS.STRD_CNTNR_SEQ | WHEN-VALIDATE-ITEM | 20 / 18 | default (Override) | XML | CGUV$CHK_BSC_PK |
| 240 | Item | BA_STRG_CNTNRS.STRD_CNT_LOV_BUT | WHEN-BUTTON-PRESSED | 2 / 1 | default (Override) | XML | – |
| 241 | Item | BA_STRG_CNTNRS.STRD_CNTNR_MRK | WHEN-VALIDATE-ITEM | 41 / 36 | default (Override) | XML | – |
| 242 | Item | BA_STRG_CNTNRS.STRD_CNTNR_MRK | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 243 | Item | BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD | KEY-LISTVAL | 74 / 65 | default (Override) | XML | – |
| 244 | Item | BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD | WHEN-VALIDATE-ITEM | 40 / 34 | default (Override) | XML | CGFK$CHK_BA_STRG_CNTNRS_BSC_CT |
| 245 | Item | BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD2 | WHEN-BUTTON-PRESSED | 6 / 4 | default (Override) | XML | – |
| 246 | Item | BA_STRG_CNTNRS.STRD_CNTNR_TYPE | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 247 | Item | BA_STRG_CNTNRS.STRD_CNTNR_TARE_WGT | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 248 | Item | BA_STRG_CNTNRS.STRD_CNTNR_TARE_WGT | WHEN-VALIDATE-ITEM | 6 / 6 | default (Override) | XML | – |
| 249 | Item | BA_STRG_CNTNRS.STRD_CNTNR_GDS_WGT | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 250 | Item | BA_STRG_CNTNRS.STRD_CNTNR_GDS_WGT | WHEN-VALIDATE-ITEM | 28 / 21 | default (Override) | XML | – |
| 251 | Item | BA_STRG_CNTNRS.STRD_SEAL_NBR | KEY-NEXT-ITEM | 3 / 3 | default (Override) | XML | – |
| 252 | Item | BA_STRG_CNTNRS.TRNFRD_SHPMT_SEQ | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 253 | Item | BA_STRG_CNTNRS.TRNFR_SRCE_SAUDI_PORT_CD | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 254 | Item | BA_STRG_CNTNRS.STRG_REQ_NBR | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 255 | Item | BA_STRG_CNTNRS.PORT_CD | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 256 | Block | BA_STRG_REQ_ITEMS | ON-ERROR | 123 / 100 | default (Override) | XML | CGTE$CHECK_CONSTRAINT_VIO |
| 257 | Block | BA_STRG_REQ_ITEMS | POST-QUERY | 57 / 53 | default (Override) | XML | CG$SPSS4130_GLOBALS, CGFK$QRY_BA_STRG_REQ_ITEMS_2, CGFK$QRY_BA_STRG_REQ_ITEMS_3, CGFK$QRY_BA_STRG_REQ_ITEMS_SRI |
| 258 | Block | BA_STRG_REQ_ITEMS | PRE-QUERY | 112 / 98 | default (Override) | XML | CG$SPSS4130_GLOBALS |
| 259 | Block | BA_STRG_REQ_ITEMS | KEY-DELREC | 15 / 9 | default (Override) | XML | – |
| 260 | Block | BA_STRG_REQ_ITEMS | KEY-HELP | 60 / 58 | default (Override) | XML | – |
| 261 | Block | BA_STRG_REQ_ITEMS | PRE-DELETE | 10 / 10 | default (Override) | XML | – |
| 262 | Block | BA_STRG_REQ_ITEMS | PRE-INSERT | 27 / 23 | default (Override) | XML | – |
| 263 | Block | BA_STRG_REQ_ITEMS | PRE-UPDATE | 10 / 10 | default (Override) | XML | – |
| 264 | Block | BA_STRG_REQ_ITEMS | WHEN-NEW-RECORD-INSTANCE | 7 / 7 | default (Override) | XML | – |
| 265 | Item | BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ | KEY-LISTVAL | 77 / 69 | default (Override) | XML | – |
| 266 | Item | BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ | WHEN-VALIDATE-ITEM | 20 / 18 | default (Override) | XML | CGUV$CHK_SRI_PK |
| 267 | Item | BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ | KEY-NEXT-ITEM | 19 / 18 | default (Override) | XML | – |
| 268 | Item | BA_STRG_REQ_ITEMS.STRD_ITEM_LOV_BUT | WHEN-BUTTON-PRESSED | 7 / 5 | default (Override) | XML | – |
| 269 | Item | BA_STRG_REQ_ITEMS.GDS_TYPE_CD | KEY-LISTVAL | 75 / 66 | default (Override) | XML | – |
| 270 | Item | BA_STRG_REQ_ITEMS.GDS_TYPE_CD | WHEN-VALIDATE-ITEM | 55 / 47 | default (Override) | XML | CGFK$CHK_BA_STRG_REQ_ITEMS_SRI |
| 271 | Item | BA_STRG_REQ_ITEMS.GDS_TYPE_CD2 | WHEN-BUTTON-PRESSED | 6 / 4 | default (Override) | XML | – |
| 272 | Item | BA_STRG_REQ_ITEMS.STRG_GDS_TYPE_DESC | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 273 | Item | BA_STRG_REQ_ITEMS.TRNFR_SRCE_SAUDI_PORT_CD | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 274 | Item | BA_STRG_REQ_ITEMS.STRD_ITEM_MARK | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 275 | Item | BA_STRG_REQ_ITEMS.STRD_ITEM_MARK | KEY-NEXT-ITEM | 3 / 3 | default (Override) | XML | – |
| 276 | Item | BA_STRG_REQ_ITEMS.PKG_TYPE_CD | KEY-LISTVAL | 75 / 66 | default (Override) | XML | – |
| 277 | Item | BA_STRG_REQ_ITEMS.PKG_TYPE_CD | WHEN-VALIDATE-ITEM | 39 / 31 | default (Override) | XML | CGFK$CHK_BA_STRG_REQ_ITEMS_3 |
| 278 | Item | BA_STRG_REQ_ITEMS.PKG_TYPE_CD2 | WHEN-BUTTON-PRESSED | 6 / 4 | default (Override) | XML | – |
| 279 | Item | BA_STRG_REQ_ITEMS.STRG_PKG_TYPE_DESC | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 280 | Item | BA_STRG_REQ_ITEMS.ACTL_QTY | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 281 | Item | BA_STRG_REQ_ITEMS.ACTL_WGT | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 282 | Item | BA_STRG_REQ_ITEMS.STRD_CNTNR_SEQ | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 283 | Item | BA_STRG_REQ_ITEMS.STRD_CNTNR_SEQ | WHEN-VALIDATE-ITEM | 19 / 17 | default (Override) | XML | CGFK$CHK_BA_STRG_REQ_ITEMS_4 |
| 284 | Item | BA_STRG_REQ_ITEMS.STRD_CNTNR_SEQ2 | WHEN-BUTTON-PRESSED | 6 / 4 | default (Override) | XML | – |
| 285 | Item | BA_STRG_REQ_ITEMS.L_BSC_CNTNR_MRK | WHEN-VALIDATE-ITEM | 41 / 36 | default (Override) | XML | – |
| 286 | Item | BA_STRG_REQ_ITEMS.L_BSC_CNTNR_MRK | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 287 | Item | BA_STRG_REQ_ITEMS.TRNFRD_SHPMT_SEQ | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 288 | Item | BA_STRG_REQ_ITEMS.L_SGT_GDS_TYPE_STAT | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 289 | Item | BA_STRG_REQ_ITEMS.L_PT_PKG_TYPE_STATUS | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 290 | Item | BA_STRG_REQ_ITEMS.PKGS_WGT_BALC | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 291 | Item | BA_STRG_REQ_ITEMS.STRG_REQ_NBR | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 292 | Item | BA_STRG_REQ_ITEMS.PORT_CD | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 293 | Item | BA_STRG_REQ_ITEMS.REPKG_REQ_NBR | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 294 | Item | BA_STRG_REQ_ITEMS.PKGS_QTY_BALC | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |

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
- Lines: 40 total / 13 active (non-blank, non-comment)
- Built-ins: FORMS_DDL, SET_APPLICATION_PROPERTY
- Program units (form): INIT_FORM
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

BEGIN
	INIT_FORM;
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

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override) · Subclassed from CIC_OLB.olb:WHEN-NEW-FORM-INSTANCE
- Lines: 149 total / 15 active (non-blank, non-comment)
- Built-ins: EXECUTE_QUERY
- Program units (form): CG$WHEN_NEW_FORM_INSTANCE
- Library / DB package calls: CGBS2$.SET_COORD_STYLE, CGBS2$.SET_QRY_ON_ENTRY, CGTE$OTHER_EXCEPTIONS, NIB.WHEN_NEW_FORM_INSTANCE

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
 	:GLOBAL.Execute_Query_Now := 0;
	EXECUTE_QUERY(NO_VALIDATE);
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
- Lines: 49 total / 4 active (non-blank, non-comment)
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
/* CGBS$KEY_ENTQRY_FRM_MODIFIED */
/* Check if query is allowed to avoid unnecessary coordination */
BEGIN
NULL;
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
- Lines: 22 total / 4 active (non-blank, non-comment)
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
/* CGBS$KEY_CLRBLK_FRM_MODIFIED */
/* Perform checks prior to clearing block */
BEGIN
NULL;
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
- Lines: 17 total / 4 active (non-blank, non-comment)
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
/* CGBS$KEY_EXEQRY_FRM_MODIFIED */
/* Check if query is allowed to avoid unnecessary coordination */
BEGIN
NULL;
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
- Lines: 33 total / 22 active (non-blank, non-comment)
- Built-ins: GET_ITEM_PROPERTY
- Program units (form): CGLY$CANVAS_MANAGEMENT, CGLY$GET_RELATED_CANVASES
- Library / DB package calls: CGBS$.NEW_BLOCK, CGLT$TAB_BLOCKS.CGLT$NEW_BLOCK

```plsql
/* CGLT$TAB_BLOCK_MANAGEMENT                */
/* Switch tab management code on/off        */
DECLARE
   current_canvas VARCHAR2(61) := GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, ITEM_CANVAS);
   base_canvas VARCHAR2(61);
BEGIN
   CGLY$GET_RELATED_CANVASES(current_canvas, base_canvas);
   IF( base_canvas IN ( 'CG$PAGE_1' ) ) THEN
      CGLT$TAB_BLOCKS.ACTIVATE := TRUE;
   ELSE
      CGLT$TAB_BLOCKS.ACTIVATE := FALSE;
   END IF;
END;
/* CGLY$MANAGE_CANVASES */
/* Call procedure to ensure correct canvases are visible */
BEGIN
  CGLY$CANVAS_MANAGEMENT;
END;


/* CGLT$TAB_NEW_BLOCK                      */
/* Show canvases for this block            */
BEGIN
   IF CGLT$TAB_BLOCKS.ACTIVATE = TRUE THEN
      CGLT$TAB_BLOCKS.CGLT$NEW_BLOCK;
   END IF;
END;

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

#### FORM · WHEN-TAB-PAGE-CHANGED

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 8 total / 6 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: CGLT$TAB_BLOCKS.CGLT$TAB_CHANGED

```plsql
/* CGLT$NEW_TAB_PAGE                  */
/* Show related canvases for this tab */
BEGIN
   IF( :SYSTEM.TAB_NEW_PAGE IN ( 'CG$M_TAB_1_PAGE_1', 'CG$M_TAB_1_PAGE_2' ) ) THEN
      CGLT$TAB_BLOCKS.ACTIVATE := TRUE;
      CGLT$TAB_BLOCKS.CGLT$TAB_CHANGED;
   END IF;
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

#### BA_STRG_REQS · ON-ERROR

- Level: Block · Owner: `BA_STRG_REQS` · Execution hierarchy: default (Override)
- Lines: 84 total / 64 active (non-blank, non-comment)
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
        IF (constraint_name = 'BASR_SHAG_FK') THEN
          Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(13, 'This <p1> does not exist', 'SHPG_AGNT_NBR' ), 'E', 'OFG', 13);
        ELSIF (constraint_name = 'BASR_SDP_FK') THEN
          Des$Form_errors.PUSH('رمز الجمرك غير صحيح', 'E', 'OFG', 0);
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

#### BA_STRG_REQS · POST-QUERY

- Level: Block · Owner: `BA_STRG_REQS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 17 total / 15 active (non-blank, non-comment)
- Built-ins: NAME_IN, SET_RECORD_PROPERTY
- Program units (form): CGFK$QRY_BA_STRG_REQS_BASR_SDP
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.PUSH

```plsql
/* CGFK$QRY_LOOKUP_DATA */
/* Query lookup data for the foreign key(s) */
BEGIN
  IF (name_in('BA_STRG_REQS.PORT_CD') IS NOT NULL) THEN
    BEGIN
      CGFK$QRY_BA_STRG_REQS_BASR_SDP(
        :BA_STRG_REQS.L_SDP_PORT_NAME    /* MOD: Value in Item :BA_STRG_REQS.L_SDP_PORT_NAME.                                                                                                                                                 */
       ,:BA_STRG_REQS.PORT_CD        );  /* IN : Value in Item :BA_STRG_REQS.PORT_CD.                                                                                                                                                         */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('رمز الجمرك غير صحيح', 'E', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
    SET_RECORD_PROPERTY(:SYSTEM.TRIGGER_RECORD, 'BA_STRG_REQS', STATUS ,                 QUERY_STATUS);
  END IF;
END;
```

#### BA_STRG_REQS · KEY-HELP

- Level: Block · Owner: `BA_STRG_REQS` · Execution hierarchy: default (Override) · Fire in query: true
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

#### BA_STRG_REQS · PRE-QUERY

- Level: Block · Owner: `BA_STRG_REQS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 21 total / 18 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
	IF :PARAMETER.P_REQ_NBR IS NOT NULL THEN
 		:BA_STRG_REQS.STRG_REQ_NBR := :PARAMETER.P_REQ_NBR;
	ELSE
		:BA_STRG_REQS.STRG_REQ_NBR := :GLOBAL.STRG_REQ_NBR;
	END IF;

 	IF :PARAMETER.P_REQ_DT IS NOT NULL THEN
		:BA_STRG_REQS.STRG_REQ_DT  := :PARAMETER.P_REQ_DT;
 	ELSE
 		:BA_STRG_REQS.STRG_REQ_DT := :GLOBAL.STRG_REQ_DT;
 	END IF;

 	IF :PARAMETER.P_PORT_CD IS NOT NULL THEN
		:BA_STRG_REQS.PORT_CD      := :PARAMETER.P_PORT_CD;
 	ELSE
 		:BA_STRG_REQS.PORT_CD := :GLOBAL.PORT_CD;
	END IF;

	:GLOBAL.Execute_Query_Now := 0;
END;
```

#### BA_STRG_REQS · PRE-RECORD

- Level: Block · Owner: `BA_STRG_REQS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 4 total / 3 active (non-blank, non-comment)
- Built-ins: SET_ITEM_PROPERTY
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN

	SET_ITEM_PROPERTY('BA_STRG_REQS.L_SDP_PORT_NAME',ENABLED,PROPERTY_FALSE);
END;
```

#### BA_STRG_REQS · WHEN-CREATE-RECORD

- Level: Block · Owner: `BA_STRG_REQS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 11 total / 9 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN

	IF :BA_STRG_REQS.STRG_REQ_NBR IS NULL THEN
		:BA_STRG_REQS.PORT_CD := :PARAMETER.P_CURR_PORT_CD;

		SELECT PORT_NAME
		INTO :BA_STRG_REQS.L_SDP_PORT_NAME
		FROM SD_PORTS
		WHERE PORT_CD = :PARAMETER.P_CURR_PORT_CD;
	END IF;
END;
```

#### BA_STRG_CNTNRS · ON-ERROR

- Level: Block · Owner: `BA_STRG_CNTNRS` · Execution hierarchy: default (Override)
- Lines: 111 total / 88 active (non-blank, non-comment)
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
        IF (constraint_name = 'BSC_VC_FK') THEN
          Des$Form_errors.PUSH('مسلسل غير صحيح', 'E', 'OFG', 0);
        ELSIF (constraint_name = 'BSC_TS_FK') THEN
          Des$Form_errors.PUSH('مسلسل ارساليه منقوله غير صحيح', 'E', 'OFG', 0);
        ELSIF (constraint_name = 'BSC_CT_FK') THEN
          Des$Form_errors.PUSH('رمز غير صحيح', 'E', 'OFG', 0);
        ELSIF (constraint_name = 'BSC_BASR_FK') THEN
          Des$Form_errors.PUSH('رقم الطلب غير صحيح', 'E', 'OFG', 0);
        ELSE
          Des$Form_errors.PUSH(server_msg, 'I', 'OFG', 0);
        END IF;
        Des$Form_errors.RAISE_FAILURE;
      END IF;

      /* FK - Child record found */
      IF (server_err = 2292) THEN
        IF (err_code = 40510) THEN
          IF (constraint_name = 'SRI_BSC_FK') THEN
            Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists', 'BA_STRG_CNTNRS','BA_STRG_REQ_ITEMS' ), 'E', 'OFG', 5);
          ELSE
            Des$Form_errors.PUSH(server_msg, 'I', 'OFG', 0);
          END IF;
        END IF;
        Des$Form_errors.RAISE_FAILURE;
      END IF;
    END IF;

    IF (err_type = 'FRM' AND
        err_code IN (41105, 41106) ) THEN
      IF (err_code = 41105) THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(35, 'Query of <p1> must be in context of <p2>', 'Ba Strg Cntnrs','طلبات تخزين بمنطقة الايداع' ), 'E', 'OFG', 35);
      Des$Form_errors.RAISE_FAILURE;
    ELSIF (err_code = 41106) THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(36, 'Insert of <p1> must be in context of <p2>', 'Ba Strg Cntnrs','طلبات تخزين بمنطقة الايداع' ), 'E', 'OFG', 36);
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

#### BA_STRG_CNTNRS · POST-QUERY

- Level: Block · Owner: `BA_STRG_CNTNRS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 26 total / 21 active (non-blank, non-comment)
- Built-ins: NAME_IN, SET_BLOCK_PROPERTY, SET_RECORD_PROPERTY
- Program units (form): CG$SPSS4130_GLOBALS, CGFK$QRY_BA_STRG_CNTNRS_BSC_CT
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.PUSH

```plsql
/* CGFK$QRY_LOOKUP_DATA */
/* Query lookup data for the foreign key(s) */
BEGIN
  IF (name_in('BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD') IS NOT NULL) THEN
    BEGIN
      CGFK$QRY_BA_STRG_CNTNRS_BSC_CT(
        :BA_STRG_CNTNRS.STRD_CNTNR_TYPE       /* MOD: Value in Item :BA_STRG_CNTNRS.STRD_CNTNR_TYPE.                                                                                                                                          */
       ,:BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD);  /* IN : Value in Item :BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD.                                                                                                                                       */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('رمز غير صحيح', 'E', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
    SET_RECORD_PROPERTY(:SYSTEM.TRIGGER_RECORD, 'BA_STRG_CNTNRS', STATUS ,                 QUERY_STATUS);
  END IF;
END;

/* CGFK$RESET_BLOCK_WHERE_CLAUSE */
/* Resets block where clause */
BEGIN
  IF (CG$SPSS4130_GLOBALS.BA_STRG_CNTNRS_WHERE <> 'first_time') THEN
    set_block_property('BA_STRG_CNTNRS', DEFAULT_WHERE, CG$SPSS4130_GLOBALS.BA_STRG_CNTNRS_WHERE);
    CG$SPSS4130_GLOBALS.BA_STRG_CNTNRS_WHERE := 'first_time';
  END IF;
END;
```

#### BA_STRG_CNTNRS · PRE-QUERY

- Level: Block · Owner: `BA_STRG_CNTNRS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 55 total / 46 active (non-blank, non-comment)
- Built-ins: FIND_BLOCK, GET_BLOCK_PROPERTY, NAME_IN, SET_BLOCK_PROPERTY
- Program units (form): CG$SPSS4130_GLOBALS
- Library / DB package calls: CG$SPSS4130_GLOBALS.BA_STRG_CNTNRS_WHERE, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE

```plsql
/* CGFK$DEFAULT_WHERE */
/* Add restrictive query on FK items if value(s) entered in non-table items    */
/* and/or if there are items which may contain nulls as valid values.  Code to */
/* restrict the query is added to the default where clause of the block.       */
BEGIN
  DECLARE
    block_id   Block := find_block('BA_STRG_CNTNRS');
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
    IF ( CG$SPSS4130_GLOBALS.BA_STRG_CNTNRS_WHERE = 'first_time') THEN
      CG$SPSS4130_GLOBALS.BA_STRG_CNTNRS_WHERE := get_block_property(block_id, DEFAULT_WHERE);
    END IF;
    def_where := CG$SPSS4130_GLOBALS.BA_STRG_CNTNRS_WHERE;

    sub_where := NULL;
    r_string := NAME_IN('BA_STRG_CNTNRS.STRD_CNTNR_TYPE');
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

#### BA_STRG_CNTNRS · KEY-DELREC

- Level: Block · Owner: `BA_STRG_CNTNRS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 15 total / 9 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.KEY_DELETE_RECORD

```plsql
BEGIN
	TMPLT.KEY_DELETE_RECORD;
END;
/* CGRI$CHECK_ON_DELETE_MODIFIED */
/* This checks that the user is allowed to delete the current row, */
/* prior to removing it,  according to any referential integrity   */
/* rules held in the database design.                              */
BEGIN
NULL;
END;
/* CGGN$KEY_DELREC_MODIFIED */
/* Perform the key's standard functionality */
BEGIN
NULL;
END;
```

#### BA_STRG_CNTNRS · KEY-HELP

- Level: Block · Owner: `BA_STRG_CNTNRS` · Execution hierarchy: default (Override) · Fire in query: true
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

#### BA_STRG_CNTNRS · PRE-INSERT

- Level: Block · Owner: `BA_STRG_CNTNRS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 9 total / 9 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
	SELECT NVL(MAX(STRD_CNTNR_SEQ)+1,1)
	INTO :BA_STRG_CNTNRS.STRD_CNTNR_SEQ
	FROM BA_STRG_CNTNRS
	WHERE
		PORT_CD=:BA_STRG_REQS.PORT_CD AND
		STRG_REQ_NBR=:BA_STRG_REQS.STRG_REQ_NBR AND
		STRG_REQ_DT=:BA_STRG_REQS.STRG_REQ_DT;
END;
```

#### BA_STRG_CNTNRS · WHEN-NEW-RECORD-INSTANCE

- Level: Block · Owner: `BA_STRG_CNTNRS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 7 total / 7 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: INTRFACE.MAKE_BLOCK_FULL_OPERATION, INTRFACE.MAKE_BLOCK_QUERY_ONLY

```plsql
BEGIN
	IF :BA_STRG_REQS.REQ_STA_CD = 4 OR  :BA_STRG_REQS.REQ_STA_CD = 6 THEN
		INTRFACE.Make_Block_Query_Only('BA_STRG_CNTNRS');
	ELSE
		INTRFACE.Make_Block_Full_Operation('BA_STRG_CNTNRS', TRUE, TRUE, TRUE);
	END IF;
END;
```

#### BA_STRG_REQ_ITEMS · ON-ERROR

- Level: Block · Owner: `BA_STRG_REQ_ITEMS` · Execution hierarchy: default (Override)
- Lines: 123 total / 100 active (non-blank, non-comment)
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
        IF (constraint_name = 'SRI_VBI_FK') THEN
          Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(13, 'This <p1> does not exist', 'MFST_DT,MFST_TYPE,BL_ITEM_SEQ,BL_SEQ,PORT_CD,MFST' ), 'E', 'OFG', 13);
        ELSIF (constraint_name = 'SRI_TS_FK') THEN
          Des$Form_errors.PUSH('مسلسل ارسالية منقولة غير صحيح', 'E', 'OFG', 0);
        ELSIF (constraint_name = 'SRI_SGT_FK') THEN
          Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(13, 'This <p1> does not exist', 'نوع البضاعة' ), 'E', 'OFG', 13);
        ELSIF (constraint_name = 'SRI_REPRQ_FK') THEN
          Des$Form_errors.PUSH('رقم الطلب غير صحيح', 'E', 'OFG', 0);
        ELSIF (constraint_name = 'SRI_PT_FK') THEN
          Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(13, 'This <p1> does not exist', 'نـــــــوع الطـــرد' ), 'E', 'OFG', 13);
        ELSIF (constraint_name = 'SRI_CHNG_BSC_FK') THEN
          Des$Form_errors.PUSH('خطأ في رمز الحاوية البديلة بالايداع', 'E', 'OFG', 0);
        ELSIF (constraint_name = 'SRI_BSC_FK') THEN
          Des$Form_errors.PUSH('مسلسل حاوية غير موجود', 'E', 'OFG', 0);
        ELSIF (constraint_name = 'SRI_BASR_FK') THEN
          Des$Form_errors.PUSH('رقم الطلب غير صحيح', 'E', 'OFG', 0);
        ELSE
          Des$Form_errors.PUSH(server_msg, 'I', 'OFG', 0);
        END IF;
        Des$Form_errors.RAISE_FAILURE;
      END IF;

      /* FK - Child record found */
      IF (server_err = 2292) THEN
        IF (err_code = 40510) THEN
          IF (constraint_name = 'RRI_SRI_FK') THEN
            Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists', 'أصنا','أصناف ناتجة عن التغليف بالايداع' ), 'E', 'OFG', 5);
          ELSIF (constraint_name = 'OTI_SRI_FK') THEN
            Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists', 'BA_STRG_REQ_ITEMS','BA_OUT_ITEMS' ), 'E', 'OFG', 5);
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
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(35, 'Query of <p1> must be in context of <p2>', 'أصناف طلب تخزين','طلبات تخزين بمنطقة الايداع' ), 'E', 'OFG', 35);
      Des$Form_errors.RAISE_FAILURE;
    ELSIF (err_code = 41106) THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(36, 'Insert of <p1> must be in context of <p2>', 'أصناف طلب تخزي','طلبات تخزين بمنطقة الايداع' ), 'E', 'OFG', 36);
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

#### BA_STRG_REQ_ITEMS · POST-QUERY

- Level: Block · Owner: `BA_STRG_REQ_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 57 total / 53 active (non-blank, non-comment)
- Built-ins: NAME_IN, SET_BLOCK_PROPERTY, SET_RECORD_PROPERTY
- Program units (form): CG$SPSS4130_GLOBALS, CGFK$QRY_BA_STRG_REQ_ITEMS_2, CGFK$QRY_BA_STRG_REQ_ITEMS_3, CGFK$QRY_BA_STRG_REQ_ITEMS_SRI
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH

```plsql
/* CGFK$QRY_LOOKUP_DATA */
/* Query lookup data for the foreign key(s) */
BEGIN
  IF (name_in('BA_STRG_REQ_ITEMS.GDS_TYPE_CD') IS NOT NULL) THEN
    BEGIN
      CGFK$QRY_BA_STRG_REQ_ITEMS_SRI(
        :BA_STRG_REQ_ITEMS.L_SGT_GDS_TYPE_STAT    /* MOD: Value in Item :BA_STRG_REQ_ITEMS.L_SGT_GDS_TYPE_STAT.                                                                                                                               */
       ,:BA_STRG_REQ_ITEMS.L_SGT_MARK_REQ         /* MOD: Value in Item :BA_STRG_REQ_ITEMS.L_SGT_MARK_REQ.                                                                                                                                    */
       ,:BA_STRG_REQ_ITEMS.STRG_GDS_TYPE_DESC     /* MOD: Value in Item :BA_STRG_REQ_ITEMS.STRG_GDS_TYPE_DESC.                                                                                                                                */
       ,:BA_STRG_REQ_ITEMS.GDS_TYPE_CD        );  /* IN : Value in Item :BA_STRG_REQ_ITEMS.GDS_TYPE_CD.                                                                                                                                       */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(13, 'This <p1> does not exist', 'نوع البضاعة' ), 'E', 'OFG', 13);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
    SET_RECORD_PROPERTY(:SYSTEM.TRIGGER_RECORD, 'BA_STRG_REQ_ITEMS', STATUS ,                 QUERY_STATUS);
  END IF;
  IF (name_in('BA_STRG_REQ_ITEMS.PKG_TYPE_CD') IS NOT NULL) THEN
    BEGIN
      CGFK$QRY_BA_STRG_REQ_ITEMS_2(
        :BA_STRG_REQ_ITEMS.L_PT_PKG_TYPE_STATUS    /* MOD: Value in Item :BA_STRG_REQ_ITEMS.L_PT_PKG_TYPE_STATUS.                                                                                                                             */
       ,:BA_STRG_REQ_ITEMS.STRG_PKG_TYPE_DESC      /* MOD: Value in Item :BA_STRG_REQ_ITEMS.STRG_PKG_TYPE_DESC.                                                                                                                               */
       ,:BA_STRG_REQ_ITEMS.PKG_TYPE_CD         );  /* IN : Value in Item :BA_STRG_REQ_ITEMS.PKG_TYPE_CD.                                                                                                                                      */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(13, 'This <p1> does not exist', 'نـــــــوع الطـــرد' ), 'E', 'OFG', 13);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
    SET_RECORD_PROPERTY(:SYSTEM.TRIGGER_RECORD, 'BA_STRG_REQ_ITEMS', STATUS ,                 QUERY_STATUS);
  END IF;
  IF (name_in('BA_STRG_REQ_ITEMS.STRD_CNTNR_SEQ') IS NOT NULL AND name_in('BA_STRG_REQ_ITEMS.STRG_REQ_NBR') IS NOT NULL AND name_in('BA_STRG_REQ_ITEMS.STRG_REQ_DT') IS NOT NULL AND name_in('BA_STRG_REQ_ITEMS.PORT_CD') IS NOT NULL) THEN
    BEGIN
      CGFK$QRY_BA_STRG_REQ_ITEMS_3(
        :BA_STRG_REQ_ITEMS.L_BSC_CNTNR_MRK    /* MOD: Value in Item :BA_STRG_REQ_ITEMS.L_BSC_CNTNR_MRK.                                                                                                                                       */
       ,:BA_STRG_REQ_ITEMS.STRG_REQ_DT        /* IN : Value in Item :BA_STRG_REQ_ITEMS.STRG_REQ_DT.                                                                                                                                           */
       ,:BA_STRG_REQ_ITEMS.PORT_CD            /* IN : Value in Item :BA_STRG_REQ_ITEMS.PORT_CD.                                                                                                                                               */
       ,:BA_STRG_REQ_ITEMS.STRG_REQ_NBR       /* IN : Value in Item :BA_STRG_REQ_ITEMS.STRG_REQ_NBR.                                                                                                                                          */
       ,:BA_STRG_REQ_ITEMS.STRD_CNTNR_SEQ );  /* IN : Value in Item :BA_STRG_REQ_ITEMS.STRD_CNTNR_SEQ.                                                                                                                                        */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('مسلسل حاوية غير موجود', 'E', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
    SET_RECORD_PROPERTY(:SYSTEM.TRIGGER_RECORD, 'BA_STRG_REQ_ITEMS', STATUS ,                 QUERY_STATUS);
  END IF;
END;
/* CGFK$RESET_BLOCK_WHERE_CLAUSE */
/* Resets block where clause */
BEGIN
  IF (CG$SPSS4130_GLOBALS.BA_STRG_REQ_ITEMS_WHERE <> 'first_time') THEN
    set_block_property('BA_STRG_REQ_ITEMS', DEFAULT_WHERE, CG$SPSS4130_GLOBALS.BA_STRG_REQ_ITEMS_WHERE);
    CG$SPSS4130_GLOBALS.BA_STRG_REQ_ITEMS_WHERE := 'first_time';
  END IF;
END;
```

#### BA_STRG_REQ_ITEMS · PRE-QUERY

- Level: Block · Owner: `BA_STRG_REQ_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 112 total / 98 active (non-blank, non-comment)
- Built-ins: FIND_BLOCK, GET_BLOCK_PROPERTY, NAME_IN, SET_BLOCK_PROPERTY
- Program units (form): CG$SPSS4130_GLOBALS
- Library / DB package calls: CG$SPSS4130_GLOBALS.BA_STRG_REQ_ITEMS_WHERE, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE

```plsql
BEGIN


	IF :GLOBAL.STRG_REQ_NBR IS NOT NULL  THEN
 		:BA_STRG_REQ_ITEMS.STRG_REQ_NBR := :GLOBAL.STRG_REQ_NBR;
	END IF;
 	IF :GLOBAL.ISRG_REQ_DT IS NOT NULL THEN
		:BA_STRG_REQ_ITEMS.STRG_REQ_DT := :GLOBAL.STRG_REQ_DT;
	END IF;
 	IF :GLOBAL.PORT_CD IS NOT NULL THEN
		:BA_STRG_REQ_ITEMS.PORT_CD := :GLOBAL.PORT_CD;
	END IF;
 	IF :GLOBAL.STRD_ITEM_SEQ IS NOT NULL THEN
		:BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ := :GLOBAL.STRD_ITEM_SEQ;
	END IF;
	:GLOBAL.Execute_Query_Now := 0;

END;
/* CGFK$DEFAULT_WHERE */
/* Add restrictive query on FK items if value(s) entered in non-table items    */
/* and/or if there are items which may contain nulls as valid values.  Code to */
/* restrict the query is added to the default where clause of the block.       */
BEGIN
  DECLARE
    block_id   Block := find_block('BA_STRG_REQ_ITEMS');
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
    IF ( CG$SPSS4130_GLOBALS.BA_STRG_REQ_ITEMS_WHERE = 'first_time') THEN
      CG$SPSS4130_GLOBALS.BA_STRG_REQ_ITEMS_WHERE := get_block_property(block_id, DEFAULT_WHERE);
    END IF;
    def_where := CG$SPSS4130_GLOBALS.BA_STRG_REQ_ITEMS_WHERE;

    sub_where := NULL;
    r_string := NAME_IN('BA_STRG_REQ_ITEMS.STRG_GDS_TYPE_DESC');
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
    r_string := NAME_IN('BA_STRG_REQ_ITEMS.STRG_PKG_TYPE_DESC');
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

    sub_where := NULL;
    r_string := NAME_IN('BA_STRG_REQ_ITEMS.L_BSC_CNTNR_MRK');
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
      def_where := add_and( def_where ) || '((nvl(to_char(STRD_CNTNR_SEQ), ''CG$NULL''), STRG_REQ_NBR, PORT_CD, STRG_REQ_DT) IN '||'(SELECT nvl(to_char(STRD_CNTNR_SEQ), ''CG$NULL''), STRG_REQ_NBR, PORT_CD, STRG_REQ_DT '||'FROM
          BA_STRG_CNTNRS WHERE '|| sub_where || '))';
    END IF;

    set_block_property(block_id, DEFAULT_WHERE, def_where);

  EXCEPTION
    WHEN VALUE_ERROR THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(33, 'Query criteria too complex - simplify and re-query'), 'E', 'OFG', 33);
      Des$Form_errors.RAISE_FAILURE;
  END;
END;
```

#### BA_STRG_REQ_ITEMS · KEY-DELREC

- Level: Block · Owner: `BA_STRG_REQ_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 15 total / 9 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.KEY_DELETE_RECORD

```plsql
BEGIN
	TMPLT.KEY_DELETE_RECORD;
END;
/* CGRI$CHECK_ON_DELETE_MODIFIED */
/* This checks that the user is allowed to delete the current row, */
/* prior to removing it,  according to any referential integrity   */
/* rules held in the database design.                              */
BEGIN
NULL;
END;
/* CGGN$KEY_DELREC_MODIFIED */
/* Perform the key's standard functionality */
BEGIN
NULL;
END;
```

#### BA_STRG_REQ_ITEMS · KEY-HELP

- Level: Block · Owner: `BA_STRG_REQ_ITEMS` · Execution hierarchy: default (Override) · Fire in query: true
- Lines: 60 total / 58 active (non-blank, non-comment)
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
END;
```

#### BA_STRG_REQ_ITEMS · PRE-DELETE

- Level: Block · Owner: `BA_STRG_REQ_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 10 total / 10 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: ACTIVITY.ADD_ACTIVITY

```plsql
DECLARE
	actv_ret BOOLEAN;
	PKEY     VARCHAR2(100);
BEGIN
	PKEY := :BA_STRG_REQS.PORT_CD || '!' || :BA_STRG_REQS.STRG_REQ_NBR || '!' || :BA_STRG_REQS.STRG_REQ_DT || '!' || :BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ;
	actv_ret := activity.ADD_ACTIVITY(18, 9,3, PKEY);
  IF  actv_ret = FALSE THEN
      RAISE form_trigger_failure;
  END IF;
END;
```

#### BA_STRG_REQ_ITEMS · PRE-INSERT

- Level: Block · Owner: `BA_STRG_REQ_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 27 total / 23 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: ACTIVITY.ADD_ACTIVITY

```plsql
BEGIN

	IF :BA_STRG_REQS.GOODS_ORIGIN_CD IN( 2,3) THEN
		:BA_STRG_REQ_ITEMS.PKGS_QTY_BALC := :BA_STRG_REQ_ITEMS.ACTL_QTY;
		:BA_STRG_REQ_ITEMS.PKGS_WGT_BALC := :BA_STRG_REQ_ITEMS.ACTL_WGT;

		SELECT NVL(MAX(STRD_ITEM_SEQ)+1,1)
		INTO :BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ
		FROM BA_STRG_REQ_ITEMS
		WHERE
			PORT_CD=:BA_STRG_REQS.PORT_CD AND
			STRG_REQ_NBR=:BA_STRG_REQS.STRG_REQ_NBR AND
			STRG_REQ_DT=:BA_STRG_REQS.STRG_REQ_DT;

	END IF;
END;

DECLARE
	actv_ret BOOLEAN;
	PKEY     VARCHAR2(100);
BEGIN
	PKEY := :BA_STRG_REQS.PORT_CD || '!' || :BA_STRG_REQS.STRG_REQ_NBR || '!' || :BA_STRG_REQS.STRG_REQ_DT || '!' || :BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ;
	actv_ret := activity.ADD_ACTIVITY(18, 9,1, PKEY);
  IF  actv_ret = FALSE THEN
      RAISE form_trigger_failure;
  END IF;
END;
```

#### BA_STRG_REQ_ITEMS · PRE-UPDATE

- Level: Block · Owner: `BA_STRG_REQ_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 10 total / 10 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: ACTIVITY.ADD_ACTIVITY

```plsql
DECLARE
	actv_ret BOOLEAN;
	PKEY     VARCHAR2(100);
BEGIN
	PKEY := :BA_STRG_REQS.PORT_CD || '!' || :BA_STRG_REQS.STRG_REQ_NBR || '!' || :BA_STRG_REQS.STRG_REQ_DT || '!' || :BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ;
	actv_ret := activity.ADD_ACTIVITY(18, 9,2, PKEY);
  IF  actv_ret = FALSE THEN
      RAISE form_trigger_failure;
  END IF;
END;
```

#### BA_STRG_REQ_ITEMS · WHEN-NEW-RECORD-INSTANCE

- Level: Block · Owner: `BA_STRG_REQ_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 7 total / 7 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: INTRFACE.MAKE_BLOCK_FULL_OPERATION, INTRFACE.MAKE_BLOCK_QUERY_ONLY

```plsql
BEGIN
	IF :BA_STRG_REQS.REQ_STA_CD = 4 OR  :BA_STRG_REQS.REQ_STA_CD =6 THEN
		INTRFACE.Make_Block_Query_Only('BA_STRG_REQ_ITEMS');
	ELSE
		INTRFACE.Make_Block_Full_Operation('BA_STRG_REQ_ITEMS', TRUE, TRUE, TRUE);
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

#### BA_STRG_REQS.PORT_CD · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQS.PORT_CD` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQS.L_SDP_PORT_NAME · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQS.L_SDP_PORT_NAME` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQS.STRG_REQ_NBR · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQS.STRG_REQ_NBR` · Execution hierarchy: default (Override)
- Lines: 74 total / 65 active (non-blank, non-comment)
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
   pl_id   ParamList;

 BEGIN
   pl_id := Get_Parameter_List('LOV_BA_STRG_REQS');
   IF Id_Null(pl_id) THEN
     pl_id := Create_Parameter_List('LOV_BA_STRG_REQS');
     IF Id_Null(pl_id) THEN
		Str.Dispalert('Error creating parameter list LOV_BA_STRG_REQS', 'SYSTEM_ERROR');
	      RAISE Form_Trigger_Failure;
     END IF;

   Add_Parameter(pl_id, 'WINDOW_TITLE ', TEXT_PARAMETER,'قائمة طلبات التخزين فى منطقة الايداع');
   Add_Parameter(pl_id, 'WINDOW_WIDTH ', TEXT_PARAMETER, 7.5);
   Add_Parameter(pl_id, 'WINDOW_X_POS', TEXT_PARAMETER, 0.4);
   Add_Parameter(pl_id, 'WINDOW_Y_POS', TEXT_PARAMETER, 1);
   Add_Parameter(pl_id, 'ROW_COUNT', TEXT_PARAMETER, 12);

   Add_Parameter(pl_id, 'P_PORT_CD', TEXT_PARAMETER,:BA_STRG_REQS.PORT_CD);
   Add_Parameter(pl_id, 'P_REQ_NBR', TEXT_PARAMETER,:BA_STRG_REQS.STRG_REQ_NBR);
--   Add_Parameter(pl_id, 'P_REQ_DT', TEXT_PARAMETER,:BA_STRG_REQS.STRG_REQ_DT);

   CALL_FORM('LOV_BA_STRG_REQS.fmx',
              no_hide,
              no_replace,
              no_query_only,
              pl_id);

	IF  :GLOBAL.PORT_CD IS NOT NULL AND :GLOBAL.STRG_REQ_NBR IS NOT NULL AND :GLOBAL.STRG_REQ_DT IS NOT NULL THEN
		Clear_Block(No_Validate);
		EXECUTE_QUERY;
		:GLOBAL.STRG_REQ_NBR := NULL;
	END IF;
   	Destroy_Parameter_List(pl_id);
   ELSE
	Str.DispAlert('Parameter list '||'LOV_BA_STRG_REQS'||' already EXISTS!','INFORMATION');
      RAISE Form_Trigger_Failure;
   END IF;

 END;
```

#### BA_STRG_REQS.STRG_REQ_NBR · KEY-NEXT-ITEM

- Level: Item · Owner: `BA_STRG_REQS.STRG_REQ_NBR` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 28 total / 27 active (non-blank, non-comment)
- Built-ins: CLEAR_BLOCK, DO_KEY, EXECUTE_QUERY, NEXT_ITEM, RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: STR.DISPARBMSG

```plsql
DECLARE
	STORAGE_COUNT NUMBER;
BEGIN
	IF :BA_STRG_REQS.STRG_REQ_NBR IS NOT NULL THEN
		SELECT COUNT(*)
		INTO STORAGE_COUNT
		FROM BA_STRG_REQS
		WHERE
			PORT_CD 	 = :BA_STRG_REQS.PORT_CD AND
			STRG_REQ_NBR = :BA_STRG_REQS.STRG_REQ_NBR
			;
		IF STORAGE_COUNT = 0 THEN
			--STR.DISPALERT('لا يوجد طلب تخزين بهذا الرقم','ERROR');
			STR.DISPARBMSG(18,225,'ERROR');
			:GLOBAL.Execute_Query_Now := 0;
			RAISE FORM_TRIGGER_FAILURE;
		ELSIF STORAGE_COUNT = 1 THEN
			:GLOBAL.PORT_CD := :BA_STRG_REQS.PORT_CD;
			:GLOBAL.STRG_REQ_NBR := :BA_STRG_REQS.STRG_REQ_NBR;
			CLEAR_BLOCK(NO_VALIDATE);
			EXECUTE_QUERY(NO_VALIDATE);
			:GLOBAL.Execute_Query_Now := 0;
		ELSE
			DO_KEY('LIST_VALUES');
		END IF;
	END IF;
	NEXT_ITEM;
END;
```

#### BA_STRG_REQS.REQ_NBR_LOV_BUT · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `BA_STRG_REQS.REQ_NBR_LOV_BUT` · Execution hierarchy: default (Override)
- Lines: 7 total / 5 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
NULL;

BEGIN
  go_item('BA_STRG_REQS.STRG_REQ_NBR');
  do_key('List_values');
END;
```

#### BA_STRG_REQS.STRG_REQ_DT · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BA_STRG_REQS.STRG_REQ_DT` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQS.STRG_REQ_DT · KEY-NEXT-ITEM

- Level: Item · Owner: `BA_STRG_REQS.STRG_REQ_DT` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 12 total / 12 active (non-blank, non-comment)
- Built-ins: CLEAR_BLOCK, EXECUTE_QUERY, NEXT_ITEM
- Program units (form): ENABLE_REQ_NBR
- Library / DB package calls: –

```plsql
BEGIN
	IF :GLOBAL.Execute_Query_Now = 1 THEN
		:GLOBAL.PORT_CD := :BA_STRG_REQS.PORT_CD;
		:GLOBAL.STRG_REQ_NBR := :BA_STRG_REQS.STRG_REQ_NBR;
		:GLOBAL.STRG_REQ_DT := :BA_STRG_REQS.STRG_REQ_DT;
		CLEAR_BLOCK(NO_VALIDATE);
		EXECUTE_QUERY(NO_VALIDATE);
		ENABLE_REQ_NBR(FALSE);
		:GLOBAL.Execute_Query_Now := 0;
	END IF;
	NEXT_ITEM;
END;
```

#### BA_STRG_REQS.OWNER_NAME · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQS.OWNER_NAME` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQS.GOODS_ORIGIN_CD · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BA_STRG_REQS.GOODS_ORIGIN_CD` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 13 total / 13 active (non-blank, non-comment)
- Built-ins: SET_TAB_PAGE_PROPERTY
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
 	IF :BA_STRG_REQS.GOODS_ORIGIN_CD = 2 THEN
		SET_TAB_PAGE_PROPERTY('CG$TAB_PAGE_3', VISIBLE, property_TRUE);
		SET_TAB_PAGE_PROPERTY('CG$TAB_PAGE_4', VISIBLE, property_FALSE);
		SET_TAB_PAGE_PROPERTY('CG$TAB_PAGE_1', VISIBLE, property_TRUE);
		SET_TAB_PAGE_PROPERTY('CG$TAB_PAGE_2', VISIBLE, property_FALSE);
	ELSE
		SET_TAB_PAGE_PROPERTY('CG$TAB_PAGE_3', VISIBLE, property_FALSE);
		SET_TAB_PAGE_PROPERTY('CG$TAB_PAGE_4', VISIBLE, property_TRUE);
		SET_TAB_PAGE_PROPERTY('CG$TAB_PAGE_1', VISIBLE, property_FALSE);
		SET_TAB_PAGE_PROPERTY('CG$TAB_PAGE_2', VISIBLE, property_TRUE);
	END IF;
END;
```

#### BA_STRG_REQS.STRG_REQ_RMRKS · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQS.STRG_REQ_RMRKS` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQS.TOT_CNTNRS_QTY · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQS.TOT_CNTNRS_QTY` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQS.DCLTN_STATS_ISN · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQS.DCLTN_STATS_ISN` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQS.ISN_TYPE · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQS.ISN_TYPE` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQS.ISN_TYPE2 · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `BA_STRG_REQS.ISN_TYPE2` · Execution hierarchy: default (Override)
- Lines: 6 total / 4 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGLY$WHEN_BUTTON_PRESSED */
/* Replicate default menu functionality */
BEGIN
  go_item('BA_STRG_REQS.ISN_TYPE');
  do_key('List_values');
END;
```

#### BA_STRG_CNTNRS.STRD_CNTNR_SEQ · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_CNTNRS.STRD_CNTNR_SEQ` · Execution hierarchy: default (Override)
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

#### BA_STRG_CNTNRS.STRD_CNTNR_SEQ · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BA_STRG_CNTNRS.STRD_CNTNR_SEQ` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 20 total / 18 active (non-blank, non-comment)
- Built-ins: NAME_IN
- Program units (form): CGUV$CHK_BSC_PK
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE

```plsql
/* CGUV$CHK_KEYS_ON_VAL_FLD */
/* Check item value against unique or primary key */
BEGIN
  IF (name_in('BA_STRG_CNTNRS.STRG_REQ_NBR') IS NOT NULL OR name_in('BA_STRG_CNTNRS.STRG_REQ_DT') IS NOT NULL OR name_in('BA_STRG_CNTNRS.PORT_CD') IS NOT NULL OR name_in('BA_STRG_CNTNRS.STRD_CNTNR_SEQ') IS NOT NULL) THEN
  CGUV$CHK_BSC_PK(
    :BA_STRG_CNTNRS.STRD_CNTNR_SEQ    /* IN : Item value                                                                                                                                                                                    */
   ,:BA_STRG_CNTNRS.PORT_CD           /* IN : Item value                                                                                                                                                                                    */
   ,:BA_STRG_CNTNRS.STRG_REQ_DT       /* IN : Item value                                                                                                                                                                                    */
   ,:BA_STRG_CNTNRS.STRG_REQ_NBR  );  /* IN : Item value                                                                                                                                                                                    */
  Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'رقم طلب التخزين,تاريخ الطلب,رمز جمرك الت' ), 'E', 'OFG', 6);
  Des$Form_errors.RAISE_FAILURE;
  ELSE
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(78, '<p1> must be entered', 'مسلسل الحاوية بالطلب' ), 'E', 'OFG', 78);
      Des$Form_errors.RAISE_FAILURE;
  END IF;
EXCEPTION
  WHEN NO_DATA_FOUND THEN NULL;
  WHEN OTHERS THEN
    CGTE$OTHER_EXCEPTIONS;
END;
```

#### BA_STRG_CNTNRS.STRD_CNT_LOV_BUT · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `BA_STRG_CNTNRS.STRD_CNT_LOV_BUT` · Execution hierarchy: default (Override)
- Lines: 2 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
NULL;
```

#### BA_STRG_CNTNRS.STRD_CNTNR_MRK · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BA_STRG_CNTNRS.STRD_CNTNR_MRK` · Execution hierarchy: default (Override)
- Lines: 41 total / 36 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: STR.DISPALERT

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
DECLARE
	V_CHARS        VARCHAR2(50) := 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
	V_NUMBERS      VARCHAR2(50) := '0123456789';
	V_STR_TXT      VARCHAR2(50);
	V_CURR_CHECK_STR VARCHAR2(50);
	V_BTRUE 	NUMBER;
BEGIN
	IF :System.TRIGGER_ITEM = :System.CURSOR_ITEM THEN
		IF :System.Cursor_Value IS NOT NULL THEN
			V_STR_TXT    := :System.Cursor_Value;
			V_BTRUE := 0;
			-- CHECK FIRST 4 CHARACTERS
			FOR I IN 1..4 LOOP
				IF INSTR(V_CHARS,SUBSTR(V_STR_TXT,I,1))= 0 THEN
						V_BTRUE := 1;
				END IF;
			END LOOP;
			-- CHECK THE FIFTH CHARACTER IS SPACE
			IF SUBSTR(V_STR_TXT,5,1)<> ' ' THEN
					V_BTRUE := 1;
			END IF;
			-- CHECK THE REMAIN CHARACTER LENGTH MORE THAN 4 AND IS NUMBER
			V_CURR_CHECK_STR := SUBSTR(V_STR_TXT,6);
			IF LENGTH(V_CURR_CHECK_STR) >= 4 THEN
				FOR I IN 6..LENGTH(V_STR_TXT) LOOP
					IF INSTR(V_NUMBERS,SUBSTR(V_STR_TXT,I,1))= 0 THEN
							V_BTRUE := 1;
					END IF;
				END LOOP;
			ELSE
					V_BTRUE := 1;
			END IF;
			IF V_BTRUE = 1 THEN
				STR.DISPALERT('رقم الحاوية غير صحيح','CFG_ERROR');
				RAISE FORM_TRIGGER_FAILURE;
			END IF;
		END IF;
	END IF;

END;
```

#### BA_STRG_CNTNRS.STRD_CNTNR_MRK · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_CNTNRS.STRD_CNTNR_MRK` · Execution hierarchy: default (Override)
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

#### BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD` · Execution hierarchy: default (Override)
- Lines: 74 total / 65 active (non-blank, non-comment)
- Built-ins: ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, GET_BLOCK_PROPERTY, GET_ITEM_PROPERTY, GET_PARAMETER_LIST, GET_RECORD_PROPERTY, ID_NULL, RAISE FORM_TRIGGER_FAILURE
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
   pl_id   ParamList;
   pl_name VARCHAR2(100) := 'LOV_CNTNR_TYPES';

   RET NUMBER;

 BEGIN
   pl_id := Get_Parameter_List(pl_name);
   IF Id_Null(pl_id) THEN
     pl_id := Create_Parameter_List(pl_name);
     IF Id_Null(pl_id) THEN
       ret := Str.Dispalert('Error creating parameter list '||pl_name, 'SYSTEM_ERROR');
       RAISE Form_Trigger_Failure;
     END IF;

   Add_Parameter(pl_id, 'WINDOW_TITLE', TEXT_PARAMETER, 'قائمة رموز أنواع الحاويات');
   Add_Parameter(pl_id, 'WINDOW_WIDTH ', TEXT_PARAMETER, 5);
   Add_Parameter(pl_id, 'WINDOW_X_POS', TEXT_PARAMETER, 1.7);
   Add_Parameter(pl_id, 'WINDOW_Y_POS', TEXT_PARAMETER, 1.5);
   Add_Parameter(pl_id, 'ROW_COUNT', TEXT_PARAMETER, 6);

   CALL_FORM('LOV_CNTNR_TYPES.fmx',
              no_hide,
              no_replace,
              no_query_only,
              pl_id);

 	IF  :GLOBAL.CNTNR_TYPE_CD IS NOT NULL THEN
		:BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD  := :GLOBAL.CNTNR_TYPE_CD;
		:BA_STRG_CNTNRS.STRD_CNTNR_TYPE     := :GLOBAL.CNTNR_TYPE;
		:BA_STRG_CNTNRS.STRD_CNTNR_TARE_WGT := :GLOBAL.MIN_TARE_WGT;
 	END IF;

   Destroy_Parameter_List(pl_id);
   ELSE
     ret := Str.DispAlert('Parameter list '||pl_name||' already EXISTS!','INFORMATION');
     RAISE Form_Trigger_Failure;
   END IF;
 END;
```

#### BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 40 total / 34 active (non-blank, non-comment)
- Built-ins: NAME_IN, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CGFK$CHK_BA_STRG_CNTNRS_BSC_CT
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE, STR.DISPARBMSG

```plsql
DECLARE
	status   NUMBER;
	wt       NUMBER;
BEGIN

      SELECT MIN_TARE_WGT,TYPE_STATUS
	INTO  WT,status
	FROM CNTNR_TYPES
	WHERE CNTNR_TYPE_CD = :BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD;
	IF status = 1 THEN
		:BA_STRG_CNTNRS.STRD_CNTNR_TARE_WGT := wt;
		:GLOBAL.MIN_TARE_WGT  := wt;

	ELSE
		--STR.DISPALERT('نوع الحاوية غير فعال','ERROR');
		STR.DISPARBMSG(18,64,'ERROR');
		RAISE FORM_TRIGGER_FAILURE;
	END IF;

EXCEPTION
	WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
		RAISE FORM_TRIGGER_FAILURE;
END;
/* CGFK$VALDIDATE_FK_OVF */
/* Check that foreign key value exists in referenced table */
BEGIN
  IF (name_in('BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD') IS NOT NULL) THEN
    BEGIN
      CGFK$CHK_BA_STRG_CNTNRS_BSC_CT(
        :BA_STRG_CNTNRS.STRD_CNTNR_TYPE       /* MOD: Value in Item :BA_STRG_CNTNRS.STRD_CNTNR_TYPE.                                                                                                                                          */
       ,:BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD);  /* IN : Value in Item :BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD.                                                                                                                                       */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('رمز غير صحيح', 'E', 'OFG', 0);
        Des$Form_errors.RAISE_FAILURE;
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
END;
```

#### BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD2 · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD2` · Execution hierarchy: default (Override)
- Lines: 6 total / 4 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGLY$WHEN_BUTTON_PRESSED */
/* Replicate default menu functionality */
BEGIN
  go_item('BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD');
  do_key('List_values');
END;
```

#### BA_STRG_CNTNRS.STRD_CNTNR_TYPE · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_CNTNRS.STRD_CNTNR_TYPE` · Execution hierarchy: default (Override)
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

#### BA_STRG_CNTNRS.STRD_CNTNR_TARE_WGT · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_CNTNRS.STRD_CNTNR_TARE_WGT` · Execution hierarchy: default (Override)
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

#### BA_STRG_CNTNRS.STRD_CNTNR_TARE_WGT · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BA_STRG_CNTNRS.STRD_CNTNR_TARE_WGT` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 6 total / 6 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: STR.DISPALERT

```plsql
BEGIN
	IF :BA_STRG_CNTNRS.STRD_CNTNR_TARE_WGT < :GLOBAL.MIN_TARE_WGT THEN
		STR.DISPALERT('يجب ان تكون القيمة أكبر من أو يساوى ' ||:GLOBAL.MIN_TARE_WGT ,'CFG_ERROR');
		RAISE FORM_TRIGGER_FAILURE;
	END IF;
END;
```

#### BA_STRG_CNTNRS.STRD_CNTNR_GDS_WGT · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_CNTNRS.STRD_CNTNR_GDS_WGT` · Execution hierarchy: default (Override)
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

#### BA_STRG_CNTNRS.STRD_CNTNR_GDS_WGT · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BA_STRG_CNTNRS.STRD_CNTNR_GDS_WGT` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 28 total / 21 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: STR.DISPARBMSG

```plsql
DECLARE

	V_TOT_WT NUMBER := 0;
BEGIN
	IF :BA_STRG_CNTNRS.STRD_CNTNR_GDS_WGT <=0 THEN
		--STR.DISPALERT('يجب أن يكون الوزن أكبر من الصفر','ERROR');
		STR.DISPARBMSG(18,62,'ERROR');
		RAISE FORM_TRIGGER_FAILURE;

	ELSE

		SELECT NVL(SUM(ACTL_WGT),0)
		INTO V_TOT_WT
		FROM BA_STRG_REQ_ITEMS
		WHERE
			PORT_CD        = :BA_STRG_REQS.PORT_CD AND
			STRG_REQ_NBR   = :BA_STRG_REQS.STRG_REQ_NBR AND
			STRG_REQ_DT    = :BA_STRG_REQS.STRG_REQ_DT AND
			STRD_CNTNR_SEQ = :BA_STRG_CNTNRS.STRD_CNTNR_SEQ;

		IF :BA_STRG_CNTNRS.STRD_CNTNR_GDS_WGT < V_TOT_WT THEN
			--STR.DISPALERT('يجب أن يكون الوزن أكبر من مجموع أوزان الأصناف','ERROR');
			STR.DISPARBMSG(18,63,'ERROR');
			RAISE FORM_TRIGGER_FAILURE;
		END IF;

	END IF;
END;
```

#### BA_STRG_CNTNRS.STRD_SEAL_NBR · KEY-NEXT-ITEM

- Level: Item · Owner: `BA_STRG_CNTNRS.STRD_SEAL_NBR` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 3 total / 3 active (non-blank, non-comment)
- Built-ins: GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
	GO_ITEM('BA_STRG_CNTNRS.STRD_CNTNR_RMRKS');
END;
```

#### BA_STRG_CNTNRS.TRNFRD_SHPMT_SEQ · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_CNTNRS.TRNFRD_SHPMT_SEQ` · Execution hierarchy: default (Override)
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

#### BA_STRG_CNTNRS.TRNFR_SRCE_SAUDI_PORT_CD · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_CNTNRS.TRNFR_SRCE_SAUDI_PORT_CD` · Execution hierarchy: default (Override)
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

#### BA_STRG_CNTNRS.STRG_REQ_NBR · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_CNTNRS.STRG_REQ_NBR` · Execution hierarchy: default (Override)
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

#### BA_STRG_CNTNRS.PORT_CD · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_CNTNRS.PORT_CD` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ` · Execution hierarchy: default (Override)
- Lines: 77 total / 69 active (non-blank, non-comment)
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
   pl_id   ParamList;

 BEGIN
   pl_id := Get_Parameter_List('LOV_BA_STRG_ITEMS');
   IF Id_Null(pl_id) THEN
     pl_id := Create_Parameter_List('LOV_BA_STRG_ITEMS');
     IF Id_Null(pl_id) THEN
		Str.Dispalert('Error creating parameter list LOV_BA_STRG_REQS', 'SYSTEM_ERROR');
	      RAISE Form_Trigger_Failure;
     END IF;

   Add_Parameter(pl_id, 'WINDOW_TITLE ', TEXT_PARAMETER,'قائمة أصناف طلبات التخزين فى منطقة الايداع');
   Add_Parameter(pl_id, 'WINDOW_WIDTH ', TEXT_PARAMETER, 7.5);
   Add_Parameter(pl_id, 'WINDOW_X_POS', TEXT_PARAMETER, 0.4);
   Add_Parameter(pl_id, 'WINDOW_Y_POS', TEXT_PARAMETER, 1);
   Add_Parameter(pl_id, 'ROW_COUNT', TEXT_PARAMETER, 12);

   Add_Parameter(pl_id, 'P_PORT_CD', TEXT_PARAMETER,:BA_STRG_REQS.PORT_CD);
   Add_Parameter(pl_id, 'P_REQ_NBR', TEXT_PARAMETER,:BA_STRG_REQS.STRG_REQ_NBR);
   Add_Parameter(pl_id, 'P_REQ_DT', TEXT_PARAMETER,:BA_STRG_REQS.STRG_REQ_DT);

   CALL_FORM('LOV_BA_STRG_ITEMS.fmx',
              no_hide,
              no_replace,
              no_query_only,
              pl_id);

	IF  :GLOBAL.STRD_ITEM_SEQ IS NOT NULL THEN
		:GLOBAL.PORT_CD := :BA_STRG_REQS.PORT_CD;
		:GLOBAL.STRG_REQ_NBR := :BA_STRG_REQS.STRG_REQ_NBR;
		:GLOBAL.STRG_REQ_DT := :BA_STRG_REQS.STRG_REQ_DT;
		Clear_Block(No_Validate);
		EXECUTE_QUERY;
		:GLOBAL.STRD_ITEM_SEQ := NULL;
	END IF;
   Destroy_Parameter_List(pl_id);
   ELSE
	Str.DispAlert('Parameter list '||'LOV_BA_STRG_REQS'||' already EXISTS!','INFORMATION');
      RAISE Form_Trigger_Failure;
   END IF;

 END;
```

#### BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 20 total / 18 active (non-blank, non-comment)
- Built-ins: NAME_IN
- Program units (form): CGUV$CHK_SRI_PK
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE

```plsql
/* CGUV$CHK_KEYS_ON_VAL_FLD */
/* Check item value against unique or primary key */
BEGIN
  IF (name_in('BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ') IS NOT NULL OR name_in('BA_STRG_REQ_ITEMS.STRG_REQ_NBR') IS NOT NULL OR name_in('BA_STRG_REQ_ITEMS.STRG_REQ_DT') IS NOT NULL OR name_in('BA_STRG_REQ_ITEMS.PORT_CD') IS NOT NULL) THEN
  CGUV$CHK_SRI_PK(
    :BA_STRG_REQ_ITEMS.PORT_CD          /* IN : Item value                                                                                                                                                                                  */
   ,:BA_STRG_REQ_ITEMS.STRG_REQ_DT      /* IN : Item value                                                                                                                                                                                  */
   ,:BA_STRG_REQ_ITEMS.STRG_REQ_NBR     /* IN : Item value                                                                                                                                                                                  */
   ,:BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ);  /* IN : Item value                                                                                                                                                                                  */
  Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'المسلسل بالطلب,رقم طلب التخزين,تاريخ الط' ), 'E', 'OFG', 6);
  Des$Form_errors.RAISE_FAILURE;
  ELSE
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(78, '<p1> must be entered', 'المسلسل بالطلب' ), 'E', 'OFG', 78);
      Des$Form_errors.RAISE_FAILURE;
  END IF;
EXCEPTION
  WHEN NO_DATA_FOUND THEN NULL;
  WHEN OTHERS THEN
    CGTE$OTHER_EXCEPTIONS;
END;
```

#### BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ · KEY-NEXT-ITEM

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 19 total / 18 active (non-blank, non-comment)
- Built-ins: CLEAR_BLOCK, EXECUTE_QUERY, GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
DECLARE
	STORAGE_COUNT NUMBER;
BEGIN
	IF :BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ IS NOT NULL THEN
		:GLOBAL.PORT_CD := :BA_STRG_REQS.PORT_CD;
		:GLOBAL.STRG_REQ_NBR := :BA_STRG_REQS.STRG_REQ_NBR;
		:GLOBAL.STRG_REQ_DT := :BA_STRG_REQS.STRG_REQ_DT;
		:GLOBAL.STRD_ITEM_SEQ := :BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ;
		CLEAR_BLOCK(NO_VALIDATE);
		EXECUTE_QUERY(NO_VALIDATE);
		:GLOBAL.Execute_Query_Now := 0;
	END IF;

	IF :BA_STRG_REQS.GOODS_ORIGIN_CD = 2 THEN
		GO_ITEM('BA_STRG_REQ_ITEMS.GDS_TYPE_CD');
	ELSE
		GO_ITEM('BA_STRG_REQ_ITEMS.MFST_NBR2');
	END IF;
END;
```

#### BA_STRG_REQ_ITEMS.STRD_ITEM_LOV_BUT · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.STRD_ITEM_LOV_BUT` · Execution hierarchy: default (Override)
- Lines: 7 total / 5 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
NULL;

BEGIN
  go_item('BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ');
  do_key('List_values');
END;
```

#### BA_STRG_REQ_ITEMS.GDS_TYPE_CD · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.GDS_TYPE_CD` · Execution hierarchy: default (Override)
- Lines: 75 total / 66 active (non-blank, non-comment)
- Built-ins: ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, GET_BLOCK_PROPERTY, GET_ITEM_PROPERTY, GET_PARAMETER_LIST, GET_RECORD_PROPERTY, ID_NULL, RAISE FORM_TRIGGER_FAILURE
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
   pl_id   ParamList;
   pl_name VARCHAR2(100) := 'OIL_BUYERS_PARAM';
   RET NUMBER;

 BEGIN
   pl_id := Get_Parameter_List(pl_name);
   IF Id_Null(pl_id) THEN
     pl_id := Create_Parameter_List(pl_name);
     IF Id_Null(pl_id) THEN
       ret := Str.Dispalert('Error creating parameter list '||pl_name, 'SYSTEM_ERROR');
       RAISE Form_Trigger_Failure;
     END IF;

   Add_Parameter(pl_id, 'WINDOW_TITLE', TEXT_PARAMETER, 'قائمة أنواع البضائع');
   Add_Parameter(pl_id, 'WINDOW_WIDTH ', TEXT_PARAMETER, 4.3);
   Add_Parameter(pl_id, 'WINDOW_X_POS', TEXT_PARAMETER, 1.8);
   Add_Parameter(pl_id, 'WINDOW_Y_POS', TEXT_PARAMETER, .8);
   Add_Parameter(pl_id, 'ROW_COUNT', TEXT_PARAMETER, 12);

   CALL_FORM('LOV_GOODS_TYPES.fmx ',
              no_hide,
              no_replace,
              no_query_only,
              pl_id);

 	IF  :GLOBAL.GDS_TYPE_CD IS NOT NULL THEN
		:BA_STRG_REQ_ITEMS.GDS_TYPE_CD := :GLOBAL.GDS_TYPE_CD;
		:BA_STRG_REQ_ITEMS.GDS_DESC := :GLOBAL.GDS_TYPE_DESC ;
		:GLOBAL.GDS_TYPE_CD := NULL;
		:GLOBAL.GDS_TYPE_DESC := NULL;
 	END IF;


   Destroy_Parameter_List(pl_id);
   ELSE
     ret := Str.DispAlert('Parameter list '||pl_name||' already EXISTS!','INFORMATION');
     RAISE Form_Trigger_Failure;
   END IF;
 END;
```

#### BA_STRG_REQ_ITEMS.GDS_TYPE_CD · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.GDS_TYPE_CD` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 55 total / 47 active (non-blank, non-comment)
- Built-ins: NAME_IN, SET_ITEM_PROPERTY, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CGFK$CHK_BA_STRG_REQ_ITEMS_SRI
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE, INTRFACE.MAKE_FIELD_ENTRABLE, STR.DISPARBMSG

```plsql
DECLARE
	V_REQ NUMBER;
	V_STATUS NUMBER;

BEGIN

	SELECT GDS_TYPE_DESC,MARK_REQ,GDS_TYPE_STAT
	INTO :BA_STRG_REQ_ITEMS.STRG_GDS_TYPE_DESC,V_REQ,V_STATUS
	FROM SEA_GOODS_TYPES
	WHERE GDS_TYPE_CD = :BA_STRG_REQ_ITEMS.GDS_TYPE_CD;

	IF V_STATUS <> 1 THEN
		--STR.DISPALERT('نوع الصنف غير فعال','ERROR');
		STR.DISPARBMSG(18,202,'ERROR');
		RAISE FORM_trigger_failure;
	END IF;

	IF V_REQ = 0 THEN
		SET_ITEM_PROPERTY('BA_STRG_REQ_ITEMS.STRD_ITEM_MARK',REQUIRED,PROPERTY_FALSE);
		INTRFACE.MAKE_FIELD_ENTRABLE('BA_STRG_REQ_ITEMS.PKG_TYPE_CD',TRUE);
		INTRFACE.MAKE_FIELD_ENTRABLE('BA_STRG_REQ_ITEMS.ACTL_QTY',TRUE);
		:GLOBAL.GDS_TYPE_CD := 0;
	ELSE
		:BA_STRG_REQ_ITEMS.PKG_TYPE_CD := 2;
		:BA_STRG_REQ_ITEMS.STRG_PKG_TYPE_DESC := 'وحدة';
		:BA_STRG_REQ_ITEMS.ACTL_QTY := 1;
		:GLOBAL.GDS_TYPE_CD := 1;
		SET_ITEM_PROPERTY('BA_STRG_REQ_ITEMS.STRD_ITEM_MARK',REQUIRED,PROPERTY_TRUE);
		INTRFACE.MAKE_FIELD_ENTRABLE('BA_STRG_REQ_ITEMS.PKG_TYPE_CD',FALSE);
		INTRFACE.MAKE_FIELD_ENTRABLE('BA_STRG_REQ_ITEMS.ACTL_QTY',FALSE);
	END IF;

EXCEPTION
	WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
		RAISE FORM_trigger_failure;
END;
/* CGFK$VALDIDATE_FK_OVF */
/* Check that foreign key value exists in referenced table */
BEGIN
  IF (name_in('BA_STRG_REQ_ITEMS.GDS_TYPE_CD') IS NOT NULL) THEN
    BEGIN
      CGFK$CHK_BA_STRG_REQ_ITEMS_SRI(
        :BA_STRG_REQ_ITEMS.L_SGT_GDS_TYPE_STAT    /* MOD: Value in Item :BA_STRG_REQ_ITEMS.L_SGT_GDS_TYPE_STAT.                                                                                                                               */
       ,:BA_STRG_REQ_ITEMS.L_SGT_MARK_REQ         /* MOD: Value in Item :BA_STRG_REQ_ITEMS.L_SGT_MARK_REQ.                                                                                                                                    */
       ,:BA_STRG_REQ_ITEMS.STRG_GDS_TYPE_DESC     /* MOD: Value in Item :BA_STRG_REQ_ITEMS.STRG_GDS_TYPE_DESC.                                                                                                                                */
       ,:BA_STRG_REQ_ITEMS.GDS_TYPE_CD        );  /* IN : Value in Item :BA_STRG_REQ_ITEMS.GDS_TYPE_CD.                                                                                                                                       */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(13, 'This <p1> does not exist', 'نوع البضاعة' ), 'E', 'OFG', 13);
        Des$Form_errors.RAISE_FAILURE;
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
END;
```

#### BA_STRG_REQ_ITEMS.GDS_TYPE_CD2 · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.GDS_TYPE_CD2` · Execution hierarchy: default (Override)
- Lines: 6 total / 4 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGLY$WHEN_BUTTON_PRESSED */
/* Replicate default menu functionality */
BEGIN
  go_item('BA_STRG_REQ_ITEMS.GDS_TYPE_CD');
  do_key('List_values');
END;
```

#### BA_STRG_REQ_ITEMS.STRG_GDS_TYPE_DESC · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.STRG_GDS_TYPE_DESC` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEMS.TRNFR_SRCE_SAUDI_PORT_CD · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.TRNFR_SRCE_SAUDI_PORT_CD` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEMS.STRD_ITEM_MARK · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.STRD_ITEM_MARK` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEMS.STRD_ITEM_MARK · KEY-NEXT-ITEM

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.STRD_ITEM_MARK` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 3 total / 3 active (non-blank, non-comment)
- Built-ins: GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
	GO_ITEM('BA_STRG_REQ_ITEMS.PKG_TYPE_CD');
END;
```

#### BA_STRG_REQ_ITEMS.PKG_TYPE_CD · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.PKG_TYPE_CD` · Execution hierarchy: default (Override)
- Lines: 75 total / 66 active (non-blank, non-comment)
- Built-ins: ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, GET_BLOCK_PROPERTY, GET_ITEM_PROPERTY, GET_PARAMETER_LIST, GET_RECORD_PROPERTY, ID_NULL, RAISE FORM_TRIGGER_FAILURE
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
   pl_id   ParamList;
   PL_NAME VARCHAR2(100) := 'PKG_TYPE_CD_LOV';
 BEGIN
   pl_id := Get_Parameter_List(PL_NAME);
   IF Id_Null(pl_id) THEN
     pl_id := Create_Parameter_List(PL_NAME);
     IF Id_Null(pl_id) THEN
       Str.Dispalert('Error creating parameter list ' || PL_NAME , 'SYSTEM_ERROR');
       RAISE Form_Trigger_Failure;
     END IF;

   Add_Parameter(pl_id, 'WINDOW_TITLE ', TEXT_PARAMETER,'قائمة أنواع الطرود');
   Add_Parameter(pl_id, 'WINDOW_WIDTH ', TEXT_PARAMETER, 4.6);
   Add_Parameter(pl_id, 'WINDOW_X_POS', TEXT_PARAMETER, 1.8);
   Add_Parameter(pl_id, 'WINDOW_Y_POS', TEXT_PARAMETER, 0.8);
   Add_Parameter(pl_id, 'ROW_COUNT', TEXT_PARAMETER, 12);
   Add_Parameter(pl_id, 'STATUS', TEXT_PARAMETER, 1);

   CALL_FORM('LOV_PKG_TYPE_CD.fmx ',
              no_hide,
              no_replace,
              no_query_only,
              pl_id);


 	IF  :GLOBAL.PKG_TYPE_CD IS NOT NULL THEN
  		:BA_STRG_REQ_ITEMS.PKG_TYPE_CD        :=:GLOBAL.PKG_TYPE_CD ;
    		:BA_STRG_REQ_ITEMS.STRG_PKG_TYPE_DESC :=:GLOBAL.PKG_TYPE_DESC;
		:GLOBAL.PKG_TYPE_CD  := NULL;
		:GLOBAL.PKG_TYPE_DESC := NULL;
 	END IF;

   Destroy_Parameter_List(pl_id);
   ELSE
     Str.DispAlert('Parameter list '|| PL_NAME ||' already EXISTS!','INFORMATION');
     RAISE Form_Trigger_Failure;
   END IF;

 END;
```

#### BA_STRG_REQ_ITEMS.PKG_TYPE_CD · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.PKG_TYPE_CD` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 39 total / 31 active (non-blank, non-comment)
- Built-ins: NAME_IN, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CGFK$CHK_BA_STRG_REQ_ITEMS_3
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE, STR.DISPARBMSG

```plsql
DECLARE
	STATUS  NUMBER;
BEGIN


	SELECT  PKG_TYPE_STATUS
	INTO    STATUS
	FROM    PKG_TYPES
	WHERE   PKG_TYPE_CD = :BA_STRG_REQ_ITEMS.PKG_TYPE_CD;

 	IF STATUS <> 1 THEN
		--STR.DISPALERT('نوع الطرد غير فعال','ERROR');
		STR.DISPARBMSG(18,201,'ERROR');
		RAISE  FORM_TRIGGER_FAILURE;
	END IF;


  EXCEPTION
	  WHEN NO_DATA_FOUND THEN
		 RAISE FORM_TRIGGER_FAILURE;
END;
/* CGFK$VALDIDATE_FK_OVF */
/* Check that foreign key value exists in referenced table */
BEGIN
  IF (name_in('BA_STRG_REQ_ITEMS.PKG_TYPE_CD') IS NOT NULL) THEN
    BEGIN
      CGFK$CHK_BA_STRG_REQ_ITEMS_3(
        :BA_STRG_REQ_ITEMS.L_PT_PKG_TYPE_STATUS    /* MOD: Value in Item :BA_STRG_REQ_ITEMS.L_PT_PKG_TYPE_STATUS.                                                                                                                             */
       ,:BA_STRG_REQ_ITEMS.STRG_PKG_TYPE_DESC      /* MOD: Value in Item :BA_STRG_REQ_ITEMS.STRG_PKG_TYPE_DESC.                                                                                                                               */
       ,:BA_STRG_REQ_ITEMS.PKG_TYPE_CD         );  /* IN : Value in Item :BA_STRG_REQ_ITEMS.PKG_TYPE_CD.                                                                                                                                      */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(13, 'This <p1> does not exist', 'نـــــــوع الطـــرد' ), 'E', 'OFG', 13);
        Des$Form_errors.RAISE_FAILURE;
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
END;
```

#### BA_STRG_REQ_ITEMS.PKG_TYPE_CD2 · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.PKG_TYPE_CD2` · Execution hierarchy: default (Override)
- Lines: 6 total / 4 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGLY$WHEN_BUTTON_PRESSED */
/* Replicate default menu functionality */
BEGIN
  go_item('BA_STRG_REQ_ITEMS.PKG_TYPE_CD');
  do_key('List_values');
END;
```

#### BA_STRG_REQ_ITEMS.STRG_PKG_TYPE_DESC · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.STRG_PKG_TYPE_DESC` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEMS.ACTL_QTY · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.ACTL_QTY` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEMS.ACTL_WGT · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.ACTL_WGT` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEMS.STRD_CNTNR_SEQ · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.STRD_CNTNR_SEQ` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEMS.STRD_CNTNR_SEQ · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.STRD_CNTNR_SEQ` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 19 total / 17 active (non-blank, non-comment)
- Built-ins: NAME_IN
- Program units (form): CGFK$CHK_BA_STRG_REQ_ITEMS_4
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.PUSH

```plsql
/* CGFK$VALDIDATE_FK_OVF */
/* Check that foreign key value exists in referenced table */
BEGIN
  IF (name_in('BA_STRG_REQ_ITEMS.STRD_CNTNR_SEQ') IS NOT NULL AND name_in('BA_STRG_REQ_ITEMS.STRG_REQ_NBR') IS NOT NULL AND name_in('BA_STRG_REQ_ITEMS.STRG_REQ_DT') IS NOT NULL AND name_in('BA_STRG_REQ_ITEMS.PORT_CD') IS NOT NULL) THEN
    BEGIN
      CGFK$CHK_BA_STRG_REQ_ITEMS_4(
        :BA_STRG_REQ_ITEMS.L_BSC_CNTNR_MRK    /* MOD: Value in Item :BA_STRG_REQ_ITEMS.L_BSC_CNTNR_MRK.                                                                                                                                       */
       ,:BA_STRG_REQ_ITEMS.STRG_REQ_DT        /* IN : Value in Item :BA_STRG_REQ_ITEMS.STRG_REQ_DT.                                                                                                                                           */
       ,:BA_STRG_REQ_ITEMS.PORT_CD            /* IN : Value in Item :BA_STRG_REQ_ITEMS.PORT_CD.                                                                                                                                               */
       ,:BA_STRG_REQ_ITEMS.STRG_REQ_NBR       /* IN : Value in Item :BA_STRG_REQ_ITEMS.STRG_REQ_NBR.                                                                                                                                          */
       ,:BA_STRG_REQ_ITEMS.STRD_CNTNR_SEQ );  /* IN : Value in Item :BA_STRG_REQ_ITEMS.STRD_CNTNR_SEQ.                                                                                                                                        */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('مسلسل حاوية غير موجود', 'W', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
END;
```

#### BA_STRG_REQ_ITEMS.STRD_CNTNR_SEQ2 · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.STRD_CNTNR_SEQ2` · Execution hierarchy: default (Override)
- Lines: 6 total / 4 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGLY$WHEN_BUTTON_PRESSED */
/* Replicate default menu functionality */
BEGIN
  go_item('BA_STRG_REQ_ITEMS.STRD_CNTNR_SEQ');
  do_key('List_values');
END;
```

#### BA_STRG_REQ_ITEMS.L_BSC_CNTNR_MRK · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.L_BSC_CNTNR_MRK` · Execution hierarchy: default (Override)
- Lines: 41 total / 36 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: STR.DISPALERT

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
DECLARE
	V_CHARS        VARCHAR2(50) := 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
	V_NUMBERS      VARCHAR2(50) := '0123456789';
	V_STR_TXT      VARCHAR2(50);
	V_CURR_CHECK_STR VARCHAR2(50);
	V_BTRUE 	NUMBER;
BEGIN
	IF :System.TRIGGER_ITEM = :System.CURSOR_ITEM THEN
		IF :System.Cursor_Value IS NOT NULL THEN
			V_STR_TXT    := :System.Cursor_Value;
			V_BTRUE := 0;
			-- CHECK FIRST 4 CHARACTERS
			FOR I IN 1..4 LOOP
				IF INSTR(V_CHARS,SUBSTR(V_STR_TXT,I,1))= 0 THEN
						V_BTRUE := 1;
				END IF;
			END LOOP;
			-- CHECK THE FIFTH CHARACTER IS SPACE
			IF SUBSTR(V_STR_TXT,5,1)<> ' ' THEN
					V_BTRUE := 1;
			END IF;
			-- CHECK THE REMAIN CHARACTER LENGTH MORE THAN 4 AND IS NUMBER
			V_CURR_CHECK_STR := SUBSTR(V_STR_TXT,6);
			IF LENGTH(V_CURR_CHECK_STR) >= 4 THEN
				FOR I IN 6..LENGTH(V_STR_TXT) LOOP
					IF INSTR(V_NUMBERS,SUBSTR(V_STR_TXT,I,1))= 0 THEN
							V_BTRUE := 1;
					END IF;
				END LOOP;
			ELSE
					V_BTRUE := 1;
			END IF;
			IF V_BTRUE = 1 THEN
				STR.DISPALERT('رقم الحاوية غير صحيح','CFG_ERROR');
				RAISE FORM_TRIGGER_FAILURE;
			END IF;
		END IF;
	END IF;

END;
```

#### BA_STRG_REQ_ITEMS.L_BSC_CNTNR_MRK · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.L_BSC_CNTNR_MRK` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEMS.TRNFRD_SHPMT_SEQ · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.TRNFRD_SHPMT_SEQ` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEMS.L_SGT_GDS_TYPE_STAT · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.L_SGT_GDS_TYPE_STAT` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEMS.L_PT_PKG_TYPE_STATUS · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.L_PT_PKG_TYPE_STATUS` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEMS.PKGS_WGT_BALC · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.PKGS_WGT_BALC` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEMS.STRG_REQ_NBR · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.STRG_REQ_NBR` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEMS.PORT_CD · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.PORT_CD` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEMS.REPKG_REQ_NBR · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.REPKG_REQ_NBR` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEMS.PKGS_QTY_BALC · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.PKGS_QTY_BALC` · Execution hierarchy: default (Override)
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
| TITLE | KEY-LISTVAL | 5 | MISSING SOURCE (OLB parent) | TITLE.CGSO$CHAR_ARB_ED, TITLE.CGSO$CHAR_ARB_DO_ENB_Y, TITLE.CGSO$CHAR_ARB_MLINE, TITLE.CGSO$CHAR_ARB, TITLE.CGSO$CHAR_ARB_DO |
| EDI_MSG | WHEN-BUTTON-PRESSED | 1 | MISSING SOURCE (OLB parent) | EDI_MSG.EDI_MSG_LOVE_BUT |
| LSIDE | WHEN-MOUSE-ENTER | 50 | MISSING SOURCE (OLB parent) | LSIDE.FN1 … LSIDE.FN26 |
| LSIDE | WHEN-MOUSE-LEAVE | 50 | MISSING SOURCE (OLB parent) | LSIDE.FN1 … LSIDE.FN26 |
| LSIDE | WHEN-MOUSE-CLICK | 50 | MISSING SOURCE (OLB parent) | LSIDE.FN1 … LSIDE.FN26 |
| TOOLBAR | WHEN-BUTTON-PRESSED | 8 | MISSING SOURCE (OLB parent) | TOOLBAR.CLEAR_ALL … TOOLBAR.PAGE_UP |

## 7. LOVs & Record Groups

| LOV | Title | Record group | Return items (column → item) | Attached to items | Validate from list | Auto-display |
|---|---|---|---|---|---|---|
| CGDV$BA_STRG_REQS_ISN_TYPE | Valid values for Isn Type | CGDV$ISN_TYPE | RV_LOW_VALUE → BA_STRG_REQS.ISN_TYPE | BA_STRG_REQS.ISN_TYPE | not in XML (item property `ValidateFromList` absent → default/OLB) | default/OLB |
| CGFK$BA_STRG_REQ_ITEMS_STRD_CN | Valid values for الحـاوية بالتخزين | CGFK$BA_STRG_REQ_ITEMS_STRD_CN | STRD_CNTNR_SEQ → BA_STRG_REQ_ITEMS.STRD_CNTNR_SEQ | BA_STRG_REQ_ITEMS.STRD_CNTNR_SEQ | not in XML (item property `ValidateFromList` absent → default/OLB) | default/OLB |
| CGFK$BA_STRG_REQ_ITEMS_PKG_TYP | Valid values for نـــــــوع الطـــرد | CGFK$BA_STRG_REQ_ITEMS_PKG_TYP | PKG_TYPE_CD → BA_STRG_REQ_ITEMS.PKG_TYPE_CD; L_PT_PKG_TYPE_STATUS → BA_STRG_REQ_ITEMS.L_PT_PKG_TYPE_STATUS; STRG_PKG_TYPE_DESC → BA_STRG_REQ_ITEMS.STRG_PKG_TYPE_DESC | BA_STRG_REQ_ITEMS.PKG_TYPE_CD | not in XML (item property `ValidateFromList` absent → default/OLB) | default/OLB |
| CGFK$BA_STRG_REQ_ITEMS_GDS_TYP | Valid values for نوع البضاعة | CGFK$BA_STRG_REQ_ITEMS_GDS_TYP | GDS_TYPE_CD → BA_STRG_REQ_ITEMS.GDS_TYPE_CD; STRG_GDS_TYPE_DESC → BA_STRG_REQ_ITEMS.STRG_GDS_TYPE_DESC; L_SGT_MARK_REQ → BA_STRG_REQ_ITEMS.L_SGT_MARK_REQ; L_SGT_GDS_TYPE_STAT → BA_STRG_REQ_ITEMS.L_SGT_GDS_TYPE_STAT | BA_STRG_REQ_ITEMS.GDS_TYPE_CD | not in XML (item property `ValidateFromList` absent → default/OLB) | default/OLB |
| CGFK$BA_STRG_CNTNRS_STRD_CNTNR | Valid values for نـــوع الحــــــاويـــــــة | CGFK$BA_STRG_CNTNRS_STRD_CNTNR | STRD_CNTNR_TYPE_CD → BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD; STRD_CNTNR_TYPE → BA_STRG_CNTNRS.STRD_CNTNR_TYPE | BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD | not in XML (item property `ValidateFromList` absent → default/OLB) | default/OLB |

### 7.1 Record groups

#### CGDV$ISN_TYPE
- Type: Query · Attached to LOV: yes · Comment: CGDV.D.ISN_TYPE.L
- Columns: RV_LOW_VALUE (1)

```sql
SELECT  substr(RV_LOW_VALUE,1,1)  RV_LOW_VALUE
FROM    CG_REF_CODES
WHERE   RV_DOMAIN = 'ISN_TYPE'
ORDER BY  RV_LOW_VALUE
```


#### CGLT$CVS_DATA
- Type: Static · Attached to LOV: NO
- Columns: NAME (50), MASTER_TAB (50), PAGE (50), WINDOW (50), STACK_CANVAS (2000), BLOCKS (2000), NAV_ITEM (100), EXTRA_TEXT (500)
- Static values: {"Index": "1", "Value": "CG$M_TAB_1_PAGE_1"}; {"Index": "2", "Value": "CG$M_TAB_1_PAGE_2"}; {"Index": "1", "Value": "CG$M_TAB_1"}; {"Index": "2", "Value": "CG$M_TAB_1"}; {"Index": "1", "Value": "CG$PAGE_1"}; {"Index": "2", "Value": "CG$PAGE_1"}; {"Index": "1", "Value": "CGSO$WINDOW_1"}; {"Index": "2", "Value": "CGSO$WINDOW_1"}; {"Index": "1", "Value": ""}; {"Index": "2", "Value": ""}; {"Index": "1", "Value": "BA_STRG_CNTNRS"}; {"Index": "2", "Value": "BA_STRG_REQ_ITEMS"}; {"Index": "1", "Value": "BA_STRG_CNTNRS.STRD_CNTNR_SEQ"}; {"Index": "2", "Value": "BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ"}; {"Index": "1", "Value": ""}; {"Index": "2", "Value": ""}


#### CGFK$BA_STRG_REQ_ITEMS_STRD_CN
- Type: Query · Attached to LOV: yes
- Columns: STRD_CNTNR_SEQ Number(4)

```sql
SELECT L_BSC.STRD_CNTNR_SEQ  STRD_CNTNR_SEQ  /* CG$FK */
      ,L_BSC.STRG_REQ_NBR  STRG_REQ_NBR
      ,L_BSC.STRG_REQ_DT  STRG_REQ_DT
      ,L_BSC.PORT_CD  PORT_CD
      ,L_BSC.CNTNR_MRK  L_BSC_CNTNR_MRK
FROM   BA_STRG_CNTNRS L_BSC
WHERE  L_BSC.STRG_REQ_NBR = :BA_STRG_REQ_ITEMS.STRG_REQ_NBR
AND    L_BSC.STRG_REQ_DT = :BA_STRG_REQ_ITEMS.STRG_REQ_DT
AND    L_BSC.PORT_CD = :BA_STRG_REQ_ITEMS.PORT_CD
```


#### CGFK$BA_STRG_REQ_ITEMS_PKG_TYP
- Type: Query · Attached to LOV: yes
- Columns: PKG_TYPE_CD Number(3), L_PT_PKG_TYPE_STATUS Number(1), STRG_PKG_TYPE_DESC (60)

```sql
SELECT L_PT2.PKG_TYPE_CD  PKG_TYPE_CD  /* CG$FK */
      ,L_PT2.PKG_TYPE_STATUS  L_PT_PKG_TYPE_STATUS
      ,L_PT2.PKG_TYPE_DESC  STRG_PKG_TYPE_DESC
FROM   PKG_TYPES L_PT2
```


#### CGFK$BA_STRG_REQ_ITEMS_GDS_TYP
- Type: Query · Attached to LOV: yes
- Columns: GDS_TYPE_CD Number(2), STRG_GDS_TYPE_DESC (60), L_SGT_MARK_REQ Number(1), L_SGT_GDS_TYPE_STAT Number(1)

```sql
SELECT L_SGT.GDS_TYPE_CD  GDS_TYPE_CD  /* CG$FK */
      ,L_SGT.GDS_TYPE_DESC  STRG_GDS_TYPE_DESC
      ,L_SGT.MARK_REQ  L_SGT_MARK_REQ
      ,L_SGT.GDS_TYPE_STAT  L_SGT_GDS_TYPE_STAT
FROM   SEA_GOODS_TYPES L_SGT
```


#### CGFK$BA_STRG_CNTNRS_STRD_CNTNR
- Type: Query · Attached to LOV: yes
- Columns: STRD_CNTNR_TYPE_CD Number(2), STRD_CNTNR_TYPE (40)

```sql
SELECT L_CNTT2.CNTNR_TYPE_CD  STRD_CNTNR_TYPE_CD  /* CG$FK */
      ,L_CNTT2.CNTNR_TYPE  STRD_CNTNR_TYPE
FROM   CNTNR_TYPES L_CNTT2
```



## 8. Canvases & Windows

| Canvas | Type | Window | Size (W×H) | Viewport | Tab pages | Items shown | Subclassed from |
|---|---|---|---|---|---|---|---|
| LSIDE | Content (default) / OLB | default/OLB | – | – | – | 0: – | CIC_OLB.olb:LSIDE |
| EDI_MSG | Content (default) / OLB | default/OLB | – | – | – | 0: – | CIC_OLB.olb:EDI_MSG |
| TITLE | Content (default) / OLB | default/OLB | – | – | – | 0: – | CIC_OLB.olb:TITLE |
| TOOLBAR | Content (default) / OLB | default/OLB | – | – | – | 0: – | CIC_OLB.olb:TOOLBAR |
| CG$PAGE_1 | Content (default) / OLB | CGSO$WINDOW_1 | 8300×5118 | 0×4800 | – | 9: PORT_CD, L_SDP_PORT_NAME, REQ_STA_CD, STRG_REQ_NBR, STRG_REQ_DT, OWNER_NAME, GOODS_ORIGIN_CD, STRG_DIRECTION_CD, STRG_REQ_RMRKS | cic_olb.olb:CGSO$CANVAS |
| CG$M_TAB_1 | Content (default) / OLB | default/OLB | 8383×2801 | 8383×2801 | CG$M_TAB_1_PAGE_1, CG$M_TAB_1_PAGE_2 | 26: STRD_CNTNR_SEQ, STRD_CNT_LOV_BUT, STRD_CNTNR_MRK, STRD_CNTNR_TYPE_CD, STRD_CNTNR_TYPE_CD2, STRD_CNTNR_TYPE, STRD_CNTNR_TARE_WGT, STRD_CNTNR_GDS_WGT, STRD_SEAL_NBR, STRD_CNTNR_RMRKS, STRD_ITEM_SEQ, STRD_ITEM_LOV_BUT, GDS_TYPE_CD, GDS_TYPE_CD2, STRG_GDS_TYPE_DESC, GDS_DESC, STRD_ITEM_MARK, PKG_TYPE_CD, PKG_TYPE_CD2, STRG_PKG_TYPE_DESC, ACTL_QTY, ACTL_WGT, STRD_CNTNR_SEQ, STRD_CNTNR_SEQ2, L_BSC_CNTNR_MRK, STRD_ITEM_RMRKS | cic_olb.olb:CGSO$CANVAS_TAB |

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
| CG$M_TAB_1 | CG_BOILERPLATE_GROUP | Group | – |
| CG$M_TAB_1 | CG_RECT_1 | not in XML (OLB sub-object) | CIC_OLB.olb:CG_RECT |
| CG$M_TAB_1 | CG_BOILERPLATE_GROUP | Group | – |
| CG$M_TAB_1 | CG_RECT_1 | not in XML (OLB sub-object) | CIC_OLB.olb:CG_RECT |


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
| 15 | CG$WHEN_NEW_FORM_INSTANCE | Procedure | 37 / 21 | FORM.KEY-CLRFRM, FORM.WHEN-NEW-FORM-INSTANCE | – | CGBS$SET_QUERY_MODE, CGDV$POPULATE_DYNAMIC_LISTS, CGLY$CANVAS_MANAGEMENT | CGBS$.SET_RELATIONS, CGLT$TAB_BLOCKS.CGLT$NEW_BLOCK, CGTE$OTHER_EXCEPTIONS |
| 16 | CGDV$POPULATE_DYNAMIC_LISTS | Procedure | 34 / 29 | PU CG$WHEN_NEW_FORM_INSTANCE | CREATE_GROUP_FROM_QUERY, DELETE_GROUP, POPULATE_GROUP, POPULATE_LIST | – | – |
| 17 | CGFK$QRY_BA_STRG_REQS_BASR_SDP | Procedure | 22 / 20 | BA_STRG_REQS.POST-QUERY | – | – | – |
| 18 | CGFK$CHK_BA_STRG_REQS_BASR_SDP | Procedure | 22 / 20 | not referenced in XML code | – | – | – |
| 19 | CGFK$CHK_BA_STRG_CNTNRS_BSC_TS | Procedure | 28 / 26 | not referenced in XML code | – | – | CG$DUMMY |
| 20 | CGFK$QRY_BA_STRG_CNTNRS_BSC_CT | Procedure | 22 / 20 | BA_STRG_CNTNRS.POST-QUERY | – | – | – |
| 21 | CGFK$CHK_BA_STRG_CNTNRS_BSC_CT | Procedure | 22 / 20 | BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD.WHEN-VALIDATE-ITEM | – | – | – |
| 22 | CG$SPSS4130_GLOBALS | Package Spec | 5 / 4 | BA_STRG_CNTNRS.POST-QUERY, BA_STRG_CNTNRS.PRE-QUERY, BA_STRG_REQ_ITEMS.POST-QUERY, BA_STRG_REQ_ITEMS.PRE-QUERY | – | – | – |
| 23 | CGFK$CHK_BA_STRG_CNTNRS_BSC_BA | Procedure | 26 / 24 | not referenced in XML code | – | – | CG$DUMMY |
| 24 | CGUV$CHK_BSC_PK | Procedure | 31 / 28 | BA_STRG_CNTNRS.STRD_CNTNR_SEQ.WHEN-VALIDATE-ITEM | – | – | CG$DUMMY |
| 25 | CGFK$QRY_BA_STRG_REQ_ITEMS_SRI | Procedure | 28 / 26 | BA_STRG_REQ_ITEMS.POST-QUERY | – | – | – |
| 26 | CGFK$CHK_BA_STRG_REQ_ITEMS_SRI | Procedure | 28 / 26 | BA_STRG_REQ_ITEMS.GDS_TYPE_CD.WHEN-VALIDATE-ITEM | – | – | – |
| 27 | CGFK$CHK_BA_STRG_REQ_ITEMS_2 | Procedure | 28 / 26 | not referenced in XML code | – | – | CG$DUMMY |
| 28 | CGFK$QRY_BA_STRG_REQ_ITEMS_2 | Procedure | 25 / 23 | BA_STRG_REQ_ITEMS.POST-QUERY | – | – | – |
| 29 | CGFK$CHK_BA_STRG_REQ_ITEMS_3 | Procedure | 25 / 23 | BA_STRG_REQ_ITEMS.PKG_TYPE_CD.WHEN-VALIDATE-ITEM | – | – | – |
| 30 | CGFK$QRY_BA_STRG_REQ_ITEMS_3 | Procedure | 30 / 28 | BA_STRG_REQ_ITEMS.POST-QUERY | – | – | – |
| 31 | CGFK$CHK_BA_STRG_REQ_ITEMS_4 | Procedure | 30 / 28 | BA_STRG_REQ_ITEMS.STRD_CNTNR_SEQ.WHEN-VALIDATE-ITEM | – | – | – |
| 32 | CGFK$CHK_BA_STRG_REQ_ITEMS_5 | Procedure | 26 / 24 | not referenced in XML code | – | – | CG$DUMMY |
| 33 | CGUV$CHK_SRI_PK | Procedure | 31 / 28 | BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ.WHEN-VALIDATE-ITEM | – | – | CG$DUMMY |
| 34 | CGRI$CHK_BA_STRG_CNTNRS | Procedure | 35 / 30 | not referenced in XML code | – | – | CG$DUMMY, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE |
| 35 | CGRI$CHK_BA_STRG_REQ_ITEMS | Procedure | 55 / 47 | not referenced in XML code | – | – | CG$DUMMY, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE |
| 36 | CGTE$CHECK_CONSTRAINT_VIO | Function | 49 / 41 | BA_STRG_CNTNRS.ON-ERROR, BA_STRG_REQS.ON-ERROR, BA_STRG_REQ_ITEMS.ON-ERROR | – | – | CGTE$STRIP_CONSTRAINT, CGTE$STRIP_FIRST_ERROR, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH |
| 37 | CGLY$DISPLAY_CANVASES | Procedure | 25 / 23 | PU CGLY$CANVAS_MANAGEMENT | GET_VIEW_PROPERTY | CGLY$RAISE_CANVAS | – |
| 38 | CGLY$GET_RELATED_CANVASES | Procedure | 16 / 13 | FORM.WHEN-NEW-BLOCK-INSTANCE, PU CGLY$CANVAS_MANAGEMENT | GET_VIEW_PROPERTY | – | – |
| 39 | CGLY$RAISE_CANVAS | Procedure | 10 / 8 | PU CGLY$DISPLAY_CANVASES | SET_VIEW_PROPERTY | – | – |
| 40 | CGLY$CANVAS_MANAGEMENT | Procedure | 20 / 18 | FORM.WHEN-NEW-BLOCK-INSTANCE, PU CG$WHEN_NEW_FORM_INSTANCE | GET_ITEM_PROPERTY, GET_VIEW_PROPERTY, SET_WINDOW_PROPERTY | CGLY$DISPLAY_CANVASES, CGLY$GET_RELATED_CANVASES | – |
| 41 | CGBS$TOGGLE | Procedure | 24 / 15 | FORM.KEY-MENU | – | CGBS$MESSAGE_QUERY_MODE, CGBS$SET_QUERY_MODE | CGBS$.COORD_VISIBLE_BLKS, CGBS$.SET_RELATIONS |
| 42 | CGBS$SET_QUERY_MODE | Procedure | 7 / 5 | PU CG$WHEN_NEW_FORM_INSTANCE, PU CGBS$TOGGLE | – | – | – |
| 43 | CGBS$MESSAGE_QUERY_MODE | Procedure | 11 / 9 | PU CGBS$TOGGLE | – | – | DES$FORM_ERRORS.PUSH |
| 44 | INIT_FORM | Procedure | 18 / 12 | FORM.PRE-FORM | SET_ITEM_PROPERTY | – | INTRFACE.MAKE_FIELD_ENTRABLE |
| 45 | GET_NEXT_ITEM_SEQ | Function | 18 / 15 | not referenced in XML code | – | – | – |
| 46 | GET_NEXT_CNTNR_SEQ | Function | 18 / 15 | not referenced in XML code | – | – | – |
| 47 | EXEC_FUNS | Procedure | 4 / 4 | PU EXECUTE_FUNCTION | – | – | – |
| 48 | ADJ_FUNS | Procedure | 4 / 4 | FORM.KEY-F9, TOOLBAR.FUN_BUT.WHEN-MOUSE-DOWN | – | – | – |
| 49 | INIT_REQ_REC | Procedure | 12 / 11 | not referenced in XML code | – | – | HIJDATE.CUR_HIJ_DATE |
| 50 | ENABLE_REQ_NBR | Procedure | 12 / 12 | BA_STRG_REQS.STRG_REQ_DT.KEY-NEXT-ITEM | GO_ITEM, SET_ITEM_PROPERTY | – | INTRFACE.MAKE_FIELD_ENTRABLE |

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

### PU CG$WHEN_NEW_FORM_INSTANCE (Procedure, 37 lines)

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

/* CGLY$INIT_CANVASES */
/* Call procedure to ensure correct canvases are visible */
BEGIN
  CGLY$CANVAS_MANAGEMENT;
END;


/* CGLT$INIT_TAB_BLOCKS                     */
/* Initialise tabbed canvases               */
BEGIN
   CGLT$TAB_BLOCKS.ACTIVATE := TRUE;
   CGLT$TAB_BLOCKS.CGLT$NEW_BLOCK;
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
    'WHERE  RV_DOMAIN = ''REQUEST_STATUS'' '||
    'ORDER BY  2');
  temp := populate_group(rg_id);
  populate_list('BA_STRG_REQS.REQ_STA_CD', rg_id);
  delete_group(rg_id);

  rg_id := create_group_from_query('CGDV$DLRG',
    'SELECT RV_MEANING, RV_LOW_VALUE '||
    'FROM   CG_REF_CODES '||
    'WHERE  RV_DOMAIN = ''BA_GDS_ORIGINS'' '||
    'ORDER BY  2');
  temp := populate_group(rg_id);
  populate_list('BA_STRG_REQS.GOODS_ORIGIN_CD', rg_id);
  delete_group(rg_id);

  rg_id := create_group_from_query('CGDV$DLRG',
    'SELECT RV_MEANING, RV_LOW_VALUE '||
    'FROM   CG_REF_CODES '||
    'WHERE  RV_DOMAIN = ''BA_DIRECTION_TYPES'' '||
    'ORDER BY  2');
  temp := populate_group(rg_id);
  populate_list('BA_STRG_REQS.STRG_DIRECTION_CD', rg_id);
  delete_group(rg_id);

END;
```

### PU CGFK$QRY_BA_STRG_REQS_BASR_SDP (Procedure, 22 lines)

```plsql
/* CGFK$QRY_BA_STRG_REQS_BASR_SDP */
PROCEDURE CGFK$QRY_BA_STRG_REQS_BASR_SDP(
   P_L_SDP_PORT_NAME IN OUT VARCHAR2      /* Value in Item :BA_STRG_REQS.L_SDP_PORT_NAME. */
  ,P_PORT_CD         IN     NUMBER  ) IS  /* Value in Item :BA_STRG_REQS.PORT_CD.         */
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

### PU CGFK$CHK_BA_STRG_REQS_BASR_SDP (Procedure, 22 lines)

```plsql
/* CGFK$CHK_BA_STRG_REQS_BASR_SDP */
PROCEDURE CGFK$CHK_BA_STRG_REQS_BASR_SDP(
   P_L_SDP_PORT_NAME IN OUT VARCHAR2      /* Value in Item :BA_STRG_REQS.L_SDP_PORT_NAME. */
  ,P_PORT_CD         IN     NUMBER  ) IS  /* Value in Item :BA_STRG_REQS.PORT_CD.         */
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

### PU CGFK$CHK_BA_STRG_CNTNRS_BSC_TS (Procedure, 28 lines)

```plsql
/* CGFK$CHK_BA_STRG_CNTNRS_BSC_TS */
PROCEDURE CGFK$CHK_BA_STRG_CNTNRS_BSC_TS(
   P_TRNFR_SRCE_SAUDI_PORT_CD IN NUMBER      /* Value in Item :BA_STRG_CNTNRS.TRNFR_SRCE_SAUDI_PORT_CD. */
  ,P_TRNFRD_SHPMT_SEQ         IN NUMBER) IS  /* Value in Item :BA_STRG_CNTNRS.TRNFRD_SHPMT_SEQ.         */
/* Validate foreign key value/query lookup data. */
  CG$DUMMY VARCHAR2(1);
BEGIN
  DECLARE
    CURSOR C IS
      SELECT  '1'
      FROM   EXT_TRNFR_SHPMTS
      WHERE  (SHPMT_SEQ = P_TRNFRD_SHPMT_SEQ OR
             (SHPMT_SEQ IS NULL AND
              P_TRNFRD_SHPMT_SEQ IS NULL ))
      AND    (SRCE_SAUDI_PORT_CD = P_TRNFR_SRCE_SAUDI_PORT_CD OR
             (SRCE_SAUDI_PORT_CD IS NULL AND
              P_TRNFR_SRCE_SAUDI_PORT_CD IS NULL ));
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

### PU CGFK$QRY_BA_STRG_CNTNRS_BSC_CT (Procedure, 22 lines)

```plsql
/* CGFK$QRY_BA_STRG_CNTNRS_BSC_CT */
PROCEDURE CGFK$QRY_BA_STRG_CNTNRS_BSC_CT(
   P_STRD_CNTNR_TYPE    IN OUT VARCHAR2      /* Value in Item :BA_STRG_CNTNRS.STRD_CNTNR_TYPE.    */
  ,P_STRD_CNTNR_TYPE_CD IN     NUMBER  ) IS  /* Value in Item :BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD. */
/* Query foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT L_CNTT2.CNTNR_TYPE
      FROM   CNTNR_TYPES L_CNTT2
      WHERE  L_CNTT2.CNTNR_TYPE_CD = P_STRD_CNTNR_TYPE_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_STRD_CNTNR_TYPE;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGFK$CHK_BA_STRG_CNTNRS_BSC_CT (Procedure, 22 lines)

```plsql
/* CGFK$CHK_BA_STRG_CNTNRS_BSC_CT */
PROCEDURE CGFK$CHK_BA_STRG_CNTNRS_BSC_CT(
   P_STRD_CNTNR_TYPE    IN OUT VARCHAR2      /* Value in Item :BA_STRG_CNTNRS.STRD_CNTNR_TYPE.    */
  ,P_STRD_CNTNR_TYPE_CD IN     NUMBER  ) IS  /* Value in Item :BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD. */
/* Validate foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT L_CNTT2.CNTNR_TYPE
      FROM   CNTNR_TYPES L_CNTT2
      WHERE  L_CNTT2.CNTNR_TYPE_CD = P_STRD_CNTNR_TYPE_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_STRD_CNTNR_TYPE;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CG$SPSS4130_GLOBALS (Package Spec, 5 lines)

```plsql
/* CG$SPSS4130_GLOBALS */
PACKAGE CG$SPSS4130_GLOBALS IS
BA_STRG_REQ_ITEMS_WHERE VARCHAR2(2000) := 'first_time'; /* Block default where clause */
BA_STRG_CNTNRS_WHERE    VARCHAR2(2000) := 'first_time'; /* Block default where clause */
END;
```

### PU CGFK$CHK_BA_STRG_CNTNRS_BSC_BA (Procedure, 26 lines)

```plsql
/* CGFK$CHK_BA_STRG_CNTNRS_BSC_BA */
PROCEDURE CGFK$CHK_BA_STRG_CNTNRS_BSC_BA(
   P_STRG_REQ_NBR IN NUMBER      /* Value in Item :BA_STRG_CNTNRS.STRG_REQ_NBR. */
  ,P_PORT_CD      IN NUMBER      /* Value in Item :BA_STRG_CNTNRS.PORT_CD.      */
  ,P_STRG_REQ_DT  IN DATE  ) IS  /* Value in Item :BA_STRG_CNTNRS.STRG_REQ_DT.  */
/* Validate foreign key value/query lookup data. */
  CG$DUMMY VARCHAR2(1);
BEGIN
  DECLARE
    CURSOR C IS
      SELECT  '1'
      FROM   BA_STRG_REQS
      WHERE  STRG_REQ_DT = P_STRG_REQ_DT
      AND    PORT_CD = P_PORT_CD
      AND    STRG_REQ_NBR = P_STRG_REQ_NBR;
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

### PU CGUV$CHK_BSC_PK (Procedure, 31 lines)

```plsql
/* CGUV$CHK_BSC_PK */
PROCEDURE CGUV$CHK_BSC_PK(
   P_STRD_CNTNR_SEQ IN NUMBER      /* Item value */
  ,P_PORT_CD        IN NUMBER      /* Item value */
  ,P_STRG_REQ_DT    IN DATE        /* Item value */
  ,P_STRG_REQ_NBR   IN NUMBER) IS  /* Item value */
/* Check uniqueness against primary/unique constraint        */
/* Note : NO_DATA_FOUND exception handled by calling trigger */
  CG$DUMMY VARCHAR2(1);
BEGIN
    DECLARE
      CURSOR C IS
        SELECT  '1'
        FROM    BA_STRG_CNTNRS
        WHERE   STRG_REQ_NBR = P_STRG_REQ_NBR
        AND     STRG_REQ_DT = P_STRG_REQ_DT
        AND     PORT_CD = P_PORT_CD
        AND     (STRD_CNTNR_SEQ = P_STRD_CNTNR_SEQ OR
                 (STRD_CNTNR_SEQ IS NULL AND
                 P_STRD_CNTNR_SEQ IS NULL ));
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

### PU CGFK$QRY_BA_STRG_REQ_ITEMS_SRI (Procedure, 28 lines)

```plsql
/* CGFK$QRY_BA_STRG_REQ_ITEMS_SRI */
PROCEDURE CGFK$QRY_BA_STRG_REQ_ITEMS_SRI(
   P_L_SGT_GDS_TYPE_STAT IN OUT NUMBER        /* Value in Item :BA_STRG_REQ_ITEMS.L_SGT_GDS_TYPE_STAT. */
  ,P_L_SGT_MARK_REQ      IN OUT NUMBER        /* Value in Item :BA_STRG_REQ_ITEMS.L_SGT_MARK_REQ.      */
  ,P_STRG_GDS_TYPE_DESC  IN OUT VARCHAR2      /* Value in Item :BA_STRG_REQ_ITEMS.STRG_GDS_TYPE_DESC.  */
  ,P_GDS_TYPE_CD         IN     NUMBER  ) IS  /* Value in Item :BA_STRG_REQ_ITEMS.GDS_TYPE_CD.         */
/* Query foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT L_SGT.GDS_TYPE_DESC
            ,L_SGT.MARK_REQ
            ,L_SGT.GDS_TYPE_STAT
      FROM   SEA_GOODS_TYPES L_SGT
      WHERE  L_SGT.GDS_TYPE_CD = P_GDS_TYPE_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_STRG_GDS_TYPE_DESC
          , P_L_SGT_MARK_REQ
          , P_L_SGT_GDS_TYPE_STAT;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGFK$CHK_BA_STRG_REQ_ITEMS_SRI (Procedure, 28 lines)

```plsql
/* CGFK$CHK_BA_STRG_REQ_ITEMS_SRI */
PROCEDURE CGFK$CHK_BA_STRG_REQ_ITEMS_SRI(
   P_L_SGT_GDS_TYPE_STAT IN OUT NUMBER        /* Value in Item :BA_STRG_REQ_ITEMS.L_SGT_GDS_TYPE_STAT. */
  ,P_L_SGT_MARK_REQ      IN OUT NUMBER        /* Value in Item :BA_STRG_REQ_ITEMS.L_SGT_MARK_REQ.      */
  ,P_STRG_GDS_TYPE_DESC  IN OUT VARCHAR2      /* Value in Item :BA_STRG_REQ_ITEMS.STRG_GDS_TYPE_DESC.  */
  ,P_GDS_TYPE_CD         IN     NUMBER  ) IS  /* Value in Item :BA_STRG_REQ_ITEMS.GDS_TYPE_CD.         */
/* Validate foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT L_SGT.GDS_TYPE_DESC
            ,L_SGT.MARK_REQ
            ,L_SGT.GDS_TYPE_STAT
      FROM   SEA_GOODS_TYPES L_SGT
      WHERE  L_SGT.GDS_TYPE_CD = P_GDS_TYPE_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_STRG_GDS_TYPE_DESC
          , P_L_SGT_MARK_REQ
          , P_L_SGT_GDS_TYPE_STAT;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGFK$CHK_BA_STRG_REQ_ITEMS_2 (Procedure, 28 lines)

```plsql
/* CGFK$CHK_BA_STRG_REQ_ITEMS_2 */
PROCEDURE CGFK$CHK_BA_STRG_REQ_ITEMS_2(
   P_PORT_CD       IN NUMBER      /* Value in Item :BA_STRG_REQ_ITEMS.PORT_CD.       */
  ,P_REPKG_REQ_DT  IN DATE        /* Value in Item :BA_STRG_REQ_ITEMS.REPKG_REQ_DT.  */
  ,P_REPKG_REQ_NBR IN NUMBER) IS  /* Value in Item :BA_STRG_REQ_ITEMS.REPKG_REQ_NBR. */
/* Validate foreign key value/query lookup data. */
  CG$DUMMY VARCHAR2(1);
BEGIN
  DECLARE
    CURSOR C IS
      SELECT  '1'
      FROM   BA_REPKG_REQS
      WHERE  (REPKG_REQ_NBR = P_REPKG_REQ_NBR OR
             (REPKG_REQ_NBR IS NULL AND
              P_REPKG_REQ_NBR IS NULL ))
      AND    REPKG_REQ_DT = P_REPKG_REQ_DT
      AND    PORT_CD = P_PORT_CD;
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

### PU CGFK$QRY_BA_STRG_REQ_ITEMS_2 (Procedure, 25 lines)

```plsql
/* CGFK$QRY_BA_STRG_REQ_ITEMS_2 */
PROCEDURE CGFK$QRY_BA_STRG_REQ_ITEMS_2(
   P_L_PT_PKG_TYPE_STATUS IN OUT NUMBER        /* Value in Item :BA_STRG_REQ_ITEMS.L_PT_PKG_TYPE_STATUS. */
  ,P_STRG_PKG_TYPE_DESC   IN OUT VARCHAR2      /* Value in Item :BA_STRG_REQ_ITEMS.STRG_PKG_TYPE_DESC.   */
  ,P_PKG_TYPE_CD          IN     NUMBER  ) IS  /* Value in Item :BA_STRG_REQ_ITEMS.PKG_TYPE_CD.          */
/* Query foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT L_PT2.PKG_TYPE_DESC
            ,L_PT2.PKG_TYPE_STATUS
      FROM   PKG_TYPES L_PT2
      WHERE  L_PT2.PKG_TYPE_CD = P_PKG_TYPE_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_STRG_PKG_TYPE_DESC
          , P_L_PT_PKG_TYPE_STATUS;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGFK$CHK_BA_STRG_REQ_ITEMS_3 (Procedure, 25 lines)

```plsql
/* CGFK$CHK_BA_STRG_REQ_ITEMS_3 */
PROCEDURE CGFK$CHK_BA_STRG_REQ_ITEMS_3(
   P_L_PT_PKG_TYPE_STATUS IN OUT NUMBER        /* Value in Item :BA_STRG_REQ_ITEMS.L_PT_PKG_TYPE_STATUS. */
  ,P_STRG_PKG_TYPE_DESC   IN OUT VARCHAR2      /* Value in Item :BA_STRG_REQ_ITEMS.STRG_PKG_TYPE_DESC.   */
  ,P_PKG_TYPE_CD          IN     NUMBER  ) IS  /* Value in Item :BA_STRG_REQ_ITEMS.PKG_TYPE_CD.          */
/* Validate foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT L_PT2.PKG_TYPE_DESC
            ,L_PT2.PKG_TYPE_STATUS
      FROM   PKG_TYPES L_PT2
      WHERE  L_PT2.PKG_TYPE_CD = P_PKG_TYPE_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_STRG_PKG_TYPE_DESC
          , P_L_PT_PKG_TYPE_STATUS;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGFK$QRY_BA_STRG_REQ_ITEMS_3 (Procedure, 30 lines)

```plsql
/* CGFK$QRY_BA_STRG_REQ_ITEMS_3 */
PROCEDURE CGFK$QRY_BA_STRG_REQ_ITEMS_3(
   P_L_BSC_CNTNR_MRK IN OUT VARCHAR2      /* Value in Item :BA_STRG_REQ_ITEMS.L_BSC_CNTNR_MRK. */
  ,P_STRG_REQ_DT     IN     DATE          /* Value in Item :BA_STRG_REQ_ITEMS.STRG_REQ_DT.     */
  ,P_PORT_CD         IN     NUMBER        /* Value in Item :BA_STRG_REQ_ITEMS.PORT_CD.         */
  ,P_STRG_REQ_NBR    IN     NUMBER        /* Value in Item :BA_STRG_REQ_ITEMS.STRG_REQ_NBR.    */
  ,P_STRD_CNTNR_SEQ  IN     NUMBER  ) IS  /* Value in Item :BA_STRG_REQ_ITEMS.STRD_CNTNR_SEQ.  */
/* Query foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT L_BSC.CNTNR_MRK
      FROM   BA_STRG_CNTNRS L_BSC
      WHERE  (L_BSC.STRD_CNTNR_SEQ = P_STRD_CNTNR_SEQ OR
             (L_BSC.STRD_CNTNR_SEQ IS NULL AND
              P_STRD_CNTNR_SEQ IS NULL ))
      AND    L_BSC.STRG_REQ_NBR = P_STRG_REQ_NBR
      AND    L_BSC.PORT_CD = P_PORT_CD
      AND    L_BSC.STRG_REQ_DT = P_STRG_REQ_DT;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_L_BSC_CNTNR_MRK;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGFK$CHK_BA_STRG_REQ_ITEMS_4 (Procedure, 30 lines)

```plsql
/* CGFK$CHK_BA_STRG_REQ_ITEMS_4 */
PROCEDURE CGFK$CHK_BA_STRG_REQ_ITEMS_4(
   P_L_BSC_CNTNR_MRK IN OUT VARCHAR2      /* Value in Item :BA_STRG_REQ_ITEMS.L_BSC_CNTNR_MRK. */
  ,P_STRG_REQ_DT     IN     DATE          /* Value in Item :BA_STRG_REQ_ITEMS.STRG_REQ_DT.     */
  ,P_PORT_CD         IN     NUMBER        /* Value in Item :BA_STRG_REQ_ITEMS.PORT_CD.         */
  ,P_STRG_REQ_NBR    IN     NUMBER        /* Value in Item :BA_STRG_REQ_ITEMS.STRG_REQ_NBR.    */
  ,P_STRD_CNTNR_SEQ  IN     NUMBER  ) IS  /* Value in Item :BA_STRG_REQ_ITEMS.STRD_CNTNR_SEQ.  */
/* Validate foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT L_BSC.CNTNR_MRK
      FROM   BA_STRG_CNTNRS L_BSC
      WHERE  (L_BSC.STRD_CNTNR_SEQ = P_STRD_CNTNR_SEQ OR
             (L_BSC.STRD_CNTNR_SEQ IS NULL AND
              P_STRD_CNTNR_SEQ IS NULL ))
      AND    L_BSC.STRG_REQ_NBR = P_STRG_REQ_NBR
      AND    L_BSC.PORT_CD = P_PORT_CD
      AND    L_BSC.STRG_REQ_DT = P_STRG_REQ_DT;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_L_BSC_CNTNR_MRK;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGFK$CHK_BA_STRG_REQ_ITEMS_5 (Procedure, 26 lines)

```plsql
/* CGFK$CHK_BA_STRG_REQ_ITEMS_5 */
PROCEDURE CGFK$CHK_BA_STRG_REQ_ITEMS_5(
   P_PORT_CD      IN NUMBER      /* Value in Item :BA_STRG_REQ_ITEMS.PORT_CD.      */
  ,P_STRG_REQ_DT  IN DATE        /* Value in Item :BA_STRG_REQ_ITEMS.STRG_REQ_DT.  */
  ,P_STRG_REQ_NBR IN NUMBER) IS  /* Value in Item :BA_STRG_REQ_ITEMS.STRG_REQ_NBR. */
/* Validate foreign key value/query lookup data. */
  CG$DUMMY VARCHAR2(1);
BEGIN
  DECLARE
    CURSOR C IS
      SELECT  '1'
      FROM   BA_STRG_REQS
      WHERE  STRG_REQ_NBR = P_STRG_REQ_NBR
      AND    STRG_REQ_DT = P_STRG_REQ_DT
      AND    PORT_CD = P_PORT_CD;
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

### PU CGUV$CHK_SRI_PK (Procedure, 31 lines)

```plsql
/* CGUV$CHK_SRI_PK */
PROCEDURE CGUV$CHK_SRI_PK(
   P_PORT_CD       IN NUMBER      /* Item value */
  ,P_STRG_REQ_DT   IN DATE        /* Item value */
  ,P_STRG_REQ_NBR  IN NUMBER      /* Item value */
  ,P_STRD_ITEM_SEQ IN NUMBER) IS  /* Item value */
/* Check uniqueness against primary/unique constraint        */
/* Note : NO_DATA_FOUND exception handled by calling trigger */
  CG$DUMMY VARCHAR2(1);
BEGIN
    DECLARE
      CURSOR C IS
        SELECT  '1'
        FROM    BA_STRG_REQ_ITEMS
        WHERE   (STRD_ITEM_SEQ = P_STRD_ITEM_SEQ OR
                 (STRD_ITEM_SEQ IS NULL AND
                 P_STRD_ITEM_SEQ IS NULL ))
        AND     STRG_REQ_NBR = P_STRG_REQ_NBR
        AND     STRG_REQ_DT = P_STRG_REQ_DT
        AND     PORT_CD = P_PORT_CD;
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

### PU CGRI$CHK_BA_STRG_CNTNRS (Procedure, 35 lines)

```plsql
/* CGRI$CHK_BA_STRG_CNTNRS */
PROCEDURE CGRI$CHK_BA_STRG_CNTNRS(
   P_CHECK_BOTH     IN BOOLEAN      /* Check FKs validated in BOTH (client/server)? */
  ,P_STRD_CNTNR_SEQ IN NUMBER       /* Item value                                   */
  ,P_STRG_REQ_NBR   IN NUMBER       /* Item value                                   */
  ,P_PORT_CD        IN NUMBER       /* Item value                                   */
  ,P_STRG_REQ_DT    IN DATE   ) IS  /* Item value                                   */
/* Validate that the deletion of the record is permitted    */
/* by checking for the existence of rows in related tables. */
  CG$DUMMY VARCHAR2(1);  /* Dummy variable */
BEGIN
  /* Deletion of BA_STRG_CNTNRS prevented if BA_STRG_REQ_ITEMS records exist */
  /* Foreign key(s): SRI_BSC_FK                                              */
  DECLARE
    CURSOR C IS
      SELECT  '1'
      FROM    BA_STRG_REQ_ITEMS SRI
      WHERE   (SRI.STRD_CNTNR_SEQ = P_STRD_CNTNR_SEQ OR
              (SRI.STRD_CNTNR_SEQ IS NULL AND
               P_STRD_CNTNR_SEQ IS NULL ))
      AND     SRI.STRG_REQ_NBR = P_STRG_REQ_NBR
      AND     SRI.PORT_CD = P_PORT_CD
      AND     SRI.STRG_REQ_DT = P_STRG_REQ_DT;
  BEGIN
    OPEN C;
    FETCH C
    INTO    CG$DUMMY;
    IF C%FOUND THEN
      CLOSE C;
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists', 'BA_STRG_CNTNRS','BA_STRG_REQ_ITEMS' ), 'E', 'OFG', 5);
      Des$Form_errors.RAISE_FAILURE;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGRI$CHK_BA_STRG_REQ_ITEMS (Procedure, 55 lines)

```plsql
/* CGRI$CHK_BA_STRG_REQ_ITEMS */
PROCEDURE CGRI$CHK_BA_STRG_REQ_ITEMS(
   P_CHECK_BOTH    IN BOOLEAN      /* Check FKs validated in BOTH (client/server)? */
  ,P_STRG_REQ_NBR  IN NUMBER       /* Item value                                   */
  ,P_STRG_REQ_DT   IN DATE         /* Item value                                   */
  ,P_PORT_CD       IN NUMBER       /* Item value                                   */
  ,P_STRD_ITEM_SEQ IN NUMBER ) IS  /* Item value                                   */
/* Validate that the deletion of the record is permitted    */
/* by checking for the existence of rows in related tables. */
  CG$DUMMY VARCHAR2(1);  /* Dummy variable */
BEGIN
  /* Deletion of BA_STRG_REQ_ITEMS prevented if BA_RPKG_RSLTD_ITEMS records exist */
  /* Foreign key(s): RRI_SRI_FK                                                   */
  DECLARE
    CURSOR C IS
      SELECT  '1'
      FROM    BA_RPKG_RSLTD_ITEMS RRI
      WHERE   RRI.STRG_REQ_NBR = P_STRG_REQ_NBR
      AND     RRI.STRG_REQ_DT = P_STRG_REQ_DT
      AND     RRI.PORT_CD = P_PORT_CD
      AND     RRI.STRD_ITEM_SEQ = P_STRD_ITEM_SEQ;
  BEGIN
    OPEN C;
    FETCH C
    INTO    CG$DUMMY;
    IF C%FOUND THEN
      CLOSE C;
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists', 'أصنا','أصناف ناتجة عن التغليف بالايداع' ), 'E', 'OFG', 5);
      Des$Form_errors.RAISE_FAILURE;
    END IF;
    CLOSE C;
  END;

  /* Deletion of BA_STRG_REQ_ITEMS prevented if BA_OUT_ITEMS records exist */
  /* Foreign key(s): OTI_SRI_FK                                            */
  DECLARE
    CURSOR C IS
      SELECT  '1'
      FROM    BA_OUT_ITEMS OTI
      WHERE   OTI.STRD_ITEM_SEQ = P_STRD_ITEM_SEQ
      AND     OTI.STRG_REQ_NBR = P_STRG_REQ_NBR
      AND     OTI.PORT_CD = P_PORT_CD
      AND     OTI.STRG_REQ_DT = P_STRG_REQ_DT;
  BEGIN
    OPEN C;
    FETCH C
    INTO    CG$DUMMY;
    IF C%FOUND THEN
      CLOSE C;
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists', 'BA_STRG_REQ_ITEMS','BA_OUT_ITEMS' ), 'E', 'OFG', 5);
      Des$Form_errors.RAISE_FAILURE;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGTE$CHECK_CONSTRAINT_VIO (Function, 49 lines)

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
    IF (constraint_name = 'BASR_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'STRG_REQ_NBR,STRG_REQ_DT,PORT_CD' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'SDP_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'رمز المنفذ' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'BSC_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'رقم طلب التخزين,تاريخ الطلب,رمز جمرك الت' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'CNTT_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'رمز نوع الحاوية' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'SRI_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'المسلسل بالطلب,رقم طلب التخزين,تاريخ الط' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'BSC_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'رقم طلب التخزين,تاريخ الطلب,رمز جمرك الت' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'PT_PK') THEN
      Des$Form_errors.PUSH('هل السجل مدخل مسبقاً - أعد إدخال سجل جديد', 'E', 'OFG', 0);
    ELSIF (constraint_name = 'GT_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'رمز نوع البضاعة' ), 'E', 'OFG', 6);
    ELSE
      Des$Form_errors.PUSH(P_SERVER_MSG, 'I', 'OFG', 0);
    END IF;
  ELSIF (P_SERVER_ERR = 2290) THEN
    Des$Form_errors.PUSH(P_SERVER_MSG, 'I', 'OFG', 0);
  END IF;
  RETURN( TRUE );
END;
```

### PU CGLY$DISPLAY_CANVASES (Procedure, 25 lines)

```plsql
/* CGLY$DISPLAY_CANVASES */
PROCEDURE CGLY$DISPLAY_CANVASES(
   P_CANVAS_LIST    IN OUT VARCHAR2      /* List of displayed canvases */
  ,P_CURRENT_CANVAS IN     VARCHAR2      /* Current canvas             */
  ,P_BASE_CANVAS    IN     VARCHAR2) IS  /* Base canvas                */
/* Display the current canvas plus any others in the canvas list */
  canvas_list VARCHAR2(255);  /* List of displayed canvases */
  canvas_to_raise VARCHAR2(255);  /* Canvas to raise to the top */
BEGIN
  IF ( P_CURRENT_CANVAS = P_BASE_CANVAS) THEN
    P_CANVAS_LIST := P_CURRENT_CANVAS || ',';
  ELSE
    P_CANVAS_LIST := replace(P_CANVAS_LIST, P_CURRENT_CANVAS || ',');
    IF ( get_view_property(P_BASE_CANVAS, VISIBLE) = 'FALSE') THEN
      canvas_list := P_CANVAS_LIST;
      WHILE (canvas_list IS NOT NULL) LOOP
        canvas_to_raise := substr(canvas_list, 1, instr(canvas_list, ','));
        canvas_list := replace(canvas_list, canvas_to_raise);
        CGLY$RAISE_CANVAS(rtrim(canvas_to_raise, ','));
      END LOOP;
    END IF;
    P_CANVAS_LIST := P_CANVAS_LIST || P_CURRENT_CANVAS || ',';
  END IF;
  CGLY$RAISE_CANVAS(P_CURRENT_CANVAS);
END;
```

### PU CGLY$GET_RELATED_CANVASES (Procedure, 16 lines)

```plsql
/* CGLY$GET_RELATED_CANVASES */
PROCEDURE CGLY$GET_RELATED_CANVASES(
   P_CURRENT_CANVAS IN OUT VARCHAR2      /* Current canvas */
  ,P_BASE_CANVAS    IN OUT VARCHAR2) IS  /* Base canvas    */
/* Find the canvases associated with the current canvas and record which */
/* base canvas is displayed in each window                               */
BEGIN
  IF ( P_current_canvas = 'CG$M_TAB_1') THEN
    P_base_canvas := 'CG$PAGE_1';
  ELSE
  P_BASE_CANVAS := P_CURRENT_CANVAS;
  END IF;
  IF (get_view_property(P_CURRENT_CANVAS, WINDOW_NAME) = 'CGSO$WINDOW_1') THEN
    :CG$CTRL.CG$WINDOWCGSO$WINDOW_1_PAGE := P_BASE_CANVAS;
  END IF;
END;
```

### PU CGLY$RAISE_CANVAS (Procedure, 10 lines)

```plsql
/* CGLY$RAISE_CANVAS */
PROCEDURE CGLY$RAISE_CANVAS(
   P_CANVAS IN VARCHAR2) IS  /* Current canvas */
/* Raise the current canvas, plus any dependant canvases to the top */
BEGIN
  set_view_property(P_CANVAS, VISIBLE, PROPERTY_ON);
  IF ( P_canvas = 'CG$PAGE_1') THEN
    set_view_property('CG$M_TAB_1', VISIBLE, PROPERTY_ON);
  END IF;
END;
```

### PU CGLY$CANVAS_MANAGEMENT (Procedure, 20 lines)

```plsql
/* CGLY$CANVAS_MANAGEMENT */
PROCEDURE CGLY$CANVAS_MANAGEMENT IS
/* Top level canvas management procedure */
  current_canvas VARCHAR2(61) := get_item_property(:SYSTEM.CURSOR_ITEM, ITEM_CANVAS);
  base_canvas VARCHAR2(61);
  canvas_list VARCHAR2(255);
BEGIN
  IF ( (:CG$CTRL.CG$LAST_CANVAS IS NULL) OR (:CG$CTRL.CG$LAST_CANVAS != current_canvas) ) THEN
    :CG$CTRL.CG$LAST_CANVAS := current_canvas;
    set_window_property( get_view_property( current_canvas, WINDOW_NAME ), VISIBLE, PROPERTY_ON);
    CGLY$GET_RELATED_CANVASES(current_canvas, base_canvas);
    IF ( base_canvas = 'CG$PAGE_1') THEN
      canvas_list := :CG$CTRL.CG$PAGE_1_LIST;
    END IF;
    CGLY$DISPLAY_CANVASES(canvas_list, current_canvas, base_canvas);
    IF ( base_canvas = 'CG$PAGE_1') THEN
      :CG$CTRL.CG$PAGE_1_LIST := canvas_list;
    END IF;
  END IF;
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

### PU INIT_FORM (Procedure, 18 lines)

```plsql
PROCEDURE INIT_FORM IS
BEGIN

--	SET_ITEM_PROPERTY('BA_STRG_REQS.REQ_NBR_LOV_BUT',NAVIGABLE,PROPERTY_FALSE);
	--SET_ITEM_PROPERTY('BA_OWNERSHIPS.OWN_SEQ2',NAVIGABLE,PROPERTY_FALSE);
	--SET_ITEM_PROPERTY('BA_OWNERSHIPS.BLUID_CD2',NAVIGABLE,PROPERTY_FALSE);

	SET_ITEM_PROPERTY('BA_STRG_CNTNRS.STRD_CNT_LOV_BUT',NAVIGABLE,PROPERTY_FALSE);
	SET_ITEM_PROPERTY('BA_STRG_REQ_ITEMS.STRD_ITEM_LOV_BUT',NAVIGABLE,PROPERTY_FALSE);

	INTRFACE.MAKE_FIELD_ENTRABLE('BA_STRG_REQS.PORT_CD',FALSE);
	INTRFACE.MAKE_FIELD_ENTRABLE('BA_STRG_REQS.REQ_STA_CD',FALSE);
	:GLOBAL.Execute_Query_Now := 0;
	:GLOBAL.STRD_ITEM_SEQ := NULL;
	:GLOBAL.STRG_REQ_NBR := NULL;
	:GLOBAL.ISRG_REQ_DT := NULL;
	:GLOBAL.PORT_CD := NULL;
END;
```

### PU GET_NEXT_ITEM_SEQ (Function, 18 lines)

```plsql
FUNCTION GET_NEXT_ITEM_SEQ RETURN NUMBER IS
LAST_SEQ NUMBER := 0;
BEGIN

	SELECT NVL(MAX(STRD_ITEM_SEQ),0)
	INTO LAST_SEQ
	FROM BA_STRG_REQ_ITEMS
	WHERE
		PORT_CD=:BA_STRG_REQS.PORT_CD AND
		STRG_REQ_NBR=:BA_STRG_REQS.STRG_REQ_NBR AND
		STRG_REQ_DT=:BA_STRG_REQS.STRG_REQ_DT;

RETURN LAST_SEQ+1;

EXCEPTION
	WHEN NO_DATA_FOUND THEN
	 RETURN 1;
END;
```

### PU GET_NEXT_CNTNR_SEQ (Function, 18 lines)

```plsql
FUNCTION GET_NEXT_CNTNR_SEQ RETURN NUMBER IS
	LAST_SEQ NUMBER := 0;
BEGIN

	SELECT NVL(MAX(STRD_CNTNR_SEQ),0)
	INTO LAST_SEQ
	FROM BA_STRG_CNTNRS
	WHERE
		PORT_CD=:BA_STRG_REQS.PORT_CD AND
		STRG_REQ_NBR=:BA_STRG_REQS.STRG_REQ_NBR AND
		STRG_REQ_DT=:BA_STRG_REQS.STRG_REQ_DT;

RETURN LAST_SEQ+1;

EXCEPTION
	WHEN NO_DATA_FOUND THEN
	 RETURN 1;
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

### PU INIT_REQ_REC (Procedure, 12 lines)

```plsql
PROCEDURE INIT_REQ_REC IS
BEGIN
	IF :BA_STRG_REQS.STRG_REQ_NBR IS NULL THEN
		:BA_STRG_REQS.PORT_CD := :PARAMETER.P_CURR_PORT_CD;
		:BA_STRG_REQS.STRG_REQ_DT := HijDate.Cur_Hij_Date;
	END IF;

	SELECT  PORT_NAME
	INTO    :BA_STRG_REQS.L_SDP_PORT_NAME
	FROM   SD_PORTS
	WHERE  PORT_CD = :PARAMETER.P_CURR_PORT_CD;
END;
```

### PU ENABLE_REQ_NBR (Procedure, 12 lines)

```plsql
PROCEDURE ENABLE_REQ_NBR(ENABLE IN BOOLEAN) IS
BEGIN
 GO_ITEM('BA_STRG_REQS.REQ_NBR_LOV_BUT');
 intrface.Make_Field_Entrable('BA_STRG_REQS.STRG_REQ_NBR',ENABLE);
 intrface.Make_Field_Entrable('BA_STRG_REQS.STRG_REQ_DT',ENABLE);
 GO_ITEM('BA_STRG_REQS.STRG_REQ_NBR');
 IF ENABLE THEN
  SET_ITEM_PROPERTY('BA_STRG_REQS.REQ_NBR_LOV_BUT',ENABLED,PROPERTY_TRUE);
 ELSE
  SET_ITEM_PROPERTY('BA_STRG_REQS.REQ_NBR_LOV_BUT',ENABLED,PROPERTY_FALSE);
 END IF;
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
| ACTIVITY.ADD_ACTIVITY | 3 | BA_STRG_REQ_ITEMS.PRE-DELETE, BA_STRG_REQ_ITEMS.PRE-INSERT, BA_STRG_REQ_ITEMS.PRE-UPDATE |
| ADJ_PRN.ADJ_REPORT_PRINTER | 1 | PU EXECUTE_FUNCTION |
| CG$DUMMY | 8 | PU CGFK$CHK_BA_STRG_CNTNRS_BSC_BA, PU CGFK$CHK_BA_STRG_CNTNRS_BSC_TS, PU CGFK$CHK_BA_STRG_REQ_ITEMS_2, PU CGFK$CHK_BA_STRG_REQ_ITEMS_5, PU CGRI$CHK_BA_STRG_CNTNRS, PU CGRI$CHK_BA_STRG_REQ_ITEMS, PU CGUV$CHK_BSC_PK, PU CGUV$CHK_SRI_PK |
| CG$SPSS4130_GLOBALS.BA_STRG_CNTNRS_WHERE | 1 | BA_STRG_CNTNRS.PRE-QUERY |
| CG$SPSS4130_GLOBALS.BA_STRG_REQ_ITEMS_WHERE | 1 | BA_STRG_REQ_ITEMS.PRE-QUERY |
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
| CGHP$CALL_MS_HELP | 4 | BA_STRG_CNTNRS.KEY-HELP, BA_STRG_REQS.KEY-HELP, BA_STRG_REQ_ITEMS.KEY-HELP, FORM.KEY-HELP |
| CGHP$PRE_FORM | 1 | FORM.PRE-FORM |
| CGLT$TAB_BLOCKS.CGLT$NEW_BLOCK | 2 | FORM.WHEN-NEW-BLOCK-INSTANCE, PU CG$WHEN_NEW_FORM_INSTANCE |
| CGLT$TAB_BLOCKS.CGLT$TAB_CHANGED | 1 | FORM.WHEN-TAB-PAGE-CHANGED |
| CGTE$OTHER_EXCEPTIONS | 16 | BA_STRG_CNTNRS.KEY-HELP, BA_STRG_CNTNRS.POST-QUERY, BA_STRG_CNTNRS.STRD_CNTNR_SEQ.WHEN-VALIDATE-ITEM, BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD.WHEN-VALIDATE-ITEM, BA_STRG_REQS.KEY-HELP, BA_STRG_REQS.POST-QUERY, BA_STRG_REQ_ITEMS.GDS_TYPE_CD.WHEN-VALIDATE-ITEM, BA_STRG_REQ_ITEMS.KEY-HELP … (+8) |
| CGTE$POP_ERROR_STACK | 3 | BA_STRG_CNTNRS.ON-ERROR, BA_STRG_REQS.ON-ERROR, BA_STRG_REQ_ITEMS.ON-ERROR |
| CGTE$STRIP_CONSTRAINT | 4 | BA_STRG_CNTNRS.ON-ERROR, BA_STRG_REQS.ON-ERROR, BA_STRG_REQ_ITEMS.ON-ERROR, PU CGTE$CHECK_CONSTRAINT_VIO |
| CGTE$STRIP_FIRST_ERROR | 1 | PU CGTE$CHECK_CONSTRAINT_VIO |
| DES$FORM_ERRORS.MSGGETTEXT | 19 | BA_STRG_CNTNRS.KEY-HELP, BA_STRG_CNTNRS.ON-ERROR, BA_STRG_CNTNRS.PRE-QUERY, BA_STRG_CNTNRS.STRD_CNTNR_SEQ.WHEN-VALIDATE-ITEM, BA_STRG_REQS.KEY-HELP, BA_STRG_REQS.ON-ERROR, BA_STRG_REQ_ITEMS.GDS_TYPE_CD.WHEN-VALIDATE-ITEM, BA_STRG_REQ_ITEMS.KEY-HELP … (+11) |
| DES$FORM_ERRORS.PUSH | 24 | BA_STRG_CNTNRS.KEY-HELP, BA_STRG_CNTNRS.ON-ERROR, BA_STRG_CNTNRS.POST-QUERY, BA_STRG_CNTNRS.PRE-QUERY, BA_STRG_CNTNRS.STRD_CNTNR_SEQ.WHEN-VALIDATE-ITEM, BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD.WHEN-VALIDATE-ITEM, BA_STRG_REQS.KEY-HELP, BA_STRG_REQS.ON-ERROR … (+16) |
| DES$FORM_ERRORS.RAISE_FAILURE | 14 | BA_STRG_CNTNRS.ON-ERROR, BA_STRG_CNTNRS.PRE-QUERY, BA_STRG_CNTNRS.STRD_CNTNR_SEQ.WHEN-VALIDATE-ITEM, BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD.WHEN-VALIDATE-ITEM, BA_STRG_REQS.ON-ERROR, BA_STRG_REQ_ITEMS.GDS_TYPE_CD.WHEN-VALIDATE-ITEM, BA_STRG_REQ_ITEMS.ON-ERROR, BA_STRG_REQ_ITEMS.PKG_TYPE_CD.WHEN-VALIDATE-ITEM … (+6) |
| HIJDATE.CUR_HIJ_DATE | 4 | PU INIT_REQ_REC, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED, TOOLBAR.RE_ENTER_QUERY.WHEN-BUTTON-PRESSED, TOOLBAR.SAVE.WHEN-BUTTON-PRESSED |
| HIJDATE.VALID_HIJ_DATE | 2 | BA_STRG_REQS.STRG_REQ_DT.WHEN-VALIDATE-ITEM, TITLE.SYSTEM_DATE.WHEN-VALIDATE-ITEM |
| INTRFACE.MAKE_BLOCK_FULL_OPERATION | 2 | BA_STRG_CNTNRS.WHEN-NEW-RECORD-INSTANCE, BA_STRG_REQ_ITEMS.WHEN-NEW-RECORD-INSTANCE |
| INTRFACE.MAKE_BLOCK_QUERY_ONLY | 2 | BA_STRG_CNTNRS.WHEN-NEW-RECORD-INSTANCE, BA_STRG_REQ_ITEMS.WHEN-NEW-RECORD-INSTANCE |
| INTRFACE.MAKE_FIELD_ENTRABLE | 3 | BA_STRG_REQ_ITEMS.GDS_TYPE_CD.WHEN-VALIDATE-ITEM, PU ENABLE_REQ_NBR, PU INIT_FORM |
| KEY_CONTROL.FOUND_KEY | 1 | TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED |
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
| STR.DISPALERT | 10 | BA_STRG_CNTNRS.STRD_CNTNR_MRK.WHEN-VALIDATE-ITEM, BA_STRG_CNTNRS.STRD_CNTNR_TARE_WGT.WHEN-VALIDATE-ITEM, BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD.KEY-LISTVAL, BA_STRG_REQS.STRG_REQ_NBR.KEY-LISTVAL, BA_STRG_REQ_ITEMS.GDS_TYPE_CD.KEY-LISTVAL, BA_STRG_REQ_ITEMS.L_BSC_CNTNR_MRK.WHEN-VALIDATE-ITEM, BA_STRG_REQ_ITEMS.PKG_TYPE_CD.KEY-LISTVAL, BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ.KEY-LISTVAL … (+2) |
| STR.DISPARBMSG | 5 | BA_STRG_CNTNRS.STRD_CNTNR_GDS_WGT.WHEN-VALIDATE-ITEM, BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD.WHEN-VALIDATE-ITEM, BA_STRG_REQS.STRG_REQ_NBR.KEY-NEXT-ITEM, BA_STRG_REQ_ITEMS.GDS_TYPE_CD.WHEN-VALIDATE-ITEM, BA_STRG_REQ_ITEMS.PKG_TYPE_CD.WHEN-VALIDATE-ITEM |
| TMPLT.ENB_DIS_FUN_BUT | 1 | TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED |
| TMPLT.FUN_ITEMS | 1 | PU EXECUTE_FUNCTION |
| TMPLT.KEYB_UP_DOWN | 3 | FORM.KEY-F9, TOOLBAR.KEY-DOWN, TOOLBAR.KEY-UP |
| TMPLT.KEY_DELETE_RECORD | 2 | BA_STRG_CNTNRS.KEY-DELREC, BA_STRG_REQ_ITEMS.KEY-DELREC |
| TMPLT.POPULATE_FUNCTIONS | 2 | FORM.KEY-F9, TOOLBAR.FUN_BUT.WHEN-MOUSE-UP |


### 10.4 Called forms

| Caller | Built-in | Arguments (verbatim) | ADD_PARAMETER calls in the same unit (name, type, value) |
|---|---|---|---|
| BA_STRG_REQS.STRG_REQ_NBR.KEY-LISTVAL | CALL_FORM | `'LOV_BA_STRG_REQS.fmx', no_hide, no_replace, no_query_only, pl_id` | WINDOW_TITLE  TEXT_PARAMETER = 'قائمة طلبات التخزين فى منطقة الايداع'; WINDOW_WIDTH  TEXT_PARAMETER = 7.5; WINDOW_X_POS TEXT_PARAMETER = 0.4; WINDOW_Y_POS TEXT_PARAMETER = 1; ROW_COUNT TEXT_PARAMETER = 12; P_PORT_CD TEXT_PARAMETER = :BA_STRG_REQS.PORT_CD; P_REQ_NBR TEXT_PARAMETER = :BA_STRG_REQS.STRG_REQ_NBR |
| BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD.KEY-LISTVAL | CALL_FORM | `'LOV_CNTNR_TYPES.fmx', no_hide, no_replace, no_query_only, pl_id` | WINDOW_TITLE TEXT_PARAMETER = 'قائمة رموز أنواع الحاويات'; WINDOW_WIDTH  TEXT_PARAMETER = 5; WINDOW_X_POS TEXT_PARAMETER = 1.7; WINDOW_Y_POS TEXT_PARAMETER = 1.5; ROW_COUNT TEXT_PARAMETER = 6 |
| BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ.KEY-LISTVAL | CALL_FORM | `'LOV_BA_STRG_ITEMS.fmx', no_hide, no_replace, no_query_only, pl_id` | WINDOW_TITLE  TEXT_PARAMETER = 'قائمة أصناف طلبات التخزين فى منطقة الايداع'; WINDOW_WIDTH  TEXT_PARAMETER = 7.5; WINDOW_X_POS TEXT_PARAMETER = 0.4; WINDOW_Y_POS TEXT_PARAMETER = 1; ROW_COUNT TEXT_PARAMETER = 12; P_PORT_CD TEXT_PARAMETER = :BA_STRG_REQS.PORT_CD; P_REQ_NBR TEXT_PARAMETER = :BA_STRG_REQS.STRG_REQ_NBR; P_REQ_DT TEXT_PARAMETER = :BA_STRG_REQS.STRG_REQ_DT |
| BA_STRG_REQ_ITEMS.GDS_TYPE_CD.KEY-LISTVAL | CALL_FORM | `'LOV_GOODS_TYPES.fmx ', no_hide, no_replace, no_query_only, pl_id` | WINDOW_TITLE TEXT_PARAMETER = 'قائمة أنواع البضائع'; WINDOW_WIDTH  TEXT_PARAMETER = 4.3; WINDOW_X_POS TEXT_PARAMETER = 1.8; WINDOW_Y_POS TEXT_PARAMETER = .8; ROW_COUNT TEXT_PARAMETER = 12 |
| BA_STRG_REQ_ITEMS.PKG_TYPE_CD.KEY-LISTVAL | CALL_FORM | `'LOV_PKG_TYPE_CD.fmx ', no_hide, no_replace, no_query_only, pl_id` | WINDOW_TITLE  TEXT_PARAMETER = 'قائمة أنواع الطرود'; WINDOW_WIDTH  TEXT_PARAMETER = 4.6; WINDOW_X_POS TEXT_PARAMETER = 1.8; WINDOW_Y_POS TEXT_PARAMETER = 0.8; ROW_COUNT TEXT_PARAMETER = 12; STATUS TEXT_PARAMETER = 1 |
| PU EXECUTE_FUNCTION | CALL_FORM | `V_CALLED_FORM, no_hide, no_replace, no_query_only, pl_id` | P_USER_ID TEXT_PARAMETER = :PARAMETER.P_USER_ID; P_USER_NAME TEXT_PARAMETER = :PARAMETER.P_USER_NAME; P_WS_ID TEXT_PARAMETER = :PARAMETER.P_WS_ID; P_CURR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_CURR_PORT_CD; P_PORT_TYPE TEXT_PARAMETER = :PARAMETER.P_PORT_TYPE; P_GROUP_CD TEXT_PARAMETER = :PARAMETER.P_GROUP_CD; P_USER_TYPE TEXT_PARAMETER = :PARAMETER.P_USER_TYPE; P_JOB_ID TEXT_PARAMETER = :PARAMETER.P_JOB_ID; P_CLASS_CD TEXT_PARAMETER = :PARAMETER.P_CLASS_CD; P_MODULE_ID TEXT_PARAMETER = TMPLT.FUN_ITEMS(ROW_COUNT).MID; P_MODULE_NAME TEXT_PARAMETER = V_MOD_NAME; P_BRKR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_BRKR_PORT_CD; P_SHPG_AGNT_NBR TEXT_PARAMETER = :PARAMETER.P_SHPG_AGNT_NBR; P_BRKR_NBR TEXT_PARAMETER = :PARAMETER.P_BRKR_NBR; P_LIC_TYPE TEXT_PARAMETER = :PARAMETER.P_LIC_TYPE; P_BANK_CD TEXT_PARAMETER = :PARAMETER.P_BANK_CD; P_BANK_BRNCH_CD TEXT_PARAMETER = :PARAMETER.P_BANK_BRNCH_CD; P_SYS_ID TEXT_PARAMETER = :GLOBAL.SYSTEM_OBJ; P_REP_NO TEXT_PARAMETER = V_SEQ_NO; P_REPORT_NO TEXT_PARAMETER = :GLOBAL.SYSTEM_OBJ \|\|'-'\|\|V_SEQ_NO; DESTYPE TEXT_PARAMETER = 'PRINTER'; PARAMFORM TEXT_PARAMETER = 'NO'; ORACLE_SHUTDOWN TEXT_PARAMETER = 'YES'; MAXIMIZE TEXT_PARAMETER = 'YES' |
| PU EXECUTE_FUNCTION | CALL_FORM | `V_CALLED_FORM, no_hide, no_replace, no_query_only, pl_id` | P_USER_ID TEXT_PARAMETER = :PARAMETER.P_USER_ID; P_USER_NAME TEXT_PARAMETER = :PARAMETER.P_USER_NAME; P_WS_ID TEXT_PARAMETER = :PARAMETER.P_WS_ID; P_CURR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_CURR_PORT_CD; P_PORT_TYPE TEXT_PARAMETER = :PARAMETER.P_PORT_TYPE; P_GROUP_CD TEXT_PARAMETER = :PARAMETER.P_GROUP_CD; P_USER_TYPE TEXT_PARAMETER = :PARAMETER.P_USER_TYPE; P_JOB_ID TEXT_PARAMETER = :PARAMETER.P_JOB_ID; P_CLASS_CD TEXT_PARAMETER = :PARAMETER.P_CLASS_CD; P_MODULE_ID TEXT_PARAMETER = TMPLT.FUN_ITEMS(ROW_COUNT).MID; P_MODULE_NAME TEXT_PARAMETER = V_MOD_NAME; P_BRKR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_BRKR_PORT_CD; P_SHPG_AGNT_NBR TEXT_PARAMETER = :PARAMETER.P_SHPG_AGNT_NBR; P_BRKR_NBR TEXT_PARAMETER = :PARAMETER.P_BRKR_NBR; P_LIC_TYPE TEXT_PARAMETER = :PARAMETER.P_LIC_TYPE; P_BANK_CD TEXT_PARAMETER = :PARAMETER.P_BANK_CD; P_BANK_BRNCH_CD TEXT_PARAMETER = :PARAMETER.P_BANK_BRNCH_CD; P_SYS_ID TEXT_PARAMETER = :GLOBAL.SYSTEM_OBJ; P_REP_NO TEXT_PARAMETER = V_SEQ_NO; P_REPORT_NO TEXT_PARAMETER = :GLOBAL.SYSTEM_OBJ \|\|'-'\|\|V_SEQ_NO; DESTYPE TEXT_PARAMETER = 'PRINTER'; PARAMFORM TEXT_PARAMETER = 'NO'; ORACLE_SHUTDOWN TEXT_PARAMETER = 'YES'; MAXIMIZE TEXT_PARAMETER = 'YES' |

### 10.5 Database tables / views referenced in SQL (13)

Extracted from active (non-comment) code. Record-group queries are listed in section 7.

| Object | DML used | Referenced in |
|---|---|---|
| BA_OUT_ITEMS | SELECT | PU CGRI$CHK_BA_STRG_REQ_ITEMS |
| BA_REPKG_REQS | SELECT | PU CGFK$CHK_BA_STRG_REQ_ITEMS_2 |
| BA_RPKG_RSLTD_ITEMS | SELECT | PU CGRI$CHK_BA_STRG_REQ_ITEMS |
| BA_STRG_CNTNRS | SELECT | BA_STRG_CNTNRS.PRE-INSERT, PU CGFK$CHK_BA_STRG_REQ_ITEMS_4, PU CGFK$QRY_BA_STRG_REQ_ITEMS_3, PU CGUV$CHK_BSC_PK, PU GET_NEXT_CNTNR_SEQ |
| BA_STRG_REQS | SELECT | BA_STRG_REQS.STRG_REQ_NBR.KEY-NEXT-ITEM, PU CGFK$CHK_BA_STRG_CNTNRS_BSC_BA, PU CGFK$CHK_BA_STRG_REQ_ITEMS_5 |
| BA_STRG_REQ_ITEMS | SELECT | BA_STRG_CNTNRS.STRD_CNTNR_GDS_WGT.WHEN-VALIDATE-ITEM, BA_STRG_REQ_ITEMS.PRE-INSERT, PU CGRI$CHK_BA_STRG_CNTNRS, PU CGUV$CHK_SRI_PK, PU GET_NEXT_ITEM_SEQ |
| CNTNR_TYPES | SELECT | BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD.WHEN-VALIDATE-ITEM, PU CGFK$CHK_BA_STRG_CNTNRS_BSC_CT, PU CGFK$QRY_BA_STRG_CNTNRS_BSC_CT |
| EXT_TRNFR_SHPMTS | SELECT | PU CGFK$CHK_BA_STRG_CNTNRS_BSC_TS |
| PKG_TYPES | SELECT | BA_STRG_REQ_ITEMS.PKG_TYPE_CD.WHEN-VALIDATE-ITEM, PU CGFK$CHK_BA_STRG_REQ_ITEMS_3, PU CGFK$QRY_BA_STRG_REQ_ITEMS_2 |
| SC_PORT_SETTING | SELECT | PU EXECUTE_FUNCTION |
| SC_SYSTEM_OBJECTS | SELECT | PU EXECUTE_FUNCTION |
| SD_PORTS | SELECT | BA_STRG_REQS.WHEN-CREATE-RECORD, PU CGFK$CHK_BA_STRG_REQS_BASR_SDP, PU CGFK$QRY_BA_STRG_REQS_BASR_SDP, PU INIT_REQ_REC |
| SEA_GOODS_TYPES | SELECT | BA_STRG_REQ_ITEMS.GDS_TYPE_CD.WHEN-VALIDATE-ITEM, PU CGFK$CHK_BA_STRG_REQ_ITEMS_SRI, PU CGFK$QRY_BA_STRG_REQ_ITEMS_SRI |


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
| CFG_ERROR | MISSING SOURCE | MISSING SOURCE | MISSING SOURCE | MISSING SOURCE | FORM.ON-ERROR, BA_STRG_CNTNRS.STRD_CNTNR_MRK.WHEN-VALIDATE-ITEM, BA_STRG_CNTNRS.STRD_CNTNR_TARE_WGT.WHEN-VALIDATE-ITEM, BA_STRG_REQ_ITEMS.L_BSC_CNTNR_MRK.WHEN-VALIDATE-ITEM | CIC_OLB.olb:CFG_ERROR |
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
| P_CURR_PORT_CD | default (CHAR) / OLB | default/OLB | P_CURR_PORT_CD | BA_STRG_REQS.WHEN-CREATE-RECORD, FORM.WHEN-NEW-FORM-INSTANCE, PU CHECK_EDI_MSG_LOV, PU CHECK_EDI_MSG_TIMER, PU CHECK_TIMEOUT, PU EXECUTE_FUNCTION, PU FOR_EDI_MSG, PU INIT_REQ_REC, PU PRINT_REPORT |
| P_MODULE_ID | default (CHAR) / OLB | default/OLB | P_MODULE_ID | FORM.WHEN-NEW-FORM-INSTANCE |
| P_MODULE_NAME | default (CHAR) / OLB | default/OLB | P_MODULE_NAME | FORM.KEY-DUPREC, FORM.KEY-EDIT, FORM.KEY-F5, FORM.WHEN-NEW-FORM-INSTANCE, FORM.WHEN-WINDOW-ACTIVATED, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED, TOOLBAR.RE_ENTER_QUERY.WHEN-BUTTON-PRESSED, TOOLBAR.SAVE.WHEN-BUTTON-PRESSED |
| P_APPLICATION_NAME | default (CHAR) / OLB | default/OLB | P_APPLICATION_NAME | – |
| P_USER_ID | default (CHAR) / OLB | default/OLB | P_USER_ID | FORM.WHEN-NEW-FORM-INSTANCE, PU EDI_MSG_LOV, PU EXECUTE_FUNCTION, PU FOR_EDI_MSG, PU PRINT_REPORT |
| P_WS_ID | default (CHAR) / OLB | default/OLB | P_WS_ID | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| P_USER_NAME | default (CHAR) / OLB | default/OLB | P_USER_NAME | FORM.KEY-DUPREC, FORM.KEY-EDIT, FORM.KEY-F5, FORM.WHEN-WINDOW-ACTIVATED, PU EDI_MSG_LOV, PU EXECUTE_FUNCTION, PU PRINT_REPORT, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED, TOOLBAR.RE_ENTER_QUERY.WHEN-BUTTON-PRESSED, TOOLBAR.SAVE.WHEN-BUTTON-PRESSED |
| CG$STARTUP_MODE | default (CHAR) / OLB | NORMAL | – | – |
| P_PORT_CD | default (CHAR) / OLB | – | – | BA_STRG_REQS.PRE-QUERY |
| P_REQ_NBR | default (CHAR) / OLB | – | – | BA_STRG_REQS.PRE-QUERY |
| P_REQ_DT | default (CHAR) / OLB | – | – | BA_STRG_REQS.PRE-QUERY |

### 12.1 :GLOBAL variables (18)

| Global | Read in | Written in |
|---|---|---|
| CG$HP_HFILE | BA_STRG_CNTNRS.KEY-HELP, BA_STRG_REQS.KEY-HELP, BA_STRG_REQ_ITEMS.KEY-HELP, FORM.KEY-HELP | BA_STRG_CNTNRS.KEY-HELP, BA_STRG_REQS.KEY-HELP, BA_STRG_REQ_ITEMS.KEY-HELP, FORM.KEY-HELP |
| CG$HP_HPATH | BA_STRG_CNTNRS.KEY-HELP, BA_STRG_REQS.KEY-HELP, BA_STRG_REQ_ITEMS.KEY-HELP, FORM.KEY-HELP | FORM.PRE-FORM |
| CG$QUERY_MODE | FORM.KEY-MENU, FORM.ON-POPULATE-DETAILS, FORM.WHEN-NEW-BLOCK-INSTANCE, PU CG$WHEN_NEW_FORM_INSTANCE | PU CG$WHEN_NEW_FORM_INSTANCE |
| CNTNR_TYPE | BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD.KEY-LISTVAL | – |
| CNTNR_TYPE_CD | BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD.KEY-LISTVAL | – |
| EXECUTE_QUERY_NOW | BA_STRG_REQS.STRG_REQ_DT.KEY-NEXT-ITEM | BA_STRG_REQS.PRE-QUERY, BA_STRG_REQS.STRG_REQ_DT.KEY-NEXT-ITEM, BA_STRG_REQS.STRG_REQ_NBR.KEY-NEXT-ITEM, BA_STRG_REQ_ITEMS.PRE-QUERY, BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ.KEY-NEXT-ITEM, FORM.WHEN-NEW-FORM-INSTANCE … (+1) |
| EXIT | TOOLBAR.EXIT.WHEN-BUTTON-PRESSED | – |
| GDS_TYPE_CD | BA_STRG_REQ_ITEMS.GDS_TYPE_CD.KEY-LISTVAL | BA_STRG_REQ_ITEMS.GDS_TYPE_CD.KEY-LISTVAL, BA_STRG_REQ_ITEMS.GDS_TYPE_CD.WHEN-VALIDATE-ITEM |
| GDS_TYPE_DESC | BA_STRG_REQ_ITEMS.GDS_TYPE_CD.KEY-LISTVAL | BA_STRG_REQ_ITEMS.GDS_TYPE_CD.KEY-LISTVAL |
| ISRG_REQ_DT | BA_STRG_REQ_ITEMS.PRE-QUERY | PU INIT_FORM |
| MIN_TARE_WGT | BA_STRG_CNTNRS.STRD_CNTNR_TARE_WGT.WHEN-VALIDATE-ITEM, BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD.KEY-LISTVAL | BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD.WHEN-VALIDATE-ITEM |
| PKG_TYPE_CD | BA_STRG_REQ_ITEMS.PKG_TYPE_CD.KEY-LISTVAL | BA_STRG_REQ_ITEMS.PKG_TYPE_CD.KEY-LISTVAL |
| PKG_TYPE_DESC | BA_STRG_REQ_ITEMS.PKG_TYPE_CD.KEY-LISTVAL | BA_STRG_REQ_ITEMS.PKG_TYPE_CD.KEY-LISTVAL |
| PORT_CD | BA_STRG_REQS.PRE-QUERY, BA_STRG_REQS.STRG_REQ_NBR.KEY-LISTVAL, BA_STRG_REQ_ITEMS.PRE-QUERY | BA_STRG_REQS.STRG_REQ_DT.KEY-NEXT-ITEM, BA_STRG_REQS.STRG_REQ_NBR.KEY-NEXT-ITEM, BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ.KEY-LISTVAL, BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ.KEY-NEXT-ITEM, PU INIT_FORM |
| STRD_ITEM_SEQ | BA_STRG_REQ_ITEMS.PRE-QUERY, BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ.KEY-LISTVAL | BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ.KEY-LISTVAL, BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ.KEY-NEXT-ITEM, PU INIT_FORM |
| STRG_REQ_DT | BA_STRG_REQS.PRE-QUERY, BA_STRG_REQS.STRG_REQ_NBR.KEY-LISTVAL, BA_STRG_REQ_ITEMS.PRE-QUERY | BA_STRG_REQS.STRG_REQ_DT.KEY-NEXT-ITEM, BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ.KEY-LISTVAL, BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ.KEY-NEXT-ITEM |
| STRG_REQ_NBR | BA_STRG_REQS.PRE-QUERY, BA_STRG_REQS.STRG_REQ_NBR.KEY-LISTVAL, BA_STRG_REQ_ITEMS.PRE-QUERY | BA_STRG_REQS.STRG_REQ_DT.KEY-NEXT-ITEM, BA_STRG_REQS.STRG_REQ_NBR.KEY-LISTVAL, BA_STRG_REQS.STRG_REQ_NBR.KEY-NEXT-ITEM, BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ.KEY-LISTVAL, BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ.KEY-NEXT-ITEM, PU INIT_FORM |
| SYSTEM_OBJ | PU EXECUTE_FUNCTION | PU EXECUTE_FUNCTION (DEFAULT_VALUE) |

### 12.2 :SYSTEM variables (14)

| Variable | Used in |
|---|---|
| BLOCK_STATUS | FORM.KEY-CLRREC |
| COORDINATION_OPERATION | FORM.ON-CLEAR-DETAILS |
| CURRENT_FORM | TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED |
| CURSOR_BLOCK | BA_STRG_CNTNRS.PORT_CD.KEY-LISTVAL, BA_STRG_CNTNRS.STRD_CNTNR_GDS_WGT.KEY-LISTVAL, BA_STRG_CNTNRS.STRD_CNTNR_MRK.KEY-LISTVAL, BA_STRG_CNTNRS.STRD_CNTNR_SEQ.KEY-LISTVAL, BA_STRG_CNTNRS.STRD_CNTNR_TARE_WGT.KEY-LISTVAL, BA_STRG_CNTNRS.STRD_CNTNR_TYPE.KEY-LISTVAL … (+34) |
| CURSOR_ITEM | BA_STRG_CNTNRS.PORT_CD.KEY-LISTVAL, BA_STRG_CNTNRS.STRD_CNTNR_GDS_WGT.KEY-LISTVAL, BA_STRG_CNTNRS.STRD_CNTNR_MRK.KEY-LISTVAL, BA_STRG_CNTNRS.STRD_CNTNR_MRK.WHEN-VALIDATE-ITEM, BA_STRG_CNTNRS.STRD_CNTNR_SEQ.KEY-LISTVAL, BA_STRG_CNTNRS.STRD_CNTNR_TARE_WGT.KEY-LISTVAL … (+37) |
| CURSOR_RECORD | BA_STRG_CNTNRS.PORT_CD.KEY-LISTVAL, BA_STRG_CNTNRS.STRD_CNTNR_GDS_WGT.KEY-LISTVAL, BA_STRG_CNTNRS.STRD_CNTNR_MRK.KEY-LISTVAL, BA_STRG_CNTNRS.STRD_CNTNR_SEQ.KEY-LISTVAL, BA_STRG_CNTNRS.STRD_CNTNR_TARE_WGT.KEY-LISTVAL, BA_STRG_CNTNRS.STRD_CNTNR_TYPE.KEY-LISTVAL … (+31) |
| CURSOR_VALUE | BA_STRG_CNTNRS.STRD_CNTNR_MRK.WHEN-VALIDATE-ITEM, BA_STRG_REQS.STRG_REQ_DT.WHEN-VALIDATE-ITEM, BA_STRG_REQ_ITEMS.L_BSC_CNTNR_MRK.WHEN-VALIDATE-ITEM, TITLE.SYSTEM_DATE.WHEN-VALIDATE-ITEM |
| FORM_STATUS | FORM.KEY-CLRFRM, TOOLBAR.SAVE.WHEN-BUTTON-PRESSED |
| MASTER_BLOCK | FORM.ON-CLEAR-DETAILS |
| MODE | BA_STRG_CNTNRS.PORT_CD.KEY-LISTVAL, BA_STRG_CNTNRS.STRD_CNTNR_GDS_WGT.KEY-LISTVAL, BA_STRG_CNTNRS.STRD_CNTNR_MRK.KEY-LISTVAL, BA_STRG_CNTNRS.STRD_CNTNR_SEQ.KEY-LISTVAL, BA_STRG_CNTNRS.STRD_CNTNR_TARE_WGT.KEY-LISTVAL, BA_STRG_CNTNRS.STRD_CNTNR_TYPE.KEY-LISTVAL … (+33) |
| TAB_NEW_PAGE | FORM.WHEN-TAB-PAGE-CHANGED |
| TRIGGER_BLOCK | FORM.KEY-CLRREC, FORM.KEY-CQUERY, FORM.ON-CLEAR-DETAILS |
| TRIGGER_ITEM | BA_STRG_CNTNRS.STRD_CNTNR_MRK.WHEN-VALIDATE-ITEM, BA_STRG_REQS.STRG_REQ_DT.WHEN-VALIDATE-ITEM, BA_STRG_REQ_ITEMS.L_BSC_CNTNR_MRK.WHEN-VALIDATE-ITEM, TITLE.SYSTEM_DATE.WHEN-VALIDATE-ITEM |
| TRIGGER_RECORD | BA_STRG_CNTNRS.POST-QUERY, BA_STRG_REQS.POST-QUERY, BA_STRG_REQ_ITEMS.POST-QUERY |


## 13. Menu & Security

### 13.1 Menu and functions

| Property | Value |
|---|---|
| Menu module | `CIC_MENU`; no menu parameter is read |
| Callers | SPSS4120 function `OPEN_IN_ITEMS` (`SPSS4120.CALL_FUNCTION` → page 4130 with `P4130_MODULE_ID`, `P4130_P_PORT_CD`, `P4130_P_REQ_NBR`, `P4130_P_REQ_DT`); `OPEN_OUT_ITEMS` passes the same parameters to its own module |
| Functions (TMPLT / EXEC_FUNS) | none of its own (`EXEC_FUNS`, `ADJ_FUNS` are `NULL`) |
| Security | the rights come from the f345 Page Functions list / application privileges; the grids are query only for request status 4 / 6 |

## 14. Risk Assessment

| # | Risk | Location | Level | Reason | Proposed APEX approach |
|---|---|---|---|---|---|
| 1 | Header fixed by caller parameters; `P0_PAGE_PK` is shared by all pages | BA_STRG_REQS.PRE-QUERY | Low | a key left by another page could open a wrong record | `SPSS4130.PARAMETERS_ENTRY` recomputes `P0_PAGE_PK` from the parameters on every load (NULL without them) |
| 2 | Item side effects inside a grid row (type name, tare weight, MARK_REQ → package type 2 / quantity 1) | WHEN-VALIDATE-ITEM of STRD_CNTNR_TYPE_CD, GDS_TYPE_CD, PKG_TYPE_CD, STRD_CNTNR_SEQ | Medium | FOS cannot return grid columns | column DAs with native *Execute Server-side Code* (`ig_column_action`) |
| 3 | `MAKE_FIELD_ENTRABLE(PKG_TYPE_CD / ACTL_QTY)` and `STRD_ITEM_MARK` required by the goods type | GDS_TYPE_CD.WHEN-VALIDATE-ITEM | Medium | per-row lock of grid cells needs JavaScript | values forced by the row save, mark checked by a row validation (D5) |
| 4 | Query-only grids for request status 4 / 6 | WHEN-NEW-RECORD-INSTANCE | Low | per-record block property | column read-only condition + refusal in the row saves |
| 5 | Decimal weights / quantities (4 decimals) | both grids | Low | the page 0 `number_only` handler keeps digits only | columns without `number_only` + range validations |
| 6 | Two grid saves in one submit (a container and its items) | BA_STRG_CNTNRS / BA_STRG_REQ_ITEMS | Low | a new container must be saved before an item can point to it | containers saved first (process 110, items 120); the container LOV lists saved containers only, as in Forms |

## 15. Open Questions / Missing Sources

| # | Open question / missing source | Status (2026-12-02) | Why it matters | Needed from |
|---|---|---|---|---|
| 1 | LOV forms `LOV_BA_STRG_REQS` / `LOV_BA_STRG_ITEMS` (re-query of another request / one item) | not converted (D2, D4): the request comes from SPSS4120 | – | business confirmation |
| 2 | SC_SYSTEM_OBJECTS row of the OPEN_IN_ITEMS module with `SYS_OS_FILE_NAME = 'SPSS4130'` (= APEX page name) | needed by SPSS4120 `CALL_FUNCTION` to find page 4130 | OPEN_IN_ITEMS | administrators |
| 3 | `ACTIVITY_DB.ADD_ACTIVITY`, `STR_DB.GETARBMSG` (messages 18-62 / 63 / 64 / 201 / 202) | database packages, used as in SPSS4120 / SPSS3120 | activity log, Arabic texts | DBA (grants) |
| 4 | NIB library frame triggers | not converted (frame behaviour = f345 shell) | – | – |
