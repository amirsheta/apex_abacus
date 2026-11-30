# SPSS2150 – import notes (step 04)

> ⚠️ **REVIEW BEFORE IMPORT.** Generated `wwv_flow_api` code is not an officially supported way to build APEX
> applications. Import into a **DEV** workspace first, back up application 203530, inspect pages 2150 / 215001.

| Item | Value |
|---|---|
| Form | SPSS2150 (`forms/SPSS/SPSS2150_fmb.xml`) – طلبات إغلاق الحاويات (container closing requests) |
| Component export | `apex/SPSS2150/f345_spss2150.sql` (placeholders; **not imported on its own**) |
| Full application | `apex/f203530_full.sql` (f345 + SUPPORT_ENTRY + SPSS1100 … 1900 + SPSS2110 … SPSS2150), rebuilt by `scripts/build_full_app.py --app-id=203530 --alias=SPSS --shift-ids=921264923435127660 apex/SUPPORT_ENTRY/f345_support_entry.sql apex/SPSS1100/f345_spss1100.sql apex/SPSS1200/f345_spss1200.sql apex/SPSS1300/f345_spss1300.sql apex/SPSS1400/f345_spss1400.sql apex/SPSS1600/f345_spss1600.sql apex/SPSS1700/f345_spss1700.sql apex/SPSS1800/f345_spss1800.sql apex/SPSS1900/f345_spss1900.sql apex/SPSS2110/f345_spss2110.sql apex/SPSS2120/f345_spss2120.sql apex/SPSS2130/f345_spss2130.sql apex/SPSS2140/f345_spss2140.sql apex/SPSS2150/f345_spss2150.sql` – 3,949 ids, no duplicate, no undefined id, none shared with `f202530_full.sql`, no duplicate LOV / Text Message / application item |
| Generator | `scripts/gen_apex_spss2150.py` (design data + generator; re-run after a change, never edit the `.sql`). Last run: `work/SPSS2150/step04/generator_output.txt` (`problems: none`) |
| Design | `analysis/SPSS2150/SPSS2150_apex_page_spec.md` (§14 from `work/SPSS2150/step03/build_trace.py`) |
| Package | `LIB_APX_USR.SPSS2150` **001** – NOT COMPILED (`plsql/SPSS2150/spss2150_spec.sql`, `_body.sql`) |
| Registry | `registry/SPSS2150_registry.sql` (420 objects: MAPPED 48, DROPPED 372) |
| Status | NOT IMPORTED |

## 1. Contents

Page **2150**: hero, Form region CNTNR_CLOSING (update only) and the read-only grid CNTNR_CLOSING_DOC; page **215001**
search (CALL_ISN_LOV). New shared component: LOV `LOV_CLOSING_REQ_STAT` (`LOV_APX.REFERENCE_CODES` CLOSING_REQ_STAT – no
LOV_APX change). Reuses the page group SPSS. No application item, no Text Message, no drawer function.

## 2. Before import

1. Grants to LIB_APX_USR: SELECT / UPDATE on CNTNR_CLOSING and VSSL_CNTNRS; SELECT on CNTNR_CLOSING_DOC, SD_PORTS, REPS,
   CG_REF_CODES; EXECUTE on SEA_SHPMT and GNRL. Check the signatures of `SEA_SHPMT.CNTNR_CLOSE_RESPONSE`,
   `SEA_SHPMT.CNTNR_MOVMENT` and `GNRL.GET_CUSTOMS_SETTING(name, system)` (called as in Forms).
2. Compile `plsql/SPSS2150/spss2150_spec.sql` then `spss2150_body.sql` as LIB_APX_USR.
3. The parsing schema reads CNTNR_CLOSING / CNTNR_CLOSING_DOC and executes SPSS2150 (grid query).
4. Import `apex/f203530_full.sql` only (no per-page import file).

## 3. How to test

- Open 2150: empty request. Page 0 بحث → 215001 lists every request; a click opens it. Or type رقم الطلب (and the port):
  one request opens, several → search dialog, none → «لا يوجد طلب إغلاق بهذا الرقم».
- Request with status 1: change the status to 3 → سبب رفض الطلب opens; save without a reason → «يجب إدخال سبب الرفض».
  Status 2 → reason locked and cleared on save; VSSL_CNTNRS of the container gets CNTNR_STA_CD = 2 (+ movements when the
  setting CNTNR_MOVMENT_DM364 = 1); the Tabadul result message is shown.
- Request with status 2 / 3: status and reasons read only; only تاريخ الطلب can change (Hijri check), and a change
  re-sends the answer to Tabadul (as Forms). Saving without a change sends nothing.
- CREATE / DELETE on page 0 → refusal message.
- Documents grid: عرض المستند opens the `file:` URL in a new tab (see O1).

## 4. Deviations from Forms (SUGGESTION, business decision)

- **D1** the page opens empty (Forms: query on entry of every request) – search page / typed number.
- **D2** the Tabadul answer is sent after the row is updated (Forms: in PRE-UPDATE, before).
- **D3** no intermediate commit after the container movements (one page commit).
- **D4** the Tabadul text replaces the save message.
- **D5** documents: `file:` link instead of HOST (open question **O1**: browsers block `file:` links of an http page;
  a server download needs a database directory / web path).

## 5. Parameters not shown by f345 (check in Page Designer)

See `work/SPSS2150/step04/uncertain.json` (Form region edit operations `u`, Read Only conditions calling BOOLEAN
functions, function-body LOV, DA client conditions, link column `&DOC_URL.` target `_blank`).
