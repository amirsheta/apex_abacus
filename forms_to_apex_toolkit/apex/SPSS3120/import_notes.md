# SPSS3120 – import notes (step 04)

> ⚠️ **REVIEW BEFORE IMPORT.** Generated `wwv_flow_api` code is not an officially supported way to build APEX
> applications. Import into a **DEV** workspace first, back up application 203530, inspect pages 3120 / 312001 / 9014.

| Item | Value |
|---|---|
| Form | SPSS3120 (`forms/SPSS/SPSS3120_fmb.xml`) – إدخال أصناف بوالص الصادر |
| Component export | `apex/SPSS3120/f345_spss3120.sql` (placeholders; **not imported on its own**) |
| Full application | `apex/f203530_full.sql` (f345 + SUPPORT_ENTRY + SPSS1100 … 1900 + SPSS2110 … SPSS2151 + SPSS2210 + SPSS2220 + SPSS2400 + SPSS2410 + SPSS3120), rebuilt by `scripts/build_full_app.py --app-id=203530 --alias=SPSS --shift-ids=921264923435127660` with every SPSS export up to `apex/SPSS3120/f345_spss3120.sql` (pages added: … 03120, 312001, 09014) – rebuilt 2026-12-02 with every SPSS export up to SPSS4130: 6,207 ids, 71 pages, no duplicate, no undefined id, no duplicate page alias / Text Message / LOV name |
| Generator | `scripts/gen_apex_spss3120.py` (design data + generator; re-run after a change, never edit the `.sql`). Last run: `work/SPSS3120/step04/generator_output.txt` (`problems: none`) |
| Design | `analysis/SPSS3120/SPSS3120_apex_page_spec.md` (§14 from `work/SPSS3120/step03/build_trace.py`) |
| Package | `LIB_APX_USR.SPSS3120` **002** – NOT COMPILED (`plsql/SPSS3120/spss3120_spec.sql`, `_body.sql`; 001 in `rollback/SPSS3120/v001/`); **`LOV_APX` 017** (016 in `rollback/LOV_APX/v016/`) |
| Registry | `registry/SPSS3120_registry.sql` (500 objects: MAPPED 117, DROPPED 383) |
| Status | NOT IMPORTED |

## 1. Contents

3 pages: **3120** (Form region VSSL_BL_ITEMS, key ROWID, fetch only + editable grid BL_ITEM_ENTRIES saved by
`SPSS3120.BL_ITEM_ENTRIES_SAVE_ROW`; MFST_NBR / BL_SEQ / ITEM_SEQ are Popup LOVs on the column items = the LOV forms
LOV_VSSL_MFSTS / LOV_VSSL_BLS / LOV_VSSL_BL_ITEMS, Additional Outputs fill the other values of the chosen row with no second
lookup, cascading type → manifest → BL → item – 2026-12-02, user request; LOV_APX 021, package SPSS3120 003 = comments), **312001** (page 0 SEARCH: the BL items of the
export manifests of the port) and **9014** (list dialog LOV_BL_ENTRD_ITEMS). New LOVs `LOV_MANIFEST_NUMBERS`, `LOV_MANIFEST_BLS`, `LOV_MANIFEST_BL_ITEMS` (LOV_APX 017), `LOV_EXPORT_MFST_TYPES`
(static), `LOV_ENTRY_TYPES`, `LOV_BL_ITEM_ENTRY_LOC`; Text Messages `BIN_PK`, `BIN_VBI_FK`. Reuses the page group SPSS. No
application item. 4 drawer functions (DSP_ITEM_ENTRS, DSP_DT_ENTRS, DSP_BL_ENTRS, ENTR_ALL_BL_ITEMS).

## 2. Before import

1. Compile `plsql_templates/lov_apx.sql` (LOV_APX 017) and `plsql/SPSS3120/spss3120_spec.sql` / `spss3120_body.sql` (002) as LIB_APX_USR. Grants to LIB_APX_USR: SELECT on VSSL_BLS,
   VSSL_MFSTS, VSSL_CNTNRS, VSSL_CNTNR_INSPCTS, BL_OWNERS, SHPG_AGNTS, CNTNR_TYPES, SD_PORTS, SHIPS, SEA_GOODS_TYPES, PKG_TYPES, DECLARATIONS,
   DCLTN_STATUS, STATS_DCLTNS, CG_REF_CODES, MSG_HDRS, VSSL_BL_ITEMS; SELECT, INSERT, UPDATE, DELETE on BL_ITEM_ENTRIES;
   EXECUTE on ACTIVITY_DB, GNRL, EDI_TRG, LIB_USR.PRTL_NEBRAS_SERVICES (and FORMS_APX).
2. The parsing schema reads VSSL_BL_ITEMS, BL_ITEM_ENTRIES (Form region / grid), VSSL_BLS, VSSL_MFSTS, SHIPS, VSSL_CNTNRS
   (search page, dialog 9014, Popup LOVs), BL_OWNERS, SHPG_AGNTS (LOV_MANIFEST_BLS) and CG_REF_CODES (LOVs); it writes nothing directly (the package saves).
3. The drawer shows the functions of SC_SYSTEM_OBJECTS for the module: the four codes must exist there for SPSS3120.
4. Import `apex/f203530_full.sql` only (no per-page import file).

## 3. How to test

- Open SPSS3120 from the menu: port = your port (readonly), manifest type 2 (صادر بضائع) or 6 (صادر ايداع).
- Manifest number: open its Popup LOV or type the number (typing opens the list searched by it; manifests of the port and
  type, newest first) and pick the manifest: the Hijri date and the vessel are filled at once (Additional Outputs). Change the
  manifest type → the manifest, BL and item are cleared (cascading LOVs); change the manifest → BL and item cleared.
