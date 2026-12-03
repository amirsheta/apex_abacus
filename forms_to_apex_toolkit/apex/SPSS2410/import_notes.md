# SPSS2410 – import notes (step 04)

> ⚠️ **REVIEW BEFORE IMPORT.** Generated `wwv_flow_api` code is not an officially supported way to build APEX
> applications. Import into a **DEV** workspace first, back up application 203530, inspect pages 2410 / 241001.

| Item | Value |
|---|---|
| Form | SPSS2410 (`forms/SPSS/SPSS2410_fmb.xml`) – الزيادة والنقص في أصناف البوالص الواردة |
| Component export | `apex/SPSS2410/f345_spss2410.sql` (placeholders; **not imported on its own**) |
| Full application | `apex/f203530_full.sql` (f345 + SUPPORT_ENTRY + SPSS1100 … 1900 + SPSS2110 … SPSS2151 + SPSS2210 + SPSS2220 + SPSS2400 + SPSS2410), rebuilt by `scripts/build_full_app.py --app-id=203530 --alias=SPSS --shift-ids=921264923435127660` with every SPSS export up to `apex/SPSS2410/f345_spss2410.sql` (pages added: … 02410, 241001) – 5,048 ids, 56 pages, no duplicate, no undefined id, no duplicate page alias |
| Generator | `scripts/gen_apex_spss2410.py` (design data + generator; re-run after a change, never edit the `.sql`). Last run: `work/SPSS2410/step04/generator_output.txt` (`problems: none`) |
| Design | `analysis/SPSS2410/SPSS2410_apex_page_spec.md` (§14 from `work/SPSS2410/step03/build_trace.py`) |
| Package | `LIB_APX_USR.SPSS2410` **001** – NOT COMPILED (`plsql/SPSS2410/spss2410_spec.sql`, `_body.sql`); `LOV_APX` 012 unchanged |
| Registry | `registry/SPSS2410_registry.sql` (421 objects: MAPPED 66, DROPPED 355) |
| Status | NOT IMPORTED |

## 1. Contents

2 pages: **2410** (Form region VSSL_BL_ITEMS, key ROWID, fetch only; SAVE / DELETE through the package) and **241001** (search = LOV
form LOV_VSSL_BL_ITEMS: the items of the BL). New LOV `LOV_BL_ITEM_VARIANCE_STATUS`. Reuses the page group SPSS and `LOV_MFST_TYPES`
(SPSS2110). No application item, no Text Message, no function.

## 2. Before import

1. Compile `plsql/SPSS2410/spss2410_spec.sql` and `spss2410_body.sql` as LIB_APX_USR. Grants to LIB_APX_USR: SELECT on VSSL_BLS,
   VSSL_MFSTS, VSSL_CNTNRS, CNTNR_TYPES, SD_PORTS, SHIPS, SEA_GOODS_TYPES, PKG_TYPES, SEA_DLVY_ITEMS, TRANSHP_ITEMS,
   DEC_SEA_CRGO_DTL_LNK, SMPL_ITEMS, BA_STRG_REQ_ITEMS, BL_ITEM_ENTRIES, BL_ITEM_ENTRS_SUM_VW, DCLTN_INSPTN_POSES,
   SHPMTS_TRNFR_ITEMS; SELECT, UPDATE on VSSL_BL_ITEMS.
2. The parsing schema reads VSSL_BL_ITEMS (Form region fetch, search page), VSSL_BLS, VSSL_CNTNRS (search page) and CG_REF_CODES
   (LOV); it writes nothing directly (the package updates).
3. Import `apex/f203530_full.sql` only (no per-page import file).

## 3. How to test

- From SPSS2400, open a penalty BL and run the function OPEN_ITEMS_FRM: page 2410 shows the BL (port, manifest, vessel, BL number)
  and an empty item; the variance fields are read only.
- Type an item sequence: not in the BL → 18-219; else the item is queried (names of goods type, container, package type).
- Item sequence Popup LOV (replaces BLI_LOV_BUT, 2026-12-02): every item of the BL (LOV_APX 019, P_STORED_ONLY N); choosing one opens the item.
  Page 0 SEARCH: every item of the BL; the sequence link opens the item.
- Variance type against the BL penalty status (excess BL → 3 / 4, full shortage → 1, partial shortage → 2, else 18-221). Types 1 / 3
  copy the actual quantity / weight and lock them; types 2 / 4 unlock them: a value ≥ the actual one → 18-223 / 18-226.
- SAVE → «تم الحفظ بنجاح»; re-open the item: the values are stored. CREATE → refused (D1).
- DELETE: an item with delivery / transhipment / declaration / sample / storage rows → CIC_AMSG 5 text; else the variance is cleared (D2).
- CLEAR: the page loses the caller BL (D4).

## 4. Differences from Forms

Deviations D1–D5 of the page spec §13, pending business confirmation (D2 changes data compared with Forms, where "delete" posted nothing).

## 5. Parameters not shown by f345 (check in Page Designer)

- DA action client-side condition p_client_condition_type EQUALS / p_client_condition_element / p_client_condition_expression (Submit EXECUTE_QUERY only when P2110_MFST_EXISTS = Y; not in f345 / f202604)
- DA client-side condition p_triggering_condition_type / p_triggering_expression (not in f345)
- IG link column to a modal page (p_link_target f?p=...): APEX opens it as a dialog
- NATIVE_SUBMIT_PAGE attributes 01 / 02 (f202604 shows the same pair for DELETE)
- Popup LOV p_attribute_04 Manual Entry Y / p_attribute_05 Search As You Type Y (f202604 shows 04 N / 05 Y; the Forms key item is also typed)
- button DA: p_triggering_button_id (as page 113001 SEARCH; IMPR1110 uses it)
- create_page_computation EXPRESSION / PLSQL (as SUPPORT_ENTRY P9001_HIJRI_DATE_FORMAT)
- non-editable NATIVE_FORM region (p_is_editable false) with ROWID key and NATIVE_FORM_INIT; the save is a package call (only the three variance columns), not NATIVE_FORM_DML
- p_read_only_when2 => PLSQL with p_read_only_when_type => EXPRESSION (f345 shows the pattern only for p_display_when)
- shared LOV p_source_type 'FUNC_BODY_RETURNING_SQL' with the function body in p_lov_query (no function-body LOV in f345 or the real 21.2 export f202604; p_function_body_language left out = PL/SQL)
