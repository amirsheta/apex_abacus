# SPSS3142 – Inventory & Migration Risk Assessment

- **Form:** SPSS3142 (Designer module `SPSS3142_CNTRL`, Form Generator 10-01-2022; the centralised copy of the template – library `CIC_LIB_CNTRL`, function look-ups by `P_CURR_PORT_CD`): requests to take a container out of customs (طلبات إخراج الحاويات من الجمرك – no Forms title, assumption §15 #1). One base-table block `CNTNRS_IN_OUT_REQUEST` (`WHERE CNTNR_REQ_TYPE = 2 AND PORT_CD = :PARAMETER.P_CURR_PORT_CD`, insert / update, Delete Allowed = false): port, request serial (sequence), representative, container mark and type, request type, date and status. A queried request can only change its status, and only while it waits for approval (PRE-RECORD); approving it adds the container movement (`PRE-UPDATE` → `INS_CNTNRS_MOVMENTS` → `SEA_SHPMT.CNTNR_MOVMENT(…, 3, 9, …)`). Exit twin of SPSS3141 (same table and code; SPSS3141: type 1, movement 5 → 8). No side-menu function (EXEC_FUNS / ADJ_FUNS are `NULL`).
- **Source:** `forms/SPSS/SPSS3142_fmb.xml` (frmf2xml output, 270 KB)
- **Target:** Oracle APEX 21.2 on Oracle Database 12.1.0.2, application **203530** (SPSS, built from f345), CLAUDE.md §4b, §4c

## 1. Summary

**Complexity: LOW** · **business logic: LOW** (sequence, three look-up names, status lock, one container movement call) · **Effort ESTIMATE: 0.5 developer-day** (clone of SPSS3141; converted 2026-12-02, not compiled / imported)

### 1.1 Counts

| Object | Count | Notes |
|---|---|---|
| Blocks | 5 | 1 base-table `CNTNRS_IN_OUT_REQUEST` (1 record); OLB frame TITLE, EDI_MSG, LSIDE, TOOLBAR |
| Items | 94 | CNTNRS_IN_OUT_REQUEST 14 (11 data / name items + 3 LOV buttons), frame 80 |
| Triggers | 228 | Form 26 · Block 10 · Item 192; most are OLB frame / Designer KEY-LISTVAL guards |
| Trigger PL/SQL lines | 1,632 total / 1,428 active | business ≈ 80 lines (POST-QUERY, PRE-INSERT, PRE-RECORD, PRE-UPDATE) |
| Program units | 27 | 2,149 total / 1,869 active; business: `INS_CNTNRS_MOVMENTS`, `CGUI$GET_NEXT_CNTNR_IN_OUT_REQ`, `CALL_PORTS_LOV`, `CALL_REP_LOV`, `CALL_CNTNR_TYPE_LOV` (the three LOV units are ≈ 350 lines each of generic `CALL_GENERAL_LOV` parameters) |
| Relations | 0 | – |
| LOVs / record groups | 2 / 2 | Designer CGFK LOVs (not used: KEY-LISTVAL calls the generic LOV form) |
| Canvases / Windows | 5 / 1 | CG$PAGE_1 + OLB frame canvases |
| Module parameters | 21 | frame parameters only (no caller parameter) |
| Alerts / visual attributes | 9 / 44 | OLB alerts |
| Attached libraries | 17 | CIC_LIB_CNTRL (centralised CIC_LIB), CIC_AMSG, TMPLT, OFG*, … |

### 1.2 Complexity rubric

| Metric | Value | Category |
|---|---|---|
| Data blocks | 1 base-table | Simple |
| Triggers | ≈ 10 with business code | Simple |
| Lines of PL/SQL | ≈ 120 business lines | Simple |
| Master–detail | none | Simple |
| Called forms / libraries | generic LOV form (CALL_GENERAL_LOV) | Simple |
| Special features | sequence per port (GNRL), container movement (SEA_SHPMT) | Simple |

## 2. Module header

| Property | Value |
|---|---|
| Form name | SPSS3142_CNTRL |
| Title | SPSS3142_CNTRL |
| First navigation block | CNTNRS_IN_OUT_REQUEST |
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
  SPSS3142_CNTRL

MODIFIED
  CNTRL_DES       22/07/25  10:53 created by Form Generator for
                                  Form Builder Version 6.0.3.11.0

Repository APPLICATION SYSTEM
  SEA&DRY_SHPMT Version 1

PURPOSE
  .

MODULE DESCRIPTION


MODULE NOTES


TABLE USAGES
  BASE   CNTNRS_IN_OUT_REQUEST         SEL INS UPD

WARNINGS - 22/07/25  10:53
  01280: display length = 10, item length = 4;
  01001: No PL/SQL block text for button item
         CNTNRS_IN_OUT_REQUEST.BTN_PORT_LOV; Button has no
         functionality.
  01280: display length = 37, item length = 25;
  01001: No PL/SQL block text for button item
         CNTNRS_IN_OUT_REQUEST.BTN_CNTNR_TYPE_LOV; Button has no
         functionality.
  01196: Column Usage CNTNRS_IN_OUT_REQUEST.REQ_DATE has display
         length 20 but format of length 19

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
| LSIDE | – | – | control (non-DB) | 1 | default/OLB | – | – | default/OLB | default/OLB | default/OLB | default/OLB | LSIDE | – |
| EDI_MSG | – | – | control (non-DB) | default/OLB | default/OLB | – | – | false | false | false | default/OLB | EDI_MSG | – |
| TITLE | – | – | control (non-DB) | default/OLB | default/OLB | – | – | default/OLB | default/OLB | default/OLB | default/OLB | TITLE | – |
| TOOLBAR | – | – | control (non-DB) | default/OLB | default/OLB | – | – | default/OLB | default/OLB | default/OLB | default/OLB | TOOLBAR | – |
| CNTNRS_IN_OUT_REQUEST | CNTNRS_IN_OUT_REQUEST | same as query source (default) | base-table | default/OLB | 4 | WHERE   ( CNTNRS_IN_OUT_REQUEST.CNTNR_REQ_TYPE = 2 ) AND PORT_CD = :PARAMETER.P_CURR_PORT_CD | – | default/OLB | default/OLB | false | default/OLB | CG$PAGE_1 | cic_olb.olb:CGSO$BLOCK |

Block `CNTNRS_IN_OUT_REQUEST` comment (decoded):

```text
*******************************************************************

BLOCK NAME
  CNTNRS_IN_OUT_REQUEST

TABLE COMMENT


TABLE USAGES
  BASE   CNTNRS_IN_OUT_REQUEST         SEL INS UPD
  ...    PORT_CD                       SEL INS
  ...    CNTNR_IN_OUT_REQ_ISN          SEL
  ...    REP_NBR                       SEL INS
  ...    CNTNR_MRK                     SEL INS
  ...    CNTNER_TYPE_CD                SEL INS
  ...    CNTNR_REQ_TYPE                SEL INS
  ...    REQ_DATE                      SEL INS
  ...    REQ_STATUS                    SEL INS UPD

TUI DESCRIPTION


*******************************************************************
```


## 4. Items

> Legend: `–` = attribute not present in the XML (Forms default or inherited from the OLB property class named in "Subclass"). ItemType `–` therefore normally means *Text Item* unless the OLB class says otherwise (e.g. `CGSO$LOV_BUT` = button, `*_DO` = display-only text item).

### 4.1 Block `LSIDE` (50 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | FN1 | Display Item | – | – | 100 | – | true | – | – | – | – | LSIDE | – | false/false/false | – | – | – |
| 2 | FN50 | Display Item | – | – | 100 | – | true | – | – | – | – | LSIDE | – | false/false/false | – | – | – |
| 3 | FN2 | Display Item | – | – | 100 | – | true | – | – | – | – | LSIDE | – | false/false/false | – | – | – |
| 4 | FN49 | Display Item | – | – | 100 | – | true | – | – | – | – | LSIDE | – | false/false/false | – | – | – |
| 5 | FN3 | Display Item | – | – | 100 | – | true | – | – | – | – | LSIDE | – | false/false/false | – | – | – |
| 6 | FN48 | Display Item | – | – | 100 | – | true | – | – | – | – | LSIDE | – | false/false/false | – | – | – |
| 7 | FN4 | Display Item | – | – | 100 | – | true | – | – | – | – | LSIDE | – | false/false/false | – | – | – |
| 8 | FN47 | Display Item | – | – | 100 | – | true | – | – | – | – | LSIDE | – | false/false/false | – | – | – |
| 9 | FN5 | Display Item | – | – | 100 | – | true | – | – | – | – | LSIDE | – | false/false/false | – | – | – |
| 10 | FN46 | Display Item | – | – | 100 | – | true | – | – | – | – | LSIDE | – | false/false/false | – | – | – |
| 11 | FN6 | Display Item | – | – | 100 | – | true | – | – | – | – | LSIDE | – | false/false/false | – | – | – |
| 12 | FN45 | Display Item | – | – | 100 | – | true | – | – | – | – | LSIDE | – | false/false/false | – | – | – |
| 13 | FN7 | Display Item | – | – | 100 | – | true | – | – | – | – | LSIDE | – | false/false/false | – | – | – |
| 14 | FN44 | Display Item | – | – | 100 | – | true | – | – | – | – | LSIDE | – | false/false/false | – | – | – |
| 15 | FN8 | Display Item | – | – | 100 | – | true | – | – | – | – | LSIDE | – | false/false/false | – | – | – |
| 16 | FN43 | Display Item | – | – | 100 | – | true | – | – | – | – | LSIDE | – | false/false/false | – | – | – |
| 17 | FN9 | Display Item | – | – | 100 | – | true | – | – | – | – | LSIDE | – | false/false/false | – | – | – |
| 18 | FN42 | Display Item | – | – | 100 | – | true | – | – | – | – | LSIDE | – | false/false/false | – | – | – |
| 19 | FN10 | Display Item | – | – | 100 | – | true | – | – | – | – | LSIDE | – | false/false/false | – | – | – |
| 20 | FN41 | Display Item | – | – | 100 | – | true | – | – | – | – | LSIDE | – | false/false/false | – | – | – |
| 21 | FN11 | Display Item | – | – | 100 | – | true | – | – | – | – | LSIDE | – | false/false/false | – | – | – |
| 22 | FN40 | Display Item | – | – | 100 | – | true | – | – | – | – | LSIDE | – | false/false/false | – | – | – |
| 23 | FN12 | Display Item | – | – | 100 | – | true | – | – | – | – | LSIDE | – | false/false/false | – | – | – |
| 24 | FN39 | Display Item | – | – | 100 | – | true | – | – | – | – | LSIDE | – | false/false/false | – | – | – |
| 25 | FN13 | Display Item | – | – | 100 | – | true | – | – | – | – | LSIDE | – | false/false/false | – | – | – |
| 26 | FN38 | Display Item | – | – | 100 | – | true | – | – | – | – | LSIDE | – | false/false/false | – | – | – |
| 27 | FN14 | Display Item | – | – | 100 | – | true | – | – | – | – | LSIDE | – | false/false/false | – | – | – |
| 28 | FN37 | Display Item | – | – | 100 | – | true | – | – | – | – | LSIDE | – | false/false/false | – | – | – |
| 29 | FN15 | Display Item | – | – | 100 | – | true | – | – | – | – | LSIDE | – | false/false/false | – | – | – |
| 30 | FN36 | Display Item | – | – | 100 | – | true | – | – | – | – | LSIDE | – | false/false/false | – | – | – |
| 31 | FN16 | Display Item | – | – | 100 | – | true | – | – | – | – | LSIDE | – | false/false/false | – | – | – |
| 32 | FN17 | Display Item | – | – | 100 | – | true | – | – | – | – | LSIDE | – | false/false/false | – | – | – |
| 33 | FN34 | Display Item | – | – | 100 | – | true | – | – | – | – | LSIDE | – | false/false/false | – | – | – |
| 34 | FN35 | Display Item | – | – | 100 | – | true | – | – | – | – | LSIDE | – | false/false/false | – | – | – |
| 35 | FN18 | Display Item | – | – | 100 | – | true | – | – | – | – | LSIDE | – | false/false/false | – | – | – |
| 36 | FN33 | Display Item | – | – | 100 | – | true | – | – | – | – | LSIDE | – | false/false/false | – | – | – |
| 37 | FN19 | Display Item | – | – | 100 | – | true | – | – | – | – | LSIDE | – | false/false/false | – | – | – |
| 38 | FN32 | Display Item | – | – | 100 | – | true | – | – | – | – | LSIDE | – | false/false/false | – | – | – |
| 39 | FN20 | Display Item | – | – | 100 | – | true | – | – | – | – | LSIDE | – | false/false/false | – | – | – |
| 40 | FN31 | Display Item | – | – | 100 | – | true | – | – | – | – | LSIDE | – | false/false/false | – | – | – |
| 41 | FN21 | Display Item | – | – | 100 | – | true | – | – | – | – | LSIDE | – | false/false/false | – | – | – |
| 42 | FN30 | Display Item | – | – | 100 | – | true | – | – | – | – | LSIDE | – | false/false/false | – | – | – |
| 43 | FN22 | Display Item | – | – | 100 | – | true | – | – | – | – | LSIDE | – | false/false/false | – | – | – |
| 44 | FN29 | Display Item | – | – | 100 | – | true | – | – | – | – | LSIDE | – | false/false/false | – | – | – |
| 45 | FN23 | Display Item | – | – | 100 | – | true | – | – | – | – | LSIDE | – | false/false/false | – | – | – |
| 46 | FN28 | Display Item | – | – | 100 | – | true | – | – | – | – | LSIDE | – | false/false/false | – | – | – |
| 47 | FN24 | Display Item | – | – | 100 | – | true | – | – | – | – | LSIDE | – | false/false/false | – | – | – |
| 48 | FN27 | Display Item | – | – | 100 | – | true | – | – | – | – | LSIDE | – | false/false/false | – | – | – |
| 49 | FN25 | Display Item | – | – | 100 | – | true | – | – | – | – | LSIDE | – | false/false/false | – | – | – |
| 50 | FN26 | Display Item | – | – | 100 | – | true | – | – | – | – | LSIDE | – | false/false/false | – | – | – |

### 4.2 Block `EDI_MSG` (2 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | EDI_MSG_TXT | Display Item | – | – | 100 | – | false | – | – | – | – | EDI_MSG | – | false/false/false | – | – | – |
| 2 | EDI_MSG_LOVE_BUT | Push Button | – | – | – | – | – | – | – | – | – | EDI_MSG | – | – | عرض الرسائل | – | – |

### 4.3 Block `TITLE` (12 items)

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
| 12 | VERSION | Display Item | – | – | – | – | – | – | – | – | – | TITLE | – | – | – | – | – |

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

### 4.5 Block `CNTNRS_IN_OUT_REQUEST` (14 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | PORT_CD | – | CGSO$CHAR_ARB | Number | 4 | PORT_CD | – | true | CGFK$CNTNRS_IN_OUT_REQUEST_POR | – | – | CG$PAGE_1 | – | ·/false/· | رقم الجمرك | – | Enter value for رقم الجمرك - list of values available |
| 2 | BTN_PORT_LOV | – | CGSO$LOV_BUT | – | 2 | – | false | true | – | – | – | CG$PAGE_1 | – | – | – | – | – |
| 3 | DSP_PORT_NAME | – | CGSO$CHAR_ARB_DO | – | – | – | false | false | – | – | – | CG$PAGE_1 | – | – | – | – | Enter value for |
| 4 | CNTNR_IN_OUT_REQ_ISN | – | CGSO$CHAR_ARB | Number | 11 | CNTNR_IN_OUT_REQ_ISN | – | false | – | – | – | CG$PAGE_1 | – | false/false/· | مسلسل الطلب | – | Enter value for مسلسل الطلب |
| 5 | REP_NBR | – | CGSO$CHAR_ARB | Number | 11 | REP_NBR | – | true | – | – | – | CG$PAGE_1 | – | ·/false/· | رقم المعقب | – | Enter value for رقم المعقب |
| 6 | BTN_REP_LOV | – | CGSO$LOV_BUT | – | – | – | false | false | – | – | – | CG$PAGE_1 | – | false/false/false | – | – | Enter value for |
| 7 | DSP_REP_NAME | – | CGSO$CHAR_ARB_DO | – | – | – | false | false | – | – | – | CG$PAGE_1 | – | – | – | – | Enter value for |
| 8 | CNTNR_MRK | – | CGSO$CHAR_ARB | – | 25 | CNTNR_MRK | – | true | – | – | – | CG$PAGE_1 | – | ·/false/· | رقم الحاوية الدولي | – | Enter value for رقم الحاوية الدولي |
| 9 | CNTNER_TYPE_CD | – | CGSO$CHAR_ARB | Number | 3 | CNTNER_TYPE_CD | – | true | CGFK$CNTNRS_IN_OUT_REQUEST_CNT | – | – | CG$PAGE_1 | – | ·/false/· | نوع الحاوية | – | Enter value for نوع الحاوية - list of values available |
| 10 | BTN_CNTNR_TYPE_LOV | – | CGSO$LOV_BUT | – | 2 | – | false | true | – | – | – | CG$PAGE_1 | – | – | – | – | – |
| 11 | DSP_CNTNR_TYPE_NAME | – | CGSO$CHAR_ARB_DO | – | – | – | false | false | – | – | – | CG$PAGE_1 | – | – | – | – | Enter value for |
| 12 | CNTNR_REQ_TYPE | List Item | CGSO$CHAR_ARB | Number | – | CNTNR_REQ_TYPE | – | true | – | 1 | – | CG$PAGE_1 | – | ·/false/· | نوع الطلب | – | 1=طلب ادخال حاوية الى الجمرك; 2=طلب اخراج حاوية من الجمرك |
| 13 | REQ_DATE | – | CGSO$GDATE_ARB | – | 19 | REQ_DATE | – | true | – | – | DD-MM-YYYY HH24:MI:SS | CG$PAGE_1 | – | ·/false/· | تاريخ الطلب | – | Enter value for تاريخ الطلب |
| 14 | REQ_STATUS | List Item | CGSO$CHAR_ARB | Number | 2 | REQ_STATUS | – | true | – | 1 | – | CG$PAGE_1 | – | – | حالة الطلب | – | 1=انتظار موافقة; 2=تمت الموافقة; 3=رفض الطلب |


## 5. Relations (master–detail)

**None.** The XML contains 0 `<Relation>` elements. Base-table block(s): `CNTNRS_IN_OUT_REQUEST`; the other 4 are control blocks.

## 6. Triggers


### 6.0 Trigger index

| # | Level | Owner | Trigger | Lines (total / active) | Exec. hierarchy | Source | Program units called |
|---|---|---|---|---|---|---|---|
| 1 | Form | FORM | KEY-EDIT | 17 / 14 | default (Override) | XML | – |
| 2 | Form | FORM | KEY-DUPREC | 8 / 6 | default (Override) | XML | – |
| 3 | Form | FORM | PRE-FORM | 34 / 21 | default (Override) | XML | KEY_CONTROL |
| 4 | Form | FORM | WHEN-NEW-FORM-INSTANCE | 140 / 113 | default (Override) | XML | CG$WHEN_NEW_FORM_INSTANCE, CHECK_EDI_MSG_TIMER, CHECK_EDI_ROLE_ID, CHECK_TIMEOUT, TOGGEL_WND |
| 5 | Form | FORM | WHEN-WINDOW-ACTIVATED | 28 / 22 | default (Override) | XML | – |
| 6 | Form | FORM | KEY-ENTQRY | 40 / 37 | default (Override) | XML | – |
| 7 | Form | FORM | ON-ERROR | 36 / 32 | default (Override) | XML | – |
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
| 20 | Form | FORM | KEY-EXIT | 48 / 42 | default (Override) | XML | KEY_CONTROL |
| 21 | Form | FORM | WHEN-MOUSE-DOWN | 2 / 1 | default (Override) | XML | – |
| 22 | Form | FORM | KEY-EXEQRY | 10 / 8 | default (Override) | XML | – |
| 23 | Form | FORM | KEY-F9 | 26 / 23 | default (Override) | XML | ADJ_FUNS |
| 24 | Form | FORM | WHEN-TIMER-EXPIRED | 47 / 44 | default (Override) | XML | FOR_EDI_MSG, RETURN_MSG, TURN_MSG, WHEN_TIMER_EXPIRED_MSG |
| 25 | Form | FORM | KEY-HELP | 18 / 16 | default (Override) | XML | – |
| 26 | Form | FORM | KEY-CLRFRM | 19 / 14 | default (Override) | XML | CG$WHEN_NEW_FORM_INSTANCE |
| 27 | Item | LSIDE.FN1 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 28 | Item | LSIDE.FN1 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 29 | Item | LSIDE.FN1 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 30 | Item | LSIDE.FN50 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 31 | Item | LSIDE.FN50 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 32 | Item | LSIDE.FN50 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 33 | Item | LSIDE.FN2 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 34 | Item | LSIDE.FN2 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 35 | Item | LSIDE.FN2 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 36 | Item | LSIDE.FN49 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 37 | Item | LSIDE.FN49 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 38 | Item | LSIDE.FN49 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 39 | Item | LSIDE.FN3 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 40 | Item | LSIDE.FN3 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 41 | Item | LSIDE.FN3 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 42 | Item | LSIDE.FN48 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 43 | Item | LSIDE.FN48 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 44 | Item | LSIDE.FN48 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 45 | Item | LSIDE.FN4 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 46 | Item | LSIDE.FN4 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 47 | Item | LSIDE.FN4 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 48 | Item | LSIDE.FN47 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 49 | Item | LSIDE.FN47 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 50 | Item | LSIDE.FN47 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 51 | Item | LSIDE.FN5 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 52 | Item | LSIDE.FN5 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 53 | Item | LSIDE.FN5 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 54 | Item | LSIDE.FN46 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 55 | Item | LSIDE.FN46 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 56 | Item | LSIDE.FN46 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 57 | Item | LSIDE.FN6 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 58 | Item | LSIDE.FN6 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 59 | Item | LSIDE.FN6 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 60 | Item | LSIDE.FN45 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 61 | Item | LSIDE.FN45 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 62 | Item | LSIDE.FN45 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 63 | Item | LSIDE.FN7 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 64 | Item | LSIDE.FN7 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 65 | Item | LSIDE.FN7 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 66 | Item | LSIDE.FN44 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 67 | Item | LSIDE.FN44 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 68 | Item | LSIDE.FN44 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 69 | Item | LSIDE.FN8 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 70 | Item | LSIDE.FN8 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 71 | Item | LSIDE.FN8 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 72 | Item | LSIDE.FN43 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 73 | Item | LSIDE.FN43 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 74 | Item | LSIDE.FN43 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 75 | Item | LSIDE.FN9 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 76 | Item | LSIDE.FN9 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 77 | Item | LSIDE.FN9 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 78 | Item | LSIDE.FN42 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 79 | Item | LSIDE.FN42 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 80 | Item | LSIDE.FN42 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 81 | Item | LSIDE.FN10 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 82 | Item | LSIDE.FN10 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 83 | Item | LSIDE.FN10 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 84 | Item | LSIDE.FN41 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 85 | Item | LSIDE.FN41 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 86 | Item | LSIDE.FN41 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 87 | Item | LSIDE.FN11 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 88 | Item | LSIDE.FN11 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 89 | Item | LSIDE.FN11 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 90 | Item | LSIDE.FN40 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 91 | Item | LSIDE.FN40 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 92 | Item | LSIDE.FN40 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 93 | Item | LSIDE.FN12 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 94 | Item | LSIDE.FN12 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 95 | Item | LSIDE.FN12 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 96 | Item | LSIDE.FN39 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 97 | Item | LSIDE.FN39 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 98 | Item | LSIDE.FN39 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 99 | Item | LSIDE.FN13 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 100 | Item | LSIDE.FN13 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 101 | Item | LSIDE.FN13 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 102 | Item | LSIDE.FN38 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 103 | Item | LSIDE.FN38 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 104 | Item | LSIDE.FN38 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 105 | Item | LSIDE.FN14 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 106 | Item | LSIDE.FN14 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 107 | Item | LSIDE.FN14 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 108 | Item | LSIDE.FN37 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 109 | Item | LSIDE.FN37 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 110 | Item | LSIDE.FN37 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 111 | Item | LSIDE.FN15 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 112 | Item | LSIDE.FN15 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 113 | Item | LSIDE.FN15 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 114 | Item | LSIDE.FN36 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 115 | Item | LSIDE.FN36 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 116 | Item | LSIDE.FN36 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 117 | Item | LSIDE.FN16 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 118 | Item | LSIDE.FN16 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 119 | Item | LSIDE.FN16 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 120 | Item | LSIDE.FN17 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 121 | Item | LSIDE.FN17 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 122 | Item | LSIDE.FN17 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 123 | Item | LSIDE.FN34 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 124 | Item | LSIDE.FN34 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 125 | Item | LSIDE.FN34 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 126 | Item | LSIDE.FN35 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 127 | Item | LSIDE.FN35 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 128 | Item | LSIDE.FN35 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 129 | Item | LSIDE.FN18 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 130 | Item | LSIDE.FN18 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 131 | Item | LSIDE.FN18 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 132 | Item | LSIDE.FN33 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 133 | Item | LSIDE.FN33 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 134 | Item | LSIDE.FN33 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 135 | Item | LSIDE.FN19 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 136 | Item | LSIDE.FN19 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 137 | Item | LSIDE.FN19 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 138 | Item | LSIDE.FN32 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 139 | Item | LSIDE.FN32 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 140 | Item | LSIDE.FN32 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 141 | Item | LSIDE.FN20 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 142 | Item | LSIDE.FN20 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 143 | Item | LSIDE.FN20 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 144 | Item | LSIDE.FN31 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 145 | Item | LSIDE.FN31 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 146 | Item | LSIDE.FN31 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 147 | Item | LSIDE.FN21 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 148 | Item | LSIDE.FN21 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 149 | Item | LSIDE.FN21 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 150 | Item | LSIDE.FN30 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 151 | Item | LSIDE.FN30 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 152 | Item | LSIDE.FN30 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 153 | Item | LSIDE.FN22 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 154 | Item | LSIDE.FN22 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 155 | Item | LSIDE.FN22 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 156 | Item | LSIDE.FN29 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 157 | Item | LSIDE.FN29 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 158 | Item | LSIDE.FN29 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 159 | Item | LSIDE.FN23 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 160 | Item | LSIDE.FN23 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 161 | Item | LSIDE.FN23 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 162 | Item | LSIDE.FN28 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 163 | Item | LSIDE.FN28 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 164 | Item | LSIDE.FN28 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 165 | Item | LSIDE.FN24 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 166 | Item | LSIDE.FN24 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 167 | Item | LSIDE.FN24 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 168 | Item | LSIDE.FN27 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 169 | Item | LSIDE.FN27 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 170 | Item | LSIDE.FN27 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 171 | Item | LSIDE.FN25 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 172 | Item | LSIDE.FN25 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 173 | Item | LSIDE.FN25 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 174 | Item | LSIDE.FN26 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 175 | Item | LSIDE.FN26 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 176 | Item | LSIDE.FN26 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 177 | Item | EDI_MSG.EDI_MSG_LOVE_BUT | WHEN-BUTTON-PRESSED | 1 / 1 | default (Override) | XML | EDI_MSG_LOV |
| 178 | Item | TITLE.CGSO$CHAR_ARB_ED | KEY-LISTVAL | 1 / 1 | default (Override) | XML | – |
| 179 | Item | TITLE.CGSO$CHAR_ARB_DO_ENB_Y | KEY-LISTVAL | 1 / 1 | default (Override) | XML | – |
| 180 | Item | TITLE.CGSO$CHAR_ARB_MLINE | KEY-LISTVAL | 1 / 1 | default (Override) | XML | – |
| 181 | Item | TITLE.CGSO$CHAR_ARB | KEY-LISTVAL | 1 / 1 | default (Override) | XML | – |
| 182 | Item | TITLE.CGSO$CHAR_ARB_DO | KEY-LISTVAL | 1 / 1 | default (Override) | XML | – |
| 183 | Item | TITLE.SYSTEM_DATE | WHEN-VALIDATE-ITEM | 13 / 12 | default (Override) | XML | – |
| 184 | Block | TOOLBAR | KEY-DOWN | 3 / 3 | default (Override) | XML | – |
| 185 | Block | TOOLBAR | KEY-UP | 3 / 3 | default (Override) | XML | – |
| 186 | Block | TOOLBAR | KEY-NEXT-ITEM | 10 / 10 | Before | XML | EXECUTE_FUNCTION |
| 187 | Item | TOOLBAR.SAVE | WHEN-BUTTON-PRESSED | 15 / 12 | default (Override) | XML | – |
| 188 | Item | TOOLBAR.CLEAR_ALL | WHEN-BUTTON-PRESSED | 4 / 4 | default (Override) | XML | – |
| 189 | Item | TOOLBAR.EXIT | WHEN-BUTTON-PRESSED | 19 / 15 | default (Override) | XML | – |
| 190 | Item | TOOLBAR.EXIT1 | WHEN-BUTTON-PRESSED | 42 / 38 | default (Override) | XML | KEY_CONTROL |
| 191 | Item | TOOLBAR.ENTER | WHEN-BUTTON-PRESSED | 26 / 24 | default (Override) | XML | – |
| 192 | Item | TOOLBAR.EXECUTE | WHEN-BUTTON-PRESSED | 1 / 1 | default (Override) | XML | – |
| 193 | Item | TOOLBAR.REMOVE | WHEN-BUTTON-PRESSED | 1 / 1 | default (Override) | XML | – |
| 194 | Item | TOOLBAR.LIST_VALUE | WHEN-BUTTON-PRESSED | 1 / 1 | default (Override) | XML | – |
| 195 | Item | TOOLBAR.HELP | WHEN-BUTTON-PRESSED | 10 / 9 | default (Override) | XML | – |
| 196 | Item | TOOLBAR.LAST_REC | WHEN-BUTTON-PRESSED | 1 / 1 | default (Override) | XML | – |
| 197 | Item | TOOLBAR.RE_ENTER_QUERY | WHEN-BUTTON-PRESSED | 6 / 6 | default (Override) | XML | – |
| 198 | Item | TOOLBAR.FIRST_REC | WHEN-BUTTON-PRESSED | 1 / 1 | default (Override) | XML | – |
| 199 | Item | TOOLBAR.PAGE_UP | WHEN-BUTTON-PRESSED | 1 / 1 | default (Override) | XML | – |
| 200 | Item | TOOLBAR.PAGE_DOWN | WHEN-BUTTON-PRESSED | 1 / 1 | default (Override) | XML | – |
| 201 | Item | TOOLBAR.FUN_BUT | WHEN-MOUSE-UP | 15 / 12 | default (Override) | XML | – |
| 202 | Item | TOOLBAR.FUN_BUT | WHEN-MOUSE-DOWN | 13 / 10 | default (Override) | XML | ADJ_FUNS |
| 203 | Block | CNTNRS_IN_OUT_REQUEST | ON-ERROR | 92 / 70 | default (Override) | XML | CGTE$CHECK_CONSTRAINT_VIO |
| 204 | Block | CNTNRS_IN_OUT_REQUEST | PRE-INSERT | 19 / 17 | default (Override) | XML | CGUI$GET_NEXT_CNTNR_IN_OUT_REQ |
| 205 | Block | CNTNRS_IN_OUT_REQUEST | KEY-DUPREC | 23 / 15 | default (Override) | XML | – |
| 206 | Block | CNTNRS_IN_OUT_REQUEST | KEY-HELP | 18 / 16 | default (Override) | XML | – |
| 207 | Block | CNTNRS_IN_OUT_REQUEST | POST-QUERY | 33 / 31 | default (Override) | XML | – |
| 208 | Block | CNTNRS_IN_OUT_REQUEST | PRE-RECORD | 9 / 9 | default (Override) | XML | – |
| 209 | Block | CNTNRS_IN_OUT_REQUEST | PRE-UPDATE | 3 / 3 | default (Override) | XML | INS_CNTNRS_MOVMENTS |
| 210 | Item | CNTNRS_IN_OUT_REQUEST.PORT_CD | KEY-LISTVAL | 37 / 35 | default (Override) | XML | CALL_PORTS_LOV |
| 211 | Item | CNTNRS_IN_OUT_REQUEST.PORT_CD | KEY-NEXT-ITEM | 7 / 7 | default (Override) | XML | – |
| 212 | Item | CNTNRS_IN_OUT_REQUEST.BTN_PORT_LOV | WHEN-BUTTON-PRESSED | 9 / 7 | default (Override) | XML | – |
| 213 | Item | CNTNRS_IN_OUT_REQUEST.DSP_PORT_NAME | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 214 | Item | CNTNRS_IN_OUT_REQUEST.CNTNR_IN_OUT_REQ_ISN | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 215 | Item | CNTNRS_IN_OUT_REQUEST.REP_NBR | KEY-LISTVAL | 37 / 35 | default (Override) | XML | CALL_REP_LOV |
| 216 | Item | CNTNRS_IN_OUT_REQUEST.REP_NBR | KEY-NEXT-ITEM | 7 / 7 | default (Override) | XML | – |
| 217 | Item | CNTNRS_IN_OUT_REQUEST.BTN_REP_LOV | WHEN-BUTTON-PRESSED | 9 / 7 | default (Override) | XML | – |
| 218 | Item | CNTNRS_IN_OUT_REQUEST.DSP_REP_NAME | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 219 | Item | CNTNRS_IN_OUT_REQUEST.CNTNR_MRK | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 220 | Item | CNTNRS_IN_OUT_REQUEST.CNTNER_TYPE_CD | KEY-LISTVAL | 37 / 35 | default (Override) | XML | CALL_CNTNR_TYPE_LOV |
| 221 | Item | CNTNRS_IN_OUT_REQUEST.CNTNER_TYPE_CD | KEY-NEXT-ITEM | 8 / 7 | default (Override) | XML | – |
| 222 | Item | CNTNRS_IN_OUT_REQUEST.BTN_CNTNR_TYPE_LOV | WHEN-BUTTON-PRESSED | 9 / 7 | default (Override) | XML | – |
| 223 | Item | CNTNRS_IN_OUT_REQUEST.DSP_CNTNR_TYPE_NAME | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 224 | Item | CNTNRS_IN_OUT_REQUEST.CNTNR_REQ_TYPE | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 225 | Item | CNTNRS_IN_OUT_REQUEST.REQ_DATE | WHEN-VALIDATE-ITEM | 20 / 1 | default (Override) | XML | – |
| 226 | Item | CNTNRS_IN_OUT_REQUEST.REQ_DATE | KEY-LISTVAL | 26 / 25 | default (Override) | XML | – |
| 227 | Item | CNTNRS_IN_OUT_REQUEST.REQ_DATE | KEY-F4 | 26 / 25 | default (Override) | XML | – |
| 228 | Item | CNTNRS_IN_OUT_REQUEST.REQ_STATUS | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |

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
- Lines: 34 total / 21 active (non-blank, non-comment)
- Built-ins: FORMS_DDL, SET_APPLICATION_PROPERTY, SET_WINDOW_PROPERTY
- Program units (form): KEY_CONTROL
- Library / DB package calls: CGHP$PRE_FORM, KEY_CONTROL.FOUND_KEY, WIN_API_SESSION.CHANGE_MDI_ICON, WIN_API_SESSION.TIMEOUT_DELETE_TIMER, WIN_API_UTILITY.GET_ACTIVE_WINDOW

```plsql
/* CGAP$TES_SEQUENCE_BEFORE */
declare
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
- Lines: 140 total / 113 active (non-blank, non-comment)
- Built-ins: CREATE_TIMER, EXIT_FORM, FIND_TIMER, GET_VIEW_PROPERTY, GET_WINDOW_PROPERTY, ID_NULL, SET_ITEM_PROPERTY, SET_TIMER, SET_VIEW_PROPERTY, SET_WINDOW_PROPERTY
- Program units (form): CG$WHEN_NEW_FORM_INSTANCE, CHECK_EDI_MSG_TIMER, CHECK_EDI_ROLE_ID, CHECK_TIMEOUT, TOGGEL_WND
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, GNRL.GET_CUSTOMS_SETTING, SEC_DLL.ISWNDCAPTIONDISPLAYED, STR.DISPALERT, SYS.DBMS_APPLICATION_INFO.SET_MODULE, TMPLT.ENB_DIS_FUN_BUT, TMPLT.LOAD_FUNCTIONS, WIN_API_SESSION.TIMEOUT_START_TIMER, WIN_API_UTILITY.GET_ACTIVE_WINDOW

```plsql
/* CGAP$TES_SEQUENCE_BEFORE */
DECLARE
	cust_clk Timer;
  SYSTEM_DATE   VARCHAR2(20);
  SDATE1  DATE;
	--V_FUN_ITEM_REC 	TMPLT.CUR_Fun_Items%ROWTYPE;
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
/* CGAP$TES_SEQUENCE_BEFORE */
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
    AND PORT_CD = :PARAMETER.P_CURR_PORT_CD /* Central By Nasser 20-02-2025 */	;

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
- Lines: 28 total / 22 active (non-blank, non-comment)
- Built-ins: SET_VIEW_PROPERTY, SET_WINDOW_PROPERTY
- Program units (form): –
- Library / DB package calls: HIJDATE.CUR_HIJ_DATE, TMPLT.ENB_DIS_FUN_BUT

```plsql
/* CGAP$TES_SEQUENCE_BEFORE */
declare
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
    Des$FORM_ERRORS.PUSH(Des$FORM_ERRORS.MSGGETTEXT(23, 'Help file is missing or incorrect'), 'W', 'OFG', 23);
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

#### CNTNRS_IN_OUT_REQUEST · ON-ERROR

- Level: Block · Owner: `CNTNRS_IN_OUT_REQUEST` · Execution hierarchy: default (Override)
- Lines: 92 total / 70 active (non-blank, non-comment)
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
        Des$FORM_ERRORS.RAISE_FAILURE;
      END IF;

      /* Check and report the constraint violations specific to this block */
      constraint_name := CGTE$STRIP_CONSTRAINT(server_msg);

      /* FK - Parent key not found */
      IF (server_err = 2291) THEN
        IF (constraint_name = 'COCUSTOMS_REP_FK') THEN
          Des$FORM_ERRORS.PUSH(Des$FORM_ERRORS.MSGGETTEXT(13, 'This <p1> does not exist', 'رقم المعقب,رقم الجمرك' ), 'E', 'OFG', 13);
        ELSIF (constraint_name = 'COCUSTOMS_CNTT_FK') THEN
          Des$FORM_ERRORS.PUSH(Des$FORM_ERRORS.MSGGETTEXT(13, 'This <p1> does not exist', 'نوع الحاوية' ), 'E', 'OFG', 13);
        ELSE
          Des$FORM_ERRORS.PUSH(server_msg, 'I', 'OFG', 0);
        END IF;
        Des$FORM_ERRORS.RAISE_FAILURE;
      END IF;

      /* FK - Child record found */
      IF (server_err = 2292) THEN
        IF (err_code = 40509) THEN
          Des$FORM_ERRORS.PUSH(server_msg, 'I', 'OFG', 0);
        END IF;
        Des$FORM_ERRORS.RAISE_FAILURE;
      END IF;
    END IF;

    IF (err_type = 'FRM' AND
        err_code = 40735 ) THEN


      /* Remove recursive errors from the top of the stack */
      WHILE (server_err = 604) LOOP
        CGTE$POP_ERROR_STACK(server_err, server_msg);
      END LOOP;

      /* If error not found, issue default message */
      Des$FORM_ERRORS.PUSH(err_type||'-'||to_char(server_err)||': '||server_msg, 'I', 'OFG', 0);
      Des$FORM_ERRORS.RAISE_FAILURE;
    END IF;

    /* If error not found, issue default message */
    Des$FORM_ERRORS.PUSH(err_type||'-'||to_char(err_code)||': '||ERROR_TEXT, 'I', 'OFG', 0);
    Des$FORM_ERRORS.RAISE_FAILURE;

  END;
END;
```

#### CNTNRS_IN_OUT_REQUEST · PRE-INSERT

- Level: Block · Owner: `CNTNRS_IN_OUT_REQUEST` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 19 total / 17 active (non-blank, non-comment)
- Built-ins: NAME_IN
- Program units (form): CGUI$GET_NEXT_CNTNR_IN_OUT_REQ
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE

```plsql
/* CGUI$GET_UNIQUE_ID */
/* Generate unique identifier value for item from unique source */
BEGIN
  IF (name_in('CNTNRS_IN_OUT_REQUEST.CNTNR_IN_OUT_REQ_ISN') IS NULL) THEN
    BEGIN
      CGUI$GET_NEXT_CNTNR_IN_OUT_REQ(
        :CNTNRS_IN_OUT_REQUEST.CNTNR_IN_OUT_REQ_ISN);  /* OUT: Next value from sequence                                                                                                                                                       */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$FORM_ERRORS.PUSH(Des$FORM_ERRORS.MSGGETTEXT(3, 'No row in table <p1>', 'SYS.DUAL' ), 'F', 'OFG', 3);
        Des$FORM_ERRORS.RAISE_FAILURE;
      WHEN TOO_MANY_ROWS THEN
        Des$FORM_ERRORS.PUSH(Des$FORM_ERRORS.MSGGETTEXT(24, 'More than one row in table <p1>', 'SYS.DUAL' ), 'F', 'OFG', 24);
        Des$FORM_ERRORS.RAISE_FAILURE;
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
END;
```

#### CNTNRS_IN_OUT_REQUEST · KEY-DUPREC

- Level: Block · Owner: `CNTNRS_IN_OUT_REQUEST` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 23 total / 15 active (non-blank, non-comment)
- Built-ins: DUPLICATE_RECORD
- Program units (form): –
- Library / DB package calls: CG$CHK_PACKAGE_FAILURE, CGTE$OTHER_EXCEPTIONS

```plsql
/* CGUI$PRESERVE_UID */
/* Save the value of the UID item prior to duplicating the record */
BEGIN
  :GLOBAL.CG$TEMP_0 := :CNTNRS_IN_OUT_REQUEST.CNTNR_IN_OUT_REQ_ISN;
END;

/* CGGN$KEY_DUPREC */
/* Perform the key's standard functionality */
BEGIN
  duplicate_record;
  BEGIN
    CG$CHK_PACKAGE_FAILURE;
  EXCEPTION
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
END;

/* CGUI$RESTORE_UID */
/* Put back the value of the UID item as it was prior to duplication */
BEGIN
  :CNTNRS_IN_OUT_REQUEST.CNTNR_IN_OUT_REQ_ISN := :GLOBAL.CG$TEMP_0;
END;
```

#### CNTNRS_IN_OUT_REQUEST · KEY-HELP

- Level: Block · Owner: `CNTNRS_IN_OUT_REQUEST` · Execution hierarchy: default (Override) · Fire in query: true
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
    Des$FORM_ERRORS.PUSH(Des$FORM_ERRORS.MSGGETTEXT(23, 'Help file is missing or incorrect'), 'W', 'OFG', 23);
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

#### CNTNRS_IN_OUT_REQUEST · POST-QUERY

- Level: Block · Owner: `CNTNRS_IN_OUT_REQUEST` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 33 total / 31 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
  SELECT PORT_NAME
  INTO :CNTNRS_IN_OUT_REQUEST.DSP_PORT_NAME
  FROM SD_PORTS
  WHERE PORT_CD = :CNTNRS_IN_OUT_REQUEST.PORT_CD
  ;
EXCEPTION
  WHEN OTHERS THEN
  NULL;
END;

BEGIN
  SELECT REP_NAME
  INTO :CNTNRS_IN_OUT_REQUEST.DSP_REP_NAME
  FROM REPS
  WHERE PORT_CD = :CNTNRS_IN_OUT_REQUEST.PORT_CD
    AND REP_NBR = :CNTNRS_IN_OUT_REQUEST.REP_NBR
  ;
EXCEPTION
  WHEN OTHERS THEN
  NULL;
END;

BEGIN
  SELECT CNTNR_TYPE
  INTO :CNTNRS_IN_OUT_REQUEST.DSP_CNTNR_TYPE_NAME
  FROM CNTNR_TYPES
  WHERE CNTNR_TYPE_CD = :CNTNRS_IN_OUT_REQUEST.CNTNER_TYPE_CD
  ;
EXCEPTION
  WHEN OTHERS THEN
  NULL;
END;
```

#### CNTNRS_IN_OUT_REQUEST · PRE-RECORD

- Level: Block · Owner: `CNTNRS_IN_OUT_REQUEST` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 9 total / 9 active (non-blank, non-comment)
- Built-ins: FIND_BLOCK, SET_BLOCK_PROPERTY
- Program units (form): –
- Library / DB package calls: –

```plsql
DECLARE
	blk_id block := find_block('cntnrs_in_out_request');
BEGIN
	IF :cntnrs_in_out_request.req_status = 1 THEN -- فى انتظار الموافقة
		set_block_property(blk_id,update_allowed,property_true);
	else -- قبول أو رفض
		set_block_property(blk_id,update_allowed,property_false);
	END IF;
END;
```

#### CNTNRS_IN_OUT_REQUEST · PRE-UPDATE

- Level: Block · Owner: `CNTNRS_IN_OUT_REQUEST` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 3 total / 3 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): INS_CNTNRS_MOVMENTS
- Library / DB package calls: –

```plsql
BEGIN
	ins_cntnrs_movments;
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

#### LSIDE.FN50 · WHEN-MOUSE-ENTER

- Level: Item · Owner: `LSIDE.FN50` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_ENTER

```plsql
TMPLT.MOUSE_ENTER;
```

#### LSIDE.FN50 · WHEN-MOUSE-LEAVE

- Level: Item · Owner: `LSIDE.FN50` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_LEAVE

```plsql
TMPLT.MOUSE_LEAVE;
```

#### LSIDE.FN50 · WHEN-MOUSE-CLICK

- Level: Item · Owner: `LSIDE.FN50` · Execution hierarchy: default (Override)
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

#### LSIDE.FN49 · WHEN-MOUSE-ENTER

- Level: Item · Owner: `LSIDE.FN49` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_ENTER

```plsql
TMPLT.MOUSE_ENTER;
```

#### LSIDE.FN49 · WHEN-MOUSE-LEAVE

- Level: Item · Owner: `LSIDE.FN49` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_LEAVE

```plsql
TMPLT.MOUSE_LEAVE;
```

#### LSIDE.FN49 · WHEN-MOUSE-CLICK

- Level: Item · Owner: `LSIDE.FN49` · Execution hierarchy: default (Override)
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

#### LSIDE.FN48 · WHEN-MOUSE-ENTER

- Level: Item · Owner: `LSIDE.FN48` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_ENTER

```plsql
TMPLT.MOUSE_ENTER;
```

#### LSIDE.FN48 · WHEN-MOUSE-LEAVE

- Level: Item · Owner: `LSIDE.FN48` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_LEAVE

```plsql
TMPLT.MOUSE_LEAVE;
```

#### LSIDE.FN48 · WHEN-MOUSE-CLICK

- Level: Item · Owner: `LSIDE.FN48` · Execution hierarchy: default (Override)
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

#### LSIDE.FN47 · WHEN-MOUSE-ENTER

- Level: Item · Owner: `LSIDE.FN47` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_ENTER

```plsql
TMPLT.MOUSE_ENTER;
```

#### LSIDE.FN47 · WHEN-MOUSE-LEAVE

- Level: Item · Owner: `LSIDE.FN47` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_LEAVE

```plsql
TMPLT.MOUSE_LEAVE;
```

#### LSIDE.FN47 · WHEN-MOUSE-CLICK

- Level: Item · Owner: `LSIDE.FN47` · Execution hierarchy: default (Override)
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

#### LSIDE.FN46 · WHEN-MOUSE-ENTER

- Level: Item · Owner: `LSIDE.FN46` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_ENTER

```plsql
TMPLT.MOUSE_ENTER;
```

#### LSIDE.FN46 · WHEN-MOUSE-LEAVE

- Level: Item · Owner: `LSIDE.FN46` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_LEAVE

```plsql
TMPLT.MOUSE_LEAVE;
```

#### LSIDE.FN46 · WHEN-MOUSE-CLICK

- Level: Item · Owner: `LSIDE.FN46` · Execution hierarchy: default (Override)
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

#### LSIDE.FN45 · WHEN-MOUSE-ENTER

- Level: Item · Owner: `LSIDE.FN45` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_ENTER

```plsql
TMPLT.MOUSE_ENTER;
```

#### LSIDE.FN45 · WHEN-MOUSE-LEAVE

- Level: Item · Owner: `LSIDE.FN45` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_LEAVE

```plsql
TMPLT.MOUSE_LEAVE;
```

#### LSIDE.FN45 · WHEN-MOUSE-CLICK

- Level: Item · Owner: `LSIDE.FN45` · Execution hierarchy: default (Override)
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

#### LSIDE.FN44 · WHEN-MOUSE-ENTER

- Level: Item · Owner: `LSIDE.FN44` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_ENTER

```plsql
TMPLT.MOUSE_ENTER;
```

#### LSIDE.FN44 · WHEN-MOUSE-LEAVE

- Level: Item · Owner: `LSIDE.FN44` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_LEAVE

```plsql
TMPLT.MOUSE_LEAVE;
```

#### LSIDE.FN44 · WHEN-MOUSE-CLICK

- Level: Item · Owner: `LSIDE.FN44` · Execution hierarchy: default (Override)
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

#### LSIDE.FN43 · WHEN-MOUSE-ENTER

- Level: Item · Owner: `LSIDE.FN43` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_ENTER

```plsql
TMPLT.MOUSE_ENTER;
```

#### LSIDE.FN43 · WHEN-MOUSE-LEAVE

- Level: Item · Owner: `LSIDE.FN43` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_LEAVE

```plsql
TMPLT.MOUSE_LEAVE;
```

#### LSIDE.FN43 · WHEN-MOUSE-CLICK

- Level: Item · Owner: `LSIDE.FN43` · Execution hierarchy: default (Override)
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

#### LSIDE.FN42 · WHEN-MOUSE-ENTER

- Level: Item · Owner: `LSIDE.FN42` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_ENTER

```plsql
TMPLT.MOUSE_ENTER;
```

#### LSIDE.FN42 · WHEN-MOUSE-LEAVE

- Level: Item · Owner: `LSIDE.FN42` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_LEAVE

```plsql
TMPLT.MOUSE_LEAVE;
```

#### LSIDE.FN42 · WHEN-MOUSE-CLICK

- Level: Item · Owner: `LSIDE.FN42` · Execution hierarchy: default (Override)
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

#### LSIDE.FN41 · WHEN-MOUSE-ENTER

- Level: Item · Owner: `LSIDE.FN41` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_ENTER

```plsql
TMPLT.MOUSE_ENTER;
```

#### LSIDE.FN41 · WHEN-MOUSE-LEAVE

- Level: Item · Owner: `LSIDE.FN41` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_LEAVE

```plsql
TMPLT.MOUSE_LEAVE;
```

#### LSIDE.FN41 · WHEN-MOUSE-CLICK

- Level: Item · Owner: `LSIDE.FN41` · Execution hierarchy: default (Override)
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

#### LSIDE.FN40 · WHEN-MOUSE-ENTER

- Level: Item · Owner: `LSIDE.FN40` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_ENTER

```plsql
TMPLT.MOUSE_ENTER;
```

#### LSIDE.FN40 · WHEN-MOUSE-LEAVE

- Level: Item · Owner: `LSIDE.FN40` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_LEAVE

```plsql
TMPLT.MOUSE_LEAVE;
```

#### LSIDE.FN40 · WHEN-MOUSE-CLICK

- Level: Item · Owner: `LSIDE.FN40` · Execution hierarchy: default (Override)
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

#### LSIDE.FN39 · WHEN-MOUSE-ENTER

- Level: Item · Owner: `LSIDE.FN39` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_ENTER

```plsql
TMPLT.MOUSE_ENTER;
```

#### LSIDE.FN39 · WHEN-MOUSE-LEAVE

- Level: Item · Owner: `LSIDE.FN39` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_LEAVE

```plsql
TMPLT.MOUSE_LEAVE;
```

#### LSIDE.FN39 · WHEN-MOUSE-CLICK

- Level: Item · Owner: `LSIDE.FN39` · Execution hierarchy: default (Override)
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

#### LSIDE.FN38 · WHEN-MOUSE-ENTER

- Level: Item · Owner: `LSIDE.FN38` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_ENTER

```plsql
TMPLT.MOUSE_ENTER;
```

#### LSIDE.FN38 · WHEN-MOUSE-LEAVE

- Level: Item · Owner: `LSIDE.FN38` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_LEAVE

```plsql
TMPLT.MOUSE_LEAVE;
```

#### LSIDE.FN38 · WHEN-MOUSE-CLICK

- Level: Item · Owner: `LSIDE.FN38` · Execution hierarchy: default (Override)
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

#### LSIDE.FN37 · WHEN-MOUSE-ENTER

- Level: Item · Owner: `LSIDE.FN37` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_ENTER

```plsql
TMPLT.MOUSE_ENTER;
```

#### LSIDE.FN37 · WHEN-MOUSE-LEAVE

- Level: Item · Owner: `LSIDE.FN37` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_LEAVE

```plsql
TMPLT.MOUSE_LEAVE;
```

#### LSIDE.FN37 · WHEN-MOUSE-CLICK

- Level: Item · Owner: `LSIDE.FN37` · Execution hierarchy: default (Override)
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

#### LSIDE.FN36 · WHEN-MOUSE-ENTER

- Level: Item · Owner: `LSIDE.FN36` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_ENTER

```plsql
TMPLT.MOUSE_ENTER;
```

#### LSIDE.FN36 · WHEN-MOUSE-LEAVE

- Level: Item · Owner: `LSIDE.FN36` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_LEAVE

```plsql
TMPLT.MOUSE_LEAVE;
```

#### LSIDE.FN36 · WHEN-MOUSE-CLICK

- Level: Item · Owner: `LSIDE.FN36` · Execution hierarchy: default (Override)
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

#### LSIDE.FN34 · WHEN-MOUSE-ENTER

- Level: Item · Owner: `LSIDE.FN34` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_ENTER

```plsql
TMPLT.MOUSE_ENTER;
```

#### LSIDE.FN34 · WHEN-MOUSE-LEAVE

- Level: Item · Owner: `LSIDE.FN34` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_LEAVE

```plsql
TMPLT.MOUSE_LEAVE;
```

#### LSIDE.FN34 · WHEN-MOUSE-CLICK

- Level: Item · Owner: `LSIDE.FN34` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): MOUSE_CLICK
- Library / DB package calls: –

