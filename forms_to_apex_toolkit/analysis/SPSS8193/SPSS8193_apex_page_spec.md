# SPSS8193 – APEX page spec (2026-12-09)

Form SPSS8193.fmb = report parameter form of SPSS8193.rdf «تقرير الحاويات المختاره للتفريغ» (P_MODULE_ID 2816): the
containers of one customs declaration that have no VSSL_CNTNR_INSPCTS row. Import (types 1, 2, P_DCLTN_MODE 1): Q_1 through
SEA_DLVY_ORDERS / SEA_DLVY_ITEMS; export (types 3, 4, mode 2): Q_6 through VSSL_BLS. Generator
`scripts/gen_apex_spss8193.py` (clone of gen_apex_spss8192.py, gen_common), package `plsql/SPSS8193/spss8193_*` 001, report
`plsql/SPSS8193/SPSS8193_ARD_*` (entry SPSS8193 in scripts/gen_ard_spss_reports.py), LOV_APX 038 (LOV_BROKER_DECLARATIONS; 044: DCLTN_ISN column). Package 002 (2026-12-10).

## Layout (page 8193, report page standard 13-b)
| Region | Items |
|---|---|
| TITLE (hero) | P8193_HERO_TITLE, P8193_P_CURR_PORT_NAME, P8193_REPORT_NO, hidden P8193_REPORT / MODULE_ID / REPORT_URL |
| PA | P8193_PORT_CD (Popup LOV LOV_SD_PORTS, manual, output PORT_NAME) + P8193_PORT_NAME (both hidden outside head office), P8193_DCLTN_TYPE (Select List LOV_DCLTN_TYPE = REFERENCE_CODES DCLTN_TYPE, required, default 1 outside head office), P8193_D_DCLTN_NBR (Popup LOV LOV_BROKER_DECLARATIONS: R = D = DCLTN_NBR, cascade port + type, outputs DCLTN_ISN → hidden P8193_P_DCLTN_ISN and DCLTN_DT → P8193_START_DT read-only Hijri text) |

Page 0: PRINT / CLEAR / BACK. DA REPORT_PRINT → `SPSS8193.PRINT_CHECK_VAL` → ardpdf link of `SPSS8193_ARD.ARD_SPSS8193`
(1 port, 2 DCLTN_ISN, 3 DCLTN_MODE, 4 module name, 5 report number).
Report: margin + title → declaration (type, number, date, inspection group, importer / exporter, broker name / licence) →
per manifest (number, date, vessel, BL numbers) → counts (all containers of the declaration / unloading containers) →
«الحاويات المطلوبة للفحص اليدوي» + container marks.

## Deviations
| # | Forms | APEX | Status |
|---|---|---|---|
| D1 | KEY-F4 = CHECK_VAL(1) (checks + count + report); KEY-PRINT / KEY-F5 = PRINT_CHECK_VAL, body NULL | one PRINT = CHECK_VAL | standard 13-b |
| D2 | D_DCLTN_NBR typed (WHEN-VALIDATE: latest date of the number) or LOV form LOV_BRKR_DCLTNS; START_DT typed with the Hijri calendar | pick-only Popup LOV, date = Additional Output into a read-only item | rule (LOV form → Popup LOV) |
| D3 | CHECK_VAL finds DCLTN_ISN by number + type + date only (TOO_MANY_ROWS across ports not handled) | DCLTN_ISN = Additional Output of the LOV (user 2026-12-10); PRINT_CHECK_VAL checks it still matches number, type, date and port | decided |
| D4 | date compare `dcltn_dt = :start_dt` | TO_CHAR 'YYYY-MM-MI' (day) | as SPSS81xx |
| D5 | Q_2..Q_5, Q_7..Q_10 (manual / X-ray groups) | not run: no repeating frame shows them | as the layout |
| D6 | R_8 / R_2 print every G_CONT_INSPTR record (a container under 2 BLs twice) | same: one mark per record, count = records | as Reports |
| D7 | LOV form importer name via DCLTN.IS_IMPORT_DCLTN (PL/SQL per row) | CASE types 1, 2 → IMPR_NBR, else AGENT_NBR | to confirm |
| D8 | message(V_DCLTN_ISN …) debug line, PU LOV_USER / PRINT_CHECK_VAL bodies NULL, ZATCA_LOGOS | not converted | dead code |
| D9 | port name ORA-01403 on an unknown user port | MAX → empty name | SUGGESTION |
