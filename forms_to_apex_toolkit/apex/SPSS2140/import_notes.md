# SPSS2140 – import notes (step 04)

> ⚠️ **REVIEW BEFORE IMPORT.** Generated `wwv_flow_api` code is not an officially supported way to build APEX
> applications. Import into a **DEV** workspace first, back up application 203530, inspect page 2140.

| Item | Value |
|---|---|
| Form | SPSS2140 (`forms/SPSS/SPSS2140_fmb.xml`) – رصاص الحاوية (container seals) |
| Component export | `apex/SPSS2140/f345_spss2140.sql` (placeholders; **not imported on its own**) |
| Full application | `apex/f203530_full.sql` (f345 + SUPPORT_ENTRY + SPSS1100 … 1900 + SPSS2110 + SPSS2120 + SPSS2130 + SPSS2140), rebuilt by `scripts/build_full_app.py --app-id=203530 --alias=SPSS --shift-ids=921264923435127660 apex/SUPPORT_ENTRY/f345_support_entry.sql apex/SPSS1100/f345_spss1100.sql apex/SPSS1200/f345_spss1200.sql apex/SPSS1300/f345_spss1300.sql apex/SPSS1400/f345_spss1400.sql apex/SPSS1600/f345_spss1600.sql apex/SPSS1700/f345_spss1700.sql apex/SPSS1800/f345_spss1800.sql apex/SPSS1900/f345_spss1900.sql apex/SPSS2110/f345_spss2110.sql apex/SPSS2120/f345_spss2120.sql apex/SPSS2130/f345_spss2130.sql apex/SPSS2140/f345_spss2140.sql` – 3,857 ids, no duplicate, no undefined id, none shared with `f202530_full.sql`, no duplicate LOV / Text Message / application item / page alias |
| Generator | `scripts/gen_apex_spss2140.py` (design data + generator; re-run after a change, never edit the `.sql`). Last run: `work/SPSS2140/step04/generator_output.txt` (`problems: none`) |
| Design | `analysis/SPSS2140/SPSS2140_apex_page_spec.md` (§14 from `work/SPSS2140/step03/build_trace.py`) |
| Package | `LIB_APX_USR.SPSS2140` **001** – NOT COMPILED (`plsql/SPSS2140/spss2140_spec.sql`, `_body.sql`) |
| Registry | `registry/SPSS2140_registry.sql` (377 objects: MAPPED 34, DROPPED 343) |
| Status | NOT IMPORTED |

## 1. Contents

Page **2140**: hero, static region CONTROLS (port, manifest number / date / type, container sequence) and the editable
grid CNTNR_SEALS (insert / update / delete of the seals of that container). New shared components: application items
`P_PORT_CD`, `P_CNTNR_SEQ`; LOVs `LOV_CNTNR_SEALS_BY` (`LOV_APX.REFERENCE_CODES` CNTNR_SEALS_BY – no LOV_APX change),
`LOV_CNTNR_SEAL_STATUS` (static 1 تركيب الرصاص / 2 فك الرصاص); Text Messages `CNTNR_SEALS_PK`, `CNTNR_SEALS_FK`,
`CNTNR_SEAL_USR_FK`. Reuses the page group SPSS, `LOV_MFST_TYPES` and the application items `P_MFST_TYPE`,
`P_MFST_NBR`, `P_MFST_DT`. No search page, no drawer function.

## 2. Before import

1. Compile `plsql/SPSS2140/spss2140_spec.sql` then `spss2140_body.sql` as LIB_APX_USR (grant: SELECT / INSERT / UPDATE /
   DELETE on CNTNR_SEALS).
2. The parsing schema reads CNTNR_SEALS (grid query).
3. Import `apex/f203530_full.sql` only (no per-page import file).

## 3. How to test

- Open 2140 from the menu: CONTROLS empty, نوع المانفيست = 1. Type port, manifest number, Hijri date (سنة-شهر-يوم),
  container sequence: the grid shows the seals of that container. A wrong date → Hijri message.
- Add a seal (number, status, sealed by, note) and press حفظ (page 0 CREATE): the row is saved with the CONTROLS keys.
  The same number again → CNTNR_SEALS_PK text; a container that does not exist → CNTNR_SEALS_FK text.
- Change status / sealed by / note of a stored seal, delete a seal (row action), حفظ.
- A caller sets the application items `P_PORT_CD`, `P_MFST_TYPE`, `P_MFST_NBR`, `P_MFST_DT` (Hijri text), `P_CNTNR_SEQ`
  before opening 2140: CONTROLS is filled once, the items are cleared (no converted form calls 2140 yet).

## 4. Deviations from Forms (SUGGESTION, business decision)

- **D1** the grid shows only the seals of the CONTROLS container (the Forms block had no WHERE: every seal of the table).
- **D2** a new seal takes its keys from CONTROLS (Forms: from the parameters, equal unless the user changed CONTROLS).
- **D3** the seal number of stored rows is shown (Forms: the non-database SEAL_NO_DISP stayed empty); read only.
- **D4** the parameter test defaults (port 30, manifest 1 of 11-04-1430, container 1) are not used.
- Kept as Forms: CONTROLS.PORT_NAME is never filled.

## 5. Parameters not shown by f345 (check in Page Designer)

- DA client-side condition p_triggering_condition_type / p_triggering_expression (not in f345)
- IG column read-only condition for each row (p_readonly_condition*, :ROW_ID IS NOT NULL; as IMPR1140)
- IG column static default: p_default_type => STATIC + p_default_expression (Forms Initial Value)
- IG row validations: p_tabular_form_region_id + p_exec_cond_for_each_row + p_associated_column (as SPSS1600)
- NATIVE_IG_DML Target Type PL/SQL Code: p_attribute_01 => PLSQL_CODE, code in p_attribute_04 (as SPSS1600 / IMPR1140)
- create_ig_report p_rows_per_page (Forms Records Displayed; not in f345; IMPR1120 / IMPR1140 use it)
- create_page_computation EXPRESSION / PLSQL (as SUPPORT_ENTRY P9001_HIJRI_DATE_FORMAT)
- editable IG with p_edit_operations i:u:d and Select List columns on shared LOVs (static and SQL)
- shared LOV p_source_type 'FUNC_BODY_RETURNING_SQL' with the function body in p_lov_query
- wwv_flow_api.create_message (Text Message; f345 has none) - p_message_language ar-sa
- DA "CONTROLS KEY-EXEQRY" with five triggering items in one p_triggering_element (comma list)
