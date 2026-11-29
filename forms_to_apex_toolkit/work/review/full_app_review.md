# Review of all pages in application 202530 (apex/f202530_full.sql) — 2026-11-26

Scope: the 24 component exports `apex/*/f345_*.sql` (36 pages) that `scripts/build_full_app.py` puts into the full
application. Method: read-only script `work/review/review_exports.py`: the project checkers (`items_to_submit`,
`client_condition`, `search_page`, `lov_apx`, `item_icons`, `functions_drawer`), every `<FORM>.<MEMBER>(...)` call against
`plsql/<FORM>/*_spec.sql` (member and named parameters), `FORMS_APX` calls, number fields, begin/end balance,
duplicate ids / LOVs / Text Messages / pages across exports, JavaScript actions, and the Display Only pattern of the
IMPR1140 bug. No page was imported or run; no file of another form was changed.

## Clean

- Project checkers: no finding in any export.
- Package calls: every member exists in its spec; named parameters match (the one difference, `IMPR1110.WHEN_NEW_RECORD_INSTANCE`
  without `P_ANSWER`, is valid: the parameter has `DEFAULT NULL`).
- `FORMS_APX` calls: all exist. Number fields: all have `number_only`.
- No duplicate component id, LOV, Text Message or page number across the 24 exports.
- JavaScript: 22 *Execute JavaScript Code* actions, each 1–2 lines (confirm dialogs and redirects in IMPR1110 / 1125 / 1130,
  one per report page); none above the 3-line limit.

## Finding 1 (high, likely): IMPR1110 and IMPR1130 — the same pattern as the IMPR1140 bug

Form-region columns are Display Only with *Send On Page Submit* = No, and a FOS dynamic action changes them in the browser.
In IMPR1140 exactly this made `P1140_BUS_ID_TYPE_CD` empty at submit. Here `Process form` would save the old (on update) or
empty (on insert) value, and `PRE-INSERT` / `PRE-UPDATE` / `POST-INSERT` receive it as IN parameters:

| Page | Items | Filled by (FOS) |
|---|---|---|
| 1110 | `P1110_BUS_ID_ISSUE_DT`, `P1110_BUS_ID_STATUS`, `P1110_CREATION_FLAG`, `P1110_LST_TRAN_DT` | `BUS_ID WHEN-VALIDATE-ITEM CONFIRMED`, `BUS_ID_BRNCH WHEN-VALIDATE-ITEM` |
| 1110 | `P1110_IMPR_NAME_STD` | the two above + `ARBC_IMPR_NAME WHEN-VALIDATE-ITEM` (`PRE_UPDATE` recomputes it: IN OUT) |
| 1110 | `P1110_CTRY_CD_OF_ID` | `CTRY_CD`, `CITY_CODE_OF_ID`, `CTRY_CD_OF_ID WHEN-VALIDATE-ITEM` (`PRE_INSERT` IN OUT) |
| 1130 | `P1130_ACTIVITY`, `P1130_BUS_ID_STATUS`, `P1130_CREATION_FLAG`, `P1130_LST_TRAN_DT` | `NATIONAL_NBR WHEN-VALIDATE-ITEM` |
| 1130 | `P1130_IMPR_NAME_STD` | `NATIONAL_NBR`, `BUS_ID`, `BUS_ID_BRNCH WHEN-VALIDATE-ITEM` |
| 1130 | `P1130_CTRY_CD_OF_ID` | `CITY_CODE_OF_ID WHEN-VALIDATE-ITEM CONFIRMED` |

Validations of these pages also pass some of the items (35 references, e.g. `BUS_ID VALIDATION`), so at submit they check with
the stale value.

Fix (as IMPR1140): items the user must see → Text Field with `p_tag_attributes => 'readonly tabindex="-1"'`; items that are not
shown → Hidden with *Value Protected* = No. Not *Send On Page Submit* = Yes (checksum → session state protection violation).
Test after the fix: create an importer whose business id fills these values, save, and compare the row in `IMPORTERS`.

## Not checked by this review

Runtime behaviour (no import), the database packages (not compiled), page layout / look in the browser.
