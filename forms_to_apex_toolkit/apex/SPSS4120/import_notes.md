# SPSS4120 – import notes

Form SPSS4120 (طلبات التخزين في منطقة الإيداع), application 203530, pages 4120 / 412001. Component export
`apex/SPSS4120/f345_spss4120.sql` (not imported on its own: import `apex/f203530_full.sql`), generator
`scripts/gen_apex_spss4120.py`, design `analysis/SPSS4120/SPSS4120_apex_page_spec.md`.

## Tabs and Static IDs (2026-12-03, CLAUDE.md 3i, as SPSS2110)

- The Tabs Container of the tab canvas `CG$M_TAB_1` has the Static ID **`CG_M_TAB_1`** (no `$`: the template writes the
  Static ID into the HTML id and jQuery id selectors cannot take `$`, so the tabs did not switch). The Forms name stays
  in the comments.
- Tabs Container template options `#DEFAULT#:t-TabsRegion-mod--simple`.
- The tab pages are the Form regions `BA_OWNERSHIPS` / `EXT_TRNFR_SHPMTS` and keep their Form template; the
  generator's (unused) static tab-page builder now uses "Blank with Attributes" `11621859120066869682` for a child region.
- The generator applies `ig_popup_lov.fix` + `static_ids.fix` before writing and their checks in the self-check
  (`problems: none`). Nothing else referenced the old Static ID (the tab JavaScript uses `#EXT_TRNFR_SHPMTS_tab`).
