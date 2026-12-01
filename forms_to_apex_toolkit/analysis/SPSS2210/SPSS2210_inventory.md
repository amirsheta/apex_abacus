# SPSS2210 – Inventory & Migration Risk Assessment

## 1. Summary

- **Form:** SPSS2210 (Designer module "PREPARE DATA OF TRANSFERRED SHIPMENTS VOYAGE", supporting function SPSS2210): the voyage / transfer letter `SHPMTS_TRNFR_LETRS` (رحلات نقل البضائع بين الجمارك البحرية والميناء الجاف - train / truck voyages that move BLs and containers from the sea port to another customs office, the dry port), and on the tab canvas `CG$M_TAB_1` its transfer manifests `SHPMTS_TRNFR_MFSTS` (each one tied to a vessel manifest), the BL items transferred on the current manifest `SHPMTS_TRNFR_ITEMS` (a BL is attached with every item: ON-INSERT / ON-DELETE change the BL and item statuses), the container attach / detach (control block `DUMMY` + `SHPMTS_TRNFR_ITEMS_CNTNR`) and the transport methods `TRNFR_MTHDS`. The side menu has 19 functions (status changes of the voyage, BL / container / vehicle lists, reports, module calls) - converted in **phase 2**.
- **Source:** `forms/SPSS/SPSS2210_fmb.xml` (frmf2xml output, 722 KB); lookups of the LOV forms `LOV_VSSL_MFSTS`, `LOV_VSSL_BLS` (`forms/COMMON/lov_forms`); `INTRFACE.MAKE_BLOCK_FULL_OPERATION` of `forms/COMMON/libraries/CIC_LIB.pld` (insert / update / delete).
- **Target:** Oracle APEX 21.2 on Oracle Database 12.1.0.2, application **203530** (SPSS, built from f345), CLAUDE.md §4b, §4c
**Complexity: COMPLEX** · **business logic: COMPLEX** (BL / item status changes, EDI flags, activity log, fiscal-year numbering) · **Effort ESTIMATE: 8–10 developer-days** (phases 1 + 2 converted 2026-12-01, not compiled / imported)

### 1.1 Counts

| Object | Count | Notes |
|---|---|---|
| Blocks | 11 | 5 base-table: `SHPMTS_TRNFR_LETRS` (master), `SHPMTS_TRNFR_MFSTS`, `SHPMTS_TRNFR_ITEMS` (single record), `SHPMTS_TRNFR_ITEMS_CNTNR` (5 rows, query only + KEY-DELREC), `TRNFR_MTHDS`; control `DUMMY`, `CG$CTRL`; OLB frame TITLE, EDI_MSG, LSIDE, TOOLBAR |
| Items | 213 | business 130, frame 80, CG$CTRL 3 |
| Triggers | 386 (221 with code) | Form 35 · Block 48 · Item 303; most are OLB frame / Designer KEY-LISTVAL guards |
| Trigger PL/SQL lines | 6,484 total / 5,337 active | business ≈ 900 active lines |
| Program units | 81 | 3,824 total / 2,753 active; business ≈ 50 units (EXEC_FUNS 278, ADJ_FUNS 129, SET_DEST_PORT 186 ...) |
| Relations | 0 | Designer block synchronisation CGBS$ (join conditions in the block comments) |
| LOVs / record groups | 7 / 7 | Designer CGFK / CGDV LOVs; LOV forms PORTS_LOV, LOV_VSSL_MFSTS, LOV_VSSL_BLS, LOV_SEA_TRNFR_VYGS, LOV_SEA_TRNFR_MFSTS, LOV_BL_TRNFR_ITEMS, LOV_VSSL_BL_ITEMS, LOV_TRNFR_BLS / CNTNRS / VEHICLS |
| Canvases / Windows | 6 / 1 | CG$PAGE_1 (header) + tab canvas CG$M_TAB_1 (المانفيست / البوالص / الحاويات / وسيلة النقل) + OLB |
| Module parameters | 22 | frame parameters + `P_VYG_OPRTN` (1 prepare, 2 = default maintain in the destination port) |
| Alerts / visual attributes | 10 / 51 | OLB alerts |
| Attached libraries | 17 | CIC_LIB (STR, HIJDATE, INTRFACE), CIC_AMSG, TMPLT, NIB, CGBS$ … |

### 1.2 Complexity rubric

| Metric | Value | Category |
|---|---|---|
| Data blocks | 5 base-table + 1 control | Complex |
| Triggers | 221 with code | Complex |
| Lines of PL/SQL | ≈ 2,500 business lines | Complex |
| Master–detail | 3 levels (voyage → manifests → items / containers) | Complex |
| Called forms / libraries | 10 LOV / list forms, module calls, 2 reports | Complex |
| Special features | Hijri dates, EDI MAFAME flags, activity log, ON-INSERT / ON-DELETE replacing the DML | Complex |

## 2. Module header

| Property | Value |
|---|---|
| Form name | SPSS2210 |
| Title | SPSS2210 |
| First navigation block | SHPMTS_TRNFR_LETRS |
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
  SPSS2210

MODIFIED
  APPDEV248       16/06/26  11:19 created by Form Generator for
                                  Form Builder Version 6.0.3.11.0

Repository APPLICATION SYSTEM
  SEA&DRY_SHPMT Version 1

PURPOSE
  To support Functions: SPSS2210

MODULE DESCRIPTION
PREPARE DATA OF TRNSFERED SHIPMENTS VOYAGE.
هذه الوظيفة تستخدم لأعداد خطاب لرحلة نقل بعض الشحنات (البوالص و الحاويات) من الميناء البحري الى أي جمرك آخر ليتم ترسيمها هناك.
و سيتم تطبيق هذه الوظيفة لاعداد و صيانة البيانات على رحلة قطار السكة الحديد بين ميناء الدمام و الميناء الجاف بالرياض .

MODULE NOTES
Developed by Application Design Transformer from Function SPSS2210
Candidate Module because it is an elementary Function
Identified as a screen because not overnight and not retrieval only
.
.



TABLE USAGES
  BASE   SHPMTS_TRNFR_LETRS            SEL INS UPD
  BASE   SHPMTS_TRNFR_MFSTS            SEL INS UPD DEL
  BASE   SHPMTS_TRNFR_ITEMS            SEL INS     DEL
  BASE   SHPMTS_TRNFR_ITEMS            SEL         DEL
  BASE   TRNFR_MTHDS                   SEL INS UPD DEL

REFERENTIAL INTEGRITY RULES
Block SHPMTS_TRNFR_MFSTS
  Deletion of SHPMTS_TRNFR_MFSTS prevented if SHPMTS_TRNFR_ITEMS records exist
  Foreign key(s): STI_TVM_FK
  Deletion of SHPMTS_TRNFR_MFSTS prevented if DELAY_SEA_DLVY_ORDERS records exist
  Foreign key(s): DSD_TM_FK
  Deletion of SHPMTS_TRNFR_MFSTS prevented if SEA_DLVY_ORDERS records exist
  Foreign key(s): SDO_TM_FK

WARNINGS - 16/06/26  11:19
  01001: No PL/SQL block text for button item
         SHPMTS_TRNFR_LETRS.VYGS_LOV_BUT; Button has no
         functionality.
  01196: Column Usage SHPMTS_TRNFR_LETRS.VYG_UNLD_DT has display
         length 12 but format of length 10
  01474: Combo-box list style invalid
  01001: No PL/SQL block text for button item
         SHPMTS_TRNFR_MFSTS.VYG_MFST_LOV_BUT; Button has no
         functionality.
  01001: No PL/SQL block text for button item
         SHPMTS_TRNFR_MFSTS.VSSL_MFST_LOV_BUT; Button has no
         functionality.
  01280: display length = 6, item length = 5;
  01001: No PL/SQL block text for button item
         SHPMTS_TRNFR_MFSTS.RVIW_VSSL; Button has no functionality.
  01001: No PL/SQL block text for button item
         SHPMTS_TRNFR_MFSTS.MOVE2AGNT; Button has no functionality.
  01001: No PL/SQL block text for button item
         SHPMTS_TRNFR_MFSTS.MOV2CSTMS; Button has no functionality.
  01001: No PL/SQL block text for button item
         SHPMTS_TRNFR_MFSTS.BACK2AGNT; Button has no functionality.
  01001: No PL/SQL block text for button item
         SHPMTS_TRNFR_MFSTS.ACPT_VYG; Button has no functionality.
  01001: No PL/SQL block text for button item
         SHPMTS_TRNFR_MFSTS.TRNFR2DEST; Button has no functionality.
  01474: Combo-box list style invalid
  01001: No PL/SQL block text for button item
         SHPMTS_TRNFR_ITEMS.TRNFR_ITEMS_LOV_BUT; Button has no
         functionality.
  01001: No PL/SQL block text for button item
         SHPMTS_TRNFR_ITEMS.BL_SEQ_LOV_BUT; Button has no
         functionality.
  01474: Combo-box list style invalid
  01280: display length = 6, item length = 5;
  01001: No PL/SQL block text for button item
         SHPMTS_TRNFR_ITEMS.BL_ITEMS_LOV_BUT; Button has no
         functionality.
  01474: Combo-box list style invalid
  01280: display length = 6, item length = 3;
  01280: display length = 30, item length = 22;
  01196: Column Usage SHPMTS_TRNFR_ITEMS. has display length 10 but
         format of length 16
  01196: Column Usage SHPMTS_TRNFR_ITEMS. has display length 6 but
         format of length 16
  01196: Column Usage SHPMTS_TRNFR_ITEMS. has display length 10 but
         format of length 16
  01001: No PL/SQL block text for button item  DUMMY.LOV_BUT;
         Button has no functionality.
  01242: VSSL_CNTNRS.CNTNR_MRK enabled and navigable to allow
         scrolling on queried values
  01242: CNTNR_TYPES.CNTNR_TYPE enabled and navigable to allow
         scrolling on queried values
  01242: VSSL_BLS.BL_NBR enabled and navigable to allow scrolling
         on queried values
  01242: SHPG_AGNTS.AGNT_ARBC_NAME enabled and navigable to allow
         scrolling on queried values
  01242: VSSL_BL_ITEMS.ITEM_MARK enabled and navigable to allow
         scrolling on queried values
  01280: display length = 6, item length = 3;
  01494: 'Display in LOV' property for column ignored
  01494: 'Display in LOV' property for column ignored
  01494: 'Display in LOV' property for column ignored
  01494: 'Display in LOV' property for column ignored
  01494: 'Display in LOV' property for column ignored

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
| SHPMTS_TRNFR_LETRS | SHPMTS_TRNFR_LETRS | same as query source (default) | base-table | default/OLB | 4 | – | ORDER BY VYG_DT DESC       ,VYG_NBR DESC | default/OLB | default/OLB | false | default/OLB | CG$PAGE_1 | cic_olb.olb:CGSO$BLOCK |
| SHPMTS_TRNFR_MFSTS | SHPMTS_TRNFR_MFSTS | same as query source (default) | base-table | default/OLB | 4 | – | ORDER BY VYG_MFST_NBR | default/OLB | default/OLB | default/OLB | default/OLB | CG$M_TAB_1 | cic_olb.olb:CGSO$BLOCK |
| SHPMTS_TRNFR_ITEMS | SHPMTS_TRNFR_ITEMS | same as query source (default) | base-table | default/OLB | 4 | – | ORDER BY PRCSD_ITEM_SEQ       ,BL_SEQ | default/OLB | false | default/OLB | default/OLB | CG$M_TAB_1 | cic_olb.olb:CGSO$BLOCK |
| DUMMY | – | – | control (non-DB) | default/OLB | 4 | – | – | default/OLB | default/OLB | default/OLB | default/OLB | CG$M_TAB_1 | cic_olb.olb:CGSO$BLOCK_CT |
| SHPMTS_TRNFR_ITEMS_CNTNR | SHPMTS_TRNFR_ITEMS | same as query source (default) | base-table | 5 | 8 | – | – | false | false | default/OLB | default/OLB | CG$M_TAB_1 | cic_olb.olb:CGSO$BLOCK_MR |
| TRNFR_MTHDS | TRNFR_MTHDS | same as query source (default) | base-table | default/OLB | 4 | – | – | default/OLB | default/OLB | default/OLB | default/OLB | CG$M_TAB_1 | cic_olb.olb:CGSO$BLOCK |
| CG$CTRL | – | – | control (non-DB) | default/OLB | default/OLB | – | – | default/OLB | default/OLB | default/OLB | default/OLB | – | cic_olb.olb:CGSO$BLOCK_CT |

Block `SHPMTS_TRNFR_LETRS` comment (decoded):

```text
*******************************************************************

BLOCK NAME
  SHPMTS_TRNFR_LETRS

TABLE COMMENT


TABLE USAGE COMMENT
  Autogenerated by App Des Transformer.

TABLE USAGES
  BASE   SHPMTS_TRNFR_LETRS            SEL INS UPD
  ...    SRCE_PORT_CD                  SEL INS     NUL
  ...    VYG_NBR                       SEL INS     NUL
  ...    VYG_DT                        SEL INS
  ...    DEST_PORT_CD                  SEL INS UPD NUL
  ...    TRNF_LETR_NBR                 SEL INS UPD
  ...    LETR_SUB_NBR                  SEL INS UPD NUL
  ...    TRNF_LETR_DT                  SEL INS UPD
  ...    VYG_ARVL_DT                   SEL INS UPD
  ...    VYG_UNLD_DT                   SEL INS UPD
  ...    VYG_RMRKS                     SEL INS UPD NUL
  ...    VYG_STA_CD                    SEL INS UPD
  ...    EDI_ACCOUNT_ID                SEL INS UPD NUL
  ...    EDI_DOC_REF_NBR               SEL INS UPD NUL
  ...    EDI_STA_CD                        INS UPD NUL

TUI DESCRIPTION


*******************************************************************
```

Block `SHPMTS_TRNFR_MFSTS` comment (decoded):

```text
CG$LAYOUT_NEW_TAB_PAGE
*******************************************************************

BLOCK NAME
  SHPMTS_TRNFR_MFSTS

TABLE COMMENT


TABLE USAGE COMMENT
  Autogenerated by App Des Transformer.

TABLE USAGES
  BASE   SHPMTS_TRNFR_MFSTS            SEL INS UPD DEL
  ...    VYG_MFST_NBR                  SEL INS
  ...    VYG_MFST_DT                   SEL INS
  ...    VSSL_MFST_NBR                 SEL INS UPD NUL
  ...    VSSL_MFST_DT                  SEL INS UPD NUL
  ...    SRCE_PORT_CD                  SEL INS
  ...    VSSL_MFST_TYPE                SEL INS UPD NUL
  ...    VYG_NBR                       SEL INS UPD NUL
  ...    VYG_DT                        SEL INS UPD NUL
  ...    DEST_PORT_CD                  SEL INS UPD NUL

JOIN CONDITION
  SHPMTS_TRNFR_MFSTS.SRCE_PORT_CD = SHPMTS_TRNFR_LETRS.SRCE_PORT_CD
  SHPMTS_TRNFR_MFSTS.VYG_NBR = SHPMTS_TRNFR_LETRS.VYG_NBR
  SHPMTS_TRNFR_MFSTS.VYG_DT = SHPMTS_TRNFR_LETRS.VYG_DT

TUI DESCRIPTION


*******************************************************************
```

Block `SHPMTS_TRNFR_ITEMS` comment (decoded):

```text
CG$LAYOUT_NEW_TAB_PAGE
*******************************************************************

BLOCK NAME
  SHPMTS_TRNFR_ITEMS

TABLE COMMENT


TABLE USAGE COMMENT
  Autogenerated by App Des Transformer.

TABLE USAGES
  BASE   SHPMTS_TRNFR_ITEMS            SEL INS     DEL
  ...    PRCSD_ITEM_SEQ                SEL INS     NUL
  ...    BL_SEQ                        SEL INS     NUL
  ...    BL_ITEM_SEQ                   SEL INS     NUL
  ...    TRNSPRT_CAR_MRK               SEL INS     NUL
  ...    TRNFR_QTY                     SEL INS     NUL
  ...    TRNFR_WT                      SEL INS     NUL
  ...    VYG_MFST_NBR                  SEL INS     NUL
  ...    VYG_MFST_DT                   SEL INS     NUL
  ...    VSSL_MFST_NBR                 SEL INS     NUL
  ...    VSSL_MFST_DT                  SEL INS     NUL
  ...    MFST_TYPE                         INS     NUL
  ...    VYG_NBR                       SEL INS     NUL
  ...    VYG_DT                        SEL INS     NUL
  ...    DEST_PORT_CD                  SEL INS     NUL
  ...    SRCE_PORT_CD                  SEL INS

JOIN CONDITION
  SHPMTS_TRNFR_ITEMS.VYG_MFST_NBR = SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR
  SHPMTS_TRNFR_ITEMS.VYG_MFST_DT = SHPMTS_TRNFR_MFSTS.VYG_MFST_DT
  SHPMTS_TRNFR_ITEMS.SRCE_PORT_CD = SHPMTS_TRNFR_MFSTS.SRCE_PORT_CD

TUI DESCRIPTION


*******************************************************************
```

Block `DUMMY` comment (decoded):

```text
CG$LAYOUT_NEW_TAB_PAGE
*******************************************************************

BLOCK NAME
  DUMMY

TABLE COMMENT


TABLE USAGES
  LOOKUP

TUI DESCRIPTION


*******************************************************************
```

Block `SHPMTS_TRNFR_ITEMS_CNTNR` comment (decoded):

```text
CG$LAYOUT_SAME_TAB_PAGE
*******************************************************************

BLOCK NAME
  SHPMTS_TRNFR_ITEMS_CNTNR

TABLE COMMENT


TABLE USAGES
  BASE   SHPMTS_TRNFR_ITEMS            SEL         DEL
  ...    SRCE_PORT_CD                  SEL
  ...    MFST_TYPE
  ...    VYG_NBR                       SEL
  ...    VYG_DT                        SEL
  ...    VYG_MFST_NBR                  SEL
  ...    VYG_MFST_DT                   SEL
  ...    PRCSD_ITEM_SEQ                SEL
  ...    VSSL_MFST_NBR                 SEL
  ...    VSSL_MFST_DT                  SEL
  ...    BL_SEQ                        SEL
  ...    BL_ITEM_SEQ                   SEL

JOIN CONDITION
  SHPMTS_TRNFR_ITEMS_CNTNR.SRCE_PORT_CD = SHPMTS_TRNFR_MFSTS.SRCE_PORT_CD
  SHPMTS_TRNFR_ITEMS_CNTNR.VYG_MFST_NBR = SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR
  SHPMTS_TRNFR_ITEMS_CNTNR.VYG_MFST_DT = SHPMTS_TRNFR_MFSTS.VYG_MFST_DT

TUI DESCRIPTION


*******************************************************************
```

Block `TRNFR_MTHDS` comment (decoded):

```text
CG$LAYOUT_NEW_TAB_PAGE
*******************************************************************

BLOCK NAME
  TRNFR_MTHDS

TABLE COMMENT


TABLE USAGES
  BASE   TRNFR_MTHDS                   SEL INS UPD DEL
  ...    VYG_NBR                       SEL INS
  ...    VYG_DT                        SEL INS
  ...    SRCE_PORT_CD                  SEL INS
  ...    MTHD_SEQ                      SEL
  ...    TRPRT_TYPE_CD                 SEL INS UPD
  ...    MTHD_MRK_NBR                  SEL INS UPD NUL
  ...    LETR_NBR                      SEL INS UPD NUL
  ...    LETR_DATE                     SEL INS UPD NUL
  ...    DRIVER_NAME                   SEL INS UPD NUL
  ...    GUARD_NAME                    SEL INS UPD NUL
  ...    REMARKS                       SEL INS UPD NUL

JOIN CONDITION
  TRNFR_MTHDS.VYG_NBR = SHPMTS_TRNFR_LETRS.VYG_NBR
  TRNFR_MTHDS.VYG_DT = SHPMTS_TRNFR_LETRS.VYG_DT
  TRNFR_MTHDS.SRCE_PORT_CD = SHPMTS_TRNFR_LETRS.SRCE_PORT_CD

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

### 4.5 Block `SHPMTS_TRNFR_LETRS` (24 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | SRCE_PORT_CD | – | CGSO$NUMBER | – | 4 | SRCE_PORT_CD | – | true | CGFK$SHPMTS_TRNFR_LETRS_SRCE_P | – | – | CG$PAGE_1 | – | ·/false/· | جمرك الاصدار | – | رمز جمرك الاصدار - list of values available |
| 2 | SRCE_PORT_CD2 | – | CGSO$LOV_BUT | – | – | – | – | – | – | – | – | CG$PAGE_1 | – | – | – | – | – |
| 3 | VYG_PORT_NAME | – | CGSO$CHAR_ARB_DO | – | 40 | – | false | false | – | – | – | CG$PAGE_1 | – | ·/·/true | – | – | اسم الميناء |
| 4 | VYG_NBR | – | CGSO$NUMBER | – | 11 | VYG_NBR | – | – | – | – | – | CG$PAGE_1 | – | ·/false/· | رقم الرحلة | – | رقم الرحلة |
| 5 | VYGS_LOV_BUT | – | CGSO$LOV_BUT | – | 2 | – | false | – | – | – | – | CG$PAGE_1 | – | – | – | – | – |
| 6 | VYG_DT | – | CGSO$HDATE_ARB | – | – | VYG_DT | – | true | – | – | – | CG$PAGE_1 | – | ·/false/· | تاريخ الرحلة | – | تاريخ الرحلة |
| 7 | DEST_PORT_CD | – | CGSO$NUMBER | – | 4 | DEST_PORT_CD | – | true | CGFK$SHPMTS_TRNFR_LETRS_DEST_P | – | – | CG$PAGE_1 | – | – | جمرك وصول | – | رمز جمرك الوصول - list of values available |
| 8 | DEST_PORT_CD2 | – | CGSO$LOV_BUT | – | – | – | – | – | – | – | – | CG$PAGE_1 | – | – | – | – | – |
| 9 | DEST_PORT_NAME | – | CGSO$CHAR_ARB_DO | – | 40 | – | false | false | – | – | – | CG$PAGE_1 | – | ·/·/true | – | – | اسم الميناء |
| 10 | TRNF_LETR_NBR | – | CGSO$CHAR_ARB | Number | 7 | TRNF_LETR_NBR | – | true | – | – | – | CG$PAGE_1 | – | – | رقم خطاب | – | رقم خطاب التحويل |
| 11 | LETR_SUB_NBR | – | CGSO$NUMBER | – | 4 | LETR_SUB_NBR | – | – | – | – | – | CG$PAGE_1 | – | – | / | – | تقسيم رقم الخطاب |
| 12 | TRNF_LETR_DT | – | CGSO$HDATE_ARB | – | – | TRNF_LETR_DT | – | true | – | – | – | CG$PAGE_1 | – | – | تاريخ خطاب | – | تاريخ الخطاب |
| 13 | VYG_ARVL_DT | – | CGSO$HDATE_ARB | – | – | VYG_ARVL_DT | – | true | – | – | – | CG$PAGE_1 | – | – | تاريخ الوصول | – | تاريخ الوصول |
| 14 | VYG_UNLD_DT | – | CGSO$HDATE_ARB | – | – | VYG_UNLD_DT | – | true | – | – | – | CG$PAGE_1 | – | – | انتهاء التفريغ | – | تاريخ انتهاء التفريغ |
| 15 | TOT_VYG_MFSTS | – | CGSO$NUM_CD_DO | Number | – | – | false | – | – | 0 | – | CG$PAGE_1 | – | – | عدد مانفيستات | – | Enter value for عدد مانفيستات |
| 16 | TOT_BLS | – | CGSO$NUM_CD_DO | Number | – | – | false | – | – | 0 | – | CG$PAGE_1 | – | – | عدد البوالص | – | Enter value for عدد البوالص |
| 17 | TOT_CNTNRS | – | CGSO$NUM_CD_DO | Number | – | – | false | – | – | 0 | – | CG$PAGE_1 | – | – | عدد الحاويات | – | Enter value for عدد الحاويات |
| 18 | TOT_CHASIH | – | CGSO$NUM_CD_DO | Number | – | – | false | – | – | 0 | – | CG$PAGE_1 | – | – | عدد المركبات | – | Enter value for عدد المركبات |
| 19 | VYG_RMRKS | – | CGSO$CHAR | – | 200 | VYG_RMRKS | – | – | – | – | – | CG$PAGE_1 | – | – | ملاحظـــــــــات | – | ملاحظات الرحلة |
| 20 | VYG_STA_CD | List Item | CGSO$CHAR_ARB_DO | Number | 3 | VYG_STA_CD | – | true | – | 1 | – | CG$PAGE_1 | – | true/true/true | حالة الرحلة | – | 1=مرحلة تعبئة البيانات; 2=لدى قسم المانفيست للمراجعة; 3=مرفوض و معاد للمتعهد لتصحيح البيانات; 4=مقبولة و منتهية; 5=تصحيح بيانات سبق قبولها بالمانفيست; 6=منقولة الى جمرك التسليم; 7=معاده لاضافة بوالص بعد النقل لجمرك التسليم; 22=لدى مانفيست جمرك التسليم للمراجعه; 23=لدى المتعهد بجمرك التسليم للتصحيح; 24=مقبولة بجمرك التسليم; 25=تصحيح البيانات بجمرك التسليم |
| 21 | EDI_ACCOUNT_ID | – | CGSO$CHAR | – | 4 | EDI_ACCOUNT_ID | – | – | – | – | – | – | false | false/false/false | Edi Account Id | – | – |
| 22 | EDI_DOC_REF_NBR | – | CGSO$CHAR | – | 14 | EDI_DOC_REF_NBR | – | – | – | – | – | – | false | false/false/false | Edi Doc Ref Nbr | – | – |
| 23 | EDI_STA_CD | – | CGSO$NUMBER | – | 3 | EDI_STA_CD | – | – | CGDV$SHPMTS_TRNFR_LETRS_EDI_ST | – | – | – | false | false/false/false | Edi Sta Cd | – | - list of values available |
| 24 | EDI_STA_CD2 | – | CGSO$LOV_BUT | – | – | – | – | – | – | – | – | – | – | – | – | – | – |

### 4.6 Block `SHPMTS_TRNFR_MFSTS` (26 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | VYG_MFST_NBR | – | CGSO$NUMBER_MD | – | 11 | VYG_MFST_NBR | – | – | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | ·/false/· | مانفيست النقل | – | رقم مانفيست النقل |
| 2 | VYG_MFST_LOV_BUT | – | CGSO$LOV_BUT | – | 2 | – | false | – | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | – | – | – | – |
| 3 | VYG_MFST_DT | – | CGSO$HDATE_ARB | – | – | VYG_MFST_DT | – | true | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | ·/false/· | تاريخه | – | تاريخ مانفيست النقل |
| 4 | L_SDP2_PORT_NAME | – | CGSO$CHAR_MD | – | 40 | – | false | false | – | – | – | – | false | false/false/false | – | – | اسم الميناء |
| 5 | VSSL_MFST_NBR | – | CGSO$NUMBER | – | 7 | VSSL_MFST_NBR | – | – | CGFK$SHPMTS_TRNFR_MFSTS_VSSL_M | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | – | مانفيست الباخرة | – | رقم مانفيست الباخرة - list of values available |
| 6 | VSSL_MFST_LOV_BUT | – | CGSO$LOV_BUT | – | 2 | – | false | – | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | – | – | – | – |
| 7 | VSSL_MFST_DT | – | CGSO$HDATE_ARB_DO | – | – | VSSL_MFST_DT | – | – | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | – | تاريخه | – | تاريخ مانفيست الباخرة |
| 8 | SRCE_PORT_CD | – | CGSO$CHAR_ARB | Number | 4 | SRCE_PORT_CD | – | false | – | – | – | – | false | false/false/false | جمرك الباخرة | SHPMTS_TRNFR_LETRS.SRCE_PORT_CD | جمرك اصدار الرحلة |
| 9 | VM_SHIP_CD | – | CGSO$CHAR_ARB_DO | Number | 11 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | ·/·/true | الباخرة | – | رقم تسجيل الباخرة |
| 10 | VSSL_ARBC_NAME | – | CGSO$CHAR_ARB_DO | – | 100 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | ·/·/false | – | – | اسم الباخرة عربي |
| 11 | VM_SHPG_AGNT_NBR | – | CGSO$CHAR_ARB_DO | Number | 5 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | ·/·/true | الوكيل الملاحي | – | رقم وكيل الشحن |
| 12 | AGNT_ARBC_NAME | – | CGSO$CHAR_ARB_DO | – | 200 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | ·/·/true | – | – | اسم الوكيل عربي |
| 13 | VM_VYG_NBR | – | CGSO$CHAR_ARB_DO | – | 15 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | ·/·/true | رحلة الباخرة | – | رقم الرحلة |
| 14 | RVIW_VSSL | – | CGSO$BUTTON | – | 8 | – | false | – | – | – | – | – | false | false/false/false | مراجعة الباخرة | – | – |
| 15 | MOVE2AGNT | – | CGSO$BUTTON | – | 8 | – | false | – | – | – | – | – | false | false/false/false | تحويل للمتعهد | – | – |
| 16 | MOV2CSTMS | – | CGSO$BUTTON | – | 8 | – | false | – | – | – | – | – | false | false/false/false | تقديم للمراجعة | – | – |
| 17 | BACK2AGNT | – | CGSO$BUTTON | – | 8 | – | false | – | – | – | – | – | false | false/false/false | اعادة للمتعهد | – | – |
| 18 | ACPT_VYG | – | CGSO$BUTTON | – | 8 | – | false | – | – | – | – | – | false | false/false/false | اعتماد الرحلة | – | – |
| 19 | TRNFR2DEST | – | CGSO$BUTTON | – | 8 | – | false | – | – | – | – | – | false | false/false/false | اعتماد النقل | – | – |
| 20 | VM_MFST_STG_CD | – | CGSO$NUMBER_MD | – | 2 | – | false | false | – | – | – | – | false | false/false/false | مرحلة المانفيست | – | مرحلة المانفيست |
| 21 | VM_ARRVL_DT | – | CGSO$HDATE_ARB_DO | – | – | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | false/false/· | تاريخ وصولها | – | تاريخ الوصول للميناء |
| 22 | VM_UNLD_DT | – | CGSO$HDATE_ARB_DO | – | – | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | false/false/· | تاريخ انتهاء تفريغها | – | تاريخ انتهاء التفريغ |
| 23 | VSSL_MFST_TYPE | – | CGSO$COMBO | Number | 2 | VSSL_MFST_TYPE | – | – | – | 1 | – | – | false | false/false/false | نوع المانفيست | – | 1=مانفيست وارد; 2=مانفيست صادر بضائع; 3=مانفيست صادر بترول; 4=مسافنة وارد -مباشر; 5=مسافنة صادر-مباشر; 6=صادر ايداع; 7=وارد من  الايداع/اسواق حرة |
| 24 | VYG_NBR | – | CGSO$NUMBER | – | 11 | VYG_NBR | – | – | – | – | – | – | false | false/false/false | رقم الرحلة | SHPMTS_TRNFR_LETRS.VYG_NBR | رقم الرحلة |
| 25 | VYG_DT | – | CGSO$HDATE_ARB | Date | – | VYG_DT | – | – | – | – | – | – | false | false/false/false | تاريخ الرحلة | SHPMTS_TRNFR_LETRS.VYG_DT | تاريخ الرحلة |
| 26 | DEST_PORT_CD | – | CGSO$CHAR | – | 100 | DEST_PORT_CD | – | – | – | – | – | – | false | false/false/false | رمز جمرك الوصول | – | – |

### 4.7 Block `SHPMTS_TRNFR_ITEMS` (43 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | PRCSD_ITEM_SEQ | – | CGSO$CHAR_ARB | Number | 11 | PRCSD_ITEM_SEQ | – | – | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | ·/false/· | صنف مانفست نقل | – | مسلسل الصنف المنقول |
| 2 | TRNFR_ITEMS_LOV_BUT | – | CGSO$LOV_BUT | – | 2 | – | false | – | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | – | – | – | – |
| 3 | BL_SEQ | – | CGSO$NUMBER | – | 10 | BL_SEQ | – | – | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | ·/false/· | مسلسل بوليصة | – | مسلسل البوليصة |
| 4 | BL_SEQ_LOV_BUT | – | CGSO$LOV_BUT | – | 2 | – | false | true | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | – | – | – | – |
| 5 | BL_NBR | – | CGSO$CHAR_ARB_DO | – | 25 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | ·/·/true | الرقم الأصلي | – | الرقم الأصلي للبوليصة |
| 6 | SHPMT_TYPE_CD | List Item | CGSO$CHAR_ARB_DO | Number | 3 | – | false | false | – | 1 | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | ·/·/true | نوع الارسـالية | – | 1=حاوية كاملة (FCL); 2=حاوية مفلولة (LCL); 3=حاوية مجمعةعدة بوالص لمستفيد واحد (PCL); 4=سايب-بدون حاوية; 5=مشتركة -اكثر من بوليصة في اكثر من حاويه; 6=سيارات أو شاحنات أو مركبات; 7=جزء حاويات و جزء فرط; 8=حاويات فارغة; 9=صب /شعير /فول صويا /ذره/بترول; 10=ارسالية مواشي |
| 7 | VB_OWNER_NBR | – | CGSO$CHAR_ARB_DO | Number | 5 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | ·/·/false | مالك البوليصة | – | رقم المالك |
| 8 | OWNER_NAME | – | CGSO$CHAR_ARB_DO | – | 200 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | ·/·/true | – | – | اسم مالك البوليصة |
| 9 | VB_SHPG_AGNT_NBR | – | CGSO$CHAR_ARB_DO | Number | 5 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | ·/·/false | الوكيل | – | رقم وكيل الشحن |
| 10 | L_SHAG_AGNT_ARBC_NAME | – | CGSO$CHAR_ARB_DO | – | 200 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | ·/·/false | – | – | اسم الوكيل عربي |
| 11 | BL_CNTNRS_QTY | – | CGSO$CHAR_ARB_DO | Number | 5 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | ·/·/true | عدد الحاويات | – | عدد الحاويات للبوليصة |
| 12 | BL_TOT_ITEMS | – | CGSO$NUMBER_ARB_WT_DO | – | 5 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | ·/·/true | عدد الأصناف | – | اجمالي عدد الأصناف بالبوليصة |
| 13 | BL_TOT_KG_WGT | – | CGSO$CHAR_ARB_DO | Number | 22 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | ·/·/true | الوزن الاجمالي | – | الوزن الأجمالي للبوليصة |
| 14 | BL_ITEM_SEQ | – | CGSO$NUMBER | – | 5 | BL_ITEM_SEQ | – | – | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | ·/false/· | صنف البوليصة | – | المسلسل بالبوليصة |
| 15 | BL_ITEMS_LOV_BUT | – | CGSO$LOV_BUT | – | 2 | – | false | – | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | – | – | – | – |
| 16 | VBI_EDI_STA_CD | List Item | CGSO$CHAR_ARB_DO | – | 2 | – | false | false | – | 0 | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | ·/·/true | تبادل البيانات | – | 0=مستلم و مقبول الكترونيا; 1=مقبول الكترونيا; 2=تمت معالجته الكترونيا; 3=انتظار استكمال البيانات الكترونيا; 4=انتظار اجراء يدوي من الموظف; 5=مرفوض الكترونيا; 6=Error; 7=زيادة; 8=انتظار اشعار استلام التعديل; 9=تم الإرسال المبدئي إلكترونيا; 10=مؤكد الوصول للميناء الجاف; 11=وصلت جزئيا الجاف-جزء لم يصل; 12=لم يصل للجاف; 13=ايقاف رسالة ال EDI |
| 17 | VBI_CNTNR_SEQ | – | CGSO$CHAR_ARB_DO | Number | 5 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | ·/·/true | مسلسل الحاوية | – | مسلسل الحاوية |
| 18 | CNTNR_MRK | – | CGSO$CHAR_EN_DO | – | 25 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | ·/·/false | علامة الحاوية | – | العلامة المميزة |
| 19 | CNTNR_TYPE_CD | – | CGSO$CHAR_ARB_DO | Number | 3 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | ·/·/false | نوعها | – | رمز نوع الحاوية |
| 20 | L_CNTT_CNTNR_TYPE | – | CGSO$CHAR_ARB_DO | – | 40 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | ·/·/false | – | – | نوع الحاوية |
| 21 | VBI_GDS_TYPE_CD | – | CGSO$NUMBER_MD | – | 3 | – | false | false | – | – | – | – | false | false/false/false | رمز نوع البضاعة | – | رمز نوع البضاعة |
| 22 | VB_DLVRY_PORT_CD | – | CGSO$NUMBER_MD | – | 4 | – | false | false | – | – | – | – | false | false/false/false | جمرك التسليم النهائي | – | جمرك التسليم النهائي |
| 23 | ITEM_GDS_DESC | – | CGSO$CHAR_ARB_DO | – | 200 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | ·/·/true | وصف الصنف | – | وصف الصنف |
| 24 | VBI_ACTL_QTY | – | CGSO$CHAR_ARB_DO | Number | 18 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | ·/·/true | الكمية | – | وزن الصنف الوارد فعليا |
| 25 | VBI_ACTL_WGT | – | CGSO$CHAR_ARB_DO | Number | 18 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | ·/·/true | الوزن | – | وزن الصنف الفعلي |
| 26 | ITEM_MARK | – | CGSO$CHAR_ARB_DO | – | 22 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | ·/·/true | علامة الصنف | – | العلامة المميزة/الشاسيه |
| 27 | TRNSPRT_CAR_MRK | – | CGSO$CHAR | – | 20 | TRNSPRT_CAR_MRK | – | – | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | ·/false/· | رقم وسـيلة النقل | – | الرقم المميز لوسيلة النقل |
| 28 | UB_VYG_NBR | – | CGSO$CHAR_ARB_DO | Number | – | – | false | – | – | – | – | – | false | – | مرتبطه بالرحلة | – | – |
| 29 | UB_VYG_DT | – | CGSO$CHAR_ARB_DO | Datetime | 16 | – | false | – | – | – | DD-MM-RRRR HH24:MI | – | false | – | بتاريخ | – | – |
| 30 | UB_VYG_MFST_NBR | – | CGSO$CHAR_ARB_DO | Datetime | 16 | – | false | – | – | – | DD-MM-RRRR HH24:MI | – | false | – | مانفيست | – | – |
| 31 | UB_VYG_MFST_DT | – | CGSO$CHAR_ARB_DO | Datetime | 16 | – | false | – | – | – | DD-MM-RRRR HH24:MI | – | false | – | تاريخه | – | – |
| 32 | TRNFR_QTY | – | CGSO$NUMBER | – | 18 | TRNFR_QTY | – | – | – | – | – | – | false | false/false/false | الكمية المنقولة | – | الكمية المنقولة |
| 33 | TRNFR_WT | – | CGSO$NUMBER | – | 18 | TRNFR_WT | – | – | – | – | – | – | false | false/false/false | الوزن المنقول | – | الوزن المنقول |
| 34 | VYG_MFST_NBR | – | CGSO$NUMBER | – | 11 | VYG_MFST_NBR | – | – | – | – | – | – | false | false/false/false | رقم مانفيست النقل | SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR | رقم مانفيست النقل |
| 35 | VYG_MFST_DT | – | CGSO$HDATE_ARB | – | – | VYG_MFST_DT | – | – | – | – | – | – | false | false/false/false | تاريخ مانفيست النقل | SHPMTS_TRNFR_MFSTS.VYG_MFST_DT | تاريخ مانفيست النقل |
| 36 | VSSL_MFST_NBR | – | CGSO$NUMBER | – | 7 | VSSL_MFST_NBR | – | – | – | – | – | – | false | false/false/false | رقم مانفيست الباخرة | – | رقم مانفيست الباخرة |
| 37 | VSSL_MFST_DT | – | CGSO$HDATE_ARB | – | – | VSSL_MFST_DT | – | – | – | – | – | – | false | false/false/false | تاريخ مانفيست الباخرة | – | تاريخ مانفيست الباخرة |
| 38 | MFST_TYPE | – | CGSO$NUMBER | – | 2 | MFST_TYPE | – | – | CGDV$SHPMTS_TRNFR_ITEMS_MFST_T | 1 | – | – | false | false/false/false | Mfst Type | – | - list of values available |
| 39 | MFST_TYPE2 | – | CGSO$LOV_BUT | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 40 | VYG_NBR | – | CGSO$NUMBER | – | 11 | VYG_NBR | – | – | – | – | – | – | false | false/false/false | Vyg Nbr | – | – |
| 41 | VYG_DT | – | CGSO$HDATE_ARB | – | – | VYG_DT | – | – | – | – | – | – | false | false/false/false | Vyg Dt | – | – |
| 42 | DEST_PORT_CD | – | CGSO$CHAR | – | 100 | DEST_PORT_CD | – | – | – | – | – | – | false | false/false/false | رمز جمرك الوصول | – | – |
| 43 | SRCE_PORT_CD | – | CGSO$NUMBER_MD | – | 4 | SRCE_PORT_CD | – | false | – | – | – | – | false | false/false/false | رمز الجمرك المانفيست | SHPMTS_TRNFR_MFSTS.SRCE_PORT_CD | رمز الجمرك المانفيست |

### 4.8 Block `DUMMY` (2 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | VAR_CNTNR_MRK | – | CGSO$CHAR_CNTNR_MRK | – | – | – | false | – | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_3 | – | ·/·/false | علامة الحاوية | – | Enter value for علامة الحاوية |
| 2 | LOV_BUT | – | CGSO$LOV_BUT | – | 2 | – | false | – | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_3 | – | – | – | – | – |

### 4.9 Block `SHPMTS_TRNFR_ITEMS_CNTNR` (24 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | L_VBI_CNTNR_SEQ | – | CGSO$NUMBER_MR_MD | – | 5 | – | false | false | CGFK$SHPMTS_TRNFR_ITEMS_CNTNR_ | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_3 | – | false/false/· | م. | – | مسلسل الحاوية - list of values available |
| 2 | L_VCNTS_CNTNR_MRK | – | CGSO$CHAR_EN | – | 25 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_3 | – | false/false/false | رقم الحاوية | – | العلامة المميزة |
| 3 | L_CNTT_CNTNR_TYPE | – | CGSO$CHAR_MR_DO | – | 40 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_3 | – | ·/·/false | نوعها | – | نوع الحاوية |
| 4 | L_VB_BL_NBR | – | CGSO$CHAR_MR_DO | – | 25 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_3 | – | ·/·/false | الرقم الأصلي للبوليصة | – | الرقم الأصلي للبوليصة |
| 5 | L_SHAG_AGNT_ARBC_NAME | – | CGSO$CHAR_MR_DO | – | 200 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_3 | – | ·/·/false | وكيل الشحن | – | اسم الوكيل عربي |
| 6 | L_VBI_ITEM_MARK | – | CGSO$CHAR_EN | – | 22 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_3 | – | false/false/· | الشاسيه | – | العلامة المميزة/الشاسيه |
| 7 | SRCE_PORT_CD | – | CGSO$NUMBER_MR_MD | – | 4 | SRCE_PORT_CD | – | false | – | – | – | – | false | false/false/false | رمز الجمرك المانفيست | SHPMTS_TRNFR_MFSTS.SRCE_PORT_CD | رمز الجمرك المانفيست |
| 8 | MFST_TYPE | – | CGSO$NUMBER_MR_MD | – | 2 | MFST_TYPE | – | false | CGDV$SHPMTS_TRNFR_ITEMS_CNTNR_ | 1 | – | – | false | false/false/false | نوع المانفيست | – | - list of values available |
| 9 | MFST_TYPE2 | – | CGSO$LOV_BUT_MR | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 10 | VYG_NBR | – | CGSO$NUMBER_MR_MD | – | 11 | VYG_NBR | – | false | – | – | – | – | false | false/false/false | رقم الرحلة | – | – |
| 11 | VYG_DT | – | CGSO$DATE_MR_MD | – | – | VYG_DT | – | false | – | – | – | – | false | false/false/false | تاريخ الرحلة | – | – |
| 12 | VYG_MFST_NBR | – | CGSO$NUMBER_MR_MD | – | 11 | VYG_MFST_NBR | – | false | – | – | – | – | false | false/false/false | رقم مانفيست النقل | SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR | رقم مانفيست النقل |
| 13 | VYG_MFST_DT | – | CGSO$DATE_MR_MD | – | – | VYG_MFST_DT | – | false | – | – | – | – | false | false/false/false | تاريخ مانفيست النقل | SHPMTS_TRNFR_MFSTS.VYG_MFST_DT | تاريخ مانفيست النقل |
| 14 | PRCSD_ITEM_SEQ | – | CGSO$NUMBER_MR_MD | – | 11 | PRCSD_ITEM_SEQ | – | false | – | – | – | – | false | false/false/false | مسلسل الصنف المنقول | – | مسلسل الصنف المنقول |
| 15 | VSSL_MFST_NBR | – | CGSO$NUMBER_MR_MD | – | 7 | VSSL_MFST_NBR | – | false | – | – | – | – | false | false/false/false | رقم مانفيست الباخرة | – | رقم مانفيست الباخرة |
| 16 | VSSL_MFST_DT | – | CGSO$DATE_MR_MD | – | – | VSSL_MFST_DT | – | false | – | – | – | – | false | false/false/false | تاريخ مانفيست الباخرة | – | تاريخ مانفيست الباخرة |
| 17 | BL_SEQ | – | CGSO$NUMBER_MR_MD | – | 10 | BL_SEQ | – | false | – | – | – | – | false | false/false/false | مسلسل البوليصة | – | مسلسل البوليصة |
| 18 | BL_ITEM_SEQ | – | CGSO$NUMBER_MR_MD | – | 5 | BL_ITEM_SEQ | – | false | – | – | – | – | false | false/false/false | المسلسل بالبوليصة | – | المسلسل بالبوليصة |
| 19 | L_VBI_ITEM_STA_CD | – | CGSO$NUMBER_MR_MD | – | 2 | – | false | false | – | 1 | – | – | false | false/false/false | حالة الصنف | – | حالة الصنف |
| 20 | L_VCNTS_CNTNR_TYPE_CD | – | CGSO$NUMBER_MR_MD | – | 3 | – | false | false | – | – | – | – | false | false/false/false | رمز نوع الحاوية | – | رمز نوع الحاوية |
| 21 | L_VCNTS_SHPG_AGNT_NBR | – | CGSO$NUMBER_MR_MD | – | 5 | – | false | false | – | – | – | – | false | false/false/false | رقم وكيل الشحن | – | رقم وكيل الشحن |
| 22 | L_VB_DLVRY_PORT_CD | – | CGSO$NUMBER_MR_MD | – | 4 | – | false | false | – | – | – | – | false | false/false/false | جمرك التسليم النهائي | – | جمرك التسليم النهائي |
| 23 | L_VB_BL_STA_CD | – | CGSO$NUMBER_MR_MD | – | 3 | – | false | false | – | – | – | – | false | false/false/false | حالة البوليصة | – | حالة البوليصة |
| 24 | L_VB_SHPMT_TYPE_CD | – | CGSO$NUMBER_MR_MD | – | 3 | – | false | false | – | 1 | – | – | false | false/false/false | تصنيف الشحنة | – | – |

### 4.10 Block `TRNFR_MTHDS` (11 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | VYG_NBR | – | CGSO$NUMBER_MD | – | 11 | VYG_NBR | – | false | – | – | – | – | false | false/false/false | Vyg Nbr | SHPMTS_TRNFR_LETRS.VYG_NBR | مسلسل وسيلة النقل |
| 2 | VYG_DT | – | CGSO$DATE_MD | – | – | VYG_DT | – | false | – | – | – | – | false | false/false/false | تاريخ الرحلة | SHPMTS_TRNFR_LETRS.VYG_DT | تاريخ الرحلة |
| 3 | SRCE_PORT_CD | – | CGSO$NUMBER_MD | – | 4 | SRCE_PORT_CD | – | false | – | – | – | – | false | false/false/false | رمز المنفذ | SHPMTS_TRNFR_LETRS.SRCE_PORT_CD | رمز الميناء |
| 4 | MTHD_SEQ | – | CGSO$CHAR_ARB | Number | 3 | MTHD_SEQ | – | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_4 | – | false/false/· | مسلسل | – | مسلسل وسيلة النقل |
| 5 | TRPRT_TYPE_CD | – | CGSO$POP_MD | Number | 2 | TRPRT_TYPE_CD | – | – | – | 1 | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_4 | – | – | نوع الوسيلة | – | 1=القطار; 2=شاحنة; 3=طائرة |
| 6 | MTHD_MRK_NBR | – | CGSO$CHAR_ARB | – | 25 | MTHD_MRK_NBR | – | – | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_4 | – | – | الرقم  المميز | – | الرقم  المميز لوسيلة النقل |
| 7 | LETR_NBR | – | CGSO$NUMBER | – | 9 | LETR_NBR | – | – | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_4 | – | – | رقم الخطاب | – | رقم الخطاب |
| 8 | LETR_DATE | – | CGSO$HDATE_ARB | – | – | LETR_DATE | – | – | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_4 | – | – | تاريخ الخطاب | – | تاريخ الخطاب |
| 9 | DRIVER_NAME | – | CGSO$CHAR_ARB | – | 50 | DRIVER_NAME | – | – | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_4 | – | – | اسم السائق | – | اسم السائق |
| 10 | GUARD_NAME | – | CGSO$CHAR_ARB | – | 50 | GUARD_NAME | – | – | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_4 | – | – | اسم مندوب الأمن الجمركي | – | اسم مندوب الأمن الجمركي |
| 11 | REMARKS | – | CGSO$CHAR_ARB_MLINE | – | 200 | REMARKS | – | – | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_4 | – | – | ملاحظات | – | ملاحظات |

### 4.11 Block `CG$CTRL` (3 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | CG$PAGE_1_LIST | – | CGSO$DEFAULT_ITEM_CT | – | 2000 | – | – | – | – | – | – | – | false | – | – | – | – |
| 2 | CG$WINDOWCGSO$WINDOW_1_PAGE | – | CGSO$DEFAULT_ITEM_CT | – | – | – | – | – | – | – | – | – | false | – | – | – | – |
| 3 | CG$LAST_CANVAS | – | CGSO$DEFAULT_ITEM_CT | – | – | – | – | – | – | – | – | – | false | – | – | – | – |


## 5. Relations (master–detail)

**None.** The XML contains 0 `<Relation>` elements. Base-table block(s): `SHPMTS_TRNFR_LETRS`, `SHPMTS_TRNFR_MFSTS`, `SHPMTS_TRNFR_ITEMS`, `SHPMTS_TRNFR_ITEMS_CNTNR`, `TRNFR_MTHDS`; the other 6 are control blocks.

## 6. Triggers


### 6.0 Trigger index

| # | Level | Owner | Trigger | Lines (total / active) | Exec. hierarchy | Source | Program units called |
|---|---|---|---|---|---|---|---|
| 1 | Form | FORM | KEY-EDIT | 21 / 1 | default (Override) | XML | – |
| 2 | Form | FORM | KEY-DUPREC | 10 / 1 | default (Override) | XML | – |
| 3 | Form | FORM | PRE-FORM | 36 / 10 | default (Override) | XML | – |
| 4 | Form | FORM | WHEN-NEW-FORM-INSTANCE | 172 / 27 | default (Override) | XML | CG$WHEN_NEW_FORM_INSTANCE |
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
| 35 | Form | FORM | POST-FORM | 4 / 4 | default (Override) | XML | – |
| 36 | Item | TITLE.CGSO$CHAR_ARB_ED | KEY-LISTVAL | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 37 | Item | TITLE.CGSO$CHAR_ARB_DO_ENB_Y | KEY-LISTVAL | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 38 | Item | TITLE.CGSO$CHAR_ARB_MLINE | KEY-LISTVAL | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 39 | Item | TITLE.CGSO$CHAR_ARB | KEY-LISTVAL | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 40 | Item | TITLE.CGSO$CHAR_ARB_DO | KEY-LISTVAL | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 41 | Item | TITLE.SYSTEM_DATE | WHEN-VALIDATE-ITEM | 13 / 12 | default (Override) | XML | – |
| 42 | Item | EDI_MSG.EDI_MSG_LOVE_BUT | WHEN-BUTTON-PRESSED | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 43 | Item | LSIDE.FN1 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 44 | Item | LSIDE.FN1 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 45 | Item | LSIDE.FN1 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 46 | Item | LSIDE.FN50 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 47 | Item | LSIDE.FN50 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 48 | Item | LSIDE.FN50 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 49 | Item | LSIDE.FN2 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 50 | Item | LSIDE.FN2 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 51 | Item | LSIDE.FN2 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 52 | Item | LSIDE.FN49 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 53 | Item | LSIDE.FN49 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 54 | Item | LSIDE.FN49 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 55 | Item | LSIDE.FN3 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 56 | Item | LSIDE.FN3 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 57 | Item | LSIDE.FN3 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 58 | Item | LSIDE.FN48 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 59 | Item | LSIDE.FN48 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 60 | Item | LSIDE.FN48 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 61 | Item | LSIDE.FN4 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 62 | Item | LSIDE.FN4 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 63 | Item | LSIDE.FN4 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 64 | Item | LSIDE.FN47 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 65 | Item | LSIDE.FN47 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 66 | Item | LSIDE.FN47 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 67 | Item | LSIDE.FN5 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 68 | Item | LSIDE.FN5 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 69 | Item | LSIDE.FN5 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 70 | Item | LSIDE.FN46 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 71 | Item | LSIDE.FN46 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 72 | Item | LSIDE.FN46 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 73 | Item | LSIDE.FN6 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 74 | Item | LSIDE.FN6 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 75 | Item | LSIDE.FN6 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 76 | Item | LSIDE.FN45 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 77 | Item | LSIDE.FN45 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 78 | Item | LSIDE.FN45 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 79 | Item | LSIDE.FN7 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 80 | Item | LSIDE.FN7 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 81 | Item | LSIDE.FN7 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 82 | Item | LSIDE.FN44 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 83 | Item | LSIDE.FN44 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 84 | Item | LSIDE.FN44 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 85 | Item | LSIDE.FN8 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 86 | Item | LSIDE.FN8 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 87 | Item | LSIDE.FN8 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 88 | Item | LSIDE.FN43 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 89 | Item | LSIDE.FN43 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 90 | Item | LSIDE.FN43 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 91 | Item | LSIDE.FN9 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 92 | Item | LSIDE.FN9 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 93 | Item | LSIDE.FN9 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 94 | Item | LSIDE.FN42 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 95 | Item | LSIDE.FN42 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 96 | Item | LSIDE.FN42 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 97 | Item | LSIDE.FN10 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 98 | Item | LSIDE.FN10 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 99 | Item | LSIDE.FN10 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 100 | Item | LSIDE.FN41 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 101 | Item | LSIDE.FN41 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 102 | Item | LSIDE.FN41 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 103 | Item | LSIDE.FN11 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 104 | Item | LSIDE.FN11 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 105 | Item | LSIDE.FN11 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 106 | Item | LSIDE.FN40 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 107 | Item | LSIDE.FN40 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 108 | Item | LSIDE.FN40 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 109 | Item | LSIDE.FN12 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 110 | Item | LSIDE.FN12 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 111 | Item | LSIDE.FN12 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 112 | Item | LSIDE.FN39 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 113 | Item | LSIDE.FN39 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 114 | Item | LSIDE.FN39 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 115 | Item | LSIDE.FN13 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 116 | Item | LSIDE.FN13 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 117 | Item | LSIDE.FN13 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 118 | Item | LSIDE.FN38 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 119 | Item | LSIDE.FN38 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 120 | Item | LSIDE.FN38 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 121 | Item | LSIDE.FN14 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 122 | Item | LSIDE.FN14 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 123 | Item | LSIDE.FN14 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 124 | Item | LSIDE.FN37 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 125 | Item | LSIDE.FN37 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 126 | Item | LSIDE.FN37 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 127 | Item | LSIDE.FN15 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 128 | Item | LSIDE.FN15 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 129 | Item | LSIDE.FN15 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 130 | Item | LSIDE.FN36 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 131 | Item | LSIDE.FN36 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 132 | Item | LSIDE.FN36 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 133 | Item | LSIDE.FN16 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 134 | Item | LSIDE.FN16 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 135 | Item | LSIDE.FN16 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 136 | Item | LSIDE.FN17 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 137 | Item | LSIDE.FN17 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 138 | Item | LSIDE.FN17 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 139 | Item | LSIDE.FN34 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 140 | Item | LSIDE.FN34 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 141 | Item | LSIDE.FN34 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 142 | Item | LSIDE.FN35 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 143 | Item | LSIDE.FN35 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 144 | Item | LSIDE.FN35 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 145 | Item | LSIDE.FN18 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 146 | Item | LSIDE.FN18 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 147 | Item | LSIDE.FN18 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 148 | Item | LSIDE.FN33 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 149 | Item | LSIDE.FN33 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 150 | Item | LSIDE.FN33 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 151 | Item | LSIDE.FN19 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 152 | Item | LSIDE.FN19 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 153 | Item | LSIDE.FN19 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 154 | Item | LSIDE.FN32 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 155 | Item | LSIDE.FN32 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 156 | Item | LSIDE.FN32 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 157 | Item | LSIDE.FN20 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 158 | Item | LSIDE.FN20 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 159 | Item | LSIDE.FN20 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 160 | Item | LSIDE.FN31 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 161 | Item | LSIDE.FN31 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 162 | Item | LSIDE.FN31 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 163 | Item | LSIDE.FN21 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 164 | Item | LSIDE.FN21 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 165 | Item | LSIDE.FN21 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 166 | Item | LSIDE.FN30 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 167 | Item | LSIDE.FN30 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 168 | Item | LSIDE.FN30 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 169 | Item | LSIDE.FN22 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 170 | Item | LSIDE.FN22 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 171 | Item | LSIDE.FN22 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 172 | Item | LSIDE.FN29 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 173 | Item | LSIDE.FN29 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 174 | Item | LSIDE.FN29 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 175 | Item | LSIDE.FN23 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 176 | Item | LSIDE.FN23 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 177 | Item | LSIDE.FN23 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 178 | Item | LSIDE.FN28 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 179 | Item | LSIDE.FN28 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 180 | Item | LSIDE.FN28 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 181 | Item | LSIDE.FN24 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 182 | Item | LSIDE.FN24 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 183 | Item | LSIDE.FN24 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 184 | Item | LSIDE.FN27 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 185 | Item | LSIDE.FN27 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 186 | Item | LSIDE.FN27 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 187 | Item | LSIDE.FN25 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 188 | Item | LSIDE.FN25 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 189 | Item | LSIDE.FN25 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 190 | Item | LSIDE.FN26 | WHEN-MOUSE-ENTER | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 191 | Item | LSIDE.FN26 | WHEN-MOUSE-LEAVE | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 192 | Item | LSIDE.FN26 | WHEN-MOUSE-CLICK | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 193 | Block | TOOLBAR | KEY-DOWN | 3 / 3 | default (Override) | XML | – |
| 194 | Block | TOOLBAR | KEY-UP | 3 / 3 | default (Override) | XML | – |
| 195 | Block | TOOLBAR | KEY-NEXT-ITEM | 10 / 10 | default (Override) | XML | EXECUTE_FUNCTION |
| 196 | Item | TOOLBAR.SAVE | WHEN-BUTTON-PRESSED | 15 / 12 | default (Override) | XML | – |
| 197 | Item | TOOLBAR.CLEAR_ALL | WHEN-BUTTON-PRESSED | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 198 | Item | TOOLBAR.EXIT | WHEN-BUTTON-PRESSED | 19 / 15 | default (Override) | XML | – |
| 199 | Item | TOOLBAR.EXIT1 | WHEN-BUTTON-PRESSED | 42 / 38 | default (Override) | XML | – |
| 200 | Item | TOOLBAR.ENTER | WHEN-BUTTON-PRESSED | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 201 | Item | TOOLBAR.EXECUTE | WHEN-BUTTON-PRESSED | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 202 | Item | TOOLBAR.REMOVE | WHEN-BUTTON-PRESSED | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 203 | Item | TOOLBAR.LIST_VALUE | WHEN-BUTTON-PRESSED | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 204 | Item | TOOLBAR.HELP | WHEN-BUTTON-PRESSED | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 205 | Item | TOOLBAR.LAST_REC | WHEN-BUTTON-PRESSED | 1 / 1 | default (Override) | XML | – |
| 206 | Item | TOOLBAR.RE_ENTER_QUERY | WHEN-BUTTON-PRESSED | 6 / 6 | default (Override) | XML | – |
| 207 | Item | TOOLBAR.FIRST_REC | WHEN-BUTTON-PRESSED | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 208 | Item | TOOLBAR.PAGE_UP | WHEN-BUTTON-PRESSED | 0 / 0 | default (Override) | MISSING SOURCE (OLB parent) | – |
| 209 | Item | TOOLBAR.PAGE_DOWN | WHEN-BUTTON-PRESSED | 1 / 1 | default (Override) | XML | – |
| 210 | Item | TOOLBAR.FUN_BUT | WHEN-MOUSE-UP | 15 / 12 | default (Override) | XML | – |
| 211 | Item | TOOLBAR.FUN_BUT | WHEN-MOUSE-DOWN | 13 / 10 | default (Override) | XML | ADJ_FUNS |
| 212 | Block | SHPMTS_TRNFR_LETRS | ON-ERROR | 92 / 70 | default (Override) | XML | CGTE$CHECK_CONSTRAINT_VIO |
| 213 | Block | SHPMTS_TRNFR_LETRS | POST-QUERY | 43 / 38 | default (Override) | XML | CG$SPSS2210_GLOBALS, CGFK$QRY_SHPMTS_TRNFR_LETRS2, CGFK$QRY_SHPMTS_TRNFR_LETRS_TV, DISP_DEST_PORT_NM, DSP_TOTALS |
| 214 | Block | SHPMTS_TRNFR_LETRS | PRE-QUERY | 91 / 77 | default (Override) | XML | CG$SPSS2210_GLOBALS |
| 215 | Block | SHPMTS_TRNFR_LETRS | KEY-HELP | 46 / 44 | default (Override) | XML | – |
| 216 | Block | SHPMTS_TRNFR_LETRS | KEY-DELREC | 3 / 3 | default (Override) | XML | – |
| 217 | Block | SHPMTS_TRNFR_LETRS | POST-UPDATE | 3 / 3 | default (Override) | XML | – |
| 218 | Block | SHPMTS_TRNFR_LETRS | PRE-DELETE | 10 / 10 | default (Override) | XML | – |
| 219 | Block | SHPMTS_TRNFR_LETRS | PRE-INSERT | 58 / 46 | default (Override) | XML | – |
| 220 | Block | SHPMTS_TRNFR_LETRS | PRE-UPDATE | 15 / 15 | default (Override) | XML | – |
| 221 | Block | SHPMTS_TRNFR_LETRS | WHEN-NEW-BLOCK-INSTANCE | 10 / 10 | default (Override) | XML | ADJ_FUNS |
| 222 | Block | SHPMTS_TRNFR_LETRS | WHEN-NEW-RECORD-INSTANCE | 32 / 27 | default (Override) | XML | ADJ_FUNS, CHK_USR_STAT, FILL_PORT_FLDS |
| 223 | Item | SHPMTS_TRNFR_LETRS.SRCE_PORT_CD | KEY-LISTVAL | 42 / 39 | default (Override) | XML | DISP_SD_PORTS_LOV |
| 224 | Item | SHPMTS_TRNFR_LETRS.SRCE_PORT_CD | WHEN-VALIDATE-ITEM | 31 / 27 | default (Override) | XML | CGFK$CHK_SHPMTS_TRNFR_LETRS2 |
| 225 | Item | SHPMTS_TRNFR_LETRS.SRCE_PORT_CD2 | WHEN-BUTTON-PRESSED | 6 / 4 | default (Override) | XML | – |
| 226 | Item | SHPMTS_TRNFR_LETRS.VYG_PORT_NAME | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 227 | Item | SHPMTS_TRNFR_LETRS.VYG_NBR | KEY-LISTVAL | 45 / 42 | default (Override) | XML | CALL_TRNFR_VYGS_LOV |
| 228 | Item | SHPMTS_TRNFR_LETRS.VYG_NBR | WHEN-VALIDATE-ITEM | 63 / 51 | default (Override) | XML | CALL_TRNFR_VYGS_LOV |
| 229 | Item | SHPMTS_TRNFR_LETRS.VYGS_LOV_BUT | WHEN-BUTTON-PRESSED | 7 / 5 | default (Override) | XML | – |
| 230 | Item | SHPMTS_TRNFR_LETRS.VYG_DT | KEY-LISTVAL | 26 / 25 | default (Override) | XML | – |
| 231 | Item | SHPMTS_TRNFR_LETRS.VYG_DT | KEY-F4 | 26 / 25 | default (Override) | XML | – |
| 232 | Item | SHPMTS_TRNFR_LETRS.VYG_DT | WHEN-VALIDATE-ITEM | 28 / 23 | default (Override) | XML | – |
| 233 | Item | SHPMTS_TRNFR_LETRS.VYG_DT | WHEN-NEW-ITEM-INSTANCE | 7 / 6 | default (Override) | XML | – |
| 234 | Item | SHPMTS_TRNFR_LETRS.DEST_PORT_CD | KEY-LISTVAL | 42 / 39 | default (Override) | XML | DISP_SD_PORTS_LOV |
| 235 | Item | SHPMTS_TRNFR_LETRS.DEST_PORT_CD | WHEN-VALIDATE-ITEM | 20 / 18 | default (Override) | XML | CGFK$CHK_SHPMTS_TRNFR_LETRS_TV, DISP_DEST_PORT_NM |
| 236 | Item | SHPMTS_TRNFR_LETRS.DEST_PORT_CD2 | WHEN-BUTTON-PRESSED | 6 / 4 | default (Override) | XML | – |
| 237 | Item | SHPMTS_TRNFR_LETRS.DEST_PORT_NAME | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 238 | Item | SHPMTS_TRNFR_LETRS.TRNF_LETR_NBR | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 239 | Item | SHPMTS_TRNFR_LETRS.LETR_SUB_NBR | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 240 | Item | SHPMTS_TRNFR_LETRS.TRNF_LETR_DT | KEY-LISTVAL | 26 / 25 | default (Override) | XML | – |
| 241 | Item | SHPMTS_TRNFR_LETRS.TRNF_LETR_DT | KEY-F4 | 26 / 25 | default (Override) | XML | – |
| 242 | Item | SHPMTS_TRNFR_LETRS.TRNF_LETR_DT | WHEN-VALIDATE-ITEM | 14 / 12 | default (Override) | XML | – |
| 243 | Item | SHPMTS_TRNFR_LETRS.VYG_ARVL_DT | KEY-LISTVAL | 26 / 25 | default (Override) | XML | – |
| 244 | Item | SHPMTS_TRNFR_LETRS.VYG_ARVL_DT | KEY-F4 | 26 / 25 | default (Override) | XML | – |
| 245 | Item | SHPMTS_TRNFR_LETRS.VYG_ARVL_DT | WHEN-VALIDATE-ITEM | 34 / 15 | default (Override) | XML | – |
| 246 | Item | SHPMTS_TRNFR_LETRS.VYG_UNLD_DT | KEY-LISTVAL | 26 / 25 | default (Override) | XML | – |
| 247 | Item | SHPMTS_TRNFR_LETRS.VYG_UNLD_DT | KEY-F4 | 26 / 25 | default (Override) | XML | – |
| 248 | Item | SHPMTS_TRNFR_LETRS.VYG_UNLD_DT | WHEN-VALIDATE-ITEM | 24 / 19 | default (Override) | XML | – |
| 249 | Item | SHPMTS_TRNFR_LETRS.TOT_VYG_MFSTS | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 250 | Item | SHPMTS_TRNFR_LETRS.TOT_BLS | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 251 | Item | SHPMTS_TRNFR_LETRS.TOT_CNTNRS | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 252 | Item | SHPMTS_TRNFR_LETRS.TOT_CHASIH | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 253 | Item | SHPMTS_TRNFR_LETRS.VYG_STA_CD | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 254 | Item | SHPMTS_TRNFR_LETRS.EDI_STA_CD | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 255 | Item | SHPMTS_TRNFR_LETRS.EDI_STA_CD2 | WHEN-BUTTON-PRESSED | 6 / 4 | default (Override) | XML | – |
| 256 | Block | SHPMTS_TRNFR_MFSTS | ON-ERROR | 115 / 92 | default (Override) | XML | CGTE$CHECK_CONSTRAINT_VIO |
| 257 | Block | SHPMTS_TRNFR_MFSTS | POST-QUERY | 48 / 43 | default (Override) | XML | CG$SPSS2210_GLOBALS, CGFK$QRY_SHPMTS_TRNFR_MFSTS_TV |
| 258 | Block | SHPMTS_TRNFR_MFSTS | PRE-QUERY | 114 / 100 | default (Override) | XML | CG$SPSS2210_GLOBALS |
| 259 | Block | SHPMTS_TRNFR_MFSTS | KEY-DELREC | 15 / 9 | default (Override) | XML | – |
| 260 | Block | SHPMTS_TRNFR_MFSTS | KEY-HELP | 74 / 72 | default (Override) | XML | – |
| 261 | Block | SHPMTS_TRNFR_MFSTS | PRE-DELETE | 13 / 13 | default (Override) | XML | – |
| 262 | Block | SHPMTS_TRNFR_MFSTS | PRE-INSERT | 32 / 31 | default (Override) | XML | – |
| 263 | Block | SHPMTS_TRNFR_MFSTS | PRE-UPDATE | 10 / 10 | default (Override) | XML | – |
| 264 | Block | SHPMTS_TRNFR_MFSTS | WHEN-CREATE-RECORD | 5 / 3 | default (Override) | XML | – |
| 265 | Block | SHPMTS_TRNFR_MFSTS | WHEN-NEW-BLOCK-INSTANCE | 4 / 4 | default (Override) | XML | ADJ_FUNS |
| 266 | Block | SHPMTS_TRNFR_MFSTS | WHEN-NEW-RECORD-INSTANCE | 14 / 10 | default (Override) | XML | CHK_VYG_MFST_DTLS_EXIST |
| 267 | Item | SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR | KEY-LISTVAL | 47 / 43 | default (Override) | XML | CALL_TRNFR_MFSTS_LOV |
| 268 | Item | SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR | WHEN-VALIDATE-ITEM | 68 / 56 | default (Override) | XML | CALL_TRNFR_MFSTS_LOV |
| 269 | Item | SHPMTS_TRNFR_MFSTS.VYG_MFST_LOV_BUT | WHEN-BUTTON-PRESSED | 18 / 13 | default (Override) | XML | CALL_TRNFR_MFSTS_LOV |
| 270 | Item | SHPMTS_TRNFR_MFSTS.VYG_MFST_DT | KEY-LISTVAL | 26 / 25 | default (Override) | XML | – |
| 271 | Item | SHPMTS_TRNFR_MFSTS.VYG_MFST_DT | KEY-F4 | 26 / 25 | default (Override) | XML | – |
| 272 | Item | SHPMTS_TRNFR_MFSTS.VYG_MFST_DT | WHEN-VALIDATE-ITEM | 14 / 12 | default (Override) | XML | – |
| 273 | Item | SHPMTS_TRNFR_MFSTS.VYG_MFST_DT | WHEN-NEW-ITEM-INSTANCE | 6 / 6 | default (Override) | XML | – |
| 274 | Item | SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR | KEY-LISTVAL | 44 / 42 | default (Override) | XML | CALL_VSSL_MFSTS_LOV, DISP_MFST_DATA |
| 275 | Item | SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR | WHEN-VALIDATE-ITEM | 80 / 66 | default (Override) | XML | CGFK$CHK_SHPMTS_TRNFR_MFSTS_TV, DISP_MFST_DATA |
| 276 | Item | SHPMTS_TRNFR_MFSTS.VSSL_MFST_LOV_BUT | WHEN-BUTTON-PRESSED | 7 / 5 | default (Override) | XML | – |
| 277 | Item | SHPMTS_TRNFR_MFSTS.VSSL_MFST_DT | WHEN-VALIDATE-ITEM | 14 / 12 | default (Override) | XML | – |
| 278 | Item | SHPMTS_TRNFR_MFSTS.SRCE_PORT_CD | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 279 | Item | SHPMTS_TRNFR_MFSTS.VM_SHIP_CD | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 280 | Item | SHPMTS_TRNFR_MFSTS.VSSL_ARBC_NAME | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 281 | Item | SHPMTS_TRNFR_MFSTS.VM_SHPG_AGNT_NBR | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 282 | Item | SHPMTS_TRNFR_MFSTS.AGNT_ARBC_NAME | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 283 | Item | SHPMTS_TRNFR_MFSTS.VM_VYG_NBR | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 284 | Item | SHPMTS_TRNFR_MFSTS.MOVE2AGNT | WHEN-BUTTON-PRESSED | 6 / 6 | default (Override) | XML | CHNG_VYG_STA |
| 285 | Item | SHPMTS_TRNFR_MFSTS.MOV2CSTMS | WHEN-BUTTON-PRESSED | 6 / 6 | default (Override) | XML | CHNG_VYG_STA |
| 286 | Item | SHPMTS_TRNFR_MFSTS.BACK2AGNT | WHEN-BUTTON-PRESSED | 6 / 6 | default (Override) | XML | CHNG_VYG_STA |
| 287 | Item | SHPMTS_TRNFR_MFSTS.ACPT_VYG | WHEN-BUTTON-PRESSED | 6 / 6 | default (Override) | XML | CHNG_VYG_STA |
| 288 | Item | SHPMTS_TRNFR_MFSTS.VM_MFST_STG_CD | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 289 | Item | SHPMTS_TRNFR_MFSTS.VM_ARRVL_DT | WHEN-VALIDATE-ITEM | 14 / 12 | default (Override) | XML | – |
| 290 | Item | SHPMTS_TRNFR_MFSTS.VM_UNLD_DT | WHEN-VALIDATE-ITEM | 14 / 12 | default (Override) | XML | – |
| 291 | Item | SHPMTS_TRNFR_MFSTS.VYG_NBR | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 292 | Item | SHPMTS_TRNFR_MFSTS.VYG_DT | KEY-LISTVAL | 26 / 25 | default (Override) | XML | – |
| 293 | Item | SHPMTS_TRNFR_MFSTS.VYG_DT | KEY-F4 | 26 / 25 | default (Override) | XML | – |
| 294 | Item | SHPMTS_TRNFR_MFSTS.VYG_DT | WHEN-VALIDATE-ITEM | 14 / 12 | default (Override) | XML | – |
| 295 | Block | SHPMTS_TRNFR_ITEMS | ON-ERROR | 105 / 82 | default (Override) | XML | CGTE$CHECK_CONSTRAINT_VIO |
| 296 | Block | SHPMTS_TRNFR_ITEMS | POST-QUERY | 58 / 53 | default (Override) | XML | CG$SPSS2210_GLOBALS, CGFK$QRY_SHPMTS_TRNFR_ITEMS_ST |
| 297 | Block | SHPMTS_TRNFR_ITEMS | PRE-QUERY | 91 / 82 | default (Override) | XML | CG$SPSS2210_GLOBALS |
| 298 | Block | SHPMTS_TRNFR_ITEMS | KEY-HELP | 102 / 100 | default (Override) | XML | – |
| 299 | Block | SHPMTS_TRNFR_ITEMS | ON-DELETE | 32 / 26 | default (Override) | XML | DETACH_BL_ITEMS |
| 300 | Block | SHPMTS_TRNFR_ITEMS | ON-INSERT | 11 / 9 | default (Override) | XML | ATTCH_BL_ITEMS |
| 301 | Block | SHPMTS_TRNFR_ITEMS | POST-DELETE | 9 / 5 | default (Override) | XML | – |
| 302 | Block | SHPMTS_TRNFR_ITEMS | POST-INSERT | 9 / 5 | default (Override) | XML | – |
| 303 | Block | SHPMTS_TRNFR_ITEMS | PRE-DELETE | 11 / 11 | default (Override) | XML | – |
| 304 | Block | SHPMTS_TRNFR_ITEMS | PRE-INSERT | 26 / 20 | default (Override) | XML | GET_NEXT_TI_SEQ |
| 305 | Block | SHPMTS_TRNFR_ITEMS | WHEN-CREATE-RECORD | 7 / 5 | default (Override) | XML | – |
| 306 | Block | SHPMTS_TRNFR_ITEMS | WHEN-NEW-BLOCK-INSTANCE | 7 / 4 | default (Override) | XML | ADJ_FUNS |
| 307 | Block | SHPMTS_TRNFR_ITEMS | WHEN-NEW-RECORD-INSTANCE | 12 / 11 | default (Override) | XML | – |
| 308 | Item | SHPMTS_TRNFR_ITEMS.PRCSD_ITEM_SEQ | KEY-LISTVAL | 45 / 41 | default (Override) | XML | CALL_TRNFR_ITEMS_LOV |
| 309 | Item | SHPMTS_TRNFR_ITEMS.PRCSD_ITEM_SEQ | WHEN-VALIDATE-ITEM | 26 / 15 | default (Override) | XML | – |
| 310 | Item | SHPMTS_TRNFR_ITEMS.TRNFR_ITEMS_LOV_BUT | WHEN-BUTTON-PRESSED | 15 / 11 | default (Override) | XML | CALL_TRNFR_ITEMS_LOV |
| 311 | Item | SHPMTS_TRNFR_ITEMS.BL_SEQ | KEY-LISTVAL | 40 / 37 | default (Override) | XML | CALL_MFST_BLS_LOV |
| 312 | Item | SHPMTS_TRNFR_ITEMS.BL_SEQ | WHEN-VALIDATE-ITEM | 48 / 46 | default (Override) | XML | CGFK$CHK_SHPMTS_TRNFR_ITEMS_ST, CHK_VALID_BL |
| 313 | Item | SHPMTS_TRNFR_ITEMS.BL_SEQ | WHEN-NEW-ITEM-INSTANCE | 11 / 8 | default (Override) | XML | – |
| 314 | Item | SHPMTS_TRNFR_ITEMS.BL_SEQ_LOV_BUT | WHEN-BUTTON-PRESSED | 8 / 6 | default (Override) | XML | CALL_MFST_BLS_LOV |
| 315 | Item | SHPMTS_TRNFR_ITEMS.BL_NBR | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 316 | Item | SHPMTS_TRNFR_ITEMS.SHPMT_TYPE_CD | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 317 | Item | SHPMTS_TRNFR_ITEMS.VB_OWNER_NBR | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 318 | Item | SHPMTS_TRNFR_ITEMS.OWNER_NAME | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 319 | Item | SHPMTS_TRNFR_ITEMS.VB_SHPG_AGNT_NBR | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 320 | Item | SHPMTS_TRNFR_ITEMS.L_SHAG_AGNT_ARBC_NAME | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 321 | Item | SHPMTS_TRNFR_ITEMS.BL_CNTNRS_QTY | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 322 | Item | SHPMTS_TRNFR_ITEMS.BL_TOT_ITEMS | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 323 | Item | SHPMTS_TRNFR_ITEMS.BL_TOT_KG_WGT | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 324 | Item | SHPMTS_TRNFR_ITEMS.BL_ITEM_SEQ | KEY-LISTVAL | 37 / 35 | default (Override) | XML | CALL_BL_ITEMS_LOV |
| 325 | Item | SHPMTS_TRNFR_ITEMS.BL_ITEM_SEQ | WHEN-VALIDATE-ITEM | 45 / 43 | default (Override) | XML | CGFK$CHK_SHPMTS_TRNFR_ITEMS_ST |
| 326 | Item | SHPMTS_TRNFR_ITEMS.BL_ITEMS_LOV_BUT | WHEN-BUTTON-PRESSED | 6 / 4 | default (Override) | XML | CALL_BL_ITEMS_LOV |
| 327 | Item | SHPMTS_TRNFR_ITEMS.VBI_EDI_STA_CD | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 328 | Item | SHPMTS_TRNFR_ITEMS.VBI_CNTNR_SEQ | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 329 | Item | SHPMTS_TRNFR_ITEMS.CNTNR_MRK | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 330 | Item | SHPMTS_TRNFR_ITEMS.CNTNR_TYPE_CD | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 331 | Item | SHPMTS_TRNFR_ITEMS.L_CNTT_CNTNR_TYPE | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 332 | Item | SHPMTS_TRNFR_ITEMS.VBI_GDS_TYPE_CD | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 333 | Item | SHPMTS_TRNFR_ITEMS.VB_DLVRY_PORT_CD | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 334 | Item | SHPMTS_TRNFR_ITEMS.ITEM_GDS_DESC | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 335 | Item | SHPMTS_TRNFR_ITEMS.VBI_ACTL_QTY | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 336 | Item | SHPMTS_TRNFR_ITEMS.VBI_ACTL_WGT | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 337 | Item | SHPMTS_TRNFR_ITEMS.ITEM_MARK | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 338 | Item | SHPMTS_TRNFR_ITEMS.UB_VYG_NBR | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 339 | Item | SHPMTS_TRNFR_ITEMS.UB_VYG_DT | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 340 | Item | SHPMTS_TRNFR_ITEMS.UB_VYG_MFST_NBR | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 341 | Item | SHPMTS_TRNFR_ITEMS.UB_VYG_MFST_DT | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 342 | Item | SHPMTS_TRNFR_ITEMS.TRNFR_QTY | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 343 | Item | SHPMTS_TRNFR_ITEMS.TRNFR_WT | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 344 | Item | SHPMTS_TRNFR_ITEMS.VYG_MFST_NBR | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 345 | Item | SHPMTS_TRNFR_ITEMS.VYG_MFST_DT | KEY-LISTVAL | 26 / 25 | default (Override) | XML | – |
| 346 | Item | SHPMTS_TRNFR_ITEMS.VYG_MFST_DT | KEY-F4 | 26 / 25 | default (Override) | XML | – |
| 347 | Item | SHPMTS_TRNFR_ITEMS.VYG_MFST_DT | WHEN-VALIDATE-ITEM | 14 / 12 | default (Override) | XML | – |
| 348 | Item | SHPMTS_TRNFR_ITEMS.VSSL_MFST_NBR | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 349 | Item | SHPMTS_TRNFR_ITEMS.VSSL_MFST_DT | KEY-LISTVAL | 26 / 25 | default (Override) | XML | – |
| 350 | Item | SHPMTS_TRNFR_ITEMS.VSSL_MFST_DT | KEY-F4 | 26 / 25 | default (Override) | XML | – |
| 351 | Item | SHPMTS_TRNFR_ITEMS.VSSL_MFST_DT | WHEN-VALIDATE-ITEM | 14 / 12 | default (Override) | XML | – |
| 352 | Item | SHPMTS_TRNFR_ITEMS.MFST_TYPE | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 353 | Item | SHPMTS_TRNFR_ITEMS.MFST_TYPE2 | WHEN-BUTTON-PRESSED | 6 / 4 | default (Override) | XML | – |
| 354 | Item | SHPMTS_TRNFR_ITEMS.VYG_NBR | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 355 | Item | SHPMTS_TRNFR_ITEMS.VYG_DT | KEY-LISTVAL | 26 / 25 | default (Override) | XML | – |
| 356 | Item | SHPMTS_TRNFR_ITEMS.VYG_DT | KEY-F4 | 26 / 25 | default (Override) | XML | – |
| 357 | Item | SHPMTS_TRNFR_ITEMS.VYG_DT | WHEN-VALIDATE-ITEM | 14 / 12 | default (Override) | XML | – |
| 358 | Item | SHPMTS_TRNFR_ITEMS.SRCE_PORT_CD | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 359 | Block | DUMMY | KEY-HELP | 18 / 16 | default (Override) | XML | – |
| 360 | Item | DUMMY.VAR_CNTNR_MRK | WHEN-VALIDATE-ITEM | 41 / 36 | default (Override) | XML | – |
| 361 | Item | DUMMY.VAR_CNTNR_MRK | KEY-LISTVAL | 78 / 69 | default (Override) | XML | ATTACH_BLS_AND_CNTNRS |
| 362 | Item | DUMMY.VAR_CNTNR_MRK | KEY-NEXT-ITEM | 49 / 48 | default (Override) | XML | ATTACH_SPECIFIC_BILL, DSP_TOTALS, GET_CNTNR_ATTACHED_VYG_MSG |
| 363 | Item | DUMMY.LOV_BUT | WHEN-BUTTON-PRESSED | 7 / 5 | default (Override) | XML | – |
| 364 | Block | SHPMTS_TRNFR_ITEMS_CNTNR | POST-QUERY | 47 / 42 | default (Override) | XML | CG$SPSS2210_GLOBALS, CGFK$QRY_SHPMTS_TRNFR_ITEMS_CN |
| 365 | Block | SHPMTS_TRNFR_ITEMS_CNTNR | PRE-QUERY | 70 / 61 | default (Override) | XML | CG$SPSS2210_GLOBALS |
| 366 | Block | SHPMTS_TRNFR_ITEMS_CNTNR | ON-ERROR | 67 / 46 | default (Override) | XML | CGTE$CHECK_CONSTRAINT_VIO |
| 367 | Block | SHPMTS_TRNFR_ITEMS_CNTNR | KEY-HELP | 88 / 86 | default (Override) | XML | – |
| 368 | Block | SHPMTS_TRNFR_ITEMS_CNTNR | KEY-DELREC | 50 / 50 | default (Override) | XML | DETACH_SPECIFIC_BL, DSP_TOTALS |
| 369 | Item | SHPMTS_TRNFR_ITEMS_CNTNR.L_VCNTS_CNTNR_MRK | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 370 | Item | SHPMTS_TRNFR_ITEMS_CNTNR.L_VBI_ITEM_MARK | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 371 | Item | SHPMTS_TRNFR_ITEMS_CNTNR.MFST_TYPE2 | WHEN-BUTTON-PRESSED | 6 / 4 | default (Override) | XML | – |
| 372 | Block | TRNFR_MTHDS | ON-ERROR | 103 / 80 | default (Override) | XML | CGTE$CHECK_CONSTRAINT_VIO |
| 373 | Block | TRNFR_MTHDS | KEY-HELP | 18 / 16 | default (Override) | XML | – |
| 374 | Block | TRNFR_MTHDS | PRE-INSERT | 14 / 14 | default (Override) | XML | – |
| 375 | Block | TRNFR_MTHDS | WHEN-NEW-BLOCK-INSTANCE | 4 / 4 | default (Override) | XML | ADJ_FUNS |
| 376 | Item | TRNFR_MTHDS.VYG_NBR | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 377 | Item | TRNFR_MTHDS.SRCE_PORT_CD | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 378 | Item | TRNFR_MTHDS.MTHD_SEQ | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 379 | Item | TRNFR_MTHDS.MTHD_MRK_NBR | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 380 | Item | TRNFR_MTHDS.LETR_NBR | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 381 | Item | TRNFR_MTHDS.LETR_DATE | KEY-LISTVAL | 26 / 25 | default (Override) | XML | – |
| 382 | Item | TRNFR_MTHDS.LETR_DATE | KEY-F4 | 26 / 25 | default (Override) | XML | – |
| 383 | Item | TRNFR_MTHDS.LETR_DATE | WHEN-VALIDATE-ITEM | 14 / 12 | default (Override) | XML | – |
| 384 | Item | TRNFR_MTHDS.DRIVER_NAME | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 385 | Item | TRNFR_MTHDS.GUARD_NAME | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 386 | Item | TRNFR_MTHDS.REMARKS | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |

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
- Lines: 172 total / 27 active (non-blank, non-comment)
- Built-ins: SET_ITEM_PROPERTY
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
	:global.VYG_NBR := NULL;
	:global.VYG_DT := NULL;
	:global.VYG_MFST_NBR := NULL;
	:global.VYG_MFST_DT := NULL;
	:global.EXEC_QRY_NOW := 0;
	:GLOBAL.PRCSD_ITEM_SEQ := NULL;

	SET_ITEM_PROPERTY('VYGS_LOV_BUT',NAVIGABLE,PROPERTY_FALSE);
	SET_ITEM_PROPERTY('VYG_MFST_LOV_BUT',NAVIGABLE,PROPERTY_FALSE);

	SET_ITEM_PROPERTY('VSSL_MFST_LOV_BUT',NAVIGABLE,PROPERTY_FALSE);
	SET_ITEM_PROPERTY('TRNFR_ITEMS_LOV_BUT',NAVIGABLE,PROPERTY_FALSE);

	SET_ITEM_PROPERTY('BL_SEQ_LOV_BUT',NAVIGABLE,PROPERTY_FALSE);
	SET_ITEM_PROPERTY('BL_ITEMS_LOV_BUT',NAVIGABLE,PROPERTY_FALSE);
	/*
	IF :PARAMETER.P_USER_TYPE = 3 AND :PARAMETER.P_SHPG_AGNT_NBR IS NULL
	THEN
		--STR.DISPALERT('لا يمكن التعرف على رمز وكيل الشحن..راجع المساندة الفنية','ERROR');
		STR.DISPARBMSG(18,70,'ERROR');
		EXIT_FORM(NO_VALIDATE);
	END IF;
	*/
 :GLOBAL.FROM_EXEC_FUNS := 0;
 :GLOBAL.CURSOR_BLOCK := '';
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
   IF( :SYSTEM.TAB_NEW_PAGE IN ( 'CG$M_TAB_1_PAGE_1', 'CG$M_TAB_1_PAGE_2', 'CG$M_TAB_1_PAGE_3', 'CG$M_TAB_1_PAGE_4' ) ) THEN
      CGLT$TAB_BLOCKS.ACTIVATE := TRUE;
      CGLT$TAB_BLOCKS.CGLT$TAB_CHANGED;
   END IF;
END;
```

#### FORM · POST-FORM

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 4 total / 4 active (non-blank, non-comment)
- Built-ins: ERASE
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
 ERASE('GLOBAL.CURSOR_BLOCK');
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

#### SHPMTS_TRNFR_LETRS · ON-ERROR

- Level: Block · Owner: `SHPMTS_TRNFR_LETRS` · Execution hierarchy: default (Override)
- Lines: 92 total / 70 active (non-blank, non-comment)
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
        IF (constraint_name = 'TV_SDP_GO_TO_FK') THEN
          Des$Form_errors.PUSH('رمز جمرك الوصول غير صحيح', 'E', 'OFG', 0);
        ELSIF (constraint_name = 'TV_SDP_FK') THEN
          Des$Form_errors.PUSH('رمز جمرك الاصدار غير صحيح', 'E', 'OFG', 0);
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

#### SHPMTS_TRNFR_LETRS · POST-QUERY

- Level: Block · Owner: `SHPMTS_TRNFR_LETRS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 43 total / 38 active (non-blank, non-comment)
- Built-ins: NAME_IN, SET_BLOCK_PROPERTY, SET_RECORD_PROPERTY
- Program units (form): CG$SPSS2210_GLOBALS, CGFK$QRY_SHPMTS_TRNFR_LETRS2, CGFK$QRY_SHPMTS_TRNFR_LETRS_TV, DISP_DEST_PORT_NM, DSP_TOTALS
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.PUSH

```plsql
BEGIN
	DISP_DEST_PORT_NM;
	DSP_TOTALS;
END;
/* CGFK$QRY_LOOKUP_DATA */
/* Query lookup data for the foreign key(s) */
BEGIN
  IF (name_in('SHPMTS_TRNFR_LETRS.DEST_PORT_CD') IS NOT NULL) THEN
    BEGIN
      CGFK$QRY_SHPMTS_TRNFR_LETRS_TV(
        :SHPMTS_TRNFR_LETRS.DEST_PORT_NAME    /* MOD: Value in Item :SHPMTS_TRNFR_LETRS.DEST_PORT_NAME.                                                                                                                                       */
       ,:SHPMTS_TRNFR_LETRS.DEST_PORT_CD  );  /* IN : Value in Item :SHPMTS_TRNFR_LETRS.DEST_PORT_CD.                                                                                                                                         */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('رمز جمرك الوصول غير صحيح', 'E', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
    SET_RECORD_PROPERTY(:SYSTEM.TRIGGER_RECORD, 'SHPMTS_TRNFR_LETRS', STATUS ,                 QUERY_STATUS);
  END IF;
  IF (name_in('SHPMTS_TRNFR_LETRS.SRCE_PORT_CD') IS NOT NULL) THEN
    BEGIN
      CGFK$QRY_SHPMTS_TRNFR_LETRS2(
        :SHPMTS_TRNFR_LETRS.VYG_PORT_NAME    /* MOD: Value in Item :SHPMTS_TRNFR_LETRS.VYG_PORT_NAME.                                                                                                                                         */
       ,:SHPMTS_TRNFR_LETRS.SRCE_PORT_CD );  /* IN : Value in Item :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD.                                                                                                                                          */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('رمز جمرك الاصدار غير صحيح', 'E', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
    SET_RECORD_PROPERTY(:SYSTEM.TRIGGER_RECORD, 'SHPMTS_TRNFR_LETRS', STATUS ,                 QUERY_STATUS);
  END IF;
END;

/* CGFK$RESET_BLOCK_WHERE_CLAUSE */
/* Resets block where clause */
BEGIN
  IF (CG$SPSS2210_GLOBALS.SHPMTS_TRNFR_LETRS_WHERE <> 'first_time') THEN
    set_block_property('SHPMTS_TRNFR_LETRS', DEFAULT_WHERE, CG$SPSS2210_GLOBALS.SHPMTS_TRNFR_LETRS_WHERE);
    CG$SPSS2210_GLOBALS.SHPMTS_TRNFR_LETRS_WHERE := 'first_time';
  END IF;
END;
```

#### SHPMTS_TRNFR_LETRS · PRE-QUERY

- Level: Block · Owner: `SHPMTS_TRNFR_LETRS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 91 total / 77 active (non-blank, non-comment)
- Built-ins: FIND_BLOCK, GET_BLOCK_PROPERTY, NAME_IN, SET_BLOCK_PROPERTY
- Program units (form): CG$SPSS2210_GLOBALS
- Library / DB package calls: CG$SPSS2210_GLOBALS.SHPMTS_TRNFR_LETRS_WHERE, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE

```plsql
BEGIN

 IF (:global.EXEC_QRY_NOW = 1) THEN
	    IF (:GLOBAL.SRCE_PORT_CD IS NOT NULL ) THEN
	        :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD := :GLOBAL.SRCE_PORT_CD;
	    END IF;

      IF (:GLOBAL.VYG_NBR IS NOT NULL ) THEN
          :SHPMTS_TRNFR_LETRS.VYG_NBR := :GLOBAL.VYG_NBR;
      END IF;

      IF (:global.VYG_DT IS NOT NULL ) THEN
          :SHPMTS_TRNFR_LETRS.VYG_DT := :GLOBAL.VYG_DT;
      END IF;
 END IF;

END;
/* CGFK$DEFAULT_WHERE */
/* Add restrictive query on FK items if value(s) entered in non-table items    */
/* and/or if there are items which may contain nulls as valid values.  Code to */
/* restrict the query is added to the default where clause of the block.       */
BEGIN
  DECLARE
    block_id   Block := find_block('SHPMTS_TRNFR_LETRS');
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
    IF ( CG$SPSS2210_GLOBALS.SHPMTS_TRNFR_LETRS_WHERE = 'first_time') THEN
      CG$SPSS2210_GLOBALS.SHPMTS_TRNFR_LETRS_WHERE := get_block_property(block_id, DEFAULT_WHERE);
    END IF;
    def_where := CG$SPSS2210_GLOBALS.SHPMTS_TRNFR_LETRS_WHERE;

    sub_where := NULL;
    r_string := NAME_IN('SHPMTS_TRNFR_LETRS.DEST_PORT_NAME');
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
      def_where := add_and( def_where ) || '((DEST_PORT_CD) IN '||'(SELECT PORT_CD '||'FROM SD_PORTS WHERE '|| sub_where || '))';
    END IF;

    sub_where := NULL;
    r_string := NAME_IN('SHPMTS_TRNFR_LETRS.VYG_PORT_NAME');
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
      def_where := add_and( def_where ) || '((SRCE_PORT_CD) IN '||'(SELECT PORT_CD '||'FROM SD_PORTS WHERE '|| sub_where || '))';
    END IF;

    set_block_property(block_id, DEFAULT_WHERE, def_where);

  EXCEPTION
    WHEN VALUE_ERROR THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(33, 'Query criteria too complex - simplify and re-query'), 'E', 'OFG', 33);
      Des$Form_errors.RAISE_FAILURE;
  END;
END;
```

#### SHPMTS_TRNFR_LETRS · KEY-HELP

- Level: Block · Owner: `SHPMTS_TRNFR_LETRS` · Execution hierarchy: default (Override) · Fire in query: true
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

#### SHPMTS_TRNFR_LETRS · KEY-DELREC

- Level: Block · Owner: `SHPMTS_TRNFR_LETRS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 3 total / 3 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: TMPLT.KEY_DELETE_RECORD

```plsql
BEGIN
TMPLT.KEY_DELETE_RECORD;
END;
```

#### SHPMTS_TRNFR_LETRS · POST-UPDATE

- Level: Block · Owner: `SHPMTS_TRNFR_LETRS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 3 total / 3 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: SEA_SHPMT.DISABLE_MAFAME

```plsql
BEGIN
	SEA_SHPMT.DISABLE_MAFAME;
END;
```

#### SHPMTS_TRNFR_LETRS · PRE-DELETE

- Level: Block · Owner: `SHPMTS_TRNFR_LETRS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 10 total / 10 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: ACTIVITY.ADD_ACTIVITY

```plsql
DECLARE
 ACTV_RET BOOLEAN;
 PKEY VARCHAR2(200);
BEGIN
 PKEY := :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD || '!' || :SHPMTS_TRNFR_LETRS.VYG_NBR || '!' || :SHPMTS_TRNFR_LETRS.VYG_DT;
 ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,12,3,PKEY);
 IF ACTV_RET = FALSE THEN
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
END;
```

#### SHPMTS_TRNFR_LETRS · PRE-INSERT

- Level: Block · Owner: `SHPMTS_TRNFR_LETRS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 58 total / 46 active (non-blank, non-comment)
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
	VAR_EDI_TRFMAF_STRT_DT VARCHAR2(20);

BEGIN
-- BEGIN ADDED BY A.HASSSN 17-2-2008 TO PREVENT ADDING NEW VOYAGES THROUGH CUSTOMS SYSTEM

	BEGIN
		SELECT VAR_VALUE INTO VAR_EDI_TRFMAF_STRT_DT
		FROM SC_PORT_SETTING
		WHERE VAR_NAME = 'EDI_TRFMAF_STRT_DT'
		AND SYSOBJ_ID = 18;

		IF VAR_EDI_TRFMAF_STRT_DT <> 'NULL'
			AND TO_CHAR(HIJDATE.CUR_HIJ_DATE,'RRRR-MM-MI') > VAR_EDI_TRFMAF_STRT_DT
		THEN
			STR.DISPALERT('عفوا، لقد تم توقيف اصدار رحلات القطار عن طريق نظام الجمرك يجب تقديم بيانات رحلة النقل عن طريق التبادل الإلكتروني','ERROR');
		   	RAISE FORM_TRIGGER_FAILURE;
		END IF;

	EXCEPTION
		WHEN NO_DATA_FOUND
		THEN NULL;
	END;

-- END ADDED BY A.HASSSN 17-2-2008 TO BE ABLE TO PREVENT ADDING NEW VOYAGES THROUGH CUSTOMS SYSTEM

	TODAY := HIJDATE.Cur_Hij_Date;
	REQ_YEAR_DT := REVENUE.GET_FISCAL_YEAR_START(TODAY,ERROR_MSG);
	IF REQ_YEAR_DT IS NULL THEN
		IF ERROR_MSG IS NULL THEN
			ERROR_MSG := 'خطأ في احتساب بداية السنة المالية';
		END IF;
		STR.DISPALERT(ERROR_MSG,'ERROR');
		RAISE FORM_TRIGGER_FAILURE;
	END IF;

	SELECT NVL(MAX(VYG_NBR),0)+1
	INTO :SHPMTS_TRNFR_LETRS.VYG_NBR
	FROM SHPMTS_TRNFR_LETRS
	WHERE SRCE_PORT_CD = :PARAMETER.P_CURR_PORT_CD
	AND	TO_CHAR(VYG_DT, 'YYYY-MM-MI') >= TO_CHAR(REQ_YEAR_DT, 'YYYY-MM-MI');

	PKEY := :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD || '!' || :SHPMTS_TRNFR_LETRS.VYG_NBR || '!' || :SHPMTS_TRNFR_LETRS.VYG_DT;
	ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,12,1,PKEY);
	IF ACTV_RET = FALSE THEN
		RAISE FORM_TRIGGER_FAILURE;
	END IF;

EXCEPTION
	WHEN NO_DATA_FOUND THEN
		:SHPMTS_TRNFR_LETRS.VYG_NBR := 1;
END;
```

#### SHPMTS_TRNFR_LETRS · PRE-UPDATE

- Level: Block · Owner: `SHPMTS_TRNFR_LETRS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 15 total / 15 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: ACTIVITY.ADD_ACTIVITY, SEA_SHPMT.ENABLE_MAFAME

```plsql
DECLARE
 ACTV_RET BOOLEAN;
 PKEY VARCHAR2(200);
BEGIN
 IF :GLOBAL.FROM_EXEC_FUNS = 0 THEN
  PKEY := :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD || '!' || :SHPMTS_TRNFR_LETRS.VYG_NBR || '!' || :SHPMTS_TRNFR_LETRS.VYG_DT;
  ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,12,2,PKEY);
  IF ACTV_RET = FALSE THEN
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
 END IF;
IF :SHPMTS_TRNFR_LETRS.EDI_ACCOUNT_ID IS NOT NULL THEN
		SEA_SHPMT.ENABLE_MAFAME;
 END IF;
END;
```

#### SHPMTS_TRNFR_LETRS · WHEN-NEW-BLOCK-INSTANCE

- Level: Block · Owner: `SHPMTS_TRNFR_LETRS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 10 total / 10 active (non-blank, non-comment)
- Built-ins: SET_VIEW_PROPERTY
- Program units (form): ADJ_FUNS
- Library / DB package calls: –

```plsql
DECLARE
 x NUMBER := 0.0;
 y NUMBER := 5.17;
BEGIN
 SET_VIEW_PROPERTY('TOOLBAR', visible, property_true);
 SET_VIEW_PROPERTY('TOOLBAR', display_position, x,y);
 SET_VIEW_PROPERTY ('TITLE', visible, property_true);
 :GLOBAL.CURSOR_BLOCK := 'SHPMTS_TRNFR_LETRS';
 ADJ_FUNS;
END;
```

#### SHPMTS_TRNFR_LETRS · WHEN-NEW-RECORD-INSTANCE

- Level: Block · Owner: `SHPMTS_TRNFR_LETRS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 32 total / 27 active (non-blank, non-comment)
- Built-ins: GO_ITEM, SET_ITEM_PROPERTY
- Program units (form): ADJ_FUNS, CHK_USR_STAT, FILL_PORT_FLDS
- Library / DB package calls: INTRFACE.MAKE_FIELD_ENTRABLE

```plsql
BEGIN
	:GLOBAL.SRCE_PORT_CD := NULL;
	:GLOBAL.VYG_NBR := NULL;
	:GLOBAL.VYG_DT := NULL;
	:GLOBAL.EXEC_QRY_NOW := 0;
	:GLOBAL.CURSOR_BLOCK := 'SHPMTS_TRNFR_LETRS';
	ADJ_FUNS;

	IF :PARAMETER.P_VYG_OPRTN = 1		-- PREPARE VOYAGE
	THEN

		IF :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD IS NULL THEN
			:SHPMTS_TRNFR_LETRS.SRCE_PORT_CD := :PARAMETER.P_CURR_PORT_CD;
		END IF;
		GO_ITEM('SHPMTS_TRNFR_LETRS.VYG_NBR');
		INTRFACE.MAKE_FIELD_ENTRABLE('SHPMTS_TRNFR_LETRS.SRCE_PORT_CD',FALSE);
		SET_ITEM_PROPERTY('SHPMTS_TRNFR_LETRS.SRCE_PORT_CD2',ENABLED,PROPERTY_FALSE);
	ELSE						-- MAINTAIN VYG IN DESTINATION PORT

		IF :SHPMTS_TRNFR_LETRS.DEST_PORT_CD IS NULL THEN
			:SHPMTS_TRNFR_LETRS.DEST_PORT_CD := :PARAMETER.P_CURR_PORT_CD;
		END IF;
		INTRFACE.MAKE_FIELD_ENTRABLE('SHPMTS_TRNFR_LETRS.DEST_PORT_CD',FALSE);
		SET_ITEM_PROPERTY('SHPMTS_TRNFR_LETRS.DEST_PORT_CD2',ENABLED,PROPERTY_FALSE);
	END IF;

	FILL_PORT_FLDS;
END;

BEGIN
 CHK_USR_STAT;
END;
```

#### SHPMTS_TRNFR_MFSTS · ON-ERROR

- Level: Block · Owner: `SHPMTS_TRNFR_MFSTS` · Execution hierarchy: default (Override)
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
        IF (constraint_name = 'TVM_VM_FK') THEN
          Des$Form_errors.PUSH('مانفيست الباخرة غير موجود', 'E', 'OFG', 0);
        ELSIF (constraint_name = 'TVM_STL_FK') THEN
          Des$Form_errors.PUSH('لا يوجد رحلة نقل بهذا الرقم', 'E', 'OFG', 0);
        ELSIF (constraint_name = 'TVM_SDP_FK') THEN
          Des$Form_errors.PUSH('جمرك غير صحيح', 'E', 'OFG', 0);
        ELSE
          Des$Form_errors.PUSH(server_msg, 'I', 'OFG', 0);
        END IF;
        Des$Form_errors.RAISE_FAILURE;
      END IF;

      /* FK - Child record found */
      IF (server_err = 2292) THEN
        IF (err_code = 40510) THEN
          IF (constraint_name = 'SDO_TM_FK') THEN
            Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists', 'مانفيست رحلة نقل بضائع','اذن التسليم' ), 'E', 'OFG', 5);
          ELSIF (constraint_name = 'DSD_TM_FK') THEN
            Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists', 'مانفيست رحلة نقل بضائع','اذن التسليم' ), 'E', 'OFG', 5);
          ELSIF (constraint_name = 'STI_TVM_FK') THEN
            Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists', 'مانفيست رحلة','أصناف بمانفيست رحلة نقل' ), 'E', 'OFG', 5);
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
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(35, 'Query of <p1> must be in context of <p2>', 'مانفيست رحلة نقل بضائع','رحلة نقل بضائع' ), 'E', 'OFG', 35);
      Des$Form_errors.RAISE_FAILURE;
    ELSIF (err_code = 41106) THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(36, 'Insert of <p1> must be in context of <p2>', 'مانفيست رحلة نقل بضائع','رحلة نقل بضائع' ), 'E', 'OFG', 36);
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

#### SHPMTS_TRNFR_MFSTS · POST-QUERY

- Level: Block · Owner: `SHPMTS_TRNFR_MFSTS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 48 total / 43 active (non-blank, non-comment)
- Built-ins: NAME_IN, SET_BLOCK_PROPERTY, SET_RECORD_PROPERTY
- Program units (form): CG$SPSS2210_GLOBALS, CGFK$QRY_SHPMTS_TRNFR_MFSTS_TV
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE

```plsql
BEGIN
:global.VYG_MFST_NBR := NULL;
:global.VYG_MFST_DT := NULL;
:global.EXEC_QRY_NOW := 0;
END;
/* CGFK$QRY_LOOKUP_DATA */
/* Query lookup data for the foreign key(s) */
BEGIN
  IF (    name_in('SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR') IS NOT NULL
      OR name_in('SHPMTS_TRNFR_MFSTS.VSSL_MFST_DT') IS NOT NULL
      OR name_in('SHPMTS_TRNFR_MFSTS.SRCE_PORT_CD') IS NOT NULL
      OR name_in('SHPMTS_TRNFR_MFSTS.VSSL_MFST_TYPE') IS NOT NULL) THEN
    BEGIN
      CGFK$QRY_SHPMTS_TRNFR_MFSTS_TV(
        :SHPMTS_TRNFR_MFSTS.L_SDP2_PORT_NAME    /* MOD: Value in Item :SHPMTS_TRNFR_MFSTS.L_SDP2_PORT_NAME.                                                                                                                                   */
       ,:SHPMTS_TRNFR_MFSTS.VSSL_ARBC_NAME      /* MOD: Value in Item :SHPMTS_TRNFR_MFSTS.VSSL_ARBC_NAME.                                                                                                                                     */
       ,:SHPMTS_TRNFR_MFSTS.AGNT_ARBC_NAME      /* MOD: Value in Item :SHPMTS_TRNFR_MFSTS.AGNT_ARBC_NAME.                                                                                                                                     */
       ,:SHPMTS_TRNFR_MFSTS.VM_UNLD_DT          /* MOD: Value in Item :SHPMTS_TRNFR_MFSTS.VM_UNLD_DT.                                                                                                                                         */
       ,:SHPMTS_TRNFR_MFSTS.VM_ARRVL_DT         /* MOD: Value in Item :SHPMTS_TRNFR_MFSTS.VM_ARRVL_DT.                                                                                                                                        */
       ,:SHPMTS_TRNFR_MFSTS.VM_MFST_STG_CD      /* MOD: Value in Item :SHPMTS_TRNFR_MFSTS.VM_MFST_STG_CD.                                                                                                                                     */
       ,:SHPMTS_TRNFR_MFSTS.VM_VYG_NBR          /* MOD: Value in Item :SHPMTS_TRNFR_MFSTS.VM_VYG_NBR.                                                                                                                                         */
       ,:SHPMTS_TRNFR_MFSTS.VM_SHPG_AGNT_NBR    /* MOD: Value in Item :SHPMTS_TRNFR_MFSTS.VM_SHPG_AGNT_NBR.                                                                                                                                   */
       ,:SHPMTS_TRNFR_MFSTS.VM_SHIP_CD          /* MOD: Value in Item :SHPMTS_TRNFR_MFSTS.VM_SHIP_CD.                                                                                                                                         */
       ,:SHPMTS_TRNFR_MFSTS.SRCE_PORT_CD        /* IN : Value in Item :SHPMTS_TRNFR_MFSTS.SRCE_PORT_CD.                                                                                                                                       */
       ,:SHPMTS_TRNFR_MFSTS.VSSL_MFST_DT        /* IN : Value in Item :SHPMTS_TRNFR_MFSTS.VSSL_MFST_DT.                                                                                                                                       */
       ,:SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR       /* IN : Value in Item :SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR.                                                                                                                                      */
       ,:SHPMTS_TRNFR_MFSTS.VSSL_MFST_TYPE  );  /* IN : Value in Item :SHPMTS_TRNFR_MFSTS.VSSL_MFST_TYPE.                                                                                                                                     */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('مانفيست الباخرة غير موجود', 'E', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
    SET_RECORD_PROPERTY(:SYSTEM.TRIGGER_RECORD, 'SHPMTS_TRNFR_MFSTS', STATUS ,                 QUERY_STATUS);
  ELSE
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(78, '<p1> must be entered', 'مانفيست الباخرة' ), 'E', 'OFG', 78);
      Des$Form_errors.RAISE_FAILURE;
  END IF;
END;

/* CGFK$RESET_BLOCK_WHERE_CLAUSE */
/* Resets block where clause */
BEGIN
  IF (CG$SPSS2210_GLOBALS.SHPMTS_TRNFR_MFSTS_WHERE <> 'first_time') THEN
    set_block_property('SHPMTS_TRNFR_MFSTS', DEFAULT_WHERE, CG$SPSS2210_GLOBALS.SHPMTS_TRNFR_MFSTS_WHERE);
    CG$SPSS2210_GLOBALS.SHPMTS_TRNFR_MFSTS_WHERE := 'first_time';
  END IF;
END;
```

#### SHPMTS_TRNFR_MFSTS · PRE-QUERY

- Level: Block · Owner: `SHPMTS_TRNFR_MFSTS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 114 total / 100 active (non-blank, non-comment)
- Built-ins: FIND_BLOCK, GET_BLOCK_PROPERTY, NAME_IN, SET_BLOCK_PROPERTY
- Program units (form): CG$SPSS2210_GLOBALS
- Library / DB package calls: CG$SPSS2210_GLOBALS.SHPMTS_TRNFR_MFSTS_WHERE, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE

```plsql
BEGIN

 IF (:global.EXEC_QRY_NOW = 1) THEN
       :SHPMTS_TRNFR_MFSTS.SRCE_PORT_CD := :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD;


      IF (:GLOBAL.VYG_MFST_NBR IS NOT NULL ) THEN
          :SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR := :GLOBAL.VYG_MFST_NBR;
      END IF;

      IF (:global.VYG_MFST_DT IS NOT NULL ) THEN
          :SHPMTS_TRNFR_MFSTS.VYG_MFST_DT := :GLOBAL.VYG_MFST_DT;
      END IF;
 END IF;

END;
/* CGFK$DEFAULT_WHERE */
/* Add restrictive query on FK items if value(s) entered in non-table items    */
/* and/or if there are items which may contain nulls as valid values.  Code to */
/* restrict the query is added to the default where clause of the block.       */
BEGIN
  DECLARE
    block_id   Block := find_block('SHPMTS_TRNFR_MFSTS');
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
    IF ( CG$SPSS2210_GLOBALS.SHPMTS_TRNFR_MFSTS_WHERE = 'first_time') THEN
      CG$SPSS2210_GLOBALS.SHPMTS_TRNFR_MFSTS_WHERE := get_block_property(block_id, DEFAULT_WHERE);
    END IF;
    def_where := CG$SPSS2210_GLOBALS.SHPMTS_TRNFR_MFSTS_WHERE;

    sub_where := NULL;
    r_string := NAME_IN('SHPMTS_TRNFR_MFSTS.VM_SHIP_CD');
    IF (r_string IS NOT NULL) THEN
      BEGIN
        IF substr(r_string, 1,1) IN ('<','>','=') THEN
          sub_where := add_and( sub_where ) || '(SHIP_CD '|| r_string || ')';
        ELSIF substr(r_string, 1,1) ='#' THEN
          sub_where := add_and( sub_where ) || '(SHIP_CD '|| substr(r_string,2) || ')';
        ELSIF instr(r_string, '%') <> 0 THEN
          sub_where := add_and( sub_where ) || '(to_char(SHIP_CD) LIKE '''|| r_string || ''')';
        ELSE
          sub_where := add_and( sub_where ) || '(SHIP_CD ='|| r_string || ')';
        END IF;
      END;
    END IF;
    r_string := NAME_IN('SHPMTS_TRNFR_MFSTS.VM_SHPG_AGNT_NBR');
    IF (r_string IS NOT NULL) THEN
      BEGIN
        IF substr(r_string, 1,1) IN ('<','>','=') THEN
          sub_where := add_and( sub_where ) || '(SHPG_AGNT_NBR '|| r_string || ')';
        ELSIF substr(r_string, 1,1) ='#' THEN
          sub_where := add_and( sub_where ) || '(SHPG_AGNT_NBR '|| substr(r_string,2) || ')';
        ELSIF instr(r_string, '%') <> 0 THEN
          sub_where := add_and( sub_where ) || '(to_char(SHPG_AGNT_NBR) LIKE '''|| r_string || ''')';
        ELSE
          sub_where := add_and( sub_where ) || '(SHPG_AGNT_NBR ='|| r_string || ')';
        END IF;
      END;
    END IF;
    r_string := NAME_IN('SHPMTS_TRNFR_MFSTS.VM_VYG_NBR');
    IF (r_string IS NOT NULL) THEN
      BEGIN
        IF substr(r_string, 1,1) IN ('<','>','=') THEN
          sub_where := add_and( sub_where ) || '(VYG_NBR '|| r_string || ')';
        ELSIF substr(r_string, 1,1) ='#' THEN
          sub_where := add_and( sub_where ) || '(VYG_NBR '|| substr(r_string,2) || ')';
        ELSIF instr(r_string, '%') <> 0 THEN
          sub_where := add_and( sub_where ) || '(VYG_NBR LIKE '''|| replace(r_string,'''','''''') || ''')';
        ELSE
          sub_where := add_and( sub_where ) || '(VYG_NBR ='''|| replace(r_string,'''','''''') || ''')';
        END IF;
      END;
    END IF;
    r_string := NAME_IN('SHPMTS_TRNFR_MFSTS.VM_ARRVL_DT');
    IF (r_string IS NOT NULL) THEN
      BEGIN
        IF substr(r_string, 1,1) IN ('<','>','=') THEN
          sub_where := add_and( sub_where ) || '(ARRVL_DT '|| r_string || ''')';
        ELSIF substr(r_string, 1,1) ='#' THEN
          sub_where := add_and( sub_where ) || '(ARRVL_DT '|| substr(r_string,2) || ')';
        ELSIF instr(r_string, '%') <> 0 THEN
          sub_where := add_and( sub_where ) || '(to_char(ARRVL_DT,''MI-MM-RRRR'') LIKE '''|| r_string || ''')';
        ELSE
          sub_where := add_and( sub_where ) || '(ARRVL_DT ='''|| r_string || ''')';
        END IF;
      END;
    END IF;
    IF (sub_where IS NOT NULL) THEN
      def_where := add_and( def_where ) || '((nvl(to_char(VSSL_MFST_TYPE), ''CG$NULL''), nvl(to_char(VSSL_MFST_NBR), ''CG$NULL''), nvl(to_char(VSSL_MFST_DT), ''CG$NULL''), SRCE_PORT_CD) IN '||'(SELECT nvl(to_char(MFST_TYPE), ''CG$NULL''),
          nvl(to_char(MFST_NBR), ''CG$NULL''), nvl(to_char(MFST_DT), ''CG$NULL''), PORT_CD '||'FROM VSSL_MFSTS WHERE '|| sub_where || '))';
    END IF;

    set_block_property(block_id, DEFAULT_WHERE, def_where);

  EXCEPTION
    WHEN VALUE_ERROR THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(33, 'Query criteria too complex - simplify and re-query'), 'E', 'OFG', 33);
      Des$Form_errors.RAISE_FAILURE;
  END;
END;
```

#### SHPMTS_TRNFR_MFSTS · KEY-DELREC

- Level: Block · Owner: `SHPMTS_TRNFR_MFSTS` · Execution hierarchy: default (Override) · Fire in query: false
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

#### SHPMTS_TRNFR_MFSTS · KEY-HELP

- Level: Block · Owner: `SHPMTS_TRNFR_MFSTS` · Execution hierarchy: default (Override) · Fire in query: true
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

#### SHPMTS_TRNFR_MFSTS · PRE-DELETE

- Level: Block · Owner: `SHPMTS_TRNFR_MFSTS` · Execution hierarchy: default (Override) · Fire in query: false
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
 PKEY := :SHPMTS_TRNFR_MFSTS.SRCE_PORT_CD || '!' || :SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR || '!' || :SHPMTS_TRNFR_MFSTS.VYG_MFST_DT;
 ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,13,3,PKEY);
 IF ACTV_RET = FALSE THEN
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
END;
```

#### SHPMTS_TRNFR_MFSTS · PRE-INSERT

- Level: Block · Owner: `SHPMTS_TRNFR_MFSTS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 32 total / 31 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: ACTIVITY.ADD_ACTIVITY, STR.DISPALERT

```plsql
DECLARE
 ACTV_RET BOOLEAN;
 PKEY VARCHAR2(200);
 MF_DT DATE;
BEGIN
 IF :PARAMETER.P_PORT_TYPE = 2 THEN
  :SHPMTS_TRNFR_MFSTS.DEST_PORT_CD := :PARAMETER.P_CURR_PORT_CD;
 END IF;
 BEGIN
  SELECT VYG_MFST_DT INTO MF_DT
  FROM SHPMTS_TRNFR_MFSTS
  WHERE SRCE_PORT_CD = :SHPMTS_TRNFR_MFSTS.SRCE_PORT_CD
  AND VYG_MFST_NBR = :SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR
  AND VYG_NBR = :SHPMTS_TRNFR_LETRS.VYG_NBR
  AND VYG_DT = :SHPMTS_TRNFR_LETRS.VYG_DT;
 EXCEPTION
  WHEN NO_DATA_FOUND THEN
   NULL;
  WHEN OTHERS THEN
   RAISE FORM_TRIGGER_FAILURE;
 END;
 IF MF_DT IS NOT NULL THEN
  STR.DISPALERT('تم إدخال نفس رقم مانفيست النقل بتاريخ ' || TO_CHAR(MF_DT,'MI-MM-RRRR'),'ERROR');
  RAISE FORM_TRIGGER_FAILURE;
 END IF;

 PKEY := :SHPMTS_TRNFR_MFSTS.SRCE_PORT_CD || '!' || :SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR || '!' || :SHPMTS_TRNFR_MFSTS.VYG_MFST_DT;
 ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,13,1,PKEY);
 IF ACTV_RET = FALSE THEN
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
END;
```

#### SHPMTS_TRNFR_MFSTS · PRE-UPDATE

- Level: Block · Owner: `SHPMTS_TRNFR_MFSTS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 10 total / 10 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: ACTIVITY.ADD_ACTIVITY

```plsql
DECLARE
 ACTV_RET BOOLEAN;
 PKEY VARCHAR2(200);
BEGIN
 PKEY := :SHPMTS_TRNFR_MFSTS.SRCE_PORT_CD || '!' || :SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR || '!' || :SHPMTS_TRNFR_MFSTS.VYG_MFST_DT;
 ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,13,2,PKEY);
 IF ACTV_RET = FALSE THEN
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
END;
```

#### SHPMTS_TRNFR_MFSTS · WHEN-CREATE-RECORD

- Level: Block · Owner: `SHPMTS_TRNFR_MFSTS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 5 total / 3 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
	--:SHPMTS_TRNFR_MFSTS.SRCE_PORT_CD := :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD;
	--:SHPMTS_TRNFR_MFSTS.VSSL_PORT_CD := :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD;
	:SHPMTS_TRNFR_MFSTS.VSSL_MFST_TYPE := 1;
END;
```

#### SHPMTS_TRNFR_MFSTS · WHEN-NEW-BLOCK-INSTANCE

- Level: Block · Owner: `SHPMTS_TRNFR_MFSTS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 4 total / 4 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): ADJ_FUNS
- Library / DB package calls: –

```plsql
BEGIN
 :GLOBAL.CURSOR_BLOCK := 'SHPMTS_TRNFR_MFSTS';
 ADJ_FUNS;
END;
```

#### SHPMTS_TRNFR_MFSTS · WHEN-NEW-RECORD-INSTANCE

- Level: Block · Owner: `SHPMTS_TRNFR_MFSTS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 14 total / 10 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): CHK_VYG_MFST_DTLS_EXIST
- Library / DB package calls: INTRFACE.MAKE_FIELD_ENTRABLE

```plsql
BEGIN
 :global.VYG_MFST_NBR := NULL;
:global.VYG_MFST_DT := NULL;


	IF CHK_VYG_MFST_DTLS_EXIST
	THEN
		INTRFACE.MAKE_FIELD_ENTRABLE('SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR',FALSE);
	ELSE
		INTRFACE.MAKE_FIELD_ENTRABLE('SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR',TRUE);
		--INTRFACE.MAKE_BLOCK_FULL_OPERATION('SHPMTS_TRNFR_MFSTS',TRUE,TRUE, TRUE);
	END IF;

END;
```

#### SHPMTS_TRNFR_ITEMS · ON-ERROR

- Level: Block · Owner: `SHPMTS_TRNFR_ITEMS` · Execution hierarchy: default (Override)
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
        IF (constraint_name = 'STI_VBI_FK') THEN
          Des$Form_errors.PUSH('لا يوجد صنف بوليصة بهذا التسلسل..راجع البيانات', 'E', 'OFG', 0);
        ELSIF (constraint_name = 'STI_TVM_FK') THEN
          Des$Form_errors.PUSH('لا يوجد مانفيست رحلة نقل بهذا الرقم', 'E', 'OFG', 0);
        ELSIF (constraint_name = 'STI_STL_FK') THEN
          Des$Form_errors.PUSH('لا يوجد رحلة نقل بهذا الرقم', 'E', 'OFG', 0);
        ELSE
          Des$Form_errors.PUSH(server_msg, 'I', 'OFG', 0);
        END IF;
        Des$Form_errors.RAISE_FAILURE;
      END IF;

      /* FK - Child record found */
      IF (server_err = 2292) THEN
        IF (err_code = 40510) THEN
          Des$Form_errors.PUSH(server_msg, 'I', 'OFG', 0);
        END IF;
        Des$Form_errors.RAISE_FAILURE;
      END IF;
    END IF;

    IF (err_type = 'FRM' AND
        err_code IN (41105, 41106) ) THEN
      IF (err_code = 41105) THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(35, 'Query of <p1> must be in context of <p2>', 'Shpmts Trnfr Items','مانفيست رحلة نقل بضائع' ), 'E', 'OFG', 35);
      Des$Form_errors.RAISE_FAILURE;
    ELSIF (err_code = 41106) THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(36, 'Insert of <p1> must be in context of <p2>', 'Shpmts Trnfr Items','مانفيست رحلة نقل بضائع' ), 'E', 'OFG', 36);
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

#### SHPMTS_TRNFR_ITEMS · POST-QUERY

- Level: Block · Owner: `SHPMTS_TRNFR_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 58 total / 53 active (non-blank, non-comment)
- Built-ins: NAME_IN, SET_BLOCK_PROPERTY, SET_RECORD_PROPERTY
- Program units (form): CG$SPSS2210_GLOBALS, CGFK$QRY_SHPMTS_TRNFR_ITEMS_ST
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE

```plsql
/* CGFK$QRY_LOOKUP_DATA */
/* Query lookup data for the foreign key(s) */
BEGIN
  IF (    name_in('SHPMTS_TRNFR_ITEMS.BL_SEQ') IS NOT NULL
      OR name_in('SHPMTS_TRNFR_ITEMS.BL_ITEM_SEQ') IS NOT NULL
      OR name_in('SHPMTS_TRNFR_ITEMS.VSSL_MFST_NBR') IS NOT NULL
      OR name_in('SHPMTS_TRNFR_ITEMS.VSSL_MFST_DT') IS NOT NULL
      OR name_in('SHPMTS_TRNFR_ITEMS.MFST_TYPE') IS NOT NULL
      OR name_in('SHPMTS_TRNFR_ITEMS.SRCE_PORT_CD') IS NOT NULL) THEN
    BEGIN
      CGFK$QRY_SHPMTS_TRNFR_ITEMS_ST(
        :SHPMTS_TRNFR_ITEMS.L_SHAG_AGNT_ARBC_NAME    /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.L_SHAG_AGNT_ARBC_NAME.                                                                                                                         */
       ,:SHPMTS_TRNFR_ITEMS.OWNER_NAME               /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.OWNER_NAME.                                                                                                                                    */
       ,:SHPMTS_TRNFR_ITEMS.VB_DLVRY_PORT_CD         /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.VB_DLVRY_PORT_CD.                                                                                                                              */
       ,:SHPMTS_TRNFR_ITEMS.BL_TOT_KG_WGT            /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.BL_TOT_KG_WGT.                                                                                                                                 */
       ,:SHPMTS_TRNFR_ITEMS.BL_TOT_ITEMS             /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.BL_TOT_ITEMS.                                                                                                                                  */
       ,:SHPMTS_TRNFR_ITEMS.BL_CNTNRS_QTY            /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.BL_CNTNRS_QTY.                                                                                                                                 */
       ,:SHPMTS_TRNFR_ITEMS.VB_SHPG_AGNT_NBR         /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.VB_SHPG_AGNT_NBR.                                                                                                                              */
       ,:SHPMTS_TRNFR_ITEMS.VB_OWNER_NBR             /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.VB_OWNER_NBR.                                                                                                                                  */
       ,:SHPMTS_TRNFR_ITEMS.SHPMT_TYPE_CD            /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.SHPMT_TYPE_CD.                                                                                                                                 */
       ,:SHPMTS_TRNFR_ITEMS.BL_NBR                   /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.BL_NBR.                                                                                                                                        */
       ,:SHPMTS_TRNFR_ITEMS.L_CNTT_CNTNR_TYPE        /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.L_CNTT_CNTNR_TYPE.                                                                                                                             */
       ,:SHPMTS_TRNFR_ITEMS.CNTNR_TYPE_CD            /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.CNTNR_TYPE_CD.                                                                                                                                 */
       ,:SHPMTS_TRNFR_ITEMS.CNTNR_MRK                /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.CNTNR_MRK.                                                                                                                                     */
       ,:SHPMTS_TRNFR_ITEMS.ITEM_MARK                /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.ITEM_MARK.                                                                                                                                     */
       ,:SHPMTS_TRNFR_ITEMS.VBI_ACTL_WGT             /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.VBI_ACTL_WGT.                                                                                                                                  */
       ,:SHPMTS_TRNFR_ITEMS.VBI_ACTL_QTY             /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.VBI_ACTL_QTY.                                                                                                                                  */
       ,:SHPMTS_TRNFR_ITEMS.ITEM_GDS_DESC            /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.ITEM_GDS_DESC.                                                                                                                                 */
       ,:SHPMTS_TRNFR_ITEMS.VBI_GDS_TYPE_CD          /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.VBI_GDS_TYPE_CD.                                                                                                                               */
       ,:SHPMTS_TRNFR_ITEMS.VBI_CNTNR_SEQ            /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.VBI_CNTNR_SEQ.                                                                                                                                 */
       ,:SHPMTS_TRNFR_ITEMS.VBI_EDI_STA_CD           /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.VBI_EDI_STA_CD.                                                                                                                                */
       ,:SHPMTS_TRNFR_ITEMS.BL_SEQ                   /* IN : Value in Item :SHPMTS_TRNFR_ITEMS.BL_SEQ.                                                                                                                                        */
       ,:SHPMTS_TRNFR_ITEMS.BL_ITEM_SEQ              /* IN : Value in Item :SHPMTS_TRNFR_ITEMS.BL_ITEM_SEQ.                                                                                                                                   */
       ,:SHPMTS_TRNFR_ITEMS.VSSL_MFST_DT             /* IN : Value in Item :SHPMTS_TRNFR_ITEMS.VSSL_MFST_DT.                                                                                                                                  */
       ,:SHPMTS_TRNFR_ITEMS.MFST_TYPE                /* IN : Value in Item :SHPMTS_TRNFR_ITEMS.MFST_TYPE.                                                                                                                                     */
       ,:SHPMTS_TRNFR_ITEMS.VSSL_MFST_NBR            /* IN : Value in Item :SHPMTS_TRNFR_ITEMS.VSSL_MFST_NBR.                                                                                                                                 */
       ,:SHPMTS_TRNFR_ITEMS.SRCE_PORT_CD         );  /* IN : Value in Item :SHPMTS_TRNFR_ITEMS.SRCE_PORT_CD.                                                                                                                                  */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('لا يوجد صنف بوليصة بهذا التسلسل..راجع البيانات', 'E', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
    SET_RECORD_PROPERTY(:SYSTEM.TRIGGER_RECORD, 'SHPMTS_TRNFR_ITEMS', STATUS ,                 QUERY_STATUS);
  ELSE
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(78, '<p1> must be entered', 'مسلسل بوليصة,صنف البوليصة' ), 'E', 'OFG', 78);
      Des$Form_errors.RAISE_FAILURE;
  END IF;
END;

/* CGFK$RESET_BLOCK_WHERE_CLAUSE */
/* Resets block where clause */
BEGIN
  IF (CG$SPSS2210_GLOBALS.SHPMTS_TRNFR_ITEMS_WHERE <> 'first_time') THEN
    set_block_property('SHPMTS_TRNFR_ITEMS', DEFAULT_WHERE, CG$SPSS2210_GLOBALS.SHPMTS_TRNFR_ITEMS_WHERE);
    CG$SPSS2210_GLOBALS.SHPMTS_TRNFR_ITEMS_WHERE := 'first_time';
  END IF;
END;
```

#### SHPMTS_TRNFR_ITEMS · PRE-QUERY

- Level: Block · Owner: `SHPMTS_TRNFR_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 91 total / 82 active (non-blank, non-comment)
- Built-ins: FIND_BLOCK, GET_BLOCK_PROPERTY, NAME_IN, SET_BLOCK_PROPERTY
- Program units (form): CG$SPSS2210_GLOBALS
- Library / DB package calls: CG$SPSS2210_GLOBALS.SHPMTS_TRNFR_ITEMS_WHERE, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE

```plsql
BEGIN
	IF  :GLOBAL.EXEC_QRY_NOW = 1 AND :GLOBAL.PRCSD_ITEM_SEQ IS NOT NULL
	THEN
		:SHPMTS_TRNFR_ITEMS.PRCSD_ITEM_SEQ := :GLOBAL.PRCSD_ITEM_SEQ ;
	END IF;
END;
/* CGFK$DEFAULT_WHERE */
/* Add restrictive query on FK items if value(s) entered in non-table items    */
/* and/or if there are items which may contain nulls as valid values.  Code to */
/* restrict the query is added to the default where clause of the block.       */
BEGIN
  DECLARE
    block_id   Block := find_block('SHPMTS_TRNFR_ITEMS');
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
    IF ( CG$SPSS2210_GLOBALS.SHPMTS_TRNFR_ITEMS_WHERE = 'first_time') THEN
      CG$SPSS2210_GLOBALS.SHPMTS_TRNFR_ITEMS_WHERE := get_block_property(block_id, DEFAULT_WHERE);
    END IF;
    def_where := CG$SPSS2210_GLOBALS.SHPMTS_TRNFR_ITEMS_WHERE;

    sub_where := NULL;
    r_string := NAME_IN('SHPMTS_TRNFR_ITEMS.VBI_CNTNR_SEQ');
    IF (r_string IS NOT NULL) THEN
      BEGIN
        IF substr(r_string, 1,1) IN ('<','>','=') THEN
          sub_where := add_and( sub_where ) || '(CNTNR_SEQ '|| r_string || ')';
        ELSIF substr(r_string, 1,1) ='#' THEN
          sub_where := add_and( sub_where ) || '(CNTNR_SEQ '|| substr(r_string,2) || ')';
        ELSIF instr(r_string, '%') <> 0 THEN
          sub_where := add_and( sub_where ) || '(to_char(CNTNR_SEQ) LIKE '''|| r_string || ''')';
        ELSE
          sub_where := add_and( sub_where ) || '(CNTNR_SEQ ='|| r_string || ')';
        END IF;
      END;
    END IF;
    r_string := NAME_IN('SHPMTS_TRNFR_ITEMS.VBI_ACTL_QTY');
    IF (r_string IS NOT NULL) THEN
      BEGIN
        IF substr(r_string, 1,1) IN ('<','>','=') THEN
          sub_where := add_and( sub_where ) || '(ACTL_QTY '|| r_string || ')';
        ELSIF substr(r_string, 1,1) ='#' THEN
          sub_where := add_and( sub_where ) || '(ACTL_QTY '|| substr(r_string,2) || ')';
        ELSIF instr(r_string, '%') <> 0 THEN
          sub_where := add_and( sub_where ) || '(to_char(ACTL_QTY) LIKE '''|| r_string || ''')';
        ELSE
          sub_where := add_and( sub_where ) || '(ACTL_QTY ='|| r_string || ')';
        END IF;
      END;
    END IF;
    r_string := NAME_IN('SHPMTS_TRNFR_ITEMS.VBI_ACTL_WGT');
    IF (r_string IS NOT NULL) THEN
      BEGIN
        IF substr(r_string, 1,1) IN ('<','>','=') THEN
          sub_where := add_and( sub_where ) || '(ACTL_WGT '|| r_string || ')';
        ELSIF substr(r_string, 1,1) ='#' THEN
          sub_where := add_and( sub_where ) || '(ACTL_WGT '|| substr(r_string,2) || ')';
        ELSIF instr(r_string, '%') <> 0 THEN
          sub_where := add_and( sub_where ) || '(to_char(ACTL_WGT) LIKE '''|| r_string || ''')';
        ELSE
          sub_where := add_and( sub_where ) || '(ACTL_WGT ='|| r_string || ')';
        END IF;
      END;
    END IF;
    IF (sub_where IS NOT NULL) THEN
      def_where := add_and( def_where ) || '((SRCE_PORT_CD, nvl(to_char(VSSL_MFST_NBR), ''CG$NULL''), nvl(to_char(MFST_TYPE), ''CG$NULL''), nvl(to_char(VSSL_MFST_DT), ''CG$NULL''), nvl(to_char(BL_ITEM_SEQ), ''CG$NULL''),
          nvl(to_char(BL_SEQ), ''CG$NULL'')) IN '||'(SELECT PORT_CD, nvl(to_char(MFST_NBR), ''CG$NULL''), nvl(to_char(MFST_TYPE), ''CG$NULL''), nvl(to_char(MFST_DT), ''CG$NULL''), nvl(to_char(ITEM_SEQ), ''CG$NULL''), nvl(to_char(BL_SEQ),
          ''CG$NULL'') '||'FROM VSSL_BL_ITEMS WHERE '|| sub_where || '))';
    END IF;

    set_block_property(block_id, DEFAULT_WHERE, def_where);

  EXCEPTION
    WHEN VALUE_ERROR THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(33, 'Query criteria too complex - simplify and re-query'), 'E', 'OFG', 33);
      Des$Form_errors.RAISE_FAILURE;
  END;
END;
```

#### SHPMTS_TRNFR_ITEMS · KEY-HELP

- Level: Block · Owner: `SHPMTS_TRNFR_ITEMS` · Execution hierarchy: default (Override) · Fire in query: true
- Lines: 102 total / 100 active (non-blank, non-comment)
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
END;
```

#### SHPMTS_TRNFR_ITEMS · ON-DELETE

- Level: Block · Owner: `SHPMTS_TRNFR_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 32 total / 26 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): DETACH_BL_ITEMS
- Library / DB package calls: STR.DISPARBMSG

```plsql
DECLARE
	BL_STA NUMBER;
BEGIN
	IF :VYG_STA_CD <> 6
	THEN

	SELECT BL_STA_CD
	INTO BL_STA
	FROM VSSL_BLS
	WHERE PORT_CD = :SHPMTS_TRNFR_MFSTS.SRCE_PORT_CD
	AND MFST_TYPE = 1
	AND MFST_NBR = :SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR
	AND MFST_DT = :SHPMTS_TRNFR_MFSTS.VSSL_MFST_DT
	AND BL_SEQ = :SHPMTS_TRNFR_ITEMS.BL_SEQ;

		IF BL_STA IN (8,21)
		THEN
		DETACH_BL_ITEMS;
		ELSE
		--MESSAGE('لا يمكن فصل هذه البوليصة');
		--MESSAGE('لا يمكن فصل هذه البوليصة');
		STR.DISPARBMSG(18,244,'ERROR');
		END IF;
	ELSE
		RAISE FORM_TRIGGER_FAILURE;
	END IF;

EXCEPTION
	WHEN NO_DATA_FOUND THEN
		RAISE FORM_TRIGGER_FAILURE;

END;
```

#### SHPMTS_TRNFR_ITEMS · ON-INSERT

- Level: Block · Owner: `SHPMTS_TRNFR_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 11 total / 9 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): ATTCH_BL_ITEMS
- Library / DB package calls: STR.DISPARBMSG

```plsql
BEGIN
	IF :VYG_STA_CD <> 6
	THEN
		ATTCH_BL_ITEMS;
	ELSE
		--STR.DISPALERT('لا يمكن اضافة بوالص الى رحلة في هذه الحالة','ERROR');
		STR.DISPARBMSG(18,246,'ERROR');
		--CLEAR_BLOCK(NO_VALIDATE);
		RAISE FORM_TRIGGER_FAILURE;
	END IF;
END;
```

#### SHPMTS_TRNFR_ITEMS · POST-DELETE

- Level: Block · Owner: `SHPMTS_TRNFR_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 9 total / 5 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: SEA_SHPMT.DISABLE_MAFAME

```plsql
BEGIN
  IF :SHPMTS_TRNFR_LETRS.EDI_ACCOUNT_ID IS NOT NULL THEN

		SEA_SHPMT.DISABLE_MAFAME;


 END IF;

END;
```

#### SHPMTS_TRNFR_ITEMS · POST-INSERT

- Level: Block · Owner: `SHPMTS_TRNFR_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 9 total / 5 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: SEA_SHPMT.DISABLE_MAFAME

```plsql
BEGIN
  IF :SHPMTS_TRNFR_LETRS.EDI_ACCOUNT_ID IS NOT NULL THEN

		SEA_SHPMT.DISABLE_MAFAME;


 END IF;

END;
```

#### SHPMTS_TRNFR_ITEMS · PRE-DELETE

- Level: Block · Owner: `SHPMTS_TRNFR_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 11 total / 11 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: ACTIVITY.ADD_ACTIVITY

```plsql
DECLARE
 ACTV_RET BOOLEAN;
 PKEY VARCHAR2(200);
BEGIN
 :GLOBAL.BL_SEQ := :SHPMTS_TRNFR_ITEMS.BL_SEQ;
 PKEY := :SHPMTS_TRNFR_MFSTS.SRCE_PORT_CD || '!' || :SHPMTS_TRNFR_MFSTS.VSSL_MFST_TYPE || '!' || :SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR || '!' || :SHPMTS_TRNFR_MFSTS.VSSL_MFST_DT || '!' || :SHPMTS_TRNFR_ITEMS.BL_SEQ;
 ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,4,33,PKEY);
 IF ACTV_RET = FALSE THEN
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
END;
```

#### SHPMTS_TRNFR_ITEMS · PRE-INSERT

- Level: Block · Owner: `SHPMTS_TRNFR_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 26 total / 20 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): GET_NEXT_TI_SEQ
- Library / DB package calls: ACTIVITY.ADD_ACTIVITY

```plsql
DECLARE
 ACTV_RET BOOLEAN;
 PKEY VARCHAR2(200);
BEGIN

IF :VYG_STA_CD <> 6
THEN

 IF :PARAMETER.P_PORT_TYPE = 2 THEN
  :SHPMTS_TRNFR_ITEMS.DEST_PORT_CD := :PARAMETER.P_CURR_PORT_CD;
 END IF;
:SHPMTS_TRNFR_ITEMS.PRCSD_ITEM_SEQ := GET_NEXT_TI_SEQ;

:SHPMTS_TRNFR_ITEMS.VYG_NBR := :SHPMTS_TRNFR_LETRS.VYG_NBR;
:SHPMTS_TRNFR_ITEMS.VYG_DT :=  :SHPMTS_TRNFR_LETRS.VYG_DT;

 :GLOBAL.BL_SEQ := :SHPMTS_TRNFR_ITEMS.BL_SEQ;

 PKEY := :SHPMTS_TRNFR_MFSTS.SRCE_PORT_CD || '!' || :SHPMTS_TRNFR_MFSTS.VSSL_MFST_TYPE || '!' || :SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR || '!' || :SHPMTS_TRNFR_MFSTS.VSSL_MFST_DT || '!' || :SHPMTS_TRNFR_ITEMS.BL_SEQ;
 ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,4,32,PKEY);
 IF ACTV_RET = FALSE THEN
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
  END IF;

END;
```

#### SHPMTS_TRNFR_ITEMS · WHEN-CREATE-RECORD

- Level: Block · Owner: `SHPMTS_TRNFR_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 7 total / 5 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
	:SHPMTS_TRNFR_ITEMS.VSSL_MFST_NBR := :SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR;
	:SHPMTS_TRNFR_ITEMS.VSSL_MFST_DT := :SHPMTS_TRNFR_MFSTS.VSSL_MFST_DT;
	:SHPMTS_TRNFR_ITEMS.MFST_TYPE := 1;
	--:SHPMTS_TRNFR_ITEMS.VYG_NBR := :SHPMTS_TRNFR_LETRS.VYG_NBR;
	--:SHPMTS_TRNFR_ITEMS.VYG_DT :=  :SHPMTS_TRNFR_LETRS.VYG_DT;
END;
```

#### SHPMTS_TRNFR_ITEMS · WHEN-NEW-BLOCK-INSTANCE

- Level: Block · Owner: `SHPMTS_TRNFR_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 7 total / 4 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): ADJ_FUNS
- Library / DB package calls: –

```plsql
BEGIN
 :GLOBAL.CURSOR_BLOCK := 'SHPMTS_TRNFR_ITEMS';
--:SHPMTS_TRNFR_ITEMS.VYG_NBR := :SHPMTS_TRNFR_LETRS.VYG_NBR;
--:SHPMTS_TRNFR_ITEMS.VYG_DT :=  :SHPMTS_TRNFR_LETRS.VYG_DT;

 ADJ_FUNS;
END;
```

#### SHPMTS_TRNFR_ITEMS · WHEN-NEW-RECORD-INSTANCE

- Level: Block · Owner: `SHPMTS_TRNFR_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 12 total / 11 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
 :GLOBAL.PRCSD_ITEM_SEQ := NULL;
  :GLOBAL.EXEC_QRY_NOW := 0;
:GLOBAL.BL_SEQ := NULL;

IF :SHPMTS_TRNFR_ITEMS.VSSL_MFST_NBR IS NULL
THEN
:SHPMTS_TRNFR_ITEMS.VSSL_MFST_NBR := :SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR;
:SHPMTS_TRNFR_ITEMS.VSSL_MFST_DT := :SHPMTS_TRNFR_MFSTS.VSSL_MFST_DT;
:SHPMTS_TRNFR_ITEMS.MFST_TYPE := 1;
END IF;
END;
```

#### DUMMY · KEY-HELP

- Level: Block · Owner: `DUMMY` · Execution hierarchy: default (Override) · Fire in query: true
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

#### SHPMTS_TRNFR_ITEMS_CNTNR · POST-QUERY

- Level: Block · Owner: `SHPMTS_TRNFR_ITEMS_CNTNR` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 47 total / 42 active (non-blank, non-comment)
- Built-ins: NAME_IN, SET_BLOCK_PROPERTY, SET_RECORD_PROPERTY
- Program units (form): CG$SPSS2210_GLOBALS, CGFK$QRY_SHPMTS_TRNFR_ITEMS_CN
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.PUSH

```plsql
/* CGFK$QRY_LOOKUP_DATA */
/* Query lookup data for the foreign key(s) */
BEGIN
  IF (    name_in('SHPMTS_TRNFR_ITEMS_CNTNR.SRCE_PORT_CD') IS NOT NULL
      OR name_in('SHPMTS_TRNFR_ITEMS_CNTNR.MFST_TYPE') IS NOT NULL
      OR name_in('SHPMTS_TRNFR_ITEMS_CNTNR.VSSL_MFST_NBR') IS NOT NULL
      OR name_in('SHPMTS_TRNFR_ITEMS_CNTNR.VSSL_MFST_DT') IS NOT NULL
      OR name_in('SHPMTS_TRNFR_ITEMS_CNTNR.BL_SEQ') IS NOT NULL
      OR name_in('SHPMTS_TRNFR_ITEMS_CNTNR.BL_ITEM_SEQ') IS NOT NULL) THEN
    BEGIN
      CGFK$QRY_SHPMTS_TRNFR_ITEMS_CN(
        :SHPMTS_TRNFR_ITEMS_CNTNR.L_SHAG_AGNT_ARBC_NAME    /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS_CNTNR.L_SHAG_AGNT_ARBC_NAME.                                                                                                             */
       ,:SHPMTS_TRNFR_ITEMS_CNTNR.L_CNTT_CNTNR_TYPE        /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS_CNTNR.L_CNTT_CNTNR_TYPE.                                                                                                                 */
       ,:SHPMTS_TRNFR_ITEMS_CNTNR.L_VCNTS_SHPG_AGNT_NBR    /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS_CNTNR.L_VCNTS_SHPG_AGNT_NBR.                                                                                                             */
       ,:SHPMTS_TRNFR_ITEMS_CNTNR.L_VCNTS_CNTNR_TYPE_CD    /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS_CNTNR.L_VCNTS_CNTNR_TYPE_CD.                                                                                                             */
       ,:SHPMTS_TRNFR_ITEMS_CNTNR.L_VCNTS_CNTNR_MRK        /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS_CNTNR.L_VCNTS_CNTNR_MRK.                                                                                                                 */
       ,:SHPMTS_TRNFR_ITEMS_CNTNR.L_VB_SHPMT_TYPE_CD       /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS_CNTNR.L_VB_SHPMT_TYPE_CD.                                                                                                                */
       ,:SHPMTS_TRNFR_ITEMS_CNTNR.L_VB_BL_STA_CD           /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS_CNTNR.L_VB_BL_STA_CD.                                                                                                                    */
       ,:SHPMTS_TRNFR_ITEMS_CNTNR.L_VB_DLVRY_PORT_CD       /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS_CNTNR.L_VB_DLVRY_PORT_CD.                                                                                                                */
       ,:SHPMTS_TRNFR_ITEMS_CNTNR.L_VB_BL_NBR              /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS_CNTNR.L_VB_BL_NBR.                                                                                                                       */
       ,:SHPMTS_TRNFR_ITEMS_CNTNR.L_VBI_ITEM_STA_CD        /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS_CNTNR.L_VBI_ITEM_STA_CD.                                                                                                                 */
       ,:SHPMTS_TRNFR_ITEMS_CNTNR.L_VBI_ITEM_MARK          /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS_CNTNR.L_VBI_ITEM_MARK.                                                                                                                   */
       ,:SHPMTS_TRNFR_ITEMS_CNTNR.L_VBI_CNTNR_SEQ          /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS_CNTNR.L_VBI_CNTNR_SEQ.                                                                                                                   */
       ,:SHPMTS_TRNFR_ITEMS_CNTNR.BL_SEQ                   /* IN : Value in Item :SHPMTS_TRNFR_ITEMS_CNTNR.BL_SEQ.                                                                                                                            */
       ,:SHPMTS_TRNFR_ITEMS_CNTNR.BL_ITEM_SEQ              /* IN : Value in Item :SHPMTS_TRNFR_ITEMS_CNTNR.BL_ITEM_SEQ.                                                                                                                       */
       ,:SHPMTS_TRNFR_ITEMS_CNTNR.VSSL_MFST_DT             /* IN : Value in Item :SHPMTS_TRNFR_ITEMS_CNTNR.VSSL_MFST_DT.                                                                                                                      */
       ,:SHPMTS_TRNFR_ITEMS_CNTNR.MFST_TYPE                /* IN : Value in Item :SHPMTS_TRNFR_ITEMS_CNTNR.MFST_TYPE.                                                                                                                         */
       ,:SHPMTS_TRNFR_ITEMS_CNTNR.VSSL_MFST_NBR            /* IN : Value in Item :SHPMTS_TRNFR_ITEMS_CNTNR.VSSL_MFST_NBR.                                                                                                                     */
       ,:SHPMTS_TRNFR_ITEMS_CNTNR.SRCE_PORT_CD         );  /* IN : Value in Item :SHPMTS_TRNFR_ITEMS_CNTNR.SRCE_PORT_CD.                                                                                                                      */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('لا يوجد صنف بوليصة بهذا التسلسل..راجع البيانات', 'E', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
    SET_RECORD_PROPERTY(:SYSTEM.TRIGGER_RECORD, 'SHPMTS_TRNFR_ITEMS_CNTNR', STATUS ,                 QUERY_STATUS);
  END IF;
END;

/* CGFK$RESET_BLOCK_WHERE_CLAUSE */
/* Resets block where clause */
BEGIN
  IF (CG$SPSS2210_GLOBALS.SHPMTS_TRNFR_ITEMS_CNTNR_WHE <> 'first_time') THEN
    set_block_property('SHPMTS_TRNFR_ITEMS_CNTNR', DEFAULT_WHERE, CG$SPSS2210_GLOBALS.SHPMTS_TRNFR_ITEMS_CNTNR_WHE);
    CG$SPSS2210_GLOBALS.SHPMTS_TRNFR_ITEMS_CNTNR_WHE := 'first_time';
  END IF;
END;
```

#### SHPMTS_TRNFR_ITEMS_CNTNR · PRE-QUERY

- Level: Block · Owner: `SHPMTS_TRNFR_ITEMS_CNTNR` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 70 total / 61 active (non-blank, non-comment)
- Built-ins: FIND_BLOCK, GET_BLOCK_PROPERTY, NAME_IN, SET_BLOCK_PROPERTY
- Program units (form): CG$SPSS2210_GLOBALS
- Library / DB package calls: CG$SPSS2210_GLOBALS.SHPMTS_TRNFR_ITEMS_CNTNR_WHE, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE

```plsql
/* CGFK$DEFAULT_WHERE */
/* Add restrictive query on FK items if value(s) entered in non-table items    */
/* and/or if there are items which may contain nulls as valid values.  Code to */
/* restrict the query is added to the default where clause of the block.       */
BEGIN
  DECLARE
    block_id   Block := find_block('SHPMTS_TRNFR_ITEMS_CNTNR');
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
    IF ( CG$SPSS2210_GLOBALS.SHPMTS_TRNFR_ITEMS_CNTNR_WHE = 'first_time') THEN
      CG$SPSS2210_GLOBALS.SHPMTS_TRNFR_ITEMS_CNTNR_WHE := get_block_property(block_id, DEFAULT_WHERE);
    END IF;
    def_where := CG$SPSS2210_GLOBALS.SHPMTS_TRNFR_ITEMS_CNTNR_WHE;

    sub_where := NULL;
    r_string := NAME_IN('SHPMTS_TRNFR_ITEMS_CNTNR.L_VBI_CNTNR_SEQ');
    IF (r_string IS NOT NULL) THEN
      BEGIN
        IF substr(r_string, 1,1) IN ('<','>','=') THEN
          sub_where := add_and( sub_where ) || '(CNTNR_SEQ '|| r_string || ')';
        ELSIF substr(r_string, 1,1) ='#' THEN
          sub_where := add_and( sub_where ) || '(CNTNR_SEQ '|| substr(r_string,2) || ')';
        ELSIF instr(r_string, '%') <> 0 THEN
          sub_where := add_and( sub_where ) || '(to_char(CNTNR_SEQ) LIKE '''|| r_string || ''')';
        ELSE
          sub_where := add_and( sub_where ) || '(CNTNR_SEQ ='|| r_string || ')';
        END IF;
      END;
    END IF;
    r_string := NAME_IN('SHPMTS_TRNFR_ITEMS_CNTNR.L_VBI_ITEM_MARK');
    IF (r_string IS NOT NULL) THEN
      BEGIN
        IF substr(r_string, 1,1) IN ('<','>','=') THEN
          sub_where := add_and( sub_where ) || '(ITEM_MARK '|| r_string || ')';
        ELSIF substr(r_string, 1,1) ='#' THEN
          sub_where := add_and( sub_where ) || '(ITEM_MARK '|| substr(r_string,2) || ')';
        ELSIF instr(r_string, '%') <> 0 THEN
          sub_where := add_and( sub_where ) || '(ITEM_MARK LIKE '''|| replace(r_string,'''','''''') || ''')';
        ELSE
          sub_where := add_and( sub_where ) || '(ITEM_MARK ='''|| replace(r_string,'''','''''') || ''')';
        END IF;
      END;
    END IF;
    IF (sub_where IS NOT NULL) THEN
      def_where := add_and( def_where ) || '((SRCE_PORT_CD, VSSL_MFST_NBR, MFST_TYPE, VSSL_MFST_DT, BL_ITEM_SEQ, BL_SEQ) IN '||'(SELECT PORT_CD, MFST_NBR, MFST_TYPE, MFST_DT, ITEM_SEQ, BL_SEQ '||'FROM VSSL_BL_ITEMS WHERE '|| sub_where ||
          '))';
    END IF;

    set_block_property(block_id, DEFAULT_WHERE, def_where);

  EXCEPTION
    WHEN VALUE_ERROR THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(33, 'Query criteria too complex - simplify and re-query'), 'E', 'OFG', 33);
      Des$Form_errors.RAISE_FAILURE;
  END;
END;
```

#### SHPMTS_TRNFR_ITEMS_CNTNR · ON-ERROR

- Level: Block · Owner: `SHPMTS_TRNFR_ITEMS_CNTNR` · Execution hierarchy: default (Override) · Fire in query: true
- Lines: 67 total / 46 active (non-blank, non-comment)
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


      /* FK - Child record found */
      IF (server_err = 2292) THEN
        IF (err_code = 40510) THEN
          Des$Form_errors.PUSH(server_msg, 'I', 'OFG', 0);
        END IF;
        Des$Form_errors.RAISE_FAILURE;
      END IF;
    END IF;

    IF (err_type = 'FRM' AND
        err_code IN (41105, 41106) ) THEN
      IF (err_code = 41105) THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(35, 'Query of <p1> must be in context of <p2>', 'Shpmts Trnfr Items','مانفيست رحلة نقل بضائع' ), 'E', 'OFG', 35);
      Des$Form_errors.RAISE_FAILURE;
    ELSIF (err_code = 41106) THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(36, 'Insert of <p1> must be in context of <p2>', 'Shpmts Trnfr Items','مانفيست رحلة نقل بضائع' ), 'E', 'OFG', 36);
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

#### SHPMTS_TRNFR_ITEMS_CNTNR · KEY-HELP

- Level: Block · Owner: `SHPMTS_TRNFR_ITEMS_CNTNR` · Execution hierarchy: default (Override) · Fire in query: true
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

#### SHPMTS_TRNFR_ITEMS_CNTNR · KEY-DELREC

- Level: Block · Owner: `SHPMTS_TRNFR_ITEMS_CNTNR` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 50 total / 50 active (non-blank, non-comment)
- Built-ins: EXECUTE_QUERY, GO_BLOCK, COMMIT (DB), RAISE FORM_TRIGGER_FAILURE
- Program units (form): DETACH_SPECIFIC_BL, DSP_TOTALS
- Library / DB package calls: STR.DISPALERT

```plsql
DECLARE
 V_BL_SEQ NUMBER;
 RET NUMBER;
 MESSAGE_LEVEL NUMBER := :SYSTEM.MESSAGE_LEVEL;
 CURSOR CNTNR_BLS(VAR_CNTNR_SEQ IN NUMBER) IS
  SELECT DISTINCT VBI.BL_SEQ FROM VSSL_BL_ITEMS VBI,VSSL_BLS VB,SHPMTS_TRNFR_ITEMS STI
  WHERE VBI.PORT_CD = :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD AND VBI.MFST_TYPE = :SHPMTS_TRNFR_MFSTS.VSSL_MFST_TYPE
  AND VBI.MFST_NBR = :SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR AND VBI.MFST_DT = :SHPMTS_TRNFR_MFSTS.VSSL_MFST_DT
  AND VBI.CNTNR_SEQ = VAR_CNTNR_SEQ AND VBI.PORT_CD = STI.SRCE_PORT_CD AND VBI.MFST_TYPE = STI.MFST_TYPE
  AND VBI.MFST_NBR = STI.VSSL_MFST_NBR AND VBI.MFST_DT = STI.VSSL_MFST_DT
  AND VBI.BL_SEQ = STI.BL_SEQ AND VBI.ITEM_SEQ = STI.BL_ITEM_SEQ
  AND STI.SRCE_PORT_CD = :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD
  AND STI.VYG_MFST_NBR = :SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR
  AND STI.VYG_MFST_DT = :SHPMTS_TRNFR_MFSTS.VYG_MFST_DT
  AND VBI.PORT_CD = VB.PORT_CD AND VBI.MFST_TYPE = VB.MFST_TYPE
  AND VBI.MFST_NBR = VB.MFST_NBR AND VBI.MFST_DT = VB.MFST_DT
  AND VBI.BL_SEQ = VB.BL_SEQ AND NVL(VB.EDI_STA_CD,0) <> 4 AND VB.BL_STA_CD IN (8,21);
BEGIN
 IF :VYG_STA_CD = 6 THEN
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
 IF :SHPMTS_TRNFR_ITEMS_CNTNR.L_VCNTS_CNTNR_MRK IS NOT NULL THEN
  RET := STR.DISPALERT('سيتم فصل جميع البوالص المربوطة على الحاوية','CONFIRM');
  IF RET = ALERT_BUTTON2 THEN
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  IF :SHPMTS_TRNFR_ITEMS_CNTNR.L_VB_SHPMT_TYPE_CD = 1 THEN
   V_BL_SEQ := :SHPMTS_TRNFR_ITEMS_CNTNR.BL_SEQ;
   DETACH_SPECIFIC_BL(:SHPMTS_TRNFR_LETRS.SRCE_PORT_CD,:SHPMTS_TRNFR_MFSTS.VSSL_MFST_TYPE,:SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR,:SHPMTS_TRNFR_MFSTS.VSSL_MFST_DT,V_BL_SEQ);
  ELSE
   FOR I IN CNTNR_BLS(:SHPMTS_TRNFR_ITEMS_CNTNR.L_VBI_CNTNR_SEQ) LOOP
    DETACH_SPECIFIC_BL(:SHPMTS_TRNFR_LETRS.SRCE_PORT_CD,:SHPMTS_TRNFR_MFSTS.VSSL_MFST_TYPE,:SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR,:SHPMTS_TRNFR_MFSTS.VSSL_MFST_DT,I.BL_SEQ);
   END LOOP;
  END IF;
 ELSIF :SHPMTS_TRNFR_ITEMS_CNTNR.L_VBI_ITEM_MARK IS NOT NULL THEN
  RET := STR.DISPALERT('سيتم فصل البوليصة','CONFIRM');
  IF RET = ALERT_BUTTON2 THEN
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  V_BL_SEQ := :SHPMTS_TRNFR_ITEMS_CNTNR.BL_SEQ;
  DETACH_SPECIFIC_BL(:SHPMTS_TRNFR_LETRS.SRCE_PORT_CD,:SHPMTS_TRNFR_MFSTS.VSSL_MFST_TYPE,:SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR,:SHPMTS_TRNFR_MFSTS.VSSL_MFST_DT,V_BL_SEQ);
 END IF;
 :SYSTEM.MESSAGE_LEVEL := 25;
 COMMIT;
 :SYSTEM.MESSAGE_LEVEL := MESSAGE_LEVEL;
 STR.DISPALERT('تم الفصل بنجاح','ERROR');
 GO_BLOCK('SHPMTS_TRNFR_ITEMS_CNTNR');
 EXECUTE_QUERY;
 DSP_TOTALS;
END;
```

#### TRNFR_MTHDS · ON-ERROR

- Level: Block · Owner: `TRNFR_MTHDS` · Execution hierarchy: default (Override)
- Lines: 103 total / 80 active (non-blank, non-comment)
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
        IF (constraint_name = 'TM_STL_FK') THEN
          Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(13, 'This <p1> does not exist', 'رمز المنفذ,Vyg Nbr,تاريخ الرحلة' ), 'E', 'OFG', 13);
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
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(35, 'Query of <p1> must be in context of <p2>', 'وسيلة نقل الشحنة','رحلة نقل بضائع' ), 'E', 'OFG', 35);
      Des$Form_errors.RAISE_FAILURE;
    ELSIF (err_code = 41106) THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(36, 'Insert of <p1> must be in context of <p2>', 'وسيلة نقل الشحنة','رحلة نقل بضائع' ), 'E', 'OFG', 36);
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

#### TRNFR_MTHDS · KEY-HELP

- Level: Block · Owner: `TRNFR_MTHDS` · Execution hierarchy: default (Override) · Fire in query: true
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

#### TRNFR_MTHDS · PRE-INSERT

- Level: Block · Owner: `TRNFR_MTHDS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 14 total / 14 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: –

```plsql
DECLARE
 TEMP NUMBER;
BEGIN
 SELECT MAX(MTHD_SEQ)+1 INTO TEMP
 FROM TRNFR_MTHDS
 WHERE VYG_NBR = :TRNFR_MTHDS.VYG_NBR AND
       VYG_DT = :TRNFR_MTHDS.VYG_DT AND
       SRCE_PORT_CD = :TRNFR_MTHDS.SRCE_PORT_CD;
 IF TEMP IS NOT NULL THEN
  :TRNFR_MTHDS.MTHD_SEQ := TEMP;
 ELSE
  :TRNFR_MTHDS.MTHD_SEQ := 1;
 END IF;
END;
```

#### TRNFR_MTHDS · WHEN-NEW-BLOCK-INSTANCE

- Level: Block · Owner: `TRNFR_MTHDS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 4 total / 4 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): ADJ_FUNS
- Library / DB package calls: –

```plsql
BEGIN
 :GLOBAL.CURSOR_BLOCK := 'TRNFR_MTHDS';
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

#### SHPMTS_TRNFR_LETRS.SRCE_PORT_CD · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_LETRS.SRCE_PORT_CD` · Execution hierarchy: default (Override)
- Lines: 42 total / 39 active (non-blank, non-comment)
- Built-ins: GET_BLOCK_PROPERTY, GET_ITEM_PROPERTY, GET_RECORD_PROPERTY, RAISE FORM_TRIGGER_FAILURE
- Program units (form): DISP_SD_PORTS_LOV
- Library / DB package calls: –

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
DECLARE
	V_DISP_LOV BOOLEAN := FALSE;
BEGIN
IF :SYSTEM.MODE <> 'ENTER-QUERY' THEN
	IF Get_Record_Property(:SYSTEM.CURSOR_RECORD,:SYSTEM.CURSOR_BLOCK,STATUS) IN ('NEW', 'INSERT') THEN
		IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, INSERT_ALLOWED) = 'TRUE' THEN
				IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, ENABLED) = 'TRUE' THEN
					IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, INSERT_ALLOWED) = 'TRUE' THEN
								V_DISP_LOV := TRUE;
					END IF;
				END IF;
		END IF;
	ELSE
		IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, UPDATE_ALLOWED) = 'TRUE'	THEN
				IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, ENABLED) = 'TRUE' THEN
					IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, UPDATE_ALLOWED) = 'TRUE' THEN
								V_DISP_LOV := TRUE;
					END IF;
				END IF;
		END IF;
	END IF;
ELSE
	IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, QUERY_ALLOWED) = 'TRUE' THEN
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

	DISP_SD_PORTS_LOV;
	IF  :GLOBAL.PORT_CD  IS NOT NULL THEN
 			:SHPMTS_TRNFR_LETRS.SRCE_PORT_CD := :GLOBAL.PORT_CD   ;
			:VYG_PORT_NAME := :GLOBAL.PORT_NAME  ;
 	END IF;
END;
```

#### SHPMTS_TRNFR_LETRS.SRCE_PORT_CD · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `SHPMTS_TRNFR_LETRS.SRCE_PORT_CD` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 31 total / 27 active (non-blank, non-comment)
- Built-ins: NAME_IN, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CGFK$CHK_SHPMTS_TRNFR_LETRS2
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE

```plsql
BEGIN
	IF :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD IS NOT NULL
	THEN
		SELECT PORT_NAME
		INTO :VYG_PORT_NAME
		FROM SD_PORTS
		WHERE PORT_CD = :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD
		AND PORT_STATUS = 1;
	END IF;

EXCEPTION
	WHEN NO_DATA_FOUND THEN RAISE FORM_TRIGGER_FAILURE;

END;
/* CGFK$VALDIDATE_FK_OVF */
/* Check that foreign key value exists in referenced table */
BEGIN
  IF (name_in('SHPMTS_TRNFR_LETRS.SRCE_PORT_CD') IS NOT NULL) THEN
    BEGIN
      CGFK$CHK_SHPMTS_TRNFR_LETRS2(
        :SHPMTS_TRNFR_LETRS.VYG_PORT_NAME    /* MOD: Value in Item :SHPMTS_TRNFR_LETRS.VYG_PORT_NAME.                                                                                                                                         */
       ,:SHPMTS_TRNFR_LETRS.SRCE_PORT_CD );  /* IN : Value in Item :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD.                                                                                                                                          */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('رمز جمرك الاصدار غير صحيح', 'E', 'OFG', 0);
        Des$Form_errors.RAISE_FAILURE;
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
END;
```

#### SHPMTS_TRNFR_LETRS.SRCE_PORT_CD2 · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `SHPMTS_TRNFR_LETRS.SRCE_PORT_CD2` · Execution hierarchy: default (Override)
- Lines: 6 total / 4 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGLY$WHEN_BUTTON_PRESSED */
/* Replicate default menu functionality */
BEGIN
  go_item('SHPMTS_TRNFR_LETRS.SRCE_PORT_CD');
  do_key('List_values');
END;
```

#### SHPMTS_TRNFR_LETRS.VYG_PORT_NAME · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_LETRS.VYG_PORT_NAME` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_LETRS.VYG_NBR · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_LETRS.VYG_NBR` · Execution hierarchy: default (Override)
- Lines: 45 total / 42 active (non-blank, non-comment)
- Built-ins: EXECUTE_QUERY, GET_BLOCK_PROPERTY, GET_ITEM_PROPERTY, GET_RECORD_PROPERTY, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CALL_TRNFR_VYGS_LOV
- Library / DB package calls: –

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
DECLARE
	V_DISP_LOV BOOLEAN := FALSE;
BEGIN
IF :SYSTEM.MODE <> 'ENTER-QUERY' THEN
	IF Get_Record_Property(:SYSTEM.CURSOR_RECORD,:SYSTEM.CURSOR_BLOCK,STATUS) IN ('NEW', 'INSERT') THEN
		IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, INSERT_ALLOWED) = 'TRUE' THEN
				IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, ENABLED) = 'TRUE' THEN
					IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, INSERT_ALLOWED) = 'TRUE' THEN
								V_DISP_LOV := TRUE;
					END IF;
				END IF;
		END IF;
	ELSE
		IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, UPDATE_ALLOWED) = 'TRUE'	THEN
				IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, ENABLED) = 'TRUE' THEN
					IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, UPDATE_ALLOWED) = 'TRUE' THEN
								V_DISP_LOV := TRUE;
					END IF;
				END IF;
		END IF;
	END IF;
ELSE
	IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, QUERY_ALLOWED) = 'TRUE' THEN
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
	CALL_TRNFR_VYGS_LOV;
	IF :GLOBAL.VYG_NBR IS NOT NULL
	THEN
      	:SHPMTS_TRNFR_LETRS.VYG_NBR := :GLOBAL.VYG_NBR;
		:SHPMTS_TRNFR_LETRS.VYG_DT := :GLOBAL.VYG_DT;
   		:GLOBAL.EXEC_QRY_NOW := 1;
		EXECUTE_QUERY(NO_VALIDATE);
 	END IF;

END;
```

#### SHPMTS_TRNFR_LETRS.VYG_NBR · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `SHPMTS_TRNFR_LETRS.VYG_NBR` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 63 total / 51 active (non-blank, non-comment)
- Built-ins: GET_BLOCK_PROPERTY, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CALL_TRNFR_VYGS_LOV
- Library / DB package calls: STR.DISPARBMSG

```plsql
DECLARE
	V_COUNT NUMBER;
BEGIN

:global.VYG_NBR := NULL;
:global.VYG_DT := NULL;
IF :SHPMTS_TRNFR_LETRS.VYG_NBR IS NULL
THEN
	 IF GET_BLOCK_PROPERTY('SHPMTS_TRNFR_LETRS',UPDATE_ALLOWED) = 'FALSE' THEN
		RAISE FORM_TRIGGER_FAILURE;
	 END IF;
ELSE
BEGIN

IF :SHPMTS_TRNFR_LETRS.VYG_NBR IS NOT NULL THEN

   SELECT COUNT(VYG_NBR)
   INTO V_COUNT
   FROM SHPMTS_TRNFR_LETRS
   WHERE  SRCE_PORT_CD   = :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD
   AND    VYG_NBR = :SHPMTS_TRNFR_LETRS.VYG_NBR;

 IF V_COUNT = 0
 THEN
	:GLOBAL.FETCH_COUNTER := 0;
	--STR.DISPALERT('لا يوجد رحلة نقل بهذا الرقم..اترك الحقل خالي لتسجيل رحلة جديدة','ERROR');
	STR.DISPARBMSG(18,44,'INFORMATION');
	RAISE FORM_TRIGGER_FAILURE;

 ELSIF V_COUNT > 1
 THEN
   :GLOBAL.FETCH_COUNTER := 1;
   :GLOBAL.SRCE_PORT_CD := :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD;
   :GLOBAL.EXEC_QRY_NOW := 1;
   CALL_TRNFR_VYGS_LOV;

 ELSIF V_COUNT = 1
 THEN
   :GLOBAL.FETCH_COUNTER := 1;
   SELECT VYG_DT INTO :SHPMTS_TRNFR_LETRS.VYG_DT
   FROM SHPMTS_TRNFR_LETRS
   WHERE  SRCE_PORT_CD   = :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD
   AND    VYG_NBR = :SHPMTS_TRNFR_LETRS.VYG_NBR;

   :GLOBAL.SRCE_PORT_CD := :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD;
   :GLOBAL.VYG_NBR := :SHPMTS_TRNFR_LETRS.VYG_NBR;
   :GLOBAL.VYG_DT := :SHPMTS_TRNFR_LETRS.VYG_DT;
   :GLOBAL.EXEC_QRY_NOW := 1;

 END IF;
ELSE
	:GLOBAL.FETCH_COUNTER := 0;
END IF;


END;
END IF;
EXCEPTION
	WHEN NO_DATA_FOUND THEN
		:GLOBAL.FETCH_COUNTER := 0;
		--STR.DISPALERT('لا يوجد رحلة نقل بهذا الرقم..اترك الحقل خالي لتسجيل رحلة جديدة','ERROR');
		STR.DISPARBMSG(18,44,'INFORMATION');
END;
```

#### SHPMTS_TRNFR_LETRS.VYGS_LOV_BUT · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `SHPMTS_TRNFR_LETRS.VYGS_LOV_BUT` · Execution hierarchy: default (Override)
- Lines: 7 total / 5 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
NULL;

BEGIN
  go_item('SHPMTS_TRNFR_LETRS.VYG_NBR');
  do_key('List_values');
END;
```

#### SHPMTS_TRNFR_LETRS.VYG_DT · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_LETRS.VYG_DT` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_LETRS.VYG_DT · KEY-F4

- Level: Item · Owner: `SHPMTS_TRNFR_LETRS.VYG_DT` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_LETRS.VYG_DT · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `SHPMTS_TRNFR_LETRS.VYG_DT` · Execution hierarchy: default (Override)
- Lines: 28 total / 23 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: HIJDATE.HIJ_DATE_DIFF_IN_DAYS, HIJDATE.VALID_HIJ_DATE, STR.DISPARBMSG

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
	IF HIJDATE.Hij_Date_Diff_In_Days(HIJdate.cur_hij_date , :SHPMTS_TRNFR_LETRS.VYG_DT) > 5
	THEN
		--str.dispalert('تاريخ الرحلة لايجب أن يزيد عن تاريخ اليوم الحالى بأكثر من خمسة أيام', 'ERROR');
		STR.DISPARBMSG(18,46,'ERROR');
		RAISE FORM_TRIGGER_FAILURE;
	END IF;
	IF HIJDATE.Hij_Date_Diff_In_Days(:SHPMTS_TRNFR_LETRS.VYG_DT,HIJdate.cur_hij_date) > 60
	THEN
		--str.dispalert('تاريخ الرحلة لايجب أن يقل عن تاريخ اليوم الحالى بأكثر من 60 يوم', 'ERROR');
		STR.DISPARBMSG(18,247,'ERROR');
	END IF;
END;
```

#### SHPMTS_TRNFR_LETRS.VYG_DT · WHEN-NEW-ITEM-INSTANCE

- Level: Item · Owner: `SHPMTS_TRNFR_LETRS.VYG_DT` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 7 total / 6 active (non-blank, non-comment)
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

#### SHPMTS_TRNFR_LETRS.DEST_PORT_CD · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_LETRS.DEST_PORT_CD` · Execution hierarchy: default (Override)
- Lines: 42 total / 39 active (non-blank, non-comment)
- Built-ins: GET_BLOCK_PROPERTY, GET_ITEM_PROPERTY, GET_RECORD_PROPERTY, RAISE FORM_TRIGGER_FAILURE
- Program units (form): DISP_SD_PORTS_LOV
- Library / DB package calls: –

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
DECLARE
	V_DISP_LOV BOOLEAN := FALSE;
BEGIN
IF :SYSTEM.MODE <> 'ENTER-QUERY' THEN
	IF Get_Record_Property(:SYSTEM.CURSOR_RECORD,:SYSTEM.CURSOR_BLOCK,STATUS) IN ('NEW', 'INSERT') THEN
		IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, INSERT_ALLOWED) = 'TRUE' THEN
				IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, ENABLED) = 'TRUE' THEN
					IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, INSERT_ALLOWED) = 'TRUE' THEN
								V_DISP_LOV := TRUE;
					END IF;
				END IF;
		END IF;
	ELSE
		IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, UPDATE_ALLOWED) = 'TRUE'	THEN
				IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, ENABLED) = 'TRUE' THEN
					IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, UPDATE_ALLOWED) = 'TRUE' THEN
								V_DISP_LOV := TRUE;
					END IF;
				END IF;
		END IF;
	END IF;
ELSE
	IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, QUERY_ALLOWED) = 'TRUE' THEN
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

	DISP_SD_PORTS_LOV;
	IF  :GLOBAL.PORT_CD  IS NOT NULL THEN
 			:SHPMTS_TRNFR_LETRS.DEST_PORT_CD := :GLOBAL.PORT_CD;
			:DEST_PORT_NAME := :GLOBAL.PORT_NAME;
 	END IF;
END;
```

#### SHPMTS_TRNFR_LETRS.DEST_PORT_CD · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `SHPMTS_TRNFR_LETRS.DEST_PORT_CD` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 20 total / 18 active (non-blank, non-comment)
- Built-ins: NAME_IN
- Program units (form): CGFK$CHK_SHPMTS_TRNFR_LETRS_TV, DISP_DEST_PORT_NM
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE

```plsql
BEGIN
DISP_DEST_PORT_NM;
END;
/* CGFK$VALDIDATE_FK_OVF */
/* Check that foreign key value exists in referenced table */
BEGIN
  IF (name_in('SHPMTS_TRNFR_LETRS.DEST_PORT_CD') IS NOT NULL) THEN
    BEGIN
      CGFK$CHK_SHPMTS_TRNFR_LETRS_TV(
        :SHPMTS_TRNFR_LETRS.DEST_PORT_NAME    /* MOD: Value in Item :SHPMTS_TRNFR_LETRS.DEST_PORT_NAME.                                                                                                                                       */
       ,:SHPMTS_TRNFR_LETRS.DEST_PORT_CD  );  /* IN : Value in Item :SHPMTS_TRNFR_LETRS.DEST_PORT_CD.                                                                                                                                         */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('رمز جمرك الوصول غير صحيح', 'E', 'OFG', 0);
        Des$Form_errors.RAISE_FAILURE;
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
END;
```

#### SHPMTS_TRNFR_LETRS.DEST_PORT_CD2 · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `SHPMTS_TRNFR_LETRS.DEST_PORT_CD2` · Execution hierarchy: default (Override)
- Lines: 6 total / 4 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGLY$WHEN_BUTTON_PRESSED */
/* Replicate default menu functionality */
BEGIN
  go_item('SHPMTS_TRNFR_LETRS.DEST_PORT_CD');
  do_key('List_values');
END;
```

#### SHPMTS_TRNFR_LETRS.DEST_PORT_NAME · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_LETRS.DEST_PORT_NAME` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_LETRS.TRNF_LETR_NBR · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_LETRS.TRNF_LETR_NBR` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_LETRS.LETR_SUB_NBR · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_LETRS.LETR_SUB_NBR` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_LETRS.TRNF_LETR_DT · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_LETRS.TRNF_LETR_DT` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_LETRS.TRNF_LETR_DT · KEY-F4

- Level: Item · Owner: `SHPMTS_TRNFR_LETRS.TRNF_LETR_DT` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_LETRS.TRNF_LETR_DT · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `SHPMTS_TRNFR_LETRS.TRNF_LETR_DT` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_LETRS.VYG_ARVL_DT · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_LETRS.VYG_ARVL_DT` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_LETRS.VYG_ARVL_DT · KEY-F4

- Level: Item · Owner: `SHPMTS_TRNFR_LETRS.VYG_ARVL_DT` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_LETRS.VYG_ARVL_DT · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `SHPMTS_TRNFR_LETRS.VYG_ARVL_DT` · Execution hierarchy: default (Override)
- Lines: 34 total / 15 active (non-blank, non-comment)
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


BEGIN
/*
	IF HIJDATE.Compare_Hij_Dates( :SHPMTS_TRNFR_LETRS.VYG_ARVL_DT, :SHPMTS_TRNFR_LETRS.VYG_DT)  = -1
	then
		--str.dispalert('تاريخ وصول الرحلة لايجب أن يقل عن تاريخ الرحلة', 'ERROR');
		STR.DISPARBMSG(18,47,'ERROR');
		RAISE FORM_TRIGGER_FAILURE;
	END IF;

	IF HIJDATE.Compare_Hij_Dates( :SHPMTS_TRNFR_LETRS.VYG_UNLD_DT,  :SHPMTS_TRNFR_LETRS.VYG_ARVL_DT)  = -1
	then
		--str.dispalert('تاريخ وصول الرحلة لايجب أن يزيد عن تاريخ تفريغ الرحلة', 'ERROR');
		STR.DISPARBMSG(18,48,'ERROR');
		RAISE FORM_TRIGGER_FAILURE;
	END IF;
*/
null;
END;
```

#### SHPMTS_TRNFR_LETRS.VYG_UNLD_DT · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_LETRS.VYG_UNLD_DT` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_LETRS.VYG_UNLD_DT · KEY-F4

- Level: Item · Owner: `SHPMTS_TRNFR_LETRS.VYG_UNLD_DT` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_LETRS.VYG_UNLD_DT · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `SHPMTS_TRNFR_LETRS.VYG_UNLD_DT` · Execution hierarchy: default (Override)
- Lines: 24 total / 19 active (non-blank, non-comment)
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

BEGIN
	IF HIJDATE.Compare_Hij_Dates( :SHPMTS_TRNFR_LETRS.VYG_ARVL_DT, :SHPMTS_TRNFR_LETRS.VYG_UNLD_DT)  = 1
	THEN
		--str.dispalert(  'تاريخ تفريغ الرحلة  يجب ألا يقل عن تاريخ وصولها ', 'ERROR');
		STR.DISPARBMSG(18,49,'ERROR');
		RAISE FORM_TRIGGER_FAILURE;
	END IF;

END;
```

#### SHPMTS_TRNFR_LETRS.TOT_VYG_MFSTS · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_LETRS.TOT_VYG_MFSTS` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_LETRS.TOT_BLS · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_LETRS.TOT_BLS` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_LETRS.TOT_CNTNRS · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_LETRS.TOT_CNTNRS` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_LETRS.TOT_CHASIH · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_LETRS.TOT_CHASIH` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_LETRS.VYG_STA_CD · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_LETRS.VYG_STA_CD` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_LETRS.EDI_STA_CD · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_LETRS.EDI_STA_CD` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_LETRS.EDI_STA_CD2 · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `SHPMTS_TRNFR_LETRS.EDI_STA_CD2` · Execution hierarchy: default (Override)
- Lines: 6 total / 4 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGLY$WHEN_BUTTON_PRESSED */
/* Replicate default menu functionality */
BEGIN
  go_item('SHPMTS_TRNFR_LETRS.EDI_STA_CD');
  do_key('List_values');
END;
```

#### SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR` · Execution hierarchy: default (Override)
- Lines: 47 total / 43 active (non-blank, non-comment)
- Built-ins: CLEAR_BLOCK, EXECUTE_QUERY, GET_BLOCK_PROPERTY, GET_ITEM_PROPERTY, GET_RECORD_PROPERTY, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CALL_TRNFR_MFSTS_LOV
- Library / DB package calls: –

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
DECLARE
	V_DISP_LOV BOOLEAN := FALSE;
BEGIN
IF :SYSTEM.MODE <> 'ENTER-QUERY' THEN
	IF Get_Record_Property(:SYSTEM.CURSOR_RECORD,:SYSTEM.CURSOR_BLOCK,STATUS) IN ('NEW', 'INSERT') THEN
		IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, INSERT_ALLOWED) = 'TRUE' THEN
				IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, ENABLED) = 'TRUE' THEN
					IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, INSERT_ALLOWED) = 'TRUE' THEN
								V_DISP_LOV := TRUE;
					END IF;
				END IF;
		END IF;
	ELSE
		IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, UPDATE_ALLOWED) = 'TRUE'	THEN
				IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, ENABLED) = 'TRUE' THEN
					IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, UPDATE_ALLOWED) = 'TRUE' THEN
								V_DISP_LOV := TRUE;
					END IF;
				END IF;
		END IF;
	END IF;
ELSE
	IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, QUERY_ALLOWED) = 'TRUE' THEN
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
	CALL_TRNFR_MFSTS_LOV;
	IF :GLOBAL.VYG_MFST_NBR IS NOT NULL
	THEN
      	:SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR := :GLOBAL.VYG_MFST_NBR;
		:SHPMTS_TRNFR_MFSTS.VYG_MFST_DT := :GLOBAL.VYG_MFST_DT;
   		:GLOBAL.EXEC_QRY_NOW := 1;
		CLEAR_BLOCK(NO_VALIDATE);
		EXECUTE_QUERY(NO_VALIDATE);
 	END IF;

END;
```

#### SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 68 total / 56 active (non-blank, non-comment)
- Built-ins: GET_BLOCK_PROPERTY, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CALL_TRNFR_MFSTS_LOV
- Library / DB package calls: STR.DISPARBMSG

```plsql
DECLARE
	V_COUNT NUMBER;
BEGIN
IF :SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR IS NULL
THEN
	--STR.DISPALERT('يجب تسجيل رقم مانفيست النقل','ERROR');
	STR.DISPARBMSG(18,555,'ERROR');
	RAISE FORM_TRIGGER_FAILURE;
ELSE
BEGIN

IF :SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR IS NOT NULL
	AND :SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR IS NULL 	-- NOT TO RAISE LOV WHEN SAVE
THEN

   SELECT COUNT(VYG_MFST_NBR)
   INTO V_COUNT
   FROM SHPMTS_TRNFR_MFSTS
   WHERE  SRCE_PORT_CD   = :SHPMTS_TRNFR_MFSTS.SRCE_PORT_CD
   AND    VYG_MFST_NBR = :SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR
   AND	VYG_NBR = :SHPMTS_TRNFR_LETRS.VYG_NBR
   AND VYG_DT = :SHPMTS_TRNFR_LETRS.VYG_DT;

 IF V_COUNT = 0
 THEN
	:GLOBAL.FETCH_COUNTER := 0;
	IF :SHPMTS_TRNFR_LETRS.VYG_STA_CD=7 THEN -- by hatem to allow add new mfst 8-2-2007
		   NULL;
	ELSIF GET_BLOCK_PROPERTY('SHPMTS_TRNFR_MFSTS',UPDATE_ALLOWED) = 'FALSE' THEN
		RAISE FORM_TRIGGER_FAILURE;
	END IF;


 ELSIF V_COUNT > 1
 THEN
   :GLOBAL.FETCH_COUNTER := 1;
   :GLOBAL.SRCE_PORT_CD := :SHPMTS_TRNFR_MFSTS.SRCE_PORT_CD;
   :GLOBAL.EXEC_QRY_NOW := 1;
   CALL_TRNFR_MFSTS_LOV;

 ELSIF V_COUNT = 1
 THEN
   :GLOBAL.FETCH_COUNTER := 1;
   SELECT VYG_MFST_DT INTO :SHPMTS_TRNFR_MFSTS.VYG_MFST_DT
   FROM SHPMTS_TRNFR_MFSTS
   WHERE  SRCE_PORT_CD   = :SHPMTS_TRNFR_MFSTS.SRCE_PORT_CD
   AND    VYG_MFST_NBR = :SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR
   AND	VYG_NBR = :SHPMTS_TRNFR_LETRS.VYG_NBR
   AND VYG_DT = :SHPMTS_TRNFR_LETRS.VYG_DT;

   :GLOBAL.SRCE_PORT_CD := :SHPMTS_TRNFR_MFSTS.SRCE_PORT_CD;
   :GLOBAL.VYG_MFST_NBR := :SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR;
   :GLOBAL.VYG_MFST_DT := :SHPMTS_TRNFR_MFSTS.VYG_MFST_DT;
   :GLOBAL.EXEC_QRY_NOW := 1;

 END IF;
ELSE
	:GLOBAL.FETCH_COUNTER := 0;
END IF;


END;
END IF;
EXCEPTION
	WHEN NO_DATA_FOUND THEN
		:GLOBAL.FETCH_COUNTER := 0;

END;
```

#### SHPMTS_TRNFR_MFSTS.VYG_MFST_LOV_BUT · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `SHPMTS_TRNFR_MFSTS.VYG_MFST_LOV_BUT` · Execution hierarchy: default (Override)
- Lines: 18 total / 13 active (non-blank, non-comment)
- Built-ins: CLEAR_BLOCK, EXECUTE_QUERY, GO_ITEM
- Program units (form): CALL_TRNFR_MFSTS_LOV
- Library / DB package calls: –

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
NULL;

BEGIN
 go_item('SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR');
  -- do_key('List_values');
CALL_TRNFR_MFSTS_LOV;
	IF :GLOBAL.VYG_MFST_NBR IS NOT NULL
	THEN

      	:SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR := :GLOBAL.VYG_MFST_NBR;
		:SHPMTS_TRNFR_MFSTS.VYG_MFST_DT := :GLOBAL.VYG_MFST_DT;
   		:GLOBAL.EXEC_QRY_NOW := 1;
		clear_block(no_validate);
		EXECUTE_QUERY(NO_VALIDATE);
 	END IF;

END;
```

#### SHPMTS_TRNFR_MFSTS.VYG_MFST_DT · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_MFSTS.VYG_MFST_DT` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_MFSTS.VYG_MFST_DT · KEY-F4

- Level: Item · Owner: `SHPMTS_TRNFR_MFSTS.VYG_MFST_DT` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_MFSTS.VYG_MFST_DT · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `SHPMTS_TRNFR_MFSTS.VYG_MFST_DT` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_MFSTS.VYG_MFST_DT · WHEN-NEW-ITEM-INSTANCE

- Level: Item · Owner: `SHPMTS_TRNFR_MFSTS.VYG_MFST_DT` · Execution hierarchy: default (Override) · Fire in query: false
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

#### SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR` · Execution hierarchy: default (Override)
- Lines: 44 total / 42 active (non-blank, non-comment)
- Built-ins: GET_BLOCK_PROPERTY, GET_ITEM_PROPERTY, GET_RECORD_PROPERTY, SET_ITEM_PROPERTY, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CALL_VSSL_MFSTS_LOV, DISP_MFST_DATA
- Library / DB package calls: –

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
DECLARE
	V_DISP_LOV BOOLEAN := FALSE;
BEGIN
IF :SYSTEM.MODE <> 'ENTER-QUERY' THEN
	IF Get_Record_Property(:SYSTEM.CURSOR_RECORD,:SYSTEM.CURSOR_BLOCK,STATUS) IN ('NEW', 'INSERT') THEN
		IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, INSERT_ALLOWED) = 'TRUE' THEN
				IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, ENABLED) = 'TRUE' THEN
					IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, INSERT_ALLOWED) = 'TRUE' THEN
								V_DISP_LOV := TRUE;
					END IF;
				END IF;
		END IF;
	ELSE
		IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, UPDATE_ALLOWED) = 'TRUE'	THEN
				IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, ENABLED) = 'TRUE' THEN
					IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, UPDATE_ALLOWED) = 'TRUE' THEN
								V_DISP_LOV := TRUE;
					END IF;
				END IF;
		END IF;
	END IF;
ELSE
	IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, QUERY_ALLOWED) = 'TRUE' THEN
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
	CALL_VSSL_MFSTS_LOV;
	IF :GLOBAL.MFST_NBR IS NOT NULL
	THEN
      	:SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR := :GLOBAL.MFST_NBR;
	      :SHPMTS_TRNFR_MFSTS.VSSL_MFST_DT  := :GLOBAL.MFST_DT;
		DISP_MFST_DATA(:SHPMTS_TRNFR_MFSTS.SRCE_PORT_CD);
		SET_ITEM_PROPERTY('SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR',ITEM_IS_VALID,PROPERTY_TRUE);
 	END IF;
END;
```

#### SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 80 total / 66 active (non-blank, non-comment)
- Built-ins: DO_KEY, NAME_IN, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CGFK$CHK_SHPMTS_TRNFR_MFSTS_TV, DISP_MFST_DATA
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.PUSH, STR.DISPARBMSG

```plsql
DECLARE
V_COUNT NUMBER;
BEGIN

IF :SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR IS NULL
THEN
	 RAISE FORM_TRIGGER_FAILURE;
ELSE
BEGIN
   SELECT COUNT(MFST_NBR)
   INTO V_COUNT
   FROM VSSL_MFSTS
   WHERE  PORT_CD   = :SHPMTS_TRNFR_MFSTS.SRCE_PORT_CD
   AND    MFST_NBR =  :SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR
   AND    MFST_TYPE = :SHPMTS_TRNFR_MFSTS.VSSL_MFST_TYPE;

  IF V_COUNT = 0
  THEN
	--STR.DISPALERT('لا يوجد مانفيست باخرة بهذا الرقم..تأكد من البيانات أو استخدم القائمة','ERROR');
	STR.DISPARBMSG(18,51,'ERROR');
	RAISE FORM_TRIGGER_FAILURE;

  ELSIF V_COUNT > 1 --AND :SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR IS NULL
  THEN
  	 --go_item('SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR');
  	do_key('List_values');
  ELSIF V_COUNT = 1
  THEN

   	SELECT MFST_DT
   	INTO :SHPMTS_TRNFR_MFSTS.VSSL_MFST_DT
   	FROM VSSL_MFSTS
  	WHERE  PORT_CD   = :SHPMTS_TRNFR_MFSTS.SRCE_PORT_CD
   	AND    MFST_NBR = :SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR
   	AND    MFST_TYPE = :SHPMTS_TRNFR_MFSTS.VSSL_MFST_TYPE;

	DISP_MFST_DATA(:SHPMTS_TRNFR_MFSTS.SRCE_PORT_CD);

   END IF;
END;

END IF;

EXCEPTION
	WHEN NO_DATA_FOUND THEN
		--STR.DISPALERT('لا يوجد مانفيست باخرة بهذا الرقم..تأكد من البيانات أو استخدم القائمة','ERROR');
		STR.DISPARBMSG(18,51,'ERROR');
		RAISE FORM_TRIGGER_FAILURE;

END;
/* CGFK$VALDIDATE_FK_OVF */
/* Check that foreign key value exists in referenced table */
BEGIN
  IF (    name_in('SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR') IS NOT NULL
      AND name_in('SHPMTS_TRNFR_MFSTS.VSSL_MFST_DT') IS NOT NULL
      AND name_in('SHPMTS_TRNFR_MFSTS.SRCE_PORT_CD') IS NOT NULL
      AND name_in('SHPMTS_TRNFR_MFSTS.VSSL_MFST_TYPE') IS NOT NULL) THEN
    BEGIN
      CGFK$CHK_SHPMTS_TRNFR_MFSTS_TV(
        :SHPMTS_TRNFR_MFSTS.L_SDP2_PORT_NAME    /* MOD: Value in Item :SHPMTS_TRNFR_MFSTS.L_SDP2_PORT_NAME.                                                                                                                                   */
       ,:SHPMTS_TRNFR_MFSTS.VSSL_ARBC_NAME      /* MOD: Value in Item :SHPMTS_TRNFR_MFSTS.VSSL_ARBC_NAME.                                                                                                                                     */
       ,:SHPMTS_TRNFR_MFSTS.AGNT_ARBC_NAME      /* MOD: Value in Item :SHPMTS_TRNFR_MFSTS.AGNT_ARBC_NAME.                                                                                                                                     */
       ,:SHPMTS_TRNFR_MFSTS.VM_UNLD_DT          /* MOD: Value in Item :SHPMTS_TRNFR_MFSTS.VM_UNLD_DT.                                                                                                                                         */
       ,:SHPMTS_TRNFR_MFSTS.VM_ARRVL_DT         /* MOD: Value in Item :SHPMTS_TRNFR_MFSTS.VM_ARRVL_DT.                                                                                                                                        */
       ,:SHPMTS_TRNFR_MFSTS.VM_MFST_STG_CD      /* MOD: Value in Item :SHPMTS_TRNFR_MFSTS.VM_MFST_STG_CD.                                                                                                                                     */
       ,:SHPMTS_TRNFR_MFSTS.VM_VYG_NBR          /* MOD: Value in Item :SHPMTS_TRNFR_MFSTS.VM_VYG_NBR.                                                                                                                                         */
       ,:SHPMTS_TRNFR_MFSTS.VM_SHPG_AGNT_NBR    /* MOD: Value in Item :SHPMTS_TRNFR_MFSTS.VM_SHPG_AGNT_NBR.                                                                                                                                   */
       ,:SHPMTS_TRNFR_MFSTS.VM_SHIP_CD          /* MOD: Value in Item :SHPMTS_TRNFR_MFSTS.VM_SHIP_CD.                                                                                                                                         */
       ,:SHPMTS_TRNFR_MFSTS.SRCE_PORT_CD        /* IN : Value in Item :SHPMTS_TRNFR_MFSTS.SRCE_PORT_CD.                                                                                                                                       */
       ,:SHPMTS_TRNFR_MFSTS.VSSL_MFST_DT        /* IN : Value in Item :SHPMTS_TRNFR_MFSTS.VSSL_MFST_DT.                                                                                                                                       */
       ,:SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR       /* IN : Value in Item :SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR.                                                                                                                                      */
       ,:SHPMTS_TRNFR_MFSTS.VSSL_MFST_TYPE  );  /* IN : Value in Item :SHPMTS_TRNFR_MFSTS.VSSL_MFST_TYPE.                                                                                                                                     */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('مانفيست الباخرة غير موجود', 'W', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
END;
```

#### SHPMTS_TRNFR_MFSTS.VSSL_MFST_LOV_BUT · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `SHPMTS_TRNFR_MFSTS.VSSL_MFST_LOV_BUT` · Execution hierarchy: default (Override)
- Lines: 7 total / 5 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
NULL;

BEGIN
  go_item('SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR');
  do_key('List_values');
END;
```

#### SHPMTS_TRNFR_MFSTS.VSSL_MFST_DT · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `SHPMTS_TRNFR_MFSTS.VSSL_MFST_DT` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_MFSTS.SRCE_PORT_CD · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_MFSTS.SRCE_PORT_CD` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_MFSTS.VM_SHIP_CD · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_MFSTS.VM_SHIP_CD` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_MFSTS.VSSL_ARBC_NAME · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_MFSTS.VSSL_ARBC_NAME` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_MFSTS.VM_SHPG_AGNT_NBR · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_MFSTS.VM_SHPG_AGNT_NBR` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_MFSTS.AGNT_ARBC_NAME · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_MFSTS.AGNT_ARBC_NAME` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_MFSTS.VM_VYG_NBR · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_MFSTS.VM_VYG_NBR` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_MFSTS.MOVE2AGNT · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `SHPMTS_TRNFR_MFSTS.MOVE2AGNT` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 6 total / 6 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): CHNG_VYG_STA
- Library / DB package calls: –

```plsql
BEGIN
	IF CHNG_VYG_STA(1)
	THEN
	:SHPMTS_TRNFR_LETRS.VYG_STA_CD := 1;
	END IF;
END;
```

#### SHPMTS_TRNFR_MFSTS.MOV2CSTMS · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `SHPMTS_TRNFR_MFSTS.MOV2CSTMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 6 total / 6 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): CHNG_VYG_STA
- Library / DB package calls: –

```plsql
BEGIN
	IF CHNG_VYG_STA(2)
	THEN
	:SHPMTS_TRNFR_LETRS.VYG_STA_CD := 2;
	END IF;
END;
```

#### SHPMTS_TRNFR_MFSTS.BACK2AGNT · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `SHPMTS_TRNFR_MFSTS.BACK2AGNT` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 6 total / 6 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): CHNG_VYG_STA
- Library / DB package calls: –

```plsql
BEGIN
	IF CHNG_VYG_STA(3)
	THEN
	:SHPMTS_TRNFR_LETRS.VYG_STA_CD :=3;
	END IF;
END;
```

#### SHPMTS_TRNFR_MFSTS.ACPT_VYG · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `SHPMTS_TRNFR_MFSTS.ACPT_VYG` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 6 total / 6 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): CHNG_VYG_STA
- Library / DB package calls: –

```plsql
BEGIN
	IF CHNG_VYG_STA(4)
	THEN
	:SHPMTS_TRNFR_LETRS.VYG_STA_CD := 4;
	END IF;
END;
```

#### SHPMTS_TRNFR_MFSTS.VM_MFST_STG_CD · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_MFSTS.VM_MFST_STG_CD` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_MFSTS.VM_ARRVL_DT · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `SHPMTS_TRNFR_MFSTS.VM_ARRVL_DT` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_MFSTS.VM_UNLD_DT · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `SHPMTS_TRNFR_MFSTS.VM_UNLD_DT` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_MFSTS.VYG_NBR · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_MFSTS.VYG_NBR` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_MFSTS.VYG_DT · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_MFSTS.VYG_DT` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_MFSTS.VYG_DT · KEY-F4

- Level: Item · Owner: `SHPMTS_TRNFR_MFSTS.VYG_DT` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_MFSTS.VYG_DT · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `SHPMTS_TRNFR_MFSTS.VYG_DT` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_ITEMS.PRCSD_ITEM_SEQ · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_ITEMS.PRCSD_ITEM_SEQ` · Execution hierarchy: default (Override)
- Lines: 45 total / 41 active (non-blank, non-comment)
- Built-ins: EXECUTE_QUERY, GET_BLOCK_PROPERTY, GET_ITEM_PROPERTY, GET_RECORD_PROPERTY, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CALL_TRNFR_ITEMS_LOV
- Library / DB package calls: –

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
DECLARE
	V_DISP_LOV BOOLEAN := FALSE;
BEGIN
IF :SYSTEM.MODE <> 'ENTER-QUERY' THEN
	IF Get_Record_Property(:SYSTEM.CURSOR_RECORD,:SYSTEM.CURSOR_BLOCK,STATUS) IN ('NEW', 'INSERT') THEN
		IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, INSERT_ALLOWED) = 'TRUE' THEN
				IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, ENABLED) = 'TRUE' THEN
					IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, INSERT_ALLOWED) = 'TRUE' THEN
								V_DISP_LOV := TRUE;
					END IF;
				END IF;
		END IF;
	ELSE
		IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, UPDATE_ALLOWED) = 'TRUE'	THEN
				IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, ENABLED) = 'TRUE' THEN
					IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, UPDATE_ALLOWED) = 'TRUE' THEN
								V_DISP_LOV := TRUE;
					END IF;
				END IF;
		END IF;
	END IF;
ELSE
	IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, QUERY_ALLOWED) = 'TRUE' THEN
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


	CALL_TRNFR_ITEMS_LOV;
	IF :GLOBAL.PRCSD_ITEM_SEQ IS NOT NULL
	THEN
      		:SHPMTS_TRNFR_ITEMS.PRCSD_ITEM_SEQ := :GLOBAL.PRCSD_ITEM_SEQ ;
   		:GLOBAL.EXEC_QRY_NOW := 1;
		EXECUTE_QUERY(NO_VALIDATE);
 	END IF;
END;
```

#### SHPMTS_TRNFR_ITEMS.PRCSD_ITEM_SEQ · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `SHPMTS_TRNFR_ITEMS.PRCSD_ITEM_SEQ` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 26 total / 15 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: –

```plsql
DECLARE
 TEMP NUMBER;
BEGIN
/*
 IF :SHPMTS_TRNFR_ITEMS.PRCSD_ITEM_SEQ IS NULL AND GET_BLOCK_PROPERTY('SHPMTS_TRNFR_ITEMS',UPDATE_ALLOWED) = 'FALSE' THEN
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
*/
 SELECT COUNT(1) INTO TEMP FROM DUAL
 WHERE EXISTS
 (SELECT 1 FROM SHPMTS_TRNFR_ITEMS
  WHERE SRCE_PORT_CD = :SHPMTS_TRNFR_ITEMS.SRCE_PORT_CD AND
        VYG_MFST_NBR = :SHPMTS_TRNFR_ITEMS.VYG_MFST_NBR AND
        VYG_MFST_DT = :SHPMTS_TRNFR_ITEMS.VYG_MFST_DT AND
        PRCSD_ITEM_SEQ = :SHPMTS_TRNFR_ITEMS.PRCSD_ITEM_SEQ);

/*
 IF TEMP = 0 AND GET_BLOCK_PROPERTY('SHPMTS_TRNFR_ITEMS',UPDATE_ALLOWED) = 'FALSE' THEN
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
*/
 IF TEMP > 0 THEN
  :GLOBAL.PRCSD_ITEM_SEQ := :SHPMTS_TRNFR_ITEMS.PRCSD_ITEM_SEQ;
  :GLOBAL.EXEC_QRY_NOW := 1;
 END IF;
END;
```

#### SHPMTS_TRNFR_ITEMS.TRNFR_ITEMS_LOV_BUT · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `SHPMTS_TRNFR_ITEMS.TRNFR_ITEMS_LOV_BUT` · Execution hierarchy: default (Override)
- Lines: 15 total / 11 active (non-blank, non-comment)
- Built-ins: EXECUTE_QUERY, GO_ITEM
- Program units (form): CALL_TRNFR_ITEMS_LOV
- Library / DB package calls: –

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
NULL;

BEGIN
  	go_item('SHPMTS_TRNFR_ITEMS.PRCSD_ITEM_SEQ');
  	--do_key('List_values');
CALL_TRNFR_ITEMS_LOV;
	IF :GLOBAL.PRCSD_ITEM_SEQ IS NOT NULL
	THEN
      		:SHPMTS_TRNFR_ITEMS.PRCSD_ITEM_SEQ := :GLOBAL.PRCSD_ITEM_SEQ ;
   		:GLOBAL.EXEC_QRY_NOW := 1;
		EXECUTE_QUERY(NO_VALIDATE);
 	END IF;

END;
```

#### SHPMTS_TRNFR_ITEMS.BL_SEQ · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_ITEMS.BL_SEQ` · Execution hierarchy: default (Override)
- Lines: 40 total / 37 active (non-blank, non-comment)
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
if :SHPMTS_TRNFR_ITEMS.BL_SEQ is null then
	call_mfst_bls_lov;
	end if;

END;
```

#### SHPMTS_TRNFR_ITEMS.BL_SEQ · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `SHPMTS_TRNFR_ITEMS.BL_SEQ` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 48 total / 46 active (non-blank, non-comment)
- Built-ins: NAME_IN
- Program units (form): CGFK$CHK_SHPMTS_TRNFR_ITEMS_ST, CHK_VALID_BL
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.PUSH

```plsql
BEGIN
	CHK_VALID_BL;
END;
/* CGFK$VALDIDATE_FK_OVF */
/* Check that foreign key value exists in referenced table */
BEGIN
  IF (    name_in('SHPMTS_TRNFR_ITEMS.BL_SEQ') IS NOT NULL
      AND name_in('SHPMTS_TRNFR_ITEMS.BL_ITEM_SEQ') IS NOT NULL
      AND name_in('SHPMTS_TRNFR_ITEMS.VSSL_MFST_NBR') IS NOT NULL
      AND name_in('SHPMTS_TRNFR_ITEMS.VSSL_MFST_DT') IS NOT NULL
      AND name_in('SHPMTS_TRNFR_ITEMS.MFST_TYPE') IS NOT NULL
      AND name_in('SHPMTS_TRNFR_ITEMS.SRCE_PORT_CD') IS NOT NULL) THEN
    BEGIN
      CGFK$CHK_SHPMTS_TRNFR_ITEMS_ST(
        :SHPMTS_TRNFR_ITEMS.L_SHAG_AGNT_ARBC_NAME    /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.L_SHAG_AGNT_ARBC_NAME.                                                                                                                         */
       ,:SHPMTS_TRNFR_ITEMS.OWNER_NAME               /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.OWNER_NAME.                                                                                                                                    */
       ,:SHPMTS_TRNFR_ITEMS.VB_DLVRY_PORT_CD         /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.VB_DLVRY_PORT_CD.                                                                                                                              */
       ,:SHPMTS_TRNFR_ITEMS.BL_TOT_KG_WGT            /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.BL_TOT_KG_WGT.                                                                                                                                 */
       ,:SHPMTS_TRNFR_ITEMS.BL_TOT_ITEMS             /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.BL_TOT_ITEMS.                                                                                                                                  */
       ,:SHPMTS_TRNFR_ITEMS.BL_CNTNRS_QTY            /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.BL_CNTNRS_QTY.                                                                                                                                 */
       ,:SHPMTS_TRNFR_ITEMS.VB_SHPG_AGNT_NBR         /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.VB_SHPG_AGNT_NBR.                                                                                                                              */
       ,:SHPMTS_TRNFR_ITEMS.VB_OWNER_NBR             /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.VB_OWNER_NBR.                                                                                                                                  */
       ,:SHPMTS_TRNFR_ITEMS.SHPMT_TYPE_CD            /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.SHPMT_TYPE_CD.                                                                                                                                 */
       ,:SHPMTS_TRNFR_ITEMS.BL_NBR                   /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.BL_NBR.                                                                                                                                        */
       ,:SHPMTS_TRNFR_ITEMS.L_CNTT_CNTNR_TYPE        /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.L_CNTT_CNTNR_TYPE.                                                                                                                             */
       ,:SHPMTS_TRNFR_ITEMS.CNTNR_TYPE_CD            /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.CNTNR_TYPE_CD.                                                                                                                                 */
       ,:SHPMTS_TRNFR_ITEMS.CNTNR_MRK                /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.CNTNR_MRK.                                                                                                                                     */
       ,:SHPMTS_TRNFR_ITEMS.ITEM_MARK                /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.ITEM_MARK.                                                                                                                                     */
       ,:SHPMTS_TRNFR_ITEMS.VBI_ACTL_WGT             /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.VBI_ACTL_WGT.                                                                                                                                  */
       ,:SHPMTS_TRNFR_ITEMS.VBI_ACTL_QTY             /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.VBI_ACTL_QTY.                                                                                                                                  */
       ,:SHPMTS_TRNFR_ITEMS.ITEM_GDS_DESC            /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.ITEM_GDS_DESC.                                                                                                                                 */
       ,:SHPMTS_TRNFR_ITEMS.VBI_GDS_TYPE_CD          /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.VBI_GDS_TYPE_CD.                                                                                                                               */
       ,:SHPMTS_TRNFR_ITEMS.VBI_CNTNR_SEQ            /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.VBI_CNTNR_SEQ.                                                                                                                                 */
       ,:SHPMTS_TRNFR_ITEMS.VBI_EDI_STA_CD           /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.VBI_EDI_STA_CD.                                                                                                                                */
       ,:SHPMTS_TRNFR_ITEMS.BL_SEQ                   /* IN : Value in Item :SHPMTS_TRNFR_ITEMS.BL_SEQ.                                                                                                                                        */
       ,:SHPMTS_TRNFR_ITEMS.BL_ITEM_SEQ              /* IN : Value in Item :SHPMTS_TRNFR_ITEMS.BL_ITEM_SEQ.                                                                                                                                   */
       ,:SHPMTS_TRNFR_ITEMS.VSSL_MFST_DT             /* IN : Value in Item :SHPMTS_TRNFR_ITEMS.VSSL_MFST_DT.                                                                                                                                  */
       ,:SHPMTS_TRNFR_ITEMS.MFST_TYPE                /* IN : Value in Item :SHPMTS_TRNFR_ITEMS.MFST_TYPE.                                                                                                                                     */
       ,:SHPMTS_TRNFR_ITEMS.VSSL_MFST_NBR            /* IN : Value in Item :SHPMTS_TRNFR_ITEMS.VSSL_MFST_NBR.                                                                                                                                 */
       ,:SHPMTS_TRNFR_ITEMS.SRCE_PORT_CD         );  /* IN : Value in Item :SHPMTS_TRNFR_ITEMS.SRCE_PORT_CD.                                                                                                                                  */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('لا يوجد صنف بوليصة بهذا التسلسل..راجع البيانات', 'W', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
END;
```

#### SHPMTS_TRNFR_ITEMS.BL_SEQ · WHEN-NEW-ITEM-INSTANCE

- Level: Item · Owner: `SHPMTS_TRNFR_ITEMS.BL_SEQ` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 11 total / 8 active (non-blank, non-comment)
- Built-ins: CLEAR_BLOCK, EXECUTE_QUERY
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN

 IF :GLOBAL.EXEC_QRY_NOW = 1 THEN
  CLEAR_BLOCK(NO_VALIDATE);
  EXECUTE_QUERY;
  :GLOBAL.PRCSD_ITEM_SEQ := NULL;
  :GLOBAL.EXEC_QRY_NOW := 0;
 END IF;


END;
```

#### SHPMTS_TRNFR_ITEMS.BL_SEQ_LOV_BUT · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `SHPMTS_TRNFR_ITEMS.BL_SEQ_LOV_BUT` · Execution hierarchy: default (Override)
- Lines: 8 total / 6 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): CALL_MFST_BLS_LOV
- Library / DB package calls: –

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
NULL;

BEGIN
	IF :SHPMTS_TRNFR_ITEMS.BL_SEQ IS NULL THEN
	call_mfst_bls_lov;
	END IF;
END;
```

#### SHPMTS_TRNFR_ITEMS.BL_NBR · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_ITEMS.BL_NBR` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_ITEMS.SHPMT_TYPE_CD · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_ITEMS.SHPMT_TYPE_CD` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_ITEMS.VB_OWNER_NBR · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_ITEMS.VB_OWNER_NBR` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_ITEMS.OWNER_NAME · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_ITEMS.OWNER_NAME` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_ITEMS.VB_SHPG_AGNT_NBR · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_ITEMS.VB_SHPG_AGNT_NBR` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_ITEMS.L_SHAG_AGNT_ARBC_NAME · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_ITEMS.L_SHAG_AGNT_ARBC_NAME` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_ITEMS.BL_CNTNRS_QTY · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_ITEMS.BL_CNTNRS_QTY` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_ITEMS.BL_TOT_ITEMS · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_ITEMS.BL_TOT_ITEMS` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_ITEMS.BL_TOT_KG_WGT · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_ITEMS.BL_TOT_KG_WGT` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_ITEMS.BL_ITEM_SEQ · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_ITEMS.BL_ITEM_SEQ` · Execution hierarchy: default (Override)
- Lines: 37 total / 35 active (non-blank, non-comment)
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
CALL_BL_ITEMS_LOV;
END;
```

#### SHPMTS_TRNFR_ITEMS.BL_ITEM_SEQ · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `SHPMTS_TRNFR_ITEMS.BL_ITEM_SEQ` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 45 total / 43 active (non-blank, non-comment)
- Built-ins: NAME_IN
- Program units (form): CGFK$CHK_SHPMTS_TRNFR_ITEMS_ST
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.PUSH

```plsql
/* CGFK$VALDIDATE_FK_OVF */
/* Check that foreign key value exists in referenced table */
BEGIN
  IF (    name_in('SHPMTS_TRNFR_ITEMS.BL_SEQ') IS NOT NULL
      AND name_in('SHPMTS_TRNFR_ITEMS.BL_ITEM_SEQ') IS NOT NULL
      AND name_in('SHPMTS_TRNFR_ITEMS.VSSL_MFST_NBR') IS NOT NULL
      AND name_in('SHPMTS_TRNFR_ITEMS.VSSL_MFST_DT') IS NOT NULL
      AND name_in('SHPMTS_TRNFR_ITEMS.MFST_TYPE') IS NOT NULL
      AND name_in('SHPMTS_TRNFR_ITEMS.SRCE_PORT_CD') IS NOT NULL) THEN
    BEGIN
      CGFK$CHK_SHPMTS_TRNFR_ITEMS_ST(
        :SHPMTS_TRNFR_ITEMS.L_SHAG_AGNT_ARBC_NAME    /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.L_SHAG_AGNT_ARBC_NAME.                                                                                                                         */
       ,:SHPMTS_TRNFR_ITEMS.OWNER_NAME               /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.OWNER_NAME.                                                                                                                                    */
       ,:SHPMTS_TRNFR_ITEMS.VB_DLVRY_PORT_CD         /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.VB_DLVRY_PORT_CD.                                                                                                                              */
       ,:SHPMTS_TRNFR_ITEMS.BL_TOT_KG_WGT            /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.BL_TOT_KG_WGT.                                                                                                                                 */
       ,:SHPMTS_TRNFR_ITEMS.BL_TOT_ITEMS             /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.BL_TOT_ITEMS.                                                                                                                                  */
       ,:SHPMTS_TRNFR_ITEMS.BL_CNTNRS_QTY            /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.BL_CNTNRS_QTY.                                                                                                                                 */
       ,:SHPMTS_TRNFR_ITEMS.VB_SHPG_AGNT_NBR         /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.VB_SHPG_AGNT_NBR.                                                                                                                              */
       ,:SHPMTS_TRNFR_ITEMS.VB_OWNER_NBR             /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.VB_OWNER_NBR.                                                                                                                                  */
       ,:SHPMTS_TRNFR_ITEMS.SHPMT_TYPE_CD            /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.SHPMT_TYPE_CD.                                                                                                                                 */
       ,:SHPMTS_TRNFR_ITEMS.BL_NBR                   /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.BL_NBR.                                                                                                                                        */
       ,:SHPMTS_TRNFR_ITEMS.L_CNTT_CNTNR_TYPE        /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.L_CNTT_CNTNR_TYPE.                                                                                                                             */
       ,:SHPMTS_TRNFR_ITEMS.CNTNR_TYPE_CD            /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.CNTNR_TYPE_CD.                                                                                                                                 */
       ,:SHPMTS_TRNFR_ITEMS.CNTNR_MRK                /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.CNTNR_MRK.                                                                                                                                     */
       ,:SHPMTS_TRNFR_ITEMS.ITEM_MARK                /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.ITEM_MARK.                                                                                                                                     */
       ,:SHPMTS_TRNFR_ITEMS.VBI_ACTL_WGT             /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.VBI_ACTL_WGT.                                                                                                                                  */
       ,:SHPMTS_TRNFR_ITEMS.VBI_ACTL_QTY             /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.VBI_ACTL_QTY.                                                                                                                                  */
       ,:SHPMTS_TRNFR_ITEMS.ITEM_GDS_DESC            /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.ITEM_GDS_DESC.                                                                                                                                 */
       ,:SHPMTS_TRNFR_ITEMS.VBI_GDS_TYPE_CD          /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.VBI_GDS_TYPE_CD.                                                                                                                               */
       ,:SHPMTS_TRNFR_ITEMS.VBI_CNTNR_SEQ            /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.VBI_CNTNR_SEQ.                                                                                                                                 */
       ,:SHPMTS_TRNFR_ITEMS.VBI_EDI_STA_CD           /* MOD: Value in Item :SHPMTS_TRNFR_ITEMS.VBI_EDI_STA_CD.                                                                                                                                */
       ,:SHPMTS_TRNFR_ITEMS.BL_SEQ                   /* IN : Value in Item :SHPMTS_TRNFR_ITEMS.BL_SEQ.                                                                                                                                        */
       ,:SHPMTS_TRNFR_ITEMS.BL_ITEM_SEQ              /* IN : Value in Item :SHPMTS_TRNFR_ITEMS.BL_ITEM_SEQ.                                                                                                                                   */
       ,:SHPMTS_TRNFR_ITEMS.VSSL_MFST_DT             /* IN : Value in Item :SHPMTS_TRNFR_ITEMS.VSSL_MFST_DT.                                                                                                                                  */
       ,:SHPMTS_TRNFR_ITEMS.MFST_TYPE                /* IN : Value in Item :SHPMTS_TRNFR_ITEMS.MFST_TYPE.                                                                                                                                     */
       ,:SHPMTS_TRNFR_ITEMS.VSSL_MFST_NBR            /* IN : Value in Item :SHPMTS_TRNFR_ITEMS.VSSL_MFST_NBR.                                                                                                                                 */
       ,:SHPMTS_TRNFR_ITEMS.SRCE_PORT_CD         );  /* IN : Value in Item :SHPMTS_TRNFR_ITEMS.SRCE_PORT_CD.                                                                                                                                  */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('لا يوجد صنف بوليصة بهذا التسلسل..راجع البيانات', 'W', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
END;
```

#### SHPMTS_TRNFR_ITEMS.BL_ITEMS_LOV_BUT · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `SHPMTS_TRNFR_ITEMS.BL_ITEMS_LOV_BUT` · Execution hierarchy: default (Override)
- Lines: 6 total / 4 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): CALL_BL_ITEMS_LOV
- Library / DB package calls: –

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
NULL;

BEGIN
CALL_BL_ITEMS_LOV;
END;
```

#### SHPMTS_TRNFR_ITEMS.VBI_EDI_STA_CD · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_ITEMS.VBI_EDI_STA_CD` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_ITEMS.VBI_CNTNR_SEQ · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_ITEMS.VBI_CNTNR_SEQ` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_ITEMS.CNTNR_MRK · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_ITEMS.CNTNR_MRK` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_ITEMS.CNTNR_TYPE_CD · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_ITEMS.CNTNR_TYPE_CD` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_ITEMS.L_CNTT_CNTNR_TYPE · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_ITEMS.L_CNTT_CNTNR_TYPE` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_ITEMS.VBI_GDS_TYPE_CD · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_ITEMS.VBI_GDS_TYPE_CD` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_ITEMS.VB_DLVRY_PORT_CD · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_ITEMS.VB_DLVRY_PORT_CD` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_ITEMS.ITEM_GDS_DESC · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_ITEMS.ITEM_GDS_DESC` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_ITEMS.VBI_ACTL_QTY · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_ITEMS.VBI_ACTL_QTY` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_ITEMS.VBI_ACTL_WGT · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_ITEMS.VBI_ACTL_WGT` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_ITEMS.ITEM_MARK · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_ITEMS.ITEM_MARK` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_ITEMS.UB_VYG_NBR · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_ITEMS.UB_VYG_NBR` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_ITEMS.UB_VYG_DT · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_ITEMS.UB_VYG_DT` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_ITEMS.UB_VYG_MFST_NBR · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_ITEMS.UB_VYG_MFST_NBR` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_ITEMS.UB_VYG_MFST_DT · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_ITEMS.UB_VYG_MFST_DT` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_ITEMS.TRNFR_QTY · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_ITEMS.TRNFR_QTY` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_ITEMS.TRNFR_WT · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_ITEMS.TRNFR_WT` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_ITEMS.VYG_MFST_NBR · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_ITEMS.VYG_MFST_NBR` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_ITEMS.VYG_MFST_DT · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_ITEMS.VYG_MFST_DT` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_ITEMS.VYG_MFST_DT · KEY-F4

- Level: Item · Owner: `SHPMTS_TRNFR_ITEMS.VYG_MFST_DT` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_ITEMS.VYG_MFST_DT · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `SHPMTS_TRNFR_ITEMS.VYG_MFST_DT` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_ITEMS.VSSL_MFST_NBR · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_ITEMS.VSSL_MFST_NBR` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_ITEMS.VSSL_MFST_DT · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_ITEMS.VSSL_MFST_DT` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_ITEMS.VSSL_MFST_DT · KEY-F4

- Level: Item · Owner: `SHPMTS_TRNFR_ITEMS.VSSL_MFST_DT` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_ITEMS.VSSL_MFST_DT · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `SHPMTS_TRNFR_ITEMS.VSSL_MFST_DT` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_ITEMS.MFST_TYPE · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_ITEMS.MFST_TYPE` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_ITEMS.MFST_TYPE2 · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `SHPMTS_TRNFR_ITEMS.MFST_TYPE2` · Execution hierarchy: default (Override)
- Lines: 6 total / 4 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGLY$WHEN_BUTTON_PRESSED */
/* Replicate default menu functionality */
BEGIN
  go_item('SHPMTS_TRNFR_ITEMS.MFST_TYPE');
  do_key('List_values');
END;
```

#### SHPMTS_TRNFR_ITEMS.VYG_NBR · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_ITEMS.VYG_NBR` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_ITEMS.VYG_DT · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_ITEMS.VYG_DT` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_ITEMS.VYG_DT · KEY-F4

- Level: Item · Owner: `SHPMTS_TRNFR_ITEMS.VYG_DT` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_ITEMS.VYG_DT · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `SHPMTS_TRNFR_ITEMS.VYG_DT` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_ITEMS.SRCE_PORT_CD · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_ITEMS.SRCE_PORT_CD` · Execution hierarchy: default (Override)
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

#### DUMMY.VAR_CNTNR_MRK · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `DUMMY.VAR_CNTNR_MRK` · Execution hierarchy: default (Override)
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

#### DUMMY.VAR_CNTNR_MRK · KEY-LISTVAL

- Level: Item · Owner: `DUMMY.VAR_CNTNR_MRK` · Execution hierarchy: default (Override)
- Lines: 78 total / 69 active (non-blank, non-comment)
- Built-ins: ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, GET_BLOCK_PROPERTY, GET_ITEM_PROPERTY, GET_PARAMETER_LIST, GET_RECORD_PROPERTY, ID_NULL, RAISE FORM_TRIGGER_FAILURE
- Program units (form): ATTACH_BLS_AND_CNTNRS
- Library / DB package calls: STR.DISPALERT, STR.DISPARBMSG

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
DECLARE
	V_DISP_LOV BOOLEAN := FALSE;
BEGIN
IF :SYSTEM.MODE <> 'ENTER-QUERY' THEN
	IF Get_Record_Property(:SYSTEM.CURSOR_RECORD,:SYSTEM.CURSOR_BLOCK,STATUS) IN ('NEW', 'INSERT') THEN
		IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, INSERT_ALLOWED) = 'TRUE' THEN
				IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, ENABLED) = 'TRUE' THEN
					IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, INSERT_ALLOWED) = 'TRUE' THEN
								V_DISP_LOV := TRUE;
					END IF;
				END IF;
		END IF;
	ELSE
		IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, UPDATE_ALLOWED) = 'TRUE'	THEN
				IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, ENABLED) = 'TRUE' THEN
					IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, UPDATE_ALLOWED) = 'TRUE' THEN
								V_DISP_LOV := TRUE;
					END IF;
				END IF;
		END IF;
	END IF;
ELSE
	IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, QUERY_ALLOWED) = 'TRUE' THEN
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
 RET NUMBER;
 PL_ID PARAMLIST;
 STR_SQL VARCHAR2(10000);
BEGIN
 IF :VYG_STA_CD = 6 THEN
  STR.DISPARBMSG(18,246,'ERROR');
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
 PL_ID := GET_PARAMETER_LIST('VYG_CNTNRS');
 IF ID_NULL(PL_ID) THEN
  PL_ID := CREATE_PARAMETER_LIST('VYG_CNTNRS');
  IF ID_NULL(PL_ID) THEN
   RET := STR.DISPALERT('Error creating parameter list VYG_CNTNRS','SYSTEM_ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;

  ADD_PARAMETER(PL_ID,'WINDOW_TITLE',TEXT_PARAMETER,'قائمة الحاويات المعدة لنقلها على رحلة لمانفيست باخرة معين');
  ADD_PARAMETER(PL_ID,'WINDOW_WIDTH',TEXT_PARAMETER,7.5);
  ADD_PARAMETER(PL_ID,'ROW_COUNT',TEXT_PARAMETER,10);
  ADD_PARAMETER(PL_ID,'WINDOW_X_POS', TEXT_PARAMETER,.5);
  ADD_PARAMETER(PL_ID,'WINDOW_Y_POS', TEXT_PARAMETER,1.0);
  ADD_PARAMETER(PL_ID,'P_PORT_CD',TEXT_PARAMETER,:SHPMTS_TRNFR_LETRS.SRCE_PORT_CD);
  ADD_PARAMETER(PL_ID,'P_MFST_TYPE',TEXT_PARAMETER,:SHPMTS_TRNFR_MFSTS.VSSL_MFST_TYPE);
  ADD_PARAMETER(PL_ID,'P_MFST_NBR',TEXT_PARAMETER,:SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR);
  ADD_PARAMETER(PL_ID,'P_MFST_DT',TEXT_PARAMETER,:SHPMTS_TRNFR_MFSTS.VSSL_MFST_DT);
  ADD_PARAMETER(PL_ID,'P_ITEM_STA_CD',TEXT_PARAMETER,1);
  ADD_PARAMETER(PL_ID,'P_DLVRY_PORT_CD',TEXT_PARAMETER,:SHPMTS_TRNFR_LETRS.DEST_PORT_CD);

  CALL_FORM('LOV_CNTNRS_MULTI_SEL.FMX',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID);

  DESTROY_PARAMETER_LIST(PL_ID);

  IF :GLOBAL.SELECTED_BLS IS NOT NULL OR :GLOBAL.SELECTED_CNTNRS IS NOT NULL THEN
   --IF :GLOBAL.SELECTED_CNTNRS IS NOT NULL THEN
    --STR.DISPALERT('سيتم إضافة جميع البوالص المربوطة على الحاويات المختارة إلى الرحلة','INFORMATION');
   --END IF;
   ATTACH_BLS_AND_CNTNRS;
  END IF;
 ELSE
  RET := STR.DISPALERT('Parameter list VYG_CNTNRS already EXISTS!','INFORMATION');
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
END;
```

#### DUMMY.VAR_CNTNR_MRK · KEY-NEXT-ITEM

- Level: Item · Owner: `DUMMY.VAR_CNTNR_MRK` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 49 total / 48 active (non-blank, non-comment)
- Built-ins: EXECUTE_QUERY, GO_BLOCK, COMMIT (DB), RAISE FORM_TRIGGER_FAILURE
- Program units (form): ATTACH_SPECIFIC_BILL, DSP_TOTALS, GET_CNTNR_ATTACHED_VYG_MSG
- Library / DB package calls: STR.DISPALERT, STR.DISPARBMSG

```plsql
DECLARE
V_CNTNR_SEQ NUMBER;
 MESSAGE_LEVEL NUMBER := :SYSTEM.MESSAGE_LEVEL;
 CURSOR CNTNR_BLS(VAR_CNTNR_SEQ IN NUMBER) IS
  SELECT DISTINCT VBI.BL_SEQ FROM VSSL_BL_ITEMS VBI,VSSL_BLS VB
  WHERE VBI.PORT_CD = :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD AND VBI.MFST_TYPE = :SHPMTS_TRNFR_MFSTS.VSSL_MFST_TYPE
  AND VBI.MFST_NBR = :SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR AND VBI.MFST_DT = :SHPMTS_TRNFR_MFSTS.VSSL_MFST_DT
  AND VBI.CNTNR_SEQ = VAR_CNTNR_SEQ AND VBI.ITEM_STA_CD = 1
  AND VBI.PORT_CD = VB.PORT_CD AND VBI.MFST_TYPE = VB.MFST_TYPE
  AND VBI.MFST_NBR = VB.MFST_NBR AND VBI.MFST_DT = VB.MFST_DT
  AND VBI.BL_SEQ = VB.BL_SEQ AND VB.DLVRY_PORT_CD = :SHPMTS_TRNFR_LETRS.DEST_PORT_CD
  AND VB.STRG_LOC_CD = 0 AND VB.BL_STG_CD = 5 AND VB.PNLTY_STA <> 2
  AND NVL(VB.EDI_STA_CD,0) <> 4;
 BLS_FOUND BOOLEAN := FALSE;
BEGIN
 IF :VYG_STA_CD = 6 THEN
  STR.DISPARBMSG(18,246,'ERROR');
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
 BEGIN
  SELECT CNTNR_SEQ INTO V_CNTNR_SEQ
  FROM VSSL_CNTNRS
  WHERE PORT_CD = :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD AND MFST_TYPE = :SHPMTS_TRNFR_MFSTS.VSSL_MFST_TYPE
  AND MFST_NBR = :SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR AND MFST_DT = :SHPMTS_TRNFR_MFSTS.VSSL_MFST_DT
  AND CNTNR_MRK = :DUMMY.VAR_CNTNR_MRK;
 EXCEPTION
  WHEN NO_DATA_FOUND THEN
   STR.DISPALERT('لا يوجد حاوية بهذه العلامة على المانفيست المعروض','ERROR');
   RAISE FORM_TRIGGER_FAILURE;
 END;

 FOR I IN CNTNR_BLS(V_CNTNR_SEQ) LOOP
  ATTACH_SPECIFIC_BILL(:SHPMTS_TRNFR_LETRS.SRCE_PORT_CD,:SHPMTS_TRNFR_MFSTS.VSSL_MFST_TYPE,:SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR,:SHPMTS_TRNFR_MFSTS.VSSL_MFST_DT,I.BL_SEQ);
  BLS_FOUND := TRUE;
 END LOOP;
 IF BLS_FOUND THEN
  :SYSTEM.MESSAGE_LEVEL := 25;
  COMMIT;
  :SYSTEM.MESSAGE_LEVEL := MESSAGE_LEVEL;
  STR.DISPALERT('تم إضافة جميع البوالص المربوطة على الحاوية إلى الرحلة بنجاح','INFORMATION');
  GO_BLOCK('SHPMTS_TRNFR_ITEMS_CNTNR');
  EXECUTE_QUERY;
  DSP_TOTALS;
 ELSIF GET_CNTNR_ATTACHED_VYG_MSG(:SHPMTS_TRNFR_LETRS.SRCE_PORT_CD,:SHPMTS_TRNFR_MFSTS.VSSL_MFST_TYPE,:SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR,:SHPMTS_TRNFR_MFSTS.VSSL_MFST_DT,V_CNTNR_SEQ) THEN
        NULL; --IF CNTNR IS ATTACHED TO VYG DISPALAY VYG INFORMATION AND DO NOTHING
 ELSE
  STR.DISPALERT('لا يوجد بوالص يمكن نقلها على الرحلة على هذه الحاوية','ERROR');
 END IF;
END;
```

#### DUMMY.LOV_BUT · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `DUMMY.LOV_BUT` · Execution hierarchy: default (Override)
- Lines: 7 total / 5 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
NULL;

BEGIN
 GO_ITEM('DUMMY.VAR_CNTNR_MRK');
 DO_KEY('LIST_VALUES');
END;
```

#### SHPMTS_TRNFR_ITEMS_CNTNR.L_VCNTS_CNTNR_MRK · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_ITEMS_CNTNR.L_VCNTS_CNTNR_MRK` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_ITEMS_CNTNR.L_VBI_ITEM_MARK · KEY-LISTVAL

- Level: Item · Owner: `SHPMTS_TRNFR_ITEMS_CNTNR.L_VBI_ITEM_MARK` · Execution hierarchy: default (Override)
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

#### SHPMTS_TRNFR_ITEMS_CNTNR.MFST_TYPE2 · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `SHPMTS_TRNFR_ITEMS_CNTNR.MFST_TYPE2` · Execution hierarchy: default (Override) · Fire in query: true
- Lines: 6 total / 4 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGLY$WHEN_BUTTON_PRESSED */
/* Replicate default menu functionality */
BEGIN
  go_item('SHPMTS_TRNFR_ITEMS_CNTNR.MFST_TYPE');
  do_key('List_values');
END;
```

#### TRNFR_MTHDS.VYG_NBR · KEY-LISTVAL

- Level: Item · Owner: `TRNFR_MTHDS.VYG_NBR` · Execution hierarchy: default (Override)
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

#### TRNFR_MTHDS.SRCE_PORT_CD · KEY-LISTVAL

- Level: Item · Owner: `TRNFR_MTHDS.SRCE_PORT_CD` · Execution hierarchy: default (Override)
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

#### TRNFR_MTHDS.MTHD_SEQ · KEY-LISTVAL

- Level: Item · Owner: `TRNFR_MTHDS.MTHD_SEQ` · Execution hierarchy: default (Override)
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

#### TRNFR_MTHDS.MTHD_MRK_NBR · KEY-LISTVAL

- Level: Item · Owner: `TRNFR_MTHDS.MTHD_MRK_NBR` · Execution hierarchy: default (Override)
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

#### TRNFR_MTHDS.LETR_NBR · KEY-LISTVAL

- Level: Item · Owner: `TRNFR_MTHDS.LETR_NBR` · Execution hierarchy: default (Override)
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

#### TRNFR_MTHDS.LETR_DATE · KEY-LISTVAL

- Level: Item · Owner: `TRNFR_MTHDS.LETR_DATE` · Execution hierarchy: default (Override)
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

#### TRNFR_MTHDS.LETR_DATE · KEY-F4

- Level: Item · Owner: `TRNFR_MTHDS.LETR_DATE` · Execution hierarchy: default (Override)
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

#### TRNFR_MTHDS.LETR_DATE · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `TRNFR_MTHDS.LETR_DATE` · Execution hierarchy: default (Override)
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

#### TRNFR_MTHDS.DRIVER_NAME · KEY-LISTVAL

- Level: Item · Owner: `TRNFR_MTHDS.DRIVER_NAME` · Execution hierarchy: default (Override)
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

#### TRNFR_MTHDS.GUARD_NAME · KEY-LISTVAL

- Level: Item · Owner: `TRNFR_MTHDS.GUARD_NAME` · Execution hierarchy: default (Override)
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

#### TRNFR_MTHDS.REMARKS · KEY-LISTVAL

- Level: Item · Owner: `TRNFR_MTHDS.REMARKS` · Execution hierarchy: default (Override)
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
| CGDV$SHPMTS_TRNFR_ITEMS_CNTNR_ | Valid values for نوع المانفيست | CGDV$MFST_TYPES | RV_LOW_VALUE → SHPMTS_TRNFR_ITEMS_CNTNR.MFST_TYPE | SHPMTS_TRNFR_ITEMS_CNTNR.MFST_TYPE | not in XML (item property `ValidateFromList` absent → default/OLB) | default/OLB |
| CGFK$SHPMTS_TRNFR_ITEMS_CNTNR_ | Valid values for م. | CGFK$SHPMTS_TRNFR_ITEMS_CNTNR_ | L_VBI_CNTNR_SEQ → SHPMTS_TRNFR_ITEMS_CNTNR.L_VBI_CNTNR_SEQ; L_VCNTS_CNTNR_MRK → SHPMTS_TRNFR_ITEMS_CNTNR.L_VCNTS_CNTNR_MRK; L_CNTT_CNTNR_TYPE → SHPMTS_TRNFR_ITEMS_CNTNR.L_CNTT_CNTNR_TYPE; L_VB_BL_NBR → SHPMTS_TRNFR_ITEMS_CNTNR.L_VB_BL_NBR; L_SHAG_AGNT_ARBC_NAME → SHPMTS_TRNFR_ITEMS_CNTNR.L_SHAG_AGNT_ARBC_NAME; L_VBI_ITEM_MARK → SHPMTS_TRNFR_ITEMS_CNTNR.L_VBI_ITEM_MARK | SHPMTS_TRNFR_ITEMS_CNTNR.L_VBI_CNTNR_SEQ | not in XML (item property `ValidateFromList` absent → default/OLB) | default/OLB |
| CGFK$SHPMTS_TRNFR_MFSTS_VSSL_M | Valid values for مانفيست الباخرة | CGFK$SHPMTS_TRNFR_MFSTS_VSSL_M | L_SDP2_PORT_NAME → SHPMTS_TRNFR_MFSTS.L_SDP2_PORT_NAME; VSSL_MFST_NBR → SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR | SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR | not in XML (item property `ValidateFromList` absent → default/OLB) | default/OLB |
| CGFK$SHPMTS_TRNFR_LETRS_SRCE_P | Valid values for جمرك الاصدار | CGFK$SHPMTS_TRNFR_LETRS_SRCE_P | SRCE_PORT_CD → SHPMTS_TRNFR_LETRS.SRCE_PORT_CD; VYG_PORT_NAME → SHPMTS_TRNFR_LETRS.VYG_PORT_NAME | SHPMTS_TRNFR_LETRS.SRCE_PORT_CD | not in XML (item property `ValidateFromList` absent → default/OLB) | default/OLB |
| CGFK$SHPMTS_TRNFR_LETRS_DEST_P | Valid values for جمرك وصول | CGFK$SHPMTS_TRNFR_LETRS_DEST_P | DEST_PORT_CD → SHPMTS_TRNFR_LETRS.DEST_PORT_CD; DEST_PORT_NAME → SHPMTS_TRNFR_LETRS.DEST_PORT_NAME | SHPMTS_TRNFR_LETRS.DEST_PORT_CD | not in XML (item property `ValidateFromList` absent → default/OLB) | default/OLB |
| CGDV$SHPMTS_TRNFR_ITEMS_MFST_T | Valid values for Mfst Type | CGDV$MFST_TYPES | RV_LOW_VALUE → SHPMTS_TRNFR_ITEMS.MFST_TYPE | SHPMTS_TRNFR_ITEMS.MFST_TYPE | not in XML (item property `ValidateFromList` absent → default/OLB) | default/OLB |
| CGDV$SHPMTS_TRNFR_LETRS_EDI_ST | Valid values for Edi Sta Cd | CGDV$EDI_STAUS_CODES | RV_LOW_VALUE → SHPMTS_TRNFR_LETRS.EDI_STA_CD | SHPMTS_TRNFR_LETRS.EDI_STA_CD | not in XML (item property `ValidateFromList` absent → default/OLB) | default/OLB |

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
- Static values: {"Index": "1", "Value": "CG$M_TAB_1_PAGE_1"}; {"Index": "2", "Value": "CG$M_TAB_1_PAGE_2"}; {"Index": "3", "Value": "CG$M_TAB_1_PAGE_3"}; {"Index": "4", "Value": "CG$M_TAB_1_PAGE_4"}; {"Index": "1", "Value": "CG$M_TAB_1"}; {"Index": "2", "Value": "CG$M_TAB_1"}; {"Index": "3", "Value": "CG$M_TAB_1"}; {"Index": "4", "Value": "CG$M_TAB_1"}; {"Index": "1", "Value": "CG$PAGE_1"}; {"Index": "2", "Value": "CG$PAGE_1"}; {"Index": "3", "Value": "CG$PAGE_1"}; {"Index": "4", "Value": "CG$PAGE_1"}; {"Index": "1", "Value": "CGSO$WINDOW_1"}; {"Index": "2", "Value": "CGSO$WINDOW_1"}; {"Index": "3", "Value": "CGSO$WINDOW_1"}; {"Index": "4", "Value": "CGSO$WINDOW_1"}; {"Index": "1", "Value": ""}; {"Index": "2", "Value": ""}; {"Index": "3", "Value": ""}; {"Index": "4", "Value": ""}; {"Index": "1", "Value": "SHPMTS_TRNFR_MFSTS"}; {"Index": "2", "Value": "SHPMTS_TRNFR_ITEMS"}; {"Index": "3", "Value": "DUMMY,SHPMTS_TRNFR_ITEMS_CNTNR"}; {"Index": "4", "Value": "TRNFR_MTHDS"}; {"Index": "5", "Value": "DUMMY"}; {"Index": "1", "Value": "SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR"}; {"Index": "2", "Value": "SHPMTS_TRNFR_ITEMS.PRCSD_ITEM_SEQ"}; {"Index": "3", "Value": "DUMMY.VAR_CNTNR_MRK"}; {"Index": "4", "Value": "TRNFR_MTHDS.MTHD_SEQ"}; {"Index": "1", "Value": ""}; {"Index": "2", "Value": ""}; {"Index": "3", "Value": ""}; {"Index": "4", "Value": ""}


#### CGFK$SHPMTS_TRNFR_ITEMS_CNTNR_
- Type: Query · Attached to LOV: yes
- Columns: L_VBI_CNTNR_SEQ Number(4), L_VCNTS_CNTNR_MRK (25), L_CNTT_CNTNR_TYPE (40), L_VB_BL_NBR (25), L_SHAG_AGNT_ARBC_NAME (200), L_VBI_ITEM_MARK (22)

```sql
SELECT L_VBI.CNTNR_SEQ  L_VBI_CNTNR_SEQ  /* CG$FK */
      ,L_VCNTS.CNTNR_MRK  L_VCNTS_CNTNR_MRK
      ,L_CNTT.CNTNR_TYPE  L_CNTT_CNTNR_TYPE
      ,L_VB.BL_NBR  L_VB_BL_NBR
      ,L_SHAG.AGNT_ARBC_NAME  L_SHAG_AGNT_ARBC_NAME
      ,L_VBI.ITEM_MARK  L_VBI_ITEM_MARK
      ,L_VBI.PORT_CD  SRCE_PORT_CD
      ,L_VBI.MFST_TYPE  MFST_TYPE
      ,L_VBI.MFST_NBR  VSSL_MFST_NBR
      ,L_VBI.MFST_DT  VSSL_MFST_DT
      ,L_VBI.BL_SEQ  BL_SEQ
      ,L_VBI.ITEM_SEQ  BL_ITEM_SEQ
      ,L_VBI.ITEM_STA_CD  L_VBI_ITEM_STA_CD
      ,L_VCNTS.CNTNR_TYPE_CD  L_VCNTS_CNTNR_TYPE_CD
      ,L_VCNTS.SHPG_AGNT_NBR  L_VCNTS_SHPG_AGNT_NBR
      ,L_VB.DLVRY_PORT_CD  L_VB_DLVRY_PORT_CD
      ,L_VB.BL_STA_CD  L_VB_BL_STA_CD
      ,L_VB.SHPMT_TYPE_CD  L_VB_SHPMT_TYPE_CD
FROM   VSSL_BL_ITEMS L_VBI
      ,VSSL_BLS L_VB
      ,VSSL_CNTNRS L_VCNTS
      ,CNTNR_TYPES L_CNTT
      ,SHPG_AGNTS L_SHAG
WHERE  L_VB.MFST_TYPE = L_VBI.MFST_TYPE
AND    L_VB.MFST_NBR = L_VBI.MFST_NBR
AND    L_VB.MFST_DT = L_VBI.MFST_DT
AND    L_VB.BL_SEQ = L_VBI.BL_SEQ
AND    L_VB.PORT_CD = L_VBI.PORT_CD
AND    L_VCNTS.PORT_CD (+) = L_VBI.PORT_CD
AND    L_VCNTS.MFST_NBR (+) = L_VBI.MFST_NBR
AND    L_VCNTS.MFST_TYPE (+) = L_VBI.MFST_TYPE
AND    L_VCNTS.MFST_DT (+) = L_VBI.MFST_DT
AND    L_VCNTS.CNTNR_SEQ (+) = L_VBI.CNTNR_SEQ
AND    L_CNTT.CNTNR_TYPE_CD (+) = L_VCNTS.CNTNR_TYPE_CD
AND    L_SHAG.SHPG_AGNT_NBR (+) = L_VCNTS.SHPG_AGNT_NBR
AND    L_VB.PORT_CD = :SHPMTS_TRNFR_ITEMS_CNTNR.SRCE_PORT_CD
ORDER BY  L_VBI.CNTNR_SEQ ASC
      ,L_VB.BL_NBR ASC
      ,L_VBI.ITEM_MARK ASC
```


#### CGFK$SHPMTS_TRNFR_MFSTS_VSSL_M
- Type: Query · Attached to LOV: yes
- Columns: L_SDP2_PORT_NAME (40), VSSL_MFST_NBR Number(6)

```sql
SELECT L_SDP2.PORT_NAME  L_SDP2_PORT_NAME  /* CG$FK */
      ,VM.MFST_NBR  VSSL_MFST_NBR
      ,VM.MFST_DT  VSSL_MFST_DT
      ,VM.SHIP_CD  VM_SHIP_CD
      ,VM.VYG_NBR  VM_VYG_NBR
      ,L_SHP.VSSL_ARBC_NAME  VSSL_ARBC_NAME
      ,VM.MFST_STG_CD  VM_MFST_STG_CD
      ,VM.SHPG_AGNT_NBR  VM_SHPG_AGNT_NBR
      ,SHAG.AGNT_ARBC_NAME  AGNT_ARBC_NAME
      ,VM.ARRVL_DT  VM_ARRVL_DT
      ,VM.UNLD_DT  VM_UNLD_DT
      ,VM.MFST_TYPE  VSSL_MFST_TYPE
      ,VM.PORT_CD  SRCE_PORT_CD
FROM   VSSL_MFSTS VM
      ,SHPG_AGNTS SHAG
      ,SHIPS L_SHP
      ,SD_PORTS L_SDP2
WHERE  SHAG.SHPG_AGNT_NBR = VM.SHPG_AGNT_NBR
AND    L_SHP.PORT_CD = VM.PORT_CD
AND    (L_SHP.SHIP_CD = VM.SHIP_CD OR
       (L_SHP.SHIP_CD IS NULL AND
        VM.SHIP_CD IS NULL ))
AND    L_SDP2.PORT_CD = VM.PORT_CD
AND    VM.PORT_CD = :SHPMTS_TRNFR_MFSTS.SRCE_PORT_CD
```


#### CGFK$SHPMTS_TRNFR_LETRS_SRCE_P
- Type: Query · Attached to LOV: yes
- Columns: SRCE_PORT_CD Number(3), VYG_PORT_NAME (40)

```sql
SELECT SDP.PORT_CD  SRCE_PORT_CD  /* CG$FK */
      ,SDP.PORT_NAME  VYG_PORT_NAME
FROM   SD_PORTS SDP
```


#### CGFK$SHPMTS_TRNFR_LETRS_DEST_P
- Type: Query · Attached to LOV: yes
- Columns: DEST_PORT_CD Number(3), DEST_PORT_NAME (40)

```sql
SELECT L_SDP.PORT_CD  DEST_PORT_CD  /* CG$FK */
      ,L_SDP.PORT_NAME  DEST_PORT_NAME
FROM   SD_PORTS L_SDP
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
| LSIDE | Content (default) / OLB | default/OLB | – | – | – | 0: – | CIC_OLB.olb:LSIDE |
| EDI_MSG | Content (default) / OLB | default/OLB | – | – | – | 0: – | CIC_OLB.olb:EDI_MSG |
| TITLE | Content (default) / OLB | default/OLB | – | – | – | 0: – | CIC_OLB.olb:TITLE |
| TOOLBAR | Content (default) / OLB | default/OLB | – | – | – | 0: – | CIC_OLB.olb:TOOLBAR |
| CG$PAGE_1 | Content (default) / OLB | CGSO$WINDOW_1 | 8300×5058 | 0×5600 | – | 20: SRCE_PORT_CD, SRCE_PORT_CD2, VYG_PORT_NAME, VYG_NBR, VYGS_LOV_BUT, VYG_DT, DEST_PORT_CD, DEST_PORT_CD2, DEST_PORT_NAME, TRNF_LETR_NBR, LETR_SUB_NBR, TRNF_LETR_DT, VYG_ARVL_DT, VYG_UNLD_DT, TOT_VYG_MFSTS, TOT_BLS, TOT_CNTNRS, TOT_CHASIH, VYG_RMRKS, VYG_STA_CD | cic_olb.olb:CGSO$CANVAS |
| CG$M_TAB_1 | Content (default) / OLB | default/OLB | 8383×3022 | 8383×3022 | CG$M_TAB_1_PAGE_1, CG$M_TAB_1_PAGE_2, CG$M_TAB_1_PAGE_3, CG$M_TAB_1_PAGE_4 | 54: VYG_MFST_NBR, VYG_MFST_LOV_BUT, VYG_MFST_DT, VSSL_MFST_NBR, VSSL_MFST_LOV_BUT, VSSL_MFST_DT, VM_SHIP_CD, VSSL_ARBC_NAME, VM_SHPG_AGNT_NBR, AGNT_ARBC_NAME, VM_VYG_NBR, VM_ARRVL_DT, VM_UNLD_DT, PRCSD_ITEM_SEQ, TRNFR_ITEMS_LOV_BUT, BL_SEQ, BL_SEQ_LOV_BUT, BL_NBR, SHPMT_TYPE_CD, VB_OWNER_NBR, OWNER_NAME, VB_SHPG_AGNT_NBR, L_SHAG_AGNT_ARBC_NAME, BL_CNTNRS_QTY, BL_TOT_ITEMS, BL_TOT_KG_WGT, BL_ITEM_SEQ, BL_ITEMS_LOV_BUT, VBI_EDI_STA_CD, VBI_CNTNR_SEQ, CNTNR_MRK, CNTNR_TYPE_CD, L_CNTT_CNTNR_TYPE, ITEM_GDS_DESC, VBI_ACTL_QTY, VBI_ACTL_WGT, ITEM_MARK, TRNSPRT_CAR_MRK, VAR_CNTNR_MRK, LOV_BUT, L_VBI_CNTNR_SEQ, L_VCNTS_CNTNR_MRK, L_CNTT_CNTNR_TYPE, L_VB_BL_NBR, L_SHAG_AGNT_ARBC_NAME, L_VBI_ITEM_MARK, MTHD_SEQ, TRPRT_TYPE_CD, MTHD_MRK_NBR, LETR_NBR, LETR_DATE, DRIVER_NAME, GUARD_NAME, REMARKS | cic_olb.olb:CGSO$CANVAS_TAB |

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
| CG$M_TAB_1 | CG_BOILERPLATE_GROUP | Group | – |
| CG$M_TAB_1 | CG_RECT_1 | not in XML (OLB sub-object) | CIC_OLB.olb:CG_RECT |
| CG$M_TAB_1 | GRAPHIC418 | Group | – |
| CG$M_TAB_1 | CG_RECT_2 | not in XML (OLB sub-object) | CIC_OLB.olb:CG_RECT |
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
| 16 | CGDV$POPULATE_DYNAMIC_LISTS | Procedure | 52 / 45 | PU CG$WHEN_NEW_FORM_INSTANCE | CREATE_GROUP_FROM_QUERY, DELETE_GROUP, POPULATE_GROUP, POPULATE_LIST | – | – |
| 17 | CGFK$QRY_SHPMTS_TRNFR_LETRS_TV | Procedure | 22 / 20 | SHPMTS_TRNFR_LETRS.POST-QUERY | – | – | – |
| 18 | CGFK$CHK_SHPMTS_TRNFR_LETRS_TV | Procedure | 22 / 20 | SHPMTS_TRNFR_LETRS.DEST_PORT_CD.WHEN-VALIDATE-ITEM | – | – | – |
| 19 | CG$SPSS2210_GLOBALS | Package Spec | 7 / 6 | SHPMTS_TRNFR_ITEMS.POST-QUERY, SHPMTS_TRNFR_ITEMS.PRE-QUERY, SHPMTS_TRNFR_ITEMS_CNTNR.POST-QUERY, SHPMTS_TRNFR_ITEMS_CNTNR.PRE-QUERY, SHPMTS_TRNFR_LETRS.POST-QUERY, SHPMTS_TRNFR_LETRS.PRE-QUERY, SHPMTS_TRNFR_MFSTS.POST-QUERY, SHPMTS_TRNFR_MFSTS.PRE-QUERY | – | – | – |
| 20 | CGFK$QRY_SHPMTS_TRNFR_LETRS2 | Procedure | 22 / 20 | SHPMTS_TRNFR_LETRS.POST-QUERY | – | – | – |
| 21 | CGFK$CHK_SHPMTS_TRNFR_LETRS2 | Procedure | 22 / 20 | SHPMTS_TRNFR_LETRS.SRCE_PORT_CD.WHEN-VALIDATE-ITEM | – | – | – |
| 22 | CGFK$QRY_SHPMTS_TRNFR_MFSTS_TV | Procedure | 67 / 65 | SHPMTS_TRNFR_MFSTS.POST-QUERY | – | – | VM.PORT_CD |
| 23 | CGFK$CHK_SHPMTS_TRNFR_MFSTS_TV | Procedure | 67 / 65 | SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR.WHEN-VALIDATE-ITEM | – | – | VM.PORT_CD |
| 24 | CGFK$CHK_SHPMTS_TRNFR_MFSTS2 | Procedure | 30 / 28 | not referenced in XML code | – | – | CG$DUMMY |
| 25 | CGFK$CHK_SHPMTS_TRNFR_MFSTS3 | Procedure | 22 / 20 | not referenced in XML code | – | – | CG$DUMMY |
| 26 | CGFK$QRY_SHPMTS_TRNFR_ITEMS_ST | Procedure | 121 / 119 | SHPMTS_TRNFR_ITEMS.POST-QUERY | – | – | BO.MFST_DT, BO.MFST_NBR, BO.MFST_TYPE, BO.OWNER_NBR, BO.PORT_CD, L_CNTT.CNTNR_TYPE_CD, L_SHAG.SHPG_AGNT_NBR, L_VC.CNTNR_SEQ, L_VC.MFST_DT, L_VC.MFST_NBR, L_VC.MFST_TYPE, L_VC.PORT_CD, VB.BL_SEQ, VB.MFST_DT, VB.MFST_NBR, VB.MFST_TYPE, VB.PORT_CD, VB.SHPG_AGNT_NBR |
| 27 | CGFK$CHK_SHPMTS_TRNFR_ITEMS_ST | Procedure | 121 / 119 | SHPMTS_TRNFR_ITEMS.BL_ITEM_SEQ.WHEN-VALIDATE-ITEM, SHPMTS_TRNFR_ITEMS.BL_SEQ.WHEN-VALIDATE-ITEM | – | – | BO.MFST_DT, BO.MFST_NBR, BO.MFST_TYPE, BO.OWNER_NBR, BO.PORT_CD, L_CNTT.CNTNR_TYPE_CD, L_SHAG.SHPG_AGNT_NBR, L_VC.CNTNR_SEQ, L_VC.MFST_DT, L_VC.MFST_NBR, L_VC.MFST_TYPE, L_VC.PORT_CD, VB.BL_SEQ, VB.MFST_DT, VB.MFST_NBR, VB.MFST_TYPE, VB.PORT_CD, VB.SHPG_AGNT_NBR |
| 28 | CGFK$CHK_SHPMTS_TRNFR_ITEMS2 | Procedure | 30 / 28 | not referenced in XML code | – | – | CG$DUMMY |
| 29 | CGFK$CHK_SHPMTS_TRNFR_ITEMS3 | Procedure | 30 / 28 | not referenced in XML code | – | – | CG$DUMMY |
| 30 | CGFK$QRY_SHPMTS_TRNFR_ITEMS_CN | Procedure | 81 / 79 | SHPMTS_TRNFR_ITEMS_CNTNR.POST-QUERY | – | – | L_CNTT.CNTNR_TYPE_CD, L_SHAG.SHPG_AGNT_NBR, L_VCNTS.CNTNR_SEQ, L_VCNTS.MFST_DT, L_VCNTS.MFST_NBR, L_VCNTS.MFST_TYPE, L_VCNTS.PORT_CD, L_VCNTS.SHPG_AGNT_NBR |
| 31 | CGFK$CHK_TRNFR_MTHDS_TM_STL_FK | Procedure | 26 / 24 | not referenced in XML code | – | – | CG$DUMMY |
| 32 | CGRI$CHK_SHPMTS_TRNFR_MFSTS | Procedure | 81 / 70 | not referenced in XML code | – | – | CG$DUMMY, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE |
| 33 | CGTE$CHECK_CONSTRAINT_VIO | Function | 83 / 75 | SHPMTS_TRNFR_ITEMS.ON-ERROR, SHPMTS_TRNFR_ITEMS_CNTNR.ON-ERROR, SHPMTS_TRNFR_LETRS.ON-ERROR, SHPMTS_TRNFR_MFSTS.ON-ERROR, TRNFR_MTHDS.ON-ERROR | – | – | CGTE$STRIP_CONSTRAINT, CGTE$STRIP_FIRST_ERROR, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH |
| 34 | CGLY$DISPLAY_CANVASES | Procedure | 25 / 23 | PU CGLY$CANVAS_MANAGEMENT | GET_VIEW_PROPERTY | CGLY$RAISE_CANVAS | – |
| 35 | CGLY$GET_RELATED_CANVASES | Procedure | 16 / 13 | FORM.WHEN-NEW-BLOCK-INSTANCE, PU CGLY$CANVAS_MANAGEMENT | GET_VIEW_PROPERTY | – | – |
| 36 | CGLY$RAISE_CANVAS | Procedure | 10 / 8 | PU CGLY$DISPLAY_CANVASES | SET_VIEW_PROPERTY | – | – |
| 37 | CGLY$CANVAS_MANAGEMENT | Procedure | 20 / 18 | FORM.WHEN-NEW-BLOCK-INSTANCE, PU CG$WHEN_NEW_FORM_INSTANCE | GET_ITEM_PROPERTY, GET_VIEW_PROPERTY, SET_WINDOW_PROPERTY | CGLY$DISPLAY_CANVASES, CGLY$GET_RELATED_CANVASES | – |
| 38 | CGBS$TOGGLE | Procedure | 24 / 15 | FORM.KEY-MENU | – | CGBS$MESSAGE_QUERY_MODE, CGBS$SET_QUERY_MODE | CGBS$.COORD_VISIBLE_BLKS, CGBS$.SET_RELATIONS |
| 39 | CGBS$SET_QUERY_MODE | Procedure | 7 / 5 | PU CG$WHEN_NEW_FORM_INSTANCE, PU CGBS$TOGGLE | – | – | – |
| 40 | CGBS$MESSAGE_QUERY_MODE | Procedure | 11 / 9 | PU CGBS$TOGGLE | – | – | DES$FORM_ERRORS.PUSH |
| 41 | SET_DEST_PORT | Function | 185 / 18 | PU EXEC_FUNS | DBMS_ERROR_TEXT, MESSAGE | – | – |
| 42 | RE_OPEN_VYG_BLS | Function | 51 / 9 | PU EXEC_FUNS | – | – | STR.DISPARBMSG |
| 43 | RE_OPEN_ADD_VYG_BILLS | Function | 11 / 9 | PU EXEC_FUNS | – | – | STR.DISPARBMSG |
| 44 | OPEN_MFST_DTLS_FRM | Procedure | 24 / 17 | PU EXEC_FUNS | ADD_PARAMETER, GET_PARAMETER_LIST, ID_NULL, RAISE FORM_TRIGGER_FAILURE | – | STR.DISPALERT |
| 45 | GET_NEXT_TI_SEQ | Function | 25 / 23 | PU ATTACH_SPECIFIC_BILL, PU ATTCH_BL_ITEMS, SHPMTS_TRNFR_ITEMS.PRE-INSERT | – | – | – |
| 46 | GET_CNTNR_ATTACHED_VYG_MSG | Function | 42 / 34 | DUMMY.VAR_CNTNR_MRK.KEY-NEXT-ITEM | – | – | STR.DISPALERT, TI.VYG_MFST_DT |
| 47 | FILL_PORT_FLDS | Procedure | 19 / 15 | SHPMTS_TRNFR_LETRS.WHEN-NEW-RECORD-INSTANCE | – | – | – |
| 48 | EXEC_FUNS | Procedure | 277 / 191 | PU EXECUTE_FUNCTION | ADD_PARAMETER, GET_BLOCK_PROPERTY, GET_PARAMETER_LIST, ID_NULL, COMMIT (DB), RAISE FORM_TRIGGER_FAILURE | CALL_REP, CHK_MANY_BLS_CNTNRS, CHK_USR_STAT, DSP_BLS, DSP_CHASIH, DSP_CNTNRS, OPEN_MFST_DTLS_FRM, RE_OPEN_ADD_VYG_BILLS, RE_OPEN_VYG_BLS, SET_DEST_PORT | ACTIVITY.ADD_ACTIVITY, INTRFACE.MAKE_BLOCK_FULL_OPERATION, INTRFACE.MAKE_BLOCK_QUERY_ONLY, STR.DISPALERT, STR.DISPARBMSG |
| 49 | DSP_TOTALS | Procedure | 117 / 51 | DUMMY.VAR_CNTNR_MRK.KEY-NEXT-ITEM, PU ATTACH_BLS_AND_CNTNRS, SHPMTS_TRNFR_ITEMS_CNTNR.KEY-DELREC, SHPMTS_TRNFR_LETRS.POST-QUERY | – | – | – |
| 50 | DSP_CNTNRS | Procedure | 30 / 30 | PU EXEC_FUNS | ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, ID_NULL, RAISE FORM_TRIGGER_FAILURE | – | STR.DISPALERT |
| 51 | DSP_CHASIH | Procedure | 30 / 30 | PU EXEC_FUNS | ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, ID_NULL, RAISE FORM_TRIGGER_FAILURE | – | STR.DISPALERT |
| 52 | DSP_BLS | Procedure | 35 / 31 | PU EXEC_FUNS | ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, ID_NULL, RAISE FORM_TRIGGER_FAILURE | – | STR.DISPALERT |
| 53 | DISP_SD_PORTS_LOV | Procedure | 32 / 28 | SHPMTS_TRNFR_LETRS.DEST_PORT_CD.KEY-LISTVAL, SHPMTS_TRNFR_LETRS.SRCE_PORT_CD.KEY-LISTVAL | ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, ID_NULL, RAISE FORM_TRIGGER_FAILURE | – | STR.DISPALERT |
| 54 | DISP_MFST_DATA | Procedure | 49 / 38 | SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR.KEY-LISTVAL, SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR.WHEN-VALIDATE-ITEM | MESSAGE | – | STR.DISPARBMSG |
| 55 | DISP_DEST_PORT_NM | Procedure | 15 / 13 | SHPMTS_TRNFR_LETRS.DEST_PORT_CD.WHEN-VALIDATE-ITEM, SHPMTS_TRNFR_LETRS.POST-QUERY | RAISE FORM_TRIGGER_FAILURE | – | – |
| 56 | DISP_BL_STATUS | Procedure | 43 / 32 | PU CHK_VALID_BL | – | – | STR.DISPARBMSG |
| 57 | DISP_BL_ITEM_DATA | Procedure | 36 / 30 | PU CALL_BL_ITEMS_LOV, PU DISP_BL_DATA | RAISE FORM_TRIGGER_FAILURE | – | STR.DISPARBMSG, VC.CNTNR_TYPE_CD |
| 58 | DISP_BL_DATA | Procedure | 41 / 30 | PU CALL_MFST_BLS_LOV, PU CHK_BL_ATTCHD_VYG, PU CHK_VALID_BL | RAISE FORM_TRIGGER_FAILURE | DISP_BL_ITEM_DATA | STR.DISPARBMSG |
| 59 | DETACH_SPECIFIC_BL | Procedure | 18 / 14 | SHPMTS_TRNFR_ITEMS_CNTNR.KEY-DELREC | RAISE FORM_TRIGGER_FAILURE | CHANGE_SPECIFIC_BL_STATUS | ACTIVITY.ADD_ACTIVITY |
| 60 | DETACH_BL_ITEMS | Procedure | 14 / 11 | SHPMTS_TRNFR_ITEMS.ON-DELETE | SYNCHRONIZE | CHNG_BL_STATUS | – |
| 61 | CHNG_VYG_STA | Function | 13 / 12 | SHPMTS_TRNFR_MFSTS.ACPT_VYG.WHEN-BUTTON-PRESSED, SHPMTS_TRNFR_MFSTS.BACK2AGNT.WHEN-BUTTON-PRESSED, SHPMTS_TRNFR_MFSTS.MOV2CSTMS.WHEN-BUTTON-PRESSED, SHPMTS_TRNFR_MFSTS.MOVE2AGNT.WHEN-BUTTON-PRESSED | COMMIT (DB) | – | – |
| 62 | CHNG_BL_STATUS | Procedure | 108 / 71 | PU ATTCH_BL_ITEMS, PU DETACH_BL_ITEMS | – | – | SEA_SHPMT.ENABLE_MAFAME, SEA_SHPMT.SET_AME_TRNSFER_DATA |
| 63 | CHK_VYG_MFST_DTLS_EXIST | Function | 20 / 17 | SHPMTS_TRNFR_MFSTS.WHEN-NEW-RECORD-INSTANCE | – | – | – |
| 64 | CHK_VYG_HAS_BL_DCLTN_ATCH | Function | 26 / 23 | not referenced in XML code | – | – | – |
| 65 | CHK_VYG_DTLS_EXIST | Function | 20 / 17 | not referenced in XML code | – | – | – |
| 66 | CHK_VALID_BL | Procedure | 83 / 67 | SHPMTS_TRNFR_ITEMS.BL_SEQ.WHEN-VALIDATE-ITEM | RAISE FORM_TRIGGER_FAILURE | CHK_BL_ATTCHD_VYG, DISP_BL_DATA, DISP_BL_STATUS | STR.DISPARBMSG |
| 67 | CHK_USR_STAT | Procedure | 70 / 63 | PU EXEC_FUNS, SHPMTS_TRNFR_LETRS.WHEN-NEW-RECORD-INSTANCE | SET_BLOCK_PROPERTY, SET_ITEM_PROPERTY | – | INTRFACE.MAKE_BLOCK_FULL_OPERATION |
| 68 | CHK_MANY_BLS_CNTNRS | Procedure | 101 / 83 | PU EXEC_FUNS | RAISE FORM_TRIGGER_FAILURE | – | STR.DISPALERT, VBI.CNTNR_SEQ |
| 69 | CHK_BL_ATTCHD_VYG | Function | 52 / 44 | PU CHK_VALID_BL | – | DISP_BL_DATA | STR.DISPALERT, TI.VYG_MFST_DT |
| 70 | CHANGE_SPECIFIC_BL_STATUS | Procedure | 29 / 27 | PU ATTACH_SPECIFIC_BILL, PU DETACH_SPECIFIC_BL | – | – | – |
| 71 | CALL_VSSL_MFSTS_LOV | Procedure | 36 / 29 | SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR.KEY-LISTVAL | ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, ID_NULL, RAISE FORM_TRIGGER_FAILURE | – | STR.DISPALERT |
| 72 | CALL_TRNFR_VYGS_LOV | Procedure | 34 / 28 | SHPMTS_TRNFR_LETRS.VYG_NBR.KEY-LISTVAL, SHPMTS_TRNFR_LETRS.VYG_NBR.WHEN-VALIDATE-ITEM | ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, ID_NULL, RAISE FORM_TRIGGER_FAILURE | – | STR.DISPALERT |
| 73 | CALL_TRNFR_MFSTS_LOV | Procedure | 36 / 30 | SHPMTS_TRNFR_MFSTS.VYG_MFST_LOV_BUT.WHEN-BUTTON-PRESSED, SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR.KEY-LISTVAL, SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR.WHEN-VALIDATE-ITEM | ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, ID_NULL, RAISE FORM_TRIGGER_FAILURE | – | STR.DISPALERT |
| 74 | CALL_TRNFR_ITEMS_LOV | Procedure | 42 / 34 | SHPMTS_TRNFR_ITEMS.PRCSD_ITEM_SEQ.KEY-LISTVAL, SHPMTS_TRNFR_ITEMS.TRNFR_ITEMS_LOV_BUT.WHEN-BUTTON-PRESSED | ADD_PARAMETER, CALL_FORM, CLEAR_BLOCK, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, EXECUTE_QUERY, GET_PARAMETER_LIST, ID_NULL, RAISE FORM_TRIGGER_FAILURE | – | STR.DISPALERT |
| 75 | CALL_REP | Procedure | 27 / 18 | PU EXEC_FUNS | ADD_PARAMETER, GET_PARAMETER_LIST, ID_NULL, RAISE FORM_TRIGGER_FAILURE | – | STR.DISPALERT |
| 76 | CALL_MFST_BLS_LOV | Procedure | 38 / 33 | SHPMTS_TRNFR_ITEMS.BL_SEQ.KEY-LISTVAL, SHPMTS_TRNFR_ITEMS.BL_SEQ_LOV_BUT.WHEN-BUTTON-PRESSED | ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, ID_NULL, RAISE FORM_TRIGGER_FAILURE | DISP_BL_DATA | STR.DISPALERT |
| 77 | CALL_BL_ITEMS_LOV | Procedure | 45 / 38 | SHPMTS_TRNFR_ITEMS.BL_ITEMS_LOV_BUT.WHEN-BUTTON-PRESSED, SHPMTS_TRNFR_ITEMS.BL_ITEM_SEQ.KEY-LISTVAL | ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, ID_NULL, RAISE FORM_TRIGGER_FAILURE | DISP_BL_ITEM_DATA | STR.DISPALERT |
| 78 | ATTCH_BL_ITEMS | Procedure | 58 / 45 | SHPMTS_TRNFR_ITEMS.ON-INSERT | SYNCHRONIZE | CHNG_BL_STATUS, GET_NEXT_TI_SEQ | – |
| 79 | ATTACH_SPECIFIC_BILL | Procedure | 44 / 36 | DUMMY.VAR_CNTNR_MRK.KEY-NEXT-ITEM, PU ATTACH_BLS_AND_CNTNRS | RAISE FORM_TRIGGER_FAILURE | CHANGE_SPECIFIC_BL_STATUS, GET_NEXT_TI_SEQ | ACTIVITY.ADD_ACTIVITY |
| 80 | ATTACH_BLS_AND_CNTNRS | Procedure | 65 / 61 | DUMMY.VAR_CNTNR_MRK.KEY-LISTVAL | EXECUTE_QUERY, GO_BLOCK, COMMIT (DB) | ATTACH_SPECIFIC_BILL, DSP_TOTALS | STR.DISPALERT |
| 81 | ADJ_FUNS | Procedure | 128 / 113 | FORM.KEY-F9, SHPMTS_TRNFR_ITEMS.WHEN-NEW-BLOCK-INSTANCE, SHPMTS_TRNFR_LETRS.WHEN-NEW-BLOCK-INSTANCE, SHPMTS_TRNFR_LETRS.WHEN-NEW-RECORD-INSTANCE, SHPMTS_TRNFR_MFSTS.WHEN-NEW-BLOCK-INSTANCE, TOOLBAR.FUN_BUT.WHEN-MOUSE-DOWN, TRNFR_MTHDS.WHEN-NEW-BLOCK-INSTANCE | GET_BLOCK_PROPERTY, GET_RECORD_PROPERTY | – | TMPLT.DISABLE_FUN, TMPLT.ENABLE_FUN, TMPLT.ENB_DIS_FUN_BUT |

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

### PU CGDV$POPULATE_DYNAMIC_LISTS (Procedure, 52 lines)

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
    'WHERE  RV_DOMAIN = ''TRNFR_VYG_STATUS'' '||
    'ORDER BY  2');
  temp := populate_group(rg_id);
  populate_list('SHPMTS_TRNFR_LETRS.VYG_STA_CD', rg_id);
  delete_group(rg_id);

  rg_id := create_group_from_query('CGDV$DLRG',
    'SELECT RV_MEANING, RV_LOW_VALUE '||
    'FROM   CG_REF_CODES '||
    'WHERE  RV_DOMAIN = ''MFST_TYPES'' '||
    'ORDER BY  2');
  temp := populate_group(rg_id);
  populate_list('SHPMTS_TRNFR_MFSTS.VSSL_MFST_TYPE', rg_id);
  delete_group(rg_id);

  rg_id := create_group_from_query('CGDV$DLRG',
    'SELECT RV_MEANING, RV_LOW_VALUE '||
    'FROM   CG_REF_CODES '||
    'WHERE  RV_DOMAIN = ''SHPMT_TYPE'' '||
    'ORDER BY  2');
  temp := populate_group(rg_id);
  populate_list('SHPMTS_TRNFR_ITEMS.SHPMT_TYPE_CD', rg_id);
  delete_group(rg_id);

  rg_id := create_group_from_query('CGDV$DLRG',
    'SELECT RV_MEANING, RV_LOW_VALUE '||
    'FROM   CG_REF_CODES '||
    'WHERE  RV_DOMAIN = ''EDI_STAUS_CODES'' '||
    'ORDER BY  2');
  temp := populate_group(rg_id);
  populate_list('SHPMTS_TRNFR_ITEMS.VBI_EDI_STA_CD', rg_id);
  delete_group(rg_id);

  rg_id := create_group_from_query('CGDV$DLRG',
    'SELECT RV_MEANING, RV_LOW_VALUE '||
    'FROM   CG_REF_CODES '||
    'WHERE  RV_DOMAIN = ''TRNSPORT_METHOD'' '||
    'ORDER BY  2');
  temp := populate_group(rg_id);
  populate_list('TRNFR_MTHDS.TRPRT_TYPE_CD', rg_id);
  delete_group(rg_id);

END;
```

### PU CGFK$QRY_SHPMTS_TRNFR_LETRS_TV (Procedure, 22 lines)

```plsql
/* CGFK$QRY_SHPMTS_TRNFR_LETRS_TV */
PROCEDURE CGFK$QRY_SHPMTS_TRNFR_LETRS_TV(
   P_DEST_PORT_NAME IN OUT VARCHAR2      /* Value in Item :SHPMTS_TRNFR_LETRS.DEST_PORT_NAME. */
  ,P_DEST_PORT_CD   IN     NUMBER  ) IS  /* Value in Item :SHPMTS_TRNFR_LETRS.DEST_PORT_CD.   */
/* Query foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT L_SDP.PORT_NAME
      FROM   SD_PORTS L_SDP
      WHERE  L_SDP.PORT_CD = P_DEST_PORT_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_DEST_PORT_NAME;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGFK$CHK_SHPMTS_TRNFR_LETRS_TV (Procedure, 22 lines)

```plsql
/* CGFK$CHK_SHPMTS_TRNFR_LETRS_TV */
PROCEDURE CGFK$CHK_SHPMTS_TRNFR_LETRS_TV(
   P_DEST_PORT_NAME IN OUT VARCHAR2      /* Value in Item :SHPMTS_TRNFR_LETRS.DEST_PORT_NAME. */
  ,P_DEST_PORT_CD   IN     NUMBER  ) IS  /* Value in Item :SHPMTS_TRNFR_LETRS.DEST_PORT_CD.   */
/* Validate foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT L_SDP.PORT_NAME
      FROM   SD_PORTS L_SDP
      WHERE  L_SDP.PORT_CD = P_DEST_PORT_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_DEST_PORT_NAME;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CG$SPSS2210_GLOBALS (Package Spec, 7 lines)

```plsql
/* CG$SPSS2210_GLOBALS */
PACKAGE CG$SPSS2210_GLOBALS IS
SHPMTS_TRNFR_ITEMS_CNTNR_WHE VARCHAR2(2000) := 'first_time'; /* Block default where clause */
SHPMTS_TRNFR_ITEMS_WHERE     VARCHAR2(2000) := 'first_time'; /* Block default where clause */
SHPMTS_TRNFR_MFSTS_WHERE     VARCHAR2(2000) := 'first_time'; /* Block default where clause */
SHPMTS_TRNFR_LETRS_WHERE     VARCHAR2(2000) := 'first_time'; /* Block default where clause */
END;
```

### PU CGFK$QRY_SHPMTS_TRNFR_LETRS2 (Procedure, 22 lines)

```plsql
/* CGFK$QRY_SHPMTS_TRNFR_LETRS2 */
PROCEDURE CGFK$QRY_SHPMTS_TRNFR_LETRS2(
   P_VYG_PORT_NAME IN OUT VARCHAR2      /* Value in Item :SHPMTS_TRNFR_LETRS.VYG_PORT_NAME. */
  ,P_SRCE_PORT_CD  IN     NUMBER  ) IS  /* Value in Item :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD.  */
/* Query foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT SDP.PORT_NAME
      FROM   SD_PORTS SDP
      WHERE  SDP.PORT_CD = P_SRCE_PORT_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_VYG_PORT_NAME;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGFK$CHK_SHPMTS_TRNFR_LETRS2 (Procedure, 22 lines)

```plsql
/* CGFK$CHK_SHPMTS_TRNFR_LETRS2 */
PROCEDURE CGFK$CHK_SHPMTS_TRNFR_LETRS2(
   P_VYG_PORT_NAME IN OUT VARCHAR2      /* Value in Item :SHPMTS_TRNFR_LETRS.VYG_PORT_NAME. */
  ,P_SRCE_PORT_CD  IN     NUMBER  ) IS  /* Value in Item :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD.  */
/* Validate foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT SDP.PORT_NAME
      FROM   SD_PORTS SDP
      WHERE  SDP.PORT_CD = P_SRCE_PORT_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_VYG_PORT_NAME;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGFK$QRY_SHPMTS_TRNFR_MFSTS_TV (Procedure, 67 lines)

```plsql
/* CGFK$QRY_SHPMTS_TRNFR_MFSTS_TV */
PROCEDURE CGFK$QRY_SHPMTS_TRNFR_MFSTS_TV(
   P_L_SDP2_PORT_NAME IN OUT VARCHAR2      /* Value in Item :SHPMTS_TRNFR_MFSTS.L_SDP2_PORT_NAME. */
  ,P_VSSL_ARBC_NAME   IN OUT VARCHAR2      /* Value in Item :SHPMTS_TRNFR_MFSTS.VSSL_ARBC_NAME.   */
  ,P_AGNT_ARBC_NAME   IN OUT VARCHAR2      /* Value in Item :SHPMTS_TRNFR_MFSTS.AGNT_ARBC_NAME.   */
  ,P_VM_UNLD_DT       IN OUT DATE          /* Value in Item :SHPMTS_TRNFR_MFSTS.VM_UNLD_DT.       */
  ,P_VM_ARRVL_DT      IN OUT DATE          /* Value in Item :SHPMTS_TRNFR_MFSTS.VM_ARRVL_DT.      */
  ,P_VM_MFST_STG_CD   IN OUT NUMBER        /* Value in Item :SHPMTS_TRNFR_MFSTS.VM_MFST_STG_CD.   */
  ,P_VM_VYG_NBR       IN OUT VARCHAR2      /* Value in Item :SHPMTS_TRNFR_MFSTS.VM_VYG_NBR.       */
  ,P_VM_SHPG_AGNT_NBR IN OUT NUMBER        /* Value in Item :SHPMTS_TRNFR_MFSTS.VM_SHPG_AGNT_NBR. */
  ,P_VM_SHIP_CD       IN OUT NUMBER        /* Value in Item :SHPMTS_TRNFR_MFSTS.VM_SHIP_CD.       */
  ,P_SRCE_PORT_CD     IN     NUMBER        /* Value in Item :SHPMTS_TRNFR_MFSTS.SRCE_PORT_CD.     */
  ,P_VSSL_MFST_DT     IN     DATE          /* Value in Item :SHPMTS_TRNFR_MFSTS.VSSL_MFST_DT.     */
  ,P_VSSL_MFST_NBR    IN     NUMBER        /* Value in Item :SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR.    */
  ,P_VSSL_MFST_TYPE   IN     NUMBER  ) IS  /* Value in Item :SHPMTS_TRNFR_MFSTS.VSSL_MFST_TYPE.   */
/* Query foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT VM.SHIP_CD
            ,VM.SHPG_AGNT_NBR
            ,VM.VYG_NBR
            ,VM.MFST_STG_CD
            ,VM.ARRVL_DT
            ,VM.UNLD_DT
            ,SHAG.AGNT_ARBC_NAME
            ,L_SHP.VSSL_ARBC_NAME
            ,L_SDP2.PORT_NAME
      FROM   VSSL_MFSTS VM
            ,SHPG_AGNTS SHAG
            ,SHIPS L_SHP
            ,SD_PORTS L_SDP2
      WHERE  (VM.MFST_TYPE = P_VSSL_MFST_TYPE OR
             (VM.MFST_TYPE IS NULL AND
              P_VSSL_MFST_TYPE IS NULL ))
      AND    (VM.MFST_NBR = P_VSSL_MFST_NBR OR
             (VM.MFST_NBR IS NULL AND
              P_VSSL_MFST_NBR IS NULL ))
      AND    (VM.MFST_DT = P_VSSL_MFST_DT OR
             (VM.MFST_DT IS NULL AND
              P_VSSL_MFST_DT IS NULL ))
      AND    VM.PORT_CD = P_SRCE_PORT_CD
      AND    SHAG.SHPG_AGNT_NBR = VM.SHPG_AGNT_NBR
      AND    L_SHP.PORT_CD = VM.PORT_CD
      AND    (L_SHP.SHIP_CD = VM.SHIP_CD OR
             (L_SHP.SHIP_CD IS NULL AND
              VM.SHIP_CD IS NULL ))
      AND    L_SDP2.PORT_CD = VM.PORT_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_VM_SHIP_CD
          , P_VM_SHPG_AGNT_NBR
          , P_VM_VYG_NBR
          , P_VM_MFST_STG_CD
          , P_VM_ARRVL_DT
          , P_VM_UNLD_DT
          , P_AGNT_ARBC_NAME
          , P_VSSL_ARBC_NAME
          , P_L_SDP2_PORT_NAME;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGFK$CHK_SHPMTS_TRNFR_MFSTS_TV (Procedure, 67 lines)

```plsql
/* CGFK$CHK_SHPMTS_TRNFR_MFSTS_TV */
PROCEDURE CGFK$CHK_SHPMTS_TRNFR_MFSTS_TV(
   P_L_SDP2_PORT_NAME IN OUT VARCHAR2      /* Value in Item :SHPMTS_TRNFR_MFSTS.L_SDP2_PORT_NAME. */
  ,P_VSSL_ARBC_NAME   IN OUT VARCHAR2      /* Value in Item :SHPMTS_TRNFR_MFSTS.VSSL_ARBC_NAME.   */
  ,P_AGNT_ARBC_NAME   IN OUT VARCHAR2      /* Value in Item :SHPMTS_TRNFR_MFSTS.AGNT_ARBC_NAME.   */
  ,P_VM_UNLD_DT       IN OUT DATE          /* Value in Item :SHPMTS_TRNFR_MFSTS.VM_UNLD_DT.       */
  ,P_VM_ARRVL_DT      IN OUT DATE          /* Value in Item :SHPMTS_TRNFR_MFSTS.VM_ARRVL_DT.      */
  ,P_VM_MFST_STG_CD   IN OUT NUMBER        /* Value in Item :SHPMTS_TRNFR_MFSTS.VM_MFST_STG_CD.   */
  ,P_VM_VYG_NBR       IN OUT VARCHAR2      /* Value in Item :SHPMTS_TRNFR_MFSTS.VM_VYG_NBR.       */
  ,P_VM_SHPG_AGNT_NBR IN OUT NUMBER        /* Value in Item :SHPMTS_TRNFR_MFSTS.VM_SHPG_AGNT_NBR. */
  ,P_VM_SHIP_CD       IN OUT NUMBER        /* Value in Item :SHPMTS_TRNFR_MFSTS.VM_SHIP_CD.       */
  ,P_SRCE_PORT_CD     IN     NUMBER        /* Value in Item :SHPMTS_TRNFR_MFSTS.SRCE_PORT_CD.     */
  ,P_VSSL_MFST_DT     IN     DATE          /* Value in Item :SHPMTS_TRNFR_MFSTS.VSSL_MFST_DT.     */
  ,P_VSSL_MFST_NBR    IN     NUMBER        /* Value in Item :SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR.    */
  ,P_VSSL_MFST_TYPE   IN     NUMBER  ) IS  /* Value in Item :SHPMTS_TRNFR_MFSTS.VSSL_MFST_TYPE.   */
/* Validate foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT VM.SHIP_CD
            ,VM.SHPG_AGNT_NBR
            ,VM.VYG_NBR
            ,VM.MFST_STG_CD
            ,VM.ARRVL_DT
            ,VM.UNLD_DT
            ,SHAG.AGNT_ARBC_NAME
            ,L_SHP.VSSL_ARBC_NAME
            ,L_SDP2.PORT_NAME
      FROM   VSSL_MFSTS VM
            ,SHPG_AGNTS SHAG
            ,SHIPS L_SHP
            ,SD_PORTS L_SDP2
      WHERE  (VM.MFST_TYPE = P_VSSL_MFST_TYPE OR
             (VM.MFST_TYPE IS NULL AND
              P_VSSL_MFST_TYPE IS NULL ))
      AND    (VM.MFST_NBR = P_VSSL_MFST_NBR OR
             (VM.MFST_NBR IS NULL AND
              P_VSSL_MFST_NBR IS NULL ))
      AND    (VM.MFST_DT = P_VSSL_MFST_DT OR
             (VM.MFST_DT IS NULL AND
              P_VSSL_MFST_DT IS NULL ))
      AND    VM.PORT_CD = P_SRCE_PORT_CD
      AND    SHAG.SHPG_AGNT_NBR = VM.SHPG_AGNT_NBR
      AND    L_SHP.PORT_CD = VM.PORT_CD
      AND    (L_SHP.SHIP_CD = VM.SHIP_CD OR
             (L_SHP.SHIP_CD IS NULL AND
              VM.SHIP_CD IS NULL ))
      AND    L_SDP2.PORT_CD = VM.PORT_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_VM_SHIP_CD
          , P_VM_SHPG_AGNT_NBR
          , P_VM_VYG_NBR
          , P_VM_MFST_STG_CD
          , P_VM_ARRVL_DT
          , P_VM_UNLD_DT
          , P_AGNT_ARBC_NAME
          , P_VSSL_ARBC_NAME
          , P_L_SDP2_PORT_NAME;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGFK$CHK_SHPMTS_TRNFR_MFSTS2 (Procedure, 30 lines)

```plsql
/* CGFK$CHK_SHPMTS_TRNFR_MFSTS2 */
PROCEDURE CGFK$CHK_SHPMTS_TRNFR_MFSTS2(
   P_SRCE_PORT_CD IN NUMBER      /* Value in Item :SHPMTS_TRNFR_MFSTS.SRCE_PORT_CD. */
  ,P_VYG_DT       IN DATE        /* Value in Item :SHPMTS_TRNFR_MFSTS.VYG_DT.       */
  ,P_VYG_NBR      IN NUMBER) IS  /* Value in Item :SHPMTS_TRNFR_MFSTS.VYG_NBR.      */
/* Validate foreign key value/query lookup data. */
  CG$DUMMY VARCHAR2(1);
BEGIN
  DECLARE
    CURSOR C IS
      SELECT  '1'
      FROM   SHPMTS_TRNFR_LETRS
      WHERE  (VYG_NBR = P_VYG_NBR OR
             (VYG_NBR IS NULL AND
              P_VYG_NBR IS NULL ))
      AND    (VYG_DT = P_VYG_DT OR
             (VYG_DT IS NULL AND
              P_VYG_DT IS NULL ))
      AND    SRCE_PORT_CD = P_SRCE_PORT_CD;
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

### PU CGFK$CHK_SHPMTS_TRNFR_MFSTS3 (Procedure, 22 lines)

```plsql
/* CGFK$CHK_SHPMTS_TRNFR_MFSTS3 */
PROCEDURE CGFK$CHK_SHPMTS_TRNFR_MFSTS3(
   P_SRCE_PORT_CD IN NUMBER) IS  /* Value in Item :SHPMTS_TRNFR_MFSTS.SRCE_PORT_CD. */
/* Validate foreign key value/query lookup data. */
  CG$DUMMY VARCHAR2(1);
BEGIN
  DECLARE
    CURSOR C IS
      SELECT  '1'
      FROM   SD_PORTS
      WHERE  PORT_CD = P_SRCE_PORT_CD;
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

### PU CGFK$QRY_SHPMTS_TRNFR_ITEMS_ST (Procedure, 121 lines)

```plsql
/* CGFK$QRY_SHPMTS_TRNFR_ITEMS_ST */
PROCEDURE CGFK$QRY_SHPMTS_TRNFR_ITEMS_ST(
   P_L_SHAG_AGNT_ARBC_NAME IN OUT VARCHAR2      /* Value in Item :SHPMTS_TRNFR_ITEMS.L_SHAG_AGNT_ARBC_NAME. */
  ,P_OWNER_NAME            IN OUT VARCHAR2      /* Value in Item :SHPMTS_TRNFR_ITEMS.OWNER_NAME.            */
  ,P_VB_DLVRY_PORT_CD      IN OUT NUMBER        /* Value in Item :SHPMTS_TRNFR_ITEMS.VB_DLVRY_PORT_CD.      */
  ,P_BL_TOT_KG_WGT         IN OUT NUMBER        /* Value in Item :SHPMTS_TRNFR_ITEMS.BL_TOT_KG_WGT.         */
  ,P_BL_TOT_ITEMS          IN OUT NUMBER        /* Value in Item :SHPMTS_TRNFR_ITEMS.BL_TOT_ITEMS.          */
  ,P_BL_CNTNRS_QTY         IN OUT NUMBER        /* Value in Item :SHPMTS_TRNFR_ITEMS.BL_CNTNRS_QTY.         */
  ,P_VB_SHPG_AGNT_NBR      IN OUT NUMBER        /* Value in Item :SHPMTS_TRNFR_ITEMS.VB_SHPG_AGNT_NBR.      */
  ,P_VB_OWNER_NBR          IN OUT NUMBER        /* Value in Item :SHPMTS_TRNFR_ITEMS.VB_OWNER_NBR.          */
  ,P_SHPMT_TYPE_CD         IN OUT NUMBER        /* Value in Item :SHPMTS_TRNFR_ITEMS.SHPMT_TYPE_CD.         */
  ,P_BL_NBR                IN OUT VARCHAR2      /* Value in Item :SHPMTS_TRNFR_ITEMS.BL_NBR.                */
  ,P_L_CNTT_CNTNR_TYPE     IN OUT VARCHAR2      /* Value in Item :SHPMTS_TRNFR_ITEMS.L_CNTT_CNTNR_TYPE.     */
  ,P_CNTNR_TYPE_CD         IN OUT NUMBER        /* Value in Item :SHPMTS_TRNFR_ITEMS.CNTNR_TYPE_CD.         */
  ,P_CNTNR_MRK             IN OUT VARCHAR2      /* Value in Item :SHPMTS_TRNFR_ITEMS.CNTNR_MRK.             */
  ,P_ITEM_MARK             IN OUT VARCHAR2      /* Value in Item :SHPMTS_TRNFR_ITEMS.ITEM_MARK.             */
  ,P_VBI_ACTL_WGT          IN OUT NUMBER        /* Value in Item :SHPMTS_TRNFR_ITEMS.VBI_ACTL_WGT.          */
  ,P_VBI_ACTL_QTY          IN OUT NUMBER        /* Value in Item :SHPMTS_TRNFR_ITEMS.VBI_ACTL_QTY.          */
  ,P_ITEM_GDS_DESC         IN OUT VARCHAR2      /* Value in Item :SHPMTS_TRNFR_ITEMS.ITEM_GDS_DESC.         */
  ,P_VBI_GDS_TYPE_CD       IN OUT NUMBER        /* Value in Item :SHPMTS_TRNFR_ITEMS.VBI_GDS_TYPE_CD.       */
  ,P_VBI_CNTNR_SEQ         IN OUT NUMBER        /* Value in Item :SHPMTS_TRNFR_ITEMS.VBI_CNTNR_SEQ.         */
  ,P_VBI_EDI_STA_CD        IN OUT NUMBER        /* Value in Item :SHPMTS_TRNFR_ITEMS.VBI_EDI_STA_CD.        */
  ,P_BL_SEQ                IN     NUMBER        /* Value in Item :SHPMTS_TRNFR_ITEMS.BL_SEQ.                */
  ,P_BL_ITEM_SEQ           IN     NUMBER        /* Value in Item :SHPMTS_TRNFR_ITEMS.BL_ITEM_SEQ.           */
  ,P_VSSL_MFST_DT          IN     DATE          /* Value in Item :SHPMTS_TRNFR_ITEMS.VSSL_MFST_DT.          */
  ,P_MFST_TYPE             IN     NUMBER        /* Value in Item :SHPMTS_TRNFR_ITEMS.MFST_TYPE.             */
  ,P_VSSL_MFST_NBR         IN     NUMBER        /* Value in Item :SHPMTS_TRNFR_ITEMS.VSSL_MFST_NBR.         */
  ,P_SRCE_PORT_CD          IN     NUMBER  ) IS  /* Value in Item :SHPMTS_TRNFR_ITEMS.SRCE_PORT_CD.          */
/* Query foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT VBI.EDI_STA_CD
            ,VBI.CNTNR_SEQ
            ,VBI.GDS_TYPE_CD
            ,VBI.ITEM_GDS_DESC
            ,VBI.ACTL_QTY
            ,VBI.ACTL_WGT
            ,VBI.ITEM_MARK
            ,L_VC.CNTNR_MRK
            ,L_VC.CNTNR_TYPE_CD
            ,L_CNTT.CNTNR_TYPE
            ,VB.BL_NBR
            ,VB.SHPMT_TYPE_CD
            ,VB.OWNER_NBR
            ,VB.SHPG_AGNT_NBR
            ,VB.BL_CNTNRS_QTY
            ,VB.BL_TOT_ITEMS
            ,VB.BL_TOT_KG_WGT
            ,VB.DLVRY_PORT_CD
            ,BO.OWNER_NAME
            ,L_SHAG.AGNT_ARBC_NAME
      FROM   VSSL_BL_ITEMS VBI
            ,VSSL_CNTNRS L_VC
            ,CNTNR_TYPES L_CNTT
            ,VSSL_BLS VB
            ,BL_OWNERS BO
            ,SHPG_AGNTS L_SHAG
      WHERE  VBI.PORT_CD = P_SRCE_PORT_CD
      AND    (VBI.MFST_NBR = P_VSSL_MFST_NBR OR
             (VBI.MFST_NBR IS NULL AND
              P_VSSL_MFST_NBR IS NULL ))
      AND    (VBI.MFST_TYPE = P_MFST_TYPE OR
             (VBI.MFST_TYPE IS NULL AND
              P_MFST_TYPE IS NULL ))
      AND    (VBI.MFST_DT = P_VSSL_MFST_DT OR
             (VBI.MFST_DT IS NULL AND
              P_VSSL_MFST_DT IS NULL ))
      AND    (VBI.ITEM_SEQ = P_BL_ITEM_SEQ OR
             (VBI.ITEM_SEQ IS NULL AND
              P_BL_ITEM_SEQ IS NULL ))
      AND    (VBI.BL_SEQ = P_BL_SEQ OR
             (VBI.BL_SEQ IS NULL AND
              P_BL_SEQ IS NULL ))
      AND    L_VC.PORT_CD (+) = VBI.PORT_CD
      AND    L_VC.MFST_NBR (+) = VBI.MFST_NBR
      AND    L_VC.MFST_TYPE (+) = VBI.MFST_TYPE
      AND    L_VC.MFST_DT (+) = VBI.MFST_DT
      AND    L_VC.CNTNR_SEQ (+) = VBI.CNTNR_SEQ
      AND    L_CNTT.CNTNR_TYPE_CD (+) = L_VC.CNTNR_TYPE_CD
      AND    VB.MFST_TYPE (+) = VBI.MFST_TYPE
      AND    VB.MFST_NBR (+) = VBI.MFST_NBR
      AND    VB.MFST_DT (+) = VBI.MFST_DT
      AND    VB.BL_SEQ (+) = VBI.BL_SEQ
      AND    VB.PORT_CD (+) = VBI.PORT_CD
      AND    BO.PORT_CD (+) = VB.PORT_CD
      AND    BO.MFST_NBR (+) = VB.MFST_NBR
      AND    BO.MFST_DT (+) = VB.MFST_DT
      AND    BO.MFST_TYPE (+) = VB.MFST_TYPE
      AND    BO.OWNER_NBR (+) = VB.OWNER_NBR
      AND    L_SHAG.SHPG_AGNT_NBR (+) = VB.SHPG_AGNT_NBR;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_VBI_EDI_STA_CD
          , P_VBI_CNTNR_SEQ
          , P_VBI_GDS_TYPE_CD
          , P_ITEM_GDS_DESC
          , P_VBI_ACTL_QTY
          , P_VBI_ACTL_WGT
          , P_ITEM_MARK
          , P_CNTNR_MRK
          , P_CNTNR_TYPE_CD
          , P_L_CNTT_CNTNR_TYPE
          , P_BL_NBR
          , P_SHPMT_TYPE_CD
          , P_VB_OWNER_NBR
          , P_VB_SHPG_AGNT_NBR
          , P_BL_CNTNRS_QTY
          , P_BL_TOT_ITEMS
          , P_BL_TOT_KG_WGT
          , P_VB_DLVRY_PORT_CD
          , P_OWNER_NAME
          , P_L_SHAG_AGNT_ARBC_NAME;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGFK$CHK_SHPMTS_TRNFR_ITEMS_ST (Procedure, 121 lines)

```plsql
/* CGFK$CHK_SHPMTS_TRNFR_ITEMS_ST */
PROCEDURE CGFK$CHK_SHPMTS_TRNFR_ITEMS_ST(
   P_L_SHAG_AGNT_ARBC_NAME IN OUT VARCHAR2      /* Value in Item :SHPMTS_TRNFR_ITEMS.L_SHAG_AGNT_ARBC_NAME. */
  ,P_OWNER_NAME            IN OUT VARCHAR2      /* Value in Item :SHPMTS_TRNFR_ITEMS.OWNER_NAME.            */
  ,P_VB_DLVRY_PORT_CD      IN OUT NUMBER        /* Value in Item :SHPMTS_TRNFR_ITEMS.VB_DLVRY_PORT_CD.      */
  ,P_BL_TOT_KG_WGT         IN OUT NUMBER        /* Value in Item :SHPMTS_TRNFR_ITEMS.BL_TOT_KG_WGT.         */
  ,P_BL_TOT_ITEMS          IN OUT NUMBER        /* Value in Item :SHPMTS_TRNFR_ITEMS.BL_TOT_ITEMS.          */
  ,P_BL_CNTNRS_QTY         IN OUT NUMBER        /* Value in Item :SHPMTS_TRNFR_ITEMS.BL_CNTNRS_QTY.         */
  ,P_VB_SHPG_AGNT_NBR      IN OUT NUMBER        /* Value in Item :SHPMTS_TRNFR_ITEMS.VB_SHPG_AGNT_NBR.      */
  ,P_VB_OWNER_NBR          IN OUT NUMBER        /* Value in Item :SHPMTS_TRNFR_ITEMS.VB_OWNER_NBR.          */
  ,P_SHPMT_TYPE_CD         IN OUT NUMBER        /* Value in Item :SHPMTS_TRNFR_ITEMS.SHPMT_TYPE_CD.         */
  ,P_BL_NBR                IN OUT VARCHAR2      /* Value in Item :SHPMTS_TRNFR_ITEMS.BL_NBR.                */
  ,P_L_CNTT_CNTNR_TYPE     IN OUT VARCHAR2      /* Value in Item :SHPMTS_TRNFR_ITEMS.L_CNTT_CNTNR_TYPE.     */
  ,P_CNTNR_TYPE_CD         IN OUT NUMBER        /* Value in Item :SHPMTS_TRNFR_ITEMS.CNTNR_TYPE_CD.         */
  ,P_CNTNR_MRK             IN OUT VARCHAR2      /* Value in Item :SHPMTS_TRNFR_ITEMS.CNTNR_MRK.             */
  ,P_ITEM_MARK             IN OUT VARCHAR2      /* Value in Item :SHPMTS_TRNFR_ITEMS.ITEM_MARK.             */
  ,P_VBI_ACTL_WGT          IN OUT NUMBER        /* Value in Item :SHPMTS_TRNFR_ITEMS.VBI_ACTL_WGT.          */
  ,P_VBI_ACTL_QTY          IN OUT NUMBER        /* Value in Item :SHPMTS_TRNFR_ITEMS.VBI_ACTL_QTY.          */
  ,P_ITEM_GDS_DESC         IN OUT VARCHAR2      /* Value in Item :SHPMTS_TRNFR_ITEMS.ITEM_GDS_DESC.         */
  ,P_VBI_GDS_TYPE_CD       IN OUT NUMBER        /* Value in Item :SHPMTS_TRNFR_ITEMS.VBI_GDS_TYPE_CD.       */
  ,P_VBI_CNTNR_SEQ         IN OUT NUMBER        /* Value in Item :SHPMTS_TRNFR_ITEMS.VBI_CNTNR_SEQ.         */
  ,P_VBI_EDI_STA_CD        IN OUT NUMBER        /* Value in Item :SHPMTS_TRNFR_ITEMS.VBI_EDI_STA_CD.        */
  ,P_BL_SEQ                IN     NUMBER        /* Value in Item :SHPMTS_TRNFR_ITEMS.BL_SEQ.                */
  ,P_BL_ITEM_SEQ           IN     NUMBER        /* Value in Item :SHPMTS_TRNFR_ITEMS.BL_ITEM_SEQ.           */
  ,P_VSSL_MFST_DT          IN     DATE          /* Value in Item :SHPMTS_TRNFR_ITEMS.VSSL_MFST_DT.          */
  ,P_MFST_TYPE             IN     NUMBER        /* Value in Item :SHPMTS_TRNFR_ITEMS.MFST_TYPE.             */
  ,P_VSSL_MFST_NBR         IN     NUMBER        /* Value in Item :SHPMTS_TRNFR_ITEMS.VSSL_MFST_NBR.         */
  ,P_SRCE_PORT_CD          IN     NUMBER  ) IS  /* Value in Item :SHPMTS_TRNFR_ITEMS.SRCE_PORT_CD.          */
/* Validate foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT VBI.EDI_STA_CD
            ,VBI.CNTNR_SEQ
            ,VBI.GDS_TYPE_CD
            ,VBI.ITEM_GDS_DESC
            ,VBI.ACTL_QTY
            ,VBI.ACTL_WGT
            ,VBI.ITEM_MARK
            ,L_VC.CNTNR_MRK
            ,L_VC.CNTNR_TYPE_CD
            ,L_CNTT.CNTNR_TYPE
            ,VB.BL_NBR
            ,VB.SHPMT_TYPE_CD
            ,VB.OWNER_NBR
            ,VB.SHPG_AGNT_NBR
            ,VB.BL_CNTNRS_QTY
            ,VB.BL_TOT_ITEMS
            ,VB.BL_TOT_KG_WGT
            ,VB.DLVRY_PORT_CD
            ,BO.OWNER_NAME
            ,L_SHAG.AGNT_ARBC_NAME
      FROM   VSSL_BL_ITEMS VBI
            ,VSSL_CNTNRS L_VC
            ,CNTNR_TYPES L_CNTT
            ,VSSL_BLS VB
            ,BL_OWNERS BO
            ,SHPG_AGNTS L_SHAG
      WHERE  VBI.PORT_CD = P_SRCE_PORT_CD
      AND    (VBI.MFST_NBR = P_VSSL_MFST_NBR OR
             (VBI.MFST_NBR IS NULL AND
              P_VSSL_MFST_NBR IS NULL ))
      AND    (VBI.MFST_TYPE = P_MFST_TYPE OR
             (VBI.MFST_TYPE IS NULL AND
              P_MFST_TYPE IS NULL ))
      AND    (VBI.MFST_DT = P_VSSL_MFST_DT OR
             (VBI.MFST_DT IS NULL AND
              P_VSSL_MFST_DT IS NULL ))
      AND    (VBI.ITEM_SEQ = P_BL_ITEM_SEQ OR
             (VBI.ITEM_SEQ IS NULL AND
              P_BL_ITEM_SEQ IS NULL ))
      AND    (VBI.BL_SEQ = P_BL_SEQ OR
             (VBI.BL_SEQ IS NULL AND
              P_BL_SEQ IS NULL ))
      AND    L_VC.PORT_CD (+) = VBI.PORT_CD
      AND    L_VC.MFST_NBR (+) = VBI.MFST_NBR
      AND    L_VC.MFST_TYPE (+) = VBI.MFST_TYPE
      AND    L_VC.MFST_DT (+) = VBI.MFST_DT
      AND    L_VC.CNTNR_SEQ (+) = VBI.CNTNR_SEQ
      AND    L_CNTT.CNTNR_TYPE_CD (+) = L_VC.CNTNR_TYPE_CD
      AND    VB.MFST_TYPE (+) = VBI.MFST_TYPE
      AND    VB.MFST_NBR (+) = VBI.MFST_NBR
      AND    VB.MFST_DT (+) = VBI.MFST_DT
      AND    VB.BL_SEQ (+) = VBI.BL_SEQ
      AND    VB.PORT_CD (+) = VBI.PORT_CD
      AND    BO.PORT_CD (+) = VB.PORT_CD
      AND    BO.MFST_NBR (+) = VB.MFST_NBR
      AND    BO.MFST_DT (+) = VB.MFST_DT
      AND    BO.MFST_TYPE (+) = VB.MFST_TYPE
      AND    BO.OWNER_NBR (+) = VB.OWNER_NBR
      AND    L_SHAG.SHPG_AGNT_NBR (+) = VB.SHPG_AGNT_NBR;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_VBI_EDI_STA_CD
          , P_VBI_CNTNR_SEQ
          , P_VBI_GDS_TYPE_CD
          , P_ITEM_GDS_DESC
          , P_VBI_ACTL_QTY
          , P_VBI_ACTL_WGT
          , P_ITEM_MARK
          , P_CNTNR_MRK
          , P_CNTNR_TYPE_CD
          , P_L_CNTT_CNTNR_TYPE
          , P_BL_NBR
          , P_SHPMT_TYPE_CD
          , P_VB_OWNER_NBR
          , P_VB_SHPG_AGNT_NBR
          , P_BL_CNTNRS_QTY
          , P_BL_TOT_ITEMS
          , P_BL_TOT_KG_WGT
          , P_VB_DLVRY_PORT_CD
          , P_OWNER_NAME
          , P_L_SHAG_AGNT_ARBC_NAME;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGFK$CHK_SHPMTS_TRNFR_ITEMS2 (Procedure, 30 lines)

```plsql
/* CGFK$CHK_SHPMTS_TRNFR_ITEMS2 */
PROCEDURE CGFK$CHK_SHPMTS_TRNFR_ITEMS2(
   P_VYG_MFST_DT  IN DATE        /* Value in Item :SHPMTS_TRNFR_ITEMS.VYG_MFST_DT.  */
  ,P_SRCE_PORT_CD IN NUMBER      /* Value in Item :SHPMTS_TRNFR_ITEMS.SRCE_PORT_CD. */
  ,P_VYG_MFST_NBR IN NUMBER) IS  /* Value in Item :SHPMTS_TRNFR_ITEMS.VYG_MFST_NBR. */
/* Validate foreign key value/query lookup data. */
  CG$DUMMY VARCHAR2(1);
BEGIN
  DECLARE
    CURSOR C IS
      SELECT  '1'
      FROM   SHPMTS_TRNFR_MFSTS
      WHERE  (VYG_MFST_NBR = P_VYG_MFST_NBR OR
             (VYG_MFST_NBR IS NULL AND
              P_VYG_MFST_NBR IS NULL ))
      AND    SRCE_PORT_CD = P_SRCE_PORT_CD
      AND    (VYG_MFST_DT = P_VYG_MFST_DT OR
             (VYG_MFST_DT IS NULL AND
              P_VYG_MFST_DT IS NULL ));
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

### PU CGFK$CHK_SHPMTS_TRNFR_ITEMS3 (Procedure, 30 lines)

```plsql
/* CGFK$CHK_SHPMTS_TRNFR_ITEMS3 */
PROCEDURE CGFK$CHK_SHPMTS_TRNFR_ITEMS3(
   P_VYG_DT       IN DATE        /* Value in Item :SHPMTS_TRNFR_ITEMS.VYG_DT.       */
  ,P_VYG_NBR      IN NUMBER      /* Value in Item :SHPMTS_TRNFR_ITEMS.VYG_NBR.      */
  ,P_SRCE_PORT_CD IN NUMBER) IS  /* Value in Item :SHPMTS_TRNFR_ITEMS.SRCE_PORT_CD. */
/* Validate foreign key value/query lookup data. */
  CG$DUMMY VARCHAR2(1);
BEGIN
  DECLARE
    CURSOR C IS
      SELECT  '1'
      FROM   SHPMTS_TRNFR_LETRS
      WHERE  SRCE_PORT_CD = P_SRCE_PORT_CD
      AND    (VYG_NBR = P_VYG_NBR OR
             (VYG_NBR IS NULL AND
              P_VYG_NBR IS NULL ))
      AND    (VYG_DT = P_VYG_DT OR
             (VYG_DT IS NULL AND
              P_VYG_DT IS NULL ));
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

### PU CGFK$QRY_SHPMTS_TRNFR_ITEMS_CN (Procedure, 81 lines)

```plsql
/* CGFK$QRY_SHPMTS_TRNFR_ITEMS_CN */
PROCEDURE CGFK$QRY_SHPMTS_TRNFR_ITEMS_CN(
   P_L_SHAG_AGNT_ARBC_NAME IN OUT VARCHAR2      /* Value in Item :SHPMTS_TRNFR_ITEMS_CNTNR.L_SHAG_AGNT_ARBC_NAME. */
  ,P_L_CNTT_CNTNR_TYPE     IN OUT VARCHAR2      /* Value in Item :SHPMTS_TRNFR_ITEMS_CNTNR.L_CNTT_CNTNR_TYPE.     */
  ,P_L_VCNTS_SHPG_AGNT_NBR IN OUT NUMBER        /* Value in Item :SHPMTS_TRNFR_ITEMS_CNTNR.L_VCNTS_SHPG_AGNT_NBR. */
  ,P_L_VCNTS_CNTNR_TYPE_CD IN OUT NUMBER        /* Value in Item :SHPMTS_TRNFR_ITEMS_CNTNR.L_VCNTS_CNTNR_TYPE_CD. */
  ,P_L_VCNTS_CNTNR_MRK     IN OUT VARCHAR2      /* Value in Item :SHPMTS_TRNFR_ITEMS_CNTNR.L_VCNTS_CNTNR_MRK.     */
  ,P_L_VB_SHPMT_TYPE_CD    IN OUT NUMBER        /* Value in Item :SHPMTS_TRNFR_ITEMS_CNTNR.L_VB_SHPMT_TYPE_CD.    */
  ,P_L_VB_BL_STA_CD        IN OUT NUMBER        /* Value in Item :SHPMTS_TRNFR_ITEMS_CNTNR.L_VB_BL_STA_CD.        */
  ,P_L_VB_DLVRY_PORT_CD    IN OUT NUMBER        /* Value in Item :SHPMTS_TRNFR_ITEMS_CNTNR.L_VB_DLVRY_PORT_CD.    */
  ,P_L_VB_BL_NBR           IN OUT VARCHAR2      /* Value in Item :SHPMTS_TRNFR_ITEMS_CNTNR.L_VB_BL_NBR.           */
  ,P_L_VBI_ITEM_STA_CD     IN OUT NUMBER        /* Value in Item :SHPMTS_TRNFR_ITEMS_CNTNR.L_VBI_ITEM_STA_CD.     */
  ,P_L_VBI_ITEM_MARK       IN OUT VARCHAR2      /* Value in Item :SHPMTS_TRNFR_ITEMS_CNTNR.L_VBI_ITEM_MARK.       */
  ,P_L_VBI_CNTNR_SEQ       IN OUT NUMBER        /* Value in Item :SHPMTS_TRNFR_ITEMS_CNTNR.L_VBI_CNTNR_SEQ.       */
  ,P_BL_SEQ                IN     NUMBER        /* Value in Item :SHPMTS_TRNFR_ITEMS_CNTNR.BL_SEQ.                */
  ,P_BL_ITEM_SEQ           IN     NUMBER        /* Value in Item :SHPMTS_TRNFR_ITEMS_CNTNR.BL_ITEM_SEQ.           */
  ,P_VSSL_MFST_DT          IN     DATE          /* Value in Item :SHPMTS_TRNFR_ITEMS_CNTNR.VSSL_MFST_DT.          */
  ,P_MFST_TYPE             IN     NUMBER        /* Value in Item :SHPMTS_TRNFR_ITEMS_CNTNR.MFST_TYPE.             */
  ,P_VSSL_MFST_NBR         IN     NUMBER        /* Value in Item :SHPMTS_TRNFR_ITEMS_CNTNR.VSSL_MFST_NBR.         */
  ,P_SRCE_PORT_CD          IN     NUMBER  ) IS  /* Value in Item :SHPMTS_TRNFR_ITEMS_CNTNR.SRCE_PORT_CD.          */
/* Query foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT L_VBI.CNTNR_SEQ
            ,L_VBI.ITEM_MARK
            ,L_VBI.ITEM_STA_CD
            ,L_VB.BL_NBR
            ,L_VB.DLVRY_PORT_CD
            ,L_VB.BL_STA_CD
            ,L_VB.SHPMT_TYPE_CD
            ,L_VCNTS.CNTNR_MRK
            ,L_VCNTS.CNTNR_TYPE_CD
            ,L_VCNTS.SHPG_AGNT_NBR
            ,L_CNTT.CNTNR_TYPE
            ,L_SHAG.AGNT_ARBC_NAME
      FROM   VSSL_BL_ITEMS L_VBI
            ,VSSL_BLS L_VB
            ,VSSL_CNTNRS L_VCNTS
            ,CNTNR_TYPES L_CNTT
            ,SHPG_AGNTS L_SHAG
      WHERE  L_VBI.PORT_CD = P_SRCE_PORT_CD
      AND    L_VBI.MFST_NBR = P_VSSL_MFST_NBR
      AND    L_VBI.MFST_TYPE = P_MFST_TYPE
      AND    L_VBI.MFST_DT = P_VSSL_MFST_DT
      AND    L_VBI.ITEM_SEQ = P_BL_ITEM_SEQ
      AND    L_VBI.BL_SEQ = P_BL_SEQ
      AND    L_VB.MFST_TYPE = L_VBI.MFST_TYPE
      AND    L_VB.MFST_NBR = L_VBI.MFST_NBR
      AND    L_VB.MFST_DT = L_VBI.MFST_DT
      AND    L_VB.BL_SEQ = L_VBI.BL_SEQ
      AND    L_VB.PORT_CD = L_VBI.PORT_CD
      AND    L_VCNTS.PORT_CD (+) = L_VBI.PORT_CD
      AND    L_VCNTS.MFST_NBR (+) = L_VBI.MFST_NBR
      AND    L_VCNTS.MFST_TYPE (+) = L_VBI.MFST_TYPE
      AND    L_VCNTS.MFST_DT (+) = L_VBI.MFST_DT
      AND    L_VCNTS.CNTNR_SEQ (+) = L_VBI.CNTNR_SEQ
      AND    L_CNTT.CNTNR_TYPE_CD (+) = L_VCNTS.CNTNR_TYPE_CD
      AND    L_SHAG.SHPG_AGNT_NBR (+) = L_VCNTS.SHPG_AGNT_NBR;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_L_VBI_CNTNR_SEQ
          , P_L_VBI_ITEM_MARK
          , P_L_VBI_ITEM_STA_CD
          , P_L_VB_BL_NBR
          , P_L_VB_DLVRY_PORT_CD
          , P_L_VB_BL_STA_CD
          , P_L_VB_SHPMT_TYPE_CD
          , P_L_VCNTS_CNTNR_MRK
          , P_L_VCNTS_CNTNR_TYPE_CD
          , P_L_VCNTS_SHPG_AGNT_NBR
          , P_L_CNTT_CNTNR_TYPE
          , P_L_SHAG_AGNT_ARBC_NAME;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGFK$CHK_TRNFR_MTHDS_TM_STL_FK (Procedure, 26 lines)

```plsql
/* CGFK$CHK_TRNFR_MTHDS_TM_STL_FK */
PROCEDURE CGFK$CHK_TRNFR_MTHDS_TM_STL_FK(
   P_VYG_DT       IN DATE        /* Value in Item :TRNFR_MTHDS.VYG_DT.       */
  ,P_VYG_NBR      IN NUMBER      /* Value in Item :TRNFR_MTHDS.VYG_NBR.      */
  ,P_SRCE_PORT_CD IN NUMBER) IS  /* Value in Item :TRNFR_MTHDS.SRCE_PORT_CD. */
/* Validate foreign key value/query lookup data. */
  CG$DUMMY VARCHAR2(1);
BEGIN
  DECLARE
    CURSOR C IS
      SELECT  '1'
      FROM   SHPMTS_TRNFR_LETRS
      WHERE  SRCE_PORT_CD = P_SRCE_PORT_CD
      AND    VYG_NBR = P_VYG_NBR
      AND    VYG_DT = P_VYG_DT;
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

### PU CGRI$CHK_SHPMTS_TRNFR_MFSTS (Procedure, 81 lines)

```plsql
/* CGRI$CHK_SHPMTS_TRNFR_MFSTS */
PROCEDURE CGRI$CHK_SHPMTS_TRNFR_MFSTS(
   P_CHECK_BOTH   IN BOOLEAN      /* Check FKs validated in BOTH (client/server)? */
  ,P_SRCE_PORT_CD IN NUMBER       /* Item value                                   */
  ,P_VYG_MFST_DT  IN DATE         /* Item value                                   */
  ,P_VYG_MFST_NBR IN NUMBER ) IS  /* Item value                                   */
/* Validate that the deletion of the record is permitted    */
/* by checking for the existence of rows in related tables. */
  CG$DUMMY VARCHAR2(1);  /* Dummy variable */
BEGIN
  /* Deletion of SHPMTS_TRNFR_MFSTS prevented if SEA_DLVY_ORDERS records exist */
  /* Foreign key(s): SDO_TM_FK                                                 */
  DECLARE
    CURSOR C IS
      SELECT  '1'
      FROM    SEA_DLVY_ORDERS SDO
      WHERE   SDO.MFST_PORT_CD = P_SRCE_PORT_CD
      AND     (SDO.VYG_MFST_DT = P_VYG_MFST_DT OR
              (SDO.VYG_MFST_DT IS NULL AND
               P_VYG_MFST_DT IS NULL ))
      AND     (SDO.VYG_MFST_NBR = P_VYG_MFST_NBR OR
              (SDO.VYG_MFST_NBR IS NULL AND
               P_VYG_MFST_NBR IS NULL ));
  BEGIN
    OPEN C;
    FETCH C
    INTO    CG$DUMMY;
    IF C%FOUND THEN
      CLOSE C;
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists', 'مانفيست رحلة نقل بضائع','اذن التسليم' ), 'E', 'OFG', 5);
      Des$Form_errors.RAISE_FAILURE;
    END IF;
    CLOSE C;
  END;

  /* Deletion of SHPMTS_TRNFR_MFSTS prevented if DELAY_SEA_DLVY_ORDERS records exist */
  /* Foreign key(s): DSD_TM_FK                                                       */
  DECLARE
    CURSOR C IS
      SELECT  '1'
      FROM    DELAY_SEA_DLVY_ORDERS DSD
      WHERE   (DSD.VYG_MFST_DT = P_VYG_MFST_DT OR
              (DSD.VYG_MFST_DT IS NULL AND
               P_VYG_MFST_DT IS NULL ))
      AND     (DSD.VYG_MFST_NBR = P_VYG_MFST_NBR OR
              (DSD.VYG_MFST_NBR IS NULL AND
               P_VYG_MFST_NBR IS NULL ))
      AND     DSD.MFST_PORT_CD = P_SRCE_PORT_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    CG$DUMMY;
    IF C%FOUND THEN
      CLOSE C;
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists', 'مانفيست رحلة نقل بضائع','اذن التسليم' ), 'E', 'OFG', 5);
      Des$Form_errors.RAISE_FAILURE;
    END IF;
    CLOSE C;
  END;

  /* Deletion of SHPMTS_TRNFR_MFSTS prevented if SHPMTS_TRNFR_ITEMS records exist */
  /* Foreign key(s): STI_TVM_FK                                                   */
  DECLARE
    CURSOR C IS
      SELECT  '1'
      FROM    SHPMTS_TRNFR_ITEMS STI
      WHERE   STI.VYG_MFST_NBR = P_VYG_MFST_NBR
      AND     STI.SRCE_PORT_CD = P_SRCE_PORT_CD
      AND     STI.VYG_MFST_DT = P_VYG_MFST_DT;
  BEGIN
    OPEN C;
    FETCH C
    INTO    CG$DUMMY;
    IF C%FOUND THEN
      CLOSE C;
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists', 'مانفيست رحلة','أصناف بمانفيست رحلة نقل' ), 'E', 'OFG', 5);
      Des$Form_errors.RAISE_FAILURE;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGTE$CHECK_CONSTRAINT_VIO (Function, 83 lines)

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
    IF (constraint_name = 'STV_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'جمرك الاصدار,رقم الرحلة,تاريخ الرحلة' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'SDP_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'رمز المنفذ' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'SDP_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'رمز المنفذ' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'IVM_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'مانفيست النقل,جمرك الباخرة,تاريخه' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'TVM_UK') THEN
      Des$Form_errors.PUSH('يوجد مانفيست نقل بنفس الرقم على نفس الرحلة', 'E', 'OFG', 0);
    ELSIF (constraint_name = 'SVM_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'الباخرةجمرك,رقم المانفيست,تاريخ المانفيس' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'VM_UK') THEN
      Des$Form_errors.PUSH('سبق تسجيل مانفيست لنفس الباخرة في نفس اليوم..تأكد من البيانات', 'E', 'OFG', 0);
    ELSIF (constraint_name = 'VM_ARVL_UK') THEN
      Des$Form_errors.PUSH('سبق تسجيل مانفيست لنفس الباخرة في نفس اليوم..تأكد من البيانات', 'E', 'OFG', 0);
    ELSIF (constraint_name = 'SHAG_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'رقم وكيل الشحن' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'SHAG_UK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', '' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'SHP_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'جمرك التسجيل,رمز الباخرة' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'SHP_UK') THEN
      Des$Form_errors.PUSH('لا يمكن اضافة باخرة بنفس الاسم و الجنسية أكثر من مرة', 'E', 'OFG', 0);
    ELSIF (constraint_name = 'SDP_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'رمز المنفذ' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'VMI_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'رمز الجمرك المانفيست,رقم مانفيست النقل,ت' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'VMI_OI_UK') THEN
      Des$Form_errors.PUSH('سبق نقل هذه البيانات من قبل ..لايمكن نقلها مره أخرى', 'E', 'OFG', 0);
    ELSIF (constraint_name = 'VBI_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'المسلسل الصنف,مسلسل البوليصة,رمز المنفذ,' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'SVC_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'جمرك التسجيل,نوع المانفيست,رقم المانفيست' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'SVCNTNR_UK') THEN
      Des$Form_errors.PUSH('عفوا..سبق تسجيل نفس العلامة المميزة للحاوية على نفس المانفيست', 'E', 'OFG', 0);
    ELSIF (constraint_name = 'CNTT_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'رمز نوع الحاوية' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'VB_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'مسلسل البوليصة,رمز المنفذ,رقم المانفيست,' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'VB_BL_NBR_UK') THEN
      Des$Form_errors.PUSH('لا يمكن تكرار الرقم الأصلي للبوليصة على نفس المانفيست', 'E', 'OFG', 0);
    ELSIF (constraint_name = 'BO_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'رقم المالك' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'SHAG_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'رقم وكيل الشحن' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'SHAG_UK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', '' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'TM_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'رمز المنفذ,مسلسل,Vyg Nbr,تاريخ الرحلة' ), 'E', 'OFG', 6);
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

### PU SET_DEST_PORT (Function, 185 lines)

```plsql
/*FUNCTION SET_DEST_PORT RETURN BOOLEAN IS
	DEST_PORT VARCHAR2(100);
BEGIN

DEST_PORT := :SHPMTS_TRNFR_LETRS.DEST_PORT_CD;


	UPDATE SHPMTS_TRNFR_LETRS
	SET DEST_PORT_CD = DEST_PORT
	WHERE SRCE_PORT_CD = :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD
	AND VYG_NBR = :SHPMTS_TRNFR_LETRS.VYG_NBR
	AND VYG_DT = :SHPMTS_TRNFR_LETRS.VYG_DT;


	UPDATE SHPMTS_TRNFR_MFSTS
	SET DEST_PORT_CD = DEST_PORT
	WHERE SRCE_PORT_CD = :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD
	AND VYG_NBR = :SHPMTS_TRNFR_LETRS.VYG_NBR
	AND VYG_DT = :SHPMTS_TRNFR_LETRS.VYG_DT;


	UPDATE SHPMTS_TRNFR_ITEMS
	SET DEST_PORT_CD = DEST_PORT
	WHERE SRCE_PORT_CD = :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD
	AND VYG_NBR = :SHPMTS_TRNFR_LETRS.VYG_NBR
	AND VYG_DT = :SHPMTS_TRNFR_LETRS.VYG_DT;



	UPDATE VSSL_BL_ITEMS VBI
	SET DEST_PORT_CD = DEST_PORT
	WHERE EXISTS ( SELECT NULL
  			    FROM SHPMTS_TRNFR_ITEMS STI
			    WHERE STI.SRCE_PORT_CD = :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD
			    AND STI.VYG_NBR = :SHPMTS_TRNFR_LETRS.VYG_NBR
			    AND STI.VYG_DT = :SHPMTS_TRNFR_LETRS.VYG_DT
			    AND VBI.PORT_CD = STI.SRCE_PORT_CD
			    AND VBI.MFST_TYPE = STI.MFST_TYPE
			   AND VBI.MFST_NBR = STI.VSSL_MFST_NBR
			   AND VBI.MFST_DT = STI.VSSL_MFST_DT
			   AND VBI.BL_SEQ = STI.BL_SEQ);


	UPDATE VSSL_BLS VB
	SET DEST_PORT_CD = DEST_PORT
	WHERE EXISTS ( SELECT NULL
  			    FROM SHPMTS_TRNFR_ITEMS STI
			    WHERE STI.SRCE_PORT_CD = :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD
			    AND STI.VYG_NBR = :SHPMTS_TRNFR_LETRS.VYG_NBR
			    AND STI.VYG_DT = :SHPMTS_TRNFR_LETRS.VYG_DT
			    AND VB.PORT_CD = STI.SRCE_PORT_CD
			    AND VB.MFST_TYPE = STI.MFST_TYPE
			   AND VB.MFST_NBR = STI.VSSL_MFST_NBR
			   AND VB.MFST_DT = STI.VSSL_MFST_DT
			   AND VB.BL_SEQ = STI.BL_SEQ);


	UPDATE BL_OWNERS BO
	SET DEST_PORT_CD = DEST_PORT
	WHERE EXISTS ( SELECT NULL
  			    FROM SHPMTS_TRNFR_ITEMS STI,VSSL_BLS VB
			    WHERE STI.SRCE_PORT_CD = :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD
			    AND STI.VYG_NBR = :SHPMTS_TRNFR_LETRS.VYG_NBR
			    AND STI.VYG_DT = :SHPMTS_TRNFR_LETRS.VYG_DT
			    AND VB.PORT_CD = STI.SRCE_PORT_CD
			    AND VB.MFST_TYPE = STI.MFST_TYPE
			   AND VB.MFST_NBR = STI.VSSL_MFST_NBR
			   AND VB.MFST_DT = STI.VSSL_MFST_DT
			   AND VB.BL_SEQ = STI.BL_SEQ
			   AND BO.PORT_CD = VB.PORT_CD
			    AND BO.MFST_TYPE = VB.MFST_TYPE
			   AND BO.MFST_NBR = VB.MFST_NBR
			   AND BO.MFST_DT = VB.MFST_DT
			   AND BO.OWNER_NBR = VB.OWNER_NBR
			);


	UPDATE VSSL_CNTNRS VC
	SET DEST_PORT_CD = DEST_PORT
	WHERE EXISTS ( SELECT NULL
  			    FROM SHPMTS_TRNFR_ITEMS STI,VSSL_BL_ITEMS VBI
			    WHERE STI.SRCE_PORT_CD = :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD
			    AND STI.VYG_NBR = :SHPMTS_TRNFR_LETRS.VYG_NBR
			    AND STI.VYG_DT = :SHPMTS_TRNFR_LETRS.VYG_DT
			    AND VBI.PORT_CD = STI.SRCE_PORT_CD
			    AND VBI.MFST_TYPE = STI.MFST_TYPE
			   AND VBI.MFST_NBR = STI.VSSL_MFST_NBR
			   AND VBI.MFST_DT = STI.VSSL_MFST_DT
			   AND VBI.BL_SEQ = STI.BL_SEQ
			   AND VBI.ITEM_SEQ = STI.BL_ITEM_SEQ
			   AND VC.PORT_CD = VBI.PORT_CD
			    AND VC.MFST_TYPE = VBI.MFST_TYPE
			   AND VC.MFST_NBR = VBI.MFST_NBR
			   AND VC.MFST_DT = VBI.MFST_DT
			   AND VC.CNTNR_SEQ = VBI.CNTNR_SEQ
			);


	UPDATE VSSL_MFSTS VM
	SET DEST_PORT_CD = DEST_PORT
	WHERE EXISTS ( SELECT NULL
  			    FROM SHPMTS_TRNFR_MFSTS STM
			    WHERE STM.SRCE_PORT_CD = :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD
			    AND STM.VYG_NBR = :SHPMTS_TRNFR_LETRS.VYG_NBR
			    AND STM.VYG_DT = :SHPMTS_TRNFR_LETRS.VYG_DT
			    AND VM.PORT_CD = STM.SRCE_PORT_CD
			    AND VM.MFST_TYPE = STM.VSSL_MFST_TYPE
			   AND VM.MFST_NBR = STM.VSSL_MFST_NBR
			   AND VM.MFST_DT = STM.VSSL_MFST_DT
			);

	UPDATE SHIPS SHP
	SET DEST_PORT_CD = DEST_PORT
	WHERE EXISTS ( SELECT NULL
  			    FROM SHPMTS_TRNFR_MFSTS STM,VSSL_MFSTS VM
			    WHERE STM.SRCE_PORT_CD = :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD
			    AND STM.VYG_NBR = :SHPMTS_TRNFR_LETRS.VYG_NBR
			    AND STM.VYG_DT = :SHPMTS_TRNFR_LETRS.VYG_DT
			    AND VM.PORT_CD = STM.SRCE_PORT_CD
			    AND VM.MFST_TYPE = STM.VSSL_MFST_TYPE
			   AND VM.MFST_NBR = STM.VSSL_MFST_NBR
			   AND VM.MFST_DT = STM.VSSL_MFST_DT
			   AND SHP.PORT_CD = VM.PORT_CD
			   AND SHP.SHIP_CD = VM.SHIP_CD
			);


	UPDATE MFST_FRAMES MF
	SET DEST_PORT_CD = DEST_PORT
	WHERE EXISTS ( SELECT NULL
  			    FROM SHPMTS_TRNFR_MFSTS STM
			    WHERE STM.SRCE_PORT_CD = :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD
			    AND STM.VYG_NBR = :SHPMTS_TRNFR_LETRS.VYG_NBR
			    AND STM.VYG_DT = :SHPMTS_TRNFR_LETRS.VYG_DT
			    AND MF.PORT_CD = STM.SRCE_PORT_CD
			    AND MF.MFST_TYPE = STM.VSSL_MFST_TYPE
			   AND MF.MFST_NBR = STM.VSSL_MFST_NBR
			   AND MF.MFST_DT = STM.VSSL_MFST_DT
			   );

	UPDATE MFST_ROUTES MR
	SET DEST_PORT_CD = DEST_PORT
	WHERE EXISTS ( SELECT NULL
  			    FROM SHPMTS_TRNFR_MFSTS STM
			    WHERE STM.SRCE_PORT_CD = :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD
			    AND STM.VYG_NBR = :SHPMTS_TRNFR_LETRS.VYG_NBR
			    AND STM.VYG_DT = :SHPMTS_TRNFR_LETRS.VYG_DT
			    AND MR.PORT_CD = STM.SRCE_PORT_CD
			    AND MR.MFST_TYPE = STM.VSSL_MFST_TYPE
			   AND MR.MFST_NBR = STM.VSSL_MFST_NBR
			   AND MR.MFST_DT = STM.VSSL_MFST_DT
			   );

RETURN TRUE;

EXCEPTION
		WHEN NO_DATA_FOUND THEN RETURN FALSE;
		WHEN OTHERS THEN RETURN FALSE;
END;*/


FUNCTION SET_DEST_PORT RETURN BOOLEAN IS
	DEST_PORT VARCHAR2(100);
BEGIN

DEST_PORT := :SHPMTS_TRNFR_LETRS.DEST_PORT_CD;

SET_DEST_PORT_CD(:SHPMTS_TRNFR_LETRS.SRCE_PORT_CD,:SHPMTS_TRNFR_LETRS.VYG_NBR,:SHPMTS_TRNFR_LETRS.VYG_DT,DEST_PORT);

RETURN TRUE;

EXCEPTION
		WHEN NO_DATA_FOUND THEN
			message('no_data');
			message('no_data');
			 RETURN FALSE;
		WHEN OTHERS THEN
			message('others');
			message('others');
			message(dbms_error_text);
			message(dbms_error_text);
			 RETURN FALSE;


END;
```

### PU RE_OPEN_VYG_BLS (Function, 51 lines)

```plsql
FUNCTION RE_OPEN_VYG_BLS RETURN BOOLEAN IS
BEGIN

/*	UPDATE VSSL_BLS VB
 	SET BL_STA_CD = 21
	WHERE  EXISTS (SELECT DISTINCT TI.SRCE_PORT_CD,TI.MFST_TYPE,TI.VSSL_MFST_NBR,
				TI.VSSL_MFST_DT,TI.BL_SEQ
			 FROM SHPMTS_TRNFR_ITEMS TI,SHPMTS_TRNFR_MFSTS TM
			WHERE TM.SRCE_PORT_CD = :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD
			AND TM.VYG_NBR	= :SHPMTS_TRNFR_LETRS.VYG_NBR
			AND TM.VYG_DT	= :SHPMTS_TRNFR_LETRS.VYG_DT
			AND TI.SRCE_PORT_CD = TM.SRCE_PORT_CD
			AND TI.VYG_MFST_NBR = TM.VYG_MFST_NBR
		 	AND TI.VYG_MFST_DT 	  = TM.VYG_MFST_DT
			AND VB.PORT_CD = TI.SRCE_PORT_CD
			AND VB.MFST_TYPE = TI.MFST_TYPE
			AND VB.MFST_NBR = TI.VSSL_MFST_NBR
			AND VB.MFST_DT = TI.VSSL_MFST_DT
			AND VB.BL_SEQ = TI.BL_SEQ
			);

 UPDATE VSSL_BL_ITEMS VBI
 	SET ITEM_STA_CD = 1
	WHERE  EXISTS (SELECT 1
			 FROM SHPMTS_TRNFR_ITEMS TI,SHPMTS_TRNFR_MFSTS TM
			WHERE TM.SRCE_PORT_CD = :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD
			AND TM.VYG_NBR	= :SHPMTS_TRNFR_LETRS.VYG_NBR
			AND TM.VYG_DT	= :SHPMTS_TRNFR_LETRS.VYG_DT
			AND TI.SRCE_PORT_CD = TM.SRCE_PORT_CD
			AND TI.VYG_MFST_NBR = TM.VYG_MFST_NBR
		 	AND TI.VYG_MFST_DT 	  = TM.VYG_MFST_DT
			AND VBI.PORT_CD = TI.SRCE_PORT_CD
			AND VBI.MFST_TYPE = TI.MFST_TYPE
			AND VBI.MFST_NBR = TI.VSSL_MFST_NBR
			AND VBI.MFST_DT = TI.VSSL_MFST_DT
			AND VBI.BL_SEQ = TI.BL_SEQ
			AND VBI.ITEM_SEQ = TI.BL_ITEM_SEQ
			);


--	FOR UPDATE OF BL_STA_CD;*/
 RE_OPEN_VYG_BILLS(:SHPMTS_TRNFR_LETRS.SRCE_PORT_CD,:SHPMTS_TRNFR_LETRS.VYG_NBR,:SHPMTS_TRNFR_LETRS.VYG_DT);
 RETURN TRUE;

EXCEPTION
	WHEN NO_DATA_FOUND THEN
		--STR.DISPALERT('لم يمكن اعادة حالة بوالص الرحلة الى مفتحات','ERROR');
		STR.DISPARBMSG(18,241,'ERROR');
		RETURN FALSE;

END;
```

### PU RE_OPEN_ADD_VYG_BILLS (Function, 11 lines)

```plsql
FUNCTION RE_OPEN_ADD_VYG_BILLS RETURN BOOLEAN IS
BEGIN

 RE_OPEN_ADD_VYG_BLS(:SHPMTS_TRNFR_LETRS.SRCE_PORT_CD,:SHPMTS_TRNFR_LETRS.VYG_NBR,:SHPMTS_TRNFR_LETRS.VYG_DT);
 RETURN TRUE;
EXCEPTION
 WHEN NO_DATA_FOUND THEN
  --STR.DISPALERT('لم يمكن اعادة حالة بوالص الرحلة الى مفتحات','ERROR');
  STR.DISPARBMSG(18,241,'ERROR');
  RETURN FALSE;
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

Add_Parameter(pl_id, 'P_MFST_STAT', TEXT_PARAMETER, 4);

Add_Parameter(pl_id, 'P_MFST_PORT_CD', TEXT_PARAMETER, :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD);
Add_Parameter(pl_id, 'P_MFST_NBR', TEXT_PARAMETER, :SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR);
Add_Parameter(pl_id, 'P_MFST_DT', TEXT_PARAMETER, :SHPMTS_TRNFR_MFSTS.VSSL_MFST_DT);
--Add_Parameter(pl_id, 'P_MFST_TYPE', TEXT_PARAMETER, 1);
Add_Parameter(pl_id, 'P_BL_SEQ', TEXT_PARAMETER, :SHPMTS_TRNFR_ITEMS.BL_SEQ);


 END;
```

### PU GET_NEXT_TI_SEQ (Function, 25 lines)

```plsql
FUNCTION GET_NEXT_TI_SEQ RETURN NUMBER IS
LAST_SEQ NUMBER := 0;
BEGIN
 IF :PARAMETER.P_PORT_TYPE = 2 THEN
	SELECT NVL(MAX(PRCSD_ITEM_SEQ),1000)
	INTO LAST_SEQ
	FROM SHPMTS_TRNFR_ITEMS
	WHERE SRCE_PORT_CD = :SHPMTS_TRNFR_ITEMS.SRCE_PORT_CD
	AND VYG_MFST_NBR = :SHPMTS_TRNFR_ITEMS.VYG_MFST_NBR
	AND VYG_MFST_DT = :SHPMTS_TRNFR_ITEMS.VYG_MFST_DT;
 ELSE
	SELECT NVL(MAX(PRCSD_ITEM_SEQ),0)
	INTO LAST_SEQ
	FROM SHPMTS_TRNFR_ITEMS
	WHERE SRCE_PORT_CD = :SHPMTS_TRNFR_ITEMS.SRCE_PORT_CD
	AND VYG_MFST_NBR = :SHPMTS_TRNFR_ITEMS.VYG_MFST_NBR
	AND VYG_MFST_DT = :SHPMTS_TRNFR_ITEMS.VYG_MFST_DT;
 END IF;

RETURN LAST_SEQ+1;

EXCEPTION
	WHEN NO_DATA_FOUND THEN
	 RETURN 1;
END;
```

### PU GET_CNTNR_ATTACHED_VYG_MSG (Function, 42 lines)

```plsql
FUNCTION GET_CNTNR_ATTACHED_VYG_MSG(V_PORT_CD IN NUMBER,V_MFST_TYPE IN NUMBER,V_MFST_NBR IN NUMBER,V_MFST_DT IN DATE,V_CNTNR_SEQ IN NUMBER) RETURN BOOLEAN
IS
V_VYG_NBR NUMBER := NULL;
V_VYG_MFST_NBR NUMBER := NULL;
V_VYG_DT DATE;
V_VYG_MFST_DT DATE;
VYG_DT VARCHAR2(30);
VYG_MFST_DT VARCHAR2(30);

BEGIN
	SELECT TM.VYG_MFST_NBR,TM.VYG_MFST_DT,TM.VYG_NBR,TM.VYG_DT
	INTO V_VYG_MFST_NBR,V_VYG_MFST_DT,V_VYG_NBR,V_VYG_DT
	FROM VSSL_BL_ITEMS VBI,SHPMTS_TRNFR_ITEMS TI,SHPMTS_TRNFR_MFSTS TM
	WHERE
	VBI.PORT_CD = V_PORT_CD
	AND VBI.MFST_TYPE = 1
	AND VBI.MFST_NBR = V_MFST_NBR
	AND VBI.MFST_DT = V_MFST_DT
	AND VBI.CNTNR_SEQ = V_CNTNR_SEQ
	AND ROWNUM = 1
	AND VBI.PORT_CD=TI.SRCE_PORT_CD
	AND VBI.MFST_TYPE=TI.MFST_TYPE
	AND VBI.MFST_NBR=TI.VSSL_MFST_NBR
	AND VBI.MFST_DT=TI.VSSL_MFST_DT
	AND VBI.BL_SEQ = TI.BL_SEQ
	AND TM.SRCE_PORT_CD = TI.SRCE_PORT_CD
	AND TM.VYG_MFST_NBR = TI.VYG_MFST_NBR
	AND TM.VYG_MFST_DT = TI.VYG_MFST_DT;

	VYG_DT := TO_CHAR(V_VYG_DT,'MI-MM-YYYY');
	VYG_MFST_DT := TO_CHAR(V_VYG_MFST_DT,'MI-MM-YYYY');
	STR.DISPALERT('الحاوية مرتبطة على الرحلة رقم '||V_VYG_NBR||'  بتاريخ '||VYG_DT||' بالمانفيست رقم '||V_VYG_MFST_NBR||' بتاريخ '||VYG_MFST_DT, 'INFORMATION');
		RETURN TRUE;





EXCEPTION
	WHEN NO_DATA_FOUND THEN RETURN FALSE;

END;
```

### PU FILL_PORT_FLDS (Procedure, 19 lines)

```plsql
PROCEDURE FILL_PORT_FLDS IS
BEGIN

	IF :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD IS NOT NULL
	THEN
		SELECT PORT_NAME INTO :VYG_PORT_NAME FROM SD_PORTS
		WHERE PORT_CD = :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD;
	END IF;

	IF :SHPMTS_TRNFR_LETRS.DEST_PORT_CD IS NOT NULL
	THEN
		SELECT PORT_NAME INTO :DEST_PORT_NAME FROM SD_PORTS
		WHERE PORT_CD = :SHPMTS_TRNFR_LETRS.DEST_PORT_CD;
	END IF;


EXCEPTION
	WHEN NO_DATA_FOUND THEN NULL;
END;
```

### PU EXEC_FUNS (Procedure, 277 lines)

```plsql
PROCEDURE exec_funs(f_code IN VARCHAR2) IS
 	ACTV_RET BOOLEAN;
 	PKEY VARCHAR2(200);
	 TEMP NUMBER;
	NEW_STA NUMBER;
	MESSAGE_LEVEL NUMBER := :SYSTEM.MESSAGE_LEVEL;
	pl_id   ParamList;
BEGIN

IF GET_BLOCK_PROPERTY('SHPMTS_TRNFR_LETRS',UPDATE_ALLOWED) = 'FALSE'
THEN
 	 INTRFACE.MAKE_BLOCK_FULL_OPERATION('SHPMTS_TRNFR_LETRS',FALSE,TRUE,FALSE);
 END IF;

IF F_CODE = 'DSP_BLS'
 THEN
	DSP_BLS(0);
ELSIF F_CODE = 'DSP_SHRTG_BLS'
 THEN
	DSP_BLS(1);

 ELSIF F_CODE = 'DSP_CNTNRS'
 THEN
 	DSP_CNTNRS;
 ELSIF F_CODE = 'DSP_CHASIH'
 THEN
 	DSP_CHASIH;

 ELSIF F_CODE = 'TRNFR2DEST'
 THEN
	IF SET_DEST_PORT
	THEN
 		:SHPMTS_TRNFR_LETRS.VYG_STA_CD := 6;
		:GLOBAL.FROM_EXEC_FUNS := 1;
		PKEY := :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD || '!' || :SHPMTS_TRNFR_LETRS.VYG_NBR || '!' || :SHPMTS_TRNFR_LETRS.VYG_DT;
		ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,12,8,PKEY);
		IF ACTV_RET = FALSE
		THEN
	  		RAISE FORM_TRIGGER_FAILURE;
		END IF;
		COMMIT;
	END IF;
	:GLOBAL.FROM_EXEC_FUNS := 0;

 ELSIF F_CODE = 'TRNFR2AGNT'
 THEN
 	:SHPMTS_TRNFR_LETRS.VYG_STA_CD := 1;
	:GLOBAL.FROM_EXEC_FUNS := 1;
	PKEY := :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD || '!' || :SHPMTS_TRNFR_LETRS.VYG_NBR || '!' || :SHPMTS_TRNFR_LETRS.VYG_DT;
	ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,12,4,PKEY);
	IF ACTV_RET = FALSE THEN
	RAISE FORM_TRIGGER_FAILURE;
	END IF;
	COMMIT;
	:GLOBAL.FROM_EXEC_FUNS := 0;

 ELSIF F_CODE = 'TRNFR2REVIEW'
 THEN

	-- ADDED ON 20-01-2003 TO Check PCL/LCL CONTAINER BLS
	CHK_MANY_BLS_CNTNRS;

	IF :SHPMTS_TRNFR_LETRS.DEST_PORT_CD = :PARAMETER.P_CURR_PORT_CD
	THEN NEW_STA := 22;
	ELSE  NEW_STA := 2;
	END IF;

 	:SHPMTS_TRNFR_LETRS.VYG_STA_CD := NEW_STA;
	:GLOBAL.FROM_EXEC_FUNS := 1;
	PKEY := :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD || '!' || :SHPMTS_TRNFR_LETRS.VYG_NBR || '!' || :SHPMTS_TRNFR_LETRS.VYG_DT;
	ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,12,5,PKEY);
	IF ACTV_RET = FALSE THEN
		RAISE FORM_TRIGGER_FAILURE;
	END IF;
	COMMIT;
	:GLOBAL.FROM_EXEC_FUNS := 0;

 ELSIF F_CODE = 'ADD_VYG_BLS'
 THEN
	IF :SHPMTS_TRNFR_LETRS.DEST_PORT_CD = :PARAMETER.P_CURR_PORT_CD
	THEN NEW_STA := 22;
	ELSE  NEW_STA := 7;
	END IF;

 	:SHPMTS_TRNFR_LETRS.VYG_STA_CD := NEW_STA;
	:GLOBAL.FROM_EXEC_FUNS := 1;
	PKEY := :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD || '!' || :SHPMTS_TRNFR_LETRS.VYG_NBR || '!' || :SHPMTS_TRNFR_LETRS.VYG_DT;
	ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,12,11,PKEY);
	IF ACTV_RET = FALSE THEN
		RAISE FORM_TRIGGER_FAILURE;
	END IF;
	COMMIT;
	:GLOBAL.FROM_EXEC_FUNS := 0;



 ELSIF F_CODE = 'RE_OPEN_VYG_BLS'
 THEN
	IF RE_OPEN_VYG_BLS
	THEN
		:SHPMTS_TRNFR_LETRS.VYG_STA_CD := 24;
		:GLOBAL.FROM_EXEC_FUNS := 1;
		PKEY := :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD || '!' || :SHPMTS_TRNFR_LETRS.VYG_NBR || '!' || :SHPMTS_TRNFR_LETRS.VYG_DT;
		ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,12,10,PKEY);
		IF ACTV_RET = FALSE THEN
			RAISE FORM_TRIGGER_FAILURE;
		END IF;
		COMMIT;
		:GLOBAL.FROM_EXEC_FUNS := 0;
	END IF;
 ELSIF F_CODE = 'RE_OPEN_ADD_VYG_BLS'
 THEN
	IF RE_OPEN_ADD_VYG_BILLS
	THEN
		:SYSTEM.MESSAGE_LEVEL := 25;
		COMMIT;
		:SYSTEM.MESSAGE_LEVEL := MESSAGE_LEVEL;
		--MESSAGE('تم استلام البوالص الملحقة بالرحلة');
		--MESSAGE('تم استلام البوالص الملحقة بالرحلة');
		STR.DISPARBMSG(18,242,'ERROR');
	END IF;

 ELSIF F_CODE = 'BACK4CRRCT'
 THEN
	IF :SHPMTS_TRNFR_LETRS.DEST_PORT_CD = :PARAMETER.P_CURR_PORT_CD
	THEN NEW_STA := 25;
	ELSE  NEW_STA := 5;
	END IF;
 	:SHPMTS_TRNFR_LETRS.VYG_STA_CD := NEW_STA;
	:GLOBAL.FROM_EXEC_FUNS := 1;
	PKEY := :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD || '!' || :SHPMTS_TRNFR_LETRS.VYG_NBR || '!' || :SHPMTS_TRNFR_LETRS.VYG_DT;
	ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,12,9,PKEY);
	IF ACTV_RET = FALSE THEN
		RAISE FORM_TRIGGER_FAILURE;
	END IF;
	COMMIT;
	:GLOBAL.FROM_EXEC_FUNS := 0;

 ELSIF F_CODE = 'ACCEPT_VYG'
 THEN
 	SELECT COUNT(*) INTO TEMP FROM DUAL WHERE EXISTS
		  (SELECT * FROM SHPMTS_TRNFR_MFSTS,SHPMTS_TRNFR_ITEMS
		   WHERE SHPMTS_TRNFR_MFSTS.SRCE_PORT_CD = SHPMTS_TRNFR_ITEMS.SRCE_PORT_CD AND
		         SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR = SHPMTS_TRNFR_ITEMS.VYG_MFST_NBR AND
		         SHPMTS_TRNFR_MFSTS.VYG_MFST_DT = SHPMTS_TRNFR_ITEMS.VYG_MFST_DT AND
		         SHPMTS_TRNFR_MFSTS.SRCE_PORT_CD = :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD AND
		         SHPMTS_TRNFR_MFSTS.VYG_NBR = :SHPMTS_TRNFR_LETRS.VYG_NBR AND
		         SHPMTS_TRNFR_MFSTS.VYG_DT = :SHPMTS_TRNFR_LETRS.VYG_DT);
	  IF TEMP = 0 THEN
		  --MESSAGE('لا يمكن قبول الرحلة. لا يوجد بوالص مربوطة.');
		  --MESSAGE('لا يمكن قبول الرحلة. لا يوجد بوالص مربوطة.');
		  STR.DISPARBMSG(18,243,'ERROR');
	  ELSE
		-- ADDED ON 20-01-2003 TO Check PCL/LCL CONTAINER BLS
		CHK_MANY_BLS_CNTNRS;

		IF :SHPMTS_TRNFR_LETRS.DEST_PORT_CD = :PARAMETER.P_CURR_PORT_CD
		THEN NEW_STA := 24;
		ELSE  NEW_STA := 4;
		END IF;

		:SHPMTS_TRNFR_LETRS.VYG_STA_CD := NEW_STA;
		:GLOBAL.FROM_EXEC_FUNS := 1;
		PKEY := :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD || '!' || :SHPMTS_TRNFR_LETRS.VYG_NBR || '!' || :SHPMTS_TRNFR_LETRS.VYG_DT;
		ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,12,6,PKEY);
		IF ACTV_RET = FALSE THEN
			RAISE FORM_TRIGGER_FAILURE;
		END IF;
		/*DECLARE
			CURSOR VYG_BLS IS
				SELECT DISTINCT VB.PORT_CD,VB.MFST_TYPE,VB.MFST_NBR,VB.MFST_DT,VB.BL_SEQ,VB.BL_NBR
				FROM SHPMTS_TRNFR_MFSTS STM,SHPMTS_TRNFR_ITEMS STI,VSSL_BLS VB
				WHERE
			      STM.SRCE_PORT_CD = :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD AND
				STM.VYG_NBR = :SHPMTS_TRNFR_LETRS.VYG_NBR AND
			      STM.VYG_DT = :SHPMTS_TRNFR_LETRS.VYG_DT AND
				STM.SRCE_PORT_CD = STI.SRCE_PORT_CD AND
			      STM.VYG_MFST_NBR = STI.VYG_MFST_NBR AND
			      STM.VYG_MFST_DT = STI.VYG_MFST_DT AND
				STI.SRCE_PORT_CD = VB.PORT_CD AND
				STI.MFST_TYPE = VB.MFST_TYPE AND
				STI.VSSL_MFST_NBR = VB.MFST_NBR AND
				STI.VSSL_MFST_DT = VB.MFST_DT AND
				STI.BL_SEQ = VB.BL_SEQ AND
				VB.BL_STA_CD <> 33;
			CURSOR BL_CNTNRS(ARG_PORT_CD IN NUMBER,ARG_MFST_TYPE IN NUMBER,ARG_MFST_NBR IN NUMBER
						,ARG_MFST_DT IN DATE,ARG_BL_SEQ IN NUMBER) IS
				SELECT DISTINCT CNTNR_MRK
				FROM VSSL_BL_ITEMS VBI,VSSL_CNTNRS VC
				WHERE VBI.PORT_CD = ARG_PORT_CD
				AND VBI.MFST_TYPE = ARG_MFST_TYPE
				AND VBI.MFST_NBR = ARG_MFST_NBR
				AND VBI.MFST_DT = ARG_MFST_DT
				AND VBI.BL_SEQ = ARG_BL_SEQ
				AND VBI.PORT_CD = VC.PORT_CD
				AND VBI.MFST_TYPE = VC.MFST_TYPE
				AND VBI.MFST_NBR = VC.MFST_NBR
				AND VBI.MFST_DT = VC.MFST_DT
				AND VBI.CNTNR_SEQ = VC.CNTNR_SEQ;
			INSTS_FOUND NUMBER := 0;
		BEGIN
		     FOR R IN VYG_BLS LOOP
		      IF NOT SEA_SHPMT.CHK_BL_INSTS(R.BL_NBR,4) THEN
		       UPDATE VSSL_BLS SET BL_STA_CD = 33
 			 WHERE PORT_CD = R.PORT_CD AND MFST_TYPE = R.MFST_TYPE AND MFST_NBR = R.MFST_NBR
		       AND MFST_DT = R.MFST_DT AND BL_SEQ = R.BL_SEQ;
		       INSTS_FOUND := INSTS_FOUND + 1;
		      ELSE
		       FOR N IN BL_CNTNRS(R.PORT_CD,R.MFST_TYPE,R.MFST_NBR,R.MFST_DT,R.BL_SEQ) LOOP
		        IF NOT SEA_SHPMT.CHK_CNTNR_INSTS(N.CNTNR_MRK,4) THEN
		         UPDATE VSSL_BLS SET BL_STA_CD = 33
		         WHERE PORT_CD = R.PORT_CD AND MFST_TYPE = R.MFST_TYPE AND MFST_NBR = R.MFST_NBR
		         AND MFST_DT = R.MFST_DT AND BL_SEQ = R.BL_SEQ;
		         INSTS_FOUND := INSTS_FOUND + 1;
		         EXIT;
		        END IF;
		     	 END LOOP;
		      END IF;
		     END LOOP;
		     IF INSTS_FOUND > 0 THEN
		      --STR.DISPALERT('يوجد تعليمات على بوليصة أو أكثر بالرحلة. سيتم تغيير حالة هذه البوالص إلى معروضة على مكتب التعليمات','INFORMATION');
			STR.DISPARBMSG(18,316,'INFORMATION');
		     END IF;
		END;*/
		COMMIT;
		:GLOBAL.FROM_EXEC_FUNS := 0;
	  END IF;
 ELSIF F_CODE = 'REJECT_VYG'
 THEN
	IF :SHPMTS_TRNFR_LETRS.DEST_PORT_CD = :PARAMETER.P_CURR_PORT_CD
	THEN NEW_STA := 23;
	ELSE  NEW_STA := 3;
	END IF;

 	 :SHPMTS_TRNFR_LETRS.VYG_STA_CD :=NEW_STA;
	 :GLOBAL.FROM_EXEC_FUNS := 1;
	 PKEY := :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD || '!' || :SHPMTS_TRNFR_LETRS.VYG_NBR || '!' || :SHPMTS_TRNFR_LETRS.VYG_DT;
	 ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,12,7,PKEY);
	 IF ACTV_RET = FALSE THEN
	 	RAISE FORM_TRIGGER_FAILURE;
	 END IF;
	 COMMIT;
	 :GLOBAL.FROM_EXEC_FUNS := 0;
 ELSIF F_CODE = 'REVIW_BL'
 THEN
 	OPEN_MFST_DTLS_FRM;
 ELSIF F_CODE = 'CD45_OPEN_JRNLS_FRM' THEN
  pl_id := Get_Parameter_List('TMPLT_MOD_CALL');
  IF Id_Null(pl_id) THEN
   Str.Dispalert('Error FIND parameter list TMPLT_MOD_CALL', 'SYSTEM_ERROR');
   RAISE Form_Trigger_Failure;
  END IF;
  Add_Parameter(pl_id, 'P_MFST_PORT_CD', TEXT_PARAMETER, :SHPMTS_TRNFR_ITEMS.SRCE_PORT_CD);
  Add_Parameter(pl_id, 'P_MFST_NBR', TEXT_PARAMETER, :SHPMTS_TRNFR_ITEMS.VSSL_MFST_NBR);
  Add_Parameter(pl_id, 'P_MFST_DT', TEXT_PARAMETER, :SHPMTS_TRNFR_ITEMS.VSSL_MFST_DT);
  Add_Parameter(pl_id, 'P_MFST_TYPE', TEXT_PARAMETER, :SHPMTS_TRNFR_ITEMS.MFST_TYPE);
  Add_Parameter(pl_id, 'P_BL_SEQ', TEXT_PARAMETER, :SHPMTS_TRNFR_ITEMS.BL_SEQ);
 ELSIF F_CODE = 'PRINT_VYG'
THEN
	CALL_REP(1);
ELSIF F_CODE = 'PRINT_VYG_MFST'
THEN
	CALL_REP(2);
 END IF;

 IF GET_BLOCK_PROPERTY('SHPMTS_TRNFR_LETRS',INSERT_ALLOWED) = 'FALSE'
 THEN
 	 INTRFACE.MAKE_BLOCK_QUERY_ONLY('SHPMTS_TRNFR_LETRS');
 END IF;

 CHK_USR_STAT;



EXCEPTION
	WHEN NO_DATA_FOUND THEN NULL;
END;
```

### PU DSP_TOTALS (Procedure, 117 lines)

```plsql
/*PROCEDURE DSP_TOTALS IS

	VYG_MFSTS_TOT	NUMBER := 0;
	CNTNR_TOT	   	NUMBER := 0;
	BL_TOT	      NUMBER := 0;
	V_LP_TOT_CARS	NUMBER := 0;

BEGIN
	SELECT COUNT(DISTINCT (VYG_MFST_NBR) )
	 INTO :SHPMTS_TRNFR_LETRS.TOT_VYG_MFSTS
	 FROM SHPMTS_TRNFR_MFSTS TM
	WHERE TM.SRCE_PORT_CD = :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD
	AND	TM.VYG_NBR	= :SHPMTS_TRNFR_LETRS.VYG_NBR
	AND	TM.VYG_DT	= :SHPMTS_TRNFR_LETRS.VYG_DT;

	SELECT COUNT(DISTINCT (CNTNR_SEQ) )
	 INTO :SHPMTS_TRNFR_LETRS.TOT_CNTNRS
	 FROM VSSL_BL_ITEMS VBI,SHPMTS_TRNFR_ITEMS TI,SHPMTS_TRNFR_MFSTS TM
	WHERE TM.SRCE_PORT_CD = :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD
	AND	TM.VYG_NBR	= :SHPMTS_TRNFR_LETRS.VYG_NBR
	AND	TM.VYG_DT	= :SHPMTS_TRNFR_LETRS.VYG_DT
	AND TI.VYG_MFST_NBR 	= TM.VYG_MFST_NBR
 	AND TI.VYG_MFST_DT 	= TM.VYG_MFST_DT
	AND TI.SRCE_PORT_CD = :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD
	AND TI.MFST_TYPE 	= 1
	AND TI.VSSL_MFST_NBR= VBI.MFST_NBR
	AND TI.VSSL_MFST_DT 	= VBI.MFST_DT
	AND TI.BL_SEQ  	= VBI.BL_SEQ
	AND TI.BL_ITEM_SEQ  	= VBI.ITEM_SEQ
	AND VBI.CNTNR_SEQ IS NOT NULL;

	SELECT COUNT(DISTINCT (TI.SRCE_PORT_CD,TI.MFST_TYPE,TI.VSSL_MFST_NBR,TI.VSSL_MFST_DT,TI.BL_SEQ) )
	 INTO :SHPMTS_TRNFR_LETRS.TOT_BLS
	 FROM SHPMTS_TRNFR_ITEMS TI,SHPMTS_TRNFR_MFSTS TM
	WHERE TM.SRCE_PORT_CD = :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD
	AND TM.VYG_NBR	= :SHPMTS_TRNFR_LETRS.VYG_NBR
	AND TM.VYG_DT	= :SHPMTS_TRNFR_LETRS.VYG_DT
	AND TI.SRCE_PORT_CD = TM.SRCE_PORT_CD
	AND TI.VYG_MFST_NBR = TM.VYG_MFST_NBR
 	AND TI.VYG_MFST_DT 	  = TM.VYG_MFST_DT;

	SELECT COUNT(VBI.ITEM_SEQ)
	 INTO :SHPMTS_TRNFR_LETRS.TOT_CHASIH
	 FROM VSSL_BL_ITEMS VBI,SHPMTS_TRNFR_ITEMS TI,SHPMTS_TRNFR_MFSTS TM, SEA_GOODS_TYPES SGT
	WHERE TM.SRCE_PORT_CD = :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD
	AND	TM.VYG_NBR	  = :SHPMTS_TRNFR_LETRS.VYG_NBR
	AND	TM.VYG_DT	  = :SHPMTS_TRNFR_LETRS.VYG_DT
	AND TI.SRCE_PORT_CD = TM.SRCE_PORT_CD
	AND TI.VYG_MFST_NBR = TM.VYG_MFST_NBR
 	AND TI.VYG_MFST_DT	  = TM.VYG_MFST_DT
	AND TI.MFST_TYPE	  = 1
	AND TI.VSSL_MFST_NBR= VBI.MFST_NBR
	AND TI.VSSL_MFST_DT 	= VBI.MFST_DT
	AND TI.BL_SEQ  	= VBI.BL_SEQ
	AND TI.BL_ITEM_SEQ  	= VBI.ITEM_SEQ
	AND VBI.GDS_TYPE_CD = SGT.GDS_TYPE_CD
	AND SGT.MARK_REQ = 1;


END;*/


PROCEDURE DSP_TOTALS IS
BEGIN
  SELECT COUNT(*) INTO :SHPMTS_TRNFR_LETRS.TOT_VYG_MFSTS FROM
 (SELECT DISTINCT SRCE_PORT_CD,VYG_MFST_NBR,VYG_MFST_DT
  FROM SHPMTS_TRNFR_MFSTS TM
  WHERE TM.SRCE_PORT_CD = :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD
  AND	TM.VYG_NBR = :SHPMTS_TRNFR_LETRS.VYG_NBR
  AND	TM.VYG_DT = :SHPMTS_TRNFR_LETRS.VYG_DT);

 SELECT COUNT(*) INTO :SHPMTS_TRNFR_LETRS.TOT_CNTNRS FROM
 (SELECT DISTINCT VBI.PORT_CD,VBI.MFST_TYPE,VBI.MFST_NBR,VBI.MFST_DT,VBI.CNTNR_SEQ
  FROM VSSL_BL_ITEMS VBI,SHPMTS_TRNFR_ITEMS TI,SHPMTS_TRNFR_MFSTS TM
  WHERE TM.SRCE_PORT_CD = :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD
  AND	TM.VYG_NBR = :SHPMTS_TRNFR_LETRS.VYG_NBR
  AND	TM.VYG_DT = :SHPMTS_TRNFR_LETRS.VYG_DT
  AND TM.SRCE_PORT_CD = TI.SRCE_PORT_CD
  AND TM.VYG_MFST_NBR = TI.VYG_MFST_NBR
  AND TM.VYG_MFST_DT = TI.VYG_MFST_DT
  AND TI.SRCE_PORT_CD = VBI.PORT_CD
  AND TI.MFST_TYPE = VBI.MFST_TYPE
  AND TI.VSSL_MFST_NBR = VBI.MFST_NBR
  AND TI.VSSL_MFST_DT = VBI.MFST_DT
  AND TI.BL_SEQ = VBI.BL_SEQ
  AND TI.BL_ITEM_SEQ = VBI.ITEM_SEQ
  AND VBI.CNTNR_SEQ IS NOT NULL);

 SELECT COUNT(*) INTO :SHPMTS_TRNFR_LETRS.TOT_BLS FROM
 (SELECT DISTINCT TI.SRCE_PORT_CD,TI.MFST_TYPE,TI.VSSL_MFST_NBR,TI.VSSL_MFST_DT,TI.BL_SEQ
  FROM SHPMTS_TRNFR_ITEMS TI,SHPMTS_TRNFR_MFSTS TM
  WHERE TM.SRCE_PORT_CD = :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD
  AND TM.VYG_NBR = :SHPMTS_TRNFR_LETRS.VYG_NBR
  AND TM.VYG_DT = :SHPMTS_TRNFR_LETRS.VYG_DT
  AND TM.SRCE_PORT_CD = TI.SRCE_PORT_CD
  AND TM.VYG_MFST_NBR = TI.VYG_MFST_NBR
  AND TM.VYG_MFST_DT = TI.VYG_MFST_DT);

 SELECT COUNT(*) INTO :SHPMTS_TRNFR_LETRS.TOT_CHASIH FROM
 (SELECT DISTINCT VBI.PORT_CD,VBI.MFST_TYPE,VBI.MFST_NBR,VBI.MFST_DT,VBI.BL_SEQ,VBI.ITEM_SEQ
  FROM VSSL_BL_ITEMS VBI,SHPMTS_TRNFR_ITEMS TI,SHPMTS_TRNFR_MFSTS TM,SEA_GOODS_TYPES SGT
  WHERE TM.SRCE_PORT_CD = :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD
  AND	TM.VYG_NBR = :SHPMTS_TRNFR_LETRS.VYG_NBR
  AND	TM.VYG_DT = :SHPMTS_TRNFR_LETRS.VYG_DT
  AND TM.SRCE_PORT_CD = TI.SRCE_PORT_CD
  AND TM.VYG_MFST_NBR = TI.VYG_MFST_NBR
  AND TM.VYG_MFST_DT = TI.VYG_MFST_DT
  AND TI.SRCE_PORT_CD = VBI.PORT_CD
  AND TI.MFST_TYPE = VBI.MFST_TYPE
  AND TI.VSSL_MFST_NBR = VBI.MFST_NBR
  AND TI.VSSL_MFST_DT = VBI.MFST_DT
  AND TI.BL_SEQ = VBI.BL_SEQ
  AND TI.BL_ITEM_SEQ = VBI.ITEM_SEQ
  AND VBI.GDS_TYPE_CD = SGT.GDS_TYPE_CD
  AND SGT.MARK_REQ = 1);

END;
```

### PU DSP_CNTNRS (Procedure, 30 lines)

```plsql
PROCEDURE DSP_CNTNRS IS
PL_ID PARAMLIST;
 PL_NAME VARCHAR2(100) := 'LOV_DSP_CNTNRS';
BEGIN
 PL_ID := GET_PARAMETER_LIST(PL_NAME);
 IF ID_NULL(PL_ID) THEN
  PL_ID := CREATE_PARAMETER_LIST(PL_NAME);
  IF ID_NULL(PL_ID) THEN
   STR.DISPALERT('Error creating parameter list ' || PL_NAME , 'SYSTEM_ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  ADD_PARAMETER(PL_ID,'WINDOW_TITLE',TEXT_PARAMETER,'قائمة الحاويات');
  ADD_PARAMETER(PL_ID,'WINDOW_WIDTH',TEXT_PARAMETER,7.5);
  ADD_PARAMETER(PL_ID,'WINDOW_X_POS',TEXT_PARAMETER,0.4);
  ADD_PARAMETER(PL_ID,'WINDOW_Y_POS',TEXT_PARAMETER,1);
  ADD_PARAMETER(PL_ID,'ROW_COUNT',TEXT_PARAMETER,12);
  ADD_PARAMETER(PL_ID,'P_SRCE_PORT_CD',TEXT_PARAMETER,:SHPMTS_TRNFR_LETRS.SRCE_PORT_CD);
  ADD_PARAMETER(PL_ID,'P_VYG_NBR',TEXT_PARAMETER,:SHPMTS_TRNFR_LETRS.VYG_NBR);
  ADD_PARAMETER(PL_ID,'P_VYG_DT',TEXT_PARAMETER,:SHPMTS_TRNFR_LETRS.VYG_DT);
  IF :GLOBAL.CURSOR_BLOCK = 'SHPMTS_TRNFR_MFSTS' THEN
   ADD_PARAMETER(PL_ID,'P_VYG_MFST_NBR',TEXT_PARAMETER,:SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR);
   ADD_PARAMETER(PL_ID,'P_VYG_MFST_DT',TEXT_PARAMETER,:SHPMTS_TRNFR_ITEMS.VYG_MFST_DT);
  END IF;
  CALL_FORM('LOV_TRNFR_CNTNRS.FMX',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID);
  DESTROY_PARAMETER_LIST(PL_ID);
 ELSE
  STR.DISPALERT('Parameter list '|| PL_NAME ||' already EXISTS!','INFORMATION');
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
END;
```

### PU DSP_CHASIH (Procedure, 30 lines)

```plsql
PROCEDURE DSP_CHASIH IS
 PL_ID PARAMLIST;
 PL_NAME VARCHAR2(100) := 'LOV_DSP_CHASIH';
BEGIN
 PL_ID := GET_PARAMETER_LIST(PL_NAME);
 IF ID_NULL(PL_ID) THEN
  PL_ID := CREATE_PARAMETER_LIST(PL_NAME);
  IF ID_NULL(PL_ID) THEN
   STR.DISPALERT('Error creating parameter list ' || PL_NAME , 'SYSTEM_ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  ADD_PARAMETER(PL_ID,'WINDOW_TITLE',TEXT_PARAMETER,'قائمة السيارات');
  ADD_PARAMETER(PL_ID,'WINDOW_WIDTH',TEXT_PARAMETER,7.5);
  ADD_PARAMETER(PL_ID,'WINDOW_X_POS',TEXT_PARAMETER,0.4);
  ADD_PARAMETER(PL_ID,'WINDOW_Y_POS',TEXT_PARAMETER,1);
  ADD_PARAMETER(PL_ID,'ROW_COUNT',TEXT_PARAMETER,12);
  ADD_PARAMETER(PL_ID,'P_SRCE_PORT_CD',TEXT_PARAMETER,:SHPMTS_TRNFR_LETRS.SRCE_PORT_CD);
  ADD_PARAMETER(PL_ID,'P_VYG_NBR',TEXT_PARAMETER,:SHPMTS_TRNFR_LETRS.VYG_NBR);
  ADD_PARAMETER(PL_ID,'P_VYG_DT',TEXT_PARAMETER,:SHPMTS_TRNFR_LETRS.VYG_DT);
  IF :GLOBAL.CURSOR_BLOCK = 'SHPMTS_TRNFR_MFSTS' THEN
   ADD_PARAMETER(PL_ID,'P_VYG_MFST_NBR',TEXT_PARAMETER,:SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR);
   ADD_PARAMETER(PL_ID,'P_VYG_MFST_DT',TEXT_PARAMETER,:SHPMTS_TRNFR_ITEMS.VYG_MFST_DT);
  END IF;
  CALL_FORM('LOV_TRNFR_VEHICLS.FMX',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID);
  DESTROY_PARAMETER_LIST(PL_ID);
 ELSE
  STR.DISPALERT('Parameter list '|| PL_NAME ||' already EXISTS!','INFORMATION');
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
END;
```

### PU DSP_BLS (Procedure, 35 lines)

```plsql
PROCEDURE DSP_BLS(V_SHRTG_BLS NUMBER)IS
 PL_ID PARAMLIST;
 PL_NAME VARCHAR2(100) := 'LOV_DSP_BLS';
BEGIN
 PL_ID := GET_PARAMETER_LIST(PL_NAME);
 IF ID_NULL(PL_ID) THEN
  PL_ID := CREATE_PARAMETER_LIST(PL_NAME);
  IF ID_NULL(PL_ID) THEN
   STR.DISPALERT('Error creating parameter list ' || PL_NAME , 'SYSTEM_ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  ADD_PARAMETER(PL_ID,'WINDOW_TITLE',TEXT_PARAMETER,'قائمة البوالص');
  ADD_PARAMETER(PL_ID,'WINDOW_WIDTH',TEXT_PARAMETER,7.5);
  ADD_PARAMETER(PL_ID,'WINDOW_X_POS',TEXT_PARAMETER,0.4);
  ADD_PARAMETER(PL_ID,'WINDOW_Y_POS',TEXT_PARAMETER,1);
  ADD_PARAMETER(PL_ID,'ROW_COUNT',TEXT_PARAMETER,12);
  ADD_PARAMETER(PL_ID,'P_SRCE_PORT_CD',TEXT_PARAMETER,:SHPMTS_TRNFR_LETRS.SRCE_PORT_CD);
  ADD_PARAMETER(PL_ID,'P_VYG_NBR',TEXT_PARAMETER,:SHPMTS_TRNFR_LETRS.VYG_NBR);
  ADD_PARAMETER(PL_ID,'P_VYG_DT',TEXT_PARAMETER,:SHPMTS_TRNFR_LETRS.VYG_DT);

  ADD_PARAMETER(PL_ID,'P_SHRTG_BLS',TEXT_PARAMETER,V_SHRTG_BLS);

  IF :GLOBAL.CURSOR_BLOCK = 'SHPMTS_TRNFR_MFSTS' THEN
   ADD_PARAMETER(PL_ID,'P_VYG_MFST_NBR',TEXT_PARAMETER,:SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR);
   ADD_PARAMETER(PL_ID,'P_VYG_MFST_DT',TEXT_PARAMETER,:SHPMTS_TRNFR_ITEMS.VYG_MFST_DT);
  END IF;

  CALL_FORM('LOV_TRNFR_BLS.FMX',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID);
  DESTROY_PARAMETER_LIST(PL_ID);
 ELSE
  STR.DISPALERT('Parameter list '|| PL_NAME ||' already EXISTS!','INFORMATION');
  RAISE FORM_TRIGGER_FAILURE;
 END IF;

END;
```

### PU DISP_SD_PORTS_LOV (Procedure, 32 lines)

```plsql
PROCEDURE DISP_SD_PORTS_LOV IS
   pl_id   ParamList;
   pl_name VARCHAR2(100) := 'SD_PORTS_PARAM';
   RET NUMBER;

 BEGIN
   pl_id := Get_Parameter_List(pl_name);
   IF Id_Null(pl_id) THEN
     pl_id := Create_Parameter_List(pl_name);
     IF Id_Null(pl_id) THEN
       ret := Str.Dispalert('Error creating parameter list '||pl_name, 'SYSTEM_ERROR');
       RAISE Form_Trigger_Failure;
     END IF;

   Add_Parameter(pl_id, 'WINDOW_TITLE', TEXT_PARAMETER, 'قائمة  الجمارك السعودية');
   Add_Parameter(pl_id, 'WINDOW_WIDTH', TEXT_PARAMETER, 5);
   Add_Parameter(pl_id, 'WINDOW_X_POS', TEXT_PARAMETER, .5);
   Add_Parameter(pl_id, 'WINDOW_Y_POS', TEXT_PARAMETER, .5);
   Add_Parameter(pl_id, 'P_STATUS', TEXT_PARAMETER, 1);

   CALL_FORM('PORTS_LOV.fmx',
              no_hide,
              no_replace,
              no_query_only,
              pl_id);

    Destroy_Parameter_List(pl_id);
   ELSE
     ret := Str.DispAlert('Parameter list '||pl_name||' already exists!','INFORMATION');
     RAISE Form_Trigger_Failure;
   END IF;
 END;
```

### PU DISP_MFST_DATA (Procedure, 49 lines)

```plsql
PROCEDURE DISP_MFST_DATA(MFST_PORT_CD IN NUMBER) IS
BEGIN
	BEGIN
	SELECT SHIP_CD,VYG_NBR,SHPG_AGNT_NBR,ARRVL_DT,UNLD_DT
	INTO   :VM_SHIP_CD,:VM_VYG_NBR,:VM_SHPG_AGNT_NBR,
		 		 :VM_ARRVL_DT,:VM_UNLD_DT
	FROM 	 VSSL_MFSTS
	WHERE    PORT_CD	= :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD
	AND         MFST_TYPE	= 1
	AND         MFST_NBR	= :SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR
	AND 	 MFST_DT	= :SHPMTS_TRNFR_MFSTS.VSSL_MFST_DT;

EXCEPTION
	WHEN NO_DATA_FOUND THEN
		--STR.DISPALERT('لم يمكن عرض بيانات المانفيست','ERROR');
		STR.DISPARBMSG(18,57,'ERROR');
	WHEN OTHERS THEN message('mfst other');


	END;

	BEGIN
	SELECT VSSL_ARBC_NAME
	INTO 	 :SHPMTS_TRNFR_MFSTS.VSSL_ARBC_NAME
	FROM 	 SHIPS
	WHERE    PORT_CD = :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD
	AND         SHIP_CD   = :SHPMTS_TRNFR_MFSTS.VM_SHIP_CD;

EXCEPTION
	WHEN NO_DATA_FOUND THEN
		--STR.DISPALERT('لم يمكن عرض بيانات الباخرة','ERROR');
		STR.DISPARBMSG(18,58,'ERROR');
	WHEN OTHERS THEN message('ship other');

	END;

	BEGIN
	SELECT AGNT_ARBC_NAME
	INTO :SHPMTS_TRNFR_MFSTS.AGNT_ARBC_NAME
	FROM SHPG_AGNTS
	WHERE SHPG_AGNT_NBR = :VM_SHPG_AGNT_NBR;

EXCEPTION
	WHEN NO_DATA_FOUND THEN
		--STR.DISPALERT('لم يمكن عرض بيانات الوكيل','ERROR');
		STR.DISPARBMSG(18,59,'ERROR');
	WHEN OTHERS THEN message('agent other');
	END;
END;
```

### PU DISP_DEST_PORT_NM (Procedure, 15 lines)

```plsql
PROCEDURE DISP_DEST_PORT_NM IS
BEGIN
	IF :SHPMTS_TRNFR_LETRS.DEST_PORT_CD IS NOT NULL
	THEN
		SELECT PORT_NAME
		INTO :DEST_PORT_NAME
		FROM SD_PORTS
		WHERE PORT_CD = :SHPMTS_TRNFR_LETRS.DEST_PORT_CD
		AND PORT_STATUS = 1;
	END IF;

EXCEPTION
	WHEN NO_DATA_FOUND THEN RAISE FORM_TRIGGER_FAILURE;

END;
```

### PU DISP_BL_STATUS (Procedure, 43 lines)

```plsql
PROCEDURE DISP_BL_STATUS(BL_STA IN NUMBER) IS
 RET BOOLEAN;
BEGIN
	IF BL_STA = 0
		THEN
		--STR.DISPALERT('حالة البوليصة مبدئية','INFORMATION');
		STR.DISPARBMSG(18,445,'INFORMATION');
	ELSIF BL_STA = 1
		THEN
		--STR.DISPALERT('حالة البوليصة مفتحة','INFORMATION');
		STR.DISPARBMSG(18,450,'INFORMATION');
	ELSIF BL_STA = 2
		THEN
		--STR.DISPALERT('حالة البوليصة متروكة','INFORMATION');
		STR.DISPARBMSG(18,455,'INFORMATION');
	ELSIF BL_STA = 3
		THEN
		--STR.DISPALERT('حالة البوليصة متروكة و مسددة','INFORMATION');
		STR.DISPARBMSG(18,460,'INFORMATION');
	ELSIF BL_STA = 4
		THEN
		--STR.DISPALERT(' حالة البوليصة مسلمة أي سبق ربطها باذن تسليم','INFORMATION');
		STR.DISPARBMSG(18,465,'INFORMATION');
		--RET := CHK_BL_ATTCHD_DO;
	ELSIF BL_STA = 5
		THEN
		--STR.DISPALERT('حالة البوليصة مفسوحة','INFORMATION');
		STR.DISPARBMSG(18,470,'INFORMATION');
	ELSIF BL_STA = 6
		THEN
		--STR.DISPALERT('حالة البوليصة مصرح بتحميلها للمسافنة','INFORMATION');
		STR.DISPARBMSG(18,475,'INFORMATION');
	ELSIF BL_STA = 7
		THEN
		--STR.DISPALERT('حالة البوليصة مخزنة في منطقة الايداع','INFORMATION');
		STR.DISPARBMSG(18,480,'INFORMATION');
	ELSIF BL_STA = 8
		THEN
		--STR.DISPALERT('حالة البوليصة منقولة لجمرك آخر','INFORMATION');
		STR.DISPARBMSG(18,485,'INFORMATION');
	END IF;

END;
```

### PU DISP_BL_ITEM_DATA (Procedure, 36 lines)

```plsql
PROCEDURE DISP_BL_ITEM_DATA IS
BEGIN

	SELECT ITEM_SEQ,ITEM_GDS_DESC,CNTNR_SEQ,
		ITEM_MARK,ACTL_QTY,ACTL_WGT
	INTO :SHPMTS_TRNFR_ITEMS.BL_ITEM_SEQ,:ITEM_GDS_DESC,:VBI_CNTNR_SEQ,
		:ITEM_MARK,:VBI_ACTL_QTY,:VBI_ACTL_WGT
	FROM VSSL_BL_ITEMS
	WHERE PORT_CD = :SHPMTS_TRNFR_MFSTS.SRCE_PORT_CD
	AND MFST_TYPE = 1
	AND MFST_NBR = :SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR
	AND MFST_DT = :SHPMTS_TRNFR_MFSTS.VSSL_MFST_DT
	AND BL_SEQ = :SHPMTS_TRNFR_ITEMS.BL_SEQ
	AND ROWNUM = 1;
--	AND ITEM_SEQ = :SHPMTS_TRNFR_ITEMS.BL_ITEM_SEQ ;
-----------------------------------------------------------------

	IF :VBI_CNTNR_SEQ IS NOT NULL
	THEN
		SELECT VC.CNTNR_MRK,VC.CNTNR_TYPE_CD,CNTT.CNTNR_TYPE
		INTO :CNTNR_MRK,:CNTNR_TYPE_CD,:SHPMTS_TRNFR_ITEMS.L_CNTT_CNTNR_TYPE
		FROM  VSSL_CNTNRS VC,CNTNR_TYPES CNTT
		WHERE VC.PORT_CD = :SHPMTS_TRNFR_MFSTS.SRCE_PORT_CD
		AND VC.MFST_TYPE = 1
		AND VC.MFST_NBR = :SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR
		AND VC.MFST_DT = :SHPMTS_TRNFR_MFSTS.VSSL_MFST_DT
		AND VC.CNTNR_SEQ = :SHPMTS_TRNFR_ITEMS.VBI_CNTNR_SEQ
		AND CNTT.CNTNR_TYPE_CD = VC.CNTNR_TYPE_CD;
	END IF;

EXCEPTION
	WHEN NO_DATA_FOUND THEN
	--STR.DISPALERT('لم يمكن عرض بيانات صنف البوليصة','ERROR');
	STR.DISPARBMSG(18,620,'ERROR');
	RAISE FORM_TRIGGER_FAILURE;
END;
```

### PU DISP_BL_DATA (Procedure, 41 lines)

```plsql
PROCEDURE DISP_BL_DATA IS
BEGIN

	SELECT BL_NBR,SHPMT_TYPE_CD,BL_TOT_KG_WGT,
		BL_CNTNRS_QTY,BL_TOT_ITEMS,OWNER_NBR,SHPG_AGNT_NBR
	INTO :BL_NBR,:SHPMT_TYPE_CD,:BL_TOT_KG_WGT,
		:BL_CNTNRS_QTY,:BL_TOT_ITEMS,:VB_OWNER_NBR,:VB_SHPG_AGNT_NBR
	FROM VSSL_BLS
	WHERE PORT_CD = :SHPMTS_TRNFR_MFSTS.SRCE_PORT_CD
	AND MFST_TYPE = 1
	AND MFST_NBR = :SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR
	AND MFST_DT = :SHPMTS_TRNFR_MFSTS.VSSL_MFST_DT
	AND BL_SEQ = :SHPMTS_TRNFR_ITEMS.BL_SEQ;

	SELECT AGNT_ARBC_NAME
	INTO :SHPMTS_TRNFR_ITEMS.L_SHAG_AGNT_ARBC_NAME
	FROM SHPG_AGNTS
	WHERE SHPG_AGNT_NBR = :VB_SHPG_AGNT_NBR;

	SELECT OWNER_NAME
	INTO :OWNER_NAME
	FROM BL_OWNERS
	WHERE OWNER_NBR = :VB_OWNER_NBR AND
            PORT_CD = :SHPMTS_TRNFR_MFSTS.SRCE_PORT_CD AND
            MFST_TYPE = 1 AND
            MFST_NBR = :SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR AND
            MFST_DT = :SHPMTS_TRNFR_MFSTS.VSSL_MFST_DT;


 ----------------------------------------------------------
	--:BL_ITEM_SEQ := 1;
	DISP_BL_ITEM_DATA;


----------------------------------------------------------
	 EXCEPTION
	WHEN NO_DATA_FOUND THEN
	--STR.DISPALERT('لم يمكن عرض بيانات البوليصة','ERROR');
	STR.DISPARBMSG(18,440,'ERROR');
	RAISE FORM_TRIGGER_FAILURE;
END;
```

### PU DETACH_SPECIFIC_BL (Procedure, 18 lines)

```plsql
PROCEDURE DETACH_SPECIFIC_BL(V_PORT_CD IN NUMBER,V_MFST_TYPE IN NUMBER,V_MFST_NBR IN NUMBER,V_MFST_DT IN DATE,V_BL_SEQ IN NUMBER) IS
ACTV_RET BOOLEAN;
 PKEY VARCHAR2(200);
BEGIN
 DELETE SHPMTS_TRNFR_ITEMS
 WHERE SRCE_PORT_CD = V_PORT_CD AND MFST_TYPE = V_MFST_TYPE AND VSSL_MFST_NBR = V_MFST_NBR
 AND VSSL_MFST_DT = V_MFST_DT AND BL_SEQ = V_BL_SEQ;

-- Begin Added By A.Hassan on 19-11-2006
 PKEY := V_PORT_CD || '!' || V_MFST_TYPE || '!' || V_MFST_NBR || '!' || V_MFST_DT || '!' || V_BL_SEQ;
 ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,4,33,PKEY);
 IF ACTV_RET = FALSE THEN
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
-- End Added By A.Hassan on 19-11-2006

 CHANGE_SPECIFIC_BL_STATUS(V_PORT_CD,V_MFST_TYPE,V_MFST_NBR,V_MFST_DT,V_BL_SEQ,FALSE);
END;
```

### PU DETACH_BL_ITEMS (Procedure, 14 lines)

```plsql
PROCEDURE DETACH_BL_ITEMS IS
BEGIN

	DELETE SHPMTS_TRNFR_ITEMS
	WHERE SRCE_PORT_CD = :SHPMTS_TRNFR_ITEMS.SRCE_PORT_CD
	AND MFST_TYPE = :SHPMTS_TRNFR_ITEMS.MFST_TYPE
	AND VSSL_MFST_NBR = :SHPMTS_TRNFR_ITEMS.VSSL_MFST_NBR
	AND VSSL_MFST_DT = :SHPMTS_TRNFR_ITEMS.VSSL_MFST_DT
	AND BL_SEQ = :GLOBAL.BL_SEQ;

	CHNG_BL_STATUS(FALSE);
	SYNCHRONIZE;

END;
```

### PU CHNG_VYG_STA (Function, 13 lines)

```plsql
FUNCTION CHNG_VYG_STA(NEW_STA IN  NUMBER) RETURN BOOLEAN IS
BEGIN
	UPDATE SHPMTS_TRNFR_LETRS
	SET VYG_STA_CD = NEW_STA
	WHERE SRCE_PORT_CD = :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD
	AND VYG_NBR  = :SHPMTS_TRNFR_LETRS.VYG_NBR
	AND VYG_DT = :SHPMTS_TRNFR_LETRS.VYG_DT;

	COMMIT;
	RETURN TRUE;
EXCEPTION
	WHEN NO_DATA_FOUND THEN RETURN FALSE;
END;
```

### PU CHNG_BL_STATUS (Procedure, 108 lines)

```plsql
PROCEDURE CHNG_BL_STATUS(ATTCH_FLAG IN BOOLEAN) IS
NEW_BL_STA NUMBER;
NEW_ITEM_STA NUMBER;
NEW_EDI_STA_CD NUMBER;
BEGIN


  IF :SHPMTS_TRNFR_LETRS.EDI_ACCOUNT_ID IS NOT NULL THEN

		SEA_SHPMT.ENABLE_MAFAME;
		SEA_SHPMT.SET_AME_TRNSFER_DATA(:SHPMTS_TRNFR_LETRS.VYG_NBR
					 ,:SHPMTS_TRNFR_LETRS.VYG_DT
					 ,:SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR
                               , :SHPMTS_TRNFR_MFSTS.VYG_MFST_DT) ;


 END IF;




	IF ATTCH_FLAG
	THEN
		IF :PARAMETER.P_CURR_PORT_CD <> :SHPMTS_TRNFR_ITEMS.SRCE_PORT_CD THEN
			NEW_BL_STA := 21;						-- مفتحة في جمرك التسليم
			NEW_ITEM_STA := 1;					-- بدون إجراء
		  NEW_EDI_STA_CD:=10;					--مؤكد الوصول للميناء الجاف
		ELSE
			NEW_BL_STA := 8;						--منقولة لجمرك آخر
			NEW_ITEM_STA := 3;					--محول ومنقول الى جمرك آخر
		  NEW_EDI_STA_CD:=10;					--مؤكد الوصول للميناء الجاف
		END IF;


		UPDATE VSSL_BLS
	SET EDI_STA_CD=decode(EDI_ORG_STA_CD,10,10,11,11,NEW_EDI_STA_CD)
	,BL_STA_CD = NEW_BL_STA


	WHERE PORT_CD = :SHPMTS_TRNFR_ITEMS.SRCE_PORT_CD
	AND MFST_TYPE = :SHPMTS_TRNFR_ITEMS.MFST_TYPE
	AND MFST_NBR = :SHPMTS_TRNFR_ITEMS.VSSL_MFST_NBR
	AND MFST_DT = :SHPMTS_TRNFR_ITEMS.VSSL_MFST_DT
	AND BL_SEQ = :SHPMTS_TRNFR_ITEMS.BL_SEQ;

	UPDATE VSSL_BL_ITEMS

	SET EDI_STA_CD=decode(EDI_ORG_STA_CD,10,10,12,12,NEW_EDI_STA_CD)
	,QTY_BALC=0,WT_BALC=0,ITEM_STA_CD=NEW_ITEM_STA

	WHERE PORT_CD = :SHPMTS_TRNFR_ITEMS.SRCE_PORT_CD
	AND MFST_TYPE = :SHPMTS_TRNFR_ITEMS.MFST_TYPE
	AND MFST_NBR = :SHPMTS_TRNFR_ITEMS.VSSL_MFST_NBR
	AND MFST_DT = :SHPMTS_TRNFR_ITEMS.VSSL_MFST_DT
	AND BL_SEQ = :SHPMTS_TRNFR_ITEMS.BL_SEQ;





	ELSE
		IF :PARAMETER.P_CURR_PORT_CD <> :SHPMTS_TRNFR_ITEMS.SRCE_PORT_CD THEN
			NEW_BL_STA := 1;							--مفتحة
		ELSE
			NEW_BL_STA := 1;							--مفتحة
		END IF;
		NEW_ITEM_STA := 1;							--بدون إجراء
            NEW_EDI_STA_CD:=1;			--مقبول الكترونيا

  UPDATE VSSL_BLS
	SET
	EDI_ORG_STA_CD=EDI_STA_CD,
	BL_STA_CD = NEW_BL_STA
	,EDI_STA_CD=NEW_EDI_STA_CD

	WHERE PORT_CD = :SHPMTS_TRNFR_ITEMS.SRCE_PORT_CD
	AND MFST_TYPE = :SHPMTS_TRNFR_ITEMS.MFST_TYPE
	AND MFST_NBR = :SHPMTS_TRNFR_ITEMS.VSSL_MFST_NBR
	AND MFST_DT = :SHPMTS_TRNFR_ITEMS.VSSL_MFST_DT
	AND BL_SEQ = :SHPMTS_TRNFR_ITEMS.BL_SEQ;

	UPDATE VSSL_BL_ITEMS

	SET EDI_ORG_STA_CD=EDI_STA_CD
	,QTY_BALC=0,WT_BALC=0,ITEM_STA_CD=NEW_ITEM_STA
	,EDI_STA_CD=NEW_EDI_STA_CD
	WHERE PORT_CD = :SHPMTS_TRNFR_ITEMS.SRCE_PORT_CD
	AND MFST_TYPE = :SHPMTS_TRNFR_ITEMS.MFST_TYPE
	AND MFST_NBR = :SHPMTS_TRNFR_ITEMS.VSSL_MFST_NBR
	AND MFST_DT = :SHPMTS_TRNFR_ITEMS.VSSL_MFST_DT
	AND BL_SEQ = :SHPMTS_TRNFR_ITEMS.BL_SEQ;


	END IF;









EXCEPTION
	WHEN NO_DATA_FOUND THEN
		NULL;

END;
```

### PU CHK_VYG_MFST_DTLS_EXIST (Function, 20 lines)

```plsql
FUNCTION  CHK_VYG_MFST_DTLS_EXIST RETURN BOOLEAN IS
	RET_VAL BOOLEAN;
	R_COUNT NUMBER := 0;
BEGIN
	SELECT COUNT(*)
	INTO R_COUNT
	FROM SHPMTS_TRNFR_ITEMS
	WHERE SRCE_PORT_CD = :SHPMTS_TRNFR_MFSTS.SRCE_PORT_CD
	AND VYG_MFST_NBR = :SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR
	AND VYG_MFST_DT =  :SHPMTS_TRNFR_MFSTS.VYG_MFST_DT ;

	IF R_COUNT > 0
	THEN RETURN TRUE;
	ELSE RETURN FALSE;
	END IF;

EXCEPTION
	WHEN NO_DATA_FOUND THEN RETURN FALSE;

END;
```

### PU CHK_VYG_HAS_BL_DCLTN_ATCH (Function, 26 lines)

```plsql
FUNCTION CHK_VYG_HAS_BL_DCLTN_ATCH RETURN BOOLEAN IS
R_COUNT NUMBER;
BEGIN
		SELECT COUNT(*)
		INTO R_COUNT
		FROM SEA_DLVY_ORDERS SDO
		WHERE DCLTN_ISN IS NOT NULL
		AND EXISTS (
				SELECT VYG_MFST_NBR, VYG_MFST_DT
				FROM SHPMTS_TRNFR_MFSTS
				WHERE SRCE_PORT_CD = :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD

				AND VYG_NBR = :SHPMTS_TRNFR_LETRS.VYG_NBR
				AND VYG_DT = :SHPMTS_TRNFR_LETRS.VYG_DT
				 AND VYG_MFST_NBR = SDO.VYG_MFST_NBR
				AND VYG_MFST_DT = SDO.VYG_MFST_DT
				);

		IF R_COUNT > 0
		THEN RETURN TRUE;
		ELSE RETURN FALSE;
		END IF;
	EXCEPTION
		WHEN NO_DATA_FOUND THEN RETURN FALSE;

END;
```

### PU CHK_VYG_DTLS_EXIST (Function, 20 lines)

```plsql
FUNCTION CHK_VYG_DTLS_EXIST RETURN BOOLEAN IS
	RET_VAL BOOLEAN;
	R_COUNT NUMBER := 0;
BEGIN
	SELECT COUNT(*)
	INTO R_COUNT
	FROM SHPMTS_TRNFR_MFSTS
	WHERE SRCE_PORT_CD = :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD
	AND VYG_NBR = :SHPMTS_TRNFR_LETRS.VYG_NBR
	AND VYG_DT =  :SHPMTS_TRNFR_LETRS.VYG_DT ;

	IF R_COUNT > 0
	THEN RETURN TRUE;
	ELSE RETURN FALSE;
	END IF;

EXCEPTION
	WHEN NO_DATA_FOUND THEN RETURN FALSE;

END;
```

### PU CHK_VALID_BL (Procedure, 83 lines)

```plsql
PROCEDURE CHK_VALID_BL IS
	BL_REC VSSL_BLS%ROWTYPE;
	RET BOOLEAN;
BEGIN
	IF  :SHPMTS_TRNFR_ITEMS.BL_SEQ IS NULL
	THEN
		RAISE FORM_TRIGGER_FAILURE;
	ELSE
	BEGIN

		SELECT *
		INTO BL_REC
		FROM VSSL_BLS
		WHERE PORT_CD = :SHPMTS_TRNFR_MFSTS.SRCE_PORT_CD
		AND MFST_TYPE = 1
		AND MFST_NBR = :SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR
		AND MFST_DT = :SHPMTS_TRNFR_MFSTS.VSSL_MFST_DT
		AND BL_SEQ = :SHPMTS_TRNFR_ITEMS.BL_SEQ;


		IF BL_REC.DLVRY_PORT_CD != :SHPMTS_TRNFR_LETRS.DEST_PORT_CD
		THEN
			IF BL_REC.DLVRY_PORT_CD != :PARAMETER.P_CURR_PORT_CD
			THEN
			--STR.DISPALERT ('هذه البوليصة مسجلة للتسليم في الجمرك الحالي و ليست للنقل', 'ERROR');
			STR.DISPARBMSG(18,52,'ERROR');
			ELSE
			--STR.DISPALERT ('هذه البوليصة مسجلة للتسليم في جمرك آخر خلاف الجمرك المتجهة له هذه الرحلة', 'ERROR');
			STR.DISPARBMSG(18,525,'ERROR');
			END IF;
			RAISE FORM_TRIGGER_FAILURE;
		ELSIF BL_REC.STRG_LOC_CD <> 0 THEN
			--STR.DISPALERT('موقع التخزين للبوليصة يجب أن يكون الساحة الجمركية','ERROR');
			STR.DISPARBMSG(18,366,'ERROR');
			RAISE FORM_TRIGGER_FAILURE;

		ELSIF BL_REC.BL_STA_CD  NOT IN  (0,1,21)
		THEN
			IF BL_REC.BL_STA_CD = 8
			THEN
				RET :=  CHK_BL_ATTCHD_VYG;
			ELSE
			--STR.DISPALERT ('هذه البوليصة في حالة لاتسمح بنقلها الى جمرك آخر', 'ERROR');
			STR.DISPARBMSG(18,53,'ERROR');
			DISP_BL_STATUS(BL_REC.BL_STA_CD);
			END IF;

			RAISE FORM_TRIGGER_FAILURE;

		ELSIF BL_REC.BL_STG_CD != 5			-- APPROVED AND ACCEPTED BL
		THEN
			--STR.DISPALERT ('هذه البوليصة لم يتم اعتماد بياناتها بقسم المانفيست و لا يمكن نقلها الى جمرك آخر', 'ERROR');
			STR.DISPARBMSG(18,54,'ERROR');
			RAISE FORM_TRIGGER_FAILURE;
		ELSIF BL_REC.PNLTY_STA = 2			-- SHORTAGE BL (NOT ARRIVED)
		THEN
			--STR.DISPALERT ('هذه البوليصة نقـص أي مسجلة بالمانفيست ولكنها لم ترد فعليا و لا يمكن نقلها الى جمرك آخر', 'ERROR');
			STR.DISPARBMSG(18,56,'ERROR');
			RAISE FORM_TRIGGER_FAILURE;
		ELSIF BL_REC.EDI_STA_CD = 4			-- PENDING BL
		THEN
			--STR.DISPALERT('هذه البوليصة في مرحلة انتظار إجراءات ولا يمكن ربطها على الرحلة', 'ERROR');
			STR.DISPARBMSG(18,416,'ERROR');
			RAISE FORM_TRIGGER_FAILURE;
		ELSIF BL_REC.BL_STA_CD   IN  (1,21)
		THEN
			RET :=  CHK_BL_ATTCHD_VYG;
			if ret then
				RAISE FORM_TRIGGER_FAILURE;
			end if;


		ELSE
			DISP_BL_DATA;
		END IF;
	END;
	END IF;
EXCEPTION
	WHEN NO_DATA_FOUND THEN
			--STR.DISPALERT ( ' لا يوجد بوليصة بهذا الرقم '  , 'ERROR');
			STR.DISPARBMSG(18,255,'ERROR');
			RAISE FORM_TRIGGER_FAILURE;
END;
```

### PU CHK_USR_STAT (Procedure, 70 lines)

```plsql
PROCEDURE CHK_USR_STAT IS
 VYG_HAS_BL_ATCHD_TO_DCLTN BOOLEAN := FALSE;
BEGIN

	-- CHECK IF THERE IS A DELVY ORDER ON THIS MANIFEST ATTACHED TO IMPORT DECLARATION.
	--VYG_HAS_BL_ATCHD_TO_DCLTN := CHK_VYG_HAS_BL_DCLTN_ATCH( );
	-- CHECK IF THE VYG STATUS IS COMPLETE

	IF :VYG_STA_CD IN (4,6,7)
	THEN
		INTRFACE.MAKE_BLOCK_FULL_OPERATION('SHPMTS_TRNFR_LETRS',TRUE,FALSE,FALSE);
		INTRFACE.MAKE_BLOCK_FULL_OPERATION('SHPMTS_TRNFR_MFSTS',TRUE,FALSE,FALSE);
		INTRFACE.MAKE_BLOCK_FULL_OPERATION('SHPMTS_TRNFR_ITEMS',TRUE,FALSE,FALSE);
		SET_BLOCK_PROPERTY('DUMMY',INSERT_ALLOWED,PROPERTY_TRUE);
		SET_BLOCK_PROPERTY('SHPMTS_TRNFR_ITEMS_CNTNR',DELETE_ALLOWED,PROPERTY_FALSE);
		SET_ITEM_PROPERTY('SHPMTS_TRNFR_ITEMS.PRCSD_ITEM_SEQ',REQUIRED,PROPERTY_TRUE);

	ELSIF :VYG_STA_CD != 5 AND VYG_HAS_BL_ATCHD_TO_DCLTN
	THEN
		INTRFACE.MAKE_BLOCK_FULL_OPERATION('SHPMTS_TRNFR_LETRS',TRUE,FALSE,FALSE);
		IF :PARAMETER.P_USER_TYPE != 3 THEN	-- ONLY FOR MANIFEST EMPLOYEES
			INTRFACE.MAKE_BLOCK_FULL_OPERATION('SHPMTS_TRNFR_MFSTS',TRUE,TRUE,TRUE);
			INTRFACE.MAKE_BLOCK_FULL_OPERATION('SHPMTS_TRNFR_ITEMS',TRUE,FALSE,TRUE);
			SET_BLOCK_PROPERTY('DUMMY',INSERT_ALLOWED,PROPERTY_TRUE);
			SET_BLOCK_PROPERTY('SHPMTS_TRNFR_ITEMS_CNTNR',DELETE_ALLOWED,PROPERTY_TRUE);
			SET_ITEM_PROPERTY('SHPMTS_TRNFR_ITEMS.PRCSD_ITEM_SEQ',REQUIRED,PROPERTY_FALSE);
		ELSE
			IF :VYG_STA_CD = 1 OR :VYG_STA_CD = 3 THEN
				INTRFACE.MAKE_BLOCK_FULL_OPERATION('SHPMTS_TRNFR_MFSTS',TRUE,TRUE,TRUE);
				INTRFACE.MAKE_BLOCK_FULL_OPERATION('SHPMTS_TRNFR_ITEMS',TRUE,FALSE,TRUE);
				SET_BLOCK_PROPERTY('DUMMY',INSERT_ALLOWED,PROPERTY_TRUE);
				SET_BLOCK_PROPERTY('SHPMTS_TRNFR_ITEMS_CNTNR',DELETE_ALLOWED,PROPERTY_TRUE);
				SET_ITEM_PROPERTY('SHPMTS_TRNFR_ITEMS.PRCSD_ITEM_SEQ',REQUIRED,PROPERTY_FALSE);
			ELSE
				INTRFACE.MAKE_BLOCK_FULL_OPERATION('SHPMTS_TRNFR_MFSTS',TRUE,FALSE,FALSE);
				INTRFACE.MAKE_BLOCK_FULL_OPERATION('SHPMTS_TRNFR_ITEMS',TRUE,FALSE,FALSE);
				SET_BLOCK_PROPERTY('DUMMY',INSERT_ALLOWED,PROPERTY_TRUE);
				SET_BLOCK_PROPERTY('SHPMTS_TRNFR_ITEMS_CNTNR',DELETE_ALLOWED,PROPERTY_FALSE);
				SET_ITEM_PROPERTY('SHPMTS_TRNFR_ITEMS.PRCSD_ITEM_SEQ',REQUIRED,PROPERTY_TRUE);
			END IF;
		END IF;
	ELSE
		IF :PARAMETER.P_USER_TYPE != 3 	-- ONLY FOR MANIFEST EMPLOYEES
		THEN
			INTRFACE.MAKE_BLOCK_FULL_OPERATION('SHPMTS_TRNFR_LETRS',TRUE,TRUE,FALSE);
			INTRFACE.MAKE_BLOCK_FULL_OPERATION('SHPMTS_TRNFR_MFSTS',TRUE,TRUE,TRUE);
			INTRFACE.MAKE_BLOCK_FULL_OPERATION('SHPMTS_TRNFR_ITEMS',TRUE,FALSE,TRUE);
			SET_BLOCK_PROPERTY('DUMMY',INSERT_ALLOWED,PROPERTY_TRUE);
			SET_BLOCK_PROPERTY('SHPMTS_TRNFR_ITEMS_CNTNR',DELETE_ALLOWED,PROPERTY_TRUE);
			SET_ITEM_PROPERTY('SHPMTS_TRNFR_ITEMS.PRCSD_ITEM_SEQ',REQUIRED,PROPERTY_FALSE);
		ELSE
			IF :VYG_STA_CD = 1 OR :VYG_STA_CD = 3 THEN
				INTRFACE.MAKE_BLOCK_FULL_OPERATION('SHPMTS_TRNFR_LETRS',TRUE,FALSE,FALSE);
				INTRFACE.MAKE_BLOCK_FULL_OPERATION('SHPMTS_TRNFR_MFSTS',TRUE,TRUE,TRUE);
				INTRFACE.MAKE_BLOCK_FULL_OPERATION('SHPMTS_TRNFR_ITEMS',TRUE,FALSE,TRUE);
				SET_BLOCK_PROPERTY('DUMMY',INSERT_ALLOWED,PROPERTY_TRUE);
				SET_BLOCK_PROPERTY('SHPMTS_TRNFR_ITEMS_CNTNR',DELETE_ALLOWED,PROPERTY_TRUE);
				SET_ITEM_PROPERTY('SHPMTS_TRNFR_ITEMS.PRCSD_ITEM_SEQ',REQUIRED,PROPERTY_FALSE);
			ELSE
				INTRFACE.MAKE_BLOCK_FULL_OPERATION('SHPMTS_TRNFR_LETRS',TRUE,FALSE,FALSE);
				INTRFACE.MAKE_BLOCK_FULL_OPERATION('SHPMTS_TRNFR_MFSTS',TRUE,FALSE,FALSE);
				INTRFACE.MAKE_BLOCK_FULL_OPERATION('SHPMTS_TRNFR_ITEMS',TRUE,FALSE,FALSE);
				SET_BLOCK_PROPERTY('DUMMY',INSERT_ALLOWED,PROPERTY_TRUE);
				SET_BLOCK_PROPERTY('SHPMTS_TRNFR_ITEMS_CNTNR',DELETE_ALLOWED,PROPERTY_FALSE);
				SET_ITEM_PROPERTY('SHPMTS_TRNFR_ITEMS.PRCSD_ITEM_SEQ',REQUIRED,PROPERTY_TRUE);
			END IF;
		END IF;
	END IF;

END;
```

### PU CHK_MANY_BLS_CNTNRS (Procedure, 101 lines)

```plsql
PROCEDURE CHK_MANY_BLS_CNTNRS IS
ALERT_RET NUMBER;

CURSOR VC_CURSOR IS
	  SELECT VC.PORT_CD,VC.MFST_TYPE,VC.MFST_NBR,VC.MFST_DT,VC.CNTNR_SEQ,VC.SHPMT_TYPE_CD
	  FROM VSSL_CNTNRS VC,VSSL_BL_ITEMS VBI,SHPMTS_TRNFR_ITEMS STI
	  WHERE STI.SRCE_PORT_CD = :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD
		AND STI.VYG_NBR = :SHPMTS_TRNFR_LETRS.VYG_NBR
		AND STI.VYG_DT = :SHPMTS_TRNFR_LETRS.VYG_DT
		AND VBI.PORT_CD = STI.SRCE_PORT_CD
		AND VBI.MFST_TYPE = STI.MFST_TYPE
		AND VBI.MFST_NBR = STI.VSSL_MFST_NBR
		AND VBI.MFST_DT = STI.VSSL_MFST_DT
		AND VBI.BL_SEQ = STI.BL_SEQ
		AND VBI.ITEM_SEQ = STI.BL_ITEM_SEQ
		AND VC.PORT_CD = VBI.PORT_CD
		AND VC.MFST_TYPE = VBI.MFST_TYPE
		AND VC.MFST_NBR = VBI.MFST_NBR
		AND VC.MFST_DT = VBI.MFST_DT
		AND VC.CNTNR_SEQ = VBI.CNTNR_SEQ;

	VC_CURSOR_RECORD VC_CURSOR%ROWTYPE;

	CNTNR_BLS_IN_VSSL NUMBER := 0;
	CNTNR_BLS_IN_VYG NUMBER := 0;
	CNTNR_SHPMT_TYPE NUMBER;

BEGIN
 		-- LOOP FOR ALL CNTAINERS IN THE DISPLAYED VOYAGE

		OPEN VC_CURSOR;
  		IF VC_CURSOR%ISOPEN THEN
  		LOOP
  		FETCH VC_CURSOR INTO VC_CURSOR_RECORD;
    		EXIT WHEN VC_CURSOR%NOTFOUND OR VC_CURSOR%NOTFOUND IS NULL;

			IF VC_CURSOR_RECORD.SHPMT_TYPE_CD IN(2,3,5)
			THEN

			-- (1) COUNT BLS THAT ATTACHED TO CNTNR IN VSSL MFST

			SELECT COUNT(*)
			INTO CNTNR_BLS_IN_VSSL
  	 		FROM
			(SELECT DISTINCT VB.BL_SEQ
			FROM VSSL_BL_ITEMS VBI,VSSL_BLS VB
  	 		WHERE VBI.PORT_CD = VC_CURSOR_RECORD.PORT_CD
			AND VBI.MFST_TYPE = VC_CURSOR_RECORD.MFST_TYPE
			AND VBI.MFST_NBR = VC_CURSOR_RECORD.MFST_NBR
			AND VBI.MFST_DT = VC_CURSOR_RECORD.MFST_DT
			AND VBI.CNTNR_SEQ = VC_CURSOR_RECORD.CNTNR_SEQ
			AND VB.PORT_CD = VBI.PORT_CD
			AND VB.MFST_TYPE = VBI.MFST_TYPE
			AND VB.MFST_NBR = VBI.MFST_NBR
			AND VB.MFST_DT = VBI.MFST_DT
			AND VB.BL_SEQ = VBI.BL_SEQ
			AND VB.DLVRY_PORT_CD = :SHPMTS_TRNFR_LETRS.DEST_PORT_CD
			AND VB.BL_STA_CD IN (1,21)
			AND VB.BL_STG_CD = 5);

			-- (2) COUNT BLS THAT ATTACHED TO THE SAME CNTNR IN TRNSFR VYG

			SELECT COUNT(*)
			INTO CNTNR_BLS_IN_VYG
			FROM
 			(SELECT DISTINCT VBI.BL_SEQ
			FROM VSSL_BL_ITEMS VBI,SHPMTS_TRNFR_ITEMS STI
  			WHERE STI.SRCE_PORT_CD = :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD
			AND STI.VYG_NBR = :SHPMTS_TRNFR_LETRS.VYG_NBR
			AND STI.VYG_DT = :SHPMTS_TRNFR_LETRS.VYG_DT
  			AND VBI.PORT_CD = STI.SRCE_PORT_CD
  			AND VBI.MFST_TYPE = STI.MFST_TYPE
  			AND VBI.MFST_NBR = STI.VSSL_MFST_NBR
  			AND VBI.MFST_DT = STI.VSSL_MFST_DT
			AND VBI.BL_SEQ = STI.BL_SEQ
			AND VBI.ITEM_SEQ = STI.BL_ITEM_SEQ
			AND VBI.PORT_CD = VC_CURSOR_RECORD.PORT_CD
			AND VBI.MFST_TYPE = VC_CURSOR_RECORD.MFST_TYPE
			AND VBI.MFST_NBR = VC_CURSOR_RECORD.MFST_NBR
			AND VBI.MFST_DT = VC_CURSOR_RECORD.MFST_DT
			AND VBI.CNTNR_SEQ = VC_CURSOR_RECORD.CNTNR_SEQ);


			IF CNTNR_BLS_IN_VYG < CNTNR_BLS_IN_VSSL
			THEN

			--STR.DISPALERT('هل تريد الاستمرار؟',' الحاوية رقم'|| VC_CURSOR_RECORD.CNTNR_SEQ ||'يوجد بوالص مرتبطة بالحاوية و لم يتم ربطها على الرحلة' ,'ERROR');
			ALERT_RET := STR.DISPALERT('  هل تريد الاستمرار؟ '||'  بالحاوية رقم  '|| VC_CURSOR_RECORD.CNTNR_SEQ ||'  يوجد بوالص مرتبطة بالحاوية و لم يتم ربطها على الرحلة  ','USR_CONFIRM');
			IF ALERT_RET = ALERT_BUTTON2
			THEN
				raise form_trigger_failure;
   		END IF;
			END IF;
			END IF;
	 	END LOOP;
		END IF;
		CLOSE VC_CURSOR;
EXCEPTION
	WHEN NO_DATA_FOUND THEN NULL;

END;
```

### PU CHK_BL_ATTCHD_VYG (Function, 52 lines)

```plsql
FUNCTION CHK_BL_ATTCHD_VYG RETURN BOOLEAN IS

V_VYG_NBR NUMBER := NULL;
V_VYG_MFST_NBR NUMBER := NULL;
V_VYG_DT DATE;
V_VYG_MFST_DT DATE;
VYG_DT VARCHAR2(30);
VYG_MFST_DT VARCHAR2(30);

BEGIN

	SELECT TM.VYG_MFST_NBR,TM.VYG_MFST_DT,TM.VYG_NBR,TM.VYG_DT
	INTO V_VYG_MFST_NBR,V_VYG_MFST_DT,V_VYG_NBR,V_VYG_DT
	FROM SHPMTS_TRNFR_MFSTS TM,SHPMTS_TRNFR_ITEMS TI
	WHERE TI.SRCE_PORT_CD = :SHPMTS_TRNFR_MFSTS.SRCE_PORT_CD
	AND TI.MFST_TYPE = 1
	AND TI.VSSL_MFST_NBR = :SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR
	AND TI.VSSL_MFST_DT = :SHPMTS_TRNFR_MFSTS.VSSL_MFST_DT
	AND TI.BL_SEQ = :SHPMTS_TRNFR_ITEMS.BL_SEQ
	AND ROWNUM = 1
	AND TM.SRCE_PORT_CD = TI.SRCE_PORT_CD
	AND TM.VYG_MFST_NBR = TI.VYG_MFST_NBR
	AND TM.VYG_MFST_DT = TI.VYG_MFST_DT;


	IF V_VYG_NBR IS NOT NULL AND V_VYG_MFST_NBR IS NOT NULL
			AND (V_VYG_NBR != :SHPMTS_TRNFR_LETRS.VYG_NBR
				OR V_VYG_DT != :SHPMTS_TRNFR_LETRS.VYG_DT
				OR V_VYG_MFST_NBR != :SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR
				OR V_VYG_MFST_DT != :SHPMTS_TRNFR_MFSTS.VYG_MFST_DT)
	THEN
		VYG_DT := TO_CHAR(V_VYG_DT,'MI-MM-YYYY');
		VYG_MFST_DT := TO_CHAR(V_VYG_MFST_DT,'MI-MM-YYYY');
		STR.DISPALERT(' البوليصة مرتبطة على الرحلة رقم '||V_VYG_NBR||'  بتاريخ '||VYG_DT||' بالمانفيست رقم '||V_VYG_MFST_NBR||' بتاريخ '||VYG_MFST_DT, 'INFORMATION');
		RETURN TRUE;

	ELSIF V_VYG_NBR IS NOT NULL AND V_VYG_MFST_NBR IS NOT NULL
			AND (V_VYG_NBR = :SHPMTS_TRNFR_LETRS.VYG_NBR
				AND V_VYG_DT = :SHPMTS_TRNFR_LETRS.VYG_DT
				AND V_VYG_MFST_NBR = :SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR
				AND V_VYG_MFST_DT = :SHPMTS_TRNFR_MFSTS.VYG_MFST_DT)
	THEN
		DISP_BL_DATA;
		RETURN FALSE;
	ELSE
		RETURN FALSE;
	END IF;

EXCEPTION
	WHEN NO_DATA_FOUND THEN RETURN FALSE;

END;
```

### PU CHANGE_SPECIFIC_BL_STATUS (Procedure, 29 lines)

```plsql
PROCEDURE CHANGE_SPECIFIC_BL_STATUS(V_PORT_CD IN NUMBER,V_MFST_TYPE IN NUMBER,V_MFST_NBR IN NUMBER,V_MFST_DT IN DATE,V_BL_SEQ IN NUMBER,ATTCH_FLAG IN BOOLEAN) IS
 NEW_BL_STA NUMBER;
 NEW_ITEM_STA NUMBER;
BEGIN
 IF ATTCH_FLAG THEN
  IF :PARAMETER.P_CURR_PORT_CD <> :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD THEN
   NEW_BL_STA := 21;
   NEW_ITEM_STA := 1;
  ELSE
   NEW_BL_STA := 8;
   NEW_ITEM_STA := 3;
  END IF;
 ELSE
  IF :PARAMETER.P_CURR_PORT_CD <> :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD THEN
   NEW_BL_STA := 21;
  ELSE
   NEW_BL_STA := 1;
  END IF;
  NEW_ITEM_STA := 1;
 END IF;

 UPDATE VSSL_BLS SET BL_STA_CD = NEW_BL_STA
 WHERE PORT_CD = V_PORT_CD AND MFST_TYPE = V_MFST_TYPE AND MFST_NBR = V_MFST_NBR
 AND MFST_DT = V_MFST_DT AND BL_SEQ = V_BL_SEQ;

 UPDATE VSSL_BL_ITEMS SET QTY_BALC = 0,WT_BALC = 0,ITEM_STA_CD = NEW_ITEM_STA
 WHERE PORT_CD = V_PORT_CD AND MFST_TYPE = V_MFST_TYPE AND MFST_NBR = V_MFST_NBR
 AND MFST_DT = V_MFST_DT AND BL_SEQ = V_BL_SEQ;
END;
```

### PU CALL_VSSL_MFSTS_LOV (Procedure, 36 lines)

```plsql
PROCEDURE CALL_VSSL_MFSTS_LOV IS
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
   Add_Parameter(pl_id, 'P_MFST_NBR', TEXT_PARAMETER, :SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR);
  Add_Parameter(pl_id, 'P_MFST_TYPE', TEXT_PARAMETER, 1);
   Add_Parameter(pl_id, 'P_PORT_CD', TEXT_PARAMETER, :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD);
--Add_Parameter(pl_id, 'P_MFST_STG_CD', TEXT_PARAMETER, 5);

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

### PU CALL_TRNFR_VYGS_LOV (Procedure, 34 lines)

```plsql
PROCEDURE CALL_TRNFR_VYGS_LOV IS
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

   Add_Parameter(pl_id, 'WINDOW_TITLE ', TEXT_PARAMETER,'قائمة رحلات نقل البضائع بين الجمارك البحرية و الميناء الجاف');
   Add_Parameter(pl_id, 'WINDOW_WIDTH ', TEXT_PARAMETER, 7.5);
   Add_Parameter(pl_id, 'ROW_COUNT', TEXT_PARAMETER, 6);
   Add_Parameter(pl_id, 'WINDOW_X_POS', TEXT_PARAMETER, .5);
   Add_Parameter(pl_id, 'WINDOW_Y_POS', TEXT_PARAMETER, 1.0);
   Add_Parameter(pl_id, 'P_VYG_NBR', TEXT_PARAMETER, :SHPMTS_TRNFR_LETRS.VYG_NBR);
   Add_Parameter(pl_id, 'P_SRC_PORT', TEXT_PARAMETER, :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD);

   CALL_FORM('LOV_SEA_TRNFR_VYGS.fmx ',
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

### PU CALL_TRNFR_MFSTS_LOV (Procedure, 36 lines)

```plsql
PROCEDURE CALL_TRNFR_MFSTS_LOV IS
RET NUMBER;
pl_id   ParamList;
 BEGIN
   pl_id := Get_Parameter_List('VYG_MFSTS');
   IF Id_Null(pl_id) THEN
     pl_id := Create_Parameter_List('VYG_MFSTS');
     IF Id_Null(pl_id) THEN
       ret := Str.Dispalert('Error creating parameter list LOV_VYG_MFSTS ', 'SYSTEM_ERROR');
       RAISE Form_Trigger_Failure;
     END IF;

   Add_Parameter(pl_id, 'WINDOW_TITLE ', TEXT_PARAMETER,'قائمة مانفيستات نقل البضائع بين الجمارك البحرية و الميناء الجاف');
   Add_Parameter(pl_id, 'WINDOW_WIDTH ', TEXT_PARAMETER, 7.5);
   Add_Parameter(pl_id, 'ROW_COUNT', TEXT_PARAMETER, 10);
   Add_Parameter(pl_id, 'WINDOW_X_POS', TEXT_PARAMETER, .5);
   Add_Parameter(pl_id, 'WINDOW_Y_POS', TEXT_PARAMETER, 1.0);
   Add_Parameter(pl_id, 'P_VYG_NBR', TEXT_PARAMETER, :SHPMTS_TRNFR_LETRS.VYG_NBR);
   Add_Parameter(pl_id, 'P_VYG_DT', TEXT_PARAMETER, :SHPMTS_TRNFR_LETRS.VYG_DT);
   Add_Parameter(pl_id, 'P_SRCE_PORT_CD', TEXT_PARAMETER, :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD);
   Add_Parameter(pl_id, 'P_VYG_MFST_NBR', TEXT_PARAMETER, :SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR);

   CALL_FORM('LOV_SEA_TRNFR_MFSTS.fmx ',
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

### PU CALL_TRNFR_ITEMS_LOV (Procedure, 42 lines)

```plsql
PROCEDURE CALL_TRNFR_ITEMS_LOV IS

RET NUMBER;
pl_id   ParamList;
 BEGIN
   pl_id := Get_Parameter_List('VYG_MFST_ITEMS');
   IF Id_Null(pl_id) THEN
     pl_id := Create_Parameter_List('VYG_MFST_ITEMS');
     IF Id_Null(pl_id) THEN
       ret := Str.Dispalert('Error creating parameter list LOV_VYG_MFST_ITEMS ', 'SYSTEM_ERROR');
       RAISE Form_Trigger_Failure;
     END IF;

   Add_Parameter(pl_id, 'WINDOW_TITLE ', TEXT_PARAMETER,'قائمة أصناف ارساليات  رحلات نقل البضائع بين الجمارك البحرية و الميناء الجاف لمانفيست النقل المعروض');
   Add_Parameter(pl_id, 'WINDOW_WIDTH ', TEXT_PARAMETER, 7.5);
   Add_Parameter(pl_id, 'ROW_COUNT', TEXT_PARAMETER, 12);
   Add_Parameter(pl_id, 'WINDOW_X_POS', TEXT_PARAMETER, .5);
   Add_Parameter(pl_id, 'WINDOW_Y_POS', TEXT_PARAMETER, 1.0);

	 Add_Parameter(pl_id, 'P_VYG_MFST_NBR', TEXT_PARAMETER,:SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR);
   Add_Parameter(pl_id, 'P_VYG_MFST_DT', TEXT_PARAMETER, :SHPMTS_TRNFR_MFSTS.VYG_MFST_DT);
   Add_Parameter(pl_id, 'P_SRCE_PORT_CD', TEXT_PARAMETER, :SHPMTS_TRNFR_MFSTS.SRCE_PORT_CD);

   CALL_FORM('LOV_BL_TRNFR_ITEMS.fmx ',
              no_hide,
              no_replace,
              no_query_only,
              pl_id);

IF :GLOBAL.PRCSD_ITEM_SEQ IS NOT NULL
THEN
	CLEAR_BLOCK(NO_VALIDATE);
	EXECUTE_QUERY(NO_VALIDATE);
END IF;


   Destroy_Parameter_List(pl_id);
   ELSE
     --ret := Str.DispAlert('Parameter list '||pl_name||' already EXISTS!','INFORMATION');
     RAISE Form_Trigger_Failure;
   END IF;
 END;
```

### PU CALL_REP (Procedure, 27 lines)

```plsql
  PROCEDURE CALL_REP (VYG_OR_MFST IN NUMBER) IS
	RET NUMBER;
	pl_id   ParamList;
BEGIN


pl_id := Get_Parameter_List('TMPLT_MOD_CALL');
IF Id_Null(pl_id) THEN
       ret := Str.Dispalert('Error FIND parameter list TMPLT_MOD_CALL', 'SYSTEM_ERROR');
       RAISE Form_Trigger_Failure;
END IF;

IF VYG_OR_MFST = 2		-- PRINT VYG MFST
THEN

Add_Parameter(pl_id, 'P_VYG_MAN_NBR', TEXT_PARAMETER, :SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR);
Add_Parameter(pl_id, 'P_VYG_MAN_DT', TEXT_PARAMETER, to_char(:SHPMTS_TRNFR_MFSTS.VYG_MFST_DT, 'MI-MM-YYYY'));
END IF;


Add_Parameter(pl_id, 'P_SRCE_PORT_CD', TEXT_PARAMETER, :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD);
Add_Parameter(pl_id, 'P_VYG_NBR', TEXT_PARAMETER, :SHPMTS_TRNFR_LETRS.VYG_NBR);
--Add_Parameter(pl_id, 'P_VYG_DT', TEXT_PARAMETER, :SHPMTS_TRNFR_LETRS.VYG_DT);
Add_Parameter(pl_id, 'P_VYG_DT', TEXT_PARAMETER,to_char( :SHPMTS_TRNFR_LETRS.VYG_DT, 'MI-MM-YYYY'));


 END;
```

### PU CALL_MFST_BLS_LOV (Procedure, 38 lines)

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
   Add_Parameter(pl_id, 'P_PORT_CD', TEXT_PARAMETER,:SHPMTS_TRNFR_MFSTS.SRCE_PORT_CD);
   Add_Parameter(pl_id, 'P_MFST_TYPE', TEXT_PARAMETER,1);
   Add_Parameter(pl_id, 'P_MFST_NBR', TEXT_PARAMETER,:SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR);
   Add_Parameter(pl_id, 'P_MFST_DT', TEXT_PARAMETER,:SHPMTS_TRNFR_MFSTS.VSSL_MFST_DT);
   Add_Parameter(pl_id, 'P_DLVRY_PORT_CD', TEXT_PARAMETER,:SHPMTS_TRNFR_LETRS.DEST_PORT_CD);

   CALL_FORM('LOV_VSSL_BLS.fmx ',
              no_hide,
              no_replace,
              no_query_only,
              pl_id);

	IF  :GLOBAL.BL_SEQ IS NOT NULL THEN
		:SHPMTS_TRNFR_ITEMS.BL_SEQ := :GLOBAL.BL_SEQ;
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

### PU CALL_BL_ITEMS_LOV (Procedure, 45 lines)

```plsql
PROCEDURE CALL_BL_ITEMS_LOV IS
   pl_id   ParamList;
   PL_NAME VARCHAR2(100) := 'LOV_VSSL_BL_ITEMS';

 BEGIN

   pl_id := Get_Parameter_List(PL_NAME);
   IF Id_Null(pl_id) THEN
     pl_id := Create_Parameter_List(PL_NAME);
     IF Id_Null(pl_id) THEN
		Str.Dispalert('Error creating parameter list ' || PL_NAME , 'SYSTEM_ERROR');
	      RAISE Form_Trigger_Failure;
     END IF;

   Add_Parameter(pl_id, 'WINDOW_TITLE ', TEXT_PARAMETER,'قائمة أصناف البوليــصــة المعروضة  ');
   Add_Parameter(pl_id, 'WINDOW_WIDTH ', TEXT_PARAMETER, 7.5);
   Add_Parameter(pl_id, 'WINDOW_X_POS', TEXT_PARAMETER, 0.4);
   Add_Parameter(pl_id, 'WINDOW_Y_POS', TEXT_PARAMETER, 1);
   Add_Parameter(pl_id, 'ROW_COUNT', TEXT_PARAMETER, 12);

   Add_Parameter(pl_id, 'P_PORT_CD', TEXT_PARAMETER,:SHPMTS_TRNFR_MFSTS.SRCE_PORT_CD);
   Add_Parameter(pl_id, 'P_MFST_TYPE', TEXT_PARAMETER,1);
   Add_Parameter(pl_id, 'P_MFST_NBR', TEXT_PARAMETER,:SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR);
   Add_Parameter(pl_id, 'P_MFST_DT', TEXT_PARAMETER,:SHPMTS_TRNFR_MFSTS.VSSL_MFST_DT);
      Add_Parameter(pl_id, 'P_BL_SEQ', TEXT_PARAMETER,:SHPMTS_TRNFR_ITEMS.BL_SEQ);

   CALL_FORM('LOV_VSSL_BL_ITEMS.fmx ',
              no_hide,
              no_replace,
              no_query_only,
              pl_id);

	IF  :GLOBAL.ITEM_SEQ IS NOT NULL
	THEN
		:SHPMTS_TRNFR_ITEMS.BL_ITEM_SEQ := :GLOBAL.ITEM_SEQ;
		DISP_BL_ITEM_DATA ;
		:GLOBAL.ITEM_SEQ := NULL;
	END IF;
   Destroy_Parameter_List(pl_id);
   ELSE
	Str.DispAlert('Parameter list '|| PL_NAME ||' already EXISTS!','INFORMATION');
      RAISE Form_Trigger_Failure;
   END IF;

 END;
```

### PU ATTCH_BL_ITEMS (Procedure, 58 lines)

```plsql
PROCEDURE ATTCH_BL_ITEMS IS
NEW_SEQ NUMBER;
BL_ITEM_REC VSSL_BL_ITEMS%ROWTYPE;
CURSOR C_BL_ITEMS IS
	SELECT *
	FROM VSSL_BL_ITEMS
	WHERE PORT_CD = :SHPMTS_TRNFR_MFSTS.SRCE_PORT_CD
	AND MFST_TYPE = 1
	AND MFST_NBR = :SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR
	AND MFST_DT = :SHPMTS_TRNFR_MFSTS.VSSL_MFST_DT
	AND BL_SEQ = :SHPMTS_TRNFR_ITEMS.BL_SEQ;

DEST_PORT NUMBER := NULL;

BEGIN
 IF :PARAMETER.P_PORT_TYPE = 2 THEN
  DEST_PORT := :PARAMETER.P_CURR_PORT_CD;
 END IF;


--	DETACH_BL_ITEMS;
	OPEN C_BL_ITEMS;
	FETCH C_BL_ITEMS INTO BL_ITEM_REC;
	WHILE C_BL_ITEMS%FOUND LOOP
  NEW_SEQ := GET_NEXT_TI_SEQ;




	INSERT INTO SHPMTS_TRNFR_ITEMS
      (SRCE_PORT_CD,MFST_TYPE,VYG_MFST_NBR,VYG_MFST_DT,PRCSD_ITEM_SEQ,
       VSSL_MFST_NBR,VSSL_MFST_DT,BL_SEQ,BL_ITEM_SEQ,TRNFR_QTY,TRNFR_WT,
       TRNSPRT_CAR_MRK,VYG_NBR,VYG_DT,DEST_PORT_CD)
	VALUES (:SHPMTS_TRNFR_MFSTS.SRCE_PORT_CD,1,
		:SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR,
		:SHPMTS_TRNFR_MFSTS.VYG_MFST_DT,
		NEW_SEQ,
		:SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR,
		:SHPMTS_TRNFR_MFSTS.VSSL_MFST_DT,
		BL_ITEM_REC.BL_SEQ,
		BL_ITEM_REC.ITEM_SEQ,
		BL_ITEM_REC.ACTL_QTY,
		BL_ITEM_REC.ACTL_WGT,
		:TRNSPRT_CAR_MRK,
		:SHPMTS_TRNFR_ITEMS.VYG_NBR,
		:SHPMTS_TRNFR_ITEMS.VYG_DT,
		DEST_PORT
		);


	FETCH C_BL_ITEMS INTO BL_ITEM_REC;
	END LOOP;
	CLOSE C_BL_ITEMS;


CHNG_BL_STATUS(TRUE);
SYNCHRONIZE;
END;
```

### PU ATTACH_SPECIFIC_BILL (Procedure, 44 lines)

```plsql
PROCEDURE ATTACH_SPECIFIC_BILL(V_PORT_CD IN NUMBER,V_MFST_TYPE IN NUMBER,V_MFST_NBR IN NUMBER,V_MFST_DT IN DATE,V_BL_SEQ IN NUMBER) IS
 NEW_SEQ NUMBER;
 BL_ITEM_REC VSSL_BL_ITEMS%ROWTYPE;

 ACTV_RET BOOLEAN;
 PKEY VARCHAR2(200);

 CURSOR C_BL_ITEMS IS
  SELECT * FROM VSSL_BL_ITEMS
  WHERE PORT_CD = V_PORT_CD AND MFST_TYPE = V_MFST_TYPE AND MFST_NBR = V_MFST_NBR
  AND MFST_DT = V_MFST_DT AND BL_SEQ = V_BL_SEQ;
 DEST_PORT NUMBER := NULL;
BEGIN
 IF :PARAMETER.P_PORT_TYPE = 2 THEN
  DEST_PORT := :PARAMETER.P_CURR_PORT_CD;
 END IF;
 --DETACH_SPECIFIC_BL(V_PORT_CD,V_MFST_TYPE,V_MFST_NBR,V_MFST_DT,V_BL_SEQ);
 OPEN C_BL_ITEMS;
 FETCH C_BL_ITEMS INTO BL_ITEM_REC;
 WHILE C_BL_ITEMS%FOUND LOOP
  NEW_SEQ := GET_NEXT_TI_SEQ;
  INSERT INTO SHPMTS_TRNFR_ITEMS(SRCE_PORT_CD,MFST_TYPE,VYG_MFST_NBR,VYG_MFST_DT,PRCSD_ITEM_SEQ,
                                 VSSL_MFST_NBR,VSSL_MFST_DT,BL_SEQ,BL_ITEM_SEQ,TRNFR_QTY,TRNFR_WT,
                                 TRNSPRT_CAR_MRK,VYG_NBR,VYG_DT,DEST_PORT_CD)
                          VALUES(:SHPMTS_TRNFR_MFSTS.SRCE_PORT_CD,V_MFST_TYPE,
                                 :SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR,:SHPMTS_TRNFR_MFSTS.VYG_MFST_DT,
                                 NEW_SEQ,V_MFST_NBR,V_MFST_DT,V_BL_SEQ,BL_ITEM_REC.ITEM_SEQ,
                                 BL_ITEM_REC.ACTL_QTY,BL_ITEM_REC.ACTL_WGT,:TRNSPRT_CAR_MRK,
                                 :SHPMTS_TRNFR_LETRS.VYG_NBR,:SHPMTS_TRNFR_LETRS.VYG_DT,DEST_PORT);

  FETCH C_BL_ITEMS INTO BL_ITEM_REC;
 END LOOP;
 CLOSE C_BL_ITEMS;

-- Begin Added By A.Hassan on 19-11-2006
 PKEY := V_PORT_CD || '!' || V_MFST_TYPE || '!' || V_MFST_NBR || '!' || V_MFST_DT || '!' || V_BL_SEQ;
 ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,4,32,PKEY);
 IF ACTV_RET = FALSE THEN
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
-- End Added By A.Hassan on 19-11-2006

 CHANGE_SPECIFIC_BL_STATUS(V_PORT_CD,V_MFST_TYPE,V_MFST_NBR,V_MFST_DT,V_BL_SEQ,TRUE);
END;
```

### PU ATTACH_BLS_AND_CNTNRS (Procedure, 65 lines)

```plsql
PROCEDURE ATTACH_BLS_AND_CNTNRS IS
 V_BLS VARCHAR2(10000);
 V_CNTNRS VARCHAR2(10000);
 V_BL_SEQ NUMBER := NULL;
 V_CNTNR_SEQ NUMBER := NULL;
 V_TXT_SEQ NUMBER;
 V_ADDED_BLS VARCHAR2(10000) := '#';
 MESSAGE_LEVEL NUMBER := :SYSTEM.MESSAGE_LEVEL;
 CURSOR CNTNR_BLS(VAR_CNTNR_SEQ IN NUMBER) IS
  SELECT DISTINCT VBI.BL_SEQ FROM VSSL_BL_ITEMS VBI,VSSL_BLS VB
  WHERE VBI.PORT_CD = :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD AND VBI.MFST_TYPE = :SHPMTS_TRNFR_MFSTS.VSSL_MFST_TYPE
  AND VBI.MFST_NBR = :SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR AND VBI.MFST_DT = :SHPMTS_TRNFR_MFSTS.VSSL_MFST_DT
  AND VBI.CNTNR_SEQ = VAR_CNTNR_SEQ AND VBI.ITEM_STA_CD = 1
  AND VBI.PORT_CD = VB.PORT_CD AND VBI.MFST_TYPE = VB.MFST_TYPE
  AND VBI.MFST_NBR = VB.MFST_NBR AND VBI.MFST_DT = VB.MFST_DT
  AND VBI.BL_SEQ = VB.BL_SEQ AND VB.DLVRY_PORT_CD = :SHPMTS_TRNFR_LETRS.DEST_PORT_CD
  AND VB.STRG_LOC_CD = 0 AND VB.BL_STG_CD = 5 AND VB.PNLTY_STA <> 2
  AND NVL(VB.EDI_STA_CD,0) <> 4;
BEGIN
-- CHECK IF ADDING NEW BILLS TO VOYAGE IS ALLOWED BEFORE SHOWING LOV
 V_BLS := :GLOBAL.SELECTED_BLS;
 V_CNTNRS := :GLOBAL.SELECTED_CNTNRS;

 WHILE V_BLS IS NOT NULL LOOP
  V_TXT_SEQ := INSTR(V_BLS,'#');
  IF V_TXT_SEQ > 0 THEN
   V_BL_SEQ := SUBSTR(V_BLS,1,V_TXT_SEQ - 1);
   V_BLS := SUBSTR(V_BLS,V_TXT_SEQ + 1);
  ELSE
   V_BL_SEQ := V_BLS;
   V_BLS := NULL;
  END IF;
  IF INSTR(V_ADDED_BLS,TO_CHAR(V_BL_SEQ)) = 0 THEN
   V_ADDED_BLS := V_ADDED_BLS || TO_CHAR(V_BL_SEQ) || '#';
   ATTACH_SPECIFIC_BILL(:SHPMTS_TRNFR_LETRS.SRCE_PORT_CD,:SHPMTS_TRNFR_MFSTS.VSSL_MFST_TYPE,:SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR,:SHPMTS_TRNFR_MFSTS.VSSL_MFST_DT,V_BL_SEQ);
  END IF;
 END LOOP;

 WHILE V_CNTNRS IS NOT NULL LOOP
  V_TXT_SEQ := INSTR(V_CNTNRS,'#');
  IF V_TXT_SEQ > 0 THEN
   V_CNTNR_SEQ := SUBSTR(V_CNTNRS,1,V_TXT_SEQ - 1);
   V_CNTNRS := SUBSTR(V_CNTNRS,V_TXT_SEQ + 1);
  ELSE
   V_CNTNR_SEQ := V_CNTNRS;
   V_CNTNRS := NULL;
  END IF;
  FOR I IN CNTNR_BLS(V_CNTNR_SEQ) LOOP
   IF INSTR(V_ADDED_BLS,TO_CHAR(I.BL_SEQ)) = 0 THEN
    V_ADDED_BLS := V_ADDED_BLS || TO_CHAR(I.BL_SEQ) || '#';
    ATTACH_SPECIFIC_BILL(:SHPMTS_TRNFR_LETRS.SRCE_PORT_CD,:SHPMTS_TRNFR_MFSTS.VSSL_MFST_TYPE,:SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR,:SHPMTS_TRNFR_MFSTS.VSSL_MFST_DT,I.BL_SEQ);
   END IF;
  END LOOP;
 END LOOP;

 IF V_ADDED_BLS IS NOT NULL THEN
  :SYSTEM.MESSAGE_LEVEL := 25;
  COMMIT;
  :SYSTEM.MESSAGE_LEVEL := MESSAGE_LEVEL;
  STR.DISPALERT('تم إضافة جميع البوالص المربوطة على الحاويات المختارة إلى الرحلة بنجاح','ERROR');
  GO_BLOCK('SHPMTS_TRNFR_ITEMS_CNTNR');
  EXECUTE_QUERY;
  DSP_TOTALS;
 END IF;
END;
```

### PU ADJ_FUNS (Procedure, 128 lines)

```plsql
PROCEDURE adj_funs IS
 BLS_COUNT NUMBER := 0;
BEGIN
 TMPLT.DISABLE_FUN('TRNFR2AGNT');
 TMPLT.DISABLE_FUN('TRNFR2REVIEW');
 TMPLT.DISABLE_FUN('ACCEPT_VYG');
 TMPLT.DISABLE_FUN('REJECT_VYG');
 TMPLT.DISABLE_FUN('TRNFR2DEST');
 TMPLT.DISABLE_FUN('RE_OPEN_VYG_BLS');
 TMPLT.DISABLE_FUN('BACK4CRRCT');
 TMPLT.DISABLE_FUN('ADD_VYG_BLS');
 TMPLT.DISABLE_FUN('RE_OPEN_ADD_VYG_BLS');

 IF :GLOBAL.CURSOR_BLOCK = 'TRNFR_MTHDS' OR :GLOBAL.CURSOR_BLOCK = 'SHPMTS_TRNFR_ITEMS' OR :SHPMTS_TRNFR_LETRS.VYG_NBR IS NULL OR :SHPMTS_TRNFR_LETRS.VYG_DT IS NULL THEN
  TMPLT.DISABLE_FUN('DSP_BLS');
  TMPLT.DISABLE_FUN('DSP_CNTNRS');
  TMPLT.DISABLE_FUN('DSP_CHASIH');
  TMPLT.DISABLE_FUN('PRINT_VYG');
  TMPLT.DISABLE_FUN('PRINT_TRNMNF');
 ELSE
  TMPLT.ENABLE_FUN('DSP_BLS');
  TMPLT.ENABLE_FUN('DSP_CNTNRS');
  TMPLT.ENABLE_FUN('DSP_CHASIH');
  TMPLT.ENABLE_FUN('PRINT_VYG');
  TMPLT.ENABLE_FUN('PRINT_TRNMNF');
 END IF;

 IF  :GLOBAL.CURSOR_BLOCK = 'SHPMTS_TRNFR_MFSTS'  AND :SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR IS NOT NULL
 THEN
 	TMPLT.ENABLE_FUN('PRINT_TRNMNF');
 ELSE
	TMPLT.DISABLE_FUN('PRINT_TRNMNF');
 END IF;

 IF :GLOBAL.CURSOR_BLOCK = 'SHPMTS_TRNFR_ITEMS'  AND :SHPMTS_TRNFR_ITEMS.BL_SEQ IS NOT NULL
 THEN

 	TMPLT.ENABLE_FUN('OPEN_VSSL_DTLS');
 	TMPLT.ENABLE_FUN('CD45_OPEN_JRNLS_FRM');
 ELSE
  	TMPLT.DISABLE_FUN('OPEN_VSSL_DTLS');
 	TMPLT.DISABLE_FUN('CD45_OPEN_JRNLS_FRM');
 END IF;

 IF GET_RECORD_PROPERTY(GET_BLOCK_PROPERTY('SHPMTS_TRNFR_LETRS',CURRENT_RECORD),'SHPMTS_TRNFR_LETRS',STATUS) IN ('NEW','INSERT')
 THEN
 	TMPLT.ENB_DIS_FUN_BUT;
	RETURN;
 END IF;

 IF :SHPMTS_TRNFR_LETRS.VYG_STA_CD = 1
 THEN
 	 TMPLT.ENABLE_FUN('TRNFR2REVIEW');
 ELSIF :SHPMTS_TRNFR_LETRS.VYG_STA_CD = 2 THEN
 	IF :PARAMETER.P_USER_TYPE != 3
	THEN
	   TMPLT.ENABLE_FUN('ACCEPT_VYG');
	   TMPLT.ENABLE_FUN('REJECT_VYG');
	END IF;
 ELSIF :SHPMTS_TRNFR_LETRS.VYG_STA_CD = 3
 THEN
 	TMPLT.ENABLE_FUN('TRNFR2REVIEW');


 ELSIF :SHPMTS_TRNFR_LETRS.VYG_STA_CD IN ( 5,25)
 THEN
	   TMPLT.ENABLE_FUN('ACCEPT_VYG');


 ELSIF :SHPMTS_TRNFR_LETRS.VYG_STA_CD IN ( 4 ,24)
 THEN
	 IF :PARAMETER.P_USER_TYPE != 3
	 THEN
		TMPLT.ENABLE_FUN('BACK4CRRCT');
		IF :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD = :PARAMETER.P_CURR_PORT_CD
		THEN
			TMPLT.ENABLE_FUN('TRNFR2DEST');
		END IF;
  	END IF;

 ELSIF :SHPMTS_TRNFR_LETRS.VYG_STA_CD = 7 and :PARAMETER.P_USER_TYPE != 3 and :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD = :PARAMETER.P_CURR_PORT_CD
 THEN
	TMPLT.ENABLE_FUN('TRNFR2DEST');

 ELSIF :SHPMTS_TRNFR_LETRS.VYG_STA_CD = 6 THEN
 	IF :PARAMETER.P_USER_TYPE != 3 AND
		:SHPMTS_TRNFR_LETRS.DEST_PORT_CD = :PARAMETER.P_CURR_PORT_CD THEN
		TMPLT.ENABLE_FUN('RE_OPEN_VYG_BLS');

  	END IF;
	TMPLT.ENABLE_FUN('ADD_VYG_BLS');
 END IF;

 IF :SHPMTS_TRNFR_LETRS.DEST_PORT_CD = :PARAMETER.P_CURR_PORT_CD THEN
  IF :PARAMETER.P_USER_TYPE != 3 THEN
   IF :SHPMTS_TRNFR_LETRS.VYG_STA_CD <> 6 THEN
    SELECT COUNT(1) INTO BLS_COUNT FROM DUAL WHERE EXISTS
    (SELECT 1
     FROM VSSL_BLS VB,SHPMTS_TRNFR_ITEMS STI,SHPMTS_TRNFR_MFSTS STM,SHPMTS_TRNFR_LETRS STL
     WHERE VB.PORT_CD = STI.SRCE_PORT_CD AND
           VB.MFST_TYPE = STI.MFST_TYPE AND
           VB.MFST_NBR = STI.VSSL_MFST_NBR AND
           VB.MFST_DT = STI.VSSL_MFST_DT AND
           VB.BL_SEQ = STI.BL_SEQ AND
           STI.SRCE_PORT_CD = STM.SRCE_PORT_CD AND
           STI.VYG_MFST_NBR = STM.VYG_MFST_NBR AND
           STI.VYG_MFST_DT = STM.VYG_MFST_DT AND
           STM.SRCE_PORT_CD = :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD AND
           STM.VYG_NBR = :SHPMTS_TRNFR_LETRS.VYG_NBR AND
           STM.VYG_DT = :SHPMTS_TRNFR_LETRS.VYG_DT AND
           VB.BL_STA_CD = 8);
    IF BLS_COUNT > 0 THEN
     TMPLT.ENABLE_FUN('RE_OPEN_ADD_VYG_BLS');
    END IF;
   END IF;
  END IF;
 END IF;
   TMPLT.ENABLE_FUN('REVIW_BL');
 IF :PARAMETER.P_USER_TYPE = 3 THEN
  IF :PARAMETER.P_SHPG_AGNT_NBR <> :SHPMTS_TRNFR_MFSTS.VM_SHPG_AGNT_NBR THEN
   IF :PARAMETER.P_SHPG_AGNT_NBR <> :SHPMTS_TRNFR_ITEMS.VB_SHPG_AGNT_NBR THEN
    TMPLT.DISABLE_FUN('REVIW_BL');
   END IF;
  END IF;
 END IF;

 TMPLT.ENB_DIS_FUN_BUT;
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
| ACTIVITY.ADD_ACTIVITY | 11 | PU ATTACH_SPECIFIC_BILL, PU DETACH_SPECIFIC_BL, PU EXEC_FUNS, SHPMTS_TRNFR_ITEMS.PRE-DELETE, SHPMTS_TRNFR_ITEMS.PRE-INSERT, SHPMTS_TRNFR_LETRS.PRE-DELETE, SHPMTS_TRNFR_LETRS.PRE-INSERT, SHPMTS_TRNFR_LETRS.PRE-UPDATE … (+3) |
| ADJ_PRN.ADJ_REPORT_PRINTER | 1 | PU EXECUTE_FUNCTION |
| BO.MFST_DT | 2 | PU CGFK$CHK_SHPMTS_TRNFR_ITEMS_ST, PU CGFK$QRY_SHPMTS_TRNFR_ITEMS_ST |
| BO.MFST_NBR | 2 | PU CGFK$CHK_SHPMTS_TRNFR_ITEMS_ST, PU CGFK$QRY_SHPMTS_TRNFR_ITEMS_ST |
| BO.MFST_TYPE | 2 | PU CGFK$CHK_SHPMTS_TRNFR_ITEMS_ST, PU CGFK$QRY_SHPMTS_TRNFR_ITEMS_ST |
| BO.OWNER_NBR | 2 | PU CGFK$CHK_SHPMTS_TRNFR_ITEMS_ST, PU CGFK$QRY_SHPMTS_TRNFR_ITEMS_ST |
| BO.PORT_CD | 2 | PU CGFK$CHK_SHPMTS_TRNFR_ITEMS_ST, PU CGFK$QRY_SHPMTS_TRNFR_ITEMS_ST |
| CG$DUMMY | 6 | PU CGFK$CHK_SHPMTS_TRNFR_ITEMS2, PU CGFK$CHK_SHPMTS_TRNFR_ITEMS3, PU CGFK$CHK_SHPMTS_TRNFR_MFSTS2, PU CGFK$CHK_SHPMTS_TRNFR_MFSTS3, PU CGFK$CHK_TRNFR_MTHDS_TM_STL_FK, PU CGRI$CHK_SHPMTS_TRNFR_MFSTS |
| CG$SPSS2210_GLOBALS.SHPMTS_TRNFR_ITEMS_CNTNR_WHE | 1 | SHPMTS_TRNFR_ITEMS_CNTNR.PRE-QUERY |
| CG$SPSS2210_GLOBALS.SHPMTS_TRNFR_ITEMS_WHERE | 1 | SHPMTS_TRNFR_ITEMS.PRE-QUERY |
| CG$SPSS2210_GLOBALS.SHPMTS_TRNFR_LETRS_WHERE | 1 | SHPMTS_TRNFR_LETRS.PRE-QUERY |
| CG$SPSS2210_GLOBALS.SHPMTS_TRNFR_MFSTS_WHERE | 1 | SHPMTS_TRNFR_MFSTS.PRE-QUERY |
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
| CGHP$CALL_MS_HELP | 7 | DUMMY.KEY-HELP, FORM.KEY-HELP, SHPMTS_TRNFR_ITEMS.KEY-HELP, SHPMTS_TRNFR_ITEMS_CNTNR.KEY-HELP, SHPMTS_TRNFR_LETRS.KEY-HELP, SHPMTS_TRNFR_MFSTS.KEY-HELP, TRNFR_MTHDS.KEY-HELP |
| CGHP$PRE_FORM | 1 | FORM.PRE-FORM |
| CGLT$TAB_BLOCKS.CGLT$NEW_BLOCK | 2 | FORM.WHEN-NEW-BLOCK-INSTANCE, PU CG$WHEN_NEW_FORM_INSTANCE |
| CGLT$TAB_BLOCKS.CGLT$TAB_CHANGED | 1 | FORM.WHEN-TAB-PAGE-CHANGED |
| CGTE$OTHER_EXCEPTIONS | 19 | DUMMY.KEY-HELP, FORM.KEY-CLRFRM, FORM.KEY-HELP, FORM.WHEN-NEW-FORM-INSTANCE, PU CG$WHEN_NEW_FORM_INSTANCE, SHPMTS_TRNFR_ITEMS.BL_ITEM_SEQ.WHEN-VALIDATE-ITEM, SHPMTS_TRNFR_ITEMS.BL_SEQ.WHEN-VALIDATE-ITEM, SHPMTS_TRNFR_ITEMS.KEY-HELP … (+11) |
| CGTE$POP_ERROR_STACK | 5 | SHPMTS_TRNFR_ITEMS.ON-ERROR, SHPMTS_TRNFR_ITEMS_CNTNR.ON-ERROR, SHPMTS_TRNFR_LETRS.ON-ERROR, SHPMTS_TRNFR_MFSTS.ON-ERROR, TRNFR_MTHDS.ON-ERROR |
| CGTE$STRIP_CONSTRAINT | 6 | PU CGTE$CHECK_CONSTRAINT_VIO, SHPMTS_TRNFR_ITEMS.ON-ERROR, SHPMTS_TRNFR_ITEMS_CNTNR.ON-ERROR, SHPMTS_TRNFR_LETRS.ON-ERROR, SHPMTS_TRNFR_MFSTS.ON-ERROR, TRNFR_MTHDS.ON-ERROR |
| CGTE$STRIP_FIRST_ERROR | 1 | PU CGTE$CHECK_CONSTRAINT_VIO |
| DES$FORM_ERRORS.MSGGETTEXT | 21 | DUMMY.KEY-HELP, FORM.KEY-CQUERY, FORM.KEY-HELP, FORM.KEY-NXTKEY, PU CGRI$CHK_SHPMTS_TRNFR_MFSTS, PU CGTE$CHECK_CONSTRAINT_VIO, SHPMTS_TRNFR_ITEMS.KEY-HELP, SHPMTS_TRNFR_ITEMS.ON-ERROR … (+13) |
| DES$FORM_ERRORS.PUSH | 30 | DUMMY.KEY-HELP, FORM.KEY-CQUERY, FORM.KEY-HELP, FORM.KEY-NXTKEY, PU CGBS$MESSAGE_QUERY_MODE, PU CGRI$CHK_SHPMTS_TRNFR_MFSTS, PU CGTE$CHECK_CONSTRAINT_VIO, SHPMTS_TRNFR_ITEMS.BL_ITEM_SEQ.WHEN-VALIDATE-ITEM … (+22) |
| DES$FORM_ERRORS.RAISE_FAILURE | 16 | FORM.KEY-CQUERY, FORM.KEY-NXTKEY, PU CGRI$CHK_SHPMTS_TRNFR_MFSTS, SHPMTS_TRNFR_ITEMS.ON-ERROR, SHPMTS_TRNFR_ITEMS.POST-QUERY, SHPMTS_TRNFR_ITEMS.PRE-QUERY, SHPMTS_TRNFR_ITEMS_CNTNR.ON-ERROR, SHPMTS_TRNFR_ITEMS_CNTNR.PRE-QUERY … (+8) |
| HIJDATE.COMPARE_HIJ_DATES | 1 | SHPMTS_TRNFR_LETRS.VYG_UNLD_DT.WHEN-VALIDATE-ITEM |
| HIJDATE.CUR_HIJ_DATE | 4 | SHPMTS_TRNFR_LETRS.PRE-INSERT, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED, TOOLBAR.RE_ENTER_QUERY.WHEN-BUTTON-PRESSED, TOOLBAR.SAVE.WHEN-BUTTON-PRESSED |
| HIJDATE.HIJ_DATE_DIFF_IN_DAYS | 1 | SHPMTS_TRNFR_LETRS.VYG_DT.WHEN-VALIDATE-ITEM |
| HIJDATE.VALID_HIJ_DATE | 14 | SHPMTS_TRNFR_ITEMS.VSSL_MFST_DT.WHEN-VALIDATE-ITEM, SHPMTS_TRNFR_ITEMS.VYG_DT.WHEN-VALIDATE-ITEM, SHPMTS_TRNFR_ITEMS.VYG_MFST_DT.WHEN-VALIDATE-ITEM, SHPMTS_TRNFR_LETRS.TRNF_LETR_DT.WHEN-VALIDATE-ITEM, SHPMTS_TRNFR_LETRS.VYG_ARVL_DT.WHEN-VALIDATE-ITEM, SHPMTS_TRNFR_LETRS.VYG_DT.WHEN-VALIDATE-ITEM, SHPMTS_TRNFR_LETRS.VYG_UNLD_DT.WHEN-VALIDATE-ITEM, SHPMTS_TRNFR_MFSTS.VM_ARRVL_DT.WHEN-VALIDATE-ITEM … (+6) |
| INTRFACE.DISP_CALENDAR | 10 | SHPMTS_TRNFR_ITEMS.VSSL_MFST_DT.KEY-LISTVAL, SHPMTS_TRNFR_ITEMS.VYG_DT.KEY-LISTVAL, SHPMTS_TRNFR_ITEMS.VYG_MFST_DT.KEY-LISTVAL, SHPMTS_TRNFR_LETRS.TRNF_LETR_DT.KEY-LISTVAL, SHPMTS_TRNFR_LETRS.VYG_ARVL_DT.KEY-LISTVAL, SHPMTS_TRNFR_LETRS.VYG_DT.KEY-LISTVAL, SHPMTS_TRNFR_LETRS.VYG_UNLD_DT.KEY-LISTVAL, SHPMTS_TRNFR_MFSTS.VYG_DT.KEY-LISTVAL … (+2) |
| INTRFACE.DISP_DATE_CON | 10 | SHPMTS_TRNFR_ITEMS.VSSL_MFST_DT.KEY-F4, SHPMTS_TRNFR_ITEMS.VYG_DT.KEY-F4, SHPMTS_TRNFR_ITEMS.VYG_MFST_DT.KEY-F4, SHPMTS_TRNFR_LETRS.TRNF_LETR_DT.KEY-F4, SHPMTS_TRNFR_LETRS.VYG_ARVL_DT.KEY-F4, SHPMTS_TRNFR_LETRS.VYG_DT.KEY-F4, SHPMTS_TRNFR_LETRS.VYG_UNLD_DT.KEY-F4, SHPMTS_TRNFR_MFSTS.VYG_DT.KEY-F4 … (+2) |
| INTRFACE.MAKE_BLOCK_FULL_OPERATION | 2 | PU CHK_USR_STAT, PU EXEC_FUNS |
| INTRFACE.MAKE_BLOCK_QUERY_ONLY | 1 | PU EXEC_FUNS |
| INTRFACE.MAKE_FIELD_ENTRABLE | 2 | SHPMTS_TRNFR_LETRS.WHEN-NEW-RECORD-INSTANCE, SHPMTS_TRNFR_MFSTS.WHEN-NEW-RECORD-INSTANCE |
| KEY_CONTROL.FOUND_KEY | 1 | TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED |
| L_CNTT.CNTNR_TYPE_CD | 3 | PU CGFK$CHK_SHPMTS_TRNFR_ITEMS_ST, PU CGFK$QRY_SHPMTS_TRNFR_ITEMS_CN, PU CGFK$QRY_SHPMTS_TRNFR_ITEMS_ST |
| L_SHAG.SHPG_AGNT_NBR | 3 | PU CGFK$CHK_SHPMTS_TRNFR_ITEMS_ST, PU CGFK$QRY_SHPMTS_TRNFR_ITEMS_CN, PU CGFK$QRY_SHPMTS_TRNFR_ITEMS_ST |
| L_VC.CNTNR_SEQ | 2 | PU CGFK$CHK_SHPMTS_TRNFR_ITEMS_ST, PU CGFK$QRY_SHPMTS_TRNFR_ITEMS_ST |
| L_VC.MFST_DT | 2 | PU CGFK$CHK_SHPMTS_TRNFR_ITEMS_ST, PU CGFK$QRY_SHPMTS_TRNFR_ITEMS_ST |
| L_VC.MFST_NBR | 2 | PU CGFK$CHK_SHPMTS_TRNFR_ITEMS_ST, PU CGFK$QRY_SHPMTS_TRNFR_ITEMS_ST |
| L_VC.MFST_TYPE | 2 | PU CGFK$CHK_SHPMTS_TRNFR_ITEMS_ST, PU CGFK$QRY_SHPMTS_TRNFR_ITEMS_ST |
| L_VC.PORT_CD | 2 | PU CGFK$CHK_SHPMTS_TRNFR_ITEMS_ST, PU CGFK$QRY_SHPMTS_TRNFR_ITEMS_ST |
| L_VCNTS.CNTNR_SEQ | 1 | PU CGFK$QRY_SHPMTS_TRNFR_ITEMS_CN |
| L_VCNTS.MFST_DT | 1 | PU CGFK$QRY_SHPMTS_TRNFR_ITEMS_CN |
| L_VCNTS.MFST_NBR | 1 | PU CGFK$QRY_SHPMTS_TRNFR_ITEMS_CN |
| L_VCNTS.MFST_TYPE | 1 | PU CGFK$QRY_SHPMTS_TRNFR_ITEMS_CN |
| L_VCNTS.PORT_CD | 1 | PU CGFK$QRY_SHPMTS_TRNFR_ITEMS_CN |
| L_VCNTS.SHPG_AGNT_NBR | 1 | PU CGFK$QRY_SHPMTS_TRNFR_ITEMS_CN |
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
| REVENUE.GET_FISCAL_YEAR_START | 1 | SHPMTS_TRNFR_LETRS.PRE-INSERT |
| SEA_SHPMT.DISABLE_MAFAME | 3 | SHPMTS_TRNFR_ITEMS.POST-DELETE, SHPMTS_TRNFR_ITEMS.POST-INSERT, SHPMTS_TRNFR_LETRS.POST-UPDATE |
| SEA_SHPMT.ENABLE_MAFAME | 2 | PU CHNG_BL_STATUS, SHPMTS_TRNFR_LETRS.PRE-UPDATE |
| SEA_SHPMT.SET_AME_TRNSFER_DATA | 1 | PU CHNG_BL_STATUS |
| STR.DISPALERT | 25 | DUMMY.VAR_CNTNR_MRK.KEY-LISTVAL, DUMMY.VAR_CNTNR_MRK.KEY-NEXT-ITEM, DUMMY.VAR_CNTNR_MRK.WHEN-VALIDATE-ITEM, PU ATTACH_BLS_AND_CNTNRS, PU CALL_BL_ITEMS_LOV, PU CALL_MFST_BLS_LOV, PU CALL_REP, PU CALL_TRNFR_ITEMS_LOV … (+17) |
| STR.DISPARBMSG | 17 | DUMMY.VAR_CNTNR_MRK.KEY-LISTVAL, DUMMY.VAR_CNTNR_MRK.KEY-NEXT-ITEM, PU CHK_VALID_BL, PU DISP_BL_DATA, PU DISP_BL_ITEM_DATA, PU DISP_BL_STATUS, PU DISP_MFST_DATA, PU EXEC_FUNS … (+9) |
| TI.VYG_MFST_DT | 2 | PU CHK_BL_ATTCHD_VYG, PU GET_CNTNR_ATTACHED_VYG_MSG |
| TMPLT.DISABLE_FUN | 1 | PU ADJ_FUNS |
| TMPLT.ENABLE_FUN | 1 | PU ADJ_FUNS |
| TMPLT.ENB_DIS_FUN_BUT | 2 | PU ADJ_FUNS, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED |
| TMPLT.FUN_ITEMS | 1 | PU EXECUTE_FUNCTION |
| TMPLT.KEYB_UP_DOWN | 3 | FORM.KEY-F9, TOOLBAR.KEY-DOWN, TOOLBAR.KEY-UP |
| TMPLT.KEY_DELETE_RECORD | 2 | SHPMTS_TRNFR_LETRS.KEY-DELREC, SHPMTS_TRNFR_MFSTS.KEY-DELREC |
| TMPLT.POPULATE_FUNCTIONS | 2 | FORM.KEY-F9, TOOLBAR.FUN_BUT.WHEN-MOUSE-UP |
| VB.BL_SEQ | 2 | PU CGFK$CHK_SHPMTS_TRNFR_ITEMS_ST, PU CGFK$QRY_SHPMTS_TRNFR_ITEMS_ST |
| VB.MFST_DT | 2 | PU CGFK$CHK_SHPMTS_TRNFR_ITEMS_ST, PU CGFK$QRY_SHPMTS_TRNFR_ITEMS_ST |
| VB.MFST_NBR | 2 | PU CGFK$CHK_SHPMTS_TRNFR_ITEMS_ST, PU CGFK$QRY_SHPMTS_TRNFR_ITEMS_ST |
| VB.MFST_TYPE | 2 | PU CGFK$CHK_SHPMTS_TRNFR_ITEMS_ST, PU CGFK$QRY_SHPMTS_TRNFR_ITEMS_ST |
| VB.PORT_CD | 2 | PU CGFK$CHK_SHPMTS_TRNFR_ITEMS_ST, PU CGFK$QRY_SHPMTS_TRNFR_ITEMS_ST |
| VB.SHPG_AGNT_NBR | 2 | PU CGFK$CHK_SHPMTS_TRNFR_ITEMS_ST, PU CGFK$QRY_SHPMTS_TRNFR_ITEMS_ST |
| VBI.CNTNR_SEQ | 1 | PU CHK_MANY_BLS_CNTNRS |
| VC.CNTNR_TYPE_CD | 1 | PU DISP_BL_ITEM_DATA |
| VM.PORT_CD | 2 | PU CGFK$CHK_SHPMTS_TRNFR_MFSTS_TV, PU CGFK$QRY_SHPMTS_TRNFR_MFSTS_TV |


### 10.4 Called forms

| Caller | Built-in | Arguments (verbatim) | ADD_PARAMETER calls in the same unit (name, type, value) |
|---|---|---|---|
| DUMMY.VAR_CNTNR_MRK.KEY-LISTVAL | CALL_FORM | `'LOV_CNTNRS_MULTI_SEL.FMX',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID` | WINDOW_TITLE TEXT_PARAMETER = 'قائمة الحاويات المعدة لنقلها على رحلة لمانفيست باخرة معين'; WINDOW_WIDTH TEXT_PARAMETER = 7.5; ROW_COUNT TEXT_PARAMETER = 10; WINDOW_X_POS TEXT_PARAMETER = .5; WINDOW_Y_POS TEXT_PARAMETER = 1.0; P_PORT_CD TEXT_PARAMETER = :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD; P_MFST_TYPE TEXT_PARAMETER = :SHPMTS_TRNFR_MFSTS.VSSL_MFST_TYPE; P_MFST_NBR TEXT_PARAMETER = :SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR; P_MFST_DT TEXT_PARAMETER = :SHPMTS_TRNFR_MFSTS.VSSL_MFST_DT; P_ITEM_STA_CD TEXT_PARAMETER = 1; P_DLVRY_PORT_CD TEXT_PARAMETER = :SHPMTS_TRNFR_LETRS.DEST_PORT_CD |
| PU EXECUTE_FUNCTION | CALL_FORM | `V_CALLED_FORM, no_hide, no_replace, no_query_only, pl_id` | P_USER_ID TEXT_PARAMETER = :PARAMETER.P_USER_ID; P_USER_NAME TEXT_PARAMETER = :PARAMETER.P_USER_NAME; P_WS_ID TEXT_PARAMETER = :PARAMETER.P_WS_ID; P_CURR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_CURR_PORT_CD; P_PORT_TYPE TEXT_PARAMETER = :PARAMETER.P_PORT_TYPE; P_GROUP_CD TEXT_PARAMETER = :PARAMETER.P_GROUP_CD; P_USER_TYPE TEXT_PARAMETER = :PARAMETER.P_USER_TYPE; P_JOB_ID TEXT_PARAMETER = :PARAMETER.P_JOB_ID; P_CLASS_CD TEXT_PARAMETER = :PARAMETER.P_CLASS_CD; P_MODULE_ID TEXT_PARAMETER = TMPLT.FUN_ITEMS(ROW_COUNT).MID; P_MODULE_NAME TEXT_PARAMETER = V_MOD_NAME; P_BRKR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_BRKR_PORT_CD; P_SHPG_AGNT_NBR TEXT_PARAMETER = :PARAMETER.P_SHPG_AGNT_NBR; P_BRKR_NBR TEXT_PARAMETER = :PARAMETER.P_BRKR_NBR; P_LIC_TYPE TEXT_PARAMETER = :PARAMETER.P_LIC_TYPE; P_BANK_CD TEXT_PARAMETER = :PARAMETER.P_BANK_CD; P_BANK_BRNCH_CD TEXT_PARAMETER = :PARAMETER.P_BANK_BRNCH_CD; P_SYS_ID TEXT_PARAMETER = :GLOBAL.SYSTEM_OBJ; P_REP_NO TEXT_PARAMETER = V_SEQ_NO; P_REPORT_NO TEXT_PARAMETER = :GLOBAL.SYSTEM_OBJ \|\|'-'\|\|V_SEQ_NO; DESTYPE TEXT_PARAMETER = 'PRINTER'; PARAMFORM TEXT_PARAMETER = 'NO'; ORACLE_SHUTDOWN TEXT_PARAMETER = 'YES'; MAXIMIZE TEXT_PARAMETER = 'YES' |
| PU EXECUTE_FUNCTION | CALL_FORM | `V_CALLED_FORM, no_hide, no_replace, no_query_only, pl_id` | P_USER_ID TEXT_PARAMETER = :PARAMETER.P_USER_ID; P_USER_NAME TEXT_PARAMETER = :PARAMETER.P_USER_NAME; P_WS_ID TEXT_PARAMETER = :PARAMETER.P_WS_ID; P_CURR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_CURR_PORT_CD; P_PORT_TYPE TEXT_PARAMETER = :PARAMETER.P_PORT_TYPE; P_GROUP_CD TEXT_PARAMETER = :PARAMETER.P_GROUP_CD; P_USER_TYPE TEXT_PARAMETER = :PARAMETER.P_USER_TYPE; P_JOB_ID TEXT_PARAMETER = :PARAMETER.P_JOB_ID; P_CLASS_CD TEXT_PARAMETER = :PARAMETER.P_CLASS_CD; P_MODULE_ID TEXT_PARAMETER = TMPLT.FUN_ITEMS(ROW_COUNT).MID; P_MODULE_NAME TEXT_PARAMETER = V_MOD_NAME; P_BRKR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_BRKR_PORT_CD; P_SHPG_AGNT_NBR TEXT_PARAMETER = :PARAMETER.P_SHPG_AGNT_NBR; P_BRKR_NBR TEXT_PARAMETER = :PARAMETER.P_BRKR_NBR; P_LIC_TYPE TEXT_PARAMETER = :PARAMETER.P_LIC_TYPE; P_BANK_CD TEXT_PARAMETER = :PARAMETER.P_BANK_CD; P_BANK_BRNCH_CD TEXT_PARAMETER = :PARAMETER.P_BANK_BRNCH_CD; P_SYS_ID TEXT_PARAMETER = :GLOBAL.SYSTEM_OBJ; P_REP_NO TEXT_PARAMETER = V_SEQ_NO; P_REPORT_NO TEXT_PARAMETER = :GLOBAL.SYSTEM_OBJ \|\|'-'\|\|V_SEQ_NO; DESTYPE TEXT_PARAMETER = 'PRINTER'; PARAMFORM TEXT_PARAMETER = 'NO'; ORACLE_SHUTDOWN TEXT_PARAMETER = 'YES'; MAXIMIZE TEXT_PARAMETER = 'YES' |
| PU DSP_CNTNRS | CALL_FORM | `'LOV_TRNFR_CNTNRS.FMX',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID` | WINDOW_TITLE TEXT_PARAMETER = 'قائمة الحاويات'; WINDOW_WIDTH TEXT_PARAMETER = 7.5; WINDOW_X_POS TEXT_PARAMETER = 0.4; WINDOW_Y_POS TEXT_PARAMETER = 1; ROW_COUNT TEXT_PARAMETER = 12; P_SRCE_PORT_CD TEXT_PARAMETER = :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD; P_VYG_NBR TEXT_PARAMETER = :SHPMTS_TRNFR_LETRS.VYG_NBR; P_VYG_DT TEXT_PARAMETER = :SHPMTS_TRNFR_LETRS.VYG_DT; P_VYG_MFST_NBR TEXT_PARAMETER = :SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR; P_VYG_MFST_DT TEXT_PARAMETER = :SHPMTS_TRNFR_ITEMS.VYG_MFST_DT |
| PU DSP_CHASIH | CALL_FORM | `'LOV_TRNFR_VEHICLS.FMX',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID` | WINDOW_TITLE TEXT_PARAMETER = 'قائمة السيارات'; WINDOW_WIDTH TEXT_PARAMETER = 7.5; WINDOW_X_POS TEXT_PARAMETER = 0.4; WINDOW_Y_POS TEXT_PARAMETER = 1; ROW_COUNT TEXT_PARAMETER = 12; P_SRCE_PORT_CD TEXT_PARAMETER = :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD; P_VYG_NBR TEXT_PARAMETER = :SHPMTS_TRNFR_LETRS.VYG_NBR; P_VYG_DT TEXT_PARAMETER = :SHPMTS_TRNFR_LETRS.VYG_DT; P_VYG_MFST_NBR TEXT_PARAMETER = :SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR; P_VYG_MFST_DT TEXT_PARAMETER = :SHPMTS_TRNFR_ITEMS.VYG_MFST_DT |
| PU DSP_BLS | CALL_FORM | `'LOV_TRNFR_BLS.FMX',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID` | WINDOW_TITLE TEXT_PARAMETER = 'قائمة البوالص'; WINDOW_WIDTH TEXT_PARAMETER = 7.5; WINDOW_X_POS TEXT_PARAMETER = 0.4; WINDOW_Y_POS TEXT_PARAMETER = 1; ROW_COUNT TEXT_PARAMETER = 12; P_SRCE_PORT_CD TEXT_PARAMETER = :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD; P_VYG_NBR TEXT_PARAMETER = :SHPMTS_TRNFR_LETRS.VYG_NBR; P_VYG_DT TEXT_PARAMETER = :SHPMTS_TRNFR_LETRS.VYG_DT; P_SHRTG_BLS TEXT_PARAMETER = V_SHRTG_BLS; P_VYG_MFST_NBR TEXT_PARAMETER = :SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR; P_VYG_MFST_DT TEXT_PARAMETER = :SHPMTS_TRNFR_ITEMS.VYG_MFST_DT |
| PU DISP_SD_PORTS_LOV | CALL_FORM | `'PORTS_LOV.fmx', no_hide, no_replace, no_query_only, pl_id` | WINDOW_TITLE TEXT_PARAMETER = 'قائمة الجمارك السعودية'; WINDOW_WIDTH TEXT_PARAMETER = 5; WINDOW_X_POS TEXT_PARAMETER = .5; WINDOW_Y_POS TEXT_PARAMETER = .5; P_STATUS TEXT_PARAMETER = 1 |
| PU CALL_VSSL_MFSTS_LOV | CALL_FORM | `'LOV_VSSL_MFSTS.fmx ', no_hide, no_replace, no_query_only, pl_id` | WINDOW_TITLE  TEXT_PARAMETER = 'قائمة المنافيستات'; WINDOW_WIDTH  TEXT_PARAMETER = 7.5; ROW_COUNT TEXT_PARAMETER = 12; WINDOW_X_POS TEXT_PARAMETER = .5; WINDOW_Y_POS TEXT_PARAMETER = 1.0; P_MFST_NBR TEXT_PARAMETER = :SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR; P_MFST_TYPE TEXT_PARAMETER = 1; P_PORT_CD TEXT_PARAMETER = :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD |
| PU CALL_TRNFR_VYGS_LOV | CALL_FORM | `'LOV_SEA_TRNFR_VYGS.fmx ', no_hide, no_replace, no_query_only, pl_id` | WINDOW_TITLE  TEXT_PARAMETER = 'قائمة رحلات نقل البضائع بين الجمارك البحرية و الميناء الجاف'; WINDOW_WIDTH  TEXT_PARAMETER = 7.5; ROW_COUNT TEXT_PARAMETER = 6; WINDOW_X_POS TEXT_PARAMETER = .5; WINDOW_Y_POS TEXT_PARAMETER = 1.0; P_VYG_NBR TEXT_PARAMETER = :SHPMTS_TRNFR_LETRS.VYG_NBR; P_SRC_PORT TEXT_PARAMETER = :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD |
| PU CALL_TRNFR_MFSTS_LOV | CALL_FORM | `'LOV_SEA_TRNFR_MFSTS.fmx ', no_hide, no_replace, no_query_only, pl_id` | WINDOW_TITLE  TEXT_PARAMETER = 'قائمة مانفيستات نقل البضائع بين الجمارك البحرية و الميناء الجاف'; WINDOW_WIDTH  TEXT_PARAMETER = 7.5; ROW_COUNT TEXT_PARAMETER = 10; WINDOW_X_POS TEXT_PARAMETER = .5; WINDOW_Y_POS TEXT_PARAMETER = 1.0; P_VYG_NBR TEXT_PARAMETER = :SHPMTS_TRNFR_LETRS.VYG_NBR; P_VYG_DT TEXT_PARAMETER = :SHPMTS_TRNFR_LETRS.VYG_DT; P_SRCE_PORT_CD TEXT_PARAMETER = :SHPMTS_TRNFR_LETRS.SRCE_PORT_CD; P_VYG_MFST_NBR TEXT_PARAMETER = :SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR |
| PU CALL_TRNFR_ITEMS_LOV | CALL_FORM | `'LOV_BL_TRNFR_ITEMS.fmx ', no_hide, no_replace, no_query_only, pl_id` | WINDOW_TITLE  TEXT_PARAMETER = 'قائمة أصناف ارساليات رحلات نقل البضائع بين الجمارك البحرية و الميناء الجاف لمانفيست النقل المعروض'; WINDOW_WIDTH  TEXT_PARAMETER = 7.5; ROW_COUNT TEXT_PARAMETER = 12; WINDOW_X_POS TEXT_PARAMETER = .5; WINDOW_Y_POS TEXT_PARAMETER = 1.0; P_VYG_MFST_NBR TEXT_PARAMETER = :SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR; P_VYG_MFST_DT TEXT_PARAMETER = :SHPMTS_TRNFR_MFSTS.VYG_MFST_DT; P_SRCE_PORT_CD TEXT_PARAMETER = :SHPMTS_TRNFR_MFSTS.SRCE_PORT_CD |
| PU CALL_MFST_BLS_LOV | CALL_FORM | `'LOV_VSSL_BLS.fmx ', no_hide, no_replace, no_query_only, pl_id` | WINDOW_TITLE  TEXT_PARAMETER = 'قائمة البوالــص'; WINDOW_WIDTH  TEXT_PARAMETER = 7.5; P_PORT_CD TEXT_PARAMETER = :SHPMTS_TRNFR_MFSTS.SRCE_PORT_CD; P_MFST_TYPE TEXT_PARAMETER = 1; P_MFST_NBR TEXT_PARAMETER = :SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR; P_MFST_DT TEXT_PARAMETER = :SHPMTS_TRNFR_MFSTS.VSSL_MFST_DT; P_DLVRY_PORT_CD TEXT_PARAMETER = :SHPMTS_TRNFR_LETRS.DEST_PORT_CD |
| PU CALL_BL_ITEMS_LOV | CALL_FORM | `'LOV_VSSL_BL_ITEMS.fmx ', no_hide, no_replace, no_query_only, pl_id` | WINDOW_TITLE  TEXT_PARAMETER = 'قائمة أصناف البوليــصــة المعروضة '; WINDOW_WIDTH  TEXT_PARAMETER = 7.5; WINDOW_X_POS TEXT_PARAMETER = 0.4; WINDOW_Y_POS TEXT_PARAMETER = 1; ROW_COUNT TEXT_PARAMETER = 12; P_PORT_CD TEXT_PARAMETER = :SHPMTS_TRNFR_MFSTS.SRCE_PORT_CD; P_MFST_TYPE TEXT_PARAMETER = 1; P_MFST_NBR TEXT_PARAMETER = :SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR; P_MFST_DT TEXT_PARAMETER = :SHPMTS_TRNFR_MFSTS.VSSL_MFST_DT; P_BL_SEQ TEXT_PARAMETER = :SHPMTS_TRNFR_ITEMS.BL_SEQ |

### 10.5 Database tables / views referenced in SQL (31)

Extracted from active (non-comment) code. Record-group queries are listed in section 7.

| Object | DML used | Referenced in |
|---|---|---|
| BL_OWNERS | SELECT | PU CGFK$CHK_SHPMTS_TRNFR_ITEMS_ST, PU CGFK$QRY_SHPMTS_TRNFR_ITEMS_ST, PU DISP_BL_DATA |
| CNTNR_TYPES | SELECT | PU CGFK$CHK_SHPMTS_TRNFR_ITEMS_ST, PU CGFK$QRY_SHPMTS_TRNFR_ITEMS_CN, PU CGFK$QRY_SHPMTS_TRNFR_ITEMS_ST, PU DISP_BL_ITEM_DATA |
| DELAY_SEA_DLVY_ORDERS | SELECT | PU CGRI$CHK_SHPMTS_TRNFR_MFSTS |
| DUAL | SELECT | PU ADJ_FUNS, PU EXEC_FUNS, SHPMTS_TRNFR_ITEMS.PRCSD_ITEM_SEQ.WHEN-VALIDATE-ITEM |
| SC_PORT_SETTING | SELECT | PU EXECUTE_FUNCTION, SHPMTS_TRNFR_LETRS.PRE-INSERT |
| SC_SYSTEM_OBJECTS | SELECT | PU EXECUTE_FUNCTION |
| SD_PORTS | SELECT | PU CGFK$CHK_SHPMTS_TRNFR_LETRS2, PU CGFK$CHK_SHPMTS_TRNFR_LETRS_TV, PU CGFK$CHK_SHPMTS_TRNFR_MFSTS3, PU CGFK$CHK_SHPMTS_TRNFR_MFSTS_TV, PU CGFK$QRY_SHPMTS_TRNFR_LETRS2, PU CGFK$QRY_SHPMTS_TRNFR_LETRS_TV, PU CGFK$QRY_SHPMTS_TRNFR_MFSTS_TV, PU DISP_DEST_PORT_NM … (+2) |
| SEA_DLVY_ORDERS | SELECT | PU CGRI$CHK_SHPMTS_TRNFR_MFSTS, PU CHK_VYG_HAS_BL_DCLTN_ATCH |
| SEA_GOODS_TYPES | SELECT | PU DSP_TOTALS |
| SHIPS | SELECT | PU CGFK$CHK_SHPMTS_TRNFR_MFSTS_TV, PU CGFK$QRY_SHPMTS_TRNFR_MFSTS_TV, PU DISP_MFST_DATA |
| SHPG_AGNTS | SELECT | PU CGFK$CHK_SHPMTS_TRNFR_ITEMS_ST, PU CGFK$CHK_SHPMTS_TRNFR_MFSTS_TV, PU CGFK$QRY_SHPMTS_TRNFR_ITEMS_CN, PU CGFK$QRY_SHPMTS_TRNFR_ITEMS_ST, PU CGFK$QRY_SHPMTS_TRNFR_MFSTS_TV, PU DISP_BL_DATA, PU DISP_MFST_DATA |
| SHPMTS_TRNFR_ITEMS | DELETE, INSERT, SELECT | PU ADJ_FUNS, PU ATTACH_SPECIFIC_BILL, PU ATTCH_BL_ITEMS, PU CGRI$CHK_SHPMTS_TRNFR_MFSTS, PU CHK_BL_ATTCHD_VYG, PU CHK_MANY_BLS_CNTNRS, PU CHK_VYG_MFST_DTLS_EXIST, PU DETACH_BL_ITEMS … (+7) |
| SHPMTS_TRNFR_LETRS | SELECT, UPDATE | PU ADJ_FUNS, PU CGFK$CHK_SHPMTS_TRNFR_ITEMS3, PU CGFK$CHK_SHPMTS_TRNFR_MFSTS2, PU CGFK$CHK_TRNFR_MTHDS_TM_STL_FK, PU CHNG_VYG_STA, SHPMTS_TRNFR_LETRS.PRE-INSERT, SHPMTS_TRNFR_LETRS.VYG_NBR.WHEN-VALIDATE-ITEM |
| SHPMTS_TRNFR_MFSTS | SELECT | PU ADJ_FUNS, PU CGFK$CHK_SHPMTS_TRNFR_ITEMS2, PU CHK_BL_ATTCHD_VYG, PU CHK_VYG_DTLS_EXIST, PU CHK_VYG_HAS_BL_DCLTN_ATCH, PU DSP_TOTALS, PU EXEC_FUNS, PU GET_CNTNR_ATTACHED_VYG_MSG … (+2) |
| TI.BL_SEQ | SELECT | PU DSP_TOTALS |
| TI.MFST_TYPE | SELECT | PU DSP_TOTALS |
| TI.VSSL_MFST_DT | SELECT | PU DSP_TOTALS |
| TI.VSSL_MFST_NBR | SELECT | PU DSP_TOTALS |
| TRNFR_MTHDS | SELECT | TRNFR_MTHDS.PRE-INSERT |
| VBI.BL_SEQ | SELECT | PU DSP_TOTALS |
| VBI.CNTNR_SEQ | SELECT | PU DSP_TOTALS |
| VBI.ITEM_SEQ | SELECT | PU DSP_TOTALS |
| VBI.MFST_DT | SELECT | PU DSP_TOTALS |
| VBI.MFST_NBR | SELECT | PU DSP_TOTALS |
| VBI.MFST_TYPE | SELECT | PU DSP_TOTALS |
| VSSL_BLS | SELECT, UPDATE | DUMMY.VAR_CNTNR_MRK.KEY-NEXT-ITEM, PU ADJ_FUNS, PU ATTACH_BLS_AND_CNTNRS, PU CGFK$CHK_SHPMTS_TRNFR_ITEMS_ST, PU CGFK$QRY_SHPMTS_TRNFR_ITEMS_CN, PU CGFK$QRY_SHPMTS_TRNFR_ITEMS_ST, PU CHANGE_SPECIFIC_BL_STATUS, PU CHK_MANY_BLS_CNTNRS … (+5) |
| VSSL_BL_ITEMS | SELECT, UPDATE | DUMMY.VAR_CNTNR_MRK.KEY-NEXT-ITEM, PU ATTACH_BLS_AND_CNTNRS, PU ATTACH_SPECIFIC_BILL, PU ATTCH_BL_ITEMS, PU CGFK$CHK_SHPMTS_TRNFR_ITEMS_ST, PU CGFK$QRY_SHPMTS_TRNFR_ITEMS_CN, PU CGFK$QRY_SHPMTS_TRNFR_ITEMS_ST, PU CHANGE_SPECIFIC_BL_STATUS … (+5) |
| VSSL_CNTNRS | SELECT | DUMMY.VAR_CNTNR_MRK.KEY-NEXT-ITEM, PU CGFK$CHK_SHPMTS_TRNFR_ITEMS_ST, PU CGFK$QRY_SHPMTS_TRNFR_ITEMS_CN, PU CGFK$QRY_SHPMTS_TRNFR_ITEMS_ST, PU CHK_MANY_BLS_CNTNRS, PU DISP_BL_ITEM_DATA |
| VSSL_MFSTS | SELECT | PU CGFK$CHK_SHPMTS_TRNFR_MFSTS_TV, PU CGFK$QRY_SHPMTS_TRNFR_MFSTS_TV, PU DISP_MFST_DATA, SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR.WHEN-VALIDATE-ITEM |
| VYG_MFST_DT | SELECT | PU DSP_TOTALS |
| VYG_MFST_NBR | SELECT | PU DSP_TOTALS |


## 11. Alerts

| Alert | Style | Title | Message | Buttons | Where used (by literal name) | Source |
|---|---|---|---|---|---|---|
| CG$ASK_COMMIT | Caution | MISSING SOURCE | Do you wish to commit the changes you have made? | Yes/No/Cancel | not referenced by literal name | None:None |
| USR_CONFIRM_B | MISSING SOURCE | MISSING SOURCE | MISSING SOURCE | MISSING SOURCE | not referenced by literal name | CIC_OLB.olb:USR_CONFIRM_B |
| USR_CONFIRM | MISSING SOURCE | MISSING SOURCE | MISSING SOURCE | MISSING SOURCE | PU CHK_MANY_BLS_CNTNRS | CIC_OLB.olb:USR_CONFIRM |
| USR_WARNING_C | MISSING SOURCE | MISSING SOURCE | MISSING SOURCE | MISSING SOURCE | not referenced by literal name | CIC_OLB.olb:USR_WARNING_C |
| USR_WARNING_B | MISSING SOURCE | MISSING SOURCE | MISSING SOURCE | MISSING SOURCE | not referenced by literal name | CIC_OLB.olb:USR_WARNING_B |
| CFG_WARNING_A | MISSING SOURCE | MISSING SOURCE | MISSING SOURCE | MISSING SOURCE | not referenced by literal name | CIC_OLB.olb:CFG_WARNING_A |
| CFG_INFORMATION | MISSING SOURCE | MISSING SOURCE | MISSING SOURCE | MISSING SOURCE | FORM.ON-MESSAGE | CIC_OLB.olb:CFG_INFORMATION |
| CFG_ERROR | MISSING SOURCE | MISSING SOURCE | MISSING SOURCE | MISSING SOURCE | FORM.ON-ERROR, DUMMY.VAR_CNTNR_MRK.WHEN-VALIDATE-ITEM | CIC_OLB.olb:CFG_ERROR |
| CFG_SYSTEM_ERROR | MISSING SOURCE | MISSING SOURCE | MISSING SOURCE | MISSING SOURCE | not referenced by literal name | CIC_OLB.olb:CFG_SYSTEM_ERROR |
| CFG_ASK_COMMIT | MISSING SOURCE | MISSING SOURCE | MISSING SOURCE | MISSING SOURCE | not referenced by literal name | CIC_OLB.olb:CFG_ASK_COMMIT |


## 12. Parameters & Globals

| Parameter | Data type | Default | Subclassed from | Where used |
|---|---|---|---|---|
| P_SHPG_AGNT_NBR | default (CHAR) / OLB | default/OLB | P_SHPG_AGNT_NBR | FORM.WHEN-NEW-FORM-INSTANCE, PU ADJ_FUNS, PU EXECUTE_FUNCTION, PU PRINT_REPORT |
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
| P_USER_TYPE | default (CHAR) / OLB | default/OLB | P_USER_TYPE | FORM.WHEN-NEW-FORM-INSTANCE, PU ADJ_FUNS, PU CHK_USR_STAT, PU EDI_MSG_LOV, PU EXECUTE_FUNCTION, PU FOR_EDI_MSG, PU PRINT_REPORT |
| P_PORT_TYPE | default (CHAR) / OLB | default/OLB | P_PORT_TYPE | PU ATTACH_SPECIFIC_BILL, PU ATTCH_BL_ITEMS, PU EXECUTE_FUNCTION, PU GET_NEXT_TI_SEQ, PU PRINT_REPORT, SHPMTS_TRNFR_ITEMS.PRE-INSERT, SHPMTS_TRNFR_MFSTS.PRE-DELETE, SHPMTS_TRNFR_MFSTS.PRE-INSERT |
| P_CURR_PORT_CD | default (CHAR) / OLB | default/OLB | P_CURR_PORT_CD | FORM.WHEN-NEW-FORM-INSTANCE, PU ADJ_FUNS, PU ATTACH_SPECIFIC_BILL, PU ATTCH_BL_ITEMS, PU CHANGE_SPECIFIC_BL_STATUS, PU CHECK_EDI_MSG_LOV, PU CHECK_EDI_MSG_TIMER, PU CHECK_TIMEOUT, PU CHK_VALID_BL, PU CHNG_BL_STATUS … (+8) |
| P_MODULE_ID | default (CHAR) / OLB | default/OLB | P_MODULE_ID | FORM.WHEN-NEW-FORM-INSTANCE |
| P_MODULE_NAME | default (CHAR) / OLB | default/OLB | P_MODULE_NAME | FORM.KEY-DUPREC, FORM.KEY-EDIT, FORM.KEY-F5, FORM.WHEN-NEW-FORM-INSTANCE, FORM.WHEN-WINDOW-ACTIVATED, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED, TOOLBAR.RE_ENTER_QUERY.WHEN-BUTTON-PRESSED, TOOLBAR.SAVE.WHEN-BUTTON-PRESSED |
| P_APPLICATION_NAME | default (CHAR) / OLB | default/OLB | P_APPLICATION_NAME | – |
| P_USER_ID | default (CHAR) / OLB | default/OLB | P_USER_ID | FORM.WHEN-NEW-FORM-INSTANCE, PU EDI_MSG_LOV, PU EXECUTE_FUNCTION, PU FOR_EDI_MSG, PU PRINT_REPORT |
| P_WS_ID | default (CHAR) / OLB | default/OLB | P_WS_ID | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| P_USER_NAME | default (CHAR) / OLB | default/OLB | P_USER_NAME | FORM.KEY-DUPREC, FORM.KEY-EDIT, FORM.KEY-F5, FORM.WHEN-WINDOW-ACTIVATED, PU EDI_MSG_LOV, PU EXECUTE_FUNCTION, PU PRINT_REPORT, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED, TOOLBAR.RE_ENTER_QUERY.WHEN-BUTTON-PRESSED, TOOLBAR.SAVE.WHEN-BUTTON-PRESSED |
| CG$STARTUP_MODE | default (CHAR) / OLB | NORMAL | – | – |
| P_VYG_OPRTN | default (CHAR) / OLB | 2 | – | SHPMTS_TRNFR_LETRS.WHEN-NEW-RECORD-INSTANCE |

### 12.1 :GLOBAL variables (23)

| Global | Read in | Written in |
|---|---|---|
| BL_SEQ | PU CALL_MFST_BLS_LOV, PU DETACH_BL_ITEMS | PU CALL_MFST_BLS_LOV, SHPMTS_TRNFR_ITEMS.PRE-DELETE, SHPMTS_TRNFR_ITEMS.PRE-INSERT, SHPMTS_TRNFR_ITEMS.WHEN-NEW-RECORD-INSTANCE |
| CG$HP_HFILE | DUMMY.KEY-HELP, FORM.KEY-HELP, SHPMTS_TRNFR_ITEMS.KEY-HELP, SHPMTS_TRNFR_ITEMS_CNTNR.KEY-HELP, SHPMTS_TRNFR_LETRS.KEY-HELP, SHPMTS_TRNFR_MFSTS.KEY-HELP … (+1) | DUMMY.KEY-HELP, FORM.KEY-HELP, SHPMTS_TRNFR_ITEMS.KEY-HELP, SHPMTS_TRNFR_ITEMS_CNTNR.KEY-HELP, SHPMTS_TRNFR_LETRS.KEY-HELP, SHPMTS_TRNFR_MFSTS.KEY-HELP … (+1) |
| CG$HP_HPATH | DUMMY.KEY-HELP, FORM.KEY-HELP, SHPMTS_TRNFR_ITEMS.KEY-HELP, SHPMTS_TRNFR_ITEMS_CNTNR.KEY-HELP, SHPMTS_TRNFR_LETRS.KEY-HELP, SHPMTS_TRNFR_MFSTS.KEY-HELP … (+1) | FORM.PRE-FORM |
| CG$QUERY_MODE | FORM.KEY-MENU, FORM.ON-POPULATE-DETAILS, FORM.WHEN-NEW-BLOCK-INSTANCE, PU CG$WHEN_NEW_FORM_INSTANCE | PU CG$WHEN_NEW_FORM_INSTANCE |
| CURSOR_BLOCK | PU ADJ_FUNS, PU DSP_BLS, PU DSP_CHASIH, PU DSP_CNTNRS | FORM.POST-FORM (ERASE), FORM.WHEN-NEW-FORM-INSTANCE, SHPMTS_TRNFR_ITEMS.WHEN-NEW-BLOCK-INSTANCE, SHPMTS_TRNFR_LETRS.WHEN-NEW-BLOCK-INSTANCE, SHPMTS_TRNFR_LETRS.WHEN-NEW-RECORD-INSTANCE, SHPMTS_TRNFR_MFSTS.WHEN-NEW-BLOCK-INSTANCE … (+1) |
| EXEC_QRY_NOW | SHPMTS_TRNFR_ITEMS.BL_SEQ.WHEN-NEW-ITEM-INSTANCE, SHPMTS_TRNFR_ITEMS.PRE-QUERY, SHPMTS_TRNFR_LETRS.PRE-QUERY, SHPMTS_TRNFR_LETRS.VYG_DT.WHEN-NEW-ITEM-INSTANCE, SHPMTS_TRNFR_MFSTS.PRE-QUERY, SHPMTS_TRNFR_MFSTS.VYG_MFST_DT.WHEN-NEW-ITEM-INSTANCE | FORM.WHEN-NEW-FORM-INSTANCE, SHPMTS_TRNFR_ITEMS.BL_SEQ.WHEN-NEW-ITEM-INSTANCE, SHPMTS_TRNFR_ITEMS.PRCSD_ITEM_SEQ.KEY-LISTVAL, SHPMTS_TRNFR_ITEMS.PRCSD_ITEM_SEQ.WHEN-VALIDATE-ITEM, SHPMTS_TRNFR_ITEMS.TRNFR_ITEMS_LOV_BUT.WHEN-BUTTON-PRESSED, SHPMTS_TRNFR_ITEMS.WHEN-NEW-RECORD-INSTANCE … (+7) |
| EXIT | TOOLBAR.EXIT.WHEN-BUTTON-PRESSED | – |
| FETCH_COUNTER | SHPMTS_TRNFR_LETRS.VYG_DT.WHEN-NEW-ITEM-INSTANCE, SHPMTS_TRNFR_MFSTS.VYG_MFST_DT.WHEN-NEW-ITEM-INSTANCE | SHPMTS_TRNFR_LETRS.VYG_NBR.WHEN-VALIDATE-ITEM, SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR.WHEN-VALIDATE-ITEM |
| FROM_EXEC_FUNS | SHPMTS_TRNFR_LETRS.PRE-UPDATE | FORM.POST-FORM (ERASE), FORM.WHEN-NEW-FORM-INSTANCE, PU EXEC_FUNS |
| ITEM_SEQ | PU CALL_BL_ITEMS_LOV | PU CALL_BL_ITEMS_LOV |
| MFST_DT | SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR.KEY-LISTVAL | – |
| MFST_NBR | SHPMTS_TRNFR_MFSTS.VSSL_MFST_NBR.KEY-LISTVAL | – |
| PORT_CD | SHPMTS_TRNFR_LETRS.DEST_PORT_CD.KEY-LISTVAL, SHPMTS_TRNFR_LETRS.SRCE_PORT_CD.KEY-LISTVAL | – |
| PORT_NAME | SHPMTS_TRNFR_LETRS.DEST_PORT_CD.KEY-LISTVAL, SHPMTS_TRNFR_LETRS.SRCE_PORT_CD.KEY-LISTVAL | – |
| PRCSD_ITEM_SEQ | PU CALL_TRNFR_ITEMS_LOV, SHPMTS_TRNFR_ITEMS.PRCSD_ITEM_SEQ.KEY-LISTVAL, SHPMTS_TRNFR_ITEMS.PRE-QUERY, SHPMTS_TRNFR_ITEMS.TRNFR_ITEMS_LOV_BUT.WHEN-BUTTON-PRESSED | FORM.WHEN-NEW-FORM-INSTANCE, SHPMTS_TRNFR_ITEMS.BL_SEQ.WHEN-NEW-ITEM-INSTANCE, SHPMTS_TRNFR_ITEMS.PRCSD_ITEM_SEQ.WHEN-VALIDATE-ITEM, SHPMTS_TRNFR_ITEMS.WHEN-NEW-RECORD-INSTANCE |
| SELECTED_BLS | DUMMY.VAR_CNTNR_MRK.KEY-LISTVAL, PU ATTACH_BLS_AND_CNTNRS | – |
| SELECTED_CNTNRS | DUMMY.VAR_CNTNR_MRK.KEY-LISTVAL, PU ATTACH_BLS_AND_CNTNRS | – |
| SRCE_PORT_CD | SHPMTS_TRNFR_LETRS.PRE-QUERY | SHPMTS_TRNFR_LETRS.VYG_NBR.WHEN-VALIDATE-ITEM, SHPMTS_TRNFR_LETRS.WHEN-NEW-RECORD-INSTANCE, SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR.WHEN-VALIDATE-ITEM |
| SYSTEM_OBJ | PU EXECUTE_FUNCTION | PU EXECUTE_FUNCTION (DEFAULT_VALUE) |
| VYG_DT | SHPMTS_TRNFR_LETRS.PRE-QUERY, SHPMTS_TRNFR_LETRS.VYG_NBR.KEY-LISTVAL | FORM.WHEN-NEW-FORM-INSTANCE, SHPMTS_TRNFR_LETRS.VYG_NBR.WHEN-VALIDATE-ITEM, SHPMTS_TRNFR_LETRS.WHEN-NEW-RECORD-INSTANCE |
| VYG_MFST_DT | SHPMTS_TRNFR_MFSTS.PRE-QUERY, SHPMTS_TRNFR_MFSTS.VYG_MFST_LOV_BUT.WHEN-BUTTON-PRESSED, SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR.KEY-LISTVAL | FORM.WHEN-NEW-FORM-INSTANCE, SHPMTS_TRNFR_MFSTS.POST-QUERY, SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR.WHEN-VALIDATE-ITEM, SHPMTS_TRNFR_MFSTS.WHEN-NEW-RECORD-INSTANCE |
| VYG_MFST_NBR | SHPMTS_TRNFR_MFSTS.PRE-QUERY, SHPMTS_TRNFR_MFSTS.VYG_MFST_LOV_BUT.WHEN-BUTTON-PRESSED, SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR.KEY-LISTVAL | FORM.WHEN-NEW-FORM-INSTANCE, SHPMTS_TRNFR_MFSTS.POST-QUERY, SHPMTS_TRNFR_MFSTS.VYG_MFST_NBR.WHEN-VALIDATE-ITEM, SHPMTS_TRNFR_MFSTS.WHEN-NEW-RECORD-INSTANCE |
| VYG_NBR | SHPMTS_TRNFR_LETRS.PRE-QUERY, SHPMTS_TRNFR_LETRS.VYG_NBR.KEY-LISTVAL | FORM.WHEN-NEW-FORM-INSTANCE, SHPMTS_TRNFR_LETRS.VYG_NBR.WHEN-VALIDATE-ITEM, SHPMTS_TRNFR_LETRS.WHEN-NEW-RECORD-INSTANCE |

### 12.2 :SYSTEM variables (15)

| Variable | Used in |
|---|---|
| BLOCK_STATUS | FORM.KEY-CLRREC |
| COORDINATION_OPERATION | FORM.ON-CLEAR-DETAILS |
| CURRENT_FORM | TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED |
| CURSOR_BLOCK | DUMMY.VAR_CNTNR_MRK.KEY-LISTVAL, FORM.ON-POPULATE-DETAILS, FORM.WHEN-NEW-BLOCK-INSTANCE, PU CGBS$TOGGLE, SHPMTS_TRNFR_ITEMS.BL_CNTNRS_QTY.KEY-LISTVAL, SHPMTS_TRNFR_ITEMS.BL_ITEM_SEQ.KEY-LISTVAL … (+85) |
| CURSOR_ITEM | DUMMY.VAR_CNTNR_MRK.KEY-LISTVAL, DUMMY.VAR_CNTNR_MRK.WHEN-VALIDATE-ITEM, FORM.WHEN-NEW-BLOCK-INSTANCE, PU CGLY$CANVAS_MANAGEMENT, SHPMTS_TRNFR_ITEMS.BL_CNTNRS_QTY.KEY-LISTVAL, SHPMTS_TRNFR_ITEMS.BL_ITEM_SEQ.KEY-LISTVAL … (+99) |
| CURSOR_RECORD | DUMMY.VAR_CNTNR_MRK.KEY-LISTVAL, SHPMTS_TRNFR_ITEMS.BL_CNTNRS_QTY.KEY-LISTVAL, SHPMTS_TRNFR_ITEMS.BL_ITEM_SEQ.KEY-LISTVAL, SHPMTS_TRNFR_ITEMS.BL_NBR.KEY-LISTVAL, SHPMTS_TRNFR_ITEMS.BL_SEQ.KEY-LISTVAL, SHPMTS_TRNFR_ITEMS.BL_TOT_ITEMS.KEY-LISTVAL … (+82) |
| CURSOR_VALUE | DUMMY.VAR_CNTNR_MRK.WHEN-VALIDATE-ITEM, SHPMTS_TRNFR_ITEMS.VSSL_MFST_DT.WHEN-VALIDATE-ITEM, SHPMTS_TRNFR_ITEMS.VYG_DT.WHEN-VALIDATE-ITEM, SHPMTS_TRNFR_ITEMS.VYG_MFST_DT.WHEN-VALIDATE-ITEM, SHPMTS_TRNFR_LETRS.TRNF_LETR_DT.WHEN-VALIDATE-ITEM, SHPMTS_TRNFR_LETRS.VYG_ARVL_DT.WHEN-VALIDATE-ITEM … (+9) |
| FORM_STATUS | FORM.KEY-CLRFRM, TOOLBAR.SAVE.WHEN-BUTTON-PRESSED |
| MASTER_BLOCK | FORM.ON-CLEAR-DETAILS |
| MESSAGE_LEVEL | DUMMY.VAR_CNTNR_MRK.KEY-NEXT-ITEM, PU ATTACH_BLS_AND_CNTNRS, PU EXEC_FUNS, SHPMTS_TRNFR_ITEMS_CNTNR.KEY-DELREC |
| MODE | DUMMY.VAR_CNTNR_MRK.KEY-LISTVAL, FORM.KEY-CQUERY, SHPMTS_TRNFR_ITEMS.BL_CNTNRS_QTY.KEY-LISTVAL, SHPMTS_TRNFR_ITEMS.BL_ITEM_SEQ.KEY-LISTVAL, SHPMTS_TRNFR_ITEMS.BL_NBR.KEY-LISTVAL, SHPMTS_TRNFR_ITEMS.BL_SEQ.KEY-LISTVAL … (+84) |
| TAB_NEW_PAGE | FORM.WHEN-TAB-PAGE-CHANGED |
| TRIGGER_BLOCK | FORM.KEY-CLRREC, FORM.KEY-CQUERY, FORM.ON-CLEAR-DETAILS |
| TRIGGER_ITEM | DUMMY.VAR_CNTNR_MRK.WHEN-VALIDATE-ITEM, SHPMTS_TRNFR_ITEMS.VSSL_MFST_DT.WHEN-VALIDATE-ITEM, SHPMTS_TRNFR_ITEMS.VYG_DT.WHEN-VALIDATE-ITEM, SHPMTS_TRNFR_ITEMS.VYG_MFST_DT.WHEN-VALIDATE-ITEM, SHPMTS_TRNFR_LETRS.TRNF_LETR_DT.WHEN-VALIDATE-ITEM, SHPMTS_TRNFR_LETRS.VYG_ARVL_DT.WHEN-VALIDATE-ITEM … (+9) |
| TRIGGER_RECORD | SHPMTS_TRNFR_ITEMS.POST-QUERY, SHPMTS_TRNFR_ITEMS_CNTNR.POST-QUERY, SHPMTS_TRNFR_LETRS.POST-QUERY, SHPMTS_TRNFR_MFSTS.POST-QUERY |


## 13. Menu & Security

### 13.1 Menu and functions

| Property | Value |
|---|---|
| Menu module | `CIC_MENU`; the menu entry passes `P_VYG_OPRTN` (1 = prepare the voyage in the sea port, otherwise maintenance in the destination; Forms default 2) - new application item of 203530 |
| Callers | none of the converted forms calls SPSS2210 (SPSS8200 is its report) |
| Functions (TMPLT / EXEC_FUNS) - converted in phase 2 (drawer of page 2210) | `TRNFR2AGNT`, `TRNFR2REVIEW`, `ACCEPT_VYG`, `REJECT_VYG`, `BACK4CRRCT`, `TRNFR2DEST` (SET_DEST_PORT_CD), `ADD_VYG_BLS`, `RE_OPEN_VYG_BLS`, `RE_OPEN_ADD_VYG_BLS` (status changes by VYG_STA_CD / user type, ADJ_FUNS), `DSP_BLS` / `DSP_SHRTG_BLS` / `DSP_CNTNRS` / `DSP_CHASIH` (list forms LOV_TRNFR_BLS / CNTNRS / VEHICLS, multi-select attach ATTACH_BLS_AND_CNTNRS), `PRINT_VYG` / `PRINT_VYG_MFST` (CALL_REP), `REVIW_BL` / `CD45_OPEN_JRNLS_FRM` (module calls), `OPEN_VSSL_DTLS` |
| Security | rights by status and user type in CHK_USR_STAT (converted, phase 1); function rights from the f345 Page Functions list |

## 14. Risk Assessment

| # | Risk | Location | Level | Reason | Proposed APEX approach |
|---|---|---|---|---|---|
| 1 | ON-INSERT / ON-DELETE replace the DML of SHPMTS_TRNFR_ITEMS: one Forms record = every item of a BL | SHPMTS_TRNFR_ITEMS | High | no native Form DML possible | dialog 221003 without Process form; processes ON-INSERT / ON-DELETE call the package (ATTCH_BL_ITEMS / DETACH_BL_ITEMS + CHNG_BL_STATUS) |
| 2 | Block rights change with the voyage status and the user type (CHK_USR_STAT) | PU CHK_USR_STAT | Medium | MAKE_BLOCK_FULL_OPERATION at run time | flags HEADER_UPDATE / DETAILS_CHANGE (page 2210) and INSERT / UPDATE / DELETE_ALLOWED (dialogs) from `SPSS2210.CHK_USR_STAT`; insert stays allowed in every case, as Forms |
| 3 | Blocks coordinated by CGBS$ (no relation) | FORM ON-POPULATE-DETAILS | Medium | – | grid SQL on the voyage keys; items / containers grids on the manifest selected in the manifests grid |
| 4 | DB packages outside the XML: ACTIVITY_DB, SEA_SHPMT (ENABLE / DISABLE_MAFAME, SET_AME_TRNSFER_DATA), REVENUE.GET_FISCAL_YEAR_START, HIJDATE_DB | PRE-INSERT, CHNG_BL_STATUS | Medium | signatures not in the repository | called as SPSS2110 / SPSS2120 do; SET_AME_TRNSFER_DATA signature unchecked |
| 5 | Container detach of a whole container is done through KEY-DELREC of a query-only block | SHPMTS_TRNFR_ITEMS_CNTNR | Medium | no delete of the row itself | button DETACH_CNTNR on the selected grid row (confirm text from the package, then submit) |
| 6 | 17 side-menu functions with commits, lists and reports | EXEC_FUNS / ADJ_FUNS | High | size | **phase 2 done** (SPSS2120 pattern: drawer + CHECK_FUNCTION / CALL_FUNCTION / EXEC_FUNS) |
| 7 | The LOV button of the container mark opens LOV_CNTNRS_MULTI_SEL, whose source is not in the repository | DUMMY.VAR_CNTNR_MRK.KEY-LISTVAL | Medium | MISSING SOURCE | Checkbox Group LOV_CNTNRS_MULTI_SEL built from the call parameters + ATTACH_BLS_AND_CNTNRS (containers only) |

## 15. Open Questions / Missing Sources

| # | Open question / missing source | Status (2026-12-01) | Why it matters | Needed from |
|---|---|---|---|---|
| 1 | Menu link and value of `P_VYG_OPRTN` (prepare = 1 / maintain = 2) per menu entry | Open | which port is locked (source or destination) | menu owner |
| 2 | Voyage number: PRE-INSERT numbers per the user's port (P_CURR_PORT_CD), the row keeps SRCE_PORT_CD | Kept as Forms (SUGGESTION) | in maintain mode (2) both differ | business |
| 3 | SEA_SHPMT.SET_AME_TRNSFER_DATA / ENABLE_MAFAME / DISABLE_MAFAME, REVENUE.GET_FISCAL_YEAR_START signatures | TODO: MISSING SOURCE (DB packages) | compile | DBA |
| 4 | Side-menu functions (EXEC_FUNS) | Converted (phase 2, package 002) | status flow of the voyage | – |
| 6 | DB procedures SET_DEST_PORT_CD, RE_OPEN_VYG_BILLS, RE_OPEN_ADD_VYG_BLS (TRNFR2DEST, RE_OPEN_*) | TODO: MISSING SOURCE | compile | DBA |
| 7 | LOV form LOV_CNTNRS_MULTI_SEL (multi-select of containers / BLs) | TODO: MISSING SOURCE – containers-only Checkbox Group | BLs without a container | forms owner |
| 8 | Reports of PRINT_VYG / PRINT_VYG_MFST / PRINT_TRNMNF (FUN_MODULE; SPSS8210 has the CALL_REP parameters) | Open – ARD packages not converted | printing | business / report conversion |
| 5 | NIB library (frame triggers) | not converted (f345 page 0 / template) | – | – |
