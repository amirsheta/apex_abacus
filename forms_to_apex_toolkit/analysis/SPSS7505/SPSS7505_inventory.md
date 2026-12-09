
## 1. Summary


## 2. Module header

| Property | Value |
|---|---|
| Form name | SPSS7505 |
| Title | SPSS7505_PROD |
| First navigation block | VC |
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
  SPSS7505

MODIFIED
  APPDEV248       16/06/26  11:21 created by Form Generator for
                                  Form Builder Version 6.0.3.11.0

Repository APPLICATION SYSTEM
  SEA&DRY_SHPMT Version 1

PURPOSE
  To support Functions: SPSS8720

MODULE DESCRIPTION
.
استعراض وصف بضائع داخل الحاوية

MODULE NOTES
Developed by Application Design Transformer from Function SPSS8720
Candidate Module because it is an elementary Function
Identified as a screen because response required is immediate
.
.



TABLE USAGES
  BASE   VSSL_CNTNRS                   SEL
  BASE   VSSL_BL_ITEMS                 SEL
  BASE   SEA_DLVY_ITEMS                SEL
  BASE   VSSL_BL_ITEMS                 SEL
  BASE   DCLTN_ITEMS                   SEL
  BASE   XRAY_CNTNR_INSPCTS            SEL

WARNINGS - 16/06/26  11:21
  01001: No PL/SQL block text for button item  VC.SHOW_VSL_MNFST;
         Button has no functionality.
  01280: display length = 8, item length = 5;
  01001: No PL/SQL block text for button item  VC.SHOW_CNTNR_LOV;
         Button has no functionality.
  01242: VSSL_CNTNRS.CNTNR_MRK enabled and navigable to allow
         scrolling on queried values
  01001: No PL/SQL block text for button item  VC.SHOW_XRAY_CNTNR;
         Button has no functionality.
  01242: CNTNR_TYPES.CNTNR_TYPE enabled and navigable to allow
         scrolling on queried values
  01242: VSSL_CNTNRS. enabled and navigable to allow scrolling on
         queried values
  01362: Popup list has too many values; 7 valid values (maximum is
         5)
  01242: VSSL_BL_ITEMS.BL_SEQ enabled and navigable to allow
         scrolling on queried values
  01242: VSSL_BLS.BL_NBR enabled and navigable to allow scrolling
         on queried values
  01242: COUNTRIES.CRTY_ARBC_NAME enabled and navigable to allow
         scrolling on queried values
  01242: FORIEGN_PORTS.PORT_ENG_NAME enabled and navigable to allow
         scrolling on queried values
  01280: display length = 8, item length = 5;
  01242: VSSL_BL_ITEMS.ITEM_GDS_DESC enabled and navigable to allow
         scrolling on queried values
  01242: SEA_DLVY_ITEMS.DO_NBR enabled and navigable to allow
         scrolling on queried values
  01242: SEA_DLVY_ORDERS.DCLTN_ISN enabled and navigable to allow
         scrolling on queried values
  01242: IMPORTERS.ARBC_IMPR_NAME enabled and navigable to allow
         scrolling on queried values
  01242: DECLARATIONS.DCLTN_NBR enabled and navigable to allow
         scrolling on queried values
  01242: DCLTN_STATUS.DCLTN_STA_DESC enabled and navigable to allow
         scrolling on queried values
  01242: DECLARATIONS.DCLTN_NBR enabled and navigable to allow
         scrolling on queried values
  01242: DCLTN_STATUS.DCLTN_STA_DESC enabled and navigable to allow
         scrolling on queried values
  01242: VSSL_BL_ITEMS.BL_SEQ enabled and navigable to allow
         scrolling on queried values
  01242: VSSL_BLS.BL_NBR enabled and navigable to allow scrolling
         on queried values
  01242: VSSL_BL_ITEMS.ITEM_SEQ enabled and navigable to allow
         scrolling on queried values
  01242: VSSL_BL_ITEMS.ITEM_GDS_DESC enabled and navigable to allow
         scrolling on queried values
  01242: FORIEGN_PORTS.PORT_ARBC_NAME enabled and navigable to
         allow scrolling on queried values
  01242: COUNTRIES.CRTY_ARBC_NAME enabled and navigable to allow
         scrolling on queried values
  01242: DCLTN_ITEMS.ITEM_DESC enabled and navigable to allow
         scrolling on queried values
  01242: COUNTRIES.CRTY_ARBC_NAME enabled and navigable to allow
         scrolling on queried values
  01242: DCLTN_ITEMS.INV_QTY enabled and navigable to allow
         scrolling on queried values
  01242: MEASURE_UNITS.MSR_ARBC_NAME enabled and navigable to allow
         scrolling on queried values
  01362: Popup list has too many values; 19 valid values (maximum
         is 5)
  01242: DCLTN_ITEMS.CIF_COST enabled and navigable to allow
         scrolling on queried values
  01242: DCLTN_ITEMS.FINAL_TARIFF_CD enabled and navigable to allow
         scrolling on queried values
  01362: Popup list has too many values; 7 valid values (maximum is
         5)
  01196: Column Usage XRAY_CNTNR_INSPCTS.MFST_DT has display length
         10 but format of length 23
  01242: XRAY_CNTNR_INSPCTS.XRAY_SCAN_ID enabled and navigable to
         allow scrolling on queried values
  01242: XRAY_CNTNR_INSPCTS.XRAY_IMAGE_FILE_NAME enabled and
         navigable to allow scrolling on queried values
  01001: No PL/SQL block text for button item
         XRAY_IMG_BLK.SHOW_PIC; Button has no functionality.
  01427: FK VBI_VC_FK considered mandatory in order to link blocks
         based on tables VSSL_BL_ITEMS and VSSL_CNTNRS
  01427: FK SDI_VBI_FK considered mandatory in order to link blocks
         based on tables SEA_DLVY_ITEMS and VSSL_BL_ITEMS
  01139: No validation generated on partially specified foreign key
         SEA_DLVY_ITEMS.SDI_OTI_FK
  01427: FK VBI_VC_FK considered mandatory in order to link blocks
         based on tables VSSL_BL_ITEMS and VSSL_CNTNRS
  01494: 'Display in LOV' property for column ignored
  01494: 'Display in LOV' property for column ignored
  01494: 'Display in LOV' property for column ignored
  01494: 'Display in LOV' property for column ignored
  01494: 'Display in LOV' property for column ignored
  01139: No validation generated on partially specified foreign key
         DCLTN_ITEMS.DCLTN_IT_RETITM_FK
  01139: No validation generated on partially specified foreign key
         DCLTN_ITEMS.DCLTN_IT_RACT_FK
  01139: No validation generated on partially specified foreign key
         DCLTN_ITEMS.DCLTN_IT_LSITMS_FK
  01139: No validation generated on partially specified foreign key
         DCLTN_ITEMS.DCLTN_IT_LFTITM_FK
  01139: No validation generated on partially specified foreign key
         DCLTN_ITEMS.DCLTN_IT_LACIT_FK
  01139: No validation generated on partially specified foreign key
         DCLTN_ITEMS.DCLTN_IT_GCC_EXM_FK
  01139: No validation generated on partially specified foreign key
         DCLTN_ITEMS.DCLTN_IT_FINAL_TRF_EXP_FK
  01139: No validation generated on partially specified foreign key
         DCLTN_ITEMS.DCLTN_IT_FINAL_TRFD_FK
  01139: No validation generated on partially specified foreign key
         DCLTN_ITEMS.DCLTN_IT_EXMTN_DTL_FK
  01139: No validation generated on partially specified foreign key
         DCLTN_ITEMS.DCLTN_IT_DCLTN_INV_FK
  01139: No validation generated on partially specified foreign key
         DCLTN_ITEMS.DCLTN_IT_APPRV_USR_FK
  01139: No validation generated on partially specified foreign key
         XRAY_CNTNR_INSPCTS.CINSPS_XCS_FK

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
| VC | VSSL_CNTNRS | same as query source (default) | base-table | default/OLB | 4 | WHERE   ( (NVL(:PARAMETER.P_MOSAFANEH,0) = 1 AND VSSL_CNTNRS.STRG_LOC_CD = 3) OR NVL(:PARAMETER.P_MOSAFANEH,0) = 0 ) | ORDER BY MFST_DT DESC | false | false | false | default/OLB | CG$PAGE_1 | cic_olb.olb:CGSO$BLOCK |
| VBI | VSSL_BL_ITEMS | same as query source (default) | base-table | default/OLB | 4 | – | – | false | false | false | default/OLB | CG$M_TAB_1 | cic_olb.olb:CGSO$BLOCK |
| SEA_DLVY_ITEMS | SEA_DLVY_ITEMS | same as query source (default) | base-table | default/OLB | 4 | – | ORDER BY PRCSD_ITEM_SEQ | false | false | false | default/OLB | CG$M_TAB_1 | cic_olb.olb:CGSO$BLOCK |
| E_VSSL_BL_ITEMS | VSSL_BL_ITEMS | same as query source (default) | base-table | 2 | 5 | – | – | false | false | false | default/OLB | CG$M_TAB_1 | cic_olb.olb:CGSO$BLOCK_MR |
| DCLTN_ITEMS | DCLTN_ITEMS | same as query source (default) | base-table | default/OLB | 4 | – | – | false | false | false | default/OLB | CG$PAGE_1 | cic_olb.olb:CGSO$BLOCK |
| XRAY_IMG_BLK | XRAY_CNTNR_INSPCTS | same as query source (default) | base-table | default/OLB | 4 | – | – | false | false | false | default/OLB | CG$PAGE_1 | cic_olb.olb:CGSO$BLOCK |
| CG$CTRL | – | – | control (non-DB) | default/OLB | default/OLB | – | – | default/OLB | default/OLB | default/OLB | default/OLB | – | cic_olb.olb:CGSO$BLOCK_CT |

Block `VC` comment (decoded):

```text
*******************************************************************

BLOCK NAME
  VC

TABLE COMMENT


TABLE USAGE COMMENT
  Autogenerated by App Des Transformer.

TABLE USAGES
  BASE   VSSL_CNTNRS                   SEL
  ...    MFST_NBR                      SEL         NUL
  ...    MFST_DT                       SEL
  ...    CNTNR_SEQ                     SEL
  ...    CNTNR_MRK                     SEL
  ...    PORT_CD                       SEL
  ...    MFST_TYPE                     SEL
  ...    CNTNR_TYPE_CD                 SEL

TUI DESCRIPTION


*******************************************************************
```

Block `VBI` comment (decoded):

```text
CG$LAYOUT_NEW_TAB_PAGE
*******************************************************************

BLOCK NAME
  VBI

TABLE COMMENT


TABLE USAGE COMMENT
  Autogenerated by App Des Transformer.

TABLE USAGES
  BASE   VSSL_BL_ITEMS                 SEL
  ...    BL_SEQ                        SEL
  ...    ITEM_SEQ                      SEL
  ...    ITEM_GDS_DESC                 SEL
  ...    PORT_CD                       SEL
  ...    MFST_TYPE
  ...    MFST_NBR                      SEL
  ...    MFST_DT                       SEL
  ...    CNTNR_SEQ                     SEL         NUL

JOIN CONDITION
  VBI.PORT_CD2 = VC.PORT_CD3
  VBI.MFST_TYPE2 = VC.MFST_TYPE3
  VBI.MFST_NBR2 = VC.MFST_NBR3
  VBI.MFST_DT2 = VC.MFST_DT3
  VBI.CNTNR_SEQ = VC.CNTNR_SEQ2

TUI DESCRIPTION


*******************************************************************
```

Block `SEA_DLVY_ITEMS` comment (decoded):

```text
CG$LAYOUT_SAME_TAB_PAGE
*******************************************************************

BLOCK NAME
  SEA_DLVY_ITEMS

TABLE COMMENT


TABLE USAGE COMMENT
  Autogenerated by App Des Transformer.

TABLE USAGES
  BASE   SEA_DLVY_ITEMS                SEL
  ...    DO_NBR                        SEL
  ...    DO_ISS_DT                     SEL
  ...    ITEM_SEQ                      SEL         NUL
  ...    MFST_NBR                      SEL         NUL
  ...    PORT_CD                       SEL
  ...    PRCSD_ITEM_SEQ                SEL
  ...    SHPG_AGNT_NBR                 SEL
  ...    MFST_TYPE                                 NUL
  ...    MFST_PORT_CD                  SEL         NUL
  ...    MFST_DT                       SEL         NUL
  ...    BL_SEQ                        SEL         NUL
  ...    DLVRD_QTY                     SEL
  ...    DLVRD_WT                      SEL

JOIN CONDITION
  SEA_DLVY_ITEMS.ITEM_SEQ = VBI.ITEM_SEQ2
  SEA_DLVY_ITEMS.MFST_NBR = VBI.MFST_NBR2
  SEA_DLVY_ITEMS.MFST_TYPE = VBI.MFST_TYPE2
  SEA_DLVY_ITEMS.MFST_PORT_CD = VBI.PORT_CD2
  SEA_DLVY_ITEMS.MFST_DT = VBI.MFST_DT2
  SEA_DLVY_ITEMS.BL_SEQ = VBI.BL_SEQ2

TUI DESCRIPTION


*******************************************************************
```

Block `E_VSSL_BL_ITEMS` comment (decoded):

```text
CG$LAYOUT_NEW_TAB_PAGE
*******************************************************************

BLOCK NAME
  E_VSSL_BL_ITEMS

TABLE COMMENT


TABLE USAGES
  BASE   VSSL_BL_ITEMS                 SEL
  ...    PORT_CD                       SEL
  ...    MFST_TYPE
  ...    MFST_NBR                      SEL
  ...    MFST_DT                       SEL
  ...    BL_SEQ                        SEL
  ...    ITEM_SEQ                      SEL
  ...    ITEM_GDS_DESC                 SEL
  ...    CNTNR_SEQ

JOIN CONDITION
  E_VSSL_BL_ITEMS.PORT_CD = VC.PORT_CD3
  E_VSSL_BL_ITEMS.MFST_TYPE = VC.MFST_TYPE3
  E_VSSL_BL_ITEMS.MFST_NBR = VC.MFST_NBR3
  E_VSSL_BL_ITEMS.MFST_DT = VC.MFST_DT3
  E_VSSL_BL_ITEMS.CNTNR_SEQ = VC.CNTNR_SEQ2

TUI DESCRIPTION


*******************************************************************
```

Block `DCLTN_ITEMS` comment (decoded):

```text
*******************************************************************

BLOCK NAME
  DCLTN_ITEMS

TABLE COMMENT


TABLE USAGES
  BASE   DCLTN_ITEMS                   SEL
  ...    PORT_CD                       SEL
  ...    ITEM_ISN                      SEL
  ...    DCLTN_ISN                     SEL
  ...    ITEM_SEQ                      SEL
  ...    ITEM_DESC                     SEL
  ...    INV_MSR_UNIT                  SEL
  ...    INV_QTY                       SEL
  ...    DUTY_TYPE                     SEL
  ...    CIF_COST                      SEL         NUL
  ...    FINAL_TARIFF_CD               SEL
  ...    CTRY_CD                       SEL

TUI DESCRIPTION


*******************************************************************
```

Block `XRAY_IMG_BLK` comment (decoded):