```plsql
MOUSE_CLICK;
```

#### LSIDE.FN35 · WHEN-MOUSE-ENTER

- Level: Item · Owner: `LSIDE.FN35` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_ENTER

```plsql
TMPLT.MOUSE_ENTER;
```

#### LSIDE.FN35 · WHEN-MOUSE-LEAVE

- Level: Item · Owner: `LSIDE.FN35` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_LEAVE

```plsql
TMPLT.MOUSE_LEAVE;
```

#### LSIDE.FN35 · WHEN-MOUSE-CLICK

- Level: Item · Owner: `LSIDE.FN35` · Execution hierarchy: default (Override)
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

#### LSIDE.FN33 · WHEN-MOUSE-ENTER

- Level: Item · Owner: `LSIDE.FN33` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_ENTER

```plsql
TMPLT.MOUSE_ENTER;
```

#### LSIDE.FN33 · WHEN-MOUSE-LEAVE

- Level: Item · Owner: `LSIDE.FN33` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_LEAVE

```plsql
TMPLT.MOUSE_LEAVE;
```

#### LSIDE.FN33 · WHEN-MOUSE-CLICK

- Level: Item · Owner: `LSIDE.FN33` · Execution hierarchy: default (Override)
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

#### LSIDE.FN32 · WHEN-MOUSE-ENTER

