# SPSS3140 – import notes (step 04)

> ⚠️ **REVIEW BEFORE IMPORT.** Generated `wwv_flow_api` code is not an officially supported way to build APEX
> applications. Import into a **DEV** workspace first, back up application 203530, inspect pages 3140 / 314001.

| Item | Value |
|---|---|
| Form | SPSS3140 (`forms/SPSS/SPSS3140_fmb.xml`) – دخول الحاويات - الصادر (export container entry by the gate) |
| Component export | `apex/SPSS3140/f345_spss3140.sql` (placeholders; **not imported on its own**) |
| Full application | `apex/f203530_full.sql`, rebuilt 2026-12-02 by `scripts/build_full_app.py --app-id=203530 --alias=SPSS --shift-ids=921264923435127660` with SUPPORT_ENTRY + every SPSS export up to `apex/SPSS3140/f345_spss3140.sql` (pages added: … 03140, 314001) – 5,589 ids (148 new, none removed), 63 pages, no duplicate, no undefined id, none shared with `f202530_full.sql`, no duplicate page alias / LOV name |
| Generator | `scripts/gen_apex_spss3140.py` (helpers / checks from `gen_apex_spss3130.py`; design data + generator; re-run after a change, never edit the `.sql`). Last run: `work/SPSS3140/step04/generator_output.txt` (`problems: none`) |
| Design | `analysis/SPSS3140/SPSS3140_apex_page_spec.md` (§14 from `work/SPSS3140/step03/build_trace.py`) |
| Packages | `LIB_APX_USR.SPSS3140` **001** – NOT COMPILED (`plsql/SPSS3140/spss3140_spec.sql`, `_body.sql`); `LIB_APX_USR.LOV_APX` **013** (`plsql_templates/lov_apx.sql`, previous version `rollback/LOV_APX/v012/`) |
| Registry | `registry/SPSS3140_registry.sql` (462 objects: MAPPED 60, DROPPED 402) |
| Status | NOT IMPORTED |

## 1. Contents

2 pages: **3140** (container number → query-only container VC, read-only grid VBI of its BL items, entry data
BL_ITEM_ENT) and **314001** (search = the open export containers of the typed number). New shared LOVs
`LOV_BA_OUT_REQS` and `LOV_BA_OUT_ITEMS` (LOV_APX 013); reuses the page group SPSS and `LOV_BL_ITEM_ENTRY_LOC`
(SPSS3120). No application item, Text Message or list dialog.

## 2. Before import

1. Compile `plsql_templates/lov_apx.sql` (LOV_APX 020; 013 created the SPSS3140 lists) and grant the parsing schema SELECT on `BA_OUT_REQS_VW`,
   `BA_OUT_ITEMS`, `BA_STRG_REQ_ITEMS` (the Popup LOV queries run there).
2. Compile `plsql/SPSS3140/spss3140_spec.sql` then `spss3140_body.sql` as LIB_APX_USR (grants: see the spec header –
   SELECT / UPDATE on VSSL_CNTNRS, SELECT / INSERT / DELETE on BL_ITEM_ENTRIES, EXECUTE on ACTIVITY_DB, GNRL, SEA_SHPMT,
   EDI_TRG, LIB_USR.PRTL_NEBRAS_SERVICES …).
3. The parsing schema reads VSSL_CNTNRS, VSSL_BL_ITEMS, VSSL_BLS, DECLARATIONS, IMPORTERS, CNTNR_TYPES (grid VBI, search page).
4. Add the functions `ALLOW_CNTNR_ENTRY` / `DELET_CONTNR_ENTRY` of module SPSS3140 to the f345 Page Functions data
   (SC_SYSTEM_OBJECTS / role privileges), as in Forms.
5. Import `apex/f203530_full.sql` only (no per-page import file).

## 3. How to test

- Open 3140, type a container number (`%` allowed, LIKE) and leave the field: the newest open export container
  (manifest type 2 / 6, status 0) is shown with its BL items; none → «لا توجد حاوية صادر مفتوحة بهذا الرقم»; page 0
  SEARCH lists every container of that number (D1).
- A container that already has an entry: page-load alert «هذه الحاوية تم تسجيل خروجها من البوابة من قبل».
- ENTRY_DT defaults to today (Hijri); ENTRY_LOC_CD 4 (منطقة الايداع) shows the exit request items: choose a request in
  the Popup LOV → number and date are filled from the row (Additional Outputs; a request already on a delivery order →
  alert, the request is cleared), then the OUT_ITEM_SEQ Popup LOV opens by itself to choose the item.
- Drawer ALLOW_CNTNR_ENTRY: the checks (24HOURSEXP, 18-218 / 995 / 996 / 997, entry fields, already entered, delivery
  order release) then one BL_ITEM_ENTRIES row per item, activities 18-5-40 / 18-24-1, «تمت العملية بنجاح» (+ X-ray notice).
  Running it again → «لا يمكن إستخدام هذه الوظيفة حيث تم خروج الحاوية من قبل».
- Drawer DELET_CONTNR_ENTRY: «تم حذف دخول الحاوية» (or the released-declaration refusal); without an entry →
  «لا يمكن إستخدام الوظيفة .. حيث لم يتم إدخال الحاوية بعد!».

## 4. Differences from Forms (pending business confirmation)

D1 – D10 of the page spec §5: several containers (newest + search page), JOIN_EXP_DEC_DATA on every grid row, request
date = newest date of the number, OUT_ITEM_SEQ Popup LOV (LOV_BA_OUT_ITEMS missing), delete of every item of the
container, one transaction, container kept after the function, SADR_INI skipped without a declaration, no port filter
on 314001, POST-QUERY alerts at every page load.

## 5. Parameters not shown by f345 (uncertain)

See `work/SPSS3140/step04/uncertain.json` – notably the IG Selection Change DA, the action client condition NOT_NULL
of the JS alert, NATIVE_SHOW / HIDE / CLEAR on items, the Popup LOV items on function-body LOVs with column definitions,
the query-only Form region.
- Popup LOV p_attribute_10 Additional Outputs COLUMN:ITEM,... (21.2 plugin attribute 10 confirmed in apex_21.2 f4411.sql; not used in f345 / f202604)
