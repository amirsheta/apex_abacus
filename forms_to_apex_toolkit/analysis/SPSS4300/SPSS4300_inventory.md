
## 1. Summary


## 2. Module header

| Property | Value |
|---|---|
| Form name | SPSS4300 |
| Title | SPSS4300_PROD |
| First navigation block | BA_OUT_REQS |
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
  SPSS4300

MODIFIED
  APPDEV248       21/06/26  13:49 created by Form Generator for
                                  Form Builder Version 6.0.3.11.0

Repository APPLICATION SYSTEM
  SEA&DRY_SHPMT Version 1

PURPOSE
  To support Functions: SPSS4300

MODULE DESCRIPTION
.

*************************************************************************
* Warning: This Module is developed from Function SPSS4300
* which only has some of its Entities directly implemented as
* Tables accessible to this user.
* This suggests that part of the Module may be a manual process
*************************************************************************


MODULE NOTES
Developed by Application Design Transformer from Function SPSS4300
Candidate Module because it is an elementary Function
.
Identified as a screen because not overnight and not retrieval only
.



TABLE USAGES
  BASE   BA_OUT_REQS                   SEL INS UPD DEL
  BASE   BA_STRG_REQ_ITEMS             SEL INS UPD
  BASE   BA_RPKG_RSLTD_ITEMS           SEL     UPD
  BASE   BA_OUT_ITEMS                  SEL INS UPD DEL

REFERENTIAL INTEGRITY RULES
Block BA_OUT_REQS
  Deletion of BA_OUT_REQS prevented if BA_OUT_ITEMS records exist
  Foreign key(s): OTI_OTRQ_FK
Block BA_OUT_ITEMS
  Deletion of BA_OUT_ITEMS prevented if SEA_DLVY_ITEMS records exist
  Foreign key(s): SDI_OTI_FK
  Deletion of BA_OUT_ITEMS prevented if BL_ITEM_ENTRIES records exist
  Foreign key(s): BINTRIES_OTI_FK

WARNINGS - 21/06/26  13:49
  01362: Popup list has too many values; 7 valid values (maximum is
         5)
  01001: No PL/SQL block text for button item
         BA_OUT_REQS.OUT_LOV_BUT; Button has no functionality.
  01362: Popup list has too many values; 6 valid values (maximum is
         5)
  01001: No PL/SQL block text for button item
         BA_OUT_REQS.STRG_LOV_BUT; Button has no functionality.
  01001: No PL/SQL block text for button item
         BA_OUT_REQS.IMPR_NBR_LOV_BUT; Button has no functionality.
  01001: No PL/SQL block text for button item
         BA_OUT_REQS.MNFST_LOV_BUT; Button has no functionality.
  01362: Popup list has too many values; 8 valid values (maximum is
         5)
  01001: No PL/SQL block text for button item
         BA_OUT_REQS.BL_SEQ_BUT; Button has no functionality.
  01001: No PL/SQL block text for button item
         BA_OUT_REQS.OUT_ALL_ITEMS; Button has no functionality.
  01001: No PL/SQL block text for button item
         BA_OUT_REQS.CANCEL_ALL_OUT_ITEMS; Button has no
         functionality.
  01001: No PL/SQL block text for button item
         BA_OUT_REQS.PRESENT_TO_CUSTOMS; Button has no
         functionality.
  01001: No PL/SQL block text for button item  BA_OUT_REQS.REJECT;
         Button has no functionality.
  01001: No PL/SQL block text for button item  BA_OUT_REQS.ACCEPT;
         Button has no functionality.
  01001: No PL/SQL block text for button item  BA_OUT_REQS.CORRECT;
         Button has no functionality.
  01001: No PL/SQL block text for button item
         BA_OUT_REQS.REVIEW_STRG_REQ; Button has no functionality.
  01001: No PL/SQL block text for button item
         BA_STRG_REQ_ITEMS.STRG_REQ_LOV; Button has no
         functionality.
  01280: display length = 6, item length = 5;
  01001: No PL/SQL block text for button item
         BA_STRG_REQ_ITEMS.STRG_ITEM_LOV; Button has no
         functionality.
  01242: BA_RPKG_RSLTD_ITEMS.RSLTD_ITEM_SEQ enabled and navigable
         to allow scrolling on queried values
  01242: BA_RPKG_RSLTD_ITEMS.RSLTD_ITEM_DESC enabled and navigable
         to allow scrolling on queried values
  01242: BA_RPKG_RSLTD_ITEMS.PKG_TYPE_CD enabled and navigable to
         allow scrolling on queried values
  01242: PKG_TYPES.PKG_TYPE_DESC enabled and navigable to allow
         scrolling on queried values
  01242: BA_RPKG_RSLTD_ITEMS.RSLTD_QTY enabled and navigable to
         allow scrolling on queried values
  01242: BA_RPKG_RSLTD_ITEMS.RSLTD_WGT enabled and navigable to
         allow scrolling on queried values
  01196: Column Usage BA_RPKG_RSLTD_ITEMS.STRG_REQ_DT has display
         length 10 but format of length 20
  01280: display length = 10, item length = 5;
  01001: No PL/SQL block text for button item  BA_OUT_ITEMS.VBI_BUT;
          Button has no functionality.
  01196: Column Usage BA_OUT_ITEMS.OUT_REQ_DT has display length 10
         but format of length 20
  01196: Column Usage BA_OUT_ITEMS.STRG_REQ_DT has display length
         10 but format of length 20
  01494: 'Display in LOV' property for column ignored
  01139: No validation generated on partially specified foreign key
         BA_STRG_REQ_ITEMS.SRI_REPRQ_FK
  01157: Foreign key item(s) in BA_STRG_REQ_ITEMS not enterable;
         those in lookup not a unique key  (PKG_TYPE_DESC - الوحدة)
  01139: No validation generated on partially specified foreign key
         BA_STRG_REQ_ITEMS.SRI_CHNG_BSC_FK
  01157: Foreign key item(s) in BA_STRG_REQ_ITEMS not enterable;
         those in lookup not a unique key  (CNTNR_MRK - الحاوية)
  01139: No validation generated on partially specified foreign key
         BA_OUT_ITEMS.OTI_VBI_FK
  01427: FK OTI_RRI_FK considered mandatory in order to link blocks
         based on tables BA_OUT_ITEMS and BA_RPKG_RSLTD_ITEMS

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
| BA_OUT_REQS | BA_OUT_REQS | same as query source (default) | base-table | default/OLB | 4 | – | ORDER BY OUT_REQ_DT DESC       ,OUT_REQ_NBR DESC | default/OLB | default/OLB | default/OLB | default/OLB | CG$PAGE_1 | cic_olb.olb:CGSO$BLOCK_NAV_NXT_BLK |
| BA_STRG_REQ_ITEMS | BA_STRG_REQ_ITEMS | same as query source (default) | base-table | default/OLB | 4 | – | – | default/OLB | default/OLB | false | default/OLB | CG$PAGE_1 | cic_olb.olb:CGSO$BLOCK |
| BA_RPKG_RSLTD_ITEMS | BA_RPKG_RSLTD_ITEMS | same as query source (default) | base-table | 3 | 6 | WHERE   ( (BA_RPKG_RSLTD_ITEMS.PORT_CD,BA_RPKG_RSLTD_ITEMS.STRG_REQ_NBR,BA_RPKG_RSLTD_ITEMS.STRG_REQ_DT,BA_RPKG_RSLTD_ITEMS.STRD_ITEM_SEQ) IN (SELECT BA_STRG_REQ_ITEMS.PORT_CD,BA_STRG_REQ_ITEMS.STRG_REQ_NBR ,BA_STRG_REQ_ITEMS.STRG_REQ_DT,BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ FROM BA_STRG_REQ_ITEMS,BA_REPKG_REQS WHERE BA_STRG_REQ_ITEMS.PORT_CD = BA_REPKG_REQS.PORT_CD AND BA_STRG_REQ_ITEMS.REPKG_REQ_NBR = BA_REPKG_REQS.REPKG_REQ_NBR AND BA_STRG_REQ_ITEMS.REPKG_REQ_DT = BA_REPKG_REQS.REPKG_REQ_DT AND (REQ_STA_CD IS NULL OR REQ_STA_CD = 4)) ) | – | false | default/OLB | false | default/OLB | CG$PAGE_1 | cic_olb.olb:CGSO$BLOCK_MR |
| BA_OUT_ITEMS | BA_OUT_ITEMS | same as query source (default) | base-table | 2 | 5 | – | ORDER BY OUT_ITEM_SEQ | default/OLB | default/OLB | default/OLB | default/OLB | CG$PAGE_1 | cic_olb.olb:CGSO$BLOCK_MR |

Block `BA_OUT_REQS` comment (decoded):

```text
*******************************************************************

BLOCK NAME
  BA_OUT_REQS

TABLE COMMENT


TABLE USAGE COMMENT
  Autogenerated by App Des Transformer.

TABLE USAGES
  BASE   BA_OUT_REQS                   SEL INS UPD DEL
  ...    PORT_CD                       SEL INS
  ...    REQ_STA_CD                    SEL INS UPD NUL
  ...    OUT_REQ_NBR                   SEL         NUL
  ...    OUT_REQ_DT                    SEL INS
  ...    OUT_DIRECTION_CD              SEL INS UPD
  ...    STRG_REQ_NBR                  SEL INS UPD NUL
  ...    STRG_REQ_DT                   SEL INS UPD NUL
  ...    OUT_OWNR_NM                   SEL INS UPD NUL
  ...    IMPR_NBR                      SEL INS UPD NUL
  ...    REQ_RMRKS                     SEL INS UPD NUL
  ...    MFST_NBR                      SEL INS UPD NUL
  ...    MFST_TYPE                     SEL INS UPD NUL
  ...    MFST_DT                       SEL INS UPD NUL
  ...    BL_SEQ                        SEL INS UPD NUL
  ...    OUT_REF_NBR                   SEL INS UPD NUL
  ...    OUT_REF_DT                    SEL INS UPD NUL
  ...    OUT_DT                        SEL INS UPD NUL
  ...    IVR_NBR                       SEL INS UPD NUL
  ...    COLL_ORDR_STA                 SEL INS UPD NUL
  ...    SHPG_AGNT_NBR                 SEL INS UPD NUL

TUI DESCRIPTION


*******************************************************************
```

Block `BA_STRG_REQ_ITEMS` comment (decoded):

```text
*******************************************************************

BLOCK NAME
  BA_STRG_REQ_ITEMS

TABLE COMMENT


TABLE USAGE COMMENT
  Autogenerated by App Des Transformer.

TABLE USAGES
  BASE   BA_STRG_REQ_ITEMS             SEL INS UPD
  ...    STRG_REQ_NBR                  SEL INS
  ...    STRG_REQ_DT                   SEL
  ...    STRD_ITEM_SEQ                 SEL INS
  ...    GDS_DESC                      SEL
  ...    ITEM_MARK                     SEL         NUL
  ...    PORT_CD                       SEL
  ...    STRD_CNTNR_SEQ                SEL         NUL
  ...    PKG_TYPE_CD                   SEL
  ...    ACTL_QTY                      SEL
  ...    PKGS_QTY_BALC                 SEL     UPD
  ...    ACTL_WGT                      SEL
  ...    PKGS_WGT_BALC                 SEL     UPD
  ...    GDS_TYPE_CD                   SEL
  ...    MFST_TYPE                             UPD NUL
  ...    MFST_NBR                      SEL     UPD NUL
  ...    MFST_DT                       SEL     UPD NUL
  ...    BL_SEQ                        SEL     UPD NUL
  ...    BL_ITEM_SEQ                   SEL     UPD NUL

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
  BASE   BA_RPKG_RSLTD_ITEMS           SEL     UPD
  ...    RSLTD_ITEM_SEQ                SEL         NUL
  ...    RSLTD_ITEM_DESC               SEL         NUL
  ...    PKG_TYPE_CD                   SEL         NUL
  ...    RSLTD_QTY                     SEL         NUL
  ...    RSLTD_QTY_BALC                SEL     UPD NUL
  ...    RSLTD_WGT                     SEL         NUL
  ...    RSLTD_WGT_BALC                SEL     UPD NUL
  ...    RPKG_QTY                      SEL
  ...    RPKG_WGT                      SEL
  ...    RPKG_RMRKS                    SEL
  ...    PORT_CD                       SEL
  ...    STRD_ITEM_SEQ                 SEL
  ...    STRG_REQ_NBR                  SEL
  ...    STRG_REQ_DT                   SEL

JOIN CONDITION
  BA_RPKG_RSLTD_ITEMS.PORT_CD = BA_STRG_REQ_ITEMS.PORT_CD
  BA_RPKG_RSLTD_ITEMS.STRD_ITEM_SEQ = BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ
  BA_RPKG_RSLTD_ITEMS.STRG_REQ_NBR = BA_STRG_REQ_ITEMS.STRG_REQ_NBR
  BA_RPKG_RSLTD_ITEMS.STRG_REQ_DT = BA_STRG_REQ_ITEMS.STRG_REQ_DT

TUI DESCRIPTION


*******************************************************************
```

Block `BA_OUT_ITEMS` comment (decoded):

```text
*******************************************************************

BLOCK NAME
  BA_OUT_ITEMS

TABLE COMMENT


TABLE USAGE COMMENT
  Autogenerated by App Des Transformer.

TABLE USAGES
  BASE   BA_OUT_ITEMS                  SEL INS UPD DEL
  ...    OUT_ITEM_SEQ                  SEL
  ...    VSSL_ITEM_SEQ                 SEL INS UPD NUL
  ...    OUT_PKGS_QTY                  SEL INS UPD
  ...    OUT_PKGS_WGT                  SEL INS UPD
  ...    OUT_ITEM_RMRKS                SEL INS UPD NUL
  ...    OUT_REQ_NBR                   SEL INS
  ...    OUT_REQ_DT                    SEL INS
  ...    STRD_ITEM_SEQ                 SEL INS     NUL
  ...    STRG_REQ_NBR                  SEL INS     NUL
  ...    STRG_REQ_DT                   SEL INS     NUL
  ...    PORT_CD                       SEL INS     NUL
  ...    RSLTD_ITEM_SEQ                SEL INS UPD NUL

JOIN CONDITION
  BA_OUT_ITEMS.OUT_REQ_NBR = BA_OUT_REQS.OUT_REQ_NBR
  BA_OUT_ITEMS.OUT_REQ_DT = BA_OUT_REQS.OUT_REQ_DT
  BA_OUT_ITEMS.STRD_ITEM_SEQ = BA_RPKG_RSLTD_ITEMS.STRD_ITEM_SEQ
  BA_OUT_ITEMS.STRG_REQ_NBR = BA_RPKG_RSLTD_ITEMS.STRG_REQ_NBR
  BA_OUT_ITEMS.STRG_REQ_DT = BA_RPKG_RSLTD_ITEMS.STRG_REQ_DT
  BA_OUT_ITEMS.PORT_CD = BA_OUT_REQS.PORT_CD
  BA_OUT_ITEMS.RSLTD_ITEM_SEQ = BA_RPKG_RSLTD_ITEMS.RSLTD_ITEM_SEQ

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

### 4.5 Block `BA_OUT_REQS` (34 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | PORT_CD | – | CGSO$CHAR_ARB | Number | 4 | PORT_CD | – | true | CGFK$BA_OUT_REQS_PORT_CD | – | – | CG$PAGE_1 | – | ·/false/· | رمـــــز الجمرك | – | جمرك التسجيل - list of values available |
| 2 | L_SDP_PORT_NAME | – | CGSO$CHAR_ARB_DO | – | 40 | – | false | false | – | – | – | CG$PAGE_1 | – | ·/·/true | – | – | اسم الميناء |
| 3 | REQ_STA_CD | List Item | CGSO$CHAR_ARB_DO | Number | 2 | REQ_STA_CD | – | – | – | 1 | – | CG$PAGE_1 | – | true/true/true | حالـــة الطلب | – | 1=مرحلة تعبئة البيانات بمنطقة الأيداع; 2=معروض على الجمرك للمراجعة; 3=مرفوض و معاد لموظف الأيداع للتعديل; 4=مقبول  و منتهى; 5=تصحيح بيانات سبق قبولها بالجمرك; 6=مربوط على اذن تسليم |
| 4 | OUT_REQ_NBR | – | CGSO$CHAR_ARB | Number | 7 | OUT_REQ_NBR | – | – | – | – | – | CG$PAGE_1 | – | false/false/· | طلــب الأخراج | – | رقم طلب الأخراج |
| 5 | OUT_LOV_BUT | – | CGSO$LOV_BUT | – | 2 | – | false | – | – | – | – | CG$PAGE_1 | – | – | – | – | – |
| 6 | OUT_REQ_DT | – | CGSO$HDATE_ARB | – | – | OUT_REQ_DT | – | true | – | – | – | CG$PAGE_1 | – | ·/false/· | تاريخه | – | تاريخ الطلب |
| 7 | OUT_DIRECTION_CD | List Item | CGSO$CHAR_ARB | Number | 2 | OUT_DIRECTION_CD | – | true | – | 1 | – | CG$PAGE_1 | – | – | سبب الأخراج | – | 1=ترسيم-الأستيراد; 2=اعادة التصدير; 3=التصدير; 4=المسافنة; 5=الدخول المؤقت; 6=الترانزيت |
| 8 | STRG_REQ_NBR | – | CGSO$CHAR_ARB | Number | 7 | STRG_REQ_NBR | – | – | – | – | – | – | false | false/false/false | طلــب التخزين | – | رقم طلب التخزين |
| 9 | STRG_LOV_BUT | – | CGSO$LOV_BUT | – | 2 | – | false | – | – | – | – | – | false | false/false/false | – | – | – |
| 10 | STRG_REQ_DT | – | CGSO$HDATE_ARB_DO | – | – | STRG_REQ_DT | – | – | – | – | – | – | false | false/false/false | تاريخه | – | تاريخ الطلب |
| 11 | GOODS_ORIGIN_CD | List Item | CGSO$CHAR_ARB_DO | Number | 2 | – | false | false | – | 1 | – | – | false | – | جــهة الورود | – | 1=الساحة الجمركية; 2=داخل المملكة; 3=من خارج المملكة عن طريق جمرك آخر |
| 12 | OUT_OWNR_NM | – | CGSO$CHAR_ARB | – | – | OUT_OWNR_NM | – | – | – | – | – | CG$PAGE_1 | – | – | المستفيـــــــــد | – | مالك البضاعة المخرجة |
| 13 | IMPR_NBR | – | CGSO$CHAR_ARB | Number | 11 | IMPR_NBR | – | – | – | – | – | CG$PAGE_1 | – | – | رقــم مستورد | – | المسلسل الجمركي لمالك بضاعة طلب الاخراج اذا كان مستورد |
| 14 | IMPR_NBR_LOV_BUT | – | CGSO$LOV_BUT | – | 2 | – | false | – | – | – | – | CG$PAGE_1 | – | – | – | – | – |
| 15 | REQ_RMRKS | – | CGSO$CHAR_ARB_ED | – | – | REQ_RMRKS | – | – | – | – | – | CG$PAGE_1 | – | – | ملاحظــــــــات | – | ملاحظات |
| 16 | MFST_NBR | – | CGSO$CHAR_ARB | Number | 7 | MFST_NBR | – | – | – | – | – | CG$PAGE_1 | – | – | رقم المنافست | – | Enter value for رقم المنافست |
| 17 | MNFST_LOV_BUT | – | CGSO$LOV_BUT | – | 2 | – | false | true | – | – | – | CG$PAGE_1 | – | – | – | – | – |
| 18 | MFST_TYPE | List Item | CGSO$CHAR_ARB | Number | 2 | MFST_TYPE | – | – | – | 1 | – | CG$PAGE_1 | – | – | نوع المنافست | – | 1=مانفيست وارد; 2=مانفيست صادر بضائع; 3=مانفيست صادر بترول; 4=مسافنة وارد -مباشر; 5=مسافنة صادر-مباشر; 6=صادر ايداع; 7=وارد من  الايداع/اسواق حرة |
| 19 | MFST_DT | – | CGSO$HDATE_ARB | – | – | MFST_DT | – | – | – | – | – | CG$PAGE_1 | – | – | تاريخه | – | Enter value for تاريخه |
| 20 | BL_SEQ | – | CGSO$CHAR_ARB | Number | 10 | BL_SEQ | – | – | – | – | – | CG$PAGE_1 | – | – | م.البوليصه | – | Enter value for م.البوليصه |
| 21 | BL_SEQ_BUT | – | CGSO$LOV_BUT | – | 2 | – | false | true | – | – | – | CG$PAGE_1 | – | – | – | – | – |
| 22 | OUT_ALL_ITEMS | – | CGSO$BUTTON | – | 18 | – | false | – | – | – | – | – | false | false/false/false | إخراج جميع أصناف طلب التخزين | – | – |
| 23 | CANCEL_ALL_OUT_ITEMS | – | CGSO$BUTTON | – | 18 | – | false | – | – | – | – | – | false | false/false/false | حذف جميع أصناف طلب الإخراج | – | – |
| 24 | PRESENT_TO_CUSTOMS | – | CGSO$BUTTON | – | 11 | – | false | – | – | – | – | – | false | false/false/false | عرض على الجمارك | – | – |
| 25 | REJECT | – | CGSO$BUTTON | – | 5 | – | false | – | – | – | – | – | false | false/false/false | رفض | – | – |
| 26 | ACCEPT | – | CGSO$BUTTON | – | 4 | – | false | – | – | – | – | – | false | false/false/false | قبول | – | – |
| 27 | CORRECT | – | CGSO$BUTTON | – | 5 | – | false | – | – | – | – | – | false | false/false/false | تصحيح | – | – |
| 28 | REVIEW_STRG_REQ | – | CGSO$BUTTON | – | 12 | – | false | – | – | – | – | – | false | false/false/false | مراجعة طلب التخزين | – | – |
| 29 | OUT_REF_NBR | – | CGSO$NUMBER | – | 11 | OUT_REF_NBR | – | – | – | – | – | – | false | false/false/false | رقم مرجعية الخروج | – | رقم مرجعية الخروج |
| 30 | OUT_REF_DT | – | CGSO$DATE | – | – | OUT_REF_DT | – | – | – | – | – | – | false | false/false/false | تاريخ مرجعية الخروج | – | تاريخ مرجعية الخروج |
| 31 | OUT_DT | – | CGSO$DATE | – | – | OUT_DT | – | – | – | – | – | – | false | false/false/false | التاريخ الفعلي للخروج | – | التاريخ الفعلي للخروج |
| 32 | IVR_NBR | – | CGSO$NUMBER | – | 14 | IVR_NBR | – | – | – | – | – | – | false | false/false/false | رقم فاتورة السداد | – | رقم فاتورة السداد |
| 33 | COLL_ORDR_STA | – | CGSO$NUMBER | – | 3 | COLL_ORDR_STA | – | – | – | – | – | – | false | false/false/false | حالة الفاتورة | – | حالة الفاتورة |
| 34 | SHPG_AGNT_NBR | – | CGSO$NUMBER | – | 5 | SHPG_AGNT_NBR | – | – | – | – | – | – | false | false/false/false | رقم المشغل | – | رقم المشغل |

### 4.6 Block `BA_STRG_REQ_ITEMS` (22 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | STRG_REQ_NBR | – | CGSO$CHAR_ARB | Number | 7 | STRG_REQ_NBR | – | true | – | – | – | CG$PAGE_1 | – | false/false/· | طلب التخزين | – | رقم طلب التخزين |
| 2 | STRG_REQ_LOV | – | CGSO$LOV_BUT | – | 2 | – | false | – | – | – | – | CG$PAGE_1 | – | – | – | – | – |
| 3 | STRG_REQ_DT | – | CGSO$HDATE_ARB_DO | – | – | STRG_REQ_DT | – | false | – | – | – | CG$PAGE_1 | – | false/false/· | تاريخ الطلب | – | تاريخ الطلب |
| 4 | STRD_ITEM_SEQ | – | CGSO$CHAR_ARB | Number | 5 | STRD_ITEM_SEQ | – | true | – | – | – | CG$PAGE_1 | – | ·/false/· | مسلسل | – | مسلسل الصنف بطلب التخزين |
| 5 | STRG_ITEM_LOV | – | CGSO$LOV_BUT | – | 2 | – | false | – | – | – | – | CG$PAGE_1 | – | – | – | – | – |
| 6 | GDS_DESC | – | CGSO$CHAR_ARB_DO | – | 200 | GDS_DESC | – | false | – | – | – | CG$PAGE_1 | – | ·/·/true | الوصف | – | وصف الصنف |
| 7 | L_BSC_CNTNR_MRK | – | CGSO$CHAR_EN_DO | – | 25 | – | false | false | – | – | – | CG$PAGE_1 | – | true/·/true | الحاوية | – | علامة الحاوية |
| 8 | ITEM_MARK | – | CGSO$CHAR_EN_DO | – | 22 | ITEM_MARK | – | – | – | – | – | CG$PAGE_1 | – | ·/·/true | علامه/شاسيه | – | العلامة المميزة |
| 9 | PORT_CD | – | CGSO$NUMBER_MD | – | 4 | PORT_CD | – | false | – | – | – | – | false | false/false/false | رمز جمرك التسجيل | – | رمز جمرك التسجيل |
| 10 | STRD_CNTNR_SEQ | – | CGSO$NUMBER | – | 5 | STRD_CNTNR_SEQ | – | – | – | – | – | – | false | false/false/false | مسلسل الحاوية | – | مسلسل الحاوية |
| 11 | PKG_TYPE_CD | – | CGSO$NUMBER_MD | – | 4 | PKG_TYPE_CD | – | false | – | – | – | – | false | false/false/false | وحدة | – | رمز نوع الطرد |
| 12 | ACTL_QTY | – | CGSO$CHAR_ARB_DO | Number | 18 | ACTL_QTY | – | false | – | – | – | CG$PAGE_1 | – | ·/·/true | كمية أصلية | – | الكمية الفعلية بعد المعاينة بالمنطقة |
| 13 | STRD_PT_PKG_TYPE_DESC | – | CGSO$CHAR_ARB_DO | – | 60 | – | false | false | – | – | – | CG$PAGE_1 | – | ·/·/true | الوحدة | – | مسمي نوع الطرد |
| 14 | PKGS_QTY_BALC | – | CGSO$CHAR_ARB_DO | Number | 18 | PKGS_QTY_BALC | – | true | – | – | – | CG$PAGE_1 | – | ·/true/true | رصيد الكمية | – | رصيد كمية الصنف |
| 15 | ACTL_WGT | – | CGSO$CHAR_ARB_DO | Number | 18 | ACTL_WGT | – | false | – | – | – | CG$PAGE_1 | – | ·/·/true | وزن أصلي | – | الوزن الفعلي بعد المعاينة بالمنطقة |
| 16 | PKGS_WGT_BALC | – | CGSO$CHAR_ARB_DO | Number | 18 | PKGS_WGT_BALC | – | true | – | – | – | CG$PAGE_1 | – | ·/true/true | رصيد وزن | – | الوزن المتبقي كرصيد |
| 17 | GDS_TYPE_CD | – | CGSO$NUMBER_MD | – | 3 | GDS_TYPE_CD | – | false | – | – | – | – | false | false/false/false | رمز نوع البضاعة | – | رمز نوع البضاعة |
| 18 | MFST_TYPE | – | CGSO$NUMBER | – | 2 | MFST_TYPE | – | – | CGDV$BA_STRG_REQ_ITEMS_MFST_TY | 1 | – | – | false | false/false/false | نوع مانفست الباخرة | – | نوع مانفست الباخرة - list of values available |
| 19 | MFST_NBR | – | CGSO$NUMBER | – | 7 | MFST_NBR | – | – | – | – | – | – | false | false/false/false | رقم المانفيست | – | رقم المانفيست |
| 20 | MFST_DT | – | CGSO$DATE | – | – | MFST_DT | – | – | – | – | – | – | false | false/false/false | تاريخ المانفيست | – | تاريخ المانفيست |
| 21 | BL_SEQ | – | CGSO$NUMBER | – | 10 | BL_SEQ | – | – | – | – | – | – | false | false/false/false | مسلسل البوليصة | – | مسلسل البوليصة |
| 22 | BL_ITEM_SEQ | – | CGSO$NUMBER | – | 5 | BL_ITEM_SEQ | – | – | – | – | – | – | false | false/false/false | المسلسل بالبوليصة | – | المسلسل بالبوليصة |

### 4.7 Block `BA_RPKG_RSLTD_ITEMS` (15 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | RSLTD_ITEM_SEQ | – | CGSO$NUMBER_MR | – | 5 | RSLTD_ITEM_SEQ | – | – | – | – | – | CG$PAGE_1 | – | false/false/· | مسلسل | – | مسلسل الصنف المعاد تغليفه |
| 2 | RSLTD_ITEM_DESC | – | CGSO$CHAR_MR_DO | – | 200 | RSLTD_ITEM_DESC | – | – | – | – | – | CG$PAGE_1 | – | – | الوصف بعد اعادة التغليف | – | وصف الصنف بعد اعادة التغليف |
| 3 | PKG_TYPE_CD | – | CGSO$NUMBER_MR | – | 4 | PKG_TYPE_CD | – | true | – | – | – | CG$PAGE_1 | – | false/false/· | وحدة | – | رمز نوع الطرد  الجديد |
| 4 | RPKG_PT_PKG_TYPE_DESC | – | CGSO$CHAR_MR_DO | – | 60 | – | false | false | – | – | – | CG$PAGE_1 | – | – | وصف الوحدة | – | مسمي نوع الطرد |
| 5 | RSLTD_QTY | – | CGSO$NUMBER_MR | – | 18 | RSLTD_QTY | – | – | – | – | – | CG$PAGE_1 | – | false/false/· | الكمية بعد اعادة التغليف | – | الكمية الناتجة عن اعادة التغليف |
| 6 | RSLTD_QTY_BALC | – | CGSO$CHAR_ARB_DO | Number | 18 | RSLTD_QTY_BALC | – | – | – | – | – | CG$PAGE_1 | – | ·/true/true | رصيد الكمية | – | رصيد لكمية |
| 7 | RSLTD_WGT | – | CGSO$NUMBER_MR | – | 18 | RSLTD_WGT | – | – | – | – | – | CG$PAGE_1 | – | false/false/· | الوزن بعد اعادة التغليف | – | الوزن بعد اعادة التغليف |
| 8 | RSLTD_WGT_BALC | – | CGSO$CHAR_ARB_DO | Number | 18 | RSLTD_WGT_BALC | – | – | – | – | – | CG$PAGE_1 | – | ·/true/true | رصيد الوزن | – | رصيد الوزن |
| 9 | RPKG_QTY | – | CGSO$NUMBER_MR_MD | – | 18 | RPKG_QTY | – | false | – | – | – | – | false | false/false/false | الكمية الأصلية المعاد تغليفها | – | الكمية الأصلية المعاد تغليفها |
| 10 | RPKG_WGT | – | CGSO$NUMBER_MR_MD | – | 18 | RPKG_WGT | – | false | – | – | – | – | false | false/false/false | الوزن الأصلي المعاد تغليفه | – | الوزن الأصلي المعاد تغليفه |
| 11 | RPKG_RMRKS | – | CGSO$CHAR_MR_MD | – | 240 | RPKG_RMRKS | – | false | – | – | – | – | false | false/false/false | ملاحظات | – | ملاحظات |
| 12 | PORT_CD | – | CGSO$NUMBER_MR_MD | – | 4 | PORT_CD | – | false | – | – | – | – | false | false/false/false | جمرك التسجيل | BA_STRG_REQ_ITEMS.PORT_CD | جمرك التسجيل |
| 13 | STRD_ITEM_SEQ | – | CGSO$NUMBER_MR_MD | – | 5 | STRD_ITEM_SEQ | – | false | – | – | – | – | false | false/false/false | مسلسل الصنف بطلب التخزين | BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ | مسلسل الصنف بطلب التخزين |
| 14 | STRG_REQ_NBR | – | CGSO$NUMBER_MR_MD | – | 7 | STRG_REQ_NBR | – | false | – | – | – | – | false | false/false/false | رقم طلب التخزين | BA_STRG_REQ_ITEMS.STRG_REQ_NBR | رقم طلب التخزين |
| 15 | STRG_REQ_DT | – | CGSO$DATETIME_MR_MD | – | – | STRG_REQ_DT | – | false | – | – | – | – | false | false/false/false | تاريخ الطلب | BA_STRG_REQ_ITEMS.STRG_REQ_DT | تاريخ الطلب |

### 4.8 Block `BA_OUT_ITEMS` (15 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | OUT_PKGS_WGT2 | – | CGSO$NUMBER_MR_MD | – | – | – | false | false | – | – | – | – | false | false/false/false | – | – | – |
| 2 | OUT_ITEM_SEQ | – | CGSO$CHAR_ARB_DO | Number | 5 | OUT_ITEM_SEQ | – | false | – | – | – | CG$PAGE_1 | – | ·/·/true | مسلسل | – | مسلسل الصنف بطلب الأخراج |
| 3 | VSSL_ITEM_SEQ | – | CGSO$CHAR_ARB | Number | 5 | VSSL_ITEM_SEQ | – | – | – | – | – | CG$PAGE_1 | – | – | م.صنف البوليصه | – | Enter value for م.صنف البوليصه |
| 4 | VBI_BUT | – | CGSO$LOV_BUT | – | 2 | – | false | true | – | – | – | CG$PAGE_1 | – | – | – | – | – |
| 5 | OUT_PKGS_QTY | – | CGSO$CHAR_ARB | Number | 18 | OUT_PKGS_QTY | – | true | – | – | – | CG$PAGE_1 | – | – | الكمية المخرجة | – | الكمية المخرجة من الصنف |
| 6 | OUT_PKGS_QTY2 | – | CGSO$NUMBER_MR_MD | – | – | – | false | false | – | – | – | – | false | false/false/false | – | – | – |
| 7 | OUT_PKGS_WGT | – | CGSO$CHAR_ARB | Number | 18 | OUT_PKGS_WGT | – | true | – | – | – | CG$PAGE_1 | – | – | الوزن المخرج | – | الوزن المخرج |
| 8 | OUT_ITEM_RMRKS | – | CGSO$CHAR_ARB | – | – | OUT_ITEM_RMRKS | – | – | – | – | – | CG$PAGE_1 | – | – | ملاحظات | – | ملاحظات |
| 9 | OUT_REQ_NBR | – | CGSO$NUMBER_MR_MD | – | 7 | OUT_REQ_NBR | – | false | – | – | – | – | false | false/false/false | رقم طلب الأخراج | BA_OUT_REQS.OUT_REQ_NBR | رقم طلب الأخراج |
| 10 | OUT_REQ_DT | – | CGSO$DATETIME_MR_MD | – | – | OUT_REQ_DT | – | false | – | – | – | – | false | false/false/false | تاريخ الطلب | BA_OUT_REQS.OUT_REQ_DT | تاريخ الطلب |
| 11 | STRD_ITEM_SEQ | – | CGSO$NUMBER_MR | – | 5 | STRD_ITEM_SEQ | – | – | – | – | – | – | false | false/false/false | مسلسل الصنف بطلب التخزين | BA_RPKG_RSLTD_ITEMS.STRD_ITEM_SEQ | مسلسل الصنف بطلب التخزين |
| 12 | STRG_REQ_NBR | – | CGSO$NUMBER_MR | – | 7 | STRG_REQ_NBR | – | – | – | – | – | – | false | false/false/false | رقم طلب التخزين | BA_RPKG_RSLTD_ITEMS.STRG_REQ_NBR | رقم طلب التخزين |
| 13 | STRG_REQ_DT | – | CGSO$DATETIME_MR | – | – | STRG_REQ_DT | – | – | – | – | – | – | false | false/false/false | تاريخ الطلب | BA_RPKG_RSLTD_ITEMS.STRG_REQ_DT | تاريخ الطلب |
| 14 | PORT_CD | – | CGSO$NUMBER_MR | – | 4 | PORT_CD | – | – | – | – | – | – | false | false/false/false | جمرك التسجيل | BA_OUT_REQS.PORT_CD | جمرك التسجيل |
| 15 | RSLTD_ITEM_SEQ | – | CGSO$NUMBER_MR | – | 5 | RSLTD_ITEM_SEQ | – | – | – | – | – | – | false | false/false/false | مسلسل الصنف المعاد تغليفه | BA_RPKG_RSLTD_ITEMS.RSLTD_ITEM_SEQ | مسلسل الصنف المعاد تغليفه |


## 5. Relations (master–detail)

**None.** The XML contains 0 `<Relation>` elements. Base-table block(s): `BA_OUT_REQS`, `BA_STRG_REQ_ITEMS`, `BA_RPKG_RSLTD_ITEMS`, `BA_OUT_ITEMS`; the other 4 are control blocks.

## 6. Triggers


### 6.0 Trigger index

| # | Level | Owner | Trigger | Lines (total / active) | Exec. hierarchy | Source | Program units called |
|---|---|---|---|---|---|---|---|
| 1 | Form | FORM | KEY-EDIT | 21 / 1 | default (Override) | XML | – |
| 2 | Form | FORM | KEY-DUPREC | 10 / 1 | default (Override) | XML | – |
| 3 | Form | FORM | PRE-FORM | 36 / 10 | default (Override) | XML | – |
| 4 | Form | FORM | WHEN-NEW-FORM-INSTANCE | 175 / 39 | default (Override) | XML | CG$WHEN_NEW_FORM_INSTANCE |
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
| 26 | Form | FORM | WHEN-NEW-BLOCK-INSTANCE | 5 / 3 | default (Override) | XML | – |
| 27 | Form | FORM | ON-CLEAR-DETAILS | 10 / 8 | default (Override) | XML | – |
| 28 | Form | FORM | ON-POPULATE-DETAILS | 5 / 3 | default (Override) | XML | – |
| 29 | Form | FORM | KEY-CQUERY | 9 / 7 | default (Override) | XML | – |
| 30 | Form | FORM | KEY-CLRREC | 11 / 9 | default (Override) | XML | – |
| 31 | Form | FORM | KEY-NXTKEY | 6 / 4 | default (Override) | XML | – |
| 32 | Form | FORM | KEY-MENU | 8 / 3 | default (Override) | XML | CGBS$TOGGLE |
| 33 | Form | FORM | KEY-CLRFRM | 19 / 14 | default (Override) | XML | CG$WHEN_NEW_FORM_INSTANCE |
| 34 | Form | FORM | POST-DATABASE-COMMIT | 3 / 3 | default (Override) | XML | ADJUST_ITEM_QTY_WGT |
| 35 | Form | FORM | POST-FORM | 14 / 14 | default (Override) | XML | – |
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
| 212 | Block | BA_OUT_REQS | ON-ERROR | 106 / 84 | default (Override) | XML | CGTE$CHECK_CONSTRAINT_VIO |
| 213 | Block | BA_OUT_REQS | POST-QUERY | 41 / 36 | default (Override) | XML | CG$SPSS4300_PROD_GLOBALS, CGFK$QRY_BA_OUT_REQS_OTRQ_BASR, CGFK$QRY_BA_OUT_REQS_OTRQ_SDP_ |
| 214 | Block | BA_OUT_REQS | PRE-QUERY | 67 / 58 | default (Override) | XML | CG$SPSS4300_PROD_GLOBALS |
| 215 | Block | BA_OUT_REQS | KEY-DELREC | 35 / 27 | default (Override) | XML | CGRI$CHK_BA_OUT_REQS |
| 216 | Block | BA_OUT_REQS | KEY-HELP | 46 / 44 | default (Override) | XML | – |
| 217 | Block | BA_OUT_REQS | ON-POPULATE-DETAILS | 23 / 21 | default (Override) | XML | – |
| 218 | Block | BA_OUT_REQS | KEY-CLRBLK | 7 / 7 | default (Override) | XML | – |
| 219 | Block | BA_OUT_REQS | POST-INSERT | 13 / 11 | default (Override) | XML | – |
| 220 | Block | BA_OUT_REQS | PRE-DELETE | 10 / 10 | default (Override) | XML | – |
| 221 | Block | BA_OUT_REQS | PRE-INSERT | 67 / 53 | default (Override) | XML | CHK_AGNT_INV |
| 222 | Block | BA_OUT_REQS | PRE-UPDATE | 33 / 20 | default (Override) | XML | – |
| 223 | Block | BA_OUT_REQS | WHEN-NEW-RECORD-INSTANCE | 126 / 115 | default (Override) | XML | ADJ_FUNS, ENABLE_OUT_REQ, MAKE_ITEMS_REQUIRED, SET_OUT_ORDER_STATUS |
| 224 | Item | BA_OUT_REQS.PORT_CD | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 225 | Item | BA_OUT_REQS.PORT_CD | WHEN-VALIDATE-ITEM | 65 / 58 | default (Override) | XML | CGFK$CHK_BA_OUT_REQS_OTRQ_BASR, CGFK$CHK_BA_OUT_REQS_OTRQ_SDP_, CGUV$CHK_OTRQ_PK |
| 226 | Item | BA_OUT_REQS.L_SDP_PORT_NAME | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 227 | Item | BA_OUT_REQS.REQ_STA_CD | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 228 | Item | BA_OUT_REQS.OUT_REQ_NBR | KEY-LISTVAL | 37 / 35 | default (Override) | XML | CALL_OUT_REQ_NBR_LOV |
| 229 | Item | BA_OUT_REQS.OUT_REQ_NBR | WHEN-VALIDATE-ITEM | 19 / 11 | default (Override) | XML | – |
| 230 | Item | BA_OUT_REQS.OUT_LOV_BUT | WHEN-BUTTON-PRESSED | 6 / 4 | default (Override) | XML | CALL_OUT_REQ_NBR_LOV |
| 231 | Item | BA_OUT_REQS.OUT_REQ_DT | KEY-LISTVAL | 26 / 25 | default (Override) | XML | – |
| 232 | Item | BA_OUT_REQS.OUT_REQ_DT | KEY-F4 | 26 / 25 | default (Override) | XML | – |
| 233 | Item | BA_OUT_REQS.OUT_REQ_DT | WHEN-VALIDATE-ITEM | 55 / 46 | default (Override) | XML | CGUV$CHK_OTRQ_PK |
| 234 | Item | BA_OUT_REQS.OUT_REQ_DT | WHEN-NEW-ITEM-INSTANCE | 23 / 20 | default (Override) | XML | CALL_OUT_REQ_NBR_LOV |
| 235 | Item | BA_OUT_REQS.OUT_DIRECTION_CD | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 236 | Item | BA_OUT_REQS.OUT_DIRECTION_CD | WHEN-VALIDATE-ITEM | 47 / 41 | default (Override) | XML | – |
| 237 | Item | BA_OUT_REQS.STRG_REQ_NBR | KEY-LISTVAL | 37 / 35 | default (Override) | XML | CALL_STRG_REQ_NBR_LOV |
| 238 | Item | BA_OUT_REQS.STRG_LOV_BUT | WHEN-BUTTON-PRESSED | 6 / 4 | default (Override) | XML | CALL_STRG_REQ_NBR_LOV |
| 239 | Item | BA_OUT_REQS.STRG_REQ_DT | WHEN-VALIDATE-ITEM | 14 / 12 | default (Override) | XML | – |
| 240 | Item | BA_OUT_REQS.GOODS_ORIGIN_CD | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 241 | Item | BA_OUT_REQS.OUT_OWNR_NM | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 242 | Item | BA_OUT_REQS.OUT_OWNR_NM | WHEN-NEW-ITEM-INSTANCE | 11 / 3 | default (Override) | XML | – |
| 243 | Item | BA_OUT_REQS.IMPR_NBR | KEY-LISTVAL | 68 / 62 | default (Override) | XML | – |
| 244 | Item | BA_OUT_REQS.IMPR_NBR | KEY-NEXT-ITEM | 28 / 25 | default (Override) | XML | – |
| 245 | Item | BA_OUT_REQS.IMPR_NBR_LOV_BUT | WHEN-BUTTON-PRESSED | 37 / 31 | default (Override) | XML | – |
| 246 | Item | BA_OUT_REQS.REQ_RMRKS | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 247 | Item | BA_OUT_REQS.MFST_NBR | KEY-LISTVAL | 37 / 35 | default (Override) | XML | SHOW_VSSL_MNFST_LOV |
| 248 | Item | BA_OUT_REQS.MFST_NBR | WHEN-VALIDATE-ITEM | 5 / 5 | default (Override) | XML | SHOW_VSSL_MNFST_LOV |
| 249 | Item | BA_OUT_REQS.MNFST_LOV_BUT | WHEN-BUTTON-PRESSED | 7 / 5 | default (Override) | XML | – |
| 250 | Item | BA_OUT_REQS.MFST_TYPE | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 251 | Item | BA_OUT_REQS.MFST_DT | KEY-LISTVAL | 26 / 25 | default (Override) | XML | – |
| 252 | Item | BA_OUT_REQS.MFST_DT | KEY-F4 | 26 / 25 | default (Override) | XML | – |
| 253 | Item | BA_OUT_REQS.MFST_DT | WHEN-VALIDATE-ITEM | 14 / 12 | default (Override) | XML | – |
| 254 | Item | BA_OUT_REQS.BL_SEQ | KEY-LISTVAL | 89 / 66 | default (Override) | XML | – |
| 255 | Item | BA_OUT_REQS.BL_SEQ | WHEN-VALIDATE-ITEM | 18 / 15 | default (Override) | XML | – |
| 256 | Item | BA_OUT_REQS.BL_SEQ_BUT | WHEN-BUTTON-PRESSED | 7 / 5 | default (Override) | XML | – |
| 257 | Item | BA_OUT_REQS.OUT_ALL_ITEMS | WHEN-BUTTON-PRESSED | 104 / 102 | default (Override) | XML | – |
| 258 | Item | BA_OUT_REQS.CANCEL_ALL_OUT_ITEMS | WHEN-BUTTON-PRESSED | 77 / 76 | default (Override) | XML | – |
| 259 | Item | BA_OUT_REQS.PRESENT_TO_CUSTOMS | WHEN-BUTTON-PRESSED | 17 / 14 | default (Override) | XML | SET_OUT_ORDER_STATUS |
| 260 | Item | BA_OUT_REQS.REJECT | WHEN-BUTTON-PRESSED | 6 / 5 | default (Override) | XML | SET_OUT_ORDER_STATUS |
| 261 | Item | BA_OUT_REQS.ACCEPT | WHEN-BUTTON-PRESSED | 6 / 5 | default (Override) | XML | SET_OUT_ORDER_STATUS |
| 262 | Item | BA_OUT_REQS.CORRECT | WHEN-BUTTON-PRESSED | 13 / 11 | default (Override) | XML | SET_OUT_ORDER_STATUS |
| 263 | Item | BA_OUT_REQS.OUT_REF_NBR | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 264 | Item | BA_OUT_REQS.IVR_NBR | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 265 | Item | BA_OUT_REQS.COLL_ORDR_STA | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 266 | Item | BA_OUT_REQS.SHPG_AGNT_NBR | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 267 | Block | BA_STRG_REQ_ITEMS | ON-ERROR | 104 / 82 | default (Override) | XML | CGTE$CHECK_CONSTRAINT_VIO |
| 268 | Block | BA_STRG_REQ_ITEMS | POST-QUERY | 45 / 40 | default (Override) | XML | CG$SPSS4300_PROD_GLOBALS, CGFK$QRY_BA_STRG_REQ_ITEMS_2, CGFK$QRY_BA_STRG_REQ_ITEMS_SRI |
| 269 | Block | BA_STRG_REQ_ITEMS | PRE-QUERY | 105 / 91 | default (Override) | XML | CG$SPSS4300_PROD_GLOBALS, CGSF$CLR_BA_STRG_REQ_ITEMS_SRI |
| 270 | Block | BA_STRG_REQ_ITEMS | KEY-HELP | 46 / 44 | default (Override) | XML | – |
| 271 | Block | BA_STRG_REQ_ITEMS | KEY-CLRBLK | 8 / 8 | default (Override) | XML | – |
| 272 | Block | BA_STRG_REQ_ITEMS | WHEN-NEW-RECORD-INSTANCE | 24 / 24 | default (Override) | XML | – |
| 273 | Item | BA_STRG_REQ_ITEMS.STRG_REQ_NBR | KEY-LISTVAL | 37 / 35 | default (Override) | XML | CALL_STRG_REQ_NBR_LOV |
| 274 | Item | BA_STRG_REQ_ITEMS.STRG_REQ_NBR | WHEN-VALIDATE-ITEM | 55 / 47 | default (Override) | XML | CALL_STRG_REQ_NBR_LOV |
| 275 | Item | BA_STRG_REQ_ITEMS.STRG_REQ_LOV | WHEN-BUTTON-PRESSED | 6 / 4 | default (Override) | XML | CALL_STRG_REQ_NBR_LOV |
| 276 | Item | BA_STRG_REQ_ITEMS.STRG_REQ_DT | WHEN-VALIDATE-ITEM | 14 / 12 | default (Override) | XML | – |
| 277 | Item | BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ | KEY-LISTVAL | 37 / 35 | default (Override) | XML | CALL_STRD_ITEM_SEQ_LOV |
| 278 | Item | BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ | WHEN-VALIDATE-ITEM | 97 / 91 | default (Override) | XML | CGUV$CHK_SRI_PK |
| 279 | Item | BA_STRG_REQ_ITEMS.STRG_ITEM_LOV | WHEN-BUTTON-PRESSED | 6 / 4 | default (Override) | XML | CALL_STRD_ITEM_SEQ_LOV |
| 280 | Item | BA_STRG_REQ_ITEMS.GDS_DESC | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 281 | Item | BA_STRG_REQ_ITEMS.L_BSC_CNTNR_MRK | KEY-LISTVAL | 46 / 43 | default (Override) | XML | CGSF$CLR_BA_STRG_REQ_ITEMS_SRI |
| 282 | Item | BA_STRG_REQ_ITEMS.L_BSC_CNTNR_MRK | WHEN-VALIDATE-ITEM | 36 / 31 | default (Override) | XML | CGFK$LKP_BA_STRG_REQ_ITEMS_SRI, CGSF$CLR_BA_STRG_REQ_ITEMS_SRI |
| 283 | Item | BA_STRG_REQ_ITEMS.L_BSC_CNTNR_MRK | WHEN-NEW-ITEM-INSTANCE | 14 / 14 | default (Override) | XML | – |
| 284 | Item | BA_STRG_REQ_ITEMS.ITEM_MARK | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 285 | Item | BA_STRG_REQ_ITEMS.PORT_CD | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 286 | Item | BA_STRG_REQ_ITEMS.STRD_CNTNR_SEQ | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 287 | Item | BA_STRG_REQ_ITEMS.PKG_TYPE_CD | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 288 | Item | BA_STRG_REQ_ITEMS.ACTL_QTY | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 289 | Item | BA_STRG_REQ_ITEMS.STRD_PT_PKG_TYPE_DESC | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 290 | Item | BA_STRG_REQ_ITEMS.PKGS_QTY_BALC | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 291 | Item | BA_STRG_REQ_ITEMS.ACTL_WGT | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 292 | Item | BA_STRG_REQ_ITEMS.PKGS_WGT_BALC | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 293 | Item | BA_STRG_REQ_ITEMS.GDS_TYPE_CD | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 294 | Item | BA_STRG_REQ_ITEMS.MFST_TYPE | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 295 | Item | BA_STRG_REQ_ITEMS.MFST_NBR | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 296 | Item | BA_STRG_REQ_ITEMS.BL_SEQ | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 297 | Item | BA_STRG_REQ_ITEMS.BL_ITEM_SEQ | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 298 | Block | BA_RPKG_RSLTD_ITEMS | POST-QUERY | 26 / 21 | default (Override) | XML | CG$SPSS4300_PROD_GLOBALS, CGFK$QRY_BA_RPKG_RSLTD_ITEMS_R |
| 299 | Block | BA_RPKG_RSLTD_ITEMS | PRE-QUERY | 55 / 46 | default (Override) | XML | CG$SPSS4300_PROD_GLOBALS |
| 300 | Block | BA_RPKG_RSLTD_ITEMS | ON-ERROR | 76 / 54 | default (Override) | XML | CGTE$CHECK_CONSTRAINT_VIO |
| 301 | Block | BA_RPKG_RSLTD_ITEMS | KEY-HELP | 32 / 30 | default (Override) | XML | – |
| 302 | Block | BA_RPKG_RSLTD_ITEMS | ON-POPULATE-DETAILS | 23 / 21 | default (Override) | XML | – |
| 303 | Block | BA_RPKG_RSLTD_ITEMS | WHEN-NEW-RECORD-INSTANCE | 15 / 15 | default (Override) | XML | – |
| 304 | Item | BA_RPKG_RSLTD_ITEMS.RSLTD_ITEM_SEQ | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 305 | Item | BA_RPKG_RSLTD_ITEMS.PKG_TYPE_CD | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 306 | Item | BA_RPKG_RSLTD_ITEMS.RSLTD_QTY | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 307 | Item | BA_RPKG_RSLTD_ITEMS.RSLTD_QTY_BALC | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 308 | Item | BA_RPKG_RSLTD_ITEMS.RSLTD_WGT | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 309 | Item | BA_RPKG_RSLTD_ITEMS.RSLTD_WGT_BALC | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 310 | Item | BA_RPKG_RSLTD_ITEMS.RPKG_RMRKS | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 311 | Block | BA_OUT_ITEMS | PRE-INSERT | 36 / 30 | default (Override) | XML | – |
| 312 | Block | BA_OUT_ITEMS | KEY-DELREC | 15 / 9 | default (Override) | XML | – |
| 313 | Block | BA_OUT_ITEMS | ON-ERROR | 88 / 66 | default (Override) | XML | CGTE$CHECK_CONSTRAINT_VIO |
| 314 | Block | BA_OUT_ITEMS | KEY-HELP | 18 / 16 | default (Override) | XML | – |
| 315 | Block | BA_OUT_ITEMS | KEY-CLRBLK | 16 / 16 | default (Override) | XML | – |
| 316 | Block | BA_OUT_ITEMS | PRE-BLOCK | 27 / 21 | default (Override) | XML | – |
| 317 | Block | BA_OUT_ITEMS | WHEN-NEW-RECORD-INSTANCE | 95 / 95 | default (Override) | XML | – |
| 318 | Block | BA_OUT_ITEMS | WHEN-REMOVE-RECORD | 12 / 12 | default (Override) | XML | – |
| 319 | Block | BA_OUT_ITEMS | WHEN-VALIDATE-RECORD | 32 / 30 | default (Override) | XML | – |
| 320 | Item | BA_OUT_ITEMS.OUT_ITEM_SEQ | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 321 | Item | BA_OUT_ITEMS.VSSL_ITEM_SEQ | KEY-LISTVAL | 37 / 35 | default (Override) | XML | VSSL_BL_ITEMS_LOV |
| 322 | Item | BA_OUT_ITEMS.VSSL_ITEM_SEQ | WHEN-VALIDATE-ITEM | 11 / 11 | default (Override) | XML | – |
| 323 | Item | BA_OUT_ITEMS.VBI_BUT | WHEN-BUTTON-PRESSED | 7 / 5 | default (Override) | XML | – |
| 324 | Item | BA_OUT_ITEMS.OUT_PKGS_QTY | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 325 | Item | BA_OUT_ITEMS.OUT_PKGS_QTY | WHEN-NEW-ITEM-INSTANCE | 34 / 31 | default (Override) | XML | – |
| 326 | Item | BA_OUT_ITEMS.OUT_PKGS_QTY | WHEN-VALIDATE-ITEM | 48 / 41 | default (Override) | XML | – |
| 327 | Item | BA_OUT_ITEMS.OUT_PKGS_WGT | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 328 | Item | BA_OUT_ITEMS.OUT_PKGS_WGT | WHEN-VALIDATE-ITEM | 54 / 44 | default (Override) | XML | – |
| 329 | Item | BA_OUT_ITEMS.OUT_ITEM_RMRKS | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 330 | Item | BA_OUT_ITEMS.STRD_ITEM_SEQ | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 331 | Item | BA_OUT_ITEMS.STRG_REQ_NBR | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 332 | Item | BA_OUT_ITEMS.PORT_CD | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 333 | Item | BA_OUT_ITEMS.RSLTD_ITEM_SEQ | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |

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
- Lines: 175 total / 39 active (non-blank, non-comment)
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
	:global.current_ver := 12;
	:global.current_DT := '22-10-2024' ;--CR-6209
	:global.current_version := '('||:global.current_ver||'-('||:global.current_DT||')' ;
END;

BEGIN
 :GLOBAL.Execute_Query_Now := 0;
 :GLOBAL.EXEC_QUERY_NOW := 0;
 :GLOBAL.OUT_REQ_COUNT := -1;
 :GLOBAL.STRG_REQ_COUNT := -1;
 :GLOBAL.QTY_ITEM := 'NONE';
 :GLOBAL.WGT_ITEM := 'NONE';
 :GLOBAL.QUERY_AGAIN := 'YES';
 :GLOBAL.REPKG_REC := 0;
 :GLOBAL.STRG_REC := 0;
 :GLOBAL.OUT_ITEMS_QUERY_ONLY := 'N';
 :GLOBAL.FROM_EXEC_FUNS := 0;
 :GLOBAL.CURRENT_OUT_REC := 0;
 :GLOBAL.STRG_REQ_NBR := 0;
 :GLOBAL.STRG_REQ_DT := TO_DATE('1/1/1000','DD/MM/YYYY');
 :GLOBAL.STRD_ITEM_SEQ := 0;
 :GLOBAL.STRG_REQ := -1;
 SET_ITEM_PROPERTY('BA_OUT_REQS.OUT_REQ_NBR',NAVIGABLE,PROPERTY_TRUE);
 SET_RELATION_PROPERTY('CGFK$OTI_RRI_FK',PREVENT_MASTERLESS_OPERATION,PROPERTY_FALSE);
 :BA_OUT_REQS.OUT_REQ_DT := HIJDATE.CUR_HIJ_DATE;
 SET_ITEM_PROPERTY('BA_STRG_REQ_ITEMS.STRG_REQ_NBR',INSERT_ALLOWED,PROPERTY_TRUE);
SET_ITEM_PROPERTY('BA_STRG_REQ_ITEMS.STRG_REQ_NBR',NAVIGABLE,PROPERTY_TRUE);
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

#### FORM · POST-DATABASE-COMMIT

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 3 total / 3 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): ADJUST_ITEM_QTY_WGT
- Library / DB package calls: –

```plsql
BEGIN
	ADJUST_ITEM_QTY_WGT;
END;
```

#### FORM · POST-FORM

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 14 total / 14 active (non-blank, non-comment)
- Built-ins: ERASE
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
 ERASE('GLOBAL.OUT_REQ_COUNT');
 ERASE('GLOBAL.STRG_REQ_COUNT');
 ERASE('GLOBAL.FROM_MASTER_BLOCK');
 ERASE('GLOBAL.QTY_ITEM');
 ERASE('GLOBAL.WGT_ITEM');
 ERASE('GLOBAL.QUERY_AGAIN');
 ERASE('GLOBAL.REPKG_REC');
 ERASE('GLOBAL.STRG_REC');
 ERASE('GLOBAL.OUT_ITEMS_QUERY_ONLY');
 ERASE('GLOBAL.FROM_EXEC_FUNS');
 ERASE('GLOBAL.CURRENT_OUT_REC');
 ERASE('GLOBAL.EXEC_QUERY_NOW');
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

#### BA_OUT_REQS · ON-ERROR

- Level: Block · Owner: `BA_OUT_REQS` · Execution hierarchy: default (Override)
- Lines: 106 total / 84 active (non-blank, non-comment)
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
        IF (constraint_name = 'OTRQ_VMFSTS_FK') THEN
          Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(13, 'This <p1> does not exist', 'رمـــــز الجمرك,نوع المنافست,رقم المنافست,تاريخه' ), 'E', 'OFG', 13);
        ELSIF (constraint_name = 'OTRQ_VBLS_FK') THEN
          Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(13, 'This <p1> does not exist', 'BL_SEQ,PORT_CD,MFST_NBR,MFST_DT,MFST_TYPE' ), 'E', 'OFG', 13);
        ELSIF (constraint_name = 'OTRQ_SHAG_FK') THEN
          Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(13, 'This <p1> does not exist', 'رقم المشغل' ), 'E', 'OFG', 13);
        ELSIF (constraint_name = 'OTRQ_SDP_FK') THEN
          Des$Form_errors.PUSH('رمز الجمرك غير صحيح', 'E', 'OFG', 0);
        ELSIF (constraint_name = 'OTRQ_IMP_FK') THEN
          Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(13, 'This <p1> does not exist', 'رقــم مستورد,رمـــــز الجمرك' ), 'E', 'OFG', 13);
        ELSIF (constraint_name = 'OTRQ_BASR_FK') THEN
          Des$Form_errors.PUSH('رقم الطلب غير صحيح', 'E', 'OFG', 0);
        ELSE
          Des$Form_errors.PUSH(server_msg, 'I', 'OFG', 0);
        END IF;
        Des$Form_errors.RAISE_FAILURE;
      END IF;

      /* FK - Child record found */
      IF (server_err = 2292) THEN
        IF (err_code = 40510) THEN
          IF (constraint_name = 'OTI_OTRQ_FK') THEN
            Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists', 'BA_OUT_REQS','BA_OUT_ITEMS' ), 'E', 'OFG', 5);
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

#### BA_OUT_REQS · POST-QUERY

- Level: Block · Owner: `BA_OUT_REQS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 41 total / 36 active (non-blank, non-comment)
- Built-ins: NAME_IN, SET_BLOCK_PROPERTY, SET_RECORD_PROPERTY
- Program units (form): CG$SPSS4300_PROD_GLOBALS, CGFK$QRY_BA_OUT_REQS_OTRQ_BASR, CGFK$QRY_BA_OUT_REQS_OTRQ_SDP_
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.PUSH

```plsql
/* CGFK$QRY_LOOKUP_DATA */
/* Query lookup data for the foreign key(s) */
BEGIN
  IF (name_in('BA_OUT_REQS.PORT_CD') IS NOT NULL) THEN
    BEGIN
      CGFK$QRY_BA_OUT_REQS_OTRQ_SDP_(
        :BA_OUT_REQS.L_SDP_PORT_NAME    /* MOD: Value in Item :BA_OUT_REQS.L_SDP_PORT_NAME.                                                                                                                                                   */
       ,:BA_OUT_REQS.PORT_CD        );  /* IN : Value in Item :BA_OUT_REQS.PORT_CD.                                                                                                                                                           */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('رمز الجمرك غير صحيح', 'E', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
    SET_RECORD_PROPERTY(:SYSTEM.TRIGGER_RECORD, 'BA_OUT_REQS', STATUS ,                 QUERY_STATUS);
  END IF;
  IF (name_in('BA_OUT_REQS.PORT_CD') IS NOT NULL AND name_in('BA_OUT_REQS.STRG_REQ_NBR') IS NOT NULL AND name_in('BA_OUT_REQS.STRG_REQ_DT') IS NOT NULL) THEN
    BEGIN
      CGFK$QRY_BA_OUT_REQS_OTRQ_BASR(
        :BA_OUT_REQS.GOODS_ORIGIN_CD    /* MOD: Value in Item :BA_OUT_REQS.GOODS_ORIGIN_CD.                                                                                                                                                   */
       ,:BA_OUT_REQS.PORT_CD            /* IN : Value in Item :BA_OUT_REQS.PORT_CD.                                                                                                                                                           */
       ,:BA_OUT_REQS.STRG_REQ_DT        /* IN : Value in Item :BA_OUT_REQS.STRG_REQ_DT.                                                                                                                                                       */
       ,:BA_OUT_REQS.STRG_REQ_NBR   );  /* IN : Value in Item :BA_OUT_REQS.STRG_REQ_NBR.                                                                                                                                                      */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('رقم الطلب غير صحيح', 'E', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
    SET_RECORD_PROPERTY(:SYSTEM.TRIGGER_RECORD, 'BA_OUT_REQS', STATUS ,                 QUERY_STATUS);
  END IF;
END;

/* CGFK$RESET_BLOCK_WHERE_CLAUSE */
/* Resets block where clause */
BEGIN
  IF (CG$SPSS4300_PROD_GLOBALS.BA_OUT_REQS_WHERE <> 'first_time') THEN
    set_block_property('BA_OUT_REQS', DEFAULT_WHERE, CG$SPSS4300_PROD_GLOBALS.BA_OUT_REQS_WHERE);
    CG$SPSS4300_PROD_GLOBALS.BA_OUT_REQS_WHERE := 'first_time';
  END IF;
END;
```

#### BA_OUT_REQS · PRE-QUERY

- Level: Block · Owner: `BA_OUT_REQS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 67 total / 58 active (non-blank, non-comment)
- Built-ins: ERASE, FIND_BLOCK, GET_BLOCK_PROPERTY, NAME_IN, SET_BLOCK_PROPERTY
- Program units (form): CG$SPSS4300_PROD_GLOBALS
- Library / DB package calls: CG$SPSS4300_PROD_GLOBALS.BA_OUT_REQS_WHERE, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE

```plsql
BEGIN
 :GLOBAL.CURRENT_OUT_REC := 0;
 IF :GLOBAL.EXECUTE_QUERY_NOW = 1 THEN
  :GLOBAL.EXECUTE_QUERY_NOW := 0;
  :BA_OUT_REQS.PORT_CD := :GLOBAL.PORT_CD;
  :BA_OUT_REQS.OUT_REQ_NBR := :GLOBAL.OUT_REQ_NBR;
  :BA_OUT_REQS.OUT_REQ_DT := :GLOBAL.OUT_REQ_DT;
  ERASE('GLOBAL.PORT_CD');
  ERASE('GLOBAL.OUT_REQ_NBR');
  ERASE('GLOBAL.OUT_REQ_DT');
 END IF;
END;
/* CGFK$DEFAULT_WHERE */
/* Add restrictive query on FK items if value(s) entered in non-table items    */
/* and/or if there are items which may contain nulls as valid values.  Code to */
/* restrict the query is added to the default where clause of the block.       */
BEGIN
  DECLARE
    block_id   Block := find_block('BA_OUT_REQS');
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
    IF ( CG$SPSS4300_PROD_GLOBALS.BA_OUT_REQS_WHERE = 'first_time') THEN
      CG$SPSS4300_PROD_GLOBALS.BA_OUT_REQS_WHERE := get_block_property(block_id, DEFAULT_WHERE);
    END IF;
    def_where := CG$SPSS4300_PROD_GLOBALS.BA_OUT_REQS_WHERE;

    sub_where := NULL;
    r_string := NAME_IN('BA_OUT_REQS.L_SDP_PORT_NAME');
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

    set_block_property(block_id, DEFAULT_WHERE, def_where);

  EXCEPTION
    WHEN VALUE_ERROR THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(33, 'Query criteria too complex - simplify and re-query'), 'E', 'OFG', 33);
      Des$Form_errors.RAISE_FAILURE;
  END;
END;
```

#### BA_OUT_REQS · KEY-DELREC

- Level: Block · Owner: `BA_OUT_REQS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 35 total / 27 active (non-blank, non-comment)
- Built-ins: CLEAR_BLOCK, DELETE_RECORD, GO_BLOCK, COMMIT (DB)
- Program units (form): CGRI$CHK_BA_OUT_REQS
- Library / DB package calls: CG$CHK_PACKAGE_FAILURE, CGTE$OTHER_EXCEPTIONS

```plsql
/* CGRI$CHECK_ON_DELETE */
/* This checks that the user is allowed to delete the current row, */
/* prior to removing it,  according to any referential integrity   */
/* rules held in the database design.                              */
BEGIN
  BEGIN
    CGRI$CHK_BA_OUT_REQS(
      TRUE                        /* IN : Check FKs validated in BOTH (client/server)?                                                                                                                                                        */
     ,:BA_OUT_REQS.PORT_CD        /* IN : Item value                                                                                                                                                                                          */
     ,:BA_OUT_REQS.OUT_REQ_NBR    /* IN : Item value                                                                                                                                                                                          */
     ,:BA_OUT_REQS.OUT_REQ_DT );  /* IN : Item value                                                                                                                                                                                          */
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
 GO_BLOCK('BA_STRG_REQ_ITEMS');
 CLEAR_BLOCK;
 GO_BLOCK('BA_OUT_REQS');
END;
```

#### BA_OUT_REQS · KEY-HELP

- Level: Block · Owner: `BA_OUT_REQS` · Execution hierarchy: default (Override) · Fire in query: true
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

#### BA_OUT_REQS · ON-POPULATE-DETAILS

- Level: Block · Owner: `BA_OUT_REQS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 23 total / 21 active (non-blank, non-comment)
- Built-ins: FIND_RELATION, GET_BLOCK_PROPERTY, GET_RECORD_PROPERTY, GO_ITEM, RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: CGBS$.COORD_RELATION

```plsql
/* CGBS$MULTIPLE_MASTER_O_P_D */
/* query all detail blocks for the given master block */
DECLARE
  start_item CONSTANT VARCHAR2(61) := :SYSTEM.CURSOR_ITEM;
  start_level CONSTANT NUMBER := :SYSTEM.MESSAGE_LEVEL;
BEGIN
  IF ( get_record_property( get_block_property('BA_OUT_REQS', CURRENT_RECORD), 'BA_OUT_REQS', STATUS) IN ('NEW', 'INSERT')) THEN
    RETURN;
  END IF;
  :SYSTEM.MESSAGE_LEVEL := 5;
  IF (( get_record_property( get_block_property('BA_RPKG_RSLTD_ITEMS', CURRENT_RECORD), 'BA_RPKG_RSLTD_ITEMS', STATUS) IN ('CHANGED', 'QUERY'))
  ) THEN
    CGBS$.COORD_RELATION( find_relation( 'BA_OUT_REQS.CGFK$OTI_OTRQ_FK'), :GLOBAL.CG$QUERY_MODE);
  END IF;
  IF (:SYSTEM.CURSOR_ITEM != start_item) THEN
    go_item(start_item);
  END IF;
  :SYSTEM.MESSAGE_LEVEL := start_level;
EXCEPTION
  WHEN FORM_TRIGGER_FAILURE THEN
    :SYSTEM.MESSAGE_LEVEL := start_level;
    RAISE FORM_TRIGGER_FAILURE;
END;
```

#### BA_OUT_REQS · KEY-CLRBLK

- Level: Block · Owner: `BA_OUT_REQS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 7 total / 7 active (non-blank, non-comment)
- Built-ins: CLEAR_BLOCK, GO_BLOCK
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
 :GLOBAL.CURRENT_OUT_REC := 0;
 CLEAR_BLOCK(NO_VALIDATE);
 GO_BLOCK('BA_STRG_REQ_ITEMS');
 CLEAR_BLOCK(NO_VALIDATE);
 GO_BLOCK('BA_OUT_REQS');
END;
```

#### BA_OUT_REQS · POST-INSERT

- Level: Block · Owner: `BA_OUT_REQS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 13 total / 11 active (non-blank, non-comment)
- Built-ins: SET_ITEM_PROPERTY
- Program units (form): –
- Library / DB package calls: INTRFACE.MAKE_FIELD_ENTRABLE, TMPLT.ENABLE_FUN, TMPLT.ENB_DIS_FUN_BUT

```plsql
BEGIN
 intrface.Make_Field_Entrable('BA_OUT_REQS.OUT_REQ_NBR',FALSE);
 intrface.Make_Field_Entrable('BA_OUT_REQS.OUT_REQ_DT',FALSE);
 SET_ITEM_PROPERTY('BA_OUT_REQS.OUT_LOV_BUT',ENABLED,PROPERTY_FALSE);
 --intrface.Make_Field_Entrable('BA_OUT_REQS.STRG_REQ_NBR',FALSE);
 --SET_ITEM_PROPERTY('BA_OUT_REQS.STRG_LOV_BUT',ENABLED,PROPERTY_FALSE);
 TMPLT.ENABLE_FUN('OPEN_OUT_ITEMS');
 TMPLT.ENABLE_FUN('OPEN_IN_ITEMS');
 TMPLT.ENABLE_FUN('TRNFR2REVIEW');
 TMPLT.ENABLE_FUN('DEL_ALL');
 TMPLT.ENABLE_FUN('OUT_ALL');
 TMPLT.ENB_DIS_FUN_BUT;
END;
```

#### BA_OUT_REQS · PRE-DELETE

- Level: Block · Owner: `BA_OUT_REQS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 10 total / 10 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: ACTIVITY.ADD_ACTIVITY

```plsql
DECLARE
 ACTV_RET BOOLEAN;
 PKEY VARCHAR2(200);
BEGIN
 PKEY := :BA_OUT_REQS.PORT_CD || '!' || :BA_OUT_REQS.OUT_REQ_NBR || '!' || :BA_OUT_REQS.OUT_REQ_DT;
 ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,11,3,PKEY);
 IF ACTV_RET = FALSE THEN
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
END;
```

#### BA_OUT_REQS · PRE-INSERT

- Level: Block · Owner: `BA_OUT_REQS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 67 total / 53 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): CHK_AGNT_INV
- Library / DB package calls: ACTIVITY.ADD_ACTIVITY, HIJDATE.CUR_HIJ_DATE, REVENUE.GET_FISCAL_YEAR_START, STR.DISPALERT, STR.DISPARBMSG

```plsql
DECLARE
	 ACTV_RET BOOLEAN;
	 PKEY VARCHAR2(200);
	--
	TODAY  DATE;
	REQ_YEAR_DT DATE;
	ERROR_MSG VARCHAR2(1000);
BEGIN
 CHK_AGNT_INV ;--6209
	IF :BA_OUT_REQS.OUT_DIRECTION_CD = 1 AND :BA_OUT_REQS.IMPR_NBR IS NULL THEN
		--MESSAGE('أدخل رقم المستورد');
		--MESSAGE('أدخل رقم المستورد');
		STR.DISPARBMSG(18,191,'ERROR');
		RAISE FORM_TRIGGER_FAILURE;
	END IF;

	IF :OUT_DIRECTION_CD NOT IN (3) THEN
		 IF:BA_OUT_REQS.IMPR_NBR IS NULL AND :BA_OUT_REQS.OUT_OWNR_NM IS NULL THEN
		 STR.DISPARBMSG(18,192,'ERROR');
		 RAISE FORM_TRIGGER_FAILURE;
		 END IF;
	ELSE
		 :BA_OUT_REQS.OUT_OWNR_NM := '-';
	END IF;

	IF :BA_OUT_REQS.IMPR_NBR IS NOT NULL THEN
	  SELECT SUBSTR(ARBC_IMPR_NAME,1,100)--ARBC_IMPR_NAME
	  INTO :BA_OUT_REQS.OUT_OWNR_NM FROM IMPORTERS
	  WHERE PORT_CD = :BA_OUT_REQS.PORT_CD AND
      	  IMPR_NBR = :BA_OUT_REQS.IMPR_NBR;
	END IF;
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

	SELECT NVL(MAX(OUT_REQ_NBR),0)+1
	INTO :BA_OUT_REQS.OUT_REQ_NBR
	FROM BA_OUT_REQS
	WHERE PORT_CD = :PARAMETER.P_CURR_PORT_CD
	AND	TO_CHAR(OUT_REQ_DT, 'YYYY-MM-MI') >= TO_CHAR(REQ_YEAR_DT, 'YYYY-MM-MI');
	--
/*
	 SELECT SEA_BA_OUT_REQ.NEXTVAL INTO :BA_OUT_REQS.OUT_REQ_NBR FROM DUAL;
*/
IF :OUT_DIRECTION_CD IN (3) THEN
	 :BA_OUT_REQS.STRG_REQ_NBR := :BA_STRG_REQ_ITEMS.STRG_REQ_NBR;
	 :BA_OUT_REQS.STRG_REQ_DT  := :BA_STRG_REQ_ITEMS.STRG_REQ_DT;
END IF;

	 PKEY := :BA_OUT_REQS.PORT_CD || '!' || :BA_OUT_REQS.OUT_REQ_NBR || '!' || :BA_OUT_REQS.OUT_REQ_DT;
	 ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,11,1,PKEY);
	 IF ACTV_RET = FALSE THEN
		  RAISE FORM_TRIGGER_FAILURE;
	 END IF;

EXCEPTION
	WHEN NO_DATA_FOUND THEN
		:BA_OUT_REQS.OUT_REQ_NBR := 1;

END;
```

#### BA_OUT_REQS · PRE-UPDATE

- Level: Block · Owner: `BA_OUT_REQS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 33 total / 20 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: ACTIVITY.ADD_ACTIVITY, STR.DISPARBMSG

```plsql
DECLARE
 ACTV_RET BOOLEAN;
 PKEY VARCHAR2(200);
BEGIN
	IF :BA_OUT_REQS.OUT_DIRECTION_CD = 1 AND :BA_OUT_REQS.IMPR_NBR IS NULL THEN
		--MESSAGE('أدخل رقم المستورد');
		--MESSAGE('أدخل رقم المستورد');
		STR.DISPARBMSG(18,191,'ERROR');
		RAISE FORM_TRIGGER_FAILURE;
	END IF;
	IF :BA_OUT_REQS.IMPR_NBR IS NULL AND :BA_OUT_REQS.OUT_OWNR_NM IS NULL THEN
		--MESSAGE('أدخل المستفيد أو رقم المستورد');
		--MESSAGE('أدخل المستفيد أو رقم المستورد');
		STR.DISPARBMSG(18,192,'ERROR');
		RAISE FORM_TRIGGER_FAILURE;
	END IF;
/*	commint by A.HAssan 03-06-2006 *************************
IF :BA_OUT_REQS.IMPR_NBR IS NOT NULL THEN
	  SELECT ARBC_IMPR_NAME
	  INTO :BA_OUT_REQS.OUT_OWNR_NM FROM IMPORTERS
	  WHERE PORT_CD = :BA_OUT_REQS.PORT_CD AND
      	  IMPR_NBR = :BA_OUT_REQS.IMPR_NBR;
	END IF;
******************************************************************/

 IF :GLOBAL.FROM_EXEC_FUNS = 0 THEN
  PKEY := :BA_OUT_REQS.PORT_CD || '!' || :BA_OUT_REQS.OUT_REQ_NBR || '!' || :BA_OUT_REQS.OUT_REQ_DT;
  ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,11,2,PKEY);
  IF ACTV_RET = FALSE THEN
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
 END IF;
END;
```

#### BA_OUT_REQS · WHEN-NEW-RECORD-INSTANCE

- Level: Block · Owner: `BA_OUT_REQS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 126 total / 115 active (non-blank, non-comment)
- Built-ins: CLEAR_BLOCK, EXECUTE_QUERY, GET_ITEM_PROPERTY, GO_BLOCK, GO_ITEM, SET_ITEM_PROPERTY
- Program units (form): ADJ_FUNS, ENABLE_OUT_REQ, MAKE_ITEMS_REQUIRED, SET_OUT_ORDER_STATUS
- Library / DB package calls: INTRFACE.MAKE_FIELD_ENTRABLE

```plsql
DECLARE
 OUT_COUNT NUMBER;
 DLV_COUNT NUMBER;
 CURRENT_OUT_REQ VARCHAR2(255);
 MESSAGE_LEVEL NUMBER := :SYSTEM.MESSAGE_LEVEL;
 OUT_ITEM_EXISTS NUMBER := 0;
BEGIN
 IF :SYSTEM.RECORD_STATUS = 'NEW' THEN
  intrface.Make_Field_Entrable('BA_OUT_REQS.OUT_OWNR_NM',TRUE);
  intrface.Make_Field_Entrable('BA_OUT_REQS.IMPR_NBR',TRUE);
  SET_ITEM_PROPERTY('BA_OUT_REQS.IMPR_NBR_LOV_BUT',ENABLED,PROPERTY_TRUE);
  intrface.Make_Field_Entrable('BA_OUT_REQS.OUT_DIRECTION_CD',TRUE);
  SET_ITEM_PROPERTY('BA_OUT_REQS.OUT_OWNR_NM',REQUIRED,PROPERTY_FALSE);
  :BA_OUT_REQS.IMPR_NBR := 0;
  :BA_OUT_REQS.IMPR_NBR := NULL;
 END IF;
 IF :SYSTEM.RECORD_STATUS IN ('QUERY','CHANGED') THEN
  GO_ITEM('BA_OUT_REQS.REQ_RMRKS');
 END IF;
 CURRENT_OUT_REQ := :BA_OUT_REQS.PORT_CD || :BA_OUT_REQS.OUT_REQ_NBR || :BA_OUT_REQS.OUT_REQ_DT;
 IF CURRENT_OUT_REQ <> :GLOBAL.CURRENT_OUT_REC AND :SYSTEM.RECORD_STATUS = 'QUERY' THEN
  intrface.Make_Field_Entrable('BA_OUT_REQS.OUT_OWNR_NM',TRUE);
  intrface.Make_Field_Entrable('BA_OUT_REQS.IMPR_NBR',TRUE);
  SET_ITEM_PROPERTY('BA_OUT_REQS.IMPR_NBR_LOV_BUT',ENABLED,PROPERTY_TRUE);
  intrface.Make_Field_Entrable('BA_OUT_REQS.OUT_DIRECTION_CD',TRUE);
  IF :BA_OUT_REQS.IMPR_NBR IS NULL THEN
   :BA_OUT_REQS.IMPR_NBR := 0;
   :BA_OUT_REQS.IMPR_NBR := NULL;
  END IF;
  :SYSTEM.MESSAGE_LEVEL := 25;
  :GLOBAL.CURRENT_OUT_REC := CURRENT_OUT_REQ;
  SELECT COUNT(*) INTO OUT_ITEM_EXISTS FROM DUAL
  WHERE EXISTS (SELECT * FROM BA_OUT_ITEMS WHERE PORT_CD = :BA_OUT_REQS.PORT_CD
                AND OUT_REQ_NBR = :BA_OUT_REQS.OUT_REQ_NBR
                AND OUT_REQ_DT = :BA_OUT_REQS.OUT_REQ_DT);
  IF OUT_ITEM_EXISTS > 0 THEN
   GO_BLOCK('BA_STRG_REQ_ITEMS');
   EXECUTE_QUERY;
   GO_BLOCK('BA_OUT_ITEMS');
   EXECUTE_QUERY;
   GO_BLOCK('BA_OUT_ITEMS');
   EXECUTE_QUERY;
   GO_BLOCK('BA_OUT_REQS');
  ELSE
   GO_BLOCK('BA_STRG_REQ_ITEMS');
   CLEAR_BLOCK;
   GO_BLOCK('BA_OUT_REQS');
  END IF;
  SELECT COUNT(*) INTO DLV_COUNT FROM DUAL
  WHERE EXISTS
  (SELECT 1 FROM SEA_DLVY_ITEMS
  WHERE SEA_DLVY_ITEMS.PORT_CD = :BA_OUT_REQS.PORT_CD AND
        SEA_DLVY_ITEMS.EXIT_REQ_NBR = :BA_OUT_REQS.OUT_REQ_NBR AND
        SEA_DLVY_ITEMS.EXIT_REQ_DT = :BA_OUT_REQS.OUT_REQ_DT);
  IF DLV_COUNT > 0 THEN
   GO_ITEM('BA_OUT_REQS.REQ_RMRKS');
   IF GET_ITEM_PROPERTY('BA_OUT_REQS.OUT_OWNR_NM',ENABLED) = 'TRUE' THEN
    intrface.Make_Field_Entrable('BA_OUT_REQS.OUT_OWNR_NM',FALSE);
   END IF;
   IF GET_ITEM_PROPERTY('BA_OUT_REQS.IMPR_NBR',ENABLED) = 'TRUE' THEN
    intrface.Make_Field_Entrable('BA_OUT_REQS.IMPR_NBR',FALSE);
    SET_ITEM_PROPERTY('BA_OUT_REQS.IMPR_NBR_LOV_BUT',ENABLED,PROPERTY_FALSE);
   END IF;
   IF GET_ITEM_PROPERTY('BA_OUT_REQS.OUT_DIRECTION_CD',ENABLED) = 'TRUE' THEN
    intrface.Make_Field_Entrable('BA_OUT_REQS.OUT_DIRECTION_CD',FALSE);
   END IF;
  END IF;
  :SYSTEM.MESSAGE_LEVEL := MESSAGE_LEVEL;
 END IF;
 MAKE_ITEMS_REQUIRED(FALSE);
 IF :PARAMETER.P_CURR_PORT_CD IS NULL OR :PARAMETER.P_CURR_PORT_CD = '99' THEN
  intrface.Make_Field_Entrable('BA_OTU_REQS.PORT_CD',TRUE);
  GO_ITEM('BA_OUT_REQS.PORT_CD');
 ELSE
  IF :BA_OUT_REQS.PORT_CD IS NULL THEN
   :BA_OUT_REQS.PORT_CD := :PARAMETER.P_CURR_PORT_CD;
   SELECT PORT_NAME INTO :BA_OUT_REQS.L_SDP_PORT_NAME FROM SD_PORTS
   WHERE PORT_CD = :BA_OUT_REQS.PORT_CD;
  END IF;
  GO_ITEM('BA_OUT_REQS.OUT_REQ_NBR');
  intrface.Make_Field_Entrable('BA_OUT_REQS.PORT_CD',FALSE);
 END IF;
 /*SELECT COUNT(*) INTO OUT_COUNT FROM BA_OUT_ITEMS
 WHERE BA_OUT_ITEMS.PORT_CD = :BA_OUT_REQS.PORT_CD AND
       BA_OUT_ITEMS.STRG_REQ_NBR = :BA_OUT_REQS.STRG_REQ_NBR AND
       BA_OUT_ITEMS.STRG_REQ_DT = :BA_OUT_REQS.STRG_REQ_DT;
 IF OUT_COUNT > 0 THEN
  INTRFACE.MAKE_BLOCK_FULL_OPERATION('BA_OUT_REQS',TRUE,TRUE,FALSE);
 END IF;*/
 IF :SYSTEM.RECORD_STATUS IN ('NEW','INSERT') THEN
  --ENABLE_STRG_REQ(TRUE);
  ENABLE_OUT_REQ(TRUE);
  GO_ITEM('BA_OUT_REQS.OUT_REQ_NBR');
 ELSE
  ENABLE_OUT_REQ(FALSE);
  --ENABLE_STRG_REQ(FALSE);
 END IF;
 --SHOW_BUTTONS;
 ADJ_FUNS;
 SET_OUT_ORDER_STATUS;
 MAKE_ITEMS_REQUIRED(TRUE);
EXCEPTION
 WHEN NO_DATA_FOUND THEN NULL;
END;

 IF :OUT_DIRECTION_CD IN (3)THEN
 	if :REQ_STA_CD = 1 then
 		INTRFACE.MAKE_FIELD_ENTRABLE('BA_OUT_REQS.MFST_NBR', true);
		INTRFACE.MAKE_FIELD_ENTRABLE('BA_OUT_REQS.MFST_TYPE', FALSE);
		INTRFACE.MAKE_FIELD_ENTRABLE('BA_OUT_REQS.MFST_DT', FALSE);
		INTRFACE.MAKE_FIELD_ENTRABLE('BA_OUT_REQS.BL_SEQ', true);
		INTRFACE.MAKE_FIELD_ENTRABLE('BA_OUT_ITEMS.VSSL_ITEM_SEQ', true);
 	else
 		INTRFACE.MAKE_FIELD_ENTRABLE('BA_OUT_REQS.MFST_NBR', FALSE);
		INTRFACE.MAKE_FIELD_ENTRABLE('BA_OUT_REQS.MFST_TYPE', FALSE);
		INTRFACE.MAKE_FIELD_ENTRABLE('BA_OUT_REQS.MFST_DT', FALSE);
		INTRFACE.MAKE_FIELD_ENTRABLE('BA_OUT_REQS.BL_SEQ', FALSE);
		INTRFACE.MAKE_FIELD_ENTRABLE('BA_OUT_ITEMS.VSSL_ITEM_SEQ', FALSE);
 	end if;
 else
 		INTRFACE.MAKE_FIELD_ENTRABLE('BA_OUT_REQS.MFST_NBR', FALSE);
		INTRFACE.MAKE_FIELD_ENTRABLE('BA_OUT_REQS.MFST_TYPE', FALSE);
		INTRFACE.MAKE_FIELD_ENTRABLE('BA_OUT_REQS.MFST_DT', FALSE);
		INTRFACE.MAKE_FIELD_ENTRABLE('BA_OUT_REQS.BL_SEQ', FALSE);
		INTRFACE.MAKE_FIELD_ENTRABLE('BA_OUT_ITEMS.VSSL_ITEM_SEQ', FALSE);
 END IF;
```

#### BA_STRG_REQ_ITEMS · ON-ERROR

- Level: Block · Owner: `BA_STRG_REQ_ITEMS` · Execution hierarchy: default (Override)
- Lines: 104 total / 82 active (non-blank, non-comment)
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
          Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(13, 'This <p1> does not exist', 'تاريخ المانفيست,نوع مانفست الباخرة,المسلسل بالبول' ), 'E', 'OFG', 13);
        ELSIF (constraint_name = 'SRI_TS_FK') THEN
          Des$Form_errors.PUSH('مسلسل ارسالية منقولة غير صحيح', 'E', 'OFG', 0);
        ELSIF (constraint_name = 'SRI_SGT_FK') THEN
          Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(13, 'This <p1> does not exist', 'رمز نوع البضاعة' ), 'E', 'OFG', 13);
        ELSIF (constraint_name = 'SRI_REPRQ_FK') THEN
          Des$Form_errors.PUSH('رقم الطلب غير صحيح', 'E', 'OFG', 0);
        ELSIF (constraint_name = 'SRI_PT_FK') THEN
          Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(13, 'This <p1> does not exist', 'الوحدة' ), 'E', 'OFG', 13);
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
- Lines: 45 total / 40 active (non-blank, non-comment)
- Built-ins: NAME_IN, SET_BLOCK_PROPERTY, SET_RECORD_PROPERTY
- Program units (form): CG$SPSS4300_PROD_GLOBALS, CGFK$QRY_BA_STRG_REQ_ITEMS_2, CGFK$QRY_BA_STRG_REQ_ITEMS_SRI
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, INTRFACE.MAKE_FIELD_ENTRABLE

```plsql
BEGIN
 INTRFACE.MAKE_FIELD_ENTRABLE('BA_STRG_REQ_ITEMS.L_BSC_CNTNR_MRK',FALSE);
END;
/* CGFK$QRY_LOOKUP_DATA_MODIFIED */
/* Query lookup data for the foreign key(s) */
BEGIN
  IF (name_in('BA_STRG_REQ_ITEMS.PKG_TYPE_CD') IS NOT NULL) THEN
    BEGIN
      CGFK$QRY_BA_STRG_REQ_ITEMS_SRI(
        :BA_STRG_REQ_ITEMS.STRD_PT_PKG_TYPE_DESC    /* MOD: Value in Item :BA_STRG_REQ_ITEMS.STRD_PT_PKG_TYPE_DESC.                                                                                                                           */
       ,:BA_STRG_REQ_ITEMS.PKG_TYPE_CD          );  /* IN : Value in Item :BA_STRG_REQ_ITEMS.PKG_TYPE_CD.                                                                                                                                     */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(13, 'This <p1> does not exist', 'الوحدة' ), 'E', 'OFG', 13);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
    SET_RECORD_PROPERTY(:SYSTEM.TRIGGER_RECORD, 'BA_STRG_REQ_ITEMS', STATUS ,                 QUERY_STATUS);
  END IF;
  IF (name_in('BA_STRG_REQ_ITEMS.STRG_REQ_NBR') IS NOT NULL AND name_in('BA_STRG_REQ_ITEMS.STRG_REQ_DT') IS NOT NULL AND name_in('BA_STRG_REQ_ITEMS.PORT_CD') IS NOT NULL AND name_in('BA_STRG_REQ_ITEMS.STRD_CNTNR_SEQ') IS NOT NULL) THEN
    BEGIN
      CGFK$QRY_BA_STRG_REQ_ITEMS_2(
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
  IF (CG$SPSS4300_PROD_GLOBALS.BA_STRG_REQ_ITEMS_WHERE <> 'first_time') THEN
    set_block_property('BA_STRG_REQ_ITEMS', DEFAULT_WHERE, CG$SPSS4300_PROD_GLOBALS.BA_STRG_REQ_ITEMS_WHERE);
    CG$SPSS4300_PROD_GLOBALS.BA_STRG_REQ_ITEMS_WHERE := 'first_time';
  END IF;
END;
```

#### BA_STRG_REQ_ITEMS · PRE-QUERY

- Level: Block · Owner: `BA_STRG_REQ_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 105 total / 91 active (non-blank, non-comment)
- Built-ins: FIND_BLOCK, GET_BLOCK_PROPERTY, NAME_IN, SET_BLOCK_PROPERTY
- Program units (form): CG$SPSS4300_PROD_GLOBALS, CGSF$CLR_BA_STRG_REQ_ITEMS_SRI
- Library / DB package calls: CG$SPSS4300_PROD_GLOBALS.BA_STRG_REQ_ITEMS_WHERE, CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE

```plsql
/* CGFK$PQ_CLR_DEPS_OVF */
/* Clear dependent items, if this item is null. */
BEGIN
  IF (name_in('BA_STRG_REQ_ITEMS.L_BSC_CNTNR_MRK') IS NULL) THEN
    BEGIN
      CGSF$CLR_BA_STRG_REQ_ITEMS_SRI;
    EXCEPTION
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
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
    IF ( CG$SPSS4300_PROD_GLOBALS.BA_STRG_REQ_ITEMS_WHERE = 'first_time') THEN
      CG$SPSS4300_PROD_GLOBALS.BA_STRG_REQ_ITEMS_WHERE := get_block_property(block_id, DEFAULT_WHERE);
    END IF;
    def_where := CG$SPSS4300_PROD_GLOBALS.BA_STRG_REQ_ITEMS_WHERE;

    sub_where := NULL;
    r_string := NAME_IN('BA_STRG_REQ_ITEMS.STRD_PT_PKG_TYPE_DESC');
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
      def_where := add_and( def_where ) || '((nvl(to_char(STRD_CNTNR_SEQ), ''CG$NULL''), STRG_REQ_NBR, PORT_CD, nvl(to_char(STRG_REQ_DT), ''CG$NULL'')) IN '||'(SELECT nvl(to_char(STRD_CNTNR_SEQ), ''CG$NULL''), STRG_REQ_NBR, PORT_CD,
          nvl(to_char(STRG_REQ_DT), ''CG$NULL'') '||'FROM BA_STRG_CNTNRS WHERE '|| sub_where || '))';
    END IF;

    set_block_property(block_id, DEFAULT_WHERE, def_where);

  EXCEPTION
    WHEN VALUE_ERROR THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(33, 'Query criteria too complex - simplify and re-query'), 'E', 'OFG', 33);
      Des$Form_errors.RAISE_FAILURE;
  END;
END;

BEGIN
 IF :GLOBAL.EXEC_QUERY_NOW = 1 THEN
  :BA_STRG_REQ_ITEMS.PORT_CD := :BA_OUT_REQS.PORT_CD;
  :BA_STRG_REQ_ITEMS.STRG_REQ_NBR := :GLOBAL.STRG_REQ_NBR;
  :BA_STRG_REQ_ITEMS.STRG_REQ_DT := :GLOBAL.STRG_REQ_DT;
  :BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ := :GLOBAL.STRD_ITEM_SEQ;
  :GLOBAL.STRG_REQ_NBR := 0;
  :GLOBAL.STRG_REQ_DT := TO_DATE('1/1/1000','DD/MM/YYYY');
  :GLOBAL.STRD_ITEM_SEQ := 0;
  :GLOBAL.EXEC_QUERY_NOW := 0;
  SET_BLOCK_PROPERTY('BA_STRG_REQ_ITEMS',DEFAULT_WHERE,'');
 ELSE
  SET_BLOCK_PROPERTY('BA_STRG_REQ_ITEMS',DEFAULT_WHERE,'EXISTS (SELECT 1 FROM BA_OUT_ITEMS WHERE PORT_CD = :BA_OUT_REQS.PORT_CD AND OUT_REQ_NBR = :BA_OUT_REQS.OUT_REQ_NBR AND OUT_REQ_DT = :BA_OUT_REQS.OUT_REQ_DT AND PORT_CD =
BA_STRG_REQ_ITEMS.PORT_CD AND STRG_REQ_NBR = BA_STRG_REQ_ITEMS.STRG_REQ_NBR AND STRG_REQ_DT = BA_STRG_REQ_ITEMS.STRG_REQ_DT AND STRD_ITEM_SEQ = BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ)');
 END IF;
END;
```

#### BA_STRG_REQ_ITEMS · KEY-HELP

- Level: Block · Owner: `BA_STRG_REQ_ITEMS` · Execution hierarchy: default (Override) · Fire in query: true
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

#### BA_STRG_REQ_ITEMS · KEY-CLRBLK

- Level: Block · Owner: `BA_STRG_REQ_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 8 total / 8 active (non-blank, non-comment)
- Built-ins: CLEAR_BLOCK, GO_BLOCK
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
 IF :SYSTEM.RECORD_STATUS IN ('QUERY','CHANGED') THEN
  GO_BLOCK('BA_OUT_ITEMS');
  CLEAR_BLOCK(NO_VALIDATE);
  GO_BLOCK('BA_STRG_REQ_ITEMS');
 END IF;
 CLEAR_BLOCK(NO_VALIDATE);
END;
```

#### BA_STRG_REQ_ITEMS · WHEN-NEW-RECORD-INSTANCE

- Level: Block · Owner: `BA_STRG_REQ_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 24 total / 24 active (non-blank, non-comment)
- Built-ins: CLEAR_BLOCK, EXECUTE_QUERY, GO_BLOCK
- Program units (form): –
- Library / DB package calls: INTRFACE.MAKE_FIELD_ENTRABLE

```plsql
DECLARE
 MESSAGE_LEVEL NUMBER := :SYSTEM.MESSAGE_LEVEL;
BEGIN
 IF :SYSTEM.RECORD_STATUS = 'NEW' THEN
 	:GLOBAL.STRG_REQ := -1;
  IF :GLOBAL.QUERY_AGAIN = 'YES' THEN
   :GLOBAL.QUERY_AGAIN := 'NO';
   GO_BLOCK('BA_OUT_ITEMS');
   CLEAR_BLOCK(NO_VALIDATE);
   GO_BLOCK('BA_STRG_REQ_ITEMS');
  ELSE
   :GLOBAL.QUERY_AGAIN := 'YES';
  END IF;
 END IF;
 IF :GLOBAL.STRG_REQ <> :BA_STRG_REQ_ITEMS.ROWID AND :SYSTEM.RECORD_STATUS NOT IN ('NEW','INSERT') THEN
  :GLOBAL.STRG_REQ := :BA_STRG_REQ_ITEMS.ROWID;
  GO_BLOCK('BA_OUT_ITEMS');
  :SYSTEM.MESSAGE_LEVEL := 25;
  EXECUTE_QUERY;
  :SYSTEM.MESSAGE_LEVEL := MESSAGE_LEVEL;
  GO_BLOCK('BA_STRG_REQ_ITEMS');
  INTRFACE.MAKE_FIELD_ENTRABLE('BA_STRG_REQ_ITEMS.L_BSC_CNTNR_MRK',FALSE);
 END IF;
END;
```

#### BA_RPKG_RSLTD_ITEMS · POST-QUERY

- Level: Block · Owner: `BA_RPKG_RSLTD_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 26 total / 21 active (non-blank, non-comment)
- Built-ins: NAME_IN, SET_BLOCK_PROPERTY, SET_RECORD_PROPERTY
- Program units (form): CG$SPSS4300_PROD_GLOBALS, CGFK$QRY_BA_RPKG_RSLTD_ITEMS_R
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.PUSH

```plsql
/* CGFK$QRY_LOOKUP_DATA */
/* Query lookup data for the foreign key(s) */
BEGIN
  IF (name_in('BA_RPKG_RSLTD_ITEMS.PKG_TYPE_CD') IS NOT NULL) THEN
    BEGIN
      CGFK$QRY_BA_RPKG_RSLTD_ITEMS_R(
        :BA_RPKG_RSLTD_ITEMS.RPKG_PT_PKG_TYPE_DESC    /* MOD: Value in Item :BA_RPKG_RSLTD_ITEMS.RPKG_PT_PKG_TYPE_DESC.                                                                                                                       */
       ,:BA_RPKG_RSLTD_ITEMS.PKG_TYPE_CD          );  /* IN : Value in Item :BA_RPKG_RSLTD_ITEMS.PKG_TYPE_CD.                                                                                                                                 */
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
  IF (CG$SPSS4300_PROD_GLOBALS.BA_RPKG_RSLTD_ITEMS_WHERE <> 'first_time') THEN
    set_block_property('BA_RPKG_RSLTD_ITEMS', DEFAULT_WHERE, CG$SPSS4300_PROD_GLOBALS.BA_RPKG_RSLTD_ITEMS_WHERE);
    CG$SPSS4300_PROD_GLOBALS.BA_RPKG_RSLTD_ITEMS_WHERE := 'first_time';
  END IF;
END;
```

#### BA_RPKG_RSLTD_ITEMS · PRE-QUERY

- Level: Block · Owner: `BA_RPKG_RSLTD_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 55 total / 46 active (non-blank, non-comment)
- Built-ins: FIND_BLOCK, GET_BLOCK_PROPERTY, NAME_IN, SET_BLOCK_PROPERTY
- Program units (form): CG$SPSS4300_PROD_GLOBALS
- Library / DB package calls: CG$SPSS4300_PROD_GLOBALS.BA_RPKG_RSLTD_ITEMS_WHERE, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE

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
    IF ( CG$SPSS4300_PROD_GLOBALS.BA_RPKG_RSLTD_ITEMS_WHERE = 'first_time') THEN
      CG$SPSS4300_PROD_GLOBALS.BA_RPKG_RSLTD_ITEMS_WHERE := get_block_property(block_id, DEFAULT_WHERE);
    END IF;
    def_where := CG$SPSS4300_PROD_GLOBALS.BA_RPKG_RSLTD_ITEMS_WHERE;

    sub_where := NULL;
    r_string := NAME_IN('BA_RPKG_RSLTD_ITEMS.RPKG_PT_PKG_TYPE_DESC');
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

#### BA_RPKG_RSLTD_ITEMS · ON-ERROR

- Level: Block · Owner: `BA_RPKG_RSLTD_ITEMS` · Execution hierarchy: default (Override) · Fire in query: true
- Lines: 76 total / 54 active (non-blank, non-comment)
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
        IF (constraint_name = 'RRI_PT_FK') THEN
          Des$Form_errors.PUSH('رمز غير صحيح', 'E', 'OFG', 0);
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

#### BA_RPKG_RSLTD_ITEMS · ON-POPULATE-DETAILS

- Level: Block · Owner: `BA_RPKG_RSLTD_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 23 total / 21 active (non-blank, non-comment)
- Built-ins: FIND_RELATION, GET_BLOCK_PROPERTY, GET_RECORD_PROPERTY, GO_ITEM, RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: CGBS$.COORD_RELATION

```plsql
/* CGBS$MULTIPLE_MASTER_O_P_D */
/* query all detail blocks for the given master block */
DECLARE
  start_item CONSTANT VARCHAR2(61) := :SYSTEM.CURSOR_ITEM;
  start_level CONSTANT NUMBER := :SYSTEM.MESSAGE_LEVEL;
BEGIN
  IF ( get_record_property( get_block_property('BA_RPKG_RSLTD_ITEMS', CURRENT_RECORD), 'BA_RPKG_RSLTD_ITEMS', STATUS) IN ('NEW', 'INSERT')) THEN
    RETURN;
  END IF;
  :SYSTEM.MESSAGE_LEVEL := 5;
  IF (( get_record_property( get_block_property('BA_OUT_REQS', CURRENT_RECORD), 'BA_OUT_REQS', STATUS) IN ('CHANGED', 'QUERY'))
  ) THEN
    CGBS$.COORD_RELATION( find_relation( 'BA_RPKG_RSLTD_ITEMS.CGFK$OTI_RRI_FK'), :GLOBAL.CG$QUERY_MODE);
  END IF;
  IF (:SYSTEM.CURSOR_ITEM != start_item) THEN
    go_item(start_item);
  END IF;
  :SYSTEM.MESSAGE_LEVEL := start_level;
EXCEPTION
  WHEN FORM_TRIGGER_FAILURE THEN
    :SYSTEM.MESSAGE_LEVEL := start_level;
    RAISE FORM_TRIGGER_FAILURE;
END;
```

#### BA_RPKG_RSLTD_ITEMS · WHEN-NEW-RECORD-INSTANCE

- Level: Block · Owner: `BA_RPKG_RSLTD_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 15 total / 15 active (non-blank, non-comment)
- Built-ins: EXECUTE_QUERY, GO_RECORD
- Program units (form): –
- Library / DB package calls: –

```plsql
DECLARE
 CUR_RECORD NUMBER;
BEGIN
 IF :GLOBAL.REPKG_REC <> :SYSTEM.CURSOR_RECORD THEN
  IF :GLOBAL.QUERY_AGAIN = 'YES' THEN
   CUR_RECORD := :SYSTEM.CURSOR_RECORD;
   EXECUTE_QUERY(NO_VALIDATE);
   :GLOBAL.QUERY_AGAIN := 'NO';
   GO_RECORD(CUR_RECORD);
  ELSE
   :GLOBAL.QUERY_AGAIN := 'YES';
   :GLOBAL.REPKG_REC := :SYSTEM.CURSOR_RECORD;
  END IF;
 END IF;
END;
```

#### BA_OUT_ITEMS · PRE-INSERT

- Level: Block · Owner: `BA_OUT_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 36 total / 30 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: STR.DISPALERT

```plsql
BEGIN
NULL;
END;
/* CGSP$DERIVE_SEQ_MODIFIED */
/* Derive the next sequence within parent, by performing query on base table */
BEGIN
NULL;
END;

-- --> 11/11/2010 AHMED A-MONIM  ASSIGN QTY, WGT
BEGIN
IF :BA_OUT_ITEMS.OUT_PKGS_QTY IS NULL OR :BA_OUT_ITEMS.OUT_PKGS_QTY = 0 THEN
	   STR.DISPALERT('يجب إدخال الكمية المخرجة','ERROR');
   RAISE FORM_TRIGGER_FAILURE;
END IF;

IF :BA_OUT_ITEMS.OUT_PKGS_WGT IS NULL OR :BA_OUT_ITEMS.OUT_PKGS_WGT = 0 THEN
	   STR.DISPALERT('يجب إدخال الوزن المخرج','ERROR');
   RAISE FORM_TRIGGER_FAILURE;
END IF;
END;
-- --< 11/11/2010 AHMED A-MONIM  ASSIGN QTY, WGT
DECLARE
 OUT_ITEM_COUNT NUMBER;
BEGIN
 SELECT COUNT(*) INTO OUT_ITEM_COUNT FROM BA_OUT_ITEMS
 WHERE PORT_CD = :BA_OUT_REQS.PORT_CD AND OUT_REQ_NBR = :BA_OUT_REQS.OUT_REQ_NBR
 AND OUT_REQ_DT = :BA_OUT_REQS.OUT_REQ_DT;
 IF OUT_ITEM_COUNT = 0 THEN
  :BA_OUT_ITEMS.OUT_ITEM_SEQ := 1;
 ELSE
  SELECT MAX(OUT_ITEM_SEQ) + 1 INTO :BA_OUT_ITEMS.OUT_ITEM_SEQ FROM BA_OUT_ITEMS
  WHERE PORT_CD = :BA_OUT_REQS.PORT_CD AND OUT_REQ_NBR = :BA_OUT_REQS.OUT_REQ_NBR
  AND OUT_REQ_DT = :BA_OUT_REQS.OUT_REQ_DT;
 END IF;
END;
```

#### BA_OUT_ITEMS · KEY-DELREC

- Level: Block · Owner: `BA_OUT_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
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

#### BA_OUT_ITEMS · ON-ERROR

- Level: Block · Owner: `BA_OUT_ITEMS` · Execution hierarchy: default (Override) · Fire in query: true
- Lines: 88 total / 66 active (non-blank, non-comment)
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
        IF (constraint_name = 'OTI_SRI_FK') THEN
          Des$Form_errors.PUSH('مسلسل صنف التخزين غير صحيح', 'E', 'OFG', 0);
        ELSIF (constraint_name = 'OTI_RRI_FK') THEN
          Des$Form_errors.PUSH('مسلسل صنف اعادة التغليف غير صحيح', 'E', 'OFG', 0);
        ELSIF (constraint_name = 'OTI_OTRQ_FK') THEN
          Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(13, 'This <p1> does not exist', 'جمرك التسجيل,رقم طلب الأخراج,تاريخ الطلب' ), 'E', 'OFG', 13);
        ELSE
          Des$Form_errors.PUSH(server_msg, 'I', 'OFG', 0);
        END IF;
        Des$Form_errors.RAISE_FAILURE;
      END IF;

      /* FK - Child record found */
      IF (server_err = 2292) THEN
        IF (err_code = 40510) THEN
          IF (constraint_name = 'BINTRIES_OTI_FK') THEN
            Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists', 'BA_OUT_ITEMS','BL_ITEM_ENTRIES' ), 'E', 'OFG', 5);
          ELSIF (constraint_name = 'SDI_OTI_FK') THEN
            Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists', 'BA_OUT_ITEMS','SEA_DLVY_ITEMS' ), 'E', 'OFG', 5);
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
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(35, 'Query of <p1> must be in context of <p2>', 'أصناف طلب اخراج من الايداع','أصناف ناتجة عن التغليف بالايداع, طلب اخراج' ), 'E', 'OFG', 35);
      Des$Form_errors.RAISE_FAILURE;
    ELSIF (err_code = 41106) THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(36, 'Insert of <p1> must be in context of <p2>', 'أصناف طلب اخراج من الايداع','أصناف ناتجة عن التغليف بالايداع, طلب اخرا' ), 'E', 'OFG', 36);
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

#### BA_OUT_ITEMS · KEY-HELP

- Level: Block · Owner: `BA_OUT_ITEMS` · Execution hierarchy: default (Override) · Fire in query: true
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

#### BA_OUT_ITEMS · KEY-CLRBLK

- Level: Block · Owner: `BA_OUT_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 16 total / 16 active (non-blank, non-comment)
- Built-ins: CLEAR_BLOCK, EXECUTE_QUERY, GO_BLOCK
- Program units (form): –
- Library / DB package calls: –

```plsql
DECLARE
 NAV_BLOCK VARCHAR2(30);
BEGIN
 IF :GLOBAL.QTY_ITEM = 'BA_RPKG_RSLTD_ITEMS.RSLTD_QTY_BALC' THEN
  NAV_BLOCK := 'BA_RPKG_RSLTD_ITEMS';
 ELSE
  :GLOBAL.STRG_REQ_NBR := :BA_STRG_REQ_ITEMS.STRG_REQ_NBR;
  :GLOBAL.STRG_REQ_DT := :BA_STRG_REQ_ITEMS.STRG_REQ_DT;
  :GLOBAL.STRD_ITEM_SEQ := :BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ;
  NAV_BLOCK := 'BA_STRG_REQ_ITEMS';
 END IF;
 GO_BLOCK('BA_OUT_ITEMS');
 CLEAR_BLOCK;
 GO_BLOCK(NAV_BLOCK);
 EXECUTE_QUERY(NO_VALIDATE);
END;
```

#### BA_OUT_ITEMS · PRE-BLOCK

- Level: Block · Owner: `BA_OUT_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 27 total / 21 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: –

```plsql
DECLARE
 REPKG_REQ_STA_CD NUMBER;
BEGIN
 IF :BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ IS NULL AND :GLOBAL.QUERY_AGAIN = 'YES' THEN
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
 SELECT REQ_STA_CD INTO REPKG_REQ_STA_CD FROM BA_REPKG_REQS,BA_STRG_REQ_ITEMS
 WHERE BA_STRG_REQ_ITEMS.PORT_CD = BA_REPKG_REQS.PORT_CD AND
       BA_STRG_REQ_ITEMS.REPKG_REQ_NBR = BA_REPKG_REQS.REPKG_REQ_NBR AND
       BA_STRG_REQ_ITEMS.REPKG_REQ_DT = BA_REPKG_REQS.REPKG_REQ_DT AND
       BA_STRG_REQ_ITEMS.PORT_CD = :BA_OUT_REQS.PORT_CD AND
       BA_STRG_REQ_ITEMS.STRG_REQ_NBR = :BA_STRG_REQ_ITEMS.STRG_REQ_NBR AND
       BA_STRG_REQ_ITEMS.STRG_REQ_DT = :BA_STRG_REQ_ITEMS.STRG_REQ_DT AND
       BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ = :BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ;
 /*IF REPKG_REQ_STA_CD IS NOT NULL AND REPKG_REQ_STA_CD <> 4 THEN
  --MESSAGE('لا يمكن إخراج صنف تخزين عليه طلب إعادة تغليف لم يتم قبوله بعد');
  --MESSAGE('لا يمكن إخراج صنف تخزين عليه طلب إعادة تغليف لم يتم قبوله بعد');
  STR.DISPARBMSG(18,355,'ERROR');
  RAISE FORM_TRIGGER_FAILURE;
 END IF;*/
 :GLOBAL.QTY_ITEM := 'BA_RPKG_RSLTD_ITEMS.RSLTD_QTY_BALC';
 :GLOBAL.WGT_ITEM := 'BA_RPKG_RSLTD_ITEMS.RSLTD_WGT_BALC';
EXCEPTION
 WHEN NO_DATA_FOUND THEN
  :GLOBAL.QTY_ITEM := 'BA_STRG_REQ_ITEMS.PKGS_QTY_BALC';
  :GLOBAL.WGT_ITEM := 'BA_STRG_REQ_ITEMS.PKGS_WGT_BALC';
END;
```

#### BA_OUT_ITEMS · WHEN-NEW-RECORD-INSTANCE

- Level: Block · Owner: `BA_OUT_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 95 total / 95 active (non-blank, non-comment)
- Built-ins: GET_BLOCK_PROPERTY, GET_RECORD_PROPERTY, SET_RECORD_PROPERTY
- Program units (form): –
- Library / DB package calls: INTRFACE.MAKE_BLOCK_FULL_OPERATION, INTRFACE.MAKE_BLOCK_QUERY_ONLY, VB.BL_SEQ, VBI.ITEM_SEQ

```plsql
DECLARE
 DLV_COUNT NUMBER;
 RECORD_STATUS VARCHAR2(20);
 BL_EDI_STA_CD NUMBER;
 TRNSHP_COUNT NUMBER;
 TRNST_COUNT NUMBER;
BEGIN
 IF :GLOBAL.OUT_ITEMS_QUERY_ONLY = 'Y' THEN
  RETURN;
 END IF;
 INTRFACE.MAKE_BLOCK_FULL_OPERATION('BA_OUT_ITEMS',TRUE,TRUE,TRUE);
 BEGIN
  SELECT NVL(EDI_STA_CD,1) INTO BL_EDI_STA_CD
  FROM BA_STRG_REQ_ITEMS BSRI,VSSL_BLS VB
  WHERE BSRI.PORT_CD = :BA_OUT_ITEMS.PORT_CD
  AND BSRI.STRG_REQ_NBR = :BA_OUT_ITEMS.STRG_REQ_NBR
  AND BSRI.STRG_REQ_DT = :BA_OUT_ITEMS.STRG_REQ_DT
  AND BSRI.STRD_ITEM_SEQ = :BA_OUT_ITEMS.STRD_ITEM_SEQ
  AND BSRI.PORT_CD = VB.PORT_CD AND BSRI.MFST_TYPE = VB.MFST_TYPE
  AND BSRI.MFST_NBR = VB.MFST_NBR AND BSRI.MFST_DT = VB.MFST_DT
  AND BSRI.BL_SEQ = VB.BL_SEQ;
  IF BL_EDI_STA_CD = 4 THEN
   INTRFACE.MAKE_BLOCK_QUERY_ONLY('BA_OUT_ITEMS');
   RETURN;
  END IF;
 EXCEPTION
  WHEN NO_DATA_FOUND THEN
   NULL;
 END;
 IF :SYSTEM.RECORD_STATUS <> 'NEW' THEN
  SELECT COUNT(*) INTO DLV_COUNT FROM SEA_DLVY_ITEMS
  WHERE SEA_DLVY_ITEMS.PORT_CD = :BA_OUT_ITEMS.PORT_CD AND
        SEA_DLVY_ITEMS.EXIT_REQ_NBR = :BA_OUT_ITEMS.OUT_REQ_NBR AND
        SEA_DLVY_ITEMS.EXIT_REQ_DT = :BA_OUT_ITEMS.OUT_REQ_DT AND
        SEA_DLVY_ITEMS.OUT_ITEM_SEQ = :BA_OUT_ITEMS.OUT_ITEM_SEQ;
  IF :BA_OUT_REQS.OUT_DIRECTION_CD = 4 THEN
   SELECT COUNT(*) INTO TRNSHP_COUNT
   FROM TRANSHP_ITEMS TRI,VSSL_BL_ITEMS VBI,BA_STRG_REQ_ITEMS BSRI
   WHERE BSRI.PORT_CD = :BA_OUT_ITEMS.PORT_CD
   AND BSRI.STRG_REQ_NBR = :BA_OUT_ITEMS.STRG_REQ_NBR
   AND BSRI.STRG_REQ_DT = :BA_OUT_ITEMS.STRG_REQ_DT
   AND BSRI.STRD_ITEM_SEQ = :BA_OUT_ITEMS.STRD_ITEM_SEQ
   AND BSRI.PORT_CD = VBI.PORT_CD AND BSRI.MFST_TYPE = VBI.MFST_TYPE
   AND BSRI.MFST_NBR = VBI.MFST_NBR AND BSRI.MFST_DT = VBI.MFST_DT
   AND BSRI.BL_SEQ = VBI.BL_SEQ AND BSRI.BL_ITEM_SEQ = VBI.ITEM_SEQ
   AND TRI.PORT_CD = VBI.PORT_CD AND TRI.MFST_TYPE = VBI.MFST_TYPE
   AND TRI.MFST_NBR = VBI.MFST_NBR AND TRI.MFST_DT = VBI.MFST_DT
   AND TRI.BL_SEQ = VBI.BL_SEQ AND TRI.ITEM_SEQ = VBI.ITEM_SEQ;
  ELSIF :BA_OUT_REQS.OUT_DIRECTION_CD = 6 THEN
   SELECT COUNT(*) INTO TRNST_COUNT
   FROM TRNST_SHPMNTS TRS,VSSL_BL_ITEMS VBI,BA_STRG_REQ_ITEMS BSRI
   WHERE BSRI.PORT_CD = :BA_OUT_ITEMS.PORT_CD
   AND BSRI.STRG_REQ_NBR = :BA_OUT_ITEMS.STRG_REQ_NBR
   AND BSRI.STRG_REQ_DT = :BA_OUT_ITEMS.STRG_REQ_DT
   AND BSRI.STRD_ITEM_SEQ = :BA_OUT_ITEMS.STRD_ITEM_SEQ
   AND BSRI.PORT_CD = VBI.PORT_CD AND BSRI.MFST_TYPE = VBI.MFST_TYPE
   AND BSRI.MFST_NBR = VBI.MFST_NBR AND BSRI.MFST_DT = VBI.MFST_DT
   AND BSRI.BL_SEQ = VBI.BL_SEQ AND BSRI.BL_ITEM_SEQ = VBI.ITEM_SEQ
   AND TRS.SDP_PORT_CD = VBI.PORT_CD AND TRS.VSSL_MFST_TYPE = VBI.MFST_TYPE
   AND TRS.VSSL_MFST_NBR = VBI.MFST_NBR AND TRS.VSSL_MFST_DT = VBI.MFST_DT
   AND TRS.VSSL_BL_SEQ = VBI.BL_SEQ AND TRS.VSSL_ITEM_SEQ = VBI.ITEM_SEQ;
  END IF;
  IF DLV_COUNT > 0 OR TRNSHP_COUNT > 0 OR TRNST_COUNT > 0 THEN
   IF GET_BLOCK_PROPERTY('BA_OUT_ITEMS',INSERT_ALLOWED) = 'TRUE' THEN
    INTRFACE.MAKE_BLOCK_FULL_OPERATION('BA_OUT_ITEMS',TRUE,FALSE,FALSE);
   ELSE
    INTRFACE.MAKE_BLOCK_FULL_OPERATION('BA_OUT_ITEMS',FALSE,FALSE,FALSE);
   END IF;
  ELSE
   IF :GLOBAL.OUT_ITEMS_QUERY_ONLY = 'N' THEN
    INTRFACE.MAKE_BLOCK_FULL_OPERATION('BA_OUT_ITEMS',TRUE,TRUE,TRUE);
   ELSE
    INTRFACE.MAKE_BLOCK_FULL_OPERATION('BA_OUT_ITEMS',FALSE,FALSE,FALSE);
   END IF;
  END IF;
 END IF;
 RECORD_STATUS := GET_RECORD_PROPERTY(:SYSTEM.CURSOR_RECORD,:SYSTEM.CURRENT_BLOCK,STATUS);
 :BA_OUT_ITEMS.OUT_PKGS_QTY2 := :BA_OUT_ITEMS.OUT_PKGS_QTY;
 :BA_OUT_ITEMS.OUT_PKGS_WGT2 := :BA_OUT_ITEMS.OUT_PKGS_WGT;
 IF :BA_OUT_ITEMS.OUT_PKGS_QTY2 IS NULL THEN
  :BA_OUT_ITEMS.OUT_PKGS_QTY2 := 0;
 END IF;
 IF :BA_OUT_ITEMS.OUT_PKGS_WGT2 IS NULL THEN
  :BA_OUT_ITEMS.OUT_PKGS_WGT2 := 0;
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

#### BA_OUT_ITEMS · WHEN-REMOVE-RECORD

- Level: Block · Owner: `BA_OUT_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 12 total / 12 active (non-blank, non-comment)
- Built-ins: COPY, GET_ITEM_PROPERTY, NAME_IN, VALIDATE
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
 IF GET_ITEM_PROPERTY('BA_OUT_ITEMS.OUT_PKGS_QTY',ITEM_IS_VALID) = 'TRUE' AND
    GET_ITEM_PROPERTY('BA_OUT_ITEMS.OUT_PKGS_WGT',ITEM_IS_VALID) = 'TRUE' THEN
  VALIDATE(RECORD_SCOPE);
  IF :BA_OUT_ITEMS.OUT_PKGS_QTY IS NOT NULL THEN
   COPY(NAME_IN(:GLOBAL.QTY_ITEM) + :BA_OUT_ITEMS.OUT_PKGS_QTY , :GLOBAL.QTY_ITEM);
  END IF;
  IF :BA_OUT_ITEMS.OUT_PKGS_WGT IS NOT NULL THEN
   COPY(NAME_IN(:GLOBAL.WGT_ITEM) + :BA_OUT_ITEMS.OUT_PKGS_WGT , :GLOBAL.WGT_ITEM);
  END IF;
 END IF;
END;
```

#### BA_OUT_ITEMS · WHEN-VALIDATE-RECORD

- Level: Block · Owner: `BA_OUT_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 32 total / 30 active (non-blank, non-comment)
- Built-ins: COPY, NAME_IN, RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: BA_REPKG_REQS.PORT_CD, BA_REPKG_REQS.REPKG_REQ_DT, BA_REPKG_REQS.REPKG_REQ_NBR, STR.DISPARBMSG

```plsql
DECLARE
 REPKG_REQ_STA_CD NUMBER;
BEGIN
 SELECT REQ_STA_CD INTO REPKG_REQ_STA_CD FROM BA_REPKG_REQS,BA_STRG_REQ_ITEMS
 WHERE BA_STRG_REQ_ITEMS.PORT_CD = BA_REPKG_REQS.PORT_CD (+) AND
       BA_STRG_REQ_ITEMS.REPKG_REQ_NBR = BA_REPKG_REQS.REPKG_REQ_NBR (+) AND
       BA_STRG_REQ_ITEMS.REPKG_REQ_DT = BA_REPKG_REQS.REPKG_REQ_DT (+) AND
       BA_STRG_REQ_ITEMS.PORT_CD = :BA_STRG_REQ_ITEMS.PORT_CD AND
       BA_STRG_REQ_ITEMS.STRG_REQ_NBR = :BA_STRG_REQ_ITEMS.STRG_REQ_NBR AND
       BA_STRG_REQ_ITEMS.STRG_REQ_DT = :BA_STRG_REQ_ITEMS.STRG_REQ_DT AND
       BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ = :BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ;
 IF REPKG_REQ_STA_CD IS NOT NULL AND REPKG_REQ_STA_CD <> 4 THEN
  --MESSAGE('لا يمكن إخراج صنف تخزين عليه طلب إعادة تغليف لم يتم قبوله بعد');
  --MESSAGE('لا يمكن إخراج صنف تخزين عليه طلب إعادة تغليف لم يتم قبوله بعد');--
  STR.DISPARBMSG(18,355,'ERROR');
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
 IF :BA_OUT_ITEMS.OUT_PKGS_QTY IS NOT NULL THEN
  COPY(NAME_IN(:GLOBAL.QTY_ITEM)-(:BA_OUT_ITEMS.OUT_PKGS_QTY-:BA_OUT_ITEMS.OUT_PKGS_QTY2) , :GLOBAL.QTY_ITEM);
 END IF;
 IF :BA_OUT_ITEMS.OUT_PKGS_WGT IS NOT NULL THEN
  COPY(NAME_IN(:GLOBAL.WGT_ITEM)-(:BA_OUT_ITEMS.OUT_PKGS_WGT-:BA_OUT_ITEMS.OUT_PKGS_WGT2) , :GLOBAL.WGT_ITEM);
 END IF;
 :BA_OUT_ITEMS.OUT_PKGS_QTY2 := :BA_OUT_ITEMS.OUT_PKGS_QTY;
 IF :BA_OUT_ITEMS.OUT_PKGS_QTY2 IS NULL THEN
  :BA_OUT_ITEMS.OUT_PKGS_QTY2 := 0;
 END IF;
 :BA_OUT_ITEMS.OUT_PKGS_WGT2 := :BA_OUT_ITEMS.OUT_PKGS_WGT;
 IF :BA_OUT_ITEMS.OUT_PKGS_WGT2 IS NULL THEN
  :BA_OUT_ITEMS.OUT_PKGS_WGT2 := 0;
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

#### BA_OUT_REQS.PORT_CD · KEY-LISTVAL

- Level: Item · Owner: `BA_OUT_REQS.PORT_CD` · Execution hierarchy: default (Override)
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

#### BA_OUT_REQS.PORT_CD · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BA_OUT_REQS.PORT_CD` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 65 total / 58 active (non-blank, non-comment)
- Built-ins: NAME_IN, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CGFK$CHK_BA_OUT_REQS_OTRQ_BASR, CGFK$CHK_BA_OUT_REQS_OTRQ_SDP_, CGUV$CHK_OTRQ_PK
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE, STR.DISPARBMSG

```plsql
DECLARE
 PORT_COUNT NUMBER := 0;
BEGIN
 SELECT COUNT(PORT_CD) INTO PORT_COUNT FROM SD_PORTS WHERE PORT_CD = :BA_OUT_REQS.PORT_CD AND PORT_STATUS = 1;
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
  IF (name_in('BA_OUT_REQS.PORT_CD') IS NOT NULL) THEN
    BEGIN
      CGFK$CHK_BA_OUT_REQS_OTRQ_SDP_(
        :BA_OUT_REQS.L_SDP_PORT_NAME    /* MOD: Value in Item :BA_OUT_REQS.L_SDP_PORT_NAME.                                                                                                                                                   */
       ,:BA_OUT_REQS.PORT_CD        );  /* IN : Value in Item :BA_OUT_REQS.PORT_CD.                                                                                                                                                           */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('رمز الجمرك غير صحيح', 'E', 'OFG', 0);
        Des$Form_errors.RAISE_FAILURE;
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
  IF (name_in('BA_OUT_REQS.PORT_CD') IS NOT NULL AND name_in('BA_OUT_REQS.STRG_REQ_NBR') IS NOT NULL AND name_in('BA_OUT_REQS.STRG_REQ_DT') IS NOT NULL) THEN
    BEGIN
      CGFK$CHK_BA_OUT_REQS_OTRQ_BASR(
        :BA_OUT_REQS.GOODS_ORIGIN_CD    /* MOD: Value in Item :BA_OUT_REQS.GOODS_ORIGIN_CD.                                                                                                                                                   */
       ,:BA_OUT_REQS.PORT_CD            /* IN : Value in Item :BA_OUT_REQS.PORT_CD.                                                                                                                                                           */
       ,:BA_OUT_REQS.STRG_REQ_DT        /* IN : Value in Item :BA_OUT_REQS.STRG_REQ_DT.                                                                                                                                                       */
       ,:BA_OUT_REQS.STRG_REQ_NBR   );  /* IN : Value in Item :BA_OUT_REQS.STRG_REQ_NBR.                                                                                                                                                      */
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
    IF (name_in('BA_OUT_REQS.OUT_REQ_NBR') IS NOT NULL OR name_in('BA_OUT_REQS.OUT_REQ_DT') IS NOT NULL OR name_in('BA_OUT_REQS.PORT_CD') IS NOT NULL) THEN
  IF (name_in('BA_OUT_REQS.OUT_REQ_DT') IS NOT NULL OR name_in('BA_OUT_REQS.PORT_CD') IS NOT NULL) THEN
  BEGIN
    CGUV$CHK_OTRQ_PK(
      :BA_OUT_REQS.PORT_CD        /* IN : Item value                                                                                                                                                                                          */
     ,:BA_OUT_REQS.OUT_REQ_DT     /* IN : Item value                                                                                                                                                                                          */
     ,:BA_OUT_REQS.OUT_REQ_NBR);  /* IN : Item value                                                                                                                                                                                          */
    Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'طلــب الأخراج,تاريخه,رمـــــز الجمرك' ), 'W', 'OFG', 6);
  EXCEPTION
    WHEN NO_DATA_FOUND THEN NULL;
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
  END IF;
    ELSE
        Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(78, '<p1> must be entered', 'تاريخه,رمـــــز الجمرك' ), 'E', 'OFG', 78);
        Des$Form_errors.RAISE_FAILURE;
    END IF;
END;
```

#### BA_OUT_REQS.L_SDP_PORT_NAME · KEY-LISTVAL

- Level: Item · Owner: `BA_OUT_REQS.L_SDP_PORT_NAME` · Execution hierarchy: default (Override)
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

#### BA_OUT_REQS.REQ_STA_CD · KEY-LISTVAL

- Level: Item · Owner: `BA_OUT_REQS.REQ_STA_CD` · Execution hierarchy: default (Override)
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

#### BA_OUT_REQS.OUT_REQ_NBR · KEY-LISTVAL

- Level: Item · Owner: `BA_OUT_REQS.OUT_REQ_NBR` · Execution hierarchy: default (Override)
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
 CALL_OUT_REQ_NBR_LOV;
END;
```

#### BA_OUT_REQS.OUT_REQ_NBR · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BA_OUT_REQS.OUT_REQ_NBR` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 19 total / 11 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: STR.DISPARBMSG

```plsql
DECLARE
 ALERT_RET NUMBER;
BEGIN
 IF :BA_OUT_REQS.OUT_REQ_NBR IS NOT NULL THEN
  SELECT COUNT(*) INTO :GLOBAL.OUT_REQ_COUNT FROM BA_OUT_REQS WHERE PORT_CD = :BA_OUT_REQS.PORT_CD AND OUT_REQ_NBR = :BA_OUT_REQS.OUT_REQ_NBR;
  IF :GLOBAL.OUT_REQ_COUNT = 0 THEN
/*   ALERT_RET := STR.DISPALERT('لا يوجد طلب بهذا الرقم. هل ترغب فى إضافة طلب جديد؟','USR_CONFIRM');
   IF ALERT_RET = ALERT_BUTTON1 THEN
    :BA_OUT_REQS.OUT_REQ_DT := HIJDATE.CUR_HIJ_DATE;
   ELSIF ALERT_RET = ALERT_BUTTON2 THEN
    RAISE FORM_TRIGGER_FAILURE;
   END IF; */
   --MESSAGE('لا يوجد طلب بهذا الرقم. لإدخال طلب جديد أترك الحقل خاليا');
   --MESSAGE('لا يوجد طلب بهذا الرقم. لإدخال طلب جديد أترك الحقل خاليا');
   STR.DISPARBMSG(18,405,'INFORMATION');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
 END IF;
END;
```

#### BA_OUT_REQS.OUT_LOV_BUT · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `BA_OUT_REQS.OUT_LOV_BUT` · Execution hierarchy: default (Override)
- Lines: 6 total / 4 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): CALL_OUT_REQ_NBR_LOV
- Library / DB package calls: –

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
NULL;

BEGIN
 CALL_OUT_REQ_NBR_LOV;
END;
```

#### BA_OUT_REQS.OUT_REQ_DT · KEY-LISTVAL

- Level: Item · Owner: `BA_OUT_REQS.OUT_REQ_DT` · Execution hierarchy: default (Override)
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

#### BA_OUT_REQS.OUT_REQ_DT · KEY-F4

- Level: Item · Owner: `BA_OUT_REQS.OUT_REQ_DT` · Execution hierarchy: default (Override)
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

#### BA_OUT_REQS.OUT_REQ_DT · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BA_OUT_REQS.OUT_REQ_DT` · Execution hierarchy: default (Override)
- Lines: 55 total / 46 active (non-blank, non-comment)
- Built-ins: NAME_IN, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CGUV$CHK_OTRQ_PK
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
 IF :BA_OUT_REQS.OUT_REQ_DT IS NOT NULL THEN
  IF :BA_OUT_REQS.OUT_REQ_DT > HIJDATE.CUR_HIJ_DATE THEN
   --MESSAGE('تاريخ الطلب لا يجب أن يكون مستقبلا');
   --MESSAGE('تاريخ الطلب لا يجب أن يكون مستقبلا');
   STR.DISPARBMSG(18,290,'ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  IF :BA_OUT_REQS.STRG_REQ_DT IS NOT NULL THEN
   IF :BA_OUT_REQS.STRG_REQ_DT > :BA_OUT_REQS.OUT_REQ_DT THEN
    --MESSAGE('تاريخ الطلب يجب أن يكون لاحقا لتاريخ التخزين');
    --MESSAGE('تاريخ الطلب يجب أن يكون لاحقا لتاريخ التخزين');
    STR.DISPARBMSG(18,380,'ERROR');
    RAISE FORM_TRIGGER_FAILURE;
   END IF;
  END IF;
 END IF;
END;
/* CGUV$CHK_KEYS_ON_VAL_FLD */
/* Check item value against unique or primary key */
BEGIN
  IF (name_in('BA_OUT_REQS.OUT_REQ_NBR') IS NOT NULL OR name_in('BA_OUT_REQS.OUT_REQ_DT') IS NOT NULL OR name_in('BA_OUT_REQS.PORT_CD') IS NOT NULL) THEN
  IF (name_in('BA_OUT_REQS.OUT_REQ_DT') IS NOT NULL OR name_in('BA_OUT_REQS.PORT_CD') IS NOT NULL) THEN
  BEGIN
    CGUV$CHK_OTRQ_PK(
      :BA_OUT_REQS.PORT_CD        /* IN : Item value                                                                                                                                                                                          */
     ,:BA_OUT_REQS.OUT_REQ_DT     /* IN : Item value                                                                                                                                                                                          */
     ,:BA_OUT_REQS.OUT_REQ_NBR);  /* IN : Item value                                                                                                                                                                                          */
    Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'طلــب الأخراج,تاريخه,رمـــــز الجمرك' ), 'W', 'OFG', 6);
  EXCEPTION
    WHEN NO_DATA_FOUND THEN NULL;
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
  END IF;
  ELSE
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(78, '<p1> must be entered', 'تاريخه,رمـــــز الجمرك' ), 'E', 'OFG', 78);
      Des$Form_errors.RAISE_FAILURE;
  END IF;
END;
```

#### BA_OUT_REQS.OUT_REQ_DT · WHEN-NEW-ITEM-INSTANCE

- Level: Item · Owner: `BA_OUT_REQS.OUT_REQ_DT` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 23 total / 20 active (non-blank, non-comment)
- Built-ins: CLEAR_BLOCK, EXECUTE_QUERY, SET_ITEM_PROPERTY
- Program units (form): CALL_OUT_REQ_NBR_LOV
- Library / DB package calls: HIJDATE.CUR_HIJ_DATE, INTRFACE.MAKE_FIELD_ENTRABLE

```plsql
BEGIN
 IF :GLOBAL.OUT_REQ_COUNT = 0 THEN
  intrface.Make_Field_Entrable('BA_OUT_REQS.OUT_REQ_NBR',FALSE);
  SET_ITEM_PROPERTY('BA_OUT_REQS.OUT_LOV_BUT',ENABLED,PROPERTY_FALSE);
  :BA_OUT_REQS.OUT_REQ_NBR := NULL;
 ELSIF :GLOBAL.OUT_REQ_COUNT = 1 THEN
  :GLOBAL.PORT_CD := :BA_OUT_REQS.PORT_CD;
  :GLOBAL.OUT_REQ_NBR := :BA_OUT_REQS.OUT_REQ_NBR;
  :GLOBAL.OUT_REQ_DT := NULL;
  :GLOBAL.EXECUTE_QUERY_NOW := 1;
  CLEAR_BLOCK(NO_VALIDATE);
  EXECUTE_QUERY;
  --GO_BLOCK('BA_STRG_REQ_ITEMS');
  --EXECUTE_QUERY;
  --GO_BLOCK('BA_OUT_REQS');
 ELSIF :GLOBAL.OUT_REQ_COUNT > 1 THEN
  CALL_OUT_REQ_NBR_LOV;
 END IF;
 :GLOBAL.OUT_REQ_COUNT := -1;
 IF :BA_OUT_REQS.OUT_REQ_DT IS NULL THEN
  :BA_OUT_REQS.OUT_REQ_DT := HIJDATE.CUR_HIJ_DATE;
 END IF;
END;
```

#### BA_OUT_REQS.OUT_DIRECTION_CD · KEY-LISTVAL

- Level: Item · Owner: `BA_OUT_REQS.OUT_DIRECTION_CD` · Execution hierarchy: default (Override)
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

#### BA_OUT_REQS.OUT_DIRECTION_CD · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BA_OUT_REQS.OUT_DIRECTION_CD` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 47 total / 41 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: INTRFACE.MAKE_FIELD_ENTRABLE, STR.DISPALERT

```plsql
DECLARE
 CNT NUMBER;
BEGIN
 IF :BA_OUT_REQS.OUT_REQ_NBR IS NOT NULL THEN
  SELECT COUNT(1) INTO CNT FROM DUAL WHERE EXISTS
  (SELECT 1 FROM BA_OUT_ITEMS BOI,BA_STRG_REQS BSR
   WHERE BOI.PORT_CD = :BA_OUT_REQS.PORT_CD
   AND BOI.OUT_REQ_NBR = :BA_OUT_REQS.OUT_REQ_NBR
   AND BOI.OUT_REQ_DT = :BA_OUT_REQS.OUT_REQ_DT
   AND BOI.PORT_CD = BSR.PORT_CD
   AND BOI.STRG_REQ_NBR = BSR.STRG_REQ_NBR
   AND BOI.STRG_REQ_DT = BSR.STRG_REQ_DT
   AND BSR.STRG_DIRECTION_CD = 4);
  IF CNT > 0 AND :BA_OUT_REQS.OUT_DIRECTION_CD <> 4 THEN
   STR.DISPALERT('يجب أن يكون سبب الإخراج مسافنة لوجود طلبات تخزين مربوطة بطلب الإخراج والغرض من التخزين لها مسافنة','ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
 END IF;

 IF :OUT_DIRECTION_CD IN (3) THEN
 		:OUT_OWNR_NM := NULL;
 		:IMPR_NBR	 := NULL;
		:BA_OUT_REQS.MFST_TYPE	 := 2;

 		INTRFACE.MAKE_FIELD_ENTRABLE('OUT_OWNR_NM', FALSE);
		INTRFACE.MAKE_FIELD_ENTRABLE('IMPR_NBR', FALSE);
		INTRFACE.MAKE_FIELD_ENTRABLE('BA_OUT_REQS.MFST_NBR', TRUE);
		INTRFACE.MAKE_FIELD_ENTRABLE('BA_OUT_REQS.BL_SEQ', TRUE);
		INTRFACE.MAKE_FIELD_ENTRABLE('BA_OUT_REQS.MFST_TYPE', FALSE);
		INTRFACE.MAKE_FIELD_ENTRABLE('BA_OUT_REQS.MFST_DT', FALSE);
		INTRFACE.MAKE_FIELD_ENTRABLE('BA_OUT_ITEMS.VSSL_ITEM_SEQ', TRUE);
ELSE
		:BA_OUT_REQS.MFST_NBR := NULL;
		:BA_OUT_REQS.MFST_TYPE:= NULL;
		:BA_OUT_REQS.MFST_DT  := NULL;
		:BA_OUT_REQS.BL_SEQ   := NULL;

 		INTRFACE.MAKE_FIELD_ENTRABLE('BA_OUT_REQS.MFST_NBR', FALSE);
		INTRFACE.MAKE_FIELD_ENTRABLE('BA_OUT_REQS.MFST_TYPE', FALSE);
		INTRFACE.MAKE_FIELD_ENTRABLE('BA_OUT_REQS.MFST_DT', FALSE);
		INTRFACE.MAKE_FIELD_ENTRABLE('BA_OUT_REQS.BL_SEQ', FALSE);
		INTRFACE.MAKE_FIELD_ENTRABLE('BA_OUT_ITEMS.VSSL_ITEM_SEQ', FALSE);


 END IF;

END;
```

#### BA_OUT_REQS.STRG_REQ_NBR · KEY-LISTVAL

- Level: Item · Owner: `BA_OUT_REQS.STRG_REQ_NBR` · Execution hierarchy: default (Override)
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

#### BA_OUT_REQS.STRG_LOV_BUT · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `BA_OUT_REQS.STRG_LOV_BUT` · Execution hierarchy: default (Override)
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

#### BA_OUT_REQS.STRG_REQ_DT · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BA_OUT_REQS.STRG_REQ_DT` · Execution hierarchy: default (Override)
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

#### BA_OUT_REQS.GOODS_ORIGIN_CD · KEY-LISTVAL

- Level: Item · Owner: `BA_OUT_REQS.GOODS_ORIGIN_CD` · Execution hierarchy: default (Override)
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

#### BA_OUT_REQS.OUT_OWNR_NM · KEY-LISTVAL

- Level: Item · Owner: `BA_OUT_REQS.OUT_OWNR_NM` · Execution hierarchy: default (Override)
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

#### BA_OUT_REQS.OUT_OWNR_NM · WHEN-NEW-ITEM-INSTANCE

- Level: Item · Owner: `BA_OUT_REQS.OUT_OWNR_NM` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 11 total / 3 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
 /*IF :GLOBAL.STRG_REQ_COUNT <> -1 THEN
  :GLOBAL.STRG_REQ_COUNT := -1;
  MAKE_ITEMS_REQUIRED(FALSE);
  GO_BLOCK('BA_STRG_REQ_ITEMS');
  EXECUTE_QUERY;
  MAKE_ITEMS_REQUIRED(TRUE);
  GO_ITEM('BA_OUT_REQS.OUT_OWNR_NM');
 END IF;*/
NULL;
END;
```

#### BA_OUT_REQS.IMPR_NBR · KEY-LISTVAL

- Level: Item · Owner: `BA_OUT_REQS.IMPR_NBR` · Execution hierarchy: default (Override)
- Lines: 68 total / 62 active (non-blank, non-comment)
- Built-ins: ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, GET_BLOCK_PROPERTY, GET_ITEM_PROPERTY, GET_PARAMETER_LIST, GET_RECORD_PROPERTY, ID_NULL, RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: INTRFACE.MAKE_FIELD_ENTRABLE, STR.DISPALERT

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
DECLARE
	V_DISP_LOV BOOLEAN := FALSE;
BEGIN
IF :SYSTEM.MODE <> 'ENTER-QUERY' THEN
	IF Get_Record_Property(:SYSTEM.CURSOR_RECORD,:SYSTEM.CURSOR_BLOCK,STATUS) IN ('NEW', 'INSERT') THEN
		IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, INSERT_ALLOWED) = 'TRUE' THEN
				IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, ENABLED) = 'TRUE' THEN
					IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, INSERT_ALLOWED) = 'TRUE' THEN
								V_DISP_LOV := TRUE;
					END IF;
				END IF;
		END IF;
	ELSE
		IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, UPDATE_ALLOWED) = 'TRUE'	THEN
				IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, ENABLED) = 'TRUE' THEN
					IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, UPDATE_ALLOWED) = 'TRUE' THEN
								V_DISP_LOV := TRUE;
					END IF;
				END IF;
		END IF;
	END IF;
ELSE
	IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, QUERY_ALLOWED) = 'TRUE' THEN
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
 PL_NAME VARCHAR2(100) := 'LOV_IMPR';
 RET NUMBER;
BEGIN
 PL_ID := GET_PARAMETER_LIST(PL_NAME);
 IF ID_NULL(PL_ID) THEN
  PL_ID := CREATE_PARAMETER_LIST(PL_NAME);
  IF ID_NULL(PL_ID) THEN
   RET := STR.DISPALERT('Error creating parameter list '||pl_name, 'SYSTEM_ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  ADD_PARAMETER(PL_ID,'WINDOW_TITLE',TEXT_PARAMETER,'قائمة رموز المستوردين ');
  ADD_PARAMETER(PL_ID,'WINDOW_WIDTH ',TEXT_PARAMETER,7.5);
  ADD_PARAMETER(PL_ID,'WINDOW_X_POS',TEXT_PARAMETER,0.4);
  ADD_PARAMETER(PL_ID,'WINDOW_Y_POS',TEXT_PARAMETER,1);
  ADD_PARAMETER(PL_ID,'ROW_COUNT',TEXT_PARAMETER,12);

  ADD_PARAMETER(PL_ID,'PORT_CD',TEXT_PARAMETER,:BA_OUT_REQS.PORT_CD);

  CALL_FORM('LOV_IMPR.FMX',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID);

  IF :GLOBAL.IMPR_NBR IS NOT NULL THEN
   :BA_OUT_REQS.IMPR_NBR := :GLOBAL.IMPR_NBR;
   :BA_OUT_REQS.OUT_OWNR_NM := :GLOBAL.IMPR_NAME;
   INTRFACE.MAKE_FIELD_ENTRABLE('BA_OUT_REQS.OUT_OWNR_NM',FALSE);
  END IF;

  DESTROY_PARAMETER_LIST(PL_ID);
 ELSE
  RET := Str.DISPALERT('Parameter list '||pl_name||' already exists!','INFORMATION');
  RAISE Form_Trigger_Failure;
 END IF;
END;
```

#### BA_OUT_REQS.IMPR_NBR · KEY-NEXT-ITEM

- Level: Item · Owner: `BA_OUT_REQS.IMPR_NBR` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 28 total / 25 active (non-blank, non-comment)
- Built-ins: NEXT_ITEM, SET_ITEM_PROPERTY, RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: INTRFACE.MAKE_FIELD_ENTRABLE, STR.DISPARBMSG

```plsql
BEGIN
 IF :BA_OUT_REQS.IMPR_NBR IS NOT NULL THEN
  SELECT SUBSTR(ARBC_IMPR_NAME,1,100)
  INTO :BA_OUT_REQS.OUT_OWNR_NM FROM IMPORTERS
  WHERE PORT_CD = :BA_OUT_REQS.PORT_CD AND
        IMPR_NBR = :BA_OUT_REQS.IMPR_NBR;
  INTRFACE.MAKE_FIELD_ENTRABLE('BA_OUT_REQS.OUT_OWNR_NM',FALSE);
 ELSE
  IF :BA_OUT_REQS.OUT_DIRECTION_CD = 1 THEN
   --MESSAGE('أدخل رقم المستورد');
   --MESSAGE('أدخل رقم المستورد');
   STR.DISPARBMSG(18,191,'ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  INTRFACE.MAKE_FIELD_ENTRABLE('BA_OUT_REQS.OUT_OWNR_NM',TRUE);
  SET_ITEM_PROPERTY('BA_OUT_REQS.OUT_OWNR_NM',REQUIRED,PROPERTY_TRUE);
  IF :BA_OUT_REQS.OUT_OWNR_NM IS NULL THEN
   :BA_OUT_REQS.OUT_OWNR_NM := '11';
   :BA_OUT_REQS.OUT_OWNR_NM := NULL;
  END IF;
 END IF;
 NEXT_ITEM;
EXCEPTION
 WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
  --STR.DISPALERT('لا يوجد مستورد بهذا الرقم','ERROR');
  STR.DISPARBMSG(18,220,'ERROR');
  RAISE FORM_TRIGGER_FAILURE;
END;
```

#### BA_OUT_REQS.IMPR_NBR_LOV_BUT · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `BA_OUT_REQS.IMPR_NBR_LOV_BUT` · Execution hierarchy: default (Override)
- Lines: 37 total / 31 active (non-blank, non-comment)
- Built-ins: ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, ID_NULL, RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: INTRFACE.MAKE_FIELD_ENTRABLE, STR.DISPALERT

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
NULL;

DECLARE
 PL_ID PARAMLIST;
 PL_NAME VARCHAR2(100) := 'LOV_IMPR';
 RET NUMBER;
BEGIN
 PL_ID := GET_PARAMETER_LIST(PL_NAME);
 IF ID_NULL(PL_ID) THEN
  PL_ID := CREATE_PARAMETER_LIST(PL_NAME);
  IF ID_NULL(PL_ID) THEN
   RET := STR.DISPALERT('Error creating parameter list '||pl_name, 'SYSTEM_ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  ADD_PARAMETER(PL_ID,'WINDOW_TITLE',TEXT_PARAMETER,'قائمة رموز المستوردين ');
  ADD_PARAMETER(PL_ID,'WINDOW_WIDTH ',TEXT_PARAMETER,7.5);
  ADD_PARAMETER(PL_ID,'WINDOW_X_POS',TEXT_PARAMETER,0.4);
  ADD_PARAMETER(PL_ID,'WINDOW_Y_POS',TEXT_PARAMETER,1);
  ADD_PARAMETER(PL_ID,'ROW_COUNT',TEXT_PARAMETER,12);

  ADD_PARAMETER(PL_ID,'PORT_CD',TEXT_PARAMETER,:BA_OUT_REQS.PORT_CD);

  CALL_FORM('LOV_IMPR.FMX',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID);

  IF :GLOBAL.IMPR_NBR IS NOT NULL THEN
   :BA_OUT_REQS.IMPR_NBR := :GLOBAL.IMPR_NBR;
   :BA_OUT_REQS.OUT_OWNR_NM := :GLOBAL.IMPR_NAME;
   INTRFACE.MAKE_FIELD_ENTRABLE('BA_OUT_REQS.OUT_OWNR_NM',FALSE);
  END IF;

  DESTROY_PARAMETER_LIST(PL_ID);
 ELSE
  RET := Str.DISPALERT('Parameter list '||pl_name||' already exists!','INFORMATION');
  RAISE Form_Trigger_Failure;
 END IF;
END;
```

#### BA_OUT_REQS.REQ_RMRKS · KEY-LISTVAL

- Level: Item · Owner: `BA_OUT_REQS.REQ_RMRKS` · Execution hierarchy: default (Override)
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

#### BA_OUT_REQS.MFST_NBR · KEY-LISTVAL

- Level: Item · Owner: `BA_OUT_REQS.MFST_NBR` · Execution hierarchy: default (Override)
- Lines: 37 total / 35 active (non-blank, non-comment)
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

#### BA_OUT_REQS.MFST_NBR · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BA_OUT_REQS.MFST_NBR` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 5 total / 5 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): SHOW_VSSL_MNFST_LOV
- Library / DB package calls: –

```plsql
BEGIN
IF :BA_OUT_REQS.MFST_NBR IS NOT NULL AND :BA_OUT_REQS.MFST_DT IS NULL AND :OUT_DIRECTION_CD IN (3) THEN
	SHOW_VSSL_MNFST_LOV;
END IF;
END;
```

#### BA_OUT_REQS.MNFST_LOV_BUT · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `BA_OUT_REQS.MNFST_LOV_BUT` · Execution hierarchy: default (Override)
- Lines: 7 total / 5 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
NULL;

BEGIN
  go_item('BA_OUT_REQS.MFST_NBR');
  do_key('List_values');
END;
```

#### BA_OUT_REQS.MFST_TYPE · KEY-LISTVAL

- Level: Item · Owner: `BA_OUT_REQS.MFST_TYPE` · Execution hierarchy: default (Override)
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

#### BA_OUT_REQS.MFST_DT · KEY-LISTVAL

- Level: Item · Owner: `BA_OUT_REQS.MFST_DT` · Execution hierarchy: default (Override)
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

#### BA_OUT_REQS.MFST_DT · KEY-F4

- Level: Item · Owner: `BA_OUT_REQS.MFST_DT` · Execution hierarchy: default (Override)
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

#### BA_OUT_REQS.MFST_DT · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BA_OUT_REQS.MFST_DT` · Execution hierarchy: default (Override)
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

#### BA_OUT_REQS.BL_SEQ · KEY-LISTVAL

- Level: Item · Owner: `BA_OUT_REQS.BL_SEQ` · Execution hierarchy: default (Override)
- Lines: 89 total / 66 active (non-blank, non-comment)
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

   Add_Parameter(pl_id, 'P_PORT_CD', TEXT_PARAMETER,:BA_OUT_REQS.PORT_CD);
   Add_Parameter(pl_id, 'P_MFST_TYPE', TEXT_PARAMETER,:BA_OUT_REQS.MFST_TYPE);
   Add_Parameter(pl_id, 'P_MFST_NBR', TEXT_PARAMETER,:BA_OUT_REQS.MFST_NBR);
   Add_Parameter(pl_id, 'P_MFST_DT', TEXT_PARAMETER,:BA_OUT_REQS.MFST_DT);

/*
   IF :BA_STRG_REQS.STRG_DIRECTION_CD = 4 THEN
    Add_Parameter(pl_id, 'P_STRG_LOC_CD', TEXT_PARAMETER,3);
   ELSE
    Add_Parameter(pl_id, 'P_STRG_LOC_CD', TEXT_PARAMETER,1);
   END IF;
*/

   CALL_FORM('LOV_VSSL_BLS.fmx ',
              no_hide,
              no_replace,
              no_query_only,
              pl_id);

	IF  :GLOBAL.BL_SEQ IS NOT NULL THEN
		:BA_OUT_REQS.BL_SEQ := :GLOBAL.BL_SEQ;
		--:BA_STRG_REQ_ITEMS.BL_NBR := :GLOBAL.BL_NBR;
		--:BA_STRG_REQ_ITEMS.BL_TOT_ITEMS := :GLOBAL.BL_TOT_ITEMS;
		--:BA_STRG_REQ_ITEMS.BL_TOT_KG_WGT := :GLOBAL.BL_TOT_KG_WGT;

		:GLOBAL.BL_SEQ := NULL;
		--:GLOBAL.BL_NBR := NULL;
		--:GLOBAL.BL_TOT_ITEMS := NULL;
		--:GLOBAL.BL_TOT_KG_WGT := NULL;
	END IF;
   Destroy_Parameter_List(pl_id);
   ELSE
	Str.DispAlert('Parameter list '||'LOV_VSSL_BLS'||' already EXISTS!','INFORMATION');
      RAISE Form_Trigger_Failure;
   END IF;

 END;
```

#### BA_OUT_REQS.BL_SEQ · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BA_OUT_REQS.BL_SEQ` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 18 total / 15 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: STR.DISPALERT

```plsql
DECLARE
	V_COUNT NUMBER;
BEGIN
	SELECT COUNT(*) INTO V_COUNT FROM VSSL_BLS
	WHERE  PORT_CD   = :BA_OUT_REQS.PORT_CD
	AND    MFST_NBR  = :BA_OUT_REQS.MFST_NBR
	AND    MFST_TYPE = :BA_OUT_REQS.MFST_TYPE
	AND    MFST_DT   = :BA_OUT_REQS.MFST_DT
	AND    BL_SEQ    = :BA_OUT_REQS.BL_SEQ
	;


	IF V_COUNT = 0 AND :OUT_DIRECTION_CD IN (3) THEN
		STR.DISPALERT('برجاء التأكد من رقم مسلسل البوليصه .. استخدم القائمه','ERROR');
		RAISE FORM_TRIGGER_FAILURE;

	END IF;
END ;
```

#### BA_OUT_REQS.BL_SEQ_BUT · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `BA_OUT_REQS.BL_SEQ_BUT` · Execution hierarchy: default (Override)
- Lines: 7 total / 5 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
NULL;

BEGIN
  go_item('BA_OUT_REQS.BL_SEQ');
  do_key('List_values');
END;
```

#### BA_OUT_REQS.OUT_ALL_ITEMS · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `BA_OUT_REQS.OUT_ALL_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 104 total / 102 active (non-blank, non-comment)
- Built-ins: EXECUTE_QUERY, GO_BLOCK, COMMIT (DB)
- Program units (form): –
- Library / DB package calls: RSLTD_ITEMS_CURSOR_RECORD.RSLTD_ITEM_SEQ, STR.DISPARBMSG, STRG_ITEMS_CURSOR_RECORD.STRD_ITEM_SEQ

```plsql
DECLARE
 ALERT_RET NUMBER;
 MESSAGE_LEVEL NUMBER;
X VARCHAR2(100);
 CURSOR STRG_ITEMS_CURSOR IS
  SELECT * FROM BA_STRG_REQ_ITEMS
  WHERE PORT_CD = :BA_OUT_REQS.PORT_CD AND
        STRG_REQ_NBR = :BA_OUT_REQS.STRG_REQ_NBR AND
        STRG_REQ_DT = :BA_OUT_REQS.STRG_REQ_DT AND
        BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ IN (X)AND
        REPKG_REQ_NBR IS NULL AND
        REPKG_REQ_DT IS NULL AND
        (PKGS_QTY_BALC > 0 OR PKGS_WGT_BALC > 0);
 STRG_ITEMS_CURSOR_RECORD STRG_ITEMS_CURSOR%ROWTYPE;
 CURSOR RSLTD_ITEMS_CURSOR IS
  SELECT BA_RPKG_RSLTD_ITEMS.PORT_CD AS PORT_CD,BA_RPKG_RSLTD_ITEMS.STRD_ITEM_SEQ AS STRD_ITEM_SEQ
         ,BA_RPKG_RSLTD_ITEMS.STRG_REQ_NBR AS STRG_REQ_NBR,BA_RPKG_RSLTD_ITEMS.STRG_REQ_DT AS STRG_REQ_DT
         ,BA_RPKG_RSLTD_ITEMS.RSLTD_ITEM_SEQ AS RSLTD_ITEM_SEQ,BA_RPKG_RSLTD_ITEMS.RSLTD_QTY_BALC AS RSLTD_QTY_BALC
         ,BA_RPKG_RSLTD_ITEMS.RSLTD_WGT_BALC AS RSLTD_WGT_BALC
  FROM BA_RPKG_RSLTD_ITEMS,BA_STRG_REQ_ITEMS,BA_REPKG_REQS
  WHERE BA_RPKG_RSLTD_ITEMS.PORT_CD = BA_STRG_REQ_ITEMS.PORT_CD
  AND BA_RPKG_RSLTD_ITEMS.STRG_REQ_NBR = BA_STRG_REQ_ITEMS.STRG_REQ_NBR
  AND BA_RPKG_RSLTD_ITEMS.STRG_REQ_DT = BA_STRG_REQ_ITEMS.STRG_REQ_DT
  AND BA_RPKG_RSLTD_ITEMS.STRD_ITEM_SEQ = BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ
  AND BA_STRG_REQ_ITEMS.PORT_CD = BA_REPKG_REQS.PORT_CD
  AND BA_STRG_REQ_ITEMS.REPKG_REQ_NBR = BA_REPKG_REQS.REPKG_REQ_NBR
  AND BA_STRG_REQ_ITEMS.REPKG_REQ_DT = BA_REPKG_REQS.REPKG_REQ_DT
  AND BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ IN (X)
  AND BA_REPKG_REQS.REQ_STA_CD = 4
  AND BA_STRG_REQ_ITEMS.PORT_CD = :BA_OUT_REQS.PORT_CD
  AND BA_STRG_REQ_ITEMS.STRG_REQ_NBR = :BA_OUT_REQS.STRG_REQ_NBR
  AND BA_STRG_REQ_ITEMS.STRG_REQ_DT = :BA_OUT_REQS.STRG_REQ_DT
  AND (BA_RPKG_RSLTD_ITEMS.RSLTD_QTY_BALC > 0 OR BA_RPKG_RSLTD_ITEMS.RSLTD_WGT_BALC > 0);
 RSLTD_ITEMS_CURSOR_RECORD RSLTD_ITEMS_CURSOR%ROWTYPE;
 OUT_ITEM_SEQ NUMBER;
BEGIN
	X := '1,2,3,4,5';

 --ALERT_RET := STR.DISPALERT('سوف يتم إخراج جميع أصناف طلب التخزين آليا. إضغط نعم للاستمرار','USR_CONFIRM');
 ALERT_RET := STR.DISPARBMSG(18,385,'CONFIRM');
 IF ALERT_RET = ALERT_BUTTON1 THEN
  OPEN STRG_ITEMS_CURSOR;
  IF STRG_ITEMS_CURSOR%ISOPEN THEN
   LOOP
    FETCH STRG_ITEMS_CURSOR INTO STRG_ITEMS_CURSOR_RECORD;
    EXIT WHEN STRG_ITEMS_CURSOR%NOTFOUND OR STRG_ITEMS_CURSOR%NOTFOUND IS NULL;
    SELECT COUNT(*) INTO OUT_ITEM_SEQ FROM BA_OUT_ITEMS
    WHERE PORT_CD = :BA_OUT_REQS.PORT_CD AND OUT_REQ_NBR = :BA_OUT_REQS.OUT_REQ_NBR
    AND OUT_REQ_DT = :BA_OUT_REQS.OUT_REQ_DT;
    IF OUT_ITEM_SEQ = 0 THEN
     OUT_ITEM_SEQ := 1;
    ELSE
     SELECT MAX(OUT_ITEM_SEQ) + 1 INTO OUT_ITEM_SEQ FROM BA_OUT_ITEMS
     WHERE PORT_CD = :BA_OUT_REQS.PORT_CD AND OUT_REQ_NBR = :BA_OUT_REQS.OUT_REQ_NBR
     AND OUT_REQ_DT = :BA_OUT_REQS.OUT_REQ_DT;
    END IF;
    INSERT INTO BA_OUT_ITEMS (PORT_CD,OUT_REQ_NBR,OUT_REQ_DT,OUT_ITEM_SEQ,
                              STRG_REQ_NBR,STRG_REQ_DT,STRD_ITEM_SEQ,RSLTD_ITEM_SEQ,
                              OUT_PKGS_QTY,OUT_ITEM_RMRKS,OUT_PKGS_WGT)
    VALUES(:BA_OUT_REQS.PORT_CD,:BA_OUT_REQS.OUT_REQ_NBR,
    :BA_OUT_REQS.OUT_REQ_DT,OUT_ITEM_SEQ,STRG_ITEMS_CURSOR_RECORD.STRG_REQ_NBR,
    STRG_ITEMS_CURSOR_RECORD.STRG_REQ_DT,STRG_ITEMS_CURSOR_RECORD.STRD_ITEM_SEQ,
    NULL,STRG_ITEMS_CURSOR_RECORD.PKGS_QTY_BALC,NULL,STRG_ITEMS_CURSOR_RECORD.PKGS_WGT_BALC);
    UPDATE BA_STRG_REQ_ITEMS SET PKGS_QTY_BALC = 0,PKGS_WGT_BALC = 0
    WHERE PORT_CD = :BA_OUT_REQS.PORT_CD AND STRG_REQ_NBR = :BA_OUT_REQS.STRG_REQ_NBR
    AND STRG_REQ_DT = :BA_OUT_REQS.STRG_REQ_DT AND STRD_ITEM_SEQ = STRG_ITEMS_CURSOR_RECORD.STRD_ITEM_SEQ;
   END LOOP;
  END IF;
  OPEN RSLTD_ITEMS_CURSOR;
  IF RSLTD_ITEMS_CURSOR%ISOPEN THEN
   LOOP
    FETCH RSLTD_ITEMS_CURSOR INTO RSLTD_ITEMS_CURSOR_RECORD;
    EXIT WHEN RSLTD_ITEMS_CURSOR%NOTFOUND OR RSLTD_ITEMS_CURSOR%NOTFOUND IS NULL;
    SELECT COUNT(*) INTO OUT_ITEM_SEQ FROM BA_OUT_ITEMS
    WHERE PORT_CD = :BA_OUT_REQS.PORT_CD AND OUT_REQ_NBR = :BA_OUT_REQS.OUT_REQ_NBR
    AND OUT_REQ_DT = :BA_OUT_REQS.OUT_REQ_DT;
    IF OUT_ITEM_SEQ = 0 THEN
     OUT_ITEM_SEQ := 1;
    ELSE
     SELECT MAX(OUT_ITEM_SEQ) + 1 INTO OUT_ITEM_SEQ FROM BA_OUT_ITEMS
     WHERE PORT_CD = :BA_OUT_REQS.PORT_CD AND OUT_REQ_NBR = :BA_OUT_REQS.OUT_REQ_NBR
     AND OUT_REQ_DT = :BA_OUT_REQS.OUT_REQ_DT;
    END IF;
    INSERT INTO BA_OUT_ITEMS (PORT_CD,OUT_REQ_NBR,OUT_REQ_DT,OUT_ITEM_SEQ,
                              STRG_REQ_NBR,STRG_REQ_DT,STRD_ITEM_SEQ,RSLTD_ITEM_SEQ,
                              OUT_PKGS_QTY,OUT_ITEM_RMRKS,OUT_PKGS_WGT)
    VALUES(:BA_OUT_REQS.PORT_CD,:BA_OUT_REQS.OUT_REQ_NBR,
    :BA_OUT_REQS.OUT_REQ_DT,OUT_ITEM_SEQ,RSLTD_ITEMS_CURSOR_RECORD.STRG_REQ_NBR,
    RSLTD_ITEMS_CURSOR_RECORD.STRG_REQ_DT,RSLTD_ITEMS_CURSOR_RECORD.STRD_ITEM_SEQ,
    RSLTD_ITEMS_CURSOR_RECORD.RSLTD_ITEM_SEQ,RSLTD_ITEMS_CURSOR_RECORD.RSLTD_QTY_BALC,NULL,RSLTD_ITEMS_CURSOR_RECORD.RSLTD_WGT_BALC);
    UPDATE BA_RPKG_RSLTD_ITEMS SET RSLTD_QTY_BALC = 0,RSLTD_WGT_BALC = 0
    WHERE PORT_CD = :BA_OUT_REQS.PORT_CD AND STRG_REQ_NBR = :BA_OUT_REQS.STRG_REQ_NBR
    AND STRG_REQ_DT = :BA_OUT_REQS.STRG_REQ_DT AND STRD_ITEM_SEQ = RSLTD_ITEMS_CURSOR_RECORD.STRD_ITEM_SEQ
    AND RSLTD_ITEM_SEQ = RSLTD_ITEMS_CURSOR_RECORD.RSLTD_ITEM_SEQ;
   END LOOP;
  END IF;
  MESSAGE_LEVEL := :SYSTEM.MESSAGE_LEVEL;
  :SYSTEM.MESSAGE_LEVEL := 25;
  COMMIT;
  :SYSTEM.MESSAGE_LEVEL := MESSAGE_LEVEL;
  GO_BLOCK('BA_STRG_REQ_ITEMS');
  EXECUTE_QUERY;
 END IF;
END;
```

#### BA_OUT_REQS.CANCEL_ALL_OUT_ITEMS · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `BA_OUT_REQS.CANCEL_ALL_OUT_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 77 total / 76 active (non-blank, non-comment)
- Built-ins: EXECUTE_QUERY, GO_BLOCK, COMMIT (DB)
- Program units (form): –
- Library / DB package calls: OUT_ITEMS_CURSOR_RECORD.OUT_ITEM_SEQ, RSLTD_ITEMS_CURSOR_RECORD.RSLTD_ITEM_SEQ, STR.DISPARBMSG, STRG_ITEMS_CURSOR_RECORD.STRD_ITEM_SEQ

```plsql
DECLARE
 ALERT_RET NUMBER;
 MESSAGE_LEVEL NUMBER;
 CURSOR OUT_ITEMS_CURSOR IS
  SELECT * FROM BA_OUT_ITEMS
  WHERE PORT_CD = :BA_OUT_REQS.PORT_CD AND OUT_REQ_NBR = :BA_OUT_REQS.OUT_REQ_NBR
  AND OUT_REQ_DT = :BA_OUT_REQS.OUT_REQ_DT
  AND (PORT_CD,OUT_REQ_NBR,OUT_REQ_DT,OUT_ITEM_SEQ) NOT IN
  (SELECT PORT_CD,NVL(EXIT_REQ_NBR,0),NVL(EXIT_REQ_DT,TO_DATE('1/1/1000','DD/MM/YYYY')),NVL(OUT_ITEM_SEQ,0) FROM SEA_DLVY_ITEMS);
 OUT_ITEMS_CURSOR_RECORD OUT_ITEMS_CURSOR%ROWTYPE;
 CURSOR STRG_ITEMS_CURSOR IS
  SELECT PORT_CD,STRG_REQ_NBR,STRG_REQ_DT,STRD_ITEM_SEQ,SUM(OUT_PKGS_QTY) AS QTY,SUM(OUT_PKGS_WGT) AS WGT
  FROM BA_OUT_ITEMS
  WHERE RSLTD_ITEM_SEQ IS NULL
  AND PORT_CD = :BA_OUT_REQS.PORT_CD AND OUT_REQ_NBR = :BA_OUT_REQS.OUT_REQ_NBR
  AND OUT_REQ_DT = :BA_OUT_REQS.OUT_REQ_DT
  GROUP BY PORT_CD,STRG_REQ_NBR,STRG_REQ_DT,STRD_ITEM_SEQ;
 STRG_ITEMS_CURSOR_RECORD STRG_ITEMS_CURSOR%ROWTYPE;
 CURSOR RSLTD_ITEMS_CURSOR IS
  SELECT PORT_CD,STRG_REQ_NBR,STRG_REQ_DT,STRD_ITEM_SEQ,RSLTD_ITEM_SEQ,SUM(OUT_PKGS_QTY) AS QTY,SUM(OUT_PKGS_WGT) AS WGT
  FROM BA_OUT_ITEMS
  WHERE RSLTD_ITEM_SEQ IS NOT NULL
  AND PORT_CD = :BA_OUT_REQS.PORT_CD AND OUT_REQ_NBR = :BA_OUT_REQS.OUT_REQ_NBR
  AND OUT_REQ_DT = :BA_OUT_REQS.OUT_REQ_DT
  GROUP BY PORT_CD,STRG_REQ_NBR,STRG_REQ_DT,STRD_ITEM_SEQ,RSLTD_ITEM_SEQ;
 RSLTD_ITEMS_CURSOR_RECORD RSLTD_ITEMS_CURSOR%ROWTYPE;
BEGIN
 --ALERT_RET := STR.DISPALERT('سوف يتم حذف جميع أصناف طلب الإخراج . إضغط نعم للاستمرار','USR_CONFIRM');
 ALERT_RET := STR.DISPARBMSG(18,395,'CONFIRM');
 IF ALERT_RET = ALERT_BUTTON1 THEN
  OPEN STRG_ITEMS_CURSOR;
  IF STRG_ITEMS_CURSOR%ISOPEN THEN
   LOOP
    FETCH STRG_ITEMS_CURSOR INTO STRG_ITEMS_CURSOR_RECORD;
    EXIT WHEN STRG_ITEMS_CURSOR%NOTFOUND OR STRG_ITEMS_CURSOR%NOTFOUND IS NULL;
    UPDATE BA_STRG_REQ_ITEMS SET PKGS_QTY_BALC = STRG_ITEMS_CURSOR_RECORD.QTY
                                ,PKGS_WGT_BALC = STRG_ITEMS_CURSOR_RECORD.WGT
    WHERE BA_STRG_REQ_ITEMS.PORT_CD = STRG_ITEMS_CURSOR_RECORD.PORT_CD
    AND BA_STRG_REQ_ITEMS.STRG_REQ_NBR = STRG_ITEMS_CURSOR_RECORD.STRG_REQ_NBR
    AND BA_STRG_REQ_ITEMS.STRG_REQ_DT = STRG_ITEMS_CURSOR_RECORD.STRG_REQ_DT
    AND BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ = STRG_ITEMS_CURSOR_RECORD.STRD_ITEM_SEQ;
   END LOOP;
  END IF;
  OPEN RSLTD_ITEMS_CURSOR;
  IF RSLTD_ITEMS_CURSOR%ISOPEN THEN
   LOOP
    FETCH RSLTD_ITEMS_CURSOR INTO RSLTD_ITEMS_CURSOR_RECORD;
    EXIT WHEN RSLTD_ITEMS_CURSOR%NOTFOUND OR RSLTD_ITEMS_CURSOR%NOTFOUND IS NULL;
    UPDATE BA_RPKG_RSLTD_ITEMS SET RSLTD_QTY_BALC = RSLTD_ITEMS_CURSOR_RECORD.QTY
                                ,RSLTD_WGT_BALC = RSLTD_ITEMS_CURSOR_RECORD.WGT
    WHERE BA_RPKG_RSLTD_ITEMS.PORT_CD = RSLTD_ITEMS_CURSOR_RECORD.PORT_CD
    AND BA_RPKG_RSLTD_ITEMS.STRG_REQ_NBR = RSLTD_ITEMS_CURSOR_RECORD.STRG_REQ_NBR
    AND BA_RPKG_RSLTD_ITEMS.STRG_REQ_DT = RSLTD_ITEMS_CURSOR_RECORD.STRG_REQ_DT
    AND BA_RPKG_RSLTD_ITEMS.STRD_ITEM_SEQ = RSLTD_ITEMS_CURSOR_RECORD.STRD_ITEM_SEQ
    AND BA_RPKG_RSLTD_ITEMS.RSLTD_ITEM_SEQ = RSLTD_ITEMS_CURSOR_RECORD.RSLTD_ITEM_SEQ;
   END LOOP;
  END IF;
  OPEN OUT_ITEMS_CURSOR;
  IF OUT_ITEMS_CURSOR%ISOPEN THEN
   LOOP
    FETCH OUT_ITEMS_CURSOR INTO OUT_ITEMS_CURSOR_RECORD;
    EXIT WHEN OUT_ITEMS_CURSOR%NOTFOUND OR OUT_ITEMS_CURSOR%NOTFOUND IS NULL;
    DELETE FROM BA_OUT_ITEMS
    WHERE BA_OUT_ITEMS.PORT_CD = OUT_ITEMS_CURSOR_RECORD.PORT_CD
    AND BA_OUT_ITEMS.OUT_REQ_NBR = OUT_ITEMS_CURSOR_RECORD.OUT_REQ_NBR
    AND BA_OUT_ITEMS.OUT_REQ_DT = OUT_ITEMS_CURSOR_RECORD.OUT_REQ_DT
    AND BA_OUT_ITEMS.OUT_ITEM_SEQ = OUT_ITEMS_CURSOR_RECORD.OUT_ITEM_SEQ;
   END LOOP;
  END IF;
  MESSAGE_LEVEL := :SYSTEM.MESSAGE_LEVEL;
  :SYSTEM.MESSAGE_LEVEL := 25;
  COMMIT;
  :SYSTEM.MESSAGE_LEVEL := MESSAGE_LEVEL;
  GO_BLOCK('BA_STRG_REQ_ITEMS');
  EXECUTE_QUERY;
 END IF;
END;
```

#### BA_OUT_REQS.PRESENT_TO_CUSTOMS · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `BA_OUT_REQS.PRESENT_TO_CUSTOMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 17 total / 14 active (non-blank, non-comment)
- Built-ins: DO_KEY, RAISE FORM_TRIGGER_FAILURE
- Program units (form): SET_OUT_ORDER_STATUS
- Library / DB package calls: STR.DISPARBMSG

```plsql
DECLARE
 OUT_ITEM_COUNT NUMBER;
BEGIN
 SELECT COUNT(*) INTO OUT_ITEM_COUNT FROM BA_OUT_ITEMS
 WHERE PORT_CD = :BA_OUT_REQS.PORT_CD AND OUT_REQ_NBR = :BA_OUT_REQS.OUT_REQ_NBR
 AND OUT_REQ_DT = :BA_OUT_REQS.OUT_REQ_DT;
 IF OUT_ITEM_COUNT = 0 THEN
  --MESSAGE('لا يوجد أصناف إخراج بالطلب');
  --MESSAGE('لا يوجد أصناف إخراج بالطلب');
  STR.DISPARBMSG(18,350,'ERROR');
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
 :BA_OUT_REQS.REQ_STA_CD := 2;
 DO_KEY('COMMIT_FORM');
 --SHOW_BUTTONS;
 SET_OUT_ORDER_STATUS;
END;
```

#### BA_OUT_REQS.REJECT · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `BA_OUT_REQS.REJECT` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 6 total / 5 active (non-blank, non-comment)
- Built-ins: DO_KEY
- Program units (form): SET_OUT_ORDER_STATUS
- Library / DB package calls: –

```plsql
BEGIN
 :BA_OUT_REQS.REQ_STA_CD := 3;
 DO_KEY('COMMIT_FORM');
 --SHOW_BUTTONS;
 SET_OUT_ORDER_STATUS;
END;
```

#### BA_OUT_REQS.ACCEPT · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `BA_OUT_REQS.ACCEPT` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 6 total / 5 active (non-blank, non-comment)
- Built-ins: DO_KEY
- Program units (form): SET_OUT_ORDER_STATUS
- Library / DB package calls: –

```plsql
BEGIN
 :BA_OUT_REQS.REQ_STA_CD := 4;
 DO_KEY('COMMIT_FORM');
 --SHOW_BUTTONS;
 SET_OUT_ORDER_STATUS;
END;
```

#### BA_OUT_REQS.CORRECT · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `BA_OUT_REQS.CORRECT` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 13 total / 11 active (non-blank, non-comment)
- Built-ins: DO_KEY, RAISE FORM_TRIGGER_FAILURE
- Program units (form): SET_OUT_ORDER_STATUS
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
 :BA_OUT_REQS.REQ_STA_CD := 2;
 DO_KEY('COMMIT_FORM');
 --SHOW_BUTTONS;
 SET_OUT_ORDER_STATUS;
END;
```

#### BA_OUT_REQS.OUT_REF_NBR · KEY-LISTVAL

- Level: Item · Owner: `BA_OUT_REQS.OUT_REF_NBR` · Execution hierarchy: default (Override)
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

#### BA_OUT_REQS.IVR_NBR · KEY-LISTVAL

- Level: Item · Owner: `BA_OUT_REQS.IVR_NBR` · Execution hierarchy: default (Override)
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

#### BA_OUT_REQS.COLL_ORDR_STA · KEY-LISTVAL

- Level: Item · Owner: `BA_OUT_REQS.COLL_ORDR_STA` · Execution hierarchy: default (Override)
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

#### BA_OUT_REQS.SHPG_AGNT_NBR · KEY-LISTVAL

- Level: Item · Owner: `BA_OUT_REQS.SHPG_AGNT_NBR` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEMS.STRG_REQ_NBR · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.STRG_REQ_NBR` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEMS.STRG_REQ_NBR · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.STRG_REQ_NBR` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 55 total / 47 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): CALL_STRG_REQ_NBR_LOV
- Library / DB package calls: STR.DISPALERT, STR.DISPARBMSG

```plsql
DECLARE
 STRG_REQ_COUNT NUMBER;
 VAR_STRG_DIRECTION_CD NUMBER;
 VAR_GOODS_ORIGIN_CD  NUMBER  :=0;
BEGIN
 IF :BA_STRG_REQ_ITEMS.STRG_REQ_NBR IS NOT NULL THEN
  IF :BA_STRG_REQ_ITEMS.STRG_REQ_DT IS NULL THEN
   SELECT COUNT(*) INTO STRG_REQ_COUNT FROM BA_STRG_REQS WHERE PORT_CD = :BA_OUT_REQS.PORT_CD AND STRG_REQ_NBR = :BA_STRG_REQ_ITEMS.STRG_REQ_NBR AND REQ_STA_CD = 4;
  ELSE
   SELECT COUNT(*) INTO STRG_REQ_COUNT FROM BA_STRG_REQS WHERE PORT_CD = :BA_OUT_REQS.PORT_CD AND STRG_REQ_NBR = :BA_STRG_REQ_ITEMS.STRG_REQ_NBR AND STRG_REQ_DT = :BA_STRG_REQ_ITEMS.STRG_REQ_DT AND REQ_STA_CD = 4;
  END IF;
  IF STRG_REQ_COUNT = 0 THEN
   --MESSAGE('رقم التخزين غير صحيح');
   --MESSAGE('رقم التخزين غير صحيح');
   STR.DISPARBMSG(18,305,'ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  ELSIF STRG_REQ_COUNT = 1 THEN
   IF :BA_STRG_REQ_ITEMS.STRG_REQ_DT IS NULL THEN
    SELECT STRG_REQ_DT,STRG_DIRECTION_CD,GOODS_ORIGIN_CD INTO :BA_STRG_REQ_ITEMS.STRG_REQ_DT,VAR_STRG_DIRECTION_CD,VAR_GOODS_ORIGIN_CD
    FROM BA_STRG_REQS
    WHERE PORT_CD = :BA_OUT_REQS.PORT_CD AND STRG_REQ_NBR = :BA_STRG_REQ_ITEMS.STRG_REQ_NBR AND REQ_STA_CD = 4;
   END IF;
   IF :BA_STRG_REQ_ITEMS.STRG_REQ_DT > :BA_OUT_REQS.OUT_REQ_DT THEN
    --MESSAGE('تاريخ الطلب يجب أن يكون لاحقا لتاريخ التخزين');
    --MESSAGE('تاريخ الطلب يجب أن يكون لاحقا لتاريخ التخزين');
    STR.DISPARBMSG(18,380,'ERROR');
    RAISE FORM_TRIGGER_FAILURE;
   END IF;

   IF VAR_STRG_DIRECTION_CD = 4 AND :BA_OUT_REQS.OUT_DIRECTION_CD <> 4 THEN
    STR.DISPALERT('سبب الخروج يجب أن يكون مسافنة','ERROR');
    RAISE FORM_TRIGGER_FAILURE;
   END IF;
   IF VAR_GOODS_ORIGIN_CD = 1 AND :BA_OUT_REQS.OUT_DIRECTION_CD = 3 THEN
    STR.DISPALERT('سبب الخروج لا يجب أن يكون التصدير بينما جهة ورود البضاعة الساحة الجمركية','ERROR');
    RAISE FORM_TRIGGER_FAILURE;
   END IF;

   IF VAR_GOODS_ORIGIN_CD = 2 AND :BA_OUT_REQS.OUT_DIRECTION_CD = 1 THEN
    	STR.DISPALERT('سبب الخروج لا يجب أن يكون ترسيم الاستيراد بينما جهة ورود البضاعة من داخل المملكة','ERROR');
    	RAISE FORM_TRIGGER_FAILURE;
    ELSIF VAR_GOODS_ORIGIN_CD = 2 AND :BA_OUT_REQS.OUT_DIRECTION_CD = 4 THEN
    	STR.DISPALERT('سبب الخروج لا يجب أن يكون المسافنة بينما جهة ورود البضاعة من داخل المملكة','ERROR');
    	RAISE FORM_TRIGGER_FAILURE;
    ELSIF VAR_GOODS_ORIGIN_CD = 2 AND :BA_OUT_REQS.OUT_DIRECTION_CD = 5 THEN
    	STR.DISPALERT('سبب الخروج لا يجب أن يكون دخول مؤقت بينما جهة ورود البضاعة من داخل المملكة','ERROR');
    	RAISE FORM_TRIGGER_FAILURE;

   END IF;

  ELSIF STRG_REQ_COUNT > 1 THEN
   CALL_STRG_REQ_NBR_LOV;
  END IF;
 END IF;
END;
```

#### BA_STRG_REQ_ITEMS.STRG_REQ_LOV · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.STRG_REQ_LOV` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ` · Execution hierarchy: default (Override)
- Lines: 37 total / 35 active (non-blank, non-comment)
- Built-ins: GET_BLOCK_PROPERTY, GET_ITEM_PROPERTY, GET_RECORD_PROPERTY, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CALL_STRD_ITEM_SEQ_LOV
- Library / DB package calls: –

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
DECLARE
	V_DISP_LOV BOOLEAN := FALSE;
BEGIN
IF :SYSTEM.MODE <> 'ENTER-QUERY' THEN
	IF Get_Record_Property(:SYSTEM.CURSOR_RECORD,:SYSTEM.CURSOR_BLOCK,STATUS) IN ('NEW', 'INSERT') THEN
		IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, INSERT_ALLOWED) = 'TRUE' THEN
				IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, ENABLED) = 'TRUE' THEN
					IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, INSERT_ALLOWED) = 'TRUE' THEN
								V_DISP_LOV := TRUE;
					END IF;
				END IF;
		END IF;
	ELSE
		IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, UPDATE_ALLOWED) = 'TRUE'	THEN
				IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, ENABLED) = 'TRUE' THEN
					IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, UPDATE_ALLOWED) = 'TRUE' THEN
								V_DISP_LOV := TRUE;
					END IF;
				END IF;
		END IF;
	END IF;
ELSE
	IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, QUERY_ALLOWED) = 'TRUE' THEN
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
 CALL_STRD_ITEM_SEQ_LOV;
END;
```

#### BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 97 total / 91 active (non-blank, non-comment)
- Built-ins: MESSAGE, NAME_IN, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CGUV$CHK_SRI_PK
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE, INTRFACE.MAKE_FIELD_ENTRABLE, STR.DISPARBMSG

```plsql
DECLARE
 STRD_ITEM_COUNT NUMBER;
 TEMP_VAR NUMBER := 0;
 REQ_NBR NUMBER;
 REQ_DT DATE;
BEGIN
 IF :BA_STRG_REQ_ITEMS.STRG_REQ_NBR IS NULL OR :BA_STRG_REQ_ITEMS.STRG_REQ_DT IS NULL THEN
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
 SELECT COUNT(*) INTO STRD_ITEM_COUNT FROM BA_STRG_REQ_ITEMS
 WHERE PORT_CD = :BA_OUT_REQS.PORT_CD AND STRG_REQ_NBR = :BA_STRG_REQ_ITEMS.STRG_REQ_NBR
 AND STRG_REQ_DT = :BA_STRG_REQ_ITEMS.STRG_REQ_DT AND STRD_ITEM_SEQ = :BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ;
 IF STRD_ITEM_COUNT = 0 THEN
  --MESSAGE('مسلسل صنف التخزين غير صحيح');
  --MESSAGE('مسلسل صنف التخزين غير صحيح');
  STR.DISPARBMSG(18,193,'ERROR');
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
 SELECT NVL(REPKG_REQ_NBR,0) INTO TEMP_VAR  FROM BA_STRG_REQ_ITEMS
 WHERE PORT_CD = :BA_OUT_REQS.PORT_CD AND STRG_REQ_NBR = :BA_STRG_REQ_ITEMS.STRG_REQ_NBR AND
       STRG_REQ_DT = :BA_STRG_REQ_ITEMS.STRG_REQ_DT AND STRD_ITEM_SEQ = :BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ;
 IF TEMP_VAR = 0 THEN
  SELECT PKGS_QTY_BALC INTO TEMP_VAR FROM BA_STRG_REQ_ITEMS
  WHERE PORT_CD = :BA_OUT_REQS.PORT_CD AND STRG_REQ_NBR = :BA_STRG_REQ_ITEMS.STRG_REQ_NBR AND
        STRG_REQ_DT = :BA_STRG_REQ_ITEMS.STRG_REQ_DT AND STRD_ITEM_SEQ = :BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ;
  IF TEMP_VAR = 0 THEN
   SELECT COUNT(1) INTO TEMP_VAR FROM DUAL WHERE EXISTS
   (SELECT 1 FROM BA_OUT_ITEMS WHERE
    PORT_CD = :BA_OUT_REQS.PORT_CD AND OUT_REQ_NBR = :BA_OUT_REQS.OUT_REQ_NBR AND
    OUT_REQ_DT = :BA_OUT_REQS.OUT_REQ_DT AND STRG_REQ_NBR = :BA_STRG_REQ_ITEMS.STRG_REQ_NBR AND
    STRG_REQ_DT = :BA_STRG_REQ_ITEMS.STRG_REQ_DT AND STRD_ITEM_SEQ = :BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ);
   IF TEMP_VAR = 0 THEN
    SELECT OUT_REQ_NBR,OUT_REQ_DT INTO REQ_NBR,REQ_DT FROM BA_OUT_ITEMS
    WHERE PORT_CD = :BA_OUT_REQS.PORT_CD AND
          STRG_REQ_NBR = :BA_STRG_REQ_ITEMS.STRG_REQ_NBR AND
          STRG_REQ_DT = :BA_STRG_REQ_ITEMS.STRG_REQ_DT AND
          STRD_ITEM_SEQ = :BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ AND
          ROWNUM < 2;
    MESSAGE('هذا الصنف تم إخراجه في طلب إخراج آخر برقم ' || REQ_NBR || ' بتاريخ ' || TO_CHAR(REQ_DT,'MI-MM-RRRR'));
    MESSAGE('هذا الصنف تم إخراجه في طلب إخراج آخر برقم ' || REQ_NBR || ' بتاريخ ' || TO_CHAR(REQ_DT,'MI-MM-RRRR'));
    RAISE FORM_TRIGGER_FAILURE;
   END IF;
  END IF;
 ELSE
  SELECT COUNT(1) INTO TEMP_VAR FROM DUAL WHERE EXISTS(
  SELECT 1 FROM BA_RPKG_RSLTD_ITEMS
  WHERE PORT_CD = :BA_OUT_REQS.PORT_CD AND STRG_REQ_NBR = :BA_STRG_REQ_ITEMS.STRG_REQ_NBR AND
        STRG_REQ_DT = :BA_STRG_REQ_ITEMS.STRG_REQ_DT AND STRD_ITEM_SEQ = :BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ AND
        RSLTD_QTY_BALC > 0);
  IF TEMP_VAR = 0 THEN
   BEGIN
    SELECT OUT_REQ_NBR,OUT_REQ_DT INTO REQ_NBR,REQ_DT FROM BA_OUT_ITEMS
    WHERE PORT_CD = :BA_OUT_REQS.PORT_CD AND
          STRG_REQ_NBR = :BA_STRG_REQ_ITEMS.STRG_REQ_NBR AND
          STRG_REQ_DT = :BA_STRG_REQ_ITEMS.STRG_REQ_DT AND
          STRD_ITEM_SEQ = :BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ AND
          (OUT_REQ_NBR <> :BA_OUT_REQS.OUT_REQ_NBR OR OUT_REQ_DT <> :BA_OUT_REQS.OUT_REQ_DT) AND
          ROWNUM < 2;
    IF REQ_NBR IS NOT NULL THEN
     MESSAGE('هذا الصنف تم إخراجه في طلب إخراج آخر برقم ' || REQ_NBR || ' بتاريخ ' || TO_CHAR(REQ_DT,'MI-MM-RRRR'));
     MESSAGE('هذا الصنف تم إخراجه في طلب إخراج آخر برقم ' || REQ_NBR || ' بتاريخ ' || TO_CHAR(REQ_DT,'MI-MM-RRRR'));
     RAISE FORM_TRIGGER_FAILURE;
    END IF;
   EXCEPTION
    WHEN NO_DATA_FOUND THEN
     NULL;
   END;
  END IF;
 END IF;
 :GLOBAL.EXEC_QUERY_NOW := 1;
 :GLOBAL.STRG_REQ_NBR := :BA_STRG_REQ_ITEMS.STRG_REQ_NBR;
 :GLOBAL.STRG_REQ_DT := :BA_STRG_REQ_ITEMS.STRG_REQ_DT;
 :GLOBAL.STRD_ITEM_SEQ := :BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ;
 INTRFACE.MAKE_FIELD_ENTRABLE('BA_STRG_REQ_ITEMS.L_BSC_CNTNR_MRK',TRUE);
END;
-- --> 11/11/2010 AHMED A-MONIM  ASSIGN QTY, WGT
  --GO_ITEM('OUT_PKGS_QTY'); STOPPED FROM NABIL @29-10-2017
/* CGUV$CHK_KEYS_ON_VAL_FLD */
/* Check item value against unique or primary key */
BEGIN
  IF (name_in('BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ') IS NOT NULL OR name_in('BA_STRG_REQ_ITEMS.STRG_REQ_NBR') IS NOT NULL OR name_in('BA_STRG_REQ_ITEMS.STRG_REQ_DT') IS NOT NULL OR name_in('BA_STRG_REQ_ITEMS.PORT_CD') IS NOT NULL) THEN
  CGUV$CHK_SRI_PK(
    :BA_STRG_REQ_ITEMS.PORT_CD          /* IN : Item value                                                                                                                                                                                  */
   ,:BA_STRG_REQ_ITEMS.STRG_REQ_DT      /* IN : Item value                                                                                                                                                                                  */
   ,:BA_STRG_REQ_ITEMS.STRG_REQ_NBR     /* IN : Item value                                                                                                                                                                                  */
   ,:BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ);  /* IN : Item value                                                                                                                                                                                  */
  Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'STRD_ITEM_SEQ,STRG_REQ_NBR,STRG_REQ_DT,P' ), 'E', 'OFG', 6);
  Des$Form_errors.RAISE_FAILURE;
  ELSE
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(78, '<p1> must be entered', 'مسلسل' ), 'E', 'OFG', 78);
      Des$Form_errors.RAISE_FAILURE;
  END IF;
EXCEPTION
  WHEN NO_DATA_FOUND THEN NULL;
  WHEN OTHERS THEN
    CGTE$OTHER_EXCEPTIONS;
END;
```

#### BA_STRG_REQ_ITEMS.STRG_ITEM_LOV · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.STRG_ITEM_LOV` · Execution hierarchy: default (Override)
- Lines: 6 total / 4 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): CALL_STRD_ITEM_SEQ_LOV
- Library / DB package calls: –

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
NULL;

BEGIN
 CALL_STRD_ITEM_SEQ_LOV;
END;
```

#### BA_STRG_REQ_ITEMS.GDS_DESC · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.GDS_DESC` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEMS.L_BSC_CNTNR_MRK · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.L_BSC_CNTNR_MRK` · Execution hierarchy: default (Override)
- Lines: 46 total / 43 active (non-blank, non-comment)
- Built-ins: GET_BLOCK_PROPERTY, GET_ITEM_PROPERTY, GET_RECORD_PROPERTY, LIST_VALUES, NAME_IN, RAISE FORM_TRIGGER_FAILURE
- Program units (form): CGSF$CLR_BA_STRG_REQ_ITEMS_SRI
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
  IF (name_in('BA_STRG_REQ_ITEMS.L_BSC_CNTNR_MRK') IS NULL) THEN
    BEGIN
      CGSF$CLR_BA_STRG_REQ_ITEMS_SRI;
    EXCEPTION
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
  list_values;
END;
```

#### BA_STRG_REQ_ITEMS.L_BSC_CNTNR_MRK · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.L_BSC_CNTNR_MRK` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 36 total / 31 active (non-blank, non-comment)
- Built-ins: NAME_IN
- Program units (form): CGFK$LKP_BA_STRG_REQ_ITEMS_SRI, CGSF$CLR_BA_STRG_REQ_ITEMS_SRI
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE

```plsql
/* CGFK$WVI_CLR_DEPS_OVF */
/* Clear dependent items, if this item is null. */
BEGIN
  IF (name_in('BA_STRG_REQ_ITEMS.L_BSC_CNTNR_MRK') IS NULL) THEN
    IF (:SYSTEM.RECORD_STATUS = 'NEW') THEN
      RETURN;
    END IF;
    BEGIN
      CGSF$CLR_BA_STRG_REQ_ITEMS_SRI;
    EXCEPTION
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
END;

/* CGFK$VALDIDATE_FK_OVF */
/* Check that foreign key value exists in referenced table */
BEGIN
  IF (name_in('BA_STRG_REQ_ITEMS.L_BSC_CNTNR_MRK') IS NOT NULL) THEN
      BEGIN
        CGFK$LKP_BA_STRG_REQ_ITEMS_SRI(
          TRUE                                 /* IN : Is the trigger item level?                                                                                                                                                             */
         ,:BA_STRG_REQ_ITEMS.STRD_CNTNR_SEQ    /* MOD: Value in Item :BA_STRG_REQ_ITEMS.STRD_CNTNR_SEQ.                                                                                                                                       */
         ,:BA_STRG_REQ_ITEMS.PORT_CD           /* MOD: Value in Item :BA_STRG_REQ_ITEMS.PORT_CD.                                                                                                                                              */
         ,:BA_STRG_REQ_ITEMS.STRG_REQ_DT       /* MOD: Value in Item :BA_STRG_REQ_ITEMS.STRG_REQ_DT.                                                                                                                                          */
         ,:BA_STRG_REQ_ITEMS.STRG_REQ_NBR  );  /* MOD: Value in Item :BA_STRG_REQ_ITEMS.STRG_REQ_NBR.                                                                                                                                         */
      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          Des$Form_errors.PUSH('مسلسل حاوية غير موجود', 'E', 'OFG', 0);
          Des$Form_errors.RAISE_FAILURE;
        WHEN OTHERS THEN
          CGTE$OTHER_EXCEPTIONS;
      END;
  END IF;
END;
```

#### BA_STRG_REQ_ITEMS.L_BSC_CNTNR_MRK · WHEN-NEW-ITEM-INSTANCE

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.L_BSC_CNTNR_MRK` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 14 total / 14 active (non-blank, non-comment)
- Built-ins: CLEAR_BLOCK, EXECUTE_QUERY, GO_BLOCK, GO_ITEM
- Program units (form): –
- Library / DB package calls: INTRFACE.MAKE_FIELD_ENTRABLE

```plsql
DECLARE
 MESSAGE_LEVEL NUMBER := :SYSTEM.MESSAGE_LEVEL;
BEGIN
 CLEAR_BLOCK(NO_VALIDATE);
 EXECUTE_QUERY;
 IF :BA_OUT_REQS.OUT_REQ_NBR IS NOT NULL THEN
  :SYSTEM.MESSAGE_LEVEL := 25;
  GO_BLOCK('BA_OUT_ITEMS');
  EXECUTE_QUERY;
  :SYSTEM.MESSAGE_LEVEL := MESSAGE_LEVEL;
 END IF;
 GO_ITEM('BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ');
 INTRFACE.MAKE_FIELD_ENTRABLE('BA_STRG_REQ_ITEMS.L_BSC_CNTNR_MRK',FALSE);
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

#### BA_STRG_REQ_ITEMS.STRD_PT_PKG_TYPE_DESC · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.STRD_PT_PKG_TYPE_DESC` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEMS.PKGS_WGT_BALC · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.PKGS_WGT_BALC` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEMS.MFST_TYPE · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.MFST_TYPE` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEMS.MFST_NBR · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.MFST_NBR` · Execution hierarchy: default (Override)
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

#### BA_STRG_REQ_ITEMS.BL_SEQ · KEY-LISTVAL

- Level: Item · Owner: `BA_STRG_REQ_ITEMS.BL_SEQ` · Execution hierarchy: default (Override)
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

#### BA_RPKG_RSLTD_ITEMS.RSLTD_ITEM_SEQ · KEY-LISTVAL

- Level: Item · Owner: `BA_RPKG_RSLTD_ITEMS.RSLTD_ITEM_SEQ` · Execution hierarchy: default (Override)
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

#### BA_RPKG_RSLTD_ITEMS.PKG_TYPE_CD · KEY-LISTVAL

- Level: Item · Owner: `BA_RPKG_RSLTD_ITEMS.PKG_TYPE_CD` · Execution hierarchy: default (Override)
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

#### BA_RPKG_RSLTD_ITEMS.RSLTD_QTY · KEY-LISTVAL

- Level: Item · Owner: `BA_RPKG_RSLTD_ITEMS.RSLTD_QTY` · Execution hierarchy: default (Override)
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

#### BA_RPKG_RSLTD_ITEMS.RSLTD_QTY_BALC · KEY-LISTVAL

- Level: Item · Owner: `BA_RPKG_RSLTD_ITEMS.RSLTD_QTY_BALC` · Execution hierarchy: default (Override)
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

#### BA_RPKG_RSLTD_ITEMS.RSLTD_WGT · KEY-LISTVAL

- Level: Item · Owner: `BA_RPKG_RSLTD_ITEMS.RSLTD_WGT` · Execution hierarchy: default (Override)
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

#### BA_RPKG_RSLTD_ITEMS.RSLTD_WGT_BALC · KEY-LISTVAL

- Level: Item · Owner: `BA_RPKG_RSLTD_ITEMS.RSLTD_WGT_BALC` · Execution hierarchy: default (Override)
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

#### BA_OUT_ITEMS.OUT_ITEM_SEQ · KEY-LISTVAL

- Level: Item · Owner: `BA_OUT_ITEMS.OUT_ITEM_SEQ` · Execution hierarchy: default (Override)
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

#### BA_OUT_ITEMS.VSSL_ITEM_SEQ · KEY-LISTVAL

- Level: Item · Owner: `BA_OUT_ITEMS.VSSL_ITEM_SEQ` · Execution hierarchy: default (Override)
- Lines: 37 total / 35 active (non-blank, non-comment)
- Built-ins: GET_BLOCK_PROPERTY, GET_ITEM_PROPERTY, GET_RECORD_PROPERTY, RAISE FORM_TRIGGER_FAILURE
- Program units (form): VSSL_BL_ITEMS_LOV
- Library / DB package calls: –

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
DECLARE
	V_DISP_LOV BOOLEAN := FALSE;
BEGIN
IF :SYSTEM.MODE <> 'ENTER-QUERY' THEN
	IF Get_Record_Property(:SYSTEM.CURSOR_RECORD,:SYSTEM.CURSOR_BLOCK,STATUS) IN ('NEW', 'INSERT') THEN
		IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, INSERT_ALLOWED) = 'TRUE' THEN
				IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, ENABLED) = 'TRUE' THEN
					IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, INSERT_ALLOWED) = 'TRUE' THEN
								V_DISP_LOV := TRUE;
					END IF;
				END IF;
		END IF;
	ELSE
		IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, UPDATE_ALLOWED) = 'TRUE'	THEN
				IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, ENABLED) = 'TRUE' THEN
					IF GET_ITEM_PROPERTY(:SYSTEM.CURSOR_ITEM, UPDATE_ALLOWED) = 'TRUE' THEN
								V_DISP_LOV := TRUE;
					END IF;
				END IF;
		END IF;
	END IF;
ELSE
	IF GET_BLOCK_PROPERTY(:SYSTEM.CURSOR_BLOCK, QUERY_ALLOWED) = 'TRUE' THEN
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
	VSSL_BL_ITEMS_LOV;
END;
```

#### BA_OUT_ITEMS.VSSL_ITEM_SEQ · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BA_OUT_ITEMS.VSSL_ITEM_SEQ` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 11 total / 11 active (non-blank, non-comment)
- Built-ins: RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: STR.DISPALERT

```plsql
DECLARE
	V_ACTL_QTY 	NUMBER;
	V_ACTL_WGT	NUMBER;
BEGIN
 IF :OUT_DIRECTION_CD IN (3) THEN
  IF :BA_OUT_ITEMS.VSSL_ITEM_SEQ IS NULL THEN
	STR.DISPALERT('يجب أدخال صنف البوليصه , برجاء الأختيار من القائمه','ERROR');
	RAISE FORM_TRIGGER_FAILURE;
  END IF;
 END IF;
END;
```

#### BA_OUT_ITEMS.VBI_BUT · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `BA_OUT_ITEMS.VBI_BUT` · Execution hierarchy: default (Override)
- Lines: 7 total / 5 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
NULL;

BEGIN
  go_item('BA_OUT_ITEMS.VSSL_ITEM_SEQ');
  do_key('List_values');
END;
```

#### BA_OUT_ITEMS.OUT_PKGS_QTY · KEY-LISTVAL

- Level: Item · Owner: `BA_OUT_ITEMS.OUT_PKGS_QTY` · Execution hierarchy: default (Override)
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

#### BA_OUT_ITEMS.OUT_PKGS_QTY · WHEN-NEW-ITEM-INSTANCE

- Level: Item · Owner: `BA_OUT_ITEMS.OUT_PKGS_QTY` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 34 total / 31 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: –

```plsql
-- --> 11/11/2010 AHMED A-MONIM  ASSIGN QTY, WGT
DECLARE
	TEMP_VAR NUMBER;
BEGIN

BEGIN
	  SELECT COUNT(*) INTO TEMP_VAR
	  FROM BA_OUT_ITEMS WHERE
    PORT_CD 				= :BA_OUT_REQS.PORT_CD AND
    OUT_REQ_NBR 		= :BA_OUT_REQS.OUT_REQ_NBR AND
    OUT_REQ_DT 			= :BA_OUT_REQS.OUT_REQ_DT AND
    STRG_REQ_NBR 		= :BA_STRG_REQ_ITEMS.STRG_REQ_NBR AND
    STRG_REQ_DT 		= :BA_STRG_REQ_ITEMS.STRG_REQ_DT AND
    STRD_ITEM_SEQ 	= :BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ;
EXCEPTION
	WHEN OTHERS THEN NULL;
END;
   IF TEMP_VAR > 0 THEN NULL; ELSE
BEGIN
	SELECT PKGS_QTY_BALC,PKGS_WGT_BALC INTO :OUT_PKGS_QTY,:OUT_PKGS_WGT
  FROM BA_STRG_REQ_ITEMS
  WHERE
  PORT_CD 				= :BA_STRG_REQ_ITEMS.PORT_CD AND
  STRG_REQ_NBR 		= :BA_STRG_REQ_ITEMS.STRG_REQ_NBR AND
  STRG_REQ_DT 		= :BA_STRG_REQ_ITEMS.STRG_REQ_DT AND
  STRD_ITEM_SEQ 	= :BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ;
EXCEPTION
	WHEN OTHERS THEN NULL;
END;
   END IF;
 EXCEPTION
	WHEN OTHERS THEN NULL;
 END;
 -- --< 11/11/2010 AHMED A-MONIM  ASSIGN QTY, WGT
```

#### BA_OUT_ITEMS.OUT_PKGS_QTY · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BA_OUT_ITEMS.OUT_PKGS_QTY` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 48 total / 41 active (non-blank, non-comment)
- Built-ins: NAME_IN, RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: STR.DISPALERT, STR.DISPARBMSG

```plsql
DECLARE
	V_ACTL_QTY 	NUMBER;
	V_ACTL_WGT	NUMBER;
BEGIN
 IF :BA_OUT_ITEMS.OUT_PKGS_QTY <= 0 THEN
  --MESSAGE('الكمية المخرجة يجب أن تكون أكبر من الصفر');
  --MESSAGE('الكمية المخرجة يجب أن تكون أكبر من الصفر');
  STR.DISPARBMSG(18,360,'ERROR');
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
 IF :BA_OUT_ITEMS.OUT_PKGS_QTY - :BA_OUT_ITEMS.OUT_PKGS_QTY2 > NAME_IN(:GLOBAL.QTY_ITEM) THEN
  --MESSAGE('الكمية المخرجة يجب ألا تزيد على رصيد الكمية');
  --MESSAGE('الكمية المخرجة يجب ألا تزيد على رصيد الكمية');
  STR.DISPARBMSG(18,365,'ERROR');
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
 IF :BA_OUT_ITEMS.OUT_PKGS_QTY - :BA_OUT_ITEMS.OUT_PKGS_QTY2 = NAME_IN(:GLOBAL.QTY_ITEM) THEN
  :BA_OUT_ITEMS.OUT_PKGS_WGT := :BA_OUT_ITEMS.OUT_PKGS_WGT2 + NAME_IN(:GLOBAL.WGT_ITEM);
 END IF;
 IF :BA_OUT_REQS.OUT_DIRECTION_CD = 4 OR :BA_OUT_REQS.OUT_DIRECTION_CD = 6 THEN
  IF :BA_OUT_ITEMS.OUT_PKGS_QTY <> :BA_STRG_REQ_ITEMS.PKGS_QTY_BALC THEN
   STR.DISPALERT('يجب أن تكون الكمية المخرجة مساوية لرصيد الكمية في صنف التخزين','ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
 END IF;

 IF :OUT_DIRECTION_CD IN (3) THEN

 			BEGIN
				SELECT ACTL_QTY INTO V_ACTL_QTY FROM VSSL_BL_ITEMS
				WHERE  PORT_CD 		= :BA_OUT_REQS.PORT_CD
				AND    MFST_TYPE 	= :BA_OUT_REQS.MFST_TYPE
				AND    MFST_NBR		= :BA_OUT_REQS.MFST_NBR
				AND    MFST_DT		= :BA_OUT_REQS.MFST_DT
				AND    BL_SEQ			= :BA_OUT_REQS.BL_SEQ
				AND    ITEM_SEQ		= :BA_OUT_ITEMS.VSSL_ITEM_SEQ
				;
 				EXCEPTION WHEN NO_DATA_FOUND THEN
		   		STR.DISPALERT('برجاء التأكد من مسلسل صنف البوليصه','ERROR');
		   		RAISE FORM_TRIGGER_FAILURE;
			END;

	IF V_ACTL_QTY <> :BA_OUT_ITEMS.OUT_PKGS_QTY THEN
		STR.DISPALERT('يجب أن تكون الكمية المخرجة مساوية لكمية صنف البوليصه','ERROR');
		RAISE FORM_TRIGGER_FAILURE;
	END IF;
 END IF;
END;
```

#### BA_OUT_ITEMS.OUT_PKGS_WGT · KEY-LISTVAL

- Level: Item · Owner: `BA_OUT_ITEMS.OUT_PKGS_WGT` · Execution hierarchy: default (Override)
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

#### BA_OUT_ITEMS.OUT_PKGS_WGT · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `BA_OUT_ITEMS.OUT_PKGS_WGT` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 54 total / 44 active (non-blank, non-comment)
- Built-ins: NAME_IN, RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: STR.DISPALERT, STR.DISPARBMSG

```plsql
DECLARE
	V_ACTL_QTY 	NUMBER;
	V_ACTL_WGT	NUMBER;
BEGIN
 IF :BA_OUT_ITEMS.OUT_PKGS_WGT <= 0 THEN
  --MESSAGE('الوزن المخرج يجب أن يكون أكبر من الصفر');
  --MESSAGE('الوزن المخرج يجب أن يكون أكبر من الصفر');
  STR.DISPARBMSG(18,370,'ERROR');
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
 IF :BA_OUT_ITEMS.OUT_PKGS_WGT - :BA_OUT_ITEMS.OUT_PKGS_WGT2 > NAME_IN(:GLOBAL.WGT_ITEM) THEN
  --MESSAGE('الوزن المخرج يجب ألا يزيد على رصيد الوزن');
  --MESSAGE('الوزن المخرج يجب ألا يزيد على رصيد الوزن');
  STR.DISPARBMSG(18,375,'ERROR');
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
 IF :BA_OUT_ITEMS.OUT_PKGS_QTY - :BA_OUT_ITEMS.OUT_PKGS_QTY2 = NAME_IN(:GLOBAL.QTY_ITEM) THEN
  IF :BA_OUT_ITEMS.OUT_PKGS_WGT - :BA_OUT_ITEMS.OUT_PKGS_WGT2 <> NAME_IN(:GLOBAL.WGT_ITEM) THEN
   --MESSAGE('يجب أن يكون الوزن المخرج مساويا لرصيد الوزن');
   --MESSAGE('يجب أن يكون الوزن المخرج مساويا لرصيد الوزن');
   STR.DISPARBMSG(18,8,'ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
 END IF;
 IF :BA_OUT_REQS.OUT_DIRECTION_CD = 4 OR :BA_OUT_REQS.OUT_DIRECTION_CD = 6 THEN
  IF :BA_OUT_ITEMS.OUT_PKGS_WGT <> :BA_STRG_REQ_ITEMS.PKGS_WGT_BALC THEN
   STR.DISPALERT('يجب أن يكون الوزن المخرج مساويا لرصيد الوزن في صنف التخزين','ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
 END IF;


 IF :OUT_DIRECTION_CD IN (3) THEN
	BEGIN
	SELECT ACTL_WGT INTO V_ACTL_WGT FROM VSSL_BL_ITEMS
	WHERE  PORT_CD 	= :BA_OUT_REQS.PORT_CD
	AND    MFST_TYPE 	= :BA_OUT_REQS.MFST_TYPE
	AND    MFST_NBR	= :BA_OUT_REQS.MFST_NBR
	AND    MFST_DT	= :BA_OUT_REQS.MFST_DT
	AND    BL_SEQ	= :BA_OUT_REQS.BL_SEQ
	AND    ITEM_SEQ	= :BA_OUT_ITEMS.VSSL_ITEM_SEQ
	;

 	 EXCEPTION WHEN NO_DATA_FOUND THEN
	 STR.DISPALERT('برجاء التأكد من مسلسل صنف البوليصه','ERROR');
	 RAISE FORM_TRIGGER_FAILURE;
	END;
 	IF V_ACTL_WGT <> :BA_OUT_ITEMS.OUT_PKGS_WGT THEN
   		STR.DISPALERT('يجب أن يكون الوزن المخرج مساوي لوزن صنف البوليصه','ERROR');
   		RAISE FORM_TRIGGER_FAILURE;
 	END IF;
 END IF;

END;
```

#### BA_OUT_ITEMS.OUT_ITEM_RMRKS · KEY-LISTVAL

- Level: Item · Owner: `BA_OUT_ITEMS.OUT_ITEM_RMRKS` · Execution hierarchy: default (Override)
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

#### BA_OUT_ITEMS.STRD_ITEM_SEQ · KEY-LISTVAL

- Level: Item · Owner: `BA_OUT_ITEMS.STRD_ITEM_SEQ` · Execution hierarchy: default (Override)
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

#### BA_OUT_ITEMS.STRG_REQ_NBR · KEY-LISTVAL

- Level: Item · Owner: `BA_OUT_ITEMS.STRG_REQ_NBR` · Execution hierarchy: default (Override)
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

#### BA_OUT_ITEMS.PORT_CD · KEY-LISTVAL

- Level: Item · Owner: `BA_OUT_ITEMS.PORT_CD` · Execution hierarchy: default (Override)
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

#### BA_OUT_ITEMS.RSLTD_ITEM_SEQ · KEY-LISTVAL

- Level: Item · Owner: `BA_OUT_ITEMS.RSLTD_ITEM_SEQ` · Execution hierarchy: default (Override)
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
| CGDV$BA_STRG_REQ_ITEMS_MFST_TY | Valid values for نوع مانفست الباخرة | CGDV$MFST_TYPES | RV_LOW_VALUE → BA_STRG_REQ_ITEMS.MFST_TYPE | BA_STRG_REQ_ITEMS.MFST_TYPE | not in XML (item property `ValidateFromList` absent → default/OLB) | default/OLB |
| CGFK$BA_OUT_REQS_PORT_CD | Valid values for رمـــــز الجمرك | CGFK$BA_OUT_REQS_PORT_CD | PORT_CD → BA_OUT_REQS.PORT_CD | BA_OUT_REQS.PORT_CD | not in XML (item property `ValidateFromList` absent → default/OLB) | default/OLB |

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


#### CGFK$BA_OUT_REQS_PORT_CD
- Type: Query · Attached to LOV: yes
- Columns: PORT_CD Number(3)

```sql
SELECT BASR.PORT_CD  PORT_CD  /* CG$FK */
      ,BASR.STRG_REQ_NBR  STRG_REQ_NBR
      ,BASR.STRG_REQ_DT  STRG_REQ_DT
      ,BASR.GOODS_ORIGIN_CD  GOODS_ORIGIN_CD
      ,BASR.REQ_STA_CD  REQ_STA_CD2
FROM   BA_STRG_REQS BASR
```



## 8. Canvases & Windows

| Canvas | Type | Window | Size (W×H) | Viewport | Tab pages | Items shown | Subclassed from |
|---|---|---|---|---|---|---|---|
| LSIDE | Content (default) / OLB | default/OLB | – | – | – | 0: – | CIC_OLB.olb:LSIDE |
| EDI_MSG | Content (default) / OLB | default/OLB | – | – | – | 0: – | CIC_OLB.olb:EDI_MSG |
| TITLE | Content (default) / OLB | default/OLB | – | – | – | 0: – | CIC_OLB.olb:TITLE |
| TOOLBAR | Content (default) / OLB | default/OLB | – | – | – | 0: – | CIC_OLB.olb:TOOLBAR |
| CG$PAGE_1 | Content (default) / OLB | CGSO$WINDOW_1 | 8300×6400 | 0×6400 | – | 44: PORT_CD, L_SDP_PORT_NAME, REQ_STA_CD, OUT_REQ_NBR, OUT_LOV_BUT, OUT_REQ_DT, OUT_DIRECTION_CD, OUT_OWNR_NM, IMPR_NBR, IMPR_NBR_LOV_BUT, REQ_RMRKS, MFST_NBR, MNFST_LOV_BUT, MFST_TYPE, MFST_DT, BL_SEQ, BL_SEQ_BUT, STRG_REQ_NBR, STRG_REQ_LOV, STRG_REQ_DT, STRD_ITEM_SEQ, STRG_ITEM_LOV, GDS_DESC, L_BSC_CNTNR_MRK, ITEM_MARK, ACTL_QTY, STRD_PT_PKG_TYPE_DESC, PKGS_QTY_BALC, ACTL_WGT, PKGS_WGT_BALC, RSLTD_ITEM_SEQ, RSLTD_ITEM_DESC, PKG_TYPE_CD, RPKG_PT_PKG_TYPE_DESC, RSLTD_QTY, RSLTD_QTY_BALC, RSLTD_WGT, RSLTD_WGT_BALC, OUT_ITEM_SEQ, VSSL_ITEM_SEQ, VBI_BUT, OUT_PKGS_QTY, OUT_PKGS_WGT, OUT_ITEM_RMRKS | cic_olb.olb:CGSO$CANVAS |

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
| 6 | TERMINATE_FUN | Procedure | 17 / 7 | PU CHECK_EXPORT_CARGO, PU CHK_INV_ITEMS, PU CONFIRM_EXPORT_DECLARATION | – | – | NIB.TERMINATE_FUN |
| 7 | CHECK_EDI_MSG_LOV | Function | 26 / 9 | not referenced in XML code | – | – | NIB.CHECK_EDI_MSG_LOV |
| 8 | CHECK_EDI_MSG_TIMER | Function | 26 / 9 | not referenced in XML code | – | – | NIB.CHECK_EDI_MSG_TIMER |
| 9 | CHECK_EDI_ROLE_ID | Function | 42 / 9 | not referenced in XML code | – | – | NIB.CHECK_EDI_ROLE_ID |
| 10 | EDI_MSG_LOV | Procedure | 40 / 8 | not referenced in XML code | – | – | NIB.EDI_MSG_LOV |
| 11 | FOR_EDI_MSG | Procedure | 26 / 5 | not referenced in XML code | – | – | NIB.FOR_EDI_MSG |
| 12 | RETURN_MSG | Procedure | 19 / 6 | not referenced in XML code | – | – | NIB.RETURN_MSG |
| 13 | TURN_MSG | Procedure | 19 / 6 | not referenced in XML code | – | – | NIB.TURN_MSG |
| 14 | WHEN_TIMER_EXPIRED_MSG | Procedure | 32 / 8 | not referenced in XML code | – | – | NIB.WHEN_TIMER_EXPIRED_MSG |
| 15 | CG$WHEN_NEW_FORM_INSTANCE | Procedure | 23 / 14 | FORM.KEY-CLRFRM, FORM.WHEN-NEW-FORM-INSTANCE | – | CGBS$SET_QUERY_MODE, CGDV$POPULATE_DYNAMIC_LISTS | CGBS$.SET_RELATIONS, CGTE$OTHER_EXCEPTIONS |
| 16 | CGDV$POPULATE_DYNAMIC_LISTS | Procedure | 43 / 37 | PU CG$WHEN_NEW_FORM_INSTANCE | CREATE_GROUP_FROM_QUERY, DELETE_GROUP, POPULATE_GROUP, POPULATE_LIST | – | – |
| 17 | CGFK$QRY_BA_OUT_REQS_OTRQ_SDP_ | Procedure | 22 / 20 | BA_OUT_REQS.POST-QUERY | – | – | – |
| 18 | CGFK$CHK_BA_OUT_REQS_OTRQ_SDP_ | Procedure | 22 / 20 | BA_OUT_REQS.PORT_CD.WHEN-VALIDATE-ITEM | – | – | – |
| 19 | CG$SPSS4300_PROD_GLOBALS | Package Spec | 6 / 5 | BA_OUT_REQS.POST-QUERY, BA_OUT_REQS.PRE-QUERY, BA_RPKG_RSLTD_ITEMS.POST-QUERY, BA_RPKG_RSLTD_ITEMS.PRE-QUERY, BA_STRG_REQ_ITEMS.POST-QUERY, BA_STRG_REQ_ITEMS.PRE-QUERY | – | – | – |
| 20 | CGFK$QRY_BA_OUT_REQS_OTRQ_BASR | Procedure | 30 / 28 | BA_OUT_REQS.POST-QUERY | – | – | – |
| 21 | CGFK$CHK_BA_OUT_REQS_OTRQ_BASR | Procedure | 30 / 28 | BA_OUT_REQS.PORT_CD.WHEN-VALIDATE-ITEM | – | – | – |
| 22 | CGUV$CHK_OTRQ_PK | Procedure | 29 / 26 | BA_OUT_REQS.OUT_REQ_DT.WHEN-VALIDATE-ITEM, BA_OUT_REQS.PORT_CD.WHEN-VALIDATE-ITEM | – | – | CG$DUMMY |
| 23 | CGFK$CHK_BA_STRG_REQ_ITEMS_SRI | Procedure | 42 / 40 | not referenced in XML code | – | – | CG$DUMMY |
| 24 | CGFK$CHK_BA_STRG_REQ_ITEMS_2 | Procedure | 22 / 20 | not referenced in XML code | – | – | CG$DUMMY |
| 25 | CGFK$QRY_BA_STRG_REQ_ITEMS_SRI | Procedure | 22 / 20 | BA_STRG_REQ_ITEMS.POST-QUERY | – | – | – |
| 26 | CGFK$CHK_BA_STRG_REQ_ITEMS_3 | Procedure | 22 / 20 | not referenced in XML code | – | – | – |
| 27 | CGFK$QRY_BA_STRG_REQ_ITEMS_2 | Procedure | 32 / 30 | BA_STRG_REQ_ITEMS.POST-QUERY | – | – | – |
| 28 | CGFK$CHK_BA_STRG_REQ_ITEMS_4 | Procedure | 32 / 30 | not referenced in XML code | – | – | – |
| 29 | CGSF$CLR_BA_STRG_REQ_ITEMS_SRI | Procedure | 20 / 18 | BA_STRG_REQ_ITEMS.L_BSC_CNTNR_MRK.KEY-LISTVAL, BA_STRG_REQ_ITEMS.L_BSC_CNTNR_MRK.WHEN-VALIDATE-ITEM, BA_STRG_REQ_ITEMS.PRE-QUERY | – | – | – |
| 30 | CGFK$LKP_BA_STRG_REQ_ITEMS_SRI | Procedure | 32 / 29 | BA_STRG_REQ_ITEMS.L_BSC_CNTNR_MRK.WHEN-VALIDATE-ITEM | – | – | – |
| 31 | CGFK$CHK_BA_STRG_REQ_ITEMS_5 | Procedure | 28 / 26 | not referenced in XML code | – | – | CG$DUMMY |
| 32 | CGUV$CHK_SRI_PK | Procedure | 31 / 28 | BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ.WHEN-VALIDATE-ITEM | – | – | CG$DUMMY |
| 33 | CGFK$QRY_BA_RPKG_RSLTD_ITEMS_R | Procedure | 22 / 20 | BA_RPKG_RSLTD_ITEMS.POST-QUERY | – | – | – |
| 34 | CGFK$CHK_BA_OUT_ITEMS_OTI_SRI_ | Procedure | 36 / 34 | not referenced in XML code | – | – | CG$DUMMY |
| 35 | CGFK$CHK_BA_OUT_ITEMS_OTI_RRI_ | Procedure | 40 / 38 | not referenced in XML code | – | – | CG$DUMMY |
| 36 | CGFK$CHK_BA_OUT_ITEMS_OTI_OTRQ | Procedure | 28 / 26 | not referenced in XML code | – | – | CG$DUMMY |
| 37 | CGUV$CHK_OTI_PK | Procedure | 33 / 30 | not referenced in XML code | – | – | CG$DUMMY |
| 38 | CGSP$DERIVE_BA_OUT_ITEMS_OUT_I | Procedure | 26 / 24 | not referenced in XML code | – | – | – |
| 39 | CGRI$CHK_BA_OUT_REQS | Procedure | 31 / 26 | BA_OUT_REQS.KEY-DELREC | – | – | CG$DUMMY, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE |
| 40 | CGRI$CHK_BA_OUT_ITEMS | Procedure | 67 / 59 | not referenced in XML code | – | – | CG$DUMMY, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE |
| 41 | CGTE$CHECK_CONSTRAINT_VIO | Function | 47 / 39 | BA_OUT_ITEMS.ON-ERROR, BA_OUT_REQS.ON-ERROR, BA_RPKG_RSLTD_ITEMS.ON-ERROR, BA_STRG_REQ_ITEMS.ON-ERROR | – | – | CGTE$STRIP_CONSTRAINT, CGTE$STRIP_FIRST_ERROR, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH |
| 42 | CGBS$TOGGLE | Procedure | 24 / 15 | FORM.KEY-MENU | – | CGBS$MESSAGE_QUERY_MODE, CGBS$SET_QUERY_MODE | CGBS$.COORD_VISIBLE_BLKS, CGBS$.SET_RELATIONS |
| 43 | CGBS$SET_QUERY_MODE | Procedure | 7 / 5 | PU CG$WHEN_NEW_FORM_INSTANCE, PU CGBS$TOGGLE | – | – | – |
| 44 | CGBS$MESSAGE_QUERY_MODE | Procedure | 11 / 9 | PU CGBS$TOGGLE | – | – | DES$FORM_ERRORS.PUSH |
| 45 | VSSL_BL_ITEMS_LOV | Procedure | 43 / 35 | BA_OUT_ITEMS.VSSL_ITEM_SEQ.KEY-LISTVAL | ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, ID_NULL, NEXT_ITEM, RAISE FORM_TRIGGER_FAILURE | – | STR.DISPALERT |
| 46 | UPDATE_STATS_4_EXP_CNTRS | Procedure | 30 / 29 | PU CONFIRM_EXPORT_DECLARATION | – | – | – |
| 47 | UNCHECK_MOVING_BL | Procedure | 62 / 59 | PU EXEC_FUNS | – | – | BSRI.STRD_ITEM_SEQ |
| 48 | SHOW_VSSL_MNFST_LOV | Procedure | 14 / 12 | BA_OUT_REQS.MFST_NBR.KEY-LISTVAL, BA_OUT_REQS.MFST_NBR.WHEN-VALIDATE-ITEM | – | MNFST_LOV | – |
| 49 | SHOW_BUTTONS | Procedure | 44 / 44 | not referenced in XML code | GO_ITEM, SET_ITEM_PROPERTY | MAKE_ITEMS_REQUIRED | – |
| 50 | MNFST_LOV | Procedure | 36 / 29 | PU SHOW_VSSL_MNFST_LOV | ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, ID_NULL, RAISE FORM_TRIGGER_FAILURE | – | STR.DISPALERT |
| 51 | EXEC_FUNS | Procedure | 203 / 120 | PU EXECUTE_FUNCTION | ADD_PARAMETER, DO_KEY, GET_PARAMETER_LIST, ID_NULL, RAISE FORM_TRIGGER_FAILURE | ADJ_FUNS, CALL_OUT_ITEMS_LOV, CHECK_EXPORT_CARGO, CHECK_MOVING_BL, CHK_INV_ITEMS, CONFIRM_EXPORT_DECLARATION, DEL_ALL_ITEMS_PROC, OUT_ALL_ITEMS_PROC, OUT_SELECTED_ITEMS_PROC, SET_OUT_ORDER_STATUS, UNCHECK_MOVING_BL | ACTIVITY.ADD_ACTIVITY, STR.DISPALERT, STR.DISPARBMSG |
| 52 | DCLTN_IDEN | Procedure | 32 / 29 | not referenced in XML code | – | – | – |
| 53 | CONFIRM_EXPORT_DECLARATION | Procedure | 279 / 248 | PU EXEC_FUNS | COMMIT (DB) | CHK_INSTRUCTIONS, TERMINATE_FUN, UPDATE_STATS_4_EXP_CNTRS | ACTIVITY.ADD_ACTIVITY, CONSTS.GET_CONST_VAL, HIJDATE.CUR_HIJ_DATE, REVENUE.BALC_ADD_REC, REVENUE.BALC_CHECK_AMOUNT, STR.DISPALERT |
| 54 | CHK_INV_ITEMS | Procedure | 85 / 70 | PU EXEC_FUNS | – | TERMINATE_FUN | CONSTS.GET_CONST_VAL, STR.DISPALERT |
| 55 | CHK_INSTRUCTIONS | Function | 33 / 28 | PU CONFIRM_EXPORT_DECLARATION | – | – | DCLTN.CHK_INSTRUCTIONS, HIJDATE.CUR_HIJ_DATE |
| 56 | CHK_AGNT_INV | Procedure | 102 / 75 | BA_OUT_REQS.PRE-INSERT | RAISE FORM_TRIGGER_FAILURE | – | GNRL.GET_CUSTOMS_SETTING, HIJDATE_DB.HIJ_DATE_DIFF_IN_DAYS, HIJDATE_DB.TO_GREG, STR.DISPALERT |
| 57 | CHECK_MOVING_BL | Procedure | 82 / 75 | PU EXEC_FUNS | RAISE FORM_TRIGGER_FAILURE | – | BSRI.STRD_ITEM_SEQ, STR.DISPARBMSG |
| 58 | CHECK_EXPORT_CARGO | Procedure | 157 / 120 | PU EXEC_FUNS | – | TERMINATE_FUN | CONSTS.GET_CONST_VAL, STR.DISPALERT |
| 59 | CALL_OUT_ITEMS_LOV | Procedure | 39 / 34 | PU EXEC_FUNS | ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, ID_NULL, RAISE FORM_TRIGGER_FAILURE | – | STR.DISPALERT, STR.DISPARBMSG |
| 60 | ADJUST_ITEM_QTY_WGT | Procedure | 48 / 42 | FORM.POST-DATABASE-COMMIT | COPY, FORMS_DDL, NAME_IN | – | – |
| 61 | ADJ_FUNS | Procedure | 110 / 84 | BA_OUT_REQS.WHEN-NEW-RECORD-INSTANCE, FORM.KEY-F9, PU EXEC_FUNS, TOOLBAR.FUN_BUT.WHEN-MOUSE-DOWN | GET_RECORD_PROPERTY | – | TMPLT.DISABLE_ALL_FUNS, TMPLT.ENABLE_FUN |
| 62 | SET_OUT_ORDER_STATUS | Procedure | 150 / 127 | BA_OUT_REQS.ACCEPT.WHEN-BUTTON-PRESSED, BA_OUT_REQS.CORRECT.WHEN-BUTTON-PRESSED, BA_OUT_REQS.PRESENT_TO_CUSTOMS.WHEN-BUTTON-PRESSED, BA_OUT_REQS.REJECT.WHEN-BUTTON-PRESSED, BA_OUT_REQS.WHEN-NEW-RECORD-INSTANCE, PU EXEC_FUNS | GET_ITEM_PROPERTY, GET_RECORD_PROPERTY, SET_ITEM_PROPERTY | – | INTRFACE.MAKE_BLOCK_FULL_OPERATION, INTRFACE.MAKE_BLOCK_QUERY_ONLY |
| 63 | OUT_SELECTED_ITEMS_PROC | Procedure | 149 / 119 | PU EXEC_FUNS | DO_KEY, EXECUTE_QUERY, GET_BLOCK_PROPERTY, GO_BLOCK, COMMIT (DB) | CALL_STRD_ITEM_SEQ_LOV_FUN, EXTRACT_SEQ | RSLTD_ITEMS_CURSOR_RECORD.RSLTD_ITEM_SEQ, STR.DISPARBMSG, STRG_ITEMS_CURSOR_RECORD.STRD_ITEM_SEQ |
| 64 | OUT_ALL_ITEMS_PROC | Procedure | 112 / 111 | PU EXEC_FUNS | DO_KEY, EXECUTE_QUERY, GET_BLOCK_PROPERTY, GO_BLOCK, COMMIT (DB) | – | RSLTD_ITEMS_CURSOR_RECORD.RSLTD_ITEM_SEQ, STR.DISPARBMSG, STRG_ITEMS_CURSOR_RECORD.STRD_ITEM_SEQ |
| 65 | MAKE_ITEMS_REQUIRED | Procedure | 12 / 10 | BA_OUT_REQS.WHEN-NEW-RECORD-INSTANCE, PU CALL_OUT_REQ_NBR_LOV, PU SHOW_BUTTONS | SET_ITEM_PROPERTY | – | – |
| 66 | EXTRACT_SEQ | Function | 28 / 23 | PU OUT_SELECTED_ITEMS_PROC | – | – | – |
| 67 | ENABLE_OUT_REQ | Procedure | 11 / 11 | BA_OUT_REQS.WHEN-NEW-RECORD-INSTANCE | GO_ITEM, SET_ITEM_PROPERTY | – | INTRFACE.MAKE_FIELD_ENTRABLE |
| 68 | DEL_ALL_ITEMS_PROC | Procedure | 89 / 88 | PU EXEC_FUNS | CLEAR_BLOCK, EXECUTE_QUERY, GET_BLOCK_PROPERTY, GO_BLOCK, COMMIT (DB) | – | OUT_ITEMS_CURSOR_RECORD.OUT_ITEM_SEQ, RSLTD_ITEMS_CURSOR_RECORD.RSLTD_ITEM_SEQ, STR.DISPARBMSG, STRG_ITEMS_CURSOR_RECORD.STRD_ITEM_SEQ |
| 69 | CALL_STRD_ITEM_SEQ_LOV_FUN | Procedure | 40 / 36 | PU OUT_SELECTED_ITEMS_PROC | ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, ID_NULL, RAISE FORM_TRIGGER_FAILURE | – | STR.DISPALERT |
| 70 | CALL_OUT_REQ_NBR_LOV | Procedure | 45 / 43 | BA_OUT_REQS.OUT_LOV_BUT.WHEN-BUTTON-PRESSED, BA_OUT_REQS.OUT_REQ_DT.WHEN-NEW-ITEM-INSTANCE, BA_OUT_REQS.OUT_REQ_NBR.KEY-LISTVAL | ADD_PARAMETER, CALL_FORM, CLEAR_BLOCK, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, EXECUTE_QUERY, GET_PARAMETER_LIST, GO_BLOCK, ID_NULL, RAISE FORM_TRIGGER_FAILURE | MAKE_ITEMS_REQUIRED | STR.DISPALERT |
| 71 | CALL_STRG_REQ_NBR_LOV | Procedure | 77 / 69 | BA_OUT_REQS.STRG_LOV_BUT.WHEN-BUTTON-PRESSED, BA_OUT_REQS.STRG_REQ_NBR.KEY-LISTVAL, BA_STRG_REQ_ITEMS.STRG_REQ_LOV.WHEN-BUTTON-PRESSED, BA_STRG_REQ_ITEMS.STRG_REQ_NBR.KEY-LISTVAL, BA_STRG_REQ_ITEMS.STRG_REQ_NBR.WHEN-VALIDATE-ITEM | ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, ID_NULL, RAISE FORM_TRIGGER_FAILURE | – | STR.DISPALERT, STR.DISPARBMSG |
| 72 | CALL_STRD_ITEM_SEQ_LOV | Procedure | 109 / 101 | BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ.KEY-LISTVAL, BA_STRG_REQ_ITEMS.STRG_ITEM_LOV.WHEN-BUTTON-PRESSED | ADD_PARAMETER, CALL_FORM, CLEAR_BLOCK, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, EXECUTE_QUERY, GET_PARAMETER_LIST, GO_BLOCK, GO_ITEM, ID_NULL, MESSAGE, RAISE FORM_TRIGGER_FAILURE | – | STR.DISPALERT |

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

### PU CGDV$POPULATE_DYNAMIC_LISTS (Procedure, 43 lines)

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
  populate_list('BA_OUT_REQS.REQ_STA_CD', rg_id);
  delete_group(rg_id);

  rg_id := create_group_from_query('CGDV$DLRG',
    'SELECT RV_MEANING, RV_LOW_VALUE '||
    'FROM   CG_REF_CODES '||
    'WHERE  RV_DOMAIN = ''BA_DIRECTION_TYPES'' '||
    'ORDER BY  2');
  temp := populate_group(rg_id);
  populate_list('BA_OUT_REQS.OUT_DIRECTION_CD', rg_id);
  delete_group(rg_id);

  rg_id := create_group_from_query('CGDV$DLRG',
    'SELECT RV_MEANING, RV_LOW_VALUE '||
    'FROM   CG_REF_CODES '||
    'WHERE  RV_DOMAIN = ''BA_GDS_ORIGINS'' '||
    'ORDER BY  2');
  temp := populate_group(rg_id);
  populate_list('BA_OUT_REQS.GOODS_ORIGIN_CD', rg_id);
  delete_group(rg_id);

  rg_id := create_group_from_query('CGDV$DLRG',
    'SELECT RV_MEANING, RV_LOW_VALUE '||
    'FROM   CG_REF_CODES '||
    'WHERE  RV_DOMAIN = ''MFST_TYPES'' '||
    'ORDER BY  2');
  temp := populate_group(rg_id);
  populate_list('BA_OUT_REQS.MFST_TYPE', rg_id);
  delete_group(rg_id);

END;
```

### PU CGFK$QRY_BA_OUT_REQS_OTRQ_SDP_ (Procedure, 22 lines)

```plsql
/* CGFK$QRY_BA_OUT_REQS_OTRQ_SDP_ */
PROCEDURE CGFK$QRY_BA_OUT_REQS_OTRQ_SDP_(
   P_L_SDP_PORT_NAME IN OUT VARCHAR2      /* Value in Item :BA_OUT_REQS.L_SDP_PORT_NAME. */
  ,P_PORT_CD         IN     NUMBER  ) IS  /* Value in Item :BA_OUT_REQS.PORT_CD.         */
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

### PU CGFK$CHK_BA_OUT_REQS_OTRQ_SDP_ (Procedure, 22 lines)

```plsql
/* CGFK$CHK_BA_OUT_REQS_OTRQ_SDP_ */
PROCEDURE CGFK$CHK_BA_OUT_REQS_OTRQ_SDP_(
   P_L_SDP_PORT_NAME IN OUT VARCHAR2      /* Value in Item :BA_OUT_REQS.L_SDP_PORT_NAME. */
  ,P_PORT_CD         IN     NUMBER  ) IS  /* Value in Item :BA_OUT_REQS.PORT_CD.         */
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

### PU CG$SPSS4300_PROD_GLOBALS (Package Spec, 6 lines)

```plsql
/* CG$SPSS4300_PROD_GLOBALS */
PACKAGE CG$SPSS4300_PROD_GLOBALS IS
BA_RPKG_RSLTD_ITEMS_WHERE VARCHAR2(2000) := 'first_time'; /* Block default where clause */
BA_STRG_REQ_ITEMS_WHERE   VARCHAR2(2000) := 'first_time'; /* Block default where clause */
BA_OUT_REQS_WHERE         VARCHAR2(2000) := 'first_time'; /* Block default where clause */
END;
```

### PU CGFK$QRY_BA_OUT_REQS_OTRQ_BASR (Procedure, 30 lines)

```plsql
/* CGFK$QRY_BA_OUT_REQS_OTRQ_BASR */
PROCEDURE CGFK$QRY_BA_OUT_REQS_OTRQ_BASR(
   P_GOODS_ORIGIN_CD IN OUT NUMBER      /* Value in Item :BA_OUT_REQS.GOODS_ORIGIN_CD. */
  ,P_PORT_CD         IN     NUMBER      /* Value in Item :BA_OUT_REQS.PORT_CD.         */
  ,P_STRG_REQ_DT     IN     DATE        /* Value in Item :BA_OUT_REQS.STRG_REQ_DT.     */
  ,P_STRG_REQ_NBR    IN     NUMBER) IS  /* Value in Item :BA_OUT_REQS.STRG_REQ_NBR.    */
/* Query foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT BASR.GOODS_ORIGIN_CD
      FROM   BA_STRG_REQS BASR
      WHERE  (BASR.STRG_REQ_NBR = P_STRG_REQ_NBR OR
             (BASR.STRG_REQ_NBR IS NULL AND
              P_STRG_REQ_NBR IS NULL ))
      AND    (BASR.STRG_REQ_DT = P_STRG_REQ_DT OR
             (BASR.STRG_REQ_DT IS NULL AND
              P_STRG_REQ_DT IS NULL ))
      AND    BASR.PORT_CD = P_PORT_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_GOODS_ORIGIN_CD;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGFK$CHK_BA_OUT_REQS_OTRQ_BASR (Procedure, 30 lines)

```plsql
/* CGFK$CHK_BA_OUT_REQS_OTRQ_BASR */
PROCEDURE CGFK$CHK_BA_OUT_REQS_OTRQ_BASR(
   P_GOODS_ORIGIN_CD IN OUT NUMBER      /* Value in Item :BA_OUT_REQS.GOODS_ORIGIN_CD. */
  ,P_PORT_CD         IN     NUMBER      /* Value in Item :BA_OUT_REQS.PORT_CD.         */
  ,P_STRG_REQ_DT     IN     DATE        /* Value in Item :BA_OUT_REQS.STRG_REQ_DT.     */
  ,P_STRG_REQ_NBR    IN     NUMBER) IS  /* Value in Item :BA_OUT_REQS.STRG_REQ_NBR.    */
/* Validate foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT BASR.GOODS_ORIGIN_CD
      FROM   BA_STRG_REQS BASR
      WHERE  (BASR.STRG_REQ_NBR = P_STRG_REQ_NBR OR
             (BASR.STRG_REQ_NBR IS NULL AND
              P_STRG_REQ_NBR IS NULL ))
      AND    (BASR.STRG_REQ_DT = P_STRG_REQ_DT OR
             (BASR.STRG_REQ_DT IS NULL AND
              P_STRG_REQ_DT IS NULL ))
      AND    BASR.PORT_CD = P_PORT_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_GOODS_ORIGIN_CD;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGUV$CHK_OTRQ_PK (Procedure, 29 lines)

```plsql
/* CGUV$CHK_OTRQ_PK */
PROCEDURE CGUV$CHK_OTRQ_PK(
   P_PORT_CD     IN NUMBER      /* Item value */
  ,P_OUT_REQ_DT  IN DATE        /* Item value */
  ,P_OUT_REQ_NBR IN NUMBER) IS  /* Item value */
/* Check uniqueness against primary/unique constraint        */
/* Note : NO_DATA_FOUND exception handled by calling trigger */
  CG$DUMMY VARCHAR2(1);
BEGIN
    DECLARE
      CURSOR C IS
        SELECT  '1'
        FROM    BA_OUT_REQS
        WHERE   (OUT_REQ_NBR = P_OUT_REQ_NBR OR
                 (OUT_REQ_NBR IS NULL AND
                 P_OUT_REQ_NBR IS NULL ))
        AND     OUT_REQ_DT = P_OUT_REQ_DT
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

### PU CGFK$CHK_BA_STRG_REQ_ITEMS_SRI (Procedure, 42 lines)

```plsql
/* CGFK$CHK_BA_STRG_REQ_ITEMS_SRI */
PROCEDURE CGFK$CHK_BA_STRG_REQ_ITEMS_SRI(
   P_MFST_NBR    IN NUMBER      /* Value in Item :BA_STRG_REQ_ITEMS.MFST_NBR.    */
  ,P_PORT_CD     IN NUMBER      /* Value in Item :BA_STRG_REQ_ITEMS.PORT_CD.     */
  ,P_BL_SEQ      IN NUMBER      /* Value in Item :BA_STRG_REQ_ITEMS.BL_SEQ.      */
  ,P_BL_ITEM_SEQ IN NUMBER      /* Value in Item :BA_STRG_REQ_ITEMS.BL_ITEM_SEQ. */
  ,P_MFST_TYPE   IN NUMBER      /* Value in Item :BA_STRG_REQ_ITEMS.MFST_TYPE.   */
  ,P_MFST_DT     IN DATE  ) IS  /* Value in Item :BA_STRG_REQ_ITEMS.MFST_DT.     */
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

### PU CGFK$QRY_BA_STRG_REQ_ITEMS_SRI (Procedure, 22 lines)

```plsql
/* CGFK$QRY_BA_STRG_REQ_ITEMS_SRI */
PROCEDURE CGFK$QRY_BA_STRG_REQ_ITEMS_SRI(
   P_STRD_PT_PKG_TYPE_DESC IN OUT VARCHAR2      /* Value in Item :BA_STRG_REQ_ITEMS.STRD_PT_PKG_TYPE_DESC. */
  ,P_PKG_TYPE_CD           IN     NUMBER  ) IS  /* Value in Item :BA_STRG_REQ_ITEMS.PKG_TYPE_CD.           */
/* Query foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT STRD_PT.PKG_TYPE_DESC
      FROM   PKG_TYPES STRD_PT
      WHERE  STRD_PT.PKG_TYPE_CD = P_PKG_TYPE_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_STRD_PT_PKG_TYPE_DESC;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGFK$CHK_BA_STRG_REQ_ITEMS_3 (Procedure, 22 lines)

```plsql
/* CGFK$CHK_BA_STRG_REQ_ITEMS_3 */
PROCEDURE CGFK$CHK_BA_STRG_REQ_ITEMS_3(
   P_STRD_PT_PKG_TYPE_DESC IN OUT VARCHAR2      /* Value in Item :BA_STRG_REQ_ITEMS.STRD_PT_PKG_TYPE_DESC. */
  ,P_PKG_TYPE_CD           IN     NUMBER  ) IS  /* Value in Item :BA_STRG_REQ_ITEMS.PKG_TYPE_CD.           */
/* Validate foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT STRD_PT.PKG_TYPE_DESC
      FROM   PKG_TYPES STRD_PT
      WHERE  STRD_PT.PKG_TYPE_CD = P_PKG_TYPE_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_STRD_PT_PKG_TYPE_DESC;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGFK$QRY_BA_STRG_REQ_ITEMS_2 (Procedure, 32 lines)

```plsql
/* CGFK$QRY_BA_STRG_REQ_ITEMS_2 */
PROCEDURE CGFK$QRY_BA_STRG_REQ_ITEMS_2(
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
      AND    (L_BSC.STRG_REQ_DT = P_STRG_REQ_DT OR
             (L_BSC.STRG_REQ_DT IS NULL AND
              P_STRG_REQ_DT IS NULL ));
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

### PU CGFK$CHK_BA_STRG_REQ_ITEMS_4 (Procedure, 32 lines)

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
      AND    (L_BSC.STRG_REQ_DT = P_STRG_REQ_DT OR
             (L_BSC.STRG_REQ_DT IS NULL AND
              P_STRG_REQ_DT IS NULL ));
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

### PU CGSF$CLR_BA_STRG_REQ_ITEMS_SRI (Procedure, 20 lines)

```plsql
/* CGSF$CLR_BA_STRG_REQ_ITEMS_SRI */
PROCEDURE CGSF$CLR_BA_STRG_REQ_ITEMS_SRI IS
/* This clears all items associated with the given foreign key. */
BEGIN
  IF (:BA_STRG_REQ_ITEMS.STRG_REQ_NBR IS NOT NULL) THEN
    :BA_STRG_REQ_ITEMS.STRG_REQ_NBR := NULL;
  END IF;
  IF (:BA_STRG_REQ_ITEMS.STRG_REQ_DT IS NOT NULL) THEN
    :BA_STRG_REQ_ITEMS.STRG_REQ_DT := NULL;
  END IF;
  IF (:BA_STRG_REQ_ITEMS.PORT_CD IS NOT NULL) THEN
    :BA_STRG_REQ_ITEMS.PORT_CD := NULL;
  END IF;
  IF (:BA_STRG_REQ_ITEMS.STRD_CNTNR_SEQ IS NOT NULL) THEN
    :BA_STRG_REQ_ITEMS.STRD_CNTNR_SEQ := NULL;
  END IF;
  IF (:BA_STRG_REQ_ITEMS.L_BSC_CNTNR_MRK IS NOT NULL) THEN
    :BA_STRG_REQ_ITEMS.L_BSC_CNTNR_MRK := NULL;
  END IF;
END;
```

### PU CGFK$LKP_BA_STRG_REQ_ITEMS_SRI (Procedure, 32 lines)

```plsql
/* CGFK$LKP_BA_STRG_REQ_ITEMS_SRI */
PROCEDURE CGFK$LKP_BA_STRG_REQ_ITEMS_SRI(
   P_FIELD_LEVEL    IN     BOOLEAN      /* Is the trigger item level?                       */
  ,P_STRD_CNTNR_SEQ IN OUT NUMBER       /* Value in Item :BA_STRG_REQ_ITEMS.STRD_CNTNR_SEQ. */
  ,P_PORT_CD        IN OUT NUMBER       /* Value in Item :BA_STRG_REQ_ITEMS.PORT_CD.        */
  ,P_STRG_REQ_DT    IN OUT DATE         /* Value in Item :BA_STRG_REQ_ITEMS.STRG_REQ_DT.    */
  ,P_STRG_REQ_NBR   IN OUT NUMBER ) IS  /* Value in Item :BA_STRG_REQ_ITEMS.STRG_REQ_NBR.   */
/* This validates the foreign key via the non-table lookup item(s), and  */
/* selects the foreign key column(s) into the hidden base table item(s). */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT L_BSC.STRG_REQ_NBR
            ,L_BSC.STRG_REQ_DT
            ,L_BSC.PORT_CD
            ,L_BSC.STRD_CNTNR_SEQ
      FROM   BA_STRG_CNTNRS L_BSC
      WHERE  L_BSC.CNTNR_MRK = :BA_STRG_REQ_ITEMS.L_BSC_CNTNR_MRK;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_STRG_REQ_NBR
          , P_STRG_REQ_DT
          , P_PORT_CD
          , P_STRD_CNTNR_SEQ;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGFK$CHK_BA_STRG_REQ_ITEMS_5 (Procedure, 28 lines)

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
      AND    (STRG_REQ_DT = P_STRG_REQ_DT OR
             (STRG_REQ_DT IS NULL AND
              P_STRG_REQ_DT IS NULL ))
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
        WHERE   STRD_ITEM_SEQ = P_STRD_ITEM_SEQ
        AND     STRG_REQ_NBR = P_STRG_REQ_NBR
        AND     (STRG_REQ_DT = P_STRG_REQ_DT OR
                 (STRG_REQ_DT IS NULL AND
                 P_STRG_REQ_DT IS NULL ))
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

### PU CGFK$QRY_BA_RPKG_RSLTD_ITEMS_R (Procedure, 22 lines)

```plsql
/* CGFK$QRY_BA_RPKG_RSLTD_ITEMS_R */
PROCEDURE CGFK$QRY_BA_RPKG_RSLTD_ITEMS_R(
   P_RPKG_PT_PKG_TYPE_DESC IN OUT VARCHAR2      /* Value in Item :BA_RPKG_RSLTD_ITEMS.RPKG_PT_PKG_TYPE_DESC. */
  ,P_PKG_TYPE_CD           IN     NUMBER  ) IS  /* Value in Item :BA_RPKG_RSLTD_ITEMS.PKG_TYPE_CD.           */
/* Query foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT RPKG_PT.PKG_TYPE_DESC
      FROM   PKG_TYPES RPKG_PT
      WHERE  RPKG_PT.PKG_TYPE_CD = P_PKG_TYPE_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_RPKG_PT_PKG_TYPE_DESC;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGFK$CHK_BA_OUT_ITEMS_OTI_SRI_ (Procedure, 36 lines)

```plsql
/* CGFK$CHK_BA_OUT_ITEMS_OTI_SRI_ */
PROCEDURE CGFK$CHK_BA_OUT_ITEMS_OTI_SRI_(
   P_STRG_REQ_DT   IN DATE        /* Value in Item :BA_OUT_ITEMS.STRG_REQ_DT.   */
  ,P_PORT_CD       IN NUMBER      /* Value in Item :BA_OUT_ITEMS.PORT_CD.       */
  ,P_STRG_REQ_NBR  IN NUMBER      /* Value in Item :BA_OUT_ITEMS.STRG_REQ_NBR.  */
  ,P_STRD_ITEM_SEQ IN NUMBER) IS  /* Value in Item :BA_OUT_ITEMS.STRD_ITEM_SEQ. */
/* Validate foreign key value/query lookup data. */
  CG$DUMMY VARCHAR2(1);
BEGIN
  DECLARE
    CURSOR C IS
      SELECT  '1'
      FROM   BA_STRG_REQ_ITEMS
      WHERE  (STRD_ITEM_SEQ = P_STRD_ITEM_SEQ OR
             (STRD_ITEM_SEQ IS NULL AND
              P_STRD_ITEM_SEQ IS NULL ))
      AND    (STRG_REQ_NBR = P_STRG_REQ_NBR OR
             (STRG_REQ_NBR IS NULL AND
              P_STRG_REQ_NBR IS NULL ))
      AND    (PORT_CD = P_PORT_CD OR
             (PORT_CD IS NULL AND
              P_PORT_CD IS NULL ))
      AND    (STRG_REQ_DT = P_STRG_REQ_DT OR
             (STRG_REQ_DT IS NULL AND
              P_STRG_REQ_DT IS NULL ));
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

### PU CGFK$CHK_BA_OUT_ITEMS_OTI_RRI_ (Procedure, 40 lines)

```plsql
/* CGFK$CHK_BA_OUT_ITEMS_OTI_RRI_ */
PROCEDURE CGFK$CHK_BA_OUT_ITEMS_OTI_RRI_(
   P_PORT_CD        IN NUMBER      /* Value in Item :BA_OUT_ITEMS.PORT_CD.        */
  ,P_STRG_REQ_DT    IN DATE        /* Value in Item :BA_OUT_ITEMS.STRG_REQ_DT.    */
  ,P_STRG_REQ_NBR   IN NUMBER      /* Value in Item :BA_OUT_ITEMS.STRG_REQ_NBR.   */
  ,P_STRD_ITEM_SEQ  IN NUMBER      /* Value in Item :BA_OUT_ITEMS.STRD_ITEM_SEQ.  */
  ,P_RSLTD_ITEM_SEQ IN NUMBER) IS  /* Value in Item :BA_OUT_ITEMS.RSLTD_ITEM_SEQ. */
/* Validate foreign key value/query lookup data. */
  CG$DUMMY VARCHAR2(1);
BEGIN
  DECLARE
    CURSOR C IS
      SELECT  '1'
      FROM   BA_RPKG_RSLTD_ITEMS
      WHERE  (RSLTD_ITEM_SEQ = P_RSLTD_ITEM_SEQ OR
             (RSLTD_ITEM_SEQ IS NULL AND
              P_RSLTD_ITEM_SEQ IS NULL ))
      AND    (STRD_ITEM_SEQ = P_STRD_ITEM_SEQ OR
             (STRD_ITEM_SEQ IS NULL AND
              P_STRD_ITEM_SEQ IS NULL ))
      AND    (STRG_REQ_NBR = P_STRG_REQ_NBR OR
             (STRG_REQ_NBR IS NULL AND
              P_STRG_REQ_NBR IS NULL ))
      AND    (STRG_REQ_DT = P_STRG_REQ_DT OR
             (STRG_REQ_DT IS NULL AND
              P_STRG_REQ_DT IS NULL ))
      AND    (PORT_CD = P_PORT_CD OR
             (PORT_CD IS NULL AND
              P_PORT_CD IS NULL ));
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

### PU CGFK$CHK_BA_OUT_ITEMS_OTI_OTRQ (Procedure, 28 lines)

```plsql
/* CGFK$CHK_BA_OUT_ITEMS_OTI_OTRQ */
PROCEDURE CGFK$CHK_BA_OUT_ITEMS_OTI_OTRQ(
   P_OUT_REQ_DT  IN DATE        /* Value in Item :BA_OUT_ITEMS.OUT_REQ_DT.  */
  ,P_OUT_REQ_NBR IN NUMBER      /* Value in Item :BA_OUT_ITEMS.OUT_REQ_NBR. */
  ,P_PORT_CD     IN NUMBER) IS  /* Value in Item :BA_OUT_ITEMS.PORT_CD.     */
/* Validate foreign key value/query lookup data. */
  CG$DUMMY VARCHAR2(1);
BEGIN
  DECLARE
    CURSOR C IS
      SELECT  '1'
      FROM   BA_OUT_REQS
      WHERE  (PORT_CD = P_PORT_CD OR
             (PORT_CD IS NULL AND
              P_PORT_CD IS NULL ))
      AND    OUT_REQ_NBR = P_OUT_REQ_NBR
      AND    OUT_REQ_DT = P_OUT_REQ_DT;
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

### PU CGUV$CHK_OTI_PK (Procedure, 33 lines)

```plsql
/* CGUV$CHK_OTI_PK */
PROCEDURE CGUV$CHK_OTI_PK(
   P_OUT_ITEM_SEQ IN NUMBER      /* Item value */
  ,P_OUT_REQ_DT   IN DATE        /* Item value */
  ,P_OUT_REQ_NBR  IN NUMBER      /* Item value */
  ,P_PORT_CD      IN NUMBER) IS  /* Item value */
/* Check uniqueness against primary/unique constraint        */
/* Note : NO_DATA_FOUND exception handled by calling trigger */
  CG$DUMMY VARCHAR2(1);
BEGIN
    DECLARE
      CURSOR C IS
        SELECT  '1'
        FROM    BA_OUT_ITEMS
        WHERE   (PORT_CD = P_PORT_CD OR
                 (PORT_CD IS NULL AND
                 P_PORT_CD IS NULL ))
        AND     OUT_REQ_NBR = P_OUT_REQ_NBR
        AND     OUT_REQ_DT = P_OUT_REQ_DT
        AND     (OUT_ITEM_SEQ = P_OUT_ITEM_SEQ OR
                 (OUT_ITEM_SEQ IS NULL AND
                 P_OUT_ITEM_SEQ IS NULL ));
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

### PU CGSP$DERIVE_BA_OUT_ITEMS_OUT_I (Procedure, 26 lines)

```plsql
/* CGSP$DERIVE_BA_OUT_ITEMS_OUT_I */
PROCEDURE CGSP$DERIVE_BA_OUT_ITEMS_OUT_I(
   P_OUT_ITEM_SEQ IN OUT NUMBER      /* Target Item                             */
  ,P_OUT_REQ_DT   IN     DATE        /* Value in Item :BA_OUT_ITEMS.OUT_REQ_DT  */
  ,P_OUT_REQ_NBR  IN     NUMBER      /* Value in Item :BA_OUT_ITEMS.OUT_REQ_NBR */
  ,P_PORT_CD      IN     NUMBER) IS  /* Value in Item :BA_OUT_ITEMS.PORT_CD     */
/* Derive the next sequence within parent, by performing query on base table */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT nvl(max(OUT_ITEM_SEQ),0) + 1
      FROM   BA_OUT_ITEMS
      WHERE  nvl(PORT_CD, 1) = nvl(P_PORT_CD, 1)
      AND    nvl(OUT_REQ_NBR, 1) = nvl(P_OUT_REQ_NBR, 1)
      AND    nvl(OUT_REQ_DT, '01-01-1999') = nvl(P_OUT_REQ_DT, '01-01-1999');
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_OUT_ITEM_SEQ;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGRI$CHK_BA_OUT_REQS (Procedure, 31 lines)

```plsql
/* CGRI$CHK_BA_OUT_REQS */
PROCEDURE CGRI$CHK_BA_OUT_REQS(
   P_CHECK_BOTH  IN BOOLEAN      /* Check FKs validated in BOTH (client/server)? */
  ,P_PORT_CD     IN NUMBER       /* Item value                                   */
  ,P_OUT_REQ_NBR IN NUMBER       /* Item value                                   */
  ,P_OUT_REQ_DT  IN DATE   ) IS  /* Item value                                   */
/* Validate that the deletion of the record is permitted    */
/* by checking for the existence of rows in related tables. */
  CG$DUMMY VARCHAR2(1);  /* Dummy variable */
BEGIN
  /* Deletion of BA_OUT_REQS prevented if BA_OUT_ITEMS records exist */
  /* Foreign key(s): OTI_OTRQ_FK                                     */
  DECLARE
    CURSOR C IS
      SELECT  '1'
      FROM    BA_OUT_ITEMS OTI
      WHERE   OTI.PORT_CD = P_PORT_CD
      AND     OTI.OUT_REQ_NBR = P_OUT_REQ_NBR
      AND     OTI.OUT_REQ_DT = P_OUT_REQ_DT;
  BEGIN
    OPEN C;
    FETCH C
    INTO    CG$DUMMY;
    IF C%FOUND THEN
      CLOSE C;
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists', 'BA_OUT_REQS','BA_OUT_ITEMS' ), 'E', 'OFG', 5);
      Des$Form_errors.RAISE_FAILURE;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGRI$CHK_BA_OUT_ITEMS (Procedure, 67 lines)

```plsql
/* CGRI$CHK_BA_OUT_ITEMS */
PROCEDURE CGRI$CHK_BA_OUT_ITEMS(
   P_CHECK_BOTH   IN BOOLEAN      /* Check FKs validated in BOTH (client/server)? */
  ,P_OUT_REQ_NBR  IN NUMBER       /* Item value                                   */
  ,P_PORT_CD      IN NUMBER       /* Item value                                   */
  ,P_OUT_REQ_DT   IN DATE         /* Item value                                   */
  ,P_OUT_ITEM_SEQ IN NUMBER ) IS  /* Item value                                   */
/* Validate that the deletion of the record is permitted    */
/* by checking for the existence of rows in related tables. */
  CG$DUMMY VARCHAR2(1);  /* Dummy variable */
BEGIN
  /* Deletion of BA_OUT_ITEMS prevented if BL_ITEM_ENTRIES records exist */
  /* Foreign key(s): BINTRIES_OTI_FK                                     */
  DECLARE
    CURSOR C IS
      SELECT  '1'
      FROM    BL_ITEM_ENTRIES BINTRIES
      WHERE   (BINTRIES.EXIT_REQ_NBR = P_OUT_REQ_NBR OR
              (BINTRIES.EXIT_REQ_NBR IS NULL AND
               P_OUT_REQ_NBR IS NULL ))
      AND     BINTRIES.PORT_CD = P_PORT_CD
      AND     (BINTRIES.EXIT_REQ_DT = P_OUT_REQ_DT OR
              (BINTRIES.EXIT_REQ_DT IS NULL AND
               P_OUT_REQ_DT IS NULL ))
      AND     (BINTRIES.OUT_ITEM_SEQ = P_OUT_ITEM_SEQ OR
              (BINTRIES.OUT_ITEM_SEQ IS NULL AND
               P_OUT_ITEM_SEQ IS NULL ));
  BEGIN
    OPEN C;
    FETCH C
    INTO    CG$DUMMY;
    IF C%FOUND THEN
      CLOSE C;
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists', 'BA_OUT_ITEMS','BL_ITEM_ENTRIES' ), 'E', 'OFG', 5);
      Des$Form_errors.RAISE_FAILURE;
    END IF;
    CLOSE C;
  END;

  /* Deletion of BA_OUT_ITEMS prevented if SEA_DLVY_ITEMS records exist */
  /* Foreign key(s): SDI_OTI_FK                                         */
  DECLARE
    CURSOR C IS
      SELECT  '1'
      FROM    SEA_DLVY_ITEMS SDI
      WHERE   (SDI.EXIT_REQ_NBR = P_OUT_REQ_NBR OR
              (SDI.EXIT_REQ_NBR IS NULL AND
               P_OUT_REQ_NBR IS NULL ))
      AND     (SDI.EXIT_REQ_DT = P_OUT_REQ_DT OR
              (SDI.EXIT_REQ_DT IS NULL AND
               P_OUT_REQ_DT IS NULL ))
      AND     (SDI.OUT_ITEM_SEQ = P_OUT_ITEM_SEQ OR
              (SDI.OUT_ITEM_SEQ IS NULL AND
               P_OUT_ITEM_SEQ IS NULL ))
      AND     SDI.PORT_CD = P_PORT_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    CG$DUMMY;
    IF C%FOUND THEN
      CLOSE C;
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(5, 'Cannot delete <p1> while dependent <p2> exists', 'BA_OUT_ITEMS','SEA_DLVY_ITEMS' ), 'E', 'OFG', 5);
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
    IF (constraint_name = 'OTRQ_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'طلــب الأخراج,تاريخه,رمـــــز الجمرك' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'BASR_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'STRG_REQ_NBR,STRG_REQ_DT,PORT_CD' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'SDP_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'رمز المنفذ' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'SRI_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'STRD_ITEM_SEQ,STRG_REQ_NBR,STRG_REQ_DT,P' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'PT_PK') THEN
      Des$Form_errors.PUSH('هل السجل مدخل مسبقاً - أعد إدخال سجل جديد', 'E', 'OFG', 0);
    ELSIF (constraint_name = 'BSC_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'رقم طلب التخزين,تاريخ الطلب,رمز جمرك الت' ), 'E', 'OFG', 6);
    ELSIF (constraint_name = 'OTI_PK') THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(6, 'Row exists already with same <p1>', 'جمرك التسجيل,رقم طلب الأخراج,تاريخ الطلب' ), 'E', 'OFG', 6);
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

### PU VSSL_BL_ITEMS_LOV (Procedure, 43 lines)

```plsql
PROCEDURE VSSL_BL_ITEMS_LOV IS
RET NUMBER;
   pl_id   ParamList;

 BEGIN
   pl_id := Get_Parameter_List('VSSL_BL_ITEMS');
   IF Id_Null(pl_id) THEN
     pl_id := Create_Parameter_List('VSSL_BL_ITEMS');
     IF Id_Null(pl_id) THEN
       ret := Str.Dispalert('Error creating parameter list LOV_VSSL_MFSTS ', 'SYSTEM_ERROR');
       RAISE Form_Trigger_Failure;
     END IF;

   Add_Parameter(pl_id, 'WINDOW_TITLE ', TEXT_PARAMETER,'قائمة اصناف البوالص');
   Add_Parameter(pl_id, 'WINDOW_WIDTH ', TEXT_PARAMETER, 7.5);
   Add_Parameter(pl_id, 'ROW_COUNT', TEXT_PARAMETER, 12);
   Add_Parameter(pl_id, 'WINDOW_X_POS', TEXT_PARAMETER, .5);
   Add_Parameter(pl_id, 'WINDOW_Y_POS', TEXT_PARAMETER, 1.0);

   --Add_Parameter(pl_id, 'P_CNTNR_SEQ', TEXT_PARAMETER, :STRD_CNTNR_SEQ);
   Add_Parameter(pl_id, 'P_BL_SEQ', TEXT_PARAMETER, :BA_OUT_REQS.BL_SEQ);
   Add_Parameter(pl_id, 'P_MFST_DT', TEXT_PARAMETER, :BA_OUT_REQS.MFST_DT);
   Add_Parameter(pl_id, 'P_MFST_NBR', TEXT_PARAMETER, :BA_OUT_REQS.MFST_NBR);
   Add_Parameter(pl_id, 'P_MFST_TYPE', TEXT_PARAMETER, :BA_OUT_REQS.MFST_TYPE);
   Add_Parameter(pl_id, 'P_PORT_CD', TEXT_PARAMETER, :BA_OUT_REQS.PORT_CD);

   CALL_FORM('LOV_VSSL_BL_ITEMS.fmx ',
              no_hide,
              no_replace,
              no_query_only,
              pl_id);

	IF  :GLOBAL.ITEM_SEQ IS NOT NULL THEN
		:BA_OUT_ITEMS.VSSL_ITEM_SEQ	:= :GLOBAL.ITEM_SEQ;
		NEXT_ITEM;
	END IF;

   Destroy_Parameter_List(pl_id);
   ELSE
     --ret := Str.DispAlert('Parameter list '||pl_name||' already EXISTS!','INFORMATION');
     RAISE Form_Trigger_Failure;
   END IF;
 END;
```

### PU UPDATE_STATS_4_EXP_CNTRS (Procedure, 30 lines)

```plsql
PROCEDURE UPDATE_STATS_4_EXP_CNTRS(V_DLCLTN_ISN NUMBER) IS
	CURSOR CR IS SELECT vssl_cntnrs.PORT_CD, vssl_cntnrs.MFST_TYPE, vssl_cntnrs.MFST_NBR, vssl_cntnrs.MFST_DT, vssl_cntnrs.CNTNR_SEQ
	FROM vssl_cntnrs, vssl_bl_items vbi, vssl_bls vbs
	WHERE (    (vssl_cntnrs.port_cd = vbi.port_cd)
        AND (vssl_cntnrs.mfst_type = vbi.mfst_type)
        AND (vssl_cntnrs.mfst_nbr = vbi.mfst_nbr)
        AND (vssl_cntnrs.mfst_dt = vbi.mfst_dt)
        AND (vssl_cntnrs.cntnr_seq = vbi.cntnr_seq)
        AND (vbs.port_cd = vbi.port_cd)
        AND (vbs.mfst_type = vbi.mfst_type)
        AND (vbs.mfst_nbr = vbi.mfst_nbr)
        AND (vbs.mfst_dt = vbi.mfst_dt)
        AND (vbs.bl_seq = vbi.bl_seq)
	  AND (vbs.DCLTN_ISN = V_DLCLTN_ISN)
	  AND (NVL(vssl_cntnrs.CNTNR_STA_CD,0)<>1 )
       )
	;

BEGIN
	FOR I IN CR LOOP
  		UPDATE VSSL_CNTNRS
  		SET CNTNR_STA_CD  = 1
  		WHERE PORT_CD	= I.PORT_CD
  		AND   MFST_TYPE	= I.MFST_TYPE
  		AND   MFST_NBR    = I.MFST_NBR
  		AND   MFST_DT     = I.MFST_DT
  		AND   CNTNR_SEQ   = I.CNTNR_SEQ
  		;
	END LOOP;
END;
```

### PU UNCHECK_MOVING_BL (Procedure, 62 lines)

```plsql
PROCEDURE UNCHECK_MOVING_BL IS
	NEW_STRG_LOC NUMBER;
	ALERT_RET NUMBER;
	NEW_BL_STA_CD NUMBER;
BEGIN
	IF :BA_OUT_REQS.OUT_DIRECTION_CD = 4 THEN
		NEW_BL_STA_CD := 7;
	ELSIF :BA_OUT_REQS.OUT_DIRECTION_CD = 6 THEN
		NEW_BL_STA_CD := 1;
	END IF;

	DECLARE
		CURSOR VB_CURSOR IS
			SELECT BSRI.PORT_CD,BOI.MFST_TYPE,BOI.MFST_NBR,BOI.MFST_DT,BOI.BL_SEQ
			FROM BA_STRG_REQ_ITEMS BSRI,BA_OUT_ITEMS BOI
			WHERE BOI.PORT_CD = :BA_OUT_REQS.PORT_CD
			AND BOI.OUT_REQ_NBR = :BA_OUT_REQS.OUT_REQ_NBR
			AND BOI.OUT_REQ_DT = :BA_OUT_REQS.OUT_REQ_DT
			AND BOI.STRG_REQ_NBR = BSRI.STRG_REQ_NBR
			AND BOI.STRG_REQ_DT = BSRI.STRG_REQ_DT
			AND BOI.STRD_ITEM_SEQ = BSRI.STRD_ITEM_SEQ;
		CURSOR VBI_CURSOR IS
			SELECT BSRI.PORT_CD,BOI.MFST_TYPE,BOI.MFST_NBR,BOI.MFST_DT,BOI.BL_SEQ,BL_ITEM_SEQ
			FROM BA_STRG_REQ_ITEMS BSRI,BA_OUT_ITEMS BOI
			WHERE BOI.PORT_CD = :BA_OUT_REQS.PORT_CD
			AND BOI.OUT_REQ_NBR = :BA_OUT_REQS.OUT_REQ_NBR
			AND BOI.OUT_REQ_DT = :BA_OUT_REQS.OUT_REQ_DT
			AND BOI.STRG_REQ_NBR = BSRI.STRG_REQ_NBR
			AND BOI.STRG_REQ_DT = BSRI.STRG_REQ_DT
			AND BOI.STRD_ITEM_SEQ = BSRI.STRD_ITEM_SEQ;
	BEGIN
		FOR I IN VBI_CURSOR LOOP
			UPDATE VSSL_BL_ITEMS SET ITEM_STA_CD = 4
			WHERE PORT_CD = I.PORT_CD
			AND MFST_TYPE = I.MFST_TYPE
			AND MFST_NBR = I.MFST_NBR
			AND MFST_DT = I.MFST_DT
			AND BL_SEQ = I.BL_SEQ
			AND ITEM_SEQ = I.BL_ITEM_SEQ
			AND ITEM_STA_CD = 1;
		END LOOP;
		FOR I IN VB_CURSOR LOOP
			UPDATE VSSL_BLS VB SET BL_STA_CD = NEW_BL_STA_CD
			WHERE PORT_CD = I.PORT_CD
			AND MFST_TYPE = I.MFST_TYPE
			AND MFST_NBR = I.MFST_NBR
			AND MFST_DT = I.MFST_DT
			AND BL_SEQ = I.BL_SEQ
			AND BL_STA_CD IN (35,1)
			AND EXISTS
			(SELECT 1 FROM VSSL_BL_ITEMS VBI
			WHERE VB.PORT_CD = VBI.PORT_CD AND VB.MFST_TYPE = VBI.MFST_TYPE
			AND VB.MFST_NBR = VBI.MFST_NBR AND VB.MFST_DT = VBI.MFST_DT
			AND VB.BL_SEQ = VBI.BL_SEQ AND ITEM_STA_CD = 4);
		END LOOP;
	END;

EXCEPTION
	WHEN NO_DATA_FOUND THEN NULL;
	WHEN OTHERS THEN NULL;

END;
```

### PU SHOW_VSSL_MNFST_LOV (Procedure, 14 lines)

```plsql
PROCEDURE SHOW_VSSL_MNFST_LOV IS
BEGIN
	mnfst_lov;
	IF  :GLOBAL.MFST_NBR IS NOT NULL THEN
		:BA_OUT_REQS.MFST_NBR	:= :GLOBAL.MFST_NBR;
		:BA_OUT_REQS.MFST_DT 	:= :GLOBAL.MFST_DT;

		:GLOBAL.PORT_CD  := NULL;
		:GLOBAL.MFST_TYPE:= NULL;
		:GLOBAL.MFST_NBR := NULL;
		:GLOBAL.MFST_DT:= NULL;
	END IF;

END;
```

### PU SHOW_BUTTONS (Procedure, 44 lines)

```plsql
PROCEDURE SHOW_BUTTONS IS
 JOB_ID NUMBER;
 REQ_STA_CD NUMBER;
BEGIN
 JOB_ID := :PARAMETER.P_JOB_ID;
 REQ_STA_CD := :BA_OUT_REQS.REQ_STA_CD;
 MAKE_ITEMS_REQUIRED(FALSE);
 GO_ITEM('BA_OUT_REQS.REQ_RMRKS');
 MAKE_ITEMS_REQUIRED(TRUE);
 SET_ITEM_PROPERTY('BA_OUT_REQS.PRESENT_TO_CUSTOMS',ENABLED,PROPERTY_FALSE);
 SET_ITEM_PROPERTY('BA_OUT_REQS.REJECT',ENABLED,PROPERTY_FALSE);
 SET_ITEM_PROPERTY('BA_OUT_REQS.ACCEPT',ENABLED,PROPERTY_FALSE);
 SET_ITEM_PROPERTY('BA_OUT_REQS.CORRECT',ENABLED,PROPERTY_FALSE);
 SET_ITEM_PROPERTY('BA_OUT_REQS.CANCEL_ALL_OUT_ITEMS',ENABLED,PROPERTY_FALSE);
 SET_ITEM_PROPERTY('BA_OUT_REQS.OUT_ALL_ITEMS',ENABLED,PROPERTY_FALSE);
 SET_ITEM_PROPERTY('BA_OUT_REQS.REVIEW_STRG_REQ',ENABLED,PROPERTY_FALSE);
 IF :SYSTEM.RECORD_STATUS IN ('CHANGED','QUERY') THEN
  SET_ITEM_PROPERTY('BA_OUT_REQS.REVIEW_STRG_REQ',ENABLED,PROPERTY_TRUE);
  IF REQ_STA_CD = 1 THEN
   IF :PARAMETER.P_USER_TYPE = 3 OR JOB_ID = 1 OR JOB_ID = 2 THEN
    SET_ITEM_PROPERTY('BA_OUT_REQS.PRESENT_TO_CUSTOMS',ENABLED,PROPERTY_TRUE);
    SET_ITEM_PROPERTY('BA_OUT_REQS.CANCEL_ALL_OUT_ITEMS',ENABLED,PROPERTY_TRUE);
    SET_ITEM_PROPERTY('BA_OUT_REQS.OUT_ALL_ITEMS',ENABLED,PROPERTY_TRUE);
   END IF;
  ELSIF REQ_STA_CD = 2 THEN
   IF JOB_ID = 2 OR JOB_ID = 1 THEN
    SET_ITEM_PROPERTY('BA_OUT_REQS.REJECT',ENABLED,PROPERTY_TRUE);
    SET_ITEM_PROPERTY('BA_OUT_REQS.ACCEPT',ENABLED,PROPERTY_TRUE);
   END IF;
  ELSIF REQ_STA_CD = 3 THEN
   IF :PARAMETER.P_USER_TYPE = 3 OR JOB_ID = 1 OR JOB_ID = 2 THEN
    SET_ITEM_PROPERTY('BA_OUT_REQS.PRESENT_TO_CUSTOMS',ENABLED,PROPERTY_TRUE);
    SET_ITEM_PROPERTY('BA_OUT_REQS.CANCEL_ALL_OUT_ITEMS',ENABLED,PROPERTY_TRUE);
    SET_ITEM_PROPERTY('BA_OUT_REQS.OUT_ALL_ITEMS',ENABLED,PROPERTY_TRUE);
   END IF;
  ELSIF REQ_STA_CD = 4 THEN
   IF JOB_ID = 1 THEN
    SET_ITEM_PROPERTY('BA_OUT_REQS.CORRECT',ENABLED,PROPERTY_TRUE);
   END IF;
  END IF;
 ELSE
  GO_ITEM('BA_OUT_REQS.OUT_REQ_NBR');
 END IF;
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
   Add_Parameter(pl_id, 'P_MFST_NBR', TEXT_PARAMETER, :BA_OUT_REQS.MFST_NBR);
   Add_Parameter(pl_id, 'P_MFST_TYPE', TEXT_PARAMETER, 2);
   Add_Parameter(pl_id, 'P_PORT_CD', TEXT_PARAMETER, :BA_OUT_REQS.PORT_CD);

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

### PU EXEC_FUNS (Procedure, 203 lines)

```plsql
PROCEDURE exec_funs(f_code IN VARCHAR2) IS
 OUT_ITEM_COUNT NUMBER;
 ALERT_RET NUMBER;
 RET NUMBER;
 PL_ID PARAMLIST;
 pl_name      VARCHAR2(100) := 'TMPLT_MOD_CALL';
 ACTV_RET BOOLEAN;
 PKEY VARCHAR2(200);
 v_dcltn_isn NUMBER;

BEGIN
 PKEY := :BA_OUT_REQS.PORT_CD || '!' || :BA_OUT_REQS.OUT_REQ_NBR || '!' || :BA_OUT_REQS.OUT_REQ_DT;
 :GLOBAL.FROM_EXEC_FUNS := 1;
 IF F_CODE = 'OUT_ALL' THEN
  OUT_ALL_ITEMS_PROC;
 ELSIF F_CODE = 'OUT_SELECTED_ITEMS' THEN
 OUT_SELECTED_ITEMS_PROC ;
 ELSIF F_CODE = 'DEL_ALL' THEN
  DEL_ALL_ITEMS_PROC;
 ELSIF F_CODE = 'TRNFR2REVIEW' THEN
  --ALERT_RET := STR.DISPALERT('هل أنت متأكد من أنك ترغب في عرض الطلب على الجمرك؟','USR_CONFIRM');--
  ALERT_RET := STR.DISPARBMSG(18,101,'CONFIRM');
  IF ALERT_RET = ALERT_BUTTON2 THEN
   RETURN;
  END IF;
  SELECT COUNT(*) INTO OUT_ITEM_COUNT FROM BA_OUT_ITEMS
  WHERE PORT_CD = :BA_OUT_REQS.PORT_CD AND OUT_REQ_NBR = :BA_OUT_REQS.OUT_REQ_NBR
  AND OUT_REQ_DT = :BA_OUT_REQS.OUT_REQ_DT;
  IF OUT_ITEM_COUNT = 0 THEN
   --MESSAGE('لا يوجد أصناف إخراج بالطلب');--
   --MESSAGE('لا يوجد أصناف إخراج بالطلب');--
   STR.DISPARBMSG(18,350,'ERROR');
  ELSE
   :BA_OUT_REQS.REQ_STA_CD := 2;
   ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,11,4,PKEY);
   IF ACTV_RET = FALSE THEN
    RAISE FORM_TRIGGER_FAILURE;
   END IF;
   DO_KEY('COMMIT_FORM');
  END IF;
 ELSIF F_CODE = 'REJECT_REQ' THEN
--ALERT_RET := STR.DISPALERT('هل أنت متأكد من رفضك للطلب؟','USR_CONFIRM');--
  ALERT_RET := STR.DISPARBMSG(18,102,'CONFIRM');
  IF ALERT_RET = ALERT_BUTTON2 THEN
   RETURN;
  END IF;
  :BA_OUT_REQS.REQ_STA_CD := 3;
  ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,11,5,PKEY);
  IF ACTV_RET = FALSE THEN
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  DO_KEY('COMMIT_FORM');

 ELSIF F_CODE = 'ACCEPT_REQ' THEN
  SELECT COUNT(*) INTO OUT_ITEM_COUNT FROM BA_OUT_ITEMS
  WHERE PORT_CD = :BA_OUT_REQS.PORT_CD AND OUT_REQ_NBR = :BA_OUT_REQS.OUT_REQ_NBR
  AND OUT_REQ_DT = :BA_OUT_REQS.OUT_REQ_DT;
  IF OUT_ITEM_COUNT = 0 THEN
   STR.DISPARBMSG(18,350,'ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  --ALERT_RET := STR.DISPALERT('هل أنت متأكد من قبولك للطلب؟','USR_CONFIRM');--
  ALERT_RET := STR.DISPARBMSG(18,103,'CONFIRM');
  IF ALERT_RET = ALERT_BUTTON2 THEN
   RETURN;
  END IF;
  IF :BA_OUT_REQS.OUT_DIRECTION_CD IN (4,6) THEN
   CHECK_MOVING_BL;
  END IF;

  :BA_OUT_REQS.REQ_STA_CD := 4;
  ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,11,7,PKEY);
  IF ACTV_RET = FALSE THEN
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  DO_KEY('COMMIT_FORM');

  /*DECLARE
   CURSOR OUT_BLS IS
    SELECT DISTINCT VB.PORT_CD,VB.MFST_TYPE,VB.MFST_NBR,VB.MFST_DT,VB.BL_SEQ,VB.BL_NBR
    FROM BA_OUT_ITEMS BOI,BA_STRG_REQ_ITEMS BSRI,VSSL_BLS VB
    WHERE BOI.PORT_CD = :BA_OUT_REQS.PORT_CD AND BOI.OUT_REQ_NBR = :BA_OUT_REQS.OUT_REQ_NBR
    AND BOI.OUT_REQ_DT = :BA_OUT_REQS.OUT_REQ_DT AND BOI.PORT_CD = BSRI.PORT_CD
    AND BOI.STRG_REQ_NBR = BSRI.STRG_REQ_NBR AND BOI.STRG_REQ_DT = BSRI.STRG_REQ_DT
    AND BOI.STRD_ITEM_SEQ = BSRI.STRD_ITEM_SEQ AND BSRI.PORT_CD = VB.PORT_CD
    AND BSRI.MFST_TYPE = VB.MFST_TYPE AND BSRI.MFST_NBR = VB.MFST_NBR
    AND BSRI.MFST_DT = VB.MFST_DT AND BSRI.BL_SEQ = VB.BL_SEQ AND VB.BL_STA_CD <> 33;
   CURSOR BL_CNTNRS(ARG_PORT_CD IN NUMBER,ARG_MFST_TYPE IN NUMBER,ARG_MFST_NBR IN NUMBER,
                    ARG_MFST_DT IN DATE,ARG_BL_SEQ IN NUMBER) IS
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
    INSTS_FOUND NUMBER;
    MESSAGE_LEVEL NUMBER := :SYSTEM.MESSAGE_LEVEL;
  BEGIN
   FOR R IN OUT_BLS LOOP
    IF NOT SEA_SHPMT.CHK_BL_INSTS(R.BL_NBR,2) THEN
     UPDATE VSSL_BLS SET BL_STA_CD = 33
     WHERE PORT_CD = R.PORT_CD AND MFST_TYPE = R.MFST_TYPE AND MFST_NBR = R.MFST_NBR
     AND MFST_DT = R.MFST_DT AND BL_SEQ = R.BL_SEQ;
    ELSE
     FOR N IN BL_CNTNRS(R.PORT_CD,R.MFST_TYPE,R.MFST_NBR,R.MFST_DT,R.BL_SEQ) LOOP
      IF NOT SEA_SHPMT.CHK_CNTNR_INSTS(N.CNTNR_MRK,2) THEN
       UPDATE VSSL_BLS SET BL_STA_CD = 33
       WHERE PORT_CD = R.PORT_CD AND MFST_TYPE = R.MFST_TYPE AND MFST_NBR = R.MFST_NBR
       AND MFST_DT = R.MFST_DT AND BL_SEQ = R.BL_SEQ;
       EXIT;
      END IF;
     END LOOP;
    END IF;
   END LOOP;
   :SYSTEM.MESSAGE_LEVEL := 25;
   COMMIT;
   :SYSTEM.MESSAGE_LEVEL := MESSAGE_LEVEL;
   SELECT COUNT(1) INTO INSTS_FOUND FROM DUAL WHERE EXISTS
   (
    SELECT 1 FROM BA_OUT_ITEMS BOI,BA_STRG_REQ_ITEMS BSRI,VSSL_BLS VB
    WHERE BOI.PORT_CD = :BA_OUT_REQS.PORT_CD AND BOI.OUT_REQ_NBR = :BA_OUT_REQS.OUT_REQ_NBR
    AND BOI.OUT_REQ_DT = :BA_OUT_REQS.OUT_REQ_DT AND BOI.PORT_CD = BSRI.PORT_CD
    AND BOI.STRG_REQ_NBR = BSRI.STRG_REQ_NBR AND BOI.STRG_REQ_DT = BSRI.STRG_REQ_DT
    AND BOI.STRD_ITEM_SEQ = BSRI.STRD_ITEM_SEQ AND BSRI.PORT_CD = VB.PORT_CD
    AND BSRI.MFST_TYPE = VB.MFST_TYPE AND BSRI.MFST_NBR = VB.MFST_NBR
    AND BSRI.MFST_DT = VB.MFST_DT AND BSRI.BL_SEQ = VB.BL_SEQ AND VB.BL_STA_CD = 33
   );
   IF INSTS_FOUND > 0 THEN
    --STR.DISPALERT('يوجد تعليمات على بوليصة أو أكثر بطلب الإخراج. لا يمكن قبول الطلب','INFORMATION');
    STR.DISPARBMSG(18,319,'INFORMATION');
   ELSE
    :BA_OUT_REQS.REQ_STA_CD := 4;
    ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,11,7,PKEY);
    IF ACTV_RET = FALSE THEN
     RAISE FORM_TRIGGER_FAILURE;
    END IF;
    DO_KEY('COMMIT_FORM');
   END IF;
  END;
*/
 ELSIF F_CODE = 'CRRCT_REQ' THEN
  --ALERT_RET := STR.DISPALERT('هل أنت متأكد من أنك ترغب فى تصحيح الطلب المعتمد؟','USR_CONFIRM');--
  ALERT_RET := STR.DISPARBMSG(18,215,'CONFIRM');
  IF ALERT_RET = ALERT_BUTTON2 THEN
   RETURN;
  END IF;
  IF :BA_OUT_REQS.OUT_DIRECTION_CD IN (4,6) THEN
   UNCHECK_MOVING_BL;
  END IF;
  :BA_OUT_REQS.REQ_STA_CD := 2;
  ACTV_RET := ACTIVITY.ADD_ACTIVITY(18,11,8,PKEY);
  IF ACTV_RET = FALSE THEN
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  DO_KEY('COMMIT_FORM');
 ELSIF F_CODE = 'PRINT_REQ' THEN
       pl_id := Get_Parameter_List(pl_name);
       IF NOT Id_Null(pl_id) THEN
		ADD_PARAMETER(PL_ID,'P_PORT_CD' ,TEXT_PARAMETER,:BA_OUT_REQS.PORT_CD);
	 	Add_Parameter(pl_id, 'P_REQ_NBR',TEXT_PARAMETER,:BA_OUT_REQS.OUT_REQ_NBR);
	 	Add_Parameter(pl_id, 'P_REQ_DT' ,TEXT_PARAMETER,TO_CHAR(:BA_OUT_REQS.OUT_REQ_DT,'MI-MM-RRRR'));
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
  ADD_PARAMETER(PL_ID,'P_PORT_CD',TEXT_PARAMETER,:BA_OUT_REQS.PORT_CD);
  ADD_PARAMETER(PL_ID,'P_REQ_NBR',TEXT_PARAMETER,:BA_STRG_REQ_ITEMS.STRG_REQ_NBR);
  ADD_PARAMETER(PL_ID,'P_REQ_DT' ,TEXT_PARAMETER,:BA_STRG_REQ_ITEMS.STRG_REQ_DT);
 ELSIF F_CODE = 'DSP_OUT_ITEMS_LOV' THEN
  CALL_OUT_ITEMS_LOV;
 ELSIF F_CODE = 'RELEASE_DCLTN' THEN

 	SELECT dcltn_isn INTO v_dcltn_isn FROM VSSL_BLS
 	WHERE  port_cd 	= :BA_OUT_REQS.PORT_CD
 	AND    MFST_TYPE 	= :BA_OUT_REQS.MFST_TYPE
 	AND    MFST_NBR	= :BA_OUT_REQS.MFST_NBR
 	AND    MFST_DT	= :BA_OUT_REQS.MFST_DT
 	AND    BL_SEQ    	= :BA_OUT_REQS.BL_SEQ
 	;

 	CHK_INV_ITEMS;
	CHECK_EXPORT_CARGO(:BA_OUT_REQS.PORT_CD,v_dcltn_isn);
 ELSIF F_CODE ='RELEAS_EXP_DCLT' THEN
 	CONFIRM_EXPORT_DECLARATION;

 END IF;
 ADJ_FUNS;
 --SHOW_BUTTONS;----
 SET_OUT_ORDER_STATUS;
 :GLOBAL.FROM_EXEC_FUNS := 0;
END;
```

### PU DCLTN_IDEN (Procedure, 32 lines)

```plsql
PROCEDURE DCLTN_IDEN(v_port_cd NUMBER,v_MFST_TYPE NUMBER,v_MFST_NBR NUMBER,v_MFST_DT DATE,v_BL_SEQ NUMBER,v_FINAL_TARIFF_CD VARCHAR2,v_ret OUT NUMBER) IS

	CURSOR Dcltn_items_enter(v_DCLTN_STATS_ISN NUMBER) IS
	SELECT FINAL_TARIFF_CD FROM DCLTN_ITEMS
	WHERE  port_cd 	= v_port_cd
	AND    DCLTN_ISN  = v_DCLTN_STATS_ISN
	;

	v_STRG_REQ_NBR 	NUMBER;
	v_STRG_REQ_DT  	DATE;
	v_DCLTN_STATS_ISN NUMBER;
BEGIN
  SELECT DCLTN_STATS_ISN INTO v_DCLTN_STATS_ISN FROM BA_STRG_REQS
  WHERE  port_cd = v_port_cd
  AND   (STRG_REQ_NBR,STRG_REQ_DT) IN ( 	SELECT STRG_REQ_NBR,STRG_REQ_DT
							FROM BA_OUT_REQS
							WHERE PORT_CD    = v_port_cd
							AND   MFST_TYPE = v_MFST_TYPE
							AND   MFST_NBR  = v_MFST_NBR
							AND   MFST_DT   = v_MFST_DT
							AND   BL_SEQ    = v_BL_SEQ
						   )
	;

	FOR i IN Dcltn_items_enter(v_DCLTN_STATS_ISN) LOOP
		IF v_FINAL_TARIFF_CD <> i.FINAL_TARIFF_CD THEN
			v_ret := 0;
			RETURN;
		END IF;
	END LOOP;
	v_ret := 1;
END;
```

### PU CONFIRM_EXPORT_DECLARATION (Procedure, 279 lines)

```plsql
/* Formatted on 10/10/24 05:09:22 م (QP5 v5.287) */
PROCEDURE CONFIRM_EXPORT_DECLARATION
IS
   V_ACC_SEQ             NUMBER;
   V_AMT                 NUMBER;
   V_DGT_SEQ             NUMBER;
   CURR_DATE             DATE;
   V_SEQ                 NUMBER;
   V_ACC_NBR             NUMBER;
   V_PAY_WITHOUT_PRINT   NUMBER;
   V_PAY_PRINT           NUMBER;
   V_CKECK_BALC_AMT      NUMBER;
   V_BRKR_AMT            NUMBER;
   V_MSG_TXT             VARCHAR2 (200);
   RET                   NUMBER;
   V_RET                 BOOLEAN;
   V_COUNT               NUMBER:=0;
   V_MSG_LEVEL           NUMBER;
   V_ERRER_MSG           VARCHAR2 (200);
   CNTNR_RET             NUMBER;
   V_CON_IDEN            NUMBER;
   v_dcltn_isn           NUMBER;
   v_dcltn_type_cd       NUMBER;
   v_dcltn_stop          NUMBER;
   V_DCLTN_NBR           NUMBER;
   V_DCLTN_DT            DATE;
   V_LIC_NBR             NUMBER;
   V_LIC_TYPE            NUMBER;
   V_BRKR_PORT_CD        NUMBER;
   V_GROUP_ID            NUMBER;
   v_exist_6726          NUMBER;
BEGIN

   SELECT dcltn_isn
     INTO v_dcltn_isn
     FROM VSSL_BLS
    WHERE     port_cd = :BA_OUT_REQS.PORT_CD
          AND MFST_TYPE = :BA_OUT_REQS.MFST_TYPE
          AND MFST_NBR = :BA_OUT_REQS.MFST_NBR
          AND MFST_DT = :BA_OUT_REQS.MFST_DT
          AND BL_SEQ = :BA_OUT_REQS.BL_SEQ;

   SELECT DCLTN_NBR,
          DCLTN_DT,
          DCLTN_TYPE_CD,
          DCLTN_STOP,
          LIC_NBR,
          LIC_TYPE,
          BRKR_PORT_CD,
          GROUP_ID
     INTO V_DCLTN_NBR,
          V_DCLTN_DT,
          v_DCLTN_TYPE_CD,
          v_DCLTN_STOP,
          V_LIC_NBR,
          V_LIC_TYPE,
          V_BRKR_PORT_CD,
          V_GROUP_ID
     FROM DECLARATIONS
    WHERE PORT_CD = :BA_OUT_REQS.PORT_CD AND DCLTN_ISN = v_DCLTN_ISN;

   CURR_DATE := HIJDATE.CUR_HIJ_DATE;
-----------------------cr-6209 13-10-2024
         SELECT COUNT (*)
           INTO v_exist_6726
           FROM coll_orders co, coll_order_dtls cod, acct_item_dtls aid
          WHERE     (co.port_cd = cod.port_cd)
                AND (co.coll_ordr_nbr = cod.coll_ordr_nbr)
                AND (co.coll_ordr_dt = cod.coll_ordr_dt)
                AND (co.coll_ordr_ctgry = cod.coll_ordr_ctgry)
                AND (aid.acct_seq = cod.acct_seq)
                AND aid.aid_type = 1
                AND cod.amt > 0
                AND co.port_cd   = :BA_OUT_REQS.PORT_CD
                AND co.DCLTN_ISN = v_DCLTN_ISN;

-------------------------
   ----التأكد من ان البيان له مخلص فعال وله رصيد كافي في جدول الأرصدة-----
   V_CKECK_BALC_AMT :=
      REVENUE.BALC_CHECK_AMOUNT (V_DCLTN_ISN,
                                 1,
                                 V_LIC_NBR,
                                 V_LIC_TYPE,
                                 V_BRKR_PORT_CD,
                                 :BA_OUT_REQS.PORT_CD,
                                 NULL);

   --------------------------------------------------------------------
   IF V_CKECK_BALC_AMT = 1 OR v_exist_6726 = 0
   THEN
      IF V_CKECK_BALC_AMT = 1
      THEN
         RET :=
            STR.DispALERT (
               'سيتم خصم رسوم المعاملة من رصيد المخلص وفسحها',
               'USR_CONFIRM_B');
      END IF;

      IF Ret = alert_button1 OR v_exist_6726 = 0
      THEN
         ---  التأكد من عدم وجود تعليمات----
         V_RET := CHK_INSTRUCTIONS;

        IF V_RET = FALSE
         THEN
            IF v_exist_6726 <> 0
            THEN
               --التأكد من عدم وجود اوامر قبض غير محصلة على المعاملة--
               SELECT COUNT (*)
                 INTO V_COUNT
                 FROM COLL_ORDERS
                WHERE     PORT_CD = :BA_OUT_REQS.PORT_CD
                      AND DCLTN_ISN = V_DCLTN_ISN
                      AND COLL_ORDR_STA = 1
                      AND COLL_ORDR_CTGRY = 9;
            END IF;

            IF V_COUNT = 0
            THEN
               -- تعديل حالة الحاويات للصادر--
               UPDATE_STATS_4_EXP_CNTRS (V_DCLTN_ISN);

               --
               ---تقفيل الشحن البحري والجاف والجوي---
               IF :PARAMETER.P_PORT_TYPE =
                     CONSTS.GET_CONST_VAL ('DCLTN.PT_SEA')
               THEN
                  UPDATE VSSL_BLS
                     SET BL_STA_CD = 5
                   WHERE     PORT_CD = :BA_OUT_REQS.PORT_CD
                         AND DCLTN_ISN = V_DCLTN_ISN;
               ELSIF :PARAMETER.P_PORT_TYPE =
                        CONSTS.GET_CONST_VAL ('DCLTN.PT_DRY')
               THEN
                  UPDATE VSSL_BLS
                     SET BL_STA_CD = 25
                   WHERE     PORT_CD = :BA_OUT_REQS.PORT_CD
                         AND DCLTN_ISN = V_DCLTN_ISN;
               ELSIF :PARAMETER.P_PORT_TYPE =
                        CONSTS.GET_CONST_VAL ('DCLTN.PT_AIR')
               THEN
                  UPDATE BILLS
                     SET BILL_STATUS = 4
                   WHERE     PORT_CD = :BA_OUT_REQS.PORT_CD
                         AND STMT_ISN = V_DCLTN_ISN
                         AND BILL_STATUS IN (2, 3);
               END IF;

               SELECT NVL (MAX (DGT.DGT_SEQ) + 1, 1)
                 INTO V_DGT_SEQ
                 FROM DCLTN_GATE_TRANS DGT
                WHERE     DGT.PORT_CD = :BA_OUT_REQS.PORT_CD
                      AND DGT.DCLTN_ISN = V_DCLTN_ISN;

               INSERT INTO DCLTN_GATE_TRANS (PORT_CD,
                                             DCLTN_ISN,
                                             DGT_SEQ,
                                             CLRNC_DT,
                                             CLRD_QTY,
                                             CLRD_WT,
                                             CLRNC_NOTE,
                                             DGT_TYPE,
                                             DLVY_TYPE,
                                             AIR_DLVY_NBR,
                                             AIR_DLVY_DT,
                                             SEA_SHPG_AGNT_NBR,
                                             SEA_DLVY_NBR,
                                             SEA_DLVY_DT,
                                             SEA_ITEM_SEQ,
                                             VHCL_TRANS_NBR,
                                             VHCL_TRANS_DATE,
                                             GATE_NBR,
                                             SHIFT_ID)
                    VALUES ( :BA_OUT_REQS.PORT_CD,
                            V_DCLTN_ISN,
                            V_DGT_SEQ,
                            CURR_DATE,
                            NULL,
                            NULL,
                            NULL,
                            1,
                            NULL,
                            NULL,
                            NULL,
                            NULL,
                            NULL,
                            NULL,
                            NULL,
                            NULL,
                            NULL,
                            NULL,
                            NULL);

               ---تعديل امر القبض الى 7 اي مسدد من الرصيد---
               IF v_exist_6726 <> 0
               THEN
                  UPDATE COLL_ORDERS
                     SET COLL_ORDR_STA = 7, COLL_DT = CURR_DATE
                   WHERE     PORT_CD = :BA_OUT_REQS.PORT_CD
                         AND COLL_ORDR_NBR = V_DCLTN_NBR
                         AND COLL_ORDR_DT = V_DCLTN_DT
                         AND COLL_ORDR_CTGRY = V_DCLTN_TYPE_CD;
               END IF;

               IF NOT ACTIVITY.ADD_ACTIVITY (
                         21,
                         1,
                         58,
                         :BA_OUT_REQS.PORT_CD || '!' || V_DCLTN_ISN)
               THEN
                  TERMINATE_FUN;
               END IF;

               IF v_exist_6726 <> 0
               THEN
                  ---خصم رسوم المعاملة من رصيد المخلص-----
                  V_BRKR_AMT :=
                     REVENUE.BALC_ADD_REC ( :BA_OUT_REQS.PORT_CD,
                                           SYSDATE,
                                           USER,
                                           2,
                                           1,
                                           V_LIC_NBR,
                                           V_LIC_TYPE,
                                           V_BRKR_PORT_CD,
                                           NULL,
                                           V_DCLTN_NBR,
                                           V_DCLTN_DT,
                                           V_DCLTN_TYPE_CD,
                                           NULL,
                                           NULL,
                                           NULL,
                                           NULL,
                                           NULL,
                                           :PARAMETER.P_USER_ID,
                                           :PARAMETER.P_WS_ID,
                                           V_MSG_TXT);

                  IF V_BRKR_AMT != 1
                  THEN
                     IF V_MSG_TXT IS NOT NULL
                     THEN
                        STR.DISPALERT (V_MSG_TXT, 'ERROR');
                     END IF;

                     RET :=
                        STR.DispALERT (
                           'لا يمكن الخصم الخصم من رصيد المخلص راجع الحاسب الألي',
                           'ERROR');
                     TERMINATE_FUN;
                  END IF;
               END IF;

               -------تعديل حالة البيان الى مفسوح ومنتهي------
               UPDATE DECLARATIONS
                  SET DCLTN_STA_CD = CONSTS.GET_CONST_VAL ('DCLTN.DSX_RLSD')
                WHERE     PORT_CD = :BA_OUT_REQS.PORT_CD
                      AND DCLTN_ISN = v_DCLTN_ISN;

               COMMIT;
            ELSE
               RET :=
                  STR.DispALERT (
                     'لا يمكن الخصم والفسح بسبب وجود أوامر قبض غير محصلة على البيان',
                     'ERROR');
               TERMINATE_FUN;
            END IF;
         ELSE
            RET :=
               STR.DispALERT (
                  'لا يمكن الخصم والفسح راجع الحاسب الألي',
                  'ERROR');
            TERMINATE_FUN;
         END IF;
      ELSE
         TERMINATE_FUN;
      END IF;
   END IF;
END;
```

### PU CHK_INV_ITEMS (Procedure, 85 lines)

```plsql
PROCEDURE CHK_INV_ITEMS IS
	V_INV_CNT  NUMBER;
	V_ITEM_CNT NUMBER;
	V_INV_AMT  NUMBER;
	V_ITEM_AMT NUMBER;

 	v_dcltn_isn		NUMBER;
 	v_dcltn_type_cd  	NUMBER;
 	v_dcltn_stop     	NUMBER;
BEGIN

 SELECT dcltn_isn INTO v_dcltn_isn FROM VSSL_BLS
 WHERE  port_cd 	= :BA_OUT_REQS.PORT_CD
 AND    MFST_TYPE = :BA_OUT_REQS.MFST_TYPE
 AND    MFST_NBR	= :BA_OUT_REQS.MFST_NBR
 AND    MFST_DT	= :BA_OUT_REQS.MFST_DT
 AND    BL_SEQ    = :BA_OUT_REQS.BL_SEQ
 ;


 SELECT DCLTN_TYPE_CD,DCLTN_STOP INTO v_DCLTN_TYPE_CD,v_DCLTN_STOP
 FROM   DECLARATIONS
 WHERE  PORT_CD    = :BA_OUT_REQS.PORT_CD
 AND    DCLTN_ISN  = v_DCLTN_ISN
 ;

	SELECT COUNT(*)
	INTO   V_INV_CNT
	FROM   DCLTN_INVOICES
	WHERE  PORT_CD   = :BA_OUT_REQS.PORT_CD
	AND    DCLTN_ISN = v_DCLTN_ISN
	;

	IF NVL(V_INV_CNT, 0) = 0 THEN
		Str.DispAlert('لا توجد فواتير مربوطة على المعاملة','ERROR');
		TERMINATE_FUN;
	END IF;

	SELECT SUM(ITEMS_CNT)
	INTO   V_INV_CNT
	FROM   DCLTN_INVOICES
	WHERE  PORT_CD   = :BA_OUT_REQS.PORT_CD
	AND    DCLTN_ISN = v_DCLTN_ISN
	;

	SELECT COUNT(*)
	INTO   V_ITEM_CNT
	FROM   DCLTN_ITEMS
	WHERE  PORT_CD   = :BA_OUT_REQS.PORT_CD
	AND    DCLTN_ISN = v_DCLTN_ISN
	;

	IF NVL(V_ITEM_CNT, 0) = 0 THEN
		Str.DispAlert('لا توجد أصناف مربوطة على المعاملة','ERROR');
		TERMINATE_FUN;
	END IF;

	IF V_INV_CNT <> V_ITEM_CNT THEN
		Str.DispAlert('إجمالي عدد الأصناف في الفواتير لا يساوي عدد الأصناف المربوطة على المعاملة','ERROR');
		TERMINATE_FUN;
	END IF;
	--DEVELOPED BY KAMEL EL SAYED(EXT. 4145) TO PREVENT CHECKING OF THE EQUALTY OF TOTAL VALUE
      --OF ITEMS AND VALUE OF INVOICE.24/7/2006
IF  v_dcltn_type_cd  <> CONSTS.GET_CONST_VAL('DCLTN.DT_PX') THEN
	SELECT SUM(TOTAL_EXPS)
	INTO   V_INV_AMT
	FROM   DCLTN_INVOICES
	WHERE  PORT_CD   = :BA_OUT_REQS.PORT_CD
	AND    DCLTN_ISN = v_DCLTN_ISN
	;

	SELECT SUM(INV_COST)
	INTO   V_ITEM_AMT
	FROM   DCLTN_ITEMS
	WHERE  PORT_CD   = :BA_OUT_REQS.PORT_CD
	AND    DCLTN_ISN = v_DCLTN_ISN
	;

	IF V_INV_AMT <> V_ITEM_AMT THEN
		Str.DispAlert('إجمالي قيمة الأصناف لا يساوي إجمالي قيمة الفواتير','ERROR');
		TERMINATE_FUN;
	END IF;
END IF;

END;
```

### PU CHK_INSTRUCTIONS (Function, 33 lines)

```plsql
FUNCTION CHK_INSTRUCTIONS RETURN BOOLEAN IS
	HAVE_INSTS BOOLEAN := FALSE;
	V_TODAY DATE;
	V_RET  NUMBER;
	v_dcltn_isn		NUMBER;
 	v_dcltn_type_cd  	NUMBER;
 	v_dcltn_stop     	NUMBER;
	V_DCLTN_STA_CD	NUMBER;
BEGIN

 SELECT dcltn_isn INTO v_dcltn_isn FROM VSSL_BLS
 WHERE  port_cd = :BA_OUT_REQS.PORT_CD
 AND    MFST_TYPE = :BA_OUT_REQS.MFST_TYPE
 AND    MFST_NBR	= :BA_OUT_REQS.MFST_NBR
 AND    MFST_DT	= :BA_OUT_REQS.MFST_DT
 AND    BL_SEQ    = :BA_OUT_REQS.BL_SEQ
 ;

 SELECT DCLTN_TYPE_CD,DCLTN_STA_CD,DCLTN_STOP INTO v_DCLTN_TYPE_CD,V_DCLTN_STA_CD,v_DCLTN_STOP
 FROM   DECLARATIONS
 WHERE  PORT_CD    = :BA_OUT_REQS.PORT_CD
 AND    DCLTN_ISN  = v_DCLTN_ISN
 ;


	V_TODAY := HIJDATE.CUR_HIJ_DATE;
	V_RET := DCLTN.CHK_INSTRUCTIONS(:PARAMETER.P_PORT_TYPE, :BA_OUT_REQS.PORT_CD, V_DCLTN_ISN, V_DCLTN_STA_CD, V_TODAY);
	IF V_RET = 1 THEN
		HAVE_INSTS := TRUE;
	END IF;

	RETURN HAVE_INSTS;
END;
```

### PU CHK_AGNT_INV (Procedure, 102 lines)

```plsql
PROCEDURE CHK_AGNT_INV IS
 -- CR-6209
   v_recs             NUMBER;
   v_allowed_days     NUMBER;
   v_msg_txt          VARCHAR2(2000);
   v_coll_ordr_nbr    NUMBER(10);
   v_amt              NUMBER(15,2);
   v_mobile_no        VARCHAR2(20);
   v_rep_nbr          NUMBER(10);
   v_inv_dt           DATE;
   v_month_no         VARCHAR2(2);
   v_empty_recs       NUMBER;
   P_RETURN_TYPE   NUMBER;
   P_REJECT_RESONS   VARCHAR2(2000);
   v_COLL_ORDR_DT DATE ;
    v_COLL_ORDR_CTGRY NUMBER;
    v_ivr_nbr   NUMBER;
BEGIN


IF NVL(gnrl.get_customs_setting('ACTIVE_FEES_OLD_BND',18),0) = 1 THEN

    IF gnrl.get_customs_setting ('PORT_CD', 999) = 10 THEN
      :BA_OUT_REQS.shpg_agnt_nbr := gnrl.get_customs_setting ('SHPG_NBR_JIS', 18) ;
    ELSIF gnrl.get_customs_setting ('PORT_CD', 999) = 30 THEN
      :BA_OUT_REQS.shpg_agnt_nbr := gnrl.get_customs_setting ('SHPG_NBR_KAS', 18) ;
    END IF;
:BA_OUT_REQS.COLL_ORDR_STA := 1 ;
    IF :BA_OUT_REQS.shpg_agnt_nbr IS NOT NULL THEN
            v_allowed_days := NVL(GNRL.GET_CUSTOMS_SETTING('BOUND_INV_FREE_PRIOD',999),5); -- فترة السماح لتسديد الفاتورة باليوم
            select count(*)
            into v_recs
            from BA_OUT_REQS s,coll_orders o
            where s.shpg_agnt_nbr = :BA_OUT_REQS.shpg_agnt_nbr
              and s.ivr_nbr is not null
              and nvl(o.COLL_ORDR_STA,1) = 1 -- غير محصل
              AND o.ivr_nbr = s.ivr_nbr
              AND o.port_cd = s.port_cd
              AND hijdate_db.hij_date_diff_in_days(o.COLL_ORDR_DT,hijdate_db.cur_hij_date) >= v_allowed_days;

        IF (NVL(v_recs,0) + NVL(v_empty_recs,0)) > 0 THEN -- فاتورة أو اكثر تجاوزت مدة السماح
              select
                     --rep_nbr,
                     inv_dt,month_no,ivr_nbr , coll_ordr_nbr , COLL_ORDR_DT , COLL_ORDR_CTGRY
              INTO  v_inv_dt,v_month_no ,v_ivr_nbr ,v_coll_ordr_nbr ,v_COLL_ORDR_DT , v_COLL_ORDR_CTGRY
              FROM
              (   SELECT --s.ivr_nbr,
                    -- s.rep_nbr,
                     hijdate_db.to_greg(o.coll_ordr_dt) inv_dt,
                     TO_CHAR(hijdate_db.to_greg(o.coll_ordr_dt),'mm') month_no ,  o.ivr_nbr , o.coll_ordr_nbr , o.COLL_ORDR_DT , o.COLL_ORDR_CTGRY
              FROM BA_OUT_REQS s,coll_orders o
              WHERE s.shpg_agnt_nbr = :BA_OUT_REQS.shpg_agnt_nbr
                AND s.ivr_nbr IS NOT NULL
                AND NVL(o.COLL_ORDR_STA,1) = 1 -- غير محصل
                AND hijdate_db.hij_date_diff_in_days(o.COLL_ORDR_DT,hijdate_db.cur_hij_date) >= v_allowed_days
                AND s.ivr_nbr = o.ivr_nbr
                AND s.port_cd = o.port_cd)
        WHERE ROWNUM = 1 ;
             --------------------
              BEGIN
                           ---
              SELECT SUM(d.amt)
              INTO v_amt
                FROM coll_order_dtls d
                WHERE d.PORT_CD         = :BA_OUT_REQS.PORT_CD
                  AND d.COLL_ORDR_NBR   = v_COLL_ORDR_NBR
                  AND d.COLL_ORDR_DT    = v_COLL_ORDR_DT
                  AND d.COLL_ORDR_CTGRY = v_COLL_ORDR_CTGRY ;
              EXCEPTION
                WHEN OTHERS THEN
                NULL;
              END;
              ------------------------
              v_msg_txt := 'فاتورة مستحقة برقم'||' '||v_ivr_nbr||' '||'بقيمة'||' '||v_amt||' '||'ريال';
              v_msg_txt := 'لا يمكن إنشاء المذكرة لوجود'||' '||v_msg_txt||' '||'نأمل منكم المبادرة بالسداد لاستكمال رفع المذكرة';
              --------
              --sms
            /*  begin
                select REP_MOBILE_NBR
                into v_mobile_no
                from reps
                where rep_nbr = v_rep_nbr
                  and port_cd = :BA_OUT_REQS.PORT_CD
                ;
              exception
                when others then
                null;
              end;*/
        END IF;

            P_RETURN_TYPE:= 2 ; --REJECTED
            P_REJECT_RESONS := v_msg_txt;
           --  DBMS_OUTPUT.Put_Line ('P_RETURN_TYPE='||P_RETURN_TYPE);
           --  DBMS_OUTPUT.Put_Line ('P_REJECT_RESONS='||P_REJECT_RESONS);
            IF v_msg_txt IS NOT NULL THEN
              STR.DISPALERT(v_msg_txt,'ERROR');
              RAISE FORM_TRIGGER_FAILURE;
            END IF;
    END IF;
END IF;

END;
```

### PU CHECK_MOVING_BL (Procedure, 82 lines)

```plsql
PROCEDURE CHECK_MOVING_BL IS
	NEW_STRG_LOC NUMBER;
	ALERT_RET NUMBER;
	NEW_BL_STA_CD NUMBER;
BEGIN
 IF :BA_STRG_REQ_ITEMS.BL_SEQ IS NOT NULL	-- FROM SHIPMENT
 THEN
		IF :BA_OUT_REQS.OUT_DIRECTION_CD = 4 THEN
			NEW_STRG_LOC := 3;	-- TO TRANSHIPMENT AREA
			NEW_BL_STA_CD := 35;
			--ALERT_RET := STR.DISPALERT('سيتم تحويل أصناف البوليصة المخرجة من الايداع الى انتظار المسافنة ؟','USR_CONFIRM');
			ALERT_RET := STR.DISPARBMSG(18,187,'CONFIRM');
			IF ALERT_RET = ALERT_BUTTON2 THEN
				RAISE FORM_TRIGGER_FAILURE;
			END IF;
		ELSIF :BA_OUT_REQS.OUT_DIRECTION_CD = 6 THEN
			NEW_STRG_LOC := 4;	-- TO TRANSIT AREA
			NEW_BL_STA_CD := 7;
			--ALERT_RET := STR.DISPALERT('سيتم تحويل أصناف البوليصة المخرجة من الايداع الى انتظار الترانزيت؟','USR_CONFIRM');
			ALERT_RET := STR.DISPARBMSG(18,188,'CONFIRM');
		IF ALERT_RET = ALERT_BUTTON2 THEN
			RAISE FORM_TRIGGER_FAILURE;
		END IF;
		ELSE
			--STR.DISPALERT('يجب مراجعة سبب الاخراج من منطقة الايداع','ERROR');
			STR.DISPARBMSG(18,189,'ERROR');
			RAISE FORM_TRIGGER_FAILURE;
		END IF;


	DECLARE
		CURSOR VB_CURSOR IS
			SELECT BSRI.PORT_CD,BOI.MFST_TYPE,BOI.MFST_NBR,BOI.MFST_DT,BOI.BL_SEQ
			FROM BA_STRG_REQ_ITEMS BSRI,BA_OUT_ITEMS BOI
			WHERE BOI.PORT_CD = :BA_OUT_REQS.PORT_CD
			AND BOI.OUT_REQ_NBR = :BA_OUT_REQS.OUT_REQ_NBR
			AND BOI.OUT_REQ_DT = :BA_OUT_REQS.OUT_REQ_DT
			AND BOI.STRG_REQ_NBR = BSRI.STRG_REQ_NBR
			AND BOI.STRG_REQ_DT = BSRI.STRG_REQ_DT
			AND BOI.STRD_ITEM_SEQ = BSRI.STRD_ITEM_SEQ;
		CURSOR VBI_CURSOR IS
			SELECT BSRI.PORT_CD,BOI.MFST_TYPE,BOI.MFST_NBR,BOI.MFST_DT,BOI.BL_SEQ,BL_ITEM_SEQ
			FROM BA_STRG_REQ_ITEMS BSRI,BA_OUT_ITEMS BOI
			WHERE BOI.PORT_CD = :BA_OUT_REQS.PORT_CD
			AND BOI.OUT_REQ_NBR = :BA_OUT_REQS.OUT_REQ_NBR
			AND BOI.OUT_REQ_DT = :BA_OUT_REQS.OUT_REQ_DT
			AND BOI.STRG_REQ_NBR = BSRI.STRG_REQ_NBR
			AND BOI.STRG_REQ_DT = BSRI.STRG_REQ_DT
			AND BOI.STRD_ITEM_SEQ = BSRI.STRD_ITEM_SEQ;
	BEGIN
		FOR I IN VBI_CURSOR LOOP
			UPDATE VSSL_BL_ITEMS SET ITEM_STA_CD = 1,STRG_LOC_CD = NEW_STRG_LOC
			WHERE PORT_CD = I.PORT_CD
			AND MFST_TYPE = I.MFST_TYPE
			AND MFST_NBR = I.MFST_NBR
			AND MFST_DT = I.MFST_DT
			AND BL_SEQ = I.BL_SEQ
			AND ITEM_SEQ = I.BL_ITEM_SEQ
			AND ITEM_STA_CD = 4;
		END LOOP;
		FOR I IN VB_CURSOR LOOP
			UPDATE VSSL_BLS VB SET BL_STA_CD = NEW_BL_STA_CD,STRG_LOC_CD = NEW_STRG_LOC
			WHERE PORT_CD = I.PORT_CD
			AND MFST_TYPE = I.MFST_TYPE
			AND MFST_NBR = I.MFST_NBR
			AND MFST_DT = I.MFST_DT
			AND BL_SEQ = I.BL_SEQ
			AND BL_STA_CD = 7
			AND NOT EXISTS
			(SELECT 1 FROM VSSL_BL_ITEMS VBI
			WHERE VB.PORT_CD = VBI.PORT_CD AND VB.MFST_TYPE = VBI.MFST_TYPE
			AND VB.MFST_NBR = VBI.MFST_NBR AND VB.MFST_DT = VBI.MFST_DT
			AND VB.BL_SEQ = VBI.BL_SEQ AND ITEM_STA_CD = 4);
		END LOOP;
	END;
END IF;

	EXCEPTION
		WHEN NO_DATA_FOUND THEN NULL;
		WHEN OTHERS THEN NULL;

END;
```

### PU CHECK_EXPORT_CARGO (Procedure, 157 lines)

```plsql
PROCEDURE CHECK_EXPORT_CARGO(V_PORT_CD NUMBER, V_DCLTN_ISN NUMBER) IS
VAR_SUM_ITEM NUMBER;
VAR_SUM_ITEM_TON NUMBER;
VAR_SUM_ITEM_BRL NUMBER;
VAR_SUM_BILL NUMBER;
VAR_SUM_BILL_TON NUMBER;
VAR_SUM_BILl_BRL NUMBER;
v_DCLTN_TYPE_CD  NUMBER;
BEGIN

 SELECT DCLTN_TYPE_CD INTO v_DCLTN_TYPE_CD
 FROM   DECLARATIONS
 WHERE  PORT_CD    = V_PORT_CD
 AND    DCLTN_ISN  = v_DCLTN_ISN
 ;

--&&& BY MOHAMED ABD EL_MONEM (EXT. : 4853) @ 23/03/2005 IN ORDER TO CORRECT ERRORS WHICH APPEAR AFTER NEW LIB.
--IF :PARAMETER.P_PORT_TYPE = DCLTN.PT_AIR THEN
	IF :PARAMETER.P_PORT_TYPE = CONSTS.GET_CONST_VAL('DCLTN.PT_AIR') THEN
--&&& END
	     SELECT SUM(GROSS_WT) INTO VAR_SUM_ITEM FROM DCLTN_ITEMS
	     WHERE  PORT_CD    = V_PORT_CD
	     AND    DCLTN_ISN  = V_DCLTN_ISN
		;

	     IF VAR_SUM_ITEM IS NULL THEN
      	 Str.DispAlert('لا توجد أصناف مربوطة على المعاملة','ERROR');
	       TERMINATE_FUN;
	     END IF;


	     SELECT SUM(TOT_ORG_WT) INTO VAR_SUM_BILL FROM BILLS BILL
	     WHERE  PORT_CD    = V_PORT_CD
	     AND    STMT_ISN  = V_DCLTN_ISN
		;
--&&& BY MOHAMED ABD EL_MONEM (EXT. : 4853) @ 23/03/2005 IN ORDER TO CORRECT ERRORS WHICH APPEAR AFTER NEW LIB.
--ELSIF :PARAMETER.P_PORT_TYPE = DCLTN.PT_DRY THEN
	ELSIF :PARAMETER.P_PORT_TYPE = CONSTS.GET_CONST_VAL('DCLTN.PT_DRY') THEN
--&&& END
	     SELECT SUM(GROSS_WT) INTO VAR_SUM_ITEM FROM DCLTN_ITEMS
	     WHERE  PORT_CD    = V_PORT_CD
	     AND    DCLTN_ISN  = V_DCLTN_ISN
		;

	     IF VAR_SUM_ITEM IS NULL THEN
      	 Str.DispAlert('لا توجد أصناف مربوطة على المعاملة','ERROR');
	       TERMINATE_FUN;
	     END IF;

	     SELECT SUM(BL_TOT_KG_WGT) INTO VAR_SUM_BILL FROM VSSL_BLS BILL
	     WHERE  PORT_CD    = V_PORT_CD
	     AND    DCLTN_ISN  = V_DCLTN_ISN
		;
--&&& BY MOHAMED ABD EL_MONEM (EXT. : 4853) @ 23/03/2005 IN ORDER TO CORRECT ERRORS WHICH APPEAR AFTER NEW LIB.
--ELSIF :PARAMETER.P_PORT_TYPE = DCLTN.PT_SEA THEN
	ELSIF :PARAMETER.P_PORT_TYPE = CONSTS.GET_CONST_VAL('DCLTN.PT_SEA') THEN
	     IF v_DCLTN_TYPE_CD = CONSTS.GET_CONST_VAL('DCLTN.DT_PX') THEN
--&&& END
		     SELECT SUM(INV_QTY), NVL(SUM(BARREL_QTY), 0) INTO VAR_SUM_ITEM_TON, VAR_SUM_ITEM_BRL  FROM DCLTN_ITEMS
		     WHERE  PORT_CD    = V_PORT_CD
		     AND    DCLTN_ISN  = V_DCLTN_ISN
			;

		     IF VAR_SUM_ITEM_TON IS NULL THEN
      		 Str.DispAlert('لا توجد أصناف مربوطة على المعاملة','ERROR');
	      	 TERMINATE_FUN;
		     END IF;

		     SELECT SUM(TONS_QTY), NVL(SUM(BARRELS_QTY), 0) INTO VAR_SUM_BILL_TON, VAR_SUM_BILL_BRL  FROM VSSL_BLS BILL
		     WHERE  PORT_CD    = V_PORT_CD
		     AND    DCLTN_ISN  = V_DCLTN_ISN
			;
		ELSE
		     SELECT SUM(GROSS_WT) INTO VAR_SUM_ITEM FROM DCLTN_ITEMS
		     WHERE  PORT_CD    = V_PORT_CD
		     AND    DCLTN_ISN  = V_DCLTN_ISN
			;

		     IF VAR_SUM_ITEM IS NULL THEN
      		 Str.DispAlert('لا توجد أصناف مربوطة على المعاملة','ERROR');
	      	 TERMINATE_FUN;
		     END IF;

		     SELECT SUM(BL_TOT_KG_WGT) INTO VAR_SUM_BILL FROM VSSL_BLS BILL
		     WHERE  PORT_CD    = V_PORT_CD
		     AND    DCLTN_ISN  = V_DCLTN_ISN
			;
		END IF;
	END IF;

--&&& BY MOHAMED ABD EL_MONEM (EXT. : 4853) @ 23/03/2005 IN ORDER TO CORRECT ERRORS WHICH APPEAR AFTER NEW LIB.
--IF :PARAMETER.P_PORT_TYPE = DCLTN.PT_SEA THEN
	IF :PARAMETER.P_PORT_TYPE = CONSTS.GET_CONST_VAL('DCLTN.PT_SEA') THEN
--     	IF :DCLTN_TYPE_CD = DCLTN.DT_PX THEN
	     	IF v_DCLTN_TYPE_CD = CONSTS.GET_CONST_VAL('DCLTN.DT_PX') THEN
--&&& END
		     IF VAR_SUM_BILL_TON IS NULL THEN
      	        Str.DispAlert('لا توجد بوالص مربوطة على المعاملة','ERROR');
     	      	  TERMINATE_FUN;
		     ELSE
      		 IF VAR_SUM_BILL_TON != VAR_SUM_ITEM_TON OR VAR_SUM_BILL_BRL != VAR_SUM_ITEM_BRL THEN
	      	   Str.DispAlert('مجموع كميات الأصناف لا يساوي مجموع كميات البوالص','ERROR');
	      	   TERMINATE_FUN;
		       END IF;
		     END IF;
		ELSE
		     IF VAR_SUM_BILL IS NULL THEN
--&&& BY MOHAMED ABD EL_MONEM (EXT. : 4853) @ 23/03/2005 IN ORDER TO CORRECT ERRORS WHICH APPEAR AFTER NEW LIB.
--		     IF :DCLTN_TYPE_CD = DCLTN.DT_PRX THEN
			     IF v_DCLTN_TYPE_CD = CONSTS.GET_CONST_VAL('DCLTN.DT_PRX') THEN
--&&& END
            		  Str.DispAlert('لا توجد بوالص مربوطة على الصادر الشخصي','INFORMATION');
				ELSE
	      	        Str.DispAlert('لا توجد بوالص مربوطة على المعاملة','ERROR');
      	      	  TERMINATE_FUN;
			      END IF;
		     ELSE
      		 IF VAR_SUM_BILL != VAR_SUM_ITEM THEN
	      	   Str.DispAlert('مجموع أوزان الأصناف لا يساوي مجموع أوزان البوالص','ERROR');
	      	   TERMINATE_FUN;
		       END IF;
		     END IF;
		END IF;
--&&& BY MOHAMED ABD EL_MONEM (EXT. : 4853) @ 23/03/2005 IN ORDER TO CORRECT ERRORS WHICH APPEAR AFTER NEW LIB.
--ELSIF :PARAMETER.P_PORT_TYPE = DCLTN.PT_AIR THEN
	ELSIF :PARAMETER.P_PORT_TYPE = CONSTS.GET_CONST_VAL('DCLTN.PT_AIR') THEN
	     IF VAR_SUM_BILL IS NULL THEN
--	     IF :DCLTN_TYPE_CD = DCLTN.DT_PRX THEN
		     IF v_DCLTN_TYPE_CD = CONSTS.GET_CONST_VAL('DCLTN.DT_PRX') THEN
--&&& END
            	  Str.DispAlert('لا توجد بوالص مربوطة على الصادر الشخصي','INFORMATION');
			ELSE
      	        Str.DispAlert('لا توجد بوالص مربوطة على المعاملة','ERROR');
            	  TERMINATE_FUN;
		      END IF;
	     ELSE
      	 IF VAR_SUM_BILL != VAR_SUM_ITEM THEN
	         Str.DispAlert('مجموع أوزان الأصناف لا يساوي مجموع أوزان البوالص','ERROR');
      	   TERMINATE_FUN;
	       END IF;
	     END IF;

--&&& BY MOHAMED ABD EL_MONEM (EXT. : 4853) @ 23/03/2005 IN ORDER TO CORRECT ERRORS WHICH APPEAR AFTER NEW LIB.
--ELSIF :PARAMETER.P_PORT_TYPE = DCLTN.PT_DRY THEN
	ELSIF :PARAMETER.P_PORT_TYPE = CONSTS.GET_CONST_VAL('DCLTN.PT_DRY') THEN
--&&& END
	     IF VAR_SUM_BILL IS NULL THEN
     	        Str.DispAlert('لا توجد بوالص مربوطة على المعاملة','ERROR');
	     ELSE
      	 IF VAR_SUM_BILL != VAR_SUM_ITEM THEN
	         Str.DispAlert('مجموع أوزان الأصناف لا يساوي مجموع أوزان البوالص','ERROR');
      	   TERMINATE_FUN;
	       END IF;
	     END IF;

	END IF;
END CHECK_EXPORT_CARGO;
```

### PU CALL_OUT_ITEMS_LOV (Procedure, 39 lines)

```plsql
PROCEDURE CALL_OUT_ITEMS_LOV IS
 PL_ID PARAMLIST;
 OUT_ITEM_EXISTS NUMBER := 0;
BEGIN
 SELECT COUNT(*) INTO OUT_ITEM_EXISTS FROM DUAL
 WHERE EXISTS (SELECT * FROM BA_OUT_ITEMS WHERE PORT_CD = :BA_OUT_REQS.PORT_CD
               AND OUT_REQ_NBR = :BA_OUT_REQS.OUT_REQ_NBR
               AND OUT_REQ_DT = :BA_OUT_REQS.OUT_REQ_DT);
 IF OUT_ITEM_EXISTS = 0 THEN
  --MESSAGE('لا يوجد أصناف إخراج');--
  --MESSAGE('لا يوجد أصناف إخراج');--
  STR.DISPARBMSG(18,186,'ERROR');
  RETURN;
 END IF;
 PL_ID := GET_PARAMETER_LIST('LOV_BA_OUT_ITEMS');
 IF ID_NULL(PL_ID) THEN
  PL_ID := CREATE_PARAMETER_LIST('LOV_BA_OUT_ITEMS');
  IF ID_NULL(PL_ID) THEN
   STR.DISPALERT('Error creating parameter list LOV_BA_OUT_ITEMS','SYSTEM_ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  ADD_PARAMETER(PL_ID,'WINDOW_TITLE',TEXT_PARAMETER,'قائمة أصناف طلب إخراج بضائع من منطقة الإيداع');
  ADD_PARAMETER(PL_ID,'WINDOW_WIDTH',TEXT_PARAMETER,7.5);
  ADD_PARAMETER(PL_ID,'WINDOW_X_POS',TEXT_PARAMETER,0.4);
  ADD_PARAMETER(PL_ID,'WINDOW_Y_POS',TEXT_PARAMETER,1);
  ADD_PARAMETER(PL_ID,'ROW_COUNT',TEXT_PARAMETER,12);

  ADD_PARAMETER(PL_ID,'P_PORT_CD',TEXT_PARAMETER,:BA_OUT_REQS.PORT_CD);
  ADD_PARAMETER(PL_ID,'P_REQ_NBR',TEXT_PARAMETER,:BA_OUT_REQS.OUT_REQ_NBR);
  ADD_PARAMETER(PL_ID,'P_REQ_DT',TEXT_PARAMETER,:BA_OUT_REQS.OUT_REQ_DT);

  CALL_FORM('LOV_BA_OUT_ITEMS.FMX',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID);

  DESTROY_PARAMETER_LIST(PL_ID);
 ELSE
  STR.DISPALERT('Parameter list '||'LOV_BA_OUT_ITEMS'||' already EXISTS!','INFORMATION');
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
END;
```

### PU ADJUST_ITEM_QTY_WGT (Procedure, 48 lines)

```plsql
PROCEDURE ADJUST_ITEM_QTY_WGT IS
	SUM_OUT_PKGS_QTY	NUMBER;
	SUM_OUT_PKGS_WGT	NUMBER;
	QTY_BALC		NUMBER;
	WGT_BALC		NUMBER;
BEGIN
	SELECT NVL(SUM (boi.OUT_PKGS_QTY),0),NVL(SUM(boi.OUT_PKGS_WGT),0)  INTO SUM_OUT_PKGS_QTY,SUM_OUT_PKGS_WGT
				FROM ba_out_items boi
				WHERE boi.PORT_CD=:BA_STRG_REQ_ITEMS.PORT_CD
				AND boi.STRG_REQ_NBR=:BA_STRG_REQ_ITEMS.STRG_REQ_NBR
				AND boi.STRG_REQ_DT=:BA_STRG_REQ_ITEMS.STRG_REQ_DT
				AND boi.STRD_ITEM_SEQ=:BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ;

		IF :GLOBAL.QTY_ITEM = 'BA_RPKG_RSLTD_ITEMS.RSLTD_QTY_BALC' THEN
				QTY_BALC	:=:BA_RPKG_RSLTD_ITEMS.RSLTD_QTY - SUM_OUT_PKGS_QTY;
				WGT_BALC	:=:BA_RPKG_RSLTD_ITEMS.RSLTD_WGT - SUM_OUT_PKGS_WGT;
		ELSE
				QTY_BALC	:=:BA_STRG_REQ_ITEMS.ACTL_QTY - SUM_OUT_PKGS_QTY;
				WGT_BALC	:=:BA_STRG_REQ_ITEMS.ACTL_WGT - SUM_OUT_PKGS_WGT;
		END IF;

		-- IF IT'S THE SAME QTY AND WGT OK RETURN--
		IF  NAME_IN(:GLOBAL.QTY_ITEM) = QTY_BALC AND NAME_IN(:GLOBAL.WGT_ITEM)= WGT_BALC THEN
				RETURN;
		END IF;

		--FOR DB --
		IF :GLOBAL.QTY_ITEM = 'BA_RPKG_RSLTD_ITEMS.RSLTD_QTY_BALC' THEN
				UPDATE BA_RPKG_RSLTD_ITEMS BRRI
				SET  BRRI.RSLTD_QTY_BALC=QTY_BALC,BRRI.RSLTD_WGT_BALC=WGT_BALC
				WHERE BRRI.PORT_CD 			=:BA_STRG_REQ_ITEMS.PORT_CD
				AND BRRI.STRG_REQ_NBR		=:BA_STRG_REQ_ITEMS.STRG_REQ_NBR
				AND BRRI.STRG_REQ_DT 		=:BA_STRG_REQ_ITEMS.STRG_REQ_DT
				AND BRRI.STRD_ITEM_SEQ 	=:BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ
				AND BRRI.RSLTD_ITEM_SEQ =:BA_RPKG_RSLTD_ITEMS.RSLTD_ITEM_SEQ;
		ELSE
				UPDATE BA_STRG_REQ_ITEMS BSRI
				SET PKGS_QTY_BALC = QTY_BALC, PKGS_WGT_BALC=WGT_BALC
				WHERE BSRI.PORT_CD=:BA_STRG_REQ_ITEMS.PORT_CD
				AND BSRI.STRG_REQ_NBR=:BA_STRG_REQ_ITEMS.STRG_REQ_NBR
				AND BSRI.STRG_REQ_DT =:BA_STRG_REQ_ITEMS.STRG_REQ_DT
				AND BSRI.STRD_ITEM_SEQ =:BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ ;
		END IF;
			FORMS_DDL('COMMIT');
			--FOR SCREEN --
			COPY(QTY_BALC,:GLOBAL.QTY_ITEM);
			COPY(WGT_BALC,:GLOBAL.WGT_ITEM);
END;
```

### PU ADJ_FUNS (Procedure, 110 lines)

```plsql
PROCEDURE adj_funs IS
 JOB_ID 		NUMBER;
 REQ_STA_CD 	NUMBER;
 GOODS_ORIGIN 	NUMBER := 1;
 DLVY_COUNT 	NUMBER;
 v_dcltn_isn	NUMBER;
 v_DCLTN_STA_CD  NUMBER;
 v_dcltn_stop     NUMBER;
 v_count		NUMBER;

BEGIN

 JOB_ID := :PARAMETER.P_JOB_ID;
 REQ_STA_CD := :BA_OUT_REQS.REQ_STA_CD;

 TMPLT.DISABLE_ALL_FUNS;

 IF GET_RECORD_PROPERTY(1,'BA_OUT_REQS',STATUS) IN ('CHANGED','QUERY') THEN
	SELECT GOODS_ORIGIN_CD INTO GOODS_ORIGIN FROM BA_STRG_REQS
  	WHERE PORT_CD = :BA_OUT_REQS.PORT_CD
      AND 	STRG_REQ_NBR = :BA_STRG_REQ_ITEMS.STRG_REQ_NBR
      AND   STRG_REQ_DT = :BA_STRG_REQ_ITEMS.STRG_REQ_DT
      ;

	IF GOODS_ORIGIN = 1 THEN
		TMPLT.ENABLE_FUN('OPEN_OUT_ITEMS');
	ELSE
		TMPLT.ENABLE_FUN('OPEN_IN_ITEMS');
	END IF;

  IF REQ_STA_CD = 1 THEN

	    TMPLT.ENABLE_FUN('TRNFR2REVIEW');
	    TMPLT.ENABLE_FUN('DEL_ALL');

    IF :BA_STRG_REQ_ITEMS.STRG_REQ_NBR IS NOT NULL THEN
     	TMPLT.ENABLE_FUN('OUT_ALL');
     	TMPLT.ENABLE_FUN('OUT_SELECTED_ITEMS');
    END IF;

  ELSIF REQ_STA_CD = 2 THEN
    TMPLT.ENABLE_FUN('REJECT_REQ');
    TMPLT.ENABLE_FUN('ACCEPT_REQ');

  ELSIF REQ_STA_CD = 3 THEN
	     TMPLT.ENABLE_FUN('TRNFR2REVIEW');
	     TMPLT.ENABLE_FUN('DEL_ALL');

    IF :BA_STRG_REQ_ITEMS.STRG_REQ_NBR IS NOT NULL THEN
	     TMPLT.ENABLE_FUN('OUT_ALL');
	     TMPLT.ENABLE_FUN('OUT_SELECTED_ITEMS');
    END IF;

ELSIF REQ_STA_CD = 4 THEN


   --IF :OUT_DIRECTION_CD IN (2,3) THEN
	IF :OUT_DIRECTION_CD IN (3) THEN

			SELECT COUNT(*) INTO V_COUNT
			FROM (
				SELECT dcltn_isn FROM VSSL_BLS
				WHERE  port_cd 	= :BA_OUT_REQS.PORT_CD
				AND    MFST_TYPE  = :BA_OUT_REQS.MFST_TYPE
				AND    MFST_NBR	= :BA_OUT_REQS.MFST_NBR
				AND    MFST_DT	= :BA_OUT_REQS.MFST_DT
				AND    BL_SEQ     = :BA_OUT_REQS.BL_SEQ
			     )
			     ;

			 	IF V_COUNT > 0 THEN

				SELECT DCLTN_ISN INTO V_DCLTN_ISN
				FROM (
						SELECT dcltn_isn FROM VSSL_BLS
						WHERE  port_cd 	= :BA_OUT_REQS.PORT_CD
						AND    MFST_TYPE  = :BA_OUT_REQS.MFST_TYPE
						AND    MFST_NBR	= :BA_OUT_REQS.MFST_NBR
						AND    MFST_DT	= :BA_OUT_REQS.MFST_DT
						AND    BL_SEQ     = :BA_OUT_REQS.BL_SEQ
				     	)
				 ;

				 SELECT DCLTN_STA_CD,DCLTN_STOP INTO v_DCLTN_STA_CD,v_DCLTN_STOP
				 FROM   DECLARATIONS
				 WHERE  PORT_CD    = :BA_OUT_REQS.PORT_CD
				 AND    DCLTN_ISN  = v_DCLTN_ISN
				 ;
			 	END IF;

   	IF v_DCLTN_STA_CD = 2 AND V_DCLTN_STOP = 1 THEN
  		TMPLT.ENABLE_FUN('RELEAS_EXP_DCLT');
   	END IF;
   END IF;

    TMPLT.ENABLE_FUN('PRINT_REQ');


    SELECT COUNT(1) INTO DLVY_COUNT FROM DUAL WHERE EXISTS
    (SELECT 1 FROM SEA_DLVY_ITEMS WHERE PORT_CD = :BA_OUT_REQS.PORT_CD
    AND EXIT_REQ_NBR = :BA_OUT_REQS.OUT_REQ_NBR AND EXIT_REQ_DT = :BA_OUT_REQS.OUT_REQ_DT);

    IF DLVY_COUNT = 0 AND :OUT_DIRECTION_CD NOT IN (3) THEN
     TMPLT.ENABLE_FUN('CRRCT_REQ');
    END IF;

  END IF;

 END IF;
END;
```

### PU SET_OUT_ORDER_STATUS (Procedure, 150 lines)

```plsql
PROCEDURE SET_OUT_ORDER_STATUS IS
 JOB_ID NUMBER;
 REQ_STA_CD NUMBER;
BEGIN
 JOB_ID := :PARAMETER.P_JOB_ID;
 REQ_STA_CD := :BA_OUT_REQS.REQ_STA_CD;
 IF GET_RECORD_PROPERTY(1,'BA_OUT_REQS',STATUS) IN ('CHANGED','QUERY') THEN
  IF GET_ITEM_PROPERTY('BA_OUT_REQS.OUT_DIRECTION_CD',ENABLED) = 'TRUE' THEN
   SET_ITEM_PROPERTY('BA_OUT_REQS.OUT_DIRECTION_CD',INSERT_ALLOWED,PROPERTY_FALSE);
   SET_ITEM_PROPERTY('BA_OUT_REQS.OUT_DIRECTION_CD',UPDATE_ALLOWED,PROPERTY_FALSE);
  END IF;
  IF GET_ITEM_PROPERTY('BA_OUT_REQS.OUT_OWNR_NM',ENABLED) = 'TRUE' THEN
   SET_ITEM_PROPERTY('BA_OUT_REQS.OUT_OWNR_NM',INSERT_ALLOWED,PROPERTY_FALSE);
   SET_ITEM_PROPERTY('BA_OUT_REQS.OUT_OWNR_NM',UPDATE_ALLOWED,PROPERTY_FALSE);
  END IF;
  IF GET_ITEM_PROPERTY('BA_OUT_REQS.IMPR_NBR',ENABLED) = 'TRUE' THEN
   SET_ITEM_PROPERTY('BA_OUT_REQS.IMPR_NBR',INSERT_ALLOWED,PROPERTY_FALSE);
   SET_ITEM_PROPERTY('BA_OUT_REQS.IMPR_NBR',UPDATE_ALLOWED,PROPERTY_FALSE);
   SET_ITEM_PROPERTY('BA_OUT_REQS.IMPR_NBR_LOV_BUT',ENABLED,PROPERTY_FALSE);
  END IF;
  SET_ITEM_PROPERTY('BA_OUT_REQS.REQ_RMRKS',INSERT_ALLOWED,PROPERTY_FALSE);
  SET_ITEM_PROPERTY('BA_OUT_REQS.REQ_RMRKS',UPDATE_ALLOWED,PROPERTY_FALSE);
  INTRFACE.MAKE_BLOCK_QUERY_ONLY('BA_OUT_ITEMS');
  SET_ITEM_PROPERTY('BA_STRG_REQ_ITEMS.STRG_REQ_NBR',INSERT_ALLOWED,PROPERTY_FALSE);
  SET_ITEM_PROPERTY('BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ',INSERT_ALLOWED,PROPERTY_FALSE);
  SET_ITEM_PROPERTY('BA_STRG_REQ_ITEMS.STRG_REQ_LOV',ENABLED,PROPERTY_FALSE);
  SET_ITEM_PROPERTY('BA_STRG_REQ_ITEMS.STRG_ITEM_LOV',ENABLED,PROPERTY_FALSE);
  :GLOBAL.OUT_ITEMS_QUERY_ONLY := 'Y';
  IF REQ_STA_CD = 1 THEN
   IF :PARAMETER.P_USER_TYPE = 3 OR JOB_ID = 1 OR JOB_ID = 2 THEN
    IF GET_ITEM_PROPERTY('BA_OUT_REQS.OUT_DIRECTION_CD',ENABLED) = 'TRUE' THEN
     SET_ITEM_PROPERTY('BA_OUT_REQS.OUT_DIRECTION_CD',INSERT_ALLOWED,PROPERTY_TRUE);
     SET_ITEM_PROPERTY('BA_OUT_REQS.OUT_DIRECTION_CD',UPDATE_ALLOWED,PROPERTY_TRUE);
    END IF;
    IF GET_ITEM_PROPERTY('BA_OUT_REQS.OUT_OWNR_NM',ENABLED) = 'TRUE' THEN
     SET_ITEM_PROPERTY('BA_OUT_REQS.OUT_OWNR_NM',INSERT_ALLOWED,PROPERTY_TRUE);
     SET_ITEM_PROPERTY('BA_OUT_REQS.OUT_OWNR_NM',UPDATE_ALLOWED,PROPERTY_TRUE);
    END IF;
    IF GET_ITEM_PROPERTY('BA_OUT_REQS.IMPR_NBR',ENABLED) = 'TRUE' THEN
     SET_ITEM_PROPERTY('BA_OUT_REQS.IMPR_NBR',INSERT_ALLOWED,PROPERTY_TRUE);
     SET_ITEM_PROPERTY('BA_OUT_REQS.IMPR_NBR',UPDATE_ALLOWED,PROPERTY_TRUE);
     SET_ITEM_PROPERTY('BA_OUT_REQS.IMPR_NBR_LOV_BUT',ENABLED,PROPERTY_TRUE);
    END IF;
    SET_ITEM_PROPERTY('BA_OUT_REQS.REQ_RMRKS',INSERT_ALLOWED,PROPERTY_TRUE);
    SET_ITEM_PROPERTY('BA_OUT_REQS.REQ_RMRKS',UPDATE_ALLOWED,PROPERTY_TRUE);
    INTRFACE.MAKE_BLOCK_FULL_OPERATION('BA_OUT_ITEMS',TRUE,TRUE,TRUE);
    SET_ITEM_PROPERTY('BA_STRG_REQ_ITEMS.STRG_REQ_NBR',INSERT_ALLOWED,PROPERTY_TRUE);
    SET_ITEM_PROPERTY('BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ',INSERT_ALLOWED,PROPERTY_TRUE);
    SET_ITEM_PROPERTY('BA_STRG_REQ_ITEMS.STRG_REQ_LOV',ENABLED,PROPERTY_TRUE);
    SET_ITEM_PROPERTY('BA_STRG_REQ_ITEMS.STRG_ITEM_LOV',ENABLED,PROPERTY_TRUE);
    :GLOBAL.OUT_ITEMS_QUERY_ONLY := 'N';
   END IF;
  ELSIF REQ_STA_CD = 2 THEN
   IF JOB_ID = 2 OR JOB_ID = 1 THEN
    IF GET_ITEM_PROPERTY('BA_OUT_REQS.OUT_DIRECTION_CD',ENABLED) = 'TRUE' THEN
     SET_ITEM_PROPERTY('BA_OUT_REQS.OUT_DIRECTION_CD',INSERT_ALLOWED,PROPERTY_TRUE);
     SET_ITEM_PROPERTY('BA_OUT_REQS.OUT_DIRECTION_CD',UPDATE_ALLOWED,PROPERTY_TRUE);
    END IF;
    IF GET_ITEM_PROPERTY('BA_OUT_REQS.OUT_OWNR_NM',ENABLED) = 'TRUE' THEN
     SET_ITEM_PROPERTY('BA_OUT_REQS.OUT_OWNR_NM',INSERT_ALLOWED,PROPERTY_TRUE);
     SET_ITEM_PROPERTY('BA_OUT_REQS.OUT_OWNR_NM',UPDATE_ALLOWED,PROPERTY_TRUE);
    END IF;
    IF GET_ITEM_PROPERTY('BA_OUT_REQS.IMPR_NBR',ENABLED) = 'TRUE' THEN
     SET_ITEM_PROPERTY('BA_OUT_REQS.IMPR_NBR',INSERT_ALLOWED,PROPERTY_TRUE);
     SET_ITEM_PROPERTY('BA_OUT_REQS.IMPR_NBR',UPDATE_ALLOWED,PROPERTY_TRUE);
     SET_ITEM_PROPERTY('BA_OUT_REQS.IMPR_NBR_LOV_BUT',ENABLED,PROPERTY_TRUE);
    END IF;
    SET_ITEM_PROPERTY('BA_OUT_REQS.REQ_RMRKS',INSERT_ALLOWED,PROPERTY_TRUE);
    SET_ITEM_PROPERTY('BA_OUT_REQS.REQ_RMRKS',UPDATE_ALLOWED,PROPERTY_TRUE);
    INTRFACE.MAKE_BLOCK_FULL_OPERATION('BA_OUT_ITEMS',TRUE,TRUE,TRUE);
    SET_ITEM_PROPERTY('BA_STRG_REQ_ITEMS.STRG_REQ_NBR',INSERT_ALLOWED,PROPERTY_TRUE);
    SET_ITEM_PROPERTY('BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ',INSERT_ALLOWED,PROPERTY_TRUE);
    SET_ITEM_PROPERTY('BA_STRG_REQ_ITEMS.STRG_REQ_LOV',ENABLED,PROPERTY_TRUE);
    SET_ITEM_PROPERTY('BA_STRG_REQ_ITEMS.STRG_ITEM_LOV',ENABLED,PROPERTY_TRUE);
    :GLOBAL.OUT_ITEMS_QUERY_ONLY := 'N';
   END IF;
  ELSIF REQ_STA_CD = 3 THEN
   IF :PARAMETER.P_USER_TYPE = 3 OR JOB_ID = 1 OR JOB_ID = 2 THEN
    IF GET_ITEM_PROPERTY('BA_OUT_REQS.OUT_DIRECTION_CD',ENABLED) = 'TRUE' THEN
     SET_ITEM_PROPERTY('BA_OUT_REQS.OUT_DIRECTION_CD',INSERT_ALLOWED,PROPERTY_TRUE);
     SET_ITEM_PROPERTY('BA_OUT_REQS.OUT_DIRECTION_CD',UPDATE_ALLOWED,PROPERTY_TRUE);
    END IF;
    IF GET_ITEM_PROPERTY('BA_OUT_REQS.OUT_OWNR_NM',ENABLED) = 'TRUE' THEN
     SET_ITEM_PROPERTY('BA_OUT_REQS.OUT_OWNR_NM',INSERT_ALLOWED,PROPERTY_TRUE);
     SET_ITEM_PROPERTY('BA_OUT_REQS.OUT_OWNR_NM',UPDATE_ALLOWED,PROPERTY_TRUE);
    END IF;
    IF GET_ITEM_PROPERTY('BA_OUT_REQS.IMPR_NBR',ENABLED) = 'TRUE' THEN
     SET_ITEM_PROPERTY('BA_OUT_REQS.IMPR_NBR',INSERT_ALLOWED,PROPERTY_TRUE);
     SET_ITEM_PROPERTY('BA_OUT_REQS.IMPR_NBR',UPDATE_ALLOWED,PROPERTY_TRUE);
     SET_ITEM_PROPERTY('BA_OUT_REQS.IMPR_NBR_LOV_BUT',ENABLED,PROPERTY_TRUE);
    END IF;
    SET_ITEM_PROPERTY('BA_OUT_REQS.REQ_RMRKS',INSERT_ALLOWED,PROPERTY_TRUE);
    SET_ITEM_PROPERTY('BA_OUT_REQS.REQ_RMRKS',UPDATE_ALLOWED,PROPERTY_TRUE);
    INTRFACE.MAKE_BLOCK_FULL_OPERATION('BA_OUT_ITEMS',TRUE,TRUE,TRUE);
    SET_ITEM_PROPERTY('BA_STRG_REQ_ITEMS.STRG_REQ_NBR',INSERT_ALLOWED,PROPERTY_TRUE);
    SET_ITEM_PROPERTY('BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ',INSERT_ALLOWED,PROPERTY_TRUE);
    SET_ITEM_PROPERTY('BA_STRG_REQ_ITEMS.STRG_REQ_LOV',ENABLED,PROPERTY_TRUE);
    SET_ITEM_PROPERTY('BA_STRG_REQ_ITEMS.STRG_ITEM_LOV',ENABLED,PROPERTY_TRUE);
    :GLOBAL.OUT_ITEMS_QUERY_ONLY := 'N';
   END IF;
  ELSIF REQ_STA_CD = 4 THEN
   NULL;
   /*IF JOB_ID = 1 THEN
    IF GET_ITEM_PROPERTY('BA_OUT_REQS.OUT_DIRECTION_CD',ENABLED) = 'TRUE' THEN
     SET_ITEM_PROPERTY('BA_OUT_REQS.OUT_DIRECTION_CD',INSERT_ALLOWED,PROPERTY_TRUE);
     SET_ITEM_PROPERTY('BA_OUT_REQS.OUT_DIRECTION_CD',UPDATE_ALLOWED,PROPERTY_TRUE);
    END IF;
    IF GET_ITEM_PROPERTY('BA_OUT_REQS.OUT_OWNR_NM',ENABLED) = 'TRUE' THEN
     SET_ITEM_PROPERTY('BA_OUT_REQS.OUT_OWNR_NM',INSERT_ALLOWED,PROPERTY_TRUE);
     SET_ITEM_PROPERTY('BA_OUT_REQS.OUT_OWNR_NM',UPDATE_ALLOWED,PROPERTY_TRUE);
    END IF;
    IF GET_ITEM_PROPERTY('BA_OUT_REQS.IMPR_NBR',ENABLED) = 'TRUE' THEN
     SET_ITEM_PROPERTY('BA_OUT_REQS.IMPR_NBR',INSERT_ALLOWED,PROPERTY_TRUE);
     SET_ITEM_PROPERTY('BA_OUT_REQS.IMPR_NBR',UPDATE_ALLOWED,PROPERTY_TRUE);
     SET_ITEM_PROPERTY('BA_OUT_REQS.IMPR_NBR_LOV_BUT',ENABLED,PROPERTY_TRUE);
    END IF;
    SET_ITEM_PROPERTY('BA_OUT_REQS.REQ_RMRKS',INSERT_ALLOWED,PROPERTY_TRUE);
    SET_ITEM_PROPERTY('BA_OUT_REQS.REQ_RMRKS',UPDATE_ALLOWED,PROPERTY_TRUE);
    INTRFACE.MAKE_BLOCK_FULL_OPERATION('BA_OUT_ITEMS',TRUE,TRUE,TRUE);
    SET_ITEM_PROPERTY('BA_STRG_REQ_ITEMS.STRG_REQ_NBR',INSERT_ALLOWED,PROPERTY_TRUE);
    SET_ITEM_PROPERTY('BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ',INSERT_ALLOWED,PROPERTY_TRUE);
    SET_ITEM_PROPERTY('BA_STRG_REQ_ITEMS.STRG_REQ_LOV',ENABLED,PROPERTY_TRUE);
    SET_ITEM_PROPERTY('BA_STRG_REQ_ITEMS.STRG_ITEM_LOV',ENABLED,PROPERTY_TRUE);
    :GLOBAL.OUT_ITEMS_QUERY_ONLY := 'N';
   END IF;*/
  END IF;
 ELSE
  IF GET_ITEM_PROPERTY('BA_OUT_REQS.OUT_DIRECTION_CD',ENABLED) = 'TRUE' THEN
   SET_ITEM_PROPERTY('BA_OUT_REQS.OUT_DIRECTION_CD',INSERT_ALLOWED,PROPERTY_TRUE);
   SET_ITEM_PROPERTY('BA_OUT_REQS.OUT_DIRECTION_CD',UPDATE_ALLOWED,PROPERTY_TRUE);
  END IF;
  IF GET_ITEM_PROPERTY('BA_OUT_REQS.OUT_OWNR_NM',ENABLED) = 'TRUE' THEN
   SET_ITEM_PROPERTY('BA_OUT_REQS.OUT_OWNR_NM',INSERT_ALLOWED,PROPERTY_TRUE);
   SET_ITEM_PROPERTY('BA_OUT_REQS.OUT_OWNR_NM',UPDATE_ALLOWED,PROPERTY_TRUE);
  END IF;
  IF GET_ITEM_PROPERTY('BA_OUT_REQS.IMPR_NBR',ENABLED) = 'TRUE' THEN
   SET_ITEM_PROPERTY('BA_OUT_REQS.IMPR_NBR',INSERT_ALLOWED,PROPERTY_TRUE);
   SET_ITEM_PROPERTY('BA_OUT_REQS.IMPR_NBR',UPDATE_ALLOWED,PROPERTY_TRUE);
   SET_ITEM_PROPERTY('BA_OUT_REQS.IMPR_NBR_LOV_BUT',ENABLED,PROPERTY_TRUE);
  END IF;
  SET_ITEM_PROPERTY('BA_OUT_REQS.REQ_RMRKS',INSERT_ALLOWED,PROPERTY_TRUE);
  SET_ITEM_PROPERTY('BA_OUT_REQS.REQ_RMRKS',UPDATE_ALLOWED,PROPERTY_TRUE);
  INTRFACE.MAKE_BLOCK_FULL_OPERATION('BA_OUT_ITEMS',TRUE,TRUE,TRUE);
  SET_ITEM_PROPERTY('BA_STRG_REQ_ITEMS.STRG_REQ_NBR',INSERT_ALLOWED,PROPERTY_TRUE);
  SET_ITEM_PROPERTY('BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ',INSERT_ALLOWED,PROPERTY_TRUE);
  SET_ITEM_PROPERTY('BA_STRG_REQ_ITEMS.STRG_REQ_LOV',ENABLED,PROPERTY_TRUE);
  SET_ITEM_PROPERTY('BA_STRG_REQ_ITEMS.STRG_ITEM_LOV',ENABLED,PROPERTY_TRUE);
  :GLOBAL.OUT_ITEMS_QUERY_ONLY := 'N';
 END IF;
END;
```

### PU OUT_SELECTED_ITEMS_PROC (Procedure, 149 lines)

```plsql
PROCEDURE OUT_SELECTED_ITEMS_PROC IS
 ALERT_RET NUMBER;
 MESSAGE_LEVEL NUMBER;

 CURSOR STRG_ITEMS_CURSOR IS
  SELECT * FROM BA_STRG_REQ_ITEMS
  WHERE PORT_CD = :BA_OUT_REQS.PORT_CD AND
        STRG_REQ_NBR = :BA_STRG_REQ_ITEMS.STRG_REQ_NBR AND
        STRG_REQ_DT = :BA_STRG_REQ_ITEMS.STRG_REQ_DT AND
        REPKG_REQ_NBR IS NULL AND
        REPKG_REQ_DT IS NULL;
 STRG_ITEMS_CURSOR_RECORD STRG_ITEMS_CURSOR%ROWTYPE;
 CURSOR RSLTD_ITEMS_CURSOR IS
  SELECT BA_RPKG_RSLTD_ITEMS.PORT_CD AS PORT_CD,BA_RPKG_RSLTD_ITEMS.STRD_ITEM_SEQ AS STRD_ITEM_SEQ
         ,BA_RPKG_RSLTD_ITEMS.STRG_REQ_NBR AS STRG_REQ_NBR,BA_RPKG_RSLTD_ITEMS.STRG_REQ_DT AS STRG_REQ_DT
         ,BA_RPKG_RSLTD_ITEMS.RSLTD_ITEM_SEQ AS RSLTD_ITEM_SEQ,BA_RPKG_RSLTD_ITEMS.RSLTD_QTY_BALC AS RSLTD_QTY_BALC
         ,BA_RPKG_RSLTD_ITEMS.RSLTD_WGT_BALC AS RSLTD_WGT_BALC
  FROM BA_RPKG_RSLTD_ITEMS,BA_STRG_REQ_ITEMS,BA_REPKG_REQS
  WHERE BA_RPKG_RSLTD_ITEMS.PORT_CD = BA_STRG_REQ_ITEMS.PORT_CD
  AND BA_RPKG_RSLTD_ITEMS.STRG_REQ_NBR = BA_STRG_REQ_ITEMS.STRG_REQ_NBR
  AND BA_RPKG_RSLTD_ITEMS.STRG_REQ_DT = BA_STRG_REQ_ITEMS.STRG_REQ_DT
  AND BA_RPKG_RSLTD_ITEMS.STRD_ITEM_SEQ = BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ
  AND BA_STRG_REQ_ITEMS.PORT_CD = BA_REPKG_REQS.PORT_CD
  AND BA_STRG_REQ_ITEMS.REPKG_REQ_NBR = BA_REPKG_REQS.REPKG_REQ_NBR
  AND BA_STRG_REQ_ITEMS.REPKG_REQ_DT = BA_REPKG_REQS.REPKG_REQ_DT
  AND BA_REPKG_REQS.REQ_STA_CD = 4
  AND BA_STRG_REQ_ITEMS.PORT_CD = :BA_OUT_REQS.PORT_CD
  AND BA_STRG_REQ_ITEMS.STRG_REQ_NBR = :BA_STRG_REQ_ITEMS.STRG_REQ_NBR
  AND BA_STRG_REQ_ITEMS.STRG_REQ_DT = :BA_STRG_REQ_ITEMS.STRG_REQ_DT;
 RSLTD_ITEMS_CURSOR_RECORD RSLTD_ITEMS_CURSOR%ROWTYPE;
 OUT_ITEM_SEQ NUMBER;
 CHEK NUMBER;
BEGIN
CALL_STRD_ITEM_SEQ_LOV_FUN;

 --ALERT_RET := STR.DISPALERT('سوف يتم إخراج جميع أصناف طلب التخزين آليا. إضغط نعم للاستمرار','USR_CONFIRM');
 ALERT_RET := STR.DISPARBMSG(18,385,'CONFIRM');

 IF ALERT_RET = ALERT_BUTTON1 THEN
 	-----------------****** IF ALERT_BUTTON
  MESSAGE_LEVEL := :SYSTEM.MESSAGE_LEVEL;
  :SYSTEM.MESSAGE_LEVEL := 25;
   DO_KEY('COMMIT_FORM');
  :SYSTEM.MESSAGE_LEVEL := MESSAGE_LEVEL;
  ----***LOOP 1
  OPEN STRG_ITEMS_CURSOR;
  IF STRG_ITEMS_CURSOR%ISOPEN THEN
  	----***LOOP 1
   LOOP

    FETCH STRG_ITEMS_CURSOR INTO STRG_ITEMS_CURSOR_RECORD;
    EXIT WHEN STRG_ITEMS_CURSOR%NOTFOUND OR STRG_ITEMS_CURSOR%NOTFOUND IS NULL;

    CHEK := EXTRACT_SEQ(:GLOBAL.STRD_ITEM_SEQ,STRG_ITEMS_CURSOR_RECORD.STRD_ITEM_SEQ) ;
   IF CHEK = 1 THEN
    	--IF FOR CHEK
    SELECT COUNT(*) INTO OUT_ITEM_SEQ FROM BA_OUT_ITEMS
    WHERE PORT_CD = :BA_OUT_REQS.PORT_CD AND OUT_REQ_NBR = :BA_OUT_REQS.OUT_REQ_NBR
    AND OUT_REQ_DT = :BA_OUT_REQS.OUT_REQ_DT;
    IF OUT_ITEM_SEQ = 0 THEN
     OUT_ITEM_SEQ := 1;
    ELSE
     SELECT MAX(OUT_ITEM_SEQ) + 1 INTO OUT_ITEM_SEQ FROM BA_OUT_ITEMS
     WHERE PORT_CD = :BA_OUT_REQS.PORT_CD AND OUT_REQ_NBR = :BA_OUT_REQS.OUT_REQ_NBR
     AND OUT_REQ_DT = :BA_OUT_REQS.OUT_REQ_DT;
    END IF;
    IF STRG_ITEMS_CURSOR_RECORD.PKGS_QTY_BALC <> 0 OR STRG_ITEMS_CURSOR_RECORD.PKGS_WGT_BALC <> 0 THEN

     INSERT INTO BA_OUT_ITEMS (PORT_CD,OUT_REQ_NBR,OUT_REQ_DT,OUT_ITEM_SEQ,
                               STRG_REQ_NBR,STRG_REQ_DT,STRD_ITEM_SEQ,RSLTD_ITEM_SEQ,
                               OUT_PKGS_QTY,OUT_ITEM_RMRKS,OUT_PKGS_WGT)
     VALUES(:BA_OUT_REQS.PORT_CD,:BA_OUT_REQS.OUT_REQ_NBR,
     :BA_OUT_REQS.OUT_REQ_DT,OUT_ITEM_SEQ,STRG_ITEMS_CURSOR_RECORD.STRG_REQ_NBR,
     STRG_ITEMS_CURSOR_RECORD.STRG_REQ_DT,STRG_ITEMS_CURSOR_RECORD.STRD_ITEM_SEQ,
     NULL,STRG_ITEMS_CURSOR_RECORD.PKGS_QTY_BALC,NULL,STRG_ITEMS_CURSOR_RECORD.PKGS_WGT_BALC);

     UPDATE BA_STRG_REQ_ITEMS SET PKGS_QTY_BALC = 0,PKGS_WGT_BALC = 0
     WHERE PORT_CD = :BA_OUT_REQS.PORT_CD AND STRG_REQ_NBR = :BA_STRG_REQ_ITEMS.STRG_REQ_NBR
     AND STRG_REQ_DT = :BA_STRG_REQ_ITEMS.STRG_REQ_DT AND STRD_ITEM_SEQ = STRG_ITEMS_CURSOR_RECORD.STRD_ITEM_SEQ;

    END IF;
    --IF FOR CHEK
    END IF;
   END LOOP;
    ----***LOOP 1
  END IF;
   ----***LOOP 1

  ----***LOOP 2
  OPEN RSLTD_ITEMS_CURSOR;
  IF RSLTD_ITEMS_CURSOR%ISOPEN THEN
  	----***LOOP 2
   LOOP
    FETCH RSLTD_ITEMS_CURSOR INTO RSLTD_ITEMS_CURSOR_RECORD;
    EXIT WHEN RSLTD_ITEMS_CURSOR%NOTFOUND OR RSLTD_ITEMS_CURSOR%NOTFOUND IS NULL;

     CHEK := EXTRACT_SEQ(:GLOBAL.STRD_ITEM_SEQ,STRG_ITEMS_CURSOR_RECORD.STRD_ITEM_SEQ) ;
     IF CHEK = 1 THEN
    	--IF FOR CHEK

    SELECT COUNT(*) INTO OUT_ITEM_SEQ FROM BA_OUT_ITEMS
    WHERE PORT_CD = :BA_OUT_REQS.PORT_CD AND OUT_REQ_NBR = :BA_OUT_REQS.OUT_REQ_NBR
    AND OUT_REQ_DT = :BA_OUT_REQS.OUT_REQ_DT;
    IF OUT_ITEM_SEQ = 0 THEN
    OUT_ITEM_SEQ := 1;
    ELSE
     SELECT MAX(OUT_ITEM_SEQ) + 1 INTO OUT_ITEM_SEQ FROM BA_OUT_ITEMS
     WHERE PORT_CD = :BA_OUT_REQS.PORT_CD AND OUT_REQ_NBR = :BA_OUT_REQS.OUT_REQ_NBR
     AND OUT_REQ_DT = :BA_OUT_REQS.OUT_REQ_DT;
    END IF;

    IF RSLTD_ITEMS_CURSOR_RECORD.RSLTD_QTY_BALC <> 0 OR RSLTD_ITEMS_CURSOR_RECORD.RSLTD_WGT_BALC <> 0 THEN

     INSERT INTO BA_OUT_ITEMS (PORT_CD,OUT_REQ_NBR,OUT_REQ_DT,OUT_ITEM_SEQ,
                               STRG_REQ_NBR,STRG_REQ_DT,STRD_ITEM_SEQ,RSLTD_ITEM_SEQ,
                               OUT_PKGS_QTY,OUT_ITEM_RMRKS,OUT_PKGS_WGT)
     VALUES(:BA_OUT_REQS.PORT_CD,:BA_OUT_REQS.OUT_REQ_NBR,
     :BA_OUT_REQS.OUT_REQ_DT,OUT_ITEM_SEQ,RSLTD_ITEMS_CURSOR_RECORD.STRG_REQ_NBR,
     RSLTD_ITEMS_CURSOR_RECORD.STRG_REQ_DT,RSLTD_ITEMS_CURSOR_RECORD.STRD_ITEM_SEQ,
     RSLTD_ITEMS_CURSOR_RECORD.RSLTD_ITEM_SEQ,RSLTD_ITEMS_CURSOR_RECORD.RSLTD_QTY_BALC,NULL,RSLTD_ITEMS_CURSOR_RECORD.RSLTD_WGT_BALC);

     UPDATE BA_RPKG_RSLTD_ITEMS SET RSLTD_QTY_BALC = 0,RSLTD_WGT_BALC = 0
     WHERE PORT_CD = :BA_OUT_REQS.PORT_CD AND STRG_REQ_NBR = :BA_STRG_REQ_ITEMS.STRG_REQ_NBR
     AND STRG_REQ_DT = :BA_STRG_REQ_ITEMS.STRG_REQ_DT AND STRD_ITEM_SEQ = RSLTD_ITEMS_CURSOR_RECORD.STRD_ITEM_SEQ
     AND RSLTD_ITEM_SEQ = RSLTD_ITEMS_CURSOR_RECORD.RSLTD_ITEM_SEQ;
    END IF;
    	END IF ;
    	--IF FOR CHEK
   END LOOP;
   	----***LOOP 2
  END IF;
   	----***LOOP 2
  :SYSTEM.MESSAGE_LEVEL := 25;
  COMMIT;

  IF GET_BLOCK_PROPERTY('BA_STRG_REQ_ITEMS',STATUS) <> 'NEW' THEN
   :GLOBAL.STRG_REQ_NBR := :BA_STRG_REQ_ITEMS.STRG_REQ_NBR;
   :GLOBAL.STRG_REQ_DT := :BA_STRG_REQ_ITEMS.STRG_REQ_DT;
   :GLOBAL.STRD_ITEM_SEQ := :BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ;
   :GLOBAL.EXEC_QUERY_NOW := 1;
   GO_BLOCK('BA_STRG_REQ_ITEMS');
   EXECUTE_QUERY;
   GO_BLOCK('BA_OUT_ITEMS');
   EXECUTE_QUERY;
  END IF;
  -----------------****** IF ALERT_BUTTON
 END IF;
 :SYSTEM.MESSAGE_LEVEL := MESSAGE_LEVEL;
END;
```

### PU OUT_ALL_ITEMS_PROC (Procedure, 112 lines)

```plsql
PROCEDURE OUT_ALL_ITEMS_PROC IS
 ALERT_RET NUMBER;
 MESSAGE_LEVEL NUMBER;
 CURSOR STRG_ITEMS_CURSOR IS
  SELECT * FROM BA_STRG_REQ_ITEMS
  WHERE PORT_CD = :BA_OUT_REQS.PORT_CD AND
        STRG_REQ_NBR = :BA_STRG_REQ_ITEMS.STRG_REQ_NBR AND
        STRG_REQ_DT = :BA_STRG_REQ_ITEMS.STRG_REQ_DT AND
        REPKG_REQ_NBR IS NULL AND
        REPKG_REQ_DT IS NULL;
 STRG_ITEMS_CURSOR_RECORD STRG_ITEMS_CURSOR%ROWTYPE;
 CURSOR RSLTD_ITEMS_CURSOR IS
  SELECT BA_RPKG_RSLTD_ITEMS.PORT_CD AS PORT_CD,BA_RPKG_RSLTD_ITEMS.STRD_ITEM_SEQ AS STRD_ITEM_SEQ
         ,BA_RPKG_RSLTD_ITEMS.STRG_REQ_NBR AS STRG_REQ_NBR,BA_RPKG_RSLTD_ITEMS.STRG_REQ_DT AS STRG_REQ_DT
         ,BA_RPKG_RSLTD_ITEMS.RSLTD_ITEM_SEQ AS RSLTD_ITEM_SEQ,BA_RPKG_RSLTD_ITEMS.RSLTD_QTY_BALC AS RSLTD_QTY_BALC
         ,BA_RPKG_RSLTD_ITEMS.RSLTD_WGT_BALC AS RSLTD_WGT_BALC
  FROM BA_RPKG_RSLTD_ITEMS,BA_STRG_REQ_ITEMS,BA_REPKG_REQS
  WHERE BA_RPKG_RSLTD_ITEMS.PORT_CD = BA_STRG_REQ_ITEMS.PORT_CD
  AND BA_RPKG_RSLTD_ITEMS.STRG_REQ_NBR = BA_STRG_REQ_ITEMS.STRG_REQ_NBR
  AND BA_RPKG_RSLTD_ITEMS.STRG_REQ_DT = BA_STRG_REQ_ITEMS.STRG_REQ_DT
  AND BA_RPKG_RSLTD_ITEMS.STRD_ITEM_SEQ = BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ
  AND BA_STRG_REQ_ITEMS.PORT_CD = BA_REPKG_REQS.PORT_CD
  AND BA_STRG_REQ_ITEMS.REPKG_REQ_NBR = BA_REPKG_REQS.REPKG_REQ_NBR
  AND BA_STRG_REQ_ITEMS.REPKG_REQ_DT = BA_REPKG_REQS.REPKG_REQ_DT
  AND BA_REPKG_REQS.REQ_STA_CD = 4
  AND BA_STRG_REQ_ITEMS.PORT_CD = :BA_OUT_REQS.PORT_CD
  AND BA_STRG_REQ_ITEMS.STRG_REQ_NBR = :BA_STRG_REQ_ITEMS.STRG_REQ_NBR
  AND BA_STRG_REQ_ITEMS.STRG_REQ_DT = :BA_STRG_REQ_ITEMS.STRG_REQ_DT;
 RSLTD_ITEMS_CURSOR_RECORD RSLTD_ITEMS_CURSOR%ROWTYPE;
 OUT_ITEM_SEQ NUMBER;
BEGIN
 --ALERT_RET := STR.DISPALERT('سوف يتم إخراج جميع أصناف طلب التخزين آليا. إضغط نعم للاستمرار','USR_CONFIRM');
 ALERT_RET := STR.DISPARBMSG(18,385,'CONFIRM');
 IF ALERT_RET = ALERT_BUTTON1 THEN
  MESSAGE_LEVEL := :SYSTEM.MESSAGE_LEVEL;
  :SYSTEM.MESSAGE_LEVEL := 25;
  DO_KEY('COMMIT_FORM');
  :SYSTEM.MESSAGE_LEVEL := MESSAGE_LEVEL;
  OPEN STRG_ITEMS_CURSOR;
  IF STRG_ITEMS_CURSOR%ISOPEN THEN
   LOOP
    FETCH STRG_ITEMS_CURSOR INTO STRG_ITEMS_CURSOR_RECORD;
    EXIT WHEN STRG_ITEMS_CURSOR%NOTFOUND OR STRG_ITEMS_CURSOR%NOTFOUND IS NULL;
    SELECT COUNT(*) INTO OUT_ITEM_SEQ FROM BA_OUT_ITEMS
    WHERE PORT_CD = :BA_OUT_REQS.PORT_CD AND OUT_REQ_NBR = :BA_OUT_REQS.OUT_REQ_NBR
    AND OUT_REQ_DT = :BA_OUT_REQS.OUT_REQ_DT;
    IF OUT_ITEM_SEQ = 0 THEN
     OUT_ITEM_SEQ := 1;
    ELSE
     SELECT MAX(OUT_ITEM_SEQ) + 1 INTO OUT_ITEM_SEQ FROM BA_OUT_ITEMS
     WHERE PORT_CD = :BA_OUT_REQS.PORT_CD AND OUT_REQ_NBR = :BA_OUT_REQS.OUT_REQ_NBR
     AND OUT_REQ_DT = :BA_OUT_REQS.OUT_REQ_DT;
    END IF;
    IF STRG_ITEMS_CURSOR_RECORD.PKGS_QTY_BALC <> 0 OR STRG_ITEMS_CURSOR_RECORD.PKGS_WGT_BALC <> 0 THEN
     INSERT INTO BA_OUT_ITEMS (PORT_CD,OUT_REQ_NBR,OUT_REQ_DT,OUT_ITEM_SEQ,
                               STRG_REQ_NBR,STRG_REQ_DT,STRD_ITEM_SEQ,RSLTD_ITEM_SEQ,
                               OUT_PKGS_QTY,OUT_ITEM_RMRKS,OUT_PKGS_WGT)
     VALUES(:BA_OUT_REQS.PORT_CD,:BA_OUT_REQS.OUT_REQ_NBR,
     :BA_OUT_REQS.OUT_REQ_DT,OUT_ITEM_SEQ,STRG_ITEMS_CURSOR_RECORD.STRG_REQ_NBR,
     STRG_ITEMS_CURSOR_RECORD.STRG_REQ_DT,STRG_ITEMS_CURSOR_RECORD.STRD_ITEM_SEQ,
     NULL,STRG_ITEMS_CURSOR_RECORD.PKGS_QTY_BALC,NULL,STRG_ITEMS_CURSOR_RECORD.PKGS_WGT_BALC);
     UPDATE BA_STRG_REQ_ITEMS SET PKGS_QTY_BALC = 0,PKGS_WGT_BALC = 0
     WHERE PORT_CD = :BA_OUT_REQS.PORT_CD AND STRG_REQ_NBR = :BA_STRG_REQ_ITEMS.STRG_REQ_NBR
     AND STRG_REQ_DT = :BA_STRG_REQ_ITEMS.STRG_REQ_DT AND STRD_ITEM_SEQ = STRG_ITEMS_CURSOR_RECORD.STRD_ITEM_SEQ;
    END IF;
   END LOOP;
  END IF;
  OPEN RSLTD_ITEMS_CURSOR;
  IF RSLTD_ITEMS_CURSOR%ISOPEN THEN
   LOOP
    FETCH RSLTD_ITEMS_CURSOR INTO RSLTD_ITEMS_CURSOR_RECORD;
    EXIT WHEN RSLTD_ITEMS_CURSOR%NOTFOUND OR RSLTD_ITEMS_CURSOR%NOTFOUND IS NULL;
    SELECT COUNT(*) INTO OUT_ITEM_SEQ FROM BA_OUT_ITEMS
    WHERE PORT_CD = :BA_OUT_REQS.PORT_CD AND OUT_REQ_NBR = :BA_OUT_REQS.OUT_REQ_NBR
    AND OUT_REQ_DT = :BA_OUT_REQS.OUT_REQ_DT;
    IF OUT_ITEM_SEQ = 0 THEN
     OUT_ITEM_SEQ := 1;
    ELSE
     SELECT MAX(OUT_ITEM_SEQ) + 1 INTO OUT_ITEM_SEQ FROM BA_OUT_ITEMS
     WHERE PORT_CD = :BA_OUT_REQS.PORT_CD AND OUT_REQ_NBR = :BA_OUT_REQS.OUT_REQ_NBR
     AND OUT_REQ_DT = :BA_OUT_REQS.OUT_REQ_DT;
    END IF;
    IF RSLTD_ITEMS_CURSOR_RECORD.RSLTD_QTY_BALC <> 0 OR RSLTD_ITEMS_CURSOR_RECORD.RSLTD_WGT_BALC <> 0 THEN
     INSERT INTO BA_OUT_ITEMS (PORT_CD,OUT_REQ_NBR,OUT_REQ_DT,OUT_ITEM_SEQ,
                               STRG_REQ_NBR,STRG_REQ_DT,STRD_ITEM_SEQ,RSLTD_ITEM_SEQ,
                               OUT_PKGS_QTY,OUT_ITEM_RMRKS,OUT_PKGS_WGT)
     VALUES(:BA_OUT_REQS.PORT_CD,:BA_OUT_REQS.OUT_REQ_NBR,
     :BA_OUT_REQS.OUT_REQ_DT,OUT_ITEM_SEQ,RSLTD_ITEMS_CURSOR_RECORD.STRG_REQ_NBR,
     RSLTD_ITEMS_CURSOR_RECORD.STRG_REQ_DT,RSLTD_ITEMS_CURSOR_RECORD.STRD_ITEM_SEQ,
     RSLTD_ITEMS_CURSOR_RECORD.RSLTD_ITEM_SEQ,RSLTD_ITEMS_CURSOR_RECORD.RSLTD_QTY_BALC,NULL,RSLTD_ITEMS_CURSOR_RECORD.RSLTD_WGT_BALC);
     UPDATE BA_RPKG_RSLTD_ITEMS SET RSLTD_QTY_BALC = 0,RSLTD_WGT_BALC = 0
     WHERE PORT_CD = :BA_OUT_REQS.PORT_CD AND STRG_REQ_NBR = :BA_STRG_REQ_ITEMS.STRG_REQ_NBR
     AND STRG_REQ_DT = :BA_STRG_REQ_ITEMS.STRG_REQ_DT AND STRD_ITEM_SEQ = RSLTD_ITEMS_CURSOR_RECORD.STRD_ITEM_SEQ
     AND RSLTD_ITEM_SEQ = RSLTD_ITEMS_CURSOR_RECORD.RSLTD_ITEM_SEQ;
    END IF;
   END LOOP;
  END IF;
  :SYSTEM.MESSAGE_LEVEL := 25;
  COMMIT;
  IF GET_BLOCK_PROPERTY('BA_STRG_REQ_ITEMS',STATUS) <> 'NEW' THEN
   :GLOBAL.STRG_REQ_NBR := :BA_STRG_REQ_ITEMS.STRG_REQ_NBR;
   :GLOBAL.STRG_REQ_DT := :BA_STRG_REQ_ITEMS.STRG_REQ_DT;
   :GLOBAL.STRD_ITEM_SEQ := :BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ;
   :GLOBAL.EXEC_QUERY_NOW := 1;
   GO_BLOCK('BA_STRG_REQ_ITEMS');
   EXECUTE_QUERY;
   GO_BLOCK('BA_OUT_ITEMS');
   EXECUTE_QUERY;
  END IF;
 END IF;
 :SYSTEM.MESSAGE_LEVEL := MESSAGE_LEVEL;
END;
```

### PU MAKE_ITEMS_REQUIRED (Procedure, 12 lines)

```plsql
PROCEDURE MAKE_ITEMS_REQUIRED(IS_REQUIRED IN BOOLEAN) IS
BEGIN
 IF IS_REQUIRED THEN
  SET_ITEM_PROPERTY('BA_OUT_REQS.OUT_REQ_DT',REQUIRED,PROPERTY_TRUE);
  --SET_ITEM_PROPERTY('BA_STRG_REQ_ITEMS.STRG_REQ_NBR',REQUIRED,PROPERTY_TRUE);
  SET_ITEM_PROPERTY('BA_OUT_REQS.OUT_DIRECTION_CD',REQUIRED,PROPERTY_TRUE);
 ELSE
  SET_ITEM_PROPERTY('BA_OUT_REQS.OUT_REQ_DT',REQUIRED,PROPERTY_FALSE);
  --SET_ITEM_PROPERTY('BA_STRG_REQ_ITEMS.STRG_REQ_NBR',REQUIRED,PROPERTY_FALSE);
  SET_ITEM_PROPERTY('BA_OUT_REQS.OUT_DIRECTION_CD',REQUIRED,PROPERTY_FALSE);
 END IF;
END;
```

### PU EXTRACT_SEQ (Function, 28 lines)

```plsql
FUNCTION EXTRACT_SEQ(V_GLOBAL_SEQ VARCHAR2, V_CURR_SEQ NUMBER) RETURN NUMBER IS
V_STR VARCHAR2(1000):= V_GLOBAL_SEQ ;
V_SEQ NUMBER;
V_RTRN NUMBER ;

BEGIN

  LOOP
      V_SEQ :=TO_NUMBER( SUBSTR(V_STR,1,INSTR(V_STR,',')-1));
          IF V_SEQ = V_CURR_SEQ THEN
              V_RTRN := 1;
              EXIT WHEN 1=1;
          END IF;

          V_STR:= SUBSTR(V_STR,INSTR(V_STR,',')+1,LENGTH(V_STR));

          IF INSTR(V_STR,',') = 0  OR V_STR IS NULL THEN
              IF TO_NUMBER(V_STR) = V_CURR_SEQ THEN
                  V_RTRN := 1 ;
              ELSE
                  V_RTRN := 0;
              END IF;
              EXIT WHEN 1=1 ;
          END IF;
  END LOOP;
  RETURN V_RTRN ;

END;
```

### PU ENABLE_OUT_REQ (Procedure, 11 lines)

```plsql
PROCEDURE ENABLE_OUT_REQ(ENABLE IN BOOLEAN) IS
BEGIN
 GO_ITEM('BA_OUT_REQS.REQ_RMRKS');
 intrface.Make_Field_Entrable('BA_OUT_REQS.OUT_REQ_NBR',ENABLE);
 intrface.Make_Field_Entrable('BA_OUT_REQS.OUT_REQ_DT',ENABLE);
 IF ENABLE THEN
  SET_ITEM_PROPERTY('BA_OUT_REQS.OUT_LOV_BUT',ENABLED,PROPERTY_TRUE);
 ELSE
  SET_ITEM_PROPERTY('BA_OUT_REQS.OUT_LOV_BUT',ENABLED,PROPERTY_FALSE);
 END IF;
END;
```

### PU DEL_ALL_ITEMS_PROC (Procedure, 89 lines)

```plsql
PROCEDURE DEL_ALL_ITEMS_PROC IS
 ALERT_RET NUMBER;
 MESSAGE_LEVEL NUMBER;
 CURSOR OUT_ITEMS_CURSOR IS
  SELECT * FROM BA_OUT_ITEMS
  WHERE PORT_CD = :BA_OUT_REQS.PORT_CD AND OUT_REQ_NBR = :BA_OUT_REQS.OUT_REQ_NBR
  AND OUT_REQ_DT = :BA_OUT_REQS.OUT_REQ_DT
  AND (PORT_CD,OUT_REQ_NBR,OUT_REQ_DT,OUT_ITEM_SEQ) NOT IN
  (SELECT PORT_CD,NVL(EXIT_REQ_NBR,0),NVL(EXIT_REQ_DT,TO_DATE('1/1/1000','DD/MM/YYYY')),NVL(OUT_ITEM_SEQ,0) FROM SEA_DLVY_ITEMS);
 OUT_ITEMS_CURSOR_RECORD OUT_ITEMS_CURSOR%ROWTYPE;
 CURSOR STRG_ITEMS_CURSOR IS
  SELECT PORT_CD,STRG_REQ_NBR,STRG_REQ_DT,STRD_ITEM_SEQ,SUM(OUT_PKGS_QTY) AS QTY,SUM(OUT_PKGS_WGT) AS WGT
  FROM BA_OUT_ITEMS
  WHERE RSLTD_ITEM_SEQ IS NULL
  AND PORT_CD = :BA_OUT_REQS.PORT_CD AND OUT_REQ_NBR = :BA_OUT_REQS.OUT_REQ_NBR
  AND OUT_REQ_DT = :BA_OUT_REQS.OUT_REQ_DT
  AND (PORT_CD,OUT_REQ_NBR,OUT_REQ_DT,OUT_ITEM_SEQ) NOT IN
  (SELECT PORT_CD,NVL(EXIT_REQ_NBR,0),NVL(EXIT_REQ_DT,TO_DATE('1/1/1000','DD/MM/YYYY')),NVL(OUT_ITEM_SEQ,0) FROM SEA_DLVY_ITEMS)
  GROUP BY PORT_CD,STRG_REQ_NBR,STRG_REQ_DT,STRD_ITEM_SEQ;
 STRG_ITEMS_CURSOR_RECORD STRG_ITEMS_CURSOR%ROWTYPE;
 CURSOR RSLTD_ITEMS_CURSOR IS
  SELECT PORT_CD,STRG_REQ_NBR,STRG_REQ_DT,STRD_ITEM_SEQ,RSLTD_ITEM_SEQ,SUM(OUT_PKGS_QTY) AS QTY,SUM(OUT_PKGS_WGT) AS WGT
  FROM BA_OUT_ITEMS
  WHERE RSLTD_ITEM_SEQ IS NOT NULL
  AND PORT_CD = :BA_OUT_REQS.PORT_CD AND OUT_REQ_NBR = :BA_OUT_REQS.OUT_REQ_NBR
  AND OUT_REQ_DT = :BA_OUT_REQS.OUT_REQ_DT
  AND (PORT_CD,OUT_REQ_NBR,OUT_REQ_DT,OUT_ITEM_SEQ) NOT IN
  (SELECT PORT_CD,NVL(EXIT_REQ_NBR,0),NVL(EXIT_REQ_DT,TO_DATE('1/1/1000','DD/MM/YYYY')),NVL(OUT_ITEM_SEQ,0) FROM SEA_DLVY_ITEMS)
  GROUP BY PORT_CD,STRG_REQ_NBR,STRG_REQ_DT,STRD_ITEM_SEQ,RSLTD_ITEM_SEQ;
 RSLTD_ITEMS_CURSOR_RECORD RSLTD_ITEMS_CURSOR%ROWTYPE;
BEGIN
 --ALERT_RET := STR.DISPALERT('سوف يتم حذف جميع أصناف طلب الإخراج . إضغط نعم للاستمرار','USR_CONFIRM');
 ALERT_RET := STR.DISPARBMSG(18,395,'CONFIRM');
 IF ALERT_RET = ALERT_BUTTON1 THEN
  OPEN STRG_ITEMS_CURSOR;
  IF STRG_ITEMS_CURSOR%ISOPEN THEN
   LOOP
    FETCH STRG_ITEMS_CURSOR INTO STRG_ITEMS_CURSOR_RECORD;
    EXIT WHEN STRG_ITEMS_CURSOR%NOTFOUND OR STRG_ITEMS_CURSOR%NOTFOUND IS NULL;
    UPDATE BA_STRG_REQ_ITEMS SET PKGS_QTY_BALC = PKGS_QTY_BALC + STRG_ITEMS_CURSOR_RECORD.QTY
                                ,PKGS_WGT_BALC = PKGS_WGT_BALC + STRG_ITEMS_CURSOR_RECORD.WGT
    WHERE BA_STRG_REQ_ITEMS.PORT_CD = STRG_ITEMS_CURSOR_RECORD.PORT_CD
    AND BA_STRG_REQ_ITEMS.STRG_REQ_NBR = STRG_ITEMS_CURSOR_RECORD.STRG_REQ_NBR
    AND BA_STRG_REQ_ITEMS.STRG_REQ_DT = STRG_ITEMS_CURSOR_RECORD.STRG_REQ_DT
    AND BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ = STRG_ITEMS_CURSOR_RECORD.STRD_ITEM_SEQ;
   END LOOP;
  END IF;
  OPEN RSLTD_ITEMS_CURSOR;
  IF RSLTD_ITEMS_CURSOR%ISOPEN THEN
   LOOP
    FETCH RSLTD_ITEMS_CURSOR INTO RSLTD_ITEMS_CURSOR_RECORD;
    EXIT WHEN RSLTD_ITEMS_CURSOR%NOTFOUND OR RSLTD_ITEMS_CURSOR%NOTFOUND IS NULL;
    UPDATE BA_RPKG_RSLTD_ITEMS SET RSLTD_QTY_BALC = RSLTD_QTY_BALC + RSLTD_ITEMS_CURSOR_RECORD.QTY
                                ,RSLTD_WGT_BALC = RSLTD_WGT_BALC + RSLTD_ITEMS_CURSOR_RECORD.WGT
    WHERE BA_RPKG_RSLTD_ITEMS.PORT_CD = RSLTD_ITEMS_CURSOR_RECORD.PORT_CD
    AND BA_RPKG_RSLTD_ITEMS.STRG_REQ_NBR = RSLTD_ITEMS_CURSOR_RECORD.STRG_REQ_NBR
    AND BA_RPKG_RSLTD_ITEMS.STRG_REQ_DT = RSLTD_ITEMS_CURSOR_RECORD.STRG_REQ_DT
    AND BA_RPKG_RSLTD_ITEMS.STRD_ITEM_SEQ = RSLTD_ITEMS_CURSOR_RECORD.STRD_ITEM_SEQ
    AND BA_RPKG_RSLTD_ITEMS.RSLTD_ITEM_SEQ = RSLTD_ITEMS_CURSOR_RECORD.RSLTD_ITEM_SEQ;
   END LOOP;
  END IF;
  OPEN OUT_ITEMS_CURSOR;
  IF OUT_ITEMS_CURSOR%ISOPEN THEN
   LOOP
    FETCH OUT_ITEMS_CURSOR INTO OUT_ITEMS_CURSOR_RECORD;
    EXIT WHEN OUT_ITEMS_CURSOR%NOTFOUND OR OUT_ITEMS_CURSOR%NOTFOUND IS NULL;
    DELETE FROM BA_OUT_ITEMS
    WHERE BA_OUT_ITEMS.PORT_CD = OUT_ITEMS_CURSOR_RECORD.PORT_CD
    AND BA_OUT_ITEMS.OUT_REQ_NBR = OUT_ITEMS_CURSOR_RECORD.OUT_REQ_NBR
    AND BA_OUT_ITEMS.OUT_REQ_DT = OUT_ITEMS_CURSOR_RECORD.OUT_REQ_DT
    AND BA_OUT_ITEMS.OUT_ITEM_SEQ = OUT_ITEMS_CURSOR_RECORD.OUT_ITEM_SEQ;
   END LOOP;
  END IF;
  MESSAGE_LEVEL := :SYSTEM.MESSAGE_LEVEL;
  :SYSTEM.MESSAGE_LEVEL := 25;
  COMMIT;
  IF GET_BLOCK_PROPERTY('BA_STRG_REQ_ITEMS',STATUS) <> 'NEW' THEN
   :GLOBAL.STRG_REQ_NBR := :BA_STRG_REQ_ITEMS.STRG_REQ_NBR;
   :GLOBAL.STRG_REQ_DT := :BA_STRG_REQ_ITEMS.STRG_REQ_DT;
   :GLOBAL.STRD_ITEM_SEQ := :BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ;
   :GLOBAL.EXEC_QUERY_NOW := 1 ;
   GO_BLOCK('BA_OUT_ITEMS');
   CLEAR_BLOCK(NO_VALIDATE);
   GO_BLOCK('BA_STRG_REQ_ITEMS');
   EXECUTE_QUERY;
  END IF;
  :SYSTEM.MESSAGE_LEVEL := MESSAGE_LEVEL;
 END IF;
END;
```

### PU CALL_STRD_ITEM_SEQ_LOV_FUN (Procedure, 40 lines)

```plsql
PROCEDURE CALL_STRD_ITEM_SEQ_LOV_FUN IS
 PL_ID PARAMLIST;
 TEMP_VAR NUMBER := 0;
 MESSAGE_LEVEL NUMBER := :SYSTEM.MESSAGE_LEVEL;
 REQ_NBR NUMBER;
 REQ_DT DATE;
BEGIN
 IF :BA_STRG_REQ_ITEMS.STRG_REQ_NBR IS NULL OR :BA_STRG_REQ_ITEMS.STRG_REQ_DT IS NULL THEN
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
 PL_ID := GET_PARAMETER_LIST('LOV_BA_STRG_ITEMS');

IF  NOT ID_NULL(PL_ID) THEN
	DESTROY_PARAMETER_LIST(PL_ID);
END IF;

 IF ID_NULL(PL_ID) THEN
  PL_ID := CREATE_PARAMETER_LIST('LOV_BA_STRG_ITEMS');
  IF ID_NULL(PL_ID) THEN
   STR.DISPALERT('Error creating parameter list LOV_BA_STRG_ITEMS', 'SYSTEM_ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;

  ADD_PARAMETER(PL_ID,'WINDOW_TITLE ',TEXT_PARAMETER,'قائمة أصناف طلبات التخزين فى منطقة الايداع');
  ADD_PARAMETER(PL_ID,'WINDOW_WIDTH ',TEXT_PARAMETER,7.5);
  ADD_PARAMETER(PL_ID,'WINDOW_X_POS',TEXT_PARAMETER,0.4);
  ADD_PARAMETER(PL_ID,'WINDOW_Y_POS',TEXT_PARAMETER,1);
  ADD_PARAMETER(PL_ID,'ROW_COUNT',TEXT_PARAMETER,12);

  ADD_PARAMETER(PL_ID,'P_PORT_CD',TEXT_PARAMETER,:BA_OUT_REQS.PORT_CD);
  ADD_PARAMETER(PL_ID,'P_REQ_NBR',TEXT_PARAMETER,:BA_STRG_REQ_ITEMS.STRG_REQ_NBR);
  ADD_PARAMETER(PL_ID,'P_REQ_DT',TEXT_PARAMETER,:BA_STRG_REQ_ITEMS.STRG_REQ_DT);
:GLOBAL.BTN := 2 ;
  CALL_FORM('LOV_BA_STRG_ITEMS.FMX',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID);
  DESTROY_PARAMETER_LIST(PL_ID);
 ELSE
  STR.DISPALERT('Parameter list '||'LOV_BA_STRG_ITEMS'||' already EXISTS!','INFORMATION');
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
END;
```

### PU CALL_OUT_REQ_NBR_LOV (Procedure, 45 lines)

```plsql
PROCEDURE CALL_OUT_REQ_NBR_LOV IS
 PL_ID PARAMLIST;
 OUT_ITEM_EXISTS NUMBER := 0;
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

  ADD_PARAMETER(PL_ID,'P_PORT_CD',TEXT_PARAMETER,:BA_OUT_REQS.PORT_CD);
  ADD_PARAMETER(PL_ID,'P_REQ_NBR',TEXT_PARAMETER,:BA_OUT_REQS.OUT_REQ_NBR);

  CALL_FORM('LOV_BA_OUT_REQS.fmx',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID);
   IF :GLOBAL.OUT_REQ_NBR IS NOT NULL AND :GLOBAL.OUT_REQ_DT IS NOT NULL THEN
   :GLOBAL.PORT_CD := :BA_OUT_REQS.PORT_CD;
   :GLOBAL.EXECUTE_QUERY_NOW := 1;
   CLEAR_BLOCK(NO_VALIDATE);
   EXECUTE_QUERY;
   MAKE_ITEMS_REQUIRED(FALSE);
   SELECT COUNT(*) INTO OUT_ITEM_EXISTS FROM DUAL
   WHERE EXISTS (SELECT * FROM BA_OUT_ITEMS WHERE PORT_CD = :BA_OUT_REQS.PORT_CD
                 AND OUT_REQ_NBR = :BA_OUT_REQS.OUT_REQ_NBR
                 AND OUT_REQ_DT = :BA_OUT_REQS.OUT_REQ_DT);
   IF OUT_ITEM_EXISTS > 0 THEN
    :GLOBAL.EXECUTE_QUERY_NOW := 0;
    GO_BLOCK('BA_STRG_REQ_ITEMS');
    EXECUTE_QUERY;
    GO_BLOCK('BA_OUT_REQS');
   END IF;
   MAKE_ITEMS_REQUIRED(TRUE);
  END IF;
  DESTROY_PARAMETER_LIST(PL_ID);
 ELSE
  STR.DISPALERT('Parameter list '||'LOV_BA_OUT_REQS'||' already EXISTS!','INFORMATION');
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
END;
```

### PU CALL_STRG_REQ_NBR_LOV (Procedure, 77 lines)

```plsql
PROCEDURE CALL_STRG_REQ_NBR_LOV IS
 PL_ID PARAMLIST;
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
  ADD_PARAMETER(PL_ID,'ROW_COUNT',TEXT_PARAMETER,12);

  ADD_PARAMETER(PL_ID,'P_PORT_CD',TEXT_PARAMETER,:BA_OUT_REQS.PORT_CD);
  ADD_PARAMETER(pl_id, 'P_REQ_NBR', TEXT_PARAMETER,:BA_STRG_REQ_ITEMS.STRG_REQ_NBR);
  ADD_PARAMETER(PL_ID,'P_REQ_STA_CD',TEXT_PARAMETER,'4');

  CALL_FORM('LOV_BA_STRG_REQS.fmx',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID);

  IF :GLOBAL.PORT_CD IS NOT NULL AND :GLOBAL.STRG_REQ_NBR IS NOT NULL AND :GLOBAL.STRG_REQ_DT IS NOT NULL THEN
   :BA_STRG_REQ_ITEMS.STRG_REQ_NBR := :GLOBAL.STRG_REQ_NBR;
   :BA_STRG_REQ_ITEMS.STRG_REQ_DT := :GLOBAL.STRG_REQ_DT;
   IF :BA_STRG_REQ_ITEMS.STRG_REQ_DT > :BA_OUT_REQS.OUT_REQ_DT THEN
    --MESSAGE('تاريخ الطلب يجب أن يكون لاحقا لتاريخ التخزين');
    --MESSAGE('تاريخ الطلب يجب أن يكون لاحقا لتاريخ التخزين');
    STR.DISPARBMSG(18,380,'ERROR');
    :BA_STRG_REQ_ITEMS.STRG_REQ_NBR := NULL;
    :BA_STRG_REQ_ITEMS.STRG_REQ_DT := NULL;
    DESTROY_PARAMETER_LIST(PL_ID);
    RAISE FORM_TRIGGER_FAILURE;
   END IF;
   IF :GLOBAL.STRG_DIRECTION_CD = 4 AND :BA_OUT_REQS.OUT_DIRECTION_CD <> 4 THEN
    STR.DISPALERT('سبب الخروج يجب أن يكون مسافنة','ERROR');
    :BA_STRG_REQ_ITEMS.STRG_REQ_NBR := NULL;
    :BA_STRG_REQ_ITEMS.STRG_REQ_DT := NULL;
    DESTROY_PARAMETER_LIST(PL_ID);
    RAISE FORM_TRIGGER_FAILURE;
   END IF;
   IF :GLOBAL.GOODS_ORIGIN_CD = 1 AND :BA_OUT_REQS.OUT_DIRECTION_CD = 3 THEN
    STR.DISPALERT('سبب الخروج لا يجب أن يكون التصدير بينما جهة ورود البضاعة فى طلب التخزين من داخل المملكة','ERROR');
    :BA_STRG_REQ_ITEMS.STRG_REQ_NBR := NULL;
    :BA_STRG_REQ_ITEMS.STRG_REQ_DT := NULL;
    DESTROY_PARAMETER_LIST(PL_ID);
    RAISE FORM_TRIGGER_FAILURE;

   END IF;

   IF :GLOBAL.GOODS_ORIGIN_CD = 2 AND :BA_OUT_REQS.OUT_DIRECTION_CD = 1 THEN
    	STR.DISPALERT('سبب الخروج لا يجب أن يكون ترسيم الاستيراد بينما جهة ورود البضاعة فى طلب التخزين من داخل المملكة','ERROR');
    	:BA_STRG_REQ_ITEMS.STRG_REQ_NBR := NULL;
      :BA_STRG_REQ_ITEMS.STRG_REQ_DT := NULL;
      DESTROY_PARAMETER_LIST(PL_ID);
      RAISE FORM_TRIGGER_FAILURE;
    ELSIF :GLOBAL.GOODS_ORIGIN_CD = 2 AND :BA_OUT_REQS.OUT_DIRECTION_CD = 4 THEN
    	STR.DISPALERT('سبب الخروج لا يجب أن يكون المسافنة بينما جهة ورود البضاعة فى طلب التخزين من داخل المملكة','ERROR');
    	:BA_STRG_REQ_ITEMS.STRG_REQ_NBR := NULL;
    	:BA_STRG_REQ_ITEMS.STRG_REQ_DT := NULL;
      DESTROY_PARAMETER_LIST(PL_ID);
      RAISE FORM_TRIGGER_FAILURE;
    ELSIF :GLOBAL.GOODS_ORIGIN_CD = 2 AND :BA_OUT_REQS.OUT_DIRECTION_CD = 5 THEN
    	STR.DISPALERT('سبب الخروج لا يجب أن يكون دخول مؤقت بينما جهة ورود البضاعة فى طلب التخزين من داخل المملكة','ERROR');
 	    :BA_STRG_REQ_ITEMS.STRG_REQ_NBR := NULL;
      :BA_STRG_REQ_ITEMS.STRG_REQ_DT := NULL;
      DESTROY_PARAMETER_LIST(PL_ID);
      RAISE FORM_TRIGGER_FAILURE;
   END IF;

  END IF;
  DESTROY_PARAMETER_LIST(PL_ID);
 ELSE
  STR.DISPALERT('Parameter list '||'LOV_BA_STRG_REQS'||' already EXISTS!','INFORMATION');
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
END;
```

### PU CALL_STRD_ITEM_SEQ_LOV (Procedure, 109 lines)

```plsql
PROCEDURE CALL_STRD_ITEM_SEQ_LOV IS
 PL_ID PARAMLIST;
 TEMP_VAR NUMBER := 0;
 MESSAGE_LEVEL NUMBER := :SYSTEM.MESSAGE_LEVEL;
 REQ_NBR NUMBER;
 REQ_DT DATE;
BEGIN
 IF :BA_STRG_REQ_ITEMS.STRG_REQ_NBR IS NULL OR :BA_STRG_REQ_ITEMS.STRG_REQ_DT IS NULL THEN
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
 PL_ID := GET_PARAMETER_LIST('LOV_BA_STRG_ITEMS');

IF  NOT ID_NULL(PL_ID) THEN
	DESTROY_PARAMETER_LIST(PL_ID);
END IF;

 IF ID_NULL(PL_ID) THEN
  PL_ID := CREATE_PARAMETER_LIST('LOV_BA_STRG_ITEMS');
  IF ID_NULL(PL_ID) THEN
   STR.DISPALERT('Error creating parameter list LOV_BA_STRG_ITEMS', 'SYSTEM_ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  ADD_PARAMETER(PL_ID,'WINDOW_TITLE ',TEXT_PARAMETER,'قائمة أصناف طلبات التخزين فى منطقة الايداع');
  ADD_PARAMETER(PL_ID,'WINDOW_WIDTH ',TEXT_PARAMETER,7.5);
  ADD_PARAMETER(PL_ID,'WINDOW_X_POS',TEXT_PARAMETER,0.4);
  ADD_PARAMETER(PL_ID,'WINDOW_Y_POS',TEXT_PARAMETER,1);
  ADD_PARAMETER(PL_ID,'ROW_COUNT',TEXT_PARAMETER,12);

  ADD_PARAMETER(PL_ID,'P_PORT_CD',TEXT_PARAMETER,:BA_OUT_REQS.PORT_CD);
  ADD_PARAMETER(PL_ID,'P_REQ_NBR',TEXT_PARAMETER,:BA_STRG_REQ_ITEMS.STRG_REQ_NBR);
  ADD_PARAMETER(PL_ID,'P_REQ_DT',TEXT_PARAMETER,:BA_STRG_REQ_ITEMS.STRG_REQ_DT);
:GLOBAL.BTN := 1;
  CALL_FORM('LOV_BA_STRG_ITEMS.FMX',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID);

  IF :GLOBAL.STRD_ITEM_SEQ IS NOT NULL THEN
   SELECT NVL(REPKG_REQ_NBR,0) INTO TEMP_VAR  FROM BA_STRG_REQ_ITEMS
   WHERE PORT_CD = :BA_OUT_REQS.PORT_CD AND STRG_REQ_NBR = :BA_STRG_REQ_ITEMS.STRG_REQ_NBR AND
         STRG_REQ_DT = :BA_STRG_REQ_ITEMS.STRG_REQ_DT AND STRD_ITEM_SEQ = :GLOBAL.STRD_ITEM_SEQ;
   IF TEMP_VAR = 0 THEN
    SELECT PKGS_QTY_BALC INTO TEMP_VAR FROM BA_STRG_REQ_ITEMS
    WHERE PORT_CD = :BA_OUT_REQS.PORT_CD AND STRG_REQ_NBR = :BA_STRG_REQ_ITEMS.STRG_REQ_NBR AND
          STRG_REQ_DT = :BA_STRG_REQ_ITEMS.STRG_REQ_DT AND STRD_ITEM_SEQ = :GLOBAL.STRD_ITEM_SEQ;
    IF TEMP_VAR = 0 THEN
     SELECT COUNT(1) INTO TEMP_VAR FROM DUAL WHERE EXISTS
     (SELECT 1 FROM BA_OUT_ITEMS WHERE
     PORT_CD = :BA_OUT_ITEMS.PORT_CD AND OUT_REQ_NBR = :BA_OUT_ITEMS.OUT_REQ_NBR AND
     OUT_REQ_DT = :BA_OUT_ITEMS.OUT_REQ_DT AND STRG_REQ_NBR = :BA_STRG_REQ_ITEMS.STRG_REQ_NBR AND
     STRG_REQ_DT = :BA_STRG_REQ_ITEMS.STRG_REQ_DT AND STRD_ITEM_SEQ = :GLOBAL.STRD_ITEM_SEQ);
     IF TEMP_VAR = 0 THEN
      SELECT OUT_REQ_NBR,OUT_REQ_DT INTO REQ_NBR,REQ_DT FROM BA_OUT_ITEMS
      WHERE PORT_CD = :BA_OUT_REQS.PORT_CD AND
            STRG_REQ_NBR = :BA_STRG_REQ_ITEMS.STRG_REQ_NBR AND
            STRG_REQ_DT = :BA_STRG_REQ_ITEMS.STRG_REQ_DT AND
            STRD_ITEM_SEQ = :GLOBAL.STRD_ITEM_SEQ AND
            ROWNUM < 2;
      MESSAGE('هذا الصنف تم إخراجه في طلب إخراج آخر برقم ' || REQ_NBR || ' بتاريخ ' || TO_CHAR(REQ_DT,'MI-MM-RRRR'));
      MESSAGE('هذا الصنف تم إخراجه في طلب إخراج آخر برقم ' || REQ_NBR || ' بتاريخ ' || TO_CHAR(REQ_DT,'MI-MM-RRRR'));
      DESTROY_PARAMETER_LIST(PL_ID);
      RAISE FORM_TRIGGER_FAILURE;
     END IF;
    END IF;
   ELSE
    SELECT COUNT(1) INTO TEMP_VAR FROM DUAL WHERE EXISTS(
    SELECT 1 FROM BA_RPKG_RSLTD_ITEMS
    WHERE PORT_CD = :BA_OUT_REQS.PORT_CD AND STRG_REQ_NBR = :BA_STRG_REQ_ITEMS.STRG_REQ_NBR AND
          STRG_REQ_DT = :BA_STRG_REQ_ITEMS.STRG_REQ_DT AND STRD_ITEM_SEQ = :GLOBAL.STRD_ITEM_SEQ AND
          RSLTD_QTY_BALC > 0);
    IF TEMP_VAR = 0 THEN
     SELECT OUT_REQ_NBR,OUT_REQ_DT INTO REQ_NBR,REQ_DT FROM BA_OUT_ITEMS
     WHERE PORT_CD = :BA_OUT_REQS.PORT_CD AND
           STRG_REQ_NBR = :BA_STRG_REQ_ITEMS.STRG_REQ_NBR AND
           STRG_REQ_DT = :BA_STRG_REQ_ITEMS.STRG_REQ_DT AND
           STRD_ITEM_SEQ = :GLOBAL.STRD_ITEM_SEQ AND
           ROWNUM < 2;
     MESSAGE('هذا الصنف تم إخراجه في طلب إخراج آخر برقم ' || REQ_NBR || ' بتاريخ ' || TO_CHAR(REQ_DT,'MI-MM-RRRR'));
     MESSAGE('هذا الصنف تم إخراجه في طلب إخراج آخر برقم ' || REQ_NBR || ' بتاريخ ' || TO_CHAR(REQ_DT,'MI-MM-RRRR'));
     DESTROY_PARAMETER_LIST(PL_ID);
     RAISE FORM_TRIGGER_FAILURE;
    END IF;
   END IF;
   :GLOBAL.EXEC_QUERY_NOW := 1;
   :GLOBAL.STRG_REQ_NBR := :BA_STRG_REQ_ITEMS.STRG_REQ_NBR;
   :GLOBAL.STRG_REQ_DT := :BA_STRG_REQ_ITEMS.STRG_REQ_DT;
   CLEAR_BLOCK(NO_VALIDATE);
   EXECUTE_QUERY;
   IF :BA_OUT_REQS.OUT_REQ_NBR IS NOT NULL THEN
    :SYSTEM.MESSAGE_LEVEL := 25;
    GO_BLOCK('BA_OUT_ITEMS');
    EXECUTE_QUERY;
    :SYSTEM.MESSAGE_LEVEL := MESSAGE_LEVEL;
    GO_BLOCK('BA_STRG_REQ_ITEMS');
-- --> 11/11/2010 AHMED A-MONIM  ASSIGN QTY, WGT
	GO_ITEM('BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ');

 IF :OUT_DIRECTION_CD NOT IN (3) THEN
	GO_ITEM('BA_OUT_ITEMS.OUT_PKGS_QTY');
 ELSE
	GO_ITEM('BA_OUT_ITEMS.VSSL_ITEM_SEQ');
 END IF;

-- --< 11/11/2010 AHMED A-MONIM  ASSIGN QTY, WGT
   END IF;
  END IF;
  DESTROY_PARAMETER_LIST(PL_ID);
 ELSE
  STR.DISPALERT('Parameter list '||'LOV_BA_STRG_ITEMS'||' already EXISTS!','INFORMATION');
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
| ACTIVITY.ADD_ACTIVITY | 5 | BA_OUT_REQS.PRE-DELETE, BA_OUT_REQS.PRE-INSERT, BA_OUT_REQS.PRE-UPDATE, PU CONFIRM_EXPORT_DECLARATION, PU EXEC_FUNS |
| ADJ_PRN.ADJ_REPORT_PRINTER | 1 | PU EXECUTE_FUNCTION |
| BA_REPKG_REQS.PORT_CD | 1 | BA_OUT_ITEMS.WHEN-VALIDATE-RECORD |
| BA_REPKG_REQS.REPKG_REQ_DT | 1 | BA_OUT_ITEMS.WHEN-VALIDATE-RECORD |
| BA_REPKG_REQS.REPKG_REQ_NBR | 1 | BA_OUT_ITEMS.WHEN-VALIDATE-RECORD |
| BSRI.STRD_ITEM_SEQ | 2 | PU CHECK_MOVING_BL, PU UNCHECK_MOVING_BL |
| CG$CHK_PACKAGE_FAILURE | 1 | BA_OUT_REQS.KEY-DELREC |
| CG$DUMMY | 11 | PU CGFK$CHK_BA_OUT_ITEMS_OTI_OTRQ, PU CGFK$CHK_BA_OUT_ITEMS_OTI_RRI_, PU CGFK$CHK_BA_OUT_ITEMS_OTI_SRI_, PU CGFK$CHK_BA_STRG_REQ_ITEMS_2, PU CGFK$CHK_BA_STRG_REQ_ITEMS_5, PU CGFK$CHK_BA_STRG_REQ_ITEMS_SRI, PU CGRI$CHK_BA_OUT_ITEMS, PU CGRI$CHK_BA_OUT_REQS … (+3) |
| CG$SPSS4300_PROD_GLOBALS.BA_OUT_REQS_WHERE | 1 | BA_OUT_REQS.PRE-QUERY |
| CG$SPSS4300_PROD_GLOBALS.BA_RPKG_RSLTD_ITEMS_WHERE | 1 | BA_RPKG_RSLTD_ITEMS.PRE-QUERY |
| CG$SPSS4300_PROD_GLOBALS.BA_STRG_REQ_ITEMS_WHERE | 1 | BA_STRG_REQ_ITEMS.PRE-QUERY |
| CGBS$.CLEAR_MASTER_DETAIL | 1 | FORM.ON-CLEAR-DETAILS |
| CGBS$.COORD_RELATION | 2 | BA_OUT_REQS.ON-POPULATE-DETAILS, BA_RPKG_RSLTD_ITEMS.ON-POPULATE-DETAILS |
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
| CGHP$CALL_MS_HELP | 5 | BA_OUT_ITEMS.KEY-HELP, BA_OUT_REQS.KEY-HELP, BA_RPKG_RSLTD_ITEMS.KEY-HELP, BA_STRG_REQ_ITEMS.KEY-HELP, FORM.KEY-HELP |
| CGHP$PRE_FORM | 1 | FORM.PRE-FORM |
| CGTE$OTHER_EXCEPTIONS | 18 | BA_OUT_ITEMS.KEY-HELP, BA_OUT_REQS.KEY-DELREC, BA_OUT_REQS.KEY-HELP, BA_OUT_REQS.OUT_REQ_DT.WHEN-VALIDATE-ITEM, BA_OUT_REQS.PORT_CD.WHEN-VALIDATE-ITEM, BA_OUT_REQS.POST-QUERY, BA_RPKG_RSLTD_ITEMS.KEY-HELP, BA_RPKG_RSLTD_ITEMS.POST-QUERY … (+10) |
| CGTE$POP_ERROR_STACK | 4 | BA_OUT_ITEMS.ON-ERROR, BA_OUT_REQS.ON-ERROR, BA_RPKG_RSLTD_ITEMS.ON-ERROR, BA_STRG_REQ_ITEMS.ON-ERROR |
| CGTE$STRIP_CONSTRAINT | 5 | BA_OUT_ITEMS.ON-ERROR, BA_OUT_REQS.ON-ERROR, BA_RPKG_RSLTD_ITEMS.ON-ERROR, BA_STRG_REQ_ITEMS.ON-ERROR, PU CGTE$CHECK_CONSTRAINT_VIO |
| CGTE$STRIP_FIRST_ERROR | 1 | PU CGTE$CHECK_CONSTRAINT_VIO |
| CONSTS.GET_CONST_VAL | 3 | PU CHECK_EXPORT_CARGO, PU CHK_INV_ITEMS, PU CONFIRM_EXPORT_DECLARATION |
| DCLTN.CHK_INSTRUCTIONS | 1 | PU CHK_INSTRUCTIONS |
| DES$FORM_ERRORS.MSGGETTEXT | 21 | BA_OUT_ITEMS.KEY-HELP, BA_OUT_ITEMS.ON-ERROR, BA_OUT_REQS.KEY-HELP, BA_OUT_REQS.ON-ERROR, BA_OUT_REQS.OUT_REQ_DT.WHEN-VALIDATE-ITEM, BA_OUT_REQS.PORT_CD.WHEN-VALIDATE-ITEM, BA_OUT_REQS.PRE-QUERY, BA_RPKG_RSLTD_ITEMS.KEY-HELP … (+13) |
| DES$FORM_ERRORS.PUSH | 25 | BA_OUT_ITEMS.KEY-HELP, BA_OUT_ITEMS.ON-ERROR, BA_OUT_REQS.KEY-HELP, BA_OUT_REQS.ON-ERROR, BA_OUT_REQS.OUT_REQ_DT.WHEN-VALIDATE-ITEM, BA_OUT_REQS.PORT_CD.WHEN-VALIDATE-ITEM, BA_OUT_REQS.POST-QUERY, BA_OUT_REQS.PRE-QUERY … (+17) |
| DES$FORM_ERRORS.RAISE_FAILURE | 15 | BA_OUT_ITEMS.ON-ERROR, BA_OUT_REQS.ON-ERROR, BA_OUT_REQS.OUT_REQ_DT.WHEN-VALIDATE-ITEM, BA_OUT_REQS.PORT_CD.WHEN-VALIDATE-ITEM, BA_OUT_REQS.PRE-QUERY, BA_RPKG_RSLTD_ITEMS.ON-ERROR, BA_RPKG_RSLTD_ITEMS.PRE-QUERY, BA_STRG_REQ_ITEMS.L_BSC_CNTNR_MRK.WHEN-VALIDATE-ITEM … (+7) |
| GNRL.GET_CUSTOMS_SETTING | 1 | PU CHK_AGNT_INV |
| HIJDATE.CUR_HIJ_DATE | 8 | BA_OUT_REQS.OUT_REQ_DT.WHEN-NEW-ITEM-INSTANCE, BA_OUT_REQS.PRE-INSERT, FORM.WHEN-NEW-FORM-INSTANCE, PU CHK_INSTRUCTIONS, PU CONFIRM_EXPORT_DECLARATION, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED, TOOLBAR.RE_ENTER_QUERY.WHEN-BUTTON-PRESSED, TOOLBAR.SAVE.WHEN-BUTTON-PRESSED |
| HIJDATE.VALID_HIJ_DATE | 5 | BA_OUT_REQS.MFST_DT.WHEN-VALIDATE-ITEM, BA_OUT_REQS.OUT_REQ_DT.WHEN-VALIDATE-ITEM, BA_OUT_REQS.STRG_REQ_DT.WHEN-VALIDATE-ITEM, BA_STRG_REQ_ITEMS.STRG_REQ_DT.WHEN-VALIDATE-ITEM, TITLE.SYSTEM_DATE.WHEN-VALIDATE-ITEM |
| HIJDATE_DB.HIJ_DATE_DIFF_IN_DAYS | 1 | PU CHK_AGNT_INV |
| HIJDATE_DB.TO_GREG | 1 | PU CHK_AGNT_INV |
| INTRFACE.DISP_CALENDAR | 2 | BA_OUT_REQS.MFST_DT.KEY-LISTVAL, BA_OUT_REQS.OUT_REQ_DT.KEY-LISTVAL |
| INTRFACE.DISP_DATE_CON | 2 | BA_OUT_REQS.MFST_DT.KEY-F4, BA_OUT_REQS.OUT_REQ_DT.KEY-F4 |
| INTRFACE.MAKE_BLOCK_FULL_OPERATION | 2 | BA_OUT_ITEMS.WHEN-NEW-RECORD-INSTANCE, PU SET_OUT_ORDER_STATUS |
| INTRFACE.MAKE_BLOCK_QUERY_ONLY | 2 | BA_OUT_ITEMS.WHEN-NEW-RECORD-INSTANCE, PU SET_OUT_ORDER_STATUS |
| INTRFACE.MAKE_FIELD_ENTRABLE | 12 | BA_OUT_REQS.IMPR_NBR.KEY-LISTVAL, BA_OUT_REQS.IMPR_NBR.KEY-NEXT-ITEM, BA_OUT_REQS.IMPR_NBR_LOV_BUT.WHEN-BUTTON-PRESSED, BA_OUT_REQS.OUT_DIRECTION_CD.WHEN-VALIDATE-ITEM, BA_OUT_REQS.OUT_REQ_DT.WHEN-NEW-ITEM-INSTANCE, BA_OUT_REQS.POST-INSERT, BA_OUT_REQS.WHEN-NEW-RECORD-INSTANCE, BA_STRG_REQ_ITEMS.L_BSC_CNTNR_MRK.WHEN-NEW-ITEM-INSTANCE … (+4) |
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
| OUT_ITEMS_CURSOR_RECORD.OUT_ITEM_SEQ | 2 | BA_OUT_REQS.CANCEL_ALL_OUT_ITEMS.WHEN-BUTTON-PRESSED, PU DEL_ALL_ITEMS_PROC |
| REP.RUN_PRODUCT | 1 | PU EXECUTE_FUNCTION |
| REVENUE.BALC_ADD_REC | 1 | PU CONFIRM_EXPORT_DECLARATION |
| REVENUE.BALC_CHECK_AMOUNT | 1 | PU CONFIRM_EXPORT_DECLARATION |
| REVENUE.GET_FISCAL_YEAR_START | 1 | BA_OUT_REQS.PRE-INSERT |
| RSLTD_ITEMS_CURSOR_RECORD.RSLTD_ITEM_SEQ | 5 | BA_OUT_REQS.CANCEL_ALL_OUT_ITEMS.WHEN-BUTTON-PRESSED, BA_OUT_REQS.OUT_ALL_ITEMS.WHEN-BUTTON-PRESSED, PU DEL_ALL_ITEMS_PROC, PU OUT_ALL_ITEMS_PROC, PU OUT_SELECTED_ITEMS_PROC |
| STR.DISPALERT | 25 | BA_OUT_ITEMS.OUT_PKGS_QTY.WHEN-VALIDATE-ITEM, BA_OUT_ITEMS.OUT_PKGS_WGT.WHEN-VALIDATE-ITEM, BA_OUT_ITEMS.PRE-INSERT, BA_OUT_ITEMS.VSSL_ITEM_SEQ.WHEN-VALIDATE-ITEM, BA_OUT_REQS.BL_SEQ.KEY-LISTVAL, BA_OUT_REQS.BL_SEQ.WHEN-VALIDATE-ITEM, BA_OUT_REQS.IMPR_NBR.KEY-LISTVAL, BA_OUT_REQS.IMPR_NBR_LOV_BUT.WHEN-BUTTON-PRESSED … (+17) |
| STR.DISPARBMSG | 22 | BA_OUT_ITEMS.OUT_PKGS_QTY.WHEN-VALIDATE-ITEM, BA_OUT_ITEMS.OUT_PKGS_WGT.WHEN-VALIDATE-ITEM, BA_OUT_ITEMS.WHEN-VALIDATE-RECORD, BA_OUT_REQS.CANCEL_ALL_OUT_ITEMS.WHEN-BUTTON-PRESSED, BA_OUT_REQS.CORRECT.WHEN-BUTTON-PRESSED, BA_OUT_REQS.IMPR_NBR.KEY-NEXT-ITEM, BA_OUT_REQS.OUT_ALL_ITEMS.WHEN-BUTTON-PRESSED, BA_OUT_REQS.OUT_REQ_DT.WHEN-VALIDATE-ITEM … (+14) |
| STRG_ITEMS_CURSOR_RECORD.STRD_ITEM_SEQ | 5 | BA_OUT_REQS.CANCEL_ALL_OUT_ITEMS.WHEN-BUTTON-PRESSED, BA_OUT_REQS.OUT_ALL_ITEMS.WHEN-BUTTON-PRESSED, PU DEL_ALL_ITEMS_PROC, PU OUT_ALL_ITEMS_PROC, PU OUT_SELECTED_ITEMS_PROC |
| TMPLT.DISABLE_ALL_FUNS | 1 | PU ADJ_FUNS |
| TMPLT.ENABLE_FUN | 2 | BA_OUT_REQS.POST-INSERT, PU ADJ_FUNS |
| TMPLT.ENB_DIS_FUN_BUT | 2 | BA_OUT_REQS.POST-INSERT, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED |
| TMPLT.FUN_ITEMS | 1 | PU EXECUTE_FUNCTION |
| TMPLT.KEYB_UP_DOWN | 3 | FORM.KEY-F9, TOOLBAR.KEY-DOWN, TOOLBAR.KEY-UP |
| TMPLT.KEY_DELETE_RECORD | 1 | BA_OUT_ITEMS.KEY-DELREC |
| TMPLT.POPULATE_FUNCTIONS | 2 | FORM.KEY-F9, TOOLBAR.FUN_BUT.WHEN-MOUSE-UP |
| VB.BL_SEQ | 1 | BA_OUT_ITEMS.WHEN-NEW-RECORD-INSTANCE |
| VBI.ITEM_SEQ | 1 | BA_OUT_ITEMS.WHEN-NEW-RECORD-INSTANCE |


### 10.4 Called forms

| Caller | Built-in | Arguments (verbatim) | ADD_PARAMETER calls in the same unit (name, type, value) |
|---|---|---|---|
| BA_OUT_REQS.IMPR_NBR.KEY-LISTVAL | CALL_FORM | `'LOV_IMPR.FMX',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID` | WINDOW_TITLE TEXT_PARAMETER = 'قائمة رموز المستوردين '; WINDOW_WIDTH  TEXT_PARAMETER = 7.5; WINDOW_X_POS TEXT_PARAMETER = 0.4; WINDOW_Y_POS TEXT_PARAMETER = 1; ROW_COUNT TEXT_PARAMETER = 12; PORT_CD TEXT_PARAMETER = :BA_OUT_REQS.PORT_CD |
| BA_OUT_REQS.IMPR_NBR_LOV_BUT.WHEN-BUTTON-PRESSED | CALL_FORM | `'LOV_IMPR.FMX',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID` | WINDOW_TITLE TEXT_PARAMETER = 'قائمة رموز المستوردين '; WINDOW_WIDTH  TEXT_PARAMETER = 7.5; WINDOW_X_POS TEXT_PARAMETER = 0.4; WINDOW_Y_POS TEXT_PARAMETER = 1; ROW_COUNT TEXT_PARAMETER = 12; PORT_CD TEXT_PARAMETER = :BA_OUT_REQS.PORT_CD |
| BA_OUT_REQS.BL_SEQ.KEY-LISTVAL | CALL_FORM | `'LOV_VSSL_BLS.fmx ', no_hide, no_replace, no_query_only, pl_id` | WINDOW_TITLE  TEXT_PARAMETER = 'قائمة البوالــص'; WINDOW_WIDTH  TEXT_PARAMETER = 7.5; WINDOW_X_POS TEXT_PARAMETER = 0.4; WINDOW_Y_POS TEXT_PARAMETER = 1; ROW_COUNT TEXT_PARAMETER = 12; P_PORT_CD TEXT_PARAMETER = :BA_OUT_REQS.PORT_CD; P_MFST_TYPE TEXT_PARAMETER = :BA_OUT_REQS.MFST_TYPE; P_MFST_NBR TEXT_PARAMETER = :BA_OUT_REQS.MFST_NBR; P_MFST_DT TEXT_PARAMETER = :BA_OUT_REQS.MFST_DT |
| PU EXECUTE_FUNCTION | CALL_FORM | `V_CALLED_FORM, no_hide, no_replace, no_query_only, pl_id` | P_USER_ID TEXT_PARAMETER = :PARAMETER.P_USER_ID; P_USER_NAME TEXT_PARAMETER = :PARAMETER.P_USER_NAME; P_WS_ID TEXT_PARAMETER = :PARAMETER.P_WS_ID; P_CURR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_CURR_PORT_CD; P_PORT_TYPE TEXT_PARAMETER = :PARAMETER.P_PORT_TYPE; P_GROUP_CD TEXT_PARAMETER = :PARAMETER.P_GROUP_CD; P_USER_TYPE TEXT_PARAMETER = :PARAMETER.P_USER_TYPE; P_JOB_ID TEXT_PARAMETER = :PARAMETER.P_JOB_ID; P_CLASS_CD TEXT_PARAMETER = :PARAMETER.P_CLASS_CD; P_MODULE_ID TEXT_PARAMETER = TMPLT.FUN_ITEMS(ROW_COUNT).MID; P_MODULE_NAME TEXT_PARAMETER = V_MOD_NAME; P_BRKR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_BRKR_PORT_CD; P_SHPG_AGNT_NBR TEXT_PARAMETER = :PARAMETER.P_SHPG_AGNT_NBR; P_BRKR_NBR TEXT_PARAMETER = :PARAMETER.P_BRKR_NBR; P_LIC_TYPE TEXT_PARAMETER = :PARAMETER.P_LIC_TYPE; P_BANK_CD TEXT_PARAMETER = :PARAMETER.P_BANK_CD; P_BANK_BRNCH_CD TEXT_PARAMETER = :PARAMETER.P_BANK_BRNCH_CD; P_SYS_ID TEXT_PARAMETER = :GLOBAL.SYSTEM_OBJ; P_REP_NO TEXT_PARAMETER = V_SEQ_NO; P_REPORT_NO TEXT_PARAMETER = :GLOBAL.SYSTEM_OBJ \|\|'-'\|\|V_SEQ_NO; DESTYPE TEXT_PARAMETER = 'PRINTER'; PARAMFORM TEXT_PARAMETER = 'NO'; ORACLE_SHUTDOWN TEXT_PARAMETER = 'YES'; MAXIMIZE TEXT_PARAMETER = 'YES' |
| PU EXECUTE_FUNCTION | CALL_FORM | `V_CALLED_FORM, no_hide, no_replace, no_query_only, pl_id` | P_USER_ID TEXT_PARAMETER = :PARAMETER.P_USER_ID; P_USER_NAME TEXT_PARAMETER = :PARAMETER.P_USER_NAME; P_WS_ID TEXT_PARAMETER = :PARAMETER.P_WS_ID; P_CURR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_CURR_PORT_CD; P_PORT_TYPE TEXT_PARAMETER = :PARAMETER.P_PORT_TYPE; P_GROUP_CD TEXT_PARAMETER = :PARAMETER.P_GROUP_CD; P_USER_TYPE TEXT_PARAMETER = :PARAMETER.P_USER_TYPE; P_JOB_ID TEXT_PARAMETER = :PARAMETER.P_JOB_ID; P_CLASS_CD TEXT_PARAMETER = :PARAMETER.P_CLASS_CD; P_MODULE_ID TEXT_PARAMETER = TMPLT.FUN_ITEMS(ROW_COUNT).MID; P_MODULE_NAME TEXT_PARAMETER = V_MOD_NAME; P_BRKR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_BRKR_PORT_CD; P_SHPG_AGNT_NBR TEXT_PARAMETER = :PARAMETER.P_SHPG_AGNT_NBR; P_BRKR_NBR TEXT_PARAMETER = :PARAMETER.P_BRKR_NBR; P_LIC_TYPE TEXT_PARAMETER = :PARAMETER.P_LIC_TYPE; P_BANK_CD TEXT_PARAMETER = :PARAMETER.P_BANK_CD; P_BANK_BRNCH_CD TEXT_PARAMETER = :PARAMETER.P_BANK_BRNCH_CD; P_SYS_ID TEXT_PARAMETER = :GLOBAL.SYSTEM_OBJ; P_REP_NO TEXT_PARAMETER = V_SEQ_NO; P_REPORT_NO TEXT_PARAMETER = :GLOBAL.SYSTEM_OBJ \|\|'-'\|\|V_SEQ_NO; DESTYPE TEXT_PARAMETER = 'PRINTER'; PARAMFORM TEXT_PARAMETER = 'NO'; ORACLE_SHUTDOWN TEXT_PARAMETER = 'YES'; MAXIMIZE TEXT_PARAMETER = 'YES' |
| PU VSSL_BL_ITEMS_LOV | CALL_FORM | `'LOV_VSSL_BL_ITEMS.fmx ', no_hide, no_replace, no_query_only, pl_id` | WINDOW_TITLE  TEXT_PARAMETER = 'قائمة اصناف البوالص'; WINDOW_WIDTH  TEXT_PARAMETER = 7.5; ROW_COUNT TEXT_PARAMETER = 12; WINDOW_X_POS TEXT_PARAMETER = .5; WINDOW_Y_POS TEXT_PARAMETER = 1.0; P_BL_SEQ TEXT_PARAMETER = :BA_OUT_REQS.BL_SEQ; P_MFST_DT TEXT_PARAMETER = :BA_OUT_REQS.MFST_DT; P_MFST_NBR TEXT_PARAMETER = :BA_OUT_REQS.MFST_NBR; P_MFST_TYPE TEXT_PARAMETER = :BA_OUT_REQS.MFST_TYPE; P_PORT_CD TEXT_PARAMETER = :BA_OUT_REQS.PORT_CD |
| PU MNFST_LOV | CALL_FORM | `'LOV_VSSL_MFSTS.fmx ', no_hide, no_replace, no_query_only, pl_id` | WINDOW_TITLE  TEXT_PARAMETER = 'قائمة المنافيستات'; WINDOW_WIDTH  TEXT_PARAMETER = 7.5; ROW_COUNT TEXT_PARAMETER = 12; WINDOW_X_POS TEXT_PARAMETER = .5; WINDOW_Y_POS TEXT_PARAMETER = 1.0; P_MFST_NBR TEXT_PARAMETER = :BA_OUT_REQS.MFST_NBR; P_MFST_TYPE TEXT_PARAMETER = 2; P_PORT_CD TEXT_PARAMETER = :BA_OUT_REQS.PORT_CD |
| PU CALL_OUT_ITEMS_LOV | CALL_FORM | `'LOV_BA_OUT_ITEMS.FMX',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID` | WINDOW_TITLE TEXT_PARAMETER = 'قائمة أصناف طلب إخراج بضائع من منطقة الإيداع'; WINDOW_WIDTH TEXT_PARAMETER = 7.5; WINDOW_X_POS TEXT_PARAMETER = 0.4; WINDOW_Y_POS TEXT_PARAMETER = 1; ROW_COUNT TEXT_PARAMETER = 12; P_PORT_CD TEXT_PARAMETER = :BA_OUT_REQS.PORT_CD; P_REQ_NBR TEXT_PARAMETER = :BA_OUT_REQS.OUT_REQ_NBR; P_REQ_DT TEXT_PARAMETER = :BA_OUT_REQS.OUT_REQ_DT |
| PU CALL_STRD_ITEM_SEQ_LOV_FUN | CALL_FORM | `'LOV_BA_STRG_ITEMS.FMX',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID` | WINDOW_TITLE  TEXT_PARAMETER = 'قائمة أصناف طلبات التخزين فى منطقة الايداع'; WINDOW_WIDTH  TEXT_PARAMETER = 7.5; WINDOW_X_POS TEXT_PARAMETER = 0.4; WINDOW_Y_POS TEXT_PARAMETER = 1; ROW_COUNT TEXT_PARAMETER = 12; P_PORT_CD TEXT_PARAMETER = :BA_OUT_REQS.PORT_CD; P_REQ_NBR TEXT_PARAMETER = :BA_STRG_REQ_ITEMS.STRG_REQ_NBR; P_REQ_DT TEXT_PARAMETER = :BA_STRG_REQ_ITEMS.STRG_REQ_DT |
| PU CALL_OUT_REQ_NBR_LOV | CALL_FORM | `'LOV_BA_OUT_REQS.fmx',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID` | WINDOW_TITLE TEXT_PARAMETER = 'قائمة طلبات إخراج بضائع من منطقة الإيداع'; WINDOW_WIDTH TEXT_PARAMETER = 7.5; WINDOW_X_POS TEXT_PARAMETER = 0.4; WINDOW_Y_POS TEXT_PARAMETER = 1; ROW_COUNT TEXT_PARAMETER = 12; P_PORT_CD TEXT_PARAMETER = :BA_OUT_REQS.PORT_CD; P_REQ_NBR TEXT_PARAMETER = :BA_OUT_REQS.OUT_REQ_NBR |
| PU CALL_STRG_REQ_NBR_LOV | CALL_FORM | `'LOV_BA_STRG_REQS.fmx',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID` | WINDOW_TITLE TEXT_PARAMETER = 'قائمة طلبات التخزين فى منطقة الايداع'; WINDOW_WIDTH TEXT_PARAMETER = 7.5; WINDOW_X_POS TEXT_PARAMETER = 0.4; WINDOW_Y_POS TEXT_PARAMETER = 1; ROW_COUNT TEXT_PARAMETER = 12; P_PORT_CD TEXT_PARAMETER = :BA_OUT_REQS.PORT_CD; P_REQ_NBR TEXT_PARAMETER = :BA_STRG_REQ_ITEMS.STRG_REQ_NBR; P_REQ_STA_CD TEXT_PARAMETER = '4' |
| PU CALL_STRD_ITEM_SEQ_LOV | CALL_FORM | `'LOV_BA_STRG_ITEMS.FMX',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID` | WINDOW_TITLE  TEXT_PARAMETER = 'قائمة أصناف طلبات التخزين فى منطقة الايداع'; WINDOW_WIDTH  TEXT_PARAMETER = 7.5; WINDOW_X_POS TEXT_PARAMETER = 0.4; WINDOW_Y_POS TEXT_PARAMETER = 1; ROW_COUNT TEXT_PARAMETER = 12; P_PORT_CD TEXT_PARAMETER = :BA_OUT_REQS.PORT_CD; P_REQ_NBR TEXT_PARAMETER = :BA_STRG_REQ_ITEMS.STRG_REQ_NBR; P_REQ_DT TEXT_PARAMETER = :BA_STRG_REQ_ITEMS.STRG_REQ_DT |

### 10.5 Database tables / views referenced in SQL (29)

Extracted from active (non-comment) code. Record-group queries are listed in section 7.

| Object | DML used | Referenced in |
|---|---|---|
| ACCT_ITEM_DTLS | SELECT | PU CONFIRM_EXPORT_DECLARATION |
| BA_OUT_ITEMS | DELETE, INSERT, SELECT | BA_OUT_ITEMS.OUT_PKGS_QTY.WHEN-NEW-ITEM-INSTANCE, BA_OUT_ITEMS.PRE-INSERT, BA_OUT_REQS.CANCEL_ALL_OUT_ITEMS.WHEN-BUTTON-PRESSED, BA_OUT_REQS.OUT_ALL_ITEMS.WHEN-BUTTON-PRESSED, BA_OUT_REQS.OUT_DIRECTION_CD.WHEN-VALIDATE-ITEM, BA_OUT_REQS.PRESENT_TO_CUSTOMS.WHEN-BUTTON-PRESSED, BA_OUT_REQS.WHEN-NEW-RECORD-INSTANCE, BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ.WHEN-VALIDATE-ITEM … (+13) |
| BA_OUT_REQS | SELECT | BA_OUT_REQS.OUT_REQ_NBR.WHEN-VALIDATE-ITEM, BA_OUT_REQS.PRE-INSERT, PU CGFK$CHK_BA_OUT_ITEMS_OTI_OTRQ, PU CGUV$CHK_OTRQ_PK, PU CHK_AGNT_INV, PU DCLTN_IDEN |
| BA_REPKG_REQS | SELECT | BA_OUT_ITEMS.PRE-BLOCK, BA_OUT_ITEMS.WHEN-VALIDATE-RECORD, BA_OUT_REQS.OUT_ALL_ITEMS.WHEN-BUTTON-PRESSED, PU OUT_ALL_ITEMS_PROC, PU OUT_SELECTED_ITEMS_PROC |
| BA_RPKG_RSLTD_ITEMS | SELECT, UPDATE | BA_OUT_REQS.CANCEL_ALL_OUT_ITEMS.WHEN-BUTTON-PRESSED, BA_OUT_REQS.OUT_ALL_ITEMS.WHEN-BUTTON-PRESSED, BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ.WHEN-VALIDATE-ITEM, PU CALL_STRD_ITEM_SEQ_LOV, PU CGFK$CHK_BA_OUT_ITEMS_OTI_RRI_, PU DEL_ALL_ITEMS_PROC, PU OUT_ALL_ITEMS_PROC, PU OUT_SELECTED_ITEMS_PROC |
| BA_STRG_CNTNRS | SELECT | PU CGFK$CHK_BA_STRG_REQ_ITEMS_4, PU CGFK$LKP_BA_STRG_REQ_ITEMS_SRI, PU CGFK$QRY_BA_STRG_REQ_ITEMS_2 |
| BA_STRG_REQS | SELECT | BA_OUT_REQS.OUT_DIRECTION_CD.WHEN-VALIDATE-ITEM, BA_STRG_REQ_ITEMS.STRG_REQ_NBR.WHEN-VALIDATE-ITEM, PU ADJ_FUNS, PU CGFK$CHK_BA_OUT_REQS_OTRQ_BASR, PU CGFK$CHK_BA_STRG_REQ_ITEMS_5, PU CGFK$QRY_BA_OUT_REQS_OTRQ_BASR, PU DCLTN_IDEN |
| BA_STRG_REQ_ITEMS | SELECT, UPDATE | BA_OUT_ITEMS.OUT_PKGS_QTY.WHEN-NEW-ITEM-INSTANCE, BA_OUT_ITEMS.PRE-BLOCK, BA_OUT_ITEMS.WHEN-NEW-RECORD-INSTANCE, BA_OUT_ITEMS.WHEN-VALIDATE-RECORD, BA_OUT_REQS.CANCEL_ALL_OUT_ITEMS.WHEN-BUTTON-PRESSED, BA_OUT_REQS.OUT_ALL_ITEMS.WHEN-BUTTON-PRESSED, BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ.WHEN-VALIDATE-ITEM, PU CALL_STRD_ITEM_SEQ_LOV … (+7) |
| BILLS | SELECT, UPDATE | PU CHECK_EXPORT_CARGO, PU CONFIRM_EXPORT_DECLARATION |
| BL_ITEM_ENTRIES | SELECT | PU CGRI$CHK_BA_OUT_ITEMS |
| COLL_ORDERS | SELECT, UPDATE | PU CHK_AGNT_INV, PU CONFIRM_EXPORT_DECLARATION |
| COLL_ORDER_DTLS | SELECT | PU CHK_AGNT_INV, PU CONFIRM_EXPORT_DECLARATION |
| DCLTN_GATE_TRANS | INSERT, SELECT | PU CONFIRM_EXPORT_DECLARATION |
| DCLTN_INVOICES | SELECT | PU CHK_INV_ITEMS |
| DCLTN_ITEMS | SELECT | PU CHECK_EXPORT_CARGO, PU CHK_INV_ITEMS, PU DCLTN_IDEN |
| DECLARATIONS | SELECT, UPDATE | PU ADJ_FUNS, PU CHECK_EXPORT_CARGO, PU CHK_INSTRUCTIONS, PU CHK_INV_ITEMS, PU CONFIRM_EXPORT_DECLARATION |
| DUAL | SELECT | BA_OUT_REQS.OUT_DIRECTION_CD.WHEN-VALIDATE-ITEM, BA_OUT_REQS.WHEN-NEW-RECORD-INSTANCE, BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ.WHEN-VALIDATE-ITEM, PU ADJ_FUNS, PU CALL_OUT_ITEMS_LOV, PU CALL_OUT_REQ_NBR_LOV, PU CALL_STRD_ITEM_SEQ_LOV |
| IMPORTERS | SELECT | BA_OUT_REQS.IMPR_NBR.KEY-NEXT-ITEM, BA_OUT_REQS.PRE-INSERT |
| PKG_TYPES | SELECT | PU CGFK$CHK_BA_STRG_REQ_ITEMS_3, PU CGFK$QRY_BA_RPKG_RSLTD_ITEMS_R, PU CGFK$QRY_BA_STRG_REQ_ITEMS_SRI |
| SC_PORT_SETTING | SELECT | PU EXECUTE_FUNCTION |
| SC_SYSTEM_OBJECTS | SELECT | PU EXECUTE_FUNCTION |
| SD_PORTS | SELECT | BA_OUT_REQS.PORT_CD.WHEN-VALIDATE-ITEM, BA_OUT_REQS.WHEN-NEW-RECORD-INSTANCE, PU CGFK$CHK_BA_OUT_REQS_OTRQ_SDP_, PU CGFK$QRY_BA_OUT_REQS_OTRQ_SDP_ |
| SEA_DLVY_ITEMS | SELECT | BA_OUT_ITEMS.WHEN-NEW-RECORD-INSTANCE, BA_OUT_REQS.CANCEL_ALL_OUT_ITEMS.WHEN-BUTTON-PRESSED, BA_OUT_REQS.WHEN-NEW-RECORD-INSTANCE, PU ADJ_FUNS, PU CGRI$CHK_BA_OUT_ITEMS, PU DEL_ALL_ITEMS_PROC |
| SEA_GOODS_TYPES | SELECT | PU CGFK$CHK_BA_STRG_REQ_ITEMS_2 |
| TRANSHP_ITEMS | SELECT | BA_OUT_ITEMS.WHEN-NEW-RECORD-INSTANCE |
| TRNST_SHPMNTS | SELECT | BA_OUT_ITEMS.WHEN-NEW-RECORD-INSTANCE |
| VSSL_BLS | SELECT, UPDATE | BA_OUT_ITEMS.WHEN-NEW-RECORD-INSTANCE, BA_OUT_REQS.BL_SEQ.WHEN-VALIDATE-ITEM, PU CHECK_EXPORT_CARGO, PU CHK_INSTRUCTIONS, PU CHK_INV_ITEMS, PU CONFIRM_EXPORT_DECLARATION, PU EXEC_FUNS, PU UPDATE_STATS_4_EXP_CNTRS |
| VSSL_BL_ITEMS | SELECT, UPDATE | BA_OUT_ITEMS.OUT_PKGS_QTY.WHEN-VALIDATE-ITEM, BA_OUT_ITEMS.OUT_PKGS_WGT.WHEN-VALIDATE-ITEM, BA_OUT_ITEMS.WHEN-NEW-RECORD-INSTANCE, PU CGFK$CHK_BA_STRG_REQ_ITEMS_SRI, PU CHECK_MOVING_BL, PU UNCHECK_MOVING_BL, PU UPDATE_STATS_4_EXP_CNTRS |
| VSSL_CNTNRS | SELECT, UPDATE | PU UPDATE_STATS_4_EXP_CNTRS |


## 11. Alerts

| Alert | Style | Title | Message | Buttons | Where used (by literal name) | Source |
|---|---|---|---|---|---|---|
| CG$ASK_COMMIT | Caution | MISSING SOURCE | Do you wish to commit the changes you have made? | Yes/No/Cancel | not referenced by literal name | None:None |
| USR_CONFIRM_B | MISSING SOURCE | MISSING SOURCE | MISSING SOURCE | MISSING SOURCE | PU CONFIRM_EXPORT_DECLARATION | CIC_OLB.olb:USR_CONFIRM_B |
| USR_CONFIRM | MISSING SOURCE | MISSING SOURCE | MISSING SOURCE | MISSING SOURCE | BA_OUT_REQS.OUT_REQ_NBR.WHEN-VALIDATE-ITEM, BA_OUT_REQS.OUT_ALL_ITEMS.WHEN-BUTTON-PRESSED, BA_OUT_REQS.CANCEL_ALL_OUT_ITEMS.WHEN-BUTTON-PRESSED, BA_OUT_REQS.CORRECT.WHEN-BUTTON-PRESSED, PU EXEC_FUNS, PU CHECK_MOVING_BL, PU OUT_SELECTED_ITEMS_PROC, PU OUT_ALL_ITEMS_PROC, PU DEL_ALL_ITEMS_PROC | CIC_OLB.olb:USR_CONFIRM |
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
| P_JOB_ID | default (CHAR) / OLB | default/OLB | P_JOB_ID | PU ADJ_FUNS, PU EDI_MSG_LOV, PU EXECUTE_FUNCTION, PU PRINT_REPORT, PU SET_OUT_ORDER_STATUS, PU SHOW_BUTTONS |
| P_CURRENT_ITEM | default (CHAR) / OLB | default/OLB | P_CURRENT_ITEM | FORM.WHEN-TIMER-EXPIRED |
| P_GROUP_CD | default (CHAR) / OLB | default/OLB | P_GROUP_CD | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| P_USER_TYPE | default (CHAR) / OLB | default/OLB | P_USER_TYPE | PU EDI_MSG_LOV, PU EXECUTE_FUNCTION, PU FOR_EDI_MSG, PU PRINT_REPORT, PU SET_OUT_ORDER_STATUS, PU SHOW_BUTTONS |
| P_PORT_TYPE | default (CHAR) / OLB | default/OLB | P_PORT_TYPE | PU CHECK_EXPORT_CARGO, PU CHK_INSTRUCTIONS, PU CONFIRM_EXPORT_DECLARATION, PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| P_CURR_PORT_CD | default (CHAR) / OLB | default/OLB | P_CURR_PORT_CD | BA_OUT_REQS.PRE-INSERT, BA_OUT_REQS.WHEN-NEW-RECORD-INSTANCE, FORM.WHEN-NEW-FORM-INSTANCE, PU CHECK_EDI_MSG_LOV, PU CHECK_EDI_MSG_TIMER, PU CHECK_TIMEOUT, PU EXECUTE_FUNCTION, PU FOR_EDI_MSG, PU PRINT_REPORT |
| P_MODULE_ID | default (CHAR) / OLB | default/OLB | P_MODULE_ID | FORM.WHEN-NEW-FORM-INSTANCE |
| P_MODULE_NAME | default (CHAR) / OLB | default/OLB | P_MODULE_NAME | FORM.KEY-DUPREC, FORM.KEY-EDIT, FORM.KEY-F5, FORM.WHEN-NEW-FORM-INSTANCE, FORM.WHEN-WINDOW-ACTIVATED, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED, TOOLBAR.RE_ENTER_QUERY.WHEN-BUTTON-PRESSED, TOOLBAR.SAVE.WHEN-BUTTON-PRESSED |
| P_APPLICATION_NAME | default (CHAR) / OLB | default/OLB | P_APPLICATION_NAME | – |
| P_USER_ID | default (CHAR) / OLB | default/OLB | P_USER_ID | FORM.WHEN-NEW-FORM-INSTANCE, PU CONFIRM_EXPORT_DECLARATION, PU EDI_MSG_LOV, PU EXECUTE_FUNCTION, PU FOR_EDI_MSG, PU PRINT_REPORT |
| P_WS_ID | default (CHAR) / OLB | default/OLB | P_WS_ID | PU CONFIRM_EXPORT_DECLARATION, PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| P_USER_NAME | default (CHAR) / OLB | default/OLB | P_USER_NAME | FORM.KEY-DUPREC, FORM.KEY-EDIT, FORM.KEY-F5, FORM.WHEN-WINDOW-ACTIVATED, PU EDI_MSG_LOV, PU EXECUTE_FUNCTION, PU PRINT_REPORT, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED, TOOLBAR.RE_ENTER_QUERY.WHEN-BUTTON-PRESSED, TOOLBAR.SAVE.WHEN-BUTTON-PRESSED |
| CG$STARTUP_MODE | default (CHAR) / OLB | NORMAL | – | – |

### 12.1 :GLOBAL variables (38)

| Global | Read in | Written in |
|---|---|---|
| BL_SEQ | BA_OUT_REQS.BL_SEQ.KEY-LISTVAL | BA_OUT_REQS.BL_SEQ.KEY-LISTVAL |
| BTN | – | PU CALL_STRD_ITEM_SEQ_LOV, PU CALL_STRD_ITEM_SEQ_LOV_FUN |
| CG$HP_HFILE | BA_OUT_ITEMS.KEY-HELP, BA_OUT_REQS.KEY-HELP, BA_RPKG_RSLTD_ITEMS.KEY-HELP, BA_STRG_REQ_ITEMS.KEY-HELP, FORM.KEY-HELP | BA_OUT_ITEMS.KEY-HELP, BA_OUT_REQS.KEY-HELP, BA_RPKG_RSLTD_ITEMS.KEY-HELP, BA_STRG_REQ_ITEMS.KEY-HELP, FORM.KEY-HELP |
| CG$HP_HPATH | BA_OUT_ITEMS.KEY-HELP, BA_OUT_REQS.KEY-HELP, BA_RPKG_RSLTD_ITEMS.KEY-HELP, BA_STRG_REQ_ITEMS.KEY-HELP, FORM.KEY-HELP | FORM.PRE-FORM |
| CG$QUERY_MODE | BA_OUT_REQS.ON-POPULATE-DETAILS, BA_RPKG_RSLTD_ITEMS.ON-POPULATE-DETAILS, FORM.KEY-MENU, FORM.ON-POPULATE-DETAILS, FORM.WHEN-NEW-BLOCK-INSTANCE, PU CG$WHEN_NEW_FORM_INSTANCE | PU CG$WHEN_NEW_FORM_INSTANCE |
| CURRENT_DT | FORM.WHEN-NEW-FORM-INSTANCE | FORM.WHEN-NEW-FORM-INSTANCE |
| CURRENT_OUT_REC | BA_OUT_REQS.WHEN-NEW-RECORD-INSTANCE | BA_OUT_REQS.KEY-CLRBLK, BA_OUT_REQS.PRE-QUERY, BA_OUT_REQS.WHEN-NEW-RECORD-INSTANCE, FORM.POST-FORM (ERASE), FORM.WHEN-NEW-FORM-INSTANCE |
| CURRENT_VER | FORM.WHEN-NEW-FORM-INSTANCE | FORM.WHEN-NEW-FORM-INSTANCE |
| CURRENT_VERSION | – | FORM.WHEN-NEW-FORM-INSTANCE |
| EXECUTE_QUERY_NOW | BA_OUT_REQS.PRE-QUERY | BA_OUT_REQS.OUT_REQ_DT.WHEN-NEW-ITEM-INSTANCE, BA_OUT_REQS.PRE-QUERY, FORM.WHEN-NEW-FORM-INSTANCE, PU CALL_OUT_REQ_NBR_LOV |
| EXEC_QUERY_NOW | BA_STRG_REQ_ITEMS.PRE-QUERY | BA_STRG_REQ_ITEMS.PRE-QUERY, BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ.WHEN-VALIDATE-ITEM, FORM.POST-FORM (ERASE), FORM.WHEN-NEW-FORM-INSTANCE, PU CALL_STRD_ITEM_SEQ_LOV, PU DEL_ALL_ITEMS_PROC … (+2) |
| EXIT | TOOLBAR.EXIT.WHEN-BUTTON-PRESSED | – |
| FROM_EXEC_FUNS | BA_OUT_REQS.PRE-UPDATE | FORM.POST-FORM (ERASE), FORM.WHEN-NEW-FORM-INSTANCE, PU EXEC_FUNS |
| FROM_MASTER_BLOCK | – | FORM.POST-FORM (ERASE) |
| GOODS_ORIGIN_CD | PU CALL_STRG_REQ_NBR_LOV | – |
| IMPR_NAME | BA_OUT_REQS.IMPR_NBR.KEY-LISTVAL, BA_OUT_REQS.IMPR_NBR_LOV_BUT.WHEN-BUTTON-PRESSED | – |
| IMPR_NBR | BA_OUT_REQS.IMPR_NBR.KEY-LISTVAL, BA_OUT_REQS.IMPR_NBR_LOV_BUT.WHEN-BUTTON-PRESSED | – |
| ITEM_SEQ | PU VSSL_BL_ITEMS_LOV | – |
| MFST_DT | PU SHOW_VSSL_MNFST_LOV | PU SHOW_VSSL_MNFST_LOV |
| MFST_NBR | PU SHOW_VSSL_MNFST_LOV | PU SHOW_VSSL_MNFST_LOV |
| MFST_TYPE | – | PU SHOW_VSSL_MNFST_LOV |
| OUT_ITEMS_QUERY_ONLY | BA_OUT_ITEMS.WHEN-NEW-RECORD-INSTANCE | FORM.POST-FORM (ERASE), FORM.WHEN-NEW-FORM-INSTANCE, PU SET_OUT_ORDER_STATUS |
| OUT_REQ_COUNT | BA_OUT_REQS.OUT_REQ_DT.WHEN-NEW-ITEM-INSTANCE, BA_OUT_REQS.OUT_REQ_NBR.WHEN-VALIDATE-ITEM | BA_OUT_REQS.OUT_REQ_DT.WHEN-NEW-ITEM-INSTANCE, FORM.POST-FORM (ERASE), FORM.WHEN-NEW-FORM-INSTANCE |
| OUT_REQ_DT | BA_OUT_REQS.PRE-QUERY, PU CALL_OUT_REQ_NBR_LOV | BA_OUT_REQS.OUT_REQ_DT.WHEN-NEW-ITEM-INSTANCE, BA_OUT_REQS.PRE-QUERY (ERASE) |
| OUT_REQ_NBR | BA_OUT_REQS.PRE-QUERY, PU CALL_OUT_REQ_NBR_LOV | BA_OUT_REQS.OUT_REQ_DT.WHEN-NEW-ITEM-INSTANCE, BA_OUT_REQS.PRE-QUERY (ERASE) |
| PORT_CD | BA_OUT_REQS.PRE-QUERY, PU CALL_STRG_REQ_NBR_LOV | BA_OUT_REQS.OUT_REQ_DT.WHEN-NEW-ITEM-INSTANCE, BA_OUT_REQS.PRE-QUERY (ERASE), PU CALL_OUT_REQ_NBR_LOV, PU SHOW_VSSL_MNFST_LOV |
| QTY_ITEM | BA_OUT_ITEMS.KEY-CLRBLK, BA_OUT_ITEMS.OUT_PKGS_QTY.WHEN-VALIDATE-ITEM, BA_OUT_ITEMS.OUT_PKGS_WGT.WHEN-VALIDATE-ITEM, BA_OUT_ITEMS.WHEN-REMOVE-RECORD, BA_OUT_ITEMS.WHEN-VALIDATE-RECORD, PU ADJUST_ITEM_QTY_WGT | BA_OUT_ITEMS.PRE-BLOCK, FORM.POST-FORM (ERASE), FORM.WHEN-NEW-FORM-INSTANCE |
| QUERY_AGAIN | BA_OUT_ITEMS.PRE-BLOCK, BA_RPKG_RSLTD_ITEMS.WHEN-NEW-RECORD-INSTANCE, BA_STRG_REQ_ITEMS.WHEN-NEW-RECORD-INSTANCE | BA_RPKG_RSLTD_ITEMS.WHEN-NEW-RECORD-INSTANCE, BA_STRG_REQ_ITEMS.WHEN-NEW-RECORD-INSTANCE, FORM.POST-FORM (ERASE), FORM.WHEN-NEW-FORM-INSTANCE |
| REPKG_REC | BA_RPKG_RSLTD_ITEMS.WHEN-NEW-RECORD-INSTANCE | BA_RPKG_RSLTD_ITEMS.WHEN-NEW-RECORD-INSTANCE, FORM.POST-FORM (ERASE), FORM.WHEN-NEW-FORM-INSTANCE |
| STRD_ITEM_SEQ | BA_STRG_REQ_ITEMS.PRE-QUERY, PU CALL_STRD_ITEM_SEQ_LOV, PU OUT_SELECTED_ITEMS_PROC | BA_OUT_ITEMS.KEY-CLRBLK, BA_STRG_REQ_ITEMS.PRE-QUERY, BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ.WHEN-VALIDATE-ITEM, FORM.WHEN-NEW-FORM-INSTANCE, PU DEL_ALL_ITEMS_PROC, PU OUT_ALL_ITEMS_PROC … (+1) |
| STRG_DIRECTION_CD | PU CALL_STRG_REQ_NBR_LOV | – |
| STRG_REC | – | FORM.POST-FORM (ERASE), FORM.WHEN-NEW-FORM-INSTANCE |
| STRG_REQ | BA_STRG_REQ_ITEMS.WHEN-NEW-RECORD-INSTANCE | BA_STRG_REQ_ITEMS.WHEN-NEW-RECORD-INSTANCE, FORM.WHEN-NEW-FORM-INSTANCE |
| STRG_REQ_COUNT | – | FORM.POST-FORM (ERASE), FORM.WHEN-NEW-FORM-INSTANCE |
| STRG_REQ_DT | BA_STRG_REQ_ITEMS.PRE-QUERY, PU CALL_STRG_REQ_NBR_LOV | BA_OUT_ITEMS.KEY-CLRBLK, BA_STRG_REQ_ITEMS.PRE-QUERY, BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ.WHEN-VALIDATE-ITEM, FORM.WHEN-NEW-FORM-INSTANCE, PU CALL_STRD_ITEM_SEQ_LOV, PU DEL_ALL_ITEMS_PROC … (+2) |
| STRG_REQ_NBR | BA_STRG_REQ_ITEMS.PRE-QUERY, PU CALL_STRG_REQ_NBR_LOV | BA_OUT_ITEMS.KEY-CLRBLK, BA_STRG_REQ_ITEMS.PRE-QUERY, BA_STRG_REQ_ITEMS.STRD_ITEM_SEQ.WHEN-VALIDATE-ITEM, FORM.WHEN-NEW-FORM-INSTANCE, PU CALL_STRD_ITEM_SEQ_LOV, PU DEL_ALL_ITEMS_PROC … (+2) |
| SYSTEM_OBJ | PU EXECUTE_FUNCTION | PU EXECUTE_FUNCTION (DEFAULT_VALUE) |
| WGT_ITEM | BA_OUT_ITEMS.OUT_PKGS_QTY.WHEN-VALIDATE-ITEM, BA_OUT_ITEMS.OUT_PKGS_WGT.WHEN-VALIDATE-ITEM, BA_OUT_ITEMS.WHEN-REMOVE-RECORD, BA_OUT_ITEMS.WHEN-VALIDATE-RECORD, PU ADJUST_ITEM_QTY_WGT | BA_OUT_ITEMS.PRE-BLOCK, FORM.POST-FORM (ERASE), FORM.WHEN-NEW-FORM-INSTANCE |

### 12.2 :SYSTEM variables (16)

| Variable | Used in |
|---|---|
| BLOCK_STATUS | FORM.KEY-CLRREC |
| COORDINATION_OPERATION | FORM.ON-CLEAR-DETAILS |
| CURRENT_BLOCK | BA_OUT_ITEMS.WHEN-NEW-RECORD-INSTANCE |
| CURRENT_FORM | TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED |
| CURSOR_BLOCK | BA_OUT_ITEMS.OUT_ITEM_RMRKS.KEY-LISTVAL, BA_OUT_ITEMS.OUT_ITEM_SEQ.KEY-LISTVAL, BA_OUT_ITEMS.OUT_PKGS_QTY.KEY-LISTVAL, BA_OUT_ITEMS.OUT_PKGS_WGT.KEY-LISTVAL, BA_OUT_ITEMS.PORT_CD.KEY-LISTVAL, BA_OUT_ITEMS.RSLTD_ITEM_SEQ.KEY-LISTVAL … (+52) |
| CURSOR_ITEM | BA_OUT_ITEMS.OUT_ITEM_RMRKS.KEY-LISTVAL, BA_OUT_ITEMS.OUT_ITEM_SEQ.KEY-LISTVAL, BA_OUT_ITEMS.OUT_PKGS_QTY.KEY-LISTVAL, BA_OUT_ITEMS.OUT_PKGS_WGT.KEY-LISTVAL, BA_OUT_ITEMS.PORT_CD.KEY-LISTVAL, BA_OUT_ITEMS.RSLTD_ITEM_SEQ.KEY-LISTVAL … (+56) |
| CURSOR_RECORD | BA_OUT_ITEMS.OUT_ITEM_RMRKS.KEY-LISTVAL, BA_OUT_ITEMS.OUT_ITEM_SEQ.KEY-LISTVAL, BA_OUT_ITEMS.OUT_PKGS_QTY.KEY-LISTVAL, BA_OUT_ITEMS.OUT_PKGS_WGT.KEY-LISTVAL, BA_OUT_ITEMS.PORT_CD.KEY-LISTVAL, BA_OUT_ITEMS.RSLTD_ITEM_SEQ.KEY-LISTVAL … (+51) |
| CURSOR_VALUE | BA_OUT_REQS.MFST_DT.WHEN-VALIDATE-ITEM, BA_OUT_REQS.OUT_REQ_DT.WHEN-VALIDATE-ITEM, BA_OUT_REQS.STRG_REQ_DT.WHEN-VALIDATE-ITEM, BA_STRG_REQ_ITEMS.STRG_REQ_DT.WHEN-VALIDATE-ITEM, TITLE.SYSTEM_DATE.WHEN-VALIDATE-ITEM |
| FORM_STATUS | FORM.KEY-CLRFRM, TOOLBAR.SAVE.WHEN-BUTTON-PRESSED |
| MASTER_BLOCK | FORM.ON-CLEAR-DETAILS |
| MESSAGE_LEVEL | BA_OUT_REQS.CANCEL_ALL_OUT_ITEMS.WHEN-BUTTON-PRESSED, BA_OUT_REQS.ON-POPULATE-DETAILS, BA_OUT_REQS.OUT_ALL_ITEMS.WHEN-BUTTON-PRESSED, BA_OUT_REQS.WHEN-NEW-RECORD-INSTANCE, BA_RPKG_RSLTD_ITEMS.ON-POPULATE-DETAILS, BA_STRG_REQ_ITEMS.L_BSC_CNTNR_MRK.WHEN-NEW-ITEM-INSTANCE … (+6) |
| MODE | BA_OUT_ITEMS.OUT_ITEM_RMRKS.KEY-LISTVAL, BA_OUT_ITEMS.OUT_ITEM_SEQ.KEY-LISTVAL, BA_OUT_ITEMS.OUT_PKGS_QTY.KEY-LISTVAL, BA_OUT_ITEMS.OUT_PKGS_WGT.KEY-LISTVAL, BA_OUT_ITEMS.PORT_CD.KEY-LISTVAL, BA_OUT_ITEMS.RSLTD_ITEM_SEQ.KEY-LISTVAL … (+51) |
| RECORD_STATUS | BA_OUT_ITEMS.WHEN-NEW-RECORD-INSTANCE, BA_OUT_REQS.WHEN-NEW-RECORD-INSTANCE, BA_STRG_REQ_ITEMS.KEY-CLRBLK, BA_STRG_REQ_ITEMS.L_BSC_CNTNR_MRK.WHEN-VALIDATE-ITEM, BA_STRG_REQ_ITEMS.WHEN-NEW-RECORD-INSTANCE, PU SHOW_BUTTONS |
| TRIGGER_BLOCK | FORM.KEY-CLRREC, FORM.KEY-CQUERY, FORM.ON-CLEAR-DETAILS |
| TRIGGER_ITEM | BA_OUT_REQS.MFST_DT.WHEN-VALIDATE-ITEM, BA_OUT_REQS.OUT_REQ_DT.WHEN-VALIDATE-ITEM, BA_OUT_REQS.STRG_REQ_DT.WHEN-VALIDATE-ITEM, BA_STRG_REQ_ITEMS.STRG_REQ_DT.WHEN-VALIDATE-ITEM, TITLE.SYSTEM_DATE.WHEN-VALIDATE-ITEM |
| TRIGGER_RECORD | BA_OUT_REQS.POST-QUERY, BA_RPKG_RSLTD_ITEMS.POST-QUERY, BA_STRG_REQ_ITEMS.POST-QUERY |


## 13. Menu & Security


## 14. Risk Assessment


## 15. Open Questions / Missing Sources