- Level: Item · Owner: `LSIDE.FN32` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_ENTER

```plsql
TMPLT.MOUSE_ENTER;
```

#### LSIDE.FN32 · WHEN-MOUSE-LEAVE

- Level: Item · Owner: `LSIDE.FN32` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_LEAVE

```plsql
TMPLT.MOUSE_LEAVE;
```

#### LSIDE.FN32 · WHEN-MOUSE-CLICK

- Level: Item · Owner: `LSIDE.FN32` · Execution hierarchy: default (Override)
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

#### LSIDE.FN31 · WHEN-MOUSE-ENTER

- Level: Item · Owner: `LSIDE.FN31` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_ENTER

```plsql
TMPLT.MOUSE_ENTER;
```

#### LSIDE.FN31 · WHEN-MOUSE-LEAVE

- Level: Item · Owner: `LSIDE.FN31` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_LEAVE

```plsql
TMPLT.MOUSE_LEAVE;
```

#### LSIDE.FN31 · WHEN-MOUSE-CLICK

- Level: Item · Owner: `LSIDE.FN31` · Execution hierarchy: default (Override)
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

#### LSIDE.FN30 · WHEN-MOUSE-ENTER

- Level: Item · Owner: `LSIDE.FN30` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_ENTER

```plsql
TMPLT.MOUSE_ENTER;
```