```text
*******************************************************************

BLOCK NAME
  XRAY_IMG_BLK

TABLE COMMENT


TABLE USAGES
  BASE   XRAY_CNTNR_INSPCTS            SEL
  ...    PORT_CD                       SEL
  ...    MFST_TYPE                     SEL
  ...    MFST_NBR                      SEL
  ...    MFST_DT                       SEL
  ...    CNTNR_SEQ                     SEL
  ...    ENTRY_DATE_TIME               SEL
  ...    XRAY_SCAN_ID                  SEL
  ...    XRAY_IMAGE_FILE_NAME          SEL
  ...    XRAY_IMAGE                    SEL
  ...    XRAY_IMAGE_PATH               SEL         NUL

JOIN CONDITION
  XRAY_IMG_BLK.PORT_CD = VC.PORT_CD3
  XRAY_IMG_BLK.MFST_TYPE = VC.MFST_TYPE3
  XRAY_IMG_BLK.MFST_NBR = VC.MFST_NBR3
  XRAY_IMG_BLK.MFST_DT = VC.MFST_DT3
  XRAY_IMG_BLK.CNTNR_SEQ = VC.CNTNR_SEQ2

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

### 4.5 Block `VC` (12 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | MFST_NBR3 | – | CGSO$CHAR_ARB | Number | 7 | MFST_NBR | – | – | CGFK$VC_MFST_NBR3 | – | – | CG$PAGE_1 | – | false/false/· | المانفيست | – | رقم المانفيست - list of values available |
| 2 | SHOW_VSL_MNFST | – | CGSO$LOV_BUT | – | 2 | – | false | false | – | – | – | CG$PAGE_1 | – | – | – | – | – |
| 3 | MFST_DT3 | – | CGSO$HDATE_ARB | – | – | MFST_DT | – | false | – | – | – | CG$PAGE_1 | – | false/false/· | تاريخ المانفيست | – | تاريخ المانفيست |
| 4 | CNTNR_SEQ2 | – | CGSO$CHAR_ARB | Number | 5 | CNTNR_SEQ | – | false | – | – | – | CG$PAGE_1 | – | false/false/· | م.الحاوية | – | مسلسل الحاوية |
| 5 | SHOW_CNTNR_LOV | – | CGSO$LOV_BUT | – | 2 | – | false | false | – | – | – | CG$PAGE_1 | – | – | – | – | – |
| 6 | CNTNR_MRK | – | CGSO$CHAR_EN_CAP | – | 25 | CNTNR_MRK | – | false | – | – | – | CG$PAGE_1 | – | false/false/· | رقم الحاوية | – | العلامة المميزة |
| 7 | SHOW_XRAY_CNTNR | – | CGSO$LOV_BUT | – | 2 | – | false | false | – | – | – | CG$PAGE_1 | – | – | – | – | – |
| 8 | L_CNTT_CNTNR_TYPE | – | CGSO$CHAR_ARB_DO | – | 40 | – | false | false | CGFK$VC_L_CNTT_CNTNR_TYPE | – | – | CG$PAGE_1 | – | ·/·/true | نوع الحاوية | – | نوع الحاوية - list of values available |
| 9 | CNTNR_STATUS | – | CGSO$CHAR_ARB_DO | – | – | – | false | false | – | – | – | CG$PAGE_1 | – | – | نتيجة الفحص | – | Enter value for نتيجة الفحص |
| 10 | PORT_CD3 | – | CGSO$NUMBER_MD | – | 4 | PORT_CD | – | false | – | – | – | – | false | false/false/false | رمز الجمرك التسجيل | – | رمز الجمرك التسجيل |
| 11 | MFST_TYPE3 | – | CGSO$POP_MD | Number | 2 | MFST_TYPE | – | false | – | 1 | – | – | false | false/false/false | نوع المانفيست | – | 1=1; 2=2; 3=3; 4=4; 5=5; 6=6; 7=7 |
| 12 | CNTNR_TYPE_CD | – | CGSO$NUMBER_MD | – | 3 | CNTNR_TYPE_CD | – | false | – | – | – | – | false | false/false/false | رمز نوع الحاوية | – | رمز نوع الحاوية |

### 4.6 Block `VBI` (14 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | BL_SEQ2 | – | CGSO$NUMBER_ARB_WT_DO | – | 10 | BL_SEQ | – | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | ·/·/true | م. البوليصة | – | مسلسل البوليصة |
| 2 | L_VB_BL_NBR | – | CGSO$CHAR_ARB | – | 25 | – | false | false | CGFK$VBI_L_VB_BL_NBR | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | false/false/· | رقم البوليصة | – | الرقم الأصلي للبوليصة - list of values available |
| 3 | L_CTRY_CRTY_ARBC_NAME | – | CGSO$CHAR_ARB | – | 50 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | false/false/false | بلد الشحن | – | اسم الدولة عربي |
| 4 | L_FP_PORT_ENG_NAME | – | CGSO$CHAR_EN | – | 40 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | false/false/false | ميناء الشحن | – | اسم الميناء انجليزي |
| 5 | ITEM_SEQ2 | – | CGSO$NUMBER_ARB_WT_DO | – | 5 | ITEM_SEQ | – | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | ·/·/true | م صنـــــــف | – | المسلسل بالبوليصة |
| 6 | ITEM_GDS_DESC | – | CGSO$CHAR_ARB_DO | – | 200 | ITEM_GDS_DESC | – | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | ·/·/true | وصف البضاعة حسب الشحن | – | وصف الصنف |
| 7 | PORT_CD2 | – | CGSO$NUMBER_MD | – | 4 | PORT_CD | – | false | – | – | – | – | false | false/false/false | رمز الجمرك | VC.PORT_CD3 | رمز الجمرك |
| 8 | MFST_TYPE2 | – | CGSO$NUMBER_MD | – | 2 | MFST_TYPE | – | false | CGDV$VBI_MFST_TYPE2 | – | – | – | false | false/false/false | نوع المانفيست | VC.MFST_TYPE3 | - list of values available |
| 9 | MFST_NBR2 | – | CGSO$NUMBER_MD | – | 7 | MFST_NBR | – | false | – | – | – | – | false | false/false/false | رقم المانفيست | VC.MFST_NBR3 | رقم المانفيست |
| 10 | MFST_DT2 | – | CGSO$DATE_MD | – | – | MFST_DT | – | false | – | – | – | – | false | false/false/false | تاريخ المانفيست | VC.MFST_DT3 | تاريخ المانفيست |
| 11 | CNTNR_SEQ | – | CGSO$NUMBER | – | 5 | CNTNR_SEQ | – | – | – | – | – | – | false | false/false/false | مسلسل الحاوية | VC.CNTNR_SEQ2 | مسلسل الحاوية |
| 12 | L_VB_CTRY_CD | – | CGSO$NUMBER_MD | – | 4 | – | false | false | – | – | – | – | false | false/false/false | رمز الدولة | – | رمز الدولة |
| 13 | L_VB_FRGN_PORT_TYPE_CD | – | CGSO$CHAR_MD | – | 1 | – | false | false | – | – | – | – | false | false/false/false | نوع المنفذ | – | رمز نوع الميناء |
| 14 | L_VB_FRGN_PORT_CD | – | CGSO$CHAR_MD | – | 3 | – | false | false | – | – | – | – | false | false/false/false | رمز المنفذ | – | رمز  الميناء |

### 4.7 Block `SEA_DLVY_ITEMS` (21 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | DO_NBR2 | – | CGSO$CHAR_ARB | Number | 11 | DO_NBR | – | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | false/false/· | اذن التسليم | – | رقم اذن التسليم |
| 2 | DO_ISS_DT2 | – | CGSO$HDATE_ARB | – | – | DO_ISS_DT | – | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | false/false/· | تاريخه | – | تاريخ اصدار الأذن |
| 3 | SDO_DCLTN_ISN | – | CGSO$CHAR_ARB | Number | 11 | – | false | false | CGFK$SEA_DLVY_ITEMS_SDO_DCLTN_ | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | false/false/false | مبدئي البيان | – | الرقم المبدئي للبيان - list of values available |
| 4 | L_IMP_ARBC_IMPR_NAME | – | CGSO$CHAR_ARB | – | – | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | false/false/false | المستورد | – | الاسم العربي للمستورد |
| 5 | DCLTN_NBR | – | CGSO$CHAR_ARB | Number | 11 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | false/false/false | رقم البيــان | – | رقم بيان الاستيراد |
| 6 | DCLTN_DT | – | CGSO$HDATE_ARB | – | – | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | false/false/false | تاريخه | – | تاريخ بيان الاستيراد - هجري |
| 7 | L_DCLTN_ST_DCLTN_STA_DESC | – | CGSO$CHAR_ARB_DO | – | 100 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_1 | – | ·/·/false | حــالة البيان | – | مسمي حالة بيان الإستيراد |
| 8 | DCLTN_TYPE_CD | – | CGSO$NUMBER_MD | – | 3 | – | false | false | – | – | – | – | false | false/false/false | نوع البيان | – | رمز نوع البيان |
| 9 | ITEM_SEQ | – | CGSO$NUMBER | – | 5 | ITEM_SEQ | – | – | – | – | – | – | false | false/false/false | المسلسل بالبوليصة | VBI.ITEM_SEQ2 | المسلسل بالبوليصة |
| 10 | MFST_NBR | – | CGSO$NUMBER | – | 7 | MFST_NBR | – | – | – | – | – | – | false | false/false/false | رقم المانفيست | VBI.MFST_NBR2 | رقم المانفيست |
| 11 | PORT_CD | – | CGSO$NUMBER_MD | – | 4 | PORT_CD | – | false | – | – | – | – | false | false/false/false | رمز الجمرك التسجيل | – | رمز الجمرك التسجيل |
| 12 | DCLTN_STA_CD | – | CGSO$NUMBER_MD | – | 3 | – | false | false | – | – | – | – | false | false/false/false | حالة البيان | – | رمز حالة بيان الإستيراد |
| 13 | DCLTN_IMPR_NBR | – | CGSO$NUMBER_MD | – | 11 | – | false | false | – | – | – | – | false | false/false/false | مسلسل المستورد | – | – |
| 14 | PRCSD_ITEM_SEQ | – | CGSO$NUMBER_MD | – | 11 | PRCSD_ITEM_SEQ | – | false | – | – | – | – | false | false/false/false | مسلسل الصنف على اذن التسليم | – | مسلسل الصنف على اذن التسليم |
| 15 | SHPG_AGNT_NBR | – | CGSO$NUMBER_MD | – | 5 | SHPG_AGNT_NBR | – | false | – | – | – | – | false | false/false/false | رقم وكيل الشحن | – | رقم وكيل الشحن |
| 16 | MFST_TYPE | – | CGSO$NUMBER | – | 2 | MFST_TYPE | – | – | CGDV$SEA_DLVY_ITEMS_MFST_TYPE | – | – | – | false | false/false/false | نوع المانفيست | VBI.MFST_TYPE2 | - list of values available |
| 17 | MFST_PORT_CD | – | CGSO$NUMBER | – | 4 | MFST_PORT_CD | – | – | – | – | – | – | false | false/false/false | جمرك اصدار المانفيست | VBI.PORT_CD2 | جمرك اصدار المانفيست |
| 18 | MFST_DT | – | CGSO$DATE | – | – | MFST_DT | – | – | – | – | – | – | false | false/false/false | تاريخ المانفيست | VBI.MFST_DT2 | تاريخ المانفيست |
| 19 | BL_SEQ | – | CGSO$NUMBER | – | 10 | BL_SEQ | – | – | – | – | – | – | false | false/false/false | مسلسل البوليصة | VBI.BL_SEQ2 | مسلسل البوليصة |
| 20 | DLVRD_QTY | – | CGSO$NUMBER_MD | – | 18 | DLVRD_QTY | – | false | – | – | – | – | false | false/false/false | الكمية المسلمة | – | الكمية المسلمة |
| 21 | DLVRD_WT | – | CGSO$NUMBER_MD | – | 18 | DLVRD_WT | – | false | – | – | – | – | false | false/false/false | الوزن المسلم | – | الوزن المسلم |

### 4.8 Block `E_VSSL_BL_ITEMS` (20 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | L_DCLTN_DCLTN_NBR | – | CGSO$NUMBER_MR_MD | – | 11 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | false/false/false | البيان | – | رقم بيان الاستيراد |
| 2 | L_DCLTN_DCLTN_DT | – | CGSO$DATE_MR_MD | – | – | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | false/false/false | تاريخه | – | تاريخ بيان الاستيراد - هجري |
| 3 | L_DCLTN_ST_DCLTN_STA_DESC | – | CGSO$CHAR_MR_DO | – | 100 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | ·/·/false | الحالة | – | مسمي حالة بيان الإستيراد |
| 4 | L_DCLTN_DCLTN_STA_CD | – | CGSO$NUMBER_MR_MD | – | 3 | – | false | false | – | – | – | – | false | false/false/false | حالة البيان | – | رمز حالة بيان الإستيراد |
| 5 | PORT_CD | – | CGSO$NUMBER_MR_MD | – | 4 | PORT_CD | – | false | – | – | – | – | false | false/false/false | رمز الجمرك | VC.PORT_CD3 | رمز الجمرك |
| 6 | MFST_TYPE | – | CGSO$NUMBER_MR_MD | – | 2 | MFST_TYPE | – | false | CGDV$E_VSSL_BL_ITEMS_MFST_TYPE | – | – | – | false | false/false/false | نوع المانفيست | VC.MFST_TYPE3 | - list of values available |
| 7 | MFST_TYPE2 | – | CGSO$LOV_BUT_MR | – | – | – | – | – | – | – | – | – | – | – | – | – | – |
| 8 | MFST_NBR | – | CGSO$NUMBER_MR_MD | – | 7 | MFST_NBR | – | false | – | – | – | – | false | false/false/false | رقم المانفيست | VC.MFST_NBR3 | رقم المانفيست |
| 9 | MFST_DT | – | CGSO$DATE_MR_MD | – | – | MFST_DT | – | false | – | – | – | – | false | false/false/false | تاريخ المانفيست | VC.MFST_DT3 | تاريخ المانفيست |
| 10 | BL_SEQ | – | CGSO$NUMBER_MR_MD | – | 10 | BL_SEQ | – | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | false/false/· | م.بوليصة | – | مسلسل البوليصة |
| 11 | BL_NBR | – | CGSO$CHAR_MR_DO | – | 25 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | – | رقم بوليصة | – | الرقم الأصلي للبوليصة |
| 12 | CTRY_CD | – | CGSO$NUMBER_MR_MD | – | 4 | – | false | false | – | – | – | – | false | false/false/false | رمز الدولة | – | رمز الدولة |
| 13 | ITEM_SEQ | – | CGSO$NUMBER_MR_MD | – | 5 | ITEM_SEQ | – | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | false/false/· | م.صنف | – | المسلسل بالبوليصة |
| 14 | FRGN_PORT_CD | – | CGSO$CHAR_MR_MD | – | 3 | – | false | false | – | – | – | – | false | false/false/false | رمز المنفذ | – | رمز  الميناء |
| 15 | ITEM_GDS_DESC | – | CGSO$CHAR_MR_DO | – | 200 | ITEM_GDS_DESC | – | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | – | وصف الصنف | – | وصف الصنف |
| 16 | FRGN_PORT_TYPE_CD | – | CGSO$CHAR_MR_MD | – | 1 | – | false | false | – | – | – | – | false | false/false/false | نوع المنفذ | – | رمز نوع الميناء |
| 17 | DCLTN_ISN | – | CGSO$NUMBER_MR_MD | – | 11 | – | false | false | – | – | – | – | false | false/false/false | الرقم المبدئي للبيان | – | الرقم المبدئي للبيان |
| 18 | L_FP_PORT_ARBC_NAME | – | CGSO$CHAR_MR_DO | – | 40 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | ·/·/false | جمرك التفريغ | – | اسم الميناء عربي |
| 19 | L_CTRY_CRTY_ARBC_NAME | – | CGSO$CHAR_MR_DO | – | 50 | – | false | false | – | – | – | CG$M_TAB_1/CG$M_TAB_1_PAGE_2 | – | ·/·/false | بلد التفريغ | – | اسم الدولة عربي |
| 20 | CNTNR_SEQ | – | CGSO$NUMBER_MR_MD | – | 5 | CNTNR_SEQ | – | false | – | – | – | – | false | false/false/false | مسلسل الحاوية | VC.CNTNR_SEQ2 | – |

### 4.9 Block `DCLTN_ITEMS` (13 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | PORT_CD | – | CGSO$NUMBER_MD | – | 4 | PORT_CD | – | false | – | – | – | – | false | false/false/false | رمز الجمرك | – | رمز الجمرك |
| 2 | ITEM_ISN | – | CGSO$NUMBER_MD | – | 11 | ITEM_ISN | – | false | – | – | – | – | false | false/false/false | تسلسل داخلي للأصناف | – | مسلسل داخلي لأصناف البيان |
| 3 | DCLTN_ISN | – | CGSO$NUMBER_MD | – | 11 | DCLTN_ISN | – | false | – | – | – | – | false | false/false/false | الرقم المبدئي للبيان | – | الرقم المبدئي للبيان |
| 4 | ITEM_SEQ | – | CGSO$NUMBER_ARB_WT_DO | – | 6 | ITEM_SEQ | – | false | – | – | – | CG$PAGE_1 | – | ·/·/true | م.صنـف | – | مسلسل الصنف داخل البيان |
| 5 | ITEM_DESC | – | CGSO$CHAR_ARB | – | 400 | ITEM_DESC | – | false | – | – | – | CG$PAGE_1 | – | false/false/· | وصـف البضاعـة في البيان | – | وصف البضاعة في الصنف |
| 6 | L_CTRY_CRTY_ARBC_NAME | – | CGSO$CHAR_ARB_DO | – | 50 | – | false | false | CGFK$DCLTN_ITEMS_L_CTRY_CRTY_A | – | – | CG$PAGE_1 | – | ·/·/true | بــــلد المنشأ | – | اسم الدولة عربي - list of values available |
| 7 | INV_MSR_UNIT | – | CGSO$NUMBER_MD | – | 4 | INV_MSR_UNIT | – | false | – | – | – | – | false | false/false/false | وحدة الفاتورة | – | وحدة الفاتورة |
| 8 | INV_QTY | – | CGSO$NUMBER_ARB_WT_DO | – | 15 | INV_QTY | – | false | – | – | – | CG$PAGE_1 | – | ·/·/true | الكميـــة | – | كمية  البضاعة بالصنف حسب وحدة الفاتورة |
| 9 | L_MU_MSR_ARBC_NAME | – | CGSO$CHAR_ARB_DO | – | 20 | – | false | false | CGFK$DCLTN_ITEMS_L_MU_MSR_ARBC | – | – | CG$PAGE_1 | – | ·/·/true | وحدة | – | مسمى وحدة القياس عربي - list of values available |
| 10 | DUTY_TYPE | – | CGSO$POP_DO | Number | 3 | DUTY_TYPE | – | false | – | 1 | – | CG$PAGE_1 | – | – | نوع الرسـوم | – | 1=رسوم قطعية; 2=رسوم مؤمنة (نظام قديم); 3=رسوم معفاة كليا; 4=رسوم مؤمنة ومعفية (نظام قديم); 5=رسوم مؤمنة ومعفية وصرفت (نظام قديم); 6=رسوم مؤمنة سندي; 7=صنف متلف; 8=صنف معاد تصديره; 9=رسوم معفاه بموجب بند التعرفة; 10=رسوم مؤمنة (قرار إعفاء); 11=رسوم مؤمنة (دروباك); 12=رسوم مؤمنة (إدخال مؤقت); 13=رسوم مؤمنة (خلاف التاجروالجمرك); 14=رسوم مؤمنة (نقص مستندات); 15=رسوم مؤمنة ومعفية (قرار إعفاء); 20=رسوم مؤمنة ومعفية وصرفت (قرار إعفاء); 25=رسوم معفاة جزئيا; 26=صنف محجوز; 27=مرسم بجمرك آخر |
| 11 | CIF_COST | – | CGSO$NUMBER_DO | – | 16 | CIF_COST | – | – | – | – | – | CG$PAGE_1 | – | – | القيمة سيف | – | القيمة سيف للصنف |
| 12 | FINAL_TARIFF_CD | – | CGSO$CHAR_EN_DO_MLINE | – | 16 | FINAL_TARIFF_CD | – | false | – | – | – | CG$PAGE_1 | – | ·/·/true | بند التعرفة | – | بند التعرفة النهائي |
| 13 | CTRY_CD | – | CGSO$NUMBER_MD | – | 4 | CTRY_CD | – | false | – | – | – | – | false | false/false/false | بلد المنشأ | – | بلد المنشأ |

### 4.10 Block `XRAY_IMG_BLK` (11 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | PORT_CD | – | CGSO$NUMBER_MD | – | 4 | PORT_CD | – | false | – | – | – | – | false | false/false/false | رمز الجمرك التسجيل | VC.PORT_CD3 | رمز الجمرك التسجيل |
| 2 | MFST_TYPE | – | CGSO$POP_MD | Number | 2 | MFST_TYPE | – | false | – | – | – | – | false | false/false/false | نوع المانفيست | VC.MFST_TYPE3 | 1=1; 2=2; 3=3; 4=4; 5=5; 6=6; 7=7 |
| 3 | MFST_NBR | – | CGSO$NUMBER_MD | – | 7 | MFST_NBR | – | false | – | – | – | – | false | false/false/false | رقم المانفيست | VC.MFST_NBR3 | رقم المانفيست |
| 4 | MFST_DT | – | CGSO$DATETIME_MD | – | 23 | MFST_DT | – | false | – | – | – | – | false | false/false/false | تاريخ المانفيست | VC.MFST_DT3 | تاريخ المانفيست |
| 5 | CNTNR_SEQ | – | CGSO$NUMBER_MD | – | 5 | CNTNR_SEQ | – | false | – | – | – | – | false | false/false/false | مسلسل الحاوية | VC.CNTNR_SEQ2 | مسلسل الحاوية |
| 6 | ENTRY_DATE_TIME | – | CGSO$DATE_MD | – | – | ENTRY_DATE_TIME | – | false | – | $$DATE$$ | – | – | false | false/false/false | Entry Date Time | – | وقت الإدخال الى النظام |
| 7 | XRAY_SCAN_ID | – | CGSO$CHAR_EN_DO_MLINE | – | 100 | XRAY_SCAN_ID | – | false | – | – | – | CG$PAGE_1 | – | ·/·/true | رقم تعريف الصورة | – | رقم تعريف الحاوية بنظام الفحص |
| 8 | XRAY_IMAGE_FILE_NAME | – | CGSO$CHAR_EN_DO_MLINE | – | 100 | XRAY_IMAGE_FILE_NAME | – | false | – | – | – | CG$PAGE_1 | – | ·/·/true | اسم ملف الصورة | – | اسم ملف صورة الأشعة |
| 9 | SHOW_PIC | – | CGSO$BUTTON | – | 10 | – | false | – | – | – | – | CG$PAGE_1 | – | – | تكبير الصورة | – | Enter value for تكبير الصورة |
| 10 | XRAY_IMAGE | – | CGSO$IMAGE_CT_NEW | – | – | XRAY_IMAGE | true | false | – | – | – | CG$PAGE_1 | – | false/false/· | صـــــورة الأشعـــــة | – | Enter value for صـــــورة الأشعـــــة |
| 11 | XRAY_IMAGE_PATH | – | CGSO$CHAR | – | 150 | XRAY_IMAGE_PATH | – | – | – | – | – | – | false | false/false/false | Xray Image Path | – | – |

### 4.11 Block `CG$CTRL` (3 items)

| # | Item | Item type | Subclass (OLB) | Data type | Max len | Column name | DB item | Required | LOV | Default value | Format mask | Canvas / tab page | Visible | Insert / Update / Query allowed | Prompt / label | Copy-value-from / calc | List values / hint |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | CG$PAGE_1_LIST | – | CGSO$DEFAULT_ITEM_CT | – | 2000 | – | – | – | – | – | – | – | false | – | – | – | – |
| 2 | CG$WINDOWCGSO$WINDOW_1_PAGE | – | CGSO$DEFAULT_ITEM_CT | – | – | – | – | – | – | – | – | – | false | – | – | – | – |
| 3 | CG$LAST_CANVAS | – | CGSO$DEFAULT_ITEM_CT | – | – | – | – | – | – | – | – | – | false | – | – | – | – |


## 5. Relations (master–detail)

**None.** The XML contains 0 `<Relation>` elements. Base-table block(s): `VC`, `VBI`, `SEA_DLVY_ITEMS`, `E_VSSL_BL_ITEMS`, `DCLTN_ITEMS`, `XRAY_IMG_BLK`; the other 5 are control blocks.

## 6. Triggers


### 6.0 Trigger index

| # | Level | Owner | Trigger | Lines (total / active) | Exec. hierarchy | Source | Program units called |
|---|---|---|---|---|---|---|---|
| 1 | Form | FORM | KEY-EDIT | 21 / 1 | default (Override) | XML | – |
| 2 | Form | FORM | KEY-DUPREC | 10 / 1 | default (Override) | XML | – |
| 3 | Form | FORM | PRE-FORM | 54 / 24 | default (Override) | XML | – |
| 4 | Form | FORM | WHEN-NEW-FORM-INSTANCE | 299 / 128 | default (Override) | XML | CALL_LOV_XRAY_CNTNR, CG$WHEN_NEW_FORM_INSTANCE |
| 5 | Form | FORM | WHEN-WINDOW-ACTIVATED | 29 / 1 | default (Override) | XML | – |
| 6 | Form | FORM | KEY-ENTQRY | 49 / 4 | default (Override) | XML | – |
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
| 26 | Form | FORM | WHEN-NEW-BLOCK-INSTANCE | 33 / 22 | default (Override) | XML | CGLY$CANVAS_MANAGEMENT, CGLY$GET_RELATED_CANVASES |
| 27 | Form | FORM | ON-CLEAR-DETAILS | 10 / 8 | default (Override) | XML | – |
| 28 | Form | FORM | ON-POPULATE-DETAILS | 5 / 3 | default (Override) | XML | – |
| 29 | Form | FORM | KEY-CQUERY | 9 / 7 | default (Override) | XML | – |
| 30 | Form | FORM | KEY-CLRREC | 11 / 9 | default (Override) | XML | – |
| 31 | Form | FORM | KEY-NXTKEY | 6 / 4 | default (Override) | XML | – |
| 32 | Form | FORM | KEY-MENU | 8 / 3 | default (Override) | XML | CGBS$TOGGLE |
| 33 | Form | FORM | KEY-CLRFRM | 19 / 14 | default (Override) | XML | CG$WHEN_NEW_FORM_INSTANCE |
| 34 | Form | FORM | WHEN-TAB-PAGE-CHANGED | 8 / 6 | default (Override) | XML | – |
| 35 | Form | FORM | WHEN-NEW-ITEM-INSTANCE | 39 / 33 | default (Override) | XML | – |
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
| 212 | Block | VC | ON-ERROR | 73 / 54 | default (Override) | XML | CGTE$CHECK_CONSTRAINT_VIO |
| 213 | Block | VC | POST-QUERY | 61 / 27 | default (Override) | XML | CG$SPSS7505_PROD_GLOBALS, CGFK$QRY_VC_VC_CT_FK, GET_CNTNR_STATUS |
| 214 | Block | VC | PRE-QUERY | 75 / 58 | default (Override) | XML | CG$SPSS7505_PROD_GLOBALS |
| 215 | Block | VC | KEY-HELP | 32 / 30 | default (Override) | XML | – |
| 216 | Block | VC | ON-POPULATE-DETAILS | 48 / 40 | default (Override) | XML | – |
| 217 | Block | VC | WHEN-NEW-RECORD-INSTANCE | 14 / 3 | default (Override) | XML | – |
| 218 | Item | VC.MFST_NBR3 | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 219 | Item | VC.SHOW_VSL_MNFST | WHEN-BUTTON-PRESSED | 11 / 9 | default (Override) | XML | CALL_VSSL_MNFST_LOV |
| 220 | Item | VC.MFST_DT3 | KEY-LISTVAL | 26 / 25 | default (Override) | XML | – |
| 221 | Item | VC.MFST_DT3 | KEY-F4 | 26 / 25 | default (Override) | XML | – |
| 222 | Item | VC.MFST_DT3 | WHEN-VALIDATE-ITEM | 14 / 12 | default (Override) | XML | – |
| 223 | Item | VC.CNTNR_SEQ2 | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 224 | Item | VC.CNTNR_SEQ2 | KEY-NEXT-ITEM | 33 / 23 | default (Override) | XML | – |
| 225 | Item | VC.SHOW_CNTNR_LOV | WHEN-BUTTON-PRESSED | 19 / 15 | default (Override) | XML | CALL_LOV_VSSL_CNTNRS |
| 226 | Item | VC.CNTNR_MRK | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 227 | Item | VC.CNTNR_MRK | KEY-NEXT-ITEM | 3 / 3 | default (Override) | XML | CALL_LOV_XRAY_CNTNR |
| 228 | Item | VC.SHOW_XRAY_CNTNR | WHEN-BUTTON-PRESSED | 8 / 4 | default (Override) | XML | CALL_LOV_XRAY_CNTNR |
| 229 | Item | VC.L_CNTT_CNTNR_TYPE | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 230 | Item | VC.CNTNR_STATUS | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 231 | Item | VC.PORT_CD3 | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 232 | Item | VC.CNTNR_TYPE_CD | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 233 | Block | VBI | ON-ERROR | 84 / 64 | default (Override) | XML | CGTE$CHECK_CONSTRAINT_VIO |
| 234 | Block | VBI | POST-QUERY | 35 / 30 | default (Override) | XML | CG$SPSS7505_PROD_GLOBALS, CGFK$QRY_VBI_VBI_VB_FK |
| 235 | Block | VBI | PRE-QUERY | 56 / 47 | default (Override) | XML | CG$SPSS7505_PROD_GLOBALS |
| 236 | Block | VBI | KEY-HELP | 60 / 58 | default (Override) | XML | – |
| 237 | Block | VBI | WHEN-NEW-RECORD-INSTANCE | 14 / 11 | default (Override) | XML | – |
| 238 | Item | VBI.BL_SEQ2 | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 239 | Item | VBI.L_VB_BL_NBR | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 240 | Item | VBI.L_CTRY_CRTY_ARBC_NAME | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 241 | Item | VBI.L_FP_PORT_ENG_NAME | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 242 | Item | VBI.ITEM_SEQ2 | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 243 | Item | VBI.ITEM_GDS_DESC | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 244 | Item | VBI.PORT_CD2 | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 245 | Item | VBI.MFST_TYPE2 | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 246 | Item | VBI.MFST_NBR2 | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 247 | Item | VBI.CNTNR_SEQ | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 248 | Item | VBI.L_VB_CTRY_CD | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 249 | Block | SEA_DLVY_ITEMS | ON-ERROR | 84 / 64 | default (Override) | XML | CGTE$CHECK_CONSTRAINT_VIO |
| 250 | Block | SEA_DLVY_ITEMS | POST-QUERY | 39 / 32 | default (Override) | XML | CGFK$QRY_SEA_DLVY_ITEMS_SDI_SD, GET_DCLTN_STATUS_DESC, GET_ORG_DCLTN_STATUS |
| 251 | Block | SEA_DLVY_ITEMS | KEY-HELP | 74 / 72 | default (Override) | XML | – |
| 252 | Block | SEA_DLVY_ITEMS | WHEN-NEW-RECORD-INSTANCE | 19 / 17 | default (Override) | XML | – |
| 253 | Item | SEA_DLVY_ITEMS.DO_NBR2 | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 254 | Item | SEA_DLVY_ITEMS.DO_ISS_DT2 | KEY-LISTVAL | 26 / 25 | default (Override) | XML | – |
| 255 | Item | SEA_DLVY_ITEMS.DO_ISS_DT2 | KEY-F4 | 26 / 25 | default (Override) | XML | – |
| 256 | Item | SEA_DLVY_ITEMS.DO_ISS_DT2 | WHEN-VALIDATE-ITEM | 14 / 12 | default (Override) | XML | – |
| 257 | Item | SEA_DLVY_ITEMS.SDO_DCLTN_ISN | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 258 | Item | SEA_DLVY_ITEMS.L_IMP_ARBC_IMPR_NAME | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 259 | Item | SEA_DLVY_ITEMS.DCLTN_NBR | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 260 | Item | SEA_DLVY_ITEMS.DCLTN_DT | KEY-LISTVAL | 26 / 25 | default (Override) | XML | – |
| 261 | Item | SEA_DLVY_ITEMS.DCLTN_DT | KEY-F4 | 26 / 25 | default (Override) | XML | – |
| 262 | Item | SEA_DLVY_ITEMS.DCLTN_DT | WHEN-VALIDATE-ITEM | 14 / 12 | default (Override) | XML | – |
| 263 | Item | SEA_DLVY_ITEMS.L_DCLTN_ST_DCLTN_STA_DESC | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 264 | Item | SEA_DLVY_ITEMS.DCLTN_TYPE_CD | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 265 | Item | SEA_DLVY_ITEMS.ITEM_SEQ | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 266 | Item | SEA_DLVY_ITEMS.MFST_NBR | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 267 | Item | SEA_DLVY_ITEMS.PORT_CD | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 268 | Item | SEA_DLVY_ITEMS.DCLTN_STA_CD | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 269 | Item | SEA_DLVY_ITEMS.DCLTN_IMPR_NBR | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 270 | Item | SEA_DLVY_ITEMS.PRCSD_ITEM_SEQ | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 271 | Item | SEA_DLVY_ITEMS.SHPG_AGNT_NBR | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 272 | Item | SEA_DLVY_ITEMS.MFST_TYPE | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 273 | Item | SEA_DLVY_ITEMS.MFST_PORT_CD | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 274 | Item | SEA_DLVY_ITEMS.BL_SEQ | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 275 | Item | SEA_DLVY_ITEMS.DLVRD_QTY | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 276 | Item | SEA_DLVY_ITEMS.DLVRD_WT | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 277 | Block | E_VSSL_BL_ITEMS | POST-QUERY | 44 / 39 | default (Override) | XML | CG$SPSS7505_PROD_GLOBALS, CGFK$QRY_E_VSSL_BL_ITEMS_VBI_V |
| 278 | Block | E_VSSL_BL_ITEMS | PRE-QUERY | 56 / 47 | default (Override) | XML | CG$SPSS7505_PROD_GLOBALS |
| 279 | Block | E_VSSL_BL_ITEMS | ON-ERROR | 59 / 40 | default (Override) | XML | CGTE$CHECK_CONSTRAINT_VIO |
| 280 | Block | E_VSSL_BL_ITEMS | KEY-HELP | 88 / 86 | default (Override) | XML | – |
| 281 | Block | E_VSSL_BL_ITEMS | WHEN-NEW-RECORD-INSTANCE | 19 / 17 | default (Override) | XML | – |
| 282 | Item | E_VSSL_BL_ITEMS.MFST_TYPE2 | WHEN-BUTTON-PRESSED | 6 / 4 | default (Override) | XML | – |
| 283 | Item | E_VSSL_BL_ITEMS.FRGN_PORT_CD | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 284 | Item | E_VSSL_BL_ITEMS.FRGN_PORT_TYPE_CD | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 285 | Block | DCLTN_ITEMS | ON-ERROR | 73 / 54 | default (Override) | XML | CGTE$CHECK_CONSTRAINT_VIO |
| 286 | Block | DCLTN_ITEMS | POST-QUERY | 39 / 34 | default (Override) | XML | CG$SPSS7505_PROD_GLOBALS, CGFK$QRY_DCLTN_ITEMS_DCLTN_2, CGFK$QRY_DCLTN_ITEMS_DCLTN_IT_ |
| 287 | Block | DCLTN_ITEMS | PRE-QUERY | 85 / 72 | default (Override) | XML | CG$SPSS7505_PROD_GLOBALS |
| 288 | Block | DCLTN_ITEMS | KEY-HELP | 46 / 44 | default (Override) | XML | – |
| 289 | Item | DCLTN_ITEMS.PORT_CD | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 290 | Item | DCLTN_ITEMS.ITEM_ISN | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 291 | Item | DCLTN_ITEMS.DCLTN_ISN | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 292 | Item | DCLTN_ITEMS.ITEM_SEQ | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 293 | Item | DCLTN_ITEMS.ITEM_DESC | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 294 | Item | DCLTN_ITEMS.L_CTRY_CRTY_ARBC_NAME | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 295 | Item | DCLTN_ITEMS.INV_MSR_UNIT | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 296 | Item | DCLTN_ITEMS.INV_QTY | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 297 | Item | DCLTN_ITEMS.L_MU_MSR_ARBC_NAME | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 298 | Item | DCLTN_ITEMS.FINAL_TARIFF_CD | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 299 | Item | DCLTN_ITEMS.CTRY_CD | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 300 | Block | XRAY_IMG_BLK | ON-ERROR | 84 / 64 | default (Override) | XML | CGTE$CHECK_CONSTRAINT_VIO |
| 301 | Block | XRAY_IMG_BLK | KEY-HELP | 18 / 16 | default (Override) | XML | – |
| 302 | Block | XRAY_IMG_BLK | POST-QUERY | 3 / 3 | default (Override) | XML | SHOW_IMAGE |
| 303 | Item | XRAY_IMG_BLK.PORT_CD | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 304 | Item | XRAY_IMG_BLK.MFST_NBR | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 305 | Item | XRAY_IMG_BLK.CNTNR_SEQ | KEY-LISTVAL | 34 / 32 | default (Override) | XML | – |
| 306 | Item | XRAY_IMG_BLK.XRAY_SCAN_ID | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 307 | Item | XRAY_IMG_BLK.XRAY_IMAGE_FILE_NAME | KEY-LISTVAL | 33 / 32 | default (Override) | XML | – |
| 308 | Item | XRAY_IMG_BLK.SHOW_PIC | WHEN-BUTTON-PRESSED | 30 / 30 | default (Override) | XML | – |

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
- Lines: 54 total / 24 active (non-blank, non-comment)
- Built-ins: FORMS_DDL, SET_APPLICATION_PROPERTY, SET_TAB_PAGE_PROPERTY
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

--KAMEL
BEGIN
	--:PARAMETER.P_DCLTN_MODE:=2;
	IF :PARAMETER.P_DCLTN_MODE=2 THEN
  		SET_TAB_PAGE_PROPERTY('CG$M_TAB_1_PAGE_2',VISIBLE,PROPERTY_TRUE);
  		SET_TAB_PAGE_PROPERTY('CG$M_TAB_1_PAGE_1',VISIBLE,PROPERTY_FALSE);
	ELSE
  		SET_TAB_PAGE_PROPERTY('CG$M_TAB_1_PAGE_1',VISIBLE,PROPERTY_TRUE);
  		SET_TAB_PAGE_PROPERTY('CG$M_TAB_1_PAGE_2',VISIBLE,PROPERTY_FALSE);
	END IF;
END;
/* CGYR$SET_DATE_FORMAT */
/* Establish Single Standard Format Mask with 4-digit-year element */
BEGIN
  set_application_property(DATE_FORMAT_COMPATIBILITY_MODE, '5.0');
  set_application_property(PLSQL_DATE_FORMAT, 'YYYY/MM/DD HH24:MI:SS');
  set_application_property(BUILTIN_DATE_FORMAT, 'YYYY/MM/DD HH24:MI:SS');
  forms_ddl('ALTER SESSION SET NLS_DATE_FORMAT = ''YYYY/MM/DD HH24:MI:SS''');
END;


BEGIN
	:global.current_ver := 13;
	:global.current_DT := '18-07-2023' ; --CR-5840--halsaadi WO26471 old REQ9030
	:global.current_version := '('||:global.current_ver||'-('||:global.current_DT||')' ;
END;
/* CGHP$SET_MOD_GLOBALS */
/* Set up globals that are used by the user help form. */
BEGIN
  :GLOBAL.CG$HP_HPATH := CGHP$PRE_FORM;
END;
```

#### FORM · WHEN-NEW-FORM-INSTANCE

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override) · Subclassed from CIC_OLB.olb:WHEN-NEW-FORM-INSTANCE
- Lines: 299 total / 128 active (non-blank, non-comment)
- Built-ins: EXECUTE_QUERY, GO_BLOCK
- Program units (form): CALL_LOV_XRAY_CNTNR, CG$WHEN_NEW_FORM_INSTANCE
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
NULL;
END;

BEGIN


IF:PARAMETER.P_DCLTN_ISN IS NOT NULL THEN




DECLARE
	V_TOTAL_XRAY NUMBER;
