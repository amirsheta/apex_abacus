# SPSS3142 – import notes (application 203530)

| Item | Value |
|---|---|
| Form | SPSS3142 (module `SPSS3142_CNTRL`) – طلبات إخراج الحاويات من الجمرك – exit twin of SPSS3141 |
| Component export | `apex/SPSS3142/f345_spss3142.sql` (REVIEW BEFORE IMPORT, 4 placeholders) – not imported on its own |
| Full application | `apex/f203530_full.sql`, rebuilt 2026-12-02 by `scripts/build_full_app.py --app-id=203530 --alias=SPSS --shift-ids=921264923435127660` with SUPPORT_ENTRY + every SPSS export up to `apex/SPSS3142/f345_spss3142.sql` (pages added: … 03141, 314101, 03142, 314201) – 5,750 ids (76 new), 67 pages, no duplicate, no undefined id, none shared with `f202530_full.sql`, no duplicate page alias / LOV name / Text Message |
| Generator | `scripts/gen_apex_spss3142.py` (cloned from `gen_apex_spss3141.py`; re-run after a change, never edit the `.sql`). Last run: `work/SPSS3142/step04/generator_output.txt` (`problems: none`) |
| Design | `analysis/SPSS3142/SPSS3142_apex_page_spec.md` (§14 from `work/SPSS3142/step03/build_trace.py`) |
| Packages | `LIB_APX_USR.SPSS3142` **001** – NOT COMPILED (`plsql/SPSS3142/spss3142_spec.sql`, `_body.sql`); `LOV_APX` 014 unchanged |
| Registry | `registry/SPSS3142_registry.sql` (386 objects: MAPPED 43, DROPPED 343) |
| Status | NOT IMPORTED |

## 1. Contents

2 pages: **3142** (Form region CNTNRS_IN_OUT_REQUEST, insert / status update) and **314201** (search = the exit
requests of the user's port). **No new shared component**: it reuses `LOV_REPS`, `LOV_CNTNR_REQ_TYPE`,
`LOV_IN_OUT_CNTNR_STAT` and the Text Messages `COCUSTOMS_PK` / `COCUSTOMS_REP_FK` / `COCUSTOMS_CNTT_FK` (SPSS3141),
`LOV_SD_PORTS` (SPSS1900), `LOV_CNTNR_TYPES` (SPSS2120) and the page group SPSS. No application item, dialog or drawer
function.

**SPSS3141 changed too (2026-12-02):** the shared `LOV_REPS` now lists the representatives of `P_CURR_PORT_CD` instead of
`P3141_PORT_CD` (which is empty on page 3142), and `P3141_REP_NBR` no longer submits `P3141_PORT_CD` – spec D5.
`apex/SPSS3141/f345_spss3141.sql` was regenerated (2 lines).

## 2. Before import

1. `LOV_APX` 014 (already needed by SPSS3141).
2. Compile `plsql/SPSS3142/spss3142_spec.sql` then `spss3142_body.sql` as LIB_APX_USR (grants: SELECT on
   CNTNRS_IN_OUT_REQUEST, SD_PORTS, REPS, CNTNR_TYPES; EXECUTE on GNRL, SEA_SHPMT).
3. The parsing schema CUSTOMS needs SELECT / INSERT / UPDATE on `CNTNRS_IN_OUT_REQUEST` (Process form) and SELECT on
   SD_PORTS, REPS, CNTNR_TYPES, CG_REF_CODES (search page) – same as SPSS3141.
4. Import `apex/f203530_full.sql` only (no per-page import file).

## 3. How to test

- Open 3142: the port is the user's port with its name; request type 2 (طلب اخراج حاوية من الجمرك), shown read only (D3),
  and status 1 by default. Choose a representative (list = the user's port) and a container type.
- CREATE: serial from `GNRL.GET_SEQUENCE_VALUE(P_CURR_PORT_CD, 'CNTNR_IN_OUT_REQ_SEQ')`, «تم الحفظ بنجاح»; the record stays
  shown with type 2 (`PRE_INSERT` sets it even if another value is posted).
- Page 0 SEARCH lists the exit requests (type 2) of the user's port only; open one: every item read only except the status.
- Change the status to 2 (تمت الموافقة) and SAVE: one container movement `SEA_SHPMT.CNTNR_MOVMENT(…, 3, 9, …)`. Reopen:
  the status is read only; status 3 (رفض) adds no movement.
- A URL with the ROWID of an entry request or of another port's request opens an empty page (key check).
- DELETE → «لا يمكن حذف طلب الحاوية».
- SPSS3141 regression: the representative list still shows the user's port's representatives.

## 4. Differences from Forms (pending business confirmation)

D1 – D5 of the page spec §13: port restricted by a validation and defaulted, active container types only, request
type locked to 2 (D3, user decision 2026-12-02), new refusal texts, `LOV_REPS` by `P_CURR_PORT_CD`.

## 5. Parameters not shown by f345 (uncertain)

See `work/SPSS3142/step04/uncertain.json` – the same list as SPSS3141 without the Text Message / LOV creation entries.