#### LSIDE.FN30 · WHEN-MOUSE-LEAVE

- Level: Item · Owner: `LSIDE.FN30` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_LEAVE

```plsql
TMPLT.MOUSE_LEAVE;
```

#### LSIDE.FN30 · WHEN-MOUSE-CLICK

- Level: Item · Owner: `LSIDE.FN30` · Execution hierarchy: default (Override)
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

#### LSIDE.FN29 · WHEN-MOUSE-ENTER

- Level: Item · Owner: `LSIDE.FN29` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_ENTER

```plsql
TMPLT.MOUSE_ENTER;
```

#### LSIDE.FN29 · WHEN-MOUSE-LEAVE

- Level: Item · Owner: `LSIDE.FN29` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_LEAVE

```plsql
TMPLT.MOUSE_LEAVE;
```

#### LSIDE.FN29 · WHEN-MOUSE-CLICK

- Level: Item · Owner: `LSIDE.FN29` · Execution hierarchy: default (Override)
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

#### LSIDE.FN28 · WHEN-MOUSE-ENTER

- Level: Item · Owner: `LSIDE.FN28` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_ENTER

```plsql
TMPLT.MOUSE_ENTER;
```

#### LSIDE.FN28 · WHEN-MOUSE-LEAVE

- Level: Item · Owner: `LSIDE.FN28` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_LEAVE

```plsql
TMPLT.MOUSE_LEAVE;
```

#### LSIDE.FN28 · WHEN-MOUSE-CLICK

- Level: Item · Owner: `LSIDE.FN28` · Execution hierarchy: default (Override)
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

#### LSIDE.FN27 · WHEN-MOUSE-ENTER

