# SPSS application – conversion plan (application 203530)

| Item | Value |
|---|---|
| Forms application | SPSS – `forms/SPSS/` (149 `_fmb.xml`, 119 report definitions in `forms/SPSS/reports/`) |
| APEX application | **203530** – a new copy of f345, separate from 202530 (IMPR). Separate because the page ids are the form numbers and SPSS2110 / 2120 / 2130 / 2140 / 2150 / 2210 / 2220 would clash with the IMPR pages of the same number |
| Workspace / schema | 23232323 / `CUSTOMS` (as 202530) |
| ID shift | **921264923435127660** (2 × the 202530 shift). Checked 2026-11-29: no id of `apex/f203530_full.sql` is used in app 345 (f345.sql) or in `apex/f202530_full.sql` |
| Alias | `SPSS` (user request 2026-11-29; application name stays the f345 name *Moayeen React*) |
| Full application file | `apex/f203530_full.sql` – f345 + shared page 9001 `SUPPORT_ENTRY` (opened by SPSS2110, SPSS2120, SPSS5400) + the converted SPSS forms. REVIEW BEFORE IMPORT |
| Status | 2026-11-29: application shell built, not imported. Converted: **SPSS1100** (pages 1100, 110001; creates page group `SPSS` id 8110000000010 and LOVs `LOV_REC_STATUS`, `LOV_SHIP_TYPE`, `LOV_COUNTRIES`); **SPSS1200** (pages 1200, 120001; one record per page + search, user decision 2026-11-29 for multi-record code tables; creates LOV `LOV_CHASSIH_REQ_STA`, ids base 81200); **SPSS1300** (pages 1300, 130001; container types, same pattern, no new LOV, ids base 81300); **SPSS1400** (pages 1400, 140001; bill of lading action codes, same pattern, no new LOV, ids base 81400); **SPSS1600** (pages 1600, 160001; buildings Form region + editable warehouses grid, first SPSS master-detail, model `scripts/gen_apex_spss1600.py`; creates LOV `LOV_IMPR`, ids base 81600); **SPSS1700** (pages 1700, 170001; oil buyers, single-record entry form cloned from SPSS1100 (`scripts/gen_apex_spss1700.py`), reuses `LOV_COUNTRIES`, no new LOV, ids base 81700); **SPSS1800** (pages 1800, 180001; journal / report types SEA_RPT_TYPES, one record per page + search cloned from SPSS1400 (`scripts/gen_apex_spss1800.py`) with the RPT_TYPE_CD key check (WHEN-VALIDATE-ITEM → validation + FOS DA, as SPSS1600 WHSE_CD); reuses `LOV_REC_STATUS`, no new LOV, ids base 81800); **SPSS1900** (pages 1900, 190001; storage-fee settings STRG_FEES_SETTINGS by port, one record per page + search with the SC_PORTS port filter, cloned from SPSS1800 (`scripts/gen_apex_spss1900.py`) with the SPSS1700 port look-up; first Gregorian Date Pickers and checkbox page item; creates LOVs `LOV_SD_PORTS` (first in 203530) and `LOV_FIELD_DATATYPE`, ids base 81900); **SPSS2110** phases 1 and 2 (pages 2110, 211001 + list dialogs 9002 LOV_VSSL_CNTNRS, 9003 LOV_VSSL_BLS, 9004 LOV_SEA_MFST_LOG, 9005 LOV_SEA_LOAD_PERMITS (page ids 89002… – reuse them, do not recreate); ARD reports SPSS8115_ARD, SPSS8116_ARD, SPSS8680_ARD; package SPSS2110 002; vessel manifest VSSL_MFSTS Form region with tab pages + 4 editable grids MFST_FRAMES / VSSL_PSNGR_STATS / MFST_ROUTES / MFST_PCS, 25 functions, first SUPPORT_ENTRY caller in 203530 (`scripts/gen_apex_spss2110.py`); creates application items `G_PORT_CD`, `G_SUPP_TITLE_CD`, `G_LETTER_NBR`, `G_LETTER_DT`, `P_MFST_TYPE`, `P_TRNFRD_MFST`, `P_SHPG_AGNT_NBR`, `P_JOB_ID` and LOVs `LOV_SHPG_AGNTS`, `LOV_SHIPS`, `LOV_SEA_FRGN_PORTS`, `LOV_PORT_CONTRACTORS`, `LOV_MFST_TYPES`, `LOV_MFST_STATUS`, `LOV_EDI_STAUS_CODES`, `LOV_PSNGR_VISA_TYPE`; LOV_APX 008; shared ids base 82110, page ids 821100 / 82110010 because pages 2110 / 211001 exist in 202530); **SPSS2130** (2026-11-30; pages 2130, 213001 + list dialogs 9009 LOV_VSSL_BL_ITEMS, 9010 LOV_BL_DLVRY, reuses 9007 LOV_BL_CNTNRS; query-only manifest header + editable BL grid (update of BL_STA_CD / BL_CNTNRS_QTY / OPERATION_YARD_IN) + read-only items grid of the selected BL, 4 drawer functions (`scripts/gen_apex_spss2130.py`); package SPSS2130 002 (menu type instead of the Forms MFST_TYPE 1); no new LOV / message / application item; shared ids base 82130, page ids 821300 / 82130010); **SPSS2140** (2026-11-30; page 2140 only, container seals: static region CONTROLS + editable grid CNTNR_SEALS (insert / update / delete) (`scripts/gen_apex_spss2140.py`); package SPSS2140 001; creates application items `P_PORT_CD`, `P_CNTNR_SEQ`, LOVs `LOV_CNTNR_SEALS_BY`, `LOV_CNTNR_SEAL_STATUS` (static), Text Messages `CNTNR_SEALS_PK`, `CNTNR_SEALS_FK`, `CNTNR_SEAL_USR_FK`; reuses `LOV_MFST_TYPES`; shared ids base 82140, page ids 821400; deviations D1-D4 pending business confirmation); **SPSS2150** (2026-11-30; pages 2150, 215001, container closing requests: update-only Form region CNTNR_CLOSING + read-only documents grid CNTNR_CLOSING_DOC, PRE-UPDATE closes the container and sends the answer to Tabadul (`scripts/gen_apex_spss2150.py`); package SPSS2150 001; creates LOV `LOV_CLOSING_REQ_STAT`; shared ids base 82150, page ids 821500 / 82150010; deviations D1-D5 and open question O1 (documents on a network share) pending); **SPSS2151** (2026-11-30; page 2151 only, container movements: query-only block CNTNRS_MOVMENTS = read-only grid with Requires Filter, toolbar search / column filters for the Forms query mode, ORDER BY as report sorting (`scripts/gen_apex_spss2151.py`); package SPSS2151 001 (CREATE / SAVE / DELETE refused); creates LOVs `LOV_CNTNR_LOC`, `LOV_CNTNR_RESOURCES`; shared ids base 82151, page ids 821510; deviations D1-D2 pending); **SPSS2210** phases 1 + 2 (2026-12-01; pages 2210, 221001 + dialogs 221002 SHPMTS_TRNFR_MFSTS, 221003 SHPMTS_TRNFR_ITEMS, 221004 TRNFR_MTHDS + list dialogs 9011 LOV_TRNFR_BLS, 9012 LOV_TRNFR_CNTNRS, 9013 LOV_TRNFR_VEHICLS; transfer voyages: editable header SHPMTS_TRNFR_LETRS + Tabs Container (manifests, BL items of the selected manifest, container attach / detach, transport methods), SPSS2120 layout, 19 drawer functions (`scripts/gen_apex_spss2210.py`); package SPSS2210 002; LOV_APX 011 (LOV_OPEN_MANIFESTS -> VESSEL_MANIFESTS with P_OPEN_ONLY, new LOV_VSSL_BLS, LOV_CNTNRS_MULTI_SEL; SPSS2120 export regenerated); creates application item `P_VYG_OPRTN`, LOVs `LOV_TRNFR_VYG_STATUS`, `LOV_TRNSPORT_METHOD`, `LOV_VSSL_MFSTS`, `LOV_VSSL_BLS`, `LOV_CNTNRS_MULTI_SEL`, 12 Text Messages; shared ids base 82210, page ids 822100 / 82210010; deviations D1-D11 pending; missing sources: DB procedures SET_DEST_PORT_CD / RE_OPEN_VYG_BILLS / RE_OPEN_ADD_VYG_BLS, LOV form LOV_CNTNRS_MULTI_SEL, the voyage reports); **SPSS2220** (2026-12-01; pages 2220, 222001, enquiry on a transfer voyage (function SPSS6200): query-only header SHPMTS_TRNFR_LETRS + read-only grids TRNFR_MFSTS / TRNFR_ITEMS (items of the selected manifest), search = LOV form LOV_SEA_TRNFR_VYGS, 4 drawer functions reusing dialogs 9007 / 9009 / 9010 (`scripts/gen_apex_spss2220.py`); package SPSS2220 002 (default port P_CURR_PORT_CD, user decision); no new LOV / message / application item; shared ids base 82220, page ids 822200 / 82220010; deviations D1, D3-D5 pending); **SPSS2400** (2026-12-01; pages 2400, 240001, penalty reports of an incoming sea BL: query-only Form region VSSL_BLS + editable Form region SEA_BL_ACTN_RPTS (i:u:d), search = LOV forms LOV_VSSL_BLS / LOV_VSSL_MFSTS, 11 drawer functions (SPSS2210 pattern) (`scripts/gen_apex_spss2400.py`); package SPSS2400 001, LOV_APX 012 (LOV_COLL_DURTNS); new LOVs LOV_RESPONSIBLE_COMMET / LOV_RPT_STA / LOV_COLL_DURTNS, Text Messages SBAR_*; shared ids base 82400, page ids 824000 / 82400010; deviations D1-D8 pending); **SPSS2410** (2026-12-01; pages 2410, 241001, variance (shortage / excess) of the items of an incoming sea BL, opened by SPSS2400 OPEN_ITEMS_FRM with P2410_P_MFST_* / P_BL_SEQ: Form region VSSL_BL_ITEMS (fetch only; SAVE_ROW updates VARIANCE_STA_CD / QTY / WT), search = LOV form LOV_VSSL_BL_ITEMS, no function (`scripts/gen_apex_spss2410.py`); package SPSS2410 002 (2026-12-02: ITEM_SEQ = Popup LOV SPSS2410_MANIFEST_BL_ITEMS (every BL item: LOV_APX 019 P_STORED_ONLY N), button BLI_LOV_BUT removed); new LOV LOV_BL_ITEM_VARIANCE_STATUS (REFERENCE_CODES, LOV_APX unchanged); shared ids base 82410, page ids 824100 / 82410010; deviations D1-D5 pending); **SPSS3120** (2026-12-01, Popup LOVs 2026-12-02; pages 3120, 312001 + list dialog 9014 LOV_BL_ENTRD_ITEMS; LOV forms LOV_VSSL_MFSTS / LOV_VSSL_BLS / LOV_VSSL_BL_ITEMS = Popup LOVs on MFST_NBR / BL_SEQ / ITEM_SEQ with Additional Outputs and cascading type → manifest → BL → item (LOV_APX 017 / 021, no _PK item; package 003 comments), entries (gate-in) of the items of an export sea BL: query-only Form region VSSL_BL_ITEMS (typed port / manifest type 2-6 / manifest / BL / item → EXECUTE_QUERY) + editable grid BL_ITEM_ENTRIES (i:u:d, PL/SQL row save, activity 18-24, Tabadul DECINI after an insert), grid locked by the BL / declaration checks, search = the BL items, 4 drawer functions (`scripts/gen_apex_spss3120.py`); package SPSS3120 002; new LOVs LOV_EXPORT_MFST_TYPES (static), LOV_ENTRY_TYPES, LOV_BL_ITEM_ENTRY_LOC, LOV_MANIFEST_NUMBERS / _BLS / _BL_ITEMS (LOV_APX 017), Text Messages BIN_PK, BIN_VBI_FK; shared ids base 83120, page ids 831200 / 83120010 / 890140; deviations D1-D7 pending); **SPSS3130** (2026-12-01; pages 3130, 313001, open / left BLs of an export manifest (same Designer function SPSS6100 as SPSS2130, block WHERE MFST_TYPE = 2): query-only header VSSL_MFSTS + editable BL grid (update of BL_STA_CD / BL_CNTNRS_QTY) + read-only grids BL_ITEMS (selected BL) and ENTRS_SUM (view BL_ITEM_ENTRS_SUM_VW, selected item); caller parameters P_QUERY_ONLY / P_BL_SEQ as page items (grid read only, BL filter, no functions); 4 drawer functions reusing dialogs 9007 / 9009 / 9010 (`scripts/gen_apex_spss3130.py`, cloned from gen_apex_spss2130.py); package SPSS3130 002 (2026-12-02: MFST_NBR = Popup LOV P3130_MFST_NBR_PK / SPSS3130_MANIFEST_NUMBERS with Additional Outputs MFST_NBR / MFST_DT, PRE_QUERY P_MFST_DT); no new LOV / message / application item / dialog; shared ids base 83130, page ids 831300 / 83130010; deviations D1-D3 pending); **SPSS3140** (2026-12-02; pages 3140, 314001, export container entry by the gate: static region SEARCH_BLK (container number → newest open export container) + query-only Form region VC (VSSL_CNTNRS) + read-only grid VBI (items of the container, selected row = current record) + static region BL_ITEM_ENT (entry date / place / exit request), search = the open export containers; 2 drawer functions ALLOW_CNTNR_ENTRY / DELET_CONTNR_ENTRY by page submit EXECUTE_FUNCTION (`scripts/gen_apex_spss3140.py`); package SPSS3140 002 (2026-12-02: exit request Popup LOV P3140_EXIT_REQ_NBR_PK with Additional Outputs, LOV_APX 020), LOV_APX 013 (LOV_BA_OUT_REQS, LOV_BA_OUT_ITEMS – LOV form LOV_BA_OUT_ITEMS missing); reuses LOV_BL_ITEM_ENTRY_LOC; no message / application item / dialog; shared ids base 83140, page ids 831400 / 83140010; deviations D1-D10 pending); **SPSS3141** (2026-12-02; pages 3141, 314101, requests to bring a container into customs: editable Form region CNTNRS_IN_OUT_REQUEST (insert; a queried request only its status while waiting, PRE-RECORD), PRE-UPDATE container movement, Delete refused, search = the entry requests (`scripts/gen_apex_spss3141.py`, cloned from gen_apex_spss1900.py); package SPSS3141 001, LOV_APX 014 (LOV_REPS); new LOVs LOV_REPS, LOV_CNTNR_REQ_TYPE, LOV_IN_OUT_CNTNR_STAT, Text Messages COCUSTOMS_PK / COCUSTOMS_REP_FK / COCUSTOMS_CNTT_FK; reuses LOV_SD_PORTS, LOV_CNTNR_TYPES; shared ids base 83141, page ids 831410 / 83141010; deviations D1-D4 pending (D3 decided 2026-12-02: request type default 1, locked); 2026-12-02 LOV_REPS bound to P_CURR_PORT_CD for SPSS3142); **SPSS3142** (2026-12-02; pages 3142, 314201, module SPSS3142_CNTRL, exit twin of SPSS3141: requests to take a container out of customs, block WHERE CNTNR_REQ_TYPE = 2 AND PORT_CD = P_CURR_PORT_CD, approval adds movement 3 -> 9 (`scripts/gen_apex_spss3142.py`, cloned from gen_apex_spss3141.py); package SPSS3142 001; no new shared component (reuses the SPSS3141 LOVs and Text Messages, LOV_SD_PORTS, LOV_CNTNR_TYPES); page ids 831420 / 83142010; deviations D1-D5 pending; D3 decided 2026-12-02: request type default 2, locked); **SPSS4121** (2026-12-02; page 4121 only, actual quantities / weights of the items of a bonded-area storage request, opened by SPSS4120 UPT_ITEMS_Q_WT with P4121_P_PORT_CD / P_STRG_REQ_NBR / P_STRG_REQ_DT: query-only Form region BA_STRG_REQS + editable grid BA_STRG_REQ_ITEMS (update of ACTL_QTY / PKGS_QTY_BALC / ACTL_WGT / PKGS_WGT_BALC, decimal columns without number_only), no search page, no function (`scripts/gen_apex_spss4121.py`, cloned from gen_apex_spss2130.py); package SPSS4121 001; no new shared component (reuses LOV_REQUEST_STATUS / LOV_BA_GDS_ORIGINS of SPSS4120); page ids 841210; deviations D1-D4 pending); **SPSS4130** (2026-12-02; page 4130 only, containers and items of a bonded-area storage request (goods origin 2 / 3), opened by SPSS4120 OPEN_IN_ITEMS with P4130_P_PORT_CD / P_REQ_NBR / P_REQ_DT: query-only Form region BA_STRG_REQS + Tabs Container CG$M_TAB_1 with editable grids BA_STRG_CNTNRS (i:d) and BA_STRG_REQ_ITEMS (i:u:d, activity 18-9), column DAs by native server code, grids read only for status 4 / 6, no search page, no function (`scripts/gen_apex_spss4130.py`, cloned from gen_apex_spss4121.py); package SPSS4130 001, LOV_APX 016 (LOV_BA_STRG_CNTNRS); new LOV LOV_BA_STRG_CNTNRS, 11 Text Messages (BSC_* / SRI_* / RRI_SRI_FK / OTI_SRI_FK); reuses LOV_REQUEST_STATUS, LOV_BA_GDS_ORIGINS, LOV_BA_DIRECTION_TYPES, LOV_CNTNR_TYPES, LOV_SEA_GOODS_TYPES, LOV_PKG_TYPES; shared ids base 84130, page ids 841300; deviations D1-D7 pending) |
| Author | Claude Code |

