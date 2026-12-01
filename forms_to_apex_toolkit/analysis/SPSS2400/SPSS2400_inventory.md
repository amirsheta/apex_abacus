# SPSS2400 – Inventory & Migration Risk Assessment

- **Form:** SPSS2400 (title `SPSS2400_IN_PORTS`, window «Vssl Bls»): penalty reports of an incoming sea BL (excess / full shortage / partial shortage). The BL header `VSSL_BLS` (table `VSSL_BLS`, chosen by port + manifest number + BL sequence or the LOV forms `LOV_VSSL_MFSTS` / `LOV_VSSL_BLS`) and its action report `SEA_BL_ACTN_RPTS` (table `SEA_BL_ACTN_RPTS`, single record, insert / update / delete, linked through `SEA_BL_ACTNS` action 10 / 11). The side menu (`EXEC_FUNS`) sets the penalty status of the BL (APPLY_EXCESS, APPLY_FULL_SHORT, APPLY_PART_SHORT, CANCEL_PNLTY) and moves the report through its states (CD5_ACCEPT_RPT, CD10_CANCEL_ACCEPT, CD15_PAYMT, CD20_CANCEL_PAYMT); OPEN_ITEMS_FRM / PRNT_PNLTY_RPT open a module / report of the function.
- **Source:** `forms/SPSS/SPSS2400_fmb.xml` (frmf2xml output, 323 KB); LOV forms `forms/COMMON/lov_forms/LOV_VSSL_MFSTS_fmb.xml`, `LOV_VSSL_BLS_fmb.xml`, `LOV_COLL_DURTNS_fmb.xml`
- **Target:** Oracle APEX 21.2 on Oracle Database 12.1.0.2, application **203530** (SPSS, built from f345), CLAUDE.md §4b, §4c

## 1. Summary

**Complexity: MEDIUM** · **business logic: MEDIUM** (status machine of the BL penalty and of its report, activity log, MFST_FRAMES counters) · **Effort ESTIMATE: 2–3 developer-days** (converted 2026-12-01, not compiled / imported)

### 1.1 Counts

| Object | Count | Notes |
|---|---|---|
| Blocks | 6 | 2 base-table: `VSSL_BLS` (header, Update / Delete Allowed = false), `SEA_BL_ACTN_RPTS` (1 record, i/u/d); OLB frame TITLE, EDI_MSG, LSIDE, TOOLBAR |
| Items | 116 | VSSL_BLS 20, SEA_BL_ACTN_RPTS 17, frame 79 |
| Triggers | 266 (101 with code) | Form 27 · Block 22 · Item 217; most are OLB frame / Designer KEY-LISTVAL guards |
| Trigger PL/SQL lines | 2,767 total / 2,031 active | business ≈ 330 active lines |
| Program units | 38 | 1,615 total / 1,204 active; business: `EXEC_FUNS` (≈ 200 lines), `ADJ_FUNS`, `UPDT_CNTNR_STA_CD`, `CLR_BLK`, `CALL_MFST_LOV`, `CALL_BLS_LOV`, `CALL_BANK_LOV`, `ENABLE_PAYMENT_FIELDS`, `ENABLE_NON_PAYMENT_FIELDS`; Designer look-ups `CGFK$*` |
| Relations | 0 | SEA_BL_ACTN_RPTS is queried by its PRE-QUERY (key read from SEA_BL_ACTNS ACTN_CD 10 / 11 of the BL) |
| LOVs / record groups | 2 / 2 | Designer CGFK LOVs, never shown (the KEY-LISTVAL triggers override LIST_VALUES); the LOV forms are called instead |
| Canvases / Windows | 5 / 1 | CG$PAGE_1 (both blocks) + OLB frame canvases |
| Module parameters | 26 | frame parameters + caller parameters P_MFST_PORT_CD, P_MFST_TYPE, P_MFST_NBR, P_MFST_DT, P_BL_SEQ |
| Alerts / visual attributes | 9 / 51 | OLB alerts |
| Attached libraries | 17 | CIC_LIB (STR, HIJDATE, INTRFACE, ACTIVITY), CIC_AMSG, TMPLT, NIB … |

### 1.2 Complexity rubric

| Metric | Value | Category |
|---|---|---|
| Data blocks | 2 base-table | Simple |
| Triggers | 101 with code | Medium |
| Lines of PL/SQL | ≈ 330 business lines | Medium |
| Master–detail | 1 level, no relation (PRE-QUERY key look-up) | Medium |
| Called forms / libraries | 3 LOV forms + function modules | Medium |
| Special features | DML in POST-INSERT / PRE-DELETE / EXEC_FUNS, activity log, Hijri dates, payment mode (:GLOBAL.PAYMENT_UPDATE) | Medium |

## 2. Module header

| Property | Value |
|---|---|
| Form name | SPSS2400 |
| Title | SPSS2400_IN_PORTS |
| First navigation block | VSSL_BLS |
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
  SPSS2400

MODIFIED
  APPDEV248       16/06/26  11:51 created by Form Generator for
                                  Form Builder Version 6.0.3.11.0

Repository APPLICATION SYSTEM
  SEA&DRY_SHPMT Version 1

PURPOSE
  To support Functions: SPSS2400

MODULE DESCRIPTION
MAINTAIN SHORTAGE AND EXCESS JOURNALS


MODULE NOTES
Developed by Application Design Transformer from Function SPSS2400
Candidate Module because it is an elementary Function
.
Identified as a screen because not overnight and not retrieval only
.


BUSINESS FUNCTIONS IMPLEMENTED
  SPSS2400
  Maintain Shortage and
  Excess Journals
  SPSS2400

TABLE USAGES
  BASE   VSSL_BLS                      SEL INS
  BASE   SEA_BL_ACTN_RPTS              SEL INS UPD DEL

REFERENTIAL INTEGRITY RULES
Block SEA_BL_ACTN_RPTS
  Deletion of SEA_BL_ACTN_RPTS prevented if SEA_BL_ACTNS records exist
  Foreign key(s): SBA_SBAR_FK

WARNINGS - 16/06/26  11:51
  01280: display length = 6, item length = 4;
  01001: No PL/SQL block text for button item
         VSSL_BLS.MFST_LOV_BUT; Button has no functionality.
  01474: Combo-box list style invalid
  01001: No PL/SQL block text for button item  VSSL_BLS.BL_LOV_BUT;
         Button has no functionality.
  01280: display length = 6, item length = 5;
  01280: display length = 6, item length = 5;
  01474: Combo-box list style invalid
  01474: Combo-box list style invalid
  01474: Combo-box list style invalid
  01474: Combo-box list style invalid
  01362: Popup list has too many values; 6 valid values (maximum is
         5)
  01362: Popup list has too many values; 10 valid values (maximum
         is 5)
  01474: Combo-box list style invalid
  01362: Popup list has too many values; 7 valid values (maximum is
         5)
  01157: Foreign key item(s) in VSSL_BLS not enterable; those in
         lookup not a unique key  (AGNT_ARBC_NAME - Agnt Arbc Name)
  01139: No validation generated on partially specified foreign key
         VSSL_BLS.VB_SELF_FK
  01139: No validation generated on partially specified foreign key
         VSSL_BLS.VB_SD_FK
  01139: No validation generated on partially specified foreign key
         VSSL_BLS.VB_OBYR_FK
  01139: No validation generated on partially specified foreign key
         VSSL_BLS.VB_MPC_FK
  01139: No validation generated on partially specified foreign key
         VSSL_BLS.VB_DCLTN_FK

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
| VSSL_BLS | VSSL_BLS | same as query source (default) | base-table | default/OLB | 4 | – | – | default/OLB | false | false | default/OLB | CG$PAGE_1 | cic_olb.olb:CGSO$BLOCK |
| SEA_BL_ACTN_RPTS | SEA_BL_ACTN_RPTS | same as query source (default) | base-table | default/OLB | 4 | – | – | default/OLB | default/OLB | default/OLB | default/OLB | CG$PAGE_1 | cic_olb.olb:CGSO$BLOCK |

Block `VSSL_BLS` comment (decoded):

```text
*******************************************************************

BLOCK NAME
  VSSL_BLS

TABLE COMMENT


TABLE USAGE COMMENT
  Autogenerated by App Des Transformer.

TABLE USAGES
  BASE   VSSL_BLS                      SEL INS
  ...    PORT_CD                       SEL INS
  ...    MFST_NBR                      SEL INS
  ...    MFST_DT                       SEL
  ...    MFST_TYPE                     SEL
  ...    BL_SEQ                        SEL INS
  ...    BL_NBR                        SEL
  ...    BL_SHPMT_GNRL_DESC            SEL
  ...    SHPG_AGNT_NBR                 SEL
  ...    OWNER_NBR                     SEL
  ...    BL_STA_CD                     SEL
  ...    BL_STG_CD                     SEL
  ...    PNLTY_STA                     SEL
  ...    SHPMT_TYPE_CD                 SEL         NUL
  ...    VB_TYPE                       SEL

TUI DESCRIPTION


*******************************************************************
```

Block `SEA_BL_ACTN_RPTS` comment (decoded):

