# SPSS8192 – APEX page spec (2026-12-09)

Form SPSS8192.fmb = report parameter form of SPSS8192.rdf (query Q_1: MFST_FRAMES rows with EXCESS_BLS > 0 of type-1
manifests, grouped per shipping agent; period or one manifest). P_MODULE_NAME default «تقرير البوالص الزيادة خلال فترة»,
P_MODULE_ID empty. Generator `scripts/gen_apex_spss8192.py` (clone of gen_apex_spss8140.py, gen_common), package
`plsql/SPSS8192/spss8192_*` 001, report `plsql/SPSS8192/SPSS8192_ARD_*` (entry SPSS8192 in scripts/gen_ard_spss_reports.py).

## Layout (page 8192, report page standard 13-b)
| Region | Items |
|---|---|
| TITLE (hero) | P8192_HERO_TITLE, P8192_P_CURR_PORT_NAME, P8192_REPORT_NO, hidden P8192_REPORT / MODULE_ID / P_SHPG_AGNT_NBR (Per Session) / MFST_TYPE (= 1) / REPORT_URL |
| CALLING_PARAMETERS | P8192_PORT (Popup LOV LOV_SD_PORTS, hidden outside head office), P8192_START_DT / P8192_END_DT (Hijri), P8192_MFST_NBR (Popup LOV SPSS8192_MANIFESTS, cascade port, output MFST_DT) + P8192_MFST_DT, P8192_SHIP_AGENT_NBR (Popup LOV LOV_SHPG_AGNTS, output name, read-only when P_SHPG_AGNT_NBR) + P8192_SHMNT_AGNT_NAME |

Page 0: PRINT / CLEAR / BACK. DA REPORT_PRINT → `SPSS8192.PRINT_CHECK_VAL` → ardpdf link of `SPSS8192_ARD.ARD_SPSS8192`
(1 port, 2 start, 3 end, 4 manifest number, 5 manifest date 'YYYY-MM-MI', 6 agent, 7 agent name, 8 module name, 9 report number).
Report: margin + CF_date + CF_title_shp_ag → per agent (وكيل الشحن) table of manifests (7 columns) → CS_1 / CS_2 per agent.

## Deviations
| # | Forms | APEX | Status |
|---|---|---|---|
| D1 | KEY-F5 CHECK_VAL (SCREEN) / KEY-F4 PRINT_CHECK_VAL (PRINTER), same checks + count; KEY-PRINT no count | one PRINT (ARD PDF) with the count | standard 13-b |
| D2 | PORT List Item (PU PORTS) | Popup LOV LOV_SD_PORTS | as SPSS8140 |
| D3 | MFST_NBR typed + WHEN-VALIDATE-ITEM (0 → msg, 1 → date, >1 → LOV form) + LOV_VSSL_MFSTS | pick-only Popup LOV, date = Additional Output | rule (LOV form → Popup LOV) |
| D4 | START_DT / END_DT PRE-TEXT-ITEM refused while a manifest is chosen; LOV clears the period | DA: a picked manifest clears the period; a period typed later wins (same OR as the count) | as SPSS8140 |
| D5 | MF.MFST_DT BETWEEN / = dates read with mask MI-MM-RRRR | TO_CHAR 'YYYY-MM-MI' compare (day in the minutes) | as SPSS81xx |
| D6 | :PARAMETER.P_SHPG_AGNT_NBR fills + disables the agent | Per Session URL item, read-only agent | as SPSS8140, no caller passes it |
| D7 | SELECT port_name INTO :PORT_title raised NO_DATA_FOUND on an unknown port | MAX → empty name | SUGGESTION |
| D8 | FORM.WHEN-NEW-ITEM-INSTANCE (:GLOBAL.FLAG never 1), SHIP_AGENT_NBR WHEN-VALIDATE fallback to LOV form | not converted (Popup LOV) | dead code |
| D9 | P_MODULE_ID empty in the form, P_MODULE_NAME default «تقرير البوالص الزيادة خلال فترة» | default title = that text; module id from the menu | to confirm |
| D10 | no period and no manifest → count 0 → «لا توجد سجلات تحقق المطلوب» | same (no extra message) | as Forms, SUGGESTION |
| D11 | P_MFST_TYPE 1 sent to the RDF, RDF writes MFST_TYPE = 1 | not an ARD parameter; hidden P8192_MFST_TYPE = 1 for the manifest LOV | as Forms |
| D12 | RDF ORDER BY MFST_DT, MFST_NBR under group break G_SHPG_AGNT_NBR | ORDER BY agent, MFST_DT, MFST_NBR | as Reports |