## 1. Install the application

App Builder → Import → `apex/f203530_full.sql`, application id 203530 kept as in the file (the ids are already shifted,
header offset 0 – the way 202530 was installed on 2026-11-18). Nothing has to be added by hand afterwards: the page 0
DA `NUMBER ONLY`, the region `FUNCS` and the report toolbar are already merged in by `build_full_app.py`.

Database objects are shared with 202530 and need nothing new for the shell: `FORMS_APX`, `LOV_APX`, `SUPPORT_ENTRY`
packages (owner `LIB_APX_USR`).

## 2. Rebuild after each converted form

```
python3 -I scripts/build_full_app.py --app-id=203530 --alias=SPSS --shift-ids=921264923435127660 \
    apex/SUPPORT_ENTRY/f345_support_entry.sql apex/SPSS<nnnn>/f345_spss<nnnn>.sql [...]
```

A component-only import into the installed 203530: `gen_apex_spss<nnnn>.py --workspace-id=23232323 --app-id=203530
--id-offset=921264923435127660 --schema=CUSTOMS`. Registry rows (`registry/SPSS<nnnn>_registry.sql`) use
`app_id = 203530`, `forms_app = 'SPSS'`, subsystem / page group `SPSS`.

## 3. Rules for every SPSS form (unchanged from IMPR)