```text
*******************************************************************

BLOCK NAME
  SEA_BL_ACTN_RPTS

TABLE COMMENT


TABLE USAGE COMMENT
  Autogenerated by App Des Transformer.

TABLE USAGES
  BASE   SEA_BL_ACTN_RPTS              SEL INS UPD DEL
  ...    RPT_NBR                       SEL INS     NUL
  ...    RPT_DT                        SEL INS
  ...    RPT_TYPE_CD                   SEL INS
  ...    RESPONS_COMMTE_CD             SEL INS UPD NUL
  ...    RPT_NOTE                      SEL INS UPD NUL
  ...    PNLTY_FEES                    SEL INS UPD NUL
  ...    RPT_STA                       SEL INS UPD NUL
  ...    RCPT_NBR                      SEL INS UPD NUL
  ...    REV_DT                            INS UPD NUL
  ...    RCPT_TYPE                     SEL INS UPD NUL
  ...    PORT_CD
  ...    BANK_CD                       SEL INS UPD NUL
  ...    BANK_BRNCH_CD                 SEL INS UPD NUL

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

### 4.5 Block `VSSL_BLS` (19 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | PORT_CD2 | – | CGSO$CHAR_ARB | Number | 4 | PORT_CD | – | true | CGFK$VSSL_BLS_PORT_CD2 | – | – | CG$PAGE_1 | – | ·/false/· | رمـــــــز الجمرك | – | رمز الميناء - list of values available |
| 2 | PORT_NAME | – | CGSO$CHAR_ARB_DO | – | 40 | – | false | false | – | – | – | CG$PAGE_1 | – | – | – | – | اسم الميناء |
| 3 | MFST_NBR | – | CGSO$CHAR_ARB | Number | 7 | MFST_NBR | – | true | – | – | – | CG$PAGE_1 | – | ·/false/· | رقـــم المانفيست | – | رقم المانفيست |
| 4 | MFST_LOV_BUT | – | CGSO$LOV_BUT | – | 2 | – | false | – | – | – | – | CG$PAGE_1 | – | – | – | – | – |
| 5 | MFST_DT | – | CGSO$HDATE_ARB_DO | – | – | MFST_DT | – | false | – | – | – | CG$PAGE_1 | – | false/false/· | تاريخ المانفيست | – | تاريخ المانفيست |
| 6 | MFST_TYPE | – | CGSO$COMBO_DO | Number | 2 | MFST_TYPE | – | false | – | 1 | – | CG$PAGE_1 | – | – | نوعــــــــــــه | – | 1=مانفيست وارد; 2=مانفيست صادر بضائع; 3=مانفيست صادر بترول; 4=مسافنة وارد -مباشر; 5=مسافنة صادر-مباشر; 6=صادر ايداع; 7=وارد من  الايداع/اسواق حرة |
| 7 | BL_SEQ | – | CGSO$CHAR_ARB | Number | 10 | BL_SEQ | – | true | – | – | – | CG$PAGE_1 | – | ·/false/· | مسلسـل بوليصة | – | مسلسل البوليصة |
| 8 | BL_LOV_BUT | – | CGSO$LOV_BUT | – | 2 | – | false | – | – | – | – | CG$PAGE_1 | – | – | – | – | – |
| 9 | BL_NBR | – | CGSO$CHAR_ARB_DO | – | 25 | BL_NBR | – | false | – | – | – | CG$PAGE_1 | – | ·/·/true | رقم أصلـــــي | – | الرقم الأصلي للبوليصة |
| 10 | BL_SHPMT_GNRL_DESC | – | CGSO$CHAR_ARB_DO | – | 200 | BL_SHPMT_GNRL_DESC | – | false | – | – | – | CG$PAGE_1 | – | ·/·/true | وصـف البضاعة | – | وصف عام لبضائع البوليصة |
| 11 | SHPG_AGNT_NBR2 | – | CGSO$CHAR_ARB_DO | Number | 5 | SHPG_AGNT_NBR | – | true | – | – | – | CG$PAGE_1 | – | ·/·/true | وكيــــــل الشحن | – | رقم وكيل الشحن |
| 12 | AGNT_ARBC_NAME | – | CGSO$CHAR_ARB_DO | – | 200 | – | false | false | – | – | – | CG$PAGE_1 | – | – | – | – | اسم الوكيل عربي |
| 13 | OWNER_NBR2 | – | CGSO$CHAR_ARB_DO | Number | 5 | OWNER_NBR | – | false | – | – | – | CG$PAGE_1 | – | ·/·/true | المــــــــــــــــالك | – | رقم المالك |
| 14 | OWNER_NAME | – | CGSO$CHAR_ARB_DO | – | 200 | – | false | false | – | – | – | CG$PAGE_1 | – | – | – | – | اسم مالك البوليصة |
| 15 | BL_STA_CD | – | CGSO$COMBO_DO | Number | 3 | BL_STA_CD | – | false | – | 0 | – | CG$PAGE_1 | – | – | الحالــــــــــــــــة | – | 0=مبدئية; 1=مفتحة; 2=متروكة; 3=مسددة; 4=مسلمة; 5=مفسوحة; 6=مصرح بتحميلها للمسافنة; 7=مخزنة في منطقة الايداع; 8=منقولة لجمرك آخر; 9=محجوزة; 10=مفـروزة; 11=لم ترد فعلياً; 12=مربوطة على قيد ترانزيت; 13=مغلقة لأسباب أخرى; 14=مربوطة على بيان احصائي عبور; 21=مفتحة في جمرك التسليم; 22=متروكات في جمرك التسليم; 23=متروكات مسددة في جمرك التسليم; 24=مسلمه في جمرك التسليم; 25=مفسوحة في جمرك التسليم; 26=لم تصل فعليا لجمرك التسليم; 31=مربوطة على بيان صادر; 32=ملغاة و منقولة لمانفست آخر; 33=معروضة على مكتب التعليمات; 34=تم إعادة تصديرها; 35=خرجت من الإيداع للمسافنة; 36=مسددة – منع فسحها; 37=مسددة – بطاقة خروج سيارة; 38=ملغاه; 39=مسددة بحركة سيارة; 40=مسددة قيد ترانزيت; 41=مسددة بيان إفصاح; 42=مسددة تصريح خروج حاويات فارغة; 46=تم المغادرة جزئيا; 47=تم المغادرة كليا; 48=لم تغادر مع الباخرة; 49=مربوطة على بيان صادر مسافنة; 99=جاهزة لتنظيف البيانات |
| 16 | BL_STG_CD | – | CGSO$COMBO_DO | Number | 2 | BL_STG_CD | – | false | – | 1 | – | CG$PAGE_1 | – | – | المرحلـــــــــة | – | 1=بوليصة مبدئية; 2=ادخال بيانات الشحن; 3=مرفوضه و معاده لوكيل الشحن للتعديل; 4=معروضة على قسم المانفيست للمراجعة; 5=مؤكدة و منتهية; 6=بقسم المانفيست لتصحيح بيانات بعد القبول; 7=مفسوحة; 8=تصحيح بيانات مع وجود بيان; 9=مقدمة للأمن الجمركي |
| 17 | PNLTY_STA | – | CGSO$COMBO_DO | Number | 2 | PNLTY_STA | – | false | – | 0 | – | CG$PAGE_1 | – | – | حالــــــة الغرامة | – | 0=بوليصة عادية; 1=زيادة - غير مذكورة مانفيست الوكيل; 2=نقص - بالمانفيست ولكن لم ترد فعليا; 3=نقص طرود أو حاويات |
| 18 | SHPMT_TYPE_CD | – | CGSO$COMBO | Number | 3 | SHPMT_TYPE_CD | – | – | – | 1 | – | – | false | false/false/false | نوع الارسالية | – | 1=حاوية كاملة (FCL); 2=حاوية مفلولة (LCL); 3=حاوية مجمعةعدة بوالص لمستفيد واحد (PCL); 4=سايب-بدون حاوية; 5=مشتركة -اكثر من بوليصة في اكثر من حاويه; 6=سيارات أو شاحنات أو مركبات; 7=جزء حاويات و جزء فرط; 8=حاويات فارغة; 9=صب /شعير /فول صويا /ذره/بترول; 10=ارسالية مواشي |
| 19 | VB_TYPE | – | CGSO$POP_MD | Number | 2 | VB_TYPE | – | false | – | 1 | – | – | false | false/false/false | نوع البوليصة | – | 1=1; 2=2; 3=3; 4=4; 5=5; 6=6 |

### 4.6 Block `SEA_BL_ACTN_RPTS` (17 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | RPT_NBR | – | CGSO$CHAR_ARB_DO | Number | 11 | RPT_NBR | – | – | – | – | – | CG$PAGE_1 | – | true/·/true | رقــــــــم المحضر | – | رقم المحضر |
| 2 | RPT_DT | – | CGSO$HDATE_ARB | – | – | RPT_DT | – | true | – | – | – | CG$PAGE_1 | – | ·/false/· | تــــاريخ المحضر | – | تاريخ المحضر |
| 3 | L_SRT_RPT_TYPE_DESC | – | CGSO$CHAR_ARB_DO | – | – | – | false | false | – | – | – | CG$PAGE_1 | – | – | نوعــــــــــــه | – | Enter value for نوعــــــــــــه |
| 4 | RPT_TYPE_CD | – | CGSO$NUMBER_MD | – | 4 | RPT_TYPE_CD | – | false | – | 1 | – | – | false | false/false/false | نوع التقرير | – | نوع المحضر |
| 5 | RESPONS_COMMTE_CD | List Item | CGSO$CHAR_ARB_DO | Number | 3 | RESPONS_COMMTE_CD | – | – | – | 4 | – | CG$PAGE_1 | – | true/true/true | الجــهة المسئولة | – | 1=لجنة جرد و تثمين المتروكات; 2=لجنة بيع المتروكات; 3=لجنة اتلاف المتروكات; 4=قسم المانفيست; 5=قسم الصادر; 6=قسم المحجوزات; 7=الميناء; 9=قسم المتروكات; 10=قسم السيارات |
| 6 | RPT_NOTE | – | CGSO$CHAR_ARB | – | 1000 | RPT_NOTE | – | – | – | – | – | CG$PAGE_1 | – | – | ملاحظـــــــــــــات | – | ملاحظات المحضر |
| 7 | PNLTY_FEES | – | CGSO$CHAR_ARB | Number | 18 | PNLTY_FEES | – | – | – | – | – | CG$PAGE_1 | – | – | قـيمــــــة الغرامة | – | المبلغ المحصل |
| 8 | RPT_STA | List Item | CGSO$CHAR_ARB_DO | Number | 2 | RPT_STA | – | – | – | 1 | – | CG$PAGE_1 | – | true/true/true | حالة المحضر | – | 1=مبدئي; 2=معتمد; 3=معتمد و مسدد; 4=ملغي |
| 9 | RCPT_NBR | – | CGSO$CHAR_ARB | Number | 11 | RCPT_NBR | – | – | CGFK$SEA_BL_ACTN_RPTS_RCPT_NBR | – | – | CG$PAGE_1 | – | – | ايصـــــال السداد | – | Enter value for ايصـــــال السداد - list of values available |
| 10 | REV_DT | – | CGSO$HDATE_ARB | – | – | REV_DT | – | – | – | – | – | CG$PAGE_1 | – | ·/·/false | تـــــــاريخ السداد | – | Enter value for تـــــــاريخ السداد |
| 11 | RCPT_TYPE | – | CGSO$COMBO | Number | 3 | RCPT_TYPE | – | – | – | – | – | – | – | – | نوع الإيصال | – | 1=فرع البنك; 2=نقاط البيع; 3=نظام سداد; 4=الدفع المؤجل; 7=الحسابات الافتراضية; 8=دفع اونلاين |
| 12 | PORT_CD | – | CGSO$NUMBER_MD | – | 4 | PORT_CD | – | false | – | – | – | – | false | false/false/false | Port Cd | – | – |
| 13 | BANK_CD | – | CGSO$CHAR_ARB | Number | 11 | BANK_CD | – | – | – | – | – | CG$PAGE_1 | – | – | فــــــــــــــــى بنك | – | Enter value for فــــــــــــــــى بنك |
| 14 | NEW_BANK_LOV_BUT | – | CGSO$LOV_BUT | – | 2 | – | false | – | – | – | – | CG$PAGE_1 | – | – | – | – | – |
| 15 | BANK_NAME | – | CGSO$CHAR_ARB_DO | – | – | – | false | false | – | – | – | CG$PAGE_1 | – | – | – | – | Enter value for |
| 16 | BANK_BRNCH_CD | – | CGSO$CHAR_ARB_DO | Number | 11 | BANK_BRNCH_CD | – | – | – | – | – | CG$PAGE_1 | – | true/true/true | فـــــــــــــــرع | – | Enter value for فـــــــــــــــرع |
| 17 | L_BBC_BANK_BRNCH_NAME | – | CGSO$CHAR_ARB_DO | – | 50 | – | false | false | – | – | – | CG$PAGE_1 | – | ·/·/true | – | – | اسم فرع البنك |


## 5. Relations (master–detail)

**None.** The XML contains 0 `<Relation>` elements. Base-table block(s): `VSSL_BLS`, `SEA_BL_ACTN_RPTS`; the other 4 are control blocks.

## 6. Triggers


### 6.0 Trigger index

| # | Level | Owner | Trigger | Lines (total / active) | Exec. hierarchy | Source | Program units called |
|---|---|---|---|---|---|---|---|
| 1 | Form | FORM | KEY-EDIT | 21 / 1 | default (Override) | XML | – |
| 2 | Form | FORM | KEY-DUPREC | 10 / 1 | default (Override) | XML | – |
| 3 | Form | FORM | PRE-FORM | 36 / 10 | default (Override) | XML | – |
| 4 | Form | FORM | WHEN-NEW-FORM-INSTANCE | 167 / 33 | default (Override) | XML | CG$WHEN_NEW_FORM_INSTANCE |
| 5 | Form | FORM | WHEN-WINDOW-ACTIVATED | 29 / 1 | default (Override) | XML | – |
| 6 | Form | FORM | KEY-ENTQRY | 44 / 1 | default (Override) | XML | – |
| 7 | Form | FORM | ON-ERROR | 39 / 1 | default (Override) | XML | – |
| 8 | Form | FORM | ON-MESSAGE | 34 / 1 | default (Override) | XML | – |
| 9 | Form | FORM | KEY-CLRBLK | 17 / 1 | default (Override) | XML | – |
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
| 22 | Form | FORM | KEY-EXEQRY | 12 / 1 | default (Override) | XML | – |
| 23 | Form | FORM | KEY-F9 | 26 / 23 | default (Override) | XML | ADJ_FUNS |
| 24 | Form | FORM | WHEN-TIMER-EXPIRED | 48 / 1 | default (Override) | XML | – |
| 25 | Form | FORM | KEY-HELP | 18 / 16 | default (Override) | XML | – |
| 26 | Form | FORM | KEY-CLRFRM | 19 / 14 | default (Override) | XML | CG$WHEN_NEW_FORM_INSTANCE |
| 27 | Form | FORM | POST-FORM | 9 / 9 | default (Override) | XML | – |
| 28 | Item | TITLE.CGSO$CHAR_ARB_ED | KEY-LISTVAL | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 29 | Item | TITLE.CGSO$CHAR_ARB_DO_ENB_Y | KEY-LISTVAL | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 30 | Item | TITLE.CGSO$CHAR_ARB_MLINE | KEY-LISTVAL | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 31 | Item | TITLE.CGSO$CHAR_ARB | KEY-LISTVAL | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 32 | Item | TITLE.CGSO$CHAR_ARB_DO | KEY-LISTVAL | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 33 | Item | TITLE.SYSTEM_DATE | WHEN-VALIDATE-ITEM | 13 / 12 | default (Override) | XML | – |
| 34 | Item | EDI_MSG.EDI_MSG_LOVE_BUT | WHEN-BUTTON-PRESSED | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 35 | Item | LSIDE.FN1 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 36 | Item | LSIDE.FN1 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 37 | Item | LSIDE.FN1 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 38 | Item | LSIDE.FN50 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 39 | Item | LSIDE.FN50 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 40 | Item | LSIDE.FN50 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 41 | Item | LSIDE.FN2 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 42 | Item | LSIDE.FN2 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 43 | Item | LSIDE.FN2 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 44 | Item | LSIDE.FN49 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 45 | Item | LSIDE.FN49 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 46 | Item | LSIDE.FN49 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 47 | Item | LSIDE.FN3 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 48 | Item | LSIDE.FN3 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 49 | Item | LSIDE.FN3 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 50 | Item | LSIDE.FN48 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 51 | Item | LSIDE.FN48 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 52 | Item | LSIDE.FN48 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 53 | Item | LSIDE.FN4 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 54 | Item | LSIDE.FN4 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 55 | Item | LSIDE.FN4 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 56 | Item | LSIDE.FN47 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 57 | Item | LSIDE.FN47 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 58 | Item | LSIDE.FN47 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 59 | Item | LSIDE.FN5 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 60 | Item | LSIDE.FN5 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 61 | Item | LSIDE.FN5 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 62 | Item | LSIDE.FN46 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 63 | Item | LSIDE.FN46 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 64 | Item | LSIDE.FN46 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 65 | Item | LSIDE.FN6 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 66 | Item | LSIDE.FN6 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 67 | Item | LSIDE.FN6 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 68 | Item | LSIDE.FN45 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 69 | Item | LSIDE.FN45 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 70 | Item | LSIDE.FN45 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 71 | Item | LSIDE.FN7 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 72 | Item | LSIDE.FN7 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 73 | Item | LSIDE.FN7 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 74 | Item | LSIDE.FN44 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 75 | Item | LSIDE.FN44 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 76 | Item | LSIDE.FN44 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 77 | Item | LSIDE.FN8 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 78 | Item | LSIDE.FN8 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 79 | Item | LSIDE.FN8 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 80 | Item | LSIDE.FN43 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 81 | Item | LSIDE.FN43 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 82 | Item | LSIDE.FN43 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 83 | Item | LSIDE.FN9 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 84 | Item | LSIDE.FN9 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 85 | Item | LSIDE.FN9 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 86 | Item | LSIDE.FN42 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 87 | Item | LSIDE.FN42 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 88 | Item | LSIDE.FN42 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 89 | Item | LSIDE.FN10 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 90 | Item | LSIDE.FN10 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 91 | Item | LSIDE.FN10 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 92 | Item | LSIDE.FN41 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 93 | Item | LSIDE.FN41 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 94 | Item | LSIDE.FN41 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 95 | Item | LSIDE.FN11 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 96 | Item | LSIDE.FN11 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 97 | Item | LSIDE.FN11 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 98 | Item | LSIDE.FN40 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 99 | Item | LSIDE.FN40 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 100 | Item | LSIDE.FN40 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 101 | Item | LSIDE.FN12 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 102 | Item | LSIDE.FN12 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 103 | Item | LSIDE.FN12 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 104 | Item | LSIDE.FN39 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 105 | Item | LSIDE.FN39 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 106 | Item | LSIDE.FN39 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 107 | Item | LSIDE.FN13 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 108 | Item | LSIDE.FN13 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 109 | Item | LSIDE.FN13 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 110 | Item | LSIDE.FN38 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 111 | Item | LSIDE.FN38 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 112 | Item | LSIDE.FN38 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 113 | Item | LSIDE.FN14 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 114 | Item | LSIDE.FN14 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 115 | Item | LSIDE.FN14 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 116 | Item | LSIDE.FN37 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 117 | Item | LSIDE.FN37 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 118 | Item | LSIDE.FN37 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 119 | Item | LSIDE.FN15 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 120 | Item | LSIDE.FN15 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 121 | Item | LSIDE.FN15 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 122 | Item | LSIDE.FN36 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 123 | Item | LSIDE.FN36 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 124 | Item | LSIDE.FN36 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 125 | Item | LSIDE.FN16 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 126 | Item | LSIDE.FN16 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 127 | Item | LSIDE.FN16 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 128 | Item | LSIDE.FN17 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 129 | Item | LSIDE.FN17 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 130 | Item | LSIDE.FN17 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 131 | Item | LSIDE.FN34 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 132 | Item | LSIDE.FN34 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 133 | Item | LSIDE.FN34 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 134 | Item | LSIDE.FN35 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 135 | Item | LSIDE.FN35 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 136 | Item | LSIDE.FN35 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 137 | Item | LSIDE.FN18 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 138 | Item | LSIDE.FN18 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 139 | Item | LSIDE.FN18 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 140 | Item | LSIDE.FN33 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 141 | Item | LSIDE.FN33 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 142 | Item | LSIDE.FN33 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 143 | Item | LSIDE.FN19 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 144 | Item | LSIDE.FN19 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 145 | Item | LSIDE.FN19 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 146 | Item | LSIDE.FN32 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 147 | Item | LSIDE.FN32 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 148 | Item | LSIDE.FN32 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 149 | Item | LSIDE.FN20 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 150 | Item | LSIDE.FN20 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 151 | Item | LSIDE.FN20 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 152 | Item | LSIDE.FN31 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 153 | Item | LSIDE.FN31 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 154 | Item | LSIDE.FN31 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 155 | Item | LSIDE.FN21 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 156 | Item | LSIDE.FN21 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 157 | Item | LSIDE.FN21 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 158 | Item | LSIDE.FN30 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 159 | Item | LSIDE.FN30 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 160 | Item | LSIDE.FN30 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 161 | Item | LSIDE.FN22 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 162 | Item | LSIDE.FN22 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 163 | Item | LSIDE.FN22 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 164 | Item | LSIDE.FN29 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 165 | Item | LSIDE.FN29 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 166 | Item | LSIDE.FN29 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 167 | Item | LSIDE.FN23 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 168 | Item | LSIDE.FN23 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 169 | Item | LSIDE.FN23 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 170 | Item | LSIDE.FN28 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 171 | Item | LSIDE.FN28 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 172 | Item | LSIDE.FN28 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 173 | Item | LSIDE.FN24 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 174 | Item | LSIDE.FN24 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 175 | Item | LSIDE.FN24 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 176 | Item | LSIDE.FN27 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 177 | Item | LSIDE.FN27 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 178 | Item | LSIDE.FN27 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 179 | Item | LSIDE.FN25 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 180 | Item | LSIDE.FN25 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 181 | Item | LSIDE.FN25 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 182 | Item | LSIDE.FN26 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 183 | Item | LSIDE.FN26 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 184 | Item | LSIDE.FN26 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 185 | Block | TOOLBAR | KEY-DOWN | 3 / 3 | default (Override) | XML | – |
| 186 | Block | TOOLBAR | KEY-UP | 3 / 3 | default (Override) | XML | – |
| 187 | Block | TOOLBAR | KEY-NEXT-ITEM | 10 / 10 | default (Override) | XML | EXECUTE_FUNCTION |
| 188 | Item | TOOLBAR.SAVE | WHEN-BUTTON-PRESSED | 15 / 12 | default (Override) | XML | – |
| 189 | Item | TOOLBAR.CLEAR_ALL | WHEN-BUTTON-PRESSED | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 190 | Item | TOOLBAR.EXIT | WHEN-BUTTON-PRESSED | 19 / 15 | default (Override) | XML | – |
| 191 | Item | TOOLBAR.EXIT1 | WHEN-BUTTON-PRESSED | 42 / 38 | default (Override) | XML | – |
| 192 | Item | TOOLBAR.ENTER | WHEN-BUTTON-PRESSED | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 193 | Item | TOOLBAR.EXECUTE | WHEN-BUTTON-PRESSED | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 194 | Item | TOOLBAR.REMOVE | WHEN-BUTTON-PRESSED | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 195 | Item | TOOLBAR.LIST_VALUE | WHEN-BUTTON-PRESSED | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 196 | Item | TOOLBAR.HELP | WHEN-BUTTON-PRESSED | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 197 | Item | TOOLBAR.LAST_REC | WHEN-BUTTON-PRESSED | 1 / 1 | default (Override) | XML | – |
| 198 | Item | TOOLBAR.RE_ENTER_QUERY | WHEN-BUTTON-PRESSED | 6 / 6 | default (Override) | XML | – |
| 199 | Item | TOOLBAR.FIRST_REC | WHEN-BUTTON-PRESSED | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 200 | Item | TOOLBAR.PAGE_UP | WHEN-BUTTON-PRESSED | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 201 | Item | TOOLBAR.PAGE_DOWN | WHEN-BUTTON-PRESSED | 1 / 1 | default (Override) | XML | – |
| 202 | Item | TOOLBAR.FUN_BUT | WHEN-MOUSE-UP | 15 / 12 | default (Override) | XML | – |
| 203 | Item | TOOLBAR.FUN_BUT | WHEN-MOUSE-DOWN | 13 / 10 | default (Override) | XML | ADJ_FUNS |
| 204 | Block | VSSL_BLS | ON-ERROR | 102 / 82 | default (Override) | XML | CGTE$CHECK_CONSTRAINT_VIO |
| 205 | Block | VSSL_BLS | POST-QUERY | 53 / 51 | default (Override) | XML | CGFK$QRY_VSSL_BLS_VB_BO_FK, CGFK$QRY_VSSL_BLS_VB_SHAG_FK, CGFK$QRY_VSSL_BLS_VB_VM_FK |
| 206 | Block | VSSL_BLS | KEY-HELP | 74 / 72 | default (Override) | XML | – |
| 207 | Block | VSSL_BLS | KEY-CLRBLK | 8 / 8 | default (Override) | XML | – |
| 208 | Block | VSSL_BLS | PRE-QUERY | 10 / 10 | default (Override) | XML | – |
| 209 | Block | VSSL_BLS | WHEN-NEW-RECORD-INSTANCE | 48 / 48 | default (Override) | XML | ADJ_FUNS, ENABLE_NON_PAYMENT_FIELDS, ENABLE_PAYMENT_FIELDS |
| 210 | Item | VSSL_BLS.PORT_CD2 | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 211 | Item | VSSL_BLS.PORT_CD2 | WHEN-VALIDATE-ITEM | 50 / 45 | default (Override) | XML | CGFK$CHK_VSSL_BLS_VB_BO_FK, CGFK$CHK_VSSL_BLS_VB_VM_FK |
| 212 | Item | VSSL_BLS.PORT_NAME | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 213 | Item | VSSL_BLS.MFST_NBR | KEY-LISTVAL | 43 / 41 | default (Override) | XML | CALL_MFST_LOV |
| 214 | Item | VSSL_BLS.MFST_NBR | WHEN-VALIDATE-ITEM | 61 / 56 | default (Override) | XML | CALL_MFST_LOV, CGFK$CHK_VSSL_BLS_VB_BO_FK, CGFK$CHK_VSSL_BLS_VB_VM_FK |
| 215 | Item | VSSL_BLS.MFST_NBR | WHEN-NEW-ITEM-INSTANCE | 3 / 3 | default (Override) | XML | – |
| 216 | Item | VSSL_BLS.MFST_LOV_BUT | WHEN-BUTTON-PRESSED | 7 / 5 | default (Override) | XML | – |
| 217 | Item | VSSL_BLS.MFST_DT | WHEN-VALIDATE-ITEM | 14 / 12 | default (Override) | XML | – |
| 218 | Item | VSSL_BLS.BL_SEQ | KEY-LISTVAL | 47 / 45 | default (Override) | XML | CALL_BLS_LOV |
| 219 | Item | VSSL_BLS.BL_SEQ | WHEN-NEW-ITEM-INSTANCE | 3 / 3 | default (Override) | XML | – |
| 220 | Item | VSSL_BLS.BL_SEQ | WHEN-VALIDATE-ITEM | 20 / 20 | default (Override) | XML | – |
| 221 | Item | VSSL_BLS.BL_LOV_BUT | WHEN-BUTTON-PRESSED | 7 / 5 | default (Override) | XML | – |
| 222 | Item | VSSL_BLS.BL_NBR | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 223 | Item | VSSL_BLS.BL_SHPMT_GNRL_DESC | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 224 | Item | VSSL_BLS.BL_SHPMT_GNRL_DESC | WHEN-NEW-ITEM-INSTANCE | 6 / 6 | default (Override) | XML | – |
| 225 | Item | VSSL_BLS.SHPG_AGNT_NBR2 | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 226 | Item | VSSL_BLS.AGNT_ARBC_NAME | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 227 | Item | VSSL_BLS.OWNER_NBR2 | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 228 | Item | VSSL_BLS.OWNER_NAME | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 229 | Block | SEA_BL_ACTN_RPTS | ON-ERROR | 100 / 78 | default (Override) | XML | CGTE$CHECK_CONSTRAINT_VIO |
| 230 | Block | SEA_BL_ACTN_RPTS | POST-QUERY | 42 / 39 | default (Override) | XML | CGFK$QRY_SEA_BL_ACTN_RPTS_SBAR |
| 231 | Block | SEA_BL_ACTN_RPTS | KEY-DELREC | 38 / 31 | default (Override) | XML | CGRI$CHK_SEA_BL_ACTN_RPTS |
| 232 | Block | SEA_BL_ACTN_RPTS | KEY-HELP | 46 / 44 | default (Override) | XML | – |
| 233 | Block | SEA_BL_ACTN_RPTS | KEY-CLRBLK | 10 / 10 | default (Override) | XML | ENABLE_NON_PAYMENT_FIELDS, ENABLE_PAYMENT_FIELDS |
| 234 | Block | SEA_BL_ACTN_RPTS | POST-INSERT | 18 / 18 | default (Override) | XML | ADJ_FUNS |
| 235 | Block | SEA_BL_ACTN_RPTS | POST-UPDATE | 8 / 8 | default (Override) | XML | ADJ_FUNS, ENABLE_NON_PAYMENT_FIELDS, ENABLE_PAYMENT_FIELDS |
| 236 | Block | SEA_BL_ACTN_RPTS | PRE-BLOCK | 5 / 5 | default (Override) | XML | – |
| 237 | Block | SEA_BL_ACTN_RPTS | PRE-DELETE | 25 / 25 | default (Override) | XML | – |
| 238 | Block | SEA_BL_ACTN_RPTS | PRE-INSERT | 28 / 24 | default (Override) | XML | – |
| 239 | Block | SEA_BL_ACTN_RPTS | PRE-QUERY | 18 / 18 | default (Override) | XML | – |
| 240 | Block | SEA_BL_ACTN_RPTS | PRE-UPDATE | 52 / 42 | default (Override) | XML | – |
| 241 | Block | SEA_BL_ACTN_RPTS | WHEN-NEW-RECORD-INSTANCE | 23 / 23 | default (Override) | XML | ADJ_FUNS, ENABLE_NON_PAYMENT_FIELDS, ENABLE_PAYMENT_FIELDS |
| 242 | Item | SEA_BL_ACTN_RPTS.RPT_NBR | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 243 | Item | SEA_BL_ACTN_RPTS.RPT_DT | KEY-LISTVAL | 26 / 25 | default (Override) | XML | – |
| 244 | Item | SEA_BL_ACTN_RPTS.RPT_DT | KEY-F4 | 26 / 25 | default (Override) | XML | – |
| 245 | Item | SEA_BL_ACTN_RPTS.RPT_DT | WHEN-VALIDATE-ITEM | 23 / 18 | default (Override) | XML | – |
| 246 | Item | SEA_BL_ACTN_RPTS.L_SRT_RPT_TYPE_DESC | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 247 | Item | SEA_BL_ACTN_RPTS.RPT_TYPE_CD | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 248 | Item | SEA_BL_ACTN_RPTS.RESPONS_COMMTE_CD | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 249 | Item | SEA_BL_ACTN_RPTS.RPT_NOTE | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 250 | Item | SEA_BL_ACTN_RPTS.PNLTY_FEES | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 251 | Item | SEA_BL_ACTN_RPTS.PNLTY_FEES | WHEN-VALIDATE-ITEM | 8 / 6 | default (Override) | XML | – |
| 252 | Item | SEA_BL_ACTN_RPTS.RPT_STA | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 253 | Item | SEA_BL_ACTN_RPTS.RCPT_NBR | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 254 | Item | SEA_BL_ACTN_RPTS.RCPT_NBR | WHEN-VALIDATE-ITEM | 5 / 3 | default (Override) | XML | – |
| 255 | Item | SEA_BL_ACTN_RPTS.REV_DT | KEY-LISTVAL | 26 / 25 | default (Override) | XML | – |
| 256 | Item | SEA_BL_ACTN_RPTS.REV_DT | KEY-F4 | 26 / 25 | default (Override) | XML | – |
| 257 | Item | SEA_BL_ACTN_RPTS.REV_DT | WHEN-VALIDATE-ITEM | 39 / 30 | default (Override) | XML | – |
| 258 | Item | SEA_BL_ACTN_RPTS.RCPT_TYPE | WHEN-VALIDATE-ITEM | 26 / 24 | default (Override) | XML | CGFK$CHK_SEA_BL_ACTN_RPTS_S3 |
| 259 | Item | SEA_BL_ACTN_RPTS.PORT_CD | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 260 | Item | SEA_BL_ACTN_RPTS.BANK_CD | KEY-LISTVAL | 43 / 41 | default (Override) | XML | CALL_BANK_LOV |
| 261 | Item | SEA_BL_ACTN_RPTS.BANK_CD | WHEN-VALIDATE-ITEM | 18 / 16 | default (Override) | XML | CALL_BANK_LOV |
| 262 | Item | SEA_BL_ACTN_RPTS.BANK_CD | WHEN-NEW-ITEM-INSTANCE | 12 / 12 | default (Override) | XML | CALL_BANK_LOV |
| 263 | Item | SEA_BL_ACTN_RPTS.NEW_BANK_LOV_BUT | WHEN-BUTTON-PRESSED | 21 / 16 | default (Override) | XML | CALL_BANK_LOV |
| 264 | Item | SEA_BL_ACTN_RPTS.BANK_NAME | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 265 | Item | SEA_BL_ACTN_RPTS.BANK_BRNCH_CD | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 266 | Item | SEA_BL_ACTN_RPTS.L_BBC_BANK_BRNCH_NAME | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |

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
- Lines: 167 total / 33 active (non-blank, non-comment)
- Built-ins: EXECUTE_QUERY, GO_ITEM
- Program units (form): CG$WHEN_NEW_FORM_INSTANCE
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, INTRFACE.MAKE_FIELD_ENTRABLE, NIB.WHEN_NEW_FORM_INSTANCE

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
 :GLOBAL.PORT_CD := -1;
 :GLOBAL.MFST_TYPE := -1;
 :GLOBAL.MFST_NBR := -1;
 :GLOBAL.MFST_DT := SYSDATE;
 :GLOBAL.BL_SEQ := -1;
 :GLOBAL.VSSL_BLS_ROWID := -1;
 :GLOBAL.PAYMENT_UPDATE := -1;
 IF :PARAMETER.P_MFST_PORT_CD IS NOT NULL AND :PARAMETER.P_MFST_TYPE IS NOT NULL AND :PARAMETER.P_MFST_NBR IS NOT NULL AND :PARAMETER.P_MFST_DT IS NOT NULL AND :PARAMETER.P_BL_SEQ IS NOT NULL THEN
  :GLOBAL.PORT_CD := :PARAMETER.P_MFST_PORT_CD;
  :GLOBAL.MFST_TYPE := :PARAMETER.P_MFST_TYPE;
  :GLOBAL.MFST_NBR := :PARAMETER.P_MFST_NBR;
  :GLOBAL.MFST_DT := :PARAMETER.P_MFST_DT;
  :GLOBAL.BL_SEQ := :PARAMETER.P_BL_SEQ;
  :GLOBAL.EXEC_QUERY_NOW := 1;
  EXECUTE_QUERY(NO_VALIDATE);
  GO_ITEM('VSSL_BLS.MFST_NBR');
  IF :PARAMETER.P_PORT_TYPE = 2 THEN
   intrface.Make_Field_Entrable('VSSL_BLS.PORT_CD2',TRUE);
  ELSE
   intrface.Make_Field_Entrable('VSSL_BLS.PORT_CD2',FALSE);
  END IF;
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

#### FORM · POST-FORM

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 9 total / 9 active (non-blank, non-comment)
- Built-ins: ERASE
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
 ERASE('GLOBAL.PORT_CD');
 ERASE('GLOBAL.MFST_TYPE');
 ERASE('GLOBAL.MFST_NBR');
 ERASE('GLOBAL.MFST_DT');
 ERASE('GLOBAL.BL_SEQ');
 ERASE('GLOBAL.VSSL_BLS_ROWID');
 ERASE('GLOBAL.PAYMENT_UPDATE');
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

#### VSSL_BLS · ON-ERROR

- Level: Block · Owner: `VSSL_BLS` · Execution hierarchy: default (Override)
- Lines: 102 total / 82 active (non-blank, non-comment)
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
        IF (constraint_name = 'VB_VM_FK') THEN
          Des$Form_errors.PUSH('رقم المانفيست غير صحيح', 'E', 'OFG', 0);
        ELSIF (constraint_name = 'VB_SHAG_FK') THEN
          Des$Form_errors.PUSH('لا يوجد وكيل شحن مسجل بهذا الرقم', 'E', 'OFG', 0);
        ELSIF (constraint_name = 'VB_SHAG_B_FK') THEN
          Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(13, 'This <p1> does not exist', 'FRIGHT_FORWARDER_NBR' ), 'E', 'OFG', 13);
        ELSIF (constraint_name = 'VB_SELF_FK') THEN
          Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(13, 'This <p1> does not exist', 'PARENT_BL_SEQ,PORT_CD,MFST_NBR,MFST_DT,MFST_TYPE' ), 'E', 'OFG', 13);
        ELSIF (constraint_name = 'VB_SD_FK') THEN
          Des$Form_errors.PUSH('لا يوجد بيان إحصائي بهذا الرقم', 'E', 'OFG', 0);
        ELSIF (constraint_name = 'VB_SDP_FK') THEN
          Des$Form_errors.PUSH('لا يوجد جمرك بهذا الرمز', 'E', 'OFG', 0);
        ELSIF (constraint_name = 'VB_OBYR_FK') THEN
          Des$Form_errors.PUSH('لم يمكن الوصول الى المشتري مسجل بهذا الرقم', 'E', 'OFG', 0);
        ELSIF (constraint_name = 'VB_MPC_FK') THEN
          Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(13, 'This <p1> does not exist', 'MFST_TYPE,PORT_CNTRCTR_CD,PORT_CD,MFST_NBR,MFST_D' ), 'E', 'OFG', 13);
        ELSIF (constraint_name = 'VB_FP_FK') THEN
          Des$Form_errors.PUSH('لا يوجد ميناء شحن خارجي بهذا الرمز', 'E', 'OFG', 0);
        ELSIF (constraint_name = 'VB_DCLTN_FK') THEN
          Des$Form_errors.PUSH('لا يوجد بيان استيراد بهذا الرقم', 'E', 'OFG', 0);
        ELSIF (constraint_name = 'VB_BO_FK') THEN
          Des$Form_errors.PUSH('لا يوجد مالك بوليصة بهذا الرقم ضمن المانفيست الحالي', 'E', 'OFG', 0);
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

#### VSSL_BLS · POST-QUERY

- Level: Block · Owner: `VSSL_BLS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 53 total / 51 active (non-blank, non-comment)
- Built-ins: NAME_IN, SET_RECORD_PROPERTY
- Program units (form): CGFK$QRY_VSSL_BLS_VB_BO_FK, CGFK$QRY_VSSL_BLS_VB_SHAG_FK, CGFK$QRY_VSSL_BLS_VB_VM_FK
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE

```plsql
/* CGFK$QRY_LOOKUP_DATA */
/* Query lookup data for the foreign key(s) */
BEGIN
  IF (name_in('VSSL_BLS.PORT_CD2') IS NOT NULL OR name_in('VSSL_BLS.MFST_NBR') IS NOT NULL OR name_in('VSSL_BLS.MFST_DT') IS NOT NULL OR name_in('VSSL_BLS.MFST_TYPE') IS NOT NULL) THEN
    BEGIN
      CGFK$QRY_VSSL_BLS_VB_VM_FK(
        :VSSL_BLS.PORT_NAME    /* MOD: Value in Item :VSSL_BLS.PORT_NAME.                                                                                                                                                                     */
       ,:VSSL_BLS.MFST_NBR     /* IN : Value in Item :VSSL_BLS.MFST_NBR.                                                                                                                                                                      */
       ,:VSSL_BLS.MFST_TYPE    /* IN : Value in Item :VSSL_BLS.MFST_TYPE.                                                                                                                                                                     */
       ,:VSSL_BLS.PORT_CD2     /* IN : Value in Item :VSSL_BLS.PORT_CD2.                                                                                                                                                                      */
       ,:VSSL_BLS.MFST_DT  );  /* IN : Value in Item :VSSL_BLS.MFST_DT.                                                                                                                                                                       */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('رقم المانفيست غير صحيح', 'E', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
    SET_RECORD_PROPERTY(:SYSTEM.TRIGGER_RECORD, 'VSSL_BLS', STATUS ,                 QUERY_STATUS);
  ELSE
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(78, '<p1> must be entered', 'رمـــــــز الجمرك,رقـــم المانفيست' ), 'E', 'OFG', 78);
      Des$Form_errors.RAISE_FAILURE;
  END IF;
  IF (name_in('VSSL_BLS.SHPG_AGNT_NBR2') IS NOT NULL) THEN
    BEGIN
      CGFK$QRY_VSSL_BLS_VB_SHAG_FK(
        :VSSL_BLS.AGNT_ARBC_NAME    /* MOD: Value in Item :VSSL_BLS.AGNT_ARBC_NAME.                                                                                                                                                           */
       ,:VSSL_BLS.SHPG_AGNT_NBR2);  /* IN : Value in Item :VSSL_BLS.SHPG_AGNT_NBR2.                                                                                                                                                           */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('لا يوجد وكيل شحن مسجل بهذا الرقم', 'E', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
    SET_RECORD_PROPERTY(:SYSTEM.TRIGGER_RECORD, 'VSSL_BLS', STATUS ,                 QUERY_STATUS);
  END IF;
  IF (name_in('VSSL_BLS.PORT_CD2') IS NOT NULL OR name_in('VSSL_BLS.MFST_NBR') IS NOT NULL OR name_in('VSSL_BLS.MFST_DT') IS NOT NULL OR name_in('VSSL_BLS.MFST_TYPE') IS NOT NULL OR name_in('VSSL_BLS.OWNER_NBR2') IS NOT NULL) THEN
    BEGIN
      CGFK$QRY_VSSL_BLS_VB_BO_FK(
        :VSSL_BLS.OWNER_NAME    /* MOD: Value in Item :VSSL_BLS.OWNER_NAME.                                                                                                                                                                   */
       ,:VSSL_BLS.OWNER_NBR2    /* IN : Value in Item :VSSL_BLS.OWNER_NBR2.                                                                                                                                                                   */
       ,:VSSL_BLS.MFST_TYPE     /* IN : Value in Item :VSSL_BLS.MFST_TYPE.                                                                                                                                                                    */
       ,:VSSL_BLS.MFST_DT       /* IN : Value in Item :VSSL_BLS.MFST_DT.                                                                                                                                                                      */
       ,:VSSL_BLS.MFST_NBR      /* IN : Value in Item :VSSL_BLS.MFST_NBR.                                                                                                                                                                     */
       ,:VSSL_BLS.PORT_CD2  );  /* IN : Value in Item :VSSL_BLS.PORT_CD2.                                                                                                                                                                     */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('لا يوجد مالك بوليصة بهذا الرقم ضمن المانفيست الحالي', 'E', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
    SET_RECORD_PROPERTY(:SYSTEM.TRIGGER_RECORD, 'VSSL_BLS', STATUS ,                 QUERY_STATUS);
  END IF;
END;
```

#### VSSL_BLS · KEY-HELP

- Level: Block · Owner: `VSSL_BLS` · Execution hierarchy: default (Override) · Fire in query: true
- Lines: 74 total / 72 active (non-blank, non-comment)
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
END;
```

#### VSSL_BLS · KEY-CLRBLK

- Level: Block · Owner: `VSSL_BLS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 8 total / 8 active (non-blank, non-comment)
- Built-ins: CLEAR_BLOCK, GO_BLOCK
- Program units (form): –
- Library / DB package calls: INTRFACE.MAKE_BLOCK_FULL_OPERATION

```plsql
BEGIN
 INTRFACE.MAKE_BLOCK_FULL_OPERATION('SEA_BL_ACTN_RPTS',TRUE,TRUE,TRUE);
 GO_BLOCK('SEA_BL_ACTN_RPTS');
 CLEAR_BLOCK(NO_VALIDATE);
 GO_BLOCK('VSSL_BLS');
 CLEAR_BLOCK(NO_VALIDATE);
 :GLOBAL.VSSL_BLS_ROWID := -1;
END;
```

#### VSSL_BLS · PRE-QUERY

- Level: Block · Owner: `VSSL_BLS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 10 total / 10 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
 IF :GLOBAL.EXEC_QUERY_NOW = 1 THEN
  :VSSL_BLS.PORT_CD2 := :GLOBAL.PORT_CD;
  :VSSL_BLS.MFST_TYPE := :GLOBAL.MFST_TYPE;
  :VSSL_BLS.MFST_NBR := :GLOBAL.MFST_NBR;
  :VSSL_BLS.MFST_DT := :GLOBAL.MFST_DT;
  :VSSL_BLS.BL_SEQ := :GLOBAL.BL_SEQ;
  :GLOBAL.EXEC_QUERY_NOW := 0;
 END IF;
END;
```

#### VSSL_BLS · WHEN-NEW-RECORD-INSTANCE

