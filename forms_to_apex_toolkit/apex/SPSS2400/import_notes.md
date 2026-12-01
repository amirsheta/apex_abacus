# SPSS2400 – import notes (step 04)

> ⚠️ **REVIEW BEFORE IMPORT.** Generated `wwv_flow_api` code is not an officially supported way to build APEX
> applications. Import into a **DEV** workspace first, back up application 203530, inspect pages 2400 / 240001.

| Item | Value |
|---|---|
| Form | SPSS2400 (`forms/SPSS/SPSS2400_fmb.xml`) – محاضر الزيادة والنقص للبوالص الواردة (title SPSS2400_IN_PORTS) |
| Component export | `apex/SPSS2400/f345_spss2400.sql` (placeholders; **not imported on its own**) |
| Full application | `apex/f203530_full.sql` (f345 + SUPPORT_ENTRY + SPSS1100 … 1900 + SPSS2110 … SPSS2151 + SPSS2210 + SPSS2220 + SPSS2400), rebuilt by `scripts/build_full_app.py --app-id=203530 --alias=SPSS --shift-ids=921264923435127660` with every SPSS export up to `apex/SPSS2400/f345_spss2400.sql` (pages added: … 02400, 240001) – 4934 distinct ids, 52 pages |
| Generator | `scripts/gen_apex_spss2400.py` (design data + generator; re-run after a change, never edit the `.sql`). Last run: `work/SPSS2400/step04/generator_output.txt` (`problems: none`) |
| Design | `analysis/SPSS2400/SPSS2400_apex_page_spec.md` (§14 from `work/SPSS2400/step03/build_trace.py`) |
| Package | `LIB_APX_USR.SPSS2400` **001** – NOT COMPILED (`plsql/SPSS2400/spss2400_spec.sql`, `_body.sql`); `LOV_APX` **012** (new LOV_COLL_DURTNS; 011 in `rollback/LOV_APX/v011/`) |
| Registry | `registry/SPSS2400_registry.sql` (463 objects: MAPPED 98, DROPPED 365) |
| Status | NOT IMPORTED |

## 1. Contents

2 pages: **2400** (query-only Form region VSSL_BLS + editable Form region SEA_BL_ACTN_RPTS, i:u:d, shown for a penalty BL;
functions on the f345 drawer) and **240001** (search = LOV forms LOV_VSSL_BLS / LOV_VSSL_MFSTS). New LOVs `LOV_RESPONSIBLE_COMMET`,
`LOV_RPT_STA`, `LOV_COLL_DURTNS`; Text Messages `SBAR_SRT_FK_02291`, `SBAR_SDP_FK`, `SBAR_BR_FK`, `SBA_SBAR_FK`. Reuses the page group
SPSS and the LOVs `LOV_MFST_TYPES` (SPSS2110), `LOV_BL_STATUS`, `LOV_BL_STAGES`, `LOV_PNLTY_STATUS` (SPSS2120). No application item.

## 2. Before import

1. Compile `plsql_templates/lov_apx.sql` (LOV_APX 012), then `plsql/SPSS2400/spss2400_spec.sql` and `spss2400_body.sql` as
   LIB_APX_USR. Grants to LIB_APX_USR: SELECT on VSSL_BLS, VSSL_MFSTS, VSSL_BL_ITEMS, SD_PORTS, SHPG_AGNTS, BL_OWNERS, SEA_RPT_TYPES,
   BANKS, BANK_BRNCHS, BANK_RCPTS, COLL_DURTNS, SC_SYSTEM_OBJECTS, SC_PORT_SETTING; SELECT / INSERT / UPDATE / DELETE on
   SEA_BL_ACTN_RPTS, SEA_BL_ACTNS; UPDATE on VSSL_BLS, MFST_FRAMES, VSSL_CNTNRS; EXECUTE on GNRL, ACTIVITY_DB.
