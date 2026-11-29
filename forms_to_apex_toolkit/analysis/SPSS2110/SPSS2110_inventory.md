# SPSS2110 – Inventory & Migration Risk Assessment

- **Form:** SPSS2110 (module `SPSS2110`, title "SPSS2110", window title "بسم الله الرحمن الرحيم", Designer module, version 6 of 19-06-2025 CRQ38218): **vessel manifest header** – table `VSSL_MFSTS` – with four detail tabs: agent frames `MFST_FRAMES` (bills of lading / containers per shipping agent), passenger statistics `VSSL_PSNGR_STATS`, voyage route `MFST_ROUTES` (foreign ports) and unloading contractors `MFST_PCS`. The clerk (or a shipping agent, user type 3) registers a manifest of one type (1 import, 2 export goods, 3 export oil, 4 / 5 transshipment import / export, 6 / 7 …; the menu entry passes `P_MFST_TYPE`), and moves it through its stages (`MFST_STG_CD` 1 structure → 2 agent → 3 rejected → 4 review → 5 accepted → 6 header update) with the side-menu functions; the support functions (`SUP_*`) change one field of an accepted manifest after a support letter (form SUPPORT_ENTRY).
- **Source:** `forms/SPSS/SPSS2110_fmb.xml` (frmf2xml output, 758 KB)
- **Target:** Oracle APEX 21.2 on Oracle Database 12.1.0.2, application **203530** (SPSS, built from f345 – `analysis/SPSS/SPSS_application_plan.md`), CLAUDE.md §4b, §4c
- **Produced:** 2026-11-29 (step 01): mechanical sections by `work/gen_inv.py`; manual analysis in sections 1, 13–15 (sources in `work/SPSS2110/inv_man/`).
- **Sources used besides the form XML:** LOV forms in `forms/COMMON/lov_forms/` (LOV_SHIPS, LOV_VSSL_MFSTS, LOV_SHPG_AGNTS, PORTS_LOV, LOV_CTR, LOV_COUNTRIES, LOV_SEA_FRGN_PORTS, LOV_PORT_CONTRACTORS, LOV_VSSL_CNTNRS, LOV_VSSL_BLS, LOV_SEA_MFST_LOG, LOV_SEA_LOAD_PERMITS – all present), SUPPORT_ENTRY (already converted, page 9001), SPSS1100 (ships, page 1100).

## 1. Summary

**Complexity: VERY COMPLEX** · **business logic: COMPLEX** (manifest workflow, 25 functions, support-letter changes, penalties) · **Effort ESTIMATE: 12–15 developer-days**

### 1.1 Counts

| Object | Count | Notes |
|---|---|---|
| Blocks | 10 | 5 base-table: `VSSL_MFSTS` (master, single record, WHERE on `:PARAMETER.P_MFST_PORT_CD / P_MFST_TYPE / P_MFST_DT` + `:GLOBAL.MFST_NBR`, ORDER BY MFST_DT DESC, MFST_NBR DESC, **Delete Allowed = false**), details `MFST_FRAMES`, `VSSL_PSNGR_STATS`, `MFST_ROUTES` (WHERE BL_SEQ IS NULL, ORDER BY ORDER_SEQ), `MFST_PCS` (4 rows each, tab canvas CG$M_TAB_1); OLB frame LSIDE, EDI_MSG, TITLE, TOOLBAR, CG$CTRL |
| Items | 192 | VSSL_MFSTS 59 (3 tab pages CG$TAB_1: ship / oil tanker / EDI), MFST_FRAMES 16, VSSL_PSNGR_STATS 10, MFST_ROUTES 16, MFST_PCS 8 |
| Triggers | 386 | Form 35 · Block 56 · Item 295; ≈ 110 are the Designer "may the LOV be shown" KEY-LISTVAL template and the calendar KEY-LISTVAL / KEY-F4 |
| Trigger PL/SQL lines | 7,038 total / 6,082 active | business ≈ 2,100 active lines |
| Program units | 92 | 4,045 total / 3,386 active; business: `EXEC_FUNS` (755, 25 functions), `ADJ_FUNS` (321), `UPDATE_BLS`, `SET_DFLTS`, `SEA_SHPMT_SCREEN` (penalties), `CHNG_MFST_STG`, `CHK_*`, `CALL_*_LOV` (12 LOV forms), `OPEN_*_FRM`, `UPDATE_MNFST_SADAD_BILLS`, Designer look-ups `CGFK$*`, key checks `CGUV$*` |
| Relations | 0 in XML | coordination by the Designer copy-value-from items (PORT_CD, MFST_TYPE, MFST_NBR, MFST_DT of every detail) |
| LOVs / record groups | 9 / 10 | Designer LOVs; the KEY-LISTVAL code calls LOV **forms** instead (CALL_FORM) |
| Called forms | 15 | SUPPORT_ENTRY (5 functions), SPSS1100 (ships), 12 LOV forms, TMPLT module calls (details SPSS2120, status, permits, reports) |
| Canvases / Windows | 7 / 1 | CG$PAGE_1 (header), CG$TAB_1 (3 pages), CG$M_TAB_1 (4 detail pages) |
| Module parameters | 30 | menu: P_MFST_TYPE, P_USER_TYPE (3 = shipping agent), P_SHPG_AGNT_NBR, P_TRNFRD_MFST, P_PORT_TYPE, P_JOB_ID, P_CLASS_CD; caller: P_MFST_PORT_CD / P_MFST_NBR / P_MFST_DT |
| Globals | 41 | LOV-form returns, ADD_UNLD_CHNG_ACTVTY / ADD_DPTR_CHNG_ACTVTY, ORG_UNLD_DT, VAR_EDI_START_DATE, PORT_CD / SUPP_TITLE_CD / LETTER_NBR / LETTER_DT (SUPPORT_ENTRY) |
| Attached libraries | 17 | CIC_LIB (ACTIVITY, STR, INTRFACE, HIJDATE), TMPLT, CIC_AMSG, SEC_LIB … ; DB packages SEA_SHPMT, DB_JOURNAL, REVENUE, GNRL, SADAD4PORT, HIJDATE_DB, ACTIVITY |

### 1.2 Complexity rubric

| Metric | Value | Category |
|---|---|---|
| Data blocks | 5 base-table | **Complex** |
| Triggers | 386 | **Complex** |
| Lines of PL/SQL | 11,083 total / 9,468 active | **Complex** |
| Master–detail | 4 detail blocks | **Complex** |
| Called forms / libraries | 15 + 17 | **Complex** |
| Special features | stage workflow, support-letter field unlocking + DB journaling, penalties, SADAD bills, EDI (MAFAME triggers), activity log | **Complex** |

## 2. Module header

| Property | Value |
|---|---|
| Form name | SPSS2110 |
| Title | SPSS2110 |
| First navigation block | VSSL_MFSTS |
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
  SPSS2110

MODIFIED
  APPDEV255       13/04/23  19:50 created by Form Generator for
                                  Form Builder Version 6.0.3.11.0

Repository APPLICATION SYSTEM
  SEA&DRY_SHPMT Version 1

PURPOSE
  To support Functions: SPSS2110

MODULE DESCRIPTION
.
هذه الوظيفة تستخدم لدى قسم المانفيست لبناء هيكل مانفيست الباخرة

MODULE NOTES
Developed by Application Design Transformer from Function SPSS2110
Candidate Module because it is an elementary Function
Identified as a screen because not overnight and not retrieval only
.
.



TABLE USAGES
  BASE   VSSL_MFSTS                    SEL INS UPD
  BASE   MFST_FRAMES                   SEL INS UPD DEL
  BASE   VSSL_PSNGR_STATS              SEL INS UPD DEL
  BASE   MFST_ROUTES                   SEL INS UPD DEL
  BASE   MFST_PCS                      SEL INS UPD DEL

WARNINGS - 13/04/23  19:50
  01280: display length = 6, item length = 4;
  01474: Combo-box list style invalid
  01001: No PL/SQL block text for button item
         VSSL_MFSTS.MFST_LOV_BUT; Button has no functionality.
  01280: display length = 6, item length = 5;
  01362: Popup list has too many values; 6 valid values (maximum is
         5)
  01001: No PL/SQL block text for button item
         VSSL_MFSTS.SHIPS_LOV_BUT; Button has no functionality.
  01280: display length = 6, item length = 4;
  01280: display length = 25, item length = 20;
  01001: No PL/SQL block text for button item  VSSL_MFSTS.SHIPS_BUT;
          Button has no functionality.
  01001: No PL/SQL block text for button item  VSSL_MFSTS.OPEN_BLS;
         Button has no functionality.
  01001: No PL/SQL block text for button item  VSSL_MFSTS.T2AGNT;
         Button has no functionality.
  01001: No PL/SQL block text for button item  VSSL_MFSTS.T2CUSTM;
         Button has no functionality.
  01001: No PL/SQL block text for button item  VSSL_MFSTS.BAK2AGNT;
         Button has no functionality.
  01001: No PL/SQL block text for button item  VSSL_MFSTS.ACPT_BUT;
         Button has no functionality.
  01001: No PL/SQL block text for button item
         VSSL_MFSTS.CNTNRS_LOV; Button has no functionality.
  01001: No PL/SQL block text for button item  VSSL_MFSTS.BL_LOV;
         Button has no functionality.
  01196: Column Usage VSSL_MFSTS.DPTR_DT has display length 11 but
         format of length 10
  01196: Column Usage VSSL_MFSTS.UNLD_TIME has display length 15
         but format of length 19
  01280: display length = 10, item length = 4;
  01280: display length = 20, item length = 14;
  01362: Popup list has too many values; 15 valid values (maximum
         is 5)
  01280: display length = 8, item length = 5;
  01280: display length = 6, item length = 5;
  01280: display length = 6, item length = 5;
  01280: display length = 7, item length = 5;
  01280: display length = 8, item length = 5;
  01362: Popup list has too many values; 8 valid values (maximum is
         5)
  01362: Popup list has too many values; 7 valid values (maximum is
         5)
  01280: display length = 5, item length = 4;
  01280: display length = 5, item length = 4;
  01280: display length = 8, item length = 6;
  01280: display length = 5, item length = 3;
  01001: No PL/SQL block text for button item
         MFST_ROUTES.FP_LOV_BUT; Button has no functionality.
  01362: Popup list has too many values; 8 valid values (maximum is
         5)
  01362: Popup list has too many values; 7 valid values (maximum is
         5)
  01280: display length = 5, item length = 3;
  01280: display length = 36, item length = 30;
  01427: FK MR_VM_FK considered mandatory in order to link blocks
         based on tables MFST_ROUTES and VSSL_MFSTS
  01139: No validation generated on partially specified foreign key
         MFST_ROUTES.MR_VB_FK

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
| VSSL_MFSTS | VSSL_MFSTS | same as query source (default) | base-table | default/OLB | 4 | WHERE   ( VSSL_MFSTS.PORT_CD = NVL(:PARAMETER.P_MFST_PORT_CD,VSSL_MFSTS.PORT_CD) AND VSSL_MFSTS.MFST_TYPE = NVL(:PARAMETER.P_MFST_TYPE,VSSL_MFSTS.MFST_TYPE) AND VSSL_MFSTS.MFST_NBR = NVL(:GLOBAL.MFST_NBR,:PARAMETER.P_MFST_NBR) AND VSSL_MFSTS.MFST_DT = NVL(:PARAMETER.P_MFST_DT, VSSL_MFSTS.MFST_DT) ) | ORDER BY MFST_DT DESC       ,MFST_NBR DESC | default/OLB | default/OLB | false | default/OLB | CG$PAGE_1, CG$TAB_1 | cic_olb.olb:CGSO$BLOCK_NAV_NXT_BLK |
| MFST_FRAMES | MFST_FRAMES | same as query source (default) | base-table | 4 | 7 | – | – | default/OLB | default/OLB | default/OLB | default/OLB | CG$M_TAB_1 | cic_olb.olb:CGSO$BLOCK_MR |
| VSSL_PSNGR_STATS | VSSL_PSNGR_STATS | same as query source (default) | base-table | 4 | 7 | – | – | default/OLB | default/OLB | default/OLB | default/OLB | CG$M_TAB_1 | cic_olb.olb:CGSO$BLOCK_MR |
| MFST_ROUTES | MFST_ROUTES | same as query source (default) | base-table | 4 | 7 | WHERE   ( MFST_ROUTES.BL_SEQ IS NULL ) | ORDER BY ORDER_SEQ | default/OLB | default/OLB | default/OLB | default/OLB | CG$M_TAB_1 | cic_olb.olb:CGSO$BLOCK_MR |
| MFST_PCS | MFST_PCS | same as query source (default) | base-table | 4 | 7 | – | – | default/OLB | default/OLB | default/OLB | default/OLB | CG$M_TAB_1 | cic_olb.olb:CGSO$BLOCK_MR |
| CG$CTRL | – | – | control (non-DB) | default/OLB | default/OLB | – | – | default/OLB | default/OLB | default/OLB | default/OLB | – | cic_olb.olb:CGSO$BLOCK_CT |

Block `VSSL_MFSTS` comment (decoded):

```text
*******************************************************************

BLOCK NAME
  VSSL_MFSTS

TABLE COMMENT


TABLE USAGE COMMENT
  Autogenerated by App Des Transformer.

TABLE USAGES
  BASE   VSSL_MFSTS                    SEL INS UPD
  ...    PORT_CD                       SEL INS     NUL
  ...    MFST_TYPE                     SEL INS     NUL
  ...    MFST_NBR                      SEL INS     NUL
  ...    MFST_YEAR                     SEL INS UPD
  ...    MFST_DT                       SEL INS
  ...    SHPG_AGNT_NBR                 SEL INS UPD NUL
  ...    MFST_STG_CD                   SEL INS UPD
  ...    SHIP_CD                       SEL INS UPD
  ...    AGNT_MFST_NBR                 SEL INS UPD NUL
  ...    AGNT_MFST_DT                  SEL INS UPD NUL
  ...    CAPTAIN_ARBC_NAME             SEL INS UPD NUL
  ...    CAPTAIN_ENG_NAME              SEL INS UPD NUL
  ...    TANKER_GROSS_WT               SEL INS UPD NUL
  ...    TANKER_NET_WT                 SEL INS UPD NUL
  ...    TRNFR_SRCE_PORT_CD            SEL INS UPD NUL
  ...    VSSL_ARBC_NAME                SEL INS UPD NUL
  ...    ARRVL_DT                      SEL INS UPD NUL
  ...    UNLD_DT                       SEL INS UPD NUL
  ...    DPTR_DT                       SEL INS UPD NUL
  ...    UNLD_TIME                     SEL         NUL
  ...    VYG_NBR                       SEL INS UPD
  ...    TOT_PSNGRS                    SEL INS UPD NUL
  ...    MFST_RMRKS                    SEL INS UPD NUL
  ...    EDI_ACCOUNT_ID                SEL         NUL
  ...    EDI_DOC_REF_NBR               SEL         NUL
  ...    DEST_PORT_CD                  SEL INS UPD NUL

TUI DESCRIPTION


*******************************************************************
```

Block `MFST_FRAMES` comment (decoded):

```text
CG$LAYOUT_NEW_TAB_PAGE
*******************************************************************

BLOCK NAME
  MFST_FRAMES

TABLE COMMENT


TABLE USAGE COMMENT
  Autogenerated by App Des Transformer.

TABLE USAGES
  BASE   MFST_FRAMES                   SEL INS UPD DEL
  ...    SHPG_AGNT_NBR                 SEL INS     NUL
  ...    AGNT_TOT_BLS                  SEL INS UPD
  ...    EXCESS_BLS                    SEL INS UPD
  ...    SHORTAGE_BLS                  SEL INS UPD
  ...    AGNT_TOT_CNTNRS               SEL INS UPD
  ...    AGNT_TOT_LDPRMTS              SEL INS UPD NUL
  ...    PORT_CD                       SEL INS     NUL
  ...    MFST_NBR                      SEL INS     NUL
  ...    MFST_DT                       SEL INS     NUL
  ...    MFST_TYPE                     SEL INS     NUL

JOIN CONDITION
  MFST_FRAMES.PORT_CD = VSSL_MFSTS.PORT_CD
  MFST_FRAMES.MFST_NBR = VSSL_MFSTS.MFST_NBR
  MFST_FRAMES.MFST_DT = VSSL_MFSTS.MFST_DT
  MFST_FRAMES.MFST_TYPE = VSSL_MFSTS.MFST_TYPE

TUI DESCRIPTION


*******************************************************************
```

Block `VSSL_PSNGR_STATS` comment (decoded):

```text
CG$LAYOUT_NEW_TAB_PAGE
*******************************************************************

BLOCK NAME
  VSSL_PSNGR_STATS

TABLE COMMENT


TABLE USAGES
  BASE   VSSL_PSNGR_STATS              SEL INS UPD DEL
  ...    PORT_CD                       SEL INS
  ...    MFST_TYPE                     SEL INS
  ...    MFST_NBR                      SEL INS
  ...    MFST_DT                       SEL INS
  ...    STAT_SEQ                      SEL INS
  ...    CTRY_CD                       SEL INS UPD
  ...    VISA_TYPE_CD                  SEL INS UPD
  ...    PSNGRS_COUNT                  SEL INS UPD

JOIN CONDITION
  VSSL_PSNGR_STATS.PORT_CD = VSSL_MFSTS.PORT_CD
  VSSL_PSNGR_STATS.MFST_TYPE = VSSL_MFSTS.MFST_TYPE
  VSSL_PSNGR_STATS.MFST_NBR = VSSL_MFSTS.MFST_NBR
  VSSL_PSNGR_STATS.MFST_DT = VSSL_MFSTS.MFST_DT

TUI DESCRIPTION


*******************************************************************
```

Block `MFST_ROUTES` comment (decoded):

```text
CG$LAYOUT_NEW_TAB_PAGE
*******************************************************************

BLOCK NAME
  MFST_ROUTES

TABLE COMMENT


TABLE USAGE COMMENT
  Autogenerated by App Des Transformer.

TABLE USAGES
  BASE   MFST_ROUTES                   SEL INS UPD DEL
  ...    PORT_CD                       SEL INS     NUL
  ...    MFST_NBR                      SEL INS     NUL
  ...    MFST_DT                       SEL INS     NUL
  ...    ORDER_SEQ                     SEL INS UPD NUL
  ...    CTRY_CD                       SEL INS     NUL
  ...    FRGN_PORT_CD                  SEL INS     NUL
  ...    PORT_TYPE_CD                      INS     NUL
  ...    FRGN_PORT_RMRKS               SEL INS UPD NUL
  ...    MFST_TYPE                     SEL INS     NUL
  ...    ROUTE_ISN

JOIN CONDITION
  MFST_ROUTES.PORT_CD = VSSL_MFSTS.PORT_CD
  MFST_ROUTES.MFST_NBR = VSSL_MFSTS.MFST_NBR
  MFST_ROUTES.MFST_DT = VSSL_MFSTS.MFST_DT
  MFST_ROUTES.MFST_TYPE = VSSL_MFSTS.MFST_TYPE

TUI DESCRIPTION


*******************************************************************
```

Block `MFST_PCS` comment (decoded):

```text
CG$LAYOUT_NEW_TAB_PAGE
*******************************************************************

BLOCK NAME
  MFST_PCS

TABLE COMMENT


TABLE USAGES
  BASE   MFST_PCS                      SEL INS UPD DEL
  ...    PORT_CD                       SEL INS
  ...    MFST_TYPE                     SEL INS
  ...    MFST_NBR                      SEL INS
  ...    MFST_DT                       SEL INS
  ...    PORT_CNTRCTR_CD               SEL INS
  ...    PC_RMRKS                      SEL INS UPD NUL

JOIN CONDITION
  MFST_PCS.PORT_CD = VSSL_MFSTS.PORT_CD
  MFST_PCS.MFST_TYPE = VSSL_MFSTS.MFST_TYPE
  MFST_PCS.MFST_NBR = VSSL_MFSTS.MFST_NBR
  MFST_PCS.MFST_DT = VSSL_MFSTS.MFST_DT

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

### 4.5 Block `VSSL_MFSTS` (59 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | SRCE_SITE | – | CGSO$CHAR | – | – | – | false | – | – | – | – | – | false | false/false/false | – | – | – |
| 2 | TOT_CNTNR_QTY | – | CGSO$CHAR | – | – | – | false | – | – | – | – | – | false | false/false/false | – | – | – |
| 3 | TOT_BL_QTY | – | CGSO$CHAR | – | – | – | false | – | – | – | – | – | false | false/false/false | – | – | – |
| 4 | CHOSEN_FUN | – | CGSO$CHAR_MD | – | – | – | false | false | – | – | – | – | false | false/false/false | – | – | – |
| 5 | PORT_CD | – | CGSO$CHAR_ARB | Number | 4 | PORT_CD | – | true | CGFK$VSSL_MFSTS_PORT_CD | – | – | CG$PAGE_1 | – | ·/false/· | جمرك التسجيل | – | رمز الميناء - list of values available |
| 6 | PORT_CD2 | – | CGSO$LOV_BUT | – | – | – | – | – | – | – | – | CG$PAGE_1 | – | – | – | – | – |
| 7 | PORT_NAME | – | CGSO$CHAR_ARB_DO | – | 40 | – | false | false | – | – | – | CG$PAGE_1 | – | – | – | – | اسم الميناء |
| 8 | MFST_TYPE | List Item | CGSO$CHAR_ARB_DO | Number | – | MFST_TYPE | – | – | – | 1 | – | CG$PAGE_1 | – | true/·/true | نوع المانفيست | – | 1=مانفيست وارد; 2=مانفيست صادر بضائع; 3=مانفيست صادر بترول; 4=مسافنة وارد -مباشر; 5=مسافنة صادر-مباشر; 6=صادر ايداع; 7=وارد من  الايداع/اسواق حرة |
| 9 | MFST_NBR | – | CGSO$NUMBER | – | 7 | MFST_NBR | – | – | – | – | – | CG$PAGE_1 | – | ·/false/· | رقم المانفيست | – | رقم المانفيست |
| 10 | MFST_LOV_BUT | – | CGSO$LOV_BUT | – | 2 | – | false | true | – | – | – | CG$PAGE_1 | – | – | – | – | – |
| 11 | MFST_YEAR | – | CGSO$CHAR_ARB_DO | Number | 5 | MFST_YEAR | – | true | – | – | – | CG$PAGE_1 | – | true/true/true | لسنة | – | سنة المانفيست |
| 12 | MFST_DT | – | CGSO$HDATE_ARB_DO | – | – | MFST_DT | – | true | – | – | – | CG$PAGE_1 | – | ·/false/· | تاريخ المانفيست | – | تاريخ المانفيست |
| 13 | MFST_G_DT | – | CGSO$GDATE_ARB_DO | Datetime | – | – | false | – | – | – | – | CG$PAGE_1 | – | true/true/· | بالميلادي | – | تاريخ المانفيست بالميلادي |
| 14 | SHPG_AGNT_NBR | – | CGSO$NUMBER | – | 5 | SHPG_AGNT_NBR | – | true | CGFK$VSSL_MFSTS_SHPG_AGNT_NBR | – | – | CG$PAGE_1 | – | – | الوكيل الملاحي | – | رقم وكيل الشحن - list of values available |
| 15 | SHPG_AGNT_NBR2 | – | CGSO$LOV_BUT | – | – | – | – | – | – | – | – | CG$PAGE_1 | – | – | – | – | – |
| 16 | AGNT_ARBC_NAME | – | CGSO$CHAR_ARB_DO | – | 50 | – | false | false | – | – | – | CG$PAGE_1 | – | ·/·/true | – | – | اسم الوكيل عربي |
| 17 | MFST_STG_CD | List Item | CGSO$CHAR_ARB_DO | Number | – | MFST_STG_CD | – | true | – | 1 | – | CG$PAGE_1 | – | true/true/true | حالة المانفيست | – | 1=بناء الهيكل عند قسم المانفيست; 2=لدى وكيل الشحن لتعبئة البيانات; 3=مرفوض و معاد للوكيل للتعديل; 4=لدى قسم المانفيست للمراجعة; 5=مقبول و منتهي; 6=بقسم المانفيست لتصحيح بيانات بعد القبول |
| 18 | SHP_VSSL_STD_NAME | – | CGSO$CHAR_ARB_DO | – | 100 | – | false | false | – | – | – | – | false | – | اسم قياسي للباخرة | – | اسم قياسي للباخرة |
| 19 | SHIP_CD | – | CGSO$CHAR_ARB | Number | 11 | SHIP_CD | – | true | – | – | – | CG$TAB_1/CG$TAB_PAGE_1 | – | – | الباخـــــــــــرة | – | رقم تسجيل الباخرة |
| 20 | SHIPS_LOV_BUT | – | CGSO$LOV_BUT | – | 2 | – | false | – | – | – | – | CG$TAB_1/CG$TAB_PAGE_1 | – | – | – | – | – |
| 21 | VSSL_ARBC_NAME2 | – | CGSO$CHAR_ARB_DO | – | 100 | – | false | false | – | – | – | CG$TAB_1/CG$TAB_PAGE_1 | – | ·/·/true | – | – | اسم الباخرة عربي |
| 22 | SHP_VSSL_ENG_NAME | – | CGSO$CHAR_EN_DO | – | 100 | – | false | false | – | – | – | CG$TAB_1/CG$TAB_PAGE_1 | – | – | – | – | اسم الباخرة انجليزي |
| 23 | AGNT_MFST_NBR | – | CGSO$CHAR_ARB | – | 10 | AGNT_MFST_NBR | – | – | – | – | – | CG$TAB_1/CG$TAB_PAGE_2 | – | – | رقم مانفيست الوكيل | – | رقم المانفيست لدى وكيل الشحن |
| 24 | AGNT_MFST_DT | – | CGSO$GDATE_ARB | – | – | AGNT_MFST_DT | – | – | – | – | – | CG$TAB_1/CG$TAB_PAGE_2 | – | – | تاريخه | – | تاريخ مانفيست وكيل الشحن |
| 25 | CAPTAIN_ARBC_NAME | – | CGSO$CHAR_ARB | – | 50 | CAPTAIN_ARBC_NAME | – | – | – | – | – | CG$TAB_1/CG$TAB_PAGE_2 | – | – | اسم القبطان / عربي | – | اسم القبطان عربي |
| 26 | SHP_TANKER_OWNER_ARBC_NAME | – | CGSO$CHAR_ARB_DO | – | 100 | – | false | false | – | – | – | CG$TAB_1/CG$TAB_PAGE_2 | – | – | مالك الناقلة / عربي | – | اسم مالك الناقلة عربي |
| 27 | SHP_TANKER_OWNER_ENG_NAME | – | CGSO$CHAR_EN_DO | – | 100 | – | false | false | – | – | – | CG$TAB_1/CG$TAB_PAGE_2 | – | – | انجليزي | – | اسم مالك الناقلة انجليزي |
| 28 | CAPTAIN_ENG_NAME | – | CGSO$CHAR_EN | – | 50 | CAPTAIN_ENG_NAME | – | – | – | – | – | CG$TAB_1/CG$TAB_PAGE_2 | – | – | انجليزي | – | اسم القبطان انجليزي |
| 29 | TON_LABEL | – | CGSO$CHAR_ARB_DO | – | – | – | false | – | – | – | – | CG$TAB_1/CG$TAB_PAGE_2 | – | – | طن | – | Enter value for طن |
| 30 | TANKER_GROSS_WT | – | CGSO$NUMBER | – | 14 | TANKER_GROSS_WT | – | – | – | – | – | CG$TAB_1/CG$TAB_PAGE_2 | – | – | وزن الناقلة / قائم | – | الوزن القائم للناقلة |
| 31 | LABEL_G_TON | – | CGSO$CHAR_ARB_DO | – | – | – | false | – | – | – | – | CG$TAB_1/CG$TAB_PAGE_2 | – | – | طن | – | Enter value for طن |
| 32 | TANKER_NET_WT | – | CGSO$NUMBER | – | 14 | TANKER_NET_WT | – | – | – | – | – | CG$TAB_1/CG$TAB_PAGE_2 | – | – | صافي | – | الوزن الصافي |
| 33 | SHP_NTLY_CTRY_CD | – | CGSO$CHAR_ARB_DO | Number | 4 | – | false | false | – | – | – | CG$TAB_1/CG$TAB_PAGE_1 | – | ·/·/true | جنســـــــيتها | – | رمز الدولة |
| 34 | CRTY_ARBC_NAME | – | CGSO$CHAR_ARB_DO | – | 20 | – | false | false | – | – | – | CG$TAB_1/CG$TAB_PAGE_1 | – | ·/·/false | – | – | اسم الدولة عربي |
| 35 | TRNFR_SRCE_PORT_CD | – | CGSO$NUMBER | – | 4 | TRNFR_SRCE_PORT_CD | – | – | CGFK$VSSL_MFSTS_TRNFR_SRCE_POR | – | – | CG$TAB_1/CG$TAB_PAGE_1 | – | – | وارد من جمرك | – | جمرك تحويل البضاعة لمانفست بري - list of values available |
| 36 | TRNFR_SRCE_PORT_CD2 | – | CGSO$LOV_BUT | – | – | – | – | – | – | – | – | CG$TAB_1/CG$TAB_PAGE_1 | – | – | – | – | – |
| 37 | TRNFR_PORT_NAME | – | CGSO$CHAR_ARB_DO | – | 40 | – | false | false | – | – | – | CG$TAB_1/CG$TAB_PAGE_1 | – | ·/·/true | – | – | اسم الميناء العربي |
| 38 | SHIPS_BUT | – | CGSO$BUTTON | – | 5 | – | false | – | – | – | – | – | false | false/false/false | بواخر | – | – |
| 39 | OPEN_BLS | – | CGSO$BUTTON | – | 5 | – | false | – | – | – | – | – | false | false/false/false | البوالص | – | – |
| 40 | T2AGNT | – | CGSO$BUTTON | – | 4 | – | false | – | – | – | – | – | false | false/false/false | تحويل | – | – |
| 41 | T2CUSTM | – | CGSO$BUTTON | – | 4 | – | false | – | – | – | – | – | false | false/false/false | عرض | – | – |
| 42 | BAK2AGNT | – | CGSO$BUTTON | – | 4 | – | false | – | – | – | – | – | false | false/false/false | رفض | – | – |
| 43 | ACPT_BUT | – | CGSO$BUTTON | – | 4 | – | false | – | – | – | – | – | false | false/false/false | قبول | – | – |
| 44 | VSSL_ARBC_NAME | – | CGSO$CHAR | – | 100 | VSSL_ARBC_NAME | – | – | – | – | – | – | false | false/false/false | اسم الباخرة | – | اسم الباخرة |
| 45 | ARRVL_DT | – | CGSO$HDATE_ARB | – | – | ARRVL_DT | – | – | – | – | – | CG$TAB_1/CG$TAB_PAGE_1 | – | – | تاريخ الوصول | – | تاريخ الوصول للميناء |
| 46 | UNLD_DT | – | CGSO$HDATE_ARB | – | – | UNLD_DT | – | – | – | – | – | CG$TAB_1/CG$TAB_PAGE_1 | – | – | تاريخ التفريغ | – | تاريخ انتهاء التفريغ |
| 47 | CNTNRS_LOV | – | CGSO$BUTTON | – | 2 | – | false | – | – | – | – | – | false | false/false/false | ح | – | – |
| 48 | BL_LOV | – | CGSO$BUTTON | – | 2 | – | false | – | – | – | – | – | false | false/false/false | بو | – | – |
| 49 | DPTR_DT | – | CGSO$HDATE_ARB | – | – | DPTR_DT | – | – | – | – | – | CG$TAB_1/CG$TAB_PAGE_1 | – | – | تاريخ الابحار | – | تاريخ الأبحار |
| 50 | UNLD_TIME | – | CGSO$GDATE_ARB | – | 19 | UNLD_TIME | – | – | – | – | DD-MM-RRRR HH24:MI:SS | CG$TAB_1/CG$TAB_PAGE_1 | – | false/false/· | وقت التفريغ | – | Enter value for وقت التفريغ |
| 51 | VYG_NBR | – | CGSO$CHAR_ARB | – | 15 | VYG_NBR | – | true | – | – | – | CG$TAB_1/CG$TAB_PAGE_1 | – | – | رقم الرحـــــلة | – | رقم الرحلة |
| 52 | TOT_PSNGRS | – | CGSO$NUMBER | – | 6 | TOT_PSNGRS | – | – | – | – | – | CG$TAB_1/CG$TAB_PAGE_1 | – | – | عدد الركاب | – | اجمالى عدد البوالص |
| 53 | MFST_RMRKS | – | CGSO$CHAR_ARB | – | 80 | MFST_RMRKS | – | – | – | – | – | CG$TAB_1/CG$TAB_PAGE_1 | – | – | ملاحظات | – | ملاحظات |
| 54 | SHP_SHIP_STATUS | – | CGSO$CHAR_ARB_DO | Number | 2 | – | false | false | – | 1 | – | – | false | – | حالة فاعلية الباخرة | – | – |
| 55 | TRANSMISSION_LOC | – | CGSO$CHAR_ARB_DO | – | – | – | false | – | – | – | – | CG$TAB_1/CG$TAB_PAGE_3 | – | true/true/· | جهــــــــــة إدخـــــــــــــــال المانفيســــــــــت | – | Enter value for جهــــــــــة إدخـــــــــــــــال المانفيســــــــــت |
| 56 | EDI_ACCOUNT_ID | – | CGSO$CHAR_ARB_DO | – | 4 | EDI_ACCOUNT_ID | – | – | – | – | – | CG$TAB_1/CG$TAB_PAGE_3 | – | ·/·/true | رمــــز مستخدم التبـــــــــــادل الإلكترونــــــي | – | رمز مستخدم EDI |
| 57 | EDI_DOC_REF_NBR | – | CGSO$CHAR_ARB_DO | – | 14 | EDI_DOC_REF_NBR | – | – | – | – | – | CG$TAB_1/CG$TAB_PAGE_3 | – | ·/·/true | الرقم المرجعي للتبادل الإلكتروني للمانفيست | – | رقم مرجعي للمانفيست EDI |
| 58 | EDI_STA_CD | List Item | CGSO$CHAR_ARB_DO | Number | – | – | false | – | – | – | – | CG$TAB_1/CG$TAB_PAGE_3 | – | true/true/· | حالـــة التبــــــادل الإلكترونـــــــي للمانفيست | – | 0=مستلم و مقبول الكترونيا; 1=مقبول الكترونيا; 2=تمت معالجته الكترونيا; 3=انتظار استكمال البيانات الكترونيا; 4=انتظار اجراء يدوي من الموظف; 5=مرفوض الكترونيا; 6=Error; 7=زيادة; 8=انتظار اشعار استلام التعديل; 9=تم الإرسال المبدئي إلكترونيا; 10=مؤكد الوصول للميناء الجاف; 11=وصلت جزئيا الجاف-جزء لم يصل; 12=لم يصل للجاف; 13=ايقاف رسالة ال EDI |
| 59 | DEST_PORT_CD | – | CGSO$CHAR | – | 100 | DEST_PORT_CD | – | – | – | – | – | – | false | false/false/false | جمرك استقبال البيانات | – | – |

### 4.6 Block `MFST_FRAMES` (16 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | EDI_STA_CD | – | CGSO$NUMBER_MR | – | – | – | false | – | CGDV$MFST_FRAMES_EDI_STA_CD | – | – | – | false | false/false/false | – | – | - list of values available |
| 2 | EDI_STA_CD2 | – | CGSO$LOV_BUT_MR | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 3 | SHPG_AGNT_NBR | – | CGSO$NUMBER_MR | – | 5 | SHPG_AGNT_NBR | – | true | CGFK$MFST_FRAMES_SHPG_AGNT_NBR | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | ·/false/· | الوكيل | – | رقم وكيل الشحن - list of values available |
| 4 | SHPG_AGNT_NBR2 | – | CGSO$LOV_BUT_MR | – | – | – | – | – | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | – | – | – | – |
| 5 | AGNT_ARBC_NAME | – | CGSO$CHAR_ARB_DO | – | 50 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | ·/·/true | اسم وكيل الشحن | – | اسم الوكيل عربي |
| 6 | AGNT_TOT_BLS | – | CGSO$NUM_CD | Number | 5 | AGNT_TOT_BLS | – | true | – | 0 | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | – | اجمالي بوالص | – | عدد البوالص التي تخص الوكيل |
| 7 | EXCESS_BLS | – | CGSO$NUM_CD | Number | 5 | EXCESS_BLS | – | true | – | 0 | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | – | بوالص-زيادة | – | عدد البوالص الزيادة أو تحتوي طرود خارج المانفيست |
| 8 | SHORTAGE_BLS | – | CGSO$NUM_CD | Number | 5 | SHORTAGE_BLS | – | true | – | 0 | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | – | بوالص-نقص | – | عدد بوالص النقص أو التي تحتوي بضائع مدرجة بالمانفيست و لم ترد فعليا |
| 9 | ACTL_RGSTRD_BLS | – | CGSO$CHAR_ARB_DO | Number | – | – | false | – | – | 0 | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | – | بوالص مسجلة | – | Enter value for بوالص مسجلة |
| 10 | AGNT_TOT_CNTNRS | – | CGSO$NUM_CD | Number | 5 | AGNT_TOT_CNTNRS | – | true | – | 0 | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | – | اجمالى حاويات | – | عدد الحاويات |
| 11 | ACTL_RGSTRD_CNTNRS | – | CGSO$CHAR_ARB_DO | Number | – | – | false | false | – | 0 | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | – | حاويات مسجلة | – | Enter value for حاويات مسجلة |
| 12 | AGNT_TOT_LDPRMTS | – | CGSO$CHAR_ARB | Number | 5 | AGNT_TOT_LDPRMTS | – | – | – | 0 | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | – | اجمالى ت.تحميل | – | Enter value for اجمالى ت.تحميل |
| 13 | PORT_CD | – | CGSO$NUMBER_MR | – | 4 | PORT_CD | – | – | – | – | – | – | false | false/false/false | رمز المنفذ | VSSL_MFSTS.PORT_CD | جمرك التسجيل |
| 14 | MFST_NBR | – | CGSO$NUMBER_MR | – | 7 | MFST_NBR | – | – | – | – | – | – | false | false/false/false | رقم المانفيست | VSSL_MFSTS.MFST_NBR | رقم المانفيست |
| 15 | MFST_DT | – | CGSO$DATE_MR | – | – | MFST_DT | – | – | – | – | – | – | false | false/false/false | تاريخ المانفيست | VSSL_MFSTS.MFST_DT | تاريخ المانفيست |
| 16 | MFST_TYPE | – | CGSO$POP_MR | Number | 2 | MFST_TYPE | – | – | – | – | – | – | false | false/false/false | نوع المانفيست | VSSL_MFSTS.MFST_TYPE | 1=1; 2=2; 3=3; 4=4; 5=5; 6=6; 7=7 |

### 4.7 Block `VSSL_PSNGR_STATS` (10 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | PORT_CD | – | CGSO$NUMBER_MR_MD | – | 4 | PORT_CD | – | false | – | – | – | – | false | false/false/false | رمز الجمرك | VSSL_MFSTS.PORT_CD | رمز الجمرك |
| 2 | MFST_TYPE | – | CGSO$POP_MR | Number | 2 | MFST_TYPE | – | false | – | – | – | – | false | false/false/false | نوع المانفيست | VSSL_MFSTS.MFST_TYPE | 1=1; 2=2; 3=3; 4=4; 5=5; 6=6; 7=7 |
| 3 | MFST_NBR | – | CGSO$NUMBER_MR_MD | – | 7 | MFST_NBR | – | false | – | – | – | – | false | false/false/false | رقم المانفيست | VSSL_MFSTS.MFST_NBR | رقم المانفيست |
| 4 | MFST_DT | – | CGSO$DATE_MR_MD | – | – | MFST_DT | – | false | – | – | – | – | false | false/false/false | تاريخ المانفيست | VSSL_MFSTS.MFST_DT | تاريخ المانفيست |
| 5 | STAT_SEQ | – | CGSO$NUMBER_MR_MD | – | 4 | STAT_SEQ | – | false | – | – | – | – | false | false/false/false | مسلسل | – | مسلسل السطر |
| 6 | CTRY_CD | – | CGSO$NUMBER_MR_MD | – | 4 | CTRY_CD | – | true | CGFK$VSSL_PSNGR_STATS_CTRY_CD | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | – | الجنسية | – | رمز الدولة - list of values available |
| 7 | CTRY_CD2 | – | CGSO$LOV_BUT_MR | – | – | – | – | – | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | – | – | – | – |
| 8 | CRTY_ARBC_NAME | – | CGSO$CHAR_ARB_DO | – | 20 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | ·/·/true | اسم الدولة | – | اسم الدولة عربي |
| 9 | VISA_TYPE_CD | – | CGSO$POP_MR | Number | 2 | VISA_TYPE_CD | – | true | – | 1 | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | – | نوع التأشيرة | – | 1=عمل; 2=عودة; 3=مرور; 4=مجلس تعاون |
| 10 | PSNGRS_COUNT | – | CGSO$NUMBER_MR_MD | – | 6 | PSNGRS_COUNT | – | true | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | – | عدد الركاب | – | عدد الركاب |

### 4.8 Block `MFST_ROUTES` (16 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | L_CTRY_CTRY_STATUS | – | CGSO$NUMBER_MR_MD | – | 2 | – | false | false | – | 1 | – | – | false | false/false/false | الحالة | – | حالة السجل |
| 2 | PORT_CD | – | CGSO$NUMBER_MR | – | 4 | PORT_CD | – | – | – | – | – | – | false | false/false/false | جمرك المانفيست | VSSL_MFSTS.PORT_CD | جمرك المانفيست |
| 3 | MFST_NBR | – | CGSO$NUMBER_MR | – | 7 | MFST_NBR | – | – | – | – | – | – | false | false/false/false | رقم المانفيست | VSSL_MFSTS.MFST_NBR | رقم المانفيست |
| 4 | MFST_DT | – | CGSO$DATE_MR | – | – | MFST_DT | – | – | – | – | – | – | false | false/false/false | تاريخ المانفيست | VSSL_MFSTS.MFST_DT | تاريخ المانفيست |
| 5 | ORDER_SEQ | – | CGSO$NUMBER_MR | – | 5 | ORDER_SEQ | – | – | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_3 | – | – | الترتيب | – | ترتيب الجمرك في مسار الرحلة |
| 6 | CTRY_CD | – | CGSO$NUMBER_MR | – | 4 | CTRY_CD | – | – | CGFK$MFST_ROUTES_CTRY_CD | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_3 | – | ·/false/· | الدولة | – | رمز الدولة - list of values available |
| 7 | CTRY_CD2 | – | CGSO$LOV_BUT_MR | – | – | – | – | – | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_3 | – | – | – | – | – |
| 8 | CRTY_ARBC_NAME | – | CGSO$CHAR_MR_DO | – | 20 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_3 | – | ·/·/false | اسم الدولة | – | اسم الدولة عربي |
| 9 | FRGN_PORT_CD | – | CGSO$CHAR_EN_UP | – | 3 | FRGN_PORT_CD | – | – | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_3 | – | ·/false/· | ميناء | – | رمز  ميناء المسار |
| 10 | FP_LOV_BUT | – | CGSO$LOV_BUT | – | 2 | – | false | – | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_3 | – | – | – | – | – |
| 11 | FP_PORT_ENG_NAME | – | CGSO$CHAR_EN_DO | – | 40 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_3 | – | ·/·/true | اسم الميناء | – | اسم الميناء انجليزي |
| 12 | PORT_TYPE_CD | – | CGSO$CHAR_MR | – | 1 | PORT_TYPE_CD | – | – | CGDV$MFST_ROUTES_PORT_TYPE_CD | – | – | – | false | false/false/false | رمز نوع ميناء المسار | – | رمز نوع ميناء المسار - list of values available |
| 13 | PORT_TYPE_CD2 | – | CGSO$LOV_BUT_MR | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 14 | FRGN_PORT_RMRKS | – | CGSO$CHAR_MR | – | 200 | FRGN_PORT_RMRKS | – | – | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_3 | – | – | ملاحظات | – | ملاحظات |
| 15 | MFST_TYPE | – | CGSO$POP_MR | Number | 2 | MFST_TYPE | – | – | – | – | – | – | false | false/false/false | نوع المانفيست | VSSL_MFSTS.MFST_TYPE | 1=1; 2=2; 3=3; 4=4; 5=5; 6=6; 7=7 |
| 16 | ROUTE_ISN | – | CGSO$NUMBER_MR_MD | – | 11 | ROUTE_ISN | – | false | – | – | – | – | false | false/false/false | مسلسل داخلي للمسار | – | – |

### 4.9 Block `MFST_PCS` (8 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | PORT_CD | – | CGSO$NUMBER_MR_MD | – | 4 | PORT_CD | – | false | – | – | – | – | false | false/false/false | رمز الجمرك | VSSL_MFSTS.PORT_CD | رمز الجمرك |
| 2 | MFST_TYPE | – | CGSO$POP_MR | Number | 2 | MFST_TYPE | – | false | – | – | – | – | false | false/false/false | نوع المانفيست | VSSL_MFSTS.MFST_TYPE | 1=1; 2=2; 3=3; 4=4; 5=5; 6=6; 7=7 |
| 3 | MFST_NBR | – | CGSO$NUMBER_MR_MD | – | 7 | MFST_NBR | – | false | – | – | – | – | false | false/false/false | رقم المانفيست | VSSL_MFSTS.MFST_NBR | رقم المانفيست |
| 4 | MFST_DT | – | CGSO$DATE_MR_MD | – | – | MFST_DT | – | false | – | – | – | – | false | false/false/false | تاريخ المانفيست | VSSL_MFSTS.MFST_DT | تاريخ المانفيست |
| 5 | PORT_CNTRCTR_CD | – | CGSO$CHAR_MR_MD | – | 3 | PORT_CNTRCTR_CD | – | true | CGFK$MFST_PCS_PORT_CNTRCTR_CD | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_4 | – | ·/false/· | رمز  المتعهد | – | رمز الشركة المتعهدة - list of values available |
| 6 | PORT_CNTRCTR_CD2 | – | CGSO$LOV_BUT_MR | – | – | – | – | – | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_4 | – | – | – | – | – |
| 7 | L_PC_PORT_CNTRCTR_ANAME | – | CGSO$CHAR_MR_DO | – | 50 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_4 | – | – | اسم الشركة المتعهدة | – | اسم الشركة المتعهدة (عربي) |
| 8 | PC_RMRKS | – | CGSO$CHAR_MR | – | – | PC_RMRKS | – | – | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_4 | – | – | ملاحظات | – | ملاحظات |

### 4.10 Block `CG$CTRL` (3 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | CG$PAGE_1_LIST | – | CGSO$DEFAULT_ITEM_CT | – | 2000 | – | – | – | – | – | – | – | false | – | – | – | – |
| 2 | CG$WINDOWCGSO$WINDOW_1_PAGE | – | CGSO$DEFAULT_ITEM_CT | – | – | – | – | – | – | – | – | – | false | – | – | – | – |
| 3 | CG$LAST_CANVAS | – | CGSO$DEFAULT_ITEM_CT | – | – | – | – | – | – | – | – | – | false | – | – | – | – |


## 5. Relations (master–detail)

**None.** The XML contains 0 `<Relation>` elements. Base-table block(s): `VSSL_MFSTS`, `MFST_FRAMES`, `VSSL_PSNGR_STATS`, `MFST_ROUTES`, `MFST_PCS`; the other 5 are control blocks.

## 6. Triggers


### 6.0 Trigger index

| # | Level | Owner | Trigger | Lines (total / active) | Exec. hierarchy | Source | Program units called |
|---|---|---|---|---|---|---|---|
| 1 | Form | FORM | KEY-EDIT | 17 / 14 | default (Override) | XML | – |
| 2 | Form | FORM | KEY-DUPREC | 8 / 6 | default (Override) | XML | – |
| 3 | Form | FORM | PRE-FORM | 46 / 25 | default (Override) | XML | KEY_CONTROL |
| 4 | Form | FORM | WHEN-NEW-FORM-INSTANCE | 291 / 239 | default (Override) | XML | CG$WHEN_NEW_FORM_INSTANCE, CHECK_EDI_MSG_TIMER, CHECK_EDI_ROLE_ID, CHECK_TIMEOUT, CHK_USER_ALWD_OPRTNS, TOGGEL_WND |
| 5 | Form | FORM | WHEN-WINDOW-ACTIVATED | 28 / 21 | default (Override) | XML | – |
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
| 26 | Form | FORM | WHEN-NEW-BLOCK-INSTANCE | 33 / 22 | default (Override) | XML | CGLY$CANVAS_MANAGEMENT, CGLY$GET_RELATED_CANVASES |
| 27 | Form | FORM | ON-CLEAR-DETAILS | 10 / 8 | default (Override) | XML | – |
| 28 | Form | FORM | ON-POPULATE-DETAILS | 5 / 3 | default (Override) | XML | – |
| 29 | Form | FORM | KEY-CQUERY | 9 / 7 | default (Override) | XML | – |
| 30 | Form | FORM | KEY-CLRREC | 11 / 9 | default (Override) | XML | – |
| 31 | Form | FORM | KEY-NXTKEY | 6 / 4 | default (Override) | XML | – |
| 32 | Form | FORM | KEY-MENU | 8 / 3 | default (Override) | XML | CGBS$TOGGLE |
| 33 | Form | FORM | KEY-CLRFRM | 19 / 14 | default (Override) | XML | CG$WHEN_NEW_FORM_INSTANCE |
| 34 | Form | FORM | WHEN-TAB-PAGE-CHANGED | 8 / 6 | default (Override) | XML | – |
| 35 | Form | FORM | POST-DATABASE-COMMIT | 10 / 10 | default (Override) | XML | – |
| 36 | Item | LSIDE.FN1 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 37 | Item | LSIDE.FN1 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 38 | Item | LSIDE.FN1 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 39 | Item | LSIDE.FN50 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 40 | Item | LSIDE.FN50 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 41 | Item | LSIDE.FN50 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 42 | Item | LSIDE.FN2 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 43 | Item | LSIDE.FN2 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 44 | Item | LSIDE.FN2 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 45 | Item | LSIDE.FN49 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 46 | Item | LSIDE.FN49 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 47 | Item | LSIDE.FN49 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 48 | Item | LSIDE.FN3 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 49 | Item | LSIDE.FN3 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 50 | Item | LSIDE.FN3 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 51 | Item | LSIDE.FN48 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 52 | Item | LSIDE.FN48 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 53 | Item | LSIDE.FN48 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 54 | Item | LSIDE.FN4 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 55 | Item | LSIDE.FN4 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 56 | Item | LSIDE.FN4 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 57 | Item | LSIDE.FN47 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 58 | Item | LSIDE.FN47 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 59 | Item | LSIDE.FN47 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 60 | Item | LSIDE.FN5 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 61 | Item | LSIDE.FN5 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 62 | Item | LSIDE.FN5 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 63 | Item | LSIDE.FN46 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 64 | Item | LSIDE.FN46 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 65 | Item | LSIDE.FN46 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 66 | Item | LSIDE.FN6 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 67 | Item | LSIDE.FN6 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 68 | Item | LSIDE.FN6 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 69 | Item | LSIDE.FN45 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 70 | Item | LSIDE.FN45 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 71 | Item | LSIDE.FN45 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 72 | Item | LSIDE.FN7 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 73 | Item | LSIDE.FN7 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 74 | Item | LSIDE.FN7 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 75 | Item | LSIDE.FN44 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 76 | Item | LSIDE.FN44 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 77 | Item | LSIDE.FN44 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 78 | Item | LSIDE.FN8 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 79 | Item | LSIDE.FN8 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 80 | Item | LSIDE.FN8 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 81 | Item | LSIDE.FN43 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 82 | Item | LSIDE.FN43 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 83 | Item | LSIDE.FN43 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 84 | Item | LSIDE.FN9 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 85 | Item | LSIDE.FN9 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 86 | Item | LSIDE.FN9 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 87 | Item | LSIDE.FN42 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 88 | Item | LSIDE.FN42 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 89 | Item | LSIDE.FN42 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 90 | Item | LSIDE.FN10 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 91 | Item | LSIDE.FN10 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 92 | Item | LSIDE.FN10 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 93 | Item | LSIDE.FN41 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 94 | Item | LSIDE.FN41 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 95 | Item | LSIDE.FN41 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 96 | Item | LSIDE.FN11 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 97 | Item | LSIDE.FN11 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 98 | Item | LSIDE.FN11 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 99 | Item | LSIDE.FN40 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 100 | Item | LSIDE.FN40 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 101 | Item | LSIDE.FN40 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 102 | Item | LSIDE.FN12 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 103 | Item | LSIDE.FN12 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 104 | Item | LSIDE.FN12 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 105 | Item | LSIDE.FN39 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 106 | Item | LSIDE.FN39 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 107 | Item | LSIDE.FN39 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 108 | Item | LSIDE.FN13 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 109 | Item | LSIDE.FN13 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 110 | Item | LSIDE.FN13 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 111 | Item | LSIDE.FN38 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 112 | Item | LSIDE.FN38 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 113 | Item | LSIDE.FN38 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 114 | Item | LSIDE.FN14 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 115 | Item | LSIDE.FN14 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 116 | Item | LSIDE.FN14 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 117 | Item | LSIDE.FN37 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 118 | Item | LSIDE.FN37 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 119 | Item | LSIDE.FN37 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 120 | Item | LSIDE.FN15 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 121 | Item | LSIDE.FN15 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 122 | Item | LSIDE.FN15 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 123 | Item | LSIDE.FN36 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 124 | Item | LSIDE.FN36 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 125 | Item | LSIDE.FN36 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 126 | Item | LSIDE.FN16 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 127 | Item | LSIDE.FN16 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 128 | Item | LSIDE.FN16 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 129 | Item | LSIDE.FN17 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 130 | Item | LSIDE.FN17 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 131 | Item | LSIDE.FN17 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 132 | Item | LSIDE.FN34 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 133 | Item | LSIDE.FN34 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 134 | Item | LSIDE.FN34 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 135 | Item | LSIDE.FN35 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 136 | Item | LSIDE.FN35 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 137 | Item | LSIDE.FN35 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 138 | Item | LSIDE.FN18 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 139 | Item | LSIDE.FN18 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 140 | Item | LSIDE.FN18 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 141 | Item | LSIDE.FN33 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 142 | Item | LSIDE.FN33 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 143 | Item | LSIDE.FN33 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 144 | Item | LSIDE.FN19 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 145 | Item | LSIDE.FN19 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 146 | Item | LSIDE.FN19 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 147 | Item | LSIDE.FN32 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 148 | Item | LSIDE.FN32 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 149 | Item | LSIDE.FN32 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 150 | Item | LSIDE.FN20 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 151 | Item | LSIDE.FN20 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 152 | Item | LSIDE.FN20 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 153 | Item | LSIDE.FN31 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 154 | Item | LSIDE.FN31 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 155 | Item | LSIDE.FN31 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 156 | Item | LSIDE.FN21 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 157 | Item | LSIDE.FN21 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 158 | Item | LSIDE.FN21 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 159 | Item | LSIDE.FN30 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 160 | Item | LSIDE.FN30 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 161 | Item | LSIDE.FN30 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 162 | Item | LSIDE.FN22 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 163 | Item | LSIDE.FN22 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 164 | Item | LSIDE.FN22 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 165 | Item | LSIDE.FN29 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 166 | Item | LSIDE.FN29 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 167 | Item | LSIDE.FN29 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 168 | Item | LSIDE.FN23 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 169 | Item | LSIDE.FN23 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 170 | Item | LSIDE.FN23 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 171 | Item | LSIDE.FN28 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 172 | Item | LSIDE.FN28 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 173 | Item | LSIDE.FN28 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 174 | Item | LSIDE.FN24 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 175 | Item | LSIDE.FN24 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 176 | Item | LSIDE.FN24 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 177 | Item | LSIDE.FN27 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 178 | Item | LSIDE.FN27 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 179 | Item | LSIDE.FN27 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 180 | Item | LSIDE.FN25 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 181 | Item | LSIDE.FN25 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 182 | Item | LSIDE.FN25 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 183 | Item | LSIDE.FN26 | WHEN-MOUSE-ENTER | 1 / 1 | default (Override) | XML | – |
| 184 | Item | LSIDE.FN26 | WHEN-MOUSE-LEAVE | 1 / 1 | default (Override) | XML | – |
| 185 | Item | LSIDE.FN26 | WHEN-MOUSE-CLICK | 1 / 1 | default (Override) | XML | MOUSE_CLICK |
| 186 | Item | EDI_MSG.EDI_MSG_LOVE_BUT | WHEN-BUTTON-PRESSED | 1 / 1 | default (Override) | XML | EDI_MSG_LOV |
| 187 | Item | TITLE.CGSO$CHAR_ARB_ED | KEY-LISTVAL | 1 / 1 | default (Override) | XML | – |
| 188 | Item | TITLE.CGSO$CHAR_ARB_DO_ENB_Y | KEY-LISTVAL | 1 / 1 | default (Override) | XML | – |
| 189 | Item | TITLE.CGSO$CHAR_ARB_MLINE | KEY-LISTVAL | 1 / 1 | default (Override) | XML | – |
| 190 | Item | TITLE.CGSO$CHAR_ARB | KEY-LISTVAL | 1 / 1 | default (Override) | XML | – |
| 191 | Item | TITLE.CGSO$CHAR_ARB_DO | KEY-LISTVAL | 1 / 1 | default (Override) | XML | – |
| 192 | Item | TITLE.SYSTEM_DATE | WHEN-VALIDATE-ITEM | 13 / 12 | default (Override) | XML | – |
| 193 | Block | TOOLBAR | KEY-DOWN | 3 / 3 | default (Override) | XML | – |
| 194 | Block | TOOLBAR | KEY-UP | 3 / 3 | default (Override) | XML | – |
| 195 | Block | TOOLBAR | KEY-NEXT-ITEM | 10 / 10 | Before | XML | EXECUTE_FUNCTION |
| 196 | Item | TOOLBAR.SAVE | WHEN-BUTTON-PRESSED | 15 / 12 | default (Override) | XML | – |
| 197 | Item | TOOLBAR.CLEAR_ALL | WHEN-BUTTON-PRESSED | 4 / 4 | default (Override) | XML | – |
| 198 | Item | TOOLBAR.EXIT | WHEN-BUTTON-PRESSED | 19 / 15 | default (Override) | XML | – |
| 199 | Item | TOOLBAR.EXIT1 | WHEN-BUTTON-PRESSED | 42 / 38 | default (Override) | XML | KEY_CONTROL |
| 200 | Item | TOOLBAR.ENTER | WHEN-BUTTON-PRESSED | 26 / 24 | default (Override) | XML | – |
| 201 | Item | TOOLBAR.EXECUTE | WHEN-BUTTON-PRESSED | 1 / 1 | default (Override) | XML | – |
| 202 | Item | TOOLBAR.REMOVE | WHEN-BUTTON-PRESSED | 1 / 1 | default (Override) | XML | – |
| 203 | Item | TOOLBAR.LIST_VALUE | WHEN-BUTTON-PRESSED | 1 / 1 | default (Override) | XML | – |
| 204 | Item | TOOLBAR.HELP | WHEN-BUTTON-PRESSED | 10 / 9 | default (Override) | XML | – |
| 205 | Item | TOOLBAR.LAST_REC | WHEN-BUTTON-PRESSED | 1 / 1 | default (Override) | XML | – |
| 206 | Item | TOOLBAR.RE_ENTER_QUERY | WHEN-BUTTON-PRESSED | 6 / 6 | default (Override) | XML | – |
| 207 | Item | TOOLBAR.FIRST_REC | WHEN-BUTTON-PRESSED | 1 / 1 | default (Override) | XML | – |
| 208 | Item | TOOLBAR.PAGE_UP | WHEN-BUTTON-PRESSED | 1 / 1 | default (Override) | XML | – |
| 209 | Item | TOOLBAR.PAGE_DOWN | WHEN-BUTTON-PRESSED | 1 / 1 | default (Override) | XML | – |
| 210 | Item | TOOLBAR.FUN_BUT | WHEN-MOUSE-UP | 15 / 12 | default (Override) | XML | – |
| 211 | Item | TOOLBAR.FUN_BUT | WHEN-MOUSE-DOWN | 13 / 10 | default (Override) | XML | ADJ_FUNS |
| 212 | Block | VSSL_MFSTS | ON-ERROR | 96 / 74 | default (Override) | XML | CGTE$CHECK_CONSTRAINT_VIO |
| 213 | Block | VSSL_MFSTS | POST-QUERY | 110 / 103 | default (Override) | XML | CG$SPSS2110_GLOBALS, CGFK$QRY_VSSL_MFSTS_VM_SDP_FK, CGFK$QRY_VSSL_MFSTS_VM_SDP_FK2, CGFK$QRY_VSSL_MFSTS_VM_SHAG_FK, CGFK$QRY_VSSL_MFSTS_VM_SHP_FK, CHK_USER_ALWD_OPRTNS |
| 214 | Block | VSSL_MFSTS | PRE-QUERY | 74 / 64 | default (Override) | XML | CG$SPSS2110_GLOBALS |
| 215 | Block | VSSL_MFSTS | KEY-HELP | 88 / 86 | default (Override) | XML | – |
| 216 | Block | VSSL_MFSTS | POST-UPDATE | 9 / 9 | default (Override) | XML | – |
| 217 | Block | VSSL_MFSTS | PRE-DELETE | 3 / 3 | default (Override) | XML | – |
| 218 | Block | VSSL_MFSTS | PRE-INSERT | 200 / 131 | default (Override) | XML | – |
| 219 | Block | VSSL_MFSTS | PRE-UPDATE | 204 / 174 | default (Override) | XML | RESET_BLOCKS, RESET_ITEMS, UPDATE_BLS, UPDATE_MNFST_SADAD_BILLS |
| 220 | Block | VSSL_MFSTS | WHEN-CREATE-RECORD | 3 / 3 | default (Override) | XML | SET_DFLTS |
| 221 | Block | VSSL_MFSTS | WHEN-NEW-BLOCK-INSTANCE | 11 / 10 | default (Override) | XML | – |
| 222 | Block | VSSL_MFSTS | WHEN-NEW-RECORD-INSTANCE | 257 / 206 | default (Override) | XML | ADJ_FUNS, CHANGE_BLOCK_ITEMS_PROPS, SET_DFLTS |
| 223 | Item | VSSL_MFSTS.PORT_CD | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 224 | Item | VSSL_MFSTS.PORT_CD | WHEN-VALIDATE-ITEM | 79 / 74 | default (Override) | XML | CGFK$CHK_VSSL_MFSTS_VM_SDP_FK, CGFK$CHK_VSSL_MFSTS_VM_SHP_FK, CGUV$CHK_VM_ARVL_UK, CGUV$CHK_VM_UK |
| 225 | Item | VSSL_MFSTS.PORT_CD2 | WHEN-BUTTON-PRESSED | 6 / 4 | default (Override) | XML | – |
| 226 | Item | VSSL_MFSTS.PORT_NAME | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 227 | Item | VSSL_MFSTS.MFST_TYPE | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 228 | Item | VSSL_MFSTS.MFST_NBR | KEY-LISTVAL | 49 / 45 | default (Override) | XML | CALL_MFSTS_LOV |
| 229 | Item | VSSL_MFSTS.MFST_NBR | WHEN-VALIDATE-ITEM | 54 / 46 | default (Override) | XML | CGUV$CHK_VM_UK |
| 230 | Item | VSSL_MFSTS.MFST_NBR | KEY-NEXT-ITEM | 68 / 57 | default (Override) | XML | CALL_MFSTS_LOV |
| 231 | Item | VSSL_MFSTS.MFST_LOV_BUT | WHEN-BUTTON-PRESSED | 16 / 14 | default (Override) | XML | CALL_MFSTS_LOV |
| 232 | Item | VSSL_MFSTS.MFST_YEAR | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 233 | Item | VSSL_MFSTS.MFST_DT | WHEN-VALIDATE-ITEM | 26 / 19 | default (Override) | XML | – |
| 234 | Item | VSSL_MFSTS.MFST_DT | POST-CHANGE | 4 / 3 | default (Override) | XML | – |
| 235 | Item | VSSL_MFSTS.MFST_DT | WHEN-NEW-ITEM-INSTANCE | 6 / 6 | default (Override) | XML | – |
| 236 | Item | VSSL_MFSTS.MFST_G_DT | WHEN-VALIDATE-ITEM | 18 / 1 | default (Override) | XML | – |
| 237 | Item | VSSL_MFSTS.MFST_G_DT | POST-CHANGE | 3 / 3 | default (Override) | XML | – |
| 238 | Item | VSSL_MFSTS.SHPG_AGNT_NBR | KEY-LISTVAL | 43 / 40 | default (Override) | XML | CALL_AGNTS_LOV |
| 239 | Item | VSSL_MFSTS.SHPG_AGNT_NBR | WHEN-VALIDATE-ITEM | 44 / 40 | default (Override) | XML | CGFK$CHK_VSSL_MFSTS_VM_SHAG_FK |
| 240 | Item | VSSL_MFSTS.SHPG_AGNT_NBR | KEY-NEXT-ITEM | 11 / 11 | default (Override) | XML | – |
| 241 | Item | VSSL_MFSTS.SHPG_AGNT_NBR2 | WHEN-BUTTON-PRESSED | 6 / 4 | default (Override) | XML | – |
| 242 | Item | VSSL_MFSTS.AGNT_ARBC_NAME | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 243 | Item | VSSL_MFSTS.MFST_STG_CD | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 244 | Item | VSSL_MFSTS.SHP_VSSL_STD_NAME | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 245 | Item | VSSL_MFSTS.SHIP_CD | KEY-LISTVAL | 37 / 35 | default (Override) | XML | CALL_SHIPS_LOV |
| 246 | Item | VSSL_MFSTS.SHIP_CD | WHEN-VALIDATE-ITEM | 116 / 97 | default (Override) | XML | CGFK$CHK_VSSL_MFSTS_VM_SHP_FK, CGUV$CHK_VM_ARVL_UK, CGUV$CHK_VM_UK, DSP_SHIP_DATA |
| 247 | Item | VSSL_MFSTS.SHIP_CD | KEY-NEXT-ITEM | 10 / 9 | default (Override) | XML | – |
| 248 | Item | VSSL_MFSTS.SHIPS_LOV_BUT | WHEN-BUTTON-PRESSED | 6 / 4 | default (Override) | XML | CALL_SHIPS_LOV |
| 249 | Item | VSSL_MFSTS.VSSL_ARBC_NAME2 | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 250 | Item | VSSL_MFSTS.SHP_VSSL_ENG_NAME | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 251 | Item | VSSL_MFSTS.AGNT_MFST_NBR | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 252 | Item | VSSL_MFSTS.AGNT_MFST_NBR | WHEN-NEW-ITEM-INSTANCE | 7 / 7 | default (Override) | XML | – |
| 253 | Item | VSSL_MFSTS.AGNT_MFST_DT | WHEN-VALIDATE-ITEM | 20 / 1 | default (Override) | XML | – |
| 254 | Item | VSSL_MFSTS.AGNT_MFST_DT | KEY-LISTVAL | 26 / 25 | default (Override) | XML | – |
| 255 | Item | VSSL_MFSTS.AGNT_MFST_DT | KEY-F4 | 26 / 25 | default (Override) | XML | – |
| 256 | Item | VSSL_MFSTS.CAPTAIN_ARBC_NAME | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 257 | Item | VSSL_MFSTS.SHP_TANKER_OWNER_ARBC_NAME | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 258 | Item | VSSL_MFSTS.SHP_TANKER_OWNER_ENG_NAME | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 259 | Item | VSSL_MFSTS.CAPTAIN_ENG_NAME | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 260 | Item | VSSL_MFSTS.TON_LABEL | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 261 | Item | VSSL_MFSTS.TANKER_GROSS_WT | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 262 | Item | VSSL_MFSTS.TANKER_GROSS_WT | WHEN-VALIDATE-ITEM | 9 / 7 | default (Override) | XML | – |
| 263 | Item | VSSL_MFSTS.LABEL_G_TON | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 264 | Item | VSSL_MFSTS.TANKER_NET_WT | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 265 | Item | VSSL_MFSTS.TANKER_NET_WT | KEY-NEXT-ITEM | 7 / 6 | default (Override) | XML | – |
| 266 | Item | VSSL_MFSTS.TANKER_NET_WT | WHEN-VALIDATE-ITEM | 21 / 14 | default (Override) | XML | – |
| 267 | Item | VSSL_MFSTS.SHP_NTLY_CTRY_CD | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 268 | Item | VSSL_MFSTS.CRTY_ARBC_NAME | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 269 | Item | VSSL_MFSTS.TRNFR_SRCE_PORT_CD | KEY-LISTVAL | 74 / 64 | default (Override) | XML | – |
| 270 | Item | VSSL_MFSTS.TRNFR_SRCE_PORT_CD | WHEN-VALIDATE-ITEM | 51 / 41 | default (Override) | XML | CGFK$CHK_VSSL_MFSTS_VM_SDP_FK2, CGSF$CLRLU_VSSL_MFSTS_VM_SDP_F |
| 271 | Item | VSSL_MFSTS.TRNFR_SRCE_PORT_CD2 | WHEN-BUTTON-PRESSED | 6 / 4 | default (Override) | XML | – |
| 272 | Item | VSSL_MFSTS.TRNFR_PORT_NAME | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 273 | Item | VSSL_MFSTS.SHIPS_BUT | WHEN-BUTTON-PRESSED | 3 / 3 | default (Override) | XML | OPEN_SHIPS_FRM |
| 274 | Item | VSSL_MFSTS.OPEN_BLS | WHEN-BUTTON-PRESSED | 3 / 3 | default (Override) | XML | OPEN_MFST_DTLS_FRM |
| 275 | Item | VSSL_MFSTS.T2AGNT | WHEN-BUTTON-PRESSED | 11 / 9 | default (Override) | XML | CHK_FRAME_EXIST, CHNG_MFST_STG |
| 276 | Item | VSSL_MFSTS.T2CUSTM | WHEN-BUTTON-PRESSED | 16 / 12 | default (Override) | XML | CHNG_MFST_STG |
| 277 | Item | VSSL_MFSTS.BAK2AGNT | WHEN-BUTTON-PRESSED | 3 / 3 | default (Override) | XML | CHNG_MFST_STG |
| 278 | Item | VSSL_MFSTS.ACPT_BUT | WHEN-BUTTON-PRESSED | 14 / 13 | default (Override) | XML | CHNG_MFST_STG |
| 279 | Item | VSSL_MFSTS.ARRVL_DT | KEY-LISTVAL | 26 / 25 | default (Override) | XML | – |
| 280 | Item | VSSL_MFSTS.ARRVL_DT | KEY-F4 | 26 / 25 | default (Override) | XML | – |
| 281 | Item | VSSL_MFSTS.ARRVL_DT | WHEN-VALIDATE-ITEM | 73 / 57 | default (Override) | XML | CGUV$CHK_VM_ARVL_UK |
| 282 | Item | VSSL_MFSTS.UNLD_DT | KEY-LISTVAL | 26 / 25 | default (Override) | XML | – |
| 283 | Item | VSSL_MFSTS.UNLD_DT | KEY-F4 | 26 / 25 | default (Override) | XML | – |
| 284 | Item | VSSL_MFSTS.UNLD_DT | WHEN-VALIDATE-ITEM | 39 / 30 | default (Override) | XML | – |
| 285 | Item | VSSL_MFSTS.CNTNRS_LOV | WHEN-BUTTON-PRESSED | 3 / 3 | default (Override) | XML | CALL_CNTNRS_LOV |
| 286 | Item | VSSL_MFSTS.BL_LOV | WHEN-BUTTON-PRESSED | 3 / 3 | default (Override) | XML | CALL_BLS_LOV |
| 287 | Item | VSSL_MFSTS.DPTR_DT | KEY-LISTVAL | 26 / 25 | default (Override) | XML | – |
| 288 | Item | VSSL_MFSTS.DPTR_DT | KEY-F4 | 26 / 25 | default (Override) | XML | – |
| 289 | Item | VSSL_MFSTS.DPTR_DT | WHEN-VALIDATE-ITEM | 62 / 50 | default (Override) | XML | – |
| 290 | Item | VSSL_MFSTS.UNLD_TIME | WHEN-VALIDATE-ITEM | 20 / 1 | default (Override) | XML | – |
| 291 | Item | VSSL_MFSTS.UNLD_TIME | KEY-LISTVAL | 26 / 25 | default (Override) | XML | – |
| 292 | Item | VSSL_MFSTS.UNLD_TIME | KEY-F4 | 26 / 25 | default (Override) | XML | – |
| 293 | Item | VSSL_MFSTS.VYG_NBR | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 294 | Item | VSSL_MFSTS.TOT_PSNGRS | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 295 | Item | VSSL_MFSTS.MFST_RMRKS | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 296 | Item | VSSL_MFSTS.MFST_RMRKS | KEY-NEXT-ITEM | 10 / 8 | default (Override) | XML | – |
| 297 | Item | VSSL_MFSTS.SHP_SHIP_STATUS | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 298 | Item | VSSL_MFSTS.TRANSMISSION_LOC | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 299 | Item | VSSL_MFSTS.EDI_ACCOUNT_ID | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 300 | Item | VSSL_MFSTS.EDI_DOC_REF_NBR | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 301 | Item | VSSL_MFSTS.EDI_STA_CD | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 302 | Block | MFST_FRAMES | POST-QUERY | 30 / 24 | default (Override) | XML | CG$SPSS2110_GLOBALS, CGFK$QRY_MFST_FRAMES_MF_SHAG_F, DSP_RGSTRD_BLS_CNTS |
| 303 | Block | MFST_FRAMES | PRE-QUERY | 55 / 46 | default (Override) | XML | CG$SPSS2110_GLOBALS |
| 304 | Block | MFST_FRAMES | ON-ERROR | 80 / 58 | default (Override) | XML | CGTE$CHECK_CONSTRAINT_VIO |
| 305 | Block | MFST_FRAMES | KEY-HELP | 32 / 30 | default (Override) | XML | – |
| 306 | Block | MFST_FRAMES | KEY-DELREC | 3 / 3 | default (Override) | XML | – |
| 307 | Block | MFST_FRAMES | POST-DELETE | 3 / 3 | default (Override) | XML | – |
| 308 | Block | MFST_FRAMES | POST-INSERT | 4 / 3 | default (Override) | XML | – |
| 309 | Block | MFST_FRAMES | POST-RECORD | 4 / 4 | default (Override) | XML | CHK_FRAME_BLS, CHK_FRAME_CNTNRS |
| 310 | Block | MFST_FRAMES | POST-UPDATE | 3 / 3 | default (Override) | XML | – |
| 311 | Block | MFST_FRAMES | PRE-DELETE | 32 / 27 | default (Override) | XML | – |
| 312 | Block | MFST_FRAMES | PRE-INSERT | 23 / 18 | default (Override) | XML | – |
| 313 | Block | MFST_FRAMES | PRE-UPDATE | 20 / 18 | default (Override) | XML | – |
| 314 | Block | MFST_FRAMES | WHEN-NEW-BLOCK-INSTANCE | 3 / 3 | default (Override) | XML | – |
| 315 | Block | MFST_FRAMES | WHEN-NEW-RECORD-INSTANCE | 89 / 89 | default (Override) | XML | ADJ_FUNS |
| 316 | Block | MFST_FRAMES | WHEN-VALIDATE-RECORD | 3 / 3 | default (Override) | XML | CHK_FRAME_BLS |
| 317 | Item | MFST_FRAMES.EDI_STA_CD | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 318 | Item | MFST_FRAMES.EDI_STA_CD2 | WHEN-BUTTON-PRESSED | 6 / 4 | default (Override) | XML | – |
| 319 | Item | MFST_FRAMES.SHPG_AGNT_NBR | KEY-LISTVAL | 44 / 40 | default (Override) | XML | CALL_AGNTS_LOV |
| 320 | Item | MFST_FRAMES.SHPG_AGNT_NBR | WHEN-VALIDATE-ITEM | 81 / 59 | default (Override) | XML | CGFK$CHK_MFST_FRAMES_MF_SHAG_F, CGUV$CHK_MF_PK |
| 321 | Item | MFST_FRAMES.SHPG_AGNT_NBR | KEY-NEXT-ITEM | 11 / 11 | default (Override) | XML | – |
| 322 | Item | MFST_FRAMES.SHPG_AGNT_NBR2 | WHEN-BUTTON-PRESSED | 6 / 4 | default (Override) | XML | – |
| 323 | Item | MFST_FRAMES.AGNT_ARBC_NAME | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 324 | Item | MFST_FRAMES.AGNT_TOT_BLS | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 325 | Item | MFST_FRAMES.AGNT_TOT_BLS | WHEN-VALIDATE-ITEM | 5 / 3 | default (Override) | XML | – |
| 326 | Item | MFST_FRAMES.EXCESS_BLS | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 327 | Item | MFST_FRAMES.EXCESS_BLS | WHEN-VALIDATE-ITEM | 5 / 3 | default (Override) | XML | – |
| 328 | Item | MFST_FRAMES.SHORTAGE_BLS | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 329 | Item | MFST_FRAMES.SHORTAGE_BLS | WHEN-VALIDATE-ITEM | 5 / 3 | default (Override) | XML | – |
| 330 | Item | MFST_FRAMES.ACTL_RGSTRD_BLS | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 331 | Item | MFST_FRAMES.AGNT_TOT_CNTNRS | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 332 | Item | MFST_FRAMES.AGNT_TOT_CNTNRS | WHEN-VALIDATE-ITEM | 3 / 3 | default (Override) | XML | CHK_FRAME_CNTNRS |
| 333 | Item | MFST_FRAMES.ACTL_RGSTRD_CNTNRS | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 334 | Item | MFST_FRAMES.AGNT_TOT_LDPRMTS | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 335 | Item | MFST_FRAMES.AGNT_TOT_LDPRMTS | WHEN-VALIDATE-ITEM | 14 / 12 | default (Override) | XML | – |
| 336 | Item | MFST_FRAMES.PORT_CD | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 337 | Item | MFST_FRAMES.MFST_NBR | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 338 | Block | VSSL_PSNGR_STATS | POST-QUERY | 26 / 21 | default (Override) | XML | CG$SPSS2110_GLOBALS, CGFK$QRY_VSSL_PSNGR_STATS_VPSS |
| 339 | Block | VSSL_PSNGR_STATS | PRE-QUERY | 55 / 46 | default (Override) | XML | CG$SPSS2110_GLOBALS |
| 340 | Block | VSSL_PSNGR_STATS | ON-ERROR | 80 / 58 | default (Override) | XML | CGTE$CHECK_CONSTRAINT_VIO |
| 341 | Block | VSSL_PSNGR_STATS | KEY-HELP | 32 / 30 | default (Override) | XML | – |
| 342 | Block | VSSL_PSNGR_STATS | PRE-DELETE | 13 / 13 | default (Override) | XML | – |
| 343 | Block | VSSL_PSNGR_STATS | PRE-INSERT | 26 / 22 | default (Override) | XML | – |
| 344 | Block | VSSL_PSNGR_STATS | PRE-UPDATE | 13 / 13 | default (Override) | XML | – |
| 345 | Block | VSSL_PSNGR_STATS | WHEN-NEW-RECORD-INSTANCE | 10 / 9 | default (Override) | XML | – |
| 346 | Item | VSSL_PSNGR_STATS.CTRY_CD | WHEN-VALIDATE-ITEM | 30 / 28 | default (Override) | XML | CGFK$CHK_VSSL_PSNGR_STATS_V2 |
| 347 | Item | VSSL_PSNGR_STATS.CTRY_CD | KEY-LISTVAL | 32 / 32 | default (Override) | XML | – |
| 348 | Item | VSSL_PSNGR_STATS.CTRY_CD2 | WHEN-BUTTON-PRESSED | 6 / 4 | default (Override) | XML | – |
| 349 | Item | VSSL_PSNGR_STATS.CRTY_ARBC_NAME | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 350 | Block | MFST_ROUTES | PRE-INSERT | 68 / 58 | default (Override) | XML | CGSF$CLRLU_MFST_ROUTES_MR_FP_F, CGUI$GET_NEXT_SEA_ROUTE_ISN_SE |
| 351 | Block | MFST_ROUTES | KEY-DUPREC | 23 / 15 | default (Override) | XML | – |
| 352 | Block | MFST_ROUTES | POST-QUERY | 33 / 28 | default (Override) | XML | CG$SPSS2110_GLOBALS, CGFK$QRY_MFST_ROUTES_MR_FP_FK |
| 353 | Block | MFST_ROUTES | PRE-QUERY | 56 / 47 | default (Override) | XML | CG$SPSS2110_GLOBALS |
| 354 | Block | MFST_ROUTES | ON-ERROR | 82 / 60 | default (Override) | XML | CGTE$CHECK_CONSTRAINT_VIO |
| 355 | Block | MFST_ROUTES | KEY-HELP | 46 / 44 | default (Override) | XML | – |
| 356 | Block | MFST_ROUTES | KEY-DELREC | 3 / 3 | default (Override) | XML | – |
| 357 | Block | MFST_ROUTES | POST-DELETE | 3 / 3 | default (Override) | XML | – |
| 358 | Block | MFST_ROUTES | POST-INSERT | 3 / 3 | default (Override) | XML | – |
| 359 | Block | MFST_ROUTES | POST-UPDATE | 4 / 3 | default (Override) | XML | – |
| 360 | Block | MFST_ROUTES | PRE-DELETE | 20 / 18 | default (Override) | XML | – |
| 361 | Block | MFST_ROUTES | PRE-UPDATE | 9 / 9 | default (Override) | XML | – |
| 362 | Block | MFST_ROUTES | WHEN-CREATE-RECORD | 3 / 3 | default (Override) | XML | – |
| 363 | Block | MFST_ROUTES | WHEN-NEW-RECORD-INSTANCE | 6 / 6 | default (Override) | XML | – |
| 364 | Item | MFST_ROUTES.PORT_CD | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 365 | Item | MFST_ROUTES.MFST_NBR | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 366 | Item | MFST_ROUTES.ORDER_SEQ | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 367 | Item | MFST_ROUTES.CTRY_CD | KEY-LISTVAL | 49 / 44 | default (Override) | XML | CALL_CTRY_LOV |
| 368 | Item | MFST_ROUTES.CTRY_CD | WHEN-VALIDATE-ITEM | 49 / 42 | default (Override) | XML | CGFK$CHK_MFST_ROUTES_MR_FP_FK, CGSF$CLRLU_MFST_ROUTES_MR_FP_F |
| 369 | Item | MFST_ROUTES.CTRY_CD2 | WHEN-BUTTON-PRESSED | 6 / 4 | default (Override) | XML | – |
| 370 | Item | MFST_ROUTES.FRGN_PORT_CD | KEY-LISTVAL | 52 / 48 | default (Override) | XML | CALL_FRGN_PORTS_LOV |
| 371 | Item | MFST_ROUTES.FRGN_PORT_CD | WHEN-VALIDATE-ITEM | 48 / 43 | default (Override) | XML | CGFK$CHK_MFST_ROUTES_MR_FP_FK, CGSF$CLRLU_MFST_ROUTES_MR_FP_F |
| 372 | Item | MFST_ROUTES.FP_LOV_BUT | WHEN-BUTTON-PRESSED | 24 / 7 | default (Override) | XML | – |
| 373 | Item | MFST_ROUTES.FP_PORT_ENG_NAME | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 374 | Item | MFST_ROUTES.PORT_TYPE_CD | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 375 | Item | MFST_ROUTES.PORT_TYPE_CD | WHEN-VALIDATE-ITEM | 15 / 13 | default (Override) | XML | CGSF$CLRLU_MFST_ROUTES_MR_FP_F |
| 376 | Item | MFST_ROUTES.PORT_TYPE_CD2 | WHEN-BUTTON-PRESSED | 6 / 4 | default (Override) | XML | – |
| 377 | Item | MFST_ROUTES.FRGN_PORT_RMRKS | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 378 | Block | MFST_PCS | POST-QUERY | 26 / 21 | default (Override) | XML | CG$SPSS2110_GLOBALS, CGFK$QRY_MFST_PCS_MPC_PC_FK |
| 379 | Block | MFST_PCS | PRE-QUERY | 55 / 46 | default (Override) | XML | CG$SPSS2110_GLOBALS |
| 380 | Block | MFST_PCS | ON-ERROR | 80 / 58 | default (Override) | XML | CGTE$CHECK_CONSTRAINT_VIO |
| 381 | Block | MFST_PCS | KEY-HELP | 32 / 30 | default (Override) | XML | – |
| 382 | Block | MFST_PCS | WHEN-NEW-RECORD-INSTANCE | 7 / 6 | default (Override) | XML | – |
| 383 | Item | MFST_PCS.PORT_CNTRCTR_CD | KEY-LISTVAL | 64 / 56 | default (Override) | XML | – |
| 384 | Item | MFST_PCS.PORT_CNTRCTR_CD | WHEN-VALIDATE-ITEM | 58 / 51 | default (Override) | XML | CGFK$CHK_MFST_PCS_MPC_PC_FK, CGUV$CHK_MPC_PK |
| 385 | Item | MFST_PCS.PORT_CNTRCTR_CD2 | WHEN-BUTTON-PRESSED | 6 / 4 | default (Override) | XML | – |
| 386 | Item | MFST_PCS.PC_RMRKS | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |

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
- Lines: 46 total / 25 active (non-blank, non-comment)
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


BEGIN
--:global.current_ver := 4;            -- Yasser Hassan
--:global.current_DT  := '06-07-2024'; -- Yasser Hassan CRQ33321

--:global.current_ver := 5;            -- AYMAN GAD
--:global.current_DT  := '17-10-2024'; -- CRQ38218

:global.current_ver := 6;            -- AYMAN GAD
:global.current_DT  := '19-06-2025'; -- CRQ38218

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

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override)
- Lines: 291 total / 239 active (non-blank, non-comment)
- Built-ins: CREATE_TIMER, EXECUTE_QUERY, EXIT_FORM, FIND_TIMER, GET_VIEW_PROPERTY, GET_WINDOW_PROPERTY, GO_ITEM, ID_NULL, SET_ITEM_PROPERTY, SET_TAB_PAGE_PROPERTY, SET_TIMER, SET_VIEW_PROPERTY, SET_WINDOW_PROPERTY
- Program units (form): CG$WHEN_NEW_FORM_INSTANCE, CHECK_EDI_MSG_TIMER, CHECK_EDI_ROLE_ID, CHECK_TIMEOUT, CHK_USER_ALWD_OPRTNS, TOGGEL_WND
- Library / DB package calls: CGBS2$.SET_COORD_STYLE, CGBS2$.SET_QRY_ON_ENTRY, CGTE$OTHER_EXCEPTIONS, GNRL.GET_CUSTOMS_SETTING, INTRFACE.MAKE_FIELD_ENTRABLE, SEC_DLL.ISWNDCAPTIONDISPLAYED, STR.DISPALERT, STR.DISPARBMSG, SYS.DBMS_APPLICATION_INFO.SET_MODULE, TMPLT.ENB_DIS_FUN_BUT, TMPLT.LOAD_FUNCTIONS, WIN_API_SESSION.TIMEOUT_START_TIMER, WIN_API_UTILITY.GET_ACTIVE_WINDOW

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
 	 --SET_VIEW_PROPERTY('TOOLBAR', display_position, x,y);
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
    WHERE sysobj_id = :parameter.p_module_id;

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
  CGBS2$.SET_COORD_STYLE( 'F' );
  CGBS2$.SET_QRY_ON_ENTRY( 'Y' );
  BEGIN
    CG$WHEN_NEW_FORM_INSTANCE;
  EXCEPTION
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
END;

DECLARE
 VAR_ALLOW_PSNGRS VARCHAR2(200);
 VAR_MFST_DT_CHK_DAYS VARCHAR2(200);
BEGIN
 BEGIN
  SELECT VAR_VALUE INTO VAR_ALLOW_PSNGRS
  FROM SC_PORT_SETTING
  WHERE VAR_NAME = 'ALLOW_PSNGRS';
 EXCEPTION
  WHEN NO_DATA_FOUND THEN
   VAR_ALLOW_PSNGRS := 'N';
 END;
 BEGIN
  SELECT VAR_VALUE INTO VAR_MFST_DT_CHK_DAYS
  FROM SC_PORT_SETTING
  WHERE SYSOBJ_ID = 18
  AND VAR_NAME = 'MFST_DT_CHK_DAYS';
  :PARAMETER.MFST_DT_CHK_DAYS := TO_NUMBER(VAR_MFST_DT_CHK_DAYS);
 EXCEPTION
  WHEN OTHERS THEN
   :PARAMETER.MFST_DT_CHK_DAYS := 15;
 END;
 IF VAR_ALLOW_PSNGRS = 'N' THEN
  SET_ITEM_PROPERTY('VSSL_MFSTS.TOT_PSNGRS',VISIBLE,PROPERTY_FALSE);
 ELSE
  SET_ITEM_PROPERTY('VSSL_MFSTS.TOT_PSNGRS',VISIBLE,PROPERTY_TRUE);
 END IF;
IF :VSSL_MFSTS.MFST_TYPE <> 1 THEN
 SET_TAB_PAGE_PROPERTY('CG$M_TAB_1_PAGE_2',VISIBLE,PROPERTY_FALSE);
ELSE
 SET_TAB_PAGE_PROPERTY('CG$M_TAB_1_PAGE_2',VISIBLE,PROPERTY_TRUE);
END IF;


IF :VSSL_MFSTS.MFST_TYPE <> 2 THEN
  INTRFACE.MAKE_FIELD_ENTRABLE('MFST_FRAMES.AGNT_TOT_LDPRMTS',FALSE);
  SET_ITEM_PROPERTY('MFST_FRAMES.AGNT_TOT_LDPRMTS',VISIBLE,PROPERTY_FALSE);
ELSE
  INTRFACE.MAKE_FIELD_ENTRABLE('MFST_FRAMES.AGNT_TOT_LDPRMTS',TRUE);
  SET_ITEM_PROPERTY('MFST_FRAMES.AGNT_TOT_LDPRMTS',VISIBLE,PROPERTY_TRUE);
END IF;

:GLOBAL.ADD_DPTR_CHNG_ACTVTY := 0;
:GLOBAL.ORG_DPTR_DT := NULL;

:GLOBAL.ADD_UNLD_CHNG_ACTVTY := 0;
:GLOBAL.ROWID := -1;
------------------------------------------------------------------------------------------
	IF :PARAMETER.P_USER_TYPE = 3 AND :PARAMETER.P_SHPG_AGNT_NBR IS NULL
	THEN
		--STR.DISPALERT('لا يمكن التعرف على رمز وكيل الشحن..راجع المساندة الفنية','ERROR');
		STR.DISPARBMSG(18,70,'ERROR');
		EXIT_FORM(NO_VALIDATE);
	END IF;
------------------------------------------------------------------------------------------
	GO_ITEM('VSSL_MFSTS.MFST_NBR');
	IF :PARAMETER.P_CURR_PORT_CD != 99 AND  :PARAMETER.P_CURR_PORT_CD != 34
	THEN
		INTRFACE.MAKE_FIELD_ENTRABLE('VSSL_MFSTS.PORT_CD',FALSE);
	END IF;

	SET_ITEM_PROPERTY('MFST_LOV_BUT',NAVIGABLE,PROPERTY_FALSE);
	SET_ITEM_PROPERTY('SHIPS_LOV_BUT',NAVIGABLE,PROPERTY_FALSE);
	SET_ITEM_PROPERTY('FP_LOV_BUT',NAVIGABLE,PROPERTY_FALSE);

	IF :VSSL_MFSTS.MFST_TYPE != 3	-- NOT OIL MFST
	 THEN
	 	SET_TAB_PAGE_PROPERTY('CG$TAB_PAGE_2',VISIBLE,PROPERTY_FALSE);
		SET_ITEM_PROPERTY('AGNT_MFST_NBR',NAVIGABLE,PROPERTY_FALSE);
		SET_ITEM_PROPERTY('AGNT_MFST_DT',NAVIGABLE,PROPERTY_FALSE);
		SET_ITEM_PROPERTY('CAPTAIN_ARBC_NAME',NAVIGABLE,PROPERTY_FALSE);
		SET_ITEM_PROPERTY('CAPTAIN_ENG_NAME',NAVIGABLE,PROPERTY_FALSE);
		SET_ITEM_PROPERTY('TANKER_GROSS_WT',NAVIGABLE,PROPERTY_FALSE);
		SET_ITEM_PROPERTY('TANKER_NET_WT',NAVIGABLE,PROPERTY_FALSE);
	END IF;


	IF :VSSL_MFSTS.MFST_TYPE IN(1,2) AND :PARAMETER.P_TRNFRD_MFST IS NOT NULL	-- TRANSFERED MFST FROM ANOTHER PORT
	THEN
	  SET_ITEM_PROPERTY('SHIP_CD',PROMPT_TEXT,'وســيلة النقــل');
	  SET_ITEM_PROPERTY('VYG_NBR',PROMPT_TEXT,'رقم اللوحــــــــة');
	  SET_ITEM_PROPERTY('DPTR_DT',PROMPT_TEXT,'تاريخ المغادرة');
	IF :VSSL_MFSTS.MFST_TYPE=2
	THEN
		SET_ITEM_PROPERTY('TRNFR_SRCE_PORT_CD',PROMPT_TEXT,'صادرالى جمرك');
	END IF;
	ELSE
	  SET_ITEM_PROPERTY('SHIP_CD',PROMPT_TEXT,'البـاخــــــــــرة');
	  SET_ITEM_PROPERTY('VYG_NBR',PROMPT_TEXT,'رقم الرحـــــــلة');
	  SET_ITEM_PROPERTY('TRNFR_SRCE_PORT_CD',VISIBLE,PROPERTY_FALSE);
	  SET_ITEM_PROPERTY('TRNFR_SRCE_PORT_CD2',VISIBLE,PROPERTY_FALSE);
	  SET_ITEM_PROPERTY('TRNFR_PORT_NAME',VISIBLE,PROPERTY_FALSE);
	END IF;

	IF :VSSL_MFSTS.MFST_TYPE NOT IN (2,3,5)	-- NOT EXPORT MANIFEST
	THEN
		SET_ITEM_PROPERTY('DPTR_DT',VISIBLE,PROPERTY_FALSE);
	ELSIF :VSSL_MFSTS.MFST_TYPE IN (2,3,5)		-- EXPORT
	THEN
		SET_ITEM_PROPERTY('VSSL_MFSTS.DPTR_DT',VISIBLE, PROPERTY_TRUE);
		SET_ITEM_PROPERTY('VSSL_MFSTS.UNLD_DT',VISIBLE, PROPERTY_FALSE);
		SET_ITEM_PROPERTY('MFST_FRAMES.EXCESS_BLS',ENABLED, PROPERTY_FALSE);
		SET_ITEM_PROPERTY('MFST_FRAMES.SHORTAGE_BLS',ENABLED, PROPERTY_FALSE);
		IF :VSSL_MFSTS.MFST_TYPE = 3
		THEN
			SET_ITEM_PROPERTY('MFST_FRAMES.AGNT_TOT_CNTNRS',VISIBLE, PROPERTY_FALSE);
			SET_ITEM_PROPERTY('MFST_FRAMES.ACTL_RGSTRD_CNTNRS',VISIBLE, PROPERTY_FALSE);
		ELSIF :VSSL_MFSTS.MFST_TYPE = 5
		THEN
			SET_ITEM_PROPERTY('MFST_FRAMES.AGNT_TOT_BLS',ENABLED, PROPERTY_FALSE);

	-- Begin Added by A.Hassan on 08-11-2004 upon request of JIS
			SET_ITEM_PROPERTY('VSSL_MFSTS.DPTR_DT',PROMPT_TEXT,'تاريخ التحميل');
	-- End Added by A.Hassan on 08-11-2004 upon request of JIS

		END IF;

	END IF;
-------------------------------------------
	:GLOBAL.VAR_EDI_START_DATE := NULL;
	BEGIN
		SELECT VAR_VALUE
		INTO   :GLOBAL.VAR_EDI_START_DATE
		FROM   SC_PORT_SETTING
		WHERE  VAR_NAME = 'EDI_START_DATE'
		  AND  SYSOBJ_ID = 999;
	EXCEPTION
		WHEN NO_DATA_FOUND THEN
			:GLOBAL.VAR_EDI_START_DATE := NULL;
	END;

-------------------------------------------
	IF :PARAMETER.P_MFST_NBR IS NOT NULL
	THEN
		EXECUTE_QUERY;
	ELSE
		CHK_USER_ALWD_OPRTNS;
	END IF;
-------------------------------------------
IF NVL(GNRL.GET_CUSTOMS_SETTING ('CNTNR_TIME',18),0) = 1 THEN

	IF :VSSL_MFSTS.MFST_TYPE = 2 THEN /*ADDED BY MOSTAFA SOLIMAN 14/02/2021 DM-196*/
		SET_ITEM_PROPERTY('VSSL_MFSTS.UNLD_TIME',VISIBLE,PROPERTY_FALSE); --صادر---
	ELSIF :VSSL_MFSTS.MFST_TYPE = 1 THEN
		SET_ITEM_PROPERTY('VSSL_MFSTS.UNLD_TIME',VISIBLE,PROPERTY_TRUE); --وارد---
    END IF ;

END IF;
END;
```

#### FORM · WHEN-WINDOW-ACTIVATED

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override)
- Lines: 28 total / 21 active (non-blank, non-comment)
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
	--SET_VIEW_PROPERTY('TOOLBAR', display_position, x,y);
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
   IF( :SYSTEM.TAB_NEW_PAGE IN ( 'CG$M_TAB_1_PAGE_1', 'CG$M_TAB_1_PAGE_2', 'CG$M_TAB_1_PAGE_3', 'CG$M_TAB_1_PAGE_4' ) ) THEN
      CGLT$TAB_BLOCKS.ACTIVATE := TRUE;
      CGLT$TAB_BLOCKS.CGLT$TAB_CHANGED;
   END IF;
END;
```

#### FORM · POST-DATABASE-COMMIT

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 10 total / 10 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
 SELECT EDI_STA_CD,TOT_BL_QTY,TOT_CNTNR_QTY,SRCE_SITE
 INTO :VSSL_MFSTS.EDI_STA_CD,:VSSL_MFSTS.TOT_BL_QTY,:VSSL_MFSTS.TOT_CNTNR_QTY,:VSSL_MFSTS.SRCE_SITE
 FROM VSSL_MFSTS
 WHERE PORT_CD = :VSSL_MFSTS.PORT_CD AND MFST_TYPE = :VSSL_MFSTS.MFST_TYPE
 AND MFST_NBR = :VSSL_MFSTS.MFST_NBR AND MFST_DT = :VSSL_MFSTS.MFST_DT;
EXCEPTION
 WHEN OTHERS THEN
  NULL;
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

#### VSSL_MFSTS · ON-ERROR

- Level: Block · Owner: `VSSL_MFSTS` · Execution hierarchy: default (Override)
- Lines: 96 total / 74 active (non-blank, non-comment)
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
        IF (constraint_name = 'VM_SHP_FK') THEN
          Des$Form_errors.PUSH('رمز باخرة غير موجود..تأكد من الرمز الصحيح', 'E', 'OFG', 0);
        ELSIF (constraint_name = 'VM_SHAG_FK') THEN
          Des$Form_errors.PUSH('رمز وكيل الشحن غير صحيح ..استخدم القائمة للاستعلام', 'E', 'OFG', 0);
        ELSIF (constraint_name = 'VM_SDP_FK2') THEN
          Des$Form_errors.PUSH('رمز جمرك التحويل غير صحيح', 'E', 'OFG', 0);
        ELSIF (constraint_name = 'VM_SDP_FK') THEN
          Des$Form_errors.PUSH('رمز الجمرك غير صحيح', 'E', 'OFG', 0);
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

#### VSSL_MFSTS · POST-QUERY

- Level: Block · Owner: `VSSL_MFSTS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 110 total / 103 active (non-blank, non-comment)
- Built-ins: NAME_IN, SET_BLOCK_PROPERTY, SET_RECORD_PROPERTY, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CG$SPSS2110_GLOBALS, CGFK$QRY_VSSL_MFSTS_VM_SDP_FK, CGFK$QRY_VSSL_MFSTS_VM_SDP_FK2, CGFK$QRY_VSSL_MFSTS_VM_SHAG_FK, CGFK$QRY_VSSL_MFSTS_VM_SHP_FK, CHK_USER_ALWD_OPRTNS
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE

```plsql
BEGIN
 IF :PARAMETER.P_TRNFRD_MFST IS NOT NULL AND :TRNFR_SRCE_PORT_CD IS NULL THEN
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
END;

BEGIN
 :GLOBAL.ORG_UNLD_DT := :VSSL_MFSTS.UNLD_DT;
 CHK_USER_ALWD_OPRTNS;
 SELECT EDI_STA_CD,TOT_BL_QTY,TOT_CNTNR_QTY,SRCE_SITE
 INTO :VSSL_MFSTS.EDI_STA_CD,:VSSL_MFSTS.TOT_BL_QTY,:VSSL_MFSTS.TOT_CNTNR_QTY,:VSSL_MFSTS.SRCE_SITE
 FROM VSSL_MFSTS
 WHERE PORT_CD = :VSSL_MFSTS.PORT_CD AND MFST_TYPE = :VSSL_MFSTS.MFST_TYPE
 AND MFST_NBR = :VSSL_MFSTS.MFST_NBR AND MFST_DT = :VSSL_MFSTS.MFST_DT;
EXCEPTION
 WHEN OTHERS THEN
  NULL;
END;

DECLARE
 MFST_PORT_ACTIVITY NUMBER;
BEGIN
 SELECT COUNT(1) INTO MFST_PORT_ACTIVITY FROM DUAL WHERE EXISTS
 (
  SELECT 1 FROM ACTIVITY_TRANSACTIONS
  WHERE SYSOBJ_ID = 18 AND SUBJ_CODE = 1 AND ACTVY_TYPE = 1
  AND ACTVY_SUB_ID = :VSSL_MFSTS.PORT_CD || '!' || :VSSL_MFSTS.MFST_TYPE || '!' || :VSSL_MFSTS.MFST_NBR || '!' || :VSSL_MFSTS.MFST_DT
 );
 IF MFST_PORT_ACTIVITY > 0 THEN
  :VSSL_MFSTS.TRANSMISSION_LOC := 'تم إدخال المانفيست بالجمرك';
 ELSE
  :VSSL_MFSTS.TRANSMISSION_LOC := 'مرسل عن طريق التبادل الإلكتروني';
 END IF;
END;
/* CGFK$QRY_LOOKUP_DATA */
/* Query lookup data for the foreign key(s) */
BEGIN
  IF (name_in('VSSL_MFSTS.PORT_CD') IS NOT NULL OR name_in('VSSL_MFSTS.SHIP_CD') IS NOT NULL) THEN
    BEGIN
      CGFK$QRY_VSSL_MFSTS_VM_SHP_FK(
        :VSSL_MFSTS.CRTY_ARBC_NAME                /* MOD: Value in Item :VSSL_MFSTS.CRTY_ARBC_NAME.                                                                                                                                           */
       ,:VSSL_MFSTS.SHP_SHIP_STATUS               /* MOD: Value in Item :VSSL_MFSTS.SHP_SHIP_STATUS.                                                                                                                                          */
       ,:VSSL_MFSTS.SHP_NTLY_CTRY_CD              /* MOD: Value in Item :VSSL_MFSTS.SHP_NTLY_CTRY_CD.                                                                                                                                         */
       ,:VSSL_MFSTS.SHP_TANKER_OWNER_ENG_NAME     /* MOD: Value in Item :VSSL_MFSTS.SHP_TANKER_OWNER_ENG_NAME.                                                                                                                                */
       ,:VSSL_MFSTS.SHP_TANKER_OWNER_ARBC_NAME    /* MOD: Value in Item :VSSL_MFSTS.SHP_TANKER_OWNER_ARBC_NAME.                                                                                                                               */
       ,:VSSL_MFSTS.SHP_VSSL_ENG_NAME             /* MOD: Value in Item :VSSL_MFSTS.SHP_VSSL_ENG_NAME.                                                                                                                                        */
       ,:VSSL_MFSTS.VSSL_ARBC_NAME2               /* MOD: Value in Item :VSSL_MFSTS.VSSL_ARBC_NAME2.                                                                                                                                          */
       ,:VSSL_MFSTS.SHP_VSSL_STD_NAME             /* MOD: Value in Item :VSSL_MFSTS.SHP_VSSL_STD_NAME.                                                                                                                                        */
       ,:VSSL_MFSTS.SHIP_CD                       /* IN : Value in Item :VSSL_MFSTS.SHIP_CD.                                                                                                                                                  */
       ,:VSSL_MFSTS.PORT_CD                   );  /* IN : Value in Item :VSSL_MFSTS.PORT_CD.                                                                                                                                                  */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('رمز باخرة غير موجود..تأكد من الرمز الصحيح', 'E', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
    SET_RECORD_PROPERTY(:SYSTEM.TRIGGER_RECORD, 'VSSL_MFSTS', STATUS ,                 QUERY_STATUS);
  ELSE
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(78, '<p1> must be entered', 'جمرك التسجيل,الباخـــــــــــرة' ), 'E', 'OFG', 78);
      Des$Form_errors.RAISE_FAILURE;
  END IF;
  IF (name_in('VSSL_MFSTS.SHPG_AGNT_NBR') IS NOT NULL) THEN
    BEGIN
      CGFK$QRY_VSSL_MFSTS_VM_SHAG_FK(
        :VSSL_MFSTS.AGNT_ARBC_NAME    /* MOD: Value in Item :VSSL_MFSTS.AGNT_ARBC_NAME.                                                                                                                                                       */
       ,:VSSL_MFSTS.SHPG_AGNT_NBR );  /* IN : Value in Item :VSSL_MFSTS.SHPG_AGNT_NBR.                                                                                                                                                        */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('رمز وكيل الشحن غير صحيح ..استخدم القائمة للاستعلام', 'E', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
    SET_RECORD_PROPERTY(:SYSTEM.TRIGGER_RECORD, 'VSSL_MFSTS', STATUS ,                 QUERY_STATUS);
  END IF;
  IF (name_in('VSSL_MFSTS.TRNFR_SRCE_PORT_CD') IS NOT NULL) THEN
    BEGIN
      CGFK$QRY_VSSL_MFSTS_VM_SDP_FK2(
        :VSSL_MFSTS.TRNFR_PORT_NAME       /* MOD: Value in Item :VSSL_MFSTS.TRNFR_PORT_NAME.                                                                                                                                                  */
       ,:VSSL_MFSTS.TRNFR_SRCE_PORT_CD);  /* IN : Value in Item :VSSL_MFSTS.TRNFR_SRCE_PORT_CD.                                                                                                                                               */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('رمز جمرك التحويل غير صحيح', 'E', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
    SET_RECORD_PROPERTY(:SYSTEM.TRIGGER_RECORD, 'VSSL_MFSTS', STATUS ,                 QUERY_STATUS);
  END IF;
  IF (name_in('VSSL_MFSTS.PORT_CD') IS NOT NULL) THEN
    BEGIN
      CGFK$QRY_VSSL_MFSTS_VM_SDP_FK(
        :VSSL_MFSTS.PORT_NAME    /* MOD: Value in Item :VSSL_MFSTS.PORT_NAME.                                                                                                                                                                 */
       ,:VSSL_MFSTS.PORT_CD  );  /* IN : Value in Item :VSSL_MFSTS.PORT_CD.                                                                                                                                                                   */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('رمز الجمرك غير صحيح', 'E', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
    SET_RECORD_PROPERTY(:SYSTEM.TRIGGER_RECORD, 'VSSL_MFSTS', STATUS ,                 QUERY_STATUS);
  END IF;
END;

/* CGFK$RESET_BLOCK_WHERE_CLAUSE */
/* Resets block where clause */
BEGIN
  IF (CG$SPSS2110_GLOBALS.VSSL_MFSTS_WHERE <> 'first_time') THEN
    set_block_property('VSSL_MFSTS', DEFAULT_WHERE, CG$SPSS2110_GLOBALS.VSSL_MFSTS_WHERE);
    CG$SPSS2110_GLOBALS.VSSL_MFSTS_WHERE := 'first_time';
  END IF;
END;
```

#### VSSL_MFSTS · PRE-QUERY

- Level: Block · Owner: `VSSL_MFSTS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 74 total / 64 active (non-blank, non-comment)
- Built-ins: FIND_BLOCK, GET_BLOCK_PROPERTY, NAME_IN, SET_BLOCK_PROPERTY
- Program units (form): CG$SPSS2110_GLOBALS
- Library / DB package calls: CG$SPSS2110_GLOBALS.VSSL_MFSTS_WHERE, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE

```plsql
/* CGFK$DEFAULT_WHERE */
/* Add restrictive query on FK items if value(s) entered in non-table items    */
/* and/or if there are items which may contain nulls as valid values.  Code to */
/* restrict the query is added to the default where clause of the block.       */
BEGIN
  DECLARE
    block_id   Block := find_block('VSSL_MFSTS');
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
    IF ( CG$SPSS2110_GLOBALS.VSSL_MFSTS_WHERE = 'first_time') THEN
      CG$SPSS2110_GLOBALS.VSSL_MFSTS_WHERE := get_block_property(block_id, DEFAULT_WHERE);
    END IF;
    def_where := CG$SPSS2110_GLOBALS.VSSL_MFSTS_WHERE;

    sub_where := NULL;
    r_string := NAME_IN('VSSL_MFSTS.SHP_NTLY_CTRY_CD');
    IF (r_string IS NOT NULL) THEN
      BEGIN
        IF substr(r_string, 1,1) IN ('<','>','=') THEN
          sub_where := add_and( sub_where ) || '(NTLY_CTRY_CD '|| r_string || ')';
        ELSIF substr(r_string, 1,1) ='#' THEN
          sub_where := add_and( sub_where ) || '(NTLY_CTRY_CD '|| substr(r_string,2) || ')';
        ELSIF instr(r_string, '%') <> 0 THEN
          sub_where := add_and( sub_where ) || '(to_char(NTLY_CTRY_CD) LIKE '''|| r_string || ''')';
        ELSE
          sub_where := add_and( sub_where ) || '(NTLY_CTRY_CD ='|| r_string || ')';
        END IF;
      END;
    END IF;
    IF (sub_where IS NOT NULL) THEN
      def_where := add_and( def_where ) || '((nvl(to_char(PORT_CD), ''CG$NULL''), SHIP_CD) IN '||'(SELECT nvl(to_char(PORT_CD), ''CG$NULL''), SHIP_CD '||'FROM SHIPS WHERE '|| sub_where || '))';
    END IF;

    sub_where := NULL;
    r_string := NAME_IN('VSSL_MFSTS.TRNFR_PORT_NAME');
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
      def_where := add_and( def_where ) || '((TRNFR_SRCE_PORT_CD) IN '||'(SELECT PORT_CD '||'FROM SD_PORTS WHERE '|| sub_where || '))';
    END IF;

    set_block_property(block_id, DEFAULT_WHERE, def_where);

  EXCEPTION
    WHEN VALUE_ERROR THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(33, 'Query criteria too complex - simplify and re-query'), 'E', 'OFG', 33);
      Des$Form_errors.RAISE_FAILURE;
  END;
END;
```

#### VSSL_MFSTS · KEY-HELP

- Level: Block · Owner: `VSSL_MFSTS` · Execution hierarchy: default (Override) · Fire in query: true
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

#### VSSL_MFSTS · POST-UPDATE

- Level: Block · Owner: `VSSL_MFSTS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 9 total / 9 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: DB_JOURNAL.JOURNALING_OFF, SEA_SHPMT.DISABLE_MAFAME

```plsql
 BEGIN
  IF DB_JOURNAL.IS_JOURNALING_ON THEN
   DB_JOURNAL.JOURNALING_OFF;
  END IF;
  SEA_SHPMT.DISABLE_MAFAME;
 EXCEPTION
  WHEN OTHERS THEN
   NULL;
 END;
```

#### VSSL_MFSTS · PRE-DELETE

- Level: Block · Owner: `VSSL_MFSTS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 3 total / 3 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
RAISE FORM_TRIGGER_FAILURE;
END;
```

#### VSSL_MFSTS · PRE-INSERT

- Level: Block · Owner: `VSSL_MFSTS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 200 total / 131 active (non-blank, non-comment)
- Built-ins: MESSAGE, RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: ACTIVITY.ADD_ACTIVITY, HIJDATE.ADD_HIJ_DAYS, HIJDATE.CUR_HIJ_DATE, SEA_SHPMT.GET_NEXT_MFST_NBR, STR.DISPALERT

```plsql
DECLARE
	TODAY  DATE;
	REV_YEAR_DT DATE;
 DAYS_AFTER_TRNSHP_DP NUMBER;
 DAYS_B4_STP_4_STRG NUMBER;
 ORACLE_PROD_START_DT VARCHAR2(20);
 LP_NBR NUMBER;
 LP_DT DATE;
 VAR_MFST_NBR NUMBER;
 VAR_MFST_DT DATE;
 TMP_DT DATE;
 ERROR_MSG VARCHAR2(1000);
EDI_ERR_CD VARCHAR2(100);
BEGIN
	

		 
 TODAY := HIJDATE.Cur_Hij_Date;
 
 IF :VSSL_MFSTS.MFST_TYPE = 5 THEN
  SELECT VAR_VALUE INTO DAYS_AFTER_TRNSHP_DP
  FROM SC_PORT_SETTING
  WHERE SYSOBJ_ID = 18 AND VAR_NAME = 'DAYS_AFTER_TRNSHP_DP';
  TMP_DT := HIJDATE.ADD_HIJ_DAYS(TODAY,-DAYS_AFTER_TRNSHP_DP);
  SELECT VAR_VALUE INTO ORACLE_PROD_START_DT
  FROM SC_PORT_SETTING
  WHERE VAR_NAME = 'ORACLE_PROD_START_DT';
  BEGIN
   SELECT PERMIT_NBR,PERMIT_DT,VM.MFST_NBR,VM.MFST_DT INTO LP_NBR,LP_DT,VAR_MFST_NBR,VAR_MFST_DT
   FROM LOAD_PERMITS LP,VSSL_MFSTS VM
   WHERE LP.PORT_CD = VM.PORT_CD AND
         LP.MFST_TYPE = VM.MFST_TYPE AND
         LP.MFST_NBR = VM.MFST_NBR AND
         LP.MFST_DT = VM.MFST_DT AND
         LP.SHPG_AGNT_NBR = :VSSL_MFSTS.SHPG_AGNT_NBR AND
         LP.PYMT_STA_CD < 2 AND
         TMP_DT > VM.DPTR_DT AND
         TO_CHAR(LP.PERMIT_DT,'RRRR-MM-MI') > ORACLE_PROD_START_DT AND
         ROWNUM = 1;
   IF LP_NBR IS NOT NULL THEN
    MESSAGE('يوجد تصريح تحميل برقم ' || LP_NBR || ' وتاريخ ' || TO_CHAR(LP_DT,'MI-MM-RRRR') || ' على مانفيست ' || VAR_MFST_NBR || ' بتاريخ ' || TO_CHAR(VAR_MFST_DT,'MI-MM-RRRR') || 'لنفس وكيل الشحن لم يتم اعتماده');
    MESSAGE('يوجد تصريح تحميل برقم ' || LP_NBR || ' وتاريخ ' || TO_CHAR(LP_DT,'MI-MM-RRRR') || ' على مانفيست ' || VAR_MFST_NBR || ' بتاريخ ' || TO_CHAR(VAR_MFST_DT,'MI-MM-RRRR') || 'لنفس وكيل الشحن لم يتم اعتماده');
    RAISE FORM_TRIGGER_FAILURE;
   END IF;
  EXCEPTION
   WHEN NO_DATA_FOUND THEN
    NULL;
  END;
  
  SELECT VAR_VALUE INTO DAYS_B4_STP_4_STRG
  FROM SC_PORT_SETTING
  WHERE SYSOBJ_ID = 18 AND VAR_NAME = 'DAYS_B4_STP_4_STRG';
  TMP_DT := HIJDATE.ADD_HIJ_DAYS(TODAY,-DAYS_B4_STP_4_STRG);
  BEGIN
   SELECT PERMIT_NBR,PERMIT_DT,VM.MFST_NBR,VM.MFST_DT INTO LP_NBR,LP_DT,VAR_MFST_NBR,VAR_MFST_DT
   FROM LOAD_PERMITS LP,VSSL_MFSTS VM
   WHERE LP.PORT_CD = VM.PORT_CD AND
         LP.MFST_TYPE = VM.MFST_TYPE AND
         LP.MFST_NBR = VM.MFST_NBR AND
         LP.MFST_DT = VM.MFST_DT AND
         LP.SHPG_AGNT_NBR = :VSSL_MFSTS.SHPG_AGNT_NBR AND
         LP.PYMT_STA_CD NOT IN (3,4) AND
         EXISTS
         (
          SELECT 1 FROM BL_STRG_FEES BS
	    WHERE BS.PORT_CD = LP.PORT_CD AND
	          BS.PERMIT_NBR = LP.PERMIT_NBR AND
		    BS.PERMIT_DT = LP.PERMIT_DT AND
		    NVL(BS.STRG_FEES,0) > 0
         ) AND
	   TMP_DT > VM.DPTR_DT AND
         TO_CHAR(LP.PERMIT_DT,'RRRR-MM-MI') > ORACLE_PROD_START_DT AND
         ROWNUM = 1;
   IF LP_NBR IS NOT NULL THEN
    MESSAGE('يوجد تصريح تحميل برقم ' || LP_NBR || ' وتاريخ ' || TO_CHAR(LP_DT,'MI-MM-RRRR') || ' على مانفيست ' || VAR_MFST_NBR || ' بتاريخ ' || TO_CHAR(VAR_MFST_DT,'MI-MM-RRRR') || 'لنفس وكيل الشحن لم يتم تسديد الأرضيات المستحقة عليه');
    MESSAGE('يوجد تصريح تحميل برقم ' || LP_NBR || ' وتاريخ ' || TO_CHAR(LP_DT,'MI-MM-RRRR') || ' على مانفيست ' || VAR_MFST_NBR || ' بتاريخ ' || TO_CHAR(VAR_MFST_DT,'MI-MM-RRRR') || 'لنفس وكيل الشحن لم يتم تسديد الأرضيات المستحقة عليه');
    RAISE FORM_TRIGGER_FAILURE;
   END IF;
  EXCEPTION
   WHEN NO_DATA_FOUND THEN
    NULL;
  END;
  
  BEGIN
   SELECT MFST_NBR,MFST_DT INTO LP_NBR,LP_DT
   FROM VSSL_MFSTS VM
   WHERE VM.MFST_TYPE = 5 AND
         VM.SHPG_AGNT_NBR = :VSSL_MFSTS.SHPG_AGNT_NBR AND
         VM.MFST_STG_CD < 5 AND
         TMP_DT >= VM.DPTR_DT AND
         TO_CHAR(MFST_DT,'RRRR-MM-MI') > ORACLE_PROD_START_DT AND
         ROWNUM = 1;
   IF LP_NBR IS NOT NULL THEN
    MESSAGE('يوجد مانفيست مسافنة صادر مباشر برقم ' || LP_NBR || ' وتاريخ ' || TO_CHAR(LP_DT,'MI-MM-RRRR') || 'لنفس وكيل الشحن لم يتم قبوله');
    MESSAGE('يوجد مانفيست مسافنة صادر مباشر برقم ' || LP_NBR || ' وتاريخ ' || TO_CHAR(LP_DT,'MI-MM-RRRR') || 'لنفس وكيل الشحن لم يتم قبوله');
    RAISE FORM_TRIGGER_FAILURE;
   END IF;
  EXCEPTION
   WHEN NO_DATA_FOUND THEN
    NULL;
  END;
 END IF;

 IF :VSSL_MFSTS.MFST_TYPE IN (1,4,6)		-- IMPORT OR IN TRANSHPMNT
	AND (
		:VSSL_MFSTS.ARRVL_DT IS NULL OR :VSSL_MFSTS.UNLD_DT IS NULL
	        )
	THEN
		RAISE FORM_TRIGGER_FAILURE;
	END IF;
--===================
BEGIN
/* to use the package procedure */
:VSSL_MFSTS.MFST_NBR := SEA_SHPMT.GET_NEXT_MFST_NBR(:PARAMETER.P_CURR_PORT_CD,:VSSL_MFSTS.MFST_TYPE,ERROR_MSG,EDI_ERR_CD);
IF ERROR_MSG IS NOT NULL
THEN
		STR.DISPALERT(ERROR_MSG,'ERROR');
		:VSSL_MFSTS.MFST_NBR := NULL;
		RAISE FORM_TRIGGER_FAILURE;
END IF;

IF :MFST_PCS.PORT_CNTRCTR_CD IS NULL THEN
	STR.DISPALERT('يجب إدخال بيانات متعهدوا التفريغ','ERROR');
	RAISE FORM_TRIGGER_FAILURE;
END IF;



/***********************************************/

/*
	REV_YEAR_DT := REVENUE.GET_FISCAL_YEAR_START(TODAY,ERROR_MSG);
	IF REV_YEAR_DT IS NULL THEN
		IF ERROR_MSG IS NULL THEN
			ERROR_MSG := 'خطأ في احتساب بداية السنة المالية';
		END IF;
		STR.DISPALERT(ERROR_MSG,'ERROR');
		RAISE FORM_TRIGGER_FAILURE;
	END IF;

--	SELECT NVL(MAX(MFST_NBR),0)+1
--	INTO :VSSL_MFSTS.MFST_NBR
--	FROM VSSL_MFSTS
--	WHERE PORT_CD = :PARAMETER.P_CURR_PORT_CD
--	AND 	MFST_TYPE = :VSSL_MFSTS.MFST_TYPE
--	AND	TO_CHAR(MFST_DT, 'YYYY-MM-MI') >= TO_CHAR(REV_YEAR_DT, 'YYYY-MM-MI');


-- start by A.Hassan 7-1-2007

-- To fix the new year sequence problem in Dammam

SELECT NVL(MAX(MFST_NBR),0)+1
INTO :VSSL_MFSTS.MFST_NBR
FROM VSSL_MFSTS
WHERE PORT_CD = :PARAMETER.P_CURR_PORT_CD AND MFST_TYPE = :VSSL_MFSTS.MFST_TYPE
	 AND NOT (PORT_CD=30 AND MFST_TYPE=1 AND(MFST_NBR BETWEEN 2929 AND 2950)AND(TO_CHAR(MFST_DT,'YYYY-MM-MI') BETWEEN '1427-12-14' AND '1427-12-20'))
       AND TO_CHAR(MFST_DT,'YYYY-MM-MI') >= TO_CHAR(REV_YEAR_DT,'YYYY-MM-MI');



-- end by A.Hassan 7-1-2007
-------------------------------------------------------------------------

	EXCEPTION
		WHEN NO_DATA_FOUND THEN
			:VSSL_MFSTS.MFST_NBR := 1;

--===================
*/

END;
END;

---------
DECLARE
	actv_ret BOOLEAN;
	PKEY     VARCHAR2(200);
BEGIN
	
	
	
	IF :PARAMETER.P_PORT_TYPE = 2 AND :VSSL_MFSTS.PORT_CD <> 34 THEN		
		MESSAGE('PORT_TYPE2');MESSAGE('PORT_TYPE2');		
		RAISE FORM_TRIGGER_FAILURE;
	END IF;
	
	PKEY := :VSSL_MFSTS.PORT_CD || '!' || :VSSL_MFSTS.MFST_TYPE || '!' || :VSSL_MFSTS.MFST_NBR|| '!' || :VSSL_MFSTS.MFST_DT;
	
	actv_ret := activity.ADD_ACTIVITY(18, 1,1, PKEY);
  
  IF  actv_ret = FALSE THEN      
      RAISE form_trigger_failure;
  END IF;
  
END;



---------
```

#### VSSL_MFSTS · PRE-UPDATE

- Level: Block · Owner: `VSSL_MFSTS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 204 total / 174 active (non-blank, non-comment)
- Built-ins: GET_ITEM_PROPERTY, ISSUE_ROLLBACK, RAISE FORM_TRIGGER_FAILURE
- Program units (form): RESET_BLOCKS, RESET_ITEMS, UPDATE_BLS, UPDATE_MNFST_SADAD_BILLS
- Library / DB package calls: ACTIVITY.ADD_ACTIVITY, DB_JOURNAL.JOURNALING_ON, INTRFACE.MAKE_BLOCK_QUERY_ONLY, J.STATS_DCLTN_ISN, SEA_SHPMT.DISABLE_MAFAME, SEA_SHPMT.ENABLE_MAFAME

```plsql
DECLARE
	actv_ret BOOLEAN;
	PKEY     VARCHAR2(200);
BEGIN
	IF :VSSL_MFSTS.EDI_ACCOUNT_ID IS NOT NULL AND :VSSL_MFSTS.EDI_STA_CD <> 9 THEN
		SEA_SHPMT.ENABLE_MAFAME;
	END IF;
	IF :PARAMETER.P_PORT_TYPE = 2 THEN
		SEA_SHPMT.DISABLE_MAFAME;
		RAISE FORM_TRIGGER_FAILURE;
	END IF;

IF :VSSL_MFSTS.MFST_TYPE = 1 THEN

	IF TO_CHAR(TO_DATE(GET_ITEM_PROPERTY('UNLD_DT',DATABASE_VALUE)),'MI-MM-RRRR') <> TO_CHAR(:UNLD_DT,'MI-MM-RRRR') THEN
		 UPDATE_BLS;
	END IF;
END IF;



	IF :VSSL_MFSTS.MFST_TYPE = 1 AND :VSSL_MFSTS.DPTR_DT IS NOT NULL AND
--		:VSSL_MFSTS.DPTR_DT	!= :VSSL_MFSTS.UNLD_DT
--	HIJDATE.Compare_Hij_Dates(:VSSL_MFSTS.DPTR_DT,:VSSL_MFSTS.UNLD_DT) <> 0
		TO_CHAR(:VSSL_MFSTS.DPTR_DT,'MI-MM-YYYY')	!= TO_CHAR(:VSSL_MFSTS.UNLD_DT,'MI-MM-YYYY')

	THEN
--		UPDATE_BLS;

		IF :GLOBAL.ADD_UNLD_CHNG_ACTVTY = 1 THEN
			--ADD_ACTIVITY();
			--- AYMAN GAD 17-10-2024 CRQ38218
			UPDATE_MNFST_SADAD_BILLS(:VSSL_MFSTS.PORT_CD, :VSSL_MFSTS.MFST_TYPE, :VSSL_MFSTS.MFST_NBR, :VSSL_MFSTS.MFST_DT);
			
			PKEY := :VSSL_MFSTS.PORT_CD || '!' || :VSSL_MFSTS.MFST_TYPE || '!' || :VSSL_MFSTS.MFST_NBR|| '!' || :VSSL_MFSTS.MFST_DT;
			actv_ret := activity.ADD_ACTIVITY(18, 1,6, PKEY);
  			IF  actv_ret = FALSE THEN
				SEA_SHPMT.DISABLE_MAFAME;
				ISSUE_ROLLBACK(NULL);
			      RAISE form_trigger_failure;
			END IF;
		END IF;
	END IF;


	IF :GLOBAL.ADD_DPTR_CHNG_ACTVTY = 1
	THEN
		--ADD_ACTIVITY();
		PKEY := :VSSL_MFSTS.PORT_CD || '!' || :VSSL_MFSTS.MFST_TYPE || '!' || :VSSL_MFSTS.MFST_NBR|| '!' || :VSSL_MFSTS.MFST_DT;
		actv_ret := activity.ADD_ACTIVITY(18, 1,7, PKEY);
  		IF  actv_ret = FALSE THEN
			SEA_SHPMT.DISABLE_MAFAME;
			ISSUE_ROLLBACK(NULL);
		      RAISE form_trigger_failure;
		END IF;
		IF :VSSL_MFSTS.MFST_TYPE <> 1 THEN

			IF TO_CHAR(:VSSL_MFSTS.DPTR_DT,'RRRR-MM-MI') > TO_CHAR(:VSSL_MFSTS.UNLD_DT,'RRRR-MM-MI') THEN
				UPDATE LOAD_PERMITS SET PYMT_STA_CD = 2
				WHERE PORT_CD = :VSSL_MFSTS.PORT_CD AND MFST_TYPE = :VSSL_MFSTS.MFST_TYPE
				AND MFST_NBR = :VSSL_MFSTS.MFST_NBR AND MFST_DT = :VSSL_MFSTS.MFST_DT
				AND PYMT_STA_CD = 4;
			END IF;
		END IF;

		INTRFACE.MAKE_BLOCK_QUERY_ONLY('VSSL_MFSTS');
	END IF;


	:GLOBAL.ADD_UNLD_CHNG_ACTVTY := 0;
	:GLOBAL.ADD_DPTR_CHNG_ACTVTY := 0;


IF :VSSL_MFSTS.CHOSEN_FUN = 'SUP_CHNG_SHIP_CD' THEN
 PKEY := :VSSL_MFSTS.PORT_CD || '!' || :VSSL_MFSTS.MFST_TYPE || '!' || :VSSL_MFSTS.MFST_NBR || '!' || :VSSL_MFSTS.MFST_DT;
 ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,1,8,PKEY);
 IF ACTV_RET = FALSE THEN
  SEA_SHPMT.DISABLE_MAFAME;
  ISSUE_ROLLBACK(NULL);
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
 :VSSL_MFSTS.CHOSEN_FUN := NULL;
 RESET_BLOCKS;
 RESET_ITEMS('VSSL_MFSTS',UPDATE_ALLOWED);
END IF;

IF :VSSL_MFSTS.CHOSEN_FUN = 'SUP_CHNG_VYG_NBR' THEN
 PKEY := :VSSL_MFSTS.PORT_CD || '!' || :VSSL_MFSTS.MFST_TYPE || '!' || :VSSL_MFSTS.MFST_NBR || '!' || :VSSL_MFSTS.MFST_DT;
 ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,1,9,PKEY);
 IF ACTV_RET = FALSE THEN
  SEA_SHPMT.DISABLE_MAFAME;
  ISSUE_ROLLBACK(NULL);
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
 :VSSL_MFSTS.CHOSEN_FUN := NULL;
 RESET_BLOCKS;
 RESET_ITEMS('VSSL_MFSTS',UPDATE_ALLOWED);
END IF;

IF :VSSL_MFSTS.CHOSEN_FUN = 'SUP_CHNG_ARRVL_DT' THEN
 PKEY := :VSSL_MFSTS.PORT_CD || '!' || :VSSL_MFSTS.MFST_TYPE || '!' || :VSSL_MFSTS.MFST_NBR || '!' || :VSSL_MFSTS.MFST_DT;
 ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,1,10,PKEY);
 IF ACTV_RET = FALSE THEN
  SEA_SHPMT.DISABLE_MAFAME;
  ISSUE_ROLLBACK(NULL);
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
 :VSSL_MFSTS.CHOSEN_FUN := NULL;
 RESET_BLOCKS;
 RESET_ITEMS('VSSL_MFSTS',UPDATE_ALLOWED);
END IF;

IF :VSSL_MFSTS.CHOSEN_FUN = 'SUP_CHNG_UNLD_DT' THEN
 DB_JOURNAL.JOURNALING_ON(:GLOBAL.PORT_CD,:GLOBAL.SUPP_TITLE_CD,:GLOBAL.LETTER_NBR,:GLOBAL.LETTER_DT);
 PKEY := :VSSL_MFSTS.PORT_CD || '!' || :VSSL_MFSTS.MFST_TYPE || '!' || :VSSL_MFSTS.MFST_NBR || '!' || :VSSL_MFSTS.MFST_DT;
 ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,1,11,PKEY);
 IF ACTV_RET = FALSE THEN
  SEA_SHPMT.DISABLE_MAFAME;
  ISSUE_ROLLBACK(NULL);
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
 :VSSL_MFSTS.CHOSEN_FUN := NULL;
 RESET_BLOCKS;
 RESET_ITEMS('VSSL_MFSTS',UPDATE_ALLOWED);
-- UPDATE_BLS;
END IF;

IF :VSSL_MFSTS.CHOSEN_FUN = 'SUP_CHNG_DPTR_DT' THEN
 DB_JOURNAL.JOURNALING_ON(:GLOBAL.PORT_CD,:GLOBAL.SUPP_TITLE_CD,:GLOBAL.LETTER_NBR,:GLOBAL.LETTER_DT);
 PKEY := :VSSL_MFSTS.PORT_CD || '!' || :VSSL_MFSTS.MFST_TYPE || '!' || :VSSL_MFSTS.MFST_NBR || '!' || :VSSL_MFSTS.MFST_DT;
 ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,1,12,PKEY);
 IF ACTV_RET = FALSE THEN
  SEA_SHPMT.DISABLE_MAFAME;
  ISSUE_ROLLBACK(NULL);
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
 :VSSL_MFSTS.CHOSEN_FUN := NULL;
 RESET_BLOCKS;
 RESET_ITEMS('VSSL_MFSTS',UPDATE_ALLOWED);
 IF TO_CHAR(:VSSL_MFSTS.DPTR_DT,'RRRR-MM-MI') > TO_CHAR(:VSSL_MFSTS.UNLD_DT,'RRRR-MM-MI') THEN
  UPDATE LOAD_PERMITS SET PYMT_STA_CD = 2
  WHERE PORT_CD = :VSSL_MFSTS.PORT_CD AND MFST_TYPE = :VSSL_MFSTS.MFST_TYPE
  AND MFST_NBR = :VSSL_MFSTS.MFST_NBR AND MFST_DT = :VSSL_MFSTS.MFST_DT
  AND PYMT_STA_CD IN (3,4);
 END IF;
END IF;

IF :VSSL_MFSTS.CHOSEN_FUN = 'CHNG_ALL_MFST_DATA' THEN
 PKEY := :VSSL_MFSTS.PORT_CD || '!' || :VSSL_MFSTS.MFST_TYPE || '!' || :VSSL_MFSTS.MFST_NBR || '!' || :VSSL_MFSTS.MFST_DT;
 ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,1,20,PKEY);
 IF ACTV_RET = FALSE THEN
  SEA_SHPMT.DISABLE_MAFAME;
  ISSUE_ROLLBACK(NULL);
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
 :VSSL_MFSTS.CHOSEN_FUN := NULL;
 RESET_BLOCKS;
 RESET_ITEMS('VSSL_MFSTS',UPDATE_ALLOWED);
 DECLARE
  CURSOR MFST_DLVY_DCLTNS IS
   SELECT DISTINCT PORT_CD,DCLTN_ISN
   FROM SEA_DLVY_ORDERS
   WHERE MFST_PORT_CD = :VSSL_MFSTS.PORT_CD AND MFST_TYPE = :VSSL_MFSTS.MFST_TYPE
   AND MFST_NBR = :VSSL_MFSTS.MFST_NBR AND MFST_DT = :VSSL_MFSTS.MFST_DT AND DCLTN_ISN IS NOT NULL;
  CURSOR MFST_DLVY_STATS_DCLTNS IS
   SELECT DISTINCT PORT_CD,STATS_DCLTN_ISN
   FROM SEA_DLVY_ORDERS
   WHERE MFST_PORT_CD = :VSSL_MFSTS.PORT_CD AND MFST_TYPE = :VSSL_MFSTS.MFST_TYPE
   AND MFST_NBR = :VSSL_MFSTS.MFST_NBR AND MFST_DT = :VSSL_MFSTS.MFST_DT AND STATS_DCLTN_ISN IS NOT NULL;
  CURSOR MFST_BL_DCLTNS IS
   SELECT DISTINCT PORT_CD,DCLTN_ISN
   FROM VSSL_BLS
   WHERE PORT_CD = :VSSL_MFSTS.PORT_CD AND MFST_TYPE = :VSSL_MFSTS.MFST_TYPE
   AND MFST_NBR = :VSSL_MFSTS.MFST_NBR AND MFST_DT = :VSSL_MFSTS.MFST_DT AND DCLTN_ISN IS NOT NULL;
  CURSOR MFST_BL_STATS_DCLTNS IS
   SELECT DISTINCT PORT_CD,STATS_DCLTN_ISN
   FROM VSSL_BLS
   WHERE PORT_CD = :VSSL_MFSTS.PORT_CD AND MFST_TYPE = :VSSL_MFSTS.MFST_TYPE
   AND MFST_NBR = :VSSL_MFSTS.MFST_NBR AND MFST_DT = :VSSL_MFSTS.MFST_DT AND STATS_DCLTN_ISN IS NOT NULL;
 BEGIN
  IF :VSSL_MFSTS.MFST_TYPE = 1 THEN
   FOR I IN MFST_DLVY_DCLTNS LOOP
    UPDATE DECLARATIONS SET NEED_PRINT = 1
    WHERE PORT_CD = I.PORT_CD AND DCLTN_ISN = I.DCLTN_ISN;
   END LOOP;

   FOR J IN MFST_DLVY_STATS_DCLTNS LOOP
    UPDATE STATS_DCLTNS SET NEED_PRINT = 1
    WHERE PORT_CD = J.PORT_CD AND STATS_ISN = J.STATS_DCLTN_ISN;
   END LOOP;
  ELSIF :VSSL_MFSTS.MFST_TYPE IN (2,3) THEN
   FOR I IN MFST_BL_DCLTNS LOOP
    UPDATE DECLARATIONS SET NEED_PRINT = 1
    WHERE PORT_CD = I.PORT_CD AND DCLTN_ISN = I.DCLTN_ISN;
   END LOOP;
   FOR J IN MFST_BL_STATS_DCLTNS LOOP
    UPDATE STATS_DCLTNS SET NEED_PRINT = 1
    WHERE PORT_CD = J.PORT_CD AND STATS_ISN = J.STATS_DCLTN_ISN;
   END LOOP;
  END IF;
 END;
END IF;

END;
```

#### VSSL_MFSTS · WHEN-CREATE-RECORD

- Level: Block · Owner: `VSSL_MFSTS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 3 total / 3 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): SET_DFLTS
- Library / DB package calls: –

```plsql
BEGIN
SET_DFLTS;
END;
```

#### VSSL_MFSTS · WHEN-NEW-BLOCK-INSTANCE

- Level: Block · Owner: `VSSL_MFSTS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 11 total / 10 active (non-blank, non-comment)
- Built-ins: GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
GO_ITEM('VSSL_MFSTS.MFST_NBR');
:global.EXEC_QRY_NOW := 0;
:global.MFST_NBR := NULL;
:global.MFST_DT := NULL;
:GLOBAL.ORG_UNLD_DT := NULL;
--:GLOBAL.ADD_UNLD_CHNG_ACTVTY := 0;
:GLOBAL.SHIP_TYPE_CD := NULL;
:GLOBAL.CURR_BLOCK := 'VSSL_MFSTS';
:GLOBAL.ROWID := -1;
END;
```

#### VSSL_MFSTS · WHEN-NEW-RECORD-INSTANCE

- Level: Block · Owner: `VSSL_MFSTS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 257 total / 206 active (non-blank, non-comment)
- Built-ins: GET_BLOCK_PROPERTY, GET_ITEM_PROPERTY, GO_ITEM, SET_BLOCK_PROPERTY, SET_ITEM_PROPERTY, SET_TAB_PAGE_PROPERTY
- Program units (form): ADJ_FUNS, CHANGE_BLOCK_ITEMS_PROPS, SET_DFLTS
- Library / DB package calls: HIJDATE.CUR_HIJ_DATE, HIJDATE.HIJ_DATE_DIFF_IN_DAYS, INTRFACE.MAKE_BLOCK_FULL_OPERATION, INTRFACE.MAKE_BLOCK_QUERY_ONLY, SEA_SHPMT.CHK_MFST_HAS_BL_DCLTN_ATCH

```plsql
DECLARE
	MFST_HAS_BL_ATCHD_TO_DCLTN NUMBER;
	CNT NUMBER;
BEGIN

IF :VSSL_MFSTS.EDI_ACCOUNT_ID IS NULL THEN
 SET_TAB_PAGE_PROPERTY('CG$TAB_PAGE_3',VISIBLE,PROPERTY_FALSE);
ELSE
 SET_TAB_PAGE_PROPERTY('CG$TAB_PAGE_3',VISIBLE,PROPERTY_TRUE);
END IF;

IF :VSSL_MFSTS.PORT_CD IS NULL
THEN

INTRFACE.MAKE_BLOCK_FULL_OPERATION('VSSL_MFSTS',TRUE,TRUE,FALSE);
	SET_DFLTS;
END IF;


IF :VSSL_MFSTS.MFST_TYPE IN (2,3,5) AND :VSSL_MFSTS.MFST_NBR IS NULL
THEN
	:VSSL_MFSTS.MFST_STG_CD := 2;
END IF;


IF GET_ITEM_PROPERTY('VSSL_MFSTS.SHPG_AGNT_NBR',ENABLED) = 'TRUE' THEN
 SET_ITEM_PROPERTY('VSSL_MFSTS.SHPG_AGNT_NBR',UPDATE_ALLOWED,PROPERTY_TRUE);
END IF;
SET_ITEM_PROPERTY('VSSL_MFSTS.SHPG_AGNT_NBR2',ENABLED,PROPERTY_TRUE);


IF :VSSL_MFSTS.MFST_TYPE IN(1,2) AND (:PARAMETER.P_TRNFRD_MFST IS NOT NULL OR :TRNFR_SRCE_PORT_CD IS NOT NULL	)	-- TRANSFERED MFST FROM ANOTHER PORT
	THEN
	SET_ITEM_PROPERTY('TRNFR_SRCE_PORT_CD',VISIBLE,PROPERTY_TRUE);
	  SET_ITEM_PROPERTY('TRNFR_SRCE_PORT_CD2',VISIBLE,PROPERTY_TRUE);
	  SET_ITEM_PROPERTY('TRNFR_PORT_NAME',VISIBLE,PROPERTY_TRUE);

	  SET_ITEM_PROPERTY('SHIP_CD',PROMPT_TEXT,'وســيلة النقــل');
	  SET_ITEM_PROPERTY('VYG_NBR',PROMPT_TEXT,'رقم اللوحــــــــة');
	 SET_ITEM_PROPERTY('DPTR_DT',PROMPT_TEXT,'تاريخ المغادرة');

	ELSE
	  SET_ITEM_PROPERTY('SHIP_CD',PROMPT_TEXT,'البـاخــــــــــرة');
	  SET_ITEM_PROPERTY('VYG_NBR',PROMPT_TEXT,'رقم الرحـــــــلة');
	  SET_ITEM_PROPERTY('TRNFR_SRCE_PORT_CD',VISIBLE,PROPERTY_FALSE);
	  SET_ITEM_PROPERTY('TRNFR_SRCE_PORT_CD2',VISIBLE,PROPERTY_FALSE);
	  SET_ITEM_PROPERTY('TRNFR_PORT_NAME',VISIBLE,PROPERTY_FALSE);
	END IF;

/*******************************************************************************
IF :VSSL_MFSTS.MFST_TYPE IN (2,3,5)		-- EXPORT
THEN
	SET_ITEM_PROPERTY('VSSL_MFSTS.MFST_DT',NAVIGABLE, PROPERTY_FALSE);
	SET_ITEM_PROPERTY('VSSL_MFSTS.MFST_G_DT',NAVIGABLE, PROPERTY_TRUE);
ELSE							-- IMPORT
	SET_ITEM_PROPERTY('VSSL_MFSTS.MFST_G_DT',NAVIGABLE, PROPERTY_FALSE);
	SET_ITEM_PROPERTY('VSSL_MFSTS.MFST_DT',NAVIGABLE, PROPERTY_TRUE);
	SET_ITEM_PROPERTY('VSSL_MFSTS.MFST_NBR',NEXT_NAVIGATION_ITEM,'MFST_DT');
END IF;

*****************************************************************************/

	-- CHECK IF THERE IS A DELVY ORDER ON THIS MANIFEST ATTACHED TO IMPORT DECLARATION.

	MFST_HAS_BL_ATCHD_TO_DCLTN :=
		SEA_SHPMT.CHK_MFST_HAS_BL_DCLTN_ATCH(:VSSL_MFSTS.PORT_CD,:VSSL_MFSTS.MFST_NBR,
						:VSSL_MFSTS.MFST_DT,:VSSL_MFSTS.MFST_TYPE);
	-- CHECK IF THE MANIFEST STATUS IS COMPLETE
	IF :MFST_STG_CD IN (5,6) and :GLOBAL.ADD_UNLD_CHNG_ACTVTY = 0 and :GLOBAL.ADD_DPTR_CHNG_ACTVTY = 0
	THEN
		INTRFACE.MAKE_BLOCK_QUERY_ONLY('VSSL_MFSTS');
		--INTRFACE.MAKE_BLOCK_QUERY_ONLY('MFST_ROUTES');
		--INTRFACE.MAKE_BLOCK_QUERY_ONLY('MFST_FRAMES');
	/*
		INTRFACE.MAKE_FIELD_ENTRABLE('MFST_FRAMES.AGNT_TOT_BLS',FALSE);
		INTRFACE.MAKE_FIELD_ENTRABLE('MFST_FRAMES.',FALSE);
		INTRFACE.MAKE_FIELD_ENTRABLE('MFST_FRAMES.',FALSE);
	*/
	ELSIF :VSSL_MFSTS.EDI_STA_CD = 4 THEN
		INTRFACE.MAKE_BLOCK_QUERY_ONLY('VSSL_MFSTS');
	ELSIF :MFST_STG_CD NOT IN (5,6) AND (MFST_HAS_BL_ATCHD_TO_DCLTN > 0 AND :GLOBAL.ADD_UNLD_CHNG_ACTVTY <> 1 AND :GLOBAL.ADD_DPTR_CHNG_ACTVTY <> 1)
	THEN
		INTRFACE.MAKE_BLOCK_QUERY_ONLY('VSSL_MFSTS');
	ELSE
		IF :PARAMETER.P_USER_TYPE != 3 OR (:PARAMETER.P_USER_TYPE = 3 AND :VSSL_MFSTS.MFST_TYPE IN (2,3,5)) 	-- ONLY FOR MANIFEST EMPLOYEES
		THEN
			INTRFACE.MAKE_BLOCK_FULL_OPERATION('VSSL_MFSTS',TRUE,TRUE,FALSE);
			INTRFACE.MAKE_BLOCK_FULL_OPERATION('MFST_FRAMES',TRUE,TRUE,TRUE);
			INTRFACE.MAKE_BLOCK_FULL_OPERATION('MFST_ROUTES',TRUE,TRUE,TRUE);
		END IF;
	END IF;

SET_ITEM_PROPERTY('VSSL_MFSTS.MFST_NBR',NEXT_NAVIGATION_ITEM,'VSSL_MFSTS.SHPG_AGNT_NBR');
:global.EXEC_QRY_NOW := 0;
:global.MFST_NBR := NULL;
:global.MFST_DT := NULL;
IF :GLOBAL.ROWID <> :VSSL_MFSTS.ROWID AND :SYSTEM.RECORD_STATUS = 'QUERY' THEN
  :GLOBAL.ROWID := :VSSL_MFSTS.ROWID;
  :GLOBAL.ADD_UNLD_CHNG_ACTVTY := 0;
  :GLOBAL.ADD_DPTR_CHNG_ACTVTY := 0;
END IF;

-- BEGIN 26-1-2004 TO PREVENT AGENT UPDATE USING LOV
	IF :PARAMETER.P_USER_TYPE = 3
	THEN
		SET_ITEM_PROPERTY('VSSL_MFSTS.SHPG_AGNT_NBR2',ENABLED,PROPERTY_FALSE);
	END IF;
-- END 26-1-2004 TO PREVENT AGENT UPDATE USING LOV

	IF :VSSL_MFSTS.PORT_CD <> :PARAMETER.P_CURR_PORT_CD
	THEN
		INTRFACE.MAKE_BLOCK_QUERY_ONLY('VSSL_MFSTS');
		INTRFACE.MAKE_BLOCK_QUERY_ONLY('MFST_ROUTES');
		INTRFACE.MAKE_BLOCK_QUERY_ONLY('MFST_FRAMES');
	END IF;

	IF :PARAMETER.P_USER_TYPE = 3 AND :PARAMETER.P_SHPG_AGNT_NBR <> :VSSL_MFSTS.SHPG_AGNT_NBR THEN
		INTRFACE.MAKE_BLOCK_QUERY_ONLY('VSSL_MFSTS');
		INTRFACE.MAKE_BLOCK_QUERY_ONLY('MFST_ROUTES');
		INTRFACE.MAKE_BLOCK_QUERY_ONLY('MFST_FRAMES');
	END IF;


	IF :VSSL_MFSTS.MFST_TYPE IS NOT NULL AND :VSSL_MFSTS.MFST_NBR IS NOT NULL AND :VSSL_MFSTS.MFST_DT IS NOT NULL THEN
	  SELECT COUNT(1) INTO CNT FROM DUAL WHERE EXISTS(
	  SELECT PERMIT_NBR
	  FROM LOAD_PERMITS
	  WHERE
	  PORT_CD = :VSSL_MFSTS.PORT_CD AND
	  MFST_TYPE = :VSSL_MFSTS.MFST_TYPE AND
	  MFST_NBR = :VSSL_MFSTS.MFST_NBR AND
	  MFST_DT = :VSSL_MFSTS.MFST_DT);
	  IF CNT > 0 THEN
		IF :GLOBAL.ADD_DPTR_CHNG_ACTVTY <> 1 THEN
			INTRFACE.MAKE_BLOCK_QUERY_ONLY('VSSL_MFSTS');
		END IF;
		INTRFACE.MAKE_BLOCK_QUERY_ONLY('MFST_ROUTES');
		INTRFACE.MAKE_BLOCK_QUERY_ONLY('MFST_FRAMES');
	  END IF;
	END IF;

	:GLOBAL.CURR_BLOCK := 'VSSL_MFSTS';
	ADJ_FUNS;
END;


DECLARE
 CURR_DATE DATE;
BEGIN
 IF :VSSL_MFSTS.MFST_STG_CD IN (5,6) THEN
  IF :VSSL_MFSTS.MFST_TYPE IN (2,3,5) AND :PARAMETER.P_USER_TYPE = 3 THEN
   CURR_DATE := HIJDATE.CUR_HIJ_DATE;
   --IF TO_CHAR(CURR_DATE,'RRRR-MM-MI') > TO_CHAR(:VSSL_MFSTS.DPTR_DT,'RRRR-MM-MI') THEN
   if hijdate.Hij_Date_Diff_In_Days(:dptr_DT,hijdate.cur_hij_date)>1 then
    INTRFACE.MAKE_BLOCK_QUERY_ONLY('VSSL_MFSTS');
    INTRFACE.MAKE_BLOCK_QUERY_ONLY('MFST_ROUTES');
    INTRFACE.MAKE_BLOCK_QUERY_ONLY('MFST_FRAMES');
   END IF;
  END IF;
 END IF;
END;

BEGIN
 IF :VSSL_MFSTS.EDI_ACCOUNT_ID IS NOT NULL THEN

IF GET_ITEM_PROPERTY('VSSL_MFSTS.SHPG_AGNT_NBR',ENABLED) = 'TRUE' THEN
   SET_ITEM_PROPERTY('VSSL_MFSTS.SHPG_AGNT_NBR',UPDATE_ALLOWED,PROPERTY_FALSE);
  END IF;
  SET_ITEM_PROPERTY('VSSL_MFSTS.SHPG_AGNT_NBR2',ENABLED,PROPERTY_FALSE);
 END IF;
END;


DECLARE
BEGIN
 IF :VSSL_MFSTS.CHOSEN_FUN = 'SUP_CHNG_SHIP_CD' THEN
  IF GET_BLOCK_PROPERTY('VSSL_MFSTS',UPDATE_ALLOWED) = 'FALSE' THEN
   :PARAMETER.RESET_BLOCKS := :PARAMETER.RESET_BLOCKS || 'VSSL_MFSTS' || ',';
   SET_BLOCK_PROPERTY('VSSL_MFSTS',UPDATE_ALLOWED,PROPERTY_TRUE);
  END IF;
  CHANGE_BLOCK_ITEMS_PROPS('VSSL_MFSTS',UPDATE_ALLOWED,FALSE);
  SET_ITEM_PROPERTY('VSSL_MFSTS.SHIP_CD',UPDATE_ALLOWED,PROPERTY_TRUE);
  :PARAMETER.RESET_ITEMS := :PARAMETER.RESET_ITEMS || 'SHIP_CD' || ',';
  GO_ITEM('VSSL_MFSTS.SHIP_CD');
 ELSIF :VSSL_MFSTS.CHOSEN_FUN = 'SUP_CHNG_VYG_NBR' THEN
  IF GET_BLOCK_PROPERTY('VSSL_MFSTS',UPDATE_ALLOWED) = 'FALSE' THEN
   :PARAMETER.RESET_BLOCKS := :PARAMETER.RESET_BLOCKS || 'VSSL_MFSTS' || ',';
   SET_BLOCK_PROPERTY('VSSL_MFSTS',UPDATE_ALLOWED,PROPERTY_TRUE);
  END IF;
  CHANGE_BLOCK_ITEMS_PROPS('VSSL_MFSTS',UPDATE_ALLOWED,FALSE);
  SET_ITEM_PROPERTY('VSSL_MFSTS.VYG_NBR',UPDATE_ALLOWED,PROPERTY_TRUE);
  :PARAMETER.RESET_ITEMS := :PARAMETER.RESET_ITEMS || 'VYG_NBR' || ',';
  GO_ITEM('VSSL_MFSTS.VYG_NBR');
 ELSIF :VSSL_MFSTS.CHOSEN_FUN = 'SUP_CHNG_ARRVL_DT' THEN
  IF GET_BLOCK_PROPERTY('VSSL_MFSTS',UPDATE_ALLOWED) = 'FALSE' THEN
   :PARAMETER.RESET_BLOCKS := :PARAMETER.RESET_BLOCKS || 'VSSL_MFSTS' || ',';
   SET_BLOCK_PROPERTY('VSSL_MFSTS',UPDATE_ALLOWED,PROPERTY_TRUE);
  END IF;
  CHANGE_BLOCK_ITEMS_PROPS('VSSL_MFSTS',UPDATE_ALLOWED,FALSE);
  SET_ITEM_PROPERTY('VSSL_MFSTS.ARRVL_DT',UPDATE_ALLOWED,PROPERTY_TRUE);
  :PARAMETER.RESET_ITEMS := :PARAMETER.RESET_ITEMS || 'ARRVL_DT' || ',';
  GO_ITEM('VSSL_MFSTS.ARRVL_DT');
 ELSIF :VSSL_MFSTS.CHOSEN_FUN = 'SUP_CHNG_UNLD_DT' THEN
  IF GET_BLOCK_PROPERTY('VSSL_MFSTS',UPDATE_ALLOWED) = 'FALSE' THEN
   :PARAMETER.RESET_BLOCKS := :PARAMETER.RESET_BLOCKS || 'VSSL_MFSTS' || ',';
   SET_BLOCK_PROPERTY('VSSL_MFSTS',UPDATE_ALLOWED,PROPERTY_TRUE);
  END IF;
  :GLOBAL.ORG_UNLD_DT := :VSSL_MFSTS.UNLD_DT;
  :VSSL_MFSTS.DPTR_DT := :VSSL_MFSTS.UNLD_DT;
  CHANGE_BLOCK_ITEMS_PROPS('VSSL_MFSTS',UPDATE_ALLOWED,FALSE);
  SET_ITEM_PROPERTY('VSSL_MFSTS.UNLD_DT',UPDATE_ALLOWED,PROPERTY_TRUE);
  :PARAMETER.RESET_ITEMS := :PARAMETER.RESET_ITEMS || 'UNLD_DT' || ',';
  GO_ITEM('VSSL_MFSTS.UNLD_DT');
 ELSIF :VSSL_MFSTS.CHOSEN_FUN = 'SUP_CHNG_DPTR_DT' THEN
  IF GET_BLOCK_PROPERTY('VSSL_MFSTS',UPDATE_ALLOWED) = 'FALSE' THEN
   :PARAMETER.RESET_BLOCKS := :PARAMETER.RESET_BLOCKS || 'VSSL_MFSTS' || ',';
   SET_BLOCK_PROPERTY('VSSL_MFSTS',UPDATE_ALLOWED,PROPERTY_TRUE);
  END IF;
  :GLOBAL.ORG_DPTR_DT := :VSSL_MFSTS.DPTR_DT;
  :VSSL_MFSTS.UNLD_DT := :VSSL_MFSTS.DPTR_DT;
  CHANGE_BLOCK_ITEMS_PROPS('VSSL_MFSTS',UPDATE_ALLOWED,FALSE);
  SET_ITEM_PROPERTY('VSSL_MFSTS.DPTR_DT',UPDATE_ALLOWED,PROPERTY_TRUE);
  :PARAMETER.RESET_ITEMS := :PARAMETER.RESET_ITEMS || 'DPTR_DT' || ',';
  GO_ITEM('VSSL_MFSTS.DPTR_DT');
 ELSIF :VSSL_MFSTS.CHOSEN_FUN = 'CHNG_ALL_MFST_DATA' THEN
  IF GET_BLOCK_PROPERTY('VSSL_MFSTS',UPDATE_ALLOWED) = 'FALSE' THEN
   :PARAMETER.RESET_BLOCKS := :PARAMETER.RESET_BLOCKS || 'VSSL_MFSTS' || ',';
   SET_BLOCK_PROPERTY('VSSL_MFSTS',UPDATE_ALLOWED,PROPERTY_TRUE);
  END IF;
  CHANGE_BLOCK_ITEMS_PROPS('VSSL_MFSTS',UPDATE_ALLOWED,FALSE);
  IF :PARAMETER.P_USER_TYPE != 3 THEN
   SET_ITEM_PROPERTY('VSSL_MFSTS.SHPG_AGNT_NBR',UPDATE_ALLOWED,PROPERTY_TRUE);
   :PARAMETER.RESET_ITEMS := :PARAMETER.RESET_ITEMS || 'SHPG_AGNT_NBR' || ',';
  END IF;
  SET_ITEM_PROPERTY('VSSL_MFSTS.SHIP_CD',UPDATE_ALLOWED,PROPERTY_TRUE);
  :PARAMETER.RESET_ITEMS := :PARAMETER.RESET_ITEMS || 'SHIP_CD' || ',';
  SET_ITEM_PROPERTY('VSSL_MFSTS.ARRVL_DT',UPDATE_ALLOWED,PROPERTY_TRUE);
  :PARAMETER.RESET_ITEMS := :PARAMETER.RESET_ITEMS || 'ARRVL_DT' || ',';
  IF GET_ITEM_PROPERTY('VSSL_MFSTS.UNLD_DT',ENABLED) = 'TRUE' THEN
   SET_ITEM_PROPERTY('VSSL_MFSTS.UNLD_DT',UPDATE_ALLOWED,PROPERTY_TRUE);
   :PARAMETER.RESET_ITEMS := :PARAMETER.RESET_ITEMS || 'UNLD_DT' || ',';
  END IF;
  IF GET_ITEM_PROPERTY('VSSL_MFSTS.DPTR_DT',ENABLED) = 'TRUE' THEN
   SET_ITEM_PROPERTY('VSSL_MFSTS.DPTR_DT',UPDATE_ALLOWED,PROPERTY_TRUE);
   :PARAMETER.RESET_ITEMS := :PARAMETER.RESET_ITEMS || 'DPTR_DT' || ',';
  END IF;
  SET_ITEM_PROPERTY('VSSL_MFSTS.VYG_NBR',UPDATE_ALLOWED,PROPERTY_TRUE);
  :PARAMETER.RESET_ITEMS := :PARAMETER.RESET_ITEMS || 'VYG_NBR' || ',';
  IF GET_ITEM_PROPERTY('VSSL_MFSTS.TOT_PSNGRS',ENABLED) = 'TRUE' THEN
   SET_ITEM_PROPERTY('VSSL_MFSTS.TOT_PSNGRS',UPDATE_ALLOWED,PROPERTY_TRUE);
   :PARAMETER.RESET_ITEMS := :PARAMETER.RESET_ITEMS || 'TOT_PSNGRS' || ',';
  END IF;
  SET_ITEM_PROPERTY('VSSL_MFSTS.MFST_RMRKS',UPDATE_ALLOWED,PROPERTY_TRUE);
  :PARAMETER.RESET_ITEMS := :PARAMETER.RESET_ITEMS || 'MFST_RMRKS' || ',';
  GO_ITEM('VSSL_MFSTS.SHIP_CD');
 END IF;
END;
```

#### MFST_FRAMES · POST-QUERY

- Level: Block · Owner: `MFST_FRAMES` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 30 total / 24 active (non-blank, non-comment)
- Built-ins: NAME_IN, SET_BLOCK_PROPERTY, SET_RECORD_PROPERTY
- Program units (form): CG$SPSS2110_GLOBALS, CGFK$QRY_MFST_FRAMES_MF_SHAG_F, DSP_RGSTRD_BLS_CNTS
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.PUSH

```plsql
BEGIN

	DSP_RGSTRD_BLS_CNTS;
END;
/* CGFK$QRY_LOOKUP_DATA */
/* Query lookup data for the foreign key(s) */
BEGIN
  IF (name_in('MFST_FRAMES.SHPG_AGNT_NBR') IS NOT NULL) THEN
    BEGIN
      CGFK$QRY_MFST_FRAMES_MF_SHAG_F(
        :MFST_FRAMES.AGNT_ARBC_NAME    /* MOD: Value in Item :MFST_FRAMES.AGNT_ARBC_NAME.                                                                                                                                                     */
       ,:MFST_FRAMES.SHPG_AGNT_NBR );  /* IN : Value in Item :MFST_FRAMES.SHPG_AGNT_NBR.                                                                                                                                                      */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('رمز وكيل شحن غير صحيح', 'E', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
    SET_RECORD_PROPERTY(:SYSTEM.TRIGGER_RECORD, 'MFST_FRAMES', STATUS ,                 QUERY_STATUS);
  END IF;
END;

/* CGFK$RESET_BLOCK_WHERE_CLAUSE */
/* Resets block where clause */
BEGIN
  IF (CG$SPSS2110_GLOBALS.MFST_FRAMES_WHERE <> 'first_time') THEN
    set_block_property('MFST_FRAMES', DEFAULT_WHERE, CG$SPSS2110_GLOBALS.MFST_FRAMES_WHERE);
    CG$SPSS2110_GLOBALS.MFST_FRAMES_WHERE := 'first_time';
  END IF;
END;
```

#### MFST_FRAMES · PRE-QUERY

- Level: Block · Owner: `MFST_FRAMES` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 55 total / 46 active (non-blank, non-comment)
- Built-ins: FIND_BLOCK, GET_BLOCK_PROPERTY, NAME_IN, SET_BLOCK_PROPERTY
- Program units (form): CG$SPSS2110_GLOBALS
- Library / DB package calls: CG$SPSS2110_GLOBALS.MFST_FRAMES_WHERE, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE

```plsql
/* CGFK$DEFAULT_WHERE */
/* Add restrictive query on FK items if value(s) entered in non-table items    */
/* and/or if there are items which may contain nulls as valid values.  Code to */
/* restrict the query is added to the default where clause of the block.       */
BEGIN
  DECLARE
    block_id   Block := find_block('MFST_FRAMES');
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
    IF ( CG$SPSS2110_GLOBALS.MFST_FRAMES_WHERE = 'first_time') THEN
      CG$SPSS2110_GLOBALS.MFST_FRAMES_WHERE := get_block_property(block_id, DEFAULT_WHERE);
    END IF;
    def_where := CG$SPSS2110_GLOBALS.MFST_FRAMES_WHERE;

    sub_where := NULL;
    r_string := NAME_IN('MFST_FRAMES.AGNT_ARBC_NAME');
    IF (r_string IS NOT NULL) THEN
      BEGIN
        IF substr(r_string, 1,1) IN ('<','>','=') THEN
          sub_where := add_and( sub_where ) || '(AGNT_ARBC_NAME '|| r_string || ')';
        ELSIF substr(r_string, 1,1) ='#' THEN
          sub_where := add_and( sub_where ) || '(AGNT_ARBC_NAME '|| substr(r_string,2) || ')';
        ELSIF instr(r_string, '%') <> 0 THEN
          sub_where := add_and( sub_where ) || '(AGNT_ARBC_NAME LIKE '''|| replace(r_string,'''','''''') || ''')';
        ELSE
          sub_where := add_and( sub_where ) || '(AGNT_ARBC_NAME ='''|| replace(r_string,'''','''''') || ''')';
        END IF;
      END;
    END IF;
    IF (sub_where IS NOT NULL) THEN
      def_where := add_and( def_where ) || '((SHPG_AGNT_NBR) IN '||'(SELECT SHPG_AGNT_NBR '||'FROM SHPG_AGNTS WHERE '|| sub_where || '))';
    END IF;

    set_block_property(block_id, DEFAULT_WHERE, def_where);

  EXCEPTION
    WHEN VALUE_ERROR THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(33, 'Query criteria too complex - simplify and re-query'), 'E', 'OFG', 33);
      Des$Form_errors.RAISE_FAILURE;
  END;
END;
```

#### MFST_FRAMES · ON-ERROR

- Level: Block · Owner: `MFST_FRAMES` · Execution hierarchy: default (Override) · Fire in query: true
- Lines: 80 total / 58 active (non-blank, non-comment)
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
        IF (constraint_name = 'MF_VM_FK') THEN
          Des$Form_errors.PUSH('رقم المانفيست غير صحيح', 'E', 'OFG', 0);
        ELSIF (constraint_name = 'MF_SHAG_FK') THEN
          Des$Form_errors.PUSH('رمز وكيل شحن غير صحيح', 'E', 'OFG', 0);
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
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(35, 'Query of <p1> must be in context of <p2>', ' ملخص محتويات المانفيست','مانفيست الباخرة' ), 'E', 'OFG', 35);
      Des$Form_errors.RAISE_FAILURE;
    ELSIF (err_code = 41106) THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(36, 'Insert of <p1> must be in context of <p2>', ' ملخص محتويات المانفيست','مانفيست الباخرة' ), 'E', 'OFG', 36);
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

#### MFST_FRAMES · KEY-HELP

- Level: Block · Owner: `MFST_FRAMES` · Execution hierarchy: default (Override) · Fire in query: true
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

#### MFST_FRAMES · KEY-DELREC

- Level: Block · Owner: `MFST_FRAMES` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 3 total / 3 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.KEY_DELETE_RECORD

```plsql
BEGIN
tmplt.key_delete_record;
END;
```

#### MFST_FRAMES · POST-DELETE

- Level: Block · Owner: `MFST_FRAMES` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 3 total / 3 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: SEA_SHPMT.DISABLE_MAFAME

```plsql
BEGIN
 SEA_SHPMT.DISABLE_MAFAME;
END;
```

#### MFST_FRAMES · POST-INSERT

- Level: Block · Owner: `MFST_FRAMES` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 4 total / 3 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: SEA_SHPMT.DISABLE_MAFAME

```plsql
BEGIN

 SEA_SHPMT.DISABLE_MAFAME;
END;
```

#### MFST_FRAMES · POST-RECORD

- Level: Block · Owner: `MFST_FRAMES` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 4 total / 4 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): CHK_FRAME_BLS, CHK_FRAME_CNTNRS
- Library / DB package calls: –

```plsql
BEGIN
 CHK_FRAME_BLS;
 CHK_FRAME_CNTNRS;
END;
```

#### MFST_FRAMES · POST-UPDATE

- Level: Block · Owner: `MFST_FRAMES` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 3 total / 3 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: SEA_SHPMT.DISABLE_MAFAME

```plsql
BEGIN
 SEA_SHPMT.DISABLE_MAFAME;
END;
```

#### MFST_FRAMES · PRE-DELETE

- Level: Block · Owner: `MFST_FRAMES` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 32 total / 27 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: ACTIVITY.ADD_ACTIVITY, SEA_SHPMT.DISABLE_MAFAME, SEA_SHPMT.ENABLE_MAFAME, STR.DISPARBMSG

```plsql
---------
DECLARE
	actv_ret BOOLEAN;
	PKEY     VARCHAR2(200);
BEGIN
	IF :VSSL_MFSTS.EDI_STA_CD = 4 THEN
		--STR.DISPALERT('لا يمكن تنفيذ العملية لأن المانفيست في حالة انتظار إجراءات','ERROR');
		STR.DISPARBMSG(18,371,'ERROR');
		RAISE FORM_TRIGGER_FAILURE;
	END IF;
	IF :PARAMETER.P_PORT_TYPE = 2 THEN
		RAISE FORM_TRIGGER_FAILURE;
	END IF;
	PKEY := :VSSL_MFSTS.PORT_CD || '!' || :VSSL_MFSTS.MFST_TYPE || '!' || :VSSL_MFSTS.MFST_NBR|| '!' || :VSSL_MFSTS.MFST_DT || '!' || :MFST_FRAMES.SHPG_AGNT_NBR;
	actv_ret := activity.ADD_ACTIVITY(18, 2,3, PKEY);
  IF  actv_ret = FALSE THEN
      RAISE form_trigger_failure;
  END IF;
END;
---------


BEGIN
	IF :VSSL_MFSTS.EDI_ACCOUNT_ID IS NOT NULL AND :VSSL_MFSTS.EDI_STA_CD <> 9 THEN
		SEA_SHPMT.ENABLE_MAFAME;
	END IF;
	IF :ACTL_RGSTRD_BLS IS NOT NULL AND :ACTL_RGSTRD_BLS > 0
	THEN
		SEA_SHPMT.DISABLE_MAFAME;
		RAISE FORM_TRIGGER_FAILURE;
	END IF;
END;
```

#### MFST_FRAMES · PRE-INSERT

- Level: Block · Owner: `MFST_FRAMES` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 23 total / 18 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: ACTIVITY.ADD_ACTIVITY, SEA_SHPMT.DISABLE_MAFAME, SEA_SHPMT.ENABLE_MAFAME

```plsql
---------
DECLARE
	actv_ret BOOLEAN;
	PKEY     VARCHAR2(200);
BEGIN
	IF :VSSL_MFSTS.EDI_ACCOUNT_ID IS NOT NULL AND :VSSL_MFSTS.EDI_STA_CD <> 9 THEN
		SEA_SHPMT.ENABLE_MAFAME;
	END IF;
	
	IF :PARAMETER.P_PORT_TYPE = 2 AND :VSSL_MFSTS.PORT_CD <> 34 THEN
		SEA_SHPMT.DISABLE_MAFAME;
		RAISE FORM_TRIGGER_FAILURE;
	END IF;
	
	PKEY := :VSSL_MFSTS.PORT_CD || '!' || :VSSL_MFSTS.MFST_TYPE || '!' || :VSSL_MFSTS.MFST_NBR|| '!' || :VSSL_MFSTS.MFST_DT || '!' || :MFST_FRAMES.SHPG_AGNT_NBR;
	actv_ret := activity.ADD_ACTIVITY(18, 2,1, PKEY);
  
  IF  actv_ret = FALSE THEN
	SEA_SHPMT.DISABLE_MAFAME;
      RAISE form_trigger_failure;
  END IF;
END;
---------
```

#### MFST_FRAMES · PRE-UPDATE

- Level: Block · Owner: `MFST_FRAMES` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 20 total / 18 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: ACTIVITY.ADD_ACTIVITY, SEA_SHPMT.DISABLE_MAFAME, SEA_SHPMT.ENABLE_MAFAME

```plsql
---------
DECLARE
	actv_ret BOOLEAN;
	PKEY     VARCHAR2(200);
BEGIN
	IF :VSSL_MFSTS.EDI_ACCOUNT_ID IS NOT NULL AND :VSSL_MFSTS.EDI_STA_CD <> 9 THEN
		SEA_SHPMT.ENABLE_MAFAME;
	END IF;
	IF :PARAMETER.P_PORT_TYPE = 2 THEN
		SEA_SHPMT.DISABLE_MAFAME;
		RAISE FORM_TRIGGER_FAILURE;
	END IF;
	PKEY := :VSSL_MFSTS.PORT_CD || '!' || :VSSL_MFSTS.MFST_TYPE || '!' || :VSSL_MFSTS.MFST_NBR|| '!' || :VSSL_MFSTS.MFST_DT || '!' || :MFST_FRAMES.SHPG_AGNT_NBR;
	actv_ret := activity.ADD_ACTIVITY(18, 2,2, PKEY);
  IF  actv_ret = FALSE THEN
	SEA_SHPMT.DISABLE_MAFAME;
      RAISE form_trigger_failure;
  END IF;
END;
---------
```

#### MFST_FRAMES · WHEN-NEW-BLOCK-INSTANCE

- Level: Block · Owner: `MFST_FRAMES` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 3 total / 3 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
:GLOBAL.CURR_BLOCK := 'MFST_FRAMES';
END;
```

#### MFST_FRAMES · WHEN-NEW-RECORD-INSTANCE

- Level: Block · Owner: `MFST_FRAMES` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 89 total / 89 active (non-blank, non-comment)
- Built-ins: GET_ITEM_PROPERTY, SET_BLOCK_PROPERTY, SET_ITEM_PROPERTY
- Program units (form): ADJ_FUNS
- Library / DB package calls: HIJDATE.HIJ_DATE_DIFF_IN_DAYS

```plsql
BEGIN
	IF :SYSTEM.RECORD_STATUS IN ('QUERY','CHANGED') THEN
		SELECT EDI_STA_CD INTO :MFST_FRAMES.EDI_STA_CD
		FROM MFST_FRAMES
		WHERE
			PORT_CD = :MFST_FRAMES.PORT_CD AND
			MFST_TYPE = :MFST_FRAMES.MFST_TYPE AND
			MFST_NBR = :MFST_FRAMES.MFST_NBR AND
			MFST_DT = :MFST_FRAMES.MFST_DT AND
			SHPG_AGNT_NBR = :MFST_FRAMES.SHPG_AGNT_NBR;
	END IF;
	SET_BLOCK_PROPERTY('MFST_FRAMES',INSERT_ALLOWED,PROPERTY_TRUE);
	SET_BLOCK_PROPERTY('MFST_FRAMES',DELETE_ALLOWED,PROPERTY_TRUE);
	IF GET_ITEM_PROPERTY('MFST_FRAMES.AGNT_TOT_BLS',ENABLED) = 'TRUE' THEN
		SET_ITEM_PROPERTY('MFST_FRAMES.AGNT_TOT_BLS',INSERT_ALLOWED,PROPERTY_TRUE);
		SET_ITEM_PROPERTY('MFST_FRAMES.AGNT_TOT_BLS',UPDATE_ALLOWED,PROPERTY_TRUE);
	END IF;
	IF GET_ITEM_PROPERTY('MFST_FRAMES.EXCESS_BLS',ENABLED) = 'TRUE' THEN
		SET_ITEM_PROPERTY('MFST_FRAMES.EXCESS_BLS',INSERT_ALLOWED,PROPERTY_TRUE);
		SET_ITEM_PROPERTY('MFST_FRAMES.EXCESS_BLS',UPDATE_ALLOWED,PROPERTY_TRUE);
	END IF;
	IF GET_ITEM_PROPERTY('MFST_FRAMES.SHORTAGE_BLS',ENABLED) = 'TRUE' THEN
		SET_ITEM_PROPERTY('MFST_FRAMES.SHORTAGE_BLS',INSERT_ALLOWED,PROPERTY_TRUE);
		SET_ITEM_PROPERTY('MFST_FRAMES.SHORTAGE_BLS',UPDATE_ALLOWED,PROPERTY_TRUE);
	END IF;
	IF GET_ITEM_PROPERTY('MFST_FRAMES.AGNT_TOT_CNTNRS',ENABLED) = 'TRUE' THEN
		SET_ITEM_PROPERTY('MFST_FRAMES.AGNT_TOT_CNTNRS',INSERT_ALLOWED,PROPERTY_TRUE);
		SET_ITEM_PROPERTY('MFST_FRAMES.AGNT_TOT_CNTNRS',UPDATE_ALLOWED,PROPERTY_TRUE);
	END IF;
	:GLOBAL.CURR_BLOCK := 'MFST_FRAMES';
	ADJ_FUNS;
	IF (:VSSL_MFSTS.MFST_STG_CD = 5 AND :VSSL_MFSTS.MFST_TYPE IN (1,4)) OR :VSSL_MFSTS.EDI_STA_CD = 4 THEN
		SET_BLOCK_PROPERTY('MFST_FRAMES',INSERT_ALLOWED,PROPERTY_FALSE);
		SET_BLOCK_PROPERTY('MFST_FRAMES',DELETE_ALLOWED,PROPERTY_FALSE);
	END IF;
	IF (:VSSL_MFSTS.MFST_STG_CD = 5 AND :VSSL_MFSTS.MFST_TYPE IN (1,4)) OR :MFST_FRAMES.EDI_STA_CD = 4 THEN
		SET_ITEM_PROPERTY('MFST_FRAMES.AGNT_TOT_BLS',INSERT_ALLOWED,PROPERTY_FALSE);
		SET_ITEM_PROPERTY('MFST_FRAMES.AGNT_TOT_BLS',UPDATE_ALLOWED,PROPERTY_FALSE);
		SET_ITEM_PROPERTY('MFST_FRAMES.EXCESS_BLS',INSERT_ALLOWED,PROPERTY_FALSE);
		SET_ITEM_PROPERTY('MFST_FRAMES.EXCESS_BLS',UPDATE_ALLOWED,PROPERTY_FALSE);
		SET_ITEM_PROPERTY('MFST_FRAMES.SHORTAGE_BLS',INSERT_ALLOWED,PROPERTY_FALSE);
		SET_ITEM_PROPERTY('MFST_FRAMES.SHORTAGE_BLS',UPDATE_ALLOWED,PROPERTY_FALSE);
		SET_ITEM_PROPERTY('MFST_FRAMES.AGNT_TOT_CNTNRS',INSERT_ALLOWED,PROPERTY_FALSE);
		SET_ITEM_PROPERTY('MFST_FRAMES.AGNT_TOT_CNTNRS',UPDATE_ALLOWED,PROPERTY_FALSE);
	ELSIF :VSSL_MFSTS.MFST_STG_CD = 6 OR (:VSSL_MFSTS.MFST_STG_CD = 5 AND :VSSL_MFSTS.MFST_TYPE IN (2,5))
	THEN
		IF (:vssl_mfsts.mfst_type IN (1,4) AND hijdate.Hij_Date_Diff_In_Days(:ARRVL_DT,hijdate.cur_hij_date)>2 )
			OR
			(:vssl_mfsts.mfst_type IN (2,5) AND hijdate.Hij_Date_Diff_In_Days(:dptr_DT,hijdate.cur_hij_date)>1 )
		THEN
		IF GET_ITEM_PROPERTY('MFST_FRAMES.AGNT_TOT_BLS',ENABLED) = 'TRUE' THEN
			SET_ITEM_PROPERTY('MFST_FRAMES.AGNT_TOT_BLS',INSERT_ALLOWED,PROPERTY_FALSE);
			SET_ITEM_PROPERTY('MFST_FRAMES.AGNT_TOT_BLS',UPDATE_ALLOWED,PROPERTY_FALSE);
		END IF;
		IF :PARAMETER.P_JOB_ID <> 1 THEN
			IF GET_ITEM_PROPERTY('MFST_FRAMES.EXCESS_BLS',ENABLED) = 'TRUE' THEN
				SET_ITEM_PROPERTY('MFST_FRAMES.EXCESS_BLS',INSERT_ALLOWED,PROPERTY_FALSE);
				SET_ITEM_PROPERTY('MFST_FRAMES.EXCESS_BLS',UPDATE_ALLOWED,PROPERTY_FALSE);
			END IF;
			IF GET_ITEM_PROPERTY('MFST_FRAMES.SHORTAGE_BLS',ENABLED) = 'TRUE' THEN
				SET_ITEM_PROPERTY('MFST_FRAMES.SHORTAGE_BLS',INSERT_ALLOWED,PROPERTY_FALSE);
				SET_ITEM_PROPERTY('MFST_FRAMES.SHORTAGE_BLS',UPDATE_ALLOWED,PROPERTY_FALSE);
			END IF;
			IF GET_ITEM_PROPERTY('MFST_FRAMES.AGNT_TOT_CNTNRS',ENABLED) = 'TRUE' THEN
				SET_ITEM_PROPERTY('MFST_FRAMES.AGNT_TOT_CNTNRS',INSERT_ALLOWED,PROPERTY_FALSE);
				SET_ITEM_PROPERTY('MFST_FRAMES.AGNT_TOT_CNTNRS',UPDATE_ALLOWED,PROPERTY_FALSE);
			END IF;
		END IF;
		END IF;
	END IF;
	IF :VSSL_MFSTS.MFST_TYPE = 3 THEN -- FOR PETROL OPEN ALWAYS
		IF GET_ITEM_PROPERTY('MFST_FRAMES.AGNT_TOT_BLS',ENABLED) = 'TRUE' THEN
			SET_ITEM_PROPERTY('MFST_FRAMES.AGNT_TOT_BLS',INSERT_ALLOWED,PROPERTY_TRUE);
			SET_ITEM_PROPERTY('MFST_FRAMES.AGNT_TOT_BLS',UPDATE_ALLOWED,PROPERTY_TRUE);
		END IF;
		IF GET_ITEM_PROPERTY('MFST_FRAMES.EXCESS_BLS',ENABLED) = 'TRUE' THEN
			SET_ITEM_PROPERTY('MFST_FRAMES.EXCESS_BLS',INSERT_ALLOWED,PROPERTY_TRUE);
			SET_ITEM_PROPERTY('MFST_FRAMES.EXCESS_BLS',UPDATE_ALLOWED,PROPERTY_TRUE);
		END IF;
		IF GET_ITEM_PROPERTY('MFST_FRAMES.SHORTAGE_BLS',ENABLED) = 'TRUE' THEN
			SET_ITEM_PROPERTY('MFST_FRAMES.SHORTAGE_BLS',INSERT_ALLOWED,PROPERTY_TRUE);
			SET_ITEM_PROPERTY('MFST_FRAMES.SHORTAGE_BLS',UPDATE_ALLOWED,PROPERTY_TRUE);
		END IF;
		IF GET_ITEM_PROPERTY('MFST_FRAMES.AGNT_TOT_CNTNRS',ENABLED) = 'TRUE' THEN
			SET_ITEM_PROPERTY('MFST_FRAMES.AGNT_TOT_CNTNRS',INSERT_ALLOWED,PROPERTY_TRUE);
			SET_ITEM_PROPERTY('MFST_FRAMES.AGNT_TOT_CNTNRS',UPDATE_ALLOWED,PROPERTY_TRUE);
		END IF;
	END IF;
END;
```

#### MFST_FRAMES · WHEN-VALIDATE-RECORD

- Level: Block · Owner: `MFST_FRAMES` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 3 total / 3 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): CHK_FRAME_BLS
- Library / DB package calls: –

```plsql
BEGIN
 CHK_FRAME_BLS;
END;
```

#### VSSL_PSNGR_STATS · POST-QUERY

- Level: Block · Owner: `VSSL_PSNGR_STATS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 26 total / 21 active (non-blank, non-comment)
- Built-ins: NAME_IN, SET_BLOCK_PROPERTY, SET_RECORD_PROPERTY
- Program units (form): CG$SPSS2110_GLOBALS, CGFK$QRY_VSSL_PSNGR_STATS_VPSS
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH

```plsql
/* CGFK$QRY_LOOKUP_DATA */
/* Query lookup data for the foreign key(s) */
BEGIN
  IF (name_in('VSSL_PSNGR_STATS.CTRY_CD') IS NOT NULL) THEN
    BEGIN
      CGFK$QRY_VSSL_PSNGR_STATS_VPSS(
        :VSSL_PSNGR_STATS.CRTY_ARBC_NAME    /* MOD: Value in Item :VSSL_PSNGR_STATS.CRTY_ARBC_NAME.                                                                                                                                           */
       ,:VSSL_PSNGR_STATS.CTRY_CD       );  /* IN : Value in Item :VSSL_PSNGR_STATS.CTRY_CD.                                                                                                                                                  */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(13, 'This <p1> does not exist', 'الجنسية' ), 'E', 'OFG', 13);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
    SET_RECORD_PROPERTY(:SYSTEM.TRIGGER_RECORD, 'VSSL_PSNGR_STATS', STATUS ,                 QUERY_STATUS);
  END IF;
END;

/* CGFK$RESET_BLOCK_WHERE_CLAUSE */
/* Resets block where clause */
BEGIN
  IF (CG$SPSS2110_GLOBALS.VSSL_PSNGR_STATS_WHERE <> 'first_time') THEN
    set_block_property('VSSL_PSNGR_STATS', DEFAULT_WHERE, CG$SPSS2110_GLOBALS.VSSL_PSNGR_STATS_WHERE);
    CG$SPSS2110_GLOBALS.VSSL_PSNGR_STATS_WHERE := 'first_time';
  END IF;
END;
```

#### VSSL_PSNGR_STATS · PRE-QUERY

- Level: Block · Owner: `VSSL_PSNGR_STATS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 55 total / 46 active (non-blank, non-comment)
- Built-ins: FIND_BLOCK, GET_BLOCK_PROPERTY, NAME_IN, SET_BLOCK_PROPERTY
- Program units (form): CG$SPSS2110_GLOBALS
- Library / DB package calls: CG$SPSS2110_GLOBALS.VSSL_PSNGR_STATS_WHERE, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE

```plsql
/* CGFK$DEFAULT_WHERE */
/* Add restrictive query on FK items if value(s) entered in non-table items    */
/* and/or if there are items which may contain nulls as valid values.  Code to */
/* restrict the query is added to the default where clause of the block.       */
BEGIN
  DECLARE
    block_id   Block := find_block('VSSL_PSNGR_STATS');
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
    IF ( CG$SPSS2110_GLOBALS.VSSL_PSNGR_STATS_WHERE = 'first_time') THEN
      CG$SPSS2110_GLOBALS.VSSL_PSNGR_STATS_WHERE := get_block_property(block_id, DEFAULT_WHERE);
    END IF;
    def_where := CG$SPSS2110_GLOBALS.VSSL_PSNGR_STATS_WHERE;

    sub_where := NULL;
    r_string := NAME_IN('VSSL_PSNGR_STATS.CRTY_ARBC_NAME');
    IF (r_string IS NOT NULL) THEN
      BEGIN
        IF substr(r_string, 1,1) IN ('<','>','=') THEN
          sub_where := add_and( sub_where ) || '(CRTY_ARBC_NAME '|| r_string || ')';
        ELSIF substr(r_string, 1,1) ='#' THEN
          sub_where := add_and( sub_where ) || '(CRTY_ARBC_NAME '|| substr(r_string,2) || ')';
        ELSIF instr(r_string, '%') <> 0 THEN
          sub_where := add_and( sub_where ) || '(CRTY_ARBC_NAME LIKE '''|| replace(r_string,'''','''''') || ''')';
        ELSE
          sub_where := add_and( sub_where ) || '(CRTY_ARBC_NAME ='''|| replace(r_string,'''','''''') || ''')';
        END IF;
      END;
    END IF;
    IF (sub_where IS NOT NULL) THEN
      def_where := add_and( def_where ) || '((CTRY_CD) IN '||'(SELECT CTRY_CD '||'FROM COUNTRIES WHERE '|| sub_where || '))';
    END IF;

    set_block_property(block_id, DEFAULT_WHERE, def_where);

  EXCEPTION
    WHEN VALUE_ERROR THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(33, 'Query criteria too complex - simplify and re-query'), 'E', 'OFG', 33);
      Des$Form_errors.RAISE_FAILURE;
  END;
END;
```

#### VSSL_PSNGR_STATS · ON-ERROR

- Level: Block · Owner: `VSSL_PSNGR_STATS` · Execution hierarchy: default (Override) · Fire in query: true
- Lines: 80 total / 58 active (non-blank, non-comment)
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
        IF (constraint_name = 'VPSS_VM_FK') THEN
          Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(13, 'This <p1> does not exist', 'MFST_DT,MFST_TYPE,PORT_CD,MFST_NBR' ), 'E', 'OFG', 13);
        ELSIF (constraint_name = 'VPSS_CTRY_FK') THEN
          Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(13, 'This <p1> does not exist', 'الجنسية' ), 'E', 'OFG', 13);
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
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(35, 'Query of <p1> must be in context of <p2>', 'Vssl Psngr Stats','مانفيست الباخرة' ), 'E', 'OFG', 35);
      Des$Form_errors.RAISE_FAILURE;
    ELSIF (err_code = 41106) THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(36, 'Insert of <p1> must be in context of <p2>', 'Vssl Psngr Stats','مانفيست الباخرة' ), 'E', 'OFG', 36);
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

#### VSSL_PSNGR_STATS · KEY-HELP

- Level: Block · Owner: `VSSL_PSNGR_STATS` · Execution hierarchy: default (Override) · Fire in query: true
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

#### VSSL_PSNGR_STATS · PRE-DELETE

- Level: Block · Owner: `VSSL_PSNGR_STATS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 13 total / 13 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: ACTIVITY.ADD_ACTIVITY

```plsql
DECLARE
 ACTV_RET BOOLEAN;
 PKEY VARCHAR2(200);
BEGIN
 IF :PARAMETER.P_PORT_TYPE = 2 THEN
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
 PKEY := :VSSL_MFSTS.PORT_CD || '!' || :VSSL_MFSTS.MFST_TYPE || '!' || :VSSL_MFSTS.MFST_NBR|| '!' || :VSSL_MFSTS.MFST_DT || '!' || :VSSL_PSNGR_STATS.STAT_SEQ;
 ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,26,3,PKEY);
 IF ACTV_RET = FALSE THEN
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
END;
```

#### VSSL_PSNGR_STATS · PRE-INSERT

- Level: Block · Owner: `VSSL_PSNGR_STATS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 26 total / 22 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: ACTIVITY.ADD_ACTIVITY

```plsql
BEGIN
 SELECT NVL(MAX(STAT_SEQ),0) + 1
 INTO :VSSL_PSNGR_STATS.STAT_SEQ
 FROM VSSL_PSNGR_STATS
 WHERE PORT_CD = :VSSL_PSNGR_STATS.PORT_CD AND
       MFST_TYPE = :VSSL_PSNGR_STATS.MFST_TYPE AND
       MFST_NBR = :VSSL_PSNGR_STATS.MFST_NBR AND
       MFST_DT = :VSSL_PSNGR_STATS.MFST_DT;
END;

DECLARE
 ACTV_RET BOOLEAN;
 PKEY VARCHAR2(200);
BEGIN
 
 IF :PARAMETER.P_PORT_TYPE = 2 AND :VSSL_MFSTS.PORT_CD <> 34 THEN
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
 
 PKEY := :VSSL_MFSTS.PORT_CD || '!' || :VSSL_MFSTS.MFST_TYPE || '!' || :VSSL_MFSTS.MFST_NBR|| '!' || :VSSL_MFSTS.MFST_DT || '!' || :VSSL_PSNGR_STATS.STAT_SEQ;
 ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,26,1,PKEY);
 
 IF ACTV_RET = FALSE THEN
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
END;
```

#### VSSL_PSNGR_STATS · PRE-UPDATE

- Level: Block · Owner: `VSSL_PSNGR_STATS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 13 total / 13 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: ACTIVITY.ADD_ACTIVITY

```plsql
DECLARE
 ACTV_RET BOOLEAN;
 PKEY VARCHAR2(200);
BEGIN
 IF :PARAMETER.P_PORT_TYPE = 2 THEN
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
 PKEY := :VSSL_MFSTS.PORT_CD || '!' || :VSSL_MFSTS.MFST_TYPE || '!' || :VSSL_MFSTS.MFST_NBR|| '!' || :VSSL_MFSTS.MFST_DT || '!' || :VSSL_PSNGR_STATS.STAT_SEQ;
 ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,26,2,PKEY);
 IF ACTV_RET = FALSE THEN
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
END;
```

#### VSSL_PSNGR_STATS · WHEN-NEW-RECORD-INSTANCE

- Level: Block · Owner: `VSSL_PSNGR_STATS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 10 total / 9 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: INTRFACE.MAKE_BLOCK_FULL_OPERATION, INTRFACE.MAKE_BLOCK_QUERY_ONLY

```plsql
BEGIN
 INTRFACE.MAKE_BLOCK_FULL_OPERATION('VSSL_PSNGR_STATS',TRUE,TRUE,TRUE);
 IF :PARAMETER.P_USER_TYPE = 3 THEN

  INTRFACE.MAKE_BLOCK_QUERY_ONLY('VSSL_PSNGR_STATS');
 END IF;
 IF :VSSL_MFSTS.MFST_STG_CD = 5 OR :VSSL_MFSTS.EDI_STA_CD = 4 THEN
  INTRFACE.MAKE_BLOCK_QUERY_ONLY('VSSL_PSNGR_STATS');
 END IF;
END;
```

#### MFST_ROUTES · PRE-INSERT

- Level: Block · Owner: `MFST_ROUTES` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 68 total / 58 active (non-blank, non-comment)
- Built-ins: NAME_IN, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CGSF$CLRLU_MFST_ROUTES_MR_FP_F, CGUI$GET_NEXT_SEA_ROUTE_ISN_SE
- Library / DB package calls: ACTIVITY.ADD_ACTIVITY, CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE, SEA_SHPMT.DISABLE_MAFAME, SEA_SHPMT.ENABLE_MAFAME

```plsql
---------
DECLARE
	actv_ret BOOLEAN;
	PKEY     VARCHAR2(200);
BEGIN
	IF :VSSL_MFSTS.EDI_ACCOUNT_ID IS NOT NULL AND :VSSL_MFSTS.EDI_STA_CD <> 9 THEN
		SEA_SHPMT.ENABLE_MAFAME;
	END IF;
	
	IF :PARAMETER.P_PORT_TYPE = 2 AND :VSSL_MFSTS.PORT_CD <> 34 THEN
		SEA_SHPMT.DISABLE_MAFAME;
		RAISE FORM_TRIGGER_FAILURE;
	END IF;
	PKEY := :VSSL_MFSTS.PORT_CD || '!' || :VSSL_MFSTS.MFST_TYPE || '!' || :VSSL_MFSTS.MFST_NBR|| '!' || :VSSL_MFSTS.MFST_DT || '!' || :MFST_ROUTES.CTRY_CD || '!' || :MFST_ROUTES.PORT_TYPE_CD || '!' || :MFST_ROUTES.FRGN_PORT_CD;
	actv_ret := activity.ADD_ACTIVITY(18, 3,1, PKEY);
  IF  actv_ret = FALSE THEN
	SEA_SHPMT.DISABLE_MAFAME;
      RAISE form_trigger_failure;
  END IF;
END;
---------

BEGIN
:PORT_TYPE_CD :=1;

IF :ORDER_SEQ IS NULL AND :VSSL_MFSTS.MFST_NBR IS NOT NULL
THEN
	SELECT NVL(MAX(ORDER_SEQ),0) +1
	INTO :ORDER_SEQ
	FROM MFST_ROUTES
	WHERE PORT_CD = :VSSL_MFSTS.PORT_CD
	AND MFST_TYPE = :VSSL_MFSTS.MFST_TYPE
	AND MFST_NBR = :VSSL_MFSTS.MFST_NBR
	AND MFST_DT = :VSSL_MFSTS.MFST_DT;
END IF;
END;
/* CGFK$CLR_FK_ON_INS */
/* Clear foreign key columns if any optional columns are null */
BEGIN
  IF (name_in('MFST_ROUTES.CTRY_CD') IS NULL AND name_in('MFST_ROUTES.FRGN_PORT_CD') IS NULL AND name_in('MFST_ROUTES.PORT_TYPE_CD') IS NULL) THEN
    BEGIN
      CGSF$CLRLU_MFST_ROUTES_MR_FP_F;
    EXCEPTION
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
END;

/* CGUI$GET_UNIQUE_ID */
/* Generate unique identifier value for item from unique source */
BEGIN
  IF (name_in('MFST_ROUTES.ROUTE_ISN') IS NULL) THEN
    BEGIN
      CGUI$GET_NEXT_SEA_ROUTE_ISN_SE(
        :MFST_ROUTES.ROUTE_ISN);  /* OUT: Next value from sequence                                                                                                                                                                            */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(3, 'No row in table <p1>', 'SYS.DUAL' ), 'F', 'OFG', 3);
        Des$Form_errors.RAISE_FAILURE;
      WHEN TOO_MANY_ROWS THEN
        Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(24, 'More than one row in table <p1>', 'SYS.DUAL' ), 'F', 'OFG', 24);
        Des$Form_errors.RAISE_FAILURE;
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
END;
```

#### MFST_ROUTES · KEY-DUPREC

- Level: Block · Owner: `MFST_ROUTES` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 23 total / 15 active (non-blank, non-comment)
- Built-ins: DUPLICATE_RECORD
- Program units (form): –
- Library / DB package calls: CG$CHK_PACKAGE_FAILURE, CGTE$OTHER_EXCEPTIONS

```plsql
/* CGUI$PRESERVE_UID */
/* Save the value of the UID item prior to duplicating the record */
BEGIN
  :GLOBAL.CG$TEMP_0 := :MFST_ROUTES.ROUTE_ISN;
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
  :MFST_ROUTES.ROUTE_ISN := :GLOBAL.CG$TEMP_0;
END;
```

#### MFST_ROUTES · POST-QUERY

- Level: Block · Owner: `MFST_ROUTES` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 33 total / 28 active (non-blank, non-comment)
- Built-ins: NAME_IN, SET_BLOCK_PROPERTY, SET_RECORD_PROPERTY
- Program units (form): CG$SPSS2110_GLOBALS, CGFK$QRY_MFST_ROUTES_MR_FP_FK
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE

```plsql
/* CGFK$QRY_LOOKUP_DATA */
/* Query lookup data for the foreign key(s) */
BEGIN
  IF (name_in('MFST_ROUTES.CTRY_CD') IS NOT NULL OR name_in('MFST_ROUTES.FRGN_PORT_CD') IS NOT NULL OR name_in('MFST_ROUTES.PORT_TYPE_CD') IS NOT NULL) THEN
    BEGIN
      CGFK$QRY_MFST_ROUTES_MR_FP_FK(
        :MFST_ROUTES.CRTY_ARBC_NAME        /* MOD: Value in Item :MFST_ROUTES.CRTY_ARBC_NAME.                                                                                                                                                 */
       ,:MFST_ROUTES.L_CTRY_CTRY_STATUS    /* MOD: Value in Item :MFST_ROUTES.L_CTRY_CTRY_STATUS.                                                                                                                                             */
       ,:MFST_ROUTES.FP_PORT_ENG_NAME      /* MOD: Value in Item :MFST_ROUTES.FP_PORT_ENG_NAME.                                                                                                                                               */
       ,:MFST_ROUTES.PORT_TYPE_CD          /* IN : Value in Item :MFST_ROUTES.PORT_TYPE_CD.                                                                                                                                                   */
       ,:MFST_ROUTES.CTRY_CD               /* IN : Value in Item :MFST_ROUTES.CTRY_CD.                                                                                                                                                        */
       ,:MFST_ROUTES.FRGN_PORT_CD      );  /* IN : Value in Item :MFST_ROUTES.FRGN_PORT_CD.                                                                                                                                                   */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('رمز الجمرك غير صحيح..استخدم القائمة للاستعلام', 'E', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
    SET_RECORD_PROPERTY(:SYSTEM.TRIGGER_RECORD, 'MFST_ROUTES', STATUS ,                 QUERY_STATUS);
  ELSE
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(78, '<p1> must be entered', 'الدولة,ميناء' ), 'E', 'OFG', 78);
      Des$Form_errors.RAISE_FAILURE;
  END IF;
END;

/* CGFK$RESET_BLOCK_WHERE_CLAUSE */
/* Resets block where clause */
BEGIN
  IF (CG$SPSS2110_GLOBALS.MFST_ROUTES_WHERE <> 'first_time') THEN
    set_block_property('MFST_ROUTES', DEFAULT_WHERE, CG$SPSS2110_GLOBALS.MFST_ROUTES_WHERE);
    CG$SPSS2110_GLOBALS.MFST_ROUTES_WHERE := 'first_time';
  END IF;
END;
```

#### MFST_ROUTES · PRE-QUERY

- Level: Block · Owner: `MFST_ROUTES` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 56 total / 47 active (non-blank, non-comment)
- Built-ins: FIND_BLOCK, GET_BLOCK_PROPERTY, NAME_IN, SET_BLOCK_PROPERTY
- Program units (form): CG$SPSS2110_GLOBALS
- Library / DB package calls: CG$SPSS2110_GLOBALS.MFST_ROUTES_WHERE, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE

```plsql
/* CGFK$DEFAULT_WHERE */
/* Add restrictive query on FK items if value(s) entered in non-table items    */
/* and/or if there are items which may contain nulls as valid values.  Code to */
/* restrict the query is added to the default where clause of the block.       */
BEGIN
  DECLARE
    block_id   Block := find_block('MFST_ROUTES');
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
    IF ( CG$SPSS2110_GLOBALS.MFST_ROUTES_WHERE = 'first_time') THEN
      CG$SPSS2110_GLOBALS.MFST_ROUTES_WHERE := get_block_property(block_id, DEFAULT_WHERE);
    END IF;
    def_where := CG$SPSS2110_GLOBALS.MFST_ROUTES_WHERE;

    sub_where := NULL;
    r_string := NAME_IN('MFST_ROUTES.FP_PORT_ENG_NAME');
    IF (r_string IS NOT NULL) THEN
      BEGIN
        IF substr(r_string, 1,1) IN ('<','>','=') THEN
          sub_where := add_and( sub_where ) || '(PORT_ENG_NAME '|| r_string || ')';
        ELSIF substr(r_string, 1,1) ='#' THEN
          sub_where := add_and( sub_where ) || '(PORT_ENG_NAME '|| substr(r_string,2) || ')';
        ELSIF instr(r_string, '%') <> 0 THEN
          sub_where := add_and( sub_where ) || '(PORT_ENG_NAME LIKE '''|| replace(r_string,'''','''''') || ''')';
        ELSE
          sub_where := add_and( sub_where ) || '(PORT_ENG_NAME ='''|| replace(r_string,'''','''''') || ''')';
        END IF;
      END;
    END IF;
    IF (sub_where IS NOT NULL) THEN
      def_where := add_and( def_where ) || '((nvl(FRGN_PORT_CD, ''CG$NULL''), nvl(to_char(CTRY_CD), ''CG$NULL''), nvl(PORT_TYPE_CD, ''CG$NULL'')) IN '||'(SELECT nvl(PORT_CD, ''CG$NULL''), nvl(to_char(CTRY_CD), ''CG$NULL''),
          nvl(PORT_TYPE_CD, ''CG$NULL'') '||'FROM FORIEGN_PORTS WHERE '|| sub_where || '))';
    END IF;

    set_block_property(block_id, DEFAULT_WHERE, def_where);

  EXCEPTION
    WHEN VALUE_ERROR THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(33, 'Query criteria too complex - simplify and re-query'), 'E', 'OFG', 33);
      Des$Form_errors.RAISE_FAILURE;
  END;
END;
```

#### MFST_ROUTES · ON-ERROR

- Level: Block · Owner: `MFST_ROUTES` · Execution hierarchy: default (Override) · Fire in query: true
- Lines: 82 total / 60 active (non-blank, non-comment)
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
        IF (constraint_name = 'MR_VM_FK') THEN
          Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(13, 'This <p1> does not exist', 'PORT_CD,MFST_NBR,MFST_DT,MFST_TYPE' ), 'E', 'OFG', 13);
        ELSIF (constraint_name = 'MR_VB_FK') THEN
          Des$Form_errors.PUSH('خطأ في بيانات البوليصة', 'E', 'OFG', 0);
        ELSIF (constraint_name = 'MR_FP_FK') THEN
          Des$Form_errors.PUSH('رمز الجمرك غير صحيح..استخدم القائمة للاستعلام', 'E', 'OFG', 0);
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
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(35, 'Query of <p1> must be in context of <p2>', 'مسار رحلة الباخرة','مانفيست الباخرة' ), 'E', 'OFG', 35);
      Des$Form_errors.RAISE_FAILURE;
    ELSIF (err_code = 41106) THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(36, 'Insert of <p1> must be in context of <p2>', 'مسار رحلة الباخرة','مانفيست الباخرة' ), 'E', 'OFG', 36);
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

#### MFST_ROUTES · KEY-HELP

- Level: Block · Owner: `MFST_ROUTES` · Execution hierarchy: default (Override) · Fire in query: true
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

#### MFST_ROUTES · KEY-DELREC

- Level: Block · Owner: `MFST_ROUTES` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 3 total / 3 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.KEY_DELETE_RECORD

```plsql
BEGIN
tmplt.key_delete_record;
END;
```

#### MFST_ROUTES · POST-DELETE

- Level: Block · Owner: `MFST_ROUTES` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 3 total / 3 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: SEA_SHPMT.DISABLE_MAFAME

```plsql
BEGIN
 SEA_SHPMT.DISABLE_MAFAME;
END;
```

#### MFST_ROUTES · POST-INSERT

- Level: Block · Owner: `MFST_ROUTES` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 3 total / 3 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: SEA_SHPMT.DISABLE_MAFAME

```plsql
BEGIN
 SEA_SHPMT.DISABLE_MAFAME;
END;
```

#### MFST_ROUTES · POST-UPDATE

- Level: Block · Owner: `MFST_ROUTES` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 4 total / 3 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: SEA_SHPMT.DISABLE_MAFAME

```plsql
BEGIN

 SEA_SHPMT.DISABLE_MAFAME;
END;
```

#### MFST_ROUTES · PRE-DELETE

- Level: Block · Owner: `MFST_ROUTES` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 20 total / 18 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: ACTIVITY.ADD_ACTIVITY, SEA_SHPMT.DISABLE_MAFAME, SEA_SHPMT.ENABLE_MAFAME

```plsql
---------
DECLARE
	actv_ret BOOLEAN;
	PKEY     VARCHAR2(200);
BEGIN
	IF :VSSL_MFSTS.EDI_ACCOUNT_ID IS NOT NULL AND :VSSL_MFSTS.EDI_STA_CD <> 9 THEN
		SEA_SHPMT.ENABLE_MAFAME;
	END IF;
	IF :PARAMETER.P_PORT_TYPE = 2 THEN
		SEA_SHPMT.DISABLE_MAFAME;
		RAISE FORM_TRIGGER_FAILURE;
	END IF;
	PKEY := :VSSL_MFSTS.PORT_CD || '!' || :VSSL_MFSTS.MFST_TYPE || '!' || :VSSL_MFSTS.MFST_NBR|| '!' || :VSSL_MFSTS.MFST_DT || '!' || :MFST_ROUTES.CTRY_CD || '!' || :MFST_ROUTES.PORT_TYPE_CD || '!' || :MFST_ROUTES.FRGN_PORT_CD;
	actv_ret := activity.ADD_ACTIVITY(18, 3,2, PKEY);
  IF  actv_ret = FALSE THEN
	SEA_SHPMT.DISABLE_MAFAME;
      RAISE form_trigger_failure;
  END IF;
END;
---------
```

#### MFST_ROUTES · PRE-UPDATE

- Level: Block · Owner: `MFST_ROUTES` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 9 total / 9 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: SEA_SHPMT.DISABLE_MAFAME, SEA_SHPMT.ENABLE_MAFAME

```plsql
BEGIN
	IF :VSSL_MFSTS.EDI_ACCOUNT_ID IS NOT NULL AND :VSSL_MFSTS.EDI_STA_CD <> 9 THEN
		SEA_SHPMT.ENABLE_MAFAME;
	END IF;
	IF :PARAMETER.P_PORT_TYPE = 2 THEN
		SEA_SHPMT.DISABLE_MAFAME;
		RAISE FORM_TRIGGER_FAILURE;
	END IF;
END;
```

#### MFST_ROUTES · WHEN-CREATE-RECORD

- Level: Block · Owner: `MFST_ROUTES` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 3 total / 3 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
 :PORT_TYPE_CD :=1;
END;
```

#### MFST_ROUTES · WHEN-NEW-RECORD-INSTANCE

- Level: Block · Owner: `MFST_ROUTES` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 6 total / 6 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: INTRFACE.MAKE_BLOCK_FULL_OPERATION, INTRFACE.MAKE_BLOCK_QUERY_ONLY

```plsql
BEGIN
 INTRFACE.MAKE_BLOCK_FULL_OPERATION('MFST_ROUTES',TRUE,TRUE,TRUE);
 IF :VSSL_MFSTS.MFST_STG_CD = 5 OR :VSSL_MFSTS.EDI_STA_CD = 4 THEN
  INTRFACE.MAKE_BLOCK_QUERY_ONLY('MFST_ROUTES');
 END IF;
END;
```

#### MFST_PCS · POST-QUERY

- Level: Block · Owner: `MFST_PCS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 26 total / 21 active (non-blank, non-comment)
- Built-ins: NAME_IN, SET_BLOCK_PROPERTY, SET_RECORD_PROPERTY
- Program units (form): CG$SPSS2110_GLOBALS, CGFK$QRY_MFST_PCS_MPC_PC_FK
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH

```plsql
/* CGFK$QRY_LOOKUP_DATA */
/* Query lookup data for the foreign key(s) */
BEGIN
  IF (name_in('MFST_PCS.PORT_CNTRCTR_CD') IS NOT NULL) THEN
    BEGIN
      CGFK$QRY_MFST_PCS_MPC_PC_FK(
        :MFST_PCS.L_PC_PORT_CNTRCTR_ANAME    /* MOD: Value in Item :MFST_PCS.L_PC_PORT_CNTRCTR_ANAME.                                                                                                                                         */
       ,:MFST_PCS.PORT_CNTRCTR_CD        );  /* IN : Value in Item :MFST_PCS.PORT_CNTRCTR_CD.                                                                                                                                                 */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(13, 'This <p1> does not exist', 'رمز  المتعهد' ), 'E', 'OFG', 13);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
    SET_RECORD_PROPERTY(:SYSTEM.TRIGGER_RECORD, 'MFST_PCS', STATUS ,                 QUERY_STATUS);
  END IF;
END;

/* CGFK$RESET_BLOCK_WHERE_CLAUSE */
/* Resets block where clause */
BEGIN
  IF (CG$SPSS2110_GLOBALS.MFST_PCS_WHERE <> 'first_time') THEN
    set_block_property('MFST_PCS', DEFAULT_WHERE, CG$SPSS2110_GLOBALS.MFST_PCS_WHERE);
    CG$SPSS2110_GLOBALS.MFST_PCS_WHERE := 'first_time';
  END IF;
END;
```

#### MFST_PCS · PRE-QUERY

- Level: Block · Owner: `MFST_PCS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 55 total / 46 active (non-blank, non-comment)
- Built-ins: FIND_BLOCK, GET_BLOCK_PROPERTY, NAME_IN, SET_BLOCK_PROPERTY
- Program units (form): CG$SPSS2110_GLOBALS
- Library / DB package calls: CG$SPSS2110_GLOBALS.MFST_PCS_WHERE, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE

```plsql
/* CGFK$DEFAULT_WHERE */
/* Add restrictive query on FK items if value(s) entered in non-table items    */
/* and/or if there are items which may contain nulls as valid values.  Code to */
/* restrict the query is added to the default where clause of the block.       */
BEGIN
  DECLARE
    block_id   Block := find_block('MFST_PCS');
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
    IF ( CG$SPSS2110_GLOBALS.MFST_PCS_WHERE = 'first_time') THEN
      CG$SPSS2110_GLOBALS.MFST_PCS_WHERE := get_block_property(block_id, DEFAULT_WHERE);
    END IF;
    def_where := CG$SPSS2110_GLOBALS.MFST_PCS_WHERE;

    sub_where := NULL;
    r_string := NAME_IN('MFST_PCS.L_PC_PORT_CNTRCTR_ANAME');
    IF (r_string IS NOT NULL) THEN
      BEGIN
        IF substr(r_string, 1,1) IN ('<','>','=') THEN
          sub_where := add_and( sub_where ) || '(PORT_CNTRCTR_ANAME '|| r_string || ')';
        ELSIF substr(r_string, 1,1) ='#' THEN
          sub_where := add_and( sub_where ) || '(PORT_CNTRCTR_ANAME '|| substr(r_string,2) || ')';
        ELSIF instr(r_string, '%') <> 0 THEN
          sub_where := add_and( sub_where ) || '(PORT_CNTRCTR_ANAME LIKE '''|| replace(r_string,'''','''''') || ''')';
        ELSE
          sub_where := add_and( sub_where ) || '(PORT_CNTRCTR_ANAME ='''|| replace(r_string,'''','''''') || ''')';
        END IF;
      END;
    END IF;
    IF (sub_where IS NOT NULL) THEN
      def_where := add_and( def_where ) || '((PORT_CNTRCTR_CD) IN '||'(SELECT PORT_CNTRCTR_CD '||'FROM PORT_CONTRACTORS WHERE '|| sub_where || '))';
    END IF;

    set_block_property(block_id, DEFAULT_WHERE, def_where);

  EXCEPTION
    WHEN VALUE_ERROR THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(33, 'Query criteria too complex - simplify and re-query'), 'E', 'OFG', 33);
      Des$Form_errors.RAISE_FAILURE;
  END;
END;
```

#### MFST_PCS · ON-ERROR

- Level: Block · Owner: `MFST_PCS` · Execution hierarchy: default (Override) · Fire in query: true
- Lines: 80 total / 58 active (non-blank, non-comment)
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
        IF (constraint_name = 'MPC_VMFSTS_FK') THEN
          Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(13, 'This <p1> does not exist', 'MFST_TYPE,PORT_CD,MFST_NBR,MFST_DT' ), 'E', 'OFG', 13);
        ELSIF (constraint_name = 'MPC_PC_FK') THEN
          Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(13, 'This <p1> does not exist', 'رمز  المتعهد' ), 'E', 'OFG', 13);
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
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(35, 'Query of <p1> must be in context of <p2>', 'Mfst Pcs','مانفيست الباخرة' ), 'E', 'OFG', 35);
      Des$Form_errors.RAISE_FAILURE;
    ELSIF (err_code = 41106) THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(36, 'Insert of <p1> must be in context of <p2>', 'Mfst Pcs','مانفيست الباخرة' ), 'E', 'OFG', 36);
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

#### MFST_PCS · KEY-HELP

- Level: Block · Owner: `MFST_PCS` · Execution hierarchy: default (Override) · Fire in query: true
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

#### MFST_PCS · WHEN-NEW-RECORD-INSTANCE

- Level: Block · Owner: `MFST_PCS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 7 total / 6 active (non-blank, non-comment)
- Built-ins: SET_BLOCK_PROPERTY
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
	IF (:VSSL_MFSTS.MFST_STG_CD = 5 ) OR :VSSL_MFSTS.EDI_STA_CD = 4 THEN
		SET_BLOCK_PROPERTY('MFST_PCS',INSERT_ALLOWED,PROPERTY_FALSE);
		SET_BLOCK_PROPERTY('MFST_PCS',DELETE_ALLOWED,PROPERTY_FALSE);
	END IF;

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

#### VSSL_MFSTS.PORT_CD · KEY-LISTVAL

- Level: Item · Owner: `VSSL_MFSTS.PORT_CD` · Execution hierarchy: default (Override)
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

#### VSSL_MFSTS.PORT_CD · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `VSSL_MFSTS.PORT_CD` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 79 total / 74 active (non-blank, non-comment)
- Built-ins: NAME_IN
- Program units (form): CGFK$CHK_VSSL_MFSTS_VM_SDP_FK, CGFK$CHK_VSSL_MFSTS_VM_SHP_FK, CGUV$CHK_VM_ARVL_UK, CGUV$CHK_VM_UK
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE

```plsql
/* CGFK$VALDIDATE_FK_OVF */
/* Check that foreign key value exists in referenced table */
BEGIN
  IF (name_in('VSSL_MFSTS.PORT_CD') IS NOT NULL AND name_in('VSSL_MFSTS.SHIP_CD') IS NOT NULL) THEN
    BEGIN
      CGFK$CHK_VSSL_MFSTS_VM_SHP_FK(
        :VSSL_MFSTS.CRTY_ARBC_NAME                /* MOD: Value in Item :VSSL_MFSTS.CRTY_ARBC_NAME.                                                                                                                                           */
       ,:VSSL_MFSTS.SHP_SHIP_STATUS               /* MOD: Value in Item :VSSL_MFSTS.SHP_SHIP_STATUS.                                                                                                                                          */
       ,:VSSL_MFSTS.SHP_NTLY_CTRY_CD              /* MOD: Value in Item :VSSL_MFSTS.SHP_NTLY_CTRY_CD.                                                                                                                                         */
       ,:VSSL_MFSTS.SHP_TANKER_OWNER_ENG_NAME     /* MOD: Value in Item :VSSL_MFSTS.SHP_TANKER_OWNER_ENG_NAME.                                                                                                                                */
       ,:VSSL_MFSTS.SHP_TANKER_OWNER_ARBC_NAME    /* MOD: Value in Item :VSSL_MFSTS.SHP_TANKER_OWNER_ARBC_NAME.                                                                                                                               */
       ,:VSSL_MFSTS.SHP_VSSL_ENG_NAME             /* MOD: Value in Item :VSSL_MFSTS.SHP_VSSL_ENG_NAME.                                                                                                                                        */
       ,:VSSL_MFSTS.VSSL_ARBC_NAME2               /* MOD: Value in Item :VSSL_MFSTS.VSSL_ARBC_NAME2.                                                                                                                                          */
       ,:VSSL_MFSTS.SHP_VSSL_STD_NAME             /* MOD: Value in Item :VSSL_MFSTS.SHP_VSSL_STD_NAME.                                                                                                                                        */
       ,:VSSL_MFSTS.SHIP_CD                       /* IN : Value in Item :VSSL_MFSTS.SHIP_CD.                                                                                                                                                  */
       ,:VSSL_MFSTS.PORT_CD                   );  /* IN : Value in Item :VSSL_MFSTS.PORT_CD.                                                                                                                                                  */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('رمز باخرة غير موجود..تأكد من الرمز الصحيح', 'W', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
  IF (name_in('VSSL_MFSTS.PORT_CD') IS NOT NULL) THEN
    BEGIN
      CGFK$CHK_VSSL_MFSTS_VM_SDP_FK(
        :VSSL_MFSTS.PORT_NAME    /* MOD: Value in Item :VSSL_MFSTS.PORT_NAME.                                                                                                                                                                 */
       ,:VSSL_MFSTS.PORT_CD  );  /* IN : Value in Item :VSSL_MFSTS.PORT_CD.                                                                                                                                                                   */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('رمز الجمرك غير صحيح', 'E', 'OFG', 0);
        Des$Form_errors.RAISE_FAILURE;
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
END;

/* CGUV$CHK_KEYS_ON_VAL_FLD */
/* Check item value against unique or primary key */
BEGIN
  IF (name_in('VSSL_MFSTS.PORT_CD') IS NOT NULL OR name_in('VSSL_MFSTS.MFST_DT') IS NOT NULL OR name_in('VSSL_MFSTS.MFST_TYPE') IS NOT NULL OR name_in('VSSL_MFSTS.SHIP_CD') IS NOT NULL OR name_in('VSSL_MFSTS.MFST_NBR') IS NOT NULL) THEN
  IF (name_in('VSSL_MFSTS.PORT_CD') IS NOT NULL OR name_in('VSSL_MFSTS.SHIP_CD') IS NOT NULL OR name_in('VSSL_MFSTS.MFST_NBR') IS NOT NULL) THEN
  BEGIN
    CGUV$CHK_VM_UK(
      :VSSL_MFSTS.SHIP_CD      /* IN : Item value                                                                                                                                                                                             */
     ,:VSSL_MFSTS.MFST_TYPE    /* IN : Value in Item :VSSL_MFSTS.MFST_TYPE.                                                                                                                                                                   */
     ,:VSSL_MFSTS.MFST_DT      /* IN : Value in Item :VSSL_MFSTS.MFST_DT.                                                                                                                                                                     */
     ,:VSSL_MFSTS.MFST_NBR     /* IN : Value in Item :VSSL_MFSTS.MFST_NBR.                                                                                                                                                                    */
     ,:VSSL_MFSTS.PORT_CD      /* IN : Value in Item :VSSL_MFSTS.PORT_CD.                                                                                                                                                                     */
     ,:SYSTEM.RECORD_STATUS);  /* IN : The ROWID                                                                                                                                                                                              */
    Des$Form_errors.PUSH('سبق تسجيل مانفيست لنفس الباخرة في نفس اليوم..تأكد من البيانات', 'W', 'OFG', 0);
  EXCEPTION
    WHEN NO_DATA_FOUND THEN NULL;
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
  END IF;
  END IF;
    IF (name_in('VSSL_MFSTS.ARRVL_DT') IS NOT NULL OR name_in('VSSL_MFSTS.PORT_CD') IS NOT NULL OR name_in('VSSL_MFSTS.MFST_TYPE') IS NOT NULL OR name_in('VSSL_MFSTS.SHIP_CD') IS NOT NULL) THEN
  IF (name_in('VSSL_MFSTS.ARRVL_DT') IS NOT NULL OR name_in('VSSL_MFSTS.PORT_CD') IS NOT NULL OR name_in('VSSL_MFSTS.SHIP_CD') IS NOT NULL) THEN
  BEGIN
    CGUV$CHK_VM_ARVL_UK(
      :VSSL_MFSTS.SHIP_CD      /* IN : Item value                                                                                                                                                                                             */
     ,:VSSL_MFSTS.ARRVL_DT     /* IN : Item value                                                                                                                                                                                             */
     ,:VSSL_MFSTS.MFST_TYPE    /* IN : Value in Item :VSSL_MFSTS.MFST_TYPE.                                                                                                                                                                   */
     ,:VSSL_MFSTS.MFST_DT      /* IN : Value in Item :VSSL_MFSTS.MFST_DT.                                                                                                                                                                     */
     ,:VSSL_MFSTS.MFST_NBR     /* IN : Value in Item :VSSL_MFSTS.MFST_NBR.                                                                                                                                                                    */
     ,:VSSL_MFSTS.PORT_CD      /* IN : Value in Item :VSSL_MFSTS.PORT_CD.                                                                                                                                                                     */
     ,:SYSTEM.RECORD_STATUS);  /* IN : The ROWID                                                                                                                                                                                              */
    Des$Form_errors.PUSH('سبق تسجيل مانفيست لنفس الباخرة في نفس اليوم..تأكد من البيانات', 'W', 'OFG', 0);
  EXCEPTION
    WHEN NO_DATA_FOUND THEN NULL;
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
  END IF;
    END IF;
END;
```

#### VSSL_MFSTS.PORT_CD2 · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `VSSL_MFSTS.PORT_CD2` · Execution hierarchy: default (Override)
- Lines: 6 total / 4 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGLY$WHEN_BUTTON_PRESSED */
/* Replicate default menu functionality */
BEGIN
  go_item('VSSL_MFSTS.PORT_CD');
  do_key('List_values');
END;
```

#### VSSL_MFSTS.PORT_NAME · KEY-LISTVAL

- Level: Item · Owner: `VSSL_MFSTS.PORT_NAME` · Execution hierarchy: default (Override)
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

#### VSSL_MFSTS.MFST_TYPE · KEY-LISTVAL

- Level: Item · Owner: `VSSL_MFSTS.MFST_TYPE` · Execution hierarchy: default (Override)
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

#### VSSL_MFSTS.MFST_NBR · KEY-LISTVAL

- Level: Item · Owner: `VSSL_MFSTS.MFST_NBR` · Execution hierarchy: default (Override)
- Lines: 49 total / 45 active (non-blank, non-comment)
- Built-ins: EXECUTE_QUERY, GET_BLOCK_PROPERTY, GET_ITEM_PROPERTY, GET_RECORD_PROPERTY, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CALL_MFSTS_LOV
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
	CALL_MFSTS_LOV;
	IF :GLOBAL.MFST_NBR IS NOT NULL
	THEN
      	:VSSL_MFSTS.MFST_NBR := :GLOBAL.MFST_NBR;
	      :VSSL_MFSTS.MFST_DT  := :GLOBAL.MFST_DT;
		:GLOBAL.PORT_CD := :VSSL_MFSTS.PORT_CD;
   		:GLOBAL.MFST_NBR := :VSSL_MFSTS.MFST_NBR;
   		:GLOBAL.MFST_DT := :VSSL_MFSTS.MFST_DT;
   		:GLOBAL.EXEC_QRY_NOW := 1;
		EXECUTE_QUERY(NO_VALIDATE);
 	END IF;


END;
```

#### VSSL_MFSTS.MFST_NBR · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `VSSL_MFSTS.MFST_NBR` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 54 total / 46 active (non-blank, non-comment)
- Built-ins: NAME_IN, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CGUV$CHK_VM_UK
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.PUSH, STR.DISPALERT

```plsql
DECLARE
	V_AGNT_EXPRT_DISBLE_DT VARCHAR2(200) := 'NULL';
	 my_message VARCHAR2(200) := 'NULL';

BEGIN


IF :VSSL_MFSTS.MFST_TYPE IN (1,2,3,4,5)  AND  :PARAMETER.P_USER_TYPE = 3  AND :VSSL_MFSTS.mfst_nbr IS NULL THEN
	BEGIN
		SELECT VAR_VALUE INTO V_AGNT_EXPRT_DISBLE_DT
		FROM SC_PORT_SETTING
		WHERE VAR_NAME = 'AGNT_EXPRT_DISBLE_DT'
		AND SYSOBJ_ID = 18;
	EXCEPTION
		WHEN NO_DATA_FOUND THEN
			NULL;
	END;

	IF V_AGNT_EXPRT_DISBLE_DT <> 'NULL' THEN
		IF TO_CHAR(HIJDATE.Cur_Hij_Date,'RRRR-MM-MI') >= V_AGNT_EXPRT_DISBLE_DT  THEN
						STR.DISPALERT('غير مسموح بانشاء مانفيست الا من خلال نظام التبادل الالكترونى','ERROR');
				RAISE FORM_TRIGGER_FAILURE;
		else
			my_message:=('سوف يتم ايقاف تسجيل مانفيست الصادر بنظام الجمرك بداية من تاريخ' || ' ' ||V_AGNT_EXPRT_DISBLE_DT );
			my_message:= my_message || ' ' || ('يجب ارسال بيانات المانفيست عن طريق نظام التبادل الالكتروني EDI.');
			STR.DISPALERT(my_message,'INFORMATION');
		end if ;
	end if ;
end if;


END;
/* CGUV$CHK_KEYS_ON_VAL_FLD */
/* Check item value against unique or primary key */
BEGIN
      IF (name_in('VSSL_MFSTS.PORT_CD') IS NOT NULL OR name_in('VSSL_MFSTS.MFST_DT') IS NOT NULL OR name_in('VSSL_MFSTS.MFST_TYPE') IS NOT NULL OR name_in('VSSL_MFSTS.SHIP_CD') IS NOT NULL OR name_in('VSSL_MFSTS.MFST_NBR') IS NOT NULL) THEN
  IF (name_in('VSSL_MFSTS.PORT_CD') IS NOT NULL OR name_in('VSSL_MFSTS.SHIP_CD') IS NOT NULL OR name_in('VSSL_MFSTS.MFST_NBR') IS NOT NULL) THEN
  BEGIN
    CGUV$CHK_VM_UK(
      :VSSL_MFSTS.SHIP_CD      /* IN : Item value                                                                                                                                                                                             */
     ,:VSSL_MFSTS.MFST_TYPE    /* IN : Value in Item :VSSL_MFSTS.MFST_TYPE.                                                                                                                                                                   */
     ,:VSSL_MFSTS.MFST_DT      /* IN : Value in Item :VSSL_MFSTS.MFST_DT.                                                                                                                                                                     */
     ,:VSSL_MFSTS.MFST_NBR     /* IN : Value in Item :VSSL_MFSTS.MFST_NBR.                                                                                                                                                                    */
     ,:VSSL_MFSTS.PORT_CD      /* IN : Value in Item :VSSL_MFSTS.PORT_CD.                                                                                                                                                                     */
     ,:SYSTEM.RECORD_STATUS);  /* IN : The ROWID                                                                                                                                                                                              */
    Des$Form_errors.PUSH('سبق تسجيل مانفيست لنفس الباخرة في نفس اليوم..تأكد من البيانات', 'W', 'OFG', 0);
  EXCEPTION
    WHEN NO_DATA_FOUND THEN NULL;
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
  END IF;
      END IF;
END;
```

#### VSSL_MFSTS.MFST_NBR · KEY-NEXT-ITEM

- Level: Item · Owner: `VSSL_MFSTS.MFST_NBR` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 68 total / 57 active (non-blank, non-comment)
- Built-ins: CLEAR_BLOCK, EXECUTE_QUERY, GO_ITEM, NEXT_ITEM
- Program units (form): CALL_MFSTS_LOV
- Library / DB package calls: STR.DISPARBMSG

```plsql
DECLARE
V_COUNT NUMBER;
BEGIN
:global.MFST_NBR := NULL;
:global.MFST_DT := NULL;
IF :VSSL_MFSTS.MFST_NBR IS NULL
THEN
	 NEXT_ITEM;
ELSE
BEGIN

IF :VSSL_MFSTS.MFST_NBR IS NOT NULL THEN

   SELECT COUNT(MFST_NBR)
   INTO V_COUNT
   FROM VSSL_MFSTS
   WHERE  PORT_CD   = :VSSL_MFSTS.PORT_CD
   AND    MFST_NBR = :VSSL_MFSTS.MFST_NBR
   AND    MFST_TYPE = :VSSL_MFSTS.MFST_TYPE;

 IF V_COUNT = 0 THEN
	:GLOBAL.FETCH_COUNTER := 0;
	--STR.DISPALERT('لا يوجد مانفيست بهذا الرقم..اترك الحقل خالي لانشاء مانفيست جديد','ERROR');
      STR.DISPARBMSG(18,80,'INFORMATION');

 ELSIF V_COUNT > 1 THEN
   :GLOBAL.FETCH_COUNTER := 1;
   :GLOBAL.PORT_CD := :VSSL_MFSTS.PORT_CD;
   :GLOBAL.EXEC_QRY_NOW := 1;
   CALL_MFSTS_LOV;
   	:PARAMETER.P_MFST_PORT_CD := :GLOBAL.PORT_CD;
   	:PARAMETER.P_MFST_NBR     := :GLOBAL.MFST_NBR;
		:PARAMETER.P_MFST_DT      := :GLOBAL.MFST_DT;
		:PARAMETER.P_MFST_TYPE    := 1;--:VSSL_MFSTS.MFST_TYPE;
 ELSIF V_COUNT = 1
 THEN
   :GLOBAL.FETCH_COUNTER := 1;
   SELECT MFST_DT INTO :VSSL_MFSTS.MFST_DT
   FROM VSSL_MFSTS
   WHERE  PORT_CD   = :VSSL_MFSTS.PORT_CD
   AND    MFST_NBR = :VSSL_MFSTS.MFST_NBR
   AND    MFST_TYPE = :VSSL_MFSTS.MFST_TYPE;

   :GLOBAL.PORT_CD := :VSSL_MFSTS.PORT_CD;
   :GLOBAL.MFST_NBR := :VSSL_MFSTS.MFST_NBR;
   :GLOBAL.MFST_DT := :VSSL_MFSTS.MFST_DT;
   :GLOBAL.EXEC_QRY_NOW := 1;

 END IF;
ELSE
	:GLOBAL.FETCH_COUNTER := 0;
END IF;

IF :global.EXEC_QRY_NOW = 1 AND :GLOBAL.FETCH_COUNTER = 1 THEN
	Clear_Block(No_Validate);
	execute_query;
	GO_ITEM('VSSL_MFSTS.SHPG_AGNT_NBR');
END IF;
END;
END IF;
EXCEPTION
	WHEN NO_DATA_FOUND THEN
		:GLOBAL.FETCH_COUNTER := 0;
		--STR.DISPALERT('لا يوجد مانفيست بهذا الرقم..اترك الحقل خالي لانشاء مانفيست جديد','ERROR');
            STR.DISPARBMSG(18,80,'INFORMATION');


END;
```

#### VSSL_MFSTS.MFST_LOV_BUT · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `VSSL_MFSTS.MFST_LOV_BUT` · Execution hierarchy: default (Override)
- Lines: 16 total / 14 active (non-blank, non-comment)
- Built-ins: EXECUTE_QUERY
- Program units (form): CALL_MFSTS_LOV
- Library / DB package calls: –

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
NULL;

BEGIN
CALL_MFSTS_LOV;
IF :GLOBAL.MFST_NBR IS NOT NULL
	THEN
      	:VSSL_MFSTS.MFST_NBR := :GLOBAL.MFST_NBR;
	      :VSSL_MFSTS.MFST_DT  := :GLOBAL.MFST_DT;
		:GLOBAL.PORT_CD := :VSSL_MFSTS.PORT_CD;
   		:GLOBAL.MFST_NBR := :VSSL_MFSTS.MFST_NBR;
   		:GLOBAL.MFST_DT := :VSSL_MFSTS.MFST_DT;
   		:GLOBAL.EXEC_QRY_NOW := 1;
		EXECUTE_QUERY(NO_VALIDATE);
 	END IF;
END;
```

#### VSSL_MFSTS.MFST_YEAR · KEY-LISTVAL

- Level: Item · Owner: `VSSL_MFSTS.MFST_YEAR` · Execution hierarchy: default (Override)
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

#### VSSL_MFSTS.MFST_DT · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `VSSL_MFSTS.MFST_DT` · Execution hierarchy: default (Override)
- Lines: 26 total / 19 active (non-blank, non-comment)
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

   IF :VSSL_MFSTS.MFST_DT > HIJDATE.CUR_HIJ_DATE
   THEN
	--RET := STR.DispArbMsg(16, 115,'ERROR');
	--MESSAGE('لا يمكن أن يكون تاريخ المانفيست أكبر من التاريخ الحالي');
	--MESSAGE('لا يمكن أن يكون تاريخ المانفيست أكبر من التاريخ الحالي');
      STR.DISPARBMSG(18,90,'ERROR');
	RAISE FORM_TRIGGER_FAILURE;
   END IF ;
END ;
```

#### VSSL_MFSTS.MFST_DT · POST-CHANGE

- Level: Item · Owner: `VSSL_MFSTS.MFST_DT` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 4 total / 3 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: HIJDATE.TO_GREG

```plsql
BEGIN
HIJDATE.TO_GREG(:VSSL_MFSTS.MFST_DT,:VSSL_MFSTS.MFST_G_DT);

END;
```

#### VSSL_MFSTS.MFST_DT · WHEN-NEW-ITEM-INSTANCE

- Level: Item · Owner: `VSSL_MFSTS.MFST_DT` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 6 total / 6 active (non-blank, non-comment)
- Built-ins: CLEAR_BLOCK, EXECUTE_QUERY
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
IF :global.EXEC_QRY_NOW = 1 AND :GLOBAL.FETCH_COUNTER = 1 THEN
	Clear_Block(No_Validate);
	execute_query;
END IF;
END;
```

#### VSSL_MFSTS.MFST_G_DT · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `VSSL_MFSTS.MFST_G_DT` · Execution hierarchy: default (Override)
- Lines: 18 total / 1 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
/*DECLARE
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
END;*/
NULL;
```

#### VSSL_MFSTS.MFST_G_DT · POST-CHANGE

- Level: Item · Owner: `VSSL_MFSTS.MFST_G_DT` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 3 total / 3 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: HIJDATE.TO_HIJRI

```plsql
BEGIN
HIJDATE.TO_HIJRI(:VSSL_MFSTS.MFST_G_DT,:VSSL_MFSTS.MFST_DT);
END;
```

#### VSSL_MFSTS.SHPG_AGNT_NBR · KEY-LISTVAL

- Level: Item · Owner: `VSSL_MFSTS.SHPG_AGNT_NBR` · Execution hierarchy: default (Override)
- Lines: 43 total / 40 active (non-blank, non-comment)
- Built-ins: GET_BLOCK_PROPERTY, GET_ITEM_PROPERTY, GET_RECORD_PROPERTY, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CALL_AGNTS_LOV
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
CALL_AGNTS_LOV;
IF :GLOBAL.SHPG_AGNT_NBR IS NOT NULL
THEN
	:VSSL_MFSTS.SHPG_AGNT_NBR := :GLOBAL.SHPG_AGNT_NBR;
	:VSSL_MFSTS.AGNT_ARBC_NAME := :GLOBAL.AGNT_ARBC_NAME;
END IF;

END;
```

#### VSSL_MFSTS.SHPG_AGNT_NBR · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `VSSL_MFSTS.SHPG_AGNT_NBR` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 44 total / 40 active (non-blank, non-comment)
- Built-ins: NAME_IN, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CGFK$CHK_VSSL_MFSTS_VM_SHAG_FK
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE, SEA_SHPMT.CHK_AGNT_IS_ACTV, STR.DISPALERT

```plsql
DECLARE
	EDI_SHPG_AGNT VARCHAR2(100);
	--VAR_EDI_START_DATE VARCHAR2(200) := 'NULL';
	ERROR_MSG VARCHAR2(1000);
	EDI_ERR_CD VARCHAR2(100);
BEGIN
	IF SEA_SHPMT.CHK_AGNT_IS_ACTV(:VSSL_MFSTS.SHPG_AGNT_NBR,ERROR_MSG,EDI_ERR_CD) <= 0 THEN
		STR.DISPALERT(ERROR_MSG,'ERROR');
		RAISE FORM_TRIGGER_FAILURE;
	END IF;
	IF :GLOBAL.VAR_EDI_START_DATE <> 'NULL' THEN

	IF :VSSL_MFSTS.MFST_TYPE = 1 THEN
		SELECT FILLER1 INTO EDI_SHPG_AGNT
		FROM SHPG_AGNTS
		WHERE SHPG_AGNT_NBR = :VSSL_MFSTS.SHPG_AGNT_NBR;
		IF EDI_SHPG_AGNT = 'EDI' THEN
			STR.DISPALERT('هذا الوكيل مشترك في نظام التبادل الإلكتروني. ولا يحق له إدخال بيانات باستخدام نظام الجمارك','ERROR');
			RAISE FORM_TRIGGER_FAILURE;
		END IF;
	END IF;
	end if;
EXCEPTION
	WHEN NO_DATA_FOUND THEN
		STR.DISPALERT('خطأ في رمز وكيل الشحن','ERROR');
		RAISE FORM_TRIGGER_FAILURE;
END;
/* CGFK$VALDIDATE_FK_OVF */
/* Check that foreign key value exists in referenced table */
BEGIN
  IF (name_in('VSSL_MFSTS.SHPG_AGNT_NBR') IS NOT NULL) THEN
    BEGIN
      CGFK$CHK_VSSL_MFSTS_VM_SHAG_FK(
        :VSSL_MFSTS.AGNT_ARBC_NAME    /* MOD: Value in Item :VSSL_MFSTS.AGNT_ARBC_NAME.                                                                                                                                                       */
       ,:VSSL_MFSTS.SHPG_AGNT_NBR );  /* IN : Value in Item :VSSL_MFSTS.SHPG_AGNT_NBR.                                                                                                                                                        */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('رمز وكيل الشحن غير صحيح ..استخدم القائمة للاستعلام', 'E', 'OFG', 0);
        Des$Form_errors.RAISE_FAILURE;
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
END;
```

#### VSSL_MFSTS.SHPG_AGNT_NBR · KEY-NEXT-ITEM

- Level: Item · Owner: `VSSL_MFSTS.SHPG_AGNT_NBR` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 11 total / 11 active (non-blank, non-comment)
- Built-ins: NEXT_ITEM, RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: SEA_SHPMT.CHK_AGNT_IS_ACTV, STR.DISPALERT

```plsql
DECLARE
ERROR_MSG VARCHAR2(1000);
 EDI_ERR_CD VARCHAR2(100);
BEGIN
IF SEA_SHPMT.CHK_AGNT_IS_ACTV(:VSSL_MFSTS.SHPG_AGNT_NBR,ERROR_MSG,EDI_ERR_CD) > 0
	THEN NEXT_ITEM;
ELSE
 STR.DISPALERT(ERROR_MSG,'ERROR');
 RAISE FORM_TRIGGER_FAILURE;
END IF;
END;
```

#### VSSL_MFSTS.SHPG_AGNT_NBR2 · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `VSSL_MFSTS.SHPG_AGNT_NBR2` · Execution hierarchy: default (Override)
- Lines: 6 total / 4 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGLY$WHEN_BUTTON_PRESSED */
/* Replicate default menu functionality */
BEGIN
  go_item('VSSL_MFSTS.SHPG_AGNT_NBR');
  do_key('List_values');
END;
```

#### VSSL_MFSTS.AGNT_ARBC_NAME · KEY-LISTVAL

- Level: Item · Owner: `VSSL_MFSTS.AGNT_ARBC_NAME` · Execution hierarchy: default (Override)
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

#### VSSL_MFSTS.MFST_STG_CD · KEY-LISTVAL

- Level: Item · Owner: `VSSL_MFSTS.MFST_STG_CD` · Execution hierarchy: default (Override)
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

#### VSSL_MFSTS.SHP_VSSL_STD_NAME · KEY-LISTVAL

- Level: Item · Owner: `VSSL_MFSTS.SHP_VSSL_STD_NAME` · Execution hierarchy: default (Override)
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

#### VSSL_MFSTS.SHIP_CD · KEY-LISTVAL

- Level: Item · Owner: `VSSL_MFSTS.SHIP_CD` · Execution hierarchy: default (Override)
- Lines: 37 total / 35 active (non-blank, non-comment)
- Built-ins: GET_BLOCK_PROPERTY, GET_ITEM_PROPERTY, GET_RECORD_PROPERTY, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CALL_SHIPS_LOV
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
CALL_SHIPS_LOV;
END;
```

#### VSSL_MFSTS.SHIP_CD · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `VSSL_MFSTS.SHIP_CD` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 116 total / 97 active (non-blank, non-comment)
- Built-ins: NAME_IN, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CGFK$CHK_VSSL_MFSTS_VM_SHP_FK, CGUV$CHK_VM_ARVL_UK, CGUV$CHK_VM_UK, DSP_SHIP_DATA
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.PUSH, STR.DISPALERT, STR.DISPARBMSG

```plsql
DECLARE

	V_IMO_EXIST NUMBER;
	V_SHIP_TYPE_CD 	NUMBER;
BEGIN

	SELECT SHIP_TYPE_CD INTO V_SHIP_TYPE_CD
	FROM 	SHIPS
	WHERE PORT_CD = :VSSL_MFSTS.PORT_CD
	AND	SHIP_CD = :VSSL_MFSTS.SHIP_CD
	;


IF V_SHIP_TYPE_CD <> 5 THEN
	SELECT COUNT(IMO_CD) INTO	 V_IMO_EXIST
	FROM 	SHIPS
	WHERE PORT_CD = :VSSL_MFSTS.PORT_CD
	AND	SHIP_CD = :VSSL_MFSTS.SHIP_CD
	;

	IF V_IMO_EXIST = 0 THEN
  		STR.DISPALERT('خطأ , لا يجد رقم IMO لهذه السفينه ','ERROR');
		RAISE FORM_TRIGGER_FAILURE;
	END IF;
END IF;


	DSP_SHIP_DATA;

 	IF :VSSL_MFSTS.MFST_TYPE IN (1,2)
			AND :PARAMETER.P_TRNFRD_MFST IS NOT NULL 	-- TRANSFERED MFST FROM ANOTHER PORT
			AND :GLOBAL.SHIP_TYPE_CD IS NOT NULL
			AND :GLOBAL.SHIP_TYPE_CD <> 5
	THEN
		--STR.DISPALERT('خطأ في نوع وسيلة النقل .. يجب أن تكون سيارة','ERROR');
            STR.DISPARBMSG(18,100,'ERROR');
		RAISE FORM_TRIGGER_FAILURE;

	ELSIF :VSSL_MFSTS.MFST_TYPE = 3 				-- OIL MFST
			AND :GLOBAL.SHIP_TYPE_CD IS NOT NULL
			AND :GLOBAL.SHIP_TYPE_CD <> 2
	THEN
		--STR.DISPALERT('خطأ في نوع وسيلة النقل .. يجب أن تكون ناقلة بترول','ERROR');
		STR.DISPARBMSG(18,105,'ERROR');
		RAISE FORM_TRIGGER_FAILURE;
	END IF;

END;


/* CGFK$VALDIDATE_FK_OVF */
/* Check that foreign key value exists in referenced table */
BEGIN
  IF (name_in('VSSL_MFSTS.PORT_CD') IS NOT NULL AND name_in('VSSL_MFSTS.SHIP_CD') IS NOT NULL) THEN
    BEGIN
      CGFK$CHK_VSSL_MFSTS_VM_SHP_FK(
        :VSSL_MFSTS.CRTY_ARBC_NAME                /* MOD: Value in Item :VSSL_MFSTS.CRTY_ARBC_NAME.                                                                                                                                           */
       ,:VSSL_MFSTS.SHP_SHIP_STATUS               /* MOD: Value in Item :VSSL_MFSTS.SHP_SHIP_STATUS.                                                                                                                                          */
       ,:VSSL_MFSTS.SHP_NTLY_CTRY_CD              /* MOD: Value in Item :VSSL_MFSTS.SHP_NTLY_CTRY_CD.                                                                                                                                         */
       ,:VSSL_MFSTS.SHP_TANKER_OWNER_ENG_NAME     /* MOD: Value in Item :VSSL_MFSTS.SHP_TANKER_OWNER_ENG_NAME.                                                                                                                                */
       ,:VSSL_MFSTS.SHP_TANKER_OWNER_ARBC_NAME    /* MOD: Value in Item :VSSL_MFSTS.SHP_TANKER_OWNER_ARBC_NAME.                                                                                                                               */
       ,:VSSL_MFSTS.SHP_VSSL_ENG_NAME             /* MOD: Value in Item :VSSL_MFSTS.SHP_VSSL_ENG_NAME.                                                                                                                                        */
       ,:VSSL_MFSTS.VSSL_ARBC_NAME2               /* MOD: Value in Item :VSSL_MFSTS.VSSL_ARBC_NAME2.                                                                                                                                          */
       ,:VSSL_MFSTS.SHP_VSSL_STD_NAME             /* MOD: Value in Item :VSSL_MFSTS.SHP_VSSL_STD_NAME.                                                                                                                                        */
       ,:VSSL_MFSTS.SHIP_CD                       /* IN : Value in Item :VSSL_MFSTS.SHIP_CD.                                                                                                                                                  */
       ,:VSSL_MFSTS.PORT_CD                   );  /* IN : Value in Item :VSSL_MFSTS.PORT_CD.                                                                                                                                                  */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('رمز باخرة غير موجود..تأكد من الرمز الصحيح', 'W', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
END;

/* CGUV$CHK_KEYS_ON_VAL_FLD */
/* Check item value against unique or primary key */
BEGIN
    IF (name_in('VSSL_MFSTS.PORT_CD') IS NOT NULL AND name_in('VSSL_MFSTS.MFST_DT') IS NOT NULL OR name_in('VSSL_MFSTS.MFST_TYPE') IS NOT NULL AND name_in('VSSL_MFSTS.SHIP_CD') IS NOT NULL) THEN
  IF (name_in('VSSL_MFSTS.PORT_CD') IS NOT NULL AND name_in('VSSL_MFSTS.SHIP_CD') IS NOT NULL) THEN
  BEGIN
    CGUV$CHK_VM_UK(
      :VSSL_MFSTS.SHIP_CD      /* IN : Item value                                                                                                                                                                                             */
     ,:VSSL_MFSTS.MFST_TYPE    /* IN : Value in Item :VSSL_MFSTS.MFST_TYPE.                                                                                                                                                                   */
     ,:VSSL_MFSTS.MFST_DT      /* IN : Value in Item :VSSL_MFSTS.MFST_DT.                                                                                                                                                                     */
     ,:VSSL_MFSTS.MFST_NBR     /* IN : Value in Item :VSSL_MFSTS.MFST_NBR.                                                                                                                                                                    */
     ,:VSSL_MFSTS.PORT_CD      /* IN : Value in Item :VSSL_MFSTS.PORT_CD.                                                                                                                                                                     */
     ,:SYSTEM.RECORD_STATUS);  /* IN : The ROWID                                                                                                                                                                                              */
    Des$Form_errors.PUSH('سبق تسجيل مانفيست لنفس الباخرة في نفس اليوم..تأكد من البيانات', 'W', 'OFG', 0);
  EXCEPTION
    WHEN NO_DATA_FOUND THEN NULL;
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
  END IF;
    END IF;
      IF (name_in('VSSL_MFSTS.ARRVL_DT') IS NOT NULL and name_in('VSSL_MFSTS.PORT_CD') IS NOT NULL and name_in('VSSL_MFSTS.MFST_TYPE') IS NOT NULL and name_in('VSSL_MFSTS.SHIP_CD') IS NOT NULL) THEN
  IF (name_in('VSSL_MFSTS.ARRVL_DT') IS NOT NULL and name_in('VSSL_MFSTS.PORT_CD') IS NOT NULL and name_in('VSSL_MFSTS.SHIP_CD') IS NOT NULL) THEN
  BEGIN
    CGUV$CHK_VM_ARVL_UK(
      :VSSL_MFSTS.SHIP_CD      /* IN : Item value                                                                                                                                                                                             */
     ,:VSSL_MFSTS.ARRVL_DT     /* IN : Item value                                                                                                                                                                                             */
     ,:VSSL_MFSTS.MFST_TYPE    /* IN : Value in Item :VSSL_MFSTS.MFST_TYPE.                                                                                                                                                                   */
     ,:VSSL_MFSTS.MFST_DT      /* IN : Value in Item :VSSL_MFSTS.MFST_DT.                                                                                                                                                                     */
     ,:VSSL_MFSTS.MFST_NBR     /* IN : Value in Item :VSSL_MFSTS.MFST_NBR.                                                                                                                                                                    */
     ,:VSSL_MFSTS.PORT_CD      /* IN : Value in Item :VSSL_MFSTS.PORT_CD.                                                                                                                                                                     */
     ,:SYSTEM.RECORD_STATUS);  /* IN : The ROWID                                                                                                                                                                                              */
    Des$Form_errors.PUSH('سبق تسجيل مانفيست لنفس الباخرة في نفس اليوم..تأكد من البيانات', 'W', 'OFG', 0);
  EXCEPTION
    WHEN NO_DATA_FOUND THEN NULL;
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
  END IF;
      END IF;
END;
```

#### VSSL_MFSTS.SHIP_CD · KEY-NEXT-ITEM

- Level: Item · Owner: `VSSL_MFSTS.SHIP_CD` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 10 total / 9 active (non-blank, non-comment)
- Built-ins: GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
 	IF :VSSL_MFSTS.MFST_TYPE  IN (1,2)
			AND :PARAMETER.P_TRNFRD_MFST IS NOT NULL 	-- TRANSFERED MFST FROM ANOTHER PORT
	THEN
			GO_ITEM('TRNFR_SRCE_PORT_CD');
	ELSE
			GO_ITEM('ARRVL_DT');
	END IF;

END;
```

#### VSSL_MFSTS.SHIPS_LOV_BUT · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `VSSL_MFSTS.SHIPS_LOV_BUT` · Execution hierarchy: default (Override)
- Lines: 6 total / 4 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): CALL_SHIPS_LOV
- Library / DB package calls: –

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
NULL;

BEGIN
CALL_SHIPS_LOV;
END;
```

#### VSSL_MFSTS.VSSL_ARBC_NAME2 · KEY-LISTVAL

- Level: Item · Owner: `VSSL_MFSTS.VSSL_ARBC_NAME2` · Execution hierarchy: default (Override)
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

#### VSSL_MFSTS.SHP_VSSL_ENG_NAME · KEY-LISTVAL

- Level: Item · Owner: `VSSL_MFSTS.SHP_VSSL_ENG_NAME` · Execution hierarchy: default (Override)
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

#### VSSL_MFSTS.AGNT_MFST_NBR · KEY-LISTVAL

- Level: Item · Owner: `VSSL_MFSTS.AGNT_MFST_NBR` · Execution hierarchy: default (Override)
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

#### VSSL_MFSTS.AGNT_MFST_NBR · WHEN-NEW-ITEM-INSTANCE

- Level: Item · Owner: `VSSL_MFSTS.AGNT_MFST_NBR` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 7 total / 7 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
	IF :SYSTEM.RECORD_STATUS = 'NEW' AND :VSSL_MFSTS.MFST_TYPE = 3
	THEN
		:AGNT_MFST_NBR := :VSSL_MFSTS.MFST_NBR;
		:AGNT_MFST_DT  :=  :VSSL_MFSTS.MFST_DT;
	END IF;
END;
```

#### VSSL_MFSTS.AGNT_MFST_DT · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `VSSL_MFSTS.AGNT_MFST_DT` · Execution hierarchy: default (Override)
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

#### VSSL_MFSTS.AGNT_MFST_DT · KEY-LISTVAL

- Level: Item · Owner: `VSSL_MFSTS.AGNT_MFST_DT` · Execution hierarchy: default (Override)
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

#### VSSL_MFSTS.AGNT_MFST_DT · KEY-F4

- Level: Item · Owner: `VSSL_MFSTS.AGNT_MFST_DT` · Execution hierarchy: default (Override)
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

#### VSSL_MFSTS.CAPTAIN_ARBC_NAME · KEY-LISTVAL

- Level: Item · Owner: `VSSL_MFSTS.CAPTAIN_ARBC_NAME` · Execution hierarchy: default (Override)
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

#### VSSL_MFSTS.SHP_TANKER_OWNER_ARBC_NAME · KEY-LISTVAL

- Level: Item · Owner: `VSSL_MFSTS.SHP_TANKER_OWNER_ARBC_NAME` · Execution hierarchy: default (Override)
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

#### VSSL_MFSTS.SHP_TANKER_OWNER_ENG_NAME · KEY-LISTVAL

- Level: Item · Owner: `VSSL_MFSTS.SHP_TANKER_OWNER_ENG_NAME` · Execution hierarchy: default (Override)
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

#### VSSL_MFSTS.CAPTAIN_ENG_NAME · KEY-LISTVAL

- Level: Item · Owner: `VSSL_MFSTS.CAPTAIN_ENG_NAME` · Execution hierarchy: default (Override)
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

#### VSSL_MFSTS.TON_LABEL · KEY-LISTVAL

- Level: Item · Owner: `VSSL_MFSTS.TON_LABEL` · Execution hierarchy: default (Override)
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

#### VSSL_MFSTS.TANKER_GROSS_WT · KEY-LISTVAL

- Level: Item · Owner: `VSSL_MFSTS.TANKER_GROSS_WT` · Execution hierarchy: default (Override)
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

#### VSSL_MFSTS.TANKER_GROSS_WT · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `VSSL_MFSTS.TANKER_GROSS_WT` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 9 total / 7 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: STR.DISPARBMSG

```plsql
BEGIN
IF :VSSL_MFSTS.MFST_TYPE = 3 AND :TANKER_GROSS_WT IS NULL
	THEN
		--STR.DISPALERT('يجب ادخال وزن الناقلة / قائم حتى تتمكن من الاستمرار','ERROR');
		STR.DISPARBMSG(18,135,'ERROR');
		RAISE FORM_TRIGGER_FAILURE;
	END IF;

END;
```

#### VSSL_MFSTS.LABEL_G_TON · KEY-LISTVAL

- Level: Item · Owner: `VSSL_MFSTS.LABEL_G_TON` · Execution hierarchy: default (Override)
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

#### VSSL_MFSTS.TANKER_NET_WT · KEY-LISTVAL

- Level: Item · Owner: `VSSL_MFSTS.TANKER_NET_WT` · Execution hierarchy: default (Override)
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

#### VSSL_MFSTS.TANKER_NET_WT · KEY-NEXT-ITEM

- Level: Item · Owner: `VSSL_MFSTS.TANKER_NET_WT` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 7 total / 6 active (non-blank, non-comment)
- Built-ins: GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
	IF :VSSL_MFSTS.MFST_TYPE = 3
	THEN
		GO_ITEM('MFST_FRAMES.SHPG_AGNT_NBR');
	END IF;

END;
```

#### VSSL_MFSTS.TANKER_NET_WT · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `VSSL_MFSTS.TANKER_NET_WT` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 21 total / 14 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: STR.DISPARBMSG

```plsql
BEGIN
IF :VSSL_MFSTS.MFST_TYPE = 3 AND :TANKER_NET_WT IS NULL
	THEN
		--STR.DISPALERT('يجب ادخال وزن الناقلة / صافي حتى تتمكن من الاستمرار','ERROR');
		STR.DISPARBMSG(18,140,'ERROR');
		RAISE FORM_TRIGGER_FAILURE;
	END IF;


IF :VSSL_MFSTS.MFST_TYPE = 3 AND :TANKER_NET_WT IS NOT NULL
					AND :TANKER_GROSS_WT IS NOT NULL
					AND :TANKER_NET_WT > :TANKER_GROSS_WT
 	THEN
		--STR.DISPALERT('يجب أن يكون الوزن صافي أقل من أو يساوي الوزن قائم ','ERROR');
		STR.DISPARBMSG(18,145,'ERROR');
		RAISE FORM_TRIGGER_FAILURE;
	END IF;



END;
```

#### VSSL_MFSTS.SHP_NTLY_CTRY_CD · KEY-LISTVAL

- Level: Item · Owner: `VSSL_MFSTS.SHP_NTLY_CTRY_CD` · Execution hierarchy: default (Override)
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

#### VSSL_MFSTS.CRTY_ARBC_NAME · KEY-LISTVAL

- Level: Item · Owner: `VSSL_MFSTS.CRTY_ARBC_NAME` · Execution hierarchy: default (Override)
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

#### VSSL_MFSTS.TRNFR_SRCE_PORT_CD · KEY-LISTVAL

- Level: Item · Owner: `VSSL_MFSTS.TRNFR_SRCE_PORT_CD` · Execution hierarchy: default (Override)
- Lines: 74 total / 64 active (non-blank, non-comment)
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
   pl_name VARCHAR2(100) := 'PORTS_PARAM';
   RET NUMBER;

 BEGIN
   pl_id := Get_Parameter_List(pl_name);
   IF Id_Null(pl_id) THEN
     pl_id := Create_Parameter_List(pl_name);
     IF Id_Null(pl_id) THEN
       ret := Str.Dispalert('Error creating parameter list '||pl_name, 'SYSTEM_ERROR');
       RAISE Form_Trigger_Failure;
     END IF;

   Add_Parameter(pl_id, 'WINDOW_TITLE', TEXT_PARAMETER, 'قائمة الموانى');
   Add_Parameter(pl_id, 'WINDOW_WIDTH', TEXT_PARAMETER, 5);
   Add_Parameter(pl_id, 'WINDOW_X_POS', TEXT_PARAMETER, 1.3);
   Add_Parameter(pl_id, 'WINDOW_Y_POS', TEXT_PARAMETER, .8);
   Add_Parameter(pl_id, 'ROW_COUNT', TEXT_PARAMETER, 12);

   CALL_FORM('PORTS_LOV.fmx',
              no_hide,
              no_replace,
              no_query_only,
              pl_id);

 	IF  :GLOBAL.PORT_CD  IS NOT NULL THEN
 		:TRNFR_SRCE_PORT_CD  := :GLOBAL.PORT_CD   ;
		:TRNFR_PORT_NAME      := :GLOBAL.PORT_NAME  ;


 	END IF;


   Destroy_Parameter_List(pl_id);
   ELSE
     ret := Str.DispAlert('Parameter list '||pl_name||' already EXISTS!','INFORMATION');
     RAISE Form_Trigger_Failure;
   END IF;
 END;
```

#### VSSL_MFSTS.TRNFR_SRCE_PORT_CD · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `VSSL_MFSTS.TRNFR_SRCE_PORT_CD` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 51 total / 41 active (non-blank, non-comment)
- Built-ins: NAME_IN, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CGFK$CHK_VSSL_MFSTS_VM_SDP_FK2, CGSF$CLRLU_VSSL_MFSTS_VM_SDP_F
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE, STR.DISPARBMSG

```plsql
BEGIN

IF :VSSL_MFSTS.MFST_TYPE  IN (1,2) AND  :PARAMETER.P_TRNFRD_MFST IS NOT NULL	-- TRANSFERED MFST FROM ANOTHER PORT

THEN
	IF :TRNFR_SRCE_PORT_CD IS NULL
	THEN
		RAISE FORM_TRIGGER_FAILURE;
	ELSIF :TRNFR_SRCE_PORT_CD  = :PARAMETER.P_CURR_PORT_CD
	THEN
		--STR.DISPALERT('الجمرك الوارد منه البضاعة لا يجب أن يكون نفس الجمرك الحالى','ERROR');
		STR.DISPARBMSG(18,110,'ERROR');
		RAISE FORM_TRIGGER_FAILURE;

	END IF;
END IF;

END;
/* CGFK$WVI_CLR_DEPS_OVF */
/* Clear dependent items, if this item is null. */
BEGIN
  IF (name_in('VSSL_MFSTS.TRNFR_SRCE_PORT_CD') IS NULL) THEN
    IF (:SYSTEM.RECORD_STATUS = 'NEW') THEN
      RETURN;
    END IF;
    BEGIN
      CGSF$CLRLU_VSSL_MFSTS_VM_SDP_F;
    EXCEPTION
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
END;

/* CGFK$VALDIDATE_FK_OVF */
/* Check that foreign key value exists in referenced table */
BEGIN
  IF (name_in('VSSL_MFSTS.TRNFR_SRCE_PORT_CD') IS NOT NULL) THEN
    BEGIN
      CGFK$CHK_VSSL_MFSTS_VM_SDP_FK2(
        :VSSL_MFSTS.TRNFR_PORT_NAME       /* MOD: Value in Item :VSSL_MFSTS.TRNFR_PORT_NAME.                                                                                                                                                  */
       ,:VSSL_MFSTS.TRNFR_SRCE_PORT_CD);  /* IN : Value in Item :VSSL_MFSTS.TRNFR_SRCE_PORT_CD.                                                                                                                                               */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('رمز جمرك التحويل غير صحيح', 'E', 'OFG', 0);
        Des$Form_errors.RAISE_FAILURE;
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
END;
```

#### VSSL_MFSTS.TRNFR_SRCE_PORT_CD2 · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `VSSL_MFSTS.TRNFR_SRCE_PORT_CD2` · Execution hierarchy: default (Override)
- Lines: 6 total / 4 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGLY$WHEN_BUTTON_PRESSED */
/* Replicate default menu functionality */
BEGIN
  go_item('VSSL_MFSTS.TRNFR_SRCE_PORT_CD');
  do_key('List_values');
END;
```

#### VSSL_MFSTS.TRNFR_PORT_NAME · KEY-LISTVAL

- Level: Item · Owner: `VSSL_MFSTS.TRNFR_PORT_NAME` · Execution hierarchy: default (Override)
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

#### VSSL_MFSTS.SHIPS_BUT · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `VSSL_MFSTS.SHIPS_BUT` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 3 total / 3 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): OPEN_SHIPS_FRM
- Library / DB package calls: –

```plsql
BEGIN
	OPEN_SHIPS_FRM;
END;
```

#### VSSL_MFSTS.OPEN_BLS · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `VSSL_MFSTS.OPEN_BLS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 3 total / 3 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): OPEN_MFST_DTLS_FRM
- Library / DB package calls: –

```plsql
BEGIN
	OPEN_MFST_DTLS_FRM;
END;
```

#### VSSL_MFSTS.T2AGNT · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `VSSL_MFSTS.T2AGNT` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 11 total / 9 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): CHK_FRAME_EXIST, CHNG_MFST_STG
- Library / DB package calls: STR.DISPARBMSG

```plsql
BEGIN
	IF CHK_FRAME_EXIST
	THEN
		CHNG_MFST_STG(2);
	ELSE
		--STR.DISPALERT('لا يمكن التحويل للوكيل قبل ادخال سطر واحد على الأقل في محتويات المانفيست','ERROR');
		STR.DISPARBMSG(18,55,'ERROR');
		RAISE FORM_TRIGGER_FAILURE;
	END IF;

END;
```

#### VSSL_MFSTS.T2CUSTM · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `VSSL_MFSTS.T2CUSTM` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 16 total / 12 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): CHNG_MFST_STG
- Library / DB package calls: SEA_SHPMT.REVIEW_MFST_DATA, STR.DISPARBMSG

```plsql
DECLARE
ERROR_MSG VARCHAR2(1000);


BEGIN
	IF SEA_SHPMT.REVIEW_MFST_DATA(:VSSL_MFSTS.PORT_CD ,:VSSL_MFSTS.MFST_NBR ,
				:VSSL_MFSTS.MFST_DT ,:VSSL_MFSTS.MFST_TYPE,ERROR_MSG) > 0
	THEN
		CHNG_MFST_STG(4);
	ELSE
		--STR.DISPALERT('لا يمكن التحويل للمراجعة قبل اتمام مراجعة بيانات المانفيست','ERROR');
		STR.DISPARBMSG(18,60,'ERROR');
		RAISE FORM_TRIGGER_FAILURE;
	END IF;

END;
```

#### VSSL_MFSTS.BAK2AGNT · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `VSSL_MFSTS.BAK2AGNT` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 3 total / 3 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): CHNG_MFST_STG
- Library / DB package calls: –

```plsql
BEGIN
CHNG_MFST_STG(3);
END;
```

#### VSSL_MFSTS.ACPT_BUT · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `VSSL_MFSTS.ACPT_BUT` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 14 total / 13 active (non-blank, non-comment)
- Built-ins: COMMIT (DB), RAISE FORM_TRIGGER_FAILURE
- Program units (form): CHNG_MFST_STG
- Library / DB package calls: SEA_SHPMT.REVIEW_MFST_DATA, STR.DISPARBMSG

```plsql
DECLARE
ERROR_MSG VARCHAR2(1000);
BEGIN
	IF SEA_SHPMT.REVIEW_MFST_DATA(:VSSL_MFSTS.PORT_CD ,:VSSL_MFSTS.MFST_NBR ,
				:VSSL_MFSTS.MFST_DT ,:VSSL_MFSTS.MFST_TYPE,ERROR_MSG) > 0
	THEN
		CHNG_MFST_STG(5);
		COMMIT;
	ELSE
		--STR.DISPALERT('لا يمكن التحويل الى مقبول و منتهي قبل اتمام مراجعة بيانات المانفيست','ERROR');
		STR.DISPARBMSG(18,65,'ERROR');
		RAISE FORM_TRIGGER_FAILURE;
	END IF;
END;
```

#### VSSL_MFSTS.ARRVL_DT · KEY-LISTVAL

- Level: Item · Owner: `VSSL_MFSTS.ARRVL_DT` · Execution hierarchy: default (Override)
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

#### VSSL_MFSTS.ARRVL_DT · KEY-F4

- Level: Item · Owner: `VSSL_MFSTS.ARRVL_DT` · Execution hierarchy: default (Override)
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

#### VSSL_MFSTS.ARRVL_DT · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `VSSL_MFSTS.ARRVL_DT` · Execution hierarchy: default (Override)
- Lines: 73 total / 57 active (non-blank, non-comment)
- Built-ins: NAME_IN, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CGUV$CHK_VM_ARVL_UK
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.PUSH, HIJDATE.HIJ_DATE_DIFF_IN_DAYS, HIJDATE.VALID_HIJ_DATE, STR.DISPALERT, STR.DISPARBMSG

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

IF :ARRVL_DT IS  NULL AND :VSSL_MFSTS.MFST_TYPE  IN ( 1,3)
THEN
	RAISE FORM_TRIGGER_FAILURE;
END IF;

IF :ARRVL_DT IS NOT NULL AND NVL(:VSSL_MFSTS.CHOSEN_FUN,'NULL') <> 'SUP_CHNG_ARRVL_DT' AND :PARAMETER.MFST_DT_CHK_DAYS > 0 THEN
	IF ABS(HIJDATE.HIJ_DATE_DIFF_IN_DAYS(:ARRVL_DT,:VSSL_MFSTS.MFST_DT)) > :PARAMETER.MFST_DT_CHK_DAYS THEN
		STR.DISPALERT('لا يمكن أن يكون تاريخ الوصول أكبر من أو أقل من تاريخ المانفيست بأكثر من ' || :PARAMETER.MFST_DT_CHK_DAYS || ' يوم','ERROR');
		RAISE FORM_TRIGGER_FAILURE;
	END IF;
END IF;

IF :VSSL_MFSTS.MFST_TYPE IN ( 1,3) AND :ARRVL_DT IS NOT NULL AND :UNLD_DT IS NOT NULL
	AND TO_CHAR(:ARRVL_DT ,'YYYY-MM-MI') > TO_CHAR(:UNLD_DT ,'YYYY-MM-MI')
THEN
	--MESSAGE('تاريخ  وصول الباخرة لا يكون بعد تاريخ انتهاء تفريغها');
	--MESSAGE('تاريخ  وصول الباخرة لا يكون بعد تاريخ انتهاء تفريغها');
	STR.DISPARBMSG(18,115,'ERROR');
	RAISE FORM_TRIGGER_FAILURE;
END IF;

	IF :VSSL_MFSTS.MFST_TYPE IN (2,3,5) AND :DPTR_DT IS NOT NULL AND :ARRVL_DT IS NOT NULL
		AND TO_CHAR(:ARRVL_DT ,'YYYY-MM-MI') > TO_CHAR(:DPTR_DT ,'YYYY-MM-MI')
	THEN
		--MESSAGE('تاريخ  ابحار الباخرة يجب أن يكون أكبر من أو يساوي تاريخ وصولها');
		--MESSAGE('تاريخ  ابحار الباخرة يجب أن يكون أكبر من أو يساوي تاريخ وصولها');
		STR.DISPARBMSG(18,130,'ERROR');
		RAISE FORM_TRIGGER_FAILURE;
	END IF;


END;
/* CGUV$CHK_KEYS_ON_VAL_FLD */
/* Check item value against unique or primary key */
BEGIN
  IF (name_in('VSSL_MFSTS.ARRVL_DT') IS NOT NULL OR name_in('VSSL_MFSTS.PORT_CD') IS NOT NULL OR name_in('VSSL_MFSTS.MFST_TYPE') IS NOT NULL OR name_in('VSSL_MFSTS.SHIP_CD') IS NOT NULL) THEN
  IF (name_in('VSSL_MFSTS.ARRVL_DT') IS NOT NULL OR name_in('VSSL_MFSTS.PORT_CD') IS NOT NULL OR name_in('VSSL_MFSTS.SHIP_CD') IS NOT NULL) THEN
  BEGIN
    CGUV$CHK_VM_ARVL_UK(
      :VSSL_MFSTS.SHIP_CD      /* IN : Item value                                                                                                                                                                                             */
     ,:VSSL_MFSTS.ARRVL_DT     /* IN : Item value                                                                                                                                                                                             */
     ,:VSSL_MFSTS.MFST_TYPE    /* IN : Value in Item :VSSL_MFSTS.MFST_TYPE.                                                                                                                                                                   */
     ,:VSSL_MFSTS.MFST_DT      /* IN : Value in Item :VSSL_MFSTS.MFST_DT.                                                                                                                                                                     */
     ,:VSSL_MFSTS.MFST_NBR     /* IN : Value in Item :VSSL_MFSTS.MFST_NBR.                                                                                                                                                                    */
     ,:VSSL_MFSTS.PORT_CD      /* IN : Value in Item :VSSL_MFSTS.PORT_CD.                                                                                                                                                                     */
     ,:SYSTEM.RECORD_STATUS);  /* IN : The ROWID                                                                                                                                                                                              */
    Des$Form_errors.PUSH('سبق تسجيل مانفيست لنفس الباخرة في نفس اليوم..تأكد من البيانات', 'W', 'OFG', 0);
  EXCEPTION
    WHEN NO_DATA_FOUND THEN NULL;
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
  END IF;
  END IF;
END;
```

#### VSSL_MFSTS.UNLD_DT · KEY-LISTVAL

- Level: Item · Owner: `VSSL_MFSTS.UNLD_DT` · Execution hierarchy: default (Override)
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

#### VSSL_MFSTS.UNLD_DT · KEY-F4

- Level: Item · Owner: `VSSL_MFSTS.UNLD_DT` · Execution hierarchy: default (Override)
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

#### VSSL_MFSTS.UNLD_DT · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `VSSL_MFSTS.UNLD_DT` · Execution hierarchy: default (Override)
- Lines: 39 total / 30 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: HIJDATE.HIJ_DATE_DIFF_IN_DAYS, HIJDATE.VALID_HIJ_DATE, STR.DISPALERT, STR.DISPARBMSG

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
IF :VSSL_MFSTS.MFST_TYPE IN (1,4) AND :ARRVL_DT IS NOT NULL AND :UNLD_DT IS NOT NULL
	AND TO_CHAR(:ARRVL_DT ,'YYYY-MM-MI') > TO_CHAR(:UNLD_DT ,'YYYY-MM-MI')
THEN
	--MESSAGE('تاريخ  انتهاء تفريغ الباخرة لا يكون قبل تاريخ وصولها');
	--MESSAGE('تاريخ  انتهاء تفريغ الباخرة لا يكون قبل تاريخ وصولها');
	STR.DISPARBMSG(18,120,'ERROR');
	RAISE FORM_TRIGGER_FAILURE;
END IF;


IF  :UNLD_DT IS  NULL AND :VSSL_MFSTS.MFST_TYPE IN (1,4)
THEN
	RAISE FORM_TRIGGER_FAILURE;
END IF;

IF :UNLD_DT IS NOT NULL AND NVL(:VSSL_MFSTS.CHOSEN_FUN,'NULL') <> 'SUP_CHNG_UNLD_DT' AND :PARAMETER.MFST_DT_CHK_DAYS > 0 THEN
	IF ABS(HIJDATE.HIJ_DATE_DIFF_IN_DAYS(:UNLD_DT,:VSSL_MFSTS.MFST_DT)) > :PARAMETER.MFST_DT_CHK_DAYS THEN
		STR.DISPALERT('لا يمكن أن يكون تاريخ التفريغ أكبر من أو أقل من تاريخ المانفيست بأكثر من ' || :PARAMETER.MFST_DT_CHK_DAYS || ' يوم','ERROR');
		RAISE FORM_TRIGGER_FAILURE;
	END IF;
END IF;

END;
```

#### VSSL_MFSTS.CNTNRS_LOV · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `VSSL_MFSTS.CNTNRS_LOV` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 3 total / 3 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): CALL_CNTNRS_LOV
- Library / DB package calls: –

```plsql
BEGIN
CALL_CNTNRS_LOV;
END;
```

#### VSSL_MFSTS.BL_LOV · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `VSSL_MFSTS.BL_LOV` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 3 total / 3 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): CALL_BLS_LOV
- Library / DB package calls: –

```plsql
BEGIN
CALL_BLS_LOV;
END;
```

#### VSSL_MFSTS.DPTR_DT · KEY-LISTVAL

- Level: Item · Owner: `VSSL_MFSTS.DPTR_DT` · Execution hierarchy: default (Override)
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

#### VSSL_MFSTS.DPTR_DT · KEY-F4

- Level: Item · Owner: `VSSL_MFSTS.DPTR_DT` · Execution hierarchy: default (Override)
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

#### VSSL_MFSTS.DPTR_DT · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `VSSL_MFSTS.DPTR_DT` · Execution hierarchy: default (Override)
- Lines: 62 total / 50 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: HIJDATE.HIJ_DATE_DIFF_IN_DAYS, HIJDATE.VALID_HIJ_DATE, STR.DISPALERT, STR.DISPARBMSG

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
 CNT NUMBER;
BEGIN
	IF :VSSL_MFSTS.MFST_TYPE IN (2,3,5) AND :DPTR_DT IS NULL
	THEN
		--MESSAGE('يجب ادخال تاريخ الابحار حتى تتمكن من الاستمرار');
		--MESSAGE('يجب ادخال تاريخ الابحار حتى تتمكن من الاستمرار');
		STR.DISPARBMSG(18,125,'ERROR');
		RAISE FORM_TRIGGER_FAILURE;
	END IF;

	IF :VSSL_MFSTS.MFST_TYPE IN (2,3,5) AND :DPTR_DT IS NOT NULL AND NVL(:VSSL_MFSTS.CHOSEN_FUN,'NULL') <> 'SUP_CHNG_DPTR_DT' AND :PARAMETER.MFST_DT_CHK_DAYS > 0 THEN
		IF ABS(HIJDATE.HIJ_DATE_DIFF_IN_DAYS(:DPTR_DT,:VSSL_MFSTS.MFST_DT)) > :PARAMETER.MFST_DT_CHK_DAYS THEN
			STR.DISPALERT('لا يمكن أن يكون تاريخ الإبحار أكبر من أو أقل من تاريخ المانفيست بأكثر من ' || :PARAMETER.MFST_DT_CHK_DAYS || ' يوم','ERROR');
			RAISE FORM_TRIGGER_FAILURE;
		END IF;
	END IF;

	IF :VSSL_MFSTS.MFST_TYPE IN (2,3,5) AND :DPTR_DT IS NOT NULL AND :ARRVL_DT IS NOT NULL
		AND TO_CHAR(:ARRVL_DT ,'YYYY-MM-MI') > TO_CHAR(:DPTR_DT ,'YYYY-MM-MI')
	THEN
		--MESSAGE('تاريخ  ابحار الباخرة يجب أن يكون أكبر من أو يساوي تاريخ وصولها');
		--MESSAGE('تاريخ  ابحار الباخرة يجب أن يكون أكبر من أو يساوي تاريخ وصولها');
		STR.DISPARBMSG(18,130,'ERROR');
		RAISE FORM_TRIGGER_FAILURE;
	END IF;

	IF :VSSL_MFSTS.MFST_TYPE = 5 AND :DPTR_DT IS NOT NULL THEN
		SELECT COUNT(1) INTO CNT FROM DUAL WHERE EXISTS
		(

			SELECT 1 FROM LOAD_PERMITS LP,TRANSHP_ITEMS TRI,VSSL_BLS VB
			WHERE LP.PORT_CD = :VSSL_MFSTS.PORT_CD AND LP.MFST_TYPE = :VSSL_MFSTS.MFST_TYPE
			AND LP.MFST_NBR = :VSSL_MFSTS.MFST_NBR AND LP.MFST_DT = :VSSL_MFSTS.MFST_DT
			AND LP.PORT_CD = TRI.PORT_CD AND LP.PERMIT_NBR = TRI.PERMIT_NBR
			AND LP.PERMIT_DT = TRI.PERMIT_DT AND TRI.PORT_CD = VB.PORT_CD
			AND TRI.MFST_TYPE = VB.MFST_TYPE AND TRI.MFST_NBR = VB.MFST_NBR
			AND TRI.MFST_DT = VB.MFST_DT AND TRI.BL_SEQ = VB.BL_SEQ
			AND TO_CHAR(VB.BL_UNLD_DT,'RRRR-MM-MI') > TO_CHAR(:VSSL_MFSTS.DPTR_DT,'RRRR-MM-MI')
		);
		IF CNT > 0 THEN
			--STR.DISPALERT('يوجد بوليصة أو أكثر مربوطة على تصريح تحميل مربوط على المانفيست تاريخ تفريغها أكبر من تاريخ الإبحار للباخرة','ERROR');
			STR.DISPARBMSG(18,336,'ERROR');
			RAISE FORM_TRIGGER_FAILURE;
		END IF;
	END IF;
END;
```

#### VSSL_MFSTS.UNLD_TIME · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `VSSL_MFSTS.UNLD_TIME` · Execution hierarchy: default (Override)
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

#### VSSL_MFSTS.UNLD_TIME · KEY-LISTVAL

- Level: Item · Owner: `VSSL_MFSTS.UNLD_TIME` · Execution hierarchy: default (Override)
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

#### VSSL_MFSTS.UNLD_TIME · KEY-F4

- Level: Item · Owner: `VSSL_MFSTS.UNLD_TIME` · Execution hierarchy: default (Override)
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

#### VSSL_MFSTS.VYG_NBR · KEY-LISTVAL

- Level: Item · Owner: `VSSL_MFSTS.VYG_NBR` · Execution hierarchy: default (Override)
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

#### VSSL_MFSTS.TOT_PSNGRS · KEY-LISTVAL

- Level: Item · Owner: `VSSL_MFSTS.TOT_PSNGRS` · Execution hierarchy: default (Override)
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

#### VSSL_MFSTS.MFST_RMRKS · KEY-LISTVAL

- Level: Item · Owner: `VSSL_MFSTS.MFST_RMRKS` · Execution hierarchy: default (Override)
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

#### VSSL_MFSTS.MFST_RMRKS · KEY-NEXT-ITEM

- Level: Item · Owner: `VSSL_MFSTS.MFST_RMRKS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 10 total / 8 active (non-blank, non-comment)
- Built-ins: GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
	IF :VSSL_MFSTS.MFST_TYPE = 3
	THEN
		GO_ITEM('AGNT_MFST_NBR');
	ELSE
 		GO_ITEM('MFST_FRAMES.SHPG_AGNT_NBR');

	END IF;

END;
```

#### VSSL_MFSTS.SHP_SHIP_STATUS · KEY-LISTVAL

- Level: Item · Owner: `VSSL_MFSTS.SHP_SHIP_STATUS` · Execution hierarchy: default (Override)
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

#### VSSL_MFSTS.TRANSMISSION_LOC · KEY-LISTVAL

- Level: Item · Owner: `VSSL_MFSTS.TRANSMISSION_LOC` · Execution hierarchy: default (Override)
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

#### VSSL_MFSTS.EDI_ACCOUNT_ID · KEY-LISTVAL

- Level: Item · Owner: `VSSL_MFSTS.EDI_ACCOUNT_ID` · Execution hierarchy: default (Override)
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

#### VSSL_MFSTS.EDI_DOC_REF_NBR · KEY-LISTVAL

- Level: Item · Owner: `VSSL_MFSTS.EDI_DOC_REF_NBR` · Execution hierarchy: default (Override)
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

#### VSSL_MFSTS.EDI_STA_CD · KEY-LISTVAL

- Level: Item · Owner: `VSSL_MFSTS.EDI_STA_CD` · Execution hierarchy: default (Override)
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

#### MFST_FRAMES.EDI_STA_CD · KEY-LISTVAL

- Level: Item · Owner: `MFST_FRAMES.EDI_STA_CD` · Execution hierarchy: default (Override)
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

#### MFST_FRAMES.EDI_STA_CD2 · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `MFST_FRAMES.EDI_STA_CD2` · Execution hierarchy: default (Override) · Fire in query: true
- Lines: 6 total / 4 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGLY$WHEN_BUTTON_PRESSED */
/* Replicate default menu functionality */
BEGIN
  go_item('MFST_FRAMES.EDI_STA_CD');
  do_key('List_values');
END;
```

#### MFST_FRAMES.SHPG_AGNT_NBR · KEY-LISTVAL

- Level: Item · Owner: `MFST_FRAMES.SHPG_AGNT_NBR` · Execution hierarchy: default (Override)
- Lines: 44 total / 40 active (non-blank, non-comment)
- Built-ins: GET_BLOCK_PROPERTY, GET_ITEM_PROPERTY, GET_RECORD_PROPERTY, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CALL_AGNTS_LOV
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
CALL_AGNTS_LOV;
IF :GLOBAL.SHPG_AGNT_NBR IS NOT NULL
THEN
	:MFST_FRAMES.SHPG_AGNT_NBR := :GLOBAL.SHPG_AGNT_NBR;
	:MFST_FRAMES.AGNT_ARBC_NAME := :GLOBAL.AGNT_ARBC_NAME;
END IF;

END;
```

#### MFST_FRAMES.SHPG_AGNT_NBR · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `MFST_FRAMES.SHPG_AGNT_NBR` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 81 total / 59 active (non-blank, non-comment)
- Built-ins: NAME_IN, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CGFK$CHK_MFST_FRAMES_MF_SHAG_F, CGUV$CHK_MF_PK
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE, STR.DISPALERT

```plsql
DECLARE
	EDI_SHPG_AGNT VARCHAR2(100);
	--VAR_EDI_START_DATE VARCHAR2(200) := 'NULL'; --> :GLOBAL.VAR_EDI_START_DATE
BEGIN

	IF :GLOBAL.VAR_EDI_START_DATE  <> 'NULL' 	THEN

	IF :VSSL_MFSTS.MFST_TYPE = 1 THEN
		SELECT FILLER1 INTO EDI_SHPG_AGNT
		FROM SHPG_AGNTS
		WHERE SHPG_AGNT_NBR = :VSSL_MFSTS.SHPG_AGNT_NBR;
		IF EDI_SHPG_AGNT = 'EDI' THEN
			STR.DISPALERT('هذا الوكيل مشترك في نظام التبادل الإلكتروني. ولا يحق له إدخال بيانات باستخدام نظام الجمارك','ERROR');
			RAISE FORM_TRIGGER_FAILURE;
		END IF;
	END IF;
	end if;

/*

	IF :VSSL_MFSTS.MFST_TYPE <> 1 THEN
		RETURN;
	END IF;
	SELECT FILLER1 INTO EDI_SHPG_AGNT
	FROM SHPG_AGNTS
	WHERE SHPG_AGNT_NBR = :MFST_FRAMES.SHPG_AGNT_NBR;
	IF EDI_SHPG_AGNT = 'EDI' THEN
		STR.DISPALERT('هذا الوكيل مشترك في نظام التبادل الإلكتروني. ولا يحق له إدخال بيانات باستخدام نظام الجمارك','ERROR');
		RAISE FORM_TRIGGER_FAILURE;
	END IF;
*/
EXCEPTION
	WHEN NO_DATA_FOUND THEN
		STR.DISPALERT('خطأ في رمز وكيل الشحن','ERROR');
		RAISE FORM_TRIGGER_FAILURE;
END;
/* CGFK$VALDIDATE_FK_OVF */
/* Check that foreign key value exists in referenced table */
BEGIN
  IF (name_in('MFST_FRAMES.SHPG_AGNT_NBR') IS NOT NULL) THEN
    BEGIN
      CGFK$CHK_MFST_FRAMES_MF_SHAG_F(
        :MFST_FRAMES.AGNT_ARBC_NAME    /* MOD: Value in Item :MFST_FRAMES.AGNT_ARBC_NAME.                                                                                                                                                     */
       ,:MFST_FRAMES.SHPG_AGNT_NBR );  /* IN : Value in Item :MFST_FRAMES.SHPG_AGNT_NBR.                                                                                                                                                      */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('رمز وكيل شحن غير صحيح', 'E', 'OFG', 0);
        Des$Form_errors.RAISE_FAILURE;
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
END;

/* CGUV$CHK_KEYS_ON_VAL_FLD */
/* Check item value against unique or primary key */
BEGIN
  IF (    name_in('VSSL_MFSTS.MFST_NBR') IS NOT NULL
      AND name_in('VSSL_MFSTS.MFST_DT') IS NOT NULL
      AND name_in('VSSL_MFSTS.SHPG_AGNT_NBR') IS NOT NULL
      AND name_in('VSSL_MFSTS.PORT_CD') IS NOT NULL
      AND name_in('MFST_FRAMES.MFST_TYPE') IS NOT NULL) THEN
  CGUV$CHK_MF_PK(
   :MFST_FRAMES.MFST_DT          /* IN : Item value                                                                                                                                                                                        */
   ,:MFST_FRAMES.MFST_NBR         /* IN : Item value                                                                                                                                                                                        */
   ,:MFST_FRAMES.PORT_CD          /* IN : Item value                                                                                                                                                                                        */
   ,:MFST_FRAMES.MFST_TYPE        /* IN : Item value                                                                                                                                                                                        */
  ,:MFST_FRAMES.SHPG_AGNT_NBR );  /* IN : Item value                                                                                                                                                                                        */
  Des$Form_errors.PUSH('لا يمكن ادراج اكثر من سجل لنفس وكيل الشحن', 'E', 'OFG', 0);
  Des$Form_errors.RAISE_FAILURE;
  ELSE
	IF :MFST_FRAMES.SHPG_AGNT_NBR IS NULL THEN
	      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(78, '<p1> must be entered', 'الوكيل' ), 'E', 'OFG', 78);
      	Des$Form_errors.RAISE_FAILURE;
	END IF;
  END IF;
EXCEPTION
  WHEN NO_DATA_FOUND THEN NULL;
  WHEN OTHERS THEN
    CGTE$OTHER_EXCEPTIONS;
END;
```

#### MFST_FRAMES.SHPG_AGNT_NBR · KEY-NEXT-ITEM

- Level: Item · Owner: `MFST_FRAMES.SHPG_AGNT_NBR` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 11 total / 11 active (non-blank, non-comment)
- Built-ins: NEXT_ITEM, RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: SEA_SHPMT.CHK_AGNT_IS_ACTV, STR.DISPALERT

```plsql
DECLARE
ERROR_MSG VARCHAR2(1000);
EDI_ERR_CD VARCHAR2(100);
BEGIN
IF SEA_SHPMT.CHK_AGNT_IS_ACTV(:MFST_FRAMES.SHPG_AGNT_NBR,ERROR_MSG,EDI_ERR_CD) > 0
	THEN NEXT_ITEM;
ELSE
 STR.DISPALERT(ERROR_MSG,'ERROR');
 RAISE FORM_TRIGGER_FAILURE;
	END IF;
END;
```

#### MFST_FRAMES.SHPG_AGNT_NBR2 · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `MFST_FRAMES.SHPG_AGNT_NBR2` · Execution hierarchy: default (Override) · Fire in query: true
- Lines: 6 total / 4 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGLY$WHEN_BUTTON_PRESSED */
/* Replicate default menu functionality */
BEGIN
  go_item('MFST_FRAMES.SHPG_AGNT_NBR');
  do_key('List_values');
END;
```

#### MFST_FRAMES.AGNT_ARBC_NAME · KEY-LISTVAL

- Level: Item · Owner: `MFST_FRAMES.AGNT_ARBC_NAME` · Execution hierarchy: default (Override)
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

#### MFST_FRAMES.AGNT_TOT_BLS · KEY-LISTVAL

- Level: Item · Owner: `MFST_FRAMES.AGNT_TOT_BLS` · Execution hierarchy: default (Override)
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

#### MFST_FRAMES.AGNT_TOT_BLS · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `MFST_FRAMES.AGNT_TOT_BLS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 5 total / 3 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGCC$CHK_CONS_ON_VF_MODIFIED */
/* Validate item against appropriate check constraints */
BEGIN
NULL;
END;
```

#### MFST_FRAMES.EXCESS_BLS · KEY-LISTVAL

- Level: Item · Owner: `MFST_FRAMES.EXCESS_BLS` · Execution hierarchy: default (Override)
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

#### MFST_FRAMES.EXCESS_BLS · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `MFST_FRAMES.EXCESS_BLS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 5 total / 3 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGCC$CHK_CONS_ON_VF_MODIFIED */
/* Validate item against appropriate check constraints */
BEGIN
NULL;
END;
```

#### MFST_FRAMES.SHORTAGE_BLS · KEY-LISTVAL

- Level: Item · Owner: `MFST_FRAMES.SHORTAGE_BLS` · Execution hierarchy: default (Override)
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

#### MFST_FRAMES.SHORTAGE_BLS · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `MFST_FRAMES.SHORTAGE_BLS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 5 total / 3 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGCC$CHK_CONS_ON_VF_MODIFIED */
/* Validate item against appropriate check constraints */
BEGIN
NULL;
END;
```

#### MFST_FRAMES.ACTL_RGSTRD_BLS · KEY-LISTVAL

- Level: Item · Owner: `MFST_FRAMES.ACTL_RGSTRD_BLS` · Execution hierarchy: default (Override)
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

#### MFST_FRAMES.AGNT_TOT_CNTNRS · KEY-LISTVAL

- Level: Item · Owner: `MFST_FRAMES.AGNT_TOT_CNTNRS` · Execution hierarchy: default (Override)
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

#### MFST_FRAMES.AGNT_TOT_CNTNRS · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `MFST_FRAMES.AGNT_TOT_CNTNRS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 3 total / 3 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): CHK_FRAME_CNTNRS
- Library / DB package calls: –

```plsql
BEGIN
	CHK_FRAME_CNTNRS;
END;
```

#### MFST_FRAMES.ACTL_RGSTRD_CNTNRS · KEY-LISTVAL

- Level: Item · Owner: `MFST_FRAMES.ACTL_RGSTRD_CNTNRS` · Execution hierarchy: default (Override)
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

#### MFST_FRAMES.AGNT_TOT_LDPRMTS · KEY-LISTVAL

- Level: Item · Owner: `MFST_FRAMES.AGNT_TOT_LDPRMTS` · Execution hierarchy: default (Override)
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

#### MFST_FRAMES.AGNT_TOT_LDPRMTS · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `MFST_FRAMES.AGNT_TOT_LDPRMTS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 14 total / 12 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: DES$FORM_ERRORS.PUSH

```plsql
/* CGCC$CHK_CONS_ON_VF */
/* Validate item against appropriate check constraints */
BEGIN
  IF (
    :MFST_FRAMES.MFST_TYPE IN ( 5, 6 , 7,8) OR
    (:MFST_FRAMES.MFST_TYPE in (1,4) and (:MFST_FRAMES.EXCESS_BLS + :MFST_FRAMES.AGNT_TOT_BLS + :MFST_FRAMES.SHORTAGE_BLS > 0) ) OR
    (:MFST_FRAMES.MFST_TYPE = 2 and (:MFST_FRAMES.EXCESS_BLS + :MFST_FRAMES.AGNT_TOT_BLS + :MFST_FRAMES.SHORTAGE_BLS+ :MFST_FRAMES.AGNT_TOT_LDPRMTS > 0) OR
    (:MFST_FRAMES.MFST_TYPE = 3 and (:MFST_FRAMES.EXCESS_BLS + :MFST_FRAMES.AGNT_TOT_BLS + :MFST_FRAMES.SHORTAGE_BLS > 0)))
  ) THEN
    NULL;
  ELSE
    Des$Form_errors.PUSH('يجب أن يكون مجموع البوالص أكبر من الصفر', 'W', 'OFG', 0);
  END IF;
END;
```

#### MFST_FRAMES.PORT_CD · KEY-LISTVAL

- Level: Item · Owner: `MFST_FRAMES.PORT_CD` · Execution hierarchy: default (Override)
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

#### MFST_FRAMES.MFST_NBR · KEY-LISTVAL

- Level: Item · Owner: `MFST_FRAMES.MFST_NBR` · Execution hierarchy: default (Override)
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

#### VSSL_PSNGR_STATS.CTRY_CD · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `VSSL_PSNGR_STATS.CTRY_CD` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 30 total / 28 active (non-blank, non-comment)
- Built-ins: NAME_IN, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CGFK$CHK_VSSL_PSNGR_STATS_V2
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE, STR.DISPARBMSG

```plsql
DECLARE
 RET NUMBER;
BEGIN
 SELECT CRTY_ARBC_NAME
 INTO :VSSL_PSNGR_STATS.CRTY_ARBC_NAME
 FROM COUNTRIES
 WHERE CTRY_CD  = :VSSL_PSNGR_STATS.CTRY_CD
 AND CTRY_STATUS = 1;
EXCEPTION
 WHEN NO_DATA_FOUND THEN
  STR.DISPARBMSG(1,80,'ERROR');
  RAISE FORM_TRIGGER_FAILURE;
END;
/* CGFK$VALDIDATE_FK_OVF */
/* Check that foreign key value exists in referenced table */
BEGIN
  IF (name_in('VSSL_PSNGR_STATS.CTRY_CD') IS NOT NULL) THEN
    BEGIN
      CGFK$CHK_VSSL_PSNGR_STATS_V2(
        :VSSL_PSNGR_STATS.CRTY_ARBC_NAME    /* MOD: Value in Item :VSSL_PSNGR_STATS.CRTY_ARBC_NAME.                                                                                                                                           */
       ,:VSSL_PSNGR_STATS.CTRY_CD       );  /* IN : Value in Item :VSSL_PSNGR_STATS.CTRY_CD.                                                                                                                                                  */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(13, 'This <p1> does not exist', 'الجنسية' ), 'E', 'OFG', 13);
        Des$Form_errors.RAISE_FAILURE;
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
END;
```

#### VSSL_PSNGR_STATS.CTRY_CD · KEY-LISTVAL

- Level: Item · Owner: `VSSL_PSNGR_STATS.CTRY_CD` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 32 total / 32 active (non-blank, non-comment)
- Built-ins: ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, GET_BLOCK_PROPERTY, GET_PARAMETER_LIST, ID_NULL, RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: STR.DISPALERT

```plsql
DECLARE
 RET NUMBER;
 PL_ID PARAMLIST;
BEGIN
 IF GET_BLOCK_PROPERTY('VSSL_PSNGR_STATS',UPDATE_ALLOWED) = 'FALSE' THEN
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
 PL_ID := GET_PARAMETER_LIST('CTR_LOV');
 IF ID_NULL(PL_ID) THEN
  PL_ID := CREATE_PARAMETER_LIST('CTR_LOV');
  IF ID_NULL(PL_ID) THEN
   RET := STR.DISPALERT('Error creating parameter list CTR_LOV','SYSTEM_ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  ADD_PARAMETER(PL_ID,'WINDOW_TITLE',TEXT_PARAMETER,'قائمة البــلدان');
  ADD_PARAMETER(PL_ID,'WINDOW_WIDTH',TEXT_PARAMETER, 6);
  ADD_PARAMETER(PL_ID,'WINDOW_X_POS',TEXT_PARAMETER, 1.5);
  ADD_PARAMETER(PL_ID,'WINDOW_Y_POS',TEXT_PARAMETER, .8);
  IF :SYSTEM.MODE <> 'ENTER_QUERY' THEN
   ADD_PARAMETER(PL_ID,'STATUS',TEXT_PARAMETER,1);
  END IF;
  CALL_FORM('LOV_CTR.FMX',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID);
  IF :GLOBAL.CTRY_CD IS NOT NULL THEN
   :VSSL_PSNGR_STATS.CTRY_CD := :GLOBAL.CTRY_CD;
   :VSSL_PSNGR_STATS.CRTY_ARBC_NAME := :GLOBAL.CRTY_ARBC_NAME;
  END IF;
  DESTROY_PARAMETER_LIST(PL_ID);
 ELSE
  RET := STR.DISPALERT('Parameter list '||'CTRY_LOV'||' already EXISTS!','INFORMATION');
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
END;
```

#### VSSL_PSNGR_STATS.CTRY_CD2 · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `VSSL_PSNGR_STATS.CTRY_CD2` · Execution hierarchy: default (Override) · Fire in query: true
- Lines: 6 total / 4 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGLY$WHEN_BUTTON_PRESSED */
/* Replicate default menu functionality */
BEGIN
  go_item('VSSL_PSNGR_STATS.CTRY_CD');
  do_key('List_values');
END;
```

#### VSSL_PSNGR_STATS.CRTY_ARBC_NAME · KEY-LISTVAL

- Level: Item · Owner: `VSSL_PSNGR_STATS.CRTY_ARBC_NAME` · Execution hierarchy: default (Override)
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

#### MFST_ROUTES.PORT_CD · KEY-LISTVAL

- Level: Item · Owner: `MFST_ROUTES.PORT_CD` · Execution hierarchy: default (Override)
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

#### MFST_ROUTES.MFST_NBR · KEY-LISTVAL

- Level: Item · Owner: `MFST_ROUTES.MFST_NBR` · Execution hierarchy: default (Override)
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

#### MFST_ROUTES.ORDER_SEQ · KEY-LISTVAL

- Level: Item · Owner: `MFST_ROUTES.ORDER_SEQ` · Execution hierarchy: default (Override)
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

#### MFST_ROUTES.CTRY_CD · KEY-LISTVAL

- Level: Item · Owner: `MFST_ROUTES.CTRY_CD` · Execution hierarchy: default (Override)
- Lines: 49 total / 44 active (non-blank, non-comment)
- Built-ins: GET_BLOCK_PROPERTY, GET_ITEM_PROPERTY, GET_RECORD_PROPERTY, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CALL_CTRY_LOV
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

DECLARE
 V_STATUS NUMBER := NULL;
BEGIN
	IF (:SYSTEM.MODE <> 'ENTER_QUERY') THEN
      	V_STATUS := 1;
   	END IF;
	CALL_CTRY_LOV(V_STATUS);

	IF  :GLOBAL.CTRY_CD IS NOT NULL THEN
	    :MFST_ROUTES.CTRY_CD :=:GLOBAL.CTRY_CD ;
	    :MFST_ROUTES.CRTY_ARBC_NAME  :=:GLOBAL.CRTY_ARBC_NAME ;
	END IF;

END;
```

#### MFST_ROUTES.CTRY_CD · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `MFST_ROUTES.CTRY_CD` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 49 total / 42 active (non-blank, non-comment)
- Built-ins: NAME_IN, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CGFK$CHK_MFST_ROUTES_MR_FP_FK, CGSF$CLRLU_MFST_ROUTES_MR_FP_F
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.PUSH

```plsql
BEGIN
IF :MFST_ROUTES.CTRY_CD IS NULL AND :FRGN_PORT_CD IS NOT NULL
THEN RAISE form_trigger_failure;
END IF;

IF :MFST_ROUTES.CTRY_CD IS NOT NULL
THEN
	SELECT CRTY_ARBC_NAME INTO :MFST_ROUTES.CRTY_ARBC_NAME FROM COUNTRIES WHERE CTRY_CD=:MFST_ROUTES.CTRY_CD AND CTRY_STATUS = 1;
END IF;

EXCEPTION
	WHEN NO_DATA_FOUND THEN RAISE form_trigger_failure;
END;
/* CGFK$WVI_CLR_DEPS_OVF */
/* Clear dependent items, if this item is null. */
BEGIN
  IF (name_in('MFST_ROUTES.CTRY_CD') IS NULL AND name_in('MFST_ROUTES.FRGN_PORT_CD') IS NULL AND name_in('MFST_ROUTES.PORT_TYPE_CD') IS NULL) THEN
    IF (:SYSTEM.RECORD_STATUS = 'NEW') THEN
      RETURN;
    END IF;
    BEGIN
      CGSF$CLRLU_MFST_ROUTES_MR_FP_F;
    EXCEPTION
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
END;

/* CGFK$VALDIDATE_FK_OVF */
/* Check that foreign key value exists in referenced table */
BEGIN
  IF (name_in('MFST_ROUTES.CTRY_CD') IS NOT NULL AND name_in('MFST_ROUTES.FRGN_PORT_CD') IS NOT NULL AND name_in('MFST_ROUTES.PORT_TYPE_CD') IS NOT NULL) THEN
    BEGIN
      CGFK$CHK_MFST_ROUTES_MR_FP_FK(
        :MFST_ROUTES.CRTY_ARBC_NAME        /* MOD: Value in Item :MFST_ROUTES.CRTY_ARBC_NAME.                                                                                                                                                 */
       ,:MFST_ROUTES.L_CTRY_CTRY_STATUS    /* MOD: Value in Item :MFST_ROUTES.L_CTRY_CTRY_STATUS.                                                                                                                                             */
       ,:MFST_ROUTES.FP_PORT_ENG_NAME      /* MOD: Value in Item :MFST_ROUTES.FP_PORT_ENG_NAME.                                                                                                                                               */
       ,:MFST_ROUTES.PORT_TYPE_CD          /* IN : Value in Item :MFST_ROUTES.PORT_TYPE_CD.                                                                                                                                                   */
       ,:MFST_ROUTES.CTRY_CD               /* IN : Value in Item :MFST_ROUTES.CTRY_CD.                                                                                                                                                        */
       ,:MFST_ROUTES.FRGN_PORT_CD      );  /* IN : Value in Item :MFST_ROUTES.FRGN_PORT_CD.                                                                                                                                                   */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('رمز الجمرك غير صحيح..استخدم القائمة للاستعلام', 'W', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
END;
```

#### MFST_ROUTES.CTRY_CD2 · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `MFST_ROUTES.CTRY_CD2` · Execution hierarchy: default (Override) · Fire in query: true
- Lines: 6 total / 4 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGLY$WHEN_BUTTON_PRESSED */
/* Replicate default menu functionality */
BEGIN
  go_item('MFST_ROUTES.CTRY_CD');
  do_key('List_values');
END;
```

#### MFST_ROUTES.FRGN_PORT_CD · KEY-LISTVAL

- Level: Item · Owner: `MFST_ROUTES.FRGN_PORT_CD` · Execution hierarchy: default (Override)
- Lines: 52 total / 48 active (non-blank, non-comment)
- Built-ins: GET_BLOCK_PROPERTY, GET_ITEM_PROPERTY, GET_RECORD_PROPERTY, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CALL_FRGN_PORTS_LOV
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

DECLARE
 V_STATUS NUMBER := NULL;
BEGIN
	IF :SYSTEM.MODE <> 'ENTER_QUERY' THEN
        V_STATUS := 1;
	END IF;

	CALL_FRGN_PORTS_LOV(:MFST_ROUTES.CTRY_CD,V_STATUS);
	IF  :GLOBAL.FPORT_CD IS NOT NULL
	THEN
    		:MFST_ROUTES.FRGN_PORT_CD :=  :GLOBAL.FPORT_CD ;
    		:MFST_ROUTES.FP_PORT_ENG_NAME := :GLOBAL.FPORT_ENG_NAME;
		IF :MFST_ROUTES.CTRY_CD IS NULL
		THEN :MFST_ROUTES.CTRY_CD := :GLOBAL.CTRY_CD;
		END IF;
   	END IF;

END;
```

#### MFST_ROUTES.FRGN_PORT_CD · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `MFST_ROUTES.FRGN_PORT_CD` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 48 total / 43 active (non-blank, non-comment)
- Built-ins: NAME_IN, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CGFK$CHK_MFST_ROUTES_MR_FP_FK, CGSF$CLRLU_MFST_ROUTES_MR_FP_F
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.PUSH

```plsql
BEGIN
IF :MFST_ROUTES.CTRY_CD IS NOT NULL AND :FRGN_PORT_CD IS NULL
THEN RAISE form_trigger_failure;
END IF;
SELECT PORT_ENG_NAME INTO :MFST_ROUTES.FP_PORT_ENG_NAME
FROM FORIEGN_PORTS
WHERE CTRY_CD = :MFST_ROUTES.CTRY_CD AND PORT_CD = :MFST_ROUTES.FRGN_PORT_CD
AND PORT_TYPE_CD = 1 AND PORT_STATUS = 1;
EXCEPTION
 WHEN NO_DATA_FOUND THEN
  RAISE FORM_TRIGGER_FAILURE;
END;
/* CGFK$WVI_CLR_DEPS_OVF */
/* Clear dependent items, if this item is null. */
BEGIN
  IF (name_in('MFST_ROUTES.CTRY_CD') IS NULL AND name_in('MFST_ROUTES.FRGN_PORT_CD') IS NULL AND name_in('MFST_ROUTES.PORT_TYPE_CD') IS NULL) THEN
    IF (:SYSTEM.RECORD_STATUS = 'NEW') THEN
      RETURN;
    END IF;
    BEGIN
      CGSF$CLRLU_MFST_ROUTES_MR_FP_F;
    EXCEPTION
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
END;

/* CGFK$VALDIDATE_FK_OVF */
/* Check that foreign key value exists in referenced table */
BEGIN
  IF (name_in('MFST_ROUTES.CTRY_CD') IS NOT NULL AND name_in('MFST_ROUTES.FRGN_PORT_CD') IS NOT NULL AND name_in('MFST_ROUTES.PORT_TYPE_CD') IS NOT NULL) THEN
    BEGIN
      CGFK$CHK_MFST_ROUTES_MR_FP_FK(
        :MFST_ROUTES.CRTY_ARBC_NAME        /* MOD: Value in Item :MFST_ROUTES.CRTY_ARBC_NAME.                                                                                                                                                 */
       ,:MFST_ROUTES.L_CTRY_CTRY_STATUS    /* MOD: Value in Item :MFST_ROUTES.L_CTRY_CTRY_STATUS.                                                                                                                                             */
       ,:MFST_ROUTES.FP_PORT_ENG_NAME      /* MOD: Value in Item :MFST_ROUTES.FP_PORT_ENG_NAME.                                                                                                                                               */
       ,:MFST_ROUTES.PORT_TYPE_CD          /* IN : Value in Item :MFST_ROUTES.PORT_TYPE_CD.                                                                                                                                                   */
       ,:MFST_ROUTES.CTRY_CD               /* IN : Value in Item :MFST_ROUTES.CTRY_CD.                                                                                                                                                        */
       ,:MFST_ROUTES.FRGN_PORT_CD      );  /* IN : Value in Item :MFST_ROUTES.FRGN_PORT_CD.                                                                                                                                                   */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('رمز الجمرك غير صحيح..استخدم القائمة للاستعلام', 'W', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
END;
```

#### MFST_ROUTES.FP_LOV_BUT · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `MFST_ROUTES.FP_LOV_BUT` · Execution hierarchy: default (Override)
- Lines: 24 total / 7 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
NULL;

DECLARE
 V_STATUS NUMBER := NULL;
BEGIN
/*
	IF :SYSTEM.MODE <> 'ENTER_QUERY' THEN
        V_STATUS := 1;
	END IF;

	CALL_FRGN_PORTS_LOV(:MFST_ROUTES.CTRY_CD,V_STATUS);
	IF  :GLOBAL.FPORT_CD IS NOT NULL
	THEN
    		:MFST_ROUTES.FRGN_PORT_CD :=  :GLOBAL.FPORT_CD ;
    		:MFST_ROUTES.FP_PORT_ENG_NAME := :GLOBAL.FPORT_ENG_NAME;
   	END IF;

*/

  go_item('MFST_ROUTES.FRGN_PORT_CD');
  do_key('List_values');

END;
```

#### MFST_ROUTES.FP_PORT_ENG_NAME · KEY-LISTVAL

- Level: Item · Owner: `MFST_ROUTES.FP_PORT_ENG_NAME` · Execution hierarchy: default (Override)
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

#### MFST_ROUTES.PORT_TYPE_CD · KEY-LISTVAL

- Level: Item · Owner: `MFST_ROUTES.PORT_TYPE_CD` · Execution hierarchy: default (Override)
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

#### MFST_ROUTES.PORT_TYPE_CD · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `MFST_ROUTES.PORT_TYPE_CD` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 15 total / 13 active (non-blank, non-comment)
- Built-ins: NAME_IN
- Program units (form): CGSF$CLRLU_MFST_ROUTES_MR_FP_F
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS

```plsql
/* CGFK$WVI_CLR_DEPS_OVF */
/* Clear dependent items, if this item is null. */
BEGIN
  IF (name_in('MFST_ROUTES.CTRY_CD') IS NULL AND name_in('MFST_ROUTES.FRGN_PORT_CD') IS NULL AND name_in('MFST_ROUTES.PORT_TYPE_CD') IS NULL) THEN
    IF (:SYSTEM.RECORD_STATUS = 'NEW') THEN
      RETURN;
    END IF;
    BEGIN
      CGSF$CLRLU_MFST_ROUTES_MR_FP_F;
    EXCEPTION
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
END;
```

#### MFST_ROUTES.PORT_TYPE_CD2 · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `MFST_ROUTES.PORT_TYPE_CD2` · Execution hierarchy: default (Override) · Fire in query: true
- Lines: 6 total / 4 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGLY$WHEN_BUTTON_PRESSED */
/* Replicate default menu functionality */
BEGIN
  go_item('MFST_ROUTES.PORT_TYPE_CD');
  do_key('List_values');
END;
```

#### MFST_ROUTES.FRGN_PORT_RMRKS · KEY-LISTVAL

- Level: Item · Owner: `MFST_ROUTES.FRGN_PORT_RMRKS` · Execution hierarchy: default (Override)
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

#### MFST_PCS.PORT_CNTRCTR_CD · KEY-LISTVAL

- Level: Item · Owner: `MFST_PCS.PORT_CNTRCTR_CD` · Execution hierarchy: default (Override)
- Lines: 64 total / 56 active (non-blank, non-comment)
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
 PL_ID PARAMLIST;
BEGIN
 PL_ID := GET_PARAMETER_LIST('LOV_PORT_CONTRACTORS');
 IF ID_NULL(PL_ID) THEN
  PL_ID := CREATE_PARAMETER_LIST('LOV_PORT_CONTRACTORS');
  IF ID_NULL(PL_ID) THEN
   STR.DISPALERT('Error creating parameter list LOV_PORT_CONTRACTORS','SYSTEM_ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;

  ADD_PARAMETER(PL_ID,'WINDOW_TITLE ', TEXT_PARAMETER,'قائمة متعهد التفريغ');
  ADD_PARAMETER(PL_ID,'WINDOW_WIDTH ', TEXT_PARAMETER,7.5);
  ADD_PARAMETER(PL_ID,'P_CURR_PORT_CD', TEXT_PARAMETER,:MFST_PCS.PORT_CD);


  CALL_FORM('LOV_PORT_CONTRACTORS.FMX',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID);

  IF :GLOBAL.PORT_CNTRCTR_CD IS NOT NULL THEN
   :MFST_PCS.PORT_CNTRCTR_CD := :GLOBAL.PORT_CNTRCTR_CD;
   :MFST_PCS.L_PC_PORT_CNTRCTR_ANAME := :GLOBAL.PORT_CNTRCTR_ANAME;

  END IF;
  DESTROY_PARAMETER_LIST(PL_ID);
 ELSE
  STR.DISPALERT('Parameter list '||'LOV_PORT_CONTRACTORS'||' already EXISTS!','INFORMATION');
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
END;
```

#### MFST_PCS.PORT_CNTRCTR_CD · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `MFST_PCS.PORT_CNTRCTR_CD` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 58 total / 51 active (non-blank, non-comment)
- Built-ins: NAME_IN, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CGFK$CHK_MFST_PCS_MPC_PC_FK, CGUV$CHK_MPC_PK
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE, STR.DISPARBMSG

```plsql
DECLARE
	V_TST NUMBER;
BEGIN

		SELECT 1 INTO V_TST
		FROM PORT_CONTRACTORS
		WHERE  PORT_CNTRCTR_CD = :MFST_PCS.PORT_CNTRCTR_CD
		AND   PORT_CONTRACTORS.PORT_CNTRCTR_STATUS = 1
		AND    EXISTS (	SELECT 1
                    		FROM   PORT_CNTRCTR_DSCHRG_AREAS PCDA
                    		WHERE  PCDA.PORT_CNTRCTR_CD   = :MFST_PCS.PORT_CNTRCTR_CD
                    		AND    (PCDA.PORT_CD 		= :PARAMETER.P_CURR_PORT_CD )
					)
		;
EXCEPTION WHEN NO_DATA_FOUND THEN
    STR.DISPARBMSG(1,120,'ERROR');
    RAISE FORM_TRIGGER_FAILURE;

END;
/* CGFK$VALDIDATE_FK_OVF */
/* Check that foreign key value exists in referenced table */
BEGIN
  IF (name_in('MFST_PCS.PORT_CNTRCTR_CD') IS NOT NULL) THEN
    BEGIN
      CGFK$CHK_MFST_PCS_MPC_PC_FK(
        :MFST_PCS.L_PC_PORT_CNTRCTR_ANAME    /* MOD: Value in Item :MFST_PCS.L_PC_PORT_CNTRCTR_ANAME.                                                                                                                                         */
       ,:MFST_PCS.PORT_CNTRCTR_CD        );  /* IN : Value in Item :MFST_PCS.PORT_CNTRCTR_CD.                                                                                                                                                 */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(13, 'This <p1> does not exist', 'رمز  المتعهد' ), 'E', 'OFG', 13);
        Des$Form_errors.RAISE_FAILURE;
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
END;

/* CGUV$CHK_KEYS_ON_VAL_FLD */
/* Check item value against unique or primary key */
BEGIN
  IF (name_in('MFST_PCS.PORT_CNTRCTR_CD') IS NOT NULL OR name_in('MFST_PCS.PORT_CD') IS NOT NULL OR name_in('MFST_PCS.MFST_NBR') IS NOT NULL OR name_in('MFST_PCS.MFST_DT') IS NOT NULL OR name_in('MFST_PCS.MFST_TYPE') IS NOT NULL) THEN
  CGUV$CHK_MPC_PK(
    :MFST_PCS.MFST_TYPE          /* IN : Item value                                                                                                                                                                                         */
   ,:MFST_PCS.MFST_DT            /* IN : Item value                                                                                                                                                                                         */
   ,:MFST_PCS.MFST_NBR           /* IN : Item value                                                                                                                                                                                         */
   ,:MFST_PCS.PORT_CD            /* IN : Item value                                                                                                                                                                                         */
   ,:MFST_PCS.PORT_CNTRCTR_CD);  /* IN : Item value                                                                                                                                                                                         */
  Des$Form_errors.PUSH('خطأ في بيانات شركة التفريغ', 'E', 'OFG', 0);
  Des$Form_errors.RAISE_FAILURE;
  ELSE
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(78, '<p1> must be entered', 'رمز  المتعهد' ), 'E', 'OFG', 78);
      Des$Form_errors.RAISE_FAILURE;
  END IF;
EXCEPTION
  WHEN NO_DATA_FOUND THEN NULL;
  WHEN OTHERS THEN
    CGTE$OTHER_EXCEPTIONS;
END;
```

#### MFST_PCS.PORT_CNTRCTR_CD2 · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `MFST_PCS.PORT_CNTRCTR_CD2` · Execution hierarchy: default (Override) · Fire in query: true
- Lines: 6 total / 4 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGLY$WHEN_BUTTON_PRESSED */
/* Replicate default menu functionality */
BEGIN
  go_item('MFST_PCS.PORT_CNTRCTR_CD');
  do_key('List_values');
END;
```

#### MFST_PCS.PC_RMRKS · KEY-LISTVAL

- Level: Item · Owner: `MFST_PCS.PC_RMRKS` · Execution hierarchy: default (Override)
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

## 7. LOVs & Record Groups

| LOV | Title | Record group | Return items (column → item) | Attached to items | Validate from list | Auto-display |
|---|---|---|---|---|---|---|
| CGDV$MFST_ROUTES_PORT_TYPE_CD | Valid values for رمز نوع ميناء المسار | CGDV$PORT_TYPE_CD | RV_LOW_VALUE → MFST_ROUTES.PORT_TYPE_CD | MFST_ROUTES.PORT_TYPE_CD | not in XML (item property `ValidateFromList` absent → default/OLB) | default/OLB |
| CGFK$MFST_PCS_PORT_CNTRCTR_CD | Valid values for رمز  المتعهد | CGFK$MFST_PCS_PORT_CNTRCTR_CD | PORT_CNTRCTR_CD → MFST_PCS.PORT_CNTRCTR_CD; L_PC_PORT_CNTRCTR_ANAME → MFST_PCS.L_PC_PORT_CNTRCTR_ANAME | MFST_PCS.PORT_CNTRCTR_CD | not in XML (item property `ValidateFromList` absent → default/OLB) | default/OLB |
| CGFK$MFST_ROUTES_CTRY_CD | Valid values for الدولة | CGFK$MFST_ROUTES_CTRY_CD | L_CTRY_CTRY_STATUS → MFST_ROUTES.L_CTRY_CTRY_STATUS; CTRY_CD → MFST_ROUTES.CTRY_CD; CRTY_ARBC_NAME → MFST_ROUTES.CRTY_ARBC_NAME | MFST_ROUTES.CTRY_CD | not in XML (item property `ValidateFromList` absent → default/OLB) | default/OLB |
| CGFK$VSSL_PSNGR_STATS_CTRY_CD | Valid values for الجنسية | CGFK$VSSL_PSNGR_STATS_CTRY_CD | CTRY_CD → VSSL_PSNGR_STATS.CTRY_CD; CRTY_ARBC_NAME → VSSL_PSNGR_STATS.CRTY_ARBC_NAME | VSSL_PSNGR_STATS.CTRY_CD | not in XML (item property `ValidateFromList` absent → default/OLB) | default/OLB |
| CGFK$MFST_FRAMES_SHPG_AGNT_NBR | Valid values for الوكيل | CGFK$MFST_FRAMES_SHPG_AGNT_NBR | SHPG_AGNT_NBR → MFST_FRAMES.SHPG_AGNT_NBR; AGNT_ARBC_NAME → MFST_FRAMES.AGNT_ARBC_NAME | MFST_FRAMES.SHPG_AGNT_NBR | not in XML (item property `ValidateFromList` absent → default/OLB) | default/OLB |
| CGFK$VSSL_MFSTS_TRNFR_SRCE_POR | Valid values for وارد من جمرك | CGFK$VSSL_MFSTS_TRNFR_SRCE_POR | TRNFR_SRCE_PORT_CD → VSSL_MFSTS.TRNFR_SRCE_PORT_CD; TRNFR_PORT_NAME → VSSL_MFSTS.TRNFR_PORT_NAME | VSSL_MFSTS.TRNFR_SRCE_PORT_CD | not in XML (item property `ValidateFromList` absent → default/OLB) | default/OLB |
| CGFK$VSSL_MFSTS_SHPG_AGNT_NBR | Valid values for الوكيل الملاحي | CGFK$VSSL_MFSTS_SHPG_AGNT_NBR | AUTHRZD_PERSON_NAME → (not returned); AGNT_WORK_TYPE_CD → (not returned); AGNT_STATUS_CD → (not returned); SHPG_AGNT_NBR → VSSL_MFSTS.SHPG_AGNT_NBR; AGNT_ARBC_NAME → VSSL_MFSTS.AGNT_ARBC_NAME | VSSL_MFSTS.SHPG_AGNT_NBR | not in XML (item property `ValidateFromList` absent → default/OLB) | default/OLB |
| CGFK$VSSL_MFSTS_PORT_CD | Valid values for جمرك التسجيل | CGFK$VSSL_MFSTS_PORT_CD | PORT_CD → VSSL_MFSTS.PORT_CD; SHIP_TYPE_CD → (not returned); SHP_VSSL_STD_NAME → VSSL_MFSTS.SHP_VSSL_STD_NAME | VSSL_MFSTS.PORT_CD | not in XML (item property `ValidateFromList` absent → default/OLB) | default/OLB |
| CGDV$MFST_FRAMES_EDI_STA_CD | Valid values for | CGDV$EDI_STAUS_CODES | RV_LOW_VALUE → MFST_FRAMES.EDI_STA_CD | MFST_FRAMES.EDI_STA_CD | not in XML (item property `ValidateFromList` absent → default/OLB) | default/OLB |

### 7.1 Record groups

#### CGDV$PORT_TYPE_CD
- Type: Query · Attached to LOV: yes · Comment: CGDV.D.PORT_TYPE_CD.L
- Columns: RV_LOW_VALUE (1)

```sql
SELECT  substr(RV_LOW_VALUE,1,1)  RV_LOW_VALUE
FROM    CG_REF_CODES
WHERE   RV_DOMAIN = 'PORT_TYPE_CD'
ORDER BY  RV_LOW_VALUE
```


#### CGLT$CVS_DATA
- Type: Static · Attached to LOV: NO
- Columns: NAME (50), MASTER_TAB (50), PAGE (50), WINDOW (50), STACK_CANVAS (2000), BLOCKS (2000), NAV_ITEM (100), EXTRA_TEXT (500)
- Static values: {"Index": "1", "Value": "CG$M_TAB_1_PAGE_1"}; {"Index": "2", "Value": "CG$M_TAB_1_PAGE_2"}; {"Index": "3", "Value": "CG$M_TAB_1_PAGE_3"}; {"Index": "4", "Value": "CG$M_TAB_1_PAGE_4"}; {"Index": "1", "Value": "CG$M_TAB_1"}; {"Index": "2", "Value": "CG$M_TAB_1"}; {"Index": "3", "Value": "CG$M_TAB_1"}; {"Index": "4", "Value": "CG$M_TAB_1"}; {"Index": "1", "Value": "CG$PAGE_1"}; {"Index": "2", "Value": "CG$PAGE_1"}; {"Index": "3", "Value": "CG$PAGE_1"}; {"Index": "4", "Value": "CG$PAGE_1"}; {"Index": "1", "Value": "CGSO$WINDOW_1"}; {"Index": "2", "Value": "CGSO$WINDOW_1"}; {"Index": "3", "Value": "CGSO$WINDOW_1"}; {"Index": "4", "Value": "CGSO$WINDOW_1"}; {"Index": "1", "Value": ""}; {"Index": "2", "Value": ""}; {"Index": "3", "Value": ""}; {"Index": "4", "Value": ""}; {"Index": "1", "Value": "MFST_FRAMES"}; {"Index": "2", "Value": "VSSL_PSNGR_STATS"}; {"Index": "3", "Value": "MFST_ROUTES"}; {"Index": "4", "Value": "MFST_PCS"}; {"Index": "1", "Value": "MFST_FRAMES.SHPG_AGNT_NBR"}; {"Index": "2", "Value": "VSSL_PSNGR_STATS.CTRY_CD"}; {"Index": "3", "Value": "MFST_ROUTES.ORDER_SEQ"}; {"Index": "4", "Value": "MFST_PCS.PORT_CNTRCTR_CD"}; {"Index": "1", "Value": ""}; {"Index": "2", "Value": ""}; {"Index": "3", "Value": ""}; {"Index": "4", "Value": ""}


#### CGFK$MFST_PCS_PORT_CNTRCTR_CD
- Type: Query · Attached to LOV: yes
- Columns: PORT_CNTRCTR_CD (3), L_PC_PORT_CNTRCTR_ANAME (50)

```sql
SELECT L_PC.PORT_CNTRCTR_CD  PORT_CNTRCTR_CD  /* CG$FK */
      ,L_PC.PORT_CNTRCTR_ANAME  L_PC_PORT_CNTRCTR_ANAME
FROM   PORT_CONTRACTORS L_PC
```


#### CGFK$MFST_ROUTES_CTRY_CD
- Type: Query · Attached to LOV: yes
- Columns: L_CTRY_CTRY_STATUS Number(1), CTRY_CD Number(3), CRTY_ARBC_NAME (20)

```sql
SELECT L_CTRY.CTRY_STATUS  L_CTRY_CTRY_STATUS  /* CG$FK */
      ,FP.CTRY_CD  CTRY_CD
      ,L_CTRY.CRTY_ARBC_NAME  CRTY_ARBC_NAME
      ,FP.PORT_CD  FRGN_PORT_CD
      ,FP.PORT_ARBC_NAME  PORT_ARBC_NAME
      ,FP.PORT_ENG_NAME  FP_PORT_ENG_NAME
      ,FP.PORT_STATUS  PORT_STATUS
      ,FP.PORT_TYPE_CD  PORT_TYPE_CD
FROM   FORIEGN_PORTS FP
      ,COUNTRIES L_CTRY
WHERE  L_CTRY.CTRY_CD = FP.CTRY_CD
```


#### CGFK$VSSL_PSNGR_STATS_CTRY_CD
- Type: Query · Attached to LOV: yes
- Columns: CTRY_CD Number(3), CRTY_ARBC_NAME (20)

```sql
SELECT L_CTRY.CTRY_CD  CTRY_CD  /* CG$FK */
      ,L_CTRY.CRTY_ARBC_NAME  CRTY_ARBC_NAME
FROM   COUNTRIES L_CTRY
```


#### CGFK$MFST_FRAMES_SHPG_AGNT_NBR
- Type: Query · Attached to LOV: yes
- Columns: SHPG_AGNT_NBR Number(4), AGNT_ARBC_NAME (50)

```sql
SELECT SHAG.SHPG_AGNT_NBR  SHPG_AGNT_NBR  /* CG$FK */
      ,SHAG.AGNT_ARBC_NAME  AGNT_ARBC_NAME
FROM   SHPG_AGNTS SHAG
```


#### CGFK$VSSL_MFSTS_TRNFR_SRCE_POR
- Type: Query · Attached to LOV: yes
- Columns: TRNFR_SRCE_PORT_CD Number(3), TRNFR_PORT_NAME (40)

```sql
SELECT L_SDP2.PORT_CD  TRNFR_SRCE_PORT_CD  /* CG$FK */
      ,L_SDP2.PORT_NAME  TRNFR_PORT_NAME
FROM   SD_PORTS L_SDP2
```


#### CGFK$VSSL_MFSTS_SHPG_AGNT_NBR
- Type: Query · Attached to LOV: yes
- Columns: AUTHRZD_PERSON_NAME (40), AGNT_WORK_TYPE_CD Number(1), AGNT_STATUS_CD Number(1), SHPG_AGNT_NBR Number(4), AGNT_ARBC_NAME (50)

```sql
SELECT SHAG.AUTHRZD_PERSON_NAME  AUTHRZD_PERSON_NAME  /* CG$FK */
      ,SHAG.AGNT_WORK_TYPE_CD  AGNT_WORK_TYPE_CD
      ,SHAG.AGNT_STATUS_CD  AGNT_STATUS_CD
      ,SHAG.SHPG_AGNT_NBR  SHPG_AGNT_NBR
      ,SHAG.AGNT_ARBC_NAME  AGNT_ARBC_NAME
FROM   SHPG_AGNTS SHAG
ORDER BY  SHAG.SHPG_AGNT_NBR ASC
```


#### CGFK$VSSL_MFSTS_PORT_CD
- Type: Query · Attached to LOV: yes
- Columns: PORT_CD Number(3), SHIP_TYPE_CD Number(1), SHP_VSSL_STD_NAME (100)

```sql
SELECT SHP.PORT_CD  PORT_CD  /* CG$FK */
      ,SHP.SHIP_TYPE_CD  SHIP_TYPE_CD
      ,SHP.VSSL_STD_NAME  SHP_VSSL_STD_NAME
      ,SHP.SHIP_CD  SHIP_CD
      ,SHP.VSSL_ARBC_NAME  VSSL_ARBC_NAME2
      ,SHP.VSSL_ENG_NAME  SHP_VSSL_ENG_NAME
      ,SHP.NTLY_CTRY_CD  SHP_NTLY_CTRY_CD
      ,L_CTRY.CRTY_ARBC_NAME  CRTY_ARBC_NAME
      ,SHP.SHIP_STATUS  SHP_SHIP_STATUS
      ,SHP.TANKER_OWNER_ARBC_NAME  SHP_TANKER_OWNER_ARBC_NAME
      ,SHP.TANKER_OWNER_ENG_NAME  SHP_TANKER_OWNER_ENG_NAME
FROM   SHIPS SHP
      ,COUNTRIES L_CTRY
WHERE  L_CTRY.CTRY_CD = SHP.NTLY_CTRY_CD
```


#### CGDV$EDI_STAUS_CODES
- Type: Query · Attached to LOV: yes · Comment: CGDV.D.EDI_STAUS_CODES.L
- Columns: RV_LOW_VALUE (2)

```sql
SELECT  substr(RV_LOW_VALUE,1,2)  RV_LOW_VALUE
FROM    CG_REF_CODES
WHERE   RV_DOMAIN = 'EDI_STAUS_CODES'
ORDER BY  RV_LOW_VALUE
```



## 8. Canvases & Windows

| Canvas | Type | Window | Size (W×H) | Viewport | Tab pages | Items shown | Subclassed from |
|---|---|---|---|---|---|---|---|
| LSIDE | Stacked | CGSO$WINDOW_1 | 5490×4854 | 5510×4865 | – | 50: FN1, FN50, FN2, FN49, FN3, FN48, FN4, FN47, FN5, FN46, FN6, FN45, FN7, FN44, FN8, FN43, FN9, FN42, FN10, FN41, FN11, FN40, FN12, FN39, FN13, FN38, FN14, FN37, FN15, FN36, FN16, FN17, FN34, FN35, FN18, FN33, FN19, FN32, FN20, FN31, FN21, FN30, FN22, FN29, FN23, FN28, FN24, FN27, FN25, FN26 | : |
| EDI_MSG | Stacked | CGSO$WINDOW_1 | 2833×688 | 2865×708 | – | 2: EDI_MSG_TXT, EDI_MSG_LOVE_BUT | : |
| TITLE | Horizontal Toolbar | CGSO$WINDOW_1 | 8344×427 | 8406×542 | – | 4: SCREEN_NAME, USER_NAME, SYSTEM_DATE, VERSION | : |
| TOOLBAR | Stacked | CGSO$WINDOW_1 | 8365×292 | 8385×292 | – | 16: DUMMY, SAVE, CLEAR_ALL, EXIT, EXIT1, ENTER, EXECUTE, REMOVE, LIST_VALUE, HELP, LAST_REC, RE_ENTER_QUERY, FIRST_REC, PAGE_UP, PAGE_DOWN, FUN_BUT | : |
| CG$PAGE_1 | Content (default) / OLB | CGSO$WINDOW_1 | 8300×5803 | 0×4800 | – | 13: PORT_CD, PORT_CD2, PORT_NAME, MFST_TYPE, MFST_NBR, MFST_LOV_BUT, MFST_YEAR, MFST_DT, MFST_G_DT, SHPG_AGNT_NBR, SHPG_AGNT_NBR2, AGNT_ARBC_NAME, MFST_STG_CD | cic_olb.olb:CGSO$CANVAS |
| CG$M_TAB_1 | Content (default) / OLB | default/OLB | 8383×2239 | 8383×2000 | CG$M_TAB_1_PAGE_1, CG$M_TAB_1_PAGE_2, CG$M_TAB_1_PAGE_3, CG$M_TAB_1_PAGE_4 | 27: SHPG_AGNT_NBR, SHPG_AGNT_NBR2, AGNT_ARBC_NAME, AGNT_TOT_BLS, EXCESS_BLS, SHORTAGE_BLS, ACTL_RGSTRD_BLS, AGNT_TOT_CNTNRS, ACTL_RGSTRD_CNTNRS, AGNT_TOT_LDPRMTS, CTRY_CD, CTRY_CD2, CRTY_ARBC_NAME, VISA_TYPE_CD, PSNGRS_COUNT, ORDER_SEQ, CTRY_CD, CTRY_CD2, CRTY_ARBC_NAME, FRGN_PORT_CD, FP_LOV_BUT, FP_PORT_ENG_NAME, FRGN_PORT_RMRKS, PORT_CNTRCTR_CD, PORT_CNTRCTR_CD2, L_PC_PORT_CNTRCTR_ANAME, PC_RMRKS | cic_olb.olb:CGSO$CANVAS_TAB |
| CG$TAB_1 | Content (default) / OLB | default/OLB | 7800×1867 | 7860×2228 | CG$TAB_PAGE_1, CG$TAB_PAGE_2, CG$TAB_PAGE_3 | 30: SHIP_CD, SHIPS_LOV_BUT, VSSL_ARBC_NAME2, SHP_VSSL_ENG_NAME, AGNT_MFST_NBR, AGNT_MFST_DT, CAPTAIN_ARBC_NAME, SHP_TANKER_OWNER_ARBC_NAME, SHP_TANKER_OWNER_ENG_NAME, CAPTAIN_ENG_NAME, TON_LABEL, TANKER_GROSS_WT, LABEL_G_TON, TANKER_NET_WT, SHP_NTLY_CTRY_CD, CRTY_ARBC_NAME, TRNFR_SRCE_PORT_CD, TRNFR_SRCE_PORT_CD2, TRNFR_PORT_NAME, ARRVL_DT, UNLD_DT, DPTR_DT, UNLD_TIME, VYG_NBR, TOT_PSNGRS, MFST_RMRKS, TRANSMISSION_LOC, EDI_ACCOUNT_ID, EDI_DOC_REF_NBR, EDI_STA_CD | cic_olb.olb:CGSO$CANVAS_TAB |

| Window | Modal | Title | Size | Subclassed from |
|---|---|---|---|---|
| CGSO$WINDOW_1 | default/OLB | بسم الله الرحمن الرحيم | default/OLB | cic_olb.olb:CGSO$WINDOW_1 |

Graphics objects on canvases (boilerplate, from XML):

| Canvas | Name | Type | Subclassed from |
|---|---|---|---|
| LSIDE | LINE617 | Line | – |
| TITLE | RECT9 | Rectangle | – |
| TITLE | RECT10 | Rectangle | – |
| CG$PAGE_1 | CG_BOILERPLATE_GROUP | Group | – |
| CG$PAGE_1 | CG_RECT_1 | not in XML (OLB sub-object) | CIC_OLB.olb:CG_RECT |
| CG$M_TAB_1 | CG_BOILERPLATE_GROUP | Group | – |
| CG$M_TAB_1 | CG_RECT_1 | not in XML (OLB sub-object) | CIC_OLB.olb:CG_RECT |
| CG$M_TAB_1 | CG_BOILERPLATE_GROUP | Group | – |
| CG$M_TAB_1 | CG_RECT_1 | not in XML (OLB sub-object) | CIC_OLB.olb:CG_RECT |
| CG$M_TAB_1 | CG_BOILERPLATE_GROUP | Group | – |
| CG$M_TAB_1 | CG_RECT_1 | not in XML (OLB sub-object) | CIC_OLB.olb:CG_RECT |
| CG$M_TAB_1 | CG_BOILERPLATE_GROUP | Group | – |
| CG$M_TAB_1 | CG_RECT_1 | not in XML (OLB sub-object) | CIC_OLB.olb:CG_RECT |


## 9. Program Units

| # | Name | Type | Lines (total / active) | Called by | Uses built-ins | Calls (form PUs) | Library / DB calls |
|---|---|---|---|---|---|---|---|
| 1 | KEY_CONTROL | Package Body | 91 / 76 | FORM.KEY-EXIT, FORM.PRE-FORM, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED | SET_ITEM_PROPERTY | – | – |
| 2 | KEY_CONTROL | Package Spec | 4 / 4 | FORM.KEY-EXIT, FORM.PRE-FORM, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED | – | – | – |
| 3 | CHECK_TIMEOUT | Function | 24 / 22 | FORM.WHEN-NEW-FORM-INSTANCE | TEXT_IO | – | – |
| 4 | MOUSE_CLICK | Procedure | 10 / 7 | LSIDE.FN1.WHEN-MOUSE-CLICK, LSIDE.FN10.WHEN-MOUSE-CLICK, LSIDE.FN11.WHEN-MOUSE-CLICK, LSIDE.FN12.WHEN-MOUSE-CLICK, LSIDE.FN13.WHEN-MOUSE-CLICK, LSIDE.FN14.WHEN-MOUSE-CLICK, LSIDE.FN15.WHEN-MOUSE-CLICK, LSIDE.FN16.WHEN-MOUSE-CLICK, LSIDE.FN17.WHEN-MOUSE-CLICK, LSIDE.FN18.WHEN-MOUSE-CLICK, LSIDE.FN19.WHEN-MOUSE-CLICK, LSIDE.FN2.WHEN-MOUSE-CLICK, LSIDE.FN20.WHEN-MOUSE-CLICK, LSIDE.FN21.WHEN-MOUSE-CLICK, LSIDE.FN22.WHEN-MOUSE-CLICK, LSIDE.FN23.WHEN-MOUSE-CLICK, LSIDE.FN24.WHEN-MOUSE-CLICK, LSIDE.FN25.WHEN-MOUSE-CLICK, LSIDE.FN26.WHEN-MOUSE-CLICK, LSIDE.FN27.WHEN-MOUSE-CLICK, LSIDE.FN28.WHEN-MOUSE-CLICK, LSIDE.FN29.WHEN-MOUSE-CLICK, LSIDE.FN3.WHEN-MOUSE-CLICK, LSIDE.FN30.WHEN-MOUSE-CLICK, LSIDE.FN31.WHEN-MOUSE-CLICK, LSIDE.FN32.WHEN-MOUSE-CLICK, LSIDE.FN33.WHEN-MOUSE-CLICK, LSIDE.FN34.WHEN-MOUSE-CLICK, LSIDE.FN35.WHEN-MOUSE-CLICK, LSIDE.FN36.WHEN-MOUSE-CLICK, LSIDE.FN37.WHEN-MOUSE-CLICK, LSIDE.FN38.WHEN-MOUSE-CLICK, LSIDE.FN39.WHEN-MOUSE-CLICK, LSIDE.FN4.WHEN-MOUSE-CLICK, LSIDE.FN40.WHEN-MOUSE-CLICK, LSIDE.FN41.WHEN-MOUSE-CLICK, LSIDE.FN42.WHEN-MOUSE-CLICK, LSIDE.FN43.WHEN-MOUSE-CLICK, LSIDE.FN44.WHEN-MOUSE-CLICK, LSIDE.FN45.WHEN-MOUSE-CLICK, LSIDE.FN46.WHEN-MOUSE-CLICK, LSIDE.FN47.WHEN-MOUSE-CLICK, LSIDE.FN48.WHEN-MOUSE-CLICK, LSIDE.FN49.WHEN-MOUSE-CLICK, LSIDE.FN5.WHEN-MOUSE-CLICK, LSIDE.FN50.WHEN-MOUSE-CLICK, LSIDE.FN6.WHEN-MOUSE-CLICK, LSIDE.FN7.WHEN-MOUSE-CLICK, LSIDE.FN8.WHEN-MOUSE-CLICK, LSIDE.FN9.WHEN-MOUSE-CLICK | COPY, GO_ITEM, NAME_IN, SET_ITEM_PROPERTY | EXECUTE_FUNCTION | – |
| 5 | TOGGEL_WND | Procedure | 23 / 19 | FORM.WHEN-NEW-FORM-INSTANCE | GET_WINDOW_PROPERTY | – | SEC_DLL.TOGGLEWNDCAPTION, WIN_API_UTILITY.GET_ACTIVE_WINDOW |
| 6 | PRINT_REPORT | Procedure | 118 / 105 | not referenced in XML code | ADD_PARAMETER, CALL_FORM, DEFAULT_VALUE | – | ADJ_PRN.ADJ_REPORT_PRINTER, REP.RUN_PRODUCT, STR.DISPALERT, TMPLT.FUN_ITEMS |
| 7 | EXECUTE_FUNCTION | Procedure | 159 / 143 | PU MOUSE_CLICK, TOOLBAR.KEY-NEXT-ITEM | ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DEFAULT_VALUE, DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, ID_NULL, NAME_IN, SET_VIEW_PROPERTY, RAISE FORM_TRIGGER_FAILURE | EXEC_FUNS | ADJ_PRN.ADJ_REPORT_PRINTER, REP.RUN_PRODUCT, STR.DISPALERT, TMPLT.FUN_ITEMS |
| 8 | TERMINATE_FUN | Procedure | 14 / 11 | not referenced in XML code | DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, ID_NULL, ISSUE_ROLLBACK, RAISE FORM_TRIGGER_FAILURE | – | – |
| 9 | CHECK_EDI_MSG_LOV | Function | 16 / 15 | not referenced in XML code | – | – | – |
| 10 | CHECK_EDI_MSG_TIMER | Function | 16 / 15 | FORM.WHEN-NEW-FORM-INSTANCE | – | – | – |
| 11 | CHECK_EDI_ROLE_ID | Function | 34 / 33 | FORM.WHEN-NEW-FORM-INSTANCE | – | – | – |
| 12 | EDI_MSG_LOV | Procedure | 36 / 30 | EDI_MSG.EDI_MSG_LOVE_BUT.WHEN-BUTTON-PRESSED | ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, ID_NULL, RAISE FORM_TRIGGER_FAILURE | – | STR.DISPALERT |
| 13 | FOR_EDI_MSG | Procedure | 23 / 11 | FORM.WHEN-TIMER-EXPIRED | – | – | LIB_USR.MSG_FOR_USER.IS_MSG_FOR_USR |
| 14 | RETURN_MSG | Procedure | 14 / 10 | FORM.WHEN-TIMER-EXPIRED | CREATE_TIMER, DELETE_TIMER, FIND_TIMER, ID_NULL | – | – |
| 15 | TURN_MSG | Procedure | 16 / 12 | FORM.WHEN-TIMER-EXPIRED | CREATE_TIMER, DELETE_TIMER, FIND_TIMER, ID_NULL, SET_VIEW_PROPERTY, SYNCHRONIZE | – | – |
| 16 | WHEN_TIMER_EXPIRED_MSG | Procedure | 31 / 27 | FORM.WHEN-TIMER-EXPIRED | DELETE_TIMER, GET_APPLICATION_PROPERTY, GET_VIEW_PROPERTY, SET_VIEW_PROPERTY | – | – |
| 17 | CG$WHEN_NEW_FORM_INSTANCE | Procedure | 37 / 21 | FORM.KEY-CLRFRM, FORM.WHEN-NEW-FORM-INSTANCE | – | CGBS$SET_QUERY_MODE, CGDV$POPULATE_DYNAMIC_LISTS, CGLY$CANVAS_MANAGEMENT | CGBS$.SET_RELATIONS, CGLT$TAB_BLOCKS.CGLT$NEW_BLOCK, CGTE$OTHER_EXCEPTIONS |
| 18 | CGDV$POPULATE_DYNAMIC_LISTS | Procedure | 79 / 69 | PU CG$WHEN_NEW_FORM_INSTANCE | CREATE_GROUP_FROM_QUERY, DELETE_GROUP, POPULATE_GROUP, POPULATE_LIST | – | – |
| 19 | CGFK$QRY_VSSL_MFSTS_VM_SHP_FK | Procedure | 49 / 47 | VSSL_MFSTS.POST-QUERY | – | – | SHP.NTLY_CTRY_CD |
| 20 | CGFK$CHK_VSSL_MFSTS_VM_SHP_FK | Procedure | 49 / 47 | VSSL_MFSTS.PORT_CD.WHEN-VALIDATE-ITEM, VSSL_MFSTS.SHIP_CD.WHEN-VALIDATE-ITEM | – | – | SHP.NTLY_CTRY_CD |
| 21 | CG$SPSS2110_GLOBALS | Package Spec | 8 / 7 | MFST_FRAMES.POST-QUERY, MFST_FRAMES.PRE-QUERY, MFST_PCS.POST-QUERY, MFST_PCS.PRE-QUERY, MFST_ROUTES.POST-QUERY, MFST_ROUTES.PRE-QUERY, VSSL_MFSTS.POST-QUERY, VSSL_MFSTS.PRE-QUERY, VSSL_PSNGR_STATS.POST-QUERY, VSSL_PSNGR_STATS.PRE-QUERY | – | – | – |
| 22 | CGFK$QRY_VSSL_MFSTS_VM_SHAG_FK | Procedure | 22 / 20 | VSSL_MFSTS.POST-QUERY | – | – | – |
| 23 | CGFK$CHK_VSSL_MFSTS_VM_SHAG_FK | Procedure | 22 / 20 | VSSL_MFSTS.SHPG_AGNT_NBR.WHEN-VALIDATE-ITEM | – | – | – |
| 24 | CGFK$QRY_VSSL_MFSTS_VM_SDP_FK2 | Procedure | 22 / 20 | VSSL_MFSTS.POST-QUERY | – | – | – |
| 25 | CGFK$CHK_VSSL_MFSTS_VM_SDP_FK2 | Procedure | 22 / 20 | VSSL_MFSTS.TRNFR_SRCE_PORT_CD.WHEN-VALIDATE-ITEM | – | – | – |
| 26 | CGSF$CLRLU_VSSL_MFSTS_VM_SDP_F | Procedure | 11 / 9 | VSSL_MFSTS.TRNFR_SRCE_PORT_CD.WHEN-VALIDATE-ITEM | – | – | – |
| 27 | CGFK$QRY_VSSL_MFSTS_VM_SDP_FK | Procedure | 22 / 20 | VSSL_MFSTS.POST-QUERY | – | – | – |
| 28 | CGFK$CHK_VSSL_MFSTS_VM_SDP_FK | Procedure | 22 / 20 | VSSL_MFSTS.PORT_CD.WHEN-VALIDATE-ITEM | – | – | – |
| 29 | CGUV$CHK_VM_UK | Procedure | 66 / 63 | VSSL_MFSTS.MFST_NBR.WHEN-VALIDATE-ITEM, VSSL_MFSTS.PORT_CD.WHEN-VALIDATE-ITEM, VSSL_MFSTS.SHIP_CD.WHEN-VALIDATE-ITEM | – | – | CG$DUMMY |
| 30 | CGUV$CHK_VM_ARVL_UK | Procedure | 65 / 62 | VSSL_MFSTS.ARRVL_DT.WHEN-VALIDATE-ITEM, VSSL_MFSTS.PORT_CD.WHEN-VALIDATE-ITEM, VSSL_MFSTS.SHIP_CD.WHEN-VALIDATE-ITEM | – | – | CG$DUMMY |
| 31 | CGFK$QRY_MFST_FRAMES_MF_SHAG_F | Procedure | 22 / 20 | MFST_FRAMES.POST-QUERY | – | – | – |
| 32 | CGFK$CHK_MFST_FRAMES_MF_SHAG_F | Procedure | 22 / 20 | MFST_FRAMES.SHPG_AGNT_NBR.WHEN-VALIDATE-ITEM | – | – | – |
| 33 | CGUV$CHK_MF_PK | Procedure | 39 / 36 | MFST_FRAMES.SHPG_AGNT_NBR.WHEN-VALIDATE-ITEM | – | – | CG$DUMMY |
| 34 | CGFK$CHK_VSSL_PSNGR_STATS_VPSS | Procedure | 28 / 26 | not referenced in XML code | – | – | CG$DUMMY |
| 35 | CGFK$QRY_VSSL_PSNGR_STATS_VPSS | Procedure | 22 / 20 | VSSL_PSNGR_STATS.POST-QUERY | – | – | – |
| 36 | CGFK$CHK_VSSL_PSNGR_STATS_V2 | Procedure | 22 / 20 | VSSL_PSNGR_STATS.CTRY_CD.WHEN-VALIDATE-ITEM | – | – | – |
| 37 | CGUV$CHK_VPSS_PK | Procedure | 31 / 28 | not referenced in XML code | – | – | CG$DUMMY |
| 38 | CGUI$GET_NEXT_SEA_ROUTE_ISN_SE | Procedure | 22 / 19 | MFST_ROUTES.PRE-INSERT | – | – | GNRL.GET_SEQUENCE_VALUE, SYS.DUAL |
| 39 | CGFK$QRY_MFST_ROUTES_MR_FP_FK | Procedure | 40 / 38 | MFST_ROUTES.POST-QUERY | – | – | FP.CTRY_CD |
| 40 | CGFK$CHK_MFST_ROUTES_MR_FP_FK | Procedure | 40 / 38 | MFST_ROUTES.CTRY_CD.WHEN-VALIDATE-ITEM, MFST_ROUTES.FRGN_PORT_CD.WHEN-VALIDATE-ITEM | – | – | FP.CTRY_CD |
| 41 | CGSF$CLRLU_MFST_ROUTES_MR_FP_F | Procedure | 23 / 21 | MFST_ROUTES.CTRY_CD.WHEN-VALIDATE-ITEM, MFST_ROUTES.FRGN_PORT_CD.WHEN-VALIDATE-ITEM, MFST_ROUTES.PORT_TYPE_CD.WHEN-VALIDATE-ITEM, MFST_ROUTES.PRE-INSERT | – | – | – |
| 42 | CGFK$CHK_MFST_PCS_MPC_VMFSTS_F | Procedure | 28 / 26 | not referenced in XML code | – | – | CG$DUMMY |
| 43 | CGFK$QRY_MFST_PCS_MPC_PC_FK | Procedure | 22 / 20 | MFST_PCS.POST-QUERY | – | – | – |
| 44 | CGFK$CHK_MFST_PCS_MPC_PC_FK | Procedure | 22 / 20 | MFST_PCS.PORT_CNTRCTR_CD.WHEN-VALIDATE-ITEM | – | – | – |
| 45 | CGUV$CHK_MPC_PK | Procedure | 31 / 28 | MFST_PCS.PORT_CNTRCTR_CD.WHEN-VALIDATE-ITEM | – | – | CG$DUMMY |
| 46 | CGTE$CHECK_CONSTRAINT_VIO | Function | 80 / 72 | MFST_FRAMES.ON-ERROR, MFST_PCS.ON-ERROR, MFST_ROUTES.ON-ERROR, VSSL_MFSTS.ON-ERROR, VSSL_PSNGR_STATS.ON-ERROR | – | – | CGTE$STRIP_CONSTRAINT, CGTE$STRIP_FIRST_ERROR, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE |
| 47 | CGLY$DISPLAY_CANVASES | Procedure | 25 / 23 | PU CGLY$CANVAS_MANAGEMENT | GET_VIEW_PROPERTY | CGLY$RAISE_CANVAS | – |
| 48 | CGLY$GET_RELATED_CANVASES | Procedure | 19 / 16 | FORM.WHEN-NEW-BLOCK-INSTANCE, PU CGLY$CANVAS_MANAGEMENT | GET_VIEW_PROPERTY | – | – |
| 49 | CGLY$RAISE_CANVAS | Procedure | 11 / 9 | PU CGLY$DISPLAY_CANVASES | SET_VIEW_PROPERTY | – | – |
| 50 | CGLY$CANVAS_MANAGEMENT | Procedure | 20 / 18 | FORM.WHEN-NEW-BLOCK-INSTANCE, PU CG$WHEN_NEW_FORM_INSTANCE | GET_ITEM_PROPERTY, GET_VIEW_PROPERTY, SET_WINDOW_PROPERTY | CGLY$DISPLAY_CANVASES, CGLY$GET_RELATED_CANVASES | – |
| 51 | CGBS$TOGGLE | Procedure | 24 / 15 | FORM.KEY-MENU | – | CGBS$MESSAGE_QUERY_MODE, CGBS$SET_QUERY_MODE | CGBS$.COORD_VISIBLE_BLKS, CGBS$.SET_RELATIONS |
| 52 | CGBS$SET_QUERY_MODE | Procedure | 7 / 5 | PU CG$WHEN_NEW_FORM_INSTANCE, PU CGBS$TOGGLE | – | – | – |
| 53 | CGBS$MESSAGE_QUERY_MODE | Procedure | 11 / 9 | PU CGBS$TOGGLE | – | – | DES$FORM_ERRORS.PUSH |
| 54 | UPDT_UNLD_DT | Procedure | 27 / 16 | PU EXEC_FUNS | – | – | INTRFACE.MAKE_BLOCK_FULL_OPERATION, INTRFACE.MAKE_FIELD_ENTRABLE |
| 55 | UPDT_DPTR_DT | Procedure | 26 / 18 | PU EXEC_FUNS | RAISE FORM_TRIGGER_FAILURE | – | INTRFACE.MAKE_BLOCK_FULL_OPERATION, INTRFACE.MAKE_FIELD_ENTRABLE, STR.DISPARBMSG |
| 56 | UPDATE_BLS | Procedure | 89 / 56 | VSSL_MFSTS.PRE-UPDATE | – | – | – |
| 57 | SET_DFLTS | Procedure | 35 / 27 | VSSL_MFSTS.WHEN-CREATE-RECORD, VSSL_MFSTS.WHEN-NEW-RECORD-INSTANCE | – | – | HIJDATE.CUR_HIJ_DATE, INTRFACE.MAKE_FIELD_ENTRABLE |
| 58 | SEA_SHPMT_SCREEN | Package Body | 120 / 89 | PU EXEC_FUNS | COMMIT (DB) | – | ACTIVITY.ADD_ACTIVITY, HIJDATE_DB.CUR_HIJ_DATE, REVENUE.GET_FISCAL_YEAR_START |
| 59 | SEA_SHPMT_SCREEN | Package Spec | 4 / 4 | PU EXEC_FUNS | – | – | – |
| 60 | RESET_ITEMS | Procedure | 20 / 20 | VSSL_MFSTS.PRE-UPDATE | FIND_ITEM, GET_ITEM_PROPERTY, ID_NULL, SET_ITEM_PROPERTY | – | – |
| 61 | RESET_BLOCKS | Procedure | 18 / 18 | VSSL_MFSTS.PRE-UPDATE | GET_BLOCK_PROPERTY, SET_BLOCK_PROPERTY | – | – |
| 62 | OPEN_STATUS_FRM | Procedure | 20 / 16 | PU EXEC_FUNS | ADD_PARAMETER, GET_PARAMETER_LIST, ID_NULL, RAISE FORM_TRIGGER_FAILURE | – | STR.DISPALERT |
| 63 | OPEN_SHIPS_FRM | Procedure | 40 / 30 | VSSL_MFSTS.SHIPS_BUT.WHEN-BUTTON-PRESSED | ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, ID_NULL, RAISE FORM_TRIGGER_FAILURE | – | STR.DISPALERT |
| 64 | OPEN_PERMITS_FRM | Procedure | 21 / 14 | PU EXEC_FUNS | ADD_PARAMETER, GET_PARAMETER_LIST, ID_NULL, RAISE FORM_TRIGGER_FAILURE | – | STR.DISPALERT |
| 65 | OPEN_MFST_DTLS_FRM | Procedure | 24 / 16 | PU EXEC_FUNS, VSSL_MFSTS.OPEN_BLS.WHEN-BUTTON-PRESSED | ADD_PARAMETER, GET_PARAMETER_LIST, ID_NULL, RAISE FORM_TRIGGER_FAILURE | – | STR.DISPALERT |
| 66 | EXEC_FUNS | Procedure | 755 / 602 | PU EXECUTE_FUNCTION | ADD_PARAMETER, CALL_FORM, CLOSE_FORM, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, EXECUTE_QUERY, FIND_FORM, GET_ITEM_PROPERTY, GET_PARAMETER_LIST, GO_BLOCK, GO_ITEM, ID_NULL, OPEN_FORM, SET_BLOCK_PROPERTY, COMMIT (DB), RAISE FORM_TRIGGER_FAILURE | ACCPT_EXCESS_BLS_AGNT, APPROVE_EXCESS_BLS, APPROVE_EXCESS_BLS_AGNT, CALL_BLS_LOV, CALL_CNTNRS_LOV, CALL_LOAD_PERMITS_LOV, CALL_MFST_ERRS_LOV, CHECH_SUSP_SHIPS, CHK_FRAME_EXIST, CHK_LOAD_PERMITS, CHNG_MFST_STG, DEL_UNUSED_OWNRS, DISP_PENALTY_MSG_DTLS, OPEN_MFST_DTLS_FRM, OPEN_PERMITS_FRM, OPEN_STATUS_FRM, SEA_SHPMT_SCREEN, UPDT_DPTR_DT, UPDT_UNLD_DT | ACTIVITY.ADD_ACTIVITY, INTRFACE.MAKE_BLOCK_FULL_OPERATION, SEA_SHPMT.ACCEPT_SPECIAL_BL, SEA_SHPMT.CHK_CNTNR_CONTENTS, SEA_SHPMT.DISABLE_MAFAME, SEA_SHPMT.ENABLE_MAFAME, SEA_SHPMT.REVIEW_MFST_DATA, SEA_SHPMT_SCREEN.ADD_SEA_BILL_PENALTY, SEA_SHPMT_SCREEN.ADD_SEA_BILL_PENALTY_AGNT, STR.DISPALERT, STR.DISPARBMSG |
| 67 | DSP_SHIP_DATA | Procedure | 31 / 23 | PU CALL_SHIPS_LOV, VSSL_MFSTS.SHIP_CD.WHEN-VALIDATE-ITEM | RAISE FORM_TRIGGER_FAILURE | – | SHP.NTLY_CTRY_CD |
| 68 | DSP_RGSTRD_BLS_CNTS | Procedure | 22 / 19 | MFST_FRAMES.POST-QUERY | – | – | – |
| 69 | DISP_PENALTY_MSG_DTLS | Procedure | 49 / 41 | PU EXEC_FUNS | – | – | INTRFACE.FLASH_ALERT |
| 70 | DEL_UNUSED_OWNRS | Procedure | 17 / 16 | PU EXEC_FUNS | – | – | – |
| 71 | CHNG_MFST_STG | Procedure | 19 / 16 | PU EXEC_FUNS, VSSL_MFSTS.ACPT_BUT.WHEN-BUTTON-PRESSED, VSSL_MFSTS.BAK2AGNT.WHEN-BUTTON-PRESSED, VSSL_MFSTS.T2AGNT.WHEN-BUTTON-PRESSED, VSSL_MFSTS.T2CUSTM.WHEN-BUTTON-PRESSED | COMMIT (DB) | – | SEA_SHPMT.CHNG_MFST_STG, STR.DISPARBMSG |
| 72 | CHK_USER_ALWD_OPRTNS | Procedure | 57 / 51 | FORM.WHEN-NEW-FORM-INSTANCE, VSSL_MFSTS.POST-QUERY | – | – | INTRFACE.MAKE_BLOCK_FULL_OPERATION, INTRFACE.MAKE_BLOCK_QUERY_ONLY, INTRFACE.MAKE_FIELD_ENTRABLE |
| 73 | CHK_LOAD_PERMITS | Function | 38 / 37 | PU EXEC_FUNS | – | – | STR.DISPALERT, STR.DISPARBMSG |
| 74 | CHK_FRAME_EXIST | Function | 17 / 14 | PU EXEC_FUNS, VSSL_MFSTS.T2AGNT.WHEN-BUTTON-PRESSED | – | – | – |
| 75 | CHK_FRAME_CNTNRS | Procedure | 12 / 8 | MFST_FRAMES.AGNT_TOT_CNTNRS.WHEN-VALIDATE-ITEM, MFST_FRAMES.POST-RECORD | RAISE FORM_TRIGGER_FAILURE | – | STR.DISPARBMSG |
| 76 | CHK_FRAME_BLS | Procedure | 19 / 14 | MFST_FRAMES.POST-RECORD, MFST_FRAMES.WHEN-VALIDATE-RECORD | RAISE FORM_TRIGGER_FAILURE | – | STR.DISPARBMSG |
| 77 | CHECH_SUSP_SHIPS | Procedure | 57 / 38 | PU EXEC_FUNS | RAISE FORM_TRIGGER_FAILURE | – | STR.DISPALERT, STR.DISPARBMSG |
| 78 | CHANGE_BLOCK_ITEMS_PROPS | Procedure | 46 / 46 | VSSL_MFSTS.WHEN-NEW-RECORD-INSTANCE | GET_BLOCK_PROPERTY, GET_ITEM_PROPERTY, SET_ITEM_PROPERTY | – | – |
| 79 | CALL_SHIPS_LOV | Procedure | 53 / 43 | VSSL_MFSTS.SHIPS_LOV_BUT.WHEN-BUTTON-PRESSED, VSSL_MFSTS.SHIP_CD.KEY-LISTVAL | ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, ID_NULL, RAISE FORM_TRIGGER_FAILURE | DSP_SHIP_DATA | STR.DISPALERT |
| 80 | CALL_MFSTS_LOV | Procedure | 36 / 29 | VSSL_MFSTS.MFST_LOV_BUT.WHEN-BUTTON-PRESSED, VSSL_MFSTS.MFST_NBR.KEY-LISTVAL, VSSL_MFSTS.MFST_NBR.KEY-NEXT-ITEM | ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, ID_NULL, RAISE FORM_TRIGGER_FAILURE | – | STR.DISPALERT |
| 81 | CALL_MFST_ERRS_LOV | Procedure | 37 / 30 | PU EXEC_FUNS | ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, ID_NULL, RAISE FORM_TRIGGER_FAILURE | – | STR.DISPALERT |
| 82 | CALL_LOAD_PERMITS_LOV | Procedure | 26 / 26 | PU EXEC_FUNS | ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, ID_NULL, RAISE FORM_TRIGGER_FAILURE | – | STR.DISPALERT |
| 83 | CALL_FRGN_PORTS_LOV | Procedure | 25 / 25 | MFST_ROUTES.FRGN_PORT_CD.KEY-LISTVAL | ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, ID_NULL, RAISE FORM_TRIGGER_FAILURE | – | STR.DISPALERT |
| 84 | CALL_CTRY_LOV | Procedure | 23 / 23 | MFST_ROUTES.CTRY_CD.KEY-LISTVAL | ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, ID_NULL, RAISE FORM_TRIGGER_FAILURE | – | STR.DISPALERT |
| 85 | CALL_CNTNRS_LOV | Procedure | 41 / 34 | PU EXEC_FUNS, VSSL_MFSTS.CNTNRS_LOV.WHEN-BUTTON-PRESSED | ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, ID_NULL, RAISE FORM_TRIGGER_FAILURE | – | STR.DISPALERT |
| 86 | CALL_BLS_LOV | Procedure | 40 / 34 | PU EXEC_FUNS, VSSL_MFSTS.BL_LOV.WHEN-BUTTON-PRESSED | ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, ID_NULL, RAISE FORM_TRIGGER_FAILURE | – | STR.DISPALERT |
| 87 | CALL_AGNTS_LOV | Procedure | 29 / 26 | MFST_FRAMES.SHPG_AGNT_NBR.KEY-LISTVAL, VSSL_MFSTS.SHPG_AGNT_NBR.KEY-LISTVAL | ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, ID_NULL, RAISE FORM_TRIGGER_FAILURE | – | STR.DISPALERT |
| 88 | APPROVE_EXCESS_BLS_AGNT | Procedure | 16 / 12 | PU EXEC_FUNS | – | – | SEA_SHPMT.DISABLE_MAFAME, SEA_SHPMT.ENABLE_MAFAME |
| 89 | APPROVE_EXCESS_BLS | Procedure | 14 / 12 | PU EXEC_FUNS | – | – | SEA_SHPMT.DISABLE_MAFAME, SEA_SHPMT.ENABLE_MAFAME |
| 90 | ADJ_FUNS | Procedure | 321 / 261 | FORM.KEY-F9, MFST_FRAMES.WHEN-NEW-RECORD-INSTANCE, TOOLBAR.FUN_BUT.WHEN-MOUSE-DOWN, VSSL_MFSTS.WHEN-NEW-RECORD-INSTANCE | GET_BLOCK_PROPERTY, GET_RECORD_PROPERTY | – | TMPLT.DISABLE_ALL_FUNS, TMPLT.DISABLE_FUN, TMPLT.ENABLE_ALL_FUNS, TMPLT.ENABLE_FUN |
| 91 | ACCPT_EXCESS_BLS_AGNT | Procedure | 22 / 17 | PU EXEC_FUNS | – | – | SEA_SHPMT.DISABLE_MAFAME, SEA_SHPMT.ENABLE_MAFAME |
| 92 | UPDATE_MNFST_SADAD_BILLS | Procedure | 43 / 33 | VSSL_MFSTS.PRE-UPDATE | – | – | GNRL.GET_CUSTOMS_SETTING, SADAD4PORT.SEND_BILL, V_REC1.DCLTN_ISN, V_REC1.PORT_CD |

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
    			 SELECT /*+  FIRST_ROWS(10) INDEX_SS (mh MSG_HDRS_IDX_005)  */   *
    			 FROM   MSG_HDRS mh
    			 WHERE  (MSG_DIRECTION = 1 AND  MH.MSG_STAT =1)  OR  (MSG_DIRECTION = 1 AND  MH.MSG_STAT =2)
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

### PU CGDV$POPULATE_DYNAMIC_LISTS (Procedure, 79 lines)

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
  populate_list('VSSL_MFSTS.MFST_TYPE', rg_id);
  delete_group(rg_id);

  rg_id := create_group_from_query('CGDV$DLRG',
    'SELECT RV_MEANING, RV_LOW_VALUE '||
    'FROM   CG_REF_CODES '||
    'WHERE  RV_DOMAIN = ''MFST_STATUS'' '||
    'ORDER BY  2');
  temp := populate_group(rg_id);
  populate_list('VSSL_MFSTS.MFST_STG_CD', rg_id);
  delete_group(rg_id);

  rg_id := create_group_from_query('CGDV$DLRG',
    'SELECT RV_MEANING, RV_LOW_VALUE '||
    'FROM   CG_REF_CODES '||
    'WHERE  RV_DOMAIN = ''EDI_STAUS_CODES'' '||
    'ORDER BY  2');
  temp := populate_group(rg_id);
  populate_list('VSSL_MFSTS.EDI_STA_CD', rg_id);
  delete_group(rg_id);

  rg_id := create_group_from_query('CGDV$DLRG',
    'SELECT RV_LOW_VALUE, RV_LOW_VALUE '||
    'FROM   CG_REF_CODES '||
    'WHERE  RV_DOMAIN = ''MFST_TYPES'' '||
    'ORDER BY  2');
  temp := populate_group(rg_id);
  populate_list('MFST_FRAMES.MFST_TYPE', rg_id);
  delete_group(rg_id);

  rg_id := create_group_from_query('CGDV$DLRG',
    'SELECT RV_LOW_VALUE, RV_LOW_VALUE '||
    'FROM   CG_REF_CODES '||
    'WHERE  RV_DOMAIN = ''MFST_TYPES'' '||
    'ORDER BY  2');
  temp := populate_group(rg_id);
  populate_list('VSSL_PSNGR_STATS.MFST_TYPE', rg_id);
  delete_group(rg_id);

  rg_id := create_group_from_query('CGDV$DLRG',
    'SELECT RV_MEANING, RV_LOW_VALUE '||
    'FROM   CG_REF_CODES '||
    'WHERE  RV_DOMAIN = ''PSNGR_VISA_TYPE'' '||
    'ORDER BY  2');
  temp := populate_group(rg_id);
  populate_list('VSSL_PSNGR_STATS.VISA_TYPE_CD', rg_id);
  delete_group(rg_id);

  rg_id := create_group_from_query('CGDV$DLRG',
    'SELECT RV_LOW_VALUE, RV_LOW_VALUE '||
    'FROM   CG_REF_CODES '||
    'WHERE  RV_DOMAIN = ''MFST_TYPES'' '||
    'ORDER BY  2');
  temp := populate_group(rg_id);
  populate_list('MFST_ROUTES.MFST_TYPE', rg_id);
  delete_group(rg_id);

  rg_id := create_group_from_query('CGDV$DLRG',
    'SELECT RV_LOW_VALUE, RV_LOW_VALUE '||
    'FROM   CG_REF_CODES '||
    'WHERE  RV_DOMAIN = ''MFST_TYPES'' '||
    'ORDER BY  2');
  temp := populate_group(rg_id);
  populate_list('MFST_PCS.MFST_TYPE', rg_id);
  delete_group(rg_id);

END;
```

### PU CGFK$QRY_VSSL_MFSTS_VM_SHP_FK (Procedure, 49 lines)

```plsql
/* CGFK$QRY_VSSL_MFSTS_VM_SHP_FK */
PROCEDURE CGFK$QRY_VSSL_MFSTS_VM_SHP_FK(
   P_CRTY_ARBC_NAME             IN OUT VARCHAR2      /* Value in Item :VSSL_MFSTS.CRTY_ARBC_NAME.             */
  ,P_SHP_SHIP_STATUS            IN OUT NUMBER        /* Value in Item :VSSL_MFSTS.SHP_SHIP_STATUS.            */
  ,P_SHP_NTLY_CTRY_CD           IN OUT NUMBER        /* Value in Item :VSSL_MFSTS.SHP_NTLY_CTRY_CD.           */
  ,P_SHP_TANKER_OWNER_ENG_NAME  IN OUT VARCHAR2      /* Value in Item :VSSL_MFSTS.SHP_TANKER_OWNER_ENG_NAME.  */
  ,P_SHP_TANKER_OWNER_ARBC_NAME IN OUT VARCHAR2      /* Value in Item :VSSL_MFSTS.SHP_TANKER_OWNER_ARBC_NAME. */
  ,P_SHP_VSSL_ENG_NAME          IN OUT VARCHAR2      /* Value in Item :VSSL_MFSTS.SHP_VSSL_ENG_NAME.          */
  ,P_VSSL_ARBC_NAME2            IN OUT VARCHAR2      /* Value in Item :VSSL_MFSTS.VSSL_ARBC_NAME2.            */
  ,P_SHP_VSSL_STD_NAME          IN OUT VARCHAR2      /* Value in Item :VSSL_MFSTS.SHP_VSSL_STD_NAME.          */
  ,P_SHIP_CD                    IN     NUMBER        /* Value in Item :VSSL_MFSTS.SHIP_CD.                    */
  ,P_PORT_CD                    IN     NUMBER  ) IS  /* Value in Item :VSSL_MFSTS.PORT_CD.                    */
/* Query foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT SHP.VSSL_STD_NAME
            ,SHP.VSSL_ARBC_NAME
            ,SHP.VSSL_ENG_NAME
            ,SHP.TANKER_OWNER_ARBC_NAME
            ,SHP.TANKER_OWNER_ENG_NAME
            ,SHP.NTLY_CTRY_CD
            ,SHP.SHIP_STATUS
            ,L_CTRY.CRTY_ARBC_NAME
      FROM   SHIPS SHP
            ,COUNTRIES L_CTRY
      WHERE  (SHP.PORT_CD = P_PORT_CD OR
             (SHP.PORT_CD IS NULL AND
              P_PORT_CD IS NULL ))
      AND    SHP.SHIP_CD = P_SHIP_CD
      AND    L_CTRY.CTRY_CD = SHP.NTLY_CTRY_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_SHP_VSSL_STD_NAME
          , P_VSSL_ARBC_NAME2
          , P_SHP_VSSL_ENG_NAME
          , P_SHP_TANKER_OWNER_ARBC_NAME
          , P_SHP_TANKER_OWNER_ENG_NAME
          , P_SHP_NTLY_CTRY_CD
          , P_SHP_SHIP_STATUS
          , P_CRTY_ARBC_NAME;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGFK$CHK_VSSL_MFSTS_VM_SHP_FK (Procedure, 49 lines)

```plsql
/* CGFK$CHK_VSSL_MFSTS_VM_SHP_FK */
PROCEDURE CGFK$CHK_VSSL_MFSTS_VM_SHP_FK(
   P_CRTY_ARBC_NAME             IN OUT VARCHAR2      /* Value in Item :VSSL_MFSTS.CRTY_ARBC_NAME.             */
  ,P_SHP_SHIP_STATUS            IN OUT NUMBER        /* Value in Item :VSSL_MFSTS.SHP_SHIP_STATUS.            */
  ,P_SHP_NTLY_CTRY_CD           IN OUT NUMBER        /* Value in Item :VSSL_MFSTS.SHP_NTLY_CTRY_CD.           */
  ,P_SHP_TANKER_OWNER_ENG_NAME  IN OUT VARCHAR2      /* Value in Item :VSSL_MFSTS.SHP_TANKER_OWNER_ENG_NAME.  */
  ,P_SHP_TANKER_OWNER_ARBC_NAME IN OUT VARCHAR2      /* Value in Item :VSSL_MFSTS.SHP_TANKER_OWNER_ARBC_NAME. */
  ,P_SHP_VSSL_ENG_NAME          IN OUT VARCHAR2      /* Value in Item :VSSL_MFSTS.SHP_VSSL_ENG_NAME.          */
  ,P_VSSL_ARBC_NAME2            IN OUT VARCHAR2      /* Value in Item :VSSL_MFSTS.VSSL_ARBC_NAME2.            */
  ,P_SHP_VSSL_STD_NAME          IN OUT VARCHAR2      /* Value in Item :VSSL_MFSTS.SHP_VSSL_STD_NAME.          */
  ,P_SHIP_CD                    IN     NUMBER        /* Value in Item :VSSL_MFSTS.SHIP_CD.                    */
  ,P_PORT_CD                    IN     NUMBER  ) IS  /* Value in Item :VSSL_MFSTS.PORT_CD.                    */
/* Validate foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT SHP.VSSL_STD_NAME
            ,SHP.VSSL_ARBC_NAME
            ,SHP.VSSL_ENG_NAME
            ,SHP.TANKER_OWNER_ARBC_NAME
            ,SHP.TANKER_OWNER_ENG_NAME
            ,SHP.NTLY_CTRY_CD
            ,SHP.SHIP_STATUS
            ,L_CTRY.CRTY_ARBC_NAME
      FROM   SHIPS SHP
            ,COUNTRIES L_CTRY
      WHERE  (SHP.PORT_CD = P_PORT_CD OR
             (SHP.PORT_CD IS NULL AND
              P_PORT_CD IS NULL ))
      AND    SHP.SHIP_CD = P_SHIP_CD
      AND    L_CTRY.CTRY_CD = SHP.NTLY_CTRY_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_SHP_VSSL_STD_NAME
          , P_VSSL_ARBC_NAME2
          , P_SHP_VSSL_ENG_NAME
          , P_SHP_TANKER_OWNER_ARBC_NAME
          , P_SHP_TANKER_OWNER_ENG_NAME
          , P_SHP_NTLY_CTRY_CD
          , P_SHP_SHIP_STATUS
          , P_CRTY_ARBC_NAME;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CG$SPSS2110_GLOBALS (Package Spec, 8 lines)

```plsql
/* CG$SPSS2110_GLOBALS */
PACKAGE CG$SPSS2110_GLOBALS IS
MFST_PCS_WHERE         VARCHAR2(2000) := 'first_time'; /* Block default where clause */
MFST_ROUTES_WHERE      VARCHAR2(2000) := 'first_time'; /* Block default where clause */
VSSL_PSNGR_STATS_WHERE VARCHAR2(2000) := 'first_time'; /* Block default where clause */
MFST_FRAMES_WHERE      VARCHAR2(2000) := 'first_time'; /* Block default where clause */
VSSL_MFSTS_WHERE       VARCHAR2(2000) := 'first_time'; /* Block default where clause */
END;
```

### PU CGFK$QRY_VSSL_MFSTS_VM_SHAG_FK (Procedure, 22 lines)

```plsql
/* CGFK$QRY_VSSL_MFSTS_VM_SHAG_FK */
PROCEDURE CGFK$QRY_VSSL_MFSTS_VM_SHAG_FK(
   P_AGNT_ARBC_NAME IN OUT VARCHAR2      /* Value in Item :VSSL_MFSTS.AGNT_ARBC_NAME. */
  ,P_SHPG_AGNT_NBR  IN     NUMBER  ) IS  /* Value in Item :VSSL_MFSTS.SHPG_AGNT_NBR.  */
/* Query foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT SHAG.AGNT_ARBC_NAME
      FROM   SHPG_AGNTS SHAG
      WHERE  SHAG.SHPG_AGNT_NBR = P_SHPG_AGNT_NBR;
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

### PU CGFK$CHK_VSSL_MFSTS_VM_SHAG_FK (Procedure, 22 lines)

```plsql
/* CGFK$CHK_VSSL_MFSTS_VM_SHAG_FK */
PROCEDURE CGFK$CHK_VSSL_MFSTS_VM_SHAG_FK(
   P_AGNT_ARBC_NAME IN OUT VARCHAR2      /* Value in Item :VSSL_MFSTS.AGNT_ARBC_NAME. */
  ,P_SHPG_AGNT_NBR  IN     NUMBER  ) IS  /* Value in Item :VSSL_MFSTS.SHPG_AGNT_NBR.  */
/* Validate foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT SHAG.AGNT_ARBC_NAME
      FROM   SHPG_AGNTS SHAG
      WHERE  SHAG.SHPG_AGNT_NBR = P_SHPG_AGNT_NBR;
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

### PU CGFK$QRY_VSSL_MFSTS_VM_SDP_FK2 (Procedure, 22 lines)

```plsql
/* CGFK$QRY_VSSL_MFSTS_VM_SDP_FK2 */
PROCEDURE CGFK$QRY_VSSL_MFSTS_VM_SDP_FK2(
   P_TRNFR_PORT_NAME    IN OUT VARCHAR2      /* Value in Item :VSSL_MFSTS.TRNFR_PORT_NAME.    */
  ,P_TRNFR_SRCE_PORT_CD IN     NUMBER  ) IS  /* Value in Item :VSSL_MFSTS.TRNFR_SRCE_PORT_CD. */
/* Query foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT L_SDP2.PORT_NAME
      FROM   SD_PORTS L_SDP2
      WHERE  L_SDP2.PORT_CD = P_TRNFR_SRCE_PORT_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_TRNFR_PORT_NAME;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGFK$CHK_VSSL_MFSTS_VM_SDP_FK2 (Procedure, 22 lines)

```plsql
/* CGFK$CHK_VSSL_MFSTS_VM_SDP_FK2 */
PROCEDURE CGFK$CHK_VSSL_MFSTS_VM_SDP_FK2(
   P_TRNFR_PORT_NAME    IN OUT VARCHAR2      /* Value in Item :VSSL_MFSTS.TRNFR_PORT_NAME.    */
  ,P_TRNFR_SRCE_PORT_CD IN     NUMBER  ) IS  /* Value in Item :VSSL_MFSTS.TRNFR_SRCE_PORT_CD. */
/* Validate foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT L_SDP2.PORT_NAME
      FROM   SD_PORTS L_SDP2
      WHERE  L_SDP2.PORT_CD = P_TRNFR_SRCE_PORT_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_TRNFR_PORT_NAME;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGSF$CLRLU_VSSL_MFSTS_VM_SDP_F (Procedure, 11 lines)

```plsql
/* CGSF$CLRLU_VSSL_MFSTS_VM_SDP_F */
PROCEDURE CGSF$CLRLU_VSSL_MFSTS_VM_SDP_F IS
/* This clears all items associated with the given foreign key. */
BEGIN
  IF (:VSSL_MFSTS.TRNFR_SRCE_PORT_CD IS NOT NULL) THEN
    :VSSL_MFSTS.TRNFR_SRCE_PORT_CD := NULL;
  END IF;
  IF (:VSSL_MFSTS.TRNFR_PORT_NAME IS NOT NULL) THEN
    :VSSL_MFSTS.TRNFR_PORT_NAME := NULL;
  END IF;
END;
```

### PU CGFK$QRY_VSSL_MFSTS_VM_SDP_FK (Procedure, 22 lines)

```plsql
/* CGFK$QRY_VSSL_MFSTS_VM_SDP_FK */
PROCEDURE CGFK$QRY_VSSL_MFSTS_VM_SDP_FK(
   P_PORT_NAME IN OUT VARCHAR2      /* Value in Item :VSSL_MFSTS.PORT_NAME. */
  ,P_PORT_CD   IN     NUMBER  ) IS  /* Value in Item :VSSL_MFSTS.PORT_CD.   */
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
    INTO    P_PORT_NAME;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGFK$CHK_VSSL_MFSTS_VM_SDP_FK (Procedure, 22 lines)

```plsql
/* CGFK$CHK_VSSL_MFSTS_VM_SDP_FK */
PROCEDURE CGFK$CHK_VSSL_MFSTS_VM_SDP_FK(
   P_PORT_NAME IN OUT VARCHAR2      /* Value in Item :VSSL_MFSTS.PORT_NAME. */
  ,P_PORT_CD   IN     NUMBER  ) IS  /* Value in Item :VSSL_MFSTS.PORT_CD.   */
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
    INTO    P_PORT_NAME;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGUV$CHK_VM_UK (Procedure, 66 lines)

```plsql
/* CGUV$CHK_VM_UK */
PROCEDURE CGUV$CHK_VM_UK(
   P_SHIP_CD       IN NUMBER        /* Item value                           */
  ,P_MFST_TYPE     IN VARCHAR2      /* Value in Item :VSSL_MFSTS.MFST_TYPE. */
  ,P_MFST_DT       IN VARCHAR2      /* Value in Item :VSSL_MFSTS.MFST_DT.   */
  ,P_MFST_NBR      IN VARCHAR2      /* Value in Item :VSSL_MFSTS.MFST_NBR.  */
  ,P_PORT_CD       IN VARCHAR2      /* Value in Item :VSSL_MFSTS.PORT_CD.   */
  ,P_RECORD_STATUS IN VARCHAR2) IS  /* The ROWID                            */
/* Check uniqueness against primary/unique constraint        */
/* Note : NO_DATA_FOUND exception handled by calling trigger */
  CG$DUMMY VARCHAR2(1);
BEGIN
  IF (P_RECORD_STATUS = 'INSERT') THEN
    DECLARE
      CURSOR C IS
        SELECT  '1'
        FROM    VSSL_MFSTS
        WHERE   PORT_CD = P_PORT_CD
        AND     MFST_DT = P_MFST_DT
        AND     (MFST_TYPE = P_MFST_TYPE OR
                 (MFST_TYPE IS NULL AND
                 P_MFST_TYPE IS NULL ))
        AND     SHIP_CD = P_SHIP_CD
        AND     (MFST_NBR = P_MFST_NBR OR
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
  ELSE
    DECLARE
      CURSOR C IS
        SELECT  '1'
        FROM    VSSL_MFSTS
        WHERE   PORT_CD = P_PORT_CD
        AND     MFST_DT = P_MFST_DT
        AND     (MFST_TYPE = P_MFST_TYPE OR
                 (MFST_TYPE IS NULL AND
                 P_MFST_TYPE IS NULL ))
        AND     SHIP_CD = P_SHIP_CD
        AND     (MFST_NBR = P_MFST_NBR OR
                 (MFST_NBR IS NULL AND
                 P_MFST_NBR IS NULL ))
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

### PU CGUV$CHK_VM_ARVL_UK (Procedure, 65 lines)

```plsql
/* CGUV$CHK_VM_ARVL_UK */
PROCEDURE CGUV$CHK_VM_ARVL_UK(
   P_SHIP_CD       IN NUMBER        /* Item value                           */
  ,P_ARRVL_DT      IN DATE          /* Item value                           */
  ,P_MFST_TYPE     IN VARCHAR2      /* Value in Item :VSSL_MFSTS.MFST_TYPE. */
  ,P_MFST_DT       IN VARCHAR2      /* Value in Item :VSSL_MFSTS.MFST_DT.   */
  ,P_MFST_NBR      IN VARCHAR2      /* Value in Item :VSSL_MFSTS.MFST_NBR.  */
  ,P_PORT_CD       IN VARCHAR2      /* Value in Item :VSSL_MFSTS.PORT_CD.   */
  ,P_RECORD_STATUS IN VARCHAR2) IS  /* The ROWID                            */
/* Check uniqueness against primary/unique constraint        */
/* Note : NO_DATA_FOUND exception handled by calling trigger */
  CG$DUMMY VARCHAR2(1);
BEGIN
  IF (P_RECORD_STATUS = 'INSERT') THEN
    DECLARE
      CURSOR C IS
        SELECT  '1'
        FROM    VSSL_MFSTS
        WHERE   (ARRVL_DT = P_ARRVL_DT OR
                 (ARRVL_DT IS NULL AND
                 P_ARRVL_DT IS NULL ))
        AND     PORT_CD = P_PORT_CD
        AND     (MFST_TYPE = P_MFST_TYPE OR
                 (MFST_TYPE IS NULL AND
                 P_MFST_TYPE IS NULL ))
        AND     SHIP_CD = P_SHIP_CD;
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
        FROM    VSSL_MFSTS
        WHERE   (ARRVL_DT = P_ARRVL_DT OR
                 (ARRVL_DT IS NULL AND
                 P_ARRVL_DT IS NULL ))
        AND     PORT_CD = P_PORT_CD
        AND     (MFST_TYPE = P_MFST_TYPE OR
                 (MFST_TYPE IS NULL AND
                 P_MFST_TYPE IS NULL ))
        AND     SHIP_CD = P_SHIP_CD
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

### PU CGFK$QRY_MFST_FRAMES_MF_SHAG_F (Procedure, 22 lines)

```plsql
/* CGFK$QRY_MFST_FRAMES_MF_SHAG_F */
PROCEDURE CGFK$QRY_MFST_FRAMES_MF_SHAG_F(
   P_AGNT_ARBC_NAME IN OUT VARCHAR2      /* Value in Item :MFST_FRAMES.AGNT_ARBC_NAME. */
  ,P_SHPG_AGNT_NBR  IN     NUMBER  ) IS  /* Value in Item :MFST_FRAMES.SHPG_AGNT_NBR.  */
/* Query foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT SHAG.AGNT_ARBC_NAME
      FROM   SHPG_AGNTS SHAG
      WHERE  SHAG.SHPG_AGNT_NBR = P_SHPG_AGNT_NBR;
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

### PU CGFK$CHK_MFST_FRAMES_MF_SHAG_F (Procedure, 22 lines)

```plsql
/* CGFK$CHK_MFST_FRAMES_MF_SHAG_F */
PROCEDURE CGFK$CHK_MFST_FRAMES_MF_SHAG_F(
   P_AGNT_ARBC_NAME IN OUT VARCHAR2      /* Value in Item :MFST_FRAMES.AGNT_ARBC_NAME. */
  ,P_SHPG_AGNT_NBR  IN     NUMBER  ) IS  /* Value in Item :MFST_FRAMES.SHPG_AGNT_NBR.  */
/* Validate foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT SHAG.AGNT_ARBC_NAME
      FROM   SHPG_AGNTS SHAG
      WHERE  SHAG.SHPG_AGNT_NBR = P_SHPG_AGNT_NBR;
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

### PU CGUV$CHK_MF_PK (Procedure, 39 lines)

```plsql
/* CGUV$CHK_MF_PK */
PROCEDURE CGUV$CHK_MF_PK(
   P_MFST_DT       IN DATE        /* Item value */
  ,P_MFST_NBR      IN NUMBER      /* Item value */
  ,P_PORT_CD       IN NUMBER      /* Item value */
  ,P_MFST_TYPE     IN NUMBER      /* Item value */
  ,P_SHPG_AGNT_NBR IN NUMBER) IS  /* Item value */
/* Check uniqueness against primary/unique constraint        */
/* Note : NO_DATA_FOUND exception handled by calling trigger */
  CG$DUMMY VARCHAR2(1);
BEGIN
    DECLARE
      CURSOR C IS
        SELECT  '1'
        FROM    MFST_FRAMES
        WHERE   SHPG_AGNT_NBR = P_SHPG_AGNT_NBR
        AND     (MFST_TYPE = P_MFST_TYPE OR
                 (MFST_TYPE IS NULL AND
                 P_MFST_TYPE IS NULL ))
        AND     (PORT_CD = P_PORT_CD OR
                 (PORT_CD IS NULL AND
                 P_PORT_CD IS NULL ))
        AND     (MFST_NBR = P_MFST_NBR OR
                 (MFST_NBR IS NULL AND
                 P_MFST_NBR IS NULL ))
        AND     (MFST_DT = P_MFST_DT OR
                 (MFST_DT IS NULL AND
                 P_MFST_DT IS NULL ));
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

### PU CGFK$CHK_VSSL_PSNGR_STATS_VPSS (Procedure, 28 lines)

```plsql
/* CGFK$CHK_VSSL_PSNGR_STATS_VPSS */
PROCEDURE CGFK$CHK_VSSL_PSNGR_STATS_VPSS(
   P_MFST_NBR  IN NUMBER      /* Value in Item :VSSL_PSNGR_STATS.MFST_NBR.  */
  ,P_PORT_CD   IN NUMBER      /* Value in Item :VSSL_PSNGR_STATS.PORT_CD.   */
  ,P_MFST_TYPE IN NUMBER      /* Value in Item :VSSL_PSNGR_STATS.MFST_TYPE. */
  ,P_MFST_DT   IN DATE  ) IS  /* Value in Item :VSSL_PSNGR_STATS.MFST_DT.   */
/* Validate foreign key value/query lookup data. */
  CG$DUMMY VARCHAR2(1);
BEGIN
  DECLARE
    CURSOR C IS
      SELECT  '1'
      FROM   VSSL_MFSTS
      WHERE  MFST_DT = P_MFST_DT
      AND    MFST_TYPE = P_MFST_TYPE
      AND    PORT_CD = P_PORT_CD
      AND    MFST_NBR = P_MFST_NBR;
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

### PU CGFK$QRY_VSSL_PSNGR_STATS_VPSS (Procedure, 22 lines)

```plsql
/* CGFK$QRY_VSSL_PSNGR_STATS_VPSS */
PROCEDURE CGFK$QRY_VSSL_PSNGR_STATS_VPSS(
   P_CRTY_ARBC_NAME IN OUT VARCHAR2      /* Value in Item :VSSL_PSNGR_STATS.CRTY_ARBC_NAME. */
  ,P_CTRY_CD        IN     NUMBER  ) IS  /* Value in Item :VSSL_PSNGR_STATS.CTRY_CD.        */
/* Query foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT L_CTRY.CRTY_ARBC_NAME
      FROM   COUNTRIES L_CTRY
      WHERE  L_CTRY.CTRY_CD = P_CTRY_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_CRTY_ARBC_NAME;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGFK$CHK_VSSL_PSNGR_STATS_V2 (Procedure, 22 lines)

```plsql
/* CGFK$CHK_VSSL_PSNGR_STATS_V2 */
PROCEDURE CGFK$CHK_VSSL_PSNGR_STATS_V2(
   P_CRTY_ARBC_NAME IN OUT VARCHAR2      /* Value in Item :VSSL_PSNGR_STATS.CRTY_ARBC_NAME. */
  ,P_CTRY_CD        IN     NUMBER  ) IS  /* Value in Item :VSSL_PSNGR_STATS.CTRY_CD.        */
/* Validate foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT L_CTRY.CRTY_ARBC_NAME
      FROM   COUNTRIES L_CTRY
      WHERE  L_CTRY.CTRY_CD = P_CTRY_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_CRTY_ARBC_NAME;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGUV$CHK_VPSS_PK (Procedure, 31 lines)

```plsql
/* CGUV$CHK_VPSS_PK */
PROCEDURE CGUV$CHK_VPSS_PK(
   P_MFST_TYPE IN NUMBER      /* Item value */
  ,P_MFST_DT   IN DATE        /* Item value */
  ,P_MFST_NBR  IN NUMBER      /* Item value */
  ,P_PORT_CD   IN NUMBER      /* Item value */
  ,P_STAT_SEQ  IN NUMBER) IS  /* Item value */
/* Check uniqueness against primary/unique constraint        */
/* Note : NO_DATA_FOUND exception handled by calling trigger */
  CG$DUMMY VARCHAR2(1);
BEGIN
    DECLARE
      CURSOR C IS
        SELECT  '1'
        FROM    VSSL_PSNGR_STATS
        WHERE   STAT_SEQ = P_STAT_SEQ
        AND     PORT_CD = P_PORT_CD
        AND     MFST_NBR = P_MFST_NBR
        AND     MFST_DT = P_MFST_DT
        AND     MFST_TYPE = P_MFST_TYPE;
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

### PU CGUI$GET_NEXT_SEA_ROUTE_ISN_SE (Procedure, 22 lines)

```plsql
/* CGUI$GET_NEXT_SEA_ROUTE_ISN_SE */
PROCEDURE CGUI$GET_NEXT_SEA_ROUTE_ISN_SE(
   P_NEXT_VALUE IN OUT NUMBER) IS  /* Next value from sequence */
/* Value in Item :%s.%s */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT  --SEA_ROUTE_ISN_SEQ.NEXTVAL
      GNRL.GET_SEQUENCE_VALUE (:PARAMETER.P_CURR_PORT_CD,'SEA_ROUTE_ISN_SEQ')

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

### PU CGFK$QRY_MFST_ROUTES_MR_FP_FK (Procedure, 40 lines)

```plsql
/* CGFK$QRY_MFST_ROUTES_MR_FP_FK */
PROCEDURE CGFK$QRY_MFST_ROUTES_MR_FP_FK(
   P_CRTY_ARBC_NAME     IN OUT VARCHAR2      /* Value in Item :MFST_ROUTES.CRTY_ARBC_NAME.     */
  ,P_L_CTRY_CTRY_STATUS IN OUT NUMBER        /* Value in Item :MFST_ROUTES.L_CTRY_CTRY_STATUS. */
  ,P_FP_PORT_ENG_NAME   IN OUT VARCHAR2      /* Value in Item :MFST_ROUTES.FP_PORT_ENG_NAME.   */
  ,P_PORT_TYPE_CD       IN     VARCHAR2      /* Value in Item :MFST_ROUTES.PORT_TYPE_CD.       */
  ,P_CTRY_CD            IN     NUMBER        /* Value in Item :MFST_ROUTES.CTRY_CD.            */
  ,P_FRGN_PORT_CD       IN     VARCHAR2) IS  /* Value in Item :MFST_ROUTES.FRGN_PORT_CD.       */
/* Query foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT FP.PORT_ENG_NAME
            ,L_CTRY.CTRY_STATUS
            ,L_CTRY.CRTY_ARBC_NAME
      FROM   FORIEGN_PORTS FP
            ,COUNTRIES L_CTRY
      WHERE  (FP.PORT_CD = P_FRGN_PORT_CD OR
             (FP.PORT_CD IS NULL AND
              P_FRGN_PORT_CD IS NULL ))
      AND    (FP.CTRY_CD = P_CTRY_CD OR
             (FP.CTRY_CD IS NULL AND
              P_CTRY_CD IS NULL ))
      AND    (FP.PORT_TYPE_CD = P_PORT_TYPE_CD OR
             (FP.PORT_TYPE_CD IS NULL AND
              P_PORT_TYPE_CD IS NULL ))
      AND    L_CTRY.CTRY_CD = FP.CTRY_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_FP_PORT_ENG_NAME
          , P_L_CTRY_CTRY_STATUS
          , P_CRTY_ARBC_NAME;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGFK$CHK_MFST_ROUTES_MR_FP_FK (Procedure, 40 lines)

```plsql
/* CGFK$CHK_MFST_ROUTES_MR_FP_FK */
PROCEDURE CGFK$CHK_MFST_ROUTES_MR_FP_FK(
   P_CRTY_ARBC_NAME     IN OUT VARCHAR2      /* Value in Item :MFST_ROUTES.CRTY_ARBC_NAME.     */
  ,P_L_CTRY_CTRY_STATUS IN OUT NUMBER        /* Value in Item :MFST_ROUTES.L_CTRY_CTRY_STATUS. */
  ,P_FP_PORT_ENG_NAME   IN OUT VARCHAR2      /* Value in Item :MFST_ROUTES.FP_PORT_ENG_NAME.   */
  ,P_PORT_TYPE_CD       IN     VARCHAR2      /* Value in Item :MFST_ROUTES.PORT_TYPE_CD.       */
  ,P_CTRY_CD            IN     NUMBER        /* Value in Item :MFST_ROUTES.CTRY_CD.            */
  ,P_FRGN_PORT_CD       IN     VARCHAR2) IS  /* Value in Item :MFST_ROUTES.FRGN_PORT_CD.       */
/* Validate foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT FP.PORT_ENG_NAME
            ,L_CTRY.CTRY_STATUS
            ,L_CTRY.CRTY_ARBC_NAME
      FROM   FORIEGN_PORTS FP
            ,COUNTRIES L_CTRY
      WHERE  (FP.PORT_CD = P_FRGN_PORT_CD OR
             (FP.PORT_CD IS NULL AND
              P_FRGN_PORT_CD IS NULL ))
      AND    (FP.CTRY_CD = P_CTRY_CD OR
             (FP.CTRY_CD IS NULL AND
              P_CTRY_CD IS NULL ))
      AND    (FP.PORT_TYPE_CD = P_PORT_TYPE_CD OR
             (FP.PORT_TYPE_CD IS NULL AND
              P_PORT_TYPE_CD IS NULL ))
      AND    L_CTRY.CTRY_CD = FP.CTRY_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_FP_PORT_ENG_NAME
          , P_L_CTRY_CTRY_STATUS
          , P_CRTY_ARBC_NAME;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGSF$CLRLU_MFST_ROUTES_MR_FP_F (Procedure, 23 lines)

```plsql
/* CGSF$CLRLU_MFST_ROUTES_MR_FP_F */
PROCEDURE CGSF$CLRLU_MFST_ROUTES_MR_FP_F IS
/* This clears all items associated with the given foreign key. */
BEGIN
  IF (:MFST_ROUTES.CTRY_CD IS NOT NULL) THEN
    :MFST_ROUTES.CTRY_CD := NULL;
  END IF;
  IF (:MFST_ROUTES.FRGN_PORT_CD IS NOT NULL) THEN
    :MFST_ROUTES.FRGN_PORT_CD := NULL;
  END IF;
  IF (:MFST_ROUTES.PORT_TYPE_CD IS NOT NULL) THEN
    :MFST_ROUTES.PORT_TYPE_CD := NULL;
  END IF;
  IF (:MFST_ROUTES.FP_PORT_ENG_NAME IS NOT NULL) THEN
    :MFST_ROUTES.FP_PORT_ENG_NAME := NULL;
  END IF;
  IF (:MFST_ROUTES.L_CTRY_CTRY_STATUS IS NOT NULL) THEN
    :MFST_ROUTES.L_CTRY_CTRY_STATUS := NULL;
  END IF;
  IF (:MFST_ROUTES.CRTY_ARBC_NAME IS NOT NULL) THEN
    :MFST_ROUTES.CRTY_ARBC_NAME := NULL;
  END IF;
END;
```

### PU CGFK$CHK_MFST_PCS_MPC_VMFSTS_F (Procedure, 28 lines)

```plsql
/* CGFK$CHK_MFST_PCS_MPC_VMFSTS_F */
PROCEDURE CGFK$CHK_MFST_PCS_MPC_VMFSTS_F(
   P_MFST_DT   IN DATE        /* Value in Item :MFST_PCS.MFST_DT.   */
  ,P_MFST_NBR  IN NUMBER      /* Value in Item :MFST_PCS.MFST_NBR.  */
  ,P_PORT_CD   IN NUMBER      /* Value in Item :MFST_PCS.PORT_CD.   */
  ,P_MFST_TYPE IN NUMBER) IS  /* Value in Item :MFST_PCS.MFST_TYPE. */
/* Validate foreign key value/query lookup data. */
  CG$DUMMY VARCHAR2(1);
BEGIN
  DECLARE
    CURSOR C IS
      SELECT  '1'
      FROM   VSSL_MFSTS
      WHERE  MFST_TYPE = P_MFST_TYPE
      AND    PORT_CD = P_PORT_CD
      AND    MFST_NBR = P_MFST_NBR
      AND    MFST_DT = P_MFST_DT;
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

### PU CGFK$QRY_MFST_PCS_MPC_PC_FK (Procedure, 22 lines)

```plsql
/* CGFK$QRY_MFST_PCS_MPC_PC_FK */
PROCEDURE CGFK$QRY_MFST_PCS_MPC_PC_FK(
   P_L_PC_PORT_CNTRCTR_ANAME IN OUT VARCHAR2      /* Value in Item :MFST_PCS.L_PC_PORT_CNTRCTR_ANAME. */
  ,P_PORT_CNTRCTR_CD         IN     VARCHAR2) IS  /* Value in Item :MFST_PCS.PORT_CNTRCTR_CD.         */
/* Query foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT L_PC.PORT_CNTRCTR_ANAME
      FROM   PORT_CONTRACTORS L_PC
      WHERE  L_PC.PORT_CNTRCTR_CD = P_PORT_CNTRCTR_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_L_PC_PORT_CNTRCTR_ANAME;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGFK$CHK_MFST_PCS_MPC_PC_FK (Procedure, 22 lines)

```plsql
/* CGFK$CHK_MFST_PCS_MPC_PC_FK */
PROCEDURE CGFK$CHK_MFST_PCS_MPC_PC_FK(
   P_L_PC_PORT_CNTRCTR_ANAME IN OUT VARCHAR2      /* Value in Item :MFST_PCS.L_PC_PORT_CNTRCTR_ANAME. */
  ,P_PORT_CNTRCTR_CD         IN     VARCHAR2) IS  /* Value in Item :MFST_PCS.PORT_CNTRCTR_CD.         */
/* Validate foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT L_PC.PORT_CNTRCTR_ANAME
      FROM   PORT_CONTRACTORS L_PC
      WHERE  L_PC.PORT_CNTRCTR_CD = P_PORT_CNTRCTR_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_L_PC_PORT_CNTRCTR_ANAME;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGUV$CHK_MPC_PK (Procedure, 31 lines)

```plsql
/* CGUV$CHK_MPC_PK */
PROCEDURE CGUV$CHK_MPC_PK(
   P_MFST_TYPE       IN NUMBER        /* Item value */
  ,P_MFST_DT         IN DATE          /* Item value */
  ,P_MFST_NBR        IN NUMBER        /* Item value */
  ,P_PORT_CD         IN NUMBER        /* Item value */
  ,P_PORT_CNTRCTR_CD IN VARCHAR2) IS  /* Item value */
/* Check uniqueness against primary/unique constraint        */
/* Note : NO_DATA_FOUND exception handled by calling trigger */
  CG$DUMMY VARCHAR2(1);
BEGIN
    DECLARE
      CURSOR C IS
        SELECT  '1'
        FROM    MFST_PCS
        WHERE   PORT_CNTRCTR_CD = P_PORT_CNTRCTR_CD
        AND     PORT_CD = P_PORT_CD
        AND     MFST_NBR = P_MFST_NBR
        AND     MFST_DT = P_MFST_DT
        AND     MFST_TYPE = P_MFST_TYPE;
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

### PU CGTE$CHECK_CONSTRAINT_VIO (Function, 80 lines)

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
    IF (constraint_name = 'SVM_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'جمرك التسجيل,رقم المانفيست,تاريخ المانفي' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'VM_UK') THEN
      Des$Form_errors.PUSH('سبق تسجيل مانفيست لنفس الباخرة في نفس اليوم..تأكد من البيانات', 'E', 'OFG', 0);
    ELSIF (constraint_name = 'VM_ARVL_UK') THEN
      Des$Form_errors.PUSH('سبق تسجيل مانفيست لنفس الباخرة في نفس اليوم..تأكد من البيانات', 'E', 'OFG', 0);
    ELSIF (constraint_name = 'SHAG_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'رقم وكيل الشحن' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'SHAG_UK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', '' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'SDP_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'رمز المنفذ' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'SDP_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'رمز المنفذ' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'SHP_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'جمرك التسجيل,رمز الباخرة' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'SHP_UK') THEN
      Des$Form_errors.PUSH('لا يمكن اضافة باخرة بنفس الاسم و الجنسية أكثر من مرة', 'E', 'OFG', 0);
    ELSIF (constraint_name = 'CTRY_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'رمز الدولة' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'MF_PK') THEN
      Des$Form_errors.PUSH('لا يمكن ادراج اكثر من سجل لنفس وكيل الشحن', 'E', 'OFG', 0);
    ELSIF (constraint_name = 'SHAG_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'رقم وكيل الشحن' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'SHAG_UK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', '' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'VPSS_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'مسلسل,رمز الجمرك,رقم المانفيست,تاريخ الم' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'CTRY_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', '' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'MR_PK') THEN
      Des$Form_errors.PUSH('لا يمكن اضافة الميناء أكثر من مرة بنفس الترتيب', 'E', 'OFG', 0);
    ELSIF (constraint_name = 'FP_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'جمرك المسار,الدولة,نوع المنفذ' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'CTRY_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'رمز الدولة' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'MPC_PK') THEN
      Des$Form_errors.PUSH('خطأ في بيانات شركة التفريغ', 'E', 'OFG', 0);
    ELSIF (constraint_name = 'PC_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'رمز الشركة المتعهدة' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'PC_UK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', '' ), 'E', 'OFG', 6);
    ELSE
      Des$Form_errors.PUSH(P_SERVER_MSG, 'I', 'OFG', 0);
    END IF;
  ELSIF (P_SERVER_ERR = 2290) THEN
    IF (constraint_name = 'BL_CNT') THEN
      Des$Form_errors.PUSH('يجب أن يكون مجموع البوالص أكبر من الصفر', 'E', 'OFG', 0);
      Des$Form_errors.RAISE_FAILURE;
    ELSE
      Des$Form_errors.PUSH(P_SERVER_MSG, 'I', 'OFG', 0);
    END IF;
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

### PU CGLY$GET_RELATED_CANVASES (Procedure, 19 lines)

```plsql
/* CGLY$GET_RELATED_CANVASES */
PROCEDURE CGLY$GET_RELATED_CANVASES(
   P_CURRENT_CANVAS IN OUT VARCHAR2      /* Current canvas */
  ,P_BASE_CANVAS    IN OUT VARCHAR2) IS  /* Base canvas    */
/* Find the canvases associated with the current canvas and record which */
/* base canvas is displayed in each window                               */
BEGIN
  IF ( P_CURRENT_CANVAS = 'CG$TAB_1') THEN
    P_CURRENT_CANVAS := 'CG$PAGE_1';
  END IF;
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

### PU CGLY$RAISE_CANVAS (Procedure, 11 lines)

```plsql
/* CGLY$RAISE_CANVAS */
PROCEDURE CGLY$RAISE_CANVAS(
   P_CANVAS IN VARCHAR2) IS  /* Current canvas */
/* Raise the current canvas, plus any dependant canvases to the top */
BEGIN
  set_view_property(P_CANVAS, VISIBLE, PROPERTY_ON);
  IF ( P_CANVAS = 'CG$PAGE_1') THEN
    set_view_property('CG$TAB_1', VISIBLE, PROPERTY_ON);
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

### PU UPDT_UNLD_DT (Procedure, 27 lines)

```plsql
PROCEDURE UPDT_UNLD_DT IS

BEGIN


	IF :VSSL_MFSTS.DPTR_DT IS NOT NULL THEN
		--STR.DISPALERT('سبق تعديل تاريخ التفريغ و لايمكن تعديله مره أخرى','ERROR');
		--STR.DISPARBMSG(18,50,'ERROR');
		--RAISE FORM_TRIGGER_FAILURE; --yasser hassan
		
		null;
	ELSE
		INTRFACE.MAKE_BLOCK_FULL_OPERATION('VSSL_MFSTS',FALSE,TRUE,FALSE);
		INTRFACE.MAKE_FIELD_ENTRABLE('VSSL_MFSTS.UNLD_DT' ,TRUE);
		INTRFACE.MAKE_FIELD_ENTRABLE('VSSL_MFSTS.ARRVL_DT',TRUE);
		
		:GLOBAL.ADD_UNLD_CHNG_ACTVTY := 1;
		:GLOBAL.ORG_UNLD_DT := :VSSL_MFSTS.UNLD_DT;
		:VSSL_MFSTS.DPTR_DT := :VSSL_MFSTS.UNLD_DT;

		INTRFACE.MAKE_FIELD_ENTRABLE('VSSL_MFSTS.SHPG_AGNT_NBR', FALSE);
		INTRFACE.MAKE_FIELD_ENTRABLE('VSSL_MFSTS.SHIP_CD'      , FALSE);
		INTRFACE.MAKE_FIELD_ENTRABLE('VSSL_MFSTS.VYG_NBR'      , FALSE);

	END IF;

END;
```

### PU UPDT_DPTR_DT (Procedure, 26 lines)

```plsql
PROCEDURE UPDT_DPTR_DT IS
BEGIN



	IF :VSSL_MFSTS.UNLD_DT IS NOT NULL
	THEN
		--STR.DISPALERT('سبق تعديل تاريخ الابحار و لايمكن تعديله مره أخرى','ERROR');
		STR.DISPARBMSG(18,323,'ERROR');
		RAISE FORM_TRIGGER_FAILURE;
	ELSE

		INTRFACE.MAKE_BLOCK_FULL_OPERATION('VSSL_MFSTS',FALSE,TRUE,FALSE);
		INTRFACE.MAKE_FIELD_ENTRABLE('VSSL_MFSTS.DPTR_DT',TRUE);
		INTRFACE.MAKE_FIELD_ENTRABLE('VSSL_MFSTS.ARRVL_DT',TRUE);
		:GLOBAL.ADD_DPTR_CHNG_ACTVTY := 1;
		:GLOBAL.ORG_DPTR_DT := :VSSL_MFSTS.DPTR_DT;
		:VSSL_MFSTS.UNLD_DT := :VSSL_MFSTS.DPTR_DT;

		INTRFACE.MAKE_FIELD_ENTRABLE('VSSL_MFSTS.SHPG_AGNT_NBR',FALSE);
		INTRFACE.MAKE_FIELD_ENTRABLE('VSSL_MFSTS.SHIP_CD' ,FALSE);
		INTRFACE.MAKE_FIELD_ENTRABLE('VSSL_MFSTS.VYG_NBR',FALSE);

	END IF;

END;
```

### PU UPDATE_BLS (Procedure, 89 lines)

```plsql
PROCEDURE UPDATE_BLS IS
BEGIN
	UPDATE VSSL_BLS VB
	SET BL_UNLD_DT = :VSSL_MFSTS.UNLD_DT
	WHERE PORT_CD  = :VSSL_MFSTS.PORT_CD
	AND MFST_TYPE  = :VSSL_MFSTS.MFST_TYPE
	AND MFST_NBR   = :VSSL_MFSTS.MFST_NBR
	AND MFST_DT    = :VSSL_MFSTS.MFST_DT
	AND DEST_PORT_CD IS NULL
	AND NOT EXISTS
	(

		SELECT 1 FROM
		(
			SELECT SDI.PORT_CD,SDI.MFST_TYPE,SDI.MFST_NBR,SDI.MFST_DT,SDI.BL_SEQ
			FROM SEA_DLVY_ITEMS SDI,SEA_DLVY_ORDERS SDO,DECLARATIONS DC,DCLTN_DLVY_STRGS DDS,DCLTN_STRGS DS
			WHERE
			SDI.MFST_PORT_CD = :VSSL_MFSTS.PORT_CD AND
			SDI.MFST_TYPE = :VSSL_MFSTS.MFST_TYPE AND
			SDI.MFST_NBR = :VSSL_MFSTS.MFST_NBR AND
			SDI.MFST_DT = :VSSL_MFSTS.MFST_DT AND
			SDO.PORT_CD = SDI.PORT_CD AND
			SDO.SHPG_AGNT_NBR = SDI.SHPG_AGNT_NBR AND
			SDO.DO_NBR = SDI.DO_NBR AND
			SDO.DO_ISS_DT = SDI.DO_ISS_DT AND
			DDS.PORT_CD = SDO.PORT_CD AND
			DDS.SEA_SHPG_AGNT_NBR = SDO.SHPG_AGNT_NBR AND
			DDS.SEA_DLVY_NBR = SDO.DO_NBR AND
			DDS.SEA_DLVY_DT = SDO.DO_ISS_DT AND
			DS.PORT_CD = DDS.PORT_CD AND
			DS.DCLTN_ISN = DDS.DCLTN_ISN AND
			DS.STRG_SEQ = DDS.STRG_SEQ AND
			DS.PMNT_TYPE = 1 AND
			DC.PORT_CD = SDO.PORT_CD AND
			DC.DCLTN_ISN = SDO.DCLTN_ISN AND
			DC.DCLTN_STA_CD IN (5,9)

/********************************************************************************************
--Start Commented Temporary By A.Hassan 25-10-2007 to solve the Slow problem in JIS and KAS
			UNION
			SELECT SDI.PORT_CD,SDI.MFST_TYPE,SDI.MFST_NBR,SDI.MFST_DT,SDI.BL_SEQ
			FROM SEA_DLVY_ITEMS SDI,SEA_DLVY_ORDERS SDO,COLL_ORDERS CO,DCLTN_DLVY_STRGS DDS,DCLTN_STRGS DS
			WHERE
			SDI.MFST_PORT_CD = :VSSL_MFSTS.PORT_CD AND
			SDI.MFST_TYPE = :VSSL_MFSTS.MFST_TYPE AND
			SDI.MFST_NBR = :VSSL_MFSTS.MFST_NBR AND
			SDI.MFST_DT = :VSSL_MFSTS.MFST_DT AND
			SDO.PORT_CD = SDI.PORT_CD AND
			SDO.SHPG_AGNT_NBR = SDI.SHPG_AGNT_NBR AND
			SDO.DO_NBR = SDI.DO_NBR AND
			SDO.DO_ISS_DT = SDI.DO_ISS_DT AND
			DDS.PORT_CD = SDO.PORT_CD AND
			DDS.SEA_SHPG_AGNT_NBR = SDO.SHPG_AGNT_NBR AND
			DDS.SEA_DLVY_NBR = SDO.DO_NBR AND
			DDS.SEA_DLVY_DT = SDO.DO_ISS_DT AND
			DS.PORT_CD = DDS.PORT_CD AND
			DS.DCLTN_ISN = DDS.DCLTN_ISN AND
			DS.STRG_SEQ = DDS.STRG_SEQ AND
			DS.PMNT_TYPE <> 1 AND
			CO.PORT_CD = SDO.PORT_CD AND
			CO.DCLTN_ISN = SDO.DCLTN_ISN AND
			CO.COLL_ORDR_CTGRY = 9 AND
			CO.COLL_ORDR_TYPE = 2 AND
			CO.COLL_ORDR_STA IN (2,3)

-- End Commented Temporary BY A.Hassan 25-10-2007 TO solve the Slow problem IN JIS AND KAS
*******************************************************************************************/

			UNION
			SELECT BSF.PORT_CD,BSF.MFST_TYPE,BSF.MFST_NBR,BSF.MFST_DT,BSF.BL_SEQ
			FROM BL_STRG_FEES BSF,LOAD_PERMITS LP
			WHERE
			BSF.PORT_CD = :VSSL_MFSTS.PORT_CD AND
			BSF.MFST_TYPE = :VSSL_MFSTS.MFST_TYPE AND
			BSF.MFST_NBR = :VSSL_MFSTS.MFST_NBR AND
			BSF.MFST_DT = :VSSL_MFSTS.MFST_DT AND
			BSF.STRG_FEES > 0 AND
			BSF.PORT_CD = LP.PORT_CD AND
			BSF.PERMIT_NBR = LP.PERMIT_NBR AND
			BSF.PERMIT_DT = LP.PERMIT_DT AND
			LP.PYMT_STA_CD IN (3,4)
		) T
		WHERE T.PORT_CD = VB.PORT_CD
		AND T.MFST_TYPE = VB.MFST_TYPE
		AND T.MFST_NBR = VB.MFST_NBR
		AND T.MFST_DT = VB.MFST_DT
		AND T.BL_SEQ = VB.BL_SEQ
	);
END;
```

### PU SET_DFLTS (Procedure, 35 lines)

```plsql
PROCEDURE SET_DFLTS IS
BEGIN
IF :PARAMETER.P_CURR_PORT_CD <> 34
THEN
 :VSSL_MFSTS.PORT_CD := :PARAMETER.P_CURR_PORT_CD;

  SELECT PORT_NAME INTO :PORT_NAME FROM SD_PORTS
  WHERE PORT_CD = :VSSL_MFSTS.PORT_CD;
END IF;

 :VSSL_MFSTS.MFST_TYPE := :PARAMETER.P_MFST_TYPE;
 IF :PARAMETER.P_SHPG_AGNT_NBR IS NOT NULL THEN
  :VSSL_MFSTS.SHPG_AGNT_NBR := :PARAMETER.P_SHPG_AGNT_NBR;
  SELECT AGNT_ARBC_NAME INTO :VSSL_MFSTS.AGNT_ARBC_NAME
  FROM SHPG_AGNTS
  WHERE SHPG_AGNT_NBR = :VSSL_MFSTS.SHPG_AGNT_NBR;
  INTRFACE.MAKE_FIELD_ENTRABLE('VSSL_MFSTS.SHPG_AGNT_NBR',FALSE);
 END IF;


:VSSL_MFSTS.MFST_DT := HIJDATE.Cur_Hij_Date;
SELECT SYSDATE INTO :VSSL_MFSTS.MFST_G_DT FROM DUAL;
IF :VSSL_MFSTS.MFST_TYPE IN (2,3,5)
THEN
	:MFST_YEAR := TO_NUMBER(TO_CHAR(:VSSL_MFSTS.MFST_G_DT, 'YYYY'));
ELSE
	:MFST_YEAR := TO_NUMBER(TO_CHAR(:VSSL_MFSTS.MFST_DT, 'YYYY'));
END IF;



EXCEPTION
	WHEN NO_DATA_FOUND THEN NULL;

END;
```

### PU SEA_SHPMT_SCREEN (Package Body, 120 lines)

```plsql
PACKAGE BODY SEA_SHPMT_SCREEN IS

PROCEDURE ADD_SEA_BILL_PENALTY_AGNT(V_PORT_CD IN NUMBER,V_MFST_NBR IN NUMBER,V_MFST_DT IN DATE,V_MFST_TYPE IN NUMBER,V_SHPG_AGNT_NBR IN NUMBER,V_PENALTY_NBR OUT NUMBER,V_PENALTY_DATE OUT DATE,ERROR_MSG OUT VARCHAR2) IS
    FSC_DT              DATE;
    --V_PENALTY_DATE      DATE := HIJDATE_DB.Cur_Hij_Date;
   -- V_PENALTY_NBR       NUMBER;
    V_BL_SEQ            NUMBER;
    V_PENALTY_DTLS_SEQ  NUMBER;
    V_PENALTY_ITEM_TYPE NUMBER := 4;
    V_PENALTY_TYPE      NUMBER := 10;
    V_STATUS            NUMBER := 10;
    V_AMT               NUMBER := 500;
    V_SUSPEND           NUMBER := 1;
    V_PRSN_TYPE         NUMBER := 3;
    V_NOTE              VARCHAR2(200) := 'قبول بوالص زياده';
    PKEY                VARCHAR2(2000);
    V_TERMINAL          VARCHAR2(15);

    V_RET 			VARCHAR2 (4000) := NULL;
    V_MSG 			VARCHAR2 (4000) := NULL;
    CR_LR        		VARCHAR2(5) := CHR(13) || CHR(10);
    V_FLASH_ALERT 	NUMBER ;

BEGIN

	V_PENALTY_DATE      := HIJDATE_DB.Cur_Hij_Date;
    --SELECT SYS_CONTEXT('USERENV','TERMINAL') INTO V_TERMINAL FROM DUAL;

    FSC_DT := REVENUE.GET_FISCAL_YEAR_START(HIJDATE_DB.Cur_Hij_Date, ERROR_MSG);
    IF FSC_DT IS NULL THEN
        ERROR_MSG := 'خطأ في احتساب بداية السنة المالية';
        RETURN;
    END IF;


   SELECT NVL(MAX (PENALTY_NBR),0) + 1 INTO V_PENALTY_NBR
   FROM 	PENALTIES
   WHERE 	PORT_CD = V_PORT_CD
   AND   	TO_CHAR(PENALTIES.PENALTY_DATE , 'YYYYMMMI') >= TO_CHAR(FSC_DT, 'YYYYMMMI');

   SELECT NVL(MIN(BL_SEQ),0) INTO V_BL_SEQ FROM VSSL_BLS
   WHERE  PORT_CD   = V_PORT_CD
   AND    MFST_TYPE = V_MFST_TYPE
   AND    MFST_NBR  = V_MFST_NBR
   AND    MFST_DT   = V_MFST_DT
   AND    SHPG_AGNT_NBR = V_SHPG_AGNT_NBR
   AND    BL_STG_CD   = 4
   ;


   IF V_BL_SEQ = 0 THEN
        ERROR_MSG := 'توجد مشكله بتحديد البوليصه الخاصه لوكيل الشحن';
        RETURN;
   END IF;

   INSERT INTO PENALTIES ( PORT_CD, PENALTY_NBR, PENALTY_DATE, PENALTY_TYPE, STATUS, AMT, SUSPEND,
   PRSN_TYPE,SHPG_AGNT_NBR,NOTE) VALUES
   (V_PORT_CD,V_PENALTY_NBR,V_PENALTY_DATE,V_PENALTY_TYPE,V_STATUS,V_AMT,V_SUSPEND,
   V_PRSN_TYPE,V_SHPG_AGNT_NBR,V_NOTE)
   ;


   PKEY := V_PORT_CD||'!'|| V_PENALTY_NBR||'!'|| TO_CHAR(V_PENALTY_DATE, 'YYYY-MM-MI');

    IF NOT ACTIVITY.ADD_ACTIVITY(34,1,1,PKEY) THEN
    	ERROR_MSG := 'خطأ في تسحيل نشاط الغرامات لقبول بوالص زياده';
      RETURN;
     END IF;

    SELECT  NVL(MAX (SEQ),0) + 1 INTO V_PENALTY_DTLS_SEQ
    FROM    PENALTY_DTLS
    WHERE	PORT_CD      = V_PORT_CD
    AND     PENALTY_NBR  = V_PENALTY_NBR
    AND     PENALTY_DATE = V_PENALTY_DATE
    ;


    INSERT INTO PENALTY_DTLS ( PORT_CD, PENALTY_NBR, PENALTY_DATE, SEQ,
    SEA_MFST_PORT_CD, SEA_MFST_TYPE, SEA_MFST_NBR, SEA_MFST_DT, SEA_BL_SEQ,PENALTY_ITEM_TYPE,REASON ) VALUES
    (V_PORT_CD,V_PENALTY_NBR,V_PENALTY_DATE,V_PENALTY_DTLS_SEQ,
    V_PORT_CD,V_MFST_TYPE,V_MFST_NBR,V_MFST_DT,V_BL_SEQ,V_PENALTY_ITEM_TYPE,'قبول البوالص الزياده')
    ;

    COMMIT;

END ADD_SEA_BILL_PENALTY_AGNT;

-- ------------------------------------------------------------------------------------------------------------

PROCEDURE ADD_SEA_BILL_PENALTY(V_PORT_CD IN NUMBER,V_MFST_NBR IN NUMBER,V_MFST_DT IN DATE,V_MFST_TYPE IN NUMBER,V_PENALTY_NBR OUT NUMBER,V_PENALTY_DATE OUT DATE,ERROR_MSG OUT VARCHAR2) IS
    CURSOR AGNT IS
    SELECT SHPG_AGNT_NBR FROM MFST_FRAMES
    WHERE  PORT_CD   = V_PORT_CD
    AND    MFST_TYPE = V_MFST_TYPE
    AND    MFST_NBR  = V_MFST_NBR
    AND    MFST_DT   = V_MFST_DT
    AND EXISTS
       (SELECT * FROM VSSL_BLS
   WHERE  VSSL_BLS.PORT_CD   = V_PORT_CD
   AND    VSSL_BLS.MFST_TYPE = V_MFST_TYPE
   AND    VSSL_BLS.MFST_NBR  = V_MFST_NBR
   AND    VSSL_BLS.MFST_DT   = V_MFST_DT
   AND    VSSL_BLS.SHPG_AGNT_NBR = MFST_FRAMES.SHPG_AGNT_NBR
   AND    BL_STG_CD   = 4)

    ;

BEGIN

    FOR I IN AGNT LOOP
        ADD_SEA_BILL_PENALTY_AGNT(V_PORT_CD,V_MFST_NBR,V_MFST_DT,V_MFST_TYPE,I.SHPG_AGNT_NBR,V_PENALTY_NBR,V_PENALTY_DATE,ERROR_MSG);

        IF ERROR_MSG IS NOT NULL THEN
         RETURN;
        END IF;
    END LOOP;

END ADD_SEA_BILL_PENALTY;

END;
```

### PU SEA_SHPMT_SCREEN (Package Spec, 4 lines)

```plsql
PACKAGE SEA_SHPMT_SCREEN IS
  PROCEDURE ADD_SEA_BILL_PENALTY_AGNT(V_PORT_CD IN NUMBER,V_MFST_NBR IN NUMBER,V_MFST_DT IN DATE,V_MFST_TYPE IN NUMBER,V_SHPG_AGNT_NBR IN NUMBER,V_PENALTY_NBR OUT NUMBER,V_PENALTY_DATE OUT DATE,ERROR_MSG OUT VARCHAR2);
  PROCEDURE ADD_SEA_BILL_PENALTY(V_PORT_CD IN NUMBER,V_MFST_NBR IN NUMBER,V_MFST_DT IN DATE,V_MFST_TYPE IN NUMBER,V_PENALTY_NBR OUT NUMBER,V_PENALTY_DATE OUT DATE,ERROR_MSG OUT VARCHAR2);
END;
```

### PU RESET_ITEMS (Procedure, 20 lines)

```plsql
PROCEDURE RESET_ITEMS(CURR_BLK VARCHAR2,PROP NUMBER) IS
 POS NUMBER;
 CURR_ITEM VARCHAR2(100);
BEGIN
 WHILE TRUE LOOP
  POS := INSTR(:PARAMETER.RESET_ITEMS,',');
  IF POS = 0 OR POS IS NULL THEN
   RETURN;
  END IF;
  CURR_ITEM := CURR_BLK || '.' || SUBSTR(:PARAMETER.RESET_ITEMS,1,POS-1);
  :PARAMETER.RESET_ITEMS := SUBSTR(:PARAMETER.RESET_ITEMS,POS+1);
  IF NOT ID_NULL(FIND_ITEM(CURR_ITEM)) THEN
   IF GET_ITEM_PROPERTY(CURR_ITEM,PROP) = 'TRUE' THEN
    SET_ITEM_PROPERTY(CURR_ITEM,PROP,PROPERTY_FALSE);
   ELSE
    SET_ITEM_PROPERTY(CURR_ITEM,PROP,PROPERTY_TRUE);
   END IF;
  END IF;
 END LOOP;
END;
```

### PU RESET_BLOCKS (Procedure, 18 lines)

```plsql
PROCEDURE RESET_BLOCKS IS
 POS NUMBER;
 CURR_BLK VARCHAR2(100);
BEGIN
 WHILE TRUE LOOP
  POS := INSTR(:PARAMETER.RESET_BLOCKS,',');
  IF POS = 0 OR POS IS NULL THEN
   RETURN;
  END IF;
  CURR_BLK := SUBSTR(:PARAMETER.RESET_BLOCKS,1,POS-1);
  :PARAMETER.RESET_BLOCKS := SUBSTR(:PARAMETER.RESET_BLOCKS,POS+1);
  IF GET_BLOCK_PROPERTY(CURR_BLK,UPDATE_ALLOWED) = 'TRUE' THEN
   SET_BLOCK_PROPERTY(CURR_BLK,UPDATE_ALLOWED,PROPERTY_FALSE);
  ELSE
   SET_BLOCK_PROPERTY(CURR_BLK,UPDATE_ALLOWED,PROPERTY_TRUE);
  END IF;
 END LOOP;
END;
```

### PU OPEN_STATUS_FRM (Procedure, 20 lines)

```plsql
PROCEDURE OPEN_STATUS_FRM IS
MSG_LVL NUMBER;
RET NUMBER;
   pl_id   ParamList;
   P_SYS_ID   NUMBER ;
 BEGIN


pl_id := Get_Parameter_List('TMPLT_MOD_CALL');
IF Id_Null(pl_id) THEN
       ret := Str.Dispalert('Error FIND parameter list TMPLT_MOD_CALL', 'SYSTEM_ERROR');
       RAISE Form_Trigger_Failure;
END IF;


Add_Parameter(pl_id, 'P_MFST_PORT_CD', TEXT_PARAMETER, :VSSL_MFSTS.PORT_CD);
Add_Parameter(pl_id, 'P_MFST_NBR', TEXT_PARAMETER, :VSSL_MFSTS.MFST_NBR);
Add_Parameter(pl_id, 'P_MFST_DT', TEXT_PARAMETER, :VSSL_MFSTS.MFST_DT);
Add_Parameter(pl_id, 'P_MFST_TYPE', TEXT_PARAMETER, :VSSL_MFSTS.MFST_TYPE);
 END;
```

### PU OPEN_SHIPS_FRM (Procedure, 40 lines)

```plsql
PROCEDURE OPEN_SHIPS_FRM IS
RET NUMBER;
   pl_id   ParamList;
   P_SYS_ID   NUMBER ;
 BEGIN
   pl_id := Get_Parameter_List('VSSL_SHIPS');
   IF Id_Null(pl_id) THEN
     pl_id := Create_Parameter_List('VSSL_SHIPS');
     IF Id_Null(pl_id) THEN
       ret := Str.Dispalert('Error creating parameter list LOV_VSSL_SHIPS', 'SYSTEM_ERROR');
       RAISE Form_Trigger_Failure;
     END IF;

	SELECT SYSOBJ_ID
	INTO   P_SYS_ID
	FROM  SC_SYSTEM_OBJECTS
	WHERE SYS_OS_FILE_NAME = 'SPSS1100';


   -- Add_Parameter(pl_id, 'WINDOW_TITLE ', TEXT_PARAMETER,'صيانة بيانات البواخر');
   Add_Parameter(pl_id, 'P_CURR_PORT_CD', TEXT_PARAMETER, :VSSL_MFSTS.PORT_CD);
   add_parameter(pl_id,'P_USER_ID',text_parameter,(:PARAMETER.P_USER_ID ));
   add_parameter(pl_id,'P_GROUP_CD',text_parameter,(:PARAMETER.P_GROUP_CD));
   add_parameter(pl_id,'P_MODULE_ID',text_parameter,(P_SYS_ID));


   CALL_FORM('SPSS1100.fmx ',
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

### PU OPEN_PERMITS_FRM (Procedure, 21 lines)

```plsql
PROCEDURE OPEN_PERMITS_FRM IS
  pl_id   ParamList;
   P_SYS_ID   NUMBER ;
 BEGIN


pl_id := Get_Parameter_List('TMPLT_MOD_CALL');
IF Id_Null(pl_id) THEN
       Str.Dispalert('Error FIND parameter list TMPLT_MOD_CALL', 'SYSTEM_ERROR');
       RAISE Form_Trigger_Failure;
END IF;


Add_Parameter(pl_id, 'P_MFST_PORT_CD', TEXT_PARAMETER, :VSSL_MFSTS.PORT_CD);
Add_Parameter(pl_id, 'P_MFST_NBR', TEXT_PARAMETER, :VSSL_MFSTS.MFST_NBR);
Add_Parameter(pl_id, 'P_MFST_TYPE', TEXT_PARAMETER, :VSSL_MFSTS.MFST_TYPE);

Add_Parameter(pl_id, 'P_MFST_DT', TEXT_PARAMETER, :VSSL_MFSTS.MFST_DT);
--Add_Parameter(pl_id, 'P_MFST_STAT', TEXT_PARAMETER, :VSSL_MFSTS.MFST_STG_CD);

END;
```

### PU OPEN_MFST_DTLS_FRM (Procedure, 24 lines)

```plsql
PROCEDURE OPEN_MFST_DTLS_FRM IS
MSG_LVL NUMBER;
RET NUMBER;
   pl_id   ParamList;
   P_SYS_ID   NUMBER ;
 BEGIN


pl_id := Get_Parameter_List('TMPLT_MOD_CALL');
IF Id_Null(pl_id) THEN
       ret := Str.Dispalert('Error FIND parameter list TMPLT_MOD_CALL', 'SYSTEM_ERROR');
       RAISE Form_Trigger_Failure;
END IF;


Add_Parameter(pl_id, 'P_MFST_PORT_CD', TEXT_PARAMETER, :VSSL_MFSTS.PORT_CD);
-- Start by A.Hassan
--Add_Parameter(pl_id, 'P_MFST_TYPE', TEXT_PARAMETER, :VSSL_MFSTS.MFST_TYPE);
-- End by A.Hassan
Add_Parameter(pl_id, 'P_MFST_NBR', TEXT_PARAMETER, :VSSL_MFSTS.MFST_NBR);
Add_Parameter(pl_id, 'P_MFST_DT', TEXT_PARAMETER, :VSSL_MFSTS.MFST_DT);
Add_Parameter(pl_id, 'P_MFST_STAT', TEXT_PARAMETER, :VSSL_MFSTS.MFST_STG_CD);

 END;
```

### PU EXEC_FUNS (Procedure, 755 lines)

```plsql
PROCEDURE exec_funs(f_code IN VARCHAR2) IS
	actv_ret BOOLEAN;
	PKEY     VARCHAR2(200);
	MESSAGE_LEVEL NUMBER := :SYSTEM.MESSAGE_LEVEL;
	TOT_FRAME_CNTNRS NUMBER;
 PL_ID PARAMLIST;
 PL_NAME VARCHAR2(100) := 'TMPLT_MOD_CALL';
 ALERT_RET NUMBER;
 ERROR_MSG VARCHAR2(1000);
 INVALID_BLS VARCHAR2(10000);
CURR_BLOCK VARCHAR2(100);
V_VAR_VALUE					VARCHAR2(200);

V_PENALTY_NBR NUMBER;
V_PENALTY_DATE DATE;

BEGIN
IF	(F_CODE) = 'CD5_TRNFR2AGNT'
THEN
	IF :VSSL_MFSTS.EDI_STA_CD = 4 THEN
		--STR.DISPALERT('لا يمكن تنفيذ العملية لأن المانفيست في حالة انتظار إجراءات','ERROR');
		STR.DISPARBMSG(18,371,'ERROR');
		RAISE FORM_TRIGGER_FAILURE;
	END IF;
	:SYSTEM.MESSAGE_LEVEL := 25;
	IF CHK_FRAME_EXIST OR :VSSL_MFSTS.MFST_TYPE = 5
	THEN
		PKEY := :VSSL_MFSTS.PORT_CD || '!' || :VSSL_MFSTS.MFST_TYPE || '!' || :VSSL_MFSTS.MFST_NBR|| '!' || :VSSL_MFSTS.MFST_DT;
		actv_ret := activity.ADD_ACTIVITY(18, 1,2, PKEY);
		IF  actv_ret = FALSE THEN
		    :SYSTEM.MESSAGE_LEVEL := MESSAGE_LEVEL;
		    RAISE form_trigger_failure;
		END IF;
		INTRFACE.MAKE_BLOCK_FULL_OPERATION('VSSL_MFSTS',FALSE,TRUE,FALSE);
		CHNG_MFST_STG(2);
	ELSE
		--STR.DISPALERT('لا يمكن التحويل للوكيل قبل ادخال سطر واحد على الأقل في محتويات المانفيست','ERROR');
		STR.DISPARBMSG(18,55,'ERROR');
            :SYSTEM.MESSAGE_LEVEL := MESSAGE_LEVEL;
		RAISE FORM_TRIGGER_FAILURE;
	END IF;
	:SYSTEM.MESSAGE_LEVEL := MESSAGE_LEVEL;
-----------------------------------------------------
ELSIF	(F_CODE) = 'CD10_TRNFR2REVIEW'
THEN
	IF :VSSL_MFSTS.EDI_STA_CD = 4 THEN
		--STR.DISPALERT('لا يمكن تنفيذ العملية لأن المانفيست في حالة انتظار إجراءات','ERROR');
		STR.DISPARBMSG(18,371,'ERROR');
		RAISE FORM_TRIGGER_FAILURE;
	END IF;
	:SYSTEM.MESSAGE_LEVEL := 25;
	IF SEA_SHPMT.REVIEW_MFST_DATA(:VSSL_MFSTS.PORT_CD ,:VSSL_MFSTS.MFST_NBR ,
				:VSSL_MFSTS.MFST_DT ,:VSSL_MFSTS.MFST_TYPE,ERROR_MSG) = 1
		OR :VSSL_MFSTS.MFST_TYPE = 5
	THEN
		IF :VSSL_MFSTS.MFST_TYPE = 5 THEN
			IF CHK_LOAD_PERMITS = FALSE THEN
				--STR.DISPALERT(' لا يمكن العرض على الجمرك','ERROR');
				STR.DISPARBMSG(18,324,'ERROR');
				:SYSTEM.MESSAGE_LEVEL := MESSAGE_LEVEL;
				RAISE FORM_TRIGGER_FAILURE;
			END IF;
			UPDATE LOAD_PERMITS SET PYMT_STA_CD = 1
			WHERE PORT_CD = :VSSL_MFSTS.PORT_CD AND MFST_TYPE = :VSSL_MFSTS.MFST_TYPE AND
			      MFST_NBR = :VSSL_MFSTS.MFST_NBR AND MFST_DT = :VSSL_MFSTS.MFST_DT AND
                        PYMT_STA_CD = 0;
		END IF;
		PKEY := :VSSL_MFSTS.PORT_CD || '!' || :VSSL_MFSTS.MFST_TYPE || '!' || :VSSL_MFSTS.MFST_NBR|| '!' || :VSSL_MFSTS.MFST_DT;
		actv_ret := activity.ADD_ACTIVITY(18, 1,4, PKEY);
		IF  actv_ret = FALSE THEN
		    :SYSTEM.MESSAGE_LEVEL := MESSAGE_LEVEL;
		    RAISE form_trigger_failure;
		END IF;
		INTRFACE.MAKE_BLOCK_FULL_OPERATION('VSSL_MFSTS',FALSE,TRUE,FALSE);
		CHNG_MFST_STG(4);
	ELSE
		--STR.DISPALERT('لا يمكن التحويل للمراجعة قبل اتمام مراجعة بيانات المانفيست','ERROR');
		STR.DISPARBMSG(18,60,'ERROR');
		CALL_MFST_ERRS_LOV;
		:SYSTEM.MESSAGE_LEVEL := MESSAGE_LEVEL;
		RAISE FORM_TRIGGER_FAILURE;
	END IF;
	:SYSTEM.MESSAGE_LEVEL := MESSAGE_LEVEL;
-----------------------------------------------------
ELSIF	(F_CODE) = 'CD15_BACK2AGNT'
THEN
	IF :VSSL_MFSTS.EDI_STA_CD = 4 THEN
		--STR.DISPALERT('لا يمكن تنفيذ العملية لأن المانفيست في حالة انتظار إجراءات','ERROR');
		STR.DISPARBMSG(18,371,'ERROR');
		RAISE FORM_TRIGGER_FAILURE;
	END IF;
	:SYSTEM.MESSAGE_LEVEL := 25;
	PKEY := :VSSL_MFSTS.PORT_CD || '!' || :VSSL_MFSTS.MFST_TYPE || '!' || :VSSL_MFSTS.MFST_NBR|| '!' || :VSSL_MFSTS.MFST_DT;
	actv_ret := activity.ADD_ACTIVITY(18, 1,3, PKEY);
	IF  actv_ret = FALSE THEN
	    :SYSTEM.MESSAGE_LEVEL := MESSAGE_LEVEL;
	    RAISE form_trigger_failure;
	END IF;
	INTRFACE.MAKE_BLOCK_FULL_OPERATION('VSSL_MFSTS',FALSE,TRUE,FALSE);
	CHNG_MFST_STG(3);
	:SYSTEM.MESSAGE_LEVEL := MESSAGE_LEVEL;

-----------------------------------------------------
ELSIF	(F_CODE) = 'CD20_OPEN_DTLS_FRM'
THEN
--	OPEN_MFST_DTLS_FRM;
	SELECT NVL(SUM(AGNT_TOT_CNTNRS),0)
	INTO TOT_FRAME_CNTNRS
	FROM MFST_FRAMES
	WHERE PORT_CD = :VSSL_MFSTS.PORT_CD
	AND MFST_TYPE = :VSSL_MFSTS.MFST_TYPE
	AND MFST_NBR = :VSSL_MFSTS.MFST_NBR
	AND MFST_DT = :VSSL_MFSTS.MFST_DT;

	IF TOT_FRAME_CNTNRS > 0 OR :VSSL_MFSTS.MFST_TYPE <> 5
	THEN
		OPEN_MFST_DTLS_FRM;
	ELSE
		--MESSAGE('يجب تحديد عدد الحاويات بالهيكل أولا');
		--MESSAGE('يجب تحديد عدد الحاويات بالهيكل أولا');
		STR.DISPARBMSG(18,326,'ERROR');
		RAISE FORM_TRIGGER_FAILURE;
	END IF;


-------------------------------------------------------
ELSIF F_CODE LIKE 'MOD_CALL_BACK'
THEN
	IF :PARAMETER.P_CTRL_LAST_EXEC_CD = 'CD20_OPEN_DTLS_FRM'
	THEN
		:GLOBAL.PORT_CD := :VSSL_MFSTS.PORT_CD;
		:GLOBAL.MFST_NBR := :VSSL_MFSTS.MFST_NBR;
		:GLOBAL.MFST_DT := :VSSL_MFSTS.MFST_DT;
		:PARAMETER.P_MFST_TYPE := :VSSL_MFSTS.MFST_TYPE;
		:GLOBAL.EXEC_QRY_NOW := 1;
		GO_BLOCK('VSSL_MFSTS');
		EXECUTE_QUERY(NO_VALIDATE);
	END IF;
-----------------------------------------------------
ELSIF	(F_CODE) = 'CD25_CRCT_UNLD_DT' THEN
	IF :VSSL_MFSTS.EDI_STA_CD = 4 THEN
		--STR.DISPALERT('لا يمكن تنفيذ العملية لأن المانفيست في حالة انتظار إجراءات','ERROR');
		STR.DISPARBMSG(18,371,'ERROR');
		RAISE FORM_TRIGGER_FAILURE;
	END IF;
	UPDT_UNLD_DT;

ELSIF	(F_CODE) = 'UPDT_DPTR_DT'
THEN
	IF :VSSL_MFSTS.EDI_STA_CD = 4 THEN
		--STR.DISPALERT('لا يمكن تنفيذ العملية لأن المانفيست في حالة انتظار إجراءات','ERROR');
		STR.DISPARBMSG(18,371,'ERROR');
		RAISE FORM_TRIGGER_FAILURE;
	END IF;
	UPDT_DPTR_DT;


-----------------------------------------------------
/*
ELSIF	(F_CODE) = 'CD30_OPEN_SHIPS_FRM'
THEN
	OPEN_SHIPS_FRM;
null;
*/
-----------------------------------------------------
ELSIF	(F_CODE) = 'CD35_OPEN_PRMTS_FRM'
THEN
	OPEN_PERMITS_FRM;
-----------------------------------------------------
ELSIF	(F_CODE) = 'CD40_DSP_MFST_CNTNRS'
THEN
	CALL_CNTNRS_LOV;


-----------------------------------------------------
ELSIF	(F_CODE) = 'CD45_DSP_MFST_BLS'
THEN

	CALL_BLS_LOV;


-----------------------------------------------------

ELSIF	(F_CODE) = 'CD50_ACPT_MFST'
THEN
	IF :VSSL_MFSTS.EDI_STA_CD = 4 THEN
		--STR.DISPALERT('لا يمكن تنفيذ العملية لأن المانفيست في حالة انتظار إجراءات','ERROR');
		STR.DISPARBMSG(18,371,'ERROR');
		RAISE FORM_TRIGGER_FAILURE;
	END IF;
	:SYSTEM.MESSAGE_LEVEL := 25;
	/*IF SEA_SHPMT.REVIEW_MFST_DATA(:VSSL_MFSTS.PORT_CD ,:VSSL_MFSTS.MFST_NBR ,
				:VSSL_MFSTS.MFST_DT ,:VSSL_MFSTS.MFST_TYPE,FALSE,TRUE)*/
	IF SEA_SHPMT.REVIEW_MFST_DATA(:VSSL_MFSTS.PORT_CD ,:VSSL_MFSTS.MFST_NBR ,
				:VSSL_MFSTS.MFST_DT ,:VSSL_MFSTS.MFST_TYPE,ERROR_MSG) = 1
		OR :VSSL_MFSTS.MFST_TYPE = 5
	THEN
		IF :VSSL_MFSTS.MFST_TYPE = 5 THEN
			DECLARE
			 LP_NBR NUMBER;
			 LP_DT DATE;
			BEGIN
			 SELECT PERMIT_NBR,PERMIT_DT INTO LP_NBR,LP_DT
			 FROM LOAD_PERMITS
			 WHERE PORT_CD = :VSSL_MFSTS.PORT_CD AND MFST_TYPE = :VSSL_MFSTS.MFST_TYPE AND
			       MFST_NBR = :VSSL_MFSTS.MFST_NBR AND MFST_DT = :VSSL_MFSTS.MFST_DT AND
                         SHPG_AGNT_NBR = :VSSL_MFSTS.SHPG_AGNT_NBR AND
				 (PYMT_STA_CD NOT IN (3,4) AND EXISTS(
				 SELECT 1 FROM BL_STRG_FEES BS
				 WHERE BS.PORT_CD = LOAD_PERMITS.PORT_CD AND
				 	 BS.PERMIT_NBR = LOAD_PERMITS.PERMIT_NBR AND
				 	 BS.PERMIT_DT = LOAD_PERMITS.PERMIT_DT AND
					 NVL(BS.STRG_FEES,0) > 0) OR
				 PYMT_STA_CD = 1)
                         AND ROWNUM = 1;
			 IF LP_NBR IS NOT NULL THEN
			  STR.DISPALERT('يوجد تصريح تحميل برقم  ' || LP_NBR || ' وتاريخ ' || TO_CHAR(LP_DT,'MI-MM-RRRR') || 'على المانفيست وغير مسدد','ERROR');
			  --STR.DISPALERT('لا يمكن قبول المانفيست','ERROR');
			  STR.DISPARBMSG(18,327,'ERROR');
			  :SYSTEM.MESSAGE_LEVEL := MESSAGE_LEVEL;
			  RAISE FORM_TRIGGER_FAILURE;
			 END IF;
			EXCEPTION
			 WHEN NO_DATA_FOUND THEN
			  NULL;
			END;
		END IF;
		------------------ alaa fawzy susp ships check----------------------------------
		CHECH_SUSP_SHIPS ;
		----------------------------------------------------
		PKEY := :VSSL_MFSTS.PORT_CD || '!' || :VSSL_MFSTS.MFST_TYPE || '!' || :VSSL_MFSTS.MFST_NBR|| '!' || :VSSL_MFSTS.MFST_DT;
		actv_ret := activity.ADD_ACTIVITY(18, 1,5, PKEY);
		IF  actv_ret = FALSE THEN
		    :SYSTEM.MESSAGE_LEVEL := MESSAGE_LEVEL;
		    RAISE form_trigger_failure;
		END IF;
		INTRFACE.MAKE_BLOCK_FULL_OPERATION('VSSL_MFSTS',FALSE,TRUE,FALSE);

		DECLARE
			VAR_MESSAGE_LEVEL NUMBER := :SYSTEM.MESSAGE_LEVEL;
		BEGIN
			:SYSTEM.MESSAGE_LEVEL := 25;
			COMMIT;
			:SYSTEM.MESSAGE_LEVEL := VAR_MESSAGE_LEVEL;
		END;

		CHNG_MFST_STG(5);
		del_unused_ownrs;
	ELSE
		--STR.DISPALERT('لا يمكن التحويل الى مقبول و منتهي قبل اتمام مراجعة بيانات المانفيست','ERROR');
		STR.DISPARBMSG(18,65,'ERROR');
		CALL_MFST_ERRS_LOV;
		:SYSTEM.MESSAGE_LEVEL := MESSAGE_LEVEL;
		RAISE FORM_TRIGGER_FAILURE;
	END IF;
	DECLARE
		CNT NUMBER;
	BEGIN
		SELECT COUNT(*) INTO CNT FROM DUAL WHERE EXISTS
		(
			SELECT 1 FROM VSSL_BLS
			WHERE PORT_CD = :VSSL_MFSTS.PORT_CD AND MFST_TYPE = :VSSL_MFSTS.MFST_TYPE
			AND MFST_NBR = :VSSL_MFSTS.MFST_NBR AND MFST_DT = :VSSL_MFSTS.MFST_DT
			AND BL_STA_CD = 33
		);
		IF CNT > 0 THEN
			--STR.DISPALERT('يوجد تعليمات على بوليصة أو أكثر بالمانفيست. سيتم تغيير حالة هذه البوالص إلى معروضة على مكتب التعليمات','INFORMATION');
			:SYSTEM.MESSAGE_LEVEL := MESSAGE_LEVEL;
			STR.DISPARBMSG(18,328,'INFORMATION');
		END IF;
	END;
	:GLOBAL.PORT_CD := :VSSL_MFSTS.PORT_CD;
	:GLOBAL.MFST_NBR := :VSSL_MFSTS.MFST_NBR;
	:GLOBAL.MFST_DT := :VSSL_MFSTS.MFST_DT;
	:PARAMETER.P_MFST_TYPE := :VSSL_MFSTS.MFST_TYPE;
	:GLOBAL.EXEC_QRY_NOW := 1;
	GO_BLOCK('VSSL_MFSTS');
	EXECUTE_QUERY(NO_VALIDATE);
	:SYSTEM.MESSAGE_LEVEL := MESSAGE_LEVEL;

-----------------------------------------------------
ELSIF (F_CODE) = 'DSP_MFST_STAT'
THEN
	OPEN_STATUS_FRM;
------------------------------------------------------
ELSIF (F_CODE) = 'DSP_BLS_DTLS'
THEN
	OPEN_STATUS_FRM;
------------------------------------------------------

/*ELSIF :VSSL_MFSTS.MFST_TYPE = 1 AND (F_CODE) = 'MOVE_TO_BTV'
THEN
	BEGIN
	--message('سوف يتم نقل البيانات للنظام القديم');
	STR.DISPARBMSG(18,329,'INFORMATION');
	UPDATE VSSL_MFSTS
	SET FILLER1 = 'DRY'
	WHERE PORT_CD = :VSSL_MFSTS.PORT_CD
	AND MFST_TYPE = :VSSL_MFSTS.MFST_TYPE
	AND MFST_NBR = :VSSL_MFSTS.MFST_NBR
	AND MFST_DT = :VSSL_MFSTS.MFST_DT;
	FORMS_DDL('COMMIT');
	--message('تم نقل البيانات للنظام القديم');
	STR.DISPARBMSG(18,331,'INFORMATION');

	EXCEPTION
		WHEN NO_DATA_FOUND THEN
			--message('لم يمكن نقل البيانات للنظام القديم');
			--message('لم يمكن نقل البيانات للنظام القديم');
			STR.DISPARBMSG(18,332,'ERROR');
		 	NULL;
	END;*/
------------------------------------------------------
ELSIF	(F_CODE) = 'DSP_MFST_ERRS'
THEN
	IF SEA_SHPMT.REVIEW_MFST_DATA(:VSSL_MFSTS.PORT_CD ,:VSSL_MFSTS.MFST_NBR ,
				:VSSL_MFSTS.MFST_DT ,:VSSL_MFSTS.MFST_TYPE,ERROR_MSG) = 0
	THEN
		CALL_MFST_ERRS_LOV;
	ELSE
		--MESSAGE('لم يستدل على أخطاء..البيانات صحيحة من حيث الكميات حتى الآن');
		--MESSAGE('لم يستدل على أخطاء..البيانات صحيحة من حيث الكميات حتى الآن');
		STR.DISPARBMSG(18,333,'INFORMATION');

	END IF;
------------------------------------------------------
ELSIF	(F_CODE) = 'PRINT_MNFST_DTLS'
THEN
  PL_ID := GET_PARAMETER_LIST(PL_NAME);
  IF NOT ID_NULL(PL_ID) THEN
   ADD_PARAMETER(PL_ID,'P_PORT_CD',TEXT_PARAMETER,:VSSL_MFSTS.PORT_CD);
   ADD_PARAMETER(PL_ID,'P_MFST_TYPE',TEXT_PARAMETER,:VSSL_MFSTS.MFST_TYPE);
   ADD_PARAMETER(PL_ID,'P_MFST_NBR',TEXT_PARAMETER,:VSSL_MFSTS.MFST_NBR);
   ADD_PARAMETER(PL_ID,'P_MFST_DT',TEXT_PARAMETER,TO_CHAR(:VSSL_MFSTS.MFST_DT,'MI-MM-RRRR'));
  ELSE
   STR.DISPALERT('Parameter list '||pl_name||' NOT EXIST! INTERNAL ERROR','INFORMATION');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
-----------------------------------------------------
ELSIF	(F_CODE) = 'DISP_LPS'
THEN
 DECLARE
  CNT NUMBER;
 BEGIN
  SELECT COUNT(*) INTO CNT
  FROM LOAD_PERMITS
  WHERE PORT_CD = :VSSL_MFSTS.PORT_CD AND MFST_TYPE = :VSSL_MFSTS.MFST_TYPE
  AND MFST_NBR = :VSSL_MFSTS.MFST_NBR AND MFST_DT = :VSSL_MFSTS.MFST_DT;
  IF CNT > 0 THEN
   CALL_LOAD_PERMITS_LOV;
  ELSE
   --STR.DISPALERT('لا يوجد تصاريح تحميل مربوطة على المانفيست','INFORMATION');
   STR.DISPARBMSG(18,322,'INFORMATION');
  END IF;
 END;
------------------------------------------------------------------------------------
 ELSIF F_CODE = 'SUP_CHNG_SHIP_CD' THEN
  IF :VSSL_MFSTS.EDI_STA_CD = 4 THEN
   --STR.DISPALERT('لا يمكن تنفيذ العملية لأن المانفيست في حالة انتظار إجراءات','ERROR');
   STR.DISPARBMSG(18,371,'ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  :VSSL_MFSTS.CHOSEN_FUN := F_CODE;
  GO_ITEM('VSSL_MFSTS.SHIP_CD');
------------------------------------------------------------------------------------
 ELSIF F_CODE = 'SUP_CHNG_VYG_NBR' THEN
  IF :VSSL_MFSTS.EDI_STA_CD = 4 THEN
   --STR.DISPALERT('لا يمكن تنفيذ العملية لأن المانفيست في حالة انتظار إجراءات','ERROR');
   STR.DISPARBMSG(18,371,'ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  :VSSL_MFSTS.CHOSEN_FUN := F_CODE;
  GO_ITEM('VSSL_MFSTS.VYG_NBR');
------------------------------------------------------------------------------------
 ELSIF F_CODE = 'SUP_CHNG_ARRVL_DT' THEN
  IF :VSSL_MFSTS.EDI_STA_CD = 4 THEN
   --STR.DISPALERT('لا يمكن تنفيذ العملية لأن المانفيست في حالة انتظار إجراءات','ERROR');
   STR.DISPARBMSG(18,371,'ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  :VSSL_MFSTS.CHOSEN_FUN := F_CODE;
  GO_ITEM('VSSL_MFSTS.ARRVL_DT');
------------------------------------------------------------------------------------
 ELSIF F_CODE = 'SUP_CHNG_UNLD_DT' THEN
  IF :VSSL_MFSTS.EDI_STA_CD = 4 THEN
   --STR.DISPALERT('لا يمكن تنفيذ العملية لأن المانفيست في حالة انتظار إجراءات','ERROR');
   STR.DISPARBMSG(18,371,'ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  IF NOT ID_NULL(FIND_FORM('SUPPORT_ENTRY')) THEN
   CLOSE_FORM('SUPPORT_ENTRY');
  END IF;
  PL_ID := GET_PARAMETER_LIST('SUPPORT_ENTRY');
  IF ID_NULL(PL_ID) THEN
   PL_ID := CREATE_PARAMETER_LIST('SUPPORT_ENTRY');
   IF ID_NULL(PL_ID) THEN
    STR.DISPALERT('Error creating parameter list SUPPORT_ENTRY','SYSTEM_ERROR');
    RAISE FORM_TRIGGER_FAILURE;
   END IF;
   ADD_PARAMETER(PL_ID,'WINDOW_X_POS',TEXT_PARAMETER,1.5);
   ADD_PARAMETER(PL_ID,'WINDOW_Y_POS',TEXT_PARAMETER,2);
   ADD_PARAMETER(PL_ID,'P_MODE',TEXT_PARAMETER,0);
   ADD_PARAMETER(PL_ID,'P_CURR_PORT_CD',TEXT_PARAMETER,:VSSL_MFSTS.PORT_CD);
   CALL_FORM('SUPPORT_ENTRY.FMX',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID);
   DESTROY_PARAMETER_LIST(PL_ID);
   IF :GLOBAL.LETTER_NBR IS NOT NULL THEN
    :VSSL_MFSTS.CHOSEN_FUN := F_CODE;
    GO_ITEM('VSSL_MFSTS.UNLD_DT');
    OPEN_FORM('SUPPORT_ENTRY.FMX');
   END IF;
  ELSE
   STR.DISPALERT('Parameter list '||'SUPPORT_ENTRY'||' already EXISTS!','INFORMATION');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
------------------------------------------------------------------------------------
 ELSIF F_CODE = 'SUP_CHNG_DPTR_DT' THEN
  IF :VSSL_MFSTS.EDI_STA_CD = 4 THEN
   --STR.DISPALERT('لا يمكن تنفيذ العملية لأن المانفيست في حالة انتظار إجراءات','ERROR');
   STR.DISPARBMSG(18,371,'ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  IF NOT ID_NULL(FIND_FORM('SUPPORT_ENTRY')) THEN
   CLOSE_FORM('SUPPORT_ENTRY');
  END IF;
  PL_ID := GET_PARAMETER_LIST('SUPPORT_ENTRY');
  IF ID_NULL(PL_ID) THEN
   PL_ID := CREATE_PARAMETER_LIST('SUPPORT_ENTRY');
   IF ID_NULL(PL_ID) THEN
    STR.DISPALERT('Error creating parameter list SUPPORT_ENTRY','SYSTEM_ERROR');
    RAISE FORM_TRIGGER_FAILURE;
   END IF;
   ADD_PARAMETER(PL_ID,'WINDOW_X_POS',TEXT_PARAMETER,1.5);
   ADD_PARAMETER(PL_ID,'WINDOW_Y_POS',TEXT_PARAMETER,2);
   ADD_PARAMETER(PL_ID,'P_MODE',TEXT_PARAMETER,0);
   ADD_PARAMETER(PL_ID,'P_CURR_PORT_CD',TEXT_PARAMETER,:VSSL_MFSTS.PORT_CD);
   CALL_FORM('SUPPORT_ENTRY.FMX',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID);
   DESTROY_PARAMETER_LIST(PL_ID);
   IF :GLOBAL.LETTER_NBR IS NOT NULL THEN
    :VSSL_MFSTS.CHOSEN_FUN := F_CODE;
    GO_ITEM('VSSL_MFSTS.DPTR_DT');
    OPEN_FORM('SUPPORT_ENTRY.FMX');
   END IF;
  ELSE
   STR.DISPALERT('Parameter list '||'SUPPORT_ENTRY'||' already EXISTS!','INFORMATION');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
------------------------------------------------------------------------------------
 ELSIF F_CODE = 'SUP_RETURN_TO_MNFST' THEN
  IF :VSSL_MFSTS.EDI_ACCOUNT_ID IS NOT NULL THEN
   --STR.DISPALERT('لا يمكن إعادة المانفيست إلى قسم المانفيست للمراجعة. المانفيست تم إنشاؤه عن طريق التبادل الإلكتروني','ERROR');
   STR.DISPARBMSG(18,369,'ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  IF NOT ID_NULL(FIND_FORM('SUPPORT_ENTRY')) THEN
   CLOSE_FORM('SUPPORT_ENTRY');
  END IF;
  PL_ID := GET_PARAMETER_LIST('SUPPORT_ENTRY');
  IF ID_NULL(PL_ID) THEN
   PL_ID := CREATE_PARAMETER_LIST('SUPPORT_ENTRY');
   IF ID_NULL(PL_ID) THEN
    STR.DISPALERT('Error creating parameter list SUPPORT_ENTRY','SYSTEM_ERROR');
    RAISE FORM_TRIGGER_FAILURE;
   END IF;
   ADD_PARAMETER(PL_ID,'WINDOW_X_POS',TEXT_PARAMETER,1.5);
   ADD_PARAMETER(PL_ID,'WINDOW_Y_POS',TEXT_PARAMETER,2);
   ADD_PARAMETER(PL_ID,'P_MODE',TEXT_PARAMETER,0);
   ADD_PARAMETER(PL_ID,'P_CURR_PORT_CD',TEXT_PARAMETER,:VSSL_MFSTS.PORT_CD);
   CALL_FORM('SUPPORT_ENTRY.FMX',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID);
   DESTROY_PARAMETER_LIST(PL_ID);
   IF :GLOBAL.LETTER_NBR IS NOT NULL THEN
    SET_BLOCK_PROPERTY('VSSL_MFSTS',UPDATE_ALLOWED,PROPERTY_TRUE);
    :VSSL_MFSTS.MFST_STG_CD := 4;
    PKEY := :VSSL_MFSTS.PORT_CD || '!' || :VSSL_MFSTS.MFST_TYPE || '!' || :VSSL_MFSTS.MFST_NBR || '!' || :VSSL_MFSTS.MFST_DT;
    ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,1,13,PKEY);
    IF ACTV_RET = FALSE THEN
     RAISE FORM_TRIGGER_FAILURE;
    END IF;
    COMMIT;
    GO_BLOCK('VSSL_MFSTS');
   END IF;
  ELSE
   STR.DISPALERT('Parameter list '||'SUPPORT_ENTRY'||' already EXISTS!','INFORMATION');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
------------------------------------------------------------------------------------
 ELSIF F_CODE = 'UPDT_MFST_HDR' THEN
  IF :VSSL_MFSTS.EDI_STA_CD = 4 THEN
   --STR.DISPALERT('لا يمكن تنفيذ العملية لأن المانفيست في حالة انتظار إجراءات','ERROR');
   STR.DISPARBMSG(18,371,'ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  --ALERT_RET := STR.DISPALERT('هل أنت متأكد من رغبتك في تصحيح المانفيست؟','USR_CONFIRM');
  ALERT_RET := STR.DISPARBMSG(18,372,'CONFIRM');
  IF ALERT_RET = ALERT_BUTTON2 THEN
   RETURN;
  END IF;
  SET_BLOCK_PROPERTY('VSSL_MFSTS',UPDATE_ALLOWED,PROPERTY_TRUE);
  :VSSL_MFSTS.MFST_STG_CD := 6;
  PKEY := :VSSL_MFSTS.PORT_CD || '!' || :VSSL_MFSTS.MFST_TYPE || '!' || :VSSL_MFSTS.MFST_NBR || '!' || :VSSL_MFSTS.MFST_DT;
  ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,1,14,PKEY);
  IF ACTV_RET = FALSE THEN
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  COMMIT;
  GO_BLOCK('VSSL_MFSTS');

------------------------------------------------------------------------------------
 ELSIF F_CODE = 'ACCPT_EXCESS_BLS' THEN
       :SYSTEM.MESSAGE_LEVEL := 25;

    CURR_BLOCK := GET_ITEM_PROPERTY(:PARAMETER.P_CURRENT_ITEM,BLOCK_NAME);
    IF UPPER(CURR_BLOCK) = 'MFST_FRAMES' THEN

        ACTV_RET := FALSE;

		  --ALERT_RET := STR.DISPARBMSG(18,???,'CONFIRM');
	    ALERT_RET := STR.DISPALERT('هل أنت متأكد من رغبتك في تحويل جميع البوالص الزيادة للوكيل الى عادية ' ||  :MFST_FRAMES.SHPG_AGNT_NBR || ' ؟ ','USR_CONFIRM');
  	   IF ALERT_RET = ALERT_BUTTON2 THEN
   			RETURN;
  	  END IF;
  	  ACCPT_EXCESS_BLS_AGNT;
  	  PKEY := :VSSL_MFSTS.PORT_CD || '!' || :VSSL_MFSTS.MFST_TYPE || '!' || :VSSL_MFSTS.MFST_NBR || '!' || :VSSL_MFSTS.MFST_DT || '!' || :MFST_FRAMES.SHPG_AGNT_NBR;
  	  ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,2,8,PKEY);

	  IF ACTV_RET = FALSE THEN
	   	RAISE FORM_TRIGGER_FAILURE;
	  END IF;
	  COMMIT;
	  :SYSTEM.MESSAGE_LEVEL := MESSAGE_LEVEL;

  	  STR.DISPALERT(' تم تحويل البوالص الى عادية','INFORMATION');
    END IF;
------------------------------------------------------------------------------------
--BL_STG_CD = 4 APPROVE_EXCESS_BLS
------------------------------------------------------------------------------------
 ELSIF F_CODE = 'APPROVE_EXCESS_BLS' THEN
BEGIN
   V_VAR_VALUE := 'N';

  SELECT VAR_VALUE INTO V_VAR_VALUE
  FROM SC_PORT_SETTING
  WHERE VAR_NAME = 'EXC_BLS_AUTO_PENALTY'
  AND SYSOBJ_ID = 18;
 EXCEPTION
  WHEN NO_DATA_FOUND THEN
   V_VAR_VALUE := 'N';
 END;


  :SYSTEM.MESSAGE_LEVEL := 25;
  CURR_BLOCK := GET_ITEM_PROPERTY(:PARAMETER.P_CURRENT_ITEM,BLOCK_NAME);
	IF UPPER(CURR_BLOCK) = 'MFST_FRAMES' THEN
		  --ALERT_RET := STR.DISPARBMSG(18,???,'CONFIRM');
	    ALERT_RET := STR.DISPALERT('هل أنت متأكد من رغبتك في قبول جميع البوالص الزيادة للوكيل ' ||  :MFST_FRAMES.SHPG_AGNT_NBR || ' ؟ ','USR_CONFIRM');
  		IF ALERT_RET = ALERT_BUTTON2 THEN
   			RETURN;
  		END IF;

          IF V_VAR_VALUE = 'Y' then
  		SEA_SHPMT_SCREEN.ADD_SEA_BILL_PENALTY_AGNT(:VSSL_MFSTS.PORT_CD,:VSSL_MFSTS.MFST_NBR,:VSSL_MFSTS.MFST_DT,:VSSL_MFSTS.MFST_TYPE,:MFST_FRAMES.SHPG_AGNT_NBR,V_PENALTY_NBR ,V_PENALTY_DATE,ERROR_MSG);
  		IF ERROR_MSG IS NOT NULL THEN
  			STR.DISPALERT(ERROR_MSG,'ERROR');
   			RAISE FORM_TRIGGER_FAILURE;
  		END IF;
          END IF;


  		APPROVE_EXCESS_BLS_AGNT;
  		PKEY := :VSSL_MFSTS.PORT_CD || '!' || :VSSL_MFSTS.MFST_TYPE || '!' || :VSSL_MFSTS.MFST_NBR || '!' || :VSSL_MFSTS.MFST_DT || '!' || :MFST_FRAMES.SHPG_AGNT_NBR;
  		ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,2,7,PKEY);
  	ELSE
  		  --ALERT_RET := STR.DISPARBMSG(18,???,'CONFIRM');
	    ALERT_RET := STR.DISPALERT('هل أنت متأكد من رغبتك في قبول جميع البوالص الزيادة للمانفيست ؟ ','USR_CONFIRM');
  		IF ALERT_RET = ALERT_BUTTON2 THEN
   			RETURN;
  		END IF;


          IF V_VAR_VALUE = 'Y' then
  		SEA_SHPMT_SCREEN.ADD_SEA_BILL_PENALTY(:VSSL_MFSTS.PORT_CD,:VSSL_MFSTS.MFST_NBR,:VSSL_MFSTS.MFST_DT,:VSSL_MFSTS.MFST_TYPE,V_PENALTY_NBR ,V_PENALTY_DATE,ERROR_MSG);
  		IF ERROR_MSG IS NOT NULL THEN
  			STR.DISPALERT(ERROR_MSG,'ERROR');
   			RAISE FORM_TRIGGER_FAILURE;
  		END IF;
           END IF;

		APPROVE_EXCESS_BLS;
  		PKEY := :VSSL_MFSTS.PORT_CD || '!' || :VSSL_MFSTS.MFST_TYPE || '!' || :VSSL_MFSTS.MFST_NBR || '!' || :VSSL_MFSTS.MFST_DT;
  		ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,1,19,PKEY);

	END IF;
  		DISP_PENALTY_MSG_DTLS(:VSSL_MFSTS.PORT_CD,:VSSL_MFSTS.MFST_NBR,:VSSL_MFSTS.MFST_DT,:VSSL_MFSTS.MFST_TYPE,V_PENALTY_NBR,V_PENALTY_DATE,ERROR_MSG);

  		IF ERROR_MSG IS NOT NULL THEN
  			STR.DISPALERT(ERROR_MSG,'ERROR');
   			RAISE FORM_TRIGGER_FAILURE;
  		END IF;

  IF ACTV_RET = FALSE THEN
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  COMMIT;
  :SYSTEM.MESSAGE_LEVEL := MESSAGE_LEVEL;
  STR.DISPALERT('تم قبول البوالص','INFORMATION');
------------------------------------------------------------------------------------

 ELSIF F_CODE = 'CHNG_ALL_MFST_DATA' THEN
  ALERT_RET := STR.DISPARBMSG(18,372,'CONFIRM');
  IF ALERT_RET = ALERT_BUTTON2 THEN
   RETURN;
  END IF;
  IF :VSSL_MFSTS.EDI_STA_CD = 4 THEN
   --STR.DISPALERT('لا يمكن تنفيذ العملية لأن المانفيست في حالة انتظار إجراءات','ERROR');
   STR.DISPARBMSG(18,371,'ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  :VSSL_MFSTS.CHOSEN_FUN := F_CODE;
  GO_ITEM('VSSL_MFSTS.SHIP_CD');
------------------------------------------------------------------------------------
 ELSIF F_CODE = 'RESUB_EDI_MFST' THEN
  ALERT_RET := STR.DISPALERT('هل ترغب في إعادة إرسال المانفيست عن طريق التبادل الإلكتروني؟','USR_CONFIRM');
  IF ALERT_RET = ALERT_BUTTON2 THEN
   RETURN;
  END IF;
/*
  SEA_SHPMT_WRAPPER.writeSeaMafSubMsg(:VSSL_MFSTS.PORT_CD,:VSSL_MFSTS.MFST_TYPE,:VSSL_MFSTS.MFST_NBR,
     :VSSL_MFSTS.MFST_DT,:VSSL_MFSTS.SHPG_AGNT_NBR,:VSSL_MFSTS.SHIP_CD,:VSSL_MFSTS.VYG_NBR,
     :VSSL_MFSTS.MFST_STG_CD,:VSSL_MFSTS.AGNT_MFST_NBR,:VSSL_MFSTS.AGNT_MFST_DT,
     :VSSL_MFSTS.CAPTAIN_ARBC_NAME,:VSSL_MFSTS.CAPTAIN_ENG_NAME,
     NVL(:VSSL_MFSTS.TANKER_GROSS_WT,-1),:VSSL_MFSTS.DPTR_DT,:VSSL_MFSTS.ARRVL_DT,
     NVL(:VSSL_MFSTS.TOT_BL_QTY,-1),NVL(:VSSL_MFSTS.TOT_CNTNR_QTY,-1),
     :VSSL_MFSTS.MFST_RMRKS,:VSSL_MFSTS.VSSL_ARBC_NAME,:VSSL_MFSTS.UNLD_DT,
     NVL(:VSSL_MFSTS.TANKER_NET_WT,-1),:VSSL_MFSTS.MFST_YEAR,
     NVL(:VSSL_MFSTS.TRNFR_SRCE_PORT_CD,-1),:VSSL_MFSTS.DEST_PORT_CD,
     :VSSL_MFSTS.SRCE_SITE,NVL(:VSSL_MFSTS.TOT_PSNGRS,-1),:VSSL_MFSTS.EDI_ACCOUNT_ID,
     :VSSL_MFSTS.EDI_DOC_REF_NBR,NVL(:VSSL_MFSTS.EDI_STA_CD,-1));
  :SYSTEM.MESSAGE_LEVEL := 25;
  COMMIT;
  :SYSTEM.MESSAGE_LEVEL := MESSAGE_LEVEL;
  STR.DISPALERT('تم  إعادة إرسال المانفيست عن طريق التبادل الإلكتروني','INFORMATION');
*/
------------------------------------------------------------------------------------
 ELSIF F_CODE = 'ACCPT_TRNSFR_BLS' THEN
  ALERT_RET := STR.DISPALERT('هل ترغب في قبول جميع البوالص المنقولة لجمرك آخر؟','USR_CONFIRM');
  IF ALERT_RET = ALERT_BUTTON2 THEN
   RETURN;
  END IF;
  DECLARE
   CURSOR VYG_BLS IS
    SELECT * FROM VSSL_BLS
    WHERE PORT_CD = :VSSL_MFSTS.PORT_CD AND MFST_TYPE = :VSSL_MFSTS.MFST_TYPE AND
    MFST_NBR = :VSSL_MFSTS.MFST_NBR AND MFST_DT = :VSSL_MFSTS.MFST_DT AND BL_STA_CD = 1
    AND BL_STG_CD <> 5 AND DLVRY_PORT_CD <> :PARAMETER.P_CURR_PORT_CD
    AND NVL(EDI_STA_CD,0) <> 4
    AND NVL(EDI_STA_CD,0) <> 11;

   VALID_BL BOOLEAN := TRUE;
   ERROR_MSG VARCHAR2(1000);
   EDI_ERR_CD VARCHAR2(100);
  BEGIN
   FOR I IN VYG_BLS LOOP
    IF NVL(I.BL_CNTNRS_QTY,0)> 0 THEN
     DECLARE
      CHK_RET NUMBER := 1;
	CURSOR C_BL_CNTNRS IS
	 SELECT DISTINCT CNTNR_SEQ FROM VSSL_BL_ITEMS
	 WHERE PORT_CD = I.PORT_CD AND MFST_TYPE = I.MFST_TYPE
	 AND MFST_NBR = I.MFST_NBR AND MFST_DT = I.MFST_DT
	 AND BL_SEQ = I.BL_SEQ ;
     BEGIN
      FOR J IN C_BL_CNTNRS LOOP
	 IF J.CNTNR_SEQ IS NOT NULL THEN
	  CHK_RET := SEA_SHPMT.CHK_CNTNR_CONTENTS(I.PORT_CD,I.MFST_NBR,I.MFST_DT,I.MFST_TYPE,J.CNTNR_SEQ,ERROR_MSG,EDI_ERR_CD,1);
 	  IF CHK_RET = 0 THEN
         IF INVALID_BLS IS NULL THEN
          INVALID_BLS := 'لم يتم قبول البوالص التالية لكون بياناتها غير صحيحة ' || I.BL_SEQ;
         ELSE
          INVALID_BLS := INVALID_BLS || ',' || I.BL_SEQ;
         END IF;
         VALID_BL := FALSE;
	  END IF;
	 END IF;
      END LOOP;
     END;
    END IF;
    IF VALID_BL THEN
     IF :VSSL_MFSTS.EDI_ACCOUNT_ID IS NOT NULL AND :VSSL_MFSTS.EDI_STA_CD <> 9 THEN
	SEA_SHPMT.ENABLE_MAFAME;
     END IF;
     UPDATE VSSL_BLS SET EDI_STA_CD = 1
     WHERE PORT_CD = I.PORT_CD AND MFST_TYPE = I.MFST_TYPE AND MFST_NBR = I.MFST_NBR
     AND MFST_DT = I.MFST_DT AND BL_SEQ = I.BL_SEQ;

     SEA_SHPMT.DISABLE_MAFAME;
     IF SEA_SHPMT.ACCEPT_SPECIAL_BL(I.PORT_CD,I.MFST_NBR,I.MFST_DT,I.MFST_TYPE,I.BL_SEQ,ERROR_MSG) > 0 THEN
      DECLARE
       ACTV_RET BOOLEAN;
  	 PKEY VARCHAR2(100);
      BEGIN
  	 PKEY := I.PORT_CD || '!' || I.MFST_TYPE || '!' || I.MFST_NBR || '!' || I.MFST_DT || '!' || I.BL_SEQ;
	 ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,4,4,PKEY);
 	 IF ACTV_RET = FALSE THEN
	  RAISE FORM_TRIGGER_FAILURE;
	 END IF;
      END;
     ELSE
      IF INVALID_BLS IS NULL THEN
       INVALID_BLS := 'لم يتم قبول البوالص التالية لكون بياناتها غير صحيحة ' || I.BL_SEQ;
      ELSE
       INVALID_BLS := INVALID_BLS || ',' || I.BL_SEQ;
      END IF;
      VALID_BL := FALSE;
     END IF;
    END IF;
    IF VALID_BL THEN
     :SYSTEM.MESSAGE_LEVEL := 25;
     COMMIT;
     :SYSTEM.MESSAGE_LEVEL := MESSAGE_LEVEL;
    END IF;
   END LOOP;
   IF INVALID_BLS IS NULL THEN
    STR.DISPALERT('تم قبول جميع البوالص المنقولة لجمرك آخر','INFORMATION');
   ELSE
    STR.DISPALERT(INVALID_BLS,'ERROR');
   END IF;
  END;
------------------------------------------------------------------------------------
ELSIF	F_CODE = 'PRINT_TRAVEL_PERMIT'
THEN
  PL_ID := GET_PARAMETER_LIST(PL_NAME);
  IF NOT ID_NULL(PL_ID) THEN
   ADD_PARAMETER(PL_ID,'P_PORT_CD',TEXT_PARAMETER,:VSSL_MFSTS.PORT_CD);
   ADD_PARAMETER(PL_ID,'P_MFST_TYPE',TEXT_PARAMETER,:VSSL_MFSTS.MFST_TYPE);
   ADD_PARAMETER(PL_ID,'P_MFST_NBR',TEXT_PARAMETER,:VSSL_MFSTS.MFST_NBR);
   ADD_PARAMETER(PL_ID,'P_MFST_DT',TEXT_PARAMETER,TO_CHAR(:VSSL_MFSTS.MFST_DT,'MI-MM-RRRR'));
  ELSE
   STR.DISPALERT('Parameter list '||pl_name||' NOT EXIST! INTERNAL ERROR','INFORMATION');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
------------------------------------------------------------------------------------
ELSIF	(F_CODE) = 'PRINT_UNLOAD_PERMIT'
THEN
  PL_ID := GET_PARAMETER_LIST(PL_NAME);
  IF NOT ID_NULL(PL_ID) THEN
   ADD_PARAMETER(PL_ID,'P_PORT_CD',TEXT_PARAMETER,:VSSL_MFSTS.PORT_CD);
   ADD_PARAMETER(PL_ID,'P_MFST_TYPE',TEXT_PARAMETER,:VSSL_MFSTS.MFST_TYPE);
   ADD_PARAMETER(PL_ID,'P_MFST_NBR',TEXT_PARAMETER,:VSSL_MFSTS.MFST_NBR);
   ADD_PARAMETER(PL_ID,'P_MFST_DT',TEXT_PARAMETER,TO_CHAR(:VSSL_MFSTS.MFST_DT,'MI-MM-RRRR'));
  ELSE
   STR.DISPALERT('Parameter list '||pl_name||' NOT EXIST! INTERNAL ERROR','INFORMATION');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
------------------------------------------------------------------------------------
 END IF;
END;
```

### PU DSP_SHIP_DATA (Procedure, 31 lines)

```plsql
PROCEDURE DSP_SHIP_DATA IS
 V_SHP_TYPE NUMBER;
V_SHIP_STATUS NUMBER;
BEGIN

	SELECT SHP.VSSL_ENG_NAME,SHP.VSSL_ARBC_NAME,SHP.NTLY_CTRY_CD,CTRY.CRTY_ARBC_NAME,
		SHP.TANKER_OWNER_ARBC_NAME,SHP.TANKER_OWNER_ENG_NAME,SHP.SHIP_TYPE_CD,SHIP_STATUS
	INTO :SHP_VSSL_ENG_NAME,:VSSL_ARBC_NAME,:SHP_NTLY_CTRY_CD,:VSSL_MFSTS.CRTY_ARBC_NAME,
		:SHP_TANKER_OWNER_ARBC_NAME, :SHP_TANKER_OWNER_ENG_NAME, V_SHP_TYPE,V_SHIP_STATUS
	FROM SHIPS SHP, COUNTRIES CTRY
	WHERE SHP.SHIP_CD = :VSSL_MFSTS.SHIP_CD
	AND SHP.PORT_CD = :VSSL_MFSTS.PORT_CD
	AND CTRY.CTRY_CD = SHP.NTLY_CTRY_CD;

:GLOBAL.SHIP_TYPE_CD :=  V_SHP_TYPE;
--:GLOBAL.SHIP_STATUS := V_SHIP_STATUS;

IF (:VSSL_MFSTS.MFST_NBR IS NULL OR :VSSL_MFSTS.MFST_STG_CD < 2) AND V_SHIP_STATUS = 0
THEN
	RAISE FORM_TRIGGER_FAILURE;
END IF;

IF :VSSL_MFSTS.CHOSEN_FUN = 'SUP_CHNG_SHIP_CD' AND V_SHIP_STATUS = 0 THEN
 RAISE FORM_TRIGGER_FAILURE;
END IF;

EXCEPTION
	WHEN NO_DATA_FOUND THEN NULL;


END;
```

### PU DSP_RGSTRD_BLS_CNTS (Procedure, 22 lines)

```plsql
PROCEDURE DSP_RGSTRD_BLS_CNTS IS
BEGIN

	SELECT COUNT(BL_SEQ)
	INTO :ACTL_RGSTRD_BLS
	FROM VSSL_BLS
	WHERE MFST_NBR = :VSSL_MFSTS.MFST_NBR
	AND MFST_TYPE = :VSSL_MFSTS.MFST_TYPE
	AND MFST_DT = :VSSL_MFSTS.MFST_DT
	AND PORT_CD = :VSSL_MFSTS.PORT_CD
	AND SHPG_AGNT_NBR = :MFST_FRAMES.SHPG_AGNT_NBR;

	SELECT COUNT(CNTNR_SEQ)
	INTO :ACTL_RGSTRD_CNTNRS
	FROM VSSL_CNTNRS
	WHERE MFST_NBR = :VSSL_MFSTS.MFST_NBR
	AND MFST_TYPE = :VSSL_MFSTS.MFST_TYPE
	AND MFST_DT = :VSSL_MFSTS.MFST_DT
	AND PORT_CD = :VSSL_MFSTS.PORT_CD
	AND SHPG_AGNT_NBR = :MFST_FRAMES.SHPG_AGNT_NBR;

END;
```

### PU DISP_PENALTY_MSG_DTLS (Procedure, 49 lines)

```plsql
PROCEDURE DISP_PENALTY_MSG_DTLS(V_PORT_CD NUMBER,V_MFST_NBR IN NUMBER,V_MFST_DT IN DATE,V_MFST_TYPE IN NUMBER,V_PENALTY_NBR NUMBER,V_PENALTY_DATE DATE,ERROR_MSG OUT VARCHAR2) IS

  CURSOR DTLS IS SELECT SEQ FROM PENALTY_DTLS WHERE PORT_CD = V_PORT_CD AND PENALTY_NBR = V_PENALTY_NBR AND PENALTY_DATE = V_PENALTY_DATE;

  V_RET 			VARCHAR2 (4000) := NULL;
  V_MSG 			VARCHAR2 (4000) := NULL;
  CR_LR        		VARCHAR2(5) := CHR(13) || CHR(10);
  V_FLASH_ALERT 		NUMBER ;
  V_SHPG_AGNT_NBR		NUMBER;
  V_BL_SEQ 			NUMBER;
  V_AGNT_ARBC_NAME  	VARCHAR2(50);
  V_AMT			NUMBER;
BEGIN

    V_RET := 'بيانات الغرامات  :' || CHR(10)  ;
    V_RET := V_RET ||'....................' || CHR(10);
FOR I IN DTLS LOOP
		SELECT SHPG_AGNT_NBR,AMT INTO V_SHPG_AGNT_NBR,V_AMT FROM PENALTIES
		WHERE  PORT_CD = V_PORT_CD
		AND    PENALTY_NBR	= V_PENALTY_NBR
		AND 	 PENALTY_DATE	= V_PENALTY_DATE
		;

   SELECT NVL(MIN(BL_SEQ),0) INTO V_BL_SEQ FROM VSSL_BLS
   WHERE  PORT_CD   = V_PORT_CD
   AND    MFST_TYPE = V_MFST_TYPE
   AND    MFST_NBR  = V_MFST_NBR
   AND    MFST_DT   = V_MFST_DT
   AND    SHPG_AGNT_NBR = V_SHPG_AGNT_NBR
   AND    BL_STG_CD   = 5
   ;

   SELECT AGNT_ARBC_NAME INTO V_AGNT_ARBC_NAME
   FROM SHPG_AGNTS
   WHERE SHPG_AGNT_NBR = V_SHPG_AGNT_NBR
   ;


   IF V_BL_SEQ = 0 THEN
        ERROR_MSG := 'توجد مشكله بتحديد البوليصه الخاصه لوكيل الشحن';
        RETURN;
   END IF;

    V_RET := V_RET ||  CHR(10) ||I.SEQ ||' - '||' غرامه رقم '||V_PENALTY_NBR|| ' بتاريخ : ' ||TO_CHAR(V_PENALTY_DATE,'MI-MM-YYYY')|| ' قيمة الغرامه '|| V_AMT || ' لوكيل الشحن '|| V_AGNT_ARBC_NAME || ' رقم بوليصه '|| V_BL_SEQ||'.'|| CHR(10);
END LOOP;
    V_MSG := CHR(1000) || V_RET;
    V_RET := INTRFACE.FLASH_ALERT(V_MSG, 'INFORMATION', 1, '  الغرامات  ',
	                              7.5, 0.5, 1, 0.5, 1300, 'r255g0b0', 7);
END;
```

### PU DEL_UNUSED_OWNRS (Procedure, 17 lines)

```plsql
PROCEDURE del_unused_ownrs IS
BEGIN
	DELETE BL_OWNERS BO
	WHERE PORT_CD = :VSSL_MFSTS.PORT_CD
	AND MFST_TYPE = :VSSL_MFSTS.MFST_TYPE
	AND MFST_NBR = :VSSL_MFSTS.MFST_NBR
	AND MFST_DT = :VSSL_MFSTS.MFST_DT
	AND NOT EXISTS( SELECT OWNER_NBR
		FROM VSSL_BLS VB
		WHERE PORT_CD = :VSSL_MFSTS.PORT_CD
		AND MFST_TYPE = :VSSL_MFSTS.MFST_TYPE
		AND MFST_NBR = :VSSL_MFSTS.MFST_NBR
		AND MFST_DT = :VSSL_MFSTS.MFST_DT
		AND VB.OWNER_NBR = BO.OWNER_NBR
		);

END;
```

### PU CHNG_MFST_STG (Procedure, 19 lines)

```plsql
PROCEDURE CHNG_MFST_STG(NEW_STG IN NUMBER) IS
 CHNG_RET NUMBER;
 CURRNT_STG NUMBER;
BEGIN

		CURRNT_STG := :VSSL_MFSTS.MFST_STG_CD;
		:VSSL_MFSTS.MFST_STG_CD := NEW_STG;
		CHNG_RET := SEA_SHPMT.CHNG_MFST_STG(:VSSL_MFSTS.PORT_CD ,:VSSL_MFSTS.MFST_NBR ,
				:VSSL_MFSTS.MFST_DT ,:VSSL_MFSTS.MFST_TYPE, NEW_STG);
		IF CHNG_RET > 0 THEN
			--STR.DISPALERT('تم تغيير مرحلة المانفيست ','INFORMATION');
			STR.DISPARBMSG(18,40,'INFORMATION');
			COMMIT;
		ELSE
			--STR.DISPALERT('لم يمكن تغيير مرحلة المانفيست في قاعدة البيانات','ERROR');
			STR.DISPARBMSG(18,45,'ERROR');
			:VSSL_MFSTS.MFST_STG_CD := CURRNT_STG;
		END IF;
END;
```

### PU CHK_USER_ALWD_OPRTNS (Procedure, 57 lines)

```plsql
PROCEDURE CHK_USER_ALWD_OPRTNS IS
BEGIN


	IF :PARAMETER.P_USER_TYPE = 3 AND :PARAMETER.P_MFST_TYPE NOT IN (2,3,5) 	-- جهة خارية . وكيل شحن
	THEN
		INTRFACE.MAKE_BLOCK_FULL_OPERATION('VSSL_MFSTS',TRUE,FALSE,FALSE);
		INTRFACE.MAKE_BLOCK_QUERY_ONLY('MFST_FRAMES');
		INTRFACE.MAKE_BLOCK_QUERY_ONLY('MFST_ROUTES');


		INTRFACE.MAKE_FIELD_ENTRABLE('VSSL_MFSTS.AGNT_MFST_NBR',FALSE);
		INTRFACE.MAKE_FIELD_ENTRABLE('VSSL_MFSTS.AGNT_MFST_DT',FALSE);
		INTRFACE.MAKE_FIELD_ENTRABLE('VSSL_MFSTS.CAPTAIN_ARBC_NAME',FALSE);
		INTRFACE.MAKE_FIELD_ENTRABLE('VSSL_MFSTS.CAPTAIN_ENG_NAME',FALSE);
		INTRFACE.MAKE_FIELD_ENTRABLE('VSSL_MFSTS.TANKER_GROSS_WT',FALSE);
		INTRFACE.MAKE_FIELD_ENTRABLE('VSSL_MFSTS.TANKER_NET_WT',FALSE);
		INTRFACE.MAKE_FIELD_ENTRABLE('VSSL_MFSTS.SHPG_AGNT_NBR',FALSE);
		INTRFACE.MAKE_FIELD_ENTRABLE('VSSL_MFSTS.SHIP_CD' ,FALSE);
		INTRFACE.MAKE_FIELD_ENTRABLE('VSSL_MFSTS.VYG_NBR',FALSE);
		INTRFACE.MAKE_FIELD_ENTRABLE('VSSL_MFSTS.ARRVL_DT',FALSE);
		INTRFACE.MAKE_FIELD_ENTRABLE('VSSL_MFSTS.MFST_RMRKS',FALSE);
		IF :VSSL_MFSTS.MFST_TYPE IN (2,3,5)
		THEN
			INTRFACE.MAKE_FIELD_ENTRABLE('VSSL_MFSTS.DPTR_DT',FALSE);
		ELSE
			INTRFACE.MAKE_FIELD_ENTRABLE('VSSL_MFSTS.UNLD_DT' ,FALSE);
		END IF;
	ELSIF :PARAMETER.P_USER_TYPE <> 3 OR (:PARAMETER.P_USER_TYPE = 3 AND :PARAMETER.P_MFST_TYPE IN (2,3,5)) THEN
		INTRFACE.MAKE_BLOCK_FULL_OPERATION('VSSL_MFSTS',TRUE,TRUE,FALSE);
		INTRFACE.MAKE_FIELD_ENTRABLE('VSSL_MFSTS.AGNT_MFST_NBR',TRUE);
		INTRFACE.MAKE_FIELD_ENTRABLE('VSSL_MFSTS.AGNT_MFST_DT',TRUE);
		INTRFACE.MAKE_FIELD_ENTRABLE('VSSL_MFSTS.CAPTAIN_ARBC_NAME',TRUE);
		INTRFACE.MAKE_FIELD_ENTRABLE('VSSL_MFSTS.CAPTAIN_ENG_NAME',TRUE);
		INTRFACE.MAKE_FIELD_ENTRABLE('VSSL_MFSTS.TANKER_GROSS_WT',TRUE);
		INTRFACE.MAKE_FIELD_ENTRABLE('VSSL_MFSTS.TANKER_NET_WT',TRUE);
 		IF :PARAMETER.P_USER_TYPE <> 3 THEN
			INTRFACE.MAKE_FIELD_ENTRABLE('VSSL_MFSTS.SHPG_AGNT_NBR',TRUE);
		ELSE
			INTRFACE.MAKE_FIELD_ENTRABLE('VSSL_MFSTS.SHPG_AGNT_NBR',FALSE);
		END IF;
		INTRFACE.MAKE_FIELD_ENTRABLE('VSSL_MFSTS.SHIP_CD' ,TRUE);
		INTRFACE.MAKE_FIELD_ENTRABLE('VSSL_MFSTS.VYG_NBR',TRUE);
		INTRFACE.MAKE_FIELD_ENTRABLE('VSSL_MFSTS.ARRVL_DT',TRUE);
		INTRFACE.MAKE_FIELD_ENTRABLE('VSSL_MFSTS.MFST_RMRKS',TRUE);

		IF :VSSL_MFSTS.MFST_TYPE IN (2,3,5)
		THEN
			INTRFACE.MAKE_FIELD_ENTRABLE('VSSL_MFSTS.DPTR_DT',TRUE);
		ELSE
			INTRFACE.MAKE_FIELD_ENTRABLE('VSSL_MFSTS.UNLD_DT' ,TRUE);
		END IF;

		INTRFACE.MAKE_BLOCK_FULL_OPERATION('MFST_FRAMES',TRUE,TRUE,TRUE);
		INTRFACE.MAKE_BLOCK_FULL_OPERATION('MFST_ROUTES',TRUE,TRUE,TRUE);
	END IF;
END;
```

### PU CHK_LOAD_PERMITS (Function, 38 lines)

```plsql
FUNCTION CHK_LOAD_PERMITS RETURN BOOLEAN IS
 TMP_COUNT NUMBER;
 LP_NBR NUMBER;
 LP_DT DATE;
BEGIN
 IF :VSSL_MFSTS.MFST_TYPE <> 5 THEN
  RETURN TRUE;
 END IF;
 SELECT COUNT(*) INTO TMP_COUNT FROM DUAL WHERE EXISTS(
 SELECT PERMIT_NBR FROM LOAD_PERMITS
 WHERE PORT_CD = :VSSL_MFSTS.PORT_CD AND MFST_TYPE = :VSSL_MFSTS.MFST_TYPE AND
       MFST_NBR = :VSSL_MFSTS.MFST_NBR AND MFST_DT = :VSSL_MFSTS.MFST_DT
 );
 IF TMP_COUNT = 0 THEN
  --STR.DISPALERT('لا يوجد تصاريح تحميل على المانفيست','ERROR');
  STR.DISPARBMSG(18,322,'ERROR');
  RETURN FALSE;
 END IF;
 BEGIN
  SELECT PERMIT_NBR,PERMIT_DT INTO LP_NBR,LP_DT
  FROM LOAD_PERMITS
  WHERE PORT_CD = :VSSL_MFSTS.PORT_CD AND MFST_TYPE = :VSSL_MFSTS.MFST_TYPE AND
        MFST_NBR = :VSSL_MFSTS.MFST_NBR AND MFST_DT = :VSSL_MFSTS.MFST_DT AND NOT EXISTS(
        SELECT PRCSD_ITEM_SEQ
        FROM TRANSHP_ITEMS
        WHERE TRANSHP_ITEMS.PORT_CD = LOAD_PERMITS.PORT_CD AND
              TRANSHP_ITEMS.PERMIT_NBR = LOAD_PERMITS.PERMIT_NBR AND
              TRANSHP_ITEMS.PERMIT_DT = LOAD_PERMITS.PERMIT_DT) AND ROWNUM=1;
  IF LP_NBR IS NOT NULL THEN
   STR.DISPALERT('يوجد تصريح تحميل برقم ' || LP_NBR || ' وتاريخ ' || TO_CHAR(LP_DT,'MI-MM-RRRR') || 'على المانفيست ولا يوجد أصناف مسافنة عليه','ERROR');
   RETURN FALSE;
  END IF;
 EXCEPTION
  WHEN NO_DATA_FOUND THEN
   NULL;
 END;
 RETURN TRUE;
END;
```

### PU CHK_FRAME_EXIST (Function, 17 lines)

```plsql
FUNCTION CHK_FRAME_EXIST RETURN BOOLEAN IS
R_COUNT NUMBER;
BEGIN

	SELECT COUNT(*)
	INTO R_COUNT
	FROM MFST_FRAMES
	WHERE PORT_CD = :VSSL_MFSTS.PORT_CD
	AND MFST_TYPE = :VSSL_MFSTS.MFST_TYPE
	AND MFST_NBR = :VSSL_MFSTS.MFST_NBR
	AND MFST_DT = :VSSL_MFSTS.MFST_DT;

	IF R_COUNT < 1 THEN RETURN FALSE; ELSE RETURN TRUE; END IF;

EXCEPTION
	WHEN NO_DATA_FOUND THEN RETURN FALSE;
END;
```

### PU CHK_FRAME_CNTNRS (Procedure, 12 lines)

```plsql
PROCEDURE CHK_FRAME_CNTNRS IS

BEGIN
	IF :AGNT_TOT_CNTNRS >= 0 AND :AGNT_TOT_CNTNRS < :ACTL_RGSTRD_CNTNRS
	THEN
		--STR.DISPALERT('لا يمكن تعديل عدد الحاويات ليصبح أقل من المسجل فعليا بالمانفيست..لتتمكن من ذلك يجب حذف الزيادة أولا','ERROR');
		STR.DISPARBMSG(18,35,'ERROR');
		RAISE FORM_TRIGGER_FAILURE;
	END IF;


END;
```

### PU CHK_FRAME_BLS (Procedure, 19 lines)

```plsql
PROCEDURE CHK_FRAME_BLS IS
TOT_FRAME_BLS NUMBER;
BEGIN

	TOT_FRAME_BLS := :AGNT_TOT_BLS + :EXCESS_BLS + :SHORTAGE_BLS;
	IF :MFST_FRAMES.SHPG_AGNT_NBR IS NOT NULL AND TOT_FRAME_BLS = 0 AND  (:VSSL_MFSTS.MFST_TYPE != 5 AND NOT ( :VSSL_MFSTS.MFST_TYPE = 2 AND :AGNT_TOT_LDPRMTS > 0))
	THEN
		--STR.DISPALERT('لا يمكن تسجيل الوكيل بدون تحديد عدد البوالص المسموح له بتسجيلها على المانفيست','ERROR');
		STR.DISPARBMSG(18,25,'ERROR');
		RAISE FORM_TRIGGER_FAILURE;
	ELSIF TOT_FRAME_BLS >= 0 AND TOT_FRAME_BLS < :ACTL_RGSTRD_BLS
	THEN
		--STR.DISPALERT('لا يمكن تعديل عدد البوالص ليصبح أقل من المسجل فعليا بالمانفيست..لتتمكن من ذلك يجب حذف الزيادة أولا','ERROR');
		STR.DISPARBMSG(18,30,'ERROR');
		RAISE FORM_TRIGGER_FAILURE;
	END IF;


END;
```

### PU CHECH_SUSP_SHIPS (Procedure, 57 lines)

```plsql
PROCEDURE CHECH_SUSP_SHIPS IS

V_SUSP_COUNT NUMBER ;

V_STD_NAME VARCHAR2(2000);
V_IMO_CD VARCHAR2(100);

BEGIN

IF USER <> 'APPDEV44' THEN -- for testing

	SELECT VSSL_STD_NAME , NVL(IMO_CD,-1)
	INTO	 V_STD_NAME , V_IMO_CD
	FROM 	SHIPS
	WHERE PORT_CD = :VSSL_MFSTS.PORT_CD
	AND		SHIP_CD = :VSSL_MFSTS.SHIP_CD;

  SELECT COUNT(*)
  INTO V_SUSP_COUNT
  FROM SUSP_SHIPS
	WHERE
	(
				(SUSP_SHIPS.IMO_CD = V_IMO_CD )
	OR 		(SUSP_SHIPS.VSSL_STD_NAME =V_STD_NAME )
	OR 		(SUSP_SHIPS.VSSL_ARABIC_NAME = :VSSL_MFSTS.VSSL_ARBC_NAME2)
	OR 		(SUSP_SHIPS.VSSL_ENG_NAME = :VSSL_MFSTS.SHP_VSSL_ENG_NAME)

	OR 		(SUSP_SHIPS.OLD_STD_NAME =V_STD_NAME )
	OR 		(SUSP_SHIPS.OLD_ARABIC_NAME = :VSSL_MFSTS.VSSL_ARBC_NAME2)
	OR 		(SUSP_SHIPS.OLD_ENG_NAME = :VSSL_MFSTS.SHP_VSSL_ENG_NAME)

	)
	AND	SUSP_SHIPS.SUSP_STATUS = 1
	;

	IF V_SUSP_COUNT > 0 THEN
		--- الموظف مدير جمرك أو مساعد مدير جمرك
		IF 		:PARAMETER.P_USER_TYPE = 2
			AND :PARAMETER.P_CLASS_CD = 1
			AND :PARAMETER.P_JOB_ID IN ( 8 , 39 ) THEN
				STR.DISPALERT('تنبيه : الباخرة مشبوهه ', 'ERROR');
		ELSE
				--STR.DISPALERT('لا يمكنك التعامل مع هذه الباخرة في الوقت الحالي', 'ERROR');
				STR.DISPARBMSG(18,998,'ERROR');
				RAISE Form_Trigger_Failure;
		END IF;
	END IF;

--EXCEPTION

	--WHEN OTHERS THEN

	--	NULL;

END IF;

END;
```

### PU CHANGE_BLOCK_ITEMS_PROPS (Procedure, 46 lines)

```plsql
PROCEDURE CHANGE_BLOCK_ITEMS_PROPS(CUR_BLK VARCHAR2,PROP NUMBER,ENABLE_VALUE BOOLEAN) IS
 ITM_CANVAS VARCHAR2(80);
 CURR_ITM VARCHAR2(80);
 NAV_ITMS VARCHAR2(80);
BEGIN
 CURR_ITM := GET_BLOCK_PROPERTY(CUR_BLK,FIRST_ITEM);
 IF CURR_ITM IS NULL THEN
  RETURN;
 ELSE
  ITM_CANVAS := GET_ITEM_PROPERTY(CUR_BLK || '.' || CURR_ITM,ITEM_CANVAS);
  NAV_ITMS := GET_ITEM_PROPERTY(CUR_BLK || '.' || CURR_ITM,NAVIGABLE);
  IF ITM_CANVAS IS NOT NULL AND NAV_ITMS = 'TRUE' THEN
   IF ENABLE_VALUE THEN
    IF GET_ITEM_PROPERTY(CUR_BLK || '.' || CURR_ITM,PROP) = 'FALSE' THEN
     SET_ITEM_PROPERTY(CUR_BLK || '.' || CURR_ITM,PROP,PROPERTY_TRUE);
     :PARAMETER.RESET_ITEMS := :PARAMETER.RESET_ITEMS || CURR_ITM || ',';
    END IF;
   ELSE
    IF GET_ITEM_PROPERTY(CUR_BLK || '.' || CURR_ITM,PROP) = 'TRUE' THEN
     SET_ITEM_PROPERTY(CUR_BLK || '.' || CURR_ITM,PROP,PROPERTY_FALSE);
     :PARAMETER.RESET_ITEMS := :PARAMETER.RESET_ITEMS || CURR_ITM || ',';
    END IF;
   END IF;
  END IF;
 END IF;
 WHILE CURR_ITM IS NOT NULL LOOP
  CURR_ITM := GET_ITEM_PROPERTY(CUR_BLK || '.' || CURR_ITM,NEXTITEM);
  IF CURR_ITM IS NOT NULL THEN
   ITM_CANVAS := GET_ITEM_PROPERTY(CUR_BLK || '.' || CURR_ITM,ITEM_CANVAS);
   NAV_ITMS := GET_ITEM_PROPERTY(CUR_BLK || '.' || CURR_ITM,NAVIGABLE);
   IF ITM_CANVAS IS NOT NULL AND NAV_ITMS = 'TRUE' THEN
    IF ENABLE_VALUE THEN
     IF GET_ITEM_PROPERTY(CUR_BLK || '.' || CURR_ITM,PROP) = 'FALSE' THEN
      SET_ITEM_PROPERTY(CUR_BLK || '.' || CURR_ITM,PROP,PROPERTY_TRUE);
      :PARAMETER.RESET_ITEMS := :PARAMETER.RESET_ITEMS || CURR_ITM || ',';
     END IF;
    ELSE
     IF GET_ITEM_PROPERTY(CUR_BLK || '.' || CURR_ITM,PROP) = 'TRUE' THEN
      SET_ITEM_PROPERTY(CUR_BLK || '.' || CURR_ITM,PROP,PROPERTY_FALSE);
      :PARAMETER.RESET_ITEMS := :PARAMETER.RESET_ITEMS || CURR_ITM || ',';
     END IF;
    END IF;
   END IF;
  END IF;
 END LOOP;
END;
```

### PU CALL_SHIPS_LOV (Procedure, 53 lines)

```plsql
PROCEDURE CALL_SHIPS_LOV IS
RET NUMBER;
   pl_id   ParamList;

 BEGIN
   pl_id := Get_Parameter_List('LOV_SHIP');
   IF Id_Null(pl_id) THEN
     pl_id := Create_Parameter_List('LOV_SHIP');
     IF Id_Null(pl_id) THEN
       ret := Str.Dispalert('Error creating parameter list LOV_SHIP ', 'SYSTEM_ERROR');
       RAISE Form_Trigger_Failure;
     END IF;

   Add_Parameter(pl_id, 'WINDOW_TITLE ', TEXT_PARAMETER,'قائمة البواخر');
   Add_Parameter(pl_id, 'WINDOW_WIDTH ', TEXT_PARAMETER, 7);
   Add_Parameter(pl_id, 'WINDOW_X_POS', TEXT_PARAMETER, 1.5);
   Add_Parameter(pl_id, 'WINDOW_Y_POS', TEXT_PARAMETER, .8);
   ADD_PARAMETER(PL_ID,'P_PORT_CD',TEXT_PARAMETER,:VSSL_MFSTS.PORT_CD);

IF :PARAMETER.P_MFST_TYPE = 3						-- OIL EXPORT MFST TYPE
THEN
      ADD_PARAMETER(PL_ID,'P_SHIP_TYPE',TEXT_PARAMETER,2);	-- OIL SHIPS ONLY
ELSIF :PARAMETER.P_MFST_TYPE in(1,2) AND :PARAMETER.P_TRNFRD_MFST IS NOT NULL	-- TRANSFERED MFST FROM ANOTHER PORT
THEN
      ADD_PARAMETER(PL_ID,'P_SHIP_TYPE',TEXT_PARAMETER,5);	-- OIL SHIPS ONLY
END IF;

IF (:SYSTEM.MODE <> 'ENTER_QUERY')
THEN
      ADD_PARAMETER(PL_ID,'P_STATUS',TEXT_PARAMETER,1);
END IF;


   CALL_FORM('LOV_SHIPS.fmx ',
              no_hide,
              no_replace,
              no_query_only,
              pl_id);

IF :GLOBAL.SHIP_CD IS NOT NULL
THEN
	:SHIP_CD := :GLOBAL.SHIP_CD;
	DSP_SHIP_DATA;

END IF;

   Destroy_Parameter_List(pl_id);
   ELSE
     ret := Str.DispAlert('Parameter list '||'LOV_SHIP'||' already EXISTS!','INFORMATION');
     RAISE Form_Trigger_Failure;
   END IF;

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
   Add_Parameter(pl_id, 'P_MFST_NBR', TEXT_PARAMETER, :VSSL_MFSTS.MFST_NBR);
  Add_Parameter(pl_id, 'P_MFST_TYPE', TEXT_PARAMETER, :VSSL_MFSTS.MFST_TYPE);
   Add_Parameter(pl_id, 'P_PORT_CD', TEXT_PARAMETER, :VSSL_MFSTS.PORT_CD);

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

### PU CALL_MFST_ERRS_LOV (Procedure, 37 lines)

```plsql
PROCEDURE CALL_MFST_ERRS_LOV IS
RET NUMBER;
  pl_id   ParamList;

 BEGIN
   pl_id := Get_Parameter_List('VSSL_ERRS');
   IF Id_Null(pl_id) THEN
     pl_id := Create_Parameter_List('VSSL_ERRS');
     IF Id_Null(pl_id) THEN
       ret := Str.Dispalert('Error creating parameter list LOV_VSSL_ERRS ', 'SYSTEM_ERROR');
       RAISE Form_Trigger_Failure;
     END IF;

   Add_Parameter(pl_id, 'WINDOW_TITLE ', TEXT_PARAMETER,'قائمة أخطاء المانفست ');
   Add_Parameter(pl_id, 'WINDOW_WIDTH ', TEXT_PARAMETER, 7.5);
   Add_Parameter(pl_id, 'ROW_COUNT', TEXT_PARAMETER, 12);
   Add_Parameter(pl_id, 'WINDOW_X_POS', TEXT_PARAMETER, .5);
   Add_Parameter(pl_id, 'WINDOW_Y_POS', TEXT_PARAMETER, 1.0);
   Add_Parameter(pl_id, 'P_MFST_NBR', TEXT_PARAMETER, :VSSL_MFSTS.MFST_NBR);
   Add_Parameter(pl_id, 'P_MFST_TYPE', TEXT_PARAMETER, :VSSL_MFSTS.MFST_TYPE);
   Add_Parameter(pl_id, 'P_PORT_CD', TEXT_PARAMETER, :VSSL_MFSTS.PORT_CD);
   Add_Parameter(pl_id, 'P_MFST_DT', TEXT_PARAMETER, :VSSL_MFSTS.MFST_DT);

 CALL_FORM('LOV_SEA_MFST_LOG.fmx ',
              no_hide,
              no_replace,
              no_query_only,
              pl_id);



   Destroy_Parameter_List(pl_id);
   ELSE
     --ret := Str.DispAlert('Parameter list '||pl_name||' already EXISTS!','INFORMATION');
     RAISE Form_Trigger_Failure;
   END IF;
 END;
```

### PU CALL_LOAD_PERMITS_LOV (Procedure, 26 lines)

```plsql
PROCEDURE CALL_LOAD_PERMITS_LOV IS
 RET NUMBER;
 PL_ID PARAMLIST;
BEGIN
 PL_ID := GET_PARAMETER_LIST('LOV_LOAD_PERMITS');
 IF ID_NULL(PL_ID) THEN
  PL_ID := CREATE_PARAMETER_LIST('LOV_LOAD_PERMITS');
  IF ID_NULL(PL_ID) THEN
   RET := STR.DISPALERT('Error creating parameter list LOV_LOAD_PERMITS','SYSTEM_ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  ADD_PARAMETER(PL_ID,'WINDOW_TITLE',TEXT_PARAMETER,'قائمة تصاريح تحميل المسافنة');
  ADD_PARAMETER(PL_ID,'WINDOW_WIDTH',TEXT_PARAMETER,7.5);
  ADD_PARAMETER(PL_ID,'WINDOW_X_POS',TEXT_PARAMETER,.6);
  ADD_PARAMETER(PL_ID,'WINDOW_Y_POS',TEXT_PARAMETER,1);
  ADD_PARAMETER(PL_ID,'P_PORT_CD',TEXT_PARAMETER,:VSSL_MFSTS.PORT_CD);
  ADD_PARAMETER(PL_ID,'P_MFST_TYPE',TEXT_PARAMETER,:VSSL_MFSTS.MFST_TYPE);
  ADD_PARAMETER(PL_ID,'P_MFST_NBR',TEXT_PARAMETER,:VSSL_MFSTS.MFST_NBR);
  ADD_PARAMETER(PL_ID,'P_MFST_DT',TEXT_PARAMETER,:VSSL_MFSTS.MFST_DT);
  CALL_FORM('LOV_SEA_LOAD_PERMITS.FMX',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID);
  DESTROY_PARAMETER_LIST(PL_ID);
 ELSE
  RET := STR.DISPALERT('Parameter list '||'LOV_LOAD_PERMITS'||' already;exists!','INFORMATION');
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
END;
```

### PU CALL_FRGN_PORTS_LOV (Procedure, 25 lines)

```plsql
PROCEDURE CALL_FRGN_PORTS_LOV(V_CTRY_CD NUMBER,V_STATUS NUMBER) IS
 RET NUMBER;
 PL_ID PARAMLIST;
BEGIN
 PL_ID := GET_PARAMETER_LIST('LOV_CTR_FORIEGN_PORT');
 IF ID_NULL(PL_ID) THEN
  PL_ID := CREATE_PARAMETER_LIST('LOV_CTR_FORIEGN_PORT');
  IF ID_NULL(PL_ID) THEN
   RET := STR.DISPALERT('Error creating parameter list LOV_CTR_FORIEGN_PORT ','SYSTEM_ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  ADD_PARAMETER(PL_ID,'WINDOW_TITLE',TEXT_PARAMETER,'قائمة الموانئ البحرية في الدولة المعروضة');
  ADD_PARAMETER(PL_ID,'WINDOW_WIDTH',TEXT_PARAMETER,5);
  ADD_PARAMETER(PL_ID,'WINDOW_X_POS',TEXT_PARAMETER,1.5);
  ADD_PARAMETER(PL_ID,'WINDOW_Y_POS',TEXT_PARAMETER,.8);
  ADD_PARAMETER(PL_ID,'P_PORT_TYPE_CD',TEXT_PARAMETER,1);		-- SEA PORTS ONLY
  ADD_PARAMETER(PL_ID,'P_CTRY_CD',TEXT_PARAMETER,V_CTRY_CD);
  ADD_PARAMETER(PL_ID,'P_STATUS',TEXT_PARAMETER,V_STATUS);
  CALL_FORM('LOV_SEA_FRGN_PORTS.FMX',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID);
  DESTROY_PARAMETER_LIST(PL_ID);
 ELSE
  RET := STR.DISPALERT('Parameter list '||'LOV_FORIEGN_PORTS1'||' already exists!','INFORMATION');
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
END CALL_FRGN_PORTS_LOV;
```

### PU CALL_CTRY_LOV (Procedure, 23 lines)

```plsql
PROCEDURE CALL_CTRY_LOV(V_STATUS NUMBER) IS
 RET NUMBER;
 PL_ID PARAMLIST;
BEGIN
 PL_ID := GET_PARAMETER_LIST('CTR_LOV');
 IF ID_NULL(PL_ID) THEN
  PL_ID := CREATE_PARAMETER_LIST('CTR_LOV');
  IF ID_NULL(PL_ID) THEN
   RET := STR.DISPALERT('Error creating parameter list CTR_LOV','SYSTEM_ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  ADD_PARAMETER(PL_ID,'WINDOW_TITLE',TEXT_PARAMETER,'قائمة الدول');
  ADD_PARAMETER(PL_ID,'WINDOW_WIDTH',TEXT_PARAMETER,4.8);
  ADD_PARAMETER(PL_ID,'WINDOW_X_POS',TEXT_PARAMETER,1.5);
  ADD_PARAMETER(PL_ID,'WINDOW_Y_POS',TEXT_PARAMETER,.8);
  ADD_PARAMETER(PL_ID,'STATUS',TEXT_PARAMETER,V_STATUS);
  CALL_FORM('LOV_COUNTRIES.FMX',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID);
  DESTROY_PARAMETER_LIST(PL_ID);
 ELSE
  RET := STR.DISPALERT('Parameter list '||'CTRY_LOV'||' already exists!','INFORMATION');
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
END CALL_CTRY_LOV;
```

### PU CALL_CNTNRS_LOV (Procedure, 41 lines)

```plsql
PROCEDURE CALL_CNTNRS_LOV IS
  RET NUMBER;
  pl_id   ParamList;

 BEGIN
   pl_id := Get_Parameter_List('VSSL_CNTNRS');
   IF Id_Null(pl_id) THEN
     pl_id := Create_Parameter_List('VSSL_CNTNRS');
     IF Id_Null(pl_id) THEN
       ret := Str.Dispalert('Error creating parameter list LOV_VSSL_MFSTS ', 'SYSTEM_ERROR');
       RAISE Form_Trigger_Failure;
     END IF;

   Add_Parameter(pl_id, 'WINDOW_TITLE ', TEXT_PARAMETER,'قائمة الحاويـــات');
   Add_Parameter(pl_id, 'WINDOW_WIDTH ', TEXT_PARAMETER, 7.3);
   Add_Parameter(pl_id, 'ROW_COUNT', TEXT_PARAMETER, 12);
   Add_Parameter(pl_id, 'WINDOW_X_POS', TEXT_PARAMETER, .5);
   Add_Parameter(pl_id, 'WINDOW_Y_POS', TEXT_PARAMETER, 1.0);
   Add_Parameter(pl_id, 'P_MFST_NBR', TEXT_PARAMETER, :VSSL_MFSTS.MFST_NBR);
   Add_Parameter(pl_id, 'P_MFST_TYPE', TEXT_PARAMETER, :VSSL_MFSTS.MFST_TYPE);
   Add_Parameter(pl_id, 'P_PORT_CD', TEXT_PARAMETER, :VSSL_MFSTS.PORT_CD);
   Add_Parameter(pl_id, 'P_MFST_DT', TEXT_PARAMETER, :VSSL_MFSTS.MFST_DT);
   IF :GLOBAL.CURR_BLOCK = 'MFST_FRAMES' AND :MFST_FRAMES.SHPG_AGNT_NBR IS NOT NULL
   THEN
	   Add_Parameter(pl_id, 'P_SHPG_AGNT_NBR', TEXT_PARAMETER, :MFST_FRAMES.SHPG_AGNT_NBR);
   END IF;

   CALL_FORM('LOV_VSSL_CNTNRS.fmx ',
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

### PU CALL_BLS_LOV (Procedure, 40 lines)

```plsql
PROCEDURE CALL_BLS_LOV IS
  RET NUMBER;
  pl_id   ParamList;

 BEGIN
   pl_id := Get_Parameter_List('VSSL_BLS');
   IF Id_Null(pl_id) THEN
     pl_id := Create_Parameter_List('VSSL_BLS');
     IF Id_Null(pl_id) THEN
       ret := Str.Dispalert('Error creating parameter list LOV_VSSL_MFSTS ', 'SYSTEM_ERROR');
       RAISE Form_Trigger_Failure;
     END IF;

   Add_Parameter(pl_id, 'WINDOW_TITLE ', TEXT_PARAMETER,'قائمة البـــوالص ');
   Add_Parameter(pl_id, 'WINDOW_WIDTH ', TEXT_PARAMETER, 7.5);
   Add_Parameter(pl_id, 'ROW_COUNT', TEXT_PARAMETER, 12);
   Add_Parameter(pl_id, 'WINDOW_X_POS', TEXT_PARAMETER, .5);
   Add_Parameter(pl_id, 'WINDOW_Y_POS', TEXT_PARAMETER, 1.0);
   Add_Parameter(pl_id, 'P_MFST_NBR', TEXT_PARAMETER, :VSSL_MFSTS.MFST_NBR);
   Add_Parameter(pl_id, 'P_MFST_TYPE', TEXT_PARAMETER, :VSSL_MFSTS.MFST_TYPE);
   Add_Parameter(pl_id, 'P_PORT_CD', TEXT_PARAMETER, :VSSL_MFSTS.PORT_CD);
   Add_Parameter(pl_id, 'P_MFST_DT', TEXT_PARAMETER, :VSSL_MFSTS.MFST_DT);
   IF :GLOBAL.CURR_BLOCK = 'MFST_FRAMES' AND :MFST_FRAMES.SHPG_AGNT_NBR IS NOT NULL
   THEN
	   Add_Parameter(pl_id, 'P_SHPG_AGNT_NBR', TEXT_PARAMETER, :MFST_FRAMES.SHPG_AGNT_NBR);
   END IF;
   CALL_FORM('LOV_VSSL_BLS.fmx ',
              no_hide,
              no_replace,
              no_query_only,
              pl_id);



   Destroy_Parameter_List(pl_id);
   ELSE
     --ret := Str.DispAlert('Parameter list '||pl_name||' already EXISTS!','INFORMATION');
     RAISE Form_Trigger_Failure;
   END IF;
 END;
```

### PU CALL_AGNTS_LOV (Procedure, 29 lines)

```plsql
PROCEDURE CALL_AGNTS_LOV IS
 PL_ID PARAMLIST;
 PL_NAME VARCHAR2(100) := 'AGNT_LOV';
 RET NUMBER;
BEGIN
 PL_ID := GET_PARAMETER_LIST(PL_NAME);
 IF ID_NULL(PL_ID) THEN
  PL_ID := CREATE_PARAMETER_LIST(PL_NAME);
  IF ID_NULL(PL_ID) THEN
   RET := STR.DISPALERT('Error creating parameter list ' || PL_NAME,'SYSTEM_ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;

  ADD_PARAMETER(PL_ID,'P_AGENT_TYPE',TEXT_PARAMETER,9);
  ADD_PARAMETER(PL_ID,'P_AGENT_STATUS',TEXT_PARAMETER,2);
  ADD_PARAMETER(PL_ID,'WINDOW_WIDTH',TEXT_PARAMETER,4.5);
  ADD_PARAMETER(PL_ID,'ROW_COUNT',TEXT_PARAMETER,12);
  ADD_PARAMETER(PL_ID,'WINDOW_X_POS',TEXT_PARAMETER,1.8);
  ADD_PARAMETER(PL_ID,'WINDOW_Y_POS',TEXT_PARAMETER,0.8);
  ADD_PARAMETER(PL_ID,'WINDOW_TITLE',TEXT_PARAMETER,'قائمة إختيار وكلاء الشحن');

  CALL_FORM('LOV_SHPG_AGNTS.FMX',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID);

  DESTROY_PARAMETER_LIST(PL_ID);
 ELSE
  RET := STR.DISPALERT('Parameter list ' || PL_NAME || ' already EXISTS!','INFORMATION');
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
END;
```

### PU APPROVE_EXCESS_BLS_AGNT (Procedure, 16 lines)

```plsql
PROCEDURE APPROVE_EXCESS_BLS_AGNT IS
BEGIN
 	IF :VSSL_MFSTS.EDI_ACCOUNT_ID IS NOT NULL AND :VSSL_MFSTS.EDI_STA_CD <> 9 THEN
		SEA_SHPMT.ENABLE_MAFAME;
	END IF;
	UPDATE VSSL_BLS SET BL_STG_CD = 5 ,  EDI_STA_CD=DECODE(EDI_STA_CD,11,11,1)
	WHERE PORT_CD = :VSSL_MFSTS.PORT_CD AND MFST_TYPE = :VSSL_MFSTS.MFST_TYPE
	AND MFST_NBR = :VSSL_MFSTS.MFST_NBR AND MFST_DT = :VSSL_MFSTS.MFST_DT
	AND SHPG_AGNT_NBR = :MFST_FRAMES.SHPG_AGNT_NBR
	AND BL_STG_CD = 4;


	SEA_SHPMT.DISABLE_MAFAME;


END;
```

### PU APPROVE_EXCESS_BLS (Procedure, 14 lines)

```plsql
PROCEDURE APPROVE_EXCESS_BLS IS
BEGIN
	IF :VSSL_MFSTS.EDI_ACCOUNT_ID IS NOT NULL AND :VSSL_MFSTS.EDI_STA_CD <> 9 THEN
		SEA_SHPMT.ENABLE_MAFAME;
	END IF;
	UPDATE VSSL_BLS
	SET BL_STG_CD = 5 , EDI_STA_CD=DECODE(EDI_STA_CD,11,11,1)
	WHERE PORT_CD = :VSSL_MFSTS.PORT_CD AND MFST_TYPE = :VSSL_MFSTS.MFST_TYPE
	AND MFST_NBR = :VSSL_MFSTS.MFST_NBR AND MFST_DT = :VSSL_MFSTS.MFST_DT
	AND  BL_STG_CD = 4;


	SEA_SHPMT.DISABLE_MAFAME;
END;
```

### PU ADJ_FUNS (Procedure, 321 lines)

```plsql
PROCEDURE adj_funs IS
TOT_FRAME_BLS NUMBER;
TOT_RGSTRD_BLS NUMBER;
TRI_COUNT NUMBER;
CURR_BLOCK VARCHAR2(100);
CURR_BLOCK1 VARCHAR2(100);

BEGIN
	CURR_BLOCK := :SYSTEM.CURSOR_BLOCK;
	TMPLT.ENABLE_ALL_FUNS;

	IF :VSSL_MFSTS.MFST_STG_CD = 1 THEN


		TMPLT.ENABLE_FUN('CD5_TRNFR2AGNT');
		TMPLT.DISABLE_FUN('CD10_TRNFR2REVIEW');
		TMPLT.DISABLE_FUN('CD15_BACK2AGNT');
		TMPLT.DISABLE_FUN('CD25_CRCT_UNLD_DT');
		TMPLT.ENABLE_FUN('CD30_OPEN_SHIPS_FRM');
		TMPLT.DISABLE_FUN('CD50_ACPT_MFST');
		TMPLT.DISABLE_FUN('UPDT_MFST_HDR');
		TMPLT.DISABLE_FUN('PRINT_UNLOAD_PERMIT');
		TMPLT.DISABLE_FUN('PRINT_TRAVEL_PERMIT');

	ELSIF :VSSL_MFSTS.MFST_STG_CD = 2 THEN
		TMPLT.DISABLE_FUN('PRINT_UNLOAD_PERMIT');
		TMPLT.DISABLE_FUN('PRINT_TRAVEL_PERMIT');
--		TMPLT.ENABLE_FUN('PRINT_TRAVEL_PERMIT');--
		IF :VSSL_MFSTS.SHPG_AGNT_NBR = :PARAMETER.P_SHPG_AGNT_NBR
			OR :PARAMETER.P_SHPG_AGNT_NBR IS NULL
		THEN
		TMPLT.ENABLE_FUN('CD10_TRNFR2REVIEW');
		ELSE
		TMPLT.DISABLE_FUN('CD10_TRNFR2REVIEW');
		END IF;

		TMPLT.DISABLE_FUN('CD5_TRNFR2AGNT');
		TMPLT.DISABLE_FUN('CD15_BACK2AGNT');
		TMPLT.DISABLE_FUN('CD25_CRCT_UNLD_DT');
		IF :VSSL_MFSTS.MFST_TYPE NOT IN (2,3,5) THEN
			TMPLT.DISABLE_FUN('CD30_OPEN_SHIPS_FRM');
		END IF;

		TMPLT.DISABLE_FUN('CD50_ACPT_MFST');
		TMPLT.DISABLE_FUN('UPDT_MFST_HDR');

		-- Begin Added on 22-9-2007
		IF :PARAMETER.P_USER_TYPE <> 3
		THEN
		TMPLT.ENABLE_FUN('CD25_CRCT_UNLD_DT');
		END IF;

		-- End Added on 22-9-2007

	ELSIF :VSSL_MFSTS.MFST_STG_CD = 3 THEN
		TMPLT.DISABLE_FUN('PRINT_UNLOAD_PERMIT');
		TMPLT.DISABLE_FUN('PRINT_TRAVEL_PERMIT');
		TMPLT.DISABLE_FUN('CD5_TRNFR2AGNT');

		IF :VSSL_MFSTS.SHPG_AGNT_NBR = :PARAMETER.P_SHPG_AGNT_NBR
			OR :PARAMETER.P_SHPG_AGNT_NBR IS NULL
		THEN
		TMPLT.ENABLE_FUN('CD10_TRNFR2REVIEW');
		ELSE
		TMPLT.DISABLE_FUN('CD10_TRNFR2REVIEW');
		END IF;

		TMPLT.DISABLE_FUN('CD15_BACK2AGNT');
		TMPLT.DISABLE_FUN('CD25_CRCT_UNLD_DT');
		TMPLT.DISABLE_FUN('CD30_OPEN_SHIPS_FRM');
		TMPLT.DISABLE_FUN('CD50_ACPT_MFST');
		TMPLT.DISABLE_FUN('UPDT_MFST_HDR');

	ELSIF  :VSSL_MFSTS.MFST_STG_CD = 4 THEN

		TMPLT.ENABLE_FUN('CD15_BACK2AGNT');
		TMPLT.ENABLE_FUN('CD50_ACPT_MFST');
		TMPLT.DISABLE_FUN('CD5_TRNFR2AGNT');
		TMPLT.DISABLE_FUN('CD10_TRNFR2REVIEW');
		TMPLT.DISABLE_FUN('CD25_CRCT_UNLD_DT');
		TMPLT.DISABLE_FUN('CD30_OPEN_SHIPS_FRM');
		TMPLT.DISABLE_FUN('UPDT_MFST_HDR');
		TMPLT.DISABLE_FUN('PRINT_UNLOAD_PERMIT');
		TMPLT.DISABLE_FUN('PRINT_TRAVEL_PERMIT');
		/*IF :PARAMETER.P_JOB_ID = 1
		THEN
		TMPLT.ENABLE_FUN('CD25_CRCT_UNLD_DT');
		ELSE
		TMPLT.DISABLE_FUN('CD25_CRCT_UNLD_DT');
		END IF;*/

	ELSIF :VSSL_MFSTS.MFST_STG_CD = 5 THEN
		TMPLT.ENABLE_FUN('PRINT_UNLOAD_PERMIT');
		TMPLT.ENABLE_FUN('PRINT_TRAVEL_PERMIT');

		/*IF :PARAMETER.P_JOB_ID = 1
		THEN
		TMPLT.ENABLE_FUN('CD25_CRCT_UNLD_DT');
		ELSE
		TMPLT.DISABLE_FUN('CD25_CRCT_UNLD_DT');
		END IF;*/


		TMPLT.ENABLE_FUN('CD25_CRCT_UNLD_DT');

		SELECT SUM(AGNT_TOT_BLS + EXCESS_BLS + SHORTAGE_BLS)
		INTO TOT_FRAME_BLS
		FROM MFST_FRAMES
		WHERE PORT_CD = :VSSL_MFSTS.PORT_CD
		AND MFST_TYPE = :VSSL_MFSTS.MFST_TYPE
		AND MFST_NBR = :VSSL_MFSTS.MFST_NBR
		AND MFST_DT = :VSSL_MFSTS.MFST_DT;

		SELECT COUNT(BL_SEQ)
		INTO TOT_RGSTRD_BLS
		FROM VSSL_BLS
		WHERE PORT_CD = :VSSL_MFSTS.PORT_CD
		AND MFST_TYPE = :VSSL_MFSTS.MFST_TYPE
		AND MFST_NBR = :VSSL_MFSTS.MFST_NBR
		AND MFST_DT = :VSSL_MFSTS.MFST_DT;

		IF TOT_RGSTRD_BLS < TOT_FRAME_BLS
		THEN
			TMPLT.ENABLE_FUN('CD5_TRNFR2AGNT');
		ELSE
			TMPLT.DISABLE_FUN('CD5_TRNFR2AGNT');
		END IF;
		--TMPLT.DISABLE_FUN('CD5_TRNFR2AGNT');

		TMPLT.DISABLE_FUN('CD10_TRNFR2REVIEW');
		TMPLT.DISABLE_FUN('CD15_BACK2AGNT');
		TMPLT.DISABLE_FUN('CD30_OPEN_SHIPS_FRM');
		TMPLT.DISABLE_FUN('CD50_ACPT_MFST');
		TMPLT.ENABLE_FUN('UPDT_MFST_HDR');

	ELSIF :VSSL_MFSTS.MFST_STG_CD = 6 THEN
		TMPLT.DISABLE_FUN('PRINT_UNLOAD_PERMIT');
		TMPLT.DISABLE_FUN('PRINT_TRAVEL_PERMIT');

		TMPLT.DISABLE_FUN('CD15_BACK2AGNT');
		TMPLT.ENABLE_FUN('CD50_ACPT_MFST');

		SELECT SUM(AGNT_TOT_BLS + EXCESS_BLS + SHORTAGE_BLS)
		INTO TOT_FRAME_BLS
		FROM MFST_FRAMES
		WHERE PORT_CD = :VSSL_MFSTS.PORT_CD
		AND MFST_TYPE = :VSSL_MFSTS.MFST_TYPE
		AND MFST_NBR = :VSSL_MFSTS.MFST_NBR
		AND MFST_DT = :VSSL_MFSTS.MFST_DT;

		SELECT COUNT(BL_SEQ)
		INTO TOT_RGSTRD_BLS
		FROM VSSL_BLS
		WHERE PORT_CD = :VSSL_MFSTS.PORT_CD
		AND MFST_TYPE = :VSSL_MFSTS.MFST_TYPE
		AND MFST_NBR = :VSSL_MFSTS.MFST_NBR
		AND MFST_DT = :VSSL_MFSTS.MFST_DT;

		IF TOT_RGSTRD_BLS < TOT_FRAME_BLS
		THEN
			TMPLT.ENABLE_FUN('CD5_TRNFR2AGNT');
		ELSE
			TMPLT.DISABLE_FUN('CD5_TRNFR2AGNT');
		END IF;

		TMPLT.DISABLE_FUN('CD10_TRNFR2REVIEW');
		TMPLT.ENABLE_FUN('CD25_CRCT_UNLD_DT');
		TMPLT.DISABLE_FUN('CD30_OPEN_SHIPS_FRM');
		TMPLT.DISABLE_FUN('UPDT_MFST_HDR');

	ELSE
		TMPLT.DISABLE_ALL_FUNS;
		TMPLT.ENABLE_FUN('CD40_DSP_MFST_CNTNRS');
		TMPLT.ENABLE_FUN('CD45_DSP_MFST_BLS');
		TMPLT.ENABLE_FUN('CD20_OPEN_DTLS_FRM');
	END IF;

	IF :PARAMETER.P_PORT_TYPE = 2 THEN
		TMPLT.DISABLE_FUN('CD30_OPEN_SHIPS_FRM');
	END IF;

 TMPLT.DISABLE_FUN('PRINT_MNFST_DTLS');
 IF :VSSL_MFSTS.MFST_TYPE IS NOT NULL AND :VSSL_MFSTS.MFST_NBR IS NOT NULL AND :VSSL_MFSTS.MFST_DT IS NOT NULL AND :VSSL_MFSTS.MFST_STG_CD >= 4 THEN
  SELECT COUNT(1) INTO TRI_COUNT FROM DUAL WHERE EXISTS(
  SELECT TRI.PERMIT_NBR
  FROM LOAD_PERMITS LP,TRANSHP_ITEMS TRI
  WHERE
  LP.PORT_CD = :VSSL_MFSTS.PORT_CD AND
  LP.MFST_TYPE = :VSSL_MFSTS.MFST_TYPE AND
  LP.MFST_NBR = :VSSL_MFSTS.MFST_NBR AND
  TO_CHAR(LP.MFST_DT,'RRRR-MM-MI') = TO_CHAR(:VSSL_MFSTS.MFST_DT,'RRRR-MM-MI') AND
  TRI.PORT_CD = LP.PORT_CD AND
  TRI.PERMIT_NBR = LP.PERMIT_NBR AND
  TRI.PERMIT_DT = LP.PERMIT_DT);
  IF TRI_COUNT > 0 THEN
   TMPLT.ENABLE_FUN('PRINT_MNFST_DTLS');
  END IF;
 END IF;
 TMPLT.DISABLE_FUN('UPDT_DPTR_DT');
 IF GET_BLOCK_PROPERTY('VSSL_MFSTS',UPDATE_ALLOWED) = 'FALSE' THEN
  TMPLT.ENABLE_FUN('UPDT_DPTR_DT');
 END IF;

 TMPLT.DISABLE_FUN('SUP_CHNG_VYG_NBR');
 TMPLT.DISABLE_FUN('SUP_CHNG_ARRVL_DT');
 TMPLT.DISABLE_FUN('SUP_CHNG_UNLD_DT');
 TMPLT.DISABLE_FUN('SUP_CHNG_DPTR_DT');
 TMPLT.DISABLE_FUN('SUP_RETURN_TO_MNFST');
 TMPLT.DISABLE_FUN('SUP_CHNG_SHIP_CD');
 TMPLT.DISABLE_FUN('CHNG_ALL_MFST_DATA');
 IF UPPER(CURR_BLOCK) = 'VSSL_MFSTS' AND GET_RECORD_PROPERTY(1,'VSSL_MFSTS',STATUS) = 'QUERY' AND :VSSL_MFSTS.CHOSEN_FUN IS NULL THEN
  IF :VSSL_MFSTS.MFST_TYPE = 1 THEN
   IF :VSSL_MFSTS.MFST_STG_CD = 6 THEN
    TMPLT.ENABLE_FUN('SUP_CHNG_SHIP_CD');
    TMPLT.ENABLE_FUN('SUP_CHNG_VYG_NBR');
    TMPLT.ENABLE_FUN('SUP_CHNG_ARRVL_DT');
    TMPLT.ENABLE_FUN('SUP_CHNG_UNLD_DT');
    TMPLT.ENABLE_FUN('SUP_CHNG_DPTR_DT');
    IF :VSSL_MFSTS.EDI_ACCOUNT_ID IS NULL THEN
     TMPLT.ENABLE_FUN('SUP_RETURN_TO_MNFST');
    END IF;
    TMPLT.ENABLE_FUN('CHNG_ALL_MFST_DATA');
   END IF;
  ELSE
   TMPLT.ENABLE_FUN('SUP_CHNG_SHIP_CD');
   TMPLT.ENABLE_FUN('SUP_CHNG_VYG_NBR');
   TMPLT.ENABLE_FUN('SUP_CHNG_ARRVL_DT');
   TMPLT.ENABLE_FUN('SUP_CHNG_UNLD_DT');
   TMPLT.ENABLE_FUN('SUP_CHNG_DPTR_DT');
   TMPLT.ENABLE_FUN('SUP_RETURN_TO_MNFST');
   TMPLT.ENABLE_FUN('CHNG_ALL_MFST_DATA');
  END IF;
 END IF;

 TMPLT.DISABLE_FUN('RESUB_EDI_MFST');
 IF :VSSL_MFSTS.MFST_STG_CD = 5 THEN
  DECLARE
   MFST_PORT_ACTIVITY NUMBER;
  BEGIN
   SELECT COUNT(1) INTO MFST_PORT_ACTIVITY FROM DUAL WHERE EXISTS
   (
    SELECT 1 FROM ACTIVITY_TRANSACTIONS
    WHERE SYSOBJ_ID = 18 AND SUBJ_CODE = 1 AND ACTVY_TYPE = 1
    AND ACTVY_SUB_ID = :VSSL_MFSTS.PORT_CD || '!' || :VSSL_MFSTS.MFST_TYPE || '!' || :VSSL_MFSTS.MFST_NBR || '!' || :VSSL_MFSTS.MFST_DT
   );
   IF MFST_PORT_ACTIVITY > 0 THEN
    TMPLT.ENABLE_FUN('RESUB_EDI_MFST');
   END IF;
  END;
 END IF;
 TMPLT.DISABLE_FUN('ACCPT_TRNSFR_BLS');
 DECLARE
  CNT NUMBER;
 BEGIN
  SELECT COUNT(1) INTO CNT FROM DUAL WHERE EXISTS
  (SELECT 1 FROM VSSL_BLS
   WHERE PORT_CD = :VSSL_MFSTS.PORT_CD AND MFST_TYPE = :VSSL_MFSTS.MFST_TYPE AND
   MFST_NBR = :VSSL_MFSTS.MFST_NBR AND MFST_DT = :VSSL_MFSTS.MFST_DT AND BL_STA_CD = 1
   AND BL_STG_CD <> 5 AND DLVRY_PORT_CD <> :PARAMETER.P_CURR_PORT_CD
   AND NVL(EDI_STA_CD,0) <> 4);
  IF CNT > 0 THEN
   TMPLT.ENABLE_FUN('ACCPT_TRNSFR_BLS');
  END IF;
 END;





  TMPLT.DISABLE_FUN('APPROVE_EXCESS_BLS');
  IF UPPER(CURR_BLOCK) = 'MFST_FRAMES' THEN
	DECLARE
	   EXCESS_BLS_AGNT_EXIST1 NUMBER;
	BEGIN
	    SELECT COUNT(1) INTO EXCESS_BLS_AGNT_EXIST1 FROM DUAL WHERE EXISTS
	    (SELECT 1 FROM VSSL_BLS
		    	WHERE PORT_CD = :VSSL_MFSTS.PORT_CD AND MFST_TYPE = :VSSL_MFSTS.MFST_TYPE
					AND MFST_NBR = :VSSL_MFSTS.MFST_NBR AND MFST_DT = :VSSL_MFSTS.MFST_DT
					AND SHPG_AGNT_NBR = :MFST_FRAMES.SHPG_AGNT_NBR
					 AND BL_STG_CD = 4);
	    IF EXCESS_BLS_AGNT_EXIST1 > 0 THEN
  			TMPLT.ENABLE_FUN('APPROVE_EXCESS_BLS');
	    END IF;
	  END;
  ELSE
	 DECLARE
	    EXCESS_BLS_EXIST1  NUMBER;
	 BEGIN
	    SELECT COUNT(1) INTO EXCESS_BLS_EXIST1 FROM DUAL WHERE EXISTS
	   (SELECT 1 FROM VSSL_BLS
		    	WHERE PORT_CD = :VSSL_MFSTS.PORT_CD AND MFST_TYPE = :VSSL_MFSTS.MFST_TYPE
					AND MFST_NBR = :VSSL_MFSTS.MFST_NBR AND MFST_DT = :VSSL_MFSTS.MFST_DT
					 AND BL_STG_CD = 4);
         IF EXCESS_BLS_EXIST1 > 0 THEN
			TMPLT.ENABLE_FUN('APPROVE_EXCESS_BLS');
 	   END IF;
	  END;
   END IF;



TMPLT.DISABLE_FUN('ACCPT_EXCESS_BLS');
  IF UPPER(CURR_BLOCK) = 'MFST_FRAMES' THEN
	DECLARE
	   PNLTY_BLS_AGNT_EXIST NUMBER;
	BEGIN
	    SELECT COUNT(1) INTO PNLTY_BLS_AGNT_EXIST FROM DUAL WHERE EXISTS
	    (SELECT 1 FROM VSSL_BLS
		    	WHERE PORT_CD = :VSSL_MFSTS.PORT_CD AND MFST_TYPE = :VSSL_MFSTS.MFST_TYPE
					AND MFST_NBR = :VSSL_MFSTS.MFST_NBR AND MFST_DT = :VSSL_MFSTS.MFST_DT
					AND SHPG_AGNT_NBR = :MFST_FRAMES.SHPG_AGNT_NBR
					 AND PNLTY_STA = 1);
	    IF PNLTY_BLS_AGNT_EXIST > 0 THEN
  			TMPLT.ENABLE_FUN('ACCPT_EXCESS_BLS');
	    END IF;
       END;
   END IF;



END;
```

### PU ACCPT_EXCESS_BLS_AGNT (Procedure, 22 lines)

```plsql
PROCEDURE  ACCPT_EXCESS_BLS_AGNT IS
BEGIN


  	IF :VSSL_MFSTS.EDI_ACCOUNT_ID IS NOT NULL AND :VSSL_MFSTS.EDI_STA_CD <> 9 THEN
		SEA_SHPMT.ENABLE_MAFAME;
	END IF;
	UPDATE VSSL_BLS SET BL_STG_CD = 5, EDI_STA_CD=DECODE(EDI_STA_CD,11,11,1),PNLTY_STA = 0
	WHERE PORT_CD = :VSSL_MFSTS.PORT_CD AND MFST_TYPE = :VSSL_MFSTS.MFST_TYPE
	AND MFST_NBR = :VSSL_MFSTS.MFST_NBR AND MFST_DT = :VSSL_MFSTS.MFST_DT
	AND SHPG_AGNT_NBR = :MFST_FRAMES.SHPG_AGNT_NBR
	AND PNLTY_STA = 1;


	UPDATE MFST_FRAMES
	SET AGNT_TOT_BLS=AGNT_TOT_BLS + EXCESS_BLS   ,EXCESS_BLS=0
	WHERE PORT_CD = :VSSL_MFSTS.PORT_CD AND MFST_TYPE = :VSSL_MFSTS.MFST_TYPE
	AND MFST_NBR = :VSSL_MFSTS.MFST_NBR AND MFST_DT = :VSSL_MFSTS.MFST_DT
	AND SHPG_AGNT_NBR = :MFST_FRAMES.SHPG_AGNT_NBR;
	SEA_SHPMT.DISABLE_MAFAME;

END;
```

### PU UPDATE_MNFST_SADAD_BILLS (Procedure, 43 lines)

```plsql
PROCEDURE UPDATE_MNFST_SADAD_BILLS(P_PORT_CD NUMBER, P_MFST_TYPE NUMBER, P_MFST_NBR NUMBER, P_MFST_DT DATE)
IS
   ---- AYMAN GAD 17-10-2024
      
   V_UPLOAD     NUMBER;
   V_PORT_CD    NUMBER;
   V_DCLTN_ISN  NUMBER;
   
   CURSOR CUR1 IS
      SELECT DISTINCT PORT_CD, DCLTN_ISN
         FROM SEA_DLVY_ORDERS 
         WHERE MFST_PORT_CD = P_PORT_CD
         AND   MFST_TYPE    = P_MFST_TYPE
         AND   MFST_NBR     = P_MFST_NBR
         AND   MFST_DT      = P_MFST_DT;
   
   CURSOR CUR2 IS
      SELECT D.DCLTN_ISN, D.PORT_CD, TO_NUMBER (GNRL.GET_CUSTOMS_SETTING ('PORT_TYPE', 999)) PORT_TYPE, D.IMPR_NBR, D.DCLTN_DT, C.IVR_NBR
         FROM DECLARATIONS D, COLL_ORDERS C
         WHERE D.PORT_CD      = C.PORT_CD
         AND D.DCLTN_ISN      = C.DCLTN_ISN
         AND D.DCLTN_TYPE_CD  IN (1, 2)
         AND D.DCLTN_STA_CD   =   4
         AND C.COLL_ORDR_STA  NOT IN (2,9,4)
         AND C.COLL_DT        IS NULL
         AND D.PORT_CD        = V_PORT_CD
         AND D.DCLTN_ISN      = V_DCLTN_ISN
         AND D.DCLTN_DT >= TO_DATE(GNRL.GET_CUSTOMS_SETTING ('AUTO_CALC_STRG_DT', 21), 'YYYY-MM-MI');            

BEGIN

   FOR V_REC1 IN CUR1 LOOP
   	  
   	  V_PORT_CD    := V_REC1.PORT_CD;
      V_DCLTN_ISN  := V_REC1.DCLTN_ISN;
   
      FOR V_REC2 IN CUR2 LOOP
         V_UPLOAD := SADAD4PORT.SEND_BILL(V_REC2.IVR_NBR);
      END LOOP;
   	
   END LOOP;  
  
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
| CUSTOMDLL | CUSTOMDLL | File |
| D2KWUTIL_PDF | D2kwutil_PDF | File |
| GETCOMP | getcomp | File |
| OFGTAB | OFGTAB | File |
| PICKLIST | picklist | File |
| POS | POS | File |
| SCDLL | SCDLL | File |
| VCDLL | VCDLL | File |

### 10.2 Package-qualified calls found in the code (library or database — classification in 10.3)

| Call | Count of callers | Callers |
|---|---|---|
| ACTIVITY.ADD_ACTIVITY | 12 | MFST_FRAMES.PRE-DELETE, MFST_FRAMES.PRE-INSERT, MFST_FRAMES.PRE-UPDATE, MFST_ROUTES.PRE-DELETE, MFST_ROUTES.PRE-INSERT, PU EXEC_FUNS, PU SEA_SHPMT_SCREEN, VSSL_MFSTS.PRE-INSERT … (+4) |
| ADJ_PRN.ADJ_REPORT_PRINTER | 2 | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| CG$CHK_PACKAGE_FAILURE | 1 | MFST_ROUTES.KEY-DUPREC |
| CG$DUMMY | 7 | PU CGFK$CHK_MFST_PCS_MPC_VMFSTS_F, PU CGFK$CHK_VSSL_PSNGR_STATS_VPSS, PU CGUV$CHK_MF_PK, PU CGUV$CHK_MPC_PK, PU CGUV$CHK_VM_ARVL_UK, PU CGUV$CHK_VM_UK, PU CGUV$CHK_VPSS_PK |
| CG$SPSS2110_GLOBALS.MFST_FRAMES_WHERE | 1 | MFST_FRAMES.PRE-QUERY |
| CG$SPSS2110_GLOBALS.MFST_PCS_WHERE | 1 | MFST_PCS.PRE-QUERY |
| CG$SPSS2110_GLOBALS.MFST_ROUTES_WHERE | 1 | MFST_ROUTES.PRE-QUERY |
| CG$SPSS2110_GLOBALS.VSSL_MFSTS_WHERE | 1 | VSSL_MFSTS.PRE-QUERY |
| CG$SPSS2110_GLOBALS.VSSL_PSNGR_STATS_WHERE | 1 | VSSL_PSNGR_STATS.PRE-QUERY |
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
| CGHP$CALL_MS_HELP | 6 | FORM.KEY-HELP, MFST_FRAMES.KEY-HELP, MFST_PCS.KEY-HELP, MFST_ROUTES.KEY-HELP, VSSL_MFSTS.KEY-HELP, VSSL_PSNGR_STATS.KEY-HELP |
| CGHP$PRE_FORM | 1 | FORM.PRE-FORM |
| CGLT$TAB_BLOCKS.CGLT$NEW_BLOCK | 2 | FORM.WHEN-NEW-BLOCK-INSTANCE, PU CG$WHEN_NEW_FORM_INSTANCE |
| CGLT$TAB_BLOCKS.CGLT$TAB_CHANGED | 1 | FORM.WHEN-TAB-PAGE-CHANGED |
| CGTE$OTHER_EXCEPTIONS | 28 | FORM.KEY-CLRFRM, FORM.KEY-HELP, FORM.WHEN-NEW-FORM-INSTANCE, MFST_FRAMES.KEY-HELP, MFST_FRAMES.POST-QUERY, MFST_FRAMES.SHPG_AGNT_NBR.WHEN-VALIDATE-ITEM, MFST_PCS.KEY-HELP, MFST_PCS.PORT_CNTRCTR_CD.WHEN-VALIDATE-ITEM … (+20) |
| CGTE$POP_ERROR_STACK | 5 | MFST_FRAMES.ON-ERROR, MFST_PCS.ON-ERROR, MFST_ROUTES.ON-ERROR, VSSL_MFSTS.ON-ERROR, VSSL_PSNGR_STATS.ON-ERROR |
| CGTE$STRIP_CONSTRAINT | 6 | MFST_FRAMES.ON-ERROR, MFST_PCS.ON-ERROR, MFST_ROUTES.ON-ERROR, PU CGTE$CHECK_CONSTRAINT_VIO, VSSL_MFSTS.ON-ERROR, VSSL_PSNGR_STATS.ON-ERROR |
| CGTE$STRIP_FIRST_ERROR | 1 | PU CGTE$CHECK_CONSTRAINT_VIO |
| DB_JOURNAL.JOURNALING_OFF | 1 | VSSL_MFSTS.POST-UPDATE |
| DB_JOURNAL.JOURNALING_ON | 1 | VSSL_MFSTS.PRE-UPDATE |
| DES$FORM_ERRORS.MSGGETTEXT | 26 | FORM.KEY-CQUERY, FORM.KEY-HELP, FORM.KEY-NXTKEY, MFST_FRAMES.KEY-HELP, MFST_FRAMES.ON-ERROR, MFST_FRAMES.PRE-QUERY, MFST_FRAMES.SHPG_AGNT_NBR.WHEN-VALIDATE-ITEM, MFST_PCS.KEY-HELP … (+18) |
| DES$FORM_ERRORS.PUSH | 38 | FORM.KEY-CQUERY, FORM.KEY-HELP, FORM.KEY-NXTKEY, MFST_FRAMES.AGNT_TOT_LDPRMTS.WHEN-VALIDATE-ITEM, MFST_FRAMES.KEY-HELP, MFST_FRAMES.ON-ERROR, MFST_FRAMES.POST-QUERY, MFST_FRAMES.PRE-QUERY … (+30) |
| DES$FORM_ERRORS.RAISE_FAILURE | 22 | FORM.KEY-CQUERY, FORM.KEY-NXTKEY, MFST_FRAMES.ON-ERROR, MFST_FRAMES.PRE-QUERY, MFST_FRAMES.SHPG_AGNT_NBR.WHEN-VALIDATE-ITEM, MFST_PCS.ON-ERROR, MFST_PCS.PORT_CNTRCTR_CD.WHEN-VALIDATE-ITEM, MFST_PCS.PRE-QUERY … (+14) |
| ERR_DB.GET_LAST_ERROR | 1 | FORM.ON-ERROR |
| FP.CTRY_CD | 2 | PU CGFK$CHK_MFST_ROUTES_MR_FP_FK, PU CGFK$QRY_MFST_ROUTES_MR_FP_FK |
| GNRL.GET_CUSTOMS_SETTING | 2 | FORM.WHEN-NEW-FORM-INSTANCE, PU UPDATE_MNFST_SADAD_BILLS |
| GNRL.GET_SEQUENCE_VALUE | 1 | PU CGUI$GET_NEXT_SEA_ROUTE_ISN_SE |
| HIJDATE.ADD_HIJ_DAYS | 1 | VSSL_MFSTS.PRE-INSERT |
| HIJDATE.CUR_HIJ_DATE | 10 | FORM.KEY-DUPREC, FORM.KEY-EDIT, FORM.KEY-F5, FORM.WHEN-WINDOW-ACTIVATED, PU SET_DFLTS, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED, TOOLBAR.RE_ENTER_QUERY.WHEN-BUTTON-PRESSED, TOOLBAR.SAVE.WHEN-BUTTON-PRESSED … (+2) |
| HIJDATE.HIJ_DATE_DIFF_IN_DAYS | 5 | MFST_FRAMES.WHEN-NEW-RECORD-INSTANCE, VSSL_MFSTS.ARRVL_DT.WHEN-VALIDATE-ITEM, VSSL_MFSTS.DPTR_DT.WHEN-VALIDATE-ITEM, VSSL_MFSTS.UNLD_DT.WHEN-VALIDATE-ITEM, VSSL_MFSTS.WHEN-NEW-RECORD-INSTANCE |
| HIJDATE.TO_GREG | 1 | VSSL_MFSTS.MFST_DT.POST-CHANGE |
| HIJDATE.TO_HIJRI | 1 | VSSL_MFSTS.MFST_G_DT.POST-CHANGE |
| HIJDATE.VALID_HIJ_DATE | 5 | TITLE.SYSTEM_DATE.WHEN-VALIDATE-ITEM, VSSL_MFSTS.ARRVL_DT.WHEN-VALIDATE-ITEM, VSSL_MFSTS.DPTR_DT.WHEN-VALIDATE-ITEM, VSSL_MFSTS.MFST_DT.WHEN-VALIDATE-ITEM, VSSL_MFSTS.UNLD_DT.WHEN-VALIDATE-ITEM |
| HIJDATE_DB.CUR_HIJ_DATE | 1 | PU SEA_SHPMT_SCREEN |
| INTRFACE.DISP_CALENDAR | 5 | VSSL_MFSTS.AGNT_MFST_DT.KEY-LISTVAL, VSSL_MFSTS.ARRVL_DT.KEY-LISTVAL, VSSL_MFSTS.DPTR_DT.KEY-LISTVAL, VSSL_MFSTS.UNLD_DT.KEY-LISTVAL, VSSL_MFSTS.UNLD_TIME.KEY-LISTVAL |
| INTRFACE.DISP_DATE_CON | 5 | VSSL_MFSTS.AGNT_MFST_DT.KEY-F4, VSSL_MFSTS.ARRVL_DT.KEY-F4, VSSL_MFSTS.DPTR_DT.KEY-F4, VSSL_MFSTS.UNLD_DT.KEY-F4, VSSL_MFSTS.UNLD_TIME.KEY-F4 |
| INTRFACE.FLASH_ALERT | 1 | PU DISP_PENALTY_MSG_DTLS |
| INTRFACE.MAKE_BLOCK_FULL_OPERATION | 7 | MFST_ROUTES.WHEN-NEW-RECORD-INSTANCE, PU CHK_USER_ALWD_OPRTNS, PU EXEC_FUNS, PU UPDT_DPTR_DT, PU UPDT_UNLD_DT, VSSL_MFSTS.WHEN-NEW-RECORD-INSTANCE, VSSL_PSNGR_STATS.WHEN-NEW-RECORD-INSTANCE |
| INTRFACE.MAKE_BLOCK_QUERY_ONLY | 5 | MFST_ROUTES.WHEN-NEW-RECORD-INSTANCE, PU CHK_USER_ALWD_OPRTNS, VSSL_MFSTS.PRE-UPDATE, VSSL_MFSTS.WHEN-NEW-RECORD-INSTANCE, VSSL_PSNGR_STATS.WHEN-NEW-RECORD-INSTANCE |
| INTRFACE.MAKE_FIELD_ENTRABLE | 5 | FORM.WHEN-NEW-FORM-INSTANCE, PU CHK_USER_ALWD_OPRTNS, PU SET_DFLTS, PU UPDT_DPTR_DT, PU UPDT_UNLD_DT |
| J.STATS_DCLTN_ISN | 1 | VSSL_MFSTS.PRE-UPDATE |
| KEY_CONTROL.FOUND_KEY | 3 | FORM.KEY-EXIT, FORM.PRE-FORM, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED |
| LIB_USR.MSG_FOR_USER.IS_MSG_FOR_USR | 1 | PU FOR_EDI_MSG |
| REP.RUN_PRODUCT | 2 | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| REVENUE.GET_FISCAL_YEAR_START | 1 | PU SEA_SHPMT_SCREEN |
| SADAD4PORT.SEND_BILL | 1 | PU UPDATE_MNFST_SADAD_BILLS |
| SEA_SHPMT.ACCEPT_SPECIAL_BL | 1 | PU EXEC_FUNS |
| SEA_SHPMT.CHK_AGNT_IS_ACTV | 3 | MFST_FRAMES.SHPG_AGNT_NBR.KEY-NEXT-ITEM, VSSL_MFSTS.SHPG_AGNT_NBR.KEY-NEXT-ITEM, VSSL_MFSTS.SHPG_AGNT_NBR.WHEN-VALIDATE-ITEM |
| SEA_SHPMT.CHK_CNTNR_CONTENTS | 1 | PU EXEC_FUNS |
| SEA_SHPMT.CHK_MFST_HAS_BL_DCLTN_ATCH | 1 | VSSL_MFSTS.WHEN-NEW-RECORD-INSTANCE |
| SEA_SHPMT.CHNG_MFST_STG | 1 | PU CHNG_MFST_STG |
| SEA_SHPMT.DISABLE_MAFAME | 18 | MFST_FRAMES.POST-DELETE, MFST_FRAMES.POST-INSERT, MFST_FRAMES.POST-UPDATE, MFST_FRAMES.PRE-DELETE, MFST_FRAMES.PRE-INSERT, MFST_FRAMES.PRE-UPDATE, MFST_ROUTES.POST-DELETE, MFST_ROUTES.POST-INSERT … (+10) |
| SEA_SHPMT.ENABLE_MAFAME | 11 | MFST_FRAMES.PRE-DELETE, MFST_FRAMES.PRE-INSERT, MFST_FRAMES.PRE-UPDATE, MFST_ROUTES.PRE-DELETE, MFST_ROUTES.PRE-INSERT, MFST_ROUTES.PRE-UPDATE, PU ACCPT_EXCESS_BLS_AGNT, PU APPROVE_EXCESS_BLS … (+3) |
| SEA_SHPMT.GET_NEXT_MFST_NBR | 1 | VSSL_MFSTS.PRE-INSERT |
| SEA_SHPMT.REVIEW_MFST_DATA | 3 | PU EXEC_FUNS, VSSL_MFSTS.ACPT_BUT.WHEN-BUTTON-PRESSED, VSSL_MFSTS.T2CUSTM.WHEN-BUTTON-PRESSED |
| SEA_SHPMT_SCREEN.ADD_SEA_BILL_PENALTY | 1 | PU EXEC_FUNS |
| SEA_SHPMT_SCREEN.ADD_SEA_BILL_PENALTY_AGNT | 1 | PU EXEC_FUNS |
| SEC_DLL.ISWNDCAPTIONDISPLAYED | 1 | FORM.WHEN-NEW-FORM-INSTANCE |
| SEC_DLL.TOGGLEWNDCAPTION | 1 | PU TOGGEL_WND |
| SHP.NTLY_CTRY_CD | 3 | PU CGFK$CHK_VSSL_MFSTS_VM_SHP_FK, PU CGFK$QRY_VSSL_MFSTS_VM_SHP_FK, PU DSP_SHIP_DATA |
| STR.DISPALERT | 36 | FORM.KEY-DELREC, FORM.WHEN-NEW-FORM-INSTANCE, MFST_FRAMES.SHPG_AGNT_NBR.KEY-NEXT-ITEM, MFST_FRAMES.SHPG_AGNT_NBR.WHEN-VALIDATE-ITEM, MFST_PCS.PORT_CNTRCTR_CD.KEY-LISTVAL, PU CALL_AGNTS_LOV, PU CALL_BLS_LOV, PU CALL_CNTNRS_LOV … (+28) |
| STR.DISPARBMSG | 23 | FORM.WHEN-NEW-FORM-INSTANCE, MFST_FRAMES.PRE-DELETE, MFST_PCS.PORT_CNTRCTR_CD.WHEN-VALIDATE-ITEM, PU CHECH_SUSP_SHIPS, PU CHK_FRAME_BLS, PU CHK_FRAME_CNTNRS, PU CHK_LOAD_PERMITS, PU CHNG_MFST_STG … (+15) |
| SYS.DBMS_APPLICATION_INFO.SET_MODULE | 1 | FORM.WHEN-NEW-FORM-INSTANCE |
| SYS.DUAL | 1 | PU CGUI$GET_NEXT_SEA_ROUTE_ISN_SE |
| TMPLT.DISABLE_ALL_FUNS | 1 | PU ADJ_FUNS |
| TMPLT.DISABLE_FUN | 1 | PU ADJ_FUNS |
| TMPLT.ENABLE_ALL_FUNS | 1 | PU ADJ_FUNS |
| TMPLT.ENABLE_FUN | 1 | PU ADJ_FUNS |
| TMPLT.ENB_DIS_FUN_BUT | 4 | FORM.KEY-EXIT, FORM.WHEN-NEW-FORM-INSTANCE, FORM.WHEN-WINDOW-ACTIVATED, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED |
| TMPLT.FUN_ITEMS | 2 | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| TMPLT.KEYB_UP_DOWN | 3 | FORM.KEY-F9, TOOLBAR.KEY-DOWN, TOOLBAR.KEY-UP |
| TMPLT.KEY_DELETE_RECORD | 2 | MFST_FRAMES.KEY-DELREC, MFST_ROUTES.KEY-DELREC |
| TMPLT.LOAD_FUNCTIONS | 1 | FORM.WHEN-NEW-FORM-INSTANCE |
| TMPLT.MOUSE_DOWN | 1 | FORM.WHEN-MOUSE-DOWN |
| TMPLT.MOUSE_ENTER | 50 | LSIDE.FN1.WHEN-MOUSE-ENTER, LSIDE.FN10.WHEN-MOUSE-ENTER, LSIDE.FN11.WHEN-MOUSE-ENTER, LSIDE.FN12.WHEN-MOUSE-ENTER, LSIDE.FN13.WHEN-MOUSE-ENTER, LSIDE.FN14.WHEN-MOUSE-ENTER, LSIDE.FN15.WHEN-MOUSE-ENTER, LSIDE.FN16.WHEN-MOUSE-ENTER … (+42) |
| TMPLT.MOUSE_LEAVE | 50 | LSIDE.FN1.WHEN-MOUSE-LEAVE, LSIDE.FN10.WHEN-MOUSE-LEAVE, LSIDE.FN11.WHEN-MOUSE-LEAVE, LSIDE.FN12.WHEN-MOUSE-LEAVE, LSIDE.FN13.WHEN-MOUSE-LEAVE, LSIDE.FN14.WHEN-MOUSE-LEAVE, LSIDE.FN15.WHEN-MOUSE-LEAVE, LSIDE.FN16.WHEN-MOUSE-LEAVE … (+42) |
| TMPLT.POPULATE_FUNCTIONS | 2 | FORM.KEY-F9, TOOLBAR.FUN_BUT.WHEN-MOUSE-UP |
| V_REC1.DCLTN_ISN | 1 | PU UPDATE_MNFST_SADAD_BILLS |
| V_REC1.PORT_CD | 1 | PU UPDATE_MNFST_SADAD_BILLS |
| WIN_API_SESSION.CHANGE_MDI_ICON | 1 | FORM.PRE-FORM |
| WIN_API_SESSION.TIMEOUT_DELETE_TIMER | 2 | FORM.PRE-FORM, FORM.WHEN-TIMER-EXPIRED |
| WIN_API_SESSION.TIMEOUT_GET_INACTIVE_TIME | 1 | FORM.WHEN-TIMER-EXPIRED |
| WIN_API_SESSION.TIMEOUT_START_TIMER | 1 | FORM.WHEN-NEW-FORM-INSTANCE |
| WIN_API_UTILITY.GET_ACTIVE_WINDOW | 3 | FORM.PRE-FORM, FORM.WHEN-NEW-FORM-INSTANCE, PU TOGGEL_WND |


### 10.4 Called forms

| Caller | Built-in | Arguments (verbatim) | ADD_PARAMETER calls in the same unit (name, type, value) |
|---|---|---|---|
| VSSL_MFSTS.TRNFR_SRCE_PORT_CD.KEY-LISTVAL | CALL_FORM | `'PORTS_LOV.fmx', no_hide, no_replace, no_query_only, pl_id` | WINDOW_TITLE TEXT_PARAMETER = 'قائمة الموانى'; WINDOW_WIDTH TEXT_PARAMETER = 5; WINDOW_X_POS TEXT_PARAMETER = 1.3; WINDOW_Y_POS TEXT_PARAMETER = .8; ROW_COUNT TEXT_PARAMETER = 12 |
| VSSL_PSNGR_STATS.CTRY_CD.KEY-LISTVAL | CALL_FORM | `'LOV_CTR.FMX',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID` | WINDOW_TITLE TEXT_PARAMETER = 'قائمة البــلدان'; WINDOW_WIDTH TEXT_PARAMETER = 6; WINDOW_X_POS TEXT_PARAMETER = 1.5; WINDOW_Y_POS TEXT_PARAMETER = .8; STATUS TEXT_PARAMETER = 1 |
| MFST_PCS.PORT_CNTRCTR_CD.KEY-LISTVAL | CALL_FORM | `'LOV_PORT_CONTRACTORS.FMX',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID` | WINDOW_TITLE  TEXT_PARAMETER = 'قائمة متعهد التفريغ'; WINDOW_WIDTH  TEXT_PARAMETER = 7.5; P_CURR_PORT_CD TEXT_PARAMETER = :MFST_PCS.PORT_CD |
| PU PRINT_REPORT | CALL_FORM | `V_CALLED_FORM, no_hide, no_replace, no_query_only, pl_id` | P_USER_ID TEXT_PARAMETER = :PARAMETER.P_USER_ID; P_USER_NAME TEXT_PARAMETER = :PARAMETER.P_USER_NAME; P_WS_ID TEXT_PARAMETER = :PARAMETER.P_WS_ID; P_CURR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_CURR_PORT_CD; P_PORT_TYPE TEXT_PARAMETER = :PARAMETER.P_PORT_TYPE; P_GROUP_CD TEXT_PARAMETER = :PARAMETER.P_GROUP_CD; P_USER_TYPE TEXT_PARAMETER = :PARAMETER.P_USER_TYPE; P_JOB_ID TEXT_PARAMETER = :PARAMETER.P_JOB_ID; P_CLASS_CD TEXT_PARAMETER = :PARAMETER.P_CLASS_CD; P_MODULE_ID TEXT_PARAMETER = TMPLT.FUN_ITEMS(ROW_COUNT).MID; P_MODULE_NAME TEXT_PARAMETER = V_MOD_NAME; P_BRKR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_BRKR_PORT_CD; P_SHPG_AGNT_NBR TEXT_PARAMETER = :PARAMETER.P_SHPG_AGNT_NBR; P_BRKR_NBR TEXT_PARAMETER = :PARAMETER.P_BRKR_NBR; P_LIC_TYPE TEXT_PARAMETER = :PARAMETER.P_LIC_TYPE; P_BANK_CD TEXT_PARAMETER = :PARAMETER.P_BANK_CD; P_BANK_BRNCH_CD TEXT_PARAMETER = :PARAMETER.P_BANK_BRNCH_CD; P_SYS_ID TEXT_PARAMETER = :GLOBAL.SYSTEM_OBJ; P_REP_NO TEXT_PARAMETER = V_SEQ_NO; DESTYPE TEXT_PARAMETER = 'PRINTER'; PARAMFORM TEXT_PARAMETER = 'NO'; ORACLE_SHUTDOWN TEXT_PARAMETER = 'YES'; MAXIMIZE TEXT_PARAMETER = 'YES' |
| PU EXECUTE_FUNCTION | CALL_FORM | `V_CALLED_FORM, no_hide, no_replace, no_query_only, pl_id` | P_USER_ID TEXT_PARAMETER = :PARAMETER.P_USER_ID; P_USER_NAME TEXT_PARAMETER = :PARAMETER.P_USER_NAME; P_WS_ID TEXT_PARAMETER = :PARAMETER.P_WS_ID; P_CURR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_CURR_PORT_CD; P_PORT_TYPE TEXT_PARAMETER = :PARAMETER.P_PORT_TYPE; P_GROUP_CD TEXT_PARAMETER = :PARAMETER.P_GROUP_CD; P_USER_TYPE TEXT_PARAMETER = :PARAMETER.P_USER_TYPE; P_JOB_ID TEXT_PARAMETER = :PARAMETER.P_JOB_ID; P_CLASS_CD TEXT_PARAMETER = :PARAMETER.P_CLASS_CD; P_MODULE_ID TEXT_PARAMETER = TMPLT.FUN_ITEMS(ROW_COUNT).MID; P_MODULE_NAME TEXT_PARAMETER = V_MOD_NAME; P_BRKR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_BRKR_PORT_CD; P_SHPG_AGNT_NBR TEXT_PARAMETER = :PARAMETER.P_SHPG_AGNT_NBR; P_BRKR_NBR TEXT_PARAMETER = :PARAMETER.P_BRKR_NBR; P_LIC_TYPE TEXT_PARAMETER = :PARAMETER.P_LIC_TYPE; P_BANK_CD TEXT_PARAMETER = :PARAMETER.P_BANK_CD; P_BANK_BRNCH_CD TEXT_PARAMETER = :PARAMETER.P_BANK_BRNCH_CD; P_SYS_ID TEXT_PARAMETER = :GLOBAL.SYSTEM_OBJ; P_REP_NO TEXT_PARAMETER = V_SEQ_NO; P_REPORT_NO TEXT_PARAMETER = :GLOBAL.SYSTEM_OBJ \|\|'-'\|\|V_SEQ_NO; DESTYPE TEXT_PARAMETER = 'PRINTER'; PARAMFORM TEXT_PARAMETER = 'NO'; ORACLE_SHUTDOWN TEXT_PARAMETER = 'YES'; MAXIMIZE TEXT_PARAMETER = 'YES' |
| PU EXECUTE_FUNCTION | CALL_FORM | `V_CALLED_FORM, no_hide, no_replace, no_query_only, pl_id` | P_USER_ID TEXT_PARAMETER = :PARAMETER.P_USER_ID; P_USER_NAME TEXT_PARAMETER = :PARAMETER.P_USER_NAME; P_WS_ID TEXT_PARAMETER = :PARAMETER.P_WS_ID; P_CURR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_CURR_PORT_CD; P_PORT_TYPE TEXT_PARAMETER = :PARAMETER.P_PORT_TYPE; P_GROUP_CD TEXT_PARAMETER = :PARAMETER.P_GROUP_CD; P_USER_TYPE TEXT_PARAMETER = :PARAMETER.P_USER_TYPE; P_JOB_ID TEXT_PARAMETER = :PARAMETER.P_JOB_ID; P_CLASS_CD TEXT_PARAMETER = :PARAMETER.P_CLASS_CD; P_MODULE_ID TEXT_PARAMETER = TMPLT.FUN_ITEMS(ROW_COUNT).MID; P_MODULE_NAME TEXT_PARAMETER = V_MOD_NAME; P_BRKR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_BRKR_PORT_CD; P_SHPG_AGNT_NBR TEXT_PARAMETER = :PARAMETER.P_SHPG_AGNT_NBR; P_BRKR_NBR TEXT_PARAMETER = :PARAMETER.P_BRKR_NBR; P_LIC_TYPE TEXT_PARAMETER = :PARAMETER.P_LIC_TYPE; P_BANK_CD TEXT_PARAMETER = :PARAMETER.P_BANK_CD; P_BANK_BRNCH_CD TEXT_PARAMETER = :PARAMETER.P_BANK_BRNCH_CD; P_SYS_ID TEXT_PARAMETER = :GLOBAL.SYSTEM_OBJ; P_REP_NO TEXT_PARAMETER = V_SEQ_NO; P_REPORT_NO TEXT_PARAMETER = :GLOBAL.SYSTEM_OBJ \|\|'-'\|\|V_SEQ_NO; DESTYPE TEXT_PARAMETER = 'PRINTER'; PARAMFORM TEXT_PARAMETER = 'NO'; ORACLE_SHUTDOWN TEXT_PARAMETER = 'YES'; MAXIMIZE TEXT_PARAMETER = 'YES' |
| PU EDI_MSG_LOV | CALL_FORM | `'EDIMSG1220.fmx', no_hide, no_replace, no_query_only, pl_id` | WINDOW_TITLE TEXT_PARAMETER = 'EDI MESSAGES'; ROW_COUNT TEXT_PARAMETER = 12; P_USER_NAME TEXT_PARAMETER = :PARAMETER.P_USER_NAME; P_JOB_ID TEXT_PARAMETER = :PARAMETER.P_JOB_ID; P_CLASS_CD TEXT_PARAMETER = :PARAMETER.P_CLASS_CD; P_USER_TYPE TEXT_PARAMETER = :PARAMETER.P_USER_TYPE; P_USER_ID TEXT_PARAMETER = :PARAMETER.P_USER_ID |
| PU OPEN_SHIPS_FRM | CALL_FORM | `'SPSS1100.fmx ', no_hide, no_replace, no_query_only, pl_id` | P_CURR_PORT_CD TEXT_PARAMETER = :VSSL_MFSTS.PORT_CD; P_USER_ID text_parameter = (:PARAMETER.P_USER_ID ); P_GROUP_CD text_parameter = (:PARAMETER.P_GROUP_CD); P_MODULE_ID text_parameter = (P_SYS_ID) |
| PU EXEC_FUNS | CALL_FORM | `'SUPPORT_ENTRY.FMX',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID` | P_PORT_CD TEXT_PARAMETER = :VSSL_MFSTS.PORT_CD; P_MFST_TYPE TEXT_PARAMETER = :VSSL_MFSTS.MFST_TYPE; P_MFST_NBR TEXT_PARAMETER = :VSSL_MFSTS.MFST_NBR; P_MFST_DT TEXT_PARAMETER = TO_CHAR(:VSSL_MFSTS.MFST_DT,'MI-MM-RRRR'); WINDOW_X_POS TEXT_PARAMETER = 1.5; WINDOW_Y_POS TEXT_PARAMETER = 2; P_MODE TEXT_PARAMETER = 0; P_CURR_PORT_CD TEXT_PARAMETER = :VSSL_MFSTS.PORT_CD |
| PU EXEC_FUNS | OPEN_FORM | `'SUPPORT_ENTRY.FMX'` | P_PORT_CD TEXT_PARAMETER = :VSSL_MFSTS.PORT_CD; P_MFST_TYPE TEXT_PARAMETER = :VSSL_MFSTS.MFST_TYPE; P_MFST_NBR TEXT_PARAMETER = :VSSL_MFSTS.MFST_NBR; P_MFST_DT TEXT_PARAMETER = TO_CHAR(:VSSL_MFSTS.MFST_DT,'MI-MM-RRRR'); WINDOW_X_POS TEXT_PARAMETER = 1.5; WINDOW_Y_POS TEXT_PARAMETER = 2; P_MODE TEXT_PARAMETER = 0; P_CURR_PORT_CD TEXT_PARAMETER = :VSSL_MFSTS.PORT_CD |
| PU EXEC_FUNS | CALL_FORM | `'SUPPORT_ENTRY.FMX',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID` | P_PORT_CD TEXT_PARAMETER = :VSSL_MFSTS.PORT_CD; P_MFST_TYPE TEXT_PARAMETER = :VSSL_MFSTS.MFST_TYPE; P_MFST_NBR TEXT_PARAMETER = :VSSL_MFSTS.MFST_NBR; P_MFST_DT TEXT_PARAMETER = TO_CHAR(:VSSL_MFSTS.MFST_DT,'MI-MM-RRRR'); WINDOW_X_POS TEXT_PARAMETER = 1.5; WINDOW_Y_POS TEXT_PARAMETER = 2; P_MODE TEXT_PARAMETER = 0; P_CURR_PORT_CD TEXT_PARAMETER = :VSSL_MFSTS.PORT_CD |
| PU EXEC_FUNS | OPEN_FORM | `'SUPPORT_ENTRY.FMX'` | P_PORT_CD TEXT_PARAMETER = :VSSL_MFSTS.PORT_CD; P_MFST_TYPE TEXT_PARAMETER = :VSSL_MFSTS.MFST_TYPE; P_MFST_NBR TEXT_PARAMETER = :VSSL_MFSTS.MFST_NBR; P_MFST_DT TEXT_PARAMETER = TO_CHAR(:VSSL_MFSTS.MFST_DT,'MI-MM-RRRR'); WINDOW_X_POS TEXT_PARAMETER = 1.5; WINDOW_Y_POS TEXT_PARAMETER = 2; P_MODE TEXT_PARAMETER = 0; P_CURR_PORT_CD TEXT_PARAMETER = :VSSL_MFSTS.PORT_CD |
| PU EXEC_FUNS | CALL_FORM | `'SUPPORT_ENTRY.FMX',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID` | P_PORT_CD TEXT_PARAMETER = :VSSL_MFSTS.PORT_CD; P_MFST_TYPE TEXT_PARAMETER = :VSSL_MFSTS.MFST_TYPE; P_MFST_NBR TEXT_PARAMETER = :VSSL_MFSTS.MFST_NBR; P_MFST_DT TEXT_PARAMETER = TO_CHAR(:VSSL_MFSTS.MFST_DT,'MI-MM-RRRR'); WINDOW_X_POS TEXT_PARAMETER = 1.5; WINDOW_Y_POS TEXT_PARAMETER = 2; P_MODE TEXT_PARAMETER = 0; P_CURR_PORT_CD TEXT_PARAMETER = :VSSL_MFSTS.PORT_CD |
| PU CALL_SHIPS_LOV | CALL_FORM | `'LOV_SHIPS.fmx ', no_hide, no_replace, no_query_only, pl_id` | WINDOW_TITLE  TEXT_PARAMETER = 'قائمة البواخر'; WINDOW_WIDTH  TEXT_PARAMETER = 7; WINDOW_X_POS TEXT_PARAMETER = 1.5; WINDOW_Y_POS TEXT_PARAMETER = .8; P_PORT_CD TEXT_PARAMETER = :VSSL_MFSTS.PORT_CD; P_SHIP_TYPE TEXT_PARAMETER = 5; P_STATUS TEXT_PARAMETER = 1 |
| PU CALL_MFSTS_LOV | CALL_FORM | `'LOV_VSSL_MFSTS.fmx ', no_hide, no_replace, no_query_only, pl_id` | WINDOW_TITLE  TEXT_PARAMETER = 'قائمة المنافيستات'; WINDOW_WIDTH  TEXT_PARAMETER = 7.5; ROW_COUNT TEXT_PARAMETER = 12; WINDOW_X_POS TEXT_PARAMETER = .5; WINDOW_Y_POS TEXT_PARAMETER = 1.0; P_MFST_NBR TEXT_PARAMETER = :VSSL_MFSTS.MFST_NBR; P_MFST_TYPE TEXT_PARAMETER = :VSSL_MFSTS.MFST_TYPE; P_PORT_CD TEXT_PARAMETER = :VSSL_MFSTS.PORT_CD |
| PU CALL_MFST_ERRS_LOV | CALL_FORM | `'LOV_SEA_MFST_LOG.fmx ', no_hide, no_replace, no_query_only, pl_id` | WINDOW_TITLE  TEXT_PARAMETER = 'قائمة أخطاء المانفست '; WINDOW_WIDTH  TEXT_PARAMETER = 7.5; ROW_COUNT TEXT_PARAMETER = 12; WINDOW_X_POS TEXT_PARAMETER = .5; WINDOW_Y_POS TEXT_PARAMETER = 1.0; P_MFST_NBR TEXT_PARAMETER = :VSSL_MFSTS.MFST_NBR; P_MFST_TYPE TEXT_PARAMETER = :VSSL_MFSTS.MFST_TYPE; P_PORT_CD TEXT_PARAMETER = :VSSL_MFSTS.PORT_CD; P_MFST_DT TEXT_PARAMETER = :VSSL_MFSTS.MFST_DT |
| PU CALL_LOAD_PERMITS_LOV | CALL_FORM | `'LOV_SEA_LOAD_PERMITS.FMX',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID` | WINDOW_TITLE TEXT_PARAMETER = 'قائمة تصاريح تحميل المسافنة'; WINDOW_WIDTH TEXT_PARAMETER = 7.5; WINDOW_X_POS TEXT_PARAMETER = .6; WINDOW_Y_POS TEXT_PARAMETER = 1; P_PORT_CD TEXT_PARAMETER = :VSSL_MFSTS.PORT_CD; P_MFST_TYPE TEXT_PARAMETER = :VSSL_MFSTS.MFST_TYPE; P_MFST_NBR TEXT_PARAMETER = :VSSL_MFSTS.MFST_NBR; P_MFST_DT TEXT_PARAMETER = :VSSL_MFSTS.MFST_DT |
| PU CALL_FRGN_PORTS_LOV | CALL_FORM | `'LOV_SEA_FRGN_PORTS.FMX',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID` | WINDOW_TITLE TEXT_PARAMETER = 'قائمة الموانئ البحرية في الدولة المعروضة'; WINDOW_WIDTH TEXT_PARAMETER = 5; WINDOW_X_POS TEXT_PARAMETER = 1.5; WINDOW_Y_POS TEXT_PARAMETER = .8; P_PORT_TYPE_CD TEXT_PARAMETER = 1; P_CTRY_CD TEXT_PARAMETER = V_CTRY_CD; P_STATUS TEXT_PARAMETER = V_STATUS |
| PU CALL_CTRY_LOV | CALL_FORM | `'LOV_COUNTRIES.FMX',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID` | WINDOW_TITLE TEXT_PARAMETER = 'قائمة الدول'; WINDOW_WIDTH TEXT_PARAMETER = 4.8; WINDOW_X_POS TEXT_PARAMETER = 1.5; WINDOW_Y_POS TEXT_PARAMETER = .8; STATUS TEXT_PARAMETER = V_STATUS |
| PU CALL_CNTNRS_LOV | CALL_FORM | `'LOV_VSSL_CNTNRS.fmx ', no_hide, no_replace, no_query_only, pl_id` | WINDOW_TITLE  TEXT_PARAMETER = 'قائمة الحاويـــات'; WINDOW_WIDTH  TEXT_PARAMETER = 7.3; ROW_COUNT TEXT_PARAMETER = 12; WINDOW_X_POS TEXT_PARAMETER = .5; WINDOW_Y_POS TEXT_PARAMETER = 1.0; P_MFST_NBR TEXT_PARAMETER = :VSSL_MFSTS.MFST_NBR; P_MFST_TYPE TEXT_PARAMETER = :VSSL_MFSTS.MFST_TYPE; P_PORT_CD TEXT_PARAMETER = :VSSL_MFSTS.PORT_CD; P_MFST_DT TEXT_PARAMETER = :VSSL_MFSTS.MFST_DT; P_SHPG_AGNT_NBR TEXT_PARAMETER = :MFST_FRAMES.SHPG_AGNT_NBR |
| PU CALL_BLS_LOV | CALL_FORM | `'LOV_VSSL_BLS.fmx ', no_hide, no_replace, no_query_only, pl_id` | WINDOW_TITLE  TEXT_PARAMETER = 'قائمة البـــوالص '; WINDOW_WIDTH  TEXT_PARAMETER = 7.5; ROW_COUNT TEXT_PARAMETER = 12; WINDOW_X_POS TEXT_PARAMETER = .5; WINDOW_Y_POS TEXT_PARAMETER = 1.0; P_MFST_NBR TEXT_PARAMETER = :VSSL_MFSTS.MFST_NBR; P_MFST_TYPE TEXT_PARAMETER = :VSSL_MFSTS.MFST_TYPE; P_PORT_CD TEXT_PARAMETER = :VSSL_MFSTS.PORT_CD; P_MFST_DT TEXT_PARAMETER = :VSSL_MFSTS.MFST_DT; P_SHPG_AGNT_NBR TEXT_PARAMETER = :MFST_FRAMES.SHPG_AGNT_NBR |
| PU CALL_AGNTS_LOV | CALL_FORM | `'LOV_SHPG_AGNTS.FMX',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID` | P_AGENT_TYPE TEXT_PARAMETER = 9; P_AGENT_STATUS TEXT_PARAMETER = 2; WINDOW_WIDTH TEXT_PARAMETER = 4.5; ROW_COUNT TEXT_PARAMETER = 12; WINDOW_X_POS TEXT_PARAMETER = 1.8; WINDOW_Y_POS TEXT_PARAMETER = 0.8; WINDOW_TITLE TEXT_PARAMETER = 'قائمة إختيار وكلاء الشحن' |

### 10.5 Database tables / views referenced in SQL (43)

Extracted from active (non-comment) code. Record-group queries are listed in section 7.

| Object | DML used | Referenced in |
|---|---|---|
| ACTIVITY_TRANSACTIONS | SELECT | PU ADJ_FUNS, VSSL_MFSTS.POST-QUERY |
| BL_OWNERS | DELETE | PU DEL_UNUSED_OWNRS |
| BL_STRG_FEES | SELECT | PU EXEC_FUNS, PU UPDATE_BLS, VSSL_MFSTS.PRE-INSERT |
| COLL_ORDERS | SELECT | PU UPDATE_MNFST_SADAD_BILLS |
| COUNTRIES | SELECT | MFST_ROUTES.CTRY_CD.WHEN-VALIDATE-ITEM, PU CGFK$CHK_MFST_ROUTES_MR_FP_FK, PU CGFK$CHK_VSSL_MFSTS_VM_SHP_FK, PU CGFK$CHK_VSSL_PSNGR_STATS_V2, PU CGFK$QRY_MFST_ROUTES_MR_FP_FK, PU CGFK$QRY_VSSL_MFSTS_VM_SHP_FK, PU CGFK$QRY_VSSL_PSNGR_STATS_VPSS, PU DSP_SHIP_DATA … (+1) |
| DCLTN_DLVY_STRGS | SELECT | PU UPDATE_BLS |
| DCLTN_STRGS | SELECT | PU UPDATE_BLS |
| DECLARATIONS | SELECT, UPDATE | PU UPDATE_BLS, PU UPDATE_MNFST_SADAD_BILLS, VSSL_MFSTS.PRE-UPDATE |
| DUAL | SELECT | PU ADJ_FUNS, PU CHK_LOAD_PERMITS, PU EXEC_FUNS, PU SET_DFLTS, VSSL_MFSTS.DPTR_DT.WHEN-VALIDATE-ITEM, VSSL_MFSTS.POST-QUERY, VSSL_MFSTS.WHEN-NEW-RECORD-INSTANCE |
| FORIEGN_PORTS | SELECT | MFST_ROUTES.FRGN_PORT_CD.WHEN-VALIDATE-ITEM, PU CGFK$CHK_MFST_ROUTES_MR_FP_FK, PU CGFK$QRY_MFST_ROUTES_MR_FP_FK |
| LOAD_PERMITS | SELECT, UPDATE | PU ADJ_FUNS, PU CHK_LOAD_PERMITS, PU EXEC_FUNS, PU UPDATE_BLS, VSSL_MFSTS.DPTR_DT.WHEN-VALIDATE-ITEM, VSSL_MFSTS.PRE-INSERT, VSSL_MFSTS.PRE-UPDATE, VSSL_MFSTS.WHEN-NEW-RECORD-INSTANCE |
| MFST_FRAMES | SELECT, UPDATE | MFST_FRAMES.WHEN-NEW-RECORD-INSTANCE, PU ACCPT_EXCESS_BLS_AGNT, PU ADJ_FUNS, PU CGUV$CHK_MF_PK, PU CHK_FRAME_EXIST, PU EXEC_FUNS, PU SEA_SHPMT_SCREEN |
| MFST_PCS | SELECT | PU CGUV$CHK_MPC_PK |
| MFST_ROUTES | SELECT | MFST_ROUTES.PRE-INSERT |
| PENALTIES | INSERT, SELECT | PU DISP_PENALTY_MSG_DTLS, PU SEA_SHPMT_SCREEN |
| PENALTY_DTLS | INSERT, SELECT | PU DISP_PENALTY_MSG_DTLS, PU SEA_SHPMT_SCREEN |
| PORT_CNTRCTR_DSCHRG_AREAS | SELECT | MFST_PCS.PORT_CNTRCTR_CD.WHEN-VALIDATE-ITEM |
| PORT_CONTRACTORS | SELECT | MFST_PCS.PORT_CNTRCTR_CD.WHEN-VALIDATE-ITEM, PU CGFK$CHK_MFST_PCS_MPC_PC_FK, PU CGFK$QRY_MFST_PCS_MPC_PC_FK |
| SC_GROUP_ROLES | SELECT | PU CHECK_EDI_ROLE_ID, PU KEY_CONTROL |
| SC_PORT_SETTING | SELECT | FORM.WHEN-NEW-FORM-INSTANCE, PU CHECK_EDI_MSG_LOV, PU CHECK_EDI_MSG_TIMER, PU CHECK_TIMEOUT, PU EXECUTE_FUNCTION, PU EXEC_FUNS, PU PRINT_REPORT, VSSL_MFSTS.MFST_NBR.WHEN-VALIDATE-ITEM … (+1) |
| SC_SYSOBJ_ROLE_PRIVS | SELECT | PU KEY_CONTROL |
| SC_SYSTEM_OBJECTS | SELECT | PU EXECUTE_FUNCTION, PU OPEN_SHIPS_FRM, PU PRINT_REPORT |
| SC_SYS_OBJ_VER | SELECT | FORM.WHEN-NEW-FORM-INSTANCE |
| SC_USER_EXCLUDED_ROLES | SELECT | PU CHECK_EDI_ROLE_ID, PU KEY_CONTROL |
| SC_USER_GROUPS | SELECT | PU CHECK_EDI_ROLE_ID, PU KEY_CONTROL |
| SC_USER_ROLES | SELECT | PU CHECK_EDI_ROLE_ID, PU KEY_CONTROL |
| SDI.BL_SEQ | SELECT | PU UPDATE_BLS |
| SDI.MFST_DT | SELECT | PU UPDATE_BLS |
| SDI.MFST_NBR | SELECT | PU UPDATE_BLS |
| SDI.MFST_TYPE | SELECT | PU UPDATE_BLS |
| SD_PORTS | SELECT | PU CGFK$CHK_VSSL_MFSTS_VM_SDP_FK, PU CGFK$CHK_VSSL_MFSTS_VM_SDP_FK2, PU CGFK$QRY_VSSL_MFSTS_VM_SDP_FK, PU CGFK$QRY_VSSL_MFSTS_VM_SDP_FK2, PU SET_DFLTS |
| SEA_DLVY_ORDERS | SELECT | PU UPDATE_BLS, PU UPDATE_MNFST_SADAD_BILLS, VSSL_MFSTS.PRE-UPDATE |
| SHIPS | SELECT | PU CGFK$CHK_VSSL_MFSTS_VM_SHP_FK, PU CGFK$QRY_VSSL_MFSTS_VM_SHP_FK, PU CHECH_SUSP_SHIPS, PU DSP_SHIP_DATA, VSSL_MFSTS.SHIP_CD.WHEN-VALIDATE-ITEM |
| SHPG_AGNTS | SELECT | MFST_FRAMES.SHPG_AGNT_NBR.WHEN-VALIDATE-ITEM, PU CGFK$CHK_MFST_FRAMES_MF_SHAG_F, PU CGFK$CHK_VSSL_MFSTS_VM_SHAG_FK, PU CGFK$QRY_MFST_FRAMES_MF_SHAG_F, PU CGFK$QRY_VSSL_MFSTS_VM_SHAG_FK, PU DISP_PENALTY_MSG_DTLS, PU SET_DFLTS, VSSL_MFSTS.SHPG_AGNT_NBR.WHEN-VALIDATE-ITEM |
| STATS_DCLTNS | UPDATE | VSSL_MFSTS.PRE-UPDATE |
| SUSP_SHIPS | SELECT | PU CHECH_SUSP_SHIPS |
| SYS.DUAL | SELECT | PU CGUI$GET_NEXT_SEA_ROUTE_ISN_SE |
| TRANSHP_ITEMS | SELECT | PU ADJ_FUNS, PU CHK_LOAD_PERMITS, VSSL_MFSTS.DPTR_DT.WHEN-VALIDATE-ITEM |
| VSSL_BLS | SELECT, UPDATE | PU ACCPT_EXCESS_BLS_AGNT, PU ADJ_FUNS, PU APPROVE_EXCESS_BLS, PU APPROVE_EXCESS_BLS_AGNT, PU DEL_UNUSED_OWNRS, PU DISP_PENALTY_MSG_DTLS, PU DSP_RGSTRD_BLS_CNTS, PU EXEC_FUNS … (+3) |
| VSSL_BL_ITEMS | SELECT | PU EXEC_FUNS |
| VSSL_CNTNRS | SELECT | PU DSP_RGSTRD_BLS_CNTS |
| VSSL_MFSTS | SELECT | FORM.POST-DATABASE-COMMIT, PU CGFK$CHK_MFST_PCS_MPC_VMFSTS_F, PU CGFK$CHK_VSSL_PSNGR_STATS_VPSS, PU CGUV$CHK_VM_ARVL_UK, PU CGUV$CHK_VM_UK, VSSL_MFSTS.MFST_NBR.KEY-NEXT-ITEM, VSSL_MFSTS.POST-QUERY, VSSL_MFSTS.PRE-INSERT |
| VSSL_PSNGR_STATS | SELECT | PU CGUV$CHK_VPSS_PK, VSSL_PSNGR_STATS.PRE-INSERT |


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
| USR_CONFIRM | Caution | تأكـــــــيد | MISSING SOURCE | نعم/لا | PU EXEC_FUNS | None:None |
| USR_CONFIRM_B | Caution | تأكـــــــيد | MISSING SOURCE | نعم/لا | not referenced by literal name | None:None |


## 12. Parameters & Globals

| Parameter | Data type | Default | Subclassed from | Where used |
|---|---|---|---|---|
| P_SHPG_AGNT_NBR | Number | default/OLB | – | FORM.WHEN-NEW-FORM-INSTANCE, PU ADJ_FUNS, PU EXECUTE_FUNCTION, PU PRINT_REPORT, PU SET_DFLTS, VSSL_MFSTS.WHEN-NEW-RECORD-INSTANCE |
| P_CTRL_LAST_EXEC_CD | default (CHAR) / OLB | default/OLB | – | PU EXECUTE_FUNCTION, PU EXEC_FUNS |
| P_BANK_CD | Number | default/OLB | – | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| P_BANK_BRNCH_CD | Number | default/OLB | – | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| P_BRKR_PORT_CD | Number | 99 | – | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| P_LIC_TYPE | Number | 2 | – | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| P_BRKR_NBR | Number | 1365 | – | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| P_CLASS_CD | Number | 1 | – | PU CHECH_SUSP_SHIPS, PU EDI_MSG_LOV, PU EXECUTE_FUNCTION, PU FOR_EDI_MSG, PU PRINT_REPORT |
| P_JOB_ID | Number | default/OLB | – | MFST_FRAMES.WHEN-NEW-RECORD-INSTANCE, PU ADJ_FUNS, PU CHECH_SUSP_SHIPS, PU EDI_MSG_LOV, PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| P_CURRENT_ITEM | default (CHAR) / OLB | default/OLB | – | FORM.WHEN-TIMER-EXPIRED, PU EXEC_FUNS |
| P_GROUP_CD | Number | 1 | – | PU EXECUTE_FUNCTION, PU OPEN_SHIPS_FRM, PU PRINT_REPORT |
| P_USER_TYPE | Number | 1 | – | FORM.WHEN-NEW-FORM-INSTANCE, PU ADJ_FUNS, PU CHECH_SUSP_SHIPS, PU CHK_USER_ALWD_OPRTNS, PU EDI_MSG_LOV, PU EXECUTE_FUNCTION, PU FOR_EDI_MSG, PU PRINT_REPORT, VSSL_MFSTS.MFST_NBR.WHEN-VALIDATE-ITEM, VSSL_MFSTS.WHEN-NEW-RECORD-INSTANCE … (+1) |
| P_PORT_TYPE | Number | default/OLB | – | MFST_FRAMES.PRE-DELETE, MFST_FRAMES.PRE-INSERT, MFST_FRAMES.PRE-UPDATE, MFST_ROUTES.PRE-DELETE, MFST_ROUTES.PRE-INSERT, MFST_ROUTES.PRE-UPDATE, PU ADJ_FUNS, PU EXECUTE_FUNCTION, PU PRINT_REPORT, VSSL_MFSTS.PRE-INSERT … (+4) |
| P_CURR_PORT_CD | Number | 30 | – | FORM.WHEN-NEW-FORM-INSTANCE, MFST_PCS.PORT_CNTRCTR_CD.WHEN-VALIDATE-ITEM, PU ADJ_FUNS, PU CGUI$GET_NEXT_SEA_ROUTE_ISN_SE, PU EXECUTE_FUNCTION, PU EXEC_FUNS, PU KEY_CONTROL, PU PRINT_REPORT, PU SET_DFLTS, VSSL_MFSTS.PRE-INSERT … (+2) |
| P_MODULE_ID | Number | 1143 | – | FORM.WHEN-NEW-FORM-INSTANCE, PU KEY_CONTROL |
| P_MODULE_NAME | default (CHAR) / OLB | إسم الشاشة | – | FORM.KEY-DUPREC, FORM.KEY-EDIT, FORM.KEY-F5, FORM.WHEN-NEW-FORM-INSTANCE, FORM.WHEN-WINDOW-ACTIVATED, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED, TOOLBAR.RE_ENTER_QUERY.WHEN-BUTTON-PRESSED, TOOLBAR.SAVE.WHEN-BUTTON-PRESSED |
| P_APPLICATION_NAME | default (CHAR) / OLB | إسم النظام | – | – |
| P_USER_ID | default (CHAR) / OLB | SYSADMIN | – | FORM.WHEN-NEW-FORM-INSTANCE, PU EDI_MSG_LOV, PU EXECUTE_FUNCTION, PU FOR_EDI_MSG, PU KEY_CONTROL, PU OPEN_SHIPS_FRM, PU PRINT_REPORT |
| P_WS_ID | default (CHAR) / OLB | NO_TRM_DEF | – | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| P_USER_NAME | default (CHAR) / OLB | اسم المستخدم | – | FORM.KEY-DUPREC, FORM.KEY-EDIT, FORM.KEY-F5, FORM.WHEN-WINDOW-ACTIVATED, PU EDI_MSG_LOV, PU EXECUTE_FUNCTION, PU PRINT_REPORT, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED, TOOLBAR.RE_ENTER_QUERY.WHEN-BUTTON-PRESSED, TOOLBAR.SAVE.WHEN-BUTTON-PRESSED |
| CG$STARTUP_MODE | default (CHAR) / OLB | NORMAL | – | – |
| P_BL_ROUTES | default (CHAR) / OLB | 1 | – | – |
| MFST_DT_CHK_DAYS | default (CHAR) / OLB | 15 | – | FORM.WHEN-NEW-FORM-INSTANCE, VSSL_MFSTS.ARRVL_DT.WHEN-VALIDATE-ITEM, VSSL_MFSTS.DPTR_DT.WHEN-VALIDATE-ITEM, VSSL_MFSTS.UNLD_DT.WHEN-VALIDATE-ITEM |
| RESET_BLOCKS | default (CHAR) / OLB | – | – | PU RESET_BLOCKS, VSSL_MFSTS.WHEN-NEW-RECORD-INSTANCE |
| RESET_ITEMS | default (CHAR) / OLB | – | – | PU CHANGE_BLOCK_ITEMS_PROPS, PU RESET_ITEMS, VSSL_MFSTS.WHEN-NEW-RECORD-INSTANCE |
| P_MFST_PORT_CD | default (CHAR) / OLB | – | – | VSSL_MFSTS.MFST_NBR.KEY-NEXT-ITEM |
| P_MFST_DT | default (CHAR) / OLB | – | – | VSSL_MFSTS.MFST_NBR.KEY-NEXT-ITEM |
| P_MFST_NBR | default (CHAR) / OLB | – | – | FORM.WHEN-NEW-FORM-INSTANCE, VSSL_MFSTS.MFST_NBR.KEY-NEXT-ITEM |
| P_MFST_TYPE | default (CHAR) / OLB | 1 | – | PU CALL_SHIPS_LOV, PU CHK_USER_ALWD_OPRTNS, PU EXEC_FUNS, PU SET_DFLTS, VSSL_MFSTS.MFST_NBR.KEY-NEXT-ITEM |
| P_TRNFRD_MFST | default (CHAR) / OLB | – | – | FORM.WHEN-NEW-FORM-INSTANCE, PU CALL_SHIPS_LOV, VSSL_MFSTS.POST-QUERY, VSSL_MFSTS.SHIP_CD.KEY-NEXT-ITEM, VSSL_MFSTS.SHIP_CD.WHEN-VALIDATE-ITEM, VSSL_MFSTS.TRNFR_SRCE_PORT_CD.WHEN-VALIDATE-ITEM, VSSL_MFSTS.WHEN-NEW-RECORD-INSTANCE |

### 12.1 :GLOBAL variables (41)

| Global | Read in | Written in |
|---|---|---|
| ADD_DPTR_CHNG_ACTVTY | VSSL_MFSTS.PRE-UPDATE, VSSL_MFSTS.WHEN-NEW-RECORD-INSTANCE | FORM.WHEN-NEW-FORM-INSTANCE, PU UPDT_DPTR_DT, VSSL_MFSTS.PRE-UPDATE, VSSL_MFSTS.WHEN-NEW-RECORD-INSTANCE |
| ADD_UNLD_CHNG_ACTVTY | VSSL_MFSTS.PRE-UPDATE, VSSL_MFSTS.WHEN-NEW-RECORD-INSTANCE | FORM.WHEN-NEW-FORM-INSTANCE, PU UPDT_UNLD_DT, VSSL_MFSTS.PRE-UPDATE, VSSL_MFSTS.WHEN-NEW-RECORD-INSTANCE |
| AGNT_ARBC_NAME | MFST_FRAMES.SHPG_AGNT_NBR.KEY-LISTVAL, VSSL_MFSTS.SHPG_AGNT_NBR.KEY-LISTVAL | – |
| CG$HP_HFILE | FORM.KEY-HELP, MFST_FRAMES.KEY-HELP, MFST_PCS.KEY-HELP, MFST_ROUTES.KEY-HELP, VSSL_MFSTS.KEY-HELP, VSSL_PSNGR_STATS.KEY-HELP | FORM.KEY-HELP, MFST_FRAMES.KEY-HELP, MFST_PCS.KEY-HELP, MFST_ROUTES.KEY-HELP, VSSL_MFSTS.KEY-HELP, VSSL_PSNGR_STATS.KEY-HELP |
| CG$HP_HPATH | FORM.KEY-HELP, MFST_FRAMES.KEY-HELP, MFST_PCS.KEY-HELP, MFST_ROUTES.KEY-HELP, VSSL_MFSTS.KEY-HELP, VSSL_PSNGR_STATS.KEY-HELP | FORM.PRE-FORM |
| CG$QUERY_MODE | FORM.KEY-MENU, FORM.ON-POPULATE-DETAILS, FORM.WHEN-NEW-BLOCK-INSTANCE, PU CG$WHEN_NEW_FORM_INSTANCE | PU CG$WHEN_NEW_FORM_INSTANCE |
| CG$TEMP_0 | MFST_ROUTES.KEY-DUPREC | MFST_ROUTES.KEY-DUPREC |
| CRTY_ARBC_NAME | MFST_ROUTES.CTRY_CD.KEY-LISTVAL, VSSL_PSNGR_STATS.CTRY_CD.KEY-LISTVAL | – |
| CTRY_CD | MFST_ROUTES.CTRY_CD.KEY-LISTVAL, MFST_ROUTES.FRGN_PORT_CD.KEY-LISTVAL, VSSL_PSNGR_STATS.CTRY_CD.KEY-LISTVAL | – |
| CURRENT_DT | – | FORM.PRE-FORM |
| CURRENT_VER | FORM.WHEN-NEW-FORM-INSTANCE, FORM.WHEN-WINDOW-ACTIVATED | FORM.PRE-FORM, FORM.WHEN-WINDOW-ACTIVATED |
| CURRENT_VERSION | TOOLBAR.HELP.WHEN-BUTTON-PRESSED | – |
| CURR_BLOCK | PU CALL_BLS_LOV, PU CALL_CNTNRS_LOV | MFST_FRAMES.WHEN-NEW-BLOCK-INSTANCE, MFST_FRAMES.WHEN-NEW-RECORD-INSTANCE, VSSL_MFSTS.WHEN-NEW-BLOCK-INSTANCE, VSSL_MFSTS.WHEN-NEW-RECORD-INSTANCE |
| EXEC_QRY_NOW | VSSL_MFSTS.MFST_DT.WHEN-NEW-ITEM-INSTANCE, VSSL_MFSTS.MFST_NBR.KEY-NEXT-ITEM | PU EXEC_FUNS, VSSL_MFSTS.MFST_LOV_BUT.WHEN-BUTTON-PRESSED, VSSL_MFSTS.MFST_NBR.KEY-LISTVAL, VSSL_MFSTS.MFST_NBR.KEY-NEXT-ITEM, VSSL_MFSTS.WHEN-NEW-BLOCK-INSTANCE, VSSL_MFSTS.WHEN-NEW-RECORD-INSTANCE |
| EXIT | FORM.KEY-EXIT, TOOLBAR.EXIT.WHEN-BUTTON-PRESSED | FORM.PRE-FORM, FORM.WHEN-NEW-FORM-INSTANCE |
| FETCH_COUNTER | VSSL_MFSTS.MFST_DT.WHEN-NEW-ITEM-INSTANCE, VSSL_MFSTS.MFST_NBR.KEY-NEXT-ITEM | VSSL_MFSTS.MFST_NBR.KEY-NEXT-ITEM |
| FPORT_CD | MFST_ROUTES.FRGN_PORT_CD.KEY-LISTVAL | – |
| FPORT_ENG_NAME | MFST_ROUTES.FRGN_PORT_CD.KEY-LISTVAL | – |
| G_TIME_OUT | – | FORM.WHEN-NEW-FORM-INSTANCE, FORM.WHEN-TIMER-EXPIRED |
| ITEM_NAME | – | FORM.WHEN-NEW-FORM-INSTANCE |
| LETTER_DT | VSSL_MFSTS.PRE-UPDATE | – |
| LETTER_NBR | PU EXEC_FUNS, VSSL_MFSTS.PRE-UPDATE | – |
| MFST_DT | VSSL_MFSTS.MFST_LOV_BUT.WHEN-BUTTON-PRESSED, VSSL_MFSTS.MFST_NBR.KEY-LISTVAL, VSSL_MFSTS.MFST_NBR.KEY-NEXT-ITEM | PU EXEC_FUNS, VSSL_MFSTS.MFST_LOV_BUT.WHEN-BUTTON-PRESSED, VSSL_MFSTS.MFST_NBR.KEY-LISTVAL, VSSL_MFSTS.MFST_NBR.KEY-NEXT-ITEM, VSSL_MFSTS.WHEN-NEW-BLOCK-INSTANCE, VSSL_MFSTS.WHEN-NEW-RECORD-INSTANCE |
| MFST_NBR | VSSL_MFSTS.MFST_LOV_BUT.WHEN-BUTTON-PRESSED, VSSL_MFSTS.MFST_NBR.KEY-LISTVAL, VSSL_MFSTS.MFST_NBR.KEY-NEXT-ITEM | PU EXEC_FUNS, VSSL_MFSTS.MFST_LOV_BUT.WHEN-BUTTON-PRESSED, VSSL_MFSTS.MFST_NBR.KEY-LISTVAL, VSSL_MFSTS.MFST_NBR.KEY-NEXT-ITEM, VSSL_MFSTS.WHEN-NEW-BLOCK-INSTANCE, VSSL_MFSTS.WHEN-NEW-RECORD-INSTANCE |
| ORG_DPTR_DT | – | FORM.WHEN-NEW-FORM-INSTANCE, PU UPDT_DPTR_DT, VSSL_MFSTS.WHEN-NEW-RECORD-INSTANCE |
| ORG_UNLD_DT | – | PU UPDT_UNLD_DT, VSSL_MFSTS.POST-QUERY, VSSL_MFSTS.WHEN-NEW-BLOCK-INSTANCE, VSSL_MFSTS.WHEN-NEW-RECORD-INSTANCE |
| PORT_CD | VSSL_MFSTS.MFST_NBR.KEY-NEXT-ITEM, VSSL_MFSTS.PRE-UPDATE, VSSL_MFSTS.TRNFR_SRCE_PORT_CD.KEY-LISTVAL | PU EXEC_FUNS, VSSL_MFSTS.MFST_LOV_BUT.WHEN-BUTTON-PRESSED, VSSL_MFSTS.MFST_NBR.KEY-LISTVAL, VSSL_MFSTS.MFST_NBR.KEY-NEXT-ITEM |
| PORT_CNTRCTR_ANAME | MFST_PCS.PORT_CNTRCTR_CD.KEY-LISTVAL | – |
| PORT_CNTRCTR_CD | MFST_PCS.PORT_CNTRCTR_CD.KEY-LISTVAL | – |
| PORT_NAME | VSSL_MFSTS.TRNFR_SRCE_PORT_CD.KEY-LISTVAL | – |
| ROWID | VSSL_MFSTS.WHEN-NEW-RECORD-INSTANCE | FORM.WHEN-NEW-FORM-INSTANCE, VSSL_MFSTS.WHEN-NEW-BLOCK-INSTANCE, VSSL_MFSTS.WHEN-NEW-RECORD-INSTANCE |
| SHIP_CD | PU CALL_SHIPS_LOV | – |
| SHIP_TYPE_CD | VSSL_MFSTS.SHIP_CD.WHEN-VALIDATE-ITEM | PU DSP_SHIP_DATA, VSSL_MFSTS.WHEN-NEW-BLOCK-INSTANCE |
| SHPG_AGNT_NBR | MFST_FRAMES.SHPG_AGNT_NBR.KEY-LISTVAL, VSSL_MFSTS.SHPG_AGNT_NBR.KEY-LISTVAL | – |
| SUPP_TITLE_CD | VSSL_MFSTS.PRE-UPDATE | – |
| SYSTEM_OBJ | PU EXECUTE_FUNCTION, PU PRINT_REPORT | PU EXECUTE_FUNCTION (DEFAULT_VALUE), PU PRINT_REPORT (DEFAULT_VALUE) |
| TIMER | – | FORM.WHEN-NEW-FORM-INSTANCE, PU WHEN_TIMER_EXPIRED_MSG |
| VAR_EDI_START_DATE | FORM.WHEN-NEW-FORM-INSTANCE, MFST_FRAMES.SHPG_AGNT_NBR.WHEN-VALIDATE-ITEM, VSSL_MFSTS.SHPG_AGNT_NBR.WHEN-VALIDATE-ITEM | FORM.WHEN-NEW-FORM-INSTANCE |
| V_DELETE | PU KEY_CONTROL | PU KEY_CONTROL |
| V_INSERT | PU KEY_CONTROL | PU KEY_CONTROL |
| V_UPDATE | PU KEY_CONTROL | PU KEY_CONTROL |

### 12.2 :SYSTEM variables (17)

| Variable | Used in |
|---|---|
| BLOCK_STATUS | FORM.KEY-CLRREC |
| COORDINATION_OPERATION | FORM.ON-CLEAR-DETAILS |
| CURRENT_FORM | FORM.KEY-EDIT, FORM.KEY-EXIT, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED |
| CURSOR_BLOCK | FORM.ON-POPULATE-DETAILS, FORM.WHEN-NEW-BLOCK-INSTANCE, MFST_FRAMES.ACTL_RGSTRD_BLS.KEY-LISTVAL, MFST_FRAMES.ACTL_RGSTRD_CNTNRS.KEY-LISTVAL, MFST_FRAMES.AGNT_ARBC_NAME.KEY-LISTVAL, MFST_FRAMES.AGNT_TOT_BLS.KEY-LISTVAL … (+64) |
| CURSOR_ITEM | FORM.WHEN-NEW-BLOCK-INSTANCE, MFST_FRAMES.ACTL_RGSTRD_BLS.KEY-LISTVAL, MFST_FRAMES.ACTL_RGSTRD_CNTNRS.KEY-LISTVAL, MFST_FRAMES.AGNT_ARBC_NAME.KEY-LISTVAL, MFST_FRAMES.AGNT_TOT_BLS.KEY-LISTVAL, MFST_FRAMES.AGNT_TOT_CNTNRS.KEY-LISTVAL … (+67) |
| CURSOR_RECORD | MFST_FRAMES.ACTL_RGSTRD_BLS.KEY-LISTVAL, MFST_FRAMES.ACTL_RGSTRD_CNTNRS.KEY-LISTVAL, MFST_FRAMES.AGNT_ARBC_NAME.KEY-LISTVAL, MFST_FRAMES.AGNT_TOT_BLS.KEY-LISTVAL, MFST_FRAMES.AGNT_TOT_CNTNRS.KEY-LISTVAL, MFST_FRAMES.AGNT_TOT_LDPRMTS.KEY-LISTVAL … (+60) |
| CURSOR_VALUE | TITLE.SYSTEM_DATE.WHEN-VALIDATE-ITEM, VSSL_MFSTS.ARRVL_DT.WHEN-VALIDATE-ITEM, VSSL_MFSTS.DPTR_DT.WHEN-VALIDATE-ITEM, VSSL_MFSTS.MFST_DT.WHEN-VALIDATE-ITEM, VSSL_MFSTS.UNLD_DT.WHEN-VALIDATE-ITEM |
| FORM_STATUS | FORM.KEY-CLRFRM, FORM.KEY-DELREC, FORM.KEY-EXIT, TOOLBAR.SAVE.WHEN-BUTTON-PRESSED |
| LAST_RECORD | FORM.KEY-DOWN |
| MASTER_BLOCK | FORM.ON-CLEAR-DETAILS |
| MESSAGE_LEVEL | PU EXEC_FUNS |
| MODE | FORM.KEY-CQUERY, FORM.KEY-EDIT, FORM.KEY-EXIT, MFST_FRAMES.ACTL_RGSTRD_BLS.KEY-LISTVAL, MFST_FRAMES.ACTL_RGSTRD_CNTNRS.KEY-LISTVAL, MFST_FRAMES.AGNT_ARBC_NAME.KEY-LISTVAL … (+66) |
| RECORD_STATUS | FORM.KEY-EXIT, MFST_FRAMES.WHEN-NEW-RECORD-INSTANCE, MFST_ROUTES.CTRY_CD.WHEN-VALIDATE-ITEM, MFST_ROUTES.FRGN_PORT_CD.WHEN-VALIDATE-ITEM, MFST_ROUTES.PORT_TYPE_CD.WHEN-VALIDATE-ITEM, VSSL_MFSTS.AGNT_MFST_NBR.WHEN-NEW-ITEM-INSTANCE … (+6) |
| TAB_NEW_PAGE | FORM.WHEN-TAB-PAGE-CHANGED |
| TRIGGER_BLOCK | FORM.KEY-CLRREC, FORM.KEY-CQUERY, FORM.ON-CLEAR-DETAILS |
| TRIGGER_ITEM | TITLE.SYSTEM_DATE.WHEN-VALIDATE-ITEM, VSSL_MFSTS.ARRVL_DT.WHEN-VALIDATE-ITEM, VSSL_MFSTS.DPTR_DT.WHEN-VALIDATE-ITEM, VSSL_MFSTS.MFST_DT.WHEN-VALIDATE-ITEM, VSSL_MFSTS.UNLD_DT.WHEN-VALIDATE-ITEM |
| TRIGGER_RECORD | MFST_FRAMES.POST-QUERY, MFST_PCS.POST-QUERY, MFST_ROUTES.POST-QUERY, VSSL_MFSTS.POST-QUERY, VSSL_PSNGR_STATS.POST-QUERY |


## 13. Menu & Security

### 13.1 Menu and functions

| Property | Value |
|---|---|
| Menu module | `CIC_MENU`; several menu entries open SPSS2110 with a different `P_MFST_TYPE` (and `P_TRNFRD_MFST` for transferred land manifests) |
| In-form menu | LSIDE / KEY-F9: TMPLT functions of the module (`SC_SYSTEM_OBJECTS`); `ADJ_FUNS` enables them by stage / user type / data, `EXEC_FUNS` runs them |
| Functions (EXEC_FUNS) | CD5_TRNFR2AGNT, CD10_TRNFR2REVIEW, CD15_BACK2AGNT, CD20_OPEN_DTLS_FRM, CD25_CRCT_UNLD_DT, UPDT_DPTR_DT, CD35_OPEN_PRMTS_FRM, CD40_DSP_MFST_CNTNRS, CD45_DSP_MFST_BLS, CD50_ACPT_MFST, DSP_MFST_STAT, DSP_BLS_DTLS, DSP_MFST_ERRS, PRINT_MNFST_DTLS, DISP_LPS, SUP_CHNG_SHIP_CD, SUP_CHNG_VYG_NBR, SUP_CHNG_ARRVL_DT, SUP_CHNG_UNLD_DT, SUP_CHNG_DPTR_DT, SUP_RETURN_TO_MNFST, UPDT_MFST_HDR, ACCPT_EXCESS_BLS, APPROVE_EXCESS_BLS, CHNG_ALL_MFST_DATA, RESUB_EDI_MFST (body commented out), ACCPT_TRNSFR_BLS, PRINT_TRAVEL_PERMIT, PRINT_UNLOAD_PERMIT, MOD_CALL_BACK |
| Callers | menu; other forms with P_MFST_PORT_CD / P_MFST_NBR / P_MFST_DT / P_MFST_TYPE (query on entry) |

### 13.2 Data security

| Mechanism | Location | Details |
|---|---|---|
| Shipping agent users | P_USER_TYPE = 3, P_SHPG_AGNT_NBR | form refused without agent number (18-70); agent fixed on new records; other agents' manifests query-only; import types query-only for agents (CHK_USER_ALWD_OPRTNS) |
| Port | P_CURR_PORT_CD | new manifest in the user's port (PORT_CD enterable only for ports 99 / 34); another port's manifest query-only |
| Stage locks | WHEN-NEW-RECORD-INSTANCE of every block | stage 5 / 6, EDI status 4, BL attached to a declaration, load permits → query only |
| Port type | P_PORT_TYPE = 2 | no insert / update in any block (PRE-INSERT / PRE-UPDATE refuse) |
| Activity log | all DML and functions | `ACTIVITY.ADD_ACTIVITY(18, 1 header / 2 frame / 3 route / 26 passengers / 4 BL, action, key)` |
| DB journaling | SUP_CHNG_UNLD_DT / SUP_CHNG_DPTR_DT | `DB_JOURNAL.JOURNALING_ON(port, support title, letter nbr, letter dt)` around the update |
| EDI triggers | `SEA_SHPMT.ENABLE_MAFAME / DISABLE_MAFAME` | switch the EDI change capture on for EDI manifests (EDI_ACCOUNT_ID set, EDI_STA_CD ≠ 9) |

### 13.3 APEX mapping notes

- Application 203530, main page **2110**, search page **211001**; page access by application privileges (CLAUDE.md §8).
- Menu parameters become application items set by the navigation-menu link (`P_MFST_TYPE`, `P_TRNFRD_MFST`); user facts
  (`P_USER_TYPE`, `P_SHPG_AGNT_NBR`, `P_PORT_TYPE`, `P_JOB_ID`, `P_CLASS_CD`) come from the f345 login items where they exist.
- Functions → f345 Page Functions list + DAs `<CODE> EXECUTE-FUNCTION` (IMPR1110 pattern); SUPPORT_ENTRY → dialog page 9001.

## 14. Risk Assessment

| # | Risk | Location | Level | Reason | Proposed APEX approach |
|---|---|---|---|---|---|
| 1 | One form serves 7 manifest types; labels, visible items, tab pages and checks change with MFST_TYPE / P_TRNFRD_MFST | WHEN-NEW-FORM-INSTANCE, WHEN-NEW-RECORD-INSTANCE, SET_DFLTS | High | many server-side conditions | application item `P_MFST_TYPE` from the menu link; Server-side conditions / label substitutions computed Before Header |
| 2 | Stage workflow (CHNG_MFST_STG, SEA_SHPMT.REVIEW_MFST_DATA, CHK_LOAD_PERMITS, CHECH_SUSP_SHIPS) with COMMIT inside functions | EXEC_FUNS, T2AGNT / T2CUSTM / BAK2AGNT / ACPT_BUT | High | transaction scope | one package member per function, page commits; errors through FORMS_APX |
| 3 | Field-level unlocking after a support letter (SUP_CHNG_*: CHANGE_BLOCK_ITEMS_PROPS / RESET_ITEMS / RESET_BLOCKS, CHOSEN_FUN) + DB_JOURNAL | WNRI, PRE-UPDATE, EXEC_FUNS | High | Forms property juggling | hidden item `P2110_CHOSEN_FUN`; read-only conditions per item = `SPSS2110.<ITEM>_IS_READ_ONLY`; SUPPORT_ENTRY dialog then Submit |
| 4 | Read-only rules for the whole record and each detail block (stage, EDI 4, user type, other port / agent, load permits, BL in a declaration, 1–2 days after arrival / departure) | WNRI of all blocks, ADJ_FUNS | High | many combinations | BOOLEAN functions `VSSL_MFSTS_IS_READ_ONLY`, `MFST_FRAMES_IS_READ_ONLY`, … used by item / grid conditions |
| 5 | MFST_NBR from `SEA_SHPMT.GET_NEXT_MFST_NBR` at insert; PRE-INSERT refuses when the agent has unpaid / unaccepted transshipments | VSSL_MFSTS.PRE-INSERT | Medium | DB package | `PRE_INSERT` member; the key is known only after the insert (ROWID returned) |
| 6 | PRE-INSERT requires a MFST_PCS row before the header exists | VSSL_MFSTS.PRE-INSERT | High | in APEX the detail grids need the stored header | **open question 15 #3** |
| 7 | Detail DML with activity, MAX + 1 sequences (STAT_SEQ, ORDER_SEQ), GNRL sequence ROUTE_ISN | detail PRE-INSERT | Medium | concurrent inserts | IG PL/SQL DML per row (IMPR1140 pattern) |
| 8 | 12 LOV forms with parameters (agent type 9 / status 2, ship type by manifest type, foreign ports of a country, contractors of the port) | CALL_*_LOV, KEY-LISTVAL | Medium | new LOV_APX functions | shared LOVs in LOV_APX; display-only lists (containers, BLs, errors, load permits) → modal report pages or TODO |
| 9 | Penalties (SEA_SHPMT_SCREEN form package with COMMIT, INTRFACE.FLASH_ALERT) and SADAD bills (SADAD4PORT.SEND_BILL) | APPROVE_EXCESS_BLS, UPDATE_MNFST_SADAD_BILLS | High | external effects, inner COMMIT | moved into SPSS2110 without COMMIT; message text returned |
| 10 | Reports PRINT_MNFST_DTLS / PRINT_TRAVEL_PERMIT / PRINT_UNLOAD_PERMIT via TMPLT parameter list | EXEC_FUNS | Medium | report engine | report pages when converted (report pattern) – TODO |
| 11 | Unique-key warnings (CGUV$CHK_VM_UK / VM_ARVL_UK) are warnings ('W') in Forms; the DB keys VM_UK / VM_ARVL_UK raise at insert | item WVIs | Low | – | warning text via FORMS_APX message, constraint Text Messages |

## 15. Open Questions / Missing Sources

| # | Open question / missing source | Status (2026-11-29) | Why it matters | Needed from |
|---|---|---|---|---|
| 1 | How does APEX get the menu parameters `P_MFST_TYPE` / `P_TRNFRD_MFST` (one menu entry per type) and the user facts `P_USER_TYPE`, `P_SHPG_AGNT_NBR`, `P_PORT_TYPE`, `P_JOB_ID`? | **Decided (user 2026-11-29):** new application items P_MFST_TYPE, P_TRNFRD_MFST (set by the menu links), P_SHPG_AGNT_NBR, P_JOB_ID, P_PORT_TYPE (set at login – TODO for the f345 login owner) | the whole page depends on MFST_TYPE | – |
| 2 | Scope of the first delivery: the 25 functions, 12 LOV forms, reports and called forms (SPSS2120 details, status, permits) | **Decided (user 2026-11-29): two phases.** Phase 1 = header + 4 grids + validations + LOVs + stage functions (CD5, CD10, CD15, CD25, UPDT_DPTR_DT, CD50, UPDT_MFST_HDR, CHNG_ALL_MFST_DATA) + SUPPORT_ENTRY functions (SUP_*). Phase 2 = penalty / excess-BL functions, display lists (containers, BLs, errors, load permits), reports, SPSS2120 / SPSS1100 / status / permits links (TODO in the spec) | size | – |
| 3 | VSSL_MFSTS.PRE-INSERT refuses a header without an unloading contractor (MFST_PCS), but in APEX the detail grids are saved after the header | **Decided (user 2026-11-29):** header saved first; at least one contractor is required by the stage functions (transfer to agent / review / accept) instead of PRE-INSERT (`-- SUGGESTION` noted) | a new manifest could never be saved | – |
| 4 | `SEA_SHPMT` (GET_NEXT_MFST_NBR, REVIEW_MFST_DATA, CHNG_MFST_STG, CHK_AGNT_IS_ACTV, CHK_MFST_HAS_BL_DCLTN_ATCH, CHK_CNTNR_CONTENTS, ACCEPT_SPECIAL_BL, ENABLE/DISABLE_MAFAME), `DB_JOURNAL`, `REVENUE`, `GNRL`, `SADAD4PORT`, `HIJDATE_DB` | DB packages, signatures taken from the calls – **MISSING SOURCE** | grants to LIB_APX_USR, exact types | DBA |
| 5 | DDL of VSSL_MFSTS (keys SVM_PK, VM_UK, VM_ARVL_UK), MFST_FRAMES (MF_PK), VSSL_PSNGR_STATS (VPSS_PK), MFST_ROUTES (ROUTE_ISN), MFST_PCS (MPC_PK) | **MISSING SOURCE** – from items, ON-ERROR, Designer units | grid keys | DBA |
| 6 | Texts of the CIC_AMSG messages 18-25 … 18-998 and 1-80 / 1-120 used by STR.DISPARBMSG | `scripts/cic_amsg.py` | messages | – |