- Level: Item · Owner: `LSIDE.FN27` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_ENTER

```plsql
TMPLT.MOUSE_ENTER;
```

#### LSIDE.FN27 · WHEN-MOUSE-LEAVE

- Level: Item · Owner: `LSIDE.FN27` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_LEAVE

```plsql
TMPLT.MOUSE_LEAVE;
```

#### LSIDE.FN27 · WHEN-MOUSE-CLICK

- Level: Item · Owner: `LSIDE.FN27` · Execution hierarchy: default (Override)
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

#### LSIDE.FN26 · WHEN-MOUSE-ENTER

- Level: Item · Owner: `LSIDE.FN26` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_ENTER

```plsql
TMPLT.MOUSE_ENTER;
```

#### LSIDE.FN26 · WHEN-MOUSE-LEAVE

- Level: Item · Owner: `LSIDE.FN26` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.MOUSE_LEAVE

```plsql
TMPLT.MOUSE_LEAVE;
```

#### LSIDE.FN26 · WHEN-MOUSE-CLICK

- Level: Item · Owner: `LSIDE.FN26` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): MOUSE_CLICK
- Library / DB package calls: –

```plsql
MOUSE_CLICK;
```

#### EDI_MSG.EDI_MSG_LOVE_BUT · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `EDI_MSG.EDI_MSG_LOVE_BUT` · Execution hierarchy: default (Override)
- Lines: 1 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): EDI_MSG_LOV
- Library / DB package calls: –

```plsql
EDI_MSG_LOV;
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
- Lines: 10 total / 9 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: STR.DISPALERT

```plsql
--do_key('help');
DECLARE
	v_ver VARCHAR2(20) ;
BEGIN
v_ver := nvl(:global.current_version,'  لم يتم وضع اصدار بعد ') ;
str.dispalert('الإصدار الحالي هو رقم :  '||v_ver,'INformation');
exception
		when others then
			str.dispalert(' لم يتم وضع إصدار بعد   ','INformation');
END;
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

#### CNTNRS_IN_OUT_REQUEST.PORT_CD · KEY-LISTVAL

- Level: Item · Owner: `CNTNRS_IN_OUT_REQUEST.PORT_CD` · Execution hierarchy: default (Override)
- Lines: 37 total / 35 active (non-blank, non-comment)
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
	CALL_PORTS_LOV;
END;
```

#### CNTNRS_IN_OUT_REQUEST.PORT_CD · KEY-NEXT-ITEM

- Level: Item · Owner: `CNTNRS_IN_OUT_REQUEST.PORT_CD` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 7 total / 7 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM, NEXT_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
	IF :CNTNRS_IN_OUT_REQUEST.PORT_CD IS NULL THEN
		GO_ITEM('CNTNRS_IN_OUT_REQUEST.PORT_CD');
		DO_KEY('LIST_VALUES');
	END IF;
	NEXT_ITEM;
END;
```

#### CNTNRS_IN_OUT_REQUEST.BTN_PORT_LOV · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `CNTNRS_IN_OUT_REQUEST.BTN_PORT_LOV` · Execution hierarchy: default (Override)
- Lines: 9 total / 7 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
NULL;

BEGIN
	IF :CNTNRS_IN_OUT_REQUEST.PORT_CD IS NULL THEN
		GO_ITEM('CNTNRS_IN_OUT_REQUEST.PORT_CD');
		DO_KEY('LIST_VALUES');
	END IF;
END;
```

#### CNTNRS_IN_OUT_REQUEST.DSP_PORT_NAME · KEY-LISTVAL

- Level: Item · Owner: `CNTNRS_IN_OUT_REQUEST.DSP_PORT_NAME` · Execution hierarchy: default (Override)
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

#### CNTNRS_IN_OUT_REQUEST.CNTNR_IN_OUT_REQ_ISN · KEY-LISTVAL

- Level: Item · Owner: `CNTNRS_IN_OUT_REQUEST.CNTNR_IN_OUT_REQ_ISN` · Execution hierarchy: default (Override)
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

#### CNTNRS_IN_OUT_REQUEST.REP_NBR · KEY-LISTVAL

- Level: Item · Owner: `CNTNRS_IN_OUT_REQUEST.REP_NBR` · Execution hierarchy: default (Override)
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
	CALL_REP_LOV;
END;
```

#### CNTNRS_IN_OUT_REQUEST.REP_NBR · KEY-NEXT-ITEM

- Level: Item · Owner: `CNTNRS_IN_OUT_REQUEST.REP_NBR` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 7 total / 7 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM, NEXT_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
	IF :CNTNRS_IN_OUT_REQUEST.REP_NBR IS NULL THEN
		GO_ITEM('CNTNRS_IN_OUT_REQUEST.REP_NBR');
		DO_KEY('LIST_VALUES');
	END IF;
	NEXT_ITEM;
END;
```

#### CNTNRS_IN_OUT_REQUEST.BTN_REP_LOV · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `CNTNRS_IN_OUT_REQUEST.BTN_REP_LOV` · Execution hierarchy: default (Override)
- Lines: 9 total / 7 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
NULL;

BEGIN
	IF :CNTNRS_IN_OUT_REQUEST.REP_NBR IS NULL THEN
		GO_ITEM('CNTNRS_IN_OUT_REQUEST.REP_NBR');
		DO_KEY('LIST_VALUES');
	END IF;
END;
```

#### CNTNRS_IN_OUT_REQUEST.DSP_REP_NAME · KEY-LISTVAL

- Level: Item · Owner: `CNTNRS_IN_OUT_REQUEST.DSP_REP_NAME` · Execution hierarchy: default (Override)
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

#### CNTNRS_IN_OUT_REQUEST.CNTNR_MRK · KEY-LISTVAL

- Level: Item · Owner: `CNTNRS_IN_OUT_REQUEST.CNTNR_MRK` · Execution hierarchy: default (Override)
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

#### CNTNRS_IN_OUT_REQUEST.CNTNER_TYPE_CD · KEY-LISTVAL

- Level: Item · Owner: `CNTNRS_IN_OUT_REQUEST.CNTNER_TYPE_CD` · Execution hierarchy: default (Override)
- Lines: 37 total / 35 active (non-blank, non-comment)
- Built-ins: GET_BLOCK_PROPERTY, GET_ITEM_PROPERTY, GET_RECORD_PROPERTY, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CALL_CNTNR_TYPE_LOV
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
	CALL_CNTNR_TYPE_LOV;
END;
```

#### CNTNRS_IN_OUT_REQUEST.CNTNER_TYPE_CD · KEY-NEXT-ITEM

- Level: Item · Owner: `CNTNRS_IN_OUT_REQUEST.CNTNER_TYPE_CD` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 8 total / 7 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM, NEXT_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
	IF :CNTNRS_IN_OUT_REQUEST.CNTNER_TYPE_CD IS NULL THEN
		GO_ITEM('CNTNRS_IN_OUT_REQUEST.CNTNER_TYPE_CD');
		DO_KEY('LIST_VALUES');
	END IF;
	NEXT_ITEM;

END;
```

#### CNTNRS_IN_OUT_REQUEST.BTN_CNTNR_TYPE_LOV · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `CNTNRS_IN_OUT_REQUEST.BTN_CNTNR_TYPE_LOV` · Execution hierarchy: default (Override)
- Lines: 9 total / 7 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
NULL;

BEGIN
	IF :CNTNRS_IN_OUT_REQUEST.CNTNER_TYPE_CD IS NULL THEN
		GO_ITEM('CNTNRS_IN_OUT_REQUEST.CNTNER_TYPE_CD');
		DO_KEY('LIST_VALUES');
	END IF;
END;
```

#### CNTNRS_IN_OUT_REQUEST.DSP_CNTNR_TYPE_NAME · KEY-LISTVAL

- Level: Item · Owner: `CNTNRS_IN_OUT_REQUEST.DSP_CNTNR_TYPE_NAME` · Execution hierarchy: default (Override)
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

#### CNTNRS_IN_OUT_REQUEST.CNTNR_REQ_TYPE · KEY-LISTVAL

- Level: Item · Owner: `CNTNRS_IN_OUT_REQUEST.CNTNR_REQ_TYPE` · Execution hierarchy: default (Override)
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

#### CNTNRS_IN_OUT_REQUEST.REQ_DATE · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `CNTNRS_IN_OUT_REQUEST.REQ_DATE` · Execution hierarchy: default (Override)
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

#### CNTNRS_IN_OUT_REQUEST.REQ_DATE · KEY-LISTVAL

- Level: Item · Owner: `CNTNRS_IN_OUT_REQUEST.REQ_DATE` · Execution hierarchy: default (Override)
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

#### CNTNRS_IN_OUT_REQUEST.REQ_DATE · KEY-F4

- Level: Item · Owner: `CNTNRS_IN_OUT_REQUEST.REQ_DATE` · Execution hierarchy: default (Override)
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

#### CNTNRS_IN_OUT_REQUEST.REQ_STATUS · KEY-LISTVAL

- Level: Item · Owner: `CNTNRS_IN_OUT_REQUEST.REQ_STATUS` · Execution hierarchy: default (Override)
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

## 7. LOVs & Record Groups

| LOV | Title | Record group | Return items (column → item) | Attached to items | Validate from list | Auto-display |
|---|---|---|---|---|---|---|
| CGFK$CNTNRS_IN_OUT_REQUEST_POR | Valid values for رقم الجمرك | CGFK$CNTNRS_IN_OUT_REQUEST_POR | PORT_CD → CNTNRS_IN_OUT_REQUEST.PORT_CD; REP_NBR → CNTNRS_IN_OUT_REQUEST.REP_NBR | CNTNRS_IN_OUT_REQUEST.PORT_CD | not in XML (item property `ValidateFromList` absent → default/OLB) | default/OLB |
| CGFK$CNTNRS_IN_OUT_REQUEST_CNT | Valid values for نوع الحاوية | CGFK$CNTNRS_IN_OUT_REQUEST_CNT | CNTNER_TYPE_CD → CNTNRS_IN_OUT_REQUEST.CNTNER_TYPE_CD | CNTNRS_IN_OUT_REQUEST.CNTNER_TYPE_CD | not in XML (item property `ValidateFromList` absent → default/OLB) | default/OLB |

### 7.1 Record groups

#### CGFK$CNTNRS_IN_OUT_REQUEST_POR
- Type: Query · Attached to LOV: yes
- Columns: PORT_CD Number(3), REP_NBR Number(10)

```sql
SELECT PORT_CD  PORT_CD  /* CG$FK */
      ,REP_NBR  REP_NBR