- Level: Block · Owner: `VSSL_BLS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 48 total / 48 active (non-blank, non-comment)
- Built-ins: CLEAR_BLOCK, EXECUTE_QUERY, GO_BLOCK, GO_ITEM
- Program units (form): ADJ_FUNS, ENABLE_NON_PAYMENT_FIELDS, ENABLE_PAYMENT_FIELDS
- Library / DB package calls: INTRFACE.MAKE_BLOCK_FULL_OPERATION, INTRFACE.MAKE_FIELD_ENTRABLE

```plsql
DECLARE
 ACTN_RPT_COUNT NUMBER;
BEGIN
 IF :VSSL_BLS.PORT_CD2 IS NULL THEN
  IF :PARAMETER.P_PORT_TYPE = 2 THEN
   :VSSL_BLS.PORT_CD2 := 30;
   GO_ITEM('VSSL_BLS.MFST_NBR');
   intrface.Make_Field_Entrable('VSSL_BLS.PORT_CD2',TRUE);
  ELSE
   :VSSL_BLS.PORT_CD2 := :PARAMETER.P_CURR_PORT_CD;
   GO_ITEM('VSSL_BLS.MFST_NBR');
   intrface.Make_Field_Entrable('VSSL_BLS.PORT_CD2',FALSE);
  END IF;
  SELECT PORT_NAME INTO :VSSL_BLS.PORT_NAME FROM SD_PORTS
  WHERE PORT_CD = :VSSL_BLS.PORT_CD2;
 END IF;
 IF :GLOBAL.VSSL_BLS_ROWID <> :VSSL_BLS.ROWID AND :SYSTEM.RECORD_STATUS = 'QUERY' THEN
  IF NVL(:VSSL_BLS.PNLTY_STA,0) <> 0 THEN
   SELECT COUNT(*) INTO ACTN_RPT_COUNT FROM VSSL_BLS,SEA_BL_ACTNS
   WHERE VSSL_BLS.PORT_CD = :VSSL_BLS.PORT_CD2 AND
         VSSL_BLS.MFST_NBR = :VSSL_BLS.MFST_NBR AND
         VSSL_BLS.MFST_DT = :VSSL_BLS.MFST_DT AND
         VSSL_BLS.MFST_TYPE = :VSSL_BLS.MFST_TYPE AND
         VSSL_BLS.BL_SEQ = :VSSL_BLS.BL_SEQ AND
         SEA_BL_ACTNS.MFST_PORT_CD = VSSL_BLS.PORT_CD AND
         SEA_BL_ACTNS.MFST_NBR =  VSSL_BLS.MFST_NBR AND
         SEA_BL_ACTNS.MFST_DT = VSSL_BLS.MFST_DT AND
         SEA_BL_ACTNS.MFST_TYPE = VSSL_BLS.MFST_TYPE AND
         SEA_BL_ACTNS.BL_SEQ = VSSL_BLS.BL_SEQ AND
         SEA_BL_ACTNS.ACTN_CD IN (10,11);
   IF ACTN_RPT_COUNT > 0 THEN
    GO_BLOCK('SEA_BL_ACTN_RPTS');
    EXECUTE_QUERY(NO_VALIDATE);
    INTRFACE.MAKE_BLOCK_FULL_OPERATION('SEA_BL_ACTN_RPTS',FALSE,TRUE,TRUE);
   ELSE
    INTRFACE.MAKE_BLOCK_FULL_OPERATION('SEA_BL_ACTN_RPTS',TRUE,TRUE,TRUE);
    GO_BLOCK('SEA_BL_ACTN_RPTS');
    CLEAR_BLOCK(NO_VALIDATE);
   END IF;
  END IF;
  ENABLE_PAYMENT_FIELDS(FALSE);
  ENABLE_NON_PAYMENT_FIELDS(TRUE);
  :GLOBAL.VSSL_BLS_ROWID := :VSSL_BLS.ROWID;
 END IF;
 ADJ_FUNS;
EXCEPTION
 WHEN NO_DATA_FOUND THEN NULL;
END;
```

#### SEA_BL_ACTN_RPTS · ON-ERROR

- Level: Block · Owner: `SEA_BL_ACTN_RPTS` · Execution hierarchy: default (Override)
- Lines: 100 total / 78 active (non-blank, non-comment)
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
        IF (constraint_name = 'SBAR_SRT_FK') THEN
          Des$Form_errors.PUSH('لا يوجد تقرير أو محضر بهذا الرمز', 'E', 'OFG', 0);
        ELSIF (constraint_name = 'SBAR_SDP_FK') THEN
          Des$Form_errors.PUSH('رمز الجمرك غير صحيح', 'E', 'OFG', 0);
        ELSIF (constraint_name = 'SBAR_BR_FK') THEN
          Des$Form_errors.PUSH('لم يصدر ايصال بهذا الرقم  من هذا البنك', 'E', 'OFG', 0);
        ELSE
          Des$Form_errors.PUSH(server_msg, 'I', 'OFG', 0);
        END IF;
        Des$Form_errors.RAISE_FAILURE;
      END IF;

      /* FK - Child record found */
      IF (server_err = 2292) THEN
        IF (err_code = 40510) THEN
          IF (constraint_name = 'SBA_SBAR_FK') THEN
            Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists', 'محاضر على بوليصة','اجراءات على بوليصة' ), 'E', 'OFG', 5);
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

#### SEA_BL_ACTN_RPTS · POST-QUERY

- Level: Block · Owner: `SEA_BL_ACTN_RPTS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 42 total / 39 active (non-blank, non-comment)
- Built-ins: NAME_IN, SET_RECORD_PROPERTY
- Program units (form): CGFK$QRY_SEA_BL_ACTN_RPTS_SBAR
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.PUSH, INTRFACE.MAKE_BLOCK_QUERY_ONLY

```plsql
BEGIN
 IF :SEA_BL_ACTN_RPTS.RPT_STA <> 1 THEN
  INTRFACE.MAKE_BLOCK_QUERY_ONLY('SEA_BL_ACTN_RPTS');
 END IF;
 :GLOBAL.PAYMENT_UPDATE := 0;
END;
/* CGFK$QRY_LOOKUP_DATA */
/* Query lookup data for the foreign key(s) */
BEGIN
  IF (    name_in('SEA_BL_ACTN_RPTS.RCPT_NBR') IS NOT NULL
      OR name_in('SEA_BL_ACTN_RPTS.REV_DT') IS NOT NULL
      OR name_in('SEA_BL_ACTN_RPTS.RCPT_TYPE') IS NOT NULL
      OR name_in('SEA_BL_ACTN_RPTS.PORT_CD') IS NOT NULL
      OR name_in('SEA_BL_ACTN_RPTS.BANK_CD') IS NOT NULL
      OR name_in('SEA_BL_ACTN_RPTS.BANK_BRNCH_CD') IS NOT NULL) THEN
    BEGIN
      CGFK$QRY_SEA_BL_ACTN_RPTS_SBAR(
        :SEA_BL_ACTN_RPTS.L_BBC_BANK_BRNCH_NAME    /* MOD: Value in Item :SEA_BL_ACTN_RPTS.L_BBC_BANK_BRNCH_NAME.                                                                                                                             */
       ,:SEA_BL_ACTN_RPTS.BANK_CD                  /* IN : Value in Item :SEA_BL_ACTN_RPTS.BANK_CD.                                                                                                                                           */
       ,:SEA_BL_ACTN_RPTS.BANK_BRNCH_CD            /* IN : Value in Item :SEA_BL_ACTN_RPTS.BANK_BRNCH_CD.                                                                                                                                     */
       ,:SEA_BL_ACTN_RPTS.RCPT_NBR                 /* IN : Value in Item :SEA_BL_ACTN_RPTS.RCPT_NBR.                                                                                                                                          */
       ,:SEA_BL_ACTN_RPTS.RCPT_TYPE                /* IN : Value in Item :SEA_BL_ACTN_RPTS.RCPT_TYPE.                                                                                                                                         */
       ,:SEA_BL_ACTN_RPTS.PORT_CD                  /* IN : Value in Item :SEA_BL_ACTN_RPTS.PORT_CD.                                                                                                                                           */
       ,:SEA_BL_ACTN_RPTS.REV_DT               );  /* IN : Value in Item :SEA_BL_ACTN_RPTS.REV_DT.                                                                                                                                            */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('لم يصدر ايصال بهذا الرقم  من هذا البنك', 'E', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
    SET_RECORD_PROPERTY(:SYSTEM.TRIGGER_RECORD, 'SEA_BL_ACTN_RPTS', STATUS ,                 QUERY_STATUS);
  END IF;
END;

BEGIN
 IF :SEA_BL_ACTN_RPTS.BANK_CD IS NOT NULL THEN
  SELECT BANK_NAME INTO :SEA_BL_ACTN_RPTS.BANK_NAME FROM BANKS WHERE BANK_CD = :SEA_BL_ACTN_RPTS.BANK_CD;
  IF :SEA_BL_ACTN_RPTS.BANK_BRNCH_CD IS NOT NULL THEN
   SELECT BANK_BRNCH_NAME INTO :SEA_BL_ACTN_RPTS.L_BBC_BANK_BRNCH_NAME FROM BANK_BRNCHS WHERE BANK_CD = :SEA_BL_ACTN_RPTS.BANK_CD AND BANK_BRNCH_CD = :SEA_BL_ACTN_RPTS.BANK_BRNCH_CD;
  END IF;
 END IF;
END;
```

#### SEA_BL_ACTN_RPTS · KEY-DELREC

- Level: Block · Owner: `SEA_BL_ACTN_RPTS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 38 total / 31 active (non-blank, non-comment)
- Built-ins: DELETE_RECORD, GET_BLOCK_PROPERTY, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CGRI$CHK_SEA_BL_ACTN_RPTS
- Library / DB package calls: CG$CHK_PACKAGE_FAILURE, CGTE$OTHER_EXCEPTIONS, INTRFACE.MAKE_BLOCK_FULL_OPERATION, TMPLT.KEY_DELETE_RECORD

```plsql
BEGIN
 IF GET_BLOCK_PROPERTY('SEA_BL_ACTN_RPTS',DELETE_ALLOWED) = 'TRUE' THEN
  INTRFACE.MAKE_BLOCK_FULL_OPERATION('SEA_BL_ACTN_RPTS',TRUE,TRUE,TRUE);
  TMPLT.KEY_DELETE_RECORD;
  :GLOBAL.PAYMENT_UPDATE := 0;
 ELSE
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
END;
/* CGRI$CHECK_ON_DELETE */
/* This checks that the user is allowed to delete the current row, */
/* prior to removing it,  according to any referential integrity   */
/* rules held in the database design.                              */
BEGIN
  BEGIN
    CGRI$CHK_SEA_BL_ACTN_RPTS(
      TRUE                             /* IN : Check FKs validated in BOTH (client/server)?                                                                                                                                                   */
     ,:SEA_BL_ACTN_RPTS.RPT_NBR        /* IN : Item value                                                                                                                                                                                     */
     ,:SEA_BL_ACTN_RPTS.RPT_DT         /* IN : Item value                                                                                                                                                                                     */
     ,:SEA_BL_ACTN_RPTS.RPT_TYPE_CD    /* IN : Item value                                                                                                                                                                                     */
     ,:SEA_BL_ACTN_RPTS.PORT_CD    );  /* IN : Item value                                                                                                                                                                                     */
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

#### SEA_BL_ACTN_RPTS · KEY-HELP

- Level: Block · Owner: `SEA_BL_ACTN_RPTS` · Execution hierarchy: default (Override) · Fire in query: true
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

#### SEA_BL_ACTN_RPTS · KEY-CLRBLK

- Level: Block · Owner: `SEA_BL_ACTN_RPTS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 10 total / 10 active (non-blank, non-comment)
- Built-ins: CLEAR_BLOCK, EXECUTE_QUERY, GET_BLOCK_PROPERTY
- Program units (form): ENABLE_NON_PAYMENT_FIELDS, ENABLE_PAYMENT_FIELDS
- Library / DB package calls: –

```plsql
BEGIN
 IF GET_BLOCK_PROPERTY('SEA_BL_ACTN_RPTS',INSERT_ALLOWED) = 'FALSE' THEN
  EXECUTE_QUERY(NO_VALIDATE);
 ELSE
  CLEAR_BLOCK(NO_VALIDATE);
 END IF;
 ENABLE_PAYMENT_FIELDS(FALSE);
 ENABLE_NON_PAYMENT_FIELDS(TRUE);
 :GLOBAL.PAYMENT_UPDATE := 0;
END;
```

#### SEA_BL_ACTN_RPTS · POST-INSERT

- Level: Block · Owner: `SEA_BL_ACTN_RPTS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 18 total / 18 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): ADJ_FUNS
- Library / DB package calls: HIJDATE.CUR_HIJ_DATE, INTRFACE.MAKE_BLOCK_FULL_OPERATION

```plsql
DECLARE
 ACTN_TYPE NUMBER;
 CURR_HIJ_DATE DATE;
BEGIN
 CURR_HIJ_DATE := HIJDATE.CUR_HIJ_DATE;
 IF :VSSL_BLS.PNLTY_STA = 1 THEN
  ACTN_TYPE := 10;
 ELSIF :VSSL_BLS.PNLTY_STA IN (2,3) THEN
  ACTN_TYPE := 11;
 END IF;
 INSERT INTO SEA_BL_ACTNS(PORT_CD,MFST_TYPE,MFST_NBR,MFST_DT,BL_SEQ,ACTN_CD,ACTN_DT,
                          RPT_NBR,RPT_DT,ACTN_NOTE,ACTN_RSN,CURR_BL_LOC,RPT_TYPE_CD,MFST_PORT_CD)
 VALUES(:PARAMETER.P_CURR_PORT_CD,:VSSL_BLS.MFST_TYPE,:VSSL_BLS.MFST_NBR,:VSSL_BLS.MFST_DT,
        :VSSL_BLS.BL_SEQ,ACTN_TYPE,CURR_HIJ_DATE,:SEA_BL_ACTN_RPTS.RPT_NBR,
        :SEA_BL_ACTN_RPTS.RPT_DT,NULL,NULL,NULL,:SEA_BL_ACTN_RPTS.RPT_TYPE_CD,:VSSL_BLS.PORT_CD2);
 INTRFACE.MAKE_BLOCK_FULL_OPERATION('SEA_BL_ACTN_RPTS',FALSE,TRUE,TRUE);
 ADJ_FUNS;
END;
```

#### SEA_BL_ACTN_RPTS · POST-UPDATE

- Level: Block · Owner: `SEA_BL_ACTN_RPTS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 8 total / 8 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): ADJ_FUNS, ENABLE_NON_PAYMENT_FIELDS, ENABLE_PAYMENT_FIELDS
- Library / DB package calls: INTRFACE.MAKE_BLOCK_QUERY_ONLY

```plsql
BEGIN
 ENABLE_PAYMENT_FIELDS(FALSE);
 ENABLE_NON_PAYMENT_FIELDS(TRUE);
 IF :SEA_BL_ACTN_RPTS.RPT_STA <> 1 THEN
  INTRFACE.MAKE_BLOCK_QUERY_ONLY('SEA_BL_ACTN_RPTS');
 END IF;
 ADJ_FUNS;
END;
```

#### SEA_BL_ACTN_RPTS · PRE-BLOCK

- Level: Block · Owner: `SEA_BL_ACTN_RPTS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 5 total / 5 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
 IF NVL(:VSSL_BLS.PNLTY_STA,0) = 0 THEN
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
END;
```

#### SEA_BL_ACTN_RPTS · PRE-DELETE

- Level: Block · Owner: `SEA_BL_ACTN_RPTS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 25 total / 25 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: ACTIVITY.ADD_ACTIVITY

```plsql
DECLARE
 ACTVY_TYPE NUMBER;
 ACTV_RET BOOLEAN;
 PKEY VARCHAR2(200);
BEGIN
 DELETE FROM SEA_BL_ACTNS WHERE PORT_CD = :SEA_BL_ACTN_RPTS.PORT_CD AND
                                RPT_NBR = :SEA_BL_ACTN_RPTS.RPT_NBR AND
                                RPT_DT = :SEA_BL_ACTN_RPTS.RPT_DT AND
                                RPT_TYPE_CD = :SEA_BL_ACTN_RPTS.RPT_TYPE_CD;
 IF :SEA_BL_ACTN_RPTS.RPT_TYPE_CD = 5 THEN
  ACTVY_TYPE := 16;
 ELSIF :SEA_BL_ACTN_RPTS.RPT_TYPE_CD = 6 THEN
  ACTVY_TYPE := 14;
 END IF;
 PKEY := :VSSL_BLS.PORT_CD2 || '!' || :VSSL_BLS.MFST_TYPE || '!' || :VSSL_BLS.MFST_NBR || '!' || :VSSL_BLS.MFST_DT || '!' || :VSSL_BLS.BL_SEQ;
 ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,4,ACTVY_TYPE,PKEY);
 IF ACTV_RET = FALSE THEN
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
 PKEY := :SEA_BL_ACTN_RPTS.PORT_CD || '!' || :SEA_BL_ACTN_RPTS.RPT_NBR || '!' || :SEA_BL_ACTN_RPTS.RPT_DT || '!' || :SEA_BL_ACTN_RPTS.RPT_TYPE_CD;
 ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,6,2,PKEY);
 IF ACTV_RET = FALSE THEN
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
END;
```

#### SEA_BL_ACTN_RPTS · PRE-INSERT

- Level: Block · Owner: `SEA_BL_ACTN_RPTS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 28 total / 24 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: ACTIVITY.ADD_ACTIVITY, GNRL.GET_SEQUENCE_VALUE

```plsql
DECLARE
 ACTVY_TYPE NUMBER;
 ACTV_RET BOOLEAN;
 PKEY VARCHAR2(200);
BEGIN
 SELECT --SEA_BL_RPT_SEQ.NEXTVAL 
 

GNRL.GET_SEQUENCE_VALUE (:PARAMETER.P_CURR_PORT_CD,'SEA_BL_RPT_SEQ')

 
 INTO :SEA_BL_ACTN_RPTS.RPT_NBR FROM DUAL;
 IF :SEA_BL_ACTN_RPTS.RPT_TYPE_CD = 5 THEN
  ACTVY_TYPE := 15;
 ELSIF :SEA_BL_ACTN_RPTS.RPT_TYPE_CD = 6 THEN
  ACTVY_TYPE := 13;
 END IF;
 PKEY := :VSSL_BLS.PORT_CD2 || '!' || :VSSL_BLS.MFST_TYPE || '!' || :VSSL_BLS.MFST_NBR || '!' || :VSSL_BLS.MFST_DT || '!' || :VSSL_BLS.BL_SEQ;
 ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,4,ACTVY_TYPE,PKEY);
 IF ACTV_RET = FALSE THEN
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
 PKEY := :SEA_BL_ACTN_RPTS.PORT_CD || '!' || :SEA_BL_ACTN_RPTS.RPT_NBR || '!' || :SEA_BL_ACTN_RPTS.RPT_DT || '!' || :SEA_BL_ACTN_RPTS.RPT_TYPE_CD;
 ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,6,1,PKEY);
 IF ACTV_RET = FALSE THEN
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
END;
```

#### SEA_BL_ACTN_RPTS · PRE-QUERY

- Level: Block · Owner: `SEA_BL_ACTN_RPTS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 18 total / 18 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
 SELECT SEA_BL_ACTNS.RPT_NBR,SEA_BL_ACTNS.RPT_DT,
        SEA_BL_ACTNS.PORT_CD,SEA_BL_ACTNS.RPT_TYPE_CD
 INTO :SEA_BL_ACTN_RPTS.RPT_NBR,:SEA_BL_ACTN_RPTS.RPT_DT,
      :SEA_BL_ACTN_RPTS.PORT_CD,:SEA_BL_ACTN_RPTS.RPT_TYPE_CD
 FROM VSSL_BLS,SEA_BL_ACTNS
 WHERE VSSL_BLS.PORT_CD = :VSSL_BLS.PORT_CD2 AND
       VSSL_BLS.MFST_NBR = :VSSL_BLS.MFST_NBR AND
       VSSL_BLS.MFST_DT = :VSSL_BLS.MFST_DT AND
       VSSL_BLS.MFST_TYPE = :VSSL_BLS.MFST_TYPE AND
       VSSL_BLS.BL_SEQ = :VSSL_BLS.BL_SEQ AND
       VSSL_BLS.PORT_CD = SEA_BL_ACTNS.MFST_PORT_CD AND
       VSSL_BLS.MFST_NBR = SEA_BL_ACTNS.MFST_NBR AND
       VSSL_BLS.MFST_DT = SEA_BL_ACTNS.MFST_DT AND
       VSSL_BLS.MFST_TYPE = SEA_BL_ACTNS.MFST_TYPE AND
       VSSL_BLS.BL_SEQ = SEA_BL_ACTNS.BL_SEQ AND
       SEA_BL_ACTNS.ACTN_CD IN (10,11);
END;
```

#### SEA_BL_ACTN_RPTS · PRE-UPDATE

- Level: Block · Owner: `SEA_BL_ACTN_RPTS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 52 total / 42 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: ACTIVITY.ADD_ACTIVITY, STR.DISPARBMSG

```plsql
DECLARE
 ACTV_RET BOOLEAN;
 PKEY VARCHAR2(200);
 RCPT_COUNT NUMBER;
BEGIN
 PKEY := :SEA_BL_ACTN_RPTS.PORT_CD || '!' || :SEA_BL_ACTN_RPTS.RPT_NBR || '!' || :SEA_BL_ACTN_RPTS.RPT_DT || '!' || :SEA_BL_ACTN_RPTS.RPT_TYPE_CD;
 IF :GLOBAL.PAYMENT_UPDATE = 1 THEN
  IF :SEA_BL_ACTN_RPTS.RCPT_NBR IS NULL THEN
   --MESSAGE('أدخل رقم الإيصال');
   --MESSAGE('أدخل رقم الإيصال');
   STR.DISPARBMSG(18,155,'INFORMATION');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  IF :SEA_BL_ACTN_RPTS.REV_DT IS NULL THEN
   --MESSAGE('أدخل تاريخ السداد');
   --MESSAGE('أدخل تاريخ السداد');
   STR.DISPARBMSG(18,160,'INFORMATION');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  IF :SEA_BL_ACTN_RPTS.BANK_CD IS NULL THEN
   --MESSAGE('أدخل رمز البنك');
   --MESSAGE('أدخل رمز البنك');
   STR.DISPARBMSG(18,165,'INFORMATION');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  IF :SEA_BL_ACTN_RPTS.BANK_BRNCH_CD IS NULL THEN
   --MESSAGE('أدخل رمز الفرع');
   --MESSAGE('أدخل رمز الفرع');
   STR.DISPARBMSG(18,170,'INFORMATION');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  SELECT COUNT(1) INTO RCPT_COUNT FROM DUAL WHERE EXISTS
  (SELECT PORT_CD FROM BANK_RCPTS WHERE
  PORT_CD = :SEA_BL_ACTN_RPTS.PORT_CD AND
  BANK_CD = :SEA_BL_ACTN_RPTS.BANK_CD AND
  BANK_BRNCH_CD = :SEA_BL_ACTN_RPTS.BANK_BRNCH_CD AND
  REV_DT = :SEA_BL_ACTN_RPTS.REV_DT AND
  RCPT_NBR = :SEA_BL_ACTN_RPTS.RCPT_NBR);
  IF RCPT_COUNT = 0 THEN
   --MESSAGE('لم يصدر ايصال بهذا الرقم  من هذا البنك');
   --MESSAGE('لم يصدر ايصال بهذا الرقم  من هذا البنك');
   STR.DISPARBMSG(18,3,'ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,6,5,PKEY);
  IF ACTV_RET = FALSE THEN
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  :SEA_BL_ACTN_RPTS.RPT_STA := 3;
  :GLOBAL.PAYMENT_UPDATE := 0;
 END IF;
END;
```

#### SEA_BL_ACTN_RPTS · WHEN-NEW-RECORD-INSTANCE

- Level: Block · Owner: `SEA_BL_ACTN_RPTS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 23 total / 23 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): ADJ_FUNS, ENABLE_NON_PAYMENT_FIELDS, ENABLE_PAYMENT_FIELDS
- Library / DB package calls: HIJDATE.CUR_HIJ_DATE

```plsql
DECLARE
 RPT_TYPE NUMBER;
BEGIN
 IF :SYSTEM.RECORD_STATUS IN ('NEW','INSERT') THEN
  IF :VSSL_BLS.PNLTY_STA = 1 THEN
   RPT_TYPE := 5;
  ELSIF :VSSL_BLS.PNLTY_STA IN (2,3) THEN
   RPT_TYPE := 6;
  END IF;
  :SEA_BL_ACTN_RPTS.RPT_STA := 1;
  :SEA_BL_ACTN_RPTS.RPT_DT := HIJDATE.CUR_HIJ_DATE;
  :SEA_BL_ACTN_RPTS.RPT_TYPE_CD := RPT_TYPE;
  :SEA_BL_ACTN_RPTS.PORT_CD := :PARAMETER.P_CURR_PORT_CD;
  :SEA_BL_ACTN_RPTS.RESPONS_COMMTE_CD := 4;
  ENABLE_PAYMENT_FIELDS(FALSE);
  ENABLE_NON_PAYMENT_FIELDS(TRUE);
 END IF;
 IF :SEA_BL_ACTN_RPTS.L_SRT_RPT_TYPE_DESC IS NULL THEN
  SELECT RPT_TYPE_DESC INTO :SEA_BL_ACTN_RPTS.L_SRT_RPT_TYPE_DESC
  FROM SEA_RPT_TYPES WHERE RPT_TYPE_CD = :SEA_BL_ACTN_RPTS.RPT_TYPE_CD;
 END IF;
 ADJ_FUNS;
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

#### VSSL_BLS.PORT_CD2 · KEY-LISTVAL

- Level: Item · Owner: `VSSL_BLS.PORT_CD2` · Execution hierarchy: default (Override)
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

#### VSSL_BLS.PORT_CD2 · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `VSSL_BLS.PORT_CD2` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 50 total / 45 active (non-blank, non-comment)
- Built-ins: NAME_IN, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CGFK$CHK_VSSL_BLS_VB_BO_FK, CGFK$CHK_VSSL_BLS_VB_VM_FK
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.PUSH, STR.DISPARBMSG

