# SPSS4200 – Inventory & Migration Risk Assessment

- **Form:** SPSS4200: repackaging requests of the bonded area. The request `BA_REPKG_REQS` (single record, insert / update / delete, number from `PRE-INSERT` in the fiscal year) on an accepted storage request (`BA_STRG_REQS`, `REQ_STA_CD` 4), the storage item being repackaged `BA_STRG_REQ_ITEM2` (single record of `BA_STRG_REQ_ITEMS`, chosen by `STRD_ITEM_SEQ`, attached to the request by `REPKG_REQ_NBR` / `REPKG_REQ_DT`) and its resulting items `BA_RPKG_RSLTD_ITEMS` (3 rows; the item balances `PKGS_QTY_BALC` / `PKGS_WGT_BALC` move with them). Side-menu functions `TRNFR2REVIEW`, `REJECT_REQ`, `ACCEPT_REQ`, `CRRCT_REQ`, `DEL_ALL`, `PRINT_REQ`, `OPEN_IN_ITEMS`, `OPEN_OUT_ITEMS`.
- **Source:** `forms/SPSS/SPSS4200_fmb.xml` (frmf2xml output)
- **Target:** Oracle APEX 21.2 on Oracle Database 12.1.0.2, application **203530** (SPSS, built from f345), CLAUDE.md §4b, §4c

## 1. Summary

**Complexity: HIGH** · **business logic: HIGH** (balance arithmetic between the storage item and its results, item attach / detach, request life cycle with activity log, acceptance that books the remaining balances) · **Effort ESTIMATE: 3 developer-days** (converted 2026-12-05, not compiled / imported)

### 1.1 Counts

| Object | Count | Notes |
|---|---|---|
| Blocks | 7 | 3 base-table: `BA_REPKG_REQS` (master, i/u/d), `BA_STRG_REQ_ITEM2` (base table `BA_STRG_REQ_ITEMS`, single record, Delete Allowed = false), `BA_RPKG_RSLTD_ITEMS` (3 rows, i/u/d); OLB frame TITLE, EDI_MSG, LSIDE, TOOLBAR |
| Items | 138 | BA_REPKG_REQS 18, BA_STRG_REQ_ITEM2 21, BA_RPKG_RSLTD_ITEMS 19, frame 80 |
| Triggers | 297 (132 with code) | Form 34 · Block 31 · Item 232 |
| Trigger PL/SQL lines | 3,843 total / 2,956 active | business ≈ 450 active lines (validations, balance arithmetic, PRE-INSERT numbering) |
| Program units | 54 | 1,844 total / 1,363 active; business: `EXEC_FUNS`, `ADJ_FUNS`, `ACCEPT_REQ`, `DEL_ALL_ITEMS_PROC`, `SET_REPKG_ORDER_STATUS`, `CALL_STRG_REQ_NBR_LOV`, `CALL_REPKG_REQ_NBR_LOV`, `ENABLE_*` |
| Relations | 0 | master-detail by Designer block synchronisation (REPKG_REQ_NBR / DT; PORT_CD / STRG_REQ_NBR / STRG_REQ_DT / STRD_ITEM_SEQ) |
| LOVs / record groups | 3 / 3 | port, package type, manifest type; LOV forms LOV_BA_REPKG_REQS, LOV_BA_STRG_REQS, LOV_BA_STRG_ITEMS |
| Canvases / Windows | 5 / 1 | CG$PAGE_1 (all three blocks, no tab canvas) + OLB frame canvases |
| Module parameters | 21 | frame parameters (P_CURR_PORT_CD, P_USER_TYPE, JOB_ID …) |
| Alerts / visual attributes | 10 / 51 | OLB alerts |
| Attached libraries | 17 | CIC_LIB, CIC_AMSG, NIB frame … |

### 1.2 Complexity rubric

| Metric | Value | Category |
|---|---|---|
| Data blocks | 3 base-table | Medium |
| Triggers | 132 with code, ≈ 30 business | High |
| Lines of PL/SQL | ≈ 700 business lines (triggers + program units) | High |
| Master–detail | 2 levels (request → item → results) on one canvas | Medium |
| Called forms / libraries | 3 LOV forms, 2 item modules, 1 report, activity log | High |
| Special features | balance arithmetic, Hijri dates in keys, fiscal-year numbering, side-menu functions, query-only by status / user | High |

## 2. Module header

| Property | Value |
|---|---|
| Form name | SPSS4200 |
| Title | SPSS4200 |
| First navigation block | BA_REPKG_REQS |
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
  SPSS4200

MODIFIED
  APPDEV248       16/06/26  11:48 created by Form Generator for
                                  Form Builder Version 6.0.3.11.0

Repository APPLICATION SYSTEM
  SEA&DRY_SHPMT Version 1

PURPOSE
  To support Functions: SPSS4200

MODULE DESCRIPTION
MAINTAIN RE-PACKAGING REQUESTS IN BONDED.

*************************************************************************
* Warning: This Module is developed from Function SPSS4200
* which only has some of its Entities directly implemented as
* Tables accessible to this user.
* This suggests that part of the Module may be a manual process
*************************************************************************


MODULE NOTES
Developed by Application Design Transformer from Function SPSS4200
Candidate Module because it is an elementary Function
.
Identified as a screen because not overnight and not retrieval only
.



TABLE USAGES
  BASE   BA_REPKG_REQS                 SEL INS UPD DEL
  BASE   BA_STRG_REQ_ITEMS             SEL INS UPD
  BASE   BA_RPKG_RSLTD_ITEMS           SEL INS UPD DEL

REFERENTIAL INTEGRITY RULES
Block BA_REPKG_REQS
  Deletion of BA_REPKG_REQS prevented if BA_STRG_REQ_ITEMS records exist
  Foreign key(s): SRI_REPRQ_FK
Block BA_RPKG_RSLTD_ITEMS
  Deletion of BA_RPKG_RSLTD_ITEMS prevented if BA_OUT_ITEMS records exist
  Foreign key(s): OTI_RRI_FK

WARNINGS - 16/06/26  11:48
  01362: Popup list has too many values; 7 valid values (maximum is
         5)
  01001: No PL/SQL block text for button item
         BA_REPKG_REQS.REPKG_LOV_BUT; Button has no functionality.
  01001: No PL/SQL block text for button item
         BA_REPKG_REQS.PRESENT_TO_CUSTOMS; Button has no
         functionality.
  01001: No PL/SQL block text for button item  BA_REPKG_REQS.REJECT;
          Button has no functionality.
  01001: No PL/SQL block text for button item  BA_REPKG_REQS.ACCEPT;
          Button has no functionality.
  01001: No PL/SQL block text for button item
         BA_REPKG_REQS.CORRECT; Button has no functionality.
  01001: No PL/SQL block text for button item
         BA_REPKG_REQS.CANCEL_ALL_RSLTD_ITEMS; Button has no
         functionality.
  01001: No PL/SQL block text for button item
         BA_REPKG_REQS.STRG_LOV_BUT; Button has no functionality.
  01474: Combo-box list style invalid
  01196: Column Usage BA_STRG_REQ_ITEMS.STRG_REQ_DT has display
         length 10 but format of length 23
  01280: display length = 6, item length = 5;
  01001: No PL/SQL block text for button item
         BA_STRG_REQ_ITEM2.STRD_ITEM_LOV; Button has no
         functionality.
  01280: display length = 6, item length = 4;
  01196: Column Usage BA_STRG_REQ_ITEMS.REPKG_REQ_DT has display
         length 10 but format of length 16
  01280: display length = 5, item length = 2;
  01196: Column Usage BA_RPKG_RSLTD_ITEMS.STRG_REQ_DT has display
         length 10 but format of length 20
  01427: FK SRI_REPRQ_FK considered mandatory in order to link
         blocks based on tables BA_STRG_REQ_ITEMS and BA_REPKG_REQS
  01157: Foreign key item(s) in BA_STRG_REQ_ITEMS not enterable;
         those in lookup not a unique key  (PKG_TYPE_DESC - Pkg
         Type Desc)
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
| BA_REPKG_REQS | BA_REPKG_REQS | same as query source (default) | base-table | default/OLB | 4 | – | ORDER BY REPKG_REQ_DT DESC       ,REPKG_REQ_NBR DESC | default/OLB | default/OLB | default/OLB | default/OLB | CG$PAGE_1 | cic_olb.olb:CGSO$BLOCK |
| BA_STRG_REQ_ITEM2 | BA_STRG_REQ_ITEMS | same as query source (default) | base-table | default/OLB | 4 | – | – | default/OLB | default/OLB | false | default/OLB | CG$PAGE_1 | cic_olb.olb:CGSO$BLOCK |
| BA_RPKG_RSLTD_ITEMS | BA_RPKG_RSLTD_ITEMS | same as query source (default) | base-table | 3 | 6 | – | – | default/OLB | default/OLB | default/OLB | default/OLB | CG$PAGE_1 | cic_olb.olb:CGSO$BLOCK_MR |

Block `BA_REPKG_REQS` comment (decoded):

```text
*******************************************************************

BLOCK NAME
  BA_REPKG_REQS

TABLE COMMENT


TABLE USAGE COMMENT
  Autogenerated by App Des Transformer.

TABLE USAGES
  BASE   BA_REPKG_REQS                 SEL INS UPD DEL
  ...    PORT_CD                       SEL INS
  ...    REQ_STA_CD                    SEL INS UPD NUL
  ...    REPKG_REQ_NBR                 SEL
  ...    REPKG_REQ_DT                  SEL INS
  ...    STRG_REQ_NBR                  SEL INS UPD
  ...    STRG_REQ_DT                   SEL INS UPD
  ...    REPKG_RMRKS                   SEL INS UPD NUL

TUI DESCRIPTION


*******************************************************************
```

Block `BA_STRG_REQ_ITEM2` comment (decoded):

```text
*******************************************************************

BLOCK NAME
  BA_STRG_REQ_ITEM2

TABLE COMMENT


TABLE USAGE COMMENT
  Autogenerated by App Des Transformer.

TABLE USAGES
  BASE   BA_STRG_REQ_ITEMS             SEL INS UPD
  ...    PORT_CD                       SEL
  ...    STRG_REQ_NBR                  SEL
  ...    STRG_REQ_DT                   SEL
  ...    MFST_TYPE                                 NUL
  ...    MFST_NBR                      SEL         NUL
  ...    MFST_DT                       SEL         NUL
  ...    BL_SEQ                        SEL         NUL
  ...    BL_ITEM_SEQ                   SEL         NUL
  ...    STRD_ITEM_SEQ                 SEL
  ...    GDS_DESC                      SEL
  ...    ACTL_QTY                      SEL
  ...    PKG_TYPE_CD                   SEL
  ...    ACTL_WGT                      SEL
  ...    PKGS_QTY_BALC                 SEL     UPD
  ...    PKGS_WGT_BALC                 SEL     UPD
  ...    STRD_CNTNR_SEQ                SEL         NUL
  ...    GDS_TYPE_CD                   SEL
  ...    REPKG_REQ_NBR                 SEL     UPD NUL
  ...    REPKG_REQ_DT                  SEL     UPD NUL

JOIN CONDITION
  BA_STRG_REQ_ITEM2.PORT_CD = BA_REPKG_REQS.PORT_CD
  BA_STRG_REQ_ITEM2.REPKG_REQ_NBR = BA_REPKG_REQS.REPKG_REQ_NBR
  BA_STRG_REQ_ITEM2.REPKG_REQ_DT = BA_REPKG_REQS.REPKG_REQ_DT

TUI DESCRIPTION


*******************************************************************
```

Block `BA_RPKG_RSLTD_ITEMS` comment (decoded):

```text
*******************************************************************

BLOCK NAME
  BA_RPKG_RSLTD_ITEMS

TABLE COMMENT


TABLE USAGE COMMENT
  Autogenerated by App Des Transformer.

TABLE USAGES
  BASE   BA_RPKG_RSLTD_ITEMS           SEL INS UPD DEL
  ...    PORT_CD                       SEL INS
  ...    STRG_REQ_NBR                  SEL INS
  ...    STRG_REQ_DT                   SEL INS
  ...    STRD_ITEM_SEQ                 SEL INS
  ...    RSLTD_ITEM_SEQ                SEL
  ...    RSLTD_ITEM_DESC               SEL INS UPD
  ...    RPKG_QTY                      SEL INS UPD
  ...    RSLTD_QTY                     SEL INS UPD
  ...    PKG_TYPE_CD                   SEL INS UPD
  ...    RPKG_WGT                      SEL INS UPD
  ...    RSLTD_QTY_BALC                SEL INS UPD
  ...    RSLTD_WGT                     SEL INS UPD
  ...    RSLTD_WGT_BALC                SEL INS UPD
  ...    RPKG_RMRKS                    SEL INS UPD NUL

JOIN CONDITION
  BA_RPKG_RSLTD_ITEMS.PORT_CD = BA_STRG_REQ_ITEM2.PORT_CD
  BA_RPKG_RSLTD_ITEMS.STRG_REQ_NBR = BA_STRG_REQ_ITEM2.STRG_REQ_NBR
  BA_RPKG_RSLTD_ITEMS.STRG_REQ_DT = BA_STRG_REQ_ITEM2.STRG_REQ_DT
  BA_RPKG_RSLTD_ITEMS.STRD_ITEM_SEQ = BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ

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

### 4.5 Block `BA_REPKG_REQS` (18 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | PORT_CD | – | CGSO$CHAR_ARB | Number | 4 | PORT_CD | – | true | CGFK$BA_REPKG_REQS_PORT_CD | – | – | CG$PAGE_1 | – | ·/false/· | رمــــــــــــز الجمرك | – | جمرك التسجيل - list of values available |
| 2 | L_SDP_PORT_NAME | – | CGSO$CHAR_ARB_DO | – | 40 | – | false | false | – | – | – | CG$PAGE_1 | – | ·/·/true | – | – | اسم الميناء |
| 3 | REQ_STA_CD | List Item | CGSO$CHAR_ARB_DO | Number | 2 | REQ_STA_CD | – | – | – | 1 | – | CG$PAGE_1 | – | true/true/true | حالـــــــــــة الطلب | – | 1=مرحلة تعبئة البيانات بمنطقة الأيداع; 2=معروض على الجمرك للمراجعة; 3=مرفوض و معاد لموظف الأيداع للتعديل; 4=مقبول  و منتهى; 5=تصحيح بيانات سبق قبولها بالجمرك; 6=مربوط على اذن تسليم |
| 4 | REPKG_REQ_NBR | – | CGSO$CHAR_ARB | Number | 7 | REPKG_REQ_NBR | – | false | – | – | – | CG$PAGE_1 | – | false/false/· | طلـب اعادة التغليف | – | رقم طلب اعادة التغليف |
| 5 | REPKG_LOV_BUT | – | CGSO$LOV_BUT | – | 2 | – | false | – | – | – | – | CG$PAGE_1 | – | – | – | – | – |
| 6 | REPKG_REQ_DT | – | CGSO$HDATE_ARB | – | – | REPKG_REQ_DT | – | true | – | – | – | CG$PAGE_1 | – | ·/false/· | تاريخــــــــــه | – | تاريخ طلب اعادة التغليف |
| 7 | PRESENT_TO_CUSTOMS | – | CGSO$BUTTON | – | 11 | – | false | – | – | – | – | – | false | false/false/false | عرض على الجمارك | – | – |
| 8 | REJECT | – | CGSO$BUTTON | – | 5 | – | false | – | – | – | – | – | false | false/false/false | رفض | – | – |
| 9 | ACCEPT | – | CGSO$BUTTON | – | 4 | – | false | – | – | – | – | – | false | false/false/false | قبول | – | – |
| 10 | CORRECT | – | CGSO$BUTTON | – | 5 | – | false | – | – | – | – | – | false | false/false/false | تصحيح | – | – |
| 11 | CANCEL_ALL_RSLTD_ITEMS | – | CGSO$BUTTON | – | 11 | – | false | – | – | – | – | – | false | false/false/false | إلغاء جميع الأصناف | – | – |
| 12 | STRG_REQ_NBR | – | CGSO$CHAR_ARB | Number | 7 | STRG_REQ_NBR | – | true | – | – | – | CG$PAGE_1 | – | – | طلــــــــــب التخزين | – | رقم طلب التخزين |
| 13 | STRG_LOV_BUT | – | CGSO$LOV_BUT | – | 2 | – | false | – | – | – | – | CG$PAGE_1 | – | – | – | – | – |
| 14 | STRG_REQ_DT | – | CGSO$HDATE_ARB_DO | – | – | STRG_REQ_DT | – | true | – | – | – | CG$PAGE_1 | – | – | تاريخــــــــــه | – | تاريخ طلب التخزين |
| 15 | OWNER_NAME | – | CGSO$CHAR_ARB_DO | – | 200 | – | false | false | – | – | – | CG$PAGE_1 | – | – | المـــــــــــــــــــالك | – | اسم المالك |
| 16 | GOODS_ORIGIN_CD | List Item | CGSO$CHAR_ARB_DO | Number | 2 | – | false | false | – | 1 | – | CG$PAGE_1 | – | ·/·/true | جهة ورود البضاعة | – | 1=الساحة الجمركية; 2=داخل المملكة; 3=من خارج المملكة عن طريق جمرك آخر |
| 17 | STRG_DIRECTION_CD | List Item | CGSO$CHAR_ARB_DO | Number | 2 | – | false | false | – | 1 | – | CG$PAGE_1 | – | – | الغرض من الايداع | – | 1=ترسيم-الأستيراد; 2=اعادة التصدير; 3=التصدير; 4=المسافنة; 5=الدخول المؤقت; 6=الترانزيت |
| 18 | REPKG_RMRKS | – | CGSO$CHAR_ARB_ED | – | – | REPKG_RMRKS | – | – | – | – | – | CG$PAGE_1 | – | – | ملاحظـــــــــــــــــات | – | ملاحظات |

### 4.6 Block `BA_STRG_REQ_ITEM2` (21 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | PORT_CD | – | CGSO$NUMBER_MD | – | 4 | PORT_CD | – | false | – | – | – | – | false | false/false/false | رمز جمرك التسجيل | BA_REPKG_REQS.PORT_CD | رمز جمرك التسجيل |
| 2 | STRG_REQ_NBR | – | CGSO$NUMBER_MD | – | 7 | STRG_REQ_NBR | – | false | – | – | – | – | false | false/false/false | رقم طلب التخزين | – | رقم طلب التخزين |
| 3 | STRG_REQ_DT | – | CGSO$DATETIME_MD | – | 23 | STRG_REQ_DT | – | false | – | – | – | – | false | false/false/false | تاريخ الطلب | – | تاريخ الطلب |
| 4 | MFST_TYPE | – | CGSO$NUMBER | – | 2 | MFST_TYPE | – | – | CGDV$BA_STRG_REQ_ITEM2_MFST_TY | 1 | – | – | false | false/false/false | نوع مانفست الباخرة | – | نوع مانفست الباخرة - list of values available |
| 5 | MFST_NBR | – | CGSO$NUMBER | – | 7 | MFST_NBR | – | – | – | – | – | – | false | false/false/false | رقم المانفيست | – | رقم المانفيست |
| 6 | MFST_DT | – | CGSO$DATE | – | – | MFST_DT | – | – | – | – | – | – | false | false/false/false | تاريخه | – | تاريخ المانفيست |
| 7 | BL_SEQ | – | CGSO$NUMBER | – | 10 | BL_SEQ | – | – | – | – | – | – | false | false/false/false | مسلسل بوليصة | – | مسلسل البوليصة |
| 8 | BL_ITEM_SEQ | – | CGSO$NUMBER | – | 5 | BL_ITEM_SEQ | – | – | – | – | – | – | false | false/false/false | مسلسل الصنف | – | المسلسل بالبوليصة |
| 9 | STRD_ITEM_SEQ | – | CGSO$CHAR_ARB | Number | 5 | STRD_ITEM_SEQ | – | false | – | – | – | CG$PAGE_1 | – | false/false/· | مسلســـــــــــــــــــل | – | مسلسل الصنف بطلب التخزين |
| 10 | STRD_ITEM_LOV | – | CGSO$LOV_BUT | – | 2 | – | false | – | – | – | – | CG$PAGE_1 | – | – | – | – | – |
| 11 | GDS_DESC | – | CGSO$CHAR_ARB_DO | – | 200 | GDS_DESC | – | false | – | – | – | CG$PAGE_1 | – | ·/·/true | وصف الصنف | – | وصف الصنف |
| 12 | ACTL_QTY | – | CGSO$CHAR_ARB_DO | Number | 18 | ACTL_QTY | – | false | – | – | – | CG$PAGE_1 | – | ·/·/true | كميـــــــــــــة أصلية | – | الكمية الفعلية بعد المعاينة بالمنطقة |
| 13 | PKG_TYPE_CD | – | CGSO$CHAR_ARB_DO | Number | 4 | PKG_TYPE_CD | – | true | – | – | – | CG$PAGE_1 | – | ·/·/true | نـــوع التغليف | – | رمز نوع الطرد |
| 14 | PT_PKG_TYPE_DESC | – | CGSO$CHAR_ARB_DO | – | 60 | – | false | false | – | – | – | CG$PAGE_1 | – | ·/·/true | – | – | مسمي نوع الطرد |
| 15 | ACTL_WGT | – | CGSO$CHAR_ARB_DO | Number | 18 | ACTL_WGT | – | false | – | – | – | CG$PAGE_1 | – | ·/·/true | الوزن الأصلي | – | الوزن الفعلي بعد المعاينة بالمنطقة |
| 16 | PKGS_QTY_BALC | – | CGSO$CHAR_ARB_DO | Number | 18 | PKGS_QTY_BALC | – | true | – | – | – | CG$PAGE_1 | – | ·/true/true | رصيــــــــــــد الكمية | – | رصيد كمية الصنف |
| 17 | PKGS_WGT_BALC | – | CGSO$CHAR_ARB_DO | Number | 18 | PKGS_WGT_BALC | – | true | – | – | – | CG$PAGE_1 | – | ·/true/true | رصيــد الوزن | – | الوزن المتبقي كرصيد |
| 18 | STRD_CNTNR_SEQ | – | CGSO$NUMBER | – | 5 | STRD_CNTNR_SEQ | – | – | – | – | – | – | false | false/false/false | الحاوية | – | مسلسل الحاوية |
| 19 | GDS_TYPE_CD | – | CGSO$NUMBER_MD | – | 3 | GDS_TYPE_CD | – | false | – | – | – | – | false | false/false/false | رمز نوع البضاعة | – | رمز نوع البضاعة |
| 20 | REPKG_REQ_NBR | – | CGSO$NUMBER | – | 7 | REPKG_REQ_NBR | – | – | – | – | – | – | false | false/false/false | رقم طلب اعادة التغليف | BA_REPKG_REQS.REPKG_REQ_NBR | رقم طلب اعادة التغليف |
| 21 | REPKG_REQ_DT | – | CGSO$DATETIME | – | 16 | REPKG_REQ_DT | – | – | – | – | – | – | false | false/false/false | تاريخ الطلب | BA_REPKG_REQS.REPKG_REQ_DT | تاريخ الطلب |

### 4.7 Block `BA_RPKG_RSLTD_ITEMS` (19 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | RPKG_WGT2 | – | CGSO$CHAR_MR | – | – | – | false | – | – | – | – | – | false | false/false/false | – | – | – |
| 2 | RPKG_QTY2 | – | CGSO$CHAR_MR | – | – | – | false | – | – | – | – | – | false | false/false/false | – | – | – |
| 3 | L_PT_PKG_TYPE_STATUS | – | CGSO$NUMBER_MR_MD | – | 2 | – | false | false | – | 1 | – | – | false | false/false/false | الحالة | – | حالة سجل - نشط أو غير نشط |
| 4 | PORT_CD | – | CGSO$NUMBER_MR_MD | – | 4 | PORT_CD | – | false | – | – | – | – | false | false/false/false | جمرك التسجيل | BA_STRG_REQ_ITEM2.PORT_CD | جمرك التسجيل |
| 5 | STRG_REQ_NBR | – | CGSO$NUMBER_MR_MD | – | 7 | STRG_REQ_NBR | – | false | – | – | – | – | false | false/false/false | رقم طلب التخزين | BA_STRG_REQ_ITEM2.STRG_REQ_NBR | رقم طلب التخزين |
| 6 | STRG_REQ_DT | – | CGSO$DATETIME_MR_MD | – | – | STRG_REQ_DT | – | false | – | – | – | – | false | false/false/false | تاريخ الطلب | BA_STRG_REQ_ITEM2.STRG_REQ_DT | تاريخ الطلب |
| 7 | STRD_ITEM_SEQ | – | CGSO$NUMBER_MR_MD | – | 5 | STRD_ITEM_SEQ | – | false | – | – | – | – | false | false/false/false | مسلسل الصنف بطلب التخزين | BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ | مسلسل الصنف بطلب التخزين |
| 8 | RSLTD_ITEM_SEQ | – | CGSO$CHAR_ARB_DO | Number | 5 | RSLTD_ITEM_SEQ | – | false | – | – | – | CG$PAGE_1 | – | ·/·/true | مسلسل | – | مسلسل الصنف المعاد تغليفه |
| 9 | RSLTD_ITEM_DESC | – | CGSO$CHAR_ARB | – | – | RSLTD_ITEM_DESC | – | true | – | – | – | CG$PAGE_1 | – | – | وصف الصنف بعد اعادة التغليف | – | وصف الصنف بعد اعادة التغليف |
| 10 | RPKG_QTY | – | CGSO$CHAR_ARB | Number | 18 | RPKG_QTY | – | true | – | – | – | CG$PAGE_1 | – | – | الكمية الأصلية المعاد تغليفها | – | الكمية الأصلية المعاد تغليفها |
| 11 | RSLTD_QTY | – | CGSO$CHAR_ARB | Number | 18 | RSLTD_QTY | – | true | – | – | – | CG$PAGE_1 | – | – | الكمية الناتجة عن اعادة التغليف | – | الكمية الناتجة عن اعادة التغليف |
| 12 | PKG_TYPE_CD | – | CGSO$CHAR_ARB | Number | 4 | PKG_TYPE_CD | – | true | CGFK$BA_RPKG_RSLTD_ITEMS_PKG_T | – | – | CG$PAGE_1 | – | – | وحدة | – | رمز نوع الطرد  الجديد - list of values available |
| 13 | PKG_TYPE_CD2 | – | CGSO$LOV_BUT_MR | – | – | – | – | – | – | – | – | CG$PAGE_1 | – | – | – | – | – |
| 14 | L_PT_PKG_TYPE_DESC | – | CGSO$CHAR_ARB_DO | – | 60 | – | false | false | – | – | – | CG$PAGE_1 | – | ·/·/true | وصف الوحدة | – | مسمي نوع الطرد |
| 15 | RPKG_WGT | – | CGSO$CHAR_ARB | Number | 18 | RPKG_WGT | – | true | – | – | – | CG$PAGE_1 | – | – | الوزن الأصلي المعاد تغليفه | – | الوزن الأصلي المعاد تغليفه |
| 16 | RSLTD_QTY_BALC | – | CGSO$NUMBER_MR_MD | – | 18 | RSLTD_QTY_BALC | – | false | – | – | – | – | false | false/false/false | رصيد الكمية | – | رصيد لكمية |
| 17 | RSLTD_WGT | – | CGSO$CHAR_ARB | Number | 18 | RSLTD_WGT | – | true | – | – | – | CG$PAGE_1 | – | – | الوزن بعد اعادة التغليف | – | الوزن بعد اعادة التغليف |
| 18 | RSLTD_WGT_BALC | – | CGSO$NUMBER_MR_MD | – | 18 | RSLTD_WGT_BALC | – | false | – | – | – | – | false | false/false/false | رصيد الوزن | – | رصيد الوزن |
| 19 | RPKG_RMRKS | – | CGSO$CHAR_MR | – | 240 | RPKG_RMRKS | – | – | – | – | – | – | false | false/false/false | ملاحظات | – | ملاحظات |


## 5. Relations (master–detail)

**None.** The XML contains 0 `<Relation>` elements. Base-table block(s): `BA_REPKG_REQS`, `BA_STRG_REQ_ITEM2`, `BA_RPKG_RSLTD_ITEMS`; the other 4 are control blocks.

## 6. Triggers


### 6.0 Trigger index

| # | Level | Owner | Trigger | Lines (total / active) | Exec. hierarchy | Source | Program units called |
|---|---|---|---|---|---|---|---|
| 1 | Form | FORM | KEY-EDIT | 21 / 1 | default (Override) | XML | – |
| 2 | Form | FORM | KEY-DUPREC | 10 / 1 | default (Override) | XML | – |
| 3 | Form | FORM | PRE-FORM | 36 / 10 | default (Override) | XML | – |
| 4 | Form | FORM | WHEN-NEW-FORM-INSTANCE | 156 / 22 | default (Override) | XML | CG$WHEN_NEW_FORM_INSTANCE |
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
| 22 | Form | FORM | KEY-EXEQRY | 17 / 4 | default (Override) | XML | – |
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
| 34 | Form | FORM | POST-FORM | 7 / 7 | default (Override) | XML | – |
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
| 211 | Block | BA_REPKG_REQS | ON-ERROR | 98 / 76 | default (Override) | XML | CGTE$CHECK_CONSTRAINT_VIO |
| 212 | Block | BA_REPKG_REQS | POST-QUERY | 46 / 41 | default (Override) | XML | CG$SPSS4200_GLOBALS, CGFK$QRY_BA_REPKG_REQS_REPRQ_B, CGFK$QRY_BA_REPKG_REQS_REPRQ_S |
| 213 | Block | BA_REPKG_REQS | PRE-QUERY | 85 / 75 | default (Override) | XML | CG$SPSS4200_GLOBALS |
| 214 | Block | BA_REPKG_REQS | KEY-DELREC | 32 / 24 | default (Override) | XML | CGRI$CHK_BA_REPKG_REQS |
| 215 | Block | BA_REPKG_REQS | KEY-HELP | 46 / 44 | default (Override) | XML | – |
| 216 | Block | BA_REPKG_REQS | POST-INSERT | 16 / 16 | default (Override) | XML | – |
| 217 | Block | BA_REPKG_REQS | PRE-DELETE | 10 / 10 | default (Override) | XML | – |
| 218 | Block | BA_REPKG_REQS | PRE-INSERT | 42 / 30 | default (Override) | XML | – |
| 219 | Block | BA_REPKG_REQS | PRE-UPDATE | 12 / 12 | default (Override) | XML | – |
| 220 | Block | BA_REPKG_REQS | WHEN-NEW-RECORD-INSTANCE | 42 / 41 | default (Override) | XML | ADJ_FUNS, ENABLE_REPKG_REQ, ENABLE_STRG_REQ, MAKE_ITEMS_REQUIRED, SET_REPKG_ORDER_STATUS |
| 221 | Item | BA_REPKG_REQS.PORT_CD | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 222 | Item | BA_REPKG_REQS.PORT_CD | WHEN-VALIDATE-ITEM | 67 / 60 | default (Override) | XML | CGFK$CHK_BA_REPKG_REQS_REPRQ_B, CGFK$CHK_BA_REPKG_REQS_REPRQ_S, CGUV$CHK_REPRQ_PK |
| 223 | Item | BA_REPKG_REQS.L_SDP_PORT_NAME | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 224 | Item | BA_REPKG_REQS.REQ_STA_CD | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 225 | Item | BA_REPKG_REQS.REPKG_REQ_NBR | KEY-LISTVAL | 37 / 35 | default (Override) | XML | CALL_REPKG_REQ_NBR_LOV |
| 226 | Item | BA_REPKG_REQS.REPKG_REQ_NBR | WHEN-VALIDATE-ITEM | 19 / 11 | default (Override) | XML | – |
| 227 | Item | BA_REPKG_REQS.REPKG_LOV_BUT | WHEN-BUTTON-PRESSED | 6 / 4 | default (Override) | XML | CALL_REPKG_REQ_NBR_LOV |
| 228 | Item | BA_REPKG_REQS.REPKG_REQ_DT | KEY-LISTVAL | 26 / 25 | default (Override) | XML | – |
| 229 | Item | BA_REPKG_REQS.REPKG_REQ_DT | KEY-F4 | 26 / 25 | default (Override) | XML | – |
| 230 | Item | BA_REPKG_REQS.REPKG_REQ_DT | WHEN-VALIDATE-ITEM | 55 / 46 | default (Override) | XML | CGUV$CHK_REPRQ_PK |
| 231 | Item | BA_REPKG_REQS.REPKG_REQ_DT | WHEN-NEW-ITEM-INSTANCE | 22 / 20 | default (Override) | XML | CALL_REPKG_REQ_NBR_LOV |
| 232 | Item | BA_REPKG_REQS.PRESENT_TO_CUSTOMS | WHEN-BUTTON-PRESSED | 17 / 14 | default (Override) | XML | SET_REPKG_ORDER_STATUS |
| 233 | Item | BA_REPKG_REQS.REJECT | WHEN-BUTTON-PRESSED | 6 / 5 | default (Override) | XML | SET_REPKG_ORDER_STATUS |
| 234 | Item | BA_REPKG_REQS.ACCEPT | WHEN-BUTTON-PRESSED | 72 / 67 | default (Override) | XML | SET_REPKG_ORDER_STATUS |
| 235 | Item | BA_REPKG_REQS.CORRECT | WHEN-BUTTON-PRESSED | 13 / 11 | default (Override) | XML | SET_REPKG_ORDER_STATUS |
| 236 | Item | BA_REPKG_REQS.CANCEL_ALL_RSLTD_ITEMS | WHEN-BUTTON-PRESSED | 28 / 26 | default (Override) | XML | – |
| 237 | Item | BA_REPKG_REQS.STRG_REQ_NBR | KEY-LISTVAL | 37 / 35 | default (Override) | XML | CALL_STRG_REQ_NBR_LOV |
| 238 | Item | BA_REPKG_REQS.STRG_REQ_NBR | WHEN-VALIDATE-ITEM | 57 / 49 | default (Override) | XML | CALL_STRG_REQ_NBR_LOV |
| 239 | Item | BA_REPKG_REQS.STRG_LOV_BUT | WHEN-BUTTON-PRESSED | 6 / 4 | default (Override) | XML | CALL_STRG_REQ_NBR_LOV |
| 240 | Item | BA_REPKG_REQS.STRG_REQ_DT | WHEN-VALIDATE-ITEM | 14 / 12 | default (Override) | XML | – |
| 241 | Item | BA_REPKG_REQS.OWNER_NAME | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 242 | Item | BA_REPKG_REQS.GOODS_ORIGIN_CD | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 243 | Item | BA_REPKG_REQS.STRG_DIRECTION_CD | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 244 | Item | BA_REPKG_REQS.REPKG_RMRKS | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 245 | Block | BA_STRG_REQ_ITEM2 | ON-ERROR | 115 / 92 | default (Override) | XML | CGTE$CHECK_CONSTRAINT_VIO |
| 246 | Block | BA_STRG_REQ_ITEM2 | POST-QUERY | 38 / 30 | default (Override) | XML | CG$SPSS4200_GLOBALS, CGFK$QRY_BA_STRG_REQ_ITEM2_SRI |
| 247 | Block | BA_STRG_REQ_ITEM2 | PRE-QUERY | 68 / 58 | default (Override) | XML | CG$SPSS4200_GLOBALS |
| 248 | Block | BA_STRG_REQ_ITEM2 | KEY-HELP | 32 / 30 | default (Override) | XML | – |
| 249 | Block | BA_STRG_REQ_ITEM2 | PRE-UPDATE | 6 / 6 | default (Override) | XML | – |
| 250 | Block | BA_STRG_REQ_ITEM2 | WHEN-NEW-RECORD-INSTANCE | 7 / 7 | default (Override) | XML | ENABLE_STRD_ITEM |
| 251 | Item | BA_STRG_REQ_ITEM2.PORT_CD | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 252 | Item | BA_STRG_REQ_ITEM2.STRG_REQ_NBR | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 253 | Item | BA_STRG_REQ_ITEM2.MFST_TYPE | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 254 | Item | BA_STRG_REQ_ITEM2.MFST_NBR | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 255 | Item | BA_STRG_REQ_ITEM2.BL_SEQ | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 256 | Item | BA_STRG_REQ_ITEM2.BL_ITEM_SEQ | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 257 | Item | BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ | KEY-LISTVAL | 37 / 35 | default (Override) | XML | CALL_STRD_ITEM_LOV |
| 258 | Item | BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ | WHEN-VALIDATE-ITEM | 21 / 19 | default (Override) | XML | – |
| 259 | Item | BA_STRG_REQ_ITEM2.STRD_ITEM_LOV | WHEN-BUTTON-PRESSED | 9 / 7 | default (Override) | XML | CALL_STRD_ITEM_LOV |
| 260 | Item | BA_STRG_REQ_ITEM2.GDS_DESC | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 261 | Item | BA_STRG_REQ_ITEM2.GDS_DESC | WHEN-NEW-ITEM-INSTANCE | 10 / 10 | default (Override) | XML | ENABLE_STRD_ITEM |
| 262 | Item | BA_STRG_REQ_ITEM2.ACTL_QTY | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 263 | Item | BA_STRG_REQ_ITEM2.PKG_TYPE_CD | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 264 | Item | BA_STRG_REQ_ITEM2.PT_PKG_TYPE_DESC | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 265 | Item | BA_STRG_REQ_ITEM2.ACTL_WGT | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 266 | Item | BA_STRG_REQ_ITEM2.PKGS_QTY_BALC | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 267 | Item | BA_STRG_REQ_ITEM2.PKGS_WGT_BALC | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 268 | Item | BA_STRG_REQ_ITEM2.STRD_CNTNR_SEQ | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 269 | Item | BA_STRG_REQ_ITEM2.GDS_TYPE_CD | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 270 | Item | BA_STRG_REQ_ITEM2.REPKG_REQ_NBR | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 271 | Block | BA_RPKG_RSLTD_ITEMS | POST-QUERY | 27 / 22 | default (Override) | XML | CG$SPSS4200_GLOBALS, CGFK$QRY_BA_RPKG_RSLTD_ITEMS_R |
| 272 | Block | BA_RPKG_RSLTD_ITEMS | PRE-QUERY | 55 / 46 | default (Override) | XML | CG$SPSS4200_GLOBALS |
| 273 | Block | BA_RPKG_RSLTD_ITEMS | PRE-INSERT | 22 / 19 | default (Override) | XML | – |
| 274 | Block | BA_RPKG_RSLTD_ITEMS | KEY-DELREC | 58 / 51 | default (Override) | XML | CGRI$CHK_BA_RPKG_RSLTD_ITEMS |
| 275 | Block | BA_RPKG_RSLTD_ITEMS | ON-ERROR | 84 / 62 | default (Override) | XML | CGTE$CHECK_CONSTRAINT_VIO |
| 276 | Block | BA_RPKG_RSLTD_ITEMS | KEY-HELP | 32 / 30 | default (Override) | XML | – |
| 277 | Block | BA_RPKG_RSLTD_ITEMS | KEY-CLRBLK | 9 / 9 | default (Override) | XML | – |
| 278 | Block | BA_RPKG_RSLTD_ITEMS | KEY-CLRREC | 4 / 4 | default (Override) | XML | – |
| 279 | Block | BA_RPKG_RSLTD_ITEMS | WHEN-NEW-BLOCK-INSTANCE | 35 / 33 | default (Override) | XML | – |
| 280 | Block | BA_RPKG_RSLTD_ITEMS | WHEN-NEW-RECORD-INSTANCE | 69 / 69 | default (Override) | XML | – |
| 281 | Block | BA_RPKG_RSLTD_ITEMS | WHEN-REMOVE-RECORD | 13 / 13 | default (Override) | XML | – |
| 282 | Block | BA_RPKG_RSLTD_ITEMS | WHEN-VALIDATE-RECORD | 16 / 16 | default (Override) | XML | – |
| 283 | Item | BA_RPKG_RSLTD_ITEMS.RPKG_WGT2 | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 284 | Item | BA_RPKG_RSLTD_ITEMS.RPKG_QTY2 | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 285 | Item | BA_RPKG_RSLTD_ITEMS.RSLTD_ITEM_SEQ | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 286 | Item | BA_RPKG_RSLTD_ITEMS.RSLTD_ITEM_DESC | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 287 | Item | BA_RPKG_RSLTD_ITEMS.RPKG_QTY | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 288 | Item | BA_RPKG_RSLTD_ITEMS.RPKG_QTY | WHEN-VALIDATE-ITEM | 17 / 13 | default (Override) | XML | – |
| 289 | Item | BA_RPKG_RSLTD_ITEMS.RSLTD_QTY | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 290 | Item | BA_RPKG_RSLTD_ITEMS.PKG_TYPE_CD | KEY-LISTVAL | 64 / 62 | default (Override) | XML | – |
| 291 | Item | BA_RPKG_RSLTD_ITEMS.PKG_TYPE_CD | WHEN-VALIDATE-ITEM | 32 / 28 | default (Override) | XML | CGFK$CHK_BA_RPKG_RSLTD_ITEM2 |
| 292 | Item | BA_RPKG_RSLTD_ITEMS.PKG_TYPE_CD2 | WHEN-BUTTON-PRESSED | 6 / 4 | default (Override) | XML | – |
| 293 | Item | BA_RPKG_RSLTD_ITEMS.L_PT_PKG_TYPE_DESC | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 294 | Item | BA_RPKG_RSLTD_ITEMS.RPKG_WGT | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 295 | Item | BA_RPKG_RSLTD_ITEMS.RPKG_WGT | WHEN-VALIDATE-ITEM | 22 / 16 | default (Override) | XML | – |
| 296 | Item | BA_RPKG_RSLTD_ITEMS.RSLTD_WGT | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 297 | Item | BA_RPKG_RSLTD_ITEMS.RPKG_RMRKS | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |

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
- Lines: 156 total / 22 active (non-blank, non-comment)
- Built-ins: SET_ITEM_PROPERTY, SET_RELATION_PROPERTY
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
 :GLOBAL.Execute_Query_Now := 0;
 :GLOBAL.REPKG_REQ_COUNT := -1;
 :GLOBAL.STRG_REQ_COUNT := -1;
 :GLOBAL.FROM_MASTER_BLOCK := 1;
 :GLOBAL.RSLTD_QUERY_ONLY := 'N';
 :GLOBAL.FROM_EXEC_FUNS := 0;
 SET_ITEM_PROPERTY('BA_REPKG_REQS.REPKG_REQ_NBR',NAVIGABLE,PROPERTY_TRUE);
 SET_RELATION_PROPERTY('CGFK$SRI_REPRQ_FK',PREVENT_MASTERLESS_OPERATION,PROPERTY_FALSE);
 :BA_REPKG_REQS.REPKG_REQ_DT := HIJDATE.CUR_HIJ_DATE;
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

#### FORM · POST-FORM

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 7 total / 7 active (non-blank, non-comment)
- Built-ins: ERASE
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
 ERASE('GLOBAL.REPKG_REQ_COUNT');
 ERASE('GLOBAL.STRG_REQ_COUNT');
 ERASE('GLOBAL.FROM_MASTER_BLOCK');
 ERASE('GLOBAL.RSLTD_QUERY_ONLY');
 ERASE('GLOBAL.FROM_EXEC_FUNS');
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

#### BA_REPKG_REQS · ON-ERROR

- Level: Block · Owner: `BA_REPKG_REQS` · Execution hierarchy: default (Override)
- Lines: 98 total / 76 active (non-blank, non-comment)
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
        IF (constraint_name = 'REPRQ_SDP_FK') THEN
          Des$Form_errors.PUSH('رمز الجمرك غير صحيح', 'E', 'OFG', 0);
        ELSIF (constraint_name = 'REPRQ_BASR_FK') THEN
          Des$Form_errors.PUSH('رقم الطلب غير صحيح', 'E', 'OFG', 0);
        ELSE
          Des$Form_errors.PUSH(server_msg, 'I', 'OFG', 0);
        END IF;
        Des$Form_errors.RAISE_FAILURE;
      END IF;

      /* FK - Child record found */
      IF (server_err = 2292) THEN
        IF (err_code = 40510) THEN
          IF (constraint_name = 'SRI_REPRQ_FK') THEN
            Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists', 'BA_REPKG_REQS','BA_STRG_REQ_ITEMS' ), 'E', 'OFG', 5);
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

#### BA_REPKG_REQS · POST-QUERY

- Level: Block · Owner: `BA_REPKG_REQS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 46 total / 41 active (non-blank, non-comment)
- Built-ins: NAME_IN, SET_BLOCK_PROPERTY, SET_RECORD_PROPERTY
- Program units (form): CG$SPSS4200_GLOBALS, CGFK$QRY_BA_REPKG_REQS_REPRQ_B, CGFK$QRY_BA_REPKG_REQS_REPRQ_S
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE

