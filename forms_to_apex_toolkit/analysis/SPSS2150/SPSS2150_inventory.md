# SPSS2150 – Inventory & Migration Risk Assessment

## 1. Summary

- **Form:** SPSS2150 (Designer module, title `SPSS2150_PROD`): container closing requests (ملف طلبات اغلاق حاويات). The single-record block `CNTNR_CLOSING` (Insert / Delete Allowed = false, query on entry, ORDER BY port_cd, cntnr_closing_isn) shows one request (port, request number / date, container mark, status, shipping agent, last open manifest of the container, request / reject reasons); the customs officer accepts (2) or rejects (3) a request still معروض على الجمرك (1). PRE-UPDATE closes the container when accepted (VSSL_CNTNRS.CNTNR_STA_CD = 2 + container movements DM-364B) and sends the answer to Tabadul (SEA_SHPMT.CNTNR_CLOSE_RESPONSE). The read-only block `CNTNR_CLOSING_DOC` (5 rows) lists the documents of the request; SHOW_DOC_BTN opens a file on the client (HOST). EXEC_FUNS / ADJ_FUNS are empty: no side-menu function.
- **Source:** `forms/SPSS/SPSS2150_fmb.xml` (frmf2xml output, 303 KB)
- **Target:** Oracle APEX 21.2 on Oracle Database 12.1.0.2, application **203530** (SPSS, built from f345), CLAUDE.md §4b, §4c
**Complexity: SIMPLE–MEDIUM** · **business logic: MEDIUM** (status rules, container close + movements, Tabadul call) · **Effort ESTIMATE: 1 developer-day** (converted 2026-11-30, not compiled / imported)

### 1.1 Counts

| Object | Count | Notes |
|---|---|---|
| Blocks | 6 | 2 base-table: `CNTNR_CLOSING` (single record, query / update), `CNTNR_CLOSING_DOC` (5 rows, query only); OLB frame TITLE, EDI_MSG, LSIDE, TOOLBAR |
| Items | 102 | CNTNR_CLOSING 17 (3 LOV buttons, 6 non-database), CNTNR_CLOSING_DOC 5, frame 80 |
| Triggers | 246 (81 with code; 1,758 lines / 1,064 active) | mostly OLB frame triggers / Designer KEY-LISTVAL guards; business: POST-QUERY, PRE-UPDATE, PRE-RECORD, CLOSING_REQ_STAT.WHEN-LIST-CHANGED, CNTNR_CLOSING_DT.WHEN-VALIDATE-ITEM, PORT_CD / REP_NBR WHEN-VALIDATE-ITEM, SHOW_DOC_BTN.WHEN-BUTTON-PRESSED |
| Program units | 34 (3,032 lines / 2,335 active) | business: UPD_VSSL_CNTNRS, SEND_TO_TABADUL, DO_RECORD_UN_UPDATABLE, DIS_ENA_REJECT_REASON, OPEN_FROM_DOS; LOV callers CALL_PORTS_LOV / CALL_ISN_LOV / CALL_REP_LOV (+ unused CALL_STATS_VHCL_LOV / CALL_DCLTN_VHCL_LOV) of CALL_GENERAL_LOV (≈ 350 lines each, mostly parameter boilerplate) |
| Relations | 0 | CNTNR_CLOSING_DOC joined by Designer (JOIN CONDITION PORT_CD / CNTNR_CLOSING_ISN) |
| LOVs / record groups | 1 / 1 | `CGFK$CNTNR_CLOSING_PORT_CD` (not used: KEY-LISTVAL calls CALL_PORTS_LOV); list CLOSING_REQ_STAT from CG_REF_CODES |
| Canvases / Windows | 5 / 1 | CG$PAGE_1 + OLB frame canvases |
| Module parameters | 21 | frame parameters only (no caller parameter) |
| Alerts / visual attributes | 10 / 51 | OLB alerts |
| Attached libraries | 17 | CIC_LIB (NIB, HIJDATE, INTRFACE, STR), TMPLT (OLB frame) |

### 1.2 Complexity rubric

| Metric | Value | Category |
|---|---|---|
| Data blocks | 2 base-table | Simple |
| Triggers | ≈ 8 with business code | Simple |
| Lines of PL/SQL | ≈ 150 business lines | Medium |
| Master–detail | Designer join (no Forms relation) | Simple |
| Called forms / libraries | general LOV form (CALL_FORM), SEA_SHPMT, GNRL | Medium |
| Special features | Hijri dates, Tabadul call, HOST to open a file | Medium |

## 2. Module header

| Property | Value |
|---|---|
| Form name | SPSS2150 |
| Title | SPSS2150_PROD |
| First navigation block | CNTNR_CLOSING |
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
  SPSS2150

MODIFIED
  APPDEV248       16/06/26  11:25 created by Form Generator for
                                  Form Builder Version 6.0.3.11.0

Repository APPLICATION SYSTEM
  SEA&DRY_SHPMT Version 1

PURPOSE
  .

MODULE DESCRIPTION


MODULE NOTES



TABLE USAGES
  BASE   CNTNR_CLOSING                 SEL     UPD
  BASE   CNTNR_CLOSING_DOC             SEL

WARNINGS - 16/06/26  11:25
  01280: display length = 14, item length = 4;
  01001: No PL/SQL block text for button item
         CNTNR_CLOSING.PORT_LOV_BTN; Button has no functionality.
  01242: CNTNR_CLOSING. enabled and navigable to allow scrolling on
         queried values
  01280: display length = 14, item length = 5;
  01001: No PL/SQL block text for button item
         CNTNR_CLOSING.ISN_LOV_BTN; Button has no functionality.
  01196: Column Usage CNTNR_CLOSING.CNTNR_CLOSING_DT has display
         length 13 but format of length 10
  01242: CNTNR_CLOSING.CNTNR_MRK enabled and navigable to allow
         scrolling on queried values
  01280: display length = 14, item length = 11;
  01001: No PL/SQL block text for button item
         CNTNR_CLOSING.REP_LOV_BTN; Button has no functionality.
  01242: CNTNR_CLOSING. enabled and navigable to allow scrolling on
         queried values
  01242: CNTNR_CLOSING. enabled and navigable to allow scrolling on
         queried values
  01196: Column Usage CNTNR_CLOSING. has display length 12 but
         format of length 10
  01242: CNTNR_CLOSING. enabled and navigable to allow scrolling on
         queried values
  01280: display length = 69, item length = 60;
  01280: display length = 69, item length = 60;
  01280: display length = 10, item length = 3;
  01001: No PL/SQL block text for button item
         CNTNR_CLOSING_DOC.SHOW_DOC_BTN; Button has no
         functionality.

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
| CNTNR_CLOSING | CNTNR_CLOSING | same as query source (default) | base-table | default/OLB | 4 | – | order by port_cd,cntnr_closing_isn | false | default/OLB | false | default/OLB | CG$PAGE_1 | cic_olb.olb:CGSO$BLOCK |
| CNTNR_CLOSING_DOC | CNTNR_CLOSING_DOC | same as query source (default) | base-table | 5 | 8 | – | – | false | false | false | default/OLB | CG$PAGE_1 | cic_olb.olb:CGSO$BLOCK_MR |

Block `CNTNR_CLOSING` comment (decoded):

```text
*******************************************************************

BLOCK NAME
  CNTNR_CLOSING

TABLE COMMENT
  ملف طلبات اغلاق حاويات

TABLE USAGES
  BASE   CNTNR_CLOSING                 SEL     UPD
  ...    PORT_CD                       SEL
  ...    CNTNR_CLOSING_ISN             SEL
  ...    CNTNR_CLOSING_DT              SEL     UPD
  ...    CNTNR_MRK                     SEL
  ...    CLOSING_REQ_STAT              SEL     UPD
  ...    REP_NBR                       SEL
  ...    REQ_REASON                    SEL     UPD NUL
  ...    REQ_REJECT_REASON             SEL     UPD NUL

TUI DESCRIPTION


*******************************************************************
```

Block `CNTNR_CLOSING_DOC` comment (decoded):

```text
*******************************************************************

BLOCK NAME
  CNTNR_CLOSING_DOC

TABLE COMMENT
  مستندات طلب اغلاق حاوية

TABLE USAGES
  BASE   CNTNR_CLOSING_DOC             SEL
  ...    PORT_CD                       SEL
  ...    CNTNR_CLOSING_ISN             SEL
  ...    DOC_SEQ                       SEL
  ...    DOC_PATH                      SEL

JOIN CONDITION
  CNTNR_CLOSING_DOC.PORT_CD = CNTNR_CLOSING.PORT_CD
  CNTNR_CLOSING_DOC.CNTNR_CLOSING_ISN = CNTNR_CLOSING.CNTNR_CLOSING_ISN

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

### 4.5 Block `CNTNR_CLOSING` (17 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | UPD_REASON_FLAG | – | CGSO$NUMBER_MD | – | – | – | false | false | – | – | – | – | false | false/false/false | – | – | – |
| 2 | PORT_CD | – | CGSO$CHAR_ARB | Number | 4 | PORT_CD | – | false | CGFK$CNTNR_CLOSING_PORT_CD | – | – | CG$PAGE_1 | – | false/false/· | رمز الجمرك | – | Enter value for رمز الجمرك - list of values available |
| 3 | PORT_LOV_BTN | – | CGSO$LOV_BUT | – | 2 | – | false | true | – | – | – | CG$PAGE_1 | – | – | – | – | – |
| 4 | PORT_NAME | – | CGSO$CHAR_ARB_DO | – | – | – | false | false | – | – | – | CG$PAGE_1 | – | – | – | – | Enter value for |
| 5 | CNTNR_CLOSING_ISN | – | CGSO$CHAR_ARB | Number | 5 | CNTNR_CLOSING_ISN | – | false | – | – | – | CG$PAGE_1 | – | false/false/· | رقم الطلب | – | Enter value for رقم الطلب |
| 6 | ISN_LOV_BTN | – | CGSO$LOV_BUT | – | 2 | – | false | true | – | – | – | CG$PAGE_1 | – | – | – | – | – |
| 7 | CNTNR_CLOSING_DT | – | CGSO$HDATE_ARB | – | – | CNTNR_CLOSING_DT | – | true | – | – | MI-MM-YYYY | CG$PAGE_1 | – | false/·/· | تاريخ الطلب | – | Enter value for تاريخ الطلب |
| 8 | CNTNR_MRK | – | CGSO$CHAR_ARB | – | 25 | CNTNR_MRK | – | false | – | – | – | CG$PAGE_1 | – | false/false/· | رقم الحاوية | – | Enter value for رقم الحاوية |
| 9 | CLOSING_REQ_STAT | List Item | CGSO$CHAR_ARB | – | 240 | CLOSING_REQ_STAT | – | true | – | 1 | – | CG$PAGE_1 | – | false/·/· | حالة الطلب | – | 1=معروض على الجمرك; 2=مقبول ومنهي; 3=مرفوض |
| 10 | REP_NBR | – | CGSO$CHAR_ARB | Number | 11 | REP_NBR | – | false | – | – | – | CG$PAGE_1 | – | false/false/· | وكيل الشحن | – | Enter value for وكيل الشحن |
| 11 | REP_LOV_BTN | – | CGSO$LOV_BUT | – | 2 | – | false | true | – | – | – | CG$PAGE_1 | – | – | – | – | – |
| 12 | REP_NAME | – | CGSO$CHAR_ARB_DO | – | – | – | false | false | – | – | – | CG$PAGE_1 | – | – | – | – | Enter value for |
| 13 | MFST_NBR | – | CGSO$CHAR_ARB | Number | – | – | false | false | – | – | – | CG$PAGE_1 | – | false/false/false | رقم المانفيست | – | Enter value for رقم المانفيست |
| 14 | MFST_DT | – | CGSO$HDATE_ARB | – | – | – | false | false | – | – | MI-MM-YYYY | CG$PAGE_1 | – | false/false/false | تاريخ المانفيست | – | Enter value for تاريخ المانفيست |
| 15 | MFST_TYPE | – | CGSO$CHAR_ARB | Number | – | – | false | false | – | – | – | CG$PAGE_1 | – | false/false/false | نوع المانفيست | – | Enter value for نوع المانفيست |
| 16 | REQ_REASON | – | CGSO$CHAR | – | 60 | REQ_REASON | – | – | – | – | – | CG$PAGE_1 | – | false/·/· | سبب طلب الاغلاق | – | Enter value for سبب طلب الاغلاق |
| 17 | REQ_REJECT_REASON | – | CGSO$CHAR | – | 60 | REQ_REJECT_REASON | – | – | – | – | – | CG$PAGE_1 | – | false/·/· | سبب رفض الطلب | – | Enter value for سبب رفض الطلب |

### 4.6 Block `CNTNR_CLOSING_DOC` (5 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | PORT_CD | – | CGSO$NUMBER_MR_MD | – | 4 | PORT_CD | – | false | – | – | – | – | false | false/false/false | Port Cd | CNTNR_CLOSING.PORT_CD | – |
| 2 | CNTNR_CLOSING_ISN | – | CGSO$NUMBER_MR_MD | – | 5 | CNTNR_CLOSING_ISN | – | false | – | – | – | – | false | false/false/false | Closing Isn | CNTNR_CLOSING.CNTNR_CLOSING_ISN | – |
| 3 | DOC_SEQ | – | CGSO$CHAR_ARB | Number | 3 | DOC_SEQ | – | false | – | – | – | CG$PAGE_1 | – | false/false/· | رقم الملف | – | Enter value for رقم الملف |
| 4 | SHOW_DOC_BTN | Push Button | CGSO$CHAR_ARB | – | 10 | – | false | false | – | – | – | CG$PAGE_1 | – | – | عرض المستند | – | Enter value for عرض المستند |
| 5 | DOC_PATH | – | CGSO$CHAR_MR_MD | – | 240 | DOC_PATH | – | false | – | – | – | – | false | false/false/false | Doc Path | – | – |


## 5. Relations (master–detail)

**None.** The XML contains 0 `<Relation>` elements. Base-table block(s): `CNTNR_CLOSING`, `CNTNR_CLOSING_DOC`; the other 4 are control blocks.

## 6. Triggers


### 6.0 Trigger index

| # | Level | Owner | Trigger | Lines (total / active) | Exec. hierarchy | Source | Program units called |
|---|---|---|---|---|---|---|---|
| 1 | Form | FORM | KEY-EDIT | 21 / 1 | default (Override) | XML | – |
| 2 | Form | FORM | KEY-DUPREC | 10 / 1 | default (Override) | XML | – |
| 3 | Form | FORM | PRE-FORM | 40 / 13 | default (Override) | XML | SET_VERSION |
| 4 | Form | FORM | WHEN-NEW-FORM-INSTANCE | 144 / 11 | default (Override) | XML | CG$WHEN_NEW_FORM_INSTANCE |
| 5 | Form | FORM | WHEN-WINDOW-ACTIVATED | 29 / 1 | default (Override) | XML | – |
| 6 | Form | FORM | KEY-ENTQRY | 46 / 1 | default (Override) | XML | – |
| 7 | Form | FORM | ON-ERROR | 39 / 1 | default (Override) | XML | – |
| 8 | Form | FORM | ON-MESSAGE | 34 / 1 | default (Override) | XML | – |
| 9 | Form | FORM | KEY-CLRBLK | 19 / 1 | default (Override) | XML | – |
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
| 22 | Form | FORM | KEY-EXEQRY | 14 / 1 | default (Override) | XML | – |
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
| 210 | Block | CNTNR_CLOSING | ON-ERROR | 86 / 64 | default (Override) | XML | CGTE$CHECK_CONSTRAINT_VIO |
| 211 | Block | CNTNR_CLOSING | KEY-HELP | 18 / 16 | default (Override) | XML | – |
| 212 | Block | CNTNR_CLOSING | POST-QUERY | 42 / 38 | default (Override) | XML | – |
| 213 | Block | CNTNR_CLOSING | PRE-INSERT | 3 / 3 | default (Override) | XML | UPD_VSSL_CNTNRS |
| 214 | Block | CNTNR_CLOSING | PRE-RECORD | 4 / 4 | default (Override) | XML | DIS_ENA_REJECT_REASON, DO_RECORD_UN_UPDATABLE |
| 215 | Block | CNTNR_CLOSING | PRE-UPDATE | 4 / 4 | default (Override) | XML | SEND_TO_TABADUL, UPD_VSSL_CNTNRS |
| 216 | Item | CNTNR_CLOSING.UPD_REASON_FLAG | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 217 | Item | CNTNR_CLOSING.PORT_CD | KEY-LISTVAL | 38 / 35 | default (Override) | XML | CALL_PORTS_LOV |
| 218 | Item | CNTNR_CLOSING.PORT_CD | KEY-NEXT-ITEM | 7 / 7 | default (Override) | XML | – |
| 219 | Item | CNTNR_CLOSING.PORT_CD | WHEN-VALIDATE-ITEM | 14 / 14 | default (Override) | XML | – |
| 220 | Item | CNTNR_CLOSING.PORT_LOV_BTN | WHEN-BUTTON-PRESSED | 7 / 5 | default (Override) | XML | – |
| 221 | Item | CNTNR_CLOSING.PORT_NAME | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 222 | Item | CNTNR_CLOSING.CNTNR_CLOSING_ISN | KEY-LISTVAL | 37 / 35 | default (Override) | XML | CALL_ISN_LOV |
| 223 | Item | CNTNR_CLOSING.CNTNR_CLOSING_ISN | KEY-NEXT-ITEM | 7 / 7 | default (Override) | XML | – |
| 224 | Item | CNTNR_CLOSING.ISN_LOV_BTN | WHEN-BUTTON-PRESSED | 7 / 5 | default (Override) | XML | – |
| 225 | Item | CNTNR_CLOSING.CNTNR_CLOSING_DT | KEY-LISTVAL | 26 / 25 | default (Override) | XML | – |
| 226 | Item | CNTNR_CLOSING.CNTNR_CLOSING_DT | KEY-F4 | 26 / 25 | default (Override) | XML | – |
| 227 | Item | CNTNR_CLOSING.CNTNR_CLOSING_DT | WHEN-VALIDATE-ITEM | 14 / 12 | default (Override) | XML | – |
| 228 | Item | CNTNR_CLOSING.CNTNR_MRK | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 229 | Item | CNTNR_CLOSING.CLOSING_REQ_STAT | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 230 | Item | CNTNR_CLOSING.CLOSING_REQ_STAT | WHEN-LIST-CHANGED | 3 / 3 | default (Override) | XML | DIS_ENA_REJECT_REASON |
| 231 | Item | CNTNR_CLOSING.REP_NBR | KEY-LISTVAL | 37 / 35 | default (Override) | XML | CALL_REP_LOV |
| 232 | Item | CNTNR_CLOSING.REP_NBR | KEY-NEXT-ITEM | 7 / 7 | default (Override) | XML | – |
| 233 | Item | CNTNR_CLOSING.REP_NBR | WHEN-VALIDATE-ITEM | 15 / 15 | default (Override) | XML | – |
| 234 | Item | CNTNR_CLOSING.REP_LOV_BTN | WHEN-BUTTON-PRESSED | 7 / 5 | default (Override) | XML | – |
| 235 | Item | CNTNR_CLOSING.REP_NAME | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 236 | Item | CNTNR_CLOSING.MFST_NBR | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 237 | Item | CNTNR_CLOSING.MFST_DT | KEY-LISTVAL | 26 / 25 | default (Override) | XML | – |
| 238 | Item | CNTNR_CLOSING.MFST_DT | KEY-F4 | 26 / 25 | default (Override) | XML | – |
| 239 | Item | CNTNR_CLOSING.MFST_DT | WHEN-VALIDATE-ITEM | 14 / 12 | default (Override) | XML | – |
| 240 | Item | CNTNR_CLOSING.MFST_TYPE | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 241 | Block | CNTNR_CLOSING_DOC | ON-ERROR | 59 / 40 | default (Override) | XML | CGTE$CHECK_CONSTRAINT_VIO |
| 242 | Block | CNTNR_CLOSING_DOC | KEY-HELP | 18 / 16 | default (Override) | XML | – |
| 243 | Item | CNTNR_CLOSING_DOC.DOC_SEQ | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 244 | Item | CNTNR_CLOSING_DOC.SHOW_DOC_BTN | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 245 | Item | CNTNR_CLOSING_DOC.SHOW_DOC_BTN | WHEN-BUTTON-PRESSED | 5 / 5 | default (Override) | XML | OPEN_FROM_DOS |
| 246 | Item | CNTNR_CLOSING_DOC.DOC_PATH | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |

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
- Program units (form): SET_VERSION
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
	set_version;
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
- Lines: 144 total / 11 active (non-blank, non-comment)
- Built-ins: –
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
- Lines: 46 total / 1 active (non-blank, non-comment)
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
- Lines: 19 total / 1 active (non-blank, non-comment)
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
- Lines: 14 total / 1 active (non-blank, non-comment)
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

#### CNTNR_CLOSING · ON-ERROR

- Level: Block · Owner: `CNTNR_CLOSING` · Execution hierarchy: default (Override)
- Lines: 86 total / 64 active (non-blank, non-comment)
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
        Des$Form_errors.PUSH(server_msg, 'I', 'OFG', 0);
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

#### CNTNR_CLOSING · KEY-HELP

- Level: Block · Owner: `CNTNR_CLOSING` · Execution hierarchy: default (Override) · Fire in query: true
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

#### CNTNR_CLOSING · POST-QUERY

- Level: Block · Owner: `CNTNR_CLOSING` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 42 total / 38 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
	SELECT port_name
	INTO :port_name
	FROM sd_ports
	WHERE port_cd = :cntnr_closing.port_cd
	;
EXCEPTION
	WHEN OTHERS THEN
	NULL;
END;

BEGIN
	SELECT REP_name
	INTO :REP_name
	FROM REPS
	WHERE port_cd = :cntnr_closing.port_cd
	  AND rep_nbr = :rep_nbr
	;
EXCEPTION
	WHEN OTHERS THEN
	NULL;
END;

DECLARE
	CURSOR c_mfst IS
		SELECT VSC.MFST_NBR,VSC.MFST_DT,VSC.MFST_TYPE
		FROM VSSL_CNTNRS VSC
		WHERE NVL(VSC.CNTNR_STA_CD,0) = 0
		  AND VSC.PORT_CD = :cntnr_closing.PORT_CD
		  AND VSC.CNTNR_MRK = :cntnr_closing.CNTNR_MRK
		ORDER BY VSC.mfst_dt DESC
	;
BEGIN
	FOR i IN c_mfst LOOP
		:MFST_NBR 	:= i.MFST_NBR;
		:MFST_DT	:= i.MFST_DT;
		:MFST_TYPE 	:= i.MFST_TYPE;
		EXIT;
	END LOOP;
END;

--SHOW_IMAGE;
```

#### CNTNR_CLOSING · PRE-INSERT

- Level: Block · Owner: `CNTNR_CLOSING` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 3 total / 3 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): UPD_VSSL_CNTNRS
- Library / DB package calls: –

```plsql
BEGIN
	upd_vssl_cntnrs;
END;
```

#### CNTNR_CLOSING · PRE-RECORD

- Level: Block · Owner: `CNTNR_CLOSING` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 4 total / 4 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): DIS_ENA_REJECT_REASON, DO_RECORD_UN_UPDATABLE
- Library / DB package calls: –

```plsql
BEGIN
	dis_ena_reject_reason;
	do_record_un_updatable;
END;
```

#### CNTNR_CLOSING · PRE-UPDATE

- Level: Block · Owner: `CNTNR_CLOSING` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 4 total / 4 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): SEND_TO_TABADUL, UPD_VSSL_CNTNRS
- Library / DB package calls: –

```plsql
BEGIN
	upd_vssl_cntnrs;
	send_to_tabadul;
END;
```

#### CNTNR_CLOSING_DOC · ON-ERROR

- Level: Block · Owner: `CNTNR_CLOSING_DOC` · Execution hierarchy: default (Override) · Fire in query: true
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
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(35, 'Query of <p1> must be in context of <p2>', 'Cntnr Closing Doc','ملف طلبات اغلاق حاويات' ), 'E', 'OFG', 35);
      Des$Form_errors.RAISE_FAILURE;
    ELSIF (err_code = 41106) THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(36, 'Insert of <p1> must be in context of <p2>', 'Cntnr Closing Doc','ملف طلبات اغلاق حاويات' ), 'E', 'OFG', 36);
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