2. The parsing schema reads VSSL_BLS, BL_OWNERS, SHPG_AGNTS (search page), COLL_DURTNS, BANKS, BANK_BRNCHS, SD_PORTS (LOV) and
   writes SEA_BL_ACTN_RPTS (Process form).
3. Import `apex/f203530_full.sql` only (no per-page import file).

## 3. How to test

- Open 2400: the user's port (dry-port user: 30, entrable). Type a manifest number: one manifest → its date; none → 18-205;
  several → the search dialog 240001 with the BLs of those manifests. Type the BL sequence: none → 18-210, else the BL is queried.
- SEARCH (page 0): the BLs of the port; the BL sequence link opens it.
- Normal BL (حالة الغرامة = بوليصة عادية): no report region; drawer APPLY_EXCESS / APPLY_PART_SHORT / APPLY_FULL_SHORT (by BL
  status) ask the confirm (18-234 / 237 / 236) and set the penalty; the report region appears.
- Penalty BL without report: CREATE saves a report (number from SEA_BL_RPT_SEQ, today, type 5 / 6, status 1) and its action
  10 / 11; CANCEL_PNLTY is offered only before a report exists.
- Report status 1: edit and SAVE, DELETE, CD5_ACCEPT_RPT → status 2 (fields read only). Status 2: CD10 (job 1 / 2) → 1;
  CD15_PAYMT (fees > 0) → payment fields open; choose the bank branch, receipt and date, SAVE → checks 18-155 … 170 / 18-3,
  status 3. Status 3: CD20 (job 1) clears the receipt → 2.
- Caller: a function of another page passing P_MFST_PORT_CD, P_MFST_TYPE, P_MFST_NBR, P_MFST_DT, P_BL_SEQ (page_url) opens the BL.

## 4. Differences from Forms

Deviations D1–D8 of the page spec §13, pending business confirmation (D3: port 30 of a dry-port user kept, SPSS2220 decided
otherwise). Open: the module of OPEN_ITEMS_FRM and the report of PRNT_PNLTY_RPT (`<REPORT>_ARD`, TODO: MISSING SOURCE) come
from SC_SYSTEM_OBJECTS.FUN_MODULE at run time.

## 5. Parameters not shown by f345 (check in Page Designer)

- CALL_FUNCTION: APEX_PAGE.GET_URL of a module page; the report link opens in a new tab (as SPSS2210)
- DA action client-side condition p_client_condition_type EQUALS / p_client_condition_element / p_client_condition_expression (Submit EXECUTE_QUERY only when P2110_MFST_EXISTS = Y; not in f345 / f202604)
- DA client-side condition p_triggering_condition_type / p_triggering_expression (not in f345)
- IG link column to a modal page (p_link_target f?p=...): APEX opens it as a dialog
- NATIVE_SUBMIT_PAGE attributes 01 / 02 (f202604 shows the same pair for DELETE)
- create_page_computation EXPRESSION / PLSQL (as SUPPORT_ENTRY P9001_HIJRI_DATE_FORMAT)
- p_read_only_when2 => PLSQL with p_read_only_when_type => EXPRESSION (f345 shows the pattern only for p_display_when)
- query-only NATIVE_FORM region (p_is_editable false) with ROWID key and NATIVE_FORM_INIT
- region display condition EXPRESSION + p_plug_display_when_cond2 PLSQL (tab pages of SPSS2110)
- shared LOV p_source_type 'FUNC_BODY_RETURNING_SQL' with the function body in p_lov_query (no function-body LOV in f345 or the real 21.2 export f202604; p_function_body_language left out = PL/SQL)
- two native Form regions on one page (VSSL_BLS query only, SEA_BL_ACTN_RPTS i:u:d), each with its own NATIVE_FORM_INIT and the Process form NATIVE_FORM_DML of the editable one (p_region_id)
- wwv_flow_api.create_message (Text Message; f345 has none; IMPR1110 / IMPR1120 / IMPR1140 use it) - p_message_language ar-sa