- BL sequence: type it or pick it (BLs of the manifest; picking fills the BL number): no BL / no item → 18-440; else the first item of the BL opens.
- Item sequence: type it or pick it (items of the BL; picking fills description, mark, container seq / mark); the item checks below run, then the item opens.
- Type another item sequence: a BL not in review / without a printed declaration in an allowed state → 18-218 / 995 / 996 / 997
  and the item is not opened.
- Page 0 SEARCH: the BL items of the export manifests (narrowed by the typed manifest / BL); the item sequence link opens it.
- Open item: totals (entered / remaining quantity and weight) shown. A locked BL (24HOURSEXP not received, status 17 + EDI 2 …)
  shows the alert and the grid is read only; a SAVE with grid changes is refused with the same text.
- Grid: add an entry – quantity above the remaining one → 18-211, ≤ 0 → 18-212; weight above → 18-213, ≤ 0 → 18-214 (not for
  P_CLASS_CD 19); quantity = remaining → the weight becomes the remaining weight (and the reverse); type 1 → both remaining.
  SAVE → «تم الحفظ بنجاح»; ENTRY_DT = today, ENTRY_SEQ = next of the day; ACTIVITY rows 18-24-1 / 2 / 3; a received
  declaration sends DECINI once; a container marked for X-ray adds the notice to the message.
- Class 19: location 1 only (read only); class 22: default 3, another than 2 / 3 refused at SAVE (D3).
- Functions: DSP_ITEM_ENTRS / DSP_DT_ENTRS (select a saved row first) / DSP_BL_ENTRS open dialog 9014; ENTR_ALL_BL_ITEMS asks
  18-209, then adds one entry per item of the BL without an entry (save pending grid edits first – D4).
- DELETE on page 0 → refused (entries are deleted with the grid row action + SAVE).

## 4. Differences from Forms

Deviations D1–D7 of the page spec §13, pending business confirmation.

## 5. Parameters not shown by f345 (check in Page Designer)

- DA action client-side condition p_client_condition_type EQUALS / p_client_condition_element / p_client_condition_expression (Submit EXECUTE_QUERY only when P2110_MFST_EXISTS = Y; not in f345 / f202604)
- DA client-side condition p_triggering_condition_type / p_triggering_expression (not in f345)
- IG Selection Change DA: p_triggering_element_type REGION + p_bind_event_type 'NATIVE_IG|REGION TYPE|interactivegridselectionchange' (21.2 export form; not in f345)
- IG column default from a page item: p_default_type => ITEM + p_default_expression => P3120_ENTRY_LOC_DEFAULT
- IG column read-only condition EXPRESSION / PLSQL (p_readonly_for_each_row false: one test for the grid - MAKE_BLOCK_QUERY_ONLY, P_CLASS_CD 19, no container)
- IG column static default: p_default_type => STATIC + p_default_expression (Forms Initial Value)
- IG link column to a modal page (p_link_target f?p=...): APEX opens it as a dialog
- IG row validations: p_tabular_form_region_id + p_exec_cond_for_each_row + p_associated_column (as SPSS1600)
- NATIVE_ALERT with the text in p_attribute_01 (as page 1140; not in f345)
- NATIVE_IG_DML Target Type PL/SQL Code: p_attribute_01 => PLSQL_CODE, code in p_attribute_04 (as SPSS1600 / IMPR1140)
- NATIVE_SET_VALUE attributes 01 / 02 / 05 / 09 (not in f345; as IMPR1110)
- NATIVE_SHOW / NATIVE_HIDE / NATIVE_SET_FOCUS with p_affected_elements items (f345 hides a region only)
- NATIVE_SUBMIT_PAGE attributes 01 / 02 (f202604 shows the same pair for DELETE)
- Popup LOV p_attribute_04 Manual Entry Y / p_attribute_05 Search As You Type Y (f202604 shows 04 N / 05 Y; the Forms key items MFST_NBR / BL_SEQ / ITEM_SEQ are also typed)
- Popup LOV p_lov_cascade_parent_items + p_ajax_optimize_refresh Y (as the real 21.2 export f202604, page 2210 DCLTN_STA_CD)
- Popup LOV p_attribute_10 Additional Outputs COLUMN:ITEM,... (21.2 plugin attribute 10 confirmed in apex_21.2 f4411.sql; not used in f345 / f202604)
- button DA: p_triggering_button_id (as page 113001 SEARCH; IMPR1110 uses it)
- create_ig_report p_rows_per_page (Forms Records Displayed; not in f345; IMPR1120 / IMPR1140 use it)
- create_page_computation EXPRESSION / PLSQL (as SUPPORT_ENTRY P9001_HIJRI_DATE_FORMAT)
- editable IG with p_edit_operations i:u:d and Select List columns on shared LOVs (static and SQL)
- non-editable NATIVE_FORM region (p_is_editable false) with ROWID key and NATIVE_FORM_INIT
- page-load DA with a JavaScript-expression condition and NATIVE_ALERT text &P3120_ENTRIES_LOCKED. (substitution at render)
- shared LOV p_source_type 'FUNC_BODY_RETURNING_SQL' with the function body in p_lov_query (no function-body LOV in f345 or the real 21.2 export f202604; p_function_body_language left out = PL/SQL)
- wwv_flow_api.create_message (Text Message; f345 has none; IMPR1110 / IMPR1120 / IMPR1140 use it) - p_message_language ar-sa
- the package keeps one value in package state for the request (`g_inserted_page_pk`: the grid save inserted a row → POST-INSERT); check at UAT with connection pooling

## Update 2026-12-05: Popup LOV Additional Outputs (no second lookup)

The Popup LOV Additional Output targets are converted to readonly Text Fields (`scripts/page_popup_lov.py`). The self-check flags a change DA that still returns a target. There is no package change.