#### CNTNR_CLOSING_DOC · KEY-HELP

- Level: Block · Owner: `CNTNR_CLOSING_DOC` · Execution hierarchy: default (Override) · Fire in query: true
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

#### CNTNR_CLOSING.UPD_REASON_FLAG · KEY-LISTVAL

- Level: Item · Owner: `CNTNR_CLOSING.UPD_REASON_FLAG` · Execution hierarchy: default (Override)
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

#### CNTNR_CLOSING.PORT_CD · KEY-LISTVAL

- Level: Item · Owner: `CNTNR_CLOSING.PORT_CD` · Execution hierarchy: default (Override)
- Lines: 38 total / 35 active (non-blank, non-comment)
- Built-ins: GET_BLOCK_PROPERTY, GET_ITEM_PROPERTY, GET_RECORD_PROPERTY, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CALL_PORTS_LOV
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
	call_ports_lov;
	--call_STATS_vhcl_lov;
END;
```

#### CNTNR_CLOSING.PORT_CD · KEY-NEXT-ITEM

- Level: Item · Owner: `CNTNR_CLOSING.PORT_CD` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 7 total / 7 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM, NEXT_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
	IF :CNTNR_CLOSING.PORT_CD IS NULL THEN
		GO_ITEM('CNTNR_CLOSING.PORT_CD');
		DO_KEY('LIST_VALUES');
	END IF;
	NEXT_ITEM;
END;
```

#### CNTNR_CLOSING.PORT_CD · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `CNTNR_CLOSING.PORT_CD` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 14 total / 14 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
	IF :system.record_status <> 'QUERY' THEN
		BEGIN
			SELECT port_name
			INTO :port_name
			FROM sd_ports
			WHERE port_cd = :cntnr_closing.port_cd
			;
		EXCEPTION
			WHEN OTHERS THEN
			NULL;
		END;
	END IF;
END;
```

#### CNTNR_CLOSING.PORT_LOV_BTN · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `CNTNR_CLOSING.PORT_LOV_BTN` · Execution hierarchy: default (Override)
- Lines: 7 total / 5 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
NULL;

BEGIN
	GO_ITEM('CNTNR_CLOSING.PORT_CD');
	DO_KEY('LIST_VALUES');
END;
```

#### CNTNR_CLOSING.PORT_NAME · KEY-LISTVAL

- Level: Item · Owner: `CNTNR_CLOSING.PORT_NAME` · Execution hierarchy: default (Override)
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

#### CNTNR_CLOSING.CNTNR_CLOSING_ISN · KEY-LISTVAL

- Level: Item · Owner: `CNTNR_CLOSING.CNTNR_CLOSING_ISN` · Execution hierarchy: default (Override)
- Lines: 37 total / 35 active (non-blank, non-comment)
- Built-ins: GET_BLOCK_PROPERTY, GET_ITEM_PROPERTY, GET_RECORD_PROPERTY, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CALL_ISN_LOV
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
	call_isn_lov;
END;
```

#### CNTNR_CLOSING.CNTNR_CLOSING_ISN · KEY-NEXT-ITEM

- Level: Item · Owner: `CNTNR_CLOSING.CNTNR_CLOSING_ISN` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 7 total / 7 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM, NEXT_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
	IF :CNTNR_CLOSING.CNTNR_CLOSING_ISN IS NULL THEN
		GO_ITEM('CNTNR_CLOSING.CNTNR_CLOSING_ISN');
		DO_KEY('LIST_VALUES');
	END IF;
	NEXT_ITEM;
END;
```

#### CNTNR_CLOSING.ISN_LOV_BTN · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `CNTNR_CLOSING.ISN_LOV_BTN` · Execution hierarchy: default (Override)
- Lines: 7 total / 5 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
NULL;

BEGIN
	GO_ITEM('CNTNR_CLOSING.CNTNR_CLOSING_ISN');
	DO_KEY('LIST_VALUES');
END;
```

#### CNTNR_CLOSING.CNTNR_CLOSING_DT · KEY-LISTVAL

- Level: Item · Owner: `CNTNR_CLOSING.CNTNR_CLOSING_DT` · Execution hierarchy: default (Override)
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

#### CNTNR_CLOSING.CNTNR_CLOSING_DT · KEY-F4

- Level: Item · Owner: `CNTNR_CLOSING.CNTNR_CLOSING_DT` · Execution hierarchy: default (Override)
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

#### CNTNR_CLOSING.CNTNR_CLOSING_DT · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `CNTNR_CLOSING.CNTNR_CLOSING_DT` · Execution hierarchy: default (Override)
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

#### CNTNR_CLOSING.CNTNR_MRK · KEY-LISTVAL

- Level: Item · Owner: `CNTNR_CLOSING.CNTNR_MRK` · Execution hierarchy: default (Override)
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

#### CNTNR_CLOSING.CLOSING_REQ_STAT · KEY-LISTVAL

- Level: Item · Owner: `CNTNR_CLOSING.CLOSING_REQ_STAT` · Execution hierarchy: default (Override)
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

#### CNTNR_CLOSING.CLOSING_REQ_STAT · WHEN-LIST-CHANGED

- Level: Item · Owner: `CNTNR_CLOSING.CLOSING_REQ_STAT` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 3 total / 3 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): DIS_ENA_REJECT_REASON
- Library / DB package calls: –

```plsql
BEGIN
	dis_ena_reject_reason;
END;
```

#### CNTNR_CLOSING.REP_NBR · KEY-LISTVAL

- Level: Item · Owner: `CNTNR_CLOSING.REP_NBR` · Execution hierarchy: default (Override)
- Lines: 37 total / 35 active (non-blank, non-comment)
- Built-ins: GET_BLOCK_PROPERTY, GET_ITEM_PROPERTY, GET_RECORD_PROPERTY, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CALL_REP_LOV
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
	call_rep_lov;
END;
```

#### CNTNR_CLOSING.REP_NBR · KEY-NEXT-ITEM

- Level: Item · Owner: `CNTNR_CLOSING.REP_NBR` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 7 total / 7 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM, NEXT_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
	IF :cntnr_closing.rep_nbr IS NULL THEN
		go_item('cntnr_closing.rep_nbr');
		do_key('list_values');
	END IF;
	next_item;
END;
```

#### CNTNR_CLOSING.REP_NBR · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `CNTNR_CLOSING.REP_NBR` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 15 total / 15 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
	IF :system.record_status <> 'QUERY' THEN
		BEGIN
			SELECT REP_name
			INTO :REP_name
			FROM REPS
			WHERE port_cd = :cntnr_closing.port_cd
			  AND rep_nbr = :rep_nbr
			;
			EXCEPTION
			WHEN OTHERS THEN
			NULL;
		END;
	END IF;
END;
```

#### CNTNR_CLOSING.REP_LOV_BTN · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `CNTNR_CLOSING.REP_LOV_BTN` · Execution hierarchy: default (Override)
- Lines: 7 total / 5 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
NULL;

BEGIN
	go_item('cntnr_closing.rep_nbr');
	do_key('list_values');
END;
```

#### CNTNR_CLOSING.REP_NAME · KEY-LISTVAL

- Level: Item · Owner: `CNTNR_CLOSING.REP_NAME` · Execution hierarchy: default (Override)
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

#### CNTNR_CLOSING.MFST_NBR · KEY-LISTVAL

- Level: Item · Owner: `CNTNR_CLOSING.MFST_NBR` · Execution hierarchy: default (Override)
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

#### CNTNR_CLOSING.MFST_DT · KEY-LISTVAL

- Level: Item · Owner: `CNTNR_CLOSING.MFST_DT` · Execution hierarchy: default (Override)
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

#### CNTNR_CLOSING.MFST_DT · KEY-F4

- Level: Item · Owner: `CNTNR_CLOSING.MFST_DT` · Execution hierarchy: default (Override)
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

#### CNTNR_CLOSING.MFST_DT · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `CNTNR_CLOSING.MFST_DT` · Execution hierarchy: default (Override)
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

#### CNTNR_CLOSING.MFST_TYPE · KEY-LISTVAL

- Level: Item · Owner: `CNTNR_CLOSING.MFST_TYPE` · Execution hierarchy: default (Override)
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

#### CNTNR_CLOSING_DOC.DOC_SEQ · KEY-LISTVAL

- Level: Item · Owner: `CNTNR_CLOSING_DOC.DOC_SEQ` · Execution hierarchy: default (Override)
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

#### CNTNR_CLOSING_DOC.SHOW_DOC_BTN · KEY-LISTVAL

- Level: Item · Owner: `CNTNR_CLOSING_DOC.SHOW_DOC_BTN` · Execution hierarchy: default (Override)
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

#### CNTNR_CLOSING_DOC.SHOW_DOC_BTN · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `CNTNR_CLOSING_DOC.SHOW_DOC_BTN` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 5 total / 5 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): OPEN_FROM_DOS
- Library / DB package calls: –

```plsql
BEGIN
	IF :doc_seq IS NOT NULL THEN
		open_from_dos;
	END IF;
END;
```

#### CNTNR_CLOSING_DOC.DOC_PATH · KEY-LISTVAL

- Level: Item · Owner: `CNTNR_CLOSING_DOC.DOC_PATH` · Execution hierarchy: default (Override)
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
| CGFK$CNTNR_CLOSING_PORT_CD | Valid values for رمز الجمرك | CGFK$CNTNR_CLOSING_PORT_CD | PORT_CD → CNTNR_CLOSING.PORT_CD | CNTNR_CLOSING.PORT_CD | not in XML (item property `ValidateFromList` absent → default/OLB) | default/OLB |

### 7.1 Record groups

#### CGFK$CNTNR_CLOSING_PORT_CD
- Type: Query · Attached to LOV: yes
- Columns: PORT_CD Number(3)

```sql
SELECT PORT_CD  PORT_CD  /* CG$FK */
      ,REP_NBR  REP_NBR
FROM   REPS
```



## 8. Canvases & Windows

| Canvas | Type | Window | Size (W×H) | Viewport | Tab pages | Items shown | Subclassed from |
|---|---|---|---|---|---|---|---|
| LSIDE | Content (default) / OLB | default/OLB | – | – | – | 0: – | CIC_OLB.olb:LSIDE |
| EDI_MSG | Content (default) / OLB | default/OLB | – | – | – | 0: – | CIC_OLB.olb:EDI_MSG |
| TITLE | Content (default) / OLB | default/OLB | – | – | – | 0: – | CIC_OLB.olb:TITLE |
| TOOLBAR | Content (default) / OLB | default/OLB | – | – | – | 0: – | CIC_OLB.olb:TOOLBAR |
| CG$PAGE_1 | Content (default) / OLB | CGSO$WINDOW_1 | 8514×5528 | 0×5528 | – | 18: PORT_CD, PORT_LOV_BTN, PORT_NAME, CNTNR_CLOSING_ISN, ISN_LOV_BTN, CNTNR_CLOSING_DT, CNTNR_MRK, CLOSING_REQ_STAT, REP_NBR, REP_LOV_BTN, REP_NAME, MFST_NBR, MFST_DT, MFST_TYPE, REQ_REASON, REQ_REJECT_REASON, DOC_SEQ, SHOW_DOC_BTN | cic_olb.olb:CGSO$CANVAS |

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
| CG$PAGE_1 | CG_RECT_2 | not in XML (OLB sub-object) | CIC_OLB.olb:CG_RECT |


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
| 16 | CGDV$POPULATE_DYNAMIC_LISTS | Procedure | 16 / 13 | PU CG$WHEN_NEW_FORM_INSTANCE | CREATE_GROUP_FROM_QUERY, DELETE_GROUP, POPULATE_GROUP, POPULATE_LIST | – | – |
| 17 | CGTE$CHECK_CONSTRAINT_VIO | Function | 31 / 23 | CNTNR_CLOSING.ON-ERROR, CNTNR_CLOSING_DOC.ON-ERROR | – | – | CGTE$STRIP_CONSTRAINT, CGTE$STRIP_FIRST_ERROR, DES$FORM_ERRORS.PUSH |
| 18 | CGBS$TOGGLE | Procedure | 24 / 15 | FORM.KEY-MENU | – | CGBS$MESSAGE_QUERY_MODE, CGBS$SET_QUERY_MODE | CGBS$.COORD_VISIBLE_BLKS, CGBS$.SET_RELATIONS |
| 19 | CGBS$SET_QUERY_MODE | Procedure | 7 / 5 | PU CG$WHEN_NEW_FORM_INSTANCE, PU CGBS$TOGGLE | – | – | – |
| 20 | CGBS$MESSAGE_QUERY_MODE | Procedure | 11 / 9 | PU CGBS$TOGGLE | – | – | DES$FORM_ERRORS.PUSH |
| 21 | UPD_VSSL_CNTNRS | Procedure | 66 / 53 | CNTNR_CLOSING.PRE-INSERT, CNTNR_CLOSING.PRE-UPDATE | FORMS_DDL, RAISE FORM_TRIGGER_FAILURE | – | GNRL.GET_CUSTOMS_SETTING, SEA_SHPMT.CNTNR_MOVMENT, STR.DISPALERT |
| 22 | SET_VERSION | Procedure | 6 / 6 | FORM.PRE-FORM | – | – | – |
| 23 | SEND_TO_TABADUL | Procedure | 34 / 33 | CNTNR_CLOSING.PRE-UPDATE | – | – | SEA_SHPMT.CNTNR_CLOSE_RESPONSE, STR.DISPALERT |
| 24 | OPEN_FROM_DOS | Procedure | 41 / 30 | CNTNR_CLOSING_DOC.SHOW_DOC_BTN.WHEN-BUTTON-PRESSED | FORM_SUCCESS, HOST | – | – |
| 25 | EXEC_FUNS | Procedure | 4 / 4 | PU EXECUTE_FUNCTION | – | – | – |
| 26 | DO_RECORD_UN_UPDATABLE | Procedure | 26 / 23 | CNTNR_CLOSING.PRE-RECORD | FIND_ITEM, SET_ITEM_PROPERTY | – | – |
| 27 | DIS_ENA_REJECT_REASON | Procedure | 13 / 13 | CNTNR_CLOSING.CLOSING_REQ_STAT.WHEN-LIST-CHANGED, CNTNR_CLOSING.PRE-RECORD | SET_ITEM_PROPERTY | – | – |
| 28 | CALL_STATS_VHCL_LOV | Procedure | 354 / 302 | not referenced in XML code | – | CALL_GENERAL_LOV | – |
| 29 | CALL_REP_LOV | Procedure | 354 / 311 | CNTNR_CLOSING.REP_NBR.KEY-LISTVAL | – | CALL_GENERAL_LOV | – |
| 30 | CALL_PORTS_LOV | Procedure | 350 / 307 | CNTNR_CLOSING.PORT_CD.KEY-LISTVAL | – | CALL_GENERAL_LOV | – |
| 31 | CALL_ISN_LOV | Procedure | 364 / 314 | CNTNR_CLOSING.CNTNR_CLOSING_ISN.KEY-LISTVAL | – | CALL_GENERAL_LOV | – |
| 32 | CALL_GENERAL_LOV | Procedure | 351 / 307 | PU CALL_DCLTN_VHCL_LOV, PU CALL_ISN_LOV, PU CALL_PORTS_LOV, PU CALL_REP_LOV, PU CALL_STATS_VHCL_LOV | ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, ERASE, GET_PARAMETER_LIST, ID_NULL, RAISE FORM_TRIGGER_FAILURE | – | STR.DISPALERT |
| 33 | CALL_DCLTN_VHCL_LOV | Procedure | 354 / 302 | not referenced in XML code | – | CALL_GENERAL_LOV | – |
| 34 | ADJ_FUNS | Procedure | 4 / 4 | FORM.KEY-F9, TOOLBAR.FUN_BUT.WHEN-MOUSE-DOWN | – | – | – |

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
    'WHERE  RV_DOMAIN = ''CLOSING_REQ_STAT'' '||
    'ORDER BY  2');
  temp := populate_group(rg_id);
  populate_list('CNTNR_CLOSING.CLOSING_REQ_STAT', rg_id);
  delete_group(rg_id);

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

### PU UPD_VSSL_CNTNRS (Procedure, 66 lines)

```plsql
PROCEDURE upd_vssl_cntnrs IS
BEGIN
	IF :CLOSING_REQ_STAT = 3 THEN -- تم رفض الطلب
		if :REQ_REJECT_REASON is null then
			:UPD_REASON_FLAG := 1;
			str.dispalert('يجب إدخال سبب الرفض','ERROR');
			raise form_trigger_failure;
		end if;
	else -- لم يتم الرفض بعد
		if :REQ_REJECT_REASON is not null then
			:REQ_REJECT_REASON := null;
		end if;
	end if;
	--
	IF :CLOSING_REQ_STAT = 2 THEN -- مقبول
		--IF :MFST_TYPE IS NOT NULL AND :MFST_NBR IS NOT NULL AND :MFST_DT IS NOT NULL THEN
			UPDATE vssl_cntnrs
			   SET cntnr_sta_cd = 2
			WHERE PORT_CD = :cntnr_closing.port_cd
			  --AND MFST_TYPE = :MFST_TYPE
			  --AND MFST_NBR = :MFST_NBR
			  --AND MFST_DT = :MFST_DT
			  AND CNTNR_MRK = :CNTNR_MRK
			  AND NVL(cntnr_sta_cd,0) = 0
			;
		--END IF;
            ------------- DM-364B Mohamed Shehata 15-12-2018
		-- after changing of cntnr status to 2 we must add record(s) in cntnrs_movments table
		-- using sea_shpmt.cntnr_movment procedure as follow:
		IF NVL(gnrl.get_customs_setting('CNTNR_MOVMENT_DM364',18),0) = 1 THEN
		  DECLARE
                p_message_code NUMBER;
                p_message_desc VARCHAR2(200);
		  BEGIN
			IF :MFST_TYPE IS NOT NULL AND :MFST_NBR IS NOT NULL AND :MFST_DT IS NOT NULL THEN
				FOR i IN (
					    SELECT DISTINCT cntnr_type_cd
					    FROM vssl_cntnrs
					    WHERE PORT_CD = :cntnr_closing.port_cd
			                  AND MFST_TYPE = :MFST_TYPE
			                  AND MFST_NBR = :MFST_NBR
			                  AND MFST_DT = :MFST_DT
			                  AND CNTNR_MRK = :CNTNR_MRK
					    ) LOOP
				  	sea_shpmt.cntnr_movment(:cntnr_closing.port_cd,:cntnr_mrk,i.cntnr_type_cd,4,5,p_message_code,p_message_desc);
					forms_ddl('commit');
				 END LOOP;
			ELSE
				FOR i IN (
				         SELECT DISTINCT cntnr_type_cd
				         FROM vssl_cntnrs
				         WHERE PORT_CD = :cntnr_closing.port_cd
			               --AND MFST_TYPE = :MFST_TYPE
			               --AND MFST_NBR = :MFST_NBR
			               --AND MFST_DT = :MFST_DT
			               AND CNTNR_MRK = :CNTNR_MRK
				         ) LOOP
				  	sea_shpmt.cntnr_movment(:cntnr_closing.port_cd,:cntnr_mrk,i.cntnr_type_cd,4,5,p_message_code,p_message_desc);
					forms_ddl('commit');
				END LOOP;
			END IF;
      	  END;
		END IF;
		--------------- end DM-364B ------------------------
	END IF;
END;
```

### PU SET_VERSION (Procedure, 6 lines)

```plsql
PROCEDURE set_version IS
BEGIN
	:global.current_ver := 2;-- DM-364B Mohamed Shehata
	:global.current_DT := '13-10-2022';
	:global.current_version := '('||:global.current_ver||'-('||:global.current_DT||')' ;
END;
```

### PU SEND_TO_TABADUL (Procedure, 34 lines)

```plsql
PROCEDURE send_to_tabadul IS
  P_CNTNR_MRK           VARCHAR2(200);
  P_REQ_REJECT_REASON	VARCHAR2(2000);
  P_REQ_ISN             NUMBER;
  P_CLOSING_REQ_STAT    VARCHAR2(20);
  P_STATUS_CODE         NUMBER;
  P_ERROR_MSG           VARCHAR2(2000);
  P_Result              NUMBER;
  P_Result_Msg          VARCHAR2(2000);
BEGIN
  P_REQ_ISN             := :CNTNR_CLOSING.CNTNR_CLOSING_ISN;
  P_CNTNR_MRK           := :CNTNR_CLOSING.CNTNR_MRK;
  IF :CNTNR_CLOSING.CLOSING_REQ_STAT = 2 THEN
    P_CLOSING_REQ_STAT := 'ACCEPTED';
  ELSIF :CNTNR_CLOSING.CLOSING_REQ_STAT = 3 THEN
    P_CLOSING_REQ_STAT := 'REJECTED';
  END IF;
  --P_CLOSING_REQ_STAT    := :CNTNR_CLOSING.CLOSING_REQ_STAT; -- OBSOLETE SCENARIO
  P_REQ_REJECT_REASON   := :CNTNR_CLOSING.REQ_REJECT_REASON;
  SEA_SHPMT.CNTNR_CLOSE_RESPONSE(
                                P_REQ_ISN,
                                P_CNTNR_MRK,
                                P_CLOSING_REQ_STAT,
                                P_REQ_REJECT_REASON,
                                P_STATUS_CODE,
                                P_ERROR_MSG
                                )
                                ;
  IF P_STATUS_CODE = 0 THEN
    str.dispalert('تم الارسال إلى تبادل بنجاح','INFORMATION');
  else
    str.dispalert('حدث خطأ أثناء الارسال لتبادل','ERROR');
  END IF;
END;
```

### PU OPEN_FROM_DOS (Procedure, 41 lines)

```plsql
PROCEDURE open_from_dos IS
	v_domain_path	VARCHAR2(240);
	--v_yr					VARCHAR2(4);
	--v_port				NUMBER(3);
	V_DOC_PATH 	VARCHAR2(1000);
	--V_DOC_NAME 	VARCHAR2(100);
	V_Message_Level	VARCHAR2(10) := :System.Message_Level;