```plsql
/* CGFK$QRY_LOOKUP_DATA */
/* Query lookup data for the foreign key(s) */
BEGIN
  IF (name_in('BA_REPKG_REQS.PORT_CD') IS NOT NULL) THEN
    BEGIN
      CGFK$QRY_BA_REPKG_REQS_REPRQ_S(
        :BA_REPKG_REQS.L_SDP_PORT_NAME    /* MOD: Value in Item :BA_REPKG_REQS.L_SDP_PORT_NAME.                                                                                                                                               */
       ,:BA_REPKG_REQS.PORT_CD        );  /* IN : Value in Item :BA_REPKG_REQS.PORT_CD.                                                                                                                                                       */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('رمز الجمرك غير صحيح', 'E', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
    SET_RECORD_PROPERTY(:SYSTEM.TRIGGER_RECORD, 'BA_REPKG_REQS', STATUS ,                 QUERY_STATUS);
  END IF;
  IF (name_in('BA_REPKG_REQS.PORT_CD') IS NOT NULL OR name_in('BA_REPKG_REQS.STRG_REQ_NBR') IS NOT NULL OR name_in('BA_REPKG_REQS.STRG_REQ_DT') IS NOT NULL) THEN
    BEGIN
      CGFK$QRY_BA_REPKG_REQS_REPRQ_B(
        :BA_REPKG_REQS.STRG_DIRECTION_CD    /* MOD: Value in Item :BA_REPKG_REQS.STRG_DIRECTION_CD.                                                                                                                                           */
       ,:BA_REPKG_REQS.GOODS_ORIGIN_CD      /* MOD: Value in Item :BA_REPKG_REQS.GOODS_ORIGIN_CD.                                                                                                                                             */
       ,:BA_REPKG_REQS.OWNER_NAME           /* MOD: Value in Item :BA_REPKG_REQS.OWNER_NAME.                                                                                                                                                  */
       ,:BA_REPKG_REQS.PORT_CD              /* IN : Value in Item :BA_REPKG_REQS.PORT_CD.                                                                                                                                                     */
       ,:BA_REPKG_REQS.STRG_REQ_DT          /* IN : Value in Item :BA_REPKG_REQS.STRG_REQ_DT.                                                                                                                                                 */
       ,:BA_REPKG_REQS.STRG_REQ_NBR     );  /* IN : Value in Item :BA_REPKG_REQS.STRG_REQ_NBR.                                                                                                                                                */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('رقم الطلب غير صحيح', 'E', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
    SET_RECORD_PROPERTY(:SYSTEM.TRIGGER_RECORD, 'BA_REPKG_REQS', STATUS ,                 QUERY_STATUS);
  ELSE
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(78, '<p1> must be entered', 'رمــــــــــــز الجمرك,طلــــــــــب التخزين' ), 'E', 'OFG', 78);
      Des$Form_errors.RAISE_FAILURE;
  END IF;
END;

/* CGFK$RESET_BLOCK_WHERE_CLAUSE */
/* Resets block where clause */
BEGIN
  IF (CG$SPSS4200_GLOBALS.BA_REPKG_REQS_WHERE <> 'first_time') THEN
    set_block_property('BA_REPKG_REQS', DEFAULT_WHERE, CG$SPSS4200_GLOBALS.BA_REPKG_REQS_WHERE);
    CG$SPSS4200_GLOBALS.BA_REPKG_REQS_WHERE := 'first_time';
  END IF;
END;
```

#### BA_REPKG_REQS · PRE-QUERY

- Level: Block · Owner: `BA_REPKG_REQS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 85 total / 75 active (non-blank, non-comment)
- Built-ins: ERASE, FIND_BLOCK, GET_BLOCK_PROPERTY, NAME_IN, SET_BLOCK_PROPERTY
- Program units (form): CG$SPSS4200_GLOBALS
- Library / DB package calls: CG$SPSS4200_GLOBALS.BA_REPKG_REQS_WHERE, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE

```plsql
BEGIN
 IF :GLOBAL.EXECUTE_QUERY_NOW = 1 THEN
  :GLOBAL.EXECUTE_QUERY_NOW := 0;
  :BA_REPKG_REQS.PORT_CD := :GLOBAL.PORT_CD;
  :BA_REPKG_REQS.REPKG_REQ_NBR := :GLOBAL.REPKG_REQ_NBR;
  :BA_REPKG_REQS.REPKG_REQ_DT := :GLOBAL.REPKG_REQ_DT;
  ERASE('GLOBAL.PORT_CD');
  ERASE('GLOBAL.REPKG_REQ_NBR');
  ERASE('GLOBAL.REPKG_REQ_DT');
 END IF;