```plsql
DECLARE
 PORT_COUNT NUMBER := 0;
BEGIN
 SELECT COUNT(PORT_CD) INTO PORT_COUNT FROM SD_PORTS WHERE PORT_CD = :VSSL_BLS.PORT_CD2 AND PORT_STATUS = 1;
 IF PORT_COUNT = 0 THEN
  STR.DISPARBMSG(18,200,'ERROR');
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
END;
/* CGFK$VALDIDATE_FK_OVF */
/* Check that foreign key value exists in referenced table */
BEGIN
  IF (name_in('VSSL_BLS.PORT_CD2') IS NOT NULL AND name_in('VSSL_BLS.MFST_NBR') IS NOT NULL AND name_in('VSSL_BLS.MFST_DT') IS NOT NULL AND name_in('VSSL_BLS.MFST_TYPE') IS NOT NULL) THEN
    BEGIN
      CGFK$CHK_VSSL_BLS_VB_VM_FK(
        :VSSL_BLS.PORT_NAME    /* MOD: Value in Item :VSSL_BLS.PORT_NAME.                                                                                                                                                                     */
       ,:VSSL_BLS.MFST_NBR     /* IN : Value in Item :VSSL_BLS.MFST_NBR.                                                                                                                                                                      */
       ,:VSSL_BLS.MFST_TYPE    /* IN : Value in Item :VSSL_BLS.MFST_TYPE.                                                                                                                                                                     */
       ,:VSSL_BLS.PORT_CD2     /* IN : Value in Item :VSSL_BLS.PORT_CD2.                                                                                                                                                                      */
       ,:VSSL_BLS.MFST_DT  );  /* IN : Value in Item :VSSL_BLS.MFST_DT.                                                                                                                                                                       */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('رقم المانفيست غير صحيح', 'W', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
  IF (name_in('VSSL_BLS.PORT_CD2') IS NOT NULL AND name_in('VSSL_BLS.MFST_NBR') IS NOT NULL AND name_in('VSSL_BLS.MFST_DT') IS NOT NULL AND name_in('VSSL_BLS.MFST_TYPE') IS NOT NULL AND name_in('VSSL_BLS.OWNER_NBR2') IS NOT NULL) THEN
    BEGIN
      CGFK$CHK_VSSL_BLS_VB_BO_FK(
        :VSSL_BLS.OWNER_NAME    /* MOD: Value in Item :VSSL_BLS.OWNER_NAME.                                                                                                                                                                   */
       ,:VSSL_BLS.OWNER_NBR2    /* IN : Value in Item :VSSL_BLS.OWNER_NBR2.                                                                                                                                                                   */
       ,:VSSL_BLS.MFST_TYPE     /* IN : Value in Item :VSSL_BLS.MFST_TYPE.                                                                                                                                                                    */
       ,:VSSL_BLS.MFST_DT       /* IN : Value in Item :VSSL_BLS.MFST_DT.                                                                                                                                                                      */
       ,:VSSL_BLS.MFST_NBR      /* IN : Value in Item :VSSL_BLS.MFST_NBR.                                                                                                                                                                     */
       ,:VSSL_BLS.PORT_CD2  );  /* IN : Value in Item :VSSL_BLS.PORT_CD2.                                                                                                                                                                     */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('لا يوجد مالك بوليصة بهذا الرقم ضمن المانفيست الحالي', 'W', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
END;

/* CGUV$CHK_KEYS_ON_VAL_FLD_MODIFIED */
/* Check item value against unique or primary key */
BEGIN
NULL;
END;
```

#### VSSL_BLS.PORT_NAME · KEY-LISTVAL

- Level: Item · Owner: `VSSL_BLS.PORT_NAME` · Execution hierarchy: default (Override)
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

#### VSSL_BLS.MFST_NBR · KEY-LISTVAL

- Level: Item · Owner: `VSSL_BLS.MFST_NBR` · Execution hierarchy: default (Override)
- Lines: 43 total / 41 active (non-blank, non-comment)
- Built-ins: GET_BLOCK_PROPERTY, GET_ITEM_PROPERTY, GET_RECORD_PROPERTY, GO_ITEM, SET_ITEM_PROPERTY, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CALL_MFST_LOV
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
 CALL_MFST_LOV;
 IF :GLOBAL.MFST_NBR IS NOT NULL THEN
  :VSSL_BLS.MFST_NBR := :GLOBAL.MFST_NBR;
  :VSSL_BLS.MFST_DT  := :GLOBAL.MFST_DT;
  SET_ITEM_PROPERTY('VSSL_BLS.MFST_NBR',ITEM_IS_VALID,PROPERTY_TRUE);
  GO_ITEM('VSSL_BLS.BL_SEQ');
 END IF;
END;
```

#### VSSL_BLS.MFST_NBR · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `VSSL_BLS.MFST_NBR` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 61 total / 56 active (non-blank, non-comment)
- Built-ins: NAME_IN, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CALL_MFST_LOV, CGFK$CHK_VSSL_BLS_VB_BO_FK, CGFK$CHK_VSSL_BLS_VB_VM_FK
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.PUSH, STR.DISPARBMSG

```plsql
DECLARE
 MFST_COUNT NUMBER := 0;
BEGIN
 SELECT COUNT(MFST_NBR) INTO MFST_COUNT FROM VSSL_MFSTS WHERE PORT_CD = :VSSL_BLS.PORT_CD2 AND MFST_TYPE = 1 AND MFST_NBR = :VSSL_BLS.MFST_NBR;
 IF MFST_COUNT = 0 THEN
  STR.DISPARBMSG(18,205,'ERROR');
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
 IF MFST_COUNT > 1 THEN
  CALL_MFST_LOV;
  IF :GLOBAL.MFST_NBR IS NOT NULL THEN
   :VSSL_BLS.MFST_NBR := :GLOBAL.MFST_NBR;
   :VSSL_BLS.MFST_DT  := :GLOBAL.MFST_DT;
  ELSE
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
 ELSE
  SELECT MFST_DT INTO :VSSL_BLS.MFST_DT FROM VSSL_MFSTS WHERE PORT_CD = :VSSL_BLS.PORT_CD2 AND MFST_TYPE = 1 AND MFST_NBR = :VSSL_BLS.MFST_NBR;
 END IF;