BEGIN
	IF :cntnr_closing.PORT_CD IS NOT NULL AND :SYSTEM.FORM_STATUS = 'QUERY' THEN
		:System.Message_Level := '25';
		BEGIN
			SELECT RV_MEANING
			INTO v_domain_path
			FROM cg_ref_codes
			WHERE RV_LOW_VALUE = ''||:parameter.P_CURR_PORT_CD||''
				AND UPPER(RV_DOMAIN) = 'CNTNR_CLOSE_PATH'
			;
		EXCEPTION
			WHEN OTHERS THEN
			NULL;
		END;
		--host('cmd /c if exist e:\pdf\1.pdf start e:\pdf\1.pdf');
		IF v_domain_path IS NOT NULL THEN
			--v_yr := TO_CHAR(:cntnr_closing.CNTNR_CLOSING_DT,'yyyy');
			--v_port := :cntnr_closing.port_cd;
			--V_DOC_PATH := v_domain_path||'\'||v_yr||'\'||v_port||'\'||:cntnr_closing.CNTNR_CLOSING_ISN;
			V_DOC_PATH := v_domain_path||:cntnr_closing_doc.doc_path;
			--V_DOC_NAME := NVL(:doc_seq,1);
			--v_doc_name := v_doc_name||'.pdf';
			IF V_DOC_PATH IS NOT NULL THEN
				--host('cmd /c start '||V_DOC_PATH||'\'||V_DOC_NAME);
				--host('cmd /c if exist '||V_DOC_PATH||'\'||V_DOC_NAME||' start '||V_DOC_PATH||'\'||V_DOC_NAME,no_screen);
				host('cmd /c if exist '||V_DOC_PATH||' start '||V_DOC_PATH,no_screen);
				IF NOT FORM_SUCCESS THEN
					NULL;
				END IF;
			END IF;
		END IF;
		:System.Message_Level := V_Message_Level;
	END IF;
END;
```

### PU EXEC_FUNS (Procedure, 4 lines)

```plsql
PROCEDURE exec_funs(cd VARCHAR2) IS
BEGIN
	NULL;
END;
```

### PU DO_RECORD_UN_UPDATABLE (Procedure, 26 lines)

```plsql
PROCEDURE do_record_un_updatable IS
  CLOSING_REQ_STAT item := find_item('cntnr_closing.CLOSING_REQ_STAT');
  REQ_REASON  item := find_item('cntnr_closing.REQ_REASON');
  REQ_REJECT_REASON  item := find_item('cntnr_closing.REQ_REJECT_REASON');
BEGIN
  IF :cntnr_closing.CLOSING_REQ_STAT = 1 THEN -- معروض على الجمرك
  	set_item_property(CLOSING_REQ_STAT,enabled,property_true);
  	set_item_property(CLOSING_REQ_STAT,navigable,property_true);
  	set_item_property(CLOSING_REQ_STAT,update_allowed,property_true);
  	--
  	set_item_property(REQ_REASON,enabled,property_true);
  	set_item_property(REQ_REASON,navigable,property_true);
  	set_item_property(REQ_REASON,update_allowed,property_true);
  ELSE -- مقبول أو مرفوض
  	set_item_property(CLOSING_REQ_STAT,update_allowed,property_false);
  	set_item_property(CLOSING_REQ_STAT,enabled,property_false);
  	--
  	set_item_property(REQ_REASON,update_allowed,property_false);
  	set_item_property(REQ_REASON,enabled,property_false);
  	--
  	IF NVL(:UPD_REASON_FLAG,0) = 0 THEN
  		set_item_property(REQ_REJECT_REASON,update_allowed,property_false);
  		set_item_property(REQ_REJECT_REASON,enabled,property_false);
  	END IF;
  END IF;
END;
```

### PU DIS_ENA_REJECT_REASON (Procedure, 13 lines)

```plsql
PROCEDURE dis_ena_reject_reason IS
BEGIN
	IF :CLOSING_REQ_STAT = 3 THEN -- reject
  		set_item_property('CNTNR_CLOSING.REQ_REJECT_REASON',enabled,property_true);
  		set_item_property('CNTNR_CLOSING.REQ_REJECT_REASON',navigable,property_true);
  		set_item_property('CNTNR_CLOSING.REQ_REJECT_REASON',update_allowed,property_true);
  		set_item_property('CNTNR_CLOSING.REQ_REJECT_REASON',required,property_true);
  	ELSE
  		set_item_property('CNTNR_CLOSING.REQ_REJECT_REASON',required,property_false);
  		set_item_property('CNTNR_CLOSING.REQ_REJECT_REASON',update_allowed,property_false);
  		set_item_property('CNTNR_CLOSING.REQ_REJECT_REASON',enabled,property_false);
  	END IF;
END;
```

### PU CALL_STATS_VHCL_LOV (Procedure, 354 lines)

```plsql
PROCEDURE call_stats_vhcl_lov IS
	P_TAB_NAME				VARCHAR2(30);
	P_WHR_STMNT				VARCHAR2(2000);
	P_WINDOW_TITLE			VARCHAR2(100);
	P_COL_1				VARCHAR2(1000);
	P_COL_2				VARCHAR2(1000);
	P_COL_3				VARCHAR2(1000);
	P_COL_4				VARCHAR2(1000);
	P_COL_5				VARCHAR2(1000);
	P_COL_6				VARCHAR2(1000);
	P_COL_7				VARCHAR2(1000);
	P_COL_8				VARCHAR2(1000);
	P_COL_9				VARCHAR2(1000);
	P_COL_10				VARCHAR2(1000);
	P_COL_LST_1				VARCHAR2(1000);
	P_COL_LST_2				VARCHAR2(1000);
	P_COL_LST_3				VARCHAR2(1000);
	P_COL_LST_4				VARCHAR2(1000);
	P_COL_LST_5				VARCHAR2(1000);
	P_COL_CHK_1				VARCHAR2(1000);
	P_COL_CHK_2				VARCHAR2(1000);
	P_COL_CHK_3				VARCHAR2(1000);
	P_COL_CHK_4				VARCHAR2(1000);
	P_COL_CHK_5				VARCHAR2(1000);
	P_COL_HIDE_1			VARCHAR2(1000);
	P_COL_HIDE_2			VARCHAR2(1000);
	P_COL_HIDE_3			VARCHAR2(1000);
	P_COL_HIDE_4			VARCHAR2(1000);
	P_COL_HIDE_5			VARCHAR2(1000);
	P_COL_HIDE_6			VARCHAR2(1000);
	P_COL_HIDE_7			VARCHAR2(1000);
	P_COL_HIDE_8			VARCHAR2(1000);
	P_COL_HIDE_9			VARCHAR2(1000);
	P_COL_HIDE_10			VARCHAR2(1000);
	P_COL_1_TITLE			VARCHAR2(70);
	P_COL_2_TITLE			VARCHAR2(70);
	P_COL_3_TITLE			VARCHAR2(70);
	P_COL_4_TITLE			VARCHAR2(70);
	P_COL_5_TITLE			VARCHAR2(70);
	P_COL_6_TITLE			VARCHAR2(70);
	P_COL_7_TITLE			VARCHAR2(70);
	P_COL_8_TITLE			VARCHAR2(70);
	P_COL_9_TITLE			VARCHAR2(70);
	P_COL_10_TITLE			VARCHAR2(70);
	P_COL_LST_1_TITLE			VARCHAR2(70);
	P_COL_LST_2_TITLE			VARCHAR2(70);
	P_COL_LST_3_TITLE			VARCHAR2(70);
	P_COL_LST_4_TITLE			VARCHAR2(70);
	P_COL_LST_5_TITLE			VARCHAR2(70);
	P_COL_CHK_1_TITLE			VARCHAR2(70);
	P_COL_CHK_2_TITLE			VARCHAR2(70);
	P_COL_CHK_3_TITLE			VARCHAR2(70);
	P_COL_CHK_4_TITLE			VARCHAR2(70);
	P_COL_CHK_5_TITLE			VARCHAR2(70);
	P_COL_1_WIDTH			NUMBER;
	P_COL_2_WIDTH			NUMBER;
	P_COL_3_WIDTH			NUMBER;
	P_COL_4_WIDTH			NUMBER;
	P_COL_5_WIDTH			NUMBER;
	P_COL_6_WIDTH			NUMBER;
	P_COL_7_WIDTH			NUMBER;
	P_COL_8_WIDTH			NUMBER;
	P_COL_9_WIDTH			NUMBER;
	P_COL_10_WIDTH			NUMBER;
	P_COL_LST_1_WIDTH			NUMBER;
	P_COL_LST_2_WIDTH			NUMBER;
	P_COL_LST_3_WIDTH			NUMBER;
	P_COL_LST_4_WIDTH			NUMBER;
	P_COL_LST_5_WIDTH			NUMBER;
	P_DP_COL_1				VARCHAR2(30);
	P_DP_COL_2				VARCHAR2(30);
	P_DP_COL_3				VARCHAR2(30);
	P_DP_COL_4				VARCHAR2(30);
	P_DP_COL_5				VARCHAR2(30);
	P_DP_COL_6				VARCHAR2(30);
	P_DP_COL_7				VARCHAR2(30);
	P_DP_COL_8				VARCHAR2(30);
	P_DP_COL_9				VARCHAR2(30);
	P_DP_COL_10				VARCHAR2(30);
	P_GLOB_COL_1			VARCHAR2(200);
	P_GLOB_COL_2			VARCHAR2(200);
	P_GLOB_COL_3			VARCHAR2(200);
	P_GLOB_COL_4			VARCHAR2(200);
	P_GLOB_COL_5			VARCHAR2(200);
	P_GLOB_COL_6			VARCHAR2(200);
	P_GLOB_COL_7			VARCHAR2(200);
	P_GLOB_COL_8			VARCHAR2(200);
	P_GLOB_COL_9			VARCHAR2(200);
	P_GLOB_COL_10			VARCHAR2(200);
	P_GLOB_COL_LST_1			VARCHAR2(200);
	P_GLOB_COL_LST_2			VARCHAR2(200);
	P_GLOB_COL_LST_3			VARCHAR2(200);
	P_GLOB_COL_LST_4			VARCHAR2(200);
	P_GLOB_COL_LST_5			VARCHAR2(200);
	P_GLOB_COL_CHK_1			VARCHAR2(200);
	P_GLOB_COL_CHK_2			VARCHAR2(200);
	P_GLOB_COL_CHK_3			VARCHAR2(200);
	P_GLOB_COL_CHK_4			VARCHAR2(200);
	P_GLOB_COL_CHK_5			VARCHAR2(200);
	P_GLOB_COL_HIDE_1			VARCHAR2(200);
	P_GLOB_COL_HIDE_2			VARCHAR2(200);
	P_GLOB_COL_HIDE_3			VARCHAR2(200);
	P_GLOB_COL_HIDE_4			VARCHAR2(200);
	P_GLOB_COL_HIDE_5			VARCHAR2(200);
	P_GLOB_COL_HIDE_6			VARCHAR2(200);
	P_GLOB_COL_HIDE_7			VARCHAR2(200);
	P_GLOB_COL_HIDE_8			VARCHAR2(200);
	P_GLOB_COL_HIDE_9			VARCHAR2(200);
	P_GLOB_COL_HIDE_10		VARCHAR2(200);
BEGIN
	-- type the following parameters: table name and where statement if found and form title if you leave form title null the default is: "????? ??????????"
	P_TAB_NAME			:= 'STATS_ITEM_VHCLS';
	--P_WHR_STMNT			:= 'WHERE fl.PORT_CD = 31 AND fl.ITEM_ISN = 3232 AND (fl.PORT_CD,fl.ITEM_ISN) in (select PORT_CD,ITEM_ISN from dcltn_items where DCLTN_ISN = 10)';
	P_WINDOW_TITLE		:= '';
	------------------------------------------
	-- TEXT ITEM
	-- add normal text columns that will be displayed in a form (up to 10 columns)
	-- the columns that will be displayed in a form that you type a parameter to it, if you leave the parameter name null then the column is hide.
	P_COL_1			:= 'VIN_CD';
	P_COL_2			:= '(SELECT CHASE_NBR FROM VHCL_VIN_CARDS WHERE PORT_CD = fl.PORT_CD AND VIN_CD = fl.VIN_CD)'; -- SELECT STATEMENT "NOTE THAT ALIAS IS fl"
	P_COL_3			:= '(SELECT SPCFC_SEQ_NBR FROM VHCL_VIN_CARDS WHERE PORT_CD = fl.PORT_CD AND VIN_CD = fl.VIN_CD)';
	P_COL_4			:= '(SELECT M.VHCL_MAKER_ARBC_NAME FROM VHCL_CARD_MAKERS M,VHCL_CARD_SPCFCS S WHERE M.VHCL_MAKER_CD = S.VHCL_MAKER_CD AND S.SPCFC_SEQ_NBR = '||
					   '(SELECT SPCFC_SEQ_NBR FROM VHCL_VIN_CARDS WHERE PORT_CD = FL.PORT_CD AND VIN_CD = FL.VIN_CD))';
	P_COL_5			:= '(SELECT L.VHCL_MODEL_ARBC_NAME FROM VHCL_CARD_MODELS L,VHCL_CARD_SPCFCS S WHERE L.VHCL_MAKER_CD = S.VHCL_MAKER_CD AND L.VHCL_MODEL_CD = S.VHCL_MODEL_CD '||
					   'AND S.SPCFC_SEQ_NBR = (SELECT SPCFC_SEQ_NBR FROM VHCL_VIN_CARDS WHERE PORT_CD = FL.PORT_CD AND VIN_CD = FL.VIN_CD))';
	P_COL_6			:= '(SELECT PRODCT_YR FROM VHCL_VIN_CARDS WHERE PORT_CD = fl.PORT_CD AND VIN_CD = fl.VIN_CD)';
	P_COL_7			:= '(SELECT UNIT_PRICE FROM VHCL_VIN_CARDS WHERE PORT_CD = fl.PORT_CD AND VIN_CD = fl.VIN_CD)';
	P_COL_8			:= '(SELECT CCR FROM VHCL_VIN_CARDS WHERE PORT_CD = fl.PORT_CD AND VIN_CD = fl.VIN_CD)';
	P_COL_9			:= '';
	P_COL_10			:= '';
	------------------------------------------
	--DOMAIN
	--LIST ITEMS "POP LIST"
	-- you can also add list items that come from domain to a form
	P_COL_LST_1			:= '';
	P_COL_LST_2			:= '';
	P_COL_LST_3			:= '';
	P_COL_LST_4			:= '';
	P_COL_LST_5			:= '';
	------------------------------------------
	-- you can add check boxes to a form
	-- CHECK BOX
	P_COL_CHK_1			:= '';
	P_COL_CHK_2			:= '';
	P_COL_CHK_3			:= '';
	P_COL_CHK_4			:= '';
	P_COL_CHK_5			:= '';
	------------------------------------------
	-- you can also add some hide columns in a form, hence you can retrieve it in a form
	P_COL_HIDE_1		:= 'PORT_CD';
	P_COL_HIDE_2		:= 'ITEM_ISN';
	P_COL_HIDE_3		:= 'CRT_DATE';
	P_COL_HIDE_4		:= '';
	P_COL_HIDE_5		:= '';
	P_COL_HIDE_6		:= '';
	P_COL_HIDE_7		:= '';
	P_COL_HIDE_8		:= '';
	P_COL_HIDE_9		:= '';
	P_COL_HIDE_10		:= '';
	------------------------------------------
	-- TEXT
	-- you must type a titles to the displayed columns in a form
	-- if you ignore type the title for a column it will be displayed in a form without a tiltle unless this column is defined in rg_database_objects table
	P_COL_1_TITLE		:= 'م لوحة التعبئة';
	P_COL_2_TITLE		:= 'رقم الشاسيه';
	P_COL_3_TITLE		:= 'رقم المواصفة';
	P_COL_4_TITLE		:= 'الشركة الصانعة';
	P_COL_5_TITLE		:= 'الموديل';
	P_COL_6_TITLE		:= 'سنة الصنع';
	P_COL_7_TITLE		:= 'السعر';
	P_COL_8_TITLE		:= 'CCR';
	P_COL_9_TITLE		:= '';
	P_COL_10_TITLE		:= '';
	------------------------------------------
	-- DOMAIN
	-- POP LIST
	-- add the title for a list item column
	P_COL_LST_1_TITLE		:= '';
	P_COL_LST_2_TITLE		:= '';
	P_COL_LST_3_TITLE		:= '';
	P_COL_LST_4_TITLE		:= '';
	P_COL_LST_5_TITLE		:= '';
	------------------------------------------
	-- add the title for check box column
	-- CHECK BOX
	P_COL_CHK_1_TITLE		:= '';
	P_COL_CHK_2_TITLE		:= '';
	P_COL_CHK_3_TITLE		:= '';
	P_COL_CHK_4_TITLE		:= '';
	P_COL_CHK_5_TITLE		:= '';
	------------------------------------------
	---------
	-- TEXT
	-- you can add the width for displayed text columns by a rate between columns and others as the follwoing:
	P_COL_1_WIDTH		:= '1';
	P_COL_2_WIDTH		:= '1.5';
	P_COL_3_WIDTH		:= '1';
	P_COL_4_WIDTH		:= '1';
	P_COL_5_WIDTH		:= '1';
	P_COL_6_WIDTH		:= '1';
	P_COL_7_WIDTH		:= '1';
	P_COL_8_WIDTH		:= '1';
	P_COL_9_WIDTH		:= '';
	P_COL_10_WIDTH		:= '';
	------------------------------------------
	-- DOMAIN
	-- POP LIST
	-- you can add the width for displayed list columns.
	P_COL_LST_1_WIDTH		:= '';
	P_COL_LST_2_WIDTH		:= '';
	P_COL_LST_3_WIDTH		:= '';
	P_COL_LST_4_WIDTH		:= '';
	P_COL_LST_5_WIDTH		:= '';
	------------------------------------------
	-- CHECK BOX
	-- the check box column is fixed width.
	------------------------------------------
	-- to make a valid format to a hijri and greg date columns you must type: HDATE for hijry data column,GDATE for gren date column, null for others data types columns
	P_DP_COL_1			:= '';
	P_DP_COL_2			:= '';
	P_DP_COL_3			:= '';
	P_DP_COL_4			:= '';
	P_DP_COL_5			:= '';
	P_DP_COL_6			:= '';
	P_DP_COL_7			:= '';
	P_DP_COL_8			:= '';
	P_DP_COL_9			:= '';
	P_DP_COL_10			:= '';
	------------------------------------------
	-- after fill all previous parameters you can call a general lov form:
	CALL_GENERAL_LOV
	(
	P_TAB_NAME,
	P_WHR_STMNT,
	P_WINDOW_TITLE,
	P_COL_1,
	P_COL_2,
	P_COL_3,
	P_COL_4,
	P_COL_5,
	P_COL_6,
	P_COL_7,
	P_COL_8,
	P_COL_9,
	P_COL_10,
	P_COL_LST_1,
	P_COL_LST_2,
	P_COL_LST_3,
	P_COL_LST_4,
	P_COL_LST_5,
	P_COL_CHK_1,
	P_COL_CHK_2,
	P_COL_CHK_3,
	P_COL_CHK_4,
	P_COL_CHK_5,
	P_COL_HIDE_1,
	P_COL_HIDE_2,
	P_COL_HIDE_3,
	P_COL_HIDE_4,
	P_COL_HIDE_5,
	P_COL_HIDE_6,
	P_COL_HIDE_7,
	P_COL_HIDE_8,
	P_COL_HIDE_9,
	P_COL_HIDE_10,
	P_COL_1_TITLE,
	P_COL_2_TITLE,
	P_COL_3_TITLE,
	P_COL_4_TITLE,
	P_COL_5_TITLE,
	P_COL_6_TITLE,
	P_COL_7_TITLE,
	P_COL_8_TITLE,
	P_COL_9_TITLE,
	P_COL_10_TITLE,
	P_COL_LST_1_TITLE,
	P_COL_LST_2_TITLE,
	P_COL_LST_3_TITLE,
	P_COL_LST_4_TITLE,
	P_COL_LST_5_TITLE,
	P_COL_CHK_1_TITLE,
	P_COL_CHK_2_TITLE,
	P_COL_CHK_3_TITLE,
	P_COL_CHK_4_TITLE,
	P_COL_CHK_5_TITLE,
	P_COL_1_WIDTH,
	P_COL_2_WIDTH,
	P_COL_3_WIDTH,
	P_COL_4_WIDTH,
	P_COL_5_WIDTH,
	P_COL_6_WIDTH,
	P_COL_7_WIDTH,
	P_COL_8_WIDTH,
	P_COL_9_WIDTH,
	P_COL_10_WIDTH,
	P_COL_LST_1_WIDTH,
	P_COL_LST_2_WIDTH,
	P_COL_LST_3_WIDTH,
	P_COL_LST_4_WIDTH,
	P_COL_LST_5_WIDTH,
	P_DP_COL_1,
	P_DP_COL_2,
	P_DP_COL_3,
	P_DP_COL_4,
	P_DP_COL_5,
	P_DP_COL_6,
	P_DP_COL_7,
	P_DP_COL_8,
	P_DP_COL_9,
	P_DP_COL_10,
	P_GLOB_COL_1, -- OUT
	P_GLOB_COL_2, -- OUT
	P_GLOB_COL_3, -- OUT
	P_GLOB_COL_4, -- OUT
	P_GLOB_COL_5, -- OUT
	P_GLOB_COL_6, -- OUT
	P_GLOB_COL_7, -- OUT
	P_GLOB_COL_8, -- OUT
	P_GLOB_COL_9, -- OUT
	P_GLOB_COL_10, -- OUT
	P_GLOB_COL_LST_1, -- OUT
	P_GLOB_COL_LST_2, -- OUT
	P_GLOB_COL_LST_3, -- OUT
	P_GLOB_COL_LST_4, -- OUT
	P_GLOB_COL_LST_5, -- OUT
	P_GLOB_COL_CHK_1, -- OUT
	P_GLOB_COL_CHK_2, -- OUT
	P_GLOB_COL_CHK_3, -- OUT
	P_GLOB_COL_CHK_4, -- OUT
	P_GLOB_COL_CHK_5, -- OUT
	P_GLOB_COL_HIDE_1, -- OUT
	P_GLOB_COL_HIDE_2, -- OUT
	P_GLOB_COL_HIDE_3, -- OUT
	P_GLOB_COL_HIDE_4, -- OUT
	P_GLOB_COL_HIDE_5, -- OUT
	P_GLOB_COL_HIDE_6, -- OUT
	P_GLOB_COL_HIDE_7, -- OUT
	P_GLOB_COL_HIDE_8, -- OUT
	P_GLOB_COL_HIDE_9, -- OUT
	P_GLOB_COL_HIDE_10 -- OUT
	)
	;
	-------------
	-- ASSIGN VALUES RETRIEVED FROM LOV TO FIELDS IN A CALLING FORM
/*
	IF P_GLOB_COL_1 IS NOT NULL THEN
		:PORT_CD := P_GLOB_COL_1;
	END IF;
	-- etc .....
	IF P_GLOB_COL_3 IS NOT NULL THEN
		:PORT_NAME := P_GLOB_COL_3;
	END IF;
*/
END;
```

### PU CALL_REP_LOV (Procedure, 354 lines)

```plsql
PROCEDURE call_rep_lov IS
	P_TAB_NAME				VARCHAR2(30);
	P_WHR_STMNT				VARCHAR2(2000);
	P_WINDOW_TITLE			VARCHAR2(100);
	P_COL_1				VARCHAR2(1000);
	P_COL_2				VARCHAR2(1000);
	P_COL_3				VARCHAR2(1000);
	P_COL_4				VARCHAR2(1000);
	P_COL_5				VARCHAR2(1000);
	P_COL_6				VARCHAR2(1000);
	P_COL_7				VARCHAR2(1000);
	P_COL_8				VARCHAR2(1000);
	P_COL_9				VARCHAR2(1000);
	P_COL_10				VARCHAR2(1000);
	P_COL_LST_1				VARCHAR2(1000);
	P_COL_LST_2				VARCHAR2(1000);
	P_COL_LST_3				VARCHAR2(1000);
	P_COL_LST_4				VARCHAR2(1000);
	P_COL_LST_5				VARCHAR2(1000);
	P_COL_CHK_1				VARCHAR2(1000);
	P_COL_CHK_2				VARCHAR2(1000);
	P_COL_CHK_3				VARCHAR2(1000);
	P_COL_CHK_4				VARCHAR2(1000);
	P_COL_CHK_5				VARCHAR2(1000);
	P_COL_HIDE_1			VARCHAR2(1000);
	P_COL_HIDE_2			VARCHAR2(1000);
	P_COL_HIDE_3			VARCHAR2(1000);
	P_COL_HIDE_4			VARCHAR2(1000);
	P_COL_HIDE_5			VARCHAR2(1000);
	P_COL_HIDE_6			VARCHAR2(1000);
	P_COL_HIDE_7			VARCHAR2(1000);
	P_COL_HIDE_8			VARCHAR2(1000);
	P_COL_HIDE_9			VARCHAR2(1000);
	P_COL_HIDE_10			VARCHAR2(1000);
	P_COL_1_TITLE			VARCHAR2(70);
	P_COL_2_TITLE			VARCHAR2(70);
	P_COL_3_TITLE			VARCHAR2(70);
	P_COL_4_TITLE			VARCHAR2(70);
	P_COL_5_TITLE			VARCHAR2(70);
	P_COL_6_TITLE			VARCHAR2(70);
	P_COL_7_TITLE			VARCHAR2(70);
	P_COL_8_TITLE			VARCHAR2(70);
	P_COL_9_TITLE			VARCHAR2(70);
	P_COL_10_TITLE			VARCHAR2(70);
	P_COL_LST_1_TITLE			VARCHAR2(70);
	P_COL_LST_2_TITLE			VARCHAR2(70);
	P_COL_LST_3_TITLE			VARCHAR2(70);
	P_COL_LST_4_TITLE			VARCHAR2(70);
	P_COL_LST_5_TITLE			VARCHAR2(70);
	P_COL_CHK_1_TITLE			VARCHAR2(70);
	P_COL_CHK_2_TITLE			VARCHAR2(70);
	P_COL_CHK_3_TITLE			VARCHAR2(70);
	P_COL_CHK_4_TITLE			VARCHAR2(70);
	P_COL_CHK_5_TITLE			VARCHAR2(70);
	P_COL_1_WIDTH			NUMBER;
	P_COL_2_WIDTH			NUMBER;
	P_COL_3_WIDTH			NUMBER;
	P_COL_4_WIDTH			NUMBER;
	P_COL_5_WIDTH			NUMBER;
	P_COL_6_WIDTH			NUMBER;
	P_COL_7_WIDTH			NUMBER;
	P_COL_8_WIDTH			NUMBER;
	P_COL_9_WIDTH			NUMBER;
	P_COL_10_WIDTH			NUMBER;
	P_COL_LST_1_WIDTH			NUMBER;
	P_COL_LST_2_WIDTH			NUMBER;
	P_COL_LST_3_WIDTH			NUMBER;
	P_COL_LST_4_WIDTH			NUMBER;
	P_COL_LST_5_WIDTH			NUMBER;
	P_DP_COL_1				VARCHAR2(30);
	P_DP_COL_2				VARCHAR2(30);
	P_DP_COL_3				VARCHAR2(30);
	P_DP_COL_4				VARCHAR2(30);
	P_DP_COL_5				VARCHAR2(30);
	P_DP_COL_6				VARCHAR2(30);
	P_DP_COL_7				VARCHAR2(30);
	P_DP_COL_8				VARCHAR2(30);
	P_DP_COL_9				VARCHAR2(30);
	P_DP_COL_10				VARCHAR2(30);
	P_GLOB_COL_1			VARCHAR2(200);
	P_GLOB_COL_2			VARCHAR2(200);
	P_GLOB_COL_3			VARCHAR2(200);
	P_GLOB_COL_4			VARCHAR2(200);
	P_GLOB_COL_5			VARCHAR2(200);
	P_GLOB_COL_6			VARCHAR2(200);
	P_GLOB_COL_7			VARCHAR2(200);
	P_GLOB_COL_8			VARCHAR2(200);
	P_GLOB_COL_9			VARCHAR2(200);
	P_GLOB_COL_10			VARCHAR2(200);
	P_GLOB_COL_LST_1			VARCHAR2(200);
	P_GLOB_COL_LST_2			VARCHAR2(200);
	P_GLOB_COL_LST_3			VARCHAR2(200);
	P_GLOB_COL_LST_4			VARCHAR2(200);
	P_GLOB_COL_LST_5			VARCHAR2(200);
	P_GLOB_COL_CHK_1			VARCHAR2(200);
	P_GLOB_COL_CHK_2			VARCHAR2(200);
	P_GLOB_COL_CHK_3			VARCHAR2(200);
	P_GLOB_COL_CHK_4			VARCHAR2(200);
	P_GLOB_COL_CHK_5			VARCHAR2(200);
	P_GLOB_COL_HIDE_1			VARCHAR2(200);
	P_GLOB_COL_HIDE_2			VARCHAR2(200);
	P_GLOB_COL_HIDE_3			VARCHAR2(200);
	P_GLOB_COL_HIDE_4			VARCHAR2(200);
	P_GLOB_COL_HIDE_5			VARCHAR2(200);
	P_GLOB_COL_HIDE_6			VARCHAR2(200);
	P_GLOB_COL_HIDE_7			VARCHAR2(200);
	P_GLOB_COL_HIDE_8			VARCHAR2(200);
	P_GLOB_COL_HIDE_9			VARCHAR2(200);
	P_GLOB_COL_HIDE_10		VARCHAR2(200);
BEGIN
	-- type the following parameters: table name and where statement if found and form title if you leave form title null the default is: "????? ??????????"
	P_TAB_NAME			:= 'REPS';
	IF :cntnr_closing.PORT_CD IS NOT NULL THEN
		P_WHR_STMNT		:= 'WHERE PORT_CD = '||:cntnr_closing.PORT_CD||' ORDER BY REP_NBR';
	ELSE
		P_WHR_STMNT 	:= 'ORDER BY REP_NBR';
	END IF;
	P_WINDOW_TITLE		:= '';
	------------------------------------------
	-- TEXT ITEM
	-- add normal text columns that will be displayed in a form (up to 10 columns)
	-- the columns that will be displayed in a form that you type a parameter to it, if you leave the parameter name null then the column is hide.
	P_COL_1			:= 'REP_NBR';
	P_COL_2			:= 'REP_NAME'; -- SELECT STATEMENT "NOTE THAT ALIAS IS fl"
	P_COL_3			:= '';
	P_COL_4			:= '';
	P_COL_5			:= '';
	P_COL_6			:= '';
	P_COL_7			:= '';
	P_COL_8			:= '';
	P_COL_9			:= '';
	P_COL_10			:= '';
	------------------------------------------
	--DOMAIN
	--LIST ITEMS "POP LIST"
	-- you can also add list items that come from domain to a form
	P_COL_LST_1			:= '';
	P_COL_LST_2			:= '';
	P_COL_LST_3			:= '';
	P_COL_LST_4			:= '';
	P_COL_LST_5			:= '';
	------------------------------------------
	-- you can add check boxes to a form
	-- CHECK BOX
	P_COL_CHK_1			:= '';
	P_COL_CHK_2			:= '';
	P_COL_CHK_3			:= '';
	P_COL_CHK_4			:= '';
	P_COL_CHK_5			:= '';
	------------------------------------------
	-- you can also add some hide columns in a form, hence you can retrieve it in a form
	P_COL_HIDE_1		:= '';
	P_COL_HIDE_2		:= '';
	P_COL_HIDE_3		:= '';
	P_COL_HIDE_4		:= '';
	P_COL_HIDE_5		:= '';
	P_COL_HIDE_6		:= '';
	P_COL_HIDE_7		:= '';
	P_COL_HIDE_8		:= '';
	P_COL_HIDE_9		:= '';
	P_COL_HIDE_10		:= '';
	------------------------------------------
	-- TEXT
	-- you must type a titles to the displayed columns in a form
	-- if you ignore type the title for a column it will be displayed in a form without a tiltle unless this column is defined in rg_database_objects table
	P_COL_1_TITLE		:= 'رقم الوكيل';
	P_COL_2_TITLE		:= 'اسم الوكيل';
	P_COL_3_TITLE		:= '';
	P_COL_4_TITLE		:= '';
	P_COL_5_TITLE		:= '';
	P_COL_6_TITLE		:= '';
	P_COL_7_TITLE		:= '';
	P_COL_8_TITLE		:= '';
	P_COL_9_TITLE		:= '';
	P_COL_10_TITLE		:= '';
	------------------------------------------
	-- DOMAIN
	-- POP LIST
	-- add the title for a list item column
	P_COL_LST_1_TITLE		:= '';
	P_COL_LST_2_TITLE		:= '';
	P_COL_LST_3_TITLE		:= '';
	P_COL_LST_4_TITLE		:= '';
	P_COL_LST_5_TITLE		:= '';
	------------------------------------------
	-- add the title for check box column
	-- CHECK BOX
	P_COL_CHK_1_TITLE		:= '';
	P_COL_CHK_2_TITLE		:= '';
	P_COL_CHK_3_TITLE		:= '';
	P_COL_CHK_4_TITLE		:= '';
	P_COL_CHK_5_TITLE		:= '';
	------------------------------------------
	---------
	-- TEXT
	-- you can add the width for displayed text columns by a rate between columns and others as the follwoing:
	P_COL_1_WIDTH		:= '1';
	P_COL_2_WIDTH		:= '3';
	P_COL_3_WIDTH		:= '';
	P_COL_4_WIDTH		:= '';
	P_COL_5_WIDTH		:= '';
	P_COL_6_WIDTH		:= '';
	P_COL_7_WIDTH		:= '';
	P_COL_8_WIDTH		:= '';
	P_COL_9_WIDTH		:= '';
	P_COL_10_WIDTH		:= '';
	------------------------------------------
	-- DOMAIN
	-- POP LIST
	-- you can add the width for displayed list columns.
	P_COL_LST_1_WIDTH		:= '';
	P_COL_LST_2_WIDTH		:= '';
	P_COL_LST_3_WIDTH		:= '';
	P_COL_LST_4_WIDTH		:= '';
	P_COL_LST_5_WIDTH		:= '';
	------------------------------------------
	-- CHECK BOX
	-- the check box column is fixed width.
	------------------------------------------
	-- to make a valid format to a hijri and greg date columns you must type: HDATE for hijry data column,GDATE for gren date column, null for others data types columns
	P_DP_COL_1			:= '';
	P_DP_COL_2			:= '';
	P_DP_COL_3			:= '';
	P_DP_COL_4			:= '';
	P_DP_COL_5			:= '';
	P_DP_COL_6			:= '';
	P_DP_COL_7			:= '';
	P_DP_COL_8			:= '';
	P_DP_COL_9			:= '';
	P_DP_COL_10			:= '';
	------------------------------------------
	-- after fill all previous parameters you can call a general lov form:
	CALL_GENERAL_LOV
	(
	P_TAB_NAME,
	P_WHR_STMNT,
	P_WINDOW_TITLE,
	P_COL_1,
	P_COL_2,
	P_COL_3,
	P_COL_4,
	P_COL_5,
	P_COL_6,
	P_COL_7,
	P_COL_8,
	P_COL_9,
	P_COL_10,
	P_COL_LST_1,
	P_COL_LST_2,
	P_COL_LST_3,
	P_COL_LST_4,
	P_COL_LST_5,
	P_COL_CHK_1,
	P_COL_CHK_2,
	P_COL_CHK_3,
	P_COL_CHK_4,
	P_COL_CHK_5,
	P_COL_HIDE_1,
	P_COL_HIDE_2,
	P_COL_HIDE_3,
	P_COL_HIDE_4,
	P_COL_HIDE_5,
	P_COL_HIDE_6,
	P_COL_HIDE_7,
	P_COL_HIDE_8,
	P_COL_HIDE_9,
	P_COL_HIDE_10,
	P_COL_1_TITLE,
	P_COL_2_TITLE,
	P_COL_3_TITLE,
	P_COL_4_TITLE,
	P_COL_5_TITLE,
	P_COL_6_TITLE,
	P_COL_7_TITLE,
	P_COL_8_TITLE,
	P_COL_9_TITLE,
	P_COL_10_TITLE,
	P_COL_LST_1_TITLE,
	P_COL_LST_2_TITLE,
	P_COL_LST_3_TITLE,
	P_COL_LST_4_TITLE,
	P_COL_LST_5_TITLE,
	P_COL_CHK_1_TITLE,
	P_COL_CHK_2_TITLE,
	P_COL_CHK_3_TITLE,
	P_COL_CHK_4_TITLE,
	P_COL_CHK_5_TITLE,
	P_COL_1_WIDTH,
	P_COL_2_WIDTH,
	P_COL_3_WIDTH,
	P_COL_4_WIDTH,
	P_COL_5_WIDTH,
	P_COL_6_WIDTH,
	P_COL_7_WIDTH,
	P_COL_8_WIDTH,
	P_COL_9_WIDTH,
	P_COL_10_WIDTH,
	P_COL_LST_1_WIDTH,
	P_COL_LST_2_WIDTH,
	P_COL_LST_3_WIDTH,
	P_COL_LST_4_WIDTH,
	P_COL_LST_5_WIDTH,
	P_DP_COL_1,
	P_DP_COL_2,
	P_DP_COL_3,
	P_DP_COL_4,
	P_DP_COL_5,
	P_DP_COL_6,
	P_DP_COL_7,
	P_DP_COL_8,
	P_DP_COL_9,
	P_DP_COL_10,
	P_GLOB_COL_1, -- OUT
	P_GLOB_COL_2, -- OUT
	P_GLOB_COL_3, -- OUT
	P_GLOB_COL_4, -- OUT
	P_GLOB_COL_5, -- OUT
	P_GLOB_COL_6, -- OUT
	P_GLOB_COL_7, -- OUT
	P_GLOB_COL_8, -- OUT
	P_GLOB_COL_9, -- OUT
	P_GLOB_COL_10, -- OUT
	P_GLOB_COL_LST_1, -- OUT
	P_GLOB_COL_LST_2, -- OUT
	P_GLOB_COL_LST_3, -- OUT
	P_GLOB_COL_LST_4, -- OUT
	P_GLOB_COL_LST_5, -- OUT
	P_GLOB_COL_CHK_1, -- OUT
	P_GLOB_COL_CHK_2, -- OUT
	P_GLOB_COL_CHK_3, -- OUT
	P_GLOB_COL_CHK_4, -- OUT
	P_GLOB_COL_CHK_5, -- OUT
	P_GLOB_COL_HIDE_1, -- OUT
	P_GLOB_COL_HIDE_2, -- OUT
	P_GLOB_COL_HIDE_3, -- OUT
	P_GLOB_COL_HIDE_4, -- OUT
	P_GLOB_COL_HIDE_5, -- OUT
	P_GLOB_COL_HIDE_6, -- OUT
	P_GLOB_COL_HIDE_7, -- OUT
	P_GLOB_COL_HIDE_8, -- OUT
	P_GLOB_COL_HIDE_9, -- OUT
	P_GLOB_COL_HIDE_10 -- OUT
	)
	;
	-------------
	-- ASSIGN VALUES RETRIEVED FROM LOV TO FIELDS IN A CALLING FORM
	IF P_GLOB_COL_1 IS NOT NULL THEN
		:REP_NBR := P_GLOB_COL_1;
	END IF;
	-- etc .....
	IF P_GLOB_COL_2 IS NOT NULL THEN
		:REP_NAME := P_GLOB_COL_2;
	END IF;
END;
```

### PU CALL_PORTS_LOV (Procedure, 350 lines)

```plsql
PROCEDURE call_ports_lov IS
	P_TAB_NAME				VARCHAR2(30);
	P_WHR_STMNT				VARCHAR2(2000);
	P_WINDOW_TITLE			VARCHAR2(100);
	P_COL_1				VARCHAR2(1000);
	P_COL_2				VARCHAR2(1000);
	P_COL_3				VARCHAR2(1000);
	P_COL_4				VARCHAR2(1000);
	P_COL_5				VARCHAR2(1000);
	P_COL_6				VARCHAR2(1000);
	P_COL_7				VARCHAR2(1000);
	P_COL_8				VARCHAR2(1000);
	P_COL_9				VARCHAR2(1000);
	P_COL_10				VARCHAR2(1000);
	P_COL_LST_1				VARCHAR2(1000);
	P_COL_LST_2				VARCHAR2(1000);
	P_COL_LST_3				VARCHAR2(1000);
	P_COL_LST_4				VARCHAR2(1000);
	P_COL_LST_5				VARCHAR2(1000);
	P_COL_CHK_1				VARCHAR2(1000);
	P_COL_CHK_2				VARCHAR2(1000);
	P_COL_CHK_3				VARCHAR2(1000);
	P_COL_CHK_4				VARCHAR2(1000);
	P_COL_CHK_5				VARCHAR2(1000);
	P_COL_HIDE_1			VARCHAR2(1000);
	P_COL_HIDE_2			VARCHAR2(1000);
	P_COL_HIDE_3			VARCHAR2(1000);
	P_COL_HIDE_4			VARCHAR2(1000);
	P_COL_HIDE_5			VARCHAR2(1000);
	P_COL_HIDE_6			VARCHAR2(1000);
	P_COL_HIDE_7			VARCHAR2(1000);
	P_COL_HIDE_8			VARCHAR2(1000);
	P_COL_HIDE_9			VARCHAR2(1000);
	P_COL_HIDE_10			VARCHAR2(1000);
	P_COL_1_TITLE			VARCHAR2(70);
	P_COL_2_TITLE			VARCHAR2(70);
	P_COL_3_TITLE			VARCHAR2(70);
	P_COL_4_TITLE			VARCHAR2(70);
	P_COL_5_TITLE			VARCHAR2(70);
	P_COL_6_TITLE			VARCHAR2(70);
	P_COL_7_TITLE			VARCHAR2(70);
	P_COL_8_TITLE			VARCHAR2(70);
	P_COL_9_TITLE			VARCHAR2(70);
	P_COL_10_TITLE			VARCHAR2(70);
	P_COL_LST_1_TITLE			VARCHAR2(70);
	P_COL_LST_2_TITLE			VARCHAR2(70);
	P_COL_LST_3_TITLE			VARCHAR2(70);
	P_COL_LST_4_TITLE			VARCHAR2(70);
	P_COL_LST_5_TITLE			VARCHAR2(70);
	P_COL_CHK_1_TITLE			VARCHAR2(70);
	P_COL_CHK_2_TITLE			VARCHAR2(70);
	P_COL_CHK_3_TITLE			VARCHAR2(70);
	P_COL_CHK_4_TITLE			VARCHAR2(70);
	P_COL_CHK_5_TITLE			VARCHAR2(70);
	P_COL_1_WIDTH			NUMBER;
	P_COL_2_WIDTH			NUMBER;
	P_COL_3_WIDTH			NUMBER;
	P_COL_4_WIDTH			NUMBER;
	P_COL_5_WIDTH			NUMBER;
	P_COL_6_WIDTH			NUMBER;
	P_COL_7_WIDTH			NUMBER;
	P_COL_8_WIDTH			NUMBER;
	P_COL_9_WIDTH			NUMBER;
	P_COL_10_WIDTH			NUMBER;
	P_COL_LST_1_WIDTH			NUMBER;
	P_COL_LST_2_WIDTH			NUMBER;
	P_COL_LST_3_WIDTH			NUMBER;
	P_COL_LST_4_WIDTH			NUMBER;
	P_COL_LST_5_WIDTH			NUMBER;
	P_DP_COL_1				VARCHAR2(30);
	P_DP_COL_2				VARCHAR2(30);
	P_DP_COL_3				VARCHAR2(30);
	P_DP_COL_4				VARCHAR2(30);
	P_DP_COL_5				VARCHAR2(30);
	P_DP_COL_6				VARCHAR2(30);
	P_DP_COL_7				VARCHAR2(30);
	P_DP_COL_8				VARCHAR2(30);
	P_DP_COL_9				VARCHAR2(30);
	P_DP_COL_10				VARCHAR2(30);
	P_GLOB_COL_1			VARCHAR2(200);
	P_GLOB_COL_2			VARCHAR2(200);
	P_GLOB_COL_3			VARCHAR2(200);
	P_GLOB_COL_4			VARCHAR2(200);
	P_GLOB_COL_5			VARCHAR2(200);
	P_GLOB_COL_6			VARCHAR2(200);
	P_GLOB_COL_7			VARCHAR2(200);
	P_GLOB_COL_8			VARCHAR2(200);
	P_GLOB_COL_9			VARCHAR2(200);
	P_GLOB_COL_10			VARCHAR2(200);
	P_GLOB_COL_LST_1			VARCHAR2(200);
	P_GLOB_COL_LST_2			VARCHAR2(200);
	P_GLOB_COL_LST_3			VARCHAR2(200);
	P_GLOB_COL_LST_4			VARCHAR2(200);
	P_GLOB_COL_LST_5			VARCHAR2(200);
	P_GLOB_COL_CHK_1			VARCHAR2(200);
	P_GLOB_COL_CHK_2			VARCHAR2(200);
	P_GLOB_COL_CHK_3			VARCHAR2(200);
	P_GLOB_COL_CHK_4			VARCHAR2(200);
	P_GLOB_COL_CHK_5			VARCHAR2(200);
	P_GLOB_COL_HIDE_1			VARCHAR2(200);
	P_GLOB_COL_HIDE_2			VARCHAR2(200);
	P_GLOB_COL_HIDE_3			VARCHAR2(200);
	P_GLOB_COL_HIDE_4			VARCHAR2(200);
	P_GLOB_COL_HIDE_5			VARCHAR2(200);
	P_GLOB_COL_HIDE_6			VARCHAR2(200);
	P_GLOB_COL_HIDE_7			VARCHAR2(200);
	P_GLOB_COL_HIDE_8			VARCHAR2(200);
	P_GLOB_COL_HIDE_9			VARCHAR2(200);
	P_GLOB_COL_HIDE_10		VARCHAR2(200);
BEGIN
	-- type the following parameters: table name and where statement if found and form title if you leave form title null the default is: "????? ??????????"
	P_TAB_NAME			:= 'SD_PORTS';
	P_WHR_STMNT			:= 'where port_cd = '||:parameter.P_CURR_PORT_CD||' and PORT_TYPE = 1 AND PORT_STATUS = 1 ORDER BY port_cd';
	P_WINDOW_TITLE		:= '';
	------------------------------------------
	-- TEXT ITEM
	-- add normal text columns that will be displayed in a form (up to 10 columns)
	-- the columns that will be displayed in a form that you type a parameter to it, if you leave the parameter name null then the column is hide.
	P_COL_1			:= 'PORT_CD';
	P_COL_2			:= '(SELECT TYPE_NAME FROM PORT_TYPES WHERE TYPE_ID = FL.PORT_TYPE)'; -- SELECT STATEMENT "NOTE THAT ALIAS IS fl"
	P_COL_3			:= 'PORT_NAME';
	P_COL_4			:= '';
	P_COL_5			:= '';
	P_COL_6			:= '';
	P_COL_7			:= '';
	P_COL_8			:= '';
	P_COL_9			:= '';
	P_COL_10			:= '';
	------------------------------------------
	--DOMAIN
	--LIST ITEMS "POP LIST"
	-- you can also add list items that come from domain to a form
	P_COL_LST_1			:= '';
	P_COL_LST_2			:= '';
	P_COL_LST_3			:= '';
	P_COL_LST_4			:= '';
	P_COL_LST_5			:= '';
	------------------------------------------
	-- you can add check boxes to a form
	-- CHECK BOX
	P_COL_CHK_1			:= '';
	P_COL_CHK_2			:= '';
	P_COL_CHK_3			:= '';
	P_COL_CHK_4			:= '';
	P_COL_CHK_5			:= '';
	------------------------------------------
	-- you can also add some hide columns in a form, hence you can retrieve it in a form
	P_COL_HIDE_1		:= '';
	P_COL_HIDE_2		:= '';
	P_COL_HIDE_3		:= '';
	P_COL_HIDE_4		:= '';
	P_COL_HIDE_5		:= '';
	P_COL_HIDE_6		:= '';
	P_COL_HIDE_7		:= '';
	P_COL_HIDE_8		:= '';
	P_COL_HIDE_9		:= '';
	P_COL_HIDE_10		:= '';
	------------------------------------------
	-- TEXT
	-- you must type a titles to the displayed columns in a form
	-- if you ignore type the title for a column it will be displayed in a form without a tiltle unless this column is defined in rg_database_objects table
	P_COL_1_TITLE		:= 'رقم المنفذ';
	P_COL_2_TITLE		:= 'نوع المنفذ';
	P_COL_3_TITLE		:= 'اسم المنفذ';
	P_COL_4_TITLE		:= '';
	P_COL_5_TITLE		:= '';
	P_COL_6_TITLE		:= '';
	P_COL_7_TITLE		:= '';
	P_COL_8_TITLE		:= '';
	P_COL_9_TITLE		:= '';
	P_COL_10_TITLE		:= '';
	------------------------------------------
	-- DOMAIN
	-- POP LIST
	-- add the title for a list item column
	P_COL_LST_1_TITLE		:= '';
	P_COL_LST_2_TITLE		:= '';
	P_COL_LST_3_TITLE		:= '';
	P_COL_LST_4_TITLE		:= '';
	P_COL_LST_5_TITLE		:= '';
	------------------------------------------
	-- add the title for check box column
	-- CHECK BOX
	P_COL_CHK_1_TITLE		:= '';
	P_COL_CHK_2_TITLE		:= '';
	P_COL_CHK_3_TITLE		:= '';
	P_COL_CHK_4_TITLE		:= '';
	P_COL_CHK_5_TITLE		:= '';
	------------------------------------------
	---------
	-- TEXT
	-- you can add the width for displayed text columns by a rate between columns and others as the follwoing:
	P_COL_1_WIDTH		:= '1';
	P_COL_2_WIDTH		:= '1';
	P_COL_3_WIDTH		:= '3';
	P_COL_4_WIDTH		:= '';
	P_COL_5_WIDTH		:= '';
	P_COL_6_WIDTH		:= '';
	P_COL_7_WIDTH		:= '';
	P_COL_8_WIDTH		:= '';
	P_COL_9_WIDTH		:= '';
	P_COL_10_WIDTH		:= '';
	------------------------------------------
	-- DOMAIN
	-- POP LIST
	-- you can add the width for displayed list columns.
	P_COL_LST_1_WIDTH		:= '';
	P_COL_LST_2_WIDTH		:= '';
	P_COL_LST_3_WIDTH		:= '';
	P_COL_LST_4_WIDTH		:= '';
	P_COL_LST_5_WIDTH		:= '';
	------------------------------------------
	-- CHECK BOX
	-- the check box column is fixed width.
	------------------------------------------
	-- to make a valid format to a hijri and greg date columns you must type: HDATE for hijry data column,GDATE for gren date column, null for others data types columns
	P_DP_COL_1			:= '';
	P_DP_COL_2			:= '';
	P_DP_COL_3			:= '';
	P_DP_COL_4			:= '';
	P_DP_COL_5			:= '';
	P_DP_COL_6			:= '';
	P_DP_COL_7			:= '';
	P_DP_COL_8			:= '';
	P_DP_COL_9			:= '';
	P_DP_COL_10			:= '';
	------------------------------------------
	-- after fill all previous parameters you can call a general lov form:
	CALL_GENERAL_LOV
	(
	P_TAB_NAME,
	P_WHR_STMNT,
	P_WINDOW_TITLE,
	P_COL_1,
	P_COL_2,
	P_COL_3,
	P_COL_4,
	P_COL_5,
	P_COL_6,
	P_COL_7,
	P_COL_8,
	P_COL_9,
	P_COL_10,
	P_COL_LST_1,
	P_COL_LST_2,
	P_COL_LST_3,
	P_COL_LST_4,
	P_COL_LST_5,
	P_COL_CHK_1,
	P_COL_CHK_2,
	P_COL_CHK_3,
	P_COL_CHK_4,
	P_COL_CHK_5,
	P_COL_HIDE_1,
	P_COL_HIDE_2,
	P_COL_HIDE_3,
	P_COL_HIDE_4,
	P_COL_HIDE_5,
	P_COL_HIDE_6,
	P_COL_HIDE_7,
	P_COL_HIDE_8,
	P_COL_HIDE_9,
	P_COL_HIDE_10,
	P_COL_1_TITLE,
	P_COL_2_TITLE,
	P_COL_3_TITLE,
	P_COL_4_TITLE,
	P_COL_5_TITLE,
	P_COL_6_TITLE,
	P_COL_7_TITLE,
	P_COL_8_TITLE,
	P_COL_9_TITLE,
	P_COL_10_TITLE,
	P_COL_LST_1_TITLE,
	P_COL_LST_2_TITLE,
	P_COL_LST_3_TITLE,
	P_COL_LST_4_TITLE,
	P_COL_LST_5_TITLE,
	P_COL_CHK_1_TITLE,
	P_COL_CHK_2_TITLE,
	P_COL_CHK_3_TITLE,
	P_COL_CHK_4_TITLE,
	P_COL_CHK_5_TITLE,
	P_COL_1_WIDTH,
	P_COL_2_WIDTH,
	P_COL_3_WIDTH,
	P_COL_4_WIDTH,
	P_COL_5_WIDTH,
	P_COL_6_WIDTH,
	P_COL_7_WIDTH,
	P_COL_8_WIDTH,
	P_COL_9_WIDTH,
	P_COL_10_WIDTH,
	P_COL_LST_1_WIDTH,
	P_COL_LST_2_WIDTH,
	P_COL_LST_3_WIDTH,
	P_COL_LST_4_WIDTH,
	P_COL_LST_5_WIDTH,
	P_DP_COL_1,
	P_DP_COL_2,
	P_DP_COL_3,
	P_DP_COL_4,
	P_DP_COL_5,
	P_DP_COL_6,
	P_DP_COL_7,
	P_DP_COL_8,
	P_DP_COL_9,
	P_DP_COL_10,
	P_GLOB_COL_1, -- OUT
	P_GLOB_COL_2, -- OUT
	P_GLOB_COL_3, -- OUT
	P_GLOB_COL_4, -- OUT
	P_GLOB_COL_5, -- OUT
	P_GLOB_COL_6, -- OUT
	P_GLOB_COL_7, -- OUT
	P_GLOB_COL_8, -- OUT
	P_GLOB_COL_9, -- OUT
	P_GLOB_COL_10, -- OUT
	P_GLOB_COL_LST_1, -- OUT
	P_GLOB_COL_LST_2, -- OUT
	P_GLOB_COL_LST_3, -- OUT
	P_GLOB_COL_LST_4, -- OUT
	P_GLOB_COL_LST_5, -- OUT
	P_GLOB_COL_CHK_1, -- OUT
	P_GLOB_COL_CHK_2, -- OUT
	P_GLOB_COL_CHK_3, -- OUT
	P_GLOB_COL_CHK_4, -- OUT
	P_GLOB_COL_CHK_5, -- OUT
	P_GLOB_COL_HIDE_1, -- OUT
	P_GLOB_COL_HIDE_2, -- OUT
	P_GLOB_COL_HIDE_3, -- OUT
	P_GLOB_COL_HIDE_4, -- OUT
	P_GLOB_COL_HIDE_5, -- OUT
	P_GLOB_COL_HIDE_6, -- OUT
	P_GLOB_COL_HIDE_7, -- OUT
	P_GLOB_COL_HIDE_8, -- OUT
	P_GLOB_COL_HIDE_9, -- OUT
	P_GLOB_COL_HIDE_10 -- OUT
	)
	;
	-------------
	-- ASSIGN VALUES RETRIEVED FROM LOV TO FIELDS IN A CALLING FORM
	IF P_GLOB_COL_1 IS NOT NULL THEN
		:cntnr_closing.PORT_CD := P_GLOB_COL_1;
	END IF;
	-- etc .....
	IF P_GLOB_COL_3 IS NOT NULL THEN
		:PORT_NAME := P_GLOB_COL_3;
	END IF;
END;
```

### PU CALL_ISN_LOV (Procedure, 364 lines)

```plsql
PROCEDURE call_isn_lov IS
	P_TAB_NAME				VARCHAR2(30);
	P_WHR_STMNT				VARCHAR2(2000);
	P_WINDOW_TITLE			VARCHAR2(100);
	P_COL_1				VARCHAR2(1000);
	P_COL_2				VARCHAR2(1000);
	P_COL_3				VARCHAR2(1000);
	P_COL_4				VARCHAR2(1000);
	P_COL_5				VARCHAR2(1000);
	P_COL_6				VARCHAR2(1000);
	P_COL_7				VARCHAR2(1000);
	P_COL_8				VARCHAR2(1000);
	P_COL_9				VARCHAR2(1000);
	P_COL_10				VARCHAR2(1000);
	P_COL_LST_1				VARCHAR2(1000);
	P_COL_LST_2				VARCHAR2(1000);
	P_COL_LST_3				VARCHAR2(1000);
	P_COL_LST_4				VARCHAR2(1000);
	P_COL_LST_5				VARCHAR2(1000);
	P_COL_CHK_1				VARCHAR2(1000);
	P_COL_CHK_2				VARCHAR2(1000);
	P_COL_CHK_3				VARCHAR2(1000);
	P_COL_CHK_4				VARCHAR2(1000);
	P_COL_CHK_5				VARCHAR2(1000);
	P_COL_HIDE_1			VARCHAR2(1000);
	P_COL_HIDE_2			VARCHAR2(1000);
	P_COL_HIDE_3			VARCHAR2(1000);
	P_COL_HIDE_4			VARCHAR2(1000);
	P_COL_HIDE_5			VARCHAR2(1000);
	P_COL_HIDE_6			VARCHAR2(1000);
	P_COL_HIDE_7			VARCHAR2(1000);
	P_COL_HIDE_8			VARCHAR2(1000);
	P_COL_HIDE_9			VARCHAR2(1000);
	P_COL_HIDE_10			VARCHAR2(1000);
	P_COL_1_TITLE			VARCHAR2(70);
	P_COL_2_TITLE			VARCHAR2(70);
	P_COL_3_TITLE			VARCHAR2(70);
	P_COL_4_TITLE			VARCHAR2(70);
	P_COL_5_TITLE			VARCHAR2(70);
	P_COL_6_TITLE			VARCHAR2(70);
	P_COL_7_TITLE			VARCHAR2(70);
	P_COL_8_TITLE			VARCHAR2(70);
	P_COL_9_TITLE			VARCHAR2(70);
	P_COL_10_TITLE			VARCHAR2(70);
	P_COL_LST_1_TITLE			VARCHAR2(70);
	P_COL_LST_2_TITLE			VARCHAR2(70);
	P_COL_LST_3_TITLE			VARCHAR2(70);
	P_COL_LST_4_TITLE			VARCHAR2(70);
	P_COL_LST_5_TITLE			VARCHAR2(70);
	P_COL_CHK_1_TITLE			VARCHAR2(70);
	P_COL_CHK_2_TITLE			VARCHAR2(70);
	P_COL_CHK_3_TITLE			VARCHAR2(70);
	P_COL_CHK_4_TITLE			VARCHAR2(70);
	P_COL_CHK_5_TITLE			VARCHAR2(70);
	P_COL_1_WIDTH			NUMBER;
	P_COL_2_WIDTH			NUMBER;
	P_COL_3_WIDTH			NUMBER;
	P_COL_4_WIDTH			NUMBER;
	P_COL_5_WIDTH			NUMBER;
	P_COL_6_WIDTH			NUMBER;
	P_COL_7_WIDTH			NUMBER;
	P_COL_8_WIDTH			NUMBER;
	P_COL_9_WIDTH			NUMBER;
	P_COL_10_WIDTH			NUMBER;
	P_COL_LST_1_WIDTH			NUMBER;
	P_COL_LST_2_WIDTH			NUMBER;
	P_COL_LST_3_WIDTH			NUMBER;
	P_COL_LST_4_WIDTH			NUMBER;
	P_COL_LST_5_WIDTH			NUMBER;
	P_DP_COL_1				VARCHAR2(30);
	P_DP_COL_2				VARCHAR2(30);
	P_DP_COL_3				VARCHAR2(30);
	P_DP_COL_4				VARCHAR2(30);
	P_DP_COL_5				VARCHAR2(30);
	P_DP_COL_6				VARCHAR2(30);
	P_DP_COL_7				VARCHAR2(30);
	P_DP_COL_8				VARCHAR2(30);
	P_DP_COL_9				VARCHAR2(30);
	P_DP_COL_10				VARCHAR2(30);
	P_GLOB_COL_1			VARCHAR2(200);
	P_GLOB_COL_2			VARCHAR2(200);
	P_GLOB_COL_3			VARCHAR2(200);
	P_GLOB_COL_4			VARCHAR2(200);
	P_GLOB_COL_5			VARCHAR2(200);
	P_GLOB_COL_6			VARCHAR2(200);
	P_GLOB_COL_7			VARCHAR2(200);
	P_GLOB_COL_8			VARCHAR2(200);
	P_GLOB_COL_9			VARCHAR2(200);
	P_GLOB_COL_10			VARCHAR2(200);
	P_GLOB_COL_LST_1			VARCHAR2(200);
	P_GLOB_COL_LST_2			VARCHAR2(200);
	P_GLOB_COL_LST_3			VARCHAR2(200);
	P_GLOB_COL_LST_4			VARCHAR2(200);
	P_GLOB_COL_LST_5			VARCHAR2(200);
	P_GLOB_COL_CHK_1			VARCHAR2(200);
	P_GLOB_COL_CHK_2			VARCHAR2(200);
	P_GLOB_COL_CHK_3			VARCHAR2(200);
	P_GLOB_COL_CHK_4			VARCHAR2(200);
	P_GLOB_COL_CHK_5			VARCHAR2(200);
	P_GLOB_COL_HIDE_1			VARCHAR2(200);
	P_GLOB_COL_HIDE_2			VARCHAR2(200);
	P_GLOB_COL_HIDE_3			VARCHAR2(200);
	P_GLOB_COL_HIDE_4			VARCHAR2(200);
	P_GLOB_COL_HIDE_5			VARCHAR2(200);
	P_GLOB_COL_HIDE_6			VARCHAR2(200);
	P_GLOB_COL_HIDE_7			VARCHAR2(200);
	P_GLOB_COL_HIDE_8			VARCHAR2(200);
	P_GLOB_COL_HIDE_9			VARCHAR2(200);
	P_GLOB_COL_HIDE_10		VARCHAR2(200);
BEGIN
	-- type the following parameters: table name and where statement if found and form title if you leave form title null the default is: "????? ??????????"
	P_TAB_NAME			:= 'CNTNR_CLOSING';
	IF :CNTNR_CLOSING.port_cd IS NOT NULL THEN
		P_WHR_STMNT			:= 'WHERE port_cd = '||:CNTNR_CLOSING.port_cd||' ORDER BY PORT_CD,CNTNR_CLOSING_ISN';
	ELSE
		P_WHR_STMNT			:= 'ORDER BY PORT_CD,CNTNR_CLOSING_ISN';
	END IF;
	P_WINDOW_TITLE		:= '';
	------------------------------------------
	-- TEXT ITEM
	-- add normal text columns that will be displayed in a form (up to 10 columns)
	-- the columns that will be displayed in a form that you type a parameter to it, if you leave the parameter name null then the column is hide.
	P_COL_1			:= 'CNTNR_CLOSING_ISN';
	P_COL_2			:= 'CNTNR_CLOSING_DT';
	P_COL_3			:= 'CNTNR_MRK';
	P_COL_4			:= '';
	P_COL_5			:= '';
	P_COL_6			:= '';
	P_COL_7			:= '';
	P_COL_8			:= '';
	P_COL_9			:= '';
	P_COL_10			:= '';
	------------------------------------------
	--DOMAIN
	--LIST ITEMS "POP LIST"
	-- you can also add list items that come from domain to a form
	P_COL_LST_1			:= '';
	P_COL_LST_2			:= '';
	P_COL_LST_3			:= '';
	P_COL_LST_4			:= '';
	P_COL_LST_5			:= '';
	------------------------------------------
	-- you can add check boxes to a form
	-- CHECK BOX
	P_COL_CHK_1			:= '';
	P_COL_CHK_2			:= '';
	P_COL_CHK_3			:= '';
	P_COL_CHK_4			:= '';
	P_COL_CHK_5			:= '';
	------------------------------------------
	-- you can also add some hide columns in a form, hence you can retrieve it in a form
	P_COL_HIDE_1		:= 'PORT_CD';
	P_COL_HIDE_2		:= '';
	P_COL_HIDE_3		:= '';
	P_COL_HIDE_4		:= '';
	P_COL_HIDE_5		:= '';
	P_COL_HIDE_6		:= '';
	P_COL_HIDE_7		:= '';
	P_COL_HIDE_8		:= '';
	P_COL_HIDE_9		:= '';
	P_COL_HIDE_10		:= '';
	------------------------------------------
	-- TEXT
	-- you must type a titles to the displayed columns in a form
	-- if you ignore type the title for a column it will be displayed in a form without a tiltle unless this column is defined in rg_database_objects table
	P_COL_1_TITLE		:= 'رقم الطلب';
	P_COL_2_TITLE		:= 'تاريخ الطلب';
	P_COL_3_TITLE		:= 'رقم الحاوية';
	P_COL_4_TITLE		:= '';
	P_COL_5_TITLE		:= '';
	P_COL_6_TITLE		:= '';
	P_COL_7_TITLE		:= '';
	P_COL_8_TITLE		:= '';
	P_COL_9_TITLE		:= '';
	P_COL_10_TITLE		:= '';
	------------------------------------------
	-- DOMAIN
	-- POP LIST
	-- add the title for a list item column
	P_COL_LST_1_TITLE		:= '';
	P_COL_LST_2_TITLE		:= '';
	P_COL_LST_3_TITLE		:= '';
	P_COL_LST_4_TITLE		:= '';
	P_COL_LST_5_TITLE		:= '';
	------------------------------------------
	-- add the title for check box column
	-- CHECK BOX
	P_COL_CHK_1_TITLE		:= '';
	P_COL_CHK_2_TITLE		:= '';
	P_COL_CHK_3_TITLE		:= '';
	P_COL_CHK_4_TITLE		:= '';
	P_COL_CHK_5_TITLE		:= '';
	------------------------------------------
	---------
	-- TEXT
	-- you can add the width for displayed text columns by a rate between columns and others as the follwoing:
	P_COL_1_WIDTH		:= '1';
	P_COL_2_WIDTH		:= '1';
	P_COL_3_WIDTH		:= '1';
	P_COL_4_WIDTH		:= '';
	P_COL_5_WIDTH		:= '';
	P_COL_6_WIDTH		:= '';
	P_COL_7_WIDTH		:= '';
	P_COL_8_WIDTH		:= '';
	P_COL_9_WIDTH		:= '';
	P_COL_10_WIDTH		:= '';
	------------------------------------------
	-- DOMAIN
	-- POP LIST
	-- you can add the width for displayed list columns.
	P_COL_LST_1_WIDTH		:= '';
	P_COL_LST_2_WIDTH		:= '';
	P_COL_LST_3_WIDTH		:= '';
	P_COL_LST_4_WIDTH		:= '';
	P_COL_LST_5_WIDTH		:= '';
	------------------------------------------
	-- CHECK BOX
	-- the check box column is fixed width.
	------------------------------------------
	-- to make a valid format to a hijri and greg date columns you must type: HDATE for hijry data column,GDATE for gren date column, null for others data types columns
	P_DP_COL_1			:= '';
	P_DP_COL_2			:= 'HDATE';
	P_DP_COL_3			:= '';
	P_DP_COL_4			:= '';
	P_DP_COL_5			:= '';
	P_DP_COL_6			:= '';
	P_DP_COL_7			:= '';
	P_DP_COL_8			:= '';
	P_DP_COL_9			:= '';
	P_DP_COL_10			:= '';
	------------------------------------------
	-- after fill all previous parameters you can call a general lov form:
	CALL_GENERAL_LOV
	(
	P_TAB_NAME,
	P_WHR_STMNT,
	P_WINDOW_TITLE,
	P_COL_1,
	P_COL_2,
	P_COL_3,
	P_COL_4,
	P_COL_5,
	P_COL_6,
	P_COL_7,
	P_COL_8,
	P_COL_9,
	P_COL_10,
	P_COL_LST_1,
	P_COL_LST_2,
	P_COL_LST_3,
	P_COL_LST_4,
	P_COL_LST_5,
	P_COL_CHK_1,
	P_COL_CHK_2,
	P_COL_CHK_3,
	P_COL_CHK_4,
	P_COL_CHK_5,
	P_COL_HIDE_1,
	P_COL_HIDE_2,
	P_COL_HIDE_3,
	P_COL_HIDE_4,
	P_COL_HIDE_5,
	P_COL_HIDE_6,
	P_COL_HIDE_7,
	P_COL_HIDE_8,
	P_COL_HIDE_9,
	P_COL_HIDE_10,
	P_COL_1_TITLE,
	P_COL_2_TITLE,
	P_COL_3_TITLE,
	P_COL_4_TITLE,
	P_COL_5_TITLE,
	P_COL_6_TITLE,
	P_COL_7_TITLE,
	P_COL_8_TITLE,
	P_COL_9_TITLE,
	P_COL_10_TITLE,
	P_COL_LST_1_TITLE,
	P_COL_LST_2_TITLE,
	P_COL_LST_3_TITLE,
	P_COL_LST_4_TITLE,
	P_COL_LST_5_TITLE,
	P_COL_CHK_1_TITLE,
	P_COL_CHK_2_TITLE,
	P_COL_CHK_3_TITLE,
	P_COL_CHK_4_TITLE,
	P_COL_CHK_5_TITLE,
	P_COL_1_WIDTH,
	P_COL_2_WIDTH,
	P_COL_3_WIDTH,
	P_COL_4_WIDTH,
	P_COL_5_WIDTH,
	P_COL_6_WIDTH,
	P_COL_7_WIDTH,
	P_COL_8_WIDTH,
	P_COL_9_WIDTH,
	P_COL_10_WIDTH,
	P_COL_LST_1_WIDTH,
	P_COL_LST_2_WIDTH,
	P_COL_LST_3_WIDTH,
	P_COL_LST_4_WIDTH,
	P_COL_LST_5_WIDTH,
	P_DP_COL_1,
	P_DP_COL_2,
	P_DP_COL_3,
	P_DP_COL_4,
	P_DP_COL_5,
	P_DP_COL_6,
	P_DP_COL_7,
	P_DP_COL_8,
	P_DP_COL_9,
	P_DP_COL_10,
	P_GLOB_COL_1, -- OUT
	P_GLOB_COL_2, -- OUT
	P_GLOB_COL_3, -- OUT
	P_GLOB_COL_4, -- OUT
	P_GLOB_COL_5, -- OUT
	P_GLOB_COL_6, -- OUT
	P_GLOB_COL_7, -- OUT
	P_GLOB_COL_8, -- OUT
	P_GLOB_COL_9, -- OUT
	P_GLOB_COL_10, -- OUT
	P_GLOB_COL_LST_1, -- OUT
	P_GLOB_COL_LST_2, -- OUT
	P_GLOB_COL_LST_3, -- OUT
	P_GLOB_COL_LST_4, -- OUT
	P_GLOB_COL_LST_5, -- OUT
	P_GLOB_COL_CHK_1, -- OUT
	P_GLOB_COL_CHK_2, -- OUT
	P_GLOB_COL_CHK_3, -- OUT
	P_GLOB_COL_CHK_4, -- OUT
	P_GLOB_COL_CHK_5, -- OUT
	P_GLOB_COL_HIDE_1, -- OUT
	P_GLOB_COL_HIDE_2, -- OUT
	P_GLOB_COL_HIDE_3, -- OUT
	P_GLOB_COL_HIDE_4, -- OUT
	P_GLOB_COL_HIDE_5, -- OUT
	P_GLOB_COL_HIDE_6, -- OUT
	P_GLOB_COL_HIDE_7, -- OUT
	P_GLOB_COL_HIDE_8, -- OUT
	P_GLOB_COL_HIDE_9, -- OUT
	P_GLOB_COL_HIDE_10 -- OUT
	)
	;
	-------------
	-- ASSIGN VALUES RETRIEVED FROM LOV TO FIELDS IN A CALLING FORM
	IF P_GLOB_COL_1 IS NOT NULL THEN
		:cntnr_closing.CNTNR_CLOSING_ISN := P_GLOB_COL_1;
	END IF;
      --
      IF P_GLOB_COL_2 IS NOT NULL THEN
		:cntnr_closing.CNTNR_CLOSING_DT := TO_DATE(P_GLOB_COL_2,'MI-MM-YYYY');
	END IF;
      --
      IF P_GLOB_COL_3 IS NOT NULL THEN
		:cntnr_closing.CNTNR_MRK := P_GLOB_COL_3;
	END IF;
	-- etc .....
	/*
	IF P_GLOB_COL_HIDE_1 IS NOT NULL THEN
		:cntnr_closing.PORT_CD := P_GLOB_COL_HIDE_1;
	END IF;
	*/
END;
```

### PU CALL_GENERAL_LOV (Procedure, 351 lines)

```plsql
PROCEDURE CALL_GENERAL_LOV
(
	P_TAB_NAME					IN	VARCHAR2,
	P_WHR_STMNT					IN	VARCHAR2,
	P_WINDOW_TITLE				IN	VARCHAR2,
	P_COL_1					IN	VARCHAR2,
	P_COL_2					IN	VARCHAR2,
	P_COL_3					IN	VARCHAR2,
	P_COL_4					IN	VARCHAR2,
	P_COL_5					IN	VARCHAR2,
	P_COL_6					IN	VARCHAR2,
	P_COL_7					IN	VARCHAR2,
	P_COL_8					IN	VARCHAR2,
	P_COL_9					IN	VARCHAR2,
	P_COL_10					IN	VARCHAR2,
	P_COL_LST_1					IN	VARCHAR2,
	P_COL_LST_2					IN	VARCHAR2,
	P_COL_LST_3					IN	VARCHAR2,
	P_COL_LST_4					IN	VARCHAR2,
	P_COL_LST_5					IN	VARCHAR2,
	P_COL_CHK_1					IN	VARCHAR2,
	P_COL_CHK_2					IN	VARCHAR2,
	P_COL_CHK_3					IN	VARCHAR2,
	P_COL_CHK_4					IN	VARCHAR2,
	P_COL_CHK_5					IN	VARCHAR2,
	P_COL_HIDE_1				IN	VARCHAR2,
	P_COL_HIDE_2				IN	VARCHAR2,
	P_COL_HIDE_3				IN	VARCHAR2,
	P_COL_HIDE_4				IN	VARCHAR2,
	P_COL_HIDE_5				IN	VARCHAR2,
	P_COL_HIDE_6				IN	VARCHAR2,
	P_COL_HIDE_7				IN	VARCHAR2,
	P_COL_HIDE_8				IN	VARCHAR2,
	P_COL_HIDE_9				IN	VARCHAR2,
	P_COL_HIDE_10				IN	VARCHAR2,
	P_COL_1_TITLE				IN	VARCHAR2,
	P_COL_2_TITLE				IN	VARCHAR2,
	P_COL_3_TITLE				IN	VARCHAR2,
	P_COL_4_TITLE				IN	VARCHAR2,
	P_COL_5_TITLE				IN	VARCHAR2,
	P_COL_6_TITLE				IN	VARCHAR2,
	P_COL_7_TITLE				IN	VARCHAR2,
	P_COL_8_TITLE				IN	VARCHAR2,
	P_COL_9_TITLE				IN	VARCHAR2,
	P_COL_10_TITLE				IN	VARCHAR2,
	P_COL_LST_1_TITLE				IN	VARCHAR2,
	P_COL_LST_2_TITLE				IN	VARCHAR2,
	P_COL_LST_3_TITLE				IN	VARCHAR2,
	P_COL_LST_4_TITLE				IN	VARCHAR2,
	P_COL_LST_5_TITLE				IN	VARCHAR2,
	P_COL_CHK_1_TITLE				IN	VARCHAR2,
	P_COL_CHK_2_TITLE				IN	VARCHAR2,
	P_COL_CHK_3_TITLE				IN	VARCHAR2,
	P_COL_CHK_4_TITLE				IN	VARCHAR2,
	P_COL_CHK_5_TITLE				IN	VARCHAR2,
	P_COL_1_WIDTH				IN	NUMBER,
	P_COL_2_WIDTH				IN	NUMBER,
	P_COL_3_WIDTH				IN	NUMBER,
	P_COL_4_WIDTH				IN	NUMBER,
	P_COL_5_WIDTH				IN	NUMBER,
	P_COL_6_WIDTH				IN	NUMBER,
	P_COL_7_WIDTH				IN	NUMBER,
	P_COL_8_WIDTH				IN	NUMBER,
	P_COL_9_WIDTH				IN	NUMBER,
	P_COL_10_WIDTH				IN	NUMBER,
	P_COL_LST_1_WIDTH				IN	NUMBER,
	P_COL_LST_2_WIDTH				IN	NUMBER,
	P_COL_LST_3_WIDTH				IN	NUMBER,
	P_COL_LST_4_WIDTH				IN	NUMBER,
	P_COL_LST_5_WIDTH				IN	NUMBER,
	P_DP_COL_1					IN	VARCHAR2,
	P_DP_COL_2					IN	VARCHAR2,
	P_DP_COL_3					IN	VARCHAR2,
	P_DP_COL_4					IN	VARCHAR2,
	P_DP_COL_5					IN	VARCHAR2,
	P_DP_COL_6					IN	VARCHAR2,
	P_DP_COL_7					IN	VARCHAR2,
	P_DP_COL_8					IN	VARCHAR2,
	P_DP_COL_9					IN	VARCHAR2,
	P_DP_COL_10					IN	VARCHAR2,
	P_GLOB_COL_1				OUT 	VARCHAR2,
	P_GLOB_COL_2				OUT 	VARCHAR2,
	P_GLOB_COL_3				OUT 	VARCHAR2,
	P_GLOB_COL_4				OUT 	VARCHAR2,
	P_GLOB_COL_5				OUT 	VARCHAR2,
	P_GLOB_COL_6				OUT 	VARCHAR2,
	P_GLOB_COL_7				OUT 	VARCHAR2,
	P_GLOB_COL_8				OUT 	VARCHAR2,
	P_GLOB_COL_9				OUT 	VARCHAR2,
	P_GLOB_COL_10				OUT 	VARCHAR2,
	P_GLOB_COL_LST_1				OUT 	VARCHAR2,
	P_GLOB_COL_LST_2				OUT 	VARCHAR2,
	P_GLOB_COL_LST_3				OUT 	VARCHAR2,
	P_GLOB_COL_LST_4				OUT 	VARCHAR2,
	P_GLOB_COL_LST_5				OUT 	VARCHAR2,
	P_GLOB_COL_CHK_1				OUT 	VARCHAR2,
	P_GLOB_COL_CHK_2				OUT 	VARCHAR2,
	P_GLOB_COL_CHK_3				OUT 	VARCHAR2,
	P_GLOB_COL_CHK_4				OUT 	VARCHAR2,
	P_GLOB_COL_CHK_5				OUT 	VARCHAR2,
	P_GLOB_COL_HIDE_1				OUT 	VARCHAR2,
	P_GLOB_COL_HIDE_2				OUT 	VARCHAR2,
	P_GLOB_COL_HIDE_3				OUT 	VARCHAR2,
	P_GLOB_COL_HIDE_4				OUT 	VARCHAR2,
	P_GLOB_COL_HIDE_5				OUT 	VARCHAR2,
	P_GLOB_COL_HIDE_6				OUT 	VARCHAR2,
	P_GLOB_COL_HIDE_7				OUT 	VARCHAR2,
	P_GLOB_COL_HIDE_8				OUT 	VARCHAR2,
	P_GLOB_COL_HIDE_9				OUT 	VARCHAR2,
	P_GLOB_COL_HIDE_10				OUT 	VARCHAR2
	)
IS
	pl_id   ParamList;
	pl_name VARCHAR2(100) := 'GENERAL_LOV';
	RET 		NUMBER;
BEGIN
	pl_id := Get_Parameter_List(pl_name);
	IF NOT Id_Null(pl_id) THEN
		Destroy_Parameter_List(pl_id);
	END IF;
	pl_id := Create_Parameter_List(pl_name);
	IF Id_Null(pl_id) THEN
		ret := Str.Dispalert('Error creating parameter list '||pl_name, 'SYSTEM_ERROR');
		RAISE Form_Trigger_Failure;
	END IF;
	--
	Add_Parameter(pl_id, 'P_WINDOW_TITLE', TEXT_PARAMETER,P_WINDOW_TITLE);
	Add_Parameter(pl_id, 'P_TAB_NAME', TEXT_PARAMETER,P_TAB_NAME);
	--
	Add_Parameter(pl_id, 'P_COL_1', TEXT_PARAMETER,P_COL_1);
	Add_Parameter(pl_id, 'P_COL_2', TEXT_PARAMETER,P_COL_2);
	Add_Parameter(pl_id, 'P_COL_3', TEXT_PARAMETER,P_COL_3);
	Add_Parameter(pl_id, 'P_COL_4', TEXT_PARAMETER,P_COL_4);
	Add_Parameter(pl_id, 'P_COL_5', TEXT_PARAMETER,P_COL_5);
	Add_Parameter(pl_id, 'P_COL_6', TEXT_PARAMETER,P_COL_6);
	Add_Parameter(pl_id, 'P_COL_7', TEXT_PARAMETER,P_COL_7);
	Add_Parameter(pl_id, 'P_COL_8', TEXT_PARAMETER,P_COL_8);
	Add_Parameter(pl_id, 'P_COL_9', TEXT_PARAMETER,P_COL_9);
	Add_Parameter(pl_id, 'P_COL_10', TEXT_PARAMETER,P_COL_10);
	--
	Add_Parameter(pl_id, 'P_COL_CHK_1', TEXT_PARAMETER,P_COL_CHK_1);
	Add_Parameter(pl_id, 'P_COL_CHK_2', TEXT_PARAMETER,P_COL_CHK_2);
	Add_Parameter(pl_id, 'P_COL_CHK_3', TEXT_PARAMETER,P_COL_CHK_3);
	Add_Parameter(pl_id, 'P_COL_CHK_4', TEXT_PARAMETER,P_COL_CHK_4);
	Add_Parameter(pl_id, 'P_COL_CHK_5', TEXT_PARAMETER,P_COL_CHK_5);
	--
	Add_Parameter(pl_id, 'P_COL_LST_1', TEXT_PARAMETER,P_COL_LST_1);
	Add_Parameter(pl_id, 'P_COL_LST_2', TEXT_PARAMETER,P_COL_LST_2);
	Add_Parameter(pl_id, 'P_COL_LST_3', TEXT_PARAMETER,P_COL_LST_3);
	Add_Parameter(pl_id, 'P_COL_LST_4', TEXT_PARAMETER,P_COL_LST_4);
	Add_Parameter(pl_id, 'P_COL_LST_5', TEXT_PARAMETER,P_COL_LST_5);
	--
	Add_Parameter(pl_id, 'P_COL_HIDE_1', TEXT_PARAMETER,P_COL_HIDE_1);
	Add_Parameter(pl_id, 'P_COL_HIDE_2', TEXT_PARAMETER,P_COL_HIDE_2);
	Add_Parameter(pl_id, 'P_COL_HIDE_3', TEXT_PARAMETER,P_COL_HIDE_3);
	Add_Parameter(pl_id, 'P_COL_HIDE_4', TEXT_PARAMETER,P_COL_HIDE_4);
	Add_Parameter(pl_id, 'P_COL_HIDE_5', TEXT_PARAMETER,P_COL_HIDE_5);
	Add_Parameter(pl_id, 'P_COL_HIDE_6', TEXT_PARAMETER,P_COL_HIDE_6);
	Add_Parameter(pl_id, 'P_COL_HIDE_7', TEXT_PARAMETER,P_COL_HIDE_7);
	Add_Parameter(pl_id, 'P_COL_HIDE_8', TEXT_PARAMETER,P_COL_HIDE_8);
	Add_Parameter(pl_id, 'P_COL_HIDE_9', TEXT_PARAMETER,P_COL_HIDE_9);
	Add_Parameter(pl_id, 'P_COL_HIDE_10', TEXT_PARAMETER,P_COL_HIDE_10);
	--
	Add_Parameter(pl_id, 'P_WHR_STMNT', TEXT_PARAMETER,P_WHR_STMNT);
	--
	Add_Parameter(pl_id, 'P_COL_1_TITLE', TEXT_PARAMETER,P_COL_1_TITLE);
	Add_Parameter(pl_id, 'P_COL_2_TITLE', TEXT_PARAMETER,P_COL_2_TITLE);
	Add_Parameter(pl_id, 'P_COL_3_TITLE', TEXT_PARAMETER,P_COL_3_TITLE);
	Add_Parameter(pl_id, 'P_COL_4_TITLE', TEXT_PARAMETER,P_COL_4_TITLE);
	Add_Parameter(pl_id, 'P_COL_5_TITLE', TEXT_PARAMETER,P_COL_5_TITLE);
	Add_Parameter(pl_id, 'P_COL_6_TITLE', TEXT_PARAMETER,P_COL_6_TITLE);
	Add_Parameter(pl_id, 'P_COL_7_TITLE', TEXT_PARAMETER,P_COL_7_TITLE);
	Add_Parameter(pl_id, 'P_COL_8_TITLE', TEXT_PARAMETER,P_COL_8_TITLE);
	Add_Parameter(pl_id, 'P_COL_9_TITLE', TEXT_PARAMETER,P_COL_9_TITLE);
	Add_Parameter(pl_id, 'P_COL_10_TITLE', TEXT_PARAMETER,P_COL_10_TITLE);
	--
	Add_Parameter(pl_id, 'P_COL_CHK_1_TITLE', TEXT_PARAMETER,P_COL_CHK_1_TITLE);
	Add_Parameter(pl_id, 'P_COL_CHK_2_TITLE', TEXT_PARAMETER,P_COL_CHK_2_TITLE);
	Add_Parameter(pl_id, 'P_COL_CHK_3_TITLE', TEXT_PARAMETER,P_COL_CHK_3_TITLE);
	Add_Parameter(pl_id, 'P_COL_CHK_4_TITLE', TEXT_PARAMETER,P_COL_CHK_4_TITLE);
	Add_Parameter(pl_id, 'P_COL_CHK_5_TITLE', TEXT_PARAMETER,P_COL_CHK_5_TITLE);
	--
	Add_Parameter(pl_id, 'P_COL_LST_1_TITLE', TEXT_PARAMETER,P_COL_LST_1_TITLE);
	Add_Parameter(pl_id, 'P_COL_LST_2_TITLE', TEXT_PARAMETER,P_COL_LST_2_TITLE);
	Add_Parameter(pl_id, 'P_COL_LST_3_TITLE', TEXT_PARAMETER,P_COL_LST_3_TITLE);
	Add_Parameter(pl_id, 'P_COL_LST_4_TITLE', TEXT_PARAMETER,P_COL_LST_4_TITLE);
	Add_Parameter(pl_id, 'P_COL_LST_5_TITLE', TEXT_PARAMETER,P_COL_LST_5_TITLE);
	--
	Add_Parameter(pl_id, 'P_COL_1_WIDTH', TEXT_PARAMETER,TO_CHAR(P_COL_1_WIDTH));
	Add_Parameter(pl_id, 'P_COL_2_WIDTH', TEXT_PARAMETER,TO_CHAR(P_COL_2_WIDTH));
	Add_Parameter(pl_id, 'P_COL_3_WIDTH', TEXT_PARAMETER,TO_CHAR(P_COL_3_WIDTH));
	Add_Parameter(pl_id, 'P_COL_4_WIDTH', TEXT_PARAMETER,TO_CHAR(P_COL_4_WIDTH));
	Add_Parameter(pl_id, 'P_COL_5_WIDTH', TEXT_PARAMETER,TO_CHAR(P_COL_5_WIDTH));
	Add_Parameter(pl_id, 'P_COL_6_WIDTH', TEXT_PARAMETER,TO_CHAR(P_COL_6_WIDTH));
	Add_Parameter(pl_id, 'P_COL_7_WIDTH', TEXT_PARAMETER,TO_CHAR(P_COL_7_WIDTH));
	Add_Parameter(pl_id, 'P_COL_8_WIDTH', TEXT_PARAMETER,TO_CHAR(P_COL_8_WIDTH));
	Add_Parameter(pl_id, 'P_COL_9_WIDTH', TEXT_PARAMETER,TO_CHAR(P_COL_9_WIDTH));
	Add_Parameter(pl_id, 'P_COL_10_WIDTH', TEXT_PARAMETER,TO_CHAR(P_COL_10_WIDTH));
	--
	Add_Parameter(pl_id, 'P_COL_LST_1_WIDTH', TEXT_PARAMETER,TO_CHAR(P_COL_LST_1_WIDTH));
	Add_Parameter(pl_id, 'P_COL_LST_2_WIDTH', TEXT_PARAMETER,TO_CHAR(P_COL_LST_2_WIDTH));
	Add_Parameter(pl_id, 'P_COL_LST_3_WIDTH', TEXT_PARAMETER,TO_CHAR(P_COL_LST_3_WIDTH));
	Add_Parameter(pl_id, 'P_COL_LST_4_WIDTH', TEXT_PARAMETER,TO_CHAR(P_COL_LST_4_WIDTH));
	Add_Parameter(pl_id, 'P_COL_LST_5_WIDTH', TEXT_PARAMETER,TO_CHAR(P_COL_LST_5_WIDTH));
	---------
	Add_Parameter(pl_id, 'P_DP_COL_1', TEXT_PARAMETER,P_DP_COL_1);
	Add_Parameter(pl_id, 'P_DP_COL_2', TEXT_PARAMETER,P_DP_COL_2);
	Add_Parameter(pl_id, 'P_DP_COL_3', TEXT_PARAMETER,P_DP_COL_3);
	Add_Parameter(pl_id, 'P_DP_COL_4', TEXT_PARAMETER,P_DP_COL_4);
	Add_Parameter(pl_id, 'P_DP_COL_5', TEXT_PARAMETER,P_DP_COL_5);
	Add_Parameter(pl_id, 'P_DP_COL_6', TEXT_PARAMETER,P_DP_COL_6);
	Add_Parameter(pl_id, 'P_DP_COL_7', TEXT_PARAMETER,P_DP_COL_7);
	Add_Parameter(pl_id, 'P_DP_COL_8', TEXT_PARAMETER,P_DP_COL_8);
	Add_Parameter(pl_id, 'P_DP_COL_9', TEXT_PARAMETER,P_DP_COL_9);
	Add_Parameter(pl_id, 'P_DP_COL_10', TEXT_PARAMETER,P_DP_COL_10);
	---------
	CALL_FORM('GENERAL_LOV.fmx',
              no_hide,
              no_replace,
              no_query_only,
              pl_id);

	IF :GLOBAL.COL_1 IS NOT NULL THEN
		P_GLOB_COL_1 := :GLOBAL.COL_1;
	END IF;
	--
	IF :GLOBAL.COL_2 IS NOT NULL THEN
		P_GLOB_COL_2 := :GLOBAL.COL_2;
	END IF;
	--
	IF :GLOBAL.COL_3 IS NOT NULL THEN
		P_GLOB_COL_3 := :GLOBAL.COL_3;
	END IF;
	--
	IF :GLOBAL.COL_4 IS NOT NULL THEN
		P_GLOB_COL_4 := :GLOBAL.COL_4;
	END IF;
	--
	IF :GLOBAL.COL_5 IS NOT NULL THEN
		P_GLOB_COL_5 := :GLOBAL.COL_5;
	END IF;
	--
	IF :GLOBAL.COL_6 IS NOT NULL THEN
		P_GLOB_COL_6 := :GLOBAL.COL_6;
	END IF;
	--
	IF :GLOBAL.COL_7 IS NOT NULL THEN
		P_GLOB_COL_7 := :GLOBAL.COL_7;
	END IF;
	--
	IF :GLOBAL.COL_8 IS NOT NULL THEN
		P_GLOB_COL_8 := :GLOBAL.COL_8;
	END IF;
	--
	IF :GLOBAL.COL_9 IS NOT NULL THEN
		P_GLOB_COL_9 := :GLOBAL.COL_9;
	END IF;
	--
	IF :GLOBAL.COL_10 IS NOT NULL THEN
		P_GLOB_COL_10 := :GLOBAL.COL_10;
	END IF;
	--
	IF :GLOBAL.COL_LST_1 IS NOT NULL THEN
		P_GLOB_COL_LST_1 := :GLOBAL.COL_LST_1;
	END IF;
	--
	IF :GLOBAL.COL_LST_2 IS NOT NULL THEN
		P_GLOB_COL_LST_2 := :GLOBAL.COL_LST_2;
	END IF;
	--
	IF :GLOBAL.COL_LST_3 IS NOT NULL THEN
		P_GLOB_COL_LST_3 := :GLOBAL.COL_LST_3;
	END IF;
	--
	IF :GLOBAL.COL_LST_4 IS NOT NULL THEN
		P_GLOB_COL_LST_4 := :GLOBAL.COL_LST_4;
	END IF;
	--
	IF :GLOBAL.COL_LST_5 IS NOT NULL THEN
		P_GLOB_COL_LST_5 := :GLOBAL.COL_LST_5;
	END IF;
	--
	IF :GLOBAL.COL_CHK_1 IS NOT NULL THEN
		P_GLOB_COL_CHK_1 := :GLOBAL.COL_CHK_1;
	END IF;
	--
	IF :GLOBAL.COL_CHK_2 IS NOT NULL THEN
		P_GLOB_COL_CHK_2 := :GLOBAL.COL_CHK_2;
	END IF;
	--
	IF :GLOBAL.COL_CHK_3 IS NOT NULL THEN
		P_GLOB_COL_CHK_3 := :GLOBAL.COL_CHK_3;
	END IF;
	--
	IF :GLOBAL.COL_CHK_4 IS NOT NULL THEN
		P_GLOB_COL_CHK_4 := :GLOBAL.COL_CHK_4;
	END IF;
	--
	IF :GLOBAL.COL_CHK_5 IS NOT NULL THEN
		P_GLOB_COL_CHK_5 := :GLOBAL.COL_CHK_5;
	END IF;
	--
	IF :GLOBAL.COL_HIDE_1 IS NOT NULL THEN
		P_GLOB_COL_HIDE_1 := :GLOBAL.COL_HIDE_1;
	END IF;
	--
	IF :GLOBAL.COL_HIDE_2 IS NOT NULL THEN
		P_GLOB_COL_HIDE_2 := :GLOBAL.COL_HIDE_2;
	END IF;
	--
	IF :GLOBAL.COL_HIDE_3 IS NOT NULL THEN
		P_GLOB_COL_HIDE_3 := :GLOBAL.COL_HIDE_3;
	END IF;
	--
	IF :GLOBAL.COL_HIDE_4 IS NOT NULL THEN
		P_GLOB_COL_HIDE_4 := :GLOBAL.COL_HIDE_4;
	END IF;
	--
	IF :GLOBAL.COL_HIDE_5 IS NOT NULL THEN
		P_GLOB_COL_HIDE_5 := :GLOBAL.COL_HIDE_5;
	END IF;
	--
	IF :GLOBAL.COL_HIDE_6 IS NOT NULL THEN
		P_GLOB_COL_HIDE_6 := :GLOBAL.COL_HIDE_6;
	END IF;
	--
	IF :GLOBAL.COL_HIDE_7 IS NOT NULL THEN
		P_GLOB_COL_HIDE_7 := :GLOBAL.COL_HIDE_7;
	END IF;
	--
	IF :GLOBAL.COL_HIDE_8 IS NOT NULL THEN
		P_GLOB_COL_HIDE_8 := :GLOBAL.COL_HIDE_8;
	END IF;
	--
	IF :GLOBAL.COL_HIDE_9 IS NOT NULL THEN
		P_GLOB_COL_HIDE_9 := :GLOBAL.COL_HIDE_9;
	END IF;
	--
	IF :GLOBAL.COL_HIDE_10 IS NOT NULL THEN
		P_GLOB_COL_HIDE_10 := :GLOBAL.COL_HIDE_10;
	END IF;
	--
	FOR i IN 1 .. 10 LOOP
		ERASE('GLOBAL.COL_'||i);
		ERASE('GLOBAL.COL_HIDE_'||i);
		IF i < 6 THEN
			ERASE('GLOBAL.COL_LST_'||i);
			ERASE('GLOBAL.COL_CHK_'||i);
		END IF;
	END LOOP;
END;
```

### PU CALL_DCLTN_VHCL_LOV (Procedure, 354 lines)

```plsql
PROCEDURE call_dcltn_vhcl_lov IS
	P_TAB_NAME				VARCHAR2(30);
	P_WHR_STMNT				VARCHAR2(2000);
	P_WINDOW_TITLE			VARCHAR2(100);
	P_COL_1				VARCHAR2(1000);
	P_COL_2				VARCHAR2(1000);
	P_COL_3				VARCHAR2(1000);
	P_COL_4				VARCHAR2(1000);
	P_COL_5				VARCHAR2(1000);
	P_COL_6				VARCHAR2(1000);
	P_COL_7				VARCHAR2(1000);
	P_COL_8				VARCHAR2(1000);
	P_COL_9				VARCHAR2(1000);
	P_COL_10				VARCHAR2(1000);
	P_COL_LST_1				VARCHAR2(1000);
	P_COL_LST_2				VARCHAR2(1000);
	P_COL_LST_3				VARCHAR2(1000);
	P_COL_LST_4				VARCHAR2(1000);
	P_COL_LST_5				VARCHAR2(1000);
	P_COL_CHK_1				VARCHAR2(1000);
	P_COL_CHK_2				VARCHAR2(1000);
	P_COL_CHK_3				VARCHAR2(1000);
	P_COL_CHK_4				VARCHAR2(1000);
	P_COL_CHK_5				VARCHAR2(1000);
	P_COL_HIDE_1			VARCHAR2(1000);
	P_COL_HIDE_2			VARCHAR2(1000);
	P_COL_HIDE_3			VARCHAR2(1000);
	P_COL_HIDE_4			VARCHAR2(1000);
	P_COL_HIDE_5			VARCHAR2(1000);
	P_COL_HIDE_6			VARCHAR2(1000);
	P_COL_HIDE_7			VARCHAR2(1000);
	P_COL_HIDE_8			VARCHAR2(1000);
	P_COL_HIDE_9			VARCHAR2(1000);
	P_COL_HIDE_10			VARCHAR2(1000);
	P_COL_1_TITLE			VARCHAR2(70);
	P_COL_2_TITLE			VARCHAR2(70);
	P_COL_3_TITLE			VARCHAR2(70);
	P_COL_4_TITLE			VARCHAR2(70);
	P_COL_5_TITLE			VARCHAR2(70);
	P_COL_6_TITLE			VARCHAR2(70);
	P_COL_7_TITLE			VARCHAR2(70);
	P_COL_8_TITLE			VARCHAR2(70);
	P_COL_9_TITLE			VARCHAR2(70);
	P_COL_10_TITLE			VARCHAR2(70);
	P_COL_LST_1_TITLE			VARCHAR2(70);
	P_COL_LST_2_TITLE			VARCHAR2(70);
	P_COL_LST_3_TITLE			VARCHAR2(70);
	P_COL_LST_4_TITLE			VARCHAR2(70);
	P_COL_LST_5_TITLE			VARCHAR2(70);
	P_COL_CHK_1_TITLE			VARCHAR2(70);
	P_COL_CHK_2_TITLE			VARCHAR2(70);
	P_COL_CHK_3_TITLE			VARCHAR2(70);
	P_COL_CHK_4_TITLE			VARCHAR2(70);
	P_COL_CHK_5_TITLE			VARCHAR2(70);
	P_COL_1_WIDTH			NUMBER;
	P_COL_2_WIDTH			NUMBER;
	P_COL_3_WIDTH			NUMBER;
	P_COL_4_WIDTH			NUMBER;
	P_COL_5_WIDTH			NUMBER;
	P_COL_6_WIDTH			NUMBER;
	P_COL_7_WIDTH			NUMBER;
	P_COL_8_WIDTH			NUMBER;
	P_COL_9_WIDTH			NUMBER;
	P_COL_10_WIDTH			NUMBER;
	P_COL_LST_1_WIDTH			NUMBER;
	P_COL_LST_2_WIDTH			NUMBER;
	P_COL_LST_3_WIDTH			NUMBER;
	P_COL_LST_4_WIDTH			NUMBER;
	P_COL_LST_5_WIDTH			NUMBER;
	P_DP_COL_1				VARCHAR2(30);
	P_DP_COL_2				VARCHAR2(30);
	P_DP_COL_3				VARCHAR2(30);
	P_DP_COL_4				VARCHAR2(30);
	P_DP_COL_5				VARCHAR2(30);
	P_DP_COL_6				VARCHAR2(30);
	P_DP_COL_7				VARCHAR2(30);
	P_DP_COL_8				VARCHAR2(30);
	P_DP_COL_9				VARCHAR2(30);
	P_DP_COL_10				VARCHAR2(30);
	P_GLOB_COL_1			VARCHAR2(200);
	P_GLOB_COL_2			VARCHAR2(200);
	P_GLOB_COL_3			VARCHAR2(200);
	P_GLOB_COL_4			VARCHAR2(200);
	P_GLOB_COL_5			VARCHAR2(200);
	P_GLOB_COL_6			VARCHAR2(200);
	P_GLOB_COL_7			VARCHAR2(200);
	P_GLOB_COL_8			VARCHAR2(200);
	P_GLOB_COL_9			VARCHAR2(200);
	P_GLOB_COL_10			VARCHAR2(200);
	P_GLOB_COL_LST_1			VARCHAR2(200);
	P_GLOB_COL_LST_2			VARCHAR2(200);
	P_GLOB_COL_LST_3			VARCHAR2(200);
	P_GLOB_COL_LST_4			VARCHAR2(200);
	P_GLOB_COL_LST_5			VARCHAR2(200);
	P_GLOB_COL_CHK_1			VARCHAR2(200);
	P_GLOB_COL_CHK_2			VARCHAR2(200);
	P_GLOB_COL_CHK_3			VARCHAR2(200);
	P_GLOB_COL_CHK_4			VARCHAR2(200);
	P_GLOB_COL_CHK_5			VARCHAR2(200);
	P_GLOB_COL_HIDE_1			VARCHAR2(200);
	P_GLOB_COL_HIDE_2			VARCHAR2(200);
	P_GLOB_COL_HIDE_3			VARCHAR2(200);
	P_GLOB_COL_HIDE_4			VARCHAR2(200);
	P_GLOB_COL_HIDE_5			VARCHAR2(200);
	P_GLOB_COL_HIDE_6			VARCHAR2(200);
	P_GLOB_COL_HIDE_7			VARCHAR2(200);
	P_GLOB_COL_HIDE_8			VARCHAR2(200);
	P_GLOB_COL_HIDE_9			VARCHAR2(200);
	P_GLOB_COL_HIDE_10		VARCHAR2(200);
BEGIN
	-- type the following parameters: table name and where statement if found and form title if you leave form title null the default is: "????? ??????????"
	P_TAB_NAME			:= 'DCLTN_ITEM_VHCLS';
	--P_WHR_STMNT			:= 'WHERE fl.PORT_CD = 31 AND fl.ITEM_ISN = 3232 AND (fl.PORT_CD,fl.ITEM_ISN) in (select PORT_CD,ITEM_ISN from dcltn_items where DCLTN_ISN = 10)';
	P_WINDOW_TITLE		:= '';
	------------------------------------------
	-- TEXT ITEM
	-- add normal text columns that will be displayed in a form (up to 10 columns)
	-- the columns that will be displayed in a form that you type a parameter to it, if you leave the parameter name null then the column is hide.
	P_COL_1			:= 'VIN_CD';
	P_COL_2			:= '(SELECT CHASE_NBR FROM VHCL_VIN_CARDS WHERE PORT_CD = fl.PORT_CD AND VIN_CD = fl.VIN_CD)'; -- SELECT STATEMENT "NOTE THAT ALIAS IS fl"
	P_COL_3			:= '(SELECT SPCFC_SEQ_NBR FROM VHCL_VIN_CARDS WHERE PORT_CD = fl.PORT_CD AND VIN_CD = fl.VIN_CD)';
	P_COL_4			:= '(SELECT M.VHCL_MAKER_ARBC_NAME FROM VHCL_CARD_MAKERS M,VHCL_CARD_SPCFCS S WHERE M.VHCL_MAKER_CD = S.VHCL_MAKER_CD AND S.SPCFC_SEQ_NBR = '||
					   '(SELECT SPCFC_SEQ_NBR FROM VHCL_VIN_CARDS WHERE PORT_CD = FL.PORT_CD AND VIN_CD = FL.VIN_CD))';
	P_COL_5			:= '(SELECT L.VHCL_MODEL_ARBC_NAME FROM VHCL_CARD_MODELS L,VHCL_CARD_SPCFCS S WHERE L.VHCL_MAKER_CD = S.VHCL_MAKER_CD AND L.VHCL_MODEL_CD = S.VHCL_MODEL_CD '||
					   'AND S.SPCFC_SEQ_NBR = (SELECT SPCFC_SEQ_NBR FROM VHCL_VIN_CARDS WHERE PORT_CD = FL.PORT_CD AND VIN_CD = FL.VIN_CD))';
	P_COL_6			:= '(SELECT PRODCT_YR FROM VHCL_VIN_CARDS WHERE PORT_CD = fl.PORT_CD AND VIN_CD = fl.VIN_CD)';
	P_COL_7			:= '(SELECT UNIT_PRICE FROM VHCL_VIN_CARDS WHERE PORT_CD = fl.PORT_CD AND VIN_CD = fl.VIN_CD)';
	P_COL_8			:= '(SELECT CCR FROM VHCL_VIN_CARDS WHERE PORT_CD = fl.PORT_CD AND VIN_CD = fl.VIN_CD)';
	P_COL_9			:= '';
	P_COL_10			:= '';
	------------------------------------------
	--DOMAIN
	--LIST ITEMS "POP LIST"
	-- you can also add list items that come from domain to a form
	P_COL_LST_1			:= '';
	P_COL_LST_2			:= '';
	P_COL_LST_3			:= '';
	P_COL_LST_4			:= '';
	P_COL_LST_5			:= '';
	------------------------------------------
	-- you can add check boxes to a form
	-- CHECK BOX
	P_COL_CHK_1			:= '';
	P_COL_CHK_2			:= '';
	P_COL_CHK_3			:= '';
	P_COL_CHK_4			:= '';
	P_COL_CHK_5			:= '';
	------------------------------------------
	-- you can also add some hide columns in a form, hence you can retrieve it in a form
	P_COL_HIDE_1		:= 'PORT_CD';
	P_COL_HIDE_2		:= 'ITEM_ISN';
	P_COL_HIDE_3		:= 'CRT_DATE';
	P_COL_HIDE_4		:= '';
	P_COL_HIDE_5		:= '';
	P_COL_HIDE_6		:= '';
	P_COL_HIDE_7		:= '';
	P_COL_HIDE_8		:= '';
	P_COL_HIDE_9		:= '';
	P_COL_HIDE_10		:= '';
	------------------------------------------
	-- TEXT
	-- you must type a titles to the displayed columns in a form
	-- if you ignore type the title for a column it will be displayed in a form without a tiltle unless this column is defined in rg_database_objects table
	P_COL_1_TITLE		:= 'م لوحة التعبئة';
	P_COL_2_TITLE		:= 'رقم الشاسيه';
	P_COL_3_TITLE		:= 'رقم المواصفة';
	P_COL_4_TITLE		:= 'الشركة الصانعة';
	P_COL_5_TITLE		:= 'الموديل';
	P_COL_6_TITLE		:= 'سنة الصنع';
	P_COL_7_TITLE		:= 'السعر';
	P_COL_8_TITLE		:= 'CCR';
	P_COL_9_TITLE		:= '';
	P_COL_10_TITLE		:= '';
	------------------------------------------
	-- DOMAIN
	-- POP LIST
	-- add the title for a list item column
	P_COL_LST_1_TITLE		:= '';
	P_COL_LST_2_TITLE		:= '';
	P_COL_LST_3_TITLE		:= '';
	P_COL_LST_4_TITLE		:= '';
	P_COL_LST_5_TITLE		:= '';
	------------------------------------------
	-- add the title for check box column
	-- CHECK BOX
	P_COL_CHK_1_TITLE		:= '';
	P_COL_CHK_2_TITLE		:= '';
	P_COL_CHK_3_TITLE		:= '';
	P_COL_CHK_4_TITLE		:= '';
	P_COL_CHK_5_TITLE		:= '';
	------------------------------------------
	---------
	-- TEXT
	-- you can add the width for displayed text columns by a rate between columns and others as the follwoing:
	P_COL_1_WIDTH		:= '1';
	P_COL_2_WIDTH		:= '1.5';
	P_COL_3_WIDTH		:= '1';
	P_COL_4_WIDTH		:= '1';
	P_COL_5_WIDTH		:= '1';
	P_COL_6_WIDTH		:= '1';
	P_COL_7_WIDTH		:= '1';
	P_COL_8_WIDTH		:= '1';
	P_COL_9_WIDTH		:= '';
	P_COL_10_WIDTH		:= '';
	------------------------------------------
	-- DOMAIN
	-- POP LIST
	-- you can add the width for displayed list columns.
	P_COL_LST_1_WIDTH		:= '';
	P_COL_LST_2_WIDTH		:= '';
	P_COL_LST_3_WIDTH		:= '';
	P_COL_LST_4_WIDTH		:= '';
	P_COL_LST_5_WIDTH		:= '';
	------------------------------------------
	-- CHECK BOX
	-- the check box column is fixed width.
	------------------------------------------
	-- to make a valid format to a hijri and greg date columns you must type: HDATE for hijry data column,GDATE for gren date column, null for others data types columns
	P_DP_COL_1			:= '';
	P_DP_COL_2			:= '';
	P_DP_COL_3			:= '';
	P_DP_COL_4			:= '';
	P_DP_COL_5			:= '';
	P_DP_COL_6			:= '';
	P_DP_COL_7			:= '';
	P_DP_COL_8			:= '';
	P_DP_COL_9			:= '';
	P_DP_COL_10			:= '';
	------------------------------------------
	-- after fill all previous parameters you can call a general lov form:
	CALL_GENERAL_LOV
	(
	P_TAB_NAME,
	P_WHR_STMNT,
	P_WINDOW_TITLE,
	P_COL_1,
	P_COL_2,
	P_COL_3,
	P_COL_4,
	P_COL_5,
	P_COL_6,
	P_COL_7,
	P_COL_8,
	P_COL_9,
	P_COL_10,
	P_COL_LST_1,
	P_COL_LST_2,
	P_COL_LST_3,
	P_COL_LST_4,
	P_COL_LST_5,
	P_COL_CHK_1,
	P_COL_CHK_2,
	P_COL_CHK_3,
	P_COL_CHK_4,
	P_COL_CHK_5,
	P_COL_HIDE_1,
	P_COL_HIDE_2,
	P_COL_HIDE_3,
	P_COL_HIDE_4,
	P_COL_HIDE_5,
	P_COL_HIDE_6,
	P_COL_HIDE_7,
	P_COL_HIDE_8,
	P_COL_HIDE_9,
	P_COL_HIDE_10,
	P_COL_1_TITLE,
	P_COL_2_TITLE,
	P_COL_3_TITLE,
	P_COL_4_TITLE,
	P_COL_5_TITLE,
	P_COL_6_TITLE,
	P_COL_7_TITLE,
	P_COL_8_TITLE,
	P_COL_9_TITLE,
	P_COL_10_TITLE,
	P_COL_LST_1_TITLE,
	P_COL_LST_2_TITLE,
	P_COL_LST_3_TITLE,
	P_COL_LST_4_TITLE,
	P_COL_LST_5_TITLE,
	P_COL_CHK_1_TITLE,
	P_COL_CHK_2_TITLE,
	P_COL_CHK_3_TITLE,
	P_COL_CHK_4_TITLE,
	P_COL_CHK_5_TITLE,
	P_COL_1_WIDTH,
	P_COL_2_WIDTH,
	P_COL_3_WIDTH,
	P_COL_4_WIDTH,
	P_COL_5_WIDTH,
	P_COL_6_WIDTH,
	P_COL_7_WIDTH,
	P_COL_8_WIDTH,
	P_COL_9_WIDTH,
	P_COL_10_WIDTH,
	P_COL_LST_1_WIDTH,
	P_COL_LST_2_WIDTH,
	P_COL_LST_3_WIDTH,
	P_COL_LST_4_WIDTH,
	P_COL_LST_5_WIDTH,
	P_DP_COL_1,
	P_DP_COL_2,
	P_DP_COL_3,
	P_DP_COL_4,
	P_DP_COL_5,
	P_DP_COL_6,
	P_DP_COL_7,
	P_DP_COL_8,
	P_DP_COL_9,
	P_DP_COL_10,
	P_GLOB_COL_1, -- OUT
	P_GLOB_COL_2, -- OUT
	P_GLOB_COL_3, -- OUT
	P_GLOB_COL_4, -- OUT
	P_GLOB_COL_5, -- OUT
	P_GLOB_COL_6, -- OUT
	P_GLOB_COL_7, -- OUT
	P_GLOB_COL_8, -- OUT
	P_GLOB_COL_9, -- OUT
	P_GLOB_COL_10, -- OUT
	P_GLOB_COL_LST_1, -- OUT
	P_GLOB_COL_LST_2, -- OUT
	P_GLOB_COL_LST_3, -- OUT
	P_GLOB_COL_LST_4, -- OUT
	P_GLOB_COL_LST_5, -- OUT
	P_GLOB_COL_CHK_1, -- OUT
	P_GLOB_COL_CHK_2, -- OUT
	P_GLOB_COL_CHK_3, -- OUT
	P_GLOB_COL_CHK_4, -- OUT
	P_GLOB_COL_CHK_5, -- OUT
	P_GLOB_COL_HIDE_1, -- OUT
	P_GLOB_COL_HIDE_2, -- OUT
	P_GLOB_COL_HIDE_3, -- OUT
	P_GLOB_COL_HIDE_4, -- OUT
	P_GLOB_COL_HIDE_5, -- OUT
	P_GLOB_COL_HIDE_6, -- OUT
	P_GLOB_COL_HIDE_7, -- OUT
	P_GLOB_COL_HIDE_8, -- OUT
	P_GLOB_COL_HIDE_9, -- OUT
	P_GLOB_COL_HIDE_10 -- OUT
	)
	;
	-------------
	-- ASSIGN VALUES RETRIEVED FROM LOV TO FIELDS IN A CALLING FORM
/*
	IF P_GLOB_COL_1 IS NOT NULL THEN
		:PORT_CD := P_GLOB_COL_1;
	END IF;
	-- etc .....
	IF P_GLOB_COL_3 IS NOT NULL THEN
		:PORT_NAME := P_GLOB_COL_3;
	END IF;
*/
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
| CGHP$CALL_MS_HELP | 3 | CNTNR_CLOSING.KEY-HELP, CNTNR_CLOSING_DOC.KEY-HELP, FORM.KEY-HELP |
| CGHP$PRE_FORM | 1 | FORM.PRE-FORM |
| CGTE$OTHER_EXCEPTIONS | 6 | CNTNR_CLOSING.KEY-HELP, CNTNR_CLOSING_DOC.KEY-HELP, FORM.KEY-CLRFRM, FORM.KEY-HELP, FORM.WHEN-NEW-FORM-INSTANCE, PU CG$WHEN_NEW_FORM_INSTANCE |
| CGTE$POP_ERROR_STACK | 2 | CNTNR_CLOSING.ON-ERROR, CNTNR_CLOSING_DOC.ON-ERROR |
| CGTE$STRIP_CONSTRAINT | 3 | CNTNR_CLOSING.ON-ERROR, CNTNR_CLOSING_DOC.ON-ERROR, PU CGTE$CHECK_CONSTRAINT_VIO |
| CGTE$STRIP_FIRST_ERROR | 1 | PU CGTE$CHECK_CONSTRAINT_VIO |
| DES$FORM_ERRORS.MSGGETTEXT | 6 | CNTNR_CLOSING.KEY-HELP, CNTNR_CLOSING_DOC.KEY-HELP, CNTNR_CLOSING_DOC.ON-ERROR, FORM.KEY-CQUERY, FORM.KEY-HELP, FORM.KEY-NXTKEY |
| DES$FORM_ERRORS.PUSH | 9 | CNTNR_CLOSING.KEY-HELP, CNTNR_CLOSING.ON-ERROR, CNTNR_CLOSING_DOC.KEY-HELP, CNTNR_CLOSING_DOC.ON-ERROR, FORM.KEY-CQUERY, FORM.KEY-HELP, FORM.KEY-NXTKEY, PU CGBS$MESSAGE_QUERY_MODE … (+1) |
| DES$FORM_ERRORS.RAISE_FAILURE | 4 | CNTNR_CLOSING.ON-ERROR, CNTNR_CLOSING_DOC.ON-ERROR, FORM.KEY-CQUERY, FORM.KEY-NXTKEY |
| GNRL.GET_CUSTOMS_SETTING | 1 | PU UPD_VSSL_CNTNRS |
| HIJDATE.CUR_HIJ_DATE | 3 | TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED, TOOLBAR.RE_ENTER_QUERY.WHEN-BUTTON-PRESSED, TOOLBAR.SAVE.WHEN-BUTTON-PRESSED |
| HIJDATE.VALID_HIJ_DATE | 3 | CNTNR_CLOSING.CNTNR_CLOSING_DT.WHEN-VALIDATE-ITEM, CNTNR_CLOSING.MFST_DT.WHEN-VALIDATE-ITEM, TITLE.SYSTEM_DATE.WHEN-VALIDATE-ITEM |
| INTRFACE.DISP_CALENDAR | 2 | CNTNR_CLOSING.CNTNR_CLOSING_DT.KEY-LISTVAL, CNTNR_CLOSING.MFST_DT.KEY-LISTVAL |
| INTRFACE.DISP_DATE_CON | 2 | CNTNR_CLOSING.CNTNR_CLOSING_DT.KEY-F4, CNTNR_CLOSING.MFST_DT.KEY-F4 |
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
| SEA_SHPMT.CNTNR_CLOSE_RESPONSE | 1 | PU SEND_TO_TABADUL |
| SEA_SHPMT.CNTNR_MOVMENT | 1 | PU UPD_VSSL_CNTNRS |
| STR.DISPALERT | 5 | PU CALL_GENERAL_LOV, PU EXECUTE_FUNCTION, PU SEND_TO_TABADUL, PU UPD_VSSL_CNTNRS, TOOLBAR.EXIT.WHEN-BUTTON-PRESSED |
| TMPLT.ENB_DIS_FUN_BUT | 1 | TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED |
| TMPLT.FUN_ITEMS | 1 | PU EXECUTE_FUNCTION |
| TMPLT.KEYB_UP_DOWN | 3 | FORM.KEY-F9, TOOLBAR.KEY-DOWN, TOOLBAR.KEY-UP |
| TMPLT.POPULATE_FUNCTIONS | 2 | FORM.KEY-F9, TOOLBAR.FUN_BUT.WHEN-MOUSE-UP |


### 10.4 Called forms

| Caller | Built-in | Arguments (verbatim) | ADD_PARAMETER calls in the same unit (name, type, value) |
|---|---|---|---|
| PU EXECUTE_FUNCTION | CALL_FORM | `V_CALLED_FORM, no_hide, no_replace, no_query_only, pl_id` | P_USER_ID TEXT_PARAMETER = :PARAMETER.P_USER_ID; P_USER_NAME TEXT_PARAMETER = :PARAMETER.P_USER_NAME; P_WS_ID TEXT_PARAMETER = :PARAMETER.P_WS_ID; P_CURR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_CURR_PORT_CD; P_PORT_TYPE TEXT_PARAMETER = :PARAMETER.P_PORT_TYPE; P_GROUP_CD TEXT_PARAMETER = :PARAMETER.P_GROUP_CD; P_USER_TYPE TEXT_PARAMETER = :PARAMETER.P_USER_TYPE; P_JOB_ID TEXT_PARAMETER = :PARAMETER.P_JOB_ID; P_CLASS_CD TEXT_PARAMETER = :PARAMETER.P_CLASS_CD; P_MODULE_ID TEXT_PARAMETER = TMPLT.FUN_ITEMS(ROW_COUNT).MID; P_MODULE_NAME TEXT_PARAMETER = V_MOD_NAME; P_BRKR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_BRKR_PORT_CD; P_SHPG_AGNT_NBR TEXT_PARAMETER = :PARAMETER.P_SHPG_AGNT_NBR; P_BRKR_NBR TEXT_PARAMETER = :PARAMETER.P_BRKR_NBR; P_LIC_TYPE TEXT_PARAMETER = :PARAMETER.P_LIC_TYPE; P_BANK_CD TEXT_PARAMETER = :PARAMETER.P_BANK_CD; P_BANK_BRNCH_CD TEXT_PARAMETER = :PARAMETER.P_BANK_BRNCH_CD; P_SYS_ID TEXT_PARAMETER = :GLOBAL.SYSTEM_OBJ; P_REP_NO TEXT_PARAMETER = V_SEQ_NO; P_REPORT_NO TEXT_PARAMETER = :GLOBAL.SYSTEM_OBJ \|\|'-'\|\|V_SEQ_NO; DESTYPE TEXT_PARAMETER = 'PRINTER'; PARAMFORM TEXT_PARAMETER = 'NO'; ORACLE_SHUTDOWN TEXT_PARAMETER = 'YES'; MAXIMIZE TEXT_PARAMETER = 'YES' |
| PU EXECUTE_FUNCTION | CALL_FORM | `V_CALLED_FORM, no_hide, no_replace, no_query_only, pl_id` | P_USER_ID TEXT_PARAMETER = :PARAMETER.P_USER_ID; P_USER_NAME TEXT_PARAMETER = :PARAMETER.P_USER_NAME; P_WS_ID TEXT_PARAMETER = :PARAMETER.P_WS_ID; P_CURR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_CURR_PORT_CD; P_PORT_TYPE TEXT_PARAMETER = :PARAMETER.P_PORT_TYPE; P_GROUP_CD TEXT_PARAMETER = :PARAMETER.P_GROUP_CD; P_USER_TYPE TEXT_PARAMETER = :PARAMETER.P_USER_TYPE; P_JOB_ID TEXT_PARAMETER = :PARAMETER.P_JOB_ID; P_CLASS_CD TEXT_PARAMETER = :PARAMETER.P_CLASS_CD; P_MODULE_ID TEXT_PARAMETER = TMPLT.FUN_ITEMS(ROW_COUNT).MID; P_MODULE_NAME TEXT_PARAMETER = V_MOD_NAME; P_BRKR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_BRKR_PORT_CD; P_SHPG_AGNT_NBR TEXT_PARAMETER = :PARAMETER.P_SHPG_AGNT_NBR; P_BRKR_NBR TEXT_PARAMETER = :PARAMETER.P_BRKR_NBR; P_LIC_TYPE TEXT_PARAMETER = :PARAMETER.P_LIC_TYPE; P_BANK_CD TEXT_PARAMETER = :PARAMETER.P_BANK_CD; P_BANK_BRNCH_CD TEXT_PARAMETER = :PARAMETER.P_BANK_BRNCH_CD; P_SYS_ID TEXT_PARAMETER = :GLOBAL.SYSTEM_OBJ; P_REP_NO TEXT_PARAMETER = V_SEQ_NO; P_REPORT_NO TEXT_PARAMETER = :GLOBAL.SYSTEM_OBJ \|\|'-'\|\|V_SEQ_NO; DESTYPE TEXT_PARAMETER = 'PRINTER'; PARAMFORM TEXT_PARAMETER = 'NO'; ORACLE_SHUTDOWN TEXT_PARAMETER = 'YES'; MAXIMIZE TEXT_PARAMETER = 'YES' |
| PU CALL_GENERAL_LOV | CALL_FORM | `'GENERAL_LOV.fmx', no_hide, no_replace, no_query_only, pl_id` | P_WINDOW_TITLE TEXT_PARAMETER = P_WINDOW_TITLE; P_TAB_NAME TEXT_PARAMETER = P_TAB_NAME; P_COL_1 TEXT_PARAMETER = P_COL_1; P_COL_2 TEXT_PARAMETER = P_COL_2; P_COL_3 TEXT_PARAMETER = P_COL_3; P_COL_4 TEXT_PARAMETER = P_COL_4; P_COL_5 TEXT_PARAMETER = P_COL_5; P_COL_6 TEXT_PARAMETER = P_COL_6; P_COL_7 TEXT_PARAMETER = P_COL_7; P_COL_8 TEXT_PARAMETER = P_COL_8; P_COL_9 TEXT_PARAMETER = P_COL_9; P_COL_10 TEXT_PARAMETER = P_COL_10; P_COL_CHK_1 TEXT_PARAMETER = P_COL_CHK_1; P_COL_CHK_2 TEXT_PARAMETER = P_COL_CHK_2; P_COL_CHK_3 TEXT_PARAMETER = P_COL_CHK_3; P_COL_CHK_4 TEXT_PARAMETER = P_COL_CHK_4; P_COL_CHK_5 TEXT_PARAMETER = P_COL_CHK_5; P_COL_LST_1 TEXT_PARAMETER = P_COL_LST_1; P_COL_LST_2 TEXT_PARAMETER = P_COL_LST_2; P_COL_LST_3 TEXT_PARAMETER = P_COL_LST_3; P_COL_LST_4 TEXT_PARAMETER = P_COL_LST_4; P_COL_LST_5 TEXT_PARAMETER = P_COL_LST_5; P_COL_HIDE_1 TEXT_PARAMETER = P_COL_HIDE_1; P_COL_HIDE_2 TEXT_PARAMETER = P_COL_HIDE_2; P_COL_HIDE_3 TEXT_PARAMETER = P_COL_HIDE_3; P_COL_HIDE_4 TEXT_PARAMETER = P_COL_HIDE_4; P_COL_HIDE_5 TEXT_PARAMETER = P_COL_HIDE_5; P_COL_HIDE_6 TEXT_PARAMETER = P_COL_HIDE_6; P_COL_HIDE_7 TEXT_PARAMETER = P_COL_HIDE_7; P_COL_HIDE_8 TEXT_PARAMETER = P_COL_HIDE_8; P_COL_HIDE_9 TEXT_PARAMETER = P_COL_HIDE_9; P_COL_HIDE_10 TEXT_PARAMETER = P_COL_HIDE_10; P_WHR_STMNT TEXT_PARAMETER = P_WHR_STMNT; P_COL_1_TITLE TEXT_PARAMETER = P_COL_1_TITLE; P_COL_2_TITLE TEXT_PARAMETER = P_COL_2_TITLE; P_COL_3_TITLE TEXT_PARAMETER = P_COL_3_TITLE; P_COL_4_TITLE TEXT_PARAMETER = P_COL_4_TITLE; P_COL_5_TITLE TEXT_PARAMETER = P_COL_5_TITLE; P_COL_6_TITLE TEXT_PARAMETER = P_COL_6_TITLE; P_COL_7_TITLE TEXT_PARAMETER = P_COL_7_TITLE; P_COL_8_TITLE TEXT_PARAMETER = P_COL_8_TITLE; P_COL_9_TITLE TEXT_PARAMETER = P_COL_9_TITLE; P_COL_10_TITLE TEXT_PARAMETER = P_COL_10_TITLE; P_COL_CHK_1_TITLE TEXT_PARAMETER = P_COL_CHK_1_TITLE; P_COL_CHK_2_TITLE TEXT_PARAMETER = P_COL_CHK_2_TITLE; P_COL_CHK_3_TITLE TEXT_PARAMETER = P_COL_CHK_3_TITLE; P_COL_CHK_4_TITLE TEXT_PARAMETER = P_COL_CHK_4_TITLE; P_COL_CHK_5_TITLE TEXT_PARAMETER = P_COL_CHK_5_TITLE; P_COL_LST_1_TITLE TEXT_PARAMETER = P_COL_LST_1_TITLE; P_COL_LST_2_TITLE TEXT_PARAMETER = P_COL_LST_2_TITLE; P_COL_LST_3_TITLE TEXT_PARAMETER = P_COL_LST_3_TITLE; P_COL_LST_4_TITLE TEXT_PARAMETER = P_COL_LST_4_TITLE; P_COL_LST_5_TITLE TEXT_PARAMETER = P_COL_LST_5_TITLE; P_COL_1_WIDTH TEXT_PARAMETER = TO_CHAR(P_COL_1_WIDTH); P_COL_2_WIDTH TEXT_PARAMETER = TO_CHAR(P_COL_2_WIDTH); P_COL_3_WIDTH TEXT_PARAMETER = TO_CHAR(P_COL_3_WIDTH); P_COL_4_WIDTH TEXT_PARAMETER = TO_CHAR(P_COL_4_WIDTH); P_COL_5_WIDTH TEXT_PARAMETER = TO_CHAR(P_COL_5_WIDTH); P_COL_6_WIDTH TEXT_PARAMETER = TO_CHAR(P_COL_6_WIDTH); P_COL_7_WIDTH TEXT_PARAMETER = TO_CHAR(P_COL_7_WIDTH); P_COL_8_WIDTH TEXT_PARAMETER = TO_CHAR(P_COL_8_WIDTH); P_COL_9_WIDTH TEXT_PARAMETER = TO_CHAR(P_COL_9_WIDTH); P_COL_10_WIDTH TEXT_PARAMETER = TO_CHAR(P_COL_10_WIDTH); P_COL_LST_1_WIDTH TEXT_PARAMETER = TO_CHAR(P_COL_LST_1_WIDTH); P_COL_LST_2_WIDTH TEXT_PARAMETER = TO_CHAR(P_COL_LST_2_WIDTH); P_COL_LST_3_WIDTH TEXT_PARAMETER = TO_CHAR(P_COL_LST_3_WIDTH); P_COL_LST_4_WIDTH TEXT_PARAMETER = TO_CHAR(P_COL_LST_4_WIDTH); P_COL_LST_5_WIDTH TEXT_PARAMETER = TO_CHAR(P_COL_LST_5_WIDTH); P_DP_COL_1 TEXT_PARAMETER = P_DP_COL_1; P_DP_COL_2 TEXT_PARAMETER = P_DP_COL_2; P_DP_COL_3 TEXT_PARAMETER = P_DP_COL_3; P_DP_COL_4 TEXT_PARAMETER = P_DP_COL_4; P_DP_COL_5 TEXT_PARAMETER = P_DP_COL_5; P_DP_COL_6 TEXT_PARAMETER = P_DP_COL_6; P_DP_COL_7 TEXT_PARAMETER = P_DP_COL_7; P_DP_COL_8 TEXT_PARAMETER = P_DP_COL_8; P_DP_COL_9 TEXT_PARAMETER = P_DP_COL_9; P_DP_COL_10 TEXT_PARAMETER = P_DP_COL_10 |

### 10.5 Database tables / views referenced in SQL (6)

Extracted from active (non-comment) code. Record-group queries are listed in section 7.

| Object | DML used | Referenced in |
|---|---|---|
| CG_REF_CODES | SELECT | PU OPEN_FROM_DOS |
| REPS | SELECT | CNTNR_CLOSING.POST-QUERY, CNTNR_CLOSING.REP_NBR.WHEN-VALIDATE-ITEM |
| SC_PORT_SETTING | SELECT | PU EXECUTE_FUNCTION |
| SC_SYSTEM_OBJECTS | SELECT | PU EXECUTE_FUNCTION |
| SD_PORTS | SELECT | CNTNR_CLOSING.PORT_CD.WHEN-VALIDATE-ITEM, CNTNR_CLOSING.POST-QUERY |
| VSSL_CNTNRS | SELECT, UPDATE | CNTNR_CLOSING.POST-QUERY, PU UPD_VSSL_CNTNRS |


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
| P_CURR_PORT_CD | default (CHAR) / OLB | default/OLB | P_CURR_PORT_CD | FORM.WHEN-NEW-FORM-INSTANCE, PU CALL_PORTS_LOV, PU CHECK_EDI_MSG_LOV, PU CHECK_EDI_MSG_TIMER, PU CHECK_TIMEOUT, PU EXECUTE_FUNCTION, PU FOR_EDI_MSG, PU OPEN_FROM_DOS, PU PRINT_REPORT |
| P_MODULE_ID | default (CHAR) / OLB | default/OLB | P_MODULE_ID | FORM.WHEN-NEW-FORM-INSTANCE |
| P_MODULE_NAME | default (CHAR) / OLB | default/OLB | P_MODULE_NAME | FORM.KEY-DUPREC, FORM.KEY-EDIT, FORM.KEY-F5, FORM.WHEN-NEW-FORM-INSTANCE, FORM.WHEN-WINDOW-ACTIVATED, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED, TOOLBAR.RE_ENTER_QUERY.WHEN-BUTTON-PRESSED, TOOLBAR.SAVE.WHEN-BUTTON-PRESSED |
| P_APPLICATION_NAME | default (CHAR) / OLB | default/OLB | P_APPLICATION_NAME | – |
| P_USER_ID | default (CHAR) / OLB | default/OLB | P_USER_ID | FORM.WHEN-NEW-FORM-INSTANCE, PU EDI_MSG_LOV, PU EXECUTE_FUNCTION, PU FOR_EDI_MSG, PU PRINT_REPORT |
| P_WS_ID | default (CHAR) / OLB | default/OLB | P_WS_ID | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| P_USER_NAME | default (CHAR) / OLB | default/OLB | P_USER_NAME | FORM.KEY-DUPREC, FORM.KEY-EDIT, FORM.KEY-F5, FORM.WHEN-WINDOW-ACTIVATED, PU EDI_MSG_LOV, PU EXECUTE_FUNCTION, PU PRINT_REPORT, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED, TOOLBAR.RE_ENTER_QUERY.WHEN-BUTTON-PRESSED, TOOLBAR.SAVE.WHEN-BUTTON-PRESSED |
| CG$STARTUP_MODE | default (CHAR) / OLB | NORMAL | – | – |

### 12.1 :GLOBAL variables (42)

| Global | Read in | Written in |
|---|---|---|
| CG$HP_HFILE | CNTNR_CLOSING.KEY-HELP, CNTNR_CLOSING_DOC.KEY-HELP, FORM.KEY-HELP | CNTNR_CLOSING.KEY-HELP, CNTNR_CLOSING_DOC.KEY-HELP, FORM.KEY-HELP |
| CG$HP_HPATH | CNTNR_CLOSING.KEY-HELP, CNTNR_CLOSING_DOC.KEY-HELP, FORM.KEY-HELP | FORM.PRE-FORM |
| CG$QUERY_MODE | FORM.KEY-MENU, FORM.ON-POPULATE-DETAILS, FORM.WHEN-NEW-BLOCK-INSTANCE, PU CG$WHEN_NEW_FORM_INSTANCE | PU CG$WHEN_NEW_FORM_INSTANCE |
| COL_ | – | PU CALL_GENERAL_LOV (ERASE) |
| COL_1 | PU CALL_GENERAL_LOV | – |
| COL_10 | PU CALL_GENERAL_LOV | – |
| COL_2 | PU CALL_GENERAL_LOV | – |
| COL_3 | PU CALL_GENERAL_LOV | – |
| COL_4 | PU CALL_GENERAL_LOV | – |
| COL_5 | PU CALL_GENERAL_LOV | – |
| COL_6 | PU CALL_GENERAL_LOV | – |
| COL_7 | PU CALL_GENERAL_LOV | – |
| COL_8 | PU CALL_GENERAL_LOV | – |
| COL_9 | PU CALL_GENERAL_LOV | – |
| COL_CHK_ | – | PU CALL_GENERAL_LOV (ERASE) |
| COL_CHK_1 | PU CALL_GENERAL_LOV | – |
| COL_CHK_2 | PU CALL_GENERAL_LOV | – |
| COL_CHK_3 | PU CALL_GENERAL_LOV | – |
| COL_CHK_4 | PU CALL_GENERAL_LOV | – |
| COL_CHK_5 | PU CALL_GENERAL_LOV | – |
| COL_HIDE_ | – | PU CALL_GENERAL_LOV (ERASE) |
| COL_HIDE_1 | PU CALL_GENERAL_LOV | – |
| COL_HIDE_10 | PU CALL_GENERAL_LOV | – |
| COL_HIDE_2 | PU CALL_GENERAL_LOV | – |
| COL_HIDE_3 | PU CALL_GENERAL_LOV | – |
| COL_HIDE_4 | PU CALL_GENERAL_LOV | – |
| COL_HIDE_5 | PU CALL_GENERAL_LOV | – |
| COL_HIDE_6 | PU CALL_GENERAL_LOV | – |
| COL_HIDE_7 | PU CALL_GENERAL_LOV | – |
| COL_HIDE_8 | PU CALL_GENERAL_LOV | – |
| COL_HIDE_9 | PU CALL_GENERAL_LOV | – |
| COL_LST_ | – | PU CALL_GENERAL_LOV (ERASE) |
| COL_LST_1 | PU CALL_GENERAL_LOV | – |
| COL_LST_2 | PU CALL_GENERAL_LOV | – |
| COL_LST_3 | PU CALL_GENERAL_LOV | – |
| COL_LST_4 | PU CALL_GENERAL_LOV | – |
| COL_LST_5 | PU CALL_GENERAL_LOV | – |
| CURRENT_DT | PU SET_VERSION | PU SET_VERSION |
| CURRENT_VER | PU SET_VERSION | PU SET_VERSION |
| CURRENT_VERSION | – | PU SET_VERSION |
| EXIT | TOOLBAR.EXIT.WHEN-BUTTON-PRESSED | – |
| SYSTEM_OBJ | PU EXECUTE_FUNCTION | PU EXECUTE_FUNCTION (DEFAULT_VALUE) |

### 12.2 :SYSTEM variables (14)

| Variable | Used in |
|---|---|
| BLOCK_STATUS | FORM.KEY-CLRREC |
| COORDINATION_OPERATION | FORM.ON-CLEAR-DETAILS |
| CURRENT_FORM | TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED |
| CURSOR_BLOCK | CNTNR_CLOSING.CLOSING_REQ_STAT.KEY-LISTVAL, CNTNR_CLOSING.CNTNR_CLOSING_DT.KEY-F4, CNTNR_CLOSING.CNTNR_CLOSING_DT.KEY-LISTVAL, CNTNR_CLOSING.CNTNR_CLOSING_ISN.KEY-LISTVAL, CNTNR_CLOSING.CNTNR_MRK.KEY-LISTVAL, CNTNR_CLOSING.MFST_DT.KEY-F4 … (+14) |
| CURSOR_ITEM | CNTNR_CLOSING.CLOSING_REQ_STAT.KEY-LISTVAL, CNTNR_CLOSING.CNTNR_CLOSING_DT.KEY-F4, CNTNR_CLOSING.CNTNR_CLOSING_DT.KEY-LISTVAL, CNTNR_CLOSING.CNTNR_CLOSING_DT.WHEN-VALIDATE-ITEM, CNTNR_CLOSING.CNTNR_CLOSING_ISN.KEY-LISTVAL, CNTNR_CLOSING.CNTNR_MRK.KEY-LISTVAL … (+14) |
| CURSOR_RECORD | CNTNR_CLOSING.CLOSING_REQ_STAT.KEY-LISTVAL, CNTNR_CLOSING.CNTNR_CLOSING_DT.KEY-F4, CNTNR_CLOSING.CNTNR_CLOSING_DT.KEY-LISTVAL, CNTNR_CLOSING.CNTNR_CLOSING_ISN.KEY-LISTVAL, CNTNR_CLOSING.CNTNR_MRK.KEY-LISTVAL, CNTNR_CLOSING.MFST_DT.KEY-F4 … (+11) |
| CURSOR_VALUE | CNTNR_CLOSING.CNTNR_CLOSING_DT.WHEN-VALIDATE-ITEM, CNTNR_CLOSING.MFST_DT.WHEN-VALIDATE-ITEM, TITLE.SYSTEM_DATE.WHEN-VALIDATE-ITEM |
| FORM_STATUS | FORM.KEY-CLRFRM, PU OPEN_FROM_DOS, TOOLBAR.SAVE.WHEN-BUTTON-PRESSED |
| MASTER_BLOCK | FORM.ON-CLEAR-DETAILS |
| MESSAGE_LEVEL | PU OPEN_FROM_DOS |
| MODE | CNTNR_CLOSING.CLOSING_REQ_STAT.KEY-LISTVAL, CNTNR_CLOSING.CNTNR_CLOSING_DT.KEY-F4, CNTNR_CLOSING.CNTNR_CLOSING_DT.KEY-LISTVAL, CNTNR_CLOSING.CNTNR_CLOSING_ISN.KEY-LISTVAL, CNTNR_CLOSING.CNTNR_MRK.KEY-LISTVAL, CNTNR_CLOSING.MFST_DT.KEY-F4 … (+13) |
| RECORD_STATUS | CNTNR_CLOSING.PORT_CD.WHEN-VALIDATE-ITEM, CNTNR_CLOSING.REP_NBR.WHEN-VALIDATE-ITEM |
| TRIGGER_BLOCK | FORM.KEY-CLRREC, FORM.KEY-CQUERY, FORM.ON-CLEAR-DETAILS |
| TRIGGER_ITEM | CNTNR_CLOSING.CNTNR_CLOSING_DT.WHEN-VALIDATE-ITEM, CNTNR_CLOSING.MFST_DT.WHEN-VALIDATE-ITEM, TITLE.SYSTEM_DATE.WHEN-VALIDATE-ITEM |


## 13. Menu & Security

### 13.1 Menu and callers

| Property | Value |
|---|---|
| Menu module | `CIC_MENU` (not in the repository) |
| Callers | none in the repository (no form calls SPSS2150) |
| Functions (TMPLT / EXEC_FUNS) | none (EXEC_FUNS and ADJ_FUNS have a `NULL` body) |
| Security | ON-ERROR maps ORA-01031 (FRM-40508/9/10) to «ليس لديك صلاحية الادخال / التعديل / الحذف»; no role check in the code; page rights from the f345 privileges |

## 14. Risk Assessment

| # | Risk | Location | Level | Reason | Proposed APEX approach |
|---|---|---|---|---|---|
| 1 | SHOW_DOC_BTN opens the document with `HOST('cmd /c ... start <path>')` on the client PC (network share path CG_REF_CODES CNTNR_CLOSE_PATH of the user port || DOC_PATH) | PU OPEN_FROM_DOS | High | no HOST in a browser; browsers block `file:` links of an http page | link column with the `file:` URL (SPSS2150.DOCUMENT_URL); open question O1: serve the file from the server (DB directory / web server path) |
| 2 | UPD_VSSL_CNTNRS commits inside PRE-UPDATE (`FORMS_DDL('commit')` per container type) | PU UPD_VSSL_CNTNRS | Medium | partial commit before the request row is saved | no COMMIT: APEX commits the page once (all or nothing) – deviation D3 |
| 3 | SEND_TO_TABADUL runs in PRE-UPDATE, i.e. before the row is updated: a failing update would leave Tabadul with an answer that was not saved | PU SEND_TO_TABADUL | Medium | order of calls | process SEND_TO_TABADUL after "Process form" – deviation D2 |
| 4 | CNTNR_CLOSING_DT stays updatable for every request (also accepted / rejected ones), and every update re-sends the answer to Tabadul | item CNTNR_CLOSING_DT, PRE-UPDATE | Low | Forms behaviour | kept (SUGGESTION: confirm) |
| 5 | Query on entry fetches every request of every port (no WHERE) | block CNTNR_CLOSING | Low | Forms behaviour | page opens empty; search page 215001 lists every request, a typed number queries it – deviation D1 |
| 6 | The status `معروض على الجمرك` can be chosen back only while it is the stored value; UPD_REASON_FLAG keeps the reject reason open after a failed save | DO_RECORD_UN_UPDATABLE | Low | Forms behaviour | read-only conditions on the stored status; UPD_REASON_FLAG not needed (the page shows the failed values again) |

## 15. Open Questions / Missing Sources

| # | Open question / missing source | Status (2026-11-30) | Why it matters | Needed from |
|---|---|---|---|---|
| 1 | How users open the documents (CNTNR_CLOSE_PATH network share) from a browser | Open – link with `file:` URL converted | browsers block `file:` links of an http page; a server download needs a DB directory or a web path | business owner / DBA |
| 2 | Signatures of `SEA_SHPMT.CNTNR_CLOSE_RESPONSE` and `SEA_SHPMT.CNTNR_MOVMENT`, `GNRL.GET_CUSTOMS_SETTING(name, sys)` (database packages, not in the repository) | called positionally as Forms | compile of SPSS2150 001 | DBA |
| 3 | Tabadul message after save (Forms alert) replaces the APEX success message | converted with FORMS_APX.MESSAGE | the user sees the Tabadul result, not «تم الحفظ بنجاح» | business owner |
| 4 | Deviations D1–D3 (open empty + search, Tabadul after the update, one commit) | converted – confirm | behaviour change | business owner |
| 5 | Menu entry of SPSS2150 | Open | navigation | menu owner |
| 6 | NIB library of the frame triggers | not converted (f345 page 0 / template) | – | – |