BEGIN
IF :PARAMETER.P_DCLTN_MODE =2 THEN

		SELECT COUNT(*) INTO V_TOTAL_XRAY
		FROM XRAY_CNTNR_INSPCTS VSCNIN
    		WHERE (VSCNIN.PORT_CD, VSCNIN.MFST_TYPE, VSCNIN.MFST_NBR, VSCNIN.MFST_DT, VSCNIN.CNTNR_SEQ) IN
          	(
            SELECT   VCI.PORT_CD, VCI.MFST_TYPE, VCI.MFST_NBR, VCI.MFST_DT, VCI.CNTNR_SEQ
            FROM
            VSSL_BLS       			VB     ,
            VSSL_BL_ITEMS        			VSS     ,
            VSSL_CNTNRS          			VSS_CNT ,
            VSSL_CNTNR_INSPCTS   			VCI,
            XRAY_CNTNR_INSPCTS
            WHERE
             VSS.PORT_CD       = VB.PORT_CD
            AND VSS.MFST_TYPE     = VB.MFST_TYPE
            AND VSS.MFST_NBR      = VB.MFST_NBR
            AND VSS.MFST_DT       = VB.MFST_DT
            AND VSS.BL_SEQ        = VB.BL_SEQ

            AND VSS_CNT.PORT_CD   = VSS.PORT_CD
            AND VSS_CNT.MFST_TYPE = VSS.MFST_TYPE
            AND VSS_CNT.MFST_NBR  = VSS.MFST_NBR
            AND VSS_CNT.MFST_DT   = VSS.MFST_DT
            AND VSS_CNT.CNTNR_SEQ = VSS.CNTNR_SEQ
            AND VSS_CNT.PORT_CD   = VCI.PORT_CD
            AND VSS_CNT.MFST_TYPE = VCI.MFST_TYPE
            AND VSS_CNT.MFST_NBR  = VCI.MFST_NBR
            AND VSS_CNT.MFST_DT   = VCI.MFST_DT
            AND VSS_CNT.CNTNR_SEQ = VCI.CNTNR_SEQ
            AND XRAY_CNTNR_INSPCTS.PORT_CD 		= VSS_CNT.PORT_CD
						AND XRAY_CNTNR_INSPCTS.MFST_NBR 	= VSS_CNT.MFST_NBR
						AND XRAY_CNTNR_INSPCTS.MFST_DT 		= VSS_CNT.MFST_DT
						AND XRAY_CNTNR_INSPCTS.MFST_TYPE 	= VSS_CNT.MFST_TYPE
						AND XRAY_CNTNR_INSPCTS.CNTNR_SEQ  = VSS_CNT.CNTNR_SEQ
--            AND VB.PORT_CD        						= :PARAMETER.P_CURR_PORT_CD
            ----- CR-5840 ربط صور الاشعة بالبيان
            AND (
            		(VB.DCLTN_ISN      						= :PARAMETER.P_DCLTN_ISN AND :PARAMETER.P_DCLTN_ISN IS NOT NULL)
            		OR
            		(VB.STATS_DCLTN_ISN      						= :PARAMETER.P_STATS_ISN AND :PARAMETER.P_STATS_ISN IS NOT NULL)
            		)
		-- end CR-5840
            AND VCI.INSPCT_ACTN_CD						= 1
          	);

						IF V_TOTAL_XRAY > 0 THEN
								CALL_LOV_XRAY_CNTNR (:PARAMETER.P_CNTNR_MRK);
						END IF;

ELSE
		SELECT COUNT(*) INTO V_TOTAL_XRAY
		FROM XRAY_CNTNR_INSPCTS VSCNIN
    		WHERE (VSCNIN.PORT_CD, VSCNIN.MFST_TYPE, VSCNIN.MFST_NBR, VSCNIN.MFST_DT, VSCNIN.CNTNR_SEQ) IN
          	(
            SELECT   VCI.PORT_CD, VCI.MFST_TYPE, VCI.MFST_NBR, VCI.MFST_DT, VCI.CNTNR_SEQ
            FROM SEA_DLVY_ORDERS      AD      ,
            SEA_DLVY_ITEMS       			SDI     ,
            VSSL_BL_ITEMS        			VSS     ,
            VSSL_CNTNRS          			VSS_CNT ,
            VSSL_CNTNR_INSPCTS   			VCI,
            XRAY_CNTNR_INSPCTS
            WHERE AD.PORT_CD      = SDI.PORT_CD
            AND AD.SHPG_AGNT_NBR  = SDI.SHPG_AGNT_NBR
            AND AD.DO_NBR         = SDI.DO_NBR
            AND AD.DO_ISS_DT      = SDI.DO_ISS_DT
            AND VSS.PORT_CD       = SDI.MFST_PORT_CD
            AND VSS.MFST_TYPE     = SDI.MFST_TYPE
            AND VSS.MFST_NBR      = SDI.MFST_NBR
            AND VSS.MFST_DT       = SDI.MFST_DT
            AND VSS.BL_SEQ        = SDI.BL_SEQ
            AND VSS.ITEM_SEQ      = SDI.ITEM_SEQ
            AND VSS_CNT.PORT_CD   = VSS.PORT_CD
            AND VSS_CNT.MFST_TYPE = VSS.MFST_TYPE
            AND VSS_CNT.MFST_NBR  = VSS.MFST_NBR
            AND VSS_CNT.MFST_DT   = VSS.MFST_DT
            AND VSS_CNT.CNTNR_SEQ = VSS.CNTNR_SEQ
            AND VSS_CNT.PORT_CD   = VCI.PORT_CD
            AND VSS_CNT.MFST_TYPE = VCI.MFST_TYPE
            AND VSS_CNT.MFST_NBR  = VCI.MFST_NBR
            AND VSS_CNT.MFST_DT   = VCI.MFST_DT
            AND VSS_CNT.CNTNR_SEQ = VCI.CNTNR_SEQ
            AND XRAY_CNTNR_INSPCTS.PORT_CD 		= VSS_CNT.PORT_CD
						AND XRAY_CNTNR_INSPCTS.MFST_NBR 	= VSS_CNT.MFST_NBR
						AND XRAY_CNTNR_INSPCTS.MFST_DT 		= VSS_CNT.MFST_DT
						AND XRAY_CNTNR_INSPCTS.MFST_TYPE 	= VSS_CNT.MFST_TYPE
						AND XRAY_CNTNR_INSPCTS.CNTNR_SEQ  = VSS_CNT.CNTNR_SEQ
            AND AD.PORT_CD        						= :PARAMETER.P_CURR_PORT_CD
            -- CR-5840 ربط صور الاشعة بالبيان
            AND (
            		(AD.DCLTN_ISN = :PARAMETER.P_DCLTN_ISN and :PARAMETER.P_DCLTN_ISN is not null)
            	or
            	(ad.STATS_DCLTN_ISN = :PARAMETER.P_STATS_ISN and :PARAMETER.P_STATS_ISN is not null)
            	)
            -- End CR-5840
            AND VCI.INSPCT_ACTN_CD						= 1
          	);

						IF V_TOTAL_XRAY > 0 THEN
								CALL_LOV_XRAY_CNTNR (:PARAMETER.P_CNTNR_MRK);
						END IF;
END IF;
END;




END IF;


BEGIN

--PORT_CD, MFST_TYPE, MFST_NBR, MFST_DT, CNTNR_SEQ

	:GLOBAL.EXE_QUERY_NOW :=NULL;
	:GLOBAL.GET_DCLTN_ITEM_NOW :=NULL;
	IF :PARAMETER.P_MFST_PORT_CD IS NOT NULL AND
	   :PARAMETER.P_MFST_TYPE IS NOT NULL AND
	   :PARAMETER.P_MFST_NBR IS NOT NULL AND
	   :PARAMETER.P_MFST_DT IS NOT NULL AND
	   :PARAMETER.P_CNTNR_SEQ IS NOT NULL THEN
		:GLOBAL.EXE_QUERY_NOW :=1;
		:GLOBAL.GET_DCLTN_ITEM_NOW :=1;
		GO_BLOCK('VC');
		EXECUTE_QUERY(NO_VALIDATE);


	END IF;

	/*INTRFACE.MAKE_BLOCK_FULL_OPERATION('VC',TRUE,FALSE,FALSE);
	INTRFACE.Make_Field_Entrable('VC.MFST_NBR3',TRUE);
	INTRFACE.Make_Field_Entrable('VC.CNTNR_SEQ2',TRUE);
	INTRFACE.Make_Field_Entrable('VC.MFST_DT3',TRUE);
	INTRFACE.Make_Field_Entrable('VC.CNTNR_MRK',TRUE);*/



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

#### FORM · WHEN-NEW-ITEM-INSTANCE

- Level: Form · Owner: `FORM` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 39 total / 33 active (non-blank, non-comment)
- Built-ins: CLEAR_BLOCK, DBMS_ERROR_TEXT, EXECUTE_QUERY, GO_BLOCK
- Program units (form): –
- Library / DB package calls: STR.DISPALERT

```plsql
--KAMEL
BEGIN
	IF :PARAMETER.P_DCLTN_MODE=2 THEN
		IF :GLOBAL.GET_DCLTN_ITEM_NOW =1 THEN
		GO_BLOCK('DCLTN_ITEMS');
		CLEAR_BLOCK(NO_VALIDATE);
		IF  :E_VSSL_BL_ITEMS.DCLTN_ISN IS NOT NULL THEN
			EXECUTE_QUERY(NO_VALIDATE);
		END IF;
		GO_BLOCK('XRAY_IMG_BLK');
		CLEAR_BLOCK(NO_VALIDATE);
		IF  :E_VSSL_BL_ITEMS.DCLTN_ISN IS NOT NULL 	THEN
			EXECUTE_QUERY(NO_VALIDATE);
		END IF;
		:GLOBAL.GET_DCLTN_ITEM_NOW :=0;
	END IF;


		ELSE

	IF :GLOBAL.GET_DCLTN_ITEM_NOW =1 THEN
		GO_BLOCK('DCLTN_ITEMS');
		CLEAR_BLOCK(NO_VALIDATE);
		IF  :SEA_DLVY_ITEMS.SDO_DCLTN_ISN IS NOT NULL THEN
			EXECUTE_QUERY(NO_VALIDATE);
		END IF;
		GO_BLOCK('XRAY_IMG_BLK');
		CLEAR_BLOCK(NO_VALIDATE);
		IF  :SEA_DLVY_ITEMS.SDO_DCLTN_ISN IS NOT NULL 	THEN
			EXECUTE_QUERY(NO_VALIDATE);
		END IF;
		:GLOBAL.GET_DCLTN_ITEM_NOW :=0;
	END IF;

	END IF;
EXCEPTION WHEN OTHERS THEN
		STR.DISPALERT(DBMS_ERROR_TEXT,'ERROR');
END;
--END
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

#### VC · ON-ERROR

- Level: Block · Owner: `VC` · Execution hierarchy: default (Override)
- Lines: 73 total / 54 active (non-blank, non-comment)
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

#### VC · POST-QUERY

- Level: Block · Owner: `VC` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 61 total / 27 active (non-blank, non-comment)
- Built-ins: NAME_IN, SET_BLOCK_PROPERTY, SET_RECORD_PROPERTY
- Program units (form): CG$SPSS7505_PROD_GLOBALS, CGFK$QRY_VC_VC_CT_FK, GET_CNTNR_STATUS
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.PUSH

```plsql
DECLARE
	RET NUMBER;
BEGIN

/*
SELECT COUNT(*)
INTO RET
  FROM vssl_cntnrs vc,VSSL_BL_ITEMS VBI,sea_dlvy_items sdi,sea_dlvy_orders sdo,declarations dc
	WHERE VC.CNTNR_MRK = :PARAMETER.P_CNTNR_MRK
  AND   vbi.PORT_CD	=	:vc.PORT_CD3
	AND   vbi.MFST_NBR	=	:vc.MFST_NBR3
	AND   vbi.MFST_TYPE	=	:vc.MFST_TYPE3
	AND   vbi.MFST_DT	=	:vc.MFST_DT3
	AND   vbi.CNTNR_SEQ	IS NOT NULL
  AND   vbi.CNTNR_SEQ     = :vc.CNTNR_SEQ2
	AND   vbi.PORT_CD	=	sdi.MFST_PORT_CD
	AND   vbi.MFST_NBR	=	sdi.MFST_NBR
	AND   vbi.MFST_TYPE	=	sdi.MFST_TYPE
	AND   vbi.MFST_DT	=	sdi.MFST_DT
	AND   vbi.BL_SEQ	=	sdi.BL_SEQ
	AND   vbi.ITEM_SEQ	=	sdi.ITEM_SEQ
	AND   sdo.PORT_CD       = sdi.PORT_CD
	AND   sdo.SHPG_AGNT_NBR = sdi.SHPG_AGNT_NBR
	AND   sdo.DO_NBR        = sdi.DO_NBR
	AND   sdo.DO_ISS_DT     = sdi.DO_ISS_DT
	AND   sdo.DCLTN_ISN IS NOT NULL
	AND   dc.PORT_CD        = sdo.PORT_CD
	AND   dc.dcltn_isn      = sdo.dcltn_isn
	AND   dc.DCLTN_STA_CD   = 3;

IF RET = 0 THEN RAISE FORM_TRIGGER_FAILURE; END IF;
*/
	:CNTNR_STATUS :=GET_CNTNR_STATUS;
NULL;
END;
/* CGFK$QRY_LOOKUP_DATA */
/* Query lookup data for the foreign key(s) */
BEGIN
  IF (name_in('VC.CNTNR_TYPE_CD') IS NOT NULL) THEN
    BEGIN
      CGFK$QRY_VC_VC_CT_FK(
        :VC.L_CNTT_CNTNR_TYPE    /* MOD: Value in Item :VC.L_CNTT_CNTNR_TYPE.                                                                                                                                                                 */
       ,:VC.CNTNR_TYPE_CD    );  /* IN : Value in Item :VC.CNTNR_TYPE_CD.                                                                                                                                                                     */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('لا يوجد نوع حاوية بهذا الرمز', 'E', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
    SET_RECORD_PROPERTY(:SYSTEM.TRIGGER_RECORD, 'VC', STATUS ,                 QUERY_STATUS);
  END IF;
END;

/* CGFK$RESET_BLOCK_WHERE_CLAUSE */
/* Resets block where clause */
BEGIN
  IF (CG$SPSS7505_PROD_GLOBALS.VC_WHERE <> 'first_time') THEN
    set_block_property('VC', DEFAULT_WHERE, CG$SPSS7505_PROD_GLOBALS.VC_WHERE);
    CG$SPSS7505_PROD_GLOBALS.VC_WHERE := 'first_time';
  END IF;
END;
```

#### VC · PRE-QUERY

- Level: Block · Owner: `VC` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 75 total / 58 active (non-blank, non-comment)
- Built-ins: FIND_BLOCK, GET_BLOCK_PROPERTY, NAME_IN, SET_BLOCK_PROPERTY
- Program units (form): CG$SPSS7505_PROD_GLOBALS
- Library / DB package calls: CG$SPSS7505_PROD_GLOBALS.VC_WHERE, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE

```plsql
BEGIN
	IF :GLOBAL.EXE_QUERY_NOW =1 THEN
		--PORT_CD, MFST_TYPE, MFST_NBR, MFST_DT, CNTNR_SEQ
		IF :GLOBAL.CNTNR_PORT_CD IS NOT NULL THEN
			:VC.PORT_CD3   := :GLOBAL.CNTNR_PORT_CD;--:PARAMETER.P_CURR_PORT_CD;
		END IF;

	--	IF :PARAMETER.P_MFST_PORT_CD IS NOT NULL THEN

        --    :VC.PORT_CD3 := :PARAMETER.P_MFST_PORT_CD;
          --  END IF;

		:VC.MFST_TYPE3 := :PARAMETER.P_MFST_TYPE;
		:VC.MFST_NBR3  := :PARAMETER.P_MFST_NBR;
		:VC.MFST_DT3   := :PARAMETER.P_MFST_DT;
		:VC.CNTNR_SEQ2 := :PARAMETER.P_CNTNR_SEQ;
	END IF;

	:GLOBAL.EXE_QUERY_NOW :=0;
END;
/* CGFK$DEFAULT_WHERE */
/* Add restrictive query on FK items if value(s) entered in non-table items    */
/* and/or if there are items which may contain nulls as valid values.  Code to */
/* restrict the query is added to the default where clause of the block.       */
BEGIN
  DECLARE
    block_id   Block := find_block('VC');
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
    IF ( CG$SPSS7505_PROD_GLOBALS.VC_WHERE = 'first_time') THEN
      CG$SPSS7505_PROD_GLOBALS.VC_WHERE := get_block_property(block_id, DEFAULT_WHERE);
    END IF;
    def_where := CG$SPSS7505_PROD_GLOBALS.VC_WHERE;

    sub_where := NULL;
    r_string := NAME_IN('VC.L_CNTT_CNTNR_TYPE');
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

#### VC · KEY-HELP

- Level: Block · Owner: `VC` · Execution hierarchy: default (Override) · Fire in query: true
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

#### VC · ON-POPULATE-DETAILS

- Level: Block · Owner: `VC` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 48 total / 40 active (non-blank, non-comment)
- Built-ins: CLEAR_BLOCK, DBMS_ERROR_TEXT, EXECUTE_QUERY, GO_BLOCK
- Program units (form): –
- Library / DB package calls: STR.DISPALERT

```plsql
--KAMEL
DECLARE
	v_level NUMBER := TO_NUMBER(:system.message_level);
BEGIN
	IF :PARAMETER.P_DCLTN_MODE=2 THEN
		GO_BLOCK('E_VSSL_BL_ITEMS');
		CLEAR_BLOCK(NO_VALIDATE);
		EXECUTE_QUERY(NO_VALIDATE);

		GO_BLOCK('DCLTN_ITEMS');
		CLEAR_BLOCK(NO_VALIDATE);
		IF  :E_VSSL_BL_ITEMS.DCLTN_ISN IS NOT NULL THEN
			EXECUTE_QUERY(NO_VALIDATE);
		END IF;
		GO_BLOCK('XRAY_IMG_BLK');
		CLEAR_BLOCK(NO_VALIDATE);
		IF  :E_VSSL_BL_ITEMS.DCLTN_ISN IS NOT NULL 	THEN
			EXECUTE_QUERY(NO_VALIDATE);
		END IF;
		GO_BLOCK('E_VSSL_BL_ITEMS');
	ELSE
		:system.message_level := 15;
		GO_BLOCK('VBI');
		CLEAR_BLOCK(NO_VALIDATE);
		EXECUTE_QUERY(NO_VALIDATE);

		GO_BLOCK('SEA_DLVY_ITEMS');
		CLEAR_BLOCK(NO_VALIDATE);
		EXECUTE_QUERY(NO_VALIDATE);

		GO_BLOCK('DCLTN_ITEMS');
		CLEAR_BLOCK(NO_VALIDATE);
		IF  :SEA_DLVY_ITEMS.SDO_DCLTN_ISN IS NOT NULL THEN
			EXECUTE_QUERY(NO_VALIDATE);
		END IF;
		GO_BLOCK('XRAY_IMG_BLK');
		CLEAR_BLOCK(NO_VALIDATE);
		--IF :SEA_DLVY_ITEMS.SDO_DCLTN_ISN IS NOT NULL 	THEN
			EXECUTE_QUERY(NO_VALIDATE);
		--END IF;
		GO_BLOCK('SEA_DLVY_ITEMS');
		:system.message_level := v_level;
	END IF;

EXCEPTION WHEN OTHERS THEN
		STR.DISPALERT(DBMS_ERROR_TEXT,'ERROR');
END;
--END
```

#### VC · WHEN-NEW-RECORD-INSTANCE

- Level: Block · Owner: `VC` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 14 total / 3 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN

/*GO_BLOCK('DCLTN_ITEMS');
CLEAR_BLOCK(NO_VALIDATE);

IF  :SEA_DLVY_ITEMS.SDO_DCLTN_ISN IS NOT NULL
THEN
EXECUTE_QUERY(NO_VALIDATE);
END IF;
GO_item('VC_INSPCTS.INSPCT_RMRKS');*/
--create_record;
--GO_BLOCK('VC');
null;
END;
```

#### VBI · ON-ERROR

- Level: Block · Owner: `VBI` · Execution hierarchy: default (Override)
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

    END IF;

    IF (err_type = 'FRM' AND
        err_code IN (41105, 41106) ) THEN
      IF (err_code = 41105) THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(35, 'Query of <p1> must be in context of <p2>', 'أصناف بوليصة شحن','حاوية شحن' ), 'E', 'OFG', 35);
      Des$Form_errors.RAISE_FAILURE;
    ELSIF (err_code = 41106) THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(36, 'Insert of <p1> must be in context of <p2>', 'أصناف بوليصة شحن','حاوية شحن' ), 'E', 'OFG', 36);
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

#### VBI · POST-QUERY

- Level: Block · Owner: `VBI` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 35 total / 30 active (non-blank, non-comment)
- Built-ins: NAME_IN, SET_BLOCK_PROPERTY, SET_RECORD_PROPERTY
- Program units (form): CG$SPSS7505_PROD_GLOBALS, CGFK$QRY_VBI_VBI_VB_FK
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.PUSH

```plsql
/* CGFK$QRY_LOOKUP_DATA */
/* Query lookup data for the foreign key(s) */
BEGIN
  IF (name_in('VBI.BL_SEQ2') IS NOT NULL OR name_in('VBI.PORT_CD2') IS NOT NULL OR name_in('VBI.MFST_TYPE2') IS NOT NULL OR name_in('VBI.MFST_NBR2') IS NOT NULL OR name_in('VBI.MFST_DT2') IS NOT NULL) THEN
    BEGIN
      CGFK$QRY_VBI_VBI_VB_FK(
        :VBI.L_CTRY_CRTY_ARBC_NAME     /* MOD: Value in Item :VBI.L_CTRY_CRTY_ARBC_NAME.                                                                                                                                                      */
       ,:VBI.L_FP_PORT_ENG_NAME        /* MOD: Value in Item :VBI.L_FP_PORT_ENG_NAME.                                                                                                                                                         */
       ,:VBI.L_VB_FRGN_PORT_CD         /* MOD: Value in Item :VBI.L_VB_FRGN_PORT_CD.                                                                                                                                                          */
       ,:VBI.L_VB_FRGN_PORT_TYPE_CD    /* MOD: Value in Item :VBI.L_VB_FRGN_PORT_TYPE_CD.                                                                                                                                                     */
       ,:VBI.L_VB_CTRY_CD              /* MOD: Value in Item :VBI.L_VB_CTRY_CD.                                                                                                                                                               */
       ,:VBI.L_VB_BL_NBR               /* MOD: Value in Item :VBI.L_VB_BL_NBR.                                                                                                                                                                */
       ,:VBI.PORT_CD2                  /* IN : Value in Item :VBI.PORT_CD2.                                                                                                                                                                   */
       ,:VBI.BL_SEQ2                   /* IN : Value in Item :VBI.BL_SEQ2.                                                                                                                                                                    */
       ,:VBI.MFST_DT2                  /* IN : Value in Item :VBI.MFST_DT2.                                                                                                                                                                   */
       ,:VBI.MFST_NBR2                 /* IN : Value in Item :VBI.MFST_NBR2.                                                                                                                                                                  */
       ,:VBI.MFST_TYPE2            );  /* IN : Value in Item :VBI.MFST_TYPE2.                                                                                                                                                                 */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('لا يوجد بوليصة بهذا الرقم', 'E', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
    SET_RECORD_PROPERTY(:SYSTEM.TRIGGER_RECORD, 'VBI', STATUS ,                 QUERY_STATUS);
  END IF;
END;

/* CGFK$RESET_BLOCK_WHERE_CLAUSE */
/* Resets block where clause */
BEGIN
  IF (CG$SPSS7505_PROD_GLOBALS.VBI_WHERE <> 'first_time') THEN
    set_block_property('VBI', DEFAULT_WHERE, CG$SPSS7505_PROD_GLOBALS.VBI_WHERE);
    CG$SPSS7505_PROD_GLOBALS.VBI_WHERE := 'first_time';
  END IF;
END;
```

#### VBI · PRE-QUERY

- Level: Block · Owner: `VBI` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 56 total / 47 active (non-blank, non-comment)
- Built-ins: FIND_BLOCK, GET_BLOCK_PROPERTY, NAME_IN, SET_BLOCK_PROPERTY
- Program units (form): CG$SPSS7505_PROD_GLOBALS
- Library / DB package calls: CG$SPSS7505_PROD_GLOBALS.VBI_WHERE, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE

```plsql
/* CGFK$DEFAULT_WHERE */
/* Add restrictive query on FK items if value(s) entered in non-table items    */
/* and/or if there are items which may contain nulls as valid values.  Code to */
/* restrict the query is added to the default where clause of the block.       */
BEGIN
  DECLARE
    block_id   Block := find_block('VBI');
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
    IF ( CG$SPSS7505_PROD_GLOBALS.VBI_WHERE = 'first_time') THEN
      CG$SPSS7505_PROD_GLOBALS.VBI_WHERE := get_block_property(block_id, DEFAULT_WHERE);
    END IF;
    def_where := CG$SPSS7505_PROD_GLOBALS.VBI_WHERE;

    sub_where := NULL;
    r_string := NAME_IN('VBI.L_VB_BL_NBR');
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
      def_where := add_and( def_where ) || '((MFST_TYPE, MFST_NBR, MFST_DT, nvl(to_char(BL_SEQ), ''CG$NULL''), PORT_CD) IN '||'(SELECT MFST_TYPE, MFST_NBR, MFST_DT, nvl(to_char(BL_SEQ), ''CG$NULL''), PORT_CD '||'FROM VSSL_BLS WHERE '||
          sub_where || '))';
    END IF;

    set_block_property(block_id, DEFAULT_WHERE, def_where);

  EXCEPTION
    WHEN VALUE_ERROR THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(33, 'Query criteria too complex - simplify and re-query'), 'E', 'OFG', 33);
      Des$Form_errors.RAISE_FAILURE;
  END;
END;
```

#### VBI · KEY-HELP

- Level: Block · Owner: `VBI` · Execution hierarchy: default (Override) · Fire in query: true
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

#### VBI · WHEN-NEW-RECORD-INSTANCE

- Level: Block · Owner: `VBI` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 14 total / 11 active (non-blank, non-comment)
- Built-ins: CLEAR_BLOCK, EXECUTE_QUERY, GO_BLOCK
- Program units (form): –
- Library / DB package calls: –

```plsql
--KAMEL
BEGIN
IF :PARAMETER.P_DCLTN_MODE<>2 THEN
GO_BLOCK('DCLTN_ITEMS');
CLEAR_BLOCK(NO_VALIDATE);

IF  :SEA_DLVY_ITEMS.SDO_DCLTN_ISN IS NOT NULL
THEN
EXECUTE_QUERY(NO_VALIDATE);
END IF;
GO_BLOCK('VBI');
END IF;
END;
--END
```

#### SEA_DLVY_ITEMS · ON-ERROR

- Level: Block · Owner: `SEA_DLVY_ITEMS` · Execution hierarchy: default (Override)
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

    END IF;

    IF (err_type = 'FRM' AND
        err_code IN (41105, 41106) ) THEN
      IF (err_code = 41105) THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(35, 'Query of <p1> must be in context of <p2>', 'أصناف اذن التسليم','أصناف بوليصة شحن' ), 'E', 'OFG', 35);
      Des$Form_errors.RAISE_FAILURE;
    ELSIF (err_code = 41106) THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(36, 'Insert of <p1> must be in context of <p2>', 'أصناف اذن التسليم','أصناف بوليصة شحن' ), 'E', 'OFG', 36);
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

#### SEA_DLVY_ITEMS · POST-QUERY

- Level: Block · Owner: `SEA_DLVY_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 39 total / 32 active (non-blank, non-comment)
- Built-ins: NAME_IN, SET_RECORD_PROPERTY
- Program units (form): CGFK$QRY_SEA_DLVY_ITEMS_SDI_SD, GET_DCLTN_STATUS_DESC, GET_ORG_DCLTN_STATUS
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.PUSH

```plsql
/* CGFK$QRY_LOOKUP_DATA */
/* Query lookup data for the foreign key(s) */
BEGIN
  IF (name_in('SEA_DLVY_ITEMS.DO_NBR2') IS NOT NULL OR name_in('SEA_DLVY_ITEMS.DO_ISS_DT2') IS NOT NULL OR name_in('SEA_DLVY_ITEMS.PORT_CD') IS NOT NULL OR name_in('SEA_DLVY_ITEMS.SHPG_AGNT_NBR') IS NOT NULL) THEN
    BEGIN
      CGFK$QRY_SEA_DLVY_ITEMS_SDI_SD(
        :SEA_DLVY_ITEMS.L_DCLTN_ST_DCLTN_STA_DESC    /* MOD: Value in Item :SEA_DLVY_ITEMS.L_DCLTN_ST_DCLTN_STA_DESC.                                                                                                                         */
       ,:SEA_DLVY_ITEMS.L_IMP_ARBC_IMPR_NAME         /* MOD: Value in Item :SEA_DLVY_ITEMS.L_IMP_ARBC_IMPR_NAME.                                                                                                                              */
       ,:SEA_DLVY_ITEMS.DCLTN_IMPR_NBR               /* MOD: Value in Item :SEA_DLVY_ITEMS.DCLTN_IMPR_NBR.                                                                                                                                    */
       ,:SEA_DLVY_ITEMS.DCLTN_STA_CD                 /* MOD: Value in Item :SEA_DLVY_ITEMS.DCLTN_STA_CD.                                                                                                                                      */
       ,:SEA_DLVY_ITEMS.DCLTN_TYPE_CD                /* MOD: Value in Item :SEA_DLVY_ITEMS.DCLTN_TYPE_CD.                                                                                                                                     */
       ,:SEA_DLVY_ITEMS.DCLTN_DT                     /* MOD: Value in Item :SEA_DLVY_ITEMS.DCLTN_DT.                                                                                                                                          */
       ,:SEA_DLVY_ITEMS.DCLTN_NBR                    /* MOD: Value in Item :SEA_DLVY_ITEMS.DCLTN_NBR.                                                                                                                                         */
       ,:SEA_DLVY_ITEMS.SDO_DCLTN_ISN                /* MOD: Value in Item :SEA_DLVY_ITEMS.SDO_DCLTN_ISN.                                                                                                                                     */
       ,:SEA_DLVY_ITEMS.DO_NBR2                      /* IN : Value in Item :SEA_DLVY_ITEMS.DO_NBR2.                                                                                                                                           */
       ,:SEA_DLVY_ITEMS.PORT_CD                      /* IN : Value in Item :SEA_DLVY_ITEMS.PORT_CD.                                                                                                                                           */
       ,:SEA_DLVY_ITEMS.SHPG_AGNT_NBR                /* IN : Value in Item :SEA_DLVY_ITEMS.SHPG_AGNT_NBR.                                                                                                                                     */
       ,:SEA_DLVY_ITEMS.DO_ISS_DT2               );  /* IN : Value in Item :SEA_DLVY_ITEMS.DO_ISS_DT2.                                                                                                                                        */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('لا يوجد اذن تسليم بهذا الرقم', 'E', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
    SET_RECORD_PROPERTY(:SYSTEM.TRIGGER_RECORD, 'SEA_DLVY_ITEMS', STATUS ,                 QUERY_STATUS);
  END IF;
END;


DECLARE

	V_DCLTN_STA_CD NUMBER;
BEGIN
	:GLOBAL.GET_DCLTN_ITEM_NOW :=1;
	V_DCLTN_STA_CD :=GET_ORG_DCLTN_STATUS(:SEA_DLVY_ITEMS.PORT_CD,:SEA_DLVY_ITEMS.SDO_DCLTN_ISN);

	:SEA_DLVY_ITEMS.L_DCLTN_ST_DCLTN_STA_DESC :=GET_DCLTN_STATUS_DESC(:SEA_DLVY_ITEMS.DCLTN_TYPE_CD,V_DCLTN_STA_CD);

END;
```

#### SEA_DLVY_ITEMS · KEY-HELP

- Level: Block · Owner: `SEA_DLVY_ITEMS` · Execution hierarchy: default (Override) · Fire in query: true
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

#### SEA_DLVY_ITEMS · WHEN-NEW-RECORD-INSTANCE

- Level: Block · Owner: `SEA_DLVY_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 19 total / 17 active (non-blank, non-comment)
- Built-ins: CLEAR_BLOCK, DBMS_ERROR_TEXT, EXECUTE_QUERY, GO_BLOCK
- Program units (form): –
- Library / DB package calls: STR.DISPALERT

```plsql
BEGIN
	--KAMEL
	IF :PARAMETER.P_DCLTN_MODE<>2 THEN
	GO_BLOCK('DCLTN_ITEMS');
	CLEAR_BLOCK(NO_VALIDATE);
	IF  :SEA_DLVY_ITEMS.SDO_DCLTN_ISN IS NOT NULL THEN
		EXECUTE_QUERY(NO_VALIDATE);
	END IF;
	GO_BLOCK('XRAY_IMG_BLK');
	CLEAR_BLOCK(NO_VALIDATE);
	IF  :SEA_DLVY_ITEMS.SDO_DCLTN_ISN IS NOT NULL 	THEN
		EXECUTE_QUERY(NO_VALIDATE);
	END IF;
	GO_BLOCK('SEA_DLVY_ITEMS');
	END IF;
EXCEPTION WHEN OTHERS THEN
		STR.DISPALERT(DBMS_ERROR_TEXT,'ERROR');
END;
--END
```

#### E_VSSL_BL_ITEMS · POST-QUERY

- Level: Block · Owner: `E_VSSL_BL_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 44 total / 39 active (non-blank, non-comment)
- Built-ins: NAME_IN, SET_BLOCK_PROPERTY, SET_RECORD_PROPERTY
- Program units (form): CG$SPSS7505_PROD_GLOBALS, CGFK$QRY_E_VSSL_BL_ITEMS_VBI_V
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.PUSH

```plsql
/* CGFK$QRY_LOOKUP_DATA */
/* Query lookup data for the foreign key(s) */
BEGIN
  IF (    name_in('E_VSSL_BL_ITEMS.PORT_CD') IS NOT NULL
      OR name_in('E_VSSL_BL_ITEMS.MFST_TYPE') IS NOT NULL
      OR name_in('E_VSSL_BL_ITEMS.MFST_NBR') IS NOT NULL
      OR name_in('E_VSSL_BL_ITEMS.MFST_DT') IS NOT NULL
      OR name_in('E_VSSL_BL_ITEMS.BL_SEQ') IS NOT NULL) THEN
    BEGIN
      CGFK$QRY_E_VSSL_BL_ITEMS_VBI_V(
        :E_VSSL_BL_ITEMS.L_CTRY_CRTY_ARBC_NAME        /* MOD: Value in Item :E_VSSL_BL_ITEMS.L_CTRY_CRTY_ARBC_NAME.                                                                                                                           */
       ,:E_VSSL_BL_ITEMS.L_FP_PORT_ARBC_NAME          /* MOD: Value in Item :E_VSSL_BL_ITEMS.L_FP_PORT_ARBC_NAME.                                                                                                                             */
       ,:E_VSSL_BL_ITEMS.L_DCLTN_ST_DCLTN_STA_DESC    /* MOD: Value in Item :E_VSSL_BL_ITEMS.L_DCLTN_ST_DCLTN_STA_DESC.                                                                                                                       */
       ,:E_VSSL_BL_ITEMS.L_DCLTN_DCLTN_STA_CD         /* MOD: Value in Item :E_VSSL_BL_ITEMS.L_DCLTN_DCLTN_STA_CD.                                                                                                                            */
       ,:E_VSSL_BL_ITEMS.L_DCLTN_DCLTN_DT             /* MOD: Value in Item :E_VSSL_BL_ITEMS.L_DCLTN_DCLTN_DT.                                                                                                                                */
       ,:E_VSSL_BL_ITEMS.L_DCLTN_DCLTN_NBR            /* MOD: Value in Item :E_VSSL_BL_ITEMS.L_DCLTN_DCLTN_NBR.                                                                                                                               */
       ,:E_VSSL_BL_ITEMS.DCLTN_ISN                    /* MOD: Value in Item :E_VSSL_BL_ITEMS.DCLTN_ISN.                                                                                                                                       */
       ,:E_VSSL_BL_ITEMS.FRGN_PORT_TYPE_CD            /* MOD: Value in Item :E_VSSL_BL_ITEMS.FRGN_PORT_TYPE_CD.                                                                                                                               */
       ,:E_VSSL_BL_ITEMS.FRGN_PORT_CD                 /* MOD: Value in Item :E_VSSL_BL_ITEMS.FRGN_PORT_CD.                                                                                                                                    */
       ,:E_VSSL_BL_ITEMS.CTRY_CD                      /* MOD: Value in Item :E_VSSL_BL_ITEMS.CTRY_CD.                                                                                                                                         */
       ,:E_VSSL_BL_ITEMS.BL_NBR                       /* MOD: Value in Item :E_VSSL_BL_ITEMS.BL_NBR.                                                                                                                                          */
       ,:E_VSSL_BL_ITEMS.PORT_CD                      /* IN : Value in Item :E_VSSL_BL_ITEMS.PORT_CD.                                                                                                                                         */
       ,:E_VSSL_BL_ITEMS.BL_SEQ                       /* IN : Value in Item :E_VSSL_BL_ITEMS.BL_SEQ.                                                                                                                                          */
       ,:E_VSSL_BL_ITEMS.MFST_DT                      /* IN : Value in Item :E_VSSL_BL_ITEMS.MFST_DT.                                                                                                                                         */
       ,:E_VSSL_BL_ITEMS.MFST_NBR                     /* IN : Value in Item :E_VSSL_BL_ITEMS.MFST_NBR.                                                                                                                                        */
       ,:E_VSSL_BL_ITEMS.MFST_TYPE                );  /* IN : Value in Item :E_VSSL_BL_ITEMS.MFST_TYPE.                                                                                                                                       */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('لا يوجد بوليصة بهذا الرقم', 'E', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
    SET_RECORD_PROPERTY(:SYSTEM.TRIGGER_RECORD, 'E_VSSL_BL_ITEMS', STATUS ,                 QUERY_STATUS);
  END IF;
END;

/* CGFK$RESET_BLOCK_WHERE_CLAUSE */
/* Resets block where clause */
BEGIN
  IF (CG$SPSS7505_PROD_GLOBALS.E_VSSL_BL_ITEMS_WHERE <> 'first_time') THEN
    set_block_property('E_VSSL_BL_ITEMS', DEFAULT_WHERE, CG$SPSS7505_PROD_GLOBALS.E_VSSL_BL_ITEMS_WHERE);
    CG$SPSS7505_PROD_GLOBALS.E_VSSL_BL_ITEMS_WHERE := 'first_time';
  END IF;
END;
```

#### E_VSSL_BL_ITEMS · PRE-QUERY

- Level: Block · Owner: `E_VSSL_BL_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 56 total / 47 active (non-blank, non-comment)
- Built-ins: FIND_BLOCK, GET_BLOCK_PROPERTY, NAME_IN, SET_BLOCK_PROPERTY
- Program units (form): CG$SPSS7505_PROD_GLOBALS
- Library / DB package calls: CG$SPSS7505_PROD_GLOBALS.E_VSSL_BL_ITEMS_WHERE, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE

```plsql
/* CGFK$DEFAULT_WHERE */
/* Add restrictive query on FK items if value(s) entered in non-table items    */
/* and/or if there are items which may contain nulls as valid values.  Code to */
/* restrict the query is added to the default where clause of the block.       */
BEGIN
  DECLARE
    block_id   Block := find_block('E_VSSL_BL_ITEMS');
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
    IF ( CG$SPSS7505_PROD_GLOBALS.E_VSSL_BL_ITEMS_WHERE = 'first_time') THEN
      CG$SPSS7505_PROD_GLOBALS.E_VSSL_BL_ITEMS_WHERE := get_block_property(block_id, DEFAULT_WHERE);
    END IF;
    def_where := CG$SPSS7505_PROD_GLOBALS.E_VSSL_BL_ITEMS_WHERE;

    sub_where := NULL;
    r_string := NAME_IN('E_VSSL_BL_ITEMS.BL_NBR');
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
      def_where := add_and( def_where ) || '((MFST_TYPE, MFST_NBR, MFST_DT, nvl(to_char(BL_SEQ), ''CG$NULL''), PORT_CD) IN '||'(SELECT MFST_TYPE, MFST_NBR, MFST_DT, nvl(to_char(BL_SEQ), ''CG$NULL''), PORT_CD '||'FROM VSSL_BLS WHERE '||
          sub_where || '))';
    END IF;

    set_block_property(block_id, DEFAULT_WHERE, def_where);

  EXCEPTION
    WHEN VALUE_ERROR THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(33, 'Query criteria too complex - simplify and re-query'), 'E', 'OFG', 33);
      Des$Form_errors.RAISE_FAILURE;
  END;
