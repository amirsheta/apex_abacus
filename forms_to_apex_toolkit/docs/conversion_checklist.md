# SPSS form conversion — short checklist (2026-12-05)

Read this instead of the memory files. CLAUDE.md stays the standard; this lists the workflow and the rules that no script
checks. Everything marked *(script)* is enforced by the generator self-check or `build_full_app.py`: do not re-read its
memory note, just keep the call in the generator.

## Workflow (one form per session)
1. `python3 scripts/forms_digest.py forms/SPSS/<FORM>_fmb.xml work/<FORM>/digest.txt` and read the **digest**, not the
   XML (grep the XML only for something the digest marks as cut).
2. Find the closest model: the latest `gen_apex_spss*.py` that loads `scripts/gen_common/` (today: **gen_apex_spss4200.py**,
   ~56 KB). Clone it and change only the form data and page builders; never copy the code of `gen_common/` into the
   generator (`gen_common.load(globals(), 'head' / 'body')`). A new writer or check goes into `gen_common/body.py`, then
   re-run every generator that loads it and byte-compare its output.
3. Analysis files: inventory by `work/gen_inv.py` (do not read it back), spec = layout + **deviations table D1..Dn** +
   trace (by `build_trace.py`). No long prose.
4. Package `<FORM>` spec / body (version 001), new LOV_APX / FORMS_APX version only if a function is added
   (previous version under `rollback/`).
5. Run the generator **without arguments** (no per-page import file), then rebuild the full app with the component list of
   the current `apex/f203530_full.sql` header + the new export:
   `python3 -I scripts/build_full_app.py --app-id=203530 --alias=SPSS --shift-ids=921264923435127660 <exports...>`
5a. **Parity check (2026-12-13, SPSS7501):** `python3 -I scripts/forms_parity.py <FORM>`. Every visible Forms item of
5b. **Row width (rule 3n, 2026-12-13):** the visible items of one region row have Column Spans adding up to 12 or less (`scripts/grid_columns.py`, in the self-check and the full build).
   every canvas (tab pages and the new-record row included) must be on the page; every MISSING / not locked / label /
   maxlen / BUTTON line is fixed or explained in the spec (D table). Every `CALL_FORM('LOV_*')` (button or KEY-LISTVAL)
   becomes a Popup LOV or a read-only region, never "not converted" (`forms/COMMON/lov_forms` has the source).
6. Report: files, versions, page ids, shared components, page / id count, footer dates, D1..Dn, admin set-up, failed checks.
   Write one memory file `<form>-conversion.md` + its MEMORY.md line. Do not commit.

## Rules a script does not check
- **LOV values stay text**: a value returned by a LOV (page item -> package parameter -> ARD P_PARAMETERn) is VARCHAR2,
  TRIM only; never TO_NUMBER / number_or_null / a NUMBER parameter (some LOVs return characters, ORA-01722 - user 2026-12-09).
- Names: full words, ≤ 30 bytes; package parameters named after the bind without I_/O_ (`P<page>_X` → `P_X`), qualified in SQL.
- Common helpers only in FORMS_APX (CHECK_ERROR, REQUIRED_VALIDATION, Hijri helpers, ARABIC_MESSAGE ...); pages call them.
- MSGGETTEXT / DISPARBMSG texts = Arabic CIC_AMSG texts (`scripts/cic_amsg.py`), never the English default.
- Text Message per constraint error; a name used by another form with another text → `<CONSTRAINT>_<ORA code>`.
- LOV form (CALL_FORM LOV_*) → Popup LOV on the item / column + Additional Outputs; no `_PK` item, no second lookup.
- A reused shared LOV must not be bound to another page's item (check `p_lov_query` of the LOV you reuse).
- Search page `<page>01`: every row on opening, optional text filter, CLEAR SEARCH, no sorting *(script)*.
- 2+ detail blocks → Region Display Selector (Show All, Tabs Container template); real Tabs Container only for a tab
  canvas *(script)*.
- Never Disable/Enable items (lock class) *(script)*; database items readonly Text Field, never Display Only *(script)*;
  non-database items Query Only *(script)*; grid column DAs native server code *(script)*; IG without ORDER BY *(script)*.
- Hero title / browser title / module parameters come from the application processes (MODULE NAME): generators keep
  `&P<page>_HERO_TITLE.` and the build rewrites it *(script)*.
- **Session state across the redirect after SAVE / a function** *(script `per_request_items.py`)*: a Per Request page item
  (`p_is_persistent 'N'`) is empty after the branch. A Before Header process that reads one must
  (a) run only when it has a value (caller parameters: condition `:P<page>_P_X IS NOT NULL`), or
  (b) use a Per Session item (a choice the page must remember, e.g. the current detail record).
- Grid SAVE_ROW whose delete removes several rows (a whole BL): a later deleted row of the same save that no longer
  exists is skipped (`RETURN`), not an error.
- Reviews and findings are written in Arabic.
- **Required / Enabled are inherited from CIC_OLB (CLAUDE.md 3l):** read them in the digest (`req=Y`, `!e`), not only the XML attribute; `build_full_app.py` enforces it (`scripts/inherited_required.py`).
- **Hijri dates (CLAUDE.md 3m):** `CGSO$HDATE*` parent or mask `MI-MM-RRRR` = Hijri text + class `hijri-date-default` when entered; `build_full_app.py` enforces it (`scripts/hijri_items.py`).
- **Date formats (CLAUDE.md 3m):** masks only `&HIJRI_DATE_FORMAT.` / `&GREGORIAN_DATE_FORMAT.` / `&GREGORIAN_DATETIME_FORMAT.`, SQL `TO_CHAR(x, :GREGORIAN_DATE_FORMAT)`, packages `FORMS_APX.GREGORIAN_*_FORMAT`; no per-page format item (`scripts/date_formats.py`).