- `CLAUDE.md` and `docs/f345_reference_standard.md` apply as for IMPR; one form per session (§6.3).
- Page id = form number (`SPSS1200` → page 1200, search page 120001); page 9001 is the shared SUPPORT_ENTRY dialog,
  9999 the f345 login. No SPSS form number clashes with them.
- Data-entry form → follow `scripts/gen_apex_spss1100.py` (cloned from IMPR1210); a form that opens SUPPORT_ENTRY follows IMPR1110 for that call.
- Master-detail form (Form region + editable grid) → follow `scripts/gen_apex_spss1600.py` (SPSS1100 + IMPR1140 grid).
- Shared components of 203530: page group `SPSS` (id 8110000000010) and the LOVs of SPSS1100 are reused by id / name; ids of the
  shared components of form SPSSnnnn use the base `8nnnn` (SPSS1100: 81100).
- Report form (RDF launcher) → `<FORM>_ARD` package and the IMPR2110 report-page pattern (page 0 PRINT / CLEAR / BACK).
- Three files are lower case (`spss8170_fmb.xml`, `spss8190_fmb.xml`, `spss8193_fmb.xml`); form name stays upper case.
- `SPSS8314` and `SPSS8417` have no `.xml` report definition in `forms/SPSS/reports/` – check before converting
  (CLAUDE.md §6.7).