END;
```

#### E_VSSL_BL_ITEMS · ON-ERROR

- Level: Block · Owner: `E_VSSL_BL_ITEMS` · Execution hierarchy: default (Override) · Fire in query: true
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
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(35, 'Query of <p1> must be in context of <p2>', 'أصناف بوليصة شحن','حاوية شحن' ), 'E', 'OFG', 35);
      Des$Form_errors.RAISE_FAILURE;
    ELSIF (err_code = 41106) THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(36, 'Insert of <p1> must be in context of <p2>', 'أصناف بوليصة شحن','حاوية شحن' ), 'E', 'OFG', 36);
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

#### E_VSSL_BL_ITEMS · KEY-HELP

- Level: Block · Owner: `E_VSSL_BL_ITEMS` · Execution hierarchy: default (Override) · Fire in query: true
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

#### E_VSSL_BL_ITEMS · WHEN-NEW-RECORD-INSTANCE

- Level: Block · Owner: `E_VSSL_BL_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 19 total / 17 active (non-blank, non-comment)
- Built-ins: CLEAR_BLOCK, DBMS_ERROR_TEXT, EXECUTE_QUERY, GO_BLOCK
- Program units (form): –
- Library / DB package calls: STR.DISPALERT

```plsql
--KAMEL
BEGIN
IF :PARAMETER.P_DCLTN_MODE=2 THEN
	GO_BLOCK('DCLTN_ITEMS');
	CLEAR_BLOCK(NO_VALIDATE);
	IF  :E_VSSL_BL_ITEMS.DCLTN_ISN IS NOT NULL THEN
		EXECUTE_QUERY(NO_VALIDATE);
	END IF;
	GO_BLOCK('XRAY_IMG_BLK');
	CLEAR_BLOCK(NO_VALIDATE);
	IF  :E_VSSL_BL_ITEMS.DCLTN_ISN IS NOT NULL 	THEN
		EXECUTE_QUERY(NO_VALIDATE);
	END IF;
	GO_BLOCK('E_VSSL_BL_ITEMS');
	END IF;
EXCEPTION WHEN OTHERS THEN
		STR.DISPALERT(DBMS_ERROR_TEXT,'ERROR');
END;
--END
```

#### DCLTN_ITEMS · ON-ERROR

- Level: Block · Owner: `DCLTN_ITEMS` · Execution hierarchy: default (Override)
- Lines: 73 total / 54 active (non-blank, non-comment)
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

#### DCLTN_ITEMS · POST-QUERY

- Level: Block · Owner: `DCLTN_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 39 total / 34 active (non-blank, non-comment)
- Built-ins: NAME_IN, SET_BLOCK_PROPERTY, SET_RECORD_PROPERTY
- Program units (form): CG$SPSS7505_PROD_GLOBALS, CGFK$QRY_DCLTN_ITEMS_DCLTN_2, CGFK$QRY_DCLTN_ITEMS_DCLTN_IT_
- Library / DB package calls: CGTE$OTHER_EXCEPTIONS, DES$FORM_ERRORS.PUSH

```plsql
/* CGFK$QRY_LOOKUP_DATA */
/* Query lookup data for the foreign key(s) */
BEGIN
  IF (name_in('DCLTN_ITEMS.INV_MSR_UNIT') IS NOT NULL) THEN
    BEGIN
      CGFK$QRY_DCLTN_ITEMS_DCLTN_IT_(
        :DCLTN_ITEMS.L_MU_MSR_ARBC_NAME    /* MOD: Value in Item :DCLTN_ITEMS.L_MU_MSR_ARBC_NAME.                                                                                                                                             */
       ,:DCLTN_ITEMS.INV_MSR_UNIT      );  /* IN : Value in Item :DCLTN_ITEMS.INV_MSR_UNIT.                                                                                                                                                   */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('خطأ في رمز وحدة القياس علي الفاتورة - إستخدم القائمة للإختيار', 'E', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
    SET_RECORD_PROPERTY(:SYSTEM.TRIGGER_RECORD, 'DCLTN_ITEMS', STATUS ,                 QUERY_STATUS);
  END IF;
  IF (name_in('DCLTN_ITEMS.CTRY_CD') IS NOT NULL) THEN
    BEGIN
      CGFK$QRY_DCLTN_ITEMS_DCLTN_2(
        :DCLTN_ITEMS.L_CTRY_CRTY_ARBC_NAME    /* MOD: Value in Item :DCLTN_ITEMS.L_CTRY_CRTY_ARBC_NAME.                                                                                                                                       */
       ,:DCLTN_ITEMS.CTRY_CD              );  /* IN : Value in Item :DCLTN_ITEMS.CTRY_CD.                                                                                                                                                     */
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        Des$Form_errors.PUSH('خطأ في رمز الدولة - إستخدم القائمة للإختيار', 'E', 'OFG', 0);
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
    SET_RECORD_PROPERTY(:SYSTEM.TRIGGER_RECORD, 'DCLTN_ITEMS', STATUS ,                 QUERY_STATUS);
  END IF;
END;

/* CGFK$RESET_BLOCK_WHERE_CLAUSE */
/* Resets block where clause */
BEGIN
  IF (CG$SPSS7505_PROD_GLOBALS.DCLTN_ITEMS_WHERE <> 'first_time') THEN
    set_block_property('DCLTN_ITEMS', DEFAULT_WHERE, CG$SPSS7505_PROD_GLOBALS.DCLTN_ITEMS_WHERE);
    CG$SPSS7505_PROD_GLOBALS.DCLTN_ITEMS_WHERE := 'first_time';
  END IF;
END;
```

#### DCLTN_ITEMS · PRE-QUERY

- Level: Block · Owner: `DCLTN_ITEMS` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 85 total / 72 active (non-blank, non-comment)
- Built-ins: FIND_BLOCK, GET_BLOCK_PROPERTY, NAME_IN, SET_BLOCK_PROPERTY
- Program units (form): CG$SPSS7505_PROD_GLOBALS
- Library / DB package calls: CG$SPSS7505_PROD_GLOBALS.DCLTN_ITEMS_WHERE, DES$FORM_ERRORS.MSGGETTEXT, DES$FORM_ERRORS.PUSH, DES$FORM_ERRORS.RAISE_FAILURE

```plsql
--KAMEL
BEGIN
IF :PARAMETER.P_DCLTN_MODE=2

	THEN
	  :DCLTN_ITEMS.DCLTN_ISN := :E_VSSL_BL_ITEMS.DCLTN_ISN;
ELSE
      :DCLTN_ITEMS.DCLTN_ISN := :SEA_DLVY_ITEMS.SDO_DCLTN_ISN;
      END IF;
END;
--END
/* CGFK$DEFAULT_WHERE */
/* Add restrictive query on FK items if value(s) entered in non-table items    */
/* and/or if there are items which may contain nulls as valid values.  Code to */
/* restrict the query is added to the default where clause of the block.       */
BEGIN
  DECLARE
    block_id   Block := find_block('DCLTN_ITEMS');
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
    IF ( CG$SPSS7505_PROD_GLOBALS.DCLTN_ITEMS_WHERE = 'first_time') THEN
      CG$SPSS7505_PROD_GLOBALS.DCLTN_ITEMS_WHERE := get_block_property(block_id, DEFAULT_WHERE);
    END IF;
    def_where := CG$SPSS7505_PROD_GLOBALS.DCLTN_ITEMS_WHERE;

    sub_where := NULL;
    r_string := NAME_IN('DCLTN_ITEMS.L_MU_MSR_ARBC_NAME');
    IF (r_string IS NOT NULL) THEN
      BEGIN
        IF substr(r_string, 1,1) IN ('<','>','=') THEN
          sub_where := add_and( sub_where ) || '(MSR_ARBC_NAME '|| r_string || ')';
        ELSIF substr(r_string, 1,1) ='#' THEN
          sub_where := add_and( sub_where ) || '(MSR_ARBC_NAME '|| substr(r_string,2) || ')';
        ELSIF instr(r_string, '%') <> 0 THEN
          sub_where := add_and( sub_where ) || '(MSR_ARBC_NAME LIKE '''|| replace(r_string,'''','''''') || ''')';
        ELSE
          sub_where := add_and( sub_where ) || '(MSR_ARBC_NAME ='''|| replace(r_string,'''','''''') || ''')';
        END IF;
      END;
    END IF;
    IF (sub_where IS NOT NULL) THEN
      def_where := add_and( def_where ) || '((INV_MSR_UNIT) IN '||'(SELECT MSR_UNIT '||'FROM MEASURE_UNITS WHERE '|| sub_where || '))';
    END IF;

    sub_where := NULL;
    r_string := NAME_IN('DCLTN_ITEMS.L_CTRY_CRTY_ARBC_NAME');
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

#### DCLTN_ITEMS · KEY-HELP

- Level: Block · Owner: `DCLTN_ITEMS` · Execution hierarchy: default (Override) · Fire in query: true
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

#### XRAY_IMG_BLK · ON-ERROR

- Level: Block · Owner: `XRAY_IMG_BLK` · Execution hierarchy: default (Override)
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

    END IF;

    IF (err_type = 'FRM' AND
        err_code IN (41105, 41106) ) THEN
      IF (err_code = 41105) THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(35, 'Query of <p1> must be in context of <p2>', 'Xray Cntnr Inspcts','حاوية شحن' ), 'E', 'OFG', 35);
      Des$Form_errors.RAISE_FAILURE;
    ELSIF (err_code = 41106) THEN
      Des$Form_errors.PUSH(Des$Form_errors.MSGGETTEXT(36, 'Insert of <p1> must be in context of <p2>', 'Xray Cntnr Inspcts','حاوية شحن' ), 'E', 'OFG', 36);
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

#### XRAY_IMG_BLK · KEY-HELP

- Level: Block · Owner: `XRAY_IMG_BLK` · Execution hierarchy: default (Override) · Fire in query: true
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

#### XRAY_IMG_BLK · POST-QUERY

- Level: Block · Owner: `XRAY_IMG_BLK` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 3 total / 3 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): SHOW_IMAGE
- Library / DB package calls: –

```plsql
BEGIN
	SHOW_IMAGE();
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

#### VC.MFST_NBR3 · KEY-LISTVAL

- Level: Item · Owner: `VC.MFST_NBR3` · Execution hierarchy: default (Override)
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

#### VC.SHOW_VSL_MNFST · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `VC.SHOW_VSL_MNFST` · Execution hierarchy: default (Override)
- Lines: 11 total / 9 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): CALL_VSSL_MNFST_LOV
- Library / DB package calls: INTRFACE.MAKE_BLOCK_FULL_OPERATION

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
NULL;

BEGIN
	CALL_VSSL_MNFST_LOV(:PARAMETER.P_CURR_PORT_CD,1);
	IF :GLOBAL.MFST_NBR IS NOT NULL THEN
		INTRFACE.MAKE_BLOCK_FULL_OPERATION('VC',TRUE,FALSE,FALSE);
		:MFST_NBR3 	:=:GLOBAL.MFST_NBR;
		:MFST_DT3 	:=:GLOBAL.MFST_DT ;
	END IF;
END;
```

#### VC.MFST_DT3 · KEY-LISTVAL

- Level: Item · Owner: `VC.MFST_DT3` · Execution hierarchy: default (Override)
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

#### VC.MFST_DT3 · KEY-F4

- Level: Item · Owner: `VC.MFST_DT3` · Execution hierarchy: default (Override)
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

#### VC.MFST_DT3 · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `VC.MFST_DT3` · Execution hierarchy: default (Override)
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

#### VC.CNTNR_SEQ2 · KEY-LISTVAL

- Level: Item · Owner: `VC.CNTNR_SEQ2` · Execution hierarchy: default (Override)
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

#### VC.CNTNR_SEQ2 · KEY-NEXT-ITEM

- Level: Item · Owner: `VC.CNTNR_SEQ2` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 33 total / 23 active (non-blank, non-comment)
- Built-ins: EXECUTE_QUERY
- Program units (form): –
- Library / DB package calls: –

```plsql
BEGIN
	--KAMEL
	IF :PARAMETER.P_DCLTN_MODE=2 THEN
	IF :MFST_NBR3 IS NOT NULL AND :MFST_DT3 IS NOT NULL AND  :CNTNR_SEQ2 IS NOT NULL THEN
 	 	:PARAMETER.P_MFST_TYPE               := 2;
       	:PARAMETER.P_CNTNR_SEQ               := :CNTNR_SEQ2;
       	:PARAMETER.P_MFST_DT                 := :MFST_DT3;
	 	:PARAMETER.P_MFST_NBR			 := :MFST_NBR3;
	 	:GLOBAL.EXE_QUERY_NOW :=1;
	 	:GLOBAL.GET_DCLTN_ITEM_NOW :=1;
	 	--GO_BLOCK('VC');	--
	 	EXECUTE_QUERY(NO_VALIDATE);

	END IF;


	ELSE
	IF :MFST_NBR3 IS NOT NULL AND :MFST_DT3 IS NOT NULL AND  :CNTNR_SEQ2 IS NOT NULL THEN
 	 	:PARAMETER.P_MFST_TYPE               := 1;
       	:PARAMETER.P_CNTNR_SEQ               := :CNTNR_SEQ2;
       	:PARAMETER.P_MFST_DT                 := :MFST_DT3;
	 	:PARAMETER.P_MFST_NBR			 := :MFST_NBR3;
	 	:GLOBAL.EXE_QUERY_NOW :=1;
	 	:GLOBAL.GET_DCLTN_ITEM_NOW :=1;
	 	--GO_BLOCK('VC');	--
	 	EXECUTE_QUERY(NO_VALIDATE);

	END IF;

	END IF;
	--END

END;
```

#### VC.SHOW_CNTNR_LOV · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `VC.SHOW_CNTNR_LOV` · Execution hierarchy: default (Override)
- Lines: 19 total / 15 active (non-blank, non-comment)
- Built-ins: EXECUTE_QUERY, GO_BLOCK
- Program units (form): CALL_LOV_VSSL_CNTNRS
- Library / DB package calls: –

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
NULL;

BEGIN

	CALL_LOV_VSSL_CNTNRS ;
	IF :GLOBAL.CNTNR_SEQ IS NOT NULL THEN
		:CNTNR_SEQ2 := :GLOBAL.CNTNR_SEQ;
 	 	:PARAMETER.P_MFST_TYPE               := 1;
       	:PARAMETER.P_CNTNR_SEQ               := :CNTNR_SEQ2;
       	:PARAMETER.P_MFST_DT                 := :MFST_DT3;
	 	:PARAMETER.P_MFST_NBR			:= :MFST_NBR3;
	 	:GLOBAL.EXE_QUERY_NOW :=1;
	 	:GLOBAL.GET_DCLTN_ITEM_NOW :=1;
	 	GO_BLOCK('VC');
	 	EXECUTE_QUERY(NO_VALIDATE);

	END IF;
END;
```

#### VC.CNTNR_MRK · KEY-LISTVAL

- Level: Item · Owner: `VC.CNTNR_MRK` · Execution hierarchy: default (Override)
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

#### VC.CNTNR_MRK · KEY-NEXT-ITEM

- Level: Item · Owner: `VC.CNTNR_MRK` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 3 total / 3 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): CALL_LOV_XRAY_CNTNR
- Library / DB package calls: –

```plsql
BEGIN
	CALL_LOV_XRAY_CNTNR(:CNTNR_MRK);
END;
```

#### VC.SHOW_XRAY_CNTNR · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `VC.SHOW_XRAY_CNTNR` · Execution hierarchy: default (Override)
- Lines: 8 total / 4 active (non-blank, non-comment)
- Built-ins: –
- Program units (form): CALL_LOV_XRAY_CNTNR
- Library / DB package calls: –

```plsql
/* CGAP$OLES_SEQUENCE_BEFORE */
NULL;

BEGIN
CALL_LOV_XRAY_CNTNR(:VC.CNTNR_MRK);


