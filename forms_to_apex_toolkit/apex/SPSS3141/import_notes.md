# SPSS3141 – import notes (application 203530)

| Item | Value |
|---|---|
| Form | SPSS3141 – طلبات إدخال الحاويات إلى الجمرك |
| Component export | `apex/SPSS3141/f345_spss3141.sql` (REVIEW BEFORE IMPORT, 4 placeholders) – not imported on its own |
| Full application | `apex/f203530_full.sql`, rebuilt 2026-12-02 by `scripts/build_full_app.py --app-id=203530 --alias=SPSS --shift-ids=921264923435127660` with SUPPORT_ENTRY + every SPSS export up to `apex/SPSS3141/f345_spss3141.sql` (pages added: … 03141, 314101) – 5,674 ids (85 new), 65 pages, no duplicate, no undefined id, none shared with `f202530_full.sql`, no duplicate page alias / LOV name |
| Generator | `scripts/gen_apex_spss3141.py` (cloned from `gen_apex_spss1900.py`, id scheme of `gen_apex_spss3140.py`; re-run after a change, never edit the `.sql`). Last run: `work/SPSS3141/step04/generator_output.txt` (`problems: none`) |
| Design | `analysis/SPSS3141/SPSS3141_apex_page_spec.md` (§14 from `work/SPSS3141/step03/build_trace.py`) |
| Packages | `LIB_APX_USR.SPSS3141` **001** – NOT COMPILED (`plsql/SPSS3141/spss3141_spec.sql`, `_body.sql`); `LIB_APX_USR.LOV_APX` **014** (`plsql_templates/lov_apx.sql`, previous version `rollback/LOV_APX/v013/`) |
| Registry | `registry/SPSS3141_registry.sql` (386 objects: MAPPED 43, DROPPED 343) |
| Status | NOT IMPORTED |

## 1. Contents

2 pages: **3141** (Form region CNTNRS_IN_OUT_REQUEST, insert / status update) and **314101** (search = the entry
requests). New shared LOVs `LOV_REPS` (LOV_APX 014), `LOV_CNTNR_REQ_TYPE`, `LOV_IN_OUT_CNTNR_STAT`; Text Messages
`COCUSTOMS_PK`, `COCUSTOMS_REP_FK`, `COCUSTOMS_CNTT_FK`. Reuses the page group SPSS, `LOV_SD_PORTS` (SPSS1900) and
`LOV_CNTNR_TYPES` (SPSS2120). No application item, list dialog or drawer function.

**2026-12-02 change (SPSS3142):** `LOV_REPS` lists the representatives of `P_CURR_PORT_CD` (was `P3141_PORT_CD`), so SPSS3142 can share it; `P3141_REP_NBR` no longer submits `P3141_PORT_CD`. Same rows, because a new request's port is always `P_CURR_PORT_CD` (D1). Export regenerated (`problems: none`).

## 2. Before import

1. Compile `plsql_templates/lov_apx.sql` (LOV_APX 014); the parsing schema needs SELECT on `REPS`.
2. Compile `plsql/SPSS3141/spss3141_spec.sql` then `spss3141_body.sql` as LIB_APX_USR (grants: SELECT on
   CNTNRS_IN_OUT_REQUEST, SD_PORTS, REPS, CNTNR_TYPES; EXECUTE on GNRL, SEA_SHPMT).
3. The parsing schema CUSTOMS needs SELECT / INSERT / UPDATE on `CNTNRS_IN_OUT_REQUEST` (Process form) and SELECT on
   SD_PORTS, REPS, CNTNR_TYPES, CG_REF_CODES (search page).
4. Import `apex/f203530_full.sql` only (no per-page import file).

## 3. How to test

- Open 3141: the port is the user's port with its name; request type 1 (shown read only, D3) and status 1 (انتظار موافقة) by default; the
  serial is empty. Choose a representative (list of the port) and a container type – the names appear.
- CREATE: the serial comes from `GNRL.GET_SEQUENCE_VALUE(P_CURR_PORT_CD, 'CNTNR_IN_OUT_REQ_SEQ')`, «تم الحفظ بنجاح».
  Another port → «هذا رقم الجمرك غير موجود» (D1); a duplicate key / unknown representative → the COCUSTOMS_* texts.
- Page 0 SEARCH lists every entry request; open one: every item read only except the status.
- Change the status to 2 (تمت الموافقة) and SAVE: one container movement (SEA_SHPMT.CNTNR_MOVMENT 5 → 8). Reopen: the
  status is read only; status 3 (رفض) adds no movement.
- DELETE → «لا يمكن حذف طلب الحاوية».

## 4. Differences from Forms (pending business confirmation)

D1 – D4 of the page spec §13: port restricted by a validation and defaulted, active container types only, request type
locked to 1 (D3, user decision 2026-12-02), new refusal texts.

## 5. Parameters not shown by f345 (uncertain)

See `work/SPSS3141/step04/uncertain.json` – notably the JET Date Picker with a time mask, the Read Only conditions
(EXPRESSION / PLSQL), Display Only name items set by FOS, `p_edit_operations` `i:u`.