## 4. Inventory (automatic scan, 2026-11-29)

"Data blocks" = base-table blocks other than the OLB blocks TITLE / EDI_MSG / LSIDE. "SE" = opens SUPPORT_ENTRY (CALL_FORM / OPEN_FORM; corrected 2026-11-29 – about 50 other forms only have the toolbar template's `CLOSE_FORM('SUPPORT_ENTRY')`, which needs nothing).
"RDF" = a report definition of the same name exists. The title is the FormModule Title as in the XML (many report
forms carry the generator's default title, not their own).

### 4.1 Data-entry forms (55)

| Form | XML KB | Data blocks | Triggers | Program units | SE | Title |
|---|---:|---:|---:|---:|:-:|---|
| SPSS1100 | 203 | 1 | 234 | 27 |  | SPSS1100 |
| SPSS1200 | 125 | 1 | 130 | 14 |  | MAINTAIN GOODS TYPES. |
| SPSS1300 | 125 | 1 | 130 | 14 |  | MAINTAIN CONTAINERS TYPES. |
| SPSS1400 | 125 | 1 | 131 | 14 |  | MAINTAIN BILL OF LADING ACTIONS CODES. |
| SPSS1600 | 214 | 2 | 168 | 36 |  | SPSS1600 |
| SPSS1700 | 175 | 1 | 225 | 24 |  | SPSS1700 |
| SPSS1800 | 124 | 1 | 131 | 15 |  | SPSS1800 |
| SPSS1900 | 171 | 1 | 226 | 22 |  | CR1989 |
| SPSS2110 | 758 | 5 | 386 | 92 | Y | SPSS2110 |
| SPSS2120 | 1568 | 3 | 526 | 160 | Y | SPSS2120_QA |
| SPSS2130 | 315 | 3 | 258 | 38 |  | SPSS2130 |
| SPSS2140 | 165 | 1 | 218 | 21 |  | SPSS2140 |
| SPSS2150 | 303 | 2 | 246 | 34 |  | SPSS2150_PROD |
| SPSS2151 | 223 | 1 | 217 | 23 |  | SPSS2151 |
| SPSS2160 | 267 | 1 | 249 | 27 |  | SPSS2160 |
| SPSS2210 | 722 | 5 | 386 | 81 |  | SPSS2210 |
| SPSS2220 | 285 | 3 | 252 | 32 |  | SPSS2220 |
| SPSS2400 | 322 | 2 | 266 | 38 |  | SPSS2400_IN_PORTS |
| SPSS2410 | 273 | 1 | 243 | 29 |  | SPSS2410 |
| SPSS3120 | 374 | 2 | 279 | 43 |  | MOD_3632845 |
| SPSS3130 | 329 | 4 | 260 | 38 |  | SPSS3130 |
| SPSS3140 | 313 | 2 | 262 | 31 |  | SPSS3140 |
| SPSS3141 | 270 | 1 | 228 | 27 |  | SPSS3141 |
| SPSS3142 | 270 | 1 | 228 | 27 |  | SPSS3142_CNTRL |
| SPSS4120 | 429 | 3 | 307 | 54 |  | SPSS4120 |
| SPSS4121 | 191 | 2 | 226 | 28 |  | SPSS4121 |
| SPSS4130 | 371 | 3 | 294 | 50 |  | SPSS4130 |
| SPSS4140 | 575 | 3 | 329 | 65 |  | SPSS4140 |
| SPSS4200 | 404 | 3 | 297 | 54 |  | SPSS4200 |
| SPSS4300 | 591 | 4 | 333 | 72 |  | SPSS4300_PROD |
| SPSS5100 | 897 | 2 | 412 | 84 |  | SPSS5100 |
| SPSS5101 | 226 | 3 | 244 | 23 |  | SPSS5101_PROD |
| SPSS5102 | 199 | 2 | 246 | 23 |  | SPSS5102 |
| SPSS5400 | 365 | 1 | 275 | 37 | Y | SPSS5400 |
| SPSS6050 | 176 | 1 | 225 | 22 |  | MOD_3086368 |
| SPSS6100 | 453 | 4 | 302 | 58 |  | SPSS6100_PROD |
| SPSS6200 | 443 | 5 | 303 | 51 |  | SPSS6200 |
| SPSS6300 | 239 | 1 | 234 | 36 |  | DISPLAY VSSL MANFIST STATUS |
| SPSS6400 | 224 | 1 | 232 | 34 |  | SPSS6400 |
| SPSS6510 | 248 | 2 | 261 | 31 |  | MOD_2920375 |
| SPSS6520 | 220 | 2 | 251 | 27 |  | SPSS6520 |
| SPSS7200 | 804 | 4 | 384 | 66 |  | SPSS7200_UNDERDEV |
| SPSS7501 | 850 | 7 | 327 | 88 |  | SPSS7501_PROD |
| SPSS7502 | 495 | 6 | 306 | 50 |  | SPSS7502 |
| SPSS7503 | 144 | 1 | 210 | 19 |  | SPSS7503_INPORTS |
| SPSS7504 | 856 | 7 | 349 | 97 |  | SPSS7504 |
| SPSS7505 | 473 | 6 | 308 | 42 |  | SPSS7505_PROD |
| SPSS7506 | 147 | 1 | 211 | 20 |  | SPSS7506 |
| SPSS7507 | 179 | 1 | 224 | 19 |  | SPSS7507 |
| SPSS7508 | 132 | 1 | 207 | 19 |  | SPSS_REASON |
| SPSS7610 | 409 | 12 | 289 | 28 |  | SPSS7610 |
| SPSS8200 | 279 | 2 | 196 | 32 |  | SPSS8200 |
| SPSS8720 | 322 | 4 | 266 | 28 |  | SPSS8720 |
| SPSS8725 | 182 | 2 | 227 | 22 |  | SPSS8725 |
| SPSS8730 | 324 | 4 | 266 | 33 |  | SPSS8730 |

### 4.2 Report forms (94)

| Form | XML KB | Triggers | Program units | SE | RDF |
|---|---:|---:|---:|:-:|:-:|
| SPSS8110 | 88 | 26 | 6 |  | Y |
| SPSS8115 | 68 | 30 | 6 |  | Y |
| SPSS8116 | 68 | 30 | 6 |  | Y |
| SPSS8120 | 79 | 27 | 6 |  | Y |
| SPSS8130 | 66 | 26 | 5 |  | Y |
| SPSS8140 | 98 | 36 | 5 |  | Y |
| SPSS8150 | 68 | 24 | 4 |  | Y |
| SPSS8160 | 66 | 22 | 3 |  | Y |
| SPSS8170 | 88 | 30 | 5 |  | Y |
| SPSS8180 | 71 | 25 | 4 |  | Y |
| SPSS8190 | 75 | 32 | 4 |  | Y |
| SPSS8191 | 71 | 31 | 5 |  | Y |
| SPSS8192 | 88 | 34 | 5 |  | Y |
| SPSS8193 | 72 | 28 | 5 |  | Y |
| SPSS8194 | 59 | 23 | 3 |  | Y |
| SPSS8195 | 64 | 33 | 3 |  | Y |
| SPSS8196 | 99 | 36 | 5 |  | Y |
| SPSS8198 | 54 | 19 | 3 |  | Y |
| SPSS8220 | 127 | 33 | 3 |  | Y |
| SPSS8230 | 104 | 32 | 3 |  | Y |
| SPSS8240 | 75 | 30 | 3 |  | Y |
| SPSS8250 | 76 | 27 | 3 |  | Y |
| SPSS8260 | 77 | 30 | 3 |  | Y |
| SPSS8270 | 62 | 25 | 3 |  | Y |
| SPSS8304 | 69 | 26 | 5 |  | Y |
| SPSS8305 | 64 | 26 | 4 |  | Y |
| SPSS8306 | 52 | 23 | 4 |  | Y |
| SPSS8307 | 52 | 23 | 4 |  | Y |
| SPSS8308 | 52 | 23 | 4 |  | Y |
| SPSS8309 | 60 | 21 | 4 |  | Y |
| SPSS8311 | 88 | 39 | 5 |  | Y |
| SPSS8312 | 88 | 39 | 5 |  | Y |
| SPSS8313 | 90 | 40 | 5 |  | Y |
| SPSS8314 | 88 | 39 | 5 |  | **no** |
| SPSS8411 | 75 | 25 | 3 |  | Y |
| SPSS8412 | 86 | 25 | 3 |  | Y |
| SPSS8413 | 71 | 27 | 4 |  | Y |
| SPSS8414 | 68 | 28 | 4 |  | Y |
| SPSS8415 | 103 | 36 | 3 |  | Y |
| SPSS8416 | 103 | 31 | 3 |  | Y |
| SPSS8417 | 92 | 29 | 3 |  | **no** |
| SPSS8421 | 75 | 22 | 3 |  | Y |
| SPSS8422 | 81 | 25 | 3 |  | Y |
| SPSS8423 | 76 | 21 | 3 |  | Y |
| SPSS8424 | 87 | 35 | 4 |  | Y |
| SPSS8425 | 70 | 27 | 4 |  | Y |
| SPSS8426 | 69 | 27 | 4 |  | Y |
| SPSS8427 | 89 | 27 | 3 |  | Y |
| SPSS8501 | 83 | 27 | 3 |  | Y |
| SPSS8610 | 61 | 25 | 3 |  | Y |
| SPSS8620 | 79 | 31 | 4 |  | Y |
| SPSS8650 | 61 | 25 | 3 |  | Y |
| SPSS8660 | 58 | 25 | 3 |  | Y |
| SPSS8670 | 80 | 31 | 3 |  | Y |
| SPSS8690 | 76 | 28 | 3 |  | Y |
| SPSS8700 | 746 | 407 | 52 |  | **no** |
| SPSS8721 | 213 | 230 | 25 |  | **no** |
| SPSS8722 | 225 | 232 | 25 |  | **no** |
| SPSS8726 | 53 | 25 | 4 |  | Y |
| SPSS8801 | 105 | 34 | 5 |  | Y |
| SPSS8802 | 57 | 25 | 4 |  | Y |
| SPSS8803 | 61 | 26 | 4 |  | Y |
| SPSS8804 | 57 | 25 | 4 |  | Y |
| SPSS8805 | 59 | 25 | 6 |  | Y |
| SPSS8806 | 61 | 26 | 4 |  | Y |
| SPSS8808 | 55 | 25 | 3 |  | Y |
| SPSS8809 | 52 | 25 | 4 |  | Y |
| SPSS8811 | 136 | 41 | 5 |  | Y |
| SPSS8812 | 58 | 25 | 4 |  | Y |
| SPSS8813 | 58 | 25 | 4 |  | Y |
| SPSS8814 | 52 | 25 | 4 |  | Y |
| SPSS8951 | 86 | 36 | 4 |  | Y |
| SPSS8952 | 67 | 35 | 4 |  | Y |
| SPSS8953 | 70 | 32 | 3 |  | Y |
| SPSS8954 | 68 | 28 | 4 |  | Y |
| SPSS8955 | 63 | 28 | 4 |  | Y |
| SPSS8957 | 79 | 33 | 6 |  | Y |
| SPSS8958 | 93 | 39 | 5 |  | Y |
| SPSS8959 | 65 | 20 | 4 |  | Y |
| SPSS8960 | 58 | 27 | 3 |  | Y |
| SPSS8963 | 59 | 28 | 3 |  | Y |
| SPSS8965 | 73 | 30 | 6 |  | Y |
| SPSS8966 | 67 | 30 | 7 |  | Y |
| SPSS8967 | 67 | 27 | 7 |  | Y |
| SPSS8968 | 57 | 21 | 4 |  | Y |
| SPSS9201 | 89 | 46 | 5 |  | Y |
| SPSS9202 | 62 | 25 | 5 |  | Y |
| SPSS9203 | 101 | 51 | 5 |  | Y |
| SPSS9204 | 115 | 58 | 5 |  | Y |
| SPSS9205 | 113 | 56 | 7 |  | Y |
| SPSS9206 | 55 | 31 | 3 |  | Y |
| SPSS9207 | 55 | 31 | 3 |  | Y |
| SPSS9209 | 55 | 31 | 3 |  | Y |
| SPSS9210 | 55 | 31 | 3 |  | Y |

## 5. Suggested order

1. Small single-block entry forms first, to settle the SPSS patterns: SPSS1200, SPSS1300, SPSS1400, SPSS1800
   (≈125 KB, one block, no SUPPORT_ENTRY – the four look generated from one template).
2. The other one-block entry forms, then the multi-block ones; SPSS2120 (1.5 MB, 160 program units), SPSS5100,
   SPSS7501 / 7504, SPSS7200 (`_UNDERDEV` title – ask whether it is in production) last.
3. Report forms in batches of the same shape (88xx, 89xx, 92xx) once the first one has a generator.