END;
```

#### VC.L_CNTT_CNTNR_TYPE · KEY-LISTVAL

- Level: Item · Owner: `VC.L_CNTT_CNTNR_TYPE` · Execution hierarchy: default (Override)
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

#### VC.CNTNR_STATUS · KEY-LISTVAL

- Level: Item · Owner: `VC.CNTNR_STATUS` · Execution hierarchy: default (Override)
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

#### VC.PORT_CD3 · KEY-LISTVAL

- Level: Item · Owner: `VC.PORT_CD3` · Execution hierarchy: default (Override)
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

#### VC.CNTNR_TYPE_CD · KEY-LISTVAL

- Level: Item · Owner: `VC.CNTNR_TYPE_CD` · Execution hierarchy: default (Override)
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

#### VBI.BL_SEQ2 · KEY-LISTVAL

- Level: Item · Owner: `VBI.BL_SEQ2` · Execution hierarchy: default (Override)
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

#### VBI.L_VB_BL_NBR · KEY-LISTVAL

- Level: Item · Owner: `VBI.L_VB_BL_NBR` · Execution hierarchy: default (Override)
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

#### VBI.L_CTRY_CRTY_ARBC_NAME · KEY-LISTVAL

- Level: Item · Owner: `VBI.L_CTRY_CRTY_ARBC_NAME` · Execution hierarchy: default (Override)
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

#### VBI.L_FP_PORT_ENG_NAME · KEY-LISTVAL

- Level: Item · Owner: `VBI.L_FP_PORT_ENG_NAME` · Execution hierarchy: default (Override)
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

#### VBI.ITEM_SEQ2 · KEY-LISTVAL

- Level: Item · Owner: `VBI.ITEM_SEQ2` · Execution hierarchy: default (Override)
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

#### VBI.ITEM_GDS_DESC · KEY-LISTVAL

- Level: Item · Owner: `VBI.ITEM_GDS_DESC` · Execution hierarchy: default (Override)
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

#### VBI.PORT_CD2 · KEY-LISTVAL

- Level: Item · Owner: `VBI.PORT_CD2` · Execution hierarchy: default (Override)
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

#### VBI.MFST_TYPE2 · KEY-LISTVAL

- Level: Item · Owner: `VBI.MFST_TYPE2` · Execution hierarchy: default (Override)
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

#### VBI.MFST_NBR2 · KEY-LISTVAL

- Level: Item · Owner: `VBI.MFST_NBR2` · Execution hierarchy: default (Override)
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

#### VBI.CNTNR_SEQ · KEY-LISTVAL

- Level: Item · Owner: `VBI.CNTNR_SEQ` · Execution hierarchy: default (Override)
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

#### VBI.L_VB_CTRY_CD · KEY-LISTVAL

- Level: Item · Owner: `VBI.L_VB_CTRY_CD` · Execution hierarchy: default (Override)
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

#### SEA_DLVY_ITEMS.DO_NBR2 · KEY-LISTVAL

- Level: Item · Owner: `SEA_DLVY_ITEMS.DO_NBR2` · Execution hierarchy: default (Override)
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

#### SEA_DLVY_ITEMS.DO_ISS_DT2 · KEY-LISTVAL

- Level: Item · Owner: `SEA_DLVY_ITEMS.DO_ISS_DT2` · Execution hierarchy: default (Override)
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

#### SEA_DLVY_ITEMS.DO_ISS_DT2 · KEY-F4

- Level: Item · Owner: `SEA_DLVY_ITEMS.DO_ISS_DT2` · Execution hierarchy: default (Override)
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

#### SEA_DLVY_ITEMS.DO_ISS_DT2 · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `SEA_DLVY_ITEMS.DO_ISS_DT2` · Execution hierarchy: default (Override)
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

#### SEA_DLVY_ITEMS.SDO_DCLTN_ISN · KEY-LISTVAL

- Level: Item · Owner: `SEA_DLVY_ITEMS.SDO_DCLTN_ISN` · Execution hierarchy: default (Override)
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

#### SEA_DLVY_ITEMS.L_IMP_ARBC_IMPR_NAME · KEY-LISTVAL

- Level: Item · Owner: `SEA_DLVY_ITEMS.L_IMP_ARBC_IMPR_NAME` · Execution hierarchy: default (Override)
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

#### SEA_DLVY_ITEMS.DCLTN_NBR · KEY-LISTVAL

- Level: Item · Owner: `SEA_DLVY_ITEMS.DCLTN_NBR` · Execution hierarchy: default (Override)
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

#### SEA_DLVY_ITEMS.DCLTN_DT · KEY-LISTVAL

- Level: Item · Owner: `SEA_DLVY_ITEMS.DCLTN_DT` · Execution hierarchy: default (Override)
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

#### SEA_DLVY_ITEMS.DCLTN_DT · KEY-F4

- Level: Item · Owner: `SEA_DLVY_ITEMS.DCLTN_DT` · Execution hierarchy: default (Override)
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

#### SEA_DLVY_ITEMS.DCLTN_DT · WHEN-VALIDATE-ITEM

- Level: Item · Owner: `SEA_DLVY_ITEMS.DCLTN_DT` · Execution hierarchy: default (Override)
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

#### SEA_DLVY_ITEMS.L_DCLTN_ST_DCLTN_STA_DESC · KEY-LISTVAL

- Level: Item · Owner: `SEA_DLVY_ITEMS.L_DCLTN_ST_DCLTN_STA_DESC` · Execution hierarchy: default (Override)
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

#### SEA_DLVY_ITEMS.DCLTN_TYPE_CD · KEY-LISTVAL

- Level: Item · Owner: `SEA_DLVY_ITEMS.DCLTN_TYPE_CD` · Execution hierarchy: default (Override)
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

#### SEA_DLVY_ITEMS.ITEM_SEQ · KEY-LISTVAL

- Level: Item · Owner: `SEA_DLVY_ITEMS.ITEM_SEQ` · Execution hierarchy: default (Override)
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

#### SEA_DLVY_ITEMS.MFST_NBR · KEY-LISTVAL

- Level: Item · Owner: `SEA_DLVY_ITEMS.MFST_NBR` · Execution hierarchy: default (Override)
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

#### SEA_DLVY_ITEMS.PORT_CD · KEY-LISTVAL

- Level: Item · Owner: `SEA_DLVY_ITEMS.PORT_CD` · Execution hierarchy: default (Override)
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

#### SEA_DLVY_ITEMS.DCLTN_STA_CD · KEY-LISTVAL

- Level: Item · Owner: `SEA_DLVY_ITEMS.DCLTN_STA_CD` · Execution hierarchy: default (Override)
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

#### SEA_DLVY_ITEMS.DCLTN_IMPR_NBR · KEY-LISTVAL

- Level: Item · Owner: `SEA_DLVY_ITEMS.DCLTN_IMPR_NBR` · Execution hierarchy: default (Override)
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

#### SEA_DLVY_ITEMS.PRCSD_ITEM_SEQ · KEY-LISTVAL

- Level: Item · Owner: `SEA_DLVY_ITEMS.PRCSD_ITEM_SEQ` · Execution hierarchy: default (Override)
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

#### SEA_DLVY_ITEMS.SHPG_AGNT_NBR · KEY-LISTVAL

- Level: Item · Owner: `SEA_DLVY_ITEMS.SHPG_AGNT_NBR` · Execution hierarchy: default (Override)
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

#### SEA_DLVY_ITEMS.MFST_TYPE · KEY-LISTVAL

- Level: Item · Owner: `SEA_DLVY_ITEMS.MFST_TYPE` · Execution hierarchy: default (Override)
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

#### SEA_DLVY_ITEMS.MFST_PORT_CD · KEY-LISTVAL

- Level: Item · Owner: `SEA_DLVY_ITEMS.MFST_PORT_CD` · Execution hierarchy: default (Override)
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

#### SEA_DLVY_ITEMS.BL_SEQ · KEY-LISTVAL

- Level: Item · Owner: `SEA_DLVY_ITEMS.BL_SEQ` · Execution hierarchy: default (Override)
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

#### SEA_DLVY_ITEMS.DLVRD_QTY · KEY-LISTVAL

- Level: Item · Owner: `SEA_DLVY_ITEMS.DLVRD_QTY` · Execution hierarchy: default (Override)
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

#### SEA_DLVY_ITEMS.DLVRD_WT · KEY-LISTVAL

- Level: Item · Owner: `SEA_DLVY_ITEMS.DLVRD_WT` · Execution hierarchy: default (Override)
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

#### E_VSSL_BL_ITEMS.MFST_TYPE2 · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `E_VSSL_BL_ITEMS.MFST_TYPE2` · Execution hierarchy: default (Override) · Fire in query: true
- Lines: 6 total / 4 active (non-blank, non-comment)
- Built-ins: DO_KEY, GO_ITEM
- Program units (form): –
- Library / DB package calls: –

```plsql
/* CGLY$WHEN_BUTTON_PRESSED */
/* Replicate default menu functionality */
BEGIN
  go_item('E_VSSL_BL_ITEMS.MFST_TYPE');
  do_key('List_values');
END;
```

#### E_VSSL_BL_ITEMS.FRGN_PORT_CD · KEY-LISTVAL

- Level: Item · Owner: `E_VSSL_BL_ITEMS.FRGN_PORT_CD` · Execution hierarchy: default (Override)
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

#### E_VSSL_BL_ITEMS.FRGN_PORT_TYPE_CD · KEY-LISTVAL

- Level: Item · Owner: `E_VSSL_BL_ITEMS.FRGN_PORT_TYPE_CD` · Execution hierarchy: default (Override)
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

#### DCLTN_ITEMS.PORT_CD · KEY-LISTVAL

- Level: Item · Owner: `DCLTN_ITEMS.PORT_CD` · Execution hierarchy: default (Override)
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

#### DCLTN_ITEMS.ITEM_ISN · KEY-LISTVAL

- Level: Item · Owner: `DCLTN_ITEMS.ITEM_ISN` · Execution hierarchy: default (Override)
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

#### DCLTN_ITEMS.DCLTN_ISN · KEY-LISTVAL

- Level: Item · Owner: `DCLTN_ITEMS.DCLTN_ISN` · Execution hierarchy: default (Override)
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

#### DCLTN_ITEMS.ITEM_SEQ · KEY-LISTVAL

- Level: Item · Owner: `DCLTN_ITEMS.ITEM_SEQ` · Execution hierarchy: default (Override)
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

#### DCLTN_ITEMS.ITEM_DESC · KEY-LISTVAL

- Level: Item · Owner: `DCLTN_ITEMS.ITEM_DESC` · Execution hierarchy: default (Override)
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

#### DCLTN_ITEMS.L_CTRY_CRTY_ARBC_NAME · KEY-LISTVAL

- Level: Item · Owner: `DCLTN_ITEMS.L_CTRY_CRTY_ARBC_NAME` · Execution hierarchy: default (Override)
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

#### DCLTN_ITEMS.INV_MSR_UNIT · KEY-LISTVAL

- Level: Item · Owner: `DCLTN_ITEMS.INV_MSR_UNIT` · Execution hierarchy: default (Override)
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

#### DCLTN_ITEMS.INV_QTY · KEY-LISTVAL

- Level: Item · Owner: `DCLTN_ITEMS.INV_QTY` · Execution hierarchy: default (Override)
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

#### DCLTN_ITEMS.L_MU_MSR_ARBC_NAME · KEY-LISTVAL

- Level: Item · Owner: `DCLTN_ITEMS.L_MU_MSR_ARBC_NAME` · Execution hierarchy: default (Override)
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

#### DCLTN_ITEMS.FINAL_TARIFF_CD · KEY-LISTVAL

- Level: Item · Owner: `DCLTN_ITEMS.FINAL_TARIFF_CD` · Execution hierarchy: default (Override)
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

#### DCLTN_ITEMS.CTRY_CD · KEY-LISTVAL

- Level: Item · Owner: `DCLTN_ITEMS.CTRY_CD` · Execution hierarchy: default (Override)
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

#### XRAY_IMG_BLK.PORT_CD · KEY-LISTVAL

- Level: Item · Owner: `XRAY_IMG_BLK.PORT_CD` · Execution hierarchy: default (Override)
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

#### XRAY_IMG_BLK.MFST_NBR · KEY-LISTVAL

- Level: Item · Owner: `XRAY_IMG_BLK.MFST_NBR` · Execution hierarchy: default (Override)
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

#### XRAY_IMG_BLK.CNTNR_SEQ · KEY-LISTVAL

- Level: Item · Owner: `XRAY_IMG_BLK.CNTNR_SEQ` · Execution hierarchy: default (Override)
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

#### XRAY_IMG_BLK.XRAY_SCAN_ID · KEY-LISTVAL

- Level: Item · Owner: `XRAY_IMG_BLK.XRAY_SCAN_ID` · Execution hierarchy: default (Override)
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

#### XRAY_IMG_BLK.XRAY_IMAGE_FILE_NAME · KEY-LISTVAL

- Level: Item · Owner: `XRAY_IMG_BLK.XRAY_IMAGE_FILE_NAME` · Execution hierarchy: default (Override)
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

#### XRAY_IMG_BLK.SHOW_PIC · WHEN-BUTTON-PRESSED

- Level: Item · Owner: `XRAY_IMG_BLK.SHOW_PIC` · Execution hierarchy: default (Override) · Fire in query: false
- Lines: 30 total / 30 active (non-blank, non-comment)
- Built-ins: ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, ID_NULL, RAISE FORM_TRIGGER_FAILURE
- Program units (form): –
- Library / DB package calls: STR.DISPALERT

```plsql
declare
	pl_name      VARCHAR2(100) := 'TMPLT_MOD_CALL';
	pl_id					ParamList 	;
	RET					NUMBER;
begin
    pl_id := Get_Parameter_List(pl_name);
    IF NOT Id_Null(pl_id) THEN
    		Destroy_Parameter_List(pl_id);
    END IF;
		pl_id := Create_Parameter_List(pl_name);
		IF Id_Null(pl_id) THEN
			ret := Str.Dispalert('Error creating parameter list '||pl_name, 'SYSTEM_ERROR');
		  	RAISE Form_Trigger_Failure;
		END IF;
		IF NOT Id_Null(pl_id) THEN
			Add_Parameter(pl_id,'P_CURR_PORT_CD',TEXT_PARAMETER, :VC.PORT_CD3);
			Add_Parameter(pl_id,'P_MFST_TYPE',TEXT_PARAMETER, :VC.MFST_TYPE3);
			Add_Parameter(pl_id,'p_CNTNR_SEQ',TEXT_PARAMETER, :VC.CNTNR_SEQ2);
			Add_Parameter(pl_id,'p_MFST_DT',TEXT_PARAMETER, :VC.MFST_DT3);
			Add_Parameter(pl_id,'p_MFST_NBR',TEXT_PARAMETER, :VC.MFST_NBR3);
			CALL_FORM('D:\Prod\SEA_SHPMT\FMX\SPSS7506.fmx',
              	no_hide,
              	no_replace,
              	no_query_only,
              	pl_id);
		ELSE
			RET := Str.DispAlert('Parameter list '||pl_name||' NOT EXIST! INTERNAL ERROR','INFORMATION');
			RAISE Form_Trigger_Failure;
		END IF;
end;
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
| CGDV$E_VSSL_BL_ITEMS_MFST_TYPE | Valid values for نوع المانفيست | CGDV$MFST_TYPES | RV_LOW_VALUE → E_VSSL_BL_ITEMS.MFST_TYPE | E_VSSL_BL_ITEMS.MFST_TYPE | not in XML (item property `ValidateFromList` absent → default/OLB) | default/OLB |
| CGFK$DCLTN_ITEMS_L_CTRY_CRTY_A | Valid values for  بــــلد المنشأ | CGFK$DCLTN_ITEMS_L_CTRY_CRTY_A | L_CTRY_CRTY_ARBC_NAME → DCLTN_ITEMS.L_CTRY_CRTY_ARBC_NAME | DCLTN_ITEMS.L_CTRY_CRTY_ARBC_NAME | not in XML (item property `ValidateFromList` absent → default/OLB) | default/OLB |
| CGFK$DCLTN_ITEMS_L_MU_MSR_ARBC | Valid values for  وحدة | CGFK$DCLTN_ITEMS_L_MU_MSR_ARBC | INV_MSR_UNIT → DCLTN_ITEMS.INV_MSR_UNIT; L_MU_MSR_ARBC_NAME → DCLTN_ITEMS.L_MU_MSR_ARBC_NAME | DCLTN_ITEMS.L_MU_MSR_ARBC_NAME | not in XML (item property `ValidateFromList` absent → default/OLB) | default/OLB |
| CGFK$SEA_DLVY_ITEMS_SDO_DCLTN_ | Valid values for مبدئي البيان | CGFK$SEA_DLVY_ITEMS_SDO_DCLTN_ | DO_NBR2 → SEA_DLVY_ITEMS.DO_NBR2; DO_ISS_DT2 → SEA_DLVY_ITEMS.DO_ISS_DT2; SDO_DCLTN_ISN → SEA_DLVY_ITEMS.SDO_DCLTN_ISN; L_IMP_ARBC_IMPR_NAME → SEA_DLVY_ITEMS.L_IMP_ARBC_IMPR_NAME; DCLTN_NBR → SEA_DLVY_ITEMS.DCLTN_NBR; DCLTN_DT → SEA_DLVY_ITEMS.DCLTN_DT; L_DCLTN_ST_DCLTN_STA_DESC → SEA_DLVY_ITEMS.L_DCLTN_ST_DCLTN_STA_DESC; DCLTN_TYPE_CD → SEA_DLVY_ITEMS.DCLTN_TYPE_CD | SEA_DLVY_ITEMS.SDO_DCLTN_ISN | not in XML (item property `ValidateFromList` absent → default/OLB) | default/OLB |
| CGFK$VBI_L_VB_BL_NBR | Valid values for رقم البوليصة | CGFK$VBI_L_VB_BL_NBR | BL_SEQ2 → VBI.BL_SEQ2; L_VB_BL_NBR → VBI.L_VB_BL_NBR; L_CTRY_CRTY_ARBC_NAME → VBI.L_CTRY_CRTY_ARBC_NAME; L_FP_PORT_ENG_NAME → VBI.L_FP_PORT_ENG_NAME | VBI.L_VB_BL_NBR | not in XML (item property `ValidateFromList` absent → default/OLB) | default/OLB |
| CGFK$VC_L_CNTT_CNTNR_TYPE | Valid values for نوع الحاوية | CGFK$VC_L_CNTT_CNTNR_TYPE | L_CNTT_CNTNR_TYPE → VC.L_CNTT_CNTNR_TYPE | VC.L_CNTT_CNTNR_TYPE | not in XML (item property `ValidateFromList` absent → default/OLB) | default/OLB |
| CGFK$VC_MFST_NBR3 | Valid values for المانفيست | CGFK$VC_MFST_NBR3 | MFST_NBR3 → VC.MFST_NBR3 | VC.MFST_NBR3 | not in XML (item property `ValidateFromList` absent → default/OLB) | default/OLB |
| CGDV$SEA_DLVY_ITEMS_MFST_TYPE | Valid values for نوع المانفيست | CGDV$MFST_TYPES | RV_LOW_VALUE → SEA_DLVY_ITEMS.MFST_TYPE | SEA_DLVY_ITEMS.MFST_TYPE | not in XML (item property `ValidateFromList` absent → default/OLB) | default/OLB |
| CGDV$VBI_MFST_TYPE2 | Valid values for نوع المانفيست | CGDV$MFST_TYPES | RV_LOW_VALUE → VBI.MFST_TYPE2 | VBI.MFST_TYPE2 | not in XML (item property `ValidateFromList` absent → default/OLB) | default/OLB |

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
- Static values: {"Index": "1", "Value": "CG$M_TAB_1_PAGE_1"}; {"Index": "2", "Value": "CG$M_TAB_1_PAGE_2"}; {"Index": "1", "Value": "CG$M_TAB_1"}; {"Index": "2", "Value": "CG$M_TAB_1"}; {"Index": "1", "Value": "CG$PAGE_1"}; {"Index": "2", "Value": "CG$PAGE_1"}; {"Index": "1", "Value": "CGSO$WINDOW_1"}; {"Index": "2", "Value": "CGSO$WINDOW_1"}; {"Index": "1", "Value": ""}; {"Index": "2", "Value": ""}; {"Index": "1", "Value": "VBI,SEA_DLVY_ITEMS"}; {"Index": "2", "Value": "E_VSSL_BL_ITEMS"}; {"Index": "3", "Value": "VBI"}; {"Index": "1", "Value": "VBI.BL_SEQ2"}; {"Index": "2", "Value": "E_VSSL_BL_ITEMS.L_DCLTN_DCLTN_NBR"}; {"Index": "1", "Value": ""}; {"Index": "2", "Value": ""}


#### CGFK$DCLTN_ITEMS_L_CTRY_CRTY_A
- Type: Query · Attached to LOV: yes
- Columns: L_CTRY_CRTY_ARBC_NAME (50)

```sql
SELECT L_CTRY.CRTY_ARBC_NAME  L_CTRY_CRTY_ARBC_NAME  /* CG$FK */
      ,L_CTRY.CTRY_CD  CTRY_CD
FROM   COUNTRIES L_CTRY
```


#### CGFK$DCLTN_ITEMS_L_MU_MSR_ARBC
- Type: Query · Attached to LOV: yes
- Columns: INV_MSR_UNIT Number(3), L_MU_MSR_ARBC_NAME (20)

```sql
SELECT L_MU.MSR_UNIT  INV_MSR_UNIT  /* CG$FK */
      ,L_MU.MSR_ARBC_NAME  L_MU_MSR_ARBC_NAME
FROM   MEASURE_UNITS L_MU
```


#### CGFK$SEA_DLVY_ITEMS_SDO_DCLTN_
- Type: Query · Attached to LOV: yes
- Columns: DO_NBR2 Number(10), DO_ISS_DT2 Date(0), SDO_DCLTN_ISN Number(10), L_IMP_ARBC_IMPR_NAME (200), DCLTN_NBR Number(10), DCLTN_DT Date(0), L_DCLTN_ST_DCLTN_STA_DESC (100), DCLTN_TYPE_CD Number(2)

```sql
SELECT SDO.DO_NBR  DO_NBR2  /* CG$FK */
      ,SDO.DO_ISS_DT  DO_ISS_DT2
      ,SDO.DCLTN_ISN  SDO_DCLTN_ISN
      ,L_IMP.ARBC_IMPR_NAME  L_IMP_ARBC_IMPR_NAME
      ,DCLTN.DCLTN_NBR  DCLTN_NBR
      ,DCLTN.DCLTN_DT  DCLTN_DT
      ,L_DCLTN_ST.DCLTN_STA_DESC  L_DCLTN_ST_DCLTN_STA_DESC
      ,DCLTN.DCLTN_TYPE_CD  DCLTN_TYPE_CD
      ,SDO.PORT_CD  PORT_CD
      ,DCLTN.DCLTN_STA_CD  DCLTN_STA_CD
      ,DCLTN.IMPR_NBR  DCLTN_IMPR_NBR
      ,SDO.SHPG_AGNT_NBR  SHPG_AGNT_NBR
FROM   SEA_DLVY_ORDERS SDO
      ,DECLARATIONS DCLTN
      ,IMPORTERS L_IMP
      ,DCLTN_STATUS L_DCLTN_ST
WHERE  DCLTN.PORT_CD (+) = SDO.PORT_CD
AND    DCLTN.DCLTN_ISN (+) = SDO.DCLTN_ISN
AND    L_IMP.PORT_CD (+) = DCLTN.PORT_CD
AND    L_IMP.IMPR_NBR (+) = DCLTN.AGENT_NBR
AND    L_DCLTN_ST.DCLTN_STA_CD (+) = DCLTN.DCLTN_STA_CD
AND    L_DCLTN_ST.DCLTN_TYPE_CD (+) = DCLTN.DCLTN_TYPE_CD
```


#### CGFK$VBI_L_VB_BL_NBR
- Type: Query · Attached to LOV: yes
- Columns: BL_SEQ2 Number(8), L_VB_BL_NBR (25), L_CTRY_CRTY_ARBC_NAME (50), L_FP_PORT_ENG_NAME (40)

```sql
SELECT L_VB.BL_SEQ  BL_SEQ2  /* CG$FK */
      ,L_VB.BL_NBR  L_VB_BL_NBR
      ,L_CTRY.CRTY_ARBC_NAME  L_CTRY_CRTY_ARBC_NAME
      ,L_FP.PORT_ENG_NAME  L_FP_PORT_ENG_NAME
      ,L_VB.PORT_CD  PORT_CD2
      ,L_VB.MFST_TYPE  MFST_TYPE2
      ,L_VB.MFST_NBR  MFST_NBR2
      ,L_VB.MFST_DT  MFST_DT2
      ,L_VB.CTRY_CD  L_VB_CTRY_CD
      ,L_VB.FRGN_PORT_TYPE_CD  L_VB_FRGN_PORT_TYPE_CD
      ,L_VB.FRGN_PORT_CD  L_VB_FRGN_PORT_CD
FROM   VSSL_BLS L_VB
      ,FORIEGN_PORTS L_FP
      ,COUNTRIES L_CTRY
WHERE  L_FP.PORT_CD = L_VB.FRGN_PORT_CD
AND    L_FP.CTRY_CD = L_VB.CTRY_CD
AND    L_FP.PORT_TYPE_CD = L_VB.FRGN_PORT_TYPE_CD
AND    L_CTRY.CTRY_CD = L_FP.CTRY_CD
AND    L_VB.PORT_CD = :VBI.PORT_CD2
AND    L_VB.MFST_TYPE = :VBI.MFST_TYPE2
AND    L_VB.MFST_NBR = :VBI.MFST_NBR2
AND    L_VB.MFST_DT = :VBI.MFST_DT2
```


#### CGFK$VC_L_CNTT_CNTNR_TYPE
- Type: Query · Attached to LOV: yes
- Columns: L_CNTT_CNTNR_TYPE (40)

```sql
SELECT L_CNTT.CNTNR_TYPE  L_CNTT_CNTNR_TYPE  /* CG$FK */
      ,L_CNTT.CNTNR_TYPE_CD  CNTNR_TYPE_CD
FROM   CNTNR_TYPES L_CNTT
```


#### CGFK$VC_MFST_NBR3
- Type: Query · Attached to LOV: yes
- Columns: MFST_NBR3 Number(6)

```sql
SELECT MFST_NBR  MFST_NBR3  /* CG$FK */
      ,MFST_DT  MFST_DT3
      ,PORT_CD  PORT_CD3
      ,MFST_TYPE  MFST_TYPE3
FROM   VSSL_MFSTS
```



## 8. Canvases & Windows

