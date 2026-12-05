# SPSS4140 – Inventory & Migration Risk Assessment

- **Form:** SPSS4140 (window «بسم الله الرحمن الرحيم»): items and containers of a bonded-area storage request whose goods come from the customs yard (`GOODS_ORIGIN_CD` 1). The header `BA_STRG_REQS` (single record, query only), and on the tab canvas `CG$M_TAB_1` the detail blocks `BA_STRG_REQ_ITEMS` (tab «أصناف الطلب»: a manifest BL is attached on insert by `ATTCH_BL_ITEMS` and detached on delete by `DETACH_BL_ITEMS`) and `BA_STRG_CNTNRS` (tab «الحاويات بالطلب»: alternate containers, status 3). Side-menu functions `CNTNR_UNPACK`, `ADD_NEW_CNTNR`, `MV_ALL_ITEMS_TO_NEW_CNTNR`, `MV_ITEM_TO_NEW_CNTNR`. Opened by SPSS4120 function `OPEN_OUT_ITEMS` with `P_PORT_CD` / `P_REQ_NBR` / `P_REQ_DT`.
- **Source:** `forms/SPSS/SPSS4140_fmb.xml` (frmf2xml output)
- **Target:** Oracle APEX 21.2 on Oracle Database 12.1.0.2, application **203530** (SPSS, built from f345), CLAUDE.md §4b, §4c

## 1. Summary

**Complexity: HIGH** · **business logic: HIGH** (BL attach / detach across VSSL_BL_ITEMS, BA_STRG_REQ_ITEMS and BA_STRG_CNTNRS, BL validity and X-ray / gate checks, four container functions, activity log) · **Effort ESTIMATE: 3 developer-days** (converted 2026-12-05, not compiled / imported)

### 1.1 Counts

| Object | Count | Notes |
|---|---|---|
| Blocks | 8 | 3 base-table: `BA_STRG_REQS` (header, query only), `BA_STRG_REQ_ITEMS` (insert / delete, custom DML `ON-INSERT` / `ON-DELETE`), `BA_STRG_CNTNRS` (insert while `ADD_NEW_CNTNR`, update / delete of status 3); `CG$CTRL` + OLB frame TITLE, EDI_MSG, LSIDE, TOOLBAR |
| Items | 170 | BA_STRG_REQS 14, BA_STRG_REQ_ITEMS 47, BA_STRG_CNTNRS 26, CG$CTRL 3, frame 80 |
| Triggers | 329 (164 with code) | Form 34 · Block 30 · Item 265 |
| Trigger PL/SQL lines | 5,127 total / 4,088 active | business ≈ 600 active lines (BL / item checks, ON-INSERT / ON-DELETE, container checks) |
| Program units | 65 | 2,734 total / 2,092 active; business: `ATTCH_BL_ITEMS`, `DETACH_BL_ITEMS`, `IS_BL_VALID`, `DISP_BL_DATA`, `UPDT_BL_STATUS`, `CNTNR_UNPACK`, `MOVE_ALL_CNTNR_ITEMS`, `EXEC_FUNS`, `ADJ_FUNS`, `GET_NEXT_*_SEQ`, LOV-form callers |
| Relations | 0 | master-detail by Designer block synchronisation (joins PORT_CD / STRG_REQ_NBR / STRG_REQ_DT) |
| LOVs / record groups | 6 / 7 | manifest type, container type, vessel container, alternate container, ISN type; LOV forms LOV_VSSL_MFSTS, LOV_VSSL_BLS, LOV_VSSL_BL_ITEMS, LOV_BA_STRG_CNTNRS, LOV_BA_STRG_REQS, LOV_BA_STRG_ITEMS |
| Canvases / Windows | 6 / 1 | CG$PAGE_1 (header) + tab canvas CG$M_TAB_1 (2 tab pages) + OLB frame canvases |
| Module parameters | 24 | frame parameters + caller parameters `P_PORT_CD`, `P_REQ_NBR`, `P_REQ_DT` |
| Alerts / visual attributes | 10 / 51 | OLB alerts |
| Attached libraries | 17 | CIC_LIB, CIC_AMSG, NIB frame … |

### 1.2 Complexity rubric

| Metric | Value | Category |
|---|---|---|
| Data blocks | 3 base-table | Medium |
| Triggers | 164 with code, ≈ 35 business | High |
| Lines of PL/SQL | ≈ 1,000 business lines (triggers + program units) | High |
| Master–detail | 1 level, 2 details on tabs | Medium |
| Called forms / libraries | 6 LOV forms, activity log, BL status updates | High |
| Special features | caller parameters, Hijri dates in keys, custom DML, side-menu functions, decimal weights, query-only by status | High |

## 2. Module header

| Property | Value |
|---|---|
| Form name | SPSS4140 |
| Title | SPSS4140 |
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
  SPSS4140

MODIFIED
  APPDEV248       16/06/26  11:35 created by Form Generator for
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
  BASE   BA_STRG_REQ_ITEMS             SEL INS UPD DEL
  BASE   BA_STRG_CNTNRS                SEL INS UPD DEL

REFERENTIAL INTEGRITY RULES
Block BA_STRG_REQ_ITEMS
  Deletion of BA_STRG_REQ_ITEMS prevented if BA_OUT_ITEMS records exist
  Foreign key(s): OTI_SRI_FK
  Deletion of BA_STRG_REQ_ITEMS prevented if BA_RPKG_RSLTD_ITEMS records exist
  Foreign key(s): RRI_SRI_FK
Block BA_STRG_CNTNRS
  Deletion of BA_STRG_CNTNRS prevented if BA_STRG_REQ_ITEMS records exist
  Foreign key(s): SRI_BSC_FK

WARNINGS - 16/06/26  11:35
  01362: Popup list has too many values; 7 valid values (maximum is
         5)
  01001: No PL/SQL block text for button item
         BA_STRG_REQS.REQ_NBR_LOV_BUT; Button has no functionality.
  01474: Combo-box list style invalid
  01280: display length = 6, item length = 5;
  01001: No PL/SQL block text for button item
         BA_STRG_REQ_ITEMS.STRD_ITEM_LOV_BUT; Button has no
         functionality.
  01362: Popup list has too many values; 7 valid values (maximum is
         5)
  01001: No PL/SQL block text for button item
         BA_STRG_REQ_ITEMS.MFST_NBR_LOV; Button has no
         functionality.
  01001: No PL/SQL block text for button item
         BA_STRG_REQ_ITEMS.BL_SEQ_BTN; Button has no functionality.
  01001: No PL/SQL block text for button item
         BA_STRG_REQ_ITEMS.BL_ITEMS_SEQ_BUT; Button has no
         functionality.
  01474: Combo-box list style invalid
  01280: display length = 6, item length = 5;
  01001: No PL/SQL block text for button item
         BA_STRG_CNTNRS.STRD_CNT_LOV_BUT; Button has no
         functionality.
  01196: Column Usage BA_STRG_CNTNRS.MFST_DT has display length 15
         but format of length 10
  01280: display length = 4, item length = 3;
  01280: display length = 4, item length = 3;
  01001: No PL/SQL block text for button item
         BA_STRG_CNTNRS.CNTNR_TYPE_LOV_BUT; Button has no
         functionality.
  01474: Combo-box list style invalid
  01157: Foreign key item(s) in BA_STRG_CNTNRS not enterable; those
         in lookup not a unique key  (CNTNR_RMRKS - ملاحظــــــات
         الشحــــن)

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
| BA_STRG_REQ_ITEMS | BA_STRG_REQ_ITEMS | same as query source (default) | base-table | default/OLB | 4 | – | ORDER BY STRD_ITEM_SEQ | default/OLB | default/OLB | default/OLB | default/OLB | CG$M_TAB_1 | cic_olb.olb:CGSO$BLOCK |
| BA_STRG_CNTNRS | BA_STRG_CNTNRS | same as query source (default) | base-table | default/OLB | 4 | – | ORDER BY STRD_CNTNR_SEQ | default/OLB | default/OLB | default/OLB | default/OLB | CG$M_TAB_1 | cic_olb.olb:CGSO$BLOCK |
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
  ...    MFST_TYPE                     SEL INS
  ...    MFST_NBR                      SEL INS UPD
  ...    MFST_DT                       SEL INS UPD
  ...    BL_SEQ                        SEL INS UPD
  ...    BL_ITEM_SEQ                   SEL INS UPD NUL
  ...    TRNFR_SRCE_SAUDI_PORT_CD      SEL INS UPD NUL
  ...    GDS_DESC                      SEL INS UPD
  ...    PKG_TYPE_CD                   SEL INS UPD
  ...    ACTL_QTY                      SEL INS UPD
  ...    STRD_CNTNR_SEQ                SEL INS UPD NUL
  ...    TRNFRD_SHPMT_SEQ              SEL INS UPD NUL
  ...    GDS_TYPE_CD                   SEL INS UPD
  ...    ITEM_MARK                     SEL INS UPD NUL
  ...    ACTL_WGT                      SEL INS UPD
  ...    PKGS_WGT_BALC                 SEL INS
  ...    STRG_REQ_NBR                  SEL INS
  ...    STRG_REQ_DT                   SEL INS
  ...    PORT_CD                       SEL INS
  ...    REPKG_REQ_DT                  SEL
  ...    REPKG_REQ_NBR                 SEL INS UPD NUL
  ...    ITEM_RMRKS                    SEL INS UPD NUL
  ...    NEW_STRD_CNTNR_SEQ            SEL INS UPD NUL
  ...    STRD_ITEM_STA                 SEL INS UPD NUL
  ...    PKGS_QTY_BALC                 SEL INS

JOIN CONDITION
  BA_STRG_REQ_ITEMS.STRG_REQ_NBR = BA_STRG_REQS.STRG_REQ_NBR
  BA_STRG_REQ_ITEMS.STRG_REQ_DT = BA_STRG_REQS.STRG_REQ_DT
  BA_STRG_REQ_ITEMS.PORT_CD = BA_STRG_REQS.PORT_CD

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
  BASE   BA_STRG_CNTNRS                SEL INS UPD DEL
  ...    STRD_CNTNR_SEQ                SEL INS     NUL
  ...    MFST_NBR                      SEL INS     NUL
  ...    MFST_DT                       SEL INS     NUL
  ...    ORIGL_VSSL_CNTNR_SEQ          SEL INS     NUL
  ...    CNTNR_MRK                     SEL INS UPD
  ...    CNTNR_TYPE_CD                 SEL INS UPD
  ...    ACTL_TARE_WGT                 SEL INS UPD
  ...    GDS_WGT                       SEL INS UPD
  ...    MFST_TYPE                         INS     NUL
  ...    TRNFRD_SHPMT_SEQ              SEL INS     NUL
  ...    TRNFR_SRCE_SAUDI_PORT_CD      SEL INS     NUL
  ...    STRG_REQ_NBR                  SEL INS
  ...    STRG_REQ_DT                   SEL INS
  ...    SEAL_NBR                      SEL INS     NUL
  ...    CNTNR_RMRKS                   SEL INS UPD NUL
  ...    STRD_CNTNR_STA                SEL INS     NUL
  ...    PORT_CD                       SEL INS

JOIN CONDITION
  BA_STRG_CNTNRS.STRG_REQ_NBR = BA_STRG_REQS.STRG_REQ_NBR
  BA_STRG_CNTNRS.STRG_REQ_DT = BA_STRG_REQS.STRG_REQ_DT
  BA_STRG_CNTNRS.PORT_CD = BA_STRG_REQS.PORT_CD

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

### 4.6 Block `BA_STRG_REQ_ITEMS` (47 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | STRD_ITEM_SEQ | – | CGSO$NUMBER | – | 5 | STRD_ITEM_SEQ | – | – | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | ·/false/· | المسلسل بالطلـب | – | مسلسل الصنف بطلب التخزين |
| 2 | STRD_ITEM_LOV_BUT | – | CGSO$LOV_BUT | – | 2 | – | false | – | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | – | – | – | – |
| 3 | MFST_TYPE | – | CGSO$POP_MD | Number | 2 | MFST_TYPE | – | – | CGFK$BA_STRG_REQ_ITEMS_MFST_TY | 1 | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | ·/false/· | نوع المانفيست | – | 1=مانفيست وارد; 2=مانفيست صادر بضائع; 3=مانفيست صادر بترول; 4=مسافنة وارد -مباشر; 5=مسافنة صادر-مباشر; 6=صادر ايداع; 7=وارد من  الايداع/اسواق حرة |
| 4 | MFST_NBR2 | – | CGSO$NUMBER_MD | – | 7 | MFST_NBR | – | – | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | – | رقــم المـانفيست | – | رقم المانفيست |
| 5 | MFST_NBR_LOV | – | CGSO$LOV_BUT | – | 2 | – | false | true | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | – | – | – | – |
| 6 | MFST_DT2 | – | CGSO$HDATE_ARB_DO | – | – | MFST_DT | – | true | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | – | تاريخه | – | تاريخ المانفيست |
| 7 | VYG_NBR | – | CGSO$CHAR_ARB_DO | – | 15 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | ·/·/true | رقــــم الرحلـه | – | رقم الرحلة |
| 8 | VSSL_ARBC_NAME | – | CGSO$CHAR_ARB_DO | – | 100 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | ·/·/true | اســم البــاخـــرة | – | اسم الباخرة |
| 9 | ARRVL_DT | – | CGSO$HDATE_ARB_DO | – | – | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | false/false/· | تاريخ وصـول | – | تاريخ الوصول للميناء |
| 10 | BL_SEQ2 | – | CGSO$CHAR_ARB | Number | 10 | BL_SEQ | – | true | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | – | مسلسل البوليصة | – | مسلسل البوليصة |
| 11 | BL_SEQ_BTN | – | CGSO$LOV_BUT | – | 2 | – | false | true | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | – | – | – | – |
| 12 | BL_NBR | – | CGSO$CHAR_ARB_DO | – | 25 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | ·/·/true | رقمها الأصلي | – | الرقم الأصلي للبوليصة |
| 13 | BL_TOT_ITEMS | – | CGSO$CHAR_ARB_DO | Number | 5 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | ·/·/true | عدد أصنـــاف | – | اجمالي عدد الأصناف بالبوليصة |
| 14 | BL_TOT_KG_WGT | – | CGSO$CHAR_ARB_DO | Number | 22 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | ·/·/true | الوزن | – | الوزن الأجمالي للبوليصة |
| 15 | BL_ITEM_SEQ | – | CGSO$NUMBER | – | 5 | BL_ITEM_SEQ | – | – | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | – | مسلسل الصنـــف | – | المسلسل بالبوليصة |
| 16 | BL_ITEMS_SEQ_BUT | – | CGSO$LOV_BUT | – | 2 | – | false | true | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | – | – | – | – |
| 17 | VBI_GDS_TYPE_CD | – | CGSO$CHAR_ARB_DO | Number | 3 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | – | نـوع البضـاعة | – | رمز نوع البضاعة |
| 18 | VSSL_GDS_TYPE_DESC | – | CGSO$CHAR_ARB_DO | – | 60 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | ·/·/false | – | – | نوع البضاعة |
| 19 | ITEM_GDS_DESC | – | CGSO$CHAR_ARB_DO | – | 200 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | ·/·/true | وصـــف الصنـــف | – | وصف الصنف |
| 20 | ITEM_MARK | – | CGSO$CHAR_EN_DO_MLINE | – | 22 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | ·/·/true | علامة/شاسيه | – | العلامة المميزة/الشاسيه |
| 21 | VBI_PKG_TYPE_CD | – | CGSO$CHAR_ARB_DO | Number | 4 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | – | نـــــوع الطـــــرد | – | رمز نوع الطرد |
| 22 | VSSL_PKG_TYPE_DESC | – | CGSO$CHAR_ARB_DO | – | 60 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | ·/·/false | – | – | مسمي نوع الطرد |
| 23 | VBI_ACTL_QTY | – | CGSO$CHAR_ARB_DO | Number | 18 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | – | الكميه | – | وزن الصنف الوارد فعليا |
| 24 | VBI_ACTL_WGT | – | CGSO$CHAR_ARB_DO | Number | 18 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | – | وزن الصنـــف | – | وزن الصنف الفعلي |
| 25 | VBI_CNTNR_SEQ | – | CGSO$CHAR_ARB_DO | Number | 5 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | – | مسلسل الحــاوية | – | مسلسل الحاوية |
| 26 | CNTNR_MRK | – | CGSO$CHAR_ARB_DO | – | 25 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | ·/·/true | العلامة المميزة | – | العلامة المميزة |
| 27 | TRNFR_SRCE_SAUDI_PORT_CD | – | CGSO$NUMBER | – | 4 | TRNFR_SRCE_SAUDI_PORT_CD | – | – | – | – | – | – | false | false/false/false | جمرك التحويل | – | – |
| 28 | GDS_DESC | – | CGSO$CHAR_MD | – | 200 | GDS_DESC | – | false | – | – | – | – | false | false/false/false | وصف الصنف | – | وصف الصنف |
| 29 | PKG_TYPE_CD | – | CGSO$NUMBER_MD | – | 4 | PKG_TYPE_CD | – | false | – | – | – | – | false | false/false/false | نوع الطرد | – | رمز نوع الطرد |
| 30 | ACTL_QTY | – | CGSO$NUMBER_MD | – | 18 | ACTL_QTY | – | false | – | – | – | – | false | false/false/false | الكمية | – | الكمية الفعلية بعد المعاينة بالمنطقة |
| 31 | STRD_CNTNR_SEQ | – | CGSO$NUMBER | – | 5 | STRD_CNTNR_SEQ | – | – | – | – | – | – | false | false/false/false | مسلسل الحاوية | – | مسلسل الحاوية |
| 32 | TRNFRD_SHPMT_SEQ | – | CGSO$NUMBER | – | 4 | TRNFRD_SHPMT_SEQ | – | – | – | – | – | – | false | false/false/false | مسلسل ارسالية محولة | – | – |
| 33 | GDS_TYPE_CD | – | CGSO$NUMBER_MD | – | 3 | GDS_TYPE_CD | – | false | – | – | – | – | false | false/false/false | نوع البضاعة | – | رمز نوع البضاعة |
| 34 | STRD_ITEM_MARK | – | CGSO$CHAR_EN | – | 22 | ITEM_MARK | – | – | – | – | – | – | false | false/false/false | العلامة المميزة | – | العلامة المميزة |
| 35 | ACTL_WGT | – | CGSO$NUMBER_MD | – | 18 | ACTL_WGT | – | false | – | – | – | – | false | false/false/false | الوزن | – | الوزن الفعلي بعد المعاينة بالمنطقة |
| 36 | PKGS_WGT_BALC | – | CGSO$NUMBER_MD | – | 18 | PKGS_WGT_BALC | – | false | – | – | – | – | false | false/false/false | الوزن المتبقي كرصيد | – | الوزن المتبقي كرصيد |
| 37 | STRG_REQ_NBR | – | CGSO$NUMBER_MD | – | 7 | STRG_REQ_NBR | – | false | – | – | – | – | false | false/false/false | رقم طلب التخزين | BA_STRG_REQS.STRG_REQ_NBR | رقم طلب التخزين |
| 38 | STRG_REQ_DT | – | CGSO$HDATE_ARB_DO | – | – | STRG_REQ_DT | – | false | – | – | – | – | false | false/false/false | تاريخ الطلب | BA_STRG_REQS.STRG_REQ_DT | تاريخ الطلب |
| 39 | PORT_CD | – | CGSO$NUMBER_MD | – | 4 | PORT_CD | – | false | – | – | – | – | false | false/false/false | رمز جمرك التسجيل | BA_STRG_REQS.PORT_CD | رمز جمرك التسجيل |
| 40 | REPKG_REQ_DT | – | CGSO$DATE_MD | – | – | REPKG_REQ_DT | – | false | – | – | – | – | false | false/false/false | تاريخ الطلب | – | تاريخ الطلب |
| 41 | REPKG_REQ_NBR | – | CGSO$NUMBER | – | 7 | REPKG_REQ_NBR | – | – | – | – | – | – | false | false/false/false | رقم طلب اعادة التغليف | – | رقم طلب اعادة التغليف |
| 42 | STRD_ITEM_RMRKS | – | CGSO$CHAR | – | 200 | ITEM_RMRKS | – | – | – | – | – | – | false | false/false/false | ملاحظات التخزين | – | ملاحظات |
| 43 | NEW_STRD_CNTNR_SEQ | – | CGSO$NUMBER | – | 5 | NEW_STRD_CNTNR_SEQ | – | – | CGFK$BA_STRG_REQ_ITEMS_NEW_STR | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | – | الحاوية البديلــــة | – | مسلسل الحاوية البديلة - list of values available |
| 44 | NEW_STRD_CNTNR_SEQ2 | – | CGSO$LOV_BUT | – | – | – | – | – | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | – | – | – | – |
| 45 | L_BSC_CNTNR_MRK | – | CGSO$CHAR_EN_DO_MLINE | – | 25 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | ·/·/true | – | – | علامة الحاوية |
| 46 | STRD_ITEM_STA | – | CGSO$COMBO_DO | Number | 2 | STRD_ITEM_STA | – | – | – | 1 | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | true/true/· | حالة التعبئة | – | 1=نفس الحالة عند التخزين بدون تغيير; 2=مفرغ من الحاوية بالايداع; 3=منقول الى حاوية بديلة بالايداع |
| 47 | PKGS_QTY_BALC | – | CGSO$NUMBER_MD | – | 18 | PKGS_QTY_BALC | – | false | – | – | – | – | false | false/false/false | رصيد كمية الصنف | – | رصيد كمية الصنف |

### 4.7 Block `BA_STRG_CNTNRS` (26 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | STRD_CNTNR_SEQ | – | CGSO$NUMBER | – | 5 | STRD_CNTNR_SEQ | – | – | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | ·/false/· | مسلسل الحاوية بالطلب | – | مسلسل الحاوية |
| 2 | STRD_CNT_LOV_BUT | – | CGSO$LOV_BUT | – | 2 | – | false | – | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | – | – | – | – |
| 3 | VSSL_MFST_NBR | – | CGSO$NUMBER | – | 7 | MFST_NBR | – | – | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | false/false/· | مـانفيسـت البـــاخــــرة | – | رقم المانفيست |
| 4 | VSSL_MFST_DT | – | CGSO$HDATE_ARB_DO | – | – | MFST_DT | – | – | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | false/false/· | تاريخ المانفيسـت | – | تاريخ المانفيست |
| 5 | VSSL_CNTNR_SEQ | – | CGSO$NUMBER | – | 5 | ORIGL_VSSL_CNTNR_SEQ | – | – | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | false/false/· | مسلسل بالمـانفيســــت | – | مسلسل الحاوية بالشحن |
| 6 | VC_CNTNR_MRK | – | CGSO$CHAR_MD | – | 25 | – | false | false | – | – | – | – | false | false/false/false | العـلامـة المميــزه | – | العلامة المميزة |
| 7 | STRD_CNTNR_MRK | – | CGSO$CHAR_CNTNR_MRK | – | 25 | CNTNR_MRK | – | true | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | – | العـلامـة المميــزه | – | علامة الحاوية |
| 8 | VC_CNTNR_TYPE_CD | – | CGSO$NUMBER_MD | – | 3 | – | false | false | – | – | – | – | false | false/false/false | نــــوع الحــــــاويــــــة | – | رمز نوع الحاوية |
| 9 | STRD_CNTNR_TYPE_CD | – | CGSO$NUMBER_MD | – | 3 | CNTNR_TYPE_CD | – | – | CGFK$BA_STRG_CNTNRS_STRD_CNTNR | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | – | نــــوع الحــــــاويــــــة | – | رمز نوع الحاوية - list of values available |
| 10 | CNTNR_TYPE_LOV_BUT | – | CGSO$LOV_BUT | – | 2 | – | false | true | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | – | – | – | – |
| 11 | VSSL_CNTNR_TYPE | – | CGSO$CHAR_ARB_DO | – | 40 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | ·/·/true | – | – | نوع الحاوية |
| 12 | VC_ACTL_TARE_WT | – | CGSO$NUMBER_MD | – | 18 | – | false | false | – | – | – | – | false | false/false/false | وزن الحـــاويــة فــارغ | – | وزن فارغة الحاوية |
| 13 | STRD_CNTNR_TARE_WGT | – | CGSO$NUMBER_MD | – | 18 | ACTL_TARE_WGT | – | – | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | – | وزن الحـــاويــة فــارغ | – | وزن فارغة الحاوية |
| 14 | VC_GOODS_WT | – | CGSO$NUMBER_MD | – | 18 | – | false | false | – | – | – | – | false | false/false/false | وزن البضــــاعــة | – | وزن البضاعة بالحاوية |
| 15 | STRD_CNTNR_GDS_WGT | – | CGSO$NUMBER_MD | – | 18 | GDS_WGT | – | – | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | – | وزن البضــــاعــة | – | وزن البضاعة |
| 16 | VC_CNTNR_RMRKS | – | CGSO$CHAR_ARB_DO | – | 200 | – | false | false | CGFK$BA_STRG_CNTNRS_VC_CNTNR_R | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | true/·/· | ملاحظــــــات الشحــــن | – | ملاحظات على الحاوية - list of values available |
| 17 | VC_SHPG_AGNT_NBR | – | CGSO$NUMBER_MD | – | 5 | – | false | false | – | – | – | – | false | false/false/false | رقم وكيل الشحن | – | رقم وكيل الشحن |
| 18 | VSSL_MFST_TYPE | – | CGSO$NUMBER | – | 2 | MFST_TYPE | – | – | CGDV$BA_STRG_CNTNRS_VSSL_MFST_ | 1 | – | – | false | false/false/false | نوع المانفست | – | نوع المانفست - list of values available |
| 19 | TRNFRD_SHPMT_SEQ | – | CGSO$NUMBER | – | 4 | TRNFRD_SHPMT_SEQ | – | – | – | – | – | – | false | false/false/false | Trnfrd Shpmt Seq | – | – |
| 20 | TRNFR_SRCE_SAUDI_PORT_CD | – | CGSO$NUMBER | – | 4 | TRNFR_SRCE_SAUDI_PORT_CD | – | – | – | – | – | – | false | false/false/false | Trnfr Srce Saudi Port Cd | – | – |
| 21 | STRG_REQ_NBR | – | CGSO$NUMBER_MD | – | 7 | STRG_REQ_NBR | – | false | – | – | – | – | false | false/false/false | رقم طلب التخزين | BA_STRG_REQS.STRG_REQ_NBR | رقم طلب التخزين |
| 22 | STRG_REQ_DT | – | CGSO$HDATE_ARB_DO | – | – | STRG_REQ_DT | – | false | – | – | – | – | false | false/false/false | تاريخ الطلب | BA_STRG_REQS.STRG_REQ_DT | تاريخ الطلب |
| 23 | STRD_SEAL_NBR | – | CGSO$CHAR | – | 20 | SEAL_NBR | – | – | – | – | – | – | false | false/false/false | رقم الرصاص | – | رقم رصاص الحاوية |
| 24 | STRD_CNTNR_RMRKS | – | CGSO$CHAR | – | 200 | CNTNR_RMRKS | – | – | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | – | ملاحظـــــات التخزيــــن | – | ملاحظات |
| 25 | STRD_CNTNR_STA | – | CGSO$COMBO_DO | Number | 2 | STRD_CNTNR_STA | – | – | – | 1 | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | true/·/· | حــــــــالة التعبئـــــــة | – | 1=نفس حالة التخزين بدون تغيير; 2=تم تفريغها و تحويلها الى صنف بطلب التخزين; 3=حاوية بديلة مضافة لطلب التخزين |
| 26 | PORT_CD | – | CGSO$NUMBER_MD | – | 4 | PORT_CD | – | false | – | – | – | – | false | false/false/false | رمز جمرك التسجيل | BA_STRG_REQS.PORT_CD | رمز جمرك التسجيل |

### 4.8 Block `CG$CTRL` (3 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | CG$PAGE_1_LIST | – | CGSO$DEFAULT_ITEM_CT | – | 2000 | – | – | – | – | – | – | – | false | – | – | – | – |
| 2 | CG$WINDOWCGSO$WINDOW_1_PAGE | – | CGSO$DEFAULT_ITEM_CT | – | – | – | – | – | – | – | – | – | false | – | – | – | – |
| 3 | CG$LAST_CANVAS | – | CGSO$DEFAULT_ITEM_CT | – | – | – | – | – | – | – | – | – | false | – | – | – | – |


## 5. Relations (master–detail)

**None.** The XML contains 0 `<Relation>` elements. Base-table block(s): `BA_STRG_REQS`, `BA_STRG_REQ_ITEMS`, `BA_STRG_CNTNRS`; the other 5 are control blocks.

## 6. Triggers


### 6.0 Trigger index

| # | Level | Owner | Trigger | Lines (total / active) | Exec. hierarchy | Source | Program units called |
|---|---|---|---|---|---|---|---|
| 1 | Form | FORM | KEY-EDIT | 21 / 1 | default (Override) | XML | – |
| 2 | Form | FORM | KEY-DUPREC | 10 / 1 | default (Override) | XML | – |
| 3 | Form | FORM | PRE-FORM | 40 / 13 | default (Override) | XML | INIT_FORM |
| 4 | Form | FORM | WHEN-NEW-FORM-INSTANCE | 170 / 31 | default (Override) | XML | CG$WHEN_NEW_FORM_INSTANCE |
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
| 231 | Block | BA_STRG_REQ_ITEMS | ON-ERROR | 123 / 100 | default (Override) | XML | CGTE$CHECK_CONSTRAINT_VIO |
| 232 | Block | BA_STRG_REQ_ITEMS | POST-QUERY | 91 / 72 | default (Override) | XML | CG$SPSS4140_GLOBALS, CGFK$QRY_BA_STRG_REQ_ITEMS_SRI |
| 233 | Block | BA_STRG_REQ_ITEMS | PRE-QUERY | 70 / 54 | default (Override) | XML | CG$SPSS4140_GLOBALS |
| 234 | Block | BA_STRG_REQ_ITEMS | KEY-DELREC | 15 / 9 | default (Override) | XML | – |
| 235 | Block | BA_STRG_REQ_ITEMS | KEY-HELP | 116 / 114 | default (Override) | XML | – |
| 236 | Block | BA_STRG_REQ_ITEMS | ON-DELETE | 19 / 16 | default (Override) | XML | DETACH_BL_ITEMS |
| 237 | Block | BA_STRG_REQ_ITEMS | ON-INSERT | 8 / 7 | default (Override) | XML | ATTCH_BL_ITEMS |
| 238 | Block | BA_STRG_REQ_ITEMS | POST-UPDATE | 3 / 3 | default (Override) | XML | – |
| 239 | Block | BA_STRG_REQ_ITEMS | PRE-DELETE | 5 / 4 | default (Override) | XML | – |
| 240 | Block | BA_STRG_REQ_ITEMS | PRE-INSERT | 5 / 4 | default (Override) | XML | – |
| 241 | Block | BA_STRG_REQ_ITEMS | WHEN-NEW-BLOCK-INSTANCE | 7 / 7 | default (Override) | XML | – |
| 242 | Block | BA_STRG_REQ_ITEMS | WHEN-NEW-RECORD-INSTANCE | 41 / 30 | default (Override) | XML | – |
| 243 | Item | BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ | KEY-LISTVAL | 74 / 66 | default (Override) | XML | – |
| 244 | Item | BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ | WHEN-VALIDATE-ITEM | 20 / 18 | default (Override) | XML | CGUV$CHK_SRI_PK |
| 245 | Item | BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ | KEY-NEXT-ITEM | 15 / 12 | default (Override) | XML | – |
| 246 | Item | BA_STRG_REQ_ITEMS.STRD_ITEM_LOV_BUT | WHEN-BUTTON-PRESSED | 7 / 5 | default (Override) | XML | – |
| 247 | Item | BA_STRG_REQ_ITEMS.MFST_TYPE | WHEN-VALIDATE-ITEM | 54 / 51 | default (Override) | XML | CGFK$CHK_BA_STRG_REQ_ITEMS_SRI |
| 248 | Item | BA_STRG_REQ_ITEMS.MFST_NBR2 | KEY-LISTVAL | 38 / 35 | default (Override) | XML | SHOW_VSSL_MNFST_LOV |
| 249 | Item | BA_STRG_REQ_ITEMS.MFST_NBR2 | WHEN-VALIDATE-ITEM | 101 / 86 | default (Override) | XML | CGFK$CHK_BA_STRG_REQ_ITEMS_SRI, REQ_MFST_NUM, SHOW_VSSL_MNFST_LOV |
| 250 | Item | BA_STRG_REQ_ITEMS.MFST_NBR_LOV | WHEN-BUTTON-PRESSED | 7 / 5 | default (Override) | XML | – |
| 251 | Item | BA_STRG_REQ_ITEMS.MFST_DT2 | WHEN-VALIDATE-ITEM | 14 / 12 | default (Override) | XML | – |
| 252 | Item | BA_STRG_REQ_ITEMS.VYG_NBR | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 253 | Item | BA_STRG_REQ_ITEMS.VSSL_ARBC_NAME | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 254 | Item | BA_STRG_REQ_ITEMS.ARRVL_DT | WHEN-VALIDATE-ITEM | 14 / 12 | default (Override) | XML | – |
| 255 | Item | BA_STRG_REQ_ITEMS.BL_SEQ2 | KEY-LISTVAL | 86 / 77 | default (Override) | XML | – |
| 256 | Item | BA_STRG_REQ_ITEMS.BL_SEQ2 | WHEN-VALIDATE-ITEM | 51 / 47 | default (Override) | XML | CGFK$CHK_BA_STRG_REQ_ITEMS_SRI, DISP_BL_DATA, IS_BL_VALID |
| 257 | Item | BA_STRG_REQ_ITEMS.BL_SEQ_BTN | WHEN-BUTTON-PRESSED | 7 / 5 | default (Override) | XML | – |
| 258 | Item | BA_STRG_REQ_ITEMS.BL_NBR | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 259 | Item | BA_STRG_REQ_ITEMS.BL_TOT_ITEMS | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 260 | Item | BA_STRG_REQ_ITEMS.BL_TOT_KG_WGT | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 261 | Item | BA_STRG_REQ_ITEMS.BL_ITEM_SEQ | KEY-LISTVAL | 105 / 93 | default (Override) | XML | – |
| 262 | Item | BA_STRG_REQ_ITEMS.BL_ITEM_SEQ | WHEN-VALIDATE-ITEM | 204 / 189 | default (Override) | XML | CGFK$CHK_BA_STRG_REQ_ITEMS_SRI |
| 263 | Item | BA_STRG_REQ_ITEMS.BL_ITEMS_SEQ_BUT | WHEN-BUTTON-PRESSED | 7 / 5 | default (Override) | XML | – |
| 264 | Item | BA_STRG_REQ_ITEMS.VBI_GDS_TYPE_CD | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 265 | Item | BA_STRG_REQ_ITEMS.VSSL_GDS_TYPE_DESC | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 266 | Item | BA_STRG_REQ_ITEMS.ITEM_GDS_DESC | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 267 | Item | BA_STRG_REQ_ITEMS.ITEM_MARK | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 268 | Item | BA_STRG_REQ_ITEMS.VBI_PKG_TYPE_CD | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 269 | Item | BA_STRG_REQ_ITEMS.VSSL_PKG_TYPE_DESC | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 270 | Item | BA_STRG_REQ_ITEMS.VBI_ACTL_QTY | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 271 | Item | BA_STRG_REQ_ITEMS.VBI_ACTL_WGT | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 272 | Item | BA_STRG_REQ_ITEMS.VBI_CNTNR_SEQ | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 273 | Item | BA_STRG_REQ_ITEMS.CNTNR_MRK | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 274 | Item | BA_STRG_REQ_ITEMS.TRNFR_SRCE_SAUDI_PORT_CD | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 275 | Item | BA_STRG_REQ_ITEMS.PKG_TYPE_CD | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 276 | Item | BA_STRG_REQ_ITEMS.ACTL_QTY | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 277 | Item | BA_STRG_REQ_ITEMS.STRD_CNTNR_SEQ | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 278 | Item | BA_STRG_REQ_ITEMS.TRNFRD_SHPMT_SEQ | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 279 | Item | BA_STRG_REQ_ITEMS.GDS_TYPE_CD | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 280 | Item | BA_STRG_REQ_ITEMS.STRD_ITEM_MARK | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 281 | Item | BA_STRG_REQ_ITEMS.ACTL_WGT | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 282 | Item | BA_STRG_REQ_ITEMS.PKGS_WGT_BALC | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 283 | Item | BA_STRG_REQ_ITEMS.STRG_REQ_NBR | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 284 | Item | BA_STRG_REQ_ITEMS.STRG_REQ_DT | WHEN-VALIDATE-ITEM | 14 / 12 | default (Override) | XML | – |
| 285 | Item | BA_STRG_REQ_ITEMS.PORT_CD | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 286 | Item | BA_STRG_REQ_ITEMS.REPKG_REQ_NBR | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 287 | Item | BA_STRG_REQ_ITEMS.NEW_STRD_CNTNR_SEQ | KEY-LISTVAL | 77 / 69 | default (Override) | XML | – |
| 288 | Item | BA_STRG_REQ_ITEMS.NEW_STRD_CNTNR_SEQ | WHEN-VALIDATE-ITEM | 31 / 26 | default (Override) | XML | – |
| 289 | Item | BA_STRG_REQ_ITEMS.NEW_STRD_CNTNR_SEQ2 | WHEN-BUTTON-PRESSED | 6 / 4 | default (Override) | XML | – |
| 290 | Item | BA_STRG_REQ_ITEMS.L_BSC_CNTNR_MRK | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 291 | Item | BA_STRG_REQ_ITEMS.PKGS_QTY_BALC | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 292 | Block | BA_STRG_CNTNRS | ON-ERROR | 113 / 90 | default (Override) | XML | CGTE$CHECK_CONSTRAINT_VIO |
| 293 | Block | BA_STRG_CNTNRS | POST-QUERY | 45 / 40 | default (Override) | XML | CGFK$QRY_BA_STRG_CNTNRS_BSC_VC |
| 294 | Block | BA_STRG_CNTNRS | PRE-INSERT | 15 / 13 | default (Override) | XML | CGSF$CLR_BA_STRG_CNTNRS_BSC_VC, GET_NEXT_CNTNR_SEQ |
| 295 | Block | BA_STRG_CNTNRS | PRE-QUERY | 25 / 17 | default (Override) | XML | CGSF$CLR_BA_STRG_CNTNRS_BSC_VC |
| 296 | Block | BA_STRG_CNTNRS | KEY-DELREC | 15 / 9 | default (Override) | XML | – |
| 297 | Block | BA_STRG_CNTNRS | KEY-HELP | 46 / 44 | default (Override) | XML | – |
| 298 | Block | BA_STRG_CNTNRS | ON-INSERT | 6 / 6 | default (Override) | XML | – |
| 299 | Block | BA_STRG_CNTNRS | WHEN-NEW-BLOCK-INSTANCE | 7 / 7 | default (Override) | XML | – |
| 300 | Block | BA_STRG_CNTNRS | WHEN-NEW-RECORD-INSTANCE | 35 / 33 | default (Override) | XML | – |
| 301 | Item | BA_STRG_CNTNRS.STRD_CNTNR_SEQ | KEY-LISTVAL | 74 / 66 | default (Override) | XML | – |
| 302 | Item | BA_STRG_CNTNRS.STRD_CNTNR_SEQ | WHEN-VALIDATE-ITEM | 20 / 18 | default (Override) | XML | CGUV$CHK_BSC_PK |
| 303 | Item | BA_STRG_CNTNRS.STRD_CNTNR_SEQ | KEY-NEXT-ITEM | 21 / 9 | default (Override) | XML | – |
| 304 | Item | BA_STRG_CNTNRS.STRD_CNT_LOV_BUT | WHEN-BUTTON-PRESSED | 7 / 5 | default (Override) | XML | – |
| 305 | Item | BA_STRG_CNTNRS.VSSL_MFST_NBR | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 306 | Item | BA_STRG_CNTNRS.VSSL_MFST_DT | WHEN-VALIDATE-ITEM | 14 / 12 | default (Override) | XML | – |
| 307 | Item | BA_STRG_CNTNRS.VSSL_CNTNR_SEQ | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 308 | Item | BA_STRG_CNTNRS.STRD_CNTNR_MRK | WHEN-VALIDATE-ITEM | 41 / 36 | default (Override) | XML | – |
| 309 | Item | BA_STRG_CNTNRS.STRD_CNTNR_MRK | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 310 | Item | BA_STRG_CNTNRS.VC_CNTNR_TYPE_CD | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 311 | Item | BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD | KEY-LISTVAL | 73 / 64 | default (Override) | XML | – |
| 312 | Item | BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD | WHEN-VALIDATE-ITEM | 40 / 33 | default (Override) | XML | CGFK$CHK_BA_STRG_CNTNRS_BSC_CT |
| 313 | Item | BA_STRG_CNTNRS.CNTNR_TYPE_LOV_BUT | WHEN-BUTTON-PRESSED | 7 / 5 | default (Override) | XML | – |
| 314 | Item | BA_STRG_CNTNRS.VSSL_CNTNR_TYPE | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 315 | Item | BA_STRG_CNTNRS.VC_ACTL_TARE_WT | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 316 | Item | BA_STRG_CNTNRS.STRD_CNTNR_TARE_WGT | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 317 | Item | BA_STRG_CNTNRS.STRD_CNTNR_TARE_WGT | WHEN-VALIDATE-ITEM | 7 / 6 | default (Override) | XML | – |
| 318 | Item | BA_STRG_CNTNRS.VC_GOODS_WT | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 319 | Item | BA_STRG_CNTNRS.STRD_CNTNR_GDS_WGT | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 320 | Item | BA_STRG_CNTNRS.STRD_CNTNR_GDS_WGT | WHEN-VALIDATE-ITEM | 15 / 13 | default (Override) | XML | – |
| 321 | Item | BA_STRG_CNTNRS.VC_CNTNR_RMRKS | KEY-LISTVAL | 46 / 43 | default (Override) | XML | CGSF$CLR_BA_STRG_CNTNRS_BSC_VC |
| 322 | Item | BA_STRG_CNTNRS.VC_CNTNR_RMRKS | WHEN-VALIDATE-ITEM | 43 / 38 | default (Override) | XML | CGFK$LKP_BA_STRG_CNTNRS_BSC_VC, CGSF$CLR_BA_STRG_CNTNRS_BSC_VC |
| 323 | Item | BA_STRG_CNTNRS.VC_SHPG_AGNT_NBR | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 324 | Item | BA_STRG_CNTNRS.VSSL_MFST_TYPE | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 325 | Item | BA_STRG_CNTNRS.TRNFRD_SHPMT_SEQ | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 326 | Item | BA_STRG_CNTNRS.TRNFR_SRCE_SAUDI_PORT_CD | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 327 | Item | BA_STRG_CNTNRS.STRG_REQ_NBR | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 328 | Item | BA_STRG_CNTNRS.STRG_REQ_DT | WHEN-VALIDATE-ITEM | 14 / 12 | default (Override) | XML | – |
| 329 | Item | BA_STRG_CNTNRS.PORT_CD | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |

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
- Lines: 170 total / 31 active (non-blank, non-comment)
- Built-ins: EXECUTE_QUERY, GET_ITEM_PROPERTY, GO_BLOCK, SET_ITEM_PROPERTY
- Program units (form): CG$WHEN_NEW_FORM_INSTANCE
- Library / DB package calls: CGBS2$.SET_COORD_STYLE, CGBS2$.SET_QRY_ON_ENTRY, CGTE$OTHER_EXCEPTIONS, INTRFACE.POPULATE_LIST_WITH_QUERY, NIB.WHEN_NEW_FORM_INSTANCE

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
	:global.current_ver := 7;
	:global.current_DT := '13-03-2018' ;
	:global.current_version := '('||:global.current_ver||'-('||:global.current_DT||')' ;
END;

DECLARE

 RG_NAME CONSTANT VARCHAR2(30) := GET_ITEM_PROPERTY('BA_STRG_REQ_ITEMS.MFST_TYPE',ITEM_NAME);
 RG_ID RECORDGROUP;

BEGIN
 :GLOBAL.Execute_Query_Now := 0;

 IF :parameter.p_req_nbr IS NOT NULL
 THEN
	EXECUTE_QUERY(NO_VALIDATE);
	GO_BLOCK('BA_STRG_REQ_ITEMS');
 END IF;
     INTRFACE.POPULATE_LIST_WITH_QUERY('BA_STRG_REQ_ITEMS.MFST_TYPE','SELECT RV_MEANING,to_char(RV_LOW_VALUE) FROM CG_REF_CODES WHERE RV_DOMAIN= ''MFST_TYPES'' AND RV_LOW_VALUE IN(''1'',''4'',''6'')');
     SET_ITEM_PROPERTY('BA_STRG_REQS.PORT_CD',QUERY_ONLY,PROPERTY_TRUE);
     SET_ITEM_PROPERTY('BA_STRG_REQS.STRG_REQ_NBR',QUERY_ONLY,PROPERTY_TRUE);
     SET_ITEM_PROPERTY('BA_STRG_REQS.STRG_REQ_DT',QUERY_ONLY,PROPERTY_TRUE);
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
          Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(13, 'This <p1> does not exist', 'MFST_TYPE,BL_ITEM_SEQ,BL_SEQ,MFST_NBR' ), 'E', 'OFG', 13);
        ELSIF (constraint_name = 'SRI_TS_FK') THEN
          Des$Form_errors.PUSH('مسلسل ارسالية منقولة غير صحيح', 'E', 'OFG', 0);
        ELSIF (constraint_name = 'SRI_SGT_FK') THEN
          Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(13, 'This <p1> does not exist', 'نوع البضاعة' ), 'E', 'OFG', 13);
        ELSIF (constraint_name = 'SRI_REPRQ_FK') THEN
          Des$Form_errors.PUSH('رقم الطلب غير صحيح', 'E', 'OFG', 0);
        ELSIF (constraint_name = 'SRI_PT_FK') THEN
          Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(13, 'This <p1> does not exist', 'نوع الطرد' ), 'E', 'OFG', 13);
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
- Lines: 91 total / 72 active (non-blank, non-comment)
- Built-ins: NAME_IN, SET_BLOCK_PROPERTY, SET_RECORD_PROPERTY, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CG$SPSS4140_GLOBALS, CGFK$QRY_BA_STRG_REQ_ITEMS_SRI
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH

```plsql
/* CGFK$QRY_LOOKUP_DATA */
/* Query lookup data for the foreign key(s) */
BEGIN
  IF (    name_in('BA_STRG_REQ_ITEMS.MFST_NBR2') IS NOT NULL
      AND name_in('BA_STRG_REQ_ITEMS.MFST_DT2') IS NOT NULL
      AND name_in('BA_STRG_REQ_ITEMS.BL_SEQ2') IS NOT NULL
      AND name_in('BA_STRG_REQ_ITEMS.BL_ITEM_SEQ') IS NOT NULL
      AND name_in('BA_STRG_REQ_ITEMS.MFST_TYPE') IS NOT NULL
      AND name_in('BA_STRG_REQ_ITEMS.PORT_CD') IS NOT NULL) THEN
    BEGIN
      CGFK$QRY_BA_STRG_REQ_ITEMS_SRI(
        :BA_STRG_REQ_ITEMS.ARRVL_DT              /* MOD: Value in Item :BA_STRG_REQ_ITEMS.ARRVL_DT.                                                                                                                                           */
       ,:BA_STRG_REQ_ITEMS.VSSL_ARBC_NAME        /* MOD: Value in Item :BA_STRG_REQ_ITEMS.VSSL_ARBC_NAME.                                                                                                                                     */
       ,:BA_STRG_REQ_ITEMS.VYG_NBR               /* MOD: Value in Item :BA_STRG_REQ_ITEMS.VYG_NBR.                                                                                                                                            */
       ,:BA_STRG_REQ_ITEMS.BL_TOT_KG_WGT         /* MOD: Value in Item :BA_STRG_REQ_ITEMS.BL_TOT_KG_WGT.                                                                                                                                      */
       ,:BA_STRG_REQ_ITEMS.BL_TOT_ITEMS          /* MOD: Value in Item :BA_STRG_REQ_ITEMS.BL_TOT_ITEMS.                                                                                                                                       */
       ,:BA_STRG_REQ_ITEMS.BL_NBR                /* MOD: Value in Item :BA_STRG_REQ_ITEMS.BL_NBR.                                                                                                                                             */
       ,:BA_STRG_REQ_ITEMS.VSSL_PKG_TYPE_DESC    /* MOD: Value in Item :BA_STRG_REQ_ITEMS.VSSL_PKG_TYPE_DESC.                                                                                                                                 */
       ,:BA_STRG_REQ_ITEMS.VSSL_GDS_TYPE_DESC    /* MOD: Value in Item :BA_STRG_REQ_ITEMS.VSSL_GDS_TYPE_DESC.                                                                                                                                 */
	 ,:BA_STRG_REQ_ITEMS.CNTNR_MRK             /* MOD: Value in Item :BA_STRG_REQ_ITEMS.CNTNR_MRK.                                                                                                                                          */
       ,:BA_STRG_REQ_ITEMS.VBI_CNTNR_SEQ         /* MOD: Value in Item :BA_STRG_REQ_ITEMS.VBI_CNTNR_SEQ.                                                                                                                                      */
       ,:BA_STRG_REQ_ITEMS.VBI_ACTL_WGT          /* MOD: Value in Item :BA_STRG_REQ_ITEMS.VBI_ACTL_WGT.                                                                                                                                       */
       ,:BA_STRG_REQ_ITEMS.VBI_ACTL_QTY          /* MOD: Value in Item :BA_STRG_REQ_ITEMS.VBI_ACTL_QTY.                                                                                                                                       */
       ,:BA_STRG_REQ_ITEMS.VBI_PKG_TYPE_CD       /* MOD: Value in Item :BA_STRG_REQ_ITEMS.VBI_PKG_TYPE_CD.                                                                                                                                    */
       ,:BA_STRG_REQ_ITEMS.ITEM_MARK             /* MOD: Value in Item :BA_STRG_REQ_ITEMS.ITEM_MARK.                                                                                                                                          */
       ,:BA_STRG_REQ_ITEMS.ITEM_GDS_DESC         /* MOD: Value in Item :BA_STRG_REQ_ITEMS.ITEM_GDS_DESC.                                                                                                                                      */
       ,:BA_STRG_REQ_ITEMS.VBI_GDS_TYPE_CD       /* MOD: Value in Item :BA_STRG_REQ_ITEMS.VBI_GDS_TYPE_CD.                                                                                                                                    */
       ,:BA_STRG_REQ_ITEMS.MFST_NBR2             /* IN : Value in Item :BA_STRG_REQ_ITEMS.MFST_NBR2.                                                                                                                                          */
       ,:BA_STRG_REQ_ITEMS.PORT_CD               /* IN : Value in Item :BA_STRG_REQ_ITEMS.PORT_CD.                                                                                                                                            */
       ,:BA_STRG_REQ_ITEMS.BL_SEQ2               /* IN : Value in Item :BA_STRG_REQ_ITEMS.BL_SEQ2.                                                                                                                                            */
       ,:BA_STRG_REQ_ITEMS.BL_ITEM_SEQ           /* IN : Value in Item :BA_STRG_REQ_ITEMS.BL_ITEM_SEQ.                                                                                                                                        */
       ,:BA_STRG_REQ_ITEMS.MFST_TYPE             /* IN : Value in Item :BA_STRG_REQ_ITEMS.MFST_TYPE.                                                                                                                                          */
       ,:BA_STRG_REQ_ITEMS.MFST_DT2             );   /* IN : Value in Item :BA_STRG_REQ_ITEMS.MFST_DT2.                                                                                                                                           */


    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(13, 'This <p1> does not exist', 'مسلسل الصنف,مسلسل البوليصة,رقم المانفيست,تاريخه' ), 'E', 'OFG', 13);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
    SET_RECORD_PROPERTY(:SYSTEM.TRIGGER_RECORD, 'BA_STRG_REQ_ITEMS', STATUS ,                 QUERY_STATUS);
  END IF;
END;
/* CGFK$RESET_BLOCK_WHERE_CLAUSE */
/* Resets block where clause */
BEGIN
  IF (CG$SPSS4140_GLOBALS.BA_STRG_REQ_ITEMS_WHERE <> 'first_time') THEN
    set_block_property('BA_STRG_REQ_ITEMS', DEFAULT_WHERE, CG$SPSS4140_GLOBALS.BA_STRG_REQ_ITEMS_WHERE);
    CG$SPSS4140_GLOBALS.BA_STRG_REQ_ITEMS_WHERE := 'first_time';
  END IF;
END;

BEGIN
	IF :BA_STRG_REQ_ITEMS.NEW_STRD_CNTNR_SEQ IS NOT NULL THEN
		SELECT  CNTNR_MRK
		INTO	  :BA_STRG_REQ_ITEMS.L_BSC_CNTNR_MRK
		FROM	  BA_STRG_CNTNRS
		WHERE   PORT_CD 	     = :BA_STRG_REQS.PORT_CD
		AND	  STRG_REQ_NBR   = :BA_STRG_REQS.STRG_REQ_NBR
		AND     STRG_REQ_DT    = :BA_STRG_REQS.STRG_REQ_DT
		AND	  STRD_CNTNR_SEQ = :BA_STRG_REQ_ITEMS.NEW_STRD_CNTNR_SEQ;

	END IF;

	IF  :BA_STRG_REQ_ITEMS.GDS_TYPE_CD IS NOT NULL THEN
		SELECT GDS_TYPE_DESC
		INTO :BA_STRG_REQ_ITEMS.VSSL_GDS_TYPE_DESC
		FROM SEA_GOODS_TYPES
		WHERE GDS_TYPE_CD = :BA_STRG_REQ_ITEMS.GDS_TYPE_CD;
	END IF;

	IF  :BA_STRG_REQ_ITEMS.PKG_TYPE_CD IS NOT NULL THEN
		SELECT PKG_TYPE_DESC
		INTO :BA_STRG_REQ_ITEMS.VSSL_PKG_TYPE_DESC
		FROM PKG_TYPES
		WHERE PKG_TYPE_CD = :BA_STRG_REQ_ITEMS.PKG_TYPE_CD;
	END IF;

/*
	IF :BA_STRG_REQ_ITEMS.STRD_ITEM_MARK IS NOT NULL THEN
		:BA_STRG_REQ_ITEMS.ITEM_MARK := :BA_STRG_REQ_ITEMS.STRD_ITEM_MARK;
	END IF;

*/

EXCEPTION

	WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
		RAISE FORM_TRIGGER_FAILURE;
END;
```

#### BA_STRG_REQ_ITEMS · PRE-QUERY

- Level: Block · Owner: `BA_STRG_REQ_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 70 total / 54 active (non-blank, non-comment)
- Built-ins: FIND_BLOCK, GET_BLOCK_PROPERTY, NAME_IN, SET_BLOCK_PROPERTY
- Program units (form): CG$SPSS4140_GLOBALS
- Library / DB package calls: CG$SPSS4140_GLOBALS.BA_STRG_REQ_ITEMS_WHERE, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE

```plsql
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
    IF ( CG$SPSS4140_GLOBALS.BA_STRG_REQ_ITEMS_WHERE = 'first_time') THEN
      CG$SPSS4140_GLOBALS.BA_STRG_REQ_ITEMS_WHERE := get_block_property(block_id, DEFAULT_WHERE);
    END IF;
    def_where := CG$SPSS4140_GLOBALS.BA_STRG_REQ_ITEMS_WHERE;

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
      def_where := add_and( def_where ) || '((STRG_REQ_NBR, STRG_REQ_DT, PORT_CD, nvl(to_char(NEW_STRD_CNTNR_SEQ), ''CG$NULL'')) IN '||'(SELECT STRG_REQ_NBR, STRG_REQ_DT, PORT_CD, nvl(to_char(STRD_CNTNR_SEQ), ''CG$NULL'') '||'FROM
          BA_STRG_CNTNRS WHERE '|| sub_where || '))';
    END IF;

    set_block_property(block_id, DEFAULT_WHERE, def_where);

  EXCEPTION
    WHEN VALUE_ERROR THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(33, 'Query criteria too complex - simplify and re-query'), 'E', 'OFG', 33);
      Des$Form_errors.RAISE_FAILURE;
  END;
END;

BEGIN
/*
	:BA_STRG_REQ_ITEMS.STRG_REQ_NBR := :BA_STRG_REQS.STRG_REQ_NBR;
	:BA_STRG_REQ_ITEMS.STRG_REQ_DT := :BA_STRG_REQS.STRG_REQ_DT;
	:BA_STRG_REQ_ITEMS.PORT_CD := :BA_STRG_REQS.PORT_CD;
*/
 	IF :GLOBAL.STRD_ITEM_SEQ IS NOT NULL THEN
		:BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ := :GLOBAL.STRD_ITEM_SEQ;
	END IF;
	:GLOBAL.Execute_Query_Now := 0;
	:GLOBAL.STRD_ITEM_SEQ := NULL;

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
- Lines: 116 total / 114 active (non-blank, non-comment)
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
END;
```

#### BA_STRG_REQ_ITEMS · ON-DELETE

- Level: Block · Owner: `BA_STRG_REQ_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 19 total / 16 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): DETACH_BL_ITEMS
- Library / DB package calls: STR.DISPARBMSG

```plsql
DECLARE

 VAR_BL_STA_CD NUMBER;
BEGIN
	SELECT BL_STA_CD INTO VAR_BL_STA_CD
	FROM VSSL_BLS
	WHERE PORT_CD = :BA_STRG_REQ_ITEMS.PORT_CD
	AND MFST_TYPE = :BA_STRG_REQ_ITEMS.MFST_TYPE
	AND MFST_NBR = :BA_STRG_REQ_ITEMS.MFST_NBR2
	AND MFST_DT = :BA_STRG_REQ_ITEMS.MFST_DT2
	AND BL_SEQ = :BA_STRG_REQ_ITEMS.BL_SEQ2;
	IF VAR_BL_STA_CD = 33 THEN
		--STR.DISPALERT('لا يمكن فصل البوليصة من منطقة الإيداع لوجود تعليمات عليها','ERROR');
		STR.DISPARBMSG(18,317,'ERROR');
		RAISE FORM_TRIGGER_FAILURE;
	END IF;
	DETACH_BL_ITEMS;

END;
```

#### BA_STRG_REQ_ITEMS · ON-INSERT

- Level: Block · Owner: `BA_STRG_REQ_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 8 total / 7 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): ATTCH_BL_ITEMS
- Library / DB package calls: –

```plsql
BEGIN
IF :GOODS_ORIGIN_CD = 2 THEN
	ATTCH_BL_ITEMS(:BL_ITEM_SEQ);
ELSE
	ATTCH_BL_ITEMS;
END IF;

END;
```

#### BA_STRG_REQ_ITEMS · POST-UPDATE

- Level: Block · Owner: `BA_STRG_REQ_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 3 total / 3 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
	:GLOBAL.CHANGE_CNTNR := 0;
END;
```

#### BA_STRG_REQ_ITEMS · PRE-DELETE

- Level: Block · Owner: `BA_STRG_REQ_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 5 total / 4 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
	:GLOBAL.BL_SEQ 		:= :BA_STRG_REQ_ITEMS.BL_SEQ2;
	:GLOBAL.BL_ITEM_SEQ	:= :BA_STRG_REQ_ITEMS.BL_ITEM_SEQ;

END;
```

#### BA_STRG_REQ_ITEMS · PRE-INSERT

- Level: Block · Owner: `BA_STRG_REQ_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 5 total / 4 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
	:GLOBAL.BL_SEQ 		:= :BA_STRG_REQ_ITEMS.BL_SEQ2;
	:GLOBAL.BL_ITEM_SEQ	:= :BA_STRG_REQ_ITEMS.BL_ITEM_SEQ;
	--:BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ := GET_NEXT_ITEM_SEQ;
END;
```

#### BA_STRG_REQ_ITEMS · WHEN-NEW-BLOCK-INSTANCE

- Level: Block · Owner: `BA_STRG_REQ_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 7 total / 7 active (non-blank, non-comment)
- Built-ins: CLEAR_BLOCK, EXECUTE_QUERY
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
	IF :GLOBAL.ATT_BL = 1 THEN
		CLEAR_BLOCK(NO_VALIDATE);
		EXECUTE_QUERY(NO_VALIDATE);
		:GLOBAL.ATT_BL := 0;
	END IF;
END;
```

#### BA_STRG_REQ_ITEMS · WHEN-NEW-RECORD-INSTANCE

- Level: Block · Owner: `BA_STRG_REQ_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 41 total / 30 active (non-blank, non-comment)
- Built-ins: SET_ITEM_PROPERTY
- Program units (form): –
- Library / DB package calls: INTRFACE.MAKE_BLOCK_FULL_OPERATION, INTRFACE.MAKE_BLOCK_QUERY_ONLY, INTRFACE.MAKE_FIELD_ENTRABLE

```plsql
BEGIN
	IF :BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ  IS NOT NULL AND (:BA_STRG_REQ_ITEMS.GDS_TYPE_CD IS  NULL    OR   :BA_STRG_REQ_ITEMS.GDS_TYPE_CD = 11)  THEN
		INTRFACE.Make_Block_Full_Operation('BA_STRG_REQ_ITEMS', TRUE, TRUE, TRUE);

		:BA_STRG_REQ_ITEMS.ITEM_GDS_DESC  := :BA_STRG_REQ_ITEMS.GDS_DESC;
		:BA_STRG_REQ_ITEMS.VBI_PKG_TYPE_CD  := :BA_STRG_REQ_ITEMS.PKG_TYPE_CD;
		:BA_STRG_REQ_ITEMS.VBI_ACTL_QTY  := :BA_STRG_REQ_ITEMS.ACTL_QTY;
		:BA_STRG_REQ_ITEMS.VBI_GDS_TYPE_CD  := :BA_STRG_REQ_ITEMS.GDS_TYPE_CD;
		:BA_STRG_REQ_ITEMS.ITEM_MARK  := :BA_STRG_REQ_ITEMS.STRD_ITEM_MARK;
		:BA_STRG_REQ_ITEMS.VBI_ACTL_WGT  := :BA_STRG_REQ_ITEMS.ACTL_WGT;
	END   IF;

	IF :BA_STRG_REQS.REQ_STA_CD = 4 OR  :BA_STRG_REQS.REQ_STA_CD = 6 THEN
		INTRFACE.Make_Block_Query_Only('BA_STRG_REQ_ITEMS');
	ELSE

		IF :BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ  IS NOT NULL AND :GLOBAL.CHANGE_CNTNR = :BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ THEN
			INTRFACE.Make_Block_Full_Operation('BA_STRG_REQ_ITEMS', FALSE, TRUE, FALSE);
--			:BA_STRG_REQ_ITEMS.STRD_ITEM_STA := 3;
--			SET_BLOCK_ITEMS('BA_STRG_REQ_ITEMS',UPDATE_ALLOWED,FALSE);
--			INTRFACE.MAKE_FIELD_ENTRABLE('BA_STRG_REQ_ITEMS.NEW_STRD_CNTNR_SEQ',TRUE);
--			SET_ITEM_PROPERTY('BA_STRG_REQ_ITEMS.NEW_STRD_CNTNR_SEQ',UPDATE_ALLOWED,PROPERTY_TRUE);
--			GO_ITEM('BA_STRG_REQ_ITEMS.NEW_STRD_CNTNR_SEQ');
			:GLOBAL.CHANGE_CNTNR := 0;

		ELSE
			IF :BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ IS NOT NULL AND :SYSTEM.RECORD_STATUS NOT IN ('NEW','INSERT') AND :BA_STRG_REQ_ITEMS.PKGS_WGT_BALC < :BA_STRG_REQ_ITEMS.ACTL_WGT THEN
				INTRFACE.Make_Block_Full_Operation('BA_STRG_REQ_ITEMS', TRUE, FALSE, FALSE);
			ELSE
				INTRFACE.Make_Block_Full_Operation('BA_STRG_REQ_ITEMS', TRUE, FALSE, TRUE);
			END IF;
			INTRFACE.MAKE_FIELD_ENTRABLE('BA_STRG_REQ_ITEMS.NEW_STRD_CNTNR_SEQ',FALSE);
			SET_ITEM_PROPERTY('BA_STRG_REQ_ITEMS.NEW_STRD_CNTNR_SEQ',UPDATE_ALLOWED,PROPERTY_FALSE);
		END IF;
	END IF;

	IF :BA_STRG_REQS.GOODS_ORIGIN_CD = 2 THEN
	     :BA_STRG_REQ_ITEMS.MFST_TYPE := 6;
	END IF;

END;
```

#### BA_STRG_CNTNRS · ON-ERROR

- Level: Block · Owner: `BA_STRG_CNTNRS` · Execution hierarchy: default (Override)
- Lines: 113 total / 90 active (non-blank, non-comment)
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
        ELSIF (err_code = 40509) THEN
          Des$Form_errors.PUSH(server_msg, 'I', 'OFG', 0);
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
- Lines: 45 total / 40 active (non-blank, non-comment)
- Built-ins: NAME_IN, SET_RECORD_PROPERTY, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CGFK$QRY_BA_STRG_CNTNRS_BSC_VC
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, STR.DISPARBMSG

```plsql
/* CGFK$QRY_LOOKUP_DATA */
/* Query lookup data for the foreign key(s) */
BEGIN
  IF (    name_in('BA_STRG_CNTNRS.VSSL_MFST_NBR') IS NOT NULL
      AND name_in('BA_STRG_CNTNRS.VSSL_MFST_DT') IS NOT NULL
      AND name_in('BA_STRG_CNTNRS.VSSL_CNTNR_SEQ') IS NOT NULL
      AND name_in('BA_STRG_CNTNRS.VSSL_MFST_TYPE') IS NOT NULL
      AND name_in('BA_STRG_CNTNRS.PORT_CD') IS NOT NULL) THEN
    BEGIN
      CGFK$QRY_BA_STRG_CNTNRS_BSC_VC(
        :BA_STRG_CNTNRS.VSSL_CNTNR_TYPE     /* MOD: Value in Item :BA_STRG_CNTNRS.VSSL_CNTNR_TYPE.                                                                                                                                            */
       ,:BA_STRG_CNTNRS.VC_SHPG_AGNT_NBR    /* MOD: Value in Item :BA_STRG_CNTNRS.VC_SHPG_AGNT_NBR.                                                                                                                                           */
       ,:BA_STRG_CNTNRS.VC_CNTNR_RMRKS      /* MOD: Value in Item :BA_STRG_CNTNRS.VC_CNTNR_RMRKS.                                                                                                                                             */
       ,:BA_STRG_CNTNRS.VC_GOODS_WT         /* MOD: Value in Item :BA_STRG_CNTNRS.VC_GOODS_WT.                                                                                                                                                */
       ,:BA_STRG_CNTNRS.VC_ACTL_TARE_WT     /* MOD: Value in Item :BA_STRG_CNTNRS.VC_ACTL_TARE_WT.                                                                                                                                            */
       ,:BA_STRG_CNTNRS.VC_CNTNR_TYPE_CD    /* MOD: Value in Item :BA_STRG_CNTNRS.VC_CNTNR_TYPE_CD.                                                                                                                                           */
       ,:BA_STRG_CNTNRS.VC_CNTNR_MRK        /* MOD: Value in Item :BA_STRG_CNTNRS.VC_CNTNR_MRK.                                                                                                                                               */
       ,:BA_STRG_CNTNRS.PORT_CD             /* IN : Value in Item :BA_STRG_CNTNRS.PORT_CD.                                                                                                                                                    */
       ,:BA_STRG_CNTNRS.VSSL_MFST_TYPE      /* IN : Value in Item :BA_STRG_CNTNRS.VSSL_MFST_TYPE.                                                                                                                                             */
       ,:BA_STRG_CNTNRS.VSSL_CNTNR_SEQ      /* IN : Value in Item :BA_STRG_CNTNRS.VSSL_CNTNR_SEQ.                                                                                                                                             */
       ,:BA_STRG_CNTNRS.VSSL_MFST_DT        /* IN : Value in Item :BA_STRG_CNTNRS.VSSL_MFST_DT.                                                                                                                                               */
       ,:BA_STRG_CNTNRS.VSSL_MFST_NBR  );   /* IN : Value in Item :BA_STRG_CNTNRS.VSSL_MFST_NBR.                                                                                                                                              */

    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        --Des$Form_errors.PUSH('مسلسل غير صحيح', 'E', 'OFG', 0);
	  STR.DISPARBMSG(18,199,'ERROR');
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
    SET_RECORD_PROPERTY(:SYSTEM.TRIGGER_RECORD, 'BA_STRG_CNTNRS', STATUS ,                 QUERY_STATUS);
  END IF;
END;

BEGIN
  IF :BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD IS NOT NULL THEN
	SELECT CNTNR_TYPE
	INTO  :BA_STRG_CNTNRS.VSSL_CNTNR_TYPE
	FROM CNTNR_TYPES
	WHERE CNTNR_TYPE_CD = :BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD;
   END IF;
EXCEPTION
	WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
		RAISE FORM_TRIGGER_FAILURE;
END;
```

#### BA_STRG_CNTNRS · PRE-INSERT

- Level: Block · Owner: `BA_STRG_CNTNRS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 15 total / 13 active (non-blank, non-comment)
- Built-ins: NAME_IN
- Program units (form): CGSF$CLR_BA_STRG_CNTNRS_BSC_VC, GET_NEXT_CNTNR_SEQ
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS

```plsql
BEGIN
	:BA_STRG_CNTNRS.STRD_CNTNR_SEQ := GET_NEXT_CNTNR_SEQ;
END;
/* CGFK$CLR_FK_ON_INS */
/* Clear foreign key columns if any optional columns are null */
BEGIN
  IF (name_in('BA_STRG_CNTNRS.VC_CNTNR_RMRKS') IS NULL) THEN
    BEGIN
      CGSF$CLR_BA_STRG_CNTNRS_BSC_VC;
    EXCEPTION
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
END;
```

#### BA_STRG_CNTNRS · PRE-QUERY

- Level: Block · Owner: `BA_STRG_CNTNRS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 25 total / 17 active (non-blank, non-comment)
- Built-ins: NAME_IN
- Program units (form): CGSF$CLR_BA_STRG_CNTNRS_BSC_VC
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS

```plsql
BEGIN
/*
	:BA_STRG_CNTNRS.STRG_REQ_NBR := :BA_STRG_REQS.STRG_REQ_NBR;
	:BA_STRG_CNTNRS.STRG_REQ_DT := :BA_STRG_REQS.STRG_REQ_DT;
	:BA_STRG_CNTNRS.PORT_CD := :BA_STRG_REQS.PORT_CD;
*/
 	IF :GLOBAL.STRD_CNTNR_SEQ IS NOT NULL THEN
		:BA_STRG_CNTNRS.STRD_CNTNR_SEQ := :GLOBAL.STRD_CNTNR_SEQ;
	END IF;
	:GLOBAL.Execute_Query_Now := 0;
	:GLOBAL.STRD_CNTNR_SEQ := NULL;

END;
/* CGFK$PQ_CLR_DEPS_OVF */
/* Clear dependent items, if this item is null. */
BEGIN
  IF (name_in('BA_STRG_CNTNRS.VC_CNTNR_RMRKS') IS NULL) THEN
    BEGIN
      CGSF$CLR_BA_STRG_CNTNRS_BSC_VC;
    EXCEPTION
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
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

#### BA_STRG_CNTNRS · ON-INSERT

- Level: Block · Owner: `BA_STRG_CNTNRS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 6 total / 6 active (non-blank, non-comment)
- Built-ins: INSERT_RECORD
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
	IF :GLOBAL.CNTNR_INS = 1 THEN
		INSERT_RECORD;
		:GLOBAL.CNTNR_INS := 0;
	END IF;
END;
```

#### BA_STRG_CNTNRS · WHEN-NEW-BLOCK-INSTANCE

- Level: Block · Owner: `BA_STRG_CNTNRS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 7 total / 7 active (non-blank, non-comment)
- Built-ins: CLEAR_BLOCK, EXECUTE_QUERY
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
	IF :GLOBAL.ATT_BL = 1 THEN
		CLEAR_BLOCK(NO_VALIDATE);
		EXECUTE_QUERY(NO_VALIDATE);
		:GLOBAL.ATT_BL := 1;
	END IF;
END;
```

#### BA_STRG_CNTNRS · WHEN-NEW-RECORD-INSTANCE

- Level: Block · Owner: `BA_STRG_CNTNRS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 35 total / 33 active (non-blank, non-comment)
- Built-ins: CREATE_RECORD, GO_ITEM, SET_ITEM_PROPERTY
- Program units (form): –
- Library / DB package calls: INTRFACE.MAKE_BLOCK_FULL_OPERATION, INTRFACE.MAKE_BLOCK_QUERY_ONLY, INTRFACE.MAKE_FIELD_ENTRABLE

```plsql
BEGIN
	SET_ITEM_PROPERTY('BA_STRG_CNTNRS.STRD_CNTNR_MRK',INSERT_ALLOWED,PROPERTY_TRUE);
	SET_ITEM_PROPERTY('BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD',INSERT_ALLOWED,PROPERTY_TRUE);
	SET_ITEM_PROPERTY('BA_STRG_CNTNRS.STRD_CNTNR_TARE_WGT',INSERT_ALLOWED,PROPERTY_TRUE);
	SET_ITEM_PROPERTY('BA_STRG_CNTNRS.STRD_CNTNR_GDS_WGT',INSERT_ALLOWED,PROPERTY_TRUE);
	SET_ITEM_PROPERTY('BA_STRG_CNTNRS.STRD_CNTNR_RMRKS',INSERT_ALLOWED,PROPERTY_TRUE);
	INTRFACE.MAKE_FIELD_ENTRABLE('BA_STRG_CNTNRS.VC_CNTNR_RMRKS',FALSE);
		IF :GLOBAL.CNTNR_INS = 1 THEN
			INTRFACE.Make_Block_Full_Operation('BA_STRG_CNTNRS', TRUE, FALSE, FALSE);
			IF :SYSTEM.RECORD_STATUS NOT IN ('NEW','INSERT') THEN
				CREATE_RECORD;
			END IF;
			:BA_STRG_CNTNRS.STRD_CNTNR_STA := 3;
			GO_ITEM('BA_STRG_CNTNRS.STRD_CNTNR_MRK');
--			:GLOBAL.CNTNR_INS := 0;
		ELSIF :GLOBAL.CNTNR_DEL = 1 THEN
			INTRFACE.Make_Block_Full_Operation('BA_STRG_CNTNRS', FALSE, FALSE, TRUE);
			:GLOBAL.CNTNR_DEL := 0;
		ELSE
			IF :BA_STRG_REQS.REQ_STA_CD = 4 OR  :BA_STRG_REQS.REQ_STA_CD = 6 THEN
				INTRFACE.Make_Block_Query_Only('BA_STRG_CNTNRS');
			ELSE
				INTRFACE.Make_Block_Full_Operation('BA_STRG_CNTNRS', TRUE, TRUE, TRUE);
				SET_ITEM_PROPERTY('BA_STRG_CNTNRS.STRD_CNTNR_MRK',INSERT_ALLOWED,PROPERTY_FALSE);
				SET_ITEM_PROPERTY('BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD',INSERT_ALLOWED,PROPERTY_FALSE);
				SET_ITEM_PROPERTY('BA_STRG_CNTNRS.STRD_CNTNR_TARE_WGT',INSERT_ALLOWED,PROPERTY_FALSE);
				SET_ITEM_PROPERTY('BA_STRG_CNTNRS.STRD_CNTNR_GDS_WGT',INSERT_ALLOWED,PROPERTY_FALSE);
				SET_ITEM_PROPERTY('BA_STRG_CNTNRS.STRD_CNTNR_RMRKS',INSERT_ALLOWED,PROPERTY_FALSE);
			END IF;
		END IF;
	IF :BA_STRG_CNTNRS.STRD_CNTNR_STA <> 3 THEN
		INTRFACE.Make_Block_Full_Operation('BA_STRG_CNTNRS', TRUE, FALSE, FALSE);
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

#### BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ` · Execution hierarchy: default (Override)
- Lines: 74 total / 66 active (non-blank, non-comment)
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
		Clear_Block(No_Validate);
		EXECUTE_QUERY;
		:GLOBAL.STRD_ITEM_SEQ := NULL;
	END IF;
   Destroy_Parameter_List(pl_id);
   ELSE
	Str.DispAlert('Parameter list '||'LOV_BA_STRG_ITEMS'||' already EXISTS!','INFORMATION');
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
  Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'المسلسل بالطلـب,رقم طلب التخزين,تاريخ ال' ), 'E', 'OFG', 6);
  Des$Form_errors.RAISE_FAILURE;
  ELSE
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(78, '<p1> must be entered', 'المسلسل بالطلـب' ), 'E', 'OFG', 78);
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
- Lines: 15 total / 12 active (non-blank, non-comment)
- Built-ins: CLEAR_BLOCK, EXECUTE_QUERY, NEXT_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
	IF :BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ IS NOT NULL THEN
		:GLOBAL.STRD_ITEM_SEQ := :BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ;
		CLEAR_BLOCK(NO_VALIDATE);
		EXECUTE_QUERY(NO_VALIDATE);
		:GLOBAL.Execute_Query_Now := 0;
	END IF;

	IF :BA_STRG_REQS.GOODS_ORIGIN_CD = 2 THEN
	     :BA_STRG_REQ_ITEMS.MFST_TYPE := 6;
	END IF;

	NEXT_ITEM;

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

#### BA_STRG_REQ_ITEMS.MFST_TYPE · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.MFST_TYPE` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 54 total / 51 active (non-blank, non-comment)
- Built-ins: NAME_IN, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CGFK$CHK_BA_STRG_REQ_ITEMS_SRI
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, STR.DISPALERT

```plsql
BEGIN
IF :BA_STRG_REQS.GOODS_ORIGIN_CD = 2 THEN
  IF :BA_STRG_REQ_ITEMS.MFST_TYPE <> 6 THEN
  	STR.DISPALERT('جهة ورود البضاعه من داخل المملكه , نوع المنافست يجب ان يكون ايداع','ERROR');
  	RAISE FORM_TRIGGER_FAILURE;

  END IF;
ELSE
 IF :BA_STRG_REQ_ITEMS.MFST_TYPE NOT IN (1,4) THEN
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
END IF;
END;
/* CGFK$VALDIDATE_FK_OVF */
/* Check that foreign key value exists in referenced table */
BEGIN
  IF (    name_in('BA_STRG_REQ_ITEMS.MFST_TYPE') IS NOT NULL
      AND name_in('BA_STRG_REQ_ITEMS.MFST_NBR2') IS NOT NULL
      AND name_in('BA_STRG_REQ_ITEMS.MFST_DT2') IS NOT NULL
      AND name_in('BA_STRG_REQ_ITEMS.BL_SEQ2') IS NOT NULL
      AND name_in('BA_STRG_REQ_ITEMS.BL_ITEM_SEQ') IS NOT NULL
      AND name_in('BA_STRG_REQ_ITEMS.PORT_CD') IS NOT NULL) THEN
    BEGIN
      CGFK$CHK_BA_STRG_REQ_ITEMS_SRI(
        :BA_STRG_REQ_ITEMS.ARRVL_DT              /* MOD: Value in Item :BA_STRG_REQ_ITEMS.ARRVL_DT.                                                                                                                                           */
       ,:BA_STRG_REQ_ITEMS.VSSL_ARBC_NAME        /* MOD: Value in Item :BA_STRG_REQ_ITEMS.VSSL_ARBC_NAME.                                                                                                                                     */
       ,:BA_STRG_REQ_ITEMS.VYG_NBR               /* MOD: Value in Item :BA_STRG_REQ_ITEMS.VYG_NBR.                                                                                                                                            */
       ,:BA_STRG_REQ_ITEMS.BL_TOT_KG_WGT         /* MOD: Value in Item :BA_STRG_REQ_ITEMS.BL_TOT_KG_WGT.                                                                                                                                      */
       ,:BA_STRG_REQ_ITEMS.BL_TOT_ITEMS          /* MOD: Value in Item :BA_STRG_REQ_ITEMS.BL_TOT_ITEMS.                                                                                                                                       */
       ,:BA_STRG_REQ_ITEMS.BL_NBR                /* MOD: Value in Item :BA_STRG_REQ_ITEMS.BL_NBR.                                                                                                                                             */
       ,:BA_STRG_REQ_ITEMS.VSSL_PKG_TYPE_DESC    /* MOD: Value in Item :BA_STRG_REQ_ITEMS.VSSL_PKG_TYPE_DESC.                                                                                                                                 */
       ,:BA_STRG_REQ_ITEMS.VSSL_GDS_TYPE_DESC    /* MOD: Value in Item :BA_STRG_REQ_ITEMS.VSSL_GDS_TYPE_DESC.                                                                                                                                 */
       ,:BA_STRG_REQ_ITEMS.CNTNR_MRK             /* MOD: Value in Item :BA_STRG_REQ_ITEMS.CNTNR_MRK.                                                                                                                                          */
       ,:BA_STRG_REQ_ITEMS.VBI_CNTNR_SEQ         /* MOD: Value in Item :BA_STRG_REQ_ITEMS.VBI_CNTNR_SEQ.                                                                                                                                      */
       ,:BA_STRG_REQ_ITEMS.VBI_ACTL_WGT          /* MOD: Value in Item :BA_STRG_REQ_ITEMS.VBI_ACTL_WGT.                                                                                                                                       */
       ,:BA_STRG_REQ_ITEMS.VBI_ACTL_QTY          /* MOD: Value in Item :BA_STRG_REQ_ITEMS.VBI_ACTL_QTY.                                                                                                                                       */
       ,:BA_STRG_REQ_ITEMS.VBI_PKG_TYPE_CD       /* MOD: Value in Item :BA_STRG_REQ_ITEMS.VBI_PKG_TYPE_CD.                                                                                                                                    */
       ,:BA_STRG_REQ_ITEMS.ITEM_MARK             /* MOD: Value in Item :BA_STRG_REQ_ITEMS.ITEM_MARK.                                                                                                                                          */
       ,:BA_STRG_REQ_ITEMS.ITEM_GDS_DESC         /* MOD: Value in Item :BA_STRG_REQ_ITEMS.ITEM_GDS_DESC.                                                                                                                                      */
       ,:BA_STRG_REQ_ITEMS.VBI_GDS_TYPE_CD       /* MOD: Value in Item :BA_STRG_REQ_ITEMS.VBI_GDS_TYPE_CD.                                                                                                                                    */
       ,:BA_STRG_REQ_ITEMS.MFST_NBR2             /* IN : Value in Item :BA_STRG_REQ_ITEMS.MFST_NBR2.                                                                                                                                          */
       ,:BA_STRG_REQ_ITEMS.PORT_CD               /* IN : Value in Item :BA_STRG_REQ_ITEMS.PORT_CD.                                                                                                                                            */
       ,:BA_STRG_REQ_ITEMS.BL_SEQ2               /* IN : Value in Item :BA_STRG_REQ_ITEMS.BL_SEQ2.                                                                                                                                            */
       ,:BA_STRG_REQ_ITEMS.BL_ITEM_SEQ           /* IN : Value in Item :BA_STRG_REQ_ITEMS.BL_ITEM_SEQ.                                                                                                                                        */
       ,:BA_STRG_REQ_ITEMS.MFST_TYPE             /* IN : Value in Item :BA_STRG_REQ_ITEMS.MFST_TYPE.                                                                                                                                          */
       ,:BA_STRG_REQ_ITEMS.MFST_DT2          );  /* IN : Value in Item :BA_STRG_REQ_ITEMS.MFST_DT2.                                                                                                                                           */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(13, 'This <p1> does not exist', 'MFST_TYPE,BL_ITEM_SEQ,BL_SEQ,MFST_NBR' ), 'W', 'OFG', 13);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
END;
```

#### BA_STRG_REQ_ITEMS.MFST_NBR2 · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.MFST_NBR2` · Execution hierarchy: default (Override)
- Lines: 38 total / 35 active (non-blank, non-comment)
- Built-ins: GET_BLOCK_PROPERTY, GET_ITEM_PROPERTY, GET_RECORD_PROPERTY, RAISE FORM_TRIGGER_FAILURE
- Program units (form): SHOW_VSSL_MNFST_LOV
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
	SHOW_VSSL_MNFST_LOV;
END;
```

#### BA_STRG_REQ_ITEMS.MFST_NBR2 · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.MFST_NBR2` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 101 total / 86 active (non-blank, non-comment)
- Built-ins: NAME_IN, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CGFK$CHK_BA_STRG_REQ_ITEMS_SRI, REQ_MFST_NUM, SHOW_VSSL_MNFST_LOV
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, STR.DISPALERT, STR.DISPARBMSG

```plsql
/* CGFK$VALDIDATE_FK_OVF */
/* Check that foreign key value exists in referenced table */
BEGIN
  IF (    name_in('BA_STRG_REQ_ITEMS.MFST_TYPE') IS NOT NULL
      AND name_in('BA_STRG_REQ_ITEMS.MFST_NBR2') IS NOT NULL
      AND name_in('BA_STRG_REQ_ITEMS.MFST_DT2') IS NOT NULL
      AND name_in('BA_STRG_REQ_ITEMS.BL_SEQ2') IS NOT NULL
      AND name_in('BA_STRG_REQ_ITEMS.BL_ITEM_SEQ') IS NOT NULL
      AND name_in('BA_STRG_REQ_ITEMS.PORT_CD') IS NOT NULL) THEN
    BEGIN
      CGFK$CHK_BA_STRG_REQ_ITEMS_SRI(
        :BA_STRG_REQ_ITEMS.ARRVL_DT              /* MOD: Value in Item :BA_STRG_REQ_ITEMS.ARRVL_DT.                                                                                                                                           */
       ,:BA_STRG_REQ_ITEMS.VSSL_ARBC_NAME        /* MOD: Value in Item :BA_STRG_REQ_ITEMS.VSSL_ARBC_NAME.                                                                                                                                     */
       ,:BA_STRG_REQ_ITEMS.VYG_NBR               /* MOD: Value in Item :BA_STRG_REQ_ITEMS.VYG_NBR.                                                                                                                                            */
       ,:BA_STRG_REQ_ITEMS.BL_TOT_KG_WGT         /* MOD: Value in Item :BA_STRG_REQ_ITEMS.BL_TOT_KG_WGT.                                                                                                                                      */
       ,:BA_STRG_REQ_ITEMS.BL_TOT_ITEMS          /* MOD: Value in Item :BA_STRG_REQ_ITEMS.BL_TOT_ITEMS.                                                                                                                                       */
       ,:BA_STRG_REQ_ITEMS.BL_NBR                /* MOD: Value in Item :BA_STRG_REQ_ITEMS.BL_NBR.                                                                                                                                             */
       ,:BA_STRG_REQ_ITEMS.VSSL_PKG_TYPE_DESC    /* MOD: Value in Item :BA_STRG_REQ_ITEMS.VSSL_PKG_TYPE_DESC.                                                                                                                                 */
       ,:BA_STRG_REQ_ITEMS.VSSL_GDS_TYPE_DESC    /* MOD: Value in Item :BA_STRG_REQ_ITEMS.VSSL_GDS_TYPE_DESC.                                                                                                                                 */
       ,:BA_STRG_REQ_ITEMS.CNTNR_MRK             /* MOD: Value in Item :BA_STRG_REQ_ITEMS.CNTNR_MRK.                                                                                                                                          */
       ,:BA_STRG_REQ_ITEMS.VBI_CNTNR_SEQ         /* MOD: Value in Item :BA_STRG_REQ_ITEMS.VBI_CNTNR_SEQ.                                                                                                                                      */
       ,:BA_STRG_REQ_ITEMS.VBI_ACTL_WGT          /* MOD: Value in Item :BA_STRG_REQ_ITEMS.VBI_ACTL_WGT.                                                                                                                                       */
       ,:BA_STRG_REQ_ITEMS.VBI_ACTL_QTY          /* MOD: Value in Item :BA_STRG_REQ_ITEMS.VBI_ACTL_QTY.                                                                                                                                       */
       ,:BA_STRG_REQ_ITEMS.VBI_PKG_TYPE_CD       /* MOD: Value in Item :BA_STRG_REQ_ITEMS.VBI_PKG_TYPE_CD.                                                                                                                                    */
       ,:BA_STRG_REQ_ITEMS.ITEM_MARK             /* MOD: Value in Item :BA_STRG_REQ_ITEMS.ITEM_MARK.                                                                                                                                          */
       ,:BA_STRG_REQ_ITEMS.ITEM_GDS_DESC         /* MOD: Value in Item :BA_STRG_REQ_ITEMS.ITEM_GDS_DESC.                                                                                                                                      */
       ,:BA_STRG_REQ_ITEMS.VBI_GDS_TYPE_CD       /* MOD: Value in Item :BA_STRG_REQ_ITEMS.VBI_GDS_TYPE_CD.                                                                                                                                    */
       ,:BA_STRG_REQ_ITEMS.MFST_NBR2             /* IN : Value in Item :BA_STRG_REQ_ITEMS.MFST_NBR2.                                                                                                                                          */
       ,:BA_STRG_REQ_ITEMS.PORT_CD               /* IN : Value in Item :BA_STRG_REQ_ITEMS.PORT_CD.                                                                                                                                            */
       ,:BA_STRG_REQ_ITEMS.BL_SEQ2               /* IN : Value in Item :BA_STRG_REQ_ITEMS.BL_SEQ2.                                                                                                                                            */
       ,:BA_STRG_REQ_ITEMS.BL_ITEM_SEQ           /* IN : Value in Item :BA_STRG_REQ_ITEMS.BL_ITEM_SEQ.                                                                                                                                        */
       ,:BA_STRG_REQ_ITEMS.MFST_TYPE             /* IN : Value in Item :BA_STRG_REQ_ITEMS.MFST_TYPE.                                                                                                                                          */
       ,:BA_STRG_REQ_ITEMS.MFST_DT2          );  /* IN : Value in Item :BA_STRG_REQ_ITEMS.MFST_DT2.                                                                                                                                           */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(13, 'This <p1> does not exist', 'MFST_TYPE,BL_ITEM_SEQ,BL_SEQ,MFST_NBR' ), 'W', 'OFG', 13);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
END;

DECLARE
	v_count NUMBER;
BEGIN
IF :GOODS_ORIGIN_CD = 2 THEN
	SELECT COUNT(*) INTO v_count FROM VSSL_BLS
	WHERE  port_cd 	= :BA_STRG_REQ_ITEMS.PORT_CD
	AND    mfst_type  = :BA_STRG_REQ_ITEMS.MFST_TYPE
	AND    mfst_nbr   = :BA_STRG_REQ_ITEMS.MFST_NBR2
	AND    dcltn_isn 	= :BA_STRG_REQS.DCLTN_STATS_ISN
	;

	IF v_count = 0 THEN
			STR.DISPALERT('برجاء التاكد من رقم المنافست','ERROR');
			RAISE FORM_TRIGGER_FAILURE;
	end if;
END IF;

end;


DECLARE

	MFST_DT_COUNT NUMBER;

BEGIN

	SELECT COUNT(MFST_NBR)
	INTO   MFST_DT_COUNT
	FROM   VSSL_MFSTS
	WHERE  PORT_CD   = :BA_STRG_REQ_ITEMS.PORT_CD
	AND    MFST_TYPE = :BA_STRG_REQ_ITEMS.MFST_TYPE
	AND    MFST_NBR  = :BA_STRG_REQ_ITEMS.MFST_NBR2
	AND	 MFST_DT = NVL(:BA_STRG_REQ_ITEMS.MFST_DT2,MFST_DT);
	IF MFST_DT_COUNT = 1 THEN
		IF REQ_MFST_NUM > 0 THEN
			--STR.DISPALERT('طلب الايداع لا يمكن ربطه مع أكثر من منافست','ERROR');
			STR.DISPARBMSG(18,260,'ERROR');
			RAISE FORM_TRIGGER_FAILURE;

		ELSE

			SELECT MFST_DT,VYG_NBR,ARRVL_DT,VSSL_ARBC_NAME
			INTO   :BA_STRG_REQ_ITEMS.MFST_DT2,:BA_STRG_REQ_ITEMS.VYG_NBR,
				 :BA_STRG_REQ_ITEMS.ARRVL_DT,:BA_STRG_REQ_ITEMS.VSSL_ARBC_NAME
			FROM   VSSL_MFSTS
			WHERE  PORT_CD   = :BA_STRG_REQ_ITEMS.PORT_CD
			AND    MFST_TYPE = :BA_STRG_REQ_ITEMS.MFST_TYPE
			AND    MFST_NBR  = :BA_STRG_REQ_ITEMS.MFST_NBR2
			AND	 MFST_DT = NVL(:BA_STRG_REQ_ITEMS.MFST_DT2,MFST_DT);
		END IF;
	ELSIF MFST_DT_COUNT = 0 THEN
		--STR.DISPALERT('لا يوجد مانفست بهذا الرقم','ERROR');
		STR.DISPARBMSG(18,570,'ERROR');
		RAISE FORM_TRIGGER_FAILURE;
	ELSE
		SHOW_VSSL_MNFST_LOV;
--		show_mfst_lov;
	END IF;
END;
```

#### BA_STRG_REQ_ITEMS.MFST_NBR_LOV · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.MFST_NBR_LOV` · Execution hierarchy: default (Override)
- Lines: 7 total / 5 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
NULL;

BEGIN
  go_item('BA_STRG_REQ_ITEMS.MFST_NBR2');
  do_key('List_values');
END;
```

#### BA_STRG_REQ_ITEMS.MFST_DT2 · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.MFST_DT2` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEMS.VYG_NBR · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.VYG_NBR` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEMS.VSSL_ARBC_NAME · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.VSSL_ARBC_NAME` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEMS.ARRVL_DT · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.ARRVL_DT` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEMS.BL_SEQ2 · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.BL_SEQ2` · Execution hierarchy: default (Override)
- Lines: 86 total / 77 active (non-blank, non-comment)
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

 BEGIN
   pl_id := Get_Parameter_List('LOV_VSSL_BLS');
   IF Id_Null(pl_id) THEN
     pl_id := Create_Parameter_List('LOV_VSSL_BLS');
     IF Id_Null(pl_id) THEN
		Str.Dispalert('Error creating parameter list LOV_VSSL_BLS', 'SYSTEM_ERROR');
	      RAISE Form_Trigger_Failure;
     END IF;

   Add_Parameter(pl_id, 'WINDOW_TITLE ', TEXT_PARAMETER,'قائمة البوالــص');
   Add_Parameter(pl_id, 'WINDOW_WIDTH ', TEXT_PARAMETER, 7.5);
   Add_Parameter(pl_id, 'WINDOW_X_POS', TEXT_PARAMETER, 0.4);
   Add_Parameter(pl_id, 'WINDOW_Y_POS', TEXT_PARAMETER, 1);
   Add_Parameter(pl_id, 'ROW_COUNT', TEXT_PARAMETER, 12);

   Add_Parameter(pl_id, 'P_PORT_CD', TEXT_PARAMETER,:BA_STRG_REQS.PORT_CD);
   Add_Parameter(pl_id, 'P_MFST_TYPE', TEXT_PARAMETER,:BA_STRG_REQ_ITEMS.MFST_TYPE);
   Add_Parameter(pl_id, 'P_MFST_NBR', TEXT_PARAMETER,:BA_STRG_REQ_ITEMS.MFST_NBR2);
   Add_Parameter(pl_id, 'P_MFST_DT', TEXT_PARAMETER,:BA_STRG_REQ_ITEMS.MFST_DT2);
   IF :BA_STRG_REQS.STRG_DIRECTION_CD = 4 THEN
    Add_Parameter(pl_id, 'P_STRG_LOC_CD', TEXT_PARAMETER,3);
   ELSE
    Add_Parameter(pl_id, 'P_STRG_LOC_CD', TEXT_PARAMETER,1);
   END IF;

   CALL_FORM('LOV_VSSL_BLS.fmx ',
              no_hide,
              no_replace,
              no_query_only,
              pl_id);

	IF  :GLOBAL.BL_SEQ IS NOT NULL THEN
		:BA_STRG_REQ_ITEMS.BL_SEQ2 := :GLOBAL.BL_SEQ;
		:BA_STRG_REQ_ITEMS.BL_NBR := :GLOBAL.BL_NBR;
		:BA_STRG_REQ_ITEMS.BL_TOT_ITEMS := :GLOBAL.BL_TOT_ITEMS;
		:BA_STRG_REQ_ITEMS.BL_TOT_KG_WGT := :GLOBAL.BL_TOT_KG_WGT;

		:GLOBAL.BL_SEQ := NULL;
		:GLOBAL.BL_NBR := NULL;
		:GLOBAL.BL_TOT_ITEMS := NULL;
		:GLOBAL.BL_TOT_KG_WGT := NULL;
	END IF;
   Destroy_Parameter_List(pl_id);
   ELSE
	Str.DispAlert('Parameter list '||'LOV_VSSL_BLS'||' already EXISTS!','INFORMATION');
      RAISE Form_Trigger_Failure;
   END IF;

 END;
```

#### BA_STRG_REQ_ITEMS.BL_SEQ2 · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.BL_SEQ2` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 51 total / 47 active (non-blank, non-comment)
- Built-ins: NAME_IN, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CGFK$CHK_BA_STRG_REQ_ITEMS_SRI, DISP_BL_DATA, IS_BL_VALID
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH

```plsql
BEGIN
	IF IS_BL_VALID THEN
		DISP_BL_DATA;
		:GLOBAL.BL_SEQ := :BA_STRG_REQ_ITEMS.BL_SEQ2 ;
	ELSE
--		STR.DISPALERT('تم ادخال البوليصة الى منطقة الايداع من قبل','ERROR');
--		STR.DISPARBMSG(18,245,'ERROR');
		RAISE FORM_TRIGGER_FAILURE;
	END IF;
END;
/* CGFK$VALDIDATE_FK_OVF */
/* Check that foreign key value exists in referenced table */
BEGIN
  IF (    name_in('BA_STRG_REQ_ITEMS.MFST_TYPE') IS NOT NULL
      AND name_in('BA_STRG_REQ_ITEMS.MFST_NBR2') IS NOT NULL
      AND name_in('BA_STRG_REQ_ITEMS.MFST_DT2') IS NOT NULL
      AND name_in('BA_STRG_REQ_ITEMS.BL_SEQ2') IS NOT NULL
      AND name_in('BA_STRG_REQ_ITEMS.BL_ITEM_SEQ') IS NOT NULL
      AND name_in('BA_STRG_REQ_ITEMS.PORT_CD') IS NOT NULL) THEN
    BEGIN
      CGFK$CHK_BA_STRG_REQ_ITEMS_SRI(
        :BA_STRG_REQ_ITEMS.ARRVL_DT              /* MOD: Value in Item :BA_STRG_REQ_ITEMS.ARRVL_DT.                                                                                                                                           */
       ,:BA_STRG_REQ_ITEMS.VSSL_ARBC_NAME        /* MOD: Value in Item :BA_STRG_REQ_ITEMS.VSSL_ARBC_NAME.                                                                                                                                     */
       ,:BA_STRG_REQ_ITEMS.VYG_NBR               /* MOD: Value in Item :BA_STRG_REQ_ITEMS.VYG_NBR.                                                                                                                                            */
       ,:BA_STRG_REQ_ITEMS.BL_TOT_KG_WGT         /* MOD: Value in Item :BA_STRG_REQ_ITEMS.BL_TOT_KG_WGT.                                                                                                                                      */
       ,:BA_STRG_REQ_ITEMS.BL_TOT_ITEMS          /* MOD: Value in Item :BA_STRG_REQ_ITEMS.BL_TOT_ITEMS.                                                                                                                                       */
       ,:BA_STRG_REQ_ITEMS.BL_NBR                /* MOD: Value in Item :BA_STRG_REQ_ITEMS.BL_NBR.                                                                                                                                             */
       ,:BA_STRG_REQ_ITEMS.VSSL_PKG_TYPE_DESC    /* MOD: Value in Item :BA_STRG_REQ_ITEMS.VSSL_PKG_TYPE_DESC.                                                                                                                                 */
       ,:BA_STRG_REQ_ITEMS.VSSL_GDS_TYPE_DESC    /* MOD: Value in Item :BA_STRG_REQ_ITEMS.VSSL_GDS_TYPE_DESC.                                                                                                                                 */
       ,:BA_STRG_REQ_ITEMS.CNTNR_MRK             /* MOD: Value in Item :BA_STRG_REQ_ITEMS.CNTNR_MRK.                                                                                                                                          */
       ,:BA_STRG_REQ_ITEMS.VBI_CNTNR_SEQ         /* MOD: Value in Item :BA_STRG_REQ_ITEMS.VBI_CNTNR_SEQ.                                                                                                                                      */
       ,:BA_STRG_REQ_ITEMS.VBI_ACTL_WGT          /* MOD: Value in Item :BA_STRG_REQ_ITEMS.VBI_ACTL_WGT.                                                                                                                                       */
       ,:BA_STRG_REQ_ITEMS.VBI_ACTL_QTY          /* MOD: Value in Item :BA_STRG_REQ_ITEMS.VBI_ACTL_QTY.                                                                                                                                       */
       ,:BA_STRG_REQ_ITEMS.VBI_PKG_TYPE_CD       /* MOD: Value in Item :BA_STRG_REQ_ITEMS.VBI_PKG_TYPE_CD.                                                                                                                                    */
       ,:BA_STRG_REQ_ITEMS.ITEM_MARK             /* MOD: Value in Item :BA_STRG_REQ_ITEMS.ITEM_MARK.                                                                                                                                          */
       ,:BA_STRG_REQ_ITEMS.ITEM_GDS_DESC         /* MOD: Value in Item :BA_STRG_REQ_ITEMS.ITEM_GDS_DESC.                                                                                                                                      */
       ,:BA_STRG_REQ_ITEMS.VBI_GDS_TYPE_CD       /* MOD: Value in Item :BA_STRG_REQ_ITEMS.VBI_GDS_TYPE_CD.                                                                                                                                    */
       ,:BA_STRG_REQ_ITEMS.MFST_NBR2             /* IN : Value in Item :BA_STRG_REQ_ITEMS.MFST_NBR2.                                                                                                                                          */
       ,:BA_STRG_REQ_ITEMS.PORT_CD               /* IN : Value in Item :BA_STRG_REQ_ITEMS.PORT_CD.                                                                                                                                            */
       ,:BA_STRG_REQ_ITEMS.BL_SEQ2               /* IN : Value in Item :BA_STRG_REQ_ITEMS.BL_SEQ2.                                                                                                                                            */
       ,:BA_STRG_REQ_ITEMS.BL_ITEM_SEQ           /* IN : Value in Item :BA_STRG_REQ_ITEMS.BL_ITEM_SEQ.                                                                                                                                        */
       ,:BA_STRG_REQ_ITEMS.MFST_TYPE             /* IN : Value in Item :BA_STRG_REQ_ITEMS.MFST_TYPE.                                                                                                                                          */
       ,:BA_STRG_REQ_ITEMS.MFST_DT2          );  /* IN : Value in Item :BA_STRG_REQ_ITEMS.MFST_DT2.                                                                                                                                           */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(13, 'This <p1> does not exist', 'MFST_TYPE,BL_ITEM_SEQ,BL_SEQ,MFST_NBR' ), 'W', 'OFG', 13);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
END;
```

#### BA_STRG_REQ_ITEMS.BL_SEQ_BTN · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.BL_SEQ_BTN` · Execution hierarchy: default (Override)
- Lines: 7 total / 5 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
NULL;

BEGIN
  go_item('BA_STRG_REQ_ITEMS.BL_SEQ2');
  do_key('List_values');
END;
```

#### BA_STRG_REQ_ITEMS.BL_NBR · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.BL_NBR` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEMS.BL_TOT_ITEMS · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.BL_TOT_ITEMS` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEMS.BL_TOT_KG_WGT · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.BL_TOT_KG_WGT` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEMS.BL_ITEM_SEQ · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.BL_ITEM_SEQ` · Execution hierarchy: default (Override)
- Lines: 105 total / 93 active (non-blank, non-comment)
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
BEGIN

IF :GOODS_ORIGIN_CD = 2 THEN
   pl_id := Get_Parameter_List('LOV_VSSL_BL_ITEMS');
   IF Id_Null(pl_id) THEN
     pl_id := Create_Parameter_List('LOV_VSSL_BL_ITEMS');
     IF Id_Null(pl_id) THEN
		Str.Dispalert('Error creating parameter list LOV_VSSL_BLS', 'SYSTEM_ERROR');
	      RAISE Form_Trigger_Failure;
     END IF;

   Add_Parameter(pl_id, 'WINDOW_TITLE ', TEXT_PARAMETER,'قائمة أصناف البوليصه');
   Add_Parameter(pl_id, 'WINDOW_WIDTH ', TEXT_PARAMETER, 7.5);
   Add_Parameter(pl_id, 'WINDOW_X_POS', TEXT_PARAMETER, 0.4);
   Add_Parameter(pl_id, 'WINDOW_Y_POS', TEXT_PARAMETER, 1);
   Add_Parameter(pl_id, 'ROW_COUNT', TEXT_PARAMETER, 10);

   Add_Parameter(pl_id, 'P_PORT_CD', TEXT_PARAMETER,:BA_STRG_REQS.PORT_CD);
   Add_Parameter(pl_id, 'P_MFST_TYPE', TEXT_PARAMETER,:BA_STRG_REQ_ITEMS.MFST_TYPE);
   Add_Parameter(pl_id, 'P_MFST_NBR', TEXT_PARAMETER,:BA_STRG_REQ_ITEMS.MFST_NBR2);
   Add_Parameter(pl_id, 'P_MFST_DT', TEXT_PARAMETER,:BA_STRG_REQ_ITEMS.MFST_DT2);
   Add_Parameter(pl_id, 'P_BL_SEQ', TEXT_PARAMETER,:BA_STRG_REQ_ITEMS.BL_ITEM_SEQ);


   CALL_FORM('LOV_VSSL_BL_ITEMS.fmx ',
              no_hide,
              no_replace,
              no_query_only,
              pl_id);

   IF  :GLOBAL.ITEM_SEQ IS NOT NULL THEN
	:BA_STRG_REQ_ITEMS.BL_ITEM_SEQ := :GLOBAL.ITEM_SEQ;

	SELECT VBI.ITEM_SEQ,VBI.ITEM_GDS_DESC,VBI.CNTNR_SEQ,VBI.GDS_TYPE_CD,
		VBI.ITEM_MARK,VBI.ACTL_QTY,VBI.ACTL_WGT,VBI.PKG_TYPE_CD
	INTO :BA_STRG_REQ_ITEMS.BL_ITEM_SEQ,:BA_STRG_REQ_ITEMS.ITEM_GDS_DESC,:BA_STRG_REQ_ITEMS.VBI_CNTNR_SEQ,:BA_STRG_REQ_ITEMS.VBI_GDS_TYPE_CD,
		:BA_STRG_REQ_ITEMS.ITEM_MARK,:BA_STRG_REQ_ITEMS.VBI_ACTL_QTY,:BA_STRG_REQ_ITEMS.VBI_ACTL_WGT,:BA_STRG_REQ_ITEMS.VBI_PKG_TYPE_CD
	FROM VSSL_BL_ITEMS VBI
	WHERE VBI.PORT_CD = :BA_STRG_REQS.PORT_CD
	AND VBI.MFST_TYPE = :BA_STRG_REQ_ITEMS.MFST_TYPE
	AND VBI.MFST_NBR  = :BA_STRG_REQ_ITEMS.MFST_NBR2
	AND VBI.MFST_DT   = :BA_STRG_REQ_ITEMS.MFST_DT2
	AND VBI.BL_SEQ    = :BA_STRG_REQ_ITEMS.BL_SEQ2
	AND VBI.ITEM_SEQ  = :BA_STRG_REQ_ITEMS.BL_ITEM_SEQ
	;

	IF :BA_STRG_REQ_ITEMS.VBI_GDS_TYPE_CD IS NOT NULL THEN
		SELECT GDS_TYPE_DESC
		INTO :BA_STRG_REQ_ITEMS.VSSL_GDS_TYPE_DESC
		FROM SEA_GOODS_TYPES
		WHERE GDS_TYPE_CD=:BA_STRG_REQ_ITEMS.VBI_GDS_TYPE_CD;
	END IF;

	IF :BA_STRG_REQ_ITEMS.VBI_PKG_TYPE_CD IS  NOT  NULL THEN
		SELECT PKG_TYPE_DESC
		INTO :BA_STRG_REQ_ITEMS.VSSL_PKG_TYPE_DESC
		FROM PKG_TYPES
		WHERE  PKG_TYPE_CD=:BA_STRG_REQ_ITEMS.VBI_PKG_TYPE_CD;
	END  IF;

	:GLOBAL.ITEM_SEQ := NULL;
   END IF;
   Destroy_Parameter_List(pl_id);
   ELSE
	Str.DispAlert('Parameter list '||'LOV_VSSL_BLS'||' already EXISTS!','INFORMATION');
      RAISE Form_Trigger_Failure;
   END IF;
END IF;
 END;
```

#### BA_STRG_REQ_ITEMS.BL_ITEM_SEQ · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.BL_ITEM_SEQ` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 204 total / 189 active (non-blank, non-comment)
- Built-ins: NAME_IN, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CGFK$CHK_BA_STRG_REQ_ITEMS_SRI
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, STR.DISPALERT

```plsql
DECLARE
BL_ITEM_COUNT      	NUMBER;
V_BL_CNTNR_INSPCTS	NUMBER;
BEGIN

	SELECT COUNT (*) INTO BL_ITEM_COUNT
	FROM BA_STRG_REQ_ITEMS
	WHERE PORT_CD    = :BA_STRG_REQ_ITEMS.PORT_CD
	AND MFST_TYPE    = :BA_STRG_REQ_ITEMS.MFST_TYPE
	AND MFST_NBR     = :BA_STRG_REQ_ITEMS.MFST_NBR2
	AND MFST_DT      = :BA_STRG_REQ_ITEMS.MFST_DT2
	AND BL_SEQ       = :BA_STRG_REQ_ITEMS.BL_SEQ2
	AND BL_ITEM_SEQ  = :BA_STRG_REQ_ITEMS.BL_ITEM_SEQ
	;

IF :GOODS_ORIGIN_CD = 2 THEN
	IF BL_ITEM_COUNT > 0 THEN
		STR.DISPALERT('تم ادخال صنف البوليصة الى منطقة الايداع من قبل','ERROR');
		RAISE FORM_TRIGGER_FAILURE;
	ELSE

			SELECT COUNT(1) INTO BL_ITEM_COUNT
			FROM VSSL_BL_ITEMS
			WHERE PORT_CD    = :BA_STRG_REQ_ITEMS.PORT_CD
			AND MFST_TYPE    = :BA_STRG_REQ_ITEMS.MFST_TYPE
			AND MFST_NBR     = :BA_STRG_REQ_ITEMS.MFST_NBR2
			AND MFST_DT      = :BA_STRG_REQ_ITEMS.MFST_DT2
			AND BL_SEQ       = :BA_STRG_REQ_ITEMS.BL_SEQ2
			AND ITEM_SEQ     = :BA_STRG_REQ_ITEMS.BL_ITEM_SEQ
			AND STRG_LOC_CD IN (1,3)
			;

			IF BL_ITEM_COUNT > 0 THEN
						:GLOBAL.BL_ITEM_SEQ	:= :BA_STRG_REQ_ITEMS.BL_ITEM_SEQ;

						SELECT VBI.ITEM_SEQ,VBI.ITEM_GDS_DESC,VBI.CNTNR_SEQ,VBI.GDS_TYPE_CD,
							VBI.ITEM_MARK,VBI.ACTL_QTY,VBI.ACTL_WGT,VBI.PKG_TYPE_CD
						INTO :BA_STRG_REQ_ITEMS.BL_ITEM_SEQ,:BA_STRG_REQ_ITEMS.ITEM_GDS_DESC,:BA_STRG_REQ_ITEMS.VBI_CNTNR_SEQ,:BA_STRG_REQ_ITEMS.VBI_GDS_TYPE_CD,
							:BA_STRG_REQ_ITEMS.ITEM_MARK,:BA_STRG_REQ_ITEMS.VBI_ACTL_QTY,:BA_STRG_REQ_ITEMS.VBI_ACTL_WGT,:BA_STRG_REQ_ITEMS.VBI_PKG_TYPE_CD
						FROM VSSL_BL_ITEMS VBI
						WHERE VBI.PORT_CD = :BA_STRG_REQS.PORT_CD
						AND VBI.MFST_TYPE = :BA_STRG_REQ_ITEMS.MFST_TYPE
						AND VBI.MFST_NBR  = :BA_STRG_REQ_ITEMS.MFST_NBR2
						AND VBI.MFST_DT   = :BA_STRG_REQ_ITEMS.MFST_DT2
						AND VBI.BL_SEQ    = :BA_STRG_REQ_ITEMS.BL_SEQ2
						AND VBI.ITEM_SEQ  = :BA_STRG_REQ_ITEMS.BL_ITEM_SEQ
						;

						IF :BA_STRG_REQ_ITEMS.VBI_GDS_TYPE_CD IS NOT NULL THEN
							SELECT GDS_TYPE_DESC
							INTO :BA_STRG_REQ_ITEMS.VSSL_GDS_TYPE_DESC
							FROM SEA_GOODS_TYPES
							WHERE GDS_TYPE_CD=:BA_STRG_REQ_ITEMS.VBI_GDS_TYPE_CD;
						END IF;


						IF :BA_STRG_REQ_ITEMS.VBI_PKG_TYPE_CD IS  NOT  NULL THEN
							SELECT PKG_TYPE_DESC
							INTO :BA_STRG_REQ_ITEMS.VSSL_PKG_TYPE_DESC
							FROM PKG_TYPES
							WHERE  PKG_TYPE_CD=:BA_STRG_REQ_ITEMS.VBI_PKG_TYPE_CD;
						END  IF;
		 ELSE
				STR.DISPALERT('هذا الصنف لا يصلح للتخزين بمنطقة الأيداع','ERROR');
				RAISE FORM_TRIGGER_FAILURE;
		 END IF;
	END IF;

	SELECT COUNT(*) INTO V_BL_CNTNR_INSPCTS
	FROM VSSL_CNTNR_INSPCTS VSCNIN
    	WHERE (VSCNIN.PORT_CD, VSCNIN.MFST_TYPE, VSCNIN.MFST_NBR, VSCNIN.MFST_DT, VSCNIN.CNTNR_SEQ,VSCNIN.INSPCT_ACTN_SEQ) IN
          (
               SELECT   VCI.PORT_CD, VCI.MFST_TYPE, VCI.MFST_NBR, VCI.MFST_DT, VCI.CNTNR_SEQ , VCI.INSPCT_ACTN_SEQ
               FROM VSSL_BLS             VBS,
                    VSSL_BL_ITEMS        VSS     ,
                    VSSL_CNTNRS          VSS_CNT ,
                    VSSL_CNTNR_INSPCTS   VCI
               WHERE ( ( VBS.PORT_CD=VSS.PORT_CD)
				AND (VBS.MFST_TYPE	= VSS.MFST_TYPE)
				AND (VBS.MFST_NBR	   	= VSS.MFST_NBR)
				AND (VBS.MFST_DT	   	= VSS.MFST_DT)
				AND (VBS.BL_SEQ	   	= VSS.BL_SEQ)
                        AND (VSS_CNT.PORT_CD   	= VSS.PORT_CD               	)
                      	AND (VSS_CNT.MFST_TYPE 	= VSS.MFST_TYPE             	)
                      	AND (VSS_CNT.MFST_NBR  	= VSS.MFST_NBR              	)
                      	AND (VSS_CNT.MFST_DT   	= VSS.MFST_DT               	)
                      	AND (VSS_CNT.CNTNR_SEQ 	= VSS.CNTNR_SEQ             	)
                      	AND (VSS_CNT.PORT_CD   	= VCI.PORT_CD               	)
                      	AND (VSS_CNT.MFST_TYPE 	= VCI.MFST_TYPE             	)
                      	AND (VSS_CNT.MFST_NBR  	= VCI.MFST_NBR              	)
                      	AND (VSS_CNT.MFST_DT   	= VCI.MFST_DT               	)
                      	AND (VSS_CNT.CNTNR_SEQ 	= VCI.CNTNR_SEQ             	)
                      	AND (VSS.PORT_CD    	= :BA_STRG_REQS.PORT_CD  	)
				AND (VSS.MFST_TYPE 	= :BA_STRG_REQ_ITEMS.MFST_TYPE)
				AND (VSS.MFST_NBR  	= :BA_STRG_REQ_ITEMS.MFST_NBR2)
				AND (VSS.MFST_DT   	= :BA_STRG_REQ_ITEMS.MFST_DT2 )
				AND (VSS.BL_SEQ    	= :BA_STRG_REQ_ITEMS.BL_SEQ2	)
				AND (VSS.ITEM_SEQ  	= :BA_STRG_REQ_ITEMS.BL_ITEM_SEQ)
				AND (VSS.CNTNR_SEQ	= :BA_STRG_REQ_ITEMS.VBI_CNTNR_SEQ)
			     )
			   )
			  ;

IF V_BL_CNTNR_INSPCTS > 0 THEN
	SELECT COUNT(*) INTO V_BL_CNTNR_INSPCTS
	FROM VSSL_CNTNR_INSPCTS VSCNIN
    	WHERE (VSCNIN.PORT_CD, VSCNIN.MFST_TYPE, VSCNIN.MFST_NBR, VSCNIN.MFST_DT, VSCNIN.CNTNR_SEQ,VSCNIN.INSPCT_ACTN_SEQ) IN
          (
            SELECT   VCI.PORT_CD, VCI.MFST_TYPE, VCI.MFST_NBR, VCI.MFST_DT, VCI.CNTNR_SEQ , VCI.INSPCT_ACTN_SEQ
            FROM VSSL_BLS             	VBS,
                    VSSL_BL_ITEMS        	VSS,
                    VSSL_CNTNRS          	VSS_CNT,
                    VSSL_CNTNR_INSPCTS   	VCI
            WHERE ( ( VBS.PORT_CD=VSS.PORT_CD)
			AND (VBS.MFST_TYPE	   = VSS.MFST_TYPE)
			AND (VBS.MFST_NBR	   = VSS.MFST_NBR)
			AND (VBS.MFST_DT	   = VSS.MFST_DT)
			AND (VBS.BL_SEQ	   	= VSS.BL_SEQ)
                  AND (VSS_CNT.PORT_CD   	= VSS.PORT_CD               )
                  AND (VSS_CNT.MFST_TYPE 	= VSS.MFST_TYPE             )
                  AND (VSS_CNT.MFST_NBR  	= VSS.MFST_NBR              )
                  AND (VSS_CNT.MFST_DT   	= VSS.MFST_DT               )
                  AND (VSS_CNT.CNTNR_SEQ 	= VSS.CNTNR_SEQ             )
                  AND (VSS_CNT.PORT_CD   	= VCI.PORT_CD               )
                  AND (VSS_CNT.MFST_TYPE 	= VCI.MFST_TYPE             )
                  AND (VSS_CNT.MFST_NBR  	= VCI.MFST_NBR              )
                  AND (VSS_CNT.MFST_DT   	= VCI.MFST_DT               )
                  AND (VSS_CNT.CNTNR_SEQ 	= VCI.CNTNR_SEQ             )
                  AND (VSS.PORT_CD    	= :BA_STRG_REQS.PORT_CD     )
			AND (VSS.MFST_TYPE 	= :BA_STRG_REQ_ITEMS.MFST_TYPE)
			AND (VSS.MFST_NBR  	= :BA_STRG_REQ_ITEMS.MFST_NBR2)
			AND (VSS.MFST_DT   	= :BA_STRG_REQ_ITEMS.MFST_DT2)
			AND (VSS.BL_SEQ    	= :BA_STRG_REQ_ITEMS.BL_SEQ2)
			AND (VSS.ITEM_SEQ  	= :BA_STRG_REQ_ITEMS.BL_ITEM_SEQ)
			AND (VSS.CNTNR_SEQ	= :BA_STRG_REQ_ITEMS.VBI_CNTNR_SEQ)
                  AND (VCI.INSPCT_ACTN_CD   = 1 OR VCI.INSPCT_ACTN_CD   = 4 )
			AND (VCI.INSPCT_RESULT_CD = 1)
			)
			)
			;

			IF V_BL_CNTNR_INSPCTS = 0 THEN
				STR.DISPALERT('هذا الصنف بالأشعه وحالته لا يصلح للتخزين بمنطقة الأيداع','ERROR');
				RAISE FORM_TRIGGER_FAILURE;
			END IF;
ELSE
			SELECT COUNT(1) INTO V_BL_CNTNR_INSPCTS FROM BL_ITEM_ENTRIES
			WHERE PORT_CD    		= :BA_STRG_REQS.PORT_CD
			AND MFST_TYPE 		= :BA_STRG_REQ_ITEMS.MFST_TYPE
			AND MFST_NBR  		= :BA_STRG_REQ_ITEMS.MFST_NBR2
			AND MFST_DT   		= :BA_STRG_REQ_ITEMS.MFST_DT2
			AND BL_SEQ    		= :BA_STRG_REQ_ITEMS.BL_SEQ2
			AND ITEM_SEQ  		= :BA_STRG_REQ_ITEMS.BL_ITEM_SEQ
			;

			IF V_BL_CNTNR_INSPCTS = 0 THEN
				STR.DISPALERT('هذا الصنف غير موجود على بوابة منطقة الأيداع','ERROR');
				RAISE FORM_TRIGGER_FAILURE;
			END IF;
END IF;

END IF;
END;
/* CGFK$VALDIDATE_FK_OVF */
/* Check that foreign key value exists in referenced table */
BEGIN
  IF (    name_in('BA_STRG_REQ_ITEMS.MFST_TYPE') IS NOT NULL
      AND name_in('BA_STRG_REQ_ITEMS.MFST_NBR2') IS NOT NULL
      AND name_in('BA_STRG_REQ_ITEMS.MFST_DT2') IS NOT NULL
      AND name_in('BA_STRG_REQ_ITEMS.BL_SEQ2') IS NOT NULL
      AND name_in('BA_STRG_REQ_ITEMS.BL_ITEM_SEQ') IS NOT NULL
      AND name_in('BA_STRG_REQ_ITEMS.PORT_CD') IS NOT NULL) THEN
    BEGIN
      CGFK$CHK_BA_STRG_REQ_ITEMS_SRI(
        :BA_STRG_REQ_ITEMS.ARRVL_DT              /* MOD: Value in Item :BA_STRG_REQ_ITEMS.ARRVL_DT.                                                                                                                                           */
       ,:BA_STRG_REQ_ITEMS.VSSL_ARBC_NAME        /* MOD: Value in Item :BA_STRG_REQ_ITEMS.VSSL_ARBC_NAME.                                                                                                                                     */
       ,:BA_STRG_REQ_ITEMS.VYG_NBR               /* MOD: Value in Item :BA_STRG_REQ_ITEMS.VYG_NBR.                                                                                                                                            */
       ,:BA_STRG_REQ_ITEMS.BL_TOT_KG_WGT         /* MOD: Value in Item :BA_STRG_REQ_ITEMS.BL_TOT_KG_WGT.                                                                                                                                      */
       ,:BA_STRG_REQ_ITEMS.BL_TOT_ITEMS          /* MOD: Value in Item :BA_STRG_REQ_ITEMS.BL_TOT_ITEMS.                                                                                                                                       */
       ,:BA_STRG_REQ_ITEMS.BL_NBR                /* MOD: Value in Item :BA_STRG_REQ_ITEMS.BL_NBR.                                                                                                                                             */
       ,:BA_STRG_REQ_ITEMS.VSSL_PKG_TYPE_DESC    /* MOD: Value in Item :BA_STRG_REQ_ITEMS.VSSL_PKG_TYPE_DESC.                                                                                                                                 */
       ,:BA_STRG_REQ_ITEMS.VSSL_GDS_TYPE_DESC    /* MOD: Value in Item :BA_STRG_REQ_ITEMS.VSSL_GDS_TYPE_DESC.                                                                                                                                 */
       ,:BA_STRG_REQ_ITEMS.CNTNR_MRK             /* MOD: Value in Item :BA_STRG_REQ_ITEMS.CNTNR_MRK.                                                                                                                                          */
       ,:BA_STRG_REQ_ITEMS.VBI_CNTNR_SEQ         /* MOD: Value in Item :BA_STRG_REQ_ITEMS.VBI_CNTNR_SEQ.                                                                                                                                      */
       ,:BA_STRG_REQ_ITEMS.VBI_ACTL_WGT          /* MOD: Value in Item :BA_STRG_REQ_ITEMS.VBI_ACTL_WGT.                                                                                                                                       */
       ,:BA_STRG_REQ_ITEMS.VBI_ACTL_QTY          /* MOD: Value in Item :BA_STRG_REQ_ITEMS.VBI_ACTL_QTY.                                                                                                                                       */
       ,:BA_STRG_REQ_ITEMS.VBI_PKG_TYPE_CD       /* MOD: Value in Item :BA_STRG_REQ_ITEMS.VBI_PKG_TYPE_CD.                                                                                                                                    */
       ,:BA_STRG_REQ_ITEMS.ITEM_MARK             /* MOD: Value in Item :BA_STRG_REQ_ITEMS.ITEM_MARK.                                                                                                                                          */
       ,:BA_STRG_REQ_ITEMS.ITEM_GDS_DESC         /* MOD: Value in Item :BA_STRG_REQ_ITEMS.ITEM_GDS_DESC.                                                                                                                                      */
       ,:BA_STRG_REQ_ITEMS.VBI_GDS_TYPE_CD       /* MOD: Value in Item :BA_STRG_REQ_ITEMS.VBI_GDS_TYPE_CD.                                                                                                                                    */
       ,:BA_STRG_REQ_ITEMS.MFST_NBR2             /* IN : Value in Item :BA_STRG_REQ_ITEMS.MFST_NBR2.                                                                                                                                          */
       ,:BA_STRG_REQ_ITEMS.PORT_CD               /* IN : Value in Item :BA_STRG_REQ_ITEMS.PORT_CD.                                                                                                                                            */
       ,:BA_STRG_REQ_ITEMS.BL_SEQ2               /* IN : Value in Item :BA_STRG_REQ_ITEMS.BL_SEQ2.                                                                                                                                            */
       ,:BA_STRG_REQ_ITEMS.BL_ITEM_SEQ           /* IN : Value in Item :BA_STRG_REQ_ITEMS.BL_ITEM_SEQ.                                                                                                                                        */
       ,:BA_STRG_REQ_ITEMS.MFST_TYPE             /* IN : Value in Item :BA_STRG_REQ_ITEMS.MFST_TYPE.                                                                                                                                          */
       ,:BA_STRG_REQ_ITEMS.MFST_DT2          );  /* IN : Value in Item :BA_STRG_REQ_ITEMS.MFST_DT2.                                                                                                                                           */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(13, 'This <p1> does not exist', 'MFST_TYPE,BL_ITEM_SEQ,BL_SEQ,MFST_NBR' ), 'W', 'OFG', 13);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
END;
```

#### BA_STRG_REQ_ITEMS.BL_ITEMS_SEQ_BUT · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.BL_ITEMS_SEQ_BUT` · Execution hierarchy: default (Override)
- Lines: 7 total / 5 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
NULL;

BEGIN
  go_item('BA_STRG_REQ_ITEMS.BL_ITEM_SEQ');
  do_key('List_values');
END;
```

#### BA_STRG_REQ_ITEMS.VBI_GDS_TYPE_CD · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.VBI_GDS_TYPE_CD` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEMS.VSSL_GDS_TYPE_DESC · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.VSSL_GDS_TYPE_DESC` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEMS.ITEM_GDS_DESC · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.ITEM_GDS_DESC` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEMS.ITEM_MARK · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.ITEM_MARK` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEMS.VBI_PKG_TYPE_CD · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.VBI_PKG_TYPE_CD` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEMS.VSSL_PKG_TYPE_DESC · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.VSSL_PKG_TYPE_DESC` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEMS.VBI_ACTL_QTY · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.VBI_ACTL_QTY` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEMS.VBI_ACTL_WGT · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.VBI_ACTL_WGT` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEMS.VBI_CNTNR_SEQ · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.VBI_CNTNR_SEQ` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEMS.CNTNR_MRK · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.CNTNR_MRK` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEMS.PKG_TYPE_CD · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.PKG_TYPE_CD` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEMS.GDS_TYPE_CD · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.GDS_TYPE_CD` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEMS.STRG_REQ_DT · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.STRG_REQ_DT` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEMS.NEW_STRD_CNTNR_SEQ · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.NEW_STRD_CNTNR_SEQ` · Execution hierarchy: default (Override)
- Lines: 77 total / 69 active (non-blank, non-comment)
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
	RES     NUMBER := 0;
BEGIN
	pl_id := Get_Parameter_List('LOV_BA_STRG_CNTNRS');
	IF Id_Null(pl_id) THEN
	     pl_id := Create_Parameter_List('LOV_BA_STRG_CNTNRS');
	     IF Id_Null(pl_id) THEN
			Str.Dispalert('Error creating parameter list LOV_BA_STRG_CNTNRS', 'SYSTEM_ERROR');
	      	RAISE FORM_TRIGGER_FAILURE;
	     END IF;

		Add_Parameter(pl_id, 'WINDOW_TITLE ', TEXT_PARAMETER,'قائمة حاويات طلبات التخزين فى منطقة الايداع');
		Add_Parameter(pl_id, 'WINDOW_WIDTH ', TEXT_PARAMETER, 7.5);
		Add_Parameter(pl_id, 'WINDOW_X_POS', TEXT_PARAMETER, 0.4);
		Add_Parameter(pl_id, 'WINDOW_Y_POS', TEXT_PARAMETER, 1);
	      Add_Parameter(pl_id, 'ROW_COUNT', TEXT_PARAMETER, 10);

		Add_Parameter(pl_id, 'P_PORT_CD', TEXT_PARAMETER,:BA_STRG_REQS.PORT_CD);
	      Add_Parameter(pl_id, 'P_REQ_NBR', TEXT_PARAMETER,:BA_STRG_REQS.STRG_REQ_NBR);
	      Add_Parameter(pl_id, 'P_REQ_DT', TEXT_PARAMETER,:BA_STRG_REQS.STRG_REQ_DT);
		Add_Parameter(pl_id, 'P_CNTNR_STA', TEXT_PARAMETER,3);

	      CALL_FORM('LOV_BA_STRG_CNTNRS.fmx',
         	     no_hide,
                 no_replace,
                 no_query_only,
                 pl_id);

	     IF  :GLOBAL.STRD_CNTNR_SEQ IS NOT NULL THEN
		      :BA_STRG_REQ_ITEMS.NEW_STRD_CNTNR_SEQ := :GLOBAL.STRD_CNTNR_SEQ;
		      :BA_STRG_REQ_ITEMS.L_BSC_CNTNR_MRK := :GLOBAL.STRD_CNTNR_MRK;
            	:GLOBAL.STRD_CNTNR_SEQ := NULL;
			:GLOBAL.STRD_CNTNR_MRK := NULL;
	     END IF;

	ELSE
		Str.DispAlert('Parameter list '||'LOV_BA_STRG_CNTNRS'||' already EXISTS!','INFORMATION');
	      RAISE FORM_TRIGGER_FAILURE;
	END IF;
	Destroy_Parameter_List(pl_id);

 END;
```

#### BA_STRG_REQ_ITEMS.NEW_STRD_CNTNR_SEQ · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.NEW_STRD_CNTNR_SEQ` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 31 total / 26 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: STR.DISPARBMSG

```plsql
DECLARE
 SUM_ITEM_WGT NUMBER;
 CNTNR_GDS_WGT NUMBER;
BEGIN
	IF :BA_STRG_REQ_ITEMS.NEW_STRD_CNTNR_SEQ IS NOT NULL THEN
		SELECT  CNTNR_MRK,GDS_WGT
		INTO	  :BA_STRG_REQ_ITEMS.L_BSC_CNTNR_MRK,CNTNR_GDS_WGT
		FROM	  BA_STRG_CNTNRS
		WHERE   PORT_CD 	     = :BA_STRG_REQS.PORT_CD
		AND	  STRG_REQ_NBR   = :BA_STRG_REQS.STRG_REQ_NBR
		AND     STRG_REQ_DT    = :BA_STRG_REQS.STRG_REQ_DT
		AND	  STRD_CNTNR_SEQ = :BA_STRG_REQ_ITEMS.NEW_STRD_CNTNR_SEQ;

		SELECT SUM(ACTL_WGT) INTO SUM_ITEM_WGT FROM BA_STRG_REQ_ITEMS
		WHERE   PORT_CD 	     = :BA_STRG_REQS.PORT_CD
		AND	  STRG_REQ_NBR   = :BA_STRG_REQS.STRG_REQ_NBR
		AND     STRG_REQ_DT    = :BA_STRG_REQS.STRG_REQ_DT
		AND	  NEW_STRD_CNTNR_SEQ = :BA_STRG_REQ_ITEMS.NEW_STRD_CNTNR_SEQ;
		IF SUM_ITEM_WGT + :BA_STRG_REQ_ITEMS.VBI_ACTL_WGT > CNTNR_GDS_WGT THEN
			--MESSAGE('وزن البضائع للحاوية البديلة يجب ألا يقل عن مجموع أوزان أصناف الحاوية البديلة');
			--MESSAGE('وزن البضائع للحاوية البديلة يجب ألا يقل عن مجموع أوزان أصناف الحاوية البديلة');
			STR.DISPARBMSG(18,198,'ERROR');
			RAISE FORM_TRIGGER_FAILURE;
		END IF;
	END IF;

EXCEPTION

	WHEN NO_DATA_FOUND THEN
		RAISE FORM_TRIGGER_FAILURE;
END;
```

#### BA_STRG_REQ_ITEMS.NEW_STRD_CNTNR_SEQ2 · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.NEW_STRD_CNTNR_SEQ2` · Execution hierarchy: default (Override)
- Lines: 6 total / 4 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGLY$WHEN_BUTTON_PRESSED */
/* Replicate default menu functionality */
BEGIN
  go_item('BA_STRG_REQ_ITEMS.NEW_STRD_CNTNR_SEQ');
  do_key('List_values');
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

#### BA_STRG_CNTNRS.STRD_CNTNR_SEQ · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_CNTNRS.STRD_CNTNR_SEQ` · Execution hierarchy: default (Override)
- Lines: 74 total / 66 active (non-blank, non-comment)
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
   pl_id := Get_Parameter_List('LOV_BA_STRG_CNTNRS');
   IF Id_Null(pl_id) THEN
     pl_id := Create_Parameter_List('LOV_BA_STRG_CNTNRS');
     IF Id_Null(pl_id) THEN
		Str.Dispalert('Error creating parameter list LOV_BA_STRG_CNTNRS', 'SYSTEM_ERROR');
	      RAISE Form_Trigger_Failure;
     END IF;

   Add_Parameter(pl_id, 'WINDOW_TITLE ', TEXT_PARAMETER,'قائمة حاويات طلبات التخزين فى منطقة الايداع');
   Add_Parameter(pl_id, 'WINDOW_WIDTH ', TEXT_PARAMETER, 7.5);
   Add_Parameter(pl_id, 'WINDOW_X_POS', TEXT_PARAMETER, 0.4);
   Add_Parameter(pl_id, 'WINDOW_Y_POS', TEXT_PARAMETER, 1);
   Add_Parameter(pl_id, 'ROW_COUNT', TEXT_PARAMETER, 10);

   Add_Parameter(pl_id, 'P_PORT_CD', TEXT_PARAMETER,:BA_STRG_REQS.PORT_CD);
   Add_Parameter(pl_id, 'P_REQ_NBR', TEXT_PARAMETER,:BA_STRG_REQS.STRG_REQ_NBR);
   Add_Parameter(pl_id, 'P_REQ_DT', TEXT_PARAMETER,:BA_STRG_REQS.STRG_REQ_DT);

   CALL_FORM('LOV_BA_STRG_CNTNRS.fmx',
              no_hide,
              no_replace,
              no_query_only,
              pl_id);

	IF  :GLOBAL.STRD_CNTNR_SEQ IS NOT NULL THEN
		Clear_Block(No_Validate);
		EXECUTE_QUERY;
		:GLOBAL.STRD_ITEM_SEQ := NULL;
	END IF;
   	Destroy_Parameter_List(pl_id);
   ELSE
	Str.DispAlert('Parameter list '||'LOV_BA_STRG_CNTNRS'||' already EXISTS!','INFORMATION');
      RAISE Form_Trigger_Failure;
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

#### BA_STRG_CNTNRS.STRD_CNTNR_SEQ · KEY-NEXT-ITEM

- Level: Item · Owner: `BA_STRG_CNTNRS.STRD_CNTNR_SEQ` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 21 total / 9 active (non-blank, non-comment)
- Built-ins: CLEAR_BLOCK, EXECUTE_QUERY, NEXT_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
/*
BEBEGIN	IF :BA_STRG_REQS.GOODS_ORIGIN_CD = 2 THEN
		GO_ITEM('BA_STRG_CNTNRS.STRD_CNTNR_MRK');
	ELSE

		GO_ITEM('BA_STRG_CNTNRS.VSSL_MFST_NBR');
	END IF;
END;
*/

BEGIN
	IF :BA_STRG_CNTNRS.STRD_CNTNR_SEQ IS NOT NULL THEN

		:GLOBAL.STRD_CNTNR_SEQ := :BA_STRG_CNTNRS.STRD_CNTNR_SEQ;
		CLEAR_BLOCK(NO_VALIDATE);
		EXECUTE_QUERY(NO_VALIDATE);
		:GLOBAL.Execute_Query_Now := 0;
	END IF;
	NEXT_ITEM;

END;
```

#### BA_STRG_CNTNRS.STRD_CNT_LOV_BUT · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `BA_STRG_CNTNRS.STRD_CNT_LOV_BUT` · Execution hierarchy: default (Override)
- Lines: 7 total / 5 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
NULL;

BEGIN
  go_item('BA_STRG_CNTNRS.STRD_CNTNR_SEQ');
  do_key('List_values');
END;
```

#### BA_STRG_CNTNRS.VSSL_MFST_NBR · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_CNTNRS.VSSL_MFST_NBR` · Execution hierarchy: default (Override)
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

#### BA_STRG_CNTNRS.VSSL_MFST_DT · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BA_STRG_CNTNRS.VSSL_MFST_DT` · Execution hierarchy: default (Override)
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

#### BA_STRG_CNTNRS.VSSL_CNTNR_SEQ · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_CNTNRS.VSSL_CNTNR_SEQ` · Execution hierarchy: default (Override)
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

#### BA_STRG_CNTNRS.VC_CNTNR_TYPE_CD · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_CNTNRS.VC_CNTNR_TYPE_CD` · Execution hierarchy: default (Override)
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

#### BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD` · Execution hierarchy: default (Override)
- Lines: 73 total / 64 active (non-blank, non-comment)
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
		:BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD := :GLOBAL.CNTNR_TYPE_CD;
		:BA_STRG_CNTNRS.VSSL_CNTNR_TYPE := :GLOBAL.CNTNR_TYPE;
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
- Lines: 40 total / 33 active (non-blank, non-comment)
- Built-ins: NAME_IN, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CGFK$CHK_BA_STRG_CNTNRS_BSC_CT
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE, STR.DISPARBMSG

```plsql
DECLARE
	status   NUMBER;
	wt       NUMBER;
BEGIN

      SELECT CNTNR_TYPE,MIN_TARE_WGT,TYPE_STATUS
	INTO  :BA_STRG_CNTNRS.VSSL_CNTNR_TYPE,WT,status
	FROM CNTNR_TYPES
	WHERE CNTNR_TYPE_CD = :BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD;
	IF status = 1 THEN
		:BA_STRG_CNTNRS.STRD_CNTNR_TARE_WGT := wt;
		:GLOBAL.CNTNR_TARE_WGT := wt;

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
        :BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD);  /* IN : Value in Item :BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD.                                                                                                                                       */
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

#### BA_STRG_CNTNRS.CNTNR_TYPE_LOV_BUT · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `BA_STRG_CNTNRS.CNTNR_TYPE_LOV_BUT` · Execution hierarchy: default (Override)
- Lines: 7 total / 5 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
NULL;

BEGIN
 go_item('BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD');
 do_key('List_values');
END;
```

#### BA_STRG_CNTNRS.VSSL_CNTNR_TYPE · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_CNTNRS.VSSL_CNTNR_TYPE` · Execution hierarchy: default (Override)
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

#### BA_STRG_CNTNRS.VC_ACTL_TARE_WT · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_CNTNRS.VC_ACTL_TARE_WT` · Execution hierarchy: default (Override)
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
- Lines: 7 total / 6 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: STR.DISPARBMSG

```plsql
BEGIN
	IF :GLOBAL.CNTNR_TARE_WGT > :BA_STRG_CNTNRS.STRD_CNTNR_TARE_WGT THEN
		--STR.DISPALERT('وزن الحاوية لا يمكن أن يقل عن الوزن فى نوع الحاوية','ERROR');
		STR.DISPARBMSG(18,66,'ERROR');
		RAISE FORM_TRIGGER_FAILURE;
	END IF;
END;
```

#### BA_STRG_CNTNRS.VC_GOODS_WT · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_CNTNRS.VC_GOODS_WT` · Execution hierarchy: default (Override)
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
- Lines: 15 total / 13 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: STR.DISPARBMSG

```plsql
DECLARE
 SUM_ITEM_WGT NUMBER;
BEGIN
 SELECT SUM(ACTL_WGT) INTO SUM_ITEM_WGT FROM BA_STRG_REQ_ITEMS
 WHERE PORT_CD = :BA_STRG_REQS.PORT_CD
 AND STRG_REQ_NBR = :BA_STRG_REQS.STRG_REQ_NBR
 AND STRG_REQ_DT = :BA_STRG_REQS.STRG_REQ_DT
 AND NEW_STRD_CNTNR_SEQ = :BA_STRG_CNTNRS.STRD_CNTNR_SEQ;
 IF SUM_ITEM_WGT > :BA_STRG_CNTNRS.STRD_CNTNR_GDS_WGT THEN
  --MESSAGE('وزن البضائع للحاوية البديلة يجب ألا يقل عن مجموع أوزان أصناف الحاوية البديلة');
  --MESSAGE('وزن البضائع للحاوية البديلة يجب ألا يقل عن مجموع أوزان أصناف الحاوية البديلة');
  STR.DISPARBMSG(18,198,'ERROR');
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
END;
```

#### BA_STRG_CNTNRS.VC_CNTNR_RMRKS · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_CNTNRS.VC_CNTNR_RMRKS` · Execution hierarchy: default (Override)
- Lines: 46 total / 43 active (non-blank, non-comment)
- Built-ins: GET_BLOCK_PROPERTY, GET_ITEM_PROPERTY, GET_RECORD_PROPERTY, LIST_VALUES, NAME_IN, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CGSF$CLR_BA_STRG_CNTNRS_BSC_VC
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS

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
/* CGFK$KL_CLR_DEPS_OVF */
/* Clear dependent items, if this item is null. */
BEGIN
  IF (name_in('BA_STRG_CNTNRS.VC_CNTNR_RMRKS') IS NULL) THEN
    BEGIN
      CGSF$CLR_BA_STRG_CNTNRS_BSC_VC;
    EXCEPTION
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
  list_values;
END;
```

#### BA_STRG_CNTNRS.VC_CNTNR_RMRKS · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BA_STRG_CNTNRS.VC_CNTNR_RMRKS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 43 total / 38 active (non-blank, non-comment)
- Built-ins: NAME_IN
- Program units (form): CGFK$LKP_BA_STRG_CNTNRS_BSC_VC, CGSF$CLR_BA_STRG_CNTNRS_BSC_VC
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE

```plsql
/* CGFK$WVI_CLR_DEPS_OVF */
/* Clear dependent items, if this item is null. */
BEGIN
  IF (name_in('BA_STRG_CNTNRS.VC_CNTNR_RMRKS') IS NULL) THEN
    IF (:SYSTEM.RECORD_STATUS = 'NEW') THEN
      RETURN;
    END IF;
    BEGIN
      CGSF$CLR_BA_STRG_CNTNRS_BSC_VC;
    EXCEPTION
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
END;

/* CGFK$VALDIDATE_FK_OVF */
/* Check that foreign key value exists in referenced table */
BEGIN
  IF (name_in('BA_STRG_CNTNRS.VC_CNTNR_RMRKS') IS NOT NULL) THEN
      BEGIN
        CGFK$LKP_BA_STRG_CNTNRS_BSC_VC(
          TRUE                                /* IN : Is the trigger item level?                                                                                                                                                              */
         ,:BA_STRG_CNTNRS.VSSL_CNTNR_TYPE     /* MOD: Value in Item :BA_STRG_CNTNRS.VSSL_CNTNR_TYPE.                                                                                                                                          */
         ,:BA_STRG_CNTNRS.VC_SHPG_AGNT_NBR    /* MOD: Value in Item :BA_STRG_CNTNRS.VC_SHPG_AGNT_NBR.                                                                                                                                         */
         ,:BA_STRG_CNTNRS.VC_GOODS_WT         /* MOD: Value in Item :BA_STRG_CNTNRS.VC_GOODS_WT.                                                                                                                                              */
         ,:BA_STRG_CNTNRS.VC_ACTL_TARE_WT     /* MOD: Value in Item :BA_STRG_CNTNRS.VC_ACTL_TARE_WT.                                                                                                                                          */
         ,:BA_STRG_CNTNRS.VC_CNTNR_TYPE_CD    /* MOD: Value in Item :BA_STRG_CNTNRS.VC_CNTNR_TYPE_CD.                                                                                                                                         */
         ,:BA_STRG_CNTNRS.VC_CNTNR_MRK        /* MOD: Value in Item :BA_STRG_CNTNRS.VC_CNTNR_MRK.                                                                                                                                             */
         ,:BA_STRG_CNTNRS.PORT_CD             /* MOD: Value in Item :BA_STRG_CNTNRS.PORT_CD.                                                                                                                                                  */
         ,:BA_STRG_CNTNRS.VSSL_MFST_TYPE      /* MOD: Value in Item :BA_STRG_CNTNRS.VSSL_MFST_TYPE.                                                                                                                                           */
         ,:BA_STRG_CNTNRS.VSSL_CNTNR_SEQ      /* MOD: Value in Item :BA_STRG_CNTNRS.VSSL_CNTNR_SEQ.                                                                                                                                           */
         ,:BA_STRG_CNTNRS.VSSL_MFST_DT        /* MOD: Value in Item :BA_STRG_CNTNRS.VSSL_MFST_DT.                                                                                                                                             */
         ,:BA_STRG_CNTNRS.VSSL_MFST_NBR   );  /* MOD: Value in Item :BA_STRG_CNTNRS.VSSL_MFST_NBR.                                                                                                                                            */
      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          Des$Form_errors.PUSH('مسلسل غير صحيح', 'E', 'OFG', 0);
          Des$Form_errors.RAISE_FAILURE;
        WHEN OTHERS THEN
          CGTE$OTHER_EXCEPTIONS;
      END;
  END IF;
END;
```

#### BA_STRG_CNTNRS.VC_SHPG_AGNT_NBR · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_CNTNRS.VC_SHPG_AGNT_NBR` · Execution hierarchy: default (Override)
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

#### BA_STRG_CNTNRS.VSSL_MFST_TYPE · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_CNTNRS.VSSL_MFST_TYPE` · Execution hierarchy: default (Override)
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

#### BA_STRG_CNTNRS.STRG_REQ_DT · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BA_STRG_CNTNRS.STRG_REQ_DT` · Execution hierarchy: default (Override)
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
| CGDV$BA_STRG_CNTNRS_VSSL_MFST_ | Valid values for نوع المانفست | CGDV$MFST_TYPES | RV_LOW_VALUE → BA_STRG_CNTNRS.VSSL_MFST_TYPE | BA_STRG_CNTNRS.VSSL_MFST_TYPE | not in XML (item property `ValidateFromList` absent → default/OLB) | default/OLB |
| CGFK$BA_STRG_CNTNRS_STRD_CNTNR | Valid values for نــــوع الحــــــاويــــــة | CGFK$BA_STRG_CNTNRS_STRD_CNTNR | STRD_CNTNR_TYPE_CD → BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD | BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD | not in XML (item property `ValidateFromList` absent → default/OLB) | default/OLB |
| CGFK$BA_STRG_CNTNRS_VC_CNTNR_R | Valid values for ملاحظــــــات الشحــــن | CGFK$BA_STRG_CNTNRS_VC_CNTNR_R | VSSL_MFST_NBR → BA_STRG_CNTNRS.VSSL_MFST_NBR; VSSL_CNTNR_SEQ → BA_STRG_CNTNRS.VSSL_CNTNR_SEQ; VC_CNTNR_TYPE_CD → BA_STRG_CNTNRS.VC_CNTNR_TYPE_CD; VC_ACTL_TARE_WT → BA_STRG_CNTNRS.VC_ACTL_TARE_WT; VC_SHPG_AGNT_NBR → BA_STRG_CNTNRS.VC_SHPG_AGNT_NBR; VSSL_MFST_TYPE → BA_STRG_CNTNRS.VSSL_MFST_TYPE; VSSL_MFST_DT → BA_STRG_CNTNRS.VSSL_MFST_DT; VC_CNTNR_MRK → BA_STRG_CNTNRS.VC_CNTNR_MRK; VSSL_CNTNR_TYPE → BA_STRG_CNTNRS.VSSL_CNTNR_TYPE; VC_GOODS_WT → BA_STRG_CNTNRS.VC_GOODS_WT; VC_CNTNR_RMRKS → BA_STRG_CNTNRS.VC_CNTNR_RMRKS | BA_STRG_CNTNRS.VC_CNTNR_RMRKS | not in XML (item property `ValidateFromList` absent → default/OLB) | default/OLB |
| CGFK$BA_STRG_REQ_ITEMS_NEW_STR | Valid values for الحاوية البديلــــة | CGFK$BA_STRG_REQ_ITEMS_NEW_STR | STRG_REQ_NBR → BA_STRG_REQ_ITEMS.STRG_REQ_NBR; STRG_REQ_DT → BA_STRG_REQ_ITEMS.STRG_REQ_DT; PORT_CD → BA_STRG_REQ_ITEMS.PORT_CD; NEW_STRD_CNTNR_SEQ → BA_STRG_REQ_ITEMS.NEW_STRD_CNTNR_SEQ; L_BSC_CNTNR_MRK → BA_STRG_REQ_ITEMS.L_BSC_CNTNR_MRK | BA_STRG_REQ_ITEMS.NEW_STRD_CNTNR_SEQ | not in XML (item property `ValidateFromList` absent → default/OLB) | default/OLB |
| CGFK$BA_STRG_REQ_ITEMS_MFST_TY | Valid values for نوع المانفيست | CGFK$BA_STRG_REQ_ITEMS_MFST_TY | MFST_NBR2 → BA_STRG_REQ_ITEMS.MFST_NBR2; VSSL_ARBC_NAME → BA_STRG_REQ_ITEMS.VSSL_ARBC_NAME; BL_SEQ2 → BA_STRG_REQ_ITEMS.BL_SEQ2; BL_ITEM_SEQ → BA_STRG_REQ_ITEMS.BL_ITEM_SEQ; ITEM_GDS_DESC → BA_STRG_REQ_ITEMS.ITEM_GDS_DESC; VBI_PKG_TYPE_CD → BA_STRG_REQ_ITEMS.VBI_PKG_TYPE_CD; VBI_CNTNR_SEQ → BA_STRG_REQ_ITEMS.VBI_CNTNR_SEQ; MFST_TYPE → BA_STRG_REQ_ITEMS.MFST_TYPE; DANGER_STA_CD → (not returned); ACTL_TARE_WT → (not returned); BL_SHPMT_GNRL_DESC → (not returned); GOODS_WT → (not returned); MFST_DT2 → BA_STRG_REQ_ITEMS.MFST_DT2; VYG_NBR → BA_STRG_REQ_ITEMS.VYG_NBR; SHPMT_TYPE_CD → (not returned); BL_RMRKS → (not returned); BL_STA_CD → (not returned); ARRVL_DT → BA_STRG_REQ_ITEMS.ARRVL_DT; PORT_CD → BA_STRG_REQ_ITEMS.PORT_CD; BL_NBR → BA_STRG_REQ_ITEMS.BL_NBR; BL_TOT_ITEMS → BA_STRG_REQ_ITEMS.BL_TOT_ITEMS; BL_TOT_KG_WGT → BA_STRG_REQ_ITEMS.BL_TOT_KG_WGT; VBI_GDS_TYPE_CD → BA_STRG_REQ_ITEMS.VBI_GDS_TYPE_CD; VSSL_GDS_TYPE_DESC → BA_STRG_REQ_ITEMS.VSSL_GDS_TYPE_DESC; ITEM_MARK → BA_STRG_REQ_ITEMS.ITEM_MARK; VSSL_PKG_TYPE_DESC → BA_STRG_REQ_ITEMS.VSSL_PKG_TYPE_DESC; VBI_ACTL_QTY → BA_STRG_REQ_ITEMS.VBI_ACTL_QTY; VBI_ACTL_WGT → BA_STRG_REQ_ITEMS.VBI_ACTL_WGT; CNTNR_MRK → BA_STRG_REQ_ITEMS.CNTNR_MRK | BA_STRG_REQ_ITEMS.MFST_TYPE | not in XML (item property `ValidateFromList` absent → default/OLB) | default/OLB |
| CGDV$BA_STRG_REQS_ISN_TYPE | Valid values for Isn Type | CGDV$ISN_TYPE | RV_LOW_VALUE → BA_STRG_REQS.ISN_TYPE | BA_STRG_REQS.ISN_TYPE | not in XML (item property `ValidateFromList` absent → default/OLB) | default/OLB |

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


#### CGLT$CVS_DATA
- Type: Static · Attached to LOV: NO
- Columns: NAME (50), MASTER_TAB (50), PAGE (50), WINDOW (50), STACK_CANVAS (2000), BLOCKS (2000), NAV_ITEM (100), EXTRA_TEXT (500)
- Static values: {"Index": "1", "Value": "CG$M_TAB_1_PAGE_1"}; {"Index": "2", "Value": "CG$M_TAB_1_PAGE_2"}; {"Index": "1", "Value": "CG$M_TAB_1"}; {"Index": "2", "Value": "CG$M_TAB_1"}; {"Index": "1", "Value": "CG$PAGE_1"}; {"Index": "2", "Value": "CG$PAGE_1"}; {"Index": "1", "Value": "CGSO$WINDOW_1"}; {"Index": "2", "Value": "CGSO$WINDOW_1"}; {"Index": "1", "Value": ""}; {"Index": "2", "Value": ""}; {"Index": "1", "Value": "BA_STRG_REQ_ITEMS"}; {"Index": "2", "Value": "BA_STRG_CNTNRS"}; {"Index": "1", "Value": "BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ"}; {"Index": "2", "Value": "BA_STRG_CNTNRS.STRD_CNTNR_SEQ"}; {"Index": "1", "Value": ""}; {"Index": "2", "Value": ""}


#### CGFK$BA_STRG_CNTNRS_STRD_CNTNR
- Type: Query · Attached to LOV: yes
- Columns: STRD_CNTNR_TYPE_CD Number(2)

```sql
SELECT CNTNR_TYPE_CD  STRD_CNTNR_TYPE_CD  /* CG$FK */
FROM   CNTNR_TYPES
```


#### CGFK$BA_STRG_CNTNRS_VC_CNTNR_R
- Type: Query · Attached to LOV: yes
- Columns: VSSL_MFST_NBR Number(6), VSSL_CNTNR_SEQ Number(4), VC_CNTNR_TYPE_CD Number(2), VC_ACTL_TARE_WT Number(16), VC_SHPG_AGNT_NBR Number(4), VSSL_MFST_TYPE Number(1), VSSL_MFST_DT Date(0), VC_CNTNR_MRK (25), VSSL_CNTNR_TYPE (40), VC_GOODS_WT Number(16), VC_CNTNR_RMRKS (200)

```sql
SELECT L_VC.MFST_NBR  VSSL_MFST_NBR  /* CG$FK */
      ,L_VC.CNTNR_SEQ  VSSL_CNTNR_SEQ
      ,L_VC.CNTNR_TYPE_CD  VC_CNTNR_TYPE_CD
      ,L_VC.ACTL_TARE_WT  VC_ACTL_TARE_WT
      ,L_VC.SHPG_AGNT_NBR  VC_SHPG_AGNT_NBR
      ,L_VC.MFST_TYPE  VSSL_MFST_TYPE
      ,L_VC.MFST_DT  VSSL_MFST_DT
      ,L_VC.CNTNR_MRK  VC_CNTNR_MRK
      ,L_CNTT.CNTNR_TYPE  VSSL_CNTNR_TYPE
      ,L_VC.GOODS_WT  VC_GOODS_WT
      ,L_VC.CNTNR_RMRKS  VC_CNTNR_RMRKS
      ,L_VC.PORT_CD  PORT_CD
FROM   VSSL_CNTNRS L_VC
      ,CNTNR_TYPES L_CNTT
WHERE  L_CNTT.CNTNR_TYPE_CD = L_VC.CNTNR_TYPE_CD
AND    L_VC.PORT_CD = :BA_STRG_CNTNRS.PORT_CD
```


#### CGFK$BA_STRG_REQ_ITEMS_NEW_STR
- Type: Query · Attached to LOV: yes
- Columns: STRG_REQ_NBR Number(6), STRG_REQ_DT Date(0), PORT_CD Number(3), NEW_STRD_CNTNR_SEQ Number(4), L_BSC_CNTNR_MRK (25)

```sql
SELECT L_BSC.STRG_REQ_NBR  STRG_REQ_NBR  /* CG$FK */
      ,L_BSC.STRG_REQ_DT  STRG_REQ_DT
      ,L_BSC.PORT_CD  PORT_CD
      ,L_BSC.STRD_CNTNR_SEQ  NEW_STRD_CNTNR_SEQ
      ,L_BSC.CNTNR_MRK  L_BSC_CNTNR_MRK
FROM   BA_STRG_CNTNRS L_BSC
WHERE  L_BSC.STRG_REQ_NBR = :BA_STRG_REQ_ITEMS.STRG_REQ_NBR
AND    L_BSC.STRG_REQ_DT = :BA_STRG_REQ_ITEMS.STRG_REQ_DT
AND    L_BSC.PORT_CD = :BA_STRG_REQ_ITEMS.PORT_CD
```


#### CGFK$BA_STRG_REQ_ITEMS_MFST_TY
- Type: Query · Attached to LOV: yes
- Columns: MFST_NBR2 Number(6), VSSL_ARBC_NAME (100), BL_SEQ2 Number(8), BL_ITEM_SEQ Number(4), ITEM_GDS_DESC (200), VBI_PKG_TYPE_CD Number(3), VBI_CNTNR_SEQ Number(4), MFST_TYPE Number(1), DANGER_STA_CD Number(1), ACTL_TARE_WT Number(16), BL_SHPMT_GNRL_DESC (200), GOODS_WT Number(16), MFST_DT2 Date(0), VYG_NBR (15), SHPMT_TYPE_CD Number(2), BL_RMRKS (200), BL_STA_CD Number(2), ARRVL_DT Date(0), PORT_CD Number(3), BL_NBR (25), BL_TOT_ITEMS Number(4), BL_TOT_KG_WGT Number(20), VBI_GDS_TYPE_CD Number(2), VSSL_GDS_TYPE_DESC (60), ITEM_MARK (22), VSSL_PKG_TYPE_DESC (60), VBI_ACTL_QTY Number(16), VBI_ACTL_WGT Number(16), CNTNR_MRK (25)

```sql
SELECT VBI.MFST_NBR  MFST_NBR2  /* CG$FK */
      ,VM.VSSL_ARBC_NAME  VSSL_ARBC_NAME
      ,VBI.BL_SEQ  BL_SEQ2
      ,VBI.ITEM_SEQ  BL_ITEM_SEQ
      ,VBI.ITEM_GDS_DESC  ITEM_GDS_DESC
      ,VBI.PKG_TYPE_CD  VBI_PKG_TYPE_CD
      ,VBI.CNTNR_SEQ  VBI_CNTNR_SEQ
      ,VBI.MFST_TYPE  MFST_TYPE
      ,VBI.DANGER_STA_CD  DANGER_STA_CD
      ,VC.ACTL_TARE_WT  ACTL_TARE_WT
      ,VB.BL_SHPMT_GNRL_DESC  BL_SHPMT_GNRL_DESC
      ,VC.GOODS_WT  GOODS_WT
      ,VBI.MFST_DT  MFST_DT2
      ,VM.VYG_NBR  VYG_NBR
      ,VB.SHPMT_TYPE_CD  SHPMT_TYPE_CD
      ,VB.BL_RMRKS  BL_RMRKS
      ,VB.BL_STA_CD  BL_STA_CD
      ,VM.ARRVL_DT  ARRVL_DT
      ,VBI.PORT_CD  PORT_CD
      ,VB.BL_NBR  BL_NBR
      ,VB.BL_TOT_ITEMS  BL_TOT_ITEMS
      ,VB.BL_TOT_KG_WGT  BL_TOT_KG_WGT
      ,VBI.GDS_TYPE_CD  VBI_GDS_TYPE_CD
      ,L_SGT2.GDS_TYPE_DESC  VSSL_GDS_TYPE_DESC
      ,VBI.ITEM_MARK  ITEM_MARK
      ,L_PT.PKG_TYPE_DESC  VSSL_PKG_TYPE_DESC
      ,VBI.ACTL_QTY  VBI_ACTL_QTY
      ,VBI.ACTL_WGT  VBI_ACTL_WGT
      ,VC.CNTNR_MRK  CNTNR_MRK
FROM   VSSL_BL_ITEMS VBI
      ,VSSL_CNTNRS VC
      ,SEA_GOODS_TYPES L_SGT2
      ,PKG_TYPES L_PT
      ,VSSL_BLS VB
      ,VSSL_MFSTS VM
WHERE  VC.PORT_CD (+) = VBI.PORT_CD
AND    VC.MFST_NBR (+) = VBI.MFST_NBR
AND    VC.MFST_TYPE (+) = VBI.MFST_TYPE
AND    VC.MFST_DT (+) = VBI.MFST_DT
AND    VC.CNTNR_SEQ (+) = VBI.CNTNR_SEQ
AND    L_SGT2.GDS_TYPE_CD (+) = VBI.GDS_TYPE_CD
AND    L_PT.PKG_TYPE_CD (+) = VBI.PKG_TYPE_CD
AND    VB.MFST_TYPE (+) = VBI.MFST_TYPE
AND    VB.MFST_NBR (+) = VBI.MFST_NBR
AND    VB.MFST_DT (+) = VBI.MFST_DT
AND    VB.BL_SEQ (+) = VBI.BL_SEQ
AND    VB.PORT_CD (+) = VBI.PORT_CD
AND    VM.MFST_DT (+) = VB.MFST_DT
AND    VM.PORT_CD (+) = VB.PORT_CD
AND    VM.MFST_TYPE (+) = VB.MFST_TYPE
AND    VM.MFST_NBR (+) = VB.MFST_NBR
AND    VC.PORT_CD = :BA_STRG_REQ_ITEMS.PORT_CD
```


#### CGDV$ISN_TYPE
- Type: Query · Attached to LOV: yes · Comment: CGDV.D.ISN_TYPE.L
- Columns: RV_LOW_VALUE (1)

```sql
SELECT  substr(RV_LOW_VALUE,1,1)  RV_LOW_VALUE
FROM    CG_REF_CODES
WHERE   RV_DOMAIN = 'ISN_TYPE'
ORDER BY  RV_LOW_VALUE
```



## 8. Canvases & Windows

| Canvas | Type | Window | Size (W×H) | Viewport | Tab pages | Items shown | Subclassed from |
|---|---|---|---|---|---|---|---|
| LSIDE | Content (default) / OLB | default/OLB | – | – | – | 0: – | CIC_OLB.olb:LSIDE |
| EDI_MSG | Content (default) / OLB | default/OLB | – | – | – | 0: – | CIC_OLB.olb:EDI_MSG |
| TITLE | Content (default) / OLB | default/OLB | – | – | – | 0: – | CIC_OLB.olb:TITLE |
| TOOLBAR | Content (default) / OLB | default/OLB | – | – | – | 0: – | CIC_OLB.olb:TOOLBAR |
| CG$PAGE_1 | Content (default) / OLB | CGSO$WINDOW_1 | 8300×5238 | 0×4800 | – | 9: PORT_CD, L_SDP_PORT_NAME, REQ_STA_CD, STRG_REQ_NBR, STRG_REQ_DT, OWNER_NAME, GOODS_ORIGIN_CD, STRG_DIRECTION_CD, STRG_REQ_RMRKS | cic_olb.olb:CGSO$CANVAS |
| CG$M_TAB_1 | Content (default) / OLB | default/OLB | 8383×2921 | 8383×2921 | CG$M_TAB_1_PAGE_1, CG$M_TAB_1_PAGE_2 | 44: STRD_ITEM_SEQ, STRD_ITEM_LOV_BUT, MFST_TYPE, MFST_NBR2, MFST_NBR_LOV, MFST_DT2, VYG_NBR, VSSL_ARBC_NAME, ARRVL_DT, BL_SEQ2, BL_SEQ_BTN, BL_NBR, BL_TOT_ITEMS, BL_TOT_KG_WGT, BL_ITEM_SEQ, BL_ITEMS_SEQ_BUT, VBI_GDS_TYPE_CD, VSSL_GDS_TYPE_DESC, ITEM_GDS_DESC, ITEM_MARK, VBI_PKG_TYPE_CD, VSSL_PKG_TYPE_DESC, VBI_ACTL_QTY, VBI_ACTL_WGT, VBI_CNTNR_SEQ, CNTNR_MRK, NEW_STRD_CNTNR_SEQ, NEW_STRD_CNTNR_SEQ2, L_BSC_CNTNR_MRK, STRD_ITEM_STA, STRD_CNTNR_SEQ, STRD_CNT_LOV_BUT, VSSL_MFST_NBR, VSSL_MFST_DT, VSSL_CNTNR_SEQ, STRD_CNTNR_MRK, STRD_CNTNR_TYPE_CD, CNTNR_TYPE_LOV_BUT, VSSL_CNTNR_TYPE, STRD_CNTNR_TARE_WGT, STRD_CNTNR_GDS_WGT, VC_CNTNR_RMRKS, STRD_CNTNR_RMRKS, STRD_CNTNR_STA | cic_olb.olb:CGSO$CANVAS_TAB |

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
| 16 | CGDV$POPULATE_DYNAMIC_LISTS | Procedure | 61 / 53 | PU CG$WHEN_NEW_FORM_INSTANCE | CREATE_GROUP_FROM_QUERY, DELETE_GROUP, POPULATE_GROUP, POPULATE_LIST | – | – |
| 17 | CGFK$QRY_BA_STRG_REQS_BASR_SDP | Procedure | 22 / 20 | BA_STRG_REQS.POST-QUERY | – | – | – |
| 18 | CGFK$CHK_BA_STRG_REQS_BASR_SDP | Procedure | 22 / 20 | not referenced in XML code | – | – | – |
| 19 | CGFK$QRY_BA_STRG_REQ_ITEMS_SRI | Procedure | 100 / 98 | BA_STRG_REQ_ITEMS.POST-QUERY | – | – | L_PT.PKG_TYPE_CD, L_SGT2.GDS_TYPE_CD, VB.BL_SEQ, VB.MFST_DT, VB.MFST_NBR, VB.MFST_TYPE, VB.PORT_CD, VC.CNTNR_SEQ, VC.MFST_DT, VC.MFST_NBR, VC.MFST_TYPE, VC.PORT_CD, VM.MFST_DT, VM.MFST_NBR, VM.MFST_TYPE, VM.PORT_CD |
| 20 | CGFK$CHK_BA_STRG_REQ_ITEMS_SRI | Procedure | 100 / 98 | BA_STRG_REQ_ITEMS.BL_ITEM_SEQ.WHEN-VALIDATE-ITEM, BA_STRG_REQ_ITEMS.BL_SEQ2.WHEN-VALIDATE-ITEM, BA_STRG_REQ_ITEMS.MFST_NBR2.WHEN-VALIDATE-ITEM, BA_STRG_REQ_ITEMS.MFST_TYPE.WHEN-VALIDATE-ITEM | – | – | L_PT.PKG_TYPE_CD, L_SGT2.GDS_TYPE_CD, VB.BL_SEQ, VB.MFST_DT, VB.MFST_NBR, VB.MFST_TYPE, VB.PORT_CD, VC.CNTNR_SEQ, VC.MFST_DT, VC.MFST_NBR, VC.MFST_TYPE, VC.PORT_CD, VM.MFST_DT, VM.MFST_NBR, VM.MFST_TYPE, VM.PORT_CD |
| 21 | CGFK$CHK_BA_STRG_REQ_ITEMS_2 | Procedure | 22 / 20 | not referenced in XML code | – | – | CG$DUMMY |
| 22 | CGFK$CHK_BA_STRG_REQ_ITEMS_3 | Procedure | 28 / 26 | not referenced in XML code | – | – | CG$DUMMY |
| 23 | CGFK$CHK_BA_STRG_REQ_ITEMS_4 | Procedure | 22 / 20 | not referenced in XML code | – | – | CG$DUMMY |
| 24 | CG$SPSS4140_GLOBALS | Package Spec | 4 / 3 | BA_STRG_REQ_ITEMS.POST-QUERY, BA_STRG_REQ_ITEMS.PRE-QUERY | – | – | – |
| 25 | CGFK$CHK_BA_STRG_REQ_ITEMS_5 | Procedure | 30 / 28 | not referenced in XML code | – | – | CG$DUMMY |
| 26 | CGFK$CHK_BA_STRG_REQ_ITEMS_6 | Procedure | 26 / 24 | not referenced in XML code | – | – | CG$DUMMY |
| 27 | CGUV$CHK_SRI_PK | Procedure | 31 / 28 | BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ.WHEN-VALIDATE-ITEM | – | – | CG$DUMMY |
| 28 | CGFK$QRY_BA_STRG_CNTNRS_BSC_VC | Procedure | 58 / 56 | BA_STRG_CNTNRS.POST-QUERY | – | – | L_CNTT.CNTNR_TYPE_CD, L_VC.CNTNR_TYPE_CD |
| 29 | CGFK$CHK_BA_STRG_CNTNRS_BSC_VC | Procedure | 58 / 56 | not referenced in XML code | – | – | L_CNTT.CNTNR_TYPE_CD, L_VC.CNTNR_TYPE_CD |
| 30 | CGSF$CLR_BA_STRG_CNTNRS_BSC_VC | Procedure | 38 / 36 | BA_STRG_CNTNRS.PRE-INSERT, BA_STRG_CNTNRS.PRE-QUERY, BA_STRG_CNTNRS.VC_CNTNR_RMRKS.KEY-LISTVAL, BA_STRG_CNTNRS.VC_CNTNR_RMRKS.WHEN-VALIDATE-ITEM | – | – | – |
| 31 | CGFK$LKP_BA_STRG_CNTNRS_BSC_VC | Procedure | 57 / 54 | BA_STRG_CNTNRS.VC_CNTNR_RMRKS.WHEN-VALIDATE-ITEM | – | – | L_VC.CNTNR_TYPE_CD |
| 32 | CGFK$CHK_BA_STRG_CNTNRS_BSC_TS | Procedure | 28 / 26 | not referenced in XML code | – | – | CG$DUMMY |
| 33 | CGFK$CHK_BA_STRG_CNTNRS_BSC_CT | Procedure | 22 / 20 | BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD.WHEN-VALIDATE-ITEM | – | – | CG$DUMMY |
| 34 | CGFK$CHK_BA_STRG_CNTNRS_BSC_BA | Procedure | 26 / 24 | not referenced in XML code | – | – | CG$DUMMY |
| 35 | CGUV$CHK_BSC_PK | Procedure | 31 / 28 | BA_STRG_CNTNRS.STRD_CNTNR_SEQ.WHEN-VALIDATE-ITEM | – | – | CG$DUMMY |
| 36 | CGRI$CHK_BA_STRG_REQ_ITEMS | Procedure | 55 / 47 | not referenced in XML code | – | – | CG$DUMMY, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE |
| 37 | CGRI$CHK_BA_STRG_CNTNRS | Procedure | 35 / 30 | not referenced in XML code | – | – | CG$DUMMY, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE |
| 38 | CGTE$CHECK_CONSTRAINT_VIO | Function | 69 / 61 | BA_STRG_CNTNRS.ON-ERROR, BA_STRG_REQS.ON-ERROR, BA_STRG_REQ_ITEMS.ON-ERROR | – | – | CGTE$STRIP_CONSTRAINT, CGTE$STRIP_FIRST_ERROR, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH |
| 39 | CGLY$DISPLAY_CANVASES | Procedure | 25 / 23 | PU CGLY$CANVAS_MANAGEMENT | GET_VIEW_PROPERTY | CGLY$RAISE_CANVAS | – |
| 40 | CGLY$GET_RELATED_CANVASES | Procedure | 16 / 13 | FORM.WHEN-NEW-BLOCK-INSTANCE, PU CGLY$CANVAS_MANAGEMENT | GET_VIEW_PROPERTY | – | – |
| 41 | CGLY$RAISE_CANVAS | Procedure | 10 / 8 | PU CGLY$DISPLAY_CANVASES | SET_VIEW_PROPERTY | – | – |
| 42 | CGLY$CANVAS_MANAGEMENT | Procedure | 20 / 18 | FORM.WHEN-NEW-BLOCK-INSTANCE, PU CG$WHEN_NEW_FORM_INSTANCE | GET_ITEM_PROPERTY, GET_VIEW_PROPERTY, SET_WINDOW_PROPERTY | CGLY$DISPLAY_CANVASES, CGLY$GET_RELATED_CANVASES | – |
| 43 | CGBS$TOGGLE | Procedure | 24 / 15 | FORM.KEY-MENU | – | CGBS$MESSAGE_QUERY_MODE, CGBS$SET_QUERY_MODE | CGBS$.COORD_VISIBLE_BLKS, CGBS$.SET_RELATIONS |
| 44 | CGBS$SET_QUERY_MODE | Procedure | 7 / 5 | PU CG$WHEN_NEW_FORM_INSTANCE, PU CGBS$TOGGLE | – | – | – |
| 45 | CGBS$MESSAGE_QUERY_MODE | Procedure | 11 / 9 | PU CGBS$TOGGLE | – | – | DES$FORM_ERRORS.PUSH |
| 46 | UPDT_BL_STATUS | Procedure | 74 / 66 | PU ATTCH_BL_ITEMS, PU DETACH_BL_ITEMS | – | – | – |
| 47 | SHOW_NEW_CNTNR_LOV | Function | 49 / 35 | PU EXEC_FUNS | ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, ID_NULL | – | STR.DISPALERT |
| 48 | SET_BLOCK_ITEMS | Procedure | 36 / 34 | not referenced in XML code | GET_BLOCK_PROPERTY, GET_ITEM_PROPERTY, SET_ITEM_PROPERTY | – | – |
| 49 | MOVE_ALL_CNTNR_ITEMS | Procedure | 62 / 54 | PU EXEC_FUNS | SYNCHRONIZE, COMMIT (DB), RAISE FORM_TRIGGER_FAILURE | SHOW_BA_CNTNR_LOV | STR.DISPARBMSG |
| 50 | INIT_FORM | Procedure | 20 / 18 | FORM.PRE-FORM | SET_ITEM_PROPERTY | – | INTRFACE.MAKE_FIELD_ENTRABLE |
| 51 | GET_NEXT_ITEM_SEQ | Function | 18 / 15 | PU ATTCH_BL_ITEMS, PU CNTNR_UNPACK | – | – | – |
| 52 | GET_NEXT_CNTNR_SEQ | Function | 17 / 14 | BA_STRG_CNTNRS.PRE-INSERT, PU ATTCH_BL_ITEMS | – | – | – |
| 53 | EXEC_FUNS | Procedure | 96 / 76 | PU EXECUTE_FUNCTION | CLEAR_BLOCK, EXECUTE_QUERY, GO_BLOCK, COMMIT (DB), RAISE FORM_TRIGGER_FAILURE | CNTNR_UNPACK, MOVE_ALL_CNTNR_ITEMS, SHOW_NEW_CNTNR_LOV | STR.DISPARBMSG |
| 54 | DISP_BL_DATA | Procedure | 85 / 40 | BA_STRG_REQ_ITEMS.BL_SEQ2.WHEN-VALIDATE-ITEM | RAISE FORM_TRIGGER_FAILURE | – | STR.DISPARBMSG |
| 55 | DETACH_BL_ITEMS | Procedure | 79 / 71 | BA_STRG_REQ_ITEMS.ON-DELETE, PU ATTCH_BL_ITEMS | SYNCHRONIZE, RAISE FORM_TRIGGER_FAILURE | UPDT_BL_STATUS | ACTIVITY.ADD_ACTIVITY, CNTNR_REC.STRD_CNTNR_SEQ |
| 56 | CNTNR_UNPACK | Procedure | 50 / 36 | PU EXEC_FUNS | COMMIT (DB) | GET_NEXT_ITEM_SEQ | INTRFACE.MAKE_BLOCK_FULL_OPERATION, STR.DISPARBMSG |
| 57 | ATTCH_BL_ITEMS | Procedure | 118 / 105 | BA_STRG_REQ_ITEMS.ON-INSERT | SYNCHRONIZE, RAISE FORM_TRIGGER_FAILURE | DETACH_BL_ITEMS, GET_NEXT_CNTNR_SEQ, GET_NEXT_ITEM_SEQ, UPDT_BL_STATUS | ACTIVITY.ADD_ACTIVITY, BL_ITEM_REC.CNTNR_SEQ |
| 58 | ADJ_FUNS | Procedure | 66 / 58 | FORM.KEY-F9, TOOLBAR.FUN_BUT.WHEN-MOUSE-DOWN | GET_ITEM_PROPERTY | – | TMPLT.DISABLE_FUN, TMPLT.ENABLE_ALL_FUNS, TMPLT.ENABLE_FUN, TMPLT.FUN_EXIST |
| 59 | INIT_REQ_REC | Procedure | 12 / 11 | not referenced in XML code | – | – | HIJDATE.CUR_HIJ_DATE |
| 60 | ENABLE_REQ_NBR | Procedure | 12 / 12 | BA_STRG_REQS.STRG_REQ_DT.KEY-NEXT-ITEM | GO_ITEM, SET_ITEM_PROPERTY | – | INTRFACE.MAKE_FIELD_ENTRABLE |
| 61 | SHOW_VSSL_MNFST_LOV | Procedure | 19 / 16 | BA_STRG_REQ_ITEMS.MFST_NBR2.KEY-LISTVAL, BA_STRG_REQ_ITEMS.MFST_NBR2.WHEN-VALIDATE-ITEM | – | MNFST_LOV | – |
| 62 | REQ_MFST_NUM | Function | 21 / 17 | BA_STRG_REQ_ITEMS.MFST_NBR2.WHEN-VALIDATE-ITEM | – | – | – |
| 63 | MNFST_LOV | Procedure | 36 / 29 | PU SHOW_VSSL_MNFST_LOV | ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, ID_NULL, RAISE FORM_TRIGGER_FAILURE | – | STR.DISPALERT |
| 64 | IS_BL_VALID | Function | 129 / 114 | BA_STRG_REQ_ITEMS.BL_SEQ2.WHEN-VALIDATE-ITEM | – | – | STR.DISPALERT, STR.DISPARBMSG |
| 65 | SHOW_BA_CNTNR_LOV | Function | 41 / 36 | PU MOVE_ALL_CNTNR_ITEMS | ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, ID_NULL | – | STR.DISPALERT |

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

### PU CGDV$POPULATE_DYNAMIC_LISTS (Procedure, 61 lines)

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

  rg_id := create_group_from_query('CGDV$DLRG',
    'SELECT RV_MEANING, RV_LOW_VALUE '||
    'FROM   CG_REF_CODES '||
    'WHERE  RV_DOMAIN = ''MFST_TYPES'' '||
    'ORDER BY  2');
  temp := populate_group(rg_id);
  populate_list('BA_STRG_REQ_ITEMS.MFST_TYPE', rg_id);
  delete_group(rg_id);

  rg_id := create_group_from_query('CGDV$DLRG',
    'SELECT RV_MEANING, RV_LOW_VALUE '||
    'FROM   CG_REF_CODES '||
    'WHERE  RV_DOMAIN = ''BA_STRD_ITEM_STATUS'' '||
    'ORDER BY  2');
  temp := populate_group(rg_id);
  populate_list('BA_STRG_REQ_ITEMS.STRD_ITEM_STA', rg_id);
  delete_group(rg_id);

  rg_id := create_group_from_query('CGDV$DLRG',
    'SELECT RV_MEANING, RV_LOW_VALUE '||
    'FROM   CG_REF_CODES '||
    'WHERE  RV_DOMAIN = ''BA_STRD_CNTNR_STATUS'' '||
    'ORDER BY  2');
  temp := populate_group(rg_id);
  populate_list('BA_STRG_CNTNRS.STRD_CNTNR_STA', rg_id);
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

### PU CGFK$QRY_BA_STRG_REQ_ITEMS_SRI (Procedure, 100 lines)

```plsql
/* CGFK$QRY_BA_STRG_REQ_ITEMS_SRI */
PROCEDURE CGFK$QRY_BA_STRG_REQ_ITEMS_SRI(
   P_ARRVL_DT           IN OUT DATE          /* Value in Item :BA_STRG_REQ_ITEMS.ARRVL_DT.           */
  ,P_VSSL_ARBC_NAME     IN OUT VARCHAR2      /* Value in Item :BA_STRG_REQ_ITEMS.VSSL_ARBC_NAME.     */
  ,P_VYG_NBR            IN OUT VARCHAR2      /* Value in Item :BA_STRG_REQ_ITEMS.VYG_NBR.            */
  ,P_BL_TOT_KG_WGT      IN OUT NUMBER        /* Value in Item :BA_STRG_REQ_ITEMS.BL_TOT_KG_WGT.      */
  ,P_BL_TOT_ITEMS       IN OUT NUMBER        /* Value in Item :BA_STRG_REQ_ITEMS.BL_TOT_ITEMS.       */
  ,P_BL_NBR             IN OUT VARCHAR2      /* Value in Item :BA_STRG_REQ_ITEMS.BL_NBR.             */
  ,P_VSSL_PKG_TYPE_DESC IN OUT VARCHAR2      /* Value in Item :BA_STRG_REQ_ITEMS.VSSL_PKG_TYPE_DESC. */
  ,P_VSSL_GDS_TYPE_DESC IN OUT VARCHAR2      /* Value in Item :BA_STRG_REQ_ITEMS.VSSL_GDS_TYPE_DESC. */
  ,P_CNTNR_MRK          IN OUT VARCHAR2      /* Value in Item :BA_STRG_REQ_ITEMS.CNTNR_MRK.          */
  ,P_VBI_CNTNR_SEQ      IN OUT NUMBER        /* Value in Item :BA_STRG_REQ_ITEMS.VBI_CNTNR_SEQ.      */
  ,P_VBI_ACTL_WGT       IN OUT NUMBER        /* Value in Item :BA_STRG_REQ_ITEMS.VBI_ACTL_WGT.       */
  ,P_VBI_ACTL_QTY       IN OUT NUMBER        /* Value in Item :BA_STRG_REQ_ITEMS.VBI_ACTL_QTY.       */
  ,P_VBI_PKG_TYPE_CD    IN OUT NUMBER        /* Value in Item :BA_STRG_REQ_ITEMS.VBI_PKG_TYPE_CD.    */
  ,P_ITEM_MARK          IN OUT VARCHAR2      /* Value in Item :BA_STRG_REQ_ITEMS.ITEM_MARK.          */
  ,P_ITEM_GDS_DESC      IN OUT VARCHAR2      /* Value in Item :BA_STRG_REQ_ITEMS.ITEM_GDS_DESC.      */
  ,P_VBI_GDS_TYPE_CD    IN OUT NUMBER        /* Value in Item :BA_STRG_REQ_ITEMS.VBI_GDS_TYPE_CD.    */
  ,P_MFST_NBR2          IN     NUMBER        /* Value in Item :BA_STRG_REQ_ITEMS.MFST_NBR2.          */
  ,P_PORT_CD            IN     NUMBER        /* Value in Item :BA_STRG_REQ_ITEMS.PORT_CD.            */
  ,P_BL_SEQ2            IN     NUMBER        /* Value in Item :BA_STRG_REQ_ITEMS.BL_SEQ2.            */
  ,P_BL_ITEM_SEQ        IN     NUMBER        /* Value in Item :BA_STRG_REQ_ITEMS.BL_ITEM_SEQ.        */
  ,P_MFST_TYPE          IN     NUMBER        /* Value in Item :BA_STRG_REQ_ITEMS.MFST_TYPE.          */
  ,P_MFST_DT2           IN     DATE    ) IS  /* Value in Item :BA_STRG_REQ_ITEMS.MFST_DT2.           */
/* Query foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT VBI.GDS_TYPE_CD
            ,VBI.ITEM_GDS_DESC
            ,VBI.ITEM_MARK
            ,VBI.PKG_TYPE_CD
            ,VBI.ACTL_QTY
            ,VBI.ACTL_WGT
            ,VBI.CNTNR_SEQ
            ,VC.CNTNR_MRK
            ,L_SGT2.GDS_TYPE_DESC
            ,L_PT.PKG_TYPE_DESC
            ,VB.BL_NBR
            ,VB.BL_TOT_ITEMS
            ,VB.BL_TOT_KG_WGT
            ,VM.VYG_NBR
            ,VM.VSSL_ARBC_NAME
            ,VM.ARRVL_DT
      FROM   VSSL_BL_ITEMS VBI
            ,VSSL_CNTNRS VC
            ,SEA_GOODS_TYPES L_SGT2
            ,PKG_TYPES L_PT
            ,VSSL_BLS VB
            ,VSSL_MFSTS VM
      WHERE  VBI.MFST_DT = P_MFST_DT2
      AND    VBI.MFST_TYPE = P_MFST_TYPE
      AND    (VBI.ITEM_SEQ = P_BL_ITEM_SEQ OR
             (VBI.ITEM_SEQ IS NULL AND
              P_BL_ITEM_SEQ IS NULL ))
      AND    VBI.BL_SEQ = P_BL_SEQ2
      AND    VBI.PORT_CD = P_PORT_CD
      AND    VBI.MFST_NBR = P_MFST_NBR2
      AND    VC.PORT_CD (+) = VBI.PORT_CD
      AND    VC.MFST_NBR (+) = VBI.MFST_NBR
      AND    VC.MFST_TYPE (+) = VBI.MFST_TYPE
      AND    VC.MFST_DT (+) = VBI.MFST_DT
      AND    VC.CNTNR_SEQ (+) = VBI.CNTNR_SEQ
      AND    L_SGT2.GDS_TYPE_CD (+) = VBI.GDS_TYPE_CD
      AND    L_PT.PKG_TYPE_CD (+) = VBI.PKG_TYPE_CD
      AND    VB.MFST_TYPE (+) = VBI.MFST_TYPE
      AND    VB.MFST_NBR (+) = VBI.MFST_NBR
      AND    VB.MFST_DT (+) = VBI.MFST_DT
      AND    VB.BL_SEQ (+) = VBI.BL_SEQ
      AND    VB.PORT_CD (+) = VBI.PORT_CD
      AND    VM.MFST_DT (+) = VB.MFST_DT
      AND    VM.PORT_CD (+) = VB.PORT_CD
      AND    VM.MFST_TYPE (+) = VB.MFST_TYPE
      AND    VM.MFST_NBR (+) = VB.MFST_NBR;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_VBI_GDS_TYPE_CD
          , P_ITEM_GDS_DESC
          , P_ITEM_MARK
          , P_VBI_PKG_TYPE_CD
          , P_VBI_ACTL_QTY
          , P_VBI_ACTL_WGT
          , P_VBI_CNTNR_SEQ
          , P_CNTNR_MRK
          , P_VSSL_GDS_TYPE_DESC
          , P_VSSL_PKG_TYPE_DESC
          , P_BL_NBR
          , P_BL_TOT_ITEMS
          , P_BL_TOT_KG_WGT
          , P_VYG_NBR
          , P_VSSL_ARBC_NAME
          , P_ARRVL_DT;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGFK$CHK_BA_STRG_REQ_ITEMS_SRI (Procedure, 100 lines)

```plsql
/* CGFK$CHK_BA_STRG_REQ_ITEMS_SRI */
PROCEDURE CGFK$CHK_BA_STRG_REQ_ITEMS_SRI(
   P_ARRVL_DT           IN OUT DATE          /* Value in Item :BA_STRG_REQ_ITEMS.ARRVL_DT.           */
  ,P_VSSL_ARBC_NAME     IN OUT VARCHAR2      /* Value in Item :BA_STRG_REQ_ITEMS.VSSL_ARBC_NAME.     */
  ,P_VYG_NBR            IN OUT VARCHAR2      /* Value in Item :BA_STRG_REQ_ITEMS.VYG_NBR.            */
  ,P_BL_TOT_KG_WGT      IN OUT NUMBER        /* Value in Item :BA_STRG_REQ_ITEMS.BL_TOT_KG_WGT.      */
  ,P_BL_TOT_ITEMS       IN OUT NUMBER        /* Value in Item :BA_STRG_REQ_ITEMS.BL_TOT_ITEMS.       */
  ,P_BL_NBR             IN OUT VARCHAR2      /* Value in Item :BA_STRG_REQ_ITEMS.BL_NBR.             */
  ,P_VSSL_PKG_TYPE_DESC IN OUT VARCHAR2      /* Value in Item :BA_STRG_REQ_ITEMS.VSSL_PKG_TYPE_DESC. */
  ,P_VSSL_GDS_TYPE_DESC IN OUT VARCHAR2      /* Value in Item :BA_STRG_REQ_ITEMS.VSSL_GDS_TYPE_DESC. */
  ,P_CNTNR_MRK          IN OUT VARCHAR2      /* Value in Item :BA_STRG_REQ_ITEMS.CNTNR_MRK.          */
  ,P_VBI_CNTNR_SEQ      IN OUT NUMBER        /* Value in Item :BA_STRG_REQ_ITEMS.VBI_CNTNR_SEQ.      */
  ,P_VBI_ACTL_WGT       IN OUT NUMBER        /* Value in Item :BA_STRG_REQ_ITEMS.VBI_ACTL_WGT.       */
  ,P_VBI_ACTL_QTY       IN OUT NUMBER        /* Value in Item :BA_STRG_REQ_ITEMS.VBI_ACTL_QTY.       */
  ,P_VBI_PKG_TYPE_CD    IN OUT NUMBER        /* Value in Item :BA_STRG_REQ_ITEMS.VBI_PKG_TYPE_CD.    */
  ,P_ITEM_MARK          IN OUT VARCHAR2      /* Value in Item :BA_STRG_REQ_ITEMS.ITEM_MARK.          */
  ,P_ITEM_GDS_DESC      IN OUT VARCHAR2      /* Value in Item :BA_STRG_REQ_ITEMS.ITEM_GDS_DESC.      */
  ,P_VBI_GDS_TYPE_CD    IN OUT NUMBER        /* Value in Item :BA_STRG_REQ_ITEMS.VBI_GDS_TYPE_CD.    */
  ,P_MFST_NBR2          IN     NUMBER        /* Value in Item :BA_STRG_REQ_ITEMS.MFST_NBR2.          */
  ,P_PORT_CD            IN     NUMBER        /* Value in Item :BA_STRG_REQ_ITEMS.PORT_CD.            */
  ,P_BL_SEQ2            IN     NUMBER        /* Value in Item :BA_STRG_REQ_ITEMS.BL_SEQ2.            */
  ,P_BL_ITEM_SEQ        IN     NUMBER        /* Value in Item :BA_STRG_REQ_ITEMS.BL_ITEM_SEQ.        */
  ,P_MFST_TYPE          IN     NUMBER        /* Value in Item :BA_STRG_REQ_ITEMS.MFST_TYPE.          */
  ,P_MFST_DT2           IN     DATE    ) IS  /* Value in Item :BA_STRG_REQ_ITEMS.MFST_DT2.           */
/* Validate foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT VBI.GDS_TYPE_CD
            ,VBI.ITEM_GDS_DESC
            ,VBI.ITEM_MARK
            ,VBI.PKG_TYPE_CD
            ,VBI.ACTL_QTY
            ,VBI.ACTL_WGT
            ,VBI.CNTNR_SEQ
            ,VC.CNTNR_MRK
            ,L_SGT2.GDS_TYPE_DESC
            ,L_PT.PKG_TYPE_DESC
            ,VB.BL_NBR
            ,VB.BL_TOT_ITEMS
            ,VB.BL_TOT_KG_WGT
            ,VM.VYG_NBR
            ,VM.VSSL_ARBC_NAME
            ,VM.ARRVL_DT
      FROM   VSSL_BL_ITEMS VBI
            ,VSSL_CNTNRS VC
            ,SEA_GOODS_TYPES L_SGT2
            ,PKG_TYPES L_PT
            ,VSSL_BLS VB
            ,VSSL_MFSTS VM
      WHERE  VBI.MFST_DT = P_MFST_DT2
      AND    VBI.MFST_TYPE = P_MFST_TYPE
      AND    (VBI.ITEM_SEQ = P_BL_ITEM_SEQ OR
             (VBI.ITEM_SEQ IS NULL AND
              P_BL_ITEM_SEQ IS NULL ))
      AND    VBI.BL_SEQ = P_BL_SEQ2
      AND    VBI.PORT_CD = P_PORT_CD
      AND    VBI.MFST_NBR = P_MFST_NBR2
      AND    VC.PORT_CD (+) = VBI.PORT_CD
      AND    VC.MFST_NBR (+) = VBI.MFST_NBR
      AND    VC.MFST_TYPE (+) = VBI.MFST_TYPE
      AND    VC.MFST_DT (+) = VBI.MFST_DT
      AND    VC.CNTNR_SEQ (+) = VBI.CNTNR_SEQ
      AND    L_SGT2.GDS_TYPE_CD (+) = VBI.GDS_TYPE_CD
      AND    L_PT.PKG_TYPE_CD (+) = VBI.PKG_TYPE_CD
      AND    VB.MFST_TYPE (+) = VBI.MFST_TYPE
      AND    VB.MFST_NBR (+) = VBI.MFST_NBR
      AND    VB.MFST_DT (+) = VBI.MFST_DT
      AND    VB.BL_SEQ (+) = VBI.BL_SEQ
      AND    VB.PORT_CD (+) = VBI.PORT_CD
      AND    VM.MFST_DT (+) = VB.MFST_DT
      AND    VM.PORT_CD (+) = VB.PORT_CD
      AND    VM.MFST_TYPE (+) = VB.MFST_TYPE
      AND    VM.MFST_NBR (+) = VB.MFST_NBR;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_VBI_GDS_TYPE_CD
          , P_ITEM_GDS_DESC
          , P_ITEM_MARK
          , P_VBI_PKG_TYPE_CD
          , P_VBI_ACTL_QTY
          , P_VBI_ACTL_WGT
          , P_VBI_CNTNR_SEQ
          , P_CNTNR_MRK
          , P_VSSL_GDS_TYPE_DESC
          , P_VSSL_PKG_TYPE_DESC
          , P_BL_NBR
          , P_BL_TOT_ITEMS
          , P_BL_TOT_KG_WGT
          , P_VYG_NBR
          , P_VSSL_ARBC_NAME
          , P_ARRVL_DT;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGFK$CHK_BA_STRG_REQ_ITEMS_2 (Procedure, 22 lines)

```plsql
/* CGFK$CHK_BA_STRG_REQ_ITEMS_2 */
PROCEDURE CGFK$CHK_BA_STRG_REQ_ITEMS_2(
   P_GDS_TYPE_CD IN NUMBER) IS  /* Value in Item :BA_STRG_REQ_ITEMS.GDS_TYPE_CD. */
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

### PU CGFK$CHK_BA_STRG_REQ_ITEMS_3 (Procedure, 28 lines)

```plsql
/* CGFK$CHK_BA_STRG_REQ_ITEMS_3 */
PROCEDURE CGFK$CHK_BA_STRG_REQ_ITEMS_3(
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

### PU CGFK$CHK_BA_STRG_REQ_ITEMS_4 (Procedure, 22 lines)

```plsql
/* CGFK$CHK_BA_STRG_REQ_ITEMS_4 */
PROCEDURE CGFK$CHK_BA_STRG_REQ_ITEMS_4(
   P_PKG_TYPE_CD IN NUMBER) IS  /* Value in Item :BA_STRG_REQ_ITEMS.PKG_TYPE_CD. */
/* Validate foreign key value/query lookup data. */
  CG$DUMMY VARCHAR2(1);
BEGIN
  DECLARE
    CURSOR C IS
      SELECT  '1'
      FROM   PKG_TYPES
      WHERE  PKG_TYPE_CD = P_PKG_TYPE_CD;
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

### PU CG$SPSS4140_GLOBALS (Package Spec, 4 lines)

```plsql
/* CG$SPSS4140_GLOBALS */
PACKAGE CG$SPSS4140_GLOBALS IS
BA_STRG_REQ_ITEMS_WHERE VARCHAR2(2000) := 'first_time'; /* Block default where clause */
END;
```

### PU CGFK$CHK_BA_STRG_REQ_ITEMS_5 (Procedure, 30 lines)

```plsql
/* CGFK$CHK_BA_STRG_REQ_ITEMS_5 */
PROCEDURE CGFK$CHK_BA_STRG_REQ_ITEMS_5(
   P_STRG_REQ_DT    IN DATE        /* Value in Item :BA_STRG_REQ_ITEMS.STRG_REQ_DT.    */
  ,P_PORT_CD        IN NUMBER      /* Value in Item :BA_STRG_REQ_ITEMS.PORT_CD.        */
  ,P_STRG_REQ_NBR   IN NUMBER      /* Value in Item :BA_STRG_REQ_ITEMS.STRG_REQ_NBR.   */
  ,P_STRD_CNTNR_SEQ IN NUMBER) IS  /* Value in Item :BA_STRG_REQ_ITEMS.STRD_CNTNR_SEQ. */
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

### PU CGFK$CHK_BA_STRG_REQ_ITEMS_6 (Procedure, 26 lines)

```plsql
/* CGFK$CHK_BA_STRG_REQ_ITEMS_6 */
PROCEDURE CGFK$CHK_BA_STRG_REQ_ITEMS_6(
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

### PU CGFK$QRY_BA_STRG_CNTNRS_BSC_VC (Procedure, 58 lines)

```plsql
/* CGFK$QRY_BA_STRG_CNTNRS_BSC_VC */
PROCEDURE CGFK$QRY_BA_STRG_CNTNRS_BSC_VC(
   P_VSSL_CNTNR_TYPE  IN OUT VARCHAR2      /* Value in Item :BA_STRG_CNTNRS.VSSL_CNTNR_TYPE.  */
  ,P_VC_SHPG_AGNT_NBR IN OUT NUMBER        /* Value in Item :BA_STRG_CNTNRS.VC_SHPG_AGNT_NBR. */
  ,P_VC_CNTNR_RMRKS   IN OUT VARCHAR2      /* Value in Item :BA_STRG_CNTNRS.VC_CNTNR_RMRKS.   */
  ,P_VC_GOODS_WT      IN OUT NUMBER        /* Value in Item :BA_STRG_CNTNRS.VC_GOODS_WT.      */
  ,P_VC_ACTL_TARE_WT  IN OUT NUMBER        /* Value in Item :BA_STRG_CNTNRS.VC_ACTL_TARE_WT.  */
  ,P_VC_CNTNR_TYPE_CD IN OUT NUMBER        /* Value in Item :BA_STRG_CNTNRS.VC_CNTNR_TYPE_CD. */
  ,P_VC_CNTNR_MRK     IN OUT VARCHAR2      /* Value in Item :BA_STRG_CNTNRS.VC_CNTNR_MRK.     */
  ,P_PORT_CD          IN     NUMBER        /* Value in Item :BA_STRG_CNTNRS.PORT_CD.          */
  ,P_VSSL_MFST_TYPE   IN     NUMBER        /* Value in Item :BA_STRG_CNTNRS.VSSL_MFST_TYPE.   */
  ,P_VSSL_CNTNR_SEQ   IN     NUMBER        /* Value in Item :BA_STRG_CNTNRS.VSSL_CNTNR_SEQ.   */
  ,P_VSSL_MFST_DT     IN     DATE          /* Value in Item :BA_STRG_CNTNRS.VSSL_MFST_DT.     */
  ,P_VSSL_MFST_NBR    IN     NUMBER  ) IS  /* Value in Item :BA_STRG_CNTNRS.VSSL_MFST_NBR.    */
/* Query foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT L_VC.CNTNR_MRK
            ,L_VC.CNTNR_TYPE_CD
            ,L_VC.ACTL_TARE_WT
            ,L_VC.GOODS_WT
            ,L_VC.CNTNR_RMRKS
            ,L_VC.SHPG_AGNT_NBR
            ,L_CNTT.CNTNR_TYPE
      FROM   VSSL_CNTNRS L_VC
            ,CNTNR_TYPES L_CNTT
      WHERE  (L_VC.MFST_NBR = P_VSSL_MFST_NBR OR
             (L_VC.MFST_NBR IS NULL AND
              P_VSSL_MFST_NBR IS NULL ))
      AND    (L_VC.MFST_DT = P_VSSL_MFST_DT OR
             (L_VC.MFST_DT IS NULL AND
              P_VSSL_MFST_DT IS NULL ))
      AND    (L_VC.CNTNR_SEQ = P_VSSL_CNTNR_SEQ OR
             (L_VC.CNTNR_SEQ IS NULL AND
              P_VSSL_CNTNR_SEQ IS NULL ))
      AND    (L_VC.MFST_TYPE = P_VSSL_MFST_TYPE OR
             (L_VC.MFST_TYPE IS NULL AND
              P_VSSL_MFST_TYPE IS NULL ))
      AND    L_VC.PORT_CD = P_PORT_CD
      AND    L_CNTT.CNTNR_TYPE_CD (+) = L_VC.CNTNR_TYPE_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_VC_CNTNR_MRK
          , P_VC_CNTNR_TYPE_CD
          , P_VC_ACTL_TARE_WT
          , P_VC_GOODS_WT
          , P_VC_CNTNR_RMRKS
          , P_VC_SHPG_AGNT_NBR
          , P_VSSL_CNTNR_TYPE;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGFK$CHK_BA_STRG_CNTNRS_BSC_VC (Procedure, 58 lines)

```plsql
/* CGFK$CHK_BA_STRG_CNTNRS_BSC_VC */
PROCEDURE CGFK$CHK_BA_STRG_CNTNRS_BSC_VC(
   P_VSSL_CNTNR_TYPE  IN OUT VARCHAR2      /* Value in Item :BA_STRG_CNTNRS.VSSL_CNTNR_TYPE.  */
  ,P_VC_SHPG_AGNT_NBR IN OUT NUMBER        /* Value in Item :BA_STRG_CNTNRS.VC_SHPG_AGNT_NBR. */
  ,P_VC_CNTNR_RMRKS   IN OUT VARCHAR2      /* Value in Item :BA_STRG_CNTNRS.VC_CNTNR_RMRKS.   */
  ,P_VC_GOODS_WT      IN OUT NUMBER        /* Value in Item :BA_STRG_CNTNRS.VC_GOODS_WT.      */
  ,P_VC_ACTL_TARE_WT  IN OUT NUMBER        /* Value in Item :BA_STRG_CNTNRS.VC_ACTL_TARE_WT.  */
  ,P_VC_CNTNR_TYPE_CD IN OUT NUMBER        /* Value in Item :BA_STRG_CNTNRS.VC_CNTNR_TYPE_CD. */
  ,P_VC_CNTNR_MRK     IN OUT VARCHAR2      /* Value in Item :BA_STRG_CNTNRS.VC_CNTNR_MRK.     */
  ,P_PORT_CD          IN     NUMBER        /* Value in Item :BA_STRG_CNTNRS.PORT_CD.          */
  ,P_VSSL_MFST_TYPE   IN     NUMBER        /* Value in Item :BA_STRG_CNTNRS.VSSL_MFST_TYPE.   */
  ,P_VSSL_CNTNR_SEQ   IN     NUMBER        /* Value in Item :BA_STRG_CNTNRS.VSSL_CNTNR_SEQ.   */
  ,P_VSSL_MFST_DT     IN     DATE          /* Value in Item :BA_STRG_CNTNRS.VSSL_MFST_DT.     */
  ,P_VSSL_MFST_NBR    IN     NUMBER  ) IS  /* Value in Item :BA_STRG_CNTNRS.VSSL_MFST_NBR.    */
/* Validate foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT L_VC.CNTNR_MRK
            ,L_VC.CNTNR_TYPE_CD
            ,L_VC.ACTL_TARE_WT
            ,L_VC.GOODS_WT
            ,L_VC.CNTNR_RMRKS
            ,L_VC.SHPG_AGNT_NBR
            ,L_CNTT.CNTNR_TYPE
      FROM   VSSL_CNTNRS L_VC
            ,CNTNR_TYPES L_CNTT
      WHERE  (L_VC.MFST_NBR = P_VSSL_MFST_NBR OR
             (L_VC.MFST_NBR IS NULL AND
              P_VSSL_MFST_NBR IS NULL ))
      AND    (L_VC.MFST_DT = P_VSSL_MFST_DT OR
             (L_VC.MFST_DT IS NULL AND
              P_VSSL_MFST_DT IS NULL ))
      AND    (L_VC.CNTNR_SEQ = P_VSSL_CNTNR_SEQ OR
             (L_VC.CNTNR_SEQ IS NULL AND
              P_VSSL_CNTNR_SEQ IS NULL ))
      AND    (L_VC.MFST_TYPE = P_VSSL_MFST_TYPE OR
             (L_VC.MFST_TYPE IS NULL AND
              P_VSSL_MFST_TYPE IS NULL ))
      AND    L_VC.PORT_CD = P_PORT_CD
      AND    L_CNTT.CNTNR_TYPE_CD (+) = L_VC.CNTNR_TYPE_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_VC_CNTNR_MRK
          , P_VC_CNTNR_TYPE_CD
          , P_VC_ACTL_TARE_WT
          , P_VC_GOODS_WT
          , P_VC_CNTNR_RMRKS
          , P_VC_SHPG_AGNT_NBR
          , P_VSSL_CNTNR_TYPE;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGSF$CLR_BA_STRG_CNTNRS_BSC_VC (Procedure, 38 lines)

```plsql
/* CGSF$CLR_BA_STRG_CNTNRS_BSC_VC */
PROCEDURE CGSF$CLR_BA_STRG_CNTNRS_BSC_VC IS
/* This clears all items associated with the given foreign key. */
BEGIN
  IF (:BA_STRG_CNTNRS.VSSL_MFST_NBR IS NOT NULL) THEN
    :BA_STRG_CNTNRS.VSSL_MFST_NBR := NULL;
  END IF;
  IF (:BA_STRG_CNTNRS.VSSL_MFST_DT IS NOT NULL) THEN
    :BA_STRG_CNTNRS.VSSL_MFST_DT := NULL;
  END IF;
  IF (:BA_STRG_CNTNRS.VSSL_CNTNR_SEQ IS NOT NULL) THEN
    :BA_STRG_CNTNRS.VSSL_CNTNR_SEQ := NULL;
  END IF;
  IF (:BA_STRG_CNTNRS.VSSL_MFST_TYPE IS NOT NULL) THEN
    :BA_STRG_CNTNRS.VSSL_MFST_TYPE := NULL;
  END IF;
  IF (:BA_STRG_CNTNRS.VC_CNTNR_MRK IS NOT NULL) THEN
    :BA_STRG_CNTNRS.VC_CNTNR_MRK := NULL;
  END IF;
  IF (:BA_STRG_CNTNRS.VC_CNTNR_TYPE_CD IS NOT NULL) THEN
    :BA_STRG_CNTNRS.VC_CNTNR_TYPE_CD := NULL;
  END IF;
  IF (:BA_STRG_CNTNRS.VC_ACTL_TARE_WT IS NOT NULL) THEN
    :BA_STRG_CNTNRS.VC_ACTL_TARE_WT := NULL;
  END IF;
  IF (:BA_STRG_CNTNRS.VC_GOODS_WT IS NOT NULL) THEN
    :BA_STRG_CNTNRS.VC_GOODS_WT := NULL;
  END IF;
  IF (:BA_STRG_CNTNRS.VC_CNTNR_RMRKS IS NOT NULL) THEN
    :BA_STRG_CNTNRS.VC_CNTNR_RMRKS := NULL;
  END IF;
  IF (:BA_STRG_CNTNRS.VC_SHPG_AGNT_NBR IS NOT NULL) THEN
    :BA_STRG_CNTNRS.VC_SHPG_AGNT_NBR := NULL;
  END IF;
  IF (:BA_STRG_CNTNRS.VSSL_CNTNR_TYPE IS NOT NULL) THEN
    :BA_STRG_CNTNRS.VSSL_CNTNR_TYPE := NULL;
  END IF;
END;
```

### PU CGFK$LKP_BA_STRG_CNTNRS_BSC_VC (Procedure, 57 lines)

```plsql
/* CGFK$LKP_BA_STRG_CNTNRS_BSC_VC */
PROCEDURE CGFK$LKP_BA_STRG_CNTNRS_BSC_VC(
   P_FIELD_LEVEL      IN     BOOLEAN       /* Is the trigger item level?                      */
  ,P_VSSL_CNTNR_TYPE  IN OUT VARCHAR2      /* Value in Item :BA_STRG_CNTNRS.VSSL_CNTNR_TYPE.  */
  ,P_VC_SHPG_AGNT_NBR IN OUT NUMBER        /* Value in Item :BA_STRG_CNTNRS.VC_SHPG_AGNT_NBR. */
  ,P_VC_GOODS_WT      IN OUT NUMBER        /* Value in Item :BA_STRG_CNTNRS.VC_GOODS_WT.      */
  ,P_VC_ACTL_TARE_WT  IN OUT NUMBER        /* Value in Item :BA_STRG_CNTNRS.VC_ACTL_TARE_WT.  */
  ,P_VC_CNTNR_TYPE_CD IN OUT NUMBER        /* Value in Item :BA_STRG_CNTNRS.VC_CNTNR_TYPE_CD. */
  ,P_VC_CNTNR_MRK     IN OUT VARCHAR2      /* Value in Item :BA_STRG_CNTNRS.VC_CNTNR_MRK.     */
  ,P_PORT_CD          IN OUT NUMBER        /* Value in Item :BA_STRG_CNTNRS.PORT_CD.          */
  ,P_VSSL_MFST_TYPE   IN OUT NUMBER        /* Value in Item :BA_STRG_CNTNRS.VSSL_MFST_TYPE.   */
  ,P_VSSL_CNTNR_SEQ   IN OUT NUMBER        /* Value in Item :BA_STRG_CNTNRS.VSSL_CNTNR_SEQ.   */
  ,P_VSSL_MFST_DT     IN OUT DATE          /* Value in Item :BA_STRG_CNTNRS.VSSL_MFST_DT.     */
  ,P_VSSL_MFST_NBR    IN OUT NUMBER  ) IS  /* Value in Item :BA_STRG_CNTNRS.VSSL_MFST_NBR.    */
/* This validates the foreign key via the non-table lookup item(s), and  */
/* selects the foreign key column(s) into the hidden base table item(s). */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT L_VC.MFST_NBR
            ,L_VC.MFST_DT
            ,L_VC.CNTNR_SEQ
            ,L_VC.MFST_TYPE
            ,L_VC.PORT_CD
            ,L_VC.CNTNR_MRK
            ,L_VC.CNTNR_TYPE_CD
            ,L_VC.ACTL_TARE_WT
            ,L_VC.GOODS_WT
            ,L_VC.SHPG_AGNT_NBR
            ,L_CNTT.CNTNR_TYPE
      FROM   VSSL_CNTNRS L_VC
            ,CNTNR_TYPES L_CNTT
      WHERE  (L_VC.CNTNR_RMRKS = :BA_STRG_CNTNRS.VC_CNTNR_RMRKS OR
             (L_VC.CNTNR_RMRKS IS NULL AND
              :BA_STRG_CNTNRS.VC_CNTNR_RMRKS IS NULL ))
      AND    L_CNTT.CNTNR_TYPE_CD = L_VC.CNTNR_TYPE_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_VSSL_MFST_NBR
          , P_VSSL_MFST_DT
          , P_VSSL_CNTNR_SEQ
          , P_VSSL_MFST_TYPE
          , P_PORT_CD
          , P_VC_CNTNR_MRK
          , P_VC_CNTNR_TYPE_CD
          , P_VC_ACTL_TARE_WT
          , P_VC_GOODS_WT
          , P_VC_SHPG_AGNT_NBR
          , P_VSSL_CNTNR_TYPE;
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

### PU CGFK$CHK_BA_STRG_CNTNRS_BSC_CT (Procedure, 22 lines)

```plsql
/* CGFK$CHK_BA_STRG_CNTNRS_BSC_CT */
PROCEDURE CGFK$CHK_BA_STRG_CNTNRS_BSC_CT(
   P_STRD_CNTNR_TYPE_CD IN NUMBER) IS  /* Value in Item :BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD. */
/* Validate foreign key value/query lookup data. */
  CG$DUMMY VARCHAR2(1);
BEGIN
  DECLARE
    CURSOR C IS
      SELECT  '1'
      FROM   CNTNR_TYPES
      WHERE  CNTNR_TYPE_CD = P_STRD_CNTNR_TYPE_CD;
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

### PU CGTE$CHECK_CONSTRAINT_VIO (Function, 69 lines)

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
    ELSIF (constraint_name = 'SRI_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'المسلسل بالطلـب,رقم طلب التخزين,تاريخ ال' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'BSC_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'رقم طلب التخزين,تاريخ الطلب,رمز جمرك الت' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'VBI_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'المسلسل بالبوليصة,مسلسل البوليصة,رمز الم' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'SVC_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'جمرك التسجيل,نوع المانفيست,رقم المانفيست' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'SVCNTNR_UK') THEN
      Des$Form_errors.PUSH('عفوا..سبق تسجيل نفس العلامة المميزة للحاوية على نفس المانفيست', 'E', 'OFG', 0);
    ELSIF (constraint_name = 'GT_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'رمز نوع البضاعة' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'PT_PK') THEN
      Des$Form_errors.PUSH('هل السجل مدخل مسبقاً - أعد إدخال سجل جديد', 'E', 'OFG', 0);
    ELSIF (constraint_name = 'VB_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'مسلسل البوليصة,رمز المنفذ,رقم المانفيست,' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'VB_BL_NBR_UK') THEN
      Des$Form_errors.PUSH('لا يمكن تكرار الرقم الأصلي للبوليصة على نفس المانفيست', 'E', 'OFG', 0);
    ELSIF (constraint_name = 'SVM_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'رمز المنفذ,رقم المانفيست,تاريخ المانفيست' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'VM_UK') THEN
      Des$Form_errors.PUSH('سبق تسجيل مانفيست لنفس الباخرة في نفس اليوم..تأكد من البيانات', 'E', 'OFG', 0);
    ELSIF (constraint_name = 'VM_ARVL_UK') THEN
      Des$Form_errors.PUSH('سبق تسجيل مانفيست لنفس الباخرة في نفس اليوم..تأكد من البيانات', 'E', 'OFG', 0);
    ELSIF (constraint_name = 'BSC_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'رقم طلب التخزين,تاريخ الطلب,رمز جمرك الت' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'SVC_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'جمرك التسجيل,نوع المانفيست,رقم المانفست,' ), 'E', 'OFG', 6);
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

### PU UPDT_BL_STATUS (Procedure, 74 lines)

```plsql
PROCEDURE UPDT_BL_STATUS(ATTCH_FLAG IN BOOLEAN) IS
	NEW_BL_STA   NUMBER;
	NEW_ITEM_STA NUMBER;
	VSSL_BL_ITEM_CNT	 NUMBER;
	BA_STRG_ITEMS_CNT  NUMBER;
BEGIN


	SELECT COUNT(1) INTO VSSL_BL_ITEM_CNT
	FROM VSSL_BL_ITEMS
	WHERE PORT_CD    = :BA_STRG_REQ_ITEMS.PORT_CD
	AND MFST_TYPE    = :BA_STRG_REQ_ITEMS.MFST_TYPE
	AND MFST_NBR     = :BA_STRG_REQ_ITEMS.MFST_NBR2
	AND MFST_DT      = :BA_STRG_REQ_ITEMS.MFST_DT2
	AND BL_SEQ       = :BA_STRG_REQ_ITEMS.BL_SEQ2
	AND STRG_LOC_CD IN (1,3)
	;

	SELECT COUNT(1) INTO BA_STRG_ITEMS_CNT
	FROM  BA_STRG_REQ_ITEMS
	WHERE PORT_CD  	 = :BA_STRG_REQS.PORT_CD
	AND   STRG_REQ_NBR = :BA_STRG_REQS.STRG_REQ_NBR
	AND   STRG_REQ_DT  = :BA_STRG_REQS.STRG_REQ_DT
	AND   MFST_NBR  	 = :BA_STRG_REQ_ITEMS.MFST_NBR2
	AND   MFST_DT   	 = :BA_STRG_REQ_ITEMS.MFST_DT2
	AND   BL_SEQ       = :BA_STRG_REQ_ITEMS.BL_SEQ2
	;

	IF ATTCH_FLAG THEN
		IF VSSL_BL_ITEM_CNT = BA_STRG_ITEMS_CNT THEN
			NEW_BL_STA   := 7;
		ELSE
			NEW_BL_STA   := 1;
		END IF;
		NEW_ITEM_STA := 4;
	ELSE
		NEW_BL_STA   := 1;
		NEW_ITEM_STA := 1;
	END IF;

	UPDATE VSSL_BLS
	SET BL_STA_CD = NEW_BL_STA
	WHERE PORT_CD = :BA_STRG_REQS.PORT_CD
	AND MFST_TYPE = :BA_STRG_REQ_ITEMS.MFST_TYPE
	AND MFST_NBR  = :BA_STRG_REQ_ITEMS.MFST_NBR2
	AND MFST_DT   = :BA_STRG_REQ_ITEMS.MFST_DT2
	AND BL_SEQ    = :BA_STRG_REQ_ITEMS.BL_SEQ2;

IF :GOODS_ORIGIN_CD = 2 THEN
	UPDATE VSSL_BL_ITEMS
	SET QTY_BALC=0,WT_BALC=0,ITEM_STA_CD=NEW_ITEM_STA
	WHERE PORT_CD = :BA_STRG_REQS.PORT_CD
	AND MFST_TYPE = :BA_STRG_REQ_ITEMS.MFST_TYPE
	AND MFST_NBR  = :BA_STRG_REQ_ITEMS.MFST_NBR2
	AND MFST_DT   = :BA_STRG_REQ_ITEMS.MFST_DT2
	AND BL_SEQ    = :BA_STRG_REQ_ITEMS.BL_SEQ2
	AND ITEM_SEQ  = :BA_STRG_REQ_ITEMS.BL_ITEM_SEQ
	;
ELSE
	UPDATE VSSL_BL_ITEMS
	SET QTY_BALC=0,WT_BALC=0,ITEM_STA_CD=NEW_ITEM_STA
	WHERE PORT_CD = :BA_STRG_REQS.PORT_CD
	AND MFST_TYPE = :BA_STRG_REQ_ITEMS.MFST_TYPE
	AND MFST_NBR  = :BA_STRG_REQ_ITEMS.MFST_NBR2
	AND MFST_DT   = :BA_STRG_REQ_ITEMS.MFST_DT2
	AND BL_SEQ    = :BA_STRG_REQ_ITEMS.BL_SEQ2
	;
END IF;

EXCEPTION
	WHEN NO_DATA_FOUND THEN
		NULL;

END;
```

### PU SHOW_NEW_CNTNR_LOV (Function, 49 lines)

```plsql
FUNCTION SHOW_NEW_CNTNR_LOV RETURN NUMBER IS

	pl_id   ParamList;
	RES     NUMBER := NULL;
BEGIN
	pl_id := Get_Parameter_List('LOV_BA_STRG_CNTNRS');
	IF Id_Null(pl_id) THEN
	     pl_id := Create_Parameter_List('LOV_BA_STRG_CNTNRS');
	     IF Id_Null(pl_id) THEN
			Str.Dispalert('Error creating parameter list LOV_BA_STRG_CNTNRS', 'SYSTEM_ERROR');
			RETURN NULL;
--	      	RAISE FORM_TRIGGER_FAILURE;
	     END IF;

		Add_Parameter(pl_id, 'WINDOW_TITLE ', TEXT_PARAMETER,'قائمة حاويات طلبات التخزين فى منطقة الايداع');
		Add_Parameter(pl_id, 'WINDOW_WIDTH ', TEXT_PARAMETER, 7.5);
		Add_Parameter(pl_id, 'WINDOW_X_POS', TEXT_PARAMETER, 0.4);
		Add_Parameter(pl_id, 'WINDOW_Y_POS', TEXT_PARAMETER, 1);
	      Add_Parameter(pl_id, 'ROW_COUNT', TEXT_PARAMETER, 10);

		Add_Parameter(pl_id, 'P_PORT_CD', TEXT_PARAMETER,:BA_STRG_REQS.PORT_CD);
	      Add_Parameter(pl_id, 'P_REQ_NBR', TEXT_PARAMETER,:BA_STRG_REQS.STRG_REQ_NBR);
	      Add_Parameter(pl_id, 'P_REQ_DT', TEXT_PARAMETER,:BA_STRG_REQS.STRG_REQ_DT);
		Add_Parameter(pl_id, 'P_CNTNR_STA', TEXT_PARAMETER,3);

	      CALL_FORM('LOV_BA_STRG_CNTNRS.fmx',
         	     no_hide,
                 no_replace,
                 no_query_only,
                 pl_id);

	     IF  :GLOBAL.STRD_CNTNR_SEQ IS NOT NULL THEN
/*
		      :BA_STRG_REQ_ITEMS.NEW_STRD_CNTNR_SEQ := :GLOBAL.STRD_CNTNR_SEQ;
		      :BA_STRG_REQ_ITEMS.L_BSC_CNTNR_MRK := :GLOBAL.STRD_CNTNR_MRK;
            	:GLOBAL.STRD_CNTNR_SEQ := NULL;
			:GLOBAL.STRD_CNTNR_MRK := NULL;
*/
			RES := :GLOBAL.STRD_CNTNR_SEQ;
	     END IF;

	ELSE
		Str.DispAlert('Parameter list '||'LOV_BA_STRG_CNTNRS'||' already EXISTS!','INFORMATION');
		RETURN NULL;
--	      RAISE FORM_TRIGGER_FAILURE;
	END IF;
	Destroy_Parameter_List(pl_id);
	RETURN RES;
 END;
```

### PU SET_BLOCK_ITEMS (Procedure, 36 lines)

```plsql
PROCEDURE SET_BLOCK_ITEMS(cur_blk VARCHAR2,PROP NUMBER,ENABLE_VALUE BOOLEAN) IS
	-- SET THE PROPERTY PROP TO THE VALUE IN PARAMETER TO ALL VISIABLE ITEMS IN BLOCK
	ITM_CANVAS	   VARCHAR2(80);
	CURR_ITM       VARCHAR2(80);
	NAV_ITMS       VARCHAR2(80);
BEGIN
	CURR_ITM    := Get_Block_Property(cur_blk , FIRST_ITEM);
	IF CURR_ITM IS NULL THEN
		RETURN;
	ELSE
	   ITM_CANVAS := Get_Item_Property(cur_blk || '.' || CURR_ITM,ITEM_CANVAS);
	   NAV_ITMS   := Get_Item_Property(cur_blk || '.' || CURR_ITM,NAVIGABLE);
	   IF ITM_CANVAS IS NOT NULL AND NAV_ITMS = 'TRUE' THEN
		IF ENABLE_VALUE THEN
			Set_Item_Property(cur_blk || '.' || CURR_ITM,PROP,PROPERTY_TRUE);
		ELSE
			Set_Item_Property(cur_blk || '.' || CURR_ITM,PROP,PROPERTY_FALSE);
		END IF;
	   END IF;
	END IF;

	WHILE CURR_ITM IS NOT NULL LOOP
		CURR_ITM    := Get_Item_Property(cur_blk || '.' || CURR_ITM,NEXTITEM);
		IF CURR_ITM IS NOT NULL THEN
		   ITM_CANVAS := Get_Item_Property(cur_blk || '.' || CURR_ITM,ITEM_CANVAS);
               NAV_ITMS   := Get_Item_Property(cur_blk || '.' || CURR_ITM,NAVIGABLE);
		   IF ITM_CANVAS IS NOT NULL AND NAV_ITMS = 'TRUE'  THEN
			IF ENABLE_VALUE THEN
				Set_Item_Property(cur_blk || '.' || CURR_ITM,PROP,PROPERTY_TRUE);
			ELSE
				Set_Item_Property(cur_blk || '.' || CURR_ITM,PROP,PROPERTY_FALSE);
			END IF;
		   END IF;
		END IF;
	END LOOP;
END;
```

### PU MOVE_ALL_CNTNR_ITEMS (Procedure, 62 lines)

```plsql
PROCEDURE MOVE_ALL_CNTNR_ITEMS IS

	V_CNTNR_SEQ      NUMBER;
	V_ITEMS_WT       NUMBER;
	V_CNTNR_ITEMS_WT NUMBER;
	V_CNTNR_GD_WT    NUMBER;
	V_CURR_LVL       NUMBER;
BEGIN
	V_CNTNR_SEQ := SHOW_BA_CNTNR_LOV;
	IF V_CNTNR_SEQ > 0 THEN
		SELECT NVL(SUM(ACTL_WGT),0)
		INTO   V_ITEMS_WT
		FROM   BA_STRG_REQ_ITEMS
		WHERE  PORT_CD 	    = :BA_STRG_REQS.PORT_CD
		AND	 STRG_REQ_NBR   = :BA_STRG_REQS.STRG_REQ_NBR
		AND    STRG_REQ_DT    = :BA_STRG_REQS.STRG_REQ_DT
		AND	 STRD_CNTNR_SEQ = :BA_STRG_CNTNRS.STRD_CNTNR_SEQ
		AND    NEW_STRD_CNTNR_SEQ IS NULL;

		SELECT NVL(SUM(ACTL_WGT),0)
		INTO   V_CNTNR_ITEMS_WT
		FROM   BA_STRG_REQ_ITEMS
		WHERE  PORT_CD 	    = :BA_STRG_REQS.PORT_CD
		AND	 STRG_REQ_NBR   = :BA_STRG_REQS.STRG_REQ_NBR
		AND    STRG_REQ_DT    = :BA_STRG_REQS.STRG_REQ_DT
		AND	 STRD_CNTNR_SEQ = V_CNTNR_SEQ;

		SELECT  NVL(GDS_WGT,0)
		INTO	  V_CNTNR_GD_WT
		FROM	  BA_STRG_CNTNRS
		WHERE   PORT_CD 	     = :BA_STRG_REQS.PORT_CD
		AND	  STRG_REQ_NBR   = :BA_STRG_REQS.STRG_REQ_NBR
		AND     STRG_REQ_DT    = :BA_STRG_REQS.STRG_REQ_DT
		AND	  STRD_CNTNR_SEQ = V_CNTNR_SEQ;

		IF V_CNTNR_GD_WT >= V_ITEMS_WT + V_CNTNR_ITEMS_WT THEN
			UPDATE BA_STRG_REQ_ITEMS
			SET NEW_STRD_CNTNR_SEQ = V_CNTNR_SEQ,STRD_ITEM_STA = 3
			WHERE  PORT_CD 	    = :BA_STRG_REQS.PORT_CD
			AND	 STRG_REQ_NBR   = :BA_STRG_REQS.STRG_REQ_NBR
			AND    STRG_REQ_DT    = :BA_STRG_REQS.STRG_REQ_DT
			AND	 STRD_CNTNR_SEQ = :BA_STRG_CNTNRS.STRD_CNTNR_SEQ
			AND    NEW_STRD_CNTNR_SEQ  IS NULL;
			V_CURR_LVL := :SYSTEM.MESSAGE_LEVEL;
			:SYSTEM.MESSAGE_LEVEL := 25;
			COMMIT;
			SYNCHRONIZE;
			:SYSTEM.MESSAGE_LEVEL := V_CURR_LVL;
			--STR.DISPALERT('تم تحويل أصناف الحاوية الى الحاوية البديلة','INFORMATION');
			STR.DISPARBMSG(18,77,'INFORMATION');
		ELSE
			--STR.DISPALERT('وزن الأصناف أكبر من وزن أصناف الحاوية البديلة','ERROR');
			STR.DISPARBMSG(18,78,'ERROR');
			RAISE FORM_TRIGGER_FAILURE;
		END IF;
	END IF;

EXCEPTION
	WHEN NO_DATA_FOUND THEN
		RAISE FORM_TRIGGER_FAILURE;

END;
```

### PU INIT_FORM (Procedure, 20 lines)

```plsql
PROCEDURE INIT_FORM IS
BEGIN

	SET_ITEM_PROPERTY('BA_STRG_CNTNRS.STRD_CNT_LOV_BUT',NAVIGABLE,PROPERTY_FALSE);
	SET_ITEM_PROPERTY('BA_STRG_REQ_ITEMS.STRD_ITEM_LOV_BUT',NAVIGABLE,PROPERTY_FALSE);

	INTRFACE.MAKE_FIELD_ENTRABLE('BA_STRG_REQS.PORT_CD',FALSE);
	INTRFACE.MAKE_FIELD_ENTRABLE('BA_STRG_REQS.REQ_STA_CD',FALSE);
	INTRFACE.MAKE_FIELD_ENTRABLE('BA_STRG_REQ_ITEMS.MFST_DT2',FALSE);
	:GLOBAL.Execute_Query_Now := 0;
	:GLOBAL.STRG_REQ_NBR := NULL;
	:GLOBAL.STRG_REQ_DT := NULL;
	:GLOBAL.PORT_CD := NULL;
	:GLOBAL.STRD_CNTNR_SEQ := NULL;
	:GLOBAL.STRD_ITEM_SEQ  := NULL;
	:GLOBAL.CNTNR_INS := 0;
	:GLOBAL.CNTNR_DEL := 0;
	:GLOBAL.CHANGE_CNTNR := 0;
	:GLOBAL.ATT_BL := 0;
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

### PU GET_NEXT_CNTNR_SEQ (Function, 17 lines)

```plsql
FUNCTION GET_NEXT_CNTNR_SEQ RETURN NUMBER IS
	LAST_SEQ NUMBER := 0;
BEGIN

	SELECT NVL(MAX(STRD_CNTNR_SEQ),0)
	INTO LAST_SEQ
	FROM BA_STRG_CNTNRS
	WHERE	PORT_CD=:BA_STRG_REQS.PORT_CD
	AND STRG_REQ_NBR=:BA_STRG_REQS.STRG_REQ_NBR
	AND STRG_REQ_DT=:BA_STRG_REQS.STRG_REQ_DT;

RETURN LAST_SEQ + 1;

EXCEPTION
	WHEN NO_DATA_FOUND THEN
	 RETURN 1;
END;
```

### PU EXEC_FUNS (Procedure, 96 lines)

```plsql
PROCEDURE exec_funs(f_code IN VARCHAR2) IS
	V_ITEMS_WT NUMBER;
	V_NEW_CNTNR NUMBER;
	V_CURR_LVL       NUMBER;
	SUM_ITEM_WGT NUMBER;
	CNTNR_GDS_WGT NUMBER;
	TEMP_VAR NUMBER;
BEGIN
 	IF F_CODE = 'CNTNR_UNPACK' THEN
	   IF :BA_STRG_CNTNRS.STRD_CNTNR_STA = 1 AND :BA_STRG_REQS.REQ_STA_CD NOT IN (4,6) THEN
		--IF STR.DISPALERT('سوف يتم تحويل الحاوية الى صنف بالطلب كحاوية فارغة و فصل جميع أصناف الحاوية','CONFIRM') = ALERT_BUTTON1 THEN
		--IF STR.DISPARBMSG(18,196,'CONFIRM') = ALERT_BUTTON1 THEN
		SELECT COUNT(1) INTO TEMP_VAR FROM DUAL WHERE EXISTS(
		SELECT 1 FROM BA_STRG_REQ_ITEMS
		WHERE PORT_CD = :BA_STRG_CNTNRS.PORT_CD
		AND STRG_REQ_NBR = :BA_STRG_CNTNRS.STRG_REQ_NBR
		AND STRG_REQ_DT = :BA_STRG_CNTNRS.STRG_REQ_DT
		AND STRD_CNTNR_SEQ = :BA_STRG_CNTNRS.STRD_CNTNR_SEQ
		AND PKGS_WGT_BALC < ACTL_WGT);
		IF TEMP_VAR > 0 THEN
			--MESSAGE('يوجد أصناف تخزين مربوطة على البوليصة تم إخراج أو إعادة تغليف أجزاء منها');
			--MESSAGE('يوجد أصناف تخزين مربوطة على البوليصة تم إخراج أو إعادة تغليف أجزاء منها');
			STR.DISPARBMSG(18,197,'ERROR');
			RAISE FORM_TRIGGER_FAILURE;
		END IF;
		IF STR.DISPARBMSG(18,72,'CONFIRM') = ALERT_BUTTON1 THEN
			CNTNR_UNPACK;
		END IF;
	   ELSE

		--STR.DISPALERT('حالة الحاوية غير صحيحة أو الطلب مقبول و منتهى','ERROR');
		STR.DISPARBMSG(18,73,'ERROR');
		RAISE FORM_TRIGGER_FAILURE;
	   END IF;
	 ELSIF F_CODE = 'ADD_NEW_CNTNR' THEN
		:GLOBAL.CNTNR_INS := 1;
--		GO_BLOCK('BA_STRG_CNTNRS');


	 ELSIF  F_CODE  = 'MV_ALL_ITEMS_TO_NEW_CNTNR' THEN
		MOVE_ALL_CNTNR_ITEMS ;
	 ELSIF F_CODE = 'MV_ITEM_TO_NEW_CNTNR' THEN
	   IF (:BA_STRG_REQ_ITEMS.STRD_CNTNR_SEQ IS NULL OR :BA_STRG_REQ_ITEMS.STRD_ITEM_STA = 2) AND :BA_STRG_REQS.REQ_STA_CD NOT IN (4,6) AND :BA_STRG_REQ_ITEMS.PKGS_WGT_BALC = :BA_STRG_REQ_ITEMS.ACTL_WGT THEN
		--IF STR.DISPALERT('هل تريد نقل الصنف الى حاوية جديدة','CONFIRM') = ALERT_BUTTON1 THEN
		IF STR.DISPARBMSG(18,74,'CONFIRM') = ALERT_BUTTON1 THEN
			:GLOBAL.CHANGE_CNTNR := :BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ;
			V_NEW_CNTNR := SHOW_NEW_CNTNR_LOV;
			IF   V_NEW_CNTNR   IS   NOT    NULL    THEN
				SELECT  GDS_WGT
				INTO	  CNTNR_GDS_WGT
				FROM	  BA_STRG_CNTNRS
				WHERE   PORT_CD 	     = :BA_STRG_REQS.PORT_CD
				AND	  STRG_REQ_NBR   = :BA_STRG_REQS.STRG_REQ_NBR
				AND     STRG_REQ_DT    = :BA_STRG_REQS.STRG_REQ_DT
				AND	  STRD_CNTNR_SEQ = V_NEW_CNTNR;
				SELECT SUM(ACTL_WGT) INTO SUM_ITEM_WGT FROM BA_STRG_REQ_ITEMS
				WHERE   PORT_CD 	     = :BA_STRG_REQS.PORT_CD
				AND	  STRG_REQ_NBR   = :BA_STRG_REQS.STRG_REQ_NBR
				AND     STRG_REQ_DT    = :BA_STRG_REQS.STRG_REQ_DT
				AND	  NEW_STRD_CNTNR_SEQ = V_NEW_CNTNR;
				IF SUM_ITEM_WGT + :BA_STRG_REQ_ITEMS.VBI_ACTL_WGT > CNTNR_GDS_WGT THEN
					--MESSAGE('وزن البضائع للحاوية البديلة يجب ألا يقل عن مجموع أوزان أصناف الحاوية البديلة');
					--MESSAGE('وزن البضائع للحاوية البديلة يجب ألا يقل عن مجموع أوزان أصناف الحاوية البديلة');
					STR.DISPARBMSG(18,198,'ERROR');
					RAISE FORM_TRIGGER_FAILURE;
				END IF;
--				:BA_STRG_REQ_ITEMS.STRD_ITEM_STA := 3;
--				:BA_STRG_REQ_ITEMS.NEW_STRD_CNTNR_SEQ := V_NEW_CNTNR;

				UPDATE BA_STRG_REQ_ITEMS
				SET STRD_ITEM_STA = 3 , NEW_STRD_CNTNR_SEQ = V_NEW_CNTNR
				WHERE  PORT_CD 	    = :BA_STRG_REQS.PORT_CD
				AND	 STRG_REQ_NBR   = :BA_STRG_REQS.STRG_REQ_NBR
				AND    STRG_REQ_DT    = :BA_STRG_REQS.STRG_REQ_DT
				AND	 STRD_ITEM_SEQ  = :BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ;
				V_CURR_LVL := :SYSTEM.MESSAGE_LEVEL;
				:SYSTEM.MESSAGE_LEVEL := 25;
				COMMIT;
				GO_BLOCK('BA_STRG_REQ_ITEMS');
				:GLOBAL.STRD_ITEM_SEQ := :BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ;
				CLEAR_BLOCK(NO_VALIDATE);
				EXECUTE_QUERY(NO_VALIDATE);
				:SYSTEM.MESSAGE_LEVEL := V_CURR_LVL;
			END IF;

			--GO_ITEM('BA_STRG_REQ_ITEMS.NEW_STRD_CNTNR_SEQ');
		END IF;

	   ELSE
			--STR.DISPALERT('حالة الصنف غير صحيحة أو الطلب مقبول و منتهى','ERROR');
			STR.DISPARBMSG(18,76,'ERROR');
			RAISE FORM_TRIGGER_FAILURE;
	   END IF;

	END IF;
END;
```

### PU DISP_BL_DATA (Procedure, 85 lines)

```plsql
PROCEDURE DISP_BL_DATA IS
BEGIN

	SELECT BL_NBR,BL_TOT_KG_WGT,BL_TOT_ITEMS
	INTO :BA_STRG_REQ_ITEMS.BL_NBR,:BA_STRG_REQ_ITEMS.BL_TOT_KG_WGT,
		:BA_STRG_REQ_ITEMS.BL_TOT_ITEMS
	FROM VSSL_BLS
	WHERE PORT_CD = :BA_STRG_REQS.PORT_CD
	AND MFST_TYPE = :BA_STRG_REQ_ITEMS.MFST_TYPE
	AND MFST_NBR  = :BA_STRG_REQ_ITEMS.MFST_NBR2
	AND MFST_DT   = :BA_STRG_REQ_ITEMS.MFST_DT2
	AND BL_SEQ    = :BA_STRG_REQ_ITEMS.BL_SEQ2;

----------------------------------------------------------
/*
IF :GOODS_ORIGIN_CD = 2 THEN
	SELECT VBI.ITEM_SEQ,VBI.ITEM_GDS_DESC,VBI.CNTNR_SEQ,VBI.GDS_TYPE_CD,
		VBI.ITEM_MARK,VBI.ACTL_QTY,VBI.ACTL_WGT,VBI.PKG_TYPE_CD
	INTO :BA_STRG_REQ_ITEMS.BL_ITEM_SEQ,:BA_STRG_REQ_ITEMS.ITEM_GDS_DESC,:BA_STRG_REQ_ITEMS.VBI_CNTNR_SEQ,:BA_STRG_REQ_ITEMS.VBI_GDS_TYPE_CD,
		:BA_STRG_REQ_ITEMS.ITEM_MARK,:BA_STRG_REQ_ITEMS.VBI_ACTL_QTY,:BA_STRG_REQ_ITEMS.VBI_ACTL_WGT,:BA_STRG_REQ_ITEMS.VBI_PKG_TYPE_CD
	FROM VSSL_BL_ITEMS VBI
	WHERE VBI.PORT_CD = :BA_STRG_REQS.PORT_CD
	AND VBI.MFST_TYPE = :BA_STRG_REQ_ITEMS.MFST_TYPE
	AND VBI.MFST_NBR  = :BA_STRG_REQ_ITEMS.MFST_NBR2
	AND VBI.MFST_DT   = :BA_STRG_REQ_ITEMS.MFST_DT2
	AND VBI.BL_SEQ    = :BA_STRG_REQ_ITEMS.BL_SEQ2
	AND VBI.ITEM_SEQ  = :BA_STRG_REQ_ITEMS.BL_ITEM_SEQ
	;
ELSE
*/
	SELECT VBI.ITEM_SEQ,VBI.ITEM_GDS_DESC,VBI.CNTNR_SEQ,VBI.GDS_TYPE_CD,
		VBI.ITEM_MARK,VBI.ACTL_QTY,VBI.ACTL_WGT,VBI.PKG_TYPE_CD
	INTO :BA_STRG_REQ_ITEMS.BL_ITEM_SEQ,:BA_STRG_REQ_ITEMS.ITEM_GDS_DESC,:BA_STRG_REQ_ITEMS.VBI_CNTNR_SEQ,:BA_STRG_REQ_ITEMS.VBI_GDS_TYPE_CD,
		:BA_STRG_REQ_ITEMS.ITEM_MARK,:BA_STRG_REQ_ITEMS.VBI_ACTL_QTY,:BA_STRG_REQ_ITEMS.VBI_ACTL_WGT,:BA_STRG_REQ_ITEMS.VBI_PKG_TYPE_CD
	FROM VSSL_BL_ITEMS VBI
	WHERE VBI.PORT_CD = :BA_STRG_REQS.PORT_CD
	AND VBI.MFST_TYPE = :BA_STRG_REQ_ITEMS.MFST_TYPE
	AND VBI.MFST_NBR  = :BA_STRG_REQ_ITEMS.MFST_NBR2
	AND VBI.MFST_DT   = :BA_STRG_REQ_ITEMS.MFST_DT2
	AND VBI.BL_SEQ    = :BA_STRG_REQ_ITEMS.BL_SEQ2
	AND ROWNUM        = 1
	;
--END IF;

	IF :BA_STRG_REQ_ITEMS.VBI_GDS_TYPE_CD IS NOT NULL THEN
		SELECT GDS_TYPE_DESC
		INTO :BA_STRG_REQ_ITEMS.VSSL_GDS_TYPE_DESC
		FROM SEA_GOODS_TYPES
		WHERE GDS_TYPE_CD=:BA_STRG_REQ_ITEMS.VBI_GDS_TYPE_CD;
	END IF;


	IF :BA_STRG_REQ_ITEMS.VBI_PKG_TYPE_CD IS  NOT  NULL THEN
		SELECT PKG_TYPE_DESC
		INTO :BA_STRG_REQ_ITEMS.VSSL_PKG_TYPE_DESC
		FROM PKG_TYPES
		WHERE  PKG_TYPE_CD=:BA_STRG_REQ_ITEMS.VBI_PKG_TYPE_CD;
	END  IF;
-----------------------------------------------------------------
/*
	IF :BA_STRG_REQ_ITEMS.VBI_CNTNR_SEQ IS NOT NULL THEN
		INTRFACE.Make_Block_Full_Operation('BA_STRG_CNTNRS', TRUE, FALSE, FALSE);
		SELECT VC.CNTNR_MRK,VC.CNTNR_TYPE_CD,CNTT.CNTNR_TYPE,GOODS_WT,ACTL_TARE_WT
		INTO :BA_STRG_CNTNRS.STRD_CNTNR_MRK,:BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD,:BA_STRG_CNTNRS.VSSL_CNTNR_TYPE,
		     :BA_STRG_CNTNRS.STRD_CNTNR_GDS_WGT,:BA_STRG_CNTNRS.STRD_CNTNR_TARE_WGT
		FROM  VSSL_CNTNRS VC,CNTNR_TYPES CNTT
		WHERE VC.PORT_CD = :BA_STRG_REQS.PORT_CD
		AND VC.MFST_TYPE = :BA_STRG_REQ_ITEMS.MFST_TYPE
		AND VC.MFST_NBR  = :BA_STRG_REQ_ITEMS.MFST_NBR2
		AND VC.MFST_DT   = :BA_STRG_REQ_ITEMS.MFST_DT2
		AND VC.CNTNR_SEQ = :BA_STRG_REQ_ITEMS.VBI_CNTNR_SEQ
		AND CNTT.CNTNR_TYPE_CD = VC.CNTNR_TYPE_CD;

		:BA_STRG_REQ_ITEMS.CNTNR_MRK := :BA_STRG_CNTNRS.STRD_CNTNR_MRK;
		:BA_STRG_CNTNRS.VSSL_MFST_NBR := :BA_STRG_REQ_ITEMS.MFST_NBR2;
		:BA_STRG_CNTNRS.VSSL_MFST_DT := :BA_STRG_REQ_ITEMS.MFST_DT2;
		:BA_STRG_CNTNRS.VSSL_CNTNR_SEQ := :BA_STRG_REQ_ITEMS.VBI_CNTNR_SEQ;
	END IF;
*/
EXCEPTION
	WHEN NO_DATA_FOUND THEN
	--  STR.DISPALERT('لا يمكن عرض بيانات البوليصة','ERROR');
	STR.DISPARBMSG(18,240,'ERROR');
	RAISE FORM_TRIGGER_FAILURE;
END;
```

### PU DETACH_BL_ITEMS (Procedure, 79 lines)

```plsql
PROCEDURE DETACH_BL_ITEMS(V_BL_ITEM_SEQ NUMBER DEFAULT NULL)  IS
	V_CNTNR_CNT NUMBER;
	actv_ret BOOLEAN;
	PKEY     VARCHAR2(100);
	CNTNR_REC BA_STRG_CNTNRS%ROWTYPE;
	CURSOR C_CNTNR IS
		SELECT *
		FROM BA_STRG_CNTNRS
		WHERE PORT_CD      = :BA_STRG_REQS.PORT_CD
		AND   STRG_REQ_NBR = :BA_STRG_REQS.STRG_REQ_NBR
		AND   STRG_REQ_DT  = :BA_STRG_REQS.STRG_REQ_DT
		AND   MFST_TYPE    = :BA_STRG_REQ_ITEMS.MFST_TYPE
		AND   MFST_NBR     = :BA_STRG_REQ_ITEMS.MFST_NBR2
		AND   MFST_DT      = :BA_STRG_REQ_ITEMS.MFST_DT2
		AND   STRD_CNTNR_SEQ IN(SELECT STRD_CNTNR_SEQ
					    FROM   BA_STRG_REQ_ITEMS
				    	    WHERE  PORT_CD   = :BA_STRG_REQS.PORT_CD
					    AND    STRG_REQ_NBR = :BA_STRG_REQS.STRG_REQ_NBR
					    AND    STRG_REQ_DT = :BA_STRG_REQS.STRG_REQ_DT
					    AND    MFST_NBR  = :BA_STRG_REQ_ITEMS.MFST_NBR2
                                  AND    MFST_DT   = :BA_STRG_REQ_ITEMS.MFST_DT2
					    AND    BL_SEQ    = :GLOBAL.BL_SEQ
					    AND    BL_ITEM_SEQ = NVL(V_BL_ITEM_SEQ,BL_ITEM_SEQ)
			        	    );

BEGIN
	:GLOBAL.CNTNR_DEL := 1;
	:GLOBAL.ATT_BL := 1;
	OPEN C_CNTNR;
	DELETE BA_STRG_REQ_ITEMS
	WHERE PORT_CD = :BA_STRG_REQS.PORT_CD
	AND   STRG_REQ_NBR = :BA_STRG_REQS.STRG_REQ_NBR
	AND   STRG_REQ_DT  = :BA_STRG_REQS.STRG_REQ_DT
	AND   MFST_TYPE = :BA_STRG_REQ_ITEMS.MFST_TYPE
	AND   MFST_NBR  = :BA_STRG_REQ_ITEMS.MFST_NBR2
	AND   MFST_DT   = :BA_STRG_REQ_ITEMS.MFST_DT2
	AND   BL_SEQ    = :GLOBAL.BL_SEQ
	AND   BL_ITEM_SEQ = NVL(V_BL_ITEM_SEQ,BL_ITEM_SEQ)
	;


--	OPEN C_CNTNR;
	FETCH C_CNTNR INTO CNTNR_REC;

	WHILE C_CNTNR%FOUND LOOP
		SELECT COUNT(STRD_CNTNR_SEQ)
		INTO V_CNTNR_CNT
		FROM  BA_STRG_REQ_ITEMS
	 	WHERE PORT_CD   = :BA_STRG_REQS.PORT_CD
		AND   STRG_REQ_NBR = :BA_STRG_REQS.STRG_REQ_NBR
		AND   STRG_REQ_DT  = :BA_STRG_REQS.STRG_REQ_DT
		AND   MFST_NBR  = :BA_STRG_REQ_ITEMS.MFST_NBR2
		AND   MFST_DT   = :BA_STRG_REQ_ITEMS.MFST_DT2
		AND   BL_SEQ    <> :GLOBAL.BL_SEQ
		AND   STRD_CNTNR_SEQ = CNTNR_REC.STRD_CNTNR_SEQ;

		IF V_CNTNR_CNT < 1 THEN
			DELETE BA_STRG_CNTNRS
			WHERE PORT_CD = :BA_STRG_REQS.PORT_CD
			AND   STRG_REQ_NBR = :BA_STRG_REQS.STRG_REQ_NBR
			AND   STRG_REQ_DT  = :BA_STRG_REQS.STRG_REQ_DT
			AND   MFST_TYPE = :BA_STRG_REQ_ITEMS.MFST_TYPE
			AND   MFST_NBR  = :BA_STRG_REQ_ITEMS.MFST_NBR2
			AND   MFST_DT   = :BA_STRG_REQ_ITEMS.MFST_DT2
			AND   STRD_CNTNR_SEQ = CNTNR_REC.STRD_CNTNR_SEQ;

		END IF;
		FETCH C_CNTNR INTO CNTNR_REC;
	END LOOP;

	UPDT_BL_STATUS(FALSE);
	SYNCHRONIZE;
	PKEY := :BA_STRG_REQS.PORT_CD || '!' || 1 || '!' || :BA_STRG_REQ_ITEMS.MFST_NBR2 || '!' || :BA_STRG_REQ_ITEMS.MFST_DT2 || '!' || :GLOBAL.BL_SEQ;
	actv_ret := activity.ADD_ACTIVITY(18, 4,12, PKEY);
	IF  actv_ret = FALSE THEN
      	RAISE form_trigger_failure;
	END IF;
	:GLOBAL.CNTNR_DEL := 0;
END;
```

### PU CNTNR_UNPACK (Procedure, 50 lines)

```plsql
PROCEDURE CNTNR_UNPACK IS
	ITEM_SEQ  NUMBER;
	V_CURR_LVL       NUMBER;
BEGIN
	V_CURR_LVL := :SYSTEM.MESSAGE_LEVEL;
	:SYSTEM.MESSAGE_LEVEL := 25;
	--------------------------------------------------------
	-- UPDATE ALL ITEMS STATUS OF THE CNTNR
	--------------------------------------------------------
	UPDATE BA_STRG_REQ_ITEMS
	SET    STRD_ITEM_STA  = 2
	WHERE  PORT_CD 	    = :BA_STRG_REQS.PORT_CD
	AND	 STRG_REQ_NBR   = :BA_STRG_REQS.STRG_REQ_NBR
	AND    STRG_REQ_DT    = :BA_STRG_REQS.STRG_REQ_DT
	AND	 STRD_CNTNR_SEQ = :BA_STRG_CNTNRS.STRD_CNTNR_SEQ;

	--------------------------------------------------------
	-- UPDATE CNTNR STATUS
	--------------------------------------------------------
	INTRFACE.Make_Block_Full_Operation('BA_STRG_CNTNRS', FALSE, TRUE, FALSE);
	:BA_STRG_CNTNRS.STRD_CNTNR_STA := 2;
	UPDATE  BA_STRG_CNTNRS
	SET	  STRD_CNTNR_STA = 2
	WHERE   PORT_CD 	     = :BA_STRG_REQS.PORT_CD
	AND	  STRG_REQ_NBR   = :BA_STRG_REQS.STRG_REQ_NBR
	AND     STRG_REQ_DT    = :BA_STRG_REQS.STRG_REQ_DT
	AND	  STRD_CNTNR_SEQ = :BA_STRG_CNTNRS.STRD_CNTNR_SEQ;

	--------------------------------------------------------
	-- ADD NEW ITEM FOR EMPTY CNTNR
	--------------------------------------------------------
	ITEM_SEQ := GET_NEXT_ITEM_SEQ ;
	INSERT INTO BA_STRG_REQ_ITEMS
			(PORT_CD              ,STRG_REQ_NBR              ,STRG_REQ_DT              ,STRD_ITEM_SEQ,
			 STRD_CNTNR_SEQ,GDS_TYPE_CD,PKG_TYPE_CD,GDS_DESC     ,ACTL_QTY,PKGS_QTY_BALC,
			 ACTL_WGT                      ,PKGS_WGT_BALC                   ,ITEM_MARK                  ,
			 STRD_ITEM_STA
			)
	VALUES      (:BA_STRG_REQS.PORT_CD,:BA_STRG_REQS.STRG_REQ_NBR,:BA_STRG_REQS.STRG_REQ_DT,ITEM_SEQ     ,
			 NULL          ,11         ,2          ,'حاوية فارغة',1       ,1		    ,
			 :BA_STRG_CNTNRS.VC_ACTL_TARE_WT,:BA_STRG_CNTNRS.VC_ACTL_TARE_WT,:BA_STRG_CNTNRS.VC_CNTNR_MRK,
			 NULL
			);

     	COMMIT;
	:SYSTEM.MESSAGE_LEVEL := V_CURR_LVL;
	--STR.DISPALERT('تم تفريغ الحاوية','INFORMATION');
	STR.DISPARBMSG(18,71,'INFORMATION');

END;
```

### PU ATTCH_BL_ITEMS (Procedure, 118 lines)

```plsql
PROCEDURE ATTCH_BL_ITEMS(V_BL_ITEM_SEQ NUMBER DEFAULT NULL) IS

	NEW_ITEM_SEQ    NUMBER := NULL;
	NEW_CNTNR_SEQ   NUMBER := NULL;
	CNTNR_CNT       NUMBER := 0;
	V_CNTNR_TYPE    NUMBER;
	V_CNTNR_MRK     VARCHAR2(100);
	V_CNTNR_SEQ     NUMBER;
	V_GDS_WGT       NUMBER;
	V_ACTL_TARE_WGT NUMBER;
	actv_ret BOOLEAN;
	PKEY     VARCHAR2(100);
	BL_ITEM_REC VSSL_BL_ITEMS%ROWTYPE;
CURSOR C_BL_ITEMS IS
	SELECT *
	FROM VSSL_BL_ITEMS
	WHERE PORT_CD = :BA_STRG_REQS.PORT_CD
	AND MFST_TYPE = :BA_STRG_REQ_ITEMS.MFST_TYPE
	AND MFST_NBR = :BA_STRG_REQ_ITEMS.MFST_NBR2
	AND MFST_DT = :BA_STRG_REQ_ITEMS.MFST_DT2
	AND BL_SEQ = :BA_STRG_REQ_ITEMS.BL_SEQ2
	AND ITEM_SEQ = NVL(V_BL_ITEM_SEQ,ITEM_SEQ)
	;


BEGIN
	IF :GOODS_ORIGIN_CD = 2 THEN
		DETACH_BL_ITEMS(V_BL_ITEM_SEQ);
	ELSE
		DETACH_BL_ITEMS;
	END IF;
	:GLOBAL.ATT_BL := 1;
	OPEN C_BL_ITEMS;
	FETCH C_BL_ITEMS INTO BL_ITEM_REC;
	WHILE C_BL_ITEMS%FOUND LOOP
	  IF BL_ITEM_REC.STRG_LOC_CD IN (1,3) THEN
	   IF BL_ITEM_REC.CNTNR_SEQ IS NOT NULL THEN
		:GLOBAL.CNTNR_INS := 1;
		SELECT COUNT(*)
		INTO CNTNR_CNT
		FROM BA_STRG_CNTNRS
		WHERE PORT_CD = :BA_STRG_REQS.PORT_CD
		AND   STRG_REQ_NBR =:BA_STRG_REQS.STRG_REQ_NBR
		AND   STRG_REQ_DT  = :BA_STRG_REQS.STRG_REQ_DT
		AND  MFST_TYPE = :BA_STRG_REQ_ITEMS.MFST_TYPE
		AND   MFST_NBR = :BA_STRG_REQ_ITEMS.MFST_NBR2
		AND   MFST_DT = :BA_STRG_REQ_ITEMS.MFST_DT2
		AND   ORIGL_VSSL_CNTNR_SEQ = BL_ITEM_REC.CNTNR_SEQ;

	     IF CNTNR_CNT < 1 THEN
		SELECT CNTNR_TYPE_CD,CNTNR_MRK,GOODS_WT,ACTL_TARE_WT
		INTO  V_CNTNR_TYPE,V_CNTNR_MRK,V_GDS_WGT,V_ACTL_TARE_WGT
		FROM  VSSL_CNTNRS
		WHERE PORT_CD = :BA_STRG_REQS.PORT_CD
		AND MFST_TYPE = :BA_STRG_REQ_ITEMS.MFST_TYPE
		AND  MFST_NBR = :BA_STRG_REQ_ITEMS.MFST_NBR2
		AND  MFST_DT = :BA_STRG_REQ_ITEMS.MFST_DT2
		AND  CNTNR_SEQ = BL_ITEM_REC.CNTNR_SEQ;

		NEW_CNTNR_SEQ := GET_NEXT_CNTNR_SEQ;

		INSERT INTO BA_STRG_CNTNRS
				(PORT_CD,STRG_REQ_NBR,STRG_REQ_DT,
				 MFST_TYPE,MFST_NBR,MFST_DT,
				 STRD_CNTNR_SEQ,CNTNR_TYPE_CD,CNTNR_MRK,
				 ORIGL_VSSL_CNTNR_SEQ,GDS_WGT,ACTL_TARE_WGT
				)
			VALUES(:BA_STRG_REQS.PORT_CD,:BA_STRG_REQS.STRG_REQ_NBR,:BA_STRG_REQS.STRG_REQ_DT,
				 :BA_STRG_REQ_ITEMS.MFST_TYPE,:BA_STRG_REQ_ITEMS.MFST_NBR2,:BA_STRG_REQ_ITEMS.MFST_DT2,
				 NEW_CNTNR_SEQ,V_CNTNR_TYPE,V_CNTNR_MRK,
				 BL_ITEM_REC.CNTNR_SEQ,V_GDS_WGT,V_ACTL_TARE_WGT
				);

		ELSE


		SELECT  STRD_CNTNR_SEQ
			INTO NEW_CNTNR_SEQ
			FROM  BA_STRG_CNTNRS
			WHERE PORT_CD = :BA_STRG_REQS.PORT_CD
	      	AND   STRG_REQ_NBR =:BA_STRG_REQS.STRG_REQ_NBR
      		AND   STRG_REQ_DT  = :BA_STRG_REQS.STRG_REQ_DT
			AND MFST_TYPE = :BA_STRG_REQ_ITEMS.MFST_TYPE
			AND  MFST_NBR = :BA_STRG_REQ_ITEMS.MFST_NBR2
			AND  MFST_DT = :BA_STRG_REQ_ITEMS.MFST_DT2
			AND  ORIGL_VSSL_CNTNR_SEQ = BL_ITEM_REC.CNTNR_SEQ;

	     END IF;
	   END IF;


		NEW_ITEM_SEQ := GET_NEXT_ITEM_SEQ;
		INSERT INTO BA_STRG_REQ_ITEMS
			(PORT_CD,STRG_REQ_NBR,STRG_REQ_DT,MFST_TYPE,MFST_NBR,MFST_DT,BL_SEQ,
			 STRD_ITEM_SEQ,STRD_CNTNR_SEQ,GDS_TYPE_CD,PKG_TYPE_CD,GDS_DESC,
			 ACTL_QTY,PKGS_QTY_BALC,ACTL_WGT,PKGS_WGT_BALC,ITEM_MARK,BL_ITEM_SEQ
			)
		VALUES(:BA_STRG_REQS.PORT_CD,:BA_STRG_REQS.STRG_REQ_NBR,:BA_STRG_REQS.STRG_REQ_DT,
			 :BA_STRG_REQ_ITEMS.MFST_TYPE,:BA_STRG_REQ_ITEMS.MFST_NBR2,:BA_STRG_REQ_ITEMS.MFST_DT2,:GLOBAL.BL_SEQ,
			 NEW_ITEM_SEQ,NEW_CNTNR_SEQ,BL_ITEM_REC.GDS_TYPE_CD,
			 BL_ITEM_REC.PKG_TYPE_CD,BL_ITEM_REC.ITEM_GDS_DESC,BL_ITEM_REC.ACTL_QTY,
			 BL_ITEM_REC.ACTL_QTY,BL_ITEM_REC.ACTL_WGT,BL_ITEM_REC.ACTL_WGT,
			 BL_ITEM_REC.ITEM_MARK,BL_ITEM_REC.ITEM_SEQ
			);
	   END IF;
		FETCH C_BL_ITEMS INTO BL_ITEM_REC;
	END LOOP;
	CLOSE C_BL_ITEMS;

	UPDT_BL_STATUS(TRUE);
	SYNCHRONIZE;
	PKEY := :BA_STRG_REQS.PORT_CD || '!' || 1 || '!' || :BA_STRG_REQ_ITEMS.MFST_NBR2 || '!' || :BA_STRG_REQ_ITEMS.MFST_DT2 || '!' || :GLOBAL.BL_SEQ;
	actv_ret := activity.ADD_ACTIVITY(18, 4,11, PKEY);
	IF  actv_ret = FALSE THEN
      	RAISE form_trigger_failure;
	END IF;
	:GLOBAL.CNTNR_INS := 0;
END;
```

### PU ADJ_FUNS (Procedure, 66 lines)

```plsql
PROCEDURE    ADJ_FUNS  IS
	CURR_BLOCK VARCHAR2(100);
	V_COUNT    NUMBER;
BEGIN
	CURR_BLOCK := GET_ITEM_PROPERTY(:PARAMETER.P_CURRENT_ITEM,BLOCK_NAME);
	IF UPPER(CURR_BLOCK) = 'BA_STRG_REQ_ITEMS' THEN
		TMPLT.ENABLE_ALL_FUNS;
		IF TMPLT.FUN_EXIST('CNTNR_UNPACK') THEN
  			TMPLT.DISABLE_FUN('CNTNR_UNPACK');
		END IF;
		IF TMPLT.FUN_EXIST('ADD_NEW_CNTNR') THEN
			TMPLT.DISABLE_FUN('ADD_NEW_CNTNR');
		END IF;
		IF TMPLT.FUN_EXIST('MV_ITEM_TO_NEW_CNTNR') THEN
			TMPLT.ENABLE_FUN('MV_ITEM_TO_NEW_CNTNR');
		END IF;
		IF TMPLT.FUN_EXIST('MV_ALL_ITEMS_TO_NEW_CNTNR') THEN
			TMPLT.DISABLE_FUN('MV_ALL_ITEMS_TO_NEW_CNTNR');
		END IF;

	ELSIF UPPER(CURR_BLOCK) = 'BA_STRG_CNTNRS' THEN
		TMPLT.ENABLE_ALL_FUNS;
		IF TMPLT.FUN_EXIST('CNTNR_UNPACK') THEN
  			TMPLT.ENABLE_FUN('CNTNR_UNPACK');
		END IF;
		IF TMPLT.FUN_EXIST('ADD_NEW_CNTNR') THEN
			SELECT COUNT(*)
			INTO  V_COUNT
			FROM BA_STRG_REQ_ITEMS
			WHERE  PORT_CD 	    = :BA_STRG_REQS.PORT_CD
			AND	 STRG_REQ_NBR   = :BA_STRG_REQS.STRG_REQ_NBR
			AND    STRG_REQ_DT    = :BA_STRG_REQS.STRG_REQ_DT
			AND	(STRD_CNTNR_SEQ  IS NULL OR STRD_ITEM_STA = 2);
			IF V_COUNT > 0 AND :BA_STRG_REQS.REQ_STA_CD NOT IN (4,6) THEN

				TMPLT.ENABLE_FUN('ADD_NEW_CNTNR');
			ELSE
				TMPLT.DISABLE_FUN('ADD_NEW_CNTNR');
			END IF;
		END IF;

		IF TMPLT.FUN_EXIST('MV_ALL_ITEMS_TO_NEW_CNTNR') THEN

			SELECT COUNT(*)
			INTO  V_COUNT
			FROM BA_STRG_REQ_ITEMS
			WHERE  PORT_CD 	    = :BA_STRG_REQS.PORT_CD
			AND	 STRG_REQ_NBR   = :BA_STRG_REQS.STRG_REQ_NBR
			AND    STRG_REQ_DT    = :BA_STRG_REQS.STRG_REQ_DT
			AND	 STRD_CNTNR_SEQ = :BA_STRG_CNTNRS.STRD_CNTNR_SEQ
			AND    NEW_STRD_CNTNR_SEQ IS NULL;

			IF V_COUNT > 0 AND :BA_STRG_CNTNRS.STRD_CNTNR_STA = 2 AND :BA_STRG_REQS.REQ_STA_CD NOT IN (4,6) THEN
				TMPLT.ENABLE_FUN('MV_ALL_ITEMS_TO_NEW_CNTNR');
			ELSE
				TMPLT.DISABLE_FUN('MV_ALL_ITEMS_TO_NEW_CNTNR');
			END IF;

		END IF;
		IF TMPLT.FUN_EXIST('MV_ITEM_TO_NEW_CNTNR') THEN
			TMPLT.DISABLE_FUN('MV_ITEM_TO_NEW_CNTNR');
		END IF;

	END IF;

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

### PU SHOW_VSSL_MNFST_LOV (Procedure, 19 lines)

```plsql
PROCEDURE SHOW_VSSL_MNFST_LOV IS

BEGIN
	mnfst_lov;
	IF  :GLOBAL.MFST_NBR IS NOT NULL THEN
		:BA_STRG_REQ_ITEMS.MFST_NBR2 := :GLOBAL.MFST_NBR;
		:BA_STRG_REQ_ITEMS.MFST_DT2 := :GLOBAL.MFST_DT;
		:BA_STRG_REQ_ITEMS.ARRVL_DT := :GLOBAL.ARRVL_DT;
		:BA_STRG_REQ_ITEMS.VSSL_ARBC_NAME := :GLOBAL.VSSL_ARBC_NAME;
		:BA_STRG_REQ_ITEMS.VYG_NBR := :GLOBAL.VYG_NBR;

		:GLOBAL.PORT_CD  := NULL;
		:GLOBAL.MFST_TYPE:= NULL;
		:GLOBAL.MFST_NBR := NULL;
		:GLOBAL.MFST_DT:= NULL;
		:GLOBAL.ARRVL_DT := NULL;
	END IF;

END;
```

### PU REQ_MFST_NUM (Function, 21 lines)

```plsql
FUNCTION REQ_MFST_NUM RETURN INTEGER IS

	MFST_NO NUMBER := 0;
BEGIN
	SELECT MFST_NBR
	INTO   MFST_NO
	FROM   BA_STRG_REQ_ITEMS
	WHERE  PORT_CD      = :BA_STRG_REQ_ITEMS.PORT_CD
	AND    MFST_TYPE    = :BA_STRG_REQ_ITEMS.MFST_TYPE
	AND    STRG_REQ_NBR = :BA_STRG_REQ_ITEMS.STRG_REQ_NBR
	AND    STRG_REQ_DT  = :BA_STRG_REQ_ITEMS.STRG_REQ_DT
	AND    MFST_NBR     <> :BA_STRG_REQ_ITEMS.MFST_NBR2
	AND    ROWNUM       = 1;

	RETURN MFST_NO;


EXCEPTION
	WHEN NO_DATA_FOUND THEN
		RETURN 0;
END;
```

### PU MNFST_LOV (Procedure, 36 lines)

```plsql
PROCEDURE mnfst_lov IS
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
   Add_Parameter(pl_id, 'P_MFST_NBR', TEXT_PARAMETER, :BA_STRG_REQ_ITEMS.MFST_NBR2);
  Add_Parameter(pl_id, 'P_MFST_TYPE', TEXT_PARAMETER, :BA_STRG_REQ_ITEMS.MFST_TYPE);
   Add_Parameter(pl_id, 'P_PORT_CD', TEXT_PARAMETER, :BA_STRG_REQ_ITEMS.PORT_CD);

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

### PU IS_BL_VALID (Function, 129 lines)

```plsql
FUNCTION IS_BL_VALID RETURN BOOLEAN IS
	BL_COUNT      NUMBER;
	OWNER_COUNT   NUMBER;
	V_BL_STG_CD   NUMBER;
	V_PNLTY_STA   NUMBER;
	V_BL_STA_CD   NUMBER;
	V_STRG_LOC_CD NUMBER;
	V_OWNER_NBR   NUMBER;
	V_EDI_STA_CD  NUMBER;
	ITEM_CNT	  NUMBER;
BEGIN
	SELECT COUNT (*)
	INTO BL_COUNT
	FROM BA_STRG_REQ_ITEMS
	WHERE PORT_CD    = :BA_STRG_REQ_ITEMS.PORT_CD
	AND MFST_TYPE    = :BA_STRG_REQ_ITEMS.MFST_TYPE
	AND MFST_NBR     = :BA_STRG_REQ_ITEMS.MFST_NBR2
	AND MFST_DT      = :BA_STRG_REQ_ITEMS.MFST_DT2
	AND BL_SEQ       = :BA_STRG_REQ_ITEMS.BL_SEQ2;

	IF BL_COUNT > 0 AND :GOODS_ORIGIN_CD <> 2  THEN
			--STR.DISPALERT('تم ادخال البوليصة الى منطقة الايداع من قبل','ERROR');
			STR.DISPARBMSG(18,245,'ERROR');
			RETURN FALSE;
	ELSE
		SELECT COUNT (*)
		INTO BL_COUNT
		FROM VSSL_BLS
		WHERE PORT_CD    = :BA_STRG_REQ_ITEMS.PORT_CD
		AND MFST_TYPE    = :BA_STRG_REQ_ITEMS.MFST_TYPE
		AND MFST_NBR     = :BA_STRG_REQ_ITEMS.MFST_NBR2
		AND MFST_DT      = :BA_STRG_REQ_ITEMS.MFST_DT2
		AND BL_SEQ       = :BA_STRG_REQ_ITEMS.BL_SEQ2
		;

		IF BL_COUNT > 0 THEN
			SELECT STRG_LOC_CD,BL_STA_CD,PNLTY_STA,BL_STG_CD ,OWNER_NBR,EDI_STA_CD
			INTO V_STRG_LOC_CD,V_BL_STA_CD,V_PNLTY_STA,V_BL_STG_CD,V_OWNER_NBR,V_EDI_STA_CD
			FROM VSSL_BLS
			WHERE PORT_CD    = :BA_STRG_REQ_ITEMS.PORT_CD
			AND MFST_TYPE    = :BA_STRG_REQ_ITEMS.MFST_TYPE
			AND MFST_NBR     = :BA_STRG_REQ_ITEMS.MFST_NBR2
			AND MFST_DT      = :BA_STRG_REQ_ITEMS.MFST_DT2
			AND BL_SEQ       = :BA_STRG_REQ_ITEMS.BL_SEQ2;

			SELECT COUNT(1) INTO ITEM_CNT
			FROM VSSL_BL_ITEMS
			WHERE PORT_CD    = :BA_STRG_REQ_ITEMS.PORT_CD
			AND MFST_TYPE    = :BA_STRG_REQ_ITEMS.MFST_TYPE
			AND MFST_NBR     = :BA_STRG_REQ_ITEMS.MFST_NBR2
			AND MFST_DT      = :BA_STRG_REQ_ITEMS.MFST_DT2
			AND BL_SEQ       = :BA_STRG_REQ_ITEMS.BL_SEQ2
			AND STRG_LOC_CD IN (1,3);
			IF ITEM_CNT = 0 THEN
				STR.DISPALERT('لا يوجد أصناف للبوليصة تصلح للتخزين في منطقة الإيداع','ERROR');
				RETURN FALSE;
			END IF;

			SELECT COUNT (*)
			INTO OWNER_COUNT
			FROM BA_STRG_REQ_ITEMS BA,VSSL_BLS BL
			WHERE BA.PORT_CD    =  BL.PORT_CD
			AND BA.MFST_TYPE    =  BL.MFST_TYPE
			AND BA.MFST_NBR     =  BL.MFST_NBR
			AND BA.MFST_DT      =  BL.MFST_DT
			AND BA.BL_SEQ       =  BL.BL_SEQ
			AND BA.PORT_CD    =  :BA_STRG_REQ_ITEMS.PORT_CD
			AND BA.STRG_REQ_NBR = :BA_STRG_REQ_ITEMS.STRG_REQ_NBR
			AND BA.STRG_REQ_DT = :BA_STRG_REQ_ITEMS.STRG_REQ_DT
			AND BA.MFST_TYPE    =  :BA_STRG_REQ_ITEMS.MFST_TYPE
			AND BA.MFST_NBR     =  :BA_STRG_REQ_ITEMS.MFST_NBR2
			AND BA.MFST_DT      =  :BA_STRG_REQ_ITEMS.MFST_DT2
			AND BL.OWNER_NBR    <> V_OWNER_NBR;

			IF OWNER_COUNT > 0 THEN
				--STR.DISPALERT ('البوليصه لابد أن تكون لنفس المالك', 'ERROR');
				STR.DISPARBMSG(18,520,'ERROR');
				RETURN FALSE;
			END IF;
			IF  V_PNLTY_STA = 2  THEN
				--STR.DISPALERT ('هذه البوليصه نقص أى مسجلة بالمانفيست لكنها لم تصل فعليا و لا يمكن ادخلها منطقة الايداع', 'ERROR');
				STR.DISPARBMSG(18,67,'ERROR');
				RETURN FALSE;
			END IF;
			IF V_BL_STA_CD NOT IN (0,1,7) THEN
				--STR.DISPALERT ('حالة البوليصة لا تسمح بادخالها منطقه الايداع', 'ERROR');
				STR.DISPARBMSG(18,68,'ERROR');
				RETURN FALSE;
			END IF;
			IF V_BL_STG_CD != 5 THEN

				--STR.DISPALERT ('هذه البوليصة لم يتم اعتمادها', 'ERROR');
				STR.DISPARBMSG(18,69,'ERROR');
				RETURN FALSE;
			END  IF;
			IF V_EDI_STA_CD = 4 THEN
				--STR.DISPALERT('هذه البوليصة في مرحلة انتظار إجراءات ولا يمكن ربطها على طلب التخزين', 'ERROR');
				STR.DISPARBMSG(18,412,'ERROR');
				RETURN FALSE;
			END  IF;
			IF V_STRG_LOC_CD IN (1,2) THEN
				RETURN TRUE;
			ELSIF V_STRG_LOC_CD IN (3,5) THEN
				IF STR.DISPALERT('هذه البوليصة مسافنة. هل ترغب في إضافتها على طلب التخزين؟','CONFIRM') = ALERT_BUTTON2 THEN
					RETURN FALSE;
				ELSE
					IF :BA_STRG_REQS.STRG_DIRECTION_CD <> 4 THEN
						STR.DISPALERT('يجب أن يكون الغرض من التخزين مسافنة','ERROR');
						RETURN FALSE;
					ELSE
						RETURN TRUE;
					END IF;
				END IF;
			ELSE
				--STR.DISPALERT('موقع التخزين للبوليصه ليس منطقة إيداع','ERROR');
				STR.DISPARBMSG(18,250,'ERROR');
				RETURN FALSE;
			END IF;
		ELSE
			--STR.DISPALERT('لا توجد بوليصه لهذا المانفست بهذا الرقم','ERROR');
			STR.DISPARBMSG(18,255,'ERROR');
			RETURN FALSE;
		END IF;
	END IF;
EXCEPTION
	WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
		RETURN FALSE;

END;
```

### PU SHOW_BA_CNTNR_LOV (Function, 41 lines)

```plsql
FUNCTION SHOW_BA_CNTNR_LOV RETURN NUMBER IS
	pl_id   ParamList;
	RES     NUMBER := 0;
BEGIN
	pl_id := Get_Parameter_List('LOV_BA_STRG_CNTNRS');
	IF Id_Null(pl_id) THEN
	     pl_id := Create_Parameter_List('LOV_BA_STRG_CNTNRS');
	     IF Id_Null(pl_id) THEN
			Str.Dispalert('Error creating parameter list LOV_BA_STRG_CNTNRS', 'SYSTEM_ERROR');
	      	RETURN 0;
	     END IF;

		Add_Parameter(pl_id, 'WINDOW_TITLE ', TEXT_PARAMETER,'قائمة حاويات طلبات التخزين فى منطقة الايداع');
		Add_Parameter(pl_id, 'WINDOW_WIDTH ', TEXT_PARAMETER, 7.5);
		Add_Parameter(pl_id, 'WINDOW_X_POS', TEXT_PARAMETER, 0.4);
		Add_Parameter(pl_id, 'WINDOW_Y_POS', TEXT_PARAMETER, 1);
	      Add_Parameter(pl_id, 'ROW_COUNT', TEXT_PARAMETER, 10);

		Add_Parameter(pl_id, 'P_PORT_CD', TEXT_PARAMETER,:BA_STRG_REQS.PORT_CD);
	      Add_Parameter(pl_id, 'P_REQ_NBR', TEXT_PARAMETER,:BA_STRG_REQS.STRG_REQ_NBR);
	      Add_Parameter(pl_id, 'P_REQ_DT', TEXT_PARAMETER,:BA_STRG_REQS.STRG_REQ_DT);
		Add_Parameter(pl_id, 'P_CNTNR_STA', TEXT_PARAMETER,3);

	      CALL_FORM('LOV_BA_STRG_CNTNRS.fmx',
         	     no_hide,
                 no_replace,
                 no_query_only,
                 pl_id);

	     IF  :GLOBAL.STRD_CNTNR_SEQ IS NOT NULL THEN
		      RES := :GLOBAL.STRD_CNTNR_SEQ;
            	:GLOBAL.STRD_ITEM_SEQ := NULL;
	     END IF;

	ELSE
		Str.DispAlert('Parameter list '||'LOV_BA_STRG_CNTNRS'||' already EXISTS!','INFORMATION');
	      RES := 0;
	END IF;
	Destroy_Parameter_List(pl_id);
	RETURN RES;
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
| ACTIVITY.ADD_ACTIVITY | 2 | PU ATTCH_BL_ITEMS, PU DETACH_BL_ITEMS |
| ADJ_PRN.ADJ_REPORT_PRINTER | 1 | PU EXECUTE_FUNCTION |
| BL_ITEM_REC.CNTNR_SEQ | 1 | PU ATTCH_BL_ITEMS |
| CG$DUMMY | 12 | PU CGFK$CHK_BA_STRG_CNTNRS_BSC_BA, PU CGFK$CHK_BA_STRG_CNTNRS_BSC_CT, PU CGFK$CHK_BA_STRG_CNTNRS_BSC_TS, PU CGFK$CHK_BA_STRG_REQ_ITEMS_2, PU CGFK$CHK_BA_STRG_REQ_ITEMS_3, PU CGFK$CHK_BA_STRG_REQ_ITEMS_4, PU CGFK$CHK_BA_STRG_REQ_ITEMS_5, PU CGFK$CHK_BA_STRG_REQ_ITEMS_6 … (+4) |
| CG$SPSS4140_GLOBALS.BA_STRG_REQ_ITEMS_WHERE | 1 | BA_STRG_REQ_ITEMS.PRE-QUERY |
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
| CGTE$OTHER_EXCEPTIONS | 21 | BA_STRG_CNTNRS.KEY-HELP, BA_STRG_CNTNRS.POST-QUERY, BA_STRG_CNTNRS.PRE-INSERT, BA_STRG_CNTNRS.PRE-QUERY, BA_STRG_CNTNRS.STRD_CNTNR_SEQ.WHEN-VALIDATE-ITEM, BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD.WHEN-VALIDATE-ITEM, BA_STRG_CNTNRS.VC_CNTNR_RMRKS.KEY-LISTVAL, BA_STRG_CNTNRS.VC_CNTNR_RMRKS.WHEN-VALIDATE-ITEM … (+13) |
| CGTE$POP_ERROR_STACK | 3 | BA_STRG_CNTNRS.ON-ERROR, BA_STRG_REQS.ON-ERROR, BA_STRG_REQ_ITEMS.ON-ERROR |
| CGTE$STRIP_CONSTRAINT | 4 | BA_STRG_CNTNRS.ON-ERROR, BA_STRG_REQS.ON-ERROR, BA_STRG_REQ_ITEMS.ON-ERROR, PU CGTE$CHECK_CONSTRAINT_VIO |
| CGTE$STRIP_FIRST_ERROR | 1 | PU CGTE$CHECK_CONSTRAINT_VIO |
| CNTNR_REC.STRD_CNTNR_SEQ | 1 | PU DETACH_BL_ITEMS |
| DES$FORM_ERRORS.MSGGETTEXT | 20 | BA_STRG_CNTNRS.KEY-HELP, BA_STRG_CNTNRS.ON-ERROR, BA_STRG_CNTNRS.STRD_CNTNR_SEQ.WHEN-VALIDATE-ITEM, BA_STRG_REQS.KEY-HELP, BA_STRG_REQS.ON-ERROR, BA_STRG_REQ_ITEMS.BL_ITEM_SEQ.WHEN-VALIDATE-ITEM, BA_STRG_REQ_ITEMS.BL_SEQ2.WHEN-VALIDATE-ITEM, BA_STRG_REQ_ITEMS.KEY-HELP … (+12) |
| DES$FORM_ERRORS.PUSH | 24 | BA_STRG_CNTNRS.KEY-HELP, BA_STRG_CNTNRS.ON-ERROR, BA_STRG_CNTNRS.STRD_CNTNR_SEQ.WHEN-VALIDATE-ITEM, BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD.WHEN-VALIDATE-ITEM, BA_STRG_CNTNRS.VC_CNTNR_RMRKS.WHEN-VALIDATE-ITEM, BA_STRG_REQS.KEY-HELP, BA_STRG_REQS.ON-ERROR, BA_STRG_REQS.POST-QUERY … (+16) |
| DES$FORM_ERRORS.RAISE_FAILURE | 12 | BA_STRG_CNTNRS.ON-ERROR, BA_STRG_CNTNRS.STRD_CNTNR_SEQ.WHEN-VALIDATE-ITEM, BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD.WHEN-VALIDATE-ITEM, BA_STRG_CNTNRS.VC_CNTNR_RMRKS.WHEN-VALIDATE-ITEM, BA_STRG_REQS.ON-ERROR, BA_STRG_REQ_ITEMS.ON-ERROR, BA_STRG_REQ_ITEMS.PRE-QUERY, BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ.WHEN-VALIDATE-ITEM … (+4) |
| HIJDATE.CUR_HIJ_DATE | 4 | PU INIT_REQ_REC, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED, TOOLBAR.RE_ENTER_QUERY.WHEN-BUTTON-PRESSED, TOOLBAR.SAVE.WHEN-BUTTON-PRESSED |
| HIJDATE.VALID_HIJ_DATE | 7 | BA_STRG_CNTNRS.STRG_REQ_DT.WHEN-VALIDATE-ITEM, BA_STRG_CNTNRS.VSSL_MFST_DT.WHEN-VALIDATE-ITEM, BA_STRG_REQS.STRG_REQ_DT.WHEN-VALIDATE-ITEM, BA_STRG_REQ_ITEMS.ARRVL_DT.WHEN-VALIDATE-ITEM, BA_STRG_REQ_ITEMS.MFST_DT2.WHEN-VALIDATE-ITEM, BA_STRG_REQ_ITEMS.STRG_REQ_DT.WHEN-VALIDATE-ITEM, TITLE.SYSTEM_DATE.WHEN-VALIDATE-ITEM |
| INTRFACE.MAKE_BLOCK_FULL_OPERATION | 3 | BA_STRG_CNTNRS.WHEN-NEW-RECORD-INSTANCE, BA_STRG_REQ_ITEMS.WHEN-NEW-RECORD-INSTANCE, PU CNTNR_UNPACK |
| INTRFACE.MAKE_BLOCK_QUERY_ONLY | 2 | BA_STRG_CNTNRS.WHEN-NEW-RECORD-INSTANCE, BA_STRG_REQ_ITEMS.WHEN-NEW-RECORD-INSTANCE |
| INTRFACE.MAKE_FIELD_ENTRABLE | 4 | BA_STRG_CNTNRS.WHEN-NEW-RECORD-INSTANCE, BA_STRG_REQ_ITEMS.WHEN-NEW-RECORD-INSTANCE, PU ENABLE_REQ_NBR, PU INIT_FORM |
| INTRFACE.POPULATE_LIST_WITH_QUERY | 1 | FORM.WHEN-NEW-FORM-INSTANCE |
| KEY_CONTROL.FOUND_KEY | 1 | TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED |
| L_CNTT.CNTNR_TYPE_CD | 2 | PU CGFK$CHK_BA_STRG_CNTNRS_BSC_VC, PU CGFK$QRY_BA_STRG_CNTNRS_BSC_VC |
| L_PT.PKG_TYPE_CD | 2 | PU CGFK$CHK_BA_STRG_REQ_ITEMS_SRI, PU CGFK$QRY_BA_STRG_REQ_ITEMS_SRI |
| L_SGT2.GDS_TYPE_CD | 2 | PU CGFK$CHK_BA_STRG_REQ_ITEMS_SRI, PU CGFK$QRY_BA_STRG_REQ_ITEMS_SRI |
| L_VC.CNTNR_TYPE_CD | 3 | PU CGFK$CHK_BA_STRG_CNTNRS_BSC_VC, PU CGFK$LKP_BA_STRG_CNTNRS_BSC_VC, PU CGFK$QRY_BA_STRG_CNTNRS_BSC_VC |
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
| STR.DISPALERT | 17 | BA_STRG_CNTNRS.STRD_CNTNR_MRK.WHEN-VALIDATE-ITEM, BA_STRG_CNTNRS.STRD_CNTNR_SEQ.KEY-LISTVAL, BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD.KEY-LISTVAL, BA_STRG_REQS.STRG_REQ_NBR.KEY-LISTVAL, BA_STRG_REQ_ITEMS.BL_ITEM_SEQ.KEY-LISTVAL, BA_STRG_REQ_ITEMS.BL_ITEM_SEQ.WHEN-VALIDATE-ITEM, BA_STRG_REQ_ITEMS.BL_SEQ2.KEY-LISTVAL, BA_STRG_REQ_ITEMS.MFST_NBR2.WHEN-VALIDATE-ITEM … (+9) |
| STR.DISPARBMSG | 13 | BA_STRG_CNTNRS.POST-QUERY, BA_STRG_CNTNRS.STRD_CNTNR_GDS_WGT.WHEN-VALIDATE-ITEM, BA_STRG_CNTNRS.STRD_CNTNR_TARE_WGT.WHEN-VALIDATE-ITEM, BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD.WHEN-VALIDATE-ITEM, BA_STRG_REQS.STRG_REQ_NBR.KEY-NEXT-ITEM, BA_STRG_REQ_ITEMS.MFST_NBR2.WHEN-VALIDATE-ITEM, BA_STRG_REQ_ITEMS.NEW_STRD_CNTNR_SEQ.WHEN-VALIDATE-ITEM, BA_STRG_REQ_ITEMS.ON-DELETE … (+5) |
| TMPLT.DISABLE_FUN | 1 | PU ADJ_FUNS |
| TMPLT.ENABLE_ALL_FUNS | 1 | PU ADJ_FUNS |
| TMPLT.ENABLE_FUN | 1 | PU ADJ_FUNS |
| TMPLT.ENB_DIS_FUN_BUT | 1 | TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED |
| TMPLT.FUN_EXIST | 1 | PU ADJ_FUNS |
| TMPLT.FUN_ITEMS | 1 | PU EXECUTE_FUNCTION |
| TMPLT.KEYB_UP_DOWN | 3 | FORM.KEY-F9, TOOLBAR.KEY-DOWN, TOOLBAR.KEY-UP |
| TMPLT.KEY_DELETE_RECORD | 2 | BA_STRG_CNTNRS.KEY-DELREC, BA_STRG_REQ_ITEMS.KEY-DELREC |
| TMPLT.POPULATE_FUNCTIONS | 2 | FORM.KEY-F9, TOOLBAR.FUN_BUT.WHEN-MOUSE-UP |
| VB.BL_SEQ | 2 | PU CGFK$CHK_BA_STRG_REQ_ITEMS_SRI, PU CGFK$QRY_BA_STRG_REQ_ITEMS_SRI |
| VB.MFST_DT | 2 | PU CGFK$CHK_BA_STRG_REQ_ITEMS_SRI, PU CGFK$QRY_BA_STRG_REQ_ITEMS_SRI |
| VB.MFST_NBR | 2 | PU CGFK$CHK_BA_STRG_REQ_ITEMS_SRI, PU CGFK$QRY_BA_STRG_REQ_ITEMS_SRI |
| VB.MFST_TYPE | 2 | PU CGFK$CHK_BA_STRG_REQ_ITEMS_SRI, PU CGFK$QRY_BA_STRG_REQ_ITEMS_SRI |
| VB.PORT_CD | 2 | PU CGFK$CHK_BA_STRG_REQ_ITEMS_SRI, PU CGFK$QRY_BA_STRG_REQ_ITEMS_SRI |
| VC.CNTNR_SEQ | 2 | PU CGFK$CHK_BA_STRG_REQ_ITEMS_SRI, PU CGFK$QRY_BA_STRG_REQ_ITEMS_SRI |
| VC.MFST_DT | 2 | PU CGFK$CHK_BA_STRG_REQ_ITEMS_SRI, PU CGFK$QRY_BA_STRG_REQ_ITEMS_SRI |
| VC.MFST_NBR | 2 | PU CGFK$CHK_BA_STRG_REQ_ITEMS_SRI, PU CGFK$QRY_BA_STRG_REQ_ITEMS_SRI |
| VC.MFST_TYPE | 2 | PU CGFK$CHK_BA_STRG_REQ_ITEMS_SRI, PU CGFK$QRY_BA_STRG_REQ_ITEMS_SRI |
| VC.PORT_CD | 2 | PU CGFK$CHK_BA_STRG_REQ_ITEMS_SRI, PU CGFK$QRY_BA_STRG_REQ_ITEMS_SRI |
| VM.MFST_DT | 2 | PU CGFK$CHK_BA_STRG_REQ_ITEMS_SRI, PU CGFK$QRY_BA_STRG_REQ_ITEMS_SRI |
| VM.MFST_NBR | 2 | PU CGFK$CHK_BA_STRG_REQ_ITEMS_SRI, PU CGFK$QRY_BA_STRG_REQ_ITEMS_SRI |
| VM.MFST_TYPE | 2 | PU CGFK$CHK_BA_STRG_REQ_ITEMS_SRI, PU CGFK$QRY_BA_STRG_REQ_ITEMS_SRI |
| VM.PORT_CD | 2 | PU CGFK$CHK_BA_STRG_REQ_ITEMS_SRI, PU CGFK$QRY_BA_STRG_REQ_ITEMS_SRI |


### 10.4 Called forms

| Caller | Built-in | Arguments (verbatim) | ADD_PARAMETER calls in the same unit (name, type, value) |
|---|---|---|---|
| BA_STRG_REQS.STRG_REQ_NBR.KEY-LISTVAL | CALL_FORM | `'LOV_BA_STRG_REQS.fmx', no_hide, no_replace, no_query_only, pl_id` | WINDOW_TITLE  TEXT_PARAMETER = 'قائمة طلبات التخزين فى منطقة الايداع'; WINDOW_WIDTH  TEXT_PARAMETER = 7.5; WINDOW_X_POS TEXT_PARAMETER = 0.4; WINDOW_Y_POS TEXT_PARAMETER = 1; ROW_COUNT TEXT_PARAMETER = 12; P_PORT_CD TEXT_PARAMETER = :BA_STRG_REQS.PORT_CD; P_REQ_NBR TEXT_PARAMETER = :BA_STRG_REQS.STRG_REQ_NBR |
| BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ.KEY-LISTVAL | CALL_FORM | `'LOV_BA_STRG_ITEMS.fmx', no_hide, no_replace, no_query_only, pl_id` | WINDOW_TITLE  TEXT_PARAMETER = 'قائمة أصناف طلبات التخزين فى منطقة الايداع'; WINDOW_WIDTH  TEXT_PARAMETER = 7.5; WINDOW_X_POS TEXT_PARAMETER = 0.4; WINDOW_Y_POS TEXT_PARAMETER = 1; ROW_COUNT TEXT_PARAMETER = 12; P_PORT_CD TEXT_PARAMETER = :BA_STRG_REQS.PORT_CD; P_REQ_NBR TEXT_PARAMETER = :BA_STRG_REQS.STRG_REQ_NBR; P_REQ_DT TEXT_PARAMETER = :BA_STRG_REQS.STRG_REQ_DT |
| BA_STRG_REQ_ITEMS.BL_SEQ2.KEY-LISTVAL | CALL_FORM | `'LOV_VSSL_BLS.fmx ', no_hide, no_replace, no_query_only, pl_id` | WINDOW_TITLE  TEXT_PARAMETER = 'قائمة البوالــص'; WINDOW_WIDTH  TEXT_PARAMETER = 7.5; WINDOW_X_POS TEXT_PARAMETER = 0.4; WINDOW_Y_POS TEXT_PARAMETER = 1; ROW_COUNT TEXT_PARAMETER = 12; P_PORT_CD TEXT_PARAMETER = :BA_STRG_REQS.PORT_CD; P_MFST_TYPE TEXT_PARAMETER = :BA_STRG_REQ_ITEMS.MFST_TYPE; P_MFST_NBR TEXT_PARAMETER = :BA_STRG_REQ_ITEMS.MFST_NBR2; P_MFST_DT TEXT_PARAMETER = :BA_STRG_REQ_ITEMS.MFST_DT2; P_STRG_LOC_CD TEXT_PARAMETER = 1 |
| BA_STRG_REQ_ITEMS.BL_ITEM_SEQ.KEY-LISTVAL | CALL_FORM | `'LOV_VSSL_BL_ITEMS.fmx ', no_hide, no_replace, no_query_only, pl_id` | WINDOW_TITLE  TEXT_PARAMETER = 'قائمة أصناف البوليصه'; WINDOW_WIDTH  TEXT_PARAMETER = 7.5; WINDOW_X_POS TEXT_PARAMETER = 0.4; WINDOW_Y_POS TEXT_PARAMETER = 1; ROW_COUNT TEXT_PARAMETER = 10; P_PORT_CD TEXT_PARAMETER = :BA_STRG_REQS.PORT_CD; P_MFST_TYPE TEXT_PARAMETER = :BA_STRG_REQ_ITEMS.MFST_TYPE; P_MFST_NBR TEXT_PARAMETER = :BA_STRG_REQ_ITEMS.MFST_NBR2; P_MFST_DT TEXT_PARAMETER = :BA_STRG_REQ_ITEMS.MFST_DT2; P_BL_SEQ TEXT_PARAMETER = :BA_STRG_REQ_ITEMS.BL_ITEM_SEQ |
| BA_STRG_REQ_ITEMS.NEW_STRD_CNTNR_SEQ.KEY-LISTVAL | CALL_FORM | `'LOV_BA_STRG_CNTNRS.fmx', no_hide, no_replace, no_query_only, pl_id` | WINDOW_TITLE  TEXT_PARAMETER = 'قائمة حاويات طلبات التخزين فى منطقة الايداع'; WINDOW_WIDTH  TEXT_PARAMETER = 7.5; WINDOW_X_POS TEXT_PARAMETER = 0.4; WINDOW_Y_POS TEXT_PARAMETER = 1; ROW_COUNT TEXT_PARAMETER = 10; P_PORT_CD TEXT_PARAMETER = :BA_STRG_REQS.PORT_CD; P_REQ_NBR TEXT_PARAMETER = :BA_STRG_REQS.STRG_REQ_NBR; P_REQ_DT TEXT_PARAMETER = :BA_STRG_REQS.STRG_REQ_DT; P_CNTNR_STA TEXT_PARAMETER = 3 |
| BA_STRG_CNTNRS.STRD_CNTNR_SEQ.KEY-LISTVAL | CALL_FORM | `'LOV_BA_STRG_CNTNRS.fmx', no_hide, no_replace, no_query_only, pl_id` | WINDOW_TITLE  TEXT_PARAMETER = 'قائمة حاويات طلبات التخزين فى منطقة الايداع'; WINDOW_WIDTH  TEXT_PARAMETER = 7.5; WINDOW_X_POS TEXT_PARAMETER = 0.4; WINDOW_Y_POS TEXT_PARAMETER = 1; ROW_COUNT TEXT_PARAMETER = 10; P_PORT_CD TEXT_PARAMETER = :BA_STRG_REQS.PORT_CD; P_REQ_NBR TEXT_PARAMETER = :BA_STRG_REQS.STRG_REQ_NBR; P_REQ_DT TEXT_PARAMETER = :BA_STRG_REQS.STRG_REQ_DT |
| BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD.KEY-LISTVAL | CALL_FORM | `'LOV_CNTNR_TYPES.fmx', no_hide, no_replace, no_query_only, pl_id` | WINDOW_TITLE TEXT_PARAMETER = 'قائمة رموز أنواع الحاويات'; WINDOW_WIDTH  TEXT_PARAMETER = 5; WINDOW_X_POS TEXT_PARAMETER = 1.7; WINDOW_Y_POS TEXT_PARAMETER = 1.5; ROW_COUNT TEXT_PARAMETER = 6 |
| PU EXECUTE_FUNCTION | CALL_FORM | `V_CALLED_FORM, no_hide, no_replace, no_query_only, pl_id` | P_USER_ID TEXT_PARAMETER = :PARAMETER.P_USER_ID; P_USER_NAME TEXT_PARAMETER = :PARAMETER.P_USER_NAME; P_WS_ID TEXT_PARAMETER = :PARAMETER.P_WS_ID; P_CURR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_CURR_PORT_CD; P_PORT_TYPE TEXT_PARAMETER = :PARAMETER.P_PORT_TYPE; P_GROUP_CD TEXT_PARAMETER = :PARAMETER.P_GROUP_CD; P_USER_TYPE TEXT_PARAMETER = :PARAMETER.P_USER_TYPE; P_JOB_ID TEXT_PARAMETER = :PARAMETER.P_JOB_ID; P_CLASS_CD TEXT_PARAMETER = :PARAMETER.P_CLASS_CD; P_MODULE_ID TEXT_PARAMETER = TMPLT.FUN_ITEMS(ROW_COUNT).MID; P_MODULE_NAME TEXT_PARAMETER = V_MOD_NAME; P_BRKR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_BRKR_PORT_CD; P_SHPG_AGNT_NBR TEXT_PARAMETER = :PARAMETER.P_SHPG_AGNT_NBR; P_BRKR_NBR TEXT_PARAMETER = :PARAMETER.P_BRKR_NBR; P_LIC_TYPE TEXT_PARAMETER = :PARAMETER.P_LIC_TYPE; P_BANK_CD TEXT_PARAMETER = :PARAMETER.P_BANK_CD; P_BANK_BRNCH_CD TEXT_PARAMETER = :PARAMETER.P_BANK_BRNCH_CD; P_SYS_ID TEXT_PARAMETER = :GLOBAL.SYSTEM_OBJ; P_REP_NO TEXT_PARAMETER = V_SEQ_NO; P_REPORT_NO TEXT_PARAMETER = :GLOBAL.SYSTEM_OBJ \|\|'-'\|\|V_SEQ_NO; DESTYPE TEXT_PARAMETER = 'PRINTER'; PARAMFORM TEXT_PARAMETER = 'NO'; ORACLE_SHUTDOWN TEXT_PARAMETER = 'YES'; MAXIMIZE TEXT_PARAMETER = 'YES' |
| PU EXECUTE_FUNCTION | CALL_FORM | `V_CALLED_FORM, no_hide, no_replace, no_query_only, pl_id` | P_USER_ID TEXT_PARAMETER = :PARAMETER.P_USER_ID; P_USER_NAME TEXT_PARAMETER = :PARAMETER.P_USER_NAME; P_WS_ID TEXT_PARAMETER = :PARAMETER.P_WS_ID; P_CURR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_CURR_PORT_CD; P_PORT_TYPE TEXT_PARAMETER = :PARAMETER.P_PORT_TYPE; P_GROUP_CD TEXT_PARAMETER = :PARAMETER.P_GROUP_CD; P_USER_TYPE TEXT_PARAMETER = :PARAMETER.P_USER_TYPE; P_JOB_ID TEXT_PARAMETER = :PARAMETER.P_JOB_ID; P_CLASS_CD TEXT_PARAMETER = :PARAMETER.P_CLASS_CD; P_MODULE_ID TEXT_PARAMETER = TMPLT.FUN_ITEMS(ROW_COUNT).MID; P_MODULE_NAME TEXT_PARAMETER = V_MOD_NAME; P_BRKR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_BRKR_PORT_CD; P_SHPG_AGNT_NBR TEXT_PARAMETER = :PARAMETER.P_SHPG_AGNT_NBR; P_BRKR_NBR TEXT_PARAMETER = :PARAMETER.P_BRKR_NBR; P_LIC_TYPE TEXT_PARAMETER = :PARAMETER.P_LIC_TYPE; P_BANK_CD TEXT_PARAMETER = :PARAMETER.P_BANK_CD; P_BANK_BRNCH_CD TEXT_PARAMETER = :PARAMETER.P_BANK_BRNCH_CD; P_SYS_ID TEXT_PARAMETER = :GLOBAL.SYSTEM_OBJ; P_REP_NO TEXT_PARAMETER = V_SEQ_NO; P_REPORT_NO TEXT_PARAMETER = :GLOBAL.SYSTEM_OBJ \|\|'-'\|\|V_SEQ_NO; DESTYPE TEXT_PARAMETER = 'PRINTER'; PARAMFORM TEXT_PARAMETER = 'NO'; ORACLE_SHUTDOWN TEXT_PARAMETER = 'YES'; MAXIMIZE TEXT_PARAMETER = 'YES' |
| PU SHOW_NEW_CNTNR_LOV | CALL_FORM | `'LOV_BA_STRG_CNTNRS.fmx', no_hide, no_replace, no_query_only, pl_id` | WINDOW_TITLE  TEXT_PARAMETER = 'قائمة حاويات طلبات التخزين فى منطقة الايداع'; WINDOW_WIDTH  TEXT_PARAMETER = 7.5; WINDOW_X_POS TEXT_PARAMETER = 0.4; WINDOW_Y_POS TEXT_PARAMETER = 1; ROW_COUNT TEXT_PARAMETER = 10; P_PORT_CD TEXT_PARAMETER = :BA_STRG_REQS.PORT_CD; P_REQ_NBR TEXT_PARAMETER = :BA_STRG_REQS.STRG_REQ_NBR; P_REQ_DT TEXT_PARAMETER = :BA_STRG_REQS.STRG_REQ_DT; P_CNTNR_STA TEXT_PARAMETER = 3 |
| PU MNFST_LOV | CALL_FORM | `'LOV_VSSL_MFSTS.fmx ', no_hide, no_replace, no_query_only, pl_id` | WINDOW_TITLE  TEXT_PARAMETER = 'قائمة المنافيستات'; WINDOW_WIDTH  TEXT_PARAMETER = 7.5; ROW_COUNT TEXT_PARAMETER = 12; WINDOW_X_POS TEXT_PARAMETER = .5; WINDOW_Y_POS TEXT_PARAMETER = 1.0; P_MFST_NBR TEXT_PARAMETER = :BA_STRG_REQ_ITEMS.MFST_NBR2; P_MFST_TYPE TEXT_PARAMETER = :BA_STRG_REQ_ITEMS.MFST_TYPE; P_PORT_CD TEXT_PARAMETER = :BA_STRG_REQ_ITEMS.PORT_CD |
| PU SHOW_BA_CNTNR_LOV | CALL_FORM | `'LOV_BA_STRG_CNTNRS.fmx', no_hide, no_replace, no_query_only, pl_id` | WINDOW_TITLE  TEXT_PARAMETER = 'قائمة حاويات طلبات التخزين فى منطقة الايداع'; WINDOW_WIDTH  TEXT_PARAMETER = 7.5; WINDOW_X_POS TEXT_PARAMETER = 0.4; WINDOW_Y_POS TEXT_PARAMETER = 1; ROW_COUNT TEXT_PARAMETER = 10; P_PORT_CD TEXT_PARAMETER = :BA_STRG_REQS.PORT_CD; P_REQ_NBR TEXT_PARAMETER = :BA_STRG_REQS.STRG_REQ_NBR; P_REQ_DT TEXT_PARAMETER = :BA_STRG_REQS.STRG_REQ_DT; P_CNTNR_STA TEXT_PARAMETER = 3 |

### 10.5 Database tables / views referenced in SQL (20)

Extracted from active (non-comment) code. Record-group queries are listed in section 7.

| Object | DML used | Referenced in |
|---|---|---|
| BA_OUT_ITEMS | SELECT | PU CGRI$CHK_BA_STRG_REQ_ITEMS |
| BA_REPKG_REQS | SELECT | PU CGFK$CHK_BA_STRG_REQ_ITEMS_3 |
| BA_RPKG_RSLTD_ITEMS | SELECT | PU CGRI$CHK_BA_STRG_REQ_ITEMS |
| BA_STRG_CNTNRS | DELETE, INSERT, SELECT, UPDATE | BA_STRG_REQ_ITEMS.NEW_STRD_CNTNR_SEQ.WHEN-VALIDATE-ITEM, BA_STRG_REQ_ITEMS.POST-QUERY, PU ATTCH_BL_ITEMS, PU CGFK$CHK_BA_STRG_REQ_ITEMS_5, PU CGUV$CHK_BSC_PK, PU CNTNR_UNPACK, PU DETACH_BL_ITEMS, PU EXEC_FUNS … (+2) |
| BA_STRG_REQS | SELECT | BA_STRG_REQS.STRG_REQ_NBR.KEY-NEXT-ITEM, PU CGFK$CHK_BA_STRG_CNTNRS_BSC_BA, PU CGFK$CHK_BA_STRG_REQ_ITEMS_6 |
| BA_STRG_REQ_ITEMS | DELETE, INSERT, SELECT, UPDATE | BA_STRG_CNTNRS.STRD_CNTNR_GDS_WGT.WHEN-VALIDATE-ITEM, BA_STRG_REQ_ITEMS.BL_ITEM_SEQ.WHEN-VALIDATE-ITEM, BA_STRG_REQ_ITEMS.NEW_STRD_CNTNR_SEQ.WHEN-VALIDATE-ITEM, PU ADJ_FUNS, PU ATTCH_BL_ITEMS, PU CGRI$CHK_BA_STRG_CNTNRS, PU CGUV$CHK_SRI_PK, PU CNTNR_UNPACK … (+7) |
| BL_ITEM_ENTRIES | SELECT | BA_STRG_REQ_ITEMS.BL_ITEM_SEQ.WHEN-VALIDATE-ITEM |
| CNTNR_TYPES | SELECT | BA_STRG_CNTNRS.POST-QUERY, BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD.WHEN-VALIDATE-ITEM, PU CGFK$CHK_BA_STRG_CNTNRS_BSC_CT, PU CGFK$CHK_BA_STRG_CNTNRS_BSC_VC, PU CGFK$LKP_BA_STRG_CNTNRS_BSC_VC, PU CGFK$QRY_BA_STRG_CNTNRS_BSC_VC |
| DUAL | SELECT | PU EXEC_FUNS |
| EXT_TRNFR_SHPMTS | SELECT | PU CGFK$CHK_BA_STRG_CNTNRS_BSC_TS |
| PKG_TYPES | SELECT | BA_STRG_REQ_ITEMS.BL_ITEM_SEQ.KEY-LISTVAL, BA_STRG_REQ_ITEMS.BL_ITEM_SEQ.WHEN-VALIDATE-ITEM, BA_STRG_REQ_ITEMS.POST-QUERY, PU CGFK$CHK_BA_STRG_REQ_ITEMS_4, PU CGFK$CHK_BA_STRG_REQ_ITEMS_SRI, PU CGFK$QRY_BA_STRG_REQ_ITEMS_SRI, PU DISP_BL_DATA |
| SC_PORT_SETTING | SELECT | PU EXECUTE_FUNCTION |
| SC_SYSTEM_OBJECTS | SELECT | PU EXECUTE_FUNCTION |
| SD_PORTS | SELECT | BA_STRG_REQS.WHEN-CREATE-RECORD, PU CGFK$CHK_BA_STRG_REQS_BASR_SDP, PU CGFK$QRY_BA_STRG_REQS_BASR_SDP, PU INIT_REQ_REC |
| SEA_GOODS_TYPES | SELECT | BA_STRG_REQ_ITEMS.BL_ITEM_SEQ.KEY-LISTVAL, BA_STRG_REQ_ITEMS.BL_ITEM_SEQ.WHEN-VALIDATE-ITEM, BA_STRG_REQ_ITEMS.POST-QUERY, PU CGFK$CHK_BA_STRG_REQ_ITEMS_2, PU CGFK$CHK_BA_STRG_REQ_ITEMS_SRI, PU CGFK$QRY_BA_STRG_REQ_ITEMS_SRI, PU DISP_BL_DATA |
| VSSL_BLS | SELECT, UPDATE | BA_STRG_REQ_ITEMS.BL_ITEM_SEQ.WHEN-VALIDATE-ITEM, BA_STRG_REQ_ITEMS.MFST_NBR2.WHEN-VALIDATE-ITEM, BA_STRG_REQ_ITEMS.ON-DELETE, PU CGFK$CHK_BA_STRG_REQ_ITEMS_SRI, PU CGFK$QRY_BA_STRG_REQ_ITEMS_SRI, PU DISP_BL_DATA, PU IS_BL_VALID, PU UPDT_BL_STATUS |
| VSSL_BL_ITEMS | SELECT, UPDATE | BA_STRG_REQ_ITEMS.BL_ITEM_SEQ.KEY-LISTVAL, BA_STRG_REQ_ITEMS.BL_ITEM_SEQ.WHEN-VALIDATE-ITEM, PU ATTCH_BL_ITEMS, PU CGFK$CHK_BA_STRG_REQ_ITEMS_SRI, PU CGFK$QRY_BA_STRG_REQ_ITEMS_SRI, PU DISP_BL_DATA, PU IS_BL_VALID, PU UPDT_BL_STATUS |
| VSSL_CNTNRS | SELECT | BA_STRG_REQ_ITEMS.BL_ITEM_SEQ.WHEN-VALIDATE-ITEM, PU ATTCH_BL_ITEMS, PU CGFK$CHK_BA_STRG_CNTNRS_BSC_VC, PU CGFK$CHK_BA_STRG_REQ_ITEMS_SRI, PU CGFK$LKP_BA_STRG_CNTNRS_BSC_VC, PU CGFK$QRY_BA_STRG_CNTNRS_BSC_VC, PU CGFK$QRY_BA_STRG_REQ_ITEMS_SRI |
| VSSL_CNTNR_INSPCTS | SELECT | BA_STRG_REQ_ITEMS.BL_ITEM_SEQ.WHEN-VALIDATE-ITEM |
| VSSL_MFSTS | SELECT | BA_STRG_REQ_ITEMS.MFST_NBR2.WHEN-VALIDATE-ITEM, PU CGFK$CHK_BA_STRG_REQ_ITEMS_SRI, PU CGFK$QRY_BA_STRG_REQ_ITEMS_SRI |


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
| CFG_ERROR | MISSING SOURCE | MISSING SOURCE | MISSING SOURCE | MISSING SOURCE | FORM.ON-ERROR, BA_STRG_CNTNRS.STRD_CNTNR_MRK.WHEN-VALIDATE-ITEM | CIC_OLB.olb:CFG_ERROR |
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
| P_CURRENT_ITEM | default (CHAR) / OLB | default/OLB | P_CURRENT_ITEM | FORM.WHEN-TIMER-EXPIRED, PU ADJ_FUNS |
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
| P_REQ_DT | default (CHAR) / OLB | – | – | BA_STRG_REQS.PRE-QUERY |
| P_REQ_NBR | default (CHAR) / OLB | – | – | BA_STRG_REQS.PRE-QUERY, FORM.WHEN-NEW-FORM-INSTANCE |

### 12.1 :GLOBAL variables (34)

| Global | Read in | Written in |
|---|---|---|
| ARRVL_DT | PU SHOW_VSSL_MNFST_LOV | PU SHOW_VSSL_MNFST_LOV |
| ATT_BL | BA_STRG_CNTNRS.WHEN-NEW-BLOCK-INSTANCE, BA_STRG_REQ_ITEMS.WHEN-NEW-BLOCK-INSTANCE | BA_STRG_CNTNRS.WHEN-NEW-BLOCK-INSTANCE, BA_STRG_REQ_ITEMS.WHEN-NEW-BLOCK-INSTANCE, PU ATTCH_BL_ITEMS, PU DETACH_BL_ITEMS, PU INIT_FORM |
| BL_ITEM_SEQ | – | BA_STRG_REQ_ITEMS.BL_ITEM_SEQ.WHEN-VALIDATE-ITEM, BA_STRG_REQ_ITEMS.PRE-DELETE, BA_STRG_REQ_ITEMS.PRE-INSERT |
| BL_NBR | BA_STRG_REQ_ITEMS.BL_SEQ2.KEY-LISTVAL | BA_STRG_REQ_ITEMS.BL_SEQ2.KEY-LISTVAL |
| BL_SEQ | BA_STRG_REQ_ITEMS.BL_SEQ2.KEY-LISTVAL, PU ATTCH_BL_ITEMS, PU DETACH_BL_ITEMS | BA_STRG_REQ_ITEMS.BL_SEQ2.KEY-LISTVAL, BA_STRG_REQ_ITEMS.BL_SEQ2.WHEN-VALIDATE-ITEM, BA_STRG_REQ_ITEMS.PRE-DELETE, BA_STRG_REQ_ITEMS.PRE-INSERT |
| BL_TOT_ITEMS | BA_STRG_REQ_ITEMS.BL_SEQ2.KEY-LISTVAL | BA_STRG_REQ_ITEMS.BL_SEQ2.KEY-LISTVAL |
| BL_TOT_KG_WGT | BA_STRG_REQ_ITEMS.BL_SEQ2.KEY-LISTVAL | BA_STRG_REQ_ITEMS.BL_SEQ2.KEY-LISTVAL |
| CG$HP_HFILE | BA_STRG_CNTNRS.KEY-HELP, BA_STRG_REQS.KEY-HELP, BA_STRG_REQ_ITEMS.KEY-HELP, FORM.KEY-HELP | BA_STRG_CNTNRS.KEY-HELP, BA_STRG_REQS.KEY-HELP, BA_STRG_REQ_ITEMS.KEY-HELP, FORM.KEY-HELP |
| CG$HP_HPATH | BA_STRG_CNTNRS.KEY-HELP, BA_STRG_REQS.KEY-HELP, BA_STRG_REQ_ITEMS.KEY-HELP, FORM.KEY-HELP | FORM.PRE-FORM |
| CG$QUERY_MODE | FORM.KEY-MENU, FORM.ON-POPULATE-DETAILS, FORM.WHEN-NEW-BLOCK-INSTANCE, PU CG$WHEN_NEW_FORM_INSTANCE | PU CG$WHEN_NEW_FORM_INSTANCE |
| CHANGE_CNTNR | BA_STRG_REQ_ITEMS.WHEN-NEW-RECORD-INSTANCE | BA_STRG_REQ_ITEMS.POST-UPDATE, BA_STRG_REQ_ITEMS.WHEN-NEW-RECORD-INSTANCE, PU EXEC_FUNS, PU INIT_FORM |
| CNTNR_DEL | BA_STRG_CNTNRS.WHEN-NEW-RECORD-INSTANCE | BA_STRG_CNTNRS.WHEN-NEW-RECORD-INSTANCE, PU DETACH_BL_ITEMS, PU INIT_FORM |
| CNTNR_INS | BA_STRG_CNTNRS.ON-INSERT, BA_STRG_CNTNRS.WHEN-NEW-RECORD-INSTANCE | BA_STRG_CNTNRS.ON-INSERT, PU ATTCH_BL_ITEMS, PU EXEC_FUNS, PU INIT_FORM |
| CNTNR_TARE_WGT | BA_STRG_CNTNRS.STRD_CNTNR_TARE_WGT.WHEN-VALIDATE-ITEM | BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD.WHEN-VALIDATE-ITEM |
| CNTNR_TYPE | BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD.KEY-LISTVAL | – |
| CNTNR_TYPE_CD | BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD.KEY-LISTVAL | – |
| CURRENT_DT | FORM.WHEN-NEW-FORM-INSTANCE | FORM.WHEN-NEW-FORM-INSTANCE |
| CURRENT_VER | FORM.WHEN-NEW-FORM-INSTANCE | FORM.WHEN-NEW-FORM-INSTANCE |
| CURRENT_VERSION | – | FORM.WHEN-NEW-FORM-INSTANCE |
| EXECUTE_QUERY_NOW | BA_STRG_REQS.STRG_REQ_DT.KEY-NEXT-ITEM | BA_STRG_CNTNRS.PRE-QUERY, BA_STRG_CNTNRS.STRD_CNTNR_SEQ.KEY-NEXT-ITEM, BA_STRG_REQS.PRE-QUERY, BA_STRG_REQS.STRG_REQ_DT.KEY-NEXT-ITEM, BA_STRG_REQS.STRG_REQ_NBR.KEY-NEXT-ITEM, BA_STRG_REQ_ITEMS.PRE-QUERY … (+3) |
| EXIT | TOOLBAR.EXIT.WHEN-BUTTON-PRESSED | – |
| ITEM_SEQ | BA_STRG_REQ_ITEMS.BL_ITEM_SEQ.KEY-LISTVAL | BA_STRG_REQ_ITEMS.BL_ITEM_SEQ.KEY-LISTVAL |
| MFST_DT | PU SHOW_VSSL_MNFST_LOV | PU SHOW_VSSL_MNFST_LOV |
| MFST_NBR | PU SHOW_VSSL_MNFST_LOV | PU SHOW_VSSL_MNFST_LOV |
| MFST_TYPE | – | PU SHOW_VSSL_MNFST_LOV |
| PORT_CD | BA_STRG_REQS.PRE-QUERY, BA_STRG_REQS.STRG_REQ_NBR.KEY-LISTVAL | BA_STRG_REQS.STRG_REQ_DT.KEY-NEXT-ITEM, BA_STRG_REQS.STRG_REQ_NBR.KEY-NEXT-ITEM, PU INIT_FORM, PU SHOW_VSSL_MNFST_LOV |
| STRD_CNTNR_MRK | BA_STRG_REQ_ITEMS.NEW_STRD_CNTNR_SEQ.KEY-LISTVAL | BA_STRG_REQ_ITEMS.NEW_STRD_CNTNR_SEQ.KEY-LISTVAL |
| STRD_CNTNR_SEQ | BA_STRG_CNTNRS.PRE-QUERY, BA_STRG_CNTNRS.STRD_CNTNR_SEQ.KEY-LISTVAL, BA_STRG_REQ_ITEMS.NEW_STRD_CNTNR_SEQ.KEY-LISTVAL, PU SHOW_BA_CNTNR_LOV, PU SHOW_NEW_CNTNR_LOV | BA_STRG_CNTNRS.PRE-QUERY, BA_STRG_CNTNRS.STRD_CNTNR_SEQ.KEY-NEXT-ITEM, BA_STRG_REQ_ITEMS.NEW_STRD_CNTNR_SEQ.KEY-LISTVAL, PU INIT_FORM |
| STRD_ITEM_SEQ | BA_STRG_REQ_ITEMS.PRE-QUERY, BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ.KEY-LISTVAL | BA_STRG_CNTNRS.STRD_CNTNR_SEQ.KEY-LISTVAL, BA_STRG_REQ_ITEMS.PRE-QUERY, BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ.KEY-LISTVAL, BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ.KEY-NEXT-ITEM, PU EXEC_FUNS, PU INIT_FORM … (+1) |
| STRG_REQ_DT | BA_STRG_REQS.PRE-QUERY, BA_STRG_REQS.STRG_REQ_NBR.KEY-LISTVAL | BA_STRG_REQS.STRG_REQ_DT.KEY-NEXT-ITEM, PU INIT_FORM |
| STRG_REQ_NBR | BA_STRG_REQS.PRE-QUERY, BA_STRG_REQS.STRG_REQ_NBR.KEY-LISTVAL | BA_STRG_REQS.STRG_REQ_DT.KEY-NEXT-ITEM, BA_STRG_REQS.STRG_REQ_NBR.KEY-LISTVAL, BA_STRG_REQS.STRG_REQ_NBR.KEY-NEXT-ITEM, PU INIT_FORM |
| SYSTEM_OBJ | PU EXECUTE_FUNCTION | PU EXECUTE_FUNCTION (DEFAULT_VALUE) |
| VSSL_ARBC_NAME | PU SHOW_VSSL_MNFST_LOV | – |
| VYG_NBR | PU SHOW_VSSL_MNFST_LOV | – |

### 12.2 :SYSTEM variables (16)

| Variable | Used in |
|---|---|
| BLOCK_STATUS | FORM.KEY-CLRREC |
| COORDINATION_OPERATION | FORM.ON-CLEAR-DETAILS |
| CURRENT_FORM | TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED |
| CURSOR_BLOCK | BA_STRG_CNTNRS.PORT_CD.KEY-LISTVAL, BA_STRG_CNTNRS.STRD_CNTNR_GDS_WGT.KEY-LISTVAL, BA_STRG_CNTNRS.STRD_CNTNR_MRK.KEY-LISTVAL, BA_STRG_CNTNRS.STRD_CNTNR_SEQ.KEY-LISTVAL, BA_STRG_CNTNRS.STRD_CNTNR_TARE_WGT.KEY-LISTVAL, BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD.KEY-LISTVAL … (+57) |
| CURSOR_ITEM | BA_STRG_CNTNRS.PORT_CD.KEY-LISTVAL, BA_STRG_CNTNRS.STRD_CNTNR_GDS_WGT.KEY-LISTVAL, BA_STRG_CNTNRS.STRD_CNTNR_MRK.KEY-LISTVAL, BA_STRG_CNTNRS.STRD_CNTNR_MRK.WHEN-VALIDATE-ITEM, BA_STRG_CNTNRS.STRD_CNTNR_SEQ.KEY-LISTVAL, BA_STRG_CNTNRS.STRD_CNTNR_TARE_WGT.KEY-LISTVAL … (+64) |
| CURSOR_RECORD | BA_STRG_CNTNRS.PORT_CD.KEY-LISTVAL, BA_STRG_CNTNRS.STRD_CNTNR_GDS_WGT.KEY-LISTVAL, BA_STRG_CNTNRS.STRD_CNTNR_MRK.KEY-LISTVAL, BA_STRG_CNTNRS.STRD_CNTNR_SEQ.KEY-LISTVAL, BA_STRG_CNTNRS.STRD_CNTNR_TARE_WGT.KEY-LISTVAL, BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD.KEY-LISTVAL … (+54) |
| CURSOR_VALUE | BA_STRG_CNTNRS.STRD_CNTNR_MRK.WHEN-VALIDATE-ITEM, BA_STRG_CNTNRS.STRG_REQ_DT.WHEN-VALIDATE-ITEM, BA_STRG_CNTNRS.VSSL_MFST_DT.WHEN-VALIDATE-ITEM, BA_STRG_REQS.STRG_REQ_DT.WHEN-VALIDATE-ITEM, BA_STRG_REQ_ITEMS.ARRVL_DT.WHEN-VALIDATE-ITEM, BA_STRG_REQ_ITEMS.MFST_DT2.WHEN-VALIDATE-ITEM … (+2) |
| FORM_STATUS | FORM.KEY-CLRFRM, TOOLBAR.SAVE.WHEN-BUTTON-PRESSED |
| MASTER_BLOCK | FORM.ON-CLEAR-DETAILS |
| MESSAGE_LEVEL | PU CNTNR_UNPACK, PU EXEC_FUNS, PU MOVE_ALL_CNTNR_ITEMS |
| MODE | BA_STRG_CNTNRS.PORT_CD.KEY-LISTVAL, BA_STRG_CNTNRS.STRD_CNTNR_GDS_WGT.KEY-LISTVAL, BA_STRG_CNTNRS.STRD_CNTNR_MRK.KEY-LISTVAL, BA_STRG_CNTNRS.STRD_CNTNR_SEQ.KEY-LISTVAL, BA_STRG_CNTNRS.STRD_CNTNR_TARE_WGT.KEY-LISTVAL, BA_STRG_CNTNRS.STRD_CNTNR_TYPE_CD.KEY-LISTVAL … (+56) |
| RECORD_STATUS | BA_STRG_CNTNRS.VC_CNTNR_RMRKS.WHEN-VALIDATE-ITEM, BA_STRG_CNTNRS.WHEN-NEW-RECORD-INSTANCE, BA_STRG_REQ_ITEMS.WHEN-NEW-RECORD-INSTANCE |
| TAB_NEW_PAGE | FORM.WHEN-TAB-PAGE-CHANGED |
| TRIGGER_BLOCK | FORM.KEY-CLRREC, FORM.KEY-CQUERY, FORM.ON-CLEAR-DETAILS |
| TRIGGER_ITEM | BA_STRG_CNTNRS.STRD_CNTNR_MRK.WHEN-VALIDATE-ITEM, BA_STRG_CNTNRS.STRG_REQ_DT.WHEN-VALIDATE-ITEM, BA_STRG_CNTNRS.VSSL_MFST_DT.WHEN-VALIDATE-ITEM, BA_STRG_REQS.STRG_REQ_DT.WHEN-VALIDATE-ITEM, BA_STRG_REQ_ITEMS.ARRVL_DT.WHEN-VALIDATE-ITEM, BA_STRG_REQ_ITEMS.MFST_DT2.WHEN-VALIDATE-ITEM … (+2) |
| TRIGGER_RECORD | BA_STRG_CNTNRS.POST-QUERY, BA_STRG_REQS.POST-QUERY, BA_STRG_REQ_ITEMS.POST-QUERY |


## 13. Menu & Security

### 13.1 Menu and functions

| Property | Value |
|---|---|
| Menu module | `CIC_MENU`; no menu parameter is read |
| Callers | SPSS4120 function `OPEN_OUT_ITEMS` (`SPSS4120.CALL_FUNCTION` → page 4140 with `P4140_MODULE_ID`, `P4140_P_PORT_CD`, `P4140_P_REQ_NBR`, `P4140_P_REQ_DT`) |
| Functions (TMPLT / EXEC_FUNS) | `CNTNR_UNPACK`, `ADD_NEW_CNTNR`, `MV_ALL_ITEMS_TO_NEW_CNTNR`, `MV_ITEM_TO_NEW_CNTNR` (`ADJ_FUNS` enables them by request status and current record) |
| Security | the rights come from the f345 Page Functions list / application privileges; the grids are query only for request status 4 / 6 |

## 14. Risk Assessment

| # | Risk | Location | Level | Reason | Proposed APEX approach |
|---|---|---|---|---|---|
| 1 | Header fixed by caller parameters; `P0_PAGE_PK` is shared by all pages | BA_STRG_REQS.PRE-QUERY | Low | a key left by another page could open a wrong record | `SPSS4140.PARAMETERS_ENTRY` recomputes `P0_PAGE_PK` on every load |
| 2 | Custom DML: one inserted row attaches a whole BL (one row per BL item, containers copied), one deleted row detaches the whole BL | BA_STRG_REQ_ITEMS.ON-INSERT / ON-DELETE, ATTCH_BL_ITEMS, DETACH_BL_ITEMS | High | the grid row is not the stored row | `BA_STRG_REQ_ITEMS_SAVE_ROW` runs the attach / detach (D5) |
| 3 | BL / item side effects inside a grid row (BL data, first item, item values) | WHEN-VALIDATE-ITEM of BL_SEQ2, BL_ITEM_SEQ, STRD_CNTNR_TYPE_CD | Medium | FOS cannot return grid columns | column DAs with native *Execute Server-side Code* (`ig_column_action`) + Popup LOV Additional Outputs |
| 4 | LOV forms returning several `:GLOBAL` values | MFST_NBR2, BL_SEQ2, BL_ITEM_SEQ, alternate container | Medium | CALL_FORM | grid Popup LOVs on LOV_APX 024 with Additional Outputs and cascading parents |
| 5 | Side-menu functions on the current record of either grid; `ADJ_FUNS` enables / disables them | EXEC_FUNS, ADJ_FUNS | Medium | no current-record concept on the server | selection-change DAs fill page items; `SPSS4140.CHECK_FUNCTION` checks the rules at run time (D8) |
| 6 | Query-only grids for request status 4 / 6; containers of status <> 3 read only | WHEN-NEW-RECORD-INSTANCE / POST-QUERY | Low | per-record properties | column read-only conditions + refusals in the row saves |

## 15. Open Questions / Missing Sources

| # | Open question / missing source | Status (2026-12-05) | Why it matters | Needed from |
|---|---|---|---|---|
| 1 | LOV forms `LOV_BA_STRG_REQS` / `LOV_BA_STRG_ITEMS` (re-query of another request / one item) | not converted (D2, D4): the request comes from SPSS4120 | – | business confirmation |
| 2 | SC_SYSTEM_OBJECTS row of the OPEN_OUT_ITEMS module with `SYS_OS_FILE_NAME = 'SPSS4140'` (= APEX page name) | needed by SPSS4120 `CALL_FUNCTION` to find page 4140 | OPEN_OUT_ITEMS | administrators |
| 3 | `ACTIVITY_DB.ADD_ACTIVITY`, `STR_DB.GETARBMSG` (messages of system 18) | database packages, used as in SPSS4120 / SPSS4130 | activity log, Arabic texts | DBA (grants) |
| 4 | The APEX texts of D10 (manifest type check, function pre-conditions) | written in Arabic in the package, no Forms message | user messages | business confirmation |
| 5 | NIB library frame triggers | not converted (frame behaviour = f345 shell) | – | – |