END;
/* CGFK$VALDIDATE_FK_OVF */
/* Check that foreign key value exists in referenced table */
BEGIN
  IF (name_in('VSSL_BLS.PORT_CD2') IS NOT NULL AND name_in('VSSL_BLS.MFST_NBR') IS NOT NULL AND name_in('VSSL_BLS.MFST_DT') IS NOT NULL AND name_in('VSSL_BLS.MFST_TYPE') IS NOT NULL) THEN
    BEGIN
      CGFK$CHK_VSSL_BLS_VB_VM_FK(
        :VSSL_BLS.PORT_NAME    /* MOD: Value in Item :VSSL_BLS.PORT_NAME.                                                                                                                                                                     */
       ,:VSSL_BLS.MFST_NBR     /* IN : Value in Item :VSSL_BLS.MFST_NBR.                                                                                                                                                                      */
       ,:VSSL_BLS.MFST_TYPE    /* IN : Value in Item :VSSL_BLS.MFST_TYPE.                                                                                                                                                                     */
       ,:VSSL_BLS.PORT_CD2     /* IN : Value in Item :VSSL_BLS.PORT_CD2.                                                                                                                                                                      */
       ,:VSSL_BLS.MFST_DT  );  /* IN : Value in Item :VSSL_BLS.MFST_DT.                                                                                                                                                                       */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('رقم المانفيست غير صحيح', 'W', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
  IF (name_in('VSSL_BLS.PORT_CD2') IS NOT NULL AND name_in('VSSL_BLS.MFST_NBR') IS NOT NULL AND name_in('VSSL_BLS.MFST_DT') IS NOT NULL AND name_in('VSSL_BLS.MFST_TYPE') IS NOT NULL AND name_in('VSSL_BLS.OWNER_NBR2') IS NOT NULL) THEN
    BEGIN
      CGFK$CHK_VSSL_BLS_VB_BO_FK(
        :VSSL_BLS.OWNER_NAME    /* MOD: Value in Item :VSSL_BLS.OWNER_NAME.                                                                                                                                                                   */
       ,:VSSL_BLS.OWNER_NBR2    /* IN : Value in Item :VSSL_BLS.OWNER_NBR2.                                                                                                                                                                   */
       ,:VSSL_BLS.MFST_TYPE     /* IN : Value in Item :VSSL_BLS.MFST_TYPE.                                                                                                                                                                    */
       ,:VSSL_BLS.MFST_DT       /* IN : Value in Item :VSSL_BLS.MFST_DT.                                                                                                                                                                      */
       ,:VSSL_BLS.MFST_NBR      /* IN : Value in Item :VSSL_BLS.MFST_NBR.                                                                                                                                                                     */
       ,:VSSL_BLS.PORT_CD2  );  /* IN : Value in Item :VSSL_BLS.PORT_CD2.                                                                                                                                                                     */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('لا يوجد مالك بوليصة بهذا الرقم ضمن المانفيست الحالي', 'W', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
END;

/* CGUV$CHK_KEYS_ON_VAL_FLD_MODIFIED */
/* Check item value against unique or primary key */
BEGIN
NULL;
END;
```

#### VSSL_BLS.MFST_NBR · WHEN-NEW-ITEM-INSTANCE

- Level: Item · Owner: `VSSL_BLS.MFST_NBR` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 3 total / 3 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: INTRFACE.MAKE_FIELD_ENTRABLE

```plsql
BEGIN
 intrface.Make_Field_Entrable('VSSL_BLS.BL_SHPMT_GNRL_DESC',FALSE);
END;
```

#### VSSL_BLS.MFST_LOV_BUT · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `VSSL_BLS.MFST_LOV_BUT` · Execution hierarchy: default (Override)
- Lines: 7 total / 5 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
NULL;

BEGIN
 GO_ITEM('VSSL_BLS.MFST_NBR');
 DO_KEY('LIST_VALUES');
END;
```

#### VSSL_BLS.MFST_DT · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `VSSL_BLS.MFST_DT` · Execution hierarchy: default (Override)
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

#### VSSL_BLS.BL_SEQ · KEY-LISTVAL

- Level: Item · Owner: `VSSL_BLS.BL_SEQ` · Execution hierarchy: default (Override)
- Lines: 47 total / 45 active (non-blank, non-comment)
- Built-ins: EXECUTE_QUERY, GET_BLOCK_PROPERTY, GET_ITEM_PROPERTY, GET_RECORD_PROPERTY, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CALL_BLS_LOV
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
 CALL_BLS_LOV;
 IF :GLOBAL.BL_SEQ IS NOT NULL THEN
  :VSSL_BLS.BL_SEQ := :GLOBAL.BL_SEQ;
  :GLOBAL.PORT_CD := :VSSL_BLS.PORT_CD2;
  :GLOBAL.MFST_TYPE := :VSSL_BLS.MFST_TYPE;
  :GLOBAL.MFST_NBR := :VSSL_BLS.MFST_NBR;
  :GLOBAL.MFST_DT := :VSSL_BLS.MFST_DT;
  :GLOBAL.BL_SEQ := :VSSL_BLS.BL_SEQ;
  :GLOBAL.EXEC_QUERY_NOW := 1;
  EXECUTE_QUERY(NO_VALIDATE);
 END IF;
END;
```

#### VSSL_BLS.BL_SEQ · WHEN-NEW-ITEM-INSTANCE

- Level: Item · Owner: `VSSL_BLS.BL_SEQ` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 3 total / 3 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: INTRFACE.MAKE_FIELD_ENTRABLE

```plsql
BEGIN
 intrface.Make_Field_Entrable('VSSL_BLS.BL_SHPMT_GNRL_DESC',FALSE);
END;
```

#### VSSL_BLS.BL_SEQ · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `VSSL_BLS.BL_SEQ` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 20 total / 20 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: INTRFACE.MAKE_FIELD_ENTRABLE, STR.DISPARBMSG

```plsql
DECLARE
 BL_COUNT NUMBER;
BEGIN
 SELECT COUNT(BL_SEQ) INTO BL_COUNT FROM VSSL_BLS
 WHERE PORT_CD = :VSSL_BLS.PORT_CD2 AND MFST_TYPE = :VSSL_BLS.MFST_TYPE
 AND MFST_NBR = :VSSL_BLS.MFST_NBR AND MFST_DT = :VSSL_BLS.MFST_DT
 AND BL_SEQ = :VSSL_BLS.BL_SEQ;
 IF BL_COUNT = 0 THEN
  STR.DISPARBMSG(18,210,'ERROR');
  RAISE FORM_TRIGGER_FAILURE;
 ELSE
  :GLOBAL.PORT_CD := :VSSL_BLS.PORT_CD2;
  :GLOBAL.MFST_TYPE := :VSSL_BLS.MFST_TYPE;
  :GLOBAL.MFST_NBR := :VSSL_BLS.MFST_NBR;
  :GLOBAL.MFST_DT := :VSSL_BLS.MFST_DT;
  :GLOBAL.BL_SEQ := :VSSL_BLS.BL_SEQ;
  :GLOBAL.EXEC_QUERY_NOW := 1;
  intrface.Make_Field_Entrable('VSSL_BLS.BL_SHPMT_GNRL_DESC',TRUE);
 END IF;
END;
```

#### VSSL_BLS.BL_LOV_BUT · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `VSSL_BLS.BL_LOV_BUT` · Execution hierarchy: default (Override)
- Lines: 7 total / 5 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
NULL;

BEGIN
 GO_ITEM('VSSL_BLS.BL_SEQ');
 DO_KEY('LIST_VALUES');
END;
```

#### VSSL_BLS.BL_NBR · KEY-LISTVAL

- Level: Item · Owner: `VSSL_BLS.BL_NBR` · Execution hierarchy: default (Override)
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

#### VSSL_BLS.BL_SHPMT_GNRL_DESC · KEY-LISTVAL

- Level: Item · Owner: `VSSL_BLS.BL_SHPMT_GNRL_DESC` · Execution hierarchy: default (Override)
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

#### VSSL_BLS.BL_SHPMT_GNRL_DESC · WHEN-NEW-ITEM-INSTANCE

- Level: Item · Owner: `VSSL_BLS.BL_SHPMT_GNRL_DESC` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 6 total / 6 active (non-blank, non-comment)
- Built-ins: EXECUTE_QUERY
- Program units (form): –
- Library / DB package calls: INTRFACE.MAKE_FIELD_ENTRABLE

```plsql
BEGIN
 IF :GLOBAL.EXEC_QUERY_NOW = 1 THEN
  EXECUTE_QUERY(NO_VALIDATE);
 END IF;
 intrface.Make_Field_Entrable('VSSL_BLS.BL_SHPMT_GNRL_DESC',FALSE);
END;
```

#### VSSL_BLS.SHPG_AGNT_NBR2 · KEY-LISTVAL

- Level: Item · Owner: `VSSL_BLS.SHPG_AGNT_NBR2` · Execution hierarchy: default (Override)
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

#### VSSL_BLS.AGNT_ARBC_NAME · KEY-LISTVAL

- Level: Item · Owner: `VSSL_BLS.AGNT_ARBC_NAME` · Execution hierarchy: default (Override)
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

#### VSSL_BLS.OWNER_NBR2 · KEY-LISTVAL

- Level: Item · Owner: `VSSL_BLS.OWNER_NBR2` · Execution hierarchy: default (Override)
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

#### VSSL_BLS.OWNER_NAME · KEY-LISTVAL

- Level: Item · Owner: `VSSL_BLS.OWNER_NAME` · Execution hierarchy: default (Override)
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

#### SEA_BL_ACTN_RPTS.RPT_NBR · KEY-LISTVAL

- Level: Item · Owner: `SEA_BL_ACTN_RPTS.RPT_NBR` · Execution hierarchy: default (Override)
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

#### SEA_BL_ACTN_RPTS.RPT_DT · KEY-LISTVAL

- Level: Item · Owner: `SEA_BL_ACTN_RPTS.RPT_DT` · Execution hierarchy: default (Override)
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

#### SEA_BL_ACTN_RPTS.RPT_DT · KEY-F4

- Level: Item · Owner: `SEA_BL_ACTN_RPTS.RPT_DT` · Execution hierarchy: default (Override)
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

#### SEA_BL_ACTN_RPTS.RPT_DT · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `SEA_BL_ACTN_RPTS.RPT_DT` · Execution hierarchy: default (Override)
- Lines: 23 total / 18 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: HIJDATE.VALID_HIJ_DATE, STR.DISPARBMSG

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
 IF :SEA_BL_ACTN_RPTS.RPT_DT > HIJDATE.CUR_HIJ_DATE THEN
  --MESSAGE('تاريخ المحضر لا يجب أن يكون مستقبلا');
  --MESSAGE('تاريخ المحضر لا يجب أن يكون مستقبلا');
  STR.DISPARBMSG(18,175,'ERROR');
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
END;
```

#### SEA_BL_ACTN_RPTS.L_SRT_RPT_TYPE_DESC · KEY-LISTVAL

- Level: Item · Owner: `SEA_BL_ACTN_RPTS.L_SRT_RPT_TYPE_DESC` · Execution hierarchy: default (Override)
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

#### SEA_BL_ACTN_RPTS.RPT_TYPE_CD · KEY-LISTVAL

- Level: Item · Owner: `SEA_BL_ACTN_RPTS.RPT_TYPE_CD` · Execution hierarchy: default (Override)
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

#### SEA_BL_ACTN_RPTS.RESPONS_COMMTE_CD · KEY-LISTVAL

- Level: Item · Owner: `SEA_BL_ACTN_RPTS.RESPONS_COMMTE_CD` · Execution hierarchy: default (Override)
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

#### SEA_BL_ACTN_RPTS.RPT_NOTE · KEY-LISTVAL

- Level: Item · Owner: `SEA_BL_ACTN_RPTS.RPT_NOTE` · Execution hierarchy: default (Override)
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

#### SEA_BL_ACTN_RPTS.PNLTY_FEES · KEY-LISTVAL

- Level: Item · Owner: `SEA_BL_ACTN_RPTS.PNLTY_FEES` · Execution hierarchy: default (Override)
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

#### SEA_BL_ACTN_RPTS.PNLTY_FEES · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `SEA_BL_ACTN_RPTS.PNLTY_FEES` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 8 total / 6 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: STR.DISPARBMSG

```plsql
BEGIN
 IF NVL(:SEA_BL_ACTN_RPTS.PNLTY_FEES,0) < 0 THEN
  --MESSAGE('ينبغي أن تكون قيمة الغرامة أكبر من الصفر');
  --MESSAGE('ينبغي أن تكون قيمة الغرامة أكبر من الصفر');
  STR.DISPARBMSG(18,1,'ERROR');
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
END;
```

#### SEA_BL_ACTN_RPTS.RPT_STA · KEY-LISTVAL

- Level: Item · Owner: `SEA_BL_ACTN_RPTS.RPT_STA` · Execution hierarchy: default (Override)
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

#### SEA_BL_ACTN_RPTS.RCPT_NBR · KEY-LISTVAL

- Level: Item · Owner: `SEA_BL_ACTN_RPTS.RCPT_NBR` · Execution hierarchy: default (Override)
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

#### SEA_BL_ACTN_RPTS.RCPT_NBR · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `SEA_BL_ACTN_RPTS.RCPT_NBR` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 5 total / 3 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGFK$VALDIDATE_FK_OVF_MODIFIED */
/* Check that foreign key value exists in referenced table */
BEGIN
NULL;
END;
```

#### SEA_BL_ACTN_RPTS.REV_DT · KEY-LISTVAL

- Level: Item · Owner: `SEA_BL_ACTN_RPTS.REV_DT` · Execution hierarchy: default (Override)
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

#### SEA_BL_ACTN_RPTS.REV_DT · KEY-F4

- Level: Item · Owner: `SEA_BL_ACTN_RPTS.REV_DT` · Execution hierarchy: default (Override)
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

#### SEA_BL_ACTN_RPTS.REV_DT · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `SEA_BL_ACTN_RPTS.REV_DT` · Execution hierarchy: default (Override)
- Lines: 39 total / 30 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: HIJDATE.COMPARE_HIJ_DATES, HIJDATE.VALID_HIJ_DATE, STR.DISPARBMSG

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

DECLARE
 COMPARISON NUMBER;
BEGIN
 IF :SEA_BL_ACTN_RPTS.REV_DT > HIJDATE.CUR_HIJ_DATE THEN
  --MESSAGE('تاريخ الإيصال لا يجب أن يكون مستقبلا');
  --MESSAGE('تاريخ الإيصال لا يجب أن يكون مستقبلا');
  STR.DISPARBMSG(18,180,'ERROR');
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
 IF :SEA_BL_ACTN_RPTS.REV_DT IS NOT NULL THEN
  COMPARISON := HIJDATE.COMPARE_HIJ_DATES(:SEA_BL_ACTN_RPTS.RPT_DT,:SEA_BL_ACTN_RPTS.REV_DT);
  IF COMPARISON > 0 THEN
   --MESSAGE('تاريخ السداد ينبغى أن يكون لاحقا لتاريخ المحضر');
   --MESSAGE('تاريخ السداد ينبغى أن يكون لاحقا لتاريخ المحضر');
   STR.DISPARBMSG(18,185,'ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
 END IF;
END;
/* CGFK$VALDIDATE_FK_OVF_MODIFIED */
/* Check that foreign key value exists in referenced table */
BEGIN
NULL;
END;
```

#### SEA_BL_ACTN_RPTS.RCPT_TYPE · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `SEA_BL_ACTN_RPTS.RCPT_TYPE` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 26 total / 24 active (non-blank, non-comment)
- Built-ins: NAME_IN
- Program units (form): CGFK$CHK_SEA_BL_ACTN_RPTS_S3
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.PUSH

```plsql
/* CGFK$VALDIDATE_FK_OVF */
/* Check that foreign key value exists in referenced table */
BEGIN
  IF (    name_in('SEA_BL_ACTN_RPTS.RCPT_NBR') IS NOT NULL
      AND name_in('SEA_BL_ACTN_RPTS.REV_DT') IS NOT NULL
      AND name_in('SEA_BL_ACTN_RPTS.RCPT_TYPE') IS NOT NULL
      AND name_in('SEA_BL_ACTN_RPTS.PORT_CD') IS NOT NULL
      AND name_in('SEA_BL_ACTN_RPTS.BANK_CD') IS NOT NULL
      AND name_in('SEA_BL_ACTN_RPTS.BANK_BRNCH_CD') IS NOT NULL) THEN
    BEGIN
      CGFK$CHK_SEA_BL_ACTN_RPTS_S3(
        :SEA_BL_ACTN_RPTS.L_BBC_BANK_BRNCH_NAME    /* MOD: Value in Item :SEA_BL_ACTN_RPTS.L_BBC_BANK_BRNCH_NAME.                                                                                                                             */
       ,:SEA_BL_ACTN_RPTS.BANK_CD                  /* IN : Value in Item :SEA_BL_ACTN_RPTS.BANK_CD.                                                                                                                                           */
       ,:SEA_BL_ACTN_RPTS.BANK_BRNCH_CD            /* IN : Value in Item :SEA_BL_ACTN_RPTS.BANK_BRNCH_CD.                                                                                                                                     */
       ,:SEA_BL_ACTN_RPTS.RCPT_NBR                 /* IN : Value in Item :SEA_BL_ACTN_RPTS.RCPT_NBR.                                                                                                                                          */
       ,:SEA_BL_ACTN_RPTS.RCPT_TYPE                /* IN : Value in Item :SEA_BL_ACTN_RPTS.RCPT_TYPE.                                                                                                                                         */
       ,:SEA_BL_ACTN_RPTS.PORT_CD                  /* IN : Value in Item :SEA_BL_ACTN_RPTS.PORT_CD.                                                                                                                                           */
       ,:SEA_BL_ACTN_RPTS.REV_DT               );  /* IN : Value in Item :SEA_BL_ACTN_RPTS.REV_DT.                                                                                                                                            */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('لم يصدر ايصال بهذا الرقم  من هذا البنك', 'W', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
END;
```

#### SEA_BL_ACTN_RPTS.PORT_CD · KEY-LISTVAL

- Level: Item · Owner: `SEA_BL_ACTN_RPTS.PORT_CD` · Execution hierarchy: default (Override)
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

#### SEA_BL_ACTN_RPTS.BANK_CD · KEY-LISTVAL

- Level: Item · Owner: `SEA_BL_ACTN_RPTS.BANK_CD` · Execution hierarchy: default (Override)
- Lines: 43 total / 41 active (non-blank, non-comment)
- Built-ins: GET_BLOCK_PROPERTY, GET_ITEM_PROPERTY, GET_RECORD_PROPERTY, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CALL_BANK_LOV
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
 CALL_BANK_LOV;
 IF :GLOBAL.BANK_CD IS NOT NULL THEN
  :SEA_BL_ACTN_RPTS.BANK_CD := :GLOBAL.BANK_CD;
  :SEA_BL_ACTN_RPTS.BANK_BRNCH_CD := :GLOBAL.BANK_BRNCH_CD;
  :SEA_BL_ACTN_RPTS.BANK_NAME := :GLOBAL.BANK_NAME;
  :SEA_BL_ACTN_RPTS.L_BBC_BANK_BRNCH_NAME := :GLOBAL.BANK_BRNCH_NAME;
 END IF;
END;
```

#### SEA_BL_ACTN_RPTS.BANK_CD · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `SEA_BL_ACTN_RPTS.BANK_CD` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 18 total / 16 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): CALL_BANK_LOV
- Library / DB package calls: –

```plsql
BEGIN
 IF :SEA_BL_ACTN_RPTS.RCPT_NBR IS NOT NULL OR :SEA_BL_ACTN_RPTS.REV_DT IS NOT NULL THEN
  IF :SEA_BL_ACTN_RPTS.BANK_BRNCH_CD IS NULL THEN
   CALL_BANK_LOV;
   IF :GLOBAL.BANK_CD IS NOT NULL THEN
    :SEA_BL_ACTN_RPTS.BANK_CD := :GLOBAL.BANK_CD;
    :SEA_BL_ACTN_RPTS.BANK_BRNCH_CD := :GLOBAL.BANK_BRNCH_CD;
    :SEA_BL_ACTN_RPTS.BANK_NAME := :GLOBAL.BANK_NAME;
    :SEA_BL_ACTN_RPTS.L_BBC_BANK_BRNCH_NAME := :GLOBAL.BANK_BRNCH_NAME;
   END IF;
  END IF;
 END IF;
END;
/* CGFK$VALDIDATE_FK_OVF_MODIFIED */
/* Check that foreign key value exists in referenced table */
BEGIN
NULL;
END;
```

#### SEA_BL_ACTN_RPTS.BANK_CD · WHEN-NEW-ITEM-INSTANCE

- Level: Item · Owner: `SEA_BL_ACTN_RPTS.BANK_CD` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 12 total / 12 active (non-blank, non-comment)
- Built-ins: GET_ITEM_PROPERTY, SET_ITEM_PROPERTY
- Program units (form): CALL_BANK_LOV
- Library / DB package calls: –

```plsql
BEGIN
 IF GET_ITEM_PROPERTY('SEA_BL_ACTN_RPTS.BANK_CD',ITEM_IS_VALID) = 'FALSE' THEN
  CALL_BANK_LOV;
  IF :GLOBAL.BANK_CD IS NOT NULL THEN
   :SEA_BL_ACTN_RPTS.BANK_CD := :GLOBAL.BANK_CD;
   :SEA_BL_ACTN_RPTS.BANK_BRNCH_CD := :GLOBAL.BANK_BRNCH_CD;
   :SEA_BL_ACTN_RPTS.BANK_NAME := :GLOBAL.BANK_NAME;
   :SEA_BL_ACTN_RPTS.L_BBC_BANK_BRNCH_NAME := :GLOBAL.BANK_BRNCH_NAME;
   SET_ITEM_PROPERTY('SEA_BL_ACTN_RPTS.BANK_CD',ITEM_IS_VALID,PROPERTY_TRUE);
  END IF;
 END IF;
END;
```

#### SEA_BL_ACTN_RPTS.NEW_BANK_LOV_BUT · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `SEA_BL_ACTN_RPTS.NEW_BANK_LOV_BUT` · Execution hierarchy: default (Override)
- Lines: 21 total / 16 active (non-blank, non-comment)
- Built-ins: FORM_SUCCESS
- Program units (form): CALL_BANK_LOV
- Library / DB package calls: DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
NULL;

BEGIN
 CALL_BANK_LOV;
 IF :GLOBAL.BANK_CD IS NOT NULL THEN
  :SEA_BL_ACTN_RPTS.BANK_CD := :GLOBAL.BANK_CD;
  :SEA_BL_ACTN_RPTS.BANK_BRNCH_CD := :GLOBAL.BANK_BRNCH_CD;
  :SEA_BL_ACTN_RPTS.BANK_NAME := :GLOBAL.BANK_NAME;
  :SEA_BL_ACTN_RPTS.L_BBC_BANK_BRNCH_NAME := :GLOBAL.BANK_BRNCH_NAME;
 END IF;
END;
/* CGBG$WHEN_BUTTON_PRESSED */
/* Perfoming Procedure/Call */
BEGIN

  IF NOT form_success THEN
    Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(16, 'PL/SQL held against Button failed to execute'), 'E', 'OFG', 16);
    Des$Form_errors.RAISE_FAILURE;
  END IF;
END;
```

#### SEA_BL_ACTN_RPTS.BANK_NAME · KEY-LISTVAL

- Level: Item · Owner: `SEA_BL_ACTN_RPTS.BANK_NAME` · Execution hierarchy: default (Override)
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

#### SEA_BL_ACTN_RPTS.BANK_BRNCH_CD · KEY-LISTVAL

- Level: Item · Owner: `SEA_BL_ACTN_RPTS.BANK_BRNCH_CD` · Execution hierarchy: default (Override)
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

#### SEA_BL_ACTN_RPTS.L_BBC_BANK_BRNCH_NAME · KEY-LISTVAL

- Level: Item · Owner: `SEA_BL_ACTN_RPTS.L_BBC_BANK_BRNCH_NAME` · Execution hierarchy: default (Override)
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
| CGFK$VSSL_BLS_PORT_CD2 | Valid values for رمـــــــز الجمرك | CGFK$VSSL_BLS_PORT_CD2 | PORT_CD2 → VSSL_BLS.PORT_CD2; MFST_NBR → VSSL_BLS.MFST_NBR; MFST_DT → VSSL_BLS.MFST_DT; MFST_TYPE → VSSL_BLS.MFST_TYPE; OWNER_NBR2 → VSSL_BLS.OWNER_NBR2; OWNER_NAME → VSSL_BLS.OWNER_NAME | VSSL_BLS.PORT_CD2 | not in XML (item property `ValidateFromList` absent → default/OLB) | default/OLB |
| CGFK$SEA_BL_ACTN_RPTS_RCPT_NBR | Valid values for ايصـــــال السداد | CGFK$SEA_BL_ACTN_RPTS_RCPT_NBR | RCPT_NBR → SEA_BL_ACTN_RPTS.RCPT_NBR | SEA_BL_ACTN_RPTS.RCPT_NBR | not in XML (item property `ValidateFromList` absent → default/OLB) | default/OLB |

### 7.1 Record groups

#### CGFK$VSSL_BLS_PORT_CD2
- Type: Query · Attached to LOV: yes
- Columns: PORT_CD2 Number(3), MFST_NBR Number(6), MFST_DT Date(0), MFST_TYPE Number(1), OWNER_NBR2 Number(4), OWNER_NAME (200)

```sql
SELECT BO.PORT_CD  PORT_CD2  /* CG$FK */
      ,BO.MFST_NBR  MFST_NBR
      ,BO.MFST_DT  MFST_DT
      ,BO.MFST_TYPE  MFST_TYPE
      ,BO.OWNER_NBR  OWNER_NBR2
      ,BO.OWNER_NAME  OWNER_NAME
FROM   BL_OWNERS BO
```


#### CGFK$SEA_BL_ACTN_RPTS_RCPT_NBR
- Type: Query · Attached to LOV: yes
- Columns: RCPT_NBR Number(10)

```sql
SELECT L_BR.RCPT_NBR  RCPT_NBR  /* CG$FK */
      ,L_BR.PORT_CD  PORT_CD
      ,L_BR.REV_DT  REV_DT
      ,L_BR.RCPT_TYPE  RCPT_TYPE
      ,L_BR.BANK_CD  BANK_CD
      ,L_BR.BANK_BRNCH_CD  BANK_BRNCH_CD
      ,L_BBC.BANK_BRNCH_NAME  L_BBC_BANK_BRNCH_NAME
FROM   BANK_RCPTS L_BR
      ,BANK_BRNCHS L_BBC
WHERE  L_BBC.BANK_BRNCH_CD (+) = L_BR.CHECK_BRNCH_CD
AND    L_BBC.BANK_CD (+) = L_BR.CHECK_BANK_CD
```



## 8. Canvases & Windows

| Canvas | Type | Window | Size (W×H) | Viewport | Tab pages | Items shown | Subclassed from |
|---|---|---|---|---|---|---|---|
| LSIDE | Content (default) / OLB | default/OLB | – | – | – | 0: – | CIC_OLB.olb:LSIDE |
| EDI_MSG | Content (default) / OLB | default/OLB | – | – | – | 0: – | CIC_OLB.olb:EDI_MSG |
| TITLE | Content (default) / OLB | default/OLB | – | – | – | 0: – | CIC_OLB.olb:TITLE |
| TOOLBAR | Content (default) / OLB | default/OLB | – | – | – | 0: – | CIC_OLB.olb:TOOLBAR |
| CG$PAGE_1 | Content (default) / OLB | CGSO$WINDOW_1 | 8300×6000 | 0×6000 | – | 31: PORT_CD2, PORT_NAME, MFST_NBR, MFST_LOV_BUT, MFST_DT, MFST_TYPE, BL_SEQ, BL_LOV_BUT, BL_NBR, BL_SHPMT_GNRL_DESC, SHPG_AGNT_NBR2, AGNT_ARBC_NAME, OWNER_NBR2, OWNER_NAME, BL_STA_CD, BL_STG_CD, PNLTY_STA, RPT_NBR, RPT_DT, L_SRT_RPT_TYPE_DESC, RESPONS_COMMTE_CD, RPT_NOTE, PNLTY_FEES, RPT_STA, RCPT_NBR, REV_DT, BANK_CD, NEW_BANK_LOV_BUT, BANK_NAME, BANK_BRNCH_CD, L_BBC_BANK_BRNCH_NAME | cic_olb.olb:CGSO$CANVAS |

| Window | Modal | Title | Size | Subclassed from |
|---|---|---|---|---|
| CGSO$WINDOW_1 | default/OLB | Vssl Bls | default/OLB | cic_olb.olb:CGSO$WINDOW_1 |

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
| 15 | CG$WHEN_NEW_FORM_INSTANCE | Procedure | 12 / 9 | FORM.KEY-CLRFRM, FORM.WHEN-NEW-FORM-INSTANCE | – | CGDV$POPULATE_DYNAMIC_LISTS | CGTE$OTHER_EXCEPTIONS |
| 16 | CGDV$POPULATE_DYNAMIC_LISTS | Procedure | 88 / 77 | PU CG$WHEN_NEW_FORM_INSTANCE | CREATE_GROUP_FROM_QUERY, DELETE_GROUP, POPULATE_GROUP, POPULATE_LIST | – | – |
| 17 | CGFK$QRY_VSSL_BLS_VB_VM_FK | Procedure | 34 / 32 | VSSL_BLS.POST-QUERY | – | – | L_VM.PORT_CD |
| 18 | CGFK$CHK_VSSL_BLS_VB_VM_FK | Procedure | 34 / 32 | VSSL_BLS.MFST_NBR.WHEN-VALIDATE-ITEM, VSSL_BLS.PORT_CD2.WHEN-VALIDATE-ITEM | – | – | L_VM.PORT_CD |
| 19 | CGFK$QRY_VSSL_BLS_VB_SHAG_FK | Procedure | 22 / 20 | VSSL_BLS.POST-QUERY | – | – | – |
| 20 | CGFK$CHK_VSSL_BLS_VB_SHAG_FK | Procedure | 22 / 20 | not referenced in XML code | – | – | – |
| 21 | CGFK$QRY_VSSL_BLS_VB_BO_FK | Procedure | 36 / 34 | VSSL_BLS.POST-QUERY | – | – | – |
| 22 | CGFK$CHK_VSSL_BLS_VB_BO_FK | Procedure | 36 / 34 | VSSL_BLS.MFST_NBR.WHEN-VALIDATE-ITEM, VSSL_BLS.PORT_CD2.WHEN-VALIDATE-ITEM | – | – | – |
| 23 | CGUV$CHK_VB_BL_NBR_UK | Procedure | 73 / 70 | not referenced in XML code | – | – | CG$DUMMY |
| 24 | CGFK$CHK_SEA_BL_ACTN_RPTS_SBAR | Procedure | 22 / 20 | not referenced in XML code | – | – | CG$DUMMY |
| 25 | CGFK$CHK_SEA_BL_ACTN_RPTS_S2 | Procedure | 22 / 20 | not referenced in XML code | – | – | CG$DUMMY |
| 26 | CGFK$QRY_SEA_BL_ACTN_RPTS_SBAR | Procedure | 45 / 43 | SEA_BL_ACTN_RPTS.POST-QUERY | – | – | L_BBC.BANK_BRNCH_CD, L_BBC.BANK_CD, L_BR.CHECK_BANK_CD |
| 27 | CGFK$CHK_SEA_BL_ACTN_RPTS_S3 | Procedure | 45 / 43 | SEA_BL_ACTN_RPTS.RCPT_TYPE.WHEN-VALIDATE-ITEM | – | – | L_BBC.BANK_BRNCH_CD, L_BBC.BANK_CD, L_BR.CHECK_BANK_CD |
| 28 | CGRI$CHK_SEA_BL_ACTN_RPTS | Procedure | 39 / 34 | SEA_BL_ACTN_RPTS.KEY-DELREC | – | – | CG$DUMMY, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE |
| 29 | CGTE$CHECK_CONSTRAINT_VIO | Function | 62 / 54 | SEA_BL_ACTN_RPTS.ON-ERROR, VSSL_BLS.ON-ERROR | – | – | CGTE$STRIP_CONSTRAINT, CGTE$STRIP_FIRST_ERROR, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE |
| 30 | UPDT_CNTNR_STA_CD | Procedure | 32 / 31 | PU EXEC_FUNS | – | – | VC.CNTNR_SEQ |
| 31 | EXEC_FUNS | Procedure | 206 / 198 | PU EXECUTE_FUNCTION | ADD_PARAMETER, CLEAR_BLOCK, DO_KEY, GET_PARAMETER_LIST, GO_BLOCK, GO_ITEM, ID_NULL, SET_BLOCK_PROPERTY, SET_RECORD_PROPERTY, COMMIT (DB), RAISE FORM_TRIGGER_FAILURE | ADJ_FUNS, CLR_BLK, ENABLE_NON_PAYMENT_FIELDS, ENABLE_PAYMENT_FIELDS, UPDT_CNTNR_STA_CD | ACTIVITY.ADD_ACTIVITY, INTRFACE.MAKE_BLOCK_FULL_OPERATION, INTRFACE.MAKE_BLOCK_QUERY_ONLY, STR.DISPALERT, STR.DISPARBMSG |
| 32 | CLR_BLK | Procedure | 11 / 11 | PU EXEC_FUNS | COPY, GET_BLOCK_PROPERTY, GET_ITEM_PROPERTY | – | – |
| 33 | ADJ_FUNS | Procedure | 81 / 81 | FORM.KEY-F9, PU EXEC_FUNS, SEA_BL_ACTN_RPTS.POST-INSERT, SEA_BL_ACTN_RPTS.POST-UPDATE, SEA_BL_ACTN_RPTS.WHEN-NEW-RECORD-INSTANCE, TOOLBAR.FUN_BUT.WHEN-MOUSE-DOWN, VSSL_BLS.WHEN-NEW-RECORD-INSTANCE | GET_RECORD_PROPERTY | – | TMPLT.DISABLE_FUN, TMPLT.ENABLE_FUN, TMPLT.ENB_DIS_FUN_BUT |
| 34 | CALL_MFST_LOV | Procedure | 25 / 25 | VSSL_BLS.MFST_NBR.KEY-LISTVAL, VSSL_BLS.MFST_NBR.WHEN-VALIDATE-ITEM | ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, ID_NULL, RAISE FORM_TRIGGER_FAILURE | – | STR.DISPALERT |
| 35 | CALL_BLS_LOV | Procedure | 27 / 27 | VSSL_BLS.BL_SEQ.KEY-LISTVAL | ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, ID_NULL, RAISE FORM_TRIGGER_FAILURE | – | STR.DISPALERT |
| 36 | ENABLE_PAYMENT_FIELDS | Procedure | 13 / 13 | PU EXEC_FUNS, SEA_BL_ACTN_RPTS.KEY-CLRBLK, SEA_BL_ACTN_RPTS.POST-UPDATE, SEA_BL_ACTN_RPTS.WHEN-NEW-RECORD-INSTANCE, VSSL_BLS.WHEN-NEW-RECORD-INSTANCE | SET_ITEM_PROPERTY | – | INTRFACE.MAKE_FIELD_ENTRABLE |
| 37 | ENABLE_NON_PAYMENT_FIELDS | Procedure | 5 / 5 | PU EXEC_FUNS, SEA_BL_ACTN_RPTS.KEY-CLRBLK, SEA_BL_ACTN_RPTS.POST-UPDATE, SEA_BL_ACTN_RPTS.WHEN-NEW-RECORD-INSTANCE, VSSL_BLS.WHEN-NEW-RECORD-INSTANCE | – | – | INTRFACE.MAKE_FIELD_ENTRABLE |
| 38 | CALL_BANK_LOV | Procedure | 24 / 24 | SEA_BL_ACTN_RPTS.BANK_CD.KEY-LISTVAL, SEA_BL_ACTN_RPTS.BANK_CD.WHEN-NEW-ITEM-INSTANCE, SEA_BL_ACTN_RPTS.BANK_CD.WHEN-VALIDATE-ITEM, SEA_BL_ACTN_RPTS.NEW_BANK_LOV_BUT.WHEN-BUTTON-PRESSED | ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, ID_NULL, RAISE FORM_TRIGGER_FAILURE | – | STR.DISPALERT |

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

### PU CGDV$POPULATE_DYNAMIC_LISTS (Procedure, 88 lines)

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
  populate_list('VSSL_BLS.MFST_TYPE', rg_id);
  delete_group(rg_id);

  rg_id := create_group_from_query('CGDV$DLRG',
    'SELECT RV_MEANING, RV_LOW_VALUE '||
    'FROM   CG_REF_CODES '||
    'WHERE  RV_DOMAIN = ''BL_STATUS'' '||
    'ORDER BY  2');
  temp := populate_group(rg_id);
  populate_list('VSSL_BLS.BL_STA_CD', rg_id);
  delete_group(rg_id);

  rg_id := create_group_from_query('CGDV$DLRG',
    'SELECT RV_MEANING, RV_LOW_VALUE '||
    'FROM   CG_REF_CODES '||
    'WHERE  RV_DOMAIN = ''BL_STAGES'' '||
    'ORDER BY  2');
  temp := populate_group(rg_id);
  populate_list('VSSL_BLS.BL_STG_CD', rg_id);
  delete_group(rg_id);

  rg_id := create_group_from_query('CGDV$DLRG',
    'SELECT RV_MEANING, RV_LOW_VALUE '||
    'FROM   CG_REF_CODES '||
    'WHERE  RV_DOMAIN = ''PNLTY_STATUS'' '||
    'ORDER BY  2');
  temp := populate_group(rg_id);
  populate_list('VSSL_BLS.PNLTY_STA', rg_id);
  delete_group(rg_id);

  rg_id := create_group_from_query('CGDV$DLRG',
    'SELECT RV_MEANING, RV_LOW_VALUE '||
    'FROM   CG_REF_CODES '||
    'WHERE  RV_DOMAIN = ''SHPMT_TYPE'' '||
    'ORDER BY  2');
  temp := populate_group(rg_id);
  populate_list('VSSL_BLS.SHPMT_TYPE_CD', rg_id);
  delete_group(rg_id);

  rg_id := create_group_from_query('CGDV$DLRG',
    'SELECT RV_LOW_VALUE, RV_LOW_VALUE '||
    'FROM   CG_REF_CODES '||
    'WHERE  RV_DOMAIN = ''BL_TYPES'' '||
    'ORDER BY  2');
  temp := populate_group(rg_id);
  populate_list('VSSL_BLS.VB_TYPE', rg_id);
  delete_group(rg_id);

  rg_id := create_group_from_query('CGDV$DLRG',
    'SELECT RV_MEANING, RV_LOW_VALUE '||
    'FROM   CG_REF_CODES '||
    'WHERE  RV_DOMAIN = ''RESPONSIBLE_COMMET'' '||
    'ORDER BY  2');
  temp := populate_group(rg_id);
  populate_list('SEA_BL_ACTN_RPTS.RESPONS_COMMTE_CD', rg_id);
  delete_group(rg_id);

  rg_id := create_group_from_query('CGDV$DLRG',
    'SELECT RV_MEANING, RV_LOW_VALUE '||
    'FROM   CG_REF_CODES '||
    'WHERE  RV_DOMAIN = ''RPT_STA'' '||
    'ORDER BY  2');
  temp := populate_group(rg_id);
  populate_list('SEA_BL_ACTN_RPTS.RPT_STA', rg_id);
  delete_group(rg_id);

  rg_id := create_group_from_query('CGDV$DLRG',
    'SELECT RV_MEANING, RV_LOW_VALUE '||
    'FROM   CG_REF_CODES '||
    'WHERE  RV_DOMAIN = ''RCPT_TYPE'' '||
    'ORDER BY  2');
  temp := populate_group(rg_id);
  populate_list('SEA_BL_ACTN_RPTS.RCPT_TYPE', rg_id);
  delete_group(rg_id);

END;
```

### PU CGFK$QRY_VSSL_BLS_VB_VM_FK (Procedure, 34 lines)

```plsql
/* CGFK$QRY_VSSL_BLS_VB_VM_FK */
PROCEDURE CGFK$QRY_VSSL_BLS_VB_VM_FK(
   P_PORT_NAME IN OUT VARCHAR2      /* Value in Item :VSSL_BLS.PORT_NAME. */
  ,P_MFST_NBR  IN     NUMBER        /* Value in Item :VSSL_BLS.MFST_NBR.  */
  ,P_MFST_TYPE IN     NUMBER        /* Value in Item :VSSL_BLS.MFST_TYPE. */
  ,P_PORT_CD2  IN     NUMBER        /* Value in Item :VSSL_BLS.PORT_CD2.  */
  ,P_MFST_DT   IN     DATE    ) IS  /* Value in Item :VSSL_BLS.MFST_DT.   */
/* Query foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT SDP.PORT_NAME
      FROM   VSSL_MFSTS L_VM
            ,SD_PORTS SDP
      WHERE  (L_VM.MFST_DT = P_MFST_DT OR
             (L_VM.MFST_DT IS NULL AND
              P_MFST_DT IS NULL ))
      AND    L_VM.PORT_CD = P_PORT_CD2
      AND    (L_VM.MFST_TYPE = P_MFST_TYPE OR
             (L_VM.MFST_TYPE IS NULL AND
              P_MFST_TYPE IS NULL ))
      AND    L_VM.MFST_NBR = P_MFST_NBR
      AND    SDP.PORT_CD = L_VM.PORT_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_PORT_NAME;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGFK$CHK_VSSL_BLS_VB_VM_FK (Procedure, 34 lines)

```plsql
/* CGFK$CHK_VSSL_BLS_VB_VM_FK */
PROCEDURE CGFK$CHK_VSSL_BLS_VB_VM_FK(
   P_PORT_NAME IN OUT VARCHAR2      /* Value in Item :VSSL_BLS.PORT_NAME. */
  ,P_MFST_NBR  IN     NUMBER        /* Value in Item :VSSL_BLS.MFST_NBR.  */
  ,P_MFST_TYPE IN     NUMBER        /* Value in Item :VSSL_BLS.MFST_TYPE. */
  ,P_PORT_CD2  IN     NUMBER        /* Value in Item :VSSL_BLS.PORT_CD2.  */
  ,P_MFST_DT   IN     DATE    ) IS  /* Value in Item :VSSL_BLS.MFST_DT.   */
/* Validate foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT SDP.PORT_NAME
      FROM   VSSL_MFSTS L_VM
            ,SD_PORTS SDP
      WHERE  (L_VM.MFST_DT = P_MFST_DT OR
             (L_VM.MFST_DT IS NULL AND
              P_MFST_DT IS NULL ))
      AND    L_VM.PORT_CD = P_PORT_CD2
      AND    (L_VM.MFST_TYPE = P_MFST_TYPE OR
             (L_VM.MFST_TYPE IS NULL AND
              P_MFST_TYPE IS NULL ))
      AND    L_VM.MFST_NBR = P_MFST_NBR
      AND    SDP.PORT_CD = L_VM.PORT_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_PORT_NAME;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGFK$QRY_VSSL_BLS_VB_SHAG_FK (Procedure, 22 lines)

```plsql
/* CGFK$QRY_VSSL_BLS_VB_SHAG_FK */
PROCEDURE CGFK$QRY_VSSL_BLS_VB_SHAG_FK(
   P_AGNT_ARBC_NAME IN OUT VARCHAR2      /* Value in Item :VSSL_BLS.AGNT_ARBC_NAME. */
  ,P_SHPG_AGNT_NBR2 IN     NUMBER  ) IS  /* Value in Item :VSSL_BLS.SHPG_AGNT_NBR2. */
/* Query foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT SHAG.AGNT_ARBC_NAME
      FROM   SHPG_AGNTS SHAG
      WHERE  SHAG.SHPG_AGNT_NBR = P_SHPG_AGNT_NBR2;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_AGNT_ARBC_NAME;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGFK$CHK_VSSL_BLS_VB_SHAG_FK (Procedure, 22 lines)

```plsql
/* CGFK$CHK_VSSL_BLS_VB_SHAG_FK */
PROCEDURE CGFK$CHK_VSSL_BLS_VB_SHAG_FK(
   P_AGNT_ARBC_NAME IN OUT VARCHAR2      /* Value in Item :VSSL_BLS.AGNT_ARBC_NAME. */
  ,P_SHPG_AGNT_NBR2 IN     NUMBER  ) IS  /* Value in Item :VSSL_BLS.SHPG_AGNT_NBR2. */
/* Validate foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT SHAG.AGNT_ARBC_NAME
      FROM   SHPG_AGNTS SHAG
      WHERE  SHAG.SHPG_AGNT_NBR = P_SHPG_AGNT_NBR2;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_AGNT_ARBC_NAME;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGFK$QRY_VSSL_BLS_VB_BO_FK (Procedure, 36 lines)

```plsql
/* CGFK$QRY_VSSL_BLS_VB_BO_FK */
PROCEDURE CGFK$QRY_VSSL_BLS_VB_BO_FK(
   P_OWNER_NAME IN OUT VARCHAR2      /* Value in Item :VSSL_BLS.OWNER_NAME. */
  ,P_OWNER_NBR2 IN     NUMBER        /* Value in Item :VSSL_BLS.OWNER_NBR2. */
  ,P_MFST_TYPE  IN     NUMBER        /* Value in Item :VSSL_BLS.MFST_TYPE.  */
  ,P_MFST_DT    IN     DATE          /* Value in Item :VSSL_BLS.MFST_DT.    */
  ,P_MFST_NBR   IN     NUMBER        /* Value in Item :VSSL_BLS.MFST_NBR.   */
  ,P_PORT_CD2   IN     NUMBER  ) IS  /* Value in Item :VSSL_BLS.PORT_CD2.   */
/* Query foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT BO.OWNER_NAME
      FROM   BL_OWNERS BO
      WHERE  BO.PORT_CD = P_PORT_CD2
      AND    BO.MFST_NBR = P_MFST_NBR
      AND    (BO.MFST_DT = P_MFST_DT OR
             (BO.MFST_DT IS NULL AND
              P_MFST_DT IS NULL ))
      AND    (BO.MFST_TYPE = P_MFST_TYPE OR
             (BO.MFST_TYPE IS NULL AND
              P_MFST_TYPE IS NULL ))
      AND    (BO.OWNER_NBR = P_OWNER_NBR2 OR
             (BO.OWNER_NBR IS NULL AND
              P_OWNER_NBR2 IS NULL ));
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_OWNER_NAME;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGFK$CHK_VSSL_BLS_VB_BO_FK (Procedure, 36 lines)

```plsql
/* CGFK$CHK_VSSL_BLS_VB_BO_FK */
PROCEDURE CGFK$CHK_VSSL_BLS_VB_BO_FK(
   P_OWNER_NAME IN OUT VARCHAR2      /* Value in Item :VSSL_BLS.OWNER_NAME. */
  ,P_OWNER_NBR2 IN     NUMBER        /* Value in Item :VSSL_BLS.OWNER_NBR2. */
  ,P_MFST_TYPE  IN     NUMBER        /* Value in Item :VSSL_BLS.MFST_TYPE.  */
  ,P_MFST_DT    IN     DATE          /* Value in Item :VSSL_BLS.MFST_DT.    */
  ,P_MFST_NBR   IN     NUMBER        /* Value in Item :VSSL_BLS.MFST_NBR.   */
  ,P_PORT_CD2   IN     NUMBER  ) IS  /* Value in Item :VSSL_BLS.PORT_CD2.   */
/* Validate foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT BO.OWNER_NAME
      FROM   BL_OWNERS BO
      WHERE  BO.PORT_CD = P_PORT_CD2
      AND    BO.MFST_NBR = P_MFST_NBR
      AND    (BO.MFST_DT = P_MFST_DT OR
             (BO.MFST_DT IS NULL AND
              P_MFST_DT IS NULL ))
      AND    (BO.MFST_TYPE = P_MFST_TYPE OR
             (BO.MFST_TYPE IS NULL AND
              P_MFST_TYPE IS NULL ))
      AND    (BO.OWNER_NBR = P_OWNER_NBR2 OR
             (BO.OWNER_NBR IS NULL AND
              P_OWNER_NBR2 IS NULL ));
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_OWNER_NAME;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGUV$CHK_VB_BL_NBR_UK (Procedure, 73 lines)

```plsql
/* CGUV$CHK_VB_BL_NBR_UK */
PROCEDURE CGUV$CHK_VB_BL_NBR_UK(
   P_BL_NBR        IN VARCHAR2      /* Item value                         */
  ,P_PORT_CD2      IN NUMBER        /* Item value                         */
  ,P_MFST_TYPE     IN VARCHAR2      /* Value in Item :VSSL_BLS.MFST_TYPE. */
  ,P_MFST_DT       IN VARCHAR2      /* Value in Item :VSSL_BLS.MFST_DT.   */
  ,P_MFST_NBR      IN VARCHAR2      /* Value in Item :VSSL_BLS.MFST_NBR.  */
  ,P_PORT_CD       IN VARCHAR2      /* Value in Item :VSSL_BLS.PORT_CD.   */
  ,P_BL_SEQ        IN VARCHAR2      /* Value in Item :VSSL_BLS.BL_SEQ.    */
  ,P_RECORD_STATUS IN VARCHAR2) IS  /* The ROWID                          */
/* Check uniqueness against primary/unique constraint        */
/* Note : NO_DATA_FOUND exception handled by calling trigger */
  CG$DUMMY VARCHAR2(1);
BEGIN
  IF (P_RECORD_STATUS = 'INSERT') THEN
    DECLARE
      CURSOR C IS
        SELECT  '1'
        FROM    VSSL_BLS
        WHERE   PORT_CD = P_PORT_CD2
        AND     (MFST_TYPE = P_MFST_TYPE OR
                 (MFST_TYPE IS NULL AND
                 P_MFST_TYPE IS NULL ))
        AND     MFST_NBR = P_MFST_NBR
        AND     (MFST_DT = P_MFST_DT OR
                 (MFST_DT IS NULL AND
                 P_MFST_DT IS NULL ))
        AND     (BL_NBR = P_BL_NBR OR
                 (BL_NBR IS NULL AND
                 P_BL_NBR IS NULL ));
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
        FROM    VSSL_BLS
        WHERE   PORT_CD = P_PORT_CD2
        AND     (MFST_TYPE = P_MFST_TYPE OR
                 (MFST_TYPE IS NULL AND
                 P_MFST_TYPE IS NULL ))
        AND     MFST_NBR = P_MFST_NBR
        AND     (MFST_DT = P_MFST_DT OR
                 (MFST_DT IS NULL AND
                 P_MFST_DT IS NULL ))
        AND     (BL_NBR = P_BL_NBR OR
                 (BL_NBR IS NULL AND
                 P_BL_NBR IS NULL ))
        AND     P_BL_SEQ != BL_SEQ
        AND     P_PORT_CD != PORT_CD
        AND     P_MFST_NBR != MFST_NBR
        AND     P_MFST_DT != MFST_DT
        AND     P_MFST_TYPE != MFST_TYPE;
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

### PU CGFK$CHK_SEA_BL_ACTN_RPTS_SBAR (Procedure, 22 lines)

```plsql
/* CGFK$CHK_SEA_BL_ACTN_RPTS_SBAR */
PROCEDURE CGFK$CHK_SEA_BL_ACTN_RPTS_SBAR(
   P_RPT_TYPE_CD IN NUMBER) IS  /* Value in Item :SEA_BL_ACTN_RPTS.RPT_TYPE_CD. */
/* Validate foreign key value/query lookup data. */
  CG$DUMMY VARCHAR2(1);
BEGIN
  DECLARE
    CURSOR C IS
      SELECT  '1'
      FROM   SEA_RPT_TYPES
      WHERE  RPT_TYPE_CD = P_RPT_TYPE_CD;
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

### PU CGFK$CHK_SEA_BL_ACTN_RPTS_S2 (Procedure, 22 lines)

```plsql
/* CGFK$CHK_SEA_BL_ACTN_RPTS_S2 */
PROCEDURE CGFK$CHK_SEA_BL_ACTN_RPTS_S2(
   P_PORT_CD IN NUMBER) IS  /* Value in Item :SEA_BL_ACTN_RPTS.PORT_CD. */
/* Validate foreign key value/query lookup data. */
  CG$DUMMY VARCHAR2(1);
BEGIN
  DECLARE
    CURSOR C IS
      SELECT  '1'
      FROM   SD_PORTS
      WHERE  PORT_CD = P_PORT_CD;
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

### PU CGFK$QRY_SEA_BL_ACTN_RPTS_SBAR (Procedure, 45 lines)

```plsql
/* CGFK$QRY_SEA_BL_ACTN_RPTS_SBAR */
PROCEDURE CGFK$QRY_SEA_BL_ACTN_RPTS_SBAR(
   P_L_BBC_BANK_BRNCH_NAME IN OUT VARCHAR2      /* Value in Item :SEA_BL_ACTN_RPTS.L_BBC_BANK_BRNCH_NAME. */
  ,P_BANK_CD               IN     NUMBER        /* Value in Item :SEA_BL_ACTN_RPTS.BANK_CD.               */
  ,P_BANK_BRNCH_CD         IN     NUMBER        /* Value in Item :SEA_BL_ACTN_RPTS.BANK_BRNCH_CD.         */
  ,P_RCPT_NBR              IN     NUMBER        /* Value in Item :SEA_BL_ACTN_RPTS.RCPT_NBR.              */
  ,P_RCPT_TYPE             IN     NUMBER        /* Value in Item :SEA_BL_ACTN_RPTS.RCPT_TYPE.             */
  ,P_PORT_CD               IN     NUMBER        /* Value in Item :SEA_BL_ACTN_RPTS.PORT_CD.               */
  ,P_REV_DT                IN     DATE    ) IS  /* Value in Item :SEA_BL_ACTN_RPTS.REV_DT.                */
/* Query foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT L_BBC.BANK_BRNCH_NAME
      FROM   BANK_RCPTS L_BR
            ,BANK_BRNCHS L_BBC
      WHERE  (L_BR.REV_DT = P_REV_DT OR
             (L_BR.REV_DT IS NULL AND
              P_REV_DT IS NULL ))
      AND    L_BR.PORT_CD = P_PORT_CD
      AND    (L_BR.RCPT_TYPE = P_RCPT_TYPE OR
             (L_BR.RCPT_TYPE IS NULL AND
              P_RCPT_TYPE IS NULL ))
      AND    (L_BR.RCPT_NBR = P_RCPT_NBR OR
             (L_BR.RCPT_NBR IS NULL AND
              P_RCPT_NBR IS NULL ))
      AND    (L_BR.BANK_BRNCH_CD = P_BANK_BRNCH_CD OR
             (L_BR.BANK_BRNCH_CD IS NULL AND
              P_BANK_BRNCH_CD IS NULL ))
      AND    (L_BR.BANK_CD = P_BANK_CD OR
             (L_BR.BANK_CD IS NULL AND
              P_BANK_CD IS NULL ))
      AND    L_BBC.BANK_BRNCH_CD (+) = L_BR.CHECK_BRNCH_CD
      AND    L_BBC.BANK_CD (+) = L_BR.CHECK_BANK_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_L_BBC_BANK_BRNCH_NAME;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGFK$CHK_SEA_BL_ACTN_RPTS_S3 (Procedure, 45 lines)

```plsql
/* CGFK$CHK_SEA_BL_ACTN_RPTS_S3 */
PROCEDURE CGFK$CHK_SEA_BL_ACTN_RPTS_S3(
   P_L_BBC_BANK_BRNCH_NAME IN OUT VARCHAR2      /* Value in Item :SEA_BL_ACTN_RPTS.L_BBC_BANK_BRNCH_NAME. */
  ,P_BANK_CD               IN     NUMBER        /* Value in Item :SEA_BL_ACTN_RPTS.BANK_CD.               */
  ,P_BANK_BRNCH_CD         IN     NUMBER        /* Value in Item :SEA_BL_ACTN_RPTS.BANK_BRNCH_CD.         */
  ,P_RCPT_NBR              IN     NUMBER        /* Value in Item :SEA_BL_ACTN_RPTS.RCPT_NBR.              */
  ,P_RCPT_TYPE             IN     NUMBER        /* Value in Item :SEA_BL_ACTN_RPTS.RCPT_TYPE.             */
  ,P_PORT_CD               IN     NUMBER        /* Value in Item :SEA_BL_ACTN_RPTS.PORT_CD.               */
  ,P_REV_DT                IN     DATE    ) IS  /* Value in Item :SEA_BL_ACTN_RPTS.REV_DT.                */
/* Validate foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT L_BBC.BANK_BRNCH_NAME
      FROM   BANK_RCPTS L_BR
            ,BANK_BRNCHS L_BBC
      WHERE  (L_BR.REV_DT = P_REV_DT OR
             (L_BR.REV_DT IS NULL AND
              P_REV_DT IS NULL ))
      AND    L_BR.PORT_CD = P_PORT_CD
      AND    (L_BR.RCPT_TYPE = P_RCPT_TYPE OR
             (L_BR.RCPT_TYPE IS NULL AND
              P_RCPT_TYPE IS NULL ))
      AND    (L_BR.RCPT_NBR = P_RCPT_NBR OR
             (L_BR.RCPT_NBR IS NULL AND
              P_RCPT_NBR IS NULL ))
      AND    (L_BR.BANK_BRNCH_CD = P_BANK_BRNCH_CD OR
             (L_BR.BANK_BRNCH_CD IS NULL AND
              P_BANK_BRNCH_CD IS NULL ))
      AND    (L_BR.BANK_CD = P_BANK_CD OR
             (L_BR.BANK_CD IS NULL AND
              P_BANK_CD IS NULL ))
      AND    L_BBC.BANK_BRNCH_CD (+) = L_BR.CHECK_BRNCH_CD
      AND    L_BBC.BANK_CD (+) = L_BR.CHECK_BANK_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_L_BBC_BANK_BRNCH_NAME;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGRI$CHK_SEA_BL_ACTN_RPTS (Procedure, 39 lines)

```plsql
/* CGRI$CHK_SEA_BL_ACTN_RPTS */
PROCEDURE CGRI$CHK_SEA_BL_ACTN_RPTS(
   P_CHECK_BOTH  IN BOOLEAN      /* Check FKs validated in BOTH (client/server)? */
  ,P_RPT_NBR     IN NUMBER       /* Item value                                   */
  ,P_RPT_DT      IN DATE         /* Item value                                   */
  ,P_RPT_TYPE_CD IN NUMBER       /* Item value                                   */
  ,P_PORT_CD     IN NUMBER ) IS  /* Item value                                   */
/* Validate that the deletion of the record is permitted    */
/* by checking for the existence of rows in related tables. */
  CG$DUMMY VARCHAR2(1);  /* Dummy variable */
BEGIN
  /* Deletion of SEA_BL_ACTN_RPTS prevented if SEA_BL_ACTNS records exist */
  /* Foreign key(s): SBA_SBAR_FK                                          */
  DECLARE
    CURSOR C IS
      SELECT  '1'
      FROM    SEA_BL_ACTNS SBA
      WHERE   (SBA.RPT_NBR = P_RPT_NBR OR
              (SBA.RPT_NBR IS NULL AND
               P_RPT_NBR IS NULL ))
      AND     (SBA.RPT_DT = P_RPT_DT OR
              (SBA.RPT_DT IS NULL AND
               P_RPT_DT IS NULL ))
      AND     (SBA.RPT_TYPE_CD = P_RPT_TYPE_CD OR
              (SBA.RPT_TYPE_CD IS NULL AND
               P_RPT_TYPE_CD IS NULL ))
      AND     SBA.PORT_CD = P_PORT_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    CG$DUMMY;
    IF C%FOUND THEN
      CLOSE C;
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists', 'محاضر على بوليصة','اجراءات على بوليصة' ), 'E', 'OFG', 5);
      Des$Form_errors.RAISE_FAILURE;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGTE$CHECK_CONSTRAINT_VIO (Function, 62 lines)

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
    IF (constraint_name = 'VB_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'مسلسـل بوليصة,رمـــــــز الجمرك,رقـــم ا' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'VB_BL_NBR_UK') THEN
      Des$Form_errors.PUSH('لا يمكن تكرار الرقم الأصلي للبوليصة على نفس المانفيست', 'E', 'OFG', 0);
    ELSIF (constraint_name = 'BO_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'رقم المالك,جمرك التسجيل,رقم المانفيست,نو' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'SVM_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'رمز المنفذ,رقم المانفيست,تاريخ المانفيست' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'VM_UK') THEN
      Des$Form_errors.PUSH('سبق تسجيل مانفيست لنفس الباخرة في نفس اليوم..تأكد من البيانات', 'E', 'OFG', 0);
    ELSIF (constraint_name = 'VM_ARVL_UK') THEN
      Des$Form_errors.PUSH('سبق تسجيل مانفيست لنفس الباخرة في نفس اليوم..تأكد من البيانات', 'E', 'OFG', 0);
    ELSIF (constraint_name = 'SDP_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'رمز المنفذ' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'SHAG_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'رقم وكيل الشحن' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'SHAG_UK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', '' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'SBAR_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'RPT_TYPE_CD,RPT_NBR,PORT_CD,RPT_DT' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'BR_PK') THEN
      Des$Form_errors.PUSH('هذا السجل موجود بالفعل - أعد إدخال بيانات جديدة', 'E', 'OFG', 0);
    ELSIF (constraint_name = 'BBC_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'رمز فرع البنك,رمز البنك' ), 'E', 'OFG', 6);
    ELSE
      Des$Form_errors.PUSH(P_SERVER_MSG, 'I', 'OFG', 0);
    END IF;
  ELSIF (P_SERVER_ERR = 2290) THEN
    IF (constraint_name = 'IMPORT_BLS') THEN
      Des$Form_errors.PUSH('لا يكون تاريخ تخزين البوليصة أو جمرك التسليم بدون قيمة،راجع المساندة', 'E', 'OFG', 0);
      Des$Form_errors.RAISE_FAILURE;
    ELSE
      Des$Form_errors.PUSH(P_SERVER_MSG, 'I', 'OFG', 0);
    END IF;
  END IF;
  RETURN( TRUE );
END;
```

### PU UPDT_CNTNR_STA_CD (Procedure, 32 lines)

```plsql
PROCEDURE UPDT_CNTNR_STA_CD IS
		CURSOR GET_CNTNR_SEQ IS
			SELECT DISTINCT VC.CNTNR_SEQ
			FROM VSSL_BL_ITEMS VBI,VSSL_CNTNRS VC,VSSL_BLS VB
			WHERE VB.PORT_CD   	= :PORT_CD2
			AND   VB.MFST_TYPE 	= :MFST_TYPE
			AND   VB.MFST_NBR  	= :MFST_NBR
			AND   VB.MFST_DT   	= :MFST_DT
			AND   VB.BL_SEQ		= :BL_SEQ
			AND 	VBI.PORT_CD 	= VB.PORT_CD
			AND 	VBI.MFST_TYPE 	= VB.MFST_TYPE
			AND 	VBI.MFST_NBR 	= VB.MFST_NBR
			AND 	VBI.MFST_DT 	= VB.MFST_DT
			AND 	VBI.BL_SEQ 		= VB.BL_SEQ
			AND 	VBI.PORT_CD 	= VC.PORT_CD
			AND 	VBI.MFST_TYPE 	= VC.MFST_TYPE
			AND 	VBI.MFST_NBR 	= VC.MFST_NBR
			AND 	VBI.MFST_DT 	= VC.MFST_DT
			AND 	VBI.CNTNR_SEQ 	= VC.CNTNR_SEQ
			;

BEGIN
	FOR I IN GET_CNTNR_SEQ LOOP
		UPDATE VSSL_CNTNRS SET CNTNR_STA_CD = 2
		WHERE  PORT_CD 	= :PORT_CD2
		AND    MFST_TYPE 	= :MFST_TYPE
		AND    MFST_NBR  	= :MFST_NBR
		AND    MFST_DT   	= :MFST_DT
		AND 	 CNTNR_SEQ 	= I.CNTNR_SEQ
		;
	END LOOP;
END;
```

### PU EXEC_FUNS (Procedure, 206 lines)

```plsql
PROCEDURE exec_funs(f_code IN VARCHAR2) IS
 ACTV_RET BOOLEAN;
 PKEY VARCHAR2(200);
 ALERT_RET NUMBER;
 PL_ID PARAMLIST;
BEGIN
 PKEY := :SEA_BL_ACTN_RPTS.PORT_CD || '!' || :SEA_BL_ACTN_RPTS.RPT_NBR || '!' || :SEA_BL_ACTN_RPTS.RPT_DT || '!' || :SEA_BL_ACTN_RPTS.RPT_TYPE_CD;
 IF F_CODE = 'CD5_ACCEPT_RPT' THEN
  --ALERT_RET := STR.DISPALERT('هل أنت متأكد من اعتمادك للمحضر؟','USR_CONFIRM');
  ALERT_RET := STR.DISPARBMSG(18,104,'CONFIRM');
  IF ALERT_RET = ALERT_BUTTON2 THEN
   RETURN;
  END IF;
  ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,6,3,PKEY);
  IF ACTV_RET = FALSE THEN
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  :SEA_BL_ACTN_RPTS.RPT_STA := 2;
  DO_KEY('COMMIT_FORM');
  INTRFACE.MAKE_BLOCK_QUERY_ONLY('SEA_BL_ACTN_RPTS');
  GO_ITEM('SEA_BL_ACTN_RPTS.RPT_NOTE');
  ADJ_FUNS;
 ELSIF F_CODE = 'CD10_CANCEL_ACCEPT' THEN
  --ALERT_RET := STR.DISPALERT('هل أنت متأكد من إلغاء اعتمادك للمحضر؟','USR_CONFIRM');
  ALERT_RET := STR.DISPARBMSG(18,106,'CONFIRM');
  IF ALERT_RET = ALERT_BUTTON2 THEN
   RETURN;
  END IF;
  ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,6,4,PKEY);
  IF ACTV_RET = FALSE THEN
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  INTRFACE.MAKE_BLOCK_FULL_OPERATION('SEA_BL_ACTN_RPTS',FALSE,TRUE,TRUE);
  :SEA_BL_ACTN_RPTS.RPT_STA := 1;
  DO_KEY('COMMIT_FORM');
  GO_ITEM('SEA_BL_ACTN_RPTS.RPT_NOTE');
  ADJ_FUNS;
 ELSIF F_CODE = 'CD15_PAYMT' THEN
  --ALERT_RET := STR.DISPALERT('هل أنت متأكد من اعتماد تسديد المحضر؟','USR_CONFIRM');
  ALERT_RET := STR.DISPARBMSG(18,107,'CONFIRM');
  IF ALERT_RET = ALERT_BUTTON2 THEN
   RETURN;
  END IF;
  :GLOBAL.PAYMENT_UPDATE := 1;
  ENABLE_PAYMENT_FIELDS(TRUE);
  ENABLE_NON_PAYMENT_FIELDS(FALSE);
  INTRFACE.MAKE_BLOCK_FULL_OPERATION('SEA_BL_ACTN_RPTS',FALSE,TRUE,TRUE);
  GO_ITEM('SEA_BL_ACTN_RPTS.RCPT_NBR');
  ADJ_FUNS;
 ELSIF F_CODE = 'CD20_CANCEL_PAYMT' THEN
  --ALERT_RET := STR.DISPALERT('هل أنت متأكد من إلغاء اعتماد تسديد المحضر؟','USR_CONFIRM');
  ALERT_RET := STR.DISPARBMSG(18,108,'CONFIRM');
  IF ALERT_RET = ALERT_BUTTON2 THEN
   RETURN;
  END IF;
  INTRFACE.MAKE_BLOCK_FULL_OPERATION('SEA_BL_ACTN_RPTS',TRUE,TRUE,FALSE);
  ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,6,6,PKEY);
  IF ACTV_RET = FALSE THEN
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  :SEA_BL_ACTN_RPTS.RCPT_NBR := NULL;
  :SEA_BL_ACTN_RPTS.REV_DT := NULL;
  :SEA_BL_ACTN_RPTS.BANK_CD := NULL;
  :SEA_BL_ACTN_RPTS.BANK_BRNCH_CD := NULL;
  :SEA_BL_ACTN_RPTS.BANK_NAME := NULL;
  :SEA_BL_ACTN_RPTS.L_BBC_BANK_BRNCH_NAME := NULL;
  ENABLE_PAYMENT_FIELDS(FALSE);
  ENABLE_NON_PAYMENT_FIELDS(TRUE);
  :SEA_BL_ACTN_RPTS.RPT_STA := 2;
  DO_KEY('COMMIT_FORM');
  INTRFACE.MAKE_BLOCK_QUERY_ONLY('SEA_BL_ACTN_RPTS');
  GO_ITEM('SEA_BL_ACTN_RPTS.RPT_NOTE');
  ADJ_FUNS;
 ELSIF F_CODE = 'PRNT_RPT' THEN
  NULL;
 ELSIF F_CODE = 'APPLY_EXCESS' THEN
  --ALERT_RET := STR.DISPALERT('هل ترغب في تطبيق غرامة زيادة على البوليصة؟','USR_CONFIRM');
  ALERT_RET := STR.DISPARBMSG(18,234,'CONFIRM');
  IF ALERT_RET = ALERT_BUTTON2 THEN
   RETURN;
  END IF;
  PKEY := :VSSL_BLS.PORT_CD2 || '!' || :VSSL_BLS.MFST_TYPE || '!' || :VSSL_BLS.MFST_NBR || '!' || :VSSL_BLS.MFST_DT || '!' || :VSSL_BLS.BL_SEQ;
  ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,4,37,PKEY);
  IF ACTV_RET = FALSE THEN
   RAISE FORM_TRIGGER_FAILURE;
  END IF;   IF :PARAMETER.P_CURR_PORT_CD = :VSSL_BLS.PORT_CD2 THEN
   UPDATE MFST_FRAMES SET EXCESS_BLS = EXCESS_BLS + 1,AGNT_TOT_BLS = AGNT_TOT_BLS - 1
   WHERE PORT_CD = :VSSL_BLS.PORT_CD2 AND MFST_TYPE = :VSSL_BLS.MFST_TYPE AND
         MFST_NBR = :VSSL_BLS.MFST_NBR AND MFST_DT = :VSSL_BLS.MFST_DT AND
         SHPG_AGNT_NBR = :VSSL_BLS.SHPG_AGNT_NBR2;
  END IF;
  SET_BLOCK_PROPERTY('VSSL_BLS',UPDATE_ALLOWED,PROPERTY_TRUE);
  :VSSL_BLS.PNLTY_STA := 1;
  COMMIT;
  GO_BLOCK('SEA_BL_ACTN_RPTS');
  CLEAR_BLOCK(NO_VALIDATE);
  SET_BLOCK_PROPERTY('VSSL_BLS',UPDATE_ALLOWED,PROPERTY_FALSE);
  ADJ_FUNS;
 ELSIF F_CODE = 'APPLY_FULL_SHORT' THEN
  --ALERT_RET := STR.DISPALERT('هل ترغب في تحويل البوليصة إلى نقص كامل؟','USR_CONFIRM');
  ALERT_RET := STR.DISPARBMSG(18,236,'CONFIRM');
  IF ALERT_RET = ALERT_BUTTON2 THEN
   RETURN;
  END IF;
  PKEY := :VSSL_BLS.PORT_CD2 || '!' || :VSSL_BLS.MFST_TYPE || '!' || :VSSL_BLS.MFST_NBR || '!' || :VSSL_BLS.MFST_DT || '!' || :VSSL_BLS.BL_SEQ;
  ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,4,38,PKEY);
  IF ACTV_RET = FALSE THEN
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  IF :PARAMETER.P_CURR_PORT_CD = :VSSL_BLS.PORT_CD2 THEN
   UPDATE MFST_FRAMES SET SHORTAGE_BLS = SHORTAGE_BLS + 1,AGNT_TOT_BLS = AGNT_TOT_BLS - 1
   WHERE PORT_CD = :VSSL_BLS.PORT_CD2 AND MFST_TYPE = :VSSL_BLS.MFST_TYPE AND
         MFST_NBR = :VSSL_BLS.MFST_NBR AND MFST_DT = :VSSL_BLS.MFST_DT AND
         SHPG_AGNT_NBR = :VSSL_BLS.SHPG_AGNT_NBR2;
   SET_BLOCK_PROPERTY('VSSL_BLS',UPDATE_ALLOWED,PROPERTY_TRUE);
   :VSSL_BLS.BL_STA_CD := 11;
   UPDT_CNTNR_STA_CD;
  ELSE
   SET_BLOCK_PROPERTY('VSSL_BLS',UPDATE_ALLOWED,PROPERTY_TRUE);
   :VSSL_BLS.BL_STA_CD := 26;
  END IF;
  :VSSL_BLS.PNLTY_STA := 2;
  COMMIT;
  GO_BLOCK('SEA_BL_ACTN_RPTS');
  CLEAR_BLOCK(NO_VALIDATE);
  ADJ_FUNS;
 ELSIF F_CODE = 'APPLY_PART_SHORT' THEN
  --ALERT_RET := STR.DISPALERT('هل ترغب في تسجيل محضر نقص طرود/حاويات؟','USR_CONFIRM');
  ALERT_RET := STR.DISPARBMSG(18,237,'CONFIRM');
  IF ALERT_RET = ALERT_BUTTON2 THEN
   RETURN;
  END IF;
  PKEY := :VSSL_BLS.PORT_CD2 || '!' || :VSSL_BLS.MFST_TYPE || '!' || :VSSL_BLS.MFST_NBR || '!' || :VSSL_BLS.MFST_DT || '!' || :VSSL_BLS.BL_SEQ;
  ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,4,39,PKEY);
  IF ACTV_RET = FALSE THEN
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  SET_BLOCK_PROPERTY('VSSL_BLS',UPDATE_ALLOWED,PROPERTY_TRUE);
  :VSSL_BLS.PNLTY_STA := 3;
  COMMIT;
  SET_BLOCK_PROPERTY('VSSL_BLS',UPDATE_ALLOWED,PROPERTY_FALSE);
  GO_BLOCK('SEA_BL_ACTN_RPTS');
  CLEAR_BLOCK(NO_VALIDATE);
  ADJ_FUNS;
 ELSIF F_CODE = 'CANCEL_PNLTY' THEN
  --ALERT_RET := STR.DISPALERT('هل ترغب في إعادة البوليصة إلى الحالة العادية؟','USR_CONFIRM');
  ALERT_RET := STR.DISPARBMSG(18,238,'CONFIRM');
  IF ALERT_RET = ALERT_BUTTON2 THEN
   RETURN;
  END IF;
  PKEY := :VSSL_BLS.PORT_CD2 || '!' || :VSSL_BLS.MFST_TYPE || '!' || :VSSL_BLS.MFST_NBR || '!' || :VSSL_BLS.MFST_DT || '!' || :VSSL_BLS.BL_SEQ;
  ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,4,40,PKEY);
  IF ACTV_RET = FALSE THEN
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  IF :VSSL_BLS.PNLTY_STA = 1 THEN
   IF :PARAMETER.P_CURR_PORT_CD = :VSSL_BLS.PORT_CD2 THEN
    UPDATE MFST_FRAMES SET EXCESS_BLS = EXCESS_BLS - 1,AGNT_TOT_BLS = AGNT_TOT_BLS + 1
    WHERE PORT_CD = :VSSL_BLS.PORT_CD2 AND MFST_TYPE = :VSSL_BLS.MFST_TYPE AND
          MFST_NBR = :VSSL_BLS.MFST_NBR AND MFST_DT = :VSSL_BLS.MFST_DT AND
          SHPG_AGNT_NBR = :VSSL_BLS.SHPG_AGNT_NBR2;
   END IF;
  ELSIF :VSSL_BLS.PNLTY_STA = 2 THEN
   IF :PARAMETER.P_CURR_PORT_CD = :VSSL_BLS.PORT_CD2 THEN
    UPDATE MFST_FRAMES SET SHORTAGE_BLS = SHORTAGE_BLS - 1,AGNT_TOT_BLS = AGNT_TOT_BLS + 1
    WHERE PORT_CD = :VSSL_BLS.PORT_CD2 AND MFST_TYPE = :VSSL_BLS.MFST_TYPE AND
          MFST_NBR = :VSSL_BLS.MFST_NBR AND MFST_DT = :VSSL_BLS.MFST_DT AND
          SHPG_AGNT_NBR = :VSSL_BLS.SHPG_AGNT_NBR2;
    SET_BLOCK_PROPERTY('VSSL_BLS',UPDATE_ALLOWED,PROPERTY_TRUE);
    :VSSL_BLS.BL_STA_CD := 1;
   ELSE
    SET_BLOCK_PROPERTY('VSSL_BLS',UPDATE_ALLOWED,PROPERTY_TRUE);
    :VSSL_BLS.BL_STA_CD := 21;
   END IF;
  END IF;
  SET_BLOCK_PROPERTY('VSSL_BLS',UPDATE_ALLOWED,PROPERTY_TRUE);
  :VSSL_BLS.PNLTY_STA := 0;
  CLR_BLK('SEA_BL_ACTN_RPTS');
  SET_RECORD_PROPERTY(1,'SEA_BL_ACTN_RPTS',STATUS,QUERY_STATUS);
  COMMIT;
  SET_BLOCK_PROPERTY('VSSL_BLS',UPDATE_ALLOWED,PROPERTY_FALSE);
  ADJ_FUNS;
 ELSIF F_CODE = 'OPEN_ITEMS_FRM' THEN
  PL_ID := GET_PARAMETER_LIST('TMPLT_MOD_CALL');
  IF ID_NULL(PL_ID) THEN
   STR.DISPALERT('Error FIND parameter list TMPLT_MOD_CALL', 'SYSTEM_ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  ADD_PARAMETER(PL_ID,'P_MFST_PORT_CD',TEXT_PARAMETER,:VSSL_BLS.PORT_CD2);
  ADD_PARAMETER(PL_ID,'P_MFST_NBR',TEXT_PARAMETER,:VSSL_BLS.MFST_NBR);
  ADD_PARAMETER(PL_ID,'P_MFST_DT',TEXT_PARAMETER,:VSSL_BLS.MFST_DT);
  ADD_PARAMETER(PL_ID,'P_MFST_TYPE',TEXT_PARAMETER,:VSSL_BLS.MFST_TYPE);
  ADD_PARAMETER(PL_ID,'P_BL_SEQ',TEXT_PARAMETER,:VSSL_BLS.BL_SEQ);
 ELSIF F_CODE = 'PRNT_PNLTY_RPT' THEN
  PL_ID := GET_PARAMETER_LIST('TMPLT_MOD_CALL');
  IF ID_NULL(PL_ID) THEN
   STR.DISPALERT('Error FIND parameter list TMPLT_MOD_CALL', 'SYSTEM_ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  ADD_PARAMETER(PL_ID,'P_MFST_PORT_CD',TEXT_PARAMETER,:VSSL_BLS.PORT_CD2);
  ADD_PARAMETER(PL_ID,'P_MFST_NBR',TEXT_PARAMETER,:VSSL_BLS.MFST_NBR);
  ADD_PARAMETER(PL_ID,'P_MFST_DT',TEXT_PARAMETER,TO_CHAR(:VSSL_BLS.MFST_DT,'MI-MM-RRRR'));
  ADD_PARAMETER(PL_ID,'P_MFST_TYPE',TEXT_PARAMETER,:VSSL_BLS.MFST_TYPE);
  ADD_PARAMETER(PL_ID,'P_BL_SEQ',TEXT_PARAMETER,:VSSL_BLS.BL_SEQ);
 END IF;
END;
```

### PU CLR_BLK (Procedure, 11 lines)

```plsql
PROCEDURE CLR_BLK(BLK_NAME VARCHAR2) IS
 ITEM_NAME VARCHAR2(200);
BEGIN
 ITEM_NAME := GET_BLOCK_PROPERTY(BLK_NAME,FIRST_ITEM);
 WHILE ITEM_NAME IS NOT NULL LOOP
  IF GET_ITEM_PROPERTY(BLK_NAME || '.' || ITEM_NAME,ITEM_TYPE) <> 'BUTTON' THEN
   COPY(NULL,BLK_NAME || '.' || ITEM_NAME);
  END IF;
  ITEM_NAME := GET_ITEM_PROPERTY(BLK_NAME || '.' || ITEM_NAME,NEXTITEM);
 END LOOP;
END;
```

### PU ADJ_FUNS (Procedure, 81 lines)

```plsql
PROCEDURE adj_funs IS
 JOB_ID NUMBER;
 RPT_STA NUMBER;
 ACTN_RPT_COUNT NUMBER;
BEGIN
 TMPLT.DISABLE_FUN('APPLY_EXCESS');
 TMPLT.DISABLE_FUN('APPLY_FULL_SHORT');
 TMPLT.DISABLE_FUN('CANCEL_PNLTY');
 TMPLT.DISABLE_FUN('APPLY_PART_SHORT');
 TMPLT.DISABLE_FUN('OPEN_ITEMS_FRM');
 TMPLT.DISABLE_FUN('PRNT_PNLTY_RPT');
 IF GET_RECORD_PROPERTY(1,'VSSL_BLS',STATUS) = 'QUERY' THEN
  IF NVL(:VSSL_BLS.PNLTY_STA,0) = 0 THEN
   IF :VSSL_BLS.BL_STA_CD NOT IN (5,25) THEN
    TMPLT.ENABLE_FUN('APPLY_EXCESS');
   END IF;
   IF :VSSL_BLS.BL_STA_CD IN (0,1,21) THEN
    TMPLT.ENABLE_FUN('APPLY_PART_SHORT');
    TMPLT.ENABLE_FUN('APPLY_FULL_SHORT');
   END IF;
  ELSE
   SELECT COUNT(*) INTO ACTN_RPT_COUNT FROM VSSL_BLS,SEA_BL_ACTNS
   WHERE VSSL_BLS.PORT_CD = :VSSL_BLS.PORT_CD2 AND
         VSSL_BLS.MFST_NBR = :VSSL_BLS.MFST_NBR AND
         VSSL_BLS.MFST_DT = :VSSL_BLS.MFST_DT AND
         VSSL_BLS.MFST_TYPE = :VSSL_BLS.MFST_TYPE AND
         VSSL_BLS.BL_SEQ = :VSSL_BLS.BL_SEQ AND
         SEA_BL_ACTNS.MFST_PORT_CD = VSSL_BLS.PORT_CD AND
         SEA_BL_ACTNS.MFST_NBR =  VSSL_BLS.MFST_NBR AND
         SEA_BL_ACTNS.MFST_DT = VSSL_BLS.MFST_DT AND
         SEA_BL_ACTNS.MFST_TYPE = VSSL_BLS.MFST_TYPE AND
         SEA_BL_ACTNS.BL_SEQ = VSSL_BLS.BL_SEQ AND
         SEA_BL_ACTNS.ACTN_CD IN (10,11);
   IF ACTN_RPT_COUNT = 0 THEN
    TMPLT.ENABLE_FUN('CANCEL_PNLTY');
   END IF;
   TMPLT.ENABLE_FUN('OPEN_ITEMS_FRM');
  END IF;
 END IF;
 IF :SEA_BL_ACTN_RPTS.RPT_NBR IS NULL THEN
  TMPLT.DISABLE_FUN('CD5_ACCEPT_RPT');
  TMPLT.DISABLE_FUN('CD10_CANCEL_ACCEPT');
  TMPLT.DISABLE_FUN('CD15_PAYMT');
  TMPLT.DISABLE_FUN('CD20_CANCEL_PAYMT');
  TMPLT.DISABLE_FUN('PRNT_RPT');
 ELSE
  TMPLT.ENABLE_FUN('PRNT_RPT');
  IF NVL(:SEA_BL_ACTN_RPTS.PNLTY_FEES,0) > 0 THEN
   TMPLT.ENABLE_FUN('PRNT_PNLTY_RPT');
  END IF;
  JOB_ID := :PARAMETER.P_JOB_ID;
  RPT_STA := :SEA_BL_ACTN_RPTS.RPT_STA;
  IF RPT_STA = 1 THEN
   TMPLT.ENABLE_FUN('CD5_ACCEPT_RPT');
   TMPLT.DISABLE_FUN('CD10_CANCEL_ACCEPT');
   TMPLT.DISABLE_FUN('CD15_PAYMT');
   TMPLT.DISABLE_FUN('CD20_CANCEL_PAYMT');
  ELSIF RPT_STA = 2 THEN
   TMPLT.DISABLE_FUN('CD5_ACCEPT_RPT');
   IF JOB_ID = 1 THEN
    TMPLT.ENABLE_FUN('CD10_CANCEL_ACCEPT');
   ELSIF JOB_ID = 2 THEN
    TMPLT.ENABLE_FUN('CD10_CANCEL_ACCEPT');
   END IF;
   IF NVL(:SEA_BL_ACTN_RPTS.PNLTY_FEES,0)>0 THEN
    TMPLT.ENABLE_FUN('CD15_PAYMT');
   END IF;
   TMPLT.DISABLE_FUN('CD20_CANCEL_PAYMT');
  ELSIF RPT_STA = 3 THEN
   TMPLT.DISABLE_FUN('CD5_ACCEPT_RPT');
   TMPLT.DISABLE_FUN('CD10_CANCEL_ACCEPT');
   TMPLT.DISABLE_FUN('CD15_PAYMT');
   IF JOB_ID = 1 THEN
    TMPLT.ENABLE_FUN('CD20_CANCEL_PAYMT');
   ELSIF JOB_ID = 2 THEN
    TMPLT.DISABLE_FUN('CD20_CANCEL_PAYMT');
   END IF;
  END IF;
 END IF;
 TMPLT.ENB_DIS_FUN_BUT;
END;
```

### PU CALL_MFST_LOV (Procedure, 25 lines)

```plsql
PROCEDURE CALL_MFST_LOV IS
 pl_id   ParamList;
 ret NUMBER;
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
  Add_Parameter(pl_id, 'P_MFST_NBR', TEXT_PARAMETER, :VSSL_BLS.MFST_NBR);
  Add_Parameter(pl_id, 'P_MFST_TYPE', TEXT_PARAMETER, :VSSL_BLS.MFST_TYPE);
  Add_Parameter(pl_id, 'P_PORT_CD', TEXT_PARAMETER, :VSSL_BLS.PORT_CD2);
  CALL_FORM('LOV_VSSL_MFSTS.fmx',no_hide,no_replace,no_query_only,pl_id);
  Destroy_Parameter_List(pl_id);
 ELSE
  RAISE Form_Trigger_Failure;
 END IF;
END;
```

### PU CALL_BLS_LOV (Procedure, 27 lines)

```plsql
PROCEDURE CALL_BLS_LOV IS
 PL_ID PARAMLIST;
 RET NUMBER;
BEGIN
 PL_ID := GET_PARAMETER_LIST('LOV_VSSL_BLS');
 IF ID_NULL(PL_ID) THEN
  PL_ID := CREATE_PARAMETER_LIST('LOV_VSSL_BLS');
  IF ID_NULL(PL_ID) THEN
   RET := Str.Dispalert('Error creating parameter list LOV_VSSL_BLS','SYSTEM_ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  ADD_PARAMETER(PL_ID,'WINDOW_TITLE',TEXT_PARAMETER,'قائمة البوالــص');
  ADD_PARAMETER(PL_ID,'WINDOW_WIDTH',TEXT_PARAMETER,7.5);
  ADD_PARAMETER(PL_ID,'WINDOW_X_POS',TEXT_PARAMETER,0.4);
  ADD_PARAMETER(PL_ID,'WINDOW_Y_POS',TEXT_PARAMETER,1);
  ADD_PARAMETER(PL_ID,'ROW_COUNT',TEXT_PARAMETER,12);
  ADD_PARAMETER(PL_ID,'P_PORT_CD',TEXT_PARAMETER,:VSSL_BLS.PORT_CD2);
  ADD_PARAMETER(PL_ID,'P_MFST_TYPE',TEXT_PARAMETER,:VSSL_BLS.MFST_TYPE);
  ADD_PARAMETER(PL_ID,'P_MFST_NBR',TEXT_PARAMETER,:VSSL_BLS.MFST_NBR);
  ADD_PARAMETER(PL_ID,'P_MFST_DT',TEXT_PARAMETER,:VSSL_BLS.MFST_DT);
  CALL_FORM('LOV_VSSL_BLS.fmx',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID);
  DESTROY_PARAMETER_LIST(PL_ID);
 ELSE
  RET := Str.DispAlert('Parameter list '||'LOV_VSSL_BLS'||' already EXISTS!','INFORMATION');
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
END;
```

### PU ENABLE_PAYMENT_FIELDS (Procedure, 13 lines)

```plsql
PROCEDURE ENABLE_PAYMENT_FIELDS(ENABLE IN BOOLEAN) IS
BEGIN
 intrface.Make_Field_Entrable('SEA_BL_ACTN_RPTS.RCPT_NBR',ENABLE);
 intrface.Make_Field_Entrable('SEA_BL_ACTN_RPTS.REV_DT',ENABLE);
 intrface.Make_Field_Entrable('SEA_BL_ACTN_RPTS.BANK_CD',ENABLE);
 IF ENABLE THEN
  SET_ITEM_PROPERTY('SEA_BL_ACTN_RPTS.NEW_BANK_LOV_BUT',ENABLED,PROPERTY_TRUE);
  SET_ITEM_PROPERTY('SEA_BL_ACTN_RPTS.BANK_CD',ITEM_IS_VALID,PROPERTY_FALSE);
 ELSE
  SET_ITEM_PROPERTY('SEA_BL_ACTN_RPTS.NEW_BANK_LOV_BUT',ENABLED,PROPERTY_FALSE);
  SET_ITEM_PROPERTY('SEA_BL_ACTN_RPTS.BANK_CD',ITEM_IS_VALID,PROPERTY_TRUE);
 END IF;
END;
```

### PU ENABLE_NON_PAYMENT_FIELDS (Procedure, 5 lines)

```plsql
PROCEDURE ENABLE_NON_PAYMENT_FIELDS(ENABLE IN BOOLEAN) IS
BEGIN
 intrface.Make_Field_Entrable('SEA_BL_ACTN_RPTS.RPT_NOTE',ENABLE);
 intrface.Make_Field_Entrable('SEA_BL_ACTN_RPTS.PNLTY_FEES',ENABLE);
END;
```

### PU CALL_BANK_LOV (Procedure, 24 lines)

```plsql
PROCEDURE CALL_BANK_LOV IS
 PL_ID PARAMLIST;
 RET NUMBER;
BEGIN
 PL_ID := GET_PARAMETER_LIST('NEW_BANK_LOV');
 IF ID_NULL(PL_ID) THEN
  PL_ID := CREATE_PARAMETER_LIST('NEW_BANK_LOV');
  IF ID_NULL(PL_ID) THEN
   RET := Str.Dispalert('Error creating parameter list NEW_BANK_LOV ', 'SYSTEM_ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  ADD_PARAMETER(PL_ID,'WINDOW_TITLE',TEXT_PARAMETER,'فروع البنوك');
  ADD_PARAMETER(PL_ID,'WINDOW_WIDTH',TEXT_PARAMETER,7.5);
  ADD_PARAMETER(PL_ID,'ROW_COUNT',TEXT_PARAMETER,12);
  ADD_PARAMETER(PL_ID,'WINDOW_X_POS',TEXT_PARAMETER,.5);
  ADD_PARAMETER(PL_ID,'WINDOW_Y_POS',TEXT_PARAMETER,1.0);
  ADD_PARAMETER(PL_ID,'P_PORT_CD',TEXT_PARAMETER,:SEA_BL_ACTN_RPTS.PORT_CD);
  ADD_PARAMETER(PL_ID,'P_DATE',TEXT_PARAMETER,:SEA_BL_ACTN_RPTS.REV_DT);
  CALL_FORM('LOV_COLL_DURTNS.fmx',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID);
  DESTROY_PARAMETER_LIST(PL_ID);
 ELSE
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
| ACTIVITY.ADD_ACTIVITY | 4 | PU EXEC_FUNS, SEA_BL_ACTN_RPTS.PRE-DELETE, SEA_BL_ACTN_RPTS.PRE-INSERT, SEA_BL_ACTN_RPTS.PRE-UPDATE |
| ADJ_PRN.ADJ_REPORT_PRINTER | 1 | PU EXECUTE_FUNCTION |
| CG$CHK_PACKAGE_FAILURE | 1 | SEA_BL_ACTN_RPTS.KEY-DELREC |
| CG$DUMMY | 4 | PU CGFK$CHK_SEA_BL_ACTN_RPTS_S2, PU CGFK$CHK_SEA_BL_ACTN_RPTS_SBAR, PU CGRI$CHK_SEA_BL_ACTN_RPTS, PU CGUV$CHK_VB_BL_NBR_UK |
| CGHP$CALL_MS_HELP | 3 | FORM.KEY-HELP, SEA_BL_ACTN_RPTS.KEY-HELP, VSSL_BLS.KEY-HELP |
| CGHP$PRE_FORM | 1 | FORM.PRE-FORM |
| CGTE$OTHER_EXCEPTIONS | 12 | FORM.KEY-CLRFRM, FORM.KEY-HELP, FORM.WHEN-NEW-FORM-INSTANCE, PU CG$WHEN_NEW_FORM_INSTANCE, SEA_BL_ACTN_RPTS.KEY-DELREC, SEA_BL_ACTN_RPTS.KEY-HELP, SEA_BL_ACTN_RPTS.POST-QUERY, SEA_BL_ACTN_RPTS.RCPT_TYPE.WHEN-VALIDATE-ITEM … (+4) |
| CGTE$POP_ERROR_STACK | 2 | SEA_BL_ACTN_RPTS.ON-ERROR, VSSL_BLS.ON-ERROR |
| CGTE$STRIP_CONSTRAINT | 3 | PU CGTE$CHECK_CONSTRAINT_VIO, SEA_BL_ACTN_RPTS.ON-ERROR, VSSL_BLS.ON-ERROR |
| CGTE$STRIP_FIRST_ERROR | 1 | PU CGTE$CHECK_CONSTRAINT_VIO |
| DES$FORM_ERRORS.MSGGETTEXT | 9 | FORM.KEY-HELP, PU CGRI$CHK_SEA_BL_ACTN_RPTS, PU CGTE$CHECK_CONSTRAINT_VIO, SEA_BL_ACTN_RPTS.KEY-HELP, SEA_BL_ACTN_RPTS.NEW_BANK_LOV_BUT.WHEN-BUTTON-PRESSED, SEA_BL_ACTN_RPTS.ON-ERROR, VSSL_BLS.KEY-HELP, VSSL_BLS.ON-ERROR … (+1) |
| DES$FORM_ERRORS.PUSH | 13 | FORM.KEY-HELP, PU CGRI$CHK_SEA_BL_ACTN_RPTS, PU CGTE$CHECK_CONSTRAINT_VIO, SEA_BL_ACTN_RPTS.KEY-HELP, SEA_BL_ACTN_RPTS.NEW_BANK_LOV_BUT.WHEN-BUTTON-PRESSED, SEA_BL_ACTN_RPTS.ON-ERROR, SEA_BL_ACTN_RPTS.POST-QUERY, SEA_BL_ACTN_RPTS.RCPT_TYPE.WHEN-VALIDATE-ITEM … (+5) |
| DES$FORM_ERRORS.RAISE_FAILURE | 6 | PU CGRI$CHK_SEA_BL_ACTN_RPTS, PU CGTE$CHECK_CONSTRAINT_VIO, SEA_BL_ACTN_RPTS.NEW_BANK_LOV_BUT.WHEN-BUTTON-PRESSED, SEA_BL_ACTN_RPTS.ON-ERROR, VSSL_BLS.ON-ERROR, VSSL_BLS.POST-QUERY |
| GNRL.GET_SEQUENCE_VALUE | 1 | SEA_BL_ACTN_RPTS.PRE-INSERT |
| HIJDATE.COMPARE_HIJ_DATES | 1 | SEA_BL_ACTN_RPTS.REV_DT.WHEN-VALIDATE-ITEM |
| HIJDATE.CUR_HIJ_DATE | 5 | SEA_BL_ACTN_RPTS.POST-INSERT, SEA_BL_ACTN_RPTS.WHEN-NEW-RECORD-INSTANCE, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED, TOOLBAR.RE_ENTER_QUERY.WHEN-BUTTON-PRESSED, TOOLBAR.SAVE.WHEN-BUTTON-PRESSED |
| HIJDATE.VALID_HIJ_DATE | 4 | SEA_BL_ACTN_RPTS.REV_DT.WHEN-VALIDATE-ITEM, SEA_BL_ACTN_RPTS.RPT_DT.WHEN-VALIDATE-ITEM, TITLE.SYSTEM_DATE.WHEN-VALIDATE-ITEM, VSSL_BLS.MFST_DT.WHEN-VALIDATE-ITEM |
| INTRFACE.DISP_CALENDAR | 2 | SEA_BL_ACTN_RPTS.REV_DT.KEY-LISTVAL, SEA_BL_ACTN_RPTS.RPT_DT.KEY-LISTVAL |
| INTRFACE.DISP_DATE_CON | 2 | SEA_BL_ACTN_RPTS.REV_DT.KEY-F4, SEA_BL_ACTN_RPTS.RPT_DT.KEY-F4 |
| INTRFACE.MAKE_BLOCK_FULL_OPERATION | 5 | PU EXEC_FUNS, SEA_BL_ACTN_RPTS.KEY-DELREC, SEA_BL_ACTN_RPTS.POST-INSERT, VSSL_BLS.KEY-CLRBLK, VSSL_BLS.WHEN-NEW-RECORD-INSTANCE |
| INTRFACE.MAKE_BLOCK_QUERY_ONLY | 3 | PU EXEC_FUNS, SEA_BL_ACTN_RPTS.POST-QUERY, SEA_BL_ACTN_RPTS.POST-UPDATE |
| INTRFACE.MAKE_FIELD_ENTRABLE | 8 | FORM.WHEN-NEW-FORM-INSTANCE, PU ENABLE_NON_PAYMENT_FIELDS, PU ENABLE_PAYMENT_FIELDS, VSSL_BLS.BL_SEQ.WHEN-NEW-ITEM-INSTANCE, VSSL_BLS.BL_SEQ.WHEN-VALIDATE-ITEM, VSSL_BLS.BL_SHPMT_GNRL_DESC.WHEN-NEW-ITEM-INSTANCE, VSSL_BLS.MFST_NBR.WHEN-NEW-ITEM-INSTANCE, VSSL_BLS.WHEN-NEW-RECORD-INSTANCE |
| KEY_CONTROL.FOUND_KEY | 1 | TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED |
| L_BBC.BANK_BRNCH_CD | 2 | PU CGFK$CHK_SEA_BL_ACTN_RPTS_S3, PU CGFK$QRY_SEA_BL_ACTN_RPTS_SBAR |
| L_BBC.BANK_CD | 2 | PU CGFK$CHK_SEA_BL_ACTN_RPTS_S3, PU CGFK$QRY_SEA_BL_ACTN_RPTS_SBAR |
| L_BR.CHECK_BANK_CD | 2 | PU CGFK$CHK_SEA_BL_ACTN_RPTS_S3, PU CGFK$QRY_SEA_BL_ACTN_RPTS_SBAR |
| L_VM.PORT_CD | 2 | PU CGFK$CHK_VSSL_BLS_VB_VM_FK, PU CGFK$QRY_VSSL_BLS_VB_VM_FK |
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
| STR.DISPALERT | 6 | PU CALL_BANK_LOV, PU CALL_BLS_LOV, PU CALL_MFST_LOV, PU EXECUTE_FUNCTION, PU EXEC_FUNS, TOOLBAR.EXIT.WHEN-BUTTON-PRESSED |
| STR.DISPARBMSG | 8 | PU EXEC_FUNS, SEA_BL_ACTN_RPTS.PNLTY_FEES.WHEN-VALIDATE-ITEM, SEA_BL_ACTN_RPTS.PRE-UPDATE, SEA_BL_ACTN_RPTS.REV_DT.WHEN-VALIDATE-ITEM, SEA_BL_ACTN_RPTS.RPT_DT.WHEN-VALIDATE-ITEM, VSSL_BLS.BL_SEQ.WHEN-VALIDATE-ITEM, VSSL_BLS.MFST_NBR.WHEN-VALIDATE-ITEM, VSSL_BLS.PORT_CD2.WHEN-VALIDATE-ITEM |
| TMPLT.DISABLE_FUN | 1 | PU ADJ_FUNS |
| TMPLT.ENABLE_FUN | 1 | PU ADJ_FUNS |
| TMPLT.ENB_DIS_FUN_BUT | 2 | PU ADJ_FUNS, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED |
| TMPLT.FUN_ITEMS | 1 | PU EXECUTE_FUNCTION |
| TMPLT.KEYB_UP_DOWN | 3 | FORM.KEY-F9, TOOLBAR.KEY-DOWN, TOOLBAR.KEY-UP |
| TMPLT.KEY_DELETE_RECORD | 1 | SEA_BL_ACTN_RPTS.KEY-DELREC |
| TMPLT.POPULATE_FUNCTIONS | 2 | FORM.KEY-F9, TOOLBAR.FUN_BUT.WHEN-MOUSE-UP |
| VC.CNTNR_SEQ | 1 | PU UPDT_CNTNR_STA_CD |


### 10.4 Called forms

| Caller | Built-in | Arguments (verbatim) | ADD_PARAMETER calls in the same unit (name, type, value) |
|---|---|---|---|
| PU EXECUTE_FUNCTION | CALL_FORM | `V_CALLED_FORM, no_hide, no_replace, no_query_only, pl_id` | P_USER_ID TEXT_PARAMETER = :PARAMETER.P_USER_ID; P_USER_NAME TEXT_PARAMETER = :PARAMETER.P_USER_NAME; P_WS_ID TEXT_PARAMETER = :PARAMETER.P_WS_ID; P_CURR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_CURR_PORT_CD; P_PORT_TYPE TEXT_PARAMETER = :PARAMETER.P_PORT_TYPE; P_GROUP_CD TEXT_PARAMETER = :PARAMETER.P_GROUP_CD; P_USER_TYPE TEXT_PARAMETER = :PARAMETER.P_USER_TYPE; P_JOB_ID TEXT_PARAMETER = :PARAMETER.P_JOB_ID; P_CLASS_CD TEXT_PARAMETER = :PARAMETER.P_CLASS_CD; P_MODULE_ID TEXT_PARAMETER = TMPLT.FUN_ITEMS(ROW_COUNT).MID; P_MODULE_NAME TEXT_PARAMETER = V_MOD_NAME; P_BRKR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_BRKR_PORT_CD; P_SHPG_AGNT_NBR TEXT_PARAMETER = :PARAMETER.P_SHPG_AGNT_NBR; P_BRKR_NBR TEXT_PARAMETER = :PARAMETER.P_BRKR_NBR; P_LIC_TYPE TEXT_PARAMETER = :PARAMETER.P_LIC_TYPE; P_BANK_CD TEXT_PARAMETER = :PARAMETER.P_BANK_CD; P_BANK_BRNCH_CD TEXT_PARAMETER = :PARAMETER.P_BANK_BRNCH_CD; P_SYS_ID TEXT_PARAMETER = :GLOBAL.SYSTEM_OBJ; P_REP_NO TEXT_PARAMETER = V_SEQ_NO; P_REPORT_NO TEXT_PARAMETER = :GLOBAL.SYSTEM_OBJ \|\|'-'\|\|V_SEQ_NO; DESTYPE TEXT_PARAMETER = 'PRINTER'; PARAMFORM TEXT_PARAMETER = 'NO'; ORACLE_SHUTDOWN TEXT_PARAMETER = 'YES'; MAXIMIZE TEXT_PARAMETER = 'YES' |
| PU EXECUTE_FUNCTION | CALL_FORM | `V_CALLED_FORM, no_hide, no_replace, no_query_only, pl_id` | P_USER_ID TEXT_PARAMETER = :PARAMETER.P_USER_ID; P_USER_NAME TEXT_PARAMETER = :PARAMETER.P_USER_NAME; P_WS_ID TEXT_PARAMETER = :PARAMETER.P_WS_ID; P_CURR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_CURR_PORT_CD; P_PORT_TYPE TEXT_PARAMETER = :PARAMETER.P_PORT_TYPE; P_GROUP_CD TEXT_PARAMETER = :PARAMETER.P_GROUP_CD; P_USER_TYPE TEXT_PARAMETER = :PARAMETER.P_USER_TYPE; P_JOB_ID TEXT_PARAMETER = :PARAMETER.P_JOB_ID; P_CLASS_CD TEXT_PARAMETER = :PARAMETER.P_CLASS_CD; P_MODULE_ID TEXT_PARAMETER = TMPLT.FUN_ITEMS(ROW_COUNT).MID; P_MODULE_NAME TEXT_PARAMETER = V_MOD_NAME; P_BRKR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_BRKR_PORT_CD; P_SHPG_AGNT_NBR TEXT_PARAMETER = :PARAMETER.P_SHPG_AGNT_NBR; P_BRKR_NBR TEXT_PARAMETER = :PARAMETER.P_BRKR_NBR; P_LIC_TYPE TEXT_PARAMETER = :PARAMETER.P_LIC_TYPE; P_BANK_CD TEXT_PARAMETER = :PARAMETER.P_BANK_CD; P_BANK_BRNCH_CD TEXT_PARAMETER = :PARAMETER.P_BANK_BRNCH_CD; P_SYS_ID TEXT_PARAMETER = :GLOBAL.SYSTEM_OBJ; P_REP_NO TEXT_PARAMETER = V_SEQ_NO; P_REPORT_NO TEXT_PARAMETER = :GLOBAL.SYSTEM_OBJ \|\|'-'\|\|V_SEQ_NO; DESTYPE TEXT_PARAMETER = 'PRINTER'; PARAMFORM TEXT_PARAMETER = 'NO'; ORACLE_SHUTDOWN TEXT_PARAMETER = 'YES'; MAXIMIZE TEXT_PARAMETER = 'YES' |
| PU CALL_MFST_LOV | CALL_FORM | `'LOV_VSSL_MFSTS.fmx',no_hide,no_replace,no_query_only,pl_id` | WINDOW_TITLE  TEXT_PARAMETER = 'قائمة المنافيستات'; WINDOW_WIDTH  TEXT_PARAMETER = 7.5; ROW_COUNT TEXT_PARAMETER = 12; WINDOW_X_POS TEXT_PARAMETER = .5; WINDOW_Y_POS TEXT_PARAMETER = 1.0; P_MFST_NBR TEXT_PARAMETER = :VSSL_BLS.MFST_NBR; P_MFST_TYPE TEXT_PARAMETER = :VSSL_BLS.MFST_TYPE; P_PORT_CD TEXT_PARAMETER = :VSSL_BLS.PORT_CD2 |
| PU CALL_BLS_LOV | CALL_FORM | `'LOV_VSSL_BLS.fmx',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID` | WINDOW_TITLE TEXT_PARAMETER = 'قائمة البوالــص'; WINDOW_WIDTH TEXT_PARAMETER = 7.5; WINDOW_X_POS TEXT_PARAMETER = 0.4; WINDOW_Y_POS TEXT_PARAMETER = 1; ROW_COUNT TEXT_PARAMETER = 12; P_PORT_CD TEXT_PARAMETER = :VSSL_BLS.PORT_CD2; P_MFST_TYPE TEXT_PARAMETER = :VSSL_BLS.MFST_TYPE; P_MFST_NBR TEXT_PARAMETER = :VSSL_BLS.MFST_NBR; P_MFST_DT TEXT_PARAMETER = :VSSL_BLS.MFST_DT |
| PU CALL_BANK_LOV | CALL_FORM | `'LOV_COLL_DURTNS.fmx',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID` | WINDOW_TITLE TEXT_PARAMETER = 'فروع البنوك'; WINDOW_WIDTH TEXT_PARAMETER = 7.5; ROW_COUNT TEXT_PARAMETER = 12; WINDOW_X_POS TEXT_PARAMETER = .5; WINDOW_Y_POS TEXT_PARAMETER = 1.0; P_PORT_CD TEXT_PARAMETER = :SEA_BL_ACTN_RPTS.PORT_CD; P_DATE TEXT_PARAMETER = :SEA_BL_ACTN_RPTS.REV_DT |

### 10.5 Database tables / views referenced in SQL (16)

Extracted from active (non-comment) code. Record-group queries are listed in section 7.

| Object | DML used | Referenced in |
|---|---|---|
| BANKS | SELECT | SEA_BL_ACTN_RPTS.POST-QUERY |
| BANK_BRNCHS | SELECT | PU CGFK$CHK_SEA_BL_ACTN_RPTS_S3, PU CGFK$QRY_SEA_BL_ACTN_RPTS_SBAR, SEA_BL_ACTN_RPTS.POST-QUERY |
| BANK_RCPTS | SELECT | PU CGFK$CHK_SEA_BL_ACTN_RPTS_S3, PU CGFK$QRY_SEA_BL_ACTN_RPTS_SBAR, SEA_BL_ACTN_RPTS.PRE-UPDATE |
| BL_OWNERS | SELECT | PU CGFK$CHK_VSSL_BLS_VB_BO_FK, PU CGFK$QRY_VSSL_BLS_VB_BO_FK |
| DUAL | SELECT | SEA_BL_ACTN_RPTS.PRE-INSERT, SEA_BL_ACTN_RPTS.PRE-UPDATE |
| MFST_FRAMES | UPDATE | PU EXEC_FUNS |
| SC_PORT_SETTING | SELECT | PU EXECUTE_FUNCTION |
| SC_SYSTEM_OBJECTS | SELECT | PU EXECUTE_FUNCTION |
| SD_PORTS | SELECT | PU CGFK$CHK_SEA_BL_ACTN_RPTS_S2, PU CGFK$CHK_VSSL_BLS_VB_VM_FK, PU CGFK$QRY_VSSL_BLS_VB_VM_FK, VSSL_BLS.PORT_CD2.WHEN-VALIDATE-ITEM, VSSL_BLS.WHEN-NEW-RECORD-INSTANCE |
| SEA_BL_ACTNS | DELETE, INSERT, SELECT | PU ADJ_FUNS, PU CGRI$CHK_SEA_BL_ACTN_RPTS, SEA_BL_ACTN_RPTS.POST-INSERT, SEA_BL_ACTN_RPTS.PRE-DELETE, SEA_BL_ACTN_RPTS.PRE-QUERY, VSSL_BLS.WHEN-NEW-RECORD-INSTANCE |
| SEA_RPT_TYPES | SELECT | PU CGFK$CHK_SEA_BL_ACTN_RPTS_SBAR, SEA_BL_ACTN_RPTS.WHEN-NEW-RECORD-INSTANCE |
| SHPG_AGNTS | SELECT | PU CGFK$CHK_VSSL_BLS_VB_SHAG_FK, PU CGFK$QRY_VSSL_BLS_VB_SHAG_FK |
| VSSL_BLS | SELECT | PU ADJ_FUNS, PU CGUV$CHK_VB_BL_NBR_UK, PU UPDT_CNTNR_STA_CD, SEA_BL_ACTN_RPTS.PRE-QUERY, VSSL_BLS.BL_SEQ.WHEN-VALIDATE-ITEM, VSSL_BLS.WHEN-NEW-RECORD-INSTANCE |
| VSSL_BL_ITEMS | SELECT | PU UPDT_CNTNR_STA_CD |
| VSSL_CNTNRS | SELECT, UPDATE | PU UPDT_CNTNR_STA_CD |
| VSSL_MFSTS | SELECT | PU CGFK$CHK_VSSL_BLS_VB_VM_FK, PU CGFK$QRY_VSSL_BLS_VB_VM_FK, VSSL_BLS.MFST_NBR.WHEN-VALIDATE-ITEM |


## 11. Alerts

| Alert | Style | Title | Message | Buttons | Where used (by literal name) | Source |
|---|---|---|---|---|---|---|
| USR_CONFIRM_B | MISSING SOURCE | MISSING SOURCE | MISSING SOURCE | MISSING SOURCE | not referenced by literal name | CIC_OLB.olb:USR_CONFIRM_B |
| USR_CONFIRM | MISSING SOURCE | MISSING SOURCE | MISSING SOURCE | MISSING SOURCE | PU EXEC_FUNS | CIC_OLB.olb:USR_CONFIRM |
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
| P_JOB_ID | default (CHAR) / OLB | default/OLB | P_JOB_ID | PU ADJ_FUNS, PU EDI_MSG_LOV, PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| P_CURRENT_ITEM | default (CHAR) / OLB | default/OLB | P_CURRENT_ITEM | FORM.WHEN-TIMER-EXPIRED |
| P_GROUP_CD | default (CHAR) / OLB | default/OLB | P_GROUP_CD | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| P_USER_TYPE | default (CHAR) / OLB | default/OLB | P_USER_TYPE | PU EDI_MSG_LOV, PU EXECUTE_FUNCTION, PU FOR_EDI_MSG, PU PRINT_REPORT |
| P_PORT_TYPE | default (CHAR) / OLB | default/OLB | P_PORT_TYPE | FORM.WHEN-NEW-FORM-INSTANCE, PU EXECUTE_FUNCTION, PU PRINT_REPORT, VSSL_BLS.WHEN-NEW-RECORD-INSTANCE |
| P_CURR_PORT_CD | default (CHAR) / OLB | default/OLB | P_CURR_PORT_CD | FORM.WHEN-NEW-FORM-INSTANCE, PU CHECK_EDI_MSG_LOV, PU CHECK_EDI_MSG_TIMER, PU CHECK_TIMEOUT, PU EXECUTE_FUNCTION, PU EXEC_FUNS, PU FOR_EDI_MSG, PU PRINT_REPORT, SEA_BL_ACTN_RPTS.POST-INSERT, SEA_BL_ACTN_RPTS.PRE-INSERT … (+2) |
| P_MODULE_ID | default (CHAR) / OLB | default/OLB | P_MODULE_ID | FORM.WHEN-NEW-FORM-INSTANCE |
| P_MODULE_NAME | default (CHAR) / OLB | default/OLB | P_MODULE_NAME | FORM.KEY-DUPREC, FORM.KEY-EDIT, FORM.KEY-F5, FORM.WHEN-NEW-FORM-INSTANCE, FORM.WHEN-WINDOW-ACTIVATED, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED, TOOLBAR.RE_ENTER_QUERY.WHEN-BUTTON-PRESSED, TOOLBAR.SAVE.WHEN-BUTTON-PRESSED |
| P_APPLICATION_NAME | default (CHAR) / OLB | default/OLB | P_APPLICATION_NAME | – |
| P_USER_ID | default (CHAR) / OLB | default/OLB | P_USER_ID | FORM.WHEN-NEW-FORM-INSTANCE, PU EDI_MSG_LOV, PU EXECUTE_FUNCTION, PU FOR_EDI_MSG, PU PRINT_REPORT |
| P_WS_ID | default (CHAR) / OLB | default/OLB | P_WS_ID | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| P_USER_NAME | default (CHAR) / OLB | default/OLB | P_USER_NAME | FORM.KEY-DUPREC, FORM.KEY-EDIT, FORM.KEY-F5, FORM.WHEN-WINDOW-ACTIVATED, PU EDI_MSG_LOV, PU EXECUTE_FUNCTION, PU PRINT_REPORT, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED, TOOLBAR.RE_ENTER_QUERY.WHEN-BUTTON-PRESSED, TOOLBAR.SAVE.WHEN-BUTTON-PRESSED |
| CG$STARTUP_MODE | default (CHAR) / OLB | NORMAL | – | – |
| P_BL_SEQ | default (CHAR) / OLB | – | – | FORM.WHEN-NEW-FORM-INSTANCE |
| P_MFST_DT | default (CHAR) / OLB | – | – | FORM.WHEN-NEW-FORM-INSTANCE |
| P_MFST_TYPE | default (CHAR) / OLB | – | – | FORM.WHEN-NEW-FORM-INSTANCE |
| P_MFST_NBR | default (CHAR) / OLB | – | – | FORM.WHEN-NEW-FORM-INSTANCE |
| P_MFST_PORT_CD | default (CHAR) / OLB | – | – | FORM.WHEN-NEW-FORM-INSTANCE |

### 12.1 :GLOBAL variables (16)

| Global | Read in | Written in |
|---|---|---|
| BANK_BRNCH_CD | SEA_BL_ACTN_RPTS.BANK_CD.KEY-LISTVAL, SEA_BL_ACTN_RPTS.BANK_CD.WHEN-NEW-ITEM-INSTANCE, SEA_BL_ACTN_RPTS.BANK_CD.WHEN-VALIDATE-ITEM, SEA_BL_ACTN_RPTS.NEW_BANK_LOV_BUT.WHEN-BUTTON-PRESSED | – |
| BANK_BRNCH_NAME | SEA_BL_ACTN_RPTS.BANK_CD.KEY-LISTVAL, SEA_BL_ACTN_RPTS.BANK_CD.WHEN-NEW-ITEM-INSTANCE, SEA_BL_ACTN_RPTS.BANK_CD.WHEN-VALIDATE-ITEM, SEA_BL_ACTN_RPTS.NEW_BANK_LOV_BUT.WHEN-BUTTON-PRESSED | – |
| BANK_CD | SEA_BL_ACTN_RPTS.BANK_CD.KEY-LISTVAL, SEA_BL_ACTN_RPTS.BANK_CD.WHEN-NEW-ITEM-INSTANCE, SEA_BL_ACTN_RPTS.BANK_CD.WHEN-VALIDATE-ITEM, SEA_BL_ACTN_RPTS.NEW_BANK_LOV_BUT.WHEN-BUTTON-PRESSED | – |
| BANK_NAME | SEA_BL_ACTN_RPTS.BANK_CD.KEY-LISTVAL, SEA_BL_ACTN_RPTS.BANK_CD.WHEN-NEW-ITEM-INSTANCE, SEA_BL_ACTN_RPTS.BANK_CD.WHEN-VALIDATE-ITEM, SEA_BL_ACTN_RPTS.NEW_BANK_LOV_BUT.WHEN-BUTTON-PRESSED | – |
| BL_SEQ | VSSL_BLS.BL_SEQ.KEY-LISTVAL, VSSL_BLS.PRE-QUERY | FORM.POST-FORM (ERASE), FORM.WHEN-NEW-FORM-INSTANCE, VSSL_BLS.BL_SEQ.KEY-LISTVAL, VSSL_BLS.BL_SEQ.WHEN-VALIDATE-ITEM |
| CG$HP_HFILE | FORM.KEY-HELP, SEA_BL_ACTN_RPTS.KEY-HELP, VSSL_BLS.KEY-HELP | FORM.KEY-HELP, SEA_BL_ACTN_RPTS.KEY-HELP, VSSL_BLS.KEY-HELP |
| CG$HP_HPATH | FORM.KEY-HELP, SEA_BL_ACTN_RPTS.KEY-HELP, VSSL_BLS.KEY-HELP | FORM.PRE-FORM |
| EXEC_QUERY_NOW | VSSL_BLS.BL_SHPMT_GNRL_DESC.WHEN-NEW-ITEM-INSTANCE, VSSL_BLS.PRE-QUERY | FORM.WHEN-NEW-FORM-INSTANCE, VSSL_BLS.BL_SEQ.KEY-LISTVAL, VSSL_BLS.BL_SEQ.WHEN-VALIDATE-ITEM, VSSL_BLS.PRE-QUERY |
| EXIT | TOOLBAR.EXIT.WHEN-BUTTON-PRESSED | – |
| MFST_DT | VSSL_BLS.MFST_NBR.KEY-LISTVAL, VSSL_BLS.MFST_NBR.WHEN-VALIDATE-ITEM, VSSL_BLS.PRE-QUERY | FORM.POST-FORM (ERASE), FORM.WHEN-NEW-FORM-INSTANCE, VSSL_BLS.BL_SEQ.KEY-LISTVAL, VSSL_BLS.BL_SEQ.WHEN-VALIDATE-ITEM |
| MFST_NBR | VSSL_BLS.MFST_NBR.KEY-LISTVAL, VSSL_BLS.MFST_NBR.WHEN-VALIDATE-ITEM, VSSL_BLS.PRE-QUERY | FORM.POST-FORM (ERASE), FORM.WHEN-NEW-FORM-INSTANCE, VSSL_BLS.BL_SEQ.KEY-LISTVAL, VSSL_BLS.BL_SEQ.WHEN-VALIDATE-ITEM |
| MFST_TYPE | VSSL_BLS.PRE-QUERY | FORM.POST-FORM (ERASE), FORM.WHEN-NEW-FORM-INSTANCE, VSSL_BLS.BL_SEQ.KEY-LISTVAL, VSSL_BLS.BL_SEQ.WHEN-VALIDATE-ITEM |
| PAYMENT_UPDATE | SEA_BL_ACTN_RPTS.PRE-UPDATE | FORM.POST-FORM (ERASE), FORM.WHEN-NEW-FORM-INSTANCE, PU EXEC_FUNS, SEA_BL_ACTN_RPTS.KEY-CLRBLK, SEA_BL_ACTN_RPTS.KEY-DELREC, SEA_BL_ACTN_RPTS.POST-QUERY … (+1) |
| PORT_CD | VSSL_BLS.PRE-QUERY | FORM.POST-FORM (ERASE), FORM.WHEN-NEW-FORM-INSTANCE, VSSL_BLS.BL_SEQ.KEY-LISTVAL, VSSL_BLS.BL_SEQ.WHEN-VALIDATE-ITEM |
| SYSTEM_OBJ | PU EXECUTE_FUNCTION | PU EXECUTE_FUNCTION (DEFAULT_VALUE) |
| VSSL_BLS_ROWID | VSSL_BLS.WHEN-NEW-RECORD-INSTANCE | FORM.POST-FORM (ERASE), FORM.WHEN-NEW-FORM-INSTANCE, VSSL_BLS.KEY-CLRBLK, VSSL_BLS.WHEN-NEW-RECORD-INSTANCE |

### 12.2 :SYSTEM variables (10)

| Variable | Used in |
|---|---|
| CURRENT_FORM | TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED |
| CURSOR_BLOCK | SEA_BL_ACTN_RPTS.BANK_BRNCH_CD.KEY-LISTVAL, SEA_BL_ACTN_RPTS.BANK_CD.KEY-LISTVAL, SEA_BL_ACTN_RPTS.BANK_NAME.KEY-LISTVAL, SEA_BL_ACTN_RPTS.L_BBC_BANK_BRNCH_NAME.KEY-LISTVAL, SEA_BL_ACTN_RPTS.L_SRT_RPT_TYPE_DESC.KEY-LISTVAL, SEA_BL_ACTN_RPTS.PNLTY_FEES.KEY-LISTVAL … (+21) |
| CURSOR_ITEM | SEA_BL_ACTN_RPTS.BANK_BRNCH_CD.KEY-LISTVAL, SEA_BL_ACTN_RPTS.BANK_CD.KEY-LISTVAL, SEA_BL_ACTN_RPTS.BANK_NAME.KEY-LISTVAL, SEA_BL_ACTN_RPTS.L_BBC_BANK_BRNCH_NAME.KEY-LISTVAL, SEA_BL_ACTN_RPTS.L_SRT_RPT_TYPE_DESC.KEY-LISTVAL, SEA_BL_ACTN_RPTS.PNLTY_FEES.KEY-LISTVAL … (+25) |
| CURSOR_RECORD | SEA_BL_ACTN_RPTS.BANK_BRNCH_CD.KEY-LISTVAL, SEA_BL_ACTN_RPTS.BANK_CD.KEY-LISTVAL, SEA_BL_ACTN_RPTS.BANK_NAME.KEY-LISTVAL, SEA_BL_ACTN_RPTS.L_BBC_BANK_BRNCH_NAME.KEY-LISTVAL, SEA_BL_ACTN_RPTS.L_SRT_RPT_TYPE_DESC.KEY-LISTVAL, SEA_BL_ACTN_RPTS.PNLTY_FEES.KEY-LISTVAL … (+21) |
| CURSOR_VALUE | SEA_BL_ACTN_RPTS.REV_DT.WHEN-VALIDATE-ITEM, SEA_BL_ACTN_RPTS.RPT_DT.WHEN-VALIDATE-ITEM, TITLE.SYSTEM_DATE.WHEN-VALIDATE-ITEM, VSSL_BLS.MFST_DT.WHEN-VALIDATE-ITEM |
| FORM_STATUS | FORM.KEY-CLRFRM, TOOLBAR.SAVE.WHEN-BUTTON-PRESSED |
| MODE | SEA_BL_ACTN_RPTS.BANK_BRNCH_CD.KEY-LISTVAL, SEA_BL_ACTN_RPTS.BANK_CD.KEY-LISTVAL, SEA_BL_ACTN_RPTS.BANK_NAME.KEY-LISTVAL, SEA_BL_ACTN_RPTS.L_BBC_BANK_BRNCH_NAME.KEY-LISTVAL, SEA_BL_ACTN_RPTS.L_SRT_RPT_TYPE_DESC.KEY-LISTVAL, SEA_BL_ACTN_RPTS.PNLTY_FEES.KEY-LISTVAL … (+22) |
| RECORD_STATUS | SEA_BL_ACTN_RPTS.WHEN-NEW-RECORD-INSTANCE, VSSL_BLS.WHEN-NEW-RECORD-INSTANCE |
| TRIGGER_ITEM | SEA_BL_ACTN_RPTS.REV_DT.WHEN-VALIDATE-ITEM, SEA_BL_ACTN_RPTS.RPT_DT.WHEN-VALIDATE-ITEM, TITLE.SYSTEM_DATE.WHEN-VALIDATE-ITEM, VSSL_BLS.MFST_DT.WHEN-VALIDATE-ITEM |
| TRIGGER_RECORD | SEA_BL_ACTN_RPTS.POST-QUERY, VSSL_BLS.POST-QUERY |


## 13. Menu & Security

### 13.1 Menu and functions

| Property | Value |
|---|---|
| Menu module | `CIC_MENU`; no menu parameter is read |
| Callers | opened through TMPLT EXECUTE_FUNCTION of another module with P_MFST_PORT_CD, P_MFST_TYPE, P_MFST_NBR, P_MFST_DT, P_BL_SEQ (all five → EXECUTE_QUERY of the BL); in APEX the hidden page items P2400_P_MFST_PORT_CD … P2400_P_BL_SEQ (the `page_url` convention of the SPSS packages: P<page>_<parameter>) |
| Functions (TMPLT / EXEC_FUNS) | BL penalty: `APPLY_EXCESS` (18-234), `APPLY_FULL_SHORT` (18-236), `APPLY_PART_SHORT` (18-237), `CANCEL_PNLTY` (18-238); report: `CD5_ACCEPT_RPT` (18-104), `CD10_CANCEL_ACCEPT` (18-106), `CD15_PAYMT` (18-107), `CD20_CANCEL_PAYMT` (18-108), `PRNT_RPT` (NULL); modules: `OPEN_ITEMS_FRM`, `PRNT_PNLTY_RPT` (parameters P_MFST_* / P_BL_SEQ). ADJ_FUNS enables them by PNLTY_STA, BL_STA_CD, report existence, RPT_STA, PNLTY_FEES and P_JOB_ID (1 / 2) |
| Security | P_JOB_ID 1 / 2 (CD10_CANCEL_ACCEPT; CD20_CANCEL_PAYMT only job 1); the rights to the functions come from the f345 Page Functions list |

## 14. Risk Assessment

| # | Risk | Location | Level | Reason | Proposed APEX approach |
|---|---|---|---|---|---|
| 1 | The report block is not joined by a relation: PRE-QUERY selects its key from SEA_BL_ACTNS (ACTN_CD 10 / 11) INTO the block items | SEA_BL_ACTN_RPTS.PRE-QUERY | Medium | SELECT INTO raises TOO_MANY_ROWS for 2 actions | second Form region on page 2400 keyed by `P2400_RPT_ROW_ID` = `SPSS2400.SEA_BL_ACTN_RPTS_PRE_QUERY` (first report, D2) |
| 2 | Block operations change at runtime (MAKE_BLOCK_FULL_OPERATION / QUERY_ONLY) | NEW-RECORD-INSTANCE, POST-QUERY, POST-INSERT, EXEC_FUNS | Medium | Forms state | rules in PRE_INSERT / PRE_UPDATE / PRE_DELETE + Read Only conditions on the stored RPT_STA and the payment flag |
| 3 | Payment mode lives in `:GLOBAL.PAYMENT_UPDATE` between CD15_PAYMT and the next commit | EXEC_FUNS, PRE-UPDATE | Medium | global state | hidden item `P2400_PAYMENT_UPDATE` (Y / N), cleared by EXECUTE_QUERY, the search link and a saved payment |
| 4 | EXEC_FUNS updates VSSL_BLS (PNLTY_STA, BL_STA_CD), MFST_FRAMES and VSSL_CNTNRS and COMMITs | PU EXEC_FUNS | Medium | update of a query-only block | package procedure `EXEC_FUNS` on submit (UPDATE statements; APEX commits) |
| 5 | Three LOV forms (manifests, BLs, bank branches) | CALL_MFST_LOV, CALL_BLS_LOV, CALL_BANK_LOV | Low | separate forms | BL search page 240001 (also replaces the manifest list, D1); bank branches = Popup LOV `LOV_COLL_DURTNS` |
| 6 | Report number from `GNRL.GET_SEQUENCE_VALUE(port, 'SEA_BL_RPT_SEQ')` | SEA_BL_ACTN_RPTS.PRE-INSERT | Low | DB function | called in `SEA_BL_ACTN_RPTS_PRE_INSERT` |

## 15. Open Questions / Missing Sources

| # | Open question / missing source | Status (2026-12-01) | Why it matters | Needed from |
|---|---|---|---|---|
| 1 | LOV forms `LOV_VSSL_MFSTS`, `LOV_VSSL_BLS`, `LOV_COLL_DURTNS` | Converted from `forms/COMMON/lov_forms` (search page 240001, LOV `LOV_COLL_DURTNS`) | – | – |
| 2 | Module of `OPEN_ITEMS_FRM` / report of `PRNT_PNLTY_RPT` (SC_SYSTEM_OBJECTS.FUN_MODULE) | Open: opened through the TMPLT module look-up; a report needs its `<REPORT>_ARD` package (TODO: MISSING SOURCE) | functions | business / DBA |
| 3 | `GNRL.GET_SEQUENCE_VALUE`, `ACTIVITY_DB.ADD_ACTIVITY` signatures | assumed as in the IMPR / SPSS packages | compile | DBA |
| 4 | Port 30 of a dry-port user (P_PORT_TYPE = 2) | kept from Forms (WHEN-NEW-RECORD-INSTANCE) – SPSS2220 replaced its literal 30 by P_CURR_PORT_CD (D3) | default | business |
| 5 | NIB library frame triggers | not converted (frame behaviour = f345 shell) | – | – |