| Canvas | Type | Window | Size (W×H) | Viewport | Tab pages | Items shown | Subclassed from |
|---|---|---|---|---|---|---|---|
| LSIDE | Content (default) / OLB | default/OLB | – | – | – | 0: – | CIC_OLB.olb:LSIDE |
| EDI_MSG | Content (default) / OLB | default/OLB | – | – | – | 0: – | CIC_OLB.olb:EDI_MSG |
| TITLE | Content (default) / OLB | default/OLB | – | – | – | 0: – | CIC_OLB.olb:TITLE |
| TOOLBAR | Content (default) / OLB | default/OLB | – | – | – | 0: – | CIC_OLB.olb:TOOLBAR |
| CG$PAGE_1 | Content (default) / OLB | CGSO$WINDOW_1 | – | 0×9400 | – | 21: MFST_NBR3, SHOW_VSL_MNFST, MFST_DT3, CNTNR_SEQ2, SHOW_CNTNR_LOV, CNTNR_MRK, SHOW_XRAY_CNTNR, L_CNTT_CNTNR_TYPE, CNTNR_STATUS, ITEM_SEQ, ITEM_DESC, L_CTRY_CRTY_ARBC_NAME, INV_QTY, L_MU_MSR_ARBC_NAME, DUTY_TYPE, CIF_COST, FINAL_TARIFF_CD, XRAY_SCAN_ID, XRAY_IMAGE_FILE_NAME, SHOW_PIC, XRAY_IMAGE | cic_olb.olb:CGSO$CANVAS |
| CG$M_TAB_1 | Content (default) / OLB | default/OLB | 8583×1621 | 8583×1621 | CG$M_TAB_1_PAGE_1, CG$M_TAB_1_PAGE_2 | 22: BL_SEQ2, L_VB_BL_NBR, L_CTRY_CRTY_ARBC_NAME, L_FP_PORT_ENG_NAME, ITEM_SEQ2, ITEM_GDS_DESC, DO_NBR2, DO_ISS_DT2, SDO_DCLTN_ISN, L_IMP_ARBC_IMPR_NAME, DCLTN_NBR, DCLTN_DT, L_DCLTN_ST_DCLTN_STA_DESC, L_DCLTN_DCLTN_NBR, L_DCLTN_DCLTN_DT, L_DCLTN_ST_DCLTN_STA_DESC, BL_SEQ, BL_NBR, ITEM_SEQ, ITEM_GDS_DESC, L_FP_PORT_ARBC_NAME, L_CTRY_CRTY_ARBC_NAME | cic_olb.olb:CGSO$CANVAS_TAB |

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
| CG$M_TAB_1 | CG_BOILERPLATE_GROUP | Group | – |
| CG$M_TAB_1 | CG_RECT_1 | not in XML (OLB sub-object) | CIC_OLB.olb:CG_RECT |
| CG$M_TAB_1 | GRAPHIC375 | Group | – |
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
| 16 | CGDV$POPULATE_DYNAMIC_LISTS | Procedure | 34 / 29 | PU CG$WHEN_NEW_FORM_INSTANCE | CREATE_GROUP_FROM_QUERY, DELETE_GROUP, POPULATE_GROUP, POPULATE_LIST | – | – |
| 17 | CGFK$QRY_VC_VC_CT_FK | Procedure | 22 / 20 | VC.POST-QUERY | – | – | – |
| 18 | CG$SPSS7505_PROD_GLOBALS | Package Spec | 7 / 6 | DCLTN_ITEMS.POST-QUERY, DCLTN_ITEMS.PRE-QUERY, E_VSSL_BL_ITEMS.POST-QUERY, E_VSSL_BL_ITEMS.PRE-QUERY, VBI.POST-QUERY, VBI.PRE-QUERY, VC.POST-QUERY, VC.PRE-QUERY | – | – | – |
| 19 | CGFK$QRY_VBI_VBI_VB_FK | Procedure | 53 / 51 | VBI.POST-QUERY | – | – | L_FP.CTRY_CD |
| 20 | CGFK$QRY_SEA_DLVY_ITEMS_SDI_SD | Procedure | 62 / 60 | SEA_DLVY_ITEMS.POST-QUERY | – | – | DCLTN.DCLTN_ISN, DCLTN.DCLTN_TYPE_CD, DCLTN.PORT_CD, L_DCLTN_ST.DCLTN_STA_CD, L_DCLTN_ST.DCLTN_TYPE_CD, L_IMP.IMPR_NBR, L_IMP.PORT_CD |
| 21 | CGFK$QRY_E_VSSL_BL_ITEMS_VBI_V | Procedure | 74 / 72 | E_VSSL_BL_ITEMS.POST-QUERY | – | – | L_CTRY.CTRY_CD, L_DCLTN.DCLTN_ISN, L_DCLTN.PORT_CD, L_DCLTN_ST.DCLTN_STA_CD, L_DCLTN_ST.DCLTN_TYPE_CD, L_FP.CTRY_CD, L_FP.PORT_CD, L_FP.PORT_TYPE_CD |
| 22 | CGFK$QRY_DCLTN_ITEMS_DCLTN_IT_ | Procedure | 22 / 20 | DCLTN_ITEMS.POST-QUERY | – | – | – |
| 23 | CGFK$QRY_DCLTN_ITEMS_DCLTN_2 | Procedure | 22 / 20 | DCLTN_ITEMS.POST-QUERY | – | – | – |
| 24 | CGTE$CHECK_CONSTRAINT_VIO | Function | 31 / 23 | DCLTN_ITEMS.ON-ERROR, E_VSSL_BL_ITEMS.ON-ERROR, SEA_DLVY_ITEMS.ON-ERROR, VBI.ON-ERROR, VC.ON-ERROR, XRAY_IMG_BLK.ON-ERROR | – | – | CGTE$STRIP_CONSTRAINT, CGTE$STRIP_FIRST_ERROR, DES$FORM_ERRORS.PUSH |
| 25 | CGLY$DISPLAY_CANVASES | Procedure | 25 / 23 | PU CGLY$CANVAS_MANAGEMENT | GET_VIEW_PROPERTY | CGLY$RAISE_CANVAS | – |
| 26 | CGLY$GET_RELATED_CANVASES | Procedure | 16 / 13 | FORM.WHEN-NEW-BLOCK-INSTANCE, PU CGLY$CANVAS_MANAGEMENT | GET_VIEW_PROPERTY | – | – |
| 27 | CGLY$RAISE_CANVAS | Procedure | 10 / 8 | PU CGLY$DISPLAY_CANVASES | SET_VIEW_PROPERTY | – | – |
| 28 | CGLY$CANVAS_MANAGEMENT | Procedure | 20 / 18 | FORM.WHEN-NEW-BLOCK-INSTANCE, PU CG$WHEN_NEW_FORM_INSTANCE | GET_ITEM_PROPERTY, GET_VIEW_PROPERTY, SET_WINDOW_PROPERTY | CGLY$DISPLAY_CANVASES, CGLY$GET_RELATED_CANVASES | – |
| 29 | CGBS$TOGGLE | Procedure | 24 / 15 | FORM.KEY-MENU | – | CGBS$MESSAGE_QUERY_MODE, CGBS$SET_QUERY_MODE | CGBS$.COORD_VISIBLE_BLKS, CGBS$.SET_RELATIONS |
| 30 | CGBS$SET_QUERY_MODE | Procedure | 7 / 5 | PU CG$WHEN_NEW_FORM_INSTANCE, PU CGBS$TOGGLE | – | – | – |
| 31 | CGBS$MESSAGE_QUERY_MODE | Procedure | 11 / 9 | PU CGBS$TOGGLE | – | – | DES$FORM_ERRORS.PUSH |
| 32 | SHOW_IMAGE | Procedure | 21 / 16 | XRAY_IMG_BLK.POST-QUERY | FORM_SUCCESS, READ_IMAGE_FILE, SET_BLOCK_PROPERTY | – | GNRL.GET_CUSTOMS_SETTING, STR.DISPALERT |
| 33 | GET_ORG_DCLTN_STATUS | Function | 42 / 33 | SEA_DLVY_ITEMS.POST-QUERY | – | – | – |
| 34 | GET_DCLTN_STATUS_DESC | Function | 12 / 11 | SEA_DLVY_ITEMS.POST-QUERY | – | – | – |
| 35 | GET_CNTNR_STATUS | Function | 43 / 39 | VC.POST-QUERY | – | – | – |
| 36 | EXEC_FUNS | Procedure | 13 / 10 | PU EXECUTE_FUNCTION | – | CALL_SPSS7505F1, CALL_SPSS7505F2 | – |
| 37 | CALL_VSSL_MNFST_LOV | Procedure | 26 / 26 | VC.SHOW_VSL_MNFST.WHEN-BUTTON-PRESSED | ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, ID_NULL, RAISE FORM_TRIGGER_FAILURE | – | STR.DISPALERT |
| 38 | CALL_SPSS7505F2 | Procedure | 92 / 20 | PU EXEC_FUNS | ADD_PARAMETER, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, ID_NULL | – | – |
| 39 | CALL_SPSS7505F1 | Procedure | 96 / 22 | PU EXEC_FUNS | ADD_PARAMETER, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, ID_NULL | – | – |
| 40 | CALL_LOV_XRAY_CNTNR | Procedure | 55 / 44 | FORM.WHEN-NEW-FORM-INSTANCE, VC.CNTNR_MRK.KEY-NEXT-ITEM, VC.SHOW_XRAY_CNTNR.WHEN-BUTTON-PRESSED | ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, EXECUTE_QUERY, GET_PARAMETER_LIST, GO_BLOCK, ID_NULL, RAISE FORM_TRIGGER_FAILURE | – | STR.DISPALERT |
| 41 | CALL_LOV_VSSL_CNTNRS | Procedure | 36 / 30 | VC.SHOW_CNTNR_LOV.WHEN-BUTTON-PRESSED | ADD_PARAMETER, CALL_FORM, CREATE_PARAMETER_LIST, DESTROY_PARAMETER_LIST, GET_PARAMETER_LIST, ID_NULL, RAISE FORM_TRIGGER_FAILURE | – | STR.DISPALERT |
| 42 | ADJ_FUNS | Procedure | 6 / 6 | FORM.KEY-F9, TOOLBAR.FUN_BUT.WHEN-MOUSE-DOWN | – | – | TMPLT.DISABLE_ALL_FUNS, TMPLT.ENABLE_FUN |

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
    'SELECT RV_LOW_VALUE, RV_LOW_VALUE '||
    'FROM   CG_REF_CODES '||
    'WHERE  RV_DOMAIN = ''MFST_TYPES'' '||
    'ORDER BY  2');
  temp := populate_group(rg_id);
  populate_list('VC.MFST_TYPE3', rg_id);
  delete_group(rg_id);

  rg_id := create_group_from_query('CGDV$DLRG',
    'SELECT RV_MEANING, RV_LOW_VALUE '||
    'FROM   CG_REF_CODES '||
    'WHERE  RV_DOMAIN = ''DUTY_TYPE'' '||
    'ORDER BY  2');
  temp := populate_group(rg_id);
  populate_list('DCLTN_ITEMS.DUTY_TYPE', rg_id);
  delete_group(rg_id);

  rg_id := create_group_from_query('CGDV$DLRG',
    'SELECT RV_LOW_VALUE, RV_LOW_VALUE '||
    'FROM   CG_REF_CODES '||
    'WHERE  RV_DOMAIN = ''MFST_TYPES'' '||
    'ORDER BY  2');
  temp := populate_group(rg_id);
  populate_list('XRAY_IMG_BLK.MFST_TYPE', rg_id);
  delete_group(rg_id);

END;
```

### PU CGFK$QRY_VC_VC_CT_FK (Procedure, 22 lines)

```plsql
/* CGFK$QRY_VC_VC_CT_FK */
PROCEDURE CGFK$QRY_VC_VC_CT_FK(
   P_L_CNTT_CNTNR_TYPE IN OUT VARCHAR2      /* Value in Item :VC.L_CNTT_CNTNR_TYPE. */
  ,P_CNTNR_TYPE_CD     IN     NUMBER  ) IS  /* Value in Item :VC.CNTNR_TYPE_CD.     */
/* Query foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT L_CNTT.CNTNR_TYPE
      FROM   CNTNR_TYPES L_CNTT
      WHERE  L_CNTT.CNTNR_TYPE_CD = P_CNTNR_TYPE_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_L_CNTT_CNTNR_TYPE;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CG$SPSS7505_PROD_GLOBALS (Package Spec, 7 lines)

```plsql
/* CG$SPSS7505_PROD_GLOBALS */
PACKAGE CG$SPSS7505_PROD_GLOBALS IS
DCLTN_ITEMS_WHERE     VARCHAR2(2000) := 'first_time'; /* Block default where clause */
E_VSSL_BL_ITEMS_WHERE VARCHAR2(2000) := 'first_time'; /* Block default where clause */
VBI_WHERE             VARCHAR2(2000) := 'first_time'; /* Block default where clause */
VC_WHERE              VARCHAR2(2000) := 'first_time'; /* Block default where clause */
END;
```

### PU CGFK$QRY_VBI_VBI_VB_FK (Procedure, 53 lines)

```plsql
/* CGFK$QRY_VBI_VBI_VB_FK */
PROCEDURE CGFK$QRY_VBI_VBI_VB_FK(
   P_L_CTRY_CRTY_ARBC_NAME  IN OUT VARCHAR2      /* Value in Item :VBI.L_CTRY_CRTY_ARBC_NAME.  */
  ,P_L_FP_PORT_ENG_NAME     IN OUT VARCHAR2      /* Value in Item :VBI.L_FP_PORT_ENG_NAME.     */
  ,P_L_VB_FRGN_PORT_CD      IN OUT VARCHAR2      /* Value in Item :VBI.L_VB_FRGN_PORT_CD.      */
  ,P_L_VB_FRGN_PORT_TYPE_CD IN OUT VARCHAR2      /* Value in Item :VBI.L_VB_FRGN_PORT_TYPE_CD. */
  ,P_L_VB_CTRY_CD           IN OUT NUMBER        /* Value in Item :VBI.L_VB_CTRY_CD.           */
  ,P_L_VB_BL_NBR            IN OUT VARCHAR2      /* Value in Item :VBI.L_VB_BL_NBR.            */
  ,P_PORT_CD2               IN     NUMBER        /* Value in Item :VBI.PORT_CD2.               */
  ,P_BL_SEQ2                IN     NUMBER        /* Value in Item :VBI.BL_SEQ2.                */
  ,P_MFST_DT2               IN     DATE          /* Value in Item :VBI.MFST_DT2.               */
  ,P_MFST_NBR2              IN     NUMBER        /* Value in Item :VBI.MFST_NBR2.              */
  ,P_MFST_TYPE2             IN     NUMBER  ) IS  /* Value in Item :VBI.MFST_TYPE2.             */
/* Query foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT L_VB.BL_NBR
            ,L_VB.CTRY_CD
            ,L_VB.FRGN_PORT_TYPE_CD
            ,L_VB.FRGN_PORT_CD
            ,L_FP.PORT_ENG_NAME
            ,L_CTRY.CRTY_ARBC_NAME
      FROM   VSSL_BLS L_VB
            ,FORIEGN_PORTS L_FP
            ,COUNTRIES L_CTRY
      WHERE  L_VB.MFST_TYPE = P_MFST_TYPE2
      AND    L_VB.MFST_NBR = P_MFST_NBR2
      AND    L_VB.MFST_DT = P_MFST_DT2
      AND    (L_VB.BL_SEQ = P_BL_SEQ2 OR
             (L_VB.BL_SEQ IS NULL AND
              P_BL_SEQ2 IS NULL ))
      AND    L_VB.PORT_CD = P_PORT_CD2
      AND    L_FP.PORT_CD = L_VB.FRGN_PORT_CD
      AND    L_FP.CTRY_CD = L_VB.CTRY_CD
      AND    L_FP.PORT_TYPE_CD = L_VB.FRGN_PORT_TYPE_CD
      AND    L_CTRY.CTRY_CD = L_FP.CTRY_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_L_VB_BL_NBR
          , P_L_VB_CTRY_CD
          , P_L_VB_FRGN_PORT_TYPE_CD
          , P_L_VB_FRGN_PORT_CD
          , P_L_FP_PORT_ENG_NAME
          , P_L_CTRY_CRTY_ARBC_NAME;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGFK$QRY_SEA_DLVY_ITEMS_SDI_SD (Procedure, 62 lines)

```plsql
/* CGFK$QRY_SEA_DLVY_ITEMS_SDI_SD */
PROCEDURE CGFK$QRY_SEA_DLVY_ITEMS_SDI_SD(
   P_L_DCLTN_ST_DCLTN_STA_DESC IN OUT VARCHAR2      /* Value in Item :SEA_DLVY_ITEMS.L_DCLTN_ST_DCLTN_STA_DESC. */
  ,P_L_IMP_ARBC_IMPR_NAME      IN OUT VARCHAR2      /* Value in Item :SEA_DLVY_ITEMS.L_IMP_ARBC_IMPR_NAME.      */
  ,P_DCLTN_IMPR_NBR            IN OUT NUMBER        /* Value in Item :SEA_DLVY_ITEMS.DCLTN_IMPR_NBR.            */
  ,P_DCLTN_STA_CD              IN OUT NUMBER        /* Value in Item :SEA_DLVY_ITEMS.DCLTN_STA_CD.              */
  ,P_DCLTN_TYPE_CD             IN OUT NUMBER        /* Value in Item :SEA_DLVY_ITEMS.DCLTN_TYPE_CD.             */
  ,P_DCLTN_DT                  IN OUT DATE          /* Value in Item :SEA_DLVY_ITEMS.DCLTN_DT.                  */
  ,P_DCLTN_NBR                 IN OUT NUMBER        /* Value in Item :SEA_DLVY_ITEMS.DCLTN_NBR.                 */
  ,P_SDO_DCLTN_ISN             IN OUT NUMBER        /* Value in Item :SEA_DLVY_ITEMS.SDO_DCLTN_ISN.             */
  ,P_DO_NBR2                   IN     NUMBER        /* Value in Item :SEA_DLVY_ITEMS.DO_NBR2.                   */
  ,P_PORT_CD                   IN     NUMBER        /* Value in Item :SEA_DLVY_ITEMS.PORT_CD.                   */
  ,P_SHPG_AGNT_NBR             IN     NUMBER        /* Value in Item :SEA_DLVY_ITEMS.SHPG_AGNT_NBR.             */
  ,P_DO_ISS_DT2                IN     DATE    ) IS  /* Value in Item :SEA_DLVY_ITEMS.DO_ISS_DT2.                */
/* Query foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT SDO.DCLTN_ISN
            ,DCLTN.DCLTN_NBR
            ,DCLTN.DCLTN_DT
            ,DCLTN.DCLTN_TYPE_CD
            ,DCLTN.DCLTN_STA_CD
            ,DCLTN.IMPR_NBR
            ,L_IMP.ARBC_IMPR_NAME
            ,L_DCLTN_ST.DCLTN_STA_DESC
      FROM   SEA_DLVY_ORDERS SDO
            ,DECLARATIONS DCLTN
            ,IMPORTERS L_IMP
            ,DCLTN_STATUS L_DCLTN_ST
      WHERE  (SDO.DO_ISS_DT = P_DO_ISS_DT2 OR
             (SDO.DO_ISS_DT IS NULL AND
              P_DO_ISS_DT2 IS NULL ))
      AND    SDO.SHPG_AGNT_NBR = P_SHPG_AGNT_NBR
      AND    SDO.PORT_CD = P_PORT_CD
      AND    (SDO.DO_NBR = P_DO_NBR2 OR
             (SDO.DO_NBR IS NULL AND
              P_DO_NBR2 IS NULL ))
      AND    DCLTN.PORT_CD (+) = SDO.PORT_CD
      AND    DCLTN.DCLTN_ISN (+) = SDO.DCLTN_ISN
      AND    L_IMP.PORT_CD (+) = DCLTN.PORT_CD
      AND    L_IMP.IMPR_NBR (+) = DCLTN.AGENT_NBR
      AND    L_DCLTN_ST.DCLTN_STA_CD (+) = DCLTN.DCLTN_STA_CD
      AND    L_DCLTN_ST.DCLTN_TYPE_CD (+) = DCLTN.DCLTN_TYPE_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_SDO_DCLTN_ISN
          , P_DCLTN_NBR
          , P_DCLTN_DT
          , P_DCLTN_TYPE_CD
          , P_DCLTN_STA_CD
          , P_DCLTN_IMPR_NBR
          , P_L_IMP_ARBC_IMPR_NAME
          , P_L_DCLTN_ST_DCLTN_STA_DESC;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGFK$QRY_E_VSSL_BL_ITEMS_VBI_V (Procedure, 74 lines)

```plsql
/* CGFK$QRY_E_VSSL_BL_ITEMS_VBI_V */
PROCEDURE CGFK$QRY_E_VSSL_BL_ITEMS_VBI_V(
   P_L_CTRY_CRTY_ARBC_NAME     IN OUT VARCHAR2      /* Value in Item :E_VSSL_BL_ITEMS.L_CTRY_CRTY_ARBC_NAME.     */
  ,P_L_FP_PORT_ARBC_NAME       IN OUT VARCHAR2      /* Value in Item :E_VSSL_BL_ITEMS.L_FP_PORT_ARBC_NAME.       */
  ,P_L_DCLTN_ST_DCLTN_STA_DESC IN OUT VARCHAR2      /* Value in Item :E_VSSL_BL_ITEMS.L_DCLTN_ST_DCLTN_STA_DESC. */
  ,P_L_DCLTN_DCLTN_STA_CD      IN OUT NUMBER        /* Value in Item :E_VSSL_BL_ITEMS.L_DCLTN_DCLTN_STA_CD.      */
  ,P_L_DCLTN_DCLTN_DT          IN OUT DATE          /* Value in Item :E_VSSL_BL_ITEMS.L_DCLTN_DCLTN_DT.          */
  ,P_L_DCLTN_DCLTN_NBR         IN OUT NUMBER        /* Value in Item :E_VSSL_BL_ITEMS.L_DCLTN_DCLTN_NBR.         */
  ,P_DCLTN_ISN                 IN OUT NUMBER        /* Value in Item :E_VSSL_BL_ITEMS.DCLTN_ISN.                 */
  ,P_FRGN_PORT_TYPE_CD         IN OUT VARCHAR2      /* Value in Item :E_VSSL_BL_ITEMS.FRGN_PORT_TYPE_CD.         */
  ,P_FRGN_PORT_CD              IN OUT VARCHAR2      /* Value in Item :E_VSSL_BL_ITEMS.FRGN_PORT_CD.              */
  ,P_CTRY_CD                   IN OUT NUMBER        /* Value in Item :E_VSSL_BL_ITEMS.CTRY_CD.                   */
  ,P_BL_NBR                    IN OUT VARCHAR2      /* Value in Item :E_VSSL_BL_ITEMS.BL_NBR.                    */
  ,P_PORT_CD                   IN     NUMBER        /* Value in Item :E_VSSL_BL_ITEMS.PORT_CD.                   */
  ,P_BL_SEQ                    IN     NUMBER        /* Value in Item :E_VSSL_BL_ITEMS.BL_SEQ.                    */
  ,P_MFST_DT                   IN     DATE          /* Value in Item :E_VSSL_BL_ITEMS.MFST_DT.                   */
  ,P_MFST_NBR                  IN     NUMBER        /* Value in Item :E_VSSL_BL_ITEMS.MFST_NBR.                  */
  ,P_MFST_TYPE                 IN     NUMBER  ) IS  /* Value in Item :E_VSSL_BL_ITEMS.MFST_TYPE.                 */
/* Query foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT VB.BL_NBR
            ,VB.CTRY_CD
            ,VB.FRGN_PORT_CD
            ,VB.FRGN_PORT_TYPE_CD
            ,VB.DCLTN_ISN
            ,L_DCLTN.DCLTN_NBR
            ,L_DCLTN.DCLTN_DT
            ,L_DCLTN.DCLTN_STA_CD
            ,L_DCLTN_ST.DCLTN_STA_DESC
            ,L_FP.PORT_ARBC_NAME
            ,L_CTRY.CRTY_ARBC_NAME
      FROM   VSSL_BLS VB
            ,DECLARATIONS L_DCLTN
            ,DCLTN_STATUS L_DCLTN_ST
            ,FORIEGN_PORTS L_FP
            ,COUNTRIES L_CTRY
      WHERE  VB.MFST_TYPE = P_MFST_TYPE
      AND    VB.MFST_NBR = P_MFST_NBR
      AND    VB.MFST_DT = P_MFST_DT
      AND    (VB.BL_SEQ = P_BL_SEQ OR
             (VB.BL_SEQ IS NULL AND
              P_BL_SEQ IS NULL ))
      AND    VB.PORT_CD = P_PORT_CD
      AND    L_DCLTN.PORT_CD (+) = VB.PORT_CD
      AND    L_DCLTN.DCLTN_ISN (+) = VB.DCLTN_ISN
      AND    L_DCLTN_ST.DCLTN_STA_CD (+) = L_DCLTN.DCLTN_STA_CD
      AND    L_DCLTN_ST.DCLTN_TYPE_CD (+) = L_DCLTN.DCLTN_TYPE_CD
      AND    L_FP.PORT_CD (+) = VB.FRGN_PORT_CD
      AND    L_FP.CTRY_CD (+) = VB.CTRY_CD
      AND    L_FP.PORT_TYPE_CD (+) = VB.FRGN_PORT_TYPE_CD
      AND    L_CTRY.CTRY_CD (+) = L_FP.CTRY_CD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_BL_NBR
          , P_CTRY_CD
          , P_FRGN_PORT_CD
          , P_FRGN_PORT_TYPE_CD
          , P_DCLTN_ISN
          , P_L_DCLTN_DCLTN_NBR
          , P_L_DCLTN_DCLTN_DT
          , P_L_DCLTN_DCLTN_STA_CD
          , P_L_DCLTN_ST_DCLTN_STA_DESC
          , P_L_FP_PORT_ARBC_NAME
          , P_L_CTRY_CRTY_ARBC_NAME;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGFK$QRY_DCLTN_ITEMS_DCLTN_IT_ (Procedure, 22 lines)

```plsql
/* CGFK$QRY_DCLTN_ITEMS_DCLTN_IT_ */
PROCEDURE CGFK$QRY_DCLTN_ITEMS_DCLTN_IT_(
   P_L_MU_MSR_ARBC_NAME IN OUT VARCHAR2      /* Value in Item :DCLTN_ITEMS.L_MU_MSR_ARBC_NAME. */
  ,P_INV_MSR_UNIT       IN     NUMBER  ) IS  /* Value in Item :DCLTN_ITEMS.INV_MSR_UNIT.       */
/* Query foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT L_MU.MSR_ARBC_NAME
      FROM   MEASURE_UNITS L_MU
      WHERE  L_MU.MSR_UNIT = P_INV_MSR_UNIT;
  BEGIN
    OPEN C;
    FETCH C
    INTO    P_L_MU_MSR_ARBC_NAME;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
END;
```

### PU CGFK$QRY_DCLTN_ITEMS_DCLTN_2 (Procedure, 22 lines)

```plsql
/* CGFK$QRY_DCLTN_ITEMS_DCLTN_2 */
PROCEDURE CGFK$QRY_DCLTN_ITEMS_DCLTN_2(
   P_L_CTRY_CRTY_ARBC_NAME IN OUT VARCHAR2      /* Value in Item :DCLTN_ITEMS.L_CTRY_CRTY_ARBC_NAME. */
  ,P_CTRY_CD               IN     NUMBER  ) IS  /* Value in Item :DCLTN_ITEMS.CTRY_CD.               */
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
    INTO    P_L_CTRY_CRTY_ARBC_NAME;
    IF C%NOTFOUND THEN
      CLOSE C;
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  END;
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

### PU SHOW_IMAGE (Procedure, 21 lines)

```plsql
PROCEDURE SHOW_IMAGE IS
	V_XRAY_IMAGE_PATH VARCHAR2(500);
	V_Message_Level	VARCHAR2(10):=:System.Message_Level;
BEGIN
	:System.Message_Level := '25';
	V_XRAY_IMAGE_PATH := GNRL.GET_CUSTOMS_SETTING('XRAY_IMAGE_PATH',18);
--	STR.DISPALERT(V_XRAY_IMAGE_PATH,'ERROR');
--	STR.DISPALERT(:XRAY_IMAGE_PATH,'ERROR');
	IF V_XRAY_IMAGE_PATH IS NOT NULL AND :XRAY_IMAGE_PATH IS NOT NULL THEN
	--	V_XRAY_IMAGE_PATH := V_XRAY_IMAGE_PATH  || :XRAY_IMG_BLK.XRAY_IMAGE_FILE_NAME;
		SET_BLOCK_PROPERTY('XRAY_IMG_BLK',UPDATE_ALLOWED,PROPERTY_TRUE);
		--READ_IMAGE_FILE(V_XRAY_IMAGE_PATH, 'ANY','XRAY_IMG_BLK.XRAY_IMAGE');
			READ_IMAGE_FILE(:XRAY_IMAGE_PATH, 'ANY','XRAY_IMG_BLK.XRAY_IMAGE');
		SET_BLOCK_PROPERTY('XRAY_IMG_BLK',UPDATE_ALLOWED,PROPERTY_FALSE);
		IF NOT FORM_SUCCESS THEN
			STR.DISPALERT('ملف الصورة غير موجود ' || V_XRAY_IMAGE_PATH,'ERROR');
		END IF;
	END IF;

	:System.Message_Level := V_Message_Level;
END;
```

### PU GET_ORG_DCLTN_STATUS (Function, 42 lines)

```plsql
FUNCTION GET_ORG_DCLTN_STATUS(V_PORT_CD NUMBER,V_DCLTN_ISN NUMBER) RETURN NUMBER IS
	V_DCLTN_STA_CD	NUMBER := NULL;
	V_DCLTN_TYPE_CD	NUMBER := NULL;
	V_DCLTN_STA_CD_ORG	NUMBER := NULL;
BEGIN


	BEGIN
		SELECT DCLTN_STA_CD,DCLTN_TYPE_CD
		INTO V_DCLTN_STA_CD , V_DCLTN_TYPE_CD
		FROM DECLARATIONS
		WHERE PORT_CD = V_PORT_CD
		AND DCLTN_ISN = V_DCLTN_ISN
		;
	EXCEPTION	WHEN NO_DATA_FOUND THEN
			RETURN V_DCLTN_STA_CD_ORG;
	END;


	IF NOT (V_DCLTN_TYPE_CD IN (1,2) AND V_DCLTN_STA_CD =  6) AND NOT (V_DCLTN_TYPE_CD IN (3,4,5,6) AND V_DCLTN_STA_CD =  8) THEN
		V_DCLTN_STA_CD_ORG := V_DCLTN_STA_CD;

	ELSE
		--IF :PARAMETER.P_TASK_ID IN (CONSTS.GET_CONST_VAL('DCLTN.DU_INST'), CONSTS.GET_CONST_VAL('DCLTN.DU_CMPTR'), CONSTS.GET_CONST_VAL('DCLTN.DU_MGR')) THEN
		--	V_DCLTN_STA_CD_ORG := V_DCLTN_STA_CD;
		--ELSE --
			BEGIN
				SELECT DCLTN_STA_CD
				INTO 	V_DCLTN_STA_CD_ORG
				FROM	DCLTN_SUSPNS
				WHERE PORT_CD = V_PORT_CD
				AND	DCLTN_ISN = V_DCLTN_ISN
				AND 	ROWNUM = 1
				ORDER BY SUSPN_SEQ DESC
				;
			EXCEPTION
				WHEN NO_DATA_FOUND THEN NULL;
			END;
		--END IF; --
	END IF; --
	RETURN V_DCLTN_STA_CD_ORG;
END;
```