FROM   REPS
```


#### CGFK$CNTNRS_IN_OUT_REQUEST_CNT
- Type: Query · Attached to LOV: yes
- Columns: CNTNER_TYPE_CD Number(2)

```sql
SELECT CNTNR_TYPE_CD  CNTNER_TYPE_CD  /* CG$FK */
FROM   CNTNR_TYPES
```



## 8. Canvases & Windows

| Canvas | Type | Window | Size (W×H) | Viewport | Tab pages | Items shown | Subclassed from |
|---|---|---|---|---|---|---|---|
| LSIDE | Stacked | CGSO$WINDOW_1 | 5490×4854 | 5510×4865 | – | 50: FN1, FN50, FN2, FN49, FN3, FN48, FN4, FN47, FN5, FN46, FN6, FN45, FN7, FN44, FN8, FN43, FN9, FN42, FN10, FN41, FN11, FN40, FN12, FN39, FN13, FN38, FN14, FN37, FN15, FN36, FN16, FN17, FN34, FN35, FN18, FN33, FN19, FN32, FN20, FN31, FN21, FN30, FN22, FN29, FN23, FN28, FN24, FN27, FN25, FN26 | : |
| EDI_MSG | Stacked | CGSO$WINDOW_1 | 2833×688 | 2865×708 | – | 2: EDI_MSG_TXT, EDI_MSG_LOVE_BUT | : |
| TITLE | Horizontal Toolbar | CGSO$WINDOW_1 | 8344×427 | 8406×542 | – | 4: SCREEN_NAME, USER_NAME, SYSTEM_DATE, VERSION | : |
| TOOLBAR | Stacked | CGSO$WINDOW_1 | 8365×292 | 8385×292 | – | 16: DUMMY, SAVE, CLEAR_ALL, EXIT, EXIT1, ENTER, EXECUTE, REMOVE, LIST_VALUE, HELP, LAST_REC, RE_ENTER_QUERY, FIRST_REC, PAGE_UP, PAGE_DOWN, FUN_BUT | : |
| CG$PAGE_1 | Content (default) / OLB | CGSO$WINDOW_1 | 8510×5531 | 0×5531 | – | 14: PORT_CD, BTN_PORT_LOV, DSP_PORT_NAME, CNTNR_IN_OUT_REQ_ISN, REP_NBR, BTN_REP_LOV, DSP_REP_NAME, CNTNR_MRK, CNTNER_TYPE_CD, BTN_CNTNR_TYPE_LOV, DSP_CNTNR_TYPE_NAME, CNTNR_REQ_TYPE, REQ_DATE, REQ_STATUS | cic_olb.olb:CGSO$CANVAS |

| Window | Modal | Title | Size | Subclassed from |
|---|---|---|---|---|
| CGSO$WINDOW_1 | default/OLB | – | default/OLB | cic_olb.olb:CGSO$WINDOW_1 |

Graphics objects on canvases (boilerplate, from XML):

| Canvas | Name | Type | Subclassed from |
|---|---|---|---|
| LSIDE | LINE617 | Line | – |
| TITLE | RECT9 | Rectangle | – |
| TITLE | RECT10 | Rectangle | – |


## 9. Program Units

| # | Name | Type | Lines (total / active) | Called by | Uses built-ins | Calls (form PUs) | Library / DB calls |
|---|---|---|---|---|---|---|---|
| 1 | KEY_CONTROL | Package Body | 91 / 76 | FORM.KEY-EXIT, FORM.PRE-FORM, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED | SET_ITEM_PROPERTY | – | – |
| 2 | KEY_CONTROL | Package Spec | 4 / 4 | FORM.KEY-EXIT, FORM.PRE-FORM, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED | – | – | – |
| 3 | CHECK_TIMEOUT | Function | 25 / 23 | FORM.WHEN-NEW-FORM-INSTANCE | TEXT_IO | – | – |
| 4 | MOUSE_CLICK | Procedure | 10 / 7 | LSIDE.FN1.WHEN-MOUSE-CLICK, LSIDE.FN10.WHEN-MOUSE-CLICK, LSIDE.FN11.WHEN-MOUSE-CLICK, LSIDE.FN12.WHEN-MOUSE-CLICK, LSIDE.FN13.WHEN-MOUSE-CLICK, LSIDE.FN14.WHEN-MOUSE-CLICK, LSIDE.FN15.WHEN-MOUSE-CLICK, LSIDE.FN16.WHEN-MOUSE-CLICK, LSIDE.FN17.WHEN-MOUSE-CLICK, LSIDE.FN18.WHEN-MOUSE-CLICK, LSIDE.FN19.WHEN-MOUSE-CLICK, LSIDE.FN2.WHEN-MOUSE-CLICK, LSIDE.FN20.WHEN-MOUSE-CLICK, LSIDE.FN21.WHEN-MOUSE-CLICK, LSIDE.FN22.WHEN-MOUSE-CLICK, LSIDE.FN23.WHEN-MOUSE-CLICK, LSIDE.FN24.WHEN-MOUSE-CLICK, LSIDE.FN25.WHEN-MOUSE-CLICK, LSIDE.FN26.WHEN-MOUSE-CLICK, LSIDE.FN27.WHEN-MOUSE-CLICK, LSIDE.FN28.WHEN-MOUSE-CLICK, LSIDE.FN29.WHEN-MOUSE-CLICK, LSIDE.FN3.WHEN-MOUSE-CLICK, LSIDE.FN30.WHEN-MOUSE-CLICK, LSIDE.FN31.WHEN-MOUSE-CLICK, LSIDE.FN32.WHEN-MOUSE-CLICK, LSIDE.FN33.WHEN-MOUSE-CLICK, LSIDE.FN34.WHEN-MOUSE-CLICK, LSIDE.FN35.WHEN-MOUSE-CLICK, LSIDE.FN36.WHEN-MOUSE-CLICK, LSIDE.FN37.WHEN-MOUSE-CLICK, LSIDE.FN38.WHEN-MOUSE-CLICK, LSIDE.FN39.WHEN-MOUSE-CLICK, LSIDE.FN4.WHEN-MOUSE-CLICK, LSIDE.FN40.WHEN-MOUSE-CLICK, LSIDE.FN41.WHEN-MOUSE-CLICK, LSIDE.FN42.WHEN-MOUSE-CLICK, LSIDE.FN43.WHEN-MOUSE-CLICK, LSIDE.FN44.WHEN-MOUSE-CLICK, LSIDE.FN45.WHEN-MOUSE-CLICK, LSIDE.FN46.WHEN-MOUSE-CLICK, LSIDE.FN47.WHEN-MOUSE-CLICK, LSIDE.FN48.WHEN-MOUSE-CLICK, LSIDE.FN49.WHEN-MOUSE-CLICK, LSIDE.FN5.WHEN-MOUSE-CLICK, LSIDE.FN50.WHEN-MOUSE-CLICK, LSIDE.FN6.WHEN-MOUSE-CLICK, LSIDE.FN7.WHEN-MOUSE-CLICK, LSIDE.FN8.WHEN-MOUSE-CLICK, LSIDE.FN9.WHEN-MOUSE-CLICK | COPY, GO_ITEM, NAME_IN, SET_ITEM_PROPERTY | EXECUTE_FUNCTION | – |
| 5 | TOGGEL_WND | Procedure | 23 / 19 | FORM.WHEN-NEW-FORM-INSTANCE | GET_WINDOW_PROPERTY | – | SEC_DLL.TOGGLEWNDCAPTION, WIN_API_UTILITY.GET_ACTIVE_WINDOW |
| 6 | PRINT_REPORT | Procedure | 119 / 106 | not referenced in XML code | ADD_PARAMETER, CALL_FORM, DEFAULT_VALUE | – | ADJ_PRN.ADJ_REPORT_PRINTER, REP.RUN_PRODUCT, STR.DISPALERT, TMPLT.FUN_ITEMS |
| 7 | EXECUTE_FUNCTION | Procedure | 160 / 144 | PU MOUSE_CLICK, TOOLBAR.KEY-NEXT-ITEM | ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DEFAULT_VALUE, DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, ID_NULL, NAME_IN, SET_VIEW_PROPERTY, RAISE FORM_TRIGGER_FAILURE | EXEC_FUNS | ADJ_PRN.ADJ_REPORT_PRINTER, REP.RUN_PRODUCT, STR.DISPALERT, TMPLT.FUN_ITEMS |
| 8 | TERMINATE_FUN | Procedure | 14 / 11 | not referenced in XML code | DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, ID_NULL, ISSUE_ROLLBACK, RAISE FORM_TRIGGER_FAILURE | – | – |
| 9 | CHECK_EDI_MSG_LOV | Function | 17 / 16 | not referenced in XML code | – | – | – |
| 10 | CHECK_EDI_MSG_TIMER | Function | 17 / 16 | FORM.WHEN-NEW-FORM-INSTANCE | – | – | – |
| 11 | CHECK_EDI_ROLE_ID | Function | 34 / 33 | FORM.WHEN-NEW-FORM-INSTANCE | – | – | – |
| 12 | EDI_MSG_LOV | Procedure | 36 / 30 | EDI_MSG.EDI_MSG_LOVE_BUT.WHEN-BUTTON-PRESSED | ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, ID_NULL, RAISE FORM_TRIGGER_FAILURE | – | STR.DISPALERT |
| 13 | FOR_EDI_MSG | Procedure | 24 / 12 | FORM.WHEN-TIMER-EXPIRED | – | – | LIB_USR.MSG_FOR_USER.IS_MSG_FOR_USR |
| 14 | RETURN_MSG | Procedure | 14 / 10 | FORM.WHEN-TIMER-EXPIRED | CREATE_TIMER, DELETE_TIMER, FIND_TIMER, ID_NULL | – | – |
| 15 | TURN_MSG | Procedure | 16 / 12 | FORM.WHEN-TIMER-EXPIRED | CREATE_TIMER, DELETE_TIMER, FIND_TIMER, ID_NULL, SET_VIEW_PROPERTY, SYNCHRONIZE | – | – |
| 16 | WHEN_TIMER_EXPIRED_MSG | Procedure | 31 / 27 | FORM.WHEN-TIMER-EXPIRED | DELETE_TIMER, GET_APPLICATION_PROPERTY, GET_VIEW_PROPERTY, SET_VIEW_PROPERTY | – | – |
| 17 | CG$WHEN_NEW_FORM_INSTANCE | Procedure | 12 / 9 | FORM.KEY-CLRFRM, FORM.WHEN-NEW-FORM-INSTANCE | – | CGDV$POPULATE_DYNAMIC_LISTS | CGTE$OTHER_EXCEPTIONS |
| 18 | CGDV$POPULATE_DYNAMIC_LISTS | Procedure | 25 / 21 | PU CG$WHEN_NEW_FORM_INSTANCE | CREATE_GROUP_FROM_QUERY, DELETE_GROUP, POPULATE_GROUP, POPULATE_LIST | – | – |
| 19 | CGUI$GET_NEXT_CNTNR_IN_OUT_REQ | Procedure | 22 / 19 | CNTNRS_IN_OUT_REQUEST.PRE-INSERT | – | – | GNRL.GET_SEQUENCE_VALUE, SYS.DUAL |
| 20 | CGTE$CHECK_CONSTRAINT_VIO | Function | 35 / 27 | CNTNRS_IN_OUT_REQUEST.ON-ERROR | – | – | CGTE$STRIP_CONSTRAINT, CGTE$STRIP_FIRST_ERROR, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH |
| 21 | INS_CNTNRS_MOVMENTS | Procedure | 8 / 8 | CNTNRS_IN_OUT_REQUEST.PRE-UPDATE | – | – | SEA_SHPMT.CNTNR_MOVMENT |
| 22 | EXEC_FUNS | Procedure | 4 / 4 | PU EXECUTE_FUNCTION | – | – | – |
| 23 | CALL_REP_LOV | Procedure | 354 / 311 | CNTNRS_IN_OUT_REQUEST.REP_NBR.KEY-LISTVAL | – | CALL_GENERAL_LOV | – |
| 24 | CALL_PORTS_LOV | Procedure | 350 / 307 | CNTNRS_IN_OUT_REQUEST.PORT_CD.KEY-LISTVAL | – | CALL_GENERAL_LOV | – |
| 25 | CALL_GENERAL_LOV | Procedure | 350 / 306 | PU CALL_CNTNR_TYPE_LOV, PU CALL_PORTS_LOV, PU CALL_REP_LOV | ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, ERASE, GET_PARAMETER_LIST, ID_NULL, RAISE FORM_TRIGGER_FAILURE | – | STR.DISPALERT |
| 26 | CALL_CNTNR_TYPE_LOV | Procedure | 350 / 307 | CNTNRS_IN_OUT_REQUEST.CNTNER_TYPE_CD.KEY-LISTVAL | – | CALL_GENERAL_LOV | – |
| 27 | ADJ_FUNS | Procedure | 4 / 4 | FORM.KEY-F9, TOOLBAR.FUN_BUT.WHEN-MOUSE-DOWN | – | – | – |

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

### PU CHECK_TIMEOUT (Function, 25 lines)

```plsql
FUNCTION CHECK_TIMEOUT RETURN BOOLEAN IS
	HFILE	      TEXT_IO.FILE_TYPE;
	V_FILENAME  VARCHAR2(2000);
BEGIN
	BEGIN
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

### PU PRINT_REPORT (Procedure, 119 lines)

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
	where PORT_CD = :PARAMETER.P_CURR_PORT_CD -- NALSALEH CENTRALIZED PROJECT
	AND	sysobj_id = p_mid;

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

### PU CHECK_EDI_MSG_LOV (Function, 17 lines)

```plsql
FUNCTION CHECK_EDI_MSG_LOV RETURN BOOLEAN IS
	V_COUNT NUMBER;
BEGIN
		SELECT COUNT(*) INTO V_COUNT
		FROM SC_PORT_SETTING
		WHERE PORT_CD = :PARAMETER.P_CURR_PORT_CD -- NALSALEH CENTRALIZED PROJECT
		AND	SYSOBJ_ID = 30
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

### PU CHECK_EDI_MSG_TIMER (Function, 17 lines)

```plsql
FUNCTION CHECK_EDI_MSG_TIMER RETURN BOOLEAN IS
	V_COUNT NUMBER;
BEGIN
		SELECT COUNT(*) INTO V_COUNT
		FROM SC_PORT_SETTING
		WHERE PORT_CD = :PARAMETER.P_CURR_PORT_CD -- NALSALEH CENTRALIZED PROJECT
		AND	SYSOBJ_ID = 30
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

### PU FOR_EDI_MSG (Procedure, 24 lines)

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
    			 SELECT /*+  FIRST_ROWS(10) INDEX_SS (mh MSG_HDRS_IDX_005)  */   *
    			 FROM   MSG_HDRS mh
    			 WHERE  port_cd = :PARAMETER.P_CURR_PORT_CD -- NALSALEH CENTRALIZED PROJECT
    			 and (MSG_DIRECTION = 1 AND  MH.MSG_STAT =1)  OR  (MSG_DIRECTION = 1 AND  MH.MSG_STAT =2)
  				) MSG_DATA
  WHERE lib_usr.msg_for_user.is_msg_for_usr(MSG_DATA.MSG_ID,:parameter.p_user_id,:parameter.p_class_cd,:parameter.p_user_type) = 1;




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
    'WHERE  RV_DOMAIN = ''CNTNR_REQ_TYPE'' '||
    'ORDER BY  2');
  temp := populate_group(rg_id);
  populate_list('CNTNRS_IN_OUT_REQUEST.CNTNR_REQ_TYPE', rg_id);
  delete_group(rg_id);

  rg_id := create_group_from_query('CGDV$DLRG',
    'SELECT RV_MEANING, RV_LOW_VALUE '||
    'FROM   CG_REF_CODES '||
    'WHERE  RV_DOMAIN = ''IN_OUT_CNTNR_STAT'' '||
    'ORDER BY  2');
  temp := populate_group(rg_id);
  populate_list('CNTNRS_IN_OUT_REQUEST.REQ_STATUS', rg_id);
  delete_group(rg_id);

END;
```

### PU CGUI$GET_NEXT_CNTNR_IN_OUT_REQ (Procedure, 22 lines)

```plsql
/* CGUI$GET_NEXT_CNTNR_IN_OUT_REQ */
PROCEDURE CGUI$GET_NEXT_CNTNR_IN_OUT_REQ(
   P_NEXT_VALUE IN OUT NUMBER) IS  /* Next value from sequence */
/* Value in Item :%s.%s */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT  --CNTNR_IN_OUT_REQ_SEQ.NEXTVAL
      GNRL.GET_SEQUENCE_VALUE (:PARAMETER.P_CURR_PORT_CD,'CNTNR_IN_OUT_REQ_SEQ')

      FROM    SYS.DUAL;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_NEXT_VALUE;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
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
    Des$FORM_ERRORS.PUSH(''||CGTE$STRIP_FIRST_ERROR(P_SERVER_MSG), 'E', 'OFG', 0);
    RETURN( TRUE );
  END IF;

  /* Deal with Primary/Unique Key and Check Constraint violations */
  constraint_name := CGTE$STRIP_CONSTRAINT(P_SERVER_MSG);
  IF (P_SERVER_ERR = 1) THEN
    IF (constraint_name = 'COCUSTOMS_PK') THEN
      Des$FORM_ERRORS.PUSH(Des$FORM_ERRORS.MSGGETTEXT(6, 'Row exists already with same <p1>', 'رقم الجمرك,مسلسل الطلب' ), 'E', 'OFG', 6);
    ELSE
      Des$FORM_ERRORS.PUSH(P_SERVER_MSG, 'I', 'OFG', 0);
    END IF;
  ELSIF (P_SERVER_ERR = 2290) THEN
    Des$FORM_ERRORS.PUSH(P_SERVER_MSG, 'I', 'OFG', 0);
  END IF;
  RETURN( TRUE );
END;
```

### PU INS_CNTNRS_MOVMENTS (Procedure, 8 lines)

```plsql
PROCEDURE ins_cntnrs_movments IS
  p_message_code NUMBER;
  p_message_desc VARCHAR2(200);
BEGIN
  IF :cntnrs_in_out_request.req_status = 2 AND :cntnrs_in_out_request.cntnr_req_type = 2 THEN -- تمت الموافقة على طلب الاخراج
    sea_shpmt.cntnr_movment(:cntnrs_in_out_request.port_cd,:cntnrs_in_out_request.cntnr_mrk,:cntnrs_in_out_request.cntner_type_cd,3,9,p_message_code,p_message_desc);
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
	IF :CNTNRS_IN_OUT_REQUEST.PORT_CD IS NOT NULL THEN
	  P_WHR_STMNT			:= 'where port_cd = '||:CNTNRS_IN_OUT_REQUEST.PORT_CD||' ORDER BY rep_nbr';
	ELSE
	  P_WHR_STMNT			:= 'ORDER BY rep_nbr';
	END IF;
	P_WINDOW_TITLE		:= '';
	------------------------------------------
	-- TEXT ITEM
	-- add normal text columns that will be displayed in a form (up to 10 columns)
	-- the columns that will be displayed in a form that you type a parameter to it, if you leave the parameter name null then the column is hide.
	P_COL_1			:= 'REP_NBR';
	P_COL_2			:= 'rep_name'; -- SELECT STATEMENT "NOTE THAT ALIAS IS fl"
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
	P_COL_1_TITLE		:= 'رقم المفوض';
	P_COL_2_TITLE		:= 'اسم المفوض';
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
		:cntnrs_in_out_request.rep_nbr := P_GLOB_COL_1;
	END IF;
	-- etc .....
	IF P_GLOB_COL_2 IS NOT NULL THEN
		:dsp_rep_NAME := P_GLOB_COL_2;
	END IF;