END;
/* CGFK$DEFAULT_WHERE */
/* Add restrictive query on FK items if value(s) entered in non-table items    */
/* and/or if there are items which may contain nulls as valid values.  Code to */
/* restrict the query is added to the default where clause of the block.       */
BEGIN
  DECLARE
    block_id   Block := find_block('BA_REPKG_REQS');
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
    IF ( CG$SPSS4200_GLOBALS.BA_REPKG_REQS_WHERE = 'first_time') THEN
      CG$SPSS4200_GLOBALS.BA_REPKG_REQS_WHERE := get_block_property(block_id, DEFAULT_WHERE);
    END IF;
    def_where := CG$SPSS4200_GLOBALS.BA_REPKG_REQS_WHERE;

    sub_where := NULL;
    r_string := NAME_IN('BA_REPKG_REQS.L_SDP_PORT_NAME');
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

    sub_where := NULL;
    r_string := NAME_IN('BA_REPKG_REQS.GOODS_ORIGIN_CD');
    IF (r_string IS NOT NULL) THEN
      BEGIN
        IF substr(r_string, 1,1) IN ('<','>','=') THEN
          sub_where := add_and( sub_where ) || '(GOODS_ORIGIN_CD '|| r_string || ')';
        ELSIF substr(r_string, 1,1) ='#' THEN
          sub_where := add_and( sub_where ) || '(GOODS_ORIGIN_CD '|| substr(r_string,2) || ')';
        ELSIF instr(r_string, '%') <> 0 THEN
          sub_where := add_and( sub_where ) || '(to_char(GOODS_ORIGIN_CD) LIKE '''|| r_string || ''')';
        ELSE
          sub_where := add_and( sub_where ) || '(GOODS_ORIGIN_CD ='|| r_string || ')';
        END IF;
      END;
    END IF;
    IF (sub_where IS NOT NULL) THEN
      def_where := add_and( def_where ) || '((STRG_REQ_NBR, STRG_REQ_DT, PORT_CD) IN '||'(SELECT STRG_REQ_NBR, STRG_REQ_DT, PORT_CD '||'FROM BA_STRG_REQS WHERE '|| sub_where || '))';
    END IF;

    set_block_property(block_id, DEFAULT_WHERE, def_where);

  EXCEPTION
    WHEN VALUE_ERROR THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(33, 'Query criteria too complex - simplify and re-query'), 'E', 'OFG', 33);
      Des$Form_errors.RAISE_FAILURE;
  END;
END;
```

#### BA_REPKG_REQS · KEY-DELREC

- Level: Block · Owner: `BA_REPKG_REQS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 32 total / 24 active (non-blank, non-comment)
- Built-ins: DELETE_RECORD, COMMIT (DB)
- Program units (form): CGRI$CHK_BA_REPKG_REQS
- Library / DB package calls: CG$CHK_PACKAGE_FAILURE, CGTE$OTHER_EXCEPTIONS

```plsql
/* CGRI$CHECK_ON_DELETE */
/* This checks that the user is allowed to delete the current row, */
/* prior to removing it,  according to any referential integrity   */
/* rules held in the database design.                              */
BEGIN
  BEGIN
    CGRI$CHK_BA_REPKG_REQS(
      TRUE                            /* IN : Check FKs validated in BOTH (client/server)?                                                                                                                                                    */
     ,:BA_REPKG_REQS.REPKG_REQ_NBR    /* IN : Item value                                                                                                                                                                                      */
     ,:BA_REPKG_REQS.REPKG_REQ_DT     /* IN : Item value                                                                                                                                                                                      */
     ,:BA_REPKG_REQS.PORT_CD      );  /* IN : Item value                                                                                                                                                                                      */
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

BEGIN
 COMMIT;
END;
```

#### BA_REPKG_REQS · KEY-HELP

- Level: Block · Owner: `BA_REPKG_REQS` · Execution hierarchy: default (Override) · Fire in query: true
- Lines: 46 total / 44 active (non-blank, non-comment)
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
END;
```

#### BA_REPKG_REQS · POST-INSERT

- Level: Block · Owner: `BA_REPKG_REQS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 16 total / 16 active (non-blank, non-comment)
- Built-ins: SET_ITEM_PROPERTY
- Program units (form): –
- Library / DB package calls: INTRFACE.MAKE_FIELD_ENTRABLE, TMPLT.ENABLE_FUN, TMPLT.ENB_DIS_FUN_BUT

```plsql
BEGIN
 intrface.Make_Field_Entrable('BA_REPKG_REQS.REPKG_REQ_NBR',FALSE);
 intrface.Make_Field_Entrable('BA_REPKG_REQS.REPKG_REQ_DT',FALSE);
 SET_ITEM_PROPERTY('BA_REPKG_REQS.REPKG_LOV_BUT',ENABLED,PROPERTY_FALSE);
 intrface.Make_Field_Entrable('BA_REPKG_REQS.STRG_REQ_NBR',FALSE);
 SET_ITEM_PROPERTY('BA_REPKG_REQS.STRG_LOV_BUT',ENABLED,PROPERTY_FALSE);
 TMPLT.ENABLE_FUN('OPEN_OUT_ITEMS');
 TMPLT.ENABLE_FUN('OPEN_IN_ITEMS');
 TMPLT.ENABLE_FUN('TRNFR2REVIEW');
 TMPLT.ENABLE_FUN('DEL_ALL');
 TMPLT.ENB_DIS_FUN_BUT;
 IF :BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ IS NOT NULL THEN
  :BA_STRG_REQ_ITEM2.REPKG_REQ_NBR := :BA_REPKG_REQS.REPKG_REQ_NBR;
  :BA_STRG_REQ_ITEM2.REPKG_REQ_DT := :BA_REPKG_REQS.REPKG_REQ_DT;
 END IF;
END;
```

#### BA_REPKG_REQS · PRE-DELETE

- Level: Block · Owner: `BA_REPKG_REQS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 10 total / 10 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: ACTIVITY.ADD_ACTIVITY

```plsql
DECLARE
 ACTV_RET BOOLEAN;
 PKEY VARCHAR2(200);
BEGIN
 PKEY := :BA_REPKG_REQS.PORT_CD || '!' || :BA_REPKG_REQS.REPKG_REQ_NBR || '!' || :BA_REPKG_REQS.REPKG_REQ_DT;
 ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,10,3,PKEY);
 IF ACTV_RET = FALSE THEN
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
END;
```

#### BA_REPKG_REQS · PRE-INSERT

- Level: Block · Owner: `BA_REPKG_REQS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 42 total / 30 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: ACTIVITY.ADD_ACTIVITY, HIJDATE.CUR_HIJ_DATE, REVENUE.GET_FISCAL_YEAR_START, STR.DISPALERT

```plsql
DECLARE
	ACTV_RET BOOLEAN;
	PKEY VARCHAR2(200);
	--
	TODAY  DATE;
	REQ_YEAR_DT DATE;
	ERROR_MSG VARCHAR2(1000);
BEGIN


/*
 SELECT   SEA_BA_REPKG_REQ.NEXTVAL INTO :BA_REPKG_REQS.REPKG_REQ_NBR FROM DUAL;
*/
	-- BY HAMDY
	TODAY := HIJDATE.Cur_Hij_Date;
	REQ_YEAR_DT := REVENUE.GET_FISCAL_YEAR_START(TODAY,ERROR_MSG);
	IF REQ_YEAR_DT IS NULL THEN
		IF ERROR_MSG IS NULL THEN
			ERROR_MSG := 'خطأ في احتساب بداية السنة المالية';
		END IF;
		STR.DISPALERT(ERROR_MSG,'ERROR');
		RAISE FORM_TRIGGER_FAILURE;
	END IF;

	SELECT NVL(MAX(REPKG_REQ_NBR),0)+1
	INTO :BA_REPKG_REQS.REPKG_REQ_NBR
	FROM BA_REPKG_REQS
	WHERE PORT_CD = :PARAMETER.P_CURR_PORT_CD
	AND	TO_CHAR(REPKG_REQ_DT, 'YYYY-MM-MI') >= TO_CHAR(REQ_YEAR_DT, 'YYYY-MM-MI');

	--

 	PKEY := :BA_REPKG_REQS.PORT_CD || '!' || :BA_REPKG_REQS.REPKG_REQ_NBR || '!' || :BA_REPKG_REQS.REPKG_REQ_DT;
 	ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,10,1,PKEY);
 	IF ACTV_RET = FALSE THEN
		RAISE FORM_TRIGGER_FAILURE;
	 END IF;

EXCEPTION
	WHEN NO_DATA_FOUND THEN
		:BA_REPKG_REQS.REPKG_REQ_NBR := 1;
END;
```

#### BA_REPKG_REQS · PRE-UPDATE

- Level: Block · Owner: `BA_REPKG_REQS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 12 total / 12 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: ACTIVITY.ADD_ACTIVITY

```plsql
DECLARE
 ACTV_RET BOOLEAN;
 PKEY VARCHAR2(200);
BEGIN
 IF :GLOBAL.FROM_EXEC_FUNS = 0 THEN
  PKEY := :BA_REPKG_REQS.PORT_CD || '!' || :BA_REPKG_REQS.REPKG_REQ_NBR || '!' || :BA_REPKG_REQS.REPKG_REQ_DT;
  ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,10,2,PKEY);
  IF ACTV_RET = FALSE THEN
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
 END IF;
END;
```

#### BA_REPKG_REQS · WHEN-NEW-RECORD-INSTANCE

- Level: Block · Owner: `BA_REPKG_REQS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 42 total / 41 active (non-blank, non-comment)
- Built-ins: GO_ITEM
- Program units (form): ADJ_FUNS, ENABLE_REPKG_REQ, ENABLE_STRG_REQ, MAKE_ITEMS_REQUIRED, SET_REPKG_ORDER_STATUS
- Library / DB package calls: INTRFACE.MAKE_BLOCK_FULL_OPERATION, INTRFACE.MAKE_FIELD_ENTRABLE

```plsql
DECLARE
 OUT_COUNT NUMBER;
BEGIN
 MAKE_ITEMS_REQUIRED(FALSE);
 IF :PARAMETER.P_CURR_PORT_CD IS NULL OR :PARAMETER.P_CURR_PORT_CD = '99' THEN
  intrface.Make_Field_Entrable('BA_REPKG_REQS.PORT_CD',TRUE);
  GO_ITEM('BA_REPKG_REQS.PORT_CD');
 ELSE
  IF :BA_REPKG_REQS.PORT_CD IS NULL THEN
   :BA_REPKG_REQS.PORT_CD := :PARAMETER.P_CURR_PORT_CD;
   SELECT PORT_NAME INTO :BA_REPKG_REQS.L_SDP_PORT_NAME FROM SD_PORTS
   WHERE PORT_CD = :BA_REPKG_REQS.PORT_CD;
  END IF;
  GO_ITEM('BA_REPKG_REQS.REPKG_REQ_NBR');
  intrface.Make_Field_Entrable('BA_REPKG_REQS.PORT_CD',FALSE);
 END IF;
 SELECT COUNT(*) INTO OUT_COUNT FROM BA_OUT_ITEMS,BA_STRG_REQ_ITEMS
 WHERE BA_OUT_ITEMS.PORT_CD = BA_STRG_REQ_ITEMS.PORT_CD AND
       BA_OUT_ITEMS.STRG_REQ_NBR = BA_STRG_REQ_ITEMS.STRG_REQ_NBR AND
       BA_OUT_ITEMS.STRG_REQ_DT = BA_STRG_REQ_ITEMS.STRG_REQ_DT AND
       BA_OUT_ITEMS.STRD_ITEM_SEQ = BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ AND
       BA_STRG_REQ_ITEMS.PORT_CD = :BA_REPKG_REQS.PORT_CD AND
       BA_STRG_REQ_ITEMS.REPKG_REQ_NBR = :BA_REPKG_REQS.REPKG_REQ_NBR AND
       BA_STRG_REQ_ITEMS.REPKG_REQ_DT = :BA_REPKG_REQS.REPKG_REQ_DT;
 IF OUT_COUNT > 0 THEN
  INTRFACE.MAKE_BLOCK_FULL_OPERATION('BA_REPKG_REQS',TRUE,TRUE,FALSE);
 END IF;
 IF :SYSTEM.RECORD_STATUS IN ('NEW','INSERT') THEN
  ENABLE_STRG_REQ(TRUE);
  ENABLE_REPKG_REQ(TRUE);
  GO_ITEM('BA_REPKG_REQS.REPKG_REQ_NBR');
 ELSE
  ENABLE_REPKG_REQ(FALSE);
  ENABLE_STRG_REQ(FALSE);
 END IF;
 --SHOW_BUTTONS;
 ADJ_FUNS;
 SET_REPKG_ORDER_STATUS;
 MAKE_ITEMS_REQUIRED(TRUE);
EXCEPTION
 WHEN NO_DATA_FOUND THEN NULL;
END;
```

#### BA_STRG_REQ_ITEM2 · ON-ERROR

- Level: Block · Owner: `BA_STRG_REQ_ITEM2` · Execution hierarchy: default (Override)
- Lines: 115 total / 92 active (non-blank, non-comment)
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
          Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(13, 'This <p1> does not exist', 'تاريخه,نوع مانفست الباخرة,مسلسل الصنف,مسلسل بوليص' ), 'E', 'OFG', 13);
        ELSIF (constraint_name = 'SRI_TS_FK') THEN
          Des$Form_errors.PUSH('مسلسل ارسالية منقولة غير صحيح', 'E', 'OFG', 0);
        ELSIF (constraint_name = 'SRI_SGT_FK') THEN
          Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(13, 'This <p1> does not exist', 'رمز نوع البضاعة' ), 'E', 'OFG', 13);
        ELSIF (constraint_name = 'SRI_REPRQ_FK') THEN
          Des$Form_errors.PUSH('رقم الطلب غير صحيح', 'E', 'OFG', 0);
        ELSIF (constraint_name = 'SRI_PT_FK') THEN
          Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(13, 'This <p1> does not exist', 'Pkg Type Desc' ), 'E', 'OFG', 13);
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
        IF (err_code = 40509) THEN
          Des$Form_errors.PUSH(server_msg, 'I', 'OFG', 0);
        END IF;
        Des$Form_errors.RAISE_FAILURE;
      END IF;
    END IF;

    IF (err_type = 'FRM' AND
        err_code IN (41105, 41106) ) THEN
      IF (err_code = 41105) THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(35, 'Query of <p1> must be in context of <p2>', 'أصناف طلب تخز','طلبات اعادة التغليف بالايداع' ), 'E', 'OFG', 35);
      Des$Form_errors.RAISE_FAILURE;
    ELSIF (err_code = 41106) THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(36, 'Insert of <p1> must be in context of <p2>', 'أصناف طلب تخ','طلبات اعادة التغليف بالايداع' ), 'E', 'OFG', 36);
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

#### BA_STRG_REQ_ITEM2 · POST-QUERY

- Level: Block · Owner: `BA_STRG_REQ_ITEM2` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 38 total / 30 active (non-blank, non-comment)
- Built-ins: NAME_IN, SET_BLOCK_PROPERTY, SET_RECORD_PROPERTY, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CG$SPSS4200_GLOBALS, CGFK$QRY_BA_STRG_REQ_ITEM2_SRI
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, STR.DISPARBMSG

```plsql
/* CGFK$QRY_LOOKUP_DATA */
/* Query lookup data for the foreign key(s) */
BEGIN
  IF (name_in('BA_STRG_REQ_ITEM2.PKG_TYPE_CD') IS NOT NULL) THEN
    BEGIN
      CGFK$QRY_BA_STRG_REQ_ITEM2_SRI(
        :BA_STRG_REQ_ITEM2.PT_PKG_TYPE_DESC    /* MOD: Value in Item :BA_STRG_REQ_ITEM2.PT_PKG_TYPE_DESC.                                                                                                                                     */
       ,:BA_STRG_REQ_ITEM2.PKG_TYPE_CD     );  /* IN : Value in Item :BA_STRG_REQ_ITEM2.PKG_TYPE_CD.                                                                                                                                          */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(13, 'This <p1> does not exist', 'Pkg Type Desc' ), 'E', 'OFG', 13);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
    SET_RECORD_PROPERTY(:SYSTEM.TRIGGER_RECORD, 'BA_STRG_REQ_ITEM2', STATUS ,                 QUERY_STATUS);
  END IF;
END;

/* CGFK$RESET_BLOCK_WHERE_CLAUSE */
/* Resets block where clause */
BEGIN
  IF (CG$SPSS4200_GLOBALS.BA_STRG_REQ_ITEM2_WHERE <> 'first_time') THEN
    set_block_property('BA_STRG_REQ_ITEM2', DEFAULT_WHERE, CG$SPSS4200_GLOBALS.BA_STRG_REQ_ITEM2_WHERE);
    CG$SPSS4200_GLOBALS.BA_STRG_REQ_ITEM2_WHERE := 'first_time';
  END IF;
END;

BEGIN
 IF :BA_STRG_REQ_ITEM2.REPKG_REQ_NBR IS NULL THEN
  :BA_STRG_REQ_ITEM2.REPKG_REQ_NBR := :BA_REPKG_REQS.REPKG_REQ_NBR;
  :BA_STRG_REQ_ITEM2.REPKG_REQ_DT := :BA_REPKG_REQS.REPKG_REQ_DT;
 ELSIF :BA_STRG_REQ_ITEM2.REPKG_REQ_NBR <> :BA_REPKG_REQS.REPKG_REQ_NBR OR :BA_STRG_REQ_ITEM2.REPKG_REQ_DT <> :BA_REPKG_REQS.REPKG_REQ_DT THEN
  --MESSAGE('هذا الصنف تم اختياره فى طلب إعادة تغليف آخر');
  --MESSAGE('هذا الصنف تم اختياره فى طلب إعادة تغليف آخر');
  STR.DISPARBMSG(18,340,'ERROR');
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
END;
```

#### BA_STRG_REQ_ITEM2 · PRE-QUERY

- Level: Block · Owner: `BA_STRG_REQ_ITEM2` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 68 total / 58 active (non-blank, non-comment)
- Built-ins: FIND_BLOCK, GET_BLOCK_PROPERTY, NAME_IN, SET_BLOCK_PROPERTY
- Program units (form): CG$SPSS4200_GLOBALS
- Library / DB package calls: CG$SPSS4200_GLOBALS.BA_STRG_REQ_ITEM2_WHERE, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE

```plsql
BEGIN
 IF :GLOBAL.FROM_MASTER_BLOCK = 0 THEN
  :BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ := :GLOBAL.STRD_ITEM_SEQ;
  :BA_STRG_REQ_ITEM2.PORT_CD := :GLOBAL.PORT_CD;
  :BA_STRG_REQ_ITEM2.STRG_REQ_NBR := :GLOBAL.STRG_REQ_NBR;
  :BA_STRG_REQ_ITEM2.STRG_REQ_DT := :GLOBAL.STRG_REQ_DT;
  :BA_STRG_REQ_ITEM2.REPKG_REQ_NBR := NULL;
  :BA_STRG_REQ_ITEM2.REPKG_REQ_DT := NULL;
 ELSE
  --RAISE FORM_TRIGGER_FAILURE;
  NULL;
 END IF;
END;
/* CGFK$DEFAULT_WHERE */
/* Add restrictive query on FK items if value(s) entered in non-table items    */
/* and/or if there are items which may contain nulls as valid values.  Code to */
/* restrict the query is added to the default where clause of the block.       */
BEGIN
  DECLARE
    block_id   Block := find_block('BA_STRG_REQ_ITEM2');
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
    IF ( CG$SPSS4200_GLOBALS.BA_STRG_REQ_ITEM2_WHERE = 'first_time') THEN
      CG$SPSS4200_GLOBALS.BA_STRG_REQ_ITEM2_WHERE := get_block_property(block_id, DEFAULT_WHERE);
    END IF;
    def_where := CG$SPSS4200_GLOBALS.BA_STRG_REQ_ITEM2_WHERE;

    sub_where := NULL;
    r_string := NAME_IN('BA_STRG_REQ_ITEM2.PT_PKG_TYPE_DESC');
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

#### BA_STRG_REQ_ITEM2 · KEY-HELP

- Level: Block · Owner: `BA_STRG_REQ_ITEM2` · Execution hierarchy: default (Override) · Fire in query: true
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

#### BA_STRG_REQ_ITEM2 · PRE-UPDATE

- Level: Block · Owner: `BA_STRG_REQ_ITEM2` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 6 total / 6 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
 IF :BA_RPKG_RSLTD_ITEMS.RPKG_QTY IS NULL THEN
  :BA_STRG_REQ_ITEM2.REPKG_REQ_NBR := NULL;
  :BA_STRG_REQ_ITEM2.REPKG_REQ_DT := NULL;
 END IF;
END;
```

#### BA_STRG_REQ_ITEM2 · WHEN-NEW-RECORD-INSTANCE

- Level: Block · Owner: `BA_STRG_REQ_ITEM2` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 7 total / 7 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): ENABLE_STRD_ITEM
- Library / DB package calls: –

```plsql
BEGIN
 IF :SYSTEM.RECORD_STATUS IN ('NEW','INSERT') THEN
  ENABLE_STRD_ITEM(TRUE);
 ELSE
  ENABLE_STRD_ITEM(FALSE);
 END IF;
END;
```

#### BA_RPKG_RSLTD_ITEMS · POST-QUERY

- Level: Block · Owner: `BA_RPKG_RSLTD_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 27 total / 22 active (non-blank, non-comment)
- Built-ins: NAME_IN, SET_BLOCK_PROPERTY, SET_RECORD_PROPERTY
- Program units (form): CG$SPSS4200_GLOBALS, CGFK$QRY_BA_RPKG_RSLTD_ITEMS_R
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.PUSH

```plsql
/* CGFK$QRY_LOOKUP_DATA */
/* Query lookup data for the foreign key(s) */
BEGIN
  IF (name_in('BA_RPKG_RSLTD_ITEMS.PKG_TYPE_CD') IS NOT NULL) THEN
    BEGIN
      CGFK$QRY_BA_RPKG_RSLTD_ITEMS_R(
        :BA_RPKG_RSLTD_ITEMS.L_PT_PKG_TYPE_DESC      /* MOD: Value in Item :BA_RPKG_RSLTD_ITEMS.L_PT_PKG_TYPE_DESC.                                                                                                                           */
       ,:BA_RPKG_RSLTD_ITEMS.L_PT_PKG_TYPE_STATUS    /* MOD: Value in Item :BA_RPKG_RSLTD_ITEMS.L_PT_PKG_TYPE_STATUS.                                                                                                                         */
       ,:BA_RPKG_RSLTD_ITEMS.PKG_TYPE_CD         );  /* IN : Value in Item :BA_RPKG_RSLTD_ITEMS.PKG_TYPE_CD.                                                                                                                                  */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('رمز غير صحيح', 'E', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
    SET_RECORD_PROPERTY(:SYSTEM.TRIGGER_RECORD, 'BA_RPKG_RSLTD_ITEMS', STATUS ,                 QUERY_STATUS);
  END IF;
END;

/* CGFK$RESET_BLOCK_WHERE_CLAUSE */
/* Resets block where clause */
BEGIN
  IF (CG$SPSS4200_GLOBALS.BA_RPKG_RSLTD_ITEMS_WHERE <> 'first_time') THEN
    set_block_property('BA_RPKG_RSLTD_ITEMS', DEFAULT_WHERE, CG$SPSS4200_GLOBALS.BA_RPKG_RSLTD_ITEMS_WHERE);
    CG$SPSS4200_GLOBALS.BA_RPKG_RSLTD_ITEMS_WHERE := 'first_time';
  END IF;
END;
```

#### BA_RPKG_RSLTD_ITEMS · PRE-QUERY

- Level: Block · Owner: `BA_RPKG_RSLTD_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 55 total / 46 active (non-blank, non-comment)
- Built-ins: FIND_BLOCK, GET_BLOCK_PROPERTY, NAME_IN, SET_BLOCK_PROPERTY
- Program units (form): CG$SPSS4200_GLOBALS
- Library / DB package calls: CG$SPSS4200_GLOBALS.BA_RPKG_RSLTD_ITEMS_WHERE, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE

```plsql
/* CGFK$DEFAULT_WHERE */
/* Add restrictive query on FK items if value(s) entered in non-table items    */
/* and/or if there are items which may contain nulls as valid values.  Code to */
/* restrict the query is added to the default where clause of the block.       */
BEGIN
  DECLARE
    block_id   Block := find_block('BA_RPKG_RSLTD_ITEMS');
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
    IF ( CG$SPSS4200_GLOBALS.BA_RPKG_RSLTD_ITEMS_WHERE = 'first_time') THEN
      CG$SPSS4200_GLOBALS.BA_RPKG_RSLTD_ITEMS_WHERE := get_block_property(block_id, DEFAULT_WHERE);
    END IF;
    def_where := CG$SPSS4200_GLOBALS.BA_RPKG_RSLTD_ITEMS_WHERE;

    sub_where := NULL;
    r_string := NAME_IN('BA_RPKG_RSLTD_ITEMS.L_PT_PKG_TYPE_DESC');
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

#### BA_RPKG_RSLTD_ITEMS · PRE-INSERT

- Level: Block · Owner: `BA_RPKG_RSLTD_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 22 total / 19 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGSP$DERIVE_SEQ_MODIFIED */
/* Derive the next sequence within parent, by performing query on base table */
BEGIN
NULL;
END;

DECLARE
 RSLTD_ITEM_COUNT NUMBER;
BEGIN
 SELECT COUNT(*) INTO RSLTD_ITEM_COUNT FROM BA_RPKG_RSLTD_ITEMS
 WHERE PORT_CD = :BA_REPKG_REQS.PORT_CD AND STRD_ITEM_SEQ = :BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ
 AND STRG_REQ_NBR = :BA_REPKG_REQS.STRG_REQ_NBR AND STRG_REQ_DT = :BA_REPKG_REQS.STRG_REQ_DT;
 IF RSLTD_ITEM_COUNT = 0 THEN
  :BA_RPKG_RSLTD_ITEMS.RSLTD_ITEM_SEQ := 1;
 ELSE
  SELECT MAX(RSLTD_ITEM_SEQ) + 1 INTO :BA_RPKG_RSLTD_ITEMS.RSLTD_ITEM_SEQ FROM BA_RPKG_RSLTD_ITEMS
  WHERE PORT_CD = :BA_REPKG_REQS.PORT_CD AND STRD_ITEM_SEQ = :BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ
  AND STRG_REQ_NBR = :BA_REPKG_REQS.STRG_REQ_NBR AND STRG_REQ_DT = :BA_REPKG_REQS.STRG_REQ_DT;
 END IF;
 :BA_RPKG_RSLTD_ITEMS.RSLTD_QTY_BALC := :BA_RPKG_RSLTD_ITEMS.RSLTD_QTY;
 :BA_RPKG_RSLTD_ITEMS.RSLTD_WGT_BALC := :BA_RPKG_RSLTD_ITEMS.RSLTD_WGT;
END;
```

#### BA_RPKG_RSLTD_ITEMS · KEY-DELREC

- Level: Block · Owner: `BA_RPKG_RSLTD_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 58 total / 51 active (non-blank, non-comment)
- Built-ins: COMMIT_FORM, DELETE_RECORD, EXECUTE_QUERY, GO_BLOCK, COMMIT (DB)
- Program units (form): CGRI$CHK_BA_RPKG_RSLTD_ITEMS
- Library / DB package calls: CG$CHK_PACKAGE_FAILURE, CGTE$OTHER_EXCEPTIONS

```plsql
DECLARE
 MESSAGE_LEVEL NUMBER := :SYSTEM.MESSAGE_LEVEL;
BEGIN
 DELETE_RECORD;
 GO_BLOCK('BA_STRG_REQ_ITEM2');
 COMMIT_FORM;
 UPDATE BA_STRG_REQ_ITEMS SET REPKG_REQ_NBR = NULL,REPKG_REQ_DT = NULL
 WHERE BA_STRG_REQ_ITEMS.PORT_CD = :BA_STRG_REQ_ITEM2.PORT_CD
 AND BA_STRG_REQ_ITEMS.STRG_REQ_NBR = :BA_STRG_REQ_ITEM2.STRG_REQ_NBR
 AND BA_STRG_REQ_ITEMS.STRG_REQ_DT = :BA_STRG_REQ_ITEM2.STRG_REQ_DT
 AND BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ = :BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ
 AND NOT EXISTS
 (SELECT 1 FROM BA_RPKG_RSLTD_ITEMS
  WHERE BA_RPKG_RSLTD_ITEMS.PORT_CD = :BA_STRG_REQ_ITEM2.PORT_CD
  AND BA_RPKG_RSLTD_ITEMS.STRG_REQ_NBR = :BA_STRG_REQ_ITEM2.STRG_REQ_NBR
  AND BA_RPKG_RSLTD_ITEMS.STRG_REQ_DT = :BA_STRG_REQ_ITEM2.STRG_REQ_DT
  AND BA_RPKG_RSLTD_ITEMS.STRD_ITEM_SEQ = :BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ);
 :SYSTEM.MESSAGE_LEVEL := 25;
 COMMIT;
 :GLOBAL.FROM_MASTER_BLOCK := 0;
 :GLOBAL.STRD_ITEM_SEQ := :BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ;
 :GLOBAL.PORT_CD := :BA_STRG_REQ_ITEM2.PORT_CD;
 :GLOBAL.STRG_REQ_NBR := :BA_STRG_REQ_ITEM2.STRG_REQ_NBR;
 :GLOBAL.STRG_REQ_DT := :BA_STRG_REQ_ITEM2.STRG_REQ_DT;
 GO_BLOCK('BA_STRG_REQ_ITEM2');
 EXECUTE_QUERY;
 :SYSTEM.MESSAGE_LEVEL := MESSAGE_LEVEL;
END;
/* CGRI$CHECK_ON_DELETE */
/* This checks that the user is allowed to delete the current row, */
/* prior to removing it,  according to any referential integrity   */
/* rules held in the database design.                              */
BEGIN
  BEGIN
    CGRI$CHK_BA_RPKG_RSLTD_ITEMS(
      TRUE                                   /* IN : Check FKs validated in BOTH (client/server)?                                                                                                                                             */
     ,:BA_RPKG_RSLTD_ITEMS.RSLTD_ITEM_SEQ    /* IN : Item value                                                                                                                                                                               */
     ,:BA_RPKG_RSLTD_ITEMS.STRD_ITEM_SEQ     /* IN : Item value                                                                                                                                                                               */
     ,:BA_RPKG_RSLTD_ITEMS.STRG_REQ_NBR      /* IN : Item value                                                                                                                                                                               */
     ,:BA_RPKG_RSLTD_ITEMS.STRG_REQ_DT       /* IN : Item value                                                                                                                                                                               */
     ,:BA_RPKG_RSLTD_ITEMS.PORT_CD       );  /* IN : Item value                                                                                                                                                                               */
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

#### BA_RPKG_RSLTD_ITEMS · ON-ERROR

- Level: Block · Owner: `BA_RPKG_RSLTD_ITEMS` · Execution hierarchy: default (Override) · Fire in query: true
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
        IF (constraint_name = 'RRI_SRI_FK') THEN
          Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(13, 'This <p1> does not exist', 'STRG_REQ_NBR,STRG_REQ_DT,PORT_CD,STRD_ITEM_SEQ' ), 'E', 'OFG', 13);
        ELSIF (constraint_name = 'RRI_PT_FK') THEN
          Des$Form_errors.PUSH('رمز غير صحيح', 'E', 'OFG', 0);
        ELSE
          Des$Form_errors.PUSH(server_msg, 'I', 'OFG', 0);
        END IF;
        Des$Form_errors.RAISE_FAILURE;
      END IF;

      /* FK - Child record found */
      IF (server_err = 2292) THEN
        IF (err_code = 40510) THEN
          IF (constraint_name = 'OTI_RRI_FK') THEN
            Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists', 'BA_RPKG_RSLTD_ITEMS','BA_OUT_ITEMS' ), 'E', 'OFG', 5);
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
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(35, 'Query of <p1> must be in context of <p2>', 'أصناف ناتجة','أصناف طلب تخزين بمنطقة الايداع' ), 'E', 'OFG', 35);
      Des$Form_errors.RAISE_FAILURE;
    ELSIF (err_code = 41106) THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(36, 'Insert of <p1> must be in context of <p2>', 'أصناف ناتج','أصناف طلب تخزين بمنطقة الايداع' ), 'E', 'OFG', 36);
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

#### BA_RPKG_RSLTD_ITEMS · KEY-HELP

- Level: Block · Owner: `BA_RPKG_RSLTD_ITEMS` · Execution hierarchy: default (Override) · Fire in query: true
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

#### BA_RPKG_RSLTD_ITEMS · KEY-CLRBLK

- Level: Block · Owner: `BA_RPKG_RSLTD_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 9 total / 9 active (non-blank, non-comment)
- Built-ins: CLEAR_BLOCK, GO_BLOCK
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
 CLEAR_BLOCK;
 GO_BLOCK('BA_STRG_REQ_ITEM2');
 SELECT PKGS_QTY_BALC,PKGS_WGT_BALC
 INTO :BA_STRG_REQ_ITEM2.PKGS_QTY_BALC,:BA_STRG_REQ_ITEM2.PKGS_WGT_BALC
 FROM BA_STRG_REQ_ITEMS
 WHERE PORT_CD = :BA_STRG_REQ_ITEM2.PORT_CD AND STRG_REQ_NBR = :BA_STRG_REQ_ITEM2.STRG_REQ_NBR AND
       STRG_REQ_DT = :BA_STRG_REQ_ITEM2.STRG_REQ_DT AND STRD_ITEM_SEQ = :BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ;
END;
```

#### BA_RPKG_RSLTD_ITEMS · KEY-CLRREC

- Level: Block · Owner: `BA_RPKG_RSLTD_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 4 total / 4 active (non-blank, non-comment)
- Built-ins: CLEAR_RECORD, GO_BLOCK
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
 CLEAR_RECORD;
 GO_BLOCK('BA_STRG_REQ_ITEM2');
END;
```

#### BA_RPKG_RSLTD_ITEMS · WHEN-NEW-BLOCK-INSTANCE

- Level: Block · Owner: `BA_RPKG_RSLTD_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 35 total / 33 active (non-blank, non-comment)
- Built-ins: GO_BLOCK
- Program units (form): –
- Library / DB package calls: STR.DISPALERT, STR.DISPARBMSG, VB.BL_SEQ

```plsql
DECLARE
 OUT_COUNT NUMBER;
 VAR_STRG_LOC_CD NUMBER;
BEGIN
 SELECT COUNT(1) INTO OUT_COUNT FROM DUAL WHERE EXISTS
 (SELECT * FROM BA_OUT_ITEMS
  WHERE BA_OUT_ITEMS.PORT_CD = :BA_STRG_REQ_ITEM2.PORT_CD AND
        BA_OUT_ITEMS.STRG_REQ_NBR = :BA_STRG_REQ_ITEM2.STRG_REQ_NBR AND
        BA_OUT_ITEMS.STRG_REQ_DT = :BA_STRG_REQ_ITEM2.STRG_REQ_DT AND
        BA_OUT_ITEMS.STRD_ITEM_SEQ = :BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ);
 IF OUT_COUNT > 0 THEN
  --MESSAGE('لا يمكنك إضافة أو تعديل صنف إعادة تغليف على صنف تخزين عليه أصناف إخراج');
  --MESSAGE('لا يمكنك إضافة أو تعديل صنف إعادة تغليف على صنف تخزين عليه أصناف إخراج');
  STR.DISPARBMSG(18,7,'ERROR');
  GO_BLOCK('BA_STRG_REQ_ITEM2');
 END IF;
 SELECT STRG_LOC_CD INTO VAR_STRG_LOC_CD
 FROM BA_STRG_REQ_ITEMS BSR,VSSL_BLS VB
 WHERE BSR.PORT_CD = :BA_STRG_REQ_ITEM2.PORT_CD
 AND BSR.STRG_REQ_NBR = :BA_STRG_REQ_ITEM2.STRG_REQ_NBR
 AND BSR.STRG_REQ_DT = :BA_STRG_REQ_ITEM2.STRG_REQ_DT
 AND BSR.STRD_ITEM_SEQ = :BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ
 AND BSR.PORT_CD = VB.PORT_CD
 AND BSR.MFST_TYPE = VB.MFST_TYPE
 AND BSR.MFST_NBR = VB.MFST_NBR
 AND BSR.MFST_DT = VB.MFST_DT
 AND BSR.BL_SEQ = VB.BL_SEQ;
 IF VAR_STRG_LOC_CD IN (3,5) THEN
  STR.DISPALERT('لا يمكن عمل إعادة تغليف لصنف تخزين على بوليصة موقع تخزينها مسافنة','ERROR');
  GO_BLOCK('BA_STRG_REQ_ITEM2');
 END IF;
EXCEPTION
 WHEN NO_DATA_FOUND THEN
  NULL;
END;
```

#### BA_RPKG_RSLTD_ITEMS · WHEN-NEW-RECORD-INSTANCE

- Level: Block · Owner: `BA_RPKG_RSLTD_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 69 total / 69 active (non-blank, non-comment)
- Built-ins: GET_BLOCK_PROPERTY, GET_RECORD_PROPERTY, SET_RECORD_PROPERTY
- Program units (form): –
- Library / DB package calls: INTRFACE.MAKE_BLOCK_FULL_OPERATION, INTRFACE.MAKE_BLOCK_QUERY_ONLY, VB.BL_SEQ

```plsql
DECLARE
 OUT_COUNT NUMBER;
 RECORD_STATUS VARCHAR2(20);
 BL_EDI_STA_CD NUMBER;
BEGIN
 IF :GLOBAL.RSLTD_QUERY_ONLY = 'Y' THEN
  RETURN;
 END IF;
 INTRFACE.MAKE_BLOCK_FULL_OPERATION('BA_RPKG_RSLTD_ITEMS',TRUE,TRUE,TRUE);
 BEGIN
  SELECT NVL(EDI_STA_CD,1) INTO BL_EDI_STA_CD
  FROM BA_STRG_REQ_ITEMS BSRI,VSSL_BLS VB
  WHERE BSRI.PORT_CD = :BA_RPKG_RSLTD_ITEMS.PORT_CD
  AND BSRI.STRG_REQ_NBR = :BA_RPKG_RSLTD_ITEMS.STRG_REQ_NBR
  AND BSRI.STRG_REQ_DT = :BA_RPKG_RSLTD_ITEMS.STRG_REQ_DT
  AND BSRI.STRD_ITEM_SEQ = :BA_RPKG_RSLTD_ITEMS.STRD_ITEM_SEQ
  AND BSRI.PORT_CD = VB.PORT_CD AND BSRI.MFST_TYPE = VB.MFST_TYPE
  AND BSRI.MFST_NBR = VB.MFST_NBR AND BSRI.MFST_DT = VB.MFST_DT
  AND BSRI.BL_SEQ = VB.BL_SEQ;
  IF BL_EDI_STA_CD = 4 THEN
   INTRFACE.MAKE_BLOCK_QUERY_ONLY('BA_RPKG_RSLTD_ITEMS');
   RETURN;
  END IF;
 EXCEPTION
  WHEN NO_DATA_FOUND THEN
   NULL;
 END;
 IF :SYSTEM.RECORD_STATUS = 'NEW' THEN
  :BA_RPKG_RSLTD_ITEMS.RSLTD_ITEM_DESC := :BA_STRG_REQ_ITEM2.GDS_DESC;
 ELSE
  SELECT COUNT(*) INTO OUT_COUNT FROM BA_OUT_ITEMS
  WHERE BA_OUT_ITEMS.PORT_CD = :BA_RPKG_RSLTD_ITEMS.PORT_CD AND
        BA_OUT_ITEMS.STRG_REQ_NBR = :BA_RPKG_RSLTD_ITEMS.STRG_REQ_NBR AND
        BA_OUT_ITEMS.STRG_REQ_DT = :BA_RPKG_RSLTD_ITEMS.STRG_REQ_DT AND
        BA_OUT_ITEMS.STRD_ITEM_SEQ = :BA_RPKG_RSLTD_ITEMS.STRD_ITEM_SEQ AND
        BA_OUT_ITEMS.RSLTD_ITEM_SEQ = :BA_RPKG_RSLTD_ITEMS.RSLTD_ITEM_SEQ;
  IF OUT_COUNT > 0 THEN
   IF GET_BLOCK_PROPERTY('BA_RPKG_RSLTD_ITEMS',INSERT_ALLOWED) = 'TRUE' THEN
    INTRFACE.MAKE_BLOCK_FULL_OPERATION('BA_RPKG_RSLTD_ITEMS',TRUE,FALSE,FALSE);
   ELSE
    INTRFACE.MAKE_BLOCK_FULL_OPERATION('BA_RPKG_RSLTD_ITEMS',FALSE,FALSE,FALSE);
   END IF;
  ELSE
   IF :GLOBAL.RSLTD_QUERY_ONLY = 'N' THEN
    INTRFACE.MAKE_BLOCK_FULL_OPERATION('BA_RPKG_RSLTD_ITEMS',TRUE,TRUE,TRUE);
   ELSE
    INTRFACE.MAKE_BLOCK_FULL_OPERATION('BA_RPKG_RSLTD_ITEMS',FALSE,FALSE,FALSE);
   END IF;
  END IF;
 END IF;
 RECORD_STATUS := GET_RECORD_PROPERTY(:SYSTEM.CURSOR_RECORD,:SYSTEM.CURRENT_BLOCK,STATUS);
 :BA_RPKG_RSLTD_ITEMS.RPKG_QTY2 := :BA_RPKG_RSLTD_ITEMS.RPKG_QTY;
 :BA_RPKG_RSLTD_ITEMS.RPKG_WGT2 := :BA_RPKG_RSLTD_ITEMS.RPKG_WGT;
 IF :BA_RPKG_RSLTD_ITEMS.RPKG_QTY2 IS NULL THEN
  :BA_RPKG_RSLTD_ITEMS.RPKG_QTY2 := 0;
 END IF;
 IF :BA_RPKG_RSLTD_ITEMS.RPKG_WGT2 IS NULL THEN
  :BA_RPKG_RSLTD_ITEMS.RPKG_WGT2 := 0;
 END IF;
 IF RECORD_STATUS = 'NEW' THEN
  SET_RECORD_PROPERTY(:SYSTEM.CURSOR_RECORD,:SYSTEM.CURRENT_BLOCK,STATUS,NEW_STATUS);
 ELSIF RECORD_STATUS = 'INSERT' THEN
  SET_RECORD_PROPERTY(:SYSTEM.CURSOR_RECORD,:SYSTEM.CURRENT_BLOCK,STATUS,INSERT_STATUS);
 ELSIF RECORD_STATUS = 'CHANGED' THEN
  SET_RECORD_PROPERTY(:SYSTEM.CURSOR_RECORD,:SYSTEM.CURRENT_BLOCK,STATUS,CHANGED_STATUS);
 ELSIF RECORD_STATUS = 'QUERY' THEN
  SET_RECORD_PROPERTY(:SYSTEM.CURSOR_RECORD,:SYSTEM.CURRENT_BLOCK,STATUS,QUERY_STATUS);
 END IF;
END;
```

#### BA_RPKG_RSLTD_ITEMS · WHEN-REMOVE-RECORD

- Level: Block · Owner: `BA_RPKG_RSLTD_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 13 total / 13 active (non-blank, non-comment)
- Built-ins: GET_ITEM_PROPERTY, VALIDATE
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
 IF GET_ITEM_PROPERTY('BA_RPKG_RSLTD_ITEMS.RPKG_QTY',ITEM_IS_VALID) = 'TRUE' AND
    GET_ITEM_PROPERTY('BA_RPKG_RSLTD_ITEMS.RPKG_WGT',ITEM_IS_VALID) = 'TRUE' AND
    GET_ITEM_PROPERTY('BA_RPKG_RSLTD_ITEMS.PKG_TYPE_CD',ITEM_IS_VALID) = 'TRUE' THEN
  VALIDATE(RECORD_SCOPE);
  IF :BA_RPKG_RSLTD_ITEMS.RPKG_QTY IS NOT NULL THEN
   :BA_STRG_REQ_ITEM2.PKGS_QTY_BALC := :BA_STRG_REQ_ITEM2.PKGS_QTY_BALC + :BA_RPKG_RSLTD_ITEMS.RPKG_QTY;
  END IF;
  IF :BA_RPKG_RSLTD_ITEMS.RPKG_WGT IS NOT NULL THEN
   :BA_STRG_REQ_ITEM2.PKGS_WGT_BALC := :BA_STRG_REQ_ITEM2.PKGS_WGT_BALC + :BA_RPKG_RSLTD_ITEMS.RPKG_WGT;
  END IF;
 END IF;
END;
```

#### BA_RPKG_RSLTD_ITEMS · WHEN-VALIDATE-RECORD

- Level: Block · Owner: `BA_RPKG_RSLTD_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 16 total / 16 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
 IF :BA_RPKG_RSLTD_ITEMS.RPKG_QTY IS NOT NULL THEN
  :BA_STRG_REQ_ITEM2.PKGS_QTY_BALC := :BA_STRG_REQ_ITEM2.PKGS_QTY_BALC - (:BA_RPKG_RSLTD_ITEMS.RPKG_QTY - :BA_RPKG_RSLTD_ITEMS.RPKG_QTY2);
 END IF;
 IF :BA_RPKG_RSLTD_ITEMS.RPKG_WGT IS NOT NULL THEN
  :BA_STRG_REQ_ITEM2.PKGS_WGT_BALC := :BA_STRG_REQ_ITEM2.PKGS_WGT_BALC - (:BA_RPKG_RSLTD_ITEMS.RPKG_WGT - :BA_RPKG_RSLTD_ITEMS.RPKG_WGT2);
 END IF;
 :BA_RPKG_RSLTD_ITEMS.RPKG_QTY2 := :BA_RPKG_RSLTD_ITEMS.RPKG_QTY;
 IF :BA_RPKG_RSLTD_ITEMS.RPKG_QTY2 IS NULL THEN
  :BA_RPKG_RSLTD_ITEMS.RPKG_QTY2 := 0;
 END IF;
 :BA_RPKG_RSLTD_ITEMS.RPKG_WGT2 := :BA_RPKG_RSLTD_ITEMS.RPKG_WGT;
 IF :BA_RPKG_RSLTD_ITEMS.RPKG_WGT2 IS NULL THEN
  :BA_RPKG_RSLTD_ITEMS.RPKG_WGT2 := 0;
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

#### BA_REPKG_REQS.PORT_CD · KEY-LISTVAL

- Level: Item · Owner: `BA_REPKG_REQS.PORT_CD` · Execution hierarchy: default (Override)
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

#### BA_REPKG_REQS.PORT_CD · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BA_REPKG_REQS.PORT_CD` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 67 total / 60 active (non-blank, non-comment)
- Built-ins: NAME_IN, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CGFK$CHK_BA_REPKG_REQS_REPRQ_B, CGFK$CHK_BA_REPKG_REQS_REPRQ_S, CGUV$CHK_REPRQ_PK
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE, STR.DISPARBMSG

```plsql
DECLARE
 PORT_COUNT NUMBER := 0;
BEGIN
 SELECT COUNT(PORT_CD) INTO PORT_COUNT FROM SD_PORTS WHERE PORT_CD = :BA_REPKG_REQS.PORT_CD AND PORT_STATUS = 1;
 IF PORT_COUNT = 0 THEN
  --MESSAGE('هذا الجمرك غير موجود. أدخل جمركا موجودا.');
  --MESSAGE('هذا الجمرك غير موجود. أدخل جمركا موجودا.');
  STR.DISPARBMSG(18,200,'ERROR');
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
END;
/* CGFK$VALDIDATE_FK_OVF */
/* Check that foreign key value exists in referenced table */
BEGIN
  IF (name_in('BA_REPKG_REQS.PORT_CD') IS NOT NULL) THEN
    BEGIN
      CGFK$CHK_BA_REPKG_REQS_REPRQ_S(
        :BA_REPKG_REQS.L_SDP_PORT_NAME    /* MOD: Value in Item :BA_REPKG_REQS.L_SDP_PORT_NAME.                                                                                                                                               */
       ,:BA_REPKG_REQS.PORT_CD        );  /* IN : Value in Item :BA_REPKG_REQS.PORT_CD.                                                                                                                                                       */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('رمز الجمرك غير صحيح', 'E', 'OFG', 0);
        Des$Form_errors.RAISE_FAILURE;
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
  IF (name_in('BA_REPKG_REQS.PORT_CD') IS NOT NULL AND name_in('BA_REPKG_REQS.STRG_REQ_NBR') IS NOT NULL AND name_in('BA_REPKG_REQS.STRG_REQ_DT') IS NOT NULL) THEN
    BEGIN
      CGFK$CHK_BA_REPKG_REQS_REPRQ_B(
        :BA_REPKG_REQS.STRG_DIRECTION_CD    /* MOD: Value in Item :BA_REPKG_REQS.STRG_DIRECTION_CD.                                                                                                                                           */
       ,:BA_REPKG_REQS.GOODS_ORIGIN_CD      /* MOD: Value in Item :BA_REPKG_REQS.GOODS_ORIGIN_CD.                                                                                                                                             */
       ,:BA_REPKG_REQS.OWNER_NAME           /* MOD: Value in Item :BA_REPKG_REQS.OWNER_NAME.                                                                                                                                                  */
       ,:BA_REPKG_REQS.PORT_CD              /* IN : Value in Item :BA_REPKG_REQS.PORT_CD.                                                                                                                                                     */
       ,:BA_REPKG_REQS.STRG_REQ_DT          /* IN : Value in Item :BA_REPKG_REQS.STRG_REQ_DT.                                                                                                                                                 */
       ,:BA_REPKG_REQS.STRG_REQ_NBR     );  /* IN : Value in Item :BA_REPKG_REQS.STRG_REQ_NBR.                                                                                                                                                */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('رقم الطلب غير صحيح', 'W', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
END;

/* CGUV$CHK_KEYS_ON_VAL_FLD */
/* Check item value against unique or primary key */
BEGIN
    IF (name_in('BA_REPKG_REQS.REPKG_REQ_NBR') IS NOT NULL OR name_in('BA_REPKG_REQS.REPKG_REQ_DT') IS NOT NULL OR name_in('BA_REPKG_REQS.PORT_CD') IS NOT NULL) THEN
  IF (name_in('BA_REPKG_REQS.REPKG_REQ_DT') IS NOT NULL OR name_in('BA_REPKG_REQS.PORT_CD') IS NOT NULL) THEN
  BEGIN
    CGUV$CHK_REPRQ_PK(
      :BA_REPKG_REQS.PORT_CD          /* IN : Item value                                                                                                                                                                                      */
     ,:BA_REPKG_REQS.REPKG_REQ_DT     /* IN : Item value                                                                                                                                                                                      */
     ,:BA_REPKG_REQS.REPKG_REQ_NBR);  /* IN : Item value                                                                                                                                                                                      */
    Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'REPKG_REQ_NBR,REPKG_REQ_DT,PORT_CD' ), 'W', 'OFG', 6);
  EXCEPTION
    WHEN NO_DATA_FOUND THEN NULL;
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
  END IF;
    ELSE
        Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(78, '<p1> must be entered', 'تاريخــــــــــه,رمــــــــــــز الجمرك' ), 'E', 'OFG', 78);
        Des$Form_errors.RAISE_FAILURE;
    END IF;
END;
```

#### BA_REPKG_REQS.L_SDP_PORT_NAME · KEY-LISTVAL

- Level: Item · Owner: `BA_REPKG_REQS.L_SDP_PORT_NAME` · Execution hierarchy: default (Override)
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

#### BA_REPKG_REQS.REQ_STA_CD · KEY-LISTVAL

- Level: Item · Owner: `BA_REPKG_REQS.REQ_STA_CD` · Execution hierarchy: default (Override)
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

#### BA_REPKG_REQS.REPKG_REQ_NBR · KEY-LISTVAL

- Level: Item · Owner: `BA_REPKG_REQS.REPKG_REQ_NBR` · Execution hierarchy: default (Override)
- Lines: 37 total / 35 active (non-blank, non-comment)
- Built-ins: GET_BLOCK_PROPERTY, GET_ITEM_PROPERTY, GET_RECORD_PROPERTY, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CALL_REPKG_REQ_NBR_LOV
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
 CALL_REPKG_REQ_NBR_LOV;
END;
```

#### BA_REPKG_REQS.REPKG_REQ_NBR · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BA_REPKG_REQS.REPKG_REQ_NBR` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 19 total / 11 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: STR.DISPARBMSG

```plsql
DECLARE
 ALERT_RET NUMBER;
BEGIN
 IF :BA_REPKG_REQS.REPKG_REQ_NBR IS NOT NULL THEN
  SELECT COUNT(*) INTO :GLOBAL.REPKG_REQ_COUNT FROM BA_REPKG_REQS WHERE PORT_CD = :BA_REPKG_REQS.PORT_CD AND REPKG_REQ_NBR = :BA_REPKG_REQS.REPKG_REQ_NBR;
  IF :GLOBAL.REPKG_REQ_COUNT = 0 THEN
/*   ALERT_RET := STR.DISPALERT('لا يوجد طلب بهذا الرقم. هل ترغب فى إضافة طلب جديد؟','USR_CONFIRM');
   IF ALERT_RET = ALERT_BUTTON1 THEN
    :BA_REPKG_REQS.REPKG_REQ_DT := HIJDATE.CUR_HIJ_DATE;
   ELSIF ALERT_RET = ALERT_BUTTON2 THEN
    RAISE FORM_TRIGGER_FAILURE;
   END IF; */
   --MESSAGE('لا يوجد طلب بهذا الرقم. لإدخال طلب جديد أترك الحقل خاليا');
   --MESSAGE('لا يوجد طلب بهذا الرقم. لإدخال طلب جديد أترك الحقل خاليا');
   STR.DISPARBMSG(18,285,'INFORMATION');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
 END IF;
END;
```

#### BA_REPKG_REQS.REPKG_LOV_BUT · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `BA_REPKG_REQS.REPKG_LOV_BUT` · Execution hierarchy: default (Override)
- Lines: 6 total / 4 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): CALL_REPKG_REQ_NBR_LOV
- Library / DB package calls: –

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
NULL;

BEGIN
 CALL_REPKG_REQ_NBR_LOV;
END;
```

#### BA_REPKG_REQS.REPKG_REQ_DT · KEY-LISTVAL

- Level: Item · Owner: `BA_REPKG_REQS.REPKG_REQ_DT` · Execution hierarchy: default (Override)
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

#### BA_REPKG_REQS.REPKG_REQ_DT · KEY-F4

- Level: Item · Owner: `BA_REPKG_REQS.REPKG_REQ_DT` · Execution hierarchy: default (Override)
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

#### BA_REPKG_REQS.REPKG_REQ_DT · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BA_REPKG_REQS.REPKG_REQ_DT` · Execution hierarchy: default (Override)
- Lines: 55 total / 46 active (non-blank, non-comment)
- Built-ins: NAME_IN, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CGUV$CHK_REPRQ_PK
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE, HIJDATE.VALID_HIJ_DATE, STR.DISPARBMSG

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

BEGIN
 IF :BA_REPKG_REQS.REPKG_REQ_DT IS NOT NULL THEN
  IF :BA_REPKG_REQS.REPKG_REQ_DT > HIJDATE.CUR_HIJ_DATE THEN
   --MESSAGE('تاريخ الطلب لا يجب أن يكون مستقبلا');
   --MESSAGE('تاريخ الطلب لا يجب أن يكون مستقبلا');
   STR.DISPARBMSG(18,290,'ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  IF :BA_REPKG_REQS.STRG_REQ_DT IS NOT NULL THEN
   IF :BA_REPKG_REQS.STRG_REQ_DT > :BA_REPKG_REQS.REPKG_REQ_DT THEN
    --MESSAGE('تاريخ الطلب يجب أن يكون لاحقا لتاريخ التخزين');
    --MESSAGE('تاريخ الطلب يجب أن يكون لاحقا لتاريخ التخزين');
    STR.DISPARBMSG(18,300,'ERROR');
    RAISE FORM_TRIGGER_FAILURE;
   END IF;
  END IF;
 END IF;
END;
/* CGUV$CHK_KEYS_ON_VAL_FLD */
/* Check item value against unique or primary key */
BEGIN
  IF (name_in('BA_REPKG_REQS.REPKG_REQ_NBR') IS NOT NULL OR name_in('BA_REPKG_REQS.REPKG_REQ_DT') IS NOT NULL OR name_in('BA_REPKG_REQS.PORT_CD') IS NOT NULL) THEN
  IF (name_in('BA_REPKG_REQS.REPKG_REQ_DT') IS NOT NULL OR name_in('BA_REPKG_REQS.PORT_CD') IS NOT NULL) THEN
  BEGIN
    CGUV$CHK_REPRQ_PK(
      :BA_REPKG_REQS.PORT_CD          /* IN : Item value                                                                                                                                                                                      */
     ,:BA_REPKG_REQS.REPKG_REQ_DT     /* IN : Item value                                                                                                                                                                                      */
     ,:BA_REPKG_REQS.REPKG_REQ_NBR);  /* IN : Item value                                                                                                                                                                                      */
    Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'REPKG_REQ_NBR,REPKG_REQ_DT,PORT_CD' ), 'W', 'OFG', 6);
  EXCEPTION
    WHEN NO_DATA_FOUND THEN NULL;
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
  END IF;
  ELSE
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(78, '<p1> must be entered', 'تاريخــــــــــه,رمــــــــــــز الجمرك' ), 'E', 'OFG', 78);
      Des$Form_errors.RAISE_FAILURE;
  END IF;
END;
```

#### BA_REPKG_REQS.REPKG_REQ_DT · WHEN-NEW-ITEM-INSTANCE

- Level: Item · Owner: `BA_REPKG_REQS.REPKG_REQ_DT` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 22 total / 20 active (non-blank, non-comment)
- Built-ins: CLEAR_BLOCK, EXECUTE_QUERY, SET_ITEM_PROPERTY
- Program units (form): CALL_REPKG_REQ_NBR_LOV
- Library / DB package calls: HIJDATE.CUR_HIJ_DATE, INTRFACE.MAKE_FIELD_ENTRABLE

```plsql
BEGIN
 IF :GLOBAL.REPKG_REQ_COUNT = 0 THEN
  intrface.Make_Field_Entrable('BA_REPKG_REQS.REPKG_REQ_NBR',FALSE);
  :BA_REPKG_REQS.REPKG_REQ_NBR := NULL;
  SET_ITEM_PROPERTY('BA_REPKG_REQS.REPKG_LOV_BUT',ENABLED,PROPERTY_FALSE);
 ELSIF :GLOBAL.REPKG_REQ_COUNT = 1 THEN
  :GLOBAL.PORT_CD := :BA_REPKG_REQS.PORT_CD;
  :GLOBAL.REPKG_REQ_NBR := :BA_REPKG_REQS.REPKG_REQ_NBR;
  :GLOBAL.REPKG_REQ_DT := NULL;
  :GLOBAL.EXECUTE_QUERY_NOW := 1;
  CLEAR_BLOCK(NO_VALIDATE);
  --:GLOBAL.FROM_MASTER_BLOCK := 1;
  EXECUTE_QUERY;
  --:GLOBAL.FROM_MASTER_BLOCK := 0;
 ELSIF :GLOBAL.REPKG_REQ_COUNT > 1 THEN
  CALL_REPKG_REQ_NBR_LOV;
 END IF;
 :GLOBAL.REPKG_REQ_COUNT := -1;
 IF :BA_REPKG_REQS.REPKG_REQ_DT IS NULL THEN
  :BA_REPKG_REQS.REPKG_REQ_DT := HIJDATE.CUR_HIJ_DATE;
 END IF;
END;
```

#### BA_REPKG_REQS.PRESENT_TO_CUSTOMS · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `BA_REPKG_REQS.PRESENT_TO_CUSTOMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 17 total / 14 active (non-blank, non-comment)
- Built-ins: DO_KEY, RAISE FORM_TRIGGER_FAILURE
- Program units (form): SET_REPKG_ORDER_STATUS
- Library / DB package calls: STR.DISPARBMSG

```plsql
DECLARE
 RSLTD_ITEM_COUNT NUMBER;
BEGIN
 SELECT COUNT(*) INTO RSLTD_ITEM_COUNT FROM BA_RPKG_RSLTD_ITEMS
 WHERE PORT_CD = :BA_REPKG_REQS.PORT_CD AND STRD_ITEM_SEQ = :BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ
 AND STRG_REQ_NBR = :BA_REPKG_REQS.STRG_REQ_NBR AND STRG_REQ_DT = :BA_REPKG_REQS.STRG_REQ_DT;
 IF RSLTD_ITEM_COUNT = 0 THEN
  --MESSAGE('لا يوجد أصناف إعادة تغليف بالطلب');
  --MESSAGE('لا يوجد أصناف إعادة تغليف بالطلب');
  STR.DISPARBMSG(18,265,'ERROR');
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
 :BA_REPKG_REQS.REQ_STA_CD := 2;
 DO_KEY('COMMIT_FORM');
 --SHOW_BUTTONS;
 SET_REPKG_ORDER_STATUS;
END;
```

#### BA_REPKG_REQS.REJECT · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `BA_REPKG_REQS.REJECT` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 6 total / 5 active (non-blank, non-comment)
- Built-ins: DO_KEY
- Program units (form): SET_REPKG_ORDER_STATUS
- Library / DB package calls: –

```plsql
BEGIN
 :BA_REPKG_REQS.REQ_STA_CD := 3;
 DO_KEY('COMMIT_FORM');
 --SHOW_BUTTONS;
 SET_REPKG_ORDER_STATUS;
END;
```

#### BA_REPKG_REQS.ACCEPT · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `BA_REPKG_REQS.ACCEPT` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 72 total / 67 active (non-blank, non-comment)
- Built-ins: DO_KEY, EXECUTE_QUERY, GO_BLOCK
- Program units (form): SET_REPKG_ORDER_STATUS
- Library / DB package calls: CURSOR_RECORD.STRG_REQ_DT, STR.DISPARBMSG

```plsql
DECLARE
 STRD_ITEM_COUNT NUMBER;
 CURSOR C IS
  SELECT DISTINCT BA_STRG_REQ_ITEMS.PORT_CD,BA_STRG_REQ_ITEMS.STRG_REQ_NBR,
         BA_STRG_REQ_ITEMS.STRG_REQ_DT,BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ,
         BA_STRG_REQ_ITEMS.PKG_TYPE_CD,BA_STRG_REQ_ITEMS.GDS_DESC,
         BA_STRG_REQ_ITEMS.PKGS_QTY_BALC,BA_STRG_REQ_ITEMS.PKGS_WGT_BALC
  FROM BA_STRG_REQ_ITEMS,BA_RPKG_RSLTD_ITEMS
  WHERE BA_STRG_REQ_ITEMS.PORT_CD = BA_RPKG_RSLTD_ITEMS.PORT_CD AND
        BA_STRG_REQ_ITEMS.STRG_REQ_NBR = BA_RPKG_RSLTD_ITEMS.STRG_REQ_NBR AND
        BA_STRG_REQ_ITEMS.STRG_REQ_DT = BA_RPKG_RSLTD_ITEMS.STRG_REQ_DT AND
        BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ = BA_RPKG_RSLTD_ITEMS.STRD_ITEM_SEQ AND
        BA_STRG_REQ_ITEMS.PORT_CD = :BA_REPKG_REQS.PORT_CD AND
        BA_STRG_REQ_ITEMS.REPKG_REQ_NBR = :BA_REPKG_REQS.REPKG_REQ_NBR AND
        BA_STRG_REQ_ITEMS.REPKG_REQ_DT = :BA_REPKG_REQS.REPKG_REQ_DT AND
        (BA_STRG_REQ_ITEMS.PKGS_QTY_BALC > 0 OR BA_STRG_REQ_ITEMS.PKGS_WGT_BALC > 0);
 CURSOR_RECORD C%ROWTYPE;
 RSLTD_ITEM_SEQ NUMBER;
BEGIN
 :BA_REPKG_REQS.REQ_STA_CD := 4;
 SELECT COUNT(*) INTO STRD_ITEM_COUNT FROM BA_STRG_REQ_ITEMS,BA_RPKG_RSLTD_ITEMS
 WHERE BA_STRG_REQ_ITEMS.PORT_CD = BA_RPKG_RSLTD_ITEMS.PORT_CD AND
       BA_STRG_REQ_ITEMS.STRG_REQ_NBR = BA_RPKG_RSLTD_ITEMS.STRG_REQ_NBR AND
       BA_STRG_REQ_ITEMS.STRG_REQ_DT = BA_RPKG_RSLTD_ITEMS.STRG_REQ_DT AND
       BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ = BA_RPKG_RSLTD_ITEMS.STRD_ITEM_SEQ AND
       BA_STRG_REQ_ITEMS.PORT_CD = :BA_REPKG_REQS.PORT_CD AND
       BA_STRG_REQ_ITEMS.REPKG_REQ_NBR = :BA_REPKG_REQS.REPKG_REQ_NBR AND
       BA_STRG_REQ_ITEMS.REPKG_REQ_DT = :BA_REPKG_REQS.REPKG_REQ_DT AND
       (BA_STRG_REQ_ITEMS.PKGS_QTY_BALC > 0 OR BA_STRG_REQ_ITEMS.PKGS_WGT_BALC > 0);
 IF STRD_ITEM_COUNT > 0 THEN
  --MESSAGE('هناك بعض الأصناف التى لا يزال لها رصيد متبقى بعد إعادة التغليف. سوف يتم نقل هذا الرصيد إلى إعادة التغليف بنفس نوع الطرد آليا');
  --MESSAGE('هناك بعض الأصناف التى لا يزال لها رصيد متبقى بعد إعادة التغليف. سوف يتم نقل هذا الرصيد إلى إعادة التغليف بنفس نوع الطرد آليا');
  STR.DISPARBMSG(18,270,'INFORMATION');
  OPEN C;
  IF C%ISOPEN THEN
   LOOP
    FETCH C INTO CURSOR_RECORD;
    EXIT WHEN C%NOTFOUND OR C%NOTFOUND IS NULL;
    SELECT MAX(RSLTD_ITEM_SEQ) + 1 INTO RSLTD_ITEM_SEQ FROM BA_RPKG_RSLTD_ITEMS
    WHERE PORT_CD = CURSOR_RECORD.PORT_CD AND STRD_ITEM_SEQ = CURSOR_RECORD.STRD_ITEM_SEQ AND
          STRG_REQ_NBR = CURSOR_RECORD.STRG_REQ_NBR AND STRG_REQ_DT = CURSOR_RECORD.STRG_REQ_DT;
    INSERT INTO BA_RPKG_RSLTD_ITEMS
           (PORT_CD,STRG_REQ_NBR,STRG_REQ_DT,
            STRD_ITEM_SEQ,RSLTD_ITEM_SEQ,PKG_TYPE_CD,
            RSLTD_ITEM_DESC,RSLTD_QTY,RSLTD_QTY_BALC,

          RSLTD_WGT,RSLTD_WGT_BALC,RPKG_RMRKS,
            RPKG_QTY,RPKG_WGT)
    VALUES (CURSOR_RECORD.PORT_CD,CURSOR_RECORD.STRG_REQ_NBR,CURSOR_RECORD.STRG_REQ_DT,
           CURSOR_RECORD.STRD_ITEM_SEQ,RSLTD_ITEM_SEQ,CURSOR_RECORD.PKG_TYPE_CD,
           CURSOR_RECORD.GDS_DESC,CURSOR_RECORD.PKGS_QTY_BALC,CURSOR_RECORD.PKGS_QTY_BALC,
           CURSOR_RECORD.PKGS_WGT_BALC,CURSOR_RECORD.PKGS_WGT_BALC,NULL,
           CURSOR_RECORD.PKGS_QTY_BALC,CURSOR_RECORD.PKGS_WGT_BALC);
    UPDATE BA_STRG_REQ_ITEMS SET PKGS_QTY_BALC = 0,PKGS_WGT_BALC = 0
    WHERE PORT_CD = CURSOR_RECORD.PORT_CD AND STRD_ITEM_SEQ = CURSOR_RECORD.STRD_ITEM_SEQ AND
          STRG_REQ_NBR = CURSOR_RECORD.STRG_REQ_NBR AND STRG_REQ_DT = CURSOR_RECORD.STRG_REQ_DT;
   END LOOP;
  END IF;
 END IF;
 DO_KEY('COMMIT_FORM');
 --SHOW_BUTTONS;
 SET_REPKG_ORDER_STATUS;
 IF :BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ IS NOT NULL THEN
 GO_BLOCK('BA_STRG_REQ_ITEM2');
  :GLOBAL.STRD_ITEM_SEQ := :BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ ;
  :GLOBAL.PORT_CD := :BA_REPKG_REQS.PORT_CD;
  :GLOBAL.STRG_REQ_NBR := :BA_REPKG_REQS.STRG_REQ_NBR;
  :GLOBAL.STRG_REQ_DT := :BA_REPKG_REQS.STRG_REQ_DT;
  EXECUTE_QUERY;
 END IF;
END;
```

#### BA_REPKG_REQS.CORRECT · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `BA_REPKG_REQS.CORRECT` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 13 total / 11 active (non-blank, non-comment)
- Built-ins: DO_KEY, RAISE FORM_TRIGGER_FAILURE
- Program units (form): SET_REPKG_ORDER_STATUS
- Library / DB package calls: STR.DISPARBMSG

```plsql
DECLARE
 ALERT_RET NUMBER;
BEGIN
 --ALERT_RET := STR.DISPALERT('هل أنت متأكد من أنك ترغب فى تصحيح الطلب المعتمد؟','USR_CONFIRM');
 ALERT_RET := STR.DISPARBMSG(18,215,'CONFIRM');
 IF ALERT_RET = ALERT_BUTTON2 THEN
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
 :BA_REPKG_REQS.REQ_STA_CD := 2;
 DO_KEY('COMMIT_FORM');
 --SHOW_BUTTONS;
 SET_REPKG_ORDER_STATUS;
END;
```

#### BA_REPKG_REQS.CANCEL_ALL_RSLTD_ITEMS · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `BA_REPKG_REQS.CANCEL_ALL_RSLTD_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 28 total / 26 active (non-blank, non-comment)
- Built-ins: CLEAR_BLOCK, EXECUTE_QUERY, GO_BLOCK, COMMIT (DB)
- Program units (form): –
- Library / DB package calls: –

```plsql
DECLARE
 QTY_BALC NUMBER;
 WGT_BALC NUMBER;
 MESSAGE_LEVEL NUMBER;
BEGIN
 GO_BLOCK('BA_RPKG_RSLTD_ITEMS');
 CLEAR_BLOCK(NO_VALIDATE);

 SELECT SUM(RPKG_QTY),SUM(RPKG_WGT)
 INTO QTY_BALC,WGT_BALC
 FROM BA_RPKG_RSLTD_ITEMS
 WHERE PORT_CD = :BA_REPKG_REQS.PORT_CD AND STRD_ITEM_SEQ = :BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ
 AND STRG_REQ_NBR = :BA_REPKG_REQS.STRG_REQ_NBR AND STRG_REQ_DT = :BA_REPKG_REQS.STRG_REQ_DT;

 DELETE FROM BA_RPKG_RSLTD_ITEMS
 WHERE PORT_CD = :BA_REPKG_REQS.PORT_CD AND STRD_ITEM_SEQ = :BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ
 AND STRG_REQ_NBR = :BA_REPKG_REQS.STRG_REQ_NBR AND STRG_REQ_DT = :BA_REPKG_REQS.STRG_REQ_DT;
 UPDATE BA_STRG_REQ_ITEMS SET PKGS_QTY_BALC = PKGS_QTY_BALC + QTY_BALC,
                              PKGS_WGT_BALC = PKGS_WGT_BALC + WGT_BALC
 WHERE PORT_CD = :BA_REPKG_REQS.PORT_CD AND STRD_ITEM_SEQ = :BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ
 AND STRG_REQ_NBR = :BA_REPKG_REQS.STRG_REQ_NBR AND STRG_REQ_DT = :BA_REPKG_REQS.STRG_REQ_DT;
 MESSAGE_LEVEL := :SYSTEM.MESSAGE_LEVEL;
 :SYSTEM.MESSAGE_LEVEL := 25;
 COMMIT;
 :SYSTEM.MESSAGE_LEVEL := MESSAGE_LEVEL;
 GO_BLOCK('BA_STRG_REQ_ITEM2');
 EXECUTE_QUERY;
END;
```

#### BA_REPKG_REQS.STRG_REQ_NBR · KEY-LISTVAL

- Level: Item · Owner: `BA_REPKG_REQS.STRG_REQ_NBR` · Execution hierarchy: default (Override)
- Lines: 37 total / 35 active (non-blank, non-comment)
- Built-ins: GET_BLOCK_PROPERTY, GET_ITEM_PROPERTY, GET_RECORD_PROPERTY, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CALL_STRG_REQ_NBR_LOV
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
 CALL_STRG_REQ_NBR_LOV;
END;
```

#### BA_REPKG_REQS.STRG_REQ_NBR · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BA_REPKG_REQS.STRG_REQ_NBR` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 57 total / 49 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): CALL_STRG_REQ_NBR_LOV
- Library / DB package calls: STR.DISPALERT, STR.DISPARBMSG

```plsql
DECLARE
 STRG_REQ_STA_CD NUMBER;
BEGIN
 IF :BA_REPKG_REQS.STRG_REQ_NBR IS NOT NULL THEN
  IF :BA_REPKG_REQS.STRG_REQ_DT IS NULL THEN
   SELECT COUNT(*) INTO :GLOBAL.STRG_REQ_COUNT FROM BA_STRG_REQS WHERE PORT_CD = :BA_REPKG_REQS.PORT_CD AND STRG_REQ_NBR = :BA_REPKG_REQS.STRG_REQ_NBR AND REQ_STA_CD = 4;
  ELSE
   SELECT COUNT(*) INTO :GLOBAL.STRG_REQ_COUNT FROM BA_STRG_REQS WHERE PORT_CD = :BA_REPKG_REQS.PORT_CD AND STRG_REQ_NBR = :BA_REPKG_REQS.STRG_REQ_NBR AND STRG_REQ_DT = :BA_REPKG_REQS.STRG_REQ_DT AND REQ_STA_CD = 4;
  END IF;
  IF :GLOBAL.STRG_REQ_COUNT = 0 THEN
   --MESSAGE('رقم التخزين غير صحيح');
   --MESSAGE('رقم التخزين غير صحيح');
   STR.DISPARBMSG(18,305,'ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  ELSIF :GLOBAL.STRG_REQ_COUNT = 1 THEN
   IF :BA_REPKG_REQS.STRG_REQ_DT IS NULL THEN
    SELECT STRG_REQ_NBR,STRG_REQ_DT,OWNER_NAME,GOODS_ORIGIN_CD,STRG_DIRECTION_CD,REQ_STA_CD
    INTO :BA_REPKG_REQS.STRG_REQ_NBR,:BA_REPKG_REQS.STRG_REQ_DT,
         :BA_REPKG_REQS.OWNER_NAME,:BA_REPKG_REQS.GOODS_ORIGIN_CD,
         :BA_REPKG_REQS.STRG_DIRECTION_CD,STRG_REQ_STA_CD
    FROM BA_STRG_REQS
    WHERE PORT_CD = :BA_REPKG_REQS.PORT_CD AND STRG_REQ_NBR = :BA_REPKG_REQS.STRG_REQ_NBR AND REQ_STA_CD = 4;
   ELSE
    SELECT STRG_REQ_NBR,STRG_REQ_DT,OWNER_NAME,GOODS_ORIGIN_CD,STRG_DIRECTION_CD,REQ_STA_CD
    INTO :BA_REPKG_REQS.STRG_REQ_NBR,:BA_REPKG_REQS.STRG_REQ_DT,
         :BA_REPKG_REQS.OWNER_NAME,:BA_REPKG_REQS.GOODS_ORIGIN_CD,
         :BA_REPKG_REQS.STRG_DIRECTION_CD,STRG_REQ_STA_CD
    FROM BA_STRG_REQS
    WHERE PORT_CD = :BA_REPKG_REQS.PORT_CD AND STRG_REQ_NBR = :BA_REPKG_REQS.STRG_REQ_NBR AND STRG_REQ_DT = :BA_REPKG_REQS.STRG_REQ_DT AND REQ_STA_CD = 4;
   END IF;
   IF :BA_REPKG_REQS.STRG_REQ_DT > :BA_REPKG_REQS.REPKG_REQ_DT THEN
    --MESSAGE('تاريخ الطلب يجب أن يكون لاحقا لتاريخ التخزين');
    --MESSAGE('تاريخ الطلب يجب أن يكون لاحقا لتاريخ التخزين');
    STR.DISPARBMSG(18,300,'ERROR');
    RAISE FORM_TRIGGER_FAILURE;
   END IF;
   IF STRG_REQ_STA_CD <> 4 THEN
    --MESSAGE('طلب التخزين يجب أن يكون مقبول ومعتمد');
    --MESSAGE('طلب التخزين يجب أن يكون مقبول ومعتمد');
    STR.DISPARBMSG(18,310,'ERROR');
    RAISE FORM_TRIGGER_FAILURE;
   END IF;
   IF :BA_REPKG_REQS.STRG_DIRECTION_CD = 4 THEN
    STR.DISPALERT('لا يمكن عمل طلب إعادة تغليف على طلب تخزين الغرض منه المسافنة','ERROR');
    RAISE FORM_TRIGGER_FAILURE;
   END IF;
  ELSIF :GLOBAL.STRG_REQ_COUNT > 1 THEN
   CALL_STRG_REQ_NBR_LOV;
  END IF;
  :GLOBAL.STRG_REQ_COUNT := -1;
 END IF;
END;
/* CGFK$VALDIDATE_FK_OVF_MODIFIED */
/* Check that foreign key value exists in referenced table */
BEGIN
NULL;
END;
```

#### BA_REPKG_REQS.STRG_LOV_BUT · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `BA_REPKG_REQS.STRG_LOV_BUT` · Execution hierarchy: default (Override)
- Lines: 6 total / 4 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): CALL_STRG_REQ_NBR_LOV
- Library / DB package calls: –

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
NULL;

BEGIN
 CALL_STRG_REQ_NBR_LOV;
END;
```

#### BA_REPKG_REQS.STRG_REQ_DT · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BA_REPKG_REQS.STRG_REQ_DT` · Execution hierarchy: default (Override)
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

#### BA_REPKG_REQS.OWNER_NAME · KEY-LISTVAL

- Level: Item · Owner: `BA_REPKG_REQS.OWNER_NAME` · Execution hierarchy: default (Override)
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

#### BA_REPKG_REQS.GOODS_ORIGIN_CD · KEY-LISTVAL

- Level: Item · Owner: `BA_REPKG_REQS.GOODS_ORIGIN_CD` · Execution hierarchy: default (Override)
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

#### BA_REPKG_REQS.STRG_DIRECTION_CD · KEY-LISTVAL

- Level: Item · Owner: `BA_REPKG_REQS.STRG_DIRECTION_CD` · Execution hierarchy: default (Override)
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

#### BA_REPKG_REQS.REPKG_RMRKS · KEY-LISTVAL

- Level: Item · Owner: `BA_REPKG_REQS.REPKG_RMRKS` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEM2.PORT_CD · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEM2.PORT_CD` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEM2.STRG_REQ_NBR · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEM2.STRG_REQ_NBR` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEM2.MFST_TYPE · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEM2.MFST_TYPE` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEM2.MFST_NBR · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEM2.MFST_NBR` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEM2.BL_SEQ · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEM2.BL_SEQ` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEM2.BL_ITEM_SEQ · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEM2.BL_ITEM_SEQ` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ` · Execution hierarchy: default (Override)
- Lines: 37 total / 35 active (non-blank, non-comment)
- Built-ins: GET_BLOCK_PROPERTY, GET_ITEM_PROPERTY, GET_RECORD_PROPERTY, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CALL_STRD_ITEM_LOV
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
 CALL_STRD_ITEM_LOV;
END;
```

#### BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 21 total / 19 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: INTRFACE.MAKE_FIELD_ENTRABLE, STR.DISPARBMSG

```plsql
DECLARE
 STRD_ITEM_COUNT NUMBER;
BEGIN
 IF :BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ IS NOT NULL THEN
  SELECT COUNT(*) INTO STRD_ITEM_COUNT FROM BA_STRG_REQ_ITEMS WHERE
  PORT_CD = :BA_REPKG_REQS.PORT_CD AND STRG_REQ_NBR = :BA_REPKG_REQS.STRG_REQ_NBR
  AND STRG_REQ_DT = :BA_REPKG_REQS.STRG_REQ_DT AND STRD_ITEM_SEQ = :BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ;
  IF STRD_ITEM_COUNT = 0 THEN
   --MESSAGE('لا يوجد صنف بهذا الرقم');
   --MESSAGE('لا يوجد صنف بهذا الرقم');
   STR.DISPARBMSG(18,345,'ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  intrface.Make_Field_Entrable('BA_STRG_REQ_ITEM2.GDS_DESC',TRUE);
  :GLOBAL.PORT_CD := :BA_REPKG_REQS.PORT_CD;
  :GLOBAL.STRG_REQ_NBR := :BA_REPKG_REQS.STRG_REQ_NBR;
  :GLOBAL.STRG_REQ_DT := :BA_REPKG_REQS.STRG_REQ_DT;
  :GLOBAL.STRD_ITEM_SEQ := :BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ;
  :GLOBAL.EXECUTE_QUERY_NOW := 1;
 END IF;
END;
```

#### BA_STRG_REQ_ITEM2.STRD_ITEM_LOV · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `BA_STRG_REQ_ITEM2.STRD_ITEM_LOV` · Execution hierarchy: default (Override)
- Lines: 9 total / 7 active (non-blank, non-comment)
- Built-ins: GET_ITEM_PROPERTY, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CALL_STRD_ITEM_LOV
- Library / DB package calls: –

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
NULL;

BEGIN
 IF GET_ITEM_PROPERTY('BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ',ENABLED) = 'FALSE' THEN
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
 CALL_STRD_ITEM_LOV;
END;
```

#### BA_STRG_REQ_ITEM2.GDS_DESC · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEM2.GDS_DESC` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEM2.GDS_DESC · WHEN-NEW-ITEM-INSTANCE

- Level: Item · Owner: `BA_STRG_REQ_ITEM2.GDS_DESC` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 10 total / 10 active (non-blank, non-comment)
- Built-ins: EXECUTE_QUERY
- Program units (form): ENABLE_STRD_ITEM
- Library / DB package calls: INTRFACE.MAKE_FIELD_ENTRABLE

```plsql
BEGIN
 IF :GLOBAL.EXECUTE_QUERY_NOW = 1 THEN
  :GLOBAL.FROM_MASTER_BLOCK := 0;
  EXECUTE_QUERY(NO_VALIDATE);
  :GLOBAL.FROM_MASTER_BLOCK := 1;
  :GLOBAL.EXECUTE_QUERY_NOW := 0;
  ENABLE_STRD_ITEM(FALSE);
  intrface.Make_Field_Entrable('BA_STRG_REQ_ITEM2.GDS_DESC',FALSE);
 END IF;
END;
```

#### BA_STRG_REQ_ITEM2.ACTL_QTY · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEM2.ACTL_QTY` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEM2.PKG_TYPE_CD · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEM2.PKG_TYPE_CD` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEM2.PT_PKG_TYPE_DESC · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEM2.PT_PKG_TYPE_DESC` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEM2.ACTL_WGT · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEM2.ACTL_WGT` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEM2.PKGS_QTY_BALC · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEM2.PKGS_QTY_BALC` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEM2.PKGS_WGT_BALC · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEM2.PKGS_WGT_BALC` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEM2.STRD_CNTNR_SEQ · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEM2.STRD_CNTNR_SEQ` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEM2.GDS_TYPE_CD · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEM2.GDS_TYPE_CD` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEM2.REPKG_REQ_NBR · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEM2.REPKG_REQ_NBR` · Execution hierarchy: default (Override)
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

#### BA_RPKG_RSLTD_ITEMS.RPKG_WGT2 · KEY-LISTVAL

- Level: Item · Owner: `BA_RPKG_RSLTD_ITEMS.RPKG_WGT2` · Execution hierarchy: default (Override)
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

#### BA_RPKG_RSLTD_ITEMS.RPKG_QTY2 · KEY-LISTVAL

- Level: Item · Owner: `BA_RPKG_RSLTD_ITEMS.RPKG_QTY2` · Execution hierarchy: default (Override)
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

#### BA_RPKG_RSLTD_ITEMS.RSLTD_ITEM_SEQ · KEY-LISTVAL

- Level: Item · Owner: `BA_RPKG_RSLTD_ITEMS.RSLTD_ITEM_SEQ` · Execution hierarchy: default (Override)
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

#### BA_RPKG_RSLTD_ITEMS.RSLTD_ITEM_DESC · KEY-LISTVAL

- Level: Item · Owner: `BA_RPKG_RSLTD_ITEMS.RSLTD_ITEM_DESC` · Execution hierarchy: default (Override)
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

#### BA_RPKG_RSLTD_ITEMS.RPKG_QTY · KEY-LISTVAL

- Level: Item · Owner: `BA_RPKG_RSLTD_ITEMS.RPKG_QTY` · Execution hierarchy: default (Override)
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

#### BA_RPKG_RSLTD_ITEMS.RPKG_QTY · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BA_RPKG_RSLTD_ITEMS.RPKG_QTY` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 17 total / 13 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: STR.DISPARBMSG

```plsql
BEGIN
 IF :BA_RPKG_RSLTD_ITEMS.RPKG_QTY <= 0 THEN
  --MESSAGE('الكمية الأصلية المعاد تغليفها يجب أن تكون أكبر من الصفر');
  --MESSAGE('الكمية الأصلية المعاد تغليفها يجب أن تكون أكبر من الصفر');
  STR.DISPARBMSG(18,315,'ERROR');
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
 IF :BA_RPKG_RSLTD_ITEMS.RPKG_QTY - :BA_RPKG_RSLTD_ITEMS.RPKG_QTY2 > :BA_STRG_REQ_ITEM2.PKGS_QTY_BALC THEN
  --MESSAGE('الكمية الأصلية المعاد تغليفها يجب ألا تزيد على رصيد الكمية');
  --MESSAGE('الكمية الأصلية المعاد تغليفها يجب ألا تزيد على رصيد الكمية');
  STR.DISPARBMSG(18,320,'ERROR');
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
 IF :BA_RPKG_RSLTD_ITEMS.RPKG_QTY - :BA_RPKG_RSLTD_ITEMS.RPKG_QTY2 = :BA_STRG_REQ_ITEM2.PKGS_QTY_BALC THEN
  :BA_RPKG_RSLTD_ITEMS.RPKG_WGT := :BA_RPKG_RSLTD_ITEMS.RPKG_WGT2 + :BA_STRG_REQ_ITEM2.PKGS_WGT_BALC;
 END IF;
END;
```

#### BA_RPKG_RSLTD_ITEMS.RSLTD_QTY · KEY-LISTVAL

- Level: Item · Owner: `BA_RPKG_RSLTD_ITEMS.RSLTD_QTY` · Execution hierarchy: default (Override)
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

#### BA_RPKG_RSLTD_ITEMS.PKG_TYPE_CD · KEY-LISTVAL

- Level: Item · Owner: `BA_RPKG_RSLTD_ITEMS.PKG_TYPE_CD` · Execution hierarchy: default (Override)
- Lines: 64 total / 62 active (non-blank, non-comment)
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
 PL_ID   PARAMLIST;
 PL_NAME VARCHAR2(100) := 'PKG_TYPE_CD_LOV';
BEGIN
 PL_ID := GET_PARAMETER_LIST(PL_NAME);
 IF ID_NULL(PL_ID) THEN
  PL_ID := CREATE_PARAMETER_LIST(PL_NAME);
  IF ID_NULL(PL_ID) THEN
   STR.DISPALERT('Error creating parameter list ' || PL_NAME , 'SYSTEM_ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  ADD_PARAMETER(PL_ID,'WINDOW_TITLE',TEXT_PARAMETER,'قائمة أنواع الطرود');
  ADD_PARAMETER(PL_ID,'WINDOW_WIDTH ',TEXT_PARAMETER,4.6);
  ADD_PARAMETER(PL_ID,'WINDOW_X_POS',TEXT_PARAMETER,1.8);
  ADD_PARAMETER(PL_ID,'WINDOW_Y_POS',TEXT_PARAMETER,0.8);
  ADD_PARAMETER(PL_ID,'ROW_COUNT',TEXT_PARAMETER,12);
  ADD_PARAMETER(PL_ID,'STATUS',TEXT_PARAMETER,1);
  CALL_FORM('LOV_PKG_TYPE_CD.fmx',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID);
  IF :GLOBAL.PKG_TYPE_CD IS NOT NULL THEN
   :BA_RPKG_RSLTD_ITEMS.PKG_TYPE_CD := :GLOBAL.PKG_TYPE_CD ;
   :BA_RPKG_RSLTD_ITEMS.L_PT_PKG_TYPE_DESC := :GLOBAL.PKG_TYPE_DESC;
   :GLOBAL.PKG_TYPE_CD := NULL;
   :GLOBAL.PKG_TYPE_DESC := NULL;
  END IF;
  DESTROY_PARAMETER_LIST(PL_ID);
 ELSE
  STR.DISPALERT('Parameter list '|| PL_NAME ||' already EXISTS!','INFORMATION');
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
END;
```

#### BA_RPKG_RSLTD_ITEMS.PKG_TYPE_CD · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BA_RPKG_RSLTD_ITEMS.PKG_TYPE_CD` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 32 total / 28 active (non-blank, non-comment)
- Built-ins: NAME_IN, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CGFK$CHK_BA_RPKG_RSLTD_ITEM2
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE, STR.DISPARBMSG

```plsql
DECLARE
 PKG_COUNT NUMBER;
BEGIN
 IF :BA_RPKG_RSLTD_ITEMS.PKG_TYPE_CD IS NOT NULL THEN
  SELECT COUNT(*) INTO PKG_COUNT FROM PKG_TYPES WHERE PKG_TYPE_CD = :BA_RPKG_RSLTD_ITEMS.PKG_TYPE_CD AND PKG_TYPE_STATUS = 1;
  IF PKG_COUNT < 1 THEN
   --MESSAGE('لا يوجد وحدة بهذا الرمز. أدخل الرمز السليم');
   --MESSAGE('لا يوجد وحدة بهذا الرمز. أدخل الرمز السليم');
   STR.DISPARBMSG(18,325,'ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  SELECT PKG_TYPE_DESC INTO :BA_RPKG_RSLTD_ITEMS.L_PT_PKG_TYPE_DESC FROM PKG_TYPES WHERE PKG_TYPE_CD = :BA_RPKG_RSLTD_ITEMS.PKG_TYPE_CD;
 END IF;
END;
/* CGFK$VALDIDATE_FK_OVF */
/* Check that foreign key value exists in referenced table */
BEGIN
  IF (name_in('BA_RPKG_RSLTD_ITEMS.PKG_TYPE_CD') IS NOT NULL) THEN
    BEGIN
      CGFK$CHK_BA_RPKG_RSLTD_ITEM2(
        :BA_RPKG_RSLTD_ITEMS.L_PT_PKG_TYPE_DESC      /* MOD: Value in Item :BA_RPKG_RSLTD_ITEMS.L_PT_PKG_TYPE_DESC.                                                                                                                           */
       ,:BA_RPKG_RSLTD_ITEMS.L_PT_PKG_TYPE_STATUS    /* MOD: Value in Item :BA_RPKG_RSLTD_ITEMS.L_PT_PKG_TYPE_STATUS.                                                                                                                         */
       ,:BA_RPKG_RSLTD_ITEMS.PKG_TYPE_CD         );  /* IN : Value in Item :BA_RPKG_RSLTD_ITEMS.PKG_TYPE_CD.                                                                                                                                  */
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

#### BA_RPKG_RSLTD_ITEMS.PKG_TYPE_CD2 · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `BA_RPKG_RSLTD_ITEMS.PKG_TYPE_CD2` · Execution hierarchy: default (Override) · Fire in query: true
- Lines: 6 total / 4 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGLY$WHEN_BUTTON_PRESSED */
/* Replicate default menu functionality */
BEGIN
  go_item('BA_RPKG_RSLTD_ITEMS.PKG_TYPE_CD');
  do_key('List_values');
END;
```

#### BA_RPKG_RSLTD_ITEMS.L_PT_PKG_TYPE_DESC · KEY-LISTVAL

- Level: Item · Owner: `BA_RPKG_RSLTD_ITEMS.L_PT_PKG_TYPE_DESC` · Execution hierarchy: default (Override)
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

#### BA_RPKG_RSLTD_ITEMS.RPKG_WGT · KEY-LISTVAL

- Level: Item · Owner: `BA_RPKG_RSLTD_ITEMS.RPKG_WGT` · Execution hierarchy: default (Override)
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

#### BA_RPKG_RSLTD_ITEMS.RPKG_WGT · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BA_RPKG_RSLTD_ITEMS.RPKG_WGT` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 22 total / 16 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: STR.DISPARBMSG

```plsql
BEGIN
 IF :BA_RPKG_RSLTD_ITEMS.RPKG_WGT <= 0 THEN
  --MESSAGE('الوزن الأصلى المعاد تغليفه يجب أن يكون أكبر من الصفر');
  --MESSAGE('الوزن الأصلى المعاد تغليفه يجب أن يكون أكبر من الصفر');
  STR.DISPARBMSG(18,330,'ERROR');
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
 IF :BA_RPKG_RSLTD_ITEMS.RPKG_WGT - :BA_RPKG_RSLTD_ITEMS.RPKG_WGT2 > :BA_STRG_REQ_ITEM2.PKGS_WGT_BALC THEN
  --MESSAGE('الوزن الأصلى المعاد تغليفه يجب ألا يزيد على رصيد الوزن');
  --MESSAGE('الوزن الأصلى المعاد تغليفه يجب ألا يزيد على رصيد الوزن');
  STR.DISPARBMSG(18,335,'ERROR');
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
 IF :BA_RPKG_RSLTD_ITEMS.RPKG_QTY - :BA_RPKG_RSLTD_ITEMS.RPKG_QTY2 = :BA_STRG_REQ_ITEM2.PKGS_QTY_BALC THEN
  IF :BA_RPKG_RSLTD_ITEMS.RPKG_WGT - :BA_RPKG_RSLTD_ITEMS.RPKG_WGT2 <> :BA_STRG_REQ_ITEM2.PKGS_WGT_BALC THEN
   --MESSAGE('يجب أن يكون الوزن الأصلى المعاد تغليفه مساويا لرصيد الوزن');
   --MESSAGE('يجب أن يكون الوزن الأصلى المعاد تغليفه مساويا لرصيد الوزن');
   STR.DISPARBMSG(18,6,'ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
 END IF;
END;
```

#### BA_RPKG_RSLTD_ITEMS.RSLTD_WGT · KEY-LISTVAL

- Level: Item · Owner: `BA_RPKG_RSLTD_ITEMS.RSLTD_WGT` · Execution hierarchy: default (Override)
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

#### BA_RPKG_RSLTD_ITEMS.RPKG_RMRKS · KEY-LISTVAL

- Level: Item · Owner: `BA_RPKG_RSLTD_ITEMS.RPKG_RMRKS` · Execution hierarchy: default (Override)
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
| CGDV$BA_STRG_REQ_ITEM2_MFST_TY | Valid values for نوع مانفست الباخرة | CGDV$MFST_TYPES | RV_LOW_VALUE → BA_STRG_REQ_ITEM2.MFST_TYPE | BA_STRG_REQ_ITEM2.MFST_TYPE | not in XML (item property `ValidateFromList` absent → default/OLB) | default/OLB |
| CGFK$BA_RPKG_RSLTD_ITEMS_PKG_T | Valid values for وحدة | CGFK$BA_RPKG_RSLTD_ITEMS_PKG_T | L_PT_PKG_TYPE_STATUS → BA_RPKG_RSLTD_ITEMS.L_PT_PKG_TYPE_STATUS; PKG_TYPE_CD → BA_RPKG_RSLTD_ITEMS.PKG_TYPE_CD; L_PT_PKG_TYPE_DESC → BA_RPKG_RSLTD_ITEMS.L_PT_PKG_TYPE_DESC | BA_RPKG_RSLTD_ITEMS.PKG_TYPE_CD | not in XML (item property `ValidateFromList` absent → default/OLB) | default/OLB |
| CGFK$BA_REPKG_REQS_PORT_CD | Valid values for رمــــــــــــز الجمرك | CGFK$BA_REPKG_REQS_PORT_CD | PORT_CD → BA_REPKG_REQS.PORT_CD | BA_REPKG_REQS.PORT_CD | not in XML (item property `ValidateFromList` absent → default/OLB) | default/OLB |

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


#### CGFK$BA_RPKG_RSLTD_ITEMS_PKG_T
- Type: Query · Attached to LOV: yes
- Columns: L_PT_PKG_TYPE_STATUS Number(1), PKG_TYPE_CD Number(3), L_PT_PKG_TYPE_DESC (60)

```sql
SELECT L_PT.PKG_TYPE_STATUS  L_PT_PKG_TYPE_STATUS  /* CG$FK */
      ,L_PT.PKG_TYPE_CD  PKG_TYPE_CD
      ,L_PT.PKG_TYPE_DESC  L_PT_PKG_TYPE_DESC
FROM   PKG_TYPES L_PT
```


#### CGFK$BA_REPKG_REQS_PORT_CD
- Type: Query · Attached to LOV: yes
- Columns: PORT_CD Number(3)

```sql
SELECT BASR.PORT_CD  PORT_CD  /* CG$FK */
      ,BASR.STRG_REQ_NBR  STRG_REQ_NBR
      ,BASR.STRG_REQ_DT  STRG_REQ_DT
      ,BASR.OWNER_NAME  OWNER_NAME
      ,BASR.GOODS_ORIGIN_CD  GOODS_ORIGIN_CD
      ,BASR.STRG_DIRECTION_CD  STRG_DIRECTION_CD
      ,BASR.REQ_STA_CD  STRG_REQ_STA_CD
FROM   BA_STRG_REQS BASR
```



## 8. Canvases & Windows

| Canvas | Type | Window | Size (W×H) | Viewport | Tab pages | Items shown | Subclassed from |
|---|---|---|---|---|---|---|---|
| LSIDE | Content (default) / OLB | default/OLB | – | – | – | 0: – | CIC_OLB.olb:LSIDE |
| EDI_MSG | Content (default) / OLB | default/OLB | – | – | – | 0: – | CIC_OLB.olb:EDI_MSG |
| TITLE | Content (default) / OLB | default/OLB | – | – | – | 0: – | CIC_OLB.olb:TITLE |
| TOOLBAR | Content (default) / OLB | default/OLB | – | – | – | 0: – | CIC_OLB.olb:TOOLBAR |
| CG$PAGE_1 | Content (default) / OLB | CGSO$WINDOW_1 | 8300×6600 | 0×6600 | – | 31: PORT_CD, L_SDP_PORT_NAME, REQ_STA_CD, REPKG_REQ_NBR, REPKG_LOV_BUT, REPKG_REQ_DT, STRG_REQ_NBR, STRG_LOV_BUT, STRG_REQ_DT, OWNER_NAME, GOODS_ORIGIN_CD, STRG_DIRECTION_CD, REPKG_RMRKS, STRD_ITEM_SEQ, STRD_ITEM_LOV, GDS_DESC, ACTL_QTY, PKG_TYPE_CD, PT_PKG_TYPE_DESC, ACTL_WGT, PKGS_QTY_BALC, PKGS_WGT_BALC, RSLTD_ITEM_SEQ, RSLTD_ITEM_DESC, RPKG_QTY, RSLTD_QTY, PKG_TYPE_CD, PKG_TYPE_CD2, L_PT_PKG_TYPE_DESC, RPKG_WGT, RSLTD_WGT | cic_olb.olb:CGSO$CANVAS |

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
| 15 | CG$WHEN_NEW_FORM_INSTANCE | Procedure | 23 / 14 | FORM.KEY-CLRFRM, FORM.WHEN-NEW-FORM-INSTANCE | – | CGBS$SET_QUERY_MODE, CGDV$POPULATE_DYNAMIC_LISTS | CGBS$.SET_RELATIONS, CGTE$OTHER_EXCEPTIONS |
| 16 | CGDV$POPULATE_DYNAMIC_LISTS | Procedure | 34 / 29 | PU CG$WHEN_NEW_FORM_INSTANCE | CREATE_GROUP_FROM_QUERY, DELETE_GROUP, POPULATE_GROUP, POPULATE_LIST | – | – |
| 17 | CGFK$QRY_BA_REPKG_REQS_REPRQ_S | Procedure | 22 / 20 | BA_REPKG_REQS.POST-QUERY | – | – | – |
| 18 | CGFK$CHK_BA_REPKG_REQS_REPRQ_S | Procedure | 22 / 20 | BA_REPKG_REQS.PORT_CD.WHEN-VALIDATE-ITEM | – | – | – |
| 19 | CG$SPSS4200_GLOBALS | Package Spec | 6 / 5 | BA_REPKG_REQS.POST-QUERY, BA_REPKG_REQS.PRE-QUERY, BA_RPKG_RSLTD_ITEMS.POST-QUERY, BA_RPKG_RSLTD_ITEMS.PRE-QUERY, BA_STRG_REQ_ITEM2.POST-QUERY, BA_STRG_REQ_ITEM2.PRE-QUERY | – | – | – |
| 20 | CGFK$QRY_BA_REPKG_REQS_REPRQ_B | Procedure | 32 / 30 | BA_REPKG_REQS.POST-QUERY | – | – | – |
| 21 | CGFK$CHK_BA_REPKG_REQS_REPRQ_B | Procedure | 32 / 30 | BA_REPKG_REQS.PORT_CD.WHEN-VALIDATE-ITEM | – | – | – |
| 22 | CGUV$CHK_REPRQ_PK | Procedure | 29 / 26 | BA_REPKG_REQS.PORT_CD.WHEN-VALIDATE-ITEM, BA_REPKG_REQS.REPKG_REQ_DT.WHEN-VALIDATE-ITEM | – | – | CG$DUMMY |
| 23 | CGFK$CHK_BA_STRG_REQ_ITEM2_SRI | Procedure | 42 / 40 | not referenced in XML code | – | – | CG$DUMMY |
| 24 | CGFK$CHK_BA_STRG_REQ_ITEM2_2 | Procedure | 22 / 20 | not referenced in XML code | – | – | CG$DUMMY |
| 25 | CGFK$CHK_BA_STRG_REQ_ITEM2_3 | Procedure | 30 / 28 | not referenced in XML code | – | – | CG$DUMMY |
| 26 | CGFK$QRY_BA_STRG_REQ_ITEM2_SRI | Procedure | 22 / 20 | BA_STRG_REQ_ITEM2.POST-QUERY | – | – | – |
| 27 | CGFK$CHK_BA_STRG_REQ_ITEM2_4 | Procedure | 22 / 20 | not referenced in XML code | – | – | – |
| 28 | CGFK$CHK_BA_STRG_REQ_ITEM2_5 | Procedure | 30 / 28 | not referenced in XML code | – | – | CG$DUMMY |
| 29 | CGFK$CHK_BA_STRG_REQ_ITEM2_6 | Procedure | 26 / 24 | not referenced in XML code | – | – | CG$DUMMY |
| 30 | CGUV$CHK_SRI_PK | Procedure | 31 / 28 | not referenced in XML code | – | – | CG$DUMMY |
| 31 | CGFK$CHK_BA_RPKG_RSLTD_ITEMS_R | Procedure | 28 / 26 | not referenced in XML code | – | – | CG$DUMMY |
| 32 | CGFK$QRY_BA_RPKG_RSLTD_ITEMS_R | Procedure | 25 / 23 | BA_RPKG_RSLTD_ITEMS.POST-QUERY | – | – | – |
| 33 | CGFK$CHK_BA_RPKG_RSLTD_ITEM2 | Procedure | 25 / 23 | BA_RPKG_RSLTD_ITEMS.PKG_TYPE_CD.WHEN-VALIDATE-ITEM | – | – | – |
| 34 | CGUV$CHK_RRI_PK | Procedure | 33 / 30 | not referenced in XML code | – | – | CG$DUMMY |
| 35 | CGSP$DERIVE_BA_RPKG_RSLTD_ITEM | Procedure | 28 / 26 | not referenced in XML code | – | – | – |
| 36 | CGRI$CHK_BA_REPKG_REQS | Procedure | 35 / 30 | BA_REPKG_REQS.KEY-DELREC | – | – | CG$DUMMY, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE |
| 37 | CGRI$CHK_BA_RPKG_RSLTD_ITEMS | Procedure | 37 / 32 | BA_RPKG_RSLTD_ITEMS.KEY-DELREC | – | – | CG$DUMMY, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE |
| 38 | CGTE$CHECK_CONSTRAINT_VIO | Function | 47 / 39 | BA_REPKG_REQS.ON-ERROR, BA_RPKG_RSLTD_ITEMS.ON-ERROR, BA_STRG_REQ_ITEM2.ON-ERROR | – | – | CGTE$STRIP_CONSTRAINT, CGTE$STRIP_FIRST_ERROR, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH |
| 39 | CGBS$TOGGLE | Procedure | 24 / 15 | FORM.KEY-MENU | – | CGBS$MESSAGE_QUERY_MODE, CGBS$SET_QUERY_MODE | CGBS$.COORD_VISIBLE_BLKS, CGBS$.SET_RELATIONS |
| 40 | CGBS$SET_QUERY_MODE | Procedure | 7 / 5 | PU CG$WHEN_NEW_FORM_INSTANCE, PU CGBS$TOGGLE | – | – | – |
| 41 | CGBS$MESSAGE_QUERY_MODE | Procedure | 11 / 9 | PU CGBS$TOGGLE | – | – | DES$FORM_ERRORS.PUSH |
| 42 | SHOW_BUTTONS | Procedure | 39 / 39 | not referenced in XML code | GO_ITEM, SET_ITEM_PROPERTY | MAKE_ITEMS_REQUIRED | – |
| 43 | EXEC_FUNS | Procedure | 95 / 84 | PU EXECUTE_FUNCTION | ADD_PARAMETER, DO_KEY, GET_PARAMETER_LIST, ID_NULL, RAISE FORM_TRIGGER_FAILURE | ACCEPT_REQ, ADJ_FUNS, DEL_ALL_ITEMS_PROC, SET_REPKG_ORDER_STATUS | ACTIVITY.ADD_ACTIVITY, STR.DISPALERT, STR.DISPARBMSG |
| 44 | ADJ_FUNS | Procedure | 42 / 34 | BA_REPKG_REQS.WHEN-NEW-RECORD-INSTANCE, FORM.KEY-F9, PU EXEC_FUNS, TOOLBAR.FUN_BUT.WHEN-MOUSE-DOWN | GET_RECORD_PROPERTY | – | TMPLT.DISABLE_FUN, TMPLT.ENABLE_FUN, TMPLT.ENB_DIS_FUN_BUT |
| 45 | SET_REPKG_ORDER_STATUS | Procedure | 54 / 47 | BA_REPKG_REQS.ACCEPT.WHEN-BUTTON-PRESSED, BA_REPKG_REQS.CORRECT.WHEN-BUTTON-PRESSED, BA_REPKG_REQS.PRESENT_TO_CUSTOMS.WHEN-BUTTON-PRESSED, BA_REPKG_REQS.REJECT.WHEN-BUTTON-PRESSED, BA_REPKG_REQS.WHEN-NEW-RECORD-INSTANCE, PU EXEC_FUNS | SET_ITEM_PROPERTY | – | INTRFACE.MAKE_BLOCK_FULL_OPERATION, INTRFACE.MAKE_BLOCK_QUERY_ONLY |
| 46 | MAKE_ITEMS_REQUIRED | Procedure | 10 / 10 | BA_REPKG_REQS.WHEN-NEW-RECORD-INSTANCE, PU SHOW_BUTTONS | SET_ITEM_PROPERTY | – | – |
| 47 | ENABLE_STRG_REQ | Procedure | 10 / 10 | BA_REPKG_REQS.WHEN-NEW-RECORD-INSTANCE | GO_ITEM, SET_ITEM_PROPERTY | – | INTRFACE.MAKE_FIELD_ENTRABLE |
| 48 | ENABLE_REPKG_REQ | Procedure | 11 / 11 | BA_REPKG_REQS.WHEN-NEW-RECORD-INSTANCE | GO_ITEM, SET_ITEM_PROPERTY | – | INTRFACE.MAKE_FIELD_ENTRABLE |
| 49 | DEL_ALL_ITEMS_PROC | Procedure | 44 / 39 | PU EXEC_FUNS | CLEAR_BLOCK, EXECUTE_QUERY, GO_BLOCK, COMMIT (DB), RAISE FORM_TRIGGER_FAILURE | – | STR.DISPARBMSG |
| 50 | CALL_STRG_REQ_NBR_LOV | Procedure | 52 / 47 | BA_REPKG_REQS.STRG_LOV_BUT.WHEN-BUTTON-PRESSED, BA_REPKG_REQS.STRG_REQ_NBR.KEY-LISTVAL, BA_REPKG_REQS.STRG_REQ_NBR.WHEN-VALIDATE-ITEM | ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, ID_NULL, RAISE FORM_TRIGGER_FAILURE | – | STR.DISPALERT, STR.DISPARBMSG |
| 51 | CALL_REPKG_REQ_NBR_LOV | Procedure | 35 / 32 | BA_REPKG_REQS.REPKG_LOV_BUT.WHEN-BUTTON-PRESSED, BA_REPKG_REQS.REPKG_REQ_DT.WHEN-NEW-ITEM-INSTANCE, BA_REPKG_REQS.REPKG_REQ_NBR.KEY-LISTVAL | ADD_PARAMETER, CALL_FORM, CLEAR_BLOCK, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, EXECUTE_QUERY, GET_PARAMETER_LIST, ID_NULL, RAISE FORM_TRIGGER_FAILURE | – | STR.DISPALERT |
| 52 | ACCEPT_REQ | Procedure | 79 / 77 | PU EXEC_FUNS | DO_KEY, EXECUTE_QUERY, GO_BLOCK, RAISE FORM_TRIGGER_FAILURE | – | ACTIVITY.ADD_ACTIVITY, CURSOR_RECORD.STRG_REQ_DT, STR.DISPARBMSG |
| 53 | ENABLE_STRD_ITEM | Procedure | 12 / 12 | BA_STRG_REQ_ITEM2.GDS_DESC.WHEN-NEW-ITEM-INSTANCE, BA_STRG_REQ_ITEM2.WHEN-NEW-RECORD-INSTANCE | SET_ITEM_PROPERTY | – | – |
| 54 | CALL_STRD_ITEM_LOV | Procedure | 37 / 34 | BA_STRG_REQ_ITEM2.STRD_ITEM_LOV.WHEN-BUTTON-PRESSED, BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ.KEY-LISTVAL | ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, GO_ITEM, ID_NULL, RAISE FORM_TRIGGER_FAILURE | – | INTRFACE.MAKE_FIELD_ENTRABLE, STR.DISPALERT |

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
    'WHERE  RV_DOMAIN = ''REQUEST_STATUS'' '||
    'ORDER BY  2');
  temp := populate_group(rg_id);
  populate_list('BA_REPKG_REQS.REQ_STA_CD', rg_id);
  delete_group(rg_id);

  rg_id := create_group_from_query('CGDV$DLRG',
    'SELECT RV_MEANING, RV_LOW_VALUE '||
    'FROM   CG_REF_CODES '||
    'WHERE  RV_DOMAIN = ''BA_GDS_ORIGINS'' '||
    'ORDER BY  2');
  temp := populate_group(rg_id);
  populate_list('BA_REPKG_REQS.GOODS_ORIGIN_CD', rg_id);
  delete_group(rg_id);

  rg_id := create_group_from_query('CGDV$DLRG',
    'SELECT RV_MEANING, RV_LOW_VALUE '||
    'FROM   CG_REF_CODES '||
    'WHERE  RV_DOMAIN = ''BA_DIRECTION_TYPES'' '||
    'ORDER BY  2');
  temp := populate_group(rg_id);
  populate_list('BA_REPKG_REQS.STRG_DIRECTION_CD', rg_id);
  delete_group(rg_id);

END;
```

### PU CGFK$QRY_BA_REPKG_REQS_REPRQ_S (Procedure, 22 lines)

```plsql
/* CGFK$QRY_BA_REPKG_REQS_REPRQ_S */
PROCEDURE CGFK$QRY_BA_REPKG_REQS_REPRQ_S(
   P_L_SDP_PORT_NAME IN OUT VARCHAR2      /* Value in Item :BA_REPKG_REQS.L_SDP_PORT_NAME. */
  ,P_PORT_CD         IN     NUMBER  ) IS  /* Value in Item :BA_REPKG_REQS.PORT_CD.         */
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

### PU CGFK$CHK_BA_REPKG_REQS_REPRQ_S (Procedure, 22 lines)

```plsql
/* CGFK$CHK_BA_REPKG_REQS_REPRQ_S */
PROCEDURE CGFK$CHK_BA_REPKG_REQS_REPRQ_S(
   P_L_SDP_PORT_NAME IN OUT VARCHAR2      /* Value in Item :BA_REPKG_REQS.L_SDP_PORT_NAME. */
  ,P_PORT_CD         IN     NUMBER  ) IS  /* Value in Item :BA_REPKG_REQS.PORT_CD.         */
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

### PU CG$SPSS4200_GLOBALS (Package Spec, 6 lines)

```plsql
/* CG$SPSS4200_GLOBALS */
PACKAGE CG$SPSS4200_GLOBALS IS
BA_RPKG_RSLTD_ITEMS_WHERE VARCHAR2(2000) := 'first_time'; /* Block default where clause */
BA_STRG_REQ_ITEM2_WHERE   VARCHAR2(2000) := 'first_time'; /* Block default where clause */
BA_REPKG_REQS_WHERE       VARCHAR2(2000) := 'first_time'; /* Block default where clause */
END;
```

### PU CGFK$QRY_BA_REPKG_REQS_REPRQ_B (Procedure, 32 lines)

```plsql
/* CGFK$QRY_BA_REPKG_REQS_REPRQ_B */
PROCEDURE CGFK$QRY_BA_REPKG_REQS_REPRQ_B(
   P_STRG_DIRECTION_CD IN OUT NUMBER        /* Value in Item :BA_REPKG_REQS.STRG_DIRECTION_CD. */
  ,P_GOODS_ORIGIN_CD   IN OUT NUMBER        /* Value in Item :BA_REPKG_REQS.GOODS_ORIGIN_CD.   */
  ,P_OWNER_NAME        IN OUT VARCHAR2      /* Value in Item :BA_REPKG_REQS.OWNER_NAME.        */
  ,P_PORT_CD           IN     NUMBER        /* Value in Item :BA_REPKG_REQS.PORT_CD.           */
  ,P_STRG_REQ_DT       IN     DATE          /* Value in Item :BA_REPKG_REQS.STRG_REQ_DT.       */
  ,P_STRG_REQ_NBR      IN     NUMBER  ) IS  /* Value in Item :BA_REPKG_REQS.STRG_REQ_NBR.      */
/* Query foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT BASR.OWNER_NAME
            ,BASR.GOODS_ORIGIN_CD
            ,BASR.STRG_DIRECTION_CD
      FROM   BA_STRG_REQS BASR
      WHERE  BASR.STRG_REQ_NBR = P_STRG_REQ_NBR
      AND    BASR.STRG_REQ_DT = P_STRG_REQ_DT
      AND    BASR.PORT_CD = P_PORT_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_OWNER_NAME
          , P_GOODS_ORIGIN_CD
          , P_STRG_DIRECTION_CD;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGFK$CHK_BA_REPKG_REQS_REPRQ_B (Procedure, 32 lines)

```plsql
/* CGFK$CHK_BA_REPKG_REQS_REPRQ_B */
PROCEDURE CGFK$CHK_BA_REPKG_REQS_REPRQ_B(
   P_STRG_DIRECTION_CD IN OUT NUMBER        /* Value in Item :BA_REPKG_REQS.STRG_DIRECTION_CD. */
  ,P_GOODS_ORIGIN_CD   IN OUT NUMBER        /* Value in Item :BA_REPKG_REQS.GOODS_ORIGIN_CD.   */
  ,P_OWNER_NAME        IN OUT VARCHAR2      /* Value in Item :BA_REPKG_REQS.OWNER_NAME.        */
  ,P_PORT_CD           IN     NUMBER        /* Value in Item :BA_REPKG_REQS.PORT_CD.           */
  ,P_STRG_REQ_DT       IN     DATE          /* Value in Item :BA_REPKG_REQS.STRG_REQ_DT.       */
  ,P_STRG_REQ_NBR      IN     NUMBER  ) IS  /* Value in Item :BA_REPKG_REQS.STRG_REQ_NBR.      */
/* Validate foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT BASR.OWNER_NAME
            ,BASR.GOODS_ORIGIN_CD
            ,BASR.STRG_DIRECTION_CD
      FROM   BA_STRG_REQS BASR
      WHERE  BASR.STRG_REQ_NBR = P_STRG_REQ_NBR
      AND    BASR.STRG_REQ_DT = P_STRG_REQ_DT
      AND    BASR.PORT_CD = P_PORT_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_OWNER_NAME
          , P_GOODS_ORIGIN_CD
          , P_STRG_DIRECTION_CD;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGUV$CHK_REPRQ_PK (Procedure, 29 lines)

```plsql
/* CGUV$CHK_REPRQ_PK */
PROCEDURE CGUV$CHK_REPRQ_PK(
   P_PORT_CD       IN NUMBER      /* Item value */
  ,P_REPKG_REQ_DT  IN DATE        /* Item value */
  ,P_REPKG_REQ_NBR IN NUMBER) IS  /* Item value */
/* Check uniqueness against primary/unique constraint        */
/* Note : NO_DATA_FOUND exception handled by calling trigger */
  CG$DUMMY VARCHAR2(1);
BEGIN
    DECLARE
      CURSOR C IS
        SELECT  '1'
        FROM    BA_REPKG_REQS
        WHERE   (REPKG_REQ_NBR = P_REPKG_REQ_NBR OR
                 (REPKG_REQ_NBR IS NULL AND
                 P_REPKG_REQ_NBR IS NULL ))
        AND     REPKG_REQ_DT = P_REPKG_REQ_DT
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

### PU CGFK$CHK_BA_STRG_REQ_ITEM2_SRI (Procedure, 42 lines)

```plsql
/* CGFK$CHK_BA_STRG_REQ_ITEM2_SRI */
PROCEDURE CGFK$CHK_BA_STRG_REQ_ITEM2_SRI(
   P_MFST_NBR    IN NUMBER      /* Value in Item :BA_STRG_REQ_ITEM2.MFST_NBR.    */
  ,P_PORT_CD     IN NUMBER      /* Value in Item :BA_STRG_REQ_ITEM2.PORT_CD.     */
  ,P_BL_SEQ      IN NUMBER      /* Value in Item :BA_STRG_REQ_ITEM2.BL_SEQ.      */
  ,P_BL_ITEM_SEQ IN NUMBER      /* Value in Item :BA_STRG_REQ_ITEM2.BL_ITEM_SEQ. */
  ,P_MFST_TYPE   IN NUMBER      /* Value in Item :BA_STRG_REQ_ITEM2.MFST_TYPE.   */
  ,P_MFST_DT     IN DATE  ) IS  /* Value in Item :BA_STRG_REQ_ITEM2.MFST_DT.     */
/* Validate foreign key value/query lookup data. */
  CG$DUMMY VARCHAR2(1);
BEGIN
  DECLARE
    CURSOR C IS
      SELECT  '1'
      FROM   VSSL_BL_ITEMS
      WHERE  (MFST_DT = P_MFST_DT OR
             (MFST_DT IS NULL AND
              P_MFST_DT IS NULL ))
      AND    (MFST_TYPE = P_MFST_TYPE OR
             (MFST_TYPE IS NULL AND
              P_MFST_TYPE IS NULL ))
      AND    (ITEM_SEQ = P_BL_ITEM_SEQ OR
             (ITEM_SEQ IS NULL AND
              P_BL_ITEM_SEQ IS NULL ))
      AND    (BL_SEQ = P_BL_SEQ OR
             (BL_SEQ IS NULL AND
              P_BL_SEQ IS NULL ))
      AND    PORT_CD = P_PORT_CD
      AND    (MFST_NBR = P_MFST_NBR OR
             (MFST_NBR IS NULL AND
              P_MFST_NBR IS NULL ));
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

### PU CGFK$CHK_BA_STRG_REQ_ITEM2_2 (Procedure, 22 lines)

```plsql
/* CGFK$CHK_BA_STRG_REQ_ITEM2_2 */
PROCEDURE CGFK$CHK_BA_STRG_REQ_ITEM2_2(
   P_GDS_TYPE_CD IN NUMBER) IS  /* Value in Item :BA_STRG_REQ_ITEM2.GDS_TYPE_CD. */
/* Validate foreign key value/query lookup data. */
  CG$DUMMY VARCHAR2(1);
BEGIN
  DECLARE
    CURSOR C IS
      SELECT  '1'
      FROM   SEA_GOODS_TYPES
      WHERE  GDS_TYPE_CD = P_GDS_TYPE_CD;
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

### PU CGFK$CHK_BA_STRG_REQ_ITEM2_3 (Procedure, 30 lines)

```plsql
/* CGFK$CHK_BA_STRG_REQ_ITEM2_3 */
PROCEDURE CGFK$CHK_BA_STRG_REQ_ITEM2_3(
   P_PORT_CD       IN NUMBER      /* Value in Item :BA_STRG_REQ_ITEM2.PORT_CD.       */
  ,P_REPKG_REQ_DT  IN DATE        /* Value in Item :BA_STRG_REQ_ITEM2.REPKG_REQ_DT.  */
  ,P_REPKG_REQ_NBR IN NUMBER) IS  /* Value in Item :BA_STRG_REQ_ITEM2.REPKG_REQ_NBR. */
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
      AND    (REPKG_REQ_DT = P_REPKG_REQ_DT OR
             (REPKG_REQ_DT IS NULL AND
              P_REPKG_REQ_DT IS NULL ))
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

### PU CGFK$QRY_BA_STRG_REQ_ITEM2_SRI (Procedure, 22 lines)

```plsql
/* CGFK$QRY_BA_STRG_REQ_ITEM2_SRI */
PROCEDURE CGFK$QRY_BA_STRG_REQ_ITEM2_SRI(
   P_PT_PKG_TYPE_DESC IN OUT VARCHAR2      /* Value in Item :BA_STRG_REQ_ITEM2.PT_PKG_TYPE_DESC. */
  ,P_PKG_TYPE_CD      IN     NUMBER  ) IS  /* Value in Item :BA_STRG_REQ_ITEM2.PKG_TYPE_CD.      */
/* Query foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT PT.PKG_TYPE_DESC
      FROM   PKG_TYPES PT
      WHERE  PT.PKG_TYPE_CD = P_PKG_TYPE_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_PT_PKG_TYPE_DESC;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGFK$CHK_BA_STRG_REQ_ITEM2_4 (Procedure, 22 lines)

```plsql
/* CGFK$CHK_BA_STRG_REQ_ITEM2_4 */
PROCEDURE CGFK$CHK_BA_STRG_REQ_ITEM2_4(
   P_PT_PKG_TYPE_DESC IN OUT VARCHAR2      /* Value in Item :BA_STRG_REQ_ITEM2.PT_PKG_TYPE_DESC. */
  ,P_PKG_TYPE_CD      IN     NUMBER  ) IS  /* Value in Item :BA_STRG_REQ_ITEM2.PKG_TYPE_CD.      */
/* Validate foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT PT.PKG_TYPE_DESC
      FROM   PKG_TYPES PT
      WHERE  PT.PKG_TYPE_CD = P_PKG_TYPE_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_PT_PKG_TYPE_DESC;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGFK$CHK_BA_STRG_REQ_ITEM2_5 (Procedure, 30 lines)

```plsql
/* CGFK$CHK_BA_STRG_REQ_ITEM2_5 */
PROCEDURE CGFK$CHK_BA_STRG_REQ_ITEM2_5(
   P_STRG_REQ_DT    IN DATE        /* Value in Item :BA_STRG_REQ_ITEM2.STRG_REQ_DT.    */
  ,P_PORT_CD        IN NUMBER      /* Value in Item :BA_STRG_REQ_ITEM2.PORT_CD.        */
  ,P_STRG_REQ_NBR   IN NUMBER      /* Value in Item :BA_STRG_REQ_ITEM2.STRG_REQ_NBR.   */
  ,P_STRD_CNTNR_SEQ IN NUMBER) IS  /* Value in Item :BA_STRG_REQ_ITEM2.STRD_CNTNR_SEQ. */
/* Validate foreign key value/query lookup data. */
  CG$DUMMY VARCHAR2(1);
BEGIN
  DECLARE
    CURSOR C IS
      SELECT  '1'
      FROM   BA_STRG_CNTNRS
      WHERE  (STRD_CNTNR_SEQ = P_STRD_CNTNR_SEQ OR
             (STRD_CNTNR_SEQ IS NULL AND
              P_STRD_CNTNR_SEQ IS NULL ))
      AND    STRG_REQ_NBR = P_STRG_REQ_NBR
      AND    PORT_CD = P_PORT_CD
      AND    STRG_REQ_DT = P_STRG_REQ_DT;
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

### PU CGFK$CHK_BA_STRG_REQ_ITEM2_6 (Procedure, 26 lines)

```plsql
/* CGFK$CHK_BA_STRG_REQ_ITEM2_6 */
PROCEDURE CGFK$CHK_BA_STRG_REQ_ITEM2_6(
   P_PORT_CD      IN NUMBER      /* Value in Item :BA_STRG_REQ_ITEM2.PORT_CD.      */
  ,P_STRG_REQ_DT  IN DATE        /* Value in Item :BA_STRG_REQ_ITEM2.STRG_REQ_DT.  */
  ,P_STRG_REQ_NBR IN NUMBER) IS  /* Value in Item :BA_STRG_REQ_ITEM2.STRG_REQ_NBR. */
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

### PU CGFK$CHK_BA_RPKG_RSLTD_ITEMS_R (Procedure, 28 lines)

```plsql
/* CGFK$CHK_BA_RPKG_RSLTD_ITEMS_R */
PROCEDURE CGFK$CHK_BA_RPKG_RSLTD_ITEMS_R(
   P_STRD_ITEM_SEQ IN NUMBER      /* Value in Item :BA_RPKG_RSLTD_ITEMS.STRD_ITEM_SEQ. */
  ,P_PORT_CD       IN NUMBER      /* Value in Item :BA_RPKG_RSLTD_ITEMS.PORT_CD.       */
  ,P_STRG_REQ_DT   IN DATE        /* Value in Item :BA_RPKG_RSLTD_ITEMS.STRG_REQ_DT.   */
  ,P_STRG_REQ_NBR  IN NUMBER) IS  /* Value in Item :BA_RPKG_RSLTD_ITEMS.STRG_REQ_NBR.  */
/* Validate foreign key value/query lookup data. */
  CG$DUMMY VARCHAR2(1);
BEGIN
  DECLARE
    CURSOR C IS
      SELECT  '1'
      FROM   BA_STRG_REQ_ITEMS
      WHERE  STRG_REQ_NBR = P_STRG_REQ_NBR
      AND    STRG_REQ_DT = P_STRG_REQ_DT
      AND    PORT_CD = P_PORT_CD
      AND    STRD_ITEM_SEQ = P_STRD_ITEM_SEQ;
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

### PU CGFK$QRY_BA_RPKG_RSLTD_ITEMS_R (Procedure, 25 lines)

```plsql
/* CGFK$QRY_BA_RPKG_RSLTD_ITEMS_R */
PROCEDURE CGFK$QRY_BA_RPKG_RSLTD_ITEMS_R(
   P_L_PT_PKG_TYPE_DESC   IN OUT VARCHAR2      /* Value in Item :BA_RPKG_RSLTD_ITEMS.L_PT_PKG_TYPE_DESC.   */
  ,P_L_PT_PKG_TYPE_STATUS IN OUT NUMBER        /* Value in Item :BA_RPKG_RSLTD_ITEMS.L_PT_PKG_TYPE_STATUS. */
  ,P_PKG_TYPE_CD          IN     NUMBER  ) IS  /* Value in Item :BA_RPKG_RSLTD_ITEMS.PKG_TYPE_CD.          */
/* Query foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT L_PT.PKG_TYPE_STATUS
            ,L_PT.PKG_TYPE_DESC
      FROM   PKG_TYPES L_PT
      WHERE  L_PT.PKG_TYPE_CD = P_PKG_TYPE_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_L_PT_PKG_TYPE_STATUS
          , P_L_PT_PKG_TYPE_DESC;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGFK$CHK_BA_RPKG_RSLTD_ITEM2 (Procedure, 25 lines)

```plsql
/* CGFK$CHK_BA_RPKG_RSLTD_ITEM2 */
PROCEDURE CGFK$CHK_BA_RPKG_RSLTD_ITEM2(
   P_L_PT_PKG_TYPE_DESC   IN OUT VARCHAR2      /* Value in Item :BA_RPKG_RSLTD_ITEMS.L_PT_PKG_TYPE_DESC.   */
  ,P_L_PT_PKG_TYPE_STATUS IN OUT NUMBER        /* Value in Item :BA_RPKG_RSLTD_ITEMS.L_PT_PKG_TYPE_STATUS. */
  ,P_PKG_TYPE_CD          IN     NUMBER  ) IS  /* Value in Item :BA_RPKG_RSLTD_ITEMS.PKG_TYPE_CD.          */
/* Validate foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT L_PT.PKG_TYPE_STATUS
            ,L_PT.PKG_TYPE_DESC
      FROM   PKG_TYPES L_PT
      WHERE  L_PT.PKG_TYPE_CD = P_PKG_TYPE_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_L_PT_PKG_TYPE_STATUS
          , P_L_PT_PKG_TYPE_DESC;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGUV$CHK_RRI_PK (Procedure, 33 lines)

```plsql
/* CGUV$CHK_RRI_PK */
PROCEDURE CGUV$CHK_RRI_PK(
   P_RSLTD_ITEM_SEQ IN NUMBER      /* Item value */
  ,P_PORT_CD        IN NUMBER      /* Item value */
  ,P_STRG_REQ_DT    IN DATE        /* Item value */
  ,P_STRG_REQ_NBR   IN NUMBER      /* Item value */
  ,P_STRD_ITEM_SEQ  IN NUMBER) IS  /* Item value */
/* Check uniqueness against primary/unique constraint        */
/* Note : NO_DATA_FOUND exception handled by calling trigger */
  CG$DUMMY VARCHAR2(1);
BEGIN
    DECLARE
      CURSOR C IS
        SELECT  '1'
        FROM    BA_RPKG_RSLTD_ITEMS
        WHERE   STRD_ITEM_SEQ = P_STRD_ITEM_SEQ
        AND     STRG_REQ_NBR = P_STRG_REQ_NBR
        AND     STRG_REQ_DT = P_STRG_REQ_DT
        AND     PORT_CD = P_PORT_CD
        AND     (RSLTD_ITEM_SEQ = P_RSLTD_ITEM_SEQ OR
                 (RSLTD_ITEM_SEQ IS NULL AND
                 P_RSLTD_ITEM_SEQ IS NULL ));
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

### PU CGSP$DERIVE_BA_RPKG_RSLTD_ITEM (Procedure, 28 lines)

```plsql
/* CGSP$DERIVE_BA_RPKG_RSLTD_ITEM */
PROCEDURE CGSP$DERIVE_BA_RPKG_RSLTD_ITEM(
   P_RSLTD_ITEM_SEQ IN OUT NUMBER      /* Target Item                                      */
  ,P_PORT_CD        IN     NUMBER      /* Value in Item :BA_RPKG_RSLTD_ITEMS.PORT_CD       */
  ,P_STRG_REQ_DT    IN     DATE        /* Value in Item :BA_RPKG_RSLTD_ITEMS.STRG_REQ_DT   */
  ,P_STRG_REQ_NBR   IN     NUMBER      /* Value in Item :BA_RPKG_RSLTD_ITEMS.STRG_REQ_NBR  */
  ,P_STRD_ITEM_SEQ  IN     NUMBER) IS  /* Value in Item :BA_RPKG_RSLTD_ITEMS.STRD_ITEM_SEQ */
/* Derive the next sequence within parent, by performing query on base table */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT nvl(max(RSLTD_ITEM_SEQ),0) + 1
      FROM   BA_RPKG_RSLTD_ITEMS
      WHERE  nvl(STRD_ITEM_SEQ, 1) = nvl(P_STRD_ITEM_SEQ, 1)
      AND    nvl(STRG_REQ_NBR, 1) = nvl(P_STRG_REQ_NBR, 1)
      AND    nvl(STRG_REQ_DT, '01-01-1999') = nvl(P_STRG_REQ_DT, '01-01-1999')
      AND    nvl(PORT_CD, 1) = nvl(P_PORT_CD, 1);
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_RSLTD_ITEM_SEQ;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGRI$CHK_BA_REPKG_REQS (Procedure, 35 lines)

```plsql
/* CGRI$CHK_BA_REPKG_REQS */
PROCEDURE CGRI$CHK_BA_REPKG_REQS(
   P_CHECK_BOTH    IN BOOLEAN      /* Check FKs validated in BOTH (client/server)? */
  ,P_REPKG_REQ_NBR IN NUMBER       /* Item value                                   */
  ,P_REPKG_REQ_DT  IN DATE         /* Item value                                   */
  ,P_PORT_CD       IN NUMBER ) IS  /* Item value                                   */
/* Validate that the deletion of the record is permitted    */
/* by checking for the existence of rows in related tables. */
  CG$DUMMY VARCHAR2(1);  /* Dummy variable */
BEGIN
  /* Deletion of BA_REPKG_REQS prevented if BA_STRG_REQ_ITEMS records exist */
  /* Foreign key(s): SRI_REPRQ_FK                                           */
  DECLARE
    CURSOR C IS
      SELECT  '1'
      FROM    BA_STRG_REQ_ITEMS SRI
      WHERE   (SRI.REPKG_REQ_NBR = P_REPKG_REQ_NBR OR
              (SRI.REPKG_REQ_NBR IS NULL AND
               P_REPKG_REQ_NBR IS NULL ))
      AND     (SRI.REPKG_REQ_DT = P_REPKG_REQ_DT OR
              (SRI.REPKG_REQ_DT IS NULL AND
               P_REPKG_REQ_DT IS NULL ))
      AND     SRI.PORT_CD = P_PORT_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    CG$DUMMY;
    IF C%FOUND THEN
      CLOSE C;
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists', 'BA_REPKG_REQS','BA_STRG_REQ_ITEMS' ), 'E', 'OFG', 5);
      Des$Form_errors.RAISE_FAILURE;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGRI$CHK_BA_RPKG_RSLTD_ITEMS (Procedure, 37 lines)

```plsql
/* CGRI$CHK_BA_RPKG_RSLTD_ITEMS */
PROCEDURE CGRI$CHK_BA_RPKG_RSLTD_ITEMS(
   P_CHECK_BOTH     IN BOOLEAN      /* Check FKs validated in BOTH (client/server)? */
  ,P_RSLTD_ITEM_SEQ IN NUMBER       /* Item value                                   */
  ,P_STRD_ITEM_SEQ  IN NUMBER       /* Item value                                   */
  ,P_STRG_REQ_NBR   IN NUMBER       /* Item value                                   */
  ,P_STRG_REQ_DT    IN DATE         /* Item value                                   */
  ,P_PORT_CD        IN NUMBER ) IS  /* Item value                                   */
/* Validate that the deletion of the record is permitted    */
/* by checking for the existence of rows in related tables. */
  CG$DUMMY VARCHAR2(1);  /* Dummy variable */
BEGIN
  /* Deletion of BA_RPKG_RSLTD_ITEMS prevented if BA_OUT_ITEMS records exist */
  /* Foreign key(s): OTI_RRI_FK                                              */
  DECLARE
    CURSOR C IS
      SELECT  '1'
      FROM    BA_OUT_ITEMS OTI
      WHERE   (OTI.RSLTD_ITEM_SEQ = P_RSLTD_ITEM_SEQ OR
              (OTI.RSLTD_ITEM_SEQ IS NULL AND
               P_RSLTD_ITEM_SEQ IS NULL ))
      AND     OTI.STRD_ITEM_SEQ = P_STRD_ITEM_SEQ
      AND     OTI.STRG_REQ_NBR = P_STRG_REQ_NBR
      AND     OTI.STRG_REQ_DT = P_STRG_REQ_DT
      AND     OTI.PORT_CD = P_PORT_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    CG$DUMMY;
    IF C%FOUND THEN
      CLOSE C;
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists', 'BA_RPKG_RSLTD_ITEMS','BA_OUT_ITEMS' ), 'E', 'OFG', 5);
      Des$Form_errors.RAISE_FAILURE;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGTE$CHECK_CONSTRAINT_VIO (Function, 47 lines)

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
    IF (constraint_name = 'REPRQ_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'REPKG_REQ_NBR,REPKG_REQ_DT,PORT_CD' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'SDP_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'رمز المنفذ' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'BASR_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'STRG_REQ_NBR,STRG_REQ_DT,PORT_CD' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'SRI_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'مسلســـــــــــــــــــل,رقم طلب التخزين' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'PT_PK') THEN
      Des$Form_errors.PUSH('هل السجل مدخل مسبقاً - أعد إدخال سجل جديد', 'E', 'OFG', 0);
    ELSIF (constraint_name = 'RRI_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'مسلسل الصنف بطلب التخزين,رقم طلب التخزين' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'PT_PK') THEN
      Des$Form_errors.PUSH('هل السجل مدخل مسبقاً - أعد إدخال سجل جديد', 'E', 'OFG', 0);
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

### PU SHOW_BUTTONS (Procedure, 39 lines)

```plsql
PROCEDURE SHOW_BUTTONS IS
 JOB_ID NUMBER;
 REQ_STA_CD NUMBER;
BEGIN
 JOB_ID := :PARAMETER.P_JOB_ID;
 REQ_STA_CD := :BA_REPKG_REQS.REQ_STA_CD;
 MAKE_ITEMS_REQUIRED(FALSE);
 GO_ITEM('BA_REPKG_REQS.REPKG_RMRKS');
 MAKE_ITEMS_REQUIRED(TRUE);
 SET_ITEM_PROPERTY('BA_REPKG_REQS.PRESENT_TO_CUSTOMS',ENABLED,PROPERTY_FALSE);
 SET_ITEM_PROPERTY('BA_REPKG_REQS.REJECT',ENABLED,PROPERTY_FALSE);
 SET_ITEM_PROPERTY('BA_REPKG_REQS.ACCEPT',ENABLED,PROPERTY_FALSE);
 SET_ITEM_PROPERTY('BA_REPKG_REQS.CORRECT',ENABLED,PROPERTY_FALSE);
 SET_ITEM_PROPERTY('BA_REPKG_REQS.CANCEL_ALL_RSLTD_ITEMS',ENABLED,PROPERTY_FALSE);
 IF :SYSTEM.RECORD_STATUS IN ('CHANGED','QUERY') THEN
  IF REQ_STA_CD = 1 THEN
   IF :PARAMETER.P_USER_TYPE = 3 OR JOB_ID = 1 OR JOB_ID = 2 THEN
    SET_ITEM_PROPERTY('BA_REPKG_REQS.PRESENT_TO_CUSTOMS',ENABLED,PROPERTY_TRUE);
    SET_ITEM_PROPERTY('BA_REPKG_REQS.CANCEL_ALL_RSLTD_ITEMS',ENABLED,PROPERTY_TRUE);
   END IF;
  ELSIF REQ_STA_CD = 2 THEN
   IF JOB_ID = 2 OR JOB_ID = 1 THEN
    SET_ITEM_PROPERTY('BA_REPKG_REQS.REJECT',ENABLED,PROPERTY_TRUE);
    SET_ITEM_PROPERTY('BA_REPKG_REQS.ACCEPT',ENABLED,PROPERTY_TRUE);
   END IF;
  ELSIF REQ_STA_CD = 3 THEN
   IF :PARAMETER.P_USER_TYPE = 3 OR JOB_ID = 1 OR JOB_ID = 2 THEN
    SET_ITEM_PROPERTY('BA_REPKG_REQS.PRESENT_TO_CUSTOMS',ENABLED,PROPERTY_TRUE);
    SET_ITEM_PROPERTY('BA_REPKG_REQS.CANCEL_ALL_RSLTD_ITEMS',ENABLED,PROPERTY_TRUE);
   END IF;
  ELSIF REQ_STA_CD = 4 THEN
   IF JOB_ID = 1 THEN
    SET_ITEM_PROPERTY('BA_REPKG_REQS.CORRECT',ENABLED,PROPERTY_TRUE);
   END IF;
  END IF;
 ELSE
  GO_ITEM('BA_REPKG_REQS.REPKG_REQ_NBR');
 END IF;
END;
```

### PU EXEC_FUNS (Procedure, 95 lines)

```plsql
PROCEDURE exec_funs(f_code IN VARCHAR2) IS
 RSLTD_ITEM_COUNT NUMBER;
 ALERT_RET NUMBER;
 RET NUMBER;
 PL_ID PARAMLIST;
 pl_name      VARCHAR2(100) := 'TMPLT_MOD_CALL';
 ACTV_RET BOOLEAN;
 PKEY VARCHAR2(200);
BEGIN
 PKEY := :BA_REPKG_REQS.PORT_CD || '!' || :BA_REPKG_REQS.REPKG_REQ_NBR || '!' || :BA_REPKG_REQS.REPKG_REQ_DT;
 :GLOBAL.FROM_EXEC_FUNS := 1;
 IF F_CODE = 'DEL_ALL' THEN
  :PARAMETER.P_CURRENT_ITEM := 'BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ';
  DEL_ALL_ITEMS_PROC;
 ELSIF F_CODE = 'TRNFR2REVIEW' THEN
  --ALERT_RET := STR.DISPALERT('هل أنت متأكد من أنك ترغب في عرض الطلب على الجمرك؟','USR_CONFIRM');
  ALERT_RET := STR.DISPARBMSG(18,101,'CONFIRM');
  IF ALERT_RET = ALERT_BUTTON2 THEN
   RETURN;
  END IF;
  SELECT COUNT(*) INTO RSLTD_ITEM_COUNT FROM BA_RPKG_RSLTD_ITEMS
  WHERE PORT_CD = :BA_REPKG_REQS.PORT_CD AND STRD_ITEM_SEQ = :BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ
  AND STRG_REQ_NBR = :BA_REPKG_REQS.STRG_REQ_NBR AND STRG_REQ_DT = :BA_REPKG_REQS.STRG_REQ_DT;
  IF RSLTD_ITEM_COUNT = 0 THEN
   --MESSAGE('لا يوجد أصناف إعادة تغليف بالطلب');
   --MESSAGE('لا يوجد أصناف إعادة تغليف بالطلب');
   STR.DISPARBMSG(18,265,'ERROR');
  ELSE
   :BA_REPKG_REQS.REQ_STA_CD := 2;
   ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,10,4,PKEY);
   IF ACTV_RET = FALSE THEN
    RAISE FORM_TRIGGER_FAILURE;
   END IF;
   DO_KEY('COMMIT_FORM');
  END IF;
 ELSIF F_CODE = 'REJECT_REQ' THEN
  --ALERT_RET := STR.DISPALERT('هل أنت متأكد من رفضك للطلب؟','USR_CONFIRM');
  ALERT_RET := STR.DISPARBMSG(18,102,'CONFIRM');
  IF ALERT_RET = ALERT_BUTTON2 THEN
   RETURN;
  END IF;
  :BA_REPKG_REQS.REQ_STA_CD := 3;
  ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,10,5,PKEY);
  IF ACTV_RET = FALSE THEN
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  DO_KEY('COMMIT_FORM');
 ELSIF F_CODE = 'ACCEPT_REQ' THEN
  --ALERT_RET := STR.DISPALERT('هل أنت متأكد من قبولك للطلب؟','USR_CONFIRM');
  ALERT_RET := STR.DISPARBMSG(18,103,'CONFIRM');
  IF ALERT_RET = ALERT_BUTTON2 THEN
   RETURN;
  END IF;
  ACCEPT_REQ;
 ELSIF F_CODE = 'CRRCT_REQ' THEN
  --ALERT_RET := STR.DISPALERT('هل أنت متأكد من أنك ترغب فى تصحيح الطلب المعتمد؟','USR_CONFIRM');
  ALERT_RET := STR.DISPARBMSG(18,215,'CONFIRM');
  IF ALERT_RET = ALERT_BUTTON2 THEN
   RETURN;
  END IF;
  :BA_REPKG_REQS.REQ_STA_CD := 2;
  ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,10,8,PKEY);
  IF ACTV_RET = FALSE THEN
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  DO_KEY('COMMIT_FORM');


ELSIF F_CODE = 'PRINT_REQ' THEN
       pl_id := Get_Parameter_List(pl_name);
       IF NOT Id_Null(pl_id) THEN
       ADD_PARAMETER(PL_ID, 'P_PORT_CD', TEXT_PARAMETER,:BA_REPKG_REQS.PORT_CD);
	 Add_Parameter(pl_id, 'P_REQ_NBR', TEXT_PARAMETER, :BA_REPKG_REQS.REPKG_REQ_NBR);
	 Add_Parameter(pl_id, 'P_REQ_DT' , TEXT_PARAMETER, TO_CHAR(:BA_REPKG_REQS.REPKG_REQ_DT,'MI-MM-RRRR'));
       ELSE
         ret := Str.DispAlert('Parameter list '||pl_name||' NOT EXIST! INTERNAL ERROR','INFORMATION');
         RAISE Form_Trigger_Failure;
       END IF;

 ELSIF F_CODE = 'OPEN_OUT_ITEMS' OR F_CODE = 'OPEN_IN_ITEMS' THEN
  PL_ID := GET_PARAMETER_LIST('TMPLT_MOD_CALL');
  IF ID_NULL(PL_ID) THEN
   STR.DISPALERT('Error FIND parameter list TMPLT_MOD_CALL', 'SYSTEM_ERROR');
   RETURN;
  END IF;
  ADD_PARAMETER(PL_ID,'P_PORT_CD',TEXT_PARAMETER,:BA_REPKG_REQS.PORT_CD);
  ADD_PARAMETER(PL_ID,'P_REQ_NBR',TEXT_PARAMETER,:BA_REPKG_REQS.STRG_REQ_NBR);
  ADD_PARAMETER(PL_ID,'P_REQ_DT' ,TEXT_PARAMETER,:BA_REPKG_REQS.STRG_REQ_DT);

 END IF;
 ADJ_FUNS;
 --SHOW_BUTTONS;
 SET_REPKG_ORDER_STATUS;
 :GLOBAL.FROM_EXEC_FUNS := 0;
END;
```

### PU ADJ_FUNS (Procedure, 42 lines)

```plsql
PROCEDURE adj_funs IS
 JOB_ID NUMBER;
 REQ_STA_CD NUMBER;
BEGIN
 JOB_ID := :PARAMETER.P_JOB_ID;
 REQ_STA_CD := :BA_REPKG_REQS.REQ_STA_CD;
 TMPLT.DISABLE_FUN('TRNFR2REVIEW');
 TMPLT.DISABLE_FUN('REJECT_REQ');
 TMPLT.DISABLE_FUN('ACCEPT_REQ');
 TMPLT.DISABLE_FUN('CRRCT_REQ');
 TMPLT.DISABLE_FUN('DEL_ALL');
 TMPLT.DISABLE_FUN('OPEN_OUT_ITEMS');
 TMPLT.DISABLE_FUN('OPEN_IN_ITEMS');
 IF GET_RECORD_PROPERTY(1,'BA_REPKG_REQS',STATUS) IN ('CHANGED','QUERY') THEN
  IF :BA_REPKG_REQS.GOODS_ORIGIN_CD = 1 THEN
   TMPLT.ENABLE_FUN('OPEN_OUT_ITEMS');
  ELSE
   TMPLT.ENABLE_FUN('OPEN_IN_ITEMS');
  END IF;
  IF REQ_STA_CD = 1 THEN
--   IF :PARAMETER.P_USER_TYPE = 3 OR JOB_ID = 1 OR JOB_ID = 2 THEN
    TMPLT.ENABLE_FUN('TRNFR2REVIEW');
    TMPLT.ENABLE_FUN('DEL_ALL');
--   END IF;
  ELSIF REQ_STA_CD = 2 THEN
--   IF JOB_ID = 2 OR JOB_ID = 1 THEN
    TMPLT.ENABLE_FUN('REJECT_REQ');
    TMPLT.ENABLE_FUN('ACCEPT_REQ');
--   END IF;
  ELSIF REQ_STA_CD = 3 THEN
--   IF :PARAMETER.P_USER_TYPE = 3 OR JOB_ID = 1 OR JOB_ID = 2 THEN
    TMPLT.ENABLE_FUN('TRNFR2REVIEW');
    TMPLT.ENABLE_FUN('DEL_ALL');
--   END IF;
  ELSIF REQ_STA_CD = 4 THEN
--   IF JOB_ID = 1 THEN
    TMPLT.ENABLE_FUN('CRRCT_REQ');
--   END IF;
  END IF;
 END IF;
 TMPLT.ENB_DIS_FUN_BUT;
END;
```

### PU SET_REPKG_ORDER_STATUS (Procedure, 54 lines)

```plsql
PROCEDURE SET_REPKG_ORDER_STATUS IS
 JOB_ID NUMBER;
 REQ_STA_CD NUMBER;
BEGIN
 JOB_ID := :PARAMETER.P_JOB_ID;
 REQ_STA_CD := :BA_REPKG_REQS.REQ_STA_CD;
 IF :SYSTEM.RECORD_STATUS IN ('CHANGED','QUERY') THEN
  SET_ITEM_PROPERTY('BA_REPKG_REQS.REPKG_RMRKS',INSERT_ALLOWED,PROPERTY_FALSE);
  SET_ITEM_PROPERTY('BA_REPKG_REQS.REPKG_RMRKS',UPDATE_ALLOWED,PROPERTY_FALSE);
  INTRFACE.MAKE_BLOCK_QUERY_ONLY('BA_RPKG_RSLTD_ITEMS');
  :GLOBAL.RSLTD_QUERY_ONLY := 'Y';
  INTRFACE.MAKE_BLOCK_FULL_OPERATION('BA_STRG_REQ_ITEM2',TRUE,FALSE,FALSE);
  IF REQ_STA_CD = 1 THEN
   IF :PARAMETER.P_USER_TYPE = 3 OR JOB_ID = 1 OR JOB_ID = 2 THEN
    SET_ITEM_PROPERTY('BA_REPKG_REQS.REPKG_RMRKS',INSERT_ALLOWED,PROPERTY_TRUE);
    SET_ITEM_PROPERTY('BA_REPKG_REQS.REPKG_RMRKS',UPDATE_ALLOWED,PROPERTY_TRUE);
    INTRFACE.MAKE_BLOCK_FULL_OPERATION('BA_RPKG_RSLTD_ITEMS',TRUE,TRUE,TRUE);
    :GLOBAL.RSLTD_QUERY_ONLY := 'N';
    INTRFACE.MAKE_BLOCK_FULL_OPERATION('BA_STRG_REQ_ITEM2',TRUE,TRUE,FALSE);
   END IF;
  ELSIF REQ_STA_CD = 2 THEN
   IF JOB_ID = 2 OR JOB_ID = 1 THEN
    SET_ITEM_PROPERTY('BA_REPKG_REQS.REPKG_RMRKS',INSERT_ALLOWED,PROPERTY_TRUE);
    SET_ITEM_PROPERTY('BA_REPKG_REQS.REPKG_RMRKS',UPDATE_ALLOWED,PROPERTY_TRUE);
    INTRFACE.MAKE_BLOCK_FULL_OPERATION('BA_RPKG_RSLTD_ITEMS',TRUE,TRUE,TRUE);
    :GLOBAL.RSLTD_QUERY_ONLY := 'N';
    INTRFACE.MAKE_BLOCK_FULL_OPERATION('BA_STRG_REQ_ITEM2',TRUE,TRUE,FALSE);
   END IF;
  ELSIF REQ_STA_CD = 3 THEN
   IF :PARAMETER.P_USER_TYPE = 3 OR JOB_ID = 1 OR JOB_ID = 2 THEN
    SET_ITEM_PROPERTY('BA_REPKG_REQS.REPKG_RMRKS',INSERT_ALLOWED,PROPERTY_TRUE);
    SET_ITEM_PROPERTY('BA_REPKG_REQS.REPKG_RMRKS',UPDATE_ALLOWED,PROPERTY_TRUE);
    INTRFACE.MAKE_BLOCK_FULL_OPERATION('BA_RPKG_RSLTD_ITEMS',TRUE,TRUE,TRUE);
    :GLOBAL.RSLTD_QUERY_ONLY := 'N';
    INTRFACE.MAKE_BLOCK_FULL_OPERATION('BA_STRG_REQ_ITEM2',TRUE,TRUE,FALSE);
   END IF;
  ELSIF REQ_STA_CD = 4 THEN
   NULL;
   /*IF JOB_ID = 1 THEN
    SET_ITEM_PROPERTY('BA_REPKG_REQS.REPKG_RMRKS',INSERT_ALLOWED,PROPERTY_TRUE);
    SET_ITEM_PROPERTY('BA_REPKG_REQS.REPKG_RMRKS',UPDATE_ALLOWED,PROPERTY_TRUE);
    INTRFACE.MAKE_BLOCK_FULL_OPERATION('BA_RPKG_RSLTD_ITEMS',TRUE,TRUE,TRUE);
    :GLOBAL.RSLTD_QUERY_ONLY := 'N';
    INTRFACE.MAKE_BLOCK_FULL_OPERATION('BA_STRG_REQ_ITEM2',TRUE,TRUE,FALSE);
   END IF;*/
  END IF;
 ELSE
  SET_ITEM_PROPERTY('BA_REPKG_REQS.REPKG_RMRKS',INSERT_ALLOWED,PROPERTY_TRUE);
  SET_ITEM_PROPERTY('BA_REPKG_REQS.REPKG_RMRKS',UPDATE_ALLOWED,PROPERTY_TRUE);
  INTRFACE.MAKE_BLOCK_FULL_OPERATION('BA_RPKG_RSLTD_ITEMS',TRUE,TRUE,TRUE);
  :GLOBAL.RSLTD_QUERY_ONLY := 'N';
  INTRFACE.MAKE_BLOCK_FULL_OPERATION('BA_STRG_REQ_ITEM2',TRUE,TRUE,FALSE);
 END IF;
END;
```

### PU MAKE_ITEMS_REQUIRED (Procedure, 10 lines)

```plsql
PROCEDURE MAKE_ITEMS_REQUIRED(IS_REQUIRED IN BOOLEAN) IS
BEGIN
 IF IS_REQUIRED THEN
  SET_ITEM_PROPERTY('BA_REPKG_REQS.REPKG_REQ_DT',REQUIRED,PROPERTY_TRUE);
  SET_ITEM_PROPERTY('BA_REPKG_REQS.STRG_REQ_NBR',REQUIRED,PROPERTY_TRUE);
 ELSE
  SET_ITEM_PROPERTY('BA_REPKG_REQS.REPKG_REQ_DT',REQUIRED,PROPERTY_FALSE);
  SET_ITEM_PROPERTY('BA_REPKG_REQS.STRG_REQ_NBR',REQUIRED,PROPERTY_FALSE);
 END IF;
END;
```

### PU ENABLE_STRG_REQ (Procedure, 10 lines)

```plsql
PROCEDURE ENABLE_STRG_REQ(ENABLE IN BOOLEAN) IS
BEGIN
 GO_ITEM('BA_REPKG_REQS.REPKG_RMRKS');
 intrface.Make_Field_Entrable('BA_REPKG_REQS.STRG_REQ_NBR',ENABLE);
 IF ENABLE THEN
  SET_ITEM_PROPERTY('BA_REPKG_REQS.STRG_LOV_BUT',ENABLED,PROPERTY_TRUE);
 ELSE
  SET_ITEM_PROPERTY('BA_REPKG_REQS.STRG_LOV_BUT',ENABLED,PROPERTY_FALSE);
 END IF;
END;
```

### PU ENABLE_REPKG_REQ (Procedure, 11 lines)

```plsql
PROCEDURE ENABLE_REPKG_REQ(ENABLE IN BOOLEAN) IS
BEGIN
 GO_ITEM('BA_REPKG_REQS.REPKG_RMRKS');
 intrface.Make_Field_Entrable('BA_REPKG_REQS.REPKG_REQ_NBR',ENABLE);
 intrface.Make_Field_Entrable('BA_REPKG_REQS.REPKG_REQ_DT',ENABLE);
 IF ENABLE THEN
  SET_ITEM_PROPERTY('BA_REPKG_REQS.REPKG_LOV_BUT',ENABLED,PROPERTY_TRUE);
 ELSE
  SET_ITEM_PROPERTY('BA_REPKG_REQS.REPKG_LOV_BUT',ENABLED,PROPERTY_FALSE);
 END IF;
END;
```

### PU DEL_ALL_ITEMS_PROC (Procedure, 44 lines)

```plsql
PROCEDURE DEL_ALL_ITEMS_PROC IS
 QTY_BALC NUMBER;
 WGT_BALC NUMBER;
 MESSAGE_LEVEL NUMBER;
 OUT_COUNT NUMBER;
BEGIN
 SELECT COUNT(*) INTO OUT_COUNT FROM BA_OUT_ITEMS
 WHERE BA_OUT_ITEMS.PORT_CD = :BA_RPKG_RSLTD_ITEMS.PORT_CD AND
       BA_OUT_ITEMS.STRG_REQ_NBR = :BA_RPKG_RSLTD_ITEMS.STRG_REQ_NBR AND
       BA_OUT_ITEMS.STRG_REQ_DT = :BA_RPKG_RSLTD_ITEMS.STRG_REQ_DT AND
       BA_OUT_ITEMS.STRD_ITEM_SEQ = :BA_RPKG_RSLTD_ITEMS.STRD_ITEM_SEQ AND
       BA_OUT_ITEMS.RSLTD_ITEM_SEQ IS NOT NULL;
 IF OUT_COUNT > 0 THEN
  --MESSAGE('بعض الأصناف يوجد عليها طلبات إخراج');
  --MESSAGE('بعض الأصناف يوجد عليها طلبات إخراج');
  STR.DISPARBMSG(18,280,'ERROR');
  RAISE FORM_TRIGGER_FAILURE;
 END IF;

 GO_BLOCK('BA_RPKG_RSLTD_ITEMS');
 CLEAR_BLOCK(NO_VALIDATE);

 SELECT SUM(RPKG_QTY),SUM(RPKG_WGT)
 INTO QTY_BALC,WGT_BALC
 FROM BA_RPKG_RSLTD_ITEMS
 WHERE PORT_CD = :BA_REPKG_REQS.PORT_CD AND STRD_ITEM_SEQ = :BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ
 AND STRG_REQ_NBR = :BA_REPKG_REQS.STRG_REQ_NBR AND STRG_REQ_DT = :BA_REPKG_REQS.STRG_REQ_DT;

 DELETE FROM BA_RPKG_RSLTD_ITEMS
 WHERE PORT_CD = :BA_REPKG_REQS.PORT_CD AND STRD_ITEM_SEQ = :BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ
 AND STRG_REQ_NBR = :BA_REPKG_REQS.STRG_REQ_NBR AND STRG_REQ_DT = :BA_REPKG_REQS.STRG_REQ_DT;
 UPDATE BA_STRG_REQ_ITEMS SET PKGS_QTY_BALC = PKGS_QTY_BALC + QTY_BALC,
                              PKGS_WGT_BALC = PKGS_WGT_BALC + WGT_BALC,
                              REPKG_REQ_NBR = NULL,
                              REPKG_REQ_DT = NULL
 WHERE PORT_CD = :BA_REPKG_REQS.PORT_CD AND STRD_ITEM_SEQ = :BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ
 AND STRG_REQ_NBR = :BA_REPKG_REQS.STRG_REQ_NBR AND STRG_REQ_DT = :BA_REPKG_REQS.STRG_REQ_DT;
 MESSAGE_LEVEL := :SYSTEM.MESSAGE_LEVEL;
 :SYSTEM.MESSAGE_LEVEL := 25;
 COMMIT;
 GO_BLOCK('BA_STRG_REQ_ITEM2');
 EXECUTE_QUERY;
 :SYSTEM.MESSAGE_LEVEL := MESSAGE_LEVEL;
END;
```

### PU CALL_STRG_REQ_NBR_LOV (Procedure, 52 lines)

```plsql
PROCEDURE CALL_STRG_REQ_NBR_LOV IS
 PL_ID PARAMLIST;
 STRG_REQ_STA_CD NUMBER;
BEGIN
 PL_ID := GET_PARAMETER_LIST('LOV_BA_STRG_REQS');
 IF ID_NULL(PL_ID) THEN
  PL_ID := CREATE_PARAMETER_LIST('LOV_BA_STRG_REQS');
  IF ID_NULL(PL_ID) THEN
   STR.DISPALERT('Error creating parameter list LOV_BA_STRG_REQS','SYSTEM_ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  ADD_PARAMETER(PL_ID,'WINDOW_TITLE',TEXT_PARAMETER,'قائمة طلبات التخزين فى منطقة الايداع');
  ADD_PARAMETER(PL_ID,'WINDOW_WIDTH',TEXT_PARAMETER,7.5);
  ADD_PARAMETER(PL_ID,'WINDOW_X_POS',TEXT_PARAMETER,0.4);
  ADD_PARAMETER(PL_ID,'WINDOW_Y_POS',TEXT_PARAMETER,1);
  ADD_PARAMETER(PL_ID,'ROW_COUNT',TEXT_PARAMETER,10);

  ADD_PARAMETER(pl_id, 'P_PORT_CD', TEXT_PARAMETER,:BA_REPKG_REQS.PORT_CD);
  ADD_PARAMETER(pl_id, 'P_REQ_NBR', TEXT_PARAMETER,:BA_REPKG_REQS.STRG_REQ_NBR);
  ADD_PARAMETER(PL_ID,'P_REQ_STA_CD',TEXT_PARAMETER,'4');

  CALL_FORM('LOV_BA_STRG_REQS.fmx',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID);

  IF :GLOBAL.PORT_CD IS NOT NULL AND :GLOBAL.STRG_REQ_NBR IS NOT NULL AND :GLOBAL.STRG_REQ_DT IS NOT NULL THEN
   SELECT STRG_REQ_NBR,STRG_REQ_DT,OWNER_NAME,GOODS_ORIGIN_CD,STRG_DIRECTION_CD,REQ_STA_CD
   INTO :BA_REPKG_REQS.STRG_REQ_NBR,:BA_REPKG_REQS.STRG_REQ_DT,
        :BA_REPKG_REQS.OWNER_NAME,:BA_REPKG_REQS.GOODS_ORIGIN_CD,
        :BA_REPKG_REQS.STRG_DIRECTION_CD,STRG_REQ_STA_CD
   FROM BA_STRG_REQS
   WHERE PORT_CD = :BA_REPKG_REQS.PORT_CD AND STRG_REQ_NBR = :GLOBAL.STRG_REQ_NBR AND
         STRG_REQ_DT = :GLOBAL.STRG_REQ_DT;
   IF :BA_REPKG_REQS.STRG_REQ_DT > :BA_REPKG_REQS.REPKG_REQ_DT THEN
    --MESSAGE('تاريخ الطلب يجب أن يكون لاحقا لتاريخ التخزين');
    --MESSAGE('تاريخ الطلب يجب أن يكون لاحقا لتاريخ التخزين');
    STR.DISPARBMSG(18,300,'ERROR');
    DESTROY_PARAMETER_LIST(PL_ID);
    RAISE FORM_TRIGGER_FAILURE;
   END IF;
   IF :BA_REPKG_REQS.STRG_DIRECTION_CD = 4 THEN
    STR.DISPALERT('لا يمكن عمل طلب إعادة تغليف على طلب تخزين الغرض منه المسافنة','ERROR');
    DESTROY_PARAMETER_LIST(PL_ID);
    RAISE FORM_TRIGGER_FAILURE;
   END IF;
   :GLOBAL.STRG_REQ_NBR := NULL;
   :GLOBAL.STRG_REQ_DT := NULL;
  END IF;
  DESTROY_PARAMETER_LIST(PL_ID);
 ELSE
  STR.DISPALERT('Parameter list '||'LOV_BA_STRG_REQS'||' already EXISTS!','INFORMATION');
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
END;
```

### PU CALL_REPKG_REQ_NBR_LOV (Procedure, 35 lines)

```plsql
PROCEDURE CALL_REPKG_REQ_NBR_LOV IS
 PL_ID PARAMLIST;
BEGIN
 PL_ID := GET_PARAMETER_LIST('LOV_BA_REPKG_REQS');
 IF ID_NULL(PL_ID) THEN
  PL_ID := CREATE_PARAMETER_LIST('LOV_BA_REPKG_REQS');
  IF ID_NULL(PL_ID) THEN
   STR.DISPALERT('Error creating parameter list LOV_BA_REPKG_REQS','SYSTEM_ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  ADD_PARAMETER(PL_ID,'WINDOW_TITLE',TEXT_PARAMETER,'قائمة طلبات إعادة تغليف بضائع فى منطة الإيداع');
  ADD_PARAMETER(PL_ID,'WINDOW_WIDTH',TEXT_PARAMETER,7.5);
  ADD_PARAMETER(PL_ID,'WINDOW_X_POS',TEXT_PARAMETER,0.4);
  ADD_PARAMETER(PL_ID,'WINDOW_Y_POS',TEXT_PARAMETER,1);
  ADD_PARAMETER(PL_ID,'ROW_COUNT',TEXT_PARAMETER,12);

  ADD_PARAMETER(pl_id, 'P_PORT_CD', TEXT_PARAMETER,:BA_REPKG_REQS.PORT_CD);
  ADD_PARAMETER(PL_ID,'P_REQ_NBR',TEXT_PARAMETER,:BA_REPKG_REQS.REPKG_REQ_NBR);

  CALL_FORM('LOV_BA_REPKG_REQS.fmx',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID);

  IF :GLOBAL.REPKG_REQ_NBR IS NOT NULL AND :GLOBAL.REPKG_REQ_DT IS NOT NULL THEN
   :GLOBAL.PORT_CD := :BA_REPKG_REQS.PORT_CD;
   :GLOBAL.EXECUTE_QUERY_NOW := 1;
   CLEAR_BLOCK(NO_VALIDATE);
   :GLOBAL.FROM_MASTER_BLOCK := 1;
   EXECUTE_QUERY;
   :GLOBAL.FROM_MASTER_BLOCK := 0;
  END IF;
  DESTROY_PARAMETER_LIST(PL_ID);
 ELSE
  STR.DISPALERT('Parameter list '||'LOV_BA_REPKG_REQS'||' already EXISTS!','INFORMATION');
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
END;
```

### PU ACCEPT_REQ (Procedure, 79 lines)

```plsql
PROCEDURE ACCEPT_REQ IS
 STRD_ITEM_COUNT NUMBER;
 CURSOR C IS
  SELECT DISTINCT BA_STRG_REQ_ITEMS.PORT_CD,BA_STRG_REQ_ITEMS.STRG_REQ_NBR,
         BA_STRG_REQ_ITEMS.STRG_REQ_DT,BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ,
         BA_STRG_REQ_ITEMS.PKG_TYPE_CD,BA_STRG_REQ_ITEMS.GDS_DESC,
         BA_STRG_REQ_ITEMS.PKGS_QTY_BALC,BA_STRG_REQ_ITEMS.PKGS_WGT_BALC
  FROM BA_STRG_REQ_ITEMS,BA_RPKG_RSLTD_ITEMS
  WHERE BA_STRG_REQ_ITEMS.PORT_CD = BA_RPKG_RSLTD_ITEMS.PORT_CD AND
        BA_STRG_REQ_ITEMS.STRG_REQ_NBR = BA_RPKG_RSLTD_ITEMS.STRG_REQ_NBR AND
        BA_STRG_REQ_ITEMS.STRG_REQ_DT = BA_RPKG_RSLTD_ITEMS.STRG_REQ_DT AND
        BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ = BA_RPKG_RSLTD_ITEMS.STRD_ITEM_SEQ AND
        BA_STRG_REQ_ITEMS.PORT_CD = :BA_REPKG_REQS.PORT_CD AND
        BA_STRG_REQ_ITEMS.REPKG_REQ_NBR = :BA_REPKG_REQS.REPKG_REQ_NBR AND
        BA_STRG_REQ_ITEMS.REPKG_REQ_DT = :BA_REPKG_REQS.REPKG_REQ_DT AND
        (BA_STRG_REQ_ITEMS.PKGS_QTY_BALC > 0 OR BA_STRG_REQ_ITEMS.PKGS_WGT_BALC > 0);
 CURSOR_RECORD C%ROWTYPE;
 RSLTD_ITEM_SEQ NUMBER;
 RET NUMBER;
 ACTV_RET BOOLEAN;
 PKEY VARCHAR2(200);
BEGIN
 SELECT COUNT(*) INTO STRD_ITEM_COUNT FROM BA_STRG_REQ_ITEMS,BA_RPKG_RSLTD_ITEMS
 WHERE BA_STRG_REQ_ITEMS.PORT_CD = BA_RPKG_RSLTD_ITEMS.PORT_CD AND
       BA_STRG_REQ_ITEMS.STRG_REQ_NBR = BA_RPKG_RSLTD_ITEMS.STRG_REQ_NBR AND
       BA_STRG_REQ_ITEMS.STRG_REQ_DT = BA_RPKG_RSLTD_ITEMS.STRG_REQ_DT AND
       BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ = BA_RPKG_RSLTD_ITEMS.STRD_ITEM_SEQ AND
       BA_STRG_REQ_ITEMS.PORT_CD = :BA_REPKG_REQS.PORT_CD AND
       BA_STRG_REQ_ITEMS.REPKG_REQ_NBR = :BA_REPKG_REQS.REPKG_REQ_NBR AND
       BA_STRG_REQ_ITEMS.REPKG_REQ_DT = :BA_REPKG_REQS.REPKG_REQ_DT AND
       (BA_STRG_REQ_ITEMS.PKGS_QTY_BALC > 0 OR BA_STRG_REQ_ITEMS.PKGS_WGT_BALC > 0);
 IF STRD_ITEM_COUNT > 0 THEN
  --MESSAGE('هناك بعض الأصناف التى لا يزال لها رصيد متبقى بعد إعادة التغليف. سوف يتم نقل هذا الرصيد إلى إعادة التغليف بنفس نوع الطرد آليا');
  --MESSAGE('هناك بعض الأصناف التى لا يزال لها رصيد متبقى بعد إعادة التغليف. سوف يتم نقل هذا الرصيد إلى إعادة التغليف بنفس نوع الطرد آليا');
  RET := STR.DISPARBMSG(18,270,'CONFIRM');
  IF RET = ALERT_BUTTON2 THEN
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  OPEN C;
  IF C%ISOPEN THEN
   LOOP
    FETCH C INTO CURSOR_RECORD;
    EXIT WHEN C%NOTFOUND OR C%NOTFOUND IS NULL;
    SELECT MAX(RSLTD_ITEM_SEQ) + 1 INTO RSLTD_ITEM_SEQ FROM BA_RPKG_RSLTD_ITEMS
    WHERE PORT_CD = CURSOR_RECORD.PORT_CD AND STRD_ITEM_SEQ = CURSOR_RECORD.STRD_ITEM_SEQ AND
          STRG_REQ_NBR = CURSOR_RECORD.STRG_REQ_NBR AND STRG_REQ_DT = CURSOR_RECORD.STRG_REQ_DT;
    INSERT INTO BA_RPKG_RSLTD_ITEMS
           (PORT_CD,STRG_REQ_NBR,STRG_REQ_DT,
            STRD_ITEM_SEQ,RSLTD_ITEM_SEQ,PKG_TYPE_CD,
            RSLTD_ITEM_DESC,RSLTD_QTY,RSLTD_QTY_BALC,
            RSLTD_WGT,RSLTD_WGT_BALC,RPKG_RMRKS,
            RPKG_QTY,RPKG_WGT)
    VALUES (CURSOR_RECORD.PORT_CD,CURSOR_RECORD.STRG_REQ_NBR,CURSOR_RECORD.STRG_REQ_DT,
           CURSOR_RECORD.STRD_ITEM_SEQ,RSLTD_ITEM_SEQ,CURSOR_RECORD.PKG_TYPE_CD,
           CURSOR_RECORD.GDS_DESC,CURSOR_RECORD.PKGS_QTY_BALC,CURSOR_RECORD.PKGS_QTY_BALC,
           CURSOR_RECORD.PKGS_WGT_BALC,CURSOR_RECORD.PKGS_WGT_BALC,NULL,
           CURSOR_RECORD.PKGS_QTY_BALC,CURSOR_RECORD.PKGS_WGT_BALC);
    UPDATE BA_STRG_REQ_ITEMS SET PKGS_QTY_BALC = 0,PKGS_WGT_BALC = 0
    WHERE PORT_CD = CURSOR_RECORD.PORT_CD AND STRD_ITEM_SEQ = CURSOR_RECORD.STRD_ITEM_SEQ AND
          STRG_REQ_NBR = CURSOR_RECORD.STRG_REQ_NBR AND STRG_REQ_DT = CURSOR_RECORD.STRG_REQ_DT;
   END LOOP;
  END IF;
 END IF;
 PKEY := :BA_REPKG_REQS.PORT_CD || '!' || :BA_REPKG_REQS.REPKG_REQ_NBR || '!' || :BA_REPKG_REQS.REPKG_REQ_DT;
 ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,10,7,PKEY);
 IF ACTV_RET = FALSE THEN
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
 :BA_REPKG_REQS.REQ_STA_CD := 4;
 DO_KEY('COMMIT_FORM');
 IF :BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ IS NOT NULL THEN
 GO_BLOCK('BA_STRG_REQ_ITEM2');
  :GLOBAL.STRD_ITEM_SEQ := :BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ ;
  :GLOBAL.PORT_CD := :BA_REPKG_REQS.PORT_CD;
  :GLOBAL.STRG_REQ_NBR := :BA_REPKG_REQS.STRG_REQ_NBR;
  :GLOBAL.STRG_REQ_DT := :BA_REPKG_REQS.STRG_REQ_DT;
  EXECUTE_QUERY;
 END IF;
END;
```

### PU ENABLE_STRD_ITEM (Procedure, 12 lines)

```plsql
PROCEDURE ENABLE_STRD_ITEM(ENABLE IN BOOLEAN) IS
BEGIN
 IF ENABLE THEN
  SET_ITEM_PROPERTY('BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ',INSERT_ALLOWED,PROPERTY_TRUE);
  SET_ITEM_PROPERTY('BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ',UPDATE_ALLOWED,PROPERTY_TRUE);
  SET_ITEM_PROPERTY('BA_STRG_REQ_ITEM2.STRD_ITEM_LOV',ENABLED,PROPERTY_TRUE);
 ELSE
  SET_ITEM_PROPERTY('BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ',INSERT_ALLOWED,PROPERTY_FALSE);
  SET_ITEM_PROPERTY('BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ',UPDATE_ALLOWED,PROPERTY_FALSE);
  SET_ITEM_PROPERTY('BA_STRG_REQ_ITEM2.STRD_ITEM_LOV',ENABLED,PROPERTY_FALSE);
 END IF;
END;
```

### PU CALL_STRD_ITEM_LOV (Procedure, 37 lines)

```plsql
PROCEDURE CALL_STRD_ITEM_LOV IS
 PL_ID PARAMLIST;
BEGIN
 PL_ID := GET_PARAMETER_LIST('LOV_BA_STRG_ITEMS');
 IF ID_NULL(PL_ID) THEN
  PL_ID := CREATE_PARAMETER_LIST('LOV_BA_STRG_ITEMS');
  IF ID_NULL(PL_ID) THEN
   STR.DISPALERT('Error creating parameter list LOV_BA_STRG_ITEMS','SYSTEM_ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  ADD_PARAMETER(PL_ID,'WINDOW_TITLE',TEXT_PARAMETER,'قائمة أصناف طلبات التخزين فى منطقة الايداع');
  ADD_PARAMETER(PL_ID,'WINDOW_WIDTH',TEXT_PARAMETER,7.5);
  ADD_PARAMETER(PL_ID,'WINDOW_X_POS',TEXT_PARAMETER,0.4);
  ADD_PARAMETER(PL_ID,'WINDOW_Y_POS',TEXT_PARAMETER,1);
  ADD_PARAMETER(PL_ID,'ROW_COUNT',TEXT_PARAMETER,12);

  ADD_PARAMETER(PL_ID,'P_PORT_CD',TEXT_PARAMETER,:BA_REPKG_REQS.PORT_CD);
  ADD_PARAMETER(PL_ID,'P_REQ_NBR',TEXT_PARAMETER,:BA_REPKG_REQS.STRG_REQ_NBR);
  ADD_PARAMETER(PL_ID,'P_REQ_DT',TEXT_PARAMETER,:BA_REPKG_REQS.STRG_REQ_DT);

  CALL_FORM('LOV_BA_STRG_ITEMS.fmx',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID);

  IF :GLOBAL.STRD_ITEM_SEQ IS NOT NULL THEN
   :BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ := :GLOBAL.STRD_ITEM_SEQ;
   intrface.Make_Field_Entrable('BA_STRG_REQ_ITEM2.GDS_DESC',TRUE);
   :GLOBAL.PORT_CD := :BA_REPKG_REQS.PORT_CD;
   :GLOBAL.STRG_REQ_NBR := :BA_REPKG_REQS.STRG_REQ_NBR;
   :GLOBAL.STRG_REQ_DT := :BA_REPKG_REQS.STRG_REQ_DT;
   :GLOBAL.EXECUTE_QUERY_NOW := 1;
   GO_ITEM('BA_STRG_REQ_ITEM2.GDS_DESC');
  END IF;
  DESTROY_PARAMETER_LIST(PL_ID);
 ELSE
  STR.DISPALERT('Parameter list '||'LOV_BA_STRG_REQS'||' already EXISTS!','INFORMATION');
  RAISE FORM_TRIGGER_FAILURE;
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
| ACTIVITY.ADD_ACTIVITY | 5 | BA_REPKG_REQS.PRE-DELETE, BA_REPKG_REQS.PRE-INSERT, BA_REPKG_REQS.PRE-UPDATE, PU ACCEPT_REQ, PU EXEC_FUNS |
| ADJ_PRN.ADJ_REPORT_PRINTER | 1 | PU EXECUTE_FUNCTION |
| CG$CHK_PACKAGE_FAILURE | 2 | BA_REPKG_REQS.KEY-DELREC, BA_RPKG_RSLTD_ITEMS.KEY-DELREC |
| CG$DUMMY | 11 | PU CGFK$CHK_BA_RPKG_RSLTD_ITEMS_R, PU CGFK$CHK_BA_STRG_REQ_ITEM2_2, PU CGFK$CHK_BA_STRG_REQ_ITEM2_3, PU CGFK$CHK_BA_STRG_REQ_ITEM2_5, PU CGFK$CHK_BA_STRG_REQ_ITEM2_6, PU CGFK$CHK_BA_STRG_REQ_ITEM2_SRI, PU CGRI$CHK_BA_REPKG_REQS, PU CGRI$CHK_BA_RPKG_RSLTD_ITEMS … (+3) |
| CG$SPSS4200_GLOBALS.BA_REPKG_REQS_WHERE | 1 | BA_REPKG_REQS.PRE-QUERY |
| CG$SPSS4200_GLOBALS.BA_RPKG_RSLTD_ITEMS_WHERE | 1 | BA_RPKG_RSLTD_ITEMS.PRE-QUERY |
| CG$SPSS4200_GLOBALS.BA_STRG_REQ_ITEM2_WHERE | 1 | BA_STRG_REQ_ITEM2.PRE-QUERY |
| CGBS$.CLEAR_MASTER_DETAIL | 1 | FORM.ON-CLEAR-DETAILS |
| CGBS$.COORD_VISIBLE_BLKS | 1 | PU CGBS$TOGGLE |
| CGBS$.DO_KEYQRY | 2 | FORM.KEY-CQUERY, FORM.KEY-ENTQRY |
| CGBS$.NEW_BLOCK | 1 | FORM.WHEN-NEW-BLOCK-INSTANCE |
| CGBS$.QUERY_DETAILS | 1 | FORM.ON-POPULATE-DETAILS |
| CGBS$.SET_RELATIONS | 2 | PU CG$WHEN_NEW_FORM_INSTANCE, PU CGBS$TOGGLE |
| CGBS2$.DO_COMMIT_DIALOGUE | 2 | FORM.KEY-CLRBLK, FORM.KEY-CLRREC |
| CGBS2$.IS_COMMIT_NEEDED | 2 | FORM.KEY-CLRBLK, FORM.KEY-CLRREC |
| CGBS2$.IS_RECORD_DIRTY | 2 | FORM.KEY-CLRBLK, FORM.KEY-CLRREC |
| CGBS2$.SET_COORD_STYLE | 1 | FORM.WHEN-NEW-FORM-INSTANCE |
| CGBS2$.SET_QRY_ON_ENTRY | 1 | FORM.WHEN-NEW-FORM-INSTANCE |
| CGHP$CALL_MS_HELP | 4 | BA_REPKG_REQS.KEY-HELP, BA_RPKG_RSLTD_ITEMS.KEY-HELP, BA_STRG_REQ_ITEM2.KEY-HELP, FORM.KEY-HELP |
| CGHP$PRE_FORM | 1 | FORM.PRE-FORM |
| CGTE$OTHER_EXCEPTIONS | 15 | BA_REPKG_REQS.KEY-DELREC, BA_REPKG_REQS.KEY-HELP, BA_REPKG_REQS.PORT_CD.WHEN-VALIDATE-ITEM, BA_REPKG_REQS.POST-QUERY, BA_REPKG_REQS.REPKG_REQ_DT.WHEN-VALIDATE-ITEM, BA_RPKG_RSLTD_ITEMS.KEY-DELREC, BA_RPKG_RSLTD_ITEMS.KEY-HELP, BA_RPKG_RSLTD_ITEMS.PKG_TYPE_CD.WHEN-VALIDATE-ITEM … (+7) |
| CGTE$POP_ERROR_STACK | 3 | BA_REPKG_REQS.ON-ERROR, BA_RPKG_RSLTD_ITEMS.ON-ERROR, BA_STRG_REQ_ITEM2.ON-ERROR |
| CGTE$STRIP_CONSTRAINT | 4 | BA_REPKG_REQS.ON-ERROR, BA_RPKG_RSLTD_ITEMS.ON-ERROR, BA_STRG_REQ_ITEM2.ON-ERROR, PU CGTE$CHECK_CONSTRAINT_VIO |
| CGTE$STRIP_FIRST_ERROR | 1 | PU CGTE$CHECK_CONSTRAINT_VIO |
| CURSOR_RECORD.STRG_REQ_DT | 2 | BA_REPKG_REQS.ACCEPT.WHEN-BUTTON-PRESSED, PU ACCEPT_REQ |
| DES$FORM_ERRORS.MSGGETTEXT | 20 | BA_REPKG_REQS.KEY-HELP, BA_REPKG_REQS.ON-ERROR, BA_REPKG_REQS.PORT_CD.WHEN-VALIDATE-ITEM, BA_REPKG_REQS.POST-QUERY, BA_REPKG_REQS.PRE-QUERY, BA_REPKG_REQS.REPKG_REQ_DT.WHEN-VALIDATE-ITEM, BA_RPKG_RSLTD_ITEMS.KEY-HELP, BA_RPKG_RSLTD_ITEMS.ON-ERROR … (+12) |
| DES$FORM_ERRORS.PUSH | 23 | BA_REPKG_REQS.KEY-HELP, BA_REPKG_REQS.ON-ERROR, BA_REPKG_REQS.PORT_CD.WHEN-VALIDATE-ITEM, BA_REPKG_REQS.POST-QUERY, BA_REPKG_REQS.PRE-QUERY, BA_REPKG_REQS.REPKG_REQ_DT.WHEN-VALIDATE-ITEM, BA_RPKG_RSLTD_ITEMS.KEY-HELP, BA_RPKG_RSLTD_ITEMS.ON-ERROR … (+15) |
| DES$FORM_ERRORS.RAISE_FAILURE | 15 | BA_REPKG_REQS.ON-ERROR, BA_REPKG_REQS.PORT_CD.WHEN-VALIDATE-ITEM, BA_REPKG_REQS.POST-QUERY, BA_REPKG_REQS.PRE-QUERY, BA_REPKG_REQS.REPKG_REQ_DT.WHEN-VALIDATE-ITEM, BA_RPKG_RSLTD_ITEMS.ON-ERROR, BA_RPKG_RSLTD_ITEMS.PKG_TYPE_CD.WHEN-VALIDATE-ITEM, BA_RPKG_RSLTD_ITEMS.PRE-QUERY … (+7) |
| HIJDATE.CUR_HIJ_DATE | 6 | BA_REPKG_REQS.PRE-INSERT, BA_REPKG_REQS.REPKG_REQ_DT.WHEN-NEW-ITEM-INSTANCE, FORM.WHEN-NEW-FORM-INSTANCE, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED, TOOLBAR.RE_ENTER_QUERY.WHEN-BUTTON-PRESSED, TOOLBAR.SAVE.WHEN-BUTTON-PRESSED |
| HIJDATE.VALID_HIJ_DATE | 3 | BA_REPKG_REQS.REPKG_REQ_DT.WHEN-VALIDATE-ITEM, BA_REPKG_REQS.STRG_REQ_DT.WHEN-VALIDATE-ITEM, TITLE.SYSTEM_DATE.WHEN-VALIDATE-ITEM |
| INTRFACE.DISP_CALENDAR | 1 | BA_REPKG_REQS.REPKG_REQ_DT.KEY-LISTVAL |
| INTRFACE.DISP_DATE_CON | 1 | BA_REPKG_REQS.REPKG_REQ_DT.KEY-F4 |
| INTRFACE.MAKE_BLOCK_FULL_OPERATION | 3 | BA_REPKG_REQS.WHEN-NEW-RECORD-INSTANCE, BA_RPKG_RSLTD_ITEMS.WHEN-NEW-RECORD-INSTANCE, PU SET_REPKG_ORDER_STATUS |
| INTRFACE.MAKE_BLOCK_QUERY_ONLY | 2 | BA_RPKG_RSLTD_ITEMS.WHEN-NEW-RECORD-INSTANCE, PU SET_REPKG_ORDER_STATUS |
| INTRFACE.MAKE_FIELD_ENTRABLE | 8 | BA_REPKG_REQS.POST-INSERT, BA_REPKG_REQS.REPKG_REQ_DT.WHEN-NEW-ITEM-INSTANCE, BA_REPKG_REQS.WHEN-NEW-RECORD-INSTANCE, BA_STRG_REQ_ITEM2.GDS_DESC.WHEN-NEW-ITEM-INSTANCE, BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ.WHEN-VALIDATE-ITEM, PU CALL_STRD_ITEM_LOV, PU ENABLE_REPKG_REQ, PU ENABLE_STRG_REQ |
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
| REVENUE.GET_FISCAL_YEAR_START | 1 | BA_REPKG_REQS.PRE-INSERT |
| STR.DISPALERT | 10 | BA_REPKG_REQS.PRE-INSERT, BA_REPKG_REQS.STRG_REQ_NBR.WHEN-VALIDATE-ITEM, BA_RPKG_RSLTD_ITEMS.PKG_TYPE_CD.KEY-LISTVAL, BA_RPKG_RSLTD_ITEMS.WHEN-NEW-BLOCK-INSTANCE, PU CALL_REPKG_REQ_NBR_LOV, PU CALL_STRD_ITEM_LOV, PU CALL_STRG_REQ_NBR_LOV, PU EXECUTE_FUNCTION … (+2) |
| STR.DISPARBMSG | 17 | BA_REPKG_REQS.ACCEPT.WHEN-BUTTON-PRESSED, BA_REPKG_REQS.CORRECT.WHEN-BUTTON-PRESSED, BA_REPKG_REQS.PORT_CD.WHEN-VALIDATE-ITEM, BA_REPKG_REQS.PRESENT_TO_CUSTOMS.WHEN-BUTTON-PRESSED, BA_REPKG_REQS.REPKG_REQ_DT.WHEN-VALIDATE-ITEM, BA_REPKG_REQS.REPKG_REQ_NBR.WHEN-VALIDATE-ITEM, BA_REPKG_REQS.STRG_REQ_NBR.WHEN-VALIDATE-ITEM, BA_RPKG_RSLTD_ITEMS.PKG_TYPE_CD.WHEN-VALIDATE-ITEM … (+9) |
| TMPLT.DISABLE_FUN | 1 | PU ADJ_FUNS |
| TMPLT.ENABLE_FUN | 2 | BA_REPKG_REQS.POST-INSERT, PU ADJ_FUNS |
| TMPLT.ENB_DIS_FUN_BUT | 3 | BA_REPKG_REQS.POST-INSERT, PU ADJ_FUNS, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED |
| TMPLT.FUN_ITEMS | 1 | PU EXECUTE_FUNCTION |
| TMPLT.KEYB_UP_DOWN | 3 | FORM.KEY-F9, TOOLBAR.KEY-DOWN, TOOLBAR.KEY-UP |
| TMPLT.POPULATE_FUNCTIONS | 2 | FORM.KEY-F9, TOOLBAR.FUN_BUT.WHEN-MOUSE-UP |
| VB.BL_SEQ | 2 | BA_RPKG_RSLTD_ITEMS.WHEN-NEW-BLOCK-INSTANCE, BA_RPKG_RSLTD_ITEMS.WHEN-NEW-RECORD-INSTANCE |


### 10.4 Called forms

| Caller | Built-in | Arguments (verbatim) | ADD_PARAMETER calls in the same unit (name, type, value) |
|---|---|---|---|
| BA_RPKG_RSLTD_ITEMS.PKG_TYPE_CD.KEY-LISTVAL | CALL_FORM | `'LOV_PKG_TYPE_CD.fmx',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID` | WINDOW_TITLE TEXT_PARAMETER = 'قائمة أنواع الطرود'; WINDOW_WIDTH  TEXT_PARAMETER = 4.6; WINDOW_X_POS TEXT_PARAMETER = 1.8; WINDOW_Y_POS TEXT_PARAMETER = 0.8; ROW_COUNT TEXT_PARAMETER = 12; STATUS TEXT_PARAMETER = 1 |
| PU EXECUTE_FUNCTION | CALL_FORM | `V_CALLED_FORM, no_hide, no_replace, no_query_only, pl_id` | P_USER_ID TEXT_PARAMETER = :PARAMETER.P_USER_ID; P_USER_NAME TEXT_PARAMETER = :PARAMETER.P_USER_NAME; P_WS_ID TEXT_PARAMETER = :PARAMETER.P_WS_ID; P_CURR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_CURR_PORT_CD; P_PORT_TYPE TEXT_PARAMETER = :PARAMETER.P_PORT_TYPE; P_GROUP_CD TEXT_PARAMETER = :PARAMETER.P_GROUP_CD; P_USER_TYPE TEXT_PARAMETER = :PARAMETER.P_USER_TYPE; P_JOB_ID TEXT_PARAMETER = :PARAMETER.P_JOB_ID; P_CLASS_CD TEXT_PARAMETER = :PARAMETER.P_CLASS_CD; P_MODULE_ID TEXT_PARAMETER = TMPLT.FUN_ITEMS(ROW_COUNT).MID; P_MODULE_NAME TEXT_PARAMETER = V_MOD_NAME; P_BRKR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_BRKR_PORT_CD; P_SHPG_AGNT_NBR TEXT_PARAMETER = :PARAMETER.P_SHPG_AGNT_NBR; P_BRKR_NBR TEXT_PARAMETER = :PARAMETER.P_BRKR_NBR; P_LIC_TYPE TEXT_PARAMETER = :PARAMETER.P_LIC_TYPE; P_BANK_CD TEXT_PARAMETER = :PARAMETER.P_BANK_CD; P_BANK_BRNCH_CD TEXT_PARAMETER = :PARAMETER.P_BANK_BRNCH_CD; P_SYS_ID TEXT_PARAMETER = :GLOBAL.SYSTEM_OBJ; P_REP_NO TEXT_PARAMETER = V_SEQ_NO; P_REPORT_NO TEXT_PARAMETER = :GLOBAL.SYSTEM_OBJ \|\|'-'\|\|V_SEQ_NO; DESTYPE TEXT_PARAMETER = 'PRINTER'; PARAMFORM TEXT_PARAMETER = 'NO'; ORACLE_SHUTDOWN TEXT_PARAMETER = 'YES'; MAXIMIZE TEXT_PARAMETER = 'YES' |
| PU EXECUTE_FUNCTION | CALL_FORM | `V_CALLED_FORM, no_hide, no_replace, no_query_only, pl_id` | P_USER_ID TEXT_PARAMETER = :PARAMETER.P_USER_ID; P_USER_NAME TEXT_PARAMETER = :PARAMETER.P_USER_NAME; P_WS_ID TEXT_PARAMETER = :PARAMETER.P_WS_ID; P_CURR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_CURR_PORT_CD; P_PORT_TYPE TEXT_PARAMETER = :PARAMETER.P_PORT_TYPE; P_GROUP_CD TEXT_PARAMETER = :PARAMETER.P_GROUP_CD; P_USER_TYPE TEXT_PARAMETER = :PARAMETER.P_USER_TYPE; P_JOB_ID TEXT_PARAMETER = :PARAMETER.P_JOB_ID; P_CLASS_CD TEXT_PARAMETER = :PARAMETER.P_CLASS_CD; P_MODULE_ID TEXT_PARAMETER = TMPLT.FUN_ITEMS(ROW_COUNT).MID; P_MODULE_NAME TEXT_PARAMETER = V_MOD_NAME; P_BRKR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_BRKR_PORT_CD; P_SHPG_AGNT_NBR TEXT_PARAMETER = :PARAMETER.P_SHPG_AGNT_NBR; P_BRKR_NBR TEXT_PARAMETER = :PARAMETER.P_BRKR_NBR; P_LIC_TYPE TEXT_PARAMETER = :PARAMETER.P_LIC_TYPE; P_BANK_CD TEXT_PARAMETER = :PARAMETER.P_BANK_CD; P_BANK_BRNCH_CD TEXT_PARAMETER = :PARAMETER.P_BANK_BRNCH_CD; P_SYS_ID TEXT_PARAMETER = :GLOBAL.SYSTEM_OBJ; P_REP_NO TEXT_PARAMETER = V_SEQ_NO; P_REPORT_NO TEXT_PARAMETER = :GLOBAL.SYSTEM_OBJ \|\|'-'\|\|V_SEQ_NO; DESTYPE TEXT_PARAMETER = 'PRINTER'; PARAMFORM TEXT_PARAMETER = 'NO'; ORACLE_SHUTDOWN TEXT_PARAMETER = 'YES'; MAXIMIZE TEXT_PARAMETER = 'YES' |
| PU CALL_STRG_REQ_NBR_LOV | CALL_FORM | `'LOV_BA_STRG_REQS.fmx',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID` | WINDOW_TITLE TEXT_PARAMETER = 'قائمة طلبات التخزين فى منطقة الايداع'; WINDOW_WIDTH TEXT_PARAMETER = 7.5; WINDOW_X_POS TEXT_PARAMETER = 0.4; WINDOW_Y_POS TEXT_PARAMETER = 1; ROW_COUNT TEXT_PARAMETER = 10; P_PORT_CD TEXT_PARAMETER = :BA_REPKG_REQS.PORT_CD; P_REQ_NBR TEXT_PARAMETER = :BA_REPKG_REQS.STRG_REQ_NBR; P_REQ_STA_CD TEXT_PARAMETER = '4' |
| PU CALL_REPKG_REQ_NBR_LOV | CALL_FORM | `'LOV_BA_REPKG_REQS.fmx',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID` | WINDOW_TITLE TEXT_PARAMETER = 'قائمة طلبات إعادة تغليف بضائع فى منطة الإيداع'; WINDOW_WIDTH TEXT_PARAMETER = 7.5; WINDOW_X_POS TEXT_PARAMETER = 0.4; WINDOW_Y_POS TEXT_PARAMETER = 1; ROW_COUNT TEXT_PARAMETER = 12; P_PORT_CD TEXT_PARAMETER = :BA_REPKG_REQS.PORT_CD; P_REQ_NBR TEXT_PARAMETER = :BA_REPKG_REQS.REPKG_REQ_NBR |
| PU CALL_STRD_ITEM_LOV | CALL_FORM | `'LOV_BA_STRG_ITEMS.fmx',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID` | WINDOW_TITLE TEXT_PARAMETER = 'قائمة أصناف طلبات التخزين فى منطقة الايداع'; WINDOW_WIDTH TEXT_PARAMETER = 7.5; WINDOW_X_POS TEXT_PARAMETER = 0.4; WINDOW_Y_POS TEXT_PARAMETER = 1; ROW_COUNT TEXT_PARAMETER = 12; P_PORT_CD TEXT_PARAMETER = :BA_REPKG_REQS.PORT_CD; P_REQ_NBR TEXT_PARAMETER = :BA_REPKG_REQS.STRG_REQ_NBR; P_REQ_DT TEXT_PARAMETER = :BA_REPKG_REQS.STRG_REQ_DT |

### 10.5 Database tables / views referenced in SQL (14)

Extracted from active (non-comment) code. Record-group queries are listed in section 7.

| Object | DML used | Referenced in |
|---|---|---|
| BA_OUT_ITEMS | SELECT | BA_REPKG_REQS.WHEN-NEW-RECORD-INSTANCE, BA_RPKG_RSLTD_ITEMS.WHEN-NEW-BLOCK-INSTANCE, BA_RPKG_RSLTD_ITEMS.WHEN-NEW-RECORD-INSTANCE, PU CGRI$CHK_BA_RPKG_RSLTD_ITEMS, PU DEL_ALL_ITEMS_PROC |
| BA_REPKG_REQS | SELECT | BA_REPKG_REQS.PRE-INSERT, BA_REPKG_REQS.REPKG_REQ_NBR.WHEN-VALIDATE-ITEM, PU CGFK$CHK_BA_STRG_REQ_ITEM2_3, PU CGUV$CHK_REPRQ_PK |
| BA_RPKG_RSLTD_ITEMS | DELETE, INSERT, SELECT | BA_REPKG_REQS.ACCEPT.WHEN-BUTTON-PRESSED, BA_REPKG_REQS.CANCEL_ALL_RSLTD_ITEMS.WHEN-BUTTON-PRESSED, BA_REPKG_REQS.PRESENT_TO_CUSTOMS.WHEN-BUTTON-PRESSED, BA_RPKG_RSLTD_ITEMS.KEY-DELREC, BA_RPKG_RSLTD_ITEMS.PRE-INSERT, PU ACCEPT_REQ, PU CGSP$DERIVE_BA_RPKG_RSLTD_ITEM, PU CGUV$CHK_RRI_PK … (+2) |
| BA_STRG_CNTNRS | SELECT | PU CGFK$CHK_BA_STRG_REQ_ITEM2_5 |
| BA_STRG_REQS | SELECT | BA_REPKG_REQS.STRG_REQ_NBR.WHEN-VALIDATE-ITEM, PU CALL_STRG_REQ_NBR_LOV, PU CGFK$CHK_BA_REPKG_REQS_REPRQ_B, PU CGFK$CHK_BA_STRG_REQ_ITEM2_6, PU CGFK$QRY_BA_REPKG_REQS_REPRQ_B |
| BA_STRG_REQ_ITEMS | SELECT, UPDATE | BA_REPKG_REQS.ACCEPT.WHEN-BUTTON-PRESSED, BA_REPKG_REQS.CANCEL_ALL_RSLTD_ITEMS.WHEN-BUTTON-PRESSED, BA_REPKG_REQS.WHEN-NEW-RECORD-INSTANCE, BA_RPKG_RSLTD_ITEMS.KEY-CLRBLK, BA_RPKG_RSLTD_ITEMS.KEY-DELREC, BA_RPKG_RSLTD_ITEMS.WHEN-NEW-BLOCK-INSTANCE, BA_RPKG_RSLTD_ITEMS.WHEN-NEW-RECORD-INSTANCE, BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ.WHEN-VALIDATE-ITEM … (+5) |
| DUAL | SELECT | BA_RPKG_RSLTD_ITEMS.WHEN-NEW-BLOCK-INSTANCE |
| PKG_TYPES | SELECT | BA_RPKG_RSLTD_ITEMS.PKG_TYPE_CD.WHEN-VALIDATE-ITEM, PU CGFK$CHK_BA_RPKG_RSLTD_ITEM2, PU CGFK$CHK_BA_STRG_REQ_ITEM2_4, PU CGFK$QRY_BA_RPKG_RSLTD_ITEMS_R, PU CGFK$QRY_BA_STRG_REQ_ITEM2_SRI |
| SC_PORT_SETTING | SELECT | PU EXECUTE_FUNCTION |
| SC_SYSTEM_OBJECTS | SELECT | PU EXECUTE_FUNCTION |
| SD_PORTS | SELECT | BA_REPKG_REQS.PORT_CD.WHEN-VALIDATE-ITEM, BA_REPKG_REQS.WHEN-NEW-RECORD-INSTANCE, PU CGFK$CHK_BA_REPKG_REQS_REPRQ_S, PU CGFK$QRY_BA_REPKG_REQS_REPRQ_S |
| SEA_GOODS_TYPES | SELECT | PU CGFK$CHK_BA_STRG_REQ_ITEM2_2 |
| VSSL_BLS | SELECT | BA_RPKG_RSLTD_ITEMS.WHEN-NEW-BLOCK-INSTANCE, BA_RPKG_RSLTD_ITEMS.WHEN-NEW-RECORD-INSTANCE |
| VSSL_BL_ITEMS | SELECT | PU CGFK$CHK_BA_STRG_REQ_ITEM2_SRI |


## 11. Alerts

| Alert | Style | Title | Message | Buttons | Where used (by literal name) | Source |
|---|---|---|---|---|---|---|
| CG$ASK_COMMIT | Caution | MISSING SOURCE | Do you wish to commit the changes you have made? | Yes/No/Cancel | not referenced by literal name | None:None |
| USR_CONFIRM_B | MISSING SOURCE | MISSING SOURCE | MISSING SOURCE | MISSING SOURCE | not referenced by literal name | CIC_OLB.olb:USR_CONFIRM_B |
| USR_CONFIRM | MISSING SOURCE | MISSING SOURCE | MISSING SOURCE | MISSING SOURCE | BA_REPKG_REQS.REPKG_REQ_NBR.WHEN-VALIDATE-ITEM, BA_REPKG_REQS.CORRECT.WHEN-BUTTON-PRESSED, PU EXEC_FUNS | CIC_OLB.olb:USR_CONFIRM |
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
| P_JOB_ID | default (CHAR) / OLB | default/OLB | P_JOB_ID | PU ADJ_FUNS, PU EDI_MSG_LOV, PU EXECUTE_FUNCTION, PU PRINT_REPORT, PU SET_REPKG_ORDER_STATUS, PU SHOW_BUTTONS |
| P_CURRENT_ITEM | default (CHAR) / OLB | default/OLB | P_CURRENT_ITEM | FORM.WHEN-TIMER-EXPIRED, PU EXEC_FUNS |
| P_GROUP_CD | default (CHAR) / OLB | default/OLB | P_GROUP_CD | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| P_USER_TYPE | default (CHAR) / OLB | default/OLB | P_USER_TYPE | PU ADJ_FUNS, PU EDI_MSG_LOV, PU EXECUTE_FUNCTION, PU FOR_EDI_MSG, PU PRINT_REPORT, PU SET_REPKG_ORDER_STATUS, PU SHOW_BUTTONS |
| P_PORT_TYPE | default (CHAR) / OLB | default/OLB | P_PORT_TYPE | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| P_CURR_PORT_CD | default (CHAR) / OLB | default/OLB | P_CURR_PORT_CD | BA_REPKG_REQS.PRE-INSERT, BA_REPKG_REQS.WHEN-NEW-RECORD-INSTANCE, FORM.WHEN-NEW-FORM-INSTANCE, PU CHECK_EDI_MSG_LOV, PU CHECK_EDI_MSG_TIMER, PU CHECK_TIMEOUT, PU EXECUTE_FUNCTION, PU FOR_EDI_MSG, PU PRINT_REPORT |
| P_MODULE_ID | default (CHAR) / OLB | default/OLB | P_MODULE_ID | FORM.WHEN-NEW-FORM-INSTANCE |
| P_MODULE_NAME | default (CHAR) / OLB | default/OLB | P_MODULE_NAME | FORM.KEY-DUPREC, FORM.KEY-EDIT, FORM.KEY-F5, FORM.WHEN-NEW-FORM-INSTANCE, FORM.WHEN-WINDOW-ACTIVATED, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED, TOOLBAR.RE_ENTER_QUERY.WHEN-BUTTON-PRESSED, TOOLBAR.SAVE.WHEN-BUTTON-PRESSED |
| P_APPLICATION_NAME | default (CHAR) / OLB | default/OLB | P_APPLICATION_NAME | – |
| P_USER_ID | default (CHAR) / OLB | default/OLB | P_USER_ID | FORM.WHEN-NEW-FORM-INSTANCE, PU EDI_MSG_LOV, PU EXECUTE_FUNCTION, PU FOR_EDI_MSG, PU PRINT_REPORT |
| P_WS_ID | default (CHAR) / OLB | default/OLB | P_WS_ID | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| P_USER_NAME | default (CHAR) / OLB | default/OLB | P_USER_NAME | FORM.KEY-DUPREC, FORM.KEY-EDIT, FORM.KEY-F5, FORM.WHEN-WINDOW-ACTIVATED, PU EDI_MSG_LOV, PU EXECUTE_FUNCTION, PU PRINT_REPORT, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED, TOOLBAR.RE_ENTER_QUERY.WHEN-BUTTON-PRESSED, TOOLBAR.SAVE.WHEN-BUTTON-PRESSED |
| CG$STARTUP_MODE | default (CHAR) / OLB | NORMAL | – | – |

### 12.1 :GLOBAL variables (19)

| Global | Read in | Written in |
|---|---|---|
| CG$HP_HFILE | BA_REPKG_REQS.KEY-HELP, BA_RPKG_RSLTD_ITEMS.KEY-HELP, BA_STRG_REQ_ITEM2.KEY-HELP, FORM.KEY-HELP | BA_REPKG_REQS.KEY-HELP, BA_RPKG_RSLTD_ITEMS.KEY-HELP, BA_STRG_REQ_ITEM2.KEY-HELP, FORM.KEY-HELP |
| CG$HP_HPATH | BA_REPKG_REQS.KEY-HELP, BA_RPKG_RSLTD_ITEMS.KEY-HELP, BA_STRG_REQ_ITEM2.KEY-HELP, FORM.KEY-HELP | FORM.PRE-FORM |
| CG$QUERY_MODE | FORM.KEY-MENU, FORM.ON-POPULATE-DETAILS, FORM.WHEN-NEW-BLOCK-INSTANCE, PU CG$WHEN_NEW_FORM_INSTANCE | PU CG$WHEN_NEW_FORM_INSTANCE |
| EXECUTE_QUERY_NOW | BA_REPKG_REQS.PRE-QUERY, BA_STRG_REQ_ITEM2.GDS_DESC.WHEN-NEW-ITEM-INSTANCE | BA_REPKG_REQS.PRE-QUERY, BA_REPKG_REQS.REPKG_REQ_DT.WHEN-NEW-ITEM-INSTANCE, BA_STRG_REQ_ITEM2.GDS_DESC.WHEN-NEW-ITEM-INSTANCE, BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ.WHEN-VALIDATE-ITEM, FORM.WHEN-NEW-FORM-INSTANCE, PU CALL_REPKG_REQ_NBR_LOV … (+1) |
| EXIT | TOOLBAR.EXIT.WHEN-BUTTON-PRESSED | – |
| FROM_EXEC_FUNS | BA_REPKG_REQS.PRE-UPDATE | FORM.POST-FORM (ERASE), FORM.WHEN-NEW-FORM-INSTANCE, PU EXEC_FUNS |
| FROM_MASTER_BLOCK | BA_STRG_REQ_ITEM2.PRE-QUERY | BA_RPKG_RSLTD_ITEMS.KEY-DELREC, BA_STRG_REQ_ITEM2.GDS_DESC.WHEN-NEW-ITEM-INSTANCE, FORM.POST-FORM (ERASE), FORM.WHEN-NEW-FORM-INSTANCE, PU CALL_REPKG_REQ_NBR_LOV |
| PKG_TYPE_CD | BA_RPKG_RSLTD_ITEMS.PKG_TYPE_CD.KEY-LISTVAL | BA_RPKG_RSLTD_ITEMS.PKG_TYPE_CD.KEY-LISTVAL |
| PKG_TYPE_DESC | BA_RPKG_RSLTD_ITEMS.PKG_TYPE_CD.KEY-LISTVAL | BA_RPKG_RSLTD_ITEMS.PKG_TYPE_CD.KEY-LISTVAL |
| PORT_CD | BA_REPKG_REQS.PRE-QUERY, BA_STRG_REQ_ITEM2.PRE-QUERY, PU CALL_STRG_REQ_NBR_LOV | BA_REPKG_REQS.ACCEPT.WHEN-BUTTON-PRESSED, BA_REPKG_REQS.PRE-QUERY (ERASE), BA_REPKG_REQS.REPKG_REQ_DT.WHEN-NEW-ITEM-INSTANCE, BA_RPKG_RSLTD_ITEMS.KEY-DELREC, BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ.WHEN-VALIDATE-ITEM, PU ACCEPT_REQ … (+2) |
| REPKG_REQ_COUNT | BA_REPKG_REQS.REPKG_REQ_DT.WHEN-NEW-ITEM-INSTANCE, BA_REPKG_REQS.REPKG_REQ_NBR.WHEN-VALIDATE-ITEM | BA_REPKG_REQS.REPKG_REQ_DT.WHEN-NEW-ITEM-INSTANCE, FORM.POST-FORM (ERASE), FORM.WHEN-NEW-FORM-INSTANCE |
| REPKG_REQ_DT | BA_REPKG_REQS.PRE-QUERY, PU CALL_REPKG_REQ_NBR_LOV | BA_REPKG_REQS.PRE-QUERY (ERASE), BA_REPKG_REQS.REPKG_REQ_DT.WHEN-NEW-ITEM-INSTANCE |
| REPKG_REQ_NBR | BA_REPKG_REQS.PRE-QUERY, PU CALL_REPKG_REQ_NBR_LOV | BA_REPKG_REQS.PRE-QUERY (ERASE), BA_REPKG_REQS.REPKG_REQ_DT.WHEN-NEW-ITEM-INSTANCE |
| RSLTD_QUERY_ONLY | BA_RPKG_RSLTD_ITEMS.WHEN-NEW-RECORD-INSTANCE | FORM.POST-FORM (ERASE), FORM.WHEN-NEW-FORM-INSTANCE, PU SET_REPKG_ORDER_STATUS |
| STRD_ITEM_SEQ | BA_STRG_REQ_ITEM2.PRE-QUERY, PU CALL_STRD_ITEM_LOV | BA_REPKG_REQS.ACCEPT.WHEN-BUTTON-PRESSED, BA_RPKG_RSLTD_ITEMS.KEY-DELREC, BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ.WHEN-VALIDATE-ITEM, PU ACCEPT_REQ |
| STRG_REQ_COUNT | BA_REPKG_REQS.STRG_REQ_NBR.WHEN-VALIDATE-ITEM | BA_REPKG_REQS.STRG_REQ_NBR.WHEN-VALIDATE-ITEM, FORM.POST-FORM (ERASE), FORM.WHEN-NEW-FORM-INSTANCE |
| STRG_REQ_DT | BA_STRG_REQ_ITEM2.PRE-QUERY, PU CALL_STRG_REQ_NBR_LOV | BA_REPKG_REQS.ACCEPT.WHEN-BUTTON-PRESSED, BA_RPKG_RSLTD_ITEMS.KEY-DELREC, BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ.WHEN-VALIDATE-ITEM, PU ACCEPT_REQ, PU CALL_STRD_ITEM_LOV, PU CALL_STRG_REQ_NBR_LOV |
| STRG_REQ_NBR | BA_STRG_REQ_ITEM2.PRE-QUERY, PU CALL_STRG_REQ_NBR_LOV | BA_REPKG_REQS.ACCEPT.WHEN-BUTTON-PRESSED, BA_RPKG_RSLTD_ITEMS.KEY-DELREC, BA_STRG_REQ_ITEM2.STRD_ITEM_SEQ.WHEN-VALIDATE-ITEM, PU ACCEPT_REQ, PU CALL_STRD_ITEM_LOV, PU CALL_STRG_REQ_NBR_LOV |
| SYSTEM_OBJ | PU EXECUTE_FUNCTION | PU EXECUTE_FUNCTION (DEFAULT_VALUE) |

### 12.2 :SYSTEM variables (16)

| Variable | Used in |
|---|---|
| BLOCK_STATUS | FORM.KEY-CLRBLK, FORM.KEY-CLRREC |
| COORDINATION_OPERATION | FORM.ON-CLEAR-DETAILS |
| CURRENT_BLOCK | BA_RPKG_RSLTD_ITEMS.WHEN-NEW-RECORD-INSTANCE |
| CURRENT_FORM | TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED |
| CURSOR_BLOCK | BA_REPKG_REQS.GOODS_ORIGIN_CD.KEY-LISTVAL, BA_REPKG_REQS.L_SDP_PORT_NAME.KEY-LISTVAL, BA_REPKG_REQS.OWNER_NAME.KEY-LISTVAL, BA_REPKG_REQS.PORT_CD.KEY-LISTVAL, BA_REPKG_REQS.REPKG_REQ_DT.KEY-F4, BA_REPKG_REQS.REPKG_REQ_DT.KEY-LISTVAL … (+36) |
| CURSOR_ITEM | BA_REPKG_REQS.GOODS_ORIGIN_CD.KEY-LISTVAL, BA_REPKG_REQS.L_SDP_PORT_NAME.KEY-LISTVAL, BA_REPKG_REQS.OWNER_NAME.KEY-LISTVAL, BA_REPKG_REQS.PORT_CD.KEY-LISTVAL, BA_REPKG_REQS.REPKG_REQ_DT.KEY-F4, BA_REPKG_REQS.REPKG_REQ_DT.KEY-LISTVAL … (+36) |
| CURSOR_RECORD | BA_REPKG_REQS.GOODS_ORIGIN_CD.KEY-LISTVAL, BA_REPKG_REQS.L_SDP_PORT_NAME.KEY-LISTVAL, BA_REPKG_REQS.OWNER_NAME.KEY-LISTVAL, BA_REPKG_REQS.PORT_CD.KEY-LISTVAL, BA_REPKG_REQS.REPKG_REQ_DT.KEY-F4, BA_REPKG_REQS.REPKG_REQ_DT.KEY-LISTVAL … (+34) |
| CURSOR_VALUE | BA_REPKG_REQS.REPKG_REQ_DT.WHEN-VALIDATE-ITEM, BA_REPKG_REQS.STRG_REQ_DT.WHEN-VALIDATE-ITEM, TITLE.SYSTEM_DATE.WHEN-VALIDATE-ITEM |
| FORM_STATUS | FORM.KEY-CLRFRM, TOOLBAR.SAVE.WHEN-BUTTON-PRESSED |
| MASTER_BLOCK | FORM.ON-CLEAR-DETAILS |
| MESSAGE_LEVEL | BA_REPKG_REQS.CANCEL_ALL_RSLTD_ITEMS.WHEN-BUTTON-PRESSED, BA_RPKG_RSLTD_ITEMS.KEY-DELREC, PU DEL_ALL_ITEMS_PROC |
| MODE | BA_REPKG_REQS.GOODS_ORIGIN_CD.KEY-LISTVAL, BA_REPKG_REQS.L_SDP_PORT_NAME.KEY-LISTVAL, BA_REPKG_REQS.OWNER_NAME.KEY-LISTVAL, BA_REPKG_REQS.PORT_CD.KEY-LISTVAL, BA_REPKG_REQS.REPKG_REQ_DT.KEY-F4, BA_REPKG_REQS.REPKG_REQ_DT.KEY-LISTVAL … (+36) |
| RECORD_STATUS | BA_REPKG_REQS.WHEN-NEW-RECORD-INSTANCE, BA_RPKG_RSLTD_ITEMS.WHEN-NEW-RECORD-INSTANCE, BA_STRG_REQ_ITEM2.WHEN-NEW-RECORD-INSTANCE, PU SET_REPKG_ORDER_STATUS, PU SHOW_BUTTONS |
| TRIGGER_BLOCK | FORM.KEY-CLRBLK, FORM.KEY-CLRREC, FORM.KEY-CQUERY, FORM.KEY-ENTQRY, FORM.ON-CLEAR-DETAILS |
| TRIGGER_ITEM | BA_REPKG_REQS.REPKG_REQ_DT.WHEN-VALIDATE-ITEM, BA_REPKG_REQS.STRG_REQ_DT.WHEN-VALIDATE-ITEM, TITLE.SYSTEM_DATE.WHEN-VALIDATE-ITEM |
| TRIGGER_RECORD | BA_REPKG_REQS.POST-QUERY, BA_RPKG_RSLTD_ITEMS.POST-QUERY, BA_STRG_REQ_ITEM2.POST-QUERY |


## 13. Menu & Security

### 13.1 Menu and functions

| Property | Value |
|---|---|
| Menu module | `CIC_MENU`; opened from the menu (no caller parameters) |
| Callers | none (menu form) |
| Functions (TMPLT / EXEC_FUNS) | `TRNFR2REVIEW`, `REJECT_REQ`, `ACCEPT_REQ`, `CRRCT_REQ`, `DEL_ALL` (data functions), `PRINT_REQ` (report), `OPEN_IN_ITEMS` / `OPEN_OUT_ITEMS` (modules SPSS4130 / SPSS4140 with `P_PORT_CD`, `P_REQ_NBR`, `P_REQ_DT` of the storage request); `ADJ_FUNS` enables them by request status and storage origin |
| Security | the rights come from the f345 Page Functions list / application privileges; `SET_REPKG_ORDER_STATUS` makes the request query only by status, `P_USER_TYPE` and `JOB_ID` |

## 14. Risk Assessment

| # | Risk | Location | Level | Reason | Proposed APEX approach |
|---|---|---|---|---|---|
| 1 | Balance arithmetic on the client (`WHEN-VALIDATE-RECORD` / `WHEN-REMOVE-RECORD` move `PKGS_QTY_BALC` / `PKGS_WGT_BALC` of the item while rows are typed) | BA_RPKG_RSLTD_ITEMS | High | the grid rows are saved one by one on the server | `BA_RPKG_RSLTD_ITEMS_SAVE_ROW` checks and moves the balances per row; balances shown read only (D2) |
| 2 | Single-record item block navigated by `STRD_ITEM_SEQ` + `EXECUTE_QUERY` | BA_STRG_REQ_ITEM2 | Medium | no record navigation in a Form region | Popup LOV + submit `ITEM_QUERY` + `BA_STRG_REQ_ITEM2_PRE_QUERY` (D3) |
| 3 | Attach / detach of the item through `REPKG_REQ_NBR` / `DT` (POST-QUERY, PRE-UPDATE, KEY-DELREC) | BA_STRG_REQ_ITEM2 | Medium | Forms updates the item as a side effect | `BA_STRG_REQ_ITEM2_SAVE_ROW` after the grid save (D10) |
| 4 | `ACCEPT_REQ` books the remaining balances as new results after a second confirm (18-270) | PU ACCEPT_REQ | Medium | two dialogs | one confirm text (D8), the inserts in `EXEC_FUNS` |
| 5 | Query-only by status / user type / job, BL of EDI status 4, transhipment BL, exit items | SET_REPKG_ORDER_STATUS, WHEN-NEW-BLOCK-INSTANCE, WHEN-NEW-RECORD-INSTANCE | Medium | per-record properties | read-only conditions + refusals in the saves (D12) |
| 6 | Fiscal-year numbering through `REVENUE.GET_FISCAL_YEAR_START` | BA_REPKG_REQS.PRE-INSERT | Low | external package | called from `SPSS4200.PRE_INSERT` (D7) |

## 15. Open Questions / Missing Sources

| # | Open question / missing source | Status (2026-12-05) | Why it matters | Needed from |
|---|---|---|---|---|
| 1 | Report of `PRINT_REQ` (RDF) | not converted: `CALL_FUNCTION` builds the ARD link of `<REPORT>_ARD` (D6) | printing | report conversion |
| 2 | SC_SYSTEM_OBJECTS function rows of SPSS4200 (`SYS_OS_FILE_NAME` = function code, `FUN_MODULE` = SPSS4130 / SPSS4140 / the report) | needed by `CALL_FUNCTION` | OPEN_IN_ITEMS / OPEN_OUT_ITEMS / PRINT_REQ | administrators |
| 3 | `REVENUE.GET_FISCAL_YEAR_START`, `ACTIVITY_DB.ADD_ACTIVITY`, `STR_DB.GETARBMSG` (messages 18-n) | database packages | numbering, activity log, Arabic texts | DBA (grants) |
| 4 | The APEX-only texts (no record / no item / function not available) | written in Arabic in the package | user messages | business confirmation |
| 5 | NIB library frame triggers | not converted (frame behaviour = f345 shell) | – | – |