### PU GET_DCLTN_STATUS_DESC (Function, 12 lines)

```plsql
FUNCTION GET_DCLTN_STATUS_DESC(V_DCLTN_TYPE_CD NUMBER,V_DCLTN_STA_CD NUMBER) RETURN VARCHAR2 IS
	V_DCLTN_STA_DESC VARCHAR2(200);
BEGIN
	SELECT DCLTN_STA_DESC
	INTO V_DCLTN_STA_DESC
	FROM DCLTN_STATUS
	WHERE  DCLTN_TYPE_CD = V_DCLTN_TYPE_CD
	AND DCLTN_STA_CD = V_DCLTN_STA_CD;

	RETURN V_DCLTN_STA_DESC;
	EXCEPTION WHEN OTHERS THEN RETURN NULL;
END;
```

### PU GET_CNTNR_STATUS (Function, 43 lines)

```plsql
/* Formatted on 05/12/19 01:16:14 ? (QP5 v5.294) */
FUNCTION GET_CNTNR_STATUS
   RETURN VARCHAR2
IS
   V_INSPCT_STA_CD    NUMBER;
   V_INSPCT_STA_CD2   VARCHAR2 (50);
BEGIN
   --SELECT INSPCT_STA_CD
   SELECT INSPCT_RESULT_CD
     INTO V_INSPCT_STA_CD
     FROM VSSL_CNTNR_INSPCTS
    WHERE     PORT_CD = :VC.PORT_CD3
          AND MFST_TYPE = :MFST_TYPE3
          AND MFST_NBR = :MFST_NBR3
          AND MFST_DT = :MFST_DT3
          AND CNTNR_SEQ = :CNTNR_SEQ2
          AND (   DCLTN_ISN = :PARAMETER.P_DCLTN_ISN
               OR :PARAMETER.P_DCLTN_ISN IS NULL
               OR DCLTN_ISN IS NULL)
          AND INSPCT_ACTN_SEQ =
                 (SELECT MAX (INSPCT_ACTN_SEQ)
                    FROM VSSL_CNTNR_INSPCTS
                   WHERE     PORT_CD = :VC.PORT_CD3
                         AND MFST_TYPE = :MFST_TYPE3
                         AND MFST_NBR = :MFST_NBR3
                         AND MFST_DT = :MFST_DT3
                         AND CNTNR_SEQ = :CNTNR_SEQ2
                         AND INSPCT_ACTN_CD <> 2
                         AND (   DCLTN_ISN = :PARAMETER.P_DCLTN_ISN
                              OR :PARAMETER.P_DCLTN_ISN IS NULL
                              OR DCLTN_ISN IS NULL));

   SELECT RV_MEANING
     INTO V_INSPCT_STA_CD2
     FROM CG_REF_CODES
    WHERE RV_DOMAIN = 'INSPCT_RESULTS' AND RV_LOW_VALUE = V_INSPCT_STA_CD;

   RETURN V_INSPCT_STA_CD2;
EXCEPTION
   WHEN OTHERS
   THEN
      RETURN NULL;
END;
```

### PU EXEC_FUNS (Procedure, 13 lines)

```plsql
PROCEDURE exec_funs(F_CODE IN VARCHAR2) IS
BEGIN
--------------------------------------------------------------------------------
   IF (f_code) = 'SPSS7505F1'
   THEN
      call_SPSS7505F1;
--------------------------------------------------------------------------------
   ELSIF (f_code) = 'SPSS7505F2'
   THEN
      call_SPSS7505F2;
--------------------------------------------------------------------------------
   END IF;
END;
```

### PU CALL_VSSL_MNFST_LOV (Procedure, 26 lines)

```plsql
PROCEDURE CALL_VSSL_MNFST_LOV(V_PORT_CD NUMBER,V_MFST_TYPE NUMBER,V_OPEN_ONLY NUMBER DEFAULT 0) IS
 PL_ID PARAMLIST;
 PL_NAME VARCHAR2(100) := 'LOV_VSSL_MFSTS';
BEGIN
 PL_ID := GET_PARAMETER_LIST(PL_NAME);
 IF ID_NULL(PL_ID) THEN
  PL_ID := CREATE_PARAMETER_LIST(PL_NAME);
  IF ID_NULL(PL_ID) THEN
   STR.DISPALERT('Error creating parameter list '||PL_NAME,'SYSTEM_ERROR');
   RAISE FORM_TRIGGER_FAILURE;
  END IF;
  ADD_PARAMETER(PL_ID,'WINDOW_TITLE',TEXT_PARAMETER,'قائمة بالمنفستات');
  ADD_PARAMETER(PL_ID,'WINDOW_WIDTH',TEXT_PARAMETER,7.5);
  ADD_PARAMETER(PL_ID,'WINDOW_X_POS',TEXT_PARAMETER,0.4);
  ADD_PARAMETER(PL_ID,'WINDOW_Y_POS',TEXT_PARAMETER,.8);
  ADD_PARAMETER(PL_ID,'ROW_COUNT',TEXT_PARAMETER,12);
  ADD_PARAMETER(PL_ID,'P_PORT_CD',TEXT_PARAMETER,V_PORT_CD);
  ADD_PARAMETER(PL_ID,'P_MFST_TYPE',TEXT_PARAMETER,V_MFST_TYPE);
  ADD_PARAMETER(PL_ID,'P_OPEN_ONLY',TEXT_PARAMETER,V_OPEN_ONLY);
  CALL_FORM('LOV_VSSL_MFSTS.FMX',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID);
  DESTROY_PARAMETER_LIST(PL_ID);
 ELSE
  STR.DISPALERT('Parameter list '||PL_NAME||' already EXISTS!','INFORMATION');
  RAISE FORM_TRIGGER_FAILURE;
 END IF;
END CALL_VSSL_MNFST_LOV;
```

### PU CALL_SPSS7505F2 (Procedure, 92 lines)

```plsql
PROCEDURE call_SPSS7505F2 IS


	pl_id   	ParamList;
	pl_name  	VARCHAR2(100) := 'TMPLT_MOD_CALL';
	ret 		NUMBER;
BEGIN


	pl_id := Get_Parameter_List(pl_name);

     IF NOT Id_Null(pl_id) THEN
      Destroy_Parameter_List( pl_id );
     END IF;

 	  PL_ID := CREATE_PARAMETER_LIST(pl_name);
/*
	STR.DISPALERT('P_DCLTN_ISN='||:SDO_DCLTN_ISN, 'ERROR');
	STR.DISPALERT('P_CNTNR_MRK='||:CNTNR_MRK, 'ERROR');
	STR.DISPALERT('P_MFST_TYPE='||:MFST_TYPE3, 'ERROR');
	STR.DISPALERT('P_MFST_NBR='||:MFST_NBR3, 'ERROR');
	STR.DISPALERT('P_MFST_DT='||TO_CHAR(:MFST_DT3,'MI-MM-RRRR'), 'ERROR');
	STR.DISPALERT('P_CNTNR_SEQ='||:CNTNR_SEQ2, 'ERROR');
	STR.DISPALERT('P_MFST_PORT_CD='||:SEA_DLVY_ITEMS.MFST_PORT_CD, 'ERROR');
	STR.DISPALERT('P_DCLTN_MODE='||:PARAMETER.P_DCLTN_MODE, 'ERROR');
*/
		ADD_PARAMETER(PL_ID,'PRINTJOB',TEXT_PARAMETER,'YES');
		Add_Parameter(pl_id, 'P_DCLTN_ISN',TEXT_PARAMETER,:SDO_DCLTN_ISN);
		Add_Parameter(pl_id, 'P_CNTNR_MRK',TEXT_PARAMETER,:CNTNR_MRK);
		Add_Parameter(pl_id, 'P_MFST_TYPE',TEXT_PARAMETER,:MFST_TYPE3);
		Add_Parameter(pl_id, 'P_MFST_NBR',TEXT_PARAMETER,:MFST_NBR3);
		Add_Parameter(pl_id, 'P_MFST_DT',TEXT_PARAMETER,TO_CHAR(:MFST_DT3,'MI-MM-RRRR'));
		Add_Parameter(pl_id, 'P_CNTNR_SEQ',TEXT_PARAMETER,:CNTNR_SEQ2);
		Add_Parameter(pl_id, 'P_MFST_PORT_CD',TEXT_PARAMETER,:SEA_DLVY_ITEMS.MFST_PORT_CD);
		Add_Parameter(pl_id, 'P_DCLTN_MODE',TEXT_PARAMETER,0); --:PARAMETER.P_DCLTN_MODE);
--		Add_Parameter(pl_id, 'P_ENTRY_DATE_TIME',TEXT_PARAMETER,TO_CHAR(:ENTRY_DATE_TIME,'DD-MM-YYYY'));




END;


/*	PL_ID PARAMLIST;
	V_REPORT_FILE VARCHAR2(100);
	F_PRINT				BOOLEAN:=FALSE;
	V_INSPCT_RESULT_CD1		NUMBER;
	V_INSPCT_RESULT_CD2		NUMBER;
	RET					NUMBER;
  BEGIN

	IF :PARAMETER.P_DCLTN_MODE=2 THEN

      pl_id := Get_Parameter_List('tmpdata');
     IF NOT Id_Null(pl_id) THEN
      Destroy_Parameter_List( pl_id );
     END IF;

 	  PL_ID := CREATE_PARAMETER_LIST('tmpdata');
	  ADD_PARAMETER(PL_ID,'DESTYPE',TEXT_PARAMETER,'PRINTER');
	  ADD_PARAMETER(PL_ID,'PARAMFORM',TEXT_PARAMETER,'NO');
	  ADD_PARAMETER(PL_ID,'PRINTJOB',TEXT_PARAMETER,'YES');
	-- XRAY PARAMETERS--
	  ADD_PARAMETER(PL_ID,'P_MODULE_NAME',TEXT_PARAMETER,'طباعة نتيجة فحص الحاوية');
	  ADD_PARAMETER(PL_ID,'P_CURR_PORT_CD',TEXT_PARAMETER,:PARAMETER.P_CURR_PORT_CD);
	  ADD_PARAMETER(PL_ID,'P_DCLTN_ISN',TEXT_PARAMETER,:SDO_DCLTN_ISN);
  	  ADD_PARAMETER(PL_ID,'P_CNTNR_MRK',TEXT_PARAMETER,:CNTNR_MRK);
	  ADD_PARAMETER(PL_ID,'P_MFST_TYPE',TEXT_PARAMETER,:MFST_TYPE3);
	  ADD_PARAMETER(PL_ID,'P_MFST_NBR',TEXT_PARAMETER,:MFST_NBR3);
	  ADD_PARAMETER(PL_ID,'P_MFST_DT',TEXT_PARAMETER,TO_CHAR(:MFST_DT3,'MI-MM-RRRR'));
	  ADD_PARAMETER(PL_ID,'P_CNTNR_SEQ',TEXT_PARAMETER,:CNTNR_SEQ2);
	  -- BY SHERIFT
	  ADD_PARAMETER(PL_ID,'P_MFST_PORT_CD',TEXT_PARAMETER,:SEA_DLVY_ITEMS.MFST_PORT_CD);
        ADD_PARAMETER(PL_ID,'P_DCLTN_MODE',TEXT_PARAMETER,:PARAMETER.P_DCLTN_MODE);
	  ADD_PARAMETER(PL_ID,'P_REPORT_NO',TEXT_PARAMETER,'');
	  ---------------
	  ADD_PARAMETER(PL_ID,'MAXIMIZE',TEXT_PARAMETER,'YES');
	  ADD_PARAMETER(PL_ID,'ORACLE_SHUTDOWN',TEXT_PARAMETER,'YES');

	  V_REPORT_FILE := 'D:\PROD\SEA_SHPMT\REP\SPSS8956.REP';
	  RUN_PRODUCT(REPORTS,V_REPORT_FILE,SYNCHRONOUS,RUNTIME,FILESYSTEM,PL_ID,NULL);
 ELSE

	MESSAGE('لا يوجد سجلات  تحقق المطلوب');
	MESSAGE(' لا يوجد سجلات تحقق المطلوب');
	RAISE FORM_TRIGGER_FAILURE;
 END IF;

 END ;

*/
```

### PU CALL_SPSS7505F1 (Procedure, 96 lines)

```plsql
PROCEDURE call_SPSS7505F1 IS


	pl_id   	ParamList;
	pl_name  	VARCHAR2(100) := 'TMPLT_MOD_CALL';
	ret 		NUMBER;
BEGIN


	pl_id := Get_Parameter_List(pl_name);

     IF NOT Id_Null(pl_id) THEN
      Destroy_Parameter_List( pl_id );
     END IF;

 	  PL_ID := CREATE_PARAMETER_LIST(pl_name);
/*
	STR.DISPALERT('P_DCLTN_ISN='||:SDO_DCLTN_ISN, 'ERROR');
	STR.DISPALERT('P_CNTNR_MRK='||:CNTNR_MRK, 'ERROR');
	STR.DISPALERT('P_MFST_TYPE='||:MFST_TYPE3, 'ERROR');
	STR.DISPALERT('P_MFST_NBR='||:MFST_NBR3, 'ERROR');
	STR.DISPALERT('P_MFST_DT='||TO_CHAR(:MFST_DT3,'MI-MM-RRRR'), 'ERROR');
	STR.DISPALERT('P_CNTNR_SEQ='||:CNTNR_SEQ2, 'ERROR');
	STR.DISPALERT('P_MFST_PORT_CD='||:SEA_DLVY_ITEMS.MFST_PORT_CD, 'ERROR');
	STR.DISPALERT('P_DCLTN_MODE='||:PARAMETER.P_DCLTN_MODE, 'ERROR');
*/

		Add_Parameter(pl_id, 'P_CURR_PORT_CD',TEXT_PARAMETER,:PARAMETER.P_CURR_PORT_CD); --HALSAADI
		ADD_PARAMETER(PL_ID,'PRINTJOB',TEXT_PARAMETER,'YES');
		Add_Parameter(pl_id, 'P_DCLTN_ISN',TEXT_PARAMETER,:SDO_DCLTN_ISN);
		Add_Parameter(pl_id, 'P_CNTNR_MRK',TEXT_PARAMETER,:CNTNR_MRK);
		Add_Parameter(pl_id, 'P_MFST_TYPE',TEXT_PARAMETER,:MFST_TYPE3);
		Add_Parameter(pl_id, 'P_MFST_NBR',TEXT_PARAMETER,:MFST_NBR3);
		Add_Parameter(pl_id, 'P_MFST_DT',TEXT_PARAMETER,TO_CHAR(:MFST_DT3,'MI-MM-RRRR'));
		Add_Parameter(pl_id, 'P_CNTNR_SEQ',TEXT_PARAMETER,:CNTNR_SEQ2);
		Add_Parameter(pl_id, 'P_MFST_PORT_CD',TEXT_PARAMETER,:SEA_DLVY_ITEMS.MFST_PORT_CD);
		Add_Parameter(pl_id, 'P_DCLTN_MODE',TEXT_PARAMETER,0); --:PARAMETER.P_DCLTN_MODE);
		Add_Parameter(pl_id, 'P_ENTRY_DATE_TIME',TEXT_PARAMETER,TO_CHAR(:ENTRY_DATE_TIME,'DD-MM-YYYY'));




END;

--   ENTRY_DATE_TIME

/*

	PL_ID PARAMLIST;
	V_REPORT_FILE VARCHAR2(100);
	F_PRINT				BOOLEAN:=FALSE;
	V_INSPCT_RESULT_CD1		NUMBER;
	V_INSPCT_RESULT_CD2		NUMBER;
	RET					NUMBER;
  BEGIN

	IF :PARAMETER.P_DCLTN_MODE=2 THEN

      pl_id := Get_Parameter_List('tmpdata');
     IF NOT Id_Null(pl_id) THEN
      Destroy_Parameter_List( pl_id );
     END IF;

 	  PL_ID := CREATE_PARAMETER_LIST('tmpdata');
	  ADD_PARAMETER(PL_ID,'DESTYPE',TEXT_PARAMETER,'PRINTER');
	  ADD_PARAMETER(PL_ID,'PARAMFORM',TEXT_PARAMETER,'NO');
	  ADD_PARAMETER(PL_ID,'PRINTJOB',TEXT_PARAMETER,'YES');
	-- XRAY PARAMETERS--
	  ADD_PARAMETER(PL_ID,'P_MODULE_NAME',TEXT_PARAMETER,'طباعة صورة الفحص بالأشعة');
	  ADD_PARAMETER(PL_ID,'P_CURR_PORT_CD',TEXT_PARAMETER,:PARAMETER.P_CURR_PORT_CD);
	  ADD_PARAMETER(PL_ID,'P_DCLTN_ISN',TEXT_PARAMETER,:SDO_DCLTN_ISN);
  	  ADD_PARAMETER(PL_ID,'P_CNTNR_MRK',TEXT_PARAMETER,:CNTNR_MRK);
	  ADD_PARAMETER(PL_ID,'P_MFST_TYPE',TEXT_PARAMETER,:MFST_TYPE3);
	  ADD_PARAMETER(PL_ID,'P_MFST_NBR',TEXT_PARAMETER,:MFST_NBR3);
	  ADD_PARAMETER(PL_ID,'P_MFST_DT',TEXT_PARAMETER,TO_CHAR(:MFST_DT3,'MI-MM-RRRR'));
	  ADD_PARAMETER(PL_ID,'P_CNTNR_SEQ',TEXT_PARAMETER,:CNTNR_SEQ2);
	  -- BY SHERIFT
	  ADD_PARAMETER(PL_ID,'P_MFST_PORT_CD',TEXT_PARAMETER,:SEA_DLVY_ITEMS.MFST_PORT_CD);
        ADD_PARAMETER(PL_ID,'P_DCLTN_MODE',TEXT_PARAMETER,:PARAMETER.P_DCLTN_MODE);
	  ADD_PARAMETER(PL_ID,'P_REPORT_NO',TEXT_PARAMETER,'');
	  ---------------
	  ADD_PARAMETER(PL_ID,'MAXIMIZE',TEXT_PARAMETER,'YES');
	  ADD_PARAMETER(PL_ID,'ORACLE_SHUTDOWN',TEXT_PARAMETER,'YES');

	  V_REPORT_FILE := 'D:\PROD\SEA_SHPMT\REP\SPSS8964.REP';
	  RUN_PRODUCT(REPORTS,V_REPORT_FILE,SYNCHRONOUS,RUNTIME,FILESYSTEM,PL_ID,NULL);
 ELSE

	MESSAGE('لا يوجد سجلات  تحقق المطلوب');
	MESSAGE(' لا يوجد سجلات تحقق المطلوب');
	RAISE FORM_TRIGGER_FAILURE;
 END IF;

 END ;
*/
```

### PU CALL_LOV_XRAY_CNTNR (Procedure, 55 lines)

```plsql
PROCEDURE CALL_LOV_XRAY_CNTNR(V_CNTNR_MRK IN VARCHAR2 ) IS
   pl_id   ParamList;
   pl_name VARCHAR2(100) := 'NEW_PARAM';

   RET NUMBER;

BEGIN
   pl_id := Get_Parameter_List(pl_name);
   IF NOT Id_Null(pl_id) THEN
	Destroy_Parameter_List(pl_id);

   END IF;
   IF Id_Null(pl_id) THEN
     pl_id := Create_Parameter_List(pl_name);
     IF Id_Null(pl_id) THEN
       ret := Str.Dispalert('Error creating parameter list '||pl_name, 'SYSTEM_ERROR');
       RAISE Form_Trigger_Failure;
     END IF;

   Add_Parameter(pl_id, 'WINDOW_TITLE', TEXT_PARAMETER, 'قائمة الحاويات التي تم تصويرها بالأشعة');
   Add_Parameter(pl_id, 'P_DCLTN_MODE', TEXT_PARAMETER, :PARAMETER.P_DCLTN_MODE);
	IF :PARAMETER.P_DCLTN_ISN IS NULL THEN
   		IF V_CNTNR_MRK IS NOT NULL THEN
			Add_Parameter(pl_id, 'P_CNTNR_MRK', TEXT_PARAMETER, V_CNTNR_MRK);
		END IF;
	END IF;
	Add_Parameter(pl_id, 'P_DCLTN_ISN', TEXT_PARAMETER, :PARAMETER.P_DCLTN_ISN);


   CALL_FORM('LOV_XRAY_CNTNRS.fmx',
              no_hide,
              no_replace,
              no_query_only,
              pl_id);



 	IF :GLOBAL.CNTNR_SEQ IS NOT NULL THEN
 	 	:PARAMETER.P_MFST_TYPE               := :GLOBAL.MFST_TYPE;
       	:PARAMETER.P_CNTNR_SEQ               := :GLOBAL.CNTNR_SEQ;
       	:PARAMETER.P_MFST_DT                 := :GLOBAL.MFST_DT;
	 	:PARAMETER.P_MFST_NBR			:= :GLOBAL.MFST_NBR;
	 	:GLOBAL.EXE_QUERY_NOW :=1;
	 	:GLOBAL.GET_DCLTN_ITEM_NOW :=1;
	 	GO_BLOCK('VC');
	 	EXECUTE_QUERY(NO_VALIDATE);
 	END IF;


   Destroy_Parameter_List(pl_id);
   ELSE
     ret := Str.DispAlert('Parameter list '||pl_name||' already EXISTS!','INFORMATION');
     RAISE Form_Trigger_Failure;
   END IF;
END;
```

### PU CALL_LOV_VSSL_CNTNRS (Procedure, 36 lines)

```plsql
PROCEDURE CALL_LOV_VSSL_CNTNRS IS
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
   Add_Parameter(pl_id, 'P_PORT_CD', TEXT_PARAMETER, :PARAMETER.P_CURR_PORT_CD);
   Add_Parameter(pl_id, 'P_MFST_NBR', TEXT_PARAMETER, :VC.MFST_NBR3);
   Add_Parameter(pl_id, 'P_MFST_DT', TEXT_PARAMETER, :VC.MFST_DT3);
   Add_Parameter(pl_id, 'P_MFST_TYPE', TEXT_PARAMETER, 1);
   CALL_FORM('LOV_VSSL_CNTNRS.fmx',
              no_hide,
              no_replace,
              no_query_only,
              pl_id);



   Destroy_Parameter_List(pl_id);
   ELSE
     --ret := Str.DispAlert('Parameter list '||pl_name||' already exists!','INFORMATION');--
     RAISE Form_Trigger_Failure;
   END IF;
END;
```

### PU ADJ_FUNS (Procedure, 6 lines)