END;
```

### PU CALL_PORTS_LOV (Procedure, 350 lines)

```plsql
PROCEDURE CALL_PORTS_LOV IS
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
		:cntnrs_in_out_request.PORT_CD := P_GLOB_COL_1;
	END IF;
	-- etc .....
	IF P_GLOB_COL_3 IS NOT NULL THEN
		:dsp_PORT_NAME := P_GLOB_COL_3;
	END IF;
END;
```

### PU CALL_GENERAL_LOV (Procedure, 350 lines)

```plsql
PROCEDURE CALL_GENERAL_LOV(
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

### PU CALL_CNTNR_TYPE_LOV (Procedure, 350 lines)

```plsql
PROCEDURE call_cntnr_type_lov IS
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
	P_TAB_NAME			:= 'CNTNR_TYPES';
	P_WHR_STMNT			:= 'ORDER BY CNTNR_TYPE_CD';
	P_WINDOW_TITLE		:= '';
	------------------------------------------
	-- TEXT ITEM
	-- add normal text columns that will be displayed in a form (up to 10 columns)
	-- the columns that will be displayed in a form that you type a parameter to it, if you leave the parameter name null then the column is hide.
	P_COL_1			:= 'CNTNR_TYPE_CD';
	P_COL_2			:= 'CNTNR_TYPE'; -- SELECT STATEMENT "NOTE THAT ALIAS IS fl"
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
	P_COL_1_TITLE		:= 'رمز نوع الحاوية';
	P_COL_2_TITLE		:= 'نوع الحاوية';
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
		:cntnrs_in_out_request.CNTNER_TYPE_CD := P_GLOB_COL_1;
	END IF;
	-- etc .....
	IF P_GLOB_COL_2 IS NOT NULL THEN
		:dsp_CNTNR_TYPE_NAME := P_GLOB_COL_2;
	END IF;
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
| CIC_LIB_CNTRL | CIC_LIB_CNTRL | File |

### 10.2 Package-qualified calls found in the code (library or database — classification in 10.3)

| Call | Count of callers | Callers |
|---|---|---|
| ADJ_PRN.ADJ_REPORT_PRINTER | 2 | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| CG$CHK_PACKAGE_FAILURE | 1 | CNTNRS_IN_OUT_REQUEST.KEY-DUPREC |
| CGHP$CALL_MS_HELP | 2 | CNTNRS_IN_OUT_REQUEST.KEY-HELP, FORM.KEY-HELP |
| CGHP$PRE_FORM | 1 | FORM.PRE-FORM |
| CGTE$OTHER_EXCEPTIONS | 7 | CNTNRS_IN_OUT_REQUEST.KEY-DUPREC, CNTNRS_IN_OUT_REQUEST.KEY-HELP, CNTNRS_IN_OUT_REQUEST.PRE-INSERT, FORM.KEY-CLRFRM, FORM.KEY-HELP, FORM.WHEN-NEW-FORM-INSTANCE, PU CG$WHEN_NEW_FORM_INSTANCE |
| CGTE$POP_ERROR_STACK | 1 | CNTNRS_IN_OUT_REQUEST.ON-ERROR |
| CGTE$STRIP_CONSTRAINT | 2 | CNTNRS_IN_OUT_REQUEST.ON-ERROR, PU CGTE$CHECK_CONSTRAINT_VIO |
| CGTE$STRIP_FIRST_ERROR | 1 | PU CGTE$CHECK_CONSTRAINT_VIO |
| DES$FORM_ERRORS.MSGGETTEXT | 5 | CNTNRS_IN_OUT_REQUEST.KEY-HELP, CNTNRS_IN_OUT_REQUEST.ON-ERROR, CNTNRS_IN_OUT_REQUEST.PRE-INSERT, FORM.KEY-HELP, PU CGTE$CHECK_CONSTRAINT_VIO |
| DES$FORM_ERRORS.PUSH | 5 | CNTNRS_IN_OUT_REQUEST.KEY-HELP, CNTNRS_IN_OUT_REQUEST.ON-ERROR, CNTNRS_IN_OUT_REQUEST.PRE-INSERT, FORM.KEY-HELP, PU CGTE$CHECK_CONSTRAINT_VIO |
| DES$FORM_ERRORS.RAISE_FAILURE | 2 | CNTNRS_IN_OUT_REQUEST.ON-ERROR, CNTNRS_IN_OUT_REQUEST.PRE-INSERT |
| ERR_DB.GET_LAST_ERROR | 1 | FORM.ON-ERROR |
| GNRL.GET_CUSTOMS_SETTING | 1 | FORM.WHEN-NEW-FORM-INSTANCE |
| GNRL.GET_SEQUENCE_VALUE | 1 | PU CGUI$GET_NEXT_CNTNR_IN_OUT_REQ |
| HIJDATE.CUR_HIJ_DATE | 7 | FORM.KEY-DUPREC, FORM.KEY-EDIT, FORM.KEY-F5, FORM.WHEN-WINDOW-ACTIVATED, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED, TOOLBAR.RE_ENTER_QUERY.WHEN-BUTTON-PRESSED, TOOLBAR.SAVE.WHEN-BUTTON-PRESSED |
| HIJDATE.VALID_HIJ_DATE | 1 | TITLE.SYSTEM_DATE.WHEN-VALIDATE-ITEM |
| INTRFACE.DISP_CALENDAR | 1 | CNTNRS_IN_OUT_REQUEST.REQ_DATE.KEY-LISTVAL |
| INTRFACE.DISP_DATE_CON | 1 | CNTNRS_IN_OUT_REQUEST.REQ_DATE.KEY-F4 |
| KEY_CONTROL.FOUND_KEY | 3 | FORM.KEY-EXIT, FORM.PRE-FORM, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED |
| LIB_USR.MSG_FOR_USER.IS_MSG_FOR_USR | 1 | PU FOR_EDI_MSG |
| REP.RUN_PRODUCT | 2 | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| SEA_SHPMT.CNTNR_MOVMENT | 1 | PU INS_CNTNRS_MOVMENTS |
| SEC_DLL.ISWNDCAPTIONDISPLAYED | 1 | FORM.WHEN-NEW-FORM-INSTANCE |
| SEC_DLL.TOGGLEWNDCAPTION | 1 | PU TOGGEL_WND |
| STR.DISPALERT | 8 | FORM.KEY-DELREC, FORM.WHEN-NEW-FORM-INSTANCE, PU CALL_GENERAL_LOV, PU EDI_MSG_LOV, PU EXECUTE_FUNCTION, PU PRINT_REPORT, TOOLBAR.EXIT.WHEN-BUTTON-PRESSED, TOOLBAR.HELP.WHEN-BUTTON-PRESSED |
| SYS.DBMS_APPLICATION_INFO.SET_MODULE | 1 | FORM.WHEN-NEW-FORM-INSTANCE |
| SYS.DUAL | 1 | PU CGUI$GET_NEXT_CNTNR_IN_OUT_REQ |
| TMPLT.ENB_DIS_FUN_BUT | 4 | FORM.KEY-EXIT, FORM.WHEN-NEW-FORM-INSTANCE, FORM.WHEN-WINDOW-ACTIVATED, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED |
| TMPLT.FUN_ITEMS | 2 | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| TMPLT.KEYB_UP_DOWN | 3 | FORM.KEY-F9, TOOLBAR.KEY-DOWN, TOOLBAR.KEY-UP |
| TMPLT.LOAD_FUNCTIONS | 1 | FORM.WHEN-NEW-FORM-INSTANCE |
| TMPLT.MOUSE_DOWN | 1 | FORM.WHEN-MOUSE-DOWN |
| TMPLT.MOUSE_ENTER | 50 | LSIDE.FN1.WHEN-MOUSE-ENTER, LSIDE.FN10.WHEN-MOUSE-ENTER, LSIDE.FN11.WHEN-MOUSE-ENTER, LSIDE.FN12.WHEN-MOUSE-ENTER, LSIDE.FN13.WHEN-MOUSE-ENTER, LSIDE.FN14.WHEN-MOUSE-ENTER, LSIDE.FN15.WHEN-MOUSE-ENTER, LSIDE.FN16.WHEN-MOUSE-ENTER … (+42) |
| TMPLT.MOUSE_LEAVE | 50 | LSIDE.FN1.WHEN-MOUSE-LEAVE, LSIDE.FN10.WHEN-MOUSE-LEAVE, LSIDE.FN11.WHEN-MOUSE-LEAVE, LSIDE.FN12.WHEN-MOUSE-LEAVE, LSIDE.FN13.WHEN-MOUSE-LEAVE, LSIDE.FN14.WHEN-MOUSE-LEAVE, LSIDE.FN15.WHEN-MOUSE-LEAVE, LSIDE.FN16.WHEN-MOUSE-LEAVE … (+42) |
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
| PU CALL_GENERAL_LOV | CALL_FORM | `'GENERAL_LOV.fmx', no_hide, no_replace, no_query_only, pl_id` | P_WINDOW_TITLE TEXT_PARAMETER = P_WINDOW_TITLE; P_TAB_NAME TEXT_PARAMETER = P_TAB_NAME; P_COL_1 TEXT_PARAMETER = P_COL_1; P_COL_2 TEXT_PARAMETER = P_COL_2; P_COL_3 TEXT_PARAMETER = P_COL_3; P_COL_4 TEXT_PARAMETER = P_COL_4; P_COL_5 TEXT_PARAMETER = P_COL_5; P_COL_6 TEXT_PARAMETER = P_COL_6; P_COL_7 TEXT_PARAMETER = P_COL_7; P_COL_8 TEXT_PARAMETER = P_COL_8; P_COL_9 TEXT_PARAMETER = P_COL_9; P_COL_10 TEXT_PARAMETER = P_COL_10; P_COL_CHK_1 TEXT_PARAMETER = P_COL_CHK_1; P_COL_CHK_2 TEXT_PARAMETER = P_COL_CHK_2; P_COL_CHK_3 TEXT_PARAMETER = P_COL_CHK_3; P_COL_CHK_4 TEXT_PARAMETER = P_COL_CHK_4; P_COL_CHK_5 TEXT_PARAMETER = P_COL_CHK_5; P_COL_LST_1 TEXT_PARAMETER = P_COL_LST_1; P_COL_LST_2 TEXT_PARAMETER = P_COL_LST_2; P_COL_LST_3 TEXT_PARAMETER = P_COL_LST_3; P_COL_LST_4 TEXT_PARAMETER = P_COL_LST_4; P_COL_LST_5 TEXT_PARAMETER = P_COL_LST_5; P_COL_HIDE_1 TEXT_PARAMETER = P_COL_HIDE_1; P_COL_HIDE_2 TEXT_PARAMETER = P_COL_HIDE_2; P_COL_HIDE_3 TEXT_PARAMETER = P_COL_HIDE_3; P_COL_HIDE_4 TEXT_PARAMETER = P_COL_HIDE_4; P_COL_HIDE_5 TEXT_PARAMETER = P_COL_HIDE_5; P_COL_HIDE_6 TEXT_PARAMETER = P_COL_HIDE_6; P_COL_HIDE_7 TEXT_PARAMETER = P_COL_HIDE_7; P_COL_HIDE_8 TEXT_PARAMETER = P_COL_HIDE_8; P_COL_HIDE_9 TEXT_PARAMETER = P_COL_HIDE_9; P_COL_HIDE_10 TEXT_PARAMETER = P_COL_HIDE_10; P_WHR_STMNT TEXT_PARAMETER = P_WHR_STMNT; P_COL_1_TITLE TEXT_PARAMETER = P_COL_1_TITLE; P_COL_2_TITLE TEXT_PARAMETER = P_COL_2_TITLE; P_COL_3_TITLE TEXT_PARAMETER = P_COL_3_TITLE; P_COL_4_TITLE TEXT_PARAMETER = P_COL_4_TITLE; P_COL_5_TITLE TEXT_PARAMETER = P_COL_5_TITLE; P_COL_6_TITLE TEXT_PARAMETER = P_COL_6_TITLE; P_COL_7_TITLE TEXT_PARAMETER = P_COL_7_TITLE; P_COL_8_TITLE TEXT_PARAMETER = P_COL_8_TITLE; P_COL_9_TITLE TEXT_PARAMETER = P_COL_9_TITLE; P_COL_10_TITLE TEXT_PARAMETER = P_COL_10_TITLE; P_COL_CHK_1_TITLE TEXT_PARAMETER = P_COL_CHK_1_TITLE; P_COL_CHK_2_TITLE TEXT_PARAMETER = P_COL_CHK_2_TITLE; P_COL_CHK_3_TITLE TEXT_PARAMETER = P_COL_CHK_3_TITLE; P_COL_CHK_4_TITLE TEXT_PARAMETER = P_COL_CHK_4_TITLE; P_COL_CHK_5_TITLE TEXT_PARAMETER = P_COL_CHK_5_TITLE; P_COL_LST_1_TITLE TEXT_PARAMETER = P_COL_LST_1_TITLE; P_COL_LST_2_TITLE TEXT_PARAMETER = P_COL_LST_2_TITLE; P_COL_LST_3_TITLE TEXT_PARAMETER = P_COL_LST_3_TITLE; P_COL_LST_4_TITLE TEXT_PARAMETER = P_COL_LST_4_TITLE; P_COL_LST_5_TITLE TEXT_PARAMETER = P_COL_LST_5_TITLE; P_COL_1_WIDTH TEXT_PARAMETER = TO_CHAR(P_COL_1_WIDTH); P_COL_2_WIDTH TEXT_PARAMETER = TO_CHAR(P_COL_2_WIDTH); P_COL_3_WIDTH TEXT_PARAMETER = TO_CHAR(P_COL_3_WIDTH); P_COL_4_WIDTH TEXT_PARAMETER = TO_CHAR(P_COL_4_WIDTH); P_COL_5_WIDTH TEXT_PARAMETER = TO_CHAR(P_COL_5_WIDTH); P_COL_6_WIDTH TEXT_PARAMETER = TO_CHAR(P_COL_6_WIDTH); P_COL_7_WIDTH TEXT_PARAMETER = TO_CHAR(P_COL_7_WIDTH); P_COL_8_WIDTH TEXT_PARAMETER = TO_CHAR(P_COL_8_WIDTH); P_COL_9_WIDTH TEXT_PARAMETER = TO_CHAR(P_COL_9_WIDTH); P_COL_10_WIDTH TEXT_PARAMETER = TO_CHAR(P_COL_10_WIDTH); P_COL_LST_1_WIDTH TEXT_PARAMETER = TO_CHAR(P_COL_LST_1_WIDTH); P_COL_LST_2_WIDTH TEXT_PARAMETER = TO_CHAR(P_COL_LST_2_WIDTH); P_COL_LST_3_WIDTH TEXT_PARAMETER = TO_CHAR(P_COL_LST_3_WIDTH); P_COL_LST_4_WIDTH TEXT_PARAMETER = TO_CHAR(P_COL_LST_4_WIDTH); P_COL_LST_5_WIDTH TEXT_PARAMETER = TO_CHAR(P_COL_LST_5_WIDTH); P_DP_COL_1 TEXT_PARAMETER = P_DP_COL_1; P_DP_COL_2 TEXT_PARAMETER = P_DP_COL_2; P_DP_COL_3 TEXT_PARAMETER = P_DP_COL_3; P_DP_COL_4 TEXT_PARAMETER = P_DP_COL_4; P_DP_COL_5 TEXT_PARAMETER = P_DP_COL_5; P_DP_COL_6 TEXT_PARAMETER = P_DP_COL_6; P_DP_COL_7 TEXT_PARAMETER = P_DP_COL_7; P_DP_COL_8 TEXT_PARAMETER = P_DP_COL_8; P_DP_COL_9 TEXT_PARAMETER = P_DP_COL_9; P_DP_COL_10 TEXT_PARAMETER = P_DP_COL_10 |

### 10.5 Database tables / views referenced in SQL (12)

Extracted from active (non-comment) code. Record-group queries are listed in section 7.

| Object | DML used | Referenced in |
|---|---|---|
| CNTNR_TYPES | SELECT | CNTNRS_IN_OUT_REQUEST.POST-QUERY |
| REPS | SELECT | CNTNRS_IN_OUT_REQUEST.POST-QUERY |
| SC_GROUP_ROLES | SELECT | PU CHECK_EDI_ROLE_ID, PU KEY_CONTROL |
| SC_PORT_SETTING | SELECT | PU CHECK_EDI_MSG_LOV, PU CHECK_EDI_MSG_TIMER, PU CHECK_TIMEOUT, PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| SC_SYSOBJ_ROLE_PRIVS | SELECT | PU KEY_CONTROL |
| SC_SYSTEM_OBJECTS | SELECT | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| SC_SYS_OBJ_VER | SELECT | FORM.WHEN-NEW-FORM-INSTANCE |
| SC_USER_EXCLUDED_ROLES | SELECT | PU CHECK_EDI_ROLE_ID, PU KEY_CONTROL |
| SC_USER_GROUPS | SELECT | PU CHECK_EDI_ROLE_ID, PU KEY_CONTROL |
| SC_USER_ROLES | SELECT | PU CHECK_EDI_ROLE_ID, PU KEY_CONTROL |
| SD_PORTS | SELECT | CNTNRS_IN_OUT_REQUEST.POST-QUERY |
| SYS.DUAL | SELECT | PU CGUI$GET_NEXT_CNTNR_IN_OUT_REQ |


## 11. Alerts

| Alert | Style | Title | Message | Buttons | Where used (by literal name) | Source |
|---|---|---|---|---|---|---|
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
| P_CURR_PORT_CD | Number | 30 | – | FORM.WHEN-NEW-FORM-INSTANCE, PU CALL_PORTS_LOV, PU CGUI$GET_NEXT_CNTNR_IN_OUT_REQ, PU CHECK_EDI_MSG_LOV, PU CHECK_EDI_MSG_TIMER, PU CHECK_TIMEOUT, PU EXECUTE_FUNCTION, PU FOR_EDI_MSG, PU KEY_CONTROL, PU PRINT_REPORT |
| P_MODULE_ID | Number | 1143 | – | FORM.WHEN-NEW-FORM-INSTANCE, PU KEY_CONTROL |
| P_MODULE_NAME | default (CHAR) / OLB | إسم الشاشة | – | FORM.KEY-DUPREC, FORM.KEY-EDIT, FORM.KEY-F5, FORM.WHEN-NEW-FORM-INSTANCE, FORM.WHEN-WINDOW-ACTIVATED, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED, TOOLBAR.RE_ENTER_QUERY.WHEN-BUTTON-PRESSED, TOOLBAR.SAVE.WHEN-BUTTON-PRESSED |
| P_APPLICATION_NAME | default (CHAR) / OLB | إسم النظام | – | – |
| P_USER_ID | default (CHAR) / OLB | SYSADMIN | – | FORM.WHEN-NEW-FORM-INSTANCE, PU EDI_MSG_LOV, PU EXECUTE_FUNCTION, PU FOR_EDI_MSG, PU KEY_CONTROL, PU PRINT_REPORT |
| P_WS_ID | default (CHAR) / OLB | NO_TRM_DEF | – | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| P_USER_NAME | default (CHAR) / OLB | اسم المستخدم | – | FORM.KEY-DUPREC, FORM.KEY-EDIT, FORM.KEY-F5, FORM.WHEN-WINDOW-ACTIVATED, PU EDI_MSG_LOV, PU EXECUTE_FUNCTION, PU PRINT_REPORT, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED, TOOLBAR.RE_ENTER_QUERY.WHEN-BUTTON-PRESSED, TOOLBAR.SAVE.WHEN-BUTTON-PRESSED |
| CG$STARTUP_MODE | default (CHAR) / OLB | NORMAL | – | – |

### 12.1 :GLOBAL variables (47)

| Global | Read in | Written in |
|---|---|---|
| CG$HP_HFILE | CNTNRS_IN_OUT_REQUEST.KEY-HELP, FORM.KEY-HELP | CNTNRS_IN_OUT_REQUEST.KEY-HELP, FORM.KEY-HELP |
| CG$HP_HPATH | CNTNRS_IN_OUT_REQUEST.KEY-HELP, FORM.KEY-HELP | FORM.PRE-FORM |
| CG$TEMP_0 | CNTNRS_IN_OUT_REQUEST.KEY-DUPREC | CNTNRS_IN_OUT_REQUEST.KEY-DUPREC |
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
| CURRENT_VER | FORM.WHEN-NEW-FORM-INSTANCE, FORM.WHEN-WINDOW-ACTIVATED | FORM.PRE-FORM, FORM.WHEN-WINDOW-ACTIVATED |
| CURRENT_VERSION | TOOLBAR.HELP.WHEN-BUTTON-PRESSED | – |
| EXIT | FORM.KEY-EXIT, TOOLBAR.EXIT.WHEN-BUTTON-PRESSED | FORM.PRE-FORM, FORM.WHEN-NEW-FORM-INSTANCE |
| G_TIME_OUT | – | FORM.WHEN-NEW-FORM-INSTANCE, FORM.WHEN-TIMER-EXPIRED |
| ITEM_NAME | – | FORM.WHEN-NEW-FORM-INSTANCE |
| SYSTEM_OBJ | PU EXECUTE_FUNCTION, PU PRINT_REPORT | PU EXECUTE_FUNCTION (DEFAULT_VALUE), PU PRINT_REPORT (DEFAULT_VALUE) |
| TIMER | – | FORM.WHEN-NEW-FORM-INSTANCE, PU WHEN_TIMER_EXPIRED_MSG |
| V_DELETE | PU KEY_CONTROL | PU KEY_CONTROL |
| V_INSERT | PU KEY_CONTROL | PU KEY_CONTROL |
| V_UPDATE | PU KEY_CONTROL | PU KEY_CONTROL |

### 12.2 :SYSTEM variables (10)

| Variable | Used in |
|---|---|
| CURRENT_FORM | FORM.KEY-EDIT, FORM.KEY-EXIT, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED |
| CURSOR_BLOCK | CNTNRS_IN_OUT_REQUEST.CNTNER_TYPE_CD.KEY-LISTVAL, CNTNRS_IN_OUT_REQUEST.CNTNR_IN_OUT_REQ_ISN.KEY-LISTVAL, CNTNRS_IN_OUT_REQUEST.CNTNR_MRK.KEY-LISTVAL, CNTNRS_IN_OUT_REQUEST.CNTNR_REQ_TYPE.KEY-LISTVAL, CNTNRS_IN_OUT_REQUEST.DSP_CNTNR_TYPE_NAME.KEY-LISTVAL, CNTNRS_IN_OUT_REQUEST.DSP_PORT_NAME.KEY-LISTVAL … (+6) |
| CURSOR_ITEM | CNTNRS_IN_OUT_REQUEST.CNTNER_TYPE_CD.KEY-LISTVAL, CNTNRS_IN_OUT_REQUEST.CNTNR_IN_OUT_REQ_ISN.KEY-LISTVAL, CNTNRS_IN_OUT_REQUEST.CNTNR_MRK.KEY-LISTVAL, CNTNRS_IN_OUT_REQUEST.CNTNR_REQ_TYPE.KEY-LISTVAL, CNTNRS_IN_OUT_REQUEST.DSP_CNTNR_TYPE_NAME.KEY-LISTVAL, CNTNRS_IN_OUT_REQUEST.DSP_PORT_NAME.KEY-LISTVAL … (+7) |
| CURSOR_RECORD | CNTNRS_IN_OUT_REQUEST.CNTNER_TYPE_CD.KEY-LISTVAL, CNTNRS_IN_OUT_REQUEST.CNTNR_IN_OUT_REQ_ISN.KEY-LISTVAL, CNTNRS_IN_OUT_REQUEST.CNTNR_MRK.KEY-LISTVAL, CNTNRS_IN_OUT_REQUEST.CNTNR_REQ_TYPE.KEY-LISTVAL, CNTNRS_IN_OUT_REQUEST.DSP_CNTNR_TYPE_NAME.KEY-LISTVAL, CNTNRS_IN_OUT_REQUEST.DSP_PORT_NAME.KEY-LISTVAL … (+6) |
| CURSOR_VALUE | TITLE.SYSTEM_DATE.WHEN-VALIDATE-ITEM |
| FORM_STATUS | FORM.KEY-CLRFRM, FORM.KEY-DELREC, FORM.KEY-EXIT, TOOLBAR.SAVE.WHEN-BUTTON-PRESSED |
| LAST_RECORD | FORM.KEY-DOWN |
| MODE | CNTNRS_IN_OUT_REQUEST.CNTNER_TYPE_CD.KEY-LISTVAL, CNTNRS_IN_OUT_REQUEST.CNTNR_IN_OUT_REQ_ISN.KEY-LISTVAL, CNTNRS_IN_OUT_REQUEST.CNTNR_MRK.KEY-LISTVAL, CNTNRS_IN_OUT_REQUEST.CNTNR_REQ_TYPE.KEY-LISTVAL, CNTNRS_IN_OUT_REQUEST.DSP_CNTNR_TYPE_NAME.KEY-LISTVAL, CNTNRS_IN_OUT_REQUEST.DSP_PORT_NAME.KEY-LISTVAL … (+9) |
| RECORD_STATUS | FORM.KEY-EXIT |
| TRIGGER_ITEM | TITLE.SYSTEM_DATE.WHEN-VALIDATE-ITEM |


## 13. Menu & Security

### 13.1 Menu and functions

| Property | Value |
|---|---|
| Menu module | `CIC_MENU` (not in the repository) |
| Callers | none of the forms in `forms/` calls SPSS3142; no caller parameter (P_MODULE_ID test value 1143) |
| Functions (TMPLT / EXEC_FUNS) | none – `EXEC_FUNS` and `ADJ_FUNS` are `NULL` |
| Security | no role check in the form; ON-ERROR shows the FRM-40508/9/10 privilege texts for ORA-01031 – rights come from the f345 privileges / Page Functions |
| Sibling form | `SPSS3141` = the entry requests (type 1) on the same table; converted 2026-12-02, its LOVs / Text Messages are reused |

## 14. Risk Assessment

| # | Risk | Location | Level | Reason | Proposed APEX approach |
|---|---|---|---|---|---|
| 1 | The port list holds only the user's port (`port_cd = P_CURR_PORT_CD`, type 1, status 1), but the shared LOV `LOV_SD_PORTS` lists every active port | PU CALL_PORTS_LOV | Medium | the restriction lives in the LOV call | default `P_CURR_PORT_CD` + validation `PORT_CD VALIDATION` on a new request (spec D1) |
| 2 | Container type list: Forms lists every `CNTNR_TYPES` row, the shared `LOV_CNTNR_TYPES` (SPSS2120) only `TYPE_STATUS = 1` | PU CALL_CNTNR_TYPE_LOV | Low | reuse instead of a second LOV | reuse, spec D2 |
| 3 | PRE-UPDATE / the movement use the record values; a status change on an approved / rejected request is blocked only by PRE-RECORD | PRE-RECORD, PRE-UPDATE | Low | Forms block property | Read Only condition + refusal in `PRE_UPDATE` from the stored row |
| 4 | `SEA_SHPMT.CNTNR_MOVMENT` OUT code / text are ignored | PU INS_CNTNRS_MOVMENTS | Low | preserve behaviour | kept, `-- SUGGESTION:` comment |
| 5 | Request type is enterable on a new record and defaults to **1 (entry)**, but the block shows only type 2 | CNTNR_REQ_TYPE | Medium | a request saved with the default is an entry request: it disappears from the form and gets no exit movement | default 2 and locked, `PRE_INSERT` forces 2 (user decision 2026-12-02, spec D3) |
| 6 | The block shows only the user's port (`PORT_CD = P_CURR_PORT_CD`) | block WHERE | Low | centralised version | search page and key check filter on `P_CURR_PORT_CD` |
| 7 | `LOV_REPS` (from SPSS3141) named the page item `P3141_PORT_CD` | shared LOV | Medium | empty on page 3142 → every port's representatives | LOV bound to `P_CURR_PORT_CD`, SPSS3141 regenerated (spec D5) |

## 15. Open Questions / Missing Sources

| # | Open question / missing source | Status (2026-12-02) | Why it matters | Needed from |
|---|---|---|---|---|
| 1 | Screen title (the module has no title; "طلبات إخراج الحاويات من الجمرك" from the block WHERE clause / list values) | Assumption – the f345 module title (SC_SYSOBJ) replaces it at run time | page title | business owner |
| 2 | D1 – D5 of the page spec (own port only, active container types, request type locked to 2 (decided 2026-12-02), refusal texts, LOV_REPS by P_CURR_PORT_CD) | Pending business confirmation | behaviour differences | business owner |
| 3 | DB packages `GNRL` (GET_SEQUENCE_VALUE), `SEA_SHPMT` (CNTNR_MOVMENT) | MISSING SOURCE – called unchanged; grants needed for LIB_APX_USR | compile | DBA |
| 4 | Menu link of SPSS3142 in the navigation | Open | entry point | menu owner |
