# SPSS2151 – APEX Page Specification (step 03)

- **Form:** SPSS2151 (حركة الحاويات – ملف حركة الحاويات الرئيسي) → application **203530**, page **2151** (`SPSS2151`), page group `SPSS`
- **Package:** `SPSS2151` 001 · **Generator:** `scripts/gen_apex_spss2151.py` · **Export:** `apex/SPSS2151/f345_spss2151.sql`
- **Author / date:** Claude Code, 2026-11-30 · **Status:** NOT IMPORTED

## 1. Pages

| Page | Name / alias | Mode | Source |
|---|---|---|---|
| 2151 | SPSS2151 | normal (template Zatca-Minimal_No_Navigation, class `zf`) | SPSS2151.fmb (window CGSO$WINDOW_1, canvas CG$PAGE_1) |

No search page `215101`: the block has no LOV form and the grid itself is searched (page 0 بحث finds no `215101` and
shows nothing, as SPSS2140).

## 2. Page 2151 layout

| Seq | Region (Static ID) | Type / template | Source |
|---|---|---|---|
| 5 | الهيدر (`CNTNRS_MOVMENTS_HERO`) | Static, Hero | OLB TITLE → hero title `FORMS_APX.HEADER_TITLE` (default «حركة الحاويات») |
| 10 | حركة الحاويات (`CNTNRS_MOVMENTS`) | read-only Interactive Grid, template Standard, `cg-card cg-grid`, `t-Region--noPadding`; **Requires Filter**, toolbar search + column filters, 10 rows per page | block CNTNRS_MOVMENTS |

## 3. Grid columns and items

Grid CNTNRS_MOVMENTS – query `cntnrs_movments m LEFT JOIN sd_ports p` (POST-QUERY), no WHERE (as Forms), report sorting
CNTNR_MOV_ISN DESC, MOVING_TIME DESC (Forms ORDER BY, `scripts/ig_sort.py`):

| Column | Type | Heading | Source |
|---|---|---|---|
| ROW_ID | Hidden, primary key | – | ROWID |
| PORT_CD | Display Only (NUMBER) | رقم الجمرك | CNTNRS_MOVMENTS.PORT_CD |
| DSP_PORT_NAME | Display Only | اسم الجمرك | POST-QUERY: SD_PORTS.PORT_NAME |
| CNTNR_MOV_ISN | Display Only (NUMBER) | مسلسل | CNTNRS_MOVMENTS.CNTNR_MOV_ISN |
| CNTNR_MRK | Display Only | رقم الحاوية | CNTNRS_MOVMENTS.CNTNR_MRK |
| CNTNR_TYPE_CD | Display Only (NUMBER, code) | نوع الحاوية | CNTNRS_MOVMENTS.CNTNR_TYPE_CD (LOV CGFK$ = codes) |
| MOVING_TIME | Display Only (DATE, mask DD-MM-YYYY HH24:MI) | التاريخ | CNTNRS_MOVMENTS.MOVING_TIME |
| CNTNR_LOC | Select List `LOV_CNTNR_LOC` (meaning) | موقع الحاوية | List Item, CG_REF_CODES CNTNR_LOC |
| RESOURCE_REC | Select List `LOV_CNTNR_RESOURCES` (meaning) | مصدر السجل | List Item, CG_REF_CODES CNTNR_RESOURCES |

Hidden page items: `P2151_MODULE_ID` (protected), `P2151_HERO_TITLE`.

## 4. Page 0 toolbar

`CREATE` / `SAVE` / `DELETE` are refused (`PRE_INSERT` / `PRE_UPDATE` / `PRE_DELETE` messages: Insert / Update / Delete
Allowed = false); `SEARCH` → no search page; `CLEAR` = KEY-CLRFRM; `FUNCS` → no function.

## 6. Shared components (new)

LOVs `LOV_CNTNR_LOC` (`LOV_APX.REFERENCE_CODES(P_DOMAIN => 'CNTNR_LOC')`) and `LOV_CNTNR_RESOURCES`
(`LOV_APX.REFERENCE_CODES(P_DOMAIN => 'CNTNR_RESOURCES')`) – no LOV_APX change. No application item, no Text Message.

## 7. Validations

None (no item is entered).

## 8. Processes (page 2151)

| Point / seq | Name | Code | Condition |
|---|---|---|---|
| Before Header 40 | PARAMETERS | `FORMS_APX.GET_MODULE_ID` | – |
| Before Header 100 | HEADER TITLE | `FORMS_APX.HEADER_TITLE` | – |
| After Submit 10 | PRE-INSERT | `SPSS2151.PRE_INSERT` (refused) | request CREATE |
| After Submit 20 | PRE-UPDATE | `SPSS2151.PRE_UPDATE` (refused) | request SAVE |
| After Submit 30 | PRE-DELETE | `SPSS2151.PRE_DELETE` (refused) | request DELETE |

## 10. Dynamic actions

None. JavaScript (CLAUDE.md 4c.2): none.

## 12. Branch

After processing → page 2151 with `#SUCCESS_MSG#`.

## 13. Deviations from Forms (SUGGESTION – business confirmation)

| # | Forms | APEX |
|---|---|---|
| D1 | the form opens without a query; EXECUTE_QUERY without criteria fetches every movement | the grid Requires Filter: rows appear after a toolbar search or a column filter (no "all rows" query of the whole table) – open question 1 |
| D2 | query by example in the block items (ENTER-QUERY, PORT_CD general LOV form, calendar on MOVING_TIME) | grid toolbar search and column filters (equals / contains / date ranges) |
| – | kept as Forms | no WHERE clause (all ports), ORDER BY CNTNR_MOV_ISN DESC, MOVING_TIME DESC, container type shown as code |

## 14. Traceability (Forms object → APEX)