```plsql
PROCEDURE adj_funs  IS
BEGIN
	TMPLT.DISABLE_ALL_FUNS;
	TMPLT.ENABLE_FUN('SPSS7505F1');
	TMPLT.ENABLE_FUN('SPSS7505F2');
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
| CG$SPSS7505_PROD_GLOBALS.DCLTN_ITEMS_WHERE | 1 | DCLTN_ITEMS.PRE-QUERY |
| CG$SPSS7505_PROD_GLOBALS.E_VSSL_BL_ITEMS_WHERE | 1 | E_VSSL_BL_ITEMS.PRE-QUERY |
| CG$SPSS7505_PROD_GLOBALS.VBI_WHERE | 1 | VBI.PRE-QUERY |
| CG$SPSS7505_PROD_GLOBALS.VC_WHERE | 1 | VC.PRE-QUERY |
| CGBS$.CLEAR_MASTER_DETAIL | 1 | FORM.ON-CLEAR-DETAILS |
| CGBS$.COORD_VISIBLE_BLKS | 1 | PU CGBS$TOGGLE |
| CGBS$.DO_KEYQRY | 1 | FORM.KEY-CQUERY |
| CGBS$.NEW_BLOCK | 1 | FORM.WHEN-NEW-BLOCK-INSTANCE |
| CGBS$.QUERY_DETAILS | 1 | FORM.ON-POPULATE-DETAILS |
| CGBS$.SET_RELATIONS | 2 | PU CG$WHEN_NEW_FORM_INSTANCE, PU CGBS$TOGGLE |
| CGBS2$.DO_COMMIT_DIALOGUE | 2 | FORM.KEY-CLRBLK, FORM.KEY-CLRREC |
| CGBS2$.IS_COMMIT_NEEDED | 2 | FORM.KEY-CLRBLK, FORM.KEY-CLRREC |
| CGBS2$.IS_RECORD_DIRTY | 2 | FORM.KEY-CLRBLK, FORM.KEY-CLRREC |
| CGBS2$.SET_COORD_STYLE | 1 | FORM.WHEN-NEW-FORM-INSTANCE |
| CGBS2$.SET_QRY_ON_ENTRY | 1 | FORM.WHEN-NEW-FORM-INSTANCE |
| CGHP$CALL_MS_HELP | 7 | DCLTN_ITEMS.KEY-HELP, E_VSSL_BL_ITEMS.KEY-HELP, FORM.KEY-HELP, SEA_DLVY_ITEMS.KEY-HELP, VBI.KEY-HELP, VC.KEY-HELP, XRAY_IMG_BLK.KEY-HELP |
| CGHP$PRE_FORM | 1 | FORM.PRE-FORM |
| CGLT$TAB_BLOCKS.CGLT$NEW_BLOCK | 2 | FORM.WHEN-NEW-BLOCK-INSTANCE, PU CG$WHEN_NEW_FORM_INSTANCE |
| CGLT$TAB_BLOCKS.CGLT$TAB_CHANGED | 1 | FORM.WHEN-TAB-PAGE-CHANGED |
| CGTE$OTHER_EXCEPTIONS | 15 | DCLTN_ITEMS.KEY-HELP, DCLTN_ITEMS.POST-QUERY, E_VSSL_BL_ITEMS.KEY-HELP, E_VSSL_BL_ITEMS.POST-QUERY, FORM.KEY-CLRFRM, FORM.KEY-HELP, FORM.WHEN-NEW-FORM-INSTANCE, PU CG$WHEN_NEW_FORM_INSTANCE … (+7) |
| CGTE$POP_ERROR_STACK | 6 | DCLTN_ITEMS.ON-ERROR, E_VSSL_BL_ITEMS.ON-ERROR, SEA_DLVY_ITEMS.ON-ERROR, VBI.ON-ERROR, VC.ON-ERROR, XRAY_IMG_BLK.ON-ERROR |
| CGTE$STRIP_CONSTRAINT | 7 | DCLTN_ITEMS.ON-ERROR, E_VSSL_BL_ITEMS.ON-ERROR, PU CGTE$CHECK_CONSTRAINT_VIO, SEA_DLVY_ITEMS.ON-ERROR, VBI.ON-ERROR, VC.ON-ERROR, XRAY_IMG_BLK.ON-ERROR |
| CGTE$STRIP_FIRST_ERROR | 1 | PU CGTE$CHECK_CONSTRAINT_VIO |
| DCLTN.DCLTN_ISN | 1 | PU CGFK$QRY_SEA_DLVY_ITEMS_SDI_SD |
| DCLTN.DCLTN_TYPE_CD | 1 | PU CGFK$QRY_SEA_DLVY_ITEMS_SDI_SD |
| DCLTN.PORT_CD | 1 | PU CGFK$QRY_SEA_DLVY_ITEMS_SDI_SD |
| DES$FORM_ERRORS.MSGGETTEXT | 17 | DCLTN_ITEMS.KEY-HELP, DCLTN_ITEMS.PRE-QUERY, E_VSSL_BL_ITEMS.KEY-HELP, E_VSSL_BL_ITEMS.ON-ERROR, E_VSSL_BL_ITEMS.PRE-QUERY, FORM.KEY-CQUERY, FORM.KEY-HELP, FORM.KEY-NXTKEY … (+9) |
| DES$FORM_ERRORS.PUSH | 26 | DCLTN_ITEMS.KEY-HELP, DCLTN_ITEMS.ON-ERROR, DCLTN_ITEMS.POST-QUERY, DCLTN_ITEMS.PRE-QUERY, E_VSSL_BL_ITEMS.KEY-HELP, E_VSSL_BL_ITEMS.ON-ERROR, E_VSSL_BL_ITEMS.POST-QUERY, E_VSSL_BL_ITEMS.PRE-QUERY … (+18) |
| DES$FORM_ERRORS.RAISE_FAILURE | 12 | DCLTN_ITEMS.ON-ERROR, DCLTN_ITEMS.PRE-QUERY, E_VSSL_BL_ITEMS.ON-ERROR, E_VSSL_BL_ITEMS.PRE-QUERY, FORM.KEY-CQUERY, FORM.KEY-NXTKEY, SEA_DLVY_ITEMS.ON-ERROR, VBI.ON-ERROR … (+4) |
| GNRL.GET_CUSTOMS_SETTING | 1 | PU SHOW_IMAGE |
| HIJDATE.CUR_HIJ_DATE | 3 | TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED, TOOLBAR.RE_ENTER_QUERY.WHEN-BUTTON-PRESSED, TOOLBAR.SAVE.WHEN-BUTTON-PRESSED |
| HIJDATE.VALID_HIJ_DATE | 4 | SEA_DLVY_ITEMS.DCLTN_DT.WHEN-VALIDATE-ITEM, SEA_DLVY_ITEMS.DO_ISS_DT2.WHEN-VALIDATE-ITEM, TITLE.SYSTEM_DATE.WHEN-VALIDATE-ITEM, VC.MFST_DT3.WHEN-VALIDATE-ITEM |
| INTRFACE.DISP_CALENDAR | 3 | SEA_DLVY_ITEMS.DCLTN_DT.KEY-LISTVAL, SEA_DLVY_ITEMS.DO_ISS_DT2.KEY-LISTVAL, VC.MFST_DT3.KEY-LISTVAL |
| INTRFACE.DISP_DATE_CON | 3 | SEA_DLVY_ITEMS.DCLTN_DT.KEY-F4, SEA_DLVY_ITEMS.DO_ISS_DT2.KEY-F4, VC.MFST_DT3.KEY-F4 |
| INTRFACE.MAKE_BLOCK_FULL_OPERATION | 1 | VC.SHOW_VSL_MNFST.WHEN-BUTTON-PRESSED |
| KEY_CONTROL.FOUND_KEY | 1 | TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED |
| L_CTRY.CTRY_CD | 1 | PU CGFK$QRY_E_VSSL_BL_ITEMS_VBI_V |
| L_DCLTN.DCLTN_ISN | 1 | PU CGFK$QRY_E_VSSL_BL_ITEMS_VBI_V |
| L_DCLTN.PORT_CD | 1 | PU CGFK$QRY_E_VSSL_BL_ITEMS_VBI_V |
| L_DCLTN_ST.DCLTN_STA_CD | 2 | PU CGFK$QRY_E_VSSL_BL_ITEMS_VBI_V, PU CGFK$QRY_SEA_DLVY_ITEMS_SDI_SD |
| L_DCLTN_ST.DCLTN_TYPE_CD | 2 | PU CGFK$QRY_E_VSSL_BL_ITEMS_VBI_V, PU CGFK$QRY_SEA_DLVY_ITEMS_SDI_SD |
| L_FP.CTRY_CD | 2 | PU CGFK$QRY_E_VSSL_BL_ITEMS_VBI_V, PU CGFK$QRY_VBI_VBI_VB_FK |
| L_FP.PORT_CD | 1 | PU CGFK$QRY_E_VSSL_BL_ITEMS_VBI_V |
| L_FP.PORT_TYPE_CD | 1 | PU CGFK$QRY_E_VSSL_BL_ITEMS_VBI_V |
| L_IMP.IMPR_NBR | 1 | PU CGFK$QRY_SEA_DLVY_ITEMS_SDI_SD |
| L_IMP.PORT_CD | 1 | PU CGFK$QRY_SEA_DLVY_ITEMS_SDI_SD |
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
| STR.DISPALERT | 11 | E_VSSL_BL_ITEMS.WHEN-NEW-RECORD-INSTANCE, FORM.WHEN-NEW-ITEM-INSTANCE, PU CALL_LOV_VSSL_CNTNRS, PU CALL_LOV_XRAY_CNTNR, PU CALL_VSSL_MNFST_LOV, PU EXECUTE_FUNCTION, PU SHOW_IMAGE, SEA_DLVY_ITEMS.WHEN-NEW-RECORD-INSTANCE … (+3) |
| TMPLT.DISABLE_ALL_FUNS | 1 | PU ADJ_FUNS |
| TMPLT.ENABLE_FUN | 1 | PU ADJ_FUNS |
| TMPLT.ENB_DIS_FUN_BUT | 1 | TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED |
| TMPLT.FUN_ITEMS | 1 | PU EXECUTE_FUNCTION |
| TMPLT.KEYB_UP_DOWN | 3 | FORM.KEY-F9, TOOLBAR.KEY-DOWN, TOOLBAR.KEY-UP |
| TMPLT.POPULATE_FUNCTIONS | 2 | FORM.KEY-F9, TOOLBAR.FUN_BUT.WHEN-MOUSE-UP |


### 10.4 Called forms

| Caller | Built-in | Arguments (verbatim) | ADD_PARAMETER calls in the same unit (name, type, value) |
|---|---|---|---|
| XRAY_IMG_BLK.SHOW_PIC.WHEN-BUTTON-PRESSED | CALL_FORM | `'D:\Prod\SEA_SHPMT\FMX\SPSS7506.fmx', no_hide, no_replace, no_query_only, pl_id` | P_CURR_PORT_CD TEXT_PARAMETER = :VC.PORT_CD3; P_MFST_TYPE TEXT_PARAMETER = :VC.MFST_TYPE3; p_CNTNR_SEQ TEXT_PARAMETER = :VC.CNTNR_SEQ2; p_MFST_DT TEXT_PARAMETER = :VC.MFST_DT3; p_MFST_NBR TEXT_PARAMETER = :VC.MFST_NBR3 |
| PU EXECUTE_FUNCTION | CALL_FORM | `V_CALLED_FORM, no_hide, no_replace, no_query_only, pl_id` | P_USER_ID TEXT_PARAMETER = :PARAMETER.P_USER_ID; P_USER_NAME TEXT_PARAMETER = :PARAMETER.P_USER_NAME; P_WS_ID TEXT_PARAMETER = :PARAMETER.P_WS_ID; P_CURR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_CURR_PORT_CD; P_PORT_TYPE TEXT_PARAMETER = :PARAMETER.P_PORT_TYPE; P_GROUP_CD TEXT_PARAMETER = :PARAMETER.P_GROUP_CD; P_USER_TYPE TEXT_PARAMETER = :PARAMETER.P_USER_TYPE; P_JOB_ID TEXT_PARAMETER = :PARAMETER.P_JOB_ID; P_CLASS_CD TEXT_PARAMETER = :PARAMETER.P_CLASS_CD; P_MODULE_ID TEXT_PARAMETER = TMPLT.FUN_ITEMS(ROW_COUNT).MID; P_MODULE_NAME TEXT_PARAMETER = V_MOD_NAME; P_BRKR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_BRKR_PORT_CD; P_SHPG_AGNT_NBR TEXT_PARAMETER = :PARAMETER.P_SHPG_AGNT_NBR; P_BRKR_NBR TEXT_PARAMETER = :PARAMETER.P_BRKR_NBR; P_LIC_TYPE TEXT_PARAMETER = :PARAMETER.P_LIC_TYPE; P_BANK_CD TEXT_PARAMETER = :PARAMETER.P_BANK_CD; P_BANK_BRNCH_CD TEXT_PARAMETER = :PARAMETER.P_BANK_BRNCH_CD; P_SYS_ID TEXT_PARAMETER = :GLOBAL.SYSTEM_OBJ; P_REP_NO TEXT_PARAMETER = V_SEQ_NO; P_REPORT_NO TEXT_PARAMETER = :GLOBAL.SYSTEM_OBJ \|\|'-'\|\|V_SEQ_NO; DESTYPE TEXT_PARAMETER = 'PRINTER'; PARAMFORM TEXT_PARAMETER = 'NO'; ORACLE_SHUTDOWN TEXT_PARAMETER = 'YES'; MAXIMIZE TEXT_PARAMETER = 'YES' |
| PU EXECUTE_FUNCTION | CALL_FORM | `V_CALLED_FORM, no_hide, no_replace, no_query_only, pl_id` | P_USER_ID TEXT_PARAMETER = :PARAMETER.P_USER_ID; P_USER_NAME TEXT_PARAMETER = :PARAMETER.P_USER_NAME; P_WS_ID TEXT_PARAMETER = :PARAMETER.P_WS_ID; P_CURR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_CURR_PORT_CD; P_PORT_TYPE TEXT_PARAMETER = :PARAMETER.P_PORT_TYPE; P_GROUP_CD TEXT_PARAMETER = :PARAMETER.P_GROUP_CD; P_USER_TYPE TEXT_PARAMETER = :PARAMETER.P_USER_TYPE; P_JOB_ID TEXT_PARAMETER = :PARAMETER.P_JOB_ID; P_CLASS_CD TEXT_PARAMETER = :PARAMETER.P_CLASS_CD; P_MODULE_ID TEXT_PARAMETER = TMPLT.FUN_ITEMS(ROW_COUNT).MID; P_MODULE_NAME TEXT_PARAMETER = V_MOD_NAME; P_BRKR_PORT_CD TEXT_PARAMETER = :PARAMETER.P_BRKR_PORT_CD; P_SHPG_AGNT_NBR TEXT_PARAMETER = :PARAMETER.P_SHPG_AGNT_NBR; P_BRKR_NBR TEXT_PARAMETER = :PARAMETER.P_BRKR_NBR; P_LIC_TYPE TEXT_PARAMETER = :PARAMETER.P_LIC_TYPE; P_BANK_CD TEXT_PARAMETER = :PARAMETER.P_BANK_CD; P_BANK_BRNCH_CD TEXT_PARAMETER = :PARAMETER.P_BANK_BRNCH_CD; P_SYS_ID TEXT_PARAMETER = :GLOBAL.SYSTEM_OBJ; P_REP_NO TEXT_PARAMETER = V_SEQ_NO; P_REPORT_NO TEXT_PARAMETER = :GLOBAL.SYSTEM_OBJ \|\|'-'\|\|V_SEQ_NO; DESTYPE TEXT_PARAMETER = 'PRINTER'; PARAMFORM TEXT_PARAMETER = 'NO'; ORACLE_SHUTDOWN TEXT_PARAMETER = 'YES'; MAXIMIZE TEXT_PARAMETER = 'YES' |
| PU CALL_VSSL_MNFST_LOV | CALL_FORM | `'LOV_VSSL_MFSTS.FMX',NO_HIDE,NO_REPLACE,NO_QUERY_ONLY,PL_ID` | WINDOW_TITLE TEXT_PARAMETER = 'قائمة بالمنفستات'; WINDOW_WIDTH TEXT_PARAMETER = 7.5; WINDOW_X_POS TEXT_PARAMETER = 0.4; WINDOW_Y_POS TEXT_PARAMETER = .8; ROW_COUNT TEXT_PARAMETER = 12; P_PORT_CD TEXT_PARAMETER = V_PORT_CD; P_MFST_TYPE TEXT_PARAMETER = V_MFST_TYPE; P_OPEN_ONLY TEXT_PARAMETER = V_OPEN_ONLY |
| PU CALL_LOV_XRAY_CNTNR | CALL_FORM | `'LOV_XRAY_CNTNRS.fmx', no_hide, no_replace, no_query_only, pl_id` | WINDOW_TITLE TEXT_PARAMETER = 'قائمة الحاويات التي تم تصويرها بالأشعة'; P_DCLTN_MODE TEXT_PARAMETER = :PARAMETER.P_DCLTN_MODE; P_CNTNR_MRK TEXT_PARAMETER = V_CNTNR_MRK; P_DCLTN_ISN TEXT_PARAMETER = :PARAMETER.P_DCLTN_ISN |
| PU CALL_LOV_VSSL_CNTNRS | CALL_FORM | `'LOV_VSSL_CNTNRS.fmx', no_hide, no_replace, no_query_only, pl_id` | WINDOW_TITLE  TEXT_PARAMETER = 'قائمة الحاويـــات'; WINDOW_WIDTH  TEXT_PARAMETER = 7.3; ROW_COUNT TEXT_PARAMETER = 12; WINDOW_X_POS TEXT_PARAMETER = .5; WINDOW_Y_POS TEXT_PARAMETER = 1.0; P_PORT_CD TEXT_PARAMETER = :PARAMETER.P_CURR_PORT_CD; P_MFST_NBR TEXT_PARAMETER = :VC.MFST_NBR3; P_MFST_DT TEXT_PARAMETER = :VC.MFST_DT3; P_MFST_TYPE TEXT_PARAMETER = 1 |

### 10.5 Database tables / views referenced in SQL (18)

Extracted from active (non-comment) code. Record-group queries are listed in section 7.

| Object | DML used | Referenced in |
|---|---|---|
| CG_REF_CODES | SELECT | PU GET_CNTNR_STATUS |
| CNTNR_TYPES | SELECT | PU CGFK$QRY_VC_VC_CT_FK |
| COUNTRIES | SELECT | PU CGFK$QRY_DCLTN_ITEMS_DCLTN_2, PU CGFK$QRY_E_VSSL_BL_ITEMS_VBI_V, PU CGFK$QRY_VBI_VBI_VB_FK |
| DCLTN_STATUS | SELECT | PU CGFK$QRY_E_VSSL_BL_ITEMS_VBI_V, PU CGFK$QRY_SEA_DLVY_ITEMS_SDI_SD, PU GET_DCLTN_STATUS_DESC |
| DCLTN_SUSPNS | SELECT | PU GET_ORG_DCLTN_STATUS |
| DECLARATIONS | SELECT | PU CGFK$QRY_E_VSSL_BL_ITEMS_VBI_V, PU CGFK$QRY_SEA_DLVY_ITEMS_SDI_SD, PU GET_ORG_DCLTN_STATUS |
| FORIEGN_PORTS | SELECT | PU CGFK$QRY_E_VSSL_BL_ITEMS_VBI_V, PU CGFK$QRY_VBI_VBI_VB_FK |
| IMPORTERS | SELECT | PU CGFK$QRY_SEA_DLVY_ITEMS_SDI_SD |
| MEASURE_UNITS | SELECT | PU CGFK$QRY_DCLTN_ITEMS_DCLTN_IT_ |
| SC_PORT_SETTING | SELECT | PU EXECUTE_FUNCTION |
| SC_SYSTEM_OBJECTS | SELECT | PU EXECUTE_FUNCTION |
| SEA_DLVY_ITEMS | SELECT | FORM.WHEN-NEW-FORM-INSTANCE |
| SEA_DLVY_ORDERS | SELECT | FORM.WHEN-NEW-FORM-INSTANCE, PU CGFK$QRY_SEA_DLVY_ITEMS_SDI_SD |
| VSSL_BLS | SELECT | FORM.WHEN-NEW-FORM-INSTANCE, PU CGFK$QRY_E_VSSL_BL_ITEMS_VBI_V, PU CGFK$QRY_VBI_VBI_VB_FK |
| VSSL_BL_ITEMS | SELECT | FORM.WHEN-NEW-FORM-INSTANCE |
| VSSL_CNTNRS | SELECT | FORM.WHEN-NEW-FORM-INSTANCE |
| VSSL_CNTNR_INSPCTS | SELECT | FORM.WHEN-NEW-FORM-INSTANCE, PU GET_CNTNR_STATUS |
| XRAY_CNTNR_INSPCTS | SELECT | FORM.WHEN-NEW-FORM-INSTANCE |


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
| P_CURR_PORT_CD | default (CHAR) / OLB | default/OLB | P_CURR_PORT_CD | FORM.WHEN-NEW-FORM-INSTANCE, PU CALL_LOV_VSSL_CNTNRS, PU CALL_SPSS7505F1, PU CALL_SPSS7505F2, PU CHECK_EDI_MSG_LOV, PU CHECK_EDI_MSG_TIMER, PU CHECK_TIMEOUT, PU EXECUTE_FUNCTION, PU FOR_EDI_MSG, PU PRINT_REPORT … (+2) |
| P_MODULE_ID | default (CHAR) / OLB | default/OLB | P_MODULE_ID | FORM.WHEN-NEW-FORM-INSTANCE |
| P_MODULE_NAME | default (CHAR) / OLB | default/OLB | P_MODULE_NAME | FORM.KEY-DUPREC, FORM.KEY-EDIT, FORM.KEY-F5, FORM.WHEN-NEW-FORM-INSTANCE, FORM.WHEN-WINDOW-ACTIVATED, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED, TOOLBAR.RE_ENTER_QUERY.WHEN-BUTTON-PRESSED, TOOLBAR.SAVE.WHEN-BUTTON-PRESSED |
| P_APPLICATION_NAME | default (CHAR) / OLB | default/OLB | P_APPLICATION_NAME | – |
| P_USER_ID | default (CHAR) / OLB | default/OLB | P_USER_ID | FORM.WHEN-NEW-FORM-INSTANCE, PU EDI_MSG_LOV, PU EXECUTE_FUNCTION, PU FOR_EDI_MSG, PU PRINT_REPORT |
| P_WS_ID | default (CHAR) / OLB | default/OLB | P_WS_ID | PU EXECUTE_FUNCTION, PU PRINT_REPORT |
| P_USER_NAME | default (CHAR) / OLB | default/OLB | P_USER_NAME | FORM.KEY-DUPREC, FORM.KEY-EDIT, FORM.KEY-F5, FORM.WHEN-WINDOW-ACTIVATED, PU EDI_MSG_LOV, PU EXECUTE_FUNCTION, PU PRINT_REPORT, TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED, TOOLBAR.RE_ENTER_QUERY.WHEN-BUTTON-PRESSED, TOOLBAR.SAVE.WHEN-BUTTON-PRESSED |
| CG$STARTUP_MODE | default (CHAR) / OLB | NORMAL | – | – |
| P_DCLTN_ISN | default (CHAR) / OLB | – | – | FORM.WHEN-NEW-FORM-INSTANCE, PU CALL_LOV_XRAY_CNTNR, PU GET_CNTNR_STATUS |
| P_STATS_ISN | default (CHAR) / OLB | – | – | FORM.WHEN-NEW-FORM-INSTANCE |
| P_MFST_PORT_CD | default (CHAR) / OLB | – | – | FORM.WHEN-NEW-FORM-INSTANCE, VC.PRE-QUERY |
| P_DCLTN_MODE | default (CHAR) / OLB | – | – | DCLTN_ITEMS.PRE-QUERY, E_VSSL_BL_ITEMS.WHEN-NEW-RECORD-INSTANCE, FORM.PRE-FORM, FORM.WHEN-NEW-FORM-INSTANCE, FORM.WHEN-NEW-ITEM-INSTANCE, PU CALL_LOV_XRAY_CNTNR, PU CALL_SPSS7505F1, PU CALL_SPSS7505F2, SEA_DLVY_ITEMS.WHEN-NEW-RECORD-INSTANCE, VBI.WHEN-NEW-RECORD-INSTANCE … (+2) |
| P_MFST_TYPE | default (CHAR) / OLB | – | – | FORM.WHEN-NEW-FORM-INSTANCE, PU CALL_LOV_XRAY_CNTNR, VC.CNTNR_SEQ2.KEY-NEXT-ITEM, VC.PRE-QUERY, VC.SHOW_CNTNR_LOV.WHEN-BUTTON-PRESSED |
| P_CNTNR_SEQ | default (CHAR) / OLB | – | – | FORM.WHEN-NEW-FORM-INSTANCE, PU CALL_LOV_XRAY_CNTNR, VC.CNTNR_SEQ2.KEY-NEXT-ITEM, VC.PRE-QUERY, VC.SHOW_CNTNR_LOV.WHEN-BUTTON-PRESSED |
| P_MFST_DT | default (CHAR) / OLB | – | – | FORM.WHEN-NEW-FORM-INSTANCE, PU CALL_LOV_XRAY_CNTNR, VC.CNTNR_SEQ2.KEY-NEXT-ITEM, VC.PRE-QUERY, VC.SHOW_CNTNR_LOV.WHEN-BUTTON-PRESSED |
| P_MFST_NBR | default (CHAR) / OLB | – | – | FORM.WHEN-NEW-FORM-INSTANCE, PU CALL_LOV_XRAY_CNTNR, VC.CNTNR_SEQ2.KEY-NEXT-ITEM, VC.PRE-QUERY, VC.SHOW_CNTNR_LOV.WHEN-BUTTON-PRESSED |
| P_CNTNR_MRK | default (CHAR) / OLB | – | – | FORM.WHEN-NEW-FORM-INSTANCE, VC.POST-QUERY |
| P_MOSAFANEH | default (CHAR) / OLB | 0 | – | – |

### 12.1 :GLOBAL variables (15)

| Global | Read in | Written in |
|---|---|---|
| CG$HP_HFILE | DCLTN_ITEMS.KEY-HELP, E_VSSL_BL_ITEMS.KEY-HELP, FORM.KEY-HELP, SEA_DLVY_ITEMS.KEY-HELP, VBI.KEY-HELP, VC.KEY-HELP … (+1) | DCLTN_ITEMS.KEY-HELP, E_VSSL_BL_ITEMS.KEY-HELP, FORM.KEY-HELP, SEA_DLVY_ITEMS.KEY-HELP, VBI.KEY-HELP, VC.KEY-HELP … (+1) |
| CG$HP_HPATH | DCLTN_ITEMS.KEY-HELP, E_VSSL_BL_ITEMS.KEY-HELP, FORM.KEY-HELP, SEA_DLVY_ITEMS.KEY-HELP, VBI.KEY-HELP, VC.KEY-HELP … (+1) | FORM.PRE-FORM |
| CG$QUERY_MODE | FORM.KEY-MENU, FORM.ON-POPULATE-DETAILS, FORM.WHEN-NEW-BLOCK-INSTANCE, PU CG$WHEN_NEW_FORM_INSTANCE | PU CG$WHEN_NEW_FORM_INSTANCE |
| CNTNR_PORT_CD | VC.PRE-QUERY | – |
| CNTNR_SEQ | PU CALL_LOV_XRAY_CNTNR, VC.SHOW_CNTNR_LOV.WHEN-BUTTON-PRESSED | – |
| CURRENT_DT | FORM.PRE-FORM | FORM.PRE-FORM |
| CURRENT_VER | FORM.PRE-FORM | FORM.PRE-FORM |
| CURRENT_VERSION | – | FORM.PRE-FORM |
| EXE_QUERY_NOW | VC.PRE-QUERY | FORM.WHEN-NEW-FORM-INSTANCE, PU CALL_LOV_XRAY_CNTNR, VC.CNTNR_SEQ2.KEY-NEXT-ITEM, VC.PRE-QUERY, VC.SHOW_CNTNR_LOV.WHEN-BUTTON-PRESSED |
| EXIT | TOOLBAR.EXIT.WHEN-BUTTON-PRESSED | – |
| GET_DCLTN_ITEM_NOW | FORM.WHEN-NEW-ITEM-INSTANCE | FORM.WHEN-NEW-FORM-INSTANCE, FORM.WHEN-NEW-ITEM-INSTANCE, PU CALL_LOV_XRAY_CNTNR, SEA_DLVY_ITEMS.POST-QUERY, VC.CNTNR_SEQ2.KEY-NEXT-ITEM, VC.SHOW_CNTNR_LOV.WHEN-BUTTON-PRESSED |
| MFST_DT | PU CALL_LOV_XRAY_CNTNR, VC.SHOW_VSL_MNFST.WHEN-BUTTON-PRESSED | – |
| MFST_NBR | PU CALL_LOV_XRAY_CNTNR, VC.SHOW_VSL_MNFST.WHEN-BUTTON-PRESSED | – |
| MFST_TYPE | PU CALL_LOV_XRAY_CNTNR | – |
| SYSTEM_OBJ | PU EXECUTE_FUNCTION | PU EXECUTE_FUNCTION (DEFAULT_VALUE) |

### 12.2 :SYSTEM variables (15)

| Variable | Used in |
|---|---|
| BLOCK_STATUS | FORM.KEY-CLRBLK, FORM.KEY-CLRREC |
| COORDINATION_OPERATION | FORM.ON-CLEAR-DETAILS |
| CURRENT_FORM | TOOLBAR.EXIT1.WHEN-BUTTON-PRESSED |
| CURSOR_BLOCK | DCLTN_ITEMS.CTRY_CD.KEY-LISTVAL, DCLTN_ITEMS.DCLTN_ISN.KEY-LISTVAL, DCLTN_ITEMS.FINAL_TARIFF_CD.KEY-LISTVAL, DCLTN_ITEMS.INV_MSR_UNIT.KEY-LISTVAL, DCLTN_ITEMS.INV_QTY.KEY-LISTVAL, DCLTN_ITEMS.ITEM_DESC.KEY-LISTVAL … (+57) |
| CURSOR_ITEM | DCLTN_ITEMS.CTRY_CD.KEY-LISTVAL, DCLTN_ITEMS.DCLTN_ISN.KEY-LISTVAL, DCLTN_ITEMS.FINAL_TARIFF_CD.KEY-LISTVAL, DCLTN_ITEMS.INV_MSR_UNIT.KEY-LISTVAL, DCLTN_ITEMS.INV_QTY.KEY-LISTVAL, DCLTN_ITEMS.ITEM_DESC.KEY-LISTVAL … (+60) |
| CURSOR_RECORD | DCLTN_ITEMS.CTRY_CD.KEY-LISTVAL, DCLTN_ITEMS.DCLTN_ISN.KEY-LISTVAL, DCLTN_ITEMS.FINAL_TARIFF_CD.KEY-LISTVAL, DCLTN_ITEMS.INV_MSR_UNIT.KEY-LISTVAL, DCLTN_ITEMS.INV_QTY.KEY-LISTVAL, DCLTN_ITEMS.ITEM_DESC.KEY-LISTVAL … (+54) |
| CURSOR_VALUE | SEA_DLVY_ITEMS.DCLTN_DT.WHEN-VALIDATE-ITEM, SEA_DLVY_ITEMS.DO_ISS_DT2.WHEN-VALIDATE-ITEM, TITLE.SYSTEM_DATE.WHEN-VALIDATE-ITEM, VC.MFST_DT3.WHEN-VALIDATE-ITEM |
| FORM_STATUS | FORM.KEY-CLRFRM, TOOLBAR.SAVE.WHEN-BUTTON-PRESSED |
| MASTER_BLOCK | FORM.ON-CLEAR-DETAILS |
| MESSAGE_LEVEL | PU SHOW_IMAGE, VC.ON-POPULATE-DETAILS |
| MODE | DCLTN_ITEMS.CTRY_CD.KEY-LISTVAL, DCLTN_ITEMS.DCLTN_ISN.KEY-LISTVAL, DCLTN_ITEMS.FINAL_TARIFF_CD.KEY-LISTVAL, DCLTN_ITEMS.INV_MSR_UNIT.KEY-LISTVAL, DCLTN_ITEMS.INV_QTY.KEY-LISTVAL, DCLTN_ITEMS.ITEM_DESC.KEY-LISTVAL … (+56) |
| TAB_NEW_PAGE | FORM.WHEN-TAB-PAGE-CHANGED |
| TRIGGER_BLOCK | FORM.KEY-CLRBLK, FORM.KEY-CLRREC, FORM.KEY-CQUERY, FORM.ON-CLEAR-DETAILS |
| TRIGGER_ITEM | SEA_DLVY_ITEMS.DCLTN_DT.WHEN-VALIDATE-ITEM, SEA_DLVY_ITEMS.DO_ISS_DT2.WHEN-VALIDATE-ITEM, TITLE.SYSTEM_DATE.WHEN-VALIDATE-ITEM, VC.MFST_DT3.WHEN-VALIDATE-ITEM |
| TRIGGER_RECORD | DCLTN_ITEMS.POST-QUERY, E_VSSL_BL_ITEMS.POST-QUERY, SEA_DLVY_ITEMS.POST-QUERY, VBI.POST-QUERY, VC.POST-QUERY |


## 13. Menu & Security


## 14. Risk Assessment


## 15. Open Questions / Missing Sources

